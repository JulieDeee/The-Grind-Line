--!strict
-- Clearance checks for the academy layout (academy-layout.luau) with the truck simulator
-- (truck-sim.luau). Run from the project folder:
--   lune run tools/westbridge-plan/academy-check
-- Each move is searched for its clearest path; "clear" is the smallest gap from the vehicle's body
-- to anything solid (buildings, columns, fences, parked or docked vehicles, kerbs), in studs.
-- Painted markings (the pad, the lanes) are not obstacles. Planning only: nothing is changed.

local sim = require("./truck-sim")
local L = require("./academy-layout")
local V = sim.vehicles
local pi = math.pi

type Rect = { x0: number, x1: number, z0: number, z1: number, name: string? }
local function R(x0: number, x1: number, z0: number, z1: number, name: string): Rect
	return { x0 = math.min(x0, x1), x1 = math.max(x0, x1), z0 = math.min(z0, z1), z1 = math.max(z0, z1), name = name }
end

-- Fixed things in and around the yard
local function solids(extra: { Rect }?): { Rect }
	local s = {
		R(L.ACAD.x0, L.ACAD.x1, L.ACAD.z0, L.WH.z1, "the academy and warehouse building"),
		R(L.WH.x1, L.FENCE, L.LOT_FENCE - 2, L.LOT_FENCE, "the car park fence"),
		R(L.FENCE, L.WALK.x1, L.LOT_FENCE, L.GATE2.z0, "the fence north of gate 2"),
		R(L.FENCE, L.WALK.x1, L.GATE2.z1, L.SITE.z1, "the fence south of gate 2"),
		R(L.PLANT.x0, L.PLANT.x1, L.SITE.z0, L.SITE.z1, "the west fence and planting"),
		R(L.SITE.x0, L.WALK.x1, L.SITE.z1, L.SITE.z1 + 4, "the south fence"),
		R(L.DECK.x0, L.DECK.x1, L.DECK.z0, L.DECK.z1, "the securement deck"),
		R(-601, -599, L.SECURE.z0, L.SECURE.z1, "the securement gear racks"),
	}
	-- the inspection canopy's columns, both sides, every 30
	for _, z in { L.INSPECT.z0, L.INSPECT.z0 + 30, L.INSPECT.z1 } do
		table.insert(s, R(L.INSPECT.x0 - 1, L.INSPECT.x0, z - 0.5, z + 0.5, "an inspection canopy column"))
		table.insert(s, R(L.INSPECT.x1, L.INSPECT.x1 + 1, z - 0.5, z + 0.5, "an inspection canopy column"))
	end
	-- the fleet shed's columns at the bay dividers (front row)
	for _, b in L.BAYS do
		table.insert(s, R(b.x0 - 0.5, b.x0 + 0.5, L.SHED.z0, L.SHED.z0 + 1, "a shed column"))
	end
	table.insert(s, R(L.SHED.x1 - 0.5, L.SHED.x1 + 0.5, L.SHED.z0, L.SHED.z0 + 1, "a shed column"))
	if extra then
		for _, e in extra do table.insert(s, e) end
	end
	return s
end

-- Paving: the yard, gate 2, the Loop and Commerce Way
local paved = {
	R(L.PAVE.x0, L.PAVE.x1, L.LOT_FENCE, L.SITE.z1, "the yard"),
	R(L.FENCE, L.WALK.x1, L.GATE2.z0, L.GATE2.z1, "gate 2"),
	R(-594, -572, -1000, -451, "the Loop"),
	R(-594, 594, -786, -754, "Commerce Way"),
}
local roadKerbs = {
	R(-572, -412, -754, -749, "Commerce Way's south sidewalk"),
	R(-572, -412, -791, -786, "Commerce Way's north sidewalk"),
}

local function docked(key: string, x: number, name: string): Rect
	local v = V[key]
	return R(x - v.w / 2, x + v.w / 2, L.DOCK_FACE, L.DOCK_FACE + v.length, name)
end
local bothDocks = { docked("pup", L.DOCKS[1], "the tractor-trailer at dock 1"), docked("pup", L.DOCKS[2], "the tractor-trailer at dock 2") }

local function both(a: { Rect }, b: { Rect }): { Rect }
	local out = table.clone(a)
	for _, m in b do table.insert(out, m) end
	return out
end

local function fmt(c: number?): string
	return if c then string.format("clear %4.1f", c) else "does NOT fit"
end
local function line(what: string, v: any, c: number?, note: string)
	print(string.format("  %-44s %-34s %s  %s", what, v.name, fmt(c), note))
