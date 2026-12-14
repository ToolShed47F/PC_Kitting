# PC_Kitting

PCキッティング用のPowerShellスクリプト集です。Excelのセットアップ手順を、手順ごとに1本ずつのスクリプトに置き換えています。
(もとは [GeneralTools](https://github.com/ToolShed47F/GeneralTools) の Kitting フォルダにあったものを、ここに移しました)
どれも実行するとすぐに設定を始めます(「〜しますか?」の確認は出ません)。名前やキー、今すぐ再起動するかなど、その場で決める必要があるものだけ聞いてきます。

| スクリプト | 内容 | 状態 |
|---|---|---|
| [Rename-KittingComputer.ps1](Rename-KittingComputer.ps1) | PC名を変更(ドメイン参加中のPCにも対応) | **検証済み**(ドメイン参加中のPCは未確認) |
| [New-KittingUsers.ps1](New-KittingUsers.ps1) | 管理者ユーザーと使用者ユーザーを作成 | **未検証** |
| [Remove-SetupUser.ps1](Remove-SetupUser.ps1) | 作業用ユーザー(設定ユーザー)とプロファイルを削除 | **未検証** |
| [Set-DefaultPdfAdobe.ps1](Set-DefaultPdfAdobe.ps1) | PDF を開く既定のアプリを Adobe Acrobat Reader にする | **未検証** |
| [Set-LidCloseNothing.ps1](Set-LidCloseNothing.ps1) | ノートPC用: ふたを閉じたときの動作を「何もしない」にする | **未検証** |
| [Set-NetworkPrivate.ps1](Set-NetworkPrivate.ps1) | 今つながっているネットワークをパブリックからプライベートにする | **検証済み** |
| [Set-EdgeStartupPages.ps1](Set-EdgeStartupPages.ps1) | [EdgeStartupUrls.txt](EdgeStartupUrls.txt) に書いたURLを Edge の起動時のページにする | **検証済み**(新しいユーザーで確認) |
| [Set-DisplayScale100.ps1](Set-DisplayScale100.ps1) | ディスプレイの拡大率を 100% にする | **未検証**(設定画面と同じ方法に作り直したので再確認が必要) |
| [Set-DisplayNeverOff.ps1](Set-DisplayNeverOff.ps1) | ノートPC用: 電源接続時もバッテリー駆動時も画面をオフにしない | **検証済み** |
| [Set-FirstLogonPrivacy.ps1](Set-FirstLogonPrivacy.ps1) | 初回ログオンのウィザードとアニメーションを出さず、プライバシーの各項目をオフにする | **未検証**(手作業と同じ形に作り直したので再確認が必要) |
| [Set-TaskbarSearchHidden.ps1](Set-TaskbarSearchHidden.ps1) | タスクバーの検索を非表示にする | **未検証** |
| [Set-StartMenuList.ps1](Set-StartMenuList.ps1) | スタートメニューの「すべて」を一覧表示にする | **検証済み**(新しいユーザーで確認) |
| [Install-AdobeReader.ps1](Install-AdobeReader.ps1) | Adobe Acrobat Reader をサイレントインストール | **検証済み** |
| [Set-BlankScreenSaver.ps1](Set-BlankScreenSaver.ps1) | スクリーンセーバーをブランク15分・ロックありにする | **検証済み** |
| [Set-TaskbarPins.ps1](Set-TaskbarPins.ps1) | タスクバーをエクスプローラーとEdgeだけにする(このあと初めてログオンするユーザー) | **未検証**(手作業と同じ形に作り直したので再確認が必要) |
| [Install-Office.ps1](Install-Office.ps1) | Office(64bit・日本語)をサイレントインストール | **未検証** |
| [Install-ESET.ps1](Install-ESET.ps1) | ESET Endpoint Security をサイレントインストールしてライセンス認証 | **未検証** |
| [Install-DocuWorks8.ps1](Install-DocuWorks8.ps1) | DocuWorks 8 をサイレントインストール | **未検証** |
| [Add-TrustedSites.ps1](Add-TrustedSites.ps1) | [TrustedSites.txt](TrustedSites.txt) に書いたサイトを信頼済みサイトに追加(https: のチェックは外す) | **検証済み** |
| [Add-Printers.ps1](Add-Printers.ps1) | [Printers.csv](Printers.csv) に書いたネットワークプリンター(富士フイルム / 富士ゼロックス)をまとめて追加 | **未検証** |
| [Set-PrintersMonochrome.ps1](Set-PrintersMonochrome.ps1) | DocuCentre / Apeos のプリンターを全部、既定を白黒にする | **未検証** |
| [Set-DefaultPrinterDocuWorks.ps1](Set-DefaultPrinterDocuWorks.ps1) | 通常使うプリンターを DocuWorks Printer にする | **未検証** |
| [Install-WindowsUpdates.ps1](Install-WindowsUpdates.ps1) | Windows Update をまとめて入れる | **一部検証**(「最新です」と出るところまで確認。更新が入るところは未確認) |
| [New-ScanFolder.ps1](New-ScanFolder.ps1) | スキャンの保存先 `C:\Users\ユーザー名\scan` を作り、Everyone フルコントロールで共有 | **未検証** |
| [Install-HPDrivers.ps1](Install-HPDrivers.ps1) | HPのPC: HP Image Assistant で足りないドライバーなどをまとめて入れる | **未検証** |
| [コワークストレージ(メモ)](#コワークストレージメモ) | スクリプトなし。インストール方法の調べたメモだけ | — |
| [Remove-Apps.ps1](Remove-Apps.ps1) | [RemoveApps.txt](RemoveApps.txt) に書いたアプリ(OneDrive など)をまとめてアンインストール | **検証済み** |

## 説明書の見かた

- ブラウザ: https://toolshed47f.github.io/PC_Kitting/
- PowerShell(文章だけ): `irm https://toolshed47f.github.io/PC_Kitting/readme.txt`
  - `readme.txt` はこの説明書(README.md)と同じ中身のテキスト版。README.md を直したら readme.txt も同じ内容にする

## 実行のしかた(共通)

### 1. GitHub から持ってくる

PowerShell で次の5行を流すと、ダウンロードフォルダの中の `Kitting` フォルダ(`C:\Users\ユーザー名\Downloads\Kitting`)に最新のスクリプトが入ります(GitHub へのログインは不要)。

```powershell
Invoke-WebRequest "https://github.com/ToolShed47F/PC_Kitting/archive/refs/heads/main.zip" -OutFile "$env:TEMP\kt.zip"
Remove-Item "$env:TEMP\kt" -Recurse -Force -ErrorAction SilentlyContinue
Expand-Archive "$env:TEMP\kt.zip" "$env:TEMP\kt" -Force
New-Item "$HOME\Downloads\Kitting" -ItemType Directory -Force | Out-Null
Copy-Item "$env:TEMP\kt\PC_Kitting-main\*" "$HOME\Downloads\Kitting" -Recurse -Force
```

- 1行目: リポジトリを ZIP で一時フォルダに落とす
- 2行目: 前に展開したものが残っていれば消す
- 3行目: ZIP を展開する
- 4行目: ダウンロードフォルダに `Kitting` フォルダが無ければ作る
- 5行目: 中身をその `Kitting` フォルダに上書きでコピーする(`$HOME` は今ログオンしているユーザーのフォルダ)
- スクリプトを直したあとは、もう一度この5行を流せば新しくなる。**`RemoveApps.txt` や `TrustedSites.txt` などの一覧ファイルも、リポジトリの中身で上書きされる**ので、自分で書き足した内容はリポジトリ側にも入れておく

### 2. スクリプトを動かせるようにする

PowerShellを **管理者として実行** で開いて、次の2行を流します。

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
Get-ChildItem "$HOME\Downloads\Kitting" -Recurse | Unblock-File
```

- 1行目: スクリプトの実行を許可する。開いているそのPowerShellの窓だけに効く(閉じれば元に戻る)
- 2行目: インターネットから落としたファイルに付く「ブロック」の印を外す(外さないと警告が出たり止まったりする)

### 3. 実行する

```powershell
cd "$HOME\Downloads\Kitting"
dir                       # ファイル名の一覧を見る
.\Rename-KittingComputer.ps1
```

- 先頭に `.\` を付ける。名前を途中まで打って Tab キーを押すと残りを補ってくれる
- 再起動は `Restart-Computer -Force`
- Windows PowerShell 5.1 用(PowerShell 7 ではユーザー作成のコマンドがそのままでは動かない)

---

## New-KittingUsers.ps1 — ユーザー作成

上から順に聞かれるので、答えていくだけです。

1. 管理者のユーザー名
2. 管理者のフルネーム(Enterだけなら「管理者」)
3. 管理者のパスワード(2回。一致しなければ聞き直し)
4. 使用者のユーザー名
5. 使用者のフルネーム(Enterだけなら空)
6. 使用者のパスワード(2回)
7. 内容を表示 → 作成

| ユーザー | グループ | パスワードの期限 |
|---|---|---|
| 管理者 | Administrators | 無期限 |
| 使用者 | Users(標準ユーザー) | Windowsの既定(42日) |

- ユーザー名に使えない記号、21文字以上、既にいる名前は、その場で聞き直す
- パスワードを空にすると「空のままでいいですか?」と確認してから、パスワードなしで作成する(検証用PC向け)
- 最後にローカルユーザーと Administrators グループの一覧を表示する

## Remove-SetupUser.ps1 — 作業用ユーザーの削除

**削除するユーザー以外**(New-KittingUsers.ps1 で作った管理者など)でログオンし直してから実行します。

1. ローカルユーザーの一覧が出る(Administrator や Guest などの組み込みユーザーは出ない)
2. 削除するユーザー名を入力(Enterだけで中止)
3. 削除するユーザーとプロファイルのフォルダを表示 → 削除

次の場合は削除しません。

- ログオン中のユーザー
- 組み込みユーザー
- 消すと使えるローカル管理者が誰もいなくなる場合

プロファイルだけ削除できなかったとき(サインアウトが残っている場合など)は、再起動してから次のコマンドで消します。

```powershell
Get-CimInstance Win32_UserProfile | Where-Object LocalPath -like "*設定ユーザー*" | Remove-CimInstance
```

## Install-AdobeReader.ps1 — Adobe Reader のインストール

インターネット接続が必要です。winget で PC全体(全ユーザー)に入れます。

1. 既に入っていれば何もせずに終了
2. インストール(画面は出ない。数分かかる)
3. 最後に入ったバージョンを表示

- winget が無いと言われたら、Microsoft Store で「アプリ インストーラー」を更新する

## Set-BlankScreenSaver.ps1 — 画面ロック(ブランク 15分)

スクリーンセーバーを「ブランク」、待ち時間15分、「再開時にログオン画面に戻る」にします。

スクリーンセーバーはユーザーごとの設定なので、次の2か所に書き込みます。

- 今ログオンしているユーザー
- 既定のユーザー(`C:\Users\Default`)… このあと **初めて** ログオンするユーザー全員に引き継がれる

**使用者ユーザーが初めてログオンする前に実行してください。** 一度ログオンしたユーザーには効かないので、その場合はそのユーザーでログオンして実行します。

| 値(`HKCU\Control Panel\Desktop`) | 設定 |
|---|---|
| SCRNSAVE.EXE | `C:\Windows\system32\scrnsave.scr`(ブランク) |
| ScreenSaveActive | 1 |
| ScreenSaveTimeOut | 900(秒 = 15分) |
| ScreenSaverIsSecure | 1(再開時にログオン画面に戻る) |

## Set-TaskbarPins.ps1 — タスクバー

このあと初めてログオンしたユーザーのタスクバーを、エクスプローラーとEdgeだけにします。手作業でピン留めを外したのと同じ状態で、使う人はあとから自由にピン留めを変えられます。

- タスクバーの内容を書いたXMLを、既定のユーザーの `C:\Users\Default\AppData\Local\Microsoft\Windows\Shell\LayoutModification.xml` として置く(前からあるファイルは `.bak` で残す)
- 管理用の設定(ポリシー)は使わない。前のバージョンで入れたポリシーが残っていれば消す
- 効くのは **このあと初めてログオンするユーザーだけ**。使用者ユーザーが初めてログオンする **前** に流す。既にログオンしたことのあるユーザーは手作業で外す
- 反映はそのユーザーの初回ログオン時

## Install-Office.ps1 — Office のインストール

Office展開ツールで、64ビット・日本語のOfficeを画面を出さずに入れます。インターネット接続が必要です。

### 準備(最初の1回)

1. Microsoftのサイトで「Office 展開ツール」をダウンロードして実行する
2. 展開された `setup.exe` を、このスクリプトと同じフォルダに置く

### 実行

1. ライセンスの種類を番号で選ぶ(Wordの「ファイル」→「アカウント」に製品名が出ている)

| 番号 | ライセンス | 製品ID |
|---|---|---|
| 1 | Microsoft 365 Apps for business / Business Standard / Premium | O365BusinessRetail |
| 2 | Microsoft 365 E3 / E5 など | O365ProPlusRetail |
| 3 | Office LTSC 2024(ボリュームライセンス) | ProPlus2024Volume |

2. 3 を選んだときだけ、プロダクトキーを聞かれる(KMSで認証するならEnterだけ)
3. 内容を表示 → インストール

- 設定ファイル `Office-configuration.xml` を同じフォルダに作ってから `setup.exe /configure` を実行する(プロダクトキーを入れたときは、終わったら消す)
- Teams と OneDrive は入れない
- 開いているOfficeは強制的に閉じる
- 設定ファイルの中身は [Office-configuration.sample.xml](Office-configuration.sample.xml) にコメント付きで置いてある。手で実行するなら `setup.exe /configure Office-configuration.sample.xml`

## Remove-Apps.ps1 — アプリのアンインストール

消すアプリを [RemoveApps.txt](RemoveApps.txt) に1行に1つ書いておき、まとめて消します。最初は `OneDrive` だけが有効で、よく消すストアアプリは `#` 付きで並べてあります(消したいものの `#` を外す)。

1. 一覧ファイルを読んで、「消すもの」と「見つからなかったもの」を表示
2. 消す

| 書き方 | 消し方 |
|---|---|
| `OneDrive` | 今のユーザーから消し、既定のユーザーの自動インストールも止める(これから作るユーザーに入らない) |
| ストアアプリのパッケージ名(例: `Microsoft.BingNews`、`*` 可) | 全ユーザーから消し、新しいユーザーにも入らないようにする |
| winget のID(例: `Adobe.Acrobat.Reader.64-bit`) | `winget uninstall` で消す |

部署ごとに消すものが違う場合は、一覧ファイルを分けて指定できます。

```powershell
.\Remove-Apps.ps1 -ListPath .\RemoveApps_営業部.txt
```

### 名前の調べ方

```powershell
# ストアアプリ(パッケージ名は Name の列)
Get-AppxPackage -AllUsers | Sort-Object Name | Select-Object Name

# それ以外のアプリ(winget のIDは ID の列)
winget list
```

- OneDrive は、ユーザー作成(New-KittingUsers.ps1)の **後**、使用者ユーザーが初めてログオンする **前** に流すと、使用者に入らない

## Install-DocuWorks8.ps1 — DocuWorks 8 のインストール

DocuWorks の「インストールのカスタマイズ」の仕組み(Setup.exe と同じフォルダに `dw.ini` を置くと、その内容でインストールする)を使います。

1. Setup.exe のあるフォルダを入力(共有フォルダでもよい。`-SourcePath` で先に指定も可)
2. シリアル番号、使用者名、会社名を入力(シリアル番号を空にするとトライアル版になる)
3. 内容を表示 → インストール
4. 終わったら、入ったバージョンを表示

- 媒体を `C:\ProgramData\Kitting\DocuWorks8_setup` にコピーしてから `dw.ini` を書くので、元の媒体は書き換えない。終わったらコピーは消す(シリアル番号を残さない)
- ライセンス認証は手で行う(スタート →「ライセンス管理画面」)。認証できるのは **8.0.13 以降** なので、媒体が古い場合は新しい版を用意する

書き込む `dw.ini`(Unicodeで保存する決まり):

```ini
[Install]
SilentInstall=Y

[Language]
LID=1041

[UserInfo]
SerialNumber=DW23-A2xxx-xxxx-xxxx
Owner=使用者名
Organization=会社名
```

参考: [DocuWorks ヘルプ「インストールのカスタマイズ」(9.1)](https://opencds-fb.fujifilm.com/gen/docuworks_aux/v91/help/vie/setup/8_01_01.html)、[DocuWorks 8 ライセンス認証の手順](https://www.fujifilm.com/fb/ja/support/software/document-management/docuworks/info/dw8/002)

## Add-TrustedSites.ps1 — 信頼済みサイトの追加

インターネットオプション →「セキュリティ」→「信頼済みサイト」→「サイト」で登録するのと同じことをします。**先に**「このゾーンのサイトにはすべてサーバーの確認 (https:) を必要とする」のチェックを外してから追加します(画面の手順と同じ順番。チェックが付いたままだと about: や http: のサイトを追加できないため)。信頼済みサイトのセキュリティレベルも **中高** にします。

追加するサイトは [TrustedSites.txt](TrustedSites.txt) に1行に1つ書いておきます。

| 書き方 | 意味 |
|---|---|
| `https://www.example.co.jp` | https のときだけ |
| `http://intra.example.local` | http のときだけ |
| `www.example.co.jp` | http も https も |
| `*.example.com` | example.com の下のサイト全部 |
| `192.168.1.10` | IPアドレス |
| `about:blank` | about: で始まるもの(`Domains\blank` に `about` という名前で入る) |

1. 追加するサイトを表示
2. 追加

信頼済みサイトはユーザーごとの設定なので、スクリーンセーバーと同じく「今のユーザー」と「既定のユーザー」の2か所に書きます。**使用者ユーザーが初めてログオンする前に実行してください。**

| 書き込み先(`HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings` の下) | 内容 |
|---|---|
| `ZoneMap\Domains\ドメイン\サブドメイン` | 値の名前 `http` / `https` / `*`、データ 2(信頼済みサイト) |
| `ZoneMap\Ranges\RangeN` | IPアドレスのとき。`:Range` にIP |
| `Zones\2` の `Flags` | 4 のビットを消す(https: のチェックを外す) |
| `Zones\2` の `CurrentLevel` ほか | セキュリティレベルを **中高**(0x11500)にする。画面のスライダーと同じく、`HKLM\...\Internet Settings\TemplatePolicies\MedHigh` の値を全部写す |

レベルを変えたいときは、スクリプトの先頭の `$LEVEL_VALUE` と `$LEVEL_TEMPLATE` を書き換えます(高 = 0x12000 / High、中 = 0x11000 / Medium など)。

## Rename-KittingComputer.ps1 — PC名の変更

1. 今のPC名と、ドメインに参加しているかを表示
2. 新しいPC名を入力(次のときはその場で聞き直す)
   - 16文字以上(NetBIOS名が先頭15文字で切られて、名前が2つにずれるため)
   - 英数字とハイフン以外の文字、数字だけ、先頭か最後がハイフン
   - 今のPC名と同じ
3. 変更
   - ドメイン参加中のPCは、ドメイン管理者のユーザー名(`ドメイン名\ユーザー名`)とパスワードを聞く。AD上のコンピューター名も変わる
4. 「今すぐ再起動しますか? (Y/N)」… 再起動するまで新しい名前にはならない

- ドメイン参加中のPCで名前を変えたあと、ローカルユーザーでサインインするときは `.\kanri` や `新しいPC名\kanri` と入力する

## Set-DisplayNeverOff.ps1 — 画面をオフにしない(ノートPC用)

設定 →「システム」→「電源とバッテリー」→「画面とスリープ」の「電源接続時に画面をオフにする」「バッテリー駆動時に画面をオフにする」を両方「なし」にします。

1. 今の電源プランと、今の設定(何分でオフになるか)を表示
2. 設定
3. 設定後の値を表示

- 今使っている電源プランに設定する(PC全体に効く。ユーザーごとではない)
- スリープの設定は変えない
- 手でやるなら次の2行

```powershell
powercfg /change monitor-timeout-ac 0   # 電源接続時
powercfg /change monitor-timeout-dc 0   # バッテリー駆動時
```

## Set-NetworkPrivate.ps1 — ネットワークをプライベートにする

設定 →「ネットワークとインターネット」→ 接続のプロパティ →「ネットワーク プロファイルの種類」を「プライベート ネットワーク」にするのと同じです。

1. 今つながっているネットワークと種類(パブリック / プライベート / ドメイン)を表示
2. パブリックのものだけを「プライベートにするもの」として表示
3. 変更し、変更後の一覧を表示

- 変わるのは **今つながっているネットワークだけ**。あとで初めてつなぐWi-Fiなどは、つないでからもう一度流す
- ドメインに参加していて「ドメイン」になっているものは変えない(変えられない)
- 手でやるなら

```powershell
Get-NetConnectionProfile
Set-NetConnectionProfile -InterfaceAlias "イーサネット" -NetworkCategory Private
```

## Add-Printers.ps1 — プリンターの追加(富士フイルム / 富士ゼロックス)

### 準備

1. 富士フイルムBIのサイトから、機種に合うドライバーをダウンロードして展開する(`.inf` のあるフォルダができる)
2. [Printers.csv](Printers.csv) に1行に1台書く(Excelでもメモ帳でもよい)

| 列 | 内容 |
|---|---|
| 表示名 | プリンターの名前(例: `複合機 1F`) |
| IPアドレス | プリンターのIPアドレス |
| INFのパス | 展開したドライバーの `.inf` |
| ドライバー名 | 空にすると、INFの中の機種一覧から番号で選べる |

### 実行

1. ドライバー名が空の行は、機種の一覧が出るので番号で選ぶ
2. 追加する内容を表示 → 追加
3. 1台ごとに、ドライバー → ポート → プリンターの順に作る。既にあるものは作らずにそのまま使う。ポートは画面で追加したときと同じく、名前がIPアドレスそのまま(例: `192.168.1.50`)、RAW 9100、SNMP 有効

- プリンターはPC全体に追加されるので、どのユーザーでも使える
- 富士フイルムと富士ゼロックスでドライバーが別なら、行ごとに別のINFを書けばよい

## Set-PrintersMonochrome.ps1 — DocuCentre / Apeos を白黒に

プリンターの名前かドライバー名に `DocuCentre` か `Apeos`(ApeosPort など)が入っているものを全部探して、印刷の既定値を白黒にします。

1. 対象のプリンターと、今の既定(カラー / 白黒)を表示
2. 設定
3. 設定後にもう一度読み直して、白黒になったかを確かめる

- プリンター自体の既定値を変えるので、PC全体(全ユーザー)に効く
- プリンターを追加したあとに流す
- ドライバーによっては効かないことがある。そのときは「プリンターのプロパティ」→「詳細設定」→「既定値」で白黒にする

## Set-DefaultPrinterDocuWorks.ps1 — 通常使うプリンターを DocuWorks に

1. 名前に `DocuWorks` が入ったプリンターを探す(見つからないときや2つ以上あるときは、一覧から番号で選ぶ)
2. 設定

通常使うプリンターはユーザーごとの設定なので、次のようにします。

| 対象 | やること |
|---|---|
| 今のユーザー | すぐに DocuWorks Printer を通常使うプリンターにする |
| このあと初めてログオンするユーザー | 既定のユーザーに「初回ログオン時に1回だけ DocuWorks Printer を既定にする」コマンドを仕込む(RunOnce) |
| 両方 | 「Windows で通常使うプリンターを管理する」をオフにする(オンだと最後に使ったプリンターに勝手に変わる) |

- DocuWorks を入れたあと、使用者ユーザーが初めてログオンする **前** に流す

## Install-WindowsUpdates.ps1 — Windows Update

設定の「Windows Update」で「更新プログラムのチェック」→「すべてインストール」するのと同じです。Windowsに最初から入っている仕組みを使うので、追加のモジュールは要りません。

1. 入っていない更新プログラムを探して、名前とサイズの一覧を出す
2. 入れる
3. 1件ずつの結果(成功 / 失敗)を表示
4. 再起動が必要なら「今すぐ再起動しますか? (Y/N)」

- 再起動のあとにまた更新が出てくることがあるので、「最新です」と出るまで繰り返し流す
- 手作業の「すべてインストール」と同じ範囲。「オプションの更新プログラム」(自分で選んで入れるもの)は入れない

## Set-EdgeStartupPages.ps1 — Edge の起動時のページ

Edge の設定「Microsoft Edge の起動時」→「これらのページを開く」にURLを入れるのと同じ状態にします。固定はしないので、使う人はあとから設定画面で変更できます。

開くURLは [EdgeStartupUrls.txt](EdgeStartupUrls.txt) に1行に1つ、開く順に書いておきます(`https://` は省略してもよい)。

1. 一覧ファイルのURLを表示
2. 設定

- Edge の初期設定ファイル(`C:\Program Files (x86)\Microsoft\Edge\Application\initial_preferences`)にURLを書く。PC全体に1つのファイル
- 効くのは、そのユーザーが **初めて** Edge を開いたとき。**使用者ユーザーが Edge を開く前に** 流す
- 既に Edge を開いたことがあるユーザーには効かないので、そのユーザーは画面から設定する
- 自分で開いていなくても、サインインしたときに Edge が裏で自動起動して設定が作られていることがある。スクリプトを流した管理者ユーザーにはまず効かない(確認済み)。使用者ユーザーは、初めてログオンする前に流せば効く
- 流すたびに一覧ファイルの内容で入れ直しになる(前に登録したURLは消える)
- 部署ごとに違うなら、一覧ファイルを分けて `-ListPath` で指定する

## Set-DisplayScale100.ps1 — ディスプレイの拡大率を 100% に

設定 →「システム」→「ディスプレイ」→「拡大縮小」で 100% を選ぶのと同じです。設定画面と同じ Windows の仕組みで、つながっているディスプレイを1台ずつ 100% にします。

1. ディスプレイごとに「125% → 100%」のように結果を表示(今のユーザーはその場で反映)
2. 今のユーザーのディスプレイごとの設定を、既定のユーザーに写す(このあと初めてログオンするユーザーも 100% になる)
3. 前のバージョンで入れた「カスタム スケーリング」が残っていれば外し、「今すぐサインアウトして反映しますか? (Y/N)」を聞く

- 設定画面の「拡大縮小」には、ふつうに「100%」と出る
- 使用者ユーザーが初めてログオンする **前** に、使うディスプレイをつないだ状態で流す(ディスプレイごとの設定なので、あとからつないだ別のディスプレイには効かない)

## New-ScanFolder.ps1 — スキャンの保存先フォルダ

複合機のスキャンの保存先として、ユーザーフォルダ直下に `scan` を作って共有します。

共有の設定は、フォルダを右クリック →「プロパティ」→「共有」→「詳細な共有」→「このフォルダーを共有する」にチェック →「アクセス許可」→ Everyone の「フルコントロール」にチェック → OK、と同じです。

1. ユーザーフォルダのあるユーザーの一覧から、番号で選ぶ
2. 作るフォルダ・共有名・アクセス許可を表示 → 設定
3. 最後に共有の状態を表示

| 項目 | 設定 |
|---|---|
| フォルダ | `C:\Users\ユーザー名\scan` |
| 共有名 | `scan`(`\\PC名\scan`) |
| 共有のアクセス許可 | Everyone フルコントロール |

- **使用者ユーザーで一度ログオンしてから** 流す。ユーザーフォルダができる前に `C:\Users\ユーザー名` を作ってしまうと、あとでログオンしたとき `ユーザー名.PC名` のような別のフォルダができてしまうため(一覧にいないユーザーは選べないようにしてある)
- 共有名 `scan` が別のフォルダで使われていたら止まる
- ネットワークはプライベートにしておく(Set-NetworkPrivate.ps1)

## Install-ESET.ps1 — ESET Endpoint Security のインストール

### 準備

- ESET のサイトから ESET Endpoint Security の 64bit 版 MSI(`ees_nt64.msi`)をダウンロードして、このスクリプトと同じフォルダに置く(別の場所なら実行時に聞かれる)
- ほかのウイルス対策ソフト(Windows セキュリティ以外)が入っていれば、先にアンインストールしておく

### 実行

1. 既に入っていれば何もせずに終了
2. ライセンスキー(`XXXX-XXXX-XXXX-XXXX-XXXX`)を入力。Enterだけなら認証はあとで画面から行う
3. 画面を出さずに日本語でインストール
4. 再起動が必要なら「今すぐ再起動しますか? (Y/N)」

手で実行するなら:

```powershell
msiexec /i ees_nt64.msi /qn PRODUCT_LANG=1041 PRODUCT_LANG_CODE=ja-jp REBOOT_WHEN_NEEDED=0 ACTIVATION_DATA=key:XXXX-XXXX-XXXX-XXXX-XXXX
```

- 認証にはインターネット接続が必要
- インストールのログ(`C:\ProgramData\Kitting\eset_install.log`)は、うまくいったら消す(ライセンスキーが書かれることがあるため)。失敗したときだけ残る

参考: [ESET Endpoint Security ヘルプ「コマンドラインインストール」](https://help.eset.com/ees/13/en-US/installation_command_line.html)

## Install-HPDrivers.ps1 — HP のドライバーなどをまとめて入れる

HP Support Assistant の「更新を確認して、まとめてダウンロードしてインストール」と同じことを、HP公式の **HP Image Assistant** で画面なしで行います。HP製のPCでだけ使えます。

### 準備(最初の1回)

1. HPのサイトから「HP Image Assistant」をダウンロードする
2. ダブルクリックして、展開先をこのスクリプトと同じフォルダの `HPIA` フォルダにする(`HPIA\HPImageAssistant.exe` ができる)

### 実行

1. メーカーと機種を表示(HP製でなければ止まる)
2. 何を入れるかを番号で選ぶ

| 番号 | 入れるもの |
|---|---|
| 1 | ドライバーだけ |
| 2 | ドライバーと HP のソフト(HP Support Assistant などの更新も含む) |
| 3 | BIOS も含めて全部(BitLocker を使っているPCは注意) |

3. 足りないものを調べてダウンロードしてインストール(数十分かかることがある)
4. 結果を表示。再起動が必要なら「今すぐ再起動しますか? (Y/N)」

手で実行するなら:

```powershell
HPImageAssistant.exe /Operation:Analyze /Category:Drivers /Selection:All /Action:Install /Silent /AutoCleanup /ReportFolder:C:\ProgramData\Kitting\HPIA\Report /SoftpaqDownloadFolder:C:\ProgramData\Kitting\HPIA\Download
```

- 自動で入れられないもの(結果 3011)は飛ばされる。それだけは HP Support Assistant の画面から入れる
- くわしい結果は `C:\ProgramData\Kitting\HPIA\Report` に出る

参考: [HP Image Assistant ユーザーガイド](https://ftp.ext.hp.com/pub/caps-softpaq/cmit/whitepapers/HPIAUserGuide.pdf)

## Set-DefaultPdfAdobe.ps1 — PDF の既定のアプリを Adobe に

設定 →「アプリ」→「既定のアプリ」で `.pdf` を Adobe Acrobat Reader にするのと同じです。

1. Adobe が入っているか確認(入っていなければ止まる)
2. 設定

- Windows の決まりで、既定のアプリはスクリプトから今のユーザーに直接は変えられない。そのため Microsoft 公式の方法(DISM の既定のアプリの関連付け)を使う
- 今の関連付けを書き出して `.pdf` だけ Adobe に書き換え、読み込ませる(ほかの関連付けはそのまま)
- 効くのは **このあと初めてログオンするユーザー**。Adobe を入れたあと、使用者ユーザーが初めてログオンする **前** に流す
- 今のユーザーやログオン済みのユーザーは、画面から設定する

## Set-LidCloseNothing.ps1 — ふたを閉じたときの動作(ノートPC用)

コントロールパネル →「電源オプション」→「カバーを閉じたときの動作の選択」で、「カバーを閉じたときの動作」をバッテリ駆動・電源に接続の両方とも「何もしない」にするのと同じです。

1. 今の設定(電源接続時 / バッテリー駆動時)を表示
2. 設定し、設定後の値を表示

- 今使っている電源プランに設定する(PC全体に効く)
- 手でやるなら

```powershell
powercfg /setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0   # 電源接続時
powercfg /setdcvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0   # バッテリー駆動時
powercfg /setactive SCHEME_CURRENT
```

## Set-FirstLogonPrivacy.ps1 — 初回ログオンのウィザードとプライバシー設定

使用者ユーザーが初めてログオンしたときの「プライバシー設定を選んでください」の画面と「こんにちは」のアニメーションを出さず、その画面の項目を全部オフにした状態にします。

各項目は **設定画面でオフにしたときと同じ場所** に書くので、手作業でウィザードの項目をオフにしたのと同じ状態になります。設定画面に「組織によって管理されています」は出ず、使う人があとから変えられます。

| 項目 | 設定 | 範囲 |
|---|---|---|
| プライバシー設定ウィザード | 出さない | PC全体 |
| 「こんにちは」アニメーション | 出さない | PC全体 |
| 位置情報 | オフ | PC全体 |
| デバイスの検索 | オフ | PC全体 |
| 診断データ | 必須のみ | PC全体 |
| 手書き入力とタイピングの改善 | オフ | ユーザーごと(今のユーザーと既定のユーザー) |
| 広告ID | オフ | ユーザーごと(今のユーザーと既定のユーザー) |
| エクスペリエンスの調整 | オフ | ユーザーごと(今のユーザーと既定のユーザー) |

- 前のバージョンで入れた管理用の設定(ポリシー)が残っていれば消す
- 使用者ユーザーが初めてログオンする **前** に流す
- 確認: 設定 →「プライバシーとセキュリティ」で各項目がオフになっていて、「組織によって管理されています」が出ていなければOK

## Set-TaskbarSearchHidden.ps1 — タスクバーの検索を非表示

タスクバーを右クリック →「タスクバーの設定」→「検索」を「非表示」にするのと同じです。固定はしないので、使う人はあとから戻せます。

- ユーザーごとの設定なので、今のユーザーと既定のユーザーの2か所に書く。使用者ユーザーが初めてログオンする **前** に流す
- 今のユーザーは、エクスプローラーを再起動してすぐ反映(タスクバーが一瞬消えて戻る)
- 値は `HKCU\Software\Microsoft\Windows\CurrentVersion\Search` の `SearchboxTaskbarMode`(0 = 非表示 / 1 = アイコンのみ / 2 = 検索ボックス / 3 = アイコンとラベル)

## Set-StartMenuList.ps1 — スタートメニューの一覧表示

スタート →「すべて」の表示を「一覧」にします。元の [Setup/StartMenu](https://github.com/ToolShed47F/GeneralTools/tree/main/Setup/StartMenu) をKitting用にしたものです。

1. 設定
2. 今のユーザーは、スタートメニューを再起動してすぐ反映

- ユーザーごとの設定なので、今のユーザーと既定のユーザーの2か所に書く。使用者ユーザーが初めてログオンする **前** に流す

## コワークストレージ(メモ)

スクリプトはまだ無い。調べた内容のメモだけ。

- NTT東日本のコワークストレージは、公式のマニュアルでは次の手順になっている
  1. Webにログインする
  2. 【ツール】→【アプリケーション】から、OSのビット数に合うパッケージをダウンロードする
  3. インストーラーをダブルクリックして起動する
- サイレントインストール用のコマンドは、公式には出ていない
- インストーラーが MSI なら `msiexec /i ファイル名.msi /qn`、exe なら `/S` や `/quiet` のような一般的なオプションが効くことがある。ファイルを手に入れたら試してみる
