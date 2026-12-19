<#
.SYNOPSIS
    テンプレート: 自動化がむずかしい作業を、Run-Kitting の流れの中で手作業でやるためのひな形。

.DESCRIPTION
    インストーラーや設定画面を開くところまでをスクリプトがやり、そこから先は画面で操作してもらう。
    終わったらターミナルに戻って Enter を押すと、次のステップへ進む。
      1. 下の「ここだけ書き換える」の $OPEN にファイルの場所などを書く
      2. (入れたかを確かめたいときは)$CHECK_NAME に、「インストールされているアプリ」に出る名前の一部を書く
      3. このファイルをコピーして、流したい順番の番号を付けた名前にする(例: 120-Install-Foo.ps1)
      4. Run-Kitting.ps1 の $Run に、その番号を足す
    $OPEN に書けるもの:
      - インストーラー(.exe / .msi)… 例: '\\fileserver\soft\Foo\setup.exe'
      - このスクリプトと同じフォルダから見た場所 … 例: 'installer\setup.exe'
      - 設定画面 … 例: 'ms-settings:printers'(設定アプリのプリンター)、'control.exe' など
      - 入っているアプリ … 例: 'C:\Program Files\Adobe\Acrobat DC\Acrobat\Acrobat.exe'、'msedge.exe'(登録されている短い名前)
      - ストアのアプリ … 例: 'shell:AppsFolder\Microsoft.WindowsCalculator_8wekyb3d8bbwe!App'(ID は Get-StartApps で調べる)、
                          'ms-windows-store:'(アプリの URI)、'wt.exe'(実行エイリアス)
      - そのほか、ダブルクリックで開けるもの(.lnk、フォルダーなど)
    すでに入っているアプリを開いて設定するだけのときは、$CHECK_NAME は空にする(書くと「もう入っている」で何もせず終わる)。

.EXAMPLE
    .\120-Install-Foo.ps1

.NOTES
    名前に番号が付いていないこのテンプレートのままでは、Run-Kitting では流れない。
    中止したいときは、最後の質問で N を答える(失敗として数えられる)。
#>

# ───────── ここだけ書き換える ─────────
$TITLE      = 'Foo のインストール'                    # 画面の見出し
$OPEN       = '\\fileserver\soft\Foo\setup.exe'       # 開くもの(インストーラーの場所、ms-settings: など)
$OPEN_ARGS  = ''                                       # 開くときに渡す引数(要らなければ空)
$CHECK_NAME = ''                                       # 入ったか確かめる名前の一部(例: 'Foo')。空なら確かめない
$GUIDE      = @'
画面の案内どおりに進めてください。
終わったら(インストーラーの画面が閉じたら)、このターミナルに戻って Enter を押してください。
'@                                                     # 作業のメモ(手順書の要点などを書いておくとよい)
# ────────────────────────────────────

# 入っているアプリから、名前に $CHECK_NAME を含むものを探す
function Get-Installed([string]$Name) {
    if (-not $Name) { return @() }
    return @(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
                              'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
                              'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
             Where-Object { $_.DisplayName -like "*$Name*" } |
             Select-Object DisplayName, DisplayVersion -Unique)
}

function Show-Installed($Items) {
    $Items | Select-Object @{ n = '名前'; e = { $_.DisplayName } }, @{ n = 'バージョン'; e = { $_.DisplayVersion } } |
        Format-Table -AutoSize | Out-Host
}

Write-Host "=== $TITLE(手作業) ===" -ForegroundColor Cyan

# 1. もう入っていれば何もしない
$before = Get-Installed $CHECK_NAME
if ($before.Count -gt 0) {
    Write-Host "[SKIP] 「$CHECK_NAME」はもう入っています" -ForegroundColor Yellow
    Show-Installed $before
    exit 0
}

# Windows に登録されているアプリの短い名前か(msedge.exe、excel.exe など。「ファイル名を指定して実行」で開けるもの)
function Test-AppPath([string]$Name) {
    if (-not $Name -or $Name -match '[\\/]') { return $false }
    if ($Name -notmatch '\.exe$') { $Name = "$Name.exe" }
    foreach ($root in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths',
                      'HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths') {
        if (Test-Path -LiteralPath (Join-Path $root $Name)) { return $true }
    }
    return $false
}

# 2. 開くものの場所を確かめる(ms-settings: のようなものはそのまま開く)
$target = $OPEN
if ($target -notmatch '^[a-zA-Z][a-zA-Z0-9+.-]+:(?!\\)') {
    $short = (-not [IO.Path]::IsPathRooted($target)) -and (Test-AppPath $target)
    if (-not [IO.Path]::IsPathRooted($target)) {
        $local = Join-Path $PSScriptRoot $target
        if (Test-Path -LiteralPath $local) { $target = $local }
        elseif (Get-Command $target -CommandType Application -ErrorAction SilentlyContinue) { }   # control.exe など Windows にあるもの
        elseif ($short) { }                                                                         # msedge.exe など登録されているアプリ
        else { $target = $local }
    }
    if ($short -or (Test-Path -LiteralPath $target) -or (Get-Command $target -CommandType Application -ErrorAction SilentlyContinue)) {
        # 見つかった
    } else {
        Write-Host "[NG] 開くものが見つかりません: $target" -ForegroundColor Red
        Write-Host '     このスクリプトの $OPEN を確かめてください。' -ForegroundColor Red
        exit 1
    }
}

# 3. 開く
Write-Host "開きます: $target $OPEN_ARGS"
try {
    if ($OPEN_ARGS) { Start-Process -FilePath $target -ArgumentList $OPEN_ARGS -ErrorAction Stop }
    else            { Start-Process -FilePath $target -ErrorAction Stop }
} catch {
    Write-Host "[NG] 開けませんでした: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# 4. 画面で作業してもらって、終わったら Enter
Write-Host ''
Write-Host $GUIDE -ForegroundColor Yellow
$a = (Read-Host '終わったら Enter(うまくいかなかったときは N を入れて Enter)').Trim()
if ($a -match '^[nNｎＮ]$') {
    Write-Host "[NG] $TITLE はうまくいかなかったので、失敗として記録します" -ForegroundColor Red
    exit 1
}

# 5. 入ったか確かめる($CHECK_NAME を書いたときだけ)
if (-not $CHECK_NAME) {
    Write-Host "[OK] $TITLE を終えました(入ったかの確認はしていません)" -ForegroundColor Green
    exit 0
}
$after = Get-Installed $CHECK_NAME
if ($after.Count -gt 0) {
    Write-Host "[OK] $TITLE を終えました" -ForegroundColor Green
    Show-Installed $after
    exit 0
}
Write-Host "[NG] 「$CHECK_NAME」が入っているアプリの一覧に見つかりません" -ForegroundColor Red
exit 1
