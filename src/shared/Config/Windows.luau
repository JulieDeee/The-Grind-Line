--!strict
-- Window cleaning (Milestone 3): which buildings' windows get cleaned and which panes. Data and
-- pure helpers only, so it can be tested with Lune. JobService finds the panes in the place.
--
-- A window site is a customer's building: a house in Workspace.Maplewood (by its Address
-- attribute), or a building listed in BUILDINGS. Its panes are the glass parts named in PANES that
-- a player on the ground can reach with the pole (the pane's top at most MAX_TOP above the
-- ground) and stand in front of (nothing solid STAND studs out from the glass). Second-floor
-- windows are left out.
-- (Level 11) The pane is the glass part's thinnest way through, however the part is turned, and
-- JobService finds its outdoor side (Windows.outdoor): the side with open sky above its looks out
-- (just past an awning or a canopy counts); where both have it, a level look that goes clearly
-- farther. Maplewood's buildings turn each pane so its back faces out; where the looks can't
-- tell, that rule still holds there (outside Workspace.Westbridge) for a pane thin along its own
-- z. Any other pane it can't tell about is left out (a booth or partition with a ceiling on both
-- sides, a cabinet, glass under a very deep canopy), and so are a vehicle's glass and glass marked
-- NOT_WINDOW, so no window is cleaned from inside. Westbridge's and Motor Row's builders leave
-- their panes unturned, which the back-faces-out rule read the wrong way round (World's Studio
-- check, 2026-12-19).
-- A job cleans up to MAX_SPOTS spots: whole panes, the front ones first (nearest the customer's
-- door or front garden), so a big building gets its front windows done, not a scatter.

local Windows = {}

-- Buildings that aren't houses, by the customer's address: the path under Workspace.
Windows.BUILDINGS = {
	["Maple Market"] = { "MainStreet", "Grocery" },
	["Spoke & Pedal"] = { "MainStreet", "BikeShop" },
	["Threads"] = { "MainStreet", "Clothing" },
	["Hartwell Hardware"] = { "MainStreet", "Hardware" },
	["Community Center"] = { "CommunityCenter" },
	-- (Level 11) Harvest Foods' brick office front (Mrs. Becker): only the office block's glass. The
	-- model keeps its old name, KeystoneFoods (World, 2026-12-19).
	["Harvest Foods"] = { "Westbridge", "CommercePark", "KeystoneFoods", "Shell", "OfficeBlock" },
} :: { [string]: { string } }

-- Glass parts that are windows (not mirrors, door slabs, garage lites or the thin side lights).
Windows.PANES = { Glass = true, TransomGlass = true } :: { [string]: boolean }

-- (Level 11) A builder sets this attribute to true on glass that isn't a window, or on a model or
-- folder holding it: a key cabinet, a door on a stand (Premier Automotive's, Executive
-- Development, 2026-12-19). The window job leaves it all out.
Windows.NOT_WINDOW = "NotWindow"

-- Studs from the ground: a pane's top may be this high (the pole reaches it), its middle at least
-- this low above the ground (not a basement light).
Windows.MAX_TOP = 12
Windows.MIN_MIDDLE = 2
-- (2026-12-24, The Copper Spoon) How high over the player's feet the pole wipes (WorkController),
-- and the slack JobService adds before it refuses a mark. Glass is outdoors work at any height the
-- pole reaches, also when it's a step of a job inside the building.
Windows.POLE = 13
Windows.POLE_SLACK = 2

-- Whether a mark this far over the player's feet can be wiped from the ground, with a pole this much
-- `longer` than the usual (a Place's own).
function Windows.inPole(overFeet: number, longer: number?): boolean
	return overFeet > -Windows.POLE_SLACK and overFeet < Windows.POLE + (longer or 0) + Windows.POLE_SLACK
end

-- Where the player stands to clean a pane: this far out from the glass (tried in order). The far
-- ones reach over a shop's produce stand or bench with the pole (Config/Jobs WindowCleaning
-- `ahead` + `reach` covers up to 5.4 studs out).
Windows.STAND = { 2.5, 3.5, 4.5, 5 }
-- (2026-12-28) The guide's own places: how wide a one it looks for first, and then settles for; and never one
-- more than STEP_UP over the ground BESIDE it, this far to any side (the top of a freezer or a shrub).
Windows.ROOM, Windows.TIGHT = 2.6, 1.6
Windows.BESIDE, Windows.STEP_UP = 3.2, 1.2