end

-- A steady turn of `deg` degrees at a fraction of full lock (dir "L" or "R")
local function arc(v: any, dir: string, deg: number, frac: number): any
	local d = v.steer * frac
	local len = math.rad(deg) * v.wb / math.tan(d)
	return { d = len, steer = (if dir == "L" then -1 else 1) * math.deg(d) }
end

local best: { [string]: any } = {}

---------------------------------------------------------------------------------------------------
print("1. In at gate 2 from Commerce Way, straight into the inspection bay (both docks occupied)")
for _, key in { "van", "box", "pup", "city", "wb62" } do
	local v = V[key]
	local obs = both(solids(bothDocks), roadKerbs)
	local found
	for zin = -779, -773, 1 do
		for xt = -560, -620, -1 do
			local poses = sim.run(v, sim.pose(-470, zin, 180), { { d = -470 - xt + 1e-4 }, { turn = "L", to = 90 }, { align = 60 }, { d = 40 } }, 1)
			local xe = poses[#poses].x
			if math.abs(xe - (L.INSPECT.x0 + L.INSPECT.x1) / 2) <= 1.5 then
				local c, what, out = sim.check(v, poses, obs, paved, 1.5)
				if out == 0 and (not found or c > found.c) then found = { c = c, what = what, xt = xt, poses = poses } end
			end
		end
	end
	if found then best["in_" .. key] = found end
	line("gate 2 in, into the inspection bay", v, found and found.c, found and ("nearest: " .. found.what) or "")
end
for _, key in { "van", "box", "pup", "city" } do
	local v = V[key]
	line("through the inspection bay (20 wide)", v, (L.INSPECT.x1 - L.INSPECT.x0 - v.w) / 2 - 1, "each side, to the columns")
end

---------------------------------------------------------------------------------------------------
print("2. Backing into each fleet bay: arriving heading west (sight side), the other bays full")
local shedParked = {}
for _, b in L.BAYS do
	local v = V[b.key]
	local cx = (b.x0 + b.x1) / 2
	table.insert(shedParked, R(cx - v.w / 2, cx + v.w / 2, L.SHED.z1 - 3 - v.length, L.SHED.z1 - 3, "the " .. b.label .. " parked"))
end
for bi, b in L.BAYS do
	local v = V[b.key]
	local others = {}
	for bj in L.BAYS do
		if bj ~= bi then table.insert(others, shedParked[bj]) end
	end
	local obs = solids(others)
	local cx = (b.x0 + b.x1) / 2
	local found
	-- the set-up before backing: square across the apron (90) or at an angle (60, 45), as drivers do
	for _, dir in { "L", "R" } do
		for _, ang in { 90, 60, 45 } do
			for _, frac in { 1, 0.85, 0.7 } do
				for a = 0, 60, 2 do
					local start = sim.poseFromRear(v, cx, L.SHED.z1 - 3, -90)
					local poses = sim.run(v, start, { { d = a + 1e-4 }, arc(v, dir, ang, frac), { d = 6 } }, 1)
					local c, what, out = sim.check(v, poses, obs, paved, 1.5)
					if out == 0 and c >= 1.5 then
						local _, _, z0, _ = sim.extent(v, poses)
						local depth = L.SHED.z0 - z0
						local sight = (dir == "L") -- heading west when backing: the driver's side faces the bay
						local score = (if sight then 1000 else 0) + ang - depth / 10
						if not found or score > found.score then
							found = { c = c, what = what, depth = depth, poses = poses, sight = sight, score = score, ang = ang }
						end
					end
				end
			end
		end
	end
	if found then best["bay" .. bi] = found end
	line("bay " .. bi .. " (" .. b.label .. ")", v, found and found.c, found and string.format("%s, set up at %d degrees; needs %.0f of yard in front of the shed", found.sight and "sight side" or "blind side", found.ang, found.depth) or "")
end

---------------------------------------------------------------------------------------------------
print("3. Out: north up the return lane, right at the court, out of gate 2 (both docks occupied)")
for _, key in { "van", "box", "pup", "city", "wb62" } do
	local v = V[key]
	local obs = both(solids(bothDocks), roadKerbs)
	local found
	for xs = L.RETURN.x0 + v.w / 2, L.RETURN.x1 - v.w / 2, 1 do
		for zt = -700, -760, -1 do
			local poses = sim.run(v, sim.pose(xs, -600, -90), { { d = -600 - zt + 1e-4 }, { turn = "R", to = 0 }, { align = 100 }, { d = 40 } }, 1)
			local zend = poses[#poses].z
			if zend >= -767 and zend <= -761 then
				local c, what, out = sim.check(v, poses, obs, paved, 1.5)
				if out == 0 and (not found or c > found.c) then found = { c = c, what = what, xs = xs, zt = zt, poses = poses } end
			end
		end
	end
	if found then best["out_" .. key] = found end
	line("return lane to gate 2, into the eastbound lane", v, found and found.c, found and string.format("nearest: %s (lane position x %.0f)", found.what, found.xs) or "")
end

---------------------------------------------------------------------------------------------------
print("4. Alley docking at each dock, sight side (checked by pulling out; the other dock occupied)")
for _, key in { "box", "pup", "city", "wb62" } do
	local v = V[key]
	for di, dx in L.DOCKS do
		local obs = solids({ bothDocks[3 - di] })
		local found
		for _, frac in { 1, 0.85, 0.7, 0.55 } do
			for a = 0, 80, 2 do
				local start = sim.poseFromRear(v, dx, L.DOCK_FACE + 1.6, 90)
				local poses = sim.run(v, start, { { d = a + 1e-4 }, arc(v, "L", 90, frac), { d = 6 } }, 1)
				local c, what, out = sim.check(v, poses, obs, paved, 1.5)
				if out == 0 and c >= 1.5 then
					local _, _, _, z1 = sim.extent(v, poses)
					local depth = z1 - L.DOCK_FACE
					if not found or depth < found.depth then found = { c = c, what = what, depth = depth, poses = poses, frac = frac, a = a } end
				end
			end
		end
		if found then best[string.format("dock%d_%s", di, key)] = found end
		line(string.format("dock %d", di), v, found and found.c, found and string.format("nearest: %s; uses %.0f of yard in front of the dock", found.what, found.depth) or "")
	end
end
for _, key in { "box", "pup", "city" } do
	local v = V[key]
	local x = L.DOCKS[2]
	local obs = solids({ bothDocks[1] })
	local found
	for _, frac in { 1, 0.85, 0.7, 0.55 } do
		for a = 0, 80, 2 do
			local start = sim.poseFromRear(v, x, L.DOCK_FACE + 1.6, 90)
			local poses = sim.run(v, start, { { d = a + 1e-4 }, arc(v, "R", 90, frac), { d = 6 } }, 1)
			local c, _, out = sim.check(v, poses, obs, paved, 1.5)
			if out == 0 and c >= 1.5 then found = true end
		end
	end
	line("dock 2, blind side (from the west)", v, if found then 1.5 else nil, if found then "possible" else "practised on the pad instead")
end

---------------------------------------------------------------------------------------------------
print("5. Skills pad: straight-line backing in the alley, and offset backing into the next lane")
for _, key in { "van", "box", "pup", "city" } do
	local v = V[key]
	line("straight-line backing, 14-wide alley", v, (14 - v.w) / 2, "each side, to the cones")
end
local padArea = { R(L.PAD.x0, L.PAD.x1, L.PAD.z0, L.PAD.z1, "the pad") }
local padWalls = { R(L.PLANT.x0, L.PLANT.x1, L.SITE.z0, L.SITE.z1, "the west fence and planting") }
local function angDeg(a: number): number
	return math.abs(math.deg((a + pi) % (2 * pi) - pi))
end
for _, key in { "van", "box", "pup", "city", "wb62" } do
	local v = V[key]
	local ax = (L.ALLEY.x0 + L.ALLEY.x1) / 2
	local found
	-- pulling forward out of the offset lane into the alley's line is backing from the alley into
	-- the offset lane, reversed: two equal and opposite steady arcs, then straight until the vehicle
	-- is straight in the alley's line (the trailer within 2 degrees, as an examiner would accept)
	local ox = (L.OFFSET.x0 + L.OFFSET.x1) / 2
	for _, frac in { 1, 0.85, 0.7, 0.55 } do
		local dg = math.deg(v.steer * frac)
		for s1 = 4, 70, 0.5 do
			local start = sim.poseFromRear(v, ox, L.OFFSET.z1, -90)
			local poses = sim.run(v, start, { { d = s1, steer = -dg }, { d = s1, steer = dg } }, 1)
			local s = poses[#poses]
			for k = 0, 80, 1 do
				local more = sim.run(v, s, { { d = k + 1e-4 } }, 1)
				local l = more[#more]
				local trailerOk = (not v.wb2) or angDeg(l.th - l.ph) < 2
				if trailerOk and math.abs(l.x - ax) <= 1 then
					local all = table.clone(poses)
					for _, q in more do table.insert(all, q) end
					local c, _, out = sim.check(v, all, padWalls, padArea, 1.5)
					if out == 0 and c >= 1.5 then
						local _, _, z0, _ = sim.extent(v, all)
						local used = L.OFFSET.z1 - z0
						if not found or used < found.used then found = { used = used, c = c, poses = all, frac = frac, s1 = s1 } end
					end
					break
				end
			end
		end
	end
	if found then best["offset_" .. key] = found end
	print(string.format("  %-44s %-34s %s", "offset backing, alley to the next lane", v.name, found and string.format("fits: uses %.0f of the lanes' %d length", found.used, L.OFFSET.z1 - L.PAD.z0) or "does NOT fit the pad"))
end

---------------------------------------------------------------------------------------------------
print("6. U-turn on the open yard (not part of the normal loop), width needed out of 97")
for _, key in { "van", "box", "pup", "city", "wb62", "wb67" } do
	local v = V[key]
	local poses = sim.run(v, sim.pose(0, 0, 90), { { turn = "R", to = 270 }, { align = 80 } }, 1)
	local x0, x1 = sim.extent(v, poses)
	print(string.format("  %-44s %-34s %5.1f wide", "full-lock U-turn", v.name, x1 - x0))
	best["uturn_" .. key] = x1 - x0
end

---------------------------------------------------------------------------------------------------
print("7. On the road: Commerce Park's junctions as they are today (square corners, no kerb returns)")
local asphalt = {
	R(-594, 594, -786, -754, "Commerce Way"), R(-594, 594, -451, -419, "Gateway Drive"),
	R(-594, -572, -1029, -451, "the Loop"), R(-412, -388, -856, -451, "the Service Road"),
	R(L.FENCE, -594, L.GATE2.z0, L.GATE2.z1, "gate 2"), R(L.PAVE.x0, L.PAVE.x1, L.LOT_FENCE, L.SITE.z1, "the yard"),
}
local kerbs = {
	R(-572, -412, -754, -749, "Commerce Way's south sidewalk"), R(-572, -412, -791, -786, "Commerce Way's north sidewalk"),
	R(-388, -200, -754, -749, "Commerce Way's south sidewalk (east)"), R(-388, -200, -791, -786, "Commerce Way's north sidewalk (east)"),
	R(-572, -412, -456, -451, "Gateway Drive's north sidewalk"), R(-388, -200, -456, -451, "Gateway Drive's north sidewalk (east)"),
	R(-572, -412, -419, -414, "Gateway Drive's south sidewalk"),
}
-- name; start (rear axle x, z, heading); which axis the lateral offset moves; turn; end lane
local turns = {
	{ "Commerce Way east, right onto the Service Road", { -520, -764, 0 }, "z", "R", 90, "x", { -412, -400 } },
	{ "the Service Road south, right onto Gateway Drive", { -406, -560, 90 }, "x", "R", 180, "z", { -451, -435 } },
	{ "Gateway Drive west, right onto the Loop", { -470, -441, 180 }, "z", "R", 270, "x", { -583, -572 } },
	{ "the Loop north, left into gate 2", { -577.5, -660, 270 }, "x", "L", 180, "z", { -784, -770 } },
	{ "Commerce Way west, left onto the Service Road", { -330, -776, 180 }, "z", "L", 90, "x", { -412, -400 } },
}
for _, key in { "van", "box", "pup", "city", "wb62" } do
	local v = V[key]
	for ti, t in turns do
		local name, s0, lat, dir, h1, eaxis, elane = t[1], t[2], t[3], t[4], t[5], t[6], t[7]
		local found
		for off = -16, 16, 1 do
			for tp = 0, 200, 2 do
				local start = if lat == "z" then sim.pose(s0[1], s0[2] + off, s0[3]) else sim.pose(s0[1] + off, s0[2], s0[3])
				local poses = sim.run(v, start, { { d = tp + 1e-4 }, { turn = dir, to = h1 }, { align = 120 }, { d = 20 } }, 1)
				local last = poses[#poses]
				local e = if eaxis == "x" then last.x else last.z
				if e >= elane[1] and e <= elane[2] then
					local c, what, out = sim.check(v, poses, kerbs, asphalt, 1.5)
					if out == 0 and (not found or c > found.c) then found = { c = c, what = what } end
				end
			end
		end
		best[string.format("road_%s_%d", key, ti)] = if found then found.c else false
		line(name, v, found and found.c, if found then "" else "runs over the corner")
	end
end

return best
