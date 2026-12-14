<#
.SYNOPSIS
    キッティング用: Edge の「起動時」に開くページを、指定したURLにする。

.DESCRIPTION
    Edge の 設定 →「[スタート]、[ホーム]、および [新規] タブ」→「Microsoft Edge の起動時」→
    「これらのページを開く」にURLを登録するのと同じ。次の2つを書き込む(PC全体)。
      1. ポリシー(HKLM\SOFTWARE\Policies\Microsoft\Edge)
         … ドメイン参加 / Entra ID参加 / Intune登録 のPCでだけ効く(Edge の決まり)
      2. Edge の初期設定ファイル(initial_preferences)
         … どのPCでも効く。そのユーザーが初めて Edge を開いたときに、起動時のページが入る
    どちらにも書くので、管理されているPCでも、されていないPCでも起動時のページが入る。

.EXAMPLE
    .\Set-EdgeStartupPages.ps1

.EXAMPLE
    .\Set-EdgeStartupPages.ps1 -Url 'https://intra.example.co.jp', 'https://www.example.co.jp'

.NOTES
    管理者として開いたPowerShellで実行すること。
    初期設定ファイルは、そのユーザーが初めて Edge を開いたときだけ効く。使用者ユーザーが Edge を開く前に実行すること。
#>
param(
    [string[]]$Url = @()
)

$POLICY_KEY = 'HKLM:\SOFTWARE\Policies\Microsoft\Edge'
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

# ドメイン参加 / Entra ID参加 / MDM(Intuneなど)登録 のどれかか
function Test-ManagedDevice {
    $status = dsregcmd /status 2>$null
    if ($status -match 'DomainJoined\s*:\s*YES')  { return 'ドメイン参加' }
    if ($status -match 'AzureAdJoined\s*:\s*YES') { return 'Entra ID参加' }
    $mdm = Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Enrollments' -ErrorAction SilentlyContinue |
        ForEach-Object { Get-ItemProperty $_.PSPath } | Where-Object ProviderID
    if ($mdm) { return 'MDM登録' }
    return $null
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

# 1. URL
if ($Url.Count -eq 0) {
    Write-Host '起動時に開くURLを1つずつ入力してください(何も入れずにEnterで終わり)。'
    $list = @()
    while ($true) {
        $u = (Read-Host "URL $($list.Count + 1)").Trim()
        if (-not $u) {
            if ($list.Count -eq 0) { Write-Host '  1つ以上入力してください。' -ForegroundColor Yellow; continue }
            break
        }
        $list += $u
    }
    $Url = $list
}
$Url = @($Url | ForEach-Object {
    $u = $_.Trim()
    if ($u -notmatch '^[a-zA-Z][a-zA-Z0-9+.-]*:') { $u = "https://$u" }   # http:// などが無ければ https:// を付ける
    $u
})

# 2. 管理状態とロック
$managed = Test-ManagedDevice
$edgeDir = Find-EdgeDir
Write-Host "`n--- この内容で設定します ---" -ForegroundColor Cyan
for ($i = 0; $i -lt $Url.Count; $i++) { Write-Host ("  {0}: {1}" -f ($i + 1), $Url[$i]) }
if ($managed) {
    Write-Host "  このPC: $managed(ポリシーが効きます)"
    $lock = Read-YesNo "`n使う人が変えられないように固定しますか?"
} else {
    Write-Host '  このPC: 管理されていない(ポリシーは効かないので、初期設定ファイルで入れます。使う人は変更できます)'
    $lock = $false
}
if (-not $edgeDir) { Write-Host '  ※ Edge が見つからないので、初期設定ファイルは書けません' -ForegroundColor Yellow }

if (-not (Read-YesNo "`n設定しますか?")) {
    Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
    Exit-Script 0
}

$ng = $false

# 3. ポリシー(固定する = 必須 / 固定しない = 推奨)
try {
    $mandatoryKey   = $POLICY_KEY
    $recommendedKey = "$POLICY_KEY\Recommended"
    $useKey   = if ($lock) { $mandatoryKey } else { $recommendedKey }
    $otherKey = if ($lock) { $recommendedKey } else { $mandatoryKey }

    # もう片方に前の設定が残っていたら消す(必須と推奨が両方あると必須が勝つため)
    if (Test-Path -LiteralPath "$otherKey\RestoreOnStartupURLs") { Remove-Item -LiteralPath "$otherKey\RestoreOnStartupURLs" -Recurse -Force }
    Remove-ItemProperty -LiteralPath $otherKey -Name RestoreOnStartup -ErrorAction SilentlyContinue

    if (-not (Test-Path -LiteralPath $useKey)) { New-Item -Path $useKey -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    Set-ItemProperty -LiteralPath $useKey -Name RestoreOnStartup -Value $RESTORE_URLS -Type DWord -ErrorAction Stop

    # URL の一覧は作り直す(前に登録したURLが残らないように)
    $urlKey = "$useKey\RestoreOnStartupURLs"
    if (Test-Path -LiteralPath $urlKey) { Remove-Item -LiteralPath $urlKey -Recurse -Force -ErrorAction Stop }
    New-Item -Path $urlKey -Force -ErrorAction Stop | Out-Null
    for ($i = 0; $i -lt $Url.Count; $i++) {
        New-ItemProperty -LiteralPath $urlKey -Name ($i + 1) -Value $Url[$i] -PropertyType String -Force -ErrorAction Stop | Out-Null
    }
    $kind = if ($lock) { '固定' } else { '推奨(使う人が変更できる)' }
    Write-Host "[OK] ポリシーを書きました($kind)" -ForegroundColor Green
} catch {
    Write-Host "[NG] ポリシーを書けませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 4. 初期設定ファイル(initial_preferences)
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

Write-Host "`n確認: Edge のアドレスバーに edge://policy と入れると、ポリシーが効いているか見られます。" -ForegroundColor Cyan
if (-not $managed) {
    Write-Host '管理されていないPCでは、使う人が初めて Edge を開いたときに起動時のページが入ります。' -ForegroundColor Cyan
}
if ($ng) { Exit-Script 1 }
Exit-Script 0
