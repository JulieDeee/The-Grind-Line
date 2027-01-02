--!strict
-- Grocery delivery (Milestone 3): where orders are picked up and delivered, and how long a
-- delivery should take. Data and pure helpers only, so it can be tested with Lune. JobService
-- finds the counter and the front doors in the place.
--
-- The customer's order waits in bags on the Maple Market counter. The player picks it up there
-- (the job's site), carries the bags to the customer's front door and hands them over. Apartment
-- residents get theirs at the apartment building's front door, homeowners at their own front
-- door. Mr. Russo's orders are for his market's customers: a house in Maplewood.
--
-- The trip is timed from the pickup. Each drop-off's target time comes from the walk there
-- (measured by pathfinding when the server starts): on time earns the 20% tip, within 1.5 times
-- the target 10%, later just the pay. A delivery faster than the straight line at MAX_SPEED is
-- refused, so a bicycle (or anything faster later) only needs MAX_SPEED raised.

local Groceries = {}

-- The pickup: the Maple Market counter's purchase point (a path under Workspace).
Groceries.COUNTER = { "MainStreet", "Grocery", "Counter", "PurchasePoint" }

-- Every kind of delivery (2026-12-11, docs/gameplay/STARTER_JOBS_PLAN.md step 2), by job: the
-- counter the order waits on, what it's carried in (a Config/Props prop, at this scale), and how
-- many orders from one shop can be out at once. Each order holds only itself (its own "order n"
-- work area), so a shop's windows and sidewalk can still be worked; a grocery order still holds
-- the customer's whole property (one at a time).
--   * Hartwell Hardware: Mr. Wilson's orders, a taped cardboard box, to a house in Maplewood.
--   * Threads: Ms. Harper's orders, a boutique shopping bag, to a house in Maplewood.
--   * (Level 11) Westbridge's businesses: one Standard package from a counter to another shop's
--     counter (`drops`), most of them from Westbridge to Maplewood. Westbridge's counters are given
--     as a spot on the floor in front of them (`at`): their service points share one name, so a
--     path can't pick one out (tools/westbridge-build).
-- (Level 11) A counter to deliver to: a part under Workspace (its middle, on its floor), or a spot.
export type Point = { name: string, counter: { string }?, at: { number }? }
export type Order = {
	counter: { string }?, -- the pickup: the counter's purchase point under Workspace
	at: { number }?, -- (Level 11) or a spot on the floor in front of the counter { x, y, z }
	shelf: { number }?, -- (Level 11) where an `at` counter's package waits { x, y, z }, set on the
	-- counter top found below it (nil: none shown)
	carry: string,
	scale: number,
	slots: number,
	slotName: string?,
	drops: { Point }?, -- (Level 11) delivered to one of these, at random (nil: a house in Maplewood)
	-- (Level 12) a counter that's only a route's pickup on the way (no job of its own): its name on
	-- the pin
	pickupName: string?,
	-- (Levels 17 and 18) what each box holds, set out in its stead on a party's table (PARTY_TABLES), in the
	-- order the places are filled (Services/EventPieces, or a GrindLineAssets model)
	sets: { string }?,
}
Groceries.ORDERS = {
	GroceryDelivery = { counter = Groceries.COUNTER, carry = "GroceryBag", scale = 1.2, slots = 1 },
	HardwareDelivery = {
		counter = { "MainStreet", "Hardware", "Counter", "PurchasePoint" },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 3,
	},
	ThreadsDelivery = {
		counter = { "MainStreet", "Clothing", "Counter", "PurchasePoint" },
		carry = "ThreadsBag",
		scale = 1.25,
		slots = 3,
	},
	-- (Milestone 7A) Delivery routes from a counter: up to 6 out at once (Config/Deliveries
	-- .ROUTE_SLOTS), each holding only its own "route n" slot there, never a house or a door.
	ThreadsRoute = {
		counter = { "MainStreet", "Clothing", "Counter", "PurchasePoint" },
		carry = "ThreadsBag",
		scale = 1.25,
		slots = 6,
		slotName = "route",
	},
	-- Maple Market's routes (its own, and the Main Street route that starts there) share its 6 route
	-- slots: the same slot names.
	GroceryRoute = {
		counter = Groceries.COUNTER,
		carry = "GroceryBag",
		scale = 1.2,
		slots = 6,
		slotName = "route",
	},
	MixedRoute = {
		counter = Groceries.COUNTER,
		carry = "GroceryBag",
		scale = 1.2,
		slots = 6,
		slotName = "route",
	},
	HardwareRoute = {
		counter = { "MainStreet", "Hardware", "Counter", "PurchasePoint" },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 6,
		slotName = "route",
	},
	-- (Level 11) Westbridge (docs/gameplay/LEVEL_11_JOB_INVENTORY.md section 2A). Three of each
	-- can be out at once, so several players can work for one business.
	MarketRestock = { -- Mr. Ortiz: boxed produce to Maple Market
		at = { -511, 0.8, -475.5 }, -- Westbridge Produce's order pickup
		shelf = { -511, 4.25, -480.4 },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 3,
		drops = { { name = "Maple Market's counter", counter = Groceries.COUNTER } },
	},
	DryGoodsRun = { -- Mrs. Becker: dry goods to Maple Market
		at = { -541, 0.8, -586.3 }, -- Harvest Foods' will-call counter
		shelf = { -541, 4, -590.8 },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 3,
		drops = { { name = "Maple Market's counter", counter = Groceries.COUNTER } },
	},
	KitchenSupply = { -- Mrs. Becker: supplies next door to The Copper Spoon's kitchen
		at = { -541, 0.8, -586.3 },
		shelf = { -541, 4, -590.8 },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 3,
		drops = { { name = "The Copper Spoon's receiving door", at = { -460.5, 0.8, -687.5 } } },
	},
	CateringDrop = { -- Ms. Moretti: covered trays to Town Hall or the bandstand
		at = { -460.5, 0.8, -687.5 }, -- The Copper Spoon's receiving
		carry = "HartwellBox",
		scale = 1.3,
		slots = 3,
		drops = {
			{ name = "Town Hall's reception", at = { -142.5, 2.6, -478.15 } },
			{ name = "the bandstand", at = { 110, 2.6, -634 } },
		},
	},
	-- (Level 17) Ms. Moretti: a cake, then its cupcakes, to a party (the bandstand's buffet table), an office
	-- (Town Hall's front desk) or a home (left by the front door on the porch)
	TheCake = {
		at = { -460.5, 0.8, -687.5 }, -- The Copper Spoon's receiving
		carry = "CakeBox",
		scale = 1.1,
		slots = 3,
		sets = { "CateringCake", "CateringCupcakes", "CateringCupcakes" },
		drops = {
			{ name = "the bandstand", at = { 110, 2.6, -634 } },
			{ name = "Town Hall's front desk", at = { -142.5, 2.6, -478.15 } },
			{ name = "1 Willow Crescent's front door", at = { -532, 2, -1092.35 } },
			{ name = "2 Willow Crescent's front door", at = { -532, 2, -1150.35 } },
		},
	},
	-- (Level 18) Mrs. Becker: trays of food to a party, in two loads
	PartyFood = {
		at = { -541, 0.8, -586.3 }, -- Harvest Foods' will-call counter
		shelf = { -541, 4, -590.8 },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 3,
		sets = {
			"EventPlatter",
			"EventPlatter",
			"EventPlatter",
			"EventPlatter",
			"EventPlatter",
			"EventPlatter",
		},
		drops = {
			{ name = "the bandstand", at = { 110, 2.6, -634 } },
			{ name = "the club pavilion", at = { 115, 0.8, -474 } },
		},
	},
	HartwellRestock = { -- Mr. Sawyer: boxed hardware to Hartwell Hardware
		at = { -497, 0.8, -817 }, -- Sawyer Lumber's checkout
		carry = "HartwellBox",
		scale = 1.3,
		slots = 3,
		drops = {
			{
				name = "Hartwell Hardware's counter",
				counter = { "MainStreet", "Hardware", "Counter", "PurchasePoint" },
			},
		},
	},
	GarmentCollection = { -- Mrs. Chen: bagged garments from Threads to the laundry
		counter = { "MainStreet", "Clothing", "Counter", "PurchasePoint" },
		carry = "ThreadsBag",
		scale = 1.25,
		slots = 3,
		drops = { { name = "Star Laundry's counter", at = { -258, 0.8, -485 } } },
	},
	LinenDelivery = { -- Ms. Vasquez: tablecloths and towels to the Community Center or Town Hall
		at = { -261.1, 0.8, -603 }, -- Brightwater Linen's counter
		carry = "ThreadsBag",
		scale = 1.25,
		slots = 3,
		drops = {
			{
				name = "the Community Center's lobby",
				counter = { "CommunityCenter", "CenterBlock", "Lobby", "ServicePoint" },
			},
			{ name = "Town Hall's reception", at = { -142.5, 2.6, -478.15 } },
		},
	},
	ShopParcels = { -- Mr. Hayes: parts parcels to Spoke & Pedal
		at = { -224.5, 0.8, -811.2 }, -- Junction Freight & Parcel's pickup window
		carry = "HartwellBox",
		scale = 1.3,
		slots = 3,
		drops = {
			{
				name = "Spoke & Pedal's counter",
				counter = { "MainStreet", "BikeShop", "Counter", "PurchasePoint" },
			},
		},
	},
	-- (Combined jobs, 2026-12-23) Mrs. Bennett's Town Hall Documents, a round from Town Hall's
	-- reception now (Config/Deliveries), where her notices and the Academy's documents wait
	TownHallDocuments = {
		at = { -142.5, 2.6, -478.15 },
		shelf = { -142.5, 6.6, -481 },
		carry = "DocumentBox", -- (Julie, 2026-12-19 late, L3) papers in a document box
		scale = 1,
		slots = 6,
		slotName = "route",
	},
	-- (Julie's directive, 2026-12-20, section 3) Level 11's bicycle deliveries: one Standard package
	-- each (T&L: one a stop, at most 4 units on a bike), from a Westbridge counter to another
	-- business's front counter. World's spots; T&L checked every ride (2026-12-20). Junction's leave from
	-- the parcel counter's COLLECT station, as T&L asked for new pickups there.
	-- (Julie, "yes use the plan", 2026-12-23) Fresh Produce Order and Kitchen Ingredients are
	-- retired: their routes stay with Level 12's Produce Round and Kitchen Supply. The other eight go
	-- out on rounds (Config/Deliveries): Mr. Hayes's two from the parcel counter's COLLECT station,
	-- picking up Mr. Sawyer's boxes at his checkout on the way, and Mrs. Bennett's Town Hall Documents
	-- (above).
	MotorRowParcelRound = {
		at = { -235.25, 0.8, -804.5 },
		shelf = { -235.25, 4.6, -806.75 },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 6,
		slotName = "route",
	},
	WestParcelRound = {
		at = { -235.25, 0.8, -804.5 },
		shelf = { -235.25, 4.6, -806.75 },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 6,
		slotName = "route",
	},
	-- Mr. Sawyer's boxed orders, waiting at Sawyer Lumber's checkout (a pickup on the way)
	SawyerCheckout = {
		at = { -497, 0.8, -817 },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 1,
		slotName = "route",
		pickupName = "Sawyer Lumber's checkout",
	},
	-- the council's papers, waiting at the Community Center's lobby (a pickup on the way)
	TownHallPapers = {
		counter = { "CommunityCenter", "CenterBlock", "Lobby", "ServicePoint" },
		carry = "DocumentBox",
		scale = 1,
		slots = 1,
		slotName = "route",
		pickupName = "the Community Center's lobby",
	},
	-- (Level 12) Westbridge's rounds and Mrs. Chen's collection route (Config/Deliveries): each
	-- starts at a business's counter, up to 6 out at once, each holding only its own route slot.
	ProduceRound = {
		at = { -511, 0.8, -475.5 }, -- Westbridge Produce's order pickup
		shelf = { -511, 4.25, -480.4 },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 6,
		slotName = "route",
	},
	ParcelRound = {
		at = { -224.5, 0.8, -811.2 }, -- Junction Freight & Parcel's pickup window
		carry = "HartwellBox",
		scale = 1.3,
		slots = 6,
		slotName = "route",
	},
	LinenRound = {
		at = { -261.1, 0.8, -603 }, -- Brightwater Linen's counter
		carry = "ThreadsBag",
		scale = 1.25,
		slots = 6,
		slotName = "route",
	},
	CollectionRoute = {
		counter = { "MainStreet", "Clothing", "Counter", "PurchasePoint" }, -- Threads' counter
		carry = "ThreadsBag",
		scale = 1.25,
		slots = 6,
		slotName = "route",
	},
	-- the collection route's towels, waiting at the Community Center's lobby (a pickup on the way)
	CollectionTowels = {
		counter = { "CommunityCenter", "CenterBlock", "Lobby", "ServicePoint" },
		carry = "ThreadsBag",
		scale = 1.25,
		slots = 1,
		slotName = "route",
		pickupName = "the Community Center's lobby",
	},
	-- (Level 14) the same two rounds with a fourth stop: the same counters, the same six route slots
	LinenRoundFour = {
		at = { -261.1, 0.8, -603 }, -- Brightwater Linen's counter
		carry = "ThreadsBag",
		scale = 1.25,
		slots = 6,
		slotName = "route",
	},
	CollectionRouteFour = {
		counter = { "MainStreet", "Clothing", "Counter", "PurchasePoint" }, -- Threads' counter
		carry = "ThreadsBag",
		scale = 1.25,
		slots = 6,
		slotName = "route",
	},
	-- the Auto Spa's used towels, waiting at its reception's counter (a pickup on the way): its check-in
	-- point, in front of the counter's low end (AutoSpa.luau: x 646.4..650.3, z -530..-527, its floor 0.8)
	SpaTowels = {
		at = { 648.4, 0.8, -528.5 },
		carry = "ThreadsBag",
		scale = 1.25,
		slots = 1,
		slotName = "route",
		pickupName = "Precision Auto Spa's reception",
	},
	-- (Level 18) Restaurant Row's two rounds
	RestaurantRowRound = {
		at = { -511, 0.8, -475.5 }, -- Westbridge Produce's order pickup
		shelf = { -511, 4.25, -480.4 },
		carry = "HartwellBox",
		scale = 1.3,
		slots = 6,
		slotName = "route",
	},
	MealsOut = {
		at = { 114, 0.8, -887.6 }, -- Piazza Kitchen: the guests' side of the counter beside the pizza bar
		shelf = { 113.75, 4.6, -884.75 },
		carry = "CakeBox", -- a plain white box
		scale = 1.1,
		slots = 6,
		slotName = "route",
	},
} :: { [string]: Order }

-- What an order from a shop holds while it's out (the shop's own orders, not its whole property).
function Groceries.slotProperty(address: string, n: number, name: string?): string
	return `{address} {name or "order"} {n}`
end

-- The apartment building's front door, for every apartment resident.
Groceries.APARTMENT_DOOR = { "Apartment", "Building", "FrontWall", "Door" }
Groceries.APARTMENT_NAME = "Maplewood Apartments"

-- Where Mr. Russo's orders go (his market's customers), by house address; the hardware and
-- Threads orders go to these houses too.
Groceries.MARKET_ORDERS = {
	"12 Oak Ln",
	"14 Oak Ln",
	"16 Oak Ln",
	"18 Oak Ln",
	"3 Birch Ct",
	"5 Birch Ct",
	"7 Birch Ct",
	"9 Birch Ct",
}

-- Studs a second: walking pace for the target time, and the fastest anyone can deliver. MAX_SPEED
-- stays above the top Fitness speed (21, Config/Fitness), so a fit player is never refused; the
-- target time keeps using the default pace, so Fitness just makes the tip easier.
Groceries.WALK_SPEED = 16
Groceries.MAX_SPEED = 24
-- Seconds the target allows on top of the walk (out of the store, up to the door).
Groceries.TARGET_EXTRA = 8
-- How much slower than the walk the target allows.
Groceries.TARGET_SLACK = 1.25

-- What the customer says when the bags arrive (the job's delivery confirmation).
Groceries.THANKS = {
	"Thank you! That's everything on my list.",
	"Perfect, and the ice cream is still frozen!",
	"Wonderful, thank you so much.",
	"Right on time. Thanks a lot!",
}
Groceries.MARKET_THANKS = {
	"The customer says thanks! You're a natural.",
	"Delivered! That's one happy customer.",
}

-- Where an order for this customer goes: "Apartment", a house address, or nil (a market order,
-- picked from MARKET_ORDERS when the job starts).
function Groceries.dropOffKind(kind: string, address: string): string?
	if kind == "Apartment" then
		return "Apartment"
	elseif kind == "Business" then
		return nil
	end
	return address
end

-- Target seconds for a delivery whose walk is `pathLength` studs.
function Groceries.targetSeconds(pathLength: number): number
	return math.ceil(pathLength / Groceries.WALK_SPEED * Groceries.TARGET_SLACK + Groceries.TARGET_EXTRA)
end

-- The fewest seconds a delivery `straight` studs away (as the crow flies) can take.
function Groceries.minSeconds(straight: number): number
	return math.floor(straight / Groceries.MAX_SPEED)
end

-- How the delivery went, 0 to 1 (Config/Quality tiers: 1 = 20% tip, 0.95 = 10%, 0.85 = none).
function Groceries.quality(seconds: number, target: number): number
	if seconds <= target then
		return 1
	elseif seconds <= target * 1.5 then
		return 0.95
	end
	return 0.85
end

-- A house for a shop's order: one no other delivery is heading to, if any is free (`random(n)`
-- gives 1 to n).
function Groceries.pickHouse(busy: { [string]: boolean }, random: (n: number) -> number): string
	local free = {}
	for _, address in Groceries.MARKET_ORDERS do
		if not busy[address] then
			table.insert(free, address)
		end
	end
	local from = if #free > 0 then free else Groceries.MARKET_ORDERS
	return from[random(#from)]
end

-- (Level 12, Julie's "Yes, add work", the nine's added work approved 2026-12-22) Where a delivery's
-- boxes are put away at the business it went to, by the drop's name (ORDERS' `drops`): marks in
-- order, each { x, z, y, facing } (y: the top of what the box rests on, the floor, a counter or a
-- desk; facing: degrees from north (-Z) toward east (+X), as WorkSites' marks, the box's front to the
-- open floor). A step takes the next of them (Config/Jobs `putAway`), so a second load goes beside
-- the first. World Development's survey (2026-12-22, world-put-away-marks-survey.md): each checked in
-- Studio for the piece's fit, 1.8 apart, free floor to stand on within 2.5, and off the customer
-- side, the doors and the walkways.
-- `hang`: a hook or rail's top, not a floor: the piece hangs with its top there (Star Laundry's rail).
-- (Julie's playtest, 2026-12-27: "there wasnt anything to stock") `stand`: the free floor to stand on
-- for it, from the same survey (each mark's last two numbers, x and z; `floor`: that room's floor).
-- The guide leads there, box by box: the places are behind the counters, out of sight.
export type StoreMark = {
	x: number,
	y: number,
	z: number,
	facing: number,
	hang: boolean?,
	stand: { x: number, y: number, z: number },
}
local function marks(floor: number, list: { { number } }, hang: boolean?): { StoreMark }
	local out = {}
	for _, m in list do
		table.insert(out, {
			x = m[1],
			z = m[2],
			y = m[3],
			facing = m[4],
			hang = hang,
			stand = { x = m[5], y = floor, z = m[6] },
		})
	end
	return out
end
Groceries.STORES = {
	-- the staff side, west of the counter: the west wall and the counter's top. (Executive
	-- Development, 2026-12-22) Nine: World's tenth, at the canned goods' aisle end, keeps the aisle
	-- clear.
	["Maple Market's counter"] = marks(0.85, {
		{ 28.2, -47.4, 0.85, 90, 30.0, -47.4 },
		{ 28.2, -45.6, 0.85, 90, 30.0, -45.6 },
		{ 28.2, -43.8, 0.85, 90, 30.0, -43.8 },
		{ 28.2, -42.0, 0.85, 90, 30.0, -42.0 },
		{ 28.2, -40.2, 0.85, 90, 30.0, -40.2 },
		{ 28.2, -38.4, 0.85, 90, 30.0, -39.6 },
		{ 33.2, -46.4, 4.5, 270, 31.1, -46.4 },
		{ 33.2, -44.6, 4.5, 270, 31.1, -44.6 },
		{ 33.2, -42.8, 4.5, 270, 31.1, -42.8 },
	}),
	-- the store room (Kitchen.Receiving): the north wall, beside the scale, the desk's top
	["The Copper Spoon's receiving door"] = marks(0.8, {
		{ -462.6, -694.8, 0.8, 180, -462.6, -693.1 },
		{ -460.8, -694.8, 0.8, 180, -460.8, -693.1 },
		{ -459.0, -694.8, 0.8, 180, -459.0, -693.1 },
		{ -456.8, -680.4, 0.8, 0, -457.6, -682.2 },
		{ -465.6, -681.4, 3.5, 0, -466.1, -683.1 },
		{ -462.6, -681.4, 3.5, 0, -462.1, -683.1 },
	}),
	-- behind the reception counter, at its two ends (the receptionist's place and the back door clear)
	["Town Hall's reception"] = marks(2.65, {
		{ -147.6, -483.4, 2.65, 90, -149.3, -483.9 },
		{ -147.6, -485.2, 2.65, 90, -145.8, -485.2 },
		{ -147.6, -487.0, 2.65, 90, -145.8, -487.0 },
		{ -137.4, -483.4, 2.65, 270, -139.1, -483.9 },
		{ -137.4, -485.2, 2.65, 270, -135.6, -485.2 },
		{ -137.4, -487.0, 2.65, 270, -135.6, -487.0 },
	}),
	-- the catering buffet, along the west and east railings: on the two buffet tables' top (2.6 + the
	-- table's 2.5), set out while the job is on (STORE_PROPS)
	["the bandstand"] = marks(2.6, {
		{ 100.15, -636.2, 5.1, 90, 102.6, -636.2 },
		{ 100.15, -634.0, 5.1, 90, 102.6, -634.0 },
		{ 100.15, -631.8, 5.1, 90, 102.6, -631.8 },
		{ 119.85, -636.2, 5.1, 270, 117.4, -636.2 },
		{ 119.85, -634.0, 5.1, 270, 117.4, -634.0 },
		{ 119.85, -631.8, 5.1, 270, 117.4, -631.8 },
	}),
	-- (Level 18) the club pavilion's two picnic tables (tools/westbridge-build/Commons.luau: 6.4 by 2.8 round
	-- (109, -480) and (121, -480), tops 3.6), at their ends, where nothing's in the way: the benches run along
	-- their long sides. The west table's four, then the east one's, a load of three at a time.
	["the club pavilion"] = marks(0.8, {
		{ 106.6, -480.9, 3.6, 270, 104.7, -480.9 },
		{ 106.6, -479.1, 3.6, 270, 104.7, -479.1 },
		{ 111.4, -480.9, 3.6, 90, 113.3, -480.9 },
		{ 118.6, -480.9, 3.6, 270, 116.7, -480.9 },
		{ 123.4, -480.9, 3.6, 90, 125.3, -480.9 },
		{ 123.4, -479.1, 3.6, 90, 125.3, -479.1 },
	}),
	-- (Level 17) on Town Hall's reception counter, from the visitors' side (TownHall.luau: 12 wide round x
	-- -142.5, its top 6.3, its front edge at z -479.5)
	["Town Hall's front desk"] = marks(2.6, {
		{ -144.5, -480.6, 6.3, 180, -144.5, -478.3 },
		{ -142.5, -480.6, 6.3, 180, -142.5, -478.3 },
		{ -140.5, -480.6, 6.3, 180, -140.5, -478.3 },
	}),
	-- (Level 17) on the two customers' porches, against the wall on either side of the front door (Residential:
	-- the wall at x -534.5, the deck at 2, the doors' middles at z -1092.35 and -1150.35)
	["1 Willow Crescent's front door"] = marks(2, {
		{ -533.7, -1088.9, 2, 90, -532, -1088.9 },
		{ -533.7, -1087.1, 2, 90, -532, -1087.1 },
		{ -533.7, -1095.8, 2, 90, -532, -1095.8 },
	}),
	["2 Willow Crescent's front door"] = marks(2, {
		{ -533.7, -1146.9, 2, 90, -532, -1146.9 },
		{ -533.7, -1145.1, 2, 90, -532, -1145.1 },
		{ -533.7, -1153.8, 2, 90, -532, -1153.8 },
	}),
	-- the staff side, along the back wall east of the wall shelves
	["Hartwell Hardware's counter"] = marks(0.85, {
		{ 209.0, -62.1, 0.85, 180, 209.0, -60.4 },
		{ 210.8, -62.1, 0.85, 180, 210.8, -60.4 },
		{ 212.6, -62.1, 0.85, 180, 212.6, -60.4 },
		{ 214.4, -62.1, 0.85, 180, 214.4, -60.4 },
	}),
	-- the staff side, along the west partition between its two doors: the bags hang on the second
	-- garment rail (STORE_PROPS), from its four hang points (World, 2026-12-23: Hang1..Hang4 in place)
	["Star Laundry's counter"] = marks(0.84, {
		{ -267.0, -507.7, 8.15, 90, -265.2, -507.7 },
		{ -267.0, -505.9, 8.15, 90, -265.2, -505.9 },
		{ -267.0, -504.1, 8.15, 90, -265.2, -504.1 },
		{ -267.0, -502.3, 8.15, 90, -265.2, -502.3 },
	}, true),
	-- the staff side, east of the desk, under the back windows
	["the Community Center's lobby"] = marks(1.45, {
		{ 84.0, -120.7, 1.45, 270, 82.3, -120.7 },
		{ 84.0, -118.9, 1.45, 270, 82.3, -118.9 },
		{ 84.0, -117.1, 1.45, 270, 82.3, -117.1 },
		{ 84.0, -115.3, 1.45, 270, 82.3, -115.3 },
	}),
	-- the staff side, under the slat wall
	["Spoke & Pedal's counter"] = marks(0.85, {
		{ 106.6, -62.0, 0.85, 180, 106.6, -60.3 },
		{ 108.4, -62.0, 0.85, 180, 108.4, -60.3 },
		{ 110.2, -62.0, 0.85, 180, 110.2, -60.3 },
		{ 112.0, -62.0, 0.85, 180, 112.0, -60.3 },
		{ 113.8, -62.0, 0.85, 180, 113.8, -60.3 },
		{ 115.6, -62.0, 0.85, 180, 115.6, -60.3 },
	}),
} :: { [string]: { StoreMark } }
-- What the guide's pin says over those places.
Groceries.STORE_AT = {
	["Maple Market's counter"] = "Behind the counter",
	["The Copper Spoon's receiving door"] = "Store room",
	["Town Hall's reception"] = "Behind the front desk",
	["the bandstand"] = "Buffet table",
	["Hartwell Hardware's counter"] = "Behind the counter",
	["Star Laundry's counter"] = "Garment rail",
	["the Community Center's lobby"] = "Behind the desk",
	["Spoke & Pedal's counter"] = "Behind the counter",
	["the club pavilion"] = "Picnic table",
	["Town Hall's front desk"] = "Front desk",
	["1 Willow Crescent's front door"] = "By the front door",
	["2 Willow Crescent's front door"] = "By the front door",
} :: { [string]: string }
-- (Levels 17 and 18) The places with a party's table: what a box holds is set out there (Order.sets).
Groceries.PARTY_TABLES = {
	["the bandstand"] = true,
	["the club pavilion"] = true,
} :: { [string]: boolean }
-- (Level 12, Executive Development 2026-12-22) What a business sets out for the boxes while a
-- delivery's job is on, and only then (JobService puts them in the job's folder, with its boxes):
-- GrindLineAssets' models, each centred on { x, z } with its feet at y, its front toward `facing`
-- (degrees, as STORES). The bandstand's two buffet tables (World's spots, 2026-12-22): against the
-- west and east railings, long side along z, clear of the steps, the Events point and the middle.
-- Star Laundry's second garment rail (World, 2026-12-23): along the west partition, its front east to
-- the stand lane, its ends at z -509 and -501, its feet 0.05 into the tile floor (0.85) like the other.
export type StoreProp = { asset: string, x: number, y: number, z: number, facing: number }
Groceries.STORE_PROPS = {
	["the bandstand"] = {
		{ asset = "EventBanquetTable", x = 100.15, y = 2.6, z = -634, facing = 90 },
		{ asset = "EventBanquetTable", x = 119.85, y = 2.6, z = -634, facing = 270 },
	},
	-- (nothing to set out, but one job's at a time: two parties' trays never share a table)
	["the club pavilion"] = {},
	["Star Laundry's counter"] = {
		{ asset = "LaundryGarmentRail", x = -267, y = 0.8, z = -505, facing = 90 },
	},
} :: { [string]: { StoreProp } }
-- A box put away, in the delivery's time target (its tip): set down at the step's pace
Groceries.PUT_AWAY_SECONDS = 3

return Groceries
