--!nocheck
-- Bridge Square, downtown Westbridge's square (site 15), east of the boulevard and south of Market Street, built to
-- the agreed plan: docs/world/OUTDOOR_SPACES_AND_CORNER_SHOP.md section 3 and docs/world/westbridge/45-bridge-square.svg.
-- Every number comes from BridgeSquarePlan.luau, the module the plan tool (tools/westbridge-plan/bridge-square.luau)
-- checks. Grind Line Test ONLY. Lives in ServerStorage.WestbridgeKit and runs inside the kit clone (README.md).
--
-- Julie's go-ahead (2026-12-28): Maplewood Park's two-tier fountain 1.6 times in a bigger basin; the name Bridge
-- Square; the litter bins and the outdoor café sets made with Studio's generator (NEW_ASSETS; the bins are the
-- park's). Gameplay (2026-12-28): the cloth reaches a 4.4-wide table with 4 clear on two sides; the chairs are
-- separate models, not joined to the table (only the top is wiped); the jobs find the pieces by name: Table1 to
-- Table8 (each holding its Table and Chair1 to Chair4), Bench1 to Bench4 (the sitting area's), Planter1 to Planter6.
-- The notice board and the flower bucket stand wait (left out). The café's space on the south walk stays empty.
--
-- Everything is in one model, Workspace.Westbridge.BridgeSquare, so it comes out by that name:
--   require(kit.BridgeSquare).survey()        -- read-only: what stands at each crossing's landing and corner
--   require(kit.BridgeSquare).build("All")    -- or one section: Paving, Fountain, Seating, Planters, Trees,
--                                             --   Furniture, Crossings
--   require(kit.BridgeSquare).report()        -- read-only
--   require(kit.BridgeSquare).remove()        -- takes it out and puts back what it moved aside
-- What it moves (never deletes) goes to ServerStorage.GreyboxReplaced.BridgeSquare, each piece with its old place
-- (BSQ_From): the greybox's paving, fountain, monument and tables, and the sidewalk pieces where the crossings'
-- kerb ramps are let in (built again round the ramps, in this model). No lighting, shadows, uploads or JobType.

local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local WB = require(script.Parent.WB)
local BSP = require(script.Parent.BridgeSquarePlan)

local V = Vector3.new
local rgb = WB.rgb
local L = WB.Look
local SQ = BSP.SQ

local B = {}
B.NAME = "BridgeSquare"
B.KEY = "BridgeSquare"
-- Every flower's mesh gets this tag: the game fades it on each player's screen when it's far off, with the
-- open ground's distances (FarPlantController, Gameplay). A clump draws about 7,950 triangles (read at the
-- park, 2026-12-28): the six planters as first drawn held about 212, some 1.7 million triangles.
B.FAR_TAG = "FarPlantOpen"
local function farTag(model)
	if model then
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then d:AddTag(B.FAR_TAG) end
		end
	end
	return model
end

local Y = 0.8 -- the square's top: level with every Westbridge sidewalk
local ROAD = 0.2
local RUN = 4.2 -- a kerb ramp: 0.6 up over 4.2, the rest of the sidewalk level behind it

local LOOK = {
	pavers = { color = rgb(216, 205, 180), finish = { material = Enum.Material.Pavement } }, -- the Enterprise Center's
	band = { color = rgb(206, 182, 142), finish = { material = Enum.Material.Sandstone } }, -- sandstone
	ringBand = { color = rgb(176, 164, 142), finish = { material = Enum.Material.Pavement } },
	basin = { color = rgb(206, 182, 142), finish = { material = Enum.Material.Sandstone } },
	basinFloor = { color = rgb(118, 116, 110), finish = { material = Enum.Material.Slate } },
	water = { color = rgb(74, 116, 122), finish = { material = Enum.Material.Glass }, transparency = 0.3, reflectance = 0.12, collide = false, shadow = false },
	planter = { color = rgb(244, 236, 214), finish = { material = Enum.Material.SmoothPlastic } }, -- flat painted cream
	planterStone = { color = rgb(198, 175, 137), finish = { material = Enum.Material.Sandstone } }, -- the coping's sandstone, a shade deeper so the cap reads
	soil = { color = rgb(84, 60, 42), finish = { material = Enum.Material.Ground } },
	grate = { color = rgb(40, 42, 44), finish = { material = Enum.Material.SmoothPlastic } },
	steel = { color = rgb(202, 201, 199), finish = { material = Enum.Material.SmoothPlastic }, reflectance = 0.05 }, -- (Metal reads brass on phones)
	postBlack = { color = rgb(46, 43, 40), finish = { material = Enum.Material.SmoothPlastic }, reflectance = 0.03 }, -- painted black, leaned warm
	walk = L.walk,
	paint = L.paint,
}

