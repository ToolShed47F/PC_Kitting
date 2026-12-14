<#
.SYNOPSIS
    キッティング用(HPのPC): HP Image Assistant で、機種に合う足りないドライバーなどをまとめて入れる。

.DESCRIPTION
    HP Support Assistant の「更新を確認して、まとめてダウンロードしてインストール」と同じことを、画面なしで行う。
      1. このPCがHP製か確認する
      2. 何を入れるかを選ぶ(ドライバーだけ / ドライバーとHPのソフト / BIOSも含めて全部)
      3. Y を押したときだけ、足りないものを調べてダウンロードしてインストールする
      4. 結果を表示し、再起動が必要なら今すぐ再起動するかを聞く

.EXAMPLE
    .\Install-HPDrivers.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。インターネット接続が必要。
    HP Image Assistant(HPImageAssistant.exe)を、このスクリプトと同じフォルダの HPIA フォルダに展開しておくこと。
#>

$WORK_DIR = 'C:\ProgramData\Kitting\HPIA'

$RESULT_JA = @{
    0    = '完了しました'
    256  = '足りないものはありません(最新です)'
    257  = '入れるものが選ばれませんでした'
    3010 = '完了しました(再起動が必要です)'
    3011 = '自動で入れられないものがあったので、飛ばしました'
    3020 = '一部のインストールに失敗しました'
    4096 = 'この機種には対応していません'
    4097 = 'オプションの指定が間違っています'
    4098 = 'インターネットにつながっていません'
    4104 = 'このOSの情報が無いので、汎用の情報で調べました'
    8199 = 'ダウンロードに失敗しました'
    8200 = '展開に失敗しました'
}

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

Write-Host '=== HP のドライバーなどをまとめて入れる(HP Image Assistant) ===' -ForegroundColor Cyan

# 1. HP製か
$cs = Get-CimInstance Win32_ComputerSystem
Write-Host "  メーカー: $($cs.Manufacturer)  機種: $($cs.Model)"
if ($cs.Manufacturer -notmatch 'HP|Hewlett') {
    Write-Host 'HP製のPCではないので、使えません。' -ForegroundColor Red
    Exit-Script 1
}

# HP Image Assistant の場所
$hpia = @(
    (Join-Path $PSScriptRoot 'HPIA\HPImageAssistant.exe'),
    (Join-Path $PSScriptRoot 'HPImageAssistant.exe'),
    'C:\HPIA\HPImageAssistant.exe'
) | Where-Object { Test-Path $_ } | Select-Object -First 1
while (-not $hpia) {
    $p = (Read-Host 'HPImageAssistant.exe の場所(Enterだけで中止)').Trim().Trim('"')
    if (-not $p) { Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow; Exit-Script 0 }
    if (Test-Path $p -PathType Container) { $p = Join-Path $p 'HPImageAssistant.exe' }
    if (Test-Path $p) { $hpia = $p } else { Write-Host '  見つかりません。' -ForegroundColor Yellow }
}

# 2. 何を入れるか
Write-Host "`n何を入れますか?"
Write-Host '  1: ドライバーだけ'
Write-Host '  2: ドライバーと HP のソフト'
Write-Host '  3: BIOS も含めて全部(BitLocker を使っているPCは注意)'
$category = $null
while (-not $category) {
    switch ((Read-Host '番号').Trim()) {
        '1' { $category = 'Drivers';          $label = 'ドライバーだけ' }
        '2' { $category = 'Drivers,Software'; $label = 'ドライバーと HP のソフト' }
        '3' { $category = 'All';              $label = 'BIOS も含めて全部' }
    }
}

Write-Host "`n--- この内容で実行します ---" -ForegroundColor Cyan
Write-Host "  HP Image Assistant: $hpia"
Write-Host "  入れるもの: $label(足りないもの全部)"
Write-Host '  画面なし / 入れ終わったファイルは消す / 自動では再起動しない'
if (-not (Read-YesNo "`n実行しますか?(数十分かかることがあります)")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

# 3. 実行
$report   = Join-Path $WORK_DIR 'Report'
$download = Join-Path $WORK_DIR 'Download'
New-Item -Path $report, $download -ItemType Directory -Force | Out-Null

$hpiaArgs = @(
    '/Operation:Analyze',
    "/Category:$category",
    '/Selection:All',
    '/Action:Install',
    '/Silent',
    '/AutoCleanup',
    "/ReportFolder:`"$report`"",
    "/SoftpaqDownloadFolder:`"$download`""
)
Write-Host '調べて、ダウンロードしてインストールしています(画面は出ません)...'
$p = Start-Process -FilePath $hpia -ArgumentList $hpiaArgs -Wait -PassThru
$code = $p.ExitCode

# 4. 結果
$msg = $RESULT_JA[$code]
if (-not $msg) { $msg = '想定外の結果です' }
$color = if ($code -in 0, 256, 3010) { 'Green' } elseif ($code -in 3011, 4104) { 'Yellow' } else { 'Red' }
Write-Host "`n[$code] $msg" -ForegroundColor $color
Write-Host "  くわしい結果: $report"

if ($code -eq 3010 -or $code -eq 3020) {
    if (Read-YesNo "`n再起動が必要なことがあります。今すぐ再起動しますか?") { Restart-Computer -Force }
}
if ($color -eq 'Red') { Exit-Script 1 }
Exit-Script 0
