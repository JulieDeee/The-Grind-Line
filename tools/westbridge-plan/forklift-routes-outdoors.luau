--!strict
-- Forklift routes outdoors, on the builders' numbers (planning only; the same search as
-- forklift-routes.luau). Sawyer Lumber's yard (Sawyer.luau: LANE, YARD, SHED, YARDDOOR), then the
-- ground-level doors at Harvest Foods (Keystone.luau: FLEET) and Westbridge Produce (Produce.luau: VAN).
-- A flat plan: heights and ramps aren't in it. The parked forklifts, and the pickup and trailer at
-- the timber racks, are set aside. The whole run takes well over ten minutes.
local REAR, MAST, FORK, W, PIV = 5.55, 1.82, 5.30, 3.9, 0.9
type R = { number }
type Goal = (number, number, number) -> boolean
-- the load on the forks: how far it reaches ahead of the pivot, and half its width
local LOAD, HALF = 5.85, 1.7
local X0, X1, Z0, Z1 = 0, 0, 0, 0 -- the search's own limits (the work area's edge)
local function clear(obs: { R }, x: number, z: number, th: number, m: number, loaded: boolean): boolean
	local ux, uz = math.cos(th), math.sin(th)
	local parts = { { -REAR, MAST, W / 2 }, { MAST, if loaded then LOAD else FORK, if loaded then HALF else 1.0 } }
	for _, p in parts do
		local a, b, hw = p[1] - m, p[2] + m, p[3] + m
		local cx, cz, hl = x + ux * (a + b) / 2, z + uz * (a + b) / 2, (b - a) / 2
		local ex, ez = math.abs(ux) * hl + math.abs(uz) * hw, math.abs(uz) * hl + math.abs(ux) * hw
		-- all of it stays inside the work area
		if cx - ex + m < X0 or cx + ex - m > X1 or cz - ez + m < Z0 or cz + ez - m > Z1 then return false end
		for _, r in obs do
			local rx, rz, hx, hz = (r[1] + r[2]) / 2, (r[3] + r[4]) / 2, (r[2] - r[1]) / 2, (r[4] - r[3]) / 2
			local dx, dz = rx - cx, rz - cz
			if math.abs(dx) < ex + hx and math.abs(dz) < ez + hz
				and math.abs(dx * ux + dz * uz) < hl + math.abs(ux) * hx + math.abs(uz) * hz
				and math.abs(-dx * uz + dz * ux) < hw + math.abs(uz) * hx + math.abs(ux) * hz then return false end
		end
	end
	return true
end
local function search(obs: { R }, s: R, goal: Goal, m: number, loaded: boolean): (boolean, number)
	if not clear(obs, s[1], s[2], math.rad(s[3]), m, loaded) then return false, -1 end
	local seen: { [number]: boolean } = {}
	local function key(x: number, z: number, t: number): number
		return (math.floor((x - X0) / 0.3) * 1000 + math.floor((z - Z0) / 0.3)) * 72 + math.floor((t % (2 * math.pi)) / math.rad(5) + 0.5) % 72
	end
	local q: { R } = { { s[1], s[2], math.rad(s[3]), 0 } }
	seen[key(s[1], s[2], math.rad(s[3]))] = true
	local nextq: { R } = {}
	local i, changes = 1, 0
	while true do
		while i <= #q do
			local c = q[i]
			i += 1
			local x, z, th, g = c[1], c[2], c[3], c[4]
			if goal(x, z, math.deg(th) % 360) then return true, changes end
			for _, dir in { 1, -1 } do
				for _, lock in { 0, 1, -1, 0.35, -0.35 } do
					local nx, nz, nt = x, z, th
					if lock == 0 then
						nx += math.cos(th) * 0.4 * dir
						nz += math.sin(th) * 0.4 * dir
					else
						local rad = if math.abs(lock) < 1 then 5 else PIV
						local sg = math.sign(lock)
						local px, pz = x - math.sin(th) * sg * rad, z + math.cos(th) * sg * rad
						nt = th + sg * dir * math.rad(5)
						nx, nz = px + math.sin(nt) * sg * rad, pz - math.cos(nt) * sg * rad
					end
					if clear(obs, nx, nz, nt, m, loaded) then
						local k = key(nx, nz, nt)
						if not seen[k] then
							local node = { nx, nz, nt, dir }
							if g ~= 0 and g ~= dir then
								table.insert(nextq, node)
							else
								seen[k] = true
								table.insert(q, node)
							end
						end
					end
				end
			end
		end
		if #nextq == 0 then return false, changes end
		changes += 1
		q, i = {}, 1
		for _, n in nextq do
			local k = key(n[1], n[2], n[3])
			if not seen[k] then
				seen[k] = true
				table.insert(q, n)
			end
		end
		nextq = {}
	end
