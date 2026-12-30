--!strict
-- (Levels 13 and 14, Julie 2026-12-28: "yes to all"; docs/gameplay/LANDSCAPING_AND_CAR_CARE_JOBS.md section 2)
-- Westbridge's flower and herb beds that a job weeds, plants or waters, by job or by a step's place (Config/Jobs
-- `from`). World x and z, `y` the soil's top, from World's builders (tools/westbridge-build). These beds are planted
-- already: nothing in them is moved or taken out. New plants go only where the soil is bare (`marks`), and watering
-- them wets the dry soil round the plants that are there.
--
-- The settings and rules only: pure, so Lune can test them. JobService makes the job sites.

-- A strip (x0 to z1), or a round bed's discs of soil ({ x, z, radius }), or the exact places (`marks`: { x, z }).
export type Bed = {
	y: number,
	x0: number,
	x1: number,
	z0: number,
	z1: number,
	discs: { { number } }?,
	marks: { { number } }?,
	-- (Level 15) Railed off: worked over the railing, from the walk along this z.
	over: number?,
}
export type Place = {
	ground: string, -- the work area: one player at a time
	beds: { Bed },
	keepOut: { { x0: number, x1: number, z0: number, z1: number } }?, -- a sign's foot, a lamp
}

local Beds = {}

Beds.RIM = 0.5 -- a round bed's spots keep this far in from its edge

local function strip(x0: number, x1: number, z0: number, z1: number, y: number): Bed
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, y = y }
end

local function round(y: number, discs: { { number } }): Bed
	local bed = { y = y, x0 = math.huge, x1 = -math.huge, z0 = math.huge, z1 = -math.huge, discs = discs }
	for _, d in discs do
		bed.x0, bed.x1 = math.min(bed.x0, d[1] - d[3]), math.max(bed.x1, d[1] + d[3])
		bed.z0, bed.z1 = math.min(bed.z0, d[2] - d[3]), math.max(bed.z1, d[2] + d[3])
	end
	return bed
end

-- Bare places along a row at z: x0 and every `step` after it, `count` in all, but not within `clear` of any of `off`.
local function row(
	y: number,
	z: number,
	x0: number,
	step: number,
	count: number,
	off: { number },
	clear: number
): Bed
	local marks = {}
	for k = 0, count - 1 do
		local x = x0 + k * step
		local free = true
		for _, at in off do
			free = free and math.abs(x - at) >= clear
		end
		if free then
			table.insert(marks, { x, z })
		end
	end
	return { y = y, x0 = x0 - 1, x1 = x0 + (count - 1) * step + 1, z0 = z - 1, z1 = z + 1, marks = marks }
end

-- A bed's exact places, each { x, z }.
local function exact(y: number, marks: { { number } }, over: number?): Bed
	local bed: Bed = {
		y = y,
		x0 = math.huge,
		x1 = -math.huge,
		z0 = math.huge,
		z1 = -math.huge,
		marks = marks,
		over = over,
	}
	for _, at in marks do
		bed.x0, bed.x1 = math.min(bed.x0, at[1] - 1), math.max(bed.x1, at[1] + 1)
		bed.z0, bed.z1 = math.min(bed.z0, at[2] - 1), math.max(bed.z1, at[2] + 1)
	end
	return bed
end

-- The Copper Spoon's six raised herb beds (CopperSpoon.luau: 2.3 of soil across, in two threes either side of the
-- entry walk, five herbs in each) and the strip under the kitchen windows.
local HERB_X = { -548, -543, -538 }
local HERBS = "The Copper Spoon herb garden"
local herbBeds, herbGaps = {}, {}
for _, x in HERB_X do
	table.insert(herbBeds, strip(x - 1.15, x + 1.15, -729.15, -710.85, 1.26))
	local marks = {}
	for k = 0, 3 do
		table.insert(marks, { x, -725.85 + k * 3.9 }) -- halfway between two herbs
	end
	table.insert(
		herbGaps,
		{ y = 1.26, x0 = x - 1.15, x1 = x + 1.15, z0 = -729.15, z1 = -710.85, marks = marks }
	)
end
local farHerbBeds = {}
for _, x in HERB_X do
	table.insert(farHerbBeds, strip(x - 1.15, x + 1.15, -697.15, -682.85, 1.26))
end

-- The Commons' eight round beds (Commons.luau): by Town Hall's walk to the lake, where the walks from the boulevard
-- reach the lake path, and either side of the bandstand steps.
local COMMONS: { Bed } = {
	round(0.3, { { -151, -523.5, 3 }, { -154, -523.1, 2.2 } }),
	round(0.3, { { -134, -523.5, 3 }, { -131, -523.1, 2.2 } }),
}
for _, z in { -572, -628 } do
	table.insert(COMMONS, round(0.3, { { -34.5, z - 6.5, 2.4 }, { -34.2, z - 8.7, 1.9 } }))
	table.insert(COMMONS, round(0.3, { { -34.5, z + 6.5, 2.4 }, { -34.2, z + 8.7, 1.9 } }))
