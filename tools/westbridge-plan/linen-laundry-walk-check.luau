--!nocheck
-- (2026-12-30, Julie's APPROVALS_2026-12-30.md item 6) Brightwater Linen and Star Laundry, too tight to clean:
-- Brightwater's left linen shelf behind the counter and Star Laundry's two middle folding tables and three
-- carts come out, the laundry's other four tables against the walls (Linen.luau, Laundry.luau). This walks
-- both rooms before and after, from the builders' own numbers: for each route it finds the widest body that
-- gets through (a usual body is about 2 wide, a tall broad one about 2.4) on a 0.1 grid, and checks that the
-- doors, the walkway, the shelves' fronts and every table's working side stay reachable. Doors that stand
-- open, glass door leaves and the invisible ServicePoint boxes don't collide; the dryer's size is taken as
-- 5 x 5 (a generated mesh). Planning only: the walk in Studio (usual and tall bodies, a phone) follows.
--   lune run tools/westbridge-plan/linen-laundry-walk-check

local USUAL, TALL = 2.0, 2.4
local fails = 0
local function check(ok, what) if not ok then fails += 1 print("  FAIL: " .. what) end end

local function R(x0, z0, x1, z1) return { kind = "rect", x0 = math.min(x0, x1), z0 = math.min(z0, z1), x1 = math.max(x0, x1), z1 = math.max(z0, z1) } end
local function C(x, z, r) return { kind = "circle", x = x, z = z, r = r } end
local function sq(x, z, h) return R(x - h, z - h, x + h, z + h) end

local function dist(o, x, z)
	if o.kind == "circle" then return math.max(0, math.sqrt((x - o.x) ^ 2 + (z - o.z) ^ 2) - o.r) end
	local dx = math.max(o.x0 - x, 0, x - o.x1)
	local dz = math.max(o.z0 - z, 0, z - o.z1)
	return math.sqrt(dx * dx + dz * dz)
end

-- A room: its region (cells outside it are walls), its obstacles; clearance per cell.
local STEP = 0.1
local function Room(region, obstacles)
	local nx = math.floor((region.x1 - region.x0) / STEP)
	local nz = math.floor((region.z1 - region.z0) / STEP)
	local clear = table.create(nx * nz, 0)
	for j = 0, nz - 1 do
		local z = region.z0 + (j + 0.5) * STEP
		for i = 0, nx - 1 do
			local x = region.x0 + (i + 0.5) * STEP
			local d = math.huge
			for _, o in obstacles do
				local e = dist(o, x, z)
				if e < d then d = e end
				if d == 0 then break end
			end
			clear[j * nx + i + 1] = d
		end
	end
	local room = { region = region, nx = nx, nz = nz, clear = clear, obstacles = obstacles }
	function room.cell(x, z)
		local i = math.floor((x - region.x0) / STEP)
		local j = math.floor((z - region.z0) / STEP)
		if i < 0 or j < 0 or i >= nx or j >= nz then return nil end
		return j * nx + i + 1
	end
	-- can a body `w` wide get from a to b? (its centre stays w/2 from everything)
	function room.reaches(a, b, w)
		local s, g = room.cell(a[1], a[2]), room.cell(b[1], b[2])
		if not s or not g then return false end
		local need = w / 2
		if clear[s] < need or clear[g] < need then return false end
		local seen = { [s] = true }
		local queue, head = { s }, 1
		while queue[head] do
			local c = queue[head]
			head += 1
			if c == g then return true end
			local i, j = (c - 1) % nx, (c - 1) // nx
			for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
				local ii, jj = i + d[1], j + d[2]
				if ii >= 0 and jj >= 0 and ii < nx and jj < nz then
					local n = jj * nx + ii + 1
					if not seen[n] and clear[n] >= need then
						seen[n] = true
						table.insert(queue, n)
					end
				end
			end
		end
		return false
	end
	-- the widest body that gets through, to 0.05
	function room.widest(a, b)
		local lo, hi = 0, 8
		if not room.reaches(a, b, 0.2) then return 0 end
		while hi - lo > 0.05 do
			local mid = (lo + hi) / 2
			if room.reaches(a, b, mid) then lo = mid else hi = mid end
		end
		return lo
	end
	-- the widest body that can stand anywhere in a box (twice the largest clearance there)
	function room.roomIn(x0, z0, x1, z1)
		local best = 0
		for j = 0, nz - 1 do
			local z = region.z0 + (j + 0.5) * STEP
			if z > z0 and z < z1 then
				for i = 0, nx - 1 do
					local x = region.x0 + (i + 0.5) * STEP
					if x > x0 and x < x1 and clear[j * nx + i + 1] > best then best = clear[j * nx + i + 1] end
				end
			end
		end
		return 2 * best
	end
	-- is a rectangle free of every obstacle?
	function room.open(x0, z0, x1, z1)
		for _, o in obstacles do
			if o.kind == "rect" then
				if o.x0 < x1 and o.x1 > x0 and o.z0 < z1 and o.z1 > z0 then return false end
			elseif dist(R(x0, z0, x1, z1), o.x, o.z) < o.r then
				return false
			end
		end
		return true
	end
	return room
end

local function report(name, rooms, routes)
	print(name)
	for _, rt in routes do
		local row = {}
		for _, k in { "before", "after" } do
			local w = rooms[k].widest(rt[2], rt[3])
			rt[k] = w
			table.insert(row, string.format("%s %.2f", k, w))
		end
		print(string.format("  %-58s widest body: %s", rt[1], table.concat(row, ", ")))
	end
end

----------------------------------------------------------------------------------------------------
-- Brightwater Linen: the front block's lobby, front doors (east) to the back door into the hall (west)
----------------------------------------------------------------------------------------------------
do
	local FX0, DOORS = -272, { -605, -601 }
	local common = {
		R(-272, -612.15, -257, -611.85), R(-272, -594.15, -257, -593.85), -- the partitions (their office doors lead off the lobby)
		R(-272.3, -612.2, -272, -606), R(-272.3, -602, -272, -593.8), -- the back wall, its door z -606 to -602
		R(-256.6, -612, -256.5, DOORS[1]), R(-256.6, DOORS[2], -256.5, -594), -- the curtain wall's fixed glass
		R(-266.7, -609.2, -264.2, -596.8), -- the linen counter (its top)
		R(FX0 + 0.1, -610.5, FX0 + 2.6, -607.6), -- the shelves' north run (kept)
		C(-260.5, -609.0, 2.0), -- the table dressed in linen
		sq(-260.4, -595.2, 0.9), sq(-258.2, -595.2, 0.9), -- the two waiting chairs
		C(-258.2, -610.6, 1.0), C(-258.2, -598.4, 1.0), -- the plants
	}
	local before = table.clone(common)
	table.insert(before, R(FX0 + 0.1, -600.8, FX0 + 2.6, -595.5)) -- the south run, the left one from the doors
	local region = { x0 = -274.5, x1 = -255.5, z0 = -612.2, z1 = -593.8 }
	local rooms = { before = Room(region, before), after = Room(region, common) }
	local DOOR_IN, HALL = { -255.8, -603 }, { -274, -604 }
	local routes = {
		{ "the front doors to the back door, into the hall", DOOR_IN, HALL },
		{ "the front doors to behind the counter (the old slot's middle)", DOOR_IN, { -268.05, -598.5 } },
		{ "the front doors to the shelves' north run", DOOR_IN, { -268.05, -609 } },
	}
	report("Brightwater Linen", rooms, routes)
	check(routes[1].after >= TALL, "Brightwater: a tall broad body gets from the front doors into the hall")
	check(routes[1].after >= routes[1].before, "Brightwater: the way in is no narrower than before")
	check(routes[3].after >= USUAL, "Brightwater: the kept shelves can still be reached")
	local b, a = rooms.before.roomIn(FX0, -600.8, -266.7, -596.8), rooms.after.roomIn(FX0, -600.8, -266.7, -596.8)
	print(string.format("  room behind the counter (x -272 to -266.7, z -600.8 to -596.8): the widest body that fits, before %.2f, after %.2f", b, a))
	check(a >= 2 * TALL, "Brightwater: behind the counter two tall bodies can pass each other")
	print(string.format("  behind the counter now: %.1f wide (x %.1f to %.1f) from z -600.8 to the partition", -266.7 - (FX0), FX0, -266.7))
	print(string.format("  the narrowest place on the way in: the counter's south end to the partition, %.2f", -594.15 - (-596.8)))
end

----------------------------------------------------------------------------------------------------
-- Star Laundry: the folding and packing area, from the office door (east)
----------------------------------------------------------------------------------------------------
do
	local BAR, OFFICE = -510, -268
	local common = {
		R(-302.5, BAR - 0.6, -301.5, BAR), R(-298.5, BAR - 0.6, -285, BAR), R(-281, BAR - 0.6, OFFICE, BAR), -- the barrier: the hand-wash and boiler room doors
		R(OFFICE - 0.3, BAR, OFFICE, -499), R(OFFICE - 0.3, -495, OFFICE, -479), -- the office partition, its door z -499 to -495
		R(-302.5, -479, OFFICE, -478.5), -- the south wall
		R(OFFICE - 2.8, -509.4, OFFICE - 0.3, -501), R(OFFICE - 2.8, -491, OFFICE - 0.3, -480.2), -- the shelves on the office wall
		R(-306.5, -501.7, -301.5, -496.7), -- the last dryer (taken as 5 x 5)
		R(-305.6, -491.0, -301.8, -486.8), -- the ironer's stacker
	}
	local function cart(cx, cz, alongX)
		local hx, hz = alongX and 1.68 or 1.18, alongX and 1.18 or 1.68
		return R(cx - hx, cz - hz, cx + hx, cz + hz)
	end
	local before = table.clone(common)
	for _, t in {
		R(-299, -506, -291, -502.6), R(-287, -506, -279, -502.6), R(-299, -497, -291, -493.6), R(-287, -497, -279, -493.6), -- folding
		R(-299, -485, -291, -482), R(-287, -485, -279, -482), -- packing
		cart(-289, -504.3, false), cart(-289, -495.3, false), cart(-289, -489.2, true),
	} do table.insert(before, t) end
	local AFTER = {
		fold1 = R(-298, -509.4, -290, -506), fold2 = R(-300.6, -482.9, -292.6, -479.5),
		pack1 = R(-291.6, -482.5, -283.6, -479.5), pack2 = R(-282.6, -482.5, -274.6, -479.5),
	}
	local after = table.clone(common)
	for _, k in { "fold1", "fold2", "pack1", "pack2" } do table.insert(after, AFTER[k]) end
	local region = { x0 = -302.5, x1 = -267.7, z0 = -511.5, z1 = -478.5 }
	local rooms = { before = Room(region, before), after = Room(region, after) }
	local DOOR = { -267.9, -497 }
	local routes = {
		{ "the office door to the boiler room door", DOOR, { -283, -511.2 } },
		{ "the office door to the hand-wash door", DOOR, { -300, -511.2 } },
		{ "the office door to the dryers' and ironer's aisle", DOOR, { -302.2, -494.2 } },
		{ "the office door to the north shelves' front", DOOR, { -272.4, -505 } },
		{ "the office door to the south shelves' front", DOOR, { -272.4, -485.5 } },
	}
	report("Star Laundry", rooms, routes)
	for _, rt in routes do check(rt.after >= TALL, "Star Laundry: a tall broad body reaches " .. rt[1]) end
	-- each kept table's working side, after (folding table 1 from the south, the others from the north)
	print("  the tables' working sides, after:")
	for _, t in { { "folding table 1", { -294, -504.6 } }, { "folding table 2", { -296.6, -484.3 } }, { "packing table 1", { -287.6, -483.9 } }, { "packing table 2", { -278.6, -483.9 } } } do
		local w = rooms.after.widest(DOOR, t[2])
		print(string.format("    %-16s widest body %.2f", t[1], w))
		check(w >= TALL, "Star Laundry: " .. t[1] .. " can be worked at")
	end
	-- the doors' clear areas and the green walkway stay open
	local a = rooms.after
	check(a.open(-285, -510, -281, -505), "Star Laundry: 5 clear in front of the boiler room door")
	check(a.open(-301.5, -510, -298.5, -505), "Star Laundry: 5 clear in front of the hand-wash door")
	check(a.open(-272.3, -499.8, -268.3, -495), "Star Laundry: the office door's landing (and its open leaf) clear")
	for _, w in { { -270.8, -499.8, -268.3, -495.0 }, { -300.9, -499.8, -270.8, -498.2 }, { -300.9, -498.2, -299.3, -495.0 }, { -300.9, BAR, -299.3, -499.8 } } do
		check(a.open(w[1], w[2], w[3], w[4]), string.format("Star Laundry: the green walkway (x %.1f..%.1f, z %.1f..%.1f) clear", w[1], w[3], w[2], w[4]))
	end
	check(a.open(-274.6, -509.4, -270.8, -501) and a.open(-274.6, -491, -270.8, -480.2), "Star Laundry: 3.8 clear in front of both shelves")
	local OPEN = { -299.3, -506, -270.8, -482.9 }
	check(a.open(OPEN[1], OPEN[2], OPEN[3], OPEN[4]), "Star Laundry: the middle is one open floor")
	print(string.format("  the open middle, after: %.1f x %.1f (x %.1f to %.1f, z %.1f to %.1f), nothing standing in it", OPEN[3] - OPEN[1], OPEN[4] - OPEN[2], OPEN[1], OPEN[3], OPEN[2], OPEN[4]))
end

----------------------------------------------------------------------------------------------------
-- Star Laundry's sorting side, measured only: nothing changes there without Julie's yes
----------------------------------------------------------------------------------------------------
do
	local function cart(cx, cz) return R(cx - 1.68, cz - 1.18, cx + 1.68, cz + 1.18) end -- along X, its rim
	local obstacles = {
		R(-298.2, -512.2, -296.0, -510.6), -- the hand-wash sink
		R(-315, -523.4, -307, -520.2), R(-303, -523.4, -295, -520.2), -- the sorting tables
		cart(-326.6, -515.5), cart(-319.6, -515.5), -- the carts left at the washers' loading doors (Q-T4 set two aside)
		cart(-320.2, -526.4), -- the cart waiting by the first bin
	}
	for i = 0, 7 do table.insert(obstacles, R(-316 + i * 3 + 0.15, -528.9, -316 + i * 3 + 2.85, -526.9)) end -- the bins
	for _, x in { -327, -320, -313, -306 } do table.insert(obstacles, R(x - 2.5, -514.2, x + 2.5, -510.6)) end -- the washers' load faces
	local room = Room({ x0 = -331, x1 = -290.3, z0 = -529, z1 = -510.6 }, obstacles)
	print("Star Laundry's sorting side (unchanged)")
	for _, rt in {
		{ "along the bins' aisle, end to end", { -316.5, -525.15 }, { -293.5, -525.15 } },
		{ "the soiled walkway into the bins' aisle (between the tables)", { -310, -518.4 }, { -305, -525.15 } },
		{ "the hand-wash door to the bins' east end", { -300.1, -511.2 }, { -293.5, -525.15 } },
		{ "the soiled walkway to the first bin", { -327, -519.2 }, { -314.5, -525.15 } },
	} do
		print(string.format("  %-58s widest body: %.2f", rt[1], room.widest(rt[2], rt[3])))
	end
	print("  the bins to the tables: 3.5; between the two tables: 4.0; the tables to the walkway: 1.0, then 3.6 of floor to the")
	print("  washers' load faces; the aisle is open at both ends and in the middle")
end

print(fails == 0 and "All checks pass." or (fails .. " checks FAIL."))
