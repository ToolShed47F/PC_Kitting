<#
.SYNOPSIS
    キッティング用: Office(64bit、日本語)を Office展開ツールでサイレントインストールする。

.DESCRIPTION
    ライセンスの種類から設定ファイル(Office-configuration.xml)を作り、
    setup.exe /configure で画面を出さずにインストールする。
    office.txt に SourcePath を書いておくと、Office 本体をネットから落とさず、そのフォルダから入れる。
    そのフォルダには、先に -Download を付けて1回だけ実行して、Office 本体を落としておく。

.EXAMPLE
    .\Install-Office.ps1             # インストール
    .\Install-Office.ps1 -Download   # 最初の1回だけ: Office 本体を SourcePath に落とす(インストールはしない)

.NOTES
    管理者として開いたPowerShellで実行すること。
    SourcePath が空ならインストールのたびにネットから落とす。SourcePath を使うなら、-Download のときだけネットが必要。
    このスクリプトと同じフォルダの office.txt(office.sample.txt をコピーして作る)から読む:
      SetupPath  … Office展開ツールの setup.exe の場所(必須。空なら止まる)
      SourcePath … 落としておいた Office 本体を置くフォルダ(USB や \\サーバー\共有 も可。空ならネットから)
      License    … ライセンスの種類 1/2/3(空なら実行時に聞く)
      ProductKey … License=3 のときのプロダクトキー(空なら KMS で認証)
#>
param(
    [switch]$Download   # 付けると、Office 本体を SourcePath に落とすだけ(インストールはしない)
)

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

# setup.exe の場所(必須。相対パスならこのスクリプトのフォルダから見た場所)
#   同じフォルダにほかのツールの setup.exe があっても取り違えないよう、勝手には探さない
$SETUP_EXE = $setting['SetupPath']
if (-not $SETUP_EXE) {
    Write-Host "[NG] office.txt に SetupPath が書かれていません: $SETTING_TXT" -ForegroundColor Red
    Write-Host '     office.sample.txt を office.txt という名前でコピーして、Office展開ツールの setup.exe の場所を書いてください。' -ForegroundColor Red
    Exit-Script 1
}
if (-not [IO.Path]::IsPathRooted($SETUP_EXE)) { $SETUP_EXE = Join-Path $PSScriptRoot $SETUP_EXE }

if (-not (Test-Path $SETUP_EXE -PathType Leaf)) {
    Write-Host "setup.exe が見つかりません: $SETUP_EXE" -ForegroundColor Red
    Write-Host 'Microsoftのサイトで「Office 展開ツール」をダウンロードして実行し、' -ForegroundColor Red
    Write-Host '出てきた setup.exe の場所を office.txt の SetupPath に書いてください。' -ForegroundColor Red
    Exit-Script 1
}
$SETUP_EXE = (Resolve-Path $SETUP_EXE).Path
Write-Host "setup.exe: $SETUP_EXE"

# Office 本体を置くフォルダ(相対パスならこのスクリプトのフォルダから見た場所)
$source = $setting['SourcePath']
if ($source -and -not [IO.Path]::IsPathRooted($source)) { $source = Join-Path $PSScriptRoot $source }
if ($Download -and -not $source) {
    Write-Host '[NG] -Download を使うときは、office.txt の SourcePath に落とし先のフォルダを書いてください。' -ForegroundColor Red
    Exit-Script 1
}
if ($source -and -not $Download -and -not (Test-Path (Join-Path $source 'Office\Data'))) {
    Write-Host "[NG] SourcePath に Office 本体がありません: $source" -ForegroundColor Red
    Write-Host '     先に .\Install-Office.ps1 -Download を実行して、Office 本体を落としておいてください。' -ForegroundColor Red
    Exit-Script 1
}
if ($source) { Write-Host "Office 本体の場所: $source" }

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

if ($Download) { $pidKey = '' }   # 落とすだけならキーはいらない
$pidAttr    = if ($pidKey) { " PIDKEY=`"$pidKey`"" } else { '' }
$sourceAttr = if ($source) { " SourcePath=`"$source`"" } else { '' }

# 2. 設定ファイルの中身
#   SourcePath               … Office 本体の場所(書いたときだけ。-Download では落とし先、インストールではここから入れる)
#   OfficeClientEdition="64" … 64ビット
#   MigrateArch="TRUE"       … 32ビット版が入っていたら64ビットに入れ替える
#   ExcludeApp               … 入れないアプリ(Teams、OneDrive、OneDrive for Business の古い同期アプリ)
#   RemoveMSI                … 古いMSI版のOfficeを消す
#   Display Level="None"     … 画面を出さない
#   FORCEAPPSHUTDOWN         … Officeが開いていても強制的に閉じて進める
$xml = @"
<Configuration>
  <Add$sourceAttr OfficeClientEdition="64" Channel="$channel" MigrateArch="TRUE">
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

# -Download: Office 本体を SourcePath に落として終わり
if ($Download) {
    New-Item -Path $source -ItemType Directory -Force | Out-Null
    $xml | Set-Content -Path $CONFIG_XML -Encoding UTF8
    Write-Host "`n--- Office 本体をダウンロードします(インストールはしません) ---" -ForegroundColor Cyan
    Write-Host "  製品: $label($productId)/ 64ビット / 日本語"
    Write-Host "  落とし先: $source"
    Write-Host 'ダウンロード中です(数GBあるので時間がかかります)...'
    $p = Start-Process -FilePath $SETUP_EXE -ArgumentList '/download', "`"$CONFIG_XML`"" -Wait -PassThru
    if ($p.ExitCode -eq 0) {
        Write-Host '[OK] Office 本体をダウンロードしました。各PCではオプションなしで実行すればここから入ります' -ForegroundColor Green
        Exit-Script 0
    }
    Write-Host "[NG] ダウンロードに失敗しました(終了コード: $($p.ExitCode))" -ForegroundColor Red
    Exit-Script 1
}

# 3. 確認
Write-Host "`n--- この内容でインストールします ---" -ForegroundColor Cyan
Write-Host "  製品: $label($productId)"
Write-Host '  64ビット / 日本語 / 画面なし / Teams・OneDriveは入れない / 古いOfficeは消す / 自動更新あり'
if ($pidKey) { Write-Host '  プロダクトキー: 入力あり' }
Write-Host '  ※ 開いているOfficeは強制的に閉じます'

# 4. 設定ファイルを書いて実行
$xml | Set-Content -Path $CONFIG_XML -Encoding UTF8
Write-Host "設定ファイルを作成しました: $CONFIG_XML"
if ($source) { Write-Host "  Office 本体: $source から入れる(ネットからは落とさない)" }
if ($source) { Write-Host 'インストール中です(数分〜10分ほどかかります)...' }
else         { Write-Host 'インストール中です(ダウンロードがあるので10分以上かかることがあります)...' }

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