-- And straight out from the mark, or this far to either side.
local SIDES = { 0, -1.2, 1.2 }
-- (2026-12-25) The farthest a mark may be from a spot found `aside` (a Place's own), under the pole's 5.4
Windows.ASIDE_REACH = 5.2

-- How far to either side of a mark to look for somewhere to stand, `out` studs from the glass:
-- `aside` too, if the place gives one and the pole still reaches from there.
function Windows.sides(out: number, aside: number?): { number }
	if aside and math.sqrt(aside * aside + out * out) <= Windows.ASIDE_REACH then
		return { SIDES[1], SIDES[2], SIDES[3], -aside, aside }
	end
	return SIDES
end

-- Most spots one job cleans.
Windows.MAX_SPOTS = 90

-- (Wave A, checkpoint 2) A window job's own building, by job id, so a business can have a window
-- job of its own beside its other work. `building` is the path under Workspace; panes whose
-- standing spot falls in `keepOut` are left out; `maxSpots` is how many one job cleans (the whole building's glass
-- at once, not in turns: no other window job shares it). `ground` is the work area it locks: the
-- forecourt its standing spots are on, which that forecourt's leaves and wash share. `aside`: how far
-- to the side of a mark a player may stand for it, where something long is parked at the glass; there
-- the ground is only what a player can stand on, low enough for the pane (JobService standFor).
-- (Level 15) `longer`: its pole reaches this much higher than the usual one, for this job only. `stand`: how
-- far out from the glass a player may stand, instead of STAND, on what a player can stand on; and never in
-- `notOn` (a flower bed): the next place out is tried.
export type Place = {
	building: { string },
	keepOut: { { x0: number, x1: number, z0: number, z1: number } },
	maxSpots: number,
	ground: string,
	aside: number?,
	longer: number?,
	stand: { number }?,
	notOn: { { x0: number, x1: number, z0: number, z1: number } }?,
	-- (Julie, 2026-12-28, the window repair) Glass in this box looks out this way (x, z), whatever's over it: a
	-- marquee hides the sky the way out is told by.
	outside: { { x0: number, x1: number, z0: number, z1: number, face: { number } } }?,
}
Windows.BY_JOB = {
	-- Westbridge Produce ④: the south front's glass and the corner, and the west return (World's
	-- pane check: 8 panes, 161 spots). The door leaves aren't panes. Stood on the forecourt pavers.
	ProduceWindows = {
		building = { "Westbridge", "CommercePark", "Produce" },
		keepOut = {},
		maxSpots = 200,
		ground = "Westbridge Produce",
	},
	-- Junction Freight & Parcel ②: the office's south curtain wall, the drivers' window and
	-- (2026-12-25, Julie: "should actually include all the windows around the left side too") the glass
	-- round the corner, x -226, z -822..-800. That side is stood at on pickup stand C, closed to
	-- vehicles while the job's on (Config/WorkBarriers). Two cargo bikes 2.6 wide stay parked nose out
	-- from that glass: the marks over them are washed from beside them. So are those over the bicycles at
	-- the front's hoops: that pane (x -235.25) and the lift's dark glass (x -255.5) were left out until
	-- then, their first spot being on top of something (Julie: "is missing a window"; QA's check).
	JunctionOfficeWindows = {
		building = { "Westbridge", "CommercePark", "JunctionFreight" },
		keepOut = {},
		aside = 2.4,
		maxSpots = 200,
		ground = "Junction Freight & Parcel forecourt",
	},
	-- (checkpoint 3) Westbridge Travel Center MR④: the store's front windows (World's pane check: 10
	-- panes, 251 spots in reach), stood on the porch and the forecourt; the coolers' glass is inside
	-- and doesn't count.
	TravelCenterWindows = {
		building = { "Westbridge", "MotorRow", "TravelCenter", "Store" },
		keepOut = {},
		maxSpots = 260,
		ground = "Westbridge Travel Center store front",
	},
	-- (Combined jobs, 2026-12-23: the portico wash's second and third steps, worked here, Config/Jobs
	-- `from`)
	-- (decision 8) Westbridge Town Hall: the 3 panes in reach (the rest are above the 12-stud
	-- limit, World's check: 54 spots), stood on the portico and the forecourt. The whole model, as
	-- that check was.
	-- (2026-12-24, Executive Development: out of the step, the hedge stays) The east pane, the front's
	-- easternmost low window (x -107.7..-103.3), can be stood at only in the boxwood bed in front of
	-- it: the bed runs from the wall to z -465.6, and the ramp beyond is out of the pole's reach. Its
	-- standing spot falls in the box, so it never starts dirty or holds marks: the step is 2 panes.
	TownHallWindows = {
		building = { "Westbridge", "Commons", "TownHall" },
		keepOut = { { x0 = -108.5, x1 = -102.5, z0 = -470, z1 = -464.5 } },
		maxSpots = 200,
		ground = "Westbridge Town Hall forecourt", -- the forecourt leaves' and the portico wash's
	},
	-- (Level 15; Julie, 2026-12-27: "all the ground floor windows") Every one of Town Hall's 20, all round the
	-- building, 4.0 wide with their tops at 14.80 (World, 2026-12-27): 12 over the ground's 0 at the sides and
	-- the back, 14.0 over the forecourt. A pole 3 longer reaches them, for this job only. Nobody stands in a
	-- flower bed, nor squeezed in at the end of one: at the west bed's three windows the player stands on the
	-- forecourt, 6 out, and at the two behind the ramp on the ramp, 6 out. (Each bed with its curb, and a stud
	-- of room for the player.)
	TownHallAllWindows = {
		building = { "Westbridge", "Commons", "TownHall" },
		keepOut = {},
		maxSpots = 400,
		ground = "Westbridge Town Hall forecourt",
		longer = 3,
		stand = { 2.5, 3.5, 4.5, 5, 5.5, 6, 6.5 },
		notOn = {
			{ x0 = -186.5, x1 = -158, z0 = -470, z1 = -464.6 }, -- the west bed
			{ x0 = -119.7, x1 = -98.5, z0 = -470, z1 = -464.6 }, -- the east bed, behind the ramp
		},
	},
	-- (decision 8) Precision Auto Spa: its 13 panes in reach (171 spots), the whole model's.
	SpaWindows = {
		building = { "Westbridge", "MotorRow", "AutoSpa" },
		keepOut = {},
		maxSpots = 260,
		ground = "Precision Auto Spa windows",
	},
	-- (Level 12's inside jobs, 2026-12-24: each one's second and third steps, worked here, Config/Jobs
	-- `from`) World's pane checks (docs/gameplay/LEVEL_11_12_JOB_INVENTORY.md): Star Laundry 6 panes,
	-- 104 spots; Brightwater Linen 5 and 119; Lakeside 9 and 128; The Copper Spoon 9 and 128.
	StarLaundryWindows = {
		building = { "Westbridge", "CommercePark", "StarLaundry" },
		keepOut = {},
		maxSpots = 200,
		ground = "Star Laundry windows",
	},
	BrightwaterWindows = {
		building = { "Westbridge", "CommercePark", "BrightwaterLinen" },
		keepOut = {},
		maxSpots = 200,
		ground = "Brightwater Linen windows",
	},
	LakesideWindows = {
		building = { "Westbridge", "CommercePark", "LakesideEventRentals" },
		keepOut = {},
		maxSpots = 200,
		ground = "Lakeside Event Rentals windows",
		-- (Julie, 2026-12-27: "you miss windows. especially lakeside rentals") The big front window left of the
		-- doors, x -283..-269.3, all of it under the marquee: its street side is outside. With it, 10 windows.
		outside = { { x0 = -284, x1 = -268.5, z0 = -728.5, z1 = -726.5, face = { 0, -1 } } },
	},
	CopperSpoonWindows = {
		building = { "Westbridge", "CommercePark", "CopperSpoon" },
		keepOut = {},
		maxSpots = 300,
		ground = "The Copper Spoon windows",
		-- (Julie, 2026-12-28: all six kitchen windows) The six on Commerce Way are 10.2 high with their tops at
		-- 13.2: over the usual 12 from the sidewalk, and only the three stood at on the raised herb strip passed.
		longer = 1,
	},
	-- (Level 13) Motor Row's dealers and the T&L Academy, each its inside job's second and third steps.
	-- World's pane checks (docs/world/LEVEL_11_WORK_AREAS.md): Commercial Motors 6 panes, 185 spots;
	-- Collision & Recovery 5 and 84; Auto Service 5 and 50; Economy Motors 5 and 144. Premier has none
	-- in reach. One small pane at the back of Commercial Motors (12 spots) and of Economy Motors (6)
	-- isn't worth the walk round, so each is left out.
	CommercialMotorsWindows = {
		building = { "Westbridge", "MotorRow", "CommercialMotors" },
		keepOut = { { x0 = 618, x1 = 634, z0 = -756, z1 = -746 } },
		maxSpots = 260,
		ground = "Westbridge Commercial Motors windows",
	},
	CollisionWindows = {
		building = { "Westbridge", "MotorRow", "CollisionRecovery" },
		keepOut = {},
		maxSpots = 200,
		ground = "Motor Row Collision & Recovery windows",
	},
	AutoServiceWindows = {
		building = { "Westbridge", "MotorRow", "AutoService" },
		keepOut = {},
		maxSpots = 200,
		ground = "Westbridge Auto Service windows",
	},
	EconomyWindows = {
		building = { "Westbridge", "MotorRow", "EconomyMotors" },
		keepOut = { { x0 = 320, x1 = 362, z0 = -606, z1 = -597 } },
		maxSpots = 200,
		ground = "Economy Motors windows",
	},
	-- The Academy's front: the entrance's two side panes and the break room's window beyond, stood on
	-- the covered walk. Its north and west faces and the warehouse's staff door aren't in it.
	-- (Level 18) Restaurant Row's four shopfronts (World's builder, tools/westbridge-build/RestaurantRow.luau): the big
	-- panes, the trattoria's three arches, the lights over the doors, and the coffee shop's window on the boulevard. The
	-- awnings and the grill's canopy hide the sky, so which way the glass looks is written here. Stood at on the front
	-- walk, the same ground as its sweep.
	RowWindows = {
		building = { "Westbridge", "RestaurantRow" },
		keepOut = {},
		maxSpots = 420,
		ground = "Restaurant Row front walk",
		outside = {
			{ x0 = 41, x1 = 191, z0 = -907, z1 = -903, face = { 0, -1 } },
			{ x0 = 39, x1 = 41, z0 = -902, z1 = -890, face = { -1, 0 } },
		},
	},
	AcademyWindows = {
		building = { "Westbridge", "CommercePark", "TransportAcademy" },
		keepOut = {
			{ x0 = -715, x1 = -647.2, z0 = -890, z1 = -770 },
			{ x0 = -647.2, x1 = -630, z0 = -830, z1 = -770 },
		},
		maxSpots = 200,
		ground = "T&L Academy front windows",
	},
} :: { [string]: Place }

