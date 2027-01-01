--!strict
-- (Level 13; Julie, 2026-12-25: "lets add the 2 smallest painting jobs to level 13") The paint a
-- painting job rolls fresh on the ground (Config/Jobs surface "Painted"), by job id: two car parks'
-- accessible spaces and, from Level 14, stretches of bike lane. Each of the job's steps is a coat: the
-- blue, the white wheelchair symbols, then the white stripes beside them; or the green, then the
-- white line at its edge. (Level 16) A lane that's washed first has its grime as the first coat, lying
-- over the worn paint.
--
-- The paint itself is the map's own (tools/westbridge-build Sawyer.luau and Academy.luau); nothing in
-- it changes. A coat only says where it is: worn grey patches lie on it from the start of the job
-- (WorkController), the roller covers them, and what's left is the paint as it was built.
--   ground: the work area it takes, the one the washes and cleanups of the same paving use
--     (Leaves, Grounds), so two jobs never work it at once.
--   y: the paving's height. top: the coat's own height over it (the symbols stand 0.1 up).
-- While a job is worked its spaces are closed: Config/WorkBarriers, under the job's id.
-- No requires and no Roblox APIs (Lune tests).

local PaintedGround = {}

export type Area = { x0: number, x1: number, z0: number, z1: number }
export type Side = "N" | "S" | "E" | "W"
export type Symbol = { x: number, z: number, up: Side } -- `up`: where its head points (N: -Z, S: +Z, E: +X, W: -X)
export type Line = { x0: number, z0: number, x1: number, z1: number }
export type Coat = { top: number, areas: { Area }?, symbols: { Symbol }?, lines: { Line }? }
export type Place = { ground: string, y: number, coats: { Coat } }

local function area(x0: number, x1: number, z0: number, z1: number): Area
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 }
end
local function line(x0: number, z0: number, x1: number, z1: number): Line
	return { x0 = x0, z0 = z0, x1 = x1, z1 = z1 }
end

-- Sawyer Lumber: a striped strip east of each space, four slanting bars and the line at its edge. (The
-- last bar runs on under the walkway: only what shows of it, up to the paving's end at z -802.)
local SAWYER_LINES: { Line } = {}
for _, x in { -553.6, -541 } do
	for k = 0, 3 do
		local z = -814 + k * 3.6
		local shows = math.min(1, (-802.15 - z) / 2.4)
		table.insert(SAWYER_LINES, line(x + 9.2, z, x + 9.2 + 3.1 * shows, z + 2.4 * shows))
	end
	table.insert(SAWYER_LINES, line(x + 12.45, -816, x + 12.45, -802))
end

-- The Academy: one striped strip between the two spaces, five long bars 1.1 apart in a box. (A patch
-- is wide enough to lie over the bars either side of its own, so every other bar has them.)
local ACADEMY_LINES: { Line } = {
	line(-640.8, -866, -640.8, -861),
	line(-626, -866, -626, -861),
}
for k = 0, 4, 2 do
	local z = -865.2 + k * 1.1
	table.insert(ACADEMY_LINES, line(-640.5, z - 0.6, -626.5, z + 0.6))
end

PaintedGround.BY_JOB = {
	SawyerParkingPainting = {
		ground = "Sawyer Lumber car park",
		y = 0.2,
		coats = {
			{
				top = 0.02,
				areas = { area(-553.45, -544.75, -815.85, -802.15), area(-540.85, -532.15, -815.85, -802.15) },
			},
			{
				top = 0.1,
				symbols = { { x = -549.1, z = -808.5, up = "S" }, { x = -536.5, z = -808.5, up = "S" } },
			},
			{ top = 0.03, lines = SAWYER_LINES },
		},
	},
	AcademyParkingPainting = {
		ground = "T&L Academy west stalls",
		y = 0.2,
		coats = {
			{
				top = 0.025,
				areas = { area(-640.7, -626.3, -874.75, -866.25), area(-640.7, -626.3, -860.75, -852.25) },
			},
			{
				top = 0.1,
				symbols = { { x = -631.5, z = -870.5, up = "W" }, { x = -631.5, z = -856.5, up = "W" } },
			},
			{ top = 0.03, lines = ACADEMY_LINES },
		},
	},
	-- (Level 14) Two stretches of bike lane, 4 wide, and the line at its edge, 3 in from the closed lane's
	-- ends (CommercePark.luau and Entrance.luau: the green to 0.02 over the road, the line 0.36 wide):
	-- 132 studs of Commerce Way's south side along Commerce Park, as far as its kerb goes, and 144 of
	-- Gateway Drive's in front of Town Hall.
	CommerceBikeLanePainting = {
		ground = "Commerce Way bike lane",
		y = 0.2,
		coats = {
			{ top = 0.02, areas = { area(-565, -433, -758, -754) } },
			{ top = 0.03, lines = { line(-565, -758.2, -433, -758.2) } },
		},
	},
	GatewayBikeLanePainting = {
		ground = "Gateway Drive bike lane",
		y = 0.2,
		coats = {
			{ top = 0.02, areas = { area(-187, -43, -451, -447) } },
			{ top = 0.03, lines = { line(-187, -446.8, -43, -446.8) } },
		},
	},
	-- (Levels 16, 18 and 19) Three more, 3 in from the closed lane's ends as well (docs/gameplay/
	-- BIKE_LANES_AND_RESTAURANT_ROW_NOTES.md): Market Street's south lane east of the MarketSquare crossing, North
	-- Avenue's north lane, and the boulevard's west lane south of Market Street. The boulevard's gets a white line at
	-- its edge; the other two streets have none.
	MarketBikeLanePainting = {
		ground = "Market Street bike lane",
		y = 0.2,
		coats = {
			{ top = 0.05, areas = { area(121, 255, -1033, -1029) } },
			{ top = 0.02, areas = { area(121, 255, -1033, -1029) } },
		},
	},
	NorthAvenueBikeLanePainting = {
		ground = "North Avenue bike lane",
		y = 0.2,
		coats = { { top = 0.02, areas = { area(153, 397, -1341, -1337) } } },
	},
	BoulevardBikeLanePainting = {
		ground = "Westbridge Boulevard bike lane",
		y = 0.2,
		coats = {
			{ top = 0.05, areas = { area(-24, -20, -1009, -801) } },
			{ top = 0.02, areas = { area(-24, -20, -1009, -801) } },
			{ top = 0.03, lines = { line(-20.2, -1009, -20.2, -801) } },
		},
	},
} :: { [string]: Place }

