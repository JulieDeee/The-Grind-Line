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
	-- (the Road Bike, 2026-12-25) for a bike whose cranks and wheels are parts of their own and turn
	-- (VehicleController): the pedals go round the way a bike's do, down at the front
	forward: boolean?,
	-- its body leans before its hands are placed, so they land on the bars (the Cruiser's lean comes
	-- after, and carries them a little off its grips)
	leanFirst: boolean?,
	crankTurn: number?, -- radians the cranks turn for each stud ridden, full size (nil: the Cruiser's)
	wheelRadius: number?, -- studs, full size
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
	-- (2026-12-25) The paints it comes in (Vehicles.PAINTS), the first one the shop's own. nil: its
	-- body has one look.
	paints: { string }?,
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
-- (Julie, 2026-12-25) the Road Bike's speed: this one number (and the item's `travelSpeed`)
local ROAD_BIKE_SPEED = 29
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
	-- (Q-T6, 2026-12-19) studs the ground may be above or below the rider's feet: a curb or a step,
	-- never a roof, a vehicle or an invisible box (a bike was seen floating where a pickup had been)
	maxStep = 2,
	vehicleGap = 0.5, -- studs kept clear of any motor vehicle's box
}

-- Jobs whose work is done on foot, with the reason the rider is given: dog walks and mowing. Since
-- the playtest of 2026-12-13 (your call) every job can be ridden to; the rider is taken off the bike
-- when the work starts and can ride again afterwards. (Deliveries, single or route, are ridden all
-- the way since 2026-12-14, your call; the bag is handed over on foot.)
Vehicles.ON_FOOT = {
	DogWalking = "DogWalk",
	GroupDogWalk = "DogWalk",
	FourDogWalk = "DogWalk",
	LakeDogWalk = "DogWalk",
	NeighborhoodDogWalk = "DogWalk",
	BigNeighborhoodWalk = "DogWalk",
	LawnMowing = "Mowing",
	GroundsMowing = "Mowing",
	-- (Level 15) front yards, several at a time (Config/Properties)
	WillowYardsOneToThree = "Mowing",
	WillowYardsFourToSix = "Mowing",
	WillowYardsSevenToNine = "Mowing",
	OakLaneYards = "Mowing",
	BirchCourtYards = "Mowing",
	CenterFieldNorth = "Mowing", -- (Level 16) the field
	CenterFieldMiddle = "Mowing",
	CenterFieldSouth = "Mowing",
	LindenCourtyard = "Mowing", -- and Linden Court's two lawns
	TownhomeLawn = "Mowing",
} :: { [string]: string }

