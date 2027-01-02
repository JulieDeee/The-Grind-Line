--!strict
-- Delivery routes (Milestone 7A, docs/gameplay/MILESTONE_7A_PLAN.md, approved 2026-12-12): several
-- packages from one or more shop counters to several houses, on one trip, for one payment. Data
-- only, so Lune can test it; Util/DeliveryRoute has the rules and JobService runs them.
--
-- A route grows with the player's level (and what their vehicle can carry), like the group dog walk
-- grows with the player's level: four route types, not one job type per size, so routes don't crowd
-- the other work out of the calls. Single deliveries (Config/Groceries) are unchanged.
--
-- Built for later vehicles and districts too: a route lists its pickups (any counters), its
-- packages' categories and sizes, and the vehicle kinds that may carry it.
local Deliveries = {}

export type Size = {
	level: number, -- offered from this player level
	packages: number,
	pay: number, -- base pay for the whole route (approved 2026-12-12)
	xp: number,
	skills: { [string]: number },
	estimatedSeconds: number, -- shown on the call card (the 7A plan's model)
}

export type Route = {
	id: string, -- its Config/Jobs id
	caller: string, -- Config/NPCs id of the customer who calls for it
	-- The counters it picks up from, by the single-order job whose counter it is (Config/Groceries
	-- .ORDERS); the first is where it starts (its route slot is held there).
	pickups: { string },
	-- Each package's category, in order, for a route of `n` packages: `categories[i]`, repeating the
	-- last for any beyond.
	categories: { string },
	-- Which pickup each category comes from (Config/Groceries.ORDERS job id).
	pickupFor: { [string]: string },
	size: string, -- package size (Config/Cargo.SIZES)
	transport: { string }, -- vehicle kinds that may carry it (Config/Vehicles.Kind)
	sizes: { Size },
	-- To be offered: finished single deliveries for this caller first (a relationship), or a finished
	-- route of at least this many packages.
	singlesNeeded: number?,
	routeNeeded: number?,
	-- (Level 12) Where its packages go, if not to houses: business counters, package i to drops[i]
	-- (repeating from the first), each a counter's purchase point under Workspace or a spot on the
	-- floor in front of it { x, y, z } (as Config/Groceries.ORDERS' drops).
	drops: { { name: string, counter: { string }?, at: { number }? } }?,
}

-- Route slots at each shop: how many routes starting there can be out at once (only that slot is
-- held, never a house or a door; 2026-12-12).
Deliveries.ROUTE_SLOTS = 6

-- What each package is worth in a route's base pay, by category: a route's pay is shared out in
-- these proportions (exactly, Util/DeliveryRoute.shares), and a partial route pays the delivered
-- packages' shares only.
Deliveries.WEIGHT = {
	Grocery = 45,
	Retail = 45,
	Hardware = 50,
	-- (Level 12) Westbridge's rounds and Mrs. Chen's collection route: each package alike
	Produce = 45,
	Parcel = 45,
	Linen = 45,
	Garments = 45,
	Towels = 45,
	-- (Level 11, combined jobs) Mrs. Bennett's round
	Documents = 45,
	Papers = 45,
	Dinners = 45, -- (Level 18) the Piazza Kitchen's
	-- (Level 14) the Auto Spa's used towels, on Mrs. Chen's collection
	SpaTowels = 45,
} :: { [string]: number }

-- Timing: the bike's speed for the target time, the slack on it, and the time allowed at each stop
-- (off the bike, to the door, hand over, back on) and at each pickup after the first.
Deliveries.SPEED = 26
Deliveries.SLACK = 1.25
Deliveries.STOP_SECONDS = 8
Deliveries.PICKUP_SECONDS = 10
-- Roads aren't straight: a leg's length for planning is the straight line times this.
Deliveries.PATH_FACTOR = 1.3

local SHOP_ONLY = { "Bicycle" }

Deliveries.LIST = {
	{
		id = "GroceryRoute",
		caller = "Russo",
		pickups = { "GroceryDelivery" },
		categories = { "Grocery" },
		pickupFor = { Grocery = "GroceryDelivery" },
		size = "Standard",
		transport = SHOP_ONLY,
		singlesNeeded = 2,
		sizes = {
			{
				level = 5,
				packages = 2,
				pay = 90,
				xp = 40,
				skills = { Logistics = 40, CustomerService = 15 },
				estimatedSeconds = 70,
			},
			{
				level = 7,
				packages = 3,
				pay = 135,
				xp = 60,
				skills = { Logistics = 60, CustomerService = 20 },
				estimatedSeconds = 85,
			},
		},
	},
	{
		id = "ThreadsRoute",
		caller = "Harper",
		pickups = { "ThreadsDelivery" },
		categories = { "Retail" },
		pickupFor = { Retail = "ThreadsDelivery" },
		size = "Standard",
		transport = SHOP_ONLY,
		singlesNeeded = 2,
		sizes = {
			{
				level = 5,
				packages = 2,
				pay = 90,
				xp = 40,
				skills = { Logistics = 40, CustomerService = 15 },
				estimatedSeconds = 70,
			},
			{
				level = 7,
				packages = 3,
				pay = 135,
				xp = 60,
				skills = { Logistics = 60, CustomerService = 20 },
				estimatedSeconds = 85,
			},
		},
	},
	{
		id = "HardwareRoute",
		caller = "Wilson",
		pickups = { "HardwareDelivery" },
		categories = { "Hardware" },
		pickupFor = { Hardware = "HardwareDelivery" },
		size = "Standard",
		transport = SHOP_ONLY,
		singlesNeeded = 2,
		sizes = {
			{
				level = 6,
				packages = 2,
				pay = 100,
				xp = 45,
				skills = { Logistics = 40, CustomerService = 15 },
				estimatedSeconds = 75,
			},
			{
				level = 8,
				packages = 3,
				pay = 150,
				xp = 65,
				skills = { Logistics = 60, CustomerService = 20 },
				estimatedSeconds = 90,
			},
		},
	},
	{
		-- Mr. Russo sends Main Street's orders out together: one from each counter, and a second of
		-- his own.
		id = "MixedRoute",
		caller = "Russo",
		pickups = { "GroceryDelivery", "ThreadsDelivery", "HardwareDelivery" },
		categories = { "Grocery", "Retail", "Hardware", "Grocery" },
		pickupFor = { Grocery = "GroceryDelivery", Retail = "ThreadsDelivery", Hardware = "HardwareDelivery" },
		size = "Standard",
		transport = SHOP_ONLY,
		routeNeeded = 3,
		sizes = {
			{
				level = 10,
				packages = 4,
				pay = 225,
				xp = 100,
				skills = { Logistics = 90, CustomerService = 25 },
				estimatedSeconds = 130,
			},
		},
	},
	-- (Level 12, Julie's decision 6, 2026-12-21: "the produce, parcel and linen rounds") Westbridge's
	-- rounds: three packages from a business's counter to three other businesses' counters (`drops`),
	-- carried on the bike's cargo and handed over inside, in the best order. Priced by the pay and XP
	-- framework from the time measured in Studio (docs/gameplay/PAY_XP_FRAMEWORK.md): each round
	-- 68 to 77 s of riding and handing over, 2026-12-22, so 75 s.
	{
		-- Mr. Ortiz's produce to The Copper Spoon's kitchen, Maple Market and the Community Center
		id = "ProduceRound",
		caller = "Ortiz",
		pickups = { "MarketRestock" },
		categories = { "Produce" },
		pickupFor = { Produce = "MarketRestock" },
		size = "Standard",
		transport = SHOP_ONLY,
		drops = {
			{ name = "The Copper Spoon's receiving door", at = { -460.5, 0.8, -687.5 } },
			{
				name = "Maple Market's counter",
				counter = { "MainStreet", "Grocery", "Counter", "PurchasePoint" },
			},
			{
				name = "the Community Center's lobby",
				counter = { "CommunityCenter", "CenterBlock", "Lobby", "ServicePoint" },
			},
		},
		sizes = {
			{
				level = 12,
				packages = 3,
				pay = 155,
				xp = 140,
				skills = { Logistics = 65, CustomerService = 10 },
				estimatedSeconds = 75, -- measured in Studio 2026-12-22
			},
		},
	},
	{
		-- Mr. Hayes's parcels to three Main Street shops
		id = "ParcelRound",
		caller = "Hayes",
		pickups = { "ShopParcels" },
		categories = { "Parcel" },
		pickupFor = { Parcel = "ShopParcels" },
		size = "Standard",
		transport = SHOP_ONLY,
		drops = {
			{
				name = "Spoke & Pedal's counter",
				counter = { "MainStreet", "BikeShop", "Counter", "PurchasePoint" },
			},
			{ name = "Threads' counter", counter = { "MainStreet", "Clothing", "Counter", "PurchasePoint" } },
			{
				name = "Hartwell Hardware's counter",
				counter = { "MainStreet", "Hardware", "Counter", "PurchasePoint" },
			},
		},
		sizes = {
			{
				level = 12,
				packages = 3,
				pay = 155,
				xp = 140,
				skills = { Logistics = 65, CustomerService = 10 },
				estimatedSeconds = 75, -- measured in Studio 2026-12-22
			},
		},
	},
	{
		-- Ms. Vasquez's linen: tablecloths to The Copper Spoon, then Town Hall and the Community Center
		id = "LinenRound",
		caller = "Vasquez",
		pickups = { "LinenDelivery" },
		categories = { "Linen" },
		pickupFor = { Linen = "LinenDelivery" },
		size = "Standard",
		transport = SHOP_ONLY,
		drops = {
			{ name = "The Copper Spoon's receiving door", at = { -460.5, 0.8, -687.5 } },
			{ name = "Town Hall's reception", at = { -142.5, 2.6, -478.15 } },
			{
				name = "the Community Center's lobby",
				counter = { "CommunityCenter", "CenterBlock", "Lobby", "ServicePoint" },
			},
		},
		sizes = {
			{
				level = 12,
				packages = 3,
				pay = 155,
				xp = 140,
				skills = { Logistics = 65, CustomerService = 10 },
				estimatedSeconds = 75, -- measured in Studio 2026-12-22
			},
		},
	},
	{
		-- (Julie, 2026-12-21: "Star Laundry's collection route approved") Mrs. Chen's collection: garments
		-- from Threads, towels from the Community Center and soiled linen from Brightwater Linen, all
		-- to Star Laundry's counter (the Main Street route's several pickups, one drop)
		id = "CollectionRoute",
		caller = "Chen",
		pickups = { "GarmentCollection", "CollectionTowels", "LinenDelivery" },
		categories = { "Garments", "Towels", "Linen" },
		pickupFor = { Garments = "GarmentCollection", Towels = "CollectionTowels", Linen = "LinenDelivery" },
		size = "Standard",
		transport = SHOP_ONLY,
		drops = { { name = "Star Laundry's counter", at = { -258, 0.8, -485 } } },
		sizes = {
			{
				level = 12,
				packages = 3,
				pay = 155,
				xp = 140,
				skills = { Logistics = 65, CustomerService = 10 },
				estimatedSeconds = 75, -- measured in Studio 2026-12-22
			},
		},
	},
	-- (Level 11, combined jobs: Executive Development 2026-12-23, "the ten bicycle deliveries as a
	-- few rounds, each with three or four stops, at least 70 s of real work, and fixed pay so riding
	-- further never pays more"; Julie, "yes use the plan") Eight of the ten bicycle deliveries, on
	-- three rounds of three packages, each package from its own counter to its approved destination,
	-- in the best order.
	-- Priced by the pay and XP framework (docs/gameplay/PAY_XP_FRAMEWORK.md) from the path sums: the
	-- straight line × 1.15 at the bike's 26 studs a second, 3 s at the start, 8 s at each counter
	-- after (the model that gives Level 12's rounds 72 and 74 s, measured at 68 to 77). Three or more
	-- stops and a cargo route: +20% XP. (2026-12-23) Measured in Studio: the ride along the paths at
	-- 26 studs a second, 8 s a hand-over and 10 s a pickup after the first (68.4 s for Level 12's
	-- ParcelRound, measured at 68.3), every pickup and hand-over played; priced by the framework.
	{
		-- Mr. Hayes's parcels for Economy Motors and Premier Automotive, and Mr. Sawyer's fittings for
		-- Westbridge Auto Service, collected at his checkout on the way: 87.4 s measured, so 90
		id = "MotorRowParcelRound",
		caller = "Hayes",
		pickups = { "MotorRowParcelRound", "SawyerCheckout" },
		categories = { "Hardware", "Parcel" },
		pickupFor = { Hardware = "SawyerCheckout", Parcel = "MotorRowParcelRound" },
		size = "Standard",
		transport = SHOP_ONLY,
		drops = {
			{ name = "Westbridge Auto Service's check-in", at = { 279, 0.8, -685.8 } },
			{ name = "Economy Motors' welcome desk", at = { 347.4, 0.8, -576 } },
			{ name = "Premier Automotive's reception", at = { 269.3, 0.8, -556.5 } },
		},
		sizes = {
			{
				level = 11,
				packages = 3,
				pay = 190,
				xp = 160,
				skills = { Logistics = 75, CustomerService = 10 },
				estimatedSeconds = 90,
			},
		},
	},
	{
		-- Mr. Hayes's office parcel for Town Hall and event supplies for Lakeside, and Mr. Sawyer's
		-- maintenance supplies for the T&L Academy, collected at his checkout on the way: 84.8 s
		-- measured (with the walk to the bike at Lakeside: it can't be fetched under the roof), so 90
		id = "WestParcelRound",
		caller = "Hayes",
		pickups = { "WestParcelRound", "SawyerCheckout" },
		categories = { "Parcel", "Parcel", "Hardware" },
		pickupFor = { Parcel = "WestParcelRound", Hardware = "SawyerCheckout" },
		size = "Standard",
		transport = SHOP_ONLY,
		drops = {
			{ name = "Town Hall's reception", at = { -142.5, 2.6, -478.15 } },
			{ name = "Lakeside Event Rentals' reception", at = { -271, 0.8, -697.7 } },
			{ name = "the T&L Academy's enrollment counter", at = { -658.25, 0.8, -860.25 } },
		},
		sizes = {
			{
				level = 11,
				packages = 3,
				pay = 190,
				xp = 160,
				skills = { Logistics = 75, CustomerService = 10 },
				estimatedSeconds = 90,
			},
		},
	},
	{
		-- Mrs. Bennett's Town Hall Documents: the new notices to the Community Center, its papers for
		-- the council collected there and brought back to reception, and the T&L Academy's documents:
		-- 91.6 s measured (the lobby's hand-over and pickup one visit), so 90. (It was the papers
		-- alone, $250 for 120 s on a 23 s ride.)
		id = "TownHallDocuments",
		caller = "Bennett",
		pickups = { "TownHallDocuments", "TownHallPapers" },
		categories = { "Documents", "Papers", "Documents" },
		pickupFor = { Documents = "TownHallDocuments", Papers = "TownHallPapers" },
		size = "Standard",
		transport = SHOP_ONLY,
		drops = {
			{
				name = "the Community Center's lobby",
				counter = { "CommunityCenter", "CenterBlock", "Lobby", "ServicePoint" },
			},
			{ name = "Town Hall's reception", at = { -142.5, 2.6, -478.15 } },
			{ name = "the T&L Academy's enrollment counter", at = { -658.25, 0.8, -860.25 } },
		},
		sizes = {
			{
				level = 11,
				packages = 3,
				pay = 190,
				xp = 160,
				skills = { Logistics = 75, CustomerService = 10 },
				estimatedSeconds = 90,
			},
		},
	},
	-- (Level 14: docs/gameplay/LEVEL_14_PLAN.md, approved by Julie 2026-12-26) The linen round and the laundry
	-- collection with a fourth stop at the Auto Spa's counter, inside its reception: four packages, as the
	-- Main Street Route has, so the bike needs its basket and panniers. Each takes the place of the
	-- three-stop round and of the short delivery whose stop it already makes (Config/Jobs `outgrownBy`).
	-- Priced by the framework from an estimate; each is timed in Studio before Level 14 opens.
	{
		id = "LinenRoundFour",
		caller = "Vasquez",
		pickups = { "LinenRoundFour" },
		categories = { "Linen" },
		pickupFor = { Linen = "LinenRoundFour" },
		size = "Standard",
		transport = SHOP_ONLY,
		drops = {
			{ name = "The Copper Spoon's receiving door", at = { -460.5, 0.8, -687.5 } },
			{ name = "Town Hall's reception", at = { -142.5, 2.6, -478.15 } },
			{
				name = "the Community Center's lobby",
				counter = { "CommunityCenter", "CenterBlock", "Lobby", "ServicePoint" },
			},
			{ name = "Precision Auto Spa's reception", at = { 648.4, 0.8, -528.5 } },
		},
		sizes = {
			{
				level = 14,
				packages = 4,
				pay = 220,
				xp = 180,
				skills = { Logistics = 90, CustomerService = 10 },
				estimatedSeconds = 105,
			},
		},
	},
	{
		id = "CollectionRouteFour",
		caller = "Chen",
		pickups = { "CollectionRouteFour", "CollectionTowels", "LinenDelivery", "SpaTowels" },
		categories = { "Garments", "Towels", "Linen", "SpaTowels" },
		pickupFor = {
			Garments = "CollectionRouteFour",
			Towels = "CollectionTowels",
			Linen = "LinenDelivery",
			SpaTowels = "SpaTowels",
		},
		size = "Standard",
		transport = SHOP_ONLY,
		drops = { { name = "Star Laundry's counter", at = { -258, 0.8, -485 } } },
		sizes = {
			{
				level = 14,
				packages = 4,
				-- (ridden in Studio 2026-12-27: 109 s, so paid for 105; it was $250 and 205 XP at 120)
				pay = 220,
				xp = 180,
				skills = { Logistics = 90, CustomerService = 10 },
				estimatedSeconds = 105,
			},
		},
	},
	-- (Level 18, off: docs/gameplay/LEVEL_18_AND_19_PLAN.md) Restaurant Row's two, four packages each. Priced by the
	-- framework from estimates, by what the measured rounds take for their length (Motor Row's 1,259 studs, 87 s); each
	-- is ridden in Studio once the Row stands there.
	{
		-- Mr. Ortiz's produce, and Brightwater Linen's clean linens collected on the way, to the four back doors: each
		-- is handed over just inside, where World keeps 6 by 3 clear (docs/world/DOWNTOWN_SITES_17_18_22.md section 1)
		id = "RestaurantRowRound",
		caller = "Ortiz",
		pickups = { "RestaurantRowRound", "LinenDelivery" },
		categories = { "Produce", "Produce", "Linen", "Linen" },
		pickupFor = { Produce = "RestaurantRowRound", Linen = "LinenDelivery" },
		size = "Standard",
		transport = SHOP_ONLY,
		drops = {
			{ name = "Fountain Coffee's back door", at = { 53, 0.8, -874.5 } },
			{ name = "Buttercup Bakery's back door", at = { 83, 0.8, -874.5 } },
			{ name = "the Piazza Kitchen's back door", at = { 135, 0.8, -874.5 } },
			{ name = "WB Grill's back door", at = { 175, 0.8, -874.5 } },
		},
		sizes = {
			{
				level = 18,
				packages = 4,
				pay = 155,
				xp = 140,
				skills = { Logistics = 65, CustomerService = 10 },
				estimatedSeconds = 75,
			},
		},
	},
	{
		-- Mr. Romano's dinners, from the end of his pizza bar to two desks and two front doors
		id = "MealsOut",
		caller = "Romano",
		pickups = { "MealsOut" },
		categories = { "Dinners" },
		pickupFor = { Dinners = "MealsOut" },
		size = "Standard",
		transport = SHOP_ONLY,
		drops = {
			{ name = "Town Hall's reception", at = { -142.5, 2.6, -478.15 } },
			{ name = "Lakeside Event Rentals' reception", at = { -271, 0.8, -697.7 } },
			{ name = "1 Willow Crescent's front door", at = { -532, 2, -1092.35 } },
			{ name = "2 Willow Crescent's front door", at = { -532, 2, -1150.35 } },
		},
		sizes = {
			{
				level = 18,
				packages = 4,
				pay = 190,
				xp = 160,
				skills = { Logistics = 75, CustomerService = 10 },
				estimatedSeconds = 90,
			},
		},
	},
} :: { Route }

Deliveries.byId = {} :: { [string]: Route }
for _, r in Deliveries.LIST do
	assert(Deliveries.byId[r.id] == nil, `Deliveries: duplicate route {r.id}`)
	Deliveries.byId[r.id] = r
end

function Deliveries.get(id: unknown): Route?
	return if type(id) == "string" then Deliveries.byId[id] else nil
end

-- The biggest size of this route a player at `level` whose vehicle carries `capacity` units can
-- be offered, or nil.
function Deliveries.sizeFor(route: Route, level: number, capacity: number): Size?
	local best: Size? = nil
	for _, s in route.sizes do
		if level >= s.level and capacity >= s.packages then
			best = s
		end
	end
	return best
end

-- The size with exactly this many packages, or nil.
function Deliveries.sizeOf(route: Route, packages: number): Size?
	for _, s in route.sizes do
		if s.packages == packages then
			return s
		end
	end
	return nil
end

-- The category of each of a route's `n` packages.
function Deliveries.categoriesFor(route: Route, n: number): { string }
	local out = {}
	for i = 1, n do
		table.insert(out, route.categories[math.min(i, #route.categories)])
	end
	return out
end

-- The size of this route a player may be offered now, or nil: their level and what their vehicle
-- carries (Deliveries.sizeFor), and the relationship first: `singlesNeeded` finished single
-- deliveries from its first counter (`byJob`: finished jobs by job id), or for the Main Street
-- route a finished route of `routeNeeded` packages (`largestRoute`).
function Deliveries.eligible(
	route: Route,
	level: number,
	capacity: number,
	byJob: { [string]: number },
	largestRoute: number
): Size?
	if route.singlesNeeded and (byJob[route.pickups[1]] or 0) < route.singlesNeeded then
		return nil
	end
	if route.routeNeeded and largestRoute < route.routeNeeded then
		return nil
	end
	return Deliveries.sizeFor(route, level, capacity)
end

-- The lowest level the route is offered at.
function Deliveries.unlockLevel(route: Route): number
	return route.sizes[1].level
end

return Deliveries
