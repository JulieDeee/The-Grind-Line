# The library sedan's and SUV's clean fronts (2026-12-25, VEHICLE_LIBRARY.md section 16). Studio isn't
# needed: it reads the original files in assets/vehicles and writes these next to them:
#   <Kind>Meshes.glb        two meshes: Body (without its front) and Front (bumper, grille and lamps)
#   Mask<Kind>Front.png     the front's picture, drawn here, its paint mask in the alpha
#   Mask<Kind>Body2.png     the body's picture, its paint now reaching every dark edge
#   SUVGlass2.png           the SUV's glass, the white strip over the windscreen made dark glass
# With -Pictures <folder> it also draws both cars there, in the paints of -Paints (red, blue, white,
# charcoal), to look at before anything is uploaded.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/vehicle-assets/car-fronts/make.ps1
# The shapes themselves are in CarFronts.cs (Art.SUV and Art.Sedan), in the unrolled front's own
# units: 1500 across (75 degrees each way round a vertical axis at Zc), 680 down (Y1 to Y0).
param($Pictures = "", $Paints = "red,white")
$here = Split-Path $MyInvocation.MyCommand.Path
Add-Type -Path "$here\CarFronts.cs" -ReferencedAssemblies System.Drawing, System.Web.Extensions
$A = (Resolve-Path "$here\..\..\..\assets\vehicles").Path
# where each original mesh sits in the car (GrindLineAssets.VehicleParts' Mount, and the four wheels)
$POS = @{
	SUV = @((0, 3.6365, -0.0117), (0.0014, 5.1572, 1.8449), (0.0043, 3.5792, -6.8812), (-0.0006, 3.9765, 7.5871), (-2.7564, 1.2891, -5.0649), (2.7564, 1.2891, -5.0649), (-2.7637, 1.2891, 5.0358), (2.7637, 1.2891, 5.0358))
	Sedan = @((0, 2.5206, 0), (0.0055, 3.7676, 1.286), (0.0015, 2.3007, -6.5039), (0.0029, 2.6855, 6.6448), (-2.4444, 1.0533, -4.9278), (2.4444, 1.0533, -4.9278), (-2.4478, 1.0533, 5.1038), (2.4478, 1.0533, 5.1038))
}
$PAINT = @{ red = [double[]](0.75, 0.06, 0.05); blue = [double[]](0.05, 0.14, 0.62); white = [double[]](0.95, 0.95, 0.94); charcoal = [double[]](0.2, 0.21, 0.23) }
$VIEWS = @{
	front = @((0, 3.2, -19), (0, 2.6, 0), 30); "three-quarter" = @((-8.5, 3.8, -17), (-0.4, 2.4, -3), 34); close = @((-3.2, 2.6, -14.5), (-0.5, 2.2, -7), 32)
	corner = @((3.2, 4.6, -13), (1.6, 2.4, -6.6), 26); side = @((-11, 3.2, -11), (-1.5, 2.2, -5), 30); rear = @((8.5, 4.2, 17), (0.4, 2.4, 3), 34)
}
foreach ($k in "SUV", "Sedan") {
	$ms = [Glb]::Load("$A\${k}Source.glb")
	for ($i = 0; $i -lt $ms.Count; $i++) {
		$n = if ($i -eq 0) { "" } else { "$($i + 1)" }
		$ms[$i].T = [Tex]::Load("$A\${k}Texture$n.png")
		[Place]::At($ms[$i], $POS[$k][$i][0], $POS[$k][$i][1], $POS[$k][$i][2])
	}
	$s = New-Object Spec
	$s.Amax = 75 * [Math]::PI / 180
	$s.AngLim = 74 * [Math]::PI / 180
	if ($k -eq "SUV") { $s.Zc = -4.6; $s.Y0 = 0.7; $s.Y1 = 4.5; $s.RMin = 2.45; $s.YHi = 4.05; $s.YTop = 3.45; $s.YLo = 0.86 }
	else { $s.Zc = -4.4; $s.Y0 = 0.2; $s.Y1 = 3.6; $s.RMin = 2.5; $s.YHi = 3.1; $s.YTop = 2.2; $s.YLo = 0.4 }
	$body = [Front]::Edges($ms[0].T, [Tex]::Load("$A\Mask${k}Body.png"))
	$body.Save("$A\Mask${k}Body2.png")
	$ms[0].Tint = $true
	$parts = [Front]::Split($ms[0], $s)
	[Front]::Smooth($parts[1], 4, 32)
	if ($k -eq "SUV") { $parts[1] = [Front]::Join($parts[1], $ms[2], $s, 0.62) }
	[Front]::Unroll($parts[1], $s)
	if ($k -eq "Sedan") { [Front]::Tucked($parts[1], $s, 2.2, 0.2, 0.05) }
	$trim = if ($k -eq "SUV") { [Art]::SUV(1024, 512) } else { [Art]::Sedan(1024, 512) }
	$parts[0].T = $body
	$parts[1].T = [Front]::Compose($trim, [Drawing.Color]::FromArgb(199, 196, 189))
	$parts[1].T.Save("$A\Mask${k}Front.png")
	if ($k -eq "SUV") { $ms[1].T = [Front]::Dark($ms[1].T, 0.62, 0.7); $ms[1].T.Save("$A\SUVGlass2.png") }
	$k
	[Front]::SaveGlb("$A\${k}Meshes.glb", $parts)
	if ($Pictures) {
		$car = New-Object 'System.Collections.Generic.List[Mesh]'
		foreach ($m in $parts[0], $parts[1], $ms[1], $ms[3], $ms[4], $ms[5], $ms[6], $ms[7]) { $car.Add($m) }
		foreach ($q in $Paints -split ",") { foreach ($v in $VIEWS.Keys) { $w = $VIEWS[$v]
			[R]::Render($car, [double[]]$w[0], [double[]]$w[1], $w[2], 1000, 700, $PAINT[$q], "$Pictures\$k-$q-$v.png") } }
	}
}