-- (2026-12-25) The vehicle library's seven paints (VehicleKit's VK.PAINT, the same numbers), red,
-- green, blue from 0 to 1.
Vehicles.PAINTS = {
	White = { 1, 1, 1 },
	Silver = { 0.8, 0.82, 0.85 },
	Charcoal = { 0.3, 0.31, 0.33 },
	Red = { 0.72, 0.1, 0.09 },
	Burgundy = { 0.48, 0.08, 0.13 },
	Blue = { 0.16, 0.3, 0.62 },
	Green = { 0.12, 0.38, 0.22 },
} :: { [string]: { number } }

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
	-- The Road Bike (Julie, 2026-12-25: "B, the club bike", "lets do the speed at 29"): $2,000 from
	-- Level 13. Hidden (Config/Items) until she approves pictures of the real model. Its body is
	-- made by tools/vehicle-assets/road-bike and VehicleKit's VK.roadBike.
	{
		id = "RoadBike",
		kind = "Bicycle",
		mount = "Carried",
		class = "Personal",
		seats = 1,
		speed = ROAD_BIKE_SPEED,
		limit = ROAD_BIKE_SPEED + Vehicles.MARGIN,
		prop = "RoadBike",
		-- (y is the model's own height, so its measurements below are at full size)
		footprint = { x = 2.2, y = 3.25, z = 6 }, -- the bike is 1.5 x 3.25 x 5.5
		canJump = false,
		seatRaise = 1.3,
		leanDegrees = 8,
		-- From the frame's own middle, as make.ps1 prints it (0, 1.9124, -0.0933).
		rider = {
			saddle = { 0, 1.3, 1.06 },
			grip = { 0.7, 1.22, -1.36 }, -- on the brake hoods
			crank = { 0, -0.9624, 0.3433 },
			crankRadius = 0.52,
			pedalX = 0.45,
			ground = -1.9124,
			leanDegrees = 40,
			leanFirst = true,
			forward = true,
			crankTurn = 0.22,
			wheelRadius = 1.15,
		},
		paints = { "Blue", "Red", "Green", "Burgundy", "Charcoal", "Silver", "White" },
		animations = {
			ride = "rbxassetid://116140935715562",
			stop = "rbxassetid://137196385544691",
			paceAt = 20,
		},
		sounds = {
			roll = "rbxassetid://9113429966",
			freewheel = "rbxassetid://9114454282",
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

-- Driven vehicles (Vehicle Gameplay M0, docs/gameplay/VEHICLE_GAMEPLAY_PLAN.md): the "Seated" path,
-- one entry per library model that can be driven. Kept apart from LIST, which is what players own
-- (the Garage and the item catalog): nothing here can be bought or saved. Until a vehicle is
-- approved for players, only testers drive it (DriveTestService). Every figure is in the model's own
-- frame (its pivot: forward -Z, x to the right, y up from the ground) and in studs.
export type Lamp = {
	kind: "Head" | "Tail" | "Brake" | "Reverse" | "Signal",
	x: number, -- the lamp on the vehicle's left (x < 0, or 0 for a middle lamp)
	y: number,
	z: number,
	w: number,
	h: number,
	yaw: number, -- degrees, to sit flat on a corner that curves back (mirrored on the right)
	mirror: boolean, -- also the same lamp on the right
}
export type DriveSeat = { x: number, y: number, z: number } -- where the hips sit; the first is the driver's
export type Driven = {
	id: string, -- the library model's name (ServerStorage.GrindLineAssets)
	name: string, -- what testers see
	kind: Kind,
	class: Class,
	-- how it drives: every figure on its own, so each vehicle has its own character (what each one
	-- means: Util/Chassis, the Handling type)
	handling: {
		wheelbase: number,
		turnRadius: number,
		topSpeed: number,
		reverseSpeed: number,
		accelTime: number,
		launch: number,
		throttleRamp: number,
		brakeDecel: number,
		brakeRamp: number,
		coastDecel: number,
		steerTime: number,
		touchSteerTime: number,
		returnTime: number,
		steerCurve: number,
		cornerGrip: number,
		reverseHold: number,
	},
	limit: number, -- the server's top speed for it: topSpeed + DRIVE_MARGIN
	wheels: {
		radius: number,
		front: number, -- the front axle's z
		rear: number, -- the rear axle's z
		track: number, -- across between the tyres' middles
		travel: number, -- how far each wheel can rise or drop from where it rests
	},
	length: number,
	sides: number, -- the body's half-width: doors, getting in and out
	seats: { DriveSeat },
	camera: { distance: number, height: number },
	lamps: { Lamp },
	sounds: { engine: string, horn: string, reverseBeep: string? },
}

-- A driven vehicle's limit is its top speed plus this: more than walking's, since a driver's
-- device moves the vehicle and a phone's position comes in bursts. To be tuned from phone logs.
Vehicles.DRIVE_MARGIN = 12

local ENGINE = "rbxassetid://6417198859" -- Maplewood traffic's engine (Config/Traffic)
local HORN = "rbxassetid://127513531122725" -- "Car Horn" (Creator Store; provisional, for testing)

Vehicles.DRIVEN = {
	-- The standard work pickup (VEHICLE_LIBRARY.md section 14), the benchmark for M1. Seats and
	-- lamps are proposals for your approval (pictures), measured on its body's mesh 2026-12-18.
	WorkPickup = {
		id = "WorkPickup",
		name = "Work pickup",
		kind = "Pickup",
		class = "Commercial",
		-- Retuned 2026-12-18 after your phone test ("easy to lose control"): slower, a gentler start,
		-- steering that eases off progressively at speed, a finer middle on the slider. Its steering
		-- was then loosened the same day after your second test ("the turning radius is really bad").
		-- APPROVED 2026-12-18 as the standard work pickup, after your phone test of Grind Line Test
		-- version 70. Don't change these without your approval (tests/run.luau locks them).
		handling = {
			wheelbase = 13.44,
			turnRadius = 25.3,
			topSpeed = 50, -- about 34 mph (was 60); Maplewood's traffic cruises at 26
			reverseSpeed = 12, -- about 8 mph (was 15): for parking and backing onto docks
			accelTime = 5, -- 0 to 50 in about 5 s, as before
			launch = 1.1, -- a gentler start (was 1.2 for every vehicle), not a sluggish one
			throttleRamp = 0.3,
			brakeDecel = 26, -- firm but not a jolt (was 32); from 50 it stops in about 43 studs
			brakeRamp = 0.15,
			coastDecel = 5,
			steerTime = 0.45,
			touchSteerTime = 0.6, -- (was 0.45 × 1.3 in the controller)
			returnTime = 0.35,
			steerCurve = 1.3, -- halfway along the slider steers 38% (was 1.7: 28%, too little)
			cornerGrip = 30, -- full lock up to about 20 studs/s, for town corners (was 20: about 15);
			-- at 50 a full turn needs about an 83-stud circle (first tune 54, then 125)
			reverseHold = 0.35,
		},
		limit = 50 + Vehicles.DRIVE_MARGIN,
		wheels = { radius = 1.45, front = -6.82, rear = 6.62, track = 5.84, travel = 0.7 },
		length = 21,
		sides = 3.4,
		-- a crew cab: the driver, a front passenger and three in the back. Both rows sit under the
		-- flat roof (6.75 high from the windscreen top at z -3.2 to the back wall at z 4); a default
		-- avatar's head reaches 3.75 above its seat, so the seats are low enough to keep it inside. An
		-- avatar is about 4 wide across the arms and the cab about 5.6 inside, so the outer seats keep
		-- arms inside the doors (the windows are painted, and lean in) and neighbours' arms overlap
		-- within the cab, out of sight.
		seats = {
			{ x = -0.7, y = 2.7, z = -1.5 },
			{ x = 0.7, y = 2.7, z = -1.5 },
			{ x = -0.6, y = 2.7, z = 2.3 },
			{ x = 0, y = 2.7, z = 2.3 },
			{ x = 0.6, y = 2.7, z = 2.3 },
		},
		camera = { distance = 23, height = 7 },
		lamps = {
			{ kind = "Head", x = -2.64, y = 3.99, z = -9.63, w = 0.66, h = 0.46, yaw = 15, mirror = true },
			{ kind = "Signal", x = -2.55, y = 3.47, z = -9.49, w = 0.5, h = 0.13, yaw = 30, mirror = true },
			{ kind = "Tail", x = -3.07, y = 4.25, z = 10.13, w = 0.48, h = 0.85, yaw = -45, mirror = true },
			{ kind = "Reverse", x = -3.07, y = 3.55, z = 10.13, w = 0.48, h = 0.42, yaw = -45, mirror = true },
			{ kind = "Brake", x = 0, y = 6.55, z = 3.34, w = 0.5, h = 0.12, yaw = 0, mirror = false },
		},
		sounds = { engine = ENGINE, horn = HORN },
	},
} :: { [string]: Driven }

function Vehicles.driven(id: unknown): Driven?
	return if type(id) == "string" then Vehicles.DRIVEN[id] else nil
end

local LAMP_KINDS = { Head = true, Tail = true, Brake = true, Reverse = true, Signal = true }

-- Is a driven entry complete and consistent? Returns false and the first problem found.
function Vehicles.checkDriven(d: Driven): (boolean, string?)
	local h = d.handling
	if type(d.id) ~= "string" or d.id == "" then
		return false, "id"
	elseif Vehicles.KIND_NAME[d.kind] == nil then
		return false, "kind"
	elseif d.class ~= "Personal" and d.class ~= "Commercial" then
		return false, "class"
	elseif type(h) ~= "table" then
		return false, "handling"
	end
	for _, key in {
		"wheelbase",
		"turnRadius",
		"topSpeed",
		"reverseSpeed",
		"accelTime",
		"launch",
		"throttleRamp",
		"brakeDecel",
		"brakeRamp",
		"coastDecel",
		"steerTime",
		"touchSteerTime",
		"returnTime",
		"steerCurve",
		"cornerGrip",
		"reverseHold",
	} do
		local v = (h :: any)[key]
		if type(v) ~= "number" or v <= 0 then
			return false, `handling.{key}`
		end
	end
	if h.turnRadius <= h.wheelbase then
		return false, "turnRadius" -- full lock would be past 90 degrees
	elseif h.reverseSpeed >= h.topSpeed then
		return false, "reverseSpeed"
	elseif h.launch < 1 or h.launch > 1.4 then
		return false, "handling.launch"
	elseif h.steerCurve < 1 or h.steerCurve > 3 then
		return false, "handling.steerCurve"
	elseif h.throttleRamp > 1 or h.brakeRamp > 0.5 then
		return false, "handling.ramps" -- longer would feel like lag
	elseif d.limit ~= h.topSpeed + Vehicles.DRIVE_MARGIN then
		return false, "limit"
	elseif math.abs((d.wheels.rear - d.wheels.front) - h.wheelbase) > 0.05 then
		return false, "wheels" -- the axles must be a wheelbase apart
	elseif type(d.seats) ~= "table" or #d.seats < 1 or d.seats[1].x >= 0 then
		return false, "seats" -- the driver sits on the left
	elseif d.camera.distance <= 0 or d.camera.height <= 0 then
		return false, "camera"
	elseif type(d.sounds.engine) ~= "string" or not d.sounds.engine:match("^rbxassetid://%d+$") then
		return false, "sounds"
	end
	for _, lamp in d.lamps do
		if not LAMP_KINDS[lamp.kind] or lamp.w <= 0 or lamp.h <= 0 then
			return false, "lamps"
		end
	end
	return true, nil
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
