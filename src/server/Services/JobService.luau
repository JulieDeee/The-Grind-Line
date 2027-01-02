-- Jobs from accepted call to finished (docs/DESIGN_BRIEF_RESPONSE.md sections 2.2 and 2.3).
--
--   * Job sites are map parts with "JobType" and "Address" attributes. A house's site for one job
--     type may be several parts (the two flower beds), grouped by the lot.
--   * A property (a house, a shop, an apartment unit: the site's "Property" attribute, else its
--     address) is reserved for one player from the moment its customer calls until the job ends,
--     whatever the job: nobody blows leaves across a lawn someone else is mowing. CallService skips
--     customers whose property is taken.
--   * Phases: "Travel" (heading to the site) -> "Working" (arrived: clear the spots, see Config/Jobs)
--     -> finished or not finished. The server decides when the player has arrived.
--   * A job's work is one or more steps (gardening: weeds, leaves, plant, water). All the spots of
--     every step are laid out when the work starts; only the current step's spots can be cleared.
--     Once a measured step has its minimum (85%), the player may move on (Next step / Finish job,
--     JobCommand) or keep going for a better tip; clearing every spot moves on by itself. Moving on
--     tidies the step's leftovers away and hands over the next step's tool. Quality (the share the
--     player cleared themselves) sets the tip (Config/Quality).
--   * The client only says which spots it cleared (JobAction); the server checks each one and
--     decides when the job is done. Pay and XP come from Config/Jobs, never from the client.
--   * Every player sees every job's work (WorkUpdate, WorkCleared): the tall grass going down as
--     someone mows, weeds being pulled.
--   * Leaving the game, a crash or a server shutdown ends the job with no penalty, and so does a job
--     the game cancels. Only a quit the player confirmed costs a star (once per job).
--   * Finished work stays done (mowed lawn, clean car, planted flowers) until the next job of that
--     type at that site starts.
--   * Dog walking (Config/DogWalks): the site is the customer's front walk (an invisible marker
--     made here). Arriving hands over the dog and leash; the spots are the route's stops, reached
--     in order, with the guide leading from stop to stop. The extra stops set the tip, and the job
--     pays at the front door once the dog is home.
--   * Window cleaning (Config/Windows): the site is the customer's building, found here; its
--     marker is in front of the front window. The spots are on the glass of the ground-floor panes
--     a player can stand in front of.
--   * Grocery delivery (Config/Groceries): the site is the Maple Market counter, where the order
--     waits in bags; arriving hands them over. The one spot is the customer's front door (an
--     apartment resident's is the building's; Mr. Russo's orders go to a house). It pays there.
--   * Leaf blowing (Config/Leaves): the site is the customer's front lawn (or a shop's sidewalk,
--     the Community Center's walks, the park path). The spots are fallen leaves; each one cleared is
--     blown into the nearest pile. When the job is done the piles are bagged (lawn bags left there
--     for a while).
--   * House cleaning: the site is an apartment's living room (src/kit/Apartment.luau): 2A downstairs, or
--     1B or 2B up the outside stair. The spots are trash on the floor, dust on the furniture tops and
--     dust on the floor (not under the furniture). Arriving means being on that floor, not under it.
--   * Fence painting: the site is the picket fence along the front of the lot (src/kit/Fences.luau).
--     Each picket and post is a spot; the screens paint it white (WorkController).
--   * Pressure washing: the site is a house's driveway and front walk, or a place's paving (the
--     leaf blowing areas). The spots are grime patches; the washer machine is set down beside
--     the player when they arrive.
--   * Grounds gardening and grounds mowing (levels 6 and 7): the park's and the Community Center's
--     own beds and lawns, built with them in Studio (src/kit/Park.luau, CommunityCenter.luau). The
--     same work as at a house, over more ground; the lawns leave out anything marked NoGrass.

local CollectionService = game:GetService("CollectionService")
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local Detailing = require(ReplicatedStorage.Shared.Config.Detailing)
local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)
local Groceries = require(ReplicatedStorage.Shared.Config.Groceries)
local Hartwell = require(ReplicatedStorage.Shared.Config.Hartwell)
local Quality = require(ReplicatedStorage.Shared.Config.Quality)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Floors = require(ReplicatedStorage.Shared.Config.Floors)
local Grounds = require(ReplicatedStorage.Shared.Config.Grounds)
local Leaves = require(ReplicatedStorage.Shared.Config.Leaves)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Reputation = require(ReplicatedStorage.Shared.Config.Reputation)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local Retention = require(ReplicatedStorage.Shared.Config.Retention)
local Deliveries = require(ReplicatedStorage.Shared.Config.Deliveries)
local Vehicles = require(ReplicatedStorage.Shared.Config.Vehicles)
local DeliveryRoute = require(ReplicatedStorage.Shared.Util.DeliveryRoute)
local DogOuting = require(ReplicatedStorage.Shared.Util.DogOuting)
local WorkRoute = require(ReplicatedStorage.Shared.Util.WorkRoute)
local Geometry = require(ReplicatedStorage.Shared.Util.Geometry)
local Gear = require(ReplicatedStorage.Shared.Util.Gear)
local Grid = require(ReplicatedStorage.Shared.Util.Grid)
local Steps = require(ReplicatedStorage.Shared.Util.Steps)
local Props = require(ReplicatedStorage.Shared.Config.Props).Props
local PaintedGround = require(ReplicatedStorage.Shared.Config.PaintedGround)
local Windows = require(ReplicatedStorage.Shared.Config.Windows)
local WorkSites = require(ReplicatedStorage.Shared.Config.WorkSites)
local WorkBarriers = require(ReplicatedStorage.Shared.Config.WorkBarriers)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local Net = require(ReplicatedStorage.Shared.Net)
local ForkliftTasks = require(ReplicatedStorage.Shared.Util.ForkliftTasks)
local PlayerDataService = require(script.Parent.PlayerDataService)
local EconomyService = require(script.Parent.EconomyService)
local MetricsService = require(script.Parent.MetricsService)
local ContactService = require(script.Parent.ContactService)
local EquipmentService = require(script.Parent.EquipmentService)
local InventoryService = require(script.Parent.InventoryService)
local ProgressionService = require(script.Parent.ProgressionService)
local PropService = require(script.Parent.PropService)
local ReputationService = require(script.Parent.ReputationService)
local CargoService = require(script.Parent.CargoService)
local DoorService = require(script.Parent.DoorService)
local WorkZoneService = require(script.Parent.WorkZoneService)
local ForkliftLink = require(script.Parent.ForkliftLink)
local EventPieces = require(script.Parent.EventPieces)
local VisitingCars = require(script.Parent.VisitingCars)

-- How close (across the ground) the player must be to any part of the site to have arrived.
local ARRIVE_DISTANCE = 6
-- Extra room on the "is the player near that spot" check, for lag between client and server (a step
-- whose stops are close together has its own: Config/Jobs `slack`).
local REACH_SLACK = 6
-- Most spots one JobAction message may clear (the client sends a few times a second).
local MAX_PER_MESSAGE = 40
-- Indoors, a spot needs this much clear space above the floor (no stairs or furniture over it).
local ROOM_HEADROOM = 5

local random = Random.new()

type Pane = {
	part: BasePart, -- the glass
	-- (Level 11) The glass as a pane, however the part is turned: x across it, y up it, at its
	-- middle (Config/Windows.axes).
	face: CFrame,
	width: number,
	height: number,
	normal: Vector3, -- out of the building, across the ground
	stand: Vector3, -- where a player stands to clean it (on the ground)
}

type Site = {
	id: string,
	jobType: string,
	address: string,
	property: string, -- what gets reserved: one job at a time per property
	parts: { BasePart },
	target: Vector3, -- where the marker goes: the middle of the site, on top of it
	panes: { Pane }?, -- window cleaning: the building's reachable panes, front ones first
	beds: { any }?, -- (Levels 13 and 14) flower beds: their soil (Config/Beds)
	maxSpots: number?, -- (Wave A, checkpoint 2) a window job's own spot limit (Config/Windows BY_JOB)
	glass: Windows.Place?, -- its own place's rules (Config/Windows): `aside`, `stand`, `longer`
	street: boolean?, -- (Level 15) those panes are several homes', in their order along the street
	piles: { Vector3 }?, -- leaf blowing: where the leaves are blown to (on the ground)
	unit: Instance?, -- house cleaning: the apartment (its furniture is dusted)
	floorY: number?, -- an apartment or a floor to sweep: its height (arriving means being on it)
	-- (Level 11, L6) work inside a building (a floor to sweep): arriving means standing on the floor
	-- itself, and the guide leads to the building's way in first (a "WorkEntrance", entranceFor)
	indoor: boolean?,
	fence: Instance?, -- fence painting: the lot's picket fence
	paint: PaintedGround.Place?, -- (Level 13) paint on the ground: its coats, one a step
	-- A work area inside a customer's place (a shop floor): the property the people there keep clear
	-- of while it's worked, as if the job were at their property.
	around: string?,
	keepOut: { Floors.Area }?, -- a floor: where no dust goes (behind the counter, where the owner works)
	fixtures: Floors.Fixtures?, -- (Level 12) a restroom's toilets and sinks, to scrub
	rooms: { Floors.Area }?, -- (2026-12-25) each area a room of its own (Config/Floors `rooms`)
	doors: { Instance }?, -- those rooms' doors, once looked up (holdDoors)
	lead: Vector3?, -- where the guide leads first, if not to the middle (Config/Floors `lead`)
	coverage: number?, -- litter (Config/Grounds): how much of the place gets a spot, instead of the step's
	minSeconds: number?, -- litter (Config/Grounds): the place's own minimum time
	car: Model?, -- (Level 11) a car washed where it stands, not a lot's "Car" (Config/WorkSites)
	-- (2026-12-20) a detail: the cars it can take (Config/WorkSites `fleet`), and the last detail's
	cars: { Model }?,
	lastCars: { Model }?,
	nextDoor: { Model }?, -- (Level 14) the cars next door, the rest of a five-car detail (Config/Detailing)
	-- (Level 14) a round of work vehicles (Config/WorkSites `vehicles`), in order, with their names, and
	-- the closed ground they stand on, held with it
	vehicles: { Model }?,
	vehicleNames: { string }?,
	-- (Level 17) the rounds of cars that come with the job (Config/CarSpots), and which one came last;
	-- `vehicleNames` is where the cars of the one that's on stand
	rounds: { { string } }?,
	roundLast: number?,
	holds: { string }?,
	-- (Level 14) work areas it's worked on together with others of its kind (Config/WorkSites `shares`)
	shares: { string }?,
	-- (Level 14) a car's spots go only where a player can stand and work at them (a truck in a dock well)
	workable: boolean?,
	boards: { BasePart }?, -- (Level 14) a home's back fence: the boards along the back
	layout: { y: number, marks: { WorkSites.Mark }, goes: boolean? }?, -- (Level 11) event setup's marks
	-- (Level 12) a layout's middle when the job starts elsewhere (event serving): the guide's place
	-- once its steps there begin
	layoutAt: Vector3?,
	-- (Level 12) a customer's home: its address (shown instead of the customer's business), its lot,
	-- whose own Lawn alone is mowed, and the way to the back of its beds (their tall flowers)
	home: string?,
	lot: Instance?,
	lots: { Instance }?, -- (Level 15) several homes' front yards: each one's lot
	back: Vector3?,
	turn: number?, -- (section 3) jobs begun here, for targets that take turns (groups of panes)
}

export type Phase = "Travel" | "Working"

