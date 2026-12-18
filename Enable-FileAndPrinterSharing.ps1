<#
.SYNOPSIS
    キッティング用: プライベート ネットワークの「ファイルとプリンターの共有」をオンにする。

.DESCRIPTION
    設定 →「ネットワークとインターネット」→「ネットワークの詳細設定」→「共有の詳細設定」→
    「プライベート ネットワーク」の「ファイルとプリンターの共有」をオンにするのと同じ。
    中身は、Windows ファイアウォールの「ファイルとプリンターの共有」グループのうち、
    プライベートに効く規則を有効にしている。パブリックとドメイン用の規則は触らない。
    プライベートとパブリックの両方に効く規則がオフになっていたときは、パブリックまで開かないように
    プライベートだけに効くように変えてからオンにする。
    あわせて、ファイル共有を受け付ける「Server」サービスが止まっていたら開始する。

    グループは表示名ではなく内部の名前(@FirewallAPI.dll,-28502)で指定しているので、
    日本語版でも英語版でも同じように動く。

.EXAMPLE
    .\Enable-FileAndPrinterSharing.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    ネットワークがパブリックのままだとこの設定は効かないので、先に Set-NetworkPrivate.ps1 でプライベートにしておく。
#>

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

# 「ファイルとプリンターの共有」グループの内部の名前
$FPS_GROUP = '@FirewallAPI.dll,-28502'

$CATEGORY_JA = @{ Public = 'パブリック'; Private = 'プライベート'; DomainAuthenticated = 'ドメイン' }

# 規則がプライベートに効くか(Profile が Any か、Private を含む)
function Test-PrivateRule($Rule) {
    $p = "$($Rule.Profile)"
    return ($p -eq 'Any' -or $p -match 'Private')
}

function Show-Rules($Rules) {
    $Rules | Sort-Object DisplayName |
        Select-Object @{ n = '規則'; e = { $_.DisplayName } },
                      @{ n = 'プロファイル'; e = { "$($_.Profile)" } },
                      @{ n = '有効'; e = { if ("$($_.Enabled)" -eq 'True') { 'オン' } else { 'オフ' } } } |
        Format-Table -AutoSize | Out-Host
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== プライベート ネットワークの「ファイルとプリンターの共有」をオンにする ===' -ForegroundColor Cyan

# 今つながっているネットワークの種類を見せる(パブリックだとこの設定は効かない)
$profiles = @(Get-NetConnectionProfile)
if ($profiles.Count -gt 0) {
    Write-Host "`n--- 今つながっているネットワーク ---"
    $profiles | Select-Object @{ n = 'アダプター'; e = { $_.InterfaceAlias } },
                              @{ n = 'ネットワーク名'; e = { $_.Name } },
                              @{ n = '種類'; e = { $CATEGORY_JA["$($_.NetworkCategory)"] } } |
        Format-Table -AutoSize | Out-Host
    if (@($profiles | Where-Object NetworkCategory -eq 'Public').Count -gt 0) {
        Write-Host 'パブリックのネットワークがあります。そのネットワークでは共有は効かないので、Set-NetworkPrivate.ps1 でプライベートにしてください。' -ForegroundColor Yellow
    }
}

$rules = @(Get-NetFirewallRule -Group $FPS_GROUP -ErrorAction SilentlyContinue | Where-Object { Test-PrivateRule $_ })
if ($rules.Count -eq 0) {
    Write-Host '「ファイルとプリンターの共有」のファイアウォール規則が見つかりませんでした。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host "`n--- 変更前(プライベートに効く規則) ---"
Show-Rules $rules

$targets = @($rules | Where-Object { "$($_.Enabled)" -ne 'True' })
$ng = $false
if ($targets.Count -eq 0) {
    Write-Host 'すべてオンになっています。ファイアウォールの変更は不要です。' -ForegroundColor Green
} else {
    foreach ($r in $targets) {
        try {
            # パブリックにも効く規則(Private, Public など)は、パブリックまで開かないようにプライベートだけにしてからオンにする
            $p = "$($r.Profile)"
            $note = ''
            if ($p -eq 'Any' -or $p -match 'Public') {
                Set-NetFirewallRule -Name $r.Name -Profile Private -ErrorAction Stop
                $note = "($p → Private にしてから)"
            }
            Enable-NetFirewallRule -Name $r.Name -ErrorAction Stop
            Write-Host "[OK] $($r.DisplayName)を$($note)オンにしました" -ForegroundColor Green
        } catch {
            Write-Host "[NG] $($r.DisplayName)をオンにできませんでした: $($_.Exception.Message)" -ForegroundColor Red
            $ng = $true
        }
    }
}

# ファイル共有を受け付ける「Server」サービス(LanmanServer)が動いているか
$svc = Get-Service -Name LanmanServer -ErrorAction SilentlyContinue
if ($svc) {
    if ($svc.StartType -eq 'Disabled') {
        try {
            Set-Service -Name LanmanServer -StartupType Automatic -ErrorAction Stop
            Write-Host '[OK] Server サービスが無効になっていたので、自動にしました' -ForegroundColor Green
        } catch {
            Write-Host "[NG] Server サービスを自動にできませんでした: $($_.Exception.Message)" -ForegroundColor Red
            $ng = $true
        }
    }
    if ((Get-Service -Name LanmanServer).Status -ne 'Running') {
        try {
            Start-Service -Name LanmanServer -ErrorAction Stop
            Write-Host '[OK] Server サービスを開始しました' -ForegroundColor Green
        } catch {
            Write-Host "[NG] Server サービスを開始できませんでした: $($_.Exception.Message)" -ForegroundColor Red
            $ng = $true
        }
    }
}

Write-Host "`n--- 変更後(プライベートに効く規則) ---"
Show-Rules @(Get-NetFirewallRule -Group $FPS_GROUP -ErrorAction SilentlyContinue | Where-Object { Test-PrivateRule $_ })
if ($ng) { Exit-Script 1 }
Exit-Script 0
