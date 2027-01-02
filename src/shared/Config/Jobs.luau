--!strict
-- Job definitions (data only).
--
-- A job is one or more steps, done in order. In each step the server lays a grid of spots over
-- the job site (all of the lawn, or some of the garden beds / driveway) and the player clears them
-- by moving over them with that step's tool. When enough spots of a step are cleared, the rest of
-- that step is tidied up and the next step starts.
--   * Lawn mowing (Day 6): mow the lawn.
--   * Gardening (Day 8): pull the weeds, rake the leaves, plant the flowers, water them.
--   * Car wash (Day 9): the car parked in the driveway is muddy. Scrub the mud off with a soapy
--     sponge, rinse the suds off with the hose, then polish it dry with a cloth.
--   * Dog walking (Milestone 3): pick the dog up at the customer's door, walk it past the route's
--     stops in order, optionally on to two extra stops for a tip, then bring it home (Config/DogWalks).
--   * Group dog walk (Milestone 3): a dog owner calls; pick up their dog and the nearest other dogs
--     (2 dogs at level 4, 3 at level 5, 4 at level 6), walk them together past the route's stops,
--     then bring each one home.
--   * Window cleaning (Milestone 3): the customer's ground-floor windows are dirty. Wash them with a
--     strip washer on a pole (the grime turns to a soapy film), then squeegee them dry
--     (Config/Windows).
--   * Grocery delivery (Milestone 3): pick the customer's order up at the Maple Market counter, carry
--     the bags to their front door and hand them over; quicker deliveries earn a tip
--     (Config/Groceries).
--   * Leaf blowing (Milestone 3): fallen leaves cover the lawn (or a shop's sidewalk, the park path).
--     Blow them into the piles with a leaf blower; the piles are bagged when the job is done
--     (Config/Leaves).
--   * House cleaning (Milestone 3): an upstairs apartment (up the outside stair at the back) is a
--     mess. Pick up the trash, dust the furniture, then vacuum the floor.
--   * Fence painting (Milestone 3): the picket fence along the front of the lot is grey and
--     weathered. Paint it white, picket by picket, with a brush.
--   * Pressure washing (Milestone 3): grime and stains on a driveway and front walk, a shop's
--     sidewalk or a path. Wash them off with a pressure washer.

-- What the spots look like and what clearing them does:
--   Grass = a tuft of tall grass, cut short    Weed = a weed, pulled out
--   Leaves = a pile of leaves, raked away      Plant = a dug hole, a flower goes in
--   Water = a planted flower, watered so it perks up (uses the Plant step's spots)
--   Mud = mud on the car, scrubbed into soap suds
--   Rinse = the suds, hosed off (uses the Mud step's spots)
--   Polish = a wet clean spot, polished till it sparkles (uses the Mud step's spots)
--   Stop = a stop on a dog walk, reached by walking the dog there (one at a time, in order)
--   Grime = dirt on a window pane, washed into a soapy film
--   Squeegee = the soapy film, wiped off the glass (uses the Grime step's spots)
--   Drop = a front door, where the grocery bags are handed over
--   Blow = fallen leaves, blown along the ground into the nearest pile
--   Trash = a piece of trash on an apartment floor (or litter in the park), picked up into the bag
--   Wipe = dust on a tabletop, wiped off with a cloth
--   Dust = dust and crumbs on the floor, vacuumed up
--   Paint = a weathered fence picket (or post), painted white with a brush; (Level 13) or a worn
--     patch of the paint on the ground, rolled fresh
--   Stain = grime on paving, washed off with a pressure washer
local Deliveries = if script then require(script.Parent.Deliveries) else (require :: any)("./Deliveries")
local Levels = if script then require(script.Parent.Levels) else (require :: any)("./Levels")
local Detailing = if script then require(script.Parent.Detailing) else (require :: any)("./Detailing")
local WorkSites = if script then require(script.Parent.WorkSites) else (require :: any)("./WorkSites")
local Calls = if script then require(script.Parent.Calls) else (require :: any)("./Calls")

export type Kind =
	"Grass"
	| "Weed"
	| "Leaves"
	| "Plant"
	| "Water"
	| "Mud"
	| "Rinse"
	| "Polish"
	| "Stop"
	| "Grime"
	| "Squeegee"
	| "Drop"
	| "Blow"
	| "Trash"
	| "Wipe"
	| "Dust"
	| "Paint"
	| "Stain"
	| "Setup" -- (Level 11) a chair or table set down on its mark (event setup)
	-- (Level 12) a piece standing on its mark, folded and stacked away (event tear-down), or a plate
	-- cleared (event serving)
	| "Stack"
	| "Scrub" -- (Level 12) grime scrubbed off a restroom's toilets and sinks
	| "Forklift" -- (Level 14) a pallet set down in its place with a forklift (JobDef `pallets`)
	| "Visit" -- (Level 16) a dog at home let out, its bowls filled, its ball thrown (Config/DogVisits)

-- What the player holds (EquipmentService builds it).
export type Tool =
	"Mower"
	| "Trowel"
	| "Rake"
	| "WateringCan"
	| "Hose"
	| "Sponge"
	| "ScrubSponge" -- (Level 12) the same sponge held low: a restroom's toilets and sinks
	| "Cloth"
	| "Leash"
	| "Washer"
	| "Squeegee"
	| "Bags"
	| "Blower"
	| "TrashBag"
	| "DustCloth"
	| "Vacuum"
	| "Brush"
	-- (Level 13) a paint roller on a long pole, its sleeve loaded with the space's blue or with white
	| "Roller"
	| "WhiteRoller"
	| "GreenRoller" -- (Level 14) the bike lanes' green
	| "PressureWasher"
	| "Broom"
	| "Box"
	| "ShoppingBag"
	| "Hands" -- (Level 11) nothing held: event setup's chairs and tables are carried by hand

export type Step = {
	label: string, -- what to do, shown on the job card: "Mow the lawn"
	kind: Kind,
	tool: Tool,
	cellSize: number, -- studs between spots
	coverage: number, -- fraction of the grid that gets a spot (1 = every cell)
	reach: number, -- a spot is cleared when the tool is this close (studs, across the ground)
	ahead: number, -- the tool is this far in front of the player (mower deck, rake); 0 = the player
	maxPerSecond: number, -- the server refuses spots cleared faster than this
	threshold: number?, -- fraction of this step's spots to clear (default: the job's)
	sameSpotsAs: number?, -- use the spots of an earlier step (water the flowers just planted)
	dries: boolean?, -- (Level 15) windows washed in one go: the soapy film dries clear by itself, with no wipe
	-- (Level 11, combined jobs) Worked at a neighbouring place, not the job's own site: a Config/
	-- Leaves, Floors or Windows BY_JOB key, made into a site of its tool's kind (the leaves' piles
	-- too). (Level 13) Or an older job's id: the place it works at. The job holds every place on its
	-- round, from the ring until it ends (JobService stepAreas).
	from: string?,
	plants: { string }?, -- (Level 13) what a "Plant" step puts in (WorkController), if not any garden flower
	-- Where the spots go: on the site's parts (default), on the car parked at the site (on its
	-- sides and top, at the height they are), on the building's ground-floor window panes, or a dog
	-- walk's stops (`route`: which part; "Delivery" is a grocery order's front door; "Collect" is
	-- a group walk's other dogs, picked up at their doors).
	-- "Yard": fallen leaves over the lawn or a place's area (Config/Leaves), on the ground there.
	-- "Room": the floor of an apartment's living room, a shop or the Community Center lobby
	-- (Config/Floors), not under the furniture or the shelves. "Furniture": the tops
	-- of its dusty furniture.
	-- "Fence": the pickets and posts of the lot's picket fence (src/kit/Fences.luau), one spot each.
	-- "Paving": a house's driveway and front walk, or the leaf blowing places (Config/Leaves).
	-- (Level 11) "Layout": the marks of the site's layout (Config/WorkSites), each step its own.
	-- (Level 12) "Fixture": what shows of a place's toilets and sinks (Config/Floors `fixtures`).
	-- (Level 13) "Painted": the paint on a car park's ground (Config/PaintedGround), each step a coat.
	-- (Level 14) "Boards": the back fence of a Westbridge home (Config/WorkSites `fence`), the side
	-- toward the house. "Pallets": the job's pallets, moved with a forklift, a spot each.
	-- (Level 16) "Visits": what's done at each dog's home (Config/DogVisits), each by a button of its own.
	surface: (
		"Car"
		| "Window"
		| "Route"
		| "Yard"
		| "Room"
		| "Furniture"
		| "Fence"
		| "Paving"
		| "Layout"
		| "Fixture"
		| "Painted"
		| "Boards"
		| "Pallets"
		| "Visits"
	)?,
	route: ("Collect" | "Out" | "Extras" | "Places" | "Back" | "Delivery")?,
	-- (Level 12) A job's own stops for a "Route" step, in order (world studs; y: a floor's height,
	-- else the ground's): event serving's trays, taken from the kitchen to the event. The step is
	-- ridden (JobService.isRidden) and each stop handed over on foot.
	-- `load`: where a parked car's trunk is, for an order loaded into it (`orders`).
	stops: { { name: string, x: number, z: number, y: number?, load: { number }? } }?,
	-- (Level 12, "Yes, add work") A "Route" step's one stop, worked out when the job starts: the
	-- job's own pickup (the empties taken back) or the drop its first step went to (the rest of
	-- the order).
	to: ("Pickup" | "Drop")?,
	-- (Level 12) A "Layout" step of a delivery: this many boxes put away on their marks at the
	-- business it delivered to (Config/Groceries.STORES, by the drop's name), the next ones in
	-- order (a second load takes the marks after the first's).
	putAway: number?,
	-- (Level 12) small grey marks (a box on a shelf, a plate on a table), not chalk crosses
	smallMarks: boolean?,
	inOrder: boolean?, -- only the next spot can be cleared (a walk's stops)
	-- (dog walks from Level 10) the spots are places to stand still at, in any order: the server counts them
	-- (Util/DogOuting), and the guide leads to the nearest left
	stand: boolean?,
	-- (Level 12) A "Route" step of orders carried one at a time: its stops take turns, the counter
	-- then a car, and the job card counts boxes, not stops (Util/JobCard.order).
	-- The box shows in the player's hands only from the counter to the car, on foot, and the cars come
	-- in a new order each time.
	orders: boolean?,
	orderSeconds: number?, -- (`orders`) the full tip's time for each order
	-- The server's extra reach for lag at this step's marks, where its usual 6 studs would take in
	-- the next one along (JobService REACH_SLACK).
	slack: number?,
	moveOnLabel: string?, -- the Next step button's text for this step
	hint: string?, -- what the job card says once the player may move on ("100% earns a bigger tip")
	-- Spots a second the tool works through what it reaches (window strokes, top to bottom), so
	-- walking along a window doesn't wipe it all at once (top first; the blower: nearest first).
	-- Nil: everything in reach at once.
	pace: number?,
	-- Trash: how big the pieces are (1 = as on an apartment floor; outdoors they're a little bigger,
	-- so they can be seen across a lawn).
	itemScale: number?,
	litter: "ToiletPaper"?, -- (Level 12) loose sheets and rolls, not boxes and cans
	-- (Level 14) A "Car" step done on one vehicle of the job's round (Config/WorkSites `vehicles`), by its
	-- place there. Nil: on every car the job has.
	vehicle: number?,
	spots: number?, -- (Level 17) how many places are washed on it, if not Detailing.ROUND_SPOTS
	-- (Level 14) A "Car" step on the detail's own lot's cars, or on those next door (Config/Detailing
	-- NEXT_DOOR `walk`). A detail with all its cars on its own lot has no steps next door.
	lot: ("Own" | "NextDoor")?,
}

export type PackSize = {
	level: number,
	dogs: number,
	pay: number,
	xp: number,
	estimatedSeconds: number,
	skills: { [string]: number }?, -- this walk size's professional skill experience (Config/Skills)
}

export type JobDef = {
	id: string,
	-- (Level 11) The Maplewood job this one works like, e.g. "WindowCleaning" for a commercial
	-- storefront's windows: its sites are found the same way (Config/Windows, Leaves, Floors,
	-- Grounds) and its special rules apply. Its own id keeps its own name, pay, XP and call.
	-- Nil: it is its own kind of job.
	like: string?,
	displayName: string,
	-- (2027-01-01) Its name tells what to do ("Put the Delivery Away"), so the finished card shows it with no person in
	-- front: never "Mr. Ortiz's Put the Delivery Away".
	nameAlone: boolean?,
	-- How customers talk about it (Util/Dialogue): "some {work}", "{done} looked great".
	work: string,
	done: string,
	-- (2026-12-25) What the job card and the pin say on the way instead of `work`, when the job begins
	-- at another place than its own (its first step's `from`): what comes first, "restrooms first".
	startWords: string?,
	order: number, -- where the job comes in the game (1 = the first job), for lists and the dev panel
	unlockLevel: number, -- customers only offer it from this player level on
	-- A starter job: every customer who wants it calls for it from level 1 and 0 stars, before their
	-- own level and stars would let them call about anything else.
	starter: boolean?,
	-- (Wave A, Julie's rule) Built, but its pay and XP await her approval: no call offers it (the
	-- Studio dev panel's RingJob still rings it, to time it). Its pay and XP below are estimates
	-- at Level 11's approved rate until then.
	pending: boolean?,
	-- (Executive Development, 2026-12-23) The bigger version of this job at a later level, on the
	-- same route with added work. Once that one can ring for a player, this one stops ringing for them
	-- (Config/Calls.outgrown): a player is never offered both.
	outgrownBy: string?,
	-- (Level 15) The guide leads through every step of this job from its first moment, its lawns, leaves and
	-- paving too (Util/WorkRoute). Windows, sweeps and litter are led in every job (Julie, 2026-12-28).
	led: boolean?,
	-- (Level 15) Jobs that don't ring again for a player who has finished this one, until their next visit: the
	-- same leaves or windows twice in an evening (CallService offersFor).
	quiets: { string }?,
	-- (Level 15) Older jobs that plant the same beds: the flowers they left there go as this one's work starts.
	replants: { string }?,
	-- (Level 16) A customer doesn't bring it up on their next call: "{last} looked sharp all week" is about a car or a
	-- lawn, not about dogs (Util/Dialogue).
	unsaid: boolean?,
	-- (Level 15) A stop of a whole property (Config/Properties): it never rings by itself.
	stopOf: string?,
	pay: number, -- base pay; a tip comes on top for excellent work (Config/Quality)
	xp: number,
	-- Professional skill experience for finishing it (Config/Skills): skill id -> amount. Separate
	-- from XP; a group dog walk's comes from its walk size (`pack`).
	skills: { [string]: number }?,
	estimatedSeconds: number, -- a realistic time for the work, shown on the call card
	minSeconds: number, -- the job can't finish sooner than this after the work starts (anti-cheat)
	-- Share of each measured step's spots that must be cleared before the player may move on (0–1).
	-- Clearing all of them moves on by itself. See Config/Quality.
	completionThreshold: number,
	requiredItem: string?,
	-- How the tip is worked out: the share of the spots cleared (default), the extra stops done on
	-- a dog walk (Config/DogWalks.quality), or how quickly a delivery got there
	-- (Config/Groceries.quality), or how squarely the pallets went down (Util/ForkliftTasks.quality).
	tipFrom: ("Extras" | "Places" | "Time" | "Neatness")?,
	-- Shown on the pin on the way to the site, instead of the customer (a grocery order is picked
	-- up at the market first).
	pickupName: string?,
	-- (Level 12) Where the work is, when it isn't at the caller's own business (a customer's home):
	-- shown on the call and The Grind Line instead of the customer's place.
	place: string?,
	lasting: boolean?, -- false: nothing stays at the site when the job ends (default true)
	-- A group dog walk: how many dogs from which player level, and the pay, XP and time for each
	-- size (Config/DogWalks.terms). The job's own pay, XP and time are the smallest size's.
	pack: { PackSize }?,
	-- (Milestone 7A) A delivery route: its Config/Deliveries id, and the pay, XP, skills and time
	-- for each number of packages (DogWalks.terms, Skills.awardFor). The job's own are the smallest's.
	cargoRoute: string?,
	routeSizes: { Deliveries.Size }?,
	-- (Julie's playtest, 2026-12-20) Detailing: how many cars from which player level, and the pay,
	-- XP, skills and times for each (Config/Detailing, DogWalks.terms). The job's own are the
	-- smallest size's.
	carSizes: { Detailing.CarSize }?,
	-- (Level 14) Calls offer it only to a player who holds this credential (Config/Training), and only
	-- once they've finished one of the jobs in `after`.
	credential: string?,
	after: { string }?,
	-- (Level 14) Work with a forklift: the building whose forklifts it uses, the pallets it starts with and
	-- what's to do with each (Util/ForkliftTasks). The names are T&L's (Config/Forklifts). The forklift is
	-- kept from the moment the call is accepted; the work starts when the player gets in.
	pallets: {
		building: string,
		load: { { pallet: string, at: string } },
		tasks: { { say: string, pallet: string?, to: string?, stop: string?, forks: string? } },
	}?,
	steps: { Step },
}

-- A delivery route's job (Milestone 7A): one step of doorstep stops, in order; its pay, XP,
-- skills and times are its smallest size's (Config/Deliveries).
local function routeJob(
	id: string,
	t: {
		displayName: string,
		work: string,
		done: string,
		order: number,
		pickupName: string,
		tool: Tool,
		pending: boolean?,
	}
): JobDef
	local route = Deliveries.byId[id]
	assert(route, `Jobs: no delivery route {id}`)
	local first = route.sizes[1]
	return {
		id = id,
		displayName = t.displayName,
		work = t.work,
		done = t.done,
		order = t.order,
		unlockLevel = first.level,
		pending = t.pending,
		pay = first.pay,
		xp = first.xp,
		skills = first.skills,
		estimatedSeconds = first.estimatedSeconds,
		minSeconds = 5,
		completionThreshold = 1,
		tipFrom = "Time",
		lasting = false,
		pickupName = t.pickupName,
		cargoRoute = id,
		routeSizes = route.sizes,
		steps = {
			{
				label = "Deliver to {place}",
				kind = "Drop",
				tool = t.tool,
				surface = "Route",
				route = "Delivery",
				inOrder = true,
				hint = "Get off your bike to hand each one over",
				cellSize = 0,
				coverage = 0,
				reach = 5,
				ahead = 0,
				maxPerSecond = 1,
			},
		},
	}
end

local Jobs: { [string]: JobDef } = {
	Gardening = {
		id = "Gardening",
		displayName = "Garden Cleanup",
		work = "garden work",
		done = "the garden",
		order = 1,
		unlockLevel = 1,
		pay = 50,
		xp = 25,
		skills = { Landscaping = 25, CustomerService = 5 },
		estimatedSeconds = 90,
		minSeconds = 30,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Pull the weeds",
				kind = "Weed",
				tool = "Trowel",
				cellSize = 2,
				coverage = 0.5,
				reach = 2.6,
				ahead = 0,
				maxPerSecond = 6,
			},
			{
				label = "Rake the leaves",
				kind = "Leaves",
				tool = "Rake",
				cellSize = 2,
				coverage = 0.6,
				reach = 2.4,
				ahead = 2.8, -- the rake head, out in front at the end of its handle
				maxPerSecond = 8,
			},
			{
				label = "Plant the flowers",
				kind = "Plant",
				tool = "Trowel",
				cellSize = 2, -- 10 flowers in a 10 by 4 bed, 14 in a 13 by 4 one
				coverage = 1,
				reach = 2.4,
				ahead = 0,
				maxPerSecond = 4,
				threshold = 1,
			},
			{
				label = "Water the flowers",
				kind = "Water",
				tool = "WateringCan",
				cellSize = 2,
				coverage = 1,
				reach = 2.4,
				ahead = 1.6,
				maxPerSecond = 6,
				threshold = 1,
				sameSpotsAs = 3,
			},
		},
	},
	LawnMowing = {
		id = "LawnMowing",
		displayName = "Lawn Mowing",
		work = "lawn mowing",
		done = "the lawn",
		order = 2,
		unlockLevel = 2,
		pay = 75,
		xp = 35,
		skills = { Landscaping = 35, CustomerService = 5 },
		estimatedSeconds = 90,
		minSeconds = 30,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Mow the lawn",
				kind = "Grass",
				tool = "Mower",
				cellSize = 2,
				coverage = 1,
				reach = 1.9,
				ahead = 2.8,
				maxPerSecond = 25,
			},
		},
	},
	-- The park's and the Community Center's bigger grounds (src/kit/Park.luau, CommunityCenter.luau):
	-- the same work as at a house, on two long beds (56 and 52 flowers, against 23 at a house) and
	-- about two and a half house lawns, for Mrs. Foster and Mr. Collins.
	GroundsGardening = {
		id = "GroundsGardening",
		displayName = "Grounds Gardening",
		work = "garden work",
		done = "the flower beds",
		order = 12,
		unlockLevel = 6,
		pay = 175,
		xp = 75,
		skills = { Landscaping = 75, CustomerService = 10 },
		-- (2026-12-15) Was 180 ("3 min" on the call card). Your B2 logs show the two beds take about
		-- 40-50 s of work, so the job ends at its 60 s minimum: "75 s" now.
		estimatedSeconds = 75,
		minSeconds = 25,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Pull the weeds",
				kind = "Weed",
				tool = "Trowel",
				cellSize = 2,
				coverage = 0.5,
				reach = 2.6,
				ahead = 0,
				maxPerSecond = 6,
			},
			{
				label = "Rake the leaves",
				kind = "Leaves",
				tool = "Rake",
				cellSize = 2,
				coverage = 0.6,
				reach = 2.4,
				ahead = 2.8,
				maxPerSecond = 8,
			},
			{
				label = "Plant the flowers",
				kind = "Plant",
				tool = "Trowel",
				cellSize = 2,
				coverage = 1,
				reach = 2.4,
				ahead = 0,
				maxPerSecond = 4,
				threshold = 1,
			},
			{
				label = "Water the flowers",
				kind = "Water",
				tool = "WateringCan",
				cellSize = 2,
				coverage = 1,
				reach = 2.4,
				ahead = 1.6,
				maxPerSecond = 6,
				threshold = 1,
				sameSpotsAs = 3,
			},
		},
	},
	GroundsMowing = {
		id = "GroundsMowing",
		displayName = "Grounds Mowing",
		work = "lawn mowing",
		done = "the lawns",
		order = 13,
		unlockLevel = 7,
		pay = 225,
		xp = 95,
		skills = { Landscaping = 95, CustomerService = 10 },
		estimatedSeconds = 210,
		minSeconds = 70,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Mow the lawn",
				kind = "Grass",
				tool = "Mower",
				cellSize = 2,
				coverage = 1,
				reach = 1.9,
				ahead = 2.8,
				maxPerSecond = 25,
			},
		},
	},
	-- The Community Center's whole garden (2026-12-10): the two long beds out front (as in Grounds
	-- Gardening) and the beds along the front of both wings, in front of their boxwoods: four beds,
	-- about twice the work of Grounds Gardening, for Mr. Collins.
	CenterGardening = {
		id = "CenterGardening",
		displayName = "Full Grounds Gardening",
		work = "garden work",
		done = "all the flower beds",
		order = 14,
		unlockLevel = 9,
		pay = 400,
		xp = 160,
		skills = { Landscaping = 160, CustomerService = 10 },
		-- (2026-12-15) Was 300 ("5 min"). Grounds Gardening's two beds take 40-50 s; these four beds
		-- are 1.85 times the soil plus the walk between the wings: "2 min" now.
		estimatedSeconds = 150,
		minSeconds = 45,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Pull the weeds",
				kind = "Weed",
				tool = "Trowel",
				cellSize = 2,
				coverage = 0.5,
				reach = 2.6,
				ahead = 0,
				maxPerSecond = 6,
			},
			{
				label = "Rake the leaves",
				kind = "Leaves",
				tool = "Rake",
				cellSize = 2,
				coverage = 0.6,
				reach = 2.4,
				ahead = 2.8,
				maxPerSecond = 8,
			},
			{
				label = "Plant the flowers",
				kind = "Plant",
				tool = "Trowel",
				cellSize = 2,
				coverage = 1,
				reach = 2.4,
				ahead = 0,
				maxPerSecond = 4,
				threshold = 1,
			},
			{
				label = "Water the flowers",
				kind = "Water",
				tool = "WateringCan",
				cellSize = 2,
				coverage = 1,
				reach = 2.4,
				ahead = 1.6,
				maxPerSecond = 6,
				threshold = 1,
				sameSpotsAs = 3,
			},
		},
	},
	CarWash = {
		id = "CarWash",
		displayName = "Car Wash",
		work = "car washing",
		done = "the car",
		order = 3,
		unlockLevel = 2,
		pay = 100,
		xp = 45,
		skills = { AutomotiveCare = 45, CustomerService = 5 },
		estimatedSeconds = 120,
		-- 10 s (was 35, changed 2026-12-13 by your decision): a quick, honest wash finished in 12–21 s
		-- in Studio and was then held on "Finishing up…". Still far too slow for a script, which could
		-- otherwise clear the car in a second or two.
		minSeconds = 10,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Scrub off the mud",
				kind = "Mud",
				tool = "Sponge",
				surface = "Car",
				cellSize = 1.8,
				coverage = 0.3,
				reach = 3.2,
				ahead = 0.8,
				maxPerSecond = 6,
			},
			{
				label = "Rinse off the soap",
				kind = "Rinse",
				tool = "Hose",
				surface = "Car",
				sameSpotsAs = 1,
				cellSize = 1.8,
				coverage = 1,
				reach = 3.6,
				ahead = 2.2,
				maxPerSecond = 12,
			},
			{
				label = "Polish it dry",
				kind = "Polish",
				tool = "Cloth",
				surface = "Car",
				sameSpotsAs = 1,
				cellSize = 1.8,
				coverage = 1,
				reach = 3.2,
				ahead = 0.8,
				maxPerSecond = 8,
			},
		},
	},
	DogWalking = {
		id = "DogWalking",
		displayName = "Dog Walking",
		work = "dog walking",
		done = "the walk",
		order = 4,
		unlockLevel = 3,
		pay = 100,
		xp = 45,
		skills = { AnimalCare = 45, CustomerService = 5 },
		estimatedSeconds = 115,
		minSeconds = 45,
		completionThreshold = 1,
		tipFrom = "Extras",
		lasting = false,
		steps = {
			{
				label = "Walk {dog}",
				kind = "Stop",
				tool = "Leash",
				surface = "Route",
				route = "Out",
				inOrder = true,
				cellSize = 0,
				coverage = 0,
				reach = 7,
				ahead = 0,
				maxPerSecond = 1,
			},
			{
				label = "Extra stops for a tip",
				kind = "Stop",
				tool = "Leash",
				surface = "Route",
				route = "Extras",
				inOrder = true,
				threshold = 0,
				moveOnLabel = "Head home  ›",
				hint = "1 extra stop: 10% tip  ·  both: 20%",
				cellSize = 0,
				coverage = 0,
				reach = 7,
				ahead = 0,
				maxPerSecond = 1,
			},
			{
				label = "Bring {dog} home",
				kind = "Stop",
				tool = "Leash",
				surface = "Route",
				route = "Back",
				inOrder = true,
				cellSize = 0,
				coverage = 0,
				reach = 6,
				ahead = 0,
				maxPerSecond = 1,
			},
		},
	},
	GroupDogWalk = {
		id = "GroupDogWalk",
		displayName = "Group Dog Walk",
		work = "group dog walks",
		done = "the group walk",
		order = 11,
		unlockLevel = 4,
		-- The pay, XP and time below are for two dogs; `pack` has them for each size.
		pay = 125,
		xp = 55,
		skills = { AnimalCare = 55, CustomerService = 5 },
		estimatedSeconds = 130,
		minSeconds = 40,
		completionThreshold = 1,
		tipFrom = "Extras",
		lasting = false,
		-- How many dogs by the player's level: 2 at level 4, 3 at level 5, all 4 at level 6.
		pack = {
			{
				level = 4,
				dogs = 2,
				pay = 125,
				xp = 55,
				estimatedSeconds = 130,
				skills = { AnimalCare = 55, CustomerService = 5 },
			},
			{
				level = 5,
				dogs = 3,
				pay = 150,
				xp = 65,
				estimatedSeconds = 150,
				skills = { AnimalCare = 65, CustomerService = 5 },
			},
			{
				level = 6,
				dogs = 4,
				pay = 175,
				xp = 75,
				estimatedSeconds = 190,
				skills = { AnimalCare = 75, CustomerService = 5 },
			},
		},
		steps = {
			{
				label = "Pick up the dogs",
				kind = "Stop",
				tool = "Leash",
				surface = "Route",
				route = "Collect",
				inOrder = true,
				cellSize = 0,
				coverage = 0,
				reach = 7,
				ahead = 0,
				maxPerSecond = 1,
			},
			{
				label = "Walk the dogs",
				kind = "Stop",
				tool = "Leash",
				surface = "Route",
				route = "Out",
				inOrder = true,
				cellSize = 0,
				coverage = 0,
				reach = 7,
				ahead = 0,
				maxPerSecond = 1,
			},
			{
				label = "Extra stops for a tip",
				kind = "Stop",
				tool = "Leash",
				surface = "Route",
				route = "Extras",
				inOrder = true,
				threshold = 0,
				moveOnLabel = "Head home  ›",
				hint = "1 extra stop: 10% tip  ·  both: 20%",
				cellSize = 0,
				coverage = 0,
				reach = 7,
				ahead = 0,
				maxPerSecond = 1,
			},
			{
				label = "Bring the dogs home",
				kind = "Stop",
				tool = "Leash",
				surface = "Route",
				route = "Back",
				inOrder = true,
				cellSize = 0,
				coverage = 0,
				reach = 6,
				ahead = 0,
				maxPerSecond = 1,
			},
		},
	},
	WindowCleaning = {
		id = "WindowCleaning",
		displayName = "Window Cleaning",
		work = "window cleaning",
		done = "the windows",
		order = 5,
		unlockLevel = 4,
		pay = 125,
		xp = 55,
		skills = { Cleaning = 30, PropertyMaintenance = 25, CustomerService = 5 },
		estimatedSeconds = 100,
		minSeconds = 45,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Wash the windows",
				kind = "Grime",
				tool = "Washer",
				surface = "Window",
				cellSize = 1.5,
				coverage = 1,
				reach = 2.4,
				ahead = 3, -- the pole: reaches the glass from up to 5.4 studs out (over a produce stand)
				maxPerSecond = 9,
				pace = 6,
			},
			{
				label = "Squeegee them dry",
				kind = "Squeegee",
				tool = "Squeegee",
				surface = "Window",
				sameSpotsAs = 1,
				cellSize = 1.5,
				coverage = 1,
				reach = 2.4,
				ahead = 3,
				maxPerSecond = 9,
				pace = 6,
			},
		},
	},
	GroceryDelivery = {
		id = "GroceryDelivery",
		displayName = "Grocery Delivery",
		work = "grocery delivery",
		done = "the delivery",
		order = 6,
		-- A starter job (2026-12-09): a quick walk for little pay, from the start.
		unlockLevel = 1,
		starter = true,
		pay = 45,
		xp = 20,
		skills = { Logistics = 20, CustomerService = 10 },
		estimatedSeconds = 60,
		-- Each trip also has its own minimum from the distance (Config/Groceries.minSeconds).
		minSeconds = 5,
		completionThreshold = 1,
		tipFrom = "Time",
		lasting = false,
		pickupName = "Maple Market counter",
		steps = {
			{
				label = "Deliver to {place}",
				kind = "Drop",
				tool = "Bags",
				surface = "Route",
				route = "Delivery",
				inOrder = true,
				hint = "On time earns a tip",
				cellSize = 0,
				coverage = 0,
				reach = 5,
				ahead = 0,
				maxPerSecond = 1,
			},
		},
	},
	LeafBlowing = {
		id = "LeafBlowing",
		displayName = "Leaf Blowing",
		work = "leaf blowing",
		done = "the leaves",
		order = 7,
		unlockLevel = 5,
		pay = 150,
		xp = 65,
		skills = { Landscaping = 65, CustomerService = 5 },
		estimatedSeconds = 90,
		-- The smallest minimum of any place (was the spec's 50 s until 2026-12-11: players cleared
		-- the leaves well before it and sat waiting at "Finishing up…"). Each job's own minimum comes
		-- from its place: 30 s at a house, 10 to 20 s at the shops, the Community Center and the
		-- Park (Config/Leaves; Spoke & Pedal's short sidewalk 10 s since 2026-12-16).
		minSeconds = 10,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Blow the leaves into the piles",
				kind = "Blow",
				tool = "Blower",
				surface = "Yard",
				cellSize = 2,
				coverage = 0.55,
				reach = 2.6, -- the air spreads out from the nozzle
				ahead = 3.4, -- where the air hits the ground, in front of the nozzle
				maxPerSecond = 14,
				pace = 10,
			},
		},
	},
	HouseCleaning = {
		id = "HouseCleaning",
		displayName = "Apartment Cleaning",
		work = "apartment cleaning",
		done = "the cleaning",
		order = 8,
		unlockLevel = 6,
		pay = 175,
		xp = 75,
		skills = { Cleaning = 75, CustomerService = 5 },
		estimatedSeconds = 60,
		minSeconds = 30,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Pick up the trash",
				kind = "Trash",
				tool = "TrashBag",
				surface = "Room",
				cellSize = 2.5,
				coverage = 0.3,
				reach = 2.4,
				ahead = 0,
				maxPerSecond = 3,
				threshold = 1, -- every piece of trash goes in the bag
			},
			{
				label = "Dust the furniture",
				kind = "Wipe",
				tool = "DustCloth",
				surface = "Furniture",
				cellSize = 0.9,
				coverage = 1,
				reach = 1.6,
				ahead = 1.6, -- the cloth, at arm's length over the tabletop (reaches a table's middle)
				maxPerSecond = 8,
				pace = 7,
			},
			{
				label = "Vacuum the floor",
				kind = "Dust",
				tool = "Vacuum",
				surface = "Room",
				cellSize = 1.6,
				coverage = 0.65,
				reach = 1.5,
				ahead = 2.6, -- the floor brush, pushed out in front (past the canister)
				maxPerSecond = 12,
			},
		},
	},
	FencePainting = {
		id = "FencePainting",
		displayName = "Fence Painting",
		work = "fence painting",
		done = "the fence",
		order = 9,
		unlockLevel = 7,
		pay = 200,
		xp = 85,
		skills = { PropertyMaintenance = 85, CustomerService = 5 },
		estimatedSeconds = 60,
		minSeconds = 30,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Paint the fence",
				kind = "Paint",
				tool = "Brush",
				surface = "Fence",
				cellSize = 0.75,
				coverage = 1,
				reach = 1.4,
				ahead = 1.1, -- the brush, at arm's length on the pickets
				maxPerSecond = 6,
				pace = 2.6, -- pickets a second: one coat, top to bottom, board by board
			},
		},
	},
	PressureWashing = {
		id = "PressureWashing",
		displayName = "Pressure Washing",
		work = "pressure washing",
		done = "the paving",
		order = 10,
		unlockLevel = 8,
		pay = 250,
		xp = 100,
		skills = { PropertyMaintenance = 70, Cleaning = 30, CustomerService = 5 },
		estimatedSeconds = 75,
		minSeconds = 45,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Wash off the grime",
				kind = "Stain",
				tool = "PressureWasher",
				surface = "Paving",
				cellSize = 1.6,
				coverage = 0.45,
				reach = 1.6,
				ahead = 3.2, -- where the jet hits the ground
				maxPerSecond = 8,
				pace = 3.2, -- patches a second: the jet works through the grime in front of it
			},
		},
	},
	-- Floor sweeping (2026-12-11, docs/gameplay/STARTER_JOBS_PLAN.md): sweep the dust and dirt off a
	-- shop floor or the Community Center lobby with a push broom. A starter job; the floor is its own
	-- work area (Config/Floors), so the windows and sidewalk outside can be worked at the same time.
	FloorSweeping = {
		id = "FloorSweeping",
		displayName = "Floor Sweeping",
		work = "floor sweeping",
		done = "the floor",
		order = 15,
		unlockLevel = 1,
		starter = true,
		pay = 45,
		xp = 20,
		skills = { Cleaning = 20, CustomerService = 5 },
		estimatedSeconds = 45,
		minSeconds = 20,
		completionThreshold = 0.85,
		lasting = false,
		steps = {
			{
				label = "Sweep the floor",
				kind = "Dust",
				tool = "Broom",
				surface = "Room",
				cellSize = 2.4,
				coverage = 0.4,
				reach = 1.7,
				ahead = 3.2, -- the broom head, pushed out in front
				maxPerSecond = 10,
			},
		},
	},
	-- Shop deliveries (2026-12-11, docs/gameplay/STARTER_JOBS_PLAN.md step 2): like a market order,
	-- picked up at the shop's counter and taken to a house in Maplewood (Config/Groceries.ORDERS).
	-- Starter jobs; up to 3 orders from each shop can be out at once.
	HardwareDelivery = {
		id = "HardwareDelivery",
		displayName = "Hardware Delivery",
		work = "hardware delivery",
		done = "the delivery",
		order = 16,
		unlockLevel = 1,
		starter = true,
		pay = 45,
		xp = 20,
		skills = { Logistics = 20, CustomerService = 10 },
		estimatedSeconds = 60,
		minSeconds = 5, -- each trip has its own minimum from the distance, as groceries do
		completionThreshold = 1,
		tipFrom = "Time",
		lasting = false,
		pickupName = "Hartwell Hardware counter",
		steps = {
			{
				label = "Deliver to {place}",
				kind = "Drop",
				tool = "Box",
				surface = "Route",
				route = "Delivery",
				inOrder = true,
				hint = "On time earns a tip",
				cellSize = 0,
				coverage = 0,
				reach = 5,
				ahead = 0,
				maxPerSecond = 1,
			},
		},
	},
	-- Delivery routes (Milestone 7A, docs/gameplay/MILESTONE_7A_PLAN.md): several orders from one
	-- counter, carried on the bike's cargo and delivered door to door in the best order. Each door is
	-- a stop; the package goes into your hands when you get off the bike, and you hand it over on
	-- foot. Pay, XP and skills by the number of packages (Config/Deliveries); the tip from the time.
	ThreadsRoute = routeJob("ThreadsRoute", {
		displayName = "Threads Route",
		work = "clothing deliveries",
		done = "the deliveries",
		order = 20,
		pickupName = "Threads counter",
		tool = "ShoppingBag",
	}),
	GroceryRoute = routeJob("GroceryRoute", {
		displayName = "Grocery Route",
		work = "grocery deliveries",
		done = "the deliveries",
		order = 21,
		pickupName = "Maple Market counter",
		tool = "Bags",
	}),
	HardwareRoute = routeJob("HardwareRoute", {
		displayName = "Hardware Route",
		work = "hardware deliveries",
		done = "the deliveries",
		order = 22,
		pickupName = "Hartwell Hardware counter",
		tool = "Box",
	}),
	-- From all three Main Street counters (Maple Market first, then Threads and Hartwell on the way),
	-- the whole sequence in the shortest order.
	MixedRoute = routeJob("MixedRoute", {
		displayName = "Main Street Route",
		work = "Main Street's deliveries",
		done = "the deliveries",
		order = 23,
		pickupName = "Maple Market counter",
		tool = "Bags",
	}),
	ThreadsDelivery = {
		id = "ThreadsDelivery",
		displayName = "Threads Delivery",
		work = "clothing delivery",
		done = "the delivery",
		order = 17,
		unlockLevel = 1,
		starter = true,
		pay = 45,
		xp = 20,
		skills = { Logistics = 20, CustomerService = 10 },
		estimatedSeconds = 60,
		minSeconds = 5,
		completionThreshold = 1,
		tipFrom = "Time",
		lasting = false,
		pickupName = "Threads counter",
		steps = {
			{
				label = "Deliver to {place}",
				kind = "Drop",
				tool = "ShoppingBag",
				surface = "Route",
				route = "Delivery",
				inOrder = true,
				hint = "On time earns a tip",
				cellSize = 0,
				coverage = 0,
				reach = 5,
				ahead = 0,
				maxPerSecond = 1,
			},
		},
	},
	-- Grounds cleanup (2026-12-11, docs/gameplay/STARTER_JOBS_PLAN.md step 3): litter over the park's
	-- paths, the playground or the Community Center's front lawn (Config/Grounds), picked up into a
	-- trash bag. A starter job.
	GroundsCleanup = {
		id = "GroundsCleanup",
		displayName = "Grounds Cleanup",
		work = "litter pickup",
		done = "the cleanup",
		order = 18,
		unlockLevel = 1,
		starter = true,
		pay = 50,
		xp = 25,
		skills = { Cleaning = 25, CustomerService = 5 },
		estimatedSeconds = 60,
		-- The smallest minimum of any place (was 25 s until 2026-12-16: players cleared the litter well
		-- before it). Each job's own minimum comes from its place: 10 s at the playground, 15 s on the
		-- park's paths, 18 s at the Community Center (Config/Grounds).
		minSeconds = 10,
		completionThreshold = 0.85,
		lasting = false,
		steps = {
			{
				label = "Pick up the litter",
				kind = "Trash",
				tool = "TrashBag",
				surface = "Yard",
				cellSize = 4,
				coverage = 0.2, -- each place sets its own (Config/Grounds)
				reach = 2.4,
				ahead = 0,
				maxPerSecond = 3,
				itemScale = 1.35, -- easier to see outdoors
			},
		},
	},
	-- House cleaning in a big home (2026-12-11, docs/gameplay/HOUSE_JOBS_PLAN.md part 2): the living
	-- room of 7 Birch Ct or 12 Oak Ln (Colonial.furnish), the same three steps as an apartment's
	-- (Apartment Cleaning, id HouseCleaning) over a bigger room.
	HomeCleaning = {
		id = "HomeCleaning",
		displayName = "House Cleaning",
		work = "house cleaning",
		done = "the cleaning",
		order = 19,
		unlockLevel = 9,
		pay = 300,
		xp = 120,
		skills = { Cleaning = 120, CustomerService = 5 },
		estimatedSeconds = 90,
		minSeconds = 45,
		completionThreshold = 0.85,
		steps = {
			{
				label = "Pick up the trash",
				kind = "Trash",
				tool = "TrashBag",
				surface = "Room",
				cellSize = 2.5,
				coverage = 0.3,
				reach = 2.4,
				ahead = 0,
				maxPerSecond = 3,
				threshold = 1, -- every piece of trash goes in the bag
			},
			{
				label = "Dust the furniture",
				kind = "Wipe",
				tool = "DustCloth",
				surface = "Furniture",
				cellSize = 0.9,
				coverage = 1,
				reach = 1.6,
				ahead = 1.6,
				maxPerSecond = 8,
				pace = 7,
			},
			{
				label = "Vacuum the floor",
				kind = "Dust",
				tool = "Vacuum",
				surface = "Room",
				cellSize = 1.6,
				coverage = 0.65,
				reach = 1.5,
				ahead = 2.6,
				maxPerSecond = 12,
			},
		},
	},
}
-- Levels 11 and 12: Westbridge (docs/gameplay/LEVEL_11_JOB_INVENTORY.md) ----------------------
-- Julie, 2026-12-19 (evening): Level 11 is Maplewood's kinds of work at a larger scale (windows,
-- leaves, sweeping, pressure washing, the car wash, grounds, the Town Hall lawn and its papers);
-- Level 12 has the commercial supplier, catering, event and business delivery jobs. Each job pays a
-- fixed amount and the quality tip, nothing else. Pay and XP are each the job's own number, set
-- separately; both are starting values until the playtest measures them. Every job works with the
-- free Standard tools; Professional tools help as they do in Maplewood (Config/Items). Skill
-- experience follows Maplewood's scale: the job's XP in its main skills, and some Customer Service.

