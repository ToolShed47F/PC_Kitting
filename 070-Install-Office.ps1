<#
.SYNOPSIS
    キッティング用: 用意しておいた設定ファイル(XML)で、Office展開ツールを使って Office をインストールする。

.DESCRIPTION
    このスクリプトと同じフォルダの office.txt から、setup.exe と設定ファイル(XML)の場所を読み、
    setup.exe /configure <XML> でインストールする。製品の種類・言語・入れないアプリなどは、すべて XML に書いておく。
    Office 本体は、XML に SourcePath が無ければ setup.exe と同じフォルダから入れる。
    そこには先に -Download を付けて1回だけ実行して、Office 本体を落としておく。

.EXAMPLE
    .\070-Install-Office.ps1             # インストール
    .\070-Install-Office.ps1 -Download   # 最初の1回だけ: Office 本体を落とす(インストールはしない)

.NOTES
    管理者として開いたPowerShellで実行すること。-Download のときだけインターネット接続が必要。
    office.txt(office.sample.txt をコピーして作る)に書くもの:
      SetupPath  … Office展開ツールの setup.exe の場所(必須)
      ConfigPath … 設定ファイル(XML)の場所(必須)
    相対パスなら、このスクリプトのフォルダから見た場所になる。
#>
param(
    [switch]$Download   # 付けると、Office 本体を落とすだけ(インストールはしない)
)

$SETTING_TXT = Join-Path $PSScriptRoot 'office.txt'

function Exit-Script([int]$Code) {
    exit $Code   # 自動化のため、Enter 待ちはしない
}

# office.txt の値を、ファイルの場所(フルパス)にして返す。無ければ止まる
function Get-PathSetting([hashtable]$Setting, [string]$Name, [string]$What) {
    $v = $Setting[$Name]
    if (-not $v) {
        Write-Host "[NG] office.txt に $Name($What の場所)が書かれていません: $SETTING_TXT" -ForegroundColor Red
        Exit-Script 1
    }
    if (-not [IO.Path]::IsPathRooted($v)) { $v = Join-Path $PSScriptRoot $v }
    if (-not (Test-Path $v -PathType Leaf)) {
        Write-Host "[NG] $What が見つかりません: $v" -ForegroundColor Red
        Exit-Script 1
    }
    return (Resolve-Path $v).Path
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== Office のインストール ===' -ForegroundColor Cyan

# 1. office.txt を読む(「名前=値」の形。# で始まる行と空行は無視)
if (-not (Test-Path $SETTING_TXT)) {
    Write-Host "[NG] 設定ファイルがありません: $SETTING_TXT" -ForegroundColor Red
    Write-Host '     office.sample.txt を office.txt という名前でコピーして、中身を書き換えてください。' -ForegroundColor Red
    Exit-Script 1
}
$setting = @{}
foreach ($line in Get-Content -Path $SETTING_TXT -Encoding UTF8) {
    $t = $line.Trim()
    if (-not $t -or $t.StartsWith('#')) { continue }
    $i = $t.IndexOf('=')
    if ($i -lt 1) { continue }
    $setting[$t.Substring(0, $i).Trim()] = $t.Substring($i + 1).Trim().Trim('"')
}

# 2. setup.exe と XML の場所(同じフォルダのファイルを勝手に使うことはしない)
$setupExe  = Get-PathSetting $setting 'SetupPath'  'setup.exe'
$configXml = Get-PathSetting $setting 'ConfigPath' '設定ファイル(XML)'

# XML の中身を確かめる
try {
    [xml]$doc = Get-Content -Path $configXml -Raw -Encoding UTF8
} catch {
    Write-Host "[NG] 設定ファイル(XML)を読めません。書き方が正しいか確認してください: $configXml" -ForegroundColor Red
    Exit-Script 1
}
$add = $doc.Configuration.Add
if (-not $add -or -not $add.Product) {
    Write-Host "[NG] 設定ファイル(XML)に <Add> と <Product> がありません: $configXml" -ForegroundColor Red
    Exit-Script 1
}
$products = @($add.Product | ForEach-Object { $_.ID }) -join ', '

# Office 本体の場所: XML に SourcePath があればそこ、無ければ setup.exe と同じフォルダ
$source = "$($add.SourcePath)".Trim()
if (-not $source) { $source = Split-Path $setupExe }
elseif (-not [IO.Path]::IsPathRooted($source)) { $source = Join-Path (Split-Path $setupExe) $source }

Write-Host "  setup.exe : $setupExe"
Write-Host "  設定(XML) : $configXml"
Write-Host "  製品      : $products"
Write-Host "  本体の場所: $source"

# 3-a. -Download: Office 本体を落として終わり
if ($Download) {
    Write-Host "`nOffice 本体をダウンロードします(インストールはしません。数GBあるので時間がかかります)..." -ForegroundColor Cyan
    $p = Start-Process -FilePath $setupExe -ArgumentList '/download', "`"$configXml`"" -Wait -PassThru
    if ($p.ExitCode -eq 0) {
        Write-Host '[OK] Office 本体をダウンロードしました。各PCではオプションなしで実行すればここから入ります' -ForegroundColor Green
        Exit-Script 0
    }
    Write-Host "[NG] ダウンロードに失敗しました(終了コード: $($p.ExitCode))" -ForegroundColor Red
    Exit-Script 1
}

# 3-b. インストール(本体が無ければ止まる。勝手にネットから落とさない)
if (-not (Test-Path (Join-Path $source 'Office\Data'))) {
    Write-Host "[NG] Office 本体がありません: $source" -ForegroundColor Red
    Write-Host '     先に .\070-Install-Office.ps1 -Download を実行して、Office 本体を落としておいてください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host "`nインストール中です(数分〜10分ほどかかります)..." -ForegroundColor Cyan
$p = Start-Process -FilePath $setupExe -ArgumentList '/configure', "`"$configXml`"" -Wait -PassThru

if ($p.ExitCode -eq 0) {
    Write-Host '[OK] Office をインストールしました。使う人が Word などを開いて、自分のアカウントでサインインすれば認証されます' -ForegroundColor Green
    Exit-Script 0
} else {
    Write-Host "[NG] インストールに失敗しました(終了コード: $($p.ExitCode))" -ForegroundColor Red
    Write-Host "     ログ: $env:TEMP と C:\Windows\Temp の中の、PC名で始まる .log ファイル" -ForegroundColor Red
    Exit-Script 1
}
