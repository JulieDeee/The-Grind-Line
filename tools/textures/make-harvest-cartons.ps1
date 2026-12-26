# (World Development, 2026-12-25) Harvest Foods' printed cartons and wrapped load, with the new name.
# The six pictures behind MaterialService's GL_KFTomatoes, GL_KFFlour, GL_KFRice, GL_KFPasta, GL_KFOil
# and GL_KFWrapped (Keystone.luau's loads) still printed KEYSTONE FOODS and its gold keystone, the
# business's name until Julie renamed it on 2026-12-19. This is the script that drew them, unchanged
# but for the brand: the keystone is now the wheat mark Julie chose (HarvestEmblem.luau, design A, the
# single ear, its grains blocks as on the building's signs) and the name reads HARVEST. The kraft
# board, seams, tape, hand-hold, product names and film come from the same seeded random sequence, so
# they match the old pictures pixel for pixel (checked: the unchanged script redraws them exactly, or
# within a few anti-aliased pixels). Nothing is uploaded: Julie sees the pictures first.
#
#   powershell -File tools/textures/make-harvest-cartons.ps1 <out folder>
param([string]$dir = (Join-Path $PSScriptRoot 'out\harvest-cartons'))
Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Force $dir | Out-Null
$rand = New-Object System.Random 31
$C = [System.Drawing.Color]
function Clamp($v) { return [Math]::Max(0, [Math]::Min(255, [int]$v)) }

# ---- the ribbed cladding the old script drew first: drawn again (not saved) only so that the random
# sequence reaches the cartons where it did, which keeps their kraft board the same ----
$S = 256; $P = 64
$col = New-Object System.Drawing.Bitmap($S, $S)
$nrm = New-Object System.Drawing.Bitmap($S, $S)
for ($x = 0; $x -lt $S; $x++) {
  $u = $x % $P
  if ($u -lt 26) { $g = 206; $nx = 0.0 }
  elseif ($u -lt 32) { $g = 236; $nx = -0.72 }
  elseif ($u -lt 58) { $g = 222; $nx = 0.0 }
  else { $g = 176; $nx = 0.72 }
  $nz = [Math]::Sqrt(1 - $nx * $nx)
  $r = Clamp(128 + 127 * $nx); $b = Clamp(128 + 127 * $nz)
  for ($y = 0; $y -lt $S; $y++) {
    $n = $rand.Next(-5, 6)
    $col.SetPixel($x, $y, $C::FromArgb(255, (Clamp($g + $n)), (Clamp($g + $n)), (Clamp($g + $n + 2))))
    $nrm.SetPixel($x, $y, $C::FromArgb(255, $r, 128, $b))
  }
}
$gc = [System.Drawing.Graphics]::FromImage($col)
for ($i = 0; $i -lt 40; $i++) {
  $x = $rand.Next(0, $S); $len = $rand.Next(40, 200); $y = $rand.Next(0, $S)
  $p = New-Object System.Drawing.Pen($C::FromArgb(22, 90, 90, 96), $rand.Next(1, 3))
  $gc.DrawLine($p, $x, $y, $x, $y + $len); $p.Dispose()
}
$gc.Dispose(); $col.Dispose(); $nrm.Dispose()

# ---- kraft board base, shared by the cartons and the wrapped pallets ----
function Kraft($g, $S) {
  $g.Clear($C::FromArgb(192, 154, 108))
  for ($i = 0; $i -lt 900; $i++) {
    $y = $rand.Next(0, $S); $x = $rand.Next(-60, $S); $len = $rand.Next(20, 140); $d = $rand.Next(-14, 12)
    $p = New-Object System.Drawing.Pen($C::FromArgb(70, (Clamp(192 + $d)), (Clamp(154 + $d)), (Clamp(108 + $d))), $rand.Next(1, 3))
    $g.DrawLine($p, $x, $y, $x + $len, $y + $rand.Next(-1, 2)); $p.Dispose()
  }
  for ($i = 0; $i -lt 2500; $i++) {
    $x = $rand.Next(0, $S); $y = $rand.Next(0, $S); $d = $rand.Next(-30, 20)
    $b = New-Object System.Drawing.SolidBrush($C::FromArgb(90, (Clamp(182 + $d)), (Clamp(142 + $d)), (Clamp(98 + $d))))
    $g.FillRectangle($b, $x, $y, 2, 2); $b.Dispose()
  }
}
$NAVY = $C::FromArgb(255, 28, 44, 82)
$GOLD = $C::FromArgb(255, 200, 150, 40)

