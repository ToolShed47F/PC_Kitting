<#
.SYNOPSIS
    キッティング用: ダウンロードフォルダーの中身を削除する。

.DESCRIPTION
    実行したユーザーのダウンロードフォルダーの中のファイルとフォルダーを全部削除する。
    ゴミ箱には入れずに、そのまま削除する(元に戻せない)。
    ダウンロードフォルダーの場所を変えている場合も、変えた先を見つけて消す。

    このスクリプト自身がダウンロードフォルダーの中にある場合(Downloads\pckitting から実行したときなど)は、
    実行中のフォルダーだけは残す。消すと実行中に自分自身を消すことになるため。

.PARAMETER Path
    消すフォルダーを指定したいときだけ使う。省略するとダウンロードフォルダー。

.EXAMPLE
    .\Clear-DownloadsFolder.ps1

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

# このスクリプトが中にあれば、ダウンロードフォルダー直下のその入れ物フォルダーは残す
$keep = $null
$self = $PSScriptRoot.TrimEnd('\')
if ($self -like "$Path\*") {
    $keep = Join-Path $Path ($self.Substring($Path.Length + 1).Split('\')[0])
    Write-Host "実行中のフォルダーは残します: $keep" -ForegroundColor Yellow
}

$items = @(Get-ChildItem -LiteralPath $Path -Force | Where-Object { $_.FullName -ne $keep })
if ($items.Count -eq 0) {
    Write-Host '消すものはありません。変更は不要です。' -ForegroundColor Green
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