-- (Julie, 2026-12-28, the job list) Buildings whose front is done whole every time, not in turns with the rest
-- of their glass, by address: `face`, the way the front looks (x, z), if only that side is done; `maxSpots`,
-- how many patches that is. The Community Center's 8 front windows are the usual 90; Maple Market's two shop
-- windows, with the panes over them, 100.
Windows.WHOLE = {
	["Community Center"] = { face = { -1, 0 }, maxSpots = Windows.MAX_SPOTS },
	["Maple Market"] = { maxSpots = 100 },
} :: { [string]: { face: { number }?, maxSpots: number } }

-- (Level 15) The front windows of a whole property's homes (Config/WorkSites `yards`): the ones that look out at
-- the street, at least this wide and high (not the strip of glass over a front door), from the ground. On
-- Willow Crescent a player stands on the porch, whose railing is 5 out (Residential's measures,
-- docs/world/HOME_GROUNDS.md). In Maplewood on the porch or on the lawn before the flower beds, never in one
-- nor closer to it than BED_ROOM.
Windows.YARDS = {
	minWidth = 1.5,
	minHeight = 2,
	maxSpots = 300,
	porch = { 2.5, 2, 3 },
	lawn = { 2.5, 3.5, 4.5, 5, 5.5, 6, 6.5 },
	bedRoom = 0.9,
}
function Windows.forYard(width: number, height: number, facing: number): boolean
	return facing > 0.9 and width >= Windows.YARDS.minWidth and height >= Windows.YARDS.minHeight
