# PC_Kitting をダウンロードフォルダに取得して展開するコマンド
# PowerShell に貼り付けて実行する。
# スクリプト類は GeneralTools リポジトリの PC_Kitting フォルダに移した。
# GeneralTools をまるごと落として、PC_Kitting フォルダの中身だけを Downloads\pckitting にコピーする。

iwr https://github.com/ToolShed47F/GeneralTools/archive/refs/heads/main.zip -OutFile "$env:USERPROFILE\Downloads\GeneralTools.zip" -UseBasicParsing
Expand-Archive "$env:USERPROFILE\Downloads\GeneralTools.zip" -DestinationPath "$env:USERPROFILE\Downloads\GeneralTools" -Force
New-Item "$env:USERPROFILE\Downloads\pckitting" -ItemType Directory -Force | Out-Null
Copy-Item "$env:USERPROFILE\Downloads\GeneralTools\GeneralTools-main\PC_Kitting\*" "$env:USERPROFILE\Downloads\pckitting" -Recurse -Force

# ネットから落としたファイルには「インターネットから来た」という印(Zone.Identifier)が付き、
# PS1 を実行すると警告が出たり止まったりする。展開したフォルダの中を全部まとめて印を消す。
Get-ChildItem "$env:USERPROFILE\Downloads\pckitting" -Recurse -File | Unblock-File


# プロキシを使っているかを確認するコマンド

# 設定アプリ(「ネットワークとインターネット」→「プロキシ」)のプロキシ。ログインしているユーザーごとの設定。
# ProxyEnable が 1 なら手動のプロキシがオンで、ProxyServer にそのアドレスが入っている。
# AutoConfigURL に何か入っていれば、自動設定のスクリプトを使っている。
Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings" | Select-Object ProxyEnable, ProxyServer, AutoConfigURL

# Windows Update など、裏で動くサービス用のプロキシ(WinHTTP)。PC全体の設定。
netsh winhttp show proxy


# PowerShell で打ったコマンドの履歴(上矢印キーで出てくるもの)を消すコマンド
# 1行目: 今開いている窓の履歴(Get-History で出るもの)を消す
# 2行目: 上矢印キーで出てくる、今開いている窓の履歴を消す
# 3行目: 次に PowerShell を開いたときにも出てくる、保存された履歴のファイルを消す
Clear-History
[Microsoft.PowerShell.PSConsoleReadLine]::ClearHistory()
Remove-Item (Get-PSReadLineOption).HistorySavePath -ErrorAction SilentlyContinue


# ビジネスフォン(NEC DT400 / 主装置は Aspire UX の可能性)で明日試すこと
# 目的: 内線転送ではなく、保留して「〇番です」で渡せるようにする

# 1. 内線と外線で着信音を変える(自分の電話機だけでできる / マニュアル 1-29)
#    スピーカ → 920 → 1(内線) か 2(外線) → 音色 1〜8(押すと試し鳴りする) → スピーカで確定
#    転送で回ってくる電話は内線として鳴るので、外線と違う音にしておけば取り違えない

# 2. グループ代理応答(マニュアル 1-56)
#    受話器を上げて 827 → 同じグループ内で鳴っている電話に出られる

# 3. 内線グループ保留(ボタン不要 / マニュアル 1-63 / 工事設定が要る場合あり)
#    渡す側: 通話中に 保留 → 833 → 受話器を戻す
#    受ける側: 受話器を上げて 834

# 4. パーク保留(ボタン不要 / マニュアル 1-64 / 工事設定が要る場合あり)
#    渡す側: 通話中に 保留 → 831 → パーク番号 01〜64 → 受話器を戻す →「パーク〇番です」と伝える
#    受ける側: 受話器を上げて 832 → パーク番号

# 5. ブラウザから全電話機のボタン設定(ユーザープログラミング / マニュアル 6章)
#    社内PCのブラウザで http://192.168.0.10 を開く(主装置の初期アドレス)
#    ログイン情報(管理者レベル UA)はマニュアル 6-9 を参照
#    「機能ボタン割付」で内線番号ごとにボタンを設定できる
#      外線ボタン   = *01 + 外線番号(01, 02, 03 … 回線の数だけ)
#      パーク保留   = *04 + パーク番号
#    1台分作ったら「多機能電話機の機能ボタン設定」のコピーで他の電話機にまとめて反映できる
#    外線ボタンがあれば、普通に保留するだけでみんなの電話機の外線ボタンが赤点滅して、誰でも押して出られる
#    Edge で画面が動かないときは「Internet Explorer モードで再読み込み」
#    ログイン画面が出ないときは、コマンドプロンプトでアドレスを探す
ipconfig
arp -a
#    ipconfig でPCが 192.168.0.xx なら同じネットワーク。arp -a に出る若い番号を順にブラウザで開いてみる

# 6. 電話機で直接ボタン設定(管理者用の電話機のみ / その電話機自身のボタンだけ / マニュアル 5-29〜5-32)
#    スピーカ → 938 → 割り当てたいボタン → *01 + 外線番号 → スピーカで確定
#    確認: ボタンを押すと登録内容が表示される / 解除: スピーカ → 938 → ボタン → 000 → スピーカ

