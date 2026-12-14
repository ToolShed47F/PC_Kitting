<#
.SYNOPSIS
    キッティング用: ESET Endpoint Security を MSI でサイレントインストールし、ライセンスキーで認証する。

.DESCRIPTION
    1. MSI を探す(このスクリプトと同じフォルダの ees_nt64.msi など。無ければ場所を聞く)
    2. ライセンスキーを聞く(Enterだけなら認証はあとで手で行う)
    3. Y を押したときだけ、画面を出さずに日本語でインストールする(自動では再起動しない)

.EXAMPLE
    .\Install-ESET.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。認証にはインターネット接続が必要。
    MSI は ESET のサイトから「ESET Endpoint Security」の 64bit 版(ees_nt64.msi)をダウンロードしておく。
    ほかのウイルス対策ソフト(Windows セキュリティ以外)が入っていれば、先にアンインストールしておく。
#>

$LOG_PATH = 'C:\ProgramData\Kitting\eset_install.log'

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

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== ESET Endpoint Security のインストール ===' -ForegroundColor Cyan

# 既に入っているか
$installed = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like 'ESET Endpoint*' }
if ($installed) {
    Write-Host "[SKIP] 既に入っています: $($installed.DisplayName) $($installed.DisplayVersion)" -ForegroundColor Yellow
    Exit-Script 0
}

# 1. MSI
$msi = Get-ChildItem -Path $PSScriptRoot -Filter 'ees_nt*.msi' -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
while (-not $msi) {
    $p = (Read-Host 'ESET の MSI ファイルの場所(例: C:\Install\ees_nt64.msi。Enterだけで中止)').Trim().Trim('"')
    if (-not $p) { Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow; Exit-Script 0 }
    if ((Test-Path $p) -and $p -like '*.msi') { $msi = (Resolve-Path $p).Path }
    else { Write-Host '  MSI ファイルが見つかりません。' -ForegroundColor Yellow }
}

# 2. ライセンスキー
while ($true) {
    $key = (Read-Host 'ライセンスキー(XXXX-XXXX-XXXX-XXXX-XXXX。Enterだけなら認証はあとで)').Trim().ToUpper()
    if (-not $key -or $key -match '^[A-Z0-9]{4}(-[A-Z0-9]{4}){4}$') { break }
    Write-Host '  形が違います。4文字ずつハイフンで区切った20文字で入力してください。' -ForegroundColor Yellow
}

Write-Host "`n--- この内容でインストールします ---" -ForegroundColor Cyan
Write-Host "  MSI: $msi"
if ($key) { Write-Host "  ライセンスキー: $key(インストールと一緒に認証)" }
else      { Write-Host '  ライセンスキー: なし(インストール後に画面から認証)' }
Write-Host '  日本語 / 画面なし / 自動では再起動しない'
if (-not (Read-YesNo "`nインストールしますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

# 3. インストール
New-Item -Path (Split-Path $LOG_PATH) -ItemType Directory -Force | Out-Null
$msiArgs = @(
    '/i', "`"$msi`"",
    '/qn',
    '/l*v', "`"$LOG_PATH`"",
    'PRODUCT_LANG=1041',
    'PRODUCT_LANG_CODE=ja-jp',
    'REBOOT_WHEN_NEEDED=0'
)
if ($key) { $msiArgs += "ACTIVATION_DATA=key:$key" }

Write-Host 'インストール中です(数分かかります。画面は出ません)...'
$p = Start-Process -FilePath msiexec.exe -ArgumentList $msiArgs -Wait -PassThru
$code = $p.ExitCode

switch ($code) {
    0 {
        Write-Host '[OK] ESET Endpoint Security をインストールしました' -ForegroundColor Green
        $ok = $true; $reboot = $false
    }
    3010 {
        Write-Host '[OK] ESET Endpoint Security をインストールしました(再起動が必要です)' -ForegroundColor Green
        $ok = $true; $reboot = $true
    }
    default {
        Write-Host "[NG] インストールに失敗しました(終了コード: $code)" -ForegroundColor Red
        Write-Host "     ログ: $LOG_PATH" -ForegroundColor Red
        Write-Host '     ※ ログにはライセンスキーが書かれていることがあるので、見終わったら消してください' -ForegroundColor Red
        Exit-Script 1
    }
}

# うまくいったらログは消す(ライセンスキーが残らないように)
Remove-Item $LOG_PATH -Force -ErrorAction SilentlyContinue

if (-not $key) {
    Write-Host 'ESET の画面を開いて、ライセンスキーで認証してください。' -ForegroundColor Cyan
} else {
    Write-Host 'ESET の画面を開いて、認証済みになっているか確認してください。' -ForegroundColor Cyan
}

if ($reboot -and (Read-YesNo "`n今すぐ再起動しますか?")) { Restart-Computer -Force }
Exit-Script 0
