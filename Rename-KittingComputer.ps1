<#
.SYNOPSIS
    キッティング用: PC名を対話式で変更する。

.DESCRIPTION
    新しいPC名を聞いて、15文字以内・英数字とハイフンだけかを確かめてから変更する。
    ドメインに参加しているPCなら、ドメイン管理者の資格情報も聞く。
    最後に、今すぐ再起動するかを聞く(再起動しないと新しい名前にならない)。

.EXAMPLE
    .\Rename-KittingComputer.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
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

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== PC名の変更 ===' -ForegroundColor Cyan

$cs = Get-CimInstance Win32_ComputerSystem
$current = $env:COMPUTERNAME
Write-Host "  今のPC名: $current"
if ($cs.PartOfDomain) { Write-Host "  ドメイン: $($cs.Domain)(参加中)" }
else                  { Write-Host '  ドメイン: 参加していない' }

# 1. 新しいPC名
while ($true) {
    $newName = (Read-Host "`n新しいPC名").Trim()
    if (-not $newName) {
        Write-Host '  空にはできません。' -ForegroundColor Yellow; continue
    }
    if ($newName.Length -gt 15) {
        Write-Host '  15文字以内にしてください(16文字以上だと名前が2つにずれる)。' -ForegroundColor Yellow; continue
    }
    if ($newName -notmatch '^[A-Z0-9-]+$') {
        Write-Host '  英数字とハイフンだけにしてください。' -ForegroundColor Yellow; continue
    }
    if ($newName -match '^\d+$') {
        Write-Host '  数字だけの名前は使えません。' -ForegroundColor Yellow; continue
    }
    if ($newName.StartsWith('-') -or $newName.EndsWith('-')) {
        Write-Host '  先頭と最後にハイフンは使えません。' -ForegroundColor Yellow; continue
    }
    if ($newName -eq $current) {
        Write-Host '  今のPC名と同じです。' -ForegroundColor Yellow; continue
    }
    break
}

# 2. 確認
Write-Host "`n--- この内容で変更します ---" -ForegroundColor Cyan
Write-Host "  $current → $newName"
if ($cs.PartOfDomain) { Write-Host '  ドメイン参加中なので、AD上のコンピューター名も変わります(ドメイン管理者の資格情報が必要)' }
if (-not (Read-YesNo "`n変更しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

# 3. 変更
try {
    if ($cs.PartOfDomain) {
        Write-Host 'ドメイン管理者のユーザー名とパスワードを入力してください(ユーザー名は「ドメイン名\ユーザー名」の形)。'
        $cred = Get-Credential -Message 'ドメイン管理者の資格情報'
        if (-not $cred) {
            Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
            Exit-Script 0
        }
        Rename-Computer -NewName $newName -DomainCredential $cred -Force -ErrorAction Stop
    } else {
        Rename-Computer -NewName $newName -Force -ErrorAction Stop
    }
    Write-Host "[OK] PC名を $newName に変更しました(再起動後に反映)" -ForegroundColor Green
} catch {
    Write-Host "[NG] 変更できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 4. 再起動
if (Read-YesNo "`n今すぐ再起動しますか?") {
    Restart-Computer -Force
} else {
    Write-Host '新しい名前は再起動するまで反映されません。あとで再起動してください。' -ForegroundColor Yellow
    Exit-Script 0
}
