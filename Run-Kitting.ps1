<#
.SYNOPSIS
    キッティング親スクリプト。先頭に番号の付いた *.ps1 を、段ごとに、下の $Run に書いた番号順に実行する。

.DESCRIPTION
    番号で段が決まる。流すときに、どの段を流すかを選ぶ。
      第1段(番号 100~199)… 使用者ユーザーが初めてログオンする前に、管理者で流す
      第2段(番号 200~299)… 使用者ユーザーで一度ログオンしたあとに、管理者で流す
      第3段(番号 300~)    … 使用者ユーザーでログオンして、そのユーザーで流す(管理者でなくてよい)
    - 同じフォルダにある「先頭が数字の *.ps1」を 番号→ファイル で対応付ける。
    - 実行するステップは下の $Run に「番号」で並べる。順番は書いた順。
    - やらないステップは「0_流す手順を選ぶ.bat」で、上下キーとスペースでオフにできる(手順の選択.txt に残る)。
      行頭に # を付けてコメントアウトしても除外できる。
    - 各ステップの成否はログ(log フォルダの kitting_段_日時.log)に残す。既定は失敗しても続行。

.EXAMPLE
    .\Run-Kitting.ps1 -Phase 1     # 第1段
    .\Run-Kitting.ps1              # どの段を流すか聞いてくる
    .\Run-Kitting.ps1 -Phase 1 -StopOnError   # 失敗したら止める

.NOTES
    ふだんは同じフォルダの「1_設定ユーザーで実行.bat」などをダブルクリックして使う(管理者が要る段は自動で管理者に切り替わる)。
#>
param(
    [ValidateSet(0, 1, 2, 3)]
    [int]$Phase = 0,       # 流す段(0 なら聞く)
    [switch]$StopOnError   # 付けると、失敗した時点で止める(既定は続行)
)

# ───────────────────────────────────────────────
# 実行するステップ(番号)。この順に実行する。
# やらないものは「0_流す手順を選ぶ.bat」でオフにする(手順の選択.txt に残る)。行頭に # を付けて除外してもよい。
# ───────────────────────────────────────────────
$Run = @(
    # --- 第1段(100~199): 管理者で実行(使用者ユーザーが初めてログオンする前) ---
    # 入力や確認が要るものを最初にまとめてある。ここが済めば、あとは放っておける
    100   # PC名を変える(再起動は最後にまとめる)
    103   # 管理者ユーザーと使用者ユーザーを作る
    106   # HPのドライバー(HPのPCだけ)
    109   # プリンターを追加する
    112   # ディスプレイの拡大率を 100% にする
    # ネットワーク・不要なアプリ
    115   # ネットワークをプライベートにする
    118   # ファイルとプリンターの共有をオンにする
    121   # 不要なアプリを消す
    # インストール
    124   # Office
    127   # Adobe Acrobat Reader
    130   # PDF の既定のアプリを Adobe にする(127 のあと)
    133   # Report Viewer
    136   # DocuWorks 8
    139   # ESET
    142   # 通常使うプリンターを DocuWorks Printer にする(109・136 のあと)
    145   # プリンターを白黒が既定にする(109 のあと)
    # 設定
    148   # 初回ログオンのプライバシー設定を出さない
    151   # スリープを「なし」にする
    154   # 画面のタイムアウトを「なし」にする
    157   # ふたを閉じたときに何もしない(ノートPC)
    160   # 音量をミュートにする
    163   # その他の Microsoft 製品の更新も受け取る
    166   # 信頼済みサイト
    169   # Edge の起動時のページ(使用者が Edge を開く前)
    172   # タスクバーのピン留め(使用者が初めてログオンする前)
    175   # タスクバーの検索を隠す
    178   # スタートメニューを一覧表示にする
    181   # スタートメニューのモバイルデバイスをオフにする
    184   # スクリーンセーバー
    187   # SMB1 のサーバー機能
    190   # Windows Update(一番最後。終わったら再起動を聞いてくる)

    # --- 第2段(200~299): 使用者ユーザーで一度ログオンしたあと、管理者で実行 ---
    200   # scan フォルダーを作って共有する(使用者のユーザーフォルダーができてから)
    210   # 作業用ユーザーを消す(最後)

    # --- 第3段(300~399): 使用者ユーザーでログオンして、そのユーザーで実行(管理者でなくてよい) ---
    300   # トレイのアイコンを常に表示(アプリを一度起動して、トレイに出てから)
    310   # クイックアクセスの履歴を消す
    320   # ダウンロードフォルダーの中身を消す
    330   # ゴミ箱を空にする
)
# ───────────────────────────────────────────────

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

