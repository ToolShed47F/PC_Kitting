<#
.SYNOPSIS
    キッティング用: Microsoft Report Viewer(と、その前に要るもの)をサイレントインストールする。

.DESCRIPTION
    同じフォルダの reportviewer.txt に書いたインストーラーを、書いた順に画面を出さずに実行する。
    インストーラーは .msi でも .exe でもよい。
      .msi : msiexec /i "<ファイル>" /qn /norestart で入れる(ログも残す)
      .exe : 既定では /q /norestart を付けて実行する。違う引数が要るときは reportviewer.txt に書く
    Report Viewer 2012 / 2015 は、先に「Microsoft System CLR Types for SQL Server」
    (SQLSysClrTypes.msi)が入っていないと失敗するので、その場合はそれを先に書く。
      1. 入れる前の状態(Report Viewer / CLR Types が入っているか)を表示
      2. reportviewer.txt に書いた順にインストール
      3. 入れたあとにもう一度調べて、Report Viewer が入ったかを確かめる

.EXAMPLE
    .\085-Install-ReportViewer.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    reportviewer.sample.txt を reportviewer.txt にコピーして、インストーラーの場所を書いてから実行する。
    インストールのログは、このスクリプトと同じフォルダの log フォルダに残る。
#>
#requires -RunAsAdministrator

$CONFIG_FILE = Join-Path $PSScriptRoot 'reportviewer.txt'
$LOG_DIR     = Join-Path $PSScriptRoot 'log'
$EXE_ARGS_DEFAULT = '/q /norestart'

# 終了コード: 0 = 成功、3010 / 1641 = 成功(再起動が必要)
$OK_CODES      = @(0, 3010, 1641)
$RESTART_CODES = @(3010, 1641)

function Exit-Script([int]$Code) {
    exit $Code
}

# 入っているソフトから Report Viewer / CLR Types を探す
function Get-ReportViewerInstalled {
    $keys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    Get-ItemProperty -Path $keys -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -match 'Report ?Viewer|System CLR Types' } |
        Sort-Object DisplayName -Unique |
        Select-Object @{ n = '名前'; e = { $_.DisplayName } }, @{ n = 'バージョン'; e = { $_.DisplayVersion } }
}

function Show-Installed([string]$Title) {
    Write-Host "`n--- $Title ---" -ForegroundColor Cyan
    $list = @(Get-ReportViewerInstalled)
    if ($list.Count -eq 0) {
        Write-Host '  (Report Viewer / CLR Types は入っていません)'
    } else {
        $list | Format-Table -AutoSize | Out-Host
    }
    return $list
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== Report Viewer のインストール ===' -ForegroundColor Cyan

# 1. reportviewer.txt を読む
#    1行に1つ。「インストーラーの場所」か「インストーラーの場所 | 引数」。# で始まる行と空行は読まない。
if (-not (Test-Path $CONFIG_FILE)) {
    Write-Host "[NG] $CONFIG_FILE がありません。" -ForegroundColor Red
    Write-Host '     reportviewer.sample.txt を reportviewer.txt にコピーして、インストーラーの場所を書いてください。' -ForegroundColor Red
    Exit-Script 1
}

$items = @()
foreach ($line in Get-Content -Path $CONFIG_FILE -Encoding UTF8) {
    $l = $line.Trim()
    if (-not $l -or $l.StartsWith('#')) { continue }
    $parts = $l -split '\|', 2
    $path = $parts[0].Trim().Trim('"')
    $extra = if ($parts.Count -gt 1) { $parts[1].Trim() } else { '' }
    $items += [pscustomobject]@{ Path = $path; Args = $extra }
}

if ($items.Count -eq 0) {
    Write-Host "[NG] $CONFIG_FILE にインストーラーの場所が書かれていません。" -ForegroundColor Red
    Exit-Script 1
}

# 先に全部あるか確かめる(途中まで入れて止まらないように)
$missing = @($items | Where-Object { -not (Test-Path -LiteralPath $_.Path -PathType Leaf) })
if ($missing.Count -gt 0) {
    foreach ($m in $missing) { Write-Host "[NG] 見つかりません: $($m.Path)" -ForegroundColor Red }
    Exit-Script 1
}
$bad = @($items | Where-Object { [IO.Path]::GetExtension($_.Path) -notin '.msi', '.exe' })
if ($bad.Count -gt 0) {
    foreach ($b in $bad) { Write-Host "[NG] .msi か .exe ではありません: $($b.Path)" -ForegroundColor Red }
    Exit-Script 1
}

Write-Host "`n--- 入れる順番 ---" -ForegroundColor Cyan
$i = 0
foreach ($it in $items) { $i++; Write-Host "  $i. $($it.Path)" }

[void](Show-Installed '入れる前')

# 2. 書いた順にインストール
New-Item -Path $LOG_DIR -ItemType Directory -Force | Out-Null
$needRestart = $false
$ng = $false
foreach ($it in $items) {
    $name = [IO.Path]::GetFileName($it.Path)
    $ext  = [IO.Path]::GetExtension($it.Path).ToLower()
    Write-Host "`n$name をインストールしています..."
    try {
        if ($ext -eq '.msi') {
            $log = Join-Path $LOG_DIR ("{0}_{1:yyyyMMdd_HHmmss}.log" -f [IO.Path]::GetFileNameWithoutExtension($name), (Get-Date))
            $argList = "/i `"$($it.Path)`" /qn /norestart /l*v `"$log`""
            if ($it.Args) { $argList += " $($it.Args)" }
            $p = Start-Process -FilePath 'msiexec.exe' -ArgumentList $argList -Wait -PassThru
        } else {
            $argList = if ($it.Args) { $it.Args } else { $EXE_ARGS_DEFAULT }
            $p = Start-Process -FilePath $it.Path -ArgumentList $argList -Wait -PassThru
        }
        $code = $p.ExitCode
    } catch {
        Write-Host "[NG] $name を実行できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
        break
    }

    if ($code -in $OK_CODES) {
        Write-Host "[OK] $name(終了コード $code)" -ForegroundColor Green
        if ($code -in $RESTART_CODES) { $needRestart = $true }
    } else {
        Write-Host "[NG] $name が失敗しました(終了コード $code)" -ForegroundColor Red
        if ($ext -eq '.msi') { Write-Host "     ログ: $log" -ForegroundColor Red }
        if ($code -eq 1603 -and $name -match 'ReportViewer') {
            Write-Host '     Report Viewer 2012 / 2015 なら、先に SQLSysClrTypes.msi が要ります。reportviewer.txt で先に書いてください。' -ForegroundColor Red
        }
        $ng = $true
        break   # 前のものが入らないと後のものも失敗するので、ここで止める
    }
}

# 3. 入ったか確かめる
$after = @(Show-Installed '入れたあと')
$rv = @($after | Where-Object { $_.'名前' -match 'Report ?Viewer' })

if ($ng) { Exit-Script 1 }
if ($rv.Count -eq 0) {
    Write-Host '[NG] インストーラーは成功しましたが、Report Viewer が一覧に出てきません。' -ForegroundColor Red
    Exit-Script 1
}

if ($needRestart) {
    Write-Host '[OK] Report Viewer を入れました。反映には再起動が必要です。' -ForegroundColor Yellow
} else {
    Write-Host '[OK] Report Viewer を入れました。' -ForegroundColor Green
}
Exit-Script 0
