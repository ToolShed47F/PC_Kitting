<#
.SYNOPSIS
    キッティング用: ESET Endpoint Security をインストールし、ライセンスキーで認証する。

.DESCRIPTION
    このスクリプトと同じフォルダの eset.txt から、インストーラーの場所とライセンスキーを読み込んでインストールする。
      - インストーラーが MSI(ees_nt64.msi など): 画面を出さずに日本語でインストールし、一緒に認証する(自動では再起動しない)
      - インストーラーが EXE: その EXE を起動する(画面の指示に従ってインストールし、認証は画面から行う)

.EXAMPLE
    .\Install-ESET.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。認証にはインターネット接続が必要。
    eset.txt は eset.sample.txt をコピーして作る(.gitignore 済み。本物のライセンスキーはコミットしない)。
    ほかのウイルス対策ソフト(Windows セキュリティ以外)が入っていれば、先にアンインストールしておく。
#>

$LOG_PATH    = Join-Path $PSScriptRoot 'log\eset_install.log'   # このスクリプトと同じ階層の log フォルダ(無ければ作る)
$CONFIG_PATH = Join-Path $PSScriptRoot 'eset.txt'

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

# 1. eset.txt を読む(「名前=値」の形。# で始まる行と空行は無視)
if (-not (Test-Path $CONFIG_PATH)) {
    Write-Host "[NG] 設定ファイルがありません: $CONFIG_PATH" -ForegroundColor Red
    Write-Host '     eset.sample.txt を eset.txt という名前でコピーして、中身を書き換えてください。' -ForegroundColor Red
    Exit-Script 1
}

$config = @{}
foreach ($line in Get-Content -Path $CONFIG_PATH -Encoding UTF8) {
    $t = $line.Trim()
    if (-not $t -or $t.StartsWith('#')) { continue }
    $i = $t.IndexOf('=')
    if ($i -lt 1) { continue }
    $config[$t.Substring(0, $i).Trim()] = $t.Substring($i + 1).Trim().Trim('"')
}

# インストーラーの場所(相対パスならこのスクリプトのフォルダから見た場所)
$installer = $config['InstallerPath']
if (-not $installer) {
    Write-Host '[NG] eset.txt に InstallerPath が書かれていません。' -ForegroundColor Red
    Exit-Script 1
}
if (-not [IO.Path]::IsPathRooted($installer)) { $installer = Join-Path $PSScriptRoot $installer }
if (-not (Test-Path $installer -PathType Leaf)) {
    Write-Host "[NG] インストーラーが見つかりません: $installer" -ForegroundColor Red
    Exit-Script 1
}
$installer = (Resolve-Path $installer).Path
$ext = [IO.Path]::GetExtension($installer).ToLower()
if ($ext -notin '.msi', '.exe') {
    Write-Host "[NG] インストーラーは .msi か .exe にしてください: $installer" -ForegroundColor Red
    Exit-Script 1
}

# ライセンスキー(空なら認証はあとで画面から)
$key = "$($config['LicenseKey'])".Trim().ToUpper()
if ($key -eq 'XXXX-XXXX-XXXX-XXXX-XXXX') {
    Write-Host '[NG] eset.txt の LicenseKey がサンプルのままです。本物のキーに書き換えてください。' -ForegroundColor Red
    Exit-Script 1
}
if ($key -and $key -notmatch '^[A-Z0-9]{4}(-[A-Z0-9]{4}){4}$') {
    Write-Host "[NG] eset.txt の LicenseKey の形が違います: $key" -ForegroundColor Red
    Write-Host '     4文字ずつハイフンで区切った20文字(XXXX-XXXX-XXXX-XXXX-XXXX)で書いてください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host "`n--- この内容でインストールします ---" -ForegroundColor Cyan
Write-Host "  インストーラー: $installer"
if ($ext -eq '.msi') {
    if ($key) { Write-Host "  ライセンスキー: $key(インストールと一緒に認証)" }
    else      { Write-Host '  ライセンスキー: なし(インストール後に画面から認証)' }
    Write-Host '  日本語 / 画面なし / 自動では再起動しない'
} else {
    Write-Host '  EXE なので、インストーラーの画面が開きます。指示に従って進めてください。'
    if ($key) { Write-Host "  認証の画面ではこのライセンスキーを入力: $key" }
}

# 2. インストール
if ($ext -eq '.msi') {
    New-Item -Path (Split-Path $LOG_PATH) -ItemType Directory -Force | Out-Null
    $msiArgs = @(
        '/i', "`"$installer`"",
        '/qn',
        '/l*v', "`"$LOG_PATH`"",
        'PRODUCT_LANG=1041',
        'PRODUCT_LANG_CODE=ja-jp',
        'REBOOT_WHEN_NEEDED=0'
    )
    if ($key) { $msiArgs += "ACTIVATION_DATA=key:$key" }

    Write-Host 'インストール中です(数分かかります。画面は出ません)...'
    $p = Start-Process -FilePath msiexec.exe -ArgumentList $msiArgs -Wait -PassThru
} else {
    Write-Host 'インストーラーを起動しました。終わるまで待っています...'
    $p = Start-Process -FilePath $installer -Wait -PassThru
}
$code = $p.ExitCode

switch ($code) {
    0 {
        Write-Host '[OK] ESET Endpoint Security のインストールが終わりました' -ForegroundColor Green
        $reboot = $false
    }
    3010 {
        Write-Host '[OK] ESET Endpoint Security のインストールが終わりました(再起動が必要です)' -ForegroundColor Green
        $reboot = $true
    }
    default {
        Write-Host "[NG] インストールに失敗しました(終了コード: $code)" -ForegroundColor Red
        if ($ext -eq '.msi') {
            Write-Host "     ログ: $LOG_PATH" -ForegroundColor Red
            Write-Host '     ※ ログにはライセンスキーが書かれていることがあるので、見終わったら消してください' -ForegroundColor Red
        }
        Exit-Script 1
    }
}

# うまくいったらログは消す(ライセンスキーが残らないように)
Remove-Item $LOG_PATH -Force -ErrorAction SilentlyContinue

if ($ext -eq '.msi' -and $key) {
    Write-Host 'ESET の画面を開いて、認証済みになっているか確認してください。' -ForegroundColor Cyan
} else {
    Write-Host 'ESET の画面を開いて、ライセンスキーで認証してください。' -ForegroundColor Cyan
}

if ($reboot -and (Read-YesNo "`n今すぐ再起動しますか?")) { Restart-Computer -Force }
Exit-Script 0
