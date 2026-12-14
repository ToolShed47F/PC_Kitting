<#
.SYNOPSIS
    キッティング用: Adobe Acrobat Reader (64bit) を winget でサイレントインストールする。

.EXAMPLE
    .\Install-AdobeReader.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。インターネット接続が必要。
    PC全体(全ユーザー)に入れる。
#>

$PACKAGE_ID = 'Adobe.Acrobat.Reader.64-bit'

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

Write-Host '=== Adobe Acrobat Reader のインストール ===' -ForegroundColor Cyan

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host 'winget が見つかりません。Microsoft Store で「アプリ インストーラー」を更新してから、もう一度実行してください。' -ForegroundColor Red
    Exit-Script 1
}

# 既に入っているか確認
winget list --id $PACKAGE_ID -e --accept-source-agreements | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host '[SKIP] Adobe Acrobat Reader は既に入っています' -ForegroundColor Yellow
    winget list --id $PACKAGE_ID -e
    Exit-Script 0
}

if (-not (Read-YesNo 'Adobe Acrobat Reader をインストールしますか?')) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

Write-Host 'インストール中です(数分かかります)...'
winget install --id $PACKAGE_ID -e --scope machine --silent --accept-package-agreements --accept-source-agreements

if ($LASTEXITCODE -eq 0) {
    Write-Host '[OK] Adobe Acrobat Reader をインストールしました' -ForegroundColor Green
    winget list --id $PACKAGE_ID -e
    Exit-Script 0
} else {
    Write-Host "[NG] インストールに失敗しました(終了コード: $LASTEXITCODE)" -ForegroundColor Red
    Write-Host '     インターネットにつながっているか確認してください。' -ForegroundColor Red
    Exit-Script 1
}
