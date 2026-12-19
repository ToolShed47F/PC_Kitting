<#
.SYNOPSIS
    キッティング用: 前に使っていたフォルダと新しい版のフォルダを比べて、違うファイルと違う行を出す。

.DESCRIPTION
    会社で直したところを思い出すために使う。
    前のフォルダ(-Old)のファイルごとに、新しい版(このスクリプトのあるフォルダ)の同じファイルを探して比べる。
      ・同じ名前のファイル
      ・番号を付けた名前になったファイル(例: Set-SleepNever.ps1 → 045-Set-SleepNever.ps1)
    結果は次の3つに分けて出す。
      [違う]           … 中身が違う。前の版だけにある行と、新しい版だけにある行を出す
      [新しい版に無い]  … 前のフォルダにしかないファイル
      同じ             … 数だけ出す
    何も書き換えない。

.EXAMPLE
    .\Compare-KittingFolders.ps1 -Old "$env:USERPROFILE\Downloads\pckitting_old\pckitting-main"

.NOTES
    管理者でなくても動く。
    [違う] に出た行のうち、会社で直したものを「会社での修正メモ.txt」に書いておくと、家の版に取り込める。
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$Old,                    # 前に使っていたフォルダ
    [string]$New = $PSScriptRoot,    # 新しい版のフォルダ(省略するとこのスクリプトのあるフォルダ)
    [int]$MaxLines = 40              # 1ファイルで出す違う行の数の上限
)

$EXTS = '.ps1', '.txt', '.csv', '.xml', '.bat'

Write-Host '=== 前のフォルダと新しい版を比べる ===' -ForegroundColor Cyan

foreach ($p in $Old, $New) {
    if (-not (Test-Path -LiteralPath $p -PathType Container)) {
        Write-Host "[NG] フォルダが見つかりません: $p" -ForegroundColor Red
        exit 1
    }
}
$Old = (Resolve-Path -LiteralPath $Old).ProviderPath.TrimEnd('\')
$New = (Resolve-Path -LiteralPath $New).ProviderPath.TrimEnd('\')
Write-Host "  前の版    : $Old"
Write-Host "  新しい版  : $New"

# 新しい版のファイルを、相対パスと「番号を取った名前」で引けるようにする
$newByRel  = @{}
$newByBare = @{}
foreach ($f in Get-ChildItem -LiteralPath $New -File -Recurse) {
    if ($EXTS -notcontains $f.Extension.ToLower()) { continue }
    $rel = $f.FullName.Substring($New.Length).TrimStart('\')
    $newByRel[$rel.ToLower()] = $f
    $bare = ($f.Name -replace '^\d+-', '').ToLower()
    if (-not $newByBare.ContainsKey($bare) -or $f.DirectoryName -eq $New) { $newByBare[$bare] = $f }
}

function Read-Lines([string]$Path) {
    @(Get-Content -LiteralPath $Path -Encoding UTF8 -ErrorAction SilentlyContinue)
}

$same = 0
$diff = @()
$missing = @()
foreach ($f in Get-ChildItem -LiteralPath $Old -File -Recurse) {
    if ($EXTS -notcontains $f.Extension.ToLower()) { continue }
    if ($f.Name -like 'kitting_*.log') { continue }
    $rel = $f.FullName.Substring($Old.Length).TrimStart('\')

    $match = $newByRel[$rel.ToLower()]
    if (-not $match) { $match = $newByBare[($f.Name -replace '^\d+-', '').ToLower()] }
    if (-not $match) { $missing += $rel; continue }

    if ((Get-FileHash -LiteralPath $f.FullName).Hash -eq (Get-FileHash -LiteralPath $match.FullName).Hash) { $same++; continue }

    $a = Read-Lines $f.FullName
    $b = Read-Lines $match.FullName
    if ($a.Count -eq 0 -or $b.Count -eq 0) {   # 片方が空のファイル(Compare-Object は空を受け付けない)
        $cmp = @($a | ForEach-Object { [pscustomobject]@{ InputObject = $_; SideIndicator = '<=' } }) +
               @($b | ForEach-Object { [pscustomobject]@{ InputObject = $_; SideIndicator = '=>' } })
    } else {
        $cmp = @(Compare-Object -ReferenceObject $a -DifferenceObject $b -SyncWindow 200)
    }
    if ($cmp.Count -eq 0) { $same++; continue }   # 文字コードや改行だけの違い
    $diff += [pscustomobject]@{
        Old  = $rel
        New  = $match.FullName.Substring($New.Length).TrimStart('\')
        Only = $cmp
    }
}

# 結果
Write-Host ''
Write-Host "--- 違うファイル($($diff.Count) 個) ---" -ForegroundColor Cyan
if ($diff.Count -eq 0) { Write-Host '  ありません。' -ForegroundColor Green }
foreach ($d in $diff) {
    Write-Host ''
    if ($d.Old -eq $d.New) { Write-Host "[違う] $($d.Old)" -ForegroundColor Yellow }
    else { Write-Host "[違う] $($d.Old)  →  新しい版では $($d.New)" -ForegroundColor Yellow }
    $shown = 0
    foreach ($c in $d.Only) {
        if ($shown -ge $MaxLines) {
            Write-Host "    … ほかに $($d.Only.Count - $shown) 行あります(-MaxLines で増やせます)" -ForegroundColor DarkGray
            break
        }
        if ($c.SideIndicator -eq '<=') { Write-Host ('    前の版だけ   | ' + $c.InputObject) -ForegroundColor Red }
        else                           { Write-Host ('    新しい版だけ | ' + $c.InputObject) -ForegroundColor Green }
        $shown++
    }
}

Write-Host ''
Write-Host "--- 新しい版に無いファイル($($missing.Count) 個) ---" -ForegroundColor Cyan
if ($missing.Count -eq 0) { Write-Host '  ありません。' -ForegroundColor Green }
foreach ($m in $missing) { Write-Host "[新しい版に無い] $m" -ForegroundColor Yellow }

Write-Host ''
Write-Host "[OK] 比べ終わりました。同じ $same 個 / 違う $($diff.Count) 個 / 新しい版に無い $($missing.Count) 個" -ForegroundColor Green
Write-Host '  前の版だけにある行(赤)に、会社で直したところが入っています。' -ForegroundColor DarkGray
exit 0
