<#
.SYNOPSIS
    キッティング用: DocuWorks 8 をサイレントインストールする。

.DESCRIPTION
    DocuWorks のインストール媒体(Setup.exe のあるフォルダ)を一時フォルダにコピーし、
    そこにサイレントインストール用の dw.ini を書いて Setup.exe を実行する。
    元の媒体(共有フォルダなど)は書き換えない。終わったら一時フォルダは消す(シリアル番号を残さない)。

.EXAMPLE
    .\Install-DocuWorks8.ps1

.EXAMPLE
    .\Install-DocuWorks8.ps1 -SourcePath '\\fileserver\soft\DocuWorks8'

.NOTES
    管理者として開いたPowerShellで実行すること。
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

# 1. インストール媒体の場所
while ($true) {
    if (-not $SourcePath) {
        $SourcePath = (Read-Host 'Setup.exe のあるフォルダ(共有フォルダも可)').Trim().Trim('"')
    }
    if ($SourcePath -and (Test-Path (Join-Path $SourcePath 'Setup.exe'))) { break }
    Write-Host "  $SourcePath に Setup.exe がありません。" -ForegroundColor Yellow
    $SourcePath = ''
}

# 2. シリアル番号
#    スクリプトと同じフォルダの serial.txt(1行目の非コメント行)を優先して読む。
#    無ければ、または不正ならプロンプトに切り替える。
#    ※ serial.txt には本物のシリアルを書くので取り扱いに注意(GitHub等の公開先に置かないこと)。
$serial = ''
$serialFile = Join-Path $PSScriptRoot 'serial.txt'
if (Test-Path $serialFile) {
    $serial = (Get-Content -Path $serialFile -ErrorAction SilentlyContinue |
               Where-Object { $_.Trim() -and $_.Trim() -notmatch '^#' } |
               Select-Object -First 1)
    $serial = "$serial".Trim()
    if ($serial -and $serial -notmatch '^[A-Za-z0-9-]+$') {
        Write-Host '  serial.txt のシリアルが不正です(英数字とハイフンのみ)。入力に切り替えます。' -ForegroundColor Yellow
        $serial = ''
    } elseif ($serial) {
        Write-Host '  シリアル番号を serial.txt から読み込みました。' -ForegroundColor Green
    }
}
if (-not $serial) {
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
