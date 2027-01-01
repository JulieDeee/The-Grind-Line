--!strict
-- Leaf blowing (Milestone 3): where the fallen leaves lie and where they get blown to. Data and
-- pure helpers only, so it can be tested with Lune. JobService lays the leaves out.
--
-- At a house the leaves cover the front lawn (the lawn mowing site), and they are blown into two
-- piles near the street edge of the lawn, one each side of the front walk. Shops, the Community
-- Center and the Park have their own areas below: the sidewalk in front of the shop, the
-- forecourt and side walk, the park's main path. Each area lists its piles too.
--
-- Leaves always go to the pile nearest to where they were. When the job is finished each pile is
-- bagged: paper lawn bags are left there for a while.

local Leaves = {}

-- Middle, width (x), depth (z). (Level 11) `y`: the ground's top there, where the ground under
-- the middle isn't it (a tree, a planter or a dining set stands there, or a gap): without it the
-- marker goes on whatever is under the middle (World's Studio check, 2026-12-19).
export type Area = { x: number, z: number, w: number, d: number, y: number? }
-- piles: { x, z }. (Wave A) `ground`: a job's own area (BY_JOB, WASH_BY_JOB) is its own work area;
-- jobs that name the same ground share it, so they never run at once. A place by address keeps the
-- address as its work area, as before.
export type Place = { areas: { Area }, piles: { { number } }, minSeconds: number, ground: string? }

-- The shortest a job can take (s), by place: a house lawn has about 200 leaves and takes 30 to 40 s;
-- a shop sidewalk has about 40 to 70 and takes about 20 s (play-tested 2026-12-11). Each place
-- below has its own minimum, about three quarters of a quick job there.
Leaves.HOUSE_MIN_SECONDS = 30

-- How far in from the lawn's street edge the piles go (studs).
Leaves.PILE_INSET = 3

-- Places that aren't houses, by the customer's address (measured from the place).
Leaves.PLACES = {
	-- The sidewalk in front of each shop, from the shop front to just short of the planters.
	["Maple Market"] = {
		areas = { { x = 49, z = -22.5, w = 44, d = 11 } },
		piles = { { 29, -19 }, { 69, -19 } },
		minSeconds = 15,
	},
	["Spoke & Pedal"] = {
		areas = { { x = 100, z = -21, w = 36, d = 8 } },
		piles = { { 84, -19 }, { 116, -19 } },
		minSeconds = 10, -- the shortest sidewalk (36 by 8): players finished well inside 15 s (2026-12-16)
	},
	["Threads"] = {
		areas = { { x = 148, z = -22.5, w = 38, d = 11 } },
		piles = { { 131, -19 }, { 165, -19 } },
		minSeconds = 15,
	},
	["Hartwell Hardware"] = {
		areas = { { x = 198, z = -22.5, w = 38, d = 11 } },
		piles = { { 181, -19 }, { 215, -19 } },
		minSeconds = 15,
	},
	-- The brick forecourt at the front door and the walk down the south side.
	["Community Center"] = {
		areas = { { x = 28, z = -118, w = 10, d = 30 }, { x = 28, z = -86, w = 5, d = 36 } },
		piles = { { 28, -132 }, { 28, -70 } },
		minSeconds = 18,
	},
	-- The main path in from Maple Ave, with a strip of lawn either side.
	["Maplewood Park"] = {
		areas = { { x = -150, z = -62, w = 12, d = 60 } },
		piles = { { -141, -84 }, { -141, -48 } },
		minSeconds = 20,
	},
	-- (Level 11) Westbridge Produce's frontage (Mr. Ortiz): the paved forecourt along the front,
	-- 100 by 12, the piles at its two ends.
	["Westbridge Produce"] = {
		areas = { { x = -502, z = -462, w = 100, d = 12 } },
		piles = { { -549, -459 }, { -455, -459 } },
		minSeconds = 10,
	},
	-- (Level 11) The Westbridge Travel Center's car fuel forecourt (Mr. Dawson's pressure washing):
	-- the west lane and the middle lane between the pump islands, clear of the islands (x 527-530,
	-- 549-552) and of the pickup parked in the east lane.
	["Westbridge Travel Center"] = {
		areas = { { x = 521.5, z = -543, w = 10, d = 26 }, { x = 539.5, z = -543, w = 18, d = 26 } },
		piles = {},
		minSeconds = 30,
	},
} :: { [string]: Place }

