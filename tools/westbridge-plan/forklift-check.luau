--!strict
-- (Level 14) Drives every stop and every pallet of the forklift course and jobs on the plans, with the
-- game's own rules (Util/ForkliftDrive) and buildings (Config/Forklifts), and prints the most room each
-- leg can be driven with. Planning only: a real drive comes after. Run it when a place, a rack or the
-- forklift's size changes:
--   lune run tools/westbridge-plan/forklift-check [Academy|Produce|Junction]
local process = require("@lune/process")
local Drive = require("../../src/shared/Util/ForkliftDrive")
local Config = require("../../src/shared/Config/Forklifts")

type Pose = { x: number, z: number, heading: number }
local LOAD = Config.LOAD
local DEG = math.pi / 180

-- What Gameplay's tasks do, in order (Config/Training; Config/Jobs `pallets`).
local WORK = {
	{ building = "Academy", name = "the controls", load = {}, cones = true, moves = { { stop = "Box A" }, { stop = "Box B" } } },
	{ building = "Academy", name = "pallets", load = { Boxes = "Dock 1 west", Drums = "Dock 1 east", Crates = "Rack A shelf 1" },
		moves = { { p = "Boxes", to = "Dock 2 west" }, { p = "Drums", to = "Rack B shelf 1" }, { p = "Crates", to = "Dock 2 east" } } },
	{ building = "Academy", name = "the trailer", load = { Boxes = "Dock 2 west", Crates = "Dock 2 east" },
		moves = { { p = "Boxes", to = "Trailer left" }, { p = "Crates", to = "Trailer right" }, { stop = "Bay" } } },
	{ building = "Produce", name = "put away", load = { Apples = "Dock 1 north", Greens = "Dock 1 south", Oranges = "Dock 2 north", Lemons = "Dock 2 south" },
		moves = { { p = "Apples", to = "Rack A floor" }, { p = "Greens", to = "Rack B floor" }, { p = "Oranges", to = "Rack A shelf 1" }, { p = "Lemons", to = "Rack B shelf 1" } } },
	{ building = "Produce", name = "bring out", load = { O1 = "Rack C floor", O2 = "Rack D floor", O3 = "Rack C shelf 1", O4 = "Rack D shelf 1" },
		moves = { { p = "O1", to = "Dock 2 north" }, { p = "O2", to = "Dock 2 south" }, { p = "O3", to = "Dock 3 north" }, { p = "O4", to = "Dock 3 south" } } },
	{ building = "Junction", name = "cross-dock", load = { New = "Receiving", D3 = "Rack B shelf 1 west", D4 = "Rack B shelf 1 east" },
		moves = { { p = "New", to = "Rack A shelf 1" }, { p = "D3", to = "Outbound dock 3" }, { p = "D4", to = "Outbound dock 4" } } },
}

