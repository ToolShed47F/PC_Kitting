<#
.SYNOPSIS
    キッティング用: RemoveApps.txt に書いたアプリをまとめてアンインストールする。

.DESCRIPTION
    RemoveApps.txt の1行ごとに、次のどれかとして消す。
      - OneDrive      … 今のユーザーから消し、これから作るユーザーにも入らないようにする
      - ストアアプリ   … パッケージ名(* 可)。全ユーザーから消し、新しいユーザーにも入らないようにする
      - それ以外       … winget のIDとして winget uninstall で消す
    最初に、見つかったもの・見つからないものの一覧を出し、Y を押したときだけ消す。

.EXAMPLE
    .\035-Remove-Apps.ps1

.EXAMPLE
    .\035-Remove-Apps.ps1 -ListPath .\RemoveApps_営業部.txt

.NOTES
    管理者として開いたPowerShellで実行すること。
#>
param(
    [string]$ListPath = (Join-Path $PSScriptRoot 'RemoveApps.txt')
)

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== アプリのアンインストール ===' -ForegroundColor Cyan

if (-not (Test-Path $ListPath)) {
    Write-Host "一覧ファイルが見つかりません: $ListPath" -ForegroundColor Red
    Exit-Script 1
}
$entries = @(Get-Content -Path $ListPath -Encoding UTF8 |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and -not $_.StartsWith('#') })
if ($entries.Count -eq 0) {
    Write-Host "一覧ファイルに消すアプリが書かれていません: $ListPath" -ForegroundColor Yellow
    Exit-Script 0
}

$hasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)

# ---------- OneDrive ----------
function Find-OneDrive {
    $paths = @(
        "$env:SystemRoot\System32\OneDriveSetup.exe",
        "$env:SystemRoot\SysWOW64\OneDriveSetup.exe"
    ) + @(Get-ChildItem "$env:LOCALAPPDATA\Microsoft\OneDrive\*\OneDriveSetup.exe" -ErrorAction SilentlyContinue |
          ForEach-Object FullName)
    return @($paths | Where-Object { Test-Path $_ })
}

function Remove-OneDrive {
    Get-Process OneDrive -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Seconds 2

    # 今のユーザーから消す(「インストールされているアプリ」に OneDrive が出ているときだけ)
    $entry = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
                              'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
                              'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
             Where-Object { $_.DisplayName -like 'Microsoft OneDrive*' } | Select-Object -First 1
    if (-not $entry) {
        Write-Host "[SKIP] 今のユーザー($env:USERNAME)には OneDrive は入っていません" -ForegroundColor Yellow
    } else {
        # アンインストールの登録にある OneDriveSetup.exe を使う。無ければいつもの場所を探す
        $setup = $null
        if ("$($entry.UninstallString)" -match '^\s*"?([^"]*OneDriveSetup\.exe)"?') { $setup = $Matches[1] }
        if (-not $setup -or -not (Test-Path $setup)) {
            $setup = @(Find-OneDrive)[0]   # 見つかったのが1つだけでも配列として扱う(そうしないと先頭の1文字になる)
        }
        if (-not $setup) {
            Write-Host '[NG] OneDrive のアンインストーラー(OneDriveSetup.exe)が見つかりません' -ForegroundColor Red
        } else {
            $uninstallArgs = if ("$($entry.UninstallString)" -match '/allusers') { '/uninstall /allusers' } else { '/uninstall' }
            $p = Start-Process -FilePath $setup -ArgumentList $uninstallArgs -Wait -PassThru
            if ($p.ExitCode -eq 0) { Write-Host "[OK] OneDrive を消しました($($entry.DisplayName))" -ForegroundColor Green }
            else { Write-Host "[NG] OneDrive のアンインストールに失敗しました(終了コード: $($p.ExitCode))" -ForegroundColor Red }
        }
    }

    # これから作るユーザーに入らないようにする(既定のユーザーの自動インストールを消す)
    reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
        return
    }
    try {
        $run = "Registry::HKEY_USERS\$HIVE_NAME\Software\Microsoft\Windows\CurrentVersion\Run"
        if (Get-ItemProperty -Path $run -Name OneDriveSetup -ErrorAction SilentlyContinue) {
            Remove-ItemProperty -Path $run -Name OneDriveSetup -ErrorAction Stop
        }
        Write-Host '[OK] これから作るユーザーには OneDrive が入らないようにしました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] 既定のユーザーの設定を変えられませんでした: $($_.Exception.Message)" -ForegroundColor Red
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
    }
}

