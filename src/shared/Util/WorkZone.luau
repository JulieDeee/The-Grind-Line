--!strict
-- (Level 11) A closed work area's markers (Julie, 2026-12-21: "if the player is driving a bike or
-- vehicle the yellow dots should stop them right before the sign gets put up"): traffic cones round
-- the area, caution tape between them, a line of yellow dots on the ground under the tape and a
-- sign, all WorkArea.MARKERS_IN inside the area's edge (WorkArea: a bike's front wheel reaches about
-- 2.5 past its rider, who is what the barrier stops).
-- The sums only: WorkZoneService draws them. Pure Luau: no Roblox APIs, no requires.

local WorkZone = {}

export type Box = { x0: number, x1: number, z0: number, z1: number, y: number }
export type Point = { x: number, y: number, z: number }
export type Tape = { a: Point, b: Point }
export type Side = "N" | "S" | "E" | "W" -- N: -Z, S: +Z, E: +X, W: -X
export type Sign = { at: Point, facing: { x: number, z: number } }
-- (2026-12-25, Junction's office windows) How far in the markers stand on one side, where it isn't
-- the area's usual distance; `wall`: the side against a building, with no tape and no dots (the
-- strips beside it end at the wall).
export type Edges = { N: number?, S: number?, E: number?, W: number?, wall: Side? }

WorkZone.SPACING = 8 -- the most studs between two cones
WorkZone.DOT_SPACING = 2.5 -- the most studs between two of the yellow dots
WorkZone.WALL_IN = 0.8 -- a strip's last cone stands this far from the wall

-- How far in each side's markers stand: `by`, or the area's own for that side.
local function sideIn(by: number, edges: Edges?, side: Side): number
	if not edges then
		return by
	elseif edges.wall == side then
		return WorkZone.WALL_IN
	end
	return (edges :: any)[side] or by
end

-- The rectangle `by` inside the box (a narrow box keeps at least a stud across).
function WorkZone.inset(b: Box, by: number, edges: Edges?): Box
	local halfX, halfZ = (b.x1 - b.x0) / 2 - 0.5, (b.z1 - b.z0) / 2 - 0.5
	return {
		x0 = b.x0 + math.max(0, math.min(sideIn(by, edges, "W"), halfX)),
		x1 = b.x1 - math.max(0, math.min(sideIn(by, edges, "E"), halfX)),
		z0 = b.z0 + math.max(0, math.min(sideIn(by, edges, "N"), halfZ)),
		z1 = b.z1 - math.max(0, math.min(sideIn(by, edges, "S"), halfZ)),
		y = b.y,
	}
end

local function within(b: Box, x: number, z: number): boolean
	local m = 0.25
	return x > b.x0 + m and x < b.x1 - m and z > b.z0 + m and z < b.z1 - m
end

-- Does another of the area's boxes carry on past box `i`'s side (the work goes on across)? The
-- side's outward normal is (nx, nz).
local function joined(boxes: { Box }, i: number, nx: number, nz: number): boolean
	local b = boxes[i]
	for j, o in boxes do
		if j ~= i then
			local overlapX = math.min(b.x1, o.x1) - math.max(b.x0, o.x0) > 0.5
			local overlapZ = math.min(b.z1, o.z1) - math.max(b.z0, o.z0) > 0.5
			if
				(nx > 0 and math.abs(o.x0 - b.x1) < 0.01 and overlapZ)
				or (nx < 0 and math.abs(o.x1 - b.x0) < 0.01 and overlapZ)
				or (nz > 0 and math.abs(o.z0 - b.z1) < 0.01 and overlapX)
				or (nz < 0 and math.abs(o.z1 - b.z0) < 0.01 and overlapX)
			then
				return true
			end
		end
	end
	return false
end

-- Each box's tape line: `by` inside its edge, except a side another box carries on from (the tape
-- runs on to meet that box's).
local function tapeLines(boxes: { Box }, by: number, edges: Edges?): { Box }
	local lines = {}
	for i, box in boxes do
		local r = WorkZone.inset(box, by, edges)
		lines[i] = {
			x0 = if joined(boxes, i, -1, 0) then box.x0 else r.x0,
			x1 = if joined(boxes, i, 1, 0) then box.x1 else r.x1,
			z0 = if joined(boxes, i, 0, -1) then box.z0 else r.z0,
			z1 = if joined(boxes, i, 0, 1) then box.z1 else r.z1,
			y = box.y,
		}
	end
	return lines
end