-- (Milestone 7A) A package on a delivery route: made by the server when the call is accepted, with
-- its fixed share of the route's pay (shares add up to the pay exactly). Its state only moves as
-- Util/DeliveryRoute.canMove allows, and only here.
type Parcel = {
	id: string,
	share: number,
	state: DeliveryRoute.State,
	stop: number, -- its stop on the route (0 until the route is laid out at the pickup)
	category: string,
	pickup: string, -- the counter it comes from (a Config/Groceries.ORDERS job id)
	drop: string?, -- the house it goes to ((Level 12) or a business counter's name)
}

type Job = {
	callId: string,
	npcId: string,
	jobId: string,
	siteId: string,
	phase: Phase,
	acceptedAt: number,
	-- Set when the player arrives (Working):
	startedAt: number?,
	-- (Level 11) the closed work area it shut (Config/WorkBarriers), opened again when it ends
	closedArea: string?,
	closedShape: WorkBarriers.Area?, -- (Level 13) which area it is: two may share one work area's key
	-- (Level 13) the place its pressure washer machine stands at (a step's `from`, "" the job's own):
	-- set down as the player gets to each place that's washed
	washerAt: string?,
	-- (Milestone 10.1) os.clock() when the last step was done (MetricsService: any wait after it)
	workDoneAt: number?,
	spots: { Vector3 }, -- where the work is (grass cells, weeds, mud), on top of the site
	normals: { Vector3 }, -- which way each spot's surface faces (up, or out from the car)
	-- (Level 15; every window job since 2026-12-28) which window each patch of glass is on and where a player
	-- stands for it, the order round the building at each step (Util/WorkRoute) with, until it's worked out, how
	-- far each window is on foot, and the window the last clean patch was on (Led.worked)
	windowOf: { [number]: number }?,
	standAt: { [number]: Vector3 }?,
	visitedAt: { [number]: number }?, -- (Level 16) Dog Visits: when each mark was done (Util/DogVisitRules)
	visitOn: number?, -- and the home the guide was on last
	rounds: {
		[number]: {
			order: { number },
			at: number,
			places: { [number]: Vector3 }?,
			walk: { from: Vector3, places: { Vector3 }, far: { number }, waiting: number, since: number }?,
			street: boolean?, -- (Level 15) homes in a row (Site `street`), not round one building
		},
	}?,
	glassLast: number?,
	floorSeen: string?, -- (2026-12-25) the floor (its site) the player last walked in on (farDirt)
	-- (Level 11, L6) a floor: the dust the guide leads to, while no dust is near (farDirt)
	dirtLead: number?,
	dirtArea: boolean?, -- (2026-12-31) and whether that's only where the work is: a trail, with no pin on the piece
	-- (2026-12-20) a detail: the cars it details (its pay goes by how many, Config/Detailing)
	carModels: { Model }?,
	visiting: { Model }?, -- (Level 17) those of them that came with the job (VisitingCars)
	back: Vector3?, -- (Level 12) a home's beds: the way to their back, as a marked bed's
	waiting: { Model }?, -- (Level 12) trunk orders: the boxes left on the counter
	extras: { Instance }, -- things set out for the job (the soap bucket), removed when it ends
	steps: { Steps.Range }, -- which spots belong to each step, and how many each step needs
	counts: { number }, -- spots cleared in each step (with leftovers tidied away when moving on)
	earned: { number }, -- spots the player cleared themselves in each step (the quality)
	measured: { boolean }, -- steps that count toward quality (threshold under 100%)
	step: number, -- the step being worked on (one past the last when all are done)
	stepStartedAt: number,
	cleared: { [number]: true },
	-- Dog walks: the route walked and each stop's name (by spot index).
	routeId: string?,
	stopNames: { string }?,
	-- Group dog walks: the customers whose dogs come along (the caller first; their dog is slot 1),
	-- and the dog picked up (positive slot) or brought home (negative) at a stop, by spot index.
	pack: { string }?,
	handOver: { [number]: number }?,
	-- (dog walks from Level 10 on) the favorite places (Util/DogOuting), when they were last looked at, and the
	-- one the guide leads to
	outing: DogOuting.Outing?,
	outingAt: number?,
	guideTo: number?,
	-- Fence painting: the picket or post each spot paints (spot i, pieces[i]).
	boards: { Instance }?,
	-- (Level 11) event setup: the piece for each mark (spot index) and the way its front faces
	setupItems: { [number]: { item: string, facing: Vector3 } }?,
	-- (Level 12) the pieces standing for its spots (a tear-down's chairs and tables, serving's plates),
	-- by spot index, and whether it takes pieces away (a "Stack" step): they go when it ends
	pieces: { [number]: Model }?,
	stacking: boolean?,
	-- (Level 12) a delivery's added work: the way each box put away faces (spot index), the
	-- boxes standing at the business, the drop's point (the guide while they're put away), the
	-- marks already taken there, and the pickup (a trip back with the empties)
	storeFacing: { [number]: Vector3 }?,
	storeHang: { [number]: boolean }?, -- (Level 12) a put-away mark on a rail: its piece hangs there
	storeStand: { [number]: Vector3 }?, -- (2026-12-27) where to stand for a put-away mark: the guide's
	stored: Folder?,
	dropAt: Vector3?,
	storeUsed: number?,
	propsAt: string?, -- (Level 12) the place whose props (Config/Groceries.STORE_PROPS) are out for it
	pickupStop: { name: string, x: number, z: number, y: number? }?,
	-- Grocery deliveries: where the bags go (the name on the job card), the time to beat for the tip and the shortest
	-- possible trip (seconds from the pickup).
	dropOff: string?,
	targetSeconds: number?,
	minSeconds: number?,
	-- (Milestone 7A) A delivery route: its packages, which package each stop takes (spot index ->
	-- package index), the shortest time each leg can take (spot index -> seconds since the last
	-- stop), when the last stop was made, whether the player holds the stack (the bag in hand), and
	-- whether the route has been paid (once: in full, or the delivered packages' shares).
	parcels: { Parcel }?,
	parcelAt: { [number]: number }?,
	-- A route with more than one counter (Main Street): the counter picked up from at each pickup
	-- stop (spot index -> Config/Groceries.ORDERS job id), and each stop's place for the job card.
	pickupAt: { [number]: string }?,
	placeAt: { [number]: string }?,
	legMin: { [number]: number }?,
	lastStopAt: number?,
	holding: boolean?,
	settled: boolean?,
	-- The player's tools for this job (Util/Gear), fixed when the call is accepted: each step's
	-- reach, ahead, pace and spot limit, and the minimum time's scale. Standard tools: the job's own.
	gear: Gear.Tuned,
	-- (Level 14) a forklift job's pallets, and which are in their places (Util/ForkliftTasks)
	run: ForkliftTasks.Run?,
	-- (Config/Helper) A helper on a whole property's stop: how many of each step's spots they did, and the ones
	-- of this step that are theirs, which the guide leads to last (HelperService)
	helped: { [number]: number }?,
	theirs: { [number]: boolean }?,
	visit: string?, -- (Level 17) a stop of this contract's visit, for the player's own company (Config/Companies)
}

local JobService = {}

local sites: { [string]: Site } = {}
local siteByAddress: { [string]: string } = {} -- "16 Oak Ln|Gardening" -> site id
local reservedBy: { [string]: Player } = {} -- property -> the player it is reserved for
-- A group dog walk also holds the other dogs' homes: property -> the other properties held with it.
local heldWith: { [string]: { string } } = {}
-- (Level 14) Work areas several players may be on at once, each with a job that shares them (a warehouse's
-- floor, by forklift): area -> those players. Any other job there waits until it's empty.
local sharedBy: { [string]: { [Player]: boolean } } = {}

local function othersShare(area: string, player: Player?): boolean
	for other in sharedBy[area] or {} do
		if other ~= player then
			return true
		end
	end
	return false
end

local function stopSharing(player: Player, areas: { string })
	for _, area in areas do
		local on = sharedBy[area]
		if on then
			on[player] = nil
			if next(on) == nil then
				sharedBy[area] = nil
			end
		end
	end
end
local jobs: { [Player]: Job } = {}
-- Finished work that stays done (planted flowers, a mowed lawn, a clean car), by site id: the work
-- as it was when finished (every spot cleared), so a player who joins later sees it too. Taken
-- away when the next job of that type at that site starts.
local kept: { [string]: { [string]: any } } = {}
-- How a job ended: finished, quit (the player confirmed), cancelled by the game, or the player left.
export type EndReason = "Finished" | "Quit" | "Cancelled" | "Left" | "Later"
local endedCallbacks: { (player: Player, finished: boolean, reason: EndReason) -> () } = {}
-- (Level 15) How a whole property stands after one of its stops (Util/PropertyRules).
type Stopped = { id: string, done: number, of: number, last: boolean }
-- (Milestone 7.4) callback(player, info) after a job is finished and paid (JobService.onCompleted).
type CompletedInfo = {
	npcId: string,
	jobId: string,
	quality: number,
	percent: number,
	skills: { [string]: number },
	stop: Stopped?, -- (Level 15) the job was a stop of a whole property
	company: { [string]: any }?, -- (Level 17) what it did for the player's company (Util/CompanyRules.jobDone)
}
local completedCallbacks: { (player: Player, info: CompletedInfo) -> () } = {}
-- (Milestone 7A) callback(player, props) whenever a route's packages on the bike change: one prop
-- name (Config/Props) per loaded package, in stop order (VehicleService draws them).
local loadCallbacks: { (player: Player, props: { string }) -> () } = {}
-- (Milestone 7A) Whether the player is riding, and whether their vehicle is out (VehicleService
-- sets it: it requires this service, so this one can't require it). (2026-12-25) And which vehicle
-- it is: an owner of two bicycles can have the baskets on only one of them.
local vehicleCheck: (player: Player) -> (boolean, boolean, string?) = function(_player: Player)
	return false, false, nil
end
-- (Milestone 7A) A route's timing (Util/DeliveryRoute.targetSeconds).
local ROUTE_TIMING: DeliveryRoute.Timing = {
	speed = Deliveries.SPEED,
	slack = Deliveries.SLACK,
	pathFactor = Deliveries.PATH_FACTOR,
	stopSeconds = Deliveries.STOP_SECONDS,
	pickupSeconds = Deliveries.PICKUP_SECONDS,
}

-- The height of the ground (or sidewalk, path) at x, z: below tree tops and porch roofs. `solid`:
-- only what a player can stand on, never leaves hanging low.
-- (Level 15) Also what's there, if it slopes.
local function groundAt(x: number, z: number, solid: boolean?): (number, Instance?)
	local params = RaycastParams.new()
	params.RespectCanCollide = solid == true
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = Workspace:Raycast(Vector3.new(x, 8, z), Vector3.new(0, -40, 0), params)
	local slope = if hit and hit.Instance:IsA("WedgePart") then hit.Instance else nil
	return if hit then hit.Position.Y else 0, slope
end

-- (Level 11, combined jobs) A step worked at a neighbouring place (Config/Jobs Step `from`): the
-- kind of site that place is, by the step's tool. Each place seen is remembered with its kind.
local FROM_KIND: { [string]: string } = {
	Blower = "LeafBlowing",
	Broom = "FloorSweeping",
	Washer = "WindowCleaning",
	Squeegee = "WindowCleaning",
	PressureWasher = "PressureWashing",
	TrashBag = "GroundsCleanup", -- (Level 13) a lot's litter, a step of the business's inside job
}
local fromKind: { [string]: string } = {}

-- (Level 15) What the stops of a whole property need (Config/Properties, Util/PropertyRules), and what a led job
-- does (Led, Util/WorkRoute): in tables, for a script has 200 names at its top level at most, and this one is close
-- to it. (Level 13) And the flower beds (Config/Beds).
local Stops = {
	Properties = require(ReplicatedStorage.Shared.Config.Properties),
	HelperWork = require(ReplicatedStorage.Shared.Util.HelperWork),
	Rules = require(ReplicatedStorage.Shared.Util.PropertyRules),
	-- (Level 17, off) the stops of a company's visits: ordinary jobs, so it's the call that says so (`job.visit`)
	Companies = require(ReplicatedStorage.Shared.Config.Companies),
	CompanyRules = require(ReplicatedStorage.Shared.Util.CompanyRules),
	companyName = nil :: ((player: Player) -> string?)?, -- as it may be shown (CompanyService)
	WAITS = "The rest waits on your phone  ·  carry on any time", -- (a stop put aside)
	Beds = require(ReplicatedStorage.Shared.Config.Beds),
	yards = {} :: { [string]: boolean }, -- the stops that are front yards (Config/WorkSites `yards`)
}
for _, entry in WorkSites.LIST do
	if entry.yards then
		Stops.yards[entry.jobId] = true
	end
end

-- A stop whose sites aren't made with every other job's: front yards have a maker of their own (addYardsSite), and
-- none is made before Level 15 is on (nobody can park a bike in a work area, JobService.inWorkArea).
function Stops.apart(jobId: string): boolean
	local def = Jobs[jobId]
	return def ~= nil and def.stopOf ~= nil and (def.pending == true or Stops.yards[jobId] == true)
end

-- Where to stand for a spot in a bed that's railed off (Config/Beds `over`): on the walk, straight out from it.
-- nil: it isn't in one. `beds`: the site's.
function Stops.overRailing(beds: { any }?, spot: Vector3): Vector3?
	for _, bed in beds or {} do
		local inside = spot.X >= bed.x0 and spot.X <= bed.x1 and spot.Z >= bed.z0 and spot.Z <= bed.z1
		if bed.over and inside then
			return Vector3.new(spot.X, spot.Y, bed.over)
		end
	end
	return nil
end

-- (Level 11) The job a job works like (Config/Jobs `like`): how its sites are found and its
-- special rules. Maplewood's jobs work like themselves; a step's place, like its kind.
local function worksLike(jobId: string): string
	local def = Jobs[jobId]
	return if def and def.like then def.like else fromKind[jobId] or jobId
end

-- Every customer and job of theirs that works like `base`: Maplewood's own job, and Westbridge's
-- commercial versions of it. (Level 11) Also the places their jobs' steps are worked at (`from`),
-- each a site of its own kind, which the step lays its spots out at.
local function customersFor(base: string): { { npc: NPCs.NPCDef, jobId: string } }
	local out = {}
	for _, npc in NPCs do
		local seen = {}
		for _, jobId in npc.jobs do
			if Stops.apart(jobId) then
				continue
			end
			if worksLike(jobId) == base then
				table.insert(out, { npc = npc, jobId = jobId })
			end
			local def = Jobs[jobId]
			for _, step in if def then def.steps else {} do
				local place = step.from
				-- (Level 12) a floor's own place is a floor, whatever's done there (a restroom's paper)
				local kind = if place and Floors.BY_JOB[place]
					then "FloorSweeping"
					elseif place and Stops.Beds.BY_JOB[place] then "GroundsGardening"
					else FROM_KIND[step.tool]
				if place and kind == base and not seen[place] then
					seen[place] = true
					fromKind[place] = base
					table.insert(out, { npc = npc, jobId = place })
				end
			end
		end
	end
	return out
end

-- Window cleaning --------------------------------------------------------------------------------

-- The building a customer's windows are on: a house (by its Address) or one in Config/Windows.
local function buildingFor(address: string, jobId: string?): Instance?
	-- (Wave A, checkpoint 2) a window job's own building first (Config/Windows BY_JOB)
	local path = if jobId then (Windows.buildingFor(jobId, address)) else Windows.BUILDINGS[address]
	if path then
		local at: Instance? = Workspace
		for _, name in path do
			at = if at then at:FindFirstChild(name) else nil
		end
		return at
	end
	local houses = Workspace:FindFirstChild("Maplewood")
	for _, house in if houses then houses:GetChildren() else {} do
		if house:GetAttribute("Address") == address then
			return house
		end
	end
	return nil
end

-- True if a player fits standing here: nothing solid from the ground up to head height. (Level 15) `slope`:
-- the ramp stood on, whose own box is as high as its top. (2026-12-28) `room`: this wide, and with nothing
-- solid that isn't seen either (an ice freezer's shape is a clear block): where the guide sends a player.
local function standable(x: number, ground: number, z: number, slope: Instance?, room: number?): boolean
	local wide = room or 1.6
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	for _, hit in
		Workspace:GetPartBoundsInBox(CFrame.new(x, ground + 2.9, z), Vector3.new(wide, 4.4, wide), params)
	do
		if hit.CanCollide and (room ~= nil or hit.Transparency < 1) and hit ~= slope then
			return false
		end
	end
	return true
end

-- Where a player stands to clean the glass `across` studs from a pane's middle: straight out from
-- it, or a little to either side (a bench or a produce stand may be in the way). nil if blocked.
-- `own`: the place's rules (Config/Windows). Its `aside`: a farther step to the side, where a spot on top of something
-- in the way (a parked bicycle, too high for the glass) isn't one: the next is tried. (Level 15) A place's
-- own ways out from the glass (`stand`), and never in its beds (`notOn`).
local function standFor(face: CFrame, normal: Vector3, across: number, own: Windows.Place?): Vector3?
	local aside, ways = own and own.aside, own and own.stand
	for _, out in ways or Windows.STAND do
		for _, side in Windows.sides(out, aside) do
			local at = (face * Vector3.new(across + side, 0, 0)) + normal * out
			if Windows.notOn(own, at.X, at.Z) then
				continue
			end
			local ground, slope = groundAt(at.X, at.Z, aside ~= nil or ways ~= nil)
			if aside and face.Position.Y - ground < Windows.MIN_MIDDLE then
				continue
			end
			if standable(at.X, ground, at.Z, if ways then slope else nil) then
				return Vector3.new(at.X, ground, at.Z)
			end
		end
	end
	return nil
end

-- (2026-12-28, the first walk in Studio) Where the guide sends a player for that glass, once standFor has said
-- it can be cleaned (so which glass a job has stays as it is): on what a player can stand on, never up on
-- something (the pin stood on the Travel Center's ice freezer), with room round them, the nearest to the glass
-- first; else a tight place, the farthest from it first, out of the gap between the freezer and the post.
local function roomFor(face: CFrame, normal: Vector3, across: number, own: Windows.Place?): Vector3?
	local ways = own and own.stand or Windows.STAND
	for n, wide in { Windows.ROOM, Windows.TIGHT } do
		for k = 1, #ways do
			local out = ways[if n == 1 then k else #ways + 1 - k]
			for _, side in Windows.sides(out, own and own.aside) do
				local at = (face * Vector3.new(across + side, 0, 0)) + normal * out
				if Windows.notOn(own, at.X, at.Z) then
					continue
				end
				local ground, slope = groundAt(at.X, at.Z, true)
				local low = ground
				for _, by in { Vector3.xAxis, Vector3.zAxis, -Vector3.xAxis, -Vector3.zAxis } do
					local beside = at + by * Windows.BESIDE
					low = math.min(low, (groundAt(beside.X, beside.Z, true)))
				end
				if ground - low <= Windows.STEP_UP and standable(at.X, ground, at.Z, slope, wide) then
					return Vector3.new(at.X, ground, at.Z)
				end
			end
		end
	end
	return nil
end

-- (Level 11) How far a look from `from` along the unit `dir` gets, up to `length`, before
-- something solid stops it. See-through and non-colliding parts (leaves, markers) and players
-- don't stop it; glass stops it only if `glassStops`.
local function lookFrom(
	from: Vector3,
	dir: Vector3,
	length: number,
	ignore: { Instance },
	glassStops: boolean
): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local skip = table.clone(ignore)
	local start, gone = from, 0
	for _ = 1, 12 do
		params.FilterDescendantsInstances = skip
		local hit = Workspace:Raycast(start, dir * (length - gone), params)
		if not hit then
			return length
		end
		gone += (hit.Position - start).Magnitude
		local part = hit.Instance
		if
			not part:IsA("BasePart")
			or (
				part.CanCollide
				and part.Transparency < 0.95
				and (glassStops or part.Material ~= Enum.Material.Glass)
			)
		then
			return gone
		end
		table.insert(skip, part)
		start = hit.Position
	end
	return gone
end

-- (Level 11) Which way is out of the building from a pane, across the ground (Config/Windows):
-- the side with open sky above its looks out, else, with sky on both, a level look that goes
-- clearly farther. Where that can't tell, a pane built Maplewood's way (thin along its own z,
-- outside Workspace.Westbridge) has its back facing out, as the house kit makes it; any other pane
-- gives nil and is left out.
local function outdoorOf(
	part: BasePart,
	face: CFrame,
	width: number,
	through: Vector3,
	kitRule: boolean,
	ignore: { Instance }
): Vector3?
	local flat = Vector3.new(through.X, 0, through.Z).Unit
	local looks: { Windows.Look } = {}
	for i, dir in { flat, -flat } do
		local from = face.Position + dir * Windows.PROBE_OUT
		local starts = { from }
		local chest = groundAt(from.X, from.Z) + Windows.CHEST
		if from.Y - chest >= 1 then
			table.insert(starts, Vector3.new(from.X, chest, from.Z))
		end
		local sky, reach = false, 0
		for _, start in starts do
			for _, across in { -width / 3, 0, width / 3 } do
				local at = start + face.RightVector * across
				local length = lookFrom(at, dir, Windows.REACH, ignore, true)
				reach = math.max(reach, length)
				-- Open sky above this look, at its start or a little way out (past an awning).
				local out = 0
				while not sky do
					sky = lookFrom(at + dir * out, Vector3.yAxis, Windows.SKY_UP, ignore, false)
						>= Windows.SKY_UP
					out += Windows.SKY_STEP
					if out > math.min(length - 0.5, Windows.SKY_SEARCH) then
						break
					end
				end
			end
		end
		looks[i] = { sky = sky, reach = reach }
	end
	local side = Windows.outdoor(looks[1], looks[2])
	if side then
		return if side == 1 then flat else -flat
	end
	if kitRule then
		local back = -part.CFrame.LookVector
		return Vector3.new(back.X, 0, back.Z).Unit
	end
	return nil
end

-- The building's panes a player can clean from the ground (Config/Windows).
local function windowPanes(building: Instance, own: Windows.Place?): { Pane }
	local found = {}
	local westbridge = Workspace:FindFirstChild("Westbridge")
	local kitBuilt = not (westbridge and building:IsDescendantOf(westbridge))
	local ignore: { Instance } = {}
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	for _, part in building:GetDescendants() do
		if
			not part:IsA("BasePart")
			or not Windows.PANES[part.Name]
			or part.Material ~= Enum.Material.Glass
		then
			continue
		end
		-- (Level 11) Not a vehicle's window (a showroom car's door glass), and not glass a builder
		-- marks `NotWindow = true` (a key cabinet, a door on a stand), on the part or on anything
		-- above it in the building (Config/Windows.NOT_WINDOW).
		local skip = part:GetAttribute(Windows.NOT_WINDOW) == true
		local above = part.Parent
		while not skip and above and above ~= building do
			skip = above:GetAttribute(Windows.NOT_WINDOW) == true
				or (above:IsA("Model") and above:GetAttribute("Vehicle") ~= nil)
			above = above.Parent
		end
		if skip then
			continue
		end
		-- The glass as a pane: thin through, upright, however the part is turned.
		local r = part.CFrame
		local vectors = { r.RightVector, r.UpVector, -r.LookVector }
		local sizes = { part.Size.X, part.Size.Y, part.Size.Z }
		local through, up, across = Windows.axes(sizes, {
			math.abs(vectors[1].Y),
			math.abs(vectors[2].Y),
			math.abs(vectors[3].Y),
		})
		if not through or not up or not across then
			continue -- not upright
		end
		local upward = if vectors[up].Y < 0 then -vectors[up] else vectors[up]
		local face = CFrame.fromMatrix(part.Position, vectors[across], upward)
		local width, height = sizes[across], sizes[up]
		table.insert(ignore, part)
		local outX, outZ = Windows.outsideAt(own, part.Position.X, part.Position.Z)
		local normal = if outX and outZ
			then Vector3.new(outX, 0, outZ)
			else outdoorOf(part, face, width, vectors[through], kitBuilt and through == 3, ignore)
		table.remove(ignore)
		if not normal then
			continue -- no side is clearly outdoors: a partition, a cabinet, a booth
		end
		-- Somewhere along the pane a player can stand, nearest its middle first.
		local half = math.max(0, width / 2 - 0.75)
		local stand: Vector3? = nil
		for n = 0, math.ceil(half / 1.5) * 2 do
			local acrossBy = math.clamp(math.ceil(n / 2) * 1.5 * (if n % 2 == 0 then 1 else -1), -half, half)
			stand = standFor(face, normal, acrossBy, own)
			if stand then
				break
			end
		end
		if not stand then
			continue
		end
		local top = part.Position.Y + height / 2 - stand.Y
		local middle = part.Position.Y - stand.Y
		if top <= Windows.MAX_TOP + (own and own.longer or 0) and middle >= Windows.MIN_MIDDLE then
			table.insert(found, {
				part = part,
				face = face,
				width = width,
				height = height,
				normal = normal,
				stand = stand,
			})
		end
	end
	return found
end

-- Where the front of a customer's building is: their other job sites (the front garden), else
-- the building's entrance, else its middle.
local function frontOf(building: Instance, address: string): Vector3
	for _, site in sites do
		if site.address == address and worksLike(site.jobType) ~= "WindowCleaning" and site.parts[1] then
			return site.parts[1].Position
		end
	end
	for _, d in building:GetDescendants() do
		if d.Name == "Entrance" or d.Name == "Portico" or d.Name == "FrontDoor" or d.Name == "Door" then
			if d:IsA("Model") then
				return d:GetPivot().Position
			elseif d:IsA("BasePart") then
				return d.Position
			end
		end
	end
	return if building:IsA("Model") then building:GetPivot().Position else Vector3.zero
end

-- Every kind of job site's own maker (scanSites). In one table: a script has 200 names at its top level at most,
-- and this one is close to it.
local SiteMakers = {}
local Led = {}

-- A window cleaning site for each customer who wants one: a marker on the ground in front of the
-- building's front window (the pin and the arrival point), and the panes to clean.
function SiteMakers.addWindowSites(markers: Folder)
	for _, entry in customersFor("WindowCleaning") do
		local npc, jobId = entry.npc, entry.jobId
		local key = `{npc.address}|{jobId}`
		local building = buildingFor(npc.address, jobId)
		if siteByAddress[key] or not building then
			continue
		end
		local _, own = Windows.buildingFor(jobId, npc.address)
		local panes = windowPanes(building, own)
		if own then
			-- (Wave A, checkpoint 2) only the panes stood at outside the job's keep-outs
			for i = #panes, 1, -1 do
				if Windows.keptOut(own, panes[i].stand.X, panes[i].stand.Z) then
					table.remove(panes, i)
				end
			end
		else
			-- (Julie, 2026-12-28) or only its front, where that's done whole
			for i = #panes, 1, -1 do
				if not Windows.faces(npc.address, panes[i].normal.X, panes[i].normal.Z) then
					table.remove(panes, i)
				end
			end
		end
		if #panes == 0 then
			continue
		end
		local whole = Windows.WHOLE[npc.address]
		local front = frontOf(building, npc.address)
		table.sort(panes, function(a, b)
			return (a.stand - front).Magnitude < (b.stand - front).Magnitude
		end)
		local marker = Instance.new("Part")
		marker.Name = `Windows {npc.address}`
		marker.Anchored = true
		marker.CanCollide = false
		marker.CanQuery = false
		marker.CanTouch = false
		marker.Transparency = 1
		marker.Size = Vector3.new(4, 0.2, 4)
		marker.Position = panes[1].stand
		marker.Parent = markers
		local id = `{npc.address}:{jobId}`
		sites[id] = {
			id = id,
			jobType = jobId,
			address = npc.address,
			-- (Wave A, checkpoint 2) a job's own glass locks the forecourt it's stood on
			property = if own then own.ground else npc.address,
			around = if own then npc.address else nil,
			parts = { marker },
			target = Vector3.zero,
			panes = panes,
			maxSpots = if own then own.maxSpots elseif whole then whole.maxSpots else nil,
			glass = own,
		}
		siteByAddress[key] = id
	end
end

-- Grocery delivery -------------------------------------------------------------------------------

local function findPath(path: { string }): Instance?
	local at: Instance? = Workspace
	for _, name in path do
		at = if at then at:FindFirstChild(name) else nil
	end
	return at
end

-- (Level 11) Where a counter is (Config/Groceries): its spot on the floor in front of it, or the
-- middle of its part, on that part's floor. Nil if the part isn't in the place.
local function counterPoint(point: { counter: { string }?, at: { number }? }): Vector3?
	if point.at then
		return Vector3.new(point.at[1], point.at[2], point.at[3])
	end
	local found = if point.counter then findPath(point.counter) else nil
	if found and found:IsA("BasePart") then
		return Vector3.new(found.Position.X, found.Position.Y - found.Size.Y / 2, found.Position.Z)
	end
	return nil
end

-- Where the bags are handed over for a drop-off ("Apartment" or a house address): on the ground
-- just outside the front door, and what the pin calls it. nil if the door isn't in the place.
local function doorstep(drop: string): (Vector3?, string)
	local door: Instance?, building: Instance?, name
	if drop == "Apartment" then
		door = findPath(Groceries.APARTMENT_DOOR)
		building = findPath({ Groceries.APARTMENT_DOOR[1] })
		name = Groceries.APARTMENT_NAME
	else
		building = buildingFor(drop)
		local wall = building and building:FindFirstChild("FrontWall", true)
		door = wall and wall:FindFirstChild("Door")
		name = drop
	end
	if not (door and door:IsA("Model") and building and building:IsA("Model")) then
		return nil, name
	end
	-- Out of the door, away from the middle of the building.
	local at = door:GetPivot()
	local out = at.LookVector
	local middle = building:GetPivot().Position
	if out:Dot(at.Position - middle) < 0 then
		out = -out
	end
	local step = at.Position + Vector3.new(out.X, 0, out.Z).Unit * 2.5
	return Vector3.new(step.X, groundAt(step.X, step.Z), step.Z), `{name} front door`
end

-- The pickup: an invisible marker on the floor in front of each delivery's counter
-- (Config/Groceries.ORDERS), by job.
local counterMarkers: { [string]: BasePart } = {}
-- Target seconds for each delivery to each drop-off ("Apartment" or a house address), from the
-- walk there from its counter, by "<job>|<drop>".
local deliveryTargets: { [string]: number } = {}
-- A shop's order slots (several orders out at once), by "<address>|<job>": JobService.siteFor
-- hands out a free one.
local slotsByKey: { [string]: { string } } = {}
-- (Julie's playtest, 2026-12-20, section 3) Keys whose places take turns, the place each last
-- began at, and each such place's key.
local rotatingSlots: { [string]: boolean } = {}
local lastSlot: { [string]: string } = {}
local slotKeyOf: { [string]: string } = {}

-- A delivery site for each customer who sends or gets orders (Config/Groceries.ORDERS), at the
-- counter's marker (shared by every order from it). A grocery order holds the customer's property,
-- one at a time; a shop's order holds only its own slot, so several can be out at once and the
-- shop's other jobs aren't held.
function SiteMakers.addDeliverySites(markers: Folder)
	for jobId, order in Groceries.ORDERS do
		local spot = counterPoint(order)
		if not spot then
			warn(`[JobService] no counter for {jobId}`)
			continue
		end
		local marker = Instance.new("Part")
		marker.Name = if jobId == "GroceryDelivery" then "GroceryPickup" else `{jobId} Pickup`
		marker.Anchored = true
		marker.CanCollide = false
		marker.CanQuery = false
		marker.CanTouch = false
		marker.Transparency = 1
		marker.Size = Vector3.new(4, 0.2, 4)
		marker.Position = spot
		marker.Parent = markers
		counterMarkers[jobId] = marker
		for _, npc in NPCs do
			local key = `{npc.address}|{jobId}`
			if not table.find(npc.jobs, jobId) or siteByAddress[key] then
				continue
			end
			if order.slots <= 1 then
				local id = `{npc.address}:{jobId}`
				sites[id] = {
					id = id,
					jobType = jobId,
					address = npc.address,
					property = npc.address,
					parts = { marker },
					target = Vector3.zero,
				}
				siteByAddress[key] = id
			else
				local ids = {}
				for n = 1, order.slots do
					local id = `{npc.address}:{jobId}:{n}`
					sites[id] = {
						id = id,
						jobType = jobId,
						address = npc.address,
						property = Groceries.slotProperty(npc.address, n, order.slotName),
						parts = { marker },
						target = Vector3.zero,
					}
					table.insert(ids, id)
				end
				siteByAddress[key] = ids[1]
				slotsByKey[key] = ids
			end
		end
	end
end

-- Leaf blowing (Config/Leaves) ------------------------------------------------------------------

-- Each customer who wants their leaves blown gets a site: at a house its front lawn (the lawn
-- mowing site's parts), elsewhere invisible markers over the place's areas. Either way with the
-- piles the leaves go to.
function SiteMakers.addLeafSites(markers: Folder)
	for _, entry in customersFor("LeafBlowing") do
		local npc, jobId = entry.npc, entry.jobId
		local key = `{npc.address}|{jobId}`
		if siteByAddress[key] then
			continue
		end
		local parts: { BasePart } = {}
		local piles: { Vector3 } = {}
		local property = npc.address
		local around: string? = nil
		-- (Wave A) the job's own area first (its own work area, inside the customer's place)
		local place, own = Leaves.placeFor(jobId, npc.address)
		if place and own then
			property, around = Leaves.jobProperty(jobId, npc.address, place), npc.address
		end
		if place then
			for i, area in place.areas do
				local marker = Instance.new("Part")
				marker.Name = `Leaves {npc.address} {i}`
				marker.Anchored = true
				marker.CanCollide = false
				marker.CanQuery = false
				marker.CanTouch = false
				marker.Transparency = 1
				marker.Size = Vector3.new(area.w, 0.2, area.d)
				marker.Position = Vector3.new(area.x, (area.y or groundAt(area.x, area.z)) - 0.1, area.z)
				marker.Parent = markers
				table.insert(parts, marker)
			end
			for _, pile in place.piles do
				-- (2026-12-26) on solid ground: Sawyer's pile stood 6.6 up in its maple's leaves, and the
				-- smaller trees would have lifted the Auto Spa's into its birch
				table.insert(piles, Vector3.new(pile[1], groundAt(pile[1], pile[2], true), pile[2]))
			end
		else
			local lawn = sites[siteByAddress[`{npc.address}|LawnMowing`] or ""]
			local house = buildingFor(npc.address)
			if not lawn or not house then
				continue
			end
			parts = table.clone(lawn.parts)
			property = lawn.property
			-- The biggest lawn part is the front lawn; its box across the ground (it may be turned).
			local main = parts[1]
			for _, p in parts do
				if p.Size.X * p.Size.Z > main.Size.X * main.Size.Z then
					main = p
				end
			end
			local r = main.CFrame
			local sx = math.abs(r.RightVector.X) * main.Size.X + math.abs(r.LookVector.X) * main.Size.Z
			local sz = math.abs(r.RightVector.Z) * main.Size.X + math.abs(r.LookVector.Z) * main.Size.Z
			local houseAt = (house :: Model):GetPivot().Position
			local top = main.Position.Y + main.Size.Y / 2
			for _, pile in Leaves.lawnPiles(main.Position.X, main.Position.Z, sx, sz, houseAt.X, houseAt.Z) do
				table.insert(piles, Vector3.new(pile[1], top, pile[2]))
			end
		end
		local id = `{npc.address}:{jobId}`
		sites[id] = {
			id = id,
			jobType = jobId,
			address = npc.address,
			property = property,
			around = around,
			parts = parts,
			target = Vector3.zero,
			piles = piles,
		}
		siteByAddress[key] = id
	end
end

-- Apartment cleaning (id HouseCleaning): an apartment (the building kit's Unit models,
-- src/kit/Apartment.luau). House cleaning (HomeCleaning): a big home's living room
-- (src/kit/Colonial.luau furnish, marked CleaningJob). The site is the living room floor
-- ("LivingArea"); its dusty furniture is wiped.
function SiteMakers.addCleaningSites()
	local places: { Instance } = {}
	for _, name in { "Apartment", "Maplewood" } do
		local at = Workspace:FindFirstChild(name)
		if at then
			table.insert(places, at)
		end
	end
	for _, place in places do
		for _, unit in place:GetDescendants() do
			local address = unit:GetAttribute("Address")
			local area = unit:FindFirstChild("LivingArea")
			if not (unit:IsA("Model") and type(address) == "string" and area and area:IsA("BasePart")) then
				continue
			end
			local jobType = unit:GetAttribute("CleaningJob")
			jobType = if type(jobType) == "string" then jobType else "HouseCleaning"
			local id = `{address}:{jobType}`
			sites[id] = {
				id = id,
				jobType = jobType,
				address = address,
				property = address,
				parts = { area },
				target = Vector3.zero,
				unit = unit,
				floorY = area.Position.Y - area.Size.Y / 2,
				keepOut = Floors.shutCorners(jobType, area.Position.X, area.Position.Z),
			}
			siteByAddress[`{address}|{jobType}`] = id
		end
	end
end

-- Floor sweeping: a shop floor or the Community Center lobby (Config/Floors), as invisible markers
-- at the floor's height. The floor is its own work area (`property`), inside the customer's place
-- (`around`), so the people there still keep clear of it.
function SiteMakers.addFloorSites(markers: Folder)
	for _, entry in customersFor("FloorSweeping") do
		local npc, jobId = entry.npc, entry.jobId
		-- (Wave A) the job's own floor first, then the address's, as before
		local place, own = Floors.placeFor(jobId, npc.address)
		local key = `{npc.address}|{jobId}`
		if not place or siteByAddress[key] then
			continue
		end
		local parts: { BasePart } = {}
		for i, area in place.areas do
			local marker = Instance.new("Part")
			marker.Name = `Floor {npc.address} {i}`
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Transparency = 1
			marker.Size = Vector3.new(area.x1 - area.x0, 0.2, area.z1 - area.z0)
			marker.Position = Vector3.new((area.x0 + area.x1) / 2, place.y - 0.1, (area.z0 + area.z1) / 2)
			marker.Parent = markers
			table.insert(parts, marker)
		end
		local id = `{npc.address}:{jobId}`
		sites[id] = {
			id = id,
			jobType = jobId,
			address = npc.address,
			property = if own
				then Floors.jobProperty(jobId, npc.address, place)
				else Floors.property(npc.address),
			around = npc.address,
			parts = parts,
			target = Vector3.zero,
			floorY = place.y,
			fixtures = place.fixtures,
			keepOut = place.keepOut,
			rooms = if place.rooms then place.areas else nil,
			lead = if place.lead then Vector3.new(place.lead[1], place.y, place.lead[2]) else nil,
			indoor = not place.outdoors,
		}
		siteByAddress[key] = id
	end
end

-- Grounds cleanup (Config/Grounds): litter over a public place's paths and lawn, as invisible
-- markers there. Each place is its own work area (Mrs. Foster's park paths and playground are two),
-- so it doesn't hold the leaf blowing, mowing or washing there; the first free one is offered.
function SiteMakers.addGroundsSites(markers: Folder)
	for _, entry in customersFor("GroundsCleanup") do
		local npc, jobId = entry.npc, entry.jobId
		-- (Wave A, checkpoint 2) the job's own litter place first, then the address's, as before
		local places, own = Grounds.placesFor(jobId, npc.address)
		local key = `{npc.address}|{jobId}`
		if not places or siteByAddress[key] then
			continue
		end
		local ids = {}
		for n, place in places do
			local parts: { BasePart } = {}
			for i, area in place.areas do
				local marker = Instance.new("Part")
				marker.Name = `Litter {place.name} {i}`
				marker.Anchored = true
				marker.CanCollide = false
				marker.CanQuery = false
				marker.CanTouch = false
				marker.Transparency = 1
				marker.Size = Vector3.new(area.x1 - area.x0, 0.2, area.z1 - area.z0)
				marker.Position = Vector3.new((area.x0 + area.x1) / 2, area.y - 0.1, (area.z0 + area.z1) / 2)
				marker.Parent = markers
				table.insert(parts, marker)
			end
			local id = `{npc.address}:{jobId}:{n}`
			sites[id] = {
				id = id,
				jobType = jobId,
				address = npc.address,
				property = place.name,
				around = if own then npc.address else nil,
				coverage = place.coverage,
				minSeconds = place.minSeconds,
				parts = parts,
				target = Vector3.zero,
			}
			table.insert(ids, id)
		end
		siteByAddress[key] = ids[1]
		slotsByKey[key] = ids
		rotatingSlots[key] = true -- (section 3) the places take turns
		for _, id in ids do
			slotKeyOf[id] = key
		end
	end
end

-- (Levels 13 and 14) Westbridge's flower beds (Config/Beds): an invisible marker over each bed, for the pin and the
-- arrival; the spots are worked out from the soil (layoutSpots). The Center's and the park's are the map's own.
function SiteMakers.addBedSites(markers: Folder)
	for _, entry in customersFor("GroundsGardening") do
		local npc, jobId = entry.npc, entry.jobId
		local place = Stops.Beds.BY_JOB[jobId]
		local key = `{npc.address}|{jobId}`
		if not place or siteByAddress[key] then
			continue
		end
		local parts: { BasePart } = {}
		for i, bed in place.beds do
			local marker = Instance.new("Part")
			marker.Name = `Bed {jobId} {i}`
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Transparency = 1
			marker.Size = Vector3.new(bed.x1 - bed.x0, 0.2, bed.z1 - bed.z0)
			marker.Position = Vector3.new((bed.x0 + bed.x1) / 2, bed.y - 0.1, (bed.z0 + bed.z1) / 2)
			marker:SetAttribute("SitePart", i)
			marker.Parent = markers
			table.insert(parts, marker)
		end
		local id = `{npc.address}:{jobId}`
		sites[id] = {
			id = id,
			jobType = jobId,
			address = npc.address,
			property = place.ground,
			around = npc.address,
			parts = parts,
			target = Vector3.zero,
			beds = place.beds,
			keepOut = place.keepOut,
		}
		siteByAddress[key] = id
	end
end

-- Fence painting: a lot's picket fence (src/kit/Fences.luau), along the front by the sidewalk.
-- The site is the strip in front of it (its runs' "Line" parts); each picket and post is a spot.
function SiteMakers.addFenceSites()
	local maplewood = Workspace:FindFirstChild("Maplewood")
	for _, fence in if maplewood then maplewood:GetDescendants() else {} do
		local address = fence:GetAttribute("Address")
		if not (fence:IsA("Model") and fence.Name == "PicketFence" and type(address) == "string") then
			continue
		end
		local parts: { BasePart } = {}
		for _, line in fence:GetDescendants() do
			if line:IsA("BasePart") and line.Name == "Line" then
				table.insert(parts, line)
			end
		end
		local id = `{address}:FencePainting`
		sites[id] = {
			id = id,
			jobType = "FencePainting",
			address = address,
			property = address,
			parts = parts,
			target = Vector3.zero,
			fence = fence,
		}
		siteByAddress[`{address}|FencePainting`] = id
	end
end

-- (Level 13) Paint on the ground (Config/PaintedGround): a site is its first coat's areas, as invisible
-- markers, on the same work area as the washes and cleanups of that paving.
function SiteMakers.addPaintedSites(markers: Folder)
	for _, entry in customersFor("FencePainting") do
		local npc, jobId = entry.npc, entry.jobId
		local place = PaintedGround.BY_JOB[jobId]
		local key = `{npc.address}|{jobId}`
		if not place or siteByAddress[key] then
			continue
		end
		local parts: { BasePart } = {}
		for i, area in place.coats[1].areas or {} do
			local marker = Instance.new("Part")
			marker.Name = `Paint {npc.address} {i}`
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Transparency = 1
			marker.Size = Vector3.new(area.x1 - area.x0, 0.2, area.z1 - area.z0)
			marker.Position = Vector3.new((area.x0 + area.x1) / 2, place.y - 0.1, (area.z0 + area.z1) / 2)
			marker.Parent = markers
			table.insert(parts, marker)
		end
		local id = `{npc.address}:{jobId}`
		sites[id] = {
			id = id,
			jobType = jobId,
			address = npc.address,
			property = place.ground,
			around = npc.address,
			parts = parts,
			target = Vector3.zero,
			paint = place,
		}
		siteByAddress[key] = id
	end
end

-- Pressure washing: at a house the driveway and front walk (the map lot's parts); elsewhere the
-- leaf blowing places' areas (Config/Leaves: a shop's sidewalk, the Community Center's walks, the
-- park path), as invisible markers.
function SiteMakers.addWashSites(markers: Folder)
	local map = Workspace:FindFirstChild("Map")
	local houses = map and map:FindFirstChild("Houses")
	for _, entry in customersFor("PressureWashing") do
		local npc, jobId = entry.npc, entry.jobId
		local key = `{npc.address}|{jobId}`
		if siteByAddress[key] then
			continue
		end
		local parts: { BasePart } = {}
		local property = npc.address
		local around: string? = nil
		-- (Wave A) the job's own paving first; otherwise the address's place, as before
		local place, own = Leaves.washFor(jobId, npc.address)
		if place and own then
			property, around = Leaves.jobProperty(jobId, npc.address, place), npc.address
		end
		if place then
			for i, area in place.areas do
				local marker = Instance.new("Part")
				marker.Name = `Wash {npc.address} {i}`
				marker.Anchored = true
				marker.CanCollide = false
				marker.CanQuery = false
				marker.CanTouch = false
				marker.Transparency = 1
				marker.Size = Vector3.new(area.w, 0.2, area.d)
				marker.Position = Vector3.new(area.x, (area.y or groundAt(area.x, area.z)) - 0.1, area.z)
				marker.Parent = markers
				table.insert(parts, marker)
			end
		else
			for _, lot in if houses then houses:GetDescendants() else {} do
				if lot:IsA("Model") and lot:GetAttribute("Address") == npc.address then
					for _, name in { "Driveway", "FrontWalk" } do
						local paving = lot:FindFirstChild(name)
						if paving and paving:IsA("BasePart") then
							table.insert(parts, paving)
						end
					end
				end
			end
			local lawn = sites[siteByAddress[`{npc.address}|LawnMowing`] or ""]
			if lawn then
				property = lawn.property
			end
		end
		if #parts == 0 then
			continue
		end
		local id = `{npc.address}:{jobId}`
		sites[id] = {
			id = id,
			jobType = jobId,
			address = npc.address,
			property = property,
			around = around,
			parts = parts,
			target = Vector3.zero,
		}
		siteByAddress[key] = id
	end
end

-- (Level 11) Config/WorkSites: a lawn's invisible markers, or one marker by a car in a bay.
local function workCar(car: { under: { string }, near: { number } }): Model?
	local folder = findPath(car.under)
	local best: Model?, nearest = nil, math.huge
	for _, model in if folder then folder:GetDescendants() else {} do
		if model:IsA("Model") and model:GetAttribute("Vehicle") ~= nil then
			local at = model:GetPivot().Position
			local d = Vector2.new(at.X - car.near[1], at.Z - car.near[2]).Magnitude
			if d < nearest then
				best, nearest = model, d
			end
		end
	end
	return if nearest < 12 then best else nil
end

-- (Julie's Level 11 and 12 playtest, 2026-12-20, sections 3 and 5) Detailing (Config/Detailing): the
-- parked vehicles under these folders that can be detailed, the nearest the point first (if given).
local function fleetCars(paths: { { string } }, near: Vector3?): { Model }
	local list: { { model: Model, d: number } } = {}
	for _, path in paths do
		local folder = findPath(path)
		for _, model in if folder then folder:GetDescendants() else {} do
			if model:IsA("Model") and model:GetAttribute("Vehicle") ~= nil then
				local kind = string.lower(tostring(model:GetAttribute("Vehicle")))
				local _, size = model:GetBoundingBox()
				local fits = math.max(size.X, size.Z) <= Detailing.MAX_LENGTH
					and size.Y <= Detailing.MAX_HEIGHT
				for _, no in Detailing.NOT_KINDS do
					fits = fits and kind:find(no, 1, true) == nil
				end
				if fits then
					local at = model:GetPivot().Position
					table.insert(list, { model = model, d = if near then (at - near).Magnitude else #list })
				end
			end
		end
	end
	table.sort(list, function(a, b)
		return a.d < b.d
	end)
	local out = {}
	for _, e in list do
		table.insert(out, e.model)
	end
	return out
end

-- A car's footprint on the ground, lined up with the world's axes: its middle, its half sizes and
-- the height of its lowest point.
local function footprint(car: Model): (Vector3, number, number, number)
	local cf, size = car:GetBoundingBox()
	local hx, hz = 0, 0
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local corner = cf:VectorToWorldSpace(Vector3.new(sx * size.X / 2, 0, sz * size.Z / 2))
			hx = math.max(hx, math.abs(corner.X))
			hz = math.max(hz, math.abs(corner.Z))
		end
	end
	return cf.Position, hx, hz, cf.Position.Y - size.Y / 2
end

-- Room to work all round a car, on the floor it stands on: a player fits 2 studs out from it at
-- both ends and three places down each side, and the floor there is no more than a stud below
-- its wheels (not a car up on a lift or a rack). Kept once worked out (parked cars don't move).
local roomRound: { [Model]: boolean } = {}
local function hasRoom(car: Model): boolean
	if roomRound[car] == nil then
		local c, hx, hz, ground = footprint(car)
		local floor = RaycastParams.new()
		floor.FilterType = Enum.RaycastFilterType.Exclude
		floor.FilterDescendantsInstances = { car }
		floor.RespectCanCollide = true
		local function fits(x: number, z: number): boolean
			local hit = Workspace:Raycast(Vector3.new(x, ground + 1, z), Vector3.new(0, -3, 0), floor)
			return hit ~= nil and hit.Position.Y >= ground - 1 and standable(x, hit.Position.Y, z)
		end
		local ok = true
		local alongX = hx > hz
		for _, along in { -0.6, 0, 0.6 } do
			for _, side in { -1, 1 } do
				if alongX then
					ok = ok and fits(c.X + along * hx, c.Z + side * (hz + 2))
				else
					ok = ok and fits(c.X + side * (hx + 2), c.Z + along * hz)
				end
			end
		end
		for _, side in { -1, 1 } do
			if alongX then
				ok = ok and fits(c.X + side * (hx + 2), c.Z)
			else
				ok = ok and fits(c.X, c.Z + side * (hz + 2))
			end
		end
		roomRound[car] = ok
	end
	return roomRound[car]
end

-- What a car is reserved as (JobService.reserve's `alsoHold`): one job at a time on each car, so a
-- lot detail and a contract detail never share one.
local carKeys: { [Model]: string } = {}
local function carKey(car: Model): string
	if not carKeys[car] then
		local n = 0
		for _ in carKeys do
			n += 1
		end
		carKeys[car] = `Car {n + 1}`
	end
	return carKeys[car]
end

-- The cars a detail could take now: still there, with room all round, nobody else's.
local function freeCars(cars: { Model }?, player: Player?): { Model }
	local ok: { Model } = {}
	for _, car in cars or {} do
		local holder = reservedBy[carKey(car)]
		if car.Parent and (holder == nil or holder == player) and hasRoom(car) then
			table.insert(ok, car)
		end
	end
	return ok
end

-- (Gameplay's Studio check, slot 12u, 2026-12-21) When each car was last detailed, by any job: a
-- lot detail and a contract detail take cars from the same lots, and each site takes its own
-- turns, so without this the contract detail could take the very cars the lot detail just did.
local detailedAt: { [Model]: number } = {}
local function detailedLately(car: Model): boolean
	local at = detailedAt[car]
	return at ~= nil and os.clock() - at < Calls.REPEAT_WINDOW_SECONDS
end

-- (section 3) Up to `wanted` cars for the next detail at a site: first the car after the last
-- detail's first one that no detail has had in the last 10 minutes (if there is one), then its
-- nearest neighbours (a car the last detail here or any detail lately took counts as 30 studs
-- further), so each detail starts on a different car and the walk between them stays short.
local function pickCars(site: Site, wanted: number, player: Player?): { Model }
	local ok = freeCars(site.cars, player)
	if #ok == 0 then
		return {}
	end
	local start = table.find(ok, site.car :: Model) or 0
	local anchor = ok[start % #ok + 1]
	for n = 1, #ok do
		local car = ok[(start + n - 1) % #ok + 1]
		if not detailedLately(car) then
			anchor = car
			break
		end
	end
	local at = anchor:GetPivot().Position
	local last = site.lastCars or {}
	local function score(car: Model): number
		local again = table.find(last, car) ~= nil or detailedLately(car)
		return (car:GetPivot().Position - at).Magnitude + (if again then 30 else 0)
	end
	local others = {}
	for _, car in ok do
		if car ~= anchor then
			table.insert(others, car)
		end
	end
	table.sort(others, function(a, b)
		return score(a) < score(b)
	end)
	local chosen = { anchor }
	for i = 1, math.min(wanted, #ok) - 1 do
		table.insert(chosen, others[i])
	end
	-- (Level 14) five cars: the rest from the lot next door, the nearest first
	if wanted >= Detailing.MAX_CARS and #chosen < wanted then
		local more = freeCars(site.nextDoor, player)
		table.sort(more, function(a, b)
			return score(a) < score(b)
		end)
		table.move(more, 1, math.min(#more, wanted - #chosen), #chosen + 1, chosen)
	end
	site.car = anchor
	site.lastCars = chosen
	return chosen
end

-- The marker and the pin at a detail's first car.
local function markCar(site: Site, car: Model)
	local c, hx, hz, ground = footprint(car)
	local marker = site.parts[1]
	marker.Size = Vector3.new(hx * 2 + 1, 0.2, hz * 2 + 1)
	marker.Position = Vector3.new(c.X, ground - 0.1, c.Z)
	site.target = Vector3.new(c.X, ground, c.Z)
end

-- The cars chosen for a ringing detail, until it starts (JobService.chooseCars).
local pendingCars: { [Player]: { siteId: string, cars: { Model }, round: { string }? } } = {}
-- (Level 12) A Westbridge home's lot, by its address (the houses' builder: the home's model has
-- HomeId and Address, its Lot the lawn's marker and the beds).
local function homeLot(address: string): Instance?
	local westbridge = Workspace:FindFirstChild("Westbridge")
	for _, d in if westbridge then westbridge:GetDescendants() else {} do
		if
			d:IsA("Model")
			and d:GetAttribute("HomeId") ~= nil
			and d:GetAttribute("Address") == address
			and d:FindFirstChild("Lot")
		then
			return d:FindFirstChild("Lot")
		end
	end
	return nil
end

-- (Level 12) A customer's own yard: the front lawn is the job's site, the front beds the place its
-- gardening steps are worked at. The site has the marked beds' id, so the flowers they start with
-- make way when the work begins, and the new ones stay when it's finished.
function SiteMakers.addYardSite(entry: WorkSites.Site, home: string)
	local lot = homeLot(home)
	local lawn = lot and lot:FindFirstChild("FrontLawn")
	local beds: { BasePart } = {}
	for _, part in if lot then lot:GetChildren() else {} do
		if part:IsA("BasePart") and part.Name == "GardenBed" then
			table.insert(beds, part)
		end
	end
	if not (lot and lawn and lawn:IsA("BasePart")) or #beds == 0 then
		warn(`[JobService] {entry.jobId}: {home} has no front lawn or beds yet`)
		return
	end
	-- (Level 14) the back fence's boards: of those that run along the back, the ones furthest back
	local back = -beds[1].CFrame.LookVector
	local boards: { BasePart } = {}
	if entry.fence then
		local fence = lot:FindFirstChild("Fence")
		local furthest = -math.huge
		for _, part in if fence then fence:GetChildren() else {} do
			if part:IsA("BasePart") and part.Name == "Boards" then
				furthest = math.max(furthest, part.Position:Dot(back))
			end
		end
		for _, part in if fence then fence:GetChildren() else {} do
			if
				part:IsA("BasePart")
				and part.Name == "Boards"
				and part.Position:Dot(back) > furthest - 0.5
			then
				table.insert(boards, part)
			end
		end
		if #boards == 0 then
			warn(`[JobService] {entry.jobId}: {home} has no back fence yet`)
			return
		end
	end
	local property = entry.property or home
	-- (Level 13) one site for the home, whichever of its yard jobs is done there
	local id = `{home}:Gardening`
	sites[id] = sites[id]
		or {
			id = id,
			jobType = entry.jobId,
			address = entry.address,
			property = property,
			parts = { lawn },
			target = Vector3.zero,
			home = home,
			lot = lot,
			back = back, -- (its front faces the street, however the house is turned)
		}
	siteByAddress[`{entry.address}|{entry.jobId}`] = id
	local function placeAt(place: string?, parts: { BasePart })
		if not place then
			return
		end
		local placeId = `{home}:{place}`
		sites[placeId] = {
			id = placeId,
			jobType = place,
			address = entry.address,
			property = property,
			parts = parts,
			target = Vector3.zero,
			home = home,
		}
		siteByAddress[`{entry.address}|{place}`] = placeId
	end
	placeAt(entry.beds, beds)
	-- (Level 13) the driveway and the front walk, as Maplewood's washes take them (addWashSites)
	local paving: { BasePart } = {}
	for _, name in { "Driveway", "FrontWalk" } do
		local part = lot:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			table.insert(paving, part)
		end
	end
	placeAt(entry.drive, paving)
	if entry.fence then
		placeAt(entry.fence, boards)
		local site = sites[`{home}:{entry.fence}`]
		site.boards, site.back, site.lot = boards, back, lot
	end
end

-- (Level 15) What's in a home's front yard: its paving (Config/WorkSites `paving`), with a pile for each part's
-- leaves on the lawn beside it, near the street; and its front windows (Config/Windows YARDS). nil: something's
-- missing. `house`: the model its windows are in.
SiteMakers.PILE_IN, SiteMakers.PILE_BESIDE = 5, 1.8 -- studs in from the paving's street end, and off its side
type FrontYard = { paving: { BasePart }, piles: { Vector3 }, panes: { Pane }, glass: Windows.Place }
function SiteMakers.frontYard(
	lot: Instance,
	house: Instance,
	lawn: BasePart,
	names: { string },
	overBeds: boolean
): FrontYard?
	local walk, bed = lot:FindFirstChild("FrontWalk"), lot:FindFirstChild("GardenBed")
	if not (walk and walk:IsA("BasePart") and bed and bed:IsA("BasePart")) then
		return nil
	end
	-- the way to the street: along the front walk, away from the beds by the house
	local front = if walk.Size.X > walk.Size.Z then walk.CFrame.RightVector else walk.CFrame.LookVector
	if front:Dot(walk.Position - bed.Position) < 0 then
		front = -front
	end
	local side = front:Cross(Vector3.yAxis)
	local function half(part: BasePart, along: Vector3): number
		return math.abs(along:Dot(part.CFrame.RightVector)) * part.Size.X / 2
			+ math.abs(along:Dot(part.CFrame.LookVector)) * part.Size.Z / 2
	end
	local paving: { BasePart }, piles: { Vector3 } = {}, {}
	for _, name in names do
		local part = lot:FindFirstChild(name)
		if not (part and part:IsA("BasePart")) then
			return nil
		end
		table.insert(paving, part)
		local at = part.Position + front * (half(part, front) - SiteMakers.PILE_IN)
		local off = half(part, side) + SiteMakers.PILE_BESIDE
		local inward = if side:Dot(lawn.Position - part.Position) >= 0 then 1 else -1
		local pile: Vector3? = nil
		for _, way in { inward, -inward } do -- (not up on something that stands there)
			local spot = at + side * off * way
			local ground = groundAt(spot.X, spot.Z, true)
			if not pile or pile.Y - part.Position.Y > 1 then
				pile = Vector3.new(spot.X, ground, spot.Z)
			end
		end
		table.insert(piles, pile :: Vector3)
	end
	local glass: Windows.Place = {
		building = {},
		keepOut = {},
		maxSpots = Windows.YARDS.maxSpots,
		ground = "",
		stand = if overBeds then Windows.YARDS.lawn else Windows.YARDS.porch,
	}
	if overBeds then
		local beds, room = {}, Windows.YARDS.bedRoom
		for _, part in lot:GetChildren() do
			if part:IsA("BasePart") and (part.Name == "GardenBed" or part.Name == "BedEdging") then
				local x, z = half(part, Vector3.xAxis) + room, half(part, Vector3.zAxis) + room
				local c = part.Position
				table.insert(beds, { x0 = c.X - x, x1 = c.X + x, z0 = c.Z - z, z1 = c.Z + z })
			end
		end
		glass.notOn = beds
	end
	local panes: { Pane } = {}
	for _, pane in windowPanes(house, glass) do
		if Windows.forYard(pane.width, pane.height, pane.normal:Dot(front)) then
			table.insert(panes, pane)
		end
	end
	return { paving = paving, piles = piles, panes = panes, glass = glass }
end

-- (Level 15) The front yards of several homes (Config/WorkSites `yards`): each home's own mowing area, held
-- together, so it waits while anyone works at one of them, and they wait for it. With the paving their leaves are
-- blown off, and their front windows in order along the street: places of their own, for the job's later steps.
function SiteMakers.addYardsSite(entry: WorkSites.Site, yards: { string }, markers: Folder)
	local parts: { BasePart }, lots: { Instance }, holds: { string } = {}, {}, {}
	local homes: { FrontYard }, lawns: { BasePart } = {}, {}
	for _, home in yards do
		local lot: Instance? = homeLot(home)
		local lawn = lot and lot:FindFirstChild("FrontLawn")
		local house: Instance? = nil
		if lot and lawn and lawn:IsA("BasePart") then
			table.insert(parts, lawn)
			table.insert(lots, lot)
			table.insert(holds, home)
			table.insert(lawns, lawn)
			house = lot.Parent and (lot.Parent:FindFirstChild("Shell") or lot.Parent)
		else
			local mown = sites[siteByAddress[`{home}|LawnMowing`] or ""]
			if not mown then
				warn(`[JobService] {entry.jobId}: {home} has no front yard`)
				return
			end
			table.move(mown.parts, 1, #mown.parts, #parts + 1, parts)
			table.insert(holds, mown.property)
			table.insert(lawns, mown.parts[1])
			local building = buildingFor(home)
			lot = mown.parts[1].Parent
			house = building and building:FindFirstChild("FrontWall", true)
		end
		local yard = if lot and house
			then SiteMakers.frontYard(
				lot,
				house,
				lawns[#lawns],
				(entry.pavingAt and entry.pavingAt[home]) or entry.paving or {},
				#lots == 0
			)
			else nil
		if not yard or #yard.panes == 0 then
			warn(`[JobService] {entry.jobId}: {home} has no front walk, beds or windows`)
			return
		end
		table.insert(homes, yard)
	end
	local id = `{entry.address}:{entry.jobId}`
	local property = entry.property or id
	sites[id] = {
		id = id,
		jobType = entry.jobId,
		address = entry.address,
		property = property,
		parts = parts,
		target = Vector3.zero,
		home = entry.called,
		lots = if #lots > 0 then lots else nil,
		holds = holds,
	}
	siteByAddress[`{entry.address}|{entry.jobId}`] = id
	local function placeAt(what: string, place: { [string]: any })
		local name = entry.jobId .. what
		local placeId = `{entry.address}:{name}`
		place.id, place.jobType, place.address, place.property = placeId, name, entry.address, property
		place.target, place.home = Vector3.zero, entry.called
		sites[placeId] = place :: any
		siteByAddress[`{entry.address}|{name}`] = placeId
	end
	local paving: { BasePart }, piles: { Vector3 }, panes: { Pane } = {}, {}, {}
	local glass: Windows.Place = table.clone(homes[1].glass)
	glass.notOn = if glass.notOn then {} else nil
	for i, yard in homes do
		table.move(yard.paving, 1, #yard.paving, #paving + 1, paving)
		table.move(yard.piles, 1, #yard.piles, #piles + 1, piles)
		-- along the street: the way from this home to the next
		local a, b = lawns[math.min(i, #lawns - 1)], lawns[math.min(i + 1, #lawns)]
		local along = b.Position - a.Position
		table.sort(yard.panes, function(one, other)
			return one.stand:Dot(along) < other.stand:Dot(along)
		end)
		table.move(yard.panes, 1, #yard.panes, #panes + 1, panes)
		if glass.notOn and yard.glass.notOn then
			table.move(yard.glass.notOn, 1, #yard.glass.notOn, #glass.notOn + 1, glass.notOn)
		end
	end
	placeAt("Leaves", { parts = paving, piles = piles })
	local marker = Instance.new("Part")
	marker.Name = `Windows {entry.jobId}`
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanQuery = false
	marker.CanTouch = false
	marker.Transparency = 1
	marker.Size = Vector3.new(4, 0.2, 4)
	marker.Position = panes[1].stand
	marker.Parent = markers
	placeAt("Windows", {
		parts = { marker },
		panes = panes,
		maxSpots = Windows.YARDS.maxSpots,
		glass = glass,
		street = true,
	})
end

function SiteMakers.addWorkSites(markers: Folder)
	for _, entry in WorkSites.LIST do
		local key = `{entry.address}|{entry.jobId}`
		local wanted = false
		for _, npc in NPCs do
			wanted = wanted or (npc.address == entry.address and table.find(npc.jobs, entry.jobId) ~= nil)
		end
		if siteByAddress[key] or not wanted or not Jobs[entry.jobId] then
			continue
		end
		if entry.home then
			SiteMakers.addYardSite(entry, entry.home)
			continue
		elseif Jobs[entry.jobId].stopOf and Jobs[entry.jobId].pending then
			continue -- (Stops.apart: not before Level 15 is on)
		elseif entry.yards then
			SiteMakers.addYardsSite(entry, entry.yards, markers)
			continue
		end
		local car = if entry.car then workCar(entry.car) else nil
		if entry.car and not car then
			warn(`[JobService] no car for {entry.jobId} at {entry.address}`)
			continue
		end
		-- (2026-12-20) a detail: the cars parked on its businesses' lots (Config/Detailing)
		local cars: { Model }? = nil
		if entry.fleet then
			local paths = {}
			for _, business in entry.fleet do
				table.insert(paths, Detailing.LOTS[business])
			end
			local near = if entry.at then Vector3.new(entry.at[1], entry.at[2], entry.at[3]) else nil
			cars = fleetCars(paths, near)
			if #cars == 0 then
				warn(`[JobService] no cars to detail for {entry.jobId} at {entry.address}`)
				continue
			end
		end
		local beside = if cars then Detailing.NEXT_DOOR[entry.jobId] else nil
		-- (Level 14) a round of work vehicles: all of them there, or no job
		local vehicles: { Model }, vehicleNames: { string } = {}, {}
		for _, want in entry.vehicles or {} do
			local under = findPath(want.under)
			local model = under and under:FindFirstChild(want.model, true)
			if want.near then
				-- (Level 17) one of several alike: the one that stands there
				local nearest = 12
				model = nil
				for _, one in if under then under:GetDescendants() else {} do
					if one:IsA("Model") and one.Name == want.model then
						local at = one:GetPivot().Position
						local d = Vector2.new(at.X - want.near[1], at.Z - want.near[2]).Magnitude
						if d < nearest then
							model, nearest = one, d
						end
					end
				end
			elseif model and want.part then
				model = model:FindFirstChild(want.part) -- a rig's tractor, or its trailer
			end
			if model and model:IsA("Model") then
				table.insert(vehicles, model)
				table.insert(vehicleNames, want.name)
			else
				warn(`[JobService] {entry.jobId}: {want.name} isn't there`)
			end
		end
		if #vehicles < #(entry.vehicles or {}) then
			continue
		end
		-- (Level 17) the cars come with the job (Config/CarSpots): somewhere for them to stand, or no job
		local rounds = if entry.rounds then VisitingCars.Spots.roundsFor(entry.jobId, entry.address) else nil
		if rounds and #rounds == 0 then
			continue
		end
		local parts: { BasePart } = {}
		local function marker(name: string, size: Vector3, top: Vector3)
			local m = Instance.new("Part")
			m.Name = name
			m.Anchored = true
			m.CanCollide = false
			m.CanQuery = false
			m.CanTouch = false
			m.Transparency = 1
			m.Size = size
			m.Position = top - Vector3.new(0, size.Y / 2, 0)
			m.Parent = markers
			table.insert(parts, m)
		end
		for i, area in entry.areas or {} do
			marker(
				`{entry.jobId} {i}`,
				Vector3.new(area.x1 - area.x0, 0.2, area.z1 - area.z0),
				Vector3.new((area.x0 + area.x1) / 2, area.y, (area.z0 + area.z1) / 2)
			)
			if entry.offBeds then
				parts[#parts]:SetAttribute("AvoidNoGrass", true) -- (Level 15: layoutSpots)
			end
		end
		if entry.at then
			marker(entry.jobId, Vector3.new(4, 0.2, 4), Vector3.new(entry.at[1], entry.at[2], entry.at[3]))
		elseif cars or vehicles[1] then
			local c, _, _, ground = footprint(if cars then cars[1] else vehicles[1])
			marker(entry.jobId, Vector3.new(4, 0.2, 4), Vector3.new(c.X, ground, c.Z))
		elseif rounds then
			local spot = VisitingCars.Spots.SPOTS[rounds[1][1]]
			marker(entry.jobId, Vector3.new(4, 0.2, 4), Vector3.new(spot.x, spot.y, spot.z))
		end
		local layout = entry.layout
		local layoutAt: Vector3? = nil
		if layout and #layout.marks > 0 then
			local x, z = 0, 0
			for _, mark in layout.marks do
				x += mark.x / #layout.marks
				z += mark.z / #layout.marks
			end
			if entry.at then
				layoutAt = Vector3.new(x, layout.y, z) -- ((Level 12) serving starts at `at`)
			else
				marker(entry.jobId, Vector3.new(4, 0.2, 4), Vector3.new(x, layout.y, z))
			end
		end
		if #parts == 0 then
			continue
		end
		local id = `{entry.address}:{entry.jobId}`
		sites[id] = {
			id = id,
			jobType = entry.jobId,
			address = entry.address,
			property = entry.property or entry.address,
			home = entry.called, -- (Level 16) Dog Visits: not at the caller's own place
			parts = parts,
			target = Vector3.zero,
			car = if cars then cars[1] else car or vehicles[1],
			cars = cars,
			nextDoor = if beside then fleetCars({ Detailing.LOTS[beside.lot] }) else nil,
			vehicles = if #vehicles > 0 then vehicles else nil,
			vehicleNames = vehicleNames,
			rounds = rounds,
			holds = entry.holds,
			shares = entry.shares,
			indoor = entry.inside,
			layout = entry.layout,
			layoutAt = layoutAt,
		}
		siteByAddress[key] = id
	end
end

-- (Level 11) Event setup's chairs and tables, by site: set out as each mark is done (everyone sees
-- them), kept once the job is finished until the next setup there, taken away if it isn't. The
-- event kit's pieces (ServerStorage.GrindLineAssets, tools/westbridge-build/EventKit.luau: each
-- one's front is -Z of its pivot), else a plain white folding chair.
-- (Level 12) By the place they stand on (the site's property: the event lawn), so the setup, the
-- tear-down and serving there share them.
local setOut: { [string]: Folder } = {}

local function setOutKey(siteId: string): string
	local site = sites[siteId]
	return if site then site.property else siteId
end

local function clearSetOut(siteId: string)
	local key = setOutKey(siteId)
	local folder = setOut[key]
	if folder then
		folder:Destroy()
		setOut[key] = nil
	end
end

-- A piece set down on the place's lawn (everyone sees it), its front facing `facing`, its base at
-- the spot's height. (Services/EventPieces has it, or puts it together.)
local function placePiece(siteId: string, item: string, facing: Vector3, spot: Vector3): Model
	local key = setOutKey(siteId)
	local folder = setOut[key]
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = `EventSetup {key}`
		folder.Parent = Workspace
		setOut[key] = folder
	end
	local model: Model = EventPieces.build(item) or EventPieces.build("PlainChair") or Instance.new("Model")
	local solid = EventPieces.SOLID[item] or {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = solid[d.Name] == true
			d.CanTouch = false
			d.CanQuery = solid[d.Name] == true
		elseif d:IsA("LuaSourceContainer") or d:IsA("Seat") then
			d:Destroy()
		end
	end
	model.Name = item
	if item == "EventTableCloth" then
		-- its mark is on the table's top (where the player sees it): the cloth hangs from there
		local ground = spot - Vector3.new(0, EventPieces.TABLE_TOP, 0)
		model:PivotTo(CFrame.lookAt(ground, ground + facing))
		model.Parent = folder
		return model
	end
	model:PivotTo(CFrame.lookAt(spot, spot + facing))
	local cf, size = model:GetBoundingBox()
	model:PivotTo(model:GetPivot() + Vector3.new(0, spot.Y - (cf.Position.Y - size.Y / 2), 0))
	model.Parent = folder
	return model
end

local function setOutPiece(job: Job, index: number)
	local spec = job.setupItems and job.setupItems[index]
	local spot = job.spots[index]
	if not (spec and spot) then
		return
	end
	local model = placePiece(job.siteId, spec.item, spec.facing, spot)
	if job.pieces then
		job.pieces[index] = model
	end
end

-- (Level 12) A delivery's box put away on its mark at the business (Config/Groceries.STORES): the
-- order's own box or bag (Config/Props). They're the job's: they go a while after it ends, as the
-- doorstep bag does, and at once if it's given up.
-- (Levels 17 and 18) On a party's table what was in it stands there, out of its box (`sets`, in the order the
-- places are filled): the cake, the trays. At a front desk or a front door the box stays closed.
local STORED_SECONDS = 40
local function putAwayPiece(job: Job, index: number)
	local facing = job.storeFacing and job.storeFacing[index]
	local spot = job.spots[index]
	local order = Groceries.ORDERS[job.jobId]
	if not (facing and spot and order) then
		return
	end
	local folder = job.stored
	if not folder then
		local made = Instance.new("Folder")
		made.Name = `Put away {job.jobId}`
		made.Parent = Workspace
		job.stored = made
		folder = made
	end
	local place = CFrame.lookAt(spot, spot + facing)
	local box: Model?
	if order.sets and Groceries.PARTY_TABLES[job.dropOff or ""] then
		local nth = 0
		for k in job.storeFacing or {} do
			nth += if k <= index then 1 else 0
		end
		box = if order.sets[nth] then EventPieces.build(order.sets[nth]) else nil
		if box then
			box:PivotTo(place)
			local middle = box:GetBoundingBox().Position
			box:PivotTo(box:GetPivot() + spot - middle) -- its middle on the spot; up onto it below
		end
	end
	box = box or PropService.build(order.carry, place, order.scale, nil)
	if box then
		for _, d in box:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanTouch = false
				d.CanQuery = false
			end
		end
		-- on its floor or shelf; or (a rail's mark) hung from it, its handles' top just over the rail
		local half = box:GetExtentsSize().Y / 2
		local hang = job.storeHang and job.storeHang[index]
		box:PivotTo(box:GetPivot() + Vector3.new(0, if hang then 0.03 - half else half, 0))
		box.Parent = folder
	end
end

-- (Level 12, Executive Development 2026-12-22) What a business sets out for a delivery's boxes while
-- the job is on, and only then (Config/Groceries.STORE_PROPS: the bandstand's two buffet tables), in
-- the job's own folder, so they go with its boxes. One job's at a place at a time: while they're
-- out, a delivery that could go there goes to its other place (the catering to Town Hall).
local propsOut: { [string]: Job } = {}
local function setOutStoreProps(job: Job, drop: string)
	local list = Groceries.STORE_PROPS[drop]
	local assets = ServerStorage:FindFirstChild("GrindLineAssets")
	if not (list and assets) then
		return
	end
	local folder = job.stored
	if not folder then
		local made = Instance.new("Folder")
		made.Name = `Put away {job.jobId}`
		made.Parent = Workspace
		job.stored = made
		folder = made
	end
	propsOut[drop] = job
	job.propsAt = drop
	for _, prop in list do
		local source = assets:FindFirstChild(prop.asset)
		if source and source:IsA("Model") then
			local model = source:Clone()
			for _, d in model:GetDescendants() do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanTouch = false
				elseif d:IsA("LuaSourceContainer") then
					d:Destroy()
				end
			end
			-- its long side across `facing`, its middle on the point, its feet on the floor
			local a = math.rad(prop.facing)
			local at = Vector3.new(prop.x, prop.y, prop.z)
			model:PivotTo(CFrame.lookAt(at, at + Vector3.new(math.sin(a), 0, -math.cos(a))))
			local cf, size = model:GetBoundingBox()
			model:PivotTo(
				model:GetPivot()
					+ Vector3.new(
						prop.x - cf.Position.X,
						prop.y - (cf.Position.Y - size.Y / 2),
						prop.z - cf.Position.Z
					)
			)
			model.Parent = folder
		end
	end
end

-- (Level 12) A piece folded and stacked away, or a plate cleared: it goes from the lawn. A step on
-- an earlier step's spots (serving's plates) takes that step's piece.
local function takePiece(job: Job, index: number)
	local s = Steps.of(job.steps, index)
	local step = s and Jobs[job.jobId].steps[s]
	local key = index
	if s and step and step.sameSpotsAs then
		key = Steps.matching(job.steps, index, s, step.sameSpotsAs) or index
	end
	local piece = job.pieces and job.pieces[key]
	if job.pieces and piece then
		job.pieces[key] = nil
		piece:Destroy()
	end
end

-- (Level 11, combined jobs) The site a job's step is worked at: the neighbouring place the step
-- names (Config/Jobs `from`), else the job's own. (Level 13) The job holds every one of them
-- (stepAreas), so a step's place may be one an older job works at too.
local function stepSite(job: Job, s: number): Site?
	local own = sites[job.siteId]
	local def = Jobs[job.jobId]
	local step = def and def.steps[s]
	if own and step and step.from then
		return sites[siteByAddress[`{own.address}|{step.from}`] or ""] or own
	end
	return own
end

-- (Level 13) The other work areas a job at this site needs: those of the places its steps are worked
-- at (Config/Jobs `from`). A business's one inside job and one outside job work where its older jobs
-- still do for players at Levels 11 and 12, so each area is held with the site, from the ring until
-- the job ends (reserve, release).
local function stepAreas(site: Site): { string }
	local out = {}
	local def = Jobs[site.jobType]
	for _, step in if def then def.steps else {} do
		local at = if step.from then sites[siteByAddress[`{site.address}|{step.from}`] or ""] else nil
		if at and at.property ~= site.property and not table.find(out, at.property) then
			table.insert(out, at.property)
		end
	end
	for _, other in site.holds or {} do
		if not table.find(out, other) then
			table.insert(out, other) -- (Level 14) the closed ground a round's vehicles stand on
		end
	end
	return out
end

-- The piles a job's leaves are blown into: its own site's, or those of the place a step of it is
-- worked at.
local function pilesOf(job: Job): { Vector3 }?
	local def = Jobs[job.jobId]
	for s in if def then def.steps else {} do
		local at = stepSite(job, s)
		if at and at.piles and #at.piles > 0 then
			return at.piles
		end
	end
	local own = sites[job.siteId]
	return own and own.piles
end

-- Paper lawn bags where the piles were, once the leaves are done: everyone sees them, and they
-- go after a while.
local BAGS_STAY = 90
local function bagLeaves(piles: { Vector3 }?)
	for i, pile in piles or {} do
		for n = 1, 2 do
			local side = Vector3.new(if n == 1 then -0.9 else 0.9, 0, (i % 2) * 0.4 - 0.2)
			local at = CFrame.new(pile + side) * CFrame.Angles(0, random:NextNumber(0, math.pi * 2), 0)
			local bag = PropService.build("LeafBag", at, random:NextNumber(1.3, 1.45), Workspace)
			if bag then
				bag.Name = "LeafBag"
				for _, p in bag:GetDescendants() do
					if p:IsA("BasePart") then
						p.Anchored = true
						p.CanCollide = false
					end
				end
				-- Standing on the ground.
				local cf, size = bag:GetBoundingBox()
				bag:PivotTo(bag:GetPivot() + Vector3.new(0, pile.Y - (cf.Position.Y - size.Y / 2), 0))
				task.delay(BAGS_STAY, function()
					bag:Destroy()
				end)
			end
		end
	end
end

-- Measures the walk from each delivery's counter to each of its drop-offs (pathfinding, once, in
-- the background) for the delivery target times. Until then (or if there's no path) the straight
-- line is used, stretched a little for the corners.
local function measureDeliveries()
	for jobId, from in counterMarkers do
		if Groceries.ORDERS[jobId] and Groceries.ORDERS[jobId].slotName then
			continue -- (a delivery route: timed from its legs)
		end
		local drops = {}
		local counters: { [string]: Vector3 } = {}
		local order = Groceries.ORDERS[jobId]
		if order and order.drops then
			-- (Level 11) another business's counter
			for _, point in order.drops do
				counters[point.name] = counterPoint(point)
				table.insert(drops, point.name)
			end
		else
			if jobId == "GroceryDelivery" then
				table.insert(drops, "Apartment")
			end
			for _, address in Groceries.MARKET_ORDERS do
				table.insert(drops, address)
			end
			for _, npc in NPCs do
				local drop = Groceries.dropOffKind(npc.kind, npc.address)
				if drop and table.find(npc.jobs, jobId) and not table.find(drops, drop) then
					table.insert(drops, drop)
				end
			end
		end
		for _, drop in drops do
			local to = if order and order.drops then counters[drop] else doorstep(drop)
			if not to then
				continue
			end
			local length = (to - from.Position).Magnitude * 1.4
			local path =
				PathfindingService:CreatePath({ AgentRadius = 1.5, AgentHeight = 5, AgentCanJump = true })
			local ok = pcall(function()
				path:ComputeAsync(from.Position + Vector3.new(0, 3, 0), to + Vector3.new(0, 3, 0))
			end)
			if ok and path.Status == Enum.PathStatus.Success then
				local points = path:GetWaypoints()
				length = 0
				for i = 2, #points do
					length += (points[i].Position - points[i - 1].Position).Magnitude
				end
			end
			deliveryTargets[`{jobId}|{drop}`] = Groceries.targetSeconds(length)
		end
	end
end

-- The order waiting on the counter (bags, a box) while the player heads to the shop (taken away
-- when they pick it up). Loads in the background; dropped if the job has moved on by then.
local function setOutOrder(player: Player, job: Job)
	local order = Groceries.ORDERS[job.jobId]
	if not order then
		return
	end
	local place: CFrame
	if order.shelf then
		-- (Level 11) a Westbridge counter: on its top under the spot, a little to one side for each order
		local shelf = order.shelf
		local x, z = shelf[1] + random:NextNumber(-1.5, 1.5), shelf[3]
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore: { Instance } = {}
		for _, other in Players:GetPlayers() do
			if other.Character then
				table.insert(ignore, other.Character)
			end
		end
		params.FilterDescendantsInstances = ignore
		local hit = Workspace:Raycast(Vector3.new(x, shelf[2] + 3, z), Vector3.new(0, -6, 0), params)
		if not hit then
			return
		end
		place = CFrame.new(hit.Position)
	else
		local point = if order.counter then findPath(order.counter) else nil
		local counter = point and point.Parent
		local top = counter and counter:FindFirstChild("Top")
		if not (top and top:IsA("BasePart")) then
			return
		end
		-- Along the counter (its long side), a different place for each order.
		local along = if top.Size.X > top.Size.Z then top.CFrame.RightVector else top.CFrame.LookVector
		local long = math.max(top.Size.X, top.Size.Z)
		local at = top.Position
			+ Vector3.new(0, top.Size.Y / 2, 0)
			+ along * random:NextNumber(-long * 0.35, long * 0.1)
		place = CFrame.new(at) * top.CFrame.Rotation
	end
	local bag = PropService.build(order.carry, place, order.scale, nil)
	if not bag then
		return
	elseif jobs[player] ~= job or job.phase ~= "Travel" then
		bag:Destroy()
		return
	end
	bag.Name = "DeliveryOrder"
	bag:PivotTo(bag:GetPivot() + Vector3.new(0, bag:GetExtentsSize().Y / 2, 0))
	bag.Parent = Workspace
	table.insert(job.extras, bag)
end

local function scanSites()
	local map = Workspace:WaitForChild("Map", 30)
	if not map then
		warn("[JobService] No Workspace.Map; there are no job sites")
		return
	end
	-- The map, and the Studio-built park and Community Center (their grounds jobs: src/kit/Park.luau,
	-- src/kit/CommunityCenter.luau).
	local parts = map:GetDescendants()
	for _, name in { "Park", "CommunityCenter" } do
		local place = Workspace:FindFirstChild(name)
		if place then
			local more = place:GetDescendants()
			table.move(more, 1, #more, #parts + 1, parts)
		end
	end
	for _, part in parts do
		local jobType = part:GetAttribute("JobType")
		local address = part:GetAttribute("Address")
		if part:IsA("BasePart") and type(jobType) == "string" and type(address) == "string" then
			local lotId = part.Parent and part.Parent:GetAttribute("LotId") or address
			local id = `{lotId}:{jobType}`
			local site = sites[id]
			if not site then
				local property = part:GetAttribute("Property")
				site = {
					id = id,
					jobType = jobType,
					address = address,
					property = if type(property) == "string" then property else address,
					parts = {},
					target = Vector3.zero,
				}
				sites[id] = site
				siteByAddress[`{address}|{jobType}`] = id
			end
			table.insert(site.parts, part)
		end
	end
	-- Dog walks (Config/DogWalks): a small invisible marker where each customer's dog is picked
	-- up (their front walk), so the walk starts and ends there.
	local markers = Instance.new("Folder")
	markers.Name = "JobMarkers"
	markers.Parent = Workspace
	for _, npc in NPCs do
		local pickup = DogWalks.PICKUPS[npc.address]
		local key = `{npc.address}|DogWalking`
		if pickup and npc.dog and table.find(npc.jobs, "DogWalking") and not siteByAddress[key] then
			local marker = Instance.new("Part")
			marker.Name = `DogPickup {npc.address}`
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Transparency = 1
			marker.Size = Vector3.new(4, 0.2, 4)
			marker.Position = Vector3.new(pickup.x, groundAt(pickup.x, pickup.z), pickup.z)
			marker.Parent = markers
			local id = `{npc.address}:DogWalking`
			sites[id] = {
				id = id,
				jobType = "DogWalking",
				address = npc.address,
				property = npc.address,
				parts = { marker },
				target = Vector3.zero,
			}
			siteByAddress[key] = id
			-- A group walk starts and ends at the same door.
			if table.find(npc.jobs, "GroupDogWalk") then
				local groupId = `{npc.address}:GroupDogWalk`
				sites[groupId] = {
					id = groupId,
					jobType = "GroupDogWalk",
					address = npc.address,
					property = npc.address,
					parts = { marker },
					target = Vector3.zero,
				}
				siteByAddress[`{npc.address}|GroupDogWalk`] = groupId
			end
		end
	end
	-- (The walks from Level 10 on, DogWalks.WALKS) each caller's at their dog's door. Its own place to hold: a walk
	-- doesn't keep anyone from the yard or the building behind it, nor the other dogs from younger players.
	for jobId, walk in DogWalks.WALKS do
		for caller in walk.calls do
			local npc, door = NPCs[caller], DogWalks.DOORS[caller]
			local marker = Instance.new("Part")
			marker.Name = `DogWalk {jobId} {caller}`
			marker.Anchored = true
			marker.CanCollide = false
			marker.CanQuery = false
			marker.CanTouch = false
			marker.Transparency = 1
			marker.Size = Vector3.new(4, 0.2, 4)
			marker.Position = Vector3.new(door.x, groundAt(door.x, door.z), door.z)
			marker.Parent = markers
			local id = `{npc.address}:{jobId}`
			sites[id] = {
				id = id,
				jobType = jobId,
				address = npc.address,
				property = `Dog walk|{door.at}`,
				home = door.at,
				parts = { marker },
				target = Vector3.zero,
			}
			siteByAddress[`{npc.address}|{jobId}`] = id
		end
	end
	SiteMakers.addWindowSites(markers)
	SiteMakers.addDeliverySites(markers)
	SiteMakers.addLeafSites(markers)
	SiteMakers.addCleaningSites()
	SiteMakers.addFloorSites(markers)
	SiteMakers.addGroundsSites(markers)
	SiteMakers.addBedSites(markers)
	SiteMakers.addFenceSites()
	SiteMakers.addPaintedSites(markers)
	SiteMakers.addWashSites(markers)
	SiteMakers.addWorkSites(markers)
	-- The pin goes on the site's first part (SitePart 1), not between parts: two garden beds
	-- can be far apart, and a pin between them would be too far from either to count as there.
	for _, site in sites do
		table.sort(site.parts, function(a, b)
			return (a:GetAttribute("SitePart") or 1) < (b:GetAttribute("SitePart") or 1)
		end)
		local first = site.parts[1]
		site.target = first.Position + Vector3.new(0, first.Size.Y / 2, 0)
		-- (Level 15) a property's stop is named for the property, not for its manager's office
		local property = Stops.Properties.ofStop(site.jobType)
		site.home = site.home or (property and property.called)
	end
	-- Every customer's jobs must have a site at their address (job types still to come don't, nor the front yards
	-- while Level 15 is off: addWorkSites).
	for id, npc in NPCs do
		for _, jobId in npc.jobs do
			local job = Jobs[jobId]
			if job and not (job.pending and job.stopOf) and not siteByAddress[`{npc.address}|{jobId}`] then
				warn(`[JobService] {id} offers {jobId} but {npc.address} has no {jobId} site`)
			end
		end
	end
end

local function hasArrived(player: Player, site: Site): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return false
	end
	local pos = root.Position
	-- An apartment: standing on the floor below (or above) isn't there.
	if site.floorY and math.abs(pos.Y - 3 - site.floorY) > 4 then
		return false
	end
	for _, p in site.parts do
		local half = p.Size / 2
		-- (Level 12) in the part's own frame: a home's lawn is turned with its house
		local at = p.CFrame:PointToObjectSpace(Vector3.new(pos.X, p.Position.Y, pos.Z))
		local d = Geometry.distanceToRect(at.X, at.Z, -half.X, -half.Z, half.X, half.Z)
		-- (in an apartment: in the living room itself, not the hall outside its wall; (Level 11, L6)
		-- a floor to sweep: on the floor, so the guide carries the player in through the door)
		if d <= (if site.indoor then 0 elseif site.floorY then 1.5 else ARRIVE_DISTANCE) then
			return true
		end
	end
	return false
end

-- Lays a grid over each site part and picks which cells get a spot (all of them for a lawn).
-- Cells with something solid on them get no spot: the front walk and porch step across a lawn,
-- the mailbox post in its corner. (Players standing there don't count.)
-- The park's and the Community Center's lawns (parts marked AvoidNoGrass) also leave out anything
-- marked NoGrass, as GrassService does: flower beds, walks, the plaza. An "Oval" part's cells keep
-- to the oval inside it (the lawn inside the park's loop path).
local noGrassBoxes: { { number } }? = nil
local function inNoGrass(p: Vector3): boolean
	if not noGrassBoxes then
		local boxes = {}
		for _, item in Workspace:GetDescendants() do
			if item:GetAttribute("NoGrass") == true then
				local cf, s
				if item:IsA("Model") then
					cf, s = item:GetBoundingBox()
				elseif item:IsA("BasePart") then
					cf, s = item.CFrame, item.Size
				end
				if cf and s then
					local c = cf.Position
					table.insert(boxes, { c.X - s.X / 2, c.Z - s.Z / 2, c.X + s.X / 2, c.Z + s.Z / 2 })
				end
			end
		end
		noGrassBoxes = boxes
	end
	for _, b in noGrassBoxes :: { { number } } do
		if p.X > b[1] and p.X < b[3] and p.Z > b[2] and p.Z < b[4] then
			return true
		end
	end
	return false
end

-- (Julie's Level 11 and 12 playtest, 2026-12-20, section 4: litter under Sawyer's parked pickup, the
-- job stuck at 88%) What keeps a ground spot clear, at every site laid out on the ground (litter,
-- leaves, grass, stains, dust): anything solid in the room a player needs over it, from just above
-- the ground up to SPOT_HEADROOM, seen or not; and every parked vehicle's body. A library vehicle's
-- body doesn't collide, and its one collider is invisible and takes no queries, so a vehicle is
-- found by its `Vehicle` attribute (a trailer by its `Asset`), and a collider that takes no queries
-- from a list made once (both anchored, so they don't move). Before, only a visible, queryable
-- part 0.05 to 0.85 above the ground kept a spot clear, so litter went under a vehicle or a
-- trailer's deck, out of the trash bag's 2.4 reach.
local SPOT_HEADROOM = 4.5
local VEHICLE_MARGIN = 0.6 -- studs around a vehicle's body kept clear too (its mirrors, a bumper's curve)
type Solid = { cf: CFrame, half: Vector3, at: Vector3, radius: number }
local hiddenSolids: { Solid }? = nil

local function solidsHidden(): { Solid }
	if hiddenSolids then
		return hiddenSolids
	end
	local list: { Solid } = {}
	local function add(cf: CFrame, size: Vector3, margin: number)
		local half = size / 2 + Vector3.new(margin, 0, margin)
		table.insert(list, { cf = cf, half = half, at = cf.Position, radius = half.Magnitude })
	end
	for _, d in Workspace:GetDescendants() do
		-- (Julie, 2026-12-21, the shaded grass) every tree's trunk tagged as the list is made, so a
		-- player's screen finds the trees over a lawn at once (WorkController's shaded tufts); some
		-- trunks take no queries, so a search by area misses them
		if d.Name == "TrunkCollider" and d:IsA("BasePart") then
			CollectionService:AddTag(d, "TreeTrunk")
		end
		if d:IsA("Model") then
			local asset = d:GetAttribute("Asset")
			if
				d:GetAttribute("Vehicle") ~= nil or (type(asset) == "string" and asset:find("Trailer") ~= nil)
			then
				local anchored = false
				for _, p in d:GetDescendants() do
					if p:IsA("BasePart") then
						anchored = p.Anchored
						break
					end
				end
				if anchored then -- a parked one; a player's own vehicle moves
					local cf, size = d:GetBoundingBox()
					add(cf, size, VEHICLE_MARGIN)
				end
			end
		elseif d:IsA("BasePart") and d.CanCollide and not d.CanQuery and d.Anchored then
			add(d.CFrame, d.Size, 0.3)
		end
	end
	hiddenSolids = list
	return list
end

-- Is the room over a ground spot `top` (its top surface) taken by a vehicle or a solid that takes
-- no queries? `near`: the ones close enough to the site to matter.
local function underHidden(top: Vector3, near: { Solid }): boolean
	for _, solid in near do
		for _, up in { 0.3, 1.4, 2.6, SPOT_HEADROOM - 0.1 } do
			local p = solid.cf:PointToObjectSpace(top + Vector3.new(0, up, 0))
			if
				math.abs(p.X) <= solid.half.X
				and math.abs(p.Y) <= solid.half.Y
				and math.abs(p.Z) <= solid.half.Z
			then
				return true
			end
		end
	end
	return false
end

local function layoutSpots(site: Site, work: Jobs.Step): { Vector3 }
	local ignore: { Instance } = table.clone(site.parts)
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	-- (section 4) anything solid, seen or not, from just above the ground to head height
	local function blocked(at: CFrame, size: Vector3): boolean
		for _, hit in Workspace:GetPartBoundsInBox(at, size, params) do
			if hit.CanCollide then
				return true
			end
		end
		return false
	end
	local near: { Solid } = {}
	for _, solid in solidsHidden() do
		for _, part in site.parts do
			local reach = part.Size.Magnitude / 2 + solid.radius
			if (solid.at - part.Position).Magnitude <= reach then
				table.insert(near, solid)
				break
			end
		end
	end

	local cells = {}
	-- (Levels 13 and 14) a flower bed's: on its soil, round a tree's trunk and a sign's foot (Config/Beds)
	for _, bed in site.beds or {} do
		local room = Vector3.new(0.8, SPOT_HEADROOM - 0.05, 0.8)
		for _, mark in Stops.Beds.marks(bed, work.cellSize) do
			local top = Vector3.new(mark[1], bed.y, mark[2])
			local off = site.keepOut ~= nil and Floors.within(site.keepOut, top.X, top.Z)
			if not off and not blocked(CFrame.new(top + Vector3.new(0, 0.05 + room.Y / 2, 0)), room) then
				table.insert(cells, top)
			end
		end
	end
	for _, part in if site.beds then {} else site.parts do
		local cols, rows = Grid.layout(part.Size.X, part.Size.Z, work.cellSize)
		-- Looks just above the part's top up to head height (section 4), over most of the cell.
		local probe = Vector3.new(part.Size.X / cols * 0.7, SPOT_HEADROOM - 0.05, part.Size.Z / rows * 0.7)
		local avoid = part:GetAttribute("AvoidNoGrass") == true
		local oval = part:GetAttribute("Oval") == true
		for row = 1, rows do
			for col = 1, cols do
				local x, z = Grid.cellOffset(col, row, cols, rows, part.Size.X, part.Size.Z)
				local top = part.CFrame * CFrame.new(x, part.Size.Y / 2, z)
				if oval and (x / (part.Size.X / 2)) ^ 2 + (z / (part.Size.Z / 2)) ^ 2 > 1 then
					continue
				end
				if site.keepOut and Floors.within(site.keepOut, top.Position.X, top.Position.Z) then
					continue
				end
				if avoid and inNoGrass(top.Position) then
					continue
				end
				if
					not blocked(top * CFrame.new(0, 0.05 + probe.Y / 2, 0), probe)
					and not underHidden(top.Position, near)
				then
					table.insert(cells, top.Position)
				end
			end
		end
	end
	local spots = {}
	for _, index in Grid.pick(#cells, site.coverage or work.coverage, random) do
		table.insert(spots, cells[index])
	end
	return spots
end

-- (Level 12) A home's mowing: only where the lot's own Lawn is what a player stands on. The marker
-- runs over the sidewalk to the street, and the asphalt's top is only 0.05 above it. And nothing
-- close round a pine's trunk, whose branches hang low. (Level 15) Of any of these homes.
local function onOwnLawn(lots: { Instance }, spots: { Vector3 }): { Vector3 }
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local ignore: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local pines = {}
	for _, lot in lots do
		for _, tree in lot:GetChildren() do
			if tree:IsA("Model") and string.find(tree.Name, "Pine", 1, true) then
				table.insert(pines, tree:GetPivot().Position)
			end
		end
	end
	local out = {}
	for _, spot in spots do
		local hit = Workspace:Raycast(spot + Vector3.new(0, 1.5, 0), Vector3.new(0, -3, 0), params)
		local grass = false
		for _, lot in if hit ~= nil and hit.Instance.Name == "Lawn" then lots else {} do
			grass = grass or hit.Instance:IsDescendantOf(lot)
		end
		for _, pine in pines do
			local away = Vector3.new(spot.X - pine.X, 0, spot.Z - pine.Z).Magnitude
			grass = grass and away >= WorkSites.PINE_CLEAR
		end
		if grass then
			table.insert(out, spot)
		end
	end
	return out
end

-- The car parked at a car-wash site (PropService puts it in the lot when the server starts).
local function carAt(site: Site): Model?
	if site.car then
		return if site.car.Parent then site.car else nil
	end
	local lot = site.parts[1] and site.parts[1].Parent
	local car = lot and lot:FindFirstChild("Car")
	return if car and car:IsA("Model") then car else nil
end

-- (Level 14) The ground beside a vehicle at a place (`from`: how high to look down from), where a player
-- fits; nil where nobody does.
local function floorBy(car: Model, at: Vector3, from: number): Vector3?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local ignore: { Instance } = { car }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = Workspace:Raycast(Vector3.new(at.X, from, at.Z), Vector3.new(0, -12, 0), params)
	return if hit and standable(at.X, hit.Position.Y, at.Z) then hit.Position else nil
end

-- (Level 14) Where a player stands to work at a spot on a vehicle's side or top: 2 studs out from it (from
-- its top, out past the nearer side), on the ground there, with the spot between knee and overhead.
-- Nil: nobody can (against a dock well's wall, or too high on a truck's box).
local function standBy(car: Model, cf: CFrame, size: Vector3, at: Vector3, normal: Vector3): Vector3?
	local out = Vector3.new(normal.X, 0, normal.Z)
	local far = 2
	if out.Magnitude < 0.5 then
		local side = cf:PointToObjectSpace(at).X
		out = cf.RightVector * (if side < 0 then -1 else 1)
		far = size.X / 2 - math.abs(side) + 1.5
	end
	local stand = at + out.Unit * far
	local ground = floorBy(car, stand, at.Y + 1)
	local height = if ground then at.Y - ground.Y else 0
	return if ground and height >= 0.3 and height <= 6.5 then ground else nil
end

-- (Level 14, timed in Studio 2026-12-27) Whether a player gets to a standing place just by walking round
-- the vehicle. Junction's van is parked along a wall with the courier bays' open doors in it: a spot across
-- from one could be reached, but only from inside, 200 studs round. So the places 2 studs out, all the way
-- round, are tried, and a stretch shorter than a side (a bay door is 5 studs wide) doesn't count.
local ROUND_STEP, ROUND_LEAST = 1.5, 8
local function wayRound(car: Model, cf: CFrame, size: Vector3): (Vector3) -> boolean
	local hx, hz = size.X / 2 + 2, size.Z / 2 + 2
	local corners =
		{ Vector3.new(-hx, 0, -hz), Vector3.new(hx, 0, -hz), Vector3.new(hx, 0, hz), Vector3.new(-hx, 0, hz) }
	local places: { Vector3 }, open: { boolean } = {}, {}
	for i, corner in corners do
		local to = corners[i % 4 + 1]
		local steps = math.ceil((to - corner).Magnitude / ROUND_STEP)
		for n = 0, steps - 1 do
			local at = cf * corner:Lerp(to, n / steps)
			table.insert(places, at)
			table.insert(open, floorBy(car, at, at.Y + 1) ~= nil)
		end
	end
	local sides = Grid.stretches(open, math.ceil(ROUND_LEAST / ROUND_STEP))
	return function(stand: Vector3): boolean
		local best, nearest = 1, math.huge
		for i, at in places do
			local d = Vector3.new(at.X - stand.X, 0, at.Z - stand.Z).Magnitude
			if d < nearest then
				best, nearest = i, d
			end
		end
		return sides[best] == true
	end
end

-- Spots on the car's sides and top. Rays from outside the car find its real surface, so the mud
-- sits on the paint; each spot also gets the way the surface faces there.
-- (2026-12-20) A detail (`cars`): every car's spots, one after another, in a single step.
local function layoutCarSpots(site: Site, work: Jobs.Step, cars: { Model }?): ({ Vector3 }, { Vector3 })
	PropService.waitUntilReady()
	if cars and #cars > 0 then
		local spots, faces = {}, {}
		for _, one in cars do
			local more, moreFaces = layoutCarSpots({
				id = site.id,
				jobType = site.jobType,
				address = site.address,
				property = site.property,
				parts = site.parts,
				target = site.target,
				car = one,
				workable = site.vehicles ~= nil,
			}, work)
			table.move(more, 1, #more, #spots + 1, spots)
			table.move(moreFaces, 1, #moreFaces, #faces + 1, faces)
		end
		return spots, faces
	end
	local car = carAt(site)
	if not car then
		warn(`[JobService] no car at {site.address}`)
		return {}, {}
	end
	local cf, size = car:GetBoundingBox()
	if site.workable and size.X > size.Z then
		-- (a model whose front isn't its Z: turned, so its length is)
		cf, size = cf * CFrame.Angles(0, math.pi / 2, 0), Vector3.new(size.Z, size.Y, size.X)
	end
	local body = {}
	-- (Level 11) a library car's body is in its own models; its collider can't be hit anyway
	for _, p in if site.car then car:GetDescendants() else car:GetChildren() do
		-- (slot 12u, 2026-12-21) and nothing of a library vehicle's that can't be seen: the bigger
		-- vehicles' colliders (CabCollider, BedCollider, BodyCollider...), its root, hubs and
		-- signals, so the spots go on the paint the player sees. (Maplewood's car wash car: as before.)
		local hidden = site.car ~= nil
			and (p:IsA("BasePart") and p.Transparency >= 0.99 or p.Name:find("Collider$") ~= nil)
		if p:IsA("BasePart") and p.Name ~= "Lights" and p.Name ~= "Collider" and not hidden then
			table.insert(body, p)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = body
	local cells, normals = {}, {}
	local gap = work.cellSize
	local round = if site.workable then wayRound(car, cf, size) else nil
	local function cast(from: Vector3, direction: Vector3)
		local hit = Workspace:Raycast(from, direction, params)
		if not hit or hit.Normal.Y < -0.3 then
			return
		elseif round then
			local stand = standBy(car, cf, size, hit.Position, hit.Normal)
			if not stand or not round(stand) then
				return
			end
		end
		for _, other in cells do
			if (other - hit.Position).Magnitude < gap * 0.6 then
				return -- the top and side rays can land close together on a curved edge
			end
		end
		table.insert(cells, hit.Position)
		table.insert(normals, hit.Normal)
	end
	local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
	-- (2026-12-20, World's check at Precision Auto Spa) A library car's body takes no queries
	-- (CanQuery false, like every vehicle in the library), and a ray only hits parts that do, so no
	-- spot was found: the body takes queries while the rays are cast, then goes back, as Junction's
	-- livery builder does. Nothing yields in between.
	local queried: { BasePart } = {}
	for _, p in body do
		if not p.CanQuery then
			p.CanQuery = true
			table.insert(queried, p)
		end
	end
	local function castAll()
		-- Both sides, from above the wheels' middle up to the windows.
		for z = -hz + gap * 0.75, hz - gap * 0.5, gap do
			for y = -hy + 1, hy - 0.6, gap * 0.8 do
				for _, side in { -1, 1 } do
					cast(
						cf * Vector3.new(side * (hx + 2), y, z),
						cf:VectorToWorldSpace(Vector3.new(-side * (hx + 2), 0, 0))
					)
				end
			end
		end
		-- The top: hood, roof and trunk.
		for z = -hz + gap * 0.75, hz - gap * 0.5, gap do
			for x = -hx + 0.8, hx - 0.8, gap do
				-- (slot 12u, 2026-12-21) only what a player on the ground reaches: on a wide vehicle
				-- (the heavy-duty pickup, 8.4 across) the middle of the roof is out of the sponge's
				-- reach from either side. A library vehicle's only (Maplewood's car: as before).
				local fromSide = math.min(hx - math.abs(x), hz - math.abs(z)) + 0.3
				if site.car and fromSide > work.reach + work.ahead then
					continue
				end
				cast(cf * Vector3.new(x, hy + 2, z), cf:VectorToWorldSpace(Vector3.new(0, -(size.Y + 2), 0)))
			end
		end
	end
	local wanted = work.spots or Detailing.ROUND_SPOTS -- (Level 17) a rig's trailer has more, a car fewer
	local ok, problem = pcall(function()
		castAll()
		-- (QA, 2026-12-21) a library vehicle bigger than an SUV: its spots further apart, so it's
		-- about an SUV's work (Detailing.MAX_SPOTS_PER_CAR). Maplewood's car wash car: as before.
		-- (Level 14) a round's: closer together, until there are enough (Detailing.ROUND_SPOTS).
		for _ = 1, 3 do
			local other = if round
				then Detailing.closerGap(gap, #cells, wanted)
				elseif site.car then Detailing.widerGap(gap, #cells, work.coverage)
				else nil
			if not other then
				break
			end
			gap = other
			table.clear(cells)
			table.clear(normals)
			castAll()
		end
	end)
	for _, p in queried do
		p.CanQuery = false
	end
	if not ok then
		error(problem, 0)
	end
	if #cells == 0 then
		warn(`[JobService] no spots on the car at {site.address}`)
	end
	-- (Level 14) a round's vans and trucks: the same work on each, wherever it's parked
	local share = if round then wanted / math.max(1, #cells) else work.coverage
	local spots, faces = {}, {}
	for _, index in Grid.pick(#cells, math.min(1, share), random) do
		table.insert(spots, cells[index])
		table.insert(faces, normals[index])
	end
	return spots, faces
end

-- (Level 12) Scrubbing a restroom's toilets and sinks (Config/Floors `fixtures`): spots over what a
-- player sees standing in front of each one, its top and its front, fixture by fixture. Like the
-- library's cars, a model that takes no queries takes them while the rays are cast. (2026-12-25) A
-- mirror is one part, its glass alone. `clear` (a shop's counter): no spot on top where something
-- stands, or stands between it and the front, where the cloth couldn't reach.
local function layoutFixtureSpots(site: Site, work: Jobs.Step): ({ Vector3 }, { Vector3 })
	local place = site.fixtures
	local under = if place then findPath(place.under) else nil
	local found: { { model: PVInstance, look: any, x: number } } = {}
	for _, model in if under then under:GetDescendants() else {} do
		local look = (place :: Floors.Fixtures).names[model.Name]
		local room = model.Parent
		if look and model:IsA("PVInstance") and room and (place :: Floors.Fixtures).rooms[room.Name] then
			table.insert(found, { model = model, look = look, x = model:GetPivot().Position.X })
		end
	end
	table.sort(found, function(a, b)
		return a.x < b.x
	end)
	local spots, faces = {}, {}
	local gap = work.cellSize
	for _, fixture in found do
		-- its box, turned so that its front is -Z (the model's own box may be turned any way)
		local boxCF, size
		if fixture.model:IsA("Model") then
			boxCF, size = fixture.model:GetBoundingBox()
		else
			boxCF, size = (fixture.model :: BasePart).CFrame, (fixture.model :: BasePart).Size
		end
		local long = if size.X > size.Z then boxCF.RightVector else boxCF.LookVector
		local a = math.rad(
			if fixture.look.turned and math.abs(long.Z) > 0.7
				then fixture.look.turned
				else fixture.look.facing
		)
		local cf = CFrame.lookAlong(boxCF.Position, Vector3.new(math.sin(a), 0, -math.cos(a)))
		if math.abs(cf.LookVector:Dot(boxCF.LookVector)) < 0.7 then
			size = Vector3.new(size.Z, size.Y, size.X)
		end
		local body, queried = {}, {}
		local pieces = fixture.model:GetDescendants()
		table.insert(pieces, fixture.model)
		for _, p in pieces do
			if p:IsA("BasePart") and p.Transparency < 0.99 then
				table.insert(body, p)
				if not p.CanQuery then
					p.CanQuery = true
					table.insert(queried, p)
				end
			end
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = body
		local hy, hz = size.Y / 2, size.Z / 2
		-- something else on it at (x, z) in its own box, or between there and its front
		local function taken(x: number, z: number): boolean
			local room = CFrame.new(x, hy + 0.45, (z - hz) / 2)
			for _, solid in { true, false } do
				local over = OverlapParams.new()
				over.FilterType = Enum.RaycastFilterType.Exclude
				over.FilterDescendantsInstances = body
				over.RespectCanCollide = solid
				for _, p in Workspace:GetPartBoundsInBox(cf * room, Vector3.new(0.6, 0.6, z + hz + 0.1), over) do
					if p.Transparency < 0.99 then
						return true
					end
				end
			end
			return false
		end
		-- ((Level 15) the test room's test desk stands in front of half of a computer desk, and into its chair's corner)
		-- a desk, a bench or a chair is wiped only where there's somewhere beside it to stand, the cloth's reach away,
		-- with nothing solid between
		local stands: { Vector3 }?, solid = nil, nil
		if fixture.look.flat then
			local apart: { Instance } = table.clone(body)
			for _, other in Players:GetPlayers() do
				if other.Character then
					table.insert(apart, other.Character)
				end
			end
			local over = OverlapParams.new()
			over.FilterType = Enum.RaycastFilterType.Exclude
			over.FilterDescendantsInstances = apart
			over.RespectCanCollide = true
			solid = RaycastParams.new()
			solid.FilterType = Enum.RaycastFilterType.Exclude
			solid.FilterDescendantsInstances = apart
			solid.RespectCanCollide = true
			local free = {}
			local hx = size.X / 2
			local function try(x: number, z: number)
				local at = (cf * CFrame.new(x, hy, z)).Position
				if #Workspace:GetPartBoundsInBox(CFrame.new(at), Vector3.new(1.6, 3, 1.6), over) == 0 then
					table.insert(free, at + Vector3.new(0, 1, 0))
				end
			end
			for x = -hx - 1, hx + 1, 0.75 do
				try(x, -hz - 1)
				try(x, hz + 1)
			end
			for z = -hz, hz, 0.75 do
				try(-hx - 1, z)
				try(hx + 1, z)
			end
			stands = free
		end
		local function reached(x: number, z: number): boolean
			if not stands then
				return true
			end
			local at = (cf * CFrame.new(x, hy + 0.1, z)).Position
			for _, stand in stands do
				local way = at - stand
				if
					Vector3.new(way.X, 0, way.Z).Magnitude <= (work.ahead or 0) + work.reach - 0.3
					and not Workspace:Raycast(stand, way, solid)
				then
					return true
				end
			end
			return false
		end
		local first = #spots + 1
		local function cast(from: Vector3, direction: Vector3)
			local hit =
				Workspace:Raycast((cf * CFrame.new(from)).Position, cf:VectorToWorldSpace(direction), params)
			for i = first, if hit then #spots else 0 do
				if (spots[i] - (hit :: RaycastResult).Position).Magnitude < gap * 0.6 then
					return -- a top ray and a front ray that land together on a curved edge
				end
			end
			if hit and hit.Normal.Y > -0.3 then
				table.insert(spots, hit.Position)
				table.insert(faces, hit.Normal)
			end
		end
		local cols, rows = Grid.layout(size.X, size.Z, gap)
		for row = 1, if size.Z < gap / 2 then 0 else rows do -- (not a mirror's edge)
			for col = 1, cols do
				local x, z = Grid.cellOffset(col, row, cols, rows, size.X, size.Z)
				if not (fixture.look.clear and taken(x, z)) and reached(x, z) then
					cast(Vector3.new(x, hy + 1, z), Vector3.new(0, -(size.Y + 1), 0))
				end
			end
		end
		local tall = size.Y * (1 - fixture.look.from)
		local across, up = Grid.layout(size.X, tall, gap)
		for row = 1, if fixture.look.flat then 0 else up do
			for col = 1, across do
				local x, y = Grid.cellOffset(col, row, across, up, size.X, tall)
				cast(Vector3.new(x, hy - tall / 2 + y, -hz - 1), Vector3.new(0, 0, size.Z + 1))
			end
		end
		for _, p in queried do
			p.CanQuery = false
		end
	end
	if #spots == 0 then
		warn(`[JobService] no toilets, sinks or counters to clean at {site.address}`)
	end
	return spots, faces
end

-- (Level 12) A yellow "Wet floor" sign, two panels leaning on each other, where the job's floor says
-- (Config/Floors `sign`), until the job ends.
local function setOutSign(job: Job, sign: { number }, floorY: number)
	local model = Instance.new("Model")
	model.Name = "WetFloorSign"
	local at = CFrame.new(sign[1], floorY, sign[2]) * CFrame.Angles(0, -math.rad(sign[3]), 0)
	for _, side in { 0, math.pi } do
		local panel = Instance.new("Part")
		panel.Name = "Panel"
		panel.Anchored = true
		panel.CanCollide = false
		panel.CanQuery = false
		panel.CanTouch = false
		panel.Size = Vector3.new(1, 2.1, 0.06)
		panel.Color = Color3.fromRGB(246, 201, 20)
		panel.Material = Enum.Material.SmoothPlastic
		-- its foot forward, its top on the other panel's
		panel.CFrame = at
			* CFrame.Angles(0, side, 0)
			* CFrame.new(0, 1.03, -0.21)
			* CFrame.Angles(math.rad(11), 0, 0)
		panel.Parent = model
		local face = Instance.new("SurfaceGui")
		face.Face = Enum.NormalId.Front
		face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		face.PixelsPerStud = 60
		face.LightInfluence = 1
		face.Parent = panel
		for _, row in { { "CAUTION", 0.14, 0.32 }, { "WET", 0.4, 0.62 }, { "FLOOR", 0.62, 0.84 } } do
			local words = Instance.new("TextLabel")
			words.BackgroundTransparency = 1
			words.Position = UDim2.fromScale(0.1, row[2] :: number)
			words.Size = UDim2.fromScale(0.8, (row[3] :: number) - (row[2] :: number))
			words.FontFace = Font.fromEnum(Enum.Font.GothamBold)
			words.TextScaled = true
			words.TextColor3 = Color3.fromRGB(28, 28, 28)
			words.Text = row[1] :: string
			words.Parent = face
		end
	end
	model.Parent = Workspace
	table.insert(job.extras, model)
end

-- (Level 12) Trunk orders: the boxes waiting on the pickup counter from the accept on
-- (Config/WorkSites TRUNK_ORDERS), the same boxes Market Restock's order is.
local function setOutTrunkOrders(player: Player, job: Job)
	local order = Groceries.ORDERS.MarketRestock
	job.waiting = {}
	for _, at in WorkSites.TRUNK_ORDERS.boxes do
		local box = PropService.build(order.carry, CFrame.new(at[1], at[2], at[3]), order.scale, nil)
		if box and jobs[player] == job and job.phase == "Travel" then
			box.Name = "TrunkOrder"
			box:PivotTo(box:GetPivot() + Vector3.new(0, box:GetExtentsSize().Y / 2, 0))
			box.Parent = Workspace
			table.insert(job.extras, box)
			table.insert(job.waiting :: { Model }, box)
		elseif box then
			box:Destroy()
		end
	end
end

-- (Level 12) Trunk orders, after a stop: at the counter the next box comes into the player's hands,
-- at a car their hands are empty again (each screen shows the box go into the trunk).
local function carryNext(player: Player, job: Job)
	local step = Jobs[job.jobId].steps[1]
	if not step.orders then
		return
	elseif job.counts[1] % 2 == 1 then
		local taken = job.waiting and table.remove(job.waiting)
		if taken then
			taken:Destroy()
		end
		EquipmentService.give(player, "Box", 0, "MarketRestock")
	else
		EquipmentService.give(player, step.tool, 0)
	end
end

-- (Level 14) The cars a detail's step is done on: all of them, or those on one of its two lots
-- (Config/Jobs `lot`).
local function carsOf(job: Job, site: Site, step: Jobs.Step): { Model }?
	if not step.lot or not job.carModels then
		return job.carModels
	end
	local out = {}
	for _, car in job.carModels do
		local beside = site.nextDoor ~= nil and table.find(site.nextDoor, car) ~= nil
		if beside == (step.lot == "NextDoor") then
			table.insert(out, car)
		end
	end
	return out
end

-- A soap bucket set down on the driveway beside the car (gone when the job ends).
-- (Level 14) A round's: beside the vehicle whose soaping begins at step `s`, out past its first spot.
local function setOutBucket(job: Job, site: Site, s: number?)
	local step = Jobs[job.jobId].steps[s or 1]
	local one = if step.vehicle and job.carModels then job.carModels[step.vehicle] else nil
	if step.lot == "NextDoor" then
		one = (carsOf(job, site, step) or {})[1] -- the detail's cars on the lot next door
	end
	local car = one or carAt(site)
	if not car then
		return
	end
	local cf, size = car:GetBoundingBox()
	local scale = 0.9
	local ground = cf.Position.Y - size.Y / 2
	local at = (cf * CFrame.new(size.X / 2 + 1.5, 0, -size.Z * 0.2)).Position
	if one then
		local range = job.steps[s or 1]
		local spot = range and job.spots[range.first]
		local stand = if spot then standBy(one, cf, size, spot, job.normals[range.first]) else nil
		if not stand then
			return
		end
		at, ground = stand, stand.Y
	end
	local bucket = PropService.build(
		"Bucket",
		CFrame.new(at.X, ground + 1.431 * scale / 2, at.Z)
			* CFrame.Angles(0, math.rad(random:NextNumber(0, 360)), 0),
		scale,
		car.Parent
	)
	if bucket then
		table.insert(job.extras, bucket)
	end
end

-- Where the machine may stand, from the player: left, right, behind left, behind right, behind.
local WASHER_SPOTS = {
	Vector3.new(-1, 0, 0),
	Vector3.new(1, 0, 0),
	Vector3.new(-0.75, 0, 0.75),
	Vector3.new(0.75, 0, 0.75),
	Vector3.new(0, 0, 1),
}
-- Whether nothing solid stands where the machine would (players don't count).
local function washerFits(at: Vector3, size: Vector3): boolean
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local ignore: { Instance } = { Workspace.Terrain }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local wide = math.max(size.X, size.Z)
	local box = Vector3.new(wide, size.Y - 0.6, wide)
	return #Workspace:GetPartBoundsInBox(CFrame.new(at + Vector3.new(0, 0.3, 0)), box, params) == 0
end

-- The pressure washer machine, set down beside the player where they start (gone when the job
-- ends). Loads in the background; dropped if the job has ended by then.
local function setOutWasher(player: Player, job: Job)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	-- In the Hartwell look of the pressure washer the player chose (with its plate).
	local look = Hartwell.prop("WasherMachine", EquipmentService.tierFor(player, "PressureWasher"))
	local scale = 1.15
	local size = Props[look].size * scale
	-- On the player's left, or (2026-12-24: the Commercial machine is bigger) where there's room for
	-- it: not in a wall or a rail, nor over a dock's edge. Nowhere clear: on the left as before.
	local out = 2 + size.Z / 2 -- (2.6 for the Standard machine)
	local at: Vector3?
	for _, side in WASHER_SPOTS do
		local beside = (root.CFrame * CFrame.new(side.X * out, 0, side.Z * out + 0.5)).Position
		local ground = groundAt(beside.X, beside.Z)
		local place = Vector3.new(beside.X, ground + size.Y / 2, beside.Z)
		at = at or place
		if math.abs(ground - groundAt(root.Position.X, root.Position.Z)) < 1 and washerFits(place, size) then
			at = place
			break
		end
	end
	local place = at :: Vector3
	local face = Vector3.new(root.Position.X, place.Y, root.Position.Z)
	local machine = PropService.build(look, CFrame.lookAt(place, face), scale, nil)
	if not machine then
		return
	elseif jobs[player] ~= job then
		machine:Destroy()
		return
	end
	machine.Name = "PressureWasherMachine"
	-- (Level 13) one machine: the last place washed's goes as this one is set down
	for i = #job.extras, 1, -1 do
		if job.extras[i].Name == machine.Name then
			job.extras[i]:Destroy()
			table.remove(job.extras, i)
		end
	end
	local body = machine:FindFirstChildWhichIsA("BasePart")
	if body then
		Hartwell.dress(body, look, scale)
	end
	-- whose it is: their screens draw its hose to that player's spray gun (HoseController)
	machine:SetAttribute("Owner", player.UserId)
	for _, p in machine:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = true
			p.CanCollide = false
		end
	end
	machine.Parent = Workspace
	table.insert(job.extras, machine)
end

-- Spots on the glass of the building's panes (just outside it), whole panes, front ones first,
-- up to Windows.MAX_SPOTS. Each spot faces out of the building. (Level 15) Also each one's window, by its
-- place in the building's list (a stack of panes is one window: its lowest's), and where to stand for it.
local function layoutWindowSpots(
	site: Site,
	step: Jobs.Step
): ({ Vector3 }, { Vector3 }, { number }, { Vector3 })
	local panes = site.panes or {}
	local front = site.parts[1].Position
	local cellsOf, counts, distances = {}, {}, {}
	local standsOf = {}
	local seen: { Windows.Seen } = {}
	for i, pane in panes do
		local n, at = pane.normal, pane.face.Position
		seen[i] = {
			across = at.Z * n.X - at.X * n.Z,
			width = pane.width,
			low = at.Y - pane.height / 2,
			high = at.Y + pane.height / 2,
			wall = string.format("%.1f %.1f %.0f", n.X + 0, n.Z + 0, at:Dot(n)),
		}
	end
	local stacks = Windows.stacks(seen)
	for i, pane in panes do
		-- Only the patches a player can stand in front of (or close beside).
		cellsOf[i], standsOf[i] = {}, {}
		local column: { [number]: Vector3 | false } = {} -- (the same place all the way up the glass)
		for _, cell in Windows.cells(pane.width, pane.height, step.cellSize) do
			if column[cell[1]] == nil then
				local stand = standFor(pane.face, pane.normal, cell[1], site.glass)
				column[cell[1]] = if stand
					then roomFor(pane.face, pane.normal, cell[1], site.glass) or stand
					else false
			end
			local stand = column[cell[1]]
			if stand then
				table.insert(cellsOf[i], cell)
				table.insert(standsOf[i], stand)
			end
		end
		-- (Level 15) from the window's middle, where a player reaches all of it; a wide one's ends from their own
		local middle: Vector3?, off = nil, math.huge
		for _, stand in standsOf[i] do
			local away = math.abs((stand - pane.face.Position):Dot(pane.face.RightVector))
			if away < off - 0.01 then
				middle, off = stand, away
			end
		end
		for k, stand in standsOf[i] do
			if middle and (stand - middle).Magnitude <= WorkRoute.SIDESTEP then
				standsOf[i][k] = middle
			end
		end
		counts[i] = #cellsOf[i]
		distances[i] = (pane.stand - front).Magnitude
	end
	local spots, normals, windows, stands = {}, {}, {}, {}
	-- (Julie's playtest, 2026-12-20, section 3) a building with glass for several jobs: the groups
	-- of panes in turn, the front's first
	local groups = Windows.groups(counts, distances, function(a: number, b: number): number
		return (panes[a].stand - panes[b].stand).Magnitude
	end, site.maxSpots or Windows.MAX_SPOTS)
	site.turn = (site.turn or 0) + 1
	local chosen = groups[(site.turn - 1) % math.max(1, #groups) + 1] or {}
	for _, i in chosen do
		local pane = panes[i]
		for k, cell in cellsOf[i] do
			local at = pane.face * Vector3.new(cell[1], cell[2], 0)
			table.insert(spots, at + pane.normal * 0.05)
			table.insert(normals, pane.normal)
			table.insert(windows, stacks[i])
			table.insert(stands, standsOf[i][k])
		end
	end
	return spots, normals, windows, stands
end

-- Lays the fallen leaves over the site, like a lawn's grass (blocked cells left out), each on the
-- ground where it is (a sidewalk is higher than the street edge).
local function layoutYardSpots(site: Site, step: Jobs.Step): { Vector3 }
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = table.clone(site.parts)
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local spots = {}
	local room = step.surface == "Room"
	-- (Julie's Level 11 and 12 playtest, 2026-12-20, section 4) Outdoors the piece goes down onto
	-- what a player walks on, never onto something standing there (a trailer's deck, a bench's
	-- seat): only what collides is hit, and a piece that would still sit up on a part, not the
	-- ground, isn't put out.
	local down = params
	if not room then
		down = RaycastParams.new()
		down.FilterType = Enum.RaycastFilterType.Exclude
		down.FilterDescendantsInstances = ignore
		down.RespectCanCollide = true
	end
	for _, spot in layoutSpots(site, step) do
		local hit = Workspace:Raycast(spot + Vector3.new(0, 2.5, 0), Vector3.new(0, -5, 0), down)
		if not room and hit and hit.Instance ~= Workspace.Terrain and hit.Position.Y - spot.Y > 0.75 then
			continue
		end
		local at = if hit then hit.Position else spot
		-- Indoors, only open floor: nothing under the stairs (their risers don't collide) or on the
		-- stairs' hidden ramp, where a player could never find the piece (2026-12-12, 12 Oak Ln).
		if room then
			local floorY = site.floorY or spot.Y
			local over =
				Workspace:Raycast(at + Vector3.new(0, 0.2, 0), Vector3.new(0, ROOM_HEADROOM, 0), params)
			if over or at.Y - floorY > 0.5 then
				continue
			end
		end
		table.insert(spots, at)
	end
	return spots
end

-- (Level 14) A home's back fence: patches over the boards' side toward the house, where a player can
-- stand to paint them: not behind the back bed's plants, or anything else against the fence.
local MULCH_CLEAR = 0.8
local function layoutBoardSpots(site: Site, step: Jobs.Step): ({ Vector3 }, { Vector3 })
	local spots, faces = {}, {}
	local inward = -(site.back or Vector3.zAxis)
	local bed = site.lot and site.lot:FindFirstChild("Bed")
	local mulch: { BasePart } = {}
	for _, part in if bed then bed:GetDescendants() else {} do
		if part:IsA("BasePart") and part.Name == "Mulch" then
			table.insert(mulch, part)
		end
	end
	local function clearOfBed(at: Vector3): boolean
		for _, disc in mulch do
			local away = Vector3.new(at.X - disc.Position.X, 0, at.Z - disc.Position.Z).Magnitude
			if away < math.max(disc.Size.Y, disc.Size.Z) / 2 + MULCH_CLEAR then
				return false
			end
		end
		return true
	end
	for _, board in site.boards or {} do
		local along = inward:Cross(Vector3.yAxis)
		local function across(v: Vector3): number
			local s, cf = board.Size, board.CFrame
			return math.abs(cf.RightVector:Dot(v)) * s.X
				+ math.abs(cf.UpVector:Dot(v)) * s.Y
				+ math.abs(cf.LookVector:Dot(v)) * s.Z
		end
		local face = board.Position + inward * (across(inward) / 2)
		local open: { [number]: boolean } = {} -- (by column: the same place to stand all the way up)
		for _, cell in Windows.cells(across(along), across(Vector3.yAxis), step.cellSize) do
			local column = cell[1]
			local at = face + along * column + Vector3.yAxis * cell[2]
			if open[column] == nil then
				local stand = at + inward * 2
				local ground = groundAt(stand.X, stand.Z, true)
				open[column] = clearOfBed(stand) and standable(stand.X, ground, stand.Z)
			end
			if open[column] then
				table.insert(spots, at)
				table.insert(faces, inward)
			end
		end
	end
	return spots, faces
end

-- (Level 13) Paint on the ground: step `s`'s coat (Config/PaintedGround), each spot at the paint's own
-- height, and none where something stands on it (a parked vehicle, a post).
local function layoutPaintSpots(site: Site, step: Jobs.Step, s: number): { Vector3 }
	local place = site.paint
	local coat = place and place.coats[s]
	local spots = {}
	if not place or not coat then
		return spots
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore: { Instance } = {}
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local solids: { Solid } = {}
	local far = 40 -- (a bike lane's stretch is longer: as far as its own ends)
	for _, part in site.parts do
		far = math.max(far, (part.Position - site.target).Magnitude + part.Size.Magnitude / 2 + 5)
	end
	for _, solid in solidsHidden() do
		if (solid.at - site.target).Magnitude <= far + solid.radius then
			table.insert(solids, solid)
		end
	end
	local size = Vector3.new(0.6, SPOT_HEADROOM - 0.6, 0.6)
	for _, at in PaintedGround.spots(coat, step.cellSize) do
		local spot = Vector3.new(at[1], place.y + coat.top, at[2])
		local blocked = underHidden(spot, solids)
		if not blocked then
			for _, hit in
				Workspace:GetPartBoundsInBox(
					CFrame.new(spot + Vector3.new(0, 0.3 + size.Y / 2, 0)),
					size,
					params
				)
			do
				if hit.CanCollide then
					blocked = true
					break
				end
			end
		end
		if not blocked then
			table.insert(spots, spot)
		end
	end
	return spots
end

-- House cleaning: spots of dust on the tops of the unit's dusty furniture (placeholders marked
-- "Dusty" with the height of the top; PropService put the furniture in them). Nothing where
-- something stands on the top (the TV on its stand).
local function layoutFurnitureSpots(site: Site, step: Jobs.Step): { Vector3 }
	local spots = {}
	local unit = site.unit
	if not unit then
		return spots
	end
	for _, holder in unit:GetDescendants() do
		local height = holder:GetAttribute("Dusty")
		if not (holder:IsA("BasePart") and type(height) == "number") then
			continue
		end
		-- the furniture itself (the prop fitted into this placeholder) doesn't count as in the way
		local own: { Instance } = { holder }
		for _, model in (holder.Parent :: Instance):GetChildren() do
			if model:IsA("Model") and (model:GetPivot().Position - holder.Position).Magnitude < 0.05 then
				table.insert(own, model)
			end
		end
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = own
		local top = holder.CFrame * CFrame.new(0, height - holder.Size.Y / 2, 0)
		local cols, rows = Grid.layout(holder.Size.X, holder.Size.Z, step.cellSize)
		local probe = Vector3.new(holder.Size.X / cols * 0.8, 0.6, holder.Size.Z / rows * 0.8)
		for row = 1, rows do
			for col = 1, cols do
				local x, z = Grid.cellOffset(col, row, cols, rows, holder.Size.X, holder.Size.Z)
				local at = top * CFrame.new(x, 0, z)
				local inWay = false
				for _, hit in Workspace:GetPartBoundsInBox(at * CFrame.new(0, 0.4, 0), probe, params) do
					if hit.CanCollide and hit.Transparency < 1 then
						inWay = true
						break
					end
				end
				if not inWay then
					table.insert(spots, at.Position)
				end
			end
		end
	end
	return spots
end

-- Fence painting: one spot on the street face of each picket and post, along the fence (west to
-- east), and the picket (or post) each spot paints, for the screens.
local function layoutFenceSpots(site: Site): ({ Vector3 }, { Vector3 }, { Instance })
	local found = {}
	for _, piece in if site.fence then site.fence:GetDescendants() else {} do
		local board = piece:FindFirstChild("Board") or piece:FindFirstChild("Shaft")
		if piece:IsA("Model") and board and board:IsA("BasePart") then
			local out = board.CFrame.LookVector -- the street side
			table.insert(found, {
				at = board.Position + out * (board.Size.Z / 2),
				normal = out,
				piece = piece,
			})
		end
	end
	table.sort(found, function(a, b)
		return a.at.X < b.at.X
	end)
	local spots, normals, pieces = {}, {}, {}
	for _, f in found do
		table.insert(spots, f.at)
		table.insert(normals, f.normal)
		table.insert(pieces, f.piece)
	end
	return spots, normals, pieces
end

local function removeExtras(job: Job)
	for _, extra in job.extras do
		extra:Destroy()
	end
	table.clear(job.extras)
end

-- The houses other deliveries are heading to: single orders' drop-offs, and routes' doors not
-- yet delivered to (each is let go as soon as its package is handed over). Deliveries go to houses
-- nobody else is heading to when there are enough; houses are never held.
local function busyDrops(except: Job): { [string]: boolean }
	local busy = {}
	for _, other in jobs do
		if other == except then
			continue
		elseif other.parcels then
			for _, parcel in other.parcels do
				if parcel.drop and parcel.state ~= "Delivered" then
					busy[parcel.drop] = true
				end
			end
		elseif other.dropOff then
			busy[other.dropOff] = true
		end
	end
	return busy
end

-- The fastest any vehicle that may carry this route goes (the server's limit), for each leg's
-- shortest time.
local function fastestFor(route: Deliveries.Route): number
	local best = 0
	for _, vehicle in Vehicles.LIST do
		if table.find(route.transport, vehicle.kind) then
			best = math.max(best, vehicle.limit)
		end
	end
	return if best > 0 then best else Deliveries.SPEED
end

-- (Milestone 7A) A route at its pickup: a different house for each package (ones nobody else is
-- heading to first), the stops in the shortest order over the whole route (Util/DeliveryRoute),
-- the tip's target time and each leg's shortest time. The stops for the job's Delivery step.
local function routeLegs(job: Job, site: Site): { [string]: { DogWalks.Stop } }
	local parcels = job.parcels :: { Parcel }
	local route = Deliveries.byId[Jobs[job.jobId].cargoRoute :: string]
	local busy = busyDrops(job)
	local free, taken = {}, {}
	for _, address in Groceries.MARKET_ORDERS do
		if doorstep(address) then
			table.insert(if busy[address] then taken else free, address)
		end
	end
	for _, list in { free, taken } do
		for i = #list, 2, -1 do
			local j = random:NextInteger(1, i)
			list[i], list[j] = list[j], list[i]
		end
	end
	local houses = table.move(taken, 1, #taken, #free + 1, free)
	local from = site.parts[1].Position
	local start = { x = from.X, z = from.Z }
	local stops: { DeliveryRoute.Stop }, names, heights, places = {}, {}, {}, {}
	-- The other counters (the Main Street route): a pickup stop each, at the counter's own floor.
	local pickupOf: { [number]: string } = {} -- stop index -> counter (ORDERS job id)
	local stopOfPickup: { [string]: number } = {}
	for _, pickup in route.pickups do
		local marker = counterMarkers[pickup]
		if pickup ~= route.pickups[1] and marker and not stopOfPickup[pickup] then
			table.insert(stops, { kind = "Pickup", at = { x = marker.Position.X, z = marker.Position.Z } })
			local n = #stops
			pickupOf[n], stopOfPickup[pickup] = pickup, n
			names[n] = Jobs[pickup] and Jobs[pickup].pickupName
				or Groceries.ORDERS[pickup] and Groceries.ORDERS[pickup].pickupName
				or "the counter"
			places[n] = names[n]
			heights[n] = marker.Position.Y
		end
	end
	local parcelOf: { [number]: number } = {} -- stop index -> package index
	for i, parcel in parcels do
		-- (Level 12) a business's counter (Westbridge's rounds): inside, on its floor
		local counter = route.drops and route.drops[(i - 1) % #route.drops + 1]
		local at: Vector3?, name: string
		if counter then
			parcel.drop = counter.name
			at, name = counterPoint(counter), counter.name
		else
			parcel.drop = houses[(i - 1) % math.max(#houses, 1) + 1]
			at, name = doorstep(parcel.drop or "")
		end
		local point = at or from
		-- a package from a later counter is delivered after it's picked up there
		table.insert(
			stops,
			{ kind = "Drop", at = { x = point.X, z = point.Z }, needs = stopOfPickup[parcel.pickup] }
		)
		local n = #stops
		parcelOf[n] = i
		names[n] = name
		places[n] = parcel.drop or name
		if counter and at then
			heights[n] = at.Y
		end
	end
	local order = DeliveryRoute.bestOrder(start, stops)
	local lengths = DeliveryRoute.legs(start, stops, order)
	job.targetSeconds = DeliveryRoute.targetSeconds(lengths, stops, order, ROUTE_TIMING)
	local limit = fastestFor(route)
	local parcelAt, pickupAt, placeAt, legMin, total, out = {}, {}, {}, {}, 0, {}
	-- (a route job has one step, its stops: spot k is stop k)
	for k, i in order do
		if parcelOf[i] then
			parcels[parcelOf[i]].stop = k
			parcelAt[k] = parcelOf[i]
		else
			pickupAt[k] = pickupOf[i]
		end
		placeAt[k] = places[i]
		legMin[k] = DeliveryRoute.minSeconds(lengths[k], limit)
		total += legMin[k]
		table.insert(out, { name = names[i], x = stops[i].at.x, z = stops[i].at.z, y = heights[i] } :: any)
	end
	job.parcelAt, job.pickupAt, job.placeAt, job.legMin = parcelAt, pickupAt, placeAt, legMin
	job.minSeconds = total
	job.dropOff = placeAt[1]
	return { Delivery = out }
end

-- The player got to the site: lay out every step's spots and start the clock.
local function startWork(job: Job, site: Site)
	local def = Jobs[job.jobId]
	job.phase = "Working"
	if worksLike(job.jobId) == "LeafBlowing" then
		-- Leaf blowing's minimum depends on the place: a shop sidewalk has far fewer leaves than a
		-- house lawn (Config/Leaves). The job's own minSeconds is the smallest of them.
		local place = Leaves.placeFor(job.jobId, site.address) -- (Wave A) the job's own area first
		job.minSeconds = if place then place.minSeconds else Leaves.HOUSE_MIN_SECONDS
	elseif worksLike(job.jobId) == "GroundsCleanup" then
		-- Grounds cleanup's too: the playground has far less litter than the park's paths (Config/Grounds).
		job.minSeconds = site.minSeconds
	end
	-- (2026-12-20) a detail: its own number of cars' minimum (Config/Detailing)
	for _, size in def.carSizes or {} do
		if job.carModels and size.cars == #job.carModels then
			job.minSeconds = size.minSeconds
		end
	end
	-- (Level 11) a new event: the last one's pieces go. (Level 15) And for any work on the place they
	-- stand on: nobody mows round a party's tables.
	clearSetOut(site.id)
	for _, area in stepAreas(site) do
		clearSetOut(area)
	end
	if site.layout then
		job.setupItems = {}
		job.pieces = {}
		-- (Level 12) the scenery (serving's chairs and tables), out from the start
		for _, mark in site.layout.marks do
			if mark.step == 0 then
				local a = math.rad(mark.facing)
				placePiece(
					site.id,
					mark.item,
					Vector3.new(math.sin(a), 0, -math.cos(a)),
					Vector3.new(mark.x, mark.y or site.layout.y, mark.z)
				)
			end
		end
	end
	job.back = site.back
	job.startedAt = os.clock()
	job.stepStartedAt = os.clock()
	job.spots, job.normals, job.steps, job.counts = {}, {}, {}, {}
	job.earned, job.measured = {}, {}
	-- A dog walk: one of the pickup's routes, its stops in three parts (Config/DogWalks).
	local legs: { [string]: { DogWalks.Stop } } = {}
	-- A group walk: which dog (its slot in job.pack) changes hands at each stop of a part.
	local handDogs: { [string]: { number } } = {}
	if def.steps[1] and def.steps[1].route == "Delivery" and job.parcels then
		-- (Milestone 7A) A route: every package picked up now, its doors in the best order.
		legs = routeLegs(job, site)
		job.stopNames = {}
		removeExtras(job) -- the stack on the counter is in the player's hands now
		local later = {}
		for _, pickup in job.pickupAt or {} do
			later[pickup] = true
		end
		for _, parcel in job.parcels do
			if not later[parcel.pickup] and DeliveryRoute.canMove(parcel.state, "Carried") then
				parcel.state = "Carried" -- (the others wait on their own counters)
			end
		end
	elseif def.steps[1] and def.steps[1].route == "Delivery" then
		-- An order: picked up now, taken to the customer's front door, or for a shop's order to a
		-- house no other delivery is heading to (Config/Groceries).
		local npc = NPCs[job.npcId]
		local order = Groceries.ORDERS[job.jobId]
		local at: Vector3?, name: string, drop: string
		if order and order.drops and #order.drops > 0 then
			-- (Level 11) a business's package, to another business's counter (inside, on its floor)
			-- ((Level 12) not one whose buffet tables are out for another job's boxes)
			local free = {}
			for _, p in order.drops do
				if not propsOut[p.name] then
					table.insert(free, p)
				end
			end
			local choices = if #free > 0 then free else order.drops
			local point = choices[random:NextInteger(1, #choices)]
			at, name, drop = counterPoint(point), point.name, point.name
		else
			drop = npc and Groceries.dropOffKind(npc.kind, npc.address)
				or Groceries.pickHouse(busyDrops(job), function(n)
					return random:NextInteger(1, n)
				end)
			at, name = doorstep(drop)
		end
		if at then
			local stop: any = { name = name, x = at.X, z = at.Z }
			if order and order.drops then
				stop.y = at.Y
			end
			legs = { Delivery = { stop } }
			local from = site.parts[1].Position
			-- (Level 12) a trip back with the empties ends at the pickup counter, on its floor
			job.dropAt = at
			local pickupAt = (order and (order.at or order.counter)) and counterPoint(order :: any) or nil
			local back = pickupAt or from
			job.pickupStop = { name = def.pickupName or "the pickup", x = back.X, z = back.Z, y = back.Y }
			job.dropOff = if drop == "Apartment" then Groceries.APARTMENT_NAME else drop
			for _, step in def.steps do
				if step.putAway then
					setOutStoreProps(job, drop) -- ((Level 12) set out while the job is on)
					break
				end
			end
			job.targetSeconds = deliveryTargets[`{job.jobId}|{drop}`]
				or Groceries.targetSeconds(
					(Vector3.new(at.X, 0, at.Z) - Vector3.new(from.X, 0, from.Z)).Magnitude * 1.4
				)
			-- (2026-12-14) ridden all the way now: no sooner than the fastest vehicle could get there
			local fastest = Vehicles.WALK_LIMIT
			for _, vehicle in Vehicles.LIST do
				fastest = math.max(fastest, vehicle.limit)
			end
			job.minSeconds = DeliveryRoute.minSeconds((at - from).Magnitude, fastest)
		end
		job.stopNames = {}
		removeExtras(job) -- the bags on the counter are in the player's hands now
	elseif def.steps[1] and def.steps[1].stops then
		-- (Level 12) the job's own stops (event serving's trays, to the event)
		local own = {}
		for _, stop in def.steps[1].stops do
			table.insert(
				own,
				{ name = stop.name, x = stop.x, z = stop.z, y = stop.y, load = stop.load } :: any
			)
		end
		if def.steps[1].orders then
			-- (trunk orders) the cars in a new order each time, each after its stop at the counter
			for k = #own // 2, 2, -1 do
				local other = random:NextInteger(1, k)
				own[k * 2], own[other * 2] = own[other * 2], own[k * 2]
			end
			job.targetSeconds = (def.steps[1].orderSeconds or 25) * (#own // 2)
		end
		legs = { [def.steps[1].route or "Out"] = own }
		job.stopNames = {}
	elseif DogWalks.WALKS[job.jobId] then
		-- (from Level 10 on) collect the others, their favorite places in any order, take each home
		local function dogName(owner: string): string
			local npc = NPCs[owner]
			return if npc and npc.dog then npc.dog.name else "the dog"
		end
		local function pick(n: number): number
			return random:NextInteger(1, n)
		end
		local collect, places, back, collectDogs, backDogs =
			DogWalks.walkLegs(job.jobId, job.npcId, dogName, pick)
		legs = { Collect = collect, Places = places, Back = back }
		handDogs = { Collect = collectDogs, Back = backDogs }
		job.handOver = {}
		job.stopNames = {}
		job.outing = DogOuting.new(#collectDogs + 1, #places, pick)
	elseif def.steps[1] and def.steps[1].surface == "Route" then
		if job.pack and #job.pack > 0 then
			-- A group walk: collect the other dogs, walk a park loop, take each one home.
			local ids = DogWalks.GROUP_ROUTES
			local routeId = ids[random:NextInteger(1, #ids)]
			local pack = {}
			for _, id in job.pack do
				local npc = NPCs[id]
				table.insert(pack, {
					name = if npc and npc.dog then npc.dog.name else "the dog",
					address = if npc then npc.address else site.address,
				})
			end
			local collect, out, extras, back, collectDogs, backDogs =
				DogWalks.groupLegs(DogWalks.ROUTES[routeId], pack)
			legs = { Collect = collect, Out = out, Extras = extras, Back = back }
			handDogs = { Collect = collectDogs, Back = backDogs }
			job.routeId = routeId
			job.handOver = {}
			job.stopNames = {}
		end
		if not job.handOver then
			local pickup = DogWalks.PICKUPS[site.address]
			local ids = if pickup then pickup.routes else {}
			local routeId = ids[random:NextInteger(1, math.max(#ids, 1))]
			local route = routeId and DogWalks.ROUTES[routeId]
			if route and pickup then
				local out, extras, back = DogWalks.legs(route, pickup)
				legs = { Out = out, Extras = extras, Back = back }
				job.routeId = routeId
			end
			job.stopNames = {}
		end
	end
	for s, step in def.steps do
		local cars = carsOf(job, site, step)
		if step.lot == "NextDoor" and not (cars and #cars > 0) then
			break -- (Level 14) every car on its own lot: nothing next door, so no steps for it
		end
		local same = step.sameSpotsAs and job.steps[step.sameSpotsAs]
		local positions: { Vector3 }, faces: { Vector3 }
		local windows: { number }?, standing: { Vector3 }? = nil, nil
		local at = stepSite(job, s) or site -- (Level 11) a step worked at a neighbouring place
		if same then
			positions = table.move(job.spots, same.first, same.last, 1, {})
			faces = table.move(job.normals, same.first, same.last, 1, {})
			if step.surface == "Window" and job.windowOf and job.standAt then
				windows = table.move(job.windowOf :: any, same.first, same.last, 1, {})
				standing = table.move(job.standAt :: any, same.first, same.last, 1, {})
			end
		elseif step.surface == "Car" then
			local one = if step.vehicle and job.carModels then job.carModels[step.vehicle] else nil
			positions, faces = layoutCarSpots(site, step, if one then { one } else cars)
		elseif step.surface == "Window" then
			positions, faces, windows, standing = layoutWindowSpots(at, step)
		elseif step.surface == "Fence" then
			local pieces
			positions, faces, pieces = layoutFenceSpots(site)
			job.boards = pieces -- (the fence is the only step: spot i paints pieces[i])
		elseif step.surface == "Layout" and step.putAway then
			-- (Level 12) a delivery's boxes, put away on the next marks at the business it went to
			positions = {}
			local marks = Groceries.STORES[job.dropOff or ""] or {}
			local used = job.storeUsed or 0
			local facings: { [number]: Vector3 } = job.storeFacing or {}
			job.storeFacing = facings
			local hangs: { [number]: boolean } = job.storeHang or {}
			job.storeHang = hangs
			local stands: { [number]: Vector3 } = job.storeStand or {}
			job.storeStand = stands
			for k = used + 1, math.min(used + step.putAway, #marks) do
				local mark = marks[k]
				local a = math.rad(mark.facing)
				facings[#job.spots + #positions + 1] = Vector3.new(math.sin(a), 0, -math.cos(a))
				hangs[#job.spots + #positions + 1] = mark.hang == true
				stands[#job.spots + #positions + 1] = Vector3.new(mark.stand.x, mark.stand.y, mark.stand.z)
				table.insert(positions, Vector3.new(mark.x, mark.y, mark.z))
			end
			job.storeUsed = used + step.putAway
			faces = table.create(#positions, Vector3.yAxis)
		elseif step.surface == "Layout" then
			-- (Level 11) this step's marks, each with its piece
			positions = {}
			local first0 = #job.spots + 1
			for _, mark in if site.layout then site.layout.marks else {} do
				if mark.step == s then
					local a = math.rad(mark.facing)
					local items = job.setupItems :: { [number]: { item: string, facing: Vector3 } }
					items[first0 + #positions] = {
						item = mark.item,
						facing = Vector3.new(math.sin(a), 0, -math.cos(a)),
					}
					table.insert(positions, Vector3.new(mark.x, mark.y or (site.layout :: any).y, mark.z))
				end
			end
			faces = table.create(#positions, Vector3.yAxis)
		elseif step.surface == "Pallets" then
			-- (Level 14) one for each task: the forklift reports them (forkliftEvent), nobody walks to them
			positions = table.create(if job.run then #job.run.tasks else 0, site.target)
			faces = table.create(#positions, Vector3.yAxis)
		elseif step.surface == "Visits" then
			positions = Led.layoutVisits(job)
			faces = table.create(#positions, Vector3.yAxis)
		elseif step.surface == "Furniture" then
			positions = layoutFurnitureSpots(at, step)
			faces = table.create(#positions, Vector3.yAxis)
		elseif step.surface == "Fixture" then
			positions, faces = layoutFixtureSpots(at, step)
		elseif step.surface == "Boards" then
			positions, faces = layoutBoardSpots(at, step)
		elseif step.surface == "Painted" then
			positions = layoutPaintSpots(at, step, s)
			faces = table.create(#positions, Vector3.yAxis)
		elseif step.surface == "Yard" or step.surface == "Room" or step.surface == "Paving" then
			-- on the ground (a room: on the floor), not under what stands there
			positions = layoutYardSpots(at, step)
			faces = table.create(#positions, Vector3.yAxis)
		elseif step.surface == "Route" then
			positions = {}
			-- (Level 12) a delivery's trip back to the pickup, or with the rest to the same drop
			local stops = if step.to == "Pickup" and job.pickupStop
				then { job.pickupStop :: any }
				elseif step.to == "Drop" then legs.Delivery
				else legs[step.route or "Out"]
			local names = job.stopNames :: { string }
			for _, stop in stops or {} do
				-- (a counter inside a shop gives its own floor height)
				local y = (stop :: any).y
				table.insert(
					positions,
					Vector3.new(stop.x, if type(y) == "number" then y else groundAt(stop.x, stop.z), stop.z)
				)
				-- by spot index ((Level 12) a delivery's marks come between its trips)
				names[#job.spots + #positions] = stop.name
			end
			faces = table.create(#positions, Vector3.yAxis)
			for k, stop in stops or {} do
				local load = (stop :: any).load -- (trunk orders) the way from the stop to the trunk
				if load then
					faces[k] = Vector3.new(load[1], load[2], load[3]) - positions[k]
				end
			end
		else
			positions = layoutSpots(at, step)
			if at.lot or at.lots then
				positions = onOwnLawn(at.lots or { at.lot }, positions)
			end
			faces = table.create(#positions, Vector3.yAxis)
			-- (Level 15) over a garden's railing: the guide leads along the walk outside it, never in
			for k, spot in positions do
				local stand = Stops.overRailing(at.beds, spot)
				if stand then
					job.standAt = job.standAt or {}
					job.standAt[#job.spots + k] = stand
				end
			end
		end
		local first = #job.spots + 1
		table.move(positions, 1, #positions, first, job.spots)
		table.move(faces, 1, #faces, first, job.normals)
		if windows and standing then
			job.windowOf = table.move(windows :: any, 1, #positions, first, job.windowOf or {})
			job.standAt = table.move(standing :: any, 1, #positions, first, job.standAt or {})
		end
		-- A group walk: the dogs picked up (slot) and brought home (minus the slot) at these stops.
		local changes = step.route and handDogs[step.route]
		if changes and job.handOver then
			for k, slot in changes do
				if slot > 0 then
					job.handOver[first + k - 1] = if step.route == "Collect" then slot else -slot
				end
			end
		end
		-- The step moves on by itself once every spot is cleared; the player may move it on sooner,
		-- once its minimum is cleared.
		job.steps[s] = {
			first = first,
			last = #job.spots,
			needed = #positions,
			-- A step with no minimum (a walk's extra stops) can be skipped straight away.
			minimum = if (step.threshold or def.completionThreshold) <= 0
				then 0
				else Grid.needed(#positions, step.threshold or def.completionThreshold),
		}
		job.counts[s] = 0
		job.earned[s] = 0
		job.measured[s] = Quality.isMeasured(step.threshold, def.completionThreshold)
	end
	-- (Level 12) a delivery with added work: the tip's time and the minimum cover every trip (each
	-- the first one's), and every box put away
	local trips, boxes = 0, 0
	for _, step in def.steps do
		trips += if step.to then 1 else 0
		boxes += step.putAway or 0
	end
	if (trips > 0 or boxes > 0) and job.targetSeconds then
		job.targetSeconds = (job.targetSeconds :: number) * (1 + trips) + boxes * Groceries.PUT_AWAY_SECONDS
		job.minSeconds = (job.minSeconds or 0) * (1 + trips)
	end
	job.step = Steps.current(job.steps, job.counts)
	if def.steps[1] and def.steps[1].surface == "Car" then
		setOutBucket(job, site)
	end
	local floor = Floors.BY_JOB[job.jobId]
	if floor and floor.sign then
		setOutSign(job, floor.sign, floor.y) -- (Level 12) the truck stop's "Wet floor"
	end
	-- (Level 12) a tear-down: every piece stands on its mark from the start (serving's plates go
	-- down in a step of their own, and its last step takes them away)
	for s, step in def.steps do
		if step.kind == "Stack" then
			job.stacking = true
			local range = job.steps[s]
			if range and not step.sameSpotsAs then
				for index = range.first, range.last do
					setOutPiece(job, index)
				end
			end
		end
	end
end

-- The current step's progress: step, spots cleared, spots in the step, the minimum to move on.
-- After the last step: the last step, full.
local function progress(job: Job): (number, number, number, number)
	local last = #job.steps
	if last == 0 then
		return 1, 0, 0, 0
	end
	local s = math.min(job.step, last)
	local range = job.steps[s]
	local total, minimum = range.needed, range.minimum or range.needed
	return s, if job.step > last then total else job.counts[s], total, minimum
end

-- True for a dog walk (its spots are the route's stops).
local function isWalk(job: Job): boolean
	local first = Jobs[job.jobId].steps[1]
	return first ~= nil and first.surface == "Route"
end

-- How far in front of the player step s's tool works, with the player's tools (Util/Gear).
local function aheadOf(job: Job, s: number): number
	local tool = job.gear.steps[s]
	return if tool then tool.ahead else Jobs[job.jobId].steps[s].ahead
end

-- (Level 15) How much longer than usual step s's window pole is (Config/Windows). (Level 17) Or, for a pressure
-- washer turned on a truck and not on the ground: how far up its side the water goes.
function Led.longerFor(job: Job, s: number): number
	local step = Jobs[job.jobId].steps[s]
	if step and step.tool == "PressureWasher" and step.surface == "Car" then
		return 3.4
	end
	return if step and step.surface == "Window" then Windows.longer(step.from or job.jobId) else 0
end

-- Where the washer's machine stands for a step: once a place, and (Level 17) once a truck.
function Led.washerPlace(step: Jobs.Step): string
	return step.from or (if step.vehicle then `vehicle {step.vehicle}` else "")
end

-- The favorite place nearest the player of those not visited yet, and how far off it is (Util/DogOuting).
local function nearestPlace(player: Player, job: Job): (number?, number)
	local range = job.steps[job.step]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local best, distance = nil :: number?, math.huge
	for i = range.first, range.last do
		if not job.cleared[i] then
			local d = if root
				then Vector3.new(job.spots[i].X - root.Position.X, 0, job.spots[i].Z - root.Position.Z).Magnitude
				else 0
			if not best or d < distance then
				best, distance = i, d
			end
		end
	end
	return best, distance
end

-- The soonest the job may finish after the work starts. A pro tool lowers it as much as it speeds
-- the work, and nonstop work never waits (Util/Gear.minimum), so finishing early is never held
-- back; a dog walk by the leash's speed with this walk's dogs.
local function minimumSeconds(job: Job): number
	local base = math.max(Jobs[job.jobId].minSeconds, job.minSeconds or 0)
	if isWalk(job) then
		return base * Gear.walkMinScale(job.gear, if job.pack then #job.pack else 1)
	end
	local needed = {}
	for s, range in job.steps do
		needed[s] = range.minimum or range.needed
	end
	return Gear.minimum(base, job.gear, needed)
end

-- The next stop to reach in the current step (a walk's stops go in order), if any is left. Of a dog walk's
-- favorite places, which go in any order: the nearest left to the player.
local function nextStop(job: Job, player: Player?): number?
	local range = job.steps[job.step]
	if not range then
		return nil
	end
	local stepDef = Jobs[job.jobId].steps[job.step]
	if player and stepDef and stepDef.stand then
		return nearestPlace(player, job)
	end
	for i = range.first, range.last do
		if not job.cleared[i] then
			return i
		end
	end
	return nil
end

-- (Level 11, Julie 2026-12-19 late, L6) A floor to sweep: on the floor, when no dust is near,
-- the guide leads to the nearest left (on once it's more than DIRT_FAR studs away, off again within
-- DIRT_NEAR), so a big floor like Junction's hall never leaves the player looking for the work.
-- (Level 13) And a step worked at another place than the job's first (the lot after the windows, the
-- dock apron after the leaves): the guide leads there, and to what's left of it, the same way.
local DIRT_FAR, DIRT_NEAR = 24, 16

-- (Julie, 2026-12-28, the window repair) Whether step s is one the guide leads through from its start: any
-- window step, litter out of doors, a floor's sweep and litter, and every step of a job that's `led`.
function Led.on(job: Job, s: number): boolean
	local step, site = Jobs[job.jobId].steps[s], stepSite(job, s)
	return step ~= nil
		and (
			Jobs[job.jobId].led == true
			or WorkRoute.leads(step.kind, step.surface, site ~= nil and site.indoor == true)
		)
end

-- (Level 16) Dog Visits (Config/DogVisits): the marks at the five homes, a player on foot beside each one pressing
-- its button (DogVisitController), and what may be done when is Util/DogVisitRules'.
Led.Dogs = require(ReplicatedStorage.Shared.Config.DogVisits)
Led.Visits = require(ReplicatedStorage.Shared.Util.DogVisitRules)

-- Where each mark is, and where the guide leads for it.
function Led.layoutVisits(job: Job): { Vector3 }
	local positions, stands = {}, {}
	for mark = 1, Led.Visits.MARKS do
		local at = Led.Visits.place(mark)
		local stand = Led.Dogs.HOMES[(Led.Visits.of(mark))].stand
		positions[mark] = Vector3.new(at[1], at[2], at[3])
		stands[mark] = Vector3.new(stand[1], stand[2], stand[3])
	end
	job.standAt, job.visitedAt = stands, {}
	return positions
end

-- Whether this may be done now: in its turn, and on foot.
function Led.mayVisit(player: Player, job: Job, mark: number): boolean
	local waits = Led.Visits.waits(job.visitedAt or {}, mark, os.clock())
	return waits ~= nil and waits <= Led.Dogs.SLACK and not vehicleCheck(player)
end

-- The mark the guide leads to: the first left at the nearest home that has any, and none while the player is there.
function Led.nextVisit(job: Job, at: Vector3): number?
	local home, away = Led.Visits.lead(job.cleared, at.X, at.Z, job.visitOn)
	job.visitOn = home
	if not home or away <= (if job.dirtLead then Led.Dogs.NEAR - 4 else Led.Dogs.NEAR) then
		return nil
	end
	for k = 1, Led.Visits.EACH do
		local mark = Led.Visits.mark(home, k)
		if not job.cleared[mark] then
			return mark
		end
	end
	return nil
end

-- On the way to them: the home nearest the player, and whose dog it is.
function Led.firstVisit(player: Player, job: Job): any
	local first = Jobs[job.jobId].steps[1]
	if job.phase ~= "Travel" or not first or first.surface ~= "Visits" then
		return nil
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local home = if root then Led.Visits.lead({}, root.Position.X, root.Position.Z) else 1
	return Led.Dogs.HOMES[home or 1]
end

-- How far each of these places is on foot from `from`, the way the gold trail would go: through the doors,
-- round the building, on the paths (NavigationController's costs). One with no way found: twice its straight
-- line. Each is a search of its own, so the answers come a moment later: `waiting` counts them down.
Led.FOOT = {
	AgentRadius = 1.5,
	AgentHeight = 5,
	AgentCanJump = true,
	Costs = { Grass = 4, LeafyGrass = 4, Ground = 4, Mud = 4, Asphalt = 2.5, WorkArea = 100, Jump = 40 },
}
function Led.onFoot(from: Vector3, places: { Vector3 })
	local walk = { from = from, places = places, far = {}, waiting = #places, since = os.clock() }
	for i, place in places do
		walk.far[i] = (place - from).Magnitude * 2
	end
	for i, place in places do
		task.spawn(function()
			local path = PathfindingService:CreatePath(Led.FOOT)
			local ok = pcall(function()
				path:ComputeAsync(from, place + Vector3.new(0, 1, 0))
			end)
			if ok and path.Status == Enum.PathStatus.Success then
				local length, last = 0, from
				for _, point in path:GetWaypoints() do
					length += (point.Position - last).Magnitude
					last = point.Position
				end
				walk.far[i] = length
			end
			walk.waiting -= 1
		end)
	end
	return walk
end

-- (Level 15; every window step since 2026-12-28) The window to go to next. (Julie, 2026-12-31: "the yellow spot
-- showed up for each window") Only the last two are pointed out. Before that it's a trail, with no pin, while the
-- nearest left is far off (WorkRoute.FAR): to the next one round the building from the last the player washed
-- (Led.worked), the closest on foot first, and the wipe comes back the same way (Util/WorkRoute).
-- Returns a patch of that window still to do: the one the player gets to first, the lowest there (which the
-- washer gets to last). nil for a moment at the start, while the closest is found.
Led.WAIT = 2 -- seconds at most
-- (Config/Helper) What the guide leaves out: the spots done, and the helper's own while others are left.
function Led.done(job: Job, range: Steps.Range): { [number]: any }
	local theirs = job.theirs
	if not theirs then
		return job.cleared
	end
	local done, others = {}, false
	for i = range.first, range.last do
		if job.cleared[i] or theirs[i] then
			done[i] = true
		else
			others = true
		end
	end
	return if others then done else job.cleared
end
function Led.nextWindow(job: Job, range: Steps.Range, at: Vector3): (number?, boolean?)
	local windowOf, standAt = job.windowOf, job.standAt
	if not windowOf or not standAt then
		return nil, nil
	end
	local done = Led.done(job, range)
	local left: { [number]: number } = {}
	local off: { [number]: number } = {}
	for i = range.first, range.last do
		local window = windowOf[i]
		if not done[i] then
			local now, stand = left[window], standAt[i]
			local d = math.sqrt((stand.X - at.X) ^ 2 + (stand.Z - at.Z) ^ 2)
			-- (2026-12-31) from behind the glass (inside, or round a corner of the building) there's a way to go
			if (at - job.spots[i]):Dot(job.normals[i]) < 0 then
				d += WorkRoute.FAR
			end
			if
				not now
				or d < off[window] - 0.1
				or (d < off[window] + 0.1 and job.spots[i].Y < job.spots[now].Y - 0.01)
			then
				left[window], off[window] = i, d
			end
		end
	end
	local rounds = job.rounds or {}
	job.rounds = rounds
	local round = rounds[job.step]
	if not round then
		local same = Jobs[job.jobId].steps[job.step].sameSpotsAs
		local before = if same then rounds[same] else nil
		if before then
			-- from the window the player is at: the same way back, or, when that isn't the end of the round (one
			-- farther on was washed on the way past), the shortest way from there
			round = { order = WorkRoute.back(before.order), at = 1, places = before.places }
			local places, last = before.places, job.glassLast
			if places and last and places[last] and round.order[1] ~= last then
				local names, stands = round.order, {}
				for k, window in names do
					stands[k] = places[window]
				end
				round.order = {}
				for k, place in WorkRoute.round(stands, places[last]) do
					round.order[k] = names[place]
				end
			end
		else
			-- each window by where a player stands at its middle
			local names, places, total = {}, {}, {}
			for i = range.first, range.last do
				local window, stand = windowOf[i], standAt[i]
				if not total[window] then
					total[window] = { n = 0, sum = Vector3.zero }
					table.insert(names, window)
				end
				total[window].n += 1
				total[window].sum += stand
			end
			local site = stepSite(job, job.step)
			local street = site ~= nil and site.street == true
			if street then
				table.sort(names) -- (Level 15) homes in a row, not one building: along the street
			end
			local where: { [number]: Vector3 } = {}
			for k, window in names do
				places[k] = total[window].sum / total[window].n
				where[window] = places[k]
			end
			round = { order = names, at = 1, places = where, walk = Led.onFoot(at, places), street = street }
		end
		rounds[job.step] = round
	end
	local walk = round.walk
	if walk then
		if walk.waiting > 0 and os.clock() - walk.since < Led.WAIT then
			return nil, nil
		end
		local names, order = round.order, {}
		local way = if round.street
			then WorkRoute.street(#names, walk.far)
			else WorkRoute.round(walk.places, walk.from, walk.far)
		for k, place in way do
			order[k] = names[place]
		end
		round.order, round.walk = order, nil
	end
	local lead = job.dirtLead
	local on = if lead and lead >= range.first and lead <= range.last then windowOf[lead] else nil
	local windows, nearest = 0, nil :: number?
	for window in left do
		windows += 1
		nearest = if nearest and off[nearest] <= off[window] then nearest else window
	end
	local few = windows <= WorkRoute.LAST
	if not nearest or (not few and off[nearest] <= (if on then WorkRoute.NEAR else WorkRoute.FAR)) then
		return nil, nil
	end
	-- the last two: the nearer, and it stays there (WorkRoute.TURN); before that the next one round the building
	local window: number? = nearest
	if not few then
		window = WorkRoute.next(round.order, round.at, left)
	elseif on and left[on] and not job.dirtArea and off[on] <= off[nearest] + WorkRoute.TURN then
		window = on
	end
	if
		lead
		and lead >= range.first
		and lead <= range.last
		and not done[lead]
		and windowOf[lead] == window
	then
		return lead, not few
	end
	return if window then left[window] else nil, not few
end

-- A patch is clean: the way round goes on from its window.
function Led.worked(job: Job, index: number)
	local window = job.windowOf and job.windowOf[index]
	local round = job.rounds and job.rounds[job.step]
	if not window then
		return
	end
	job.glassLast = window
	if round and not round.walk then
		round.at = table.find(round.order, window) or round.at
	end
end

-- (2026-12-31) Also whether it's only where the work is (true: a trail, no pin on the piece): a single piece is
-- pointed out when it's one of the last two (Util/WorkRoute), a detail's next car and a box's place always.
local function farDirt(player: Player, job: Job): (number?, boolean?)
	local site = stepSite(job, job.step) -- (Level 11) the floor of the step being worked
	local range = job.steps[job.step]
	-- (2026-12-20) and a detail's next car, once the cars near the player are done
	local detail = job.carModels ~= nil and #job.carModels > 1
	local stepDef = Jobs[job.jobId].steps[job.step]
	local elsewhere = site ~= nil and job.step > 1 and site ~= stepSite(job, 1)
	local led = Led.on(job, job.step) -- (2026-12-28) windows, litter and sweeps: from the start of the step
	-- (Julie's playtest, 2026-12-27: "i got stuck") boxes to put away: the guide leads to the next one's
	-- place from the start, for they're behind the counter the order was handed over at
	local stands = job.storeStand
	if job.phase == "Working" and range and stands and stepDef and stepDef.putAway then
		local lead = job.dirtLead
		if lead and lead >= range.first and lead <= range.last and not job.cleared[lead] then
			return lead -- (the same place until its box is there)
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local nearest, near = nil, math.huge
		for i = range.first, range.last do
			local stand = stands[i]
			if stand and not job.cleared[i] then
				local distance = if root then (stand - root.Position).Magnitude else i
				if distance < near then
					nearest, near = i, distance
				end
			end
		end
		return nearest
	end
	if job.phase ~= "Working" or not site or not range or job.run then
		return nil -- (Level 14: the forklift's own markers show where the pallets go)
	elseif not (site.indoor or detail or elsewhere or led) then
		-- in any other job, the last two pieces and nothing before them
		local left = if stepDef and WorkRoute.PIECES[stepDef.kind]
			then WorkRoute.piecesLeft(range.first, range.last, Led.done(job, range))
			else nil
		if not left or left > WorkRoute.LAST then
			return nil
		end
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return job.dirtLead
	end
	local at = root.Position
	if stepDef and stepDef.surface == "Window" then
		return Led.nextWindow(job, range, at)
	elseif stepDef and stepDef.surface == "Visits" then
		return Led.nextVisit(job, at)
	end
	-- (2026-12-25) and in another room than the player's (the truck stop's other restroom), through
	-- the wall between them
	local room = if site.rooms then Floors.roomAt(site.rooms, at.X, at.Z) else nil
	-- and a floor the player hasn't walked in on yet (the Spa's bays, after its glass outside)
	if site.indoor and job.floorSeen ~= site.id and hasArrived(player, site) then
		job.floorSeen = site.id
	end
	local outside = site.indoor and job.floorSeen ~= site.id
	local function distanceTo(i: number): number
		local spot = job.spots[i]
		local distance = Vector3.new(spot.X - at.X, 0, spot.Z - at.Z).Magnitude
		if outside or (site.rooms and Floors.roomAt(site.rooms, spot.X, spot.Z) ~= room) then
			distance += DIRT_FAR
		end
		return distance
	end
	if stepDef and stepDef.surface ~= "Car" then
		-- to work that's far off, a lone piece before a pile farther on; and the last two one by one
		local piece, alone = WorkRoute.nextPiece(
			job.spots,
			range.first,
			range.last,
			Led.done(job, range),
			job.dirtLead,
			distanceTo
		)
		return piece, not alone
	end
	local best, bestDistance = nil, math.huge
	for i = range.first, range.last do
		if not job.cleared[i] then
			local distance = distanceTo(i)
			if distance < bestDistance then
				best, bestDistance = i, distance
			end
		end
	end
	if not best or bestDistance <= DIRT_NEAR then
		return nil -- swept, or dust close by
	end
	if job.dirtLead and not job.cleared[job.dirtLead] then
		return job.dirtLead -- keep leading to the same dust until some is close
	end
	return if job.dirtLead or bestDistance > DIRT_FAR then best else nil
end

-- (2026-12-25, Julie: "it was so tight getting in there") The doors of the rooms a job is worked in
-- (Config/Floors `rooms`: the truck stop's restrooms) stand open from when the
-- player comes near until that work is done and they've left the room.
local ROOMS_NEAR = 30
local function holdDoors(player: Player, job: Job)
	local at: Site?, due = nil, false
	for s, step in Jobs[job.jobId].steps do
		local place = if step.from then stepSite(job, s) else nil
		if place and place.rooms then
			at = place
			due = due or s >= (job.step or 1)
		end
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not at or not at.rooms or not at.fixtures or not root then
		return
	end
	local pos = root.Position
	local near = due and (pos - (at.lead or at.target)).Magnitude <= ROOMS_NEAR
	if not near and Floors.roomAt(at.rooms, pos.X, pos.Z) == nil then
		return
	end
	if not at.doors then
		local doors = {}
		local under = findPath(at.fixtures.under)
		for name in at.fixtures.rooms do
			local room = under and under:FindFirstChild(name)
			for _, piece in if room then room:GetDescendants() else {} do
				if piece:HasTag("Door") then
					table.insert(doors, piece)
				end
			end
		end
		at.doors = doors
	end
	for _, door in at.doors :: { Instance } do
		DoorService.keepOpen(door, 2)
	end
end

-- (Level 11, L6) A building's way in for work inside it: a model or part World tags
-- "WorkEntrance", its Site attribute the place's address (Config/Floors), its pivot the doorway's
-- middle at floor level, facing out. The guide leads just outside it, named by its Label.
local function entranceFor(address: string): (Vector3?, string?)
	for _, entrance in CollectionService:GetTagged("WorkEntrance") do
		if entrance:GetAttribute("Site") == address and entrance:IsDescendantOf(Workspace) then
			local pivot = if entrance:IsA("PVInstance") then (entrance :: PVInstance):GetPivot() else nil
			if pivot then
				local label = entrance:GetAttribute("Label")
				return pivot.Position + pivot.LookVector * 1.5, if type(label) == "string" then label else nil
			end
		end
	end
	return nil, nil
end

-- (Level 13) What the guide's pin says over the work it leads to, by the step's tool; a broom's, "Dusty
-- floor".
local LEFT_NAMES: { [string]: string } = {
	TrashBag = "Litter",
	Blower = "Leaves",
	PressureWasher = "Grimy paving",
	Mower = "Uncut grass",
	Brush = "Weathered boards", -- (Level 14) a home's back fence
	-- a garden's, by the kind of work: the trowel pulls and plants
	Weed = "Weeds",
	Leaves = "Leaves",
	Plant = "Bare soil",
	Water = "Dry soil",
}

-- Where to stand to clean the glass patch `index`: the place found for it (layoutWindowSpots), or out from the
-- glass, on the ground.
local function standingPlace(job: Job, index: number): Vector3
	local found = job.standAt and job.standAt[index]
	if found then
		return found
	end
	local spot = job.spots[index]
	local normal = job.normals and job.normals[index] or Vector3.zero
	local out = Vector3.new(normal.X, 0, normal.Z)
	local at = if out.Magnitude > 0.01 then spot + out.Unit * 2.5 else spot
	return Vector3.new(at.X, groundAt(at.X, at.Z), at.Z)
end

-- (Julie, 2026-12-28, the window repair) What the job card counts in place of the percentage: "3 of 10 windows",
-- or, for the last few pieces of a sweep or litter, "6 pieces left". nil: the percentage. With JobUpdate, and
-- with every JobProgress. (Level 16) And "2 of 5 dogs".
function Led.count(job: Job): { windows: number?, dogs: number?, done: number?, left: number? }?
	local range, windowOf = job.steps[job.step], job.windowOf
	local step = Jobs[job.jobId].steps[job.step]
	if job.phase ~= "Working" or not range or not step then
		return nil
	elseif step.surface == "Visits" then
		return { dogs = #Led.Dogs.HOMES, done = Led.Visits.count(job.cleared) }
	elseif step.surface ~= "Window" or not windowOf then
		local left = if (step.kind == "Trash" or step.kind == "Dust") and Led.on(job, job.step)
			then WorkRoute.piecesLeft(range.first, range.last, job.cleared)
			else nil
		return if left then { left = left } else nil
	end
	local seen: { [number]: boolean } = {}
	for i = range.first, range.last do
		seen[windowOf[i]] = seen[windowOf[i]] ~= false and job.cleared[i] == true
	end
	local done, total = 0, 0
	for _, clean in seen do
		total += 1
		done += if clean then 1 else 0
	end
	return if total > 1 then { windows = total, done = done } else nil
end

-- (Level 15) A stop of a whole property, for the phone: which one it is of how many (this one counted, in the
-- order they're done), the pay for all of them, and whether it can still be put aside for nothing.
-- (Level 17) The same for a stop of a company's visit.
function Stops.info(data: any, job: Job): { [string]: any }?
	if job.visit then
		local info = Stops.CompanyRules.stopInfo(data, job.visit, job.jobId, os.time())
		info.free = job.phase == "Travel"
		return info
	end
	local property = if Jobs[job.jobId].stopOf then Stops.Properties.ofStop(job.jobId) else nil
	if not property then
		return nil
	end
	local view = Stops.Rules.view(Stops.Rules.of(data), property, Jobs)
	return {
		id = property.id,
		name = property.name,
		stop = property.names[job.jobId],
		at = math.min(view.done + 1, view.of),
		of = view.of,
		total = view.pay,
		free = job.phase == "Travel",
	}
end

-- Is this job one of several stops: of a whole property (Level 15), or of a company's visit (Level 17)?
function Stops.isStop(job: Job): boolean
	return job.visit ~= nil or Jobs[job.jobId].stopOf ~= nil
end

-- (Level 17) The company's name, on a stop that's done for it.
function Stops.companyOf(player: Player, job: Job): string?
	return if job.visit and Stops.companyName then Stops.companyName(player) else nil
end
-- (Level 18) The XP its employees bring with this stop, if it's a visit's last: the reward's level counts it.
function Stops.teamXp(data: any, job: Job): number
	if not job.visit or not Stops.Companies.open() then
		return 0
	end
	local ok, xp = pcall(Stops.CompanyRules.teamXp, data, job.visit, job.jobId, os.time())
	return if ok then xp else 0
end

-- (Level 15) A stop starts without a call, so its work never begins by surprise: not in its first seconds, when
-- "Carry on later" must still be there to tap (the last lawn can be next to this one), and not while riding or
-- driving past. Stopping there counts, as for any job.
function Stops.mayBegin(player: Player, job: Job): boolean
	if not Stops.isStop(job) then
		return true
	elseif os.clock() - job.acceptedAt < Stops.Properties.LATER_SECONDS then
		return false
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local moving = vehicleCheck(player) or (humanoid ~= nil and humanoid.Sit)
	return not moving or root == nil or root.AssemblyLinearVelocity.Magnitude < 4
end

-- (Milestone 7A) How many of a route's packages have been handed over.
local function delivered(job: Job): number
	local n = 0
	for _, parcel in job.parcels or {} do
		if parcel.state == "Delivered" then
			n += 1
		end
	end
	return n
end

-- (playtest 2026-12-13) An apartment's unit, for the job card and the pin: "Apt 2B", and for an
-- upstairs unit the way in ("upstairs, back stairs") and a spot just inside its door, in the hall,
-- where the guide leads first (the pin over the room itself sat right above 2A's front door).
local function unitInfo(site: Site): (string?, string?, Vector3?, Instance?)
	local name = if site.floorY then string.match(site.address, "Apts (%w+)$") else nil
	if not name then
		return nil, nil, nil, nil
	end
	local unit = site.unit
	local door = unit and unit:FindFirstChild("Door")
	local hall = unit and unit.Parent
	if
		not (site.floorY and site.floorY > 10 and door and door:IsA("Model") and hall and hall:IsA("Model"))
	then
		return `Apt {name}`, nil, nil, nil
	end
	local at = door:GetPivot().Position
	local toHall = (hall :: Model):GetPivot().Position.X - at.X
	local spot = Vector3.new(at.X + math.sign(toHall) * 2, site.floorY :: number, at.Z)
	return `Apt {name}`, "upstairs, back stairs", spot, door
end

local function send(player: Player, message: string?)
	local job = jobs[player]
	local site = job and sites[job.siteId]
	if job and site then
		local unitLabel, unitHint, door, doorModel = unitInfo(site)
		-- On a walk the guide leads to the next stop, named on its pin. On the way to a grocery
		-- order the pin names the counter.
		-- ((Level 12) only on a step of stops: event serving's plates are worked like a setup)
		local stepDef = Jobs[job.jobId].steps[job.step or 1]
		local stop = if job.phase == "Working"
				and isWalk(job)
				and stepDef
				and stepDef.surface == "Route"
			then nextStop(job, player)
			else nil
		-- (Level 11, L6) the work the guide leads to (farDirt), if any: the next window, litter, dust
		local dirt = if stop then nil else job.dirtLead
		if dirt and job.cleared[dirt] then
			dirt = nil -- just swept: the next is found on the next tick
		end
		local pickupName = if job.phase == "Travel" then Jobs[job.jobId].pickupName else nil
		local visit = Led.firstVisit(player, job) -- (Level 16) the home of the nearest dog
		if visit then
			pickupName = visit.at
		end
		if job.phase == "Travel" and site.rounds and site.vehicleNames then
			pickupName = site.vehicleNames[1] -- (Level 17) where the first car stands
		end
		-- (2026-12-25) heading there: where the job's first step is worked, if that's another place
		-- than its own (the truck stop's restrooms, the leaves before a wash)
		local start = if job.phase == "Travel" then stepSite(job, 1) or site else site
		local entrance, entranceName = nil, nil
		if job.phase == "Travel" and start.indoor then
			entrance, entranceName = entranceFor(start.address)
		end
		local step, cleared, total, minimum = progress(job)
		Net.event("JobUpdate"):FireClient(player, {
			callId = job.callId,
			npcId = job.npcId,
			jobId = job.jobId,
			address = if visit then visit.at else site.home or site.address, -- (Level 12) a customer's own home
			target = if stop
				then job.spots[stop]
				elseif
					dirt
					and stepDef
					and (stepDef.surface == "Window" or (job.standAt ~= nil and job.standAt[dirt] ~= nil))
				then standingPlace(job, dirt)
				elseif
					dirt
					and stepDef
					and stepDef.putAway
					and job.storeStand
				then job.storeStand[dirt] -- (2026-12-27) beside the next box's place
				elseif dirt then job.spots[dirt]
				elseif
					job.phase == "Working"
					and stepDef
					and stepDef.surface == "Layout"
					and site.layoutAt
				then site.layoutAt -- ((Level 12) serving's plates: the lawn, not the kitchen door)
				elseif
					job.phase == "Working"
					and stepDef
					and stepDef.putAway
					and job.dropAt
				then job.dropAt -- ((Level 12) the boxes go in their places by the counter: farDirt leads there)
				elseif visit then Vector3.new(visit.stand[1], visit.stand[2], visit.stand[3])
				else start.lead or start.target,
			leading = stop ~= nil or dirt ~= nil,
			-- (2026-12-31) a trail only, no pin at its end; or one of the last two pieces, with a small ring
			area = if dirt and job.dirtArea then true else nil,
			piece = if dirt
					and not job.dirtArea
					and stepDef
					and not stepDef.putAway
					and stepDef.surface ~= "Car"
					and stepDef.surface ~= "Visits"
				then true
				else nil,
			stopName = if stop and job.stopNames
				then job.stopNames[stop]
				elseif
					dirt
					and stepDef
					and stepDef.vehicle
					and site.vehicleNames
				then site.vehicleNames[stepDef.vehicle] -- (Level 14) "Sawyer's box truck"
				elseif dirt and job.carModels then "Next car"
				elseif dirt and stepDef and stepDef.putAway then Groceries.STORE_AT[job.dropOff or ""]
					or "Put it here" -- (2026-12-27) "Behind the counter"
				elseif dirt and stepDef and stepDef.surface == "Window" then "Next window"
				elseif
					dirt
					and stepDef
					and stepDef.surface == "Visits"
				then NPCs[Led.Dogs.HOMES[(Led.Visits.of(dirt))].npcId].dog.name -- (Level 16) "Pearl"
				elseif dirt and stepDef and stepDef.kind == "Scrub" then "Dirty restroom"
				elseif dirt and stepDef and stepDef.litter then "Restroom"
				elseif dirt and stepDef and stepDef.surface == "Fixture" then (
					site.fixtures and site.fixtures.pin
				) or "Dusty counter" -- (Level 15) "Dusty desk"
				elseif dirt then stepDef and (LEFT_NAMES[stepDef.kind] or LEFT_NAMES[stepDef.tool])
					or (if site.indoor then "Dusty floor" else "Dusty walk") -- (Level 19: Restaurant Row's)
				else pickupName,
			-- (Level 11, L6) the work, named on the way ("a floor sweep"), whether it's inside, and
			-- the building's way in, where the guide leads first
			-- ((2026-12-25) or what comes first there: "restrooms first")
			work = Jobs[job.jobId].startWords or Jobs[job.jobId].work,
			inside = start.indoor,
			entrance = entrance,
			entranceName = entranceName,
			-- A grocery order: where it goes, and the seconds left for the full tip (the job card
			-- counts down).
			place = if job.phase == "Working"
					and stepDef
					and stepDef.to == "Pickup"
				then Jobs[job.jobId].pickupName -- ((Level 12) the empties go back)
				elseif job.phase == "Working" then job.dropOff
				else nil,
			-- (Milestone 7A) a route's next stop is a counter where more is picked up
			pickingUp = if stop and job.pickupAt then job.pickupAt[stop] ~= nil else nil,
			targetSeconds = job.targetSeconds,
			dueIn = if job.phase == "Working"
					and job.targetSeconds
					and job.startedAt
				then job.targetSeconds - (os.clock() - job.startedAt)
				else nil,
			phase = job.phase,
			step = step,
			-- (Level 14) a detail with every car on its own lot has fewer steps than the job lists
			steps = if #job.steps > 0 and #job.steps < #Jobs[job.jobId].steps then #job.steps else nil,
			clearedCount = cleared,
			needed = total,
			minimum = minimum,
			-- a group walk: its pay goes by the dogs; a delivery route (Milestone 7A) by its packages
			dogs = if job.pack
				then #job.pack
				elseif job.parcels then #job.parcels
				elseif job.carModels and Jobs[job.jobId].carSizes then #job.carModels -- (a detail: its cars)
				else nil,
			packages = if job.parcels then #job.parcels else nil,
			delivered = if job.parcels then delivered(job) else nil,
			count = Led.count(job), -- (2026-12-28) "3 of 10 windows", "6 pieces left"
			stop = if Stops.isStop(job) then Stops.info(PlayerDataService.get(player), job) else nil,
			company = Stops.companyOf(player, job),
			gear = job.gear.items, -- the pro items in use on this job (named on the job card)
			unitLabel = unitLabel,
			unitHint = unitHint,
			door = if job.phase == "Travel" then door else nil,
			doorModel = if job.phase == "Travel" then doorModel else nil,
		}, message)
	else
		Net.event("JobUpdate"):FireClient(player, nil, message)
	end
end

local function pickupList(job: Job): { number }
	local out = {}
	for index in job.pickupAt or {} do
		table.insert(out, index)
	end
	return out
end

-- What everyone's screen needs to show a job's work (the spots and which are cleared).
-- (Level 15) The sites of the older jobs that plant this one's beds (Config/Jobs `replants`): their finished
-- flowers make way for its weeds.
local function replanted(job: Job): { string }
	local site, out = sites[job.siteId], {}
	for _, older in Jobs[job.jobId].replants or {} do
		local id = site and siteByAddress[`{site.address}|{older}`]
		if id then
			table.insert(out, id)
		end
	end
	return out
end

local function workInfo(job: Job)
	local cleared = {}
	for index in job.cleared do
		table.insert(cleared, index)
	end
	return {
		callId = job.callId,
		siteId = job.siteId,
		jobId = job.jobId,
		spots = job.spots,
		normals = job.normals,
		steps = job.steps,
		cleared = cleared,
		piles = pilesOf(job),
		boards = job.boards,
		-- (Milestone 7A) a route's counter stops (spot indices): nothing is left there
		pickups = if job.pickupAt then pickupList(job) else nil,
		-- Each step's tool values (Util/Gear), so screens clear what the server will accept.
		tools = job.gear.steps,
		back = job.back, -- only a home's beds (a yard job, and plantGardens)
		replants = replanted(job),
	}
end

-- (Milestone 7A) A route that ended before its last stop (quit, cancelled, or the player left):
-- only the delivered packages' fixed shares are paid, once, with no tip, XP, skills, stars,
-- completion record or achievement credit (approved 2026-12-12). The packages delivered count in
-- Stats.PackagesDelivered. Nothing delivered, nothing paid. Returns what to add to the message.
local function settlePartial(player: Player, job: Job): string?
	local parcels = job.parcels
	if not parcels or job.settled then
		return nil
	end
	job.settled = true -- before paying: never twice
	local def = Jobs[job.jobId]
	local fullPay = DogWalks.terms(def, #parcels)
	local pay, _, count = DeliveryRoute.settle(parcels :: any, fullPay)
	if count == 0 or pay <= 0 then
		return nil
	end
	EconomyService.addCash(
		player,
		pay,
		`Job: {def.displayName} ({count} of {#parcels})`,
		{ kind = "Route", id = job.jobId }
	)
	PlayerDataService.update(player, function(d)
		d.Stats.BaseEarnings += pay
		d.Stats.PackagesDelivered += count
	end)
	return `${pay} for {count} of {#parcels} delivered`
end

-- (Milestone 7A) Tells VehicleService which packages are on the bike (none: the route is over).
local function showOnBike(player: Player, props: { string })
	for _, callback in loadCallbacks do
		task.spawn(callback, player, props)
	end
end

-- (Level 11) A closed work area (Config/WorkBarriers, WorkZoneService): shut to ridden bikes and
-- driven vehicles, and marked, from the moment the work starts at it, keyed by the job's own work
-- area. It always opens again: every way a job ends (finish, dropFor) calls openArea.
local function openArea(job: Job)
	local key = job.closedArea
	if key then
		job.closedArea, job.closedShape = nil, nil
		WorkZoneService.open(key)
	end
end

-- (Level 13) A job of several places closes only the one it's working: a step's place that closes
-- (`from`, the same boxes as the older job there) shuts as that step starts and opens as it's done.
-- Whoever is riding or driving in it as it shuts goes out freely (WorkBarrierService). After the
-- last step nothing changes until the job ends.
local function closeArea(player: Player, job: Job, site: Site)
	local step = Jobs[job.jobId].steps[job.step]
	if not step then
		return
	end
	local area, key = WorkBarriers.forJob(job.jobId), site.property
	if not area and step.from then
		local at = stepSite(job, job.step)
		area, key = WorkBarriers.forJob(step.from), if at then at.property else key
	end
	if area and job.closedArea == key and job.closedShape == area then
		return -- shut already (two steps at one place)
	end
	openArea(job)
	if area and WorkZoneService.close(key, area, player) then
		job.closedArea, job.closedShape = key, area
	end
end

local function finish(player: Player, finished: boolean, message: string?, reason: EndReason?)
	local job = jobs[player]
	if not job then
		return
	end
	openArea(job) -- (Level 11) first, whatever else goes wrong
	local paid = if finished then nil else settlePartial(player, job)
	if paid then
		message = if message then `{message}  ·  {paid}` else `Route ended  ·  {paid}`
	end
	jobs[player] = nil
	if job.parcels or job.holding == false then
		showOnBike(player, {}) -- (a single delivery's bag too, 2026-12-14)
	end
	if job.visiting then
		-- (Level 17) the cars that came with it go: once they've been seen shining, or at once
		VisitingCars.sendAway(job.visiting, if finished then 20 else 0)
	end
	JobService.release(player, job.siteId)
	EquipmentService.take(player)
	if job.run then
		ForkliftLink.finish(player) -- (Level 14) the forklift and its pallets go, and the player's out
	end
	removeExtras(job)
	if job.stacking then
		-- (Level 12) a tear-down's or serving's pieces still out go with it (serving's chairs and
		-- tables stay, as a setup's do, until the next job on the lawn)
		for _, piece in job.pieces or {} do
			piece:Destroy()
		end
		job.pieces = {}
	elseif job.setupItems then
		local site = sites[job.siteId]
		if not finished then
			clearSetOut(job.siteId) -- (Level 11) an event setup left unfinished: nothing stays
		elseif site and site.layout and site.layout.goes then
			-- (Level 15) an event that's cleared away once it's been seen, unless the next one has been
			local key = setOutKey(job.siteId)
			local pieces = setOut[key]
			task.delay(STORED_SECONDS, function()
				if pieces and setOut[key] == pieces then
					clearSetOut(job.siteId)
				end
			end)
		end
	end
	local stored = job.stored
	if stored then
		job.stored = nil
		local at = job.propsAt
		job.propsAt = nil
		local function gone()
			stored:Destroy()
			if at and propsOut[at] == job then
				propsOut[at] = nil -- (the place's props are free for the next job)
			end
		end
		if finished then
			task.delay(STORED_SECONDS, gone)
		else
			gone()
		end
	end
	if job.phase == "Working" and finished and Jobs[job.jobId].lasting ~= false then
		-- The finished work stays done (everyone sees it) until the next job of this type here.
		local done = workInfo(job)
		done.cleared = {}
		for index in job.spots do
			table.insert(done.cleared, index)
		end
		kept[job.siteId] = done
	end
	if job.phase == "Working" and finished then
		bagLeaves(pilesOf(job))
	end
	if job.phase == "Working" then
		Net.event("WorkUpdate"):FireAllClients(player.UserId, nil, finished)
	end
	send(player, message)
	for _, callback in endedCallbacks do
		task.spawn(callback, player, finished, reason or (if finished then "Finished" else "Cancelled"))
	end
end

-- (Milestone 7A) Where a route's packages are, after the player got on or off their bike (or at
-- the pickup). Getting on loads every package in hands onto the cargo (as much as it holds);
-- getting off takes the next stop's package into their hands, only that one. With no bike out
-- (put away, no room to park) everything is in hands. The bag in hand and the packages on the
-- bike follow, and the job card.
local function moveLoad(player: Player, job: Job)
	local parcels, parcelAt = job.parcels, job.parcelAt
	if not parcels or not parcelAt or job.phase ~= "Working" then
		return
	end
	local riding, out, vehicleId = vehicleCheck(player)
	local function move(parcel: Parcel, to: DeliveryRoute.State)
		if DeliveryRoute.canMove(parcel.state, to) then
			parcel.state = to
		end
	end
	if riding then
		-- what the bicycle being ridden holds; the rest stays in hands
		local room = if vehicleId then CargoService.capacity(player, vehicleId) else 0
		for _, parcel in parcels do
			if parcel.state == "Loaded" then
				room -= 1
			end
		end
		for k = 1, #job.spots do -- in stop order (a counter's stop has no package)
			local parcel = parcels[parcelAt[k]]
			if parcel and parcel.state == "Carried" and room > 0 then
				move(parcel, "Loaded")
				room -= 1
			end
		end
	elseif not out then
		for _, parcel in parcels do
			if parcel.state == "Loaded" then
				move(parcel, "Carried")
			end
		end
	else
		local stop = nextStop(job)
		local parcel = stop and parcels[parcelAt[stop]]
		if parcel and parcel.state == "Loaded" then
			move(parcel, "Carried")
		end
	end
	-- What it looks like: the bag in hand while any package is, and the loaded ones on the bike.
	local carried, onBike, inHand = 0, {}, nil
	for k = 1, #job.spots do
		local parcel = parcels[parcelAt[k]]
		if parcel and parcel.state == "Carried" then
			carried += 1
			inHand = inHand or parcel.pickup
		elseif parcel and parcel.state == "Loaded" then
			local order = Groceries.ORDERS[parcel.pickup]
			table.insert(onBike, if order then order.carry else "ShoppingBag")
		end
	end
	if carried > 0 and not job.holding then
		EquipmentService.give(player, Jobs[job.jobId].steps[1].tool, 0, inHand)
		job.holding = true
	elseif carried == 0 and job.holding then
		EquipmentService.take(player)
		job.holding = false
	end
	showOnBike(player, onBike)
	send(player)
end

-- (Milestone 7A) Can this stop's package be handed over now: it's in the player's hands (never
-- from the bike: getting off alone is never a delivery), they're on foot, and the leg took at
-- least as long as the fastest vehicle could ride it.
local function canHandOver(player: Player, job: Job, index: number): boolean
	local pickup = job.pickupAt and job.pickupAt[index]
	if pickup then
		-- a counter on the way (the Main Street route): its packages are waiting there
		local waiting = false
		for _, parcel in job.parcels or {} do
			if parcel.pickup == pickup and parcel.state == "Waiting" then
				waiting = true
			end
		end
		if not waiting then
			return false
		end
	else
		local parcel = job.parcels and job.parcelAt and job.parcels[job.parcelAt[index]]
		if
			not parcel
			or not DeliveryRoute.canMove(parcel.state, "Delivered")
			or parcel.state ~= "Carried"
		then
			return false
		end
	end
	if vehicleCheck(player) then
		return false
	end
	local since = os.clock() - (job.lastStopAt or job.startedAt or os.clock())
	return since >= (job.legMin and job.legMin[index] or 0)
end

-- The site where this customer wants this job done, if the map has one. A shop's orders: the
-- first order slot free for this player.
function JobService.siteFor(npcId: string, jobId: string, player: Player?): string?
	local npc = NPCs[npcId]
	if not npc then
		return nil
	end
	local key = `{npc.address}|{jobId}`
	-- (Julie's playtest, 2026-12-20, section 3) places that take turns (Mrs. Foster's park paths and
	-- playground): the one after the last used first, so a player alone gets both
	local slots = slotsByKey[key] or {}
	local start = if rotatingSlots[key] then table.find(slots, lastSlot[key] or "") or 0 else 0
	for n = 1, #slots do
		local id = slots[(start + n - 1) % #slots + 1]
		if JobService.isFree(id, player) then
			return id
		end
	end
	return siteByAddress[key]
end

-- The site's part nearest a point across the ground, and how far it is.
function Stops.nearestPart(site: Site, from: Vector3): (BasePart?, number)
	local best: BasePart?, near = nil, math.huge
	for _, part in site.parts do
		local away = Vector3.new(part.Position.X - from.X, 0, part.Position.Z - from.Z).Magnitude
		if away < near then
			best, near = part, away
		end
	end
	return best, near
end

-- True if nobody else has the site's property reserved (one job per property at a time), or
-- (Level 13) the area of any place its steps are worked at.
function JobService.isFree(siteId: string, player: Player?): boolean
	local site = sites[siteId]
	if not site then
		return false
	end
	for _, area in stepAreas(site) do
		if reservedBy[area] ~= nil and reservedBy[area] ~= player or othersShare(area, player) then
			return false
		end
	end
	for _, area in site.shares or {} do
		if reservedBy[area] ~= nil and reservedBy[area] ~= player then
			return false -- (Level 14) the floor is being swept
		end
	end
	if othersShare(site.property, player) then
		return false
	end
	local holder = reservedBy[site.property]
	if holder == player then
		return true
	elseif holder ~= nil then
		return false
	end
	-- (Level 11) a closed work area's call isn't offered, or taken, while a ridden bike or a vehicle
	-- that's out is in it (WorkZoneService)
	local area = WorkBarriers.forJob(site.jobType)
	if area and WorkZoneService.occupied(area) then
		return false
	end
	-- (Level 14) and a forklift there to drive
	local pallets = Jobs[site.jobType].pallets
	return pallets == nil or ForkliftLink.isFree(pallets.building)
end

function JobService.reserve(player: Player, siteId: string, alsoHold: { string }?): boolean
	if not JobService.isFree(siteId, player) then
		return false
	end
	local property = sites[siteId].property
	-- (Level 13) the places its steps are worked at are held with it. A group walk: the other dogs'
	-- homes too, so nobody else walks those dogs.
	local hold = stepAreas(sites[siteId])
	for _, other in alsoHold or {} do
		table.insert(hold, other)
	end
	for _, other in hold do
		if reservedBy[other] ~= nil and reservedBy[other] ~= player then
			return false
		end
	end
	-- (reserved again as the job starts: what the call held stays held)
	local held = if reservedBy[property] == player then heldWith[property] or {} else {}
	reservedBy[property] = player
	for _, other in hold do
		reservedBy[other] = player
		if not table.find(held, other) then
			table.insert(held, other)
		end
	end
	heldWith[property] = if #held > 0 then held else nil
	for _, area in sites[siteId].shares or {} do
		local on = sharedBy[area] or {}
		sharedBy[area] = on
		on[player] = true
	end
	return true
end

-- (2026-12-20) A detail (Config/Detailing): can a call for it ring now, with at least the
-- smallest detail's cars free? True for every other site.
function JobService.carsReady(player: Player, siteId: string): boolean
	local site = sites[siteId]
	if site and site.rounds then
		return SiteMakers.nextRound(site, player) ~= nil
	elseif not site or not site.cars then
		-- (Level 17) a business's own trucks and the cars in its yard: nobody else is washing one of them
		for _, vehicle in if site then site.vehicles or {} else {} do
			local holder = reservedBy[carKey(vehicle)]
			if holder ~= nil and holder ~= player then
				return false
			end
		end
		return true
	end
	local free = #freeCars(site.cars, player)
	-- (Level 14) five cars, or no call: its own lot's and the ones next door
	local wanted = Detailing.carsFor(ProgressionService.getLevel(player)) or 0
	if wanted >= Detailing.MAX_CARS then
		return free > 0 and free + #freeCars(site.nextDoor, player) >= wanted
	end
	return free >= Detailing.CARS[1].cars
end

-- (Level 14) How many of the cars a ringing detail holds are on its own lot, and how many next door.
function JobService.carsPerLot(player: Player, siteId: string): (number, number)
	local site, held = sites[siteId], pendingCars[player]
	local here, more = 0, 0
	for _, car in if site and held and held.siteId == siteId then held.cars else {} do
		if site.nextDoor and table.find(site.nextDoor, car) then
			more += 1
		else
			here += 1
		end
	end
	return here, more
end

-- (Level 17) The next round of cars that could come now (Config/CarSpots): the one after the last, with every
-- space of it, and what's kept clear for it, nobody else's.
function SiteMakers.nextRound(site: Site, player: Player): { string }?
	local rounds = site.rounds or {}
	for n = 1, #rounds do
		local round = rounds[((site.roundLast or 0) + n - 1) % #rounds + 1]
		local free = true
		for _, hold in VisitingCars.Spots.holdsOf(round) do
			free = free and (reservedBy[hold] == nil or reservedBy[hold] == player)
		end
		if free and VisitingCars.roundClear(round) then
			return round
		end
	end
	return nil
end

-- (Level 17) The job's accepted: its cars come, the round held when it rang or, if somebody has parked in one of
-- its spaces since, another. In the order they're washed, from the end nearer the player. Nil: no room anywhere.
function SiteMakers.bringRound(site: Site, player: Player, held: { string }?): { Model }?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local round = if held and VisitingCars.roundClear(held) then held else SiteMakers.nextRound(site, player)
	if not round or not JobService.reserve(player, site.id, VisitingCars.Spots.holdsOf(round)) then
		return nil
	end
	local order = if root
		then VisitingCars.Spots.fromNearer(round, root.Position.X, root.Position.Z)
		else round
	local cars = VisitingCars.bring(order)
	if cars then
		site.roundLast = table.find(site.rounds :: any, round)
		site.vehicleNames = {}
		for i, name in order do
			(site.vehicleNames :: { string })[i] = VisitingCars.Spots.SPOTS[name].place
		end
		site.car = cars[1]
	end
	return cars
end

-- The cars a ringing detail will take, up to `wanted`: held with its site (JobService.reserve's
-- `alsoHold`) until the call ends, and taken when it starts. Nil for every other site. Also how many cars the
-- phone says, if it does.
function JobService.chooseCars(player: Player, siteId: string, wanted: number): ({ string }?, number?)
	local site = sites[siteId]
	if site and site.rounds then
		local round = SiteMakers.nextRound(site, player)
		pendingCars[player] = { siteId = siteId, cars = {}, round = round }
		-- (Employees' Cars are always one business's, side by side: only a contract says how many)
		local says = round ~= nil and Jobs[site.jobType].steps[1].vehicle ~= nil
		return if round then VisitingCars.Spots.holdsOf(round) else {}, if says then #round else nil
	elseif site and site.vehicles then
		local own = {}
		for _, vehicle in site.vehicles do
			table.insert(own, carKey(vehicle))
		end
		return own, nil -- (Level 17) no detail takes one of them meanwhile
	elseif not site or not site.cars then
		return nil, nil
	end
	local cars = pickCars(site, wanted, player)
	pendingCars[player] = { siteId = siteId, cars = cars }
	local keys = {}
	for _, car in cars do
		table.insert(keys, carKey(car))
	end
	return keys, #keys
end

function JobService.release(player: Player, siteId: string?)
	local site = siteId and sites[siteId]
	if site and reservedBy[site.property] == player then
		reservedBy[site.property] = nil
		for _, other in heldWith[site.property] or {} do
			if reservedBy[other] == player then
				reservedBy[other] = nil
			end
		end
		heldWith[site.property] = nil
		stopSharing(player, site.shares or {})
	end
end

-- A group dog walk called by this customer: them first, then up to `count` - 1 of the customers
-- with the nearest other dogs whose homes nobody else has reserved (Config/DogWalks.choosePack).
-- (From Level 10 on each walk has its own dogs, DogWalks.WALKS, whoever else is walking them.)
function JobService.packFor(player: Player, npcId: string, count: number, jobId: string?): { string }
	local own = jobId and DogWalks.packOf(jobId, npcId)
	if own then
		return own
	end
	local caller = NPCs[npcId]
	if not caller or not caller.dog then
		return {}
	end
	local others = {}
	for _, npc in NPCs do
		local holder = reservedBy[npc.address]
		-- (only dogs whose owners offer the group walk: Westbridge's have walks of their own)
		if
			npc.dog
			and table.find(npc.jobs, "GroupDogWalk")
			and npc.address ~= caller.address
			and (holder == nil or holder == player)
		then
			table.insert(others, npc.address)
		end
	end
	local ids = {}
	for _, address in DogWalks.choosePack(caller.address, others, count) do
		for id, npc in NPCs do
			if npc.address == address and npc.dog then
				table.insert(ids, id)
				break
			end
		end
	end
	return ids
end

-- The homes a group walk holds besides the caller's (the other dogs' owners' addresses). The walks from Level
-- 10 on hold none: younger players still get their own walks with those dogs.
function JobService.packHomes(pack: { string }?, jobId: string?): { string }?
	if not pack or #pack < 2 or (jobId and DogWalks.WALKS[jobId]) then
		return nil
	end
	local homes = {}
	for i = 2, #pack do
		local npc = NPCs[pack[i]]
		if npc then
			table.insert(homes, npc.address)
		end
	end
	return homes
end

-- ((Level 15) or it's one of the front yards the job mows)
function Stops.worksAt(site: Site, property: string): boolean
	return site.property == property
		or site.around == property
		or (site.home ~= nil and site.holds ~= nil and table.find(site.holds, property) ~= nil)
end

-- The job id of an accepted job at this property (an address, or a work area inside it such as
-- its floor), if anyone has one; read by
-- ResidentService so the people who live there keep clear of it. Changes nothing.
function JobService.activeAt(property: string): string?
	for _, job in jobs do
		local site = sites[job.siteId]
		if site and Stops.worksAt(site, property) then
			return job.jobId
		end
	end
	return nil
end

-- The player with an accepted job at this property (an address), if anyone has one; read by
-- ResidentService so the people who live there turn to watch them work now and then. Changes
-- nothing.
function JobService.workerAt(property: string): Player?
	for player, job in jobs do
		local site = sites[job.siteId]
		if site and Stops.worksAt(site, property) then
			return player
		end
	end
	return nil
end

-- Whether anyone has a job of this type (Config/Jobs id) running anywhere: shoppers keep off the
-- Maple Market counter while a grocery order waits there (Milestone 4D).
function JobService.running(jobId: string): boolean
	for _, job in jobs do
		if job.jobId == jobId then
			return true
		end
	end
	return false
end

-- Every property and who has it (the Studio dev panel lists them).
function JobService.reservations(): { [string]: Player }
	return table.clone(reservedBy)
end

-- Is this point (across the ground) inside any job's work area, or within `margin` studs of one?
-- Every job's, worked on now or not (VehicleService parks nothing where work happens).
function JobService.inWorkArea(point: Vector3, margin: number): boolean
	for _, site in sites do
		for _, part in site.parts do
			local p = part.CFrame:PointToObjectSpace(point)
			if
				math.abs(p.X) <= part.Size.X / 2 + margin
				and math.abs(p.Z) <= part.Size.Z / 2 + margin
				and math.abs(p.Y) <= part.Size.Y / 2 + 8
			then
				return true
			end
		end
	end
	return false
end

-- Is the player's job a delivery (the whole trip is the job, so it's walked)?
function JobService.isDelivery(job: Job): boolean
	local first = Jobs[job.jobId] and Jobs[job.jobId].steps[1]
	return first ~= nil and first.route == "Delivery"
end

-- (Level 12) May the player ride now: a delivery, all the way, or the step of the job's own stops
-- while it's being worked (event serving's trays, to the event; the rest of it is on foot).
function JobService.isRidden(job: Job): boolean
	if JobService.isDelivery(job) then
		return true
	end
	local def = Jobs[job.jobId]
	local step = def and def.steps[job.step or 1]
	if step and step.surface == "Visits" then
		return true -- (Level 16) from one dog's home to the next; the buttons there are pressed on foot
	end
	return step ~= nil and step.stops ~= nil and not step.orders -- (trunk orders: all on foot)
end

-- The player accepted a call: the job starts with the walk there. The site must already be
-- reserved for them (CallService reserves it when the call rings).
function JobService.begin(player: Player, call: Calls.CallInfo)
	local siteId = call.siteId
	-- (11.6) an existing job is checked first, so a refused start never leaves a reservation
	if not siteId or jobs[player] or not JobService.reserve(player, siteId) then
		return
	end
	-- (Level 14) A forklift is kept for the player from now until the job ends, however long the way there.
	-- If the last one went to somebody else as the phone rang, there's no job (CallService ends the call).
	local pallets = Jobs[call.jobId].pallets
	if pallets and not ForkliftLink.begin(player, pallets.building, pallets.load) then
		JobService.release(player, siteId)
		JobService.tell(player, "Every forklift there is in use  ·  no star lost")
		return
	end
	if slotKeyOf[siteId] then
		lastSlot[slotKeyOf[siteId]] = siteId -- (section 3) the next call there takes the other place
	end
	-- (2026-12-20) a detail: the cars held when it rang (or, rung some other way, the next ones),
	-- the marker and pin at the first (the site is this player's alone now)
	local site = sites[siteId]
	local held = pendingCars[player]
	pendingCars[player] = nil
	local carModels: { Model }? = nil
	if site and site.cars then
		carModels = if held and held.siteId == siteId
			then held.cars
			else pickCars(site, call.cars or 1, player)
		if carModels and carModels[1] then
			markCar(site, carModels[1])
		end
		for _, car in carModels or {} do
			detailedAt[car] = os.clock() -- (slot 12u) the next detail, at any lot, takes others first
		end
	elseif site and site.vehicles then
		carModels = site.vehicles -- (Level 14) a round of work vehicles: always the same ones
	elseif site and site.rounds then
		-- (Level 17) the cars come now; with every space taken since the phone rang, there's no job
		local round = if held and held.siteId == siteId then held.round else nil
		carModels = SiteMakers.bringRound(site, player, round)
		if not carModels or not carModels[1] then
			JobService.release(player, siteId)
			JobService.tell(player, "The parking spaces just filled up  ·  no star lost")
			return
		end
		markCar(site, carModels[1])
	end
	-- (Level 15) several front yards: the way leads to the nearest one
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if site and Jobs[call.jobId].stopOf and root then
		local first = Stops.nearestPart(site, root.Position)
		local top = if first then first.Position + Vector3.new(0, first.Size.Y / 2, 0) else nil
		site.lead = if top then Stops.overRailing(site.beds, top) or top else nil
	end
	-- The tools the player chose for this job (Standard unless they own and chose a pro one).
	local items = InventoryService.equippedFor(player, call.jobId)
	local gear = Gear.tune(Jobs[call.jobId], items)
	-- Each tool in its item's Hartwell look (everyone sees Standard or Pro).
	EquipmentService.setGear(player, items)
	if gear.walkSpeeds then
		EquipmentService.setLeash(player, gear.walkSpeeds, gear.sniffScale)
	end
	jobs[player] = {
		callId = call.id,
		npcId = call.npcId,
		jobId = call.jobId,
		siteId = siteId,
		phase = "Travel",
		acceptedAt = os.clock(),
		spots = {},
		normals = {},
		extras = {},
		steps = {},
		counts = {},
		earned = {},
		measured = {},
		step = 1,
		stepStartedAt = 0,
		cleared = {},
		pack = call.pack,
		gear = gear,
		carModels = carModels,
		visiting = if site and site.rounds then carModels else nil,
		visit = call.visit,
		run = if pallets then ForkliftTasks.new(pallets.tasks) else nil,
	}
	if pallets then
		ForkliftLink.show(player, jobs[player].run)
	end
	-- (Milestone 7A) A delivery route: its packages, each with its fixed share of the pay.
	local def = Jobs[call.jobId]
	local route = def.cargoRoute and Deliveries.byId[def.cargoRoute]
	if route then
		local size = Deliveries.sizeOf(route, call.packages or 0) or route.sizes[1]
		local categories = Deliveries.categoriesFor(route, size.packages)
		local weights = {}
		for i, category in categories do
			weights[i] = Deliveries.WEIGHT[category] or 1
		end
		local shares = DeliveryRoute.shares(size.pay, weights)
		local parcels = {}
		for i, category in categories do
			parcels[i] = {
				id = `{call.id}-P{i}`,
				share = shares[i],
				state = "Waiting",
				stop = 0,
				category = category,
				pickup = route.pickupFor[category] or route.pickups[1],
			}
		end
		jobs[player].parcels = parcels
	end
	if Jobs[call.jobId].pickupName then
		task.spawn(setOutOrder, player, jobs[player])
	end
	if def.steps[1] and def.steps[1].orders then
		task.spawn(setOutTrunkOrders, player, jobs[player])
	end
	send(player)
end

function JobService.getJob(player: Player): Job?
	return jobs[player]
end

-- (Level 15) Is the player only on the way to a stop of a whole property (Config/Properties)? Until its work
-- begins that time is their own: it can be put aside for nothing, and what waits for a job to end (level-ups,
-- messages, invitations) comes now.
function JobService.between(player: Player): boolean
	local job = jobs[player]
	return job ~= nil and job.phase == "Travel" and Stops.isStop(job)
end

-- Does the player have a job that everything else waits for?
function JobService.onJob(player: Player): boolean
	return jobs[player] ~= nil and not JobService.between(player)
end

-- (Level 17) The player's company's name, as it may be shown: `fn` is asked at each of its stops (CompanyService).
function JobService.setCompanyName(fn: (player: Player) -> string?)
	Stops.companyName = fn
end

-- "Carry on later": the stop they were heading to is let go. No star, no pay. False: it had begun.
function JobService.putAside(player: Player, message: string?): boolean
	if not JobService.between(player) then
		return false
	end
	finish(player, false, message, "Later")
	return true
end

-- How far the player is from the nearest part of a place, across the ground.
function JobService.distanceTo(player: Player, siteId: string): number
	local site = sites[siteId]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not site or not root then
		return math.huge
	end
	local _, near = Stops.nearestPart(site, root.Position)
	return near
end

-- How well the job was done, 0 to 1: the average share of each measured step the player cleared
-- themselves (leftovers tidied away when they moved on don't count).
function JobService.quality(job: Job): number
	-- A dog walk's tip comes from the extra stops it took in.
	local def = Jobs[job.jobId]
	if def.tipFrom == "Extras" then
		for s, step in def.steps do
			local range = job.steps[s]
			if step.route == "Extras" and range then
				return DogWalks.quality(job.earned[s], range.needed)
			end
		end
		return 1
	elseif def.tipFrom == "Places" then
		-- a dog walk from Level 10 on: the favorite places it stopped at
		for s, step in def.steps do
			local range = job.steps[s]
			if step.route == "Places" and range then
				return DogWalks.placesQuality(job.earned[s], range.needed)
			end
		end
		return 1
	elseif def.tipFrom == "Time" then
		-- A delivery's tip comes from how quickly it got there (from the pickup).
		local seconds = if job.startedAt then os.clock() - job.startedAt else math.huge
		return Groceries.quality(seconds, job.targetSeconds or math.huge)
	elseif def.tipFrom == "Neatness" then
		-- (Level 14) a forklift job's comes from how squarely the pallets went down
		return if job.run then ForkliftTasks.quality(job.run.neat) else 1
	end
	local totals = {}
	for s, range in job.steps do
		totals[s] = range.needed
	end
	return Quality.average(job.measured, job.earned, totals)
end

-- Job done: base pay, a tip for excellent work, XP and +1 star, then the next call comes. The
-- player's screen shows a reward card (JobReward), sent before the money so the card is up when
-- the cash starts counting. Base pay and the tip go to the Bank as two payments.
-- `qualityOverride` is for the Studio dev panel only.
function JobService.complete(player: Player, qualityOverride: number?)
	local job = jobs[player]
	local data = PlayerDataService.get(player)
	if not job or not data then
		return
	end
	local def = Jobs[job.jobId]
	local npc = NPCs[job.npcId]
	local quality = math.clamp(qualityOverride or JobService.quality(job), 0, 1)
	local tipShare, tier = Quality.tierFor(quality)
	-- (A group walk pays by how many dogs came along; a delivery route by its packages.)
	local count = if job.pack
		then #job.pack
		elseif job.parcels then #job.parcels
		elseif job.carModels and def.carSizes then #job.carModels -- (2026-12-20) a detail: by its cars
		else nil
	job.settled = true -- a route is paid once: here, in full
	local pay, xp = DogWalks.terms(def, count)
	-- Professional skill experience (Config/Skills), from the server's own job record: once, here.
	-- Better work grows skills faster (Skills.QUALITY_BONUS); pay, tips and XP are not affected.
	local skills = Skills.awardFor(def, count, quality)
	-- (Milestone 10.3) the featured skill of the day: extra skill XP in it (never cash or regular XP)
	local featured = Retention.featuredSkill(os.time())
	local featuredExtra = Retention.applyFeatured(skills, featured)
	local tip = Quality.tip(pay, quality)
	-- (Julie, 2026-12-19 evening) a job pays its fixed pay and the quality tip, nothing else: the
	-- travel allowance and the new-customer bonus were removed completely.
	-- (Level 15) a stop of a whole property: which one this was, and the pay for all of them
	local stop = Stops.info(data, job)
	local levelBefore = Levels.ofData(data).level
	local levelAfter = Levels.fromTotalXp(Levels.levelXp(data) + xp + Stops.teamXp(data, job)).level
	local starsBefore = data.Stars
	Net.event("JobReward"):FireClient(player, {
		npcId = job.npcId,
		jobId = job.jobId,
		pay = pay,
		tip = tip,
		tipShare = tipShare,
		total = pay + tip,
		quality = Quality.percent(quality),
		tier = tier,
		xp = xp,
		level = levelAfter,
		skills = skills,
		skillMultiplier = Skills.multiplierFor(quality),
		featured = if featuredExtra > 0 then { skill = featured, extra = featuredExtra } else nil,
		leveledUp = levelAfter > levelBefore,
		stars = Reputation.apply(starsBefore, Reputation.FINISHED) - starsBefore,
		stop = stop,
		company = Stops.companyOf(player, job),
	})
	-- (Level 17) one that goes into the company's books says so in the Wallet (EconomyService.setWording)
	local forCompany = false
	if Stops.Companies.open() then
		local ok, booked = pcall(Stops.CompanyRules.isBooked, data, job.jobId, job.visit, os.time())
		forCompany = ok and booked
	end
	EconomyService.addCash(
		player,
		pay,
		`{if forCompany then Stops.Companies.WALLET else "Job"}: {def.displayName}`,
		{ kind = "Pay", id = job.jobId }
	)
	if tip > 0 then
		EconomyService.addCash(
			player,
			tip,
			`Tip: {if npc then npc.displayName else def.displayName}`,
			{ kind = "Tip", id = job.jobId }
		)
	end
	MetricsService.jobFinished(player, job.jobId, tier, job.acceptedAt, job.startedAt, job.workDoneAt)
	if featuredExtra > 0 then
		MetricsService.event(player, "FeaturedSkillJob", featuredExtra, featured, job.jobId) -- (10.3)
	end
	ProgressionService.addXp(player, xp)
	ReputationService.recordJobFinished(player)
	local stopped: Stopped? = nil
	local noted: { [string]: any }? = nil
	PlayerDataService.update(player, function(d)
		if def.stopOf and not job.visit then
			stopped = Stops.Rules.stopDone(d, job.jobId, os.time()) -- (never the stop without its pay)
		end
		if Stops.Companies.open() then
			-- (Level 17) the visit's stop, the books and the wait, in the same update. Whatever goes wrong there, the
			-- job still ends: its pay is in already, and it would be paid again.
			local ok, result = pcall(Stops.CompanyRules.jobDone, d, {
				jobId = job.jobId,
				npcId = job.npcId,
				pay = pay,
				visit = job.visit,
				part = stopped ~= nil and not stopped.last,
			}, os.time())
			if ok then
				noted = result
				-- (Level 18) and what its employees finished meanwhile: paid in there, so this is only the Wallet's line.
				-- Not "Job": that's the player's own pay, and it's no part of lifetime earnings.
				for _, one in if result and result.team then result.team else {} do
					EconomyService.logTransaction(
						d,
						one.kept,
						`Company: {Jobs[one.jobId].displayName} ({one.name})`,
						"Company",
						one.jobId
					)
				end
			else
				warn(`[JobService] the company's books, {job.jobId}: {result}`)
			end
		end
		local stats = d.Stats
		stats.BaseEarnings += pay
		stats.TipsEarned += tip
		stats.ByJob[job.jobId] = (stats.ByJob[job.jobId] or 0) + 1
		-- in the same update as the job count, so the two are always saved together
		Skills.add(d.SkillXP, skills)
		Skills.record(d.SkillStats, skills, Quality.percent(quality))
		if quality >= 1 then
			stats.PerfectJobs += 1
		end
		if job.parcels then
			stats.PackagesDelivered += #job.parcels
			stats.LargestRoute = math.max(stats.LargestRoute, #job.parcels)
		end
	end)
	if noted and noted.team then
		EconomyService.sendHistory(player)
		for _, one in noted.team do
			MetricsService.cashIn(player, one.kept, "Employee", one.jobId)
		end
	end
	ContactService.recordJob(player, job.npcId, job.jobId, pay + tip)
	-- (Milestone 7.4) a finished job, for MessageService's thank-yous. Only here: a cancelled or
	-- abandoned job never gets one.
	-- (Milestone 9) also the skill XP this job gave and its whole-percent quality, for training
	-- courses and skill level-ups (CareerService)
	local info = {
		npcId = job.npcId,
		jobId = job.jobId,
		quality = quality,
		percent = Quality.percent(quality),
		skills = skills,
		-- (Milestone 10.4) this job, once: weekly goals count each job at most once per goal
		key = string.format("%s-%.3f", job.callId, job.acceptedAt),
		stop = stopped, -- (Level 15) of a whole property
		company = noted, -- (Level 17) and what it did for the player's company
	}
	for _, callback in completedCallbacks do
		task.spawn(callback, player, info)
	end
	-- A delivery ends with the customer's thanks.
	local thanks: string? = nil
	if def.tipFrom == "Time" and npc then
		local lines = if npc.kind == "Business" then Groceries.MARKET_THANKS else Groceries.THANKS
		thanks = `{npc.displayName}: "{lines[random:NextInteger(1, #lines)]}"`
	end
	finish(player, true, thanks) -- the job is gone after this, so it can never pay twice
end

-- The player confirmed they are abandoning the accepted job: −1 star (never below 0), no pay, no
-- XP. Once per job: the job is gone after the first call.
function JobService.abandon(player: Player)
	if not jobs[player] then
		return
	end
	ReputationService.recordJobAbandoned(player)
	MetricsService.event(player, "JobQuit", 1, jobs[player].jobId) -- (10.1)
	finish(player, false, "Assignment abandoned  ·  −1 ★", "Quit")
end

-- The game ends the job (a site went missing, a dev reset): no penalty.
function JobService.cancel(player: Player, message: string?)
	if jobs[player] then
		finish(player, false, message)
	end
end

-- (Level 13) The job is on another step: the area closed for the last one opens, and this one's
-- closes (closeArea).
local function stepBegun(player: Player, job: Job)
	local site = sites[job.siteId]
	if site then
		closeArea(player, job, site)
	end
	-- (Level 14) a round's next vehicle, or a detail's cars next door: a soap bucket beside it
	local step = Jobs[job.jobId].steps[job.step]
	if
		site
		and step
		and job.step <= #job.steps
		and step.kind == "Mud"
		and (step.vehicle or step.lot == "NextDoor")
	then
		setOutBucket(job, site, job.step)
	end
end

-- (Level 13) The pressure washer machine is set down as the player gets to the place they wash, at
-- whichever step that is (on arrival for a wash that comes first, as before).
local WASHER_NEAR = 10
local function washerDue(player: Player, job: Job): boolean
	local step, range = Jobs[job.jobId].steps[job.step], job.steps[job.step]
	if not step or not range or step.tool ~= "PressureWasher" or job.washerAt == Led.washerPlace(step) then
		return false
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return false
	end
	local at = root.Position
	for i = range.first, range.last do
		local spot = job.spots[i]
		if Vector3.new(spot.X - at.X, 0, spot.Z - at.Z).Magnitude <= WASHER_NEAR then
			return true
		end
	end
	return false
end

-- Next step / Finish job: once the current step has its minimum, tidy its leftovers away and move
-- on (finishing the job after the last step, once its minimum time has passed).
local function moveOn(player: Player, job: Job)
	local s = job.step
	local range = job.steps[s]
	if job.phase ~= "Working" or not range or not Steps.canMoveOn(range, job.counts[s]) then
		return
	end
	local tidied = {}
	for index = range.first, range.last do
		if not job.cleared[index] then
			job.cleared[index] = true
			job.counts[s] += 1
			table.insert(tidied, index)
		end
	end
	local before = s
	local def = Jobs[job.jobId]
	job.step = Steps.current(job.steps, job.counts)
	job.stepStartedAt = os.clock()
	stepBegun(player, job)
	local nextStep = if job.step <= #job.steps then def.steps[job.step] else nil
	if nextStep and nextStep.tool ~= def.steps[before].tool then
		EquipmentService.give(
			player,
			nextStep.tool,
			aheadOf(job, job.step),
			nil,
			Led.longerFor(job, job.step)
		)
	end
	local step, cleared, total, minimum = progress(job)
	Net.event("JobProgress"):FireClient(player, step, cleared, total, {}, minimum, Led.count(job))
	if #tidied > 0 then
		Net.event("WorkCleared"):FireAllClients(player.UserId, tidied)
	end
	if isWalk(job) then
		send(player)
	end
end

-- Runs callback(player, { npcId, jobId, quality, percent, skills }) after a job is finished and paid
-- (never for a cancelled or abandoned one, or a partly delivered route): once per job, after the
-- save has the job's skill XP. MessageService's thank-yous, leaderboards and training courses.
function JobService.onCompleted(callback: (player: Player, info: CompletedInfo) -> ())
	table.insert(completedCallbacks, callback)
end

-- Runs callback(player, finished, reason) whenever a job ends (CallService times the next call).
function JobService.onEnded(callback: (player: Player, finished: boolean, reason: EndReason) -> ())
	table.insert(endedCallbacks, callback)
end

-- Finishes the job once every step is done and enough time has passed.
local function finishIfDone(player: Player, job: Job)
	if
		job.phase == "Working"
		and job.startedAt
		and job.step > #job.steps
		and os.clock() - job.startedAt >= minimumSeconds(job)
	then
		JobService.complete(player)
	end
end

-- The current step has enough: tidy away its leftovers (added to `tidied`) and move on to the
-- next step, handing the player its tool. Repeats if the next step needs nothing.
local function advance(player: Player, job: Job, tidied: { number })
	local def = Jobs[job.jobId]
	while job.step <= #job.steps and job.counts[job.step] >= job.steps[job.step].needed do
		local range = job.steps[job.step]
		for index = range.first, range.last do
			if not job.cleared[index] then
				job.cleared[index] = true
				job.counts[job.step] += 1
				table.insert(tidied, index)
			end
		end
		local previous = def.steps[job.step]
		job.step = Steps.current(job.steps, job.counts)
		job.stepStartedAt = os.clock()
		stepBegun(player, job)
		if job.step > #job.steps and not job.workDoneAt then
			job.workDoneAt = os.clock() -- (10.1) the work is done; any wait for the minimum time follows
		end
		local nextStep = if job.step <= #job.steps then def.steps[job.step] else nil
		if nextStep and nextStep.tool ~= previous.tool then
			EquipmentService.give(
				player,
				nextStep.tool,
				aheadOf(job, job.step),
				nil,
				Led.longerFor(job, job.step)
			)
		end
	end
end

-- A group walk: the dog in this slot (job.pack) goes on the leash (slot) or home (minus the slot).
local function handDog(player: Player, job: Job, change: number)
	local slot = math.abs(change)
	local npc = job.pack and NPCs[job.pack[slot]]
	if change > 0 then
		EquipmentService.addDog(player, slot, npc and npc.dog)
	else
		EquipmentService.dropDog(player, slot)
	end
end

-- The client says it cleared these spots (indices into job.spots). Each one is checked: it exists,
-- belongs to the current step, isn't already cleared, the player is near it, and the player isn't
-- clearing faster than the step allows. Refused spots are sent back so the client puts them back.
local function clearSpots(player: Player, indices: unknown)
	local job = jobs[player]
	if not job or job.phase ~= "Working" or not job.startedAt or type(indices) ~= "table" then
		return
	elseif job.run then
		return -- (Level 14) only the forklift puts pallets away (forkliftEvent)
	end
	local list = indices :: { unknown }
	if #list == 0 or #list > MAX_PER_MESSAGE then
		return
	end
	local def = Jobs[job.jobId]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local refused = {}
	local accepted = {}
	for _, value in list do
		if type(value) ~= "number" or value ~= math.floor(value) or not job.spots[value] then
			continue
		end
		local index = value :: number
		if job.cleared[index] then
			continue
		end
		local s = job.step
		local step, range = def.steps[s], job.steps[s]
		if not step or not range or index < range.first or index > range.last then
			table.insert(refused, index) -- not this step's spot
			continue
		end
		if step.stand then
			continue -- (a favorite place counts by standing there: walkDogs)
		end
		if step.inOrder and index ~= nextStop(job) then
			table.insert(refused, index) -- not the next stop yet
			continue
		end
		if step.surface == "Visits" and not Led.mayVisit(player, job, index) then
			table.insert(refused, index) -- (Level 16) the dog isn't out yet, or isn't back
			continue
		end
		if job.parcels and not canHandOver(player, job, index) then
			table.insert(refused, index) -- (a route) not in hands, still riding, or too soon
			continue
		end
		if not job.parcels and step.kind == "Drop" and vehicleCheck(player) then
			table.insert(refused, index) -- (a single delivery, 2026-12-14) handed over on foot
			continue
		end
		local spot = job.spots[index]
		local tool = job.gear.steps[s]
		local reach = tool.reach + tool.ahead + (step.slack or REACH_SLACK)
		local near = root ~= nil
			and Vector3.new(spot.X - root.Position.X, 0, spot.Z - root.Position.Z).Magnitude <= reach
			-- the same floor; (2026-12-24) glass as high as the pole reaches: a tall window's top
			-- row was refused for ever, and the washer, top first, never got to the rest
			and (
				not sites[job.siteId].floorY
				or (
					if step.surface == "Window"
						then Windows.inPole(
							spot.Y - (root.Position.Y - 3),
							Windows.longer(step.from or job.jobId)
						)
						else math.abs(root.Position.Y - spot.Y) < 8
				)
			)
		local elapsed = os.clock() - job.stepStartedAt
		if
			near
			and Grid.fastEnough(
				job.counts[s] + 1 - (job.helped and job.helped[s] or 0), -- (a helper's aren't the player's pace)
				elapsed,
				tool.maxPerSecond,
				Grid.BURST * tool.burstScale
			)
		then
			job.cleared[index] = true
			job.counts[s] += 1
			job.earned[s] += 1
			table.insert(accepted, index)
			Led.worked(job, index)
			if job.visitedAt then
				job.visitedAt[index] = os.clock()
			end
			if step.kind == "Setup" and step.putAway then
				putAwayPiece(job, index) -- (Level 12) a delivery's box, in its place at the business
			elseif step.kind == "Setup" then
				setOutPiece(job, index) -- (Level 11) the chair or table, on its mark
			elseif step.kind == "Stack" then
				takePiece(job, index) -- (Level 12) folded and stacked away, or the plate cleared
			end
			if job.handOver and job.handOver[index] then
				handDog(player, job, job.handOver[index])
			end
			local parcel = job.parcels and job.parcelAt and job.parcels[job.parcelAt[index]]
			local pickup = job.pickupAt and job.pickupAt[index]
			if parcel then
				parcel.state = "Delivered" -- (a route) handed over
			elseif pickup and job.parcels then
				-- (a route) picked up at a counter on the way: into the player's hands
				for _, waiting in job.parcels do
					if waiting.pickup == pickup and DeliveryRoute.canMove(waiting.state, "Carried") then
						waiting.state = "Carried"
					end
				end
			end
			if parcel or pickup then
				job.lastStopAt = os.clock()
				job.dropOff = if job.placeAt and job.placeAt[index + 1]
					then job.placeAt[index + 1]
					else job.dropOff
			end
			advance(player, job, accepted)
			carryNext(player, job)
			local now = def.steps[job.step]
			if now and now.putAway then
				job.dirtLead, job.dirtArea = farDirt(player, job), nil -- the next box's place at once, so the pin never blinks
			end
		else
			table.insert(refused, index)
		end
	end
	local step, cleared, total, minimum = progress(job)
	Net.event("JobProgress"):FireClient(player, step, cleared, total, refused, minimum, Led.count(job))
	if #accepted > 0 and job.parcels then
		moveLoad(player, job) -- the package left the player's hands
	end
	if #accepted > 0 then
		Net.event("WorkCleared"):FireAllClients(player.UserId, accepted)
		if isWalk(job) then
			send(player) -- on to the next stop
		end
	end
	finishIfDone(player, job)
end

-- (Config/Helper) Which home's yard or which flower bed each spot of the step being worked is at, numbered in their
-- order; none for a place that's all one (HelperService shares the work out by it).
function JobService.placesOf(job: Job): { [number]: number }
	local out = {}
	local range, site, own = job.steps[job.step], stepSite(job, job.step), sites[job.siteId]
	local middles: { Vector3 } = {}
	for _, lot in (site and site.lots) or (own and own.lots) or {} do
		table.insert(middles, if lot:IsA("Model") then (lot:GetBoundingBox()).Position else Vector3.zero)
	end
	if #middles == 0 then
		for _, bed in site and site.beds or {} do
			table.insert(middles, Vector3.new((bed.x0 + bed.x1) / 2, 0, (bed.z0 + bed.z1) / 2))
		end
	end
	if not range or #middles < 2 then
		return out
	end
	for i = range.first, range.last do
		local best, near = 1, math.huge
		for k, middle in middles do
			local d = (job.spots[i].X - middle.X) ^ 2 + (job.spots[i].Z - middle.Z) ^ 2
			if d < near then
				best, near = k, d
			end
		end
		out[i] = best
	end
	return out
end

-- (Config/Helper) Where to stand for a spot in a flower bed: beside the bed, on its nearest side with room to stand.
-- nil for a spot that isn't in one.
function JobService.bedside(job: Job, index: number): Vector3?
	local site, spot = stepSite(job, job.step), job.spots[index]
	local beds: { any } = site and site.beds or {}
	local function inBed(x: number, z: number): any
		for _, bed in beds do
			if x >= bed.x0 and x <= bed.x1 and z >= bed.z0 and z <= bed.z1 then
				return bed
			end
		end
		return nil
	end
	local bed = spot and inBed(spot.X, spot.Z)
	if not bed then
		return nil
	end
	local OUT = 1
	local sides = {
		{ spot.X - bed.x0, bed.x0 - OUT, spot.Z },
		{ bed.x1 - spot.X, bed.x1 + OUT, spot.Z },
		{ spot.Z - bed.z0, spot.X, bed.z0 - OUT },
		{ bed.z1 - spot.Z, spot.X, bed.z1 + OUT },
	}
	table.sort(sides, function(a, b)
		return a[1] < b[1]
	end)
	for _, side in sides do
		local ground, slope = groundAt(side[2], side[3], true)
		if
			not inBed(side[2], side[3])
			and math.abs(ground - spot.Y) < 3
			and standable(side[2], ground, side[3], slope)
		then
			return Vector3.new(side[2], ground, side[3])
		end
	end
	return nil
end

-- (Config/Helper) The helper did these spots of the step being worked (HelperService). They count as the player's
-- own, for the step, the pay and the tip; never more than their share (Util/HelperWork.owed), and only on a stop of a
-- whole property. Returns the ones taken.
function JobService.help(player: Player, indices: { number }): { number }
	local job = jobs[player]
	local accepted = {}
	if not job or job.phase ~= "Working" or job.run or not Jobs[job.jobId].stopOf then
		return accepted
	end
	local s = job.step
	local range = job.steps[s]
	if not range then
		return accepted
	end
	local helped = job.helped or {}
	job.helped = helped
	for _, index in indices do
		local done = helped[s] or 0
		if index < range.first or index > range.last or job.cleared[index] then
			continue
		elseif Stops.HelperWork.owed(range.needed, job.counts[s] - done, done) <= 0 then
			break
		end
		job.cleared[index] = true
		job.counts[s] += 1
		job.earned[s] += 1
		helped[s] = done + 1
		table.insert(accepted, index)
	end
	if #accepted == 0 then
		return accepted
	end
	advance(player, job, accepted)
	local step, cleared, total, minimum = progress(job)
	Net.event("JobProgress"):FireClient(player, step, cleared, total, {}, minimum, Led.count(job))
	Net.event("WorkCleared"):FireAllClients(player.UserId, accepted)
	finishIfDone(player, job)
	return accepted
end

-- (Dog walks from Level 10 on, Util/DogOuting) The favorite places: is the player standing still at one, is a
-- dog pulling, and has the nearest one left changed? Asked a few times a second while the walk is on.
local GUIDE_SLACK = 12 -- studs nearer another place must be before the guide turns to it
local function walkDogs(player: Player, job: Job)
	local outing = job.outing
	local step = Jobs[job.jobId].steps[job.step]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not outing or not character or not root then
		return
	end
	local now = os.clock()
	local dt = math.clamp(now - (job.outingAt or now), 0, 1)
	job.outingAt = now
	if not step or not step.stand then
		if outing.pulling then
			outing.pulling = nil -- (heading home: it settles on its own)
			character:SetAttribute("DogPull", nil)
		end
		character:SetAttribute("DogsSniff", nil)
		return
	end
	local function named(slot: number): string
		local owner = job.pack and job.pack[slot]
		local npc = owner and NPCs[owner]
		return if npc and npc.dog then npc.dog.name else "One of the dogs"
	end
	local velocity = root.AssemblyLinearVelocity
	local still = Vector3.new(velocity.X, 0, velocity.Z).Magnitude < DogOuting.STILL
	local nearest, distance = nearestPlace(player, job)
	local at = if nearest and distance <= step.reach + REACH_SLACK then nearest else nil
	local happened = DogOuting.step(outing, dt, still, at)
	character:SetAttribute("DogsSniff", if at and still and not outing.pulling then true else nil)
	character:SetAttribute("DogPull", outing.pulling)
	if happened then
		if happened.kind == "Arrived" then
			if outing.visited == 0 then
				send(player, "Stand still here while they sniff about")
			end
		elseif happened.kind == "Pull" then
			send(player, `{named(happened.dog)} is pulling! Stand still until they settle`)
		elseif happened.kind == "Settled" then
			send(player, `{named(happened.dog)} has settled. On you go`)
		elseif happened.kind == "Visited" then
			local index, s = happened.place, job.step
			job.cleared[index] = true
			job.counts[s] += 1
			job.earned[s] += 1
			local done = { index }
			advance(player, job, done)
			local shown, cleared, total, minimum = progress(job)
			Net.event("JobProgress"):FireClient(player, shown, cleared, total, {}, minimum)
			Net.event("WorkCleared"):FireAllClients(player.UserId, done)
			job.guideTo = nil
		end
	end
	if job.step <= #job.steps and Jobs[job.jobId].steps[job.step].stand then
		nearest, distance = nearestPlace(player, job)
		local leading = job.guideTo
		local other = leading
			and Vector3.new(job.spots[leading].X - root.Position.X, 0, job.spots[leading].Z - root.Position.Z).Magnitude
		if nearest and nearest ~= leading and (not other or other - distance > GUIDE_SLACK) then
			job.guideTo = nearest
			send(player)
		end
	elseif happened and happened.kind == "Visited" then
		send(player) -- on the way home
	end
end

-- (Level 14) What a player on a forklift job did with it (ForkliftLink; the tasks are Util/ForkliftTasks).
-- The work starts, and the clock with it, when they first get in. A pallet picked up again or put back
-- counts as not placed until it's down in its place. Nothing they do can fail the job.
local function forkliftEvent(player: Player, event: ForkliftTasks.Event)
	local job = jobs[player]
	local site = job and sites[job.siteId]
	if not job or not job.run or not site then
		return
	end
	local run: ForkliftTasks.Run = job.run
	if event.kind == "Gone" then
		JobService.cancel(player, "The forklift was put away  ·  no star lost")
		return
	elseif event.kind == "GotIn" and job.phase == "Travel" then
		startWork(job, site)
		Net.event("WorkUpdate"):FireAllClients(player.UserId, workInfo(job))
		send(player)
	end
	if job.phase ~= "Working" or job.step > #job.steps or not ForkliftTasks.hear(run, event) then
		return
	end
	for i, done in run.done do
		job.cleared[i] = if done then true else nil
	end
	job.counts[1] = ForkliftTasks.count(run)
	job.earned[1] = job.counts[1]
	ForkliftLink.show(player, run)
	advance(player, job, {})
	local step, cleared, total, minimum = progress(job)
	Net.event("JobProgress"):FireClient(player, step, cleared, total, {}, minimum)
	finishIfDone(player, job)
end

-- (Milestone 7A) Delivery routes and the bike (VehicleService calls these).
function JobService.isCargoRoute(job: Job): boolean
	return job.parcels ~= nil
end

-- How many of the player's route packages are on their bike now (a single delivery's bag too).
function JobService.loadedCount(player: Player): number
	local n = 0
	local job = jobs[player]
	for _, parcel in if job and job.parcels then job.parcels else {} do
		if parcel.state == "Loaded" then
			n += 1
		end
	end
	if job and not job.parcels and job.holding == false then
		n += 1
	end
	return n
end

-- (2026-12-14, your call) A single delivery is ridden all the way. Once it's picked up, the bag
-- rides in the bike's basket if one is fitted (otherwise it stays in hand), and comes back into
-- hand when the player gets off. It's handed over on foot, as a route's packages are.
local function moveBag(player: Player, job: Job)
	if job.parcels or job.phase ~= "Working" or not JobService.isRidden(job) then
		return
	end
	-- (Level 12) putting boxes away: nothing in the basket, and the hands stay free
	local stepDef = Jobs[job.jobId].steps[job.step or 1]
	if stepDef and stepDef.kind ~= "Drop" then
		if job.holding == false then
			EquipmentService.give(player, stepDef.tool, 0, job.jobId)
			job.holding = true
		end
		showOnBike(player, {})
		return
	end
	local tool = if stepDef then stepDef.tool else Jobs[job.jobId].steps[1].tool
	local riding, _, vehicleId = vehicleCheck(player)
	if riding and vehicleId and CargoService.capacity(player, vehicleId) > 0 then
		if job.holding ~= false then
			EquipmentService.take(player)
			job.holding = false
		end
		local order = Groceries.ORDERS[job.jobId]
		showOnBike(
			player,
			{ if order then order.carry elseif tool == "Box" then "HartwellBox" else "ShoppingBag" }
		)
	else
		if job.holding == false then
			EquipmentService.give(player, tool, 0, job.jobId)
			job.holding = true
		end
		showOnBike(player, {})
	end
end

-- The player got on or off their bike (or it was put away): the packages move.
function JobService.rideChanged(player: Player)
	local job = jobs[player]
	if job and job.parcels then
		moveLoad(player, job)
	elseif job then
		moveBag(player, job)
	end
end

function JobService.setVehicleCheck(fn: (player: Player) -> (boolean, boolean, string?))
	vehicleCheck = fn
end

-- Runs callback(player, props) whenever the packages on the player's bike change.
function JobService.onLoad(callback: (player: Player, props: { string }) -> ())
	table.insert(loadCallbacks, callback)
end

-- A message on the player's screen when they have no job (an Accept that couldn't go ahead).
function JobService.tell(player: Player, message: string)
	if not jobs[player] then
		Net.event("JobUpdate"):FireClient(player, nil, message)
	end
end

-- The player left (a disconnect, a crash, the server closing): no penalty, just free the property
-- and take the work away. The Studio dev panel runs it too, to test that.
function JobService.dropFor(player: Player)
	local job = jobs[player]
	jobs[player] = nil
	if job then
		openArea(job) -- (Level 11) the worker left: their closed work area opens
		settlePartial(player, job) -- (a route: the delivered packages' shares, once)
		if job.parcels or job.holding == false then
			showOnBike(player, {}) -- (a single delivery's bag too, 2026-12-14)
		end
		if job.visiting then
			VisitingCars.sendAway(job.visiting, 0) -- (Level 17)
		end
		JobService.release(player, job.siteId)
		EquipmentService.take(player)
		if job.run then
			ForkliftLink.finish(player) -- (Level 14)
		end
		removeExtras(job)
		if job.phase == "Working" then
			Net.event("WorkUpdate"):FireAllClients(player.UserId, nil, false)
		end
		send(player)
		for _, callback in endedCallbacks do
			task.spawn(callback, player, false, "Left")
		end
	end
	for property, holder in reservedBy do
		if holder == player then
			reservedBy[property] = nil
		end
	end
	pendingCars[player] = nil -- (QA, 2026-12-21) a ringing detail's cars, held for nobody now
	local shared = {}
	for area in sharedBy do
		table.insert(shared, area)
	end
	stopSharing(player, shared) -- (Level 14)
end

function JobService.Init()
	scanSites()
end

-- (Q-T8, 2026-12-19) Every server starts with Maplewood's garden beds planted: each Gardening site
-- gets the job's own finished flowers, laid out and drawn exactly as a finished Gardening job leaves
-- them (tall at the back, low in front, watered), and kept like any finished work. The next
-- Gardening job there clears and replants them as before: its spots are laid out afresh when the
-- player arrives, so the job's pay, work and cells don't change. Nothing is placed in the world
-- (the flowers are drawn on each screen, as for a finished job).
-- (Julie, 2026-12-24: Maplewood's beds at the Westbridge houses, planted from the start) So do the beds
-- in Westbridge marked StartsPlanted = "Gardening" with their Address and SitePart (Residential's
-- SH.BEDS). They have no JobType, so they are never a job site: Maplewood's garden calls can't go
-- there. (Level 12) A customer's yard job there has their id (addYardSite): they start in flower all
-- the same, make way when it begins, and its own flowers stay.
local function markedBeds(): { [string]: Site }
	local beds: { [string]: Site } = {}
	local westbridge = Workspace:FindFirstChild("Westbridge")
	for _, part in if westbridge then westbridge:GetDescendants() else {} do
		local address = part:IsA("BasePart")
			and part:GetAttribute("StartsPlanted") == "Gardening"
			and part:GetAttribute("Address")
		if type(address) == "string" then
			local id = `{address}:Gardening`
			local site = beds[id]
			if not site then
				site = {
					id = id,
					jobType = "Gardening",
					address = address,
					property = address,
					parts = {},
					target = part.Position,
				}
				beds[id] = site
			end
			table.insert(site.parts, part)
		end
	end
	for _, site in beds do
		table.sort(site.parts, function(a, b)
			return (a:GetAttribute("SitePart") or 1) < (b:GetAttribute("SitePart") or 1)
		end)
	end
	return beds
end

local function plantGardens()
	local gear = Gear.tune(Jobs.Gardening, {})
	local beds = markedBeds()
	for id, site in sites do
		if site.jobType == "Gardening" then
			beds[id] = site
		end
	end
	for id, site in beds do
		if site.jobType ~= "Gardening" or kept[id] then
			continue
		end
		local job: Job = {
			callId = "",
			npcId = "",
			jobId = "Gardening",
			siteId = if sites[id] == site then id else "", -- (a marked bed: laid out on its own parts)
			phase = "Travel",
			acceptedAt = 0,
			spots = {},
			normals = {},
			extras = {},
			steps = {},
			counts = {},
			earned = {},
			measured = {},
			step = 1,
			stepStartedAt = 0,
			cleared = {},
			gear = gear,
		} :: any
		startWork(job, site)
		local done = workInfo(job)
		done.siteId = id
		done.cleared = {}
		for index in job.spots do
			table.insert(done.cleared, index)
		end
		if sites[id] ~= site then
			-- (Residential) a marked bed's front faces the street, whichever way its house is turned:
			-- the tall flowers go along its back edge, by the porch (WorkController's backRow)
			done.back = -site.parts[1].CFrame.LookVector
		end
		kept[id] = done
	end
end

function JobService.Start()
	plantGardens() -- (Q-T8) before anyone can ask for the finished work (GetWork)
	Players.PlayerRemoving:Connect(JobService.dropFor)
	ForkliftLink.onEvent(forkliftEvent) -- (Level 14)
	-- (Milestone 7A) A player leaving mid-route is paid for what they delivered before their save
	-- is written and released (dropFor runs again on PlayerRemoving and finds nothing).
	PlayerDataService.beforeRelease(JobService.dropFor)
	-- No cargo changes while a route is out (the Garage shows it locked).
	CargoService.setBusyCheck(function(player: Player)
		local job = jobs[player]
		return job ~= nil and job.parcels ~= nil
	end)
	-- How long each grocery delivery should take (walks measured once, in the background).
	task.spawn(measureDeliveries)
	-- (section 4) the parked vehicles and hidden colliders that keep ground spots clear, listed once
	-- the props are in, so the first job laid out doesn't wait for the list
	task.spawn(function()
		PropService.waitUntilReady()
		solidsHidden()
	end)

	-- A player who joins sees the work already going on (user id -> work), and finished work that
	-- is still done (site id -> work).
	local askLimiter = RateLimiter.new(3, 0.5)
	Net.func("GetWork").OnServerInvoke = function(player: Player)
		local list = {}
		local done = {}
		if askLimiter:allow(player) then
			for owner, job in jobs do
				if job.phase == "Working" then
					list[tostring(owner.UserId)] = workInfo(job)
				end
			end
			for siteId, work in kept do
				done[siteId] = work
			end
		end
		return list, done
	end

	-- Next step / Finish job, and Quit (after the player confirmed it on the job card).
	local commandLimiter = RateLimiter.new(4, 1)
	Net.event("JobCommand").OnServerEvent:Connect(function(player: Player, command: unknown)
		local job = jobs[player]
		if not job or type(command) ~= "string" or not commandLimiter:allow(player) then
			return
		end
		if command == "MoveOn" then
			moveOn(player, job)
		elseif command == "Later" or (command == "Quit" and JobService.between(player)) then
			JobService.putAside(player, Stops.WAITS) -- (Level 15) "Carry on later", never a star
		elseif command == "Quit" then
			JobService.abandon(player)
		end
	end)

	local limiter = RateLimiter.new(20, 10)
	Net.event("JobAction").OnServerEvent:Connect(function(player: Player, indices: unknown)
		if limiter:allow(player) then
			clearSpots(player, indices)
		end
	end)

	-- Watch players heading to a job (the work starts when they reach the site), and finish jobs
	-- that were waiting on the minimum time.
	task.spawn(function()
		while true do
			task.wait(0.2)
			-- (Milestone 11.6) one error skips this tick, never the loop for the whole server
			local ok, problem = pcall(function()
				-- (11.6) a copy: handing out a tool can wait for a mesh to load, and jobs can start or
				-- end meanwhile
				for player, job in table.clone(jobs) do
					if jobs[player] ~= job then
						continue -- ended since this tick began
					end
					local site = sites[job.siteId]
					if
						JobService.between(player)
						and os.clock() - job.acceptedAt > Stops.Properties.ON_THE_WAY_SECONDS
					then
						-- (Level 15) not on their way after all: its homes are free for others again
						JobService.putAside(player, Stops.WAITS)
						continue
					end
					holdDoors(player, job)
					-- (2026-12-25) there: where its first step is. The truck stop's began in the store,
					-- with the picker in hand and the restrooms' paper behind a closed door.
					if
						job.phase == "Travel"
						and site
						and not job.run -- (Level 14: it starts in the forklift, forkliftEvent)
						and hasArrived(player, stepSite(job, 1) or site)
						and Stops.mayBegin(player, job)
					then
						startWork(job, site)
						closeArea(player, job, site) -- (Level 11) a closed work area, from now until it ends
						kept[job.siteId] = nil -- clients take the old finished work away when this starts
						for _, older in replanted(job) do
							kept[older] = nil -- ((Level 15) and an older job's flowers, in the same beds)
						end
						local first = Jobs[job.jobId].steps[math.min(job.step, #job.steps)]
						EquipmentService.give(
							player,
							first.tool,
							aheadOf(job, math.min(job.step, #job.steps)),
							job.jobId, -- (L3) a delivery's own package; other jobs have no order
							Led.longerFor(job, math.min(job.step, #job.steps))
						)
						if jobs[player] ~= job then
							continue -- quit or left while the tool was being made
						end
						if first.tool == "Leash" then
							local npc = NPCs[job.npcId]
							local walk = DogWalks.WALKS[job.jobId]
							EquipmentService.walkDog(
								player,
								npc and npc.dog,
								walk ~= nil and walk.close == true
							)
						end
						if first.tool == "PressureWasher" then
							job.washerAt = Led.washerPlace(first)
							task.spawn(setOutWasher, player, job)
						end
						if job.parcels then
							job.holding = true -- the stack is in hands (onto the bike if they rode up)
							moveLoad(player, job)
						else
							moveBag(player, job) -- (a single delivery: into the basket if they rode up)
						end
						Net.event("WorkUpdate"):FireAllClients(player.UserId, workInfo(job))
						send(player)
					elseif job.phase == "Working" then
						if job.outing then
							walkDogs(player, job)
						end
						-- (Level 11, L6) on a big floor, the guide points to the nearest dust
						local lead, area = farDirt(player, job)
						area = if lead and area then true else nil
						if lead ~= job.dirtLead or area ~= job.dirtArea then
							job.dirtLead, job.dirtArea = lead, area
							send(player)
						end
						if washerDue(player, job) then
							job.washerAt = Led.washerPlace(Jobs[job.jobId].steps[job.step])
							task.spawn(setOutWasher, player, job) -- (Level 13)
						end
						finishIfDone(player, job)
					end
				end
			end)
			if not ok then
				warn(`[JobService] tick: {problem}`)
			end
		end
	end)
end

return JobService
