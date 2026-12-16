<#
.SYNOPSIS
    キッティング用: 電源接続時もバッテリー駆動時も「スリープ状態にする」を「なし」にする。

.DESCRIPTION
    設定 →「システム」→「電源とバッテリー」→「画面とスリープ」の
    「電源接続時に、次の時間が経過した後にデバイスをスリープ状態にする」
    「バッテリー駆動時に、次の時間が経過した後にデバイスをスリープ状態にする」を「なし」にするのと同じ。
    今使っている電源プランに設定する(PC全体に効く)。
    デスクトップPC(バッテリーなし)でも使える。その場合は電源接続時の設定が効く。

.EXAMPLE
    .\40-Set-SleepNever.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
#>

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

# 今の「スリープ状態にする」の時間(秒)を [AC, DC] で返す
function Get-SleepTimeout {
    $out = powercfg /query SCHEME_CURRENT SUB_SLEEP STANDBYIDLE
    # 出力の最後の2つの 0x.. が「電源接続時」「バッテリー駆動時」の値
    $hex = @($out | Select-String -Pattern '0x[0-9a-fA-F]{8}' -AllMatches |
             ForEach-Object { $_.Matches } | ForEach-Object { $_.Value })
    if ($hex.Count -lt 2) { return $null }
    return @([Convert]::ToInt32($hex[-2], 16), [Convert]::ToInt32($hex[-1], 16))
}

function Format-Timeout($Sec) {
    if ($null -eq $Sec) { return '不明' }
    if ($Sec -eq 0) { return 'なし' }
    return "$([math]::Round($Sec / 60)) 分"
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== スリープしない(電源接続時・バッテリー駆動時) ===' -ForegroundColor Cyan

Write-Host "  電源プラン: $((powercfg /getactivescheme) -join '')"
$before = Get-SleepTimeout
if (-not $before) {
    Write-Host 'スリープの設定が見つかりません。' -ForegroundColor Yellow
    Exit-Script 1
}
Write-Host "  今の設定: 電源接続時 $(Format-Timeout $before[0]) / バッテリー駆動時 $(Format-Timeout $before[1])"
Write-Host '  → どちらも「なし」にします'


powercfg /change standby-timeout-ac 0
$ac = $LASTEXITCODE
powercfg /change standby-timeout-dc 0
$dc = $LASTEXITCODE

$after = Get-SleepTimeout
Write-Host "`n  設定後: 電源接続時 $(Format-Timeout $after[0]) / バッテリー駆動時 $(Format-Timeout $after[1])"
if ($ac -eq 0 -and $dc -eq 0 -and $after -and $after[0] -eq 0 -and $after[1] -eq 0) {
    Write-Host '[OK] どちらも「なし」にしました' -ForegroundColor Green
    Exit-Script 0
} else {
    Write-Host '[NG] 設定できませんでした' -ForegroundColor Red
    Exit-Script 1
}
