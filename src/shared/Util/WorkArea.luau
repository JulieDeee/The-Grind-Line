--!strict
-- Closed work areas (Julie, 2026-12-21: "the yellow dots should stop them right before the sign gets
-- put up. they cant go any farther"), the sums only. Pure Luau: no Roblox APIs, no requires. The
-- server (WorkBarrierService) builds the barriers and asks these who is inside.
--
-- An area is a list of boxes on the ground, square to the world like the vehicle zones.

local WorkArea = {}

export type Box = { x0: number, x1: number, z0: number, z1: number, y: number } -- y: the ground there
export type Point = { x: number, y: number, z: number }
-- A solid part's eight corners, and the two ways its sides face across the ground.
export type Body = { corners: { Point }, axes: { { x: number, z: number } } }

WorkArea.HEIGHT = 8 -- studs the barrier stands above the ground
WorkArea.BELOW = 5 -- and goes below it (a slope, or a truck well: its floor is 3.2 under the road)
WorkArea.THICK = 0.5 -- the barrier's panels, just inside the box's edge
-- The tape, the dots and the sign stand this far inside the box: a bike's front wheel reaches about
-- 2.5 past its rider, who is what the barrier stops.
WorkArea.MARKERS_IN = 3
-- Something is let out once it's this far in. A vehicle pressed against the barrier is at 0, so
-- leaning on it never opens the way.
WorkArea.DEEP = 1.5

function WorkArea.boxOk(b: any): boolean
	if type(b) ~= "table" then
		return false
	end
	for _, k in { "x0", "x1", "z0", "z1", "y" } do
		local v = b[k]
		if type(v) ~= "number" or v ~= v or math.abs(v) == math.huge then
			return false
		end
	end
	return b.x1 - b.x0 >= 2 and b.z1 - b.z0 >= 2
end

local function apart(
	body: Body,
	ax: number,
	az: number,
	x0: number,
	x1: number,
	z0: number,
	z1: number
): boolean
	local lo, hi = math.huge, -math.huge
	for _, c in body.corners do
		local d = c.x * ax + c.z * az
		lo, hi = math.min(lo, d), math.max(hi, d)
	end
	local a, b, c, d = x0 * ax + z0 * az, x1 * ax + z0 * az, x0 * ax + z1 * az, x1 * ax + z1 * az
	return hi <= math.min(a, b, c, d) or lo >= math.max(a, b, c, d)
end

-- Is the body over the box, made `grow` larger on every side (smaller, below 0)? Touching isn't over.
function WorkArea.over(box: Box, body: Body, grow: number): boolean
	local low, high = math.huge, -math.huge
	for _, c in body.corners do
		low, high = math.min(low, c.y), math.max(high, c.y)
	end
	if low > box.y + WorkArea.HEIGHT or high < box.y - WorkArea.BELOW then
		return false
	end
	-- (a narrow area made smaller keeps its middle half)
	local gx = math.max(grow, -(box.x1 - box.x0) / 4)
	local gz = math.max(grow, -(box.z1 - box.z0) / 4)
	local x0, x1, z0, z1 = box.x0 - gx, box.x1 + gx, box.z0 - gz, box.z1 + gz
	if apart(body, 1, 0, x0, x1, z0, z1) or apart(body, 0, 1, x0, x1, z0, z1) then
		return false
	end
	for _, axis in body.axes do
		if apart(body, axis.x, axis.z, x0, x1, z0, z1) then
			return false
		end
	end
	return true
end

function WorkArea.anyOver(boxes: { Box }, bodies: { Body }, grow: number): boolean
	for _, box in boxes do
		for _, body in bodies do
			if WorkArea.over(box, body, grow) then
				return true
			end
		end
	end
	return false
end

function WorkArea.contains(boxes: { Box }, x: number, y: number, z: number, margin: number): boolean
	for _, b in boxes do
		if
			x >= b.x0 - margin
			and x <= b.x1 + margin
			and z >= b.z0 - margin
			and z <= b.z1 + margin
			and y >= b.y - WorkArea.BELOW - 2
			and y <= b.y + WorkArea.HEIGHT
		then
			return true
		end
	end
	return false
end

-- May this one pass now? `had`: it had a pass; `closing`: the area is closing this moment, when
-- anything over the line at all is let out rather than have a barrier appear in it. `behind`: ground
-- whose only way out is through the area (a truck well behind its court). Whoever is there as it
-- closes, or drives on into it from inside, keeps the pass until they're clear of both; anyone who
-- comes there later came another way, and leaves by it.
function WorkArea.passes(
	boxes: { Box },
	bodies: { Body },
	had: boolean,
	closing: boolean,
	behind: { Box }?
): boolean
	if had or closing then
		return WorkArea.anyOver(boxes, bodies, 0) or (behind ~= nil and WorkArea.anyOver(behind, bodies, 0))
	end
	return WorkArea.anyOver(boxes, bodies, -WorkArea.DEEP)
end

-- The four panels along a box's edges, all inside it, so nothing stands on the road or walk beside.
function WorkArea.panels(b: Box): { { x: number, y: number, z: number, sx: number, sy: number, sz: number } }
	local t = WorkArea.THICK
	local sy = WorkArea.HEIGHT + WorkArea.BELOW
	local y = b.y + (WorkArea.HEIGHT - WorkArea.BELOW) / 2
	local cx, cz, sx, sz = (b.x0 + b.x1) / 2, (b.z0 + b.z1) / 2, b.x1 - b.x0, b.z1 - b.z0
	return {
		{ x = cx, y = y, z = b.z0 + t / 2, sx = sx, sy = sy, sz = t },
		{ x = cx, y = y, z = b.z1 - t / 2, sx = sx, sy = sy, sz = t },
		{ x = b.x0 + t / 2, y = y, z = cz, sx = t, sy = sy, sz = sz },
		{ x = b.x1 - t / 2, y = y, z = cz, sx = t, sy = sy, sz = sz },
	}
end

return WorkArea
