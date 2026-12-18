<#
.SYNOPSIS
    キッティング用: Run-Kitting.ps1 で流す手順を、上下キーとスペースでオン / オフする。

.DESCRIPTION
    Run-Kitting.ps1 の $Run に書いてある手順を一覧で出す。
      上下キー        … 動かす(PageUp / PageDown で1画面ずつ、Home / End で先頭 / 最後)
      スペース        … オン / オフを切り替える
      A               … 全部オンにする
      Enter           … 保存して終わる
      Esc             … 保存しないで終わる
    オフにした番号は、同じフォルダの「手順の選択.txt」に保存する。Run-Kitting.ps1 はそれを読んで、その手順をとばす。
    次に開いたときは、前に保存した選択から始まる。

.EXAMPLE
    .\Select-KittingSteps.ps1

.NOTES
    管理者でなくても動く。ふだんは「0_流す手順を選ぶ.bat」をダブルクリックして使う。
    手順の選択.txt はスクリプトを新しい版に置き換えても残しておけば、選択はそのまま使える。
#>

$RUNNER      = Join-Path $PSScriptRoot 'Run-Kitting.ps1'
$SELECT_FILE = Join-Path $PSScriptRoot '手順の選択.txt'
$PHASE_LABEL = @{
    1 = '第1段  使用者ユーザーが初めてログオンする前(管理者)'
    2 = '第2段  使用者ユーザーで一度ログオンしたあと(管理者)'
    3 = '第3段  使用者ユーザーで(管理者でなくてよい)'
}

# 全角は2、半角は1として見た目の幅を数える
function Get-DisplayWidth([string]$s) {
    $w = 0
    foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 0xFF) { $w += 2 } else { $w += 1 } }
    $w
}
# 見た目の幅でそろえる(長すぎるときは切る)
function Format-Pad([string]$s, [int]$Width) {
    if ((Get-DisplayWidth $s) -gt $Width) {
        $cut = ''
        foreach ($c in $s.ToCharArray()) {
            if ((Get-DisplayWidth ($cut + $c)) -gt $Width) { break }
            $cut += $c
        }
        $s = $cut
    }
    $s + (' ' * [Math]::Max(0, $Width - (Get-DisplayWidth $s)))
}

Write-Host '=== 流す手順を選ぶ ===' -ForegroundColor Cyan

if (-not (Test-Path -LiteralPath $RUNNER)) {
    Write-Host "[NG] Run-Kitting.ps1 が見つかりません: $RUNNER" -ForegroundColor Red
    exit 1
}

# 1. Run-Kitting.ps1 の $Run から、番号と説明を読む(# を付けて外してある行は出さない)
$steps = @()
$inRun = $false
foreach ($line in (Get-Content -LiteralPath $RUNNER -Encoding UTF8)) {
    if (-not $inRun) {
        if ($line -match '^\s*\$Run\s*=\s*@\(') { $inRun = $true }
        continue
    }
    if ($line -match '^\s*\)') { break }
    if ($line -match '^\s*(\d+)\s*(?:#\s*(.*?))?\s*$') {
        $steps += [pscustomobject]@{ Num = [int]$Matches[1]; Label = "$($Matches[2])" }
    }
}
if ($steps.Count -eq 0) {
    Write-Host '[NG] Run-Kitting.ps1 の $Run に手順が見つかりません' -ForegroundColor Red
    exit 1
}

# 2. フォルダにあるスクリプトと、前に保存した選択を読む
$exists = @{}
Get-ChildItem -Path $PSScriptRoot -Filter *.ps1 -File | ForEach-Object {
    if ($_.Name -match '^\s*(\d+)') { $exists[[int]$Matches[1]] = $true }
}
$offSet = @{}
if (Test-Path -LiteralPath $SELECT_FILE) {
    foreach ($line in (Get-Content -LiteralPath $SELECT_FILE -Encoding UTF8)) {
        if ($line -match '^\s*(\d+)\s*$') { $offSet[[int]$Matches[1]] = $true }
    }
}

# 3. 画面に出す行を作る(段の見出しと手順)
$items = New-Object System.Collections.ArrayList
$lastPhase = 0
foreach ($s in $steps) {
    $p = if ($s.Num -lt 200) { 1 } elseif ($s.Num -lt 300) { 2 } else { 3 }
    if ($p -ne $lastPhase) {
        [void]$items.Add([pscustomobject]@{ Head = $true; Text = $PHASE_LABEL[$p] })
        $lastPhase = $p
    }
    [void]$items.Add([pscustomobject]@{
        Head = $false; Num = $s.Num; Label = $s.Label
        On = -not $offSet.ContainsKey($s.Num); Exists = $exists.ContainsKey($s.Num)
    })
}

Write-Host '  上下キー: 動かす   スペース: オン/オフ   A: 全部オン   Enter: 保存して終わる   Esc: 保存しないで終わる'
Write-Host ''

# 4. 画面の場所を取る(今までの表示は消さずに、下に一覧を出す)
$width  = [Math]::Max(40, [Console]::WindowWidth - 1)
$height = [Math]::Max(5, [Math]::Min($items.Count, [Console]::WindowHeight - 6))
for ($r = 0; $r -le $height; $r++) { Write-Host '' }
$top = [Console]::CursorTop - ($height + 1)

