--!nocheck
-- (Milestone 12.3b) Westbridge Bridge and entrance:
--   Creek     Maple Creek deepened into a real creek: grass banks, mud at the waterline, part
--             water, rocks and reeds (dense by the bridge, sparse along the rest).
--   Bridge    a stone arch bridge: masonry body with one segmental arch, limestone arch stones and
--             keystone, a string course, low parapets (3 above the sidewalk) with limestone coping,
--             end piers with bronze "Maple Creek" plaques, lamps at each end and the middle, and
--             planting at the four corners.
--   Monument  "Welcome to Westbridge": a brick-and-limestone wall with raised metal letters and a
--             small bridge emblem, in a sandstone-edged planted bed, lit by uplights.
--   Trail     the Maple Creek Trail (red-brown like the Commons Loop: the Bicycle Club's route),
--             moved 8 studs toward the creek so it clears the tree-line trunks; its boulevard
--             crossing, ramps, benches facing the creek, path lights and trail signs.
--   Boulevard finished road the whole length (stopping at cross streets), green bike lanes, lane
--             paint, planted medians (paved on the bridge) with gaps at every crossing, finished
--             sidewalks, and street trees and lamps from the bridge to Commerce Way.
--   Markers   the finished areas' greybox floor films made invisible (labels kept) and the
--             boundary line's stretch across the finished Commons set aside.
-- Grind Line Test ONLY; see README.md to run: Entrance.build("Creek") and so on, in that order.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)

local Entrance = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look

