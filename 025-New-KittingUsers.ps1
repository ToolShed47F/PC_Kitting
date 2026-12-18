<#
.SYNOPSIS
    キッティング用: ローカルの管理者ユーザーと使用者ユーザーを対話式で作成する。

.DESCRIPTION
    実行すると、ユーザー名・フルネーム・パスワードを順番に聞く。
    パスワードは2回入力し、一致しなければ聞き直す。
    管理者ユーザーも使用者ユーザーも、パスワードは無期限にする。
    最後に内容を表示し、Y を押したときだけ作成する。

.EXAMPLE
    .\025-New-KittingUsers.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    作業用ユーザーの削除は 210-Remove-SetupUser.ps1 で別に行う。
#>

# グループはSIDで指定(OSの言語に関係なく動く)
$SID_ADMINISTRATORS = 'S-1-5-32-544'
$SID_USERS          = 'S-1-5-32-545'

function Exit-Script([int]$Code) {
    exit $Code
}

# 管理者として実行されているか確認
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

function Read-UserName([string]$Label, [switch]$AllowSkip) {
    while ($true) {
        $prompt = if ($AllowSkip) { "$Label のユーザー名(ログオン名、Enterだけでユーザー作成をとばす)" } else { "$Label のユーザー名(ログオン名)" }
        $name = (Read-Host $prompt).Trim()
        if (-not $name) {
            if ($AllowSkip) { return '' }
            Write-Host '  空にはできません。' -ForegroundColor Yellow
            continue
        }
        if ($name.Length -gt 20) {
            Write-Host '  20文字以内にしてください。' -ForegroundColor Yellow
            continue
        }
        if ($name -match '["/\\\[\]:;|=,+*?<>@]') {
            Write-Host '  次の記号は使えません: " / \ [ ] : ; | = , + * ? < > @' -ForegroundColor Yellow
            continue
        }
        if (Get-LocalUser -Name $name -ErrorAction SilentlyContinue) {
            Write-Host "  $name は既にこのPCにいます。別の名前にしてください。" -ForegroundColor Yellow
            continue
        }
        return $name
    }
}

function ConvertTo-PlainText([Security.SecureString]$Secure) {
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Secure)
    try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
}

function Read-Password([string]$Name) {
    while ($true) {
        $pw1 = Read-Host "$Name のパスワード" -AsSecureString
        $pw2 = Read-Host "$Name のパスワード(確認のためもう一度)" -AsSecureString
        if ((ConvertTo-PlainText $pw1) -cne (ConvertTo-PlainText $pw2)) {
            Write-Host '  パスワードが一致しません。もう一度入力してください。' -ForegroundColor Yellow
            continue
        }
        if ($pw1.Length -eq 0) {
            if (-not (Read-YesNo '  パスワードが空です。空のままでいいですか?')) { continue }
        }
        return $pw1
    }
}

function New-KittingUser($Info) {
    try {
        $params = @{ Name = $Info.Name; FullName = $Info.FullName; ErrorAction = 'Stop' }
        if ($Info.Password.Length -eq 0) { $params.NoPassword = $true }
        else { $params.Password = $Info.Password }
        New-LocalUser @params | Out-Null
    } catch {
        Write-Host "[NG] $($Info.Name) を作成できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        return
    }
    # パスワードを無期限にする(-NoPassword と -PasswordNeverExpires は New-LocalUser で一緒に使えないので、作ったあとで設定する)
    try {
        Set-LocalUser -Name $Info.Name -PasswordNeverExpires $true -ErrorAction Stop
    } catch {
        Write-Host "[NG] $($Info.Name) のパスワードを無期限にできませんでした: $($_.Exception.Message)" -ForegroundColor Red
    }
    try {
        Add-LocalGroupMember -SID $Info.GroupSid -Member $Info.Name -ErrorAction Stop
        Write-Host "[OK] $($Info.Name) を作成しました($($Info.Label))" -ForegroundColor Green
    } catch {
        Write-Host "[NG] $($Info.Name) は作成しましたが、グループに追加できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host '=== ローカルユーザーの作成 ===' -ForegroundColor Cyan

# 1. 管理者ユーザー
Write-Host "`n--- 管理者ユーザー(Administrators、パスワード無期限) ---"
$adminName = Read-UserName '管理者' -AllowSkip
if (-not $adminName) {
    Write-Host '[SKIP] ユーザーは作成しませんでした(作成済みのときなど)' -ForegroundColor Yellow
    Exit-Script 0
}
$adminFull = Read-Host '管理者 のフルネーム(Enterで「管理者」)'
if (-not $adminFull) { $adminFull = '管理者' }
$adminPw = Read-Password $adminName

# 2. 使用者ユーザー
Write-Host "`n--- 使用者ユーザー(標準ユーザー、パスワード無期限) ---"
while ($true) {
    $userName = Read-UserName '使用者'
    if ($userName -ne $adminName) { break }
    Write-Host '  管理者と同じ名前にはできません。' -ForegroundColor Yellow
}
$userFull = Read-Host '使用者 のフルネーム(Enterで省略)'
$userPw = Read-Password $userName

$users = @(
    @{ Label = '管理者'; Name = $adminName; FullName = $adminFull; Password = $adminPw; GroupSid = $SID_ADMINISTRATORS },
    @{ Label = '使用者'; Name = $userName;  FullName = $userFull;  Password = $userPw;  GroupSid = $SID_USERS }
)

# 3. 確認
Write-Host "`n--- この内容で作成します ---" -ForegroundColor Cyan
foreach ($u in $users) {
    $pwText = if ($u.Password.Length -eq 0) { '空' } else { '設定あり' }
    Write-Host ("  {0}: {1}  フルネーム: {2}  パスワード: {3}" -f $u.Label, $u.Name, $u.FullName, $pwText)
}

# 4. 作成
Write-Host ''
foreach ($u in $users) { New-KittingUser $u }

# 5. 結果
Write-Host "`n--- ローカルユーザー ---"
Get-LocalUser | Format-Table Name, FullName, Enabled, PasswordExpires -AutoSize
Write-Host '--- Administrators グループ ---'
Get-LocalGroupMember -SID $SID_ADMINISTRATORS | Format-Table Name, PrincipalSource -AutoSize

Exit-Script 0