-- New pieces (Julie's yes, section 4 question 1), made with Studio's generator into ServerStorage.GrindLineAssets
-- (the 4th: the generator's triangle limit. The park's pieces had none and read 7,000 to 30,000 each; 8 tables
-- and 32 chairs at that weight would be most of the square's triangles)
B.NEW_ASSETS = {
	{ "CafeTable", 2.6, "a realistic outdoor cafe bistro table: a round light marble top about 2.4 across on a dark cast iron pedestal base", 1500 },
	{ "CafeChair", 3.1, "a realistic outdoor cafe bistro chair: dark green painted metal frame, a woven rattan seat and back, four legs", 1200 },
	{ "ParkLitterBin", 3.2, "(the park's)" },
}

----------------------------------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------------------------------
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
	inst:SetAttribute("BSQ_From", fullPath(inst.Parent))
	WB.setAside(inst, B.KEY)
	return 1
end
local function restore(only)
	local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
	local g = keep and keep:FindFirstChild(B.KEY)
	local back, lost = 0, 0
	if g then
		for _, c in g:GetChildren() do
			local to = c:GetAttribute("BSQ_From")
			if to and (not only or only(c)) then
				local parent = byPath(to)
				if parent then
					c:SetAttribute("BSQ_From", nil)
					c:SetAttribute("BSQ_Kind", nil)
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

local function root(fresh)
	local wb = workspace:FindFirstChild("Westbridge")
	if not wb then
		wb = Instance.new("Model")
		wb.Name = "Westbridge"
		wb.Parent = workspace
	end
	local r = wb:FindFirstChild(B.NAME)
	if r and fresh then
		r:Destroy()
		r = nil
	end
	if not r then r = WB.model(wb, B.NAME, { Area = "Bridge Square", Plan = "docs/world/westbridge/45-bridge-square.svg" }) end
	return r
end
local function section(name)
	local r = root(false)
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(r, name)
end

B.missing = {}
B.TURN = {}
local TURN = B.TURN
local function prop(parent, kind, at, facing, height, solid)
	local lib = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
	local src = lib and lib:FindFirstChild(kind)
	if not src then
		B.missing[kind] = (B.missing[kind] or 0) + 1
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

local function ring(parent, name, cx, cz, r0, r1, y0, y1, n, look)
	local m = WB.model(parent, name)
	local rm = (r0 + r1) / 2
	local len = 2 * math.pi * r1 / n + 0.05
	for i = 0, n - 1 do
		local a = (i + 0.5) / n * math.pi * 2
		local c = V(cx + rm * math.cos(a), (y0 + y1) / 2, cz + rm * math.sin(a))
		Build.part(m, name, V(r1 - r0, y1 - y0, len), CFrame.lookAt(c, c + V(-math.sin(a), 0, math.cos(a))) * CFrame.Angles(0, 0, 0), look)
	end
	return m
end

-- What stands in a box (x0..x1, z0..z1, y0..y1): BaseParts whose bounding box overlaps, outside this model
local function partsIn(x0, z0, x1, z1, y0, y1)
	local params = OverlapParams.new()
	local mine = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild(B.NAME)
	if mine then
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { mine }
	end
	local size = V(x1 - x0, y1 - y0, z1 - z0)
	return workspace:GetPartBoundsInBox(CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), size, params)
end

----------------------------------------------------------------------------------------------------
-- The paving: warm pavers to the sidewalks' backs, a sandstone band round the edge (the greybox's paving,
-- fountain, monument and tables moved aside)
----------------------------------------------------------------------------------------------------
local function greyboxSite()
	local g = workspace:FindFirstChild("WestbridgeGreybox")
	local sites = g and g:FindFirstChild("Sites")
	return sites and sites:FindFirstChild("15 Bridge Square")
end

local function paving()
	local m = section("Paving")
	local site = greyboxSite()
	local aside = 0
	if site then
		for _, c in site:GetChildren() do aside += setAside(c) end -- the paving, the fountain, the monument, the tables
	end
	local k = SQ.KERB
	WB.rect(m, "Pavers", SQ.x0 + k, SQ.z0 + k, SQ.x1 - k, SQ.z1 - k, 0, Y, LOOK.pavers)
	WB.rect(m, "Band", SQ.x0, SQ.z0, SQ.x1, SQ.z0 + k, 0, Y, LOOK.band)
	WB.rect(m, "Band", SQ.x0, SQ.z1 - k, SQ.x1, SQ.z1, 0, Y, LOOK.band)
	WB.rect(m, "Band", SQ.x0, SQ.z0 + k, SQ.x0 + k, SQ.z1 - k, 0, Y, LOOK.band)
	WB.rect(m, "Band", SQ.x1 - k, SQ.z0 + k, SQ.x1, SQ.z1 - k, 0, Y, LOOK.band)
	WB.noGrass(m, SQ.x0, SQ.z0, SQ.x1, SQ.z1)
	return m, string.format("%d x %d; greybox pieces moved aside: %d", SQ.x1 - SQ.x0, SQ.z1 - SQ.z0, aside)
end

