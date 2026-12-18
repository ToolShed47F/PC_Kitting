<#
.SYNOPSIS
    キッティング親スクリプト。先頭に番号の付いた *.ps1 を、下の $Run に書いた番号順に実行する。

.DESCRIPTION
    - 同じフォルダにある「先頭が数字の *.ps1」を 番号→ファイル で対応付ける。
    - 実行するステップは下の $Run に「番号」で並べる。順番は書いた順。
    - やらないステップは行頭に # を付けてコメントアウトすれば除外できる。
    - ファイル名は番号で引くので、各 ps1 の名前が変わっても $Run はそのまま使える。
    - 各ステップの成否はログ(kitting_日時.log)に残す。既定は失敗しても続行。

.NOTES
    管理者として開いた PowerShell で実行すること。
    実行例:  powershell -ExecutionPolicy Bypass -File .\Run-Kitting.ps1
             .\Run-Kitting.ps1 -StopOnError   # 失敗したら止める
#>
#requires -RunAsAdministrator
param(
    [switch]$StopOnError   # 付けると、失敗した時点で止める(既定は続行)
)

# ───────────────────────────────────────────────
# 実行するステップ(番号)。この順に実行する。
# やらないものは行頭に # を付けて除外する。
# ───────────────────────────────────────────────
$Run = @(
    # --- 第1段: 管理者で実行(使用者ユーザーが初めてログオンする前) ---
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

    # --- 第2段: 使用者ユーザーで一度ログオンしたあと、管理者で実行 ---
#   200   # scan フォルダーを作って共有する(使用者のユーザーフォルダーができてから)
#   210   # 作業用ユーザーを消す(最後)

    # --- 第3段: 使用者ユーザーでログオンして、そのユーザーで実行(管理者でなくてよい) ---
    #     このスクリプトは管理者用なので、300 番台は1本ずつ直接実行する
    #     300 トレイのアイコンを常に表示(アプリを一度起動して、トレイに出てから)
    #     310 クイックアクセスの履歴を消す
    #     320 ダウンロードフォルダーの中身を消す
    #     330 ゴミ箱を空にする
)
#   40    # ← これはスキップ(コメントアウトの例)
    50    # 例: ドライバ
    60    # 例: Windows Update
    70    # 例: Office
    80    # 例: Adobe Reader
    90    # 例: DocuWorks
    100   # 例: ESET(AVは後ろ)
    110   # 例: プリンタ追加
    120   # 例: 既定プリンタ/モノクロ等
    130   # 例: ユーザー作成
    140   # 例: UI/既定アプリ設定
    200   # 例: セットアップ用アカウント削除(最後)
)
# ───────────────────────────────────────────────

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

$here = $PSScriptRoot
$log  = Join-Path $here ("kitting_{0:yyyyMMdd_HHmmss}.log" -f (Get-Date))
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

Log "=== キッティング開始: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') ==="
Log "ログ: $log`n"

$ok = 0; $ng = 0; $skip = 0
foreach ($n in $Run) {
    $n = [int]$n
    $file = $byNum[$n]
    if (-not $file) {
        Log "[SKIP] 番号 $n に対応する *.ps1 が見つかりません"
        $skip++
        continue
    }

    Log "`n=== [$n] $($file.Name) ==="
    $LASTEXITCODE = 0
    try {
        & $file.FullName
        if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
            Log "[NG] [$n] $($file.Name): 終了コード $LASTEXITCODE"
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
