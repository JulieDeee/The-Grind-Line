--!strict
-- Grocery delivery (Milestone 3): where orders are picked up and delivered, and how long a
-- delivery should take. Data and pure helpers only, so it can be tested with Lune. JobService
-- finds the counter and the front doors in the place.
--
-- The customer's order waits in bags on the Maple Market counter. The player picks it up there
-- (the job's site), carries the bags to the customer's front door and hands them over. Apartment
-- residents get theirs at the apartment building's front door (only 1A, the player's studio, has
-- an inside). Mr. Russo's orders are for his market's customers: a house in Maplewood.
--
-- The trip is timed from the pickup. Each drop-off's target time comes from the walk there
-- (measured by pathfinding when the server starts): on time earns the 20% tip, within 1.5 times
-- the target 10%, later just the pay. A delivery faster than the straight line at MAX_SPEED is
-- refused, so a bicycle (or anything faster later) only needs MAX_SPEED raised.

local Groceries = {}

-- The pickup: the Maple Market counter's purchase point (a path under Workspace).
Groceries.COUNTER = { "MainStreet", "Grocery", "Counter", "PurchasePoint" }

-- The apartment building's front door, for every apartment resident.
Groceries.APARTMENT_DOOR = { "Apartment", "Building", "FrontWall", "Door" }
Groceries.APARTMENT_NAME = "Maplewood Apartments"

-- Where Mr. Russo's orders go (his market's customers), by house address.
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

-- Studs a second: walking pace for the target time, and the fastest anyone can deliver.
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

return Groceries