$PHASES = @{
    1 = @{ Min = 100; Max = 199;          Admin = $true;  Label = '第1段: 使用者ユーザーが初めてログオンする前(管理者)' }
    2 = @{ Min = 200; Max = 299;          Admin = $true;  Label = '第2段: 使用者ユーザーで一度ログオンしたあと(管理者)' }
    3 = @{ Min = 300; Max = 399; Admin = $false; Label = '第3段: 使用者ユーザーで(管理者でなくてよい)' }
}

# どの段を流すか(指定が無ければ聞く)
if ($Phase -eq 0) {
    Write-Host 'どの段を流しますか?' -ForegroundColor Cyan
    1..3 | ForEach-Object { Write-Host "  $_ : $($PHASES[$_].Label)" }
    while ($Phase -eq 0) {
        $a = (Read-Host '番号(Enterだけで中止)').Trim()
        if (-not $a) { Write-Host '中止しました。' -ForegroundColor Yellow; exit 0 }
        if ($a -match '^[1-3]$') { $Phase = [int]$a }
    }
}
$ph = $PHASES[$Phase]

# 管理者が要る段か / 第3段を管理者で流そうとしていないか
$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($ph.Admin -and -not $isAdmin) {
    Write-Host "$($ph.Label) は、PowerShell を「管理者として実行」で開いて流してください。" -ForegroundColor Red
    exit 1
}
if (-not $ph.Admin -and $isAdmin) {
    Write-Host "今のユーザー($env:USERNAME)は管理者として実行しています。第3段は、その設定を使う使用者ユーザーで流すものです。" -ForegroundColor Yellow
    $a = (Read-Host 'このまま続けますか? (Y/N)').Trim()
    if ($a -notmatch '^[yYｙＹ]$') { Write-Host '中止しました。' -ForegroundColor Yellow; exit 0 }
}

$here = $PSScriptRoot
$logDir = Join-Path $here 'log'   # ログは log フォルダにまとめる(無ければ作る)
if (-not (Test-Path -LiteralPath $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
$log  = Join-Path $logDir ("kitting_{0}_{1:yyyyMMdd_HHmmss}.log" -f $Phase, (Get-Date))

# ───────── 見た目のための関数 ─────────
$RULE_W = 66   # 線の長さ(半角の文字数)

# 画面に色付きで出して、ログにも同じ文字を残す
function Out-Line([string]$Text = '', [string]$Color = 'Gray') {
    Write-Host $Text -ForegroundColor $Color
    Add-Content -Path $log -Value $Text -Encoding UTF8
}
# 全角は2、半角は1として見た目の幅を数える
function Get-DisplayWidth([string]$s) {
    $w = 0
    foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 0xFF) { $w += 2 } else { $w += 1 } }
    $w
}
# 見た目の幅でそろえる(右に空白を足す。長すぎるときは切って .. を付ける)
function Format-Pad([string]$s, [int]$Width) {
    if ((Get-DisplayWidth $s) -gt $Width) {
        $cut = ''
        foreach ($c in $s.ToCharArray()) {
            if ((Get-DisplayWidth ($cut + $c)) -gt ($Width - 2)) { break }
            $cut += $c
        }
        $s = $cut + '..'
    }
    $s + (' ' * [Math]::Max(0, $Width - (Get-DisplayWidth $s)))
}
function Format-Elapsed([TimeSpan]$t) {
    if ($t.TotalSeconds -lt 60) { return '{0}秒' -f [int][Math]::Floor($t.TotalSeconds) }
    if ($t.TotalHours -lt 1)    { return '{0}分{1:00}秒' -f [int][Math]::Floor($t.TotalMinutes), $t.Seconds }
    '{0}時間{1:00}分' -f [int][Math]::Floor($t.TotalHours), $t.Minutes
}
function Set-Title([string]$s) {
    try { $Host.UI.RawUI.WindowTitle = $s } catch { }
}

