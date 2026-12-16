# PC_Kitting(pckitting)をダウンロードフォルダに取得して展開するコマンド
# PowerShell に貼り付けて実行する。

iwr https://github.com/ToolShed47F/pckitting/archive/refs/heads/main.zip -OutFile "$env:USERPROFILE\Downloads\pckitting.zip" -UseBasicParsing
Expand-Archive "$env:USERPROFILE\Downloads\pckitting.zip" -DestinationPath "$env:USERPROFILE\Downloads\pckitting" -Force

# ネットから落としたファイルには「インターネットから来た」という印(Zone.Identifier)が付き、
# PS1 を実行すると警告が出たり止まったりする。展開したフォルダの中を全部まとめて印を消す。
Get-ChildItem "$env:USERPROFILE\Downloads\pckitting" -Recurse -File | Unblock-File
