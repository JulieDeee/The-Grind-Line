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
DogWalks.WALK_SPEED = 8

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
	walkSpeed: number, -- studs per second the walk loop moves at, played at 1x (its paws
	-- keep pace with the ground: measured from the loop, 3.1 for these three)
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
	Eager = { lead = 1.3, pace = 1.2, stride = 0.96, weave = 0.15, idleRate = 1.4, lookAround = 0.45 },
	-- Weaves about and looks around at everything.
	Playful = { lead = 0.4, pace = 1.1, stride = 1, weave = 0.9, idleRate = 1.2, lookAround = 0.8 },
	-- An older dog: ambles a little behind with long, slow steps and breathes slowly when stopped.
	Calm = { lead = -0.9, pace = 0.9, stride = 1.05, weave = 0, idleRate = 0.7, lookAround = 0.15 },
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

-- Stops sit on the sidewalks and park paths, at the corners a walk turns, so the trail (which
-- prefers paths and sidewalks over grass, NavigationController) follows them. Main Street's north
-- sidewalk is z -18, its south one z 18; Maple Ave's west sidewalk x -18, its east one x 18; Birch
-- Ct's north sidewalk z 112, its south one z 140. The park: the promenade from the gate (x -150)
-- to the fountain plaza (-150, -108), the oval loop path around it (x -180 to -120, z -164 to
-- -52), the side path from the loop (z -70) out to Main Street (x -103), the playground path off
-- it, and the gazebo at the loop's far end.
local stops: { [string]: Stop } = {
	-- the park
	ParkGate = { name = "Park gate", x = -150, z = -26 },
	LoopSouth = { name = "Park loop", x = -150, z = -52 },
	LoopEast = { name = "East side of the park loop", x = -120, z = -108 },
	LoopWest = { name = "West side of the park loop", x = -180, z = -108 },
	Gazebo = { name = "The gazebo", x = -150, z = -164 },
	PlaygroundPath = { name = "Playground path", x = -104.5, z = -72 },
	FountainWest = { name = "The fountain", x = -166, z = -108 },
	SideGate = { name = "Park side gate", x = -103, z = -26 },
	Playground = { name = "The playground", x = -104.5, z = -100 },
	-- Main Street and Maple Ave
	MapleCorner = { name = "Corner of Maple Ave", x = -18, z = -26 }, -- by the crosswalk
	MapleCrossing = { name = "Across Maple Ave", x = 18, z = -26 },
	CommunityCenter = { name = "The Community Center", x = 23, z = -118 },
	CenterSideWalk = { name = "Community Center side walk", x = 50, z = -68.3 },
	CenterPath = { name = "Path to Main Street", x = 76, z = -45 },
	MapleMain = { name = "Corner of Maple Ave", x = -18, z = 18 },
	-- Birch Ct and the green at the west end of the block
	BirchCorner = { name = "Corner of Birch Ct", x = -18, z = 112 },
	BirchWest = { name = "West end of Birch Ct", x = -200, z = 112 },
	Green = { name = "The green", x = -200, z = 64 },
	MainWest = { name = "West end of Main Street", x = -200, z = 18 },
}
DogWalks.STOPS = stops

-- Every route is a loop: home a different way than out, or around the park.
DogWalks.ROUTES = {
	-- In at the park gate, a full lap of the loop (west side, round the gazebo end, down the east
	-- side), out by the side path. Extras: down the playground path to the playground and back.
	ParkLoop = {
		name = "A lap of the park",
		out = { stops.ParkGate, stops.LoopSouth, stops.LoopWest, stops.Gazebo, stops.LoopEast },
		extras = { stops.PlaygroundPath, stops.Playground },
		back = { stops.SideGate },
	},
	-- In by the side path to the playground, along the loop to its west side, across the fountain
	-- plaza and out by the gate. Extras: up the east side and round the gazebo end instead.
	Playground = {
		name = "The playground and the park",
		out = { stops.SideGate, stops.PlaygroundPath, stops.Playground },
		extras = { stops.LoopEast, stops.Gazebo },
		back = { stops.LoopWest, stops.FountainWest, stops.ParkGate },
	},
	-- Across Maple Ave and up its sidewalk to the Community Center. Extras: on around the center's
	-- side walk and down its path to Main Street (home along Main Street instead of the same way).
	CommunityCenter = {
		name = "The Community Center",
		out = { stops.MapleCorner, stops.MapleCrossing, stops.CommunityCenter },
		extras = { stops.CenterSideWalk, stops.CenterPath },
		back = { stops.MapleCrossing },
	},
	-- Oak Ln: around the block (west along Main Street, down the green, east along Birch Ct, up
	-- Maple Ave). Extras: across Main Street into the park before heading home.
	OakBlock = {
		name = "Around the block",
		out = { stops.MainWest, stops.Green, stops.BirchWest, stops.BirchCorner },
		extras = { stops.ParkGate, stops.LoopSouth },
		back = {},
	},
	-- Birch Ct: around the block (west along Birch Ct, up the green, east along Main Street).
	-- Extras: across Main Street into the park before heading home.
	BirchBlock = {
		name = "Around the block",
		out = { stops.BirchWest, stops.Green, stops.MainWest, stops.MapleMain },
		extras = { stops.ParkGate, stops.LoopSouth },
		back = {},
	},
} :: { [string]: Route }

-- Where each customer's dog is picked up and brought back (by customer address): on the front
-- walk, or the sidewalk outside the apartment porch.
DogWalks.PICKUPS = {
	["Maplewood Apts 1B"] = { x = -70, z = -19, routes = { "ParkLoop", "Playground", "CommunityCenter" } },
	["Maplewood Apts 2A"] = { x = -70, z = -19, routes = { "Playground", "ParkLoop", "CommunityCenter" } },
	["12 Oak Ln"] = { x = -135.5, z = 55, routes = { "OakBlock", "ParkLoop" } },
	["3 Birch Ct"] = { x = -135.5, z = 177, routes = { "BirchBlock" } },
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

-- The routes a group walk can take (the park: room for a pack).
DogWalks.GROUP_ROUTES = { "ParkLoop", "Playground" }

export type PackDog = { name: string, address: string } -- a dog's name and where it lives
type PackSize = { level: number, dogs: number, pay: number, xp: number, estimatedSeconds: number }
type HasPack = {
	pay: number,
	xp: number,
	estimatedSeconds: number,
	pack: { PackSize }?,
	-- (Milestone 7A) a delivery route's sizes, by its number of packages
	routeSizes: { { packages: number, pay: number, xp: number, estimatedSeconds: number } }?,
	-- (2026-12-20) a detail's sizes, by its number of cars (Config/Detailing)
	carSizes: { { cars: number, pay: number, xp: number, estimatedSeconds: number } }?,
}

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
	-- (Milestone 7A) a delivery route: `dogs` is its number of packages
	for _, size in job.routeSizes or {} do
		if size.packages == dogs then
			return size.pay, size.xp, size.estimatedSeconds
		end
	end
	-- (2026-12-20) a detail: `dogs` is its number of cars
	for _, size in job.carSizes or {} do
		if size.cars == dogs then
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
