--!strict
-- The front porches the guide knows its own way onto (2026-12-29, Julie: "why cant it get to the window? what is
-- in the way"). At Willow Crescent nothing is in a player's way: up the steps, then between the wall and the
-- columns, 2.8 studs. But the route finder works on a coarse grid. It sees no way through there at the two homes
-- that stand at an angle (4 and 7), and at the others it goes straight through the railings, which are too thin
-- for it. So the trail is told: the steps, then along the porch (Util/GuideRoute). Pure data, no Roblox APIs.
-- Maplewood's three homes with a railed porch are the same (7 Birch Ct, 12 and 18 Oak Ln); the others have no railing.
--
-- Read from the map in Studio on 2026-12-29. If a porch, its steps or its columns ever move, so do these.

-- A design's measures, in studs; `out` is always from the front wall.
export type Shape = {
	half: number, -- from the middle to the railing at either end
	deep: number, -- from the wall to the front railing
	steps: number, -- half the steps' width
	foot: number, -- out to the walk before the steps
	past: number, -- along the wall from the steps' middle: past the column beside them
	-- to lead a route round it on the lawn, before the flower beds: how far out, how far past an end, and where the
	-- porch's front edge is
	around: number,
	side: number,
	edge: number,
	-- the house's own side walls, along the front wall from the porch's middle: a house is wider than its porch
	left: number,
	right: number,
}

export type Porch = {
	shape: Shape,
	x: number, -- the middle of the front wall, between the two windows
	z: number,
	y: number, -- the deck
	ox: number, -- which way it looks out
	oz: number,
	steps: number, -- where along the wall the steps' middle is (to the right, looking at the house: +)
	lane: number, -- how far out from the wall a player walks past the columns and the window boxes
}

local Porches = {}

Porches.HOUSE = 26 -- a house's depth, about: behind the front wall that far, a place is indoors

local CRESCENT: Shape = {
	half = 13.2,
	deep = 4.2,
	steps = 2.6,
	foot = 9.5,
	past = 6.2,
	around = 11.3,
	side = 15.8,
	edge = 5.7,
	left = -16,
	right = 16,
}
-- (Maplewood's: 18 wide, its steps before the door at one end, a railed bay with a window at the other)
local BAY: Shape = {
	half = 8.6,
	deep = 6.1,
	steps = 2.3,
	foot = 10.8,
	past = 3.6,
	around = 13.4,
	side = 11.8,
	edge = 7.3,
	left = -21.3,
	right = 8.7,
}

-- three designs: square columns on stone feet (1, 4, 7), square columns (2, 5, 8), posts and window boxes (3, 6, 9)
local STONE, SQUARE, POSTS = 1.9, 2.1, 2.7

local function porch(x: number, z: number, ox: number, oz: number, steps: number, lane: number): Porch
	return { shape = CRESCENT, x = x, z = z, y = 2, ox = ox, oz = oz, steps = steps, lane = lane }
end
local function bay(x: number, z: number): Porch
	return { shape = BAY, x = x, z = z, y = 2, ox = 0, oz = -1, steps = -5.6, lane = 2.8 }
end

Porches.LIST = {
	WillowCrescent1 = porch(-534.52, -1091.88, 1, 0, 0.53, STONE),
	WillowCrescent2 = porch(-534.52, -1149.88, 1, 0, 0.53, SQUARE),
	WillowCrescent3 = porch(-534.52, -1208.12, 1, 0, -0.53, POSTS),
	WillowCrescent4 = porch(-494.95, -1266.46, 0.8704, 0.4924, -0.52, STONE),
	WillowCrescent5 = porch(-420.12, -1279.52, 0, 1, 0.52, SQUARE),
	WillowCrescent6 = porch(-339.88, -1279.52, 0, 1, -0.52, POSTS),
	WillowCrescent7 = porch(-271.89, -1271.45, -0.6129, 0.7902, 0.52, STONE),
	WillowCrescent8 = porch(-229.48, -1215.12, -1, 0, 0.53, SQUARE),
	WillowCrescent9 = porch(-229.48, -1150.12, -1, 0, 0.53, POSTS),
	BirchCt7 = bay(39.2, 191.5),
	OakLn12 = bay(-140.75, 69.5),
	OakLn18 = bay(111.2, 69.5),
} :: { [string]: Porch }

-- A place on the map from one on the porch: `along` the wall, `out` from it.
function Porches.place(p: Porch, along: number, out: number): (number, number)
	-- (along: the up axis crossed with the way it looks out, as measured)
	local ax, az = p.oz, -p.ox
	return p.x + ax * along + p.ox * out, p.z + az * along + p.oz * out
end

-- And the other way round.
function Porches.on(p: Porch, x: number, z: number): (number, number)
	local dx, dz = x - p.x, z - p.z
	return dx * p.oz - dz * p.ox, dx * p.ox + dz * p.oz
end

-- The porch a place is on: inside its railing, or on its steps.
function Porches.at(x: number, y: number, z: number): Porch?
	for _, p in Porches.LIST do
		local along, out = Porches.on(p, x, z)
		if
			math.abs(y - p.y) < 6
			and out > -0.5
			and (
				(math.abs(along) <= p.shape.half and out <= p.shape.deep)
				or (math.abs(along - p.steps) <= p.shape.steps and out < p.shape.foot - 0.5)
			)
		then
			return p
		end
	end
	return nil
end

export type Spot = { x: number, y: number, z: number }

-- The way over a porch between two places, if either is on one. `before`: from the first place to the walk;
-- `after`: from the walk to the second (its first place is where the usual route goes to). Both on the same
-- porch: `before` leads all the way, and `whole` is true. nil: no porch, nothing changes.
function Porches.way(from: Spot, to: Spot): { before: { Spot }, after: { Spot }, whole: boolean }?
	local off, onto = Porches.at(from.x, from.y, from.z), Porches.at(to.x, to.y, to.z)
	if not off and not onto then
		return nil
	end
	local function spot(p: Porch, along: number, out: number): Spot
		local x, z = Porches.place(p, along, out)
		return { x = x, y = if out >= p.shape.foot then p.y - 1.5 else p.y, z = z }
	end
	-- which side of the steps, past the column there: -1, 1, or 0 between the two columns
	local function side(p: Porch, at: Spot): number
		local along = Porches.on(p, at.x, at.z) - p.steps
		return if along > p.shape.past then 1 elseif along < -p.shape.past then -1 else 0
	end
	local before, after = {}, {}
	if off then
		local _, out = Porches.on(off, from.x, from.z)
		local at, goal = side(off, from), if onto == off then side(off, to) else 0
		if at ~= 0 and at ~= goal then
			table.insert(before, spot(off, off.steps + at * off.shape.past, off.lane))
		end
		if onto ~= off then
			if out <= off.shape.deep then
				table.insert(before, spot(off, off.steps, off.lane))
			end
			table.insert(before, spot(off, off.steps, off.shape.foot))
		else
			if out > off.shape.deep then
				table.insert(before, spot(off, off.steps, off.lane)) -- (still on the steps)
			end
			if goal ~= 0 and goal ~= at then
				table.insert(before, spot(off, off.steps + goal * off.shape.past, off.lane))
			end
			table.insert(before, to)
			return { before = before, after = {}, whole = true }
		end
	end
	if onto then
		local goal = side(onto, to)
		table.insert(after, spot(onto, onto.steps, onto.shape.foot))
		table.insert(after, spot(onto, onto.steps, onto.lane))
		if goal ~= 0 then
			table.insert(after, spot(onto, onto.steps + goal * onto.shape.past, onto.lane))
		end
		table.insert(after, to)
	end
	return { before = before, after = after, whole = false }
end

-- (2027-01-01) Rooms whose doorway the route finder can't be trusted on, so the trail pointed at the wall beside it
-- (the Community Center, found in Studio with Level 16 on): the classroom's open doorway always reads as a wall, and
-- the shut front door does now and then, on the player's own screen only. `inside` and `outside`: a step before the
-- doorway on either side, straight across from each other. The inner room first, then the one it opens on to.
-- The lobby's other doorway, to the test room, reads as a wall too, but the live Level 15 job's time was taken with
-- the way round, so it stays as it is until that job is timed again.
export type Room = {
	x0: number,
	x1: number,
	z0: number,
	z1: number,
	y: number, -- the floor
	inside: { number },
	outside: { number },
}
Porches.ROOMS = {
	-- the classroom (its doorway to the lobby: x 67.7 to 72.3, z -136.2 to -133.9)
	{
		x0 = 61,
		x1 = 91.2,
		z0 = -158,
		z1 = -136,
		y = 1.45,
		inside = { 70, -139 },
		outside = { 70, -131 },
	},
	-- the lobby (the front door: x 46.5, z -120.2 to -115.8)
	{
		x0 = 46.9,
		x1 = 85.4,
		z0 = -134.4,
		z1 = -102,
		y = 1.45,
		inside = { 52, -118 },
		outside = { 41, -118 },
	},
} :: { Room }

-- The two ends of the doorway between two places, this side's first, if just one of them is in such a room.
function Porches.doorway(from: Spot, to: Spot): (Spot?, Spot?)
	local function within(room: Room, at: Spot): boolean
		return at.x >= room.x0
			and at.x <= room.x1
			and at.z >= room.z0
			and at.z <= room.z1
			and math.abs(at.y - room.y) < 6
	end
	for _, room in Porches.ROOMS do
		local leaving = within(room, from)
		if leaving ~= within(room, to) then
			local inside = { x = room.inside[1], y = room.y, z = room.inside[2] }
			local outside = { x = room.outside[1], y = room.y, z = room.outside[2] }
			if leaving then
				return inside, outside
			end
			return outside, inside
		end
	end
	return nil, nil
end

-- A route the search made over a porch, though neither of its ends is on it, led round on the lawn before the
-- flower beds instead (while the leaves were blown at number 2 the trail went over the railing). `from`: where the
-- route begins. The same list back when it stays off every porch, or goes through the house's own front door.
function Porches.round(from: Spot, points: { Spot }): { Spot }
	for _, p in Porches.LIST do
		local shape = p.shape
		local function over(at: Spot): boolean
			local along, out = Porches.on(p, at.x, at.z)
			return math.abs(along) <= shape.half + 1 and out >= 0 and out <= shape.edge
		end
		-- (QA, 2026-12-30: by the porch's width, Mr. Alvarez's living room at 12 Oak Ln was outdoors, and the trail to
		-- his cleaning was led round to the outside of its wall)
		local function indoors(at: Spot): boolean
			local along, out = Porches.on(p, at.x, at.z)
			return along >= shape.left and along <= shape.right and out < 0 and out > -Porches.HOUSE
		end
		-- before the porch, nearer than the way round
		local function before(at: Spot): boolean
			local along, out = Porches.on(p, at.x, at.z)
			return math.abs(along) <= shape.half + 1 and out >= 0 and out < shape.around - 0.1
		end
		local first, last = nil :: number?, nil :: number?
		for i, at in points do
			if over(at) then
				first, last = first or i, i
			end
		end
		if not first or not last or over(from) then
			continue
		end
		-- never up to the first step and back: the route turns off before it, and joins again past it
		while first > 1 and before(points[first - 1]) do
			first -= 1
		end
		while points[last + 2] and before(points[last + 1]) do
			last += 1
		end
		local by1, by2 = points[first - 1] or from, points[last + 1]
		if by2 and not indoors(by1) and not indoors(by2) then
			-- the corner to go by from a place beside the porch; from one before it, straight out from there; and
			-- with both places beside the same end, along that end and not out before the porch
			local along1, along2 = Porches.on(p, by1.x, by1.z), Porches.on(p, by2.x, by2.z)
			local sameEnd = math.min(math.abs(along1), math.abs(along2)) > shape.half + 1
				and along1 * along2 > 0
			local function by(at: Spot): Spot
				local along, out = Porches.on(p, at.x, at.z)
				if math.abs(along) > shape.half + 1 then
					along = if along > 0 then shape.side else -shape.side
				end
				local x, z = Porches.place(
					p,
					along,
					if sameEnd then math.clamp(out, 0, shape.around) else shape.around
				)
				return { x = x, y = p.y - 1.5, z = z }
			end
			local out = table.move(points, 1, first - 1, 1, {})
			table.insert(out, by(by1))
			table.insert(out, by(by2))
			points = table.move(points, last + 1, #points, #out + 1, out)
		end
	end
	return points
end

return Porches
