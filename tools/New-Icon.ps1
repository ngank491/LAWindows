# Ve bieu tuong LAWindows (o vuong bo goc xanh, chu LA trang va ngoi sao lap lanh) va luu thanh file .ico nhieu kich thuoc.
param([Parameter(Mandatory)][string]$Path)
Add-Type -AssemblyName System.Drawing
$sizes = 16, 24, 32, 48, 64, 128, 256
$pngs = foreach ($s in $sizes) {
    $bmp = New-Object Drawing.Bitmap $s, $s
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $r = [Math]::Max(3, $s * 0.22); $pad = [Math]::Max(0, [Math]::Floor($s * 0.03))
    $rect = New-Object Drawing.RectangleF $pad, $pad, ($s - 2 * $pad), ($s - 2 * $pad)
    $gp = New-Object Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $gp.AddArc($rect.X, $rect.Y, $d, $d, 180, 90); $gp.AddArc($rect.Right - $d, $rect.Y, $d, $d, 270, 90)
    $gp.AddArc($rect.Right - $d, $rect.Bottom - $d, $d, $d, 0, 90); $gp.AddArc($rect.X, $rect.Bottom - $d, $d, $d, 90, 90); $gp.CloseFigure()
    $br = New-Object Drawing.Drawing2D.LinearGradientBrush $rect, ([Drawing.Color]::FromArgb(59, 130, 246)), ([Drawing.Color]::FromArgb(29, 78, 216)), 45
    $g.FillPath($br, $gp)
    $font = New-Object Drawing.Font 'Segoe UI', ([float]($s * 0.46)), ([Drawing.FontStyle]::Bold), ([Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $g.DrawString($(if ($s -ge 24) { 'LA' } else { 'L' }), $font, [Drawing.Brushes]::White, (New-Object Drawing.RectangleF ($s * -0.04), ($s * 0.06), ($s * 0.98), $s), $sf)
    if ($s -ge 24) {
        # ngoi sao 4 canh goc tren ben phai
        $cx = $s * 0.76; $cy = $s * 0.27; $R = $s * 0.15; $q = $R * 0.28
        $pts = [Drawing.PointF[]]@(
            (New-Object Drawing.PointF $cx, ($cy - $R)), (New-Object Drawing.PointF ($cx + $q), ($cy - $q)), (New-Object Drawing.PointF ($cx + $R), $cy),
            (New-Object Drawing.PointF ($cx + $q), ($cy + $q)), (New-Object Drawing.PointF $cx, ($cy + $R)), (New-Object Drawing.PointF ($cx - $q), ($cy + $q)),
            (New-Object Drawing.PointF ($cx - $R), $cy), (New-Object Drawing.PointF ($cx - $q), ($cy - $q)))
        $g.FillPolygon((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(253, 224, 71))), $pts)
    }
    $g.Dispose()
    $ms = New-Object IO.MemoryStream; $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
    , $ms.ToArray()
}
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
