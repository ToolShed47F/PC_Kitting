<#
.SYNOPSIS
    キッティング用: スタートメニューの「モバイルデバイス」(スマホ連携のパネル)をオフにする。

.DESCRIPTION
    設定 →「個人用設定」→「スタート」→「スタートメニューにモバイルデバイスを表示」をオフにするのと同じ。
    中身は次のレジストリを 0 にしている(ユーザーごとの設定)。
      HKCU\Software\Microsoft\Windows\CurrentVersion\Start\Companions\Microsoft.YourPhone_8wekyb3d8bbwe
        IsEnabled (DWORD) = 0

    この機能がまだ来ていないPC(更新前のPC)でも、先に 0 を書いておけば、あとで更新が来てもオフのまま。
    管理者として実行したときは、これから作るユーザー用の既定の設定(C:\Users\Default)にも書くので、
    このあと初めてログオンするユーザーもオフになる。

.EXAMPLE
    .\181-Disable-StartMobileDevice.ps1

.NOTES
    実行したユーザーに効く。すでにスタートメニューに出ている場合は、サインアウトし直すと消える。
#>

$SUB_KEY = 'Software\Microsoft\Windows\CurrentVersion\Start\Companions\Microsoft.YourPhone_8wekyb3d8bbwe'
$ng = $false

function Set-Off([string]$Root, [string]$Label) {
    $path = "$Root\$SUB_KEY"
    try {
        $now = (Get-ItemProperty -Path $path -Name IsEnabled -ErrorAction SilentlyContinue).IsEnabled
        if ($now -eq 0) {
            Write-Host "$($Label): すでにオフになっています。変更は不要です。" -ForegroundColor Green
            return $true
        }
        if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
        New-ItemProperty -Path $path -Name IsEnabled -PropertyType DWord -Value 0 -Force -ErrorAction Stop | Out-Null
        Write-Host "[OK] $($Label): オフにしました" -ForegroundColor Green
        return $true
    } catch {
        Write-Host "[NG] $($Label): オフにできませんでした: $($_.Exception.Message)" -ForegroundColor Red
        return $false
    }
}

Write-Host '=== スタートメニューのモバイルデバイスをオフにする ===' -ForegroundColor Cyan

# 実行したユーザー
if (-not (Set-Off 'HKCU:' "今のユーザー($env:USERNAME)")) { $ng = $true }

# 管理者なら、これから作るユーザー用の既定の設定にも書く
$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if ($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    $hive = Join-Path $env:SystemDrive 'Users\Default\NTUSER.DAT'
    if (Test-Path $hive) {
        $mount = 'HKU\KittingDefaultUser'
        & reg.exe load $mount $hive | Out-Null
        if ($LASTEXITCODE -eq 0) {
            try {
                if (-not (Set-Off 'Registry::HKEY_USERS\KittingDefaultUser' 'これから作るユーザー(既定の設定)')) { $ng = $true }
            } finally {
                [GC]::Collect()
                [GC]::WaitForPendingFinalizers()
                & reg.exe unload $mount | Out-Null
            }
        } else {
            Write-Host '[NG] これから作るユーザー(既定の設定)を開けませんでした' -ForegroundColor Red
            $ng = $true
        }
    }
} else {
    Write-Host '管理者ではないので、これから作るユーザーの分は変えていません。' -ForegroundColor Yellow
}

if ($ng) { exit 1 }
exit 0