-- The cones and the tape round the area, `by` inside its outer edge, at most `spacing` apart.
-- Where two of its boxes meet, the tape goes straight on along the outside and none crosses
-- between them; a cone stands at each strip's ends.
function WorkZone.layout(
	boxes: { Box },
	by: number,
	spacing: number?,
	edges: Edges?
): ({ Point }, { Tape })
	local step = spacing or WorkZone.SPACING
	local wall = edges and edges.wall
	local lines = tapeLines(boxes, by, edges)
	local cones: { Point } = {}
	local tape: { Tape } = {}
	local seen: { [string]: boolean } = {}
	local function addCone(p: Point)
		local key = `{math.floor(p.x * 100 + 0.5)},{math.floor(p.z * 100 + 0.5)}`
		if not seen[key] then
			seen[key] = true
			table.insert(cones, p)
		end
	end
	-- just outside the strip, is it inside another box's tape line? Then the work goes on there.
	local function covered(i: number, x: number, z: number): boolean
		for j, other in lines do
			if j ~= i and within(other, x, z) then
				return true
			end
		end
		return false
	end
	for i, r in lines do
		local y = r.y
		-- each side: where it runs from and to, along x (north, south) or z (east, west)
		local sides = {
			{ along = "x", at = r.z0, from = r.x0, to = r.x1, nx = 0, nz = -1, side = "N" },
			{ along = "z", at = r.x1, from = r.z0, to = r.z1, nx = 1, nz = 0, side = "E" },
			{ along = "x", at = r.z1, from = r.x1, to = r.x0, nx = 0, nz = 1, side = "S" },
			{ along = "z", at = r.x0, from = r.z1, to = r.z0, nx = -1, nz = 0, side = "W" },
		}
		for _, side in sides do
			if side.side == wall then
				continue
			end
			-- cut where another box's tape line starts or ends along it, so no strip runs half
			-- along the outside and half into the work
			local lo, hi = math.min(side.from, side.to), math.max(side.from, side.to)
			local cuts = { side.from, side.to }
			for j, other in lines do
				if j ~= i then
					for _, c in (if side.along == "x" then { other.x0, other.x1 } else { other.z0, other.z1 }) do
						if c > lo + 0.01 and c < hi - 0.01 then
							table.insert(cuts, c)
						end
					end
				end
			end
			table.sort(cuts, function(u, v)
				return if side.from <= side.to then u < v else u > v
			end)
			local function point(t: number): Point
				return if side.along == "x"
					then { x = t, y = y, z = side.at }
					else { x = side.at, y = y, z = t }
			end
			for c = 1, #cuts - 1 do
				local c0, c1 = cuts[c], cuts[c + 1]
				local n = math.max(1, math.ceil(math.abs(c1 - c0) / step - 1e-9))
				for k = 0, n - 1 do
					local p = point(c0 + (c1 - c0) * k / n)
					local q = point(c0 + (c1 - c0) * (k + 1) / n)
					local mx, mz = (p.x + q.x) / 2 + side.nx * 0.5, (p.z + q.z) / 2 + side.nz * 0.5
					if math.abs(c1 - c0) > 0.01 and not covered(i, mx, mz) then
						table.insert(tape, { a = p, b = q })
						addCone(p)
						addCone(q)
					end
				end
			end
		end
	end
	return cones, tape
end

-- The yellow dots under the tape: along each strip, at most `spacing` apart, a cone's foot left
-- clear (none at a strip's ends, where the cones stand).
function WorkZone.dots(tape: { Tape }, spacing: number?): { Point }
	local step = spacing or WorkZone.DOT_SPACING
	local out: { Point } = {}
	for _, t in tape do
		local length = math.sqrt((t.b.x - t.a.x) ^ 2 + (t.b.z - t.a.z) ^ 2)
		local n = math.max(1, math.ceil(length / step - 1e-9))
		for k = 1, n - 1 do
			local f = k / n
			table.insert(out, { x = t.a.x + (t.b.x - t.a.x) * f, y = t.a.y, z = t.a.z + (t.b.z - t.a.z) * f })
		end
	end
	return out
end

local FACING = {
	N = { x = 0, z = -1 },
	S = { x = 0, z = 1 },
	E = { x = 1, z = 0 },
	W = { x = -1, z = 0 },
} :: { [Side]: { x: number, z: number } }

-- The sign: on the tape line of the first box's `side`, facing out that way (where the vehicles
-- come from). In the middle of that side, or at `along` on it (its x for N and S, its z for E and W),
-- kept on the tape line.
function WorkZone.sign(boxes: { Box }, by: number, side: Side?, along: number?, edges: Edges?): Sign?
	local box = boxes[1]
	if not box then
		return nil
	end
	local s: Side = side or "S"
	local r = WorkZone.inset(box, by, edges)
	local mx, mz = (r.x0 + r.x1) / 2, (r.z0 + r.z1) / 2
	if along then
		if s == "N" or s == "S" then
			mx = math.clamp(along, r.x0, r.x1)
		else
			mz = math.clamp(along, r.z0, r.z1)
		end
	end
	local at = if s == "N"
		then { x = mx, y = box.y, z = r.z0 }
		elseif s == "S" then { x = mx, y = box.y, z = r.z1 }
		elseif s == "E" then { x = r.x1, y = box.y, z = mz }
		else { x = r.x0, y = box.y, z = mz }
	return { at = at, facing = FACING[s] }
end

return WorkZone
