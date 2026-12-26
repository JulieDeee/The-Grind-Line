--!nocheck
-- (Milestone 12.3b) Westbridge Bridge and entrance:
--   Creek     Maple Creek deepened into a real creek that bends gently (straight under the bridge):
--             grass banks, mud at the waterline, part water, rocks, reeds and wispy grasses in
--             clusters, willows, oaks and maples along both sides, pines and shrubs screening
--             Commerce Park.
--   Bridge    a stone arch bridge: masonry body with one segmental arch, limestone arch stones and
--             keystone, a string course, low parapets (3 above the sidewalk) with limestone coping,
--             end piers with bronze "Maple Creek" plaques, lamps at each end and the middle, and
--             planting at the four corners.
--   Monument  "Welcome to Westbridge": a brick-and-limestone wall with raised metal letters and a
--             small bridge emblem, in a sandstone-edged planted bed, lit by uplights.
--   Trail     the Maple Creek Trail (red-brown like the Commons Loop: the Bicycle Club's route),
--             bending with the creek and clear of the tree-line trunks; its boulevard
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
-- (12.3 water pass, 2026-12-16) The creek's course: straight under the bridge and its approaches
-- (|x| < 46), then gentle bends and a width that comes and goes (water about 9 to 26 wide), so it
-- reads as a natural waterway rather than a drainage canal. ENV: how far the ground is opened for
-- it; the banks fill back in to the curve.
local ENV = { n = -393, s = -323 }
local function ease(a)
	a = math.clamp(a, 0, 1)
	return a * a * (3 - 2 * a)
end
local function bend(x)
	return ease((math.abs(x) - 46) / 70)
end
local function creekMid(x)
	return -357 + bend(x) * (9.0 * math.sin(0.0158 * x + 0.9) + 3.2 * math.sin(0.041 * x + 2.2))
end
local function creekHalf(x)
	return 15 + bend(x) * (2.6 * math.sin(0.0205 * x + 0.35) + 1.2 * math.sin(0.055 * x + 1.7))
end
-- the top of the bank: side -1 the north (Westbridge) bank, 1 the south (Maplewood) bank
local function creekEdge(x, side)
	return creekMid(x) + side * creekHalf(x)
end
-- Maple Creek Trail's centre line: straight at the boulevard (its crossing, and Maplewood's trees
-- beside it), then following the creek's south bank 11 back from its near edge, smoothed so it
-- bends gently (at least 6.8 from the bank, 7.4 at the benches).
local function trailMid(x)
	local s, n = 0, 0
	for dx = -24, 24, 6 do
		s += creekEdge(x + dx, 1)
		n += 1
	end
	local follow = s / n + 15
	local k = ease((math.abs(x) - 50) / 50)
	return -331 + k * (follow + 331)
