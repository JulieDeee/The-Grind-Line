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

local STEADY = 3 -- looks in a row that a distance has to last to count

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

-- The distance the player has chosen. Roblox doesn't say what it is, and what's on screen is often
-- less: a wall pushes the camera in, and on the move it comes in before it gets there. But never more,
-- so it's the farthest seen since the player last zoomed in by hand (`fresh`: they just have, and the
-- camera has settled).
function CameraZones.chosen(before: number, seen: number, fresh: boolean): number
	return if fresh then seen else math.max(before, seen)
end

-- The distance that has lasted the last few looks (`recent`, which this look joins): the camera swings
-- a little past where it's going and back, and that is nobody's choice. 0 until there are enough.
function CameraZones.steady(recent: { number }, seen: number): number
	table.insert(recent, seen)
	if #recent > STEADY then
		table.remove(recent, 1)
	end
	return if #recent < STEADY then 0 else math.min(table.unpack(recent))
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
