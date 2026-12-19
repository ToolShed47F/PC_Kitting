<#
.SYNOPSIS
    Windows Update の「その他の Microsoft 製品の更新プログラムを受け取る」をオンにする。

.DESCRIPTION
    設定 →「Windows Update」→「詳細オプション」→
    一番上の「その他の Microsoft 製品の更新プログラムを受け取る」
    (Receive updates for other Microsoft products)をオンにするのと同じ。
    設定アプリでオンにしたときと同じく、次の2つを行う:
      1) Microsoft Update サービスを Windows Update に登録する
         (Windows に最初から入っている Microsoft.Update.ServiceManager を使う)
      2) 設定アプリのスイッチの状態(AllowMUUpdateService)を 1 にする
    Office などの更新も Windows Update で入るようになるので、
    Windows Update(60)より前に実行する。

.NOTES
    管理者として開いたPowerShellで実行すること。インターネット接続が必要。
    オフに戻す場合:
      (New-Object -ComObject Microsoft.Update.ServiceManager).RemoveService('7971f918-a847-4430-9279-4a52d1efe18d')
      Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' -Name AllowMUUpdateService -Value 0
#>
#requires -RunAsAdministrator

# Microsoft Update サービスの ID(Microsoft が決めている固定の値)
$MU_SERVICE_ID = '7971f918-a847-4430-9279-4a52d1efe18d'
# 設定アプリのスイッチの状態が入っている場所
$UX_KEY = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'

function Exit-Script([int]$Code) {
    exit $Code
}

# Microsoft Update が Windows Update に登録されているか
function Test-MURegistered {
    $sm = New-Object -ComObject Microsoft.Update.ServiceManager
    foreach ($s in $sm.Services) {
        if ($s.ServiceID -eq $MU_SERVICE_ID -and $s.IsRegisteredWithAU) { return $true }
    }
    return $false
}

# 設定アプリのスイッチの状態(1 = オン)
function Get-UXSwitch {
    $v = (Get-ItemProperty -Path $UX_KEY -Name AllowMUUpdateService -ErrorAction SilentlyContinue).AllowMUUpdateService
    if ($null -eq $v) { return 0 } else { return [int]$v }
}

function Format-OnOff([bool]$b) { if ($b) { 'オン' } else { 'オフ' } }

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== その他の Microsoft 製品の更新プログラムを受け取る ===' -ForegroundColor Cyan

$beforeReg = Test-MURegistered
$beforeUX  = (Get-UXSwitch) -eq 1
Write-Host "  今の状態: Microsoft Update の登録 $(Format-OnOff $beforeReg) / 設定アプリのスイッチ $(Format-OnOff $beforeUX)"

# 1) Microsoft Update サービスを登録する
#    7 = 後で登録できるよう予約 + 今すぐオンラインで登録 + 自動更新(Windows Update)に登録
if (-not $beforeReg) {
    Write-Host 'Microsoft Update を登録しています(少しかかることがあります)...'
    try {
        $sm = New-Object -ComObject Microsoft.Update.ServiceManager
        [void]$sm.AddService2($MU_SERVICE_ID, 7, '')
    } catch {
        Write-Host "[NG] Microsoft Update を登録できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host '     インターネットにつながっているか確認してください。' -ForegroundColor Red
        Exit-Script 1
    }
}

# 2) 設定アプリのスイッチをオンにする
try {
    if (-not (Test-Path $UX_KEY)) { New-Item -Path $UX_KEY -Force | Out-Null }
    New-ItemProperty -Path $UX_KEY -Name AllowMUUpdateService -PropertyType DWord -Value 1 -Force | Out-Null
} catch {
    Write-Host "[NG] 設定アプリのスイッチをオンにできませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

$afterReg = Test-MURegistered
$afterUX  = (Get-UXSwitch) -eq 1
Write-Host "`n  設定後: Microsoft Update の登録 $(Format-OnOff $afterReg) / 設定アプリのスイッチ $(Format-OnOff $afterUX)"

if ($afterReg -and $afterUX) {
    if ($beforeReg -and $beforeUX) {
        Write-Host '[OK] 「その他の Microsoft 製品の更新プログラムを受け取る」はすでにオンでした' -ForegroundColor Green
    } else {
        Write-Host '[OK] 「その他の Microsoft 製品の更新プログラムを受け取る」をオンにしました' -ForegroundColor Green
    }
    Write-Host '     設定アプリを開いていた場合は、一度閉じて開き直すと表示が変わります。'
    Exit-Script 0
} else {
    Write-Host '[NG] オンにできませんでした' -ForegroundColor Red
    Exit-Script 1
}
