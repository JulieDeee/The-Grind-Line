--!nocheck
-- (FOR PLANNING, Milestone 12.3f, before construction, 2026-12-17) Junction Freight & Parcel, site 10:
-- the operational checks you asked for when you approved the concept, on the layout as it will be
-- built (logistics-plan.luau, P.BUILD). Planning only: nothing in the game reads this. The same
-- movements are checked again in Studio once it's built (junction-studio-checks.luau).
--   lune run tools/westbridge-plan/junction-checks
-- 1. Trucks, with the real vehicles' sizes (the as-built models) and the planning sizes (a little
--    larger, the safe side): every dock backed onto with trucks at all the other docks; the truck
--    well's walls are obstacles; every body stays on the court (off the Service Road, the corner,
--    the courier lane across the court's north end, the planted strip and the sidewalk).
-- 2. Sawyer's shared strip: where Junction's trucks and Sawyer's need the same paving.
-- 3. Forklifts (forklift-sim): a pallet into and out of every rack slot from the 16-wide aisle with
--    the neighbouring slots full; into every dock door from the dock aisle, both ways; into the rack
--    aisle and both staging lanes; to its parking bay. Every run is checked against the racks,
--    walls, staged pallets and parked equipment, and must stay out of the areas for people.
local sim = require("./truck-sim")
local FS = require("./forklift-sim")
local P = require("./logistics-plan")
local B = P.BUILD
local rad, deg = math.rad, math.deg