# the brand mark: HarvestEmblem design A, one ear of wheat standing on (0, 0): a stalk 1.25 high and
# 0.14 wide, four pairs of grains (0.30 x 0.64, leaning out 35 degrees, 0.37 apart from 1.02 up) and a
# grain on top (0.26 x 0.6). Drawn in the box the keystone filled: its height from 5% to 95% of it.
$EAR = @(, @(0, 0.625, 0.14, 1.25, 0))
for ($k = 1; $k -le 4; $k++) {
  $v = 1.02 + ($k - 1) * 0.37
  $EAR += , @(-0.24, $v, 0.30, 0.64, 35)
  $EAR += , @(0.24, $v, 0.30, 0.64, -35)
}
$EAR += , @(0, (1.02 + 4 * 0.37 + 0.08), 0.26, 0.6, 0)
function EarBounds {
  $v0 = 1e9; $v1 = -1e9
  foreach ($e in $EAR) {
    $a = $e[4] * [Math]::PI / 180; $c = [Math]::Cos($a); $s = [Math]::Sin($a)
    foreach ($q in @(@(-1, -1), @(1, -1), @(1, 1), @(-1, 1))) {
      $xx = $q[0] * $e[2] / 2; $yy = $q[1] * $e[3] / 2
      $v = $e[1] + $xx * $s + $yy * $c
      $v0 = [Math]::Min($v0, $v); $v1 = [Math]::Max($v1, $v)
    }
  }
  return @($v0, $v1)
}
function Mark($g, $cx, $top, $w, $h) {
  $vb = EarBounds
  $t = $top + 0.05 * $h; $btm = $top + 0.95 * $h
  $sc = ($btm - $t) / ($vb[1] - $vb[0])
  $baseY = $btm + $vb[0] * $sc
  $gb = New-Object System.Drawing.SolidBrush($GOLD)
  foreach ($e in $EAR) {
    $st = $g.Save()
    $g.TranslateTransform([float]($cx + $e[0] * $sc), [float]($baseY - $e[1] * $sc))
    $g.RotateTransform([float](-$e[4]))
    $ww = [float]($e[2] * $sc); $hh = [float]($e[3] * $sc)
    $g.FillRectangle($gb, -$ww / 2, -$hh / 2, $ww, $hh)
    $g.Restore($st)
  }
  $gb.Dispose()
}

