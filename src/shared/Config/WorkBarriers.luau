--!strict
-- (Level 11) The jobs whose work area closes while it's worked (Julie, 2026-12-21: "if the player
-- is driving a bike or vehicle the yellow dots should stop them right before the sign gets put up.
-- they cant go any farther"): the work that's on ground vehicles also use, such as the dock aprons,
-- Junction's rear lane and truck court, the Travel Center's diesel lanes and truck parking, and the
-- Spa's pay lanes and vacuum bays.
--
-- While the job is worked, a ridden bike or a driven vehicle stops at the area's edge and people on
-- foot walk through (WorkBarrierService, T&L's). Traffic cones, caution tape, yellow dots and a sign
-- stand WorkArea.MARKERS_IN (3 studs) inside it (WorkZoneService). The area opens again whenever the
-- job ends: finished, quit or cancelled, or the worker leaving the game.
--
-- The boxes are T&L's, checked against the roads, the public walks and every counter and drop-off
-- point (tl-level11-area-boxes-2026-12-23.md). Never grow one: grown, eight would reach a road or a
-- walk. The job's own work (Config/Leaves WASH_BY_JOB, Config/Grounds BY_JOB) is the box 3 in, so
-- it's inside the tape. Square to the world, at least 2 studs each way; y is the road's height, 0.2
-- (the barrier reaches 5 below it, over a truck well's floor).
--   behind: ground whose only way out is through the area (a truck well behind its court). It stays
--     open, and whoever is on it as the area closes may drive out through.
--   sign: the side the sign stands on, where vehicles come from (N: -Z, S: +Z, E: +X, W: -X;
--     the south side if not given).
--   moreSigns: other signs, each on a `side`, at `along` on it (its x for N and S, its z for E and
--     W), where vehicles also come in (T&L, 2026-12-23: Junction's rear lane, from the courier lane).
--   refuses: the bookings turned away while it's closed (WorkZoneService.refuses): "Docks" (a truck
--     at a dock it cuts off), "CourierLane" (Junction's one-way courier lane, out only along the rear
--     lane) and "SpaCars" (the pay lanes are the Spa's only way in). Nothing books yet: truck
--     deliveries and the academy's courses will. When they do (T&L, 2026-12-23), both ways round:
--     don't offer a wash or cleanup while anyone's running or ringing job has a stop, counter or
--     work site in its boxes or behind; don't offer a job needing vehicle access there while the
--     area is closed or its wash is ringing or accepted; and if two still cross, the delivery keeps
--     its job and the closed time is added to its targetSeconds, so it never fails for a closure.
--     One stop is in an area: Junction's pickup window, in the office windows' strip. It's collected
--     on foot, through the tape; no bike is ever left on the lane (asphalt), and getting on, outside
--     the strip, loads it. While the rear lane is closed it stays reachable from Commerce Way.
--   edges: a side whose markers don't stand 3 in: its own distance, or `wall`, the side against a
--     building (no tape there). Util/WorkZone.
--   title: the signs' first line, where it isn't WorkZoneService's "WORKERS PRESENT" (Level 14: "WET PAINT").
-- Never closed together (one lock each: the jobs' shared ground): D1 with D2, the two truck-parking
-- halves, any two of Junction's three.
-- (Level 13) An area is also closed by a step worked there (Config/Jobs Step `from`, with the older
-- job's id or a place's own): shut as that step starts, open again as it's done (JobService
-- closeArea). Two places have no job of their own: Harvest's whole apron, its two halves' boxes put
-- together, and the pay lanes' litter, the pay lanes wash's box.
--
-- No requires and no Roblox APIs (Lune tests).

local WorkBarriers = {}

export type Box = { x0: number, x1: number, z0: number, z1: number, y: number }
export type Side = "N" | "S" | "E" | "W"
export type SignAt = { side: Side, along: number? }
export type Edges = { N: number?, S: number?, E: number?, W: number?, wall: Side? }
export type Area = {
	boxes: { Box },
	behind: { Box }?,
	sign: Side?,
	moreSigns: { SignAt }?,
	refuses: { string }?,
	edges: Edges?,
	title: string?,
}

local function box(x0: number, x1: number, z0: number, z1: number): Box
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, y = 0.2 }
end

-- Junction's truck well, behind its court (its docks open only onto it)
local JUNCTION_WELL = box(-332, -292, -860, -795)

WorkBarriers.BY_JOB = {
	-- Commerce Park's dock aprons: the Service Road at x -412 (never past it), the trucks from there
	ProduceApronWashNorth = { boxes = { box(-452, -412, -544, -516.5) }, sign = "E" },
	ProduceApronWashSouth = { boxes = { box(-452, -412, -516.5, -489) }, sign = "E" },
	HarvestApronWashNorth = { boxes = { box(-452, -412, -642, -614.5) }, sign = "E" },
	HarvestApronWashSouth = { boxes = { box(-452, -412, -614.5, -587) }, sign = "E" },
	HarvestApronWash = { boxes = { box(-452, -412, -642, -587) }, sign = "E" }, -- (Level 13) both halves
	SawyerApronWash = { boxes = { box(-452, -412, -844, -816) }, sign = "E" },
	-- Junction's three: all four docks shut while the well or the court is closed; while the rear
	-- lane is, the courier lane has no way out forwards
	JunctionApronWash = { boxes = { JUNCTION_WELL }, sign = "W", refuses = { "Docks" } },
	JunctionTruckCourtCleanup = {
		boxes = { box(-388, -332, -860, -806) },
		behind = { JUNCTION_WELL, box(-388, -332, -806, -795) }, -- the well, and the court's south strip
		sign = "W",
		refuses = { "Docks" },
	},
	JunctionRearLaneCleanup = {
		boxes = { box(-388, -207, -878, -860) },
		behind = { box(-226, -207, -860, -791) }, -- the courier lane
		sign = "W",
		-- and facing the courier lane, where vans come in (T&L, 2026-12-23)
		moreSigns = { { side = "S", along = -216.5 } },
		refuses = { "CourierLane" },
	},
	-- Junction's office windows, the east face (T&L, 2026-12-25; Julie: "should actually include all the
	-- windows around the left side too"): the strip of the courier lane under the glass, pickup stand C.
	-- It ends at the stands' painted line, so the lane's traffic side (x -216.5 to -207, 9.5 wide, a van
	-- 8.7) stays open past it: nothing has to turn back, nothing is behind it, no booking of the lane is
	-- refused. Closed with the rear lane too, whoever is in the lane still backs out past it. The tape is
	-- 1 in on the lane's side, not 3: Junction's two parked cargo bikes reach x -218.15.
	JunctionOfficeWindows = {
		boxes = { box(-226, -216.5, -826, -796.5) },
		sign = "S",
		edges = { E = 1, wall = "W" },
	},
	-- The Travel Center: trucks in from Gateway Drive, to the south
	DieselLaneWashD1 = { boxes = { box(469, 483, -664, -580) }, sign = "S" },
	DieselLaneWashD2 = { boxes = { box(486, 500, -664, -580) }, sign = "S" },
	TruckParkingCleanupA = { boxes = { box(366, 424, -664, -580) }, sign = "S" },
	TruckParkingCleanupB = { boxes = { box(424, 466, -664, -580) }, sign = "S" },
	-- The Spa: cars in off the Loop at the pay lanes' west end; the vacuum bays from the aisle, east
	SpaPayLaneWash = {
		boxes = { box(602, 652, -560, -536.5) },
		behind = { box(652, 698, -560, -536.5) }, -- the turn into the tunnel
		sign = "W",
		refuses = { "SpaCars" },
	},
	SpaVacuumBayWash = { boxes = { box(599, 619.5, -519, -471) }, sign = "E" }, -- the Loop's walk at x 599
	-- (Level 13; T&L, 2026-12-25) Commerce Park's west side, each closed as its step begins. Checked
	-- against the builders and the ground in the place: none reaches a road or a walk, and every
	-- delivery stop is outside them.
	-- Three truck wells whose ramps come up to the Service Road (never past x -388; Brightwater's ends
	-- at its own ramp's top, x -376, so vans still pass it to its van lane). Nothing is behind them.
	StarApronWash = { boxes = { box(-388, -348, -527, -481) }, sign = "W" },
	LinenApronWash = { boxes = { box(-376, -337, -626, -580) }, sign = "W" },
	LakesideApronWash = { boxes = { box(-388, -348, -709, -663) }, sign = "W" },
	-- The Copper Spoon's covered court, its three stalls. The bay at the receiving door, to the south
	-- (z -692 on), stays open for deliveries.
	SpoonCourtWash = { boxes = { box(-452, -430, -740, -696) }, sign = "E" },
	-- (Level 13, painting; T&L, 2026-12-25) The two accessible spaces and their striped strips, closed
	-- for the whole job. No road, walk, parked vehicle or delivery stop is inside, and about 9.5 studs
	-- of each car park's aisle stay open beside it.
	SawyerParkingPainting = { boxes = { box(-557, -524.6, -819.5, -798.9) }, sign = "N" },
	AcademyParkingPainting = { boxes = { box(-644.4, -622.5, -878.5, -848.5) }, sign = "E" },
	-- (Level 14; T&L, 2026-12-26, tl-level14-area-boxes-2026-12-26.md) Checked against the builders, not in
	-- Studio yet. An open bay or door behind an area is `behind`, so nobody's vehicle is shut in there.
	CommercialMotorsApronWash = {
		boxes = { box(648, 697, -700, -683) },
		behind = { box(648, 697, -746, -700) }, -- the three open bays
		sign = "S",
		edges = { wall = "N" },
	},
	CollisionApronWash = {
		boxes = { box(301.5, 336, -712, -698) },
		behind = { box(301.5, 336, -698, -650) }, -- the bays
		sign = "N",
		edges = { wall = "S" },
	},
	AutoServiceApronWash = {
		boxes = { box(216, 273, -704, -692) },
		behind = { box(216, 273, -692, -668) }, -- the bays
		sign = "N",
		edges = { wall = "S" },
	},
	-- The lot's only driveway is this aisle: the customer spaces, the turning area, the prep garage and the
	-- ground between the cars on show are all behind it.
	EconomyAisleWash = {
		boxes = { box(309, 333, -529, -456) },
		behind = {
			box(287, 309, -529, -459),
			box(333, 357, -529, -459),
			box(287, 357, -573, -529),
			box(287, 319, -597, -573),
		},
		sign = "S",
		moreSigns = { { side = "N" } },
	},
	-- The display plaza, a kerb up; bikes can ride on by its two ramps. Its tape is 1.5 in on the east, to
	-- clear the turntable.
	PremierPlazaWash = {
		boxes = { { x0 = 232, x1 = 266, z0 = -553, z1 = -524, y = 0.8 } },
		sign = "W",
		moreSigns = { { side = "E", along = -527 } },
		edges = { E = 1.5, wall = "N" },
	},
	StarTransferYardWash = {
		boxes = { box(-348, -300, -544, -530) },
		behind = { box(-348, -300, -530, -500) }, -- inside the open transfer door
		sign = "W",
		edges = { wall = "S" },
	},
	BrightwaterVanLaneWash = {
		boxes = { box(-348, -300, -576, -560) },
		behind = { box(-337, -300, -606, -576) }, -- inside the open van door
		sign = "W",
		edges = { W = 1.5, wall = "N" }, -- (1.5: clear of the downpipe)
	},
	LakesideVanApronWash = {
		boxes = { box(-388, -348, -728, -709) },
		behind = { box(-348, -318, -727, -700) }, -- inside the open van door
		sign = "W",
		edges = { N = 1.5, wall = "E" }, -- (1.5: clear of the door's post)
	},
	-- The bike lanes: the lane and its line, and no more of the road; the kerb is the wall. The cones stand on
	-- the white line, and a strip across each end closes the lane to the kerb. (World's look at the map,
	-- 2026-12-26: Commerce Way's kerb turns away at x -430, into the Service Road's corner, so it ends there.
	-- Two street lamps' feet reach half a stud over Gateway Drive's kerb, x -132 and -52, clear of the marks.)
	CommerceBikeLanePainting = {
		boxes = { box(-568, -430, -758.4, -754) },
		sign = "W",
		moreSigns = { { side = "E" } },
		edges = { N = 0.2, wall = "S" },
		title = "WET PAINT",
	},
	GatewayBikeLanePainting = {
		boxes = { box(-190, -40, -451, -446.6) },
		sign = "W",
		moreSigns = { { side = "E" } },
		edges = { S = 0.2, wall = "N" },
		title = "WET PAINT",
	},
	-- (Levels 16, 18 and 19) Three more. Market Street and North Avenue have one lane 7 wide each way, so the box ends
	-- on the bike lane's own edge and the cones stand inside it (T&L, 2026-12-31). The long ones have a sign in their
	-- middle too, on the road's side.
	MarketBikeLanePainting = {
		boxes = { box(118, 258, -1033, -1029) },
		sign = "W",
		moreSigns = { { side = "E" } },
		edges = { N = 0.8, wall = "S" },
		title = "WET PAINT",
	},
	NorthAvenueBikeLanePainting = {
		boxes = { box(150, 400, -1341, -1337) },
		sign = "E",
		moreSigns = { { side = "W" }, { side = "S", along = 275 } },
		edges = { S = 0.8, wall = "N" },
		title = "WET PAINT",
	},
	BoulevardBikeLanePainting = {
		boxes = { box(-24, -20, -1012, -798) },
		sign = "N",
		moreSigns = { { side = "S" }, { side = "E", along = -905 } },
		edges = { E = 0.8, wall = "W" },
		title = "WET PAINT",
	},
	-- (Level 19) Restaurant Row's back yards with their three van bays, at the sidewalks' height, one stud short of
	-- the service lane, which stays open: the biggest van still gets by (T&L, 2027-01-01,
	-- docs/world/RESTAURANT_ROW_VANS.md). The tape stands clear of the bin stores. "RowBays": vans' deliveries there.
	RowBackYards = {
		boxes = { { x0 = 40, x1 = 190, z0 = -872, z1 = -863, y = 0.8 } },
		sign = "S",
		moreSigns = { { side = "S", along = 165 }, { side = "W", along = -865.5 } },
		refuses = { "RowBays" },
		edges = { S = 0.5, E = 0.8, W = 0.8, wall = "N" },
	},
} :: { [string]: Area }
WorkBarriers.BY_JOB.SpaPayLaneCleanup = WorkBarriers.BY_JOB.SpaPayLaneWash -- (Level 13) the same lanes

function WorkBarriers.forJob(jobId: string): Area?
	return WorkBarriers.BY_JOB[jobId]
end

return WorkBarriers
