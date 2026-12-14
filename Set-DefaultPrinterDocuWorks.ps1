<#
.SYNOPSIS
    キッティング用: 通常使うプリンターを DocuWorks Printer にする。

.DESCRIPTION
    通常使うプリンターはユーザーごとの設定なので、次の2か所に設定する。
      - 今ログオンしているユーザー … すぐに DocuWorks Printer を既定にする
      - 既定のユーザー(C:\Users\Default)… このあと初めてログオンしたユーザーが、
        初回ログオン時に1回だけ DocuWorks Printer を既定にする
    あわせて「Windows で通常使うプリンターを管理する」をオフにする(オンのままだと、最後に使ったプリンターに勝手に変わる)。

.EXAMPLE
    .\Set-DefaultPrinterDocuWorks.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。DocuWorks をインストールしてから実行すること。
    使用者ユーザーが初めてログオンする前に実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$WIN_KEY     = 'Software\Microsoft\Windows NT\CurrentVersion\Windows'
$RUNONCE_KEY = 'Software\Microsoft\Windows\CurrentVersion\RunOnce'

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

Write-Host '=== 通常使うプリンターを DocuWorks Printer にする ===' -ForegroundColor Cyan

# 1. DocuWorks のプリンターを探す
$printers = @(Get-Printer | Sort-Object Name)
$dw = @($printers | Where-Object Name -like '*DocuWorks*')
if ($dw.Count -eq 1) {
    $target = $dw[0].Name
} else {
    if ($dw.Count -eq 0) { Write-Host 'DocuWorks のプリンターが見つかりません。DocuWorks が入っているか確認してください。' -ForegroundColor Yellow }
    Write-Host "`n--- このPCのプリンター ---"
    for ($i = 0; $i -lt $printers.Count; $i++) { Write-Host ("  {0}: {1}" -f ($i + 1), $printers[$i].Name) }
    while ($true) {
        $n = (Read-Host '既定にするプリンターの番号(Enterだけで中止)').Trim()
        if (-not $n) { Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow; Exit-Script 0 }
        if ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $printers.Count) { $target = $printers[[int]$n - 1].Name; break }
    }
}

Write-Host "`n--- この内容で設定します ---" -ForegroundColor Cyan
Write-Host "  通常使うプリンター: $target"
Write-Host '  「Windows で通常使うプリンターを管理する」: オフ'
Write-Host "  対象: 今のユーザー($env:USERNAME)と、このあと初めてログオンするユーザー全員"
if (-not (Read-YesNo "`n設定しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

$ng = $false

# 2. 今のユーザー
try {
    Set-ItemProperty -Path "HKCU:\$WIN_KEY" -Name LegacyDefaultPrinterMode -Value 1 -Type DWord -ErrorAction Stop
    Get-CimInstance Win32_Printer | Where-Object Name -eq $target |
        Invoke-CimMethod -MethodName SetDefaultPrinter -ErrorAction Stop | Out-Null
    Write-Host "[OK] 今のユーザー($env:USERNAME)の通常使うプリンターを $target にしました" -ForegroundColor Green
} catch {
    Write-Host "[NG] 今のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 3. 既定のユーザー(初回ログオン時に1回だけ既定にするコマンドを仕込む)
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        $root = "Registry::HKEY_USERS\$HIVE_NAME"
        foreach ($k in "$root\$WIN_KEY", "$root\$RUNONCE_KEY") {
            if (-not (Test-Path -LiteralPath $k)) { New-Item -Path $k -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
        }
        Set-ItemProperty -Path "$root\$WIN_KEY" -Name LegacyDefaultPrinterMode -Value 1 -Type DWord -ErrorAction Stop
        $cmd = "rundll32.exe printui.dll,PrintUIEntry /y /q /n `"$target`""
        Set-ItemProperty -Path "$root\$RUNONCE_KEY" -Name KittingDefaultPrinter -Value $cmd -Type String -ErrorAction Stop
        Write-Host '[OK] このあと初めてログオンするユーザーにも設定しました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] 既定のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

Write-Host "`n--- 確認 ---"
Get-CimInstance Win32_Printer | Where-Object Default | Select-Object Name | Format-Table -AutoSize | Out-Host
if ($ng) { Exit-Script 1 }
Exit-Script 0
