<#
.SYNOPSIS
    キッティング用: DocuCentre / Apeos のプリンターを、全部「白黒」が既定になるようにする。

.DESCRIPTION
    「プリンターのプロパティ」→「詳細設定」→「標準の設定」で、カラーモードを白黒にして OK を押すのと同じ。
    プリンター自体の既定値(PC全体の既定)を変えるので、まだ個人の設定を持っていないユーザー全員に効く。

    富士フイルムのドライバーは、色の設定を Windows 標準の「カラー/白黒」の印ではなく、
    ドライバー専用の見えない部分にしまっている。標準の印を書き換えても印刷画面はカラーのままになるので、
    ドライバーごとに調べた「色が入っている場所(何バイト目か)」を直接白黒にして、確認もそこを読む。
      1. 対象のプリンターと、ドライバー名、今の既定(カラー / 白黒)を表示
      2. 下の $DRIVERS に載っているドライバーなら、色の場所を白黒(1)にして書き込む
      3. 書き込んだあとにもう一度読み直して、白黒になったかを確かめる
      4. 実行したユーザー(キッティング中の admin など)の、そのプリンターの個人の設定を消す
         (設定アプリの「印刷設定」は個人の設定が優先されるため。消すと PC 全体の既定=白黒が見える)
    $DRIVERS に載っていないドライバーは触らずに [NG] を出す。
    ドライバーのバージョンが表と違うとき、データの長さが違うとき、色の場所の値が 0(カラー)でも 1(白黒)でもないときも、
    色の場所がずれている可能性があるので触らずに [NG] を出す。

    新しい機種を足すときは、そのドライバーで「標準の設定」を白黒にしたときとカラーにしたときの
    HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers\<プリンター名> の「Default DevMode」を比べて、
    違うバイトの場所(白黒=1 / カラー=0)と、データの長さ、ドライバーのバージョンを $DRIVERS に書き足す。
    ドライバーを新しいバージョンにしたときも、同じように調べ直して $DRIVERS を直す。

.EXAMPLE
    .\Set-PrintersMonochrome.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    プリンターを追加(Add-Printers.ps1)したあとに実行すること。
    実行したユーザーの個人の設定は消すので、そのユーザーも白黒になる。
    ほかに、すでにそのプリンターの「印刷設定」を保存したことがあるユーザーがいれば、個人の設定が優先されるので、
    そのユーザーだけは自分の「印刷設定」で白黒にする。
#>

# 対象にするプリンター(名前かドライバー名に入っていれば対象)
$PATTERNS = @('*DocuCentre*', '*Apeos*')

# ドライバーごとの「色が入っている場所」。白黒 = 1 / カラー = 0
#   Enabled: $true なら白黒にする。$false にすると、そのドライバーのプリンターは対象から外す(何も表示しない)
#   Driver : ドライバー名に入っていれば、このドライバーとみなす
#   Version: ドライバーのバージョン。違ったら色の場所がずれているかもしれないので触らない
#   Length : 設定データ(Default DevMode)の長さ。違ったら別物とみなして触らない
#   Offset : 色が入っている場所(先頭を 0 番目として数える)
$DRIVERS = @(
    @{ Enabled = $false; Label = 'DocuCentre-VI C3371(FF K043a)'; Driver = '*DocuCentre-VI C3371*'; Version = '6.10.8.1'; Length = 1744; Offset = 1204 }
    @{ Enabled = $true;  Label = 'Apeos C4570';                    Driver = '*C4570*';               Version = '7.1.22.8'; Length = 1916; Offset = 1188 }
    @{ Enabled = $true;  Label = 'ApeosPort C3070(FF K006a)';     Driver = '*ApeosPort C3070*';     Version = '6.13.5.1'; Length = 1772; Offset = 1212 }
    @{ Enabled = $true;  Label = 'DocuCentre-VII C3373(FF K013a)'; Driver = '*DocuCentre-VII C3373*'; Version = '6.12.9.1'; Length = 1776; Offset = 1220 }
)

$MONO  = 1
$COLOR = 0

function Exit-Script([int]$Code) {
    exit $Code
}

