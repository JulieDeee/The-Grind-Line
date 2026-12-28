--!strict
-- (Level 15) The two row boats and Commons Lake: how they handle, the water's edge, the buoys and the four courses
-- (docs/gameplay/ROWING_PLAN.md, section 2; docs/world/NEXT_RIDES_PROPOSAL.md, section 2). What a row is worth, whose
-- turn it is and which boat a player gets are Gameplay's. How a boat moves is Util/BoatDrive.
--
-- The water's edge was read off the lake in Studio, a point every stud (2026-12-28), and drawn a little inside it.
-- tools/westbridge-build/Commons.luau builds the lake: change its shore and this has to be measured again.
--
-- No requires and no Roblox APIs (Lune tests).

local Boats = {}

-- Rowing isn't open yet: only the testers' panel puts a boat on the lake.
Boats.OPEN = false

export type Boat = { id: string, name: string, model: string }
-- The first 10 finished rows are in the first, every one after in the second (Julie, 2026-12-24). They're the same
-- size and the same speed.
Boats.BOATS = {
	Lake = { id = "Lake", name = "Lake Boat", model = "RowBoatLake" },
	Club = { id = "Club", name = "Club Boat", model = "RowBoatClub" },
} :: { [string]: Boat }

Boats.HANDLING = {
	topSpeed = 9, -- (Julie, 2026-12-24)
	backSpeed = 4,
	accel = 3.6, -- 2.5 s to full speed
	brake = 6,
	glide = 1.5, -- about 13 studs on from full speed with the oars up
	turnRate = 1.15, -- a circle of 8 at full speed, and on the spot
	turnTime = 0.55,
	stroke = 2.2,
}

Boats.SIZE = { length = 12.5, width = 4.4, oars = 10.5 }

-- How the rower and the oars fit, from the boat's middle on the water (y up, z toward the stern, x to its right). Both
-- models are made to these (tools/vehicle-assets/row-boat).
Boats.FIT = {
	seat = { y = 0.72, z = -0.75 }, -- the top of the bench
	feet = { x = 0.42, y = 0.42, z = 1.35 },
	lock = { x = 2.12, y = 1.2, z = 0.95 }, -- the oarlocks
	inboard = 1.75, -- the oar's handle, from its oarlock
	outboard = 3.45, -- to the end of its blade
}
Boats.AT_ONCE = 12 -- boats on the lake together

Boats.LAKE = {
	map = { "Westbridge", "Commons", "Lake", "Water" }, -- the water, under Workspace
	surface = -0.75, -- the water's height
	-- the boat's middle: from `soft` in, the shore turns it; it never comes nearer than `hard`
	soft = 8.7,
	hard = 7.2,
	-- the water's edge, clockwise on the map from the deck's east side: { x, z }
	shore = {
		{ -104, -641 },
		{ -56, -641 },
		{ -52, -636 },
		{ -51.5, -627 },
		{ -55, -621 },
		{ -57, -616 },
		{ -57, -606 },
		{ -55.5, -598 },
		{ -52, -592.5 },
		{ -49, -587 },
		{ -48.5, -574 },
		{ -50.5, -567 },
		{ -52, -560 },
		{ -56.5, -556.5 },
		{ -76, -554.5 },
		{ -85, -558 },
		{ -104, -558.5 },
		{ -116, -556.5 },
		{ -122, -555 },
		{ -136, -553 },
		{ -152, -551.5 },
		{ -162, -552.5 },
		{ -168, -558.5 },
		{ -171, -564 },
		{ -171.5, -597 },
		{ -170.5, -607 },
		{ -167.5, -616 },
		{ -164.5, -626 },
		{ -162.5, -634 },
		{ -162, -640 },
		{ -116, -640 },
		{ -116, -634.6 }, -- the deck
		{ -104, -634.6 },
	},
	-- where a boat starts: just past the end of the deck, side on to it, its bow to the first buoy
	start = { x = -110, z = -627.2, heading = 0 },
	-- where the rower stands before and after: on the deck by its end, facing the water
	deck = { x = -110, y = 0.6, z = -638.5, heading = math.pi / 2 },
}

----------------------------------------------------------------------------------------------------
-- The buoys and the courses
----------------------------------------------------------------------------------------------------
-- The lap: an oval round this middle, as long and wide as keeps the boat's middle 9 from the shore and the deck. The
-- eight buoys stand `inside` it, numbered clockwise on the map from the one just east of the deck; the ninth is in
-- the middle.
Boats.LAP = { x = -113.5, z = -596.5, a = 48.5, b = 29, inside = 7 }

export type Buoy = { x: number, z: number, outX: number, outZ: number } -- out: straight away from the middle
Boats.BUOYS = {} :: { Buoy }
Boats.MIDDLE = 9

-- One buoy to pass, and on which side of it: "Out" (between it and the shore), "In", or "Any".
export type Turn = { buoy: number, side: string }
export type Course = { id: string, name: string, turns: { Turn } }
Boats.COURSES = {} :: { Course }

