--!strict
-- (Level 11) Job sites set out here rather than by a part on the map: Westbridge's buildings
-- carry only PlannedJobType (tools/westbridge-build/README.md), so nothing there becomes a job
-- site by itself. JobService makes each one for the customer at `address` who lists `jobId`.
--
-- Places are world studs from the builders (tools/westbridge-build), checked in Studio with the
-- first playtest. Jobs that work like window cleaning, leaf blowing, floor sweeping, grounds
-- cleanup or pressure washing find their places in Config/Windows, Leaves, Floors and Grounds,
-- as Maplewood's do; this list is for the rest (a lawn, a car).
--
-- No Roblox APIs (Lune tests).
local EventLayouts = if script
	then require(script.Parent.EventLayouts)
	else (require :: any)("./EventLayouts")
local DogVisits = if script then require(script.Parent.DogVisits) else (require :: any)("./DogVisits")

export type Area = { x0: number, x1: number, z0: number, z1: number, y: number } -- y: the top

-- (Level 11) One mark of a layout: where a piece goes, which piece (a ServerStorage.GrindLineAssets
-- model, tools/westbridge-build/EventKit.luau), the way its front faces (degrees from north, -Z,
-- turning toward east, +X) and the job step it belongs to. (Level 12) Step 0: set out when the work
-- starts, as the scenery (event serving's chairs and tables). `y`: its own height (a plate on a
-- table), else the layout's.
export type Mark = { x: number, z: number, item: string, facing: number, step: number, y: number? }