end

-- Whether a pane that looks out along (x, z) is one of the building's that are done.
function Windows.faces(address: string, x: number, z: number): boolean
	local whole = Windows.WHOLE[address]
	local face = whole and whole.face
	return not face or face[1] * x + face[2] * z > 0.9
end

-- Which way the glass at (x, z) looks out, where its place says so (`outside`). nil: it's worked out.
function Windows.outsideAt(place: Place?, x: number, z: number): (number?, number?)
	for _, box in place and place.outside or {} do
		if x >= box.x0 and x <= box.x1 and z >= box.z0 and z <= box.z1 then
			return box.face[1], box.face[2]
		end
	end
	return nil, nil
end

-- A window as a player sees one: a shop window and the pane over it, or a bay door's rows of glass, are one,
-- washed from the same place. For each pane, the number of the lowest one in its stack (its own, if it stands
-- alone). `across`: where the pane's middle is along its wall, `wall`: which wall that is.
Windows.STACK_GAP = 1 -- studs between one and the next up
export type Seen = { across: number, width: number, low: number, high: number, wall: string }
function Windows.stacks(panes: { Seen }): { number }
	local order = {}
	for i = 1, #panes do
		order[i] = i
	end
	table.sort(order, function(a, b)
		return if panes[a].low ~= panes[b].low then panes[a].low < panes[b].low else a < b
	end)
	local out: { number } = {}
	for k, i in order do
		out[i] = i
		for j = k - 1, 1, -1 do
			local under = panes[order[j]]
			local pane = panes[i]
			if
				under.wall == pane.wall
				and math.abs(under.across - pane.across) <= 0.5
				and math.abs(under.width - pane.width) <= 1
				and pane.low >= under.high - 0.2
				and pane.low - under.high <= Windows.STACK_GAP
			then
				out[i] = out[order[j]]
				break
			end
		end
	end
	return out
