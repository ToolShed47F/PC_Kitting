<#
.SYNOPSIS
    キッティング用: Windows Update で、まだ入っていない更新プログラムをまとめて入れる。

.DESCRIPTION
    設定の「Windows Update」で「更新プログラムのチェック」→「すべてインストール」するのと同じ。
    Windows に最初から入っている仕組み(Microsoft.Update.Session)を使うので、追加のモジュールは要らない。
      1. 入っていない更新プログラムを探して一覧を出す
      2. Y を押したときだけ、ダウンロードしてインストールする
      3. 再起動が必要なら、今すぐ再起動するかを聞く
    再起動のあとにまた更新が出ることがあるので、「更新はありません」になるまで繰り返し流す。

.EXAMPLE
    .\Install-WindowsUpdates.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。インターネット接続が必要。
#>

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

# インストール結果のコード
$RESULT_JA = @{ 0 = '未開始'; 1 = '実行中'; 2 = '成功'; 3 = '一部成功'; 4 = '失敗'; 5 = '中止' }

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== Windows Update ===' -ForegroundColor Cyan

$session = New-Object -ComObject Microsoft.Update.Session

# 1. 探す
Write-Host '更新プログラムを探しています(数分かかることがあります)...'
try {
    $searcher = $session.CreateUpdateSearcher()
    $result = $searcher.Search("IsInstalled=0 and IsHidden=0")
} catch {
    Write-Host "[NG] 更新プログラムを探せませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host '     インターネットにつながっているか確認してください。' -ForegroundColor Red
    Exit-Script 1
}

$updates = @($result.Updates | ForEach-Object { $_ })
if ($updates.Count -eq 0) {
    Write-Host '[OK] 入っていない更新プログラムはありません。最新です。' -ForegroundColor Green
    Exit-Script 0
}

Write-Host "`n--- 入っていない更新プログラム($($updates.Count)件) ---" -ForegroundColor Cyan
foreach ($u in $updates) {
    $mb = [math]::Round($u.MaxDownloadSize / 1MB)
    Write-Host "  $($u.Title)  ($mb MB)"
}
if (-not (Read-YesNo "`nダウンロードしてインストールしますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

# 使用許諾が必要なものは同意する
$toInstall = New-Object -ComObject Microsoft.Update.UpdateColl
foreach ($u in $updates) {
    if (-not $u.EulaAccepted) { $u.AcceptEula() }
    [void]$toInstall.Add($u)
}

# 2. ダウンロード
Write-Host "`nダウンロードしています..."
$downloader = $session.CreateUpdateDownloader()
$downloader.Updates = $toInstall
try {
    $dl = $downloader.Download()
    Write-Host "  ダウンロード: $($RESULT_JA[[int]$dl.ResultCode])"
} catch {
    Write-Host "[NG] ダウンロードに失敗しました: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 3. インストール
$downloaded = New-Object -ComObject Microsoft.Update.UpdateColl
foreach ($u in $updates) { if ($u.IsDownloaded) { [void]$downloaded.Add($u) } }
if ($downloaded.Count -eq 0) {
    Write-Host '[NG] ダウンロードできた更新プログラムがありません' -ForegroundColor Red
    Exit-Script 1
}

Write-Host "インストールしています($($downloaded.Count)件。時間がかかります)..."
$installer = $session.CreateUpdateInstaller()
$installer.Updates = $downloaded
try {
    $ins = $installer.Install()
} catch {
    Write-Host "[NG] インストールに失敗しました: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

Write-Host "`n--- 結果 ---" -ForegroundColor Cyan
for ($i = 0; $i -lt $downloaded.Count; $i++) {
    $code = [int]$ins.GetUpdateResult($i).ResultCode
    $color = if ($code -eq 2) { 'Green' } else { 'Red' }
    Write-Host ("  [{0}] {1}" -f $RESULT_JA[$code], $downloaded.Item($i).Title) -ForegroundColor $color
}

# 4. 再起動
if ($ins.RebootRequired) {
    Write-Host "`n再起動が必要です。再起動のあと、もう一度このスクリプトを流して「最新です」になるまで繰り返してください。" -ForegroundColor Yellow
    if (Read-YesNo '今すぐ再起動しますか?') { Restart-Computer -Force }
} else {
    Write-Host "`n再起動は不要です。念のため、もう一度流して「最新です」になるか確認してください。" -ForegroundColor Cyan
}
Exit-Script 0