end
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
-- the cross streets and their sidewalks; and (2026-12-17) the town line's taper, where Streets
-- TownLine carries Maplewood's sidewalks on into these
local WALKZONES = { { -456, -414 }, { -791, -749 }, { -1056, -1024 }, { -279, -242 } }
local PAINT_FROM = -283 -- (2026-12-17) the bike lanes and edge lines start after the town line's taper
-- (2026-12-19) where the boulevard meets the Enterprise Center's turning circle: its asphalt stops at
-- z -1150, where the circle's flare begins, and its bike lanes and edge lines at -1166, before the
-- flare (EnterpriseCenter.luau builds the circle; docs/world/ENTERPRISE_CENTER_PLAN.md section 3)
local BLVD_END = -1150
local PAINT_END = -1166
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
local WATER = { color = rgb(64, 96, 86), finish = { material = Enum.Material.SmoothPlastic }, transparency = 0.22, reflectance = 0.08, collide = false, shadow = false } -- (12.3 water pass) a muted blue-green; glass mirrored the sky bright blue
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
-- ground, so the bridge's arch shows. (12.3 water pass) The creek bends gently and its width comes
-- and goes, straight only under the bridge; the ground is opened for the bends and the banks fill
-- back in to the curve. A natural edge: grass shelves and earth margins jut out unevenly at the
-- waterline, rocks sit half in the water, reeds and wispy grasses stand in irregular clusters along
-- about 35% of each bank, willows lean over the water, and mature oaks, smaller maples and (in front
-- of Commerce Park) pines and shrubs stand back in clusters with open stretches between. Flowers
-- stay by the bridge, the benches and the trail signs. The water ripples, drifting downstream.
----------------------------------------------------------------------------------------------------
local SHELF = { color = rgb(90, 130, 60), finish = { material = Enum.Material.Grass } }
local GROUND = { color = rgb(96, 138, 66), finish = { material = Enum.Material.Grass } } -- Westbridge's ground
local SLOPE = CREEK.upper + CREEK.lower -- (water pass) one even slope from the top of the bank to its toe
local WATERLINE = SLOPE * CREEK.water / CREEK.toe -- in from the top edge
local WILLOWS = { -- { x, height, side }: the north bank's eight, and three on the south bank
	{ -152, 27, -1 }, { 118, 30, -1 }, { 216, 26, -1 }, { 338, 29, -1 },
	{ -440, 28, -1 }, { -300, 26, -1 }, { 470, 27, -1 }, { 600, 29, -1 },
	{ -236, 25, 1 }, { 262, 27, 1 }, { 548, 26, 1 },
}
-- { x, kind, scale, side, back, keep }: north of the creek, back from the top of the bank (the
-- greenbelt reaches about -397); south, back from the trail's far edge. (Julie, 2026-12-26) The north
-- bank's are street trees, a quarter smaller, except the close calls marked "keep": more than 40 from
-- Gateway Drive's edge, where the creek bends away from the street, or 9 or less from the bank's top.
local GROVES = {
	{ -640, "StoreOak", 1.25, -1, 15 },
	{ -590, "StorePine", 0.9, -1, 11 }, { -576, "StoreOak", 1.15, -1, 19 }, -- the Commerce Park screen, x -600 to -200
	{ -505, "StoreOak", 1.2, -1, 13 }, { -490, "StorePine", 0.85, -1, 20 },
	{ -420, "StorePine", 0.95, -1, 10, "keep" }, { -406, "StorePine", 0.8, -1, 18 },
	{ -352, "StoreOak", 1.25, -1, 14, "keep" },
	{ -282, "StoreMaple", 0.6, -1, 15 },
	{ -250, "StoreOak", 1.1, -1, 11 }, { -232, "StorePine", 0.9, -1, 19 },
	{ -110, "StoreMaple", 0.55, -1, 10 },
	{ 150, "StoreOak", 1.2, -1, 16 },
	{ 280, "StoreMaple", 0.6, -1, 9, "keep" }, { 296, "StoreOak", 1.15, -1, 18 },
	{ 430, "StoreOak", 1.25, -1, 14, "keep" },
	{ 520, "StoreMaple", 0.6, -1, 8, "keep" }, { 532, "StoreMaple", 0.5, -1, 15 },
	{ 650, "StoreOak", 1.2, -1, 14 },
	{ -640, "StoreOak", 1.2, 1, 10 }, { -600, "StoreMaple", 0.6, 1, 6 },
	{ -520, "StoreOak", 1.15, 1, 12 },
	{ -430, "StoreMaple", 0.6, 1, 5 }, { -418, "StoreMaple", 0.5, 1, 12 },
	{ -365, "StoreOak", 1.25, 1, 9 },
	{ -260, "StoreOak", 1.1, 1, 8 },
	{ -125, "StoreMaple", 0.55, 1, 6 },
	{ 140, "StoreMaple", 0.6, 1, 6 },
	{ 230, "StoreOak", 1.15, 1, 10 },
	{ 300, "StoreMaple", 0.55, 1, 5 },
	{ 390, "StoreOak", 1.2, 1, 9 },
	{ 455, "StoreMaple", 0.6, 1, 6 }, { 500, "StoreOak", 1.25, 1, 11 },
	{ 610, "StoreOak", 1.15, 1, 8 }, { 650, "StoreMaple", 0.55, 1, 5 },
	{ -100, "StoreMaple", 0.55, 1, 4 }, { 100, "StoreMaple", 0.55, 1, 4 }, -- shade near the bridge, where the trail was most exposed
	{ -175, "StoreOak", 1.15, 1, 8 }, { 175, "StoreOak", 1.1, 1, 7 },
	{ -320, "StoreMaple", 0.6, 1, 4 }, { 350, "StoreMaple", 0.5, 1, 4 },
	{ -560, "StoreMaple", 0.55, 1, 5 }, { 560, "StoreOak", 1.2, 1, 7 },
}
local BUFFER = { -584, -500, -414, -344, -244 } -- shrub drifts under the screen's trees
local SHRUBS = { "Boxwood", "ParkHydrangea", "ParkGrass", "Boxwood", "ParkGrass" }
-- The bridge's banks keep their flowering drifts: purple catmint and salvia, white alyssum, pink
-- phlox and ornamental grasses, with the odd rock. The benches and trail signs get small beds.
local BANK_PLANTS = { "ParkCatmint", "ParkSalvia", "ParkAlyssum", "ParkPhlox", "ParkGrass", "ParkCatmint", "ParkAlyssum" }
local FLOWERS = { "ParkCatmint", "ParkSalvia", "ParkAlyssum", "ParkPhlox", "ParkCatmint" }