end
table.insert(COMMONS, round(0.3, { { 99, -617.9, 2.4 }, { 96.8, -619.4, 1.9 } }))
table.insert(COMMONS, round(0.3, { { 121, -617.9, 2.4 }, { 123.2, -619.4, 1.9 } }))

-- The four corners of the bridge (Entrance.luau), nearest the welcome sign first, then down that side and across at
-- the creek trail's painted crossing (Transportation & Logistics, 2026-12-28: nothing is painted at the bridge itself).
local BRIDGE: { Bed } = {}
for _, at in { { 1, -377.2 }, { 1, -338.4 }, { -1, -338.4 }, { -1, -377.2 } } do
	local s, z = at[1], at[2]
	local north = z < -360
	table.insert(
		BRIDGE,
		round(0.3, {
			{ s * 37.6, z, if north then 2.3 else 2.2 },
			if north then { s * 39.8, z - 0.6, 1.8 } else { s * 39.6, z + 0.3, 1.6 },
		})
	)
end

-- The flowers at the ends of the creek trail's benches, and at its sign by the boulevard (Entrance.luau).
local TRAIL_FLOWERS: { Bed } = {}
for _, at in
	{
		{ 42.3, -338.4 },
		{ 45.7, -338.4 },
		{ 65.8, -336.4 },
		{ 77.1, -333.8 },
		{ 183.2, -342.4 },
		{ 194.6, -344.3 },
	}
do
	table.insert(TRAIL_FLOWERS, round(0, { { at[1], at[2], 1.8 } }))
end