# 下の $Run の行に書いた説明(# のあと)を、番号ごとに読み取って画面に出す
$desc = @{}
foreach ($line in (Get-Content -Path $PSCommandPath -Encoding UTF8)) {
    if ($line -match '^\s*(\d+)\s*#\s*(.+?)\s*$') { $desc[[int]$Matches[1]] = $Matches[2] }
}

# フォルダ内の「先頭が数字の *.ps1」を 番号→ファイル で対応付ける(親自身は除外)
$byNum = @{}
$dupWarn = @()
Get-ChildItem -Path $here -Filter *.ps1 -File | ForEach-Object {
    if ($_.FullName -eq $PSCommandPath) { return }
    if ($_.Name -match '^\s*(\d+)') {
        $n = [int]$Matches[1]
        if ($byNum.ContainsKey($n)) {
            $dupWarn += "番号が重複しています: $n -> $($byNum[$n].Name) / $($_.Name)(先に見つかった方を使用)"
        } else {
            $byNum[$n] = $_
        }
    }
}

# この段で流す番号
$steps = @($Run | ForEach-Object { [int]$_ } | Where-Object { $_ -ge $ph.Min -and $_ -le $ph.Max })

# 「0_流す手順を選ぶ.bat」でオフにした番号(手順の選択.txt。無ければ全部流す)
$SELECT_FILE = Join-Path $here '手順の選択.txt'
$offSet = @{}
if (Test-Path -LiteralPath $SELECT_FILE) {
    foreach ($line in (Get-Content -LiteralPath $SELECT_FILE -Encoding UTF8)) {
        if ($line -match '^\s*(\d+)\s*$') { $offSet[[int]$Matches[1]] = $true }
    }
}
$offCount = @($steps | Where-Object { $offSet.ContainsKey($_) }).Count
$total = $steps.Count - $offCount

# ───────── 開始の看板 ─────────
$cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
$model = if ($cs) { ('{0} {1}' -f $cs.Manufacturer, $cs.Model).Trim() } else { '不明' }
$startAt = Get-Date

Out-Line ''
Out-Line ('=' * $RULE_W) 'Cyan'
Out-Line '   P C   キ ッ テ ィ ン グ' 'White'
Out-Line ('   ' + $ph.Label) 'Cyan'
Out-Line ('-' * $RULE_W) 'DarkCyan'
Out-Line ('   PC名     : ' + $env:COMPUTERNAME) 'Gray'
Out-Line ('   機種     : ' + $model) 'Gray'
Out-Line ('   ユーザー : ' + $env:USERNAME + $(if ($isAdmin) { '(管理者として実行中)' } else { '' })) 'Gray'
Out-Line ('   開始     : ' + $startAt.ToString('yyyy-MM-dd HH:mm:ss')) 'Gray'
Out-Line ('   手順の数 : ' + $total + $(if ($offCount) { "(オフにした手順 $offCount)" } else { '' })) 'Gray'
Out-Line ('   ログ     : ' + $log) 'DarkGray'
Out-Line ('=' * $RULE_W) 'Cyan'
foreach ($w in $dupWarn) { Out-Line "  [注意] $w" 'Yellow' }

