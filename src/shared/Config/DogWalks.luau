--!strict
-- Dog walking (Milestone 3): breeds, where dogs are picked up, and the walking routes. Data only;
-- pure Luau so it can be tested with Lune.
--
-- A walk has three parts (the three steps in Config/Jobs DogWalking):
--   1. `out`: the stops the walk must pass, in order.
--   2. `extras`: two optional stops (a lap of the park, say). One gives the 10% tip, both 20%.
--      The player can skip them and head home at any point.
--   3. `back`: the stops on the way home, then the dog's front door (the pickup).
-- The dog must come home: the job only pays at the door. While the leash is on, the player walks
-- at WALK_SPEED, a pace the dog's walk can keep up with.
--
-- Stops are ground positions (x, z) on the map: Main Street runs east-west along z = 0, Maple Ave
-- north-south along x = 0, north is -z. Heights come from the ground when the walk starts.
-- To add a route: list it in ROUTES and add its id to the pickups that use it. To add a breed:
-- put its rigged model in ReplicatedStorage.Dogs (see DogController) and list it in BREEDS.

local DogWalks = {}

-- Studs per second while walking a dog (players otherwise walk at 16).
DogWalks.WALK_SPEED = 10

-- The job's minimum time (Config/Jobs DogWalking minSeconds) must fit in the shortest walk home
-- without the extras, at WALK_SPEED, measured in straight lines (tested). Real paths are longer.
DogWalks.MIN_SECONDS = 45

export type Stop = { name: string, x: number, z: number }
export type Route = { name: string, out: { Stop }, extras: { Stop }, back: { Stop } }
export type Pickup = { x: number, z: number, routes: { string } }
export type Coat = { tint: { number } } -- multiplies the fur's colors (RGB 0-255)
export type Breed = {
	displayName: string,
	model: string, -- a Model in ReplicatedStorage.Dogs: one skinned MeshPart and its keyframes
	walkName: string, -- the KeyframeSequence of the walk loop
	idleName: string, -- the KeyframeSequence of standing still (breathing, tail wag)
	walkSpeed: number, -- studs per second the walk loop moves at, played at 1x
	stride: number, -- how much to stretch the leg swing at full walking pace (1 = as made)
	height: number, -- studs from the ground to the middle of the model at size 1
	collar: string, -- the bone the leash clips to
	coats: { [string]: Coat },
}

