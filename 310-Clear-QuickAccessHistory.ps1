<#
.SYNOPSIS
    キッティング用: エクスプローラーのクイックアクセスの履歴を消す。

.DESCRIPTION
    エクスプローラーのクイックアクセス(ホーム)に出る履歴を消す。
      - よく使うフォルダー: ピン留めしていないものを外す。ピン留めしたものは残す。
      - 最近使用したファイル: 履歴を消す。
        (%APPDATA%\Microsoft\Windows\Recent の .lnk と、
         その中の AutomaticDestinations\5f7b5f1e01b83767.automaticDestinations-ms)
        ピン留めは別のファイル(f01b4d95cf55d32a...)に入っているので、そちらは触らない。
    ファイルそのものやフォルダーそのものは消さない。消えるのは履歴だけ。

.EXAMPLE
    .\310-Clear-QuickAccessHistory.ps1

.NOTES
    実行したユーザーの履歴が消える。管理者でなくても動く。
    開いているエクスプローラーに古い表示が残っていたら、開き直すと消えている。
#>

# クイックアクセスの一覧(ピン留め + よく使うフォルダー + 最近使用したファイル)
$QUICK_ACCESS = 'shell:::{679f85cb-0220-4080-b29b-5540cc05aab6}'
$RECENT = Join-Path $env:APPDATA 'Microsoft\Windows\Recent'
# クイックアクセスの「最近使用したファイル」を覚えているファイル
$RECENT_FILES_DB = Join-Path $RECENT 'AutomaticDestinations\5f7b5f1e01b83767.automaticDestinations-ms'

$ng = $false
$shell = New-Object -ComObject Shell.Application

function Get-QuickAccessItems {
    $ns = $shell.Namespace($QUICK_ACCESS)
    if (-not $ns) { return @() }
    return @($ns.Items() | ForEach-Object {
        [pscustomobject]@{
            Name   = $_.Name
            Path   = $_.Path
            Pinned = [bool]$_.ExtendedProperty('System.Home.IsPinned')
            Folder = [bool]$_.IsFolder
            Item   = $_
        }
    })
}

function Show-QuickAccess($Items) {
    if ($Items.Count -eq 0) { Write-Host '  (なし)'; return }
    $Items | Select-Object @{ n = '名前'; e = { $_.Name } },
                           @{ n = '種類'; e = { if ($_.Folder) { 'フォルダー' } else { 'ファイル' } } },
                           @{ n = 'ピン留め'; e = { if ($_.Pinned) { 'する' } else { '' } } },
                           @{ n = '場所'; e = { $_.Path } } |
        Format-Table -AutoSize | Out-Host
}

Write-Host '=== クイックアクセスの履歴を消す ===' -ForegroundColor Cyan

# --- よく使うフォルダー ---
$before = Get-QuickAccessItems
Write-Host "`n--- 変更前のクイックアクセス ---"
Show-QuickAccess $before

$targets = @($before | Where-Object { $_.Folder -and -not $_.Pinned })
if ($targets.Count -eq 0) {
    Write-Host 'よく使うフォルダーの履歴はありません。' -ForegroundColor Green
} else {
    foreach ($t in $targets) {
        try {
            $t.Item.InvokeVerb('removefromhome')
        } catch {
            Write-Host "[NG] $($t.Name)を外せませんでした: $($_.Exception.Message)" -ForegroundColor Red
            $ng = $true
        }
    }
    Start-Sleep -Milliseconds 500
    $left = @(Get-QuickAccessItems | Where-Object { $_.Folder -and -not $_.Pinned })
    if ($left.Count -eq 0) {
        Write-Host "[OK] よく使うフォルダーの履歴を $($targets.Count) 件消しました(ピン留めは残しています)" -ForegroundColor Green
    } else {
        Write-Host "[NG] よく使うフォルダーの履歴が $($left.Count) 件残っています" -ForegroundColor Red
        $ng = $true
    }
}

# --- 最近使用したファイル ---
$recentCount = @($before | Where-Object { -not $_.Folder -and -not $_.Pinned }).Count
$links = @(Get-ChildItem -Path $RECENT -Filter *.lnk -File -Force -ErrorAction SilentlyContinue)
if ($recentCount -eq 0 -and $links.Count -eq 0 -and -not (Test-Path $RECENT_FILES_DB)) {
    Write-Host '最近使用したファイルの履歴はありません。' -ForegroundColor Green
} else {
    $links | Remove-Item -Force -ErrorAction SilentlyContinue
    Remove-Item -Path $RECENT_FILES_DB -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 500
    $leftLinks = @(Get-ChildItem -Path $RECENT -Filter *.lnk -File -Force -ErrorAction SilentlyContinue)
    $leftFiles = @(Get-QuickAccessItems | Where-Object { -not $_.Folder -and -not $_.Pinned })
    if ($leftLinks.Count -eq 0 -and $leftFiles.Count -eq 0 -and -not (Test-Path $RECENT_FILES_DB)) {
        Write-Host "[OK] 最近使用したファイルの履歴を消しました(クイックアクセスに出ていたもの $recentCount 件)" -ForegroundColor Green
    } else {
        Write-Host "[NG] 最近使用したファイルの履歴が残っています(クイックアクセスに $($leftFiles.Count) 件)" -ForegroundColor Red
        $ng = $true
    }
}

Write-Host "`n--- 変更後のクイックアクセス ---"
Show-QuickAccess (Get-QuickAccessItems)

if ($ng) { exit 1 }
exit 0