# ───────── 1つずつ実行 ─────────
$results = @()
$i = 0
foreach ($n in $steps) {
    $label = if ($desc.ContainsKey($n)) { $desc[$n] } else { '' }
    if ($offSet.ContainsKey($n)) {   # 選択でオフにした手順は流さない
        $results += [pscustomobject]@{ Num = $n; Label = $label; State = 'OFF'; Note = ''; Time = [TimeSpan]::Zero }
        continue
    }
    $i++
    $counter = '[{0,2}/{1}]' -f $i, $total
    Set-Title ("キッティング 第{0}段  {1}  {2:000} {3}" -f $Phase, $counter, $n, $label)

    Out-Line ''
    Out-Line ('-' * $RULE_W) 'DarkCyan'
    Out-Line (" {0}  {1:000}  {2}" -f $counter, $n, $label) 'White'
    $file = $byNum[$n]
    if (-not $file) {
        Out-Line ('-' * $RULE_W) 'DarkCyan'
        Out-Line "  － 番号 $n の *.ps1 が見つかりません" 'Yellow'
        $results += [pscustomobject]@{ Num = $n; Label = $label; State = 'NONE'; Note = 'ファイルなし'; Time = [TimeSpan]::Zero }
        continue
    }
    Out-Line ("      " + $file.Name) 'DarkGray'
    Out-Line ('-' * $RULE_W) 'DarkCyan'

    $sw = [Diagnostics.Stopwatch]::StartNew()
    $state = 'OK'; $note = ''
    $global:LASTEXITCODE = 0   # 子のスクリプトの exit はグローバルの値に入るので、グローバルの方を見る
    try {
        & $file.FullName
        if ($global:LASTEXITCODE -and $global:LASTEXITCODE -ne 0) {
            $state = 'NG'; $note = "終了コード $global:LASTEXITCODE"
        }
    } catch {
        $state = 'NG'; $note = $_.Exception.Message
    }
    $sw.Stop()
    $el = Format-Elapsed $sw.Elapsed

    if ($state -eq 'OK') {
        Out-Line ("  ○ 成功   ({0})" -f $el) 'Green'
    } else {
        Out-Line ("  × 失敗   {0}   ({1})" -f $note, $el) 'Red'
    }
    $results += [pscustomobject]@{ Num = $n; Label = $label; State = $state; Note = $note; Time = $sw.Elapsed }

    if ($state -eq 'NG' -and $StopOnError) {
        Out-Line '  -StopOnError のため、ここで止めます。' 'Yellow'
        break
    }
}

# ───────── 結果のまとめ ─────────
$ok   = @($results | Where-Object State -eq 'OK').Count
$ng   = @($results | Where-Object State -eq 'NG').Count
$none = @($results | Where-Object State -eq 'NONE').Count
$off  = @($results | Where-Object State -eq 'OFF').Count
$allTime = Format-Elapsed ((Get-Date) - $startAt)

Out-Line ''
Out-Line ''
Out-Line ('=' * $RULE_W) 'Cyan'
Out-Line ('   結果   ' + $ph.Label) 'White'
Out-Line ('-' * $RULE_W) 'DarkCyan'
foreach ($r in $results) {
    switch ($r.State) {
        'OK'    { $mark = '○'; $color = 'Green' }
        'NG'    { $mark = '×'; $color = 'Red' }
        'OFF'   { $mark = '－'; $color = 'DarkGray' }
        default { $mark = '－'; $color = 'Yellow' }
    }
    $time = switch ($r.State) { 'NONE' { '' } 'OFF' { 'オフ' } default { Format-Elapsed $r.Time } }
    $time = (' ' * [Math]::Max(0, 8 - (Get-DisplayWidth $time))) + $time   # 時間は右にそろえる
    $line = '   {0} {1:000}  {2}{3}' -f $mark, $r.Num, (Format-Pad $r.Label 44), $time
    Out-Line $line $color
    if ($r.State -ne 'OK' -and $r.Note) { Out-Line ('          ' + $r.Note) $color }
}
Out-Line ('-' * $RULE_W) 'DarkCyan'
$sumColor = if ($ng -gt 0) { 'Red' } elseif ($none -gt 0) { 'Yellow' } else { 'Green' }
Out-Line ('   成功 {0}  /  失敗 {1}  /  見つからない {2}  /  オフ {3}    かかった時間 {4}' -f $ok, $ng, $none, $off, $allTime) $sumColor
Out-Line ('   ログ: ' + $log) 'DarkGray'
Out-Line ('=' * $RULE_W) 'Cyan'

Set-Title ("キッティング 第{0}段  完了  成功 {1} / 失敗 {2}" -f $Phase, $ok, $ng)