# プリンター自体の既定値(PC全体の既定)を書き込むための Windows の機能
Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;

public static class PrinterGlobalDevMode {
    [StructLayout(LayoutKind.Sequential)]
    struct PRINTER_DEFAULTS { public IntPtr pDatatype; public IntPtr pDevMode; public int DesiredAccess; }

    [DllImport("winspool.drv", CharSet = CharSet.Unicode, SetLastError = true)]
    static extern bool OpenPrinter(string pPrinterName, out IntPtr phPrinter, ref PRINTER_DEFAULTS pDefault);

    [DllImport("winspool.drv", SetLastError = true)]
    static extern bool ClosePrinter(IntPtr hPrinter);

    [DllImport("winspool.drv", CharSet = CharSet.Unicode, SetLastError = true)]
    static extern bool SetPrinter(IntPtr hPrinter, int Level, IntPtr pPrinter, int Command);

    // PRINTER_INFO_8(プリンター全体の既定の DEVMODE)を書き込む
    public static void Set(string name, byte[] devMode) {
        PRINTER_DEFAULTS pd = new PRINTER_DEFAULTS();
        pd.DesiredAccess = 0x000F000C;   // PRINTER_ALL_ACCESS
        IntPtr h;
        if (!OpenPrinter(name, out h, ref pd)) throw new Win32Exception(Marshal.GetLastWin32Error());
        IntPtr pDm = Marshal.AllocHGlobal(devMode.Length);
        IntPtr pInfo = Marshal.AllocHGlobal(IntPtr.Size);
        try {
            Marshal.Copy(devMode, 0, pDm, devMode.Length);
            Marshal.WriteIntPtr(pInfo, pDm);
            if (!SetPrinter(h, 8, pInfo, 0)) throw new Win32Exception(Marshal.GetLastWin32Error());
        } finally {
            Marshal.FreeHGlobal(pDm);
            Marshal.FreeHGlobal(pInfo);
            ClosePrinter(h);
        }
    }
}
'@

# 実行したユーザーの、そのプリンターの個人の設定を消す(PC全体の既定が見えるようにする)
function Remove-UserDevMode([string]$Name) {
    $removed = $false
    foreach ($k in 'HKCU:\Printers\DevModePerUser', 'HKCU:\Printers\DevModes2') {
        if ($null -ne (Get-ItemProperty -Path $k -Name $Name -ErrorAction SilentlyContinue)) {
            Remove-ItemProperty -Path $k -Name $Name -ErrorAction SilentlyContinue
            $removed = $true
        }
    }
    return $removed
}

# プリンター自体の既定値(PC全体の既定)を読む
function Get-GlobalDevMode([string]$Name) {
    $key = "HKLM:\SYSTEM\CurrentControlSet\Control\Print\Printers\$Name"
    $v = (Get-ItemProperty -Path $key -Name 'Default DevMode' -ErrorAction SilentlyContinue).'Default DevMode'
    if ($null -eq $v) { return $null }
    return , ([byte[]]$v)   # 先頭の , は、配列をばらさずに1つのまま返すため
}

# ドライバーのバージョンを「6.10.8.1」の形で返す
function Get-DriverVersionText([string]$DriverName) {
    $d = Get-PrinterDriver -Name $DriverName -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($null -eq $d) { return '不明' }
    $v = [uint64]$d.DriverVersion
    return '{0}.{1}.{2}.{3}' -f (($v -shr 48) -band 0xffff), (($v -shr 32) -band 0xffff), (($v -shr 16) -band 0xffff), ($v -band 0xffff)
}

function Find-DriverInfo([string]$DriverName) {
    foreach ($d in $DRIVERS) { if ($DriverName -like $d.Driver) { return $d } }
    return $null
}

