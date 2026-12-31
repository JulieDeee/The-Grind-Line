--!nocheck
-- Willow Crescent Park, the neighbourhood park inside Willow Crescent (site 30's park), built to the agreed plan:
-- docs/world/OUTDOOR_SPACES_AND_CORNER_SHOP.md section 1 and docs/world/westbridge/43-willow-crescent-park.svg.
-- Every number comes from WillowParkPlan.luau, the module the plan tool (tools/westbridge-plan/willow-park.luau)
-- checks, so what's built is what was agreed. Grind Line Test ONLY. Lives in ServerStorage.WestbridgeKit and runs
-- inside the kit clone (README.md), beside WB, WillowCrescent and Hospitality.
--
-- Julie's go-ahead (2026-12-28, via Executive Development): "finsh the park, maple market and the downtown area";
-- section 4's recommendations 1, 2 and 4 are taken as yes: the new picnic table, litter bin and dog bag station
-- made with Studio's generator (ServerStorage.GrindLineAssets, names in NEW_ASSETS), Maplewood Park's playground
-- pieces reused, the name Willow Crescent Park. Point 3 is chosen on pictures: build("Planting", { light = true })
-- plants the lighter version (the oaks as maples, the beds at half the clumps, each 1.4 times bigger).
--
-- Everything is in one model, Workspace.Westbridge.WillowCrescentPark, so it comes out by that name:
--   require(kit.WillowCrescentPark).build("All")             -- everything, as drawn (or { light = true })
--   require(kit.WillowCrescentPark).build("Planting", opts)  -- one section again: Ground, Walks, Crossings,
--                                                            --   Playground, DogRun, Furniture, Planting
--   require(kit.WillowCrescentPark).report()                 -- read-only: parts, lights, what's missing
--   require(kit.WillowCrescentPark).remove()                 -- takes it all out and puts back what it moved
-- What it moves (never deletes) goes to ServerStorage.GreyboxReplaced.WillowCrescentPark, each piece with the path
-- it came from (WCP_From), so remove() restores it: the greybox's park slab, and the crescent's sidewalk pieces
-- and centre-line dashes where the three crossings go (the plan's kerb ramps, agreed with Residential and Gameplay).
-- Nothing else standing is touched. No lighting, no shadows changed, no uploads, no JobType anywhere.

local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local Storefront = require(script.Parent.Storefront)
local WB = require(script.Parent.WB)
local WC = require(script.Parent.WillowCrescent)
local WPP = require(script.Parent.WillowParkPlan)

local V = Vector3.new
local L = WB.Look
local rgb = WB.rgb
local PK = WPP.PK

local P = {}
P.NAME = "WillowCrescentPark"
P.KEY = "WillowCrescentPark" -- the set-aside group, and the attributes' prefix (WCP_)
-- Every flower's mesh gets this tag: the game fades it on each player's screen when it's far off, with the
-- open ground's distances (FarPlantController, Gameplay; whole to about 90, gone by about 140). A clump draws
-- about 7,950 triangles whatever its kind (read in Play, 2026-12-28), so the beds were over half the park's.
P.FAR_TAG = "FarPlantOpen"
local function farTag(model)
	local n = 0
	if model then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d:AddTag(P.FAR_TAG)
				n += 1
			end
		end
	end
	return n
end

-- Heights: the lawn as Linden Court's courtyard (0.3), the pavers just above, Westbridge's sidewalks 0.8
local Y = { lawn = 0.3, pave = 0.32, pad = 0.315, rubber = 0.34, fore = 0.8, road = 0.2, walk = 0.8, mulch = 0.85, edge = 1.1 }
P.Y = Y
local RAMP = 6 -- each walk in falls from the sidewalk's 0.8 to the pavers over its first 6 (no step)
local KERB_RUN = 4.2 -- the crossings' kerb ramps: 0.6 down over 4.2, the sidewalk's back 0.8 left level

-- Looks
local LOOK = {
	lawn = L.lawn,
	pavers = L.pavers,
	walk = L.walk,
	mulch = { color = rgb(84, 60, 42), finish = { material = Enum.Material.Ground } },
	sandstone = { color = rgb(198, 164, 124), finish = { material = Enum.Material.Cobblestone } }, -- Maplewood's bed edge
	stone = { color = rgb(212, 204, 188), finish = { material = Enum.Material.Limestone } }, -- Maplewood's sign piers
	rubber = { color = rgb(150, 92, 76), finish = { material = Enum.Material.Rubber } }, -- poured rubber
	rubberEdge = { color = rgb(163, 167, 174), finish = { material = Enum.Material.Concrete } },
	rail = { color = rgb(30, 32, 34), finish = { material = Enum.Material.SmoothPlastic } }, -- black (not Metal: it reads brass on phones)
}

-- New pieces (Julie's yes, section 4 question 1), made with Studio's generator and kept in
-- ServerStorage.GrindLineAssets: { name, height, what to ask the generator }
-- (the 4th: the generator's triangle limit. Made first with none, they read about 7,000 (the bin), 11,000 (the
-- table) and 30,000 (the bag station) close up; Executive Development, 2026-12-28: remade lighter, same look,
-- under the same names, the heavy ones kept in GreyboxReplaced)
P.NEW_ASSETS = {
	{ "ParkPicnicTable", 2.9, "a realistic wooden park picnic table with attached bench seats both sides, weathered natural pine planks, dark steel A-frame legs, about 6.5 long", 2500 },
	{ "ParkLitterBin", 3.2, "a realistic park litter bin: a dark green slatted steel bin with a domed lid and a side opening, on a short post base", 1500 },
	{ "ParkDogBagStation", 4.6, "a realistic dog waste bag station on a dark green post: a small bag dispenser box near the top with a paw sign, a small lidded bin below it", 2000 },
}

----------------------------------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------------------------------
local function V3(p, y) return V(p[1], y or 0, p[2]) end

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
		if node == game then
			node = game:FindFirstChild(name) or (name == "Workspace" and workspace) or nil
		else
			node = node and node:FindFirstChild(name)
		end
		if not node then return nil end
	end
	return node
end

-- Puts back what this builder moved aside (all of it, or those whose old place's path contains `only`)
local function restore(only)
	local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
	local g = keep and keep:FindFirstChild(P.KEY)
	local back, lost = 0, 0
	if g then
		for _, c in g:GetChildren() do
			local to = c:GetAttribute("WCP_From")
			if to and (not only or string.find(to, only, 1, true)) then
				local parent = byPath(to)
				if parent then
					c:SetAttribute("WCP_From", nil)
					c.Parent = parent
					back += 1
				else
					lost += 1
				end
			end
		end
		if #g:GetChildren() == 0 then g:Destroy() end
	end
	return back, lost
end

-- Moves a piece aside (kept, never deleted), noting where it came from so remove() puts it back
local function setAside(inst)
	if not inst then return 0 end
	inst:SetAttribute("WCP_From", fullPath(inst.Parent))
	WB.setAside(inst, P.KEY)
	return 1
end

local function root(fresh)
	local wb = workspace:FindFirstChild("Westbridge")
	if not wb then
		wb = Instance.new("Model")
		wb.Name = "Westbridge"
		wb.Parent = workspace
	end
	local r = wb:FindFirstChild(P.NAME)
	if r and fresh then
		r:Destroy()
		r = nil
	end
	if not r then
		r = WB.model(wb, P.NAME, { Area = "Willow Crescent Park", Plan = "docs/world/westbridge/43-willow-crescent-park.svg" })
	end
	return r
end

local function section(name)
	local r = root(false)
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(r, name)
end

-- A ramp from a (high, yA) to b (low, yB), `width` across, with a base under it from 0 (y ignored in a, b)
local function ramp(parent, name, a, b, width, yA, yB, look)
	local a2, b2 = V(a.X, 0, a.Z), V(b.X, 0, b.Z)
	local d = a2 - b2
	local len = d.Magnitude
	local toward = d.Unit -- the wedge's back (+Z), its high end, toward a
	local lo = math.min(yA, yB)
	local pr = table.clone(look)
	pr.class = "WedgePart"
	local mid = (a2 + b2) / 2
	Build.part(parent, name, V(width, math.abs(yA - yB), len), CFrame.fromMatrix(mid + V(0, (yA + yB) / 2, 0), Vector3.yAxis:Cross(toward), Vector3.yAxis, toward), pr)
	if lo > 0.01 then
		WB.strip(parent, name .. "Base", a2, b2, width, 0, lo, look)
	end
end

-- A copy of a library piece (GrindLineAssets), its base centred at `at`, its front (-Z) facing `facing`,
-- scaled to `height`; solid or walk-through. Returns nil (and notes it) if the piece isn't in the library.
P.missing = {}
P.TURN = {}
local TURN = P.TURN
local function prop(parent, kind, at, facing, height, solid)
	local lib = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
	local src = lib and lib:FindFirstChild(kind)
	if not src then
		P.missing[kind] = (P.missing[kind] or 0) + 1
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
P.prop = prop

-- What stands at a point: the forecourt (level with the sidewalk), the playground's rubber, or pavers
local function surface(x, z)
	local F, Pl = PK.FORECOURT, PK.PLAY
	if x >= F.x0 and x <= F.x1 and z >= F.z0 and z <= F.z1 then return Y.fore end
	if x >= Pl.x0 and x <= Pl.x1 and z >= Pl.z0 and z <= Pl.z1 then return Y.rubber end
	return Y.pave
end
local function onPavers(x, z) -- a piece here needs no pad of its own (it's on the forecourt, the rubber, the gate pad or the garden)
	local F, Pl, Q, G = PK.FORECOURT, PK.PLAY, PK.GATEPAD, PK.GARDEN
	if x >= F.x0 and x <= F.x1 and z >= F.z0 and z <= F.z1 then return true end
	if x >= Pl.x0 - 0.2 and x <= Pl.x1 and z >= Pl.z0 - 0.2 and z <= Pl.z1 then return true end
	if x >= Q.x0 and x <= Q.x1 and z >= Q.z0 and z <= Q.z1 then return true end
	return (x - G.x) ^ 2 + (z - G.z) ^ 2 <= (G.r - 0.8) ^ 2
end

----------------------------------------------------------------------------------------------------
-- The ground: a lawn over the whole inside of the crescent, its edge 1 under the inner sidewalk and
-- under Market Street's north sidewalk, so no old ground shows (the greybox slab set aside)
----------------------------------------------------------------------------------------------------
local function ground()
	local m = section("Ground")
	local slab = (function()
		local g = workspace:FindFirstChild("WestbridgeGreybox")
		local node = g and g:FindFirstChild("Sites")
		node = node and node:FindFirstChild("30 Corner shop")
		return node and node:FindFirstChild("Neighbourhood park")
	end)()
	local aside = setAside(slab)
	if aside == 0 then
		local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
		local g = keep and keep:FindFirstChild(P.KEY)
		if g and g:FindFirstChild("Neighbourhood park") then aside = 1 end -- set aside by an earlier build
	end
	-- the polygon: the inner sidewalk 1 in from its back edge, every 4 along the line, closed under Market
	-- Street's north sidewalk (z MARKET_BACK + 1)
	local zCut = WC.MARKET_BACK + 1
	local pts = {}
	local function at(s) return (WC.offset(s, -(WC.EDGE - 1))) end
	local prev
	-- (from 20 before the line's start to 20 past its end: WC.at runs straight on past either end, so both
	-- ends cross zCut and the polygon closes along it)
	for s = -20, WC.LENGTH + 20, 0.25 do
		local p = at(s)
		local inside = p[2] <= zCut
		if prev ~= nil and inside ~= prev then
			-- where the line crosses zCut: straight between the two samples
			local q = at(s - 0.25)
			local t = (zCut - q[2]) / (p[2] - q[2])
			table.insert(pts, { q[1] + (p[1] - q[1]) * t, zCut })
		end
		if inside and (#pts == 0 or s % 4 == 0) then table.insert(pts, p) end
		prev = inside
	end
	-- the lawn in plain blocks, one per band BAND deep across the polygon (a convex shape: the crescent turns
	-- one way all round), each as wide as the polygon anywhere in its band. So a block's ends reach at most
	-- BAND past the line, still under the sidewalk (the line is 1 in from its back edge, the kerb 5 in) and
	-- above the kerb ramps' slope there. (A fan of long thin wedges from the middle drew about 460,000
	-- triangles from the north tip, read in Play on 2026-12-28; a block draws twelve.)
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
	local zTop = math.huge
	for _, p in pts do zTop = math.min(zTop, p[2]) end
	local area, blocks = 0, 0
	local za = zTop
	while za < zCut - 0.01 do
		local zb = math.min(za + BAND, zCut)
		local x0, x1 = math.huge, -math.huge
		for _, z in { za, zb } do
			local a, b = across(z)
			x0, x1 = math.min(x0, a), math.max(x1, b)
		end
		for _, p in pts do
			if p[2] > za and p[2] < zb then x0, x1 = math.min(x0, p[1]), math.max(x1, p[1]) end
		end
		if x1 - x0 > 0.05 then
			WB.rect(m, "Lawn", x0, za, x1, zb, 0, Y.lawn, LOOK.lawn)
			area += (x1 - x0) * (zb - za)
			blocks += 1
		end
		za = zb
	end
	m:SetAttribute("Area", math.floor(area))
	return m, string.format("lawn %.0f square studs in %d blocks; greybox slab %s", area, blocks, aside > 0 and "set aside" or "not found")
end

----------------------------------------------------------------------------------------------------
-- The walks: the loop, the four walks in, the axis walk, the forecourt, the north garden's paving, the
-- dog run's gate pad, and a pad under each bench, lamp and bin that isn't already on pavers
----------------------------------------------------------------------------------------------------
local function walks()
	local m = section("Walks")
	-- the loop: 6 wide on its rounded-rectangle centre line, every 5 degrees round the corners
	local loop = WB.model(m, "Loop", { Lap = math.floor(WPP.loopLength()) })
	local c = WPP.LOOP_C
	local pts = {}
	for _, p in c do table.insert(pts, V3(p)) end
	WB.path(loop, "Pavers", pts, PK.WALK, 0, Y.pave, LOOK.pavers, true)
	-- the forecourt at the south gate, level with Market Street's sidewalk
	local F = PK.FORECOURT
	WB.rect(m, "Forecourt", F.x0, F.z0, F.x1, F.z1, 0, Y.fore, LOOK.pavers) -- (to Market Street's sidewalk, not under it: both tops are 0.8)
	-- the walks in
	local links = WB.model(m, "WalksIn")
	for _, k in PK.LINKS do
		local a, b = WPP.linkLine(k)
		local A, B = V3(a), V3(b)
		local u = (B - A).Unit
		local w = WB.model(links, "Walk", { Name = k.name })
		if type(k.from) == "table" then
			-- the south gate: from the forecourt's back edge, down over RAMP, then level to the loop
			local top = V(A.X, 0, F.z0)
			ramp(w, "Ramp", top, top + u * RAMP, PK.LINK, Y.fore, Y.pave, LOOK.pavers)
			WB.strip(w, "Pavers", top + u * (RAMP - 0.3), B + u * 0.6, PK.LINK, 0, Y.pave, LOOK.pavers)
		else
			-- from the inner sidewalk's back edge (tucked 0.3 under it), down over RAMP, then level
			local G = PK.GARDEN
			ramp(w, "Ramp", A - u * 0.3, A + u * RAMP, PK.LINK, Y.walk - 0.03, Y.pave, LOOK.pavers) -- (0.03 under the sidewalk's top where it tucks under, so the two never flicker)
			if k.side == "north" then
				-- it runs into the north garden's paved circle and on from its far side to the loop
				local zN, zS = G.z - G.r, G.z + G.r
				WB.strip(w, "Pavers", A + u * (RAMP - 0.3), V(A.X, 0, zN + 0.5), PK.LINK, 0, Y.pave, LOOK.pavers)
				WB.strip(w, "Pavers", V(A.X, 0, zS - 0.5), B + u * 0.6, PK.LINK, 0, Y.pave, LOOK.pavers)
			else
				WB.strip(w, "Pavers", A + u * (RAMP - 0.3), B + u * 0.6, PK.LINK, 0, Y.pave, LOOK.pavers)
			end
		end
	end
	-- the axis walk across the middle
	local AX = PK.AXIS_WALK
	WB.strip(m, "AxisWalk", V(AX.x, 0, AX.z0 - 0.6), V(AX.x, 0, AX.z1 + 0.6), PK.LINK, 0, Y.pave, LOOK.pavers)
	-- the north garden's paved circle (the round bed is Planting's)
	local G = PK.GARDEN
	WB.disc(m, "GardenPaving", V(G.x, 0, G.z), G.r, 0, Y.pave, LOOK.pavers)
	-- the dog run's gate pad
	local Q = PK.GATEPAD
	WB.rect(m, "GatePad", Q.x0, Q.z0, Q.x1 + 0.3, Q.z1, 0, Y.pave, LOOK.pavers)
	-- pads: under each bench (7.2 x 3, so it reaches the walk it stands beside), lamp and bin (2.2 square)
	local pads = WB.model(m, "Pads")
	local n = 0
	for _, b in PK.BENCHES do
		if not onPavers(b[1], b[2]) then
			local at, face = V(b[1], 0, b[2]), V(b[3] - b[1], 0, b[4] - b[2]).Unit
			local side = V(-face.Z, 0, face.X)
			WB.strip(pads, "BenchPad", at - side * 3.6, at + side * 3.6, 3.0, 0, Y.pad, LOOK.pavers)
			n += 1
		end
	end
	for _, list in { PK.LAMPS, PK.BINS } do
		for _, q in list do
			if not onPavers(q[1], q[2]) then
				WB.rect(pads, "Pad", q[1] - 1.1, q[2] - 1.1, q[1] + 1.1, q[2] + 1.1, 0, Y.pad, LOOK.pavers)
				n += 1
			end
		end
	end
	return m, string.format("loop %.0f a lap; %d walks in; %d pads", WPP.loopLength(), #PK.LINKS, n)
end

----------------------------------------------------------------------------------------------------
-- The crossings: three over the crescent's street, 6 wide, a zebra on the asphalt and a kerb ramp in each
-- sidewalk (0.6 down over 4.2 from the kerb, the back 0.8 level). The sidewalk pieces there are moved aside and
-- built again round the ramps; the centre line's dashes across them are moved aside too.
----------------------------------------------------------------------------------------------------
local function crossings()
	local m = section("Crossings")
	restore("Streets/WillowCrescent") -- built again: the street's own pieces back first, then moved aside afresh
	local wb = workspace:FindFirstChild("Westbridge")
	local cres = wb and wb:FindFirstChild("Streets")
	cres = cres and cres:FindFirstChild("WillowCrescent")
	assert(cres, "WillowCrescentPark: Workspace.Westbridge.Streets.WillowCrescent not found (ResidentialStreets Crescent first)")
	local sidewalks = cres:FindFirstChild("Sidewalks")
	local paint = cres:FindFirstChild("Paint")
	local LOW = 0.015 -- its own height step, between the street's 0, 0.01 and 0.02
	local moved, built = 0, 0
	-- a band piece between sA and sB at offsets o0..o1 (signed), from y0 to y1; `wedge`: high at o1's side
	-- How far a piece reaches past a station on a bend, so the outside never gaps (WillowCrescent's own rule)
	local function reach(i, off, w)
		local ST = WC.ST
		if i <= 1 or i >= #ST then return 0 end
		local a, b, c = (WC.offset(ST[i - 1], off)), (WC.offset(ST[i], off)), (WC.offset(ST[i + 1], off))
		local u0, u1 = WC.unit(WC.sub(b, a)), WC.unit(WC.sub(c, b))
		local turn = math.acos(math.clamp(WC.dot(u0, u1), -1, 1))
		if turn < 1e-4 then return 0 end
		return w / 2 * math.tan(turn / 2) + 0.02
	end
	-- A piece of the band o0..o1 (signed offsets) from sA to sB, inside the street's piece i: a station's end
	-- reaches as the street's own pieces do, a crossing's end stops square. A level piece stands at the
	-- street piece's own height step; the ramps at LOW. wedge: a ramp from y0 at o0 up to y1 at o1.
	local function bandPiece(parent, name, i, sA, sB, o0, o1, y0, y1, wedge)
		local mid, w = (o0 + o1) / 2, math.abs(o1 - o0)
		local p0, p1 = (WC.offset(sA, mid)), (WC.offset(sB, mid))
		local d = V(p1[1] - p0[1], 0, p1[2] - p0[2])
		local u = d.Unit
		local extA = if math.abs(sA - WC.ST[i]) < 1e-6 then reach(i, mid, w) else 0
		local extB = if math.abs(sB - WC.ST[i + 1]) < 1e-6 then reach(i + 1, mid, w) else 0
		local len = d.Magnitude + extA + extB
		local c = V((p0[1] + p1[1]) / 2, 0, (p0[2] + p1[2]) / 2) + u * ((extB - extA) / 2)
		local LOW = if wedge or name == "RampBack" then LOW else (i % 3) * WC.LOW
		if wedge then
			-- across the band, from the kerb (low) to the back (high): toward the back
			local n = WC.left({ u.X, u.Z })
			local toward = if o1 > o0 then V(n[1], 0, n[2]) else V(-n[1], 0, -n[2])
			local pr = table.clone(LOOK.walk)
			pr.class = "WedgePart"
			Build.part(parent, name, V(len, y1 - y0, w), CFrame.fromMatrix(c + V(0, (y0 + y1) / 2 - LOW, 0), Vector3.yAxis:Cross(toward), Vector3.yAxis, toward), pr)
			if y0 > 0.01 then
				Build.part(parent, name .. "Base", V(w, y0, len), CFrame.lookAt(c + V(0, y0 / 2 - LOW, 0), c + V(0, y0 / 2 - LOW, 0) + u), LOOK.walk)
			end
		else
			Build.part(parent, name, V(w, y1 - y0, len), CFrame.lookAt(c + V(0, (y0 + y1) / 2 - LOW, 0), c + V(0, (y0 + y1) / 2 - LOW, 0) + u), LOOK.walk)
		end
		built += 1
	end
	local lines = {}
	for _, k in PK.LINKS do
		if k.from == "inner" then
			local sc = WPP.crossingS(k)
			local s0, s1 = sc - PK.CROSSING_W / 2, sc + PK.CROSSING_W / 2
			local cm = WB.model(m, "Crossing", { Walk = k.name, S = math.floor(sc * 10 + 0.5) / 10 })
			for _, band in { { "ParkSide", -1 }, { "HomesSide", 1 } } do
				local bm = sidewalks and sidewalks:FindFirstChild(band[1])
				assert(bm, "WillowCrescentPark: the crescent's " .. band[1] .. " sidewalk not found")
				local side = band[2]
				local kerb, back = side * WC.HALF, side * WC.EDGE
				local a0, b0 = math.min(kerb, back), math.max(kerb, back)
				for i = 1, #WC.ST - 1 do
					local sa, sb = WC.ST[i], WC.ST[i + 1]
					if sa < s1 and sb > s0 then
						assert(not WC.cutAt(i), "WillowCrescentPark: a crossing meets a kerb cut at s " .. sa)
						local g = WC.piece(i, a0, b0)
						local found
						for _, p in bm:GetChildren() do
							if p:IsA("BasePart") and p.Name == "Sidewalk" and math.abs(p.Position.X - g.c[1]) < 0.06 and math.abs(p.Position.Z - g.c[2]) < 0.06 then
								found = p
							end
						end
						assert(found, string.format("WillowCrescentPark: the %s piece at s %.1f (%.1f, %.1f) not found", band[1], sa, g.c[1], g.c[2]))
						moved += setAside(found)
						-- built again: level either side of the crossing, then the ramp and the level back
						if s0 - sa > 0.05 then bandPiece(cm, "Sidewalk", i, sa, s0, a0, b0, 0, Y.walk, false) end
						if sb - s1 > 0.05 then bandPiece(cm, "Sidewalk", i, s1, sb, a0, b0, 0, Y.walk, false) end
						local r0, r1 = math.max(sa, s0), math.min(sb, s1)
						local split = side * (WC.HALF + KERB_RUN)
						bandPiece(cm, "KerbRamp", i, r0, r1, kerb, split, Y.road, Y.walk, true)
						bandPiece(cm, "RampBack", i, r0, r1, math.min(split, back), math.max(split, back), 0, Y.walk, false)
					end
				end
			end
			-- the zebra, kerb to kerb, and the centre line's dashes across it moved aside
			-- (0.1 past each kerb: on a bend the kerbs' points stand a little under 16 apart, and the 4-stud
			-- stripe rule would then paint only three)
			local pk, hk = (WC.offset(sc, -WC.HALF - 0.1)), (WC.offset(sc, WC.HALF + 0.1))
			WB.crosswalk(cm, V3(pk), V3(hk), PK.CROSSING_W - 0.6, Y.road)
			if paint then
				for _, d in paint:GetChildren() do
					if d:IsA("BasePart") and d.Name == "CenterDash" then
						local s = WC.closest(d.Position.X, d.Position.Z)
						if s > s0 - 4 and s < s1 + 4 then moved += setAside(d) end
					end
				end
			end
			table.insert(lines, string.format("%s at s %.1f", k.name, sc))
		end
	end
	return m, string.format("%s; %d street pieces moved aside, %d built", table.concat(lines, ", "), moved, built)
end

----------------------------------------------------------------------------------------------------
-- The playground: poured rubber in the loop's south-east corner (its outer corner round with the loop's
-- inner edge), a concrete edge on its lawn sides, Maplewood Park's tower and slide, swing set and riders
----------------------------------------------------------------------------------------------------
local function playground()
	local m = section("Playground")
	local Pl = PK.PLAY
	local cx, cz = Pl.x1 - Pl.r, Pl.z1 - Pl.r -- the round corner's centre
	WB.rect(m, "Rubber", Pl.x0, Pl.z0, cx, Pl.z1, 0, Y.rubber, LOOK.rubber)
	WB.rect(m, "Rubber", cx, Pl.z0, Pl.x1, cz, 0, Y.rubber, LOOK.rubber)
	WB.disc(m, "Rubber", V(cx, 0, cz), Pl.r, 0, Y.rubber - 0.004, LOOK.rubber)
	-- a flush concrete edge where it meets the lawns (west and north), so the mowing stops on a clean line
	WB.rect(m, "Edge", Pl.x0, Pl.z0, Pl.x0 + 0.35, Pl.z1, 0, Y.rubber + 0.012, LOOK.rubberEdge)
	WB.rect(m, "Edge", Pl.x0, Pl.z0, Pl.x1, Pl.z0 + 0.35, 0, Y.rubber + 0.012, LOOK.rubberEdge)
	local turns = { PlayStructure = -90, SwingSet = 0, SpringRider = 60 }
	local k = 0
	for _, it in PK.PLAY_ITEMS do
		k += 1
		local turn = turns[it[1]] or 0
		if it[1] == "SpringRider" and k % 2 == 0 then turn = -30 end
		Scene.place(m, it[1], CFrame.new(it[2], Y.rubber, it[3]) * CFrame.Angles(0, math.rad(turn), 0))
	end
	return m, string.format("rubber %.0f x %.0f; %d pieces", Pl.x1 - Pl.x0, Pl.z1 - Pl.z0, #PK.PLAY_ITEMS)
end

----------------------------------------------------------------------------------------------------
-- The dog run: a 4-high black railing (Maplewood's park fence, pickets 0.6 apart), its double gate on the
-- loop's side at the gate pad, closed (the dogs stop at the gate; nobody goes in)
----------------------------------------------------------------------------------------------------
local function dogRun()
	local m = section("DogRun")
	local D = PK.DOGRUN
	local H = 4
	local function run(a, b)
		local d = b - a
		local len = d.Magnitude
		local f = CFrame.lookAt(a, b)
		local r = WB.model(m, "Railing")
		for _, y in { 0.6, H - 0.55 } do
			Build.box(r, "Rail", f, V(-0.08, Y.lawn + y, 0), V(0.08, Y.lawn + y + 0.16, -len), LOOK.rail)
		end
		local n = math.max(1, math.floor(len / 0.6))
		for i = 1, n - 1 do
			local z = -len * i / n
			Build.box(r, "Picket", f, V(-0.05, Y.lawn + 0.25, z - 0.05), V(0.05, Y.lawn + H - 0.3, z + 0.05), LOOK.rail)
		end
		for _, z in { 0, -len } do
			Build.box(r, "Post", f, V(-0.17, 0, z - 0.17), V(0.17, Y.lawn + H, z + 0.17), LOOK.rail)
		end
	end
	local g0, g1 = D.gate - 3, D.gate + 3
	run(V(D.x0, 0, D.z0), V(D.x1, 0, D.z0))
	run(V(D.x1, 0, D.z0), V(D.x1, 0, g0))
	run(V(D.x1, 0, g1), V(D.x1, 0, D.z1))
	run(V(D.x1, 0, D.z1), V(D.x0, 0, D.z1))
	run(V(D.x0, 0, D.z1), V(D.x0, 0, D.z0))
	-- the double gate: two leaves in a frame, closed, solid
	local gate = WB.model(m, "Gate")
	for _, z in { g0, D.gate } do
		local f = CFrame.lookAt(V(D.x1, 0, z), V(D.x1, 0, z + 3))
		Build.box(gate, "Frame", f, V(-0.08, Y.lawn + 0.3, -0.1), V(0.08, Y.lawn + H - 0.4, -0.25), LOOK.rail)
		Build.box(gate, "Frame", f, V(-0.08, Y.lawn + 0.3, -2.75), V(0.08, Y.lawn + H - 0.4, -2.9), LOOK.rail)
		for _, y in { 0.3, H - 0.55 } do
			Build.box(gate, "Rail", f, V(-0.08, Y.lawn + y, -0.1), V(0.08, Y.lawn + y + 0.16, -2.9), LOOK.rail)
		end
		for i = 1, 4 do
			local zz = -0.1 - 2.8 * i / 5
			Build.box(gate, "Picket", f, V(-0.05, Y.lawn + 0.3, zz - 0.05), V(0.05, Y.lawn + H - 0.4, zz + 0.05), LOOK.rail)
		end
	end
	Build.box(gate, "Latch", CFrame.new(D.x1, 0, D.gate), V(0.1, Y.lawn + 2.0, -0.12), V(0.3, Y.lawn + 2.4, 0.12), LOOK.rail)
	m:SetAttribute("Gate", D.gate)
	return m, string.format("railing %.0f x %.0f, the gate at z %d", D.x1 - D.x0, D.z1 - D.z0, D.gate)
end

----------------------------------------------------------------------------------------------------
-- Furniture: benches, lamps (one light each, no shadows), bins, the dog bag station, picnic tables, the sign
----------------------------------------------------------------------------------------------------
local function parkSign(parent)
	local s = Build.model(parent, "ParkSign")
	local S = PK.SIGN
	local f = CFrame.new(S.x, Y.fore, S.z) -- faces +Z, Market Street
	local style = {
		text = "WILLOW CRESCENT PARK",
		board = rgb(34, 64, 50),
		frame = rgb(236, 230, 214),
		ink = rgb(242, 234, 210),
		font = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold),
	}
	local sign = Storefront.sign(s, f, 0, 1.9, S.w, 3.2, style)
	local board = sign:FindFirstChild("Board")
	local back = board and board:FindFirstChildOfClass("SurfaceGui")
	if back then
		local front = back:Clone()
		front.Face = Enum.NormalId.Front
		front.Parent = board
	end
	-- the piers as drawn, 1.5 wide with the board's ends let into them, so 4.8 stays clear each side of the
	-- forecourt for the way in round the sign
	local px = S.w / 2 + 0.25
	for _, x in { -px, px } do
		Build.box(s, "Pier", f, V(x - 0.75, 0, -0.55), V(x + 0.75, 5.9, 0.85), LOOK.stone)
		Build.box(s, "Cap", f, V(x - 0.95, 5.9, -0.75), V(x + 0.95, 6.3, 1.05), LOOK.stone)
		Build.part(s, "Ball", V(0.9, 0.9, 0.9), f * CFrame.new(x, 6.7, 0.15), { color = LOOK.stone.color, finish = LOOK.stone.finish, shape = Enum.PartType.Ball })
	end
	Build.box(s, "Rail", f, V(-S.w / 2 - 0.3, 1.2, -0.05), V(S.w / 2 + 0.3, 1.6, 0.6), { color = style.frame })
	return s
end

local function furniture()
	local m = section("Furniture")
	table.clear(P.missing)
	local benches = WB.model(m, "Benches")
	for _, b in PK.BENCHES do
		local y = surface(b[1], b[2])
		WB.bench(benches, V(b[1], y, b[2]), V(b[3], y, b[4]))
	end
	local lamps = WB.model(m, "Lamps")
	for _, q in PK.LAMPS do WB.lamp(lamps, V(q[1], surface(q[1], q[2]), q[2]), 0.75) end
	local bins = WB.model(m, "Bins")
	for i, q in PK.BINS do
		-- each faces the walk it stands beside: the nearest bench's facing, else south
		local face = V(0, 0, 1)
		local best = math.huge
		for _, b in PK.BENCHES do
			local d = (V(b[1], 0, b[2]) - V(q[1], 0, q[2])).Magnitude
			if d < best then best, face = d, V(b[3] - b[1], 0, b[4] - b[2]).Unit end
		end
		local bin = prop(bins, "ParkLitterBin", V(q[1], surface(q[1], q[2]), q[2]), face, 3.2, true)
		if bin then bin.Name = "LitterBin" .. i end
	end
	-- the dogs' bag station beside the gate's bin, on the gate pad
	local Q = PK.GATEPAD
	prop(m, "ParkDogBagStation", V(Q.x1 - 0.9, Y.pave, Q.z1 - 2.6), V(1, 0, 0), 4.6, true)
	local picnic = WB.model(m, "PicnicTables")
	for i, q in ipairs(PK.PICNIC) do
		local t = prop(picnic, "ParkPicnicTable", V(q[1], Y.lawn, q[2]), V(0, 0, if i == 1 then 1 else -1), 2.9, true)
		if t then t.Name = "PicnicTable" .. i end
	end
	parkSign(m)
	local missing = {}
	for k, n in P.missing do table.insert(missing, k .. " x" .. n) end
	return m, string.format("%d benches, %d lamps, %d bins, %d picnic tables, the sign%s", #PK.BENCHES, #PK.LAMPS, #PK.BINS, #PK.PICNIC,
		#missing > 0 and ("; NOT IN THE LIBRARY: " .. table.concat(missing, ", ")) or "")
end

----------------------------------------------------------------------------------------------------
-- Planting: the trees (street trees near the walks, the oaks full size) and Maplewood's beds (raised mulch,
-- a warm sandstone edge, packed like a cottage border: tall at the back, low at the front). opts.light: the
-- lighter version (the oaks as maples in the same places, the beds with half the clumps, each 1.4 bigger).
----------------------------------------------------------------------------------------------------
local ROWS = { -- Maplewood's (src/kit/Scene.luau): kinds, depth from the back, spacing
	{ kinds = { "Foxglove", "Cosmos", "Foxglove", "Cosmos", "Asters" }, depth = 0.8, spacing = 1.25 },
	{ kinds = { "Cosmos", "Geraniums", "Daisies", "Asters" }, depth = 2.2, spacing = 1.5 },
	{ kinds = { "Daisies", "Petunias", "Asters", "Geraniums", "Petunias" }, depth = 3.8, spacing = 1.6 },
	{ kinds = { "Petunias", "Alyssum", "Daisies", "Alyssum" }, depth = 4.9, spacing = 1.5 },
	{ kinds = { "Alyssum", "Petunias", "Alyssum" }, depth = 5.95, spacing = 1.4 },
}

-- A rectangular bed: x0..x1, z0..z1, its front (the low flowers) on `front` ("x0", "x1")
local function rectBed(parent, b, front, light, seed)
	local m = WB.model(parent, "Bed")
	local e = 0.55
	WB.rect(m, "Mulch", b.x0 + e, b.z0 + e, b.x1 - e, b.z1 - e, 0, Y.mulch, LOOK.mulch)
	WB.rect(m, "Edging", b.x0, b.z0, b.x1, b.z0 + e, 0, Y.edge, LOOK.sandstone)
	WB.rect(m, "Edging", b.x0, b.z1 - e, b.x1, b.z1, 0, Y.edge, LOOK.sandstone)
	WB.rect(m, "Edging", b.x0, b.z0 + e, b.x0 + e, b.z1 - e, 0, Y.edge, LOOK.sandstone)
	WB.rect(m, "Edging", b.x1 - e, b.z0 + e, b.x1, b.z1 - e, 0, Y.edge, LOOK.sandstone)
	WB.noGrass(m, b.x0 - 0.3, b.z0 - 0.3, b.x1 + 0.3, b.z1 + 0.3)
	local rng = Random.new(seed)
	local backX = if front == "x0" then b.x1 - e else b.x0 + e -- the tall flowers' side, away from the walk
	local dir = if front == "x0" then -1 else 1
	local zA, zB = b.z0 + e, b.z1 - e
	local n = 0
	for ri, row in ROWS do
		local x = backX + dir * row.depth
		if (x - (b.x0 + e)) * (x - (b.x1 - e)) < 0 and math.abs(x - (if front == "x0" then b.x0 + e else b.x1 - e)) > 0.35 then
			local spacing = if light then row.spacing * 1.414 else row.spacing
			local cnt = math.max(2, math.floor((zB - zA - 0.6) / spacing))
			for k = 0, cnt - 1 do
				local z = zA + 0.5 + (k + 0.5) * (zB - zA - 1) / cnt + rng:NextNumber(-0.25, 0.25)
				local kind = row.kinds[(k + ri + seed) % #row.kinds + 1]
				local s = rng:NextNumber(0.85, 1.15) * (if light then 1.4 else 1)
				farTag(Scene.place(m, kind, CFrame.new(x + rng:NextNumber(-0.3, 0.3), Y.mulch, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), s))
				n += 1
			end
		end
	end
	return m, n
end

-- The round bed at the north garden: rings, tall in the middle
local function roundBed(parent, b, light, seed)
	local m = WB.model(parent, "Bed")
	local e = 0.55
	WB.disc(m, "Mulch", V(b.x, 0, b.z), b.r - e, 0, Y.mulch, LOOK.mulch)
	WB.noGrass(m, b.x - b.r - 0.3, b.z - b.r - 0.3, b.x + b.r + 0.3, b.z + b.r + 0.3)
	local segs = 20
	for i = 0, segs - 1 do
		local a0, a1 = i / segs * math.pi * 2, (i + 1) / segs * math.pi * 2
		local r = b.r - e / 2
		local p0 = V(b.x + r * math.cos(a0), 0, b.z + r * math.sin(a0))
		local p1 = V(b.x + r * math.cos(a1), 0, b.z + r * math.sin(a1))
		local d = p1 - p0
		WB.strip(m, "Edging", p0 - d.Unit * 0.2, p1 + d.Unit * 0.2, e, 0, Y.edge, LOOK.sandstone)
	end
	local rng = Random.new(seed)
	local rings = {
		{ r = 0.0, n = 1, kinds = { "Foxglove" } },
		{ r = 1.2, n = 5, kinds = { "Cosmos", "Foxglove", "Cosmos", "Asters", "Cosmos" } },
		{ r = 2.3, n = 9, kinds = { "Geraniums", "Daisies", "Asters", "Petunias" } },
		{ r = 3.0, n = 13, kinds = { "Petunias", "Alyssum", "Daisies", "Alyssum" } },
	}
	local n = 0
	for ri, ring in rings do
		local cnt = if light then math.max(1, math.floor(ring.n / 2 + 0.5)) else ring.n
		for k = 0, cnt - 1 do
			local a = (k + 0.5 * ri) / cnt * math.pi * 2
			local x, z = b.x + ring.r * math.cos(a), b.z + ring.r * math.sin(a)
			local kind = ring.kinds[(k + ri) % #ring.kinds + 1]
			local s = rng:NextNumber(0.9, 1.15) * (if light then 1.4 else 1)
			farTag(Scene.place(m, kind, CFrame.new(x, Y.mulch, z) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), s))
			n += 1
		end
	end
	return m, n
end

local KIND = { Maple = "StoreMaple", Oak = "StoreOak", Pine = "StorePine" }
local function planting(opts)
	local light = opts and opts.light == true
	local m = section("Planting")
	m:SetAttribute("Version", if light then "lighter" else "as drawn")
	local trees = WB.model(m, "Trees")
	local counts = {}
	for i, t in PK.TREES do
		local kind = t[1]
		if light and kind == "Oak" then kind = "Maple" end
		local name = KIND[kind]
		if kind == "Pine" and i % 2 == 0 then name = "StorePine2" end
		local scale = if kind == "Oak" then 0.85 elseif kind == "Pine" then 0.8 else 0.95
		-- the oaks keep their size (big shade); the rest are street trees, a quarter smaller (Julie, 2026-12-26)
		local asGiven = (t.big and kind == "Oak") or nil
		if t.corner then
			WB.disc(trees, "MulchRing", V(t[2], 0, t[3]), 2.6, 0, Y.lawn + 0.05, LOOK.mulch)
			WB.noGrass(trees, t[2] - 2.8, t[3] - 2.8, t[2] + 2.8, t[3] + 2.8)
		end
		WB.tree(trees, name, t[2], t[3], scale, 4300 + i, Y.lawn, asGiven)
		counts[kind] = (counts[kind] or 0) + 1
	end
	local beds = WB.model(m, "Beds")
	local plants = 0
	for i, b in PK.BEDS do
		local _, n
		if b.kind == "rect" then
			-- the gate beds: their front (low flowers) on the walk's edge
			local front = if b.x1 <= PK.AXIS then "x1" else "x0"
			_, n = rectBed(beds, b, front, light, 4400 + i)
		else
			_, n = roundBed(beds, b, light, 4400 + i)
		end
		plants += n
	end
	local parts = {}
	for k, n in counts do table.insert(parts, n .. " " .. k) end
	table.sort(parts)
	return m, string.format("%s: trees %s; %d beds, %d clumps", if light then "lighter" else "as drawn", table.concat(parts, ", "), #PK.BEDS, plants)
end

----------------------------------------------------------------------------------------------------
-- Build, report, remove
----------------------------------------------------------------------------------------------------
local SECTIONS = {
	{ "Ground", ground }, { "Walks", walks }, { "Crossings", crossings }, { "Playground", playground },
	{ "DogRun", dogRun }, { "Furniture", furniture }, { "Planting", planting },
}

function P.build(which, opts)
	assert(game.PlaceId == 120349618372230, "WillowCrescentPark: Grind Line Test only")
	which = which or "All"
	if which == "All" then root(true) end
	local out = {}
	for _, s in SECTIONS do
		if which == "All" or which == s[1] then
			local m, note = s[2](opts)
			table.insert(out, string.format("%s: %s (%d parts)", s[1], note or "", WB.finish(m)))
		end
	end
	local r = root(false)
	if which == "All" or which == "Planting" then r:SetAttribute("Version", if opts and opts.light then "lighter" else "as drawn") end
	local line = "[WillowCrescentPark] " .. table.concat(out, " | ")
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
-- Read-only, before building: the greybox slab, the crescent's pieces at each crossing, its paint there, the library
function P.survey()
	local out = {}
	local g = workspace:FindFirstChild("WestbridgeGreybox")
	local site = g and g:FindFirstChild("Sites") and g.Sites:FindFirstChild("30 Corner shop")
	table.insert(out, "greybox slab: " .. (if site and site:FindFirstChild("Neighbourhood park") then "found" else "not found"))
	local cres = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("Streets")
	cres = cres and cres:FindFirstChild("WillowCrescent")
	if not cres then
		table.insert(out, "Streets.WillowCrescent NOT FOUND")
	else
		local paint = cres:FindFirstChild("Paint")
		local kinds = {}
		for _, d in (if paint then paint:GetChildren() else {}) do kinds[d.Name] = (kinds[d.Name] or 0) + 1 end
		local kl = {}
		for n, c in kinds do table.insert(kl, n .. " " .. c) end
		table.sort(kl)
		table.insert(out, "paint: " .. table.concat(kl, ", "))
		for _, k in PK.LINKS do
			if k.from == "inner" then
				local sc = WPP.crossingS(k)
				local s0, s1 = sc - PK.CROSSING_W / 2, sc + PK.CROSSING_W / 2
				local found, lost = 0, 0
				for _, band in { { "ParkSide", -1 }, { "HomesSide", 1 } } do
					local bm = cres:FindFirstChild("Sidewalks") and cres.Sidewalks:FindFirstChild(band[1])
					local kerb, back = band[2] * WC.HALF, band[2] * WC.EDGE
					for i = 1, #WC.ST - 1 do
						if WC.ST[i] < s1 and WC.ST[i + 1] > s0 then
							local gp = WC.piece(i, math.min(kerb, back), math.max(kerb, back))
							local hit = false
							for _, p in (if bm then bm:GetChildren() else {}) do
								if p:IsA("BasePart") and p.Name == "Sidewalk" and math.abs(p.Position.X - gp.c[1]) < 0.06 and math.abs(p.Position.Z - gp.c[2]) < 0.06 then hit = true end
							end
							if hit then found += 1 else lost += 1 end
							if WC.cutAt(i) then lost += 100 end
						end
					end
				end
				local near = {}
				for _, d in (if paint then paint:GetChildren() else {}) do
					if d:IsA("BasePart") then
						local s = WC.closest(d.Position.X, d.Position.Z)
						if s > s0 - 4 and s < s1 + 4 then near[d.Name] = (near[d.Name] or 0) + 1 end
					end
				end
				local nl = {}
				for n, c in near do table.insert(nl, n .. " " .. c) end
				table.insert(out, string.format("%s (s %.1f): %d pieces found, %d missing; paint there: %s", k.name, sc, found, lost, if #nl > 0 then table.concat(nl, ", ") else "none"))
			end
		end
	end
	table.insert(out, "library: " .. library({ "StoreMaple", "StoreOak", "StorePine", "StorePine2", "PlayStructure", "SwingSet", "SpringRider", "Bench", "StreetLamp",
		"Foxglove", "Cosmos", "Daisies", "Geraniums", "Asters", "Petunias", "Alyssum", "ParkPicnicTable", "ParkLitterBin", "ParkDogBagStation" }))
	local line = "[WillowCrescentPark survey] " .. table.concat(out, " | ")
	print(line)
	return line
end

-- Read-only: what's in the model, and the lights (Gameplay's and the lighting rule: at most 16, none casting shadows)
function P.report()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(P.NAME)
	if not r then return "[WillowCrescentPark] not built" end
	local parts, meshes, lights, shadows = 0, 0, 0, 0
	for _, d in r:GetDescendants() do
		if d:IsA("BasePart") then parts += 1 end
		if d:IsA("MeshPart") then meshes += 1 end
		if d:IsA("Light") then
			lights += 1
			if d.Shadows then shadows += 1 end
		end
	end
	local secs = {}
	for _, c in r:GetChildren() do table.insert(secs, c.Name .. " " .. WB.countParts(c)) end
	local line = string.format("[WillowCrescentPark] %s; %d parts (%d meshes); %d lights, %d casting shadows; version %s", table.concat(secs, ", "), parts, meshes, lights, shadows, tostring(r:GetAttribute("Version")))
	print(line)
	return line
end

-- Tags the flowers of the park that stands (built before the tag), nothing else: the mesh of each clump in the
-- beds, by its kind (Gameplay, 2026-12-28), never the mulch, edging or NoGrass. Running it again changes nothing.
local FLOWER_KINDS = { Foxglove = true, Cosmos = true, Asters = true, Geraniums = true, Daisies = true, Petunias = true, Alyssum = true }
function P.tagFlowers()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(P.NAME)
	local beds = r and r:FindFirstChild("Planting") and r.Planting:FindFirstChild("Beds")
	if not beds then return "[WillowCrescentPark] no beds standing" end
	local clumps, meshes = 0, 0
	for _, bed in beds:GetChildren() do
		for _, c in bed:GetChildren() do
			if c:IsA("Model") and FLOWER_KINDS[c.Name] then
				clumps += 1
				meshes += farTag(c)
			end
		end
	end
	local line = string.format("[WillowCrescentPark] %s on %d meshes in %d clumps", P.FAR_TAG, meshes, clumps)
	print(line)
	return line
end

-- Takes the park out by its name and puts back everything it moved aside, where it came from
function P.remove()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(P.NAME)
	if r then r:Destroy() end
	local back, lost = restore(nil)
	local line = string.format("[WillowCrescentPark] removed%s; %d pieces put back%s", r and "" or " (it wasn't built)", back, lost > 0 and string.format(", %d with no place to go (kept in GreyboxReplaced.%s)", lost, P.KEY) or "")
	print(line)
	return line
end

return P
