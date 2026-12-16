# 150-Enable-SMB1Server.ps1 作業メモ

最終更新: 2026-12-15 / 状態: **動作未確定(テスト中に中断)**

## 目的
SMB1 でしか話せない旧機器・旧サーバーに繋ぐため、**SMB1.0 の「サーバー」だけ**を有効化する。
クライアント(SMB1Protocol-Client)は有効化しない。手動レジストリ編集はしない。

## スクリプトの作り
1. `Enable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol-Server -All -NoRestart`
   (`-All` で親 `SMB1Protocol` も依存として有効化。クライアントは触らない)
2. `Set-SmbServerConfiguration -EnableSMB1Protocol $true -Force`
3. 結果表示(各 FeatureName の State、`Get-SmbServerConfiguration` の EnableSMB1Protocol)

無効化に戻す場合:
```
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol-Server -NoRestart
Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force
```

## これまで遭遇したエラーと対応
1. **「文字列に終端記号がありません」(パースエラー)**
   - 原因: BOM無しUTF-8の .ps1 を Windows PowerShell 5.1(日本語環境)が誤読。
   - 対応: **BOM付きUTF-8 + CRLF に変換**して解消済み(PR #13)。
   - 以後の教訓: 日本語を含む .ps1 は必ず BOM付きUTF-8 で保存する。

2. **`Set-SmbServerConfiguration : 指定されたサービスはありません`(Windows System Error 1243)**
   - 原因: 機能を `-NoRestart` で入れた**直後(再起動前)**は SMB1 サーバーの実体がまだ無く、設定できない。
   - 対応(PR #14): この手順を **try/catch で握りつぶし「再起動後に反映」として続行**するよう修正。
     → 再起動後にもう一度実行すれば EnableSMB1Protocol まで確定する想定。

3. **`Get-WindowsOptionalFeature ... 'FeatureName' に 'System.Object[]' を変換できません`**
   - 原因: `-FeatureName` は配列を受け付けない。カンマ区切りで複数渡したのが誤り。
   - 対応(PR #14): **機能ごとに1件ずつループ**して取得するよう修正。

## 未解決 / 中断した理由
- 直近のテストで **(2)(3) のエラーが再発**したが、エラーの**行番号が 44 / 52 = 旧版**のものだった。
  → リポジトリ上は #14 で修正済みなのに、**raw の古いキャッシュが落ちてきた**可能性が高い。
  （`raw.githubusercontent.com` はクエリ文字列 `?v=3` を無視してキャッシュすることがある)
- つまり「スクリプトのロジック」ではなく「**最新版が取得できていない**」疑い。ここで一旦中断。

## 再開時の手順
1. **最新版を確実に取得**(キャッシュ回避):
   - 既存の smb.ps1 を削除してから数分待って再取得、または
   - zip/clone 経由で取る:
     `iwr https://github.com/ToolShed47F/pckitting/archive/refs/heads/main.zip -OutFile "$env:USERPROFILE\Downloads\pckitting.zip"; Expand-Archive ...`
   - 取得後、新版か確認:
     `Select-String -Path .\150-Enable-SMB1Server.ps1 -Pattern "foreach (\$n in"`
     → **ヒットすれば新版**(旧版には無い)。新版は `Set-SmbServerConfiguration` が 59 行目付近。
2. 管理者PowerShellで実行(`Set-ExecutionPolicy -Scope Process Bypass -Force` 後に `.\150-Enable-SMB1Server.ps1`)。
   - 1回目: 機能が有効化され「再起動後に反映されます」「再起動が必要」と出る(エラー終了しない想定)。
3. **再起動**。
4. もう一度実行 → `EnableSMB1Protocol` を有効化、結果表で確認:
   - `SMB1Protocol-Server` が **Enabled**、`SMB1Protocol-Client` が **Disabled**(サーバーのみ)。
   - `Server EnableSMB1Protocol : True`。

## Run-Kitting との連携メモ
- 番号 **150** で呼べる。
- ただし **再起動を跨ぐ**必要があるため、本体フェーズで機能有効化 → 最後に再起動 →(必要なら)再実行で確定、の順で組む。

## 参考: 環境メモ
- テストは VirtualBox の Windows 11 VM(`Windows11 Target`)、ユーザー `admin`、作業は `Downloads` で実施。