-- The wheelchair symbol as it's built, about 4 wide and 6 tall: spots along its strokes, each {
-- toward its head, to its right } from its middle.
PaintedGround.SYMBOL = {
	{ 3.1, -0.6 }, -- the head
	{ 0.9, -0.75 }, -- the back
	{ 1.3, 0.8 }, -- the arm
	{ -0.6, 1 }, -- the seat
	{ -2.3, 1.85 }, -- the foot
	{ -0.7, -1.9 }, -- the wheel, round from its left
	{ -2.35, -1.3 },
	{ -2.85, 0.1 },
}

local UP: { [Side]: { number } } = { N = { 0, -1 }, S = { 0, 1 }, E = { 1, 0 }, W = { -1, 0 } }

-- Where a coat's marks go: { x, z } each. `spacing` apart over its areas and along its lines (a
-- step's cellSize); a symbol has its own spots.
function PaintedGround.spots(coat: Coat, spacing: number): { { number } }
	local out: { { number } } = {}
	for _, a in coat.areas or {} do
		local w, d = a.x1 - a.x0, a.z1 - a.z0
		local cols, rows = math.max(1, math.round(w / spacing)), math.max(1, math.round(d / spacing))
		for row = 1, rows do
			for col = 1, cols do
				table.insert(out, { a.x0 + (col - 0.5) / cols * w, a.z0 + (row - 0.5) / rows * d })
			end
		end
	end
	for _, s in coat.symbols or {} do
		local ux, uz = UP[s.up][1], UP[s.up][2]
		for _, at in PaintedGround.SYMBOL do
			-- (its right, facing the way its head points: -uz, ux)
			table.insert(out, { s.x + ux * at[1] - uz * at[2], s.z + uz * at[1] + ux * at[2] })
		end
	end
	for _, l in coat.lines or {} do
		local dx, dz = l.x1 - l.x0, l.z1 - l.z0
		local n = math.max(1, math.round(math.sqrt(dx * dx + dz * dz) / spacing))
		for i = 1, n do
			local t = (i - 0.5) / n
			table.insert(out, { l.x0 + dx * t, l.z0 + dz * t })
		end
	end
	return out
end

return PaintedGround
