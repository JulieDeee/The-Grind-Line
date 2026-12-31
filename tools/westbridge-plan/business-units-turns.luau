--!nocheck
-- (The small business units, site 22: DOWNTOWN_SITES_17_18_22.md section 3, picture 50; Julie's yes 2026-12-31) Do the
-- cargo van and the standard work pickup get in and out of the loading bays, the 14 work-vehicle stalls and row A's
-- stalls, with a vehicle standing in every one beside them? Does the turning head turn them round, and the drive let
-- them in and out? (Transportation & Logistics, before World Development builds the car park.)
--   lune run tools/westbridge-plan/business-units-turns [ways, bays, work or stalls] [cargo van, work pickup or SUV] [drawn, cars or cars12]
-- (every one of the three; without them, all of it as drawn: slow)
-- Every way of driving it is searched (as bank-daycare-turns.luau does): forwards and back, five wheel angles, 1.2 at a
-- time. A way in is a way out driven backwards.
--   TYRES stay on the paving. THE BODY keeps clear of vehicles, the building and the strip's trees and lamps.
-- Studs; x east, z south (north is -z); heading 0 east, 90 south. The building is south of its car park.
local grid = require("./road-grid")

local function vehicle(name, w, fo, wb, ro, ctr)
	return { name = name, w = w, fo = fo, wb = wb, ro = ro, length = fo + wb + ro, k = math.tan(math.asin(wb / ctr)) / wb }
end
-- VEHICLE_LIBRARY.md: as measured
local VAN = vehicle("cargo van", 8.73, 3.48, 12.12, 4.27, 20.3)
local PICKUP = vehicle("work pickup", 6.8, 3.68, 13.44, 3.88, 25.3)
PICKUP.mirrors = { 10.5, 4 } -- 8.0 across them, this far ahead of the back axle
local SUV = vehicle("SUV", 7.38, 3.2, 9.61, 3.06, 20)

local process = require("@lune/process")
-- What's tried: as drawn, and with a change
local PLANS = {
	drawn = { title = "as drawn: row A's stalls full of pickups, vans in the bays and the work stalls", stalls = "pickup", n = 14, w = 11, north = -896 },
	cars = { title = "row A's stalls for cars only", stalls = "car", n = 14, w = 11, north = -896 },
	cars12 = { title = "cars in row A, 12 work stalls of 12.8", stalls = "car", n = 12, w = 154 / 12, north = -896 },
}
local PLAN = PLANS[process.args[3] or "drawn"]

local DRIVE = { 196, 212 }
local LOT = { x0 = 215, x1 = 395, rowA = { -858, -836 }, aisle = { PLAN.north + 22, -858 }, rowB = { PLAN.north, PLAN.north + 22 }, turn = 369 }
local WORK = PLAN.w
local function inside(x, z, b) return x >= b[1] and x <= b[2] and z >= b[3] and z <= b[4] end

local function ground(x, z)
	if z >= -786 then return nil end -- Commerce Way
	if inside(x, z, { DRIVE[1], DRIVE[2], -874, -786 }) then return nil end
	if inside(x, z, { DRIVE[2], LOT.x0, LOT.aisle[1], LOT.aisle[2] }) then return nil end
	if inside(x, z, { LOT.x0, LOT.x1, LOT.rowB[1], LOT.rowA[2] }) then return nil end
	return "a kerb"
end

-- Every place a vehicle stands: row A's (a stall, the bay, a stall for each unit), row B's
local PLACES = {}
for i = 0, 5 do
	local x = LOT.x0 + 30 * i
	table.insert(PLACES, { row = "A", kind = "stall", x, x + 9, LOT.rowA[1], LOT.rowA[2] })
	table.insert(PLACES, { row = "A", kind = "bay", x + 9, x + 21, LOT.rowA[1], LOT.rowA[2] })
	table.insert(PLACES, { row = "A", kind = "stall", x + 21, x + 30, LOT.rowA[1], LOT.rowA[2] })
end
for i = 0, PLAN.n - 1 do
	table.insert(PLACES, { row = "B", kind = "work", LOT.x0 + WORK * i, LOT.x0 + WORK * (i + 1), LOT.rowB[1], LOT.rowB[2] })
end
-- What stands in each of the others, in the middle, its end 0.4 from the kerb behind it: a van in a bay or a work stall;
-- a pickup (its mirrors 3.7 to 5.3 behind its nose, which is toward the building) or a car, 1 from the kerb, in a stall
local function solid(mine)
	local cars = {}
	for _, p in PLACES do
		if p ~= mine then
			local mid = (p[1] + p[2]) / 2
			local function box(half, from, to)
				table.insert(cars, if p.row == "A" then { mid - half, mid + half, p[4] - to, p[4] - from } else { mid - half, mid + half, p[3] + from, p[3] + to })
			end
			if p.kind ~= "stall" then
				box(VAN.w / 2, 0.4, 0.4 + VAN.length)
			elseif PLAN.stalls == "pickup" then
				box(PICKUP.w / 2, 0.4, 0.4 + PICKUP.length)
				box(4, 6.5, 8.5)
			else
				box(SUV.w / 2, 1, 1 + SUV.length)
			end
		end
	end
	return function(x, z)
		if z < PLAN.north - 1 and x > LOT.x0 - 3 then return "the strip" end
		if z > -835 and z < -797 and x > LOT.x0 then return "the building" end
		for _, c in cars do if inside(x, z, c) then return "a parked vehicle" end end
		return nil
	end
end

local CELL, TURN = 0.5, math.rad(3)
local STEP, STEERS = 1.2, { 0, 0.5, -0.5, 1, -1 }
local SHIFT = 6 -- a change of gear costs this many studs
local MOST = 5 -- more changes of gear than this is no way to park

-- The best way from the poses `starts` to one where `arrived(pose)`. `one(x, z)`: where only that gear may be used
-- (1 forwards, -1 back, nil either). `room`: { x0, x1, z0, z1 } searched. Gives { shifts, poses } or nil.
local function search(v, room, G, S, starts, arrived, one, body, tyre)
	local X0, X1, Z0, Z1 = room[1], room[2], room[3], room[4]
	local ty, bd = {}, {}
	local half = v.w / 2
	for _, ax in { 0, v.wb } do for _, a in { ax - 1.2, ax + 1.2 } do for _, s in { -half + 0.4, half - 0.4 } do table.insert(ty, { a, s }) end end end
	local n = math.ceil(v.length / 1.5)
	for i = 0, n do for _, s in { -half, half } do table.insert(bd, { i / n * v.length - v.ro, s }) end end
	for s = -half + 1.4, half - 1.4, 1.4 do table.insert(bd, { -v.ro, s }) table.insert(bd, { v.length - v.ro, s }) end
	if v.mirrors then for _, s in { -1, 1 } do table.insert(bd, { v.mirrors[1], s * v.mirrors[2] }) end end
	local function fits(x, z, th)
		local c, s = math.cos(th), math.sin(th)
		for _, q in ty do if G:dist(x + c * q[1] - s * q[2], z + s * q[1] + c * q[2]) < tyre then return false end end
		for _, q in bd do
			local px, pz = x + c * q[1] - s * q[2], z + s * q[1] + c * q[2]
			if px < X0 + 0.5 or px > X1 - 0.5 or pz < Z0 + 0.5 or pz > Z1 - 0.5 then return false end
			if S:dist(px, pz) < body then return false end
		end
		return true
	end
	local heap, count = {}, 0
	local function push(node)
		count += 1
		local i = count
		while i > 1 do
			local p = i // 2
			if heap[p].cost <= node.cost then break end
			heap[i] = heap[p]
			i = p
		end
		heap[i] = node
	end
	local function pop()
		local top, last = heap[1], heap[count]
		heap[count] = nil
		count -= 1
		if count > 0 then
			local i = 1
			while true do
				local k = i * 2
				if k > count then break end
				if k < count and heap[k + 1].cost < heap[k].cost then k += 1 end
				if heap[k].cost >= last.cost then break end
				heap[i] = heap[k]
				i = k
			end
			heap[i] = last
		end
		return top
	end
	local nz, nt = math.ceil((Z1 - Z0) / CELL), math.floor(2 * math.pi / TURN + 0.5)
	local function key(x, z, th, gear)
		return (((x - X0) // CELL * nz + (z - Z0) // CELL) * nt + math.floor(th / TURN + 0.5) % nt) * 2 + (if gear > 0 then 1 else 0)
	end
	local seen = {}
	for _, p in starts do
		if fits(p[1], p[2], math.rad(p[3])) then push({ x = p[1], z = p[2], th = math.rad(p[3]), gear = 0, cost = 0, shifts = 0 }) end
	end
	while count > 0 do
		local a = pop()
		local k = if a.gear ~= 0 then key(a.x, a.z, a.th, a.gear) else nil
		if not k or not seen[k] then
			if k then seen[k] = true end
			if arrived(a, (math.deg(a.th) + 180) % 360 - 180) then
				local poses, p = {}, a
				while p do table.insert(poses, 1, p) p = p.from end
				return { shifts = a.shifts, poses = poses }
			end
			for _, gear in { 1, -1 } do
				for _, st in STEERS do
					local x, z, th, ok = a.x, a.z, a.th, true
					for _ = 1, 2 do
						local d = gear * STEP / 2
						local m = th + st * v.k * d / 2
						x += math.cos(m) * d
						z += math.sin(m) * d
						th += st * v.k * d
						ok = fits(x, z, th)
						if not ok then break end
					end
					local only = one and one(x, z)
					if only and only ~= gear then ok = false end
					local change = if a.gear ~= 0 and a.gear ~= gear then 1 else 0
					if ok and a.shifts + change <= MOST and not seen[key(x, z, th, gear)] then
						push({ x = x, z = z, th = th, gear = gear, shifts = a.shifts + change, cost = a.cost + STEP + change * SHIFT + math.abs(st) * 0.2, from = a })
					end
				end
			end
		end
	end
	return nil
end

local LEVELS = { { 1, 0.5 }, { 0.5, 0.3 }, { 0.2, 0.1 } }
local function say(what, room, mine, v, starts, arrived, one)
	local G, S = grid.new(room[1], room[3], room[2], room[4], 0.25, ground :: any), grid.new(room[1], room[3], room[2], room[4], 0.25, solid(mine) :: any)
	for _, l in LEVELS do
		local r = search(v, room, G, S, starts, arrived, one, l[1], l[2])
		if r then
			print(string.format("  %s %s: %d change%s of gear, %.1f kept from vehicles and walls", l[1] >= 0.5 and "yes  " or "TIGHT", what, r.shifts, r.shifts == 1 and "" or "s", l[1]))
			return r
		end
	end
	print("  NO    " .. what)
	return nil
end

-- 1. A place, from and to the aisle. In: it comes along the aisle heading east (from the drive). Out: it leaves heading
-- west. `heading`: -90 nose north, 90 nose south.
local function starts(v, p, heading)
	local out, half = {}, v.w / 2
	for x = p[1] + half + 0.1, p[2] - half - 0.1 + 1e-6, 0.3 do
		for z = p[3] + 0.3, p[4] - v.length - 0.3 + 1e-6, 0.5 do
			table.insert(out, { x, if heading > 0 then z + v.ro else z + v.wb + v.fo, heading })
		end
	end
	return out
end
local function place(name, p, v, heading)
	local mid = (p[1] + p[2]) / 2
	local room = { math.max(196, mid - 45), math.min(396, mid + 45), -900, -833 }
	local nose = if p.row == "A" then (if heading < 0 then "backed in" else "nosed in") else (if heading < 0 then "nosed in" else "backed in")
	-- clear along the aisle, straight: driving in is searched backwards, so it ends west of the place, still heading east
	say(`{name}, {nose}: in`, room, p, v, starts(v, p, heading), function(a, h)
		return math.abs(h) < 5 and a.z > LOT.aisle[1] and a.z < LOT.aisle[2] and (a.x + v.wb + v.fo < p[1] or a.x < room[1] + v.ro + 6)
	end)
	say(`{name}, {nose}: out`, room, p, v, starts(v, p, heading), function(a, h)
		return math.abs(h) > 175 and a.z > LOT.aisle[1] and a.z < LOT.aisle[2] and (a.x + v.ro < p[1] or a.x < room[1] + v.wb + v.fo + 6)
	end)
end
local function at(row, kind, x) for _, p in PLACES do if p.row == row and p.kind == kind and x >= p[1] and x < p[2] then return p end end error("no place") end

local TESTS = {}
function TESTS.bays(v)
	for _, i in { 1, 3, 6 } do place(`unit {i}'s loading bay`, at("A", "bay", LOT.x0 + 30 * (i - 1) + 15), v, -90) end
end
function TESTS.work(v)
	for _, i in { 1, 7, PLAN.n } do
		for _, h in { -90, 90 } do place(`work stall {i}`, at("B", "work", LOT.x0 + WORK * (i - 0.5)), v, h) end
	end
end
function TESTS.stalls(v)
	for _, i in { 1, 6, 12 } do
		local x = LOT.x0 + 30 * ((i - 1) // 2) + (if i % 2 == 1 then 4.5 else 25.5)
		place(`row A's stall {i}`, at("A", "stall", x), v, 90)
	end
end
-- 2. Between the drive and the aisle, and round in the turning head
local function aisle(v, x, heading)
	local out = {}
	for z = LOT.aisle[1] + v.w / 2 + 0.3, LOT.aisle[2] - v.w / 2 - 0.3, 0.4 do table.insert(out, { x, z, heading }) end
	return out
end
function TESTS.ways(v)
	local room = { 180, 270, -900, -800 }
	local function forth() return 1 end
	local function back() return -1 end
	say("from the drive into the aisle", room, nil, v, aisle(v, 240, 0), function(a, h) return math.abs(h + 90) < 5 and a.z > -835 end, back)
	say("from the aisle into the drive", room, nil, v, aisle(v, 240, 180), function(a, h) return math.abs(h - 90) < 5 and a.z > -845 end, forth)
	say("round in the turning head", { 320, 396, -900, -833 }, nil, v, aisle(v, 335, 0), function(a, h) return math.abs(h) > 175 and a.x < 352 and a.z > LOT.aisle[1] and a.z < LOT.aisle[2] end)
	-- 3. Commerce Way: its near lane runs west (z -781.6 to -770.5), its far lane east (-769.5 to -758.4)
	local road = { 150, 258, -840, -757 }
	local drive = {}
	for x = DRIVE[1] + v.w / 2 + 0.3, DRIVE[2] - v.w / 2 - 0.3, 0.5 do table.insert(drive, x) end
	local function on(h) local t = {} for _, x in drive do table.insert(t, { x, -822, h }) end return t end
	say("out of the drive, right (west)", road, nil, v, on(90), function(a, h) return math.abs(h) > 175 and a.z < -770.5 - v.w / 2 and a.x < 200 end, forth)
	say("out of the drive, left (east)", road, nil, v, on(90), function(a, h) return math.abs(h) < 5 and a.z > -769.5 + v.w / 2 and a.x > 208 end, forth)
	say("into the drive, a right turn (from the east)", road, nil, v, on(-90), function(a, h) return math.abs(h) > 175 and a.z < -770.5 - v.w / 2 and a.x > 208 end, back)
	say("into the drive, a left turn (from the west)", road, nil, v, on(-90), function(a, h) return math.abs(h) < 5 and a.z > -769.5 + v.w / 2 and a.x < 200 end, back)
end

print("=== " .. PLAN.title)
for _, t in { { "ways", { VAN, PICKUP } }, { "bays", { VAN, PICKUP } }, { "work", { VAN, PICKUP } }, { "stalls", { PICKUP, SUV } } } do
	if not process.args[1] or process.args[1] == t[1] then
		for _, v in t[2] do
			if not process.args[2] or process.args[2] == v.name then
				print(string.format("== the %s, %.1f x %.1f", v.name, v.length, v.w))
				TESTS[t[1]](v)
			end
		end
	end
end
