--!nocheck
-- (2026-12-18) The warehouse corrections (docs/world/WAREHOUSE_CORRECTIONS.md), checked as built in
-- Grind Line Test, edit mode: a loaded forklift turning into the rack places, against the real parts.
-- Paste into Studio's command bar (or the MCP's execute_luau) and call
--   _G.WarehouseChecks.racks(workspace.Westbridge.CommercePark.WestbridgeProduce)  -- etc.
-- It changes nothing and returns a report. Planning only: nothing in the game reads this.
--
-- The forklift is Commerce Park's shared one, moved as in forklift-sim.luau (the same numbers and
-- turning model, copied here because Studio can't require a file from the project folder): 3.9 wide,
-- 6.3 behind the drive axle and 1.0 in front of it to the fork face, forks 3.6; it turns about a point
-- on its drive axle 0.9 out on the inner side. A pallet is carried the usual way: 3.4 across, 4.0
-- along the forks. Every place is checked: along the aisle (either way), a quarter turn towards the
-- rack that ends before the pallet reaches the rack, then straight in until the mast is at the rack
-- face. The plan is the same for every level (the pallet is lifted before it goes in), so the floor
-- level's neighbours stand for every level's.
-- Obstacles: every part that stands on the floor in the area (its bottom under 8.5 above the floor,
-- its top more than 0.15 above it): walls, equipment, staged goods, the other racks. Painted lines
-- and walkways are not obstacles (people's areas are checked separately).

local W = {}
local FL = { w = 3.9, rear = 6.3, mast = 1.0, forks = 3.6, forkW = 3.0, pivot = 0.9 }
local LOAD = { across = 3.4, along = 4.0 }
local SLOT = { w = 3.4, gap = 0.6 } -- CPKit.PALLET_STANDARD in a 9 bay: 0.6 | 3.4 | 0.6 | 3.4 | 0.6
local sin, cos, rad, sqrt, abs = math.sin, math.cos, math.rad, math.sqrt, math.abs
W.FL, W.LOAD = FL, LOAD

local function bb(p)
	local c, s = p.CFrame, p.Size
	local x0, x1, y0, y1, z0, z1 = 1e9, -1e9, 1e9, -1e9, 1e9, -1e9
	for _, sx in { -1, 1 } do for _, sy in { -1, 1 } do for _, sz in { -1, 1 } do
		local q = c * Vector3.new(sx * s.X / 2, sy * s.Y / 2, sz * s.Z / 2)
		x0 = math.min(x0, q.X) x1 = math.max(x1, q.X) y0 = math.min(y0, q.Y) y1 = math.max(y1, q.Y) z0 = math.min(z0, q.Z) z1 = math.max(z1, q.Z)
	end end end
	return x0, x1, y0, y1, z0, z1
end
W.bb = bb

-- the simulator (forklift-sim.luau), in a local frame: a along the rack run, b across it
local function pose(a, b, deg) return { x = a, z = b, th = rad(deg) } end
local function run(start, moves)
	local s = { x = start.x, z = start.z, th = start.th }
	local poses = { { x = s.x, z = s.z, th = s.th } }
	for _, mv in moves do
		if mv.d then
			local n = math.max(1, math.ceil(abs(mv.d) / 0.5))
			for _ = 1, n do
				s.x += cos(s.th) * mv.d / n
				s.z += sin(s.th) * mv.d / n
				table.insert(poses, { x = s.x, z = s.z, th = s.th })
			end
		elseif mv.turn then
			local sg = (if mv.turn > 0 then 1 else -1) * (if mv.back then -1 else 1)
			local cx = s.x + cos(s.th + sg * math.pi / 2) * FL.pivot
			local cz = s.z + sin(s.th + sg * math.pi / 2) * FL.pivot
			local n = math.max(1, math.ceil(abs(mv.turn) / 3))
			for _ = 1, n do
				local a = rad(mv.turn / n)
				local dx, dz = s.x - cx, s.z - cz
				s.x, s.z = cx + dx * cos(a) - dz * sin(a), cz + dx * sin(a) + dz * cos(a)
				s.th += a
				table.insert(poses, { x = s.x, z = s.z, th = s.th })
			end
		end
	end
	return poses
end
W.pose, W.run = pose, run
local function box(s, back, front, w)
	local ux, uz = cos(s.th), sin(s.th)
	local nx, nz = -uz, ux
	local hw = w / 2
	return {
		{ s.x + ux * front + nx * hw, s.z + uz * front + nz * hw },
		{ s.x + ux * front - nx * hw, s.z + uz * front - nz * hw },
		{ s.x - ux * back - nx * hw, s.z - uz * back - nz * hw },
		{ s.x - ux * back + nx * hw, s.z - uz * back + nz * hw },
	}
end
local function bodies(s, loaded, load)
	local out = { body = box(s, FL.rear, FL.mast, FL.w), forks = box(s, -FL.mast, FL.mast + FL.forks, FL.forkW) }
	if loaded then
		load = load or LOAD
		out.load = box(s, -FL.mast, FL.mast + load.along, load.across)
	end
	return out
end
local function perimeter(poly, gap)
	local pts = {}
	for i = 1, #poly do
		local a, b = poly[i], poly[i % #poly + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local n = math.max(1, math.ceil(sqrt(dx * dx + dz * dz) / gap))
		for j = 0, n - 1 do table.insert(pts, { a[1] + dx * j / n, a[2] + dz * j / n }) end
	end
	return pts
end
local function dist(px, pz, r)
	local dx = math.max(r.x0 - px, 0, px - r.x1)
	local dz = math.max(r.z0 - pz, 0, pz - r.z1)
	if dx == 0 and dz == 0 then return -math.min(px - r.x0, r.x1 - px, pz - r.z0, r.z1 - pz) end
	return sqrt(dx * dx + dz * dz)
end
-- the least clearance from the forklift (body, forks, load) to the obstacles over the poses; only
-- obstacles within `near` of the movement are looked at (clearances over `near` show as `near`)
local function check(poses, loaded, obs, load, near)
	near = near or 4
	local X0, X1, Z0, Z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, s in poses do
		for _, poly in bodies(s, loaded, load) do
			for _, p in poly do X0 = math.min(X0, p[1]) X1 = math.max(X1, p[1]) Z0 = math.min(Z0, p[2]) Z1 = math.max(Z1, p[2]) end
		end
	end
	local close = {}
	for _, r in obs do
		if r.x1 > X0 - near and r.x0 < X1 + near and r.z1 > Z0 - near and r.z0 < Z1 + near then table.insert(close, r) end
	end
	local minC, what = near, "nothing within " .. near
	for _, s in poses do
		for part, poly in bodies(s, loaded, load) do
			for _, p in perimeter(poly, 0.5) do
				for _, r in close do
					local d = dist(p[1], p[2], r)
					if d < minC then minC, what = d, part .. " to " .. r.name end
				end
			end
		end
	end
	return minC, what
end
W.check = check
-- how deep the movement goes into a rectangle (a walkway); 0 if it stays out
local function crosses(poses, loaded, r, load)
	local deepest = 0
	for _, s in poses do
		for _, poly in bodies(s, loaded, load) do
			for _, p in perimeter(poly, 0.5) do
				local d = dist(p[1], p[2], r)
				if d < 0 and -d > deepest then deepest = -d end
			end
		end
	end
	return deepest
end
W.crosses = crosses

local function R(x0, x1, z0, z1, name) return { x0 = math.min(x0, x1), x1 = math.max(x0, x1), z0 = math.min(z0, z1), z1 = math.max(z0, z1), name = name } end
W.R = R
local function swap(r) return { x0 = r.z0, x1 = r.z1, z0 = r.x0, z1 = r.x1, name = r.name } end

-- the parts standing on the floor in a world rectangle, as world rectangles (racks and the working
-- forklift apart, and the landscaping outside, whose trees' outlines reach over the walls); `floor`
-- the floor's height
function W.solids(root, zone, floor)
	local out = {}
	for _, p in root:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 0.99 and p.Name ~= "Strip" and not p:FindFirstAncestor("PalletRack") and not p:FindFirstAncestor("Forklift") and not p:FindFirstAncestor("Site") then
			local x0, x1, y0, y1, z0, z1 = bb(p)
			if y1 > floor + 0.15 and y0 < floor + 8.5 and x1 > zone.x0 and x0 < zone.x1 and z1 > zone.z0 and z0 < zone.z1 then
				table.insert(out, R(x0, x1, z0, z1, p.Parent.Name .. "/" .. p.Name))
			end
		end
	end
	return out
end

-- the rack runs under a root (CPKit.rackRun's PalletRack models): their outline and layout
function W.runs(root)
	local out = {}
	for _, m in root:GetDescendants() do
		if m:IsA("Model") and m.Name == "PalletRack" then
			local X0, X1, Z0, Z1, F = 1e9, -1e9, 1e9, -1e9, 1e9
			local parts = {}
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") then
					local x0, x1, y0, y1, z0, z1 = bb(p)
					X0 = math.min(X0, x0) X1 = math.max(X1, x1) Z0 = math.min(Z0, z0) Z1 = math.max(Z1, z1)
					if p.Name == "Upright" then F = math.min(F, y0) end
					table.insert(parts, { p = p, r = R(x0, x1, z0, z1, p.Name), y0 = y0 })
				end
			end
			local alongZ = (Z1 - Z0) > (X1 - X0)
			local r = R(X0, X1, Z0, Z1, "the rack")
			local L = if alongZ then swap(r) else r -- local: x = a (along), z = b (across)
			local a0, a1 = L.x0 + 0.2, L.x1 - 0.2
			table.insert(out, { model = m, alongZ = alongZ, world = r, a0 = a0, a1 = a1, b0 = L.z0, b1 = L.z1, floor = F,
				bays = math.floor((a1 - a0) / 9 + 0.5), double = (L.z1 - L.z0) > 6.5, parts = parts })
		end
	end
	return out
end

-- every place on every working face of the runs under `root`: the turn and the push, the least
-- clearance of each, and the narrowest aisle. `skipFace(run, side)` leaves out a face (against a wall)
function W.racks(root, opts)
	opts = opts or {}
	local runs = W.runs(root)
	if #runs == 0 then return "no racks" end
	local floor = runs[1].floor
	local Z = { x0 = math.huge, x1 = -math.huge, z0 = math.huge, z1 = -math.huge }
	for _, rn in runs do
		Z.x0 = math.min(Z.x0, rn.world.x0 - 20) Z.x1 = math.max(Z.x1, rn.world.x1 + 20) Z.z0 = math.min(Z.z0, rn.world.z0 - 20) Z.z1 = math.max(Z.z1, rn.world.z1 + 20)
	end
	local solidsW = W.solids(root, Z, floor)
	for _, extra in opts.extra or {} do table.insert(solidsW, extra) end
	local lines, worst = {}, { c = math.huge }
	for ri, rn in runs do
		local function toL(r) return if rn.alongZ then swap(r) else r end
		local solids = {}
		for _, s in solidsW do table.insert(solids, toL(s)) end
		local others = {}
		for rj, o in runs do if rj ~= ri then table.insert(others, toL(R(o.world.x0, o.world.x1, o.world.z0, o.world.z1, "rack " .. rj))) end end
		local mine = toL(R(rn.world.x0, rn.world.x1, rn.world.z0, rn.world.z1, "this rack"))
		for _, side in { -1, 1 } do -- side -1: the face at b0 (the rack lies at larger b); 1: the face at b1
			local face = if side < 0 then rn.b0 else rn.b1
			local rackSide = -side -- where the rack lies from the face
			-- is there an aisle? the nearest thing in front of the face, along the run
			local open = math.huge
			for _, o in solids do
				if o.x1 > rn.a0 + 0.1 and o.x0 < rn.a1 - 0.1 then -- (not what only touches the run's ends)
					local d = if side > 0 then o.z0 - face else face - o.z1
					if d > -0.05 then open = math.min(open, d) end
				end
			end
			for _, o in others do
				if o.x1 > rn.a0 + 0.1 and o.x0 < rn.a1 - 0.1 then
					local d = if side > 0 then o.z0 - face else face - o.z1
					if d > -0.05 then open = math.min(open, d) end
				end
			end
			if open < 6 or (opts.skipFace and opts.skipFace(ri, side)) then continue end
			-- the face's depth: to the middle line of a double run, else the run's back
			local back = if rn.double then (rn.b0 + rn.b1) / 2 else (if side > 0 then rn.b0 else rn.b1)
			-- the neighbours at floor level on this face: uprights, pallets and loads (not the beams)
			local inside = {}
			for _, q in rn.parts do
				if q.p.Name ~= "Beam" and q.y0 < floor + 1 then
					local l = toL(q.r)
					local zc = (l.z0 + l.z1) / 2
					if (zc - back) * (face - back) >= -0.01 then table.insert(inside, l) end
				end
			end
			local faceWorst, turnLeast, pushLeast = { c = math.huge }, math.huge, math.huge
			for i = 0, rn.bays - 1 do
				for s = 1, 2 do
					local c0 = rn.a0 + i * 9 + 0.2 + SLOT.gap * s + SLOT.w * (s - 1)
					local sx = c0 + SLOT.w / 2
					local col = { x0 = c0 - SLOT.gap, x1 = c0 + SLOT.w + SLOT.gap }
					-- the push's obstacles: this face's floor-level parts outside the place, the rest as before
					local pushObs = {}
					for _, l in inside do
						if l.x1 <= col.x0 + 0.01 or l.x0 >= col.x1 - 0.01 or l.name == "Upright" then table.insert(pushObs, { x0 = l.x0, x1 = l.x1, z0 = l.z0, z1 = l.z1, name = "a neighbouring " .. l.name:lower() }) end
					end
					for _, o in others do table.insert(pushObs, o) end
					-- (what stands behind the rack's back line is where the pallet comes to rest, not in its way)
					for _, o in solids do
						local behind = if side > 0 then o.z1 <= back + 0.1 else o.z0 >= back - 0.1
						if not behind then table.insert(pushObs, o) end
					end
					local turnObs = { mine }
					for _, o in others do table.insert(turnObs, o) end
					for _, o in solids do table.insert(turnObs, o) end
					local best
					for _, dir in { 1, -1 } do
						for k = 0, 36 do
							local zt = face + side * (FL.mast + LOAD.along + 0.3 + k * 0.25) -- the axle when the turn ends
							local xs = sx - dir * FL.pivot
							local zs = zt + rackSide * -FL.pivot
							local start = pose(xs - dir * 12, zs, if dir > 0 then 0 else 180)
							local tp = run(start, { { d = 12 }, { turn = 90 * rackSide * dir } })
							local c1, w1 = check(tp, true, turnObs)
							if not best or c1 > best.c1 + 0.005 then
								local last = tp[#tp]
								local pp = run(last, { { d = abs(zt - face) - FL.mast } })
								local c2, w2 = check(pp, true, pushObs)
								local c = math.min(c1, c2)
								if not best or c > best.c then best = { c = c, c1 = c1, w1 = w1, c2 = c2, w2 = w2, dir = dir } end
							end
						end
					end
					local c, w = best.c, if best.c1 < best.c2 then best.w1 else best.w2
					if c < faceWorst.c then faceWorst = { c = c, w = w, at = string.format("bay %d place %d", i + 1, s) } end
					turnLeast, pushLeast = math.min(turnLeast, best.c1), math.min(pushLeast, best.c2)
					task.wait() -- one place at a time, so Studio keeps running
				end
			end
			table.insert(lines, string.format("  rack %d (%s %.1f..%.1f), the face at %s %.2f: aisle %.1f; %d places; the turns %.2f clear at the least, the pallet going in %.2f (the tightest: %s, %.2f, %s)",
				ri, if rn.alongZ then "z" else "x", rn.a0, rn.a1, if rn.alongZ then "x" else "z", face, open, rn.bays * 2, turnLeast, pushLeast, faceWorst.at, faceWorst.c, faceWorst.w))
			if faceWorst.c < worst.c then worst = faceWorst end
		end
	end
	table.insert(lines, 1, string.format("%s: %d rack runs; the least clearance at any place %.2f", root.Name, #runs, worst.c))
	return table.concat(lines, "\n")
end

_G.WarehouseChecks = W
return W
