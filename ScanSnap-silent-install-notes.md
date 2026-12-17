# ScanSnap Home のサイレントインストール メモ

## 結論
- ScanSnap Home は、公式には「サイレントインストール対応」とは書かれていない。
- ただ、中に入っているインストーラーが InstallShield 製なので、InstallShield 共通のオプションを使えば画面なしで入れられる。

## InstallShield 製とは
- InstallShield は、メーカーがインストーラー(セットアップ画面)を作るための有名なツール。
- これで作られたインストーラーは、どのメーカーのものでも共通のオプションが使える。
  - `-s` : 画面を出さずにインストールする(サイレント)
  - `-f1"ファイル"` : 応答ファイル(.iss)を指定する。インストール画面で選ぶ内容がこのファイルに書いてある
  - `-f2"ファイル"` : ログの出力先を指定する
  - `-r` : 普通に画面でインストールしながら、選んだ内容を .iss に記録する(応答ファイルを自分で作るとき)
- 見分け方: exe を右クリック →「プロパティ」→「詳細」タブに InstallShield と書いてあることが多い。

## ScanSnap Home での手順

### 1. オフラインインストーラーを入手する
- PFU(リコー)のダウンロードページで、スキャナーの機種と OS を選んで、オフラインインストーラーをダウンロードする。
- ファイル名は `WinSSHOfflineInstaller_x_y_z.exe`(x_y_z はバージョン。1.3GB くらいある)。
- .NET Framework 4.8 以降が必要(Windows 11 なら入っている)。

### 2. 中身を取り出す
オフラインインストーラーそのものに -s を付けるのではなく、中から出てくる個別のインストーラーを使う。

1. オフラインインストーラーを普通に起動する(起動まで2分くらいかかることがある)。
2. 使用許諾の画面が出たら、そこで止める(先に進まない)。
3. `%LocalAppData%\Temp\SSHomeDownloadInstaller` フォルダが展開されているので、フォルダごと別の場所にコピーする。
4. セットアップ画面はキャンセルして閉じる。

コピーしたフォルダの中:
- `Prerequisite\` … 先に入れる部品(Visual C++ ランタイムなど)
- `download\` … ScanSnap Home 本体などのインストーラー。各 exe と同じ名前の .iss(応答ファイル)が一緒に入っている

### 3. サイレントで入れる(管理者で実行)
先に Visual C++ ランタイム:

```
Prerequisite\ms_vcredist_x86_2017\vc_redist.x86.exe /install /quiet /norestart
```

次に `download` フォルダに移動して、順番に実行:

```
WinSSHomeInstaller_x_y_z.exe -s -f1".\WinSSHomeInstaller_x_y_z.iss"
WinScanSnapAI_x_y_z.exe -s -f1".\WinScanSnapAI_x_y_z.iss"
WinScanSnapHOCRPackage001_x_y_zr.exe -s -f1".\WinScanSnapHOCRPackage001_x_y_zr.iss"
WinScanSnapHOCRPackage002_x_y_zr.exe -s -f1".\WinScanSnapHOCRPackage002_x_y_zr.iss"
WinScanSnapHOCRPackage003_x_y_zr.exe -s -f1".\WinScanSnapHOCRPackage003_x_y_zr.iss"
WinScanSnapHOCRPackage004_x_y_zr.exe -s -f1".\WinScanSnapHOCRPackage004_x_y_zr.iss"
WinScanSnapHOCRPackage005_x_y_zr.exe -s -f1".\WinScanSnapHOCRPackage005_x_y_zr.iss"
WinScanSnapHOCRPackage006_x_y_zr.exe -s -f1".\WinScanSnapHOCRPackage006_x_y_zr.iss"
```

- 1行目が ScanSnap Home 本体。2行目以降は AI 機能と OCR パック(使わないなら省略できる)。
- x_y_z の部分は、実際のファイル名に合わせて書き換える。
- .iss は download フォルダに最初から入っているので、`-r` で自分で作らなくてよい。
- ログを残したいときは末尾に `-f2"C:\Windows\Temp\WinSSHomeInstaller-Install.log"` を付ける。

### 4. アンインストール(管理者で実行)

```
"%ProgramFiles(x86)%\InstallShield Installation Information\{1806D5A5-0B2C-4E54-8219-7BD4CB9CB690}\WinSSHomeInstaller_x_y_z.exe" UNINSTALL -removeonly -s -f1"%ProgramFiles(x86)%\InstallShield Installation Information\{1806D5A5-0B2C-4E54-8219-7BD4CB9CB690}\setup.iss"
```

## 注意
- PFU の案内では、インストール中はセキュリティソフトを一時停止するよう書かれている。ESET が入っている PC で失敗したら、これを疑う。
- ScanSnap Home を入れると、古い ScanSnap Manager などは入れ替えになる。ScanSnap はインストールが終わってから PC につなぐ。

## 参考
- Silent Install HQ: Fujitsu ScanSnap Home Silent Install
  https://silentinstallhq.com/fujitsu-scansnap-home-silent-install-how-to-guide
- PFU: ScanSnap Home Offline Installer ダウンロードページ
  https://www.pfu.ricoh.com/global/scanners/scansnap/dl/setup/w-sshoffline-3_7_0.html?MODEL=5018
- PFU: オフラインインストーラーでのインストール手順
  https://scansnap-ts.pfu.ricoh.com/hc/en-us/articles/10356696855311