end
local function best(name: string, obs: { R }, s: R, goal: Goal, loaded: boolean)
	for _, m in { 1.0, 0.75, 0.5, 0.3, 0.15, 0.0 } do
		local ok, ch = search(obs, s, goal, m, loaded)
		if ok then
			print(string.format("%-74s OK with %.2f to spare, %d changes of direction", name, m, ch))
			return
		end
	end
	print(string.format("%-74s DOES NOT FIT", name))
end
local function near(gx: number, gz: number, gt: number, tol: number, ta: number): Goal
	return function(x, z, t)
		return math.abs(x - gx) <= tol and math.abs(z - gz) <= tol and math.abs((t - gt + 180) % 360 - 180) <= ta
	end
end
local function join(...: { R }): { R }
	local o: { R } = {}
	for _, l in { ... } do for _, r in l do table.insert(o, r) end end
	return o
end

-- 1. Sawyer Lumber's yard ------------------------------------------------------------------------
local NORTH: { R } = {
	{ -564, -520, -880, -871.9 }, -- the lumber racks' arms
	{ -571.5, -565.5, -878.5, -871.6 }, -- the gatehouse
	{ -507, -491, -879.4, -871.4 }, -- the fencing
	{ -472.5, -447.5, -880.2, -872.2 }, -- the loose materials' bays
}
local PAVERS: { R } = {}
for row = 0, 1 do for k = 0, 3 do
	local x, z = -489 + k * 4.4, -879.4 + row * 4
	table.insert(PAVERS, { x, x + 4, z, z + 3.4 })
end end
local BRICKS: { R } = {}
for row = 0, 1 do for _, x in { -447.4, -443.7, -439.8, -436.1 } do
	local z = -879.6 + row * 4.2
	table.insert(BRICKS, { x, x + 3.4, z, z + 3.6 })
end end
local SOUTH: { R } = {
	{ -564, -520, -853.6, -844 }, -- the sheet racks and the saw
	{ -520, -516, -850, -844 }, -- the staff gate and its ramp
	{ -516, -472, -854, -853 }, { -463, -452, -854, -853 }, -- the store's north wall, the yard door between
	{ -430.5, -429.5, -871.2, -870.2 }, { -430.5, -429.5, -853.8, -852.8 }, { -429, -428, -871, -870 }, { -429, -428, -854, -853 }, -- the exit gantry
	{ -445, -437, -852, -849 }, -- the bike rack
}
local function without(l: { R }, n: number): { R }
	local o = table.clone(l)
	table.remove(o, n)
	return o