-- (Wave A, Julie 2026-12-19 late, L4) A job's own leaf area, by job id, so a customer can have
-- several, each its own work area. From World's audit (docs/world/LEVEL_11_WORK_AREAS.md, by its
-- row numbers), each at its own `y` (World's Studio check 3). The piles are 3 in from each end;
-- `minSeconds`: (Julie, 2026-12-24, "i finish before the timer") under a quick player's time with the
-- Pro blower: the area walked end to end twice (three times where it's 19 deep) at 21 studs a second.
-- (Combined jobs, Julie's "yes use the plan", 2026-12-23) Three are a step of a neighbouring job
-- now, worked here (Config/Jobs Step `from`): #23 A the corner lawn's first, #23 B the store and
-- lounge sweep's second, #27 the vacuum bays wash's first. Their `minSeconds` are the steps'
-- floors, no job's own.
Leaves.BY_JOB = {
	-- (Level 14) Maple Creek Trail east of the boulevard, its first 220 studs, as it bends (Entrance.luau trailMid;
	-- 8 wide, top 0.3), the piles on the grass away from the creek and the benches. (160 studs took 58 s of the job's
	-- 120 in Studio, 2026-12-29: longer now, and "buried in leaves", as Ms. Tran says.)
	CreekTrailLeaves = {
		areas = {
			{ x = 49, z = -331.0, w = 10, d = 5.5, y = 0.3 },
			{ x = 59, z = -330.6, w = 10, d = 5.5, y = 0.3 },
			{ x = 69, z = -329.0, w = 10, d = 5.5, y = 0.3 },
			{ x = 79, z = -326.3, w = 10, d = 5.5, y = 0.3 },
			{ x = 89, z = -323.1, w = 10, d = 5.5, y = 0.3 },
			{ x = 99, z = -320.9, w = 10, d = 5.5, y = 0.3 },
			{ x = 109, z = -320.5, w = 10, d = 5.5, y = 0.3 },
			{ x = 119, z = -320.8, w = 10, d = 5.5, y = 0.3 },
			{ x = 129, z = -322.1, w = 10, d = 5.5, y = 0.3 },
			{ x = 139, z = -324.1, w = 10, d = 5.5, y = 0.3 },
			{ x = 149, z = -326.7, w = 10, d = 5.5, y = 0.3 },
			{ x = 159, z = -329.5, w = 10, d = 5.5, y = 0.3 },
			{ x = 169, z = -332.2, w = 10, d = 5.5, y = 0.3 },
			{ x = 179, z = -334.7, w = 10, d = 5.5, y = 0.3 },
			{ x = 189, z = -336.8, w = 10, d = 5.5, y = 0.3 },
			{ x = 199, z = -338.2, w = 10, d = 5.5, y = 0.3 },
			{ x = 209, z = -339.1, w = 10, d = 5.5, y = 0.3 },
			{ x = 219, z = -339.4, w = 10, d = 5.5, y = 0.3 },
			{ x = 229, z = -339.1, w = 10, d = 5.5, y = 0.3 },
			{ x = 239, z = -338.6, w = 10, d = 5.5, y = 0.3 },
			{ x = 249, z = -337.6, w = 10, d = 5.5, y = 0.3 },
			{ x = 259, z = -336.4, w = 10, d = 5.5, y = 0.3 },
		},
		piles = {
			{ 60, -323.5 },
			{ 100, -314 },
			{ 140, -317.5 },
			{ 180, -328 },
			{ 220, -331.5 },
			{ 260, -328 },
		},
		minSeconds = 15,
		ground = "Maple Creek Trail, east",
	},
	-- (Level 16) Under the trail's own trees west of the boulevard (Entrance.luau GROVES: oaks at x -260 and -175,
	-- maples at -125 and -100), on the strip that's mowed after (Config/WorkSites TrailGrounds).
	TrailTreeLeaves = {
		areas = {
			{ x = -112.5, z = -321, w = 45, d = 14, y = 0 },
			{ x = -175, z = -319.5, w = 20, d = 14, y = 0 },
			{ x = -260, z = -312, w = 20, d = 14, y = 0 },
		},
		piles = {
			{ -87.5, -313.5 },
			{ -137.5, -315.5 },
			{ -163, -314 },
			{ -187, -312 },
			{ -248, -308 },
			{ -272, -304.5 },
		},
		minSeconds = 15,
		ground = "Maple Creek Trail, west",
	},
	-- (Level 16) Under the green's three trees: two by Main Street, at (-190, 27) and (-168, 27), and 12 Oak
	-- Lane's maple, at (-172, 80). Mowed after (Config/WorkSites TheGreen).
	GreenTreeLeaves = {
		areas = {
			{ x = -188, z = 33, w = 16, d = 20, y = 0 },
			{ x = -169.5, z = 33, w = 17, d = 20, y = 0 },
			{ x = -172, z = 80, w = 22, d = 20, y = 0 },
		},
		piles = { { -188, 45.5 }, { -169.5, 45.5 }, { -172, 92.5 } },
		minSeconds = 15,
		ground = "The green, Main Street",
	},
	-- (Level 14) Commerce Way Beds' last step: under the three birches along Collision & Recovery's south fence
	-- (CollisionRecovery.luau SouthStrip: x 293, 323 and 353), on the grass and the walk beside it.
	CommerceBirchLeaves = {
		areas = { { x = 323, z = -602.6, w = 68, d = 4.4, y = 0.1 } },
		piles = { { 306, -600.5 }, { 340, -600.5 } },
		minSeconds = 8,
		ground = "Collision & Recovery birches",
	},
	-- (checkpoint 3) Westbridge Travel Center #23 A: leaves and pine needles over the Gateway corner
	-- lawn and the car-exit lawn (lawn top 0.1), south of z -514 where cars leave east. The same
	-- ground as the corner lawn's mowing (Config/WorkSites), so the two never run at once.
	TravelCenterCornerLeaves = {
		areas = {
			{ x = 553.5, z = -500.5, w = 27, d = 19, y = 0.1 }, -- x 540..567, z -510..-491
			{ x = 550, z = -480.5, w = 20, d = 21, y = 0.1 }, -- x 540..560, z -491..-470
			{ x = 545, z = -465.5, w = 10, d = 9, y = 0.1 }, -- x 540..550, z -470..-461
			{ x = 539.5, z = -512, w = 55, d = 4, y = 0.1 }, -- the car-exit lawn, x 512..567
		},
		piles = { { 543, -507 }, { 543, -466 } },
		minSeconds = 90,
		ground = "Westbridge Travel Center corner lawn",
	},
	-- (checkpoint 3) Westbridge Travel Center #23 B: the drivers' walk (0.8), the walk to the
	-- drivers' door (0.8) and the kerb strip's top (0.72), each at its own height. The flood pole and
	-- the lane board's legs stand on them.
	TravelCenterWalkLeaves = {
		areas = {
			{ x = 507.5, z = -622, w = 9, d = 84, y = 0.8 }, -- the drivers' walk, x 503..512, z -664..-580
			{ x = 513, z = -627, w = 2, d = 54, y = 0.8 }, -- to the drivers' door, x 512..514, z -654..-600
			{ x = 511, z = -545, w = 2, d = 70, y = 0.72 }, -- the kerb strip, x 510..512, z -580..-510
		},
		piles = { { 507.5, -584 }, { 507.5, -660 } },
		minSeconds = 60,
		ground = "Westbridge Travel Center drivers' walk",
	},
	-- (checkpoint 3) Precision Auto Spa #27: the birch grove's gravel bed (0.65), 5 birches, clear
	-- of the exit lane (x 619.5 and beyond) and of vacuum space 3's cars backing out (z -477..-471).
	SpaBirchLeaves = {
		areas = { { x = 609.25, z = -463.5, w = 20.5, d = 15, y = 0.65 } },
		piles = { { 602, -459 }, { 616, -459 } },
		minSeconds = 30,
		ground = "Precision Auto Spa birch bed",
	},
	-- Harvest Foods ④: the side strip between the store and Westbridge Produce: the bike pad and the
	-- staff walk. Piles at the walkway (x -552) and at x -455. (2026-12-20, World, from Gameplay's
	-- timing on version 105: 7 of 132 leaves never cleared) The two planted beds against the office
	-- and the warehouse (x -537..-521 and -517..-493, z -566..-563.4) are left out: leaves fell on
	-- their shrubs (up to 2.7 high) and by the office's window sills, inside the beds, where a player
	-- walking the strip doesn't blow them.
	-- About 119 leaves now (was 132), none in a bed.
	HarvestStripLeaves = {
		areas = {
			{ x = -502, z = -559.7, w = 100, d = 7.4, y = 0.8 }, -- the strip in front of the beds
			{ x = -545, z = -564.7, w = 14, d = 2.6, y = 0.8 }, -- the bike pad's south edge
			{ x = -519, z = -564.7, w = 4, d = 2.6, y = 0.8 }, -- between the beds
			{ x = -472, z = -564.7, w = 40, d = 2.6, y = 0.8 }, -- the staff walk's south edge
		},
		piles = { { -549, -561 }, { -455, -561 } },
		minSeconds = 10,
		ground = "Harvest Foods side strip", -- (Level 13) HarvestGrounds' too: never both at once
	},
	-- Sawyer Lumber ④: the forecourt pavers in front of the store, round the porch planters.
	SawyerForecourtLeaves = {
		areas = { { x = -490, z = -800.5, w = 76, d = 19, y = 0.8 } },
		piles = { { -525, -794 }, { -455, -794 } },
		minSeconds = 12,
		ground = "Sawyer Lumber forecourt", -- (Level 13) SawyerGrounds' too
	},
	-- Junction Freight & Parcel ③: the forecourt pavers along the hub's south face, clear of the
	-- staff entrance's walkway (World). (checkpoint 2) Its ground is the forecourt, which the office
	-- windows' standing spots are on (Config/Windows BY_JOB).
	JunctionForecourtLeaves = {
		areas = { { x = -259, z = -795.5, w = 66, d = 9, y = 0.8 } },
		piles = { { -289, -794 }, { -229, -794 } },
		minSeconds = 6,
		ground = "Junction Freight & Parcel forecourt",
	},
	-- Town Hall ④: the brick forecourt. At y 0.8, so the portico deck (2.6) stays out.
	-- (checkpoint 2) Its ground is the forecourt, which the portico and forecourt wash shares.
	TownHallForecourtLeaves = {
		areas = { { x = -142.5, z = -463, w = 88, d = 14, y = 0.8 } },
		piles = { { -183.5, -459 }, { -101.5, -459 } },
		minSeconds = 10,
		ground = "Westbridge Town Hall forecourt",
	},
	-- (Level 13) Brightwater Linen: the entrance plaza's pavers (Linen.luau: x -256..-238, z
	-- -612..-594) and the mulch strip under the two maples on the south side.
	BrightwaterGrounds = {
		areas = {
			{ x = -247, z = -603, w = 18, d = 18, y = 0.8 },
			{ x = -279, z = -565, w = 34, d = 10, y = 0.1 },
		},
		piles = { { -241, -610 }, { -241, -596 }, { -279, -561 } },
		minSeconds = 10,
		ground = "Brightwater Linen plaza",
	},
	-- (Level 13) The Copper Spoon's terrace on Commerce Way (CopperSpoon.luau: x -536..-500, z
	-- -747.5..-732), round the pergola's posts, the three dining sets and the pots.
	CopperSpoonGrounds = {
		areas = { { x = -518, z = -739.75, w = 36, d = 15.5, y = 0.8 } },
		piles = { { -533, -734.5 }, { -503, -734.5 } },
		minSeconds = 10,
		ground = "The Copper Spoon terrace",
	},
	-- (Level 13) Premier Automotive: the sign bed's mulch under the red maple (PremierAutomotive.luau: the
	-- maple at (215, -472), its crown 13 across) and the walk from Gateway Drive beside it, where
	-- the piles are. The bed's grasses stand along its two ends.
	PremierMapleLeaves = {
		areas = {
			{ x = 215, z = -471.5, w = 12, d = 14, y = 0.55 },
			{ x = 206, z = -471, w = 3.4, d = 24, y = 0.8 },
		},
		piles = { { 206, -480 }, { 206, -462 } },
		minSeconds = 10,
		ground = "Premier Automotive maple bed",
	},
	-- (Level 15) The club plaza's west square (Commons.luau clubPlaza: the pavers' top 0.8): under its four trees,
	-- right round the flower bed in the middle (its plants reach x 56.4..67.6, z -484.6..-475.4).
	ClubPlazaCare = {
		areas = {
			{ x = 46, z = -480, w = 20, d = 42, y = 0.8 }, -- west of the bed
			{ x = 78, z = -480, w = 20, d = 42, y = 0.8 }, -- east of it
			{ x = 62, z = -493, w = 12, d = 16, y = 0.8 }, -- and between, behind it
			{ x = 62, z = -467, w = 12, d = 16, y = 0.8 }, -- and in front
		},
		piles = { { 62, -497 }, { 62, -463 } },
		minSeconds = 30,
		ground = "Westbridge Commons club plaza",
	},
	-- (Level 15) Under the apartments' five trees (docs/world/HOME_GROUNDS.md), on the lawn that's mowed after
	-- (Config/WorkSites), a pile beside each.
	LindenCourtyardLeaves = {
		areas = {
			{ x = -380, z = -958.5, w = 12, d = 9, y = 0.25 }, -- the maple by Linden Court
			{ x = -316, z = -968, w = 12, d = 12, y = 0.25 }, -- the oak by block A's east border
			{ x = -378, z = -935, w = 12, d = 12, y = 0.25 }, -- a birch
			{ x = -360, z = -949, w = 12, d = 12, y = 0.25 }, -- a birch
			{ x = -322, z = -930, w = 12, d = 12, y = 0.25 }, -- the oak by block B
		},
		piles = { { -380, -951.5 }, { -325, -968 }, { -369.5, -935 }, { -351.5, -947 }, { -331, -930 } },
		minSeconds = 15,
		ground = "Linden Court Apartments courtyard",
	},
	-- Under the townhomes' six birches, the long lawn's whole depth, a pile between each two.
	TownhomeLawnLeaves = {
		areas = {
			{ x = -549, z = -967, w = 12, d = 12, y = 0.26 },
			{ x = -526.5, z = -967, w = 12, d = 12, y = 0.26 },
			{ x = -504, z = -967, w = 12, d = 12, y = 0.26 },
			{ x = -476, z = -967, w = 12, d = 12, y = 0.26 },
			{ x = -453, z = -967, w = 12, d = 12, y = 0.26 },
			{ x = -430, z = -967, w = 12, d = 12, y = 0.26 },
		},
		piles = {
			{ -537.5, -967 },
			{ -515, -967 },
			{ -495, -967 },
			{ -485, -967 },
			{ -464.5, -967 },
			{ -441.5, -967 },
		},
		minSeconds = 15,
		ground = "Linden Court townhomes lawn",
	},
} :: { [string]: Place }