export type Site = {
	address: string, -- the customer's (Config/NPCs)
	jobId: string,
	-- Invisible markers over these areas, the work on their tops (a lawn's grass).
	areas: { Area }?,
	-- (Level 15) Leaves out what's marked NoGrass there (flower beds, walks), as the lawns made on the map do.
	offBeds: boolean?,
	-- Or one marker here { x, y, z }: the pin and where the player arrives (a car's bay). (Level 12)
	-- With a layout too, only here: the work starts here and goes on to the layout (event serving).
	at: { number }?,
	-- A car washed where it stands: the vehicle model under this folder of Workspace nearest the
	-- point { x, z } (the library's cars are all named Sedan or SUV, so a path can't pick one).
	car: { under: { string }, near: { number } }?,
	-- (Julie's Level 11 and 12 playtest, 2026-12-20) A detail: the businesses (Config/Detailing.LOTS)
	-- whose parked cars it takes, several at a time and in turn (JobService); the marker and the
	-- pin go to each detail's first car (from `at`'s nearest the first time, if given).
	fleet: { string }?,
	-- (Level 11) Marks where pieces are set out (event setup), on the ground (top `y`): the marker
	-- goes at their middle. (Level 15) `goes`: all of it is cleared away a little after the job
	-- (Config/EventLayouts).
	layout: { y: number, marks: { Mark }, goes: boolean? }?,
	-- (Level 12) The yard of a Westbridge home, by its Address: its lot's `FrontLawn` marker is the
	-- job's site, and its `GardenBed`s are the place `beds` (Config/Jobs `from`). Both come from the
	-- houses' builder (tools/westbridge-build/Residential.luau).
	home: string?,
	beds: string?,
	-- (Level 13) And its `Driveway` and `FrontWalk`, the place `drive`: washed as Maplewood's are. The
	-- jobs at one home are one site, so the flowers one leaves make way for the next.
	drive: string?,
	-- (Level 14) And its back fence, the place `fence`: the boards along the back of the garden, the side
	-- toward the house.
	fence: string?,
	-- (Level 15) The front yards of several homes, by their addresses: each one's `FrontLawn` (a Westbridge home)
	-- or its mowing area (a Maplewood one). They're held together, so no one's working at any of them; `called`:
	-- how the job card names the place.
	yards: { string }?,
	called: string?,
	-- and what their leaves are blown off after the lawns, of each home's lot: its `FrontWalk`, its `Driveway`. The
	-- places the leaves and the front windows are done at are the job's own name with "Leaves" and "Windows".
	paving: { string }?,
	-- by address, a home whose paving isn't the others': the last 6 studs of a walk or a driveway on the crescent
	-- lie under the ramp up to the sidewalk, and three homes' walks are hardly longer (Residential, 2026-12-28).
	pavingAt: { [string]: { string } }?,
	-- (Level 14) A round of parked work vehicles, one stop after another: each one's name on the job card,
	-- the model's own name and the folder of Workspace it's somewhere under. The job starts at the first.
	-- (Level 17) `near`: which of several alike, by where it stands { x, z }. `part`: only this model of it
	-- (a rig's "Tractor"). `spots`: how many places are washed on it, if not Detailing.ROUND_SPOTS.
	vehicles: {
		{
			name: string,
			model: string,
			under: { string },
			near: { number }?,
			part: string?,
			spots: number?,
		}
	}?,
	-- (Level 17) Cars that come with the job and go when it's over, a round at a time (Config/CarSpots).
	rounds: boolean?,
	-- (Level 14) Other work areas it needs kept free: the closed ground those vehicles stand on.
	holds: { string }?,
	-- (Level 14) Work areas it's worked on with others of its kind, and with nobody else: two operators can
	-- each do a job on one warehouse floor, but that floor's sweep waits for both, and they wait for it.
	shares: { string }?,
	-- (Level 14) It's inside the building: the guide leads to its way in first, where it has one marked.
	inside: boolean?,
	-- The work area it holds while someone works there (default: the home, else the address).
	property: string?,
}

local WorkSites = {}

-- (Level 11) An event on the Commons (Ms. Parker): four rows of ten chairs on the event lawn
-- facing the bandstand (at x 110, z -634, its steps and their flower beds to z -615.5), and five
-- cocktail tables behind them. Lawn top y 0.12 (tools/westbridge-build/Commons.luau). (Level 12,
-- "Yes, add work", 2026-12-22) Ms. Parker's own setup is a bigger event: ten rows of ten (`rows`),
-- then five banquet tables behind them, set out bare (step 2) and each dressed with its cloth (step
-- 3). Her tear-down and Ms. Moretti's serving keep the four rows and the cocktail tables.
local function commonsEvent(rows: number?, banquet: boolean?): { y: number, marks: { Mark } }
	local marks = {}
	for row = 0, (rows or 4) - 1 do
		for seat = 0, 9 do
			table.insert(
				marks,
				{ x = 98.75 + seat * 2.5, z = -611 + row * 3.5, item = "EventChiavari", facing = 0, step = 1 }
			)
		end
	end
	for t = 0, 4 do
		if banquet then
			-- 7.5 apart (each is 6 long), 3.5 behind the last row
			local x, z = 95 + t * 7.5, -611 + (rows or 4) * 3.5 + 3
			table.insert(marks, { x = x, z = z, item = "EventBanquetTableBare", facing = 0, step = 2 })
			-- the cloth's mark on the bare table's top (2.5 above the lawn: JobService's TABLE_TOP)
			table.insert(
				marks,
				{ x = x, y = 0.12 + 2.5, z = z, item = "EventTableCloth", facing = 0, step = 3 }
			)
		else
			table.insert(
				marks,
				{ x = 100 + t * 5, z = -594, item = "EventCocktailTable", facing = 0, step = 2 }
			)
		end
	end
	return { y = 0.12, marks = marks }
end

-- (Level 12) Serving at that event (Ms. Moretti): its chairs and tables are out (step 0), and four
-- small plates go on each cocktail table (step 2), round its top, each facing out.
WorkSites.COCKTAIL_TOP = 3.42 -- the cocktail table's top on the lawn (EventCocktailTable is 3.3 tall)
local function commonsServing(): { y: number, marks: { Mark } }
	local marks = {}
	for _, mark in commonsEvent().marks do
		table.insert(marks, { x = mark.x, z = mark.z, item = mark.item, facing = mark.facing, step = 0 })
	end
	for t = 0, 4 do
		for k = 0, 3 do
			local facing = 45 + k * 90
			local a = math.rad(facing)
			table.insert(marks, {
				x = 100 + t * 5 + math.sin(a) * 0.58,
				z = -594 - math.cos(a) * 0.58,
				y = WorkSites.COCKTAIL_TOP,
				item = "ServingPlate",
				facing = facing,
				step = 2,
			})
		end
	end
	return { y = 0.12, marks = marks }
end

-- (Level 12) A yard's mowing keeps this far from a pine's trunk: house 2's hangs low over the lawn
-- (Residential's figure, for the trunk at about (-529, -1123)).
WorkSites.PINE_CLEAR = 4

-- (Level 12) Mr. Ortiz's Car-Trunk Orders: five customers parked in the west lot, eight boxes on the
-- pickup counter: three of the orders are two boxes (2026-12-24: five trips measured 45 s, under the
-- framework's 70). `trips` is the car of each box. The cars are tools/westbridge-build/Produce.luau's (customerCars), backed in with
-- their trunks to the walkway: `x`, `z` is each one's LoadAt, `load` its TrunkAt, `name` its CardName.
-- The stall at z -469.5 is the accessible one: no car there.
-- The boxes are stacked on the counter's west end, clear of the crates (x -520 on) and of where Market
-- Restock's order stands; the last in the list is taken first.
WorkSites.TRUNK_ORDERS = {
	counter = { name = "the order counter", x = -521.5, z = -475.5, y = 0.8 },
	boxes = {
		{ -524.2, 4.25, -480.4 },
		{ -522.5, 4.25, -480.4 },
		{ -520.8, 4.25, -480.4 },
		{ -524.2, 5.3, -480.4 },
		{ -522.5, 5.3, -480.4 },
		{ -520.8, 5.3, -480.4 },
		{ -523.35, 6.35, -480.4 },
		{ -521.65, 6.35, -480.4 },
	},
	trips = { 1, 2, 3, 4, 5, 1, 3, 5 },
	cars = {
		{ name = "the green SUV", x = -554.2, z = -478.5, y = 0.8, load = { -557, 3.4, -478.5 } },
		{ name = "the white sedan", x = -554.2, z = -487.5, y = 0.8, load = { -557, 3.2, -487.5 } },
		{ name = "the black SUV", x = -554.2, z = -496.5, y = 0.8, load = { -557, 3.4, -496.5 } },
		{ name = "the red sedan", x = -554.2, z = -505.5, y = 0.8, load = { -557, 3.2, -505.5 } },
		{ name = "the blue sedan", x = -554.2, z = -514.5, y = 0.8, load = { -557, 3.2, -514.5 } },
	},
}

-- (Level 17) Mr. Dawson's three big rigs (TravelCenter.luau: lanes P1, P2 and P6 of the truck parking), washed
-- from the ground: each one's cab, and with `whole` its trailer after it.
local function truckStop(whole: boolean): { any }
	local out = {}
	for i, lane in { 1, 2, 6 } do
		local which = ({ "first", "second", "third" })[i]
		for _, part in if whole then { "Tractor", "Trailer" } else { "Tractor" } do
			table.insert(out, {
				name = `the {which} {if part == "Tractor" then "cab" else "trailer"}`,
				model = `SleeperRig{lane}`,
				part = part,
				under = { "Westbridge", "MotorRow", "TravelCenter", "Vehicles" },
				spots = if part == "Tractor" then 110 else 150,
			})
		end
	end
	return out
end

WorkSites.LIST = {
	-- (Level 12) Mr. Ortiz's trunk orders start at the pickup counter. A work area of its own: the
	-- hall's deliveries and the west lot's litter don't touch it.
	{
		address = "Westbridge Produce",
		jobId = "CarTrunkOrders",
		at = { -521.5, 0.8, -475.5 },
		property = "Westbridge Produce trunk orders",
	},
	-- (Level 12, Julie 2026-12-24) The two customers' homes.
	{ address = "Star Laundry", jobId = "WillowYardOne", home = "1 Willow Crescent", beds = "WillowBedsOne" },
	{
		address = "Brightwater Linen",
		jobId = "WillowYardTwo",
		home = "2 Willow Crescent",
		beds = "WillowBedsTwo",
	},
	-- (Level 13) and their driveways and front walks with them
	{
		address = "Star Laundry",
		jobId = "WillowYardDriveOne",
		home = "1 Willow Crescent",
		beds = "WillowBedsOne",
		drive = "WillowDriveOne",
	},
	{
		address = "Brightwater Linen",
		jobId = "WillowYardDriveTwo",
		home = "2 Willow Crescent",
		beds = "WillowBedsTwo",
		drive = "WillowDriveTwo",
	},
	-- (Level 14) and their back fences
	{
		address = "Star Laundry",
		jobId = "WillowYardFenceOne",
		home = "1 Willow Crescent",
		beds = "WillowBedsOne",
		drive = "WillowDriveOne",
		fence = "WillowFenceOne",
	},
	{
		address = "Brightwater Linen",
		jobId = "WillowYardFenceTwo",
		home = "2 Willow Crescent",
		beds = "WillowBedsTwo",
		drive = "WillowDriveTwo",
		fence = "WillowFenceTwo",
	},
	-- (Level 13) Mrs. Chen's front lawn on Gateway Drive, in front of the counter's windows (Laundry.luau:
	-- lawn top y 0); its three birches keep the grass off their trunks.
	{
		address = "Star Laundry",
		jobId = "StarLaundryGrounds",
		areas = { { x0 = -342, x1 = -270, z0 = -473.6, z1 = -456, y = 0 } },
		property = "Star Laundry front lawn",
	},
	-- (Level 14) the same lawn, StarLaundryYards' first step
	{
		address = "Star Laundry",
		jobId = "StarLaundryYards",
		areas = { { x0 = -342, x1 = -270, z0 = -473.6, z1 = -456, y = 0 } },
		property = "Star Laundry front lawn",
	},
	-- (Level 13) Ms. Parker's lawns: round the tent yard on Commerce Way, and beside the showroom
	-- (EventRental.luau: lawn top y 0.3; the tents, the fence and the shrubs keep the grass off them.
	-- 2026-12-28, Julie: the yard's south fence 2.4 north, YARD_SHIFT; the lawn ends at it, both jobs').
	{
		address = "Lakeside Event Rentals",
		jobId = "LakesideGrounds",
		areas = {
			{ x0 = -348, x1 = -284, z0 = -749, z1 = -732.4, y = 0.3 },
			{ x0 = -246, x1 = -238, z0 = -728, z1 = -676, y = 0.3 },
		},
		property = "Lakeside Event Rentals lawns",
	},
	-- (Level 14) the same lawns, LakesideYards' first step
	{
		address = "Lakeside Event Rentals",
		jobId = "LakesideYards",
		areas = {
			{ x0 = -348, x1 = -284, z0 = -749, z1 = -732.4, y = 0.3 },
			{ x0 = -246, x1 = -238, z0 = -728, z1 = -676, y = 0.3 },
		},
		property = "Lakeside Event Rentals lawns",
	},
	-- (checkpoint 3) Mr. Dawson (Westbridge Travel Center #22): the Gateway corner lawn in three
	-- steps and the car-exit lawn (lawn top 0.1; Executive Development's audit). The pines, the
	-- boulders, the price sign's footings and the TRUCKS ENTERING post keep the grass off them. The
	-- same ground as the pines' corner leaves (Config/Leaves), so the two never run at once.
	{
		address = "Westbridge Travel Center",
		jobId = "TravelCenterLawn",
		areas = {
			{ x0 = 540, x1 = 567, z0 = -510, z1 = -491, y = 0.1 },
			{ x0 = 540, x1 = 560, z0 = -491, z1 = -470, y = 0.1 },
			{ x0 = 540, x1 = 550, z0 = -470, z1 = -461, y = 0.1 },
			{ x0 = 512, x1 = 567, z0 = -514, z1 = -510, y = 0.1 },
		},
		property = "Westbridge Travel Center corner lawn",
	},
	-- Mrs. Bennett (Town Hall): the whole lawn east of the forecourt, the TownHallLawn part (60 by
	-- 49). Lawn top y 0.12. (Julie, 2026-12-21: "for some reason the grass is in strips. its not the
	-- whole lawn") It was three strips with bare lanes along its two lines of trees (x -79..-73 and
	-- -57..-51); the trees' trunks keep the grass off them (JobService's head-height check), as on
	-- any lawn. Pay and XP stay the same (Julie: "keep the rate the same").
	{
		address = "Westbridge Town Hall",
		jobId = "TownHallLawn",
		areas = {
			{ x0 = -97.5, x1 = -38, z0 = -506, z1 = -457, y = 0.12 },
		},
		property = "Westbridge Town Hall lawn",
	},
	-- (Level 15) the same whole lawn, the first part of Town Hall's bigger job
	-- (Level 15) Whole properties, in stops (Config/Properties): three of the crescent's front yards at a time,
	-- and Maplewood's a street at a time.
	{
		address = "Fernway Property Care",
		jobId = "WillowYardsOneToThree",
		property = "Willow Crescent yards 1 to 3",
		yards = { "1 Willow Crescent", "2 Willow Crescent", "3 Willow Crescent" },
		paving = { "FrontWalk", "Driveway" },
		called = "Willow Crescent",
	},
	{
		address = "Fernway Property Care",
		jobId = "WillowYardsFourToSix",
		property = "Willow Crescent yards 4 to 6",
		yards = { "4 Willow Crescent", "5 Willow Crescent", "6 Willow Crescent" },
		paving = { "FrontWalk" },
		-- (room for one leaf on 5's walk, and for none on 6's)
		pavingAt = { ["5 Willow Crescent"] = { "Driveway" }, ["6 Willow Crescent"] = { "Driveway" } },
		called = "Willow Crescent",
	},
	{
		address = "Fernway Property Care",
		jobId = "WillowYardsSevenToNine",
		property = "Willow Crescent yards 7 to 9",
		yards = { "7 Willow Crescent", "8 Willow Crescent", "9 Willow Crescent" },
		paving = { "FrontWalk", "Driveway" },
		pavingAt = { ["9 Willow Crescent"] = { "Driveway" } }, -- (one leaf's room on its walk too)
		called = "Willow Crescent",
	},
	{
		address = "Community Center",
		jobId = "OakLaneYards",
		property = "Oak Lane front yards",
		yards = { "12 Oak Ln", "14 Oak Ln", "16 Oak Ln", "18 Oak Ln" },
		paving = { "FrontWalk" },
		called = "Oak Lane",
	},
	{
		address = "Community Center",
		jobId = "BirchCourtYards",
		property = "Birch Court front yards",
		yards = { "3 Birch Ct", "5 Birch Ct", "7 Birch Ct", "9 Birch Ct" },
		paving = { "FrontWalk" },
		called = "Birch Court",
	},
	-- And Linden Court's (docs/world/HOME_GROUNDS.md, from Residential's builders; counted on the map 2026-12-28:
	-- 1,046 marks and 360): the apartments' courtyard, round its walks and block A's borders, and the townhomes'
	-- long lawn, either side of the path across it. The beds are in Config/Beds, the parking in Config/Grounds.
	{
		address = "Fernway Property Care",
		jobId = "LindenCourtyard",
		areas = {
			{ x0 = -388, x1 = -302, z0 = -950, z1 = -918, y = 0.25 }, -- the big lawn, the courtyard's full width
			{ x0 = -388, x1 = -346, z0 = -963, z1 = -950, y = 0.25 }, -- west of the middle walk
			{ x0 = -342, x1 = -302, z0 = -958, z1 = -950, y = 0.25 }, -- between it and block B's walk
			{ x0 = -388, x1 = -354, z0 = -974, z1 = -968, y = 0.25 }, -- by block A's west border
			{ x0 = -334, x1 = -306, z0 = -978, z1 = -962, y = 0.25 }, -- the corner before its east border
		},
		property = "Linden Court Apartments courtyard",
	},
	{
		address = "Fernway Property Care",
		jobId = "TownhomeLawn",
		-- (`y` is 0.04 under the grass on purpose: the path, the benches' pads and the birches' rings are only just
		-- over it, and what's solid is looked for from 0.05 over the area's top)
		areas = {
			{ x0 = -561, x1 = -492, z0 = -973, z1 = -961, y = 0.26 },
			{ x0 = -488, x1 = -417, z0 = -973, z1 = -961, y = 0.26 },
		},
		property = "Linden Court townhomes lawn",
	},
	{
		address = "Westbridge Town Hall",
		jobId = "TownHallCare",
		areas = {
			{ x0 = -97.5, x1 = -38, z0 = -506, z1 = -457, y = 0.12 },
		},
		property = "Westbridge Town Hall lawn",
	},
	-- (Level 15) The Community Center's two lawns, the same as its Grounds Mowing's (src/kit/CommunityCenter.luau
	-- jobSites): the front one, first (the pin's on the forecourt), and the one past the north wing.
	{
		address = "Community Center",
		jobId = "CommunityCenterGrounds",
		areas = {
			{ x0 = 23, x1 = 56, z0 = -159, z1 = -71, y = 0 },
			{ x0 = 23, x1 = 94, z0 = -185, z1 = -159, y = 0 },
		},
		offBeds = true,
	},
	-- (Level 15) Ms. Tran's lawns either side of the bandstand, at the event lawn's north end, 13 and more from an
	-- event's chairs: a work area of their own. The gravel path round them is part of the two event lawns' paths.
	{
		address = "Westbridge Commons",
		jobId = "BandstandLawns",
		areas = {
			{ x0 = 42, x1 = 110, z0 = -658, z1 = -625, y = 0.12 },
			{ x0 = 110, x1 = 178, z0 = -658, z1 = -625, y = 0.12 },
		},
		property = "Westbridge Commons bandstand lawns",
		holds = { "Westbridge Commons gravel path, southwest", "Westbridge Commons gravel path, southeast" },
	},
	-- (Level 16) The field beside the Community Center, x 94 to 230, z -226 to -66 (grass at 0): three strips, each a
	-- work area of its own, about 1,800 marks. The wedding (EventLayouts) stands on the middle one, and holds it.
	{
		address = "Community Center",
		jobId = "CenterFieldNorth",
		areas = { { x0 = 94, x1 = 230, z0 = -226, z1 = -172.7, y = 0 } },
		property = "Community Center field, north",
	},
	{
		address = "Community Center",
		jobId = "CenterFieldMiddle",
		areas = { { x0 = 94, x1 = 230, z0 = -172.7, z1 = -119.3, y = 0 } },
		property = "Community Center field, middle",
	},
	{
		address = "Community Center",
		jobId = "CenterFieldSouth",
		areas = { { x0 = 94, x1 = 230, z0 = -119.3, z1 = -66, y = 0 } },
		property = "Community Center field, south",
	},
	-- (Level 16) Maple Creek Trail west of the boulevard, its south side, 16 deep: World's twelve pieces
	-- (2026-12-27), each 0.5 clear of the asphalt as the trail bends. 1,084 marks.
	{
		address = "Westbridge Commons",
		jobId = "TrailGrounds",
		areas = {
			{ x0 = -88, x1 = -32, z0 = -326, z1 = -310, y = 0 },
			{ x0 = -98, x1 = -88, z0 = -328, z1 = -312, y = 0 },
			{ x0 = -146, x1 = -98, z0 = -330, z1 = -314, y = 0 },
			{ x0 = -176, x1 = -146, z0 = -328.5, z1 = -312.5, y = 0 },
			{ x0 = -204, x1 = -176, z0 = -326.5, z1 = -310.5, y = 0 },
			{ x0 = -230, x1 = -204, z0 = -324.5, z1 = -308.5, y = 0 },
			{ x0 = -250, x1 = -230, z0 = -322.5, z1 = -306.5, y = 0 },
			{ x0 = -264, x1 = -250, z0 = -321, z1 = -305, y = 0 },
			{ x0 = -276, x1 = -264, z0 = -319, z1 = -303, y = 0 },
			{ x0 = -286, x1 = -276, z0 = -317, z1 = -301, y = 0 },
			{ x0 = -296, x1 = -286, z0 = -315, z1 = -299, y = 0 },
			{ x0 = -306, x1 = -296, z0 = -313.5, z1 = -297.5, y = 0 },
		},
		property = "Maple Creek Trail, west",
	},
	-- (Level 16) The green at the west end of Main Street, either side of its footpath, as far as 12 Oak Lane's
	-- fence (World, 2026-12-27). 1,671 marks, the most of any lawn.
	{
		address = "Maplewood Park",
		jobId = "TheGreen",
		areas = {
			{ x0 = -197, x1 = -160, z0 = 22, z1 = 108, y = 0 },
			{ x0 = -242, x1 = -203, z0 = 22, z1 = 108, y = 0 },
		},
		property = "The green, Main Street",
	},
	-- (Level 13) Ms. Tran (Westbridge Commons, tools/westbridge-build/Commons.luau): the event lawn's
	-- two south corners, 68 by 33 each (top y 0.12), clear of the event setup (its last tables at z
	-- -573), and the south green between the lake path and the cycling loop, either side of the Town
	-- Hall walk (the green's grass, y 0). Each is its own work area, so an event and both corners can
	-- be worked at once.
	{
		address = "Westbridge Commons",
		jobId = "EventLawnSouthwest",
		areas = { { x0 = 42.5, x1 = 110, z0 = -559, z1 = -526.5, y = 0.12 } },
		property = "Westbridge Commons event lawn, southwest",
	},
	{
		address = "Westbridge Commons",
		jobId = "EventLawnSoutheast",
		areas = { { x0 = 110, x1 = 177.5, z0 = -559, z1 = -526.5, y = 0.12 } },
		property = "Westbridge Commons event lawn, southeast",
	},
	{
		address = "Westbridge Commons",
		jobId = "SouthGreen",
		areas = {
			{ x0 = -175, x1 = -145, z0 = -533, z1 = -519, y = 0 },
			{ x0 = -140, x1 = -45, z0 = -533, z1 = -519, y = 0 },
		},
		property = "Westbridge Commons south green",
	},
	-- (Level 14) Each side of the event lawn: its corner up to 10 from the event's last tables (z -573),
	-- then on up beside them (the tables end at x 92 and 128), about two thirds more than the corner
	-- alone. The same work areas as Level 13's, so the two never run at once.
	{
		address = "Westbridge Commons",
		jobId = "EventLawnWest",
		areas = {
			{ x0 = 42.5, x1 = 110, z0 = -563, z1 = -526.5, y = 0.12 },
			{ x0 = 42.5, x1 = 82, z0 = -593, z1 = -563, y = 0.12 },
		},
		property = "Westbridge Commons event lawn, southwest",
	},
	{
		address = "Westbridge Commons",
		jobId = "EventLawnEast",
		areas = {
			{ x0 = 110, x1 = 177.5, z0 = -563, z1 = -526.5, y = 0.12 },
			{ x0 = 138, x1 = 177.5, z0 = -593, z1 = -563, y = 0.12 },
		},
		property = "Westbridge Commons event lawn, southeast",
	},
	{
		address = "Westbridge Commons",
		jobId = "SouthGreenLake",
		areas = {
			{ x0 = -175, x1 = -145, z0 = -533, z1 = -519, y = 0 },
			{ x0 = -140, x1 = -45, z0 = -533, z1 = -519, y = 0 },
		},
		property = "Westbridge Commons south green",
	},
	-- Ms. Parker (Lakeside Event Rentals): the event lawn on the Commons, a short walk from the
	-- rental showroom.
	{
		address = "Lakeside Event Rentals",
		jobId = "EventSetup",
		layout = commonsEvent(10, true), -- (Level 12) 100 chairs, the tables dressed
		property = "Westbridge Commons event lawn",
	},
	-- (Level 12) Ms. Parker's tear-down of an event on the same lawn, the four rows and the cocktail
	-- tables (one job there at a time)
	{
		address = "Lakeside Event Rentals",
		jobId = "EventTearDown",
		layout = commonsEvent(),
		property = "Westbridge Commons event lawn",
	},
	-- (Level 12) Ms. Moretti's serving at that event: it starts at The Copper Spoon's kitchen door
	-- (the trays) and holds the event lawn
	{
		address = "The Copper Spoon",
		jobId = "EventServing",
		at = { -460.5, 0.8, -687.5 },
		layout = commonsServing(),
		property = "Westbridge Commons event lawn",
	},
	-- (Levels 15 to 18) The events (Config/EventLayouts), each holding the place it stands on, so a party
	-- and a mower, a washer or another event are never there at once. Town Hall's lawn is the mowing's, the
	-- bandstand's lawns are theirs, and Premier's plaza is its wash's.
	{
		address = "Westbridge Town Hall",
		jobId = "GardenParty",
		layout = EventLayouts.gardenParty(),
		property = "Westbridge Town Hall lawn",
	},
	{
		address = "Lakeside Event Rentals",
		jobId = "WeddingSetup",
		layout = EventLayouts.wedding(),
		property = "Community Center field, middle", -- (mown by CenterFieldMiddle: never both at once)
	},
	{
		address = "Premier Automotive",
		jobId = "NewCarNight",
		layout = EventLayouts.newCarNight(),
		property = "Premier Automotive display plaza",
		holds = { "Premier Automotive" }, -- the detail of the cars on show
	},
	{
		address = "Lakeside Event Rentals",
		jobId = "TentParty",
		layout = EventLayouts.tentParty(),
		property = "Westbridge Commons bandstand lawns",
	},
	-- Ms. Vasquez's linens: from Brightwater Linen's counter to a party on the event lawn, which it holds
	{
		address = "Brightwater Linen",
		jobId = "PartyLinens",
		at = { -261.1, 0.8, -603 },
		layout = EventLayouts.partyLinens(),
		property = "Westbridge Commons event lawn",
	},
	-- Mr. Delgado (Precision Auto Spa): the Spa's customers' cars, from the SUV backed into
	-- detailing bay 1 (the bay floor's top is y 0.25), in turn (section 3: the same car every time).
	{
		address = "Precision Auto Spa",
		jobId = "ExteriorDetail",
		at = { 654, 0.25, -516 },
		fleet = { "Precision Auto Spa" },
	},
	-- (Julie's playtest, 2026-12-20: 494d71c, 8d27bf1) the managers' own lots, and Mr. Delgado's
	-- contract details on the lots of the companies that hired the Spa (a property of their own, so
	-- they and the Spa's own detail can both be out)
	{ address = "Economy Motors", jobId = "LotDetail", fleet = { "Economy Motors" } },
	{ address = "Premier Automotive", jobId = "ShowroomDetail", fleet = { "Premier Automotive" } },
	{ address = "Westbridge Auto Service", jobId = "ServiceDetail", fleet = { "Westbridge Auto Service" } },
	{
		address = "Motor Row Collision & Recovery",
		jobId = "CollectionDetail",
		fleet = { "Motor Row Collision & Recovery" },
	},
	{
		address = "Westbridge Commercial Motors",
		jobId = "FleetDetail",
		fleet = { "Westbridge Commercial Motors" },
	},
	-- (Level 14) The forklift jobs: the pin is at the building's forklift bay, where the player gets in.
	-- Each is one player's at a time, and the floors' sweeps wait for them (Config/Floors' work areas).
	{
		address = "Westbridge Produce",
		jobId = "ProducePutAway",
		at = { -460, 0.8, -516.5 },
		property = "Westbridge Produce deliveries by forklift",
		shares = { "Westbridge Produce racked aisles", "Westbridge Produce · ProduceStagingSweep" },
		inside = true,
	},
	{
		address = "Westbridge Produce",
		jobId = "ProduceBringOut",
		at = { -460, 0.8, -516.5 },
		property = "Westbridge Produce orders by forklift",
		shares = { "Westbridge Produce racked aisles", "Westbridge Produce · ProduceStagingSweep" },
		inside = true,
	},
	{
		address = "Junction Freight & Parcel",
		jobId = "JunctionCrossDock",
		at = { -267.1, 0.8, -808.9 },
		property = "Junction Freight & Parcel freight by forklift",
		shares = { "Junction Freight & Parcel floor" },
		inside = true,
	},
	-- (Level 14) Mr. Delgado's round of Commerce Park's work vans and trucks, from Junction's side west. While
	-- it's on, nobody can close the ground they stand on (two of the trucks are in dock wells).
	{
		address = "Precision Auto Spa",
		jobId = "FleetWashRoute",
		property = "Commerce Park work vehicles",
		vehicles = {
			{
				name = "Junction's van",
				model = "Van1",
				under = { "Westbridge", "CommercePark", "JunctionFreight", "Fleet" },
			},
			{
				name = "Sawyer's box truck",
				model = "BoxTruck",
				under = { "Westbridge", "CommercePark", "SawyerLumber", "Docks" },
			},
			{
				name = "the catering van",
				model = "CateringVan",
				under = { "Westbridge", "CommercePark", "CopperSpoon" },
			},
			{
				name = "Lakeside's van",
				model = "LakesideVan",
				under = { "Westbridge", "CommercePark", "LakesideEventRentals", "Docks" },
			},
			{
				name = "Lakeside's box truck",
				model = "BoxTruck",
				under = { "Westbridge", "CommercePark", "LakesideEventRentals", "Docks" },
			},
		},
		holds = {
			"Sawyer Lumber dock apron",
			"The Copper Spoon van court",
			"Lakeside Event Rentals vans' apron",
			"Lakeside Event Rentals dock apron",
		},
	},
	-- (Level 15) the same round with a sixth stop: Junction's 18-wheeler, backed onto dock 1 in its truck well
	{
		address = "Precision Auto Spa",
		jobId = "FleetWashRouteSix",
		property = "Commerce Park work vehicles",
		vehicles = {
			{
				name = "Junction's van",
				model = "Van1",
				under = { "Westbridge", "CommercePark", "JunctionFreight", "Fleet" },
			},
			{
				name = "Junction's 18-wheeler",
				model = "TractorTrailer",
				under = { "Westbridge", "CommercePark", "JunctionFreight", "Fleet" },
			},
			{
				name = "Sawyer's box truck",
				model = "BoxTruck",
				under = { "Westbridge", "CommercePark", "SawyerLumber", "Docks" },
			},
			{
				name = "the catering van",
				model = "CateringVan",
				under = { "Westbridge", "CommercePark", "CopperSpoon" },
			},
			{
				name = "Lakeside's van",
				model = "LakesideVan",
				under = { "Westbridge", "CommercePark", "LakesideEventRentals", "Docks" },
			},
			{
				name = "Lakeside's box truck",
				model = "BoxTruck",
				under = { "Westbridge", "CommercePark", "LakesideEventRentals", "Docks" },
			},
		},
		holds = {
			"Junction Freight & Parcel truck ground",
			"Sawyer Lumber dock apron",
			"The Copper Spoon van court",
			"Lakeside Event Rentals vans' apron",
			"Lakeside Event Rentals dock apron",
		},
	},
	-- (Level 17: docs/gameplay/LANDSCAPING_AND_CAR_CARE_JOBS.md section 3) Mr. Delgado's contracts and the
	-- employees' cars: the cars come with the job (Config/CarSpots)
	{
		address = "Precision Auto Spa",
		jobId = "AutoSpaContractFive",
		property = "Auto Spa contract, five cars",
		rounds = true,
	},
	{
		address = "Precision Auto Spa",
		jobId = "AutoSpaContractSix",
		property = "Auto Spa contract, six cars",
		rounds = true,
	},
	{
		address = "Precision Auto Spa",
		jobId = "AutoSpaContractSeven",
		property = "Auto Spa contract, seven cars",
		rounds = true,
	},
	{
		address = "Fernway Property Care",
		jobId = "EmployeesCars",
		property = "Fernway employees' cars",
		rounds = true,
	},
	{
		address = "T&L Academy",
		jobId = "EmployeesCars",
		property = "T&L Academy employees' cars",
		rounds = true,
	},
	-- Mr. Turner's trucks on show, Ms. Jensen's two tow trucks and two cars in the yard
	{
		address = "Westbridge Commercial Motors",
		jobId = "WorkTruckDetail",
		vehicles = {
			{
				name = "the box truck",
				model = "BoxTruck",
				under = { "Westbridge", "MotorRow", "CommercialMotors", "Vehicles" },
				spots = 140,
			},
			{
				name = "the freezer truck",
				model = "RefrigeratedBoxTruck",
				under = { "Westbridge", "MotorRow", "CommercialMotors", "Vehicles" },
				spots = 140,
			},
			{
				name = "the day cab",
				model = "AcademyDayCab",
				under = { "Westbridge", "MotorRow", "CommercialMotors", "Vehicles" },
				spots = 100,
			},
			{
				name = "the utility truck",
				model = "UtilityTruck",
				under = { "Westbridge", "MotorRow", "CommercialMotors", "Vehicles" },
				spots = 110,
			},
		},
	},
	{
		address = "Motor Row Collision & Recovery",
		jobId = "TowTruckWash",
		vehicles = {
			{
				name = "tow truck 1",
				model = "FlatbedTowTruck",
				near = { 340.8, -623.5 },
				under = { "Westbridge", "MotorRow", "CollisionRecovery", "Vehicles" },
				spots = 110,
			},
			{
				name = "tow truck 2",
				model = "FlatbedTowTruck",
				near = { 353.8, -623.5 },
				under = { "Westbridge", "MotorRow", "CollisionRecovery", "Vehicles" },
				spots = 110,
			},
			{
				name = "the recovered SUV",
				model = "SUV",
				near = { 311.5, -616 },
				under = { "Westbridge", "MotorRow", "CollisionRecovery", "Vehicles" },
				spots = 20,
			},
			{
				name = "the yard's sedan",
				model = "Sedan",
				near = { 293.5, -616 },
				under = { "Westbridge", "MotorRow", "CollisionRecovery", "Vehicles" },
				spots = 20,
			},
		},
	},
	-- Mr. Dawson's three big rigs in the truck parking, whose litter nobody picks up meanwhile: the cabs, and
	-- from Level 18 the trailers as well
	{
		address = "Westbridge Travel Center",
		jobId = "TruckStopWash",
		property = "Westbridge Travel Center rigs",
		vehicles = truckStop(false),
		holds = { "Westbridge Travel Center truck parking" },
	},
	{
		address = "Westbridge Travel Center",
		jobId = "TruckStopWashWhole",
		property = "Westbridge Travel Center rigs",
		vehicles = truckStop(true),
		holds = { "Westbridge Travel Center truck parking" },
	},
	{
		address = "Precision Auto Spa",
		jobId = "ContractDetail",
		property = "Precision Auto Spa contract details",
		fleet = {
			"Economy Motors",
			"Premier Automotive",
			"Westbridge Auto Service",
			"Motor Row Collision & Recovery",
			"Westbridge Commercial Motors",
		},
	},
} :: { Site }

-- (Level 16) Dog Visits: a small place before each of the five dogs' homes, the same for the three who may call. The
-- dogs are only on the screen of the player who's there, so players on different callers' visits don't wait.
for _, address in { "Westbridge Auto Service", "Economy Motors", "Fernway Property Care" } do
	table.insert(WorkSites.LIST, {
		address = address,
		jobId = "DogVisits",
		areas = DogVisits.areas(),
		called = "Willow Crescent and Linden Court",
		property = `Dog visits for {address}`,
	})
end

return WorkSites