end
local BAY = { -513.4, -877.5, 0 }
local function yard(name: string, z1: number)
	X0, X1, Z0, Z1 = -564, -432, -880, z1
	print("Sawyer Lumber, " .. name)
	-- a pallet straight ahead of the forks, its front face at `face` (north of the forklift)
	local function at(x: number, face: number, tol: number): Goal
		return function(px, pz, t) return math.abs(px - x) <= tol and math.abs((t - 270 + 180) % 360 - 180) <= 2.6 and pz <= face + MAST + 0.45 end
	end
	LOAD, HALF = 5.85, 1.7
	-- empty, up to the pallet (the forks go into it, so that one isn't in the way)
	best("  its bay to the lane", join(NORTH, PAVERS, BRICKS, SOUTH), BAY, near(-500, -866.9, 0, 3, 5), false)
	best("  the lane to the front bricks", join(NORTH, PAVERS, without(BRICKS, 6), SOUTH), { -500, -866.9, 0 }, at(-442, -871.8, 0.2), false)
	best("  the lane to the front pavers", join(NORTH, without(PAVERS, 6), BRICKS, SOUTH), { -500, -866.9, 0 }, at(-482.6, -872, 0.2), false)
	-- loaded: out of the row, round, and set down
	LOAD, HALF = 1.82 + 3.8, 1.7
	local b0 = { -442, -871.8 + 1.82 + 0.2, 270 }
	best("  the front bricks to a place in the loading bays, facing south", join(NORTH, PAVERS, without(BRICKS, 6), SOUTH), b0, near(-500, -863, 90, 0.4, 2.6), true)
	best("  the front bricks to the yard door, facing in", join(NORTH, PAVERS, without(BRICKS, 6), SOUTH), b0, near(-467.5, -860, 90, 0.4, 2.6), true)
end
yard("the forklift lane and the yard only (to z -864)", -864)
yard("the whole lane (to z -854)", -854)

-- every pallet in the front rows, and the pavers' back row with the one in front taken out: in empty
-- from the lane, then out loaded to the loading bays. (Putting one away is the same path backwards.)
-- The bricks' back row is left out: 4.0 between its neighbours, for a forklift 3.9 wide
print("Sawyer Lumber, pallet by pallet (the whole lane)")
for _, kind in { { "pavers", PAVERS, 2, 3.4 }, { "bricks", BRICKS, 1.7, 3.6 } } :: { any } do
	local list: { R }, half: number, deep: number = kind[2], kind[3], kind[4]
	local other = if list == PAVERS then BRICKS else PAVERS
	for row = 1, (if list == PAVERS then 0 else 1), -1 do for k = 1, 4 do
		local n = row * 4 + k
		local rest = without(list, n)
		if row == 0 then rest = without(without(list, n + 4), n) end
		local b = list[n]
		local x, face = (b[1] + b[2]) / 2, b[4]
		local obs = join(NORTH, other, rest, SOUTH)
		LOAD, HALF = 5.85, 1.7
		local label = string.format("  %s, %s row, %d", kind[1], if row == 1 then "front" else "back", k)
		best(label .. ": in, empty", obs, { -500, -866.9, 0 }, function(px, pz, t)
			return math.abs(px - x) <= 0.2 and math.abs((t - 270 + 180) % 360 - 180) <= 2.6 and pz <= face + MAST + 0.45
		end, false)
		LOAD, HALF = MAST + deep + 0.2, half
		best(label .. ": out, loaded, to the loading bays", obs, { x, face + MAST + 0.2, 270 }, near(-500, -863, 90, 0.4, 2.6), true)
	end end
end

-- through the yard door, 9 wide
X0, X1, Z0, Z1 = -564, -432, -880, -846
LOAD, HALF = 5.85, 1.7
best("  through the yard door with a pallet", join(NORTH, PAVERS, BRICKS, SOUTH), { -467.5, -860, 90 }, near(-467.5, -853, 90, 0.4, 2.6), true)

-- 2. Harvest Foods' fleet door and Westbridge Produce's van door ------------------------------------
-- the apron outside each, from the wall (x -452) to the Service Road (x -412); the bollards by the
-- door, the truck well's wall to the north, the sign to the south-east
local function apron(name: string, z0: number, z1: number, north: number, south: number, sign: number)
	X0, X1, Z0, Z1 = -466, -412, north, south
	local obs: { R } = {
		{ -466, -452, north, z0 }, { -466, -452, z1, south },
		{ -451.4, -450.6, z0 - 1.6, z0 - 0.8 }, { -451.4, -450.6, z1 + 0.8, z1 + 1.6 },
		{ -414.8, -414.2, sign - 2.2, sign + 2.2 },
	}
	local mid = (z0 + z1) / 2
	LOAD, HALF = 5.85, 1.7
	best(name .. ": out of the door and turned right round, with a pallet", obs, { -459, mid, 0 }, near(-440, mid, 180, 3, 2.6), true)
	best(name .. ": set down facing the Service Road, clear of the ramp", obs, { -459, mid, 0 }, near(-430, mid, 0, 1, 2.6), true)
end
apron("Harvest Foods, the fleet door", -583, -571, -587, -562.6, -564)
apron("Westbridge Produce, the van door", -486, -474, -489, -460, -466)
