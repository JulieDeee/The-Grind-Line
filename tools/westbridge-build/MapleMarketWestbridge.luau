--!nocheck
-- Maple Market Westbridge, the corner shop (site 30) at Market Street and Willow Crescent's east mouth, built to
-- the agreed plan: docs/world/OUTDOOR_SPACES_AND_CORNER_SHOP.md section 2 and
-- docs/world/westbridge/44-maple-market-westbridge.svg. Every number comes from MapleMarketWestbridgePlan.luau,
-- the module the plan tool (tools/westbridge-plan/maple-market-westbridge.luau) checks. Grind Line Test ONLY.
-- Lives in ServerStorage.WestbridgeKit and runs inside the kit clone (README.md).
--
-- The first Maple Market's look (src/kit/MainStreet.luau: sage siding, cream trim, the cream sign framed in green,
-- the green and cream striped awning, the produce stands, the chalkboard) on a one-storey building shaped like
-- Willow Crescent's homes (Residential's small home: lap siding and a plaster lining 0.7 thick, a front gable
-- shingled, corner boards, the porch). Plain parts throughout (no unions), as the homes are.
-- Julie's go-ahead (2026-12-28): the sign MAPLE MARKET with a small WESTBRIDGE line under it; the stands as drawn,
-- 5 clear of the glass; the wheelie bins made with Studio's generator (NEW_ASSETS).
--
-- Everything is in one model, Workspace.Westbridge.MapleMarketWestbridge (its room "Interior"), so it comes out by
-- that name. None of the homes' tags, no PurchasePoint, no JobType: the shop's jobs and Ms. Pham come later.
--   require(kit.MapleMarketWestbridge).build("All")    -- or one section: Grounds, Building, Porch, Interior, Outside
--   require(kit.MapleMarketWestbridge).report()        -- read-only
--   require(kit.MapleMarketWestbridge).remove()        -- takes it out and puts back the greybox it moved aside
-- The greybox's site 30 (its Volume and Roof) is moved to ServerStorage.GreyboxReplaced.MapleMarketWestbridge.

local Build = require(script.Parent.Build)
local Pieces = require(script.Parent.Pieces)
local Scene = require(script.Parent.Scene)
local Storefront = require(script.Parent.Storefront)
local TP = require(script.Parent.TradeProducts) -- the specials board (TP.whiteboard)
local WB = require(script.Parent.WB)
local WC = require(script.Parent.WillowCrescent)
local MM = require(script.Parent.MapleMarketWestbridgePlan)

local V = Vector3.new
local rgb = WB.rgb
local L = WB.Look
local up = Vector3.yAxis

local S = {}
S.NAME = MM.MODEL
S.KEY = "MapleMarketWestbridge"
-- Every flower's mesh gets this tag: the game fades it on each player's screen when it's far off, with the
-- open ground's distances (FarPlantController, Gameplay). A clump draws about 7,950 triangles (read at the
-- park, 2026-12-28), so the bed is planted as the park's lighter beds: about half the clumps, each bigger.
S.FAR_TAG = "FarPlantOpen"
local function farTag(model)
	if model then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then d:AddTag(S.FAR_TAG) end
		end
	end
	return model
end

-- The first shop's colours (src/kit/MainStreet.luau)
local MAPLE_GREEN = rgb(56, 92, 62)
local SAGE = rgb(150, 174, 128)
local CREAM = rgb(244, 236, 214)
local INK = rgb(40, 74, 48)
local ROOF = rgb(70, 72, 78)
local LINING = rgb(250, 238, 218) -- the ceiling's warmer white (Julie, 2026-12-28; it was 246, 240, 226)
local LINING_BEFORE = rgb(246, 240, 226)
local function font(family, weight) return Font.new("rbxasset://fonts/families/" .. family .. ".json", weight) end

local LOOK = {
	siding = { color = SAGE, finish = Build.Finish.Siding },
	lining = { color = LINING, finish = { material = Enum.Material.SmoothPlastic } },
	trim = { color = CREAM },
	base = { color = rgb(112, 108, 104), finish = { material = Enum.Material.Slate } }, -- the homes' base course
	floor = { color = rgb(232, 226, 212), finish = { material = Enum.Material.Marble } }, -- the first shop's
	-- leaned warm (Interior Design, 2026-12-28): lit only by the cool light from outside, it read blue-grey
	ceiling = { color = rgb(250, 238, 218), finish = { material = Enum.Material.SmoothPlastic } },
	deck = { color = rgb(150, 156, 162), finish = Build.Finish.PaintedDeck }, -- the homes' porch deck
	porchCeiling = { color = rgb(214, 234, 236), finish = Build.Finish.Paint, collide = false },
	roof = { color = ROOF, finish = Build.Finish.Shingles },
	pavers = L.pavers,
	lawn = L.lawn,
	mulch = { color = rgb(84, 60, 42), finish = { material = Enum.Material.Ground } },
	sandstone = { color = rgb(198, 164, 124), finish = { material = Enum.Material.Cobblestone } },
	cedar = { color = rgb(150, 100, 66), finish = { material = Enum.Material.Wood } },
	cedarPost = { color = rgb(122, 82, 54), finish = { material = Enum.Material.Wood } },
	stand = { color = rgb(150, 104, 66), finish = Build.Finish.Wood }, -- the first shop's produce stands
	glass = { color = rgb(214, 206, 188), finish = Build.Finish.Glass, transparency = 0.7, reflectance = 0.08, shadow = false },
	rack = { color = rgb(36, 40, 50), finish = { material = Enum.Material.SmoothPlastic } }, -- (not Metal: it reads brass on phones)
}

