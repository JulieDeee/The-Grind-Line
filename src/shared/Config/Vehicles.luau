--!strict
-- Vehicles (Milestone 6, docs/gameplay/MILESTONE_6_PLAN.md). One entry per vehicle a player can
-- own. Buying and owning go through the item catalog (Config/Items, slot "Transport"), so a
-- vehicle's price, level and saved ownership live there; this list says how it moves.
--
-- Built for every kind the roadmap names: bicycles now; motorcycles, cars, pickups, luxury and
-- commercial vehicles later, each one more entry here (with its own model, speed and limit).
--   * mount "Carried": the vehicle is fixed to the rider and the character moves it (the bicycle;
--     later a scooter or a motorcycle). The server sets the speed (MovementService's vehicle
--     layer), so it works the same on every device.
--   * mount "Seated": a driven body with seats (cars, pickups). Not built yet: it needs its own
--     driving model, decided when the first car comes.
-- Only the Cruiser Bicycle exists now. No fuel, upkeep, damage or customization (not yet).

local Vehicles = {}

export type Kind = "Bicycle" | "Motorcycle" | "Car" | "Pickup" | "Luxury" | "Commercial"

-- How the Garage names each kind.
Vehicles.KIND_NAME = {
	Bicycle = "Bicycle",
	Motorcycle = "Motorcycle",
	Car = "Car",
	Pickup = "Pickup Truck",
	Luxury = "Luxury",
	Commercial = "Commercial",
} :: { [Kind]: string }
export type Mount = "Carried" | "Seated"

export type Vehicle = {
	id: string, -- the same as its Config/Items id
	kind: Kind,
	mount: Mount,
	speed: number, -- studs/s while riding: the same as the item's `benefits.travelSpeed`
	limit: number, -- the anti-cheat's top speed while riding it: speed + MARGIN
	prop: string, -- its body (src/kit/Scene asset; Phase 6.2 may change the model)
	footprint: { x: number, y: number, z: number }, -- clear space it needs to park (studs: x across,
	-- y up, z along)
	canJump: boolean,
	-- How riding looks and sounds (Phase 6.2, VehicleController on each player's screen):
	seatRaise: number, -- studs the rider's hip height goes up while riding (the riding pose sits low)
	leanDegrees: number, -- the most the rider and bike tilt into a turn (own screen only)
	animations: {
		ride: string, -- moving: pedaling (its pace follows the speed)
		stop: string, -- stopped: one foot down
		paceAt: number, -- the riding speed (studs/s) at which `ride` plays at its own pace
	},
	sounds: {
		roll: string, -- tyres and chain while moving (louder with speed)
		freewheel: string, -- a soft tick when slowing to a stop
	},
}

-- Walking's limit (Events.MAX_SPEED and Groceries.MAX_SPEED): above the top Fitness speed (21).
Vehicles.WALK_LIMIT = 24
-- A vehicle's limit is its speed plus this (walking has the same margin over 21, rounded up).
Vehicles.MARGIN = 4

-- Getting a vehicle out, and parking it: somewhere outdoors, on level ground that isn't a road,
-- clear of doors and of anyone's work area, beside the player.
Vehicles.PARK = {
	nearest = 4, -- studs from the player: the closest a parking spot is tried
	farthest = 12, -- and the farthest
	doorClearance = 9, -- studs from any door's middle
	workClearance = 2, -- studs outside a job's work area
	minUpright = 0.9, -- the ground's normal's Y (about 25 degrees of slope at most)
	headroom = 40, -- studs of open sky above it (indoors has a ceiling)
	reach = 10, -- studs: how close the player must be to get on a parked vehicle
}

-- Jobs done on foot from accepting the call to the end, so no riding at all (your call, Milestone 6):
-- deliveries (every job whose first step is a Delivery route), dog walks and mowing. Every other
-- job can be ridden to; the rider gets off when the work starts.
Vehicles.ON_FOOT = {
	DogWalking = "DogWalk",
	GroupDogWalk = "DogWalk",
	LawnMowing = "Mowing",
	GroundsMowing = "Mowing",
} :: { [string]: string }

Vehicles.LIST = {
	{
		id = "CruiserBicycle",
		kind = "Bicycle",
		mount = "Carried",
		speed = 26,
		limit = 26 + Vehicles.MARGIN,
		prop = "Bicycle", -- the Spoke & Pedal window bike
		footprint = { x = 2.4, y = 3.4, z = 6 }, -- the bike is about 2.1 x 3.4 x 5.5
		canJump = false,
		seatRaise = 1.3,
		leanDegrees = 8,
		-- Made with Studio's animation generator (2026-12-12), published to your inventory.
		animations = {
			ride = "rbxassetid://116140935715562", -- "sits on a bicycle seat and pedals"
			stop = "rbxassetid://137196385544691", -- "sits on a stopped bicycle, right foot down"
			paceAt = 20,
		},
		-- Pro Sound Effects (licensed by Roblox for every game).
		sounds = {
			roll = "rbxassetid://9113429966", -- "Bicycle Pedal 1"
			freewheel = "rbxassetid://9114454282", -- "Fishing Reel 4": soft clicks, like a freewheel
		},
	},
} :: { Vehicle }

Vehicles.byId = {} :: { [string]: Vehicle }
for _, v in Vehicles.LIST do
	assert(Vehicles.byId[v.id] == nil, `Vehicles: duplicate id {v.id}`)
	Vehicles.byId[v.id] = v
end

function Vehicles.get(id: unknown): Vehicle?
	return if type(id) == "string" then Vehicles.byId[id] else nil
end

return Vehicles
