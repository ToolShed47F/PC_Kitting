<#
.SYNOPSIS
    SMB1.0 の「サーバー」機能だけを有効化する(クライアントは有効化しない)。

.DESCRIPTION
    SMB1 でしか通信できない旧機器・旧サーバーに接続する必要がある場合向け。
    手動でレジストリを書き換えず、公式コマンドだけで構成する:
      1) オプション機能「SMB 1.0/CIFS File Sharing Support」のサーバー部分を有効化
         (-All で親 SMB1Protocol も依存として有効化。クライアントは触らない)
      2) Set-SmbServerConfiguration でサーバーの SMB1 プロトコルを有効化(LanmanServer)
    多くの場合、再起動が必要。

.NOTES
    管理者として開いたPowerShellで実行すること。クライアントOS(Windows 10/11)向け。
    Windows Server では機能名が異なるため Install-WindowsFeature FS-SMB1 を使うこと。
    無効化に戻す場合:
      Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol-Server -NoRestart
      Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force
#>
#requires -RunAsAdministrator

$ErrorActionPreference = 'Stop'

function Exit-Script([int]$Code) {
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== SMB1.0 サーバーを有効化 ===' -ForegroundColor Cyan

$needRestart = $false

try {
    # 1) オプション機能のサーバー部分を有効化(クライアントは触らない)
    $r = Enable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol-Server -All -NoRestart
    if ($r.RestartNeeded) { $needRestart = $true }

    # 2) SMBサーバー設定で SMB1 プロトコルを有効化
    Set-SmbServerConfiguration -EnableSMB1Protocol $true -Force
} catch {
    Write-Host "[NG] 有効化に失敗しました: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 確認
Write-Host "`n--- 結果 ---" -ForegroundColor Cyan
Get-WindowsOptionalFeature -Online -FeatureName SMB1Protocol, SMB1Protocol-Server, SMB1Protocol-Client |
    Select-Object FeatureName, State | Format-Table -AutoSize | Out-Host
Write-Host ("Server EnableSMB1Protocol : {0}" -f (Get-SmbServerConfiguration).EnableSMB1Protocol)

if ($needRestart) {
    Write-Host "`n[OK] 設定しました。再起動後に有効になります。" -ForegroundColor Yellow
} else {
    Write-Host "`n[OK] 完了。" -ForegroundColor Green
}
Exit-Script 0