local CREEK = { z0 = -372, z1 = -342, upper = 4, lower = 3, mid = -3.0, toe = -5.8, water = -5.3, bed = -6.8 }
local BRIDGE = { x = 31.4, z0 = -374, z1 = -340, R = 9.16, cy = -10.26, cz = -357 }
local TRAIL = { z0 = -335, z1 = -327, top = 0.3, x0 = 32, x1 = 580 }
local WALK = 30 -- the boulevard sidewalks' outer edge (sidewalks x +-24..30, top 0.8)
local MON = { x0 = 36, x1 = 86, z0 = -408, z1 = -392 }
local ROAD_Y = 0.2
-- where the boulevard's paint and medians stop: the trail, cross streets and painted crossings
local CROSSINGS = {
	{ -341, -321 }, -- Maple Creek Trail (stop lines at -340 and -322)
	{ -464, -406 }, -- Gateway Drive (crosswalks at -459 and -411)
	{ -524, -506 }, -- Commons Loop, south side
	{ -679, -661 }, -- Commons Loop, north side
	{ -799, -741 }, -- Commerce Way (crosswalks at -794 and -746)
	{ -1054, -1026 }, -- Market Street
}
-- cross streets' asphalt: Gateway Drive and Commerce Way 32 wide since the 12.3 review (12-stud
-- lanes for vans and box trucks); Market Street still the greybox 22
local STREETS = { { -451, -419 }, { -786, -754 }, { -1051, -1029 } }
local WALKZONES = { { -456, -414 }, { -791, -749 }, { -1056, -1024 } } -- the cross streets and their sidewalks
local MEDIANS = { -- { z0, z1, planted }
	{ -408, -380, true }, -- north of the bridge
	{ -380, -341, false }, -- on the bridge: paved
	{ -321, -249, true }, -- the south approach
	{ -506, -462, true }, -- Gateway Drive to the loop
	{ -661, -524, true }, -- between the loop crossings
	{ -743, -679, true }, -- the loop to Commerce Way
}
local LANDSCAPED = { -754, -243 } -- street trees and lamps (Downtown's stretch comes with Downtown)

local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local GREEN = rgb(30, 56, 44)
local CREAM = rgb(244, 236, 214)
local STONEWALL = { color = rgb(176, 168, 156), finish = { material = Enum.Material.Pavement } } -- (12.3 review) dressed stone blocks, in place of the rubble-like Cobblestone
local FLAGS = { color = rgb(186, 176, 160), finish = { material = Enum.Material.Pavement } } -- (12.3 review) the bridge median's dressed stone paving, matching the bridge
local MUD = { color = rgb(112, 96, 72), finish = { material = Enum.Material.Ground } }
local BEDMUD = { color = rgb(66, 62, 50), finish = { material = Enum.Material.Mud } }
local WATER = { color = rgb(58, 98, 104), finish = { material = Enum.Material.Glass }, transparency = 0.32, reflectance = 0.14, collide = false, shadow = false }
local ROCK = { color = rgb(128, 124, 116), finish = { material = Enum.Material.Rock } }
local TRAIL_LOOK = { color = rgb(150, 86, 66), finish = { material = Enum.Material.Asphalt } } -- the Commons Loop's red-brown
local BIKE_GREEN = { color = rgb(70, 140, 92), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local BRONZE = { color = rgb(150, 112, 64), finish = Build.Finish.Metal }
local BRICK = { color = rgb(226, 196, 186), finish = Build.Finish.Brick } -- the Town Hall's brick
local SAND = { color = rgb(206, 186, 152), finish = { material = Enum.Material.Sandstone } }
local GHOST = { transparency = 1, collide = false, shadow = false }

local function root()
	local wb = workspace:FindFirstChild("Westbridge")
	if not wb then
		wb = Instance.new("Model")
		wb.Name = "Westbridge"
		wb.Parent = workspace
	end
	return wb:FindFirstChild("Entrance") or Build.model(wb, "Entrance", { Area = "Westbridge Entrance" })
end

local function section(name)
	local e = root()
	local old = e:FindFirstChild(name)
	if old then old:Destroy() end
	return Build.model(e, name)
end

local function greybox(path)
	local node = workspace:FindFirstChild("WestbridgeGreybox")
	for part in string.gmatch(path, "[^/]+") do
		node = node and node:FindFirstChild(part)
	end
	return node
end

local function setAside(group)
	local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
	return keep and keep:FindFirstChild(group)
end

-- The pieces of [z0, z1] outside every cut { a, b }.
local function gaps(z0, z1, cuts)
	local pieces = { { z0, z1 } }
	for _, c in cuts do
		local nextp = {}
		for _, p in pieces do
			if c[2] <= p[1] or c[1] >= p[2] then
				table.insert(nextp, p)
			else
				if c[1] > p[1] then table.insert(nextp, { p[1], c[1] }) end
				if c[2] < p[2] then table.insert(nextp, { c[2], p[2] }) end
			end
		end
		pieces = nextp
	end
	return pieces
end

local function within(z, zones, pad)
	for _, c in zones do
		if z > c[1] - pad and z < c[2] + pad then return true end
	end
	return false
end

-- Nothing solid or visible in the box round (x, z) from y0 to y1 (lawns and ground are lower).
local function free(x, z, r, y0, y1, ignore)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore or {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(x, (y0 + y1) / 2, z), V(r * 2, y1 - y0, r * 2), params) do
		if p.Transparency < 0.99 then
			return false
		end
	end
	return true
end

local function rock(parent, r, x, y, z, s)
	return Build.part(parent, "Rock", V(s * 1.3, s * 0.8, s), CFrame.new(x, y, z) * CFrame.Angles(r:NextNumber(-0.3, 0.3), r:NextNumber(0, 6.28), r:NextNumber(-0.3, 0.3)), ROCK)
end

local function reeds(parent, r, x, y, z)
	return Scene.place(parent, "ParkGrass", CFrame.new(x, y, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(1.1, 1.4))
end

-- A small lit bollard (path light), 3 high (as round the Commons lake).
local function bollard(parent, at)
	local m = WB.model(parent, "PathLight")
	Build.part(m, "Post", V(3, 0.7, 0.7), CFrame.new(at.X, at.Y + 1.5, at.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = L.metal.color, finish = L.metal.finish, shape = Enum.PartType.Cylinder })
	local lens = Build.part(m, "Lens", V(0.5, 0.74, 0.74), CFrame.new(at.X, at.Y + 2.55, at.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(255, 236, 200), finish = { material = Enum.Material.Glass }, shape = Enum.PartType.Cylinder, shadow = false })
	Build.part(m, "Cap", V(0.25, 0.9, 0.9), CFrame.new(at.X, at.Y + 2.92, at.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = L.metal.color, finish = L.metal.finish, shape = Enum.PartType.Cylinder })
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 206, 150)
	light.Brightness = 0.7
	light.Range = 9
	light.Shadows = false
	light.Parent = lens
	return m
end

----------------------------------------------------------------------------------------------------
-- Creek: the greybox creek (a flat strip) set aside; sloped banks down to water about 5 below the
-- ground, so the bridge's arch shows. (12.3 review) A natural edge in place of the canal look: the
-- grass runs down to the water, low grass shelves and earth margins jut out unevenly at the
-- waterline, rocks, reeds and grasses gather in clusters with open bank between, weeping willows
-- lean over the north bank (eight since the review's approval; the south bank keeps the trail clear),
-- flowering drifts climb the banks, and the water ripples, drifting downstream.
----------------------------------------------------------------------------------------------------
local SHELF = { color = rgb(90, 130, 60), finish = { material = Enum.Material.Grass } }
local WATERLINE = CREEK.upper + CREEK.lower * (CREEK.water - CREEK.mid) / (CREEK.toe - CREEK.mid) -- in from the top edge
local WILLOWS = { -- { x, z, height }; the last four added after the review (on the greenbelt, clear of the street trees)
	{ -152, -378, 27 }, { 118, -378, 30 }, { 216, -377, 26 }, { 338, -378, 29 },
	{ -440, -378, 28 }, { -300, -379, 26 }, { 470, -378, 27 }, { 600, -379, 29 },
}
-- (12.3 review) The banks' flowering drifts, as in the review's picture: purple catmint and salvia,
-- white alyssum, pink phlox and ornamental grasses, with the odd rock, up the bank behind the
-- waterline. Dense near the bridge, medium along the trail's bank, light further out. Their own
-- random sequence, so the waterline above is unchanged.
local BANK_PLANTS = { "ParkCatmint", "ParkSalvia", "ParkAlyssum", "ParkPhlox", "ParkGrass", "ParkCatmint", "ParkAlyssum" }

-- The plain bank's height d in from its top edge.
local function bankY(d)
	if d <= CREEK.upper then return CREEK.mid * d / CREEK.upper end
	return CREEK.mid + (CREEK.toe - CREEK.mid) * math.min(d - CREEK.upper, CREEK.lower) / CREEK.lower
end

-- One bank's waterline, east and west of the bridge: overlapping shelves and margins, sometimes a
-- stretch of open bank; every few, a cluster of rocks, reeds and grasses at a shelf's tip.
-- edge: the bank's top edge (z); dir: +1 if the water lies toward +Z.
local function bankPlanting(life, pr, x, sx, edge, dir)
	local near = x < 220
	local trail = dir == -1 and x < 580 -- the south bank, beside Maple Creek Trail
	local chance = near and 0.9 or (trail and 0.65 or 0.3)
	if pr:NextNumber() > chance then return end
	local kind = BANK_PLANTS[pr:NextInteger(1, #BANK_PLANTS)]
	for _ = 1, near and pr:NextInteger(3, 5) or (trail and pr:NextInteger(2, 4) or pr:NextInteger(1, 2)) do
		local d = pr:NextNumber(0.5, 3.8)
		local k = pr:NextNumber() < 0.7 and kind or BANK_PLANTS[pr:NextInteger(1, #BANK_PLANTS)]
		Scene.place(life, k, CFrame.new(sx * (x + pr:NextNumber(-3.5, 3.5)), bankY(d) - 0.15, edge + dir * d) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), pr:NextNumber(1.0, 1.4))
	end
	if near and pr:NextNumber() < 0.3 then
		local d = pr:NextNumber(1.5, 3)
		rock(life, pr, sx * (x + pr:NextNumber(-4, 4)), bankY(d) - 0.2, edge + dir * d, pr:NextNumber(0.9, 1.6))
	end
end

local function bankEdge(shore, life, r, edge, dir, pr)
	local wl = edge + dir * WATERLINE
	for _, sx in { -1, 1 } do
		local x, nextCluster = 37 + r:NextNumber(0, 4), 40 + r:NextNumber(0, 25)
		while x < 690 do
			local near = x < 220
			local reach = r:NextNumber(0.4, near and 3.2 or 2.4)
			local R = r:NextNumber(4, 8)
			local c = V(sx * x, 0, wl + dir * (reach - R))
			if r:NextNumber() < 0.7 then -- a low grass shelf with an earth rim
				WB.disc(shore, "Shelf", c, R, CREEK.bed, r:NextNumber(-4.65, -4.4), SHELF)
				WB.disc(shore, "Earth", c, R + r:NextNumber(0.7, 1.4), CREEK.bed, -5.12, MUD)
			else -- a bare earth or gravel margin
				WB.disc(shore, "Earth", c, R, CREEK.bed, -5.12, r:NextNumber() < 0.6 and MUD or L.gravel)
			end
			if x >= nextCluster then
				local tip = wl + dir * reach
				for _ = 1, r:NextInteger(2, near and 5 or 3) do -- rocks half in the water
					rock(life, r, sx * (x + r:NextNumber(-3, 3)), CREEK.water - 0.1, tip + dir * r:NextNumber(-0.6, 0.8), r:NextNumber(1.1, 2.4))
				end
				for _ = 1, r:NextInteger(near and 3 or 2, near and 4 or 3) do -- reeds at the water's edge
					reeds(life, r, sx * (x + r:NextNumber(-4, 4)), -5.2, tip - dir * r:NextNumber(0, 1.6))
				end
				for _ = 1, (near and 1 or r:NextInteger(0, 1)) do -- an ornamental grass up the bank
					local d = r:NextNumber(2.5, 4.8)
					Scene.place(life, "ParkGrass", CFrame.new(sx * (x + r:NextNumber(-5, 5)), bankY(d) - 0.3, edge + dir * d) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(1.5, 1.8))
				end
				nextCluster = x + (near and r:NextNumber(22, 48) or r:NextNumber(90, 170))
			end
			bankPlanting(life, pr, x, sx, edge, dir)
			x += near and r:NextNumber(6, 13) or r:NextNumber(14, 34)
			if r:NextNumber() < 0.22 then
				x += r:NextNumber(8, 22) -- open bank
			end
		end
	end
end

function Entrance.creek()
	local m = section("Creek")
	WB.setAside(greybox("Ground/MapleCreek"), "Entrance")
	WB.setAside(greybox("Ground/CreekBed"), "Entrance")
	local c, X = CREEK, 700
	WB.rect(m, "Bed", -X, c.z0, X, c.z1, -7.5, c.bed, BEDMUD)
	for _, side in { -1, 1 } do
		-- side -1: the north (Westbridge) bank; 1: the south (Maplewood) bank. A wedge is high on +Z.
		local edge = side == -1 and c.z0 or c.z1
		local dir = -side
		local turn = side == -1 and CFrame.Angles(0, math.pi, 0) or CFrame.new()
		local zm, zt = edge + dir * c.upper, edge + dir * (c.upper + c.lower)
		Build.part(m, "Bank", V(2 * X, -c.mid, c.upper), CFrame.new(0, c.mid / 2, (edge + zm) / 2) * turn, { class = "WedgePart", color = L.ground.color, finish = L.ground.finish })
		Build.part(m, "LowerBank", V(2 * X, c.mid - c.toe, c.lower), CFrame.new(0, (c.mid + c.toe) / 2, (zm + zt) / 2) * turn, { class = "WedgePart", color = L.ground.color, finish = L.ground.finish })
		WB.rect(m, "Fill", -X, math.min(edge, zm), X, math.max(edge, zm), c.bed, c.mid, BEDMUD)
		WB.rect(m, "Fill", -X, math.min(zm, zt), X, math.max(zm, zt), c.bed, c.toe, BEDMUD)
	end
	WB.ripples(WB.rect(m, "Water", -X, c.z0 + c.upper + c.lower - 1, X, c.z1 - c.upper - c.lower + 1, c.bed, c.water, WATER), 1.1)
	WB.noGrass(m, -X, c.z0, X, c.z1)
	-- the natural waterline, both banks
	local shore, life = WB.model(m, "Shore"), WB.model(m, "Banks")
	local r, pr = Random.new(12), Random.new(77)
	bankEdge(shore, life, r, c.z0, 1, pr)
	bankEdge(shore, life, r, c.z1, -1, pr)
	-- weeping willows on the north bank, leaning over the water
	local willows = WB.model(m, "Willows")
	for i, w in WILLOWS do
		if free(w[1], w[2], 2.5, 0.4, 9) then
			WB.willow(willows, w[1], w[2], w[3], 40 + i)
		end
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Bridge: the greybox deck and railings set aside. The road and sidewalks cross on top (Boulevard).
----------------------------------------------------------------------------------------------------
function Entrance.bridge()
	local m = section("Bridge")
	WB.setAside(greybox("Roads/1 Westbridge Bridge"), "Entrance")
	local B = BRIDGE
	-- the masonry body with one segmental arch taken out (springing at the waterline, 16 across)
	local body = WB.rect(m, "Body", -B.x, B.z0, B.x, B.z1, CREEK.toe, 0, STONEWALL)
	local hole = Build.part(nil, "ArchHole", V(2 * B.x + 6, 2 * B.R, 2 * B.R), CFrame.new(0, B.cy, B.cz), { shape = Enum.PartType.Cylinder })
	Build.cut(body, { hole })
	local half = math.asin(8 / B.R)
	local n = 15
	for _, s in { -1, 1 } do
		local face = WB.model(m, s == -1 and "WestFace" or "EastFace")
		-- limestone arch stones round the opening, the keystone a little bigger and prouder
		for i = 0, n - 1 do
			local a = -half + (i + 0.5) * (2 * half / n)
			local key = i == (n - 1) / 2
			local out = key and 0.45 or 0.3
			local len = (B.R + 0.5) * (2 * half / n) - 0.12
			if key then len *= 1.25 end
			local cf = CFrame.new(s * (B.x + (out - 0.2) / 2), B.cy + (B.R + 0.5) * math.cos(a), B.cz + (B.R + 0.5) * math.sin(a)) * CFrame.Angles(a, 0, 0)
			Build.part(face, key and "Keystone" or "ArchStone", V(out + 0.2, 1.0, len), cf, L.stone)
		end
		-- string course along the face at deck level
		WB.rect(face, "StringCourse", math.min(s * (B.x - 0.2), s * (B.x + 0.35)), B.z0, math.max(s * (B.x - 0.2), s * (B.x + 0.35)), B.z1, -0.5, 0.1, L.stone)
		-- the parapet: stone wall, limestone coping, 3 above the sidewalk
		local xi, xo = s * WALK, s * B.x
		local a0, a1 = math.min(xi, xo), math.max(xi, xo)
		WB.rect(face, "Parapet", a0, B.z0 + 3, a1, B.z1 - 3, 0, 3.3, STONEWALL)
		WB.rect(face, "Coping", math.min(s * 29.8, s * 31.7), B.z0 + 3, math.max(s * 29.8, s * 31.7), B.z1 - 3, 3.3, 3.8, L.stone)
		-- end piers with caps, finials and bronze plaques facing the sidewalk
		for _, zc in { B.z0 + 1.5, B.z1 - 1.5 } do
			local p0, p1 = math.min(s * 29.9, s * 33), math.max(s * 29.9, s * 33)
			WB.rect(face, "Pier", p0, zc - 1.5, p1, zc + 1.5, 0, 4.6, STONEWALL)
			WB.rect(face, "PierCap", p0 - 0.25, zc - 1.75, p1 + 0.25, zc + 1.75, 4.6, 5.1, L.stone)
			Build.part(face, "Finial", V(1.2, 1.2, 1.2), CFrame.new((p0 + p1) / 2, 5.6, zc), { color = L.stone.color, finish = L.stone.finish, shape = Enum.PartType.Ball })
			local px = s * 29.9
			local plaque = WB.rect(face, "Plaque", math.min(px, px - s * 0.1), zc - 1.1, math.max(px, px - s * 0.1), zc + 1.1, 1.6, 3.2, BRONZE)
			WB.signText(plaque, s == 1 and Enum.NormalId.Left or Enum.NormalId.Right, "MAPLE\nCREEK", SERIF, rgb(44, 34, 22), 40)
		end
		-- the middle pier on the parapet, over the keystone
		local m0, m1 = math.min(s * 29.9, s * 31.9), math.max(s * 29.9, s * 31.9)
		WB.rect(face, "Pier", m0, B.cz - 1.0, m1, B.cz + 1.0, 0, 4.1, STONEWALL)
		WB.rect(face, "PierCap", m0 - 0.2, B.cz - 1.2, m1 + 0.2, B.cz + 1.2, 4.1, 4.5, L.stone)
		-- lamps at each end and the middle, on the sidewalk by the parapet
		for _, z in { B.z0 + 1.5, B.cz, B.z1 - 1.5 } do
			WB.lamp(face, V(s * 28.7, 0.8, z), nil, true) -- bronze: the bridge's alone
		end
	end
	-- planting at the four corners, where the bridge meets the banks
	local beds = WB.model(m, "Planting")
	for _, s in { -1, 1 } do
		WB.bed(beds, V(s * 37.6, 0, -377.2), { { 0, 0, 2.3 }, { s * 2.2, -0.6, 1.8 } }, 60 + s)
		WB.bed(beds, V(s * 37.6, 0, -338.4), { { 0, 0, 2.2 }, { s * 2.0, 0.3, 1.6 } }, 70 + s)
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Monument: "Welcome to Westbridge", facing traffic arriving over the bridge (+Z).
----------------------------------------------------------------------------------------------------
function Entrance.monument()
	local m = section("Monument")
	local x0, x1, z0, z1 = MON.x0, MON.x1, MON.z0, MON.z1
	WB.rect(m, "BedCurb", x0, z0, x1, z0 + 0.6, 0, 0.9, SAND)
	WB.rect(m, "BedCurb", x0, z1 - 0.6, x1, z1, 0, 0.9, SAND)
	WB.rect(m, "BedCurb", x0, z0 + 0.6, x0 + 0.6, z1 - 0.6, 0, 0.9, SAND)
	WB.rect(m, "BedCurb", x1 - 0.6, z0 + 0.6, x1, z1 - 0.6, 0, 0.9, SAND)
	WB.rect(m, "Soil", x0 + 0.6, z0 + 0.6, x1 - 0.6, z1 - 0.6, 0, 0.75, L.mulch)
	WB.noGrass(m, x0 - 0.5, z0 - 0.5, x1 + 0.5, z1 + 0.5)
	local B = 0.75
	local cx = (x0 + x1) / 2
	local wz0, wz1 = -402, -398
	local wall = WB.model(m, "Wall")
	WB.rect(wall, "Plinth", cx - 18.5, wz0 - 0.5, cx + 18.5, wz1 + 0.5, B - 0.15, 1.5, L.stone)
	WB.rect(wall, "Body", cx - 15.5, wz0, cx + 15.5, wz1, 1.5, 7.0, BRICK)
	for _, s in { -1, 1 } do
		local a, b = math.min(cx + s * 15.5, cx + s * 18), math.max(cx + s * 15.5, cx + s * 18)
		WB.rect(wall, "Pier", a, wz0 - 0.3, b, wz1 + 0.3, 1.5, 7.6, BRICK)
		WB.rect(wall, "PierCap", a - 0.3, wz0 - 0.6, b + 0.3, wz1 + 0.6, 7.6, 8.2, L.stone)
		Build.part(wall, "Finial", V(1.1, 1.1, 1.1), CFrame.new(cx + s * 16.75, 8.75, (wz0 + wz1) / 2), { color = L.stone.color, finish = L.stone.finish, shape = Enum.PartType.Ball })
	end
	WB.rect(wall, "Coping", cx - 15.5, wz0 - 0.3, cx + 15.5, wz1 + 0.3, 7.0, 7.5, L.stone)
	WB.rect(wall, "Crest", cx - 7, wz0 + 0.4, cx + 7, wz1 - 0.4, 7.5, 9.0, BRICK)
	WB.rect(wall, "CrestCap", cx - 7.3, wz0 + 0.1, cx + 7.3, wz1 - 0.1, 9.0, 9.5, L.stone)
	WB.rect(wall, "Panel", cx - 13, wz1, cx + 13, wz1 + 0.25, 2.3, 6.4, L.stone)
	-- raised metal letters: a dark shadow layer, and the bronze letters just in front of it
	local function letters(text, y0, y1, w)
		local z = wz1 + 0.25
		local sh = WB.rect(wall, "LetterShadow", cx - w / 2 + 0.07, z, cx + w / 2 + 0.07, z + 0.02, y0 - 0.07, y1 - 0.07, GHOST)
		WB.signText(sh, Enum.NormalId.Back, text, SERIF, rgb(52, 40, 26), 40)
		local face = WB.rect(wall, "Letters", cx - w / 2, z + 0.08, cx + w / 2, z + 0.1, y0, y1, GHOST)
		WB.signText(face, Enum.NormalId.Back, text, SERIF, rgb(196, 156, 92), 40)
	end
	letters("WELCOME TO", 5.55, 6.2, 9)
	letters("WESTBRIDGE", 3.2, 5.35, 23)
	-- (12.3 review) the tagline: small, understated, a plain dark bronze italic (no raised layer)
	local tag = WB.rect(wall, "Tagline", cx - 7, wz1 + 0.25, cx + 7, wz1 + 0.27, 2.5, 2.98, GHOST)
	WB.signText(tag, Enum.NormalId.Back, "Where Opportunity Begins", Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Regular, Enum.FontStyle.Italic), rgb(112, 86, 50), 60)
	-- the bridge emblem on the crest: a bronze arch, its deck and the water under it
	local ez, ey, er = wz1 - 0.4 + 0.06, 7.75, 0.85
	for k = 0, 6 do
		local a = math.rad(-75 + k * 25)
		Build.part(wall, "Emblem", V(0.42, 0.2, 0.12), CFrame.new(cx + er * math.sin(a), ey + er * math.cos(a), ez) * CFrame.Angles(0, 0, -a), BRONZE)
	end
	WB.rect(wall, "Emblem", cx - 1.6, ez - 0.06, cx + 1.6, ez + 0.06, ey + er + 0.02, ey + er + 0.17, BRONZE)
	for _, dx in { -0.75, 0.75 } do
		WB.rect(wall, "Emblem", cx + dx - 0.45, ez - 0.06, cx + dx + 0.45, ez + 0.06, ey - 0.1, ey, BRONZE)
	end
	-- the back, for traffic leaving Westbridge
	local back = WB.rect(wall, "BackPanel", cx - 10, wz0 - 0.25, cx + 10, wz0, 3.0, 5.6, L.stone)
	WB.signText(back, Enum.NormalId.Front, "THANK YOU FOR VISITING\nWESTBRIDGE", SERIF, rgb(96, 74, 40), 40)
	-- warm uplights in the bed (no shadows; cheap). Tagged WestbridgeNightLight so a future
	-- day/night cycle can switch them on at dusk and off by day.
	for _, x in { cx - 11, cx, cx + 11 } do
		local f = Build.part(m, "Uplight", V(0.6, 0.35, 0.6), CFrame.new(x, B + 0.2, wz1 + 3.2) * CFrame.Angles(math.rad(-28), 0, 0), L.metal)
		local sl = Instance.new("SpotLight")
		sl.Face = Enum.NormalId.Top
		sl.Angle = 70
		sl.Range = 12
		sl.Brightness = 2.5
		sl.Color = rgb(255, 214, 170)
		sl.Shadows = false
		sl.Parent = f
		f:AddTag("WestbridgeNightLight")
	end
	-- planting: a boxwood hedge behind, two rows of flowers in front, small maples at the ends
	local plants = WB.model(m, "Planting")
	WB.hedge(plants, V(x0 + 2.4, 0, -405.6), V(x1 - 2.4, 0, -405.6), 41, B - 0.3)
	local r = Random.new(43)
	local front = { "ParkCatmint", "ParkAlyssum" }
	local i = 0
	for x = x0 + 2, x1 - 2, 2.4 do
		i += 1
		local kind = front[i % 2 + 1]
		Scene.place(plants, kind, CFrame.new(x, B, -393.7) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), kind == "ParkAlyssum" and 1.6 or 1.1)
	end
	local second = { "ParkSalvia", "ParkHydrangea", "ParkPhlox" }
	i = 0
	for x = x0 + 3, x1 - 3, 3.2 do
		local nearLight = math.abs(x - (cx - 11)) < 1.6 or math.abs(x - cx) < 1.6 or math.abs(x - (cx + 11)) < 1.6
		if not nearLight then
			i += 1
			Scene.place(plants, second[i % 3 + 1], CFrame.new(x, B, -396.1) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.95, 1.15))
		end
	end
	WB.tree(plants, "StoreMaple", x0 + 3.4, -400, 0.42, 501, B)
	WB.tree(plants, "StoreMaple", x1 - 3.4, -400, 0.42, 502, B)
	return m
end

----------------------------------------------------------------------------------------------------
-- Trail: the Maple Creek Trail, both halves, and where it crosses the boulevard.
----------------------------------------------------------------------------------------------------
function Entrance.trail()
	local m = section("Trail")
	local g = greybox("Roads/Maple Creek Trail")
	if g then
		for _, p in g:GetChildren() do
			if p.Name == "Trail" then WB.setAside(p, "Entrance") end
		end
	end
	local T = TRAIL
	local zc = (T.z0 + T.z1) / 2
	local w = T.z1 - T.z0
	for _, s in { -1, 1 } do
		local half = WB.model(m, s == -1 and "West" or "East")
		local x0, x1 = math.min(s * T.x0, s * T.x1), math.max(s * T.x0, s * T.x1)
		WB.rect(half, "Surface", x0, T.z0, x1, T.z1, 0, T.top, TRAIL_LOOK)
		WB.noGrass(half, x0, T.z0 - 1, x1, T.z1 + 1)
		for _, dz in { -(w / 2 - 0.45), w / 2 - 0.45 } do
			WB.rect(half, "EdgeLine", x0 + 0.4, zc + dz - 0.12, x1 - 0.4, zc + dz + 0.12, T.top, T.top + 0.03, L.paint)
		end
		for x = T.x0 + 5, T.x1 - 4, 12 do
			WB.rect(half, "CenterDash", s * x - 3, zc - 0.12, s * x + 3, zc + 0.12, T.top, T.top + 0.03, L.yellow)
		end
		-- up onto the sidewalk (0.8), and a curb ramp down to the road (as at the Commons Loop)
		Build.part(half, "Ramp", V(w, 0.5, 3), CFrame.new(s * (WALK + 1.5), T.top + 0.25, zc) * CFrame.Angles(0, s == -1 and math.pi / 2 or -math.pi / 2, 0), { class = "WedgePart", color = TRAIL_LOOK.color, finish = TRAIL_LOOK.finish })
		Build.part(half, "CurbRamp", V(w, 0.6, 3), CFrame.new(s * 22.5, ROAD_Y + 0.3, zc) * CFrame.Angles(0, s == -1 and -math.pi / 2 or math.pi / 2, 0), { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
	end
	-- the crossing: zebra stripes, green bike-crossing edges and stop lines
	local cross = WB.model(m, "Crossing")
	WB.crosswalk(cross, V(-24, 0, zc), V(24, 0, zc), w + 2, ROAD_Y)
	for _, dz in { -(w / 2 + 1.4), w / 2 + 1.4 } do
		WB.line(cross, V(-24, 0, zc + dz), V(24, 0, zc + dz), 0.8, BIKE_GREEN, ROAD_Y)
	end
	WB.line(cross, V(3, 0, zc + 9), V(24, 0, zc + 9), 0.8, L.paint, ROAD_Y) -- northbound
	WB.line(cross, V(-24, 0, zc - 9), V(-3, 0, zc - 9), 0.8, L.paint, ROAD_Y) -- southbound
	-- benches facing the creek, trail signs, path lights near the boulevard
	local fur = WB.model(m, "Furniture")
	for _, x in { 70, 190, 330, 470 } do
		for _, s in { -1, 1 } do
			local bx = s * x
			WB.rect(fur, "BenchPad", bx - 3.4, T.z0 - 4.2, bx + 3.4, T.z0, 0, T.top, L.pavers)
			WB.bench(fur, V(bx, T.top, T.z0 - 2.4), V(bx, 0, -360))
		end
	end
	for _, s in { -1, 1 } do -- (12.3 review) the trail-sign standard: walnut posts, gabled caps
		WB.trailSign(fur, V(s * 44, 0, T.z0 - 3.4), true, "MAPLE CREEK\nTRAIL", GREEN, CREAM, SERIF)
	end
	for _, s in { -1, 1 } do
		for x = 52, 252, 40 do
			local bx, bz = s * x, T.z1 + 0.9
			if free(bx, bz, 0.6, 1, 4) then bollard(fur, V(bx, 0, bz)) end
		end
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Boulevard: the finished road, paint, medians, sidewalks, lamps and street trees.
----------------------------------------------------------------------------------------------------
local function median(parent, z0, z1, planted, seed)
	local md = WB.model(parent, planted and "Median" or "BridgeMedian")
	local curb = planted and L.walk or L.stone
	WB.rect(md, "Base", -3, z0, 3, z1, 0, 0.55, L.walk)
	WB.rect(md, "Curb", -3, z0, -2.5, z1, 0.55, 0.8, curb)
	WB.rect(md, "Curb", 2.5, z0, 3, z1, 0.55, 0.8, curb)
	WB.rect(md, "Curb", -2.5, z0, 2.5, z0 + 0.5, 0.55, 0.8, curb)
	WB.rect(md, "Curb", -2.5, z1 - 0.5, 2.5, z1, 0.55, 0.8, curb)
	if not planted then
		WB.rect(md, "Paving", -2.5, z0 + 0.5, 2.5, z1 - 0.5, 0.55, 0.72, FLAGS)
		return md
	end
	WB.rect(md, "Lawn", -2.5, z0 + 0.5, 2.5, z1 - 0.5, 0.55, 0.72, L.lawn)
	local r = Random.new(seed)
	local a, b = z0 + 9, z1 - 9 -- keep the ends low, for drivers' sightlines
	local trees = {}
	if b - a < 4 then
		table.insert(trees, (z0 + z1) / 2)
	else
		local n = math.floor((b - a) / 24) + 1
		for i = 0, n - 1 do
			table.insert(trees, if n == 1 then (a + b) / 2 else a + (b - a) * i / (n - 1))
		end
	end
	for i, z in trees do
		WB.disc(md, "Mulch", V(0, 0, z), 1.8, 0.72, 0.78, L.mulch)
		WB.tree(md, "StoreOak", r:NextNumber(-0.3, 0.3), z, 0.55, seed * 31 + i, 0.72) -- oaks only: their upright crowns clear vans and box trucks in the lanes (12.3 review)
		for _, dz in { -2.7, 2.7 } do
			Scene.place(md, "Boxwood", CFrame.new(r:NextNumber(-0.5, 0.5), 0.72, z + dz) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.9, 1.1))
		end
		if trees[i + 1] then
			local mz = (z + trees[i + 1]) / 2
			for _, dz in { -1.8, 0, 1.8 } do
				Scene.place(md, dz == 0 and "ParkSalvia" or "ParkGrass", CFrame.new(r:NextNumber(-0.6, 0.6), 0.72, mz + dz) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.9, 1.1))
			end
		end
	end
	return md
end

function Entrance.boulevard()
	local m = section("Boulevard")
	-- the greybox pieces: asphalt and bike lanes go (the whole length); sidewalks and medians go
	-- where this stretch is landscaped (Downtown's stay for Downtown)
	local keepZ = LANDSCAPED[1] - 6
	local sources = {}
	local blvd = greybox("Roads/Westbridge Boulevard")
	if blvd then for _, p in blvd:GetChildren() do table.insert(sources, p) end end
	local done = setAside("Boulevard")
	if done then for _, p in done:GetChildren() do table.insert(sources, p) end end
	local walks = WB.model(m, "Sidewalks")
	for _, p in sources do
		if p:IsA("BasePart") and p.Name ~= "Name" then
			local zBot, zTop = p.Position.Z - p.Size.Z / 2, p.Position.Z + p.Size.Z / 2
			if p.Name == "Asphalt" or p.Name == "BikeLane" then
				WB.setAside(p, "Boulevard")
			elseif zBot >= keepZ then
				if p.Name == "Sidewalk" then
					for _, piece in gaps(zBot, zTop, WALKZONES) do
						WB.rect(walks, "Sidewalk", p.Position.X - p.Size.X / 2, piece[1], p.Position.X + p.Size.X / 2, piece[2], 0, 0.8, L.walk)
					end
				end
				WB.setAside(p, "Boulevard")
			elseif p:IsDescendantOf(workspace) and (p.Name == "Sidewalk" or p.Name == "Median") then
				-- Downtown's greybox stretch stops short of Commerce Way's wider sidewalk and crosswalk
				local zMax = p.Name == "Sidewalk" and WALKZONES[2][1] or CROSSINGS[5][1] + 2
				if zTop > zMax then
					if p:GetAttribute("GreyboxSize") == nil then
						p:SetAttribute("GreyboxSize", p.Size)
						p:SetAttribute("GreyboxPosition", p.Position)
					end
					p.Size = V(p.Size.X, p.Size.Y, zMax - zBot)
					p.Position = V(p.Position.X, p.Position.Y, (zBot + zMax) / 2)
				end
			end
		end
	end
	local road = WB.model(m, "Road")
	for _, p in gaps(-1215, -243, STREETS) do
		WB.rect(road, "Asphalt", -24, p[1], 24, p[2], 0, ROAD_Y, L.asphalt)
	end
	local paint = WB.model(m, "Paint")
	for _, p in gaps(-1215, -243, CROSSINGS) do
		for _, s in { -1, 1 } do
			WB.rect(paint, "BikeLane", math.min(s * 20, s * 24), p[1], math.max(s * 20, s * 24), p[2], ROAD_Y, ROAD_Y + 0.02, BIKE_GREEN)
			WB.rect(paint, "EdgeLine", s * 19.8 - 0.18, p[1], s * 19.8 + 0.18, p[2], ROAD_Y, ROAD_Y + 0.03, L.paint)
		end
	end
	local meds = WB.model(m, "Medians")
	for i, md in MEDIANS do
		median(meds, md[1], md[2], md[3], 40 + i)
		for _, s in { -1, 1 } do
			WB.rect(paint, "MedianLine", s * 3.5 - 0.15, md[1], s * 3.5 + 0.15, md[2], ROAD_Y, ROAD_Y + 0.03, L.yellow)
		end
	end
	task.wait()
	-- lamps on the sidewalks about every 60 (the bridge has its own), then street trees about
	-- every 30 just outside the sidewalks, each where nothing else stands
	local lamps = WB.model(m, "Lamps")
	for _, s in { -1, 1 } do
		local last = math.huge
		for z = LANDSCAPED[2] - 8, LANDSCAPED[1] + 4, -3 do
			if math.abs(z - last) >= 56 and not within(z, CROSSINGS, 3) and not within(z, { { -384, -330 } }, 0) and free(s * 25.3, z, 1.2, 1.0, 6) then
				WB.lamp(lamps, V(s * 25.3, 0.8, z))
				last = z
			end
		end
	end
	local trees = WB.model(m, "StreetTrees")
	local k = 0
	for _, s in { -1, 1 } do
		local last = math.huge
		for z = LANDSCAPED[2] - 9, LANDSCAPED[1] + 2, -3 do
			if math.abs(z - last) >= 28 and not within(z, CROSSINGS, 4) and not within(z, { { -386, -316 } }, 0) and free(s * 37, z, 2.5, 0.15, 5) then
				k += 1
				local maple = k % 2 == 0
				-- (12.3 review) none just south of the monument, so drivers and walkers coming over
				-- the bridge can read it (the rest of the row is unchanged)
				if not (s == 1 and z > MON.z0 - 1 and z < MON.z1 + 12) then
					WB.tree(trees, maple and "StoreMaple" or "StoreOak", s * 37, z, maple and 0.95 or 0.85, 300 + k)
				end
				last = z
			end
		end
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Markers: the greybox floor films over finished areas made invisible (their labels are separate
-- parts and stay); the boundary line's stretch across the finished Commons set aside.
----------------------------------------------------------------------------------------------------
function Entrance.markers()
	local d = greybox("Districts")
	if not d then return nil end
	for _, n in { "Greenbelt", "Westbridge Commons", "Commerce Park" } do
		local p = d:FindFirstChild(n)
		if p and p.Transparency < 1 then
			p:SetAttribute("GreyboxTransparency", p.Transparency)
			p.Transparency = 1
		end
	end
	local b = d:FindFirstChild("Boundary")
	if b and math.abs(b.Size.X - 1200) < 1 then
		for _, s in { -1, 1 } do
			local piece = b:Clone()
			piece.Size = V(400, b.Size.Y, b.Size.Z)
			piece.Position = V(s * 400, b.Position.Y, b.Position.Z)
			piece.Parent = d
		end
		WB.setAside(b, "Entrance")
	end
	return nil
end

local SECTIONS = {
	Creek = Entrance.creek,
	Bridge = Entrance.bridge,
	Monument = Entrance.monument,
	Trail = Entrance.trail,
	Boulevard = Entrance.boulevard,
	Markers = Entrance.markers,
}

function Entrance.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local fn = SECTIONS[name]
	assert(fn, "unknown section " .. tostring(name))
	local m = fn()
	return m, m and WB.countParts(m) or 0
end

return Entrance