end

-- (Wave A) A window job's building path: its own (BY_JOB), or its customer's address's
-- (BUILDINGS), as before. The second result is the job's own place, if it has one.
function Windows.buildingFor(jobId: string, address: string): ({ string }?, Place?)
	local own = Windows.BY_JOB[jobId]
	if own then
		return own.building, own
	end
	return Windows.BUILDINGS[address], nil
end

-- (Level 15) How much longer than usual the pole is at this place (a BY_JOB key: a job's id, or its step's
-- `from`). 0: the usual pole.
function Windows.longer(place: string?): number
	local own = if place then Windows.BY_JOB[place] else nil
	return own and own.longer or 0
end

-- Whether a standing spot is in one of a place's keep-outs.
function Windows.keptOut(place: Place?, x: number, z: number): boolean
	for _, box in if place then place.keepOut else {} do
		if x >= box.x0 and x <= box.x1 and z >= box.z0 and z <= box.z1 then
			return true
		end
	end
	return false
end

-- (Level 15) Or in one of its beds, where nobody stands.
function Windows.notOn(place: Place?, x: number, z: number): boolean
	for _, box in place and place.notOn or {} do
		if x >= box.x0 and x <= box.x1 and z >= box.z0 and z <= box.z1 then
			return true
		end
	end
	return false
end

-- (Level 11) Finding a pane's outdoor side: the looks start PROBE_OUT studs out from the glass on
-- each side. Three go level, out across the ground, to at most REACH, at the pane's height, and
-- three more at CHEST above the ground (under an awning that hangs right in front of a transom).
-- They stop at anything solid, glass too, so a look can't leave a room through its windows.
-- Along each, every SKY_STEP studs up to SKY_SEARCH out, a look goes up to SKY_UP: open sky if
-- nothing solid is in the way (glass is seen through). A side wins on reach only by REACH_MARGIN.
-- SKY_SEARCH was measured on the place (2026-12-19): 4.5 misses Brightwater's canopy, and at 10.5
-- an Enterprise Center booth saw out through the lobby's glass wall.
Windows.PROBE_OUT = 3
Windows.SKY_UP = 80
Windows.SKY_SEARCH = 7.5
Windows.SKY_STEP = 1.5
Windows.CHEST = 3
Windows.REACH = 60
Windows.REACH_MARGIN = 10