local ECONOMY: { Bed } = {
	strip(287.3, 308.7, -458.7, -456.3, 0.55),
	strip(333.3, 356.7, -458.7, -456.3, 0.55),
}
local PREMIER: { Bed } = {
	strip(222.4, 261.6, -459.6, -456.4, 0.55), -- the frontage
	strip(208.4, 221.6, -467, -461.2, 0.55), -- behind the granite sign, before the red maple
}
local COMMERCE_WAY: { Bed } = {
	strip(289.4, 333.6, -748.6, -745.4, 0.72), -- Collision & Recovery
	strip(225.4, 277.6, -748.6, -745.4, 0.72), -- Auto Service
}
local COMMERCE_POSTS = {
	{ x0 = 297.3, x1 = 299.7, z0 = -748.6, z1 = -745.4 },
	{ x0 = 266.3, x1 = 268.7, z0 = -748.6, z1 = -745.4 },
}
-- (Level 15) Linden Court (docs/world/HOME_GROUNDS.md; Residential's tools/westbridge-build/HomeGrounds.luau, the same
-- figures): where the weeds stand among the plants, and each plant that's watered. The apartments' borders at both
-- entrances: block A's either side of its walk, then block B's.
local APARTMENT_WEEDS: { Bed } = {
	-- Block A's west border
	exact(0.55, {
		{ -385.2, -977.0 },
		{ -382.8, -976.2 },
		{ -380.2, -977.5 },
		{ -378.2, -975.8 },
		{ -376.5, -977.8 },
		{ -374.5, -975.5 },
		{ -372.0, -976.2 },
		{ -370.0, -978.0 },
		{ -368.5, -975.8 },
		{ -366.0, -978.0 },
		{ -363.5, -977.2 },
		{ -361.0, -976.2 },
		{ -359.0, -978.0 },
		{ -357.5, -975.8 },
		{ -355.2, -977.2 },
		{ -354.5, -974.8 },
		{ -352.8, -972.8 },
		{ -352.5, -970.0 },
		{ -352.0, -975.8 },
		{ -350.2, -972.0 },
	}),
	-- Block A's east border
	exact(0.55, {
		{ -337.8, -974.5 },
		{ -337.8, -971.8 },
		{ -337.5, -969.0 },
		{ -335.8, -976.2 },
		{ -335.2, -973.5 },
		{ -335.2, -970.8 },
		{ -333.5, -978.2 },
		{ -333.2, -975.5 },
		{ -331.2, -981.5 },
		{ -330.8, -978.8 },
		{ -328.8, -980.8 },
		{ -327.0, -982.8 },
		{ -325.5, -980.5 },
		{ -324.2, -983.5 },
		{ -322.8, -981.2 },
		{ -321.2, -983.5 },
		{ -320.2, -980.5 },
		{ -318.5, -983.5 },
		{ -317.5, -981.0 },
		{ -315.8, -983.5 },
		{ -314.8, -981.0 },
		{ -313.0, -983.5 },
		{ -312.0, -981.0 },
		{ -310.2, -983.5 },
		{ -309.2, -981.0 },
		{ -306.8, -983.2 },
		{ -306.5, -980.5 },
		{ -304.2, -982.5 },
	}),
	-- Block B's entrance
	exact(0.30, {
		{ -270.2, -959.8 },
		{ -270.2, -957.5 },
		{ -268.0, -959.8 },
	}),
	-- Block B's bike room
	exact(0.30, {
		{ -231.3, -959.8 },
		{ -231.3, -957.0 },
		{ -228.8, -959.0 },
		{ -227.3, -956.8 },
		{ -225.8, -959.8 },
		{ -224.6, -956.8 },
		{ -223.1, -959.8 },
		{ -220.6, -958.5 },
		{ -218.6, -956.8 },
		{ -218.1, -959.8 },
		{ -216.1, -957.8 },
	}),
}
local APARTMENT_PLANTS: { Bed } = {
	-- Block A's west border
	exact(0.55, {
		{ -383.4, -977.4 },
		{ -380.6, -976.3 },
		{ -377.9, -977.4 },
		{ -375.1, -976.3 },
		{ -372.4, -977.4 },
		{ -369.6, -976.3 },
		{ -366.9, -977.4 },
		{ -364.1, -976.3 },
		{ -361.4, -977.4 },
		{ -356.6, -978.8 },
		{ -355.8, -983.0 },
		{ -353.8, -976.3 },
		{ -351.6, -971.4 },
		{ -351.4, -974.8 },
		{ -351.2, -969.7 },
		{ -350.6, -973.0 },
	}),
	-- Block A's east border
	exact(0.55, {
		{ -337.2, -973.0 },
		{ -336.6, -969.7 },
		{ -336.4, -974.8 },
		{ -336.4, -971.4 },
		{ -334.0, -977.2 },
		{ -331.4, -980.4 },
		{ -329.4, -982.6 },
		{ -326.8, -981.4 },
		{ -324.0, -982.5 },
		{ -321.3, -981.4 },
		{ -318.5, -982.5 },
		{ -315.8, -981.4 },
		{ -313.0, -982.5 },
		{ -310.3, -981.4 },
		{ -307.5, -982.5 },
		{ -304.8, -981.4 },
	}),
	-- Block B's entrance
	exact(0.30, {
		{ -269.2, -958.9 },
		{ -267.4, -957.6 },
	}),
	-- Block B's bike room
	exact(0.30, {
		{ -230.2, -958.2 },
		{ -228.0, -957.6 },
		{ -226.8, -959.4 },
		{ -225.2, -957.8 },
		{ -223.4, -958.6 },
		{ -221.4, -957.6 },
		{ -220.0, -959.4 },
		{ -218.6, -957.8 },
		{ -216.6, -958.8 },
	}),
}
-- The townhomes: the long lawn's two end beds, which a player walks up to, then the 14 front gardens, 1 to 7 on the
-- north row and 8 to 14 on the south one, 21.71 apart. Two weeds on the near side of each garden's bed, three plants
-- behind them, and a third weed beside the two (two made 104 s of the job's 120 in Studio, 2026-12-29). A wall with a
-- railing runs along each, so they're worked from the walk outside it.
local TOWNHOME_WEEDS: { Bed } = {
	-- The long lawn's west bed
	exact(0.36, {
		{ -563.8, -971.6 },
		{ -565.2, -969.6 },
		{ -563.5, -967.9 },
		{ -565.2, -966.1 },
		{ -563.8, -964.1 },
		{ -562.0, -962.4 },
	}),
	-- The long lawn's east bed
	exact(0.36, {
		{ -414.8, -971.6 },
		{ -416.2, -969.6 },
		{ -414.5, -967.9 },
		{ -416.2, -966.1 },
		{ -414.8, -964.1 },
		{ -413.0, -962.4 },
	}),
}
local TOWNHOME_PLANTS: { Bed } = {
	-- The long lawn's west bed
	exact(0.36, {
		{ -564.7, -970.8 },
		{ -562.5, -968.9 },
		{ -564.3, -967.0 },
		{ -562.4, -965.1 },
		{ -564.6, -963.2 },
	}),
	-- The long lawn's east bed
	exact(0.36, {
		{ -415.7, -970.8 },
		{ -413.5, -968.9 },
		{ -415.3, -967.0 },
		{ -413.4, -965.1 },
		{ -415.6, -963.2 },
	}),
}
for _, garden in { { x = -553.1, z = -979.6, walk = -976 }, { x = -557.2, z = -954.4, walk = -958 } } do
	local near = garden.z + (if garden.walk > garden.z then 1 else -1)
	for k = 0, 6 do
		local x = garden.x + k * 21.714
		table.insert(
			TOWNHOME_WEEDS,
			exact(0.32, { { x - 1.1, near }, { x + 1.1, near }, { x + 2.4, near } }, garden.walk)
		)
		table.insert(
			TOWNHOME_PLANTS,
			exact(0.32, { { x - 3.4, garden.z }, { x, garden.z }, { x + 3.4, garden.z } }, garden.walk)
		)
	end
end
local APARTMENTS = "Linden Court Apartments flower beds"
local TOWNHOMES = "Linden Court townhomes gardens"
local DEALERS = "Economy Motors and Premier front beds"
local SIGN = "Welcome to Westbridge beds"

Beds.BY_JOB = {
	-- Herb Garden Care (Ms. Moretti)
	HerbGardenCare = { ground = HERBS, beds = table.move(farHerbBeds, 1, 3, 4, table.clone(herbBeds)) },
	HerbGardenGaps = { ground = HERBS, beds = herbGaps },
	HerbGardenWater = {
		ground = HERBS,
		beds = table.move(farHerbBeds, 1, 3, 2, { strip(-495.6, -460.4, -734.8, -732.2, 0.95) }),
	},
	-- Commons Flower Beds (Ms. Tran)
	CommonsFlowerBeds = { ground = "Westbridge Commons flower beds", beds = COMMONS },
	-- Dealership Gardens (Ms. Young): her two beds, then Premier's next door
	DealershipGardens = {
		ground = DEALERS,
		beds = ECONOMY,
		keepOut = { { x0 = 305.6, x1 = 309, z0 = -459, z1 = -456 } }, -- the tall sign's foot
	},
	EconomyBedGaps = {
		ground = DEALERS,
		beds = { row(0.55, -458.2, 290.4, 4.4, 4, {}, 0), row(0.55, -458.2, 336.4, 4.4, 5, {}, 0) },
	},
	PremierBeds = { ground = DEALERS, beds = PREMIER },
	-- Welcome Sign Garden (Mrs. Bennett): between the flowers of the second row, off the three lights
	WelcomeSignGarden = {
		ground = SIGN,
		beds = { row(0.75, -396.1, 40.6, 3.2, 14, { 50, 61, 72 }, 1.6) },
	},
	WelcomeSignFront = { ground = SIGN, beds = { strip(38, 84, -397.2, -392.8, 0.75) } },
	BridgeBeds = { ground = SIGN, beds = BRIDGE },
	-- Creek Trail Leaves' last step (Ms. Tran): the same ground as its leaves and litter
	CreekTrailFlowers = { ground = "Maple Creek Trail, east", beds = TRAIL_FLOWERS },
	-- Commerce Way Beds (Ms. Jensen): her own, and Auto Service's next door
	CommerceWayBeds = {
		ground = "Commerce Way front beds",
		beds = COMMERCE_WAY,
		keepOut = COMMERCE_POSTS,
	},
	-- (Level 15) Linden Court's two (Mr. Langford)
	LindenBeds = { ground = APARTMENTS, beds = APARTMENT_WEEDS },
	LindenBedsPlants = { ground = APARTMENTS, beds = APARTMENT_PLANTS },
	TownhomeGardens = { ground = TOWNHOMES, beds = TOWNHOME_WEEDS },
	TownhomeGardensPlants = { ground = TOWNHOMES, beds = TOWNHOME_PLANTS },
} :: { [string]: Place }

-- The spots in a bed, `cell` apart: its exact places, or a grid over its soil.
function Beds.marks(bed: Bed, cell: number): { { number } }
	if bed.marks then
		return bed.marks
	end
	local out = {}
	local wide, deep = bed.x1 - bed.x0, bed.z1 - bed.z0
	-- (as Util/Grid lays out any other part)
	local cols = math.max(1, math.floor(wide / cell + 0.5))
	local rows = math.max(1, math.floor(deep / cell + 0.5))
	for r = 1, rows do
		for c = 1, cols do
			local x, z = bed.x0 + (c - 0.5) / cols * wide, bed.z0 + (r - 0.5) / rows * deep
			local inside = bed.discs == nil
			for _, d in bed.discs or {} do
				inside = inside or math.sqrt((x - d[1]) ^ 2 + (z - d[2]) ^ 2) <= d[3] - Beds.RIM
			end
			if inside then
				table.insert(out, { x, z })
			end
		end
	end
	return out
end

return Beds
