--!strict
-- Grounds Cleanup (2026-12-11, docs/gameplay/STARTER_JOBS_PLAN.md): litter (soda cans, paper,
-- pizza boxes: the house-cleaning trash) over a public place's paths and lawn, picked up into a
-- trash bag. Data only, so it can be tested with Lune. JobService puts an invisible marker over
-- each area and lays the litter on the ground there, not under the benches, the fountain or the
-- play equipment.
--
-- Each place is its own work area (`name` is what gets reserved), so picking up litter doesn't
-- hold the leaf blowing, mowing or washing there: litter on a path someone is blowing is fine.
-- Mrs. Foster has two (the park's paths and the playground), so two players can work for her at once.
--
-- Measured from the place (2026-12-11): the park's paths and plaza are at height 0.35 (the
-- promenade x -154 to -146 from the sidewalk to the plaza at z -93; the plaza round the fountain at
-- -150, -108, 15 across); the playground's safety surface is x -100 to -74, z -114 to -88 at 0.3,
-- with its path from the side path (x -104.5) to the gate; the Community Center's front lawn is
-- at 0 (x 23 to 56, mostly flower beds and the portico; the side lawn past the north wing is
-- open), its forecourt at 0.4. Each place has about a dozen pieces of litter: `coverage` is the
-- share of its open spots (4 studs apart) that get one.
--
-- (2026-12-16) Each place has its own minimum time, `minSeconds`: players cleared the litter well
-- inside the old 25 s and waited at "Finishing up". The playground 10 s, the park's paths 15 s,
-- the Community Center 18 s; the job's own minimum (Config/Jobs) is the smallest of them.

local Grounds = {}

export type Area = { x0: number, x1: number, z0: number, z1: number, y: number }
export type Place = { name: string, areas: { Area }, coverage: number, minSeconds: number }

Grounds.PLACES = {
	["Maplewood Park"] = {
		{
			name = "Maplewood Park paths",
			coverage = 0.22, -- of about 58 open spots
			minSeconds = 15,
			areas = {
				{ x0 = -154, x1 = -146, z0 = -92, z1 = -25, y = 0.35 }, -- the promenade
				{ x0 = -165, x1 = -135, z0 = -123, z1 = -93, y = 0.35 }, -- the plaza and its benches
			},
		},
		{
			name = "Maplewood Park playground",
			coverage = 0.5, -- of about 23 (the equipment fills the rest)
			minSeconds = 10,
			areas = {
				{ x0 = -99.5, x1 = -74.5, z0 = -113.5, z1 = -88.5, y = 0.3 }, -- inside the fence
				{ x0 = -106.5, x1 = -102.5, z0 = -103, z1 = -72, y = 0.35 }, -- the path to the gate
			},
		},
	},
	["Community Center"] = {
		{
			name = "Community Center grounds",
			coverage = 0.13, -- of about 90
			minSeconds = 18,
			areas = {
				{ x0 = 24, x1 = 46, z0 = -156, z1 = -76, y = 0 }, -- the front lawn, round the portico
				{ x0 = 25, x1 = 32, z0 = -131, z1 = -105, y = 0.4 }, -- the forecourt
				{ x0 = 23, x1 = 60, z0 = -184, z1 = -160, y = 0 }, -- the side lawn past the north wing
			},
		},
	},
	-- (Level 11) Sawyer Lumber's yard (Mr. Sawyer): offcuts and scrap along the open yard lane
	-- (paving top y 0.2), not the rack pad behind it, where the lumber racks stand.
	["Sawyer Lumber"] = {
		{
			name = "Sawyer Lumber yard",
			coverage = 0.18, -- of about 155 cells: about 28 pieces
			minSeconds = 30,
			areas = {
				{ x0 = -572, x1 = -417, z0 = -870, z1 = -854, y = 0.2 }, -- the yard lane
			},
		},
	},
} :: { [string]: { Place } }