local function copySteps(steps: { Step }): { Step }
	local out = {}
	for i, step in steps do
		out[i] = table.clone(step)
	end
	return out
end

-- A Westbridge job that works like a Maplewood one (`like`): the same steps, its own numbers.
local function commercial(base: string, def: { [string]: any }): JobDef
	local from = Jobs[base]
	local out = table.clone(def) :: any
	out.like = base
	out.unlockLevel = def.unlockLevel or 11
	out.steps = copySteps(from.steps)
	out.completionThreshold = from.completionThreshold
	out.tipFrom = from.tipFrom
	out.lasting = from.lasting
	return out :: JobDef
end

-- A Westbridge delivery: one Standard package from a counter to another counter
-- (Config/Groceries ORDERS `drops`), tipped for being on time, as Hartwell's are. Carried as a
-- box, or as Threads' bag with `bag`. A business delivery is Level 12 work unless it says
-- otherwise (`unlockLevel`).
local function delivery(def: { [string]: any }, bag: boolean?): JobDef
	local from = if bag then Jobs.ThreadsDelivery else Jobs.HardwareDelivery
	local out = table.clone(def) :: any
	out.unlockLevel = def.unlockLevel or 12
	out.steps = copySteps(from.steps)
	out.completionThreshold = from.completionThreshold
	out.tipFrom = from.tipFrom
	out.lasting = from.lasting
	out.minSeconds = from.minSeconds -- each trip's own minimum comes from the distance
	return out :: JobDef
end

-- (Level 12, Julie's "Yes, add work", 2026-12-21; the nine's added work approved 2026-12-22) The
-- rest of a real delivery after the hand-over, with Event Setup's mechanic and serving's own stops:
-- the boxes put away on their marks at the business (`putAway`), a trip back to the pickup with the
-- empties (`tripTo("Pickup", …)`) and the rest of the order to the same drop (`tripTo("Drop", …)`).
local function putAway(label: string, count: number): Step
	return {
		label = label,
		kind = "Setup",
		tool = "Hands",
		surface = "Layout",
		putAway = count,
		smallMarks = true,
		cellSize = 1.8,
		coverage = 1,
		-- (Studio, 2026-12-22) 3, not 2.5: Maple Market's sixth mark is 2.16 from the nearest place
		-- to stand, so 2.5 left a player 0.3 to spare. The pace still sets the time.
		reach = 3,
		ahead = 0,
		pace = 1 / 3, -- a box every 3 seconds
		maxPerSecond = 0.5,
		threshold = 1,
		hint = "Every box in its place",
	}
end
local function tripTo(to: "Pickup" | "Drop", label: string, tool: Tool): Step
	return {
		label = label,
		kind = "Drop",
		tool = tool,
		surface = "Route",
		to = to,
		inOrder = true,
		hint = "Get off your bike to hand it over",
		cellSize = 0,
		coverage = 0,
		reach = 5,
		ahead = 0,
		maxPerSecond = 1,
	}
end
local function addWork(job: JobDef, steps: { Step }): JobDef
	for _, step in steps do
		table.insert(job.steps, step)
	end
	return job
end

