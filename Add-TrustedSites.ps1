<#
.SYNOPSIS
    キッティング用: TrustedSites.txt に書いたサイトを「信頼済みサイト」に追加し、
    「このゾーンのサイトにはすべてサーバーの確認 (https:) を必要とする」のチェックを外す。

.DESCRIPTION
    インターネットオプション →「セキュリティ」→「信頼済みサイト」→「サイト」で登録するのと同じ設定。
    ユーザーごとの設定なので、次の2か所に書き込む。
      - 今ログオンしているユーザー
      - 既定のユーザー(C:\Users\Default)… このあと初めてログオンするユーザー全員に引き継がれる

.EXAMPLE
    .\Add-TrustedSites.ps1

.EXAMPLE
    .\Add-TrustedSites.ps1 -ListPath .\TrustedSites_営業部.txt

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に実行すること(ログオン済みのユーザーには、そのユーザーで実行する)。
#>
param(
    [string]$ListPath = (Join-Path $PSScriptRoot 'TrustedSites.txt')
)

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$ZONE_TRUSTED = 2
$FLAG_REQUIRE_HTTPS = 0x4   # 「サーバーの確認 (https:) を必要とする」のチェック

# 信頼済みサイトのセキュリティレベル(中高)
#   高 = 0x12000 / 中高 = 0x11500 / 中 = 0x11000(Windowsの既定) / 中低 = 0x10500 / 低 = 0x10000
$LEVEL_VALUE    = 0x11500
$LEVEL_TEMPLATE = 'MedHigh'   # 高 = High / 中高 = MedHigh / 中 = Medium / 中低 = MedLow / 低 = Low
$LEVEL_LABEL    = '中高'

# .co.jp などは後ろ3つを「ドメイン」として扱う
$SECOND_LEVEL = 'co|or|ne|ac|go|gr|ed|lg|ad|com|net|org|gov|edu'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Read-YesNo([string]$Message) {
    while ($true) {
        $a = Read-Host "$Message (Y/N)"
        if ($a -match '^[yYｙＹ]$') { return $true }
        if ($a -match '^[nNｎＮ]$') { return $false }
    }
}

# 1行を「スキーム」と「ホスト」に分ける
function ConvertTo-Site([string]$Line) {
    # about:blank などは Domains\blank に「about」という名前で入る(画面で登録したときと同じ)
    if ($Line -match '^about:(.+)$') {
        return [pscustomobject]@{ Text = $Line; Scheme = 'about'; Kind = 'Domain'; Domain = $Matches[1].ToLower(); Sub = '' }
    }

    $scheme = '*'
    $hostName = $Line
    if ($Line -match '^(https?)://(.+)$') {
        $scheme = $Matches[1].ToLower()
        $hostName = $Matches[2]
    }
    $hostName = ($hostName -split '[/:]')[0].ToLower()   # パスやポート番号は外す
    if (-not $hostName) { return $null }

    if ($hostName -match '^\d{1,3}(\.\d{1,3}){3}$') {
        return [pscustomobject]@{ Text = $Line; Scheme = $scheme; Kind = 'IP'; Domain = $hostName; Sub = '' }
    }

    $labels = $hostName.Split('.')
    $n = 2
    if ($labels.Count -ge 3 -and $labels[-1].Length -eq 2 -and $labels[-2] -match "^($SECOND_LEVEL)$") { $n = 3 }
    if ($labels.Count -lt $n) { $n = $labels.Count }
    $domain = ($labels[-$n..-1]) -join '.'
    $sub = if ($labels.Count -gt $n) { ($labels[0..($labels.Count - $n - 1)]) -join '.' } else { '' }
    return [pscustomobject]@{ Text = $Line; Scheme = $scheme; Kind = 'Domain'; Domain = $domain; Sub = $sub }
}

