# PC_Kitting(pckitting)をダウンロードフォルダに取得して展開するコマンド
# PowerShell に貼り付けて実行する。

iwr https://github.com/ToolShed47F/pckitting/archive/refs/heads/main.zip -OutFile "$env:USERPROFILE\Downloads\pckitting.zip" -UseBasicParsing
Expand-Archive "$env:USERPROFILE\Downloads\pckitting.zip" -DestinationPath "$env:USERPROFILE\Downloads\pckitting" -Force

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

