--!nocheck
-- (The bank and the pet daycare, site 18: DOWNTOWN_SITES_17_18_22.md 2.5, picture 49; Julie's yes 2026-12-31) Can the
-- cargo van and the standard work pickup get in from Commerce Way, into the delivery bay, and out again forwards, with
-- cars in all six stalls? (Transportation & Logistics, before World Development builds the car park.)
--   lune run tools/westbridge-plan/bank-daycare-turns
-- Every way of driving it is searched, from the bay outward: forwards and back, five wheel angles, 1.2 at a time. A way in
-- is a way out driven backwards. On Commerce Way and its sidewalk it only ever goes forwards.
--   TYRES stay on the paving. THE BODY keeps clear of cars, walls, the fence and the lamp; it may pass over a kerb.
-- Studs; x east, z south (north is -z); heading 0 east, 90 south.
local grid = require("./road-grid")

local function vehicle(name, w, fo, wb, ro, ctr)
	return { name = name, w = w, fo = fo, wb = wb, ro = ro, length = fo + wb + ro, k = math.tan(math.asin(wb / ctr)) / wb }
end
-- VEHICLE_LIBRARY.md: as measured
local VAN = vehicle("cargo van", 8.73, 3.48, 12.12, 4.27, 20.3)
local PICKUP = vehicle("work pickup", 6.8, 3.68, 13.44, 3.88, 25.3)
PICKUP.mirrors = { 10.5, 4 } -- 8.0 across them, this far ahead of the back axle
local SUV = vehicle("SUV", 7.38, 3.2, 9.61, 3.06, 20)
local CAR = { len = 15.87, w = 7.38 } -- the library's SUV with its mirrors: the longest car that parks

local DRAWN = {
	drive = { -121, -109 }, -- Commerce Way to the car park, and the aisle
	mouth = 0, -- the drive's corners at Commerce Way cut back this much
	bay = { -132, -121, -724, -702 },
	south = -696, -- the car park's end
	wheel = 1, -- a parked car's nose: this far from the bank's wall (east) and from the walk's kerb (west)
	east = 4, -- cars in the east row (stalls of 9 from z -742)
	west = 2,
	first = 1, -- the east row's first stall in use
	also = nil, -- anything else that stands there: { x0, x1, z0, z1, name }
	most = 6, -- more changes of gear than this is no way to park
}
local function with(o)
	local t = table.clone(DRAWN)
	for k, v in o or {} do t[k] = v end
	return t
end
local function inside(x, z, x0, x1, z0, z1) return x >= x0 and x <= x1 and z >= z0 and z <= z1 end

local function ground(D)
	local a, b = D.drive[1], D.drive[2]
	return function(x, z)
		if z >= -786 and z <= -754 then return nil end
		if inside(x, z, -137, -94, -742, D.south) then return nil end
		if inside(x, z, a, b, -754, -742) then return nil end
		if D.mouth > 0 and z >= -754 and z <= -754 + D.mouth then
			local down = z + 754
			if x < a and (a - x) + down <= D.mouth then return nil end
			if x > b and (x - b) + down <= D.mouth then return nil end
		end
		if z < -742 then return "the drive's kerb" end
		if z > D.south then return "the car park's end kerb" end
		return "a kerb"
	end
end
local function solid(D)
	local cars = table.clone(D.also or {})
	for i = 0, D.west - 1 do
		local z = -742 + 9 * i + 4.5
		table.insert(cars, { -137 + D.wheel, -137 + D.wheel + CAR.len, z - CAR.w / 2, z + CAR.w / 2, `drop-off car {i + 1}` })
	end
	for i = D.first - 1, D.first + D.east - 2 do
		local z = -742 + 9 * i + 4.5
		table.insert(cars, { -94 - D.wheel - CAR.len, -94 - D.wheel, z - CAR.w / 2, z + CAR.w / 2, `the east row's car {i + 1}` })
	end
	return function(x, z)
		if x > -94 and z > -742 and z < -702 then return "the bank" end
		if x < -139 and z > -742 then return "the daycare and its fence" end
		if z > D.south + 1 then return "the Commons' grass" end
		if (x + 132) ^ 2 + (z + 745.5) ^ 2 < 0.6 then return "the lamp" end
		for _, c in cars do if inside(x, z, c[1], c[2], c[3], c[4]) then return c[5] end end
		return nil
	end
end

local X0, Z0, X1, Z1 = -165, -790, -65, -690
local CELL, TURN = 0.5, math.rad(3) -- (0.75 and 5 missed ways the pickup has)
local STEP, STEERS = 1.2, { 0, 0.5, -0.5, 1, -1 }
local SHIFT = 6 -- a change of gear costs this many studs

-- The best way between the bay and the road. `leaving`: out (else in, searched backwards). `heading`: the way the van
-- stands in the bay (90 nose south, -90 nose north). `east`: on the road it heads east (the near lane), else west.
-- `body`, `tyre`: the room it keeps. Gives { shifts, studs, poses } or nil.
local function search(v, D, G, S, leaving, heading, east, body, tyre, backOnRoad)
	local ty, bd = {}, {}
	local half = v.w / 2
	for _, ax in { 0, v.wb } do for _, a in { ax - 1.2, ax + 1.2 } do for _, s in { -half + 0.4, half - 0.4 } do table.insert(ty, { a, s }) end end end
	local n = math.ceil(v.length / 1.5)
	for i = 0, n do for _, s in { -half, half } do table.insert(bd, { i / n * v.length - v.ro, s }) end end
	for s = -half + 1.4, half - 1.4, 1.4 do table.insert(bd, { -v.ro, s }) table.insert(bd, { v.length - v.ro, s }) end
	if v.mirrors then for _, s in { -1, 1 } do table.insert(bd, { v.mirrors[1], s * v.mirrors[2] }) end end
	local far = if east then -770 else -781.6
	local function fits(x, z, th)
		local c, s = math.cos(th), math.sin(th)
		local north = math.huge
		for _, q in ty do if G:dist(x + c * q[1] - s * q[2], z + s * q[1] + c * q[2]) < tyre then return false, 0 end end
		for _, q in bd do
			local px, pz = x + c * q[1] - s * q[2], z + s * q[1] + c * q[2]
			if px < X0 + 1 or px > X1 - 1 or pz < far then return false, 0 end
			if S:dist(px, pz) < body then return false, 0 end
			north = math.min(north, pz)
		end
		return true, north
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
	local nx, nz, nt = math.ceil((X1 - X0) / CELL), math.ceil((Z1 - Z0) / CELL), math.floor(2 * math.pi / TURN + 0.5)
	local function key(x, z, th, gear)
		return (((x - X0) // CELL * nz + (z - Z0) // CELL) * nt + math.floor(th / TURN + 0.5) % nt) * 2 + (if gear > 0 then 1 else 0)
	end
	local seen = {}
	local b, th0 = D.bay, math.rad(heading)
	for x = b[1] + half + 0.1, b[2] - half - 0.1 + 1e-6, 0.4 do
		local front, back = v.wb + v.fo, v.ro
		for z = b[3] + 0.2, b[4] - v.length - 0.2 + 1e-6, 0.5 do
			local zr = if heading > 0 then z + back else z + front
			if fits(x, zr, th0) then push({ x = x, z = zr, th = th0, gear = 0, cost = 0, shifts = 0 }) end
		end
	end
	while count > 0 do
		local a = pop()
		local k = if a.gear ~= 0 then key(a.x, a.z, a.th, a.gear) else nil
		if not k or not seen[k] then
			if k then seen[k] = true end
			local h = (math.deg(a.th) + 180) % 360 - 180
			local arrived = (if east then math.abs(h) < 6 and a.z > -766.5 else math.abs(h) > 174 and a.z < -773) and a.z < -754
			-- (out: past the drive the way it's heading; in: before it)
			local mid = (D.drive[1] + D.drive[2]) / 2
			local ahead = (a.x - mid) * (if east then 1 else -1) * (if leaving then 1 else -1)
			if arrived and ahead > 0 then
				local poses, p = {}, a
				while p do table.insert(poses, 1, p) p = p.from end
				return { shifts = a.shifts, studs = a.cost - a.shifts * SHIFT, poses = poses }
			end
			for _, gear in { 1, -1 } do
				for _, st in STEERS do
					local kk = st * v.k
					local x, z, th = a.x, a.z, a.th
					local ok, north = true, 0
					for _ = 1, 2 do
						local d = gear * STEP / 2
						local m = th + kk * d / 2
						x += math.cos(m) * d
						z += math.sin(m) * d
						th += kk * d
						ok, north = fits(x, z, th)
						if not ok then break end
					end
					-- on the road and its sidewalk: forwards only (in a way in, searched backwards, that's back)
					if ok and north < -749.5 and not backOnRoad and gear ~= (if leaving then 1 else -1) then ok = false end
					local change = if a.gear ~= 0 and a.gear ~= gear then 1 else 0
					if ok and a.shifts + change <= D.most and not seen[key(x, z, th, gear)] then
						push({ x = x, z = z, th = th, gear = gear, shifts = a.shifts + change, cost = a.cost + STEP + change * SHIFT + math.abs(st) * 0.2, from = a })
					end
				end
			end
		end
	end
	return nil
end

local LEVELS = { { 0.5, 0.3 }, { 0.2, 0.1 } }
local function check(D, title, vehicles, noses)
	print("\n== " .. title)
	local G, S = grid.new(X0, Z0, X1, Z1, 0.25, ground(D) :: any), grid.new(X0, Z0, X1, Z1, 0.25, solid(D) :: any)
	for _, v in vehicles or { VAN, PICKUP } do
		print(string.format(" the %s, %.1f x %.1f", v.name, v.length, v.w))
		for _, heading in noses or { 90, -90 } do
			for _, leaving in { false, true } do
				for _, east in { true, false } do
					local r, level
					for _, l in LEVELS do
						r = search(v, D, G, S, leaving, heading, east, l[1], l[2])
						level = l
						if r then break end
					end
					local what = string.format("parked nose %s, %s, heading %s", heading > 0 and "south" or "north", leaving and "driving out" or "driving in",
						east and "east (the near lane)" or "west (the far lane)")
					if r then
						print(string.format("  %s %s: %d change%s of gear, %.1f kept from cars and walls", level[1] >= 0.5 and "yes  " or "TIGHT", what, r.shifts, r.shifts == 1 and "" or "s", level[1]))
					else
						print("  NO    " .. what)
					end
				end
			end
		end
	end
end

-- Parked nose north and driving out in one go is also backing in from the road in one go: the same path the other way.
check(DRAWN, "as drawn (picture 49): six stalls taken")

local DROP = { -136.7, -129.3, -741.5, -725.6, "the drop-off car" }
local FIVE = { drive = { -125, -109 }, mouth = 4, bay = { -132, -121, -718, -696 }, west = 0, also = { DROP } }
check(with(FIVE), "A: the drive 16 wide, its corners cut 4, the bay 6 further south, one drop-off stall along the daycare's walk (five stalls)")
do
	local t = table.clone(FIVE)
	t.bay = { -137, -128.5, -742, -724 }
	t.also = { { -130.9, -122.1, -717.5, -697.6, "the van in its bay" } }
	check(with(t), "A: the drop-off car's own way in and out, a van standing in the bay", { SUV })
end

local function moved(x)
	local out = {}
	for k = 0, 1 do
		local z = -742 + 9 * k + 4.5
		table.insert(out, { x, x + CAR.len, z - CAR.w / 2, z + CAR.w / 2, `drop-off car {k + 1}` })
	end
	return out
end
check(with({ drive = { -125, -109 }, mouth = 4, bay = { -121, -110.9, -718, -696 }, west = 0, also = moved(-138.5) }),
	"B: six stalls kept; the bay at the end of the drive, the two drop-off cars 2.5 nearer the daycare", nil, { -90 })
