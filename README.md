# キッティング用スクリプト(手順ごと)

Excelのセットアップ手順を、手順ごとに1本ずつのPowerShellスクリプトに置き換えていくフォルダです。
どれも実行すると対話式で聞いてくるので、引数は要りません。

| スクリプト | 内容 | 状態 |
|---|---|---|
| [New-KittingUsers.ps1](New-KittingUsers.ps1) | 管理者ユーザーと使用者ユーザーを作成 | **未検証** |
| [Remove-SetupUser.ps1](Remove-SetupUser.ps1) | 作業用ユーザー(設定ユーザー)とプロファイルを削除 | **未検証** |

## 実行のしかた(共通)

PowerShellを **管理者として実行** で開いて、スクリプトのあるフォルダで実行します。

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\New-KittingUsers.ps1
```

- `Set-ExecutionPolicy -Scope Process Bypass` は、開いているそのPowerShellの窓だけに効く(閉じれば元に戻る)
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
7. 内容を表示 →「作成しますか? (Y/N)」で Y のときだけ作成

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
3. 削除するユーザーとプロファイルのフォルダを表示 →「削除しますか? (Y/N)」で Y のときだけ削除

次の場合は削除しません。

- ログオン中のユーザー
- 組み込みユーザー
- 消すと使えるローカル管理者が誰もいなくなる場合

プロファイルだけ削除できなかったとき(サインアウトが残っている場合など)は、再起動してから次のコマンドで消します。

```powershell
Get-CimInstance Win32_UserProfile | Where-Object LocalPath -like "*設定ユーザー*" | Remove-CimInstance
```
