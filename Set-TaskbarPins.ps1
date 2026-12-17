<#
.SYNOPSIS
    キッティング用: タスクバーのピン留めをエクスプローラーとEdgeだけにする(このあと初めてログオンするユーザー)。

.DESCRIPTION
    タスクバーの内容を書いたXMLを、既定のユーザーの LayoutModification.xml として置く。
    このあと初めてログオンしたユーザーのタスクバーが、エクスプローラーとEdgeだけになる。
    手作業でピン留めを外したのと同じで、管理用の設定(ポリシー)は残さないので、使う人はあとから自由にピン留めを変えられる。
    前のバージョンで入れたポリシー(StartLayoutFile / LockedStartLayout)が残っていれば消す。
    既にログオンしたことのあるユーザーには効かない(そのユーザーは手作業で外す)。

.EXAMPLE
    .\Set-TaskbarPins.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    反映はサインアウト/サインイン後(または再起動後)。
#>

$OLD_XML    = 'C:\ProgramData\Kitting\taskbar.xml'
$POLICY_KEY = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer'
$DEFAULT_LAYOUT = 'C:\Users\Default\AppData\Local\Microsoft\Windows\Shell\LayoutModification.xml'

# PinListPlacement="Replace" … 既定のピン留めを消して、このリストだけにする
$xml = @'
<?xml version="1.0" encoding="utf-8"?>
<LayoutModificationTemplate
    xmlns="http://schemas.microsoft.com/Start/2014/LayoutModification"
    xmlns:defaultlayout="http://schemas.microsoft.com/Start/2014/FullDefaultLayout"
    xmlns:start="http://schemas.microsoft.com/Start/2014/StartLayout"
    xmlns:taskbar="http://schemas.microsoft.com/Start/2014/TaskbarLayout"
    Version="1">
  <CustomTaskbarLayoutCollection PinListPlacement="Replace">
    <defaultlayout:TaskbarLayout>
      <taskbar:TaskbarPinList>
        <taskbar:DesktopApp DesktopApplicationID="Microsoft.Windows.Explorer" />
        <taskbar:DesktopApp DesktopApplicationID="MSEdge" />
      </taskbar:TaskbarPinList>
    </defaultlayout:TaskbarLayout>
  </CustomTaskbarLayoutCollection>
</LayoutModificationTemplate>
'@

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== タスクバーをエクスプローラーとEdgeだけにする ===' -ForegroundColor Cyan

try {
    # 既定のユーザーに置く(前からあるファイルは .bak として残す)
    $shellDir = Split-Path $DEFAULT_LAYOUT
    New-Item -Path $shellDir -ItemType Directory -Force -ErrorAction Stop | Out-Null
    if ((Test-Path $DEFAULT_LAYOUT) -and -not (Test-Path "$DEFAULT_LAYOUT.bak")) {
        Copy-Item $DEFAULT_LAYOUT "$DEFAULT_LAYOUT.bak" -ErrorAction Stop
    }
    $xml | Set-Content -Path $DEFAULT_LAYOUT -Encoding UTF8 -ErrorAction Stop
    Write-Host "[OK] 既定のユーザーに置きました: $DEFAULT_LAYOUT" -ForegroundColor Green
} catch {
    Write-Host "[NG] 設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 前のバージョンのポリシーが残っていれば消す(このスクリプトが入れたものだけ)
$old = Get-ItemProperty -LiteralPath $POLICY_KEY -ErrorAction SilentlyContinue
if ($old -and $old.StartLayoutFile -eq $OLD_XML) {
    Remove-ItemProperty -LiteralPath $POLICY_KEY -Name StartLayoutFile, LockedStartLayout -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $OLD_XML -Force -ErrorAction SilentlyContinue
    Write-Host '[OK] 前のバージョンで入れたポリシーを消しました' -ForegroundColor Green
}

Write-Host "`nこのあと初めてログオンしたユーザーのタスクバーが、エクスプローラーとEdgeだけになります。" -ForegroundColor Cyan
Write-Host '既にログオンしたことのあるユーザーには効きません。' -ForegroundColor Cyan
Exit-Script 0
