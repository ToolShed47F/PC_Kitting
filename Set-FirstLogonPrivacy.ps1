<#
.SYNOPSIS
    キッティング用: 初回ログオン時のプライバシー設定ウィザードと「こんにちは」アニメーションを出さず、
    ウィザードの各項目をオフにする(手作業でウィザードの項目を全部オフにしたのと同じ状態)。

.DESCRIPTION
    各項目は、設定画面でオフにしたときと同じ場所に書く。会社の管理用の設定(ポリシー)は使わないので、
    設定画面に「組織によって管理されています」は出ず、使う人があとから変えられる。

    | 項目                         | 設定 | 範囲 |
    | プライバシー設定ウィザード     | 出さない | PC全体 |
    | 「こんにちは」アニメーション   | 出さない | PC全体 |
    | 位置情報                     | オフ | PC全体 |
    | デバイスの検索               | オフ | PC全体 |
    | 診断データ                   | 必須のみ | PC全体 |
    | 手書き入力とタイピングの改善   | オフ | ユーザーごと |
    | 広告ID                       | オフ | ユーザーごと |
    | エクスペリエンスの調整        | オフ | ユーザーごと |

    ユーザーごとの分は、今のユーザーと既定のユーザー(このあと初めてログオンするユーザー全員)の2か所に書く。
    前のバージョンで書いた管理用の設定(ポリシー)が残っていれば消す。

.EXAMPLE
    .\Set-FirstLogonPrivacy.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$POL = 'HKLM:\SOFTWARE\Policies\Microsoft'

# PC全体(キー, 名前, 値, 種類, 説明)
$MACHINE = @(
    @("$POL\Windows\OOBE", 'DisablePrivacyExperience', 1, 'DWord', 'プライバシー設定ウィザードを出さない'),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System', 'EnableFirstLogonAnimation', 0, 'DWord', '「こんにちは」アニメーションを出さない'),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location', 'Value', 'Deny', 'String', '位置情報をオフ'),
    @('HKLM:\SOFTWARE\Microsoft\MdmCommon\SettingValues', 'LocationSyncEnabled', 0, 'DWord', 'デバイスの検索をオフ'),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection', 'AllowTelemetry', 1, 'DWord', '診断データを必須のみ'),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection', 'MaxTelemetryAllowed', 1, 'DWord', '(診断データ: 必須のみ)')
)

# ユーザーごと(HKCU からの相対キー, 名前, 値, 説明)
$USER = @(
    @('Software\Microsoft\Input\TIPC', 'Enabled', 0, '手書き入力とタイピングの改善をオフ'),
    @('Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo', 'Enabled', 0, '広告IDをオフ'),
    @('Software\Microsoft\Windows\CurrentVersion\Privacy', 'TailoredExperiencesWithDiagnosticDataEnabled', 0, 'エクスペリエンスの調整をオフ')
)

# 前のバージョンで書いた管理用の設定(残っていれば消す)
$OLD_MACHINE_POLICIES = @(
    @("$POL\Windows\LocationAndSensors", 'DisableLocation'),
    @("$POL\FindMyDevice", 'AllowFindMyDevice'),
    @("$POL\Windows\DataCollection", 'AllowTelemetry'),
    @("$POL\InputPersonalization", 'AllowInputPersonalization'),
    @("$POL\Windows\AdvertisingInfo", 'DisabledByGroupPolicy')
)
$OLD_USER_POLICY = @('Software\Policies\Microsoft\Windows\CloudContent', 'DisableTailoredExperiencesWithDiagnosticData')

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Set-RegValue([string]$Key, [string]$Name, $Value, [string]$Type) {
    if (-not (Test-Path -LiteralPath $Key)) { New-Item -Path $Key -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    Set-ItemProperty -LiteralPath $Key -Name $Name -Value $Value -Type $Type -ErrorAction Stop
}

function Set-UserValues([string]$Root, [string]$Label) {
    foreach ($u in $USER) {
        try {
            Set-RegValue "$Root\$($u[0])" $u[1] $u[2] 'DWord'
            Write-Host "[OK] $($u[3])($Label)" -ForegroundColor Green
        } catch {
            Write-Host "[NG] $($u[3])($Label): $($_.Exception.Message)" -ForegroundColor Red
            $script:ng = $true
        }
    }
    Remove-ItemProperty -LiteralPath "$Root\$($OLD_USER_POLICY[0])" -Name $OLD_USER_POLICY[1] -ErrorAction SilentlyContinue
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== 初回ログオンのウィザードとプライバシー設定 ===' -ForegroundColor Cyan

$script:ng = $false

# 1. 前のバージョンの管理用の設定を消す
foreach ($o in $OLD_MACHINE_POLICIES) {
    Remove-ItemProperty -LiteralPath $o[0] -Name $o[1] -ErrorAction SilentlyContinue
}

# 2. PC全体
foreach ($m in $MACHINE) {
    try {
        Set-RegValue $m[0] $m[1] $m[2] $m[3]
        if (-not $m[4].StartsWith('(')) { Write-Host "[OK] $($m[4])" -ForegroundColor Green }
    } catch {
        Write-Host "[NG] $($m[4]): $($_.Exception.Message)" -ForegroundColor Red
        $script:ng = $true
    }
}

# 3. ユーザーごと(今のユーザー)
Set-UserValues 'HKCU:' "今のユーザー: $env:USERNAME"

# 4. ユーザーごと(既定のユーザー)
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $script:ng = $true
} else {
    try {
        Set-UserValues "Registry::HKEY_USERS\$HIVE_NAME" 'このあと初めてログオンするユーザー'
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

Write-Host "`n確認: 設定 →「プライバシーとセキュリティ」で、各項目がオフになっていればOK(「組織によって管理されています」は出ない)。" -ForegroundColor Cyan
Write-Host '反映されないときは再起動してください。' -ForegroundColor Cyan
if ($script:ng) { Exit-Script 1 }
Exit-Script 0
