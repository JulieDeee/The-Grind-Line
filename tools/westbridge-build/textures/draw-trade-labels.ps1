Add-Type -AssemblyName System.Drawing
$out = $args[0]
$rnd = New-Object System.Random 2412
function C($r, $g, $b, $a = 255) { [System.Drawing.Color]::FromArgb($a, [int][Math]::Max(0, [Math]::Min(255, $r)), [int][Math]::Max(0, [Math]::Min(255, $g)), [int][Math]::Max(0, [Math]::Min(255, $b))) }
function Br($c) { New-Object System.Drawing.SolidBrush $c }
function Pn($c, $w = 1) { New-Object System.Drawing.Pen $c, $w }
function New-Canvas($w, $h) {
	$bmp = New-Object System.Drawing.Bitmap $w, $h
	$g = [System.Drawing.Graphics]::FromImage($bmp)
	$g.SmoothingMode = 'AntiAlias'
	$g.TextRenderingHint = 'AntiAlias' # no grid-fitting: it opened gaps inside small words
	return @($bmp, $g)
}
function Txt($g, $text, $size, $col, $x, $y, $w, $h, $bold = $true, $align = 'Center') {
	$style = if ($bold) { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
	# filled letter outlines (true spacing at small sizes), never wrapped, shrunk to fit the box
	$sf = New-Object System.Drawing.StringFormat ([System.Drawing.StringFormat]::GenericTypographic)
	$sf.Alignment = $align
	$fam = New-Object System.Drawing.FontFamily 'Arial'
	while ($true) {
		$p = New-Object System.Drawing.Drawing2D.GraphicsPath
		$p.AddString($text, $fam, [int]$style, $size, (New-Object System.Drawing.PointF 0, 0), $sf)
		$b = $p.GetBounds()
		if ($b.Width -le $w - 4 -or $size -le 6) { break }
		$size -= 0.5
	}
	$dx = if ($align -eq 'Center') { $x + ($w - $b.Width) / 2 - $b.X } elseif ($align -eq 'Far') { $x + $w - 2 - $b.Width - $b.X } else { $x + 2 - $b.X }
	$m = New-Object System.Drawing.Drawing2D.Matrix
	$m.Translate([single]$dx, [single]($y + ($h - $b.Height) / 2 - $b.Y))
	$p.Transform($m)
	$g.FillPath((Br $col), $p)
}
function RRect($x, $y, $w, $h, $r) {
	$p = New-Object System.Drawing.Drawing2D.GraphicsPath
	$p.AddArc($x, $y, 2 * $r, 2 * $r, 180, 90); $p.AddArc($x + $w - 2 * $r, $y, 2 * $r, 2 * $r, 270, 90)
	$p.AddArc($x + $w - 2 * $r, $y + $h - 2 * $r, 2 * $r, 2 * $r, 0, 90); $p.AddArc($x, $y + $h - 2 * $r, 2 * $r, 2 * $r, 90, 90)
	$p.CloseFigure(); return $p
}

# 1. Drywall, a stack seen from the side: 16 bundles of two sheets a tile (paper faces, grey cores,
#    a dark gap between bundles), white end tape on some bundles. Tiles both ways.
$bmp, $g = New-Canvas 512 512
for ($b = 0; $b -lt 16; $b++) {
	$y = $b * 32
	$t = $rnd.Next(-8, 9)
	for ($s = 0; $s -lt 2; $s++) {
		$sy = $y + $s * 16
		$g.FillRectangle((Br (C (226 + $t) (226 + $t) (222 + $t))), 0, $sy, 512, 16)       # the core
		$g.FillRectangle((Br (C (244 + $t) (242 + $t) (236 + $t))), 0, $sy, 512, 3)        # the face paper, lit
		$g.FillRectangle((Br (C (196 + $t) (196 + $t) (192 + $t))), 0, $sy + 13, 512, 1)   # the back paper
		for ($k = 0; $k -lt 26; $k++) { # specks in the gypsum
			$g.FillRectangle((Br (C 200 200 196 120)), $rnd.Next(0, 510), $sy + $rnd.Next(4, 12), $rnd.Next(1, 4), 1)
		}
		$g.FillRectangle((Br (C 150 150 148)), 0, $sy + 14, 512, 2)                         # between sheets
	}
	$g.FillRectangle((Br (C 96 96 98)), 0, $y + 30, 512, 2)                                 # between bundles
	$n = $rnd.Next(0, 3)
	for ($k = 0; $k -lt $n; $k++) { # end tape across the bundle's two sheets, with printing
		$tw = $rnd.Next(56, 92); $tx = $k * 256 + $rnd.Next(0, 256 - $tw)
		$g.FillRectangle((Br (C 250 250 248)), $tx, $y + 2, $tw, 27)
		$g.FillRectangle((Br (C 220 220 216)), $tx, $y + 15, $tw, 1)
		$col = @((C 30 80 160), (C 190 40 40), (C 40 40 44))[$rnd.Next(0, 3)]
		Txt $g (@('1/2" 4x8', 'GYPSUM', '5/8" TYPE X', 'REGULAR')[$rnd.Next(0, 4)]) 9 $col $tx ($y + 2) $tw 13
		Txt $g (@('1/2" 4x8', 'GYPSUM', '5/8" TYPE X', 'REGULAR')[$rnd.Next(0, 4)]) 9 $col $tx ($y + 16) $tw 13
	}
}
$bmp.Save("$out\sw_drywall.png", [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()

# 2. Insulation bales: pink batts pressed in clear plastic, fibre waves, plastic sheen, bag seams, a
#    printed label in each 256 px cell. Tiles both ways.
$bmp, $g = New-Canvas 512 512
$g.FillRectangle((Br (C 232 156 166)), 0, 0, 512, 512)
for ($k = 0; $k -lt 220; $k++) { # the compressed batts: soft wavy fibre lines
	$yy = $rnd.Next(0, 512)
	$amp = $rnd.NextDouble() * 3 + 1
	$ph = $rnd.NextDouble() * 6.28
	$per = @(2, 4, 8)[$rnd.Next(0, 3)]
	$light = $rnd.NextDouble() -lt 0.5
	$col = if ($light) { C 250 196 204 ($rnd.Next(60, 140)) } else { C 196 112 126 ($rnd.Next(50, 120)) }
	$pts = New-Object 'System.Drawing.PointF[]' 65
	for ($s = 0; $s -le 64; $s++) { $pts[$s] = New-Object System.Drawing.PointF ($s * 8), ($yy + $amp * [Math]::Sin($s * 8 / 512 * 6.2832 * $per + $ph)) }
	$g.DrawLines((Pn $col ($rnd.NextDouble() * 2 + 0.6)), $pts)
}
for ($cx = 0; $cx -lt 2; $cx++) {
	for ($cy = 0; $cy -lt 2; $cy++) {
		$x = $cx * 256; $y = $cy * 256
		$g.FillRectangle((Br (C 150 84 96 150)), $x, $y, 3, 256)            # the bag seam
		$g.FillRectangle((Br (C 255 236 240 90)), $x + 3, $y, 3, 256)
		$g.FillRectangle((Br (C 150 84 96 110)), $x, $y + 254, 256, 2)      # the bale's lower edge
		$lx = $x + 40; $ly = $y + 70
		$g.FillPath((Br (C 250 250 248 235)), (RRect $lx $ly 176 104 8))
		$g.FillRectangle((Br (C 200 34 48)), $lx, $ly + 6, 176, 30)
		Txt $g 'INSULATION' 21 (C 255 255 255) $lx ($ly + 6) 176 30
		Txt $g 'R-19' 34 (C 200 34 48) $lx ($ly + 38) 100 40
		Txt $g "6 1/4 in`n15 x 93 in" 11 (C 40 40 44) ($lx + 96) ($ly + 40) 80 38 $false
		Txt $g "THERMAL & ACOUSTIC" 11 (C 60 60 64) $lx ($ly + 80) 176 20
	}
}
for ($k = 0; $k -lt 9; $k++) { # the plastic's sheen
	$x = $rnd.Next(-100, 480)
	$pts = @((New-Object System.Drawing.PointF $x, 0), (New-Object System.Drawing.PointF ($x + 30), 0), (New-Object System.Drawing.PointF ($x + 130), 512), (New-Object System.Drawing.PointF ($x + 100), 512))
	$g.FillPolygon((Br (C 255 255 255 ($rnd.Next(14, 34)))), $pts)
}
$bmp.Save("$out\sw_insulation.png", [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()

# 3. A breaker panel's dead front (decal, 1.2 x 1.9): main breaker, two columns of breakers, the
#    circuit directory.
$bmp, $g = New-Canvas 320 512
$grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush (New-Object System.Drawing.Point 0, 0), (New-Object System.Drawing.Point 320, 512), (C 206 210 212), (C 168 172 176)
$g.FillRectangle($grad, 0, 0, 320, 512)
$g.DrawRectangle((Pn (C 120 124 128) 4), 2, 2, 315, 507)
$g.FillRectangle((Br (C 120 124 128)), 8, 8, 304, 2)
$g.FillPath((Br (C 70 74 78)), (RRect 60 30 200 400 6))           # the opening
$g.FillPath((Br (C 30 32 36)), (RRect 116 40 88 56 4))            # the main breaker
$g.FillRectangle((Br (C 18 18 20)), 124, 58, 72, 18); $g.FillRectangle((Br (C 210 210 206)), 128, 62, 30, 10)
Txt $g 'MAIN 200A' 10 (C 230 230 226) 116 82 88 12
for ($i = 0; $i -lt 12; $i++) {
	$y = 112 + $i * 26
	foreach ($side in @(0, 1)) {
		$x = 70 + $side * 92
		$g.FillRectangle((Br (C 28 30 34)), $x, $y, 88, 22)
		$hx = if ($side -eq 0) { $x + 50 } else { $x + 6 }
		$g.FillRectangle((Br (C 12 12 14)), $hx, $y + 5, 32, 12)
		$g.FillRectangle((Br (C 70 74 80)), $hx + $(if ($rnd.NextDouble() -lt 0.9) { 0 } else { 18 }), $y + 7, 14, 8)
		$num = 1 + $i * 2 + $side
		$lx = if ($side -eq 0) { $x + 4 } else { $x + 42 }
		Txt $g "$num" 10 (C 230 230 226) $lx ($y + 4) 40 14
		$g.FillRectangle((Br (C 255 255 255 200)), $(if ($side -eq 0) { $x + 34 } else { $x + 42 }), $y + 9, 4, 4)
	}
}
$g.FillRectangle((Br (C 246 244 236)), 40, 446, 240, 50)          # the directory card
for ($k = 0; $k -lt 5; $k++) { $g.FillRectangle((Br (C 120 140 170)), 48, 452 + $k * 9, 224, 1) }
Txt $g 'CIRCUIT DIRECTORY' 10 (C 40 40 44) 40 446 240 12
$g.FillRectangle((Br (C 248 200 40)), 250, 14, 56, 18); Txt $g 'DANGER' 10 (C 20 20 20) 250 14 56 18
$bmp.Save("$out\sw_panel.png", [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()

# 4. The switches and outlets board (decal, 3 x 3): a header and 3 rows of four wall plates with
#    price tags.
$bmp, $g = New-Canvas 512 512
$g.FillRectangle((Br (C 59 70 78)), 0, 0, 512, 512)
$g.FillRectangle((Br (C 201 139 38)), 0, 0, 512, 56)
Txt $g "SWITCHES, OUTLETS & DIMMERS" 26 (C 59 70 78) 0 0 512 56
$types = @('toggle', 'rocker', 'duplex', 'gfci', 'dimmer', 'double', 'usb', 'rocker2', 'toggle', 'duplex', 'gfci', 'rocker')
$cols = @((C 248 248 244), (C 238 230 206), (C 248 248 244), (C 248 248 244), (C 40 42 46), (C 248 248 244), (C 248 248 244), (C 140 144 148), (C 238 230 206), (C 40 42 46), (C 248 248 244), (C 248 248 244))
for ($i = 0; $i -lt 12; $i++) {
	$cx = 18 + ($i % 4) * 124; $cy = 70 + [Math]::Floor($i / 4) * 146
	$w = 84; $h = 116; $x = $cx + 10; $y = $cy
	$pc = $cols[$i]
	$dark = $pc.R -lt 100
	$g.FillPath((Br (C 0 0 0 90)), (RRect ($x + 4) ($y + 5) $w $h 7))      # its shadow on the board
	$g.FillPath((Br $pc), (RRect $x $y $w $h 7))
	$g.FillRectangle((Br (C 255 255 255 $(if ($dark) { 30 } else { 120 }))), $x + 4, $y + 3, $w - 8, 4)
	$hi = if ($dark) { C 70 72 76 } else { C ([int]$pc.R - 30) ([int]$pc.G - 30) ([int]$pc.B - 28) }
	$sc = C ([int]$pc.R - 50) ([int]$pc.G - 50) ([int]$pc.B - 48)
	switch ($types[$i]) {
		'toggle' { $g.FillRectangle((Br $hi), $x + 34, $y + 38, 16, 40); $g.FillRectangle((Br $pc), $x + 37, $y + 30, 10, 26); $g.FillRectangle((Br (C 0 0 0 40)), $x + 37, $y + 54, 10, 3) }
		'double' { foreach ($dx in @(20, 48)) { $g.FillRectangle((Br $hi), $x + $dx, $y + 38, 16, 40); $g.FillRectangle((Br $pc), $x + $dx + 3, $y + 30, 10, 26) } }
		'rocker' { $g.FillPath((Br $hi), (RRect ($x + 18) ($y + 20) 48 76 4)); $g.FillRectangle((Br (C 255 255 255 $(if ($dark) { 40 } else { 160 }))), $x + 20, $y + 22, 44, 36) }
		'rocker2' { $g.FillPath((Br $hi), (RRect ($x + 18) ($y + 20) 48 76 4)); $g.FillRectangle((Br $sc), $x + 18, $y + 57, 48, 2) }
		'duplex' { foreach ($dy in @(18, 64)) { $g.FillEllipse((Br $hi), $x + 22, $y + $dy, 40, 34); $g.FillRectangle((Br (C 30 30 30)), $x + 32, $y + $dy + 8, 4, 12); $g.FillRectangle((Br (C 30 30 30)), $x + 48, $y + $dy + 8, 4, 12); $g.FillEllipse((Br (C 30 30 30)), $x + 40, $y + $dy + 23, 5, 6) } }
		'gfci' { $g.FillPath((Br $hi), (RRect ($x + 18) ($y + 14) 48 88 4)); foreach ($dy in @(20, 76)) { $g.FillRectangle((Br (C 30 30 30)), $x + 32, $y + $dy, 4, 10); $g.FillRectangle((Br (C 30 30 30)), $x + 48, $y + $dy, 4, 10) }; $g.FillRectangle((Br (C 40 40 44)), $x + 26, $y + 44, 32, 11); $g.FillRectangle((Br (C 200 40 36)), $x + 26, $y + 58, 32, 11) }
		'dimmer' { $g.FillPath((Br (C 70 72 76)), (RRect ($x + 18) ($y + 20) 48 76 4)); $g.FillRectangle((Br (C 20 20 22)), $x + 58, $y + 28, 4, 60); $g.FillRectangle((Br (C 200 200 196)), $x + 54, $y + 52, 12, 10) }
		'usb' { $g.FillEllipse((Br $hi), $x + 22, $y + 16, 40, 34); $g.FillRectangle((Br (C 30 30 30)), $x + 32, $y + 24, 4, 12); $g.FillRectangle((Br (C 30 30 30)), $x + 48, $y + 24, 4, 12); $g.FillRectangle((Br $hi), $x + 22, $y + 66, 40, 28); foreach ($dx in @(28, 44)) { $g.FillRectangle((Br (C 30 30 30)), $x + $dx, $y + 74, 12, 6) }; $g.FillRectangle((Br (C 40 120 200)), $x + 44, $y + 74, 12, 2) }
	}
	$g.FillEllipse((Br $sc), $x + $w / 2 - 3, $y + 6, 6, 6); $g.FillEllipse((Br $sc), $x + $w / 2 - 3, $y + $h - 12, 6, 6)
	$g.FillRectangle((Br (C 248 214 60)), $x + 4, $y + $h + 6, $w - 8, 18)
	Txt $g ('$' + @('2.49', '3.98', '1.29', '17.97', '12.48', '4.47', '19.98', '5.28')[$i % 8]) 13 (C 30 30 30) ($x + 4) ($y + $h + 6) ($w - 8) 18
}
$bmp.Save("$out\sw_switches.png", [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()
"done"