-- (Level 13) A business's one outside job blows its older job's own leaves, the same work area
-- (Config/Jobs J). Its own minimum time is the longer one of the two. Westbridge Produce's blows its
-- address's, the forecourt.
for jobId, older in
	{
		HarvestGrounds = "HarvestStripLeaves",
		JunctionGrounds = "JunctionForecourtLeaves",
		SawyerGrounds = "SawyerForecourtLeaves",
		TownHallGrounds = "TownHallForecourtLeaves",
		BrightwaterYards = "BrightwaterGrounds", -- (Level 14)
	}
do
	Leaves.BY_JOB[jobId] = Leaves.BY_JOB[older]
end

-- (Wave A) A job's own pressure-washing area, by job id, so washing no longer borrows the leaf
-- place. Piles aren't used.
Leaves.WASH_BY_JOB = {
	-- (Level 15) The walk along the south side of the apartments' residents' parking, to block B's entrance
	-- (docs/world/HOME_GROUNDS.md): the parking's own ground, its litter picked up first.
	LindenWalkWash = {
		areas = {
			{ x = -287.5, z = -963.5, w = 33, d = 3, y = 0.32 }, -- x -304..-271, past B1's terrace
			{ x = -243, z = -962.75, w = 56, d = 4.5, y = 0.32 }, -- x -271..-215, by the steps and the ramp's foot
		},
		piles = {},
		minSeconds = 20,
		ground = "Linden Court Apartments parking",
	},
	-- Westbridge Produce ⑤: the forecourt pavers, the same ground as Mr. Ortiz's FrontageLeaves
	-- (whose work area is the address), so the two never run at once.
	ProduceForecourtWash = {
		areas = { { x = -502, z = -462, w = 100, d = 12, y = 0.8 } },
		piles = {},
		minSeconds = 45,
		ground = "Westbridge Produce",
	},
	-- (Wave A, checkpoint 2) Harvest Foods ⑤: the back service strip: the raised walk along the
	-- rear wall and the bin pad (round the dumpster and the pallets). The refrigeration yard's pad
	-- is fenced and its gate is shut (no way in, in Studio), so it stays out.
	HarvestServiceWash = {
		areas = {
			{ x = -502, z = -644, w = 100, d = 4, y = 0.8 }, -- the service walk
			{ x = -461, z = -648, w = 18, d = 4, y = 0.8 }, -- the bin pad
		},
		piles = {},
		minSeconds = 45,
	},
	-- (Wave A, checkpoint 2) Sawyer Lumber ⑤, in two halves at z -823 (the parking aisle's middle;
	-- World): the same ground as each other and as the car park's cleanup (Config/Grounds BY_JOB),
	-- so only one runs at a time.
	SawyerCarParkWashNorth = {
		areas = { { x = -550, z = -833.5, w = 44, d = 21, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Sawyer Lumber car park",
	},
	SawyerCarParkWashSouth = {
		areas = { { x = -550, z = -812.5, w = 44, d = 21, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Sawyer Lumber car park",
	},
	-- (Level 13) both halves, SawyerGrounds' second step (Config/Jobs `from`)
	SawyerCarParkWash = {
		areas = { { x = -550, z = -823, w = 44, d = 42, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Sawyer Lumber car park",
	},
	-- (Wave A, checkpoint 2) Town Hall ⑤ with the forecourt: the portico deck, the ramp's landing
	-- and the ramp (TownHall.luau: the deck x -157.9..-127.1, z -470..-463; the landing to x
	-- -119.1, z -460; the ramp down to x -101.1, z -465.4..-460), at the deck's 2.6, where the wash
	-- finds the ramp's slope below; and the brick forecourt below them (its leaves' own area, at 0.8:
	-- the deck, the steps, the ramp and the beds stand over it, so no grime goes there). Alone, the
	-- portico is well under a minute's work. The forecourt is Mrs. Bennett's forecourt leaves' ground
	-- too, so the two never run at once.
	TownHallPorticoWash = {
		areas = {
			{ x = -142.5, z = -466.6, w = 30.4, d = 6.6, y = 2.6 }, -- the portico deck
			{ x = -123.1, z = -465.1, w = 7.6, d = 9.4, y = 2.6 }, -- the ramp's landing
			{ x = -110.1, z = -462.7, w = 17.6, d = 4.6, y = 2.6 }, -- the ramp
			{ x = -142.5, z = -463, w = 88, d = 14, y = 0.8 }, -- the brick forecourt
		},
		piles = {},
		minSeconds = 45,
		ground = "Westbridge Town Hall forecourt",
	},
	-- (The last 14 of Level 11, 2026-12-23) Each closes its area while it's worked (Config/WorkBarriers):
	-- its paving is the closed box 3 in, inside the tape. y 0.2, the road's height (T&L).
	-- (Measured in Studio 2026-12-23) The five dock aprons are truck wells: a floor 20 wide at -3 by
	-- the dock face and a ramp 20 wide up to the road. A mark looks for paving only 2.5 studs down
	-- (JobService), so a box at 0.2 left the floor's marks in the air: each well is two boxes, the
	-- floor at -3 and the ramp's upper 12 studs at 0.2. The ramp's foot (5 studs) stays out: a mark
	-- there would sit in the ramp's own box, and the check for room sees the ramp's whole box.
	-- Westbridge Produce ⑥, the dock apron in halves at z -516.5 (one at a time)
	ProduceApronWashNorth = {
		areas = {
			{ x = -440.5, z = -530.25, w = 17, d = 21.5, y = -3 }, -- the floor, from the drain to the ramp
			{ x = -421, z = -530.25, w = 12, d = 21.5, y = 0.2 }, -- the ramp's upper 12 studs
		},
		piles = {},
		minSeconds = 45,
		ground = "Westbridge Produce dock apron",
	},
	ProduceApronWashSouth = {
		areas = {
			{ x = -440.5, z = -502.75, w = 17, d = 21.5, y = -3 }, -- the floor, from the drain to the ramp
			{ x = -421, z = -502.75, w = 12, d = 21.5, y = 0.2 }, -- the ramp's upper 12 studs
		},
		piles = {},
		minSeconds = 45,
		ground = "Westbridge Produce dock apron",
	},
	-- Harvest Foods ⑥, the dock apron in halves at z -614.5
	HarvestApronWashNorth = {
		areas = {
			{ x = -440.5, z = -628.25, w = 17, d = 21.5, y = -3 }, -- the floor, from the drain to the ramp
			{ x = -421, z = -628.25, w = 12, d = 21.5, y = 0.2 }, -- the ramp's upper 12 studs
		},
		piles = {},
		minSeconds = 45,
		ground = "Harvest Foods dock apron",
	},
	HarvestApronWashSouth = {
		areas = {
			{ x = -440.5, z = -600.75, w = 17, d = 21.5, y = -3 }, -- the floor, from the drain to the ramp
			{ x = -421, z = -600.75, w = 12, d = 21.5, y = 0.2 }, -- the ramp's upper 12 studs
		},
		piles = {},
		minSeconds = 45,
		ground = "Harvest Foods dock apron",
	},
	-- (Level 13) the whole apron, HarvestGrounds' second step (Config/Jobs `from`): the halves' two
	-- boxes, and the strip between them that the halves' tape kept
	HarvestApronWash = {
		areas = {
			{ x = -440.5, z = -614.5, w = 17, d = 49, y = -3 }, -- the floor, from the drain to the ramp
			{ x = -421, z = -614.5, w = 12, d = 49, y = 0.2 }, -- the ramp's upper 12 studs
		},
		piles = {},
		minSeconds = 45,
		ground = "Harvest Foods dock apron",
	},
	-- Sawyer Lumber ⑥, the dock apron
	SawyerApronWash = {
		areas = {
			{ x = -440.5, z = -830, w = 17, d = 22, y = -3 }, -- the floor, from the drain to the ramp
			{ x = -421, z = -830, w = 12, d = 22, y = 0.2 }, -- the ramp's upper 12 studs
		},
		piles = {},
		minSeconds = 45,
		ground = "Sawyer Lumber dock apron",
	},
	-- (Level 13) The three across the Service Road, turned the other way (the dock face east, the ramp
	-- up to the west), each in its closed box 3 in: Star Laundry's, Brightwater's (its floor runs in
	-- under the loading court) and Lakeside's, round the box truck at dock 3.
	StarApronWash = {
		areas = {
			{ x = -359, z = -504, w = 16, d = 40, y = -3 }, -- the floor, from the ramp to the drain
			{ x = -378.5, z = -504, w = 12, d = 40, y = 0.2 }, -- the ramp's upper 12 studs
		},
		piles = {},
		minSeconds = 45,
		ground = "Star Laundry dock apron",
	},
	LinenApronWash = {
		areas = {
			{ x = -348, z = -603, w = 16, d = 40, y = -3 },
			{ x = -367, z = -603, w = 12, d = 40, y = 0.2 },
		},
		piles = {},
		minSeconds = 45,
		ground = "Brightwater Linen dock apron",
	},
	LakesideApronWash = {
		areas = {
			{ x = -359.5, z = -686, w = 17, d = 40, y = -3 },
			{ x = -379, z = -686, w = 12, d = 40, y = 0.2 },
		},
		piles = {},
		minSeconds = 45,
		ground = "Lakeside Event Rentals dock apron",
	},
	-- (Level 13) The Copper Spoon's covered van court, round the van in stall 1, and the service yard
	-- behind the kitchen (CopperSpoon.luau): the three strips round the bins' pen, never inside it, as its
	-- gates are shut (in Studio, 2026-12-25). Only the court is closed (T&L).
	SpoonCourtWash = {
		areas = {
			{ x = -441, z = -718, w = 16, d = 38, y = 0.2 },
			{ x = -453.5, z = -669, w = 3, d = 17, y = 0.2 }, -- in front of the pen's gates
			{ x = -463, z = -676, w = 15, d = 3, y = 0.2 }, -- between the pen and the kitchen's wall
			{ x = -473.5, z = -669, w = 5, d = 17, y = 0.2 }, -- behind the pen
		},
		piles = {},
		minSeconds = 45,
		ground = "The Copper Spoon van court",
	},
	-- Junction ④, the whole truck well to z -795, turned the other way (the dock face east, the ramp
	-- up to the west): one of Junction's three, never two
	JunctionApronWash = {
		areas = {
			{ x = -303.5, z = -827.5, w = 17, d = 59, y = -3 }, -- the floor, from the ramp to the drain
			{ x = -323, z = -827.5, w = 12, d = 59, y = 0.2 }, -- the ramp's upper 12 studs
		},
		piles = {},
		minSeconds = 45,
		ground = "Junction Freight & Parcel truck ground",
	},
	-- The Travel Center's #20, one diesel lane at a time: the other stays open for fuel
	DieselLaneWashD1 = {
		areas = { { x = 476, z = -622, w = 8, d = 78, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Westbridge Travel Center diesel lanes",
	},
	DieselLaneWashD2 = {
		areas = { { x = 493, z = -622, w = 8, d = 78, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Westbridge Travel Center diesel lanes",
	},
	-- Precision Auto Spa #25 A, the pay lanes round the islands and the paying car
	SpaPayLaneWash = {
		areas = { { x = 627, z = -548.25, w = 44, d = 17.5, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Precision Auto Spa pay lanes",
	},
	-- #25 B, the vacuum bays round the parked car, the pads and the sign's post
	SpaVacuumBayWash = {
		areas = { { x = 609.25, z = -495, w = 14.5, d = 42, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Precision Auto Spa vacuum bays",
	},
	-- (Level 14: docs/gameplay/LEVEL_14_PLAN.md) The paving that joins Level 13's round at each business,
	-- its last step (Config/Jobs K1 and K2). Where vehicles drive, it's the closed box 3 in
	-- (Config/WorkBarriers), up to the building on the side against one.
	-- Westbridge Commercial Motors: the service apron in front of the bays (CommercialMotors.luau: x
	-- 648..697, z -700..-686)
	CommercialMotorsApronWash = {
		areas = { { x = 672.5, z = -693, w = 43, d = 14, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Westbridge Commercial Motors service apron",
	},
	-- Motor Row Collision & Recovery: the bays' apron and the lane in front of it (CollisionRecovery.luau: x
	-- 301.5..336, z -704..-698). Never the paint booth.
	CollisionApronWash = {
		areas = { { x = 318.75, z = -703.5, w = 28.5, d = 11, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Motor Row Collision & Recovery apron",
	},
	-- Westbridge Auto Service: the apron in front of the bays (AutoService.luau: x 216..273.2, z -698..-692)
	AutoServiceApronWash = {
		areas = { { x = 244.5, z = -696.5, w = 51, d = 9, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Westbridge Auto Service apron",
	},
	-- Economy Motors: the aisle between the two rows of cars (EconomyMotors.luau: x 309..333, z
	-- -529..-456); the turning area at its south end stays open.
	EconomyAisleWash = {
		areas = { { x = 321, z = -492.5, w = 18, d = 67, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Economy Motors aisle",
	},
	-- Premier Automotive: the display plaza round the turntable, west, north and its corners
	-- (PremierAutomotive.luau: the plaza at 0.8, x 208..285, z -553..-524; the turntable 10.5 round
	-- (253, -538.5), never washed), 3 in from its closed area.
	PremierPlazaWash = {
		areas = {
			{ x = 238.75, z = -539.5, w = 7.5, d = 25, y = 0.8 },
			{ x = 252.75, z = -550.5, w = 20.5, d = 3, y = 0.8 },
			{ x = 244.25, z = -528.75, w = 3.5, d = 3.5, y = 0.8 },
			{ x = 261.5, z = -547.75, w = 3, d = 2.5, y = 0.8 },
			{ x = 261.5, z = -528.75, w = 3, d = 3.5, y = 0.8 },
		},
		piles = {},
		minSeconds = 45,
		ground = "Premier Automotive display plaza",
	},
	-- The T&L Academy: the covered walk to the entrance (Academy.luau: x -647..-641 at 0.8, its canopy z
	-- -844..-787), between its posts and the wall. Raised, so nothing closes.
	AcademyWalkWash = {
		areas = { { x = -644.3, z = -817, w = 4.6, d = 53, y = 0.8 } },
		piles = {},
		minSeconds = 30,
		ground = "T&L Academy covered walk",
	},
	-- Star Laundry: the transfer yard (Laundry.luau: x -348..-300, z -544..-530), up to the vans' door
	StarTransferYardWash = {
		areas = { { x = -324, z = -535.5, w = 42, d = 11, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Star Laundry transfer yard",
	},
	-- Brightwater Linen: the van lane's half by the vans' door (Linen.luau: x -348..-300, z -576..-544)
	BrightwaterVanLaneWash = {
		areas = { { x = -324, z = -569.5, w = 42, d = 13, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Brightwater Linen van lane",
	},
	-- Lakeside Event Rentals: half of the vans' apron, round the van parked at its door (EventRental.luau: x
	-- -388..-348, z -749..-709; the van x -369..-350, z -722..-714)
	LakesideVanApronWash = {
		areas = { { x = -366.5, z = -718.5, w = 37, d = 13, y = 0.2 } },
		piles = {},
		minSeconds = 45,
		ground = "Lakeside Event Rentals vans' apron",
	},
	-- (Level 19) Restaurant Row's back yards, x 40..190, z -872..-863, their bin stores left out: the strip along the
	-- service lane, inside the tape at -863.5 (Config/WorkBarriers), and what's between the bin stores behind it. The same ground as the yards' litter (Config/Grounds).
	RowBackYardsWash = {
		areas = {
			{ x = 115, z = -865.4, w = 148, d = 3.6, y = 0.8 },
			{ x = 75, z = -869.4, w = 52, d = 4.4, y = 0.8 },
			{ x = 125, z = -869.4, w = 32, d = 4.4, y = 0.8 },
			{ x = 165, z = -869.4, w = 32, d = 4.4, y = 0.8 },
		},
		piles = {},
		minSeconds = 30,
		ground = "Restaurant Row back yards",
	},
} :: { [string]: Place }

-- (Wave A) The leaves a job clears: its own area (BY_JOB), or its customer's address's (PLACES), as
-- before. The second result says it's the job's own.
function Leaves.placeFor(jobId: string, address: string): (Place?, boolean)
	local own = Leaves.BY_JOB[jobId]
	if own then
		return own, true
	end
	return Leaves.PLACES[address], false
end

-- (Wave A) The paving a job pressure-washes: its own area (WASH_BY_JOB), or the address's place.
function Leaves.washFor(jobId: string, address: string): (Place?, boolean)
	local own = Leaves.WASH_BY_JOB[jobId]
	if own then
		return own, true
	end
	return Leaves.PLACES[address], false
end

-- (Wave A) A job's own work area (what gets reserved): its `ground`, or its own name.
function Leaves.jobProperty(jobId: string, address: string, place: Place): string
	return place.ground or `{address} · {jobId}`
end

-- The two piles on a house's lawn: on its street edge (the side away from the house), a quarter
-- of the way in from each end, so they sit either side of the front walk. The lawn is the box
-- centred at cx, cz, sx wide and sz deep (not turned); the house is at hx, hz.
function Leaves.lawnPiles(
	cx: number,
	cz: number,
	sx: number,
	sz: number,
	hx: number,
	hz: number
): { { number } }
	local inset = Leaves.PILE_INSET
	if math.abs(hz - cz) / sz >= math.abs(hx - cx) / sx then
		local edge = cz - (if hz > cz then 1 else -1) * (sz / 2 - inset)
		return { { cx - sx / 4, edge }, { cx + sx / 4, edge } }
	end
	local edge = cx - (if hx > cx then 1 else -1) * (sx / 2 - inset)
	return { { edge, cz - sz / 4 }, { edge, cz + sz / 4 } }
end

-- Which pile (index) is nearest to x, z.
function Leaves.nearestPile(piles: { { number } }, x: number, z: number): number
	local best, bestDistance = 1, math.huge
	for i, pile in piles do
		local dx, dz = pile[1] - x, pile[2] - z
		local distance = dx * dx + dz * dz
		if distance < bestDistance then
			best, bestDistance = i, distance
		end
	end
	return best
end

return Leaves
