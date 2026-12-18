<#
.SYNOPSIS
    キッティング用: PDF を開く既定のアプリを Adobe Acrobat Reader にする。

.DESCRIPTION
    設定 →「アプリ」→「既定のアプリ」で .pdf を Adobe Acrobat Reader にするのと同じ。
    Windows の決まりで、既定のアプリはスクリプトから今のユーザーに直接は変えられないため、
    Microsoft の公式な方法(DISM の既定のアプリの関連付け)で設定する。
      - .pdf だけを書いた関連付けのファイルを作って読み込ませる
        (今ログオンしている管理者の関連付けは引き継がない。ほかの種類は Windows の標準のまま)
      - このあと初めてログオンするユーザー全員に効く

.EXAMPLE
    .\080-Set-DefaultPdfAdobe.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。Adobe Acrobat Reader を入れてから実行すること。
    使用者ユーザーが初めてログオンする前に実行すること(ログオン済みのユーザーには効かない)。
#>

$WORK_DIR = 'C:\ProgramData\Kitting'
$XML_PATH = Join-Path $WORK_DIR 'DefaultAppAssociations.xml'

# Adobe の PDF の種類名(新しい 64bit 版 Reader / 古い 32bit 版 Reader の順に探す)
$ADOBE_PROGIDS = @('Acrobat.Document.DC', 'AcroExch.Document.DC')

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== PDF の既定のアプリを Adobe Acrobat Reader にする ===' -ForegroundColor Cyan

# 1. Adobe が入っているか(PDF の種類名があるか)
$progId = $ADOBE_PROGIDS | Where-Object { Test-Path -LiteralPath "HKLM:\SOFTWARE\Classes\$_" } | Select-Object -First 1
if (-not $progId) {
    Write-Host 'Adobe Acrobat Reader が見つかりません。先に 075-Install-AdobeReader.ps1 で入れてください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host "  Adobe の種類名: $progId"
Write-Host '  対象: このあと初めてログオンするユーザー全員'
Write-Host '  ※ 今のユーザーや、もうログオンしたことのあるユーザーには効きません'

New-Item -Path $WORK_DIR -ItemType Directory -Force | Out-Null

# 2. .pdf だけを書いた関連付けのファイルを作る(管理者のほかの関連付けを新しいユーザーに持ち込まないため)
try {
    $doc = New-Object xml
    [void]$doc.AppendChild($doc.CreateXmlDeclaration('1.0', 'UTF-8', $null))
    $root = $doc.CreateElement('DefaultAssociations')
    [void]$doc.AppendChild($root)
    $pdf = $doc.CreateElement('Association')
    $pdf.SetAttribute('Identifier', '.pdf')
    $pdf.SetAttribute('ProgId', $progId)
    $pdf.SetAttribute('ApplicationName', 'Adobe Acrobat')
    [void]$root.AppendChild($pdf)
    $doc.Save($XML_PATH)
} catch {
    Write-Host "[NG] 関連付けのファイルを作れませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

Dism.exe /Online /Import-DefaultAppAssociations:"$XML_PATH" | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[NG] 関連付けを読み込ませられませんでした(DISM 終了コード: $LASTEXITCODE)" -ForegroundColor Red
    Exit-Script 1
}

Write-Host '[OK] PDF の既定のアプリを Adobe にしました(このあと初めてログオンするユーザーから効きます)' -ForegroundColor Green
Write-Host "  書き換えたファイル: $XML_PATH"
Exit-Script 0
