<#
.SYNOPSIS
    キッティング用: ディスプレイの拡大率(拡大縮小)を 100% にする。

.DESCRIPTION
    設定 →「システム」→「ディスプレイ」→「拡大縮小」で 100% を選ぶのと同じ。
    設定画面と同じ Windows の仕組み(DisplayConfig)で、つながっているディスプレイを1台ずつ 100% にする。
    拡大率はユーザーごとの設定なので、
      - 今のユーザー … その場で 100% になる
      - 既定のユーザー(C:\Users\Default)… 今のユーザーの設定を写す。このあと初めてログオンするユーザーも 100% になる
    前のバージョンで入れた「カスタム スケーリング」が残っていれば外す。

.EXAMPLE
    .\160-Set-DisplayScale100.ps1

.NOTES
    管理者として開いたPowerShellで実行すること。
    使用者ユーザーが初めてログオンする前に、使うディスプレイをつないだ状態で実行すること。
#>

$HIVE_NAME   = 'KittingDefault'
$DEFAULT_DAT = 'C:\Users\Default\NTUSER.DAT'
$DESKTOP     = 'Control Panel\Desktop'

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class KittingDpi {
    [StructLayout(LayoutKind.Sequential)] public struct LUID { public uint LowPart; public int HighPart; }
    [StructLayout(LayoutKind.Sequential)] public struct RATIONAL { public uint Numerator; public uint Denominator; }
    [StructLayout(LayoutKind.Sequential)] public struct PATH_SOURCE_INFO { public LUID adapterId; public uint id; public uint modeInfoIdx; public uint statusFlags; }
    [StructLayout(LayoutKind.Sequential)] public struct PATH_TARGET_INFO {
        public LUID adapterId; public uint id; public uint modeInfoIdx; public uint outputTechnology; public uint rotation;
        public uint scaling; public RATIONAL refreshRate; public uint scanLineOrdering; public int targetAvailable; public uint statusFlags;
    }
    [StructLayout(LayoutKind.Sequential)] public struct PATH_INFO { public PATH_SOURCE_INFO sourceInfo; public PATH_TARGET_INFO targetInfo; public uint flags; }
    [StructLayout(LayoutKind.Sequential, Size = 64)] public struct MODE_INFO { public uint infoType; public uint id; public LUID adapterId; }
    [StructLayout(LayoutKind.Sequential)] public struct HEADER { public int type; public uint size; public LUID adapterId; public uint id; }
    [StructLayout(LayoutKind.Sequential)] public struct DPI_GET { public HEADER header; public int minScaleRel; public int curScaleRel; public int maxScaleRel; }
    [StructLayout(LayoutKind.Sequential)] public struct DPI_SET { public HEADER header; public int scaleRel; }

    [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint flags, out uint numPath, out uint numMode);
    [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint flags, ref uint numPath, [Out] PATH_INFO[] paths, ref uint numMode, [Out] MODE_INFO[] modes, IntPtr topology);
    [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(ref DPI_GET packet);
    [DllImport("user32.dll")] static extern int DisplayConfigSetDeviceInfo(ref DPI_SET packet);

    const uint QDC_ONLY_ACTIVE_PATHS = 2;
    // 拡大率の段階(%)。minScaleRel の位置が 100%
    static readonly int[] Steps = { 100, 125, 150, 175, 200, 225, 250, 300, 350, 400, 450, 500 };

    public static PATH_INFO[] GetPaths() {
        uint np, nm;
        int r = GetDisplayConfigBufferSizes(QDC_ONLY_ACTIVE_PATHS, out np, out nm);
        if (r != 0) throw new Exception("GetDisplayConfigBufferSizes: " + r);
        var paths = new PATH_INFO[np]; var modes = new MODE_INFO[nm];
        r = QueryDisplayConfig(QDC_ONLY_ACTIVE_PATHS, ref np, paths, ref nm, modes, IntPtr.Zero);
        if (r != 0) throw new Exception("QueryDisplayConfig: " + r);
        Array.Resize(ref paths, (int)np);
        return paths;
    }

    static DPI_GET Get(PATH_INFO p) {
        var g = new DPI_GET();
        g.header.type = -3; g.header.size = (uint)Marshal.SizeOf(typeof(DPI_GET));
        g.header.adapterId = p.sourceInfo.adapterId; g.header.id = p.sourceInfo.id;
        int r = DisplayConfigGetDeviceInfo(ref g);
        if (r != 0) throw new Exception("DisplayConfigGetDeviceInfo: " + r);
        return g;
    }

    // 今の拡大率(%)
    public static int GetPercent(PATH_INFO p) {
        var g = Get(p);
        int idx = g.curScaleRel - g.minScaleRel;
        return (idx >= 0 && idx < Steps.Length) ? Steps[idx] : -1;
    }

    // 100% にする
    public static void SetTo100(PATH_INFO p) {
        var g = Get(p);
        var s = new DPI_SET();
        s.header.type = -4; s.header.size = (uint)Marshal.SizeOf(typeof(DPI_SET));
        s.header.adapterId = p.sourceInfo.adapterId; s.header.id = p.sourceInfo.id;
        s.scaleRel = g.minScaleRel;
        int r = DisplayConfigSetDeviceInfo(ref s);
        if (r != 0) throw new Exception("DisplayConfigSetDeviceInfo: " + r);
    }
}
'@

function Exit-Script([int]$Code) {
    Read-Host "`nEnterキーで終了します" | Out-Null
    exit $Code
}

function Read-YesNo([string]$Message) {
    while ($true) {
        $a = Read-Host "$Message (Y/N)"
        if ($a -match '^[yYｙＹ]$') { return $true }
        if ($a -match '^[nNｎＮ]$') { return $false }
    }
}

# 前のバージョンの「カスタム スケーリング」を外す(外したら $true)
function Remove-CustomScaling([string]$Root) {
    $key = "$Root\$DESKTOP"
    $p = Get-ItemProperty -LiteralPath $key -ErrorAction SilentlyContinue
    if ($p -and $p.Win8DpiScaling -eq 1) {
        Remove-ItemProperty -LiteralPath $key -Name LogPixels -ErrorAction SilentlyContinue
        Set-ItemProperty -LiteralPath $key -Name Win8DpiScaling -Value 0 -Type DWord -ErrorAction Stop
        return $true
    }
    return $false
}

$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host 'PowerShellを「管理者として実行」で開き直してください。' -ForegroundColor Red
    Exit-Script 1
}

