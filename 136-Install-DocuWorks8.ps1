<#
.SYNOPSIS
    キッティング用: DocuWorks 8 をサイレントインストールする。

.DESCRIPTION
    DocuWorks のインストール媒体(Setup.exe のあるフォルダ)を一時フォルダにコピーし、
    そこにサイレントインストール用の dw.ini を書いて Setup.exe を実行する。
    元の媒体(共有フォルダなど)は書き換えない。終わったら一時フォルダは消す(シリアル番号を残さない)。

.EXAMPLE
    .\136-Install-DocuWorks8.ps1
    同じフォルダに serial.txt があればそこから Serial と SourcePath を読み、対話なしで実行する。

.EXAMPLE
    .\136-Install-DocuWorks8.ps1 -SourcePath '\\fileserver\soft\DocuWorks8'
    媒体の場所を引数で渡す(serial.txt の SourcePath より優先)。

.NOTES
    管理者として開いたPowerShellで実行すること。
    設定は同じフォルダの serial.txt に「キー=値」で書く(書式は serial.sample.txt を参照):
        Serial=...        シリアル番号(空ならトライアル版)
        SourcePath=...    Setup.exe のあるフォルダ(共有フォルダも可)
    serial.txt があれば対話なしで実行する(無人実行向け)。無ければ手入力に切り替わる。
    dw.ini の書き方は DocuWorks の管理者向けヘルプ「インストールのカスタマイズ」による。
#>
param(
    [string]$SourcePath = ''
)

$WORK_DIR = 'C:\ProgramData\Kitting\DocuWorks8_setup'

function Exit-Script([int]$Code) {
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== DocuWorks 8 のインストール ===' -ForegroundColor Cyan

# 設定ファイル(スクリプトと同じフォルダの serial.txt)から Serial と SourcePath を読む。
#   書式は「キー=値」。# で始まる行と空行は無視。値の前後の空白と引用符は除去する。
#   設定ファイルがあれば対話なし(無人実行向け)。無ければ手入力に切り替える。
#   -SourcePath 引数があれば設定ファイルより優先。
#   ※ serial.txt には本物のシリアルを書くので取り扱いに注意。
$cfg = @{}
$cfgFile = Join-Path $PSScriptRoot 'serial.txt'
$cfgExists = Test-Path $cfgFile
if ($cfgExists) {
    Get-Content -Path $cfgFile -Encoding UTF8 -ErrorAction SilentlyContinue | ForEach-Object {
        $line = $_.Trim()
        if (-not $line -or $line -match '^#') { return }
        if ($line -match '^([^=]+?)\s*=\s*(.*)$') {
            $cfg[$Matches[1].Trim().ToLower()] = $Matches[2].Trim().Trim('"')
        }
    }
}

# 1. インストール媒体の場所(引数 > 設定ファイル > 手入力)
if (-not $SourcePath -and $cfg['sourcepath']) { $SourcePath = $cfg['sourcepath'] }
if (-not ($SourcePath -and (Test-Path (Join-Path $SourcePath 'Setup.exe')))) {
    if ($cfgExists) {
        Write-Host "[NG] Setup.exe が見つかりません: $SourcePath" -ForegroundColor Red
        Write-Host '     serial.txt の SourcePath を確認してください。' -ForegroundColor Red
        Exit-Script 1
    }
    while ($true) {
        $SourcePath = (Read-Host 'Setup.exe のあるフォルダ(共有フォルダも可。Enterだけで中止)').Trim().Trim('"')
        if (-not $SourcePath) {
            Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
            Exit-Script 1
        }
        if ($SourcePath -and (Test-Path (Join-Path $SourcePath 'Setup.exe'))) { break }
        Write-Host "  $SourcePath に Setup.exe がありません。" -ForegroundColor Yellow
    }
}

# 2. シリアル番号(設定ファイル > 手入力。設定ファイルがあれば対話しない。空ならトライアル版)
$serial = ''
if ($cfgExists) {
    $serial = "$($cfg['serial'])".Trim()
    if ($serial -and $serial -notmatch '^[A-Za-z0-9-]+$') {
        Write-Host '[NG] serial.txt の Serial が不正です(英数字とハイフンのみ)。' -ForegroundColor Red
        Exit-Script 1
    }
    if ($serial) { Write-Host '  シリアル番号を serial.txt から読み込みました。' -ForegroundColor Green }
    else         { Write-Host '  シリアル番号なし(トライアル版)で続行します。' -ForegroundColor Yellow }
} else {
    while ($true) {
        $serial = (Read-Host 'シリアル番号(DocuWorks 8 正規版は DW23-A2 で始まる。Enterだけならトライアル版)').Trim()
        if (-not $serial -or $serial -match '^[A-Za-z0-9-]+$') { break }
        Write-Host '  英数字とハイフンだけで入力してください。' -ForegroundColor Yellow
    }
}

# 3. dw.ini の中身(Unicodeで保存する決まり)
$userInfo = "[UserInfo]`r`n"
if ($serial) { $userInfo += "SerialNumber=$serial`r`n" }

$ini = @"
[Install]
SilentInstall=Y

[Language]
LID=1041

$userInfo
"@

Write-Host "`n--- この内容でインストールします ---" -ForegroundColor Cyan
Write-Host "  媒体: $SourcePath"
Write-Host "  シリアル番号: $(if ($serial) { $serial } else { 'なし(トライアル版)' })"
Write-Host '  日本語 / 画面なし'

# 4. 媒体を一時フォルダにコピーして dw.ini を書く
try {
    if (Test-Path $WORK_DIR) { Remove-Item $WORK_DIR -Recurse -Force -ErrorAction Stop }
    Write-Host 'インストール媒体をコピーしています...'
    Copy-Item -Path $SourcePath -Destination $WORK_DIR -Recurse -ErrorAction Stop
    $ini | Set-Content -Path (Join-Path $WORK_DIR 'dw.ini') -Encoding Unicode -ErrorAction Stop
} catch {
    Write-Host "[NG] 準備に失敗しました: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 5. 実行
Write-Host 'インストール中です(数分かかります。画面は出ません)...'
$p = Start-Process -FilePath (Join-Path $WORK_DIR 'Setup.exe') -WorkingDirectory $WORK_DIR -Wait -PassThru
$code = $p.ExitCode

# 6. 一時フォルダを消す(シリアル番号を残さない)
Remove-Item $WORK_DIR -Recurse -Force -ErrorAction SilentlyContinue

# 7. 確認(アンインストール一覧から探す)
$found = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
                          'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like '*DocuWorks*' } |
    Select-Object DisplayName, DisplayVersion

Write-Host "`nSetup.exe の終了コード: $code"
if ($found) {
    Write-Host '[OK] 入っているもの:' -ForegroundColor Green
    $found | Format-Table -AutoSize | Out-Host
    Write-Host 'ライセンス認証がまだなら、スタート →「ライセンス管理画面」から認証してください。' -ForegroundColor Cyan
    Write-Host '(認証できるのは 8.0.13 以降。古い版は認証サーバーが終了しています)' -ForegroundColor Cyan
    Exit-Script 0
} else {
    Write-Host '[NG] DocuWorks がアンインストール一覧に見つかりません。' -ForegroundColor Red
    Write-Host '     再起動待ちの可能性もあるので、再起動してから「アプリ」の一覧も見てください。' -ForegroundColor Red
    Exit-Script 1
}
