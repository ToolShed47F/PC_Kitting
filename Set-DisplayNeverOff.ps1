<#
.SYNOPSIS
    キッティング用: 画面が勝手に消えないようにする(電源接続時・バッテリー駆動時の両方)。

.DESCRIPTION
    設定 →「システム」→「電源とバッテリー」→「画面とスリープ」の、画面に関するタイムアウトを全部「なし」にする。
    Windows 11 の新しい版では画面の項目が 2 段あるので、どちらにも当たるように次の 3 つを「なし」にしている。
      - 画面をオフにするまでの時間         (VIDEOIDLE)
      - ロック中に画面をオフにするまでの時間 (VIDEOCONLOCK)
      - 画面を暗くするまでの時間           (VIDEODIM)
    今使っている電源プランに設定する(PC全体に効く)。スリープの設定は変えない。

.EXAMPLE
    .\Set-DisplayNeverOff.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    デスクトップPCでもそのまま使える(バッテリー側の設定も書くが、影響はない)。
#>

$SUB_VIDEO = '7516b95f-f776-4464-8c53-06167f40cc99'
$SETTINGS = @(
    [pscustomobject]@{ Name = '画面をオフにする';           Guid = '3c0bc021-c8a8-4e07-a973-6b14cbcb2b7e' }   # VIDEOIDLE
    [pscustomobject]@{ Name = 'ロック中に画面をオフにする'; Guid = '8ec4b3a5-6868-48c2-be75-4f3044be88a7' }   # VIDEOCONLOCK
    [pscustomobject]@{ Name = '画面を暗くする';             Guid = '17aaa29b-8b43-4b94-aafe-35f64daaf1ee' }   # VIDEODIM
)

# 今の値(秒)を電源接続時・バッテリー駆動時の順で返す。この PC に無い設定なら $null
function Get-Timeout([string]$Guid) {
    $out = powercfg /qh SCHEME_CURRENT $SUB_VIDEO $Guid 2>$null
    if ($LASTEXITCODE -ne 0) { return $null }
    $hex = @($out | Select-String -Pattern '0x[0-9a-fA-F]{8}' -AllMatches |
             ForEach-Object { $_.Matches } | ForEach-Object { $_.Value })
    if ($hex.Count -lt 2) { return $null }
    return @([Convert]::ToInt32($hex[-2], 16), [Convert]::ToInt32($hex[-1], 16))
}

function Format-Timeout($Sec) {
    if ($null -eq $Sec) { return '-' }
    if ($Sec -eq 0) { return 'なし' }
    if ($Sec -lt 60) { return "$Sec 秒" }
    return "$([math]::Round($Sec / 60)) 分"
}

function Show-Timeouts {
    $SETTINGS | ForEach-Object {
        $v = Get-Timeout $_.Guid
        [pscustomobject]@{
            '項目'           = $_.Name
            '電源接続時'     = if ($v) { Format-Timeout $v[0] } else { '(この PC にはなし)' }
            'バッテリー駆動時' = if ($v) { Format-Timeout $v[1] } else { '' }
        }
    } | Format-Table -AutoSize | Out-Host
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    exit 1
}

Write-Host '=== 画面が勝手に消えないようにする(電源接続時・バッテリー駆動時) ===' -ForegroundColor Cyan
Write-Host "電源プラン: $((powercfg /getactivescheme) -join '')"
Write-Host "`n--- 変更前 ---"
Show-Timeouts

$ng = $false
foreach ($s in $SETTINGS) {
    $now = Get-Timeout $s.Guid
    if ($null -eq $now) { continue }
    if ($now[0] -eq 0 -and $now[1] -eq 0) { continue }
    powercfg /setacvalueindex SCHEME_CURRENT $SUB_VIDEO $s.Guid 0
    $ac = $LASTEXITCODE
    powercfg /setdcvalueindex SCHEME_CURRENT $SUB_VIDEO $s.Guid 0
    $dc = $LASTEXITCODE
    if ($ac -ne 0 -or $dc -ne 0) {
        Write-Host "[NG] $($s.Name)を「なし」にできませんでした" -ForegroundColor Red
        $ng = $true
    }
}
powercfg /setactive SCHEME_CURRENT

# 確認
$left = @($SETTINGS | Where-Object {
    $v = Get-Timeout $_.Guid
    $v -and ($v[0] -ne 0 -or $v[1] -ne 0)
})
Write-Host "--- 変更後 ---"
Show-Timeouts

if ($ng -or $left.Count -gt 0) {
    Write-Host '[NG] 「なし」になっていない項目があります' -ForegroundColor Red
    exit 1
}
Write-Host '[OK] 画面のタイムアウトをすべて「なし」にしました(スリープの設定は変えていません)' -ForegroundColor Green
exit 0
