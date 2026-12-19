<#
.SYNOPSIS
    検証用: 154-Set-DisplayNeverOff.ps1 が、設定アプリで画面のタイムアウトを「なし」にしたときと同じになるかを確かめる。

.DESCRIPTION
    設定アプリの「画面とスリープ」で画面の項目が2段あるノートで使う。画面の案内どおりに設定アプリを操作して Enter を押すだけ。
      1. 設定アプリで、画面の項目を全部違う時間にしてもらい、2段目がどの設定かを調べる
      2. 設定アプリで全部「なし」にしてもらい、そのときの状態を記録する
      3. 設定アプリで時間を戻してもらってから 154 を流し、2 と同じになったかを比べる
    結果は画面に出すのと同じものを、このスクリプトと同じフォルダの「検証結果_画面タイムアウト.txt」にも書く。
    そのまま Copilot などに貼って見てもらえる。

.EXAMPLE
    .\900-Check-DisplayTimeout.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。154-Set-DisplayNeverOff.ps1 と同じフォルダに置くこと。
    900 番は Run-Kitting.ps1 の $Run に入れていないので、Run-Kitting では流れない(必要なときに手で流す)。
    最後は 154 を流した状態(画面のタイムアウトが「なし」)で終わる。
#>

$SUB_VIDEO     = '7516b95f-f776-4464-8c53-06167f40cc99'
$GUID_IDLE     = '3c0bc021-c8a8-4e07-a973-6b14cbcb2b7e'   # 画面をオフにする(1段目)
$GUID_CONLOCK  = '8ec4b3a5-6868-48c2-be75-4f3044be88a7'   # ロック中に画面をオフにする(154 が変える2つ目)
$LOG = Join-Path $PSScriptRoot '検証結果_画面タイムアウト.txt'

# 画面とログの両方に出す
function Say([string]$Text = '', [string]$Color = 'Gray') {
    Write-Host $Text -ForegroundColor $Color
    Add-Content -Path $LOG -Value $Text -Encoding UTF8
}

# 画面(ディスプレイ)の電源設定を全部、GUID・名前・電源接続時(AC)・バッテリー駆動時(DC)の秒で返す
function Get-VideoSettings {
    $cur = $null
    $rows = @()
    foreach ($l in (powercfg /qh SCHEME_CURRENT $SUB_VIDEO)) {
        if ($l -match 'GUID:\s*([0-9a-fA-F-]{36})\s+\((.+)\)') {
            if ($cur -and $null -ne $cur.AC) { $rows += $cur }
            $cur = [pscustomobject]@{ GUID = $Matches[1].ToLower(); Name = $Matches[2].Trim(); AC = $null; DC = $null }
        } elseif ($cur -and $l -match '\bAC\b.*(0x[0-9a-fA-F]{8})') {
            $cur.AC = [Convert]::ToInt32($Matches[1], 16)
        } elseif ($cur -and $l -match '\bDC\b.*(0x[0-9a-fA-F]{8})') {
            $cur.DC = [Convert]::ToInt32($Matches[1], 16)
        }
    }
    if ($cur -and $null -ne $cur.AC) { $rows += $cur }
    return $rows
}

function Show-Settings($Rows, [string]$Title) {
    Say "--- $Title(AC=電源接続時 / DC=バッテリー駆動時、秒。0 は「なし」) ---"
    $text = ($Rows | Format-Table GUID, Name, AC, DC -AutoSize | Out-String).TrimEnd()
    Say $text
    Say ''
}

function Wait-User([string]$Message) {
    Write-Host ''
    Write-Host $Message -ForegroundColor Yellow
    Read-Host '終わったら Enter' | Out-Null
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    exit 1
}

$script046 = Get-ChildItem -Path $PSScriptRoot -Filter '*Set-DisplayNeverOff.ps1' -File | Select-Object -First 1
if (-not $script046) {
    Write-Host "154-Set-DisplayNeverOff.ps1 が同じフォルダにありません: $PSScriptRoot" -ForegroundColor Red
    exit 1
}

Set-Content -Path $LOG -Value '' -Encoding UTF8
Say '=== 検証: 154(画面のタイムアウト)が、設定アプリの操作と同じになるか ===' 'Cyan'
Say "日時: $(Get-Date -Format 'yyyy/MM/dd HH:mm') / PC: $env:COMPUTERNAME / Windows: $((Get-CimInstance Win32_OperatingSystem).Caption) $((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').DisplayVersion) (ビルド $([Environment]::OSVersion.Version.Build))"
Say "電源プラン: $((powercfg /getactivescheme) -join '')"
Say ''