-- The building with `room` taken off all round, and the standing pallets in it.
local function world(b: any, at: { [string]: string }, skip: string?, cones: boolean?, room: number): Drive.World
	local solids = {}
	for _, s in b.solids do
		table.insert(solids, { x = s.x, z = s.z, hx = s.hx + room, hz = s.hz + room, turn = s.turn, y0 = s.y0, y1 = s.y1 })
	end
	if cones then
		for _, c in b.cones or {} do
			table.insert(solids, { x = c.x, z = c.z, hx = 0.5 + room, hz = 0.5 + room, y0 = 0, y1 = 2 })
		end
	end
	for id, place in at do
		if id ~= skip then
			local p = b.places[place]
			table.insert(solids, { x = p.x, z = p.z, hx = LOAD.depth / 2 + room, hz = LOAD.width / 2 + room, turn = p.heading, y0 = p.y + 0.38, y1 = p.y + LOAD.height })
		end
	end
	local area = {}
	for _, r in b.area do
		table.insert(area, { x0 = r.x0 + room, x1 = r.x1 - room, z0 = r.z0 + room, z1 = r.z1 - room })
	end
	if #area == 1 and area[1].x1 - area[1].x0 > 60 then
		area[1].x0 = math.max(area[1].x0, -520) -- (Produce's aisles run on west: nothing's there to reach, and it's slow)
	end
	-- (the area's boxes overlap by a stud or so, so taking off the room doesn't part them)
	return { area = area, solids = solids, rises = b.rises }
end

local function search(w: Drive.World, from: Pose, goal: (Pose) -> boolean, load: Drive.Load?): (Pose?, number)
	local function key(p: Pose): number
		return (math.floor(p.x / 0.3) % 1000 * 1000 + math.floor(p.z / 0.3) % 1000) * 72 + math.floor((p.heading % (2 * math.pi)) / (5 * DEG) + 0.5) % 72
	end
	if not Drive.clear(w, from, Drive.CARRY, load) then
		return nil, -1
	end
	local R = Config.HANDLING.tightest
	local curves = { 0, 1 / R, -1 / R, 0.2, -0.2 }
	local seen: { [number]: boolean } = { [key(from)] = true }
	local queue: { { p: Pose, dir: number } } = { { p = from, dir = 0 } }
	local changes = 0
	while #queue > 0 do
		local later = {}
		local i = 1
		while i <= #queue do
			local q = queue[i]
			i += 1
			if goal(q.p) then
				return q.p, changes
			end
			for _, dir in { 1, -1 } do
				for _, c in curves do
					local ds = if math.abs(c) > 1 then 5 * DEG * R else 0.42
					local to = Drive.along(q.p, ds * dir, c)
					local k = key(to)
					if not seen[k] and Drive.clear(w, to, Drive.CARRY, load) then
						if q.dir ~= 0 and q.dir ~= dir then
							table.insert(later, { p = to, dir = dir })
						else
							seen[k] = true
							table.insert(queue, { p = to, dir = dir })
						end
					end
				end
			end
		end
		changes += 1
		queue = {}
		for _, q in later do
			local k = key(q.p)
			if not seen[k] then
				seen[k] = true
				table.insert(queue, q)
			end
		end
	end
	return nil, changes
end

local OFF = 4.9 -- how far back it lines up: the load just clear of the place
-- The pose with a pallet's middle `back` short of a place, facing `heading`.
local function at(place: any, heading: number, back: number): Pose
	local d = Drive.SIZE.mast + Drive.GAP + LOAD.depth / 2 + back
	return { x = place.x - math.cos(heading) * d, z = place.z - math.sin(heading) * d, heading = heading }
end

-- Straight in from the line-up and out again, the forks at the place's height.
local function inAndOut(w: Drive.World, place: any, heading: number, load: Drive.Load?): boolean
	local rise = Drive.floorAt(w, at(place, heading, 0).x, at(place, heading, 0).z)
	for back = OFF, 0, -0.25 do
		local p = at(place, heading, back)
		local shelf = place.y - rise
		local lift = if shelf > 1 then shelf + (if load then Drive.CLEAR else 0) elseif load then Drive.CARRY else 0
		if not Drive.clear(w, p, lift, load) then
			return false
		end
	end
	return true
end

local ROOMS = { 1.0, 0.75, 0.5, 0.35, 0.2, 0.1, 0 }
local bad = 0
local only = process.args[1]
for _, job in WORK do
	if only and only ~= job.building then
		continue
	end
	local b = Config.BUILDINGS[job.building]
	print(`\n{job.building}: {job.name}`)
	local standing: { [string]: string } = table.clone(job.load :: any)
	local pose: Pose = b.bay
	-- one leg with as much room as it can have
	local function leg(what: string, headings: { number }, place: any?, skip: string?, loaded: boolean, goal: ((Pose) -> boolean)?)
		for _, room in ROOMS do
			local w = world(b, standing, nil, (job :: any).cones, room) -- (the pallet it's going for is in the way too)
			local reach = goal
				or function(p: Pose): boolean
					for _, h in headings do
						local want = at(place, h, OFF)
						if math.abs(p.x - want.x) < 0.45 and math.abs(p.z - want.z) < 0.45 and math.cos(p.heading - h) > math.cos(5 * DEG) then
							return true
						end
					end
					return false
				end
			local got, changes = search(w, pose, reach, if loaded then LOAD else nil)
			if got then
				local h = got.heading
				if place then
					h = headings[1]
					for _, o in headings do
						if math.cos(got.heading - o) > math.cos(got.heading - h) then
							h = o
						end
					end
					-- (its own place's posts and neighbours stand 0.6 off: that's the room there, always)
					local close = world(b, standing, skip, false, 0)
					if not inAndOut(close, place, h, if loaded then LOAD else nil) then
						print(`  {what}: no way straight in`)
						bad += 1
					end
					pose = at(place, h, OFF)
				else
					pose = got
				end
				print(string.format("  %-44s room %.2f, %d changes of direction", what, room, changes))
				return
			end
		end
		print(`  {what}: DOES NOT FIT`)
		bad += 1
	end
	for _, move: any in job.moves do
		if move.stop then
			local box = b.boxes[move.stop]
			leg(`stop in {move.stop}`, {}, nil, nil, false, function(p: Pose): boolean
				return Drive.within(p, box)
			end)
		else
			local from, to = b.places[standing[move.p]], b.places[move.to]
			local function ways(place: any): { number }
				return if place.open then { place.open } else { place.heading, place.heading + math.pi }
			end
			leg(`{move.p}, from {from.id}`, ways(from), from, move.p, false)
			standing[move.p] = nil
			leg(`  to {to.id}`, ways(to), to, nil, true)
			standing[move.p] = move.to
		end
	end
end
print(if bad == 0 then "\nEverything fits" else `\n{bad} don't fit`)
if bad > 0 then
	process.exit(1)
end
