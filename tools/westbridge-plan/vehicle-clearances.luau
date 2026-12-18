--!strict
-- (Vehicle library, 2026-12-17) Clearances of the approved Motor Row standards for every vehicle meant
-- to use them (docs/world/VEHICLE_LIBRARY.md section 9). Planning only: nothing in the game reads this.
--   lune run tools/westbridge-plan/vehicle-clearances
-- Checks, for each vehicle:
--   1. a 10 x 22 display or parking space: room beside it with its mirrors, how far a front door
--      opens toward the next parked vehicle, and the room left at its ends;
--   2. the service door it uses (cars 10 x 10, commercial 14 x 16): room each side with mirrors, and
--      overhead;
--   3. turning: how deep an aisle (in front of a 10-wide space) or an apron (in front of a service
--      door) it needs to drive straight in with one full-lock turn, missing the vehicles parked either
--      side (or the wall either side of the door) by 0.5. The vehicle's width in the turn is its width
--      with mirrors (truck-sim.luau's kinematic model, the same steering as every other check).
local sim = require("./truck-sim")

local MARGIN = 0.5 -- the clearance kept in the turning checks
local ENTRY = 2.2 -- the door opening a driver needs to get in and out (about 26 in)

-- Sizes in studs. m = measured in Grind Line Test (2026-12-17), t = the library's target for a
-- vehicle still to build. w = body, wm = with mirrors, h = height, fo/wb/ro = overhang, wheelbase,
-- overhang, ctr = the front axle's centreline turning radius, door = the front door's length.
type Car = { name: string, src: string, w: number, wm: number, h: number, fo: number, wb: number, ro: number, ctr: number, door: number, kind: string }
local CARS: { Car } = {
	{ name = "Compact car", src = "t", w = 5.9, wm = 6.6, h = 4.8, fo = 2.8, wb = 8.9, ro = 2.8, ctr = 17, door = 3.4, kind = "car" },
	{ name = "Sedan", src = "m", w = 6.44, wm = 6.46, h = 4.66, fo = 3.15, wb = 9.28, ro = 3.22, ctr = 18, door = 3.45, kind = "car" },
	{ name = "Premium sedan", src = "t", w = 6.3, wm = 7.0, h = 4.8, fo = 3.2, wb = 9.9, ro = 3.4, ctr = 19, door = 3.6, kind = "car" },
	{ name = "SUV", src = "m", w = 7.18, wm = 7.38, h = 6.08, fo = 3.21, wb = 9.61, ro = 3.05, ctr = 19, door = 3.6, kind = "car" },
	{ name = "Premium SUV", src = "t", w = 6.7, wm = 7.6, h = 5.9, fo = 3.3, wb = 9.8, ro = 3.7, ctr = 19, door = 3.7, kind = "car" },
	{ name = "Standard pickup", src = "m", w = 7.64, wm = 7.94, h = 7.23, fo = 3.83, wb = 12.27, ro = 4.05, ctr = 22, door = 3.43, kind = "car" },
	{ name = "Heavy-duty pickup", src = "t", w = 8.0, wm = 8.6, h = 6.8, fo = 3.6, wb = 14.0, ro = 3.9, ctr = 24, door = 3.6, kind = "car" },
	{ name = "Utility truck", src = "t", w = 8.0, wm = 8.6, h = 7.5, fo = 3.6, wb = 13.5, ro = 3.9, ctr = 24, door = 3.6, kind = "commercial" },
	{ name = "Courier van", src = "t", w = 7.0, wm = 7.8, h = 7.0, fo = 3.0, wb = 11.0, ro = 3.0, ctr = 20, door = 3.6, kind = "commercial" },
	{ name = "Cargo van", src = "m", w = 8.73, wm = 8.73, h = 7.26, fo = 3.48, wb = 12.12, ro = 4.27, ctr = 20.3, door = 3.92, kind = "commercial" },
	{ name = "Box truck (corrected)", src = "m", w = 8.8, wm = 9.5, h = 12.48, fo = 2.87, wb = 19.94, ro = 8.0, ctr = 36.0, door = 3.4, kind = "commercial" },
	{ name = "Refrigerated box truck", src = "t", w = 8.8, wm = 9.5, h = 12.5, fo = 2.87, wb = 19.94, ro = 8.7, ctr = 36.0, door = 3.4, kind = "commercial" },
	{ name = "Flatbed tow truck", src = "t", w = 8.5, wm = 9.5, h = 9.5, fo = 3.0, wb = 19.0, ro = 8.0, ctr = 36.0, door = 3.4, kind = "commercial" },
	{ name = "Day cab tractor", src = "m", w = 8.3, wm = 10.45, h = 13.43, fo = 2.95, wb = 10.6, ro = 2.75, ctr = 30.5, door = 3.4, kind = "commercial" },
	{ name = "Sleeper tractor", src = "t", w = 8.5, wm = 9.5, h = 13.5, fo = 4.0, wb = 19.5, ro = 2.5, ctr = 41, door = 3.4, kind = "commercial" },
}

local SPACE_W, SPACE_L = 10, 22
local DOORS = { car = { w = 10, h = 10, bay = 12 }, commercial = { w = 14, h = 16, bay = 16 } }

local function f1(x: number): string
	return string.format("%.1f", x)
end

-- The shallowest aisle (or apron) for a forward 90-degree entry with one full-lock turn into an
-- opening `open` wide at z = 0 (the opening spans x 0..open), ending centred. `obstacles` are the
-- things either side of the opening. Returns the depth needed in front of the opening (z < 0), or nil.
local function entryDepth(c: Car, open: number, obstacles: { sim.Rect }): (number?, number?)
	local length = c.fo + c.wb + c.ro
	local v = (sim :: any).vehicles.van -- only to borrow the shape; replaced below
	v = {
		key = "x", name = c.name, w = c.wm, fo = c.fo, wb = c.wb, ro = c.ro, ctr = c.ctr,
		length = length, steer = math.asin(c.wb / c.ctr),
	} :: any
	local rr = c.wb / math.tan(v.steer) -- the rear axle's turning radius
	local best: number?, bestClear: number? = nil, nil
	-- start heading east (0), rear axle at (open/2 - rr, zc), turn right to 90 (south), drive in
	for zc = -0.5, -80, -0.25 do
		local start = sim.pose(open / 2 - rr, zc, 0)
		local poses = sim.run(v, start, { { turn = "R", to = 90 }, { d = length + 4 } }, 0.25)
		local clear = sim.check(v, poses, obstacles, nil, 0.5)
		if clear >= MARGIN then
			local _, _, z0 = sim.extent(v, poses)
			best, bestClear = -z0 + MARGIN, clear
			break
		end
	end
	return best, bestClear
end

-- The same for backing in, found by driving out of the opening forward (the poses are the same,
-- reversed): parked nose-out with its front 1 inside the line, it drives straight `d`, then turns at
-- full lock to run along the aisle; the smallest `d` that misses the obstacles.
local function backInDepth(c: Car, open: number, obstacles: { sim.Rect }): number?
	local length = c.fo + c.wb + c.ro
	local v = {
		key = "x", name = c.name, w = c.wm, fo = c.fo, wb = c.wb, ro = c.ro, ctr = c.ctr,
		length = length, steer = math.asin(c.wb / c.ctr),
	} :: any
	for d = 0, 80, 0.25 do
		local start = sim.pose(open / 2, 1 + c.fo + c.wb, -90)
		local poses = sim.run(v, start, { { d = d }, { turn = "R", to = 0 } }, 0.25)
		local clear = sim.check(v, poses, obstacles, nil, 0.5)
		if clear >= MARGIN then
			local _, _, z0 = sim.extent(v, poses)
			return -z0 + MARGIN
		end
	end
	return nil
end

print("Vehicle clearances for Motor Row's approved standards (studs; m = measured, t = library target)")
print()
print("1. Passenger cars and pickups in a 10 x 22 space, centred, the same vehicle in the next space")
print(string.format("%-24s %-2s %6s %6s %8s %12s %6s", "", "", "width", "beside", "between", "door opens", "ends"))
for _, c in CARS do
	if c.kind ~= "car" then continue end
	local length = c.fo + c.wb + c.ro
	local beside = (SPACE_W - c.wm) / 2
	local between = SPACE_W - c.wm -- mirror to mirror, two parked side by side
	local bodyGap = SPACE_W - c.w
	local full = c.door * math.sin(math.rad(70)) -- a front door opens to about 70 degrees
	local doorOpen = math.min(bodyGap, full)
	local deg = if bodyGap >= full then 70 else math.deg(math.asin(bodyGap / c.door))
	local ends = (SPACE_L - length) / 2
	print(string.format("%-24s %-2s %6s %6s %8s %5s (%2.0f°)%s %6s", c.name, c.src, f1(c.wm), f1(beside), f1(between), f1(doorOpen), deg, doorOpen < ENTRY and "!" or " ", f1(ends)))
end
print("  width = with mirrors; beside = each side of it, mirrors to the space's lines; between = mirror to")
print("  mirror with the same vehicle in the next space; door opens = how far its front door can swing out")
print("  before it touches the next vehicle's body (! = under the 2.2 a driver needs); ends = room at each end")
print()
print("1b. Commercial vehicles on show: the space each needs for 2.2 of door room beside it and 1.5 at")
print("    each end")
for _, c in CARS do
	if c.kind == "car" then continue end
	local length = c.fo + c.wb + c.ro
	print(string.format("  %-24s %-2s %4s long, %4s wide with mirrors: a space %d x %d", c.name, c.src, f1(length), f1(c.wm), math.ceil(c.w + 2 * ENTRY), math.ceil(length + 3)))
end
print()
print("2. The service door each uses (centred): room each side with mirrors, and above")
for _, c in CARS do
	local d = DOORS[c.kind]
	print(string.format("  %-24s %-2s %2d x %2d door: %4s each side, %4s overhead", c.name, c.src, d.w, d.h, f1((d.w - c.wm) / 2), f1(d.h - c.h)))
end
print()
print("3. Turning: the depth needed in front, driving straight in with one full-lock turn (0.5 kept clear)")
for _, c in CARS do
	-- a 10-wide space between two parked vehicles like it (pulled in to 1 from the aisle)
	local length = c.fo + c.wb + c.ro
	local nb = {
		{ x0 = -SPACE_W / 2 - c.w / 2, x1 = -SPACE_W / 2 + c.w / 2, z0 = 1, z1 = 1 + length, name = "the vehicle parked to one side" },
		{ x0 = SPACE_W * 1.5 - c.w / 2, x1 = SPACE_W * 1.5 + c.w / 2, z0 = 1, z1 = 1 + length, name = "the vehicle parked to the other side" },
	}
	local aisle = if c.kind == "car" then entryDepth(c, SPACE_W, nb) else nil
	local aisleBack = if c.kind == "car" then backInDepth(c, SPACE_W, nb) else nil
	-- the service door: the wall either side of the opening
	local d = DOORS[c.kind]
	local wall = {
		{ x0 = -60, x1 = 0, z0 = 0, z1 = 1, name = "the wall" },
		{ x0 = d.w, x1 = d.w + 60, z0 = 0, z1 = 1, name = "the wall" },
		{ x0 = -60, x1 = (d.w - d.bay) / 2, z0 = 1, z1 = 60, name = "the bay's side" },
		{ x0 = d.w + (d.bay - d.w) / 2, x1 = d.w + 60, z0 = 1, z1 = 60, name = "the bay's side" },
	}
	local apron = entryDepth(c, d.w, wall)
	local apronBack = backInDepth(c, d.w, wall)
	local function two(a: number?, b: number?): string
		return string.format("%s forward, %s backing", if a then f1(a) else "?", if b then f1(b) else "?")
	end
	if aisle then
		print(string.format("  %-24s %-2s 10-wide space: aisle %s | %d-wide door: apron %s", c.name, c.src, two(aisle, aisleBack), d.w, two(apron, apronBack)))
	else
		print(string.format("  %-24s %-2s %d-wide door: apron %s", c.name, c.src, d.w, two(apron, apronBack)))
	end
end
print()
print("  Measured from the space's or door's line to the farthest point the body sweeps, with one move at")
print("  full lock and 0.5 kept clear of the parked vehicles (pulled in to 1 from the aisle) or the wall.")
print("  A driver who stops and shuffles needs less.")