# ---------- 1. 2段目がどの設定か調べる ----------
$start = Get-VideoSettings
Show-Settings $start '最初の状態'

Wait-User @'
【手順1】設定アプリ →「システム」→「電源とバッテリー」→「画面とスリープ」で、画面の項目を全部違う時間にしてください。例:
    1段目  電源接続時 2分 / バッテリー駆動時 3分
    2段目  電源接続時 5分 / バッテリー駆動時 10分
  (最初から同じ時間の項目があると見分けにくいので、全部違う時間にする)
'@

$step1 = Get-VideoSettings
Show-Settings $step1 '手順1: 設定アプリで全部違う時間にしたあと'

$changed = @($step1 | Where-Object {
    $g = $_.GUID
    $b = $start | Where-Object GUID -eq $g
    -not $b -or $b.AC -ne $_.AC -or $b.DC -ne $_.DC
})
Say '--- 設定アプリの操作で変わった設定 ---'
if ($changed.Count -eq 0) {
    Say '  (変わったものがありません。設定アプリの時間を最初と違う値にしてから、もう一度実行してください)' 'Red'
} else {
    $changed | ForEach-Object { Say ("  {0}  {1}  AC={2} DC={3}" -f $_.GUID, $_.Name, $_.AC, $_.DC) }
}
Say ''

$others = @($changed | Where-Object { $_.GUID -ne $GUID_IDLE })
if ($others.Count -eq 0) {
    Say '判定: 画面の項目は1段目(画面をオフにする)しか動きませんでした。2段目が見つかりません。' 'Yellow'
} elseif (@($others | Where-Object { $_.GUID -ne $GUID_CONLOCK }).Count -eq 0) {
    Say "判定: 2段目は「$(($others | Select-Object -First 1).Name)」($GUID_CONLOCK)でした。154 が変えている設定と同じです。" 'Green'
} else {
    Say '判定: 2段目は、154 が変えていない設定でした。上の「変わった設定」の GUID を 154 に足す必要があります。' 'Red'
}
Say ''

# ---------- 2. 設定アプリで「なし」にしたときを記録 ----------
Wait-User '【手順2】設定アプリで、画面の項目を全部「なし」にしてください(電源接続時もバッテリー駆動時も)。'
$gui = Get-VideoSettings
Show-Settings $gui '手順2: 設定アプリで全部「なし」にしたあと'

# ---------- 3. 時間を戻してから 154 を流して比べる ----------
Wait-User '【手順3】設定アプリで、画面の項目を手順1の時間に戻してください。Enter を押すと 154 を流します。'
$beforeScript = Get-VideoSettings
Show-Settings $beforeScript '手順3: 時間を戻したあと(154 を流す前)'

Say "--- $($script046.Name) を流します ---"
$out = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script046.FullName 2>&1 | Out-String
Say $out.TrimEnd()
Say ''

$afterScript = Get-VideoSettings
Show-Settings $afterScript '手順3: 154 を流したあと'

Say '=== 比べた結果: 設定アプリで「なし」にしたとき と 154 を流したとき ===' 'Cyan'
$diff = @()
foreach ($r in $afterScript) {
    $g = $gui | Where-Object GUID -eq $r.GUID
    if (-not $g -or $g.AC -ne $r.AC -or $g.DC -ne $r.DC) {
        $diff += [pscustomobject]@{
            GUID = $r.GUID; Name = $r.Name
            '設定アプリ(AC/DC)' = if ($g) { "$($g.AC) / $($g.DC)" } else { '(なし)' }
            '154(AC/DC)'       = "$($r.AC) / $($r.DC)"
        }
    }
}
if ($diff.Count -eq 0) {
    Say '[OK] 全部同じでした。154 は設定アプリで「なし」にしたときと同じ結果になります。' 'Green'
    $code = 0
} else {
    Say '[NG] 違うところがありました:' 'Red'
    Say (($diff | Format-Table -AutoSize | Out-String).TrimEnd())
    $code = 1
}
Say ''
Say "結果はこのファイルにも書きました: $LOG"
exit $code