local function R(x0, x1, z0, z1, name) return { x0 = math.min(x0, x1), x1 = math.max(x0, x1), z0 = math.min(z0, z1), z1 = math.max(z0, z1), name = name } end
local out = {}
local function say(f, ...) table.insert(out, string.format(f, ...)) print(out[#out]) end

----------------------------------------------------------------------------------------------------
-- 1. Trucks
----------------------------------------------------------------------------------------------------
local FACE, BUMP = P.FACE, 1.6
local W = B.WELL
-- the court: open to the arm from the courier lane (z -860) down to the corner; south of z -806 only
-- east of the corner's curve (x -368), so no truck backs over the corner or the crosswalk
local court = { R(P.COURT.x0, FACE, P.COURT.z0, -806, "the court"), R(-368, FACE, -806, P.COURT.z1, "the court, east of the corner") }
local wellWalls = { R(W.x0, FACE, W.zN - 1, W.zN, "the well's north wall"), R(W.x0, FACE, W.zS, W.zS + 1, "the well's south wall"),
	R(B.DRIVERSTEPS.x0, B.DRIVERSTEPS.x1, B.DRIVERSTEPS.z0, B.DRIVERSTEPS.z1, "the drivers' steps") }
local function arc(v, dir, ang, frac)
	local k = frac * math.tan(v.steer) / v.wb
	return { d = rad(ang) / k, steer = (if dir == "L" then -1 else 1) * deg(math.atan(k * v.wb)) }
end
local function backIn(v, z, side, obs)
	local best
	for _, ang in { 90, 75, 60, 45 } do
		for _, frac in { 1, 0.85, 0.7, 0.55 } do
			for a = 0, 60, 2 do
				local start = sim.poseFromRear(v, FACE - BUMP, z, 180)
				local poses = sim.run(v, start, { { d = a + 1e-4 }, arc(v, side, ang, frac), { d = 2 } }, 1)
				local c, what, n = sim.check(v, poses, obs, court, 1.5)
				if n == 0 and c >= 1.5 then
					local x0, x1, z0, z1 = sim.extent(v, poses)
					if not best or x0 > best.x0 then best = { x0 = x0, z0 = z0, z1 = z1, c = c, what = what, ang = ang } end
				end
			end
		end
	end
	return best
end
local reachW = math.huge -- the furthest west any Junction truck goes (Sawyer's strip)
local sets = {
	{ "the real vehicles (as built)", { box = sim.models.box, pup = sim.models.pup } },
	{ "the planning sizes (larger)", { box = require("./truck-sim").vehicles.box, pup = require("./truck-sim").vehicles.pup } },
}
local allFit = true
for _, set in sets do
	say("TRUCKS, %s: the court %d deep from the dock face to the arm; the well's walls at z %d and %d", set[1], FACE - P.COURT.x0, W.zN, W.zS)
	for _, vk in { "box", "pup" } do
		local v = set[2][vk]
		for i, d in B.DOCKS do
			local obs = { R(FACE, FACE + 80, -900, -780, "the hub") }
			for _, w in wellWalls do table.insert(obs, w) end
			for j, e in B.DOCKS do
				if j ~= i then table.insert(obs, R(FACE - BUMP - v.length, FACE, e.z - v.w / 2, e.z + v.w / 2, "the truck at dock " .. e.n)) end
			end
			local line = string.format("  %s, dock %d (z %d), trucks at the other three:", v.name, d.n, d.z)
			local any = false
			for _, side in { "L", "R" } do
				local b = backIn(v, d.z, side, obs)
				if b then
					any = true
					reachW = math.min(reachW, b.x0)
					line ..= string.format(" %s side fits (set up at %d deg, reaches %.0f from the dock face, z %.0f..%.0f, %.1f clear of %s);",
						if side == "L" then "driver's" else "mirror", b.ang, FACE - b.x0, b.z0, b.z1, b.c, b.what)
				else
					line ..= string.format(" %s side doesn't fit;", if side == "L" then "driver's" else "mirror")
				end
			end
			if not any then allFit = false end
			say("%s", line)
		end
	end
end
for _, vk in { "van", "box", "pup" } do
	local v = sim.models[vk]
	say("  docked, the %s reaches %.1f from the dock face (to x %.1f)", v.name, BUMP + v.length, FACE - BUMP - v.length)
end

----------------------------------------------------------------------------------------------------
-- 2. Sawyer's shared strip
----------------------------------------------------------------------------------------------------
-- Sawyer's trucks back into its well across the arm and swing up to 28 over site 10's ground
-- (x -388..-360; Sawyer's checks, box trucks setting the 28). Junction's docked trucks and its staged
-- freight never reach it; its trucks only cross it while setting up to back in.
local SAW = R(-388, -360, P.COURT.z0, P.COURT.z1, "Sawyer's swing strip")
say("SAWYER: its trucks swing over x %d..%d of the court; Junction's docked trucks reach x %.1f at most (the pup), so a docked truck at either business never blocks the other", SAW.x0, SAW.x1, FACE - BUMP - sim.models.pup.length)
say("  while setting up, Junction's trucks reach x %.0f: they share the strip with Sawyer's for those few seconds, so one truck manoeuvres there at a time (the other waits on the arm or in its dock)", reachW)

----------------------------------------------------------------------------------------------------
-- 3. Forklifts
----------------------------------------------------------------------------------------------------
local RK = B.RACKS
local LD = FS.LOAD
local FL = FS.FL
local GOOD = 0.5 -- the least clearance for a moving forklift (the academy's)
local function cat(...)
	local t = {}
	for _, l in { ... } do for _, r in l do table.insert(t, r) end end
	return t
end
-- the walls (and the dock face between the doors)
local walls = {
	R(B.IN.x0 - 1, B.IN.x1 + 1, B.IN.z0 - 1, B.IN.z0, "the north wall"),
	R(B.IN.x0 - 1, B.IN.x1 + 1, B.IN.z1, B.IN.z1 + 1, "the south wall"),
}
do
	local edges = { B.IN.z0 }
	for _, d in B.DOCKS do table.insert(edges, d.z - B.DOOR) table.insert(edges, d.z + B.DOOR) end
	table.insert(edges, B.IN.z1)
	for k = 1, #edges, 2 do
		if edges[k + 1] - edges[k] > 0.01 then table.insert(walls, R(B.IN.x0 - 1, B.IN.x0, edges[k], edges[k + 1], "the dock wall")) end
	end
end
local rowN, rowS = RK.rows[1], RK.rows[2]
local LOADONLY = { load = true, forks = true }
local BODYONLY = { body = true }
-- a rack row as one block (what the forklift swings past), or as its uprights and stored pallets
-- (what the forks and the load go in among: the body stops at the rack's face)
local rowBlock
rowBlock = function(row, parts)
	local r = R(RK.x0 - 0.2, RK.x1 + 0.2, row.z0, row.z1, "rack row " .. row.n)
	r.parts = parts
	return { r }
end
local function rowInside(row, openSlot)
	local t = {}
	for i = 0, (RK.x1 - RK.x0) / RK.bay do
		local x = RK.x0 + i * RK.bay
		local r = R(x - 0.2, x + 0.2, row.z0, row.z1, "an upright of rack row " .. row.n)
		r.parts = LOADONLY
		table.insert(t, r)
	end
	for _, sx in RK.slots do
		if sx ~= openSlot then
			-- stored pallets sit 0.2 off the rack's back, their fronts flush with its face
			local r = if row.n == "N" then R(sx - LD.across / 2, sx + LD.across / 2, row.z0 + 0.2, row.z1, "the next pallet in row N") else R(sx - LD.across / 2, sx + LD.across / 2, row.z0, row.z1 - 0.2, "the next pallet in row S")
			r.parts = LOADONLY
			table.insert(t, r)
		end
	end
	return t
end
local barrier = R(B.RACKAISLE.x1, B.RACKAISLE.x1 + 0.4, B.RACKAISLE.z0, B.RACKAISLE.z1, "the guard rail at the aisle's end")
local lanes = { { name = "dock 3's outbound lane", r = B.STAGING[1], dock = 3 }, { name = "the receiving lane", r = B.RECEIVING }, { name = "dock 4's outbound lane", r = B.STAGING[2], dock = 4 } }
local staged = {}
for _, l in lanes do
	-- each lane's row of pallets, leaving its first 4 free for the next set-down or pick
	local s, zc = l.r, (l.r.z0 + l.r.z1) / 2
	table.insert(staged, R(s.x0 + 4, s.x1, zc - LD.across / 2, zc + LD.across / 2, "the pallets in " .. l.name))
end
local parkedFork = R(B.FORKBAY.x1 - 0.5 - (FL.rear + FL.mast + FL.forks), B.FORKBAY.x1 - 0.5, -810.85, -806.95, "the parked forklift")
local fixed = {}
for k, j in B.JACKS do table.insert(fixed, R(j.x0, j.x1, j.z0, j.z1, "the parked pallet jack " .. k)) end
-- where people work (forklifts never go there): the induction line, the parcel floor, the office
local people = {
	R(B.INDUCTION.x0, B.INDUCTION.x1, B.INDUCTION.z0, B.INDUCTION.z1, "the induction line"),
	R(B.PARCEL.x0, B.PARCEL.x1, B.PARCEL.z0, B.PARCEL.z1, "the parcel floor"),
	R(P.OFFICE.x0, P.OFFICE.x1, P.OFFICE.z0, P.OFFICE.z1, "the office"),
	R(B.SOUTHWALK.x0, B.SOUTHWALK.x1, B.SOUTHWALK.z0 - 0.3, B.SOUTHWALK.z1, "the south walkway (and its rail)"),
	R(B.CHECKWALK.x0 - 0.3, B.CHECKWALK.x1, B.CHECKWALK.z0, B.CHECKWALK.z1, "the checker's aisle (and its rail)"),
	R(B.DOCKOFFICE.x0, B.DOCKOFFICE.x1, B.DOCKOFFICE.z0, B.DOCKOFFICE.z1, "the drivers' room"),
}
local crossing = R(B.CROSSING.x0, B.CROSSING.x1, B.CROSSING.z0, B.CROSSING.z1, "the crossing")
local dockAisle = R(B.LEVELERS.x0, B.DOCKAISLE.x1, B.IN.z0, B.IN.z1, "the dock aisle")
local rackAisle = R(B.RACKAISLE.x0, B.RACKAISLE.x1, B.RACKAISLE.z0, B.RACKAISLE.z1, "the rack aisle")
local function trailer(d) return R(FACE - 30, FACE + 0.01, d.z - 3.9, d.z + 3.9, "the trailer at dock " .. d.n) end
local function doorway(d) return R(FACE - 0.01, B.IN.x0 + 0.01, d.z - B.DOOR, d.z + B.DOOR, "dock " .. d.n .. "'s doorway") end
local function intoPeople(poses, loaded)
	local worst, what = 0, nil
	for _, r in people do
		local dd = FS.crosses(poses, loaded, r)
		if dd > worst then worst, what = dd, r.name end
	end
	return worst, what
end
-- runs a candidate: its least clearance (or nil if it leaves the forklift's areas or goes where people work)
local function try(poses, loaded, obs, zone, reach)
	local c, what, stray = FS.check(poses, loaded, obs, zone, reach)
	if stray >= 0.01 then return nil end
	if intoPeople(poses, loaded) >= 0.01 then return nil end
	return c, what
end
local allOk = true
local results = {}
local function verdict(name, c, what, extra)
	local ok = c ~= nil and c >= GOOD
	if not ok then allOk = false end
	table.insert(results, { name = name, ok = ok, c = c })
	say("  %s: %s%s", name, if c then string.format("%.2f clear (%s)", c, what) else "no way found", extra or "")
end

say("FORKLIFTS (the shared forklift, %.1f wide, %.1f long with its forks, turning about a point %.1f out on its drive axle; a pallet %.1f across and %.1f along the forks; at least %.1f clear when moving)", FL.w, FL.rear + FL.mast + FL.forks, FL.pivot, LD.across, LD.along, GOOD)
say("  the rack aisle is %.1f wide between the rack faces; %d bays of %d in each row, %d levels (pallets at %s above the floor)", rowS.face - rowN.face, (RK.x1 - RK.x0) / RK.bay, RK.bay, #RK.levels, table.concat(RK.levels, ", "))

-- 3a. Every rack slot: along the aisle heading east, a quarter turn towards the rack, then straight in
-- until the pallet's front is 0.2 off the rack's back (the mast at the rack's face); the turn must be
-- finished, clear of both rows, before the pallet goes in. Taking a pallet out is the same in reverse.
-- The same plan serves every level (the pallet is lifted before it goes in).
local slotMin = math.huge
for _, row in { rowN, rowS } do
	local north = row.n == "N"
	for _, sx in RK.slots do
		local best
		for k = 0, 60 do
			local zt = if north then row.face + 3 + k * 0.2 else row.face - 3 - k * 0.2 -- the axle when the turn ends
			local xs = sx - FL.pivot
			local zs = if north then zt + FL.pivot else zt - FL.pivot
			local turnPoses = FS.run(FS.pose(xs - 12, zs, 0), { { d = 12 }, { turn = if north then -90 else 90 } })
			local c1, w1 = try(turnPoses, true, cat(rowBlock(rowN), rowBlock(rowS), { barrier }, walls), { rackAisle, dockAisle }, nil)
			if c1 then
				local last = turnPoses[#turnPoses]
				local push = math.abs(zt - row.face) - FL.mast
				local pushPoses = FS.run(last, { { d = push } })
				local slot = R(sx - 3, sx + 3, row.z0, row.z1, "the slot")
				local c2, w2 = try(pushPoses, true, cat(rowInside(row, sx), walls), { rackAisle }, { slot })
				if c2 and (not best or c1 > best.c1 + 1e-6 or (math.abs(c1 - best.c1) < 1e-6 and c2 > best.c2)) then
					best = { c1 = c1, w1 = w1, c2 = c2, w2 = w2 }
				end
			end
		end
		if best then
			slotMin = math.min(slotMin, best.c1, best.c2)
			verdict(string.format("rack row %s, the slot at x %.1f", row.n, sx), math.min(best.c1, best.c2), if best.c1 < best.c2 then best.w1 else best.w2,
				string.format(" (the turn %.2f clear of %s; the pallet goes in %.2f clear of %s)", best.c1, best.w1, best.c2, best.w2))
		else
			verdict(string.format("rack row %s, the slot at x %.1f", row.n, sx), nil)
		end
	end
end
-- the least aisle that would do (the opposite row moved in until the turn has nothing to spare)
do
	local function fits(w)
		local opp = R(RK.x0, RK.x1, rowN.face + w, rowN.face + w + 4.2, "the opposite row")
		for _, sx in RK.slots do
			local ok = false
			for k = 0, 60 do
				local zt = rowN.face + 3 + k * 0.2
				local poses = FS.run(FS.pose(sx - FL.pivot - 12, zt + FL.pivot, 0), { { d = 12 }, { turn = -90 } })
				local c = FS.check(poses, true, cat(rowBlock(rowN), { opp, barrier }), nil, nil)
				if c >= 0 then ok = true break end
			end
			if not ok then return false end
		end
		return true
	end
	local lo, hi = 6, 16
	while hi - lo > 0.05 do
		local mid = (lo + hi) / 2
		if fits(mid) then hi = mid else lo = mid end
	end
	say("  the narrowest aisle the stacking turn fits at all (driven perfectly, nothing to spare): %.1f; built %.1f", hi, rowS.face - rowN.face)
end

-- 3b. Out of a slot and away: reverse out, a reversing quarter turn to face west, along the aisle to
-- the dock aisle and a quarter turn south (towards the lanes and docks 3-4).
for _, row in { rowN, rowS } do
	local north = row.n == "N"
	local sx = RK.slots[#RK.slots] -- the far slot (the tightest: the aisle's end)
	local best
	for _, way in { "forwards", "reversing" } do
		for k = 0, 24 do
			local s = 2 + k * 0.5
			local start = if north then FS.pose(sx, row.face + FL.mast, -90) else FS.pose(sx, row.face - FL.mast, 90)
			-- forwards: the forks end up pointing west (the counterweight swings east); reversing: they end up
			-- pointing east and it backs west down the aisle (as forklifts do with a load that blocks the view)
			local h = if way == "forwards" then (if north then -90 else 90) else (if north then 90 else -90)
			local poses = FS.run(start, { { d = -s }, { turn = h, back = true }, { d = if way == "forwards" then 4 else -4 } })
			local c, w = try(poses, true, cat(rowInside(row, sx), rowBlock(if north then rowS else rowN), { barrier }, walls), { rackAisle }, { R(sx - 3, sx + 3, row.z0, row.z1, "the slot") })
			if c and (not best or c > best.c) then best = { c = c, w = w, s = s, way = way } end
		end
	end
	verdict(string.format("out of the far slot in row %s and turned to go back along the aisle", row.n), best and best.c, best and best.w, best and string.format(" (reversing %.1f, then turning to go back %s)", best.s, best.way) or "")
end
do
	local best
	for k = 0, 30 do
		local zc = B.RACKAISLE.z0 + 4 + k * 0.25 -- along the aisle heading west, then a left turn south
		for j = 0, 14 do
			local xt = B.LEVELERS.x1 + 2 + j * 0.5 -- the axle's x when the turn ends (heading south)
			local poses = FS.run(FS.pose(xt + FL.pivot + 16, zc - FL.pivot, 180), { { d = 16 }, { turn = -90 }, { d = 6 } })
			local c, w = try(poses, true, cat(rowBlock(rowN), rowBlock(rowS), walls, fixed), { rackAisle, dockAisle }, nil)
			if c and (not best or c > best.c) then best = { c = c, w = w } end
		end
	end
	verdict("from the rack aisle into the dock aisle, turning south", best and best.c, best and best.w)
end

-- 3c. Every dock: along the dock aisle, a quarter turn to face the door, then into the trailer (the
-- forks and the load only). From the north end the forklift comes south, from the south north.
for _, d in B.DOCKS do
	local res = {}
	for _, dir in { "S", "N" } do -- heading south or north
		local best
		for j = 0, 20 do
			local xe = B.LEVELERS.x1 + 0.5 + j * 0.5 -- the axle when the turn ends, facing west
			local xs = xe + FL.pivot
			local zs = if dir == "S" then d.z - FL.pivot else d.z + FL.pivot
			-- start inside the building: the forklift's back end at least 0.5 off the end wall
			local from = if dir == "S" then math.max(zs - 10, B.IN.z0 + FL.rear + 0.5) else math.min(zs + 10, B.IN.z1 - FL.rear - 0.5)
			if (dir == "S" and from < zs) or (dir == "N" and from > zs) then
				local poses = FS.run(FS.pose(xs, from, if dir == "S" then 90 else 270), { { d = math.abs(zs - from) }, { turn = if dir == "S" then 90 else -90 }, { d = (xe - FL.mast - LD.along) - (FACE - 0.5) } })
				local c, w = try(poses, true, cat(walls, rowBlock(rowN), rowBlock(rowS), staged, fixed, { parkedFork }), { dockAisle, doorway(d) }, { trailer(d) })
				if c and (not best or c > best.c) then best = { c = c, w = w } end
			end
		end
		res[dir] = best
	end
	local function txt(b) return if b then string.format("%.2f clear (%s)", b.c, b.w) else "not possible" end
	local b = if res.S and (not res.N or res.S.c >= res.N.c) then res.S else res.N
	verdict(string.format("into dock %d (%s)", d.n, d.use), b and b.c, b and b.w, string.format(" [coming south: %s; coming north: %s]", txt(res.S), txt(res.N)))
end

-- 3d. A pallet off the inbound docks straight to the racks: reverse out of the trailer, a reversing
-- quarter turn, back along the dock aisle to the rack aisle's line, a quarter turn east into it.
for _, i in { 1, 2 } do
	local d = B.DOCKS[i]
	local zc = (B.RACKAISLE.z0 + B.RACKAISLE.z1) / 2
	local south = zc > d.z -- the aisle is south of the dock
	local best
	for k = 0, 12 do
		local r = 6 + k * 0.5 -- reversing out
		for j = -8, 8 do
			local s = math.abs(zc - d.z) + j * 0.25
			local start = FS.pose(FACE - 0.5 + FL.mast + LD.along, d.z, 180)
			local h = if south then 90 else -90
			local poses = FS.run(start, { { d = -r }, { turn = h, back = true }, { d = -s }, { turn = h }, { d = 14 } })
			local c, w = try(poses, true, cat(walls, rowBlock(rowN), rowBlock(rowS), fixed, { parkedFork }), { dockAisle, rackAisle, doorway(d) }, { trailer(d) })
			if c and (not best or c > best.c) then best = { c = c, w = w, r = r } end
		end
	end
	verdict(string.format("dock %d to the rack aisle (out of the trailer, turned, into the aisle)", d.n), best and best.c, best and best.w)
end

-- 3e. Each lane: down the dock aisle from the north, a quarter turn east, the pallet set down in the
-- lane's free end (0.6 before the pallets already there); picking one up is the same.
for _, l in lanes do
	local s = l.r
	local zc = (s.z0 + s.z1) / 2
	local best
	for j = 0, 16 do
		local xe = B.LEVELERS.x1 + 1 + j * 0.5
		local xs, zs = xe - FL.pivot, zc - FL.pivot
		local push = (s.x0 + 4 - 0.6) - (xe + FL.mast + LD.along)
		if push > 0 then
			local poses = FS.run(FS.pose(xs, zs - 10, 90), { { d = 10 }, { turn = -90 }, { d = push } })
			local c, w = try(poses, true, cat(walls, rowBlock(rowS), staged, fixed, { parkedFork }), { dockAisle, R(s.x0, s.x1, s.z0, s.z1, "the lane") }, nil)
			if c and (not best or c > best.c) then best = { c = c, w = w } end
		end
	end
	verdict("into " .. l.name, best and best.c, best and best.w)
end

-- 3f. Loading outbound (the cross-dock): a pallet picked from dock 3's or dock 4's lane, a three-point
-- turn in the dock aisle (reverse, a reversing quarter turn, a forward quarter turn), into the trailer.
for _, l in lanes do
	if not l.dock then continue end
	local d = B.DOCKS[l.dock]
	local s = l.r
	local zc = (s.z0 + s.z1) / 2
	local best
	for _, h in { 90, -90 } do
		for k = 0, 16 do
			local r = 2 + k * 0.5
			-- the shift along the aisle that lines the forklift up with the door: a reversing turn of h then a
			-- forward turn of h leaves it where it was across the aisle, so straighten by (zc - d.z)
			local shift = (zc - d.z) * (if h > 0 then 1 else -1)
			local start = FS.pose(s.x0 + 4 - 0.6 - FL.mast - LD.along, zc, 0) -- the pallet just picked from the lane's free end
			local poses = FS.run(start, { { d = -r }, { turn = h, back = true }, { d = -shift }, { turn = h }, { d = 4 } })
			local last = poses[#poses]
			if math.abs(last.z - d.z) < 0.3 then
				local more = (last.x - FL.mast - LD.along) - (FACE - 0.5)
				for _, p in FS.run(last, { { d = more } }) do table.insert(poses, p) end
				local c, w = try(poses, true, cat(walls, rowBlock(rowS), staged, fixed, { parkedFork }), { dockAisle, doorway(d), R(s.x0, s.x1, s.z0, s.z1, "the lane") }, { trailer(d) })
				if c and (not best or c > best.c) then best = { c = c, w = w } end
			end
		end
	end
	verdict(string.format("from %s into dock %d (the cross-dock)", l.name, d.n), best and best.c, best and best.w)
end

-- 3g. Parking: down the dock aisle, a quarter turn east, forwards into the bay.
do
	local best
	for j = 0, 18 do
		local xe = B.LEVELERS.x1 + 1 + j * 0.5
		for k = 0, 16 do
			local ze = -810.5 + k * 0.25
			local poses = FS.run(FS.pose(xe - FL.pivot, ze - FL.pivot - 10, 90), { { d = 10 }, { turn = -90 }, { d = (B.FORKBAY.x1 - 0.5) - (xe + FL.mast + FL.forks) } })
			local c, w = try(poses, false, cat(walls, rowBlock(rowS), staged, fixed), { dockAisle, R(B.FORKBAY.x0, B.FORKBAY.x1, B.FORKBAY.z0, B.FORKBAY.z1, "the bay") }, nil)
			if c and (not best or c > best.c) then best = { c = c, w = w } end
		end
	end
	verdict("into its parking bay (and out again, reversing)", best and best.c, best and best.w)
end

-- 3h. The crossing: forklifts going between the north and south ends of the dock aisle drive over it
-- (stopping at its lines); nothing else does, and no forklift stops on it.
say("  the crossing (people from the dock office and dock 2 to the induction line) is the only place a forklift's path meets a walkway: forklifts stop at its lines and give way")

local nOk = 0
for _, r in results do if r.ok then nOk += 1 end end
say("RESULT: trucks %s; forklift movements %d of %d pass (each at least %.1f clear, never where people work)", if allFit then "fit every dock with the others occupied" else "DON'T fit every dock", nOk, #results, GOOD)
return out