# ---------- ストアアプリ ----------
function Remove-StoreApp([string]$Name) {
    foreach ($pkg in @(Get-AppxPackage -AllUsers -Name $Name)) {
        try {
            Remove-AppxPackage -Package $pkg.PackageFullName -AllUsers -ErrorAction Stop
            Write-Host "[OK] $($pkg.Name) を全ユーザーから消しました" -ForegroundColor Green
        } catch {
            Write-Host "[NG] $($pkg.Name) を消せませんでした: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    foreach ($prov in @(Get-AppxProvisionedPackage -Online | Where-Object DisplayName -like $Name)) {
        try {
            Remove-AppxProvisionedPackage -Online -PackageName $prov.PackageName -ErrorAction Stop | Out-Null
            Write-Host "[OK] $($prov.DisplayName) が新しいユーザーに入らないようにしました" -ForegroundColor Green
        } catch {
            Write-Host "[NG] $($prov.DisplayName) を既定から外せませんでした: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

# ---------- winget ----------
function Test-WingetInstalled([string]$Id) {
    if (-not $hasWinget) { return $false }
    winget list --id $Id -e --accept-source-agreements | Out-Null
    return ($LASTEXITCODE -eq 0)
}

function Remove-WingetApp([string]$Id) {
    winget uninstall --id $Id -e --silent --accept-source-agreements
    if ($LASTEXITCODE -eq 0) { Write-Host "[OK] $Id を消しました" -ForegroundColor Green }
    else { Write-Host "[NG] $Id を消せませんでした(終了コード: $LASTEXITCODE)" -ForegroundColor Red }
}

# 1. 一覧を調べる
Write-Host "一覧ファイル: $ListPath`n調べています..."
$targets = @()
$notFound = @()
$provisioned = @(Get-AppxProvisionedPackage -Online)
foreach ($e in $entries) {
    if ($e -eq 'OneDrive') {
        $targets += [pscustomobject]@{ Name = $e; Kind = 'OneDrive' }
    } elseif ((Get-AppxPackage -AllUsers -Name $e) -or ($provisioned | Where-Object DisplayName -like $e)) {
        $targets += [pscustomobject]@{ Name = $e; Kind = 'ストアアプリ' }
    } elseif (Test-WingetInstalled $e) {
        $targets += [pscustomobject]@{ Name = $e; Kind = 'winget' }
    } else {
        $notFound += $e
    }
}

Write-Host "`n--- 消すもの ---" -ForegroundColor Cyan
if ($targets.Count) { $targets | Format-Table Name, Kind -AutoSize | Out-Host } else { Write-Host '  なし' }
if ($notFound.Count) {
    Write-Host '--- 見つからなかったもの(入っていない、または名前違い) ---' -ForegroundColor Yellow
    $notFound | ForEach-Object { Write-Host "  $_" }
}
if ($targets.Count -eq 0) { Exit-Script 0 }


# 2. 消す
Write-Host ''
foreach ($t in $targets) {
    switch ($t.Kind) {
        'OneDrive'     { Remove-OneDrive }
        'ストアアプリ' { Remove-StoreApp $t.Name }
        'winget'       { Remove-WingetApp $t.Name }
    }
}

Write-Host "`n終わりました。スタートメニューから消えるのはサインアウト/サインイン後のこともあります。" -ForegroundColor Cyan
Exit-Script 0
