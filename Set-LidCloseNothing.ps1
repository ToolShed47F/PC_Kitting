<#
.SYNOPSIS
    キッティング用(ノートPC): ふたを閉じたときの動作を、電源接続時もバッテリー駆動時も「何もしない」にする。

.DESCRIPTION
    コントロールパネル →「電源オプション」→「カバーを閉じたときの動作の選択」→
    「カバーを閉じたときの動作」を、バッテリ駆動・電源に接続の両方とも「何もしない」にするのと同じ。
    今使っている電源プランに設定する(PC全体に効く)。

.EXAMPLE
    .\Set-LidCloseNothing.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
#>

$ACTION_JA = @{ 0 = '何もしない'; 1 = 'スリープ状態'; 2 = '休止状態'; 3 = 'シャットダウン' }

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

# 今の「ふたを閉じたときの動作」を [AC, DC] で返す
function Get-LidAction {
    $out = powercfg /query SCHEME_CURRENT SUB_BUTTONS LIDACTION
    # 出力の最後の2つの 0x.. が「電源接続時」「バッテリー駆動時」の値
    $hex = @($out | Select-String -Pattern '0x[0-9a-fA-F]{8}' -AllMatches |
             ForEach-Object { $_.Matches } | ForEach-Object { $_.Value })
    if ($hex.Count -lt 2) { return $null }
    return @([Convert]::ToInt32($hex[-2], 16), [Convert]::ToInt32($hex[-1], 16))
}

function Format-Action($v) {
    if ($null -eq $v) { return '不明' }
    $t = $ACTION_JA[[int]$v]
    if ($t) { return $t } else { return "不明($v)" }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== ふたを閉じたときの動作を「何もしない」にする ===' -ForegroundColor Cyan

$before = Get-LidAction
if (-not $before) {
    Write-Host 'ふたの設定が見つかりません(ノートPCではない可能性があります)。' -ForegroundColor Yellow
    Exit-Script 1
}
Write-Host "  電源プラン: $((powercfg /getactivescheme) -join '')"
Write-Host "  今の設定: 電源接続時 $(Format-Action $before[0]) / バッテリー駆動時 $(Format-Action $before[1])"
Write-Host '  → どちらも「何もしない」にします'

if (-not (Read-YesNo "`n設定しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

powercfg /setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0
$ac = $LASTEXITCODE
powercfg /setdcvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0
$dc = $LASTEXITCODE
powercfg /setactive SCHEME_CURRENT   # 変更を反映する

$after = Get-LidAction
Write-Host "`n  設定後: 電源接続時 $(Format-Action $after[0]) / バッテリー駆動時 $(Format-Action $after[1])"
if ($ac -eq 0 -and $dc -eq 0 -and $after -and $after[0] -eq 0 -and $after[1] -eq 0) {
    Write-Host '[OK] どちらも「何もしない」にしました' -ForegroundColor Green
    Exit-Script 0
} else {
    Write-Host '[NG] 設定できませんでした' -ForegroundColor Red
    Exit-Script 1
}
