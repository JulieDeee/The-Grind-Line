# The Road Bike's model (Julie's choice, 2026-12-25: "B, the club bike"). Studio isn't needed: it
# writes these in assets/vehicles:
#   RoadBikeMeshes.glb      four meshes: Frame, Wheel (used at both ends), Cranks and FrontRack
#   RoadBike.png            their one picture, its paint mask in the alpha (the library's seven paints)
#   RoadBikeRough.png, RoadBikeMetal.png    how shiny and how metal each part is
# With -Pictures <folder> it also draws the bike there, in the paints of -Paints.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/vehicle-assets/road-bike/make.ps1
# It prints each mesh's middle and size in the bike's own frame (front to -Z, the ground at y 0): the
# places VehicleKit's VK.ROAD_BIKE keeps.
param($Pictures = "", $Paints = "blue")
$here = Split-Path $MyInvocation.MyCommand.Path
$ref = "System.Drawing", "System.Web.Extensions"
Add-Type -TypeDefinition ((Get-Content -Raw "$here\..\car-fronts\CarFronts.cs") + "`n" + ((Get-Content -Raw "$here\RoadBike.cs") -replace '(?m)^using .*$', '') -replace 'using System\.Web\.Script\.Serialization;', 'using System.Web.Script.Serialization; using System.Drawing.Drawing2D;') -ReferencedAssemblies $ref
$A = (Resolve-Path "$here\..\..\..\assets\vehicles").Path
$t = [Atlas]::Colour()
$t.Save("$A\RoadBike.png")
[Atlas]::Finish("$A\RoadBikeRough.png", "$A\RoadBikeMetal.png")
$parts = @([Bike]::Frame($t), [Bike]::Wheel($t), [Bike]::Cranks($t), [Bike]::Rack($t))
[Front]::SaveGlb("$A\RoadBikeMeshes.glb", $parts)
if ($Pictures) {
	$PAINT = @{ white = (1, 1, 1); silver = (0.8, 0.82, 0.85); charcoal = (0.3, 0.31, 0.33); red = (0.72, 0.1, 0.09); burgundy = (0.48, 0.08, 0.13); blue = (0.16, 0.3, 0.62); green = (0.12, 0.38, 0.22) }
	$VIEWS = @{ side = @((13, 1.9, 0), (0, 1.68, 0), 30); left = @((-13, 1.9, 0), (0, 1.68, 0), 30); "three-quarter" = @((6, 3.4, -9), (0, 1.6, -0.1), 32); rear = @((5, 3.2, 8), (0, 1.6, 0.2), 32); front = @((0.8, 2.6, -11), (0, 1.7, 0), 22); drive = @((4.5, 1.6, 1.6), (0, 1.15, 0.9), 34); bars = @((3, 4.4, -4.6), (0, 2.9, -1.2), 34) }
	$rear = $parts[1].Copy()
	for ($i = 2; $i -lt $rear.V.Length; $i += 3) { $rear.V[$i] += 3.22 }
	$car = New-Object 'System.Collections.Generic.List[Mesh]'
	foreach ($m in $parts[0], $parts[1], $rear, $parts[2]) { $car.Add($m) }
	foreach ($q in $Paints -split ",") { foreach ($v in $VIEWS.Keys) { $w = $VIEWS[$v]
		[R]::Render($car, [double[]]$w[0], [double[]]$w[1], $w[2], 1200, 800, [double[]]$PAINT[$q], "$Pictures\$q-$v.png") } }
}
