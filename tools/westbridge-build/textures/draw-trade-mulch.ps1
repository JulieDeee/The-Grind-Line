Add-Type -AssemblyName System.Drawing
# Hardwood bark mulch, seen from above: a seamless 512 x 512 tile of overlapping flat chips and
# splinters, lighter reddish-brown (cedar red to orange-tan), dark gaps between, each chip shaded with
# a lit edge, a cast shadow and fibres along its length. Chips near an edge are drawn again on the
# opposite side, so the tile repeats without seams.
$out = $args[0]
$rnd = New-Object System.Random 3307
$N = 512
function C($r, $g, $b, $a = 255) { [System.Drawing.Color]::FromArgb($a, [int][Math]::Max(0, [Math]::Min(255, $r)), [int][Math]::Max(0, [Math]::Min(255, $g)), [int][Math]::Max(0, [Math]::Min(255, $b))) }
$bmp = New-Object System.Drawing.Bitmap $N, $N
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'
$g.Clear((C 58 30 20))
# the dark bed between chips: soft blotches
for ($i = 0; $i -lt 900; $i++) {
	$x = $rnd.Next(0, $N); $y = $rnd.Next(0, $N); $s = $rnd.Next(6, 22); $t = $rnd.Next(-10, 12)
	$b = New-Object System.Drawing.SolidBrush (C (74 + $t) (38 + $t / 2) (26 + $t / 3) 120)
	foreach ($dx in @(-$N, 0, $N)) { foreach ($dy in @(-$N, 0, $N)) { $g.FillEllipse($b, $x + $dx, $y + $dy, $s, $s * 0.7) } }
}
function Chip($cx, $cy) {
	$len = $rnd.Next(10, 36); $wid = $rnd.Next(3, 10)
	if ($rnd.NextDouble() -lt 0.18) { $len = $rnd.Next(26, 52); $wid = $rnd.Next(2, 5) } # a splinter
	$ang = $rnd.NextDouble() * [Math]::PI
	$ca = [Math]::Cos($ang); $sa = [Math]::Sin($ang)
	# an irregular outline: 8 points round an elongated hexagon, ends ragged
	$us = @((-$len / 2), (-$len / 2 + $rnd.Next(1, 4)), (-$len / 6 + $rnd.Next(-2, 3)), ($len / 4 + $rnd.Next(-2, 3)),
		($len / 2), ($len / 2 - $rnd.Next(1, 5)), (-$len / 8 + $rnd.Next(-2, 3)), (-$len / 2 + $rnd.Next(1, 3)))
	$vs = @(($rnd.Next(-1, 2)), (-$wid / 2), (-$wid / 2 - $rnd.NextDouble()), (-$wid / 2),
		($rnd.Next(-2, 2)), ($wid / 2), ($wid / 2 + $rnd.NextDouble()), ($wid / 2))
	$pick = $rnd.NextDouble()
	if ($pick -lt 0.55) { $base = @(168, 90, 58) } elseif ($pick -lt 0.80) { $base = @(196, 116, 70) } elseif ($pick -lt 0.93) { $base = @(132, 66, 44) } else { $base = @(214, 150, 96) }
	$t = $rnd.Next(-16, 17)
	$r = $base[0] + $t; $gg = $base[1] + [int]($t * 0.7); $bb = $base[2] + [int]($t * 0.5)
	foreach ($dx in @(-$N, 0, $N)) {
		foreach ($dy in @(-$N, 0, $N)) {
			$x0 = $cx + $dx; $y0 = $cy + $dy
			if ($x0 -lt -60 -or $x0 -gt $N + 60 -or $y0 -lt -60 -or $y0 -gt $N + 60) { continue }
			$pts = New-Object 'System.Drawing.PointF[]' 8
			$sh = New-Object 'System.Drawing.PointF[]' 8
			for ($k = 0; $k -lt 8; $k++) {
				$u = $us[$k]; $v = $vs[$k]
				$pts[$k] = New-Object System.Drawing.PointF ($x0 + $u * $ca - $v * $sa), ($y0 + $u * $sa + $v * $ca)
				$sh[$k] = New-Object System.Drawing.PointF ($x0 + 1.8 + $u * $ca - $v * $sa), ($y0 + 2.2 + $u * $sa + $v * $ca)
			}
			$g.FillPolygon((New-Object System.Drawing.SolidBrush (C 20 10 6 110)), $sh)
			$g.FillPolygon((New-Object System.Drawing.SolidBrush (C $r $gg $bb)), $pts)
			# fibres along the chip
			$nf = $rnd.Next(1, 4)
			for ($f = 0; $f -lt $nf; $f++) {
				$v = ($rnd.NextDouble() - 0.5) * $wid * 0.7
				$u0 = -$len / 2 * (0.4 + 0.5 * $rnd.NextDouble()); $u1 = $len / 2 * (0.4 + 0.5 * $rnd.NextDouble())
				$dark = $rnd.NextDouble() -lt 0.6
				$pc = if ($dark) { C ($r - 46) ($gg - 30) ($bb - 20) 150 } else { C ($r + 30) ($gg + 24) ($bb + 18) 130 }
				$g.DrawLine((New-Object System.Drawing.Pen $pc, 0.8), [single]($x0 + $u0 * $ca - $v * $sa), [single]($y0 + $u0 * $sa + $v * $ca), [single]($x0 + $u1 * $ca - $v * $sa), [single]($y0 + $u1 * $sa + $v * $ca))
			}
			# the lit upper edge
			$g.DrawLine((New-Object System.Drawing.Pen (C ($r + 44) ($gg + 34) ($bb + 26) 150), 1), $pts[1], $pts[3])
		}
	}
}
for ($i = 0; $i -lt 3600; $i++) { Chip $rnd.Next(0, $N) $rnd.Next(0, $N) }
# a soft overall variation, so neighbouring tiles don't read as a grid
for ($i = 0; $i -lt 40; $i++) {
	$x = $rnd.Next(0, $N); $y = $rnd.Next(0, $N); $s = $rnd.Next(60, 140)
	$a = $rnd.Next(10, 26); $light = $rnd.NextDouble() -lt 0.5
	$b = New-Object System.Drawing.SolidBrush $(if ($light) { C 255 200 150 $a } else { C 30 12 6 $a })
	foreach ($dx in @(-$N, 0, $N)) { foreach ($dy in @(-$N, 0, $N)) { $g.FillEllipse($b, $x + $dx - $s / 2, $y + $dy - $s / 2, $s, $s) } }
}
$bmp.Save("$out\trade_mulch.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"done"
