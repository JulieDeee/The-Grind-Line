--!strict
-- (Levels 17 to 19: docs/gameplay/LANDSCAPING_AND_CAR_CARE_JOBS.md section 3) Where the cars stand that come
-- with a car care job: customers' cars round the city for Mr. Delgado's Auto Spa Contracts, and the
-- employees' cars in one business's car park (Employees' Cars). Hardly any cars are parked outside Motor
-- Row, so these jobs bring their own (server/Services/VisitingCars): other colors and other places each time,
-- and gone afterwards.
--
-- World measured every spot in Studio with the library's SUV, 2 studs clear all round and no leaves over it;
-- Transportation & Logistics checked the lanes (both 2026-12-28). Theirs to change, not ours: no accessible
-- space or its striped strip, no crossing, not within 9 of a door, no delivery stop, and cars on one side of
-- an aisle only.

local CarSpots = {}

export type Spot = {
	place: string, -- how the pin names it
	x: number,
	z: number,
	y: number, -- the ground
	front: number, -- the way the car's nose points: degrees from north (-Z) toward east (+X)
	-- What's kept free for the car while it stands there, and for one player at a time: the home, whose
	-- driveway gets washed and whose lawn gets mown, or the car park, with the ground its litter is picked up on.
	holds: { string },
	-- Ground a motor vehicle couldn't get out of once this car stands there: none may be on it as they come.
	shutsIn: { x0: number, x1: number, z0: number, z1: number }?,
}

local WILLOW = 0.22
local GROUND = 0.2
local function willow(number: number, x: number, z: number, front: number): Spot
	local home = `{number} Willow Crescent`
	return { place = home, x = x, z = z, y = WILLOW, front = front, holds = { home } }
end
local function stall(place: string, x: number, z: number, front: number, ground: string?): Spot
	return {
		place = place,
		x = x,
		z = z,
		y = GROUND,
		front = front,
		holds = { `{place}, cars`, ground } :: any,
	}
end
local RESIDENTS, OFFICES = "Residents' parking", "Fernway's car park"
local ACADEMY, SAWYER = "T&L Academy", "Sawyer Lumber"
local STAR, TRAVEL = "Star Laundry", "Travel Center"
local ACADEMY_GROUND, SAWYER_GROUND = "T&L Academy west stalls", "Sawyer Lumber car park"
local STAR_GROUND = "Star Laundry east lot"
local RESIDENTS_GROUND = "Linden Court Apartments parking" -- (Level 15) a whole property's stop is its litter

CarSpots.SPOTS = {
	-- Willow Crescent's driveways. Number 1's only at the far end, beside the house: 2's pine reaches over the rest.
	Willow1 = willow(1, -542.15, -1115, 270),
	Willow2 = willow(2, -523.9, -1173, 270),
	Willow3 = willow(3, -521.65, -1185, 270),
	Willow4 = willow(4, -491.65, -1238.02, 300),
	Willow5 = willow(5, -397, -1283.9, 0),
	Willow6 = willow(6, -363, -1282.4, 0),
	Willow7 = willow(7, -265.49, -1241.97, 38),
	Willow8 = willow(8, -237.6, -1192, 90),
	Willow9 = willow(9, -236.1, -1127, 90),
	-- The residents' parking, west to east. Not the north row's two either side of the way in.
	North1 = stall(RESIDENTS, -286.5, -1009.5, 0, RESIDENTS_GROUND),
	North4 = stall(RESIDENTS, -223.5, -1009.5, 0, RESIDENTS_GROUND),
	South1 = stall(RESIDENTS, -288.5, -977.5, 180, RESIDENTS_GROUND),
	South2 = stall(RESIDENTS, -270.5, -977.5, 180, RESIDENTS_GROUND),
	South3 = stall(RESIDENTS, -247.5, -977.5, 180, RESIDENTS_GROUND),
	South4 = stall(RESIDENTS, -229.5, -977.5, 180, RESIDENTS_GROUND),
	-- The office park: the row along the offices' back walk, by the stall's number.
	Office2 = stall(OFFICES, 436.5, -872.9, 180),
	Office4 = stall(OFFICES, 454.5, -872.9, 180),
	Office6 = stall(OFFICES, 472.5, -872.9, 180),
	Office10 = stall(OFFICES, 508.5, -872.9, 180),
	Office12 = stall(OFFICES, 526.5, -872.9, 180),
	-- The Academy: the west row, then the east.
	Academy1 = stall(ACADEMY, -631.1, -838.5, 270, ACADEMY_GROUND),
	Academy2 = stall(ACADEMY, -631.1, -820.5, 270, ACADEMY_GROUND),
	Academy3 = stall(ACADEMY, -631.1, -802.5, 270, ACADEMY_GROUND),
	Academy4 = stall(ACADEMY, -608.2, -853.5, 90),
	Academy5 = stall(ACADEMY, -608.2, -804.5, 90),
	-- Sawyer's north row: not the two spaces beside the Loop.
	Sawyer1 = stall(SAWYER, -556.5, -832.1, 0, SAWYER_GROUND),
	Sawyer2 = stall(SAWYER, -538.5, -832.1, 0, SAWYER_GROUND),
	-- Star Laundry's east lot, by the stall's number from the south.
	Star2 = stall(STAR, -224.1, -469.5, 270, STAR_GROUND),
	Star4 = stall(STAR, -224.1, -487.5, 270, STAR_GROUND),
	Star6 = stall(STAR, -224.1, -505.5, 270, STAR_GROUND),
	Star8 = stall(STAR, -224.1, -523.5, 270, STAR_GROUND),
	-- The Travel Center: one each side of the accessible space.
	Travel1 = stall(TRAVEL, 520.38, -587.7, 0),
	Travel2 = stall(TRAVEL, 551.88, -587.7, 0),
} :: { [string]: Spot }

-- (Transportation & Logistics, 2026-12-28) Cars stand on one side of an aisle only, but for the Academy's five: the
-- lot's south end is a dead end, so nobody has to pass between the last two. It has to be empty when they come. And
-- they're never there with the car park's painting job, which closes the north end's west side (one ground, one lock).
CarSpots.SPOTS.Academy5.shutsIn = { x0 = -641, x1 = -598, z0 = -801, z1 = -790 }

-- The rounds each job takes in turn, each a list of spots in the order they're washed (from its other end if the
-- player's nearer that). A contract's: at most four places, so it fits its time by bicycle: about 25 s a car,
-- and the way between them at a bicycle's pace, getting on and off as well. Every other one is at the other end of
-- the city, so the next is never like the last, and a second player's contract has room beside any of them.
CarSpots.ROUNDS = {
	AutoSpaContractFive = {
		{ "Travel2", "Office6", "South1", "South3", "South4" },
		{ "Willow5", "Sawyer1", "Sawyer2", "Star4", "Star8" },
		{ "South3", "Office10", "Office12", "Travel1", "Travel2" },
		{ "Willow6", "Willow7", "Willow8", "Academy1", "Academy3" },
	},
	AutoSpaContractSix = {
		{ "Star2", "Star4", "Sawyer1", "Sawyer2", "Willow2", "Willow4" },
		{ "South2", "Office6", "Office10", "Office12", "Travel1", "Travel2" },
		{ "Star2", "Star6", "Sawyer1", "Sawyer2", "Willow1", "Willow3" },
		{ "Office6", "Office10", "Office12", "Willow9", "North1", "North4" },
	},
	AutoSpaContractSeven = {
		{ "Travel1", "Travel2", "Office2", "Office4", "South1", "South4", "Willow9" },
		{ "Star4", "Academy1", "Sawyer1", "Sawyer2", "Willow3", "Willow4", "Willow5" },
		{ "South1", "South3", "South4", "Willow9", "Office6", "Office10", "Travel2" },
		{ "Star2", "Star6", "Star8", "Willow4", "Academy2", "Sawyer1", "Sawyer2" },
	},
} :: { [string]: { { string } } }

-- Employees' Cars: the caller's own five, by address. (Not Star Laundry's: its lot has room to walk round four, since
-- a maple hangs over the last stall. World and Executive Development, 2026-12-28.)
CarSpots.EMPLOYEES = {
	["Fernway Property Care"] = { "Office2", "Office4", "Office6", "Office10", "Office12" },
	["T&L Academy"] = { "Academy1", "Academy2", "Academy3", "Academy4", "Academy5" },
} :: { [string]: { string } }

-- A job's rounds at an address.
function CarSpots.roundsFor(jobId: string, address: string): { { string } }
	return CarSpots.ROUNDS[jobId] or { CarSpots.EMPLOYEES[address] }
end

-- Everything a round holds, each once.
function CarSpots.holdsOf(round: { string }): { string }
	local out = {}
	for _, name in round do
		for _, hold in CarSpots.SPOTS[name].holds do
			if not table.find(out, hold) then
				table.insert(out, hold)
			end
		end
	end
	return out
end

-- The round from the end that's nearer to where the player is.
function CarSpots.fromNearer(round: { string }, x: number, z: number): { string }
	local function away(name: string): number
		local spot = CarSpots.SPOTS[name]
		return (spot.x - x) ^ 2 + (spot.z - z) ^ 2
	end
	if away(round[1]) <= away(round[#round]) then
		return round
	end
	local out = {}
	for i = #round, 1, -1 do
		table.insert(out, round[i])
	end
	return out
end

return CarSpots