# 1人分(HKCU か 既定のユーザー)に書き込む
# 値の名前の * (http と https の両方)がワイルドカード扱いされないよう New-ItemProperty で書く
function Set-TrustedSites([string]$Root, $Sites) {
    $base = "$Root\Software\Microsoft\Windows\CurrentVersion\Internet Settings"

    # 先に「サーバーの確認 (https:) を必要とする」のチェックを外す(画面の手順と同じ順番)
    $zoneKey = "$base\Zones\$ZONE_TRUSTED"
    if (-not (Test-Path -LiteralPath $zoneKey)) { New-Item -Path $zoneKey -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    $flags = (Get-ItemProperty -Path $zoneKey -Name Flags -ErrorAction SilentlyContinue).Flags
    if ($null -eq $flags) { $flags = 0x47 }   # Windows の既定値
    Set-ItemProperty -Path $zoneKey -Name Flags -Value ($flags -band (-bnot $FLAG_REQUIRE_HTTPS)) -Type DWord -ErrorAction Stop

    # セキュリティレベルを中高にする
    # 画面のスライダーと同じく、Windowsが持っているレベルの雛形(TemplatePolicies)の値を全部写してから CurrentLevel を書く
    $template = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Internet Settings\TemplatePolicies\$LEVEL_TEMPLATE"
    if (Test-Path -LiteralPath $template) {
        $tk = Get-Item -LiteralPath $template
        foreach ($name in $tk.GetValueNames()) {
            New-ItemProperty -LiteralPath $zoneKey -Name $name -Value $tk.GetValue($name) -PropertyType DWord -Force -ErrorAction Stop | Out-Null
        }
    } else {
        Write-Host "  [注意] レベルの雛形($template)が無いので、レベルの値だけ書きます" -ForegroundColor Yellow
    }
    Set-ItemProperty -Path $zoneKey -Name CurrentLevel -Value $LEVEL_VALUE -Type DWord -ErrorAction Stop

    foreach ($s in $Sites) {
        if ($s.Kind -eq 'Domain') {
            # キー名の * はワイルドカード扱いされないように -Name と -LiteralPath で指定する
            $key = "$base\ZoneMap\Domains"
            if (-not (Test-Path -LiteralPath $key)) { New-Item -Path $key -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
            foreach ($leaf in @($s.Domain, $s.Sub) | Where-Object { $_ }) {
                if (-not (Test-Path -LiteralPath "$key\$leaf")) {
                    New-Item -Path $key -Name $leaf -Force -ErrorAction Stop | Out-Null
                }
                $key = "$key\$leaf"
            }
            New-ItemProperty -LiteralPath $key -Name $s.Scheme -Value $ZONE_TRUSTED -PropertyType DWord -Force -ErrorAction Stop | Out-Null
        } else {
            # IPアドレスは Ranges\RangeN に入れる(同じIPがあればそこに書く)
            $rangesKey = "$base\ZoneMap\Ranges"
            if (-not (Test-Path -LiteralPath $rangesKey)) { New-Item -Path $rangesKey -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
            $existing = Get-ChildItem $rangesKey | Where-Object { (Get-ItemProperty $_.PSPath).':Range' -eq $s.Domain } | Select-Object -First 1
            if ($existing) {
                $key = $existing.PSPath
            } else {
                $i = 1
                while (Test-Path "$rangesKey\Range$i") { $i++ }
                $key = "$rangesKey\Range$i"
                New-Item -Path $key -Force -ErrorAction Stop | Out-Null
                Set-ItemProperty -Path $key -Name ':Range' -Value $s.Domain -Type String -ErrorAction Stop
            }
            New-ItemProperty -LiteralPath $key -Name $s.Scheme -Value $ZONE_TRUSTED -PropertyType DWord -Force -ErrorAction Stop | Out-Null
        }
    }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== 信頼済みサイトの追加 ===' -ForegroundColor Cyan

if (-not (Test-Path $ListPath)) {
    Write-Host "一覧ファイルが見つかりません: $ListPath" -ForegroundColor Red
    Exit-Script 1
}
$sites = @(Get-Content -Path $ListPath -Encoding UTF8 |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and -not $_.StartsWith('#') } |
    ForEach-Object { ConvertTo-Site $_ } |
    Where-Object { $_ })
if ($sites.Count -eq 0) {
    Write-Host "一覧ファイルにサイトが書かれていません: $ListPath" -ForegroundColor Yellow
    Exit-Script 0
}

Write-Host "`n--- 追加するサイト ---" -ForegroundColor Cyan
$sites | ForEach-Object {
    $s = if ($_.Scheme -eq '*') { 'http と https' } else { $_.Scheme }
    Write-Host ("  {0}  ({1})" -f $_.Text, $s)
}
Write-Host '  ※ 先に「サーバーの確認 (https:) を必要とする」のチェックを外してから追加します'
Write-Host "  ※ 信頼済みサイトのセキュリティレベルを「$LEVEL_LABEL」にします"
Write-Host "`n  書き込み先1: 今のユーザー($env:USERNAME)"
Write-Host '  書き込み先2: 既定のユーザー(このあと初めてログオンするユーザー全員)'
if (-not (Read-YesNo "`n追加しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

$ng = $false

# 1. 今のユーザー
try {
    Set-TrustedSites 'HKCU:' $sites
    Write-Host "[OK] 今のユーザー($env:USERNAME)に追加しました" -ForegroundColor Green
} catch {
    Write-Host "[NG] 今のユーザーに追加できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 2. 既定のユーザー
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        Set-TrustedSites "Registry::HKEY_USERS\$HIVE_NAME" $sites
        Write-Host '[OK] 既定のユーザーに追加しました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] 既定のユーザーに追加できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

Write-Host "`nインターネットオプション →「セキュリティ」→「信頼済みサイト」→「サイト」で確認できます。" -ForegroundColor Cyan
if ($ng) { Exit-Script 1 }
Exit-Script 0
