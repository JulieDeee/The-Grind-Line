Add-Type -AssemblyName System.Drawing
$out = $args[0]
$rnd = New-Object System.Random 1909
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
function J($v, $d) { return $v + $rnd.Next(-$d, $d + 1) }

# 1. Lumber, side: 16 boards laid flat (1.5" edges), pale pine, grain, gaps; tiles horizontally
$bmp, $g = New-Canvas 512 512
for ($i = 0; $i -lt 16; $i++) {
	$y = $i * 32
	$t = $rnd.Next(-14, 15)
	$g.FillRectangle((Br (C (226 + $t) (194 + $t) (142 + $t))), 0, $y, 512, 32)
	for ($k = 0; $k -lt 9; $k++) {
		$yy = $y + 3 + $rnd.Next(0, 26)
		$amp = $rnd.NextDouble() * 2.5
		$per = @(1, 2, 4)[$rnd.Next(0, 3)]
		$ph = $rnd.NextDouble() * 6.28
		$pen = Pn (C (180 + $t) (140 + $t) (92 + $t) ($rnd.Next(60, 140))) ($rnd.NextDouble() * 1.2 + 0.5)
		$pts = New-Object 'System.Drawing.PointF[]' 65
		for ($s = 0; $s -le 64; $s++) { $pts[$s] = New-Object System.Drawing.PointF ($s * 8), ($yy + $amp * [Math]::Sin($s * 8 / 512 * 6.2832 * $per + $ph)) }
		$g.DrawLines($pen, $pts)
	}
	if ($rnd.NextDouble() -lt 0.35) {
		$kx = $rnd.Next(20, 490); $ky = $y + $rnd.Next(8, 22)
		$g.FillEllipse((Br (C 140 96 56 200)), $kx, $ky, $rnd.Next(7, 14), 6)
	}
	$g.FillRectangle((Br (C 255 240 210 90)), 0, $y + 1, 512, 2) # rounded top edge, lit
	$g.FillRectangle((Br (C 120 86 50 120)), 0, $y + 28, 512, 2) # lower edge
	$g.FillRectangle((Br (C 62 46 30)), 0, $y + 30, 512, 2) # the gap
}
$bmp.Save("$out\sw_lumber_side.png", [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()

# 2. Lumber, ends: 4 x 16 board ends with growth rings
$bmp, $g = New-Canvas 512 512
$g.FillRectangle((Br (C 50 38 26)), 0, 0, 512, 512)
for ($r = 0; $r -lt 16; $r++) {
	for ($c = 0; $c -lt 4; $c++) {
		$x = $c * 128 + 1; $y = $r * 32 + 1
		$t = $rnd.Next(-18, 19)
		$rect = New-Object System.Drawing.Rectangle $x, $y, 126, 30
		$g.FillRectangle((Br (C (222 + $t) (186 + $t) (134 + $t))), $rect)
		$g.SetClip($rect)
		$cx = $x + $rnd.Next(10, 116); $cy = $y + @(-60, 90, -30, 70)[$rnd.Next(0, 4)]
		for ($k = 1; $k -lt 40; $k++) {
			$rad = $k * $rnd.Next(5, 8)
			$g.DrawEllipse((Pn (C (176 + $t) (132 + $t) (84 + $t) 150) 1.3), $cx - $rad, $cy - $rad, 2 * $rad, 2 * $rad)
		}
		$g.ResetClip()
		$g.DrawRectangle((Pn (C 150 110 70 160) 1), $x, $y, 125, 29)
		if ($rnd.NextDouble() -lt 0.12) { $g.FillRectangle((Br (C 40 110 170 200)), $x + 4, $y + 4, 10, 22) } # a paint mark
	}
}
$bmp.Save("$out\sw_lumber_ends.png", [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()

# products: two rows of 256 px, each a shelf of packages side by side
$font = New-Object System.Drawing.Font 'Arial', 11, ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
$fontS = New-Object System.Drawing.Font 'Arial', 8, ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
function Label($g, $text, $x, $y, $w, $col, $f = $font) {
	# one line only: shrink the type until the word fits its band (never break a word); a band too
	# narrow for 6 px type gets no label (2026-12-16 fix: "BRE", "NAIL S", "INSULATIO N")
	# The letters are filled outlines (true spacing at any size; screen text opened gaps: "SW ITCH").
	$sf = [System.Drawing.StringFormat]::GenericTypographic
	$fam = New-Object System.Drawing.FontFamily 'Arial'
	$size = $f.Size
	while ($true) {
		$p = New-Object System.Drawing.Drawing2D.GraphicsPath
		$p.AddString($text, $fam, [int][System.Drawing.FontStyle]::Bold, $size, (New-Object System.Drawing.PointF 0, 0), $sf)
		$b = $p.GetBounds()
		if ($b.Width -le $w - 4) { break }
		$size -= 0.5
		if ($size -lt 6) { return }
	}
	$m = New-Object System.Drawing.Drawing2D.Matrix
	$m.Translate([single]($x + ($w - $b.Width) / 2 - $b.X), [single]($y + 1 + ($f.Size - $b.Height) / 2 + 1 - $b.Y))
	$p.Transform($m)
	$g.FillPath((Br $col), $p)
}
function Lines($g, $x, $y, $w, $n, $col) { for ($k = 0; $k -lt $n; $k++) { $g.FillRectangle((Br $col), $x, $y + $k * 5, $w * (0.5 + 0.5 * $rnd.NextDouble()), 2) } }
function Shelf($name, $back, $items) {
	$bmp, $g = New-Canvas 512 512
	$g.FillRectangle((Br $back), 0, 0, 512, 512)
	for ($row = 0; $row -lt 2; $row++) {
		$x = 2; $y0 = $row * 256
		while ($x -lt 506) {
			$it = $items[$rnd.Next(0, $items.Count)]
			$w = $rnd.Next($it.w[0], $it.w[1] + 1)
			if ($x + $w -gt 510) { $w = 510 - $x }
			if ($w -lt 18) { break }
			if ($it.h[1] -lt 50) {
				# small packages stacked up to near the shelf above
				$y = $y0 + 252
				while ($y -gt $y0 + 40) {
					$h = [int](256 * $rnd.Next($it.h[0], $it.h[1] + 1) / 100)
					if ($y - $h -lt $y0 + 6) { break }
					$y -= $h + 2
					& $it.draw $g $x $y $w $h
				}
			} else {
				$h = [int](256 * $rnd.Next(72, 97) / 100)
				$y = $y0 + 256 - $h - 4
				& $it.draw $g $x $y $w $h
			}
			$x += $w + 3
		}
		$g.FillRectangle((Br (C 0 0 0 60)), 0, $y0 + 252, 512, 4) # the shelf's shadow line
	}
	$bmp.Save("$out\$name.png", [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()
}
function Box($g, $x, $y, $w, $h, $body, $band, $text, $tcol) {
	$g.FillRectangle((Br $body), $x, $y, $w, $h)
	$g.FillRectangle((Br $band), $x, $y + [int]($h * 0.12), $w, [int]($h * 0.2))
	Label $g $text $x ($y + [int]($h * 0.12) + 2) $w $tcol
	$g.FillRectangle((Br (C 255 255 255 40)), $x, $y, 3, $h)
	$g.FillRectangle((Br (C 0 0 0 50)), $x + $w - 3, $y, 3, $h)
}
function Card($g, $x, $y, $w, $h, $card) { $g.FillRectangle((Br $card), $x, $y, $w, $h); $g.FillEllipse((Br (C 60 60 60)), $x + $w / 2 - 4, $y + 5, 8, 6) }

# 3. Plumbing: faucet boxes, PVC fittings on cards, copper fittings, PEX coils, valves
Shelf 'sw_plumbing' (C 214 216 218) @(
	@{ w = @(70, 110); h = @(55, 80); draw = { param($g, $x, $y, $w, $h)
		Box $g $x $y $w $h (C 246 246 244) (C 30 92 168) 'FAUCET' (C 255 255 255)
		$g.DrawArc((Pn (C 150 156 162) 5), $x + $w * 0.25, $y + $h * 0.42, $w * 0.5, $h * 0.4, 180, 180)
		$g.FillRectangle((Br (C 150 156 162)), $x + $w * 0.47, $y + $h * 0.62, 6, $h * 0.25)
		Lines $g ($x + 6) ($y + $h * 0.9 - 10) ($w - 12) 2 (C 120 130 140) } },
	@{ w = @(40, 60); h = @(30, 44); draw = { param($g, $x, $y, $w, $h)
		Card $g $x $y $w $h (C 236 238 240)
		for ($k = 0; $k -lt 2; $k++) { $g.DrawArc((Pn (C 250 250 250) 9), $x + 6, $y + 18 + $k * ($h * 0.38), $w - 12, $h * 0.3, 0, 270) ; $g.DrawArc((Pn (C 190 194 198) 1), $x + 6, $y + 18 + $k * ($h * 0.38), $w - 12, $h * 0.3, 0, 270) }
		Label $g 'PVC' $x ($y + $h - 16) $w (C 30 92 168) $fontS } },
	@{ w = @(36, 54); h = @(28, 42); draw = { param($g, $x, $y, $w, $h)
		Card $g $x $y $w $h (C 250 244 226)
		for ($k = 0; $k -lt 3; $k++) { $g.FillEllipse((Br (C 196 118 70)), $x + 6 + ($k % 2) * ($w / 3), $y + 16 + $k * ($h / 4.5), $w / 2.4, $w / 2.4); $g.FillEllipse((Br (C 120 66 40)), $x + 10 + ($k % 2) * ($w / 3), $y + 20 + $k * ($h / 4.5), $w / 5, $w / 5) }
		Label $g 'COPPER' $x ($y + $h - 14) $w (C 150 80 30) $fontS } },
	@{ w = @(60, 90); h = @(45, 70); draw = { param($g, $x, $y, $w, $h)
		$col = @((C 200 40 36), (C 30 92 168), (C 240 240 236))[$rnd.Next(0, 3)]
		for ($k = 0; $k -lt 5; $k++) { $g.DrawEllipse((Pn $col 7), $x + 4 + $k * 2, $y + 8 + $k * 3, $w - 8 - $k * 4, $h - 16 - $k * 6) }
		$g.FillRectangle((Br (C 250 250 250)), $x + $w * 0.3, $y + $h * 0.4, $w * 0.4, 18); Label $g 'PEX' ($x + $w * 0.3) ($y + $h * 0.4 + 2) ($w * 0.4) (C 30 30 30) $fontS } },
	@{ w = @(44, 64); h = @(50, 70); draw = { param($g, $x, $y, $w, $h)
		Box $g $x $y $w $h (C 226 214 186) (C 60 60 64) 'VALVE' (C 255 220 90)
		$g.FillRectangle((Br (C 210 40 30)), $x + $w * 0.2, $y + $h * 0.5, $w * 0.6, 8); $g.FillEllipse((Br (C 196 150 70)), $x + $w * 0.35, $y + $h * 0.6, $w * 0.3, $w * 0.3) } }
)

# 4. Electrical: outlet and switch packs, wire coils, bulb boxes, breakers, conduit boxes
Shelf 'sw_electrical' (C 214 216 218) @(
	@{ w = @(40, 58); h = @(30, 44); draw = { param($g, $x, $y, $w, $h)
		Card $g $x $y $w $h (C 250 152 40)
		$g.FillRectangle((Br (C 248 248 244)), $x + 8, $y + 16, $w - 16, $h * 0.55)
		$g.FillRectangle((Br (C 60 60 60)), $x + $w / 2 - 6, $y + 22, 3, 7); $g.FillRectangle((Br (C 60 60 60)), $x + $w / 2 + 3, $y + 22, 3, 7)
		$g.FillRectangle((Br (C 60 60 60)), $x + $w / 2 - 6, $y + 36, 3, 7); $g.FillRectangle((Br (C 60 60 60)), $x + $w / 2 + 3, $y + 36, 3, 7)
		Label $g 'OUTLET' $x ($y + $h - 14) $w (C 255 255 255) $fontS } },
	@{ w = @(36, 52); h = @(30, 44); draw = { param($g, $x, $y, $w, $h)
		Card $g $x $y $w $h (C 40 44 50)
		$g.FillRectangle((Br (C 244 244 240)), $x + 9, $y + 16, $w - 18, $h * 0.55); $g.FillRectangle((Br (C 210 210 206)), $x + $w / 2 - 4, $y + 24, 8, $h * 0.3)
		Label $g 'SWITCH' $x ($y + $h - 14) $w (C 250 200 60) $fontS } },
	@{ w = @(60, 84); h = @(50, 75); draw = { param($g, $x, $y, $w, $h)
		$col = @((C 236 196 40), (C 236 236 232), (C 220 120 40), (C 50 120 60))[$rnd.Next(0, 4)]
		$g.FillEllipse((Br $col), $x + 2, $y + 6, $w - 4, $h - 10)
		for ($k = 1; $k -lt 6; $k++) { $g.DrawEllipse((Pn (C 0 0 0 50) 1), $x + 2 + $k * 3, $y + 6 + $k * 3, $w - 4 - $k * 6, $h - 10 - $k * 6) }
		$g.FillEllipse((Br (C 30 30 30)), $x + $w * 0.35, $y + $h * 0.38, $w * 0.3, $h * 0.22)
		$g.FillRectangle((Br (C 250 250 250)), $x + $w * 0.15, $y + $h * 0.7, $w * 0.7, 14); Label $g '12/2 WIRE' ($x + $w * 0.15) ($y + $h * 0.7) ($w * 0.7) (C 30 30 30) $fontS } },
	@{ w = @(34, 46); h = @(50, 70); draw = { param($g, $x, $y, $w, $h)
		Box $g $x $y $w $h (C 250 250 248) (C 30 140 90) 'LED' (C 255 255 255)
		$g.FillEllipse((Br (C 252 236 170)), $x + $w * 0.2, $y + $h * 0.42, $w * 0.6, $w * 0.6); $g.FillRectangle((Br (C 170 170 170)), $x + $w * 0.38, $y + $h * 0.42 + $w * 0.55, $w * 0.24, 8) } },
	@{ w = @(30, 44); h = @(55, 75); draw = { param($g, $x, $y, $w, $h)
		Box $g $x $y $w $h (C 70 74 80) (C 210 40 36) 'BREAKER' (C 255 255 255)
		$g.FillRectangle((Br (C 30 30 32)), $x + $w * 0.3, $y + $h * 0.5, $w * 0.4, $h * 0.3); $g.FillRectangle((Br (C 200 200 200)), $x + $w * 0.42, $y + $h * 0.55, $w * 0.16, $h * 0.1) } },
	@{ w = @(46, 70); h = @(35, 50); draw = { param($g, $x, $y, $w, $h)
		$g.FillRectangle((Br (C 40 110 200)), $x, $y, $w, $h); $g.DrawRectangle((Pn (C 20 70 150) 2), $x + 6, $y + 6, $w - 12, $h - 12)
		$g.FillEllipse((Br (C 20 70 150)), $x + $w / 2 - 5, $y + $h / 2 - 5, 10, 10); Label $g 'BOX' $x ($y + $h - 14) $w (C 255 255 255) $fontS } }
)

# 5. Building materials: bagged mixes, buckets, caulk and adhesive tubes, grout boxes
Shelf 'sw_building' (C 214 216 218) @(
	@{ w = @(80, 120); h = @(55, 85); draw = { param($g, $x, $y, $w, $h)
		$body = @((C 160 160 156), (C 190 170 130), (C 226 222 210))[$rnd.Next(0, 3)]
		$path = New-Object System.Drawing.Drawing2D.GraphicsPath
		$path.AddBezier($x + 2, $y + 8, $x + $w * 0.3, $y, $x + $w * 0.7, $y, $x + $w - 2, $y + 8)
		$path.AddLine($x + $w - 2, $y + 8, $x + $w, $y + $h); $path.AddLine($x + $w, $y + $h, $x, $y + $h); $path.CloseFigure()
		$g.FillPath((Br $body), $path)
		$band = @((C 200 40 36), (C 30 92 168), (C 230 170 30), (C 40 120 70))[$rnd.Next(0, 4)]
		$g.FillRectangle((Br $band), $x + 4, $y + $h * 0.3, $w - 8, $h * 0.28)
		Label $g (@('CONCRETE MIX', 'MORTAR', 'SAND MIX', 'THINSET', 'PATCH')[$rnd.Next(0, 5)]) ($x + 4) ($y + $h * 0.3 + 3) ($w - 8) (C 255 255 255)
		Lines $g ($x + 10) ($y + $h * 0.66) ($w - 20) 3 (C 80 80 80 150) } },
	@{ w = @(50, 66); h = @(45, 62); draw = { param($g, $x, $y, $w, $h)
		$g.FillRectangle((Br (C 244 244 240)), $x + 2, $y + 8, $w - 4, $h - 8); $g.FillRectangle((Br (C 230 230 226)), $x, $y, $w, 10)
		$g.FillRectangle((Br (C 30 92 168)), $x + 2, $y + $h * 0.35, $w - 4, $h * 0.3); Label $g 'JOINT' ($x + 2) ($y + $h * 0.35 + 1) ($w - 4) (C 255 255 255) $fontS ; Label $g 'COMPOUND' ($x + 2) ($y + $h * 0.35 + 11) ($w - 4) (C 255 255 255) $fontS } },
	@{ w = @(54, 80); h = @(40, 55); draw = { param($g, $x, $y, $w, $h)
		$n = [int](($w - 4) / 13)
		for ($k = 0; $k -lt $n; $k++) { $col = @((C 250 250 248), (C 236 120 40), (C 220 210 180))[$rnd.Next(0, 3)]; $g.FillRectangle((Br $col), $x + 2 + $k * 13, $y + 10, 11, $h - 10); $g.FillPolygon((Br (C 230 230 226)), @((New-Object System.Drawing.PointF ($x + 5 + $k * 13), ($y + 10)), (New-Object System.Drawing.PointF ($x + 7.5 + $k * 13), $y), (New-Object System.Drawing.PointF ($x + 10 + $k * 13), ($y + 10)))) ; $g.FillRectangle((Br (C 40 40 40 120)), $x + 2 + $k * 13, $y + $h * 0.5, 11, 4) } } },
	@{ w = @(44, 60); h = @(40, 60); draw = { param($g, $x, $y, $w, $h)
		Box $g $x $y $w $h (C 236 230 216) (C 120 70 40) 'GROUT' (C 255 255 255); Lines $g ($x + 6) ($y + $h * 0.55) ($w - 12) 3 (C 120 100 80) } },
	@{ w = @(60, 90); h = @(60, 90); draw = { param($g, $x, $y, $w, $h)
		$g.FillRectangle((Br (C 236 176 180)), $x, $y, $w, $h)
		for ($k = 0; $k -lt 6; $k++) { $g.DrawLine((Pn (C 210 140 146) 2), $x, $y + $k * $h / 6, $x + $w, $y + $k * $h / 6 + 4) }
		$g.FillRectangle((Br (C 250 250 250 200)), $x + 6, $y + $h * 0.4, $w - 12, 18); Label $g 'INSULATION' ($x + 6) ($y + $h * 0.4 + 2) ($w - 12) (C 200 60 80) $fontS } }
)

# 6. Fasteners: small boxes of screws and nails, bulk bins
Shelf 'sw_fasteners' (C 214 216 218) @(
	@{ w = @(34, 50); h = @(28, 40); draw = { param($g, $x, $y, $w, $h)
		$body = @((C 220 40 36), (C 240 190 30), (C 30 92 168), (C 40 130 70), (C 236 236 232), (C 40 40 44))[$rnd.Next(0, 6)]
		$g.FillRectangle((Br $body), $x, $y, $w, $h); $g.FillRectangle((Br (C 250 250 250)), $x + 3, $y + 4, $w - 6, $h * 0.45)
		$g.DrawLine((Pn (C 90 94 98) 2), $x + 6, $y + 4 + $h * 0.22, $x + $w - 10, $y + 4 + $h * 0.22); $g.FillRectangle((Br (C 90 94 98)), $x + $w - 11, $y + 4 + $h * 0.22 - 3, 3, 7)
		Label $g (@('SCREWS', 'DECK', 'NAILS', 'BOLTS', 'ANCHORS')[$rnd.Next(0, 5)]) $x ($y + $h * 0.55) $w (C 255 255 255) $fontS } },
	@{ w = @(34, 50); h = @(28, 40); draw = { param($g, $x, $y, $w, $h)
		$body = @((C 220 40 36), (C 240 190 30), (C 30 92 168), (C 40 40 44))[$rnd.Next(0, 4)]
		$g.FillRectangle((Br $body), $x, $y, $w, $h); Label $g (@('#8 x 2"', '3"', '1-5/8"', '16d')[$rnd.Next(0, 4)]) $x ($y + 4) $w (C 255 255 255)
		Lines $g ($x + 4) ($y + $h * 0.6) ($w - 8) 2 (C 255 255 255 160) } },
	@{ w = @(56, 80); h = @(30, 42); draw = { param($g, $x, $y, $w, $h)
		$g.FillRectangle((Br (C 70 74 80)), $x, $y, $w, $h); $g.FillRectangle((Br (C 160 164 168)), $x + 3, $y + 3, $w - 6, $h * 0.5)
		for ($k = 0; $k -lt 40; $k++) { $g.FillRectangle((Br (C (140 + $rnd.Next(0, 60)) (144 + $rnd.Next(0, 60)) (150 + $rnd.Next(0, 60)))), $x + 4 + $rnd.Next(0, $w - 10), $y + 4 + $rnd.Next(0, [int]($h * 0.45)), $rnd.Next(2, 6), 2) }
		$g.FillRectangle((Br (C 250 250 248)), $x + 6, $y + $h * 0.62, $w - 12, 11); Label $g 'BULK' ($x + 6) ($y + $h * 0.62) ($w - 12) (C 30 30 30) $fontS } }
)

# 7. Tools: pegboard with hand tools and boxed power tools
$bmp, $g = New-Canvas 512 512
$g.FillRectangle((Br (C 206 180 140)), 0, 0, 512, 512)
for ($yy = 6; $yy -lt 512; $yy += 16) { for ($xx = 6; $xx -lt 512; $xx += 16) { $g.FillEllipse((Br (C 120 96 66)), $xx, $yy, 4, 4) } }
for ($row = 0; $row -lt 2; $row++) {
	$x = 6; $y0 = $row * 256
	while ($x -lt 470) {
		$kind = $rnd.Next(0, 6)
		if ($kind -eq 0) { # hammer
			$g.FillRectangle((Br (C 60 40 24)), $x + 14, $y0 + 40, 8, 150); $g.FillRectangle((Br (C 40 40 44)), $x, $y0 + 30, 36, 16); $g.FillRectangle((Br (C 200 40 36)), $x + 12, $y0 + 140, 12, 50); $x += 46 }
		elseif ($kind -eq 1) { # level
			$g.FillRectangle((Br (C 240 190 30)), $x, $y0 + 30, 22, 200); $g.FillRectangle((Br (C 150 230 120)), $x + 5, $y0 + 120, 12, 18); $g.FillRectangle((Br (C 150 230 120)), $x + 5, $y0 + 50, 12, 10); $x += 32 }
		elseif ($kind -eq 2) { # hand saw
			$pts = @((New-Object System.Drawing.PointF ($x + 6), ($y0 + 60)), (New-Object System.Drawing.PointF ($x + 34), ($y0 + 60)), (New-Object System.Drawing.PointF ($x + 24), ($y0 + 230)), (New-Object System.Drawing.PointF ($x + 12), ($y0 + 230)))
			$g.FillPolygon((Br (C 196 200 204)), $pts); $g.FillRectangle((Br (C 200 40 36)), $x, $y0 + 24, 40, 40); $g.FillEllipse((Br (C 206 180 140)), $x + 10, $y0 + 32, 20, 14); $x += 48 }
		elseif ($kind -eq 3) { # tape measures
			for ($k = 0; $k -lt 3; $k++) { $g.FillEllipse((Br (C 240 190 30)), $x, $y0 + 40 + $k * 62, 50, 50); $g.FillEllipse((Br (C 40 40 44)), $x + 15, $y0 + 55 + $k * 62, 20, 20) }; $x += 58 }
		elseif ($kind -eq 4) { # boxed drill
			$col = @((C 240 190 30), (C 200 40 36), (C 30 110 180))[$rnd.Next(0, 3)]
			$g.FillRectangle((Br $col), $x, $y0 + 70, 84, 160); $g.FillRectangle((Br (C 30 30 32)), $x, $y0 + 70, 84, 30); Label $g 'DRILL KIT' $x ($y0 + 78) 84 (C 255 255 255)
			$g.FillRectangle((Br (C 40 40 44)), $x + 20, $y0 + 120, 46, 22); $g.FillRectangle((Br (C 40 40 44)), $x + 30, $y0 + 140, 16, 50); $x += 92 }
		else { # screwdrivers
			for ($k = 0; $k -lt 4; $k++) { $c2 = @((C 200 40 36), (C 30 110 180), (C 240 190 30), (C 40 130 70))[$k]; $g.FillRectangle((Br (C 180 184 188)), $x + 6 + $k * 14, $y0 + 110, 4, 110); $g.FillRectangle((Br $c2), $x + 3 + $k * 14, $y0 + 50, 10, 60) }; $x += 62 }
	}
}
$bmp.Save("$out\sw_tools.png", [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $bmp.Dispose()
"done"