-- A part's axes, 1 to 3 for its X, Y and Z: the thin one through the glass, the one that stands
-- up, and the one across. `sizes` are the part's size along each; `ups` how upright each is
-- (|the axis's Y|, 0 to 1). nil if the thin one isn't level or none stands up. On a tie the
-- thin one is Z first (the house kit's way), then X, then Y.
function Windows.axes(sizes: { number }, ups: { number }): (number?, number?, number?)
	local thin = 3
	for _, i in { 1, 2 } do
		if sizes[i] < sizes[thin] then
			thin = i
		end
	end
	if ups[thin] > 0.44 then
		return nil, nil, nil -- lying down or tilted
	end
	local a, b = (thin % 3) + 1, ((thin + 1) % 3) + 1
	if ups[a] < ups[b] then
		a, b = b, a
	end
	if ups[a] < 0.9 then
		return nil, nil, nil
	end
	return thin, a, b
end

export type Look = { sky: boolean, reach: number }

-- Which side of a pane is outdoors, from the looks out of each: 1 for the first side, -1 for the
-- other, nil if it can't tell. Open sky on one side only decides it. With sky on both, the side
-- that looks clearly farther; with sky on neither, nil, however far either looks (a booth in a
-- long lobby looks far one way and near the other).
function Windows.outdoor(first: Look, other: Look): number?
	if first.sky ~= other.sky then
		return if first.sky then 1 else -1
	end
	if not first.sky then
		return nil
	end
	if first.reach >= other.reach + Windows.REACH_MARGIN then
		return 1
	elseif other.reach >= first.reach + Windows.REACH_MARGIN then
		return -1
	end
	return nil
end

-- The spots on a pane width by height: offsets (across, up) from its middle.
function Windows.cells(width: number, height: number, cellSize: number): { { number } }
	local cols = math.max(1, math.floor(width / cellSize + 0.5))
	local rows = math.max(1, math.floor(height / cellSize + 0.5))
	local cells = {}
	for row = 1, rows do
		for col = 1, cols do
			table.insert(cells, {
				(col - 0.5) / cols * width - width / 2,
				(row - 0.5) / rows * height - height / 2,
			})
		end
	end
	return cells
end

-- Which panes a job cleans: given each pane's spot count and distance from the front, the nearest
-- panes whose spots fit in maxSpots (always at least the nearest one). Returns pane numbers, nearest
-- first.
function Windows.choose(spots: { number }, distances: { number }, maxSpots: number): { number }
	local order = {}
	for i = 1, #spots do
		order[i] = i
	end
	table.sort(order, function(a, b)
		return distances[a] < distances[b]
	end)
	local chosen, total = {}, 0
	for _, i in order do
		if #chosen == 0 or total + spots[i] <= maxSpots then
			table.insert(chosen, i)
			total += spots[i]
		end
	end
	return chosen
end

-- (Julie's Level 11 and 12 playtest, 2026-12-20, section 3: "the same physical target selected
-- repeatedly") A building with more glass than one job cleans: its panes in groups of neighbours,
-- each up to maxSpots, the one at the front first. Jobs there take the groups in turn (JobService),
-- so the same windows aren't the ones cleaned every time. `apart(a, b)`: how far pane a is from
-- pane b. A last group under 60% of the first's spots is left out, so no job is much shorter;
-- with glass for only one job, the one group is today's choice.
function Windows.groups(
	spots: { number },
	distances: { number },
	apart: (a: number, b: number) -> number,
	maxSpots: number
): { { number } }
	local left: { number } = {}
	for i = 1, #spots do
		if spots[i] > 0 then
			table.insert(left, i)
		end
	end
	local groups = {}
	while #left > 0 do
		local anchor = left[1]
		for _, i in left do
			if distances[i] < distances[anchor] then
				anchor = i
			end
		end
		local near = {}
		for k, i in left do
			near[k] = apart(anchor, i)
		end
		local counts = {}
		for k, i in left do
			counts[k] = spots[i]
		end
		local group = {}
		for _, k in Windows.choose(counts, near, maxSpots) do
			table.insert(group, left[k])
		end
		table.insert(groups, group)
		local taken = {}
		for _, i in group do
			taken[i] = true
		end
		local rest = {}
		for _, i in left do
			if not taken[i] then
				table.insert(rest, i)
			end
		end
		left = rest
	end
	local function total(group: { number }): number
		local n = 0
		for _, i in group do
			n += spots[i]
		end
		return n
	end
	local kept = { groups[1] }
	for g = 2, #groups do
		if total(groups[g]) >= 0.6 * total(groups[1]) then
			table.insert(kept, groups[g])
		end
	end
	return if groups[1] then kept else {}
end

return Windows