----------------------------------------------------------------------------------------------------
-- The fountain: a round sandstone basin (wall, coping, a dark floor, still water), Maplewood Park's two-tier
-- fountain 1.6 times at its centre with its spill and mist, the clear ring round it edged with a darker band
----------------------------------------------------------------------------------------------------
local function fountain()
	local m = section("Fountain")
	local F = SQ.FOUNTAIN
	local S = 1.6
	local cx, cz = F.x, F.z
	WB.disc(m, "BasinFloor", V(cx, 0, cz), F.r - 0.6, Y, Y + 0.4, LOOK.basinFloor)
	ring(m, "BasinWall", cx, cz, F.r - 1.3, F.r - 0.3, Y, Y + 1.9, 40, LOOK.basin)
	ring(m, "Coping", cx, cz, F.r - 1.6, F.r, Y + 1.9, Y + 2.35, 40, LOOK.basin)
	WB.disc(m, "Water", V(cx, 0, cz), F.r - 1.2, Y + 1.25, Y + 1.35, LOOK.water)
	local piece = Scene.place(m, "ParkFountain", CFrame.new(cx, Y + 0.4, cz), S)
	if piece then
		local _, size = piece:GetBoundingBox()
		local spout = Build.part(m, "Spout", V(0.6, 0.6, 0.6), CFrame.new(cx, Y + 0.4 + size.Y - 1.1 * S, cz), { transparency = 1, collide = false, shadow = false })
		spout.CanQuery = false
		local drops = Instance.new("ParticleEmitter")
		drops.Name = "Water"
		drops.Texture = "rbxasset://textures/particles/smoke_main.dds"
		drops.Color = ColorSequence.new(rgb(226, 238, 242))
		drops.LightEmission = 0.15
		drops.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(0.7, 0.6), NumberSequenceKeypoint.new(1, 1) })
		drops.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25 * S), NumberSequenceKeypoint.new(1, 0.55 * S) })
		drops.Speed = NumberRange.new(3 * 1.25, 4.5 * 1.25)
		drops.SpreadAngle = Vector2.new(35, 35)
		drops.Acceleration = V(0, -26, 0)
		drops.Lifetime = NumberRange.new(0.8, 1.1)
		drops.Rate = 70
		drops.EmissionDirection = Enum.NormalId.Top
		drops.Parent = spout
		local mist = Build.part(m, "Mist", V(9 * S, 0.2, 9 * S), CFrame.new(cx, Y + 1.45, cz), { transparency = 1, collide = false, shadow = false })
		mist.CanQuery = false
		local spray = Instance.new("ParticleEmitter")
		spray.Name = "Mist"
		spray.Texture = "rbxasset://textures/particles/smoke_main.dds"
		spray.Color = ColorSequence.new(rgb(236, 244, 246))
		spray.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.82), NumberSequenceKeypoint.new(1, 1) })
		spray.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8 * S), NumberSequenceKeypoint.new(1, 1.8 * S) })
		spray.Speed = NumberRange.new(0.4, 1)
		spray.Lifetime = NumberRange.new(1, 1.6)
		spray.Rate = 10
		spray.EmissionDirection = Enum.NormalId.Top
		spray.Shape = Enum.ParticleEmitterShape.Cylinder
		spray.Parent = mist
	end
	-- (QA, 2026-12-28: a phone's auto-jump climbed the coping and the tiers to the sculpture's top.) If
	-- SQ.FOUNTAIN_GUARD is on, an invisible round wall over the basin, as wide as the coping and higher than the
	-- sculpture, so nobody climbs it; the camera and clicks go through it (CanQuery off).
	if SQ.FOUNTAIN_GUARD then
		local top = Y + 0.4 + (if piece then select(2, piece:GetBoundingBox()).Y else 17) + 3
		local guard = Build.part(m, "ClimbGuard", V(top - (Y + 1.9), 2 * F.r, 2 * F.r), CFrame.new(cx, (Y + 1.9 + top) / 2, cz) * CFrame.Angles(0, 0, math.rad(90)), { shape = Enum.PartType.Cylinder, transparency = 1, shadow = false })
		guard.CanQuery = false
		guard.CanTouch = false
	end
	-- the clear ring's outer edge: a darker band of pavers, flush
	local R = F.r + F.ring
	local n = 48
	local band = WB.model(m, "RingBand")
	for i = 0, n - 1 do
		local a0, a1 = i / n * math.pi * 2, (i + 1) / n * math.pi * 2
		local p0 = V(cx + (R - 0.4) * math.cos(a0), 0, cz + (R - 0.4) * math.sin(a0))
		local p1 = V(cx + (R - 0.4) * math.cos(a1), 0, cz + (R - 0.4) * math.sin(a1))
		local d = (p1 - p0).Unit
		WB.strip(band, "Band", p0 - d * 0.05, p1 + d * 0.05, 0.8, Y - 0.1, Y + 0.02, LOOK.ringBand)
	end
	return m, string.format("basin r %d, the fountain %s, the ring to r %d", F.r, piece and string.format("%.1f high", select(2, piece:GetBoundingBox()).Y) or "NOT IN THE LIBRARY", R)
end