DogWalks.BREEDS = {
	GoldenRetriever = {
		displayName = "Golden Retriever",
		model = "GoldenRetriever",
		walkName = "GoldenRetriever_Animated_Walk_Loop",
		idleName = "GoldenRetriever_Animated_Idle_Breathing",
		walkSpeed = 3.1,
		stride = 1.3,
		height = 1.19,
		collar = "DEF-spine.009",
		coats = {
			Golden = { tint = { 255, 255, 255 } },
			Cream = { tint = { 255, 246, 214 } },
			Red = { tint = { 214, 150, 112 } },
		},
	},
	-- Same maker and rig as the retriever, with the same walk: one coat each (dark fur can't be tinted).
	BlackLabrador = {
		displayName = "Black Labrador",
		model = "BlackLabrador",
		walkName = "LabradorBlack_Animated_Walk_Loop",
		idleName = "LabradorBlack_Animated_Idle_Breathing",
		walkSpeed = 3.1,
		stride = 1.3,
		height = 1.17,
		collar = "DEF-spine.009",
		coats = {
			Black = { tint = { 255, 255, 255 } },
		},
	},
	BorderCollie = {
		displayName = "Border Collie",
		model = "BorderCollie",
		walkName = "BorderCollieMattie_Animated_Walk_Loop",
		idleName = "BorderCollieMattie_Animated_Idle_Breathing",
		walkSpeed = 3.1,
		stride = 1.3,
		height = 1.16,
		collar = "DEF-spine.009",
		coats = {
			BlackAndWhite = { tint = { 255, 255, 255 } },
		},
	},
} :: { [string]: Breed }

-- How a dog walks and idles, so a group of them doesn't move as one. Every dog still keeps up: it
-- never lags more than a few studs, however it's built.
export type Nature = {
	lead: number, -- studs ahead of (+) or behind (-) its usual place by the walker
	pace: number, -- how quickly it trots back to its place when it falls behind (1 = usual)
	stride: number, -- how big its steps are (1 = the walk as made)
	weave: number, -- studs it drifts side to side as it walks
	sniffEvery: number?, -- seconds between stops to sniff something (none: it doesn't)
	idleRate: number, -- how fast it breathes and wags standing still (1 = as made)
	lookAround: number, -- how far it turns to look about while standing (radians)
}

DogWalks.NATURES = {
	-- Out in front, quick little steps, fidgety when it has to wait.
	Eager = { lead = 1.3, pace = 1.2, stride = 0.92, weave = 0.15, idleRate = 1.4, lookAround = 0.45 },
	-- Weaves about and looks around at everything.
	Playful = { lead = 0.4, pace = 1.1, stride = 1, weave = 0.9, idleRate = 1.2, lookAround = 0.8 },
	-- An older dog: ambles a little behind with long, slow steps and breathes slowly when stopped.
	Calm = { lead = -0.9, pace = 0.9, stride = 1.1, weave = 0, idleRate = 0.7, lookAround = 0.15 },
	-- Stops now and then to sniff something, then trots to catch up.
	Sniffer = {
		lead = -0.2,
		pace = 1.15,
		stride = 1,
		weave = 0.3,
		sniffEvery = 6,
		idleRate = 1,
		lookAround = 0.35,
	},
} :: { [string]: Nature }

-- A dog with no nature given walks like this.
DogWalks.NATURES.Steady = { lead = 0, pace = 1, stride = 1, weave = 0, idleRate = 1, lookAround = 0.3 }

local stops: { [string]: Stop } = {
	MainStreet = { name = "Main Street", x = -110, z = -18 },
	MainWestEnd = { name = "West end of Main Street", x = -225, z = -18 },
	MapleCorner = { name = "Corner of Maple Ave", x = -18, z = -27 }, -- just past the street sign
	MapleNorth = { name = "Maple Ave", x = -18, z = -120 },
	MapleMid = { name = "Maple Ave", x = -18, z = -60 },
	Playground = { name = "The playground", x = -66, z = -95 },
	ParkEastPath = { name = "Park path", x = -112, z = -70 },
	Fountain = { name = "The fountain", x = -136, z = -108 },
	ParkGate = { name = "Park gate", x = -150, z = -26 },
	LoopTop = { name = "Park loop", x = -150, z = -52 },
	LoopWest = { name = "West side of the park loop", x = -179, z = -104 },
	LoopEast = { name = "East side of the park loop", x = -120, z = -108 },
	Gazebo = { name = "The gazebo", x = -150, z = -165 },
	BirchWest = { name = "Birch Ct", x = -200, z = 140 },
	WestGreen = { name = "The green", x = -215, z = 70 },
	MainWest = { name = "Main Street", x = -200, z = 20 },
	MainMaple = { name = "Corner of Maple Ave", x = -22, z = 20 },
	MapleSouth = { name = "Maple Ave", x = -18, z = 70 },
	BirchCorner = { name = "Corner of Birch Ct", x = -20, z = 138 },
}
DogWalks.STOPS = stops

DogWalks.ROUTES = {
	-- Up Maple Ave, past the playground, into the park to the fountain. Extras: around the far
	-- side of the park loop to the gazebo.
	ParkEast = {
		name = "Park loop from Maple Ave",
		out = { stops.MapleCorner, stops.MapleNorth, stops.Playground, stops.ParkEastPath, stops.Fountain },
		extras = { stops.LoopWest, stops.Gazebo },
		back = { stops.ParkGate },
	},
	-- West along Main Street, into the park from the far side, to the fountain. Extras: down to the
	-- gazebo and round the east side of the loop. Home by Maple Ave.
	ParkWest = {
		name = "Park loop from Main Street",
		out = { stops.MainStreet, stops.MainWestEnd, stops.LoopWest, stops.Fountain },
		extras = { stops.Gazebo, stops.LoopEast },
		back = { stops.ParkEastPath, stops.MapleMid },
	},
	-- Around Birch Ct and the west green to Main Street. Extras: across to the park.
	BirchLoop = {
		name = "Birch Ct and Main Street",
		out = { stops.BirchWest, stops.WestGreen, stops.MainWest, stops.MainMaple },
		extras = { stops.ParkGate, stops.LoopTop },
		back = { stops.MapleSouth, stops.BirchCorner },
	},
} :: { [string]: Route }

-- Where each customer's dog is picked up and brought back (by customer address): on the front
-- walk, or the sidewalk outside the apartment porch.
DogWalks.PICKUPS = {
	["Maplewood Apts 1B"] = { x = -70, z = -19, routes = { "ParkEast", "ParkWest" } },
	["Maplewood Apts 2A"] = { x = -70, z = -19, routes = { "ParkWest", "ParkEast" } },
	["12 Oak Ln"] = { x = -135.5, z = 55, routes = { "ParkEast", "ParkWest" } },
	["3 Birch Ct"] = { x = -135.5, z = 177, routes = { "BirchLoop" } },
} :: { [string]: Pickup }

-- The walk's three parts as stop lists, the last part ending at the pickup ("Home").
function DogWalks.legs(route: Route, pickup: Pickup): ({ Stop }, { Stop }, { Stop })
	local back = table.clone(route.back)
	table.insert(back, { name = "Home", x = pickup.x, z = pickup.z })
	return route.out, route.extras, back
end

local function distance(a: { x: number, z: number }, b: { x: number, z: number }): number
	return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
end

-- Straight-line length of a walk from the pickup and back, with or without the extras.
function DogWalks.length(route: Route, pickup: Pickup, withExtras: boolean): number
	local out, extras, back = DogWalks.legs(route, pickup)
	local path: { { x: number, z: number } } = { pickup }
	for _, list in { out, if withExtras then extras else {}, back } do
		for _, stop in list do
			table.insert(path, stop)
		end
	end
	local total = 0
	for i = 2, #path do
		total += distance(path[i - 1], path[i])
	end
	return total
end

-- Quality for the tip from the extra stops done: none = base pay, some = Excellent (10%),
-- all = Perfect (20%). Same tiers as Config/Quality.
function DogWalks.quality(extrasDone: number, extrasTotal: number): number
	if extrasTotal <= 0 or extrasDone >= extrasTotal then
		return 1
	elseif extrasDone > 0 then
		return 0.95
	end
	return 0.85
end

-- Group dog walks (Config/Jobs GroupDogWalk) --------------------------------------------------
-- A dog owner calls; the walk takes their dog and the nearest other dogs whose owners aren't busy
-- with another player. The walker picks the others up at their doors (nearest first), walks the
-- route with all of them, then takes each home in the opposite order, the caller's dog last.

-- The routes a group walk can take (the park loops: room for a pack).
DogWalks.GROUP_ROUTES = { "ParkEast", "ParkWest" }

export type PackDog = { name: string, address: string } -- a dog's name and where it lives
type PackSize = { level: number, dogs: number, pay: number, xp: number, estimatedSeconds: number }
type HasPack = { pay: number, xp: number, estimatedSeconds: number, pack: { PackSize }? }

-- The pack size for a player of this level: the biggest one their level has reached, if any.
function DogWalks.packFor(job: HasPack, level: number): PackSize?
	local best: PackSize? = nil
	for _, size in job.pack or {} do
		if level >= size.level and (not best or size.dogs > best.dogs) then
			best = size
		end
	end
	return best
end

-- Pay, XP and estimated seconds for a job: a group walk's by how many dogs, else the job's own.
function DogWalks.terms(job: HasPack, dogs: number?): (number, number, number)
	for _, size in job.pack or {} do
		if size.dogs == dogs then
			return size.pay, size.xp, size.estimatedSeconds
		end
	end
	return job.pay, job.xp, job.estimatedSeconds
end

-- Which addresses' dogs go on a walk called from `caller`: the caller first, then the nearest of
-- `others` (their pickups), `count` in all (fewer if there aren't enough).
function DogWalks.choosePack(caller: string, others: { string }, count: number): { string }
	local home = DogWalks.PICKUPS[caller]
	local out = { caller }
	if not home then
		return out
	end
	local left = {}
	for _, address in others do
		if address ~= caller and DogWalks.PICKUPS[address] then
			table.insert(left, address)
		end
	end
	table.sort(left, function(a, b)
		local pa, pb = DogWalks.PICKUPS[a], DogWalks.PICKUPS[b]
		local da = (pa.x - home.x) ^ 2 + (pa.z - home.z) ^ 2
		local db = (pb.x - home.x) ^ 2 + (pb.z - home.z) ^ 2
		return if da == db then a < b else da < db
	end)
	for i = 1, math.min(count - 1, #left) do
		table.insert(out, left[i])
	end
	return out
end

-- A group walk's four parts as stop lists: the other dogs' doors (nearest next each time, from the
-- caller's), the route out, its extras, then the route back and each dog's door in the opposite
-- order, the caller's last. Also, for each stop of the first and last parts, which dog (its index
-- in `pack`) is picked up or brought home there.
function DogWalks.groupLegs(
	route: Route,
	pack: { PackDog }
): ({ Stop }, { Stop }, { Stop }, { Stop }, { number }, { number })
	local collect, collectDogs = {}, {}
	local order = { 1 }
	local at = DogWalks.PICKUPS[pack[1].address]
	local left = {}
	for i = 2, #pack do
		table.insert(left, i)
	end
	while #left > 0 and at do
		local bestIndex, bestDistance = 1, math.huge
		for k, i in left do
			local p = DogWalks.PICKUPS[pack[i].address]
			local d = if p then (p.x - at.x) ^ 2 + (p.z - at.z) ^ 2 else math.huge
			if d < bestDistance then
				bestIndex, bestDistance = k, d
			end
		end
		local i = table.remove(left, bestIndex) :: number
		local p = DogWalks.PICKUPS[pack[i].address]
		if p then
			table.insert(collect, { name = `{pack[i].name} at {pack[i].address}`, x = p.x, z = p.z })
			table.insert(collectDogs, i)
			table.insert(order, i)
			at = p
		end
	end
	local back, backDogs = table.clone(route.back), {}
	for _ in route.back do
		table.insert(backDogs, 0) -- (no dog changes hands on the way)
	end
	for k = #order, 1, -1 do
		local i = order[k]
		local p = DogWalks.PICKUPS[pack[i].address]
		if p then
			table.insert(back, { name = `{pack[i].name}'s home`, x = p.x, z = p.z })
			table.insert(backDogs, i)
		end
	end
	return collect, route.out, route.extras, back, collectDogs, backDogs
end

-- Straight-line length of a whole group walk from the caller's door, with or without the extras.
function DogWalks.groupLength(route: Route, pack: { PackDog }, withExtras: boolean): number
	local collect, out, extras, back = DogWalks.groupLegs(route, pack)
	local start = DogWalks.PICKUPS[pack[1].address]
	local path: { { x: number, z: number } } = { start }
	for _, list in { collect, out, if withExtras then extras else {}, back } do
		for _, stop in list do
			table.insert(path, stop)
		end
	end
	local total = 0
	for i = 2, #path do
		total += distance(path[i - 1], path[i])
	end
	return total
end

return DogWalks
