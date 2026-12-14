<#
.SYNOPSIS
    キッティング用: スタートメニューの「すべて」(すべてのアプリ)を一覧表示にする。

.DESCRIPTION
    スタート →「すべて」の右上の表示切り替えで「一覧」を選ぶのと同じ。
    ユーザーごとの設定なので、次の2か所に書き込む。
      - 今ログオンしているユーザー(すぐにスタートメニューを再起動して反映)
      - 既定のユーザー(C:\Users\Default)… このあと初めてログオンするユーザー全員に引き継がれる

.EXAMPLE
    .\Set-StartMenuList.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$START_KEY   = 'Software\Microsoft\Windows\CurrentVersion\Explorer\Start'
$VIEW_LIST   = 2   # 0 = カテゴリ / 1 = グリッド / 2 = 一覧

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

function Set-ViewMode([string]$Key) {
    if (-not (Test-Path -LiteralPath $Key)) { New-Item -Path $Key -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    Set-ItemProperty -LiteralPath $Key -Name AllAppsViewMode -Value $VIEW_LIST -Type DWord -ErrorAction Stop
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== スタートメニューの「すべて」を一覧表示にする ===' -ForegroundColor Cyan
Write-Host "  書き込み先1: 今のユーザー($env:USERNAME)"
Write-Host '  書き込み先2: 既定のユーザー(このあと初めてログオンするユーザー全員)'
if (-not (Read-YesNo "`n設定しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

$ng = $false

# 1. 今のユーザー
try {
    Set-ViewMode "HKCU:\$START_KEY"
    # 自分のセッションのスタートメニューだけ再起動して反映する
    $mySession = (Get-Process -Id $PID).SessionId
    Get-Process StartMenuExperienceHost -ErrorAction SilentlyContinue |
        Where-Object SessionId -eq $mySession | Stop-Process -Force -ErrorAction SilentlyContinue
    Write-Host "[OK] 今のユーザー($env:USERNAME)を一覧表示にしました" -ForegroundColor Green
} catch {
    Write-Host "[NG] 今のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 2. 既定のユーザー
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        Set-ViewMode "Registry::HKEY_USERS\$HIVE_NAME\$START_KEY"
        Write-Host '[OK] 既定のユーザーを一覧表示にしました' -ForegroundColor Green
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
Exit-Script 0