-- A. Deliveries and event setup
Jobs.MarketRestock = addWork(
	delivery({
		id = "MarketRestock",
		displayName = "Market Restock",
		work = "a produce delivery",
		done = "the delivery",
		order = 30,
		pay = 315,
		xp = 225, -- (Julie, 2027-01-01: "pay by time yes") timed along the gold trail, 2026-12-30: it was 205 for 135 s
		skills = { Logistics = 125, CustomerService = 10 },
		estimatedSeconds = 150, -- (Maple Market's nine places cap it at 5 + 4 boxes)
		pickupName = "Westbridge Produce's counter",
	}),
	{
		putAway("Put the produce away, behind the counter", 5),
		tripTo("Pickup", "Take the empty crates back to {place}", "Box"),
		tripTo("Drop", "Bring the rest to {place}", "Box"),
		putAway("Put the rest away, behind the counter", 4), -- (Maple Market's nine marks: Executive Development, 2026-12-22)
	}
)
Jobs.DryGoodsRun = addWork(
	delivery({
		id = "DryGoodsRun",
		displayName = "Dry Goods Run",
		work = "a dry goods delivery",
		done = "the delivery",
		order = 31,
		pay = 345, -- (Julie, 2027-01-01: "pay by time yes") timed along the gold trail, 2026-12-30: it was $315 and 225 for 150 s
		xp = 245,
		skills = { Logistics = 140, CustomerService = 10 },
		estimatedSeconds = 165,
		pickupName = "Harvest Foods' counter",
	}),
	{
		-- 5 + 4, Maple Market's nine places (Executive Development, 2026-12-23)
		putAway("Put the dry goods away, behind the counter", 5),
		tripTo("Pickup", "Take the empty cases back to {place}", "Box"),
		tripTo("Drop", "Bring the rest to {place}", "Box"),
		putAway("Put the rest away, behind the counter", 4),
	}
)
Jobs.KitchenSupply = addWork(
	delivery({
		id = "KitchenSupply",
		displayName = "Kitchen Supply Run",
		work = "a kitchen supply run",
		done = "the delivery",
		order = 32,
		-- (measured in Studio, 2026-12-22; the framework, as Julie approved the five)
		-- 55.6 s, at 60 (under 70 s: Executive Development's yes, 2026-12-23)
		pay = 125,
		xp = 110,
		skills = { Logistics = 50, CustomerService = 10 },
		estimatedSeconds = 60,
		pickupName = "Harvest Foods' counter",
	}),
	{
		putAway("Put it away in the store room", 3),
		tripTo("Pickup", "Take the empties back to {place}", "Box"),
		tripTo("Drop", "Bring the rest to {place}", "Box"),
		putAway("Put the rest away", 3),
	}
)
Jobs.CateringDrop = addWork(
	delivery({
		id = "CateringDrop",
		displayName = "Event Catering Drop",
		work = "a catering drop",
		done = "the trays",
		order = 33,
		-- (measured in Studio, 2026-12-22; the framework, as Julie approved the five)
		-- Town Hall's 103 s and the bandstand's 131 s, at 120
		pay = 250,
		xp = 185,
		skills = { CustomerService = 100, Logistics = 10 },
		estimatedSeconds = 120,
		pickupName = "The Copper Spoon's kitchen",
	}),
	{
		putAway("Set the trays out", 3),
		tripTo("Pickup", "Back to {place} for the second load", "Box"),
		tripTo("Drop", "Bring the second load to {place}", "Box"),
		putAway("Set the rest out", 3),
		tripTo("Pickup", "Take the empty trays back to {place}", "Box"),
	}
)
Jobs.HartwellRestock = addWork(
	delivery({
		id = "HartwellRestock",
		displayName = "Hartwell Restock",
		work = "a hardware restock",
		done = "the delivery",
		order = 34,
		-- (measured in Studio, 2026-12-22; the framework, as Julie approved the five)
		-- 116.7 s, at 120
		pay = 250,
		xp = 185,
		skills = { Logistics = 100, CustomerService = 10 },
		estimatedSeconds = 120,
		pickupName = "Sawyer Lumber's checkout",
	}),
	{
		putAway("Put the hardware away, behind the counter", 4),
		tripTo("Pickup", "Take the pallet wrap back to {place}", "Box"),
	}
)
Jobs.GarmentCollection = addWork(
	delivery({
		id = "GarmentCollection",
		displayName = "Garment Collection",
		work = "a garment collection",
		done = "the garments",
		order = 35,
		-- (measured in Studio, 2026-12-22; the framework, as Julie approved the five)
		-- 76.0 s, at 75
		pay = 155,
		xp = 130,
		skills = { Cleaning = 65, CustomerService = 10 },
		estimatedSeconds = 75,
		pickupName = "Threads' counter",
	}, true),
	{
		putAway("Hang the garments on the rail", 4),
		tripTo("Pickup", "Take the clean garments back to {place}", "ShoppingBag"),
	}
)
Jobs.LinenDelivery = addWork(
	delivery({
		id = "LinenDelivery",
		displayName = "Fresh Linen Delivery",
		work = "a linen delivery",
		done = "the linen",
		order = 36,
		-- (measured in Studio, 2026-12-22; the framework, as Julie approved the five)
		-- 55.9 s, at 60 (Julie approved it under 70 s)
		pay = 125,
		xp = 110,
		skills = { Logistics = 50, CustomerService = 10 },
		estimatedSeconds = 60,
		pickupName = "Brightwater Linen's counter",
	}, true),
	{
		putAway("Put the linen away, behind the desk", 4),
		tripTo("Pickup", "Take the soiled linen back to {place}", "ShoppingBag"),
	}
)
Jobs.ShopParcels = addWork(
	delivery({
		id = "ShopParcels",
		displayName = "Shop Parcels",
		work = "a parcel delivery",
		done = "the parcels",
		order = 37,
		pay = 315,
		xp = 225, -- (2026-12-23) the framework's for 150 s with its steps; the $315 stays
		skills = { Logistics = 125, CustomerService = 10 },
		estimatedSeconds = 150,
		pickupName = "Junction Freight's pickup window",
	}),
	{
		putAway("Put the parcels away, behind the counter", 3),
		tripTo("Pickup", "Take the returns back to {place}", "Box"),
		tripTo("Drop", "Bring the rest to {place}", "Box"),
		putAway("Put the rest away, behind the counter", 3),
	}
)
-- (Combined jobs, Executive Development 2026-12-23) Mrs. Bennett's round from Town Hall's reception
-- (Config/Deliveries): the new notices to the Community Center, its papers for the council back to
-- reception, and the T&L Academy's documents. It takes in her Community Notices and Documents: T&L
-- Academy, and keeps its id: it's still Level 11's first call (Config/Calls FIRST_CALL), and the
-- saved counts of it stay its. It was one trip, the Community Center's papers to reception, at
-- $250 and 170 XP for 120 s on a 23 s ride. Measured in Studio (2026-12-23) and priced by the
-- framework (Config/Deliveries).
Jobs.TownHallDocuments = routeJob("TownHallDocuments", {
	displayName = "Town Hall Documents",
	work = "a document round",
	done = "the papers",
	order = 38,
	pickupName = "Town Hall's reception",
	tool = "Box",
})

-- (Julie's directive, 2026-12-20, section 3) Level 11's bicycle deliveries (Config/Groceries
-- ORDERS): one Standard package each (T&L: one a stop, at most 4 units on a bike), from a
-- Westbridge counter to another business's front counter, at World's spots, every ride checked by
-- T&L. Executive Development's ten of her fifteen (2026-12-23); the other five go to Level 12 with
-- their customers. All `pending`: nothing rings until each is measured in Studio and priced by the
-- pay and XP framework (approved 2026-12-20). Until then the seconds are estimates from the
-- distances (the ride at 26 studs a second, plus the two counters), priced by the framework's rule:
-- a single delivery has no factors. Logistics r5(50 × s / 60), as ShopParcels'.
-- (2026-12-23) Measured in Studio (each ride's path at 26 studs a second, plus 5 s; every pickup
-- and hand-over played): 10 to 37 s, all under the framework's 70 s, so all ten stay pending
-- (Executive Development): Produce 36, Kitchen Ingredients 11, Hardware 37, Academy Supplies
-- 12, Economy 33, Premier 30, Office 19, Event Supplies 10, Academy Documents 34, Notices 23.
-- (Combined jobs, Julie's "yes use the plan", 2026-12-23) All ten are gone as single deliveries: eight
-- are packages on rounds (Config/Deliveries), Mr. Hayes's four and Mr. Sawyer's two on Mr. Hayes's
-- Motor Row and West Parcel Rounds (Sawyer's collected at his checkout on the way), Mrs. Bennett's
-- two on her Town Hall Documents; Fresh Produce Order and Kitchen Ingredients are retired, their
-- routes staying with Level 12's Produce Round and Kitchen Supply.

-- 10. Event setup (Ms. Parker): the chairs and tables for an event on the Commons, set down on
-- marks ((Level 12, 2026-12-22) 100 chairs in ten rows, then five banquet tables, each dressed with
-- its cloth), set down on
-- marks on the event lawn, as flowers are planted on a garden job. They stay set out until the
-- next event setup (JobService). No tool: carried by hand. Each piece takes a moment to set
-- down (`pace`), so the time is the setting out, not the walking.
Jobs.EventSetup = {
	id = "EventSetup",
	displayName = "Event Setup",
	work = "an event setup",
	done = "the setup",
	order = 39,
	unlockLevel = 12,
	pay = 500,
	xp = 340,
	skills = { PropertyMaintenance = 200, CustomerService = 10 },
	estimatedSeconds = 240,
	minSeconds = 90,
	completionThreshold = 0.85,
	steps = {
		{
			label = "Set out the chairs",
			kind = "Setup",
			tool = "Hands",
			surface = "Layout",
			cellSize = 2.5,
			coverage = 1,
			reach = 2.5,
			ahead = 0,
			pace = 0.5, -- a chair every 2 seconds
			maxPerSecond = 0.75,
			hint = "Every chair in place earns a bigger tip",
		},
		{
			label = "Set out the tables",
			kind = "Setup",
			tool = "Hands",
			surface = "Layout",
			cellSize = 5,
			coverage = 1,
			reach = 3,
			ahead = 0,
			pace = 0.25, -- a table every 4 seconds
			maxPerSecond = 0.4,
		},
		-- (Level 12, "Yes, add work", 2026-12-22) a cloth on each table
		{
			label = "Dress the tables",
			kind = "Setup",
			tool = "Hands",
			surface = "Layout",
			cellSize = 5,
			coverage = 1,
			reach = 3,
			ahead = 0,
			pace = 1 / 3, -- a cloth every 3 seconds
			maxPerSecond = 0.4,
			hint = "Every table dressed earns a bigger tip",
		},
	},
} :: JobDef

-- (Level 12, Julie's decision 6 and 2026-12-21) Westbridge's rounds and Mrs. Chen's collection route
-- (Config/Deliveries): three packages on the bike's cargo, handed over inside at business counters.
Jobs.ProduceRound = routeJob("ProduceRound", {
	displayName = "Produce Round",
	work = "a produce round",
	done = "the round",
	order = 73,
	pickupName = "Westbridge Produce's counter",
	tool = "Box",
})
Jobs.ParcelRound = routeJob("ParcelRound", {
	displayName = "Parcel Round",
	work = "a parcel round",
	done = "the round",
	order = 74,
	pickupName = "Junction's pickup window",
	tool = "Box",
})
Jobs.LinenRound = routeJob("LinenRound", {
	displayName = "Linen Round",
	work = "a linen round",
	done = "the round",
	order = 75,
	pickupName = "Brightwater Linen's counter",
	tool = "ShoppingBag",
})
Jobs.CollectionRoute = routeJob("CollectionRoute", {
	displayName = "Laundry Collection",
	work = "a laundry collection",
	done = "the collection",
	order = 76,
	pickupName = "Threads counter",
	tool = "ShoppingBag",
})
-- (Combined jobs, Julie's "yes use the plan", 2026-12-23) Mr. Hayes's two Level 11 rounds from
-- Junction's parcel counter (Config/Deliveries): his four bicycle deliveries, and Mr. Sawyer's two
-- collected at Sawyer Lumber's checkout on the way. Each measured in Studio (2026-12-23) and priced
-- by the framework (Config/Deliveries).
Jobs.MotorRowParcelRound = routeJob("MotorRowParcelRound", {
	displayName = "Motor Row Parcel Round",
	work = "a parcel round on Motor Row",
	done = "the round",
	order = 105,
	pickupName = "Junction Freight's parcel counter",
	tool = "Box",
})
Jobs.WestParcelRound = routeJob("WestParcelRound", {
	displayName = "West Parcel Round",
	work = "a parcel round to Town Hall, Lakeside and the Academy",
	done = "the round",
	order = 107,
	pickupName = "Junction Freight's parcel counter",
	tool = "Box",
})

-- (Level 12, Julie's decision 6) Event tear-down (Ms. Parker): after an event on the Commons, every
-- chair and table stands on its mark when the work starts (Event Setup's marks, JobService); each
-- one is folded and stacked away, the chairs first, at Event Setup's pace. The lawn is clear after.
Jobs.EventTearDown = {
	id = "EventTearDown",
	displayName = "Event Tear-Down",
	work = "an event tear-down",
	done = "the tear-down",
	order = 77,
	unlockLevel = 12,
	pay = 220,
	xp = 165,
	skills = { PropertyMaintenance = 90, CustomerService = 10 },
	estimatedSeconds = 105, -- measured in Studio 2026-12-22: 100 s (40 chairs, then 5 tables)
	minSeconds = 45,
	completionThreshold = 0.85,
	lasting = false,
	steps = {
		{
			label = "Fold and stack the chairs",
			kind = "Stack",
			tool = "Hands",
			surface = "Layout",
			cellSize = 2.5,
			coverage = 1,
			reach = 2.5,
			ahead = 0,
			pace = 0.5, -- a chair every 2 seconds
			maxPerSecond = 0.75,
			hint = "Every chair stacked earns a bigger tip",
		},
		{
			label = "Fold and stack the tables",
			kind = "Stack",
			tool = "Hands",
			surface = "Layout",
			cellSize = 5,
			coverage = 1,
			reach = 3,
			ahead = 0,
			pace = 0.25, -- a table every 4 seconds
			maxPerSecond = 0.4,
		},
	},
} :: JobDef

-- (Level 12, Julie 2026-12-21: "serving at an event ... approved") Event serving (Ms. Moretti): the
-- trays from The Copper Spoon's kitchen door to the event on the Commons (its chairs and tables are
-- out while it's on), a plate set at each place on the cocktail tables, then the plates cleared.
-- It holds the event lawn (Config/WorkSites), so it never runs alongside the setup or tear-down.
Jobs.EventServing = {
	id = "EventServing",
	displayName = "Event Serving",
	work = "serving at an event",
	done = "the plates",
	order = 78,
	unlockLevel = 12,
	pay = 190,
	xp = 150,
	skills = { CustomerService = 75, Logistics = 10 },
	estimatedSeconds = 90, -- measured in Studio 2026-12-22: 85 s (the ride 32 s, the plates 53 s)
	minSeconds = 40,
	completionThreshold = 0.85,
	lasting = false,
	pickupName = "The Copper Spoon's kitchen door",
	steps = {
		{
			label = "Take the trays to the event",
			kind = "Drop",
			tool = "Box",
			surface = "Route",
			route = "Out",
			inOrder = true,
			stops = { { name = "the event's serving table", x = 126, z = -594 } },
			hint = "Get off your bike to set the trays down",
			cellSize = 0,
			coverage = 0,
			reach = 5,
			ahead = 0,
			maxPerSecond = 1,
		},
		{
			label = "Set a plate at each place",
			kind = "Setup",
			tool = "Hands",
			surface = "Layout",
			cellSize = 1,
			coverage = 1,
			reach = 2.5,
			ahead = 0,
			pace = 0.75,
			maxPerSecond = 1,
			threshold = 1, -- every place gets its plate (the next step clears them)
		},
		{
			label = "Clear the plates",
			kind = "Stack",
			tool = "Hands",
			surface = "Layout",
			sameSpotsAs = 2,
			cellSize = 1,
			coverage = 1,
			reach = 2.5,
			ahead = 0,
			pace = 0.75,
			maxPerSecond = 1,
			hint = "Every plate cleared earns a bigger tip",
		},
	},
} :: JobDef

-- B. Commercial service jobs: Maplewood's, on commercial sites
Jobs.StorefrontWindows = commercial("WindowCleaning", {
	id = "StorefrontWindows",
	displayName = "Storefront Windows",
	work = "storefront window cleaning",
	done = "the windows",
	order = 40,
	pay = 315,
	xp = 225,
	skills = { Cleaning = 65, PropertyMaintenance = 60, CustomerService = 10 },
	estimatedSeconds = 150,
	minSeconds = 60,
})
Jobs.FrontageLeaves = commercial("LeafBlowing", {
	id = "FrontageLeaves",
	displayName = "Frontage Leaf Clearing",
	work = "leaf clearing",
	done = "the frontage",
	order = 41,
	pay = 65,
	xp = 65,
	skills = { Landscaping = 125, CustomerService = 10 },
	estimatedSeconds = 30, -- measured 2026-12-24 (pay and XP by it)
	minSeconds = 10, -- its place's (Config/Leaves)
})
Jobs.WarehouseSweep = commercial("FloorSweeping", {
	id = "WarehouseSweep",
	displayName = "Warehouse Floor Sweep",
	work = "a floor sweep",
	done = "the sort floor",
	order = 42,
	pay = 250,
	xp = 170,
	skills = { Cleaning = 100, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 45,
})
Jobs.ForecourtWash = commercial("PressureWashing", {
	id = "ForecourtWash",
	displayName = "Forecourt Pressure Wash",
	work = "pressure washing",
	done = "the forecourt",
	order = 43,
	pay = 95,
	xp = 80,
	skills = { PropertyMaintenance = 105, Cleaning = 45, CustomerService = 10 },
	estimatedSeconds = 45, -- measured 2026-12-24 (pay and XP by it)
	minSeconds = 30,
})
-- (Julie's Level 11 and 12 playtest, 2026-12-20, d291fdf) Detailing details several cars, more
-- with each level (Config/Detailing): 2 at Level 11 up to 5, the cap, at Level 14. Five cars take
-- the Exterior Detail's approved 150 s, for its approved $315 and 225 XP; fewer cars pay the
-- framework's rate for their measured time.
local function detailing(def: { [string]: any }): JobDef
	local out = commercial("CarWash", def) :: any
	local sizes = Detailing.sizes(def.id)
	local first = sizes[1]
	out.carSizes = sizes
	out.pay, out.xp, out.skills = first.pay, first.xp, first.skills
	out.estimatedSeconds, out.minSeconds = first.estimatedSeconds, first.minSeconds
	local beside = Detailing.NEXT_DOOR[def.id]
	if beside and beside.walk then
		-- (Level 14) a fence between the two lots: the own cars from soap to polish, then next door's
		local own: { Step } = out.steps
		for i, step in copySteps(own) do
			own[i].lot = "Own"
			step.lot = "NextDoor"
			step.label = `Next door: {string.lower(string.sub(step.label, 1, 1))}{string.sub(step.label, 2)}`
			step.sameSpotsAs = if step.sameSpotsAs then step.sameSpotsAs + 3 else nil
			own[i + 3] = step
		end
	end
	return out :: JobDef
end
-- Mr. Delgado's own: the Spa's customers' cars, in turn.
Jobs.ExteriorDetail = detailing({
	id = "ExteriorDetail",
	displayName = "Exterior Detail",
	work = "an exterior detail",
	done = "the detail",
	order = 44,
})
-- (494d71c: "we need different jobs for automotive care. there are alot of car companies") Each
-- Motor Row business's manager has the cars on their own lot detailed, its own job: the sales lot,
-- the showroom, the cars back from a service, the repaired cars before collection, the
-- commercial vehicles on show. One family in the job-first pick (Config/Calls.FAMILIES), so
-- together they're one job's chance for a player who isn't leaning to Automotive Care.
Jobs.LotDetail = detailing({
	id = "LotDetail",
	displayName = "Lot Detail",
	work = "detailing the lot",
	done = "the lot detail",
	order = 55,
})
Jobs.ShowroomDetail = detailing({
	id = "ShowroomDetail",
	displayName = "Showroom Detail",
	work = "a showroom detail",
	done = "the showroom",
	order = 56,
})
Jobs.ServiceDetail = detailing({
	id = "ServiceDetail",
	displayName = "Service Detail",
	work = "a service detail",
	done = "the service detail",
	order = 57,
})
Jobs.CollectionDetail = detailing({
	id = "CollectionDetail",
	displayName = "Collection Detail",
	work = "a collection detail",
	done = "the collection detail",
	order = 58,
})
Jobs.FleetDetail = detailing({
	id = "FleetDetail",
	displayName = "Fleet Detail",
	work = "a fleet detail",
	done = "the fleet detail",
	order = 59,
})
-- (8d27bf1) Mr. Delgado's contract work: cars at the companies that hired the Spa.
Jobs.ContractDetail = detailing({
	id = "ContractDetail",
	displayName = "Contract Detail",
	work = "a contract detail",
	done = "the detail",
	order = 60,
})

-- C. (Julie, 2026-12-19: Westbridge mustn't feel like a delivery simulator) More service work that
-- reuses Maplewood's mechanics as they are, for the approved customers.
Jobs.YardCleanup = commercial("GroundsCleanup", {
	id = "YardCleanup",
	displayName = "Yard Cleanup",
	work = "a yard cleanup",
	done = "the yard",
	order = 45,
	pay = 250,
	xp = 170,
	skills = { Cleaning = 100, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 30, -- its place's (Config/Grounds)
})
Jobs.TownHallLawn = commercial("GroundsMowing", {
	id = "TownHallLawn",
	displayName = "Town Hall Lawn",
	work = "lawn mowing",
	done = "the lawn",
	order = 46,
	-- (Julie, 2026-12-28) by its measured time, 73 s; it was $440 and 275 for a guess of 210
	pay = 155,
	xp = 115,
	skills = { Landscaping = 175, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 30,
})

-- D. (Wave A, checkpoint 1: Julie 2026-12-19 late, L4; docs/gameplay/WAVE_A_PLAN.md rows 1, 3, 5,
-- 7, 11, 16, 17, 18) Today's Westbridge customers' other work, each in its own area (Config/Floors
-- and Config/Leaves BY_JOB). Approved by Julie on 2026-12-20 at the pay and XP framework's
-- figures (docs/world/APPROVALS_2026-12-20_PAY_XP_CHECKPOINT1.md): each one's time measured in
-- Studio (slot 12h), $125 a minute and 70 XP a minute counting 25 s for the call. Skill
-- experience stays at the numbers it was built with.
Jobs.ProduceRackSweep = commercial("FloorSweeping", {
	id = "ProduceRackSweep",
	displayName = "Warehouse Sweep: Racked Aisles",
	work = "a sweep of the racked aisles",
	done = "the racked aisles",
	order = 47,
	pay = 280,
	xp = 185,
	skills = { Cleaning = 90, CustomerService = 10 },
	estimatedSeconds = 135,
	minSeconds = 40,
})
Jobs.ProduceForecourtWash = commercial("PressureWashing", {
	id = "ProduceForecourtWash",
	displayName = "Produce Forecourt Wash",
	work = "pressure washing the forecourt",
	done = "the forecourt",
	order = 48,
	pay = 125,
	xp = 100,
	skills = { PropertyMaintenance = 175, Cleaning = 75, CustomerService = 10 },
	estimatedSeconds = 60, -- measured 2026-12-24 (pay and XP by it)
	minSeconds = 45,
})
Jobs.HarvestAisleSweep = commercial("FloorSweeping", {
	id = "HarvestAisleSweep",
	displayName = "Warehouse Sweep: Pick Aisles",
	work = "a sweep of the pick aisles",
	done = "the pick aisles",
	order = 49,
	pay = 190,
	xp = 135,
	skills = { Cleaning = 65, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 30,
})
Jobs.HarvestStripLeaves = commercial("LeafBlowing", {
	id = "HarvestStripLeaves",
	displayName = "Side Strip Leaf Clearing",
	work = "leaf clearing on the side strip",
	done = "the side strip",
	order = 50,
	pay = 65,
	xp = 65,
	skills = { Landscaping = 100, CustomerService = 10 },
	estimatedSeconds = 30, -- measured 2026-12-24 (pay and XP by it)
	minSeconds = 10, -- its area's (Config/Leaves BY_JOB)
})
Jobs.SawyerForecourtLeaves = commercial("LeafBlowing", {
	id = "SawyerForecourtLeaves",
	displayName = "Forecourt Leaf Clearing",
	work = "leaf clearing on the forecourt",
	done = "the forecourt",
	order = 51,
	pay = 65,
	xp = 65,
	skills = { Landscaping = 150, CustomerService = 10 },
	estimatedSeconds = 30, -- measured 2026-12-24 (pay and XP by it)
	minSeconds = 12,
})
Jobs.JunctionForecourtLeaves = commercial("LeafBlowing", {
	id = "JunctionForecourtLeaves",
	displayName = "Forecourt Leaf Clearing",
	work = "leaf clearing on the forecourt",
	done = "the forecourt",
	order = 52,
	pay = 155,
	xp = 115,
	skills = { Landscaping = 65, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 6,
})
Jobs.TownHallSweep = commercial("FloorSweeping", {
	id = "TownHallSweep",
	displayName = "Lobby and Hall Sweep",
	work = "floor sweeping in the lobby and hall", -- fits "your {work}" (Mrs. Bennett's lines)
	done = "the lobby and hall",
	order = 53,
	pay = 155,
	xp = 115,
	skills = { Cleaning = 90, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 30,
})
Jobs.TownHallForecourtLeaves = commercial("LeafBlowing", {
	id = "TownHallForecourtLeaves",
	displayName = "Forecourt Leaf Clearing",
	work = "leaf clearing on the forecourt",
	done = "the forecourt",
	order = 54,
	pay = 30,
	xp = 45,
	skills = { Landscaping = 140, CustomerService = 10 },
	estimatedSeconds = 15, -- measured 2026-12-24 (pay and XP by it)
	minSeconds = 10,
})

-- E. (Wave A, checkpoint 2: Julie 2026-12-21, "lets get the next 12 jobs finished for level 11";
-- docs/gameplay/LEVEL_11_12_JOB_INVENTORY.md's WA-CP2 rows) More of today's Westbridge customers'
-- work, each in its own area (Config/Floors, Leaves WASH_BY_JOB, Grounds and Windows BY_JOB).
-- Priced at the pay and XP framework (approved 2026-12-20: $125 and 70 XP a minute, 25 s counted
-- for the call in XP, 10% more XP for each factor) from each one's time in Studio: game time, a
-- steady player from arrival to the reward (Julie's "Yes, add work", 2026-12-20: each job takes the
-- time on its call). Sized to the framework's 70 s to 5 minutes of real work: the washes' and the
-- cleanups' spots are denser than Maplewood's, and the two warehouse sweeps pick up the litter
-- first, the way an apartment cleaning does. Measured 2026-12-22 at full speed, to the nearest 15 s
-- (the framework's rule): the sweeps 104 and 140 s, the lots 77 to 89 s, the washes 72 to 93 s.
-- The two window jobs stay `pending`: all the glass in reach takes 57 s (Produce's upper panes are
-- out of reach) and 26 s (Junction's, without the courier lane's east face), under the
-- framework's 70 s, so they're exceptions for Julie, priced here at their times.
Jobs.ProduceStagingSweep = commercial("FloorSweeping", {
	id = "ProduceStagingSweep",
	displayName = "Warehouse Sweep: Staging and Pickup Hall",
	work = "a sweep of the staging and the pickup hall",
	done = "the staging and the pickup hall",
	order = 61,
	pay = 220,
	xp = 165,
	skills = { Cleaning = 50, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 45,
})
Jobs.ProduceWindows = commercial("WindowCleaning", {
	id = "ProduceWindows",
	displayName = "Warehouse Front Windows",
	work = "window cleaning on the warehouse front",
	done = "the front windows",
	order = 62,
	-- (Julie 2026-12-22: "approve the two short window jobs") all its glass in reach: 56.7 s
	pay = 125,
	xp = 110,
	skills = { Cleaning = 30, PropertyMaintenance = 30, CustomerService = 10 },
	estimatedSeconds = 60,
	minSeconds = 35,
})
Jobs.ProduceLotCleanup = commercial("GroundsCleanup", {
	id = "ProduceLotCleanup",
	displayName = "West Lot Cleanup",
	work = "a cleanup of the west lot",
	done = "the west lot",
	order = 63,
	pay = 155,
	xp = 115,
	skills = { Cleaning = 60, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 30, -- its place's (Config/Grounds)
})
Jobs.HarvestCrossAisleSweep = commercial("FloorSweeping", {
	id = "HarvestCrossAisleSweep",
	displayName = "Warehouse Sweep: Cross Aisle and Front Office",
	work = "a sweep of the cross aisle and the front office",
	done = "the cross aisle and the front office",
	order = 64,
	pay = 280,
	xp = 205,
	skills = { Cleaning = 60, CustomerService = 10 },
	estimatedSeconds = 135,
	minSeconds = 50,
})
Jobs.HarvestServiceWash = commercial("PressureWashing", {
	id = "HarvestServiceWash",
	displayName = "Service Strip Wash",
	work = "pressure washing the service strip",
	done = "the service strip",
	order = 65,
	pay = 155,
	xp = 115,
	skills = { PropertyMaintenance = 65, Cleaning = 30, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 45,
})
Jobs.HarvestLotCleanup = commercial("GroundsCleanup", {
	id = "HarvestLotCleanup",
	displayName = "West Lot Cleanup",
	work = "a cleanup of the west lot",
	done = "the west lot",
	order = 66,
	pay = 155,
	xp = 115,
	skills = { Cleaning = 60, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 30, -- its place's (Config/Grounds)
})
Jobs.SawyerCarParkWashNorth = commercial("PressureWashing", {
	id = "SawyerCarParkWashNorth",
	displayName = "Car Park Wash: North Half",
	work = "pressure washing the car park's north half",
	done = "the north half of the car park",
	order = 67,
	pay = 155,
	xp = 115,
	skills = { PropertyMaintenance = 65, Cleaning = 30, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 45,
})
Jobs.SawyerCarParkWashSouth = commercial("PressureWashing", {
	id = "SawyerCarParkWashSouth",
	displayName = "Car Park Wash: South Half",
	work = "pressure washing the car park's south half",
	done = "the south half of the car park",
	order = 68,
	pay = 155,
	xp = 115,
	skills = { PropertyMaintenance = 65, Cleaning = 30, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 45,
})
Jobs.SawyerCarParkCleanup = commercial("GroundsCleanup", {
	id = "SawyerCarParkCleanup",
	displayName = "Car Park Cleanup",
	work = "a cleanup of the car park",
	done = "the car park",
	order = 69,
	pay = 190,
	xp = 135,
	skills = { Cleaning = 60, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 30, -- its place's (Config/Grounds)
})
Jobs.SawyerStaffLotCleanup = commercial("GroundsCleanup", {
	id = "SawyerStaffLotCleanup",
	displayName = "Yard and Staff Lot Cleanup",
	work = "a cleanup of the outdoor yard and the staff lot",
	done = "the yard and the staff lot",
	order = 70,
	pay = 190,
	xp = 135,
	skills = { Cleaning = 60, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 30, -- its place's (Config/Grounds)
})
Jobs.JunctionOfficeWindows = commercial("WindowCleaning", {
	id = "JunctionOfficeWindows",
	displayName = "Office Windows",
	work = "window cleaning on the office front",
	done = "the office windows",
	order = 71,
	-- (Julie, 2026-12-25: "should actually include all the windows around the left side too to
	-- increase the time and pay") all 14 panes. It was $65 for the 26.3 s of those outside the courier
	-- lane, then $155 and 130 at 75 s. (Julie, 2026-12-29: "approved") $190 and 150: with the pin on
	-- each window it's 80, 87, 90 and 95 s. JunctionInside washes the same panes; its pay stays.
	pay = 190,
	xp = 150,
	skills = { Cleaning = 40, PropertyMaintenance = 35, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 35,
})
Jobs.TownHallPorticoWash = commercial("PressureWashing", {
	id = "TownHallPorticoWash",
	displayName = "Portico and Forecourt Wash",
	work = "pressure washing the portico and forecourt",
	done = "the portico and forecourt",
	order = 72,
	-- (Wave A, checkpoint 2) measured in Studio and priced by the framework: $190, 135 XP at 90 s
	-- (Combined jobs) with Town Hall's front panes as its second and third steps (H), on the same
	-- forecourt lock: 2 panes since 2026-12-24 (Config/Windows). Measured whole in Studio
	-- (2026-12-24), on foot with no hop: 73.6, 74.0, 81.1, 82.3 and 85.2 s, at 75 (+10% XP); priced by
	-- the framework. (The 128.9 s of 2026-12-23 had the driver held at the ramp's rail.)
	pay = 155,
	xp = 130,
	skills = { PropertyMaintenance = 45, Cleaning = 20, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 35,
})
-- The two warehouse sweeps: the packing litter first (an apartment cleaning's step, its pieces on
-- the warehouse floor), then the sweep.
for _, id in { "ProduceStagingSweep", "HarvestCrossAisleSweep" } do
	local litter = table.clone(Jobs.HouseCleaning.steps[1])
	litter.label = "Pick up the packing litter"
	litter.coverage = 0.5
	table.insert(Jobs[id].steps, 1, litter)
end
-- Denser grime than a driveway's (0.45): the service strip round the bins is washed all over, its
-- grime 1.4 apart, not 1.6 (every spot of the strip at 1.6 took 66 s, and there's no more ground
-- outside the dock lanes);
-- the car park's halves (the stalls and the aisle) sized in Studio to the framework's 70 s and more
-- (at 0.6 they took 59 and 67 s; the north half has fewer open spots).
Jobs.HarvestServiceWash.steps[1].coverage = 1
Jobs.HarvestServiceWash.steps[1].cellSize = 1.4
Jobs.SawyerCarParkWashNorth.steps[1].coverage = 0.8
Jobs.SawyerCarParkWashSouth.steps[1].coverage = 0.7
-- The lots' litter 3 apart, not 4: a lot is a few minutes' work, not a front yard's one.
for _, id in { "ProduceLotCleanup", "HarvestLotCleanup", "SawyerCarParkCleanup" } do
	Jobs[id].steps[1].cellSize = 3
end
Jobs.SawyerStaffLotCleanup.steps[1].cellSize = 2.5 -- the yard stock and the cars leave few open spots
-- (2026-12-24, timed again round the customers' cars) Each piece is picked up by hand, about one a
-- second: cleared at walking speed the lot took 30 s, not its 75.
Jobs.ProduceLotCleanup.steps[1].pace = 1.05

-- F. (Wave A, checkpoint 3, and the rest of Level 11's ready jobs: Julie 2026-12-23, "i want to
-- finish all level 11 jobs today marking level 11 completed") Mr. Dawson's Travel Center and Mr.
-- Delgado's Spa (Executive Development's areas from the builders, MOTOR_ROW_LEVEL11_JOB_AUDIT.md,
-- c4a7960), Mr. Sawyer's store and warehouse sweep (Julie's decision 3 shortened the counter), and
-- decision 8's two window jobs, Town Hall's and the Spa's. Each in its own area and lock (Config/
-- Floors, Leaves, Windows BY_JOB and Config/WorkSites). `pending`, at estimates, until each is
-- measured in Studio and priced by the pay and XP framework (approved 2026-12-20).
Jobs.TravelCenterShopSweep = commercial("FloorSweeping", {
	id = "TravelCenterShopSweep",
	displayName = "Store and Lounge Sweep",
	work = "a sweep of the store and the drivers' lounge",
	done = "the store and the lounge",
	order = 79,
	-- (2026-12-23) Measured in Studio at 60 fps: the last of the dust swept at 62.8 s with the drivers' lounge
	-- added (the shop alone, under 45 s). Under the framework's 70 s, so it stayed
	-- pending (Executive Development)
	-- (Combined jobs) with #23 B, the drivers' walk's leaves (27.8 s alone), as its second step (H):
	-- measured whole in Studio (2026-12-23, 60 fps): 77.1 s, at 75 (two steps: +10% XP); priced by
	-- the framework
	pay = 155,
	xp = 130,
	skills = { Cleaning = 45, Landscaping = 20, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 30,
})
Jobs.TravelCenterWindows = commercial("WindowCleaning", {
	id = "TravelCenterWindows",
	displayName = "Store Front Windows",
	work = "window cleaning on the store front",
	done = "the store windows",
	order = 80,
	-- (2026-12-23) measured in Studio at 60 fps: both steps done at 119.7 s, at 120 (its two steps:
	-- +10% XP); priced by the framework
	pay = 250,
	xp = 185,
	skills = { Cleaning = 50, PropertyMaintenance = 50, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 50,
})
Jobs.TravelCenterLawn = commercial("GroundsMowing", {
	id = "TravelCenterLawn",
	displayName = "Corner Lawn Mowing",
	work = "mowing the corner lawn",
	startWords = "leaves first, then mowing",
	done = "the corner lawn",
	order = 81,
	-- (2026-12-23) measured in Studio at 59 fps: 72.7 s, at 75; priced by the framework ($155, 115 XP)
	-- (Combined jobs) with #23 A, the pines' corner leaves (28.2 s alone, the same four boxes and
	-- lock), as its first step (H): measured whole in Studio (2026-12-23, 60 fps) at 113.6 s, at
	-- 120 (two steps: +10% XP); priced by the framework
	pay = 250,
	xp = 185,
	skills = { Landscaping = 100, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 40,
})
-- (Combined jobs, Executive Development 2026-12-23; Julie, "yes use the plan") #23 A, #23 B, #26 and
-- #27 are steps of #22, #21, the Spa's windows and #25 B now (H, below); their places stay in
-- Config/Leaves and Floors BY_JOB.
-- Measured alone in Studio (2026-12-23, 60 fps): the pines' corner leaves 28.2 s, the drivers' walk
-- 27.8 s, the detailing bays' sweep 30 s and the birch bed 5.9 s, all under the framework's 70 s.
Jobs.SawyerStoreSweep = commercial("FloorSweeping", {
	id = "SawyerStoreSweep",
	displayName = "Store and Warehouse Sweep",
	work = "a sweep of the store and the warehouse",
	done = "the store and warehouse sweep",
	order = 86,
	-- (2026-12-23) measured in Studio at 57 fps: 76.7 s, at 75; priced by the framework
	pay = 155,
	xp = 115,
	skills = { Cleaning = 65, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 30,
})
-- (Combined jobs) Town Hall's 3 front panes (decision 8; 22.8 s measured alone, the east pane from
-- the planting bed by the ramp) are the portico wash's second and third steps now (H, below); the
-- place stays in Config/Windows BY_JOB.
Jobs.SpaWindows = commercial("WindowCleaning", {
	id = "SpaWindows",
	displayName = "Spa Windows",
	work = "window cleaning at the Spa",
	done = "the Spa's glass",
	order = 88,
	-- decision 8: the 13 panes in reach
	-- (2026-12-23) measured in Studio at 58 fps: both steps done at 80.1 s, at 75 (its two steps:
	-- +10% XP); priced by the framework ($155, 130 XP)
	-- (Combined jobs) with #26, the detailing bays' sweep (30 s alone), as its third step (H).
	-- Measured whole in Studio (2026-12-23, 60 fps): 111.7 s with the walk into the bays (100 studs
	-- on the path, by the staff room's side door), at 105 (+10% XP); priced by the framework
	pay = 220,
	xp = 165,
	skills = { Cleaning = 65, PropertyMaintenance = 25, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 45,
})

-- G. (The last 14 of Level 11: Julie 2026-12-23, "i want to finish all level 11 jobs today marking
-- level 11 completed"; the Spa's two released: "you can release the 2 jobs being held up for the
-- autospa, if a wash takes more than 5 min dont split in two build it and move to level 12 or 13
-- job") The jobs on ground vehicles use: Commerce Park's dock aprons, Junction's truck well, rear
-- lane and truck court, the Travel Center's diesel lanes and truck parking, and the Spa's pay lanes
-- and vacuum bays. Each closes its area while it's worked (Config/WorkBarriers: T&L's boxes, checked
-- against the roads, walks and drop points), its work 3 studs inside the box, inside the tape.
-- Each measured in Studio (2026-12-23, 78.6 to 135.9 s; the truck wells as the floor and the ramp)
-- and priced by the pay and XP framework (approved 2026-12-20).
Jobs.ProduceApronWashNorth = commercial("PressureWashing", {
	id = "ProduceApronWashNorth",
	displayName = "Dock Apron Wash: North Half",
	work = "pressure washing the dock apron's north half",
	done = "the north half of the dock apron",
	order = 89,
	-- (2026-12-23) measured in Studio at 60 fps: 102.4 s, at 105; priced by the framework
	pay = 220,
	xp = 150,
	skills = { PropertyMaintenance = 60, Cleaning = 30, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 45,
})
Jobs.ProduceApronWashSouth = commercial("PressureWashing", {
	id = "ProduceApronWashSouth",
	displayName = "Dock Apron Wash: South Half",
	work = "pressure washing the dock apron's south half",
	done = "the south half of the dock apron",
	order = 90,
	-- (2026-12-23) measured in Studio at 60 fps: 100.3 s, at 105; priced by the framework
	pay = 220,
	xp = 150,
	skills = { PropertyMaintenance = 60, Cleaning = 30, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 45,
})
Jobs.HarvestApronWashNorth = commercial("PressureWashing", {
	id = "HarvestApronWashNorth",
	displayName = "Dock Apron Wash: North Half",
	work = "pressure washing the dock apron's north half",
	done = "the north half of the dock apron",
	order = 91,
	-- (2026-12-23) measured in Studio at 60 fps: 101.1 s, at 105; priced by the framework
	pay = 220,
	xp = 150,
	skills = { PropertyMaintenance = 60, Cleaning = 30, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 45,
})
Jobs.HarvestApronWashSouth = commercial("PressureWashing", {
	id = "HarvestApronWashSouth",
	displayName = "Dock Apron Wash: South Half",
	work = "pressure washing the dock apron's south half",
	done = "the south half of the dock apron",
	order = 92,
	-- (2026-12-23) measured in Studio at 60 fps: 101.1 s, at 105; priced by the framework
	pay = 220,
	xp = 150,
	skills = { PropertyMaintenance = 60, Cleaning = 30, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 45,
})
Jobs.SawyerApronWash = commercial("PressureWashing", {
	id = "SawyerApronWash",
	displayName = "Dock Apron Wash",
	work = "pressure washing the dock apron",
	done = "the dock apron",
	order = 93,
	-- (2026-12-23) measured in Studio at 60 fps: 78.6 s, at 75; priced by the framework
	pay = 155,
	xp = 115,
	skills = { PropertyMaintenance = 45, Cleaning = 20, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 45,
})
Jobs.JunctionApronWash = commercial("PressureWashing", {
	id = "JunctionApronWash",
	displayName = "Truck Well Wash",
	work = "pressure washing the truck well",
	done = "the truck well",
	order = 94,
	-- (2026-12-23) measured in Studio at 60 fps: 135.9 s, at 135; priced by the framework
	pay = 280,
	xp = 185,
	skills = { PropertyMaintenance = 80, Cleaning = 35, CustomerService = 10 },
	estimatedSeconds = 135,
	minSeconds = 75,
})
Jobs.JunctionRearLaneCleanup = commercial("GroundsCleanup", {
	id = "JunctionRearLaneCleanup",
	displayName = "Rear Lane Cleanup",
	work = "a cleanup of the rear lane",
	done = "the rear lane",
	order = 95,
	-- (2026-12-23) measured in Studio at 60 fps: 98.8 s, at 105; priced by the framework
	pay = 220,
	xp = 150,
	skills = { Cleaning = 90, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 30, -- its place's (Config/Grounds),
})
Jobs.JunctionTruckCourtCleanup = commercial("GroundsCleanup", {
	id = "JunctionTruckCourtCleanup",
	displayName = "Truck Court Cleanup",
	work = "a cleanup of the truck court",
	done = "the truck court",
	order = 96,
	-- (2026-12-23) measured in Studio at 60 fps: 115.5 s, at 120; priced by the framework
	pay = 250,
	xp = 170,
	skills = { Cleaning = 100, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 30, -- its place's (Config/Grounds),
})
Jobs.DieselLaneWashD1 = commercial("PressureWashing", {
	id = "DieselLaneWashD1",
	displayName = "Diesel Lane Wash: Lane D1",
	work = "pressure washing diesel lane D1",
	done = "diesel lane D1",
	order = 97,
	-- (2026-12-23) measured in Studio at 60 fps: 107.8 s, at 105; priced by the framework
	pay = 220,
	xp = 150,
	skills = { PropertyMaintenance = 65, Cleaning = 25, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 45,
})
Jobs.DieselLaneWashD2 = commercial("PressureWashing", {
	id = "DieselLaneWashD2",
	displayName = "Diesel Lane Wash: Lane D2",
	work = "pressure washing diesel lane D2",
	done = "diesel lane D2",
	order = 98,
	-- (2026-12-23) measured in Studio at 60 fps: 107.9 s, at 105; priced by the framework
	pay = 220,
	xp = 150,
	skills = { PropertyMaintenance = 65, Cleaning = 25, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 45,
})
Jobs.TruckParkingCleanupA = commercial("GroundsCleanup", {
	id = "TruckParkingCleanupA",
	displayName = "Truck Parking Cleanup: West Half",
	work = "a cleanup of the truck parking's west half",
	done = "the west half of the truck parking",
	order = 99,
	-- (2026-12-23) measured in Studio at 60 fps: 118.6 s, at 120; priced by the framework
	pay = 250,
	xp = 170,
	skills = { Cleaning = 100, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 30, -- its place's (Config/Grounds),
})
Jobs.TruckParkingCleanupB = commercial("GroundsCleanup", {
	id = "TruckParkingCleanupB",
	displayName = "Truck Parking Cleanup: East Half",
	work = "a cleanup of the truck parking's east half",
	done = "the east half of the truck parking",
	order = 100,
	-- (2026-12-23) measured in Studio at 60 fps: 93.3 s, at 90; priced by the framework
	pay = 190,
	xp = 135,
	skills = { Cleaning = 75, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 30, -- its place's (Config/Grounds),
})
Jobs.SpaPayLaneWash = commercial("PressureWashing", {
	id = "SpaPayLaneWash",
	displayName = "Pay Lanes Wash",
	work = "pressure washing the pay lanes",
	done = "the pay-lane paving",
	order = 101,
	-- (2026-12-23) measured in Studio at 60 fps: 97.1 s, at 90; priced by the framework
	pay = 190,
	xp = 135,
	skills = { PropertyMaintenance = 50, Cleaning = 25, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 45,
})
Jobs.SpaVacuumBayWash = commercial("PressureWashing", {
	id = "SpaVacuumBayWash",
	displayName = "Vacuum Bays Wash",
	work = "pressure washing the vacuum bays",
	startWords = "leaves first, then washing",
	done = "the vacuum-bay paving",
	order = 102,
	-- (Combined jobs) with #27, the birch bed's leaves (5.9 s alone, just north of the tape), as its
	-- first step (H). A second car parks at the vacuums now, over about 80 of the marks: measured whole
	-- again in Studio (2026-12-25, 60 fps) at 93, 90 and 87 s (114 before), at 90 (+10% XP); priced by
	-- the framework (Julie, 2026-12-25: "yes to lowering the vacuum bays")
	pay = 190,
	xp = 150,
	skills = { PropertyMaintenance = 50, Cleaning = 15, Landscaping = 10, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 40,
})
-- The washes' grime: the dock aprons, the diesel lanes and the pay lanes washed all over at 1.4
-- apart, as Harvest's service strip (inside the tape they're narrow: a lane is 8 wide between the
-- dots); the vacuum bays at 1.2, round the parked car and the pads. The truck well at the car
-- park halves' 0.8. All measured in Studio between the 70 s floor and 5 minutes (2026-12-23).
local ALL_OVER = {
	"ProduceApronWashNorth",
	"ProduceApronWashSouth",
	"HarvestApronWashNorth",
	"HarvestApronWashSouth",
	"SawyerApronWash",
	"DieselLaneWashD1",
	"DieselLaneWashD2",
	"SpaPayLaneWash",
}
for _, id in ALL_OVER do
	Jobs[id].steps[1].coverage = 1
	Jobs[id].steps[1].cellSize = 1.4
end
Jobs.SpaVacuumBayWash.steps[1].coverage = 1
Jobs.SpaVacuumBayWash.steps[1].cellSize = 1.2
Jobs.JunctionApronWash.steps[1].coverage = 0.8
-- The cleanups' litter 3 apart, as the lots'.
local LANE_LITTER =
	{ "JunctionRearLaneCleanup", "JunctionTruckCourtCleanup", "TruckParkingCleanupA", "TruckParkingCleanupB" }
for _, id in LANE_LITTER do
	Jobs[id].steps[1].cellSize = 3
end

-- H. (Combined jobs: Executive Development 2026-12-23, "combine them, not price them short"; Julie,
-- "yes use the plan") Five short jobs are a step of a neighbouring job of the same customer now,
-- each worked at its own place (Step `from`: its Config/Leaves, Floors or Windows BY_JOB area,
-- piles and panes). Each measured whole in Studio (2026-12-23) and priced by the framework.
local function addSteps(host: string, base: string, place: string, label: string, first: boolean?)
	local steps = Jobs[host].steps
	local added = copySteps(Jobs[base].steps)
	added[1].label = label
	for _, step in added do
		step.from = place
	end
	-- an earlier step's spots (`sameSpotsAs`) keep pointing at the same step
	local before: { Step }, after: { Step } = steps, added
	if first then
		before, after = added, steps
	end
	for _, step in after do
		local same = step.sameSpotsAs
		if same then
			step.sameSpotsAs = same + #before
		end
	end
	Jobs[host].steps = table.move(after, 1, #after, #before + 1, table.move(before, 1, #before, 1, {}))
end
-- #22 with #23 A: the pines' corner leaves blown first (the same four boxes), then the lawn mowed
addSteps(
	"TravelCenterLawn",
	"LeafBlowing",
	"TravelCenterCornerLeaves",
	"Blow the leaves into the piles",
	true
)
-- #21 with #23 B: then out of the drivers' door, onto the drivers' walk and the kerb strip
addSteps(
	"TravelCenterShopSweep",
	"LeafBlowing",
	"TravelCenterWalkLeaves",
	"Blow the drivers' walk's leaves into the piles"
)
-- #25 B with #27: the birch bed's leaves first (north of the bays, outside the tape), then the wash
addSteps(
	"SpaVacuumBayWash",
	"LeafBlowing",
	"SpaBirchLeaves",
	"Blow the birch bed's leaves into the piles",
	true
)
-- The Spa's windows with #26: then in through the reception to sweep the detailing bays
addSteps("SpaWindows", "FloorSweeping", "SpaBaySweep", "Sweep the detailing bays")
-- The portico wash with Town Hall's front panes (2 since 2026-12-24, Config/Windows)
addSteps("TownHallPorticoWash", "WindowCleaning", "TownHallWindows", "Wash the front windows")

-- I. (Level 12, Julie 2026-12-24: "1. yes", then "lets add some gardening to level 12"; the plan is
-- docs/gameplay/LEVEL_12_COMBINED_JOBS_PLAN.md) Eight new jobs, each with two or three kinds of
-- work the game already has. (Julie, 2026-12-24: "go ahead and switch the level 12 jobs on") On, with
-- Calls.LEVEL_12_SETTLED. The pay and XP below are the framework's at each one's time, measured in Studio
-- on 2026-12-24 (tools/economy/real-times), to the nearest 15 s. One that's ever taken out gets
-- `pending = true` back, and what it replaces keeps ringing (`outgrownBy`).

-- I1. The four inside cleaning jobs: sweep the floor (its own work area, Config/Floors BY_JOB), then
-- wash the building's windows from outside (Config/Windows BY_JOB).
Jobs.StarLaundrySweep = commercial("FloorSweeping", {
	id = "StarLaundrySweep",
	displayName = "Plant Sweep and Windows",
	work = "plant sweeping and window cleaning",
	done = "the plant floor and the windows",
	order = 108,
	unlockLevel = 12,
	pay = 190,
	xp = 150,
	skills = { Cleaning = 55, PropertyMaintenance = 20, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 50,
})
Jobs.BrightwaterSweep = commercial("FloorSweeping", {
	id = "BrightwaterSweep",
	displayName = "Hall Sweep and Windows",
	work = "hall sweeping and window cleaning",
	done = "the hall floor and the windows",
	order = 109,
	unlockLevel = 12,
	pay = 155,
	xp = 130,
	skills = { Cleaning = 45, PropertyMaintenance = 20, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 45,
})
Jobs.LakesideSweep = commercial("FloorSweeping", {
	id = "LakesideSweep",
	displayName = "Warehouse Sweep and Windows",
	work = "warehouse sweeping and window cleaning",
	done = "the warehouse floor and the windows",
	order = 110,
	unlockLevel = 12,
	-- (Julie, 2026-12-28: with the front window that was missing, $155 to $190 and 130 to 150 XP)
	pay = 190,
	xp = 150,
	skills = { Cleaning = 55, PropertyMaintenance = 20, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 45,
})
Jobs.CopperSpoonSweep = commercial("FloorSweeping", {
	id = "CopperSpoonSweep",
	displayName = "Kitchen Sweep and Windows",
	work = "kitchen sweeping and window cleaning",
	done = "the kitchen floor and the windows",
	order = 111,
	unlockLevel = 12,
	-- (Julie, 2026-12-28: all six kitchen windows, $155 to $220 and 130 to 165 XP)
	pay = 220,
	xp = 165,
	skills = { Cleaning = 70, PropertyMaintenance = 20, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 45,
})
-- I2. The two houses' yard care (Julie: "gardening and mowing"; "Yes, use them": Mrs. Chen lives at
-- 1 Willow Crescent and Ms. Vasquez at 2): mow the front lawn, then weed, rake, plant and water the
-- two front beds. JobService finds a home by its Address and its lot's parts (Config/WorkSites
-- `home`), so houses 3 to 9 each only need a customer.
Jobs.WillowYardOne = commercial("GroundsMowing", {
	id = "WillowYardOne",
	displayName = "Yard Care: 1 Willow Crescent",
	work = "yard care", -- (the address is `place`: the card and the pin show both)
	done = "the yard",
	place = "1 Willow Crescent, Westbridge",
	order = 112,
	unlockLevel = 12,
	pay = 190,
	xp = 150,
	skills = { Landscaping = 75, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 50,
})
Jobs.WillowYardTwo = commercial("GroundsMowing", {
	id = "WillowYardTwo",
	displayName = "Yard Care: 2 Willow Crescent",
	work = "yard care",
	done = "the yard",
	place = "2 Willow Crescent, Westbridge",
	order = 113,
	unlockLevel = 12,
	pay = 155,
	xp = 130,
	skills = { Landscaping = 65, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 45,
})
-- (2026-12-24, timed in Studio) The beds are worked by hand, plant by plant: how many a second. At
-- walking speed both beds were done in ten seconds, before a player could see the work.
-- (Julie, 2026-12-31: "the flowers/ weeds seem to take a min to go away") Not the weeds: at one a second, the rest of
-- those in reach stood there waiting their turn. They come out as the player gets to them, as in Maplewood.
local BY_HAND = { Leaves = 2, Plant = 1.05, Water = 1.2 }
for id, beds in { WillowYardOne = "WillowBedsOne", WillowYardTwo = "WillowBedsTwo" } do
	Jobs[id].steps[1].label = "Mow the front lawn"
	addSteps(id, "GroundsGardening", beds, "Pull the weeds")
	for _, step in Jobs[id].steps do
		step.pace = BY_HAND[step.kind]
	end
end

addSteps("StarLaundrySweep", "WindowCleaning", "StarLaundryWindows", "Wash the windows")
-- (Julie, 2026-12-30) Two folding tables and three carts are out of the middle of the floor, and its dead ends have
-- no dust any more (Config/Floors): 240 open places, 260 before. The same 104 marks on them, timed in Studio, so
-- the pay and the XP stay. StarLaundryInside's too.
Jobs.StarLaundrySweep.steps[1].coverage = 0.4335
addSteps("BrightwaterSweep", "WindowCleaning", "BrightwaterWindows", "Wash the windows")
addSteps("LakesideSweep", "WindowCleaning", "LakesideWindows", "Wash the windows")
addSteps("CopperSpoonSweep", "WindowCleaning", "CopperSpoonWindows", "Wash the windows")

-- I3. Truck Stop Cleaning (Mr. Dawson; approved by Julie, 2026-12-24): the toilet paper off both
-- restroom floors, the toilets and sinks scrubbed, then the store and the drivers' lounge swept
-- as in today's sweep, which stops ringing once this one can (`outgrownBy`). No poop is shown
-- (Julie). It works without the cartoon touches, which wait for Julie's yes.
Jobs.TruckStopCleaning = commercial("FloorSweeping", {
	id = "TruckStopCleaning",
	-- (2026-12-25, Julie took it for a sweeping job) the title, the way there and the steps all name
	-- the restrooms first
	displayName = "Restroom and Store Cleaning",
	work = "restroom and store cleaning",
	startWords = "restrooms first",
	done = "the truck stop",
	order = 114,
	unlockLevel = 12,
	pay = 190,
	xp = 150,
	skills = { Cleaning = 75, CustomerService = 10 },
	estimatedSeconds = 90,
	minSeconds = 50,
})
do
	local steps = Jobs.TruckStopCleaning.steps
	steps[1].label = "Sweep the store and the lounge"
	table.insert(
		steps,
		1,
		{
			label = "Restrooms first: pick up all the paper",
			kind = "Trash",
			tool = "TrashBag",
			surface = "Room",
			from = "TruckStopRestrooms",
			litter = "ToiletPaper",
			cellSize = 1.6,
			coverage = 0.6, -- (0.5 when some lay beside and behind the toilets)
			reach = 2.4,
			ahead = 0,
			maxPerSecond = 3,
			threshold = 1, -- every piece goes in the bag
		} :: Step
	)
	table.insert(
		steps,
		2,
		{
			-- (2026-12-25, with one stall in each) and the mirrors over the sinks
			label = "Restrooms: scrub the toilets, sinks and mirrors",
			kind = "Scrub",
			tool = "ScrubSponge",
			surface = "Fixture",
			from = "TruckStopRestrooms",
			cellSize = 0.8,
			coverage = 1,
			-- (2026-12-25) a whole toilet from its stall's doorway, tank and all, never through a
			-- partition (WorkController inSight)
			reach = 5.2,
			ahead = 1.2,
			pace = 2.5,
			maxPerSecond = 4,
			hint = "Spotless restrooms earn a bigger tip",
		} :: Step
	)
	-- (2026-12-25) With one stall in each restroom it took 65 s, no longer more than the sweep it
	-- replaces: the store's two counters, before its floor.
	table.insert(
		steps,
		3,
		{
			label = "Wipe down the coffee bar and the checkout",
			kind = "Wipe",
			tool = "DustCloth",
			surface = "Fixture",
			from = "TravelCenterCounters",
			cellSize = 0.8, -- (the restrooms' own)
			coverage = 1,
			reach = 3,
			ahead = 1.4,
			pace = 3,
			maxPerSecond = 4,
		} :: Step
	)
end
Jobs.TravelCenterShopSweep.outgrownBy = "TruckStopCleaning"

-- I4. Car-Trunk Orders (Mr. Ortiz; approved by Julie, 2026-12-24): an order from the pickup
-- counter, out to the customer's parked car and into its trunk, eight times (Config/WorkSites
-- TRUNK_ORDERS). Nobody leaves the site, so it isn't a delivery for the 30% limit (its route isn't
-- "Delivery"), and it's all on foot. It takes the West Lot Cleanup's place (`outgrownBy`).
Jobs.CarTrunkOrders = {
	id = "CarTrunkOrders",
	displayName = "Car-Trunk Orders",
	work = "loading customers' orders",
	done = "the orders",
	order = 115,
	unlockLevel = 12,
	pay = 155,
	xp = 130,
	skills = { Logistics = 65, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 45,
	completionThreshold = 1,
	tipFrom = "Time",
	lasting = false,
	steps = {
		{
			label = "Load the customers' orders into their cars",
			kind = "Drop",
			tool = "Hands",
			surface = "Route",
			route = "Out",
			inOrder = true,
			orders = true,
			orderSeconds = 13,
			stops = {},
			cellSize = 0,
			coverage = 0,
			reach = 3.2,
			slack = 2.5, -- the cars are 9 apart: at the next one's spot the box isn't taken
			ahead = 0,
			maxPerSecond = 1,
		},
	},
} :: JobDef
for _, car in WorkSites.TRUNK_ORDERS.trips do
	local stops = Jobs.CarTrunkOrders.steps[1].stops :: { any }
	table.insert(stops, WorkSites.TRUNK_ORDERS.counter)
	table.insert(stops, WorkSites.TRUNK_ORDERS.cars[car])
end
Jobs.ProduceLotCleanup.outgrownBy = "CarTrunkOrders"

-- I5. The settled list (Config/Calls MOVED_UP): six deliveries open at Level 13 once it's on, and Event Setup
-- at 14 (Julie, 2026-12-29: "yes lets make those job changes").
if Calls.LEVEL_12_SETTLED then
	for id, level in Calls.MOVED_UP do
		Jobs[id].unlockLevel = level
	end
end

-- J. (Level 13: docs/gameplay/LEVEL_13_PLAN.md; Julie, 2026-12-24: "yes" to its job list) One inside
-- job and one outside job a business, each its older jobs' work in one round, at the places those
-- jobs already work at (Step `from`: an older job's id, or a place of its own). While one runs, every
-- area on its round is held (JobService stepAreas), so it never meets an older job there. All 32 were
-- timed in Studio on 2026-12-25 with the standard tools (beside each time), and paid by the
-- framework. They're `pending` until Levels.LEVEL_13, the one switch; what each takes the place of
-- keeps ringing until then (`outgrownBy`). First, the six Level 11 businesses.
local LEVEL_13_WAITS: boolean? = if Levels.LEVEL_13 then nil else true
local LEVEL_14_WAITS: boolean? = if Levels.LEVEL_14 then nil else true -- (section K's; two of these moved there)

-- J1. Inside: the floor swept, the windows washed from outside, then the lot's litter.
Jobs.HarvestInside = commercial("FloorSweeping", {
	id = "HarvestInside",
	displayName = "Sweep, Windows and West Lot",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the warehouse sweep and the west lot",
	order = 116,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 375,
	xp = 265,
	skills = { Cleaning = 125, PropertyMaintenance = 25, CustomerService = 10 },
	estimatedSeconds = 180, -- 173.4 s
	minSeconds = 75,
})
Jobs.ProduceInside = commercial("FloorSweeping", {
	id = "ProduceInside",
	displayName = "Sweep, Windows and West Lot",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the racked aisles and the west lot",
	order = 117,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 405,
	xp = 280,
	skills = { Cleaning = 140, PropertyMaintenance = 25, CustomerService = 10 },
	estimatedSeconds = 195, -- 193.4 s
	minSeconds = 80,
})
Jobs.JunctionInside = commercial("FloorSweeping", {
	id = "JunctionInside",
	displayName = "Sweep, Windows and Truck Court",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the sort floor and the truck court",
	order = 118,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 375,
	xp = 265,
	skills = { Cleaning = 115, PropertyMaintenance = 35, CustomerService = 10 },
	estimatedSeconds = 180, -- 178.5 s, with all the office's windows (133.4 s before)
	minSeconds = 75,
})
Jobs.SawyerInside = commercial("FloorSweeping", {
	id = "SawyerInside",
	displayName = "Store, Yard and Dock Apron",
	work = "sweeping, litter cleanup and pressure washing",
	done = "the store, the yard and the dock apron",
	order = 119,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 315,
	xp = 225,
	skills = { Cleaning = 85, PropertyMaintenance = 40, CustomerService = 10 },
	estimatedSeconds = 150, -- 145.9 s
	minSeconds = 60,
})
Jobs.TravelCenterInside = commercial("FloorSweeping", {
	id = "TravelCenterInside",
	displayName = "Restrooms, Store and Windows",
	work = "restroom, store and window cleaning",
	startWords = "restrooms first",
	done = "the truck stop",
	order = 120,
	unlockLevel = 14, -- (13 until 2026-12-29: Julie's job moves)
	pending = LEVEL_14_WAITS,
	pay = 470,
	xp = 320,
	skills = { Cleaning = 140, PropertyMaintenance = 50, CustomerService = 10 },
	estimatedSeconds = 225, -- 223 s, with the restrooms' new layout and the counters (206 s before)
	minSeconds = 90,
})
Jobs.SpaInside = commercial("FloorSweeping", {
	id = "SpaInside",
	displayName = "Bays, Windows and Pay Lanes",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the whole Spa",
	order = 121,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 250,
	xp = 185,
	skills = { Cleaning = 75, PropertyMaintenance = 25, CustomerService = 10 },
	estimatedSeconds = 120, -- 112.6 s
	minSeconds = 50,
})
-- The older job's own steps, floor by floor (Config/Floors BY_JOB): the cross aisle's packing litter
-- comes before its sweep, and the truck stop's restrooms and counters before its store's floor.
Jobs.HarvestInside.steps = copySteps(Jobs.HarvestCrossAisleSweep.steps)
Jobs.TravelCenterInside.steps = copySteps(Jobs.TruckStopCleaning.steps)
Jobs.HarvestInside.steps[2].label = "Sweep the cross aisle and the front office"
Jobs.ProduceInside.steps[1].label = "Sweep the racked aisles"
Jobs.JunctionInside.steps[1].label = "Sweep the sort floor"
Jobs.SawyerInside.steps[1].label = "Sweep the store and the warehouse"
Jobs.SpaInside.steps[1].label = "Sweep the detailing bays"
addSteps("HarvestInside", "StorefrontWindows", "StorefrontWindows", "Wash the office windows")
addSteps("HarvestInside", "HarvestLotCleanup", "HarvestLotCleanup", "Pick up the west lot's litter")
addSteps("ProduceInside", "ProduceWindows", "ProduceWindows", "Wash the front windows")
addSteps("ProduceInside", "ProduceLotCleanup", "ProduceLotCleanup", "Pick up the west lot's litter")
addSteps("JunctionInside", "JunctionOfficeWindows", "JunctionOfficeWindows", "Wash the office windows")
addSteps(
	"JunctionInside",
	"JunctionTruckCourtCleanup",
	"JunctionTruckCourtCleanup",
	"Pick up the truck court's litter"
)
addSteps("SawyerInside", "YardCleanup", "SawyerYardLaneCleanup", "Pick up the yard lane's litter")
Jobs.SawyerInside.steps[1].coverage = 0.6 -- (the older sweep's 0.4)
Jobs.SawyerInside.steps[2].cellSize = 3 -- (the lots' litter jobs' spacing)
-- (timed 2026-12-25) its dock apron goes with the store, not with the car park: 81 s and 267 s
-- before, when the store and the lane alone paid less than the Yard Cleanup they replace
addSteps("SawyerInside", "SawyerApronWash", "SawyerApronWash", "Wash the dock apron")
addSteps("TravelCenterInside", "TravelCenterWindows", "TravelCenterWindows", "Wash the store's windows")
addSteps("SpaInside", "WindowCleaning", "SpaWindows", "Wash the Spa's windows")
addSteps("SpaInside", "GroundsCleanup", "SpaPayLaneCleanup", "Pick up the pay lanes' litter")
Jobs.SpaInside.steps[#Jobs.SpaInside.steps].cellSize = 3 -- (the lots' litter jobs' spacing)

-- J2. Outside: the leaves, then the paving washed. The Travel Center's: the forecourt washed, then the
-- truck parking's litter.
Jobs.HarvestGrounds = commercial("LeafBlowing", {
	id = "HarvestGrounds",
	displayName = "Side Strip and Dock Apron",
	work = "leaf clearing and pressure washing",
	done = "the side strip and the dock apron",
	order = 122,
	unlockLevel = 14, -- (13 until 2026-12-29)
	pending = LEVEL_14_WAITS,
	pay = 440,
	xp = 300,
	skills = { PropertyMaintenance = 110, Cleaning = 45, Landscaping = 20, CustomerService = 10 },
	estimatedSeconds = 210, -- 217.4 s
	minSeconds = 85,
})
Jobs.ProduceGrounds = commercial("LeafBlowing", {
	id = "ProduceGrounds",
	displayName = "Forecourt Leaves and Wash",
	work = "leaf clearing and pressure washing",
	done = "the forecourt",
	order = 123,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 190,
	xp = 150,
	skills = { PropertyMaintenance = 35, Landscaping = 25, Cleaning = 15, CustomerService = 10 },
	estimatedSeconds = 90, -- 86.9 s
	minSeconds = 35,
})
Jobs.JunctionGrounds = commercial("LeafBlowing", {
	id = "JunctionGrounds",
	displayName = "Forecourt and Truck Well",
	work = "leaf clearing and pressure washing",
	done = "the forecourt and the truck well",
	order = 124,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 345,
	xp = 245,
	skills = { PropertyMaintenance = 90, Cleaning = 35, Landscaping = 15, CustomerService = 10 },
	estimatedSeconds = 165, -- 170.7 s
	minSeconds = 65,
})
Jobs.SawyerGrounds = commercial("LeafBlowing", {
	id = "SawyerGrounds",
	displayName = "Forecourt and Car Park",
	work = "leaf clearing and pressure washing",
	done = "the forecourt and the car park",
	order = 125,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 375,
	xp = 265,
	skills = { PropertyMaintenance = 100, Cleaning = 35, Landscaping = 15, CustomerService = 10 },
	estimatedSeconds = 180, -- 187.3 s
	minSeconds = 75,
})
Jobs.TravelCenterGrounds = commercial("PressureWashing", {
	id = "TravelCenterGrounds",
	displayName = "Forecourt Wash and Truck Parking",
	work = "pressure washing and litter cleanup",
	done = "the forecourt and the truck parking",
	order = 126,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 315,
	xp = 225,
	skills = { Cleaning = 100, PropertyMaintenance = 25, CustomerService = 10 },
	estimatedSeconds = 150, -- 145.8 s
	minSeconds = 60,
})
Jobs.HarvestGrounds.steps[1].label = "Blow the side strip's leaves into the piles"
for _, id in { "ProduceGrounds", "JunctionGrounds", "SawyerGrounds" } do
	Jobs[id].steps[1].label = "Blow the forecourt's leaves into the piles"
end
Jobs.TravelCenterGrounds.steps[1].label = "Wash the forecourt"
addSteps("HarvestGrounds", "PressureWashing", "HarvestApronWash", "Wash the dock apron")
addSteps("ProduceGrounds", "ProduceForecourtWash", "ProduceForecourtWash", "Wash the forecourt")
addSteps("JunctionGrounds", "JunctionApronWash", "JunctionApronWash", "Wash the truck well")
addSteps("SawyerGrounds", "PressureWashing", "SawyerCarParkWash", "Wash the car park")
-- (Julie, 2026-12-28, the window, sweep and litter repair) the east bays first, the closer ones to the
-- forecourt. (Level 13 has no call for the east half on its own: Config/Calls)
addSteps(
	"TravelCenterGrounds",
	"TruckParkingCleanupB",
	"TruckParkingCleanupB",
	"Pick up the east bays' litter"
)
addSteps(
	"TravelCenterGrounds",
	"TruckParkingCleanupA",
	"TruckParkingCleanupA",
	"Pick up the west bays' litter"
)
Jobs.JunctionGrounds.steps[2].coverage = 0.95 -- (the older job's 0.8)
-- the whole apron at one go: grime on all of it, a little wider apart than the halves' 1.4
Jobs.HarvestGrounds.steps[2].coverage = 1
Jobs.SawyerGrounds.steps[2].coverage = 0.75 -- between its two halves' 0.8 and 0.7

-- J3. The four Level 12 businesses, Town Hall and the two homes. Inside: Level 12's own inside job (its
-- floor, then its windows), then the litter in its lot, a place of its own (Config/Grounds BY_JOB).
Jobs.StarLaundryInside = commercial("FloorSweeping", {
	id = "StarLaundryInside",
	displayName = "Sweep, Windows and East Lot",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the plant and the east lot",
	order = 127,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 250,
	xp = 185,
	skills = { Cleaning = 85, PropertyMaintenance = 15, CustomerService = 10 },
	estimatedSeconds = 120, -- 124.6 s
	minSeconds = 50,
})
Jobs.BrightwaterInside = commercial("FloorSweeping", {
	id = "BrightwaterInside",
	displayName = "Sweep, Windows and East Lot",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the linen hall and the east lot",
	order = 128,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 250,
	xp = 185,
	skills = { Cleaning = 80, PropertyMaintenance = 20, CustomerService = 10 },
	estimatedSeconds = 120, -- 121.6 s
	minSeconds = 50,
})
Jobs.LakesideInside = commercial("FloorSweeping", {
	id = "LakesideInside",
	displayName = "Sweep, Windows and Yard",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the warehouse and the yard",
	order = 129,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	-- (Julie, 2026-12-28: with the front window that was missing, $280 to $315 and 205 to 225 XP)
	pay = 315,
	xp = 225,
	skills = { Cleaning = 105, PropertyMaintenance = 20, CustomerService = 10 },
	estimatedSeconds = 150, -- 130.2 s before it: to be timed again
	minSeconds = 55,
})
Jobs.CopperSpoonInside = commercial("FloorSweeping", {
	id = "CopperSpoonInside",
	displayName = "Sweep, Windows and West Lot",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the kitchen and the west lot",
	order = 130,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	-- (Julie, 2026-12-28: all six kitchen windows, $250 to $280 and 185 to 205 XP)
	pay = 280,
	xp = 205,
	skills = { Cleaning = 95, PropertyMaintenance = 20, CustomerService = 10 },
	estimatedSeconds = 135, -- 121.9 s before them: to be timed again
	minSeconds = 50,
})
for id, want in
	{
		StarLaundryInside = { "StarLaundrySweep", "StarEastLotCleanup", "Pick up the east lot's litter" },
		BrightwaterInside = {
			"BrightwaterSweep",
			"BrightwaterLotCleanup",
			"Pick up the east lot's and rear walk's litter",
		},
		LakesideInside = {
			"LakesideSweep",
			"LakesideYardCleanup",
			"Pick up the staff yard's and east lot's litter",
		},
		CopperSpoonInside = { "CopperSpoonSweep", "SpoonLotCleanup", "Pick up the west lot's litter" },
	}
do
	Jobs[id].steps = copySteps(Jobs[want[1]].steps)
	addSteps(id, "GroundsCleanup", want[2], want[3])
	Jobs[id].steps[#Jobs[id].steps].cellSize = 3 -- (the lots' litter jobs' spacing)
end
-- Town Hall's: the lobby and the municipal hall, and the records room with them (Config/Floors), then its
-- front windows, then the litter on the forecourt and the sidewalk along it (Config/Grounds BY_JOB)
Jobs.TownHallInside = commercial("FloorSweeping", {
	id = "TownHallInside",
	displayName = "Sweep, Windows and Forecourt",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the ground floor and the forecourt",
	order = 131,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 190,
	xp = 150,
	skills = { Cleaning = 65, PropertyMaintenance = 10, CustomerService = 10 },
	estimatedSeconds = 90, -- 94.3 s
	minSeconds = 35,
})

Jobs.TownHallInside.steps[1].label = "Sweep the ground floor"
addSteps("TownHallInside", "WindowCleaning", "TownHallWindows", "Wash the front windows")
addSteps("TownHallInside", "GroundsCleanup", "TownHallFrontCleanup", "Pick up the forecourt's litter")
Jobs.TownHallInside.steps[4].cellSize = 2.5 -- (a small place: closer than the lots' 3)

-- J4. Outside: the leaves or the front lawn, then the dock apron (or the van court) washed.
Jobs.StarLaundryGrounds = commercial("GroundsMowing", {
	id = "StarLaundryGrounds",
	displayName = "Front Lawn and Dock Apron",
	work = "lawn mowing and pressure washing",
	done = "the front lawn and the dock apron",
	order = 132,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 375,
	xp = 265,
	skills = { Landscaping = 60, PropertyMaintenance = 65, Cleaning = 25, CustomerService = 10 },
	estimatedSeconds = 180, -- 182.6 s
	minSeconds = 75,
})
Jobs.BrightwaterGrounds = commercial("LeafBlowing", {
	id = "BrightwaterGrounds",
	displayName = "Plaza Leaves and Dock Apron",
	work = "leaf clearing and pressure washing",
	done = "the plaza and the dock apron",
	order = 133,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 345,
	xp = 245,
	skills = { PropertyMaintenance = 85, Cleaning = 30, Landscaping = 25, CustomerService = 10 },
	estimatedSeconds = 165, -- 161.2 s
	minSeconds = 65,
})
Jobs.LakesideGrounds = commercial("GroundsMowing", {
	id = "LakesideGrounds",
	displayName = "Lawns and Dock Apron",
	work = "lawn mowing and pressure washing",
	done = "the lawns and the dock apron",
	order = 134,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	-- (Julie, 2026-12-29: "approved") less grass since the tent yard's fence moved, a third of the work;
	-- it was $405 and 280 at 195 s
	pay = 375,
	xp = 265,
	skills = { Landscaping = 50, PropertyMaintenance = 70, Cleaning = 30, CustomerService = 10 },
	estimatedSeconds = 180, -- 178 s
	minSeconds = 80,
})
Jobs.CopperSpoonGrounds = commercial("LeafBlowing", {
	id = "CopperSpoonGrounds",
	displayName = "Terrace and Van Court",
	work = "leaf clearing and pressure washing",
	done = "the terrace and the van court",
	order = 135,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 220,
	xp = 165,
	skills = { PropertyMaintenance = 55, Cleaning = 20, Landscaping = 15, CustomerService = 10 },
	estimatedSeconds = 105, -- 103.7 s
	minSeconds = 40,
})
Jobs.TownHallGrounds = commercial("LeafBlowing", {
	id = "TownHallGrounds",
	displayName = "Forecourt and Portico",
	work = "leaf clearing and pressure washing",
	done = "the forecourt and the portico",
	order = 136,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 220,
	xp = 165,
	skills = { PropertyMaintenance = 55, Cleaning = 25, Landscaping = 10, CustomerService = 10 },
	estimatedSeconds = 105, -- 101.6 s
	minSeconds = 40,
})
Jobs.StarLaundryGrounds.steps[1].label = "Mow the front lawn"
Jobs.BrightwaterGrounds.steps[1].label = "Blow the plaza's leaves into the piles"
Jobs.LakesideGrounds.steps[1].label = "Mow the tent yard and the side lawn"
Jobs.CopperSpoonGrounds.steps[1].label = "Blow the terrace's leaves into the piles"
Jobs.TownHallGrounds.steps[1].label = "Blow the forecourt's leaves into the piles"
addSteps("StarLaundryGrounds", "PressureWashing", "StarApronWash", "Wash the dock apron")
addSteps("BrightwaterGrounds", "PressureWashing", "LinenApronWash", "Wash the dock apron")
addSteps("LakesideGrounds", "PressureWashing", "LakesideApronWash", "Wash the dock apron")
addSteps("CopperSpoonGrounds", "PressureWashing", "SpoonCourtWash", "Wash the van court and the service yard")
for _, id in { "StarLaundryGrounds", "BrightwaterGrounds", "LakesideGrounds", "CopperSpoonGrounds" } do
	Jobs[id].steps[2].coverage = 1 -- (as Harvest's whole apron)
end
-- (the portico wash's own two window steps go with the inside job, as every business's windows do)
addSteps("TownHallGrounds", "TownHallPorticoWash", "TownHallPorticoWash", "Wash the portico and forecourt")
while #Jobs.TownHallGrounds.steps > 2 do
	table.remove(Jobs.TownHallGrounds.steps)
end
Jobs.TownHallGrounds.steps[2].coverage = 0.6 -- (the older wash's 0.45: about 80 s, no more than it pays for)

-- J5. The two homes: Level 12's yard job, then the driveway and the front walk washed (Julie,
-- 2026-12-24: "yes use that plan for levels 13 to 15"). The paving is the lot's own (Config/WorkSites
-- `drive`), so it works however a home is turned.
Jobs.WillowYardDriveOne = commercial("GroundsMowing", {
	id = "WillowYardDriveOne",
	displayName = "Yard and Driveway: 1 Willow Crescent",
	work = "yard care and driveway washing",
	done = "the yard and the driveway",
	place = "1 Willow Crescent, Westbridge",
	order = 137,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 220,
	xp = 165,
	skills = { Landscaping = 45, PropertyMaintenance = 35, Cleaning = 10, CustomerService = 10 },
	estimatedSeconds = 105, -- 105.4 s
	minSeconds = 40,
})
Jobs.WillowYardDriveTwo = commercial("GroundsMowing", {
	id = "WillowYardDriveTwo",
	displayName = "Yard and Driveway: 2 Willow Crescent",
	work = "yard care and driveway washing",
	done = "the yard and the driveway",
	place = "2 Willow Crescent, Westbridge",
	order = 138,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 190,
	xp = 150,
	skills = { Landscaping = 40, PropertyMaintenance = 30, Cleaning = 5, CustomerService = 10 },
	estimatedSeconds = 90, -- 95.4 s
	minSeconds = 35,
})
for id, want in
	{
		WillowYardDriveOne = { "WillowYardOne", "WillowDriveOne" },
		WillowYardDriveTwo = { "WillowYardTwo", "WillowDriveTwo" },
	}
do
	Jobs[id].steps = copySteps(Jobs[want[1]].steps)
	addSteps(id, "PressureWashing", want[2], "Wash the driveway and the front walk")
end

-- J6. Motor Row's five dealers and the T&L Academy (Mrs. Ingram): the floor swept (Config/Floors), then
-- the front's glass washed (Config/Windows). Premier has no glass in reach, so its second task is the
-- leaves under the red maple (Config/Leaves). Then the litter in the lot's stalls (Config/Grounds BY_JOB),
-- as at every other business.
Jobs.CommercialMotorsInside = commercial("FloorSweeping", {
	id = "CommercialMotorsInside",
	displayName = "Truck Showroom, Windows and Lot",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the truck showroom and the lot",
	order = 139,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 190,
	xp = 150,
	skills = { Cleaning = 50, PropertyMaintenance = 25, CustomerService = 10 },
	estimatedSeconds = 90, -- 89.6 s
	minSeconds = 35,
})
Jobs.CollisionInside = commercial("FloorSweeping", {
	id = "CollisionInside",
	displayName = "Body Shop, Windows and Lot",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the body shop and the lot",
	order = 140,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 155,
	xp = 130,
	skills = { Cleaning = 50, PropertyMaintenance = 15, CustomerService = 10 },
	estimatedSeconds = 75, -- 68.5 s
	minSeconds = 30,
})
Jobs.AutoServiceInside = commercial("FloorSweeping", {
	id = "AutoServiceInside",
	displayName = "Service Hall, Windows and Lot",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the service hall and the lot",
	order = 141,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 155,
	xp = 130,
	skills = { Cleaning = 55, PropertyMaintenance = 10, CustomerService = 10 },
	estimatedSeconds = 75, -- 71.1 s
	minSeconds = 30,
})
Jobs.EconomyInside = commercial("FloorSweeping", {
	id = "EconomyInside",
	displayName = "Sales Floor, Windows and Lot",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the sales floor and the lot",
	order = 142,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 155,
	xp = 130,
	skills = { Cleaning = 45, PropertyMaintenance = 20, CustomerService = 10 },
	estimatedSeconds = 75, -- 79.9 s
	minSeconds = 30,
})
Jobs.PremierInside = commercial("FloorSweeping", {
	id = "PremierInside",
	displayName = "Showroom, Maple Leaves and Lot",
	work = "sweeping, leaf clearing and litter cleanup",
	done = "the showroom and the lot",
	order = 143,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 155,
	xp = 130,
	skills = { Cleaning = 50, Landscaping = 15, CustomerService = 10 },
	estimatedSeconds = 75, -- 73.5 s
	minSeconds = 30,
})
Jobs.AcademyInside = commercial("FloorSweeping", {
	id = "AcademyInside",
	displayName = "Sweep, Windows and Car Park",
	work = "sweeping, window cleaning and litter cleanup",
	done = "the ground floor and the car park",
	order = 144,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 155,
	xp = 130,
	skills = { Cleaning = 55, PropertyMaintenance = 10, CustomerService = 10 },
	estimatedSeconds = 75, -- 77.3 s
	minSeconds = 30,
})
Jobs.CommercialMotorsInside.steps[1].label = "Sweep the showroom"
Jobs.CollisionInside.steps[1].label = "Sweep the body shop"
Jobs.AutoServiceInside.steps[1].label = "Sweep the service hall"
Jobs.EconomyInside.steps[1].label = "Sweep the sales floor"
Jobs.PremierInside.steps[1].label = "Sweep the showroom"
Jobs.AcademyInside.steps[1].label = "Sweep the ground floor"
addSteps("CommercialMotorsInside", "WindowCleaning", "CommercialMotorsWindows", "Wash the showroom's windows")
addSteps("CollisionInside", "WindowCleaning", "CollisionWindows", "Wash the reception's windows")
addSteps("AutoServiceInside", "WindowCleaning", "AutoServiceWindows", "Wash the windows")
addSteps("EconomyInside", "WindowCleaning", "EconomyWindows", "Wash the windows")
addSteps("PremierInside", "LeafBlowing", "PremierMapleLeaves", "Blow the red maple's leaves into the piles")
addSteps("AcademyInside", "WindowCleaning", "AcademyWindows", "Wash the front windows")
for id, want in
	{
		CommercialMotorsInside = { "CommercialLotCleanup", "Pick up the display row's litter" },
		CollisionInside = { "CollisionLotCleanup", "Pick up both lots' litter" },
		AutoServiceInside = { "AutoServiceLotCleanup", "Pick up the rear lot's litter" },
		EconomyInside = { "EconomyLotCleanup", "Pick up the west row's litter" },
		PremierInside = { "PremierLotCleanup", "Pick up the lot's litter" },
		AcademyInside = { "AcademyLotCleanup", "Pick up the car park's litter" },
	}
do
	if id ~= "AcademyInside" then
		-- (small floors: more of each gets dust than the usual 0.4; Premier's, with no windows, the most)
		Jobs[id].steps[1].coverage = if id == "PremierInside" then 0.9 else 0.6
	end
	addSteps(id, "GroundsCleanup", want[1], want[2])
	Jobs[id].steps[#Jobs[id].steps].cellSize = 3 -- (the lots' litter jobs' spacing)
end

-- J7. Westbridge Commons (Ms. Tran, the town's parks supervisor): a lawn mowed (Config/WorkSites), then the
-- litter on the path beside it picked up (Config/Grounds).
Jobs.EventLawnSouthwest = commercial("GroundsMowing", {
	id = "EventLawnSouthwest",
	displayName = "Event Lawn: Southwest",
	work = "lawn mowing and litter pickup",
	done = "the event lawn",
	order = 145,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 155,
	xp = 130,
	skills = { Landscaping = 60, Cleaning = 5, CustomerService = 10 },
	estimatedSeconds = 75, -- 79 s
	minSeconds = 30,
})
Jobs.EventLawnSoutheast = commercial("GroundsMowing", {
	id = "EventLawnSoutheast",
	displayName = "Event Lawn: Southeast",
	work = "lawn mowing and litter pickup",
	done = "the event lawn",
	order = 146,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 155,
	xp = 130,
	skills = { Landscaping = 60, Cleaning = 5, CustomerService = 10 },
	estimatedSeconds = 75, -- 73.9 s
	minSeconds = 30,
})
Jobs.SouthGreen = commercial("GroundsMowing", {
	id = "SouthGreen",
	displayName = "South Green",
	work = "lawn mowing and litter pickup",
	done = "the south green",
	order = 147,
	unlockLevel = 13,
	pending = LEVEL_13_WAITS,
	pay = 190,
	xp = 150,
	skills = { Landscaping = 65, Cleaning = 10, CustomerService = 10 },
	estimatedSeconds = 90, -- 85.7 s
	minSeconds = 35,
})
for id, want in
	{
		EventLawnSouthwest = { "Mow the event lawn's southwest corner", "EventLawnPathWest", "gravel path" },
		EventLawnSoutheast = { "Mow the event lawn's southeast corner", "EventLawnPathEast", "gravel path" },
		SouthGreen = { "Mow the south green", "LakePathSouth", "lake path" },
	}
do
	Jobs[id].steps[1].label = want[1]
	addSteps(id, "GroundsCleanup", want[2], `Pick up the {want[3]}'s litter`)
	Jobs[id].steps[2].cellSize = 3 -- (the lots' litter jobs' spacing)
end

-- J8. Painting (Julie, 2026-12-25: "lets add the 2 smallest painting jobs to level 13 and the other 2 to
-- 14."; docs/gameplay/LEVEL_13_PLAN.md section 10): two car parks' accessible spaces, each a pair with
-- its striped strips, rolled fresh with a roller on a pole (Config/PaintedGround). Fence Painting's
-- work on the ground: the same rate, and the Pro Paintbrush helps by as much. The spaces are closed
-- while they're worked (Config/WorkBarriers). Played in Studio: Sawyer Lumber 76.3 s, the Academy 75.0 s.
-- (Julie, 2026-12-27: "sawyers painting move to level 17") Mr. Sawyer's opens at Level 17; until the levels
-- reach it, nobody is offered it. The Academy's stays at 13.
local PARKING_PAINTING_LEVEL = { SawyerParkingPainting = 17, AcademyParkingPainting = 13 }
for id, order in { SawyerParkingPainting = 148, AcademyParkingPainting = 149 } do
	Jobs[id] = commercial("FencePainting", {
		id = id,
		displayName = "Accessible Parking Painting",
		work = "parking space painting",
		done = "the accessible parking",
		order = order,
		unlockLevel = PARKING_PAINTING_LEVEL[id],
		pending = LEVEL_13_WAITS,
		pay = 155,
		xp = 130,
		skills = { PropertyMaintenance = 65, CustomerService = 10 },
		estimatedSeconds = 75,
		minSeconds = 30,
	})
	local rolled = Jobs[id].steps[1]
	rolled.surface = "Painted"
	rolled.reach = 1.4 -- (the brush's)
	rolled.ahead = 3 -- the roller, out at the end of its pole (Util/BroomPose reaches it on every body)
	local steps: { Step } = {}
	for s, coat in
		{
			{ label = "Paint the blue", tool = "Roller", cellSize = 1.3 },
			{ label = "Paint the white symbols", tool = "WhiteRoller", cellSize = 1.2 },
			{ label = "Paint the white stripes", tool = "WhiteRoller", cellSize = 2 },
		}
	do
		local step = table.clone(rolled)
		step.label = coat.label
		step.tool = coat.tool :: Tool
		step.cellSize = coat.cellSize
		steps[s] = step
	end
	Jobs[id].steps = steps
	Jobs[id].lasting = false -- the few worn patches a player leaves go with the job: the paint is the map's
end

-- J9. What each takes the place of (the dealers', the Academy's and the Commons' are all new work).
for id, bigger in
	{
		HarvestCrossAisleSweep = "HarvestInside",
		StorefrontWindows = "HarvestInside",
		HarvestLotCleanup = "HarvestInside",
		HarvestStripLeaves = "HarvestGrounds",
		HarvestApronWashNorth = "HarvestGrounds",
		HarvestApronWashSouth = "HarvestGrounds",
		ProduceRackSweep = "ProduceInside",
		ProduceWindows = "ProduceInside", -- (its West Lot Cleanup went with Car-Trunk Orders, above)
		FrontageLeaves = "ProduceGrounds",
		ProduceForecourtWash = "ProduceGrounds",
		WarehouseSweep = "JunctionInside",
		JunctionOfficeWindows = "JunctionInside",
		JunctionTruckCourtCleanup = "JunctionInside",
		JunctionForecourtLeaves = "JunctionGrounds",
		JunctionApronWash = "JunctionGrounds",
		SawyerStoreSweep = "SawyerInside",
		YardCleanup = "SawyerInside",
		SawyerForecourtLeaves = "SawyerGrounds",
		SawyerCarParkWashNorth = "SawyerGrounds",
		SawyerCarParkWashSouth = "SawyerGrounds",
		SawyerApronWash = "SawyerInside",
		TruckStopCleaning = "TravelCenterInside", -- (the store and lounge sweep's bigger job itself)
		TravelCenterWindows = "TravelCenterInside",
		ForecourtWash = "TravelCenterGrounds",
		TruckParkingCleanupA = "TravelCenterGrounds",
		SpaWindows = "SpaInside",
		StarLaundrySweep = "StarLaundryInside",
		BrightwaterSweep = "BrightwaterInside",
		LakesideSweep = "LakesideInside",
		CopperSpoonSweep = "CopperSpoonInside",
		TownHallSweep = "TownHallInside",
		TownHallForecourtLeaves = "TownHallGrounds",
		TownHallPorticoWash = "TownHallGrounds",
		WillowYardOne = "WillowYardDriveOne",
		WillowYardTwo = "WillowYardDriveTwo",
	}
do
	Jobs[id].outgrownBy = bigger
end

-- K. (Level 14: docs/gameplay/LEVEL_14_PLAN.md; Julie, 2026-12-26: "yes use this list") Most are the
-- customer's Level 13 job with one more task, worked at the same places, and take its place
-- (`outgrownBy`, K8). `pending` until Levels.LEVEL_14, the one switch. Every time here is the plan's
-- estimate, and the pay and XP are the framework's for it: each is timed in Studio before it opens.
-- (LEVEL_14_WAITS: beside Level 13's, above)

-- K1. The dealers and the Academy: Level 13's inside job, then the paving washed (Config/Leaves
-- WASH_BY_JOB). Mrs. Ingram's sweeps both floors, upstairs right after the ground floor (Config/Floors);
-- her training warehouse stays out: the forklift course uses that floor all day.
Jobs.CommercialMotorsCare = commercial("FloorSweeping", {
	id = "CommercialMotorsCare",
	displayName = "Truck Showroom, Windows, Lot and Apron",
	work = "sweeping, window cleaning, litter cleanup and pressure washing",
	done = "the truck showroom and the service apron",
	order = 150,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 280,
	xp = 205,
	skills = { Cleaning = 60, PropertyMaintenance = 55, CustomerService = 10 },
	estimatedSeconds = 135,
	minSeconds = 55,
})
Jobs.CollisionCare = commercial("FloorSweeping", {
	id = "CollisionCare",
	displayName = "Body Shop, Windows, Lot and Apron",
	work = "sweeping, window cleaning, litter cleanup and pressure washing",
	done = "the body shop and the apron",
	order = 151,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 250,
	xp = 185,
	skills = { Cleaning = 55, PropertyMaintenance = 45, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 50,
})
Jobs.AutoServiceCare = commercial("FloorSweeping", {
	id = "AutoServiceCare",
	displayName = "Service Hall, Windows, Lot and Apron",
	work = "sweeping, window cleaning, litter cleanup and pressure washing",
	done = "the service hall and the apron",
	order = 152,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 280,
	xp = 205,
	skills = { Cleaning = 70, PropertyMaintenance = 45, CustomerService = 10 },
	estimatedSeconds = 135,
	minSeconds = 55,
})
Jobs.EconomyCare = commercial("FloorSweeping", {
	id = "EconomyCare",
	displayName = "Sales Floor, Windows, Litter and Aisle",
	work = "sweeping, window cleaning, litter cleanup and pressure washing",
	done = "the sales floor and the aisle",
	order = 153,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 280,
	xp = 205,
	skills = { Cleaning = 60, PropertyMaintenance = 55, CustomerService = 10 },
	estimatedSeconds = 135,
	minSeconds = 55,
})
Jobs.PremierCare = commercial("FloorSweeping", {
	id = "PremierCare",
	displayName = "Showroom, Leaves, Litter and Plaza",
	work = "sweeping, leaf clearing, litter cleanup and pressure washing",
	done = "the showroom and the plaza",
	order = 154,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 250,
	xp = 185,
	skills = { Cleaning = 55, PropertyMaintenance = 30, Landscaping = 15, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 50,
})
Jobs.AcademyCare = commercial("FloorSweeping", {
	id = "AcademyCare",
	displayName = "Both Floors, Windows, Car Park and Walk",
	work = "sweeping, window cleaning, litter cleanup and pressure washing",
	done = "both floors and the covered walk",
	order = 155,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 315,
	xp = 225,
	skills = { Cleaning = 95, PropertyMaintenance = 30, CustomerService = 10 },
	estimatedSeconds = 150,
	minSeconds = 60,
})
for id, want in
	{
		CommercialMotorsCare = {
			"CommercialMotorsInside",
			"CommercialMotorsApronWash",
			"Wash the service apron",
		},
		CollisionCare = { "CollisionInside", "CollisionApronWash", "Wash the apron by the bays" },
		AutoServiceCare = {
			"AutoServiceInside",
			"AutoServiceApronWash",
			"Wash the apron in front of the bays",
		},
		EconomyCare = { "EconomyInside", "EconomyAisleWash", "Wash the middle aisle" },
		PremierCare = { "PremierInside", "PremierPlazaWash", "Wash the display plaza" },
		AcademyCare = { "AcademyInside", "AcademyWalkWash", "Wash the covered walk" },
	}
do
	Jobs[id].steps = copySteps(Jobs[want[1]].steps)
	addSteps(id, "PressureWashing", want[2], want[3])
	local washed = Jobs[id].steps[#Jobs[id].steps]
	-- how much of each gets grime: about a minute's washing at each, by the washer's measured pace
	washed.coverage = if id == "EconomyCare"
		then 0.35
		elseif id == "CommercialMotorsCare" then 0.6
		elseif id == "AutoServiceCare" then 0.8
		else 1
end
-- (Julie, 2026-12-28, the window, sweep and litter repair) At three of them the apron is right by the windows and
-- the lots are farther on: the apron first.
for _, id in { "CommercialMotorsCare", "CollisionCare", "AutoServiceCare" } do
	local steps = Jobs[id].steps
	steps[#steps], steps[#steps - 1] = steps[#steps - 1], steps[#steps]
end
-- upstairs between the ground floor and the windows
do
	local rest = Jobs.AcademyCare.steps
	Jobs.AcademyCare.steps = { rest[1] }
	addSteps("AcademyCare", "FloorSweeping", "AcademyUpstairs", "Sweep upstairs")
	for i = 2, #rest do
		local step = rest[i]
		if step.sameSpotsAs then
			step.sameSpotsAs += 1
		end
		table.insert(Jobs.AcademyCare.steps, step)
	end
end

-- K2. Three yards: Level 13's outside job, then the paving beyond its dock apron washed: Star
-- Laundry's transfer yard, half of Brightwater's van lane, half of Lakeside's vans' apron (round the
-- parked van). The other halves are Level 15's.
Jobs.StarLaundryYards = commercial("GroundsMowing", {
	id = "StarLaundryYards",
	displayName = "Lawn, Dock and Transfer Yard",
	work = "lawn mowing and pressure washing",
	done = "the lawn, the dock and the transfer yard",
	order = 156,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 470,
	xp = 320,
	skills = { Landscaping = 55, PropertyMaintenance = 95, Cleaning = 40, CustomerService = 10 },
	estimatedSeconds = 225,
	minSeconds = 90,
})
Jobs.BrightwaterYards = commercial("LeafBlowing", {
	id = "BrightwaterYards",
	displayName = "Plaza, Dock and Van Lane",
	work = "leaf clearing and pressure washing",
	done = "the plaza, the dock and the van lane",
	order = 157,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 470,
	xp = 320,
	skills = { PropertyMaintenance = 120, Cleaning = 45, Landscaping = 25, CustomerService = 10 },
	estimatedSeconds = 225,
	minSeconds = 90,
})
Jobs.LakesideYards = commercial("GroundsMowing", {
	id = "LakesideYards",
	displayName = "Lawns, Dock and Van Apron",
	work = "lawn mowing and pressure washing",
	done = "the lawns, the dock and the vans' apron",
	order = 158,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	-- (Julie, 2026-12-28, "lower the pay": 15% less grass once the tent yard's fence moved; it was $500 and 340)
	pay = 470,
	xp = 320,
	skills = { Landscaping = 65, PropertyMaintenance = 90, Cleaning = 35, CustomerService = 10 },
	estimatedSeconds = 225,
	minSeconds = 90,
})
for id, want in
	{
		StarLaundryYards = { "StarLaundryGrounds", "StarTransferYardWash", "Wash the transfer yard" },
		BrightwaterYards = { "BrightwaterGrounds", "BrightwaterVanLaneWash", "Wash the van lane" },
		LakesideYards = { "LakesideGrounds", "LakesideVanApronWash", "Wash the vans' apron" },
	}
do
	Jobs[id].steps = copySteps(Jobs[want[1]].steps)
	addSteps(id, "PressureWashing", want[2], want[3])
	Jobs[id].steps[#Jobs[id].steps].coverage = if id == "LakesideYards"
		then 1
		elseif id == "StarLaundryYards" then 0.9
		else 0.7
end

-- K3. Westbridge Commons (Ms. Tran): each side of the event lawn, about two thirds more than its corner
-- (Config/WorkSites; the middle stays free for events) with the gravel path round it, and the south green
-- with the lake path all the way round (Config/Grounds).
Jobs.EventLawnWest = commercial("GroundsMowing", {
	id = "EventLawnWest",
	displayName = "Event Lawn: West Side",
	work = "lawn mowing and litter pickup",
	done = "the event lawn",
	order = 159,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 250,
	xp = 185,
	skills = { Landscaping = 90, Cleaning = 10, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 45,
})
Jobs.EventLawnEast = commercial("GroundsMowing", {
	id = "EventLawnEast",
	displayName = "Event Lawn: East Side",
	work = "lawn mowing and litter pickup",
	done = "the event lawn",
	order = 160,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 250,
	xp = 185,
	skills = { Landscaping = 90, Cleaning = 10, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 45,
})
Jobs.SouthGreenLake = commercial("GroundsMowing", {
	id = "SouthGreenLake",
	displayName = "South Green and Lake Path",
	work = "lawn mowing and litter pickup",
	done = "the south green and the lake path",
	order = 161,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 250,
	xp = 185,
	skills = { Landscaping = 70, Cleaning = 30, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 50,
})
for id, want in
	{
		EventLawnWest = { "Mow the lawn's west side", "EventLawnPathWestLong", "gravel path" },
		EventLawnEast = { "Mow the lawn's east side", "EventLawnPathEastLong", "gravel path" },
		SouthGreenLake = { "Mow the south green", "LakePathRound", "lake path" },
	}
do
	Jobs[id].steps[1].label = want[1]
	addSteps(id, "GroundsCleanup", want[2], `Pick up the {want[3]}'s litter`)
	Jobs[id].steps[2].cellSize = 3 -- (the lots' litter jobs' spacing)
end

-- K4. The two rounds, a fourth stop each at the Auto Spa's counter (Config/Deliveries): four packages, so
-- the bike needs its basket and panniers, as Mr. Russo's Main Street Route does.
Jobs.LinenRoundFour = routeJob("LinenRoundFour", {
	displayName = "Linen Round: Four Stops",
	work = "a linen round",
	done = "the round",
	order = 162,
	pending = LEVEL_14_WAITS,
	pickupName = "Brightwater Linen's counter",
	tool = "ShoppingBag",
})
Jobs.CollectionRouteFour = routeJob("CollectionRouteFour", {
	displayName = "Laundry Collection: Four Stops",
	work = "a laundry collection",
	done = "the collection",
	order = 163,
	pending = LEVEL_14_WAITS,
	pickupName = "Threads counter",
	tool = "ShoppingBag",
})

-- K5. The bike lanes (Mrs. Bennett; Julie, 2026-12-25: "lets add the 2 smallest painting jobs to level 13
-- and the other 2 to 14."): Level 13's painting (J8) on the two stretches of bike lane no driveway
-- crosses, in front of Town Hall and along Commerce Park (Config/PaintedGround): the green, then the
-- white line at its edge. Only the painted stretch closes (Config/WorkBarriers), and riders pass in
-- the road. `level` and `pending`: its own; `wash`: the lane's grime comes off first, with the pressure washer
-- (Config/PaintedGround's first coat); `line`: a white line at its edge.
local function bikeLane(id: string, want: { [string]: any })
	Jobs[id] = commercial("FencePainting", {
		id = id,
		displayName = `Bike Lane Painting: {want.street}`,
		work = "bike lane painting",
		done = "the bike lane",
		place = `{want.street}, Westbridge`,
		order = want.order,
		unlockLevel = want.level,
		pending = want.pending,
		pay = want.pay,
		xp = want.xp,
		skills = { PropertyMaintenance = want.skill, CustomerService = 10 },
		estimatedSeconds = want.seconds,
		minSeconds = want.min,
	})
	local rolled = Jobs[id].steps[1]
	rolled.surface = "Painted"
	rolled.reach = 1.4
	rolled.ahead = 3
	local line = table.clone(rolled)
	rolled.label, rolled.tool, rolled.cellSize = "Paint the green", "GreenRoller", 1.65
	line.label, line.tool, line.cellSize = "Paint the white line", "WhiteRoller", 1.8
	local steps: { Step } = {}
	if want.wash then
		local wash = table.clone(Jobs.PressureWashing.steps[1])
		wash.label, wash.surface, wash.cellSize = "Wash the bike lane", "Painted", 2.6
		table.insert(steps, wash)
	end
	table.insert(steps, rolled)
	if want.line then
		table.insert(steps, line)
	end
	Jobs[id].steps = steps
	Jobs[id].lasting = false -- (as J8: the paint is the map's)
end
for id, want in
	{
		CommerceBikeLanePainting = {
			order = 164,
			street = "Commerce Way",
			pay = 190,
			xp = 150,
			skill = 75,
			seconds = 90,
			min = 40,
		},
		GatewayBikeLanePainting = {
			order = 165,
			street = "Gateway Drive",
			pay = 220,
			xp = 165,
			skill = 90,
			seconds = 105,
			min = 45,
		},
	} :: { [string]: { any } }
do
	want.level, want.pending, want.line = 14, LEVEL_14_WAITS, true
	bikeLane(id, want)
end

-- K6. The two homes: Level 13's yard and driveway, then the back fence's weathered boards painted, the
-- side toward the house (Config/WorkSites `fence`). A brush, as on Maplewood's picket fences, at the
-- same rate.
Jobs.WillowYardFenceOne = commercial("GroundsMowing", {
	id = "WillowYardFenceOne",
	displayName = "Yard, Driveway and Fence: 1 Willow Crescent",
	work = "yard care, driveway washing and fence painting",
	done = "the yard, the driveway and the fence",
	place = "1 Willow Crescent, Westbridge",
	order = 166,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 315,
	xp = 225,
	skills = { Landscaping = 45, PropertyMaintenance = 70, Cleaning = 10, CustomerService = 10 },
	estimatedSeconds = 150,
	minSeconds = 60,
})
Jobs.WillowYardFenceTwo = commercial("GroundsMowing", {
	id = "WillowYardFenceTwo",
	displayName = "Yard, Driveway and Fence: 2 Willow Crescent",
	work = "yard care, driveway washing and fence painting",
	done = "the yard, the driveway and the fence",
	place = "2 Willow Crescent, Westbridge",
	order = 167,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 315,
	xp = 225,
	skills = { Landscaping = 45, PropertyMaintenance = 75, Cleaning = 5, CustomerService = 10 },
	estimatedSeconds = 150,
	minSeconds = 60,
})
for id, want in
	{
		WillowYardFenceOne = { "WillowYardDriveOne", "WillowFenceOne" },
		WillowYardFenceTwo = { "WillowYardDriveTwo", "WillowFenceTwo" },
	}
do
	Jobs[id].steps = copySteps(Jobs[want[1]].steps)
	addSteps(id, "FencePainting", want[2], "Paint the back fence")
	local painted = Jobs[id].steps[#Jobs[id].steps]
	painted.surface = "Boards"
	painted.cellSize = 1.15 -- (a brush's stroke wide: about 130 patches over the fence)
end

-- K7. Mr. Delgado's Fleet Wash Route: Commerce Park's companies hired the Spa for the vans and trucks
-- standing there. Five vehicles, one stop after another (Config/WorkSites `vehicles`), each soaped,
-- rinsed and polished before the next, unlike a detail, which does all its cars a pass at a time.
Jobs.FleetWashRoute = commercial("CarWash", {
	id = "FleetWashRoute",
	displayName = "Fleet Wash Route",
	work = "a fleet wash round",
	done = "the fleet wash",
	place = "Commerce Park, Westbridge",
	order = 168,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 345,
	xp = 245,
	skills = { AutomotiveCare = 140, CustomerService = 15 },
	estimatedSeconds = 165,
	minSeconds = 70,
})
local function roundSteps(jobId: string): { Step }
	local wash = Jobs[jobId].steps
	local verbs = { "Soap", "Rinse", "Polish" }
	local steps: { Step } = {}
	for _, site in WorkSites.LIST do
		for v, vehicle in if site.jobId == jobId then site.vehicles or {} else {} do
			local first = #steps + 1
			for i, from in wash do
				local step = table.clone(from)
				step.label = `{verbs[i]} {vehicle.name}`
				-- (played 2026-12-27) the sponge and cloth reach farther here, though not as far as the hose:
				-- the middle of a van's windshield is behind its nose, and a car's 3.2 studs only got there
				-- with the player pressed dead straight against it. (The Car Detailing Kit's 4 stays better.)
				if from.tool ~= "Hose" then
					step.reach = 3.8
				end
				step.vehicle = v
				step.spots = vehicle.spots
				step.sameSpotsAs = if from.sameSpotsAs then first else nil
				table.insert(steps, step)
			end
		end
	end
	return steps
end
Jobs.FleetWashRoute.steps = roundSteps("FleetWashRoute")

-- K9. The first three forklift jobs (section 6 of the plan; Julie, 2026-12-26): for certified operators,
-- all three indoors, and nothing in them the course didn't teach. They take nobody's place. Priced with two
-- of the framework's factors, the qualification and the vehicle.
local FORKLIFT_WAITS: boolean? = if Levels.LEVEL_14 and Levels.FORKLIFTS then nil else true
local function forkliftJob(t: any): JobDef
	return {
		id = t.id,
		displayName = t.displayName,
		nameAlone = true,
		work = t.work,
		done = t.done,
		order = t.order,
		unlockLevel = 14,
		pending = FORKLIFT_WAITS,
		pay = t.pay,
		xp = t.xp,
		skills = { Logistics = t.logistics, CustomerService = 10 },
		estimatedSeconds = t.seconds,
		minSeconds = t.minSeconds,
		completionThreshold = 1,
		tipFrom = "Neatness",
		lasting = false,
		credential = "ForkliftOperator",
		after = t.after,
		pallets = t.pallets,
		steps = {
			{
				label = t.label,
				kind = "Forklift",
				tool = "Hands",
				surface = "Pallets",
				cellSize = 0,
				coverage = 0,
				reach = 0,
				ahead = 0,
				maxPerSecond = 1,
			},
		},
	}
end
-- Mr. Ortiz's two are in different aisles, so two operators there keep out of each other's way.
Jobs.ProducePutAway = forkliftJob({
	id = "ProducePutAway",
	displayName = "Put the Delivery Away",
	work = "putting a delivery away by forklift",
	done = "the delivery",
	label = "Put the delivery away",
	order = 169,
	pay = 375,
	xp = 285,
	logistics = 150,
	seconds = 180,
	minSeconds = 60,
	pallets = {
		building = "Produce",
		load = {
			{ pallet = "Apples", at = "Dock 1 north" },
			{ pallet = "Greens", at = "Dock 1 south" },
			{ pallet = "Oranges", at = "Dock 2 north" },
			{ pallet = "Lemons", at = "Dock 2 south" },
		},
		tasks = {
			{ pallet = "Apples", to = "Rack A floor", say = "Put the apples under rack A" },
			{ pallet = "Greens", to = "Rack B floor", say = "Put the greens under rack B" },
			{ pallet = "Oranges", to = "Rack A shelf 1", say = "Put the oranges up on rack A" },
			{ pallet = "Lemons", to = "Rack B shelf 1", say = "Put the lemons up on rack B" },
		},
	},
})
Jobs.ProduceBringOut = forkliftJob({
	id = "ProduceBringOut",
	displayName = "Bring Out the Orders",
	work = "bringing orders out by forklift",
	done = "the order run",
	label = "Bring out the orders",
	order = 170,
	pay = 375,
	xp = 285,
	logistics = 150,
	seconds = 180,
	minSeconds = 60,
	pallets = {
		building = "Produce",
		load = {
			{ pallet = "Order 1", at = "Rack C floor" },
			{ pallet = "Order 2", at = "Rack D floor" },
			{ pallet = "Order 3", at = "Rack C shelf 1" },
			{ pallet = "Order 4", at = "Rack D shelf 1" },
		},
		tasks = {
			{ pallet = "Order 1", to = "Dock 2 north", say = "Bring order 1 to dock 2" },
			{ pallet = "Order 2", to = "Dock 2 south", say = "Bring order 2 to dock 2" },
			{ pallet = "Order 3", to = "Dock 3 north", say = "Bring order 3 to dock 3" },
			{ pallet = "Order 4", to = "Dock 3 south", say = "Bring order 4 to dock 3" },
		},
	},
})
-- The tightest of the three (T&L's fit check), so it comes after one at Westbridge Produce.
Jobs.JunctionCrossDock = forkliftJob({
	id = "JunctionCrossDock",
	displayName = "Receive and Send Out",
	work = "moving freight by forklift",
	done = "the freight",
	label = "Move the freight",
	order = 171,
	pay = 315,
	xp = 245,
	logistics = 125,
	seconds = 150,
	minSeconds = 50,
	after = { "ProducePutAway", "ProduceBringOut" },
	pallets = {
		building = "Junction",
		load = {
			{ pallet = "New freight", at = "Receiving" },
			{ pallet = "Dock 3's freight", at = "Rack B shelf 1 west" },
			{ pallet = "Dock 4's freight", at = "Rack B shelf 1 east" },
		},
		tasks = {
			{ pallet = "New freight", to = "Rack A shelf 1", say = "Put the new freight up on rack A" },
			{ pallet = "Dock 3's freight", to = "Outbound dock 3", say = "Bring dock 3's freight down" },
			{ pallet = "Dock 4's freight", to = "Outbound dock 4", say = "Bring dock 4's freight down" },
		},
	},
})

-- K8. What each takes the place of. (The two bike lanes are extra.)
for id, bigger in
	{
		CommercialMotorsInside = "CommercialMotorsCare",
		CollisionInside = "CollisionCare",
		AutoServiceInside = "AutoServiceCare",
		EconomyInside = "EconomyCare",
		PremierInside = "PremierCare",
		AcademyInside = "AcademyCare",
		StarLaundryGrounds = "StarLaundryYards",
		BrightwaterGrounds = "BrightwaterYards",
		LakesideGrounds = "LakesideYards",
		EventLawnSouthwest = "EventLawnWest",
		EventLawnSoutheast = "EventLawnEast",
		SouthGreen = "SouthGreenLake",
		LinenRound = "LinenRoundFour",
		LinenDelivery = "LinenRoundFour",
		CollectionRoute = "CollectionRouteFour",
		GarmentCollection = "CollectionRouteFour",
		WillowYardDriveOne = "WillowYardFenceOne",
		WillowYardDriveTwo = "WillowYardFenceTwo",
		ContractDetail = "FleetWashRoute",
	}
do
	Jobs[id].outgrownBy = bigger
end

-- K10. Six gardens, three at Level 13 and three at 14 (docs/gameplay/LANDSCAPING_AND_CAR_CARE_JOBS.md section 2; Julie,
-- 2026-12-27: "we need more landscaping 13 on"; the list approved 2026-12-28). None mows, and they replace nothing. The
-- beds (Config/Beds) are planted already, so weeds stand among the plants, new ones go where the soil is bare, and the
-- dry soil is watered. By hand, plant by plant (BY_HAND), and led from bed to bed. Timed in Studio on 2026-12-29, and
-- open since (Julie: "Yes, open them").
local function garden(id: string, def: { [string]: any })
	Jobs[id] = commercial("GroundsGardening", {
		id = id,
		displayName = def.name,
		work = def.work,
		done = def.done,
		place = def.place,
		order = def.order,
		unlockLevel = def.level,
		pending = if def.level >= 14 then LEVEL_14_WAITS else nil,
		pay = def.pay,
		xp = def.xp,
		skills = def.skills,
		estimatedSeconds = def.seconds,
		minSeconds = def.minSeconds,
	})
	Jobs[id].steps = {}
	Jobs[id].led = true
end
-- One kind of garden work ("Weed", "Plant" or "Water") at the job's own beds, or at the place `from`. `cell`: how far
-- apart the spots are; `share`: of them, how many get one. `planted`: waters what that step planted.
local function gardenStep(
	id: string,
	kind: string,
	label: string,
	from: string?,
	cell: number,
	share: number?,
	planted: number?
)
	for _, step in copySteps(Jobs.GroundsGardening.steps) do
		if step.kind == kind then
			step.label, step.from = label, from
			step.cellSize, step.coverage = cell, share or 1
			step.pace = BY_HAND[kind]
			step.sameSpotsAs = planted
			table.insert(Jobs[id].steps, step)
		end
	end
end
garden("HerbGardenCare", {
	name = "Herb Garden Care",
	work = "herb garden work",
	done = "the herb garden",
	place = "The Copper Spoon, Commerce Park",
	level = 13,
	order = 190,
	seconds = 90,
	minSeconds = 25,
	pay = 190,
	xp = 150,
	skills = { Landscaping = 75, CustomerService = 10 },
})
gardenStep("HerbGardenCare", "Weed", "Weed the raised beds", nil, 2, 0.75)
gardenStep("HerbGardenCare", "Plant", "Plant the new herbs", "HerbGardenGaps", 2)
Jobs.HerbGardenCare.steps[2].plants = { "Catmint", "Salvia" } -- (what the beds' own herbs are)
gardenStep("HerbGardenCare", "Water", "Water the new herbs", "HerbGardenGaps", 2, 1, 2)
gardenStep("HerbGardenCare", "Water", "Water the rest", "HerbGardenWater", 3)
garden("CommonsFlowerBeds", {
	name = "Commons Flower Beds",
	work = "flower bed work",
	done = "the Commons' flower beds",
	place = "Westbridge Commons",
	level = 13,
	order = 191,
	seconds = 135,
	minSeconds = 35,
	pay = 280,
	xp = 205,
	skills = { Landscaping = 115, CustomerService = 10 },
})
gardenStep("CommonsFlowerBeds", "Weed", "Weed all eight beds", nil, 1.5, 0.8)
gardenStep("CommonsFlowerBeds", "Water", "Water all eight beds", nil, 1.5)
garden("DealershipGardens", {
	name = "Dealership Gardens",
	work = "flower bed work",
	done = "the front beds",
	place = "Economy Motors, Motor Row",
	level = 13,
	order = 192,
	seconds = 105,
	minSeconds = 25,
	pay = 220,
	xp = 165,
	skills = { Landscaping = 90, CustomerService = 10 },
})
gardenStep("DealershipGardens", "Weed", "Weed Economy's front beds", nil, 2, 1)
gardenStep("DealershipGardens", "Plant", "Plant the new flowers", "EconomyBedGaps", 2)
gardenStep("DealershipGardens", "Water", "Water the new flowers", "EconomyBedGaps", 2, 1, 2)
gardenStep("DealershipGardens", "Weed", "Weed Premier's front beds", "PremierBeds", 2, 0.5)
gardenStep("DealershipGardens", "Water", "Water Premier's front beds", "PremierBeds", 2.4)
garden("WelcomeSignGarden", {
	name = "Welcome Sign Garden",
	work = "flower bed work",
	done = "the welcome sign's garden",
	place = "Welcome to Westbridge sign",
	level = 14,
	order = 193,
	seconds = 120,
	minSeconds = 35,
	pay = 250,
	xp = 185,
	skills = { Landscaping = 100, CustomerService = 10 },
})
gardenStep("WelcomeSignGarden", "Plant", "Plant flowers by the sign", nil, 2)
gardenStep("WelcomeSignGarden", "Water", "Water the new flowers", nil, 2, 1, 1)
gardenStep("WelcomeSignGarden", "Water", "Water the rest", "WelcomeSignFront", 1.8)
gardenStep("WelcomeSignGarden", "Weed", "Weed the bridge's four beds", "BridgeBeds", 1)
garden("CommerceWayBeds", {
	name = "Commerce Way Beds",
	work = "flower bed work",
	done = "the front garden",
	place = "Motor Row Collision & Recovery",
	level = 14,
	order = 194,
	seconds = 105,
	minSeconds = 30,
	pay = 220,
	xp = 165,
	skills = { Landscaping = 90, CustomerService = 10 },
})
gardenStep("CommerceWayBeds", "Weed", "Weed both shops' front beds", nil, 2, 0.5)
gardenStep("CommerceWayBeds", "Water", "Water both front beds", nil, 2.2)
addSteps("CommerceWayBeds", "LeafBlowing", "CommerceBirchLeaves", "Blow the leaves by the birches")
-- (its first step is the leaves, so it works like a leaf job)
Jobs.CreekTrailLeaves = commercial("LeafBlowing", {
	id = "CreekTrailLeaves",
	displayName = "Creek Trail Leaves",
	work = "leaf clearing and garden work",
	done = "the creek trail",
	place = "Maple Creek Trail, Westbridge",
	order = 195,
	unlockLevel = 14,
	pending = LEVEL_14_WAITS,
	pay = 250,
	xp = 185,
	skills = { Landscaping = 80, Cleaning = 20, CustomerService = 10 },
	estimatedSeconds = 120,
	minSeconds = 50,
})
Jobs.CreekTrailLeaves.led = true
Jobs.CreekTrailLeaves.steps[1].label = "Blow the leaves off the trail"
Jobs.CreekTrailLeaves.steps[1].coverage = 0.9
addSteps("CreekTrailLeaves", "GroundsCleanup", "CreekTrailLitter", "Pick up the litter beside it")
Jobs.CreekTrailLeaves.steps[2].cellSize = 3
-- (in Studio, 2026-12-29: 110 s of its 120 with 51 to water, 130 s with 61)
gardenStep("CreekTrailLeaves", "Water", "Water the trail's flowers", "CreekTrailFlowers", 0.65, 0.6)

-- L. (docs/gameplay/DOG_WALKING_PLAN.md; Julie, 2026-12-26: "level 10 is good and approved. we could have the
-- same level 11- 2 dogs, level 13- 3 dogs", and the dogs and owners on 2026-12-27) Dog walks from Level 10
-- on: collect the dogs, stand still at their favorite places in any order (Util/DogOuting), take each home.
-- Whose dogs and where: Config/DogWalks.WALKS. `pending` until Levels.DOG_WALKS. Every time here is the plan's
-- estimate, and the pay and XP are the framework's for it, but for the Four-Dog Walk's XP: held at 215, the
-- most a Maplewood job may give for its time beside Westbridge's. Each is timed in Studio before it opens.
local DOG_WALKS_WAIT: boolean? = if Levels.DOG_WALKS then nil else true
local function dogWalk(
	id: string,
	t: {
		displayName: string,
		work: string,
		done: string,
		order: number,
		unlockLevel: number,
		dogs: number,
		pay: number,
		xp: number,
		animalCare: number,
		seconds: number,
		minSeconds: number,
	}
): JobDef
	local skills = { AnimalCare = t.animalCare, CustomerService = 10 }
	local function part(label: string, route: any, reach: number): Step
		return {
			label = label,
			kind = "Stop",
			tool = "Leash",
			surface = "Route",
			route = route,
			inOrder = true,
			cellSize = 0,
			coverage = 0,
			reach = reach,
			ahead = 0,
			maxPerSecond = 1,
		}
	end
	local places = part("Favorite places", "Places", 7)
	places.inOrder = nil
	places.stand = true
	places.threshold = 0.5
	places.moveOnLabel = "Take them home  ›"
	places.hint = "All but one place: 10% tip  ·  every place: 20%"
	return {
		id = id,
		displayName = t.displayName,
		work = t.work,
		done = t.done,
		order = t.order,
		unlockLevel = t.unlockLevel,
		pending = DOG_WALKS_WAIT,
		pay = t.pay,
		xp = t.xp,
		skills = skills,
		estimatedSeconds = t.seconds,
		minSeconds = t.minSeconds,
		completionThreshold = 1,
		tipFrom = "Places",
		lasting = false,
		pack = {
			{
				level = t.unlockLevel,
				dogs = t.dogs,
				pay = t.pay,
				xp = t.xp,
				estimatedSeconds = t.seconds,
				skills = skills,
			},
		},
		steps = {
			part(if t.dogs == 2 then "Collect the other dog" else "Collect the other dogs", "Collect", 7),
			places,
			part("Take the dogs home", "Back", 6),
		},
	}
end

Jobs.FourDogWalk = dogWalk("FourDogWalk", {
	displayName = "Four-Dog Walk",
	work = "a walk with four dogs",
	done = "the four dogs' walk",
	order = 172,
	unlockLevel = 10,
	dogs = 4,
	pay = 405, -- (Julie, 2027-01-01) by the time: it was $375 and 215 for 180 s
	xp = 230,
	animalCare = 165,
	seconds = 195,
	minSeconds = 80,
})
Jobs.LakeDogWalk = dogWalk("LakeDogWalk", {
	displayName = "Lake Dog Walk",
	work = "a dog walk round the lake",
	done = "the walk round the lake",
	order = 173,
	unlockLevel = 11,
	dogs = 2,
	pay = 375, -- (Julie, 2027-01-01) by the time: it was $345 and 245 for 165 s
	xp = 265,
	animalCare = 150,
	seconds = 180,
	minSeconds = 70,
})
Jobs.NeighborhoodDogWalk = dogWalk("NeighborhoodDogWalk", {
	displayName = "Neighborhood Dog Walk",
	work = "a dog walk around the neighborhood",
	done = "the neighborhood walk",
	order = 174,
	unlockLevel = 13,
	dogs = 3,
	pay = 345,
	xp = 245,
	animalCare = 140,
	seconds = 165,
	minSeconds = 70,
})
-- From Level 10 the Four-Dog Walk takes the place of today's two; younger players keep theirs.
Jobs.DogWalking.outgrownBy = "FourDogWalk"
Jobs.GroupDogWalk.outgrownBy = "FourDogWalk"

-- M. (Level 15: docs/gameplay/LEVEL_15_IDEAS.md; Julie, 2026-12-26 and 27) `pending` until Levels.LEVEL_15, the
-- one switch. The four single jobs' times are measured in Studio, and their pay and XP are the framework's for
-- them (Julie, 2026-12-28). The ones with windows, leaves or litter are `led`.
local LEVEL_15_WAITS: boolean? = if Levels.LEVEL_14 and Levels.LEVEL_15 then nil else true
-- (Level 16: docs/gameplay/LEVEL_16_PLAN.md) and Level 16's, until Levels.LEVEL_16.
local LEVEL_16_WAITS: boolean? = if not LEVEL_15_WAITS and Levels.LEVEL_16 then nil else true
-- A job's switch by its level, for the lists that go on past the last one (17 up: no switch yet).
local function waitsAt(level: number): boolean?
	return if level <= 13
		then LEVEL_13_WAITS
		elseif level == 14 then LEVEL_14_WAITS
		elseif level == 15 then LEVEL_15_WAITS
		elseif level == 16 then LEVEL_16_WAITS
		else true
end

-- K5b. Three more bike lanes (Julie, 2026-12-31: "approve the bike lanes and the jobs"; docs/gameplay/
-- BIKE_LANES_AND_RESTAURANT_ROW_JOBS.md), one at 16, at 18 and at 19. The times are estimates until each is played
-- in Studio; a pay that comes out differently goes to Julie first.
for id, want in
	{
		MarketBikeLanePainting = {
			order = 222,
			level = 16,
			street = "Market Street",
			wash = true,
			pay = 220,
			xp = 165,
			skill = 90,
			seconds = 105,
			min = 45,
		},
		NorthAvenueBikeLanePainting = {
			order = 223,
			level = 18,
			street = "North Avenue",
			pay = 250,
			xp = 170,
			skill = 100,
			seconds = 120,
			min = 50,
		},
		BoulevardBikeLanePainting = {
			order = 224,
			level = 19,
			street = "Westbridge Boulevard",
			wash = true,
			line = true,
			pay = 405,
			xp = 280,
			skill = 165,
			seconds = 195,
			min = 85,
		},
	} :: { [string]: { any } }
do
	want.pending = waitsAt(want.level)
	bikeLane(id, want)
end

-- M1. Ms. Tran's club plaza ("yes lets move ms trans to 15"): the leaves under its four trees and round its
-- flower bed, then the litter on the rest. It takes no older job's place.
Jobs.ClubPlazaCare = commercial("LeafBlowing", {
	id = "ClubPlazaCare",
	displayName = "Club Plaza Care",
	work = "leaf clearing and litter cleanup",
	done = "the club plaza",
	order = 175,
	unlockLevel = 13, -- (planned for 15; Julie's job moves, 2026-12-29)
	pending = LEVEL_13_WAITS,
	pay = 155,
	xp = 130,
	skills = { Landscaping = 25, Cleaning = 40, CustomerService = 10 },
	estimatedSeconds = 75,
	minSeconds = 30,
})
Jobs.ClubPlazaCare.led = true
Jobs.ClubPlazaCare.steps[1].label = "Blow the plaza's leaves into the piles"
addSteps("ClubPlazaCare", "GroundsCleanup", "ClubPlazaLitter", "Pick up the plaza's litter")
Jobs.ClubPlazaCare.steps[2].cellSize = 3

-- M2. Town Hall's bigger job (Julie: "leaves, mowing, all windows that you can reach", then "no all the ground
-- floor windows"): its lawn, as it is, the forecourt's leaves, and all 20 windows on the ground floor, with a
-- pole 3 longer (Config/Windows `longer`). It's held farther out too, over the beds: a whole window is in reach
-- from its middle, 2.5 studs from the glass or 6.
Jobs.TownHallCare = commercial("GroundsMowing", {
	id = "TownHallCare",
	displayName = "Lawn, Leaves and All 20 Windows",
	work = "lawn mowing, leaf clearing and window cleaning",
	done = "the lawn, the leaves and the windows",
	order = 176,
	unlockLevel = 15,
	pending = LEVEL_15_WAITS,
	pay = 470,
	xp = 320,
	skills = { Landscaping = 70, Cleaning = 65, PropertyMaintenance = 55, CustomerService = 10 },
	estimatedSeconds = 225,
	minSeconds = 95,
})
Jobs.TownHallCare.led = true
-- once it's done, nobody does the same leaves or windows again that visit
Jobs.TownHallCare.quiets = { "TownHallGrounds", "TownHallInside" }
addSteps(
	"TownHallCare",
	"LeafBlowing",
	"TownHallForecourtLeaves",
	"Blow the forecourt's leaves into the piles"
)
addSteps("TownHallCare", "WindowCleaning", "TownHallAllWindows", "Wash all 20 windows")
for _, step in Jobs.TownHallCare.steps do
	if step.surface == "Window" then
		step.ahead = 4.25
	end
end

-- M3. The neighborhood walk with Ms. Young's Skip, a fourth dog (docs/gameplay/DOG_WALKING_PLAN.md).
Jobs.BigNeighborhoodWalk = dogWalk("BigNeighborhoodWalk", {
	displayName = "Big Neighborhood Walk",
	work = "a big dog walk around the neighborhood",
	done = "the big neighborhood walk",
	order = 177,
	unlockLevel = 15,
	dogs = 4,
	pay = 470,
	xp = 320,
	animalCare = 190,
	seconds = 225,
	minSeconds = 90,
})
Jobs.BigNeighborhoodWalk.pending = if Levels.DOG_WALKS then LEVEL_15_WAITS else true

-- M4. Mr. Delgado's round with a sixth stop, Junction's 18-wheeler at its dock.
Jobs.FleetWashRouteSix = commercial("CarWash", {
	id = "FleetWashRouteSix",
	displayName = "Fleet Wash Route: Six Stops",
	work = "a fleet wash round",
	done = "the fleet wash",
	place = "Commerce Park, Westbridge",
	order = 178,
	unlockLevel = 15,
	pending = LEVEL_15_WAITS,
	pay = 375,
	xp = 265,
	skills = { AutomotiveCare = 150, CustomerService = 15 },
	estimatedSeconds = 180,
	minSeconds = 75,
})
Jobs.FleetWashRouteSix.steps = roundSteps("FleetWashRouteSix")

-- M5. The big lawns (Julie, 2026-12-26: "we can start doing full grounds mowing at the bandstand the maplewood
-- trails and any other large grassy area"; the figures are the approved list's, 2026-12-28, until they're timed in
-- Studio). World counted the lawns. Ms. Tran's bandstand: the lawns either side of it (Config/WorkSites), its
-- floor swept (Config/Floors), and the litter all the way round the gravel path (Config/Grounds).
Jobs.BandstandLawns = commercial("GroundsMowing", {
	id = "BandstandLawns",
	displayName = "Bandstand Lawns",
	work = "lawn mowing, sweeping and litter pickup",
	done = "the bandstand",
	order = 184,
	unlockLevel = 15,
	pending = LEVEL_15_WAITS,
	pay = 375,
	xp = 265,
	skills = { Landscaping = 95, Cleaning = 55, CustomerService = 10 },
	estimatedSeconds = 180,
	minSeconds = 75,
})
Jobs.BandstandLawns.led = true
Jobs.BandstandLawns.steps[1].label = "Mow both lawns"
addSteps("BandstandLawns", "FloorSweeping", "BandstandFloor", "Sweep the bandstand")
Jobs.BandstandLawns.steps[2].coverage = 0.6 -- (a small floor, as the inside jobs')
addSteps("BandstandLawns", "GroundsCleanup", "BandstandPath", "Pick up the gravel path's litter")
Jobs.BandstandLawns.steps[3].cellSize = 2.7 -- (3 on the event lawns' part of it. Under 2.67 the path has two rows: 255 s)
-- Mr. Collins's grounds: the Community Center's litter, before the mower; its front and north lawns; all four of its
-- flower beds, as in Full Grounds Gardening (whose last level is 14); and the leaves off the forecourt and the walk
-- beside it. The litter and the leaves are his older jobs', where those are done. (Executive Development, 2026-12-28:
-- the pay stays, with work until the time fits it.) Maplewood's XP is held back, as for the front yards below.
Jobs.CommunityCenterGrounds = commercial("GroundsMowing", {
	id = "CommunityCenterGrounds",
	displayName = "Community Center Grounds",
	work = "lawn mowing and garden work",
	done = "the lawns, the flower beds and the walks",
	startWords = "litter first, then mowing",
	place = "Maplewood Community Center",
	order = 185,
	unlockLevel = 15,
	pending = LEVEL_15_WAITS,
	pay = 470,
	xp = 260,
	skills = { Landscaping = 175, Cleaning = 15, CustomerService = 10 },
	estimatedSeconds = 225,
	minSeconds = 95,
})
Jobs.CommunityCenterGrounds.led = true
Jobs.CommunityCenterGrounds.replants = { "GroundsGardening", "CenterGardening" }
Jobs.CommunityCenterGrounds.steps[1].label = "Mow the front and north lawns"
addSteps("CommunityCenterGrounds", "CenterGardening", "CenterGardening", "Pull the weeds")
addSteps("CommunityCenterGrounds", "GroundsCleanup", "GroundsCleanup", "Pick up the lawn's litter", true)
Jobs.CommunityCenterGrounds.steps[1].cellSize = 2.1 -- (the litter: 4 in the older job)
-- (timed in Studio 2026-12-29: 163 s of its 225) The beds by hand, as Westbridge's, if not as slowly: at walking speed
-- a player ran ahead of what the server takes, and marks came back. (202 to 204 s with the beds a little quicker, 2.5,
-- 4, 3.4 and 4.4 a second, the litter 2.5 apart and 0.55 of the leaves.) (Julie, 2026-12-31) The weeds at once, as
-- everywhere else: they come out only as fast as the server takes them now (WorkController canPick).
for _, step in Jobs.CommunityCenterGrounds.steps do
	step.pace = ({ Leaves = 3.5, Plant = 3, Water = 3.8 })[step.kind] or step.pace
end
addSteps("CommunityCenterGrounds", "LeafBlowing", "LeafBlowing", "Clear the leaves from the walks")
Jobs.CommunityCenterGrounds.steps[7].coverage = 0.8

-- The next two, at Level 16 (the approved list's figures). Each begins with
-- the leaves under its trees, for the same reason, and ends with its path's litter. Ms. Tran's trail west of the
-- bridge, and Mrs. Foster's green at the end of Main Street, whose XP is held back.
Jobs.TrailGrounds = commercial("GroundsMowing", {
	id = "TrailGrounds",
	displayName = "Trail Grounds",
	work = "leaf clearing and lawn mowing",
	done = "the trail west of the bridge",
	startWords = "leaves first, then mowing",
	place = "Maple Creek Trail, Westbridge",
	order = 203,
	unlockLevel = 16,
	pending = LEVEL_16_WAITS,
	pay = 375,
	xp = 265,
	skills = { Landscaping = 125, Cleaning = 25, CustomerService = 10 },
	estimatedSeconds = 180,
	minSeconds = 80,
})
Jobs.TheGreen = commercial("GroundsMowing", {
	id = "TheGreen",
	displayName = "The Green",
	work = "leaf clearing and lawn mowing",
	done = "the green",
	startWords = "leaves first, then mowing",
	place = "The green, Main Street",
	order = 204,
	unlockLevel = 16,
	pending = LEVEL_16_WAITS,
	pay = 405,
	xp = 230,
	skills = { Landscaping = 155, Cleaning = 10, CustomerService = 10 },
	estimatedSeconds = 195,
	minSeconds = 85,
})
for id, want in
	{
		TrailGrounds = {
			"TrailTreeLeaves",
			"Mow along the trail",
			"TrailWestLitter",
			"Pick up the trail's litter",
		},
		TheGreen = {
			"GreenTreeLeaves",
			"Mow the whole green",
			"GreenPathLitter",
			"Pick up the footpath's litter",
		},
	}
do
	Jobs[id].led = true
	Jobs[id].steps[1].label = want[2]
	addSteps(id, "LeafBlowing", want[1], "Blow the trees' leaves", true)
	addSteps(id, "GroundsCleanup", want[3], want[4])
	Jobs[id].steps[3].cellSize = 3 -- (the paths' spacing, as the event lawns')
end

-- M6. The Community Center, mixed (Julie, 2026-12-27: "you can sweep wipe down the counters and chairs and then
-- clean windows but all the windows on the front not just two. or you can sweep. pressure clean and wipe down the
-- tables and chairs. you can mix it up and add to over the next few levels"; the four and their figures approved
-- 2026-12-28, docs/gameplay/JOB_LIST_BY_LEVEL.md section 2). One a level from 15, the wiping before the sweep, the
-- sweep before the work outside. The rooms are Config/Floors'; outside, each is worked where Mr. Collins's older job
-- of that kind is (`from` its id). Their XP is held back, as Maplewood's. Levels 17 and 18 have no switch yet.
local function center(id: string, def: { [string]: any })
	local job = commercial("FloorSweeping", {
		id = id,
		displayName = def.name,
		work = def.work,
		done = def.done,
		startWords = def.startWords,
		place = "Maplewood Community Center",
		order = def.order,
		unlockLevel = def.level,
		pending = waitsAt(def.level),
		pay = def.pay,
		xp = def.xp,
		skills = def.skills,
		estimatedSeconds = def.seconds,
		minSeconds = def.minSeconds,
	})
	job.led = true
	job.steps[1].label = def.sweep
	Jobs[id] = job
end
-- Desks and chairs wiped, before step `at`: the job's own room's, or those at the place `from`. In the classroom
-- the cloth reaches over a desk's near chair to the far one: the way between the rows is only 2 wide.
local function wipeDown(id: string, at: number, label: string, from: string?)
	table.insert(
		Jobs[id].steps,
		at,
		{
			label = label,
			kind = "Wipe",
			tool = "DustCloth",
			surface = "Fixture",
			from = from,
			cellSize = 0.8, -- (as the truck stop's counters)
			coverage = 1,
			reach = 3,
			ahead = if (from or id) == "CenterClassroom" then 3 else 1.4,
			pace = 3,
			maxPerSecond = 4,
		} :: Step
	)
end
center("CenterLobbyWindows", {
	name = "Lobby and Front Windows",
	work = "wiping down, sweeping and window cleaning",
	done = "the lobby and the front windows",
	startWords = "test room first",
	sweep = "Sweep the lobby",
	level = 15,
	order = 186,
	seconds = 180,
	minSeconds = 75,
	pay = 375,
	xp = 215,
	skills = { Cleaning = 120, PropertyMaintenance = 30, CustomerService = 10 },
})
wipeDown("CenterLobbyWindows", 1, "Wipe the test room's desks and chairs", "CenterTestRoom")
wipeDown("CenterLobbyWindows", 2, "Wipe the front desk and bench", "CenterLobbyDesk")
-- (118 s of its 180 in Studio, 2026-12-29, at the others' 0.8 and a sweep of 0.4: a closer wipe and a fuller sweep)
Jobs.CenterLobbyWindows.steps[1].cellSize, Jobs.CenterLobbyWindows.steps[2].cellSize = 0.63, 0.63
Jobs.CenterLobbyWindows.steps[3].coverage = 0.9
addSteps("CenterLobbyWindows", "WindowCleaning", "WindowCleaning", "Wash all 8 front windows")
center("CenterClassroom", {
	name = "Classroom and Forecourt",
	work = "wiping down, sweeping and pressure washing",
	done = "the classroom and the forecourt",
	sweep = "Sweep the classroom",
	level = 16,
	order = 187,
	seconds = 120,
	minSeconds = 50,
	pay = 250,
	xp = 150,
	skills = { Cleaning = 70, PropertyMaintenance = 30, CustomerService = 10 },
})
wipeDown("CenterClassroom", 1, "Wipe the desks and chairs")
addSteps("CenterClassroom", "PressureWashing", "PressureWashing", "Wash the bricks out front")
center("CenterTestRoom", {
	name = "Test Room and Leaves",
	work = "wiping down, sweeping and leaf clearing",
	done = "the test room and the front walks",
	sweep = "Sweep the test room",
	level = 17,
	order = 188,
	seconds = 135,
	minSeconds = 60,
	pay = 280,
	xp = 165,
	skills = { Cleaning = 85, Landscaping = 30, CustomerService = 10 },
})
wipeDown("CenterTestRoom", 1, "Wipe the desks and chairs")
addSteps("CenterTestRoom", "LeafBlowing", "LeafBlowing", "Clear the leaves from the walks")
addSteps("CenterTestRoom", "GroundsCleanup", "GroundsCleanup", "Pick up the lawn's litter")
center("CenterOpenHouse", {
	name = "Open House",
	work = "getting the building ready",
	done = "the open house",
	startWords = "classroom first",
	sweep = "Sweep the lobby",
	level = 18,
	order = 189,
	seconds = 255,
	minSeconds = 110,
	pay = 530,
	xp = 290,
	skills = { Cleaning = 150, PropertyMaintenance = 65, CustomerService = 10 },
})
wipeDown("CenterOpenHouse", 1, "Wipe the classroom's desks and chairs", "CenterClassroom")
do
	local sweep = copySteps(Jobs.CenterClassroom.steps)[2]
	sweep.from = "CenterClassroom"
	table.insert(Jobs.CenterOpenHouse.steps, 2, sweep)
end
wipeDown("CenterOpenHouse", 3, "Wipe the front desk and bench", "CenterLobbyDesk")
addSteps("CenterOpenHouse", "WindowCleaning", "WindowCleaning", "Wash all 8 front windows")
addSteps("CenterOpenHouse", "PressureWashing", "PressureWashing", "Wash the bricks out front")
Jobs.CenterLobbyWindows.outgrownBy = "CenterOpenHouse"
Jobs.CenterOpenHouse.quiets = { "CenterClassroom" } -- (the same room twice in an evening)

-- M7. Whole properties, in stops (Config/Properties; docs/gameplay/LEVEL_15_IDEAS.md section 1). Willow Crescent's
-- nine front yards for Mr. Langford, three at a time, and Maplewood's eight for Mr. Collins, a street at a
-- time. Maplewood's XP is held back: a Westbridge job earns at least 10% more XP a minute than any there.
local function yards(id: string, def: { [string]: any })
	local job = commercial("GroundsMowing", {
		id = id,
		displayName = def.name,
		work = "lawn mowing",
		done = "the front yards",
		place = def.place,
		order = def.order,
		unlockLevel = 15,
		pending = LEVEL_15_WAITS,
		pay = def.pay,
		xp = def.xp,
		skills = { Landscaping = def.skill, Cleaning = 25, CustomerService = 10 },
		estimatedSeconds = def.seconds,
		minSeconds = def.minSeconds,
	})
	job.steps[1].label = def.label
	job.led = true
	job.stopOf = def.property
	job.quiets = def.quiets
	Jobs[id] = job
	-- (Julie, 2026-12-28: they keep their pay "and get more work, leaves and windows, until the time fits it")
	-- After the lawns, the leaves off each home's paving (Config/WorkSites `paving`) and its front windows. The
	-- windows are washed in one go, and dry clear by themselves: a wipe would be the whole street walked twice
	-- more, and longer than the pay is for.
	addSteps(id, "LeafBlowing", `{id}Leaves`, def.leaves)
	addSteps(id, "WindowCleaning", `{id}Windows`, "Wash the front windows")
	local steps = Jobs[id].steps
	table.remove(steps)
	steps[#steps].dries = true
	-- (what fits the time, by Studio 2026-12-29: the share of the leaves, how wide the mower cuts, and how far apart
	-- the windows' marks lie. Marks farther apart in the grass only made it slower: a pass took fewer rows with it.)
	steps[2].coverage = def.leafShare or steps[2].coverage
	steps[1].reach = def.cut or steps[1].reach
	steps[3].cellSize = def.paneCell or steps[3].cellSize
	if def.overBeds then
		-- from the lawn, over the flower beds (as at Town Hall). (Studio, 2026-12-29: from where the pin stands a player,
		-- up to 6.5 out, 4.25 left the last one just out of reach.)
		steps[#steps].ahead = 4.75
	end
end
-- The leaves' step, by what's paved (Config/WorkSites `paving`).
local WALKS = "Clear the leaves from the walks"
local WALKS_AND_DRIVES = "Clear the leaves from the walks and driveways"
yards("WillowYardsOneToThree", {
	property = "WillowCrescent",
	name = "Willow Crescent: Yards 1 to 3",
	label = "Mow the three front yards",
	leaves = WALKS_AND_DRIVES,
	leafShare = 0.25,
	place = "Willow Crescent, Westbridge",
	order = 179,
	seconds = 150,
	minSeconds = 65,
	pay = 315,
	xp = 225,
	skill = 100,
	-- their own yard jobs don't ring for the rest of that visit
	quiets = {
		"WillowYardOne",
		"WillowYardTwo",
		"WillowYardDriveOne",
		"WillowYardDriveTwo",
		"WillowYardFenceOne",
		"WillowYardFenceTwo",
	},
})
yards("WillowYardsFourToSix", {
	property = "WillowCrescent",
	name = "Willow Crescent: Yards 4 to 6",
	label = "Mow the three front yards",
	leaves = WALKS_AND_DRIVES,
	leafShare = 0.4,
	cut = 2.05, -- (128 to 130 s of its 120 at 1.9)
	place = "Willow Crescent, Westbridge",
	order = 180,
	seconds = 120,
	minSeconds = 50,
	pay = 250,
	xp = 185,
	skill = 75,
})
yards("WillowYardsSevenToNine", {
	property = "WillowCrescent",
	name = "Willow Crescent: Yards 7 to 9",
	label = "Mow the three front yards",
	leaves = WALKS_AND_DRIVES,
	leafShare = 0.25,
	cut = 2.05, -- (141 to 147 s of its 135 at 1.9)
	place = "Willow Crescent, Westbridge",
	order = 181,
	seconds = 135,
	minSeconds = 60,
	pay = 280,
	xp = 205,
	skill = 90,
})
yards("OakLaneYards", {
	property = "MaplewoodYards",
	name = "Oak Lane: All Four Front Yards",
	label = "Mow the four front yards",
	leaves = WALKS,
	leafShare = 0.3,
	overBeds = true,
	place = "Oak Lane, Maplewood",
	order = 182,
	seconds = 210,
	minSeconds = 90,
	pay = 440,
	xp = 245,
	skill = 150,
})
yards("BirchCourtYards", {
	property = "MaplewoodYards",
	name = "Birch Court: All Four Front Yards",
	label = "Mow the four front yards",
	leaves = WALKS,
	leafShare = 0.2,
	cut = 2.05, -- (237 to 240 s of its 210 at 1.9, with 0.3 of the leaves and the windows' marks 1.5 apart)
	paneCell = 1.8,
	overBeds = true,
	place = "Birch Court, Maplewood",
	order = 183,
	seconds = 210,
	minSeconds = 90,
	pay = 440,
	xp = 245,
	skill = 150,
})

-- And Linden Court's two for Mr. Langford (the same list, approved 2026-12-27; measured by Residential 2026-12-28,
-- docs/world/HOME_GROUNDS.md): the apartments' grounds in three stops, the townhomes' in two. The leaves lie on the
-- grass, so they're cleared before it's mowed. The flower beds are planted already: weeds stand among the plants, and
-- each plant is watered. The townhomes' front gardens are railed off, so they're worked over the railing from the walk
-- (Config/Beds `over`), a little farther than the trowel reaches at a bed a player can walk up to.
local function grounds(like: string, id: string, def: { [string]: any })
	Jobs[id] = commercial(like, {
		id = id,
		displayName = def.name,
		work = def.work,
		done = def.done,
		startWords = def.startWords,
		place = def.place,
		order = def.order,
		unlockLevel = 15,
		pending = LEVEL_15_WAITS,
		pay = def.pay,
		xp = def.xp,
		skills = def.skills,
		estimatedSeconds = def.seconds,
		minSeconds = def.minSeconds,
	})
	Jobs[id].led = true
	Jobs[id].stopOf = def.property
end
-- A lawn under trees: `share` of the leaves' places (how the time fits, by Studio 2026-12-29), then the whole lawn.
local function leavesThenLawn(id: string, leaves: string, share: number, first: string, lawn: string)
	Jobs[id].steps[1].label = lawn
	addSteps(id, "LeafBlowing", leaves, first, true)
	Jobs[id].steps[1].coverage = share
end
-- The flower beds: each weed's place, then each plant (Config/Beds: exact places, whatever the cell).
local function weedAndWater(id: string, weed: string, plants: string, water: string)
	Jobs[id].steps = {}
	gardenStep(id, "Weed", weed, nil, 2)
	gardenStep(id, "Water", water, plants, 2)
end
grounds("GroundsMowing", "LindenCourtyard", {
	property = "LindenApartments",
	name = "Linden Court Apartments: Courtyard",
	work = "leaf clearing and lawn mowing",
	done = "the courtyard",
	startWords = "leaves first, then mowing",
	place = "Linden Court Apartments",
	order = 213,
	seconds = 150,
	minSeconds = 65,
	pay = 315,
	xp = 225,
	skills = { Landscaping = 125, CustomerService = 10 },
})
leavesThenLawn(
	"LindenCourtyard",
	"LindenCourtyardLeaves",
	1,
	"Blow the trees' leaves",
	"Mow the courtyard lawn"
)
Jobs.LindenCourtyard.steps[1].cellSize = 1.65 -- (135 s of its 150 in Studio, 2026-12-29, with the leaves 2 apart)
grounds("GroundsGardening", "LindenBeds", {
	property = "LindenApartments",
	name = "Linden Court Apartments: Flower Beds",
	work = "flower bed work",
	done = "the entrance flower beds",
	place = "Linden Court Apartments",
	order = 214,
	seconds = 120,
	minSeconds = 25,
	pay = 250,
	xp = 185,
	skills = { Landscaping = 100, CustomerService = 10 },
})
weedAndWater("LindenBeds", "Weed both entrances' beds", "LindenBedsPlants", "Water both entrances' beds")
grounds("GroundsCleanup", "LindenParking", {
	property = "LindenApartments",
	name = "Linden Court Apartments: Residents' Parking",
	work = "litter pickup and pressure washing",
	done = "the residents' parking",
	place = "Linden Court Apartments",
	order = 215,
	seconds = 105,
	minSeconds = 45,
	pay = 220,
	xp = 165,
	skills = { Cleaning = 90, CustomerService = 10 },
})
Jobs.LindenParking.steps[1].label = "Pick up the 14 spaces' litter"
Jobs.LindenParking.steps[1].cellSize = 2.7 -- (in Studio, 2026-12-29: 92 to 95 s of its 105 at the other car parks' 3, 111 at 2.6)
addSteps("LindenParking", "PressureWashing", "LindenWalkWash", "Wash the walk beside it")
Jobs.LindenParking.steps[2].coverage = 1
grounds("GroundsMowing", "TownhomeLawn", {
	property = "LindenTownhomes",
	name = "Linden Court Townhomes: Long Lawn",
	work = "leaf clearing and lawn mowing",
	done = "the townhomes' long lawn",
	startWords = "leaves first, then mowing",
	place = "Linden Court, Westbridge",
	order = 216,
	seconds = 75,
	minSeconds = 30,
	pay = 155,
	xp = 130,
	skills = { Landscaping = 65, CustomerService = 10 },
})
leavesThenLawn("TownhomeLawn", "TownhomeLawnLeaves", 0.5, "Blow the birches' leaves", "Mow the long lawn")
Jobs.TownhomeLawn.steps[2].cellSize = 2.4 -- (88 s of its 75 in Studio, 2026-12-29, at 2: it's the lawn's length that takes the time)
grounds("GroundsGardening", "TownhomeGardens", {
	property = "LindenTownhomes",
	name = "Linden Court Townhomes: 14 Front Gardens",
	work = "flower bed work",
	done = "the front gardens",
	place = "Linden Court, Westbridge",
	order = 217,
	seconds = 120,
	minSeconds = 30,
	pay = 250,
	xp = 185,
	skills = { Landscaping = 100, CustomerService = 10 },
})
weedAndWater("TownhomeGardens", "Weed the front gardens", "TownhomeGardensPlants", "Water the front gardens")
-- (over the railing: the weeds are 2.6 to 2.8 from the middle of the walk and the plants 3.6, so walking along it
-- reaches them; the Pro kit's 3.4 and 3.2 still reach farther)
Jobs.TownhomeGardens.steps[1].reach = 3.2
Jobs.TownhomeGardens.steps[2].reach = 3

-- (Level 16: docs/gameplay/LEVEL_16_PLAN.md section 2) The field beside the Community Center, a whole property of
-- its own (Julie, 2026-12-28: "level 16 works"): three strips across it, for Mr. Collins, and nothing but mowing. The
-- pay is by the time it took in Studio (Julie, 2027-01-01); the XP is held back, as all of Maplewood's.
for id, def in
	{
		CenterFieldNorth = {
			name = "Community Center Field: North End",
			label = "Mow the north end",
			order = 218,
		},
		CenterFieldMiddle = {
			name = "Community Center Field: The Middle",
			label = "Mow the middle",
			order = 219,
		},
		CenterFieldSouth = {
			name = "Community Center Field: South End",
			label = "Mow the south end",
			order = 220,
		},
	}
do
	Jobs[id] = commercial("GroundsMowing", {
		id = id,
		displayName = def.name,
		work = "lawn mowing",
		done = "the field",
		place = "Maplewood Community Center", -- (one line on the smallest phone's call)
		order = def.order,
		unlockLevel = 16,
		pending = LEVEL_16_WAITS,
		pay = 375,
		xp = 215,
		skills = { Landscaping = 150, CustomerService = 10 },
		estimatedSeconds = 180,
		minSeconds = 80,
	})
	Jobs[id].steps[1].label = def.label
	Jobs[id].led = true -- (the guide goes on to what's left of so big a lawn)
	Jobs[id].stopOf = "CenterField"
end

-- (Level 16: docs/gameplay/LEVEL_16_PLAN.md section 3) Dog Visits (Julie, 2026-12-28: "level 16 works."): five dogs
-- at home while their owners are at work, "fresh water and food, a little play". Everything counts, so there's nothing
-- to leave out for a smaller tip. Its pay is by the time it took in Studio (Julie, 2027-01-01).
Jobs.DogVisits = {
	id = "DogVisits",
	displayName = "Dog Visits",
	work = "dog visits",
	done = "the dogs' visits",
	unsaid = true,
	place = "Willow Crescent and Linden Court",
	led = true,
	order = 221,
	unlockLevel = 16,
	pending = LEVEL_16_WAITS,
	pay = 220,
	xp = 165,
	skills = { AnimalCare = 90, CustomerService = 10 },
	estimatedSeconds = 105,
	minSeconds = 45,
	completionThreshold = 1,
	lasting = false,
	steps = {
		{
			label = "Visit the five dogs",
			kind = "Visit",
			tool = "Hands",
			surface = "Visits",
			cellSize = 1,
			coverage = 1,
			reach = 7,
			ahead = 0,
			maxPerSecond = 2,
		},
	},
}

-- M8. What each takes the place of.
for id, bigger in
	{
		TownHallLawn = "TownHallCare",
		NeighborhoodDogWalk = "BigNeighborhoodWalk",
		FleetWashRoute = "FleetWashRouteSix",
	}
do
	Jobs[id].outgrownBy = bigger
end

-- N. The events and what's delivered to them, Levels 15 to 18 (docs/gameplay/LANDSCAPING_AND_CAR_CARE_JOBS.md
-- sections 4 and 5; the list approved 2026-12-28). Each is a job of its own and brings the scene it needs
-- (Config/EventLayouts), and it's all cleared away a little after. No event has any car washing in it (Julie,
-- 2026-12-27: "no i want car care and events seprate"). The Garden Party is timed and open at 13 (Julie's job
-- moves, 2026-12-29); the others wait for their level's switch.
-- One step of an event's setup, by what's carried: how fast it goes, and from how far.
local BY_THE_PIECE = {
	Tables = { cellSize = 5, reach = 3, pace = 0.25, maxPerSecond = 0.4 }, -- a table every 4 seconds
	Chairs = { cellSize = 2.5, reach = 2.5, pace = 0.5, maxPerSecond = 0.75 }, -- a chair every 2
	Panels = { cellSize = 3, reach = 3, pace = 0.5, maxPerSecond = 0.75 },
	Cloths = { cellSize = 5, reach = 3, pace = 1 / 3, maxPerSecond = 0.4 },
	Flowers = { cellSize = 1, reach = 3, pace = 0.75, maxPerSecond = 1 },
	Glasses = { cellSize = 1, reach = 2.5, pace = 0.75, maxPerSecond = 1 },
	Napkins = { cellSize = 1, reach = 2.5, pace = 1, maxPerSecond = 1.25 },
}
local function setOut(what: string, label: string, hint: string?): Step
	local by = BY_THE_PIECE[what]
	return {
		label = label,
		kind = "Setup",
		tool = "Hands",
		surface = "Layout",
		cellSize = by.cellSize,
		coverage = 1,
		reach = by.reach,
		ahead = 0,
		pace = by.pace,
		maxPerSecond = by.maxPerSecond,
		hint = hint,
	}
end
local function event(id: string, def: { [string]: any })
	Jobs[id] = {
		id = id,
		displayName = def.name,
		work = def.work,
		done = def.done,
		place = def.place,
		order = def.order,
		unlockLevel = def.level,
		pending = waitsAt(def.level),
		pay = def.pay,
		xp = def.xp,
		skills = def.skills,
		estimatedSeconds = def.seconds,
		minSeconds = def.minSeconds,
		completionThreshold = 0.85,
		lasting = false,
		pickupName = def.pickupName,
		steps = def.steps,
	}
end

-- N1. Mrs. Bennett's, under Town Hall's two trees. No tent.
event("GardenParty", {
	name = "Garden Party",
	work = "a garden party",
	done = "the garden party",
	order = 196,
	level = 13, -- (planned for 15)
	seconds = 90,
	minSeconds = 40,
	pay = 190,
	xp = 150,
	skills = { PropertyMaintenance = 75, CustomerService = 10 },
	steps = {
		setOut("Tables", "Set out the high tables"),
		setOut("Flowers", "Put flowers on the tables"),
		setOut("Chairs", "Set the chairs in the shade", "Every chair in place earns a bigger tip"),
	},
})
-- N2. Ms. Parker's, on the field beside the Community Center. Only the bride and groom's table has its places laid.
event("WeddingSetup", {
	name = "Wedding Setup",
	work = "a wedding",
	done = "the wedding",
	place = "Maplewood Community Center",
	order = 197,
	level = 16,
	seconds = 120,
	minSeconds = 50,
	pay = 250,
	xp = 185,
	skills = { PropertyMaintenance = 100, CustomerService = 10 },
	steps = {
		setOut("Tables", "Set up the arch and the couple's table"),
		setOut("Tables", "Set out the round tables"),
		setOut("Chairs", "Set out the chairs", "Every chair in place earns a bigger tip"),
		setOut("Flowers", "Put flowers on the tables"),
	},
})
-- N3. Mr. Quinn's, on the display plaza. The car is clean, and part of the scene.
event("NewCarNight", {
	name = "New Car Night",
	work = "our New Car Night",
	done = "New Car Night",
	order = 198,
	level = 17,
	seconds = 90,
	minSeconds = 40,
	pay = 190,
	xp = 150,
	skills = { PropertyMaintenance = 75, CustomerService = 10 },
	steps = {
		setOut("Tables", "Set the high tables by the car"),
		setOut("Glasses", "Set out the champagne glasses"),
		setOut("Chairs", "Set out the chairs", "Every chair in place earns a bigger tip"),
	},
})
-- N4. Ms. Parker's, beside the bandstand, as her Event Setup ends (Level 17). The tent stands ready.
event("TentParty", {
	name = "Tent Party",
	work = "a tent party",
	done = "the tent party",
	place = "Westbridge Commons",
	order = 199,
	level = 18,
	seconds = 180,
	minSeconds = 80,
	pay = 375,
	xp = 265,
	skills = { PropertyMaintenance = 150, CustomerService = 10 },
	steps = {
		setOut("Panels", "Lay the dance floor"),
		setOut("Tables", "Set out the high tables"),
		setOut("Chairs", "Set out the chairs", "Every chair in place earns a bigger tip"),
	},
})
-- N5. Ms. Vasquez's linens to a party on the event lawn: a cloth on every table, a napkin at every chair.
local linens = table.clone(Jobs.EventServing.steps[1])
linens.label = "Take the linens to the party"
linens.tool = "ShoppingBag"
linens.stops = { { name = "the party's tables", x = 110, z = -586 } }
linens.hint = "Get off your bike to set the linens down"
event("PartyLinens", {
	name = "Party Linens",
	work = "a party's linens",
	done = "the party linens",
	order = 200,
	level = 16,
	seconds = 105,
	minSeconds = 45,
	pay = 220,
	xp = 165,
	skills = { CustomerService = 90, Logistics = 10 },
	pickupName = "Brightwater Linen's counter",
	steps = {
		linens,
		setOut("Cloths", "Lay the tablecloths"),
		setOut("Napkins", "Put a napkin at each chair", "Every napkin in place earns a bigger tip"),
	},
})
-- N6. Ms. Moretti's cake, to a party, an office or a home: the cake, then back once for its cupcakes, so the job
-- lasts what it pays for (the cake alone is about 40 s).
Jobs.TheCake = addWork(
	delivery({
		id = "TheCake",
		displayName = "The Cake",
		work = "a cake delivery",
		done = "the cake",
		order = 201,
		unlockLevel = 17,
		pending = true,
		pay = 190,
		xp = 150,
		skills = { CustomerService = 75, Logistics = 10 },
		estimatedSeconds = 90,
		pickupName = "The Copper Spoon's kitchen",
	}),
	{
		putAway("Set the cake down", 1),
		tripTo("Pickup", "Back to {place} for the cupcakes", "Box"),
		tripTo("Drop", "Bring the cupcakes to {place}", "Box"),
		putAway("Set the cupcakes down", 2),
	}
)
-- N7. Mrs. Becker's food for a party, in two loads, once Ms. Moretti's Event Catering Drop ends.
Jobs.PartyFood = addWork(
	delivery({
		id = "PartyFood",
		displayName = "Party Food",
		work = "a party's food",
		done = "the party food",
		order = 202,
		unlockLevel = 18,
		pending = true,
		pay = 280,
		xp = 205,
		skills = { CustomerService = 115, Logistics = 10 },
		estimatedSeconds = 135,
		pickupName = "Harvest Foods' counter",
	}),
	{
		putAway("Set the trays out", 3),
		tripTo("Pickup", "Back to {place} for the second load", "Box"),
		tripTo("Drop", "Bring the second load to {place}", "Box"),
		putAway("Set the rest out", 3),
	}
)
Jobs.CateringDrop.outgrownBy = "PartyFood"

-- O. Car care, Levels 17 to 19 (docs/gameplay/LANDSCAPING_AND_CAR_CARE_JOBS.md section 3; the list approved
-- 2026-12-28), once the dealers' details end. No event is part of any of them (Julie, 2026-12-27). `pending`:
-- none is timed in Studio or seen by Julie yet.
local function carCare(id: string, def: { [string]: any })
	Jobs[id] = commercial("CarWash", {
		id = id,
		displayName = def.name,
		work = def.work,
		done = def.done,
		place = def.place,
		order = def.order,
		unlockLevel = def.level,
		pending = true, -- (no switch yet)
		pay = def.pay,
		xp = def.xp,
		skills = { AutomotiveCare = def.skill, CustomerService = 10 },
		estimatedSeconds = def.seconds,
		minSeconds = def.minSeconds,
	})
	Jobs[id].lasting = false -- the cars leave, and trucks are dusty again by the next time
end
-- O1. Mr. Delgado's contracts: his customers' cars round the city, one after another where they're parked. The
-- cars come with the job (Config/CarSpots). Each contract takes the place of the one before.
local ORDINALS = { "first", "second", "third", "fourth", "fifth", "sixth", "seventh" }
local function contractSteps(cars: number): { Step }
	local steps: { Step } = {}
	local verbs = { "Soap", "Rinse", "Polish" }
	for v = 1, cars do
		local first = #steps + 1
		for i, step in copySteps(Jobs.CarWash.steps) do
			step.label = `{verbs[i]} the {ORDINALS[v]} car`
			step.vehicle = v
			step.sameSpotsAs = if step.sameSpotsAs then first else nil
			table.insert(steps, step)
		end
	end
	return steps
end
for cars, by in
	{
		[5] = {
			id = "AutoSpaContractFive",
			order = 205,
			level = 17,
			seconds = 195,
			pay = 405,
			xp = 280,
			skill = 165,
		},
		[6] = {
			id = "AutoSpaContractSix",
			order = 206,
			level = 18,
			seconds = 225,
			pay = 470,
			xp = 320,
			skill = 190,
		},
		[7] = {
			id = "AutoSpaContractSeven",
			order = 207,
			level = 19,
			seconds = 270,
			pay = 565,
			xp = 380,
			skill = 225,
		},
	}
do
	carCare(by.id, {
		name = "Auto Spa Contract",
		work = "a round of customers' cars",
		done = "the round",
		place = "All over Westbridge",
		order = by.order,
		level = by.level,
		seconds = by.seconds,
		minSeconds = 15 * cars,
		pay = by.pay,
		xp = by.xp,
		skill = by.skill,
	})
	Jobs[by.id].steps = contractSteps(cars)
end
Jobs.AutoSpaContractFive.outgrownBy = "AutoSpaContractSix"
Jobs.AutoSpaContractSix.outgrownBy = "AutoSpaContractSeven"
-- O2. Five employees' cars side by side in one business's car park: a pass over all of them at a time, as a detail.
carCare("EmployeesCars", {
	name = "Employees' Cars",
	work = "our employees' cars",
	done = "the employees' cars",
	order = 208,
	level = 17,
	seconds = 150,
	minSeconds = 65,
	pay = 315,
	xp = 225,
	skill = 125,
})
-- O3. The trucks standing on the lots, one after another (Config/WorkSites `vehicles`).
carCare("WorkTruckDetail", {
	name = "Work Truck Detail",
	work = "a work truck detail",
	done = "the work trucks",
	order = 209,
	level = 17,
	seconds = 165,
	minSeconds = 70,
	pay = 345,
	xp = 245,
	skill = 140,
})
carCare("TowTruckWash", {
	name = "Tow Truck Wash",
	work = "a tow truck wash",
	done = "the tow truck wash",
	order = 210,
	level = 17,
	seconds = 120,
	minSeconds = 50,
	pay = 250,
	xp = 185,
	skill = 100,
})
carCare("TruckStopWash", {
	name = "Truck Stop Wash",
	work = "a truck stop wash",
	done = "the big rigs",
	order = 211,
	level = 17,
	seconds = 105,
	minSeconds = 45,
	pay = 220,
	xp = 165,
	skill = 90,
})
carCare("TruckStopWashWhole", {
	name = "Truck Stop Wash: Whole Rigs",
	work = "a wash for the whole rigs",
	done = "the big rigs",
	order = 212,
	level = 18,
	seconds = 225,
	minSeconds = 100,
	pay = 470,
	xp = 320,
	skill = 190,
})
Jobs.TruckStopWash.outgrownBy = "TruckStopWashWhole"
for _, id in { "WorkTruckDetail", "TowTruckWash", "TruckStopWash", "TruckStopWashWhole" } do
	Jobs[id].steps = roundSteps(id)
	-- the big rigs are rinsed with the pressure washer: its jet reaches a little farther than the hose's
	for _, step in if string.find(id, "^TruckStop") then Jobs[id].steps else {} do
		if step.kind == "Rinse" then
			step.tool = "PressureWasher"
			step.ahead = 3
		end
	end
end

-- M9. Restaurant Row (Julie, 2026-12-31: "approve the bike lanes and the jobs"; docs/gameplay/
-- BIKE_LANES_AND_RESTAURANT_ROW_JOBS.md section 2, the eleven's pay and XP as in its table): outside at Level 18, inside
-- at 19, each in the order its owner asks for it. Every step is one the game has already; the places are
-- Config/Windows', Floors', Grounds' and Leaves', from World's RestaurantRow builder and Interior Design's plan. The times
-- are estimates until each is played in Studio; a pay that comes out differently goes to Julie first.
local function row(id: string, base: string, def: { [string]: any })
	local job = commercial(base, {
		id = id,
		displayName = def.name,
		work = def.work,
		done = def.done,
		place = def.place, -- (nil: its owner's)
		order = def.order,
		unlockLevel = def.level,
		pending = waitsAt(def.level),
		pay = def.pay,
		xp = def.xp,
		skills = def.skills,
		estimatedSeconds = def.seconds,
		minSeconds = def.minSeconds,
	})
	job.led = true
	Jobs[id] = job
end
local THE_ROW = "Restaurant Row, Westbridge"
row("RowWindows", "WindowCleaning", {
	name = "Row Windows",
	work = "window cleaning",
	done = "the windows",
	place = THE_ROW,
	order = 225,
	level = 18,
	seconds = 120,
	minSeconds = 50,
	pay = 250,
	xp = 185,
	skills = { Cleaning = 55, PropertyMaintenance = 45, CustomerService = 10 },
})
-- The terraces: every table and chair wiped, then the litter.
for id, want in
	{
		CoffeeTerrace = {
			"Coffee Shop Terrace",
			226,
			90,
			40,
			190,
			150,
			75,
			"Wipe the 6 tables and their chairs",
		},
		BakeryTerrace = { "Bakery Terrace", 227, 105, 45, 220, 165, 90, "Wipe the 8 tables and their chairs" },
		PiazzaTerrace = { "Piazza Terrace", 228, 105, 45, 220, 165, 90, "Wipe the 8 tables and their chairs" },
		GrillTerrace = { "Grill Terrace", 229, 105, 45, 220, 165, 90, "Wipe the 8 tables and their chairs" },
	} :: { [string]: { any } }
do
	row(id, "FloorSweeping", {
		name = want[1],
		work = "terrace cleaning",
		done = "the terrace",
		order = want[2],
		level = 18,
		seconds = want[3],
		minSeconds = want[4],
		pay = want[5],
		xp = want[6],
		skills = { Cleaning = want[7], CustomerService = 10 },
	})
	Jobs[id].steps = {} -- (a floor of its own, but nothing on it to sweep)
	wipeDown(id, 1, want[8])
	Jobs[id].steps[1].pace = 2.6 -- (a whole terrace of them: a little more care than a desk)
	addSteps(id, "GroundsCleanup", `{id}Litter`, "Pick up the litter")
	Jobs[id].steps[2].pace = 1.05 -- each piece by hand, as Produce's lot
end
row("RowFrontWalk", "FloorSweeping", {
	name = "Row Front Walk",
	work = "sweeping",
	done = "the front walk",
	place = THE_ROW,
	order = 232,
	level = 19,
	seconds = 105,
	minSeconds = 45,
	pay = 220,
	xp = 165,
	skills = { Cleaning = 90, CustomerService = 10 },
})
Jobs.RowFrontWalk.steps[1].label = "Sweep the front walk"
Jobs.RowFrontWalk.steps[1].coverage = 0.7 -- (a walk is quicker to sweep than a room: nothing to go round)
addSteps("RowFrontWalk", "GroundsCleanup", "RowFrontWalkLitter", "Pick up the litter")
Jobs.RowFrontWalk.steps[2].pace = 1.05
row("RowBackYards", "GroundsCleanup", {
	name = "Row Back Yards",
	work = "litter pickup and pressure washing",
	done = "the back yards",
	place = THE_ROW,
	order = 233,
	level = 19,
	seconds = 120,
	minSeconds = 50,
	pay = 250,
	xp = 185,
	skills = { PropertyMaintenance = 70, Cleaning = 30, CustomerService = 10 },
})
addSteps("RowBackYards", "PressureWashing", "RowBackYardsWash", "Wash the yards")
Jobs.RowBackYards.steps[2].coverage = 0.8 -- (0.45 is a driveway's; the vans leave more)
-- The insides: the guests' floor swept, then what the guests use wiped, all from Config/Floors' one place. (The last
-- figure is how far apart the marks to wipe are.)
for id, want in
	{
		CoffeeInside = {
			"Coffee Shop Cleaning",
			234,
			90,
			40,
			190,
			150,
			75,
			"the coffee shop",
			"counter, tables and chairs",
			0.7,
		},
		BakeryInside = {
			"Bakery Cleaning",
			235,
			75,
			30,
			155,
			130,
			65,
			"the bakery",
			"counters and window displays",
			0.6, -- (much of each top is taken up by cakes and the till)
		},
		PiazzaInside = {
			"Piazza Cleaning",
			236,
			120,
			50,
			250,
			185,
			100,
			"the dining room",
			"pizza bar, stools and chairs",
			0.7,
		},
		GrillInside = {
			"Grill Cleaning",
			237,
			120,
			50,
			250,
			185,
			100,
			"the grill",
			"bar, counter, tables and stools",
			0.85,
		},
	} :: { [string]: { any } }
do
	row(id, "FloorSweeping", {
		name = want[1],
		work = "cleaning",
		done = want[8],
		order = want[2],
		level = 19,
		seconds = want[3],
		minSeconds = want[4],
		pay = want[5],
		xp = want[6],
		skills = { Cleaning = want[7], CustomerService = 10 },
	})
	Jobs[id].steps[1].coverage = 0.7 -- (small rooms: nearly every bit of the floor)
	wipeDown(id, 2, `Wipe the {want[9]}`)
	local wipe = Jobs[id].steps[2]
	wipe.cellSize, wipe.pace = want[10], 2.4 -- (set to the approved times, from Interior Design's plan; then in Studio)
end
-- And the two deliveries (Level 18's list, approved 2026-12-28; Config/Deliveries): their pay is the framework's for an
-- estimated time, and what their callers say is still Julie's to read.
Jobs.RestaurantRowRound = routeJob("RestaurantRowRound", {
	displayName = "Restaurant Row Round",
	work = "a Restaurant Row round",
	done = "the round",
	order = 230,
	pending = waitsAt(18),
	pickupName = "Westbridge Produce's counter",
	tool = "Box",
})
Jobs.MealsOut = routeJob("MealsOut", {
	displayName = "Meals Out",
	work = "deliveries",
	done = "the deliveries",
	order = 231,
	pending = waitsAt(18),
	pickupName = "Piazza Kitchen's counter",
	tool = "Box",
})

return Jobs