-- (Wave A, checkpoint 2) A job's own litter place, by job id, so a business can have several
-- cleanups (Mr. Sawyer's yard lane, his car park and his staff lot) and today's yard job keeps its
-- lane. `name` is the work area (what gets reserved): Sawyer's car park cleanup is named for the
-- car park's ground, which its two washes share (Config/Leaves WASH_BY_JOB), so only one runs at
-- a time. From World's audit (docs/world/LEVEL_11_WORK_AREAS.md, by its row numbers). The lots are
-- the stalls and their walkways, never the Loop (World's rule 2). `coverage` is the share of open
-- spots with litter on them: these jobs' spots are 3 apart (the staff lot's 2.5: the yard stock
-- leaves few; Config/Jobs), and each lot's share is sized in Studio to the framework's 70 seconds
-- and more (at 4 apart and 0.7, each took 46 to 57 s).
Grounds.BY_JOB = {
	-- Westbridge Produce ⑦: the west lot's head-in stalls and the walkway along the building.
	ProduceLotCleanup = {
		{
			name = "Westbridge Produce west lot",
			-- 0.6 until five customers' cars took much of the lot (2026-12-24)
			coverage = 0.8,
			minSeconds = 30,
			areas = {
				-- The walkway first: the guide leads to the first area's middle, and the stalls' middle is
				-- under a parked car (Mr. Ortiz's five customers' cars, 2026-12-24).
				{ x0 = -556, x1 = -552, z0 = -550, z1 = -456, y = 0.8 }, -- the walkway
				{ x0 = -572, x1 = -556, z0 = -550, z1 = -456, y = 0.2 }, -- the stalls
			},
		},
	},
	-- Harvest Foods ⑦: the west lot's stalls.
	HarvestLotCleanup = {
		{
			name = "Harvest Foods west lot",
			coverage = 0.75,
			minSeconds = 30,
			areas = {
				{ x0 = -572, x1 = -556, z0 = -656, z1 = -556, y = 0.2 },
			},
		},
	},
	-- Sawyer Lumber ⑧: the car park (8 stalls, the aisle and the crossing), the washes' ground.
	SawyerCarParkCleanup = {
		{
			name = "Sawyer Lumber car park",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = -572, x1 = -528, z0 = -844, z1 = -802, y = 0.2 },
			},
		},
	},
	-- Sawyer Lumber ⑨: the outdoor yard north of the lane (round the yard stock) and the staff lot
	-- by the staff door (round the bins' cedar screen).
	SawyerStaffLotCleanup = {
		{
			name = "Sawyer Lumber staff lot and yard",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = -520, x1 = -432, z0 = -880, z1 = -870, y = 0.2 }, -- the outdoor yard
				{ x0 = -452, x1 = -412, z0 = -816, z1 = -791, y = 0.2 }, -- the staff lot
			},
		},
	},
	-- (The last 14 of Level 11, 2026-12-23) Each closes its area while it's worked (Config/WorkBarriers):
	-- its litter is in the closed box 3 in, inside the tape. Junction's two share the truck well's lock
	-- (never two of Junction's three at once), the truck parking's halves one lock.
	-- Junction ⑤, the rear lane: the vans' way round
	JunctionRearLaneCleanup = {
		{
			name = "Junction Freight & Parcel truck ground",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = -385, x1 = -210, z0 = -875, z1 = -863, y = 0.2 },
			},
		},
	},
	-- Junction ⑦, the truck court
	JunctionTruckCourtCleanup = {
		{
			name = "Junction Freight & Parcel truck ground",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = -385, x1 = -335, z0 = -857, z1 = -809, y = 0.2 },
			},
		},
	},
	-- The Travel Center's #24 A, bays P1 to P4, round the two parked rigs
	TruckParkingCleanupA = {
		{
			name = "Westbridge Travel Center truck parking",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = 369, x1 = 421, z0 = -661, z1 = -583, y = 0.2 },
			},
		},
	},
	-- #24 B, bays P5 to P7, round the parked rig
	TruckParkingCleanupB = {
		{
			name = "Westbridge Travel Center truck parking",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = 427, x1 = 463, z0 = -661, z1 = -583, y = 0.2 },
			},
		},
	},
	-- (Level 13) Precision Auto Spa's pay lanes, SpaInside's last step (Config/Jobs `from`): the pay
	-- lanes wash's ground and closed box, so the two never run at once.
	SpaPayLaneCleanup = {
		{
			name = "Precision Auto Spa pay lanes",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = 605, x1 = 649, z0 = -557, z1 = -539.5, y = 0.2 },
			},
		},
	},
	-- (Level 13) The four Level 12 businesses' lots, each the last step of its inside job: the stalls and
	-- the paving behind, never the aisle.
	StarEastLotCleanup = {
		{
			name = "Star Laundry east lot",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = -234, x1 = -218, z0 = -550, z1 = -456, y = 0.2 },
			},
		},
	},
	BrightwaterLotCleanup = {
		{
			name = "Brightwater Linen east lot",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = -234, x1 = -218, z0 = -656, z1 = -556, y = 0.2 }, -- the stalls
				{ x0 = -344, x1 = -256, z0 = -634, z1 = -630, y = 0.8 }, -- the rear walk
				{ x0 = -330, x1 = -316, z0 = -640, z1 = -634, y = 0.8 }, -- the bin pad
			},
		},
	},
	LakesideYardCleanup = {
		{
			name = "Lakeside Event Rentals staff yard and east lot",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = -284, x1 = -240, z0 = -676, z1 = -656, y = 0.2 }, -- the staff yard
				{ x0 = -234, x1 = -218, z0 = -749, z1 = -656, y = 0.2 }, -- the stalls
			},
		},
	},
	-- (Level 13) Sawyer's yard lane, the Yard Cleanup's own ground, littered from end to end: its few
	-- pieces with the store's sweep were 79 s, less than the cleanup alone pays for (Studio 2026-12-25)
	SawyerYardLaneCleanup = {
		{
			name = "Sawyer Lumber yard",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = -572, x1 = -417, z0 = -870, z1 = -854, y = 0.2 },
			},
		},
	},
	SpoonLotCleanup = {
		{
			name = "The Copper Spoon west lot",
			coverage = 0.7,
			minSeconds = 30,
			areas = {
				{ x0 = -572, x1 = -556, z0 = -749, z1 = -656, y = 0.2 },
			},
		},
	},
	-- (Level 13) Town Hall's brick forecourt and the sidewalk along it, TownHallInside's last step (the
	-- sweep alone is under a minute, in Studio 2026-12-25). The forecourt leaves' and the portico wash's
	-- ground, so none of them run at once; the deck, the ramp and the beds stand over it.
	TownHallFrontCleanup = {
		{
			name = "Westbridge Town Hall forecourt",
			coverage = 0.9,
			minSeconds = 15,
			areas = {
				{ x0 = -184, x1 = -100, z0 = -470, z1 = -451, y = 0.8 },
			},
		},
	},
	-- (Level 13) Motor Row's five dealers: the litter round the cars parked on each one's lot, the last
	-- step of its inside job (sweeping and windows alone were 42 to 69 s, in Studio 2026-12-25): the
	-- stalls, never the aisle.
	CommercialLotCleanup = {
		{
			name = "Westbridge Commercial Motors display row",
			coverage = 0.7,
			minSeconds = 15,
			areas = {
				{ x0 = 610, x1 = 692, z0 = -622, z1 = -613, y = 0.2 },
			},
		},
	},
	CollisionLotCleanup = {
		{
			name = "Motor Row Collision & Recovery front and rear lots",
			coverage = 0.8,
			minSeconds = 15,
			areas = {
				{ x0 = 294, x1 = 330, z0 = -745, z1 = -727, y = 0.2 }, -- the customers' stalls, by the reception
				{ x0 = 290, x1 = 334, z0 = -628, z1 = -606, y = 0.2 },
			},
		},
	},
	AutoServiceLotCleanup = {
		{
			name = "Westbridge Auto Service rear lot",
			coverage = 1,
			minSeconds = 15,
			areas = {
				{ x0 = 210, x1 = 276, z0 = -628, z1 = -606, y = 0.2 },
			},
		},
	},
	EconomyLotCleanup = {
		{
			name = "Economy Motors west row",
			coverage = 0.9,
			minSeconds = 15,
			areas = {
				{ x0 = 288, x1 = 312, z0 = -532, z1 = -480, y = 0.2 },
			},
		},
	},
	PremierLotCleanup = {
		{
			name = "Premier Automotive display row and customer parking",
			coverage = 1,
			minSeconds = 15,
			areas = {
				{ x0 = 224, x1 = 272, z0 = -522, z1 = -508, y = 0.2 }, -- the customers' stalls, by the plaza
				{ x0 = 221, x1 = 272, z0 = -482, z1 = -460, y = 0.2 },
			},
		},
	},
	-- (Level 13) The T&L Academy's car park, the row of stalls along the covered walk (Academy.luau)
	AcademyLotCleanup = {
		{
			name = "T&L Academy west stalls",
			coverage = 0.6,
			minSeconds = 15,
			areas = {
				{ x0 = -640, x1 = -625, z0 = -875, z1 = -798, y = 0.2 },
			},
		},
	},
	-- (Level 13) Westbridge Commons (Ms. Tran), each beside its lawn (Config/WorkSites): the gravel path
	-- round the event lawn, up its side and along its south end (Commons.luau: 4 wide, top 0.2), and the
	-- lake path along the lake's south and west shores (6 wide, top 0.35). Never the cycling loop.
	EventLawnPathWest = {
		{
			name = "Westbridge Commons gravel path, southwest",
			coverage = 0.9,
			minSeconds = 5,
			areas = {
				{ x0 = 38, x1 = 42, z0 = -660, z1 = -526, y = 0.2 },
				{ x0 = 38, x1 = 108, z0 = -526, z1 = -522, y = 0.2 },
			},
		},
	},
	EventLawnPathEast = {
		{
			name = "Westbridge Commons gravel path, southeast",
			coverage = 0.9,
			minSeconds = 5,
			areas = {
				{ x0 = 178, x1 = 182, z0 = -660, z1 = -526, y = 0.2 },
				{ x0 = 112, x1 = 182, z0 = -526, z1 = -522, y = 0.2 },
			},
		},
	},
	LakePathSouth = {
		{
			name = "Westbridge Commons lake path, south",
			coverage = 0.8,
			minSeconds = 5,
			areas = {
				{ x0 = -168, x1 = -52, z0 = -539.6, z1 = -534.4, y = 0.35 },
				{ x0 = -180.6, x1 = -175, z0 = -640, z1 = -552, y = 0.35 }, -- the west shore
			},
		},
	},
	-- (Level 14) The same grounds, further round: the gravel path on past the bandstand along the lawn's
	-- north end, and the lake path all the way round, but for the timber deck off its north side (x
	-- -115..-105).
	EventLawnPathWestLong = {
		{
			name = "Westbridge Commons gravel path, southwest",
			coverage = 0.9,
			minSeconds = 5,
			areas = {
				{ x0 = 38, x1 = 42, z0 = -658, z1 = -526, y = 0.2 },
				{ x0 = 38, x1 = 108, z0 = -526, z1 = -522, y = 0.2 },
				{ x0 = 38, x1 = 108, z0 = -662, z1 = -658, y = 0.2 },
			},
		},
	},
	EventLawnPathEastLong = {
		{
			name = "Westbridge Commons gravel path, southeast",
			coverage = 0.9,
			minSeconds = 5,
			areas = {
				{ x0 = 178, x1 = 182, z0 = -658, z1 = -526, y = 0.2 },
				{ x0 = 112, x1 = 182, z0 = -526, z1 = -522, y = 0.2 },
				{ x0 = 112, x1 = 182, z0 = -662, z1 = -658, y = 0.2 },
			},
		},
	},
	LakePathRound = {
		{
			name = "Westbridge Commons lake path, south",
			coverage = 0.8,
			minSeconds = 5,
			areas = {
				{ x0 = -168, x1 = -52, z0 = -539.6, z1 = -534.4, y = 0.35 }, -- south
				{ x0 = -180.6, x1 = -175, z0 = -640, z1 = -552, y = 0.35 }, -- west
				{ x0 = -168, x1 = -118, z0 = -660.6, z1 = -655.4, y = 0.35 }, -- north, west of the deck
				{ x0 = -102, x1 = -52, z0 = -660.6, z1 = -655.4, y = 0.35 }, -- and east of it
				{ x0 = -45, x1 = -39.4, z0 = -640, z1 = -552, y = 0.35 }, -- east
			},
		},
	},
	-- (Level 14) Maple Creek Trail east of the boulevard, both edges of its first 220 studs (Config/Leaves
	-- CreekTrailLeaves has the trail itself). The same ground as the leaves.
	CreekTrailLitter = {
		{
			name = "Maple Creek Trail, east",
			coverage = 0.9, -- (0.22 left six pieces: Studio, 2026-12-29)
			minSeconds = 5,
			areas = {
				{ x0 = 44, x1 = 76, z0 = -326, z1 = -323, y = 0 },
				{ x0 = 84, x1 = 128, z0 = -315.5, z1 = -312.5, y = 0 },
				{ x0 = 140, x1 = 164, z0 = -320, z1 = -317, y = 0 },
				{ x0 = 172, x1 = 204, z0 = -330, z1 = -327, y = 0 },
				{ x0 = 216, x1 = 246, z0 = -332.5, z1 = -329.5, y = 0 }, -- (between the two path lights)
				{ x0 = 252, x1 = 264, z0 = -329, z1 = -326, y = 0 },
			},
		},
	},
	-- (Level 16) The trail itself west of the boulevard, as it bends (Entrance.luau trailMid; 8 wide, top 0.3), beside
	-- the strip that's mowed; and the footpath across the green, between its ramps (6 wide, top 0.3).
	TrailWestLitter = {
		{
			name = "Maple Creek Trail, west",
			coverage = 0.35,
			minSeconds = 5,
			areas = {
				{ x0 = -306, x1 = -292, z0 = -322, z1 = -317, y = 0.3 },
				{ x0 = -292, x1 = -278, z0 = -324.5, z1 = -319.5, y = 0.3 },
				{ x0 = -278, x1 = -264, z0 = -327, z1 = -322, y = 0.3 },
				{ x0 = -264, x1 = -250, z0 = -329, z1 = -324, y = 0.3 },
				{ x0 = -250, x1 = -236, z0 = -330.7, z1 = -325.7, y = 0.3 },
				{ x0 = -236, x1 = -222, z0 = -332, z1 = -327, y = 0.3 },
				{ x0 = -222, x1 = -208, z0 = -333.1, z1 = -328.1, y = 0.3 },
				{ x0 = -208, x1 = -194, z0 = -334.1, z1 = -329.1, y = 0.3 },
				{ x0 = -194, x1 = -180, z0 = -335.1, z1 = -330.1, y = 0.3 },
				{ x0 = -180, x1 = -166, z0 = -336.1, z1 = -331.1, y = 0.3 },
				{ x0 = -166, x1 = -152, z0 = -336.9, z1 = -331.9, y = 0.3 },
				{ x0 = -152, x1 = -138, z0 = -337.9, z1 = -332.9, y = 0.3 },
				{ x0 = -138, x1 = -124, z0 = -338.6, z1 = -333.6, y = 0.3 },
				{ x0 = -124, x1 = -110, z0 = -338.6, z1 = -333.6, y = 0.3 },
				{ x0 = -110, x1 = -96, z0 = -337.6, z1 = -332.6, y = 0.3 },
				{ x0 = -96, x1 = -82, z0 = -335.5, z1 = -330.5, y = 0.3 },
				{ x0 = -82, x1 = -68, z0 = -333.6, z1 = -328.6, y = 0.3 },
				{ x0 = -68, x1 = -54, z0 = -333.2, z1 = -328.2, y = 0.3 },
				{ x0 = -54, x1 = -40, z0 = -333.4, z1 = -328.4, y = 0.3 },
			},
		},
	},
	GreenPathLitter = {
		{
			name = "The green, Main Street",
			coverage = 0.45,
			minSeconds = 5,
			areas = { { x0 = -203, x1 = -197, z0 = 25, z1 = 105, y = 0.3 } },
		},
	},
	-- (Level 15) The apartments' residents' parking (docs/world/HOME_GROUNDS.md): its 14 spaces, never the aisle
	-- between the rows nor the hatched strip beside the accessible space.
	LindenParking = {
		{
			name = "Linden Court Apartments parking",
			coverage = 0.7,
			minSeconds = 45,
			areas = {
				{ x0 = -291, x1 = -264, z0 = -1021, z1 = -1004, y = 0.2 }, -- 3 spaces, west of the way in
				{ x0 = -246, x1 = -219, z0 = -1021, z1 = -1004, y = 0.2 }, -- 3, east of it
				{ x0 = -293, x1 = -257, z0 = -983, z1 = -966, y = 0.2 }, -- 4, the accessible one last
				{ x0 = -252, x1 = -216, z0 = -983, z1 = -966, y = 0.2 }, -- 4
			},
		},
	},
	-- (Level 15) The gravel path all the way round, from behind the bandstand to the lawn's south end (Commons.luau:
	-- 4 wide, top 0.2): the same path as the event lawns', both halves. (Executive Development, 2026-12-28: the big
	-- lawns keep their approved pay and get more work, until the time fits it.) Every place gets a piece, and they lie
	-- closer than on the event lawns' (Config/Jobs), in one row, and in two behind the bandstand, where the crowd's
	-- litter blows to: the job took 162 to 172 s of its 180 in Studio with one row all round, 172 with two rows along
	-- 88 studs of it (2026-12-29).
	BandstandPath = {
		{
			name = "Westbridge Commons gravel path, all round",
			coverage = 1,
			minSeconds = 5,
			areas = {
				{ x0 = 38, x1 = 182, z0 = -662, z1 = -660, y = 0.2 }, -- behind the bandstand, the far side
				{ x0 = 38, x1 = 182, z0 = -660, z1 = -658, y = 0.2 }, -- and the near side
				{ x0 = 38, x1 = 42, z0 = -658, z1 = -526, y = 0.2 },
				{ x0 = 178, x1 = 182, z0 = -658, z1 = -526, y = 0.2 },
				{ x0 = 38, x1 = 182, z0 = -526, z1 = -522, y = 0.2 },
			},
		},
	},
	-- (Level 15) The club plaza, east of the square whose leaves are blown (Config/Leaves ClubPlazaCare): round the
	-- pavilion (x 100..130, z -488..-472) and in among the bike racks. The same ground as the leaves.
	ClubPlazaLitter = {
		{
			name = "Westbridge Commons club plaza",
			coverage = 0.3,
			minSeconds = 5,
			areas = {
				{ x0 = 132, x1 = 189, z0 = -502, z1 = -459, y = 0.8 }, -- the bike racks' end
				{ x0 = 89, x1 = 98, z0 = -502, z1 = -459, y = 0.8 }, -- before the pavilion
				{ x0 = 98, x1 = 132, z0 = -502, z1 = -490, y = 0.8 }, -- behind it
				{ x0 = 98, x1 = 132, z0 = -470, z1 = -460, y = 0.8 }, -- and in front
			},
		},
	},
	-- (Levels 18 and 19) Restaurant Row (World's builder): each terrace's litter, in the way between its two rows of
	-- tables and in the gaps in each row (everywhere else is under a chair); the front walk's; and the back yards',
	-- round their bin stores. The same ground as the terraces' wiping (Config/Floors) and the yards' wash (Leaves).
	CoffeeTerraceLitter = {
		{
			name = "Fountain Coffee terrace",
			coverage = 1,
			minSeconds = 5,
			areas = {
				{ x0 = 47, x1 = 69, z0 = -920.7, z1 = -916.3, y = 0.8 }, -- between the rows
				{ x0 = 53.25, x1 = 55.25, z0 = -925, z1 = -921.5, y = 0.8 }, -- and between the tables
				{ x0 = 53.25, x1 = 55.25, z0 = -916, z1 = -912.5, y = 0.8 },
				{ x0 = 60.75, x1 = 62.75, z0 = -925, z1 = -921.5, y = 0.8 },
				{ x0 = 60.75, x1 = 62.75, z0 = -916, z1 = -912.5, y = 0.8 },
			},
		},
	},
	BakeryTerraceLitter = {
		{
			name = "Buttercup Bakery terrace",
			coverage = 0.65,
			minSeconds = 5,
			areas = {
				{ x0 = 71, x1 = 87, z0 = -920.7, z1 = -916.3, y = 0.8 }, -- between the rows
				{ x0 = 93, x1 = 109, z0 = -920.7, z1 = -916.3, y = 0.8 },
				{ x0 = 78, x1 = 80, z0 = -925, z1 = -921.5, y = 0.8 }, -- and between the tables
				{ x0 = 78, x1 = 80, z0 = -916, z1 = -912.5, y = 0.8 },
				{ x0 = 100, x1 = 102, z0 = -925, z1 = -921.5, y = 0.8 },
				{ x0 = 100, x1 = 102, z0 = -916, z1 = -912.5, y = 0.8 },
			},
		},
	},
	PiazzaTerraceLitter = {
		{
			name = "Piazza Kitchen terrace",
			coverage = 0.65,
			minSeconds = 5,
			areas = {
				{ x0 = 111, x1 = 127, z0 = -920.7, z1 = -916.3, y = 0.8 }, -- between the rows
				{ x0 = 133, x1 = 149, z0 = -920.7, z1 = -916.3, y = 0.8 },
				{ x0 = 118, x1 = 120, z0 = -925, z1 = -921.5, y = 0.8 }, -- and between the tables
				{ x0 = 118, x1 = 120, z0 = -916, z1 = -912.5, y = 0.8 },
				{ x0 = 140, x1 = 142, z0 = -925, z1 = -921.5, y = 0.8 },
				{ x0 = 140, x1 = 142, z0 = -916, z1 = -912.5, y = 0.8 },
			},
		},
	},
	GrillTerraceLitter = {
		{
			name = "WB Grill terrace",
			coverage = 0.6,
			minSeconds = 5,
			areas = {
				{ x0 = 151, x1 = 181, z0 = -920.7, z1 = -916.3, y = 0.8 }, -- between the rows
				{ x0 = 157.75, x1 = 159.75, z0 = -923.5, z1 = -921, y = 0.8 }, -- and between the tables
				{ x0 = 157.75, x1 = 159.75, z0 = -916.5, z1 = -914, y = 0.8 },
				{ x0 = 165, x1 = 167, z0 = -923.5, z1 = -921, y = 0.8 },
				{ x0 = 165, x1 = 167, z0 = -916.5, z1 = -914, y = 0.8 },
				{ x0 = 172.25, x1 = 174.25, z0 = -923.5, z1 = -921, y = 0.8 },
				{ x0 = 172.25, x1 = 174.25, z0 = -916.5, z1 = -914, y = 0.8 },
			},
		},
	},
	RowFrontWalkLitter = {
		{
			name = "Restaurant Row front walk",
			coverage = 0.55,
			minSeconds = 5,
			areas = { -- (as its sweep's, Config/Floors)
				{ x0 = 30.4, x1 = 189.6, z0 = -910, z1 = -905.4, y = 0.8 },
				{ x0 = 40.4, x1 = 46.6, z0 = -926, z1 = -910, y = 0.8 },
				{ x0 = 87.4, x1 = 92.6, z0 = -926, z1 = -910, y = 0.8 },
				{ x0 = 127.4, x1 = 132.6, z0 = -926, z1 = -910, y = 0.8 },
				{ x0 = 181.6, x1 = 189.6, z0 = -926, z1 = -910, y = 0.8 },
				{ x0 = 30.4, x1 = 39.2, z0 = -905.4, z1 = -862.5, y = 0.8 },
			},
		},
	},
	RowBackYards = {
		{
			name = "Restaurant Row back yards",
			coverage = 0.25,
			minSeconds = 50,
			areas = {
				{ x0 = 41, x1 = 189, z0 = -867.2, z1 = -863.6, y = 0.8 }, -- along the service lane, inside the tape
				{ x0 = 49, x1 = 101, z0 = -871.6, z1 = -867.2, y = 0.8 }, -- and between the bin stores
				{ x0 = 109, x1 = 141, z0 = -871.6, z1 = -867.2, y = 0.8 },
				{ x0 = 149, x1 = 181, z0 = -871.6, z1 = -867.2, y = 0.8 },
			},
		},
	},
} :: { [string]: { Place } }

-- (Wave A) The litter places a job works: its own (BY_JOB), or its customer's address's (PLACES),
-- as before. The second result says they're the job's own.
function Grounds.placesFor(jobId: string, address: string): ({ Place }?, boolean)
	local own = Grounds.BY_JOB[jobId]
	if own then
		return own, true
	end
	return Grounds.PLACES[address], false
end

return Grounds
