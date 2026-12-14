<#
.SYNOPSIS
    キッティング用: 今つながっているネットワークを「パブリック」から「プライベート」にする。

.DESCRIPTION
    設定 →「ネットワークとインターネット」→ 接続のプロパティ →「ネットワーク プロファイルの種類」を
    「プライベート ネットワーク」にするのと同じ。
    パブリックになっている接続を一覧で出し、Y を押したときだけプライベートにする。

.EXAMPLE
    .\Set-NetworkPrivate.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    設定されるのは今つながっているネットワークだけ。あとで初めてつなぐWi-Fiなどは、そのとき改めて設定する。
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

$CATEGORY_JA = @{ Public = 'パブリック'; Private = 'プライベート'; DomainAuthenticated = 'ドメイン' }

function Show-Profiles($Profiles) {
    $Profiles | Select-Object @{ n = 'アダプター'; e = { $_.InterfaceAlias } },
                              @{ n = 'ネットワーク名'; e = { $_.Name } },
                              @{ n = '種類'; e = { $CATEGORY_JA["$($_.NetworkCategory)"] } } |
        Format-Table -AutoSize | Out-Host
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== ネットワークをプライベートにする ===' -ForegroundColor Cyan

$all = @(Get-NetConnectionProfile)
if ($all.Count -eq 0) {
    Write-Host 'つながっているネットワークがありません。LANケーブルかWi-Fiをつないでから実行してください。' -ForegroundColor Yellow
    Exit-Script 1
}
Write-Host "`n--- 今つながっているネットワーク ---"
Show-Profiles $all

$targets = @($all | Where-Object NetworkCategory -eq 'Public')
if ($targets.Count -eq 0) {
    Write-Host 'パブリックのネットワークはありません。変更は不要です。' -ForegroundColor Green
    Exit-Script 0
}

Write-Host "--- プライベートにするもの ---" -ForegroundColor Cyan
$targets | ForEach-Object { Write-Host "  $($_.InterfaceAlias)($($_.Name))" }
if (-not (Read-YesNo "`nプライベートにしますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

$ng = $false
foreach ($t in $targets) {
    try {
        Set-NetConnectionProfile -InterfaceIndex $t.InterfaceIndex -NetworkCategory Private -ErrorAction Stop
        Write-Host "[OK] $($t.InterfaceAlias)($($t.Name))をプライベートにしました" -ForegroundColor Green
    } catch {
        Write-Host "[NG] $($t.InterfaceAlias)を変更できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}

Write-Host "`n--- 変更後 ---"
Show-Profiles @(Get-NetConnectionProfile)
if ($ng) { Exit-Script 1 }
Exit-Script 0
