<#
.SYNOPSIS
    キッティング親スクリプト。先頭に番号の付いた *.ps1 を、段ごとに、下の $Run に書いた番号順に実行する。

.DESCRIPTION
    番号で段が決まる。流すときに、どの段を流すかを選ぶ。
      第1段(番号 1~199)  … 使用者ユーザーが初めてログオンする前に、管理者で流す
      第2段(番号 200~299)… 使用者ユーザーで一度ログオンしたあとに、管理者で流す
      第3段(番号 300~)    … 使用者ユーザーでログオンして、そのユーザーで流す(管理者でなくてよい)
    - 同じフォルダにある「先頭が数字の *.ps1」を 番号→ファイル で対応付ける。
    - 実行するステップは下の $Run に「番号」で並べる。順番は書いた順。
    - やらないステップは行頭に # を付けてコメントアウトすれば除外できる。
    - 各ステップの成否はログ(kitting_段_日時.log)に残す。既定は失敗しても続行。

.EXAMPLE
    .\Run-Kitting.ps1 -Phase 1     # 第1段
    .\Run-Kitting.ps1              # どの段を流すか聞いてくる
    .\Run-Kitting.ps1 -Phase 1 -StopOnError   # 失敗したら止める

.NOTES
    ふだんは同じフォルダの「1_使用者ログオン前_管理者.bat」などをダブルクリックして使う(管理者が要る段は自動で管理者に切り替わる)。
#>
param(
    [ValidateSet(0, 1, 2, 3)]
    [int]$Phase = 0,       # 流す段(0 なら聞く)
    [switch]$StopOnError   # 付けると、失敗した時点で止める(既定は続行)
)

# ───────────────────────────────────────────────
# 実行するステップ(番号)。この順に実行する。
# やらないものは行頭に # を付けて除外する。
# ───────────────────────────────────────────────
$Run = @(
    # --- 第1段(1~199): 管理者で実行(使用者ユーザーが初めてログオンする前) ---
    # 最初に入力が要るもの(PC名・ユーザー・HPのドライバー)をまとめてある
    10    # ネットワークをプライベートにする
    15    # ファイルとプリンターの共有をオンにする
    20    # PC名を変える(再起動は最後にまとめる)
    25    # 管理者ユーザーと使用者ユーザーを作る
    30    # HPのドライバー(HPのPCだけ)
    35    # 不要なアプリを消す
    40    # 初回ログオンのプライバシー設定を出さない
    45    # スリープを「なし」にする
    46    # 画面のタイムアウトを「なし」にする
    47    # ふたを閉じたときに何もしない(ノートPC)
    48    # 音量をミュートにする
    55    # その他の Microsoft 製品の更新も受け取る
    60    # Windows Update(再起動を聞いてくる)
    70    # Office
    75    # Adobe Acrobat Reader
    80    # PDF の既定のアプリを Adobe にする(75 のあと)
    85    # Report Viewer
    90    # DocuWorks 8
    95    # ESET
    100   # プリンターを追加する
    110   # 通常使うプリンターを DocuWorks Printer にする(90 のあと)
    120   # プリンターを白黒が既定にする(100 のあと)
    130   # 信頼済みサイト
    135   # Edge の起動時のページ(使用者が Edge を開く前)
    140   # タスクバーのピン留め(使用者が初めてログオンする前)
    142   # タスクバーの検索を隠す
    144   # スタートメニューを一覧表示にする
    146   # スタートメニューのモバイルデバイスをオフにする
    148   # スクリーンセーバー
    150   # SMB1 のサーバー機能
    160   # ディスプレイの拡大率を 100% にする

    # --- 第2段(200~299): 使用者ユーザーで一度ログオンしたあと、管理者で実行 ---
    200   # scan フォルダーを作って共有する(使用者のユーザーフォルダーができてから)
    210   # 作業用ユーザーを消す(最後)

    # --- 第3段(300~): 使用者ユーザーでログオンして、そのユーザーで実行(管理者でなくてよい) ---
    300   # トレイのアイコンを常に表示(アプリを一度起動して、トレイに出てから)
    310   # クイックアクセスの履歴を消す
    320   # ダウンロードフォルダーの中身を消す
    330   # ゴミ箱を空にする
)
# ───────────────────────────────────────────────

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

$PHASES = @{
    1 = @{ Min = 1;   Max = 199;          Admin = $true;  Label = '第1段: 使用者ユーザーが初めてログオンする前(管理者)' }
    2 = @{ Min = 200; Max = 299;          Admin = $true;  Label = '第2段: 使用者ユーザーで一度ログオンしたあと(管理者)' }
    3 = @{ Min = 300; Max = [int]::MaxValue; Admin = $false; Label = '第3段: 使用者ユーザーで(管理者でなくてよい)' }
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
$log  = Join-Path $here ("kitting_{0}_{1:yyyyMMdd_HHmmss}.log" -f $Phase, (Get-Date))
function Log($m) { $m | Tee-Object -FilePath $log -Append }

# フォルダ内の「先頭が数字の *.ps1」を 番号→ファイル で対応付ける(親自身は除外)
$byNum = @{}
Get-ChildItem -Path $here -Filter *.ps1 -File | ForEach-Object {
    if ($_.FullName -eq $PSCommandPath) { return }
    if ($_.Name -match '^\s*(\d+)') {
        $n = [int]$Matches[1]
        if ($byNum.ContainsKey($n)) {
            Log "[WARN] 番号が重複しています: $n -> $($byNum[$n].Name) / $($_.Name)(先に見つかった方を使用)"
        } else {
            $byNum[$n] = $_
        }
    }
}

Log "=== キッティング開始: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') / $($ph.Label) / ユーザー: $env:USERNAME ==="
Log "ログ: $log`n"

$ok = 0; $ng = 0; $skip = 0
foreach ($n in $Run) {
    $n = [int]$n
    if ($n -lt $ph.Min -or $n -gt $ph.Max) { continue }   # ほかの段のステップは流さない
    $file = $byNum[$n]
    if (-not $file) {
        Log "[SKIP] 番号 $n に対応する *.ps1 が見つかりません"
        $skip++
        continue
    }

    Log "`n=== [$n] $($file.Name) ==="
    $global:LASTEXITCODE = 0   # 子のスクリプトの exit はグローバルの値に入るので、グローバルの方を見る
    try {
        & $file.FullName
        if ($global:LASTEXITCODE -and $global:LASTEXITCODE -ne 0) {
            Log "[NG] [$n] $($file.Name): 終了コード $global:LASTEXITCODE"
            $ng++
            if ($StopOnError) { Log '  -StopOnError のため中断します。'; break }
        } else {
            Log "[OK] [$n] $($file.Name)"
            $ok++
        }
    } catch {
        Log "[NG] [$n] $($file.Name): $($_.Exception.Message)"
        $ng++
        if ($StopOnError) { Log '  -StopOnError のため中断します。'; break }
    }
}

Log "`n=== 完了: 成功 $ok / 失敗 $ng / スキップ $skip ==="
Log "ログ: $log"
