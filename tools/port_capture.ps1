# Porttikaappaus: kaynnistaa Godot-pelin ikkunassa ja tallentaa sarjan PNG-ruutuja.
# Kayttaa paikkakuvia (System.Drawing), ei tarvitse ffmpeg:ia.
#
#   .\tools\port_capture.ps1 -OutDir tmp\shots\port -Frames 12 -IntervalMs 800 `
#       -GodotArgs "--auto=flight","--mission=MISSIONS/MISN-1A.IFF","--autopilot","--god","--seed=12345"
#
# Tallentaa myos manifest.json: (aikaleima, ikkunan koko, Godot-argumentit).
param(
    [Parameter(Mandatory = $true)][string]$OutDir,
    [int]$Frames = 10,
    [int]$IntervalMs = 700,
    [int]$WaitMs = 6000,
    [string[]]$GodotArgs = @()
)
$ErrorActionPreference = "Stop"
$root = "C:\AI_Projektit\strike commander"
$godot = Get-ChildItem (Join-Path $root "tools\godot") -Filter "Godot*.exe" | Select-Object -First 1
if (-not $godot) { throw "Godot-binaaria ei loydy tools\godot\" }
$out = Join-Path $root $OutDir
New-Item -ItemType Directory -Force -Path $out | Out-Null

Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32Cap {
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
}
"@

$argList = @("--path", (Join-Path $root "game")) + $GodotArgs
$proc = Start-Process -FilePath $godot.FullName -ArgumentList $argList -PassThru
Write-Host "Godot kaynnissa (PID $($proc.Id)), odotan ${WaitMs} ms..."
Start-Sleep -Milliseconds $WaitMs

$proc.Refresh()
$hwnd = $proc.MainWindowHandle
$waitHwnd = 0
while ($hwnd -eq [IntPtr]::Zero -and $waitHwnd -lt 20) {
    # The Godot window can take a while to register; poll instead of failing.
    Start-Sleep -Milliseconds 500
    $proc.Refresh()
    $hwnd = $proc.MainWindowHandle
    $waitHwnd++
}
if ($hwnd -eq [IntPtr]::Zero) {
    if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
    throw "Ikkunaa ei loydy (pelkka headless-ajo tai ikkuna ei ehtinyt avautua?)"
}
[void][Win32Cap]::SetForegroundWindow($hwnd)
Start-Sleep -Milliseconds 500

$rect = New-Object Win32Cap+RECT
$manifest = @()
for ($i = 0; $i -lt $Frames; $i++) {
    if ($proc.HasExited) { Write-Host "Godot sammui kuvan $i kohdalla"; break }
    $proc.Refresh()
    $hwnd = $proc.MainWindowHandle
    if (-not [Win32Cap]::GetWindowRect($hwnd, [ref]$rect)) { throw "GetWindowRect epaonnistui" }
    $w = $rect.Right - $rect.Left
    $h = $rect.Bottom - $rect.Top
    if ($w -le 0 -or $h -le 0) { Start-Sleep -Milliseconds $IntervalMs; continue }
    $bmp = New-Object System.Drawing.Bitmap($w, $h)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.CopyFromScreen($rect.Left, $rect.Top, 0, 0, (New-Object System.Drawing.Size($w, $h)))
    $name = "shot_{0:D3}.png" -f $i
    $bmp.Save((Join-Path $out $name), [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose(); $bmp.Dispose()
    $manifest += @{ file = $name; t_ms = [int][double]::Parse((Get-Date -UFormat %s)) * 1000; w = $w; h = $h }
    Write-Host "  $name  ${w}x${h}"
    Start-Sleep -Milliseconds $IntervalMs
}

if (-not $proc.HasExited) {
    Stop-Process -Id $proc.Id -Force
    Write-Host "Godot sammutettu."
}
@{
    godot_args = $GodotArgs
    frames     = $manifest.Count
    interval_ms = $IntervalMs
    shots      = $manifest
} | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $out "manifest.json") -Encoding UTF8
Write-Host "Valmis: $out ($($manifest.Count) kuvaa)"
