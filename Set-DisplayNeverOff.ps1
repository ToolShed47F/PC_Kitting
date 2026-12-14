<#
.SYNOPSIS
    キッティング用(ノートPC): 電源接続時もバッテリー駆動時も「画面をオフにする」を「なし」にする。

.DESCRIPTION
    設定 →「システム」→「電源とバッテリー」→「画面とスリープ」の
    「電源接続時に画面をオフにする」「バッテリー駆動時に画面をオフにする」を「なし」にするのと同じ。
    今使っている電源プランに設定する(PC全体に効く)。スリープの設定は変えない。

.EXAMPLE
    .\Set-DisplayNeverOff.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
#>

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

# 今の「画面をオフにする」の時間(秒)を [AC, DC] で返す
function Get-DisplayTimeout {
    $out = powercfg /query SCHEME_CURRENT SUB_VIDEO VIDEOIDLE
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

Write-Host '=== 画面をオフにしない(電源接続時・バッテリー駆動時) ===' -ForegroundColor Cyan

$plan = (powercfg /getactivescheme) -join ''
Write-Host "  電源プラン: $plan"
$before = Get-DisplayTimeout
Write-Host "  今の設定: 電源接続時 $(Format-Timeout $before[0]) / バッテリー駆動時 $(Format-Timeout $before[1])"
Write-Host '  → どちらも「なし」にします(スリープの設定は変えません)'

if (-not (Read-YesNo "`n設定しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

powercfg /change monitor-timeout-ac 0
$ac = $LASTEXITCODE
powercfg /change monitor-timeout-dc 0
$dc = $LASTEXITCODE

$after = Get-DisplayTimeout
Write-Host "`n  設定後: 電源接続時 $(Format-Timeout $after[0]) / バッテリー駆動時 $(Format-Timeout $after[1])"
if ($ac -eq 0 -and $dc -eq 0 -and $after -and $after[0] -eq 0 -and $after[1] -eq 0) {
    Write-Host '[OK] どちらも「なし」にしました' -ForegroundColor Green
    Exit-Script 0
} else {
    Write-Host '[NG] 設定できませんでした' -ForegroundColor Red
    Exit-Script 1
}