-- The bank's height d in from its top edge.
local function bankY(d)
	return CREEK.toe * math.clamp(d, 0, SLOPE) / SLOPE
end

-- Flowering drifts on the banks beside the bridge (to x 70).
local function bankPlanting(life, pr, x, sx, edge, dir)
	if x > 70 or pr:NextNumber() > 0.9 then return end
	local kind = BANK_PLANTS[pr:NextInteger(1, #BANK_PLANTS)]
	for _ = 1, pr:NextInteger(3, 5) do
		local d = pr:NextNumber(0.5, 3.8)
		local k = pr:NextNumber() < 0.7 and kind or BANK_PLANTS[pr:NextInteger(1, #BANK_PLANTS)]
		Scene.place(life, k, CFrame.new(sx * (x + pr:NextNumber(-3.5, 3.5)), bankY(d) - 0.15, edge + dir * d) * CFrame.Angles(0, pr:NextNumber(0, 6.28), 0), pr:NextNumber(1.0, 1.4))
	end
	if pr:NextNumber() < 0.3 then
		local d = pr:NextNumber(1.5, 3)
		rock(life, pr, sx * (x + pr:NextNumber(-4, 4)), bankY(d) - 0.2, edge + dir * d, pr:NextNumber(0.9, 1.6))
	end
end

-- One bank's waterline east and west of the bridge, following the bends: overlapping grass shelves
-- and earth margins, sometimes a stretch of open bank; every so often rocks half in the water.
-- side: -1 the north bank, 1 the south.
local function bankEdge(shore, life, r, side, pr)
	local dir = -side -- toward the water
	for _, sx in { -1, 1 } do
		local x, nextCluster = 37 + r:NextNumber(0, 4), 40 + r:NextNumber(0, 25)
		while x < 690 do
			local near = x < 220
			local edge = creekEdge(sx * x, side)
			local wl = edge + dir * WATERLINE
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
				for _ = 1, r:NextInteger(2, near and 5 or 4) do -- rocks half in the water
					rock(life, r, sx * (x + r:NextNumber(-3, 3)), CREEK.water - 0.1, tip + dir * r:NextNumber(-0.6, 0.8), r:NextNumber(1.1, 2.4))
				end
				nextCluster = x + (near and r:NextNumber(22, 48) or r:NextNumber(60, 130))
			end
			bankPlanting(life, pr, x, sx, edge, dir)
			x += near and r:NextNumber(6, 13) or r:NextNumber(14, 34)
			if r:NextNumber() < 0.22 then
				x += r:NextNumber(8, 22) -- open bank
			end
		end
	end
end

-- Reeds and wispy grasses in irregular stands along about 35% of a bank: stands of 3 to 13 (now and
-- then a long one), gaps of 6 to 30, each plant its own size, turn and spot, from just in the water
-- to a few studs up the bank.
local function bankGrasses(life, side, seed)
	local dir = -side
	for _, sx in { -1, 1 } do
		local g = Random.new(seed + (sx + 1) * 50)
		local x = 36 + g:NextNumber(0, 12)
		while x < 690 do
			local len = g:NextNumber() < 0.15 and g:NextNumber(14, 24) or g:NextNumber(3, 13)
			local step = g:NextNumber(1.3, 2.3) -- a dense or a loose stand
			local px = x
			while px < x + len do
				local edge = creekEdge(sx * px, side)
				local up = g:NextNumber(-1.0, 3.4) -- up the bank from the waterline (below 0: in the water)
				local d = WATERLINE - up
				local y = up < 0 and CREEK.water - 0.12 or bankY(d) - 0.12
				Scene.place(life, "ParkGrass", CFrame.new(sx * px + g:NextNumber(-0.6, 0.6), y, edge + dir * d) * CFrame.Angles(0, g:NextNumber(0, 6.28), 0), g:NextNumber(0.7, 1.55))
				px += step * g:NextNumber(0.6, 1.4)
			end
			x += len + g:NextNumber(6, 30)
		end
	end
end

-- The ground opened for the bends: Westbridge's ground pieces that met the old straight creek
-- (z -372) end at ENV.n, and the greybox's ground south of it (NorthA) is set aside for a piece
-- from ENV.s. Runs once (afterwards nothing meets z -372 and NorthA is gone).
local function openGround()
	local wb = workspace:FindFirstChild("Westbridge")
	local ground = wb and wb:FindFirstChild("Ground")
	if not ground then return end
	for _, p in ground:GetChildren() do
		if p:IsA("Part") and math.abs(p.Position.Z + p.Size.Z / 2 - CREEK.z0) < 0.05 then
			local z0 = p.Position.Z - p.Size.Z / 2
			p.Size = V(p.Size.X, p.Size.Y, ENV.n - z0)
			p.Position = V(p.Position.X, p.Position.Y, (z0 + ENV.n) / 2)
		end
	end
	local north = greybox("Ground/NorthA")
	if north then
		WB.rect(ground, "Ground", -700, ENV.s, 700, north.Position.Z + north.Size.Z / 2, -2, 0, GROUND)
		WB.setAside(north, "Entrance")
	end
end

-- One stretch of bank from xa to xb on one side: an even slope from the top edge down to the toe,
-- mud under it to the bed, and the ground from the top edge back to where the opened ground
-- resumes. Each piece runs a little past its ends, so the joints at the bends never gap.
local function bankPiece(parent, xa, xb, side)
	local c = CREEK
	local a, b = V(xa, 0, creekEdge(xa, side)), V(xb, 0, creekEdge(xb, side))
	local u = (b - a).Unit
	local o = side == -1 and V(u.Z, 0, -u.X) or V(-u.Z, 0, u.X) -- away from the water
	local len = (b - a).Magnitude + 1.2
	local mid = (a + b) / 2
	local function at(p) -- local +Z along o: a wedge's high side at the top of the bank
		return CFrame.fromMatrix(p, V(o.Z, 0, -o.X), V(0, 1, 0))
	end
	Build.part(parent, "Bank", V(len, -c.toe, SLOPE), at(mid - o * (SLOPE / 2) + V(0, c.toe / 2, 0)), { class = "WedgePart", color = L.ground.color, finish = L.ground.finish })
	Build.part(parent, "Fill", V(len, c.toe - c.bed, SLOPE), at(mid - o * (SLOPE / 2) + V(0, (c.toe + c.bed) / 2, 0)), BEDMUD)
	local envZ = side == -1 and ENV.n or ENV.s
	local reach = math.max(math.abs(a.Z - envZ), math.abs(b.Z - envZ)) + 3
	Build.part(parent, "Ground", V(len, 2, reach), at(mid + o * (reach / 2) + V(0, -1, 0)), GROUND)
end

----------------------------------------------------------------------------------------------------
-- (Q-T1, Julie's phone playtest 2026-12-19) The trail's trees stand back from it: no leaf or branch
-- over the trail or within CLEAR of its edges, measured from each tree as it stands (its random turn
-- included), so nothing brushes a rider and the camera behind a bicycle stays clear. Trees are moved,
-- never removed: each keeps its kind, size and turn. The creek places its trees by this rule, and
-- the Clearance section moves the ones already standing.
----------------------------------------------------------------------------------------------------
local CLEAR = 2.5
local HALF_W = (TRAIL.z1 - TRAIL.z0) / 2

-- A placed model's reach from its pivot: west and east (x offsets), north (-Z) and south (+Z).
local function spread(model)
	local at = model:GetPivot().Position
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			local cf, s = p.CFrame, p.Size / 2
			local hx = math.abs(cf.XVector.X) * s.X + math.abs(cf.YVector.X) * s.Y + math.abs(cf.ZVector.X) * s.Z
			local hz = math.abs(cf.XVector.Z) * s.X + math.abs(cf.YVector.Z) * s.Y + math.abs(cf.ZVector.Z) * s.Z
			x0, x1 = math.min(x0, p.Position.X - hx), math.max(x1, p.Position.X + hx)
			z0, z1 = math.min(z0, p.Position.Z - hz), math.max(z1, p.Position.Z + hz)
		end
	end
	return x0 - at.X, x1 - at.X, at.Z - z0, z1 - at.Z
end

-- The trail's nearest edge across world x0..x1: side 1 its south edge (the largest z), side -1 its
-- north edge (the smallest z); nil where the span misses the trail.
local function trailEdge(x0, x1, side)
	local best
	for x = math.floor(x0), math.ceil(x1) do
		local ax = math.abs(x)
		if ax >= TRAIL.x0 and ax <= TRAIL.x1 then
			local e = trailMid(x) + side * HALF_W
			if best == nil or (side == 1 and e > best) or (side == -1 and e < best) then best = e end
		end
	end
	return best
end

-- Is a tree standing at (x, z) clear of the trail? Trees south of it (side 1) keep their leaves
-- CLEAR beyond its south edge, and the south bank's willows beyond its north edge.
local function trailClear(model, x, z, side)
	local w, e, north, south = spread(model)
	if side == 1 then
		local edge = trailEdge(x + w, x + e, 1)
		return edge == nil or z - north >= edge + CLEAR - 0.01, edge and edge + CLEAR + north
	end
	local edge = trailEdge(x + w, x + e, -1)
	return edge == nil or z + south <= edge - CLEAR + 0.01, edge and edge - CLEAR - south
end

-- Moves a placed tree in x/z only (its turn and height kept), carrying its sway base along.
local function shift(model, x, z)
	local at = model:GetPivot()
	local d = V(x - at.X, 0, z - at.Z)
	if d.Magnitude < 0.01 then return end
	if model:GetAttribute("MovedFrom") == nil then model:SetAttribute("MovedFrom", V(at.X, at.Y, at.Z)) end
	model:PivotTo(at + d)
	local base = model:GetAttribute("TreeBase")
	if typeof(base) == "Vector3" then model:SetAttribute("TreeBase", base + d) end
end

-- A grove tree south of the trail, standing at (x, z) with its list's `back`: moved back until its
-- leaves clear the trail (with 40% of its old spread kept, so the row doesn't line up), then on in
-- 3-stud steps to a free spot. Returns where it stands, and whether that spot is clear.
local function standBack(tree, x, z, back)
	local ok, need = trailClear(tree, x, z, 1)
	if ok then return z, true end
	local target = need + 0.4 * back
	for k = 0, 8 do
		local tz = target + k * 3
		if free(x, tz, 2, 0.4, 9, { tree }) then
			shift(tree, x, tz)
			return tz, true
		end
	end
	shift(tree, x, target)
	return target, false
end

-- A willow on the south bank whose canopy reaches the trail goes across to the north bank's line
-- (6 back from the top of the bank), sliding along it to a free spot; willows stay by the water.
local function willowAcross(tree, x, z)
	if trailClear(tree, x, z, -1) then return x, z, true end
	for _, dx in { 0, 6, -6, 12, -12, 18, -18 } do
		local nx = x + dx
		local nz = creekEdge(nx, -1) - 6
		if free(nx, nz, 2.5, 0.4, 9, { tree }) then
			shift(tree, nx, nz)
			return nx, nz, true
		end
	end
	return x, z, false
end

function Entrance.creek()
	local m = section("Creek")
	WB.setAside(greybox("Ground/MapleCreek"), "Entrance")
	WB.setAside(greybox("Ground/CreekBed"), "Entrance")
	openGround()
	local c, X = CREEK, 700
	WB.rect(m, "Bed", -X, ENV.n, X, ENV.s, -7.5, c.bed, BEDMUD)
	-- the banks: one straight piece each side under the bridge, then 16-stud pieces round the bends
	local course = WB.model(m, "Course")
	local pts = {}
	for x = 46, X, 16 do table.insert(pts, x) end
	if pts[#pts] < X then table.insert(pts, X) end
	local xs = {}
	for i = #pts, 1, -1 do table.insert(xs, -pts[i]) end
	for _, x in pts do table.insert(xs, x) end
	for _, side in { -1, 1 } do
		for i = 1, #xs - 1 do
			bankPiece(course, xs[i], xs[i + 1], side)
		end
	end
	WB.ripples(WB.rect(m, "Water", -X, ENV.n + 4, X, ENV.s - 4, c.bed, c.water, WATER), 1.1)
	WB.noGrass(m, -X, ENV.n, X, ENV.s)
	-- the natural waterline, both banks
	local shore, life = WB.model(m, "Shore"), WB.model(m, "Banks")
	local r, pr = Random.new(12), Random.new(77)
	bankEdge(shore, life, r, -1, pr)
	bankEdge(shore, life, r, 1, pr)
	bankGrasses(life, -1, 300)
	bankGrasses(life, 1, 400)
	-- weeping willows leaning over the water
	local willows = WB.model(m, "Willows")
	for i, w in WILLOWS do
		local z = creekEdge(w[1], w[3]) + w[3] * (w[3] == -1 and 6 or 3)
		if free(w[1], z, 2.5, 0.4, 9) then
			local tree = WB.willow(willows, w[1], z, w[2], 40 + i)
			if tree and w[3] == 1 then willowAcross(tree, w[1], z) end -- (Q-T1)
		end
	end
	-- groves: mature oaks and smaller maples both sides; pines, oaks and shrubs screening Commerce Park
	local groves = WB.model(m, "Groves")
	for i, t in GROVES do
		local x, side, back = t[1], t[4], t[5]
		local z = side == -1 and math.max(creekEdge(x, -1) - back, -397) or trailMid(x) + 4 + back
		if free(x, z, 2, 0.4, 9) then
			-- (Julie, 2026-12-26) the street side's trees (side -1, Commerce Park's) are street trees, a
			-- quarter smaller; the far bank's (the trail's) and any marked "keep" (t[6]) keep their size
			local tree = WB.tree(groves, t[2], x, z, t[3], 900 + i, nil, side == 1 or t[6] == "keep")
			if tree and side == 1 then standBack(tree, x, z, back) end -- (Q-T1)
		end
	end
	local g = Random.new(55)
	for _, b in BUFFER do
		for _ = 1, g:NextInteger(4, 6) do
			local x = b + g:NextNumber(-11, 11)
			local z = math.max(creekEdge(x, -1) - g:NextNumber(6, 22), -397)
			if free(x, z, 1, 0.4, 4) then
				Scene.place(groves, SHRUBS[g:NextInteger(1, #SHRUBS)], CFrame.new(x, 0, z) * CFrame.Angles(0, g:NextNumber(0, 6.28), 0), g:NextNumber(0.9, 1.3))
			end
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
-- Trail: the Maple Creek Trail, both halves, and where it crosses the boulevard. (12.3 water pass)
-- It bends with the creek: straight at the boulevard, then following the south bank (trailMid).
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
	local function pt(x)
		return V(x, 0, trailMid(x))
	end
	local function across(x) -- across the trail, toward the creek
		local u = (pt(x + 1) - pt(x - 1)).Unit
		return V(u.Z, 0, -u.X)
	end
	for _, s in { -1, 1 } do
		local half = WB.model(m, s == -1 and "West" or "East")
		local xs = {}
		for x = T.x0, T.x1, 10 do table.insert(xs, s * x) end
		if math.abs(xs[#xs]) < T.x1 then table.insert(xs, s * T.x1) end
		local centre, north, south = {}, {}, {}
		local zmin, zmax = math.huge, -math.huge
		for i, x in xs do
			local p, n = pt(x), across(x)
			centre[i] = p
			north[i] = p + n * (w / 2 - 0.45)
			south[i] = p - n * (w / 2 - 0.45)
			zmin, zmax = math.min(zmin, p.Z), math.max(zmax, p.Z)
		end
		WB.path(half, "Surface", centre, w, 0, T.top, TRAIL_LOOK)
		WB.path(half, "EdgeLine", north, 0.24, T.top, T.top + 0.03, L.paint)
		WB.path(half, "EdgeLine", south, 0.24, T.top, T.top + 0.03, L.paint)
		for x = T.x0 + 5, T.x1 - 4, 12 do
			WB.strip(half, "CenterDash", pt(s * x - 3), pt(s * x + 3), 0.24, T.top, T.top + 0.03, L.yellow)
		end
		WB.noGrass(half, math.min(s * T.x0, s * T.x1), zmin - w / 2 - 1, math.max(s * T.x0, s * T.x1), zmax + w / 2 + 1)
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
	-- benches facing the creek with a small flower bed at each end, trail signs in flowers, path
	-- lights near the boulevard
	local fur, beds = WB.model(m, "Furniture"), WB.model(m, "Flowers")
	local fr = Random.new(88)
	local function flowerBed(at, n)
		for _ = 1, n do
			local a, d = fr:NextNumber(0, 6.28), fr:NextNumber(0.3, 1.8)
			Scene.place(beds, FLOWERS[fr:NextInteger(1, #FLOWERS)], CFrame.new(at.X + math.cos(a) * d, 0, at.Z + math.sin(a) * d) * CFrame.Angles(0, fr:NextNumber(0, 6.28), 0), fr:NextNumber(0.9, 1.3))
		end
	end
	for _, x in { 70, 190, 330, 470 } do
		for _, s in { -1, 1 } do
			local bx = s * x
			local n = across(bx)
			local along = V(-n.Z, 0, n.X)
			local at = pt(bx) + n * (w / 2 + 2.1)
			WB.strip(fur, "BenchPad", at - along * 3.4, at + along * 3.4, 4.2, 0, T.top, L.pavers)
			WB.bench(fur, V(at.X, T.top, at.Z), V(bx, 0, creekMid(bx)))
			for _, e in { -1, 1 } do
				flowerBed(at + along * (e * 5.8) + n * 0.4, 3)
			end
		end
	end
	for _, s in { -1, 1 } do -- (12.3 review) the trail-sign standard: walnut posts, gabled caps
		WB.trailSign(fur, V(s * 44, 0, T.z0 - 3.4), true, "MAPLE CREEK\nTRAIL", GREEN, CREAM, SERIF)
		for _, e in { -1, 1 } do
			flowerBed(V(s * 44 + e * 1.7, 0, T.z0 - 3.4), 3)
		end
	end
	-- path lights every 40 on the far side from the creek; the trees beside the trail are ignored
	-- (their canopies are overhead), but a light keeps 2.5 clear of a trunk, sliding along if needed
	local groves = m.Parent:FindFirstChild("Creek") and m.Parent.Creek:FindFirstChild("Groves")
	local trunks = {}
	if groves then
		for _, t in groves:GetChildren() do table.insert(trunks, t:GetPivot().Position) end
	end
	local function clearOfTrunks(b)
		for _, p in trunks do
			if (V(p.X, 0, p.Z) - V(b.X, 0, b.Z)).Magnitude < 2.5 then return false end
		end
		return true
	end
	for _, s in { -1, 1 } do
		for x = 52, 252, 40 do
			for _, dx in { 0, 3, -3, 6, -6 } do
				local b = pt(s * x + dx) - across(s * x + dx) * (w / 2 + 0.9)
				if clearOfTrunks(b) and free(b.X, b.Z, 0.6, 1, 4, { groves }) then
					bollard(fur, V(b.X, 0, b.Z))
					break
				end
			end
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
	for _, p in gaps(BLVD_END, -243, STREETS) do
		WB.rect(road, "Asphalt", -24, p[1], 24, p[2], 0, ROAD_Y, L.asphalt)
	end
	local paint = WB.model(m, "Paint")
	for _, p in gaps(PAINT_END, PAINT_FROM, CROSSINGS) do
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
	-- every 30 just outside the sidewalks, each where nothing else stands.
	-- (2026-12-24, Julie: "can we move the ones that are on the sidewalk but have grass near them
	-- into the grass?") The walk's spot still decides which lamps there are; TO_GRASS moves a lamp
	-- 1.25 into the grass outside the walk (x +-31.25, each side's row in one line), at the z given:
	-- shifted along the walk where a street tree's crown hangs over the spot, the two sides moved
	-- together so each pair still faces across the boulevard. The rest stay on the walk: a street
	-- tree's crown over every spot within 8 either way (west -641, -527, -467 and -386), the club
	-- plaza's paving behind (east -467). The trees' spots (x +-37) are well clear of the lamps'.
	-- docs/world/STREET_LAMPS_PLAN.md.
	local TO_GRASS = {
		[-1] = { [-698] = -698, [-584] = -586, [-308] = -302, [-251] = -243 },
		[1] = { [-698] = -698, [-641] = -641, [-584] = -586, [-527] = -527, [-386] = -386, [-308] = -302, [-251] = -243 },
	}
	local lamps = WB.model(m, "Lamps")
	for _, s in { -1, 1 } do
		local last = math.huge
		for z = LANDSCAPED[2] - 8, LANDSCAPED[1] + 4, -3 do
			if math.abs(z - last) >= 56 and not within(z, CROSSINGS, 3) and not within(z, { { -384, -330 } }, 0) and free(s * 25.3, z, 1.2, 1.0, 6) then
				local gz = TO_GRASS[s][z]
				if gz then
					WB.lamp(lamps, V(s * (WALK + 1.25), 0, gz))
				else
					WB.lamp(lamps, V(s * 25.3, 0.8, z))
				end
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

----------------------------------------------------------------------------------------------------
-- Clearance (Q-T1): moves the creek's standing trees by the rule above (the creek isn't rebuilt),
-- then looks along the whole trail for any tree, from any builder or the map, whose leaves still
-- reach over it or within CLEAR. Run again, it moves nothing more. Returns the report's lines.
----------------------------------------------------------------------------------------------------
local function treeOf(part)
	local node = part.Parent
	while node and node ~= workspace do
		if node:IsA("Model") and (node:FindFirstChild("TrunkCollider") or string.find(node.Name, "^Store") or string.find(node.Name, "Willow")) then
			return node
		end
		node = node.Parent
	end
	return nil
end

function Entrance.trailOverhangs()
	local low, order = {}, {}
	for _, s in { -1, 1 } do
		for x = TRAIL.x0, TRAIL.x1, 2 do
			local wx = s * x
			for _, p in workspace:GetPartBoundsInBox(CFrame.new(wx, 30.3, trailMid(wx)), V(2, 59.4, 2 * (HALF_W + CLEAR))) do
				local t = p.Transparency < 0.99 and treeOf(p)
				if t then
					if not low[t] then table.insert(order, t) end
					low[t] = math.min(low[t] or math.huge, p.Position.Y - p.Size.Y / 2)
				end
			end
		end
	end
	local out = {}
	for _, t in order do
		local at = t:GetPivot().Position
		table.insert(out, string.format("%s at (%.1f, %.1f): leaves over the trail from %.1f up", t:GetFullName(), at.X, at.Z, low[t]))
	end
	return out
end

function Entrance.clearance()
	local creek = root():FindFirstChild("Creek")
	assert(creek, "Clearance: build the Creek first")
	local report = {}
	local function line(t, from, to, ok)
		table.insert(report, string.format("%s %s: (%.1f, %.1f) -> (%.1f, %.1f)%s", ok and "moved" or "STUCK", t.Name, from.X, from.Z, to.X, to.Z, ok and "" or " (no free spot: check by eye)"))
	end
	local willows = creek:FindFirstChild("Willows")
	for _, t in willows and willows:GetChildren() or {} do
		local at = t:GetPivot().Position
		if t:IsA("Model") and at.Z > creekMid(at.X) then
			local nx, nz, ok = willowAcross(t, at.X, at.Z)
			if not ok or math.abs(nx - at.X) + math.abs(nz - at.Z) > 0.01 then line(t, at, V(nx, 0, nz), ok) end
		end
	end
	local groves = creek:FindFirstChild("Groves")
	for _, t in groves and groves:GetChildren() or {} do
		local at = t:GetPivot().Position
		if t:IsA("Model") and t:FindFirstChild("TrunkCollider") and at.Z > creekMid(at.X) then
			local back = at.Z - (trailMid(at.X) + HALF_W)
			local nz, ok = standBack(t, at.X, at.Z, back)
			if not ok or math.abs(nz - at.Z) > 0.01 then line(t, at, V(at.X, 0, nz), ok) end
		end
	end
	table.insert(report, "-- still over the trail or within " .. CLEAR .. " of it:")
	for _, s in Entrance.trailOverhangs() do table.insert(report, s) end
	return report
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
	if name == "Clearance" then return Entrance.clearance() end -- (Q-T1) moves trees, returns the report
	local fn = SECTIONS[name]
	assert(fn, "unknown section " .. tostring(name))
	local m = fn()
	return m, m and WB.finish(m) or 0
end

return Entrance
