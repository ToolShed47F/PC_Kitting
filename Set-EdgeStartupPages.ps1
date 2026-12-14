<#
.SYNOPSIS
    キッティング用: Edge の「起動時」に開くページを、指定したURLにする。

.DESCRIPTION
    Edge の 設定 →「[スタート]、[ホーム]、および [新規] タブ」→「Microsoft Edge の起動時」→
    「これらのページを開く」にURLを入れるのと同じ状態にする。使う人はあとから設定画面で変更できる(固定はしない)。
    開くURLは EdgeStartupUrls.txt に先に書いておく。
    Edge の初期設定ファイル(initial_preferences)にURLを書くので、
    このあと初めて Edge を開いたユーザー全員に、起動時のページが入る。

.EXAMPLE
    .\Set-EdgeStartupPages.ps1

.EXAMPLE
    .\Set-EdgeStartupPages.ps1 -ListPath .\EdgeStartupUrls_営業部.txt

.NOTES
    管理者として開いたPowerShellで実行すること。
    初期設定ファイルは、そのユーザーが初めて Edge を開いたときだけ効く。使用者ユーザーが Edge を開く前に実行すること。
    既に Edge を開いたことがあるユーザーには効かないので、そのユーザーは画面から設定する。
#>
param(
    [string]$ListPath = (Join-Path $PSScriptRoot 'EdgeStartupUrls.txt')
)

$RESTORE_URLS = 4   # 「これらのページを開く」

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

function Find-EdgeDir {
    foreach ($d in "${env:ProgramFiles(x86)}\Microsoft\Edge\Application", "$env:ProgramFiles\Microsoft\Edge\Application") {
        if (Test-Path (Join-Path $d 'msedge.exe')) { return $d }
    }
    return $null
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== Edge の起動時のページ ===' -ForegroundColor Cyan

# 1. URL(一覧ファイルから読む)
if (-not (Test-Path $ListPath)) {
    Write-Host "一覧ファイルが見つかりません: $ListPath" -ForegroundColor Red
    Exit-Script 1
}
$Url = @(Get-Content -Path $ListPath -Encoding UTF8 |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and -not $_.StartsWith('#') })
if ($Url.Count -eq 0) {
    Write-Host "一覧ファイルにURLが書かれていません: $ListPath" -ForegroundColor Yellow
    Exit-Script 0
}
$Url = @($Url | ForEach-Object {
    $u = $_.Trim()
    if ($u -notmatch '^[a-zA-Z][a-zA-Z0-9+.-]*:') { $u = "https://$u" }   # http:// などが無ければ https:// を付ける
    $u
})

# 2. 確認
$edgeDir = Find-EdgeDir
if (-not $edgeDir) {
    Write-Host 'Edge が見つかりません。' -ForegroundColor Red
    Exit-Script 1
}
Write-Host "`n--- 起動時に開くページ ---" -ForegroundColor Cyan
for ($i = 0; $i -lt $Url.Count; $i++) { Write-Host ("  {0}: {1}" -f ($i + 1), $Url[$i]) }
Write-Host '  ※ このあと初めて Edge を開いたユーザーに入ります(使う人はあとから変更できます)'
if (-not (Read-YesNo "`n設定しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

$ng = $false

# 3. 初期設定ファイル(initial_preferences)
if ($edgeDir) {
    try {
        $prefPath = Join-Path $edgeDir 'initial_preferences'
        $pref = $null
        if (Test-Path $prefPath) {
            $pref = Get-Content -Path $prefPath -Raw -Encoding UTF8 | ConvertFrom-Json
        }
        if (-not $pref) { $pref = New-Object psobject }
        if (-not $pref.PSObject.Properties['session']) {
            $pref | Add-Member -NotePropertyName session -NotePropertyValue (New-Object psobject)
        }
        $pref.session | Add-Member -NotePropertyName restore_on_startup -NotePropertyValue $RESTORE_URLS -Force
        $pref.session | Add-Member -NotePropertyName startup_urls -NotePropertyValue @($Url) -Force
        $json = $pref | ConvertTo-Json -Depth 10
        # BOM 無しの UTF-8 で書く(BOM があると Edge が読めない)
        [IO.File]::WriteAllText($prefPath, $json, (New-Object Text.UTF8Encoding($false)))
        Write-Host "[OK] 初期設定ファイルを書きました: $prefPath" -ForegroundColor Green
    } catch {
        Write-Host "[NG] 初期設定ファイルを書けませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}

if ($ng) { Exit-Script 1 }
Exit-Script 0