function Get-ColorText($DevMode, $Info) {
    if ($null -eq $Info) { return '不明(未対応のドライバー)' }
    if ($null -eq $DevMode -or $DevMode.Length -ne $Info.Length) { return '不明(データの形が違う)' }
    switch ($DevMode[$Info.Offset]) {
        $MONO   { return '白黒' }
        $COLOR  { return 'カラー' }
        default { return "不明($($DevMode[$Info.Offset]))" }
    }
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
} | Where-Object {
    # 表で無効(Enabled = $false)にしたドライバーのプリンターは、最初から対象に入れない
    $i = Find-DriverInfo $_.DriverName
    $null -eq $i -or $i.Enabled
} | Sort-Object Name)

if ($targets.Count -eq 0) {
    Write-Host 'DocuCentre / Apeos のプリンターが見つかりません。先にプリンターを追加してください。' -ForegroundColor Yellow
    Exit-Script 0
}

Write-Host "`n--- 対象のプリンター ---" -ForegroundColor Cyan
$targets | Select-Object @{ n = 'プリンター'; e = { $_.Name } },
                         @{ n = 'ドライバー'; e = { $_.DriverName } },
                         @{ n = '今の既定'; e = { Get-ColorText (Get-GlobalDevMode $_.Name) (Find-DriverInfo $_.DriverName) } } |
    Format-Table -AutoSize | Out-Host

$ng = $false
foreach ($t in $targets) {
    $info = Find-DriverInfo $t.DriverName
    if ($null -eq $info) {
        Write-Host "[NG] $($t.Name): ドライバー「$($t.DriverName)」は色の場所がまだわかっていません" -ForegroundColor Red
        $ng = $true
        continue
    }

    $ver = Get-DriverVersionText $t.DriverName
    if ($ver -ne $info.Version) {
        Write-Host "[NG] $($t.Name): ドライバーのバージョンが $ver で、調べたとき($($info.Version))と違うので触りません" -ForegroundColor Red
        Write-Host '     色の場所がずれているかもしれないので、調べ直して $DRIVERS を直してください。' -ForegroundColor Red
        $ng = $true
        continue
    }

    $dm = Get-GlobalDevMode $t.Name
    if ($null -eq $dm) {
        Write-Host "[NG] $($t.Name): 既定の設定が読めませんでした" -ForegroundColor Red
        $ng = $true
        continue
    }
    # 長さと、データの中に書いてある長さ(dmSize + dmDriverExtra)が合っているか
    $declared = [BitConverter]::ToUInt16($dm, 68) + [BitConverter]::ToUInt16($dm, 70)
    if ($dm.Length -ne $info.Length -or $declared -ne $info.Length) {
        Write-Host "[NG] $($t.Name): 設定データの形が想定と違うので触りません(長さ $($dm.Length)、想定 $($info.Length))" -ForegroundColor Red
        $ng = $true
        continue
    }

    $cur = $dm[$info.Offset]
    if ($cur -ne $MONO -and $cur -ne $COLOR) {
        Write-Host "[NG] $($t.Name): 色の場所の値が $cur で、0(カラー)でも 1(白黒)でもないので触りません" -ForegroundColor Red
        $ng = $true
        continue
    }

    if ($cur -eq $MONO) {
        Write-Host "[OK] $($t.Name) はもう白黒です" -ForegroundColor Green
    } else {
        try {
            $dm[$info.Offset] = $MONO
            [PrinterGlobalDevMode]::Set($t.Name, $dm)
            Start-Sleep -Seconds 1
            $now = Get-ColorText (Get-GlobalDevMode $t.Name) $info
            if ($now -eq '白黒') {
                Write-Host "[OK] $($t.Name) を白黒にしました" -ForegroundColor Green
            } else {
                Write-Host "[NG] $($t.Name) は書き込みましたが、確認すると「$now」です" -ForegroundColor Red
                $ng = $true
                continue
            }
        } catch {
            Write-Host "[NG] $($t.Name) を設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
            $ng = $true
            continue
        }
    }

    if (Remove-UserDevMode $t.Name) {
        Write-Host "     $env:USERNAME の個人の設定を消しました(印刷設定も白黒になります)"
    }
}

if ($ng) {
    Write-Host "`nうまくいかなかったプリンターは、「プリンターのプロパティ」→「詳細設定」→「標準の設定」で白黒にしてください。" -ForegroundColor Yellow
    Exit-Script 1
}
Exit-Script 0
