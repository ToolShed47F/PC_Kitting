<#
.SYNOPSIS
    キッティング用: DocuCentre / Apeos(ApeosPort など)のプリンターを、全部「白黒」が既定になるようにする。

.DESCRIPTION
    プリンターの名前かドライバー名に DocuCentre / Apeos が入っているものを探して一覧を出し、
    Y を押したときだけ、印刷の既定値(印刷設定のカラーモード)を白黒にする。
    プリンター自体の既定値を変えるので、PC全体(全ユーザー)に効く。

.EXAMPLE
    .\Set-PrintersMonochrome.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    プリンターを追加(Add-Printers.ps1)したあとに実行すること。
#>

# 対象にするプリンター(名前かドライバー名に入っていれば対象)
$PATTERNS = @('*DocuCentre*', '*Apeos*')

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

function Get-ColorText([string]$Name) {
    $c = Get-PrintConfiguration -PrinterName $Name -ErrorAction SilentlyContinue
    if ($null -eq $c) { return '不明' }
    if ($c.Color) { return 'カラー' } else { return '白黒' }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== DocuCentre / Apeos のプリンターを白黒にする ===' -ForegroundColor Cyan

$targets = @(Get-Printer | Where-Object {
    $p = $_
    $PATTERNS | Where-Object { $p.Name -like $_ -or $p.DriverName -like $_ }
} | Sort-Object Name)

if ($targets.Count -eq 0) {
    Write-Host 'DocuCentre / Apeos のプリンターが見つかりません。先にプリンターを追加してください。' -ForegroundColor Yellow
    Exit-Script 0
}

Write-Host "`n--- 対象のプリンター ---" -ForegroundColor Cyan
$targets | Select-Object @{ n = 'プリンター'; e = { $_.Name } },
                         @{ n = 'ドライバー'; e = { $_.DriverName } },
                         @{ n = '今の既定'; e = { Get-ColorText $_.Name } } |
    Format-Table -AutoSize | Out-Host

if (-not (Read-YesNo '全部、既定を白黒にしますか?')) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

$ng = $false
foreach ($t in $targets) {
    try {
        Set-PrintConfiguration -PrinterName $t.Name -Color $false -ErrorAction Stop
        $now = Get-ColorText $t.Name
        if ($now -eq '白黒') {
            Write-Host "[OK] $($t.Name) を白黒にしました" -ForegroundColor Green
        } else {
            Write-Host "[NG] $($t.Name) は設定しましたが、確認すると「$now」のままです(ドライバーが対応していない可能性)" -ForegroundColor Red
            $ng = $true
        }
    } catch {
        Write-Host "[NG] $($t.Name) を設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}

if ($ng) {
    Write-Host "`nうまくいかなかったプリンターは、「プリンターのプロパティ」→「詳細設定」→「既定値」で白黒にしてください。" -ForegroundColor Yellow
    Exit-Script 1
}
Exit-Script 0
