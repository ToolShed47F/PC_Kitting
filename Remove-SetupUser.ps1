<#
.SYNOPSIS
    キッティング用: 初回起動時に作った作業用ユーザー(設定ユーザー)とプロファイルを対話式で削除する。

.DESCRIPTION
    ローカルユーザーの一覧を表示し、削除するユーザー名を聞く。
    Y を押したときだけ、ユーザーと C:\Users 配下のプロファイルを削除する。

.EXAMPLE
    .\Remove-SetupUser.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    削除するユーザー以外(New-KittingUsers.ps1 で作った管理者など)でログオンして実行すること。
#>

$SID_ADMINISTRATORS = 'S-1-5-32-544'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

function Read-YesNo([string]$Message) {
    while ($true) {
        $a = Read-Host "$Message (Y/N)"
        if ($a -match '^[yYｙＹ]$') { return $true }
        if ($a -match '^[nNｎＮ]$') { return $false }
    }
}

Write-Host '=== 作業用ユーザーの削除 ===' -ForegroundColor Cyan
Write-Host "今ログオンしているユーザー: $env:USERNAME`n"

# 組み込みユーザー(Administrator, Guest など)は一覧から外す
$builtIn = '-500$|-501$|-503$|-504$'
Get-LocalUser | Where-Object { $_.SID.Value -notmatch $builtIn } |
    Format-Table Name, FullName, Enabled -AutoSize

while ($true) {
    $name = (Read-Host '削除するユーザー名(Enterだけで中止)').Trim()
    if (-not $name) {
        Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
        Exit-Script 0
    }
    $target = Get-LocalUser -Name $name -ErrorAction SilentlyContinue
    if (-not $target) {
        Write-Host "  $name というユーザーはいません。" -ForegroundColor Yellow
        continue
    }
    if ($name -eq $env:USERNAME) {
        Write-Host '  ログオン中のユーザーは削除できません。別のユーザーでログオンし直して実行してください。' -ForegroundColor Yellow
        continue
    }
    if ($target.SID.Value -match $builtIn) {
        Write-Host '  組み込みユーザーは削除できません。' -ForegroundColor Yellow
        continue
    }
    break
}

# 管理者が誰もいなくならないか確認
$admins = @(Get-LocalGroupMember -SID $SID_ADMINISTRATORS | Where-Object {
    $_.PrincipalSource -eq 'Local' -and $_.ObjectClass -eq 'User' -and $_.SID.Value -ne $target.SID.Value
} | Where-Object {
    $u = Get-LocalUser -SID $_.SID -ErrorAction SilentlyContinue
    $u -and $u.Enabled -and $u.SID.Value -notmatch '-500$'
})
if ($admins.Count -eq 0) {
    Write-Host "$name を消すと、使えるローカル管理者がいなくなります。先に管理者ユーザーを作ってください。" -ForegroundColor Red
    Exit-Script 1
}

$sid = $target.SID.Value
$userProfile = Get-CimInstance Win32_UserProfile | Where-Object SID -eq $sid
Write-Host "`n--- この内容で削除します ---" -ForegroundColor Cyan
Write-Host "  ユーザー: $name"
if ($userProfile) { Write-Host "  プロファイル: $($userProfile.LocalPath)" }
else          { Write-Host '  プロファイル: なし(一度もログオンしていない)' }

if (-not (Read-YesNo "`n削除しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

try {
    Remove-LocalUser -Name $name -ErrorAction Stop
    Write-Host "[OK] ユーザー $name を削除しました" -ForegroundColor Green
} catch {
    Write-Host "[NG] ユーザー $name を削除できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

if ($userProfile) {
    try {
        $userProfile | Remove-CimInstance -ErrorAction Stop
        Write-Host "[OK] プロファイル $($userProfile.LocalPath) を削除しました" -ForegroundColor Green
    } catch {
        Write-Host "[NG] プロファイルを削除できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host '     サインアウトが残っている可能性があります。再起動してからもう一度実行してください。' -ForegroundColor Red
    }
}

Write-Host "`n--- ローカルユーザー ---"
Get-LocalUser | Format-Table Name, FullName, Enabled -AutoSize

Exit-Script 0
