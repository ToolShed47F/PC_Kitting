<#
.SYNOPSIS
    キッティング用: 複合機のスキャンの保存先フォルダ(ユーザーフォルダ直下の scan)を作り、Everyone フルコントロールで共有する。

.DESCRIPTION
    1. ユーザーを選ぶ(C:\Users\ユーザー名 のフォルダがあるユーザーだけ)
    2. C:\Users\ユーザー名\scan を作る
    3. 共有名 scan で共有し、共有のアクセス許可を Everyone フルコントロールにする
    4. ファイル共有のファイアウォール(プライベート)が閉じていれば開ける

.EXAMPLE
    .\New-ScanFolder.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーで一度ログオンして、C:\Users\ユーザー名 ができてから実行すること
    (無いうちにフォルダを作ると、あとでログオンしたとき別名のユーザーフォルダができてしまう)。
#>

$FOLDER_NAME = 'scan'
$SHARE_NAME  = 'scan'
$SID_EVERYONE = 'S-1-1-0'
$FW_GROUP = '@FirewallAPI.dll,-28502'   # 「ファイルとプリンターの共有」(OSの言語に関係なく指定できる)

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

Write-Host '=== スキャンの保存先フォルダ(scan)を作って共有する ===' -ForegroundColor Cyan

# Everyone の名前(OSの言語に関係なくSIDから引く)
$everyone = (New-Object Security.Principal.SecurityIdentifier($SID_EVERYONE)).Translate([Security.Principal.NTAccount]).Value

# 1. ユーザーを選ぶ(ユーザーフォルダがあるローカルユーザー)
$profiles = @(Get-CimInstance Win32_UserProfile | Where-Object { -not $_.Special -and $_.LocalPath -like 'C:\Users\*' } |
    ForEach-Object {
        $u = Get-LocalUser -SID $_.SID -ErrorAction SilentlyContinue
        if ($u) { [pscustomobject]@{ Name = $u.Name; Path = $_.LocalPath } }
    } | Sort-Object Name)

if ($profiles.Count -eq 0) {
    Write-Host 'ユーザーフォルダのあるローカルユーザーがいません。使用者ユーザーで一度ログオンしてから実行してください。' -ForegroundColor Yellow
    Exit-Script 1
}

Write-Host "`n--- ユーザーフォルダのあるユーザー ---"
for ($i = 0; $i -lt $profiles.Count; $i++) { Write-Host ("  {0}: {1}  ({2})" -f ($i + 1), $profiles[$i].Name, $profiles[$i].Path) }
Write-Host '  ※ 一覧にいないユーザーは、まだ一度もログオンしていません。一度ログオンしてから実行してください。'
while ($true) {
    $n = (Read-Host 'scan フォルダを作るユーザーの番号(Enterだけで中止)').Trim()
    if (-not $n) { Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow; Exit-Script 0 }
    if ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $profiles.Count) { $target = $profiles[[int]$n - 1]; break }
}

$folder = Join-Path $target.Path $FOLDER_NAME

# 共有名がほかのフォルダで使われていないか
$existingShare = Get-SmbShare -Name $SHARE_NAME -ErrorAction SilentlyContinue
if ($existingShare -and $existingShare.Path -ne $folder) {
    Write-Host "共有名 $SHARE_NAME は、別のフォルダ($($existingShare.Path))で使われています。先にそちらの共有を外してください。" -ForegroundColor Red
    Exit-Script 1
}

# ファイアウォール(プライベート)
$fwClosed = @(Get-NetFirewallRule -Group $FW_GROUP -Direction Inbound -ErrorAction SilentlyContinue |
    Where-Object { $_.Profile -match 'Private|Any' -and $_.Enabled -ne 'True' }).Count -gt 0

Write-Host "`n--- この内容で設定します ---" -ForegroundColor Cyan
Write-Host "  フォルダ: $folder"
Write-Host "  共有名: $SHARE_NAME(\\$env:COMPUTERNAME\$SHARE_NAME)"
Write-Host "  共有のアクセス許可: $everyone フルコントロール"
if ($fwClosed) { Write-Host '  ファイアウォール: 「ファイルとプリンターの共有」をプライベートで開ける' }
if (-not (Read-YesNo "`n設定しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

$ng = $false

# 2. フォルダ
try {
    if (Test-Path -LiteralPath $folder) {
        Write-Host "[SKIP] フォルダは既にあります: $folder" -ForegroundColor Yellow
    } else {
        New-Item -Path $folder -ItemType Directory -ErrorAction Stop | Out-Null
        Write-Host "[OK] フォルダを作りました: $folder" -ForegroundColor Green
    }
} catch {
    Write-Host "[NG] フォルダを作れませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 3. 共有(Everyone フルコントロール)
try {
    if ($existingShare) {
        Grant-SmbShareAccess -Name $SHARE_NAME -AccountName $everyone -AccessRight Full -Force -ErrorAction Stop | Out-Null
        Write-Host "[OK] 共有 $SHARE_NAME は既にあるので、$everyone フルコントロールを付けました" -ForegroundColor Green
    } else {
        New-SmbShare -Name $SHARE_NAME -Path $folder -FullAccess $everyone -ErrorAction Stop | Out-Null
        Write-Host "[OK] $SHARE_NAME として共有しました($everyone フルコントロール)" -ForegroundColor Green
    }
} catch {
    Write-Host "[NG] 共有できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 4. ファイアウォール
if ($fwClosed) {
    try {
        Get-NetFirewallRule -Group $FW_GROUP -Direction Inbound |
            Where-Object { $_.Profile -match 'Private|Any' } |
            Enable-NetFirewallRule -ErrorAction Stop
        Write-Host '[OK] ファイアウォールの「ファイルとプリンターの共有」をプライベートで開けました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] ファイアウォールを開けられませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}

Write-Host "`n--- 確認 ---"
Get-SmbShare -Name $SHARE_NAME -ErrorAction SilentlyContinue | Select-Object Name, Path | Format-Table -AutoSize | Out-Host
Get-SmbShareAccess -Name $SHARE_NAME -ErrorAction SilentlyContinue | Select-Object AccountName, AccessRight | Format-Table -AutoSize | Out-Host
if ($ng) { Exit-Script 1 }
Exit-Script 0