$cur = 0
while ($items[$cur].Head) { $cur++ }
$offset = 0

function Move-Cursor([int]$Step) {
    $i = $script:cur
    $dir = [Math]::Sign($Step)
    $count = [Math]::Abs($Step)
    while ($count -gt 0) {
        $j = $i + $dir
        while ($j -ge 0 -and $j -lt $items.Count -and $items[$j].Head) { $j += $dir }
        if ($j -lt 0 -or $j -ge $items.Count) { break }
        $i = $j
        $count--
    }
    $script:cur = $i
}

function Show-List {
    # カーソルが見える位置に一覧をずらす(すぐ上が段の見出しなら、見出しも見せる)
    $want = $script:cur
    if ($want -gt 0 -and $items[$want - 1].Head) { $want-- }
    if ($want -lt $script:offset) { $script:offset = $want }
    if ($script:cur -ge $script:offset + $height) { $script:offset = $script:cur - $height + 1 }

    for ($r = 0; $r -lt $height; $r++) {
        [Console]::SetCursorPosition(0, $top + $r)
        $idx = $script:offset + $r
        if ($idx -ge $items.Count) { Write-Host (' ' * $width) -NoNewline; continue }
        $it = $items[$idx]
        if ($it.Head) {
            Write-Host (Format-Pad "  --- $($it.Text) ---" $width) -NoNewline -ForegroundColor Cyan
            continue
        }
        $box  = if ($it.On) { '[x]' } else { '[ ]' }
        $text = '  {0} {1} {2:000}  {3}' -f $(if ($idx -eq $script:cur) { '>' } else { ' ' }), $box, $it.Num, $it.Label
        if (-not $it.Exists) { $text += '  (ファイルなし)' }
        $fg = if (-not $it.Exists) { 'Yellow' } elseif ($it.On) { 'White' } else { 'DarkGray' }
        if ($idx -eq $script:cur) {
            Write-Host (Format-Pad $text $width) -NoNewline -ForegroundColor White -BackgroundColor DarkCyan
        } else {
            Write-Host (Format-Pad $text $width) -NoNewline -ForegroundColor $fg
        }
    }
    $all = @($items | Where-Object { -not $_.Head })
    $onCount = @($all | Where-Object On).Count
    [Console]::SetCursorPosition(0, $top + $height)
    $foot = '  オン {0} / オフ {1}   (全部で {2})' -f $onCount, ($all.Count - $onCount), $all.Count
    if ($items.Count -gt $height) { $foot += '   上下キーで続きが見られます' }
    Write-Host (Format-Pad $foot $width) -NoNewline -ForegroundColor Gray
}

# 5. キーを読んで動かす
$save = $false
$done = $false
try { [Console]::CursorVisible = $false } catch { }
try {
    while (-not $done) {
        Show-List
        $k = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
        switch ($k.VirtualKeyCode) {
            38 { Move-Cursor -1 }                 # 上
            40 { Move-Cursor 1 }                  # 下
            33 { Move-Cursor (-$height) }         # PageUp
            34 { Move-Cursor $height }            # PageDown
            36 { Move-Cursor (-$items.Count) }    # Home
            35 { Move-Cursor $items.Count }       # End
            32 { $items[$cur].On = -not $items[$cur].On }   # スペース
            65 { foreach ($it in $items) { if (-not $it.Head) { $it.On = $true } } }   # A
            13 { $save = $true; $done = $true }   # Enter
            27 { $done = $true }                  # Esc
        }
    }
} finally {
    try { [Console]::CursorVisible = $true } catch { }
    [Console]::SetCursorPosition(0, $top + $height)
    Write-Host ''
}

# 6. 保存する
Write-Host ''
if (-not $save) {
    Write-Host '保存しないで終わりました。前の選択のままです。' -ForegroundColor Yellow
    exit 0
}
$offItems = @($items | Where-Object { -not $_.Head -and -not $_.On })
$content = @(
    '# Run-Kitting.ps1 で流さない手順の番号(1行に1つ)'
    '# 「0_流す手順を選ぶ.bat」で選ぶと書き換わる。直接書き換えてもよい。# で始まる行は読まない。'
) + @($offItems | ForEach-Object { '{0}' -f $_.Num })
try {
    [IO.File]::WriteAllLines($SELECT_FILE, [string[]]$content, (New-Object Text.UTF8Encoding($true)))
} catch {
    Write-Host "[NG] 保存できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

if ($offItems.Count -eq 0) {
    Write-Host '[OK] 保存しました。全部の手順を流します。' -ForegroundColor Green
} else {
    Write-Host "[OK] 保存しました。次の $($offItems.Count) 個はとばします。" -ForegroundColor Green
    foreach ($it in $offItems) { Write-Host ('  {0:000}  {1}' -f $it.Num, $it.Label) -ForegroundColor DarkGray }
}
Write-Host "  保存先: $SELECT_FILE" -ForegroundColor DarkGray
exit 0