----------------------------------------------------------------------------------------------------
-- The sitting area: eight café sets (Table1..Table8: the table, and four chairs as separate models) square to
-- the square's edges, four benches (Bench1..Bench4) facing them
----------------------------------------------------------------------------------------------------
local function seating()
	local m = section("Seating")
	table.clear(B.missing)
	local across = 0
	for i, t in SQ.TABLES do
		local set = WB.model(m, "Table" .. i)
		local at = V(t[1], Y, t[2])
		local tbl = prop(set, "CafeTable", at, V(0, 0, 1), 2.6, true)
		if tbl then tbl.Name = "Table" end
		local tr = 1.2
		if tbl then
			local _, s = tbl:GetBoundingBox()
			tr = math.max(s.X, s.Z) / 2
		end
		local probe = prop(set, "CafeChair", at, V(0, 0, 1), 3.1, true)
		local cd = 1.4
		if probe then
			local _, s = probe:GetBoundingBox()
			cd = math.max(s.X, s.Z)
			probe:Destroy()
		end
		local d = tr + cd / 2 - 0.3 -- the seat's front just under the table's edge
		local k = 0
		for _, dir in { V(0, 0, -1), V(1, 0, 0), V(0, 0, 1), V(-1, 0, 0) } do
			k += 1
			local c = prop(set, "CafeChair", at + dir * d, -dir, 3.1, true) -- facing the table
			if c then c.Name = "Chair" .. k end
		end
		across = math.max(across, 2 * (d + cd / 2))
	end
	local benches = WB.model(m, "Benches")
	for i, b in SQ.SIT_BENCHES do
		local bench = WB.bench(benches, V(b[1], Y, b[2]), V(b[1], Y, b[2] + 10)) -- facing south, to the tables
		if bench then bench.Name = "Bench" .. i end
	end
	local missing = {}
	for k2, n in B.missing do table.insert(missing, k2 .. " x" .. n) end
	return m, string.format("%d café sets (%.1f across, the plan's %.1f), %d benches%s", #SQ.TABLES, across, SQ.TABLE_SET, #SQ.SIT_BENCHES,
		#missing > 0 and ("; NOT IN THE LIBRARY: " .. table.concat(missing, ", ")) or "")
end

----------------------------------------------------------------------------------------------------
-- The planters (Planter1..Planter6): flat painted cream sides, a sandstone coping, soil and Maplewood's dense
-- planting, tall along the middle and low toward both long sides (each is reached from two sides or more)
----------------------------------------------------------------------------------------------------
-- Executive Development, 2026-12-28: a low evergreen hedge as the body (the town's boxwood), and the flowers
-- in groups at the ends, where people pass and sit: two at each end, 24 in all (about 190,000 triangles).
-- opts.body: "Boxwood" (as drawn tonight), another of the library's shrubs by name if the boxwood is as heavy
-- as a flower, or "row" for one row of clumps along the middle, the same 24.
local END_PAIRS = { { "Cosmos", "Geraniums" }, { "Daisies", "Petunias" }, { "Asters", "Geraniums" }, { "Geraniums", "Daisies" } }
local END = 1.9 -- each end's flowers take this much of the planter's length

-- How far a clump reaches from its pivot toward -x, +x, -z and +z between heights y0 and y1, by rays against it
-- alone (its collision shape, close to its leaves)
local function clumpReach(c, y0, y1)
	local p = c:GetPivot().Position
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { c }
	local xn, xp, zn, zp = 0, 0, 0, 0
	for y = y0, y1 + 1e-6, 0.05 do
		for t = -2.8, 2.8 + 1e-6, 0.1 do
			local a = workspace:Raycast(V(p.X - 4, y, p.Z + t), V(8, 0, 0), rp)
			local b = workspace:Raycast(V(p.X + 4, y, p.Z + t), V(-8, 0, 0), rp)
			local d = workspace:Raycast(V(p.X + t, y, p.Z - 4), V(0, 0, 8), rp)
			local e = workspace:Raycast(V(p.X + t, y, p.Z + 4), V(0, 0, -8), rp)
			if a then xn = math.max(xn, p.X - a.Position.X) end
			if b then xp = math.max(xp, b.Position.X - p.X) end
			if d then zn = math.max(zn, p.Z - d.Position.Z) end
			if e then zp = math.max(zp, e.Position.Z - p.Z) end
		end
	end
	return xn, xp, zn, zp
end

-- SQ.CLUMPS_INSIDE: moves clump c in just enough that, under the coping (soilTop to top), it stays inside the
-- side's outer face (`wall` past the inner face ix0..ix1, iz0..iz1) and, in the coping (top to top + copeH),
-- inside its edge (`wall` + `cope`), less the margin; so it follows the planter's own sizes if they change. A clump too wide even in the middle is made smaller just enough if `shrink`
-- (up to four tries, as its lowest leaves change with its size), else left in the middle. Returns how far it moved,
-- its size against before (1 = the same), and how far it is still out.
local function keepInside(c, ix0, iz0, ix1, iz1, soilTop, top, wall, cope, copeH)
	local opts = SQ.CLUMPS_INSIDE
	local m = opts.margin or 0.05
	local p0 = c:GetPivot().Position
	local scale0 = c:GetScale()
	local function fit()
		local axn, axp, azn, azp = clumpReach(c, soilTop, top)
		local bxn, bxp, bzn, bzp = clumpReach(c, top, top + copeH)
		local A, B = wall - m, wall + cope - m -- how far past the inner face each band may reach
		local p = c:GetPivot().Position
		local Lx = math.max(ix0 - A + axn, ix0 - B + bxn)
		local Ux = math.min(ix1 + A - axp, ix1 + B - bxp)
		local Lz = math.max(iz0 - A + azn, iz0 - B + bzn)
		local Uz = math.min(iz1 + A - azp, iz1 + B - bzp)
		local nx = if Lx <= Ux then math.clamp(p.X, Lx, Ux) else (Lx + Ux) / 2
		local nz = if Lz <= Uz then math.clamp(p.Z, Lz, Uz) else (Lz + Uz) / 2
		c:PivotTo(c:GetPivot() + V(nx - p.X, 0, nz - p.Z))
		-- still out (past the outer face or the edge itself, without the margin), and the size that would fit
		-- across: the least of room over width on each axis, in each band (1 or more: it fits)
		local out = math.max(0, (Lx - Ux) / 2 - m, (Lz - Uz) / 2 - m)
		local function room(w, inside, allow) return if w > 0 then (inside + 2 * allow) / w else math.huge end
		local f = math.min(room(axn + axp, ix1 - ix0, A), room(azn + azp, iz1 - iz0, A),
			room(bxn + bxp, ix1 - ix0, B), room(bzn + bzp, iz1 - iz0, B))
		return out, f
	end
	local out, f = fit()
	local tries = 0
	while opts.shrink and f < 1 and tries < 4 do
		tries += 1
		c:ScaleTo(c:GetScale() * f * 0.99)
		out, f = fit()
	end
	local p1 = c:GetPivot().Position
	return (V(p1.X, 0, p1.Z) - V(p0.X, 0, p0.Z)).Magnitude, c:GetScale() / scale0, out
end
local function planters(opts)
	local body = (opts and opts.body) or "Boxwood"
	local m = section("Planters")
	m:SetAttribute("Body", body)
	local TOP, WALL, COPE = Y + 1.7, 0.4, 0.2
	local soilTop = TOP - 0.3
	local plants, shrubs = 0, 0
	local moved, farthest, shrunk, stillOut = 0, 0, {}, 0
	for i, p in SQ.PLANTERS do
		local pm = WB.model(m, "Planter" .. i, { Where = p[1] })
		local x0, z0, x1, z1 = p[2], p[3], p[4], p[5]
		local sideLook = if SQ.PLANTER_SIDES == "cream" then LOOK.planter else LOOK.planterStone
		WB.rect(pm, "Side", x0, z0, x1, z0 + WALL, Y, TOP, sideLook)
		WB.rect(pm, "Side", x0, z1 - WALL, x1, z1, Y, TOP, sideLook)
		WB.rect(pm, "Side", x0, z0 + WALL, x0 + WALL, z1 - WALL, Y, TOP, sideLook)
		WB.rect(pm, "Side", x1 - WALL, z0 + WALL, x1, z1 - WALL, Y, TOP, sideLook)
		WB.rect(pm, "Soil", x0 + WALL, z0 + WALL, x1 - WALL, z1 - WALL, Y, soilTop, LOOK.soil)
		WB.rect(pm, "Coping", x0 - COPE, z0 - COPE, x1 + COPE, z0 + WALL, TOP, TOP + 0.25, LOOK.band)
		WB.rect(pm, "Coping", x0 - COPE, z1 - WALL, x1 + COPE, z1 + COPE, TOP, TOP + 0.25, LOOK.band)
		WB.rect(pm, "Coping", x0 - COPE, z0 + WALL, x0 + WALL, z1 - WALL, TOP, TOP + 0.25, LOOK.band)
		WB.rect(pm, "Coping", x1 - WALL, z0 + WALL, x1 + COPE, z1 - WALL, TOP, TOP + 0.25, LOOK.band)
		-- along the long side: a (along) and o (across, from the middle)
		local alongX = (x1 - x0) >= (z1 - z0)
		local a0, a1 = if alongX then x0 + WALL else z0 + WALL, if alongX then x1 - WALL else z1 - WALL
		local mid = if alongX then (z0 + z1) / 2 else (x0 + x1) / 2
		local half = (if alongX then (z1 - z0) else (x1 - x0)) / 2 - WALL
		local function at(a, o) return if alongX then V(a, soilTop, mid + o) else V(mid + o, soilTop, a) end
		local rng = Random.new(1500 + i)
		local function flower(kind, pos, scale)
			local c = Scene.place(pm, kind, CFrame.new(pos) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), scale * rng:NextNumber(0.9, 1.1))
			if c and SQ.CLUMPS_INSIDE then
				local d, s, o = keepInside(c, x0 + WALL, z0 + WALL, x1 - WALL, z1 - WALL, soilTop, TOP, WALL, COPE, 0.25)
				if d > 0.01 then moved += 1 end
				farthest = math.max(farthest, d)
				if s < 0.999 then table.insert(shrunk, string.format("Planter%d's %s to %.2f", i, kind, s)) end
				stillOut = math.max(stillOut, o)
			end
			farTag(c)
			plants += 1
		end
		if body == "row" then
			-- one row along the middle, 4 clumps a planter, spread evenly
			for k = 0, 3 do
				local a = a0 + (k + 0.5) * (a1 - a0) / 4 + rng:NextNumber(-0.2, 0.2)
				local pair = END_PAIRS[(i + k) % #END_PAIRS + 1]
				flower(pair[k % 2 + 1], at(a, rng:NextNumber(-0.2, 0.2)), 1.45)
			end
		else
			-- the hedge between the ends, one row along the middle
			local h0, h1 = a0 + END, a1 - END
			local n = math.max(1, math.floor((h1 - h0) / 2.0 + 0.5))
			for k = 0, n - 1 do
				local a = h0 + (k + 0.5) * (h1 - h0) / n
				Scene.place(pm, body, CFrame.new(at(a, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), rng:NextNumber(0.8, 0.9))
				shrubs += 1
			end
			-- the flowers: a pair across each end, the taller one toward the planter's middle
			local off = math.min(0.95, half - 0.75)
			for e, a in { a0 + END / 2, a1 - END / 2 } do
				local pair = END_PAIRS[(i + e) % #END_PAIRS + 1]
				flower(pair[1], at(a, -off), 1.3)
				flower(pair[2], at(a, off), 1.3)
			end
		end
	end
	local inside = if SQ.CLUMPS_INSIDE
		then string.format("; kept inside their sides: %d moved in, up to %.2f%s, %.2f out at most", moved, farthest,
			#shrunk > 0 and (", smaller: " .. table.concat(shrunk, ", ")) or "", stillOut)
		else "; as first placed"
	m:SetAttribute("Clumps", if SQ.CLUMPS_INSIDE then string.format("inside: %d moved, %d smaller", moved, #shrunk) else "as first placed")
	return m, string.format("%d planters, %s; %d clumps tagged %s%s", #SQ.PLANTERS, body == "row" and "one row of clumps" or (shrubs .. " " .. body), plants, B.FAR_TAG, inside)
end

----------------------------------------------------------------------------------------------------
-- The trees: maples in flush 4 x 4 grates (street trees, a quarter smaller)
----------------------------------------------------------------------------------------------------
-- How far up a part reaches from its middle, however it's turned
local function yHalf(p)
	local c, s = p.CFrame, p.Size
	return (math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z) / 2
end

-- A maple on a taller clear trunk (Executive Development, 2026-12-28; the way Maplewood's dogwoods at 16 Oak Lane
-- and 7 Birch Court were raised, Maplewood.raiseCrown): the crown `share` of its size (1: the same), every part but
-- the trunk and its collider lifted so the lowest leaf is `clear` above `floorY`, and the one trunk mesh stretched
-- up from its foot into the lifted crown as far as it reached into it before, so there's no join. The trunk's
-- foot and collider stay. Returns the lowest leaf's and the top's heights above floorY, or nil without a Trunk.
local function raiseCrown(m, share, floorY, clear)
	local trunk = m:FindFirstChild("Trunk")
	if not (trunk and trunk:IsA("BasePart")) then return nil end
	local collider = m:FindFirstChild("TrunkCollider")
	local function crown()
		local low, high = math.huge, -math.huge
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and p ~= trunk and p ~= collider then
				low = math.min(low, p.Position.Y - yHalf(p))
				high = math.max(high, p.Position.Y + yHalf(p))
			end
		end
		return low, high
	end
	local foot = trunk.Position.Y - yHalf(trunk)
	local reach = trunk.Position.Y + yHalf(trunk) - (crown()) -- how far the trunk reached up past the lowest leaf
	if share ~= 1 then
		local keepCF, keepSize = if collider then collider.CFrame else nil, if collider then collider.Size else nil
		m:ScaleTo(m:GetScale() * share)
		if collider then collider.CFrame, collider.Size = keepCF, keepSize end
	end
	local lift = V(0, floorY + clear - (crown()), 0)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p ~= trunk and p ~= collider then p.CFrame += lift end
	end
	-- the trunk's most upright axis takes the stretch (Scene.place only turns a tree about its upright)
	local top = floorY + clear + reach * share
	local c, s = trunk.CFrame, trunk.Size
	local axes = { math.abs(c.RightVector.Y), math.abs(c.UpVector.Y), math.abs(c.LookVector.Y) }
	local k = 1
	for i = 2, 3 do
		if axes[i] > axes[k] then k = i end
	end
	local size = { s.X, s.Y, s.Z }
	size[k] = top - foot
	trunk.Size = V(size[1], size[2], size[3])
	trunk.CFrame = c.Rotation + V(c.X, (foot + top) / 2, c.Z)
	local low, high = crown()
	return low - floorY, high - floorY
end

-- The trunk's collider as wide as the trunk only, from the ground up (Executive Development and QA, 2026-12-28):
-- the kit's is an upright post 2.28 across and 8 high round the tree's middle, which misses part of a trunk that
-- stands off the middle, and a phone's auto-jump put players on its top. Found by rays at the trunk's foot (1 to
-- 2.5 above the paving, 12 round): its middle and its widest there. It reaches `high` above the paving, higher
-- than anyone jumps; inside the crown it meets nothing. Returns its width, or nil (the kit's stays) without hits.
local function fitCollider(m, floorY, high)
	local trunk, collider = m:FindFirstChild("Trunk"), m:FindFirstChild("TrunkCollider")
	if not (trunk and collider) then return nil end
	local c = collider.Position
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Include
	rp.FilterDescendantsInstances = { trunk }
	local x0, x1, z0, z1, wide, sx, sz, n = math.huge, -math.huge, math.huge, -math.huge, 0, 0, 0, 0
	for _, h in { 1, 1.75, 2.5 } do
		local y = floorY + h
		local a0, a1, b0, b1 = math.huge, -math.huge, math.huge, -math.huge
		for k = 0, 11 do
			local a = k * math.pi / 6
			local from = V(c.X + 6 * math.cos(a), y, c.Z + 6 * math.sin(a))
			local r = workspace:Raycast(from, V(c.X, y, c.Z) - from, rp)
			if r then
				a0, a1, b0, b1 = math.min(a0, r.Position.X), math.max(a1, r.Position.X), math.min(b0, r.Position.Z), math.max(b1, r.Position.Z)
			end
		end
		if a1 > a0 then
			wide = math.max(wide, a1 - a0, b1 - b0)
			sx, sz, n = sx + (a0 + a1) / 2, sz + (b0 + b1) / 2, n + 1
			x0, x1, z0, z1 = math.min(x0, a0), math.max(x1, a1), math.min(z0, b0), math.max(z1, b1)
		end
	end
	if n == 0 then return nil end
	local d = math.clamp(wide, 1.2, 2.4)
	collider.Size = V(high + 0.2, d, d)
	collider.CFrame = CFrame.new(sx / n, floorY - 0.2 + (high + 0.2) / 2, sz / n) * CFrame.Angles(0, 0, math.rad(90))
	return d
end

local function trees()
	local m = section("Trees")
	local raise = SQ.MAPLE_CROWN
	local raised, low, high = 0, math.huge, -math.huge
	local fitted, dMin, dMax = 0, math.huge, -math.huge
	for i, t in SQ.TREES do
		local g = WB.model(m, "Tree")
		local x, z = t[2], t[3]
		WB.rect(g, "Grate", x - 2, z - 2, x + 2, z + 2, Y - 0.1, Y + 0.03, LOOK.grate)
		for _, k in { -1.2, -0.4, 0.4, 1.2 } do -- the grate's bars
			WB.rect(g, "Bar", x - 1.9, z + k - 0.08, x + 1.9, z + k + 0.08, Y + 0.03, Y + 0.05, LOOK.grate)
		end
		local tree = WB.tree(g, "StoreMaple", x, z, 0.95, 1600 + i, Y)
		if tree and raise then
			local l, h = raiseCrown(tree, raise.share, Y, raise.clear)
			if l then
				raised += 1
				low, high = math.min(low, l), math.max(high, h)
			end
			local d = fitCollider(tree, Y, raise.clear + 4)
			if d then
				fitted += 1
				dMin, dMax = math.min(dMin, d), math.max(dMax, d)
			end
		end
	end
	m:SetAttribute("Crown", if raise then string.format("raised: leaves from %.1f, share %.2f", raise.clear, raise.share) else "as first built")
	return m, string.format("%d maples in grates%s", #SQ.TREES,
		if raise then string.format(", %d on raised trunks: the lowest leaf %.1f above the paving, the tops %.1f; %d colliders fitted to the trunk, %.2f to %.2f across, %.0f high", raised, low, high, fitted, dMin, dMax, raise.clear + 4) else ", as first built")
end

----------------------------------------------------------------------------------------------------
-- Furniture: the other benches (round the fountain, by the south garden, on the south walk), lamps, bins, bollards
----------------------------------------------------------------------------------------------------
local function postLook()
	return if SQ.POSTS == "steel" then LOOK.steel else LOOK.postBlack
end

-- The posts repainted where they stand (SQ.POSTS), so the benches, lamps and bins aren't built again for it
function B.paintPosts()
	assert(game.PlaceId == 120349618372230, "BridgeSquare: Grind Line Test only")
	local bl = root(false):FindFirstChild("Furniture")
	bl = bl and bl:FindFirstChild("Bollards")
	assert(bl, "BridgeSquare.paintPosts: no Furniture.Bollards")
	local look, n = postLook(), 0
	for _, p in bl:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Bollard" or p.Name == "Cap") then
			p.Color = look.color
			p.Material = look.finish.material
			p.MaterialVariant = look.finish.variant or ""
			p.Reflectance = look.reflectance or 0
			n += 1
		end
	end
	return string.format("[BridgeSquare] %d post parts painted %s", n, SQ.POSTS)
end

local function furniture()
	local m = section("Furniture")
	table.clear(B.missing)
	local benches = WB.model(m, "Benches")
	for i, b in SQ.BENCHES do
		local bench = WB.bench(benches, V(b[1], Y, b[2]), V(b[3], Y, b[4]))
		if bench then bench.Name = if i <= 4 then "FountainBench" .. i elseif i <= 6 then "GardenBench" .. (i - 4) else "WalkBench" .. (i - 6) end
	end
	local lamps = WB.model(m, "Lamps")
	for _, q in SQ.LAMPS do WB.lamp(lamps, V(q[1], Y, q[2]), 1) end
	local bins = WB.model(m, "Bins")
	for i, q in SQ.BINS do
		local bin = prop(bins, "ParkLitterBin", V(q[1], Y, q[2]), V(0, 0, 1), 3.2, true)
		if bin then bin.Name = "LitterBin" .. i end
	end
	local bl = WB.model(m, "Bollards", { ClearGap = 4.26 })
	for _, q in SQ.BOLLARDS do
		WB.disc(bl, "Bollard", V(q[1], 0, q[2]), SQ.BOLLARD / 2, Y, Y + 2.8, postLook())
		WB.disc(bl, "Cap", V(q[1], 0, q[2]), SQ.BOLLARD / 2 + 0.04, Y + 2.8, Y + 2.92, postLook())
	end
	local missing = {}
	for k, n in B.missing do table.insert(missing, k .. " x" .. n) end
	return m, string.format("%d benches, %d lamps, %d bins, %d bollards%s", #SQ.BENCHES, #SQ.LAMPS, #SQ.BINS, #SQ.BOLLARDS,
		#missing > 0 and ("; NOT IN THE LIBRARY: " .. table.concat(missing, ", ")) or "")
end

----------------------------------------------------------------------------------------------------
-- The crossings: zebras painted as Maplewood's, stop lines, kerb ramps let into the sidewalks (the sidewalk piece
-- there moved aside and built again round the ramp), and the junction's four missing corner pieces
----------------------------------------------------------------------------------------------------
-- Each landing: the rect, the side the road is on ("-z", "+z", "-x", "+x": where the kerb is)
B.LANDINGS = {
	{ "MarketEast north", 24, -1056, 30, -1051, "+z" }, { "MarketEast south", 24, -1029, 30, -1024, "-z" },
	{ "MarketSquare north", 108, -1056, 114, -1051, "+z" }, { "MarketSquare south", 108, -1029, 114, -1024, "-z" },
	{ "BoulevardMarketSouth east", 24, -1024, 30, -1018, "-x" }, { "BoulevardMarketSouth west", -30, -1024, -24, -1018, "+x" },
}

-- A part's world box (lo, hi), however it is turned
local function boxOf(p)
	local s = p.CFrame:VectorToWorldSpace(p.Size)
	local half = V(math.abs(s.X), math.abs(s.Y), math.abs(s.Z)) / 2
	return p.Position - half, p.Position + half
end

-- The sidewalk parts under a landing (a greybox "Sidewalk" or a corner piece), by its middle
local function sidewalkAt(x, z)
	for _, p in partsIn(x - 0.05, z - 0.05, x + 0.05, z + 0.05, 0.3, 0.75) do
		local _, hi = boxOf(p)
		if p.Name == "Sidewalk" and math.abs(hi.Y - Y) < 0.06 and math.abs(p.Orientation.Y % 90) < 0.01 and p.Orientation.X == 0 and p.Orientation.Z == 0 then return p end
	end
	return nil
end

-- A ramp in rect (x0, z0, x1, z1): up from the kerb side over RUN, then level
local function rampIn(parent, x0, z0, x1, z1, kerb, look)
	local function wedgeBetween(a, b, toward, width)
		-- a: the low edge's middle, b: the high edge's middle (y ignored), toward: the way it rises
		local len = (b - a).Magnitude
		local c = (a + b) / 2
		local pr = table.clone(look)
		pr.class = "WedgePart"
		Build.part(parent, "KerbRamp", V(width, Y - ROAD, len), CFrame.fromMatrix(V(c.X, (ROAD + Y) / 2, c.Z), Vector3.yAxis:Cross(toward), Vector3.yAxis, toward), pr)
		WB.strip(parent, "RampBase", a, b, width, 0, ROAD, look)
	end
	if kerb == "+z" then -- the road to the south (+z): rising north
		wedgeBetween(V((x0 + x1) / 2, 0, z1), V((x0 + x1) / 2, 0, z1 - RUN), V(0, 0, -1), x1 - x0)
		WB.rect(parent, "Sidewalk", x0, z0, x1, z1 - RUN, 0, Y, look)
	elseif kerb == "-z" then
		wedgeBetween(V((x0 + x1) / 2, 0, z0), V((x0 + x1) / 2, 0, z0 + RUN), V(0, 0, 1), x1 - x0)
		WB.rect(parent, "Sidewalk", x0, z0 + RUN, x1, z1, 0, Y, look)
	elseif kerb == "-x" then -- the road to the west: rising east
		wedgeBetween(V(x0, 0, (z0 + z1) / 2), V(x0 + RUN, 0, (z0 + z1) / 2), V(1, 0, 0), z1 - z0)
		WB.rect(parent, "Sidewalk", x0 + RUN, z0, x1, z1, 0, Y, look)
	else
		wedgeBetween(V(x1, 0, (z0 + z1) / 2), V(x1 - RUN, 0, (z0 + z1) / 2), V(-1, 0, 0), z1 - z0)
		WB.rect(parent, "Sidewalk", x0, z0, x1 - RUN, z1, 0, Y, look)
	end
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
-- Read-only: what's at each landing and corner (run before building, in Edit)
function B.survey()
	local out = {}
	table.insert(out, "library: " .. library({ "ParkFountain", "CafeTable", "CafeChair", "ParkLitterBin", "Bench", "StreetLamp", "StoreMaple",
		"Foxglove", "Cosmos", "Daisies", "Geraniums", "Asters", "Petunias", "Alyssum" }))
	for _, l in B.LANDINGS do
		local p = sidewalkAt((l[2] + l[4]) / 2, (l[3] + l[5]) / 2)
		if p then
			local lo, hi = boxOf(p)
			table.insert(out, string.format("%s: %s (x %.1f..%.1f, z %.1f..%.1f)", l[1], p:GetFullName(), lo.X, hi.X, lo.Z, hi.Z))
		else
			table.insert(out, l[1] .. ": no sidewalk (a corner to fill)")
		end
	end
	for i, c in SQ.CORNERS do
		local p = sidewalkAt((c[1] + c[2]) / 2, (c[3] + c[4]) / 2)
		table.insert(out, string.format("corner %d: %s", i, p and p:GetFullName() or "missing"))
	end
	-- paint and anything else on the asphalt where the zebras go
	for _, cr in SQ.CROSSINGS do
		local names = {}
		for _, p in partsIn(cr[2], cr[4], cr[3], cr[5], 0.19, 0.4) do
			local n = p:GetFullName()
			if not string.find(n, "Asphalt", 1, true) then names[p.Name .. " in " .. p.Parent.Name] = true end
		end
		local list = {}
		for n in names do table.insert(list, n) end
		table.sort(list)
		table.insert(out, cr[1] .. " on the road: " .. (if #list > 0 then table.concat(list, ", ") else "nothing but asphalt"))
	end
	local site = greyboxSite()
	table.insert(out, "greybox site: " .. (site and (#site:GetChildren() .. " pieces") or "not found (already moved aside?)"))
	local line = "[BridgeSquare survey] " .. table.concat(out, " | ")
	print(line)
	return line
end

local function crossings()
	local m = section("Crossings")
	-- built again: the street's own pieces back first, then moved aside afresh
	restore(function(c) return c:GetAttribute("BSQ_Kind") == "Sidewalk" end)
	local moved, built, filled = 0, 0, 0
	for _, l in B.LANDINGS do
		local x0, z0, x1, z1, kerb = l[2], l[3], l[4], l[5], l[6]
		local lm = WB.model(m, "Landing", { Name = l[1] })
		local p = sidewalkAt((x0 + x1) / 2, (z0 + z1) / 2)
		local look = LOOK.walk
		if p then
			look = { color = p.Color, finish = { material = p.Material, variant = p.MaterialVariant ~= "" and p.MaterialVariant or nil } }
			local lo, hi = boxOf(p)
			p:SetAttribute("BSQ_Kind", "Sidewalk")
			moved += setAside(p)
			-- the rest of the piece, built again either side of the landing (along its long side)
			if kerb == "+z" or kerb == "-z" then
				if x0 - lo.X > 0.05 then WB.rect(lm, "Sidewalk", lo.X, lo.Z, x0, hi.Z, lo.Y, hi.Y, look); built += 1 end
				if hi.X - x1 > 0.05 then WB.rect(lm, "Sidewalk", x1, lo.Z, hi.X, hi.Z, lo.Y, hi.Y, look); built += 1 end
			else
				if z0 - lo.Z > 0.05 then WB.rect(lm, "Sidewalk", lo.X, lo.Z, hi.X, z0, lo.Y, hi.Y, look); built += 1 end
				if hi.Z - z1 > 0.05 then WB.rect(lm, "Sidewalk", lo.X, z1, hi.X, hi.Z, lo.Y, hi.Y, look); built += 1 end
			end
		else
			filled += 1
		end
		rampIn(lm, x0, z0, x1, z1, kerb, look)
	end
	-- the corners with no crossing: filled level, if still missing
	for i, c in SQ.CORNERS do
		local used = false
		for _, l in B.LANDINGS do
			if math.abs(l[2] - c[1]) < 0.01 and math.abs(l[3] - c[3]) < 0.01 then used = true end
		end
		if not used and not sidewalkAt((c[1] + c[2]) / 2, (c[3] + c[4]) / 2) then
			WB.rect(m, "Corner" .. i, c[1], c[3], c[2], c[4], 0, Y, LOOK.walk)
			filled += 1
		end
	end
	-- the zebras and the stop lines
	local paint = WB.model(m, "Paint")
	for _, cr in SQ.CROSSINGS do
		local x0, x1, z0, z1 = cr[2], cr[3], cr[4], cr[5]
		if x1 - x0 < z1 - z0 then -- crossing north-south
			WB.crosswalk(paint, V((x0 + x1) / 2, 0, z0), V((x0 + x1) / 2, 0, z1), (x1 - x0) - 0.6, ROAD)
		else
			WB.crosswalk(paint, V(x0, 0, (z0 + z1) / 2), V(x1, 0, (z0 + z1) / 2), (z1 - z0) - 0.6, ROAD)
		end
		for _, s in cr[6] do WB.rect(paint, "StopLine", s[1], s[3], s[2], s[4], ROAD, ROAD + 0.03, LOOK.paint) end
	end
	return m, string.format("%d crossings; %d sidewalk pieces moved aside, %d built again; %d landings or corners filled", #SQ.CROSSINGS, moved, built, filled)
end

----------------------------------------------------------------------------------------------------
-- Build, report, remove
----------------------------------------------------------------------------------------------------
local SECTIONS = {
	{ "Paving", paving }, { "Fountain", fountain }, { "Seating", seating }, { "Planters", planters },
	{ "Trees", trees }, { "Furniture", furniture }, { "Crossings", crossings },
}

function B.build(which, opts)
	assert(game.PlaceId == 120349618372230, "BridgeSquare: Grind Line Test only")
	which = which or "All"
	if which == "All" then root(true) end
	local out = {}
	for _, s in SECTIONS do
		if which == "All" or which == s[1] then
			local m, note = s[2](opts)
			table.insert(out, string.format("%s: %s (%d parts)", s[1], note or "", WB.finish(m)))
		end
	end
	local line = "[BridgeSquare] " .. table.concat(out, " | ")
	print(line)
	return line
end

function B.report()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(B.NAME)
	if not r then return "[BridgeSquare] not built" end
	local parts, meshes, lights, shadows = 0, 0, 0, 0
	for _, d in r:GetDescendants() do
		if d:IsA("BasePart") then parts += 1 end
		if d:IsA("MeshPart") then meshes += 1 end
		if d:IsA("Light") then
			lights += 1
			if d.Shadows then shadows += 1 end
		end
	end
	local names = {}
	for _, n in { "Table1", "Table8", "Bench1", "Bench4", "Planter1", "Planter6" } do
		if not r:FindFirstChild(n, true) then table.insert(names, n) end
	end
	local secs = {}
	for _, c in r:GetChildren() do table.insert(secs, c.Name .. " " .. WB.countParts(c)) end
	local line = string.format("[BridgeSquare] %s; %d parts (%d meshes); %d lights, %d casting shadows; the jobs' names %s", table.concat(secs, ", "), parts, meshes, lights, shadows,
		if #names == 0 then "all found" else ("MISSING: " .. table.concat(names, ", ")))
	print(line)
	return line
end

function B.remove()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(B.NAME)
	if r then r:Destroy() end
	local back, lost = restore(nil)
	local line = string.format("[BridgeSquare] removed%s; %d pieces put back%s", r and "" or " (it wasn't built)", back, lost > 0 and string.format(", %d kept in GreyboxReplaced.%s", lost, B.KEY) or "")
	print(line)
	return line
end

return B
