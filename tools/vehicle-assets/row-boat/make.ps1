# The two row boats' models (Julie's choice, 2026-12-24: the varnished lake boat for the first 10 finished rows, then
# the painted club boat). Studio isn't needed: it writes these in -Out (assets/vehicles):
#   RowBoatMeshes.glb       two meshes: Hull, and Oar (used at both sides)
#   RowBoatLake.png, RowBoatClub.png        each boat's picture, for both meshes
#   RowBoatRough.png, RowBoatMetal.png      how shiny and how metal each part is
# With -Pictures <folder> it also draws both boats there.
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/vehicle-assets/row-boat/make.ps1
# It prints each mesh's middle and size in the boat's own frame (the bow to -Z, its middle on the water at 0, 0, 0;
# the Oar's about its oarlock).
param($Pictures = "", $Out = "")
$here = Split-Path $MyInvocation.MyCommand.Path
$ref = "System.Drawing", "System.Web.Extensions"
$code = (Get-Content -Raw "$here\..\car-fronts\CarFronts.cs"), (Get-Content -Raw "$here\..\road-bike\RoadBike.cs"), (Get-Content -Raw "$here\RowBoat.cs")
$code = $code[0] + "`n" + (($code[1] + "`n" + $code[2]) -replace '(?m)^using .*$', '')
Add-Type -TypeDefinition ($code -replace 'using System\.Web\.Script\.Serialization;', 'using System.Web.Script.Serialization; using System.Drawing.Drawing2D;') -ReferencedAssemblies $ref
if (-not $Out) { $Out = (Resolve-Path "$here\..\..\..\assets\vehicles").Path }
$lake = [Wood]::Paint($false); $lake.Save("$Out\RowBoatLake.png")
$club = [Wood]::Paint($true); $club.Save("$Out\RowBoatClub.png")
[Wood]::Finish("$Out\RowBoatRough.png", "$Out\RowBoatMetal.png")
[Front]::SaveGlb("$Out\RowBoatMeshes.glb", @([Boat]::Hull($lake), [Boat]::Oar($lake)))
if ($Pictures) {
	$VIEWS = @{ "front" = @((9.5, 5.2, -13), (0.3, 1.1, -0.4), 27, 0.45, 0.33); "side" = @((19, 3.2, 0.6), (0, 1.2, 0), 29, -0.35, 0.36); "above" = @((0.01, 22, 1), (0, 0, 0), 36, 0.1, 0.33); "behind" = @((3.4, 7.5, 15), (0, 0.9, 0.4), 31, 0.3, 0.2); "corner" = @((4.5, 2.6, 9.5), (1.2, 0.7, 5.2), 26, 0.3, 0.2); "bow" = @((3.6, 2.2, -10), (0.2, 0.8, -5.2), 26, 0.3, 0.2); "inside" = @((4.6, 5.2, 7.2), (0, 0.4, 0.4), 40, 0.1, 0.2) }
	foreach ($boat in @{ n = "lake"; t = $lake }, @{ n = "club"; t = $club }) {
		foreach ($v in $VIEWS.Keys) { $w = $VIEWS[$v]
			$all = New-Object 'System.Collections.Generic.List[Mesh]'
			$all.Add([Boat]::Water()); $all.Add([Boat]::Hull($boat.t))
			foreach ($s in -1, 1) { $all.Add([Boat]::Set([Boat]::Oar($boat.t), $s, $w[3], $w[4], 0)) }
			if ($v -ne "inside") { foreach ($m in [Boat]::Rower($w[3], $w[4])) { $all.Add($m) } }
			[R]::Render($all, [double[]]$w[0], [double[]]$w[1], $w[2], 1200, 800, [double[]](1, 1, 1), "$Pictures\$($boat.n)-$v.png") } }
}
