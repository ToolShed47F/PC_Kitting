<#
.SYNOPSIS
    キッティング用: ディスプレイの拡大率(拡大縮小)を 100% にする。

.DESCRIPTION
    ノートPCなどで既定が 125% や 150% になっているものを 100% にする。
    「カスタム スケーリング」の仕組み(Control Panel\Desktop の LogPixels = 96)を使うので、
    つながっているディスプレイ全部が 100% になる。
    拡大率はユーザーごとの設定なので、次の2か所に書き込む。
      - 今ログオンしているユーザー
      - 既定のユーザー(C:\Users\Default)… このあと初めてログオンするユーザー全員に引き継がれる

.EXAMPLE
    .\Set-DisplayScale100.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    反映はサインアウト/サインイン後。使用者ユーザーが初めてログオンする前に実行すること。
    設定画面の「拡大縮小」には「カスタム倍率が設定されています」と出る(100% で正しく効いている)。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$DPI_100     = 96   # 100% = 96 / 125% = 120 / 150% = 144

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

function Set-Scale100([string]$Root) {
    $key = "$Root\Control Panel\Desktop"
    if (-not (Test-Path -LiteralPath $key)) { New-Item -Path $key -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    Set-ItemProperty -LiteralPath $key -Name LogPixels      -Value $DPI_100 -Type DWord -ErrorAction Stop
    Set-ItemProperty -LiteralPath $key -Name Win8DpiScaling -Value 1        -Type DWord -ErrorAction Stop
    # ディスプレイごとの拡大率が残っていると、そちらが使われることがあるので消す
    if (Test-Path -LiteralPath "$key\PerMonitorSettings") {
        Remove-Item -LiteralPath "$key\PerMonitorSettings" -Recurse -Force -ErrorAction Stop
    }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== ディスプレイの拡大率を 100% にする ===' -ForegroundColor Cyan
Write-Host "  書き込み先1: 今のユーザー($env:USERNAME)"
Write-Host '  書き込み先2: 既定のユーザー(このあと初めてログオンするユーザー全員)'
Write-Host '  反映はサインアウト/サインイン後です。'
if (-not (Read-YesNo "`n設定しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

$ng = $false

try {
    Set-Scale100 'HKCU:'
    Write-Host "[OK] 今のユーザー($env:USERNAME)を 100% にしました" -ForegroundColor Green
} catch {
    Write-Host "[NG] 今のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        Set-Scale100 "Registry::HKEY_USERS\$HIVE_NAME"
        Write-Host '[OK] 既定のユーザーを 100% にしました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] 既定のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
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

if ($ng) { Exit-Script 1 }
if (Read-YesNo "`n今すぐサインアウトして反映しますか?(開いているものは保存してから)") { logoff.exe }
Exit-Script 0
