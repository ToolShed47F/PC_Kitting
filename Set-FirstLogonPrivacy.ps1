<#
.SYNOPSIS
    キッティング用: 初回ログオン時のプライバシー設定ウィザードと「こんにちは」アニメーションを出さず、
    ウィザードの各項目をオフにする。

.DESCRIPTION
    PC全体の設定(ポリシー)と、ユーザーごとの「エクスペリエンスの調整」を書き込む。
    ユーザーごとの分は、今のユーザーと既定のユーザー(このあと初めてログオンするユーザー全員)の2か所に書く。

    | 項目                         | オフにする設定 |
    | プライバシー設定ウィザード     | 出さない |
    | 「こんにちは」アニメーション   | 出さない |
    | 位置情報                     | オフ |
    | デバイスの検索               | オフ |
    | 診断データ                   | 必須のみ |
    | 手書きと入力の改善           | オフ |
    | 広告ID                       | オフ |
    | エクスペリエンスの調整        | オフ(ユーザーごと) |

.EXAMPLE
    .\Set-FirstLogonPrivacy.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$POL = 'HKLM:\SOFTWARE\Policies\Microsoft'

# PC全体の設定(キー, 名前, 値, 説明)
$MACHINE = @(
    @("$POL\Windows\OOBE",                 'DisablePrivacyExperience',   1, 'プライバシー設定ウィザードを出さない'),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System', 'EnableFirstLogonAnimation', 0, '「こんにちは」アニメーションを出さない'),
    @("$POL\Windows\LocationAndSensors",   'DisableLocation',            1, '位置情報をオフ'),
    @("$POL\FindMyDevice",                 'AllowFindMyDevice',          0, 'デバイスの検索をオフ'),
    @("$POL\Windows\DataCollection",       'AllowTelemetry',             1, '診断データを必須のみ'),
    @("$POL\InputPersonalization",         'AllowInputPersonalization',  0, '手書きと入力の改善をオフ'),
    @("$POL\Windows\AdvertisingInfo",      'DisabledByGroupPolicy',      1, '広告IDをオフ')
)
# ユーザーごとの設定(HKCU からの相対キー, 名前, 値, 説明)
$USER_KEY = 'Software\Policies\Microsoft\Windows\CloudContent'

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

function Set-DwordValue([string]$Key, [string]$Name, [int]$Value) {
    if (-not (Test-Path -LiteralPath $Key)) { New-Item -Path $Key -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    Set-ItemProperty -LiteralPath $Key -Name $Name -Value $Value -Type DWord -ErrorAction Stop
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== 初回ログオンのウィザードとプライバシー設定 ===' -ForegroundColor Cyan
Write-Host "`n--- この内容で設定します ---" -ForegroundColor Cyan
$MACHINE | ForEach-Object { Write-Host "  $($_[3])" }
Write-Host '  エクスペリエンスの調整をオフ(今のユーザーと、このあと初めてログオンするユーザー全員)'
if (-not (Read-YesNo "`n設定しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

$ng = $false

# 1. PC全体
foreach ($m in $MACHINE) {
    try {
        Set-DwordValue $m[0] $m[1] $m[2]
        Write-Host "[OK] $($m[3])" -ForegroundColor Green
    } catch {
        Write-Host "[NG] $($m[3]): $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}

# 2. エクスペリエンスの調整(今のユーザー)
try {
    Set-DwordValue "HKCU:\$USER_KEY" 'DisableTailoredExperiencesWithDiagnosticData' 1
    Write-Host "[OK] エクスペリエンスの調整をオフ(今のユーザー: $env:USERNAME)" -ForegroundColor Green
} catch {
    Write-Host "[NG] エクスペリエンスの調整(今のユーザー): $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 3. エクスペリエンスの調整(既定のユーザー)
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        Set-DwordValue "Registry::HKEY_USERS\$HIVE_NAME\$USER_KEY" 'DisableTailoredExperiencesWithDiagnosticData' 1
        Write-Host '[OK] エクスペリエンスの調整をオフ(このあと初めてログオンするユーザー)' -ForegroundColor Green
    } catch {
        Write-Host "[NG] エクスペリエンスの調整(既定のユーザー): $($_.Exception.Message)" -ForegroundColor Red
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

Write-Host "`n確認: 設定 →「プライバシーとセキュリティ」で、各項目が「組織によって管理されています」でオフになっていればOK。" -ForegroundColor Cyan
Write-Host '反映されないときは再起動してください。' -ForegroundColor Cyan
if ($ng) { Exit-Script 1 }
Exit-Script 0
