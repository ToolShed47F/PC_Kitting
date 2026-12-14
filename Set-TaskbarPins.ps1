<#
.SYNOPSIS
    キッティング用: タスクバーのピン留めをエクスプローラーとEdgeだけにする(PC全体)。

.DESCRIPTION
    タスクバーの内容を書いたXMLを、次の2か所に置く。
      1. C:\ProgramData\Kitting\taskbar.xml をポリシー(StartLayoutFile)で指定する(PC全体)
      2. 既定のユーザーの LayoutModification.xml(このあと初めてログオンするユーザーに確実に入る)
    Windows はタスクバーの内容を、ユーザーごとに1回だけ当てる。
    もう当てられたことのあるユーザーには、同じXMLを置き直しても当て直さないことがある。

.EXAMPLE
    .\Set-TaskbarPins.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    反映はサインアウト/サインイン後(または再起動後)。
#>

$XML_DIR    = 'C:\ProgramData\Kitting'
$XML_PATH   = Join-Path $XML_DIR 'taskbar.xml'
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

Write-Host '=== タスクバーをエクスプローラーとEdgeだけにする ===' -ForegroundColor Cyan
Write-Host "  XMLの置き場所: $XML_PATH"
Write-Host '  ユーザーがピン留めを変えられないようにロックもかけられます。'
$lock = Read-YesNo "`nピン留めをロックしますか?"

try {
    New-Item -Path $XML_DIR -ItemType Directory -Force -ErrorAction Stop | Out-Null
    $xml | Set-Content -Path $XML_PATH -Encoding UTF8 -ErrorAction Stop
    Write-Host "[OK] $XML_PATH を作成しました" -ForegroundColor Green

    if (-not (Test-Path -LiteralPath $POLICY_KEY)) { New-Item -Path $POLICY_KEY -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    Set-ItemProperty -Path $POLICY_KEY -Name StartLayoutFile -Value $XML_PATH -Type ExpandString -ErrorAction Stop
    Set-ItemProperty -Path $POLICY_KEY -Name LockedStartLayout -Value ([int]$lock) -Type DWord -ErrorAction Stop
    Write-Host "[OK] ポリシーを設定しました(ロック: $(if ($lock) { 'あり' } else { 'なし' }))" -ForegroundColor Green

    # 既定のユーザーにも置く(前からあるファイルは .bak として残す)
    $shellDir = Split-Path $DEFAULT_LAYOUT
    New-Item -Path $shellDir -ItemType Directory -Force -ErrorAction Stop | Out-Null
    if ((Test-Path $DEFAULT_LAYOUT) -and -not (Test-Path "$DEFAULT_LAYOUT.bak")) {
        Copy-Item $DEFAULT_LAYOUT "$DEFAULT_LAYOUT.bak" -ErrorAction Stop
    }
    $xml | Set-Content -Path $DEFAULT_LAYOUT -Encoding UTF8 -ErrorAction Stop
    Write-Host "[OK] 既定のユーザーにも置きました: $DEFAULT_LAYOUT" -ForegroundColor Green
} catch {
    Write-Host "[NG] 設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

Write-Host "`n--- 確認 ---"
Get-ItemProperty -Path $POLICY_KEY | Select-Object StartLayoutFile, LockedStartLayout | Format-List
Write-Host '反映はサインアウト/サインイン後(または再起動後)です。' -ForegroundColor Cyan
Write-Host 'もうタスクバーの内容を当てられたことのあるユーザーには、効かないことがあります。新しいユーザーで確認してください。' -ForegroundColor Cyan
Exit-Script 0
