# Tao bieu tuong LAWindows.ico (nhieu kich thuoc) tu logo data\logo.png: logo dat tren o vuong trang bo goc.
param([Parameter(Mandatory)][string]$Path, [string]$Source)
if (-not $Source) { $Source = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) '..\data\logo.png' }
Add-Type -AssemblyName System.Drawing
$logo = [Drawing.Image]::FromFile((Resolve-Path $Source).Path)
$sizes = 16, 20, 24, 32, 40, 48, 64, 128, 256
$pngs = foreach ($s in $sizes) {
    $bmp = New-Object Drawing.Bitmap $s, $s
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.InterpolationMode = 'HighQualityBicubic'; $g.PixelOffsetMode = 'HighQuality'; $g.CompositingQuality = 'HighQuality'
    $r = [Math]::Max(2, $s * 0.2)
    $rect = New-Object Drawing.RectangleF 0, 0, ($s - 0.5), ($s - 0.5)
    $gp = New-Object Drawing.Drawing2D.GraphicsPath; $d = $r * 2
    $gp.AddArc($rect.X, $rect.Y, $d, $d, 180, 90); $gp.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
    $gp.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90); $gp.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90); $gp.CloseFigure()
    $g.FillPath([Drawing.Brushes]::White, $gp)
    # Kich thuoc nho: logo chiem gan het o de con nhin ro
    $pad = if ($s -le 24) { $s * 0.04 } elseif ($s -le 48) { $s * 0.08 } else { $s * 0.12 }
    $g.DrawImage($logo, (New-Object Drawing.RectangleF $pad, $pad, ($s - 2 * $pad), ($s - 2 * $pad)))
    $g.Dispose()
    $ms = New-Object IO.MemoryStream; $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
    , $ms.ToArray()
}
$logo.Dispose()
# Ghi ICO (cac khung PNG)
$fs = [IO.File]::Create($Path); $w = New-Object IO.BinaryWriter $fs
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $s = $sizes[$i]; $b = if ($s -ge 256) { 0 } else { $s }
    $w.Write([byte]$b); $w.Write([byte]$b); $w.Write([byte]0); $w.Write([byte]0)
    $w.Write([uint16]1); $w.Write([uint16]32); $w.Write([uint32]$pngs[$i].Length); $w.Write([uint32]$offset)
    $offset += $pngs[$i].Length
}
foreach ($p in $pngs) { $w.Write($p) }
$w.Close()
