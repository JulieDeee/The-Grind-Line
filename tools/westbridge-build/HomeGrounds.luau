--!strict
-- (Level 15, whole properties; docs/world/HOME_GROUNDS.md) The grounds of Linden Court Apartments and the townhomes,
-- and Willow Crescent's front windows, measured from the builders (Residential.luau, ResidentialStreets.luau): the
-- lawns' edges, the beds and the plants in them that can be watered, the leaves under the trees, the residents'
-- parking. Data only, in the form of Config/WorkSites and Leaves, for Gameplay to move there. No plant comes out or
-- moves.
--
-- No requires and no Roblox APIs (Lune tests).

export type Area = { x0: number, x1: number, z0: number, z1: number, y: number } -- y: the top
export type LeafArea = { x: number, z: number, w: number, d: number, y: number } -- its middle, across x and z
-- A bed: its plants { x, z, kind (the model's name) } and its weeds' places { x, z }, both on its soil's top `y`.
-- `from`: where a player stands for it, when they can't walk up to it (a townhome's railed garden).
export type Bed = {
	name: string,
	y: number,
	plants: { { any } },
	weeds: { { number } },
	from: { number }?,
}

local HomeGrounds = {}

local GRASS, SAGE, WHITE, BOX = "ParkGrassLow", "ParkSalvia", "ParkAlyssum", "Boxwood"

-- Linden Court Apartments -----------------------------------------------------------------------------------------

-- The courtyard's lawn, top 0.25, round its walks (0.32) and block A's two borders.
HomeGrounds.APARTMENT_LAWN = {
	{ x0 = -388, x1 = -302, z0 = -950, z1 = -918, y = 0.25 }, -- the big lawn, the courtyard's full width
	{ x0 = -388, x1 = -346, z0 = -963, z1 = -950, y = 0.25 }, -- west of the middle walk
	{ x0 = -342, x1 = -302, z0 = -958, z1 = -950, y = 0.25 }, -- between it and block B's walk
	{ x0 = -388, x1 = -354, z0 = -974, z1 = -968, y = 0.25 }, -- between block A's walk and its west border
	{ x0 = -334, x1 = -306, z0 = -978, z1 = -962, y = 0.25 }, -- the north-east corner, before its east border
} :: { Area }

-- Under each of its five trees, to its walk or its edge.
HomeGrounds.APARTMENT_LEAVES = {
	{ x = -380, z = -958.5, w = 12, d = 9, y = 0.25 }, -- the maple by Linden Court
	{ x = -316, z = -968, w = 12, d = 12, y = 0.25 }, -- the oak by block A's east border
	{ x = -378, z = -935, w = 12, d = 12, y = 0.25 }, -- a birch
	{ x = -360, z = -949, w = 12, d = 12, y = 0.25 }, -- a birch
	{ x = -322, z = -930, w = 12, d = 12, y = 0.25 }, -- the oak by block B
} :: { LeafArea }

-- The borders at both entrances: every plant in them.
HomeGrounds.APARTMENT_BEDS = {
	{
		name = "Block A's west border",
		y = 0.55,
		plants = {
			{ -383.4, -977.4, GRASS },
			{ -380.6, -976.3, GRASS },
			{ -377.9, -977.4, GRASS },
			{ -375.1, -976.3, GRASS },
			{ -372.4, -977.4, GRASS },
			{ -369.6, -976.3, GRASS },
			{ -366.9, -977.4, GRASS },
			{ -364.1, -976.3, GRASS },
			{ -361.4, -977.4, GRASS },
			{ -356.6, -978.8, BOX },
			{ -355.8, -983.0, GRASS },
			{ -353.8, -976.3, GRASS },
			{ -351.6, -971.4, SAGE },
			{ -351.4, -974.8, WHITE },
			{ -351.2, -969.7, WHITE },
			{ -350.6, -973.0, GRASS },
		},
		weeds = {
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
		},
	},
	{
		name = "Block A's east border",
		y = 0.55,
		plants = {
			{ -337.2, -973.0, GRASS },
			{ -336.6, -969.7, WHITE },
			{ -336.4, -974.8, WHITE },
			{ -336.4, -971.4, SAGE },
			{ -334.0, -977.2, GRASS },
			{ -331.4, -980.4, BOX },
			{ -329.4, -982.6, GRASS },
			{ -326.8, -981.4, GRASS },
			{ -324.0, -982.5, GRASS },
			{ -321.3, -981.4, GRASS },
			{ -318.5, -982.5, GRASS },
			{ -315.8, -981.4, GRASS },
			{ -313.0, -982.5, GRASS },
			{ -310.3, -981.4, GRASS },
			{ -307.5, -982.5, GRASS },
			{ -304.8, -981.4, GRASS },
		},
		weeds = {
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
		},
	},
	{
		name = "Block B's entrance",
		y = 0.30,
		plants = {
			{ -269.2, -958.9, BOX },
			{ -267.4, -957.6, BOX },
		},
		weeds = {
			{ -270.2, -959.8 },
			{ -270.2, -957.5 },
			{ -268.0, -959.8 },
		},
	},
	{
		name = "Block B's bike room",
		y = 0.30,
		plants = {
			{ -230.2, -958.2, BOX },
			{ -228.0, -957.6, GRASS },
			{ -226.8, -959.4, WHITE },
			{ -225.2, -957.8, GRASS },
			{ -223.4, -958.6, SAGE },
			{ -221.4, -957.6, GRASS },
			{ -220.0, -959.4, WHITE },
			{ -218.6, -957.8, GRASS },
			{ -216.6, -958.8, GRASS },
		},
		weeds = {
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
		},
	},
} :: { Bed }

-- The residents' parking, between the two blocks: its spaces, never the aisle between the rows (x -291..-219, z -1004..-983) nor the
-- hatched strip beside the accessible space (x -257..-252). Asphalt top 0.2.
HomeGrounds.PARKING = {
	{ x0 = -291, x1 = -264, z0 = -1021, z1 = -1004, y = 0.2 }, -- 3 spaces, west of the way in
	{ x0 = -246, x1 = -219, z0 = -1021, z1 = -1004, y = 0.2 }, -- 3, east of it
	{ x0 = -293, x1 = -257, z0 = -983, z1 = -966, y = 0.2 }, -- 4, the accessible one last
	{ x0 = -252, x1 = -216, z0 = -983, z1 = -966, y = 0.2 }, -- 4
} :: { Area }

-- The walk along the parking's south side, to block B's entrance: top 0.32.
HomeGrounds.PARKING_WALK = {
	{ x = -287.5, z = -963.5, w = 33, d = 3, y = 0.32 }, -- x -304..-271, past B1's terrace
	{ x = -243, z = -962.75, w = 56, d = 4.5, y = 0.32 }, -- x -271..-215, by the steps and the ramp's foot
} :: { LeafArea }

-- The townhomes ---------------------------------------------------------------------------------------------------

-- The long lawn, top 0.30, between its end beds and either side of the path across it. `y` is 0.26 on purpose: the
-- path, the benches' pads and the birches' rings are only 0.02 to 0.04 over the grass, and JobService looks for what's
-- solid from 0.05 over the area's top, so at 0.30 it would grow grass on them.
HomeGrounds.TOWNHOME_LAWN = {
	{ x0 = -561, x1 = -492, z0 = -973, z1 = -961, y = 0.26 },
	{ x0 = -488, x1 = -417, z0 = -973, z1 = -961, y = 0.26 },
} :: { Area }

-- Under its six birches, the lawn's whole depth.
HomeGrounds.TOWNHOME_LEAVES = {
	{ x = -549, z = -967, w = 12, d = 12, y = 0.26 },
	{ x = -526.5, z = -967, w = 12, d = 12, y = 0.26 },
	{ x = -504, z = -967, w = 12, d = 12, y = 0.26 },
	{ x = -476, z = -967, w = 12, d = 12, y = 0.26 },
	{ x = -453, z = -967, w = 12, d = 12, y = 0.26 },
	{ x = -430, z = -967, w = 12, d = 12, y = 0.26 },
} :: { LeafArea }

-- The 14 front gardens' beds, each worked over its railing from the walk (`from`), then the lawn's two end beds.
HomeGrounds.TOWNHOME_BEDS = {
	{
		name = "1 Linden Court",
		y = 0.32,
		plants = {
			{ -556.5, -979.6, GRASS },
			{ -553.1, -979.6, SAGE },
			{ -549.7, -979.6, GRASS },
		},
		weeds = {
			{ -554.2, -978.6 },
			{ -552.0, -978.6 },
		},
		from = { -553.1, -976.0 },
	},
	{
		name = "2 Linden Court",
		y = 0.32,
		plants = {
			{ -534.8, -979.6, GRASS },
			{ -531.4, -979.6, SAGE },
			{ -528.0, -979.6, GRASS },
		},
		weeds = {
			{ -532.5, -978.6 },
			{ -530.3, -978.6 },
		},
		from = { -531.4, -976.0 },
	},
	{
		name = "3 Linden Court",
		y = 0.32,
		plants = {
			{ -513.1, -979.6, GRASS },
			{ -509.7, -979.6, SAGE },
			{ -506.3, -979.6, GRASS },
		},
		weeds = {
			{ -510.8, -978.6 },
			{ -508.6, -978.6 },
		},
		from = { -509.7, -976.0 },
	},
	{
		name = "4 Linden Court",
		y = 0.32,
		plants = {
			{ -491.4, -979.6, GRASS },
			{ -488.0, -979.6, SAGE },
			{ -484.6, -979.6, GRASS },
		},
		weeds = {
			{ -489.1, -978.6 },
			{ -486.9, -978.6 },
		},
		from = { -488.0, -976.0 },
	},
	{
		name = "5 Linden Court",
		y = 0.32,
		plants = {
			{ -469.6, -979.6, GRASS },
			{ -466.2, -979.6, SAGE },
			{ -462.8, -979.6, GRASS },
		},
		weeds = {
			{ -467.3, -978.6 },
			{ -465.1, -978.6 },
		},
		from = { -466.2, -976.0 },
	},
	{
		name = "6 Linden Court",
		y = 0.32,
		plants = {
			{ -447.9, -979.6, GRASS },
			{ -444.5, -979.6, SAGE },
			{ -441.1, -979.6, GRASS },
		},
		weeds = {
			{ -445.6, -978.6 },
			{ -443.4, -978.6 },
		},
		from = { -444.5, -976.0 },
	},
	{
		name = "7 Linden Court",
		y = 0.32,
		plants = {
			{ -426.2, -979.6, GRASS },
			{ -422.8, -979.6, SAGE },
			{ -419.4, -979.6, GRASS },
		},
		weeds = {
			{ -423.9, -978.6 },
			{ -421.7, -978.6 },
		},
		from = { -422.8, -976.0 },
	},
	{
		name = "8 Linden Court",
		y = 0.32,
		plants = {
			{ -560.6, -954.4, GRASS },
			{ -557.2, -954.4, SAGE },
			{ -553.8, -954.4, GRASS },
		},
		weeds = {
			{ -558.3, -955.4 },
			{ -556.1, -955.4 },
		},
		from = { -557.2, -958.0 },
	},
	{
		name = "9 Linden Court",
		y = 0.32,
		plants = {
			{ -538.9, -954.4, GRASS },
			{ -535.5, -954.4, SAGE },
			{ -532.1, -954.4, GRASS },
		},
		weeds = {
			{ -536.6, -955.4 },
			{ -534.4, -955.4 },
		},
		from = { -535.5, -958.0 },
	},
	{
		name = "10 Linden Court",
		y = 0.32,
		plants = {
			{ -517.2, -954.4, GRASS },
			{ -513.8, -954.4, SAGE },
			{ -510.4, -954.4, GRASS },
		},
		weeds = {
			{ -514.9, -955.4 },
			{ -512.7, -955.4 },
		},
		from = { -513.8, -958.0 },
	},
	{
		name = "11 Linden Court",
		y = 0.32,
		plants = {
			{ -495.4, -954.4, GRASS },
			{ -492.0, -954.4, SAGE },
			{ -488.6, -954.4, GRASS },
		},
		weeds = {
			{ -493.1, -955.4 },
			{ -490.9, -955.4 },
		},
		from = { -492.0, -958.0 },
	},
	{
		name = "12 Linden Court",
		y = 0.32,
		plants = {
			{ -473.7, -954.4, GRASS },
			{ -470.3, -954.4, SAGE },
			{ -466.9, -954.4, GRASS },
		},
		weeds = {
			{ -471.4, -955.4 },
			{ -469.2, -955.4 },
		},
		from = { -470.3, -958.0 },
	},
	{
		name = "13 Linden Court",
		y = 0.32,
		plants = {
			{ -452.0, -954.4, GRASS },
			{ -448.6, -954.4, SAGE },
			{ -445.2, -954.4, GRASS },
		},
		weeds = {
			{ -449.7, -955.4 },
			{ -447.5, -955.4 },
		},
		from = { -448.6, -958.0 },
	},
	{
		name = "14 Linden Court",
		y = 0.32,
		plants = {
			{ -430.3, -954.4, GRASS },
			{ -426.9, -954.4, SAGE },
			{ -423.5, -954.4, GRASS },
		},
		weeds = {
			{ -428.0, -955.4 },
			{ -425.8, -955.4 },
		},
		from = { -426.9, -958.0 },
	},
	{
		name = "The long lawn's west bed",
		y = 0.36,
		plants = {
			{ -564.7, -970.8, BOX },
			{ -562.5, -968.9, GRASS },
			{ -564.3, -967.0, SAGE },
			{ -562.4, -965.1, GRASS },
			{ -564.6, -963.2, BOX },
		},
		weeds = {
			{ -563.8, -971.6 },
			{ -565.2, -969.6 },
			{ -563.5, -967.9 },
			{ -565.2, -966.1 },
			{ -563.8, -964.1 },
			{ -562.0, -962.4 },
		},
	},
	{
		name = "The long lawn's east bed",
		y = 0.36,
		plants = {
			{ -415.7, -970.8, BOX },
			{ -413.5, -968.9, GRASS },
			{ -415.3, -967.0, SAGE },
			{ -413.4, -965.1, GRASS },
			{ -415.6, -963.2, BOX },
		},
		weeds = {
			{ -414.8, -971.6 },
			{ -416.2, -969.6 },
			{ -414.5, -967.9 },
			{ -416.2, -966.1 },
			{ -414.8, -964.1 },
			{ -413.0, -962.4 },
		},
	},
} :: { Bed }

-- Willow Crescent --------------------------------------------------------------------------------------------------

-- The 18 ground floor windows on the fronts, two a house, all washed from the porch (its deck is at 2.0): `pane` is the window's
-- model in the home's `Shell`, its glass the part `Glass`; `at` the glass's middle; `stand` 2.5 out from it.
HomeGrounds.CRESCENT_WINDOWS = {
	{
		home = "1 Willow Crescent",
		pane = "Window.Kitchen.1",
		at = { -534.5, 6.8, -1101.2 },
		stand = { -532.0, 2, -1101.2 },
	},
	{
		home = "1 Willow Crescent",
		pane = "Window.Living.1",
		at = { -534.5, 6.8, -1082.5 },
		stand = { -532.0, 2, -1082.5 },
	},
	{
		home = "2 Willow Crescent",
		pane = "Window.Kitchen.1",
		at = { -534.5, 6.8, -1159.2 },
		stand = { -532.0, 2, -1159.2 },
	},
	{
		home = "2 Willow Crescent",
		pane = "Window.Living.1",
		at = { -534.5, 6.8, -1140.5 },
		stand = { -532.0, 2, -1140.5 },
	},
	{
		home = "3 Willow Crescent",
		pane = "Window.Kitchen.1",
		at = { -534.5, 6.8, -1198.8 },
		stand = { -532.0, 2, -1198.8 },
	},
	{
		home = "3 Willow Crescent",
		pane = "Window.Living.1",
		at = { -534.5, 6.8, -1217.5 },
		stand = { -532.0, 2, -1217.5 },
	},
	{
		home = "4 Willow Crescent",
		pane = "Window.Kitchen.1",
		at = { -499.6, 6.8, -1258.3 },
		stand = { -497.4, 2, -1257.1 },
	},
	{
		home = "4 Willow Crescent",
		pane = "Window.Living.1",
		at = { -490.3, 6.8, -1274.6 },
		stand = { -488.2, 2, -1273.4 },
	},
	{
		home = "5 Willow Crescent",
		pane = "Window.Kitchen.1",
		at = { -410.8, 6.8, -1279.5 },
		stand = { -410.8, 2, -1277.0 },
	},
	{
		home = "5 Willow Crescent",
		pane = "Window.Living.1",
		at = { -429.5, 6.8, -1279.5 },
		stand = { -429.5, 2, -1277.0 },
	},
	{
		home = "6 Willow Crescent",
		pane = "Window.Kitchen.1",
		at = { -349.2, 6.8, -1279.5 },
		stand = { -349.2, 2, -1277.0 },
	},
	{
		home = "6 Willow Crescent",
		pane = "Window.Living.1",
		at = { -330.5, 6.8, -1279.5 },
		stand = { -330.5, 2, -1277.0 },
	},
	{
		home = "7 Willow Crescent",
		pane = "Window.Kitchen.1",
		at = { -264.5, 6.8, -1265.7 },
		stand = { -266.0, 2, -1263.7 },
	},
	{
		home = "7 Willow Crescent",
		pane = "Window.Living.1",
		at = { -279.3, 6.8, -1277.2 },
		stand = { -280.8, 2, -1275.2 },
	},
	{
		home = "8 Willow Crescent",
		pane = "Window.Kitchen.1",
		at = { -229.5, 6.8, -1205.8 },
		stand = { -232.0, 2, -1205.8 },
	},
	{
		home = "8 Willow Crescent",
		pane = "Window.Living.1",
		at = { -229.5, 6.8, -1224.5 },
		stand = { -232.0, 2, -1224.5 },
	},
	{
		home = "9 Willow Crescent",
		pane = "Window.Kitchen.1",
		at = { -229.5, 6.8, -1140.8 },
		stand = { -232.0, 2, -1140.8 },
	},
	{
		home = "9 Willow Crescent",
		pane = "Window.Living.1",
		at = { -229.5, 6.8, -1159.5 },
		stand = { -232.0, 2, -1159.5 },
	},
} :: { { home: string, pane: string, at: { number }, stand: { number } } }

-- The trees in the front lawns, for the leaves: `at` is the trunk { x, z }; the lawn's top is 0.1.
HomeGrounds.CRESCENT_TREES = {
	{ home = "1 Willow Crescent", tree = "StoreBirch", at = { -522.0, -1070.0 } },
	{ home = "1 Willow Crescent", tree = "StoreOak", at = { -529.0, -1065.0 } },
	{ home = "2 Willow Crescent", tree = "StoreOak", at = { -522.0, -1128.0 } },
	{ home = "2 Willow Crescent", tree = "StorePine", at = { -529.0, -1123.0 } },
	{ home = "3 Willow Crescent", tree = "StoreMaple", at = { -522.0, -1230.0 } },
	{ home = "3 Willow Crescent", tree = "StorePine", at = { -529.0, -1235.0 } },
	{ home = "4 Willow Crescent", tree = "StoreMaple", at = { -473.3, -1279.3 } },
	{ home = "4 Willow Crescent", tree = "StorePine", at = { -476.9, -1287.1 } },
	{ home = "5 Willow Crescent", tree = "StoreOak", at = { -442.0, -1267.0 } },
	{ home = "5 Willow Crescent", tree = "StoreBirch", at = { -447.0, -1274.0 } },
	{ home = "6 Willow Crescent", tree = "StoreBirch", at = { -318.0, -1267.0 } },
	{ home = "6 Willow Crescent", tree = "StoreBirch", at = { -313.0, -1274.0 } },
	{ home = "7 Willow Crescent", tree = "StoreOak", at = { -296.9, -1275.0 } },
	{ home = "7 Willow Crescent", tree = "StorePine", at = { -296.5, -1283.6 } },
	{ home = "8 Willow Crescent", tree = "StoreMaple", at = { -242.0, -1237.0 } },
	{ home = "8 Willow Crescent", tree = "StorePine", at = { -235.0, -1242.0 } },
	{ home = "9 Willow Crescent", tree = "StoreOak", at = { -242.0, -1172.0 } },
	{ home = "9 Willow Crescent", tree = "StoreBirch", at = { -235.0, -1177.0 } },
} :: { { home: string, tree: string, at: { number } } }

return HomeGrounds
