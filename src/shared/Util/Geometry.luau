--!strict
-- Small flat-ground geometry helpers. Pure Luau (testable with Lune).

local Geometry = {}

-- Distance across the ground (ignoring height) from a point to an axis-aligned rectangle;
-- 0 when the point is over the rectangle. Job sites (lawns, beds, driveways) are axis-aligned.
function Geometry.distanceToRect(
	x: number,
	z: number,
	minX: number,
	minZ: number,
	maxX: number,
	maxZ: number
): number
	local dx = math.max(minX - x, 0, x - maxX)
	local dz = math.max(minZ - z, 0, z - maxZ)
	return math.sqrt(dx * dx + dz * dz)
end

return Geometry