-- New pieces (Julie's yes, section 4 question 1), made with Studio's generator into ServerStorage.GrindLineAssets
-- (the 4th: the generator's triangle limit; the park's first pieces had none and read 1,688 to 2,740 each)
S.NEW_ASSETS = {
	{ "ShopWheelieBin", 3.7, "a realistic dark green plastic wheelie bin, two wheels at the back, a hinged lid closed, about 3.7 tall", 1500 },
	{ "ShopRecyclingBin", 3.7, "a realistic blue plastic recycling wheelie bin with a lighter blue lid, closed, a small white recycling symbol", 1500 },
	-- (Interior Design's props list, 2026-12-28) true-size shop stock, one row of goods each, 2.0 wide, fronts
	-- toward -Z, a 512 texture; plain packaging with no real brand and no words beyond plain shop words
	{ "GroceryTinRow", 0.45, "a row of five realistic food tins standing side by side, labelled cans of chopped tomatoes, baked beans and soup, plain labels with pictures of the food and no brand names, 2.0 wide, 0.45 tall, 0.45 deep", 500 },
	{ "GroceryJarRow", 0.5, "a row of five realistic glass jars with metal lids standing side by side, strawberry jam, honey and red pasta sauce, simple paper labels and no brand names, 2.0 wide, 0.5 tall, 0.45 deep", 500 },
	{ "GroceryCerealRow", 1.0, "three realistic cereal boxes standing side by side, fronts facing forward, bright plain packaging with a bowl of cereal pictured and no brand names, 2.0 wide, 1.0 tall, 0.4 deep", 500 },
	{ "GroceryPackRow", 0.7, "a row of four realistic grocery packs standing side by side, a bag of pasta, a bag of rice and two packs of ground coffee, plain packaging and no brand names, 2.0 wide, 0.7 tall, 0.5 deep", 500 },
	{ "GroceryBottleRow", 1.0, "a row of five realistic bottles standing side by side, olive oil, vinegar and orange juice, simple labels and no brand names, 2.0 wide, 1.0 tall, 0.4 deep", 500 },
	-- the bakery's bread, on the first shop's wooden racks
	{ "BakeryLoafRow", 0.55, "three realistic crusty bread loaves in a row, a round loaf, a tin loaf and a seeded loaf, scored golden-brown crust, 2.5 wide, 0.55 tall, 0.9 deep", 700 },
	{ "BakeryRollTray", 0.45, "a shallow wooden tray holding eight realistic golden-brown bread rolls in two rows, 2.5 wide, 0.45 tall, 1.4 deep", 700 },
	-- (Julie's yes, 2026-12-28: Interior Design's two pieces; about 5,000 triangles each at most)
	{ "ShopNoticeBoard", 2.1, "a realistic community notice board for a small neighbourhood shop, a natural brown cork board in a plain light oak frame, flat and rectangular, 2.8 wide, 2.1 tall, 0.15 deep, a handful of paper notices, index cards and a small photo pinned on with coloured push pins, no readable words, its back flat to hang on a wall", 5000 },
	{ "ShopFlowerStand", 3.2, "a realistic flower bucket stand for a corner shop, a small two-tier stand of plain light wood holding three smooth matte grey buckets of fresh cut flowers, tulips, sunflowers and mixed bouquets wrapped in brown paper, 2.9 long, 1.6 deep, 3.2 tall with the flowers", 5000 },
	{ "BakeryBaguettes", 2.2, "seven realistic French baguettes standing upright close together, their lower half wrapped in brown paper, 1.4 wide, 2.2 tall, 1.0 deep", 700 },
}

----------------------------------------------------------------------------------------------------
-- The shop's frame: lx across the front (world x = X + lx), lz into the shop (world z = Z - lz)
----------------------------------------------------------------------------------------------------
local X, Z = MM.X, MM.Z
local W, D = MM.W, MM.D
local HW = W / 2
local WL, SD = MM.WALL, 0.4 -- the wall, and its siding layer (the homes')
local FLOOR = MM.FLOOR
local TOP = FLOOR + MM.WALLTOP
local CEIL = FLOOR + MM.CEIL
local SILL, HEAD = FLOOR + MM.SILL, FLOOR + MM.HEAD
local DOOR_H = FLOOR + MM.DOOR[3]

local function P(lx, y, lz) return V(X + lx, y, Z - lz) end
local function rect(m, name, lx0, lz0, lx1, lz1, y0, y1, look)
	return WB.rect(m, name, X + math.min(lx0, lx1), Z - math.max(lz0, lz1), X + math.max(lx0, lx1), Z - math.min(lz0, lz1), y0, y1, look)
end
-- Face frames, +Z out of the wall, x across the face as seen from outside
local FRONT = CFrame.fromMatrix(P(0, 0, 0), V(1, 0, 0), up) -- x = lx, z = -lz
local function eastFace(lz) return CFrame.fromMatrix(P(HW, 0, lz), V(0, 0, -1), up) end -- x = lz - lz0
local function westFace(lz) return CFrame.fromMatrix(P(-HW, 0, lz), V(0, 0, 1), up) end -- x = lz0 - lz

local function fullPath(inst)
	local names = {}
	while inst and inst ~= game do
		table.insert(names, 1, inst.Name)
		inst = inst.Parent
	end
	return table.concat(names, "/")
end
local function byPath(path)
	local node = game
	for name in string.gmatch(path, "[^/]+") do
		node = if node == game then (game:FindFirstChild(name) or (name == "Workspace" and workspace) or nil) else node and node:FindFirstChild(name)
		if not node then return nil end
	end
	return node
end
local function setAside(inst)
	if not inst then return 0 end
	inst:SetAttribute("MMW_From", fullPath(inst.Parent))
	WB.setAside(inst, S.KEY)
	return 1
end

local function root(fresh)
	local wb = workspace:FindFirstChild("Westbridge")
	if not wb then
		wb = Instance.new("Model")
		wb.Name = "Westbridge"
		wb.Parent = workspace
	end
	local r = wb:FindFirstChild(S.NAME)
	if r and fresh then
		r:Destroy()
		r = nil
	end
	if not r then
		-- (an attribute's text is at most 50 characters, so the plan's path starts at world/: QA, 2026-12-28)
		r = WB.model(wb, S.NAME, { Address = MM.ADDRESS, Plan = "world/westbridge/44-maple-market-westbridge.svg" })
	end
	return r
end
local function section(name)
	local r = root(false)
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(r, name)
end

-- A library piece, its base centred at `at`, its front (-Z) facing `facing`, scaled to `height` (nil: as it is)
S.missing = {}
S.TURN = {}
local TURN = S.TURN
local function prop(parent, kind, at, facing, height, solid)
	local lib = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
	local src = lib and lib:FindFirstChild(kind)
	if not src then
		S.missing[kind] = (S.missing[kind] or 0) + 1
		return nil
	end
	local m = src:Clone()
	if not m:IsA("Model") then
		local wrap = Instance.new("Model")
		wrap.Name = kind
		m.Parent = wrap
		wrap.PrimaryPart = m
		m = wrap
	end
	local _, s0 = m:GetBoundingBox()
	if height and s0.Y > 0 then m:ScaleTo(m:GetScale() * height / s0.Y) end
	local boxCF, size = m:GetBoundingBox()
	local off = m:GetPivot():ToObjectSpace(boxCF)
	-- (a generated piece's front may not be its -Z: TURN turns it, degrees, once its pictures show which way it faces)
	m:PivotTo(CFrame.lookAt(at, at + V(facing.X, 0, facing.Z)) * CFrame.Angles(0, math.rad(TURN[kind] or 0), 0) * CFrame.new(0, size.Y / 2, 0) * off:Inverse())
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = solid == true
			d.CanTouch = false
		elseif d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	m.Parent = parent
	return m
end

-- A light: a small fixture with a warm point light, no shadows (MM.LIGHT)
local function lamp(parent, name, at, range, brightness)
	local fixture = Build.part(parent, name, V(0.25, 1.4, 1.4), CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2), {
		color = rgb(255, 246, 228), finish = { material = Enum.Material.Neon }, shape = Enum.PartType.Cylinder, collide = false, shadow = false,
	})
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(MM.LIGHT.color[1], MM.LIGHT.color[2], MM.LIGHT.color[3])
	light.Brightness = brightness or MM.LIGHT.brightness
	light.Range = range or MM.LIGHT.range
	light.Shadows = MM.LIGHT.shadows
	light.Parent = fixture
	return fixture
end

----------------------------------------------------------------------------------------------------
-- The building: foundation, walls round the openings (siding outside, lining inside), trim, the roof
----------------------------------------------------------------------------------------------------
-- A straight wall of plain parts round its openings (Residential's): along "x" at lz t0..t1, lx s0..s1;
-- along "z" at lx t0..t1, lz s0..s1. Openings { a, b, y0, y1 } along the wall.
local function wall(m, name, along, s0, s1, t0, t1, y0, y1, openings, look)
	local ops = table.clone(openings or {})
	table.sort(ops, function(p, q) return p[1] < q[1] end)
	local function r(a, b, ya, yb)
		if b - a < 0.01 or yb - ya < 0.01 then return end
		if along == "x" then rect(m, name, a, t0, b, t1, ya, yb, look) else rect(m, name, t0, a, t1, b, ya, yb, look) end
	end
	local s = s0
	for _, o in ops do
		local a, b = math.max(o[1], s0), math.min(o[2], s1)
		if b > a then
			r(s, a, y0, y1)
			r(a, b, y0, math.clamp(o[3], y0, y1))
			r(a, b, math.clamp(o[4], y0, y1), y1)
			s = b
		end
	end
	r(s, s1, y0, y1)
end

-- A window in a wall: casing, sill and apron outside, a frame, mullions where the panes split, glass.
-- f: the wall's face frame (+Z out), x0..x1 across it, y0..y1 the opening; splits: the mullions' x
local function window(parent, f, x0, x1, y0, y1, splits, name)
	local m = WB.model(parent, name or "Window")
	local T = LOOK.trim
	Build.box(m, "CasingL", f, V(x0 - 0.5, y0 - 0.1, -0.05), V(x0, y1 + 0.3, 0.2), T)
	Build.box(m, "CasingR", f, V(x1, y0 - 0.1, -0.05), V(x1 + 0.5, y1 + 0.3, 0.2), T)
	Build.box(m, "Head", f, V(x0 - 0.5, y1, -0.05), V(x1 + 0.5, y1 + 0.3, 0.25), T)
	Build.box(m, "Sill", f, V(x0 - 0.7, y0 - 0.25, -0.35), V(x1 + 0.7, y0, 0.4), T)
	Build.box(m, "Apron", f, V(x0 - 0.3, y0 - 0.85, -0.05), V(x1 + 0.3, y0 - 0.25, 0.15), T)
	-- the frame in the opening, and the stool inside
	Build.box(m, "Jamb", f, V(x0, y0, -WL), V(x0 + 0.18, y1, 0), T)
	Build.box(m, "Jamb", f, V(x1 - 0.18, y0, -WL), V(x1, y1, 0), T)
	Build.box(m, "Jamb", f, V(x0, y1 - 0.18, -WL), V(x1, y1, 0), T)
	Build.box(m, "Stool", f, V(x0 - 0.2, y0 - 0.12, -WL - 0.3), V(x1 + 0.2, y0 + 0.05, -0.2), T)
	Build.box(m, "BottomRail", f, V(x0, y0, -0.5), V(x1, y0 + 0.3, -0.3), T)
	Build.box(m, "TopRail", f, V(x0, y1 - 0.3, -0.5), V(x1, y1, -0.3), T)
	local tr = y1 - 1.7 -- a transom bar, as the first shop's windows have
	if tr - y0 > 3 then Build.box(m, "TransomBar", f, V(x0, tr - 0.15, -0.5), V(x1, tr + 0.15, -0.3), T) end
	for _, x in splits or {} do Build.box(m, "Mullion", f, V(x - 0.12, y0, -0.5), V(x + 0.12, y1, -0.3), T) end
	Build.box(m, "Glass", f, V(x0 + 0.1, y0 + 0.2, -0.43), V(x1 - 0.1, y1 - 0.2, -0.37), LOOK.glass)
	return m
end

-- One leaf of a door that opens (DoorService: a Model tagged Door, an anchored Hinge, the rest welded,
-- a Slab). f: the wall's face frame; the leaf from xh (the hinge) to xe, y0..y1, in the wall's plane;
-- it swings out (OpenAngle -95 for a leaf hinged on the left as seen from outside, +95 on the right).
local function leaf(parent, f, xh, xe, y0, y1, glass, colour, name)
	local door = Build.model(parent, name, { OpenAngle = if xe > xh then -95 else 95 })
	door:AddTag("Door")
	local a, b = math.min(xh, xe), math.max(xh, xe)
	local z0, z1 = -0.45, -0.25
	local hinge = Build.box(door, "Hinge", f, V(xh - 0.05, y0, z0), V(xh + 0.05, y1, z1), { transparency = 1, collide = false, shadow = false })
	local parts = {}
	local function piece(n, p, q, props) table.insert(parts, Build.box(door, n, f, p, q, props)) end
	local paint = { color = colour }
	piece("StileL", V(a, y0, z0), V(a + 0.38, y1, z1), paint)
	piece("StileR", V(b - 0.38, y0, z0), V(b, y1, z1), paint)
	piece("TopRail", V(a + 0.38, y1 - 0.45, z0), V(b - 0.38, y1, z1), paint)
	if glass then
		piece("BottomRail", V(a + 0.38, y0, z0), V(b - 0.38, y0 + 1.0, z1), paint)
		piece("Slab", V(a + 0.38, y0 + 1.0, z0 + 0.07), V(b - 0.38, y1 - 0.45, z1 - 0.07), { color = rgb(184, 202, 204), finish = Build.Finish.Glass, transparency = 0.6, reflectance = 0.1, shadow = false })
		piece("PushBar", V(a + 0.5, y0 + 3.4, z1), V(b - 0.5, y0 + 3.6, z1 + 0.2), { color = rgb(202, 201, 199), finish = { material = Enum.Material.SmoothPlastic } })
		piece("PullBar", V(a + 0.5, y0 + 3.4, z0 - 0.2), V(b - 0.5, y0 + 3.6, z0), { color = rgb(202, 201, 199), finish = { material = Enum.Material.SmoothPlastic } })
	else
		piece("Slab", V(a + 0.38, y0, z0 + 0.04), V(b - 0.38, y1 - 0.45, z1 - 0.04), paint)
		piece("KickPlate", V(a + 0.2, y0 + 0.1, z1 - 0.02), V(b - 0.2, y0 + 1.1, z1 + 0.04), { color = rgb(202, 201, 199), finish = { material = Enum.Material.SmoothPlastic } })
		piece("Handle", V(if xe > xh then b - 0.75 else a + 0.55, y0 + 3.3, z1), V(if xe > xh then b - 0.55 else a + 0.75, y0 + 4.5, z1 + 0.18), { color = rgb(202, 201, 199), finish = { material = Enum.Material.SmoothPlastic } })
	end
	door.PrimaryPart = hinge
	Build.weldTo(hinge, parts)
	return door
end

-- A doorway: casing outside, jambs, the threshold, two leaves meeting in the middle (and a transom light
-- above them when the opening is taller than the leaves)
local function doorway(parent, f, x0, x1, y0, yLeaf, y1, glass, colour, name)
	local m = WB.model(parent, name)
	local T = LOOK.trim
	Build.box(m, "CasingL", f, V(x0 - 0.5, y0, -0.05), V(x0, y1 + 0.3, 0.2), T)
	Build.box(m, "CasingR", f, V(x1, y0, -0.05), V(x1 + 0.5, y1 + 0.3, 0.2), T)
	Build.box(m, "Head", f, V(x0 - 0.5, y1, -0.05), V(x1 + 0.5, y1 + 0.3, 0.25), T)
	Build.box(m, "Jamb", f, V(x0, y0, -WL), V(x0 + 0.15, y1, 0), T)
	Build.box(m, "Jamb", f, V(x1 - 0.15, y0, -WL), V(x1, y1, 0), T)
	Build.box(m, "Jamb", f, V(x0, y1 - 0.15, -WL), V(x1, y1, 0), T)
	Build.box(m, "Threshold", f, V(x0, y0 - 0.2, -WL), V(x1, y0 + 0.02, 0.15), { color = rgb(150, 146, 140), finish = { material = Enum.Material.Concrete } })
	if y1 - yLeaf > 0.6 then
		Build.box(m, "TransomRail", f, V(x0 + 0.15, yLeaf, -0.5), V(x1 - 0.15, yLeaf + 0.3, -0.2), T)
		Build.box(m, "Transom", f, V(x0 + 0.15, yLeaf + 0.3, -0.38), V(x1 - 0.15, y1 - 0.15, -0.32), LOOK.glass)
	end
	local mid = (x0 + x1) / 2
	leaf(m, f, x0 + 0.2, mid - 0.03, y0 + 0.02, yLeaf, glass, colour, "DoorL")
	leaf(m, f, x1 - 0.2, mid + 0.03, y0 + 0.02, yLeaf, glass, colour, "DoorR")
	return m
end

local function building()
	local m = section("Building")
	local rWin = { MM.PANES[1][1], MM.PANES[2][2] } -- the west window (lx -13 to -4)
	local eWin = { MM.PANES[3][1], MM.PANES[4][2] } -- the east window (lx 4 to 13)
	local ops = {
		front = {
			{ MM.DOOR[1], MM.DOOR[2], FLOOR, HEAD },
			{ rWin[1], rWin[2], SILL, HEAD },
			{ eWin[1], eWin[2], SILL, HEAD },
		},
		west = { { MM.WESTWIN[1], MM.WESTWIN[2], SILL, HEAD } }, -- along lz
		east = { { MM.SIDEDOOR[1], MM.SIDEDOOR[2], FLOOR, DOOR_H } },
	}
	-- the foundation (the forecourt, porch and side yard hide it but at the back)
	rect(m, "Foundation", -HW - 0.15, -0.15, HW + 0.15, D + 0.15, -0.5, FLOOR - 0.2, LOOK.base)
	-- the walls: siding outside, the lining inside (from the floor to just over the ceiling)
	local shell = WB.model(m, "Shell")
	local y0 = FLOOR - 0.1
	wall(shell, "Siding", "x", -HW, HW, 0, SD, y0, TOP, ops.front, LOOK.siding)
	wall(shell, "Siding", "x", -HW, HW, D - SD, D, y0, TOP, {}, LOOK.siding)
	wall(shell, "Siding", "z", SD, D - SD, -HW, -HW + SD, y0, TOP, ops.west, LOOK.siding)
	wall(shell, "Siding", "z", SD, D - SD, HW - SD, HW, y0, TOP, ops.east, LOOK.siding)
	local l1 = CEIL + 0.2
	wall(shell, "Lining", "x", -HW + WL, HW - WL, SD, WL, FLOOR, l1, ops.front, LOOK.lining)
	wall(shell, "Lining", "x", -HW + WL, HW - WL, D - WL, D - SD, FLOOR, l1, {}, LOOK.lining)
	wall(shell, "Lining", "z", SD, D - SD, -HW + SD, -HW + WL, FLOOR, l1, ops.west, LOOK.lining)
	wall(shell, "Lining", "z", SD, D - SD, HW - WL, HW - SD, FLOOR, l1, ops.east, LOOK.lining)
	-- trim: corner boards, the frieze under the side eaves, a band and a shelf under each gable (the front's
	-- band is kept just above the sign's frame)
	local tm = WB.model(m, "Trim")
	local T = LOOK.trim
	for _, cx in { { -HW - 0.25, -HW + 0.85 }, { HW - 0.85, HW + 0.25 } } do
		for _, cz in { { -0.25, 0.85 }, { D - 0.85, D + 0.25 } } do
			rect(tm, "CornerBoard", cx[1], cz[1], cx[2], cz[2], y0, TOP, T)
		end
	end
	rect(tm, "Frieze", -HW - 0.2, 0.85, -HW, D - 0.85, TOP - 1.1, TOP, T)
	rect(tm, "Frieze", HW, 0.85, HW + 0.2, D - 0.85, TOP - 1.1, TOP, T)
	rect(tm, "GableBand", -HW + 0.85, -0.35, HW - 0.85, 0, TOP - 0.15, TOP + 0.55, T)
	rect(tm, "GableBand", -HW + 0.85, D, HW - 0.85, D + 0.35, TOP - 0.5, TOP + 0.55, T)
	rect(tm, "GableShelf", -HW - 0.9, -0.6, HW + 0.9, 0, TOP + 0.55, TOP + 0.8, T)
	rect(tm, "GableShelf", -HW - 0.9, D, HW + 0.9, D + 0.6, TOP + 0.55, TOP + 0.8, T)
	-- the roof: a front gable (the ridge front to back), shingled, the gables sided, a vent in each
	local ridge = Pieces.gableRoof(m, CFrame.new(P(0, TOP, D / 2)), {
		halfW = HW, length = D, pitch = MM.PITCH, eave = MM.EAVE, rake = MM.RAKE, thick = 0.7,
		roof = ROOF, trim = CREAM, gable = SAGE, gableDepth = SD, downspoutTo = FLOOR,
	})
	Pieces.gableVent(m, CFrame.fromMatrix(P(0, TOP + ridge * 0.42, 0), V(1, 0, 0), up), 2.4, 3.0, CREAM)
	Pieces.gableVent(m, CFrame.fromMatrix(P(0, TOP + ridge * 0.42, D), V(-1, 0, 0), up), 2.4, 3.0, CREAM)
	-- the front: two shop windows of two panes each, the double glass door with a transom over it
	window(m, FRONT, rWin[1], rWin[2], SILL, HEAD, { (MM.PANES[1][2] + MM.PANES[2][1]) / 2 }, "WindowW")
	window(m, FRONT, eWin[1], eWin[2], SILL, HEAD, { (MM.PANES[3][2] + MM.PANES[4][1]) / 2 }, "WindowE")
	doorway(m, FRONT, MM.DOOR[1], MM.DOOR[2], FLOOR, DOOR_H, HEAD, true, MAPLE_GREEN, "FrontDoor")
	-- the west wall's window onto the porch, the side door in the east wall (solid, green)
	local wm = (MM.WESTWIN[1] + MM.WESTWIN[2]) / 2
	window(m, westFace(wm), -(MM.WESTWIN[2] - wm), (MM.WESTWIN[2] - wm), SILL, HEAD, nil, "WindowWest")
	local sm = (MM.SIDEDOOR[1] + MM.SIDEDOOR[2]) / 2
	doorway(m, eastFace(sm), MM.SIDEDOOR[1] - sm, MM.SIDEDOOR[2] - sm, FLOOR, DOOR_H, DOOR_H, false, MAPLE_GREEN, "SideDoor")
	-- the sign (cream, framed in green, as the first shop's) with WESTBRIDGE small under MAPLE MARKET
	local sg = MM.SIGN
	local sign = Storefront.sign(m, FRONT, 0, FLOOR + sg.y0, sg.w, sg.y1 - sg.y0, {
		text = sg.text, board = CREAM, frame = MAPLE_GREEN, ink = INK, font = font("Merriweather", Enum.FontWeight.Bold),
	})
	local board = sign:FindFirstChild("Board")
	local gui = board and board:FindFirstChildOfClass("SurfaceGui")
	local label = gui and gui:FindFirstChildOfClass("TextLabel")
	if label then
		label.Size = UDim2.fromScale(1, 0.72)
		local sub = label:Clone()
		sub.Name = "Sub"
		sub.Text = sg.sub
		sub.Position = UDim2.fromScale(0, 0.64)
		sub.Size = UDim2.fromScale(1, 0.34)
		local pad = sub:FindFirstChildOfClass("UIPadding")
		if pad then
			pad.PaddingTop = UDim.new(0.06, 0)
			pad.PaddingBottom = UDim.new(0.2, 0)
			pad.PaddingLeft = UDim.new(0.3, 0)
			pad.PaddingRight = UDim.new(0.3, 0)
		end
		sub.Parent = gui
	end
	-- the awning, green and cream, over the windows and the door
	local A = MM.AWNING
	Storefront.stripedAwning(m, FRONT, A.x0, A.x1, FLOOR + A.y, A.depth, A.drop, { MAPLE_GREEN, CREAM })
	return m, string.format("%d x %d, walls to %.1f, ridge %.1f; front door, side door, three windows, the sign, the awning", W, D, TOP, TOP + ridge)
end

----------------------------------------------------------------------------------------------------
-- The porch on the west side: a stone base and painted deck level with the floor, four columns, a beam,
-- railings (open to the forecourt and at the path), a low shed roof with a pale ceiling and a light
----------------------------------------------------------------------------------------------------
local function porch()
	local m = section("Porch")
	local PO = MM.PORCH
	local T = LOOK.trim
	WB.rect(m, "PorchBase", PO.x0, PO.z0, PO.x1, PO.z1, -0.3, FLOOR - 0.25, LOOK.base)
	WB.rect(m, "PorchDeck", PO.x0 - 0.12, PO.z0, PO.x1, PO.z1, FLOOR - 0.25, FLOOR, LOOK.deck)
	local CX = PO.x0 + 0.6 -- the columns' line
	local CH = 9.6 -- (taller than the homes' 8.4: the ceiling clears the west window's head casing)
	local gap0, gap1 = MM.PORCH_GAP[1], MM.PORCH_GAP[2]
	local cols = { PO.z1 - 0.8, gap1 + 0.8, gap0 - 0.8, PO.z0 + 0.7 }
	for _, cz in cols do Pieces.column(m, CFrame.new(CX, FLOOR, cz), CH, CREAM) end
	local beamTop = FLOOR + CH + 1.1
	WB.rect(m, "Beam", CX - 0.7, PO.z0 + 0.1, CX + 0.7, PO.z1 - 0.1, FLOOR + CH, beamTop, T)
	WB.rect(m, "Ceiling", CX + 0.7, PO.z0 + 0.1, PO.x1, PO.z1 - 0.1, beamTop - 0.1, beamTop, LOOK.porchCeiling)
	-- railings: the west edge each side of the path's opening, and the north end to the wall
	local railH = 3.0
	local foot = 0.7
	local function railZ(za, zb) -- along the columns' line, from za to zb (za > zb: north)
		Pieces.railing(m, CFrame.fromMatrix(V(CX, FLOOR, za - foot), V(0, 0, -1), up), (za - zb) - 2 * foot, railH, CREAM)
	end
	railZ(cols[1], cols[2])
	railZ(cols[3], cols[4])
	Pieces.railing(m, CFrame.fromMatrix(V(CX + foot, FLOOR, cols[4]), V(1, 0, 0), up), PO.x1 - (CX + foot), railH, CREAM)
	-- the shed roof: from the wall down past the beam
	local topY, t = FLOOR + 13.2, 0.6 -- (it meets the wall just under the frieze)
	local ub = PO.x1 - (CX - 0.7) -- from the wall to the beam's outer face
	local reach = ub + 1.0 -- the eave, 1 past the beam
	local slope = 0
	for _ = 1, 4 do slope = math.atan((topY - beamTop - t / math.cos(slope)) / ub) end
	local tan = math.tan(slope)
	local pf = CFrame.fromMatrix(V(PO.x1, 0, (PO.z0 + PO.z1) / 2), V(0, 0, 1), up) -- +Z out of the west wall (world -x)
	local dd = V(0, -math.sin(slope), math.cos(slope))
	local nn = V(0, math.cos(slope), math.sin(slope))
	local Lr = reach / math.cos(slope)
	local mid = V(0, topY, 0) + dd * (Lr / 2)
	local RW = PO.z1 - PO.z0 + 0.4
	Build.part(m, "PorchRoof", V(RW, t, Lr), pf * CFrame.fromMatrix(mid - nn * (t / 2), V(1, 0, 0), nn), LOOK.roof)
	for _, ex in { -RW / 2, RW / 2 } do
		Build.part(m, "RakeTrim", V(0.32, 0.95, Lr + 0.12), pf * CFrame.fromMatrix(V(ex, mid.Y, mid.Z) - nn * 0.32, V(1, 0, 0), nn), T)
		local rise = topY - t / math.cos(slope) - beamTop
		local endX = ex - math.sign(ex) * 0.125
		Build.part(m, "EndBoard", V(0.25, rise, ub), pf * CFrame.fromMatrix(V(endX, beamTop + rise / 2, ub / 2), V(-1, 0, 0), up, V(0, 0, -1)), { color = CREAM, class = "WedgePart" })
	end
	local frontTop = topY - reach * tan
	Build.box(m, "Fascia", pf, V(-RW / 2, frontTop - 0.9, reach), V(RW / 2, frontTop + 0.05, reach + 0.3), T)
	Build.box(m, "Flashing", pf, V(-RW / 2, topY - 0.1, 0), V(RW / 2, topY + 0.25, 0.35), T)
	-- the porch light, under the ceiling
	local pl = MM.LIGHTS_OUT[1]
	lamp(m, "PorchLight", V(pl[2], beamTop - 0.25, pl[3]), 14, 0.8)
	-- the two benches against the wall, facing the park
	for i, b in MM.BENCHES do
		local bench = WB.bench(m, V(b[1], FLOOR, b[2]), V(b[1] - 10, FLOOR, b[2]))
		if bench then bench.Name = "Bench" .. i end
	end
	return m, string.format("deck %.0f x %.0f, %d columns, ceiling at %.1f, the roof at %.0f degrees, 2 benches", PO.x1 - PO.x0, PO.z1 - PO.z0, #cols, beamTop, math.deg(slope))
end

----------------------------------------------------------------------------------------------------
-- The room inside ("Interior"): the floor, the ceiling and its four lights, the counter and till, two drinks
-- coolers, the bakery racks, the east wall's shelves and the gondola with true-size stock, the specials board
-- and the print behind the counter, the signs and a produce stand on the back wall (Interior Design's props
-- list, 2026-12-28)
----------------------------------------------------------------------------------------------------
local WOOD = { color = rgb(184, 138, 92), finish = Build.Finish.Wood }
local SHELF_WHITE = { color = rgb(236, 236, 232), finish = Build.Finish.Paint }
local TOP_WOOD = { color = rgb(122, 84, 54), finish = Build.Finish.Wood } -- the counter top's
local CRATE_KINDS = { "CrateApples", "CrateOranges", "CrateGreens", "CrateLemons" } -- the first shop's

local function item(parent, name, size, cf, color, shape, material)
	return Build.part(parent, name, size, cf, { color = color, finish = { material = material or Enum.Material.SmoothPlastic }, collide = false, shadow = false, shape = shape })
end
-- Open shelving in its own frame g (back at z 0, front at z depth, x -w/2..w/2): the shelves' tops (the first shop's).
-- `back`: the back panel's look, if not `finish` (the grocery shelving's is the counter top's wood: Interior
-- Design, 2026-12-28, so wood behind the goods reads as a stocked shelf, not a white box)
local function shelving(m, g, w, depth, height, levels, finish, back)
	Build.box(m, "ShelfBack", g, V(-w / 2, 0, 0), V(w / 2, height, 0.15), back or finish)
	Build.box(m, "ShelfBase", g, V(-w / 2, 0, 0), V(w / 2, 0.5, depth), finish)
	for _, sx in { -1, 1 } do Build.box(m, "ShelfEnd", g, V(sx * w / 2 - 0.08, 0, 0), V(sx * w / 2 + 0.08, height, depth), finish) end
	local tops = { 0.5 }
	for i = 1, levels - 1 do
		local y = 0.5 + i * (height - 0.9) / levels
		Build.box(m, "Shelf", g, V(-w / 2, y - 0.1, 0), V(w / 2, y, depth), finish)
		table.insert(tops, y)
	end
	return tops
end
local function row(g, w, pitch, y, z, make)
	local n = math.floor((w - 0.4) / pitch)
	local x0 = -(n - 1) * pitch / 2
	for i = 1, n do make(g * CFrame.new(x0 + (i - 1) * pitch, y, z), i) end
end

-- A library piece's size as it stands facing -Z (its pivot's frame), or nil if it isn't in the library
local SIZES = {}
local function libSize(kind)
	if SIZES[kind] ~= nil then return SIZES[kind] or nil end
	local lib = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
	local src = lib and lib:FindFirstChild(kind)
	if not src then
		SIZES[kind] = false
		return nil
	end
	local probe = src:Clone()
	if not probe:IsA("Model") then
		local wrap = Instance.new("Model")
		probe.Parent = wrap
		probe = wrap
	end
	probe:PivotTo(CFrame.new())
	local _, s = probe:GetBoundingBox()
	probe:Destroy()
	SIZES[kind] = s
	return s
end

-- One slot of goods on a shelf top in the shelf's frame g (+Z out of its front, the front at z = depth):
-- centred at x, w wide and at most `clear` high, the fronts 0.15 behind the shelf's edge; scaled down to fit,
-- never up; no collision. The generated pieces came out at their true size, shorter than a slot (the tins 0.56,
-- the cereal 1.18; 2026-12-28), so a slot holds as many copies side by side as fit. Returns the copies placed.
S.GOODS_GAP = 0.04
S.pieces = 0
-- What one slot w wide holds of a kind: { kind, n copies, w each, z their middle, h their height }, or nil
local function fill(kind, w, depth, clear)
	local s = libSize(kind)
	if not s then
		S.missing[kind] = (S.missing[kind] or 0) + 1
		return nil
	end
	local k = math.min(1, w / s.X, clear / s.Y, (depth - 0.3) / s.Z)
	local pw = s.X * k
	return {
		kind = kind,
		n = math.max(1, math.floor((w + S.GOODS_GAP) / (pw + S.GOODS_GAP) + 1e-6)),
		w = pw,
		z = depth - 0.15 - s.Z * k / 2,
		h = s.Y * k,
	}
end
local function goods(parent, kind, g, x, y, depth, w, clear)
	local c = fill(kind, w, depth, clear)
	if not c then return 0 end
	local placed = 0
	for i = 1, c.n do
		local cx = x + (i - (c.n + 1) / 2) * (c.w + S.GOODS_GAP)
		if prop(parent, kind, (g * CFrame.new(cx, y, c.z)).Position, -g.LookVector, c.h) then placed += 1 end
	end
	S.pieces += placed
	return placed
end

-- The rows of goods along one level, x from a to b in g, keeping MM.BOX_GAP clear round each box place's x.
-- Each stretch takes as many 2-wide rows as fit (Interior Design's counts: 6 a level on the east wall, 3 on
-- each side of the gondola, one fewer where a gap is); rows never grow. A row's kind and how many copies it
-- holds are as before, but all the stretch's copies are then spread along it with even gaps between them
-- (Interior Design, 2026-12-28: packed in their 2.0 slots they left uneven gaps), a half gap at each end, so a
-- box place's gap only grows.
local ROW_W = 2.0
local function stockLevel(parent, kinds, g, a, b, y, depth, clear, gaps)
	table.sort(gaps)
	local stretches, from = {}, a
	for _, gx in gaps do
		table.insert(stretches, { from, gx - MM.BOX_GAP / 2 })
		from = gx + MM.BOX_GAP / 2
	end
	table.insert(stretches, { from, b })
	local placed, k = 0, 0
	for _, st in stretches do
		local len = st[2] - st[1]
		local n = math.floor(len / ROW_W + 1e-6)
		local items, used = {}, 0
		for _ = 1, n do
			k += 1
			local c = fill(kinds[(k - 1) % #kinds + 1], math.min(ROW_W, len / n - 0.05), depth, clear)
			if c then
				for _ = 1, c.n do
					table.insert(items, c)
					used += c.w
				end
				placed += 1
			end
		end
		local gap = if #items > 0 then math.max(0, len - used) / #items else 0
		local x = st[1] + gap / 2
		for _, c in items do
			x += c.w / 2
			if prop(parent, c.kind, (g * CFrame.new(x, y, c.z)).Position, -g.LookVector, c.h) then S.pieces += 1 end
			x += c.w / 2 + gap
		end
	end
	return placed
end

-- The box places (MM.BOXES) on a piece of furniture whose frame is g, x within ±w/2 and z within z0..z1:
-- each { its x in g, its level }
local function boxesOn(g, w, z0, z1)
	local out = {}
	for _, b in MM.BOXES do
		local o = g:PointToObjectSpace(P(b[1], FLOOR, b[2]))
		if math.abs(o.X) <= w / 2 and o.Z >= z0 and o.Z <= z1 then table.insert(out, { o.X, b[5] }) end
	end
	return out
end

-- A run of plain white shelving with its stock, in frame g (back at z 0, +Z out of the front): w long, depth
-- deep. `stock`: the kinds on each level from the floor up. Returns the model and how many rows it holds.
local function stockedShelf(m, name, g, w, depth, height, levels, stock)
	local unit = WB.model(m, name)
	local tops = shelving(unit, g, w, depth, height, levels, SHELF_WHITE, TOP_WOOD)
	local products = WB.model(unit, "Products")
	local boxes = boxesOn(g, w, -0.5, depth + 1.5)
	local placed = 0
	for level, y in tops do
		local gaps = {}
		for _, b in boxes do
			if b[2] == level then table.insert(gaps, b[1]) end
		end
		local clear = (tops[level + 1] or (height + 0.6)) - y - 0.15
		placed += stockLevel(products, stock[level] or stock[#stock], g, -w / 2 + 0.1, w / 2 - 0.1, y, depth, clear, gaps)
	end
	return unit, placed
end

-- The bakery: two wooden racks (the first shop's) of generated bread (Interior Design's props list): a row of
-- loaves on levels 2 and 4, a tray of rolls on level 3, baguettes standing in the basket between the racks.
-- A level with a box place keeps its gap. Without the generated pieces, the first shop's parts-built bread.
local function bakery(m, g, w, rng)
	local unit = WB.model(m, "Bakery")
	local products = WB.model(unit, "Products")
	local crust = { rgb(176, 116, 60), rgb(150, 92, 44), rgb(200, 150, 86), rgb(124, 78, 42) }
	local rackW = (w - 2.6) / 2
	local generated = libSize("BakeryLoafRow") ~= nil and libSize("BakeryRollTray") ~= nil and libSize("BakeryBaguettes") ~= nil
	for _, side in { -1, 1 } do
		local rg = g * CFrame.new(side * (w / 2 - rackW / 2), 0, 0)
		local tops = shelving(unit, rg, rackW, 1.9, 6.2, 4, WOOD)
		local skip = {}
		for _, b in boxesOn(rg, rackW, -0.5, 3.4) do skip[b[2]] = true end
		for level, y in tops do
			if level > 1 and not skip[level] then
				if generated then
					local clear = (tops[level + 1] or 6.2) - y - 0.15
					goods(products, if level % 2 == 0 then "BakeryLoafRow" else "BakeryRollTray", rg, 0, y, 1.9, rackW - 0.2, clear)
				elseif level % 2 == 0 then
					row(rg, rackW, 1.0, y, 0.95, function(at, i)
						item(products, "Loaf", V(0.85, 0.48, 0.55), at * CFrame.new(0, 0.26, 0), crust[(i + level) % #crust + 1], nil, Enum.Material.Sand)
					end)
				else
					row(rg, rackW, 0.55, y, 0.7, function(at, i)
						for _, z in { 0, 0.6 } do
							item(products, "Roll", V(0.45, 0.36, 0.45), at * CFrame.new(0, 0.18, z), crust[(i + rng:NextInteger(0, 1)) % #crust + 1], Enum.PartType.Ball, Enum.Material.Sand)
						end
					end)
				end
			end
		end
	end
	local bg = g * CFrame.new(0, 0, 1.0)
	Build.box(unit, "Basket", bg, V(-0.9, 0, -0.7), V(0.9, 2.4, 0.7), WOOD)
	if generated then
		-- standing in the basket, their lower part in it
		local s = libSize("BakeryBaguettes")
		local k = math.min(1, 1.6 / s.X, 1.2 / s.Z)
		prop(products, "BakeryBaguettes", (bg * CFrame.new(0, 2.4 - math.min(1.0, s.Y * k * 0.45), 0)).Position, -bg.LookVector, s.Y * k)
	else
		for i = 1, 9 do
			local a = (i - 5) * 0.06
			item(products, "Baguette", V(2.6, 0.26, 0.26), bg * CFrame.new(-0.6 + (i % 3) * 0.6, 3.1, -0.45 + math.floor((i - 1) / 3) * 0.45) * CFrame.Angles(a, 0, math.pi / 2 + a), crust[3], Enum.PartType.Cylinder, Enum.Material.Sand)
		end
	end
	return unit
end

-- The offices' framed print (OfficePark's URBAN entry: the cached mesh, its picture, its size), flat on a wall:
-- `centre` its middle, `facing` out of the wall; its front is its -Z as made
local PRINTS = { NaturalRetreatBotanicalPrint = { 110725058576311, 95165516674222, V(3.04, 3.7, 0.3) } }
local function hangPrint(parent, kind, centre, facing)
	local d = PRINTS[kind]
	local cache = game:GetService("ServerStorage"):FindFirstChild("PropMeshCache")
	local src = nil
	if d and cache then
		local prefix = "rbxassetid://" .. d[1] .. "|"
		for _, c in cache:GetChildren() do
			if c:IsA("MeshPart") and string.sub(c.Name, 1, #prefix) == prefix then
				src = c
				break
			end
		end
	end
	if not src then
		S.missing[kind] = (S.missing[kind] or 0) + 1
		return nil
	end
	local p = src:Clone()
	p.Name = kind
	p.TextureID = "rbxassetid://" .. d[2]
	p.Size = d[3]
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.CFrame = CFrame.lookAt(centre, centre + facing)
	p.Parent = parent
	return p
end

-- A sign in the first shop's style (src/kit/Market.luau's signBoard): a maple green board, cream serif letters
-- and a cream trim, its writing on the side facing +Z of cf; no light. `thick`: the board's thickness (0.2)
local function shopSign(parent, cf, w, h, text, thick)
	thick = thick or 0.2
	local s = WB.model(parent, "Sign")
	local board = Build.part(s, "SignBoard", V(w, h, thick), cf, { color = MAPLE_GREEN, collide = false })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.6
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = font("Merriweather", Enum.FontWeight.Bold)
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = CREAM
	label.Parent = gui
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.14, 0)
	pad.PaddingBottom = UDim.new(0.12, 0)
	pad.PaddingLeft = UDim.new(0.05, 0)
	pad.PaddingRight = UDim.new(0.05, 0)
	pad.Parent = label
	local t, tz = 0.08, thick / 2 + 0.02
	for _, r in {
		{ V(-w / 2 - t, -h / 2 - t, -tz), V(w / 2 + t, -h / 2, tz) },
		{ V(-w / 2 - t, h / 2, -tz), V(w / 2 + t, h / 2 + t, tz) },
		{ V(-w / 2 - t, -h / 2, -tz), V(-w / 2, h / 2, tz) },
		{ V(w / 2, -h / 2, -tz), V(w / 2 + t, h / 2, tz) },
	} do
		Build.box(s, "SignTrim", cf, r[1], r[2], { color = CREAM, collide = false, shadow = false })
	end
	return s
end

-- A shelf run's end dressed as the counter (Executive Development and Interior Design, 2026-12-28: the bare
-- white ends were the first thing seen coming in): its green, an inset panel a shade lighter, a cap of the
-- counter top's wood. `ef`: the end's outer face, its middle at the floor, +Z out of the end; w across, h high.
-- `sign`: MM.END_SIGN, a board in the first shop's style on it. Flat: at most 0.2 proud of the end.
local function dressEnd(parent, ef, w, h, sign)
	local e = WB.model(parent, "EndPanel")
	Build.box(e, "Face", ef, V(-w / 2, 0, 0), V(w / 2, h, 0.04), { color = MAPLE_GREEN })
	Build.box(e, "Panel", ef, V(-w / 2 + 0.25, 0.5, 0.04), V(w / 2 - 0.25, h - 0.35, 0.07), { color = MAPLE_GREEN:Lerp(Color3.new(1, 1, 1), 0.1) })
	-- the cap flush with the sides (the 6.1 aisle keeps its width), over the end's 0.16 and 0.1 proud of it
	Build.box(e, "Cap", ef, V(-w / 2, h, -0.18), V(w / 2, h + 0.12, 0.1), TOP_WOOD)
	if sign then shopSign(e, ef * CFrame.new(0, sign.y, 0.07 + 0.06 / 2 + 0.005), sign.w, sign.h, sign.text, 0.06) end
	return e
end

-- A model's world box (min, max), whatever way its pivot turns
local function worldBox(model)
	local cf, s = model:GetBoundingBox()
	local h = V(math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z,
		math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z,
		math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z) / 2
	return cf.Position - h, cf.Position + h
end
-- Fits a placed piece into the world box lo..hi (x and z; made smaller if it must, never larger), then moves it so
-- its bottom is at y and its side toward -x (its back) at lo.X; z centred
local function fitInto(model, lo, hi, y)
	local a, b = worldBox(model)
	local k = math.min(1, (hi.X - lo.X) / (b.X - a.X), (hi.Z - lo.Z) / (b.Z - a.Z))
	if k < 1 then
		model:ScaleTo(model:GetScale() * k)
	end
	a, b = worldBox(model)
	model:PivotTo(model:GetPivot() + V(lo.X - a.X, y - a.Y, (lo.Z + hi.Z) / 2 - (a.Z + b.Z) / 2))
	return k
end

-- A generated piece that must be solid all over: its own collision shape (Default) can leave gaps a body walks through
-- (QA, 2026-12-28: the widest body went through the flower stand at four places along it). Box makes each mesh's
-- collision its whole box. Studio only (CollisionFidelity can't change in a running game). Returns how many parts.
local function solidAsBox(model)
	local n = 0
	for _, d in model:GetDescendants() do
		if d:IsA("MeshPart") and d.CanCollide then
			d.CollisionFidelity = Enum.CollisionFidelity.Box
			n += 1
		end
	end
	return n
end

-- The notice board and the flower bucket stand (Julie's yes, 2026-12-28), from GrindLineAssets (NEW_ASSETS); placed
-- by interior(), and by S.touches156() in the place as it stands. Returns a note.
local function shopPieces(m)
	local notes = {}
	-- the board: its back on the west wall's inner face, facing into the shop (+x), on the front stretch
	local N = MM.NOTICE
	local wx = -HW + WL
	local nb = prop(m, "ShopNoticeBoard", P(wx + 1, FLOOR + N.y0, (N.z0 + N.z1) / 2), V(1, 0, 0), N.h)
	if nb then
		nb.Name = "NoticeBoard"
		-- (world z = Z - lz: the stretch lz z0..z1 is world z from Z - z1 to Z - z0)
		local k = fitInto(nb, V(X + wx + 0.01, 0, Z - N.z1), V(X + wx + 0.5, 0, Z - N.z0), FLOOR + N.y0)
		local a, b = worldBox(nb)
		table.insert(notes, string.format("the notice board %.1f x %.1f x %.2f%s", b.Z - a.Z, b.Y - a.Y, b.X - a.X, k < 1 and string.format(" (made %.2f to fit)", k) or ""))
		-- the run club's card, pinned on its face: the club's banner art on white card, a red pin at its top
		local c = N.card
		local at = V(b.X + 0.025, (a.Y + b.Y) / 2 + c.dy, (a.Z + b.Z) / 2 - c.dz)
		local card = Build.part(m, "RunClubCard", V(c.w, c.h, 0.03), CFrame.lookAt(at, at + V(1, 0, 0)), { color = rgb(248, 246, 240), collide = false, shadow = false })
		card.CanQuery = false
		local decal = Instance.new("Decal")
		decal.Texture = c.image
		decal.Face = Enum.NormalId.Front
		decal.Parent = card
		Build.part(m, "RunClubPin", V(0.09, 0.09, 0.09), CFrame.new(at + V(0.05, c.h / 2 - 0.08, 0)), { color = rgb(196, 52, 44), shape = Enum.PartType.Ball, collide = false, shadow = false })
	end
	-- the flower stand: on the shoppers' side of the counter at its back end, facing the aisle (+x)
	local Fl = MM.FLOWERS
	local fs = prop(m, "ShopFlowerStand", P((Fl.x0 + Fl.x1) / 2, FLOOR, (Fl.z0 + Fl.z1) / 2), V(1, 0, 0), Fl.h, true)
	if fs then
		fs.Name = "FlowerStand"
		local k = fitInto(fs, V(X + Fl.x0 + 0.05, 0, Z - Fl.z1), V(X + Fl.x1, 0, Z - Fl.z0), FLOOR)
		solidAsBox(fs)
		local a, b = worldBox(fs)
		table.insert(notes, string.format("the flower stand %.1f x %.1f x %.1f%s", b.Z - a.Z, b.X - a.X, b.Y - a.Y, k < 1 and string.format(" (made %.2f to fit)", k) or ""))
	end
	return #notes > 0 and table.concat(notes, ", ") or "no notice board or flower stand (not in the library yet)"
end

local function interior()
	local m = section(MM.ROOM)
	table.clear(S.missing)
	S.pieces = 0
	local rng = Random.new(3011)
	-- the floor (and under each doorway), the ceiling
	rect(m, "Floor", -HW + WL, WL, HW - WL, D - WL, FLOOR - 0.2, FLOOR, LOOK.floor)
	rect(m, "Floor", MM.DOOR[1], 0, MM.DOOR[2], WL, FLOOR - 0.2, FLOOR, LOOK.floor)
	rect(m, "Floor", HW - WL, MM.SIDEDOOR[1], HW, MM.SIDEDOOR[2], FLOOR - 0.2, FLOOR, LOOK.floor)
	rect(m, "Ceiling", -HW + WL, WL, HW - WL, D - WL, CEIL, CEIL + 0.1, LOOK.ceiling)
	for i, q in MM.LIGHTS_IN do lamp(m, "CeilingLight" .. i, P(q[1], CEIL - 0.13, q[2])) end
	-- the counter and the till, Ms. Pham's side to the west; the shoppers' side faces east (no PurchasePoint)
	local C = MM.COUNTER
	local cc = P((C.x0 + C.x1) / 2, FLOOR, (C.z0 + C.z1) / 2)
	local cf = CFrame.lookAt(cc, cc + V(1, 0, 0)) -- -Z: the shoppers' side; +X: toward the front
	local cw, cd = C.z1 - C.z0, (C.x1 - C.x0) / 2
	local counter = WB.model(m, "Counter")
	Build.box(counter, "Base", cf, V(-cw / 2, 0, -cd + 0.1), V(cw / 2, 3.4, cd - 0.1), { color = MAPLE_GREEN })
	for i = 0, 2 do
		local a = -cw / 2 + 0.4 + (cw - 0.8) * i / 3
		Build.box(counter, "Panel", cf, V(a + 0.2, 0.5, -cd), V(a + (cw - 0.8) / 3 - 0.2, 2.9, -cd + 0.1), { color = MAPLE_GREEN:Lerp(Color3.new(1, 1, 1), 0.1) })
	end
	Build.box(counter, "Top", cf, V(-cw / 2 - 0.2, 3.4, -cd - 0.1), V(cw / 2 + 0.2, 3.7, cd + 0.1), { color = rgb(122, 84, 54), finish = Build.Finish.Wood })
	-- the till: the Travel Center's store till (screen, drawer, card reader), its screen toward Ms. Pham
	-- (Interior Design, 2026-12-28: a box with a glowing slab read as a placeholder)
	prop(counter, "TCPosTerminal", (cf * CFrame.new(cw / 2 - 1.3, 3.7, 0.2)).Position, -cf.LookVector)
	-- two drinks coolers against the back wall, facing the front (the Travel Center's)
	local Co = MM.COOLERS
	local coolers = WB.model(m, "Coolers")
	for i = 0, 1 do
		local cx = Co.x0 + 3 + i * 6
		prop(coolers, "TCCooler", P(cx, FLOOR, (Co.z0 + Co.z1) / 2), V(0, 0, 1), nil, true)
	end
	-- the bakery racks against the back wall
	local B = MM.BAKERY
	local bpos = P((B.x0 + B.x1) / 2, FLOOR, D - WL)
	bakery(m, CFrame.lookAt(bpos, bpos + V(0, 0, -1)), B.x1 - B.x0, rng) -- +Z into the room
	-- the shelves: plain white shelving with true-size generated stock (Interior Design's props list, in place of
	-- GroceryShelf, whose built-in jars read twice real size); the east wall's backs to the wall, the gondola's
	-- two sides back to back on its spine
	local Wsh = MM.WALLSHELF
	local wb = P(Wsh.x1, FLOOR, (Wsh.z0 + Wsh.z1) / 2)
	local _, wallRows = stockedShelf(m, "WallShelves", CFrame.lookAt(wb, wb + V(1, 0, 0)), Wsh.z1 - Wsh.z0, Wsh.x1 - Wsh.x0, Wsh.h, Wsh.levels, MM.STOCK.wall)
	local G = MM.GONDOLA
	local gm = WB.model(m, "Gondola")
	local gb = P(G.spine, FLOOR, (G.z0 + G.z1) / 2)
	local _, westRows = stockedShelf(gm, "WestSide", CFrame.lookAt(gb, gb + V(1, 0, 0)), G.z1 - G.z0, G.spine - G.x0, G.h, G.levels, MM.STOCK.gondola)
	local _, eastRows = stockedShelf(gm, "EastSide", CFrame.lookAt(gb, gb - V(1, 0, 0)), G.z1 - G.z0, G.x1 - G.spine, G.h, G.levels, MM.STOCK.gondola)
	-- the four ends dressed as the counter, the gondola's toward the door with the shop's name; each end panel
	-- is 0.16 thick round its run's end, so its outer face is 0.08 past it
	local function endFace(lx, lz, out) -- out: +1 toward the front (lz down), -1 toward the back
		local o = P(lx, FLOOR, lz - out * 0.08)
		return CFrame.lookAt(o, o - V(0, 0, out))
	end
	dressEnd(gm, endFace((G.x0 + G.x1) / 2, G.z0, 1), G.x1 - G.x0, G.h, MM.END_SIGN)
	dressEnd(gm, endFace((G.x0 + G.x1) / 2, G.z1, -1), G.x1 - G.x0, G.h)
	local wallEnds = m:FindFirstChild("WallShelves")
	dressEnd(wallEnds, endFace((Wsh.x0 + Wsh.x1) / 2, Wsh.z0, 1), Wsh.x1 - Wsh.x0, Wsh.h)
	dressEnd(wallEnds, endFace((Wsh.x0 + Wsh.x1) / 2, Wsh.z1, -1), Wsh.x1 - Wsh.x0, Wsh.h)
	-- the wall behind the counter: the specials board and the offices' print, flat (Ms. Pham's walk is 5.0)
	local wx = -HW + WL -- the west wall's inner face
	local Sp = MM.SPECIALS
	local spc = P(wx + 0.005, FLOOR + Sp.y0 + Sp.h / 2, (Sp.z0 + Sp.z1) / 2)
	TP.whiteboard(m, "SpecialsBoard", CFrame.lookAt(spc, spc + V(1, 0, 0)), Sp.z1 - Sp.z0, Sp.h, Sp.title, Sp.lines)
	local Pr = MM.PRINT
	local pd = PRINTS[Pr.kind]
	if pd then
		hangPrint(m, Pr.kind, P(wx + pd[3].Z / 2 + 0.01, FLOOR + Pr.y0 + pd[3].Y / 2, (Pr.z0 + Pr.z1) / 2), V(1, 0, 0))
	end
	-- the back wall: the first shop's signs over the bakery and the coolers, and a produce stand between them
	local back = D - WL
	for _, sg in MM.BACK_SIGNS do
		local at = P(sg[2], FLOOR + sg[4] + 0.65, back - 0.13)
		shopSign(m, CFrame.lookAt(at, at + V(0, 0, -1)), sg[3], 1.3, sg[1]) -- its writing toward the front
	end
	local Bs = MM.BACK_STAND
	local sb = P((Bs.x0 + Bs.x1) / 2, FLOOR, Bs.z1)
	local sf = CFrame.lookAt(sb, sb + V(0, 0, -1)) -- +Z into the room, x along the wall
	local stand = WB.model(m, "ProduceStand")
	local hw, dz = (Bs.x1 - Bs.x0) / 2, Bs.z1 - Bs.z0
	local low = Bs.h - 1.2
	Build.box(stand, "StandHigh", sf, V(-hw, 0, 0), V(hw, Bs.h, dz / 2), WOOD)
	Build.box(stand, "StandLow", sf, V(-hw, 0, dz / 2), V(hw, low, dz), WOOD)
	local perStep = math.max(1, math.floor(Bs.crates / 2))
	local crates, tried = 0, 0
	for step, top in { low, Bs.h } do
		local zc = if step == 1 then dz * 0.75 else dz * 0.25
		for j = 1, perStep do
			tried += 1
			local kind = CRATE_KINDS[(tried - 1) % #CRATE_KINDS + 1]
			local s = libSize(kind)
			if s then
				local k = math.min(0.9, (2 * hw / perStep - 0.1) / s.X, (dz / 2 - 0.05) / s.Z)
				local x = -hw + (j - 0.5) * 2 * hw / perStep
				if prop(stand, kind, (sf * CFrame.new(x, top, zc)).Position, -sf.LookVector, s.Y * k) then crates += 1 end
			else
				S.missing[kind] = (S.missing[kind] or 0) + 1
			end
		end
	end
	local touches = shopPieces(m)
	local missing = {}
	for k, n in S.missing do table.insert(missing, k .. " x" .. n) end
	return m, string.format("floor %.1f x %.1f, %d lights, the counter and till, 2 coolers, the bakery, stock rows: the wall %d, the gondola %d + %d (%d generated pieces); the board, the print, %d signs, the stand with %d crates; %s%s",
		W - 2 * WL, D - 2 * WL, #MM.LIGHTS_IN, wallRows, westRows, eastRows, S.pieces, #MM.BACK_SIGNS, crates, touches,
		#missing > 0 and ("; NOT IN THE LIBRARY: " .. table.concat(missing, ", ")) or "")
end

----------------------------------------------------------------------------------------------------
-- The grounds: the lawn round the shop (to home 9's lot line), the forecourt level with the sidewalk, the
-- path from the crescent, the side yard, the bed, the trees, the hedge; the greybox site moved aside
----------------------------------------------------------------------------------------------------
S.LAWN_EAST = -194 -- home 9's lot's east line (Residential's lot is x -236..-194)

-- the crescent's outer back edge at depth z (the sidewalk's edge), x of the point found
local function outerAt(z, off)
	local best, bx = math.huge, nil
	for s = 400, WC.LENGTH, 0.1 do
		local p = (WC.offset(s, off or WC.EDGE))
		local d = math.abs(p[2] - z)
		if d < best then best, bx = d, p[1] end
	end
	return bx
end

local function grounds()
	local m = section("Grounds")
	local site = (function()
		local g = workspace:FindFirstChild("WestbridgeGreybox")
		local node = g and g:FindFirstChild("Sites")
		return node and node:FindFirstChild("30 Corner shop")
	end)()
	local aside = 0
	if site then
		aside += setAside(site:FindFirstChild("Volume"))
		aside += setAside(site:FindFirstChild("Roof"))
	end
	-- the lawn: from 1 under the crescent's sidewalk east to LAWN_EAST, from 1 under Market Street's north
	-- sidewalk north to home 9's lot line
	local zS, zN = WC.MARKET_BACK + 1, MM.LAWN_NORTH
	local pts = {}
	for s = WC.LENGTH, 400, -1 do
		local p = (WC.offset(s, WC.EDGE - 1))
		if p[2] <= zS and p[2] >= zN then table.insert(pts, p) end
	end
	table.insert(pts, 1, { outerAt(zS, WC.EDGE - 1), zS })
	table.insert(pts, { outerAt(zN, WC.EDGE - 1), zN })
	table.insert(pts, { S.LAWN_EAST, zN })
	table.insert(pts, { S.LAWN_EAST, zS })
	-- In plain blocks, one per band BAND deep, each as wide as the shape anywhere in its band (every line
	-- across meets it once: the sidewalk's line runs north and south), so a block reaches at most BAND past the
	-- line, still under the sidewalk. (A fan of long thin wedges draws hundreds of thousands of triangles, read
	-- at the park on 2026-12-28; a block draws twelve.)
	local lawn = WB.model(m, "Lawn")
	local BAND = 2
	local function across(z)
		local x0, x1 = math.huge, -math.huge
		for i = 1, #pts do
			local a, b = pts[i], pts[i % #pts + 1]
			if (a[2] - z) * (b[2] - z) <= 0 then
				if a[2] == b[2] then
					x0, x1 = math.min(x0, a[1], b[1]), math.max(x1, a[1], b[1])
				else
					local x = a[1] + (b[1] - a[1]) * (z - a[2]) / (b[2] - a[2])
					x0, x1 = math.min(x0, x), math.max(x1, x)
				end
			end
		end
		return x0, x1
	end
	local za = zN
	while za < zS - 0.01 do
		local zb = math.min(za + BAND, zS)
		local x0, x1 = math.huge, -math.huge
		for _, z in { za, zb } do
			local a, b = across(z)
			x0, x1 = math.min(x0, a), math.max(x1, b)
		end
		for _, q in pts do
			if q[2] > za and q[2] < zb then x0, x1 = math.min(x0, q[1]), math.max(x1, q[1]) end
		end
		if x1 - x0 > 0.05 then WB.rect(lawn, "Lawn", x0, za, x1, zb, 0, 0.3, LOOK.lawn) end
		za = zb
	end
	-- the forecourt, from the sidewalk to the front, level with both
	local F = MM.FORECOURT
	WB.rect(m, "Forecourt", F.x0, F.z0, F.x1, F.z1, 0, FLOOR, LOOK.pavers)
	-- the side yard up to the side door
	local SY = MM.SIDE
	WB.rect(m, "SideYard", SY.x0 + 0.02, SY.z0, SY.x1, SY.z1, 0, FLOOR, LOOK.pavers) -- (from the wall's face)
	-- the path from the crescent's sidewalk into the porch's opening, its west end cut along the sidewalk's edge
	local PA = MM.PATH
	local xs = math.max(outerAt(PA.z0), outerAt(PA.z1)) + 0.2
	WB.rect(m, "Path", xs, PA.z0, PA.x1 - 0.12, PA.z1, 0, FLOOR, LOOK.pavers) -- (to the porch deck's edge, not under it)
	-- the sliver between the sidewalk's curved edge and the path's square end: one plain block from under the
	-- sidewalk to the path, 0.05 lower so it never shows through the sidewalk's top (no thin wedges for paving:
	-- a fan of them drew hundreds of thousands of triangles at the park, 2026-12-28)
	local pe = WB.model(m, "PathEnd")
	WB.rect(pe, "Pavers", math.min(outerAt(PA.z0), outerAt(PA.z1)) - 0.3, PA.z0, xs, PA.z1, 0, FLOOR - 0.05, LOOK.pavers)
	-- the bed on the forecourt's west end: Maplewood's (mulch 0.85, a sandstone edge 1.1), tall at the back
	local B = MM.BED
	local bed = WB.model(m, "Bed")
	local e = 0.6
	WB.rect(bed, "Edging", B.x0 - e, B.z0 - e, B.x1, B.z0, 0, 1.1, LOOK.sandstone)
	WB.rect(bed, "Edging", B.x0 - e, B.z1, B.x1, B.z1 + e, 0, 1.1, LOOK.sandstone)
	WB.rect(bed, "Edging", B.x0 - e, B.z0, B.x0, B.z1, 0, 1.1, LOOK.sandstone)
	WB.rect(bed, "Edging", B.x1 - e, B.z0, B.x1, B.z1, 0, 1.1, LOOK.sandstone)
	WB.rect(bed, "Mulch", B.x0, B.z0, B.x1 - e, B.z1, 0, 0.85, LOOK.mulch)
	WB.noGrass(bed, B.x0 - e - 0.3, B.z0 - e - 0.3, B.x1 + 0.3, B.z1 + e + 0.3)
	local rows = {
		{ kinds = { "Foxglove", "Cosmos", "Foxglove", "Cosmos", "Asters" }, depth = 0.8, spacing = 1.25 },
		{ kinds = { "Cosmos", "Geraniums", "Daisies", "Asters" }, depth = 2.2, spacing = 1.5 },
		{ kinds = { "Daisies", "Petunias", "Asters", "Geraniums", "Petunias" }, depth = 3.6, spacing = 1.6 },
	}
	local rng = Random.new(3020)
	local clumps = 0
	for ri, r in rows do
		local z = B.z0 + r.depth -- the back is the north side, the low flowers to Market Street
		-- (the lighter planting, Executive Development, 2026-12-28: 9 clumps instead of 17, each 1.45 bigger)
		local n = math.floor((B.x1 - e - B.x0 - 0.6) / (r.spacing * 1.8))
		for k = 0, n - 1 do
			local x = B.x0 + 0.5 + (k + 0.5) * (B.x1 - e - B.x0 - 1) / n + rng:NextNumber(-0.25, 0.25)
			farTag(Scene.place(bed, r.kinds[(k + ri) % #r.kinds + 1], CFrame.new(x, 0.85, z + rng:NextNumber(-0.25, 0.25)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), rng:NextNumber(0.85, 1.15) * 1.45))
			clumps += 1
		end
	end
	-- the trees (street trees: a quarter smaller) and the low hedge toward home 9
	local trees = WB.model(m, "Trees")
	for i, t in MM.TREES do WB.tree(trees, "StoreMaple", t[2], t[3], 0.95, 3030 + i, 0.3) end
	local H = MM.HEDGE
	WB.hedge(m, V(H.x0, 0, H.z), V(H.x1, 0, H.z), 3040, 0.3)
	return m, string.format("lawn to x %d and z %d; forecourt %.0f x %.0f; side yard; path %.1f long; the bed (%d clumps, tagged %s); %d trees; the hedge; greybox pieces set aside: %d",
		S.LAWN_EAST, zN, F.x1 - F.x0, F.z1 - F.z0, PA.x1 - xs, clumps, S.FAR_TAG, #MM.TREES, aside)
end

----------------------------------------------------------------------------------------------------
-- Outside the shop: the produce stands (5 clear of the glass), the chalkboard, the bike rack, the bins behind
-- their cedar screen, the side yard's north screen, the side door's light
----------------------------------------------------------------------------------------------------
local CRATES = { "CrateApples", "CrateOranges", "CrateGreens", "CrateLemons" }
local function produceStand(m, x0, x1, seed)
	local s = WB.model(m, "ProduceStand")
	local zb, zf = -MM.STAND_LZ[1], -MM.STAND_LZ[2] -- out from the wall (the front frame's z)
	local zm = (zb + zf) / 2
	Build.box(s, "StandHigh", FRONT, V(x0, FLOOR, zb), V(x1, FLOOR + 1.6, zm), LOOK.stand)
	Build.box(s, "StandLow", FRONT, V(x0, FLOOR, zm), V(x1, FLOOR + 0.8, zf), LOOK.stand)
	local n = math.max(2, math.floor((x1 - x0) / 2.2))
	for i = 0, n - 1 do
		local x = x0 + (x1 - x0) * (i + 0.5) / n
		Scene.place(s, CRATES[(i + seed) % #CRATES + 1], FRONT * CFrame.new(x, FLOOR + 0.8, (zm + zf) / 2) * CFrame.Angles(0, (i % 2) * math.pi, 0))
		Scene.place(s, CRATES[(i + seed + 2) % #CRATES + 1], FRONT * CFrame.new(x, FLOOR + 1.6, (zb + zm) / 2) * CFrame.Angles(0, ((i + 1) % 2) * math.pi, 0))
	end
	return s
end

-- An A-frame chalkboard (the first shop's), at world (x, z), its writing toward Market Street
local function chalkboard(m, x, z, text)
	local s = WB.model(m, "Chalkboard")
	local f = CFrame.new(x, 0, z) -- faces +Z
	local wood = { color = rgb(120, 84, 54), finish = Build.Finish.Wood }
	for _, side in { -1, 1 } do
		local cf = f * CFrame.new(0, FLOOR + 1.75, side * 0.45) * CFrame.Angles(side * math.rad(-14), 0, 0)
		Build.box(s, "Leg", cf, V(-1.05, -1.75, -0.08), V(1.05, 1.75, 0.08), wood)
		local slate = Build.box(s, "Slate", cf, V(-0.85, -1.25, 0.11 * side - 0.03), V(0.85, 1.45, 0.11 * side + 0.03), { color = rgb(38, 42, 40), finish = { material = Enum.Material.Slate } })
		if side == 1 then
			local gui = Instance.new("SurfaceGui")
			gui.Face = Enum.NormalId.Back
			gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			gui.PixelsPerStud = 60
			gui.LightInfluence = 0.8
			gui.Parent = slate
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(1, 1)
			label.FontFace = font("PatrickHand", Enum.FontWeight.Regular)
			label.TextScaled = true
			label.Text = text
			label.TextColor3 = rgb(244, 240, 228)
			label.Parent = gui
			local pad = Instance.new("UIPadding")
			pad.PaddingTop, pad.PaddingBottom = UDim.new(0.08, 0), UDim.new(0.08, 0)
			pad.PaddingLeft, pad.PaddingRight = UDim.new(0.1, 0), UDim.new(0.1, 0)
			pad.Parent = label
		end
	end
	return s
end

-- A cedar screen of vertical boards between posts, from a to b (world, y ignored), h high
local function screen(m, a, b, h)
	local s = WB.model(m, "CedarScreen")
	local d = V(b.X - a.X, 0, b.Z - a.Z)
	local len = d.Magnitude
	local f = CFrame.lookAt(V(a.X, 0, a.Z), V(b.X, 0, b.Z))
	for _, z in { 0, -len } do Build.box(s, "Post", f, V(-0.22, 0, z - 0.22), V(0.22, FLOOR + h + 0.15, z + 0.22), LOOK.cedarPost) end
	local n = math.max(1, math.floor(len / 0.62))
	for i = 0, n - 1 do
		local z0 = -len * i / n - 0.03
		local z1 = -len * (i + 1) / n + 0.03
		Build.box(s, "Board", f, V(if i % 2 == 0 then -0.06 else 0.0, FLOOR + 0.15, z1), V(if i % 2 == 0 then 0.0 else 0.06, FLOOR + h, z0), LOOK.cedar)
	end
	Build.box(s, "Cap", f, V(-0.14, FLOOR + h, -len), V(0.14, FLOOR + h + 0.12, 0), LOOK.cedarPost)
	return s
end

local function outside()
	local m = section("Outside")
	table.clear(S.missing)
	for i, st in MM.STANDS do produceStand(m, st[1], st[2], i - 1) end
	chalkboard(m, MM.CHALK.x, MM.CHALK.z, "FRESH\nPRODUCE\nDAILY")
	-- the bike rack: two hoops, each north-south, by the door
	local rack = WB.model(m, "BikeRack")
	for i = 0, 1 do
		local x = MM.BIKE.x + i * 2
		local z0, z1 = MM.BIKE.z - 1.3, MM.BIKE.z + 1.3
		WB.rect(rack, "Post", x - 0.12, z0 - 0.12, x + 0.12, z0 + 0.12, FLOOR, FLOOR + 2.8, LOOK.rack)
		WB.rect(rack, "Post", x - 0.12, z1 - 0.12, x + 0.12, z1 + 0.12, FLOOR, FLOOR + 2.8, LOOK.rack)
		WB.rect(rack, "Bar", x - 0.12, z0 - 0.12, x + 0.12, z1 + 0.12, FLOOR + 2.8, FLOOR + 3.04, LOOK.rack)
	end
	-- the bins (two wheelie bins and a recycling bin) facing the yard, the cedar screen behind them
	local bins = WB.model(m, "Bins")
	for i, b in MM.BINS do
		local bin = prop(bins, if i == #MM.BINS then "ShopRecyclingBin" else "ShopWheelieBin", V(b[1], FLOOR, b[2]), V(-1, 0, 0), 3.7, true)
		if bin then bin.Name = "Bin" .. i end
	end
	local SC = MM.SCREEN
	screen(m, V(SC.x - 0.3, 0, SC.z0), V(SC.x - 0.3, 0, SC.z1), MM.NORTH_SCREEN.h)
	local NS = MM.NORTH_SCREEN
	screen(m, V(NS.x0 + 0.1, 0, NS.z), V(NS.x1 - 0.1, 0, NS.z), NS.h)
	-- the side door's light, on the wall on its Market Street side
	local sl = MM.LIGHTS_OUT[2]
	local lantern = WB.model(m, "SideDoorLight")
	local at = V(sl[2], DOOR_H + 0.9, sl[3])
	WB.rect(lantern, "Plate", -216, sl[3] - 0.3, -215.9, sl[3] + 0.3, at.Y - 0.6, at.Y + 0.6, { color = rgb(30, 32, 34) })
	WB.rect(lantern, "Arm", -215.9, sl[3] - 0.06, at.X, sl[3] + 0.06, at.Y + 0.35, at.Y + 0.47, { color = rgb(30, 32, 34) })
	local glow = Build.part(lantern, "Lantern", V(0.5, 0.8, 0.5), CFrame.new(at.X + 0.15, at.Y, at.Z), { color = rgb(255, 238, 206), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	WB.rect(lantern, "Cap", at.X - 0.15, sl[3] - 0.33, at.X + 0.45, sl[3] + 0.33, at.Y + 0.4, at.Y + 0.55, { color = rgb(30, 32, 34) })
	local pl = Instance.new("PointLight")
	pl.Color = Color3.fromRGB(MM.LIGHT.color[1], MM.LIGHT.color[2], MM.LIGHT.color[3])
	pl.Brightness, pl.Range, pl.Shadows = 0.8, 14, false
	pl.Parent = glow
	local missing = {}
	for k, n in S.missing do table.insert(missing, k .. " x" .. n) end
	return m, string.format("%d stands, the chalkboard, the bike rack, %d bins, 2 screens, the side door's light%s", #MM.STANDS, #MM.BINS,
		#missing > 0 and ("; NOT IN THE LIBRARY: " .. table.concat(missing, ", ")) or "")
end

----------------------------------------------------------------------------------------------------
-- Build, report, remove
----------------------------------------------------------------------------------------------------
local SECTIONS = { { "Grounds", grounds }, { "Building", building }, { "Porch", porch }, { MM.ROOM, interior }, { "Outside", outside } }

function S.build(which)
	assert(game.PlaceId == 120349618372230, "MapleMarketWestbridge: Grind Line Test only")
	which = which or "All"
	if which == "All" then root(true) end
	local plain = Build.plain
	Build.plain = true -- plain parts, no unions (they load late on phones)
	local out = {}
	local ok, err = pcall(function()
		for _, s in SECTIONS do
			if which == "All" or which == s[1] then
				local m, note = s[2]()
				table.insert(out, string.format("%s: %s (%d parts)", s[1], note or "", WB.finish(m)))
			end
		end
	end)
	Build.plain = plain
	if not ok then error(err, 0) end
	local line = "[MapleMarketWestbridge] " .. table.concat(out, " | ")
	print(line)
	return line
end

-- Read-only: each named library piece's size (or MISSING), from ServerStorage.GrindLineAssets
local function library(names)
	local lib = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
	local out = {}
	for _, n in names do
		local a = lib and lib:FindFirstChild(n)
		if not a then
			table.insert(out, n .. " MISSING")
		elseif a:IsA("Model") then
			local _, s = a:GetBoundingBox()
			table.insert(out, string.format("%s %.1fx%.1fx%.1f", n, s.X, s.Y, s.Z))
		elseif a:IsA("BasePart") then
			table.insert(out, string.format("%s %.1fx%.1fx%.1f", n, a.Size.X, a.Size.Y, a.Size.Z))
		else
			table.insert(out, n .. " (" .. a.ClassName .. ")")
		end
	end
	return table.concat(out, ", ")
end
-- Read-only, before building: the greybox site, what stands on the shop's ground (to settle LAWN_EAST), the library
function S.survey()
	local out = {}
	local g = workspace:FindFirstChild("WestbridgeGreybox")
	local site = g and g:FindFirstChild("Sites") and g.Sites:FindFirstChild("30 Corner shop")
	local names = {}
	for _, c in (if site then site:GetChildren() else {}) do table.insert(names, c.Name) end
	table.insert(out, "site 30: " .. (if site then table.concat(names, ", ") else "not found"))
	-- everything on the ground from the crescent to x -190, z -1121 to -1056, up to 3 high, by its model
	local params = OverlapParams.new()
	local seen = {}
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(-245, 1.5, -1088.5), V(110, 3, 65), params) do
		local m = p.Parent
		local key = m and m:GetFullName() or "?"
		if not string.find(key, "WillowCrescent", 1, true) and not string.find(key, "30 Corner shop", 1, true) then
			local lo = p.Position - p.Size / 2
			local hi = p.Position + p.Size / 2
			local e = seen[key] or { n = 0, x0 = math.huge, x1 = -math.huge, z0 = math.huge, z1 = -math.huge }
			e.n += 1
			e.x0, e.x1 = math.min(e.x0, lo.X), math.max(e.x1, hi.X)
			e.z0, e.z1 = math.min(e.z0, lo.Z), math.max(e.z1, hi.Z)
			seen[key] = e
		end
	end
	for k, e in seen do table.insert(out, string.format("%s: %d parts, x %.0f..%.0f z %.0f..%.0f", k, e.n, e.x0, e.x1, e.z0, e.z1)) end
	table.insert(out, "library: " .. library({ "TCCooler", "GroceryShelf", "CrateApples", "CrateOranges", "CrateGreens", "CrateLemons", "Bench", "StoreMaple", "Boxwood",
		"Foxglove", "Cosmos", "Daisies", "Geraniums", "Asters", "Petunias", "ShopWheelieBin", "ShopRecyclingBin" }))
	local line = "[MapleMarketWestbridge survey] " .. table.concat(out, " | ")
	print(line)
	return line
end

-- Version 156, in the place as it stands (nothing else is built again): the walls' lining repainted the warmer
-- white, and the notice board, the run club's card and the flower stand put in (any old ones by these names
-- first taken out of the room). The pieces must be in GrindLineAssets first.
function S.touches156()
	assert(game.PlaceId == 120349618372230, "MapleMarketWestbridge: Grind Line Test only")
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(S.NAME)
	local room = r and r:FindFirstChild(MM.ROOM)
	assert(room, "MapleMarketWestbridge.touches156: the shop isn't built")
	local painted, other = 0, 0
	for _, d in r:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Lining" then
			if d.Color == LINING_BEFORE or d.Color == LINING then
				d.Color = LINING
				painted += 1
			else
				other += 1
			end
		end
	end
	for _, n in { "NoticeBoard", "RunClubCard", "RunClubPin", "FlowerStand" } do
		local old = room:FindFirstChild(n)
		while old do
			old:Destroy()
			old = room:FindFirstChild(n)
		end
	end
	table.clear(S.missing)
	local note = shopPieces(room)
	local line = string.format("[MapleMarketWestbridge] %d lining parts in the warmer white%s; %s", painted,
		other > 0 and string.format(" (%d of another colour left)", other) or "", note)
	print(line)
	return line
end

-- In the place as it stands: the flower stand made solid all over (its meshes' collision as their boxes), nothing
-- else touched; a second run changes nothing. QA's find of 2026-12-28.
function S.standSolid()
	assert(game.PlaceId == 120349618372230, "MapleMarketWestbridge: Grind Line Test only")
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(S.NAME)
	local room = r and r:FindFirstChild(MM.ROOM)
	local fs = room and room:FindFirstChild("FlowerStand")
	assert(fs, "MapleMarketWestbridge.standSolid: no flower stand in the shop")
	local before = {}
	for _, d in fs:GetDescendants() do
		if d:IsA("MeshPart") then
			table.insert(before, d.Name .. " " .. d.CollisionFidelity.Name)
		end
	end
	local n = solidAsBox(fs)
	local line = string.format("[MapleMarketWestbridge] the flower stand: %d mesh parts' collision as their boxes (were: %s)", n, table.concat(before, ", "))
	print(line)
	return line
end

function S.report()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(S.NAME)
	if not r then return "[MapleMarketWestbridge] not built" end
	local parts, meshes, lights, shadows, unions, tags = 0, 0, 0, 0, 0, 0
	for _, d in r:GetDescendants() do
		if d:IsA("BasePart") then parts += 1 end
		if d:IsA("MeshPart") then meshes += 1 end
		if d:IsA("UnionOperation") then unions += 1 end
		if d:IsA("Light") then
			lights += 1
			if d.Shadows then shadows += 1 end
		end
		for _, t in MM.NO_TAGS do if d:HasTag(t) then tags += 1 end end
	end
	local secs = {}
	for _, c in r:GetChildren() do table.insert(secs, c.Name .. " " .. WB.countParts(c)) end
	local line = string.format("[MapleMarketWestbridge] %s; %d parts (%d meshes, %d unions); %d lights, %d casting shadows; homes' tags: %d", table.concat(secs, ", "), parts, meshes, unions, lights, shadows, tags)
	print(line)
	return line
end

function S.remove()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(S.NAME)
	if r then r:Destroy() end
	local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
	local g = keep and keep:FindFirstChild(S.KEY)
	local back, lost = 0, 0
	if g then
		for _, c in g:GetChildren() do
			local parent = byPath(c:GetAttribute("MMW_From") or "")
			if parent then
				c:SetAttribute("MMW_From", nil)
				c.Parent = parent
				back += 1
			else
				lost += 1
			end
		end
		if #g:GetChildren() == 0 then g:Destroy() end
	end
	local line = string.format("[MapleMarketWestbridge] removed%s; %d pieces put back%s", r and "" or " (it wasn't built)", back, lost > 0 and string.format(", %d kept in GreyboxReplaced.%s", lost, S.KEY) or "")
	print(line)
	return line
end

return S
