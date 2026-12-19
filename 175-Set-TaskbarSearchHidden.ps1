<#
.SYNOPSIS
    キッティング用: タスクバーの検索(検索ボックス / 検索アイコン)を非表示にする。

.DESCRIPTION
    タスクバーを右クリック →「タスクバーの設定」→「検索」を「非表示」にするのと同じ。
    使う人はあとから設定画面で戻せる(固定はしない)。
    ユーザーごとの設定なので、次の2か所に書き込む。
      - 今ログオンしているユーザー(エクスプローラーを再起動してすぐ反映)
      - 既定のユーザー(C:\Users\Default)… このあと初めてログオンするユーザー全員に引き継がれる

.EXAMPLE
    .\175-Set-TaskbarSearchHidden.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$SEARCH_KEY  = 'Software\Microsoft\Windows\CurrentVersion\Search'
$HIDDEN      = 0   # 0 = 非表示 / 1 = 検索アイコンのみ / 2 = 検索ボックス / 3 = 検索アイコンとラベル

function Exit-Script([int]$Code) {
    exit $Code
}

function Set-SearchHidden([string]$Key) {
    if (-not (Test-Path -LiteralPath $Key)) { New-Item -Path $Key -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    Set-ItemProperty -LiteralPath $Key -Name SearchboxTaskbarMode -Value $HIDDEN -Type DWord -ErrorAction Stop
    # SearchboxTaskbarModeCache が無いと、Windows が初めてのログオンで SearchboxTaskbarMode を 2(検索ボックス)に戻してしまう。
    # 一緒に書いておくと、初めてログオンしたユーザーでも非表示のままになる。
    Set-ItemProperty -LiteralPath $Key -Name SearchboxTaskbarModeCache -Value $HIDDEN -Type DWord -ErrorAction Stop
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== タスクバーの検索を非表示にする ===' -ForegroundColor Cyan
Write-Host "  書き込み先1: 今のユーザー($env:USERNAME)"
Write-Host '  書き込み先2: 既定のユーザー(このあと初めてログオンするユーザー全員)'

$ng = $false

# 1. 今のユーザー
try {
    Set-SearchHidden "HKCU:\$SEARCH_KEY"
    # 自分のセッションのエクスプローラーだけ再起動して反映する(自動で立ち上がり直す)
    $mySession = (Get-Process -Id $PID).SessionId
    Get-Process explorer -ErrorAction SilentlyContinue |
        Where-Object SessionId -eq $mySession | Stop-Process -Force -ErrorAction SilentlyContinue
    Write-Host "[OK] 今のユーザー($env:USERNAME)の検索を非表示にしました" -ForegroundColor Green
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
        Set-SearchHidden "Registry::HKEY_USERS\$HIVE_NAME\$SEARCH_KEY"
        Write-Host '[OK] 既定のユーザーの検索を非表示にしました' -ForegroundColor Green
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
