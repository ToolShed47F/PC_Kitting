<#
.SYNOPSIS
    キッティング用: 音量をミュートにする。

.DESCRIPTION
    既定の再生デバイス(スピーカーなど)をミュートにする。
    タスクバーのスピーカーアイコンでミュートにするのと同じ。
    Windows の Core Audio を直接呼んでいるので、追加のモジュールやツールはいらない。
    すでにミュートなら何もしない。

.EXAMPLE
    .\160-Set-VolumeMute.ps1

.NOTES
    管理者でなくても動く。
    再生デバイスが1つもないPC(音源のないVMなど)では、何もせずに終わる。
#>

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

namespace KittingAudio {
    [ComImport, Guid("5CDF2C82-841E-4546-9722-0CF74078229A"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IAudioEndpointVolume {
        [PreserveSig] int RegisterControlChangeNotify(IntPtr p);
        [PreserveSig] int UnregisterControlChangeNotify(IntPtr p);
        [PreserveSig] int GetChannelCount(out uint n);
        [PreserveSig] int SetMasterVolumeLevel(float level, ref Guid ctx);
        [PreserveSig] int SetMasterVolumeLevelScalar(float level, ref Guid ctx);
        [PreserveSig] int GetMasterVolumeLevel(out float level);
        [PreserveSig] int GetMasterVolumeLevelScalar(out float level);
        [PreserveSig] int SetChannelVolumeLevel(uint ch, float level, ref Guid ctx);
        [PreserveSig] int SetChannelVolumeLevelScalar(uint ch, float level, ref Guid ctx);
        [PreserveSig] int GetChannelVolumeLevel(uint ch, out float level);
        [PreserveSig] int GetChannelVolumeLevelScalar(uint ch, out float level);
        [PreserveSig] int SetMute([MarshalAs(UnmanagedType.Bool)] bool mute, ref Guid ctx);
        [PreserveSig] int GetMute([MarshalAs(UnmanagedType.Bool)] out bool mute);
    }

    [ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMMDevice {
        [PreserveSig] int Activate(ref Guid iid, int clsCtx, IntPtr activationParams, [MarshalAs(UnmanagedType.IUnknown)] out object iface);
    }

    [ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IMMDeviceEnumerator {
        [PreserveSig] int EnumAudioEndpoints(int dataFlow, int stateMask, out IntPtr devices);
        [PreserveSig] int GetDefaultAudioEndpoint(int dataFlow, int role, out IMMDevice endpoint);
    }

    [ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")]
    class MMDeviceEnumerator { }

    public static class Speaker {
        static IAudioEndpointVolume GetVolume() {
            var enumerator = (IMMDeviceEnumerator)(new MMDeviceEnumerator());
            IMMDevice device;
            // 0 = eRender(再生), 1 = eMultimedia
            int hr = enumerator.GetDefaultAudioEndpoint(0, 1, out device);
            if (hr != 0 || device == null) { return null; }
            Guid iid = typeof(IAudioEndpointVolume).GUID;
            object o;
            Marshal.ThrowExceptionForHR(device.Activate(ref iid, 23 /* CLSCTX_ALL */, IntPtr.Zero, out o));
            return (IAudioEndpointVolume)o;
        }

        public static bool HasDevice() { return GetVolume() != null; }

        public static bool GetMute() {
            bool m;
            Marshal.ThrowExceptionForHR(GetVolume().GetMute(out m));
            return m;
        }

        public static void SetMute(bool mute) {
            Guid ctx = Guid.Empty;
            Marshal.ThrowExceptionForHR(GetVolume().SetMute(mute, ref ctx));
        }
    }
}
'@

Write-Host '=== 音量をミュートにする ===' -ForegroundColor Cyan

try {
    if (-not [KittingAudio.Speaker]::HasDevice()) {
        Write-Host '再生デバイスが見つかりません。何もしません。' -ForegroundColor Yellow
        exit 0
    }

    if ([KittingAudio.Speaker]::GetMute()) {
        Write-Host 'すでにミュートになっています。変更は不要です。' -ForegroundColor Green
        exit 0
    }

    [KittingAudio.Speaker]::SetMute($true)

    if ([KittingAudio.Speaker]::GetMute()) {
        Write-Host '[OK] ミュートにしました' -ForegroundColor Green
        exit 0
    }
    Write-Host '[NG] ミュートにできませんでした' -ForegroundColor Red
    exit 1
} catch {
    Write-Host "[NG] ミュートにできませんでした: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