Write-Host '=== ディスプレイの拡大率を 100% にする ===' -ForegroundColor Cyan

$ng = $false
$needSignOut = $false

# 1. 今のユーザー: ディスプレイを1台ずつ 100% に
try {
    $paths = [KittingDpi]::GetPaths()
} catch {
    Write-Host "[NG] ディスプレイの情報を取れませんでした: $($_.Exception.Message)" -ForegroundColor Red
    Exit-Script 1
}
$n = 0
foreach ($p in $paths) {
    $n++
    try {
        $before = [KittingDpi]::GetPercent($p)
        [KittingDpi]::SetTo100($p)
        $after = [KittingDpi]::GetPercent($p)
        # カスタム スケーリングが入っているときなどは、段階のどれにも当たらず -1 が返る
        $beforeText = if ($before -lt 0) { '不明(カスタム スケーリングなど)' } else { "$before%" }
        if ($after -eq 100) { Write-Host "[OK] ディスプレイ $n : $beforeText → 100%" -ForegroundColor Green }
        else { Write-Host "[NG] ディスプレイ $n : $beforeText のままです" -ForegroundColor Red; $ng = $true }
    } catch {
        Write-Host "[NG] ディスプレイ $n : $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    }
}
try {
    if (Remove-CustomScaling 'HKCU:') {
        Write-Host '[OK] 前に入れた「カスタム スケーリング」を外しました(サインアウト後に反映)' -ForegroundColor Green
        $needSignOut = $true
    }
} catch {
    Write-Host "[NG] カスタム スケーリングを外せませんでした: $($_.Exception.Message)" -ForegroundColor Red
    $ng = $true
}

# 2. 既定のユーザー: 今のユーザーのディスプレイごとの設定を写す
$hasPerMonitor = Test-Path -LiteralPath "HKCU:\$DESKTOP\PerMonitorSettings"
reg.exe load "HKU\$HIVE_NAME" $DEFAULT_DAT | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host '[NG] 既定のユーザーの設定ファイルを開けませんでした' -ForegroundColor Red
    $ng = $true
} else {
    try {
        if ($hasPerMonitor) {
            reg.exe copy "HKCU\$DESKTOP\PerMonitorSettings" "HKU\$HIVE_NAME\$DESKTOP\PerMonitorSettings" /s /f | Out-Null
            if ($LASTEXITCODE -eq 0) { Write-Host '[OK] このあと初めてログオンするユーザーにも 100% を写しました' -ForegroundColor Green }
            else { Write-Host '[NG] 既定のユーザーに写せませんでした' -ForegroundColor Red; $ng = $true }
        } else {
            Write-Host '[NG] 今のユーザーのディスプレイごとの設定が見つからないので、既定のユーザーに写せませんでした' -ForegroundColor Red
            $ng = $true
        }
        [void](Remove-CustomScaling "Registry::HKEY_USERS\$HIVE_NAME")
    } catch {
        Write-Host "[NG] 既定のユーザーに設定できませんでした: $($_.Exception.Message)" -ForegroundColor Red
        $ng = $true
    } finally {
        [GC]::Collect()
        [GC]::WaitForPendingFinalizers()
        reg.exe unload "HKU\$HIVE_NAME" | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host '[NG] 既定のユーザーの設定ファイルを閉じられませんでした。再起動してください。' -ForegroundColor Red
        }
    }
}

if ($needSignOut -and (Read-YesNo "`n今すぐサインアウトして反映しますか?(開いているものは保存してから)")) { logoff.exe }
if ($ng) { Exit-Script 1 }
Exit-Script 0
