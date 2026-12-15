# PC_Kitting(pckitting)をダウンロードフォルダに取得して展開するコマンド
# PowerShell に貼り付けて実行する。

iwr https://github.com/ToolShed47F/pckitting/archive/refs/heads/main.zip -OutFile "$env:USERPROFILE\Downloads\pckitting.zip"
Expand-Archive "$env:USERPROFILE\Downloads\pckitting.zip" -DestinationPath "$env:USERPROFILE\Downloads\pckitting" -Force
