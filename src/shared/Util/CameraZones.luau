--!strict
-- Camera zones (2026-12-25, with Residential): the sums behind CameraZoneController. On a steep
-- stair the camera of a player zoomed far out goes through a floor or a wall and jumps in, and back
-- out a step later. A zone is an unseen box round such a stair (a part tagged CameraZone, its MaxZoom
-- in studs); inside it the camera eases in to that distance, and on the way out it goes back to the
-- distance the player had chosen.
-- No Roblox APIs beyond Vector3, so it can be tested with Lune.
local CameraZones = {}

CameraZones.TAG = "CameraZone"
CameraZones.MAX_ZOOM = 5 -- studs, where a zone doesn't say
CameraZones.OUTSET = 1 -- studs past its edge before a zone lets go, so its edge never flickers
CameraZones.NEAR = 150 -- studs: farther than this from every zone, nothing is worked out

local EASE = 0.12 -- seconds: how quickly the distance closes in on where it's going
local DONE = 0.05 -- studs: near enough

-- Is a point (in the box's own space) inside the box? `inside`: it was already, so it stays in until
-- it's OUTSET past the edge.
function CameraZones.within(point: Vector3, size: Vector3, inside: boolean): boolean
	local grow = if inside then CameraZones.OUTSET else 0
	return math.abs(point.X) <= size.X / 2 + grow
		and math.abs(point.Y) <= size.Y / 2 + grow
		and math.abs(point.Z) <= size.Z / 2 + grow
end

-- The distance the player has chosen, from what's on screen. With the space behind the camera clear
-- it's the distance seen; with something behind it (the camera has been pushed in) the last one known
-- stands, unless this one is farther.
function CameraZones.chosen(before: number, seen: number, clear: boolean): number
	return if clear then seen else math.max(before, seen)
end

-- The same inside a zone, whose own limit holds the camera in: only closer than the limit is a choice.
function CameraZones.chosenInside(before: number, seen: number, clear: boolean, limit: number): number
	return if clear and seen < limit - 0.5 then seen else before
end

-- One step of the way from one distance to another, and whether it's there.
function CameraZones.step(at: number, to: number, dt: number): (number, boolean)
	local nextAt = to + (at - to) * math.exp(-dt / EASE)
	if math.abs(nextAt - to) <= DONE then
		return to, true
	end
	return nextAt, false
end

return CameraZones
