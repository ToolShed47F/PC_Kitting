<#
.SYNOPSIS
    キッティング用: 指定したアプリのタスクトレイのアイコンを「常に表示」(オン)にする。

.DESCRIPTION
    設定 →「個人用設定」→「タスクバー」→「その他のシステム トレイ アイコン」で
    アプリのスイッチをオンにするのと同じ。
    Windows 11 はこの設定をアプリごとに
      HKCU:\Control Panel\NotifyIconSettings\<番号>
    に持っていて、値 IsPromoted が 1 だと「常に表示」になる。
    ExecutablePath (アプリのexeの場所)を見て、指定したアプリのキーを探してオンにする。

    アプリは exe の名前で指定する(例: Teams.exe)。「.exe」は省略してもよい。
    -Apps で指定しなければ、このスクリプトと同じフォルダの TrayApps.txt を読む
    (1行に1つ。# で始まる行と空行は無視)。

    この一覧には、アプリが一度起動してトレイにアイコンを出したあとで載る。
    まだ載っていないアプリは「見つからない」と表示するので、
    アプリを一度起動してからもう一度実行する。

.PARAMETER Apps
    常に表示にするアプリの exe 名。複数指定できる。

.PARAMETER List
    今登録されているアプリと、今の表示設定を一覧で出すだけ(何も変えない)。

.PARAMETER RestartExplorer
    設定したあとエクスプローラーを再起動して、すぐ見た目に反映させる。

.EXAMPLE
    .\300-Set-TrayIconsAlwaysShow.ps1
    TrayApps.txt に書いたアプリを常に表示にする。

.EXAMPLE
    .\300-Set-TrayIconsAlwaysShow.ps1 -Apps Teams.exe, OneDrive

.EXAMPLE
    .\300-Set-TrayIconsAlwaysShow.ps1 -List

.NOTES
    設定はユーザーごと。設定したいユーザーでログインして、普通に開いたPowerShellで実行する
    (管理者として実行は不要。別のユーザーの資格情報で「管理者として実行」すると、そのユーザーの設定になる)。
#>

param(
    [string[]]$Apps,
    [switch]$List,
    [switch]$RestartExplorer
)

function Exit-Script([int]$Code) {
    exit $Code
}

$root = 'HKCU:\Control Panel\NotifyIconSettings'

# 登録されているアプリを全部読む
function Get-TrayEntries {
    if (-not (Test-Path $root)) { return @() }
    Get-ChildItem $root | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath
        [pscustomobject]@{
            Key        = $_.PSPath
            Path       = [string]$p.ExecutablePath
            # ExecutablePath は {GUID}\Teams\Teams.exe のような形のことがあるので、最後の名前だけ取り出す
            Exe        = if ($p.ExecutablePath) { Split-Path ([string]$p.ExecutablePath) -Leaf } else { '' }
            IsPromoted = ($p.IsPromoted -eq 1)
        }
    }
}

function Format-State([bool]$On) {
    if ($On) { return '常に表示' } else { return '非表示' }
}

Write-Host '=== タスクトレイのアイコンを常に表示 ===' -ForegroundColor Cyan

$entries = @(Get-TrayEntries)

if ($List) {
    if ($entries.Count -eq 0) {
        Write-Host '登録されているアプリがありません。' -ForegroundColor Yellow
        Exit-Script 0
    }
    $entries | Sort-Object Exe | ForEach-Object {
        Write-Host ("  [{0}] {1}  ({2})" -f (Format-State $_.IsPromoted), $_.Exe, $_.Path)
    }
    Exit-Script 0
}

# 対象のアプリを決める
if (-not $Apps -or $Apps.Count -eq 0) {
    $listFile = Join-Path $PSScriptRoot 'TrayApps.txt'
    if (-not (Test-Path $listFile)) {
        Write-Host "-Apps で指定するか、$listFile にアプリの exe 名を書いてください。" -ForegroundColor Red
        Exit-Script 1
    }
    $Apps = @(Get-Content $listFile -Encoding UTF8 |
              ForEach-Object { $_.Trim() } |
              Where-Object { $_ -and -not $_.StartsWith('#') })
}
if ($Apps.Count -eq 0) {
    Write-Host '対象のアプリが1つもありません。' -ForegroundColor Red
    Exit-Script 1
}

$ok = 0
$ng = 0
$changed = $false

foreach ($app in $Apps) {
    $name = $app.Trim()
    if ($name -notmatch '\.exe$') { $name = "$name.exe" }

    $hits = @($entries | Where-Object { $_.Exe -ieq $name })
    if ($hits.Count -eq 0) {
        Write-Host "  [見つからない] $name : まだ一覧に載っていません(アプリを一度起動してから再実行)" -ForegroundColor Yellow
        $ng++
        continue
    }

    # 同じアプリが複数登録されていることがある(場所違い・バージョン違い)ので全部オンにする
    $failed = $false
    foreach ($h in $hits) {
        if ($h.IsPromoted) {
            Write-Host "  [そのまま] $name : すでに常に表示  ($($h.Path))"
        } else {
            try {
                Set-ItemProperty -Path $h.Key -Name IsPromoted -Value 1 -Type DWord -ErrorAction Stop
                Write-Host "  [変更] $name : 非表示 → 常に表示  ($($h.Path))" -ForegroundColor Green
                $changed = $true
            } catch {
                Write-Host "  [NG] $name : 設定できませんでした ($($_.Exception.Message))" -ForegroundColor Red
                $failed = $true
            }
        }
    }
    if ($failed) { $ng++ } else { $ok++ }
}

if ($changed -and $RestartExplorer) {
    Write-Host "`n  エクスプローラーを再起動します..."
    Stop-Process -Name explorer -Force
    Start-Sleep -Seconds 2
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer }
}

Write-Host ''
if ($ng -eq 0) {
    Write-Host "[OK] $ok 個のアプリを常に表示にしました" -ForegroundColor Green
    Exit-Script 0
} else {
    Write-Host "[NG] $ok 個できました / $ng 個できませんでした" -ForegroundColor Red
    Exit-Script 1
}
