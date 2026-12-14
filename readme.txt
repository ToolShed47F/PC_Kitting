============================================================
PC_Kitting
============================================================

PCキッティング用のPowerShellスクリプト集です。Excelのセットアップ手順を、手順ごとに1本ずつのスクリプトに置き換えています。
(もとは GeneralTools (https://github.com/ToolShed47F/GeneralTools) の Kitting フォルダにあったものを、ここに移しました)
どれも実行するとすぐに設定を始めます(「〜しますか?」の確認は出ません)。名前やキー、今すぐ再起動するかなど、その場で決める必要があるものだけ聞いてきます。

  ・Rename-KittingComputer.ps1
      内容: PC名を変更(ドメイン参加中のPCにも対応)
      状態: 検証済み(ドメイン参加中のPCは未確認)
  ・New-KittingUsers.ps1
      内容: 管理者ユーザーと使用者ユーザーを作成
      状態: 未検証
  ・Remove-SetupUser.ps1
      内容: 作業用ユーザー(設定ユーザー)とプロファイルを削除
      状態: 未検証
  ・Set-DefaultPdfAdobe.ps1
      内容: PDF を開く既定のアプリを Adobe Acrobat Reader にする
      状態: 未検証
  ・Set-LidCloseNothing.ps1
      内容: ノートPC用: ふたを閉じたときの動作を「何もしない」にする
      状態: 未検証
  ・Set-NetworkPrivate.ps1
      内容: 今つながっているネットワークをパブリックからプライベートにする
      状態: 検証済み
  ・Set-EdgeStartupPages.ps1
      内容: EdgeStartupUrls.txt に書いたURLを Edge の起動時のページにする
      状態: 検証済み(新しいユーザーで確認)
  ・Set-DisplayScale100.ps1
      内容: ディスプレイの拡大率を 100% にする
      状態: 未検証(設定画面と同じ方法に作り直したので再確認が必要)
  ・Set-DisplayNeverOff.ps1
      内容: ノートPC用: 電源接続時もバッテリー駆動時も画面をオフにしない
      状態: 検証済み
  ・Set-FirstLogonPrivacy.ps1
      内容: 初回ログオンのウィザードとアニメーションを出さず、プライバシーの各項目をオフにする
      状態: 未検証(手作業と同じ形に作り直したので再確認が必要)
  ・Set-TaskbarSearchHidden.ps1
      内容: タスクバーの検索を非表示にする
      状態: 未検証
  ・Set-StartMenuList.ps1
      内容: スタートメニューの「すべて」を一覧表示にする
      状態: 検証済み(新しいユーザーで確認)
  ・Install-AdobeReader.ps1
      内容: Adobe Acrobat Reader をサイレントインストール
      状態: 検証済み
  ・Set-BlankScreenSaver.ps1
      内容: スクリーンセーバーをブランク15分・ロックありにする
      状態: 検証済み
  ・Set-TaskbarPins.ps1
      内容: タスクバーをエクスプローラーとEdgeだけにする(このあと初めてログオンするユーザー)
      状態: 未検証(手作業と同じ形に作り直したので再確認が必要)
  ・Install-Office.ps1
      内容: Office(64bit・日本語)をサイレントインストール
      状態: 未検証
  ・Install-ESET.ps1
      内容: ESET Endpoint Security をサイレントインストールしてライセンス認証
      状態: 未検証
  ・Install-DocuWorks8.ps1
      内容: DocuWorks 8 をサイレントインストール
      状態: 未検証
  ・Add-TrustedSites.ps1
      内容: TrustedSites.txt に書いたサイトを信頼済みサイトに追加(https: のチェックは外す)
      状態: 検証済み
  ・Add-Printers.ps1
      内容: Printers.csv に書いたネットワークプリンター(富士フイルム / 富士ゼロックス)をまとめて追加
      状態: 未検証
  ・Set-PrintersMonochrome.ps1
      内容: DocuCentre / Apeos のプリンターを全部、既定を白黒にする
      状態: 未検証
  ・Set-DefaultPrinterDocuWorks.ps1
      内容: 通常使うプリンターを DocuWorks Printer にする
      状態: 未検証
  ・Install-WindowsUpdates.ps1
      内容: Windows Update をまとめて入れる
      状態: 一部検証(「最新です」と出るところまで確認。更新が入るところは未確認)
  ・New-ScanFolder.ps1
      内容: スキャンの保存先 C:\Users\ユーザー名\scan を作り、Everyone フルコントロールで共有
      状態: 未検証
  ・Install-HPDrivers.ps1
      内容: HPのPC: HP Image Assistant で足りないドライバーなどをまとめて入れる
      状態: 未検証
  ・コワークストレージ(メモ)
      内容: スクリプトなし。インストール方法の調べたメモだけ
      状態: —
  ・Remove-Apps.ps1
      内容: RemoveApps.txt に書いたアプリ(OneDrive など)をまとめてアンインストール
      状態: 検証済み

============================================================
【説明書の見かた】
============================================================

・ブラウザ: https://toolshed47f.github.io/PC_Kitting/
・PowerShell(文章だけ): irm https://toolshed47f.github.io/PC_Kitting/readme.txt
  ・readme.txt はこの説明書(README.md)から記号を外したテキスト版。README.md を直したら readme.txt も作り直す

============================================================
【実行のしかた(共通)】
============================================================

■ 1. GitHub から持ってくる

PowerShell で次の7行を流すと、ダウンロードフォルダの中の Kitting フォルダ(C:\Users\ユーザー名\Downloads\Kitting)に最新のスクリプトが入ります(GitHub へのログインは不要)。

    Invoke-WebRequest "https://github.com/ToolShed47F/PC_Kitting/archive/refs/heads/main.zip" -OutFile "$env:TEMP\kt.zip"
    Remove-Item "$env:TEMP\kt" -Recurse -Force -ErrorAction SilentlyContinue
    Expand-Archive "$env:TEMP\kt.zip" "$env:TEMP\kt" -Force
    New-Item "$HOME\Downloads\Kitting" -ItemType Directory -Force | Out-Null
    Copy-Item "$env:TEMP\kt\PC_Kitting-main\*" "$HOME\Downloads\Kitting" -Recurse -Force
    Remove-Item "$env:TEMP\kt" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "$env:TEMP\kt.zip" -Force -ErrorAction SilentlyContinue

・1行目: リポジトリを ZIP で一時フォルダに落とす
・2行目: 前に展開したものが残っていれば消す
・3行目: ZIP を展開する
・4行目: ダウンロードフォルダに Kitting フォルダが無ければ作る
・5行目: 中身をその Kitting フォルダに上書きでコピーする($HOME は今ログオンしているユーザーのフォルダ)
・6〜7行目: 一時フォルダに残った展開フォルダと ZIP を消す(一時フォルダの中身は Windows が自動ですぐ消すわけではないため)
・スクリプトを直したあとは、もう一度この7行を流せば新しくなる。RemoveApps.txt や TrustedSites.txt などの一覧ファイルも、リポジトリの中身で上書きされるので、自分で書き足した内容はリポジトリ側にも入れておく

■ 2. スクリプトを動かせるようにする

PowerShellを 管理者として実行 で開いて、次の2行を流します。

    Set-ExecutionPolicy -Scope Process Bypass -Force
    Get-ChildItem "$HOME\Downloads\Kitting" -Recurse | Unblock-File

・1行目: スクリプトの実行を許可する。開いているそのPowerShellの窓だけに効く(閉じれば元に戻る)
・2行目: インターネットから落としたファイルに付く「ブロック」の印を外す(外さないと警告が出たり止まったりする)

■ 3. 実行する

    cd "$HOME\Downloads\Kitting"
    dir                       # ファイル名の一覧を見る
    .\Rename-KittingComputer.ps1

・先頭に .\ を付ける。名前を途中まで打って Tab キーを押すと残りを補ってくれる
・再起動は Restart-Computer -Force
・Windows PowerShell 5.1 用(PowerShell 7 ではユーザー作成のコマンドがそのままでは動かない)

============================================================
【New-KittingUsers.ps1 — ユーザー作成】
============================================================

上から順に聞かれるので、答えていくだけです。

1. 管理者のユーザー名
2. 管理者のフルネーム(Enterだけなら「管理者」)
3. 管理者のパスワード(2回。一致しなければ聞き直し)
4. 使用者のユーザー名
5. 使用者のフルネーム(Enterだけなら空)
6. 使用者のパスワード(2回)
7. 内容を表示 → 作成

  ・管理者
      グループ: Administrators
      パスワードの期限: 無期限
  ・使用者
      グループ: Users(標準ユーザー)
      パスワードの期限: Windowsの既定(42日)

・ユーザー名に使えない記号、21文字以上、既にいる名前は、その場で聞き直す
・パスワードを空にすると「空のままでいいですか?」と確認してから、パスワードなしで作成する(検証用PC向け)
・最後にローカルユーザーと Administrators グループの一覧を表示する

============================================================
【Remove-SetupUser.ps1 — 作業用ユーザーの削除】
============================================================

削除するユーザー以外(New-KittingUsers.ps1 で作った管理者など)でログオンし直してから実行します。

1. ローカルユーザーの一覧が出る(Administrator や Guest などの組み込みユーザーは出ない)
2. 削除するユーザー名を入力(Enterだけで中止)
3. 削除するユーザーとプロファイルのフォルダを表示 → 削除

次の場合は削除しません。

・ログオン中のユーザー
・組み込みユーザー
・消すと使えるローカル管理者が誰もいなくなる場合

プロファイルだけ削除できなかったとき(サインアウトが残っている場合など)は、再起動してから次のコマンドで消します。

    Get-CimInstance Win32_UserProfile | Where-Object LocalPath -like "*設定ユーザー*" | Remove-CimInstance

============================================================
【Install-AdobeReader.ps1 — Adobe Reader のインストール】
============================================================

インターネット接続が必要です。winget で PC全体(全ユーザー)に入れます。

1. 既に入っていれば何もせずに終了
2. インストール(画面は出ない。数分かかる)
3. 最後に入ったバージョンを表示

・winget が無いと言われたら、Microsoft Store で「アプリ インストーラー」を更新する

============================================================
【Set-BlankScreenSaver.ps1 — 画面ロック(ブランク 15分)】
============================================================

スクリーンセーバーを「ブランク」、待ち時間15分、「再開時にログオン画面に戻る」にします。

スクリーンセーバーはユーザーごとの設定なので、次の2か所に書き込みます。

・今ログオンしているユーザー
・既定のユーザー(C:\Users\Default)… このあと 初めて ログオンするユーザー全員に引き継がれる

使用者ユーザーが初めてログオンする前に実行してください。 一度ログオンしたユーザーには効かないので、その場合はそのユーザーでログオンして実行します。

  ・SCRNSAVE.EXE
      設定: C:\Windows\system32\scrnsave.scr(ブランク)
  ・ScreenSaveActive
      設定: 1
  ・ScreenSaveTimeOut
      設定: 900(秒 = 15分)
  ・ScreenSaverIsSecure
      設定: 1(再開時にログオン画面に戻る)

============================================================
【Set-TaskbarPins.ps1 — タスクバー】
============================================================

このあと初めてログオンしたユーザーのタスクバーを、エクスプローラーとEdgeだけにします。手作業でピン留めを外したのと同じ状態で、使う人はあとから自由にピン留めを変えられます。

・タスクバーの内容を書いたXMLを、既定のユーザーの C:\Users\Default\AppData\Local\Microsoft\Windows\Shell\LayoutModification.xml として置く(前からあるファイルは .bak で残す)
・管理用の設定(ポリシー)は使わない。前のバージョンで入れたポリシーが残っていれば消す
・効くのは このあと初めてログオンするユーザーだけ。使用者ユーザーが初めてログオンする 前 に流す。既にログオンしたことのあるユーザーは手作業で外す
・反映はそのユーザーの初回ログオン時

============================================================
【Install-Office.ps1 — Office のインストール】
============================================================

Office展開ツールで、64ビット・日本語のOfficeを画面を出さずに入れます。インターネット接続が必要です。

■ 準備(最初の1回)

1. Microsoftのサイトで「Office 展開ツール」をダウンロードして実行する
2. 展開された setup.exe を、このスクリプトと同じフォルダに置く

■ 実行

1. ライセンスの種類を番号で選ぶ(Wordの「ファイル」→「アカウント」に製品名が出ている)

  ・1
      ライセンス: Microsoft 365 Apps for business / Business Standard / Premium
      製品ID: O365BusinessRetail
  ・2
      ライセンス: Microsoft 365 E3 / E5 など
      製品ID: O365ProPlusRetail
  ・3
      ライセンス: Office LTSC 2024(ボリュームライセンス)
      製品ID: ProPlus2024Volume

2. 3 を選んだときだけ、プロダクトキーを聞かれる(KMSで認証するならEnterだけ)
3. 内容を表示 → インストール

・設定ファイル Office-configuration.xml を同じフォルダに作ってから setup.exe /configure を実行する(プロダクトキーを入れたときは、終わったら消す)
・Teams と OneDrive は入れない
・開いているOfficeは強制的に閉じる
・設定ファイルの中身は Office-configuration.sample.xml にコメント付きで置いてある。手で実行するなら setup.exe /configure Office-configuration.sample.xml

============================================================
【Remove-Apps.ps1 — アプリのアンインストール】
============================================================

消すアプリを RemoveApps.txt に1行に1つ書いておき、まとめて消します。最初は OneDrive だけが有効で、よく消すストアアプリは # 付きで並べてあります(消したいものの # を外す)。

1. 一覧ファイルを読んで、「消すもの」と「見つからなかったもの」を表示
2. 消す

  ・OneDrive
      消し方: 今のユーザーから消し、既定のユーザーの自動インストールも止める(これから作るユーザーに入らない)
  ・ストアアプリのパッケージ名(例: Microsoft.BingNews、* 可)
      消し方: 全ユーザーから消し、新しいユーザーにも入らないようにする
  ・winget のID(例: Adobe.Acrobat.Reader.64-bit)
      消し方: winget uninstall で消す

部署ごとに消すものが違う場合は、一覧ファイルを分けて指定できます。

    .\Remove-Apps.ps1 -ListPath .\RemoveApps_営業部.txt

■ 名前の調べ方

    # ストアアプリ(パッケージ名は Name の列)
    Get-AppxPackage -AllUsers | Sort-Object Name | Select-Object Name

    # それ以外のアプリ(winget のIDは ID の列)
    winget list

・OneDrive は、ユーザー作成(New-KittingUsers.ps1)の 後、使用者ユーザーが初めてログオンする 前 に流すと、使用者に入らない

============================================================
【Install-DocuWorks8.ps1 — DocuWorks 8 のインストール】
============================================================

DocuWorks の「インストールのカスタマイズ」の仕組み(Setup.exe と同じフォルダに dw.ini を置くと、その内容でインストールする)を使います。

1. Setup.exe のあるフォルダを入力(共有フォルダでもよい。-SourcePath で先に指定も可)
2. シリアル番号、使用者名、会社名を入力(シリアル番号を空にするとトライアル版になる)
3. 内容を表示 → インストール
4. 終わったら、入ったバージョンを表示

・媒体を C:\ProgramData\Kitting\DocuWorks8_setup にコピーしてから dw.ini を書くので、元の媒体は書き換えない。終わったらコピーは消す(シリアル番号を残さない)
・ライセンス認証は手で行う(スタート →「ライセンス管理画面」)。認証できるのは 8.0.13 以降 なので、媒体が古い場合は新しい版を用意する

書き込む dw.ini(Unicodeで保存する決まり):

    [Install]
    SilentInstall=Y

    [Language]
    LID=1041

    [UserInfo]
    SerialNumber=DW23-A2xxx-xxxx-xxxx
    Owner=使用者名
    Organization=会社名

参考: DocuWorks ヘルプ「インストールのカスタマイズ」(9.1) (https://opencds-fb.fujifilm.com/gen/docuworks_aux/v91/help/vie/setup/8_01_01.html)、DocuWorks 8 ライセンス認証の手順 (https://www.fujifilm.com/fb/ja/support/software/document-management/docuworks/info/dw8/002)

============================================================
【Add-TrustedSites.ps1 — 信頼済みサイトの追加】
============================================================

インターネットオプション →「セキュリティ」→「信頼済みサイト」→「サイト」で登録するのと同じことをします。先に「このゾーンのサイトにはすべてサーバーの確認 (https:) を必要とする」のチェックを外してから追加します(画面の手順と同じ順番。チェックが付いたままだと about: や http: のサイトを追加できないため)。信頼済みサイトのセキュリティレベルも 中高 にします。

追加するサイトは TrustedSites.txt に1行に1つ書いておきます。

  ・https://www.example.co.jp
      意味: https のときだけ
  ・http://intra.example.local
      意味: http のときだけ
  ・www.example.co.jp
      意味: http も https も
  ・*.example.com
      意味: example.com の下のサイト全部
  ・192.168.1.10
      意味: IPアドレス
  ・about:blank
      意味: about: で始まるもの(Domains\blank に about という名前で入る)

1. 追加するサイトを表示
2. 追加

信頼済みサイトはユーザーごとの設定なので、スクリーンセーバーと同じく「今のユーザー」と「既定のユーザー」の2か所に書きます。使用者ユーザーが初めてログオンする前に実行してください。

  ・ZoneMap\Domains\ドメイン\サブドメイン
      内容: 値の名前 http / https / *、データ 2(信頼済みサイト)
  ・ZoneMap\Ranges\RangeN
      内容: IPアドレスのとき。:Range にIP
  ・Zones\2 の Flags
      内容: 4 のビットを消す(https: のチェックを外す)
  ・Zones\2 の CurrentLevel ほか
      内容: セキュリティレベルを 中高(0x11500)にする。画面のスライダーと同じく、HKLM\...\Internet Settings\TemplatePolicies\MedHigh の値を全部写す

レベルを変えたいときは、スクリプトの先頭の $LEVEL_VALUE と $LEVEL_TEMPLATE を書き換えます(高 = 0x12000 / High、中 = 0x11000 / Medium など)。

============================================================
【Rename-KittingComputer.ps1 — PC名の変更】
============================================================

1. 今のPC名と、ドメインに参加しているかを表示
2. 新しいPC名を入力(次のときはその場で聞き直す)
   ・16文字以上(NetBIOS名が先頭15文字で切られて、名前が2つにずれるため)
   ・英数字とハイフン以外の文字、数字だけ、先頭か最後がハイフン
   ・今のPC名と同じ
3. 変更
   ・ドメイン参加中のPCは、ドメイン管理者のユーザー名(ドメイン名\ユーザー名)とパスワードを聞く。AD上のコンピューター名も変わる
4. 「今すぐ再起動しますか? (Y/N)」… 再起動するまで新しい名前にはならない

・ドメイン参加中のPCで名前を変えたあと、ローカルユーザーでサインインするときは .\kanri や 新しいPC名\kanri と入力する

============================================================
【Set-DisplayNeverOff.ps1 — 画面をオフにしない(ノートPC用)】
============================================================

設定 →「システム」→「電源とバッテリー」→「画面とスリープ」の「電源接続時に画面をオフにする」「バッテリー駆動時に画面をオフにする」を両方「なし」にします。

1. 今の電源プランと、今の設定(何分でオフになるか)を表示
2. 設定
3. 設定後の値を表示

・今使っている電源プランに設定する(PC全体に効く。ユーザーごとではない)
・スリープの設定は変えない
・手でやるなら次の2行

    powercfg /change monitor-timeout-ac 0   # 電源接続時
    powercfg /change monitor-timeout-dc 0   # バッテリー駆動時

============================================================
【Set-NetworkPrivate.ps1 — ネットワークをプライベートにする】
============================================================

設定 →「ネットワークとインターネット」→ 接続のプロパティ →「ネットワーク プロファイルの種類」を「プライベート ネットワーク」にするのと同じです。

1. 今つながっているネットワークと種類(パブリック / プライベート / ドメイン)を表示
2. パブリックのものだけを「プライベートにするもの」として表示
3. 変更し、変更後の一覧を表示

・変わるのは 今つながっているネットワークだけ。あとで初めてつなぐWi-Fiなどは、つないでからもう一度流す
・ドメインに参加していて「ドメイン」になっているものは変えない(変えられない)
・手でやるなら

    Get-NetConnectionProfile
    Set-NetConnectionProfile -InterfaceAlias "イーサネット" -NetworkCategory Private

============================================================
【Add-Printers.ps1 — プリンターの追加(富士フイルム / 富士ゼロックス)】
============================================================

■ 準備

1. 富士フイルムBIのサイトから、機種に合うドライバーをダウンロードして展開する(.inf のあるフォルダができる)
2. Printers.csv に1行に1台書く(Excelでもメモ帳でもよい)

  ・表示名
      内容: プリンターの名前(例: 複合機 1F)
  ・IPアドレス
      内容: プリンターのIPアドレス
  ・INFのパス
      内容: 展開したドライバーの .inf
  ・ドライバー名
      内容: 空にすると、INFの中の機種一覧から番号で選べる

■ 実行

1. ドライバー名が空の行は、機種の一覧が出るので番号で選ぶ
2. 追加する内容を表示 → 追加
3. 1台ごとに、ドライバー → ポート → プリンターの順に作る。既にあるものは作らずにそのまま使う。ポートは画面で追加したときと同じく、名前がIPアドレスそのまま(例: 192.168.1.50)、RAW 9100、SNMP 有効

・プリンターはPC全体に追加されるので、どのユーザーでも使える
・富士フイルムと富士ゼロックスでドライバーが別なら、行ごとに別のINFを書けばよい

============================================================
【Set-PrintersMonochrome.ps1 — DocuCentre / Apeos を白黒に】
============================================================

プリンターの名前かドライバー名に DocuCentre か Apeos(ApeosPort など)が入っているものを全部探して、印刷の既定値を白黒にします。

1. 対象のプリンターと、今の既定(カラー / 白黒)を表示
2. 設定
3. 設定後にもう一度読み直して、白黒になったかを確かめる

・プリンター自体の既定値を変えるので、PC全体(全ユーザー)に効く
・プリンターを追加したあとに流す
・ドライバーによっては効かないことがある。そのときは「プリンターのプロパティ」→「詳細設定」→「既定値」で白黒にする

============================================================
【Set-DefaultPrinterDocuWorks.ps1 — 通常使うプリンターを DocuWorks に】
============================================================

1. 名前に DocuWorks が入ったプリンターを探す(見つからないときや2つ以上あるときは、一覧から番号で選ぶ)
2. 設定

通常使うプリンターはユーザーごとの設定なので、次のようにします。

  ・今のユーザー
      やること: すぐに DocuWorks Printer を通常使うプリンターにする
  ・このあと初めてログオンするユーザー
      やること: 既定のユーザーに「初回ログオン時に1回だけ DocuWorks Printer を既定にする」コマンドを仕込む(RunOnce)
  ・両方
      やること: 「Windows で通常使うプリンターを管理する」をオフにする(オンだと最後に使ったプリンターに勝手に変わる)

・DocuWorks を入れたあと、使用者ユーザーが初めてログオンする 前 に流す

============================================================
【Install-WindowsUpdates.ps1 — Windows Update】
============================================================

設定の「Windows Update」で「更新プログラムのチェック」→「すべてインストール」するのと同じです。Windowsに最初から入っている仕組みを使うので、追加のモジュールは要りません。

1. 入っていない更新プログラムを探して、名前とサイズの一覧を出す
2. 入れる
3. 1件ずつの結果(成功 / 失敗)を表示
4. 再起動が必要なら「今すぐ再起動しますか? (Y/N)」

・再起動のあとにまた更新が出てくることがあるので、「最新です」と出るまで繰り返し流す
・手作業の「すべてインストール」と同じ範囲。「オプションの更新プログラム」(自分で選んで入れるもの)は入れない

============================================================
【Set-EdgeStartupPages.ps1 — Edge の起動時のページ】
============================================================

Edge の設定「Microsoft Edge の起動時」→「これらのページを開く」にURLを入れるのと同じ状態にします。固定はしないので、使う人はあとから設定画面で変更できます。

開くURLは EdgeStartupUrls.txt に1行に1つ、開く順に書いておきます(https:// は省略してもよい)。

1. 一覧ファイルのURLを表示
2. 設定

・Edge の初期設定ファイル(C:\Program Files (x86)\Microsoft\Edge\Application\initial_preferences)にURLを書く。PC全体に1つのファイル
・効くのは、そのユーザーが 初めて Edge を開いたとき。使用者ユーザーが Edge を開く前に 流す
・既に Edge を開いたことがあるユーザーには効かないので、そのユーザーは画面から設定する
・自分で開いていなくても、サインインしたときに Edge が裏で自動起動して設定が作られていることがある。スクリプトを流した管理者ユーザーにはまず効かない(確認済み)。使用者ユーザーは、初めてログオンする前に流せば効く
・流すたびに一覧ファイルの内容で入れ直しになる(前に登録したURLは消える)
・部署ごとに違うなら、一覧ファイルを分けて -ListPath で指定する

============================================================
【Set-DisplayScale100.ps1 — ディスプレイの拡大率を 100% に】
============================================================

設定 →「システム」→「ディスプレイ」→「拡大縮小」で 100% を選ぶのと同じです。設定画面と同じ Windows の仕組みで、つながっているディスプレイを1台ずつ 100% にします。

1. ディスプレイごとに「125% → 100%」のように結果を表示(今のユーザーはその場で反映)
2. 今のユーザーのディスプレイごとの設定を、既定のユーザーに写す(このあと初めてログオンするユーザーも 100% になる)
3. 前のバージョンで入れた「カスタム スケーリング」が残っていれば外し、「今すぐサインアウトして反映しますか? (Y/N)」を聞く

・設定画面の「拡大縮小」には、ふつうに「100%」と出る
・使用者ユーザーが初めてログオンする 前 に、使うディスプレイをつないだ状態で流す(ディスプレイごとの設定なので、あとからつないだ別のディスプレイには効かない)

============================================================
【New-ScanFolder.ps1 — スキャンの保存先フォルダ】
============================================================

複合機のスキャンの保存先として、ユーザーフォルダ直下に scan を作って共有します。

共有の設定は、フォルダを右クリック →「プロパティ」→「共有」→「詳細な共有」→「このフォルダーを共有する」にチェック →「アクセス許可」→ Everyone の「フルコントロール」にチェック → OK、と同じです。

1. ユーザーフォルダのあるユーザーの一覧から、番号で選ぶ
2. 作るフォルダ・共有名・アクセス許可を表示 → 設定
3. 最後に共有の状態を表示

  ・フォルダ
      設定: C:\Users\ユーザー名\scan
  ・共有名
      設定: scan(\\PC名\scan)
  ・共有のアクセス許可
      設定: Everyone フルコントロール

・使用者ユーザーで一度ログオンしてから 流す。ユーザーフォルダができる前に C:\Users\ユーザー名 を作ってしまうと、あとでログオンしたとき ユーザー名.PC名 のような別のフォルダができてしまうため(一覧にいないユーザーは選べないようにしてある)
・共有名 scan が別のフォルダで使われていたら止まる
・ネットワークはプライベートにしておく(Set-NetworkPrivate.ps1)

============================================================
【Install-ESET.ps1 — ESET Endpoint Security のインストール】
============================================================

■ 準備

・ESET のサイトから ESET Endpoint Security の 64bit 版 MSI(ees_nt64.msi)をダウンロードして、このスクリプトと同じフォルダに置く(別の場所なら実行時に聞かれる)
・ほかのウイルス対策ソフト(Windows セキュリティ以外)が入っていれば、先にアンインストールしておく

■ 実行

1. 既に入っていれば何もせずに終了
2. ライセンスキー(XXXX-XXXX-XXXX-XXXX-XXXX)を入力。Enterだけなら認証はあとで画面から行う
3. 画面を出さずに日本語でインストール
4. 再起動が必要なら「今すぐ再起動しますか? (Y/N)」

手で実行するなら:

    msiexec /i ees_nt64.msi /qn PRODUCT_LANG=1041 PRODUCT_LANG_CODE=ja-jp REBOOT_WHEN_NEEDED=0 ACTIVATION_DATA=key:XXXX-XXXX-XXXX-XXXX-XXXX

・認証にはインターネット接続が必要
・インストールのログ(C:\ProgramData\Kitting\eset_install.log)は、うまくいったら消す(ライセンスキーが書かれることがあるため)。失敗したときだけ残る

参考: ESET Endpoint Security ヘルプ「コマンドラインインストール」 (https://help.eset.com/ees/13/en-US/installation_command_line.html)

============================================================
【Install-HPDrivers.ps1 — HP のドライバーなどをまとめて入れる】
============================================================

HP Support Assistant の「更新を確認して、まとめてダウンロードしてインストール」と同じことを、HP公式の HP Image Assistant で画面なしで行います。HP製のPCでだけ使えます。

■ 準備(最初の1回)

1. HPのサイトから「HP Image Assistant」をダウンロードする
2. ダブルクリックして、展開先をこのスクリプトと同じフォルダの HPIA フォルダにする(HPIA\HPImageAssistant.exe ができる)

■ 実行

1. メーカーと機種を表示(HP製でなければ止まる)
2. 何を入れるかを番号で選ぶ

  ・1
      入れるもの: ドライバーだけ
  ・2
      入れるもの: ドライバーと HP のソフト(HP Support Assistant などの更新も含む)
  ・3
      入れるもの: BIOS も含めて全部(BitLocker を使っているPCは注意)

3. 足りないものを調べてダウンロードしてインストール(数十分かかることがある)
4. 結果を表示。再起動が必要なら「今すぐ再起動しますか? (Y/N)」

手で実行するなら:

    HPImageAssistant.exe /Operation:Analyze /Category:Drivers /Selection:All /Action:Install /Silent /AutoCleanup /ReportFolder:C:\ProgramData\Kitting\HPIA\Report /SoftpaqDownloadFolder:C:\ProgramData\Kitting\HPIA\Download

・自動で入れられないもの(結果 3011)は飛ばされる。それだけは HP Support Assistant の画面から入れる
・くわしい結果は C:\ProgramData\Kitting\HPIA\Report に出る

参考: HP Image Assistant ユーザーガイド (https://ftp.ext.hp.com/pub/caps-softpaq/cmit/whitepapers/HPIAUserGuide.pdf)

============================================================
【Set-DefaultPdfAdobe.ps1 — PDF の既定のアプリを Adobe に】
============================================================

設定 →「アプリ」→「既定のアプリ」で .pdf を Adobe Acrobat Reader にするのと同じです。

1. Adobe が入っているか確認(入っていなければ止まる)
2. 設定

・Windows の決まりで、既定のアプリはスクリプトから今のユーザーに直接は変えられない。そのため Microsoft 公式の方法(DISM の既定のアプリの関連付け)を使う
・今の関連付けを書き出して .pdf だけ Adobe に書き換え、読み込ませる(ほかの関連付けはそのまま)
・効くのは このあと初めてログオンするユーザー。Adobe を入れたあと、使用者ユーザーが初めてログオンする 前 に流す
・今のユーザーやログオン済みのユーザーは、画面から設定する

============================================================
【Set-LidCloseNothing.ps1 — ふたを閉じたときの動作(ノートPC用)】
============================================================

コントロールパネル →「電源オプション」→「カバーを閉じたときの動作の選択」で、「カバーを閉じたときの動作」をバッテリ駆動・電源に接続の両方とも「何もしない」にするのと同じです。

1. 今の設定(電源接続時 / バッテリー駆動時)を表示
2. 設定し、設定後の値を表示

・今使っている電源プランに設定する(PC全体に効く)
・手でやるなら

    powercfg /setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0   # 電源接続時
    powercfg /setdcvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0   # バッテリー駆動時
    powercfg /setactive SCHEME_CURRENT

============================================================
【Set-FirstLogonPrivacy.ps1 — 初回ログオンのウィザードとプライバシー設定】
============================================================

使用者ユーザーが初めてログオンしたときの「プライバシー設定を選んでください」の画面と「こんにちは」のアニメーションを出さず、その画面の項目を全部オフにした状態にします。

各項目は 設定画面でオフにしたときと同じ場所 に書くので、手作業でウィザードの項目をオフにしたのと同じ状態になります。設定画面に「組織によって管理されています」は出ず、使う人があとから変えられます。

  ・プライバシー設定ウィザード
      設定: 出さない
      範囲: PC全体
  ・「こんにちは」アニメーション
      設定: 出さない
      範囲: PC全体
  ・位置情報
      設定: オフ
      範囲: PC全体
  ・デバイスの検索
      設定: オフ
      範囲: PC全体
  ・診断データ
      設定: 必須のみ
      範囲: PC全体
  ・手書き入力とタイピングの改善
      設定: オフ
      範囲: ユーザーごと(今のユーザーと既定のユーザー)
  ・広告ID
      設定: オフ
      範囲: ユーザーごと(今のユーザーと既定のユーザー)
  ・エクスペリエンスの調整
      設定: オフ
      範囲: ユーザーごと(今のユーザーと既定のユーザー)

・前のバージョンで入れた管理用の設定(ポリシー)が残っていれば消す
・使用者ユーザーが初めてログオンする 前 に流す
・確認: 設定 →「プライバシーとセキュリティ」で各項目がオフになっていて、「組織によって管理されています」が出ていなければOK

============================================================
【Set-TaskbarSearchHidden.ps1 — タスクバーの検索を非表示】
============================================================

タスクバーを右クリック →「タスクバーの設定」→「検索」を「非表示」にするのと同じです。固定はしないので、使う人はあとから戻せます。

・ユーザーごとの設定なので、今のユーザーと既定のユーザーの2か所に書く。使用者ユーザーが初めてログオンする 前 に流す
・今のユーザーは、エクスプローラーを再起動してすぐ反映(タスクバーが一瞬消えて戻る)
・値は HKCU\Software\Microsoft\Windows\CurrentVersion\Search の SearchboxTaskbarMode(0 = 非表示 / 1 = アイコンのみ / 2 = 検索ボックス / 3 = アイコンとラベル)

============================================================
【Set-StartMenuList.ps1 — スタートメニューの一覧表示】
============================================================

スタート →「すべて」の表示を「一覧」にします。元の Setup/StartMenu (https://github.com/ToolShed47F/GeneralTools/tree/main/Setup/StartMenu) をKitting用にしたものです。

1. 設定
2. 今のユーザーは、スタートメニューを再起動してすぐ反映

・ユーザーごとの設定なので、今のユーザーと既定のユーザーの2か所に書く。使用者ユーザーが初めてログオンする 前 に流す

============================================================
【コワークストレージ(メモ)】
============================================================

スクリプトはまだ無い。調べた内容のメモだけ。

・NTT東日本のコワークストレージは、公式のマニュアルでは次の手順になっている
  1. Webにログインする
  2. 【ツール】→【アプリケーション】から、OSのビット数に合うパッケージをダウンロードする
  3. インストーラーをダブルクリックして起動する
・サイレントインストール用のコマンドは、公式には出ていない
・インストーラーが MSI なら msiexec /i ファイル名.msi /qn、exe なら /S や /quiet のような一般的なオプションが効くことがある。ファイルを手に入れたら試してみる


============================================================
【スクリプトのコード全文】
============================================================

以下は各 .ps1 ファイルの中身をそのまま載せたものです(上の一覧と同じ順番)。

   1. Rename-KittingComputer.ps1
   2. New-KittingUsers.ps1
   3. Remove-SetupUser.ps1
   4. Set-DefaultPdfAdobe.ps1
   5. Set-LidCloseNothing.ps1
   6. Set-NetworkPrivate.ps1
   7. Set-EdgeStartupPages.ps1
   8. Set-DisplayScale100.ps1
   9. Set-DisplayNeverOff.ps1
  10. Set-FirstLogonPrivacy.ps1
  11. Set-TaskbarSearchHidden.ps1
  12. Set-StartMenuList.ps1
  13. Install-AdobeReader.ps1
  14. Set-BlankScreenSaver.ps1
  15. Set-TaskbarPins.ps1
  16. Install-Office.ps1
  17. Install-ESET.ps1
  18. Install-DocuWorks8.ps1
  19. Add-TrustedSites.ps1
  20. Add-Printers.ps1
  21. Set-PrintersMonochrome.ps1
  22. Set-DefaultPrinterDocuWorks.ps1
  23. Install-WindowsUpdates.ps1
  24. New-ScanFolder.ps1
  25. Install-HPDrivers.ps1
  26. Remove-Apps.ps1


============================================================
■ Rename-KittingComputer.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: PC名を対話式で変更する。

.DESCRIPTION
    新しいPC名を聞いて、15文字以内・英数字とハイフンだけかを確かめてから変更する。
    ドメインに参加しているPCなら、ドメイン管理者の資格情報も聞く。
    最後に、今すぐ再起動するかを聞く(再起動しないと新しい名前にならない)。

.EXAMPLE
    .\Rename-KittingComputer.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
#>

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Read-YesNo([string]$Message) {
    while ($true) {
        $a = Read-Host "$Message (Y/N)"
        if ($a -match '^[yYｙＹ]$') { return $true }
        if ($a -match '^[nNｎＮ]$') { return $false }
    }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== PC名の変更 ===' -ForegroundColor Cyan

$cs = Get-CimInstance Win32_ComputerSystem
$current = $env:COMPUTERNAME
Write-Host "  今のPC名: $current"
if ($cs.PartOfDomain) { Write-Host "  ドメイン: $($cs.Domain)(参加中)" }
else                  { Write-Host '  ドメイン: 参加していない' }

# 1. 新しいPC名
while ($true) {
    $newName = (Read-Host "`n新しいPC名").Trim()
    if (-not $newName) {
        Write-Host '  空にはできません。' -ForegroundColor Yellow; continue
    }
    if ($newName.Length -gt 15) {
        Write-Host '  15文字以内にしてください(16文字以上だと名前が2つにずれる)。' -ForegroundColor Yellow; continue
    }
    if ($newName -notmatch '^[A-Z0-9-]+$') {
        Write-Host '  英数字とハイフンだけにしてください。' -ForegroundColor Yellow; continue
    }
    if ($newName -match '^\d+$') {
        Write-Host '  数字だけの名前は使えません。' -ForegroundColor Yellow; continue
    }
    if ($newName.StartsWith('-') -or $newName.EndsWith('-')) {
        Write-Host '  先頭と最後にハイフンは使えません。' -ForegroundColor Yellow; continue
    }
    if ($newName -eq $current) {
        Write-Host '  今のPC名と同じです。' -ForegroundColor Yellow; continue
    }
    break
}

# 2. 確認
Write-Host "`n--- この内容で変更します ---" -ForegroundColor Cyan
Write-Host "  $current → $newName"
if ($cs.PartOfDomain) { Write-Host '  ドメイン参加中なので、AD上のコンピューター名も変わります(ドメイン管理者の資格情報が必要)' }

# 3. 変更
try {
    if ($cs.PartOfDomain) {
        Write-Host 'ドメイン管理者のユーザー名とパスワードを入力してください(ユーザー名は「ドメイン名\ユーザー名」の形)。'
        $cred = Get-Credential -Message 'ドメイン管理者の資格情報'
        if (-not $cred) {
            Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
            Exit-Script 0
        }
        Rename-Computer -NewName $newName -DomainCredential $cred -Force -ErrorAction Stop
    } else {
        Rename-Computer -NewName $newName -Force -ErrorAction Stop
    }
    Write-Host "[OK] PC名を $newName に変更しました(再起動後に反映)" -ForegroundColor Green
} catch {
    Write-Host "[NG] 変更できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 4. 再起動
if (Read-YesNo "`n今すぐ再起動しますか?") {
    Restart-Computer -Force
} else {
    Write-Host '新しい名前は再起動するまで反映されません。あとで再起動してください。' -ForegroundColor Yellow
    Exit-Script 0
}

(ここまで Rename-KittingComputer.ps1)

============================================================
■ New-KittingUsers.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: ローカルの管理者ユーザーと使用者ユーザーを対話式で作成する。

.DESCRIPTION
    実行すると、ユーザー名・フルネーム・パスワードを順番に聞く。
    パスワードは2回入力し、一致しなければ聞き直す。
    最後に内容を表示し、Y を押したときだけ作成する。

.EXAMPLE
    .\New-KittingUsers.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    作業用ユーザーの削除は Remove-SetupUser.ps1 で別に行う。
#>

# グループはSIDで指定(OSの言語に関係なく動く)
$SID_ADMINISTRATORS = 'S-1-5-32-544'
$SID_USERS          = 'S-1-5-32-545'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

# 管理者として実行されているか確認
$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

function Read-YesNo([string]$Message) {
    while ($true) {
        $a = Read-Host "$Message (Y/N)"
        if ($a -match '^[yYｙＹ]$') { return $true }
        if ($a -match '^[nNｎＮ]$') { return $false }
    }
}

function Read-UserName([string]$Label) {
    while ($true) {
        $name = (Read-Host "$Label のユーザー名(ログオン名)").Trim()
        if (-not $name) {
            Write-Host '  空にはできません。' -ForegroundColor Yellow
            continue
        }
        if ($name.Length -gt 20) {
            Write-Host '  20文字以内にしてください。' -ForegroundColor Yellow
            continue
        }
        if ($name -match '["/\\\[\]:;|=,+*?<>@]') {
            Write-Host '  次の記号は使えません: " / \ [ ] : ; | = , + * ? < > @' -ForegroundColor Yellow
            continue
        }
        if (Get-LocalUser -Name $name -ErrorAction SilentlyContinue) {
            Write-Host "  $name は既にこのPCにいます。別の名前にしてください。" -ForegroundColor Yellow
            continue
        }
        return $name
    }
}

function ConvertTo-PlainText([Security.SecureString]$Secure) {
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Secure)
    try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr) }
}

function Read-Password([string]$Name) {
    while ($true) {
        $pw1 = Read-Host "$Name のパスワード" -AsSecureString
        $pw2 = Read-Host "$Name のパスワード(確認のためもう一度)" -AsSecureString
        if ((ConvertTo-PlainText $pw1) -cne (ConvertTo-PlainText $pw2)) {
            Write-Host '  パスワードが一致しません。もう一度入力してください。' -ForegroundColor Yellow
            continue
        }
        if ($pw1.Length -eq 0) {
            if (-not (Read-YesNo '  パスワードが空です。空のままでいいですか?')) { continue }
        }
        return $pw1
    }
}

function New-KittingUser($Info) {
    try {
        $params = @{ Name = $Info.Name; FullName = $Info.FullName; ErrorAction = 'Stop' }
        if ($Info.Password.Length -eq 0) { $params.NoPassword = $true }
        else { $params.Password = $Info.Password }
        if ($Info.NeverExpires) { $params.PasswordNeverExpires = $true }
        New-LocalUser @params | Out-Null
    } catch {
        Write-Host "[NG] $($Info.Name) を作成できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        return
    }
    try {
        Add-LocalGroupMember -SID $Info.GroupSid -Member $Info.Name -ErrorAction Stop
        Write-Host "[OK] $($Info.Name) を作成しました($($Info.Label))" -ForegroundColor Green
    } catch {
        Write-Host "[NG] $($Info.Name) は作成しましたが、グループに追加できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host '=== ローカルユーザーの作成 ===' -ForegroundColor Cyan

# 1. 管理者ユーザー
Write-Host "`n--- 管理者ユーザー(Administrators、パスワード無期限) ---"
$adminName = Read-UserName '管理者'
$adminFull = Read-Host '管理者 のフルネーム(Enterで「管理者」)'
if (-not $adminFull) { $adminFull = '管理者' }
$adminPw = Read-Password $adminName

# 2. 使用者ユーザー
Write-Host "`n--- 使用者ユーザー(標準ユーザー) ---"
while ($true) {
    $userName = Read-UserName '使用者'
    if ($userName -ne $adminName) { break }
    Write-Host '  管理者と同じ名前にはできません。' -ForegroundColor Yellow
}
$userFull = Read-Host '使用者 のフルネーム(Enterで省略)'
$userPw = Read-Password $userName

$users = @(
    @{ Label = '管理者'; Name = $adminName; FullName = $adminFull; Password = $adminPw; GroupSid = $SID_ADMINISTRATORS; NeverExpires = $true },
    @{ Label = '使用者'; Name = $userName;  FullName = $userFull;  Password = $userPw;  GroupSid = $SID_USERS;          NeverExpires = $false }
)

# 3. 確認
Write-Host "`n--- この内容で作成します ---" -ForegroundColor Cyan
foreach ($u in $users) {
    $pwText = if ($u.Password.Length -eq 0) { '空' } else { '設定あり' }
    Write-Host ("  {0}: {1}  フルネーム: {2}  パスワード: {3}" -f $u.Label, $u.Name, $u.FullName, $pwText)
}

# 4. 作成
Write-Host ''
foreach ($u in $users) { New-KittingUser $u }

# 5. 結果
Write-Host "`n--- ローカルユーザー ---"
Get-LocalUser | Format-Table Name, FullName, Enabled, PasswordExpires -AutoSize
Write-Host '--- Administrators グループ ---'
Get-LocalGroupMember -SID $SID_ADMINISTRATORS | Format-Table Name, PrincipalSource -AutoSize

Exit-Script 0

(ここまで New-KittingUsers.ps1)

============================================================
■ Remove-SetupUser.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: 初回起動時に作った作業用ユーザー(設定ユーザー)とプロファイルを対話式で削除する。

.DESCRIPTION
    ローカルユーザーの一覧を表示し、削除するユーザー名を聞く。
    Y を押したときだけ、ユーザーと C:\Users 配下のプロファイルを削除する。

.EXAMPLE
    .\Remove-SetupUser.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    削除するユーザー以外(New-KittingUsers.ps1 で作った管理者など)でログオンして実行すること。
#>

$SID_ADMINISTRATORS = 'S-1-5-32-544'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== 作業用ユーザーの削除 ===' -ForegroundColor Cyan
Write-Host "今ログオンしているユーザー: $env:USERNAME`n"

# 組み込みユーザー(Administrator, Guest など)は一覧から外す
$builtIn = '-500$|-501$|-503$|-504$'
Get-LocalUser | Where-Object { $_.SID.Value -notmatch $builtIn } |
    Format-Table Name, FullName, Enabled -AutoSize

while ($true) {
    $name = (Read-Host '削除するユーザー名(Enterだけで中止)').Trim()
    if (-not $name) {
        Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow
        Exit-Script 0
    }
    $target = Get-LocalUser -Name $name -ErrorAction SilentlyContinue
    if (-not $target) {
        Write-Host "  $name というユーザーはいません。" -ForegroundColor Yellow
        continue
    }
    if ($name -eq $env:USERNAME) {
        Write-Host '  ログオン中のユーザーは削除できません。別のユーザーでログオンし直して実行してください。' -ForegroundColor Yellow
        continue
    }
    if ($target.SID.Value -match $builtIn) {
        Write-Host '  組み込みユーザーは削除できません。' -ForegroundColor Yellow
        continue
    }
    break
}

# 管理者が誰もいなくならないか確認
$admins = @(Get-LocalGroupMember -SID $SID_ADMINISTRATORS | Where-Object {
    $_.PrincipalSource -eq 'Local' -and $_.ObjectClass -eq 'User' -and $_.SID.Value -ne $target.SID.Value
} | Where-Object {
    $u = Get-LocalUser -SID $_.SID -ErrorAction SilentlyContinue
    $u -and $u.Enabled -and $u.SID.Value -notmatch '-500$'
})
if ($admins.Count -eq 0) {
    Write-Host "$name を消すと、使えるローカル管理者がいなくなります。先に管理者ユーザーを作ってください。" -ForegroundColor Red
    Exit-Script 1
}

$sid = $target.SID.Value
$userProfile = Get-CimInstance Win32_UserProfile | Where-Object SID -eq $sid
Write-Host "`n--- この内容で削除します ---" -ForegroundColor Cyan
Write-Host "  ユーザー: $name"
if ($userProfile) { Write-Host "  プロファイル: $($userProfile.LocalPath)" }
else          { Write-Host '  プロファイル: なし(一度もログオンしていない)' }


try {
    Remove-LocalUser -Name $name -ErrorAction Stop
    Write-Host "[OK] ユーザー $name を削除しました" -ForegroundColor Green
} catch {
    Write-Host "[NG] ユーザー $name を削除できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

if ($userProfile) {
    try {
        $userProfile | Remove-CimInstance -ErrorAction Stop
        Write-Host "[OK] プロファイル $($userProfile.LocalPath) を削除しました" -ForegroundColor Green
    } catch {
        Write-Host "[NG] プロファイルを削除できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        Write-Host '     サインアウトが残っている可能性があります。再起動してからもう一度実行してください。' -ForegroundColor Red
    }
}

Write-Host "`n--- ローカルユーザー ---"
Get-LocalUser | Format-Table Name, FullName, Enabled -AutoSize

Exit-Script 0

(ここまで Remove-SetupUser.ps1)

============================================================
■ Set-DefaultPdfAdobe.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: PDF を開く既定のアプリを Adobe Acrobat Reader にする。

.DESCRIPTION
    設定 →「アプリ」→「既定のアプリ」で .pdf を Adobe Acrobat Reader にするのと同じ。
    Windows の決まりで、既定のアプリはスクリプトから今のユーザーに直接は変えられないため、
    Microsoft の公式な方法(DISM の既定のアプリの関連付け)で設定する。
      - 今の関連付けを書き出し、.pdf だけ Adobe に書き換えて読み込ませる(ほかの関連付けはそのまま)
      - このあと初めてログオンするユーザー全員に効く

.EXAMPLE
    .\Set-DefaultPdfAdobe.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。Adobe Acrobat Reader を入れてから実行すること。
    使用者ユーザーが初めてログオンする前に実行すること(ログオン済みのユーザーには効かない)。
#>

$WORK_DIR = 'C:\ProgramData\Kitting'
$XML_PATH = Join-Path $WORK_DIR 'DefaultAppAssociations.xml'

# Adobe の PDF の種類名(新しい 64bit 版 Reader / 古い 32bit 版 Reader の順に探す)
$ADOBE_PROGIDS = @('Acrobat.Document.DC', 'AcroExch.Document.DC')

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== PDF の既定のアプリを Adobe Acrobat Reader にする ===' -ForegroundColor Cyan

# 1. Adobe が入っているか(PDF の種類名があるか)
$progId = $ADOBE_PROGIDS | Where-Object { Test-Path -LiteralPath "HKLM:\SOFTWARE\Classes\$_" } | Select-Object -First 1
if (-not $progId) {
    Write-Host 'Adobe Acrobat Reader が見つかりません。先に Install-AdobeReader.ps1 で入れてください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host "  Adobe の種類名: $progId"
Write-Host '  対象: このあと初めてログオンするユーザー全員'
Write-Host '  ※ 今のユーザーや、もうログオンしたことのあるユーザーには効きません'

New-Item -Path $WORK_DIR -ItemType Directory -Force | Out-Null

# 2. 今の関連付けを書き出す
Dism.exe /Online /Export-DefaultAppAssociations:"$XML_PATH" | Out-Null
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $XML_PATH)) {
    Write-Host "[NG] 今の関連付けを書き出せませんでした(DISM 終了コード: $LASTEXITCODE)" -ForegroundColor Red
    Exit-Script 1
}

# 3. .pdf だけ Adobe に書き換える
try {
    [xml]$doc = Get-Content -Path $XML_PATH -Raw -Encoding UTF8
    $root = $doc.DocumentElement
    $pdf = $root.SelectNodes('Association') | Where-Object { $_.GetAttribute('Identifier') -eq '.pdf' } | Select-Object -First 1
    if (-not $pdf) {
        $pdf = $doc.CreateElement('Association')
        $pdf.SetAttribute('Identifier', '.pdf')
        [void]$root.AppendChild($pdf)
    }
    $pdf.SetAttribute('ProgId', $progId)
    $pdf.SetAttribute('ApplicationName', 'Adobe Acrobat')
    $doc.Save($XML_PATH)
} catch {
    Write-Host "[NG] 関連付けのファイルを書き換えられませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 4. 読み込ませる
Dism.exe /Online /Import-DefaultAppAssociations:"$XML_PATH" | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "[NG] 関連付けを読み込ませられませんでした(DISM 終了コード: $LASTEXITCODE)" -ForegroundColor Red
    Exit-Script 1
}

Write-Host '[OK] PDF の既定のアプリを Adobe にしました(このあと初めてログオンするユーザーから効きます)' -ForegroundColor Green
Write-Host "  書き換えたファイル: $XML_PATH"
Exit-Script 0

(ここまで Set-DefaultPdfAdobe.ps1)

============================================================
■ Set-LidCloseNothing.ps1
============================================================

<#
.SYNOPSIS
    キッティング用(ノートPC): ふたを閉じたときの動作を、電源接続時もバッテリー駆動時も「何もしない」にする。

.DESCRIPTION
    コントロールパネル →「電源オプション」→「カバーを閉じたときの動作の選択」→
    「カバーを閉じたときの動作」を、バッテリ駆動・電源に接続の両方とも「何もしない」にするのと同じ。
    今使っている電源プランに設定する(PC全体に効く)。

.EXAMPLE
    .\Set-LidCloseNothing.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
#>

$ACTION_JA = @{ 0 = '何もしない'; 1 = 'スリープ状態'; 2 = '休止状態'; 3 = 'シャットダウン' }

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

# 今の「ふたを閉じたときの動作」を [AC, DC] で返す
function Get-LidAction {
    $out = powercfg /query SCHEME_CURRENT SUB_BUTTONS LIDACTION
    # 出力の最後の2つの 0x.. が「電源接続時」「バッテリー駆動時」の値
    $hex = @($out | Select-String -Pattern '0x[0-9a-fA-F]{8}' -AllMatches |
             ForEach-Object { $_.Matches } | ForEach-Object { $_.Value })
    if ($hex.Count -lt 2) { return $null }
    return @([Convert]::ToInt32($hex[-2], 16), [Convert]::ToInt32($hex[-1], 16))
}

function Format-Action($v) {
    if ($null -eq $v) { return '不明' }
    $t = $ACTION_JA[[int]$v]
    if ($t) { return $t } else { return "不明($v)" }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== ふたを閉じたときの動作を「何もしない」にする ===' -ForegroundColor Cyan

$before = Get-LidAction
if (-not $before) {
    Write-Host 'ふたの設定が見つかりません(ノートPCではない可能性があります)。' -ForegroundColor Yellow
    Exit-Script 1
}
Write-Host "  電源プラン: $((powercfg /getactivescheme) -join '')"
Write-Host "  今の設定: 電源接続時 $(Format-Action $before[0]) / バッテリー駆動時 $(Format-Action $before[1])"
Write-Host '  → どちらも「何もしない」にします'


powercfg /setacvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0
$ac = $LASTEXITCODE
powercfg /setdcvalueindex SCHEME_CURRENT SUB_BUTTONS LIDACTION 0
$dc = $LASTEXITCODE
powercfg /setactive SCHEME_CURRENT   # 変更を反映する

$after = Get-LidAction
Write-Host "`n  設定後: 電源接続時 $(Format-Action $after[0]) / バッテリー駆動時 $(Format-Action $after[1])"
if ($ac -eq 0 -and $dc -eq 0 -and $after -and $after[0] -eq 0 -and $after[1] -eq 0) {
    Write-Host '[OK] どちらも「何もしない」にしました' -ForegroundColor Green
    Exit-Script 0
} else {
    Write-Host '[NG] 設定できませんでした' -ForegroundColor Red
    Exit-Script 1
}

(ここまで Set-LidCloseNothing.ps1)

============================================================
■ Set-NetworkPrivate.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: 今つながっているネットワークを「パブリック」から「プライベート」にする。

.DESCRIPTION
    設定 →「ネットワークとインターネット」→ 接続のプロパティ →「ネットワーク プロファイルの種類」を
    「プライベート ネットワーク」にするのと同じ。
    パブリックになっている接続を一覧で出し、Y を押したときだけプライベートにする。

.EXAMPLE
    .\Set-NetworkPrivate.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    設定されるのは今つながっているネットワークだけ。あとで初めてつなぐWi-Fiなどは、そのとき改めて設定する。
#>

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$CATEGORY_JA = @{ Public = 'パブリック'; Private = 'プライベート'; DomainAuthenticated = 'ドメイン' }

function Show-Profiles($Profiles) {
    $Profiles | Select-Object @{ n = 'アダプター'; e = { $_.InterfaceAlias } },
                              @{ n = 'ネットワーク名'; e = { $_.Name } },
                              @{ n = '種類'; e = { $CATEGORY_JA["$($_.NetworkCategory)"] } } |
        Format-Table -AutoSize | Out-Host
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== ネットワークをプライベートにする ===' -ForegroundColor Cyan

$all = @(Get-NetConnectionProfile)
if ($all.Count -eq 0) {
    Write-Host 'つながっているネットワークがありません。LANケーブルかWi-Fiをつないでから実行してください。' -ForegroundColor Yellow
    Exit-Script 1
}
Write-Host "`n--- 今つながっているネットワーク ---"
Show-Profiles $all

$targets = @($all | Where-Object NetworkCategory -eq 'Public')
if ($targets.Count -eq 0) {
    Write-Host 'パブリックのネットワークはありません。変更は不要です。' -ForegroundColor Green
    Exit-Script 0
}

Write-Host "--- プライベートにするもの ---" -ForegroundColor Cyan
$targets | ForEach-Object { Write-Host "  $($_.InterfaceAlias)($($_.Name))" }

$ng = $false
foreach ($t in $targets) {
    try {
        Set-NetConnectionProfile -InterfaceIndex $t.InterfaceIndex -NetworkCategory Private -ErrorAction Stop
        Write-Host "[OK] $($t.InterfaceAlias)($($t.Name))をプライベートにしました" -ForegroundColor Green
    } catch {
        Write-Host "[NG] $($t.InterfaceAlias)を変更できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}

Write-Host "`n--- 変更後 ---"
Show-Profiles @(Get-NetConnectionProfile)
if ($ng) { Exit-Script 1 }
Exit-Script 0

(ここまで Set-NetworkPrivate.ps1)

============================================================
■ Set-EdgeStartupPages.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: Edge の「起動時」に開くページを、指定したURLにする。

.DESCRIPTION
    Edge の 設定 →「[スタート]、[ホーム]、および [新規] タブ」→「Microsoft Edge の起動時」→
    「これらのページを開く」にURLを入れるのと同じ状態にする。使う人はあとから設定画面で変更できる(固定はしない)。
    開くURLは EdgeStartupUrls.txt に先に書いておく。
    Edge の初期設定ファイル(initial_preferences)にURLを書くので、
    このあと初めて Edge を開いたユーザー全員に、起動時のページが入る。

.EXAMPLE
    .\Set-EdgeStartupPages.ps1

.EXAMPLE
    .\Set-EdgeStartupPages.ps1 -ListPath .\EdgeStartupUrls_営業部.txt

.NOTES
    管理者として開いたPowerShellで実行すること。
    初期設定ファイルは、そのユーザーが初めて Edge を開いたときだけ効く。使用者ユーザーが Edge を開く前に実行すること。
    既に Edge を開いたことがあるユーザーには効かないので、そのユーザーは画面から設定する。
#>
param(
    [string]$ListPath = (Join-Path $PSScriptRoot 'EdgeStartupUrls.txt')
)

$RESTORE_URLS = 4   # 「これらのページを開く」

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Find-EdgeDir {
    foreach ($d in "${env:ProgramFiles(x86)}\Microsoft\Edge\Application", "$env:ProgramFiles\Microsoft\Edge\Application") {
        if (Test-Path (Join-Path $d 'msedge.exe')) { return $d }
    }
    return $null
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== Edge の起動時のページ ===' -ForegroundColor Cyan

# 1. URL(一覧ファイルから読む)
if (-not (Test-Path $ListPath)) {
    Write-Host "一覧ファイルが見つかりません: $ListPath" -ForegroundColor Red
    Exit-Script 1
}
$Url = @(Get-Content -Path $ListPath -Encoding UTF8 |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and -not $_.StartsWith('#') })
if ($Url.Count -eq 0) {
    Write-Host "一覧ファイルにURLが書かれていません: $ListPath" -ForegroundColor Yellow
    Exit-Script 0
}
$Url = @($Url | ForEach-Object {
    $u = $_.Trim()
    if ($u -notmatch '^[a-zA-Z][a-zA-Z0-9+.-]*:') { $u = "https://$u" }   # http:// などが無ければ https:// を付ける
    $u
})

# 2. 確認
$edgeDir = Find-EdgeDir
if (-not $edgeDir) {
    Write-Host 'Edge が見つかりません。' -ForegroundColor Red
    Exit-Script 1
}
Write-Host "`n--- 起動時に開くページ ---" -ForegroundColor Cyan
for ($i = 0; $i -lt $Url.Count; $i++) { Write-Host ("  {0}: {1}" -f ($i + 1), $Url[$i]) }
Write-Host '  ※ このあと初めて Edge を開いたユーザーに入ります(使う人はあとから変更できます)'

$ng = $false

# 3. 初期設定ファイル(initial_preferences)
if ($edgeDir) {
    try {
        $prefPath = Join-Path $edgeDir 'initial_preferences'
        $pref = $null
        if (Test-Path $prefPath) {
            $pref = Get-Content -Path $prefPath -Raw -Encoding UTF8 | ConvertFrom-Json
        }
        if (-not $pref) { $pref = New-Object psobject }
        if (-not $pref.PSObject.Properties['session']) {
            $pref | Add-Member -NotePropertyName session -NotePropertyValue (New-Object psobject)
        }
        $pref.session | Add-Member -NotePropertyName restore_on_startup -NotePropertyValue $RESTORE_URLS -Force
        $pref.session | Add-Member -NotePropertyName startup_urls -NotePropertyValue @($Url) -Force
        $json = $pref | ConvertTo-Json -Depth 10
        # BOM 無しの UTF-8 で書く(BOM があると Edge が読めない)
        [IO.File]::WriteAllText($prefPath, $json, (New-Object Text.UTF8Encoding($false)))
        Write-Host "[OK] 初期設定ファイルを書きました: $prefPath" -ForegroundColor Green
    } catch {
        Write-Host "[NG] 初期設定ファイルを書けませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}

if ($ng) { Exit-Script 1 }
Exit-Script 0

(ここまで Set-EdgeStartupPages.ps1)

============================================================
■ Set-DisplayScale100.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: ディスプレイの拡大率(拡大縮小)を 100% にする。

.DESCRIPTION
    設定 →「システム」→「ディスプレイ」→「拡大縮小」で 100% を選ぶのと同じ。
    設定画面と同じ Windows の仕組み(DisplayConfig)で、つながっているディスプレイを1台ずつ 100% にする。
    拡大率はユーザーごとの設定なので、
      - 今のユーザー … その場で 100% になる
      - 既定のユーザー(C:\Users\Default)… 今のユーザーの設定を写す。このあと初めてログオンするユーザーも 100% になる
    前のバージョンで入れた「カスタム スケーリング」が残っていれば外す。

.EXAMPLE
    .\Set-DisplayScale100.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に、使うディスプレイをつないだ状態で実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$DESKTOP     = 'Control Panel\Desktop'

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class KittingDpi {
    [StructLayout(LayoutKind.Sequential)] public struct LUID { public uint LowPart; public int HighPart; }
    [StructLayout(LayoutKind.Sequential)] public struct RATIONAL { public uint Numerator; public uint Denominator; }
    [StructLayout(LayoutKind.Sequential)] public struct PATH_SOURCE_INFO { public LUID adapterId; public uint id; public uint modeInfoIdx; public uint statusFlags; }
    [StructLayout(LayoutKind.Sequential)] public struct PATH_TARGET_INFO {
        public LUID adapterId; public uint id; public uint modeInfoIdx; public uint outputTechnology; public uint rotation;
        public uint scaling; public RATIONAL refreshRate; public uint scanLineOrdering; public int targetAvailable; public uint statusFlags;
    }
    [StructLayout(LayoutKind.Sequential)] public struct PATH_INFO { public PATH_SOURCE_INFO sourceInfo; public PATH_TARGET_INFO targetInfo; public uint flags; }
    [StructLayout(LayoutKind.Sequential, Size = 64)] public struct MODE_INFO { public uint infoType; public uint id; public LUID adapterId; }
    [StructLayout(LayoutKind.Sequential)] public struct HEADER { public int type; public uint size; public LUID adapterId; public uint id; }
    [StructLayout(LayoutKind.Sequential)] public struct DPI_GET { public HEADER header; public int minScaleRel; public int curScaleRel; public int maxScaleRel; }
    [StructLayout(LayoutKind.Sequential)] public struct DPI_SET { public HEADER header; public int scaleRel; }

    [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint flags, out uint numPath, out uint numMode);
    [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint flags, ref uint numPath, [Out] PATH_INFO[] paths, ref uint numMode, [Out] MODE_INFO[] modes, IntPtr topology);
    [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(ref DPI_GET packet);
    [DllImport("user32.dll")] static extern int DisplayConfigSetDeviceInfo(ref DPI_SET packet);

    const uint QDC_ONLY_ACTIVE_PATHS = 2;
    // 拡大率の段階(%)。minScaleRel の位置が 100%
    static readonly int[] Steps = { 100, 125, 150, 175, 200, 225, 250, 300, 350, 400, 450, 500 };

    public static PATH_INFO[] GetPaths() {
        uint np, nm;
        int r = GetDisplayConfigBufferSizes(QDC_ONLY_ACTIVE_PATHS, out np, out nm);
        if (r != 0) throw new Exception("GetDisplayConfigBufferSizes: " + r);
        var paths = new PATH_INFO[np]; var modes = new MODE_INFO[nm];
        r = QueryDisplayConfig(QDC_ONLY_ACTIVE_PATHS, ref np, paths, ref nm, modes, IntPtr.Zero);
        if (r != 0) throw new Exception("QueryDisplayConfig: " + r);
        Array.Resize(ref paths, (int)np);
        return paths;
    }

    static DPI_GET Get(PATH_INFO p) {
        var g = new DPI_GET();
        g.header.type = -3; g.header.size = (uint)Marshal.SizeOf(typeof(DPI_GET));
        g.header.adapterId = p.sourceInfo.adapterId; g.header.id = p.sourceInfo.id;
        int r = DisplayConfigGetDeviceInfo(ref g);
        if (r != 0) throw new Exception("DisplayConfigGetDeviceInfo: " + r);
        return g;
    }

    // 今の拡大率(%)
    public static int GetPercent(PATH_INFO p) {
        var g = Get(p);
        int idx = g.curScaleRel - g.minScaleRel;
        return (idx >= 0 && idx < Steps.Length) ? Steps[idx] : -1;
    }

    // 100% にする
    public static void SetTo100(PATH_INFO p) {
        var g = Get(p);
        var s = new DPI_SET();
        s.header.type = -4; s.header.size = (uint)Marshal.SizeOf(typeof(DPI_SET));
        s.header.adapterId = p.sourceInfo.adapterId; s.header.id = p.sourceInfo.id;
        s.scaleRel = g.minScaleRel;
        int r = DisplayConfigSetDeviceInfo(ref s);
        if (r != 0) throw new Exception("DisplayConfigSetDeviceInfo: " + r);
    }
}
'@

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Read-YesNo([string]$Message) {
    while ($true) {
        $a = Read-Host "$Message (Y/N)"
        if ($a -match '^[yYｙＹ]$') { return $true }
        if ($a -match '^[nNｎＮ]$') { return $false }
    }
}

# 前のバージョンの「カスタム スケーリング」を外す(外したら $true)
function Remove-CustomScaling([string]$Root) {
    $key = "$Root\$DESKTOP"
    $p = Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
    if ($p -and $p.Win8DpiScaling -eq 1) {
        Remove-ItemProperty -LiteralPath $key -Name LogPixels -ErrorAction SilentlyContinue
        Set-ItemProperty -LiteralPath $key -Name Win8DpiScaling -Value 0 -Type DWord -ErrorAction Stop
        return $true
    }
    return $false
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== ディスプレイの拡大率を 100% にする ===' -ForegroundColor Cyan

$ng = $false
$needSignOut = $false

# 1. 今のユーザー: ディスプレイを1台ずつ 100% に
try {
    $paths = [KittingDpi]::GetPaths()
} catch {
    Write-Host "[NG] ディスプレイの情報を取れませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}
$n = 0
foreach ($p in $paths) {
    $n++
    try {
        $before = [KittingDpi]::GetPercent($p)
        [KittingDpi]::SetTo100($p)
        $after = [KittingDpi]::GetPercent($p)
        if ($after -eq 100) { Write-Host "[OK] ディスプレイ $n : $before% → 100%" -ForegroundColor Green }
        else { Write-Host "[NG] ディスプレイ $n : $before% のままです" -ForegroundColor Red; $ng = $true }
    } catch {
        Write-Host "[NG] ディスプレイ $n : $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}
try {
    if (Remove-CustomScaling 'HKCU:') {
        Write-Host '[OK] 前に入れた「カスタム スケーリング」を外しました(サインアウト後に反映)' -ForegroundColor Green
        $needSignOut = $true
    }
} catch {
    Write-Host "[NG] カスタム スケーリングを外せませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 2. 既定のユーザー: 今のユーザーのディスプレイごとの設定を写す
$hasPerMonitor = Test-Path -LiteralPath "HKCU:\$DESKTOP\PerMonitorSettings"
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        if ($hasPerMonitor) {
            reg.exe copy "HKCU\$DESKTOP\PerMonitorSettings" "HKU\$HIVE_NAME\$DESKTOP\PerMonitorSettings" /s /f | Out-Null
            if ($LASTEXITCODE -eq 0) { Write-Host '[OK] このあと初めてログオンするユーザーにも 100% を写しました' -ForegroundColor Green }
            else { Write-Host '[NG] 既定のユーザーに写せませんでした' -ForegroundColor Red; $ng = $true }
        } else {
            Write-Host '[NG] 今のユーザーのディスプレイごとの設定が見つからないので、既定のユーザーに写せませんでした' -ForegroundColor Red
            $ng = $true
        }
        [void](Remove-CustomScaling "Registry::HKEY_USERS\$HIVE_NAME")
    } catch {
        Write-Host "[NG] 既定のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

if ($needSignOut -and (Read-YesNo "`n今すぐサインアウトして反映しますか?(開いているものは保存してから)")) { logoff.exe }
if ($ng) { Exit-Script 1 }
Exit-Script 0

(ここまで Set-DisplayScale100.ps1)

============================================================
■ Set-DisplayNeverOff.ps1
============================================================

<#
.SYNOPSIS
    キッティング用(ノートPC): 電源接続時もバッテリー駆動時も「画面をオフにする」を「なし」にする。

.DESCRIPTION
    設定 →「システム」→「電源とバッテリー」→「画面とスリープ」の
    「電源接続時に画面をオフにする」「バッテリー駆動時に画面をオフにする」を「なし」にするのと同じ。
    今使っている電源プランに設定する(PC全体に効く)。スリープの設定は変えない。

.EXAMPLE
    .\Set-DisplayNeverOff.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
#>

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

# 今の「画面をオフにする」の時間(秒)を [AC, DC] で返す
function Get-DisplayTimeout {
    $out = powercfg /query SCHEME_CURRENT SUB_VIDEO VIDEOIDLE
    # 出力の最後の2つの 0x.. が「電源接続時」「バッテリー駆動時」の値
    $hex = @($out | Select-String -Pattern '0x[0-9a-fA-F]{8}' -AllMatches |
             ForEach-Object { $_.Matches } | ForEach-Object { $_.Value })
    if ($hex.Count -lt 2) { return $null }
    return @([Convert]::ToInt32($hex[-2], 16), [Convert]::ToInt32($hex[-1], 16))
}

function Format-Timeout($Sec) {
    if ($null -eq $Sec) { return '不明' }
    if ($Sec -eq 0) { return 'なし' }
    return "$([math]::Round($Sec / 60)) 分"
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== 画面をオフにしない(電源接続時・バッテリー駆動時) ===' -ForegroundColor Cyan

$plan = (powercfg /getactivescheme) -join ''
Write-Host "  電源プラン: $plan"
$before = Get-DisplayTimeout
Write-Host "  今の設定: 電源接続時 $(Format-Timeout $before[0]) / バッテリー駆動時 $(Format-Timeout $before[1])"
Write-Host '  → どちらも「なし」にします(スリープの設定は変えません)'


powercfg /change monitor-timeout-ac 0
$ac = $LASTEXITCODE
powercfg /change monitor-timeout-dc 0
$dc = $LASTEXITCODE

$after = Get-DisplayTimeout
Write-Host "`n  設定後: 電源接続時 $(Format-Timeout $after[0]) / バッテリー駆動時 $(Format-Timeout $after[1])"
if ($ac -eq 0 -and $dc -eq 0 -and $after -and $after[0] -eq 0 -and $after[1] -eq 0) {
    Write-Host '[OK] どちらも「なし」にしました' -ForegroundColor Green
    Exit-Script 0
} else {
    Write-Host '[NG] 設定できませんでした' -ForegroundColor Red
    Exit-Script 1
}

(ここまで Set-DisplayNeverOff.ps1)

============================================================
■ Set-FirstLogonPrivacy.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: 初回ログオン時のプライバシー設定ウィザードと「こんにちは」アニメーションを出さず、
    ウィザードの各項目をオフにする(手作業でウィザードの項目を全部オフにしたのと同じ状態)。

.DESCRIPTION
    各項目は、設定画面でオフにしたときと同じ場所に書く。会社の管理用の設定(ポリシー)は使わないので、
    設定画面に「組織によって管理されています」は出ず、使う人があとから変えられる。

    | 項目                         | 設定 | 範囲 |
    | プライバシー設定ウィザード     | 出さない | PC全体 |
    | 「こんにちは」アニメーション   | 出さない | PC全体 |
    | 位置情報                     | オフ | PC全体 |
    | デバイスの検索               | オフ | PC全体 |
    | 診断データ                   | 必須のみ | PC全体 |
    | 手書き入力とタイピングの改善   | オフ | ユーザーごと |
    | 広告ID                       | オフ | ユーザーごと |
    | エクスペリエンスの調整        | オフ | ユーザーごと |

    ユーザーごとの分は、今のユーザーと既定のユーザー(このあと初めてログオンするユーザー全員)の2か所に書く。
    前のバージョンで書いた管理用の設定(ポリシー)が残っていれば消す。

.EXAMPLE
    .\Set-FirstLogonPrivacy.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$POL = 'HKLM:\SOFTWARE\Policies\Microsoft'

# PC全体(キー, 名前, 値, 種類, 説明)
$MACHINE = @(
    @("$POL\Windows\OOBE", 'DisablePrivacyExperience', 1, 'DWord', 'プライバシー設定ウィザードを出さない'),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System', 'EnableFirstLogonAnimation', 0, 'DWord', '「こんにちは」アニメーションを出さない'),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location', 'Value', 'Deny', 'String', '位置情報をオフ'),
    @('HKLM:\SOFTWARE\Microsoft\MdmCommon\SettingValues', 'LocationSyncEnabled', 0, 'DWord', 'デバイスの検索をオフ'),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection', 'AllowTelemetry', 1, 'DWord', '診断データを必須のみ'),
    @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection', 'MaxTelemetryAllowed', 1, 'DWord', '(診断データ: 必須のみ)')
)

# ユーザーごと(HKCU からの相対キー, 名前, 値, 説明)
$USER = @(
    @('Software\Microsoft\Input\TIPC', 'Enabled', 0, '手書き入力とタイピングの改善をオフ'),
    @('Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo', 'Enabled', 0, '広告IDをオフ'),
    @('Software\Microsoft\Windows\CurrentVersion\Privacy', 'TailoredExperiencesWithDiagnosticDataEnabled', 0, 'エクスペリエンスの調整をオフ')
)

# 前のバージョンで書いた管理用の設定(残っていれば消す)
$OLD_MACHINE_POLICIES = @(
    @("$POL\Windows\LocationAndSensors", 'DisableLocation'),
    @("$POL\FindMyDevice", 'AllowFindMyDevice'),
    @("$POL\Windows\DataCollection", 'AllowTelemetry'),
    @("$POL\InputPersonalization", 'AllowInputPersonalization'),
    @("$POL\Windows\AdvertisingInfo", 'DisabledByGroupPolicy')
)
$OLD_USER_POLICY = @('Software\Policies\Microsoft\Windows\CloudContent', 'DisableTailoredExperiencesWithDiagnosticData')

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Set-RegValue([string]$Key, [string]$Name, $Value, [string]$Type) {
    if (-not (Test-Path -LiteralPath $Key)) { New-Item -Path $Key -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    Set-ItemProperty -LiteralPath $Key -Name $Name -Value $Value -Type $Type -ErrorAction Stop
}

function Set-UserValues([string]$Root, [string]$Label) {
    foreach ($u in $USER) {
        try {
            Set-RegValue "$Root\$($u[0])" $u[1] $u[2] 'DWord'
            Write-Host "[OK] $($u[3])($Label)" -ForegroundColor Green
        } catch {
            Write-Host "[NG] $($u[3])($Label): $($_.Exception.Message)" -ForegroundColor Red
            $script:ng = $true
        }
    }
    Remove-ItemProperty -LiteralPath "$Root\$($OLD_USER_POLICY[0])" -Name $OLD_USER_POLICY[1] -ErrorAction SilentlyContinue
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== 初回ログオンのウィザードとプライバシー設定 ===' -ForegroundColor Cyan

$script:ng = $false

# 1. 前のバージョンの管理用の設定を消す
foreach ($o in $OLD_MACHINE_POLICIES) {
    Remove-ItemProperty -LiteralPath $o[0] -Name $o[1] -ErrorAction SilentlyContinue
}

# 2. PC全体
foreach ($m in $MACHINE) {
    try {
        Set-RegValue $m[0] $m[1] $m[2] $m[3]
        if (-not $m[4].StartsWith('(')) { Write-Host "[OK] $($m[4])" -ForegroundColor Green }
    } catch {
        Write-Host "[NG] $($m[4]): $($_.Exception.Message)" -ForegroundColor Red
        $script:ng = $true
    }
}

# 3. ユーザーごと(今のユーザー)
Set-UserValues 'HKCU:' "今のユーザー: $env:USERNAME"

# 4. ユーザーごと(既定のユーザー)
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $script:ng = $true
} else {
    try {
        Set-UserValues "Registry::HKEY_USERS\$HIVE_NAME" 'このあと初めてログオンするユーザー'
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

Write-Host "`n確認: 設定 →「プライバシーとセキュリティ」で、各項目がオフになっていればOK(「組織によって管理されています」は出ない)。" -ForegroundColor Cyan
Write-Host '反映されないときは再起動してください。' -ForegroundColor Cyan
if ($script:ng) { Exit-Script 1 }
Exit-Script 0

(ここまで Set-FirstLogonPrivacy.ps1)

============================================================
■ Set-TaskbarSearchHidden.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: タスクバーの検索(検索ボックス / 検索アイコン)を非表示にする。

.DESCRIPTION
    タスクバーを右クリック →「タスクバーの設定」→「検索」を「非表示」にするのと同じ。
    使う人はあとから設定画面で戻せる(固定はしない)。
    ユーザーごとの設定なので、次の2か所に書き込む。
      - 今ログオンしているユーザー(エクスプローラーを再起動してすぐ反映)
      - 既定のユーザー(C:\Users\Default)… このあと初めてログオンするユーザー全員に引き継がれる

.EXAMPLE
    .\Set-TaskbarSearchHidden.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$SEARCH_KEY  = 'Software\Microsoft\Windows\CurrentVersion\Search'
$HIDDEN      = 0   # 0 = 非表示 / 1 = 検索アイコンのみ / 2 = 検索ボックス / 3 = 検索アイコンとラベル

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Set-SearchHidden([string]$Key) {
    if (-not (Test-Path -LiteralPath $Key)) { New-Item -Path $Key -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    Set-ItemProperty -LiteralPath $Key -Name SearchboxTaskbarMode -Value $HIDDEN -Type DWord -ErrorAction Stop
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== タスクバーの検索を非表示にする ===' -ForegroundColor Cyan
Write-Host "  書き込み先1: 今のユーザー($env:USERNAME)"
Write-Host '  書き込み先2: 既定のユーザー(このあと初めてログオンするユーザー全員)'

$ng = $false

# 1. 今のユーザー
try {
    Set-SearchHidden "HKCU:\$SEARCH_KEY"
    # 自分のセッションのエクスプローラーだけ再起動して反映する(自動で立ち上がり直す)
    $mySession = (Get-Process -Id $PID).SessionId
    Get-Process explorer -ErrorAction SilentlyContinue |
        Where-Object SessionId -eq $mySession | Stop-Process -Force -ErrorAction SilentlyContinue
    Write-Host "[OK] 今のユーザー($env:USERNAME)の検索を非表示にしました" -ForegroundColor Green
} catch {
    Write-Host "[NG] 今のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 2. 既定のユーザー
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        Set-SearchHidden "Registry::HKEY_USERS\$HIVE_NAME\$SEARCH_KEY"
        Write-Host '[OK] 既定のユーザーの検索を非表示にしました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] 既定のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

if ($ng) { Exit-Script 1 }
Exit-Script 0

(ここまで Set-TaskbarSearchHidden.ps1)

============================================================
■ Set-StartMenuList.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: スタートメニューの「すべて」(すべてのアプリ)を一覧表示にする。

.DESCRIPTION
    スタート →「すべて」の右上の表示切り替えで「一覧」を選ぶのと同じ。
    ユーザーごとの設定なので、次の2か所に書き込む。
      - 今ログオンしているユーザー(すぐにスタートメニューを再起動して反映)
      - 既定のユーザー(C:\Users\Default)… このあと初めてログオンするユーザー全員に引き継がれる

.EXAMPLE
    .\Set-StartMenuList.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$START_KEY   = 'Software\Microsoft\Windows\CurrentVersion\Start'
$VIEW_LIST   = 2   # 0 = カテゴリ / 1 = グリッド / 2 = 一覧

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Set-ViewMode([string]$Key) {
    if (-not (Test-Path -LiteralPath $Key)) { New-Item -Path $Key -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    Set-ItemProperty -LiteralPath $Key -Name AllAppsViewMode -Value $VIEW_LIST -Type DWord -ErrorAction Stop
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== スタートメニューの「すべて」を一覧表示にする ===' -ForegroundColor Cyan
Write-Host "  書き込み先1: 今のユーザー($env:USERNAME)"
Write-Host '  書き込み先2: 既定のユーザー(このあと初めてログオンするユーザー全員)'

$ng = $false

# 1. 今のユーザー
try {
    Set-ViewMode "HKCU:\$START_KEY"
    # 自分のセッションのスタートメニューだけ再起動して反映する
    $mySession = (Get-Process -Id $PID).SessionId
    Get-Process StartMenuExperienceHost -ErrorAction SilentlyContinue |
        Where-Object SessionId -eq $mySession | Stop-Process -Force -ErrorAction SilentlyContinue
    Write-Host "[OK] 今のユーザー($env:USERNAME)を一覧表示にしました" -ForegroundColor Green
} catch {
    Write-Host "[NG] 今のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 2. 既定のユーザー
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        Set-ViewMode "Registry::HKEY_USERS\$HIVE_NAME\$START_KEY"
        Write-Host '[OK] 既定のユーザーを一覧表示にしました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] 既定のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

if ($ng) { Exit-Script 1 }
Exit-Script 0

(ここまで Set-StartMenuList.ps1)

============================================================
■ Install-AdobeReader.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: Adobe Acrobat Reader (64bit) を winget でサイレントインストールする。

.EXAMPLE
    .\Install-AdobeReader.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。インターネット接続が必要。
    PC全体(全ユーザー)に入れる。
#>

$PACKAGE_ID = 'Adobe.Acrobat.Reader.64-bit'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== Adobe Acrobat Reader のインストール ===' -ForegroundColor Cyan

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host 'winget が見つかりません。Microsoft Store で「アプリ インストーラー」を更新してから、もう一度実行してください。' -ForegroundColor Red
    Exit-Script 1
}

# 既に入っているか確認
winget list --id $PACKAGE_ID -e --accept-source-agreements | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host '[SKIP] Adobe Acrobat Reader は既に入っています' -ForegroundColor Yellow
    winget list --id $PACKAGE_ID -e
    Exit-Script 0
}


Write-Host 'インストール中です(数分かかります)...'
winget install --id $PACKAGE_ID -e --scope machine --silent --accept-package-agreements --accept-source-agreements

if ($LASTEXITCODE -eq 0) {
    Write-Host '[OK] Adobe Acrobat Reader をインストールしました' -ForegroundColor Green
    winget list --id $PACKAGE_ID -e
    Exit-Script 0
} else {
    Write-Host "[NG] インストールに失敗しました(終了コード: $LASTEXITCODE)" -ForegroundColor Red
    Write-Host '     インターネットにつながっているか確認してください。' -ForegroundColor Red
    Exit-Script 1
}

(ここまで Install-AdobeReader.ps1)

============================================================
■ Set-BlankScreenSaver.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: スクリーンセーバーを「ブランク」15分、再開時にログオン画面に戻る設定にする。

.DESCRIPTION
    スクリーンセーバーはユーザーごとの設定なので、次の2か所に書き込む。
      - 今ログオンしているユーザー
      - 既定のユーザー(C:\Users\Default)… このあと初めてログオンするユーザー全員に引き継がれる

.EXAMPLE
    .\Set-BlankScreenSaver.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に実行すること(ログオン済みのユーザーには効かない)。
#>

$TIMEOUT_SEC = 900   # 15分
$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'

$values = [ordered]@{
    'SCRNSAVE.EXE'        = 'C:\Windows\system32\scrnsave.scr'   # ブランク
    'ScreenSaveActive'    = '1'
    'ScreenSaveTimeOut'   = "$TIMEOUT_SEC"
    'ScreenSaverIsSecure' = '1'                                  # 再開時にログオン画面に戻る
}

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Set-ScreenSaverValues([string]$KeyPath) {
    if (-not (Test-Path -LiteralPath $KeyPath)) { New-Item -Path $KeyPath -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    foreach ($name in $values.Keys) {
        Set-ItemProperty -Path $KeyPath -Name $name -Value $values[$name] -Type String -ErrorAction Stop
    }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== スクリーンセーバー(ブランク 15分・ロックあり) ===' -ForegroundColor Cyan
Write-Host "  書き込み先1: 今のユーザー($env:USERNAME)"
Write-Host '  書き込み先2: 既定のユーザー(このあと初めてログオンするユーザー全員)'

$ng = $false

# 1. 今のユーザー
try {
    Set-ScreenSaverValues 'HKCU:\Control Panel\Desktop'
    Write-Host "[OK] 今のユーザー($env:USERNAME)に設定しました" -ForegroundColor Green
} catch {
    Write-Host "[NG] 今のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 2. 既定のユーザー(NTUSER.DAT を一時的に読み込んで書き込む)
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        Set-ScreenSaverValues "Registry::HKEY_USERS\$HIVE_NAME\Control Panel\Desktop"
        Write-Host '[OK] 既定のユーザーに設定しました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] 既定のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    } finally {
        # 開いたままだと閉じられないので、参照を消してから閉じる
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

# 3. 確認
Write-Host "`n--- 今のユーザーの値 ---"
Get-ItemProperty 'HKCU:\Control Panel\Desktop' | Select-Object @($values.Keys) | Format-List

if ($ng) { Exit-Script 1 }
Write-Host '反映はサインアウト/サインイン後です。' -ForegroundColor Cyan
Exit-Script 0

(ここまで Set-BlankScreenSaver.ps1)

============================================================
■ Set-TaskbarPins.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: タスクバーのピン留めをエクスプローラーとEdgeだけにする(このあと初めてログオンするユーザー)。

.DESCRIPTION
    タスクバーの内容を書いたXMLを、既定のユーザーの LayoutModification.xml として置く。
    このあと初めてログオンしたユーザーのタスクバーが、エクスプローラーとEdgeだけになる。
    手作業でピン留めを外したのと同じで、管理用の設定(ポリシー)は残さないので、使う人はあとから自由にピン留めを変えられる。
    前のバージョンで入れたポリシー(StartLayoutFile / LockedStartLayout)が残っていれば消す。
    既にログオンしたことのあるユーザーには効かない(そのユーザーは手作業で外す)。

.EXAMPLE
    .\Set-TaskbarPins.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    反映はサインアウト/サインイン後(または再起動後)。
#>

$OLD_XML    = 'C:\ProgramData\Kitting\taskbar.xml'
$POLICY_KEY = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer'
$DEFAULT_LAYOUT = 'C:\Users\Default\AppData\Local\Microsoft\Windows\Shell\LayoutModification.xml'

# PinListPlacement="Replace" … 既定のピン留めを消して、このリストだけにする
$xml = @'
<?xml version="1.0" encoding="utf-8"?>
<LayoutModificationTemplate
    xmlns="http://schemas.microsoft.com/Start/2014/LayoutModification"
    xmlns:defaultlayout="http://schemas.microsoft.com/Start/2014/FullDefaultLayout"
    xmlns:start="http://schemas.microsoft.com/Start/2014/StartLayout"
    xmlns:taskbar="http://schemas.microsoft.com/Start/2014/TaskbarLayout"
    Version="1">
  <CustomTaskbarLayoutCollection PinListPlacement="Replace">
    <defaultlayout:TaskbarLayout>
      <taskbar:TaskbarPinList>
        <taskbar:DesktopApp DesktopApplicationID="Microsoft.Windows.Explorer" />
        <taskbar:DesktopApp DesktopApplicationID="MSEdge" />
      </taskbar:TaskbarPinList>
    </defaultlayout:TaskbarLayout>
  </CustomTaskbarLayoutCollection>
</LayoutModificationTemplate>
'@

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== タスクバーをエクスプローラーとEdgeだけにする ===' -ForegroundColor Cyan

try {
    # 既定のユーザーに置く(前からあるファイルは .bak として残す)
    $shellDir = Split-Path $DEFAULT_LAYOUT
    New-Item -Path $shellDir -ItemType Directory -Force -ErrorAction Stop | Out-Null
    if ((Test-Path $DEFAULT_LAYOUT) -and -not (Test-Path "$DEFAULT_LAYOUT.bak")) {
        Copy-Item $DEFAULT_LAYOUT "$DEFAULT_LAYOUT.bak" -ErrorAction Stop
    }
    $xml | Set-Content -Path $DEFAULT_LAYOUT -Encoding UTF8 -ErrorAction Stop
    Write-Host "[OK] 既定のユーザーに置きました: $DEFAULT_LAYOUT" -ForegroundColor Green
} catch {
    Write-Host "[NG] 設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 前のバージョンのポリシーが残っていれば消す(このスクリプトが入れたものだけ)
$old = Get-ItemProperty -LiteralPath $POLICY_KEY -ErrorAction SilentlyContinue
if ($old -and $old.StartLayoutFile -eq $OLD_XML) {
    Remove-ItemProperty -LiteralPath $POLICY_KEY -Name StartLayoutFile, LockedStartLayout -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $OLD_XML -Force -ErrorAction SilentlyContinue
    Write-Host '[OK] 前のバージョンで入れたポリシーを消しました' -ForegroundColor Green
}

Write-Host "`nこのあと初めてログオンしたユーザーのタスクバーが、エクスプローラーとEdgeだけになります。" -ForegroundColor Cyan
Write-Host '既にログオンしたことのあるユーザーには効きません。' -ForegroundColor Cyan
Exit-Script 0

(ここまで Set-TaskbarPins.ps1)

============================================================
■ Install-Office.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: Office(64bit、日本語)を Office展開ツールでサイレントインストールする。

.DESCRIPTION
    ライセンスの種類を聞いて、設定ファイル(Office-configuration.xml)を作り、
    setup.exe /configure で画面を出さずにインストールする。

.EXAMPLE
    .\Install-Office.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。インターネット接続が必要。
    Office展開ツールの setup.exe を、このスクリプトと同じフォルダに置いておくこと。
#>

$SETUP_EXE  = Join-Path $PSScriptRoot 'setup.exe'
$CONFIG_XML = Join-Path $PSScriptRoot 'Office-configuration.xml'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== Office のインストール(64bit・日本語) ===' -ForegroundColor Cyan

if (-not (Test-Path $SETUP_EXE)) {
    Write-Host "setup.exe が見つかりません: $SETUP_EXE" -ForegroundColor Red
    Write-Host 'Microsoftのサイトで「Office 展開ツール」をダウンロードして実行し、' -ForegroundColor Red
    Write-Host '出てきた setup.exe をこのスクリプトと同じフォルダに置いてください。' -ForegroundColor Red
    Exit-Script 1
}

# 1. ライセンスの種類
Write-Host "`nライセンスの種類を選んでください(Wordの「ファイル」→「アカウント」に製品名が出ています)"
Write-Host '  1: Microsoft 365 Apps for business / Business Standard / Premium'
Write-Host '  2: Microsoft 365 E3 / E5 など(エンタープライズ)'
Write-Host '  3: Office LTSC 2024(買い切りのボリュームライセンス)'
while ($true) {
    $choice = (Read-Host '番号').Trim()
    if ($choice -in '1', '2', '3') { break }
}

$pidKey = ''
switch ($choice) {
    '1' { $productId = 'O365BusinessRetail'; $channel = 'Current';         $label = 'Microsoft 365 Business' }
    '2' { $productId = 'O365ProPlusRetail';  $channel = 'Current';         $label = 'Microsoft 365 エンタープライズ' }
    '3' { $productId = 'ProPlus2024Volume';  $channel = 'PerpetualVL2024'; $label = 'Office LTSC 2024'
          $pidKey = (Read-Host 'プロダクトキー(MAKキー。KMSで認証する場合はEnterだけ)').Trim() }
}

$pidAttr = if ($pidKey) { " PIDKEY=`"$pidKey`"" } else { '' }

# 2. 設定ファイルの中身
#   OfficeClientEdition="64" … 64ビット
#   MigrateArch="TRUE"       … 32ビット版が入っていたら64ビットに入れ替える
#   ExcludeApp               … 入れないアプリ(Teams、OneDrive、OneDrive for Business の古い同期アプリ)
#   RemoveMSI                … 古いMSI版のOfficeを消す
#   Display Level="None"     … 画面を出さない
#   FORCEAPPSHUTDOWN         … Officeが開いていても強制的に閉じて進める
$xml = @"
<Configuration>
  <Add OfficeClientEdition="64" Channel="$channel" MigrateArch="TRUE">
    <Product ID="$productId"$pidAttr>
      <Language ID="ja-jp" />
      <ExcludeApp ID="Teams" />
      <ExcludeApp ID="Groove" />
      <ExcludeApp ID="OneDrive" />
    </Product>
  </Add>
  <RemoveMSI />
  <Updates Enabled="TRUE" Channel="$channel" />
  <Display Level="None" AcceptEULA="TRUE" />
  <Property Name="FORCEAPPSHUTDOWN" Value="TRUE" />
</Configuration>
"@

# 3. 確認
Write-Host "`n--- この内容でインストールします ---" -ForegroundColor Cyan
Write-Host "  製品: $label($productId)"
Write-Host '  64ビット / 日本語 / 画面なし / Teams・OneDriveは入れない / 古いOfficeは消す / 自動更新あり'
if ($pidKey) { Write-Host '  プロダクトキー: 入力あり' }
Write-Host '  ※ 開いているOfficeは強制的に閉じます'

# 4. 設定ファイルを書いて実行
$xml | Set-Content -Path $CONFIG_XML -Encoding UTF8
Write-Host "設定ファイルを作成しました: $CONFIG_XML"
Write-Host 'インストール中です(ダウンロードがあるので10分以上かかることがあります)...'

$p = Start-Process -FilePath $SETUP_EXE -ArgumentList '/configure', "`"$CONFIG_XML`"" -Wait -PassThru

# プロダクトキーをファイルに残さない
if ($pidKey) { Remove-Item $CONFIG_XML -ErrorAction SilentlyContinue }

if ($p.ExitCode -eq 0) {
    Write-Host '[OK] Office をインストールしました' -ForegroundColor Green
    Exit-Script 0
} else {
    Write-Host "[NG] インストールに失敗しました(終了コード: $($p.ExitCode))" -ForegroundColor Red
    Write-Host "     ログ: $env:TEMP と C:\Windows\Temp の中の、PC名で始まる .log ファイル" -ForegroundColor Red
    Exit-Script 1
}

(ここまで Install-Office.ps1)

============================================================
■ Install-ESET.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: ESET Endpoint Security を MSI でサイレントインストールし、ライセンスキーで認証する。

.DESCRIPTION
    1. MSI を探す(このスクリプトと同じフォルダの ees_nt64.msi など。無ければ場所を聞く)
    2. ライセンスキーを聞く(Enterだけなら認証はあとで手で行う)
    3. Y を押したときだけ、画面を出さずに日本語でインストールする(自動では再起動しない)

.EXAMPLE
    .\Install-ESET.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。認証にはインターネット接続が必要。
    MSI は ESET のサイトから「ESET Endpoint Security」の 64bit 版(ees_nt64.msi)をダウンロードしておく。
    ほかのウイルス対策ソフト(Windows セキュリティ以外)が入っていれば、先にアンインストールしておく。
#>

$LOG_PATH = 'C:\ProgramData\Kitting\eset_install.log'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Read-YesNo([string]$Message) {
    while ($true) {
        $a = Read-Host "$Message (Y/N)"
        if ($a -match '^[yYｙＹ]$') { return $true }
        if ($a -match '^[nNｎＮ]$') { return $false }
    }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== ESET Endpoint Security のインストール ===' -ForegroundColor Cyan

# 既に入っているか
$installed = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like 'ESET Endpoint*' }
if ($installed) {
    Write-Host "[SKIP] 既に入っています: $($installed.DisplayName) $($installed.DisplayVersion)" -ForegroundColor Yellow
    Exit-Script 0
}

# 1. MSI
$msi = Get-ChildItem -Path $PSScriptRoot -Filter 'ees_nt*.msi' -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
while (-not $msi) {
    $p = (Read-Host 'ESET の MSI ファイルの場所(例: C:\Install\ees_nt64.msi。Enterだけで中止)').Trim().Trim('"')
    if (-not $p) { Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow; Exit-Script 0 }
    if ((Test-Path $p) -and $p -like '*.msi') { $msi = (Resolve-Path $p).Path }
    else { Write-Host '  MSI ファイルが見つかりません。' -ForegroundColor Yellow }
}

# 2. ライセンスキー
while ($true) {
    $key = (Read-Host 'ライセンスキー(XXXX-XXXX-XXXX-XXXX-XXXX。Enterだけなら認証はあとで)').Trim().ToUpper()
    if (-not $key -or $key -match '^[A-Z0-9]{4}(-[A-Z0-9]{4}){4}$') { break }
    Write-Host '  形が違います。4文字ずつハイフンで区切った20文字で入力してください。' -ForegroundColor Yellow
}

Write-Host "`n--- この内容でインストールします ---" -ForegroundColor Cyan
Write-Host "  MSI: $msi"
if ($key) { Write-Host "  ライセンスキー: $key(インストールと一緒に認証)" }
else      { Write-Host '  ライセンスキー: なし(インストール後に画面から認証)' }
Write-Host '  日本語 / 画面なし / 自動では再起動しない'

# 3. インストール
New-Item -Path (Split-Path $LOG_PATH) -ItemType Directory -Force | Out-Null
$msiArgs = @(
    '/i', "`"$msi`"",
    '/qn',
    '/l*v', "`"$LOG_PATH`"",
    'PRODUCT_LANG=1041',
    'PRODUCT_LANG_CODE=ja-jp',
    'REBOOT_WHEN_NEEDED=0'
)
if ($key) { $msiArgs += "ACTIVATION_DATA=key:$key" }

Write-Host 'インストール中です(数分かかります。画面は出ません)...'
$p = Start-Process -FilePath msiexec.exe -ArgumentList $msiArgs -Wait -PassThru
$code = $p.ExitCode

switch ($code) {
    0 {
        Write-Host '[OK] ESET Endpoint Security をインストールしました' -ForegroundColor Green
        $ok = $true; $reboot = $false
    }
    3010 {
        Write-Host '[OK] ESET Endpoint Security をインストールしました(再起動が必要です)' -ForegroundColor Green
        $ok = $true; $reboot = $true
    }
    default {
        Write-Host "[NG] インストールに失敗しました(終了コード: $code)" -ForegroundColor Red
        Write-Host "     ログ: $LOG_PATH" -ForegroundColor Red
        Write-Host '     ※ ログにはライセンスキーが書かれていることがあるので、見終わったら消してください' -ForegroundColor Red
        Exit-Script 1
    }
}

# うまくいったらログは消す(ライセンスキーが残らないように)
Remove-Item $LOG_PATH -Force -ErrorAction SilentlyContinue

if (-not $key) {
    Write-Host 'ESET の画面を開いて、ライセンスキーで認証してください。' -ForegroundColor Cyan
} else {
    Write-Host 'ESET の画面を開いて、認証済みになっているか確認してください。' -ForegroundColor Cyan
}

if ($reboot -and (Read-YesNo "`n今すぐ再起動しますか?")) { Restart-Computer -Force }
Exit-Script 0

(ここまで Install-ESET.ps1)

============================================================
■ Install-DocuWorks8.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: DocuWorks 8 をサイレントインストールする。

.DESCRIPTION
    DocuWorks のインストール媒体(Setup.exe のあるフォルダ)を一時フォルダにコピーし、
    そこにサイレントインストール用の dw.ini を書いて Setup.exe を実行する。
    元の媒体(共有フォルダなど)は書き換えない。終わったら一時フォルダは消す(シリアル番号を残さない)。

.EXAMPLE
    .\Install-DocuWorks8.ps1

.EXAMPLE
    .\Install-DocuWorks8.ps1 -SourcePath '\\fileserver\soft\DocuWorks8'

.NOTES
    管理者として開いたPowerShellで実行すること。
    dw.ini の書き方は DocuWorks の管理者向けヘルプ「インストールのカスタマイズ」による。
#>
param(
    [string]$SourcePath = ''
)

$WORK_DIR = 'C:\ProgramData\Kitting\DocuWorks8_setup'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== DocuWorks 8 のインストール ===' -ForegroundColor Cyan

# 1. インストール媒体の場所
while ($true) {
    if (-not $SourcePath) {
        $SourcePath = (Read-Host 'Setup.exe のあるフォルダ(共有フォルダも可)').Trim().Trim('"')
    }
    if ($SourcePath -and (Test-Path (Join-Path $SourcePath 'Setup.exe'))) { break }
    Write-Host "  $SourcePath に Setup.exe がありません。" -ForegroundColor Yellow
    $SourcePath = ''
}

# 2. シリアル番号など
while ($true) {
    $serial = (Read-Host 'シリアル番号(DocuWorks 8 正規版は DW23-A2 で始まる。Enterだけならトライアル版)').Trim()
    if (-not $serial -or $serial -match '^[A-Za-z0-9-]+$') { break }
    Write-Host '  英数字とハイフンだけで入力してください。' -ForegroundColor Yellow
}
$owner = (Read-Host '使用者名(Enterで省略)').Trim()
$org   = (Read-Host '会社名(Enterで省略)').Trim()

# 3. dw.ini の中身(Unicodeで保存する決まり)
$userInfo = "[UserInfo]`r`n"
if ($serial) { $userInfo += "SerialNumber=$serial`r`n" }
if ($owner)  { $userInfo += "Owner=$owner`r`n" }
if ($org)    { $userInfo += "Organization=$org`r`n" }

$ini = @"
[Install]
SilentInstall=Y

[Language]
LID=1041

$userInfo
"@

Write-Host "`n--- この内容でインストールします ---" -ForegroundColor Cyan
Write-Host "  媒体: $SourcePath"
Write-Host "  シリアル番号: $(if ($serial) { $serial } else { 'なし(トライアル版)' })"
Write-Host "  使用者名: $owner  会社名: $org"
Write-Host '  日本語 / 画面なし'

# 4. 媒体を一時フォルダにコピーして dw.ini を書く
try {
    if (Test-Path $WORK_DIR) { Remove-Item $WORK_DIR -Recurse -Force -ErrorAction Stop }
    Write-Host 'インストール媒体をコピーしています...'
    Copy-Item -Path $SourcePath -Destination $WORK_DIR -Recurse -ErrorAction Stop
    $ini | Set-Content -Path (Join-Path $WORK_DIR 'dw.ini') -Encoding Unicode -ErrorAction Stop
} catch {
    Write-Host "[NG] 準備に失敗しました: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 5. 実行
Write-Host 'インストール中です(数分かかります。画面は出ません)...'
$p = Start-Process -FilePath (Join-Path $WORK_DIR 'Setup.exe') -WorkingDirectory $WORK_DIR -Wait -PassThru
$code = $p.ExitCode

# 6. 一時フォルダを消す(シリアル番号を残さない)
Remove-Item $WORK_DIR -Recurse -Force -ErrorAction SilentlyContinue

# 7. 確認(アンインストール一覧から探す)
$found = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
                          'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -like '*DocuWorks*' } |
    Select-Object DisplayName, DisplayVersion

Write-Host "`nSetup.exe の終了コード: $code"
if ($found) {
    Write-Host '[OK] 入っているもの:' -ForegroundColor Green
    $found | Format-Table -AutoSize | Out-Host
    Write-Host 'ライセンス認証がまだなら、スタート →「ライセンス管理画面」から認証してください。' -ForegroundColor Cyan
    Write-Host '(認証できるのは 8.0.13 以降。古い版は認証サーバーが終了しています)' -ForegroundColor Cyan
    Exit-Script 0
} else {
    Write-Host '[NG] DocuWorks がアンインストール一覧に見つかりません。' -ForegroundColor Red
    Write-Host '     再起動待ちの可能性もあるので、再起動してから「アプリ」の一覧も見てください。' -ForegroundColor Red
    Exit-Script 1
}

(ここまで Install-DocuWorks8.ps1)

============================================================
■ Add-TrustedSites.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: TrustedSites.txt に書いたサイトを「信頼済みサイト」に追加し、
    「このゾーンのサイトにはすべてサーバーの確認 (https:) を必要とする」のチェックを外す。

.DESCRIPTION
    インターネットオプション →「セキュリティ」→「信頼済みサイト」→「サイト」で登録するのと同じ設定。
    ユーザーごとの設定なので、次の2か所に書き込む。
      - 今ログオンしているユーザー
      - 既定のユーザー(C:\Users\Default)… このあと初めてログオンするユーザー全員に引き継がれる

.EXAMPLE
    .\Add-TrustedSites.ps1

.EXAMPLE
    .\Add-TrustedSites.ps1 -ListPath .\TrustedSites_営業部.txt

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に実行すること(ログオン済みのユーザーには、そのユーザーで実行する)。
#>
param(
    [string]$ListPath = (Join-Path $PSScriptRoot 'TrustedSites.txt')
)

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$ZONE_TRUSTED = 2
$FLAG_REQUIRE_HTTPS = 0x4   # 「サーバーの確認 (https:) を必要とする」のチェック

# 信頼済みサイトのセキュリティレベル(中高)
#   高 = 0x12000 / 中高 = 0x11500 / 中 = 0x11000(Windowsの既定) / 中低 = 0x10500 / 低 = 0x10000
$LEVEL_VALUE    = 0x11500
$LEVEL_TEMPLATE = 'MedHigh'   # 高 = High / 中高 = MedHigh / 中 = Medium / 中低 = MedLow / 低 = Low
$LEVEL_LABEL    = '中高'

# .co.jp などは後ろ3つを「ドメイン」として扱う
$SECOND_LEVEL = 'co|or|ne|ac|go|gr|ed|lg|ad|com|net|org|gov|edu'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

# 1行を「スキーム」と「ホスト」に分ける
function ConvertTo-Site([string]$Line) {
    # about:blank などは Domains\blank に「about」という名前で入る(画面で登録したときと同じ)
    if ($Line -match '^about:(.+)$') {
        return [pscustomobject]@{ Text = $Line; Scheme = 'about'; Kind = 'Domain'; Domain = $Matches[1].ToLower(); Sub = '' }
    }

    $scheme = '*'
    $hostName = $Line
    if ($Line -match '^(https?)://(.+)$') {
        $scheme = $Matches[1].ToLower()
        $hostName = $Matches[2]
    }
    $hostName = ($hostName -split '[/:]')[0].ToLower()   # パスやポート番号は外す
    if (-not $hostName) { return $null }

    if ($hostName -match '^\d{1,3}(\.\d{1,3}){3}$') {
        return [pscustomobject]@{ Text = $Line; Scheme = $scheme; Kind = 'IP'; Domain = $hostName; Sub = '' }
    }

    $labels = $hostName.Split('.')
    $n = 2
    if ($labels.Count -ge 3 -and $labels[-1].Length -eq 2 -and $labels[-2] -match "^($SECOND_LEVEL)$") { $n = 3 }
    if ($labels.Count -lt $n) { $n = $labels.Count }
    $domain = ($labels[-$n..-1]) -join '.'
    $sub = if ($labels.Count -gt $n) { ($labels[0..($labels.Count - $n - 1)]) -join '.' } else { '' }
    return [pscustomobject]@{ Text = $Line; Scheme = $scheme; Kind = 'Domain'; Domain = $domain; Sub = $sub }
}

# 1人分(HKCU か 既定のユーザー)に書き込む
# 値の名前の * (http と https の両方)がワイルドカード扱いされないよう New-ItemProperty で書く
function Set-TrustedSites([string]$Root, $Sites) {
    $base = "$Root\Software\Microsoft\Windows\CurrentVersion\Internet Settings"

    # 先に「サーバーの確認 (https:) を必要とする」のチェックを外す(画面の手順と同じ順番)
    $zoneKey = "$base\Zones\$ZONE_TRUSTED"
    if (-not (Test-Path -LiteralPath $zoneKey)) { New-Item -Path $zoneKey -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
    $flags = (Get-ItemProperty -Path $zoneKey -Name Flags -ErrorAction SilentlyContinue).Flags
    if ($null -eq $flags) { $flags = 0x47 }   # Windows の既定値
    Set-ItemProperty -Path $zoneKey -Name Flags -Value ($flags -band (-bnot $FLAG_REQUIRE_HTTPS)) -Type DWord -ErrorAction Stop

    # セキュリティレベルを中高にする
    # 画面のスライダーと同じく、Windowsが持っているレベルの雛形(TemplatePolicies)の値を全部写してから CurrentLevel を書く
    $template = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Internet Settings\TemplatePolicies\$LEVEL_TEMPLATE"
    if (Test-Path -LiteralPath $template) {
        $tk = Get-Item -LiteralPath $template
        # 雛形には説明文などの文字列の値も入っているので、数値(DWORD)の値だけ写す
        foreach ($name in $tk.GetValueNames()) {
            if ($tk.GetValueKind($name) -ne [Microsoft.Win32.RegistryValueKind]::DWord) { continue }
            New-ItemProperty -LiteralPath $zoneKey -Name $name -Value $tk.GetValue($name) -PropertyType DWord -Force -ErrorAction Stop | Out-Null
        }
    } else {
        Write-Host "  [注意] レベルの雛形($template)が無いので、レベルの値だけ書きます" -ForegroundColor Yellow
    }
    Set-ItemProperty -Path $zoneKey -Name CurrentLevel -Value $LEVEL_VALUE -Type DWord -ErrorAction Stop

    foreach ($s in $Sites) {
        if ($s.Kind -eq 'Domain') {
            # キー名の * はワイルドカード扱いされないように -Name と -LiteralPath で指定する
            $key = "$base\ZoneMap\Domains"
            if (-not (Test-Path -LiteralPath $key)) { New-Item -Path $key -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
            foreach ($leaf in @($s.Domain, $s.Sub) | Where-Object { $_ }) {
                if (-not (Test-Path -LiteralPath "$key\$leaf")) {
                    New-Item -Path $key -Name $leaf -Force -ErrorAction Stop | Out-Null
                }
                $key = "$key\$leaf"
            }
            New-ItemProperty -LiteralPath $key -Name $s.Scheme -Value $ZONE_TRUSTED -PropertyType DWord -Force -ErrorAction Stop | Out-Null
        } else {
            # IPアドレスは Ranges\RangeN に入れる(同じIPがあればそこに書く)
            $rangesKey = "$base\ZoneMap\Ranges"
            if (-not (Test-Path -LiteralPath $rangesKey)) { New-Item -Path $rangesKey -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
            $existing = Get-ChildItem $rangesKey | Where-Object { (Get-ItemProperty $_.PSPath).':Range' -eq $s.Domain } | Select-Object -First 1
            if ($existing) {
                $key = $existing.PSPath
            } else {
                $i = 1
                while (Test-Path "$rangesKey\Range$i") { $i++ }
                $key = "$rangesKey\Range$i"
                New-Item -Path $key -Force -ErrorAction Stop | Out-Null
                Set-ItemProperty -Path $key -Name ':Range' -Value $s.Domain -Type String -ErrorAction Stop
            }
            New-ItemProperty -LiteralPath $key -Name $s.Scheme -Value $ZONE_TRUSTED -PropertyType DWord -Force -ErrorAction Stop | Out-Null
        }
    }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== 信頼済みサイトの追加 ===' -ForegroundColor Cyan

if (-not (Test-Path $ListPath)) {
    Write-Host "一覧ファイルが見つかりません: $ListPath" -ForegroundColor Red
    Exit-Script 1
}
$sites = @(Get-Content -Path $ListPath -Encoding UTF8 |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and -not $_.StartsWith('#') } |
    ForEach-Object { ConvertTo-Site $_ } |
    Where-Object { $_ })
if ($sites.Count -eq 0) {
    Write-Host "一覧ファイルにサイトが書かれていません: $ListPath" -ForegroundColor Yellow
    Exit-Script 0
}

Write-Host "`n--- 追加するサイト ---" -ForegroundColor Cyan
$sites | ForEach-Object {
    $s = if ($_.Scheme -eq '*') { 'http と https' } else { $_.Scheme }
    Write-Host ("  {0}  ({1})" -f $_.Text, $s)
}
Write-Host '  ※ 先に「サーバーの確認 (https:) を必要とする」のチェックを外してから追加します'
Write-Host "  ※ 信頼済みサイトのセキュリティレベルを「$LEVEL_LABEL」にします"
Write-Host "`n  書き込み先1: 今のユーザー($env:USERNAME)"
Write-Host '  書き込み先2: 既定のユーザー(このあと初めてログオンするユーザー全員)'

$ng = $false

# 1. 今のユーザー
try {
    Set-TrustedSites 'HKCU:' $sites
    Write-Host "[OK] 今のユーザー($env:USERNAME)に追加しました" -ForegroundColor Green
} catch {
    Write-Host "[NG] 今のユーザーに追加できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 2. 既定のユーザー
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        Set-TrustedSites "Registry::HKEY_USERS\$HIVE_NAME" $sites
        Write-Host '[OK] 既定のユーザーに追加しました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] 既定のユーザーに追加できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

Write-Host "`nインターネットオプション →「セキュリティ」→「信頼済みサイト」→「サイト」で確認できます。" -ForegroundColor Cyan
if ($ng) { Exit-Script 1 }
Exit-Script 0

(ここまで Add-TrustedSites.ps1)

============================================================
■ Add-Printers.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: Printers.csv に書いたネットワークプリンター(富士フイルム / 富士ゼロックスなど)をまとめて追加する。

.DESCRIPTION
    CSV の1行ごとに、次の順で追加する。
      1. ドライバーを入れる(pnputil で INF をドライバーストアに入れてから Add-PrinterDriver)
      2. IPアドレスのポートを作る(TCP/IP の標準ポート、RAW 9100、SNMP 有効。画面で追加したときと同じ)
      3. プリンターを作る
    ドライバー名が空の行は、INF に書かれている機種の一覧を出して番号で選ぶ。
    同じ名前のプリンター・ポート・ドライバーが既にあれば、作らずにそのまま使う。

.EXAMPLE
    .\Add-Printers.ps1

.EXAMPLE
    .\Add-Printers.ps1 -CsvPath .\Printers_営業部.csv

.NOTES
    管理者として開いたPowerShellで実行すること。
    ドライバーは富士フイルムBIのサイトから機種に合うものをダウンロードして展開しておく(.inf のあるフォルダ)。
    プリンターはPC全体に追加されるので、どのユーザーでも使える。
#>
param(
    [string]$CsvPath = (Join-Path $PSScriptRoot 'Printers.csv')
)

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

# INF に書かれている機種名(= ドライバー名)の一覧を取る
#   "機種名" = ... の形と、%文字列名% = ... の形([Strings] で名前を引く)の両方に対応
function Get-InfModelNames([string]$InfPath) {
    $lines = Get-Content -Path $InfPath -ErrorAction Stop
    $strings = @{}
    $inStrings = $false
    foreach ($l in $lines) {
        if ($l -match '^\s*\[(.+)\]') { $inStrings = ($Matches[1] -match '^Strings') ; continue }
        if ($inStrings -and $l -match '^\s*([^=;\s]+)\s*=\s*"([^"]*)"') { if (-not $strings.ContainsKey($Matches[1])) { $strings[$Matches[1]] = $Matches[2] } }
    }
    $names = foreach ($l in $lines) {
        if ($l -match '^\s*"([^"]+)"\s*=') { $Matches[1] }
        elseif ($l -match '^\s*%([^%]+)%\s*=\s*[^,]+,') { if ($strings.ContainsKey($Matches[1])) { $strings[$Matches[1]] } }
    }
    return @($names | Where-Object { $_ } | Sort-Object -Unique)
}

# Excel で保存したCSV(Shift-JIS)でも、メモ帳で保存したCSV(UTF-8)でも読めるようにする
function Read-TextAuto([string]$Path) {
    $bytes = [IO.File]::ReadAllBytes($Path)
    try {
        $text = (New-Object Text.UTF8Encoding($false, $true)).GetString($bytes)
    } catch {
        $text = [Text.Encoding]::Default.GetString($bytes)
    }
    return $text.TrimStart([char]0xFEFF) -split "\r?\n"
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== プリンターの追加 ===' -ForegroundColor Cyan

if (-not (Test-Path $CsvPath)) {
    Write-Host "一覧ファイルが見つかりません: $CsvPath" -ForegroundColor Red
    Exit-Script 1
}
$lines = Read-TextAuto $CsvPath | Where-Object { $_.Trim() -and -not $_.Trim().StartsWith('#') }
$rows = @($lines | ConvertFrom-Csv)
if ($rows.Count -eq 0) {
    Write-Host "一覧ファイルにプリンターが書かれていません: $CsvPath" -ForegroundColor Yellow
    Exit-Script 0
}

# 1. 中身の確認と、ドライバー名が空の行の機種選び
$plans = @()
foreach ($r in $rows) {
    $name = "$($r.'表示名')".Trim()
    $ip   = "$($r.'IPアドレス')".Trim()
    $inf  = "$($r.'INFのパス')".Trim().Trim('"')
    $drv  = "$($r.'ドライバー名')".Trim()

    if (-not $name -or -not $ip) {
        Write-Host "[SKIP] 表示名かIPアドレスが空の行があります" -ForegroundColor Yellow; continue
    }
    if ($ip -notmatch '^\d{1,3}(\.\d{1,3}){3}$') {
        Write-Host "[SKIP] $name のIPアドレスの形が正しくありません: $ip" -ForegroundColor Yellow; continue
    }
    if (-not $drv -or -not (Get-PrinterDriver -Name $drv -ErrorAction SilentlyContinue)) {
        if (-not $inf -or -not (Test-Path $inf)) {
            Write-Host "[SKIP] $name のINFが見つかりません: $inf" -ForegroundColor Yellow; continue
        }
    }
    if (-not $drv) {
        $models = Get-InfModelNames $inf
        if ($models.Count -eq 0) {
            Write-Host "[SKIP] $name のINFから機種名を読み取れませんでした。CSVにドライバー名を書いてください。" -ForegroundColor Yellow; continue
        }
        Write-Host "`n--- $name のドライバー(機種)を選んでください ---"
        for ($i = 0; $i -lt $models.Count; $i++) { Write-Host ("  {0}: {1}" -f ($i + 1), $models[$i]) }
        while ($true) {
            $n = (Read-Host '番号').Trim()
            if ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $models.Count) { $drv = $models[[int]$n - 1]; break }
        }
    }
    $plans += [pscustomobject]@{ Name = $name; IP = $ip; Inf = $inf; Driver = $drv }
}
if ($plans.Count -eq 0) { Exit-Script 1 }

Write-Host "`n--- この内容で追加します ---" -ForegroundColor Cyan
$plans | Select-Object @{ n = '表示名'; e = { $_.Name } }, @{ n = 'IPアドレス'; e = { $_.IP } }, @{ n = 'ドライバー'; e = { $_.Driver } } |
    Format-Table -AutoSize | Out-Host

# 2. 追加
$ng = $false
foreach ($p in $plans) {
    Write-Host "`n--- $($p.Name) ---"
    try {
        # ドライバー
        if (Get-PrinterDriver -Name $p.Driver -ErrorAction SilentlyContinue) {
            Write-Host "  [SKIP] ドライバーは入っています: $($p.Driver)" -ForegroundColor Yellow
        } else {
            pnputil.exe /add-driver "$($p.Inf)" /install | Out-Null
            Add-PrinterDriver -Name $p.Driver -ErrorAction Stop
            Write-Host "  [OK] ドライバーを入れました: $($p.Driver)" -ForegroundColor Green
        }

        # ポート
        $port = $p.IP   # 画面で追加したときと同じく、ポート名はIPアドレスそのまま
        if (Get-PrinterPort -Name $port -ErrorAction SilentlyContinue) {
            Write-Host "  [SKIP] ポートはあります: $port" -ForegroundColor Yellow
        } else {
            Add-PrinterPort -Name $port -PrinterHostAddress $p.IP -SNMP 1 -SNMPCommunity 'public' -ErrorAction Stop   # 画面と同じく SNMP を有効
            Write-Host "  [OK] ポートを作りました: $port" -ForegroundColor Green
        }

        # プリンター
        if (Get-Printer -Name $p.Name -ErrorAction SilentlyContinue) {
            Write-Host "  [SKIP] プリンターは既にあります: $($p.Name)" -ForegroundColor Yellow
        } else {
            Add-Printer -Name $p.Name -DriverName $p.Driver -PortName $port -ErrorAction Stop
            Write-Host "  [OK] プリンターを追加しました: $($p.Name)" -ForegroundColor Green
        }
    } catch {
        Write-Host "  [NG] $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}

Write-Host "`n--- このPCのプリンター ---"
Get-Printer | Sort-Object Name | Select-Object Name, DriverName, PortName | Format-Table -AutoSize | Out-Host
if ($ng) { Exit-Script 1 }
Exit-Script 0

(ここまで Add-Printers.ps1)

============================================================
■ Set-PrintersMonochrome.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: DocuCentre / Apeos(ApeosPort など)のプリンターを、全部「白黒」が既定になるようにする。

.DESCRIPTION
    プリンターの名前かドライバー名に DocuCentre / Apeos が入っているものを探して一覧を出し、
    Y を押したときだけ、印刷の既定値(印刷設定のカラーモード)を白黒にする。
    プリンター自体の既定値を変えるので、PC全体(全ユーザー)に効く。

.EXAMPLE
    .\Set-PrintersMonochrome.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    プリンターを追加(Add-Printers.ps1)したあとに実行すること。
#>

# 対象にするプリンター(名前かドライバー名に入っていれば対象)
$PATTERNS = @('*DocuCentre*', '*Apeos*')

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Get-ColorText([string]$Name) {
    $c = Get-PrintConfiguration -PrinterName $Name -ErrorAction SilentlyContinue
    if ($null -eq $c) { return '不明' }
    if ($c.Color) { return 'カラー' } else { return '白黒' }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== DocuCentre / Apeos のプリンターを白黒にする ===' -ForegroundColor Cyan

$targets = @(Get-Printer | Where-Object {
    $p = $_
    $PATTERNS | Where-Object { $p.Name -like $_ -or $p.DriverName -like $_ }
} | Sort-Object Name)

if ($targets.Count -eq 0) {
    Write-Host 'DocuCentre / Apeos のプリンターが見つかりません。先にプリンターを追加してください。' -ForegroundColor Yellow
    Exit-Script 0
}

Write-Host "`n--- 対象のプリンター ---" -ForegroundColor Cyan
$targets | Select-Object @{ n = 'プリンター'; e = { $_.Name } },
                         @{ n = 'ドライバー'; e = { $_.DriverName } },
                         @{ n = '今の既定'; e = { Get-ColorText $_.Name } } |
    Format-Table -AutoSize | Out-Host


$ng = $false
foreach ($t in $targets) {
    try {
        Set-PrintConfiguration -PrinterName $t.Name -Color $false -ErrorAction Stop
        $now = Get-ColorText $t.Name
        if ($now -eq '白黒') {
            Write-Host "[OK] $($t.Name) を白黒にしました" -ForegroundColor Green
        } else {
            Write-Host "[NG] $($t.Name) は設定しましたが、確認すると「$now」のままです(ドライバーが対応していない可能性)" -ForegroundColor Red
            $ng = $true
        }
    } catch {
        Write-Host "[NG] $($t.Name) を設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}

if ($ng) {
    Write-Host "`nうまくいかなかったプリンターは、「プリンターのプロパティ」→「詳細設定」→「既定値」で白黒にしてください。" -ForegroundColor Yellow
    Exit-Script 1
}
Exit-Script 0

(ここまで Set-PrintersMonochrome.ps1)

============================================================
■ Set-DefaultPrinterDocuWorks.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: 通常使うプリンターを DocuWorks Printer にする。

.DESCRIPTION
    通常使うプリンターはユーザーごとの設定なので、次の2か所に設定する。
      - 今ログオンしているユーザー … すぐに DocuWorks Printer を既定にする
      - 既定のユーザー(C:\Users\Default)… このあと初めてログオンしたユーザーが、
        初回ログオン時に1回だけ DocuWorks Printer を既定にする
    あわせて「Windows で通常使うプリンターを管理する」をオフにする(オンのままだと、最後に使ったプリンターに勝手に変わる)。

.EXAMPLE
    .\Set-DefaultPrinterDocuWorks.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。DocuWorks をインストールしてから実行すること。
    使用者ユーザーが初めてログオンする前に実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$WIN_KEY     = 'Software\Microsoft\Windows NT\CurrentVersion\Windows'
$RUNONCE_KEY = 'Software\Microsoft\Windows\CurrentVersion\RunOnce'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== 通常使うプリンターを DocuWorks Printer にする ===' -ForegroundColor Cyan

# 1. DocuWorks のプリンターを探す
$printers = @(Get-Printer | Sort-Object Name)
$dw = @($printers | Where-Object Name -like '*DocuWorks*')
if ($dw.Count -eq 1) {
    $target = $dw[0].Name
} else {
    if ($dw.Count -eq 0) { Write-Host 'DocuWorks のプリンターが見つかりません。DocuWorks が入っているか確認してください。' -ForegroundColor Yellow }
    Write-Host "`n--- このPCのプリンター ---"
    for ($i = 0; $i -lt $printers.Count; $i++) { Write-Host ("  {0}: {1}" -f ($i + 1), $printers[$i].Name) }
    while ($true) {
        $n = (Read-Host '既定にするプリンターの番号(Enterだけで中止)').Trim()
        if (-not $n) { Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow; Exit-Script 0 }
        if ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $printers.Count) { $target = $printers[[int]$n - 1].Name; break }
    }
}

Write-Host "`n--- この内容で設定します ---" -ForegroundColor Cyan
Write-Host "  通常使うプリンター: $target"
Write-Host '  「Windows で通常使うプリンターを管理する」: オフ'
Write-Host "  対象: 今のユーザー($env:USERNAME)と、このあと初めてログオンするユーザー全員"

$ng = $false

# 2. 今のユーザー
try {
    Set-ItemProperty -Path "HKCU:\$WIN_KEY" -Name LegacyDefaultPrinterMode -Value 1 -Type DWord -ErrorAction Stop
    Get-CimInstance Win32_Printer | Where-Object Name -eq $target |
        Invoke-CimMethod -MethodName SetDefaultPrinter -ErrorAction Stop | Out-Null
    Write-Host "[OK] 今のユーザー($env:USERNAME)の通常使うプリンターを $target にしました" -ForegroundColor Green
} catch {
    Write-Host "[NG] 今のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 3. 既定のユーザー(初回ログオン時に1回だけ既定にするコマンドを仕込む)
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        $root = "Registry::HKEY_USERS\$HIVE_NAME"
        foreach ($k in "$root\$WIN_KEY", "$root\$RUNONCE_KEY") {
            if (-not (Test-Path -LiteralPath $k)) { New-Item -Path $k -Force -ErrorAction Stop | Out-Null }  # 既にあるキーに -Force を付けると中身が消えるので、無いときだけ作る
        }
        Set-ItemProperty -Path "$root\$WIN_KEY" -Name LegacyDefaultPrinterMode -Value 1 -Type DWord -ErrorAction Stop
        $cmd = "rundll32.exe printui.dll,PrintUIEntry /y /q /n `"$target`""
        Set-ItemProperty -Path "$root\$RUNONCE_KEY" -Name KittingDefaultPrinter -Value $cmd -Type String -ErrorAction Stop
        Write-Host '[OK] このあと初めてログオンするユーザーにも設定しました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] 既定のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

Write-Host "`n--- 確認 ---"
Get-CimInstance Win32_Printer | Where-Object Default | Select-Object Name | Format-Table -AutoSize | Out-Host
if ($ng) { Exit-Script 1 }
Exit-Script 0

(ここまで Set-DefaultPrinterDocuWorks.ps1)

============================================================
■ Install-WindowsUpdates.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: Windows Update で、まだ入っていない更新プログラムをまとめて入れる。

.DESCRIPTION
    設定の「Windows Update」で「更新プログラムのチェック」→「すべてインストール」するのと同じ。
    「オプションの更新プログラム」(自分で選んで入れるもの)は入れない(BrowseOnly=0)。
    Windows に最初から入っている仕組み(Microsoft.Update.Session)を使うので、追加のモジュールは要らない。
      1. 入っていない更新プログラムを探して一覧を出す
      2. Y を押したときだけ、ダウンロードしてインストールする
      3. 再起動が必要なら、今すぐ再起動するかを聞く
    再起動のあとにまた更新が出ることがあるので、「更新はありません」になるまで繰り返し流す。

.EXAMPLE
    .\Install-WindowsUpdates.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。インターネット接続が必要。
#>

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Read-YesNo([string]$Message) {
    while ($true) {
        $a = Read-Host "$Message (Y/N)"
        if ($a -match '^[yYｙＹ]$') { return $true }
        if ($a -match '^[nNｎＮ]$') { return $false }
    }
}

# インストール結果のコード
$RESULT_JA = @{ 0 = '未開始'; 1 = '実行中'; 2 = '成功'; 3 = '一部成功'; 4 = '失敗'; 5 = '中止' }

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== Windows Update ===' -ForegroundColor Cyan

$session = New-Object -ComObject Microsoft.Update.Session

# 1. 探す
Write-Host '更新プログラムを探しています(数分かかることがあります)...'
try {
    $searcher = $session.CreateUpdateSearcher()
    $result = $searcher.Search("IsInstalled=0 and IsHidden=0 and BrowseOnly=0")
} catch {
    Write-Host "[NG] 更新プログラムを探せませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host '     インターネットにつながっているか確認してください。' -ForegroundColor Red
    Exit-Script 1
}

$updates = @($result.Updates | ForEach-Object { $_ })
if ($updates.Count -eq 0) {
    Write-Host '[OK] 入っていない更新プログラムはありません。最新です。' -ForegroundColor Green
    Exit-Script 0
}

Write-Host "`n--- 入っていない更新プログラム($($updates.Count)件) ---" -ForegroundColor Cyan
foreach ($u in $updates) {
    $mb = [math]::Round($u.MaxDownloadSize / 1MB)
    Write-Host "  $($u.Title)  ($mb MB)"
}

# 使用許諾が必要なものは同意する
$toInstall = New-Object -ComObject Microsoft.Update.UpdateColl
foreach ($u in $updates) {
    if (-not $u.EulaAccepted) { $u.AcceptEula() }
    [void]$toInstall.Add($u)
}

# 2. ダウンロード
Write-Host "`nダウンロードしています..."
$downloader = $session.CreateUpdateDownloader()
$downloader.Updates = $toInstall
try {
    $dl = $downloader.Download()
    Write-Host "  ダウンロード: $($RESULT_JA[[int]$dl.ResultCode])"
} catch {
    Write-Host "[NG] ダウンロードに失敗しました: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 3. インストール
$downloaded = New-Object -ComObject Microsoft.Update.UpdateColl
foreach ($u in $updates) { if ($u.IsDownloaded) { [void]$downloaded.Add($u) } }
if ($downloaded.Count -eq 0) {
    Write-Host '[NG] ダウンロードできた更新プログラムがありません' -ForegroundColor Red
    Exit-Script 1
}

Write-Host "インストールしています($($downloaded.Count)件。時間がかかります)..."
$installer = $session.CreateUpdateInstaller()
$installer.Updates = $downloaded
try {
    $ins = $installer.Install()
} catch {
    Write-Host "[NG] インストールに失敗しました: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

Write-Host "`n--- 結果 ---" -ForegroundColor Cyan
for ($i = 0; $i -lt $downloaded.Count; $i++) {
    $code = [int]$ins.GetUpdateResult($i).ResultCode
    $color = if ($code -eq 2) { 'Green' } else { 'Red' }
    Write-Host ("  [{0}] {1}" -f $RESULT_JA[$code], $downloaded.Item($i).Title) -ForegroundColor $color
}

# 4. 再起動
if ($ins.RebootRequired) {
    Write-Host "`n再起動が必要です。再起動のあと、もう一度このスクリプトを流して「最新です」になるまで繰り返してください。" -ForegroundColor Yellow
    if (Read-YesNo '今すぐ再起動しますか?') { Restart-Computer -Force }
} else {
    Write-Host "`n再起動は不要です。念のため、もう一度流して「最新です」になるか確認してください。" -ForegroundColor Cyan
}
Exit-Script 0

(ここまで Install-WindowsUpdates.ps1)

============================================================
■ New-ScanFolder.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: 複合機のスキャンの保存先フォルダ(ユーザーフォルダ直下の scan)を作り、Everyone フルコントロールで共有する。

.DESCRIPTION
    1. ユーザーを選ぶ(C:\Users\ユーザー名 のフォルダがあるユーザーだけ)
    2. C:\Users\ユーザー名\scan を作る
    3. 共有名 scan で共有し、共有のアクセス許可を Everyone フルコントロールにする
       (フォルダを右クリック →「プロパティ」→「共有」→「詳細な共有」→「このフォルダーを共有する」→
        「アクセス許可」→ Everyone の「フルコントロール」にチェック → OK、と同じ)

.EXAMPLE
    .\New-ScanFolder.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーで一度ログオンして、C:\Users\ユーザー名 ができてから実行すること
    (無いうちにフォルダを作ると、あとでログオンしたとき別名のユーザーフォルダができてしまう)。
#>

$FOLDER_NAME = 'scan'
$SHARE_NAME  = 'scan'
$SID_EVERYONE = 'S-1-1-0'


function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== スキャンの保存先フォルダ(scan)を作って共有する ===' -ForegroundColor Cyan

# Everyone の名前(OSの言語に関係なくSIDから引く)
$everyone = (New-Object Security.Principal.SecurityIdentifier($SID_EVERYONE)).Translate([Security.Principal.NTAccount]).Value

# 1. ユーザーを選ぶ(ユーザーフォルダがあるローカルユーザー)
$profiles = @(Get-CimInstance Win32_UserProfile | Where-Object { -not $_.Special -and $_.LocalPath -like 'C:\Users\*' } |
    ForEach-Object {
        $u = Get-LocalUser -SID $_.SID -ErrorAction SilentlyContinue
        if ($u) { [pscustomobject]@{ Name = $u.Name; Path = $_.LocalPath } }
    } | Sort-Object Name)

if ($profiles.Count -eq 0) {
    Write-Host 'ユーザーフォルダのあるローカルユーザーがいません。使用者ユーザーで一度ログオンしてから実行してください。' -ForegroundColor Yellow
    Exit-Script 1
}

Write-Host "`n--- ユーザーフォルダのあるユーザー ---"
for ($i = 0; $i -lt $profiles.Count; $i++) { Write-Host ("  {0}: {1}  ({2})" -f ($i + 1), $profiles[$i].Name, $profiles[$i].Path) }
Write-Host '  ※ 一覧にいないユーザーは、まだ一度もログオンしていません。一度ログオンしてから実行してください。'
while ($true) {
    $n = (Read-Host 'scan フォルダを作るユーザーの番号(Enterだけで中止)').Trim()
    if (-not $n) { Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow; Exit-Script 0 }
    if ($n -match '^\d+$' -and [int]$n -ge 1 -and [int]$n -le $profiles.Count) { $target = $profiles[[int]$n - 1]; break }
}

$folder = Join-Path $target.Path $FOLDER_NAME

# 共有名がほかのフォルダで使われていないか
$existingShare = Get-SmbShare -Name $SHARE_NAME -ErrorAction SilentlyContinue
if ($existingShare -and $existingShare.Path -ne $folder) {
    Write-Host "共有名 $SHARE_NAME は、別のフォルダ($($existingShare.Path))で使われています。先にそちらの共有を外してください。" -ForegroundColor Red
    Exit-Script 1
}

Write-Host "`n--- この内容で設定します ---" -ForegroundColor Cyan
Write-Host "  フォルダ: $folder"
Write-Host "  共有名: $SHARE_NAME(\\$env:COMPUTERNAME\$SHARE_NAME)"
Write-Host "  共有のアクセス許可: $everyone フルコントロール"

$ng = $false

# 2. フォルダ
try {
    if (Test-Path -LiteralPath $folder) {
        Write-Host "[SKIP] フォルダは既にあります: $folder" -ForegroundColor Yellow
    } else {
        New-Item -Path $folder -ItemType Directory -ErrorAction Stop | Out-Null
        Write-Host "[OK] フォルダを作りました: $folder" -ForegroundColor Green
    }
} catch {
    Write-Host "[NG] フォルダを作れませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}

# 3. 共有(Everyone フルコントロール)
try {
    if ($existingShare) {
        Grant-SmbShareAccess -Name $SHARE_NAME -AccountName $everyone -AccessRight Full -Force -ErrorAction Stop | Out-Null
        Write-Host "[OK] 共有 $SHARE_NAME は既にあるので、$everyone フルコントロールを付けました" -ForegroundColor Green
    } else {
        New-SmbShare -Name $SHARE_NAME -Path $folder -FullAccess $everyone -ErrorAction Stop | Out-Null
        Write-Host "[OK] $SHARE_NAME として共有しました($everyone フルコントロール)" -ForegroundColor Green
    }
} catch {
    Write-Host "[NG] 共有できませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

Write-Host "`n--- 確認 ---"
Get-SmbShare -Name $SHARE_NAME -ErrorAction SilentlyContinue | Select-Object Name, Path | Format-Table -AutoSize | Out-Host
Get-SmbShareAccess -Name $SHARE_NAME -ErrorAction SilentlyContinue | Select-Object AccountName, AccessRight | Format-Table -AutoSize | Out-Host
if ($ng) { Exit-Script 1 }
Exit-Script 0

(ここまで New-ScanFolder.ps1)

============================================================
■ Install-HPDrivers.ps1
============================================================

<#
.SYNOPSIS
    キッティング用(HPのPC): HP Image Assistant で、機種に合う足りないドライバーなどをまとめて入れる。

.DESCRIPTION
    HP Support Assistant の「更新を確認して、まとめてダウンロードしてインストール」と同じことを、画面なしで行う。
      1. このPCがHP製か確認する
      2. 何を入れるかを選ぶ(ドライバーだけ / ドライバーとHPのソフト / BIOSも含めて全部)
      3. Y を押したときだけ、足りないものを調べてダウンロードしてインストールする
      4. 結果を表示し、再起動が必要なら今すぐ再起動するかを聞く

.EXAMPLE
    .\Install-HPDrivers.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。インターネット接続が必要。
    HP Image Assistant(HPImageAssistant.exe)を、このスクリプトと同じフォルダの HPIA フォルダに展開しておくこと。
#>

$WORK_DIR = 'C:\ProgramData\Kitting\HPIA'

$RESULT_JA = @{
    0    = '完了しました'
    256  = '足りないものはありません(最新です)'
    257  = '入れるものが選ばれませんでした'
    3010 = '完了しました(再起動が必要です)'
    3011 = '自動で入れられないものがあったので、飛ばしました'
    3020 = '一部のインストールに失敗しました'
    4096 = 'この機種には対応していません'
    4097 = 'オプションの指定が間違っています'
    4098 = 'インターネットにつながっていません'
    4104 = 'このOSの情報が無いので、汎用の情報で調べました'
    8199 = 'ダウンロードに失敗しました'
    8200 = '展開に失敗しました'
}

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Read-YesNo([string]$Message) {
    while ($true) {
        $a = Read-Host "$Message (Y/N)"
        if ($a -match '^[yYｙＹ]$') { return $true }
        if ($a -match '^[nNｎＮ]$') { return $false }
    }
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== HP のドライバーなどをまとめて入れる(HP Image Assistant) ===' -ForegroundColor Cyan

# 1. HP製か
$cs = Get-CimInstance Win32_ComputerSystem
Write-Host "  メーカー: $($cs.Manufacturer)  機種: $($cs.Model)"
if ($cs.Manufacturer -notmatch 'HP|Hewlett') {
    Write-Host 'HP製のPCではないので、使えません。' -ForegroundColor Red
    Exit-Script 1
}

# HP Image Assistant の場所
$hpia = @(
    (Join-Path $PSScriptRoot 'HPIA\HPImageAssistant.exe'),
    (Join-Path $PSScriptRoot 'HPImageAssistant.exe'),
    'C:\HPIA\HPImageAssistant.exe'
) | Where-Object { Test-Path $_ } | Select-Object -First 1
while (-not $hpia) {
    $p = (Read-Host 'HPImageAssistant.exe の場所(Enterだけで中止)').Trim().Trim('"')
    if (-not $p) { Write-Host '中止しました。何も変更していません。' -ForegroundColor Yellow; Exit-Script 0 }
    if (Test-Path $p -PathType Container) { $p = Join-Path $p 'HPImageAssistant.exe' }
    if (Test-Path $p) { $hpia = $p } else { Write-Host '  見つかりません。' -ForegroundColor Yellow }
}

# 2. 何を入れるか
Write-Host "`n何を入れますか?"
Write-Host '  1: ドライバーだけ'
Write-Host '  2: ドライバーと HP のソフト'
Write-Host '  3: BIOS も含めて全部(BitLocker を使っているPCは注意)'
$category = $null
while (-not $category) {
    switch ((Read-Host '番号').Trim()) {
        '1' { $category = 'Drivers';          $label = 'ドライバーだけ' }
        '2' { $category = 'Drivers,Software'; $label = 'ドライバーと HP のソフト' }
        '3' { $category = 'All';              $label = 'BIOS も含めて全部' }
    }
}

Write-Host "`n--- この内容で実行します ---" -ForegroundColor Cyan
Write-Host "  HP Image Assistant: $hpia"
Write-Host "  入れるもの: $label(足りないもの全部)"
Write-Host '  画面なし / 入れ終わったファイルは消す / 自動では再起動しない'

# 3. 実行
$report   = Join-Path $WORK_DIR 'Report'
$download = Join-Path $WORK_DIR 'Download'
New-Item -Path $report, $download -ItemType Directory -Force | Out-Null

$hpiaArgs = @(
    '/Operation:Analyze',
    "/Category:$category",
    '/Selection:All',
    '/Action:Install',
    '/Silent',
    '/AutoCleanup',
    "/ReportFolder:`"$report`"",
    "/SoftpaqDownloadFolder:`"$download`""
)
Write-Host '調べて、ダウンロードしてインストールしています(画面は出ません)...'
$p = Start-Process -FilePath $hpia -ArgumentList $hpiaArgs -Wait -PassThru
$code = $p.ExitCode

# 4. 結果
$msg = $RESULT_JA[$code]
if (-not $msg) { $msg = '想定外の結果です' }
$color = if ($code -in 0, 256, 3010) { 'Green' } elseif ($code -in 3011, 4104) { 'Yellow' } else { 'Red' }
Write-Host "`n[$code] $msg" -ForegroundColor $color
Write-Host "  くわしい結果: $report"

if ($code -eq 3010 -or $code -eq 3020) {
    if (Read-YesNo "`n再起動が必要なことがあります。今すぐ再起動しますか?") { Restart-Computer -Force }
}
if ($color -eq 'Red') { Exit-Script 1 }
Exit-Script 0

(ここまで Install-HPDrivers.ps1)

============================================================
■ Remove-Apps.ps1
============================================================

<#
.SYNOPSIS
    キッティング用: RemoveApps.txt に書いたアプリをまとめてアンインストールする。

.DESCRIPTION
    RemoveApps.txt の1行ごとに、次のどれかとして消す。
      - OneDrive      … 今のユーザーから消し、これから作るユーザーにも入らないようにする
      - ストアアプリ   … パッケージ名(* 可)。全ユーザーから消し、新しいユーザーにも入らないようにする
      - それ以外       … winget のIDとして winget uninstall で消す
    最初に、見つかったもの・見つからないものの一覧を出し、Y を押したときだけ消す。

.EXAMPLE
    .\Remove-Apps.ps1

.EXAMPLE
    .\Remove-Apps.ps1 -ListPath .\RemoveApps_営業部.txt

.NOTES
    管理者として開いたPowerShellで実行すること。
#>
param(
    [string]$ListPath = (Join-Path $PSScriptRoot 'RemoveApps.txt')
)

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== アプリのアンインストール ===' -ForegroundColor Cyan

if (-not (Test-Path $ListPath)) {
    Write-Host "一覧ファイルが見つかりません: $ListPath" -ForegroundColor Red
    Exit-Script 1
}
$entries = @(Get-Content -Path $ListPath -Encoding UTF8 |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -and -not $_.StartsWith('#') })
if ($entries.Count -eq 0) {
    Write-Host "一覧ファイルに消すアプリが書かれていません: $ListPath" -ForegroundColor Yellow
    Exit-Script 0
}

$hasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)

# ---------- OneDrive ----------
function Find-OneDrive {
    $paths = @(
        "$env:SystemRoot\System32\OneDriveSetup.exe",
        "$env:SystemRoot\SysWOW64\OneDriveSetup.exe"
    ) + @(Get-ChildItem "$env:LOCALAPPDATA\Microsoft\OneDrive\*\OneDriveSetup.exe" -ErrorAction SilentlyContinue |
          ForEach-Object FullName)
    return @($paths | Where-Object { Test-Path $_ })
}

function Remove-OneDrive {
    Get-Process OneDrive -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Seconds 2

    # 今のユーザーから消す
    $setup = (Find-OneDrive)[0]
    if ($setup) {
        $p = Start-Process -FilePath $setup -ArgumentList '/uninstall' -Wait -PassThru
        if ($p.ExitCode -eq 0) { Write-Host "[OK] OneDrive を今のユーザー($env:USERNAME)から消しました" -ForegroundColor Green }
        else { Write-Host "[NG] OneDrive のアンインストールに失敗しました(終了コード: $($p.ExitCode))" -ForegroundColor Red }
    }

    # これから作るユーザーに入らないようにする(既定のユーザーの自動インストールを消す)
    reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
        return
    }
    try {
        $run = "Registry::HKEY_USERS\$HIVE_NAME\Software\Microsoft\Windows\CurrentVersion\Run"
        if (Get-ItemProperty -Path $run -Name OneDriveSetup -ErrorAction SilentlyContinue) {
            Remove-ItemProperty -Path $run -Name OneDriveSetup -ErrorAction Stop
        }
        Write-Host '[OK] これから作るユーザーには OneDrive が入らないようにしました' -ForegroundColor Green
    } catch {
        Write-Host "[NG] 既定のユーザーの設定を変えられませんでした: $($_.Exception.Message)" -ForegroundColor Red
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
    }
}

# ---------- ストアアプリ ----------
function Remove-StoreApp([string]$Name) {
    foreach ($pkg in @(Get-AppxPackage -AllUsers -Name $Name)) {
        try {
            Remove-AppxPackage -Package $pkg.PackageFullName -AllUsers -ErrorAction Stop
            Write-Host "[OK] $($pkg.Name) を全ユーザーから消しました" -ForegroundColor Green
        } catch {
            Write-Host "[NG] $($pkg.Name) を消せませんでした: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    foreach ($prov in @(Get-AppxProvisionedPackage -Online | Where-Object DisplayName -like $Name)) {
        try {
            Remove-AppxProvisionedPackage -Online -PackageName $prov.PackageName -ErrorAction Stop | Out-Null
            Write-Host "[OK] $($prov.DisplayName) が新しいユーザーに入らないようにしました" -ForegroundColor Green
        } catch {
            Write-Host "[NG] $($prov.DisplayName) を既定から外せませんでした: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

# ---------- winget ----------
function Test-WingetInstalled([string]$Id) {
    if (-not $hasWinget) { return $false }
    winget list --id $Id -e --accept-source-agreements | Out-Null
    return ($LASTEXITCODE -eq 0)
}

function Remove-WingetApp([string]$Id) {
    winget uninstall --id $Id -e --silent --accept-source-agreements
    if ($LASTEXITCODE -eq 0) { Write-Host "[OK] $Id を消しました" -ForegroundColor Green }
    else { Write-Host "[NG] $Id を消せませんでした(終了コード: $LASTEXITCODE)" -ForegroundColor Red }
}

# 1. 一覧を調べる
Write-Host "一覧ファイル: $ListPath`n調べています..."
$targets = @()
$notFound = @()
$provisioned = @(Get-AppxProvisionedPackage -Online)
foreach ($e in $entries) {
    if ($e -eq 'OneDrive') {
        $targets += [pscustomobject]@{ Name = $e; Kind = 'OneDrive' }
    } elseif ((Get-AppxPackage -AllUsers -Name $e) -or ($provisioned | Where-Object DisplayName -like $e)) {
        $targets += [pscustomobject]@{ Name = $e; Kind = 'ストアアプリ' }
    } elseif (Test-WingetInstalled $e) {
        $targets += [pscustomobject]@{ Name = $e; Kind = 'winget' }
    } else {
        $notFound += $e
    }
}

Write-Host "`n--- 消すもの ---" -ForegroundColor Cyan
if ($targets.Count) { $targets | Format-Table Name, Kind -AutoSize | Out-Host } else { Write-Host '  なし' }
if ($notFound.Count) {
    Write-Host '--- 見つからなかったもの(入っていない、または名前違い) ---' -ForegroundColor Yellow
    $notFound | ForEach-Object { Write-Host "  $_" }
}
if ($targets.Count -eq 0) { Exit-Script 0 }


# 2. 消す
Write-Host ''
foreach ($t in $targets) {
    switch ($t.Kind) {
        'OneDrive'     { Remove-OneDrive }
        'ストアアプリ' { Remove-StoreApp $t.Name }
        'winget'       { Remove-WingetApp $t.Name }
    }
}

Write-Host "`n終わりました。スタートメニューから消えるのはサインアウト/サインイン後のこともあります。" -ForegroundColor Cyan
Exit-Script 0

(ここまで Remove-Apps.ps1)