Boats.PASS = 6.8 -- how far from a buoy the course runs
Boats.REACH = 13 -- how far from it still counts
Boats.SLACK = 2 -- and this much on the wrong side of it, right over the buoy

-- The lap's point at `t` radians clockwise from its east end, and the way straight out from there.
function Boats.lapAt(t: number): (number, number, number, number)
	local l = Boats.LAP
	local nx, nz = l.b * math.cos(t), l.a * math.sin(t)
	local n = math.sqrt(nx * nx + nz * nz)
	return l.x + l.a * math.cos(t), l.z + l.b * math.sin(t), nx / n, nz / n
end

do
	-- evenly spaced along the lap, the first half a space east of the deck's side
	local N = 1440
	local at: { number } = { 0 }
	local px, pz = Boats.lapAt(-math.pi / 2)
	for i = 1, N do
		local x, z = Boats.lapAt(-math.pi / 2 + 2 * math.pi * i / N)
		at[i + 1] = at[i] + math.sqrt((x - px) ^ 2 + (z - pz) ^ 2)
		px, pz = x, z
	end
	local whole = at[N + 1]
	local i = 1
	for k = 1, 8 do
		local want = whole * (k - 0.5) / 8
		while at[i + 1] < want do
			i += 1
		end
		local x, z, nx, nz = Boats.lapAt(-math.pi / 2 + 2 * math.pi * (i - 1) / N)
		-- (to a tenth of a stud, so they're the same numbers on the map)
		local function round(v: number): number
			return math.floor(v * 10 + 0.5) / 10
		end
		table.insert(Boats.BUOYS, { x = round(x - nx * Boats.LAP.inside), z = round(z - nz * Boats.LAP.inside), outX = nx, outZ = nz })
	end
	table.insert(Boats.BUOYS, { x = Boats.LAP.x, z = Boats.LAP.z, outX = 1, outZ = 0 })

	local function lap(turns: { Turn }, side: (k: number) -> string)
		for k = 1, 8 do
			table.insert(turns, { buoy = k, side = side(k) })
		end
	end
	local function out(): string
		return "Out"
	end
	local two: { Turn }, four: { Turn }, weave: { Turn }, eight: { Turn } = {}, {}, {}, {}
	for _ = 1, 2 do
		lap(two, out)
	end
	for _ = 1, 4 do
		lap(four, out)
	end
	for _ = 1, 3 do
		lap(weave, function(k)
			return if k % 2 == 1 then "Out" else "In"
		end)
	end
	-- a lap, then twice: round the east half, through the middle, round the west half the other way, through the
	-- middle again
	lap(eight, out)
	for _ = 1, 2 do
		for _, k in { 1, 2, 3, 4, 9, 8, 7, 6, 5, 9 } do
			table.insert(eight, { buoy = k, side = if k == 9 then "Any" else "Out" })
		end
	end
	-- every course ends past the deck, at the first buoy
	for _, turns in { two, four, weave, eight } do
		table.insert(turns, { buoy = 1, side = "Out" })
	end

	Boats.COURSES = {
		{ id = "TwoLaps", name = "Two Laps", turns = two },
		{ id = "BuoyWeave", name = "Buoy Weave", turns = weave },
		{ id = "FigureEight", name = "Figure Eight", turns = eight },
		{ id = "FourLaps", name = "Four Laps", turns = four },
	}
end

-- The gate at a turn (Util/BoatDrive.passed): the line from its buoy that the boat has to cross.
function Boats.gate(turn: Turn, from: Turn?, to: Turn?): { x: number, z: number, outX: number, outZ: number, reach: number, short: number }
	local b = Boats.BUOYS[turn.buoy]
	if turn.side == "Any" then
		-- square to the way through: from the buoy before to the one after
		local p, q = Boats.BUOYS[if from then from.buoy else turn.buoy], Boats.BUOYS[if to then to.buoy else turn.buoy]
		local dx, dz = q.x - p.x, q.z - p.z
		local n = math.sqrt(dx * dx + dz * dz)
		if n < 1 then
			dx, dz, n = 0, 1, 1
		end
		return { x = b.x, z = b.z, outX = -dz / n, outZ = dx / n, reach = Boats.REACH, short = Boats.REACH }
	end
	local s = if turn.side == "In" then -1 else 1
	return { x = b.x, z = b.z, outX = b.outX * s, outZ = b.outZ * s, reach = Boats.REACH, short = Boats.SLACK }
end

-- A course's gates, in order.
function Boats.gates(course: Course): { { x: number, z: number, outX: number, outZ: number, reach: number, short: number } }
	local list = {}
	for i, turn in course.turns do
		table.insert(list, Boats.gate(turn, course.turns[i - 1], course.turns[i + 1]))
	end
	return list
end

return Boats
