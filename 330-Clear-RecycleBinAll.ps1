<#
.SYNOPSIS
    キッティング用: ゴミ箱を空にする。

.DESCRIPTION
    デスクトップのゴミ箱を右クリック →「ごみ箱を空にする」と同じ。
    すべてのドライブのゴミ箱を空にする。確認の画面は出さない。
    すでに空なら何もしない。

.EXAMPLE
    .\330-Clear-RecycleBinAll.ps1

.NOTES
    実行したユーザーのゴミ箱が空になる。管理者でなくても動く。
    空にしたものは元に戻せない。
#>

function Get-RecycleBinCount {
    $bin = (New-Object -ComObject Shell.Application).Namespace(10)   # 10 = ゴミ箱
    if (-not $bin) { return 0 }
    return @($bin.Items()).Count
}

Write-Host '=== ゴミ箱を空にする ===' -ForegroundColor Cyan

$before = Get-RecycleBinCount
if ($before -eq 0) {
    Write-Host 'ゴミ箱はすでに空です。変更は不要です。' -ForegroundColor Green
    exit 0
}

Write-Host "ゴミ箱の中身: $before 件"

# Clear-RecycleBin はゴミ箱のないドライブ(CD ドライブなど)があると、空にできていてもエラーを出すので、
# Windows の SHEmptyRecycleBin を直接呼ぶ。
Add-Type -Namespace KittingRecycleBin -Name Native -MemberDefinition @'
[DllImport("shell32.dll", CharSet = CharSet.Unicode)]
public static extern int SHEmptyRecycleBin(IntPtr hwnd, string pszRootPath, uint dwFlags);
'@
# 1 = 確認を出さない, 2 = 進行状況を出さない, 4 = 音を出さない / ドライブ指定なし = すべてのドライブ
$hr = [KittingRecycleBin.Native]::SHEmptyRecycleBin([IntPtr]::Zero, $null, 7)
if ($hr -ne 0) {
    Write-Host ("[NG] ゴミ箱を空にできませんでした(エラーコード 0x{0:X8})" -f $hr) -ForegroundColor Red
    exit 1
}

$after = Get-RecycleBinCount
if ($after -eq 0) {
    Write-Host "[OK] ゴミ箱を空にしました($before 件)" -ForegroundColor Green
    exit 0
}
Write-Host "[NG] ゴミ箱に $after 件残っています" -ForegroundColor Red
exit 1
