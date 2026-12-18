<#
.SYNOPSIS
    キッティング用: プライベート ネットワークの「ファイルとプリンターの共有」をオンにする。

.DESCRIPTION
    設定 →「ネットワークとインターネット」→「ネットワークの詳細設定」→「共有の詳細設定」→
    「プライベート ネットワーク」の「ファイルとプリンターの共有」をオンにするのと同じ。
    画面のスイッチが中で使っているのと同じ Windows の機能(ファイアウォールの EnableRuleGroup)を、
    プライベート用として呼んでいる。そのため、規則の分け方や名前も画面でオンにしたときと同じになる
    (プライベートとパブリックの両方に効く規則は、Windows がプライベート用とそれ以外に分けて、プライベート用だけをオンにする)。
    パブリックとドメインはオフのまま。サービスなど、ほかの設定は触らない。

    グループは表示名ではなく内部の名前(@FirewallAPI.dll,-28502)で指定しているので、
    日本語版でも英語版でも同じように動く。

.EXAMPLE
    .\015-Enable-FileAndPrinterSharing.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    ネットワークがパブリックのままだとこの設定は効かないので、先に 010-Set-NetworkPrivate.ps1 でプライベートにしておく。
#>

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
    exit 1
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
        Write-Host 'パブリックのネットワークがあります。そのネットワークでは共有は効かないので、010-Set-NetworkPrivate.ps1 でプライベートにしてください。' -ForegroundColor Yellow
    }
}

$rules = @(Get-NetFirewallRule -Group $FPS_GROUP -ErrorAction SilentlyContinue | Where-Object { Test-PrivateRule $_ })
if ($rules.Count -eq 0) {
    Write-Host '「ファイルとプリンターの共有」のファイアウォール規則が見つかりませんでした。' -ForegroundColor Red
    exit 1
}

Write-Host "`n--- 変更前(プライベートに効く規則) ---"
Show-Rules $rules

$ng = $false
$fw = New-Object -ComObject HNetCfg.FwPolicy2
$PROFILE_PRIVATE = 2   # NET_FW_PROFILE2_PRIVATE
if ($fw.IsRuleGroupEnabled($PROFILE_PRIVATE, $FPS_GROUP)) {
    Write-Host 'すでにオンになっています。変更は不要です。' -ForegroundColor Green
} else {
    try {
        $fw.EnableRuleGroup($PROFILE_PRIVATE, $FPS_GROUP, $true)
        if ($fw.IsRuleGroupEnabled($PROFILE_PRIVATE, $FPS_GROUP)) {
            Write-Host '[OK] プライベート ネットワークのファイルとプリンターの共有をオンにしました' -ForegroundColor Green
        } else {
            Write-Host '[NG] オンにしましたが、オンになっていません' -ForegroundColor Red
            $ng = $true
        }
    } catch {
        Write-Host "[NG] オンにできませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}

Write-Host "`n--- 変更後(プライベートに効く規則) ---"
Show-Rules @(Get-NetFirewallRule -Group $FPS_GROUP -ErrorAction SilentlyContinue | Where-Object { Test-PrivateRule $_ })
if ($ng) { exit 1 }
exit 0
