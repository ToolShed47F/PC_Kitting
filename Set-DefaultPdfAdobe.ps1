<#
.SYNOPSIS
    キッティング用: PDF を開く既定のアプリを Adobe Acrobat Reader にする。

.DESCRIPTION
    設定 →「アプリ」→「既定のアプリ」で .pdf を Adobe Acrobat Reader にするのと同じ。
    Windows の決まりで、既定のアプリはスクリプトから今のユーザーに直接は変えられないため、
    Microsoft の公式な方法(DISM の既定のアプリの関連付け)で設定する。
      - 今の関連付けを書き出し、.pdf だけ Adobe に書き換えて読み込ませる(ほかの関連付けはそのまま)
      - このあと初めてログオンするユーザー全員に効く

.EXAMPLE
    .\Set-DefaultPdfAdobe.ps1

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

Write-Host '=== PDF の既定のアプリを Adobe Acrobat Reader にする ===' -ForegroundColor Cyan

# 1. Adobe が入っているか(PDF の種類名があるか)
$progId = $ADOBE_PROGIDS | Where-Object { Test-Path -LiteralPath "HKLM:\SOFTWARE\Classes\$_" } | Select-Object -First 1
if (-not $progId) {
    Write-Host 'Adobe Acrobat Reader が見つかりません。先に Install-AdobeReader.ps1 で入れてください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host "  Adobe の種類名: $progId"
Write-Host '  対象: このあと初めてログオンするユーザー全員'
Write-Host '  ※ 今のユーザーや、もうログオンしたことのあるユーザーには効きません'
if (-not (Read-YesNo "`n設定しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

New-Item -Path $WORK_DIR -ItemType Directory -Force | Out-Null

# 2. 今の関連付けを書き出す
Dism.exe /Online /Export-DefaultAppAssociations:"$XML_PATH" | Out-Null
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $XML_PATH)) {
    Write-Host "[NG] 今の関連付けを書き出せませんでした(DISM 終了コード: $LASTEXITCODE)" -ForegroundColor Red
    Exit-Script 1
}

# 3. .pdf だけ Adobe に書き換える
try {
    [xml]$doc = Get-Content -Path $XML_PATH -Raw -Encoding UTF8
    $root = $doc.DocumentElement
    $pdf = $root.SelectNodes('Association') | Where-Object { $_.GetAttribute('Identifier') -eq '.pdf' } | Select-Object -First 1
    if (-not $pdf) {
        $pdf = $doc.CreateElement('Association')
        $pdf.SetAttribute('Identifier', '.pdf')
        [void]$root.AppendChild($pdf)
    }
    $pdf.SetAttribute('ProgId', $progId)
    $pdf.SetAttribute('ApplicationName', 'Adobe Acrobat')
    $doc.Save($XML_PATH)
} catch {
    Write-Host "[NG] 関連付けのファイルを書き換えられませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 4. 読み込ませる
Dism.exe /Online /Import-DefaultAppAssociations:"$XML_PATH" | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[NG] 関連付けを読み込ませられませんでした(DISM 終了コード: $LASTEXITCODE)" -ForegroundColor Red
    Exit-Script 1
}

Write-Host '[OK] PDF の既定のアプリを Adobe にしました(このあと初めてログオンするユーザーから効きます)' -ForegroundColor Green
Write-Host "  書き換えたファイル: $XML_PATH"
Exit-Script 0
