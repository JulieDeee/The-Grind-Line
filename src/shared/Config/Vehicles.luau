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
--   * mount "Seated": a driven body with seats (cars, pickups, vans). Not built yet. (Milestone 11.5)
--     It's a server-run body: under Server Authority the server moves it from the driver's inputs
--     (the client only predicts), so its speed is its own config and nothing to trust; under the
--     fallback checks, MovementService.setVehicleSpeed(speed, limit) gives the driver the vehicle's
--     limit, checked on the vehicle's root part instead of the character.
--   * class (Milestone 11.5): "Personal" (anyone's own transport) or "Commercial" (vans and trucks
--     for Westbridge's commercial work; who may own one, and as whose asset, is Config/Economy's).
--   * seats: the driver plus passengers. Cargo isn't here: it's Config/Cargo (BUILT_IN for a trunk
--     or a van's load space, VEHICLE_SLOTS for fitted accessories), so CargoService already works
--     for any vehicle.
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
export type Class = "Personal" | "Commercial"

-- (playtest 2026-12-13) How a rider sits on a "Carried" vehicle: points in its main part's own space
-- at its full size (footprint.y tall), in studs, forward -Z, up +Y, x to the rider's right (the left
-- side is mirrored). VehicleService fits the body to its rider's legs and places the rider's hips,
-- hands and feet with IKControls (Roblox's way to pose a character under Server Authority).
export type Rider = {
	saddle: { number }, -- the top of the saddle, where the hips sit
	grip: { number }, -- the right handlebar grip
	crank: { number }, -- the middle of the cranks (the pedals turn around it)
	crankRadius: number,
	pedalX: number, -- how far out each pedal is
	ground: number, -- where the wheels touch the ground (y)
	leanDegrees: number, -- the rider's body leans forward this much over the bars
}

export type Vehicle = {
	id: string, -- the same as its Config/Items id
	kind: Kind,
	mount: Mount,
	class: Class, -- (11.5) personal transport, or a commercial vehicle for Westbridge work
	seats: number, -- (11.5) the rider or driver plus passengers (a bicycle: 1)
	speed: number, -- studs/s while riding: the same as the item's `benefits.travelSpeed`
	limit: number, -- the anti-cheat's top speed while riding it: speed + MARGIN
	prop: string, -- its body (src/kit/Scene asset; Phase 6.2 may change the model)
	footprint: { x: number, y: number, z: number }, -- clear space it needs to park (studs: x across,
	-- y up, z along)
	canJump: boolean,
	-- How riding looks and sounds (Phase 6.2, VehicleController on each player's screen):
	seatRaise: number, -- studs the rider's hip height goes up while riding, for a rider without
	-- R15 legs (an R15 rider sits on `rider.saddle` instead)
	leanDegrees: number, -- the most the rider and bike tilt into a turn (own screen only)
	rider: Rider?, -- where the rider sits and holds on (see Rider)
	-- (Phase 6.2) Generated riding animations. Not played since the playtest of 2026-12-13: under
	-- Server Authority animations a client plays on its own reach no one else, and the rider's
	-- pose now comes from IKControls every screen sees.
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

-- Jobs whose work is done on foot, with the reason the rider is given: dog walks and mowing. Since
-- the playtest of 2026-12-13 (your call) every job can be ridden to; the rider is taken off the bike
-- when the work starts and can ride again afterwards. (Deliveries, single or route, are ridden all
-- the way since 2026-12-14, your call; the bag is handed over on foot.)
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
		class = "Personal",
		seats = 1,
		speed = 26,
		limit = 26 + Vehicles.MARGIN,
		prop = "Bicycle", -- the Spoke & Pedal window bike
		footprint = { x = 2.4, y = 3.4, z = 6 }, -- the bike is about 2.1 x 3.4 x 5.5
		canJump = false,
		seatRaise = 1.3,
		leanDegrees = 8,
		-- Measured on the bike's mesh (2026-12-13).
		rider = {
			saddle = { 0, 1.44, 0.9 },
			grip = { 0.85, 1.5, -0.85 },
			crank = { 0, -0.8, 0.2 },
			crankRadius = 0.55,
			pedalX = 0.6,
			ground = -1.7,
			leanDegrees = 25,
		},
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

-- (playtest 2026-12-13) The saddle is as far above the lowest pedal as this share of the rider's
-- legs (the knee nearly straight at the bottom of the turn, as on a real bike), and a body is never
-- made smaller or bigger than this.
Vehicles.FIT = { legReach = 1, min = 0.55, max = 1 }

-- How much of its full size a vehicle is made for a rider with legs this long (studs from hip to
-- ground standing: the R15 humanoid's own HipHeight). The full-size bicycle fits legs of about 3;
-- a standard avatar's are 2.
function Vehicles.fitScale(v: Vehicle, legLength: number): number
	local r = v.rider
	if not r or type(legLength) ~= "number" or legLength <= 0 then
		return 1
	end
	local drop = r.saddle[2] - (r.crank[2] - r.crankRadius) -- saddle to the lowest pedal
	return math.clamp(Vehicles.FIT.legReach * legLength / drop, Vehicles.FIT.min, Vehicles.FIT.max)
end

-- (Milestone 11.5) Is a vehicle entry complete and consistent? A new car, pickup or van must pass
-- this (the Lune tests run it on every entry), so movement validation never meets a vehicle without
-- a limit. Returns false and the first problem found.
function Vehicles.check(v: Vehicle): (boolean, string?)
	if type(v.id) ~= "string" or v.id == "" then
		return false, "id"
	elseif Vehicles.KIND_NAME[v.kind] == nil then
		return false, "kind"
	elseif v.mount ~= "Carried" and v.mount ~= "Seated" then
		return false, "mount"
	elseif v.class ~= "Personal" and v.class ~= "Commercial" then
		return false, "class"
	elseif type(v.seats) ~= "number" or v.seats < 1 or v.seats % 1 ~= 0 then
		return false, "seats"
	elseif type(v.speed) ~= "number" or v.speed <= 0 then
		return false, "speed"
	elseif v.limit ~= v.speed + Vehicles.MARGIN then
		return false, "limit" -- every limit is its speed plus the same margin
	end
	return true, nil
end

return Vehicles