# ---- printed cartons: kraft, seams, tape, a hand-hold, the wheat mark, the product and the brand ----
function New-Carton($name, $word, $sub) {
  $S = 512
  $bmp = New-Object System.Drawing.Bitmap($S, $S)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
  Kraft $g $S
  $seam = New-Object System.Drawing.SolidBrush($C::FromArgb(255, 96, 70, 44))
  $g.FillRectangle($seam, 0, 0, $S, 7); $g.FillRectangle($seam, 0, $S - 7, $S, 7)
  $g.FillRectangle($seam, 0, 0, 7, $S); $g.FillRectangle($seam, $S - 7, 0, 7, $S)
  $hi = New-Object System.Drawing.Pen($C::FromArgb(120, 222, 190, 146), 4)
  $g.DrawRectangle($hi, 9, 9, $S - 18, $S - 18)
  $tape = New-Object System.Drawing.SolidBrush($C::FromArgb(110, 214, 184, 140))
  $g.FillRectangle($tape, 7, 40, $S - 14, 26)
  $flap = New-Object System.Drawing.Pen($C::FromArgb(160, 120, 90, 58), 3)
  $g.DrawLine($flap, 7, 70, $S - 7, 70)
  $slot = New-Object System.Drawing.SolidBrush($C::FromArgb(255, 58, 40, 24))
  $g.FillEllipse($slot, 196, 92, 120, 34)
  # a navy panel with the wheat mark and the brand, then the product name and its pack size
  $nb = New-Object System.Drawing.SolidBrush($NAVY)
  $g.FillRectangle($nb, 70, 150, 372, 112)
  Mark $g 136 168 76 76
  $brand = New-Object System.Drawing.Font('Georgia', 40, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
  $white = New-Object System.Drawing.SolidBrush($C::FromArgb(255, 246, 242, 230))
  $g.DrawString('HARVEST', $brand, $white, 186, 166)
  $small = New-Object System.Drawing.Font('Georgia', 26, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
  $gold = New-Object System.Drawing.SolidBrush($GOLD)
  $g.DrawString('F O O D S', $small, $gold, 190, 214)
  $fmt = New-Object System.Drawing.StringFormat; $fmt.Alignment = 'Center'
  $font = New-Object System.Drawing.Font('Arial Black', 56, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
  $g.DrawString($word, $font, $nb, (New-Object System.Drawing.RectangleF(10, 292, 492, 80)), $fmt)
  $sf = New-Object System.Drawing.Font('Arial', 30, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
  $g.DrawString($sub, $sf, $nb, (New-Object System.Drawing.RectangleF(10, 382, 492, 40)), $fmt)
  $ln = New-Object System.Drawing.Pen($NAVY, 4)
  $g.DrawLine($ln, 120, 438, 392, 438)
  $g.Dispose()
  $bmp.Save((Join-Path $dir "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
}
$dot = [char]0x2022
New-Carton 'new-tomatoes' 'TOMATOES' ("CANNED  $dot  6 x 10 LB")
New-Carton 'new-flour' 'FLOUR' ("ALL-PURPOSE  $dot  50 LB")
New-Carton 'new-rice' 'RICE' ("LONG GRAIN  $dot  25 LB")
New-Carton 'new-pasta' 'PASTA' ("SPAGHETTI  $dot  20 LB")
New-Carton 'new-olive-oil' 'OLIVE OIL' ("EXTRA VIRGIN  $dot  4 x 1 GAL")

# ---- a stretch-wrapped pallet load: a grid of cartons under glossy film ----
$S = 512
$bmp = New-Object System.Drawing.Bitmap($S, $S)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
Kraft $g $S
$seam = New-Object System.Drawing.SolidBrush($C::FromArgb(255, 104, 78, 50))
foreach ($x in 0, 256) { $g.FillRectangle($seam, $x, 0, 6, $S) }
foreach ($y in 0, 170, 340) { $g.FillRectangle($seam, 0, $y, $S, 6) }
$nb = New-Object System.Drawing.SolidBrush($NAVY)
foreach ($x in 0, 256) { foreach ($y in 0, 170, 340) {
  $g.FillRectangle($nb, $x + 60, $y + 60, 136, 44)
  Mark $g ($x + 84) ($y + 66) 30 32
  $lb = New-Object System.Drawing.SolidBrush($C::FromArgb(255, 246, 242, 230))
  $g.FillRectangle($lb, $x + 108, $y + 74, 76, 6); $g.FillRectangle($lb, $x + 108, $y + 88, 56, 5)
  $lb.Dispose()
} }
$veil = New-Object System.Drawing.SolidBrush($C::FromArgb(70, 236, 240, 244))
$g.FillRectangle($veil, 0, 0, $S, $S)
for ($i = 0; $i -lt 9; $i++) {
  $y = $i * 60 + $rand.Next(-10, 10)
  $band = New-Object System.Drawing.SolidBrush($C::FromArgb(38, 250, 252, 255))
  $g.FillPolygon($band, [System.Drawing.Point[]]@((New-Object System.Drawing.Point(0, $y)), (New-Object System.Drawing.Point($S, ($y + 26))), (New-Object System.Drawing.Point($S, ($y + 70))), (New-Object System.Drawing.Point(0, ($y + 44)))))
  $band.Dispose()
}
for ($i = 0; $i -lt 70; $i++) {
  $x = $rand.Next(0, $S); $y = $rand.Next(0, $S); $len = $rand.Next(30, 160)
  $p = New-Object System.Drawing.Pen($C::FromArgb($rand.Next(40, 120), 255, 255, 255), $rand.Next(1, 4))
  $g.DrawLine($p, $x, $y, $x + $len, $y + [int]($len * 0.08)); $p.Dispose()
}
$g.Dispose()
$bmp.Save((Join-Path $dir 'new-wrapped-load.png'), [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Get-ChildItem $dir -Filter 'new-*.png' | Select-Object Name, Length | Format-Table -AutoSize | Out-String
