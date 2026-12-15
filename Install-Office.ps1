<#
.SYNOPSIS
    キッティング用: Office(64bit、日本語)を Office展開ツールでサイレントインストールする。

.DESCRIPTION
    ライセンスの種類を聞いて、設定ファイル(Office-configuration.xml)を作り、
    setup.exe /configure で画面を出さずにインストールする。

.EXAMPLE
    .\Install-Office.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。インターネット接続が必要。
    このスクリプトと同じフォルダの office.txt(office.sample.txt をコピーして作る)から読む:
      SetupPath  … Office展開ツールの setup.exe の場所(空なら同じフォルダの setup.exe)
      License    … ライセンスの種類 1/2/3(空なら実行時に聞く)
      ProductKey … License=3 のときのプロダクトキー(空なら KMS で認証)
#>

$SETUP_EXE   = Join-Path $PSScriptRoot 'setup.exe'      # office.txt で指定が無いときに使う場所
$SETTING_TXT = Join-Path $PSScriptRoot 'office.txt'
$CONFIG_XML  = Join-Path $PSScriptRoot 'Office-configuration.xml'

function Exit-Script([int]$Code) {
    exit $Code   # 自動化のため、Enter 待ちはしない
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== Office のインストール(64bit・日本語) ===' -ForegroundColor Cyan

# office.txt を読む(「名前=値」の形。# で始まる行と空行は無視)
$setting = @{}
if (Test-Path $SETTING_TXT) {
    foreach ($line in Get-Content -Path $SETTING_TXT -Encoding UTF8) {
        $t = $line.Trim()
        if (-not $t -or $t.StartsWith('#')) { continue }
        $i = $t.IndexOf('=')
        if ($i -lt 1) { continue }
        $setting[$t.Substring(0, $i).Trim()] = $t.Substring($i + 1).Trim().Trim('"')
    }
}

# setup.exe の場所(相対パスならこのスクリプトのフォルダから見た場所)
if ($setting['SetupPath']) {
    $v = $setting['SetupPath']
    if (-not [IO.Path]::IsPathRooted($v)) { $v = Join-Path $PSScriptRoot $v }
    $SETUP_EXE = $v
}

if (-not (Test-Path $SETUP_EXE -PathType Leaf)) {
    Write-Host "setup.exe が見つかりません: $SETUP_EXE" -ForegroundColor Red
    Write-Host 'Microsoftのサイトで「Office 展開ツール」をダウンロードして実行し、' -ForegroundColor Red
    Write-Host '出てきた setup.exe の場所を office.txt の SetupPath に書いてください' -ForegroundColor Red
    Write-Host '(office.sample.txt を office.txt という名前でコピーして使う)。' -ForegroundColor Red
    Exit-Script 1
}
$SETUP_EXE = (Resolve-Path $SETUP_EXE).Path
Write-Host "setup.exe: $SETUP_EXE"

# 1. ライセンスの種類(office.txt の License。空なら聞く)
$choice = "$($setting['License'])".Trim()
if ($choice -and $choice -notin '1', '2', '3') {
    Write-Host "[NG] office.txt の License は 1 / 2 / 3 のどれかにしてください: $choice" -ForegroundColor Red
    Exit-Script 1
}
if (-not $choice) {
    Write-Host "`nライセンスの種類を選んでください(Wordの「ファイル」→「アカウント」に製品名が出ています)"
    Write-Host '  1: Microsoft 365 Apps for business / Business Standard / Premium'
    Write-Host '  2: Microsoft 365 E3 / E5 など(エンタープライズ)'
    Write-Host '  3: Office LTSC 2024(買い切りのボリュームライセンス)'
    while ($true) {
        $choice = (Read-Host '番号').Trim()
        if ($choice -in '1', '2', '3') { break }
    }
}

$pidKey = ''
switch ($choice) {
    '1' { $productId = 'O365BusinessRetail'; $channel = 'Current';         $label = 'Microsoft 365 Business' }
    '2' { $productId = 'O365ProPlusRetail';  $channel = 'Current';         $label = 'Microsoft 365 エンタープライズ' }
    '3' { $productId = 'ProPlus2024Volume';  $channel = 'PerpetualVL2024'; $label = 'Office LTSC 2024'
          if ($setting.ContainsKey('License') -and $setting['License']) {
              $pidKey = "$($setting['ProductKey'])".Trim()   # office.txt で指定したときは、キーも office.txt から(空なら KMS)
          } else {
              $pidKey = (Read-Host 'プロダクトキー(MAKキー。KMSで認証する場合はEnterだけ)').Trim()
          } }
}

$pidAttr = if ($pidKey) { " PIDKEY=`"$pidKey`"" } else { '' }

# 2. 設定ファイルの中身
#   OfficeClientEdition="64" … 64ビット
#   MigrateArch="TRUE"       … 32ビット版が入っていたら64ビットに入れ替える
#   ExcludeApp               … 入れないアプリ(Teams、OneDrive、OneDrive for Business の古い同期アプリ)
#   RemoveMSI                … 古いMSI版のOfficeを消す
#   Display Level="None"     … 画面を出さない
#   FORCEAPPSHUTDOWN         … Officeが開いていても強制的に閉じて進める
$xml = @"
<Configuration>
  <Add OfficeClientEdition="64" Channel="$channel" MigrateArch="TRUE">
    <Product ID="$productId"$pidAttr>
      <Language ID="ja-jp" />
      <ExcludeApp ID="Teams" />
      <ExcludeApp ID="Groove" />
      <ExcludeApp ID="OneDrive" />
    </Product>
  </Add>
  <RemoveMSI />
  <Updates Enabled="TRUE" Channel="$channel" />
  <Display Level="None" AcceptEULA="TRUE" />
  <Property Name="FORCEAPPSHUTDOWN" Value="TRUE" />
</Configuration>
"@

# 3. 確認
Write-Host "`n--- この内容でインストールします ---" -ForegroundColor Cyan
Write-Host "  製品: $label($productId)"
Write-Host '  64ビット / 日本語 / 画面なし / Teams・OneDriveは入れない / 古いOfficeは消す / 自動更新あり'
if ($pidKey) { Write-Host '  プロダクトキー: 入力あり' }
Write-Host '  ※ 開いているOfficeは強制的に閉じます'

# 4. 設定ファイルを書いて実行
$xml | Set-Content -Path $CONFIG_XML -Encoding UTF8
Write-Host "設定ファイルを作成しました: $CONFIG_XML"
Write-Host 'インストール中です(ダウンロードがあるので10分以上かかることがあります)...'

$p = Start-Process -FilePath $SETUP_EXE -ArgumentList '/configure', "`"$CONFIG_XML`"" -Wait -PassThru

# プロダクトキーをファイルに残さない
if ($pidKey) { Remove-Item $CONFIG_XML -ErrorAction SilentlyContinue }

if ($p.ExitCode -eq 0) {
    Write-Host '[OK] Office をインストールしました' -ForegroundColor Green
    Exit-Script 0
} else {
    Write-Host "[NG] インストールに失敗しました(終了コード: $($p.ExitCode))" -ForegroundColor Red
    Write-Host "     ログ: $env:TEMP と C:\Windows\Temp の中の、PC名で始まる .log ファイル" -ForegroundColor Red
    Exit-Script 1
}
