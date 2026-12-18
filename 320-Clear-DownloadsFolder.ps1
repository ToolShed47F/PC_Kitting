<#
.SYNOPSIS
    キッティング用: ダウンロードフォルダーの中身を削除する。

.DESCRIPTION
    実行したユーザーのダウンロードフォルダーの中のファイルとフォルダーを全部削除する。
    ゴミ箱には入れずに、そのまま削除する(元に戻せない)。
    消す前に中身を一覧で出し、Y を入力したときだけ削除する。
    ダウンロードフォルダーの場所を変えている場合も、変えた先を見つけて消す。

.PARAMETER Path
    消すフォルダーを指定したいときだけ使う。省略するとダウンロードフォルダー。

.EXAMPLE
    .\320-Clear-DownloadsFolder.ps1

.NOTES
    管理者でなくても動く。使用中で消せなかったものがあれば、名前を出してエラーで終わる。
#>
param(
    [string]$Path
)

Write-Host '=== ダウンロードフォルダーの中身を削除する ===' -ForegroundColor Cyan

if (-not $Path) {
    $Path = (New-Object -ComObject Shell.Application).Namespace('shell:Downloads').Self.Path
}
if (-not $Path -or -not (Test-Path -LiteralPath $Path -PathType Container)) {
    Write-Host "[NG] ダウンロードフォルダーが見つかりません: $Path" -ForegroundColor Red
    exit 1
}
$Path = (Resolve-Path -LiteralPath $Path).ProviderPath.TrimEnd('\')
Write-Host "対象: $Path"

# desktop.ini は「ダウンロード」という表示名を持っている隠しファイル。消すとフォルダ名が「Downloads」と英語で出るようになるので残す
$items = @(Get-ChildItem -LiteralPath $Path -Force | Where-Object { $_.Name -ne 'desktop.ini' })
if ($items.Count -eq 0) {
    Write-Host '消すものはありません。変更は不要です。' -ForegroundColor Green
    exit 0
}

Write-Host "`n--- 削除するもの($($items.Count) 件) ---"
$items | Sort-Object { -not $_.PSIsContainer }, Name |
    Select-Object @{ n = '名前'; e = { $_.Name } },
                  @{ n = '種類'; e = { if ($_.PSIsContainer) { 'フォルダー' } else { 'ファイル' } } },
                  @{ n = '更新日時'; e = { $_.LastWriteTime.ToString('yyyy/MM/dd HH:mm') } } |
    Format-Table -AutoSize | Out-Host

$answer = Read-Host 'ゴミ箱に入れずに削除します。元に戻せません。削除しますか？ (Y/N)'
if ($answer -notmatch '^[yY]$') {
    Write-Host '削除しませんでした。' -ForegroundColor Yellow
    exit 0
}

$failed = @()
foreach ($i in $items) {
    try {
        Remove-Item -LiteralPath $i.FullName -Recurse -Force -ErrorAction Stop
    } catch {
        $failed += $i.Name
    }
}

$deleted = $items.Count - $failed.Count
if ($failed.Count -eq 0) {
    Write-Host "[OK] $deleted 件削除しました" -ForegroundColor Green
    exit 0
}
Write-Host "[NG] $deleted 件削除しましたが、$($failed.Count) 件は使用中などで消せませんでした:" -ForegroundColor Red
$failed | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
exit 1
