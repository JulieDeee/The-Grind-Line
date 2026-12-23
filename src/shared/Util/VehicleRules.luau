--!strict
-- The vehicle rules (Milestone 6.1), decided in one place so the server and the Lune tests agree.
-- Pure Luau: no Roblox APIs, no requires. The server (VehicleService) gathers the facts about a
-- player and a spot; these say yes or no, and why.

local VehicleRules = {}

export type Reason =
	"NotOwned"
	| "Level"
	| "NotLoaded"
	| "Dead"
	| "Delivery" -- a delivery is walked: the whole trip is the job (and its timing check)
	| "DogWalk" -- dog walks are walked, there and back
	| "Mowing" -- the mower is pushed there
	| "Working" -- no job's work is done riding (dog walks, mowing, everything)
	| "Event" -- the Running Club is on foot
	| "Indoors"
	| "TooFar"
	| "NoSpot"
	| "Seated" -- (Q-T6, 2026-12-19) in a car or any seat: the bike never rides along with a vehicle

-- What the server knows about the player when they ask to ride (or while they ride).
export type Situation = {
	loaded: boolean,
	owns: boolean,
	level: number,
	unlockLevel: number,
	alive: boolean,
	-- the player's job, if any: its phase ("Travel" on the way, "Working" there) and, for the jobs
	-- done on foot from start to end, which kind (Config/Vehicles.ON_FOOT)
	-- `rides`: a delivery route (Milestone 7A), ridden all the way: on the bike at every phase
	job: { phase: string, onFoot: string?, rides: boolean? }?,
	onEvent: boolean, -- signed in to a community event (gathered or running)
	seated: boolean?, -- (Q-T6) sitting in a seat: a motor vehicle's, or any other
}

-- Can the player be on their vehicle now? The order says which reason is given first.
function VehicleRules.canRide(s: Situation): (boolean, Reason?)
	if not s.loaded then
		return false, "NotLoaded"
	elseif not s.owns then
		return false, "NotOwned"
	elseif s.level < s.unlockLevel then
		return false, "Level"
	elseif not s.alive then
		return false, "Dead"
	elseif s.seated then
		return false, "Seated"
	elseif s.onEvent then
		return false, "Event"
	elseif s.job and s.job.onFoot then
		return false, s.job.onFoot :: Reason
	elseif s.job and s.job.phase ~= "Travel" and not s.job.rides then
		return false, "Working"
	end
	return true, nil
end

-- The top speed the anti-cheat allows for the movement mode the server has put the player in:
-- walking's, or the vehicle's own (never one raised for everyone).
function VehicleRules.limitFor(vehicleLimit: number?, walkLimit: number): number
	return if vehicleLimit then vehicleLimit else walkLimit
end

-- What the server found at a place to park (or get a vehicle out).
export type Spot = {
	ground: boolean, -- something solid below
	upright: number, -- the ground's normal's Y
	road: boolean, -- asphalt (traffic drives there)
	roofed: boolean, -- a ceiling or roof above
	doorDistance: number, -- to the nearest door's middle
	inWorkArea: boolean, -- inside (or right by) a job's work area
	blocked: boolean, -- something solid where it would stand
	-- (Q-T6, 2026-12-19: a bike was seen floating where a pickup had been)
	step: number?, -- how far the ground there is above (+) or below (-) the rider's feet
	byVehicle: boolean?, -- within a small gap of a motor vehicle's solid parts (a step check alone
	-- would still let a bike be left touching one)
}

export type SpotReason =
	"NoGround"
	| "Slope"
	| "Road"
	| "Indoors"
	| "Doorway"
	| "WorkArea"
	| "Blocked"
	| "Step"
	| "Vehicle"

-- `maxStep`: the most the ground may be above or below the rider's feet, so a bike is never left
-- on a roof, a wall, a vehicle or an invisible box, in the air
export type ParkRules = { doorClearance: number, minUpright: number, maxStep: number? }

-- Is this a safe place to leave a vehicle: outdoors, level, off the road, clear of doors, work
-- areas and anything solid?
function VehicleRules.spotOk(spot: Spot, rules: ParkRules): (boolean, SpotReason?)
	if not spot.ground then
		return false, "NoGround"
	elseif spot.byVehicle then
		return false, "Vehicle"
	elseif spot.step and rules.maxStep and math.abs(spot.step) > rules.maxStep then
		return false, "Step"
	elseif spot.upright < rules.minUpright then
		return false, "Slope"
	elseif spot.roofed then
		return false, "Indoors"
	elseif spot.road then
		return false, "Road"
	elseif spot.doorDistance < rules.doorClearance then
		return false, "Doorway"
	elseif spot.inWorkArea then
		return false, "WorkArea"
	elseif spot.blocked then
		return false, "Blocked"
	end
	return true, nil
end

-- The places tried around a player, nearest first: rings at `nearest` to `farthest` studs, every
-- 30 degrees, starting at their right side (so a vehicle doesn't land in front of them).
function VehicleRules.ring(nearest: number, farthest: number): { { x: number, z: number } }
	local out = {}
	local step = math.max(1, (farthest - nearest) / 3)
	local r = nearest
	while r <= farthest + 1e-6 do
		for k = 0, 11 do
			local a = math.rad(k * 30)
			-- right (+x in the player's own frame) first, then behind, then the left, then ahead
			table.insert(out, { x = r * math.cos(a), z = r * math.sin(a) })
		end
		r += step
	end
	return out
end

local MESSAGES: { [string]: string } = {
	NotLoaded = "Your save is still loading",
	NotOwned = "You don't own that vehicle",
	Level = "Vehicles unlock at Level 5",
	Dead = "Not right now",
	Delivery = "Deliveries are on foot",
	DogWalk = "Dog walks are on foot",
	Mowing = "Mowing jobs are on foot",
	Working = "Not while you're working",
	Event = "The run is on foot",
	Indoors = "Step outside to get your bike",
	TooFar = "Walk over to your bike to get on",
	Loaded = "Deliver your packages first",
	NoSpot = "No room here: try a more open spot",
	Seated = "Get out of the vehicle first",
	WorkArea = "Workers present: get on outside the work area",
}

function VehicleRules.message(reason: string?): string
	return reason and MESSAGES[reason] or "Not right now"
end

return VehicleRules
