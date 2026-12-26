--!nocheck
-- (Milestone 12.3) Shared helpers for the Westbridge builders. Grind Line Test ONLY.
-- These modules live in ServerStorage.WestbridgeKit and run inside a clone of
-- ServerStorage.GrindLineKit (so the Maplewood kit's Build, Pieces, Scene, Shade, Home and
-- Storefront are their siblings). Nothing here is synced by Rojo or reaches the live game.
-- Run: tools/westbridge-build/README.md. Coordinates in studs, north is -Z, ground top is Y 0.

local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)

local WB = {}
local V = Vector3.new
local box = Build.box
WB.V = V

function WB.rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local rgb = WB.rgb

-- Finishes matched to Maplewood (measured in the place, 2026-12-15).
WB.Look = {
	walk = { color = rgb(163, 167, 174), finish = { material = Enum.Material.Concrete } }, -- sidewalks
	asphalt = { color = rgb(168, 186, 214), finish = { material = Enum.Material.Asphalt, variant = "GL_RoadAsphalt1" } }, -- (12.3 review, approved) fresh, fine-aggregate asphalt (Maplewood's cracked GL_Asphalt looked too weathered); the cool tint turns the texture's brown into a neutral charcoal grey
	paint = { color = rgb(225, 225, 220), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false },
	yellow = { color = rgb(214, 176, 62), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false },
	pavers = { color = rgb(196, 188, 172), finish = { material = Enum.Material.Pavement } }, -- the park's paths
	brick = { color = rgb(170, 104, 84), finish = { material = Enum.Material.Brick } }, -- forecourt pavers
	brickBand = { color = rgb(146, 94, 76), finish = { material = Enum.Material.Brick } },
	stone = { color = rgb(212, 204, 188), finish = { material = Enum.Material.Limestone } },
	darkStone = { color = rgb(118, 116, 110), finish = { material = Enum.Material.Slate } },
	mulch = { color = rgb(92, 64, 46), finish = { material = Enum.Material.Ground } },
	-- (2026-12-21, Julie: "it should be the same as maplewood") Maplewood's lawns: plain Grass, no
	-- MaterialVariant, 527a36 (was the kit lots' tinted GL_Lawn, rgb(186, 158, 255))
	lawn = { color = rgb(82, 122, 54), finish = { material = Enum.Material.Grass } },
	ground = { color = rgb(96, 138, 66), finish = { material = Enum.Material.Grass } },
	gravel = { color = rgb(178, 170, 156), finish = { material = Enum.Material.Pebble } },
	timber = { color = rgb(122, 84, 54), finish = Build.Finish.Wood },
	deck = { color = rgb(150, 112, 78), finish = Build.Finish.Hardwood },
	metal = { color = rgb(38, 42, 48), finish = Build.Finish.Metal },
	white = { color = rgb(246, 244, 238) },
}
local L = WB.Look

function WB.model(parent, name, attrs)
	return Build.model(parent, name, attrs)
end

-- (Wave A, 2026-12-20) A doorway the route guide leads to before indoor work: an empty model, its
-- pivot at the doorway's middle at floor level, facing out (`out`), tagged WorkEntrance. Site is
-- the customer's address (Config/NPCs, Config/Floors), Label the guide's words ("main entrance").
-- Junction's staff entrance carries the same tag on its own door model.
function WB.workEntrance(parent, at, out, site, label)
	local m = Instance.new("Model")
	m.Name = "WorkEntrance"
	m.WorldPivot = CFrame.lookAt(at, at + out)
	m:SetAttribute("Site", site)
	m:SetAttribute("Label", label)
	m:AddTag("WorkEntrance")
	m.Parent = parent
	return m
end

-- An invisible world-aligned marker: GrassService keeps blades off it (for when Westbridge gets
-- terrain grass in 12.3h).
function WB.noGrass(parent, x0, z0, x1, z1)
	local p = box(parent, "NoGrass", CFrame.new(), V(x0, 0, z0), V(x1, 0.2, z1), { transparency = 1, collide = false, shadow = false })
	p.CanQuery = false
	p.CanTouch = false
	p:SetAttribute("NoGrass", true)
	return p
end

-- A flat strip `width` wide from a to b (y ignored), from y0 to y1.
function WB.strip(parent, name, a, b, width, y0, y1, props)
	local a2, b2 = V(a.X, 0, a.Z), V(b.X, 0, b.Z)
	local len = (b2 - a2).Magnitude
	return Build.part(parent, name, V(width, y1 - y0, len), CFrame.lookAt((a2 + b2) / 2, b2) + V(0, (y0 + y1) / 2, 0), props)
end

-- A flat disc at `at`, radius r, from y0 to y1.
function WB.disc(parent, name, at, r, y0, y1, props)
	local p = table.clone(props or {})
	p.shape = Enum.PartType.Cylinder
	return Build.part(parent, name, V(y1 - y0, r * 2, r * 2), CFrame.new(at.X, (y0 + y1) / 2, at.Z) * CFrame.Angles(0, 0, math.pi / 2), p)
end

-- A world box from (x0, z0) to (x1, z1), y0 to y1.
function WB.rect(parent, name, x0, z0, x1, z1, y0, y1, props)
	return box(parent, name, CFrame.new(), V(x0, y0, z0), V(x1, y1, z1), props)
end

-- A path through points (y ignored): overlapping strips, so the joints never gap.
function WB.path(parent, name, pts, width, y0, y1, props, closed)
	local m = WB.model(parent, name)
	local n = #pts
	for i = 1, (closed and n or n - 1) do
		local a, b = pts[i], pts[i % n + 1]
		local d = V(b.X - a.X, 0, b.Z - a.Z)
		if d.Magnitude > 0.05 then
			local u = d.Unit
			WB.strip(m, name, a - u * width * 0.3, b + u * width * 0.3, width, y0, y1, props)
		end
	end
	return m
end

-- Points round a rounded rectangle (x0..x1, z0..z1, corner radius r), clockwise from the top left.
function WB.roundRect(x0, z0, x1, z1, r, per)
	local pts = {}
	local corners = { { x1 - r, z0 + r, -90 }, { x1 - r, z1 - r, 0 }, { x0 + r, z1 - r, 90 }, { x0 + r, z0 + r, 180 } }
	for _, c in corners do
		for k = 0, per do
			local a = math.rad(c[3] + 90 * k / per)
			table.insert(pts, V(c[1] + r * math.cos(a), 0, c[2] + r * math.sin(a)))
		end
	end
	return pts
end

-- The Maplewood street lamp (StreetLamp, 13 studs) with its warm light.
-- A street lamp with its light. (12.3 review) Westbridge's are dark cast iron (the lamp's own texture,
-- tinted); bronze = true keeps the asset's bronze, which is reserved for the bridge's lanterns.
local LAMP_IRON = rgb(40, 40, 42)
function WB.lamp(parent, at, scale, bronze)
	scale = scale or 1
	local post = Scene.place(parent, "StreetLamp", CFrame.new(at.X, at.Y or 0, at.Z), scale)
	if not post then return end
	if not bronze then
		for _, d in post:GetDescendants() do
			if d:IsA("MeshPart") then d.Color = LAMP_IRON end
		end
	end
	local bulb = Build.part(post, "Bulb", V(0.5, 0.5, 0.5), CFrame.new(at.X, (at.Y or 0) + 11.6 * scale, at.Z), { transparency = 1, collide = false, shadow = false })
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 206, 150)
	light.Brightness = 1
	light.Range = 18
	light.Shadows = false
	light.Parent = bulb
	return post
end

function WB.bench(parent, at, facing)
	return Scene.place(parent, "Bench", CFrame.lookAt(at, V(facing.X, at.Y, facing.Z)))
end

-- (Julie, 2026-12-26: "make the trees near the streets, homes, building smaller and keep the ones in
-- the woods as they are") Westbridge's trees stand by streets, homes and buildings, so each is a
-- street tree, a quarter smaller than its kind and scale make it and not under 12 studs
-- (Scene.streetTreeHeight), unless `asGiven`: its scale is then used as it is. That's for the trees
-- that keep their size (the Commons' own trees round the lake and lawn, the creek's far bank) and for
-- a caller whose scales are already the smaller ones (Residential's homes, 4b5d08d). A number for
-- `asGiven` is a street tree that shrinks less, to that share of its height (Executive Development,
-- 2026-12-26: low leaves over a walk, or under Gameplay's 8 studs).
function WB.tree(parent, kind, x, z, scale, seed, y, asGiven)
	local r = Random.new(seed or math.floor(x * 7 + z * 13))
	local street = if type(asGiven) == "number" then asGiven else not asGiven
	return Scene.place(parent, kind, CFrame.new(x, y or 0, z) * CFrame.Angles(0, r:NextNumber(0, math.pi * 2), 0), scale, street)
end

-- A planted bed like the park's: overlapping mulch discs packed with flowers, low at the edge,
-- taller in the middle. discs = { { dx, dz, r } }.
local EDGE = { "ParkAlyssum", "ParkAlyssum", "ParkCatmint", "ParkAlyssum" }
local MIDDLE = { "ParkPhlox", "ParkCatmint", "Cosmos", "ParkSalvia", "ParkPhlox" }
local CENTER = { "ParkGrass", "ParkSalvia", "Boxwood", "ParkGrass", "ParkHydrangea" }
function WB.bed(parent, at, discs, seed, low, tree, y)
	y = y or 0
	local b = WB.model(parent, "Bed")
	local r = Random.new(seed)
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, d in discs do
		local c = at + V(d[1], 0, d[2])
		WB.disc(b, "Mulch", c, d[3], y, y + 0.3, L.mulch)
		x0, x1 = math.min(x0, c.X - d[3]), math.max(x1, c.X + d[3])
		z0, z1 = math.min(z0, c.Z - d[3]), math.max(z1, c.Z + d[3])
	end
	WB.noGrass(b, x0 - 0.5, z0 - 0.5, x1 + 0.5, z1 + 0.5)
	local function depth(p)
		local best = -math.huge
		for _, d in discs do
			local c = at + V(d[1], 0, d[2])
			best = math.max(best, d[3] - V(p.X - c.X, 0, p.Z - c.Z).Magnitude)
		end
		return best
	end
	for x = x0 + 0.8, x1 - 0.5, 1.25 do
		for z = z0 + 0.8, z1 - 0.5, 1.25 do
			local p = V(x + r:NextNumber(-0.45, 0.45), 0, z + r:NextNumber(-0.45, 0.45))
			local dp = depth(p)
			if dp > 0.55 then
				local list = if dp < 1.5 or low then EDGE elseif dp < 2.8 then MIDDLE else CENTER
				local kind = list[r:NextInteger(1, #list)]
				Scene.place(b, kind, CFrame.new(p.X, y + 0.3, p.Z) * CFrame.Angles(0, r:NextNumber(0, math.pi * 2), 0), r:NextNumber(0.95, 1.25) * (if kind == "ParkAlyssum" then 1.5 else 1))
			end
		end
	end
	if tree then
		Scene.place(b, tree, CFrame.new(at.X, y + 0.3, at.Z) * CFrame.Angles(0, r:NextNumber(0, 6), 0), 0.65)
	end
	return b
end

-- A straight hedge of boxwood shrubs from a to b on a mulch strip.
function WB.hedge(parent, a, b, seed, y)
	y = y or 0
	local h = WB.model(parent, "Hedge")
	local r = Random.new(seed)
	local d = V(b.X - a.X, 0, b.Z - a.Z)
	WB.strip(h, "Mulch", a, b, 3, y, y + 0.3, L.mulch)
	local n = math.max(1, math.floor(d.Magnitude / 2.2))
	for i = 0, n do
		local p = a + d * (i / n)
		Scene.place(h, "Boxwood", CFrame.new(p.X, y + 0.3, p.Z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(1.0, 1.2))
	end
	return h
end

-- Zebra crosswalk stripes across a road: the crossing runs from a to b (y ignored), stripes
-- 2 wide every 4 studs, each `long` studs along the crossing direction... laid like Maplewood's
-- (Stripe 2 x 0.03 x 6, concrete paint).
function WB.crosswalk(parent, a, b, long, y)
	local m = WB.model(parent, "Crosswalk")
	local d = V(b.X - a.X, 0, b.Z - a.Z)
	local u = d.Unit
	local n = math.floor(d.Magnitude / 4)
	for i = 0, n - 1 do
		local p = a + u * (2 + i * 4 + (d.Magnitude - n * 4) / 2)
		Build.part(m, "Stripe", V(2, 0.03, long or 6), CFrame.lookAt(V(p.X, 0, p.Z), V(p.X, 0, p.Z) + V(-u.Z, 0, u.X)) + V(0, (y or 0.2) + 0.015, 0), L.paint)
	end
	return m
end

-- A painted line (0.03 thick) from a to b.
function WB.line(parent, a, b, width, look, y)
	return WB.strip(parent, "Line", a, b, width, (y or 0.2), (y or 0.2) + 0.03, look or L.paint)
end

-- A triangle a, b, c (world points) out of two wedges, `thick` thick.
function WB.triangle(parent, name, a, b, c, thick, props)
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	local pr = table.clone(props or {})
	pr.class = "WedgePart"
	local w1 = Build.part(parent, name, V(thick, height, math.abs(ab:Dot(back))), CFrame.fromMatrix((a + b) / 2, right, up, back), pr)
	local w2 = Build.part(parent, name, V(thick, height, math.abs(ac:Dot(back))), CFrame.fromMatrix((a + c) / 2, -right, up, -back), pr)
	return w1, w2
end

-- A sign board on two posts with lettering on both faces. f: frame at the ground, facing -Z.
function WB.signText(part, face, text, font, color, pps)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pps or 32
	gui.LightInfluence = 0.8
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = font or Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
	label.TextScaled = true
	label.TextWrapped = true
	label.Text = text
	label.TextColor3 = color or rgb(244, 236, 214)
	label.Parent = gui
	return gui
end

-- Moves a greybox piece aside (kept in ServerStorage.GreyboxReplaced/<group>), never deleted.
function WB.setAside(inst, group)
	if not inst then return end
	local SS = game:GetService("ServerStorage")
	local keep = SS:FindFirstChild("GreyboxReplaced") or Instance.new("Folder", SS)
	keep.Name = "GreyboxReplaced"
	local g = keep:FindFirstChild(group) or Instance.new("Folder", keep)
	g.Name = group
	inst.Parent = g
end

-- (12.3 review) Faint moving ripples on part water: two tinted, nearly clear ripple textures on the
-- top face, drifting different ways. Workspace.WestbridgeWaterRipples (a small client-only script,
-- made here if missing) scrolls every texture tagged WestbridgeRipple, 20 times a second.
local RIPPLE_IMAGE = "rbxassetid://2295931746" -- Creator Store decal 2295931752 (the review's water option 2; option 3, decal 6388559568, was the first pick)
local RIPPLE_SCRIPT = [[
-- Westbridge water: scrolls the ripple textures on Commons Lake and Maple Creek (client only, cheap).
-- Made by tools/westbridge-build (WB.ripples); not part of the Rojo project.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.05 then
		return
	end
	acc = 0
	local t = os.clock()
	for _, tex in CollectionService:GetTagged("WestbridgeRipple") do
		local su, sv = tex:GetAttribute("SpeedU") or 0, tex:GetAttribute("SpeedV") or 0
		tex.OffsetStudsU = (t * su) % tex.StudsPerTileU
		tex.OffsetStudsV = (t * sv) % tex.StudsPerTileV
	end
end)
]]
-- flow: an added drift along X (U on a top face), studs a second, for running water.
function WB.ripples(part, flow)
	-- two scales that never line up (27 and 46.5), the larger fainter, so the repeat is hard to see
	-- (12.3 water pass: larger and fainter than before, subtle natural ripples)
	for _, layer in { { tile = 27, clear = 0.84, su = 0.7, sv = 0.3 }, { tile = 46.5, clear = 0.92, su = -0.4, sv = 0.55 } } do
		local t = Instance.new("Texture")
		t.Name = "Ripples"
		t.Face = Enum.NormalId.Top
		t.Texture = RIPPLE_IMAGE
		t.Color3 = WB.rgb(255, 255, 255)
		t.StudsPerTileU = layer.tile
		t.StudsPerTileV = layer.tile
		t.Transparency = layer.clear
		t:SetAttribute("SpeedU", layer.su + (flow or 0))
		t:SetAttribute("SpeedV", layer.sv)
		t:AddTag("WestbridgeRipple")
		t.Parent = part
	end
	if not workspace:FindFirstChild("WestbridgeWaterRipples") then
		local s = Instance.new("Script")
		s.Name = "WestbridgeWaterRipples"
		s.RunContext = Enum.RunContext.Client
		s.Source = RIPPLE_SCRIPT
		s.Parent = workspace
	end
	return part
end

-- (12.3 review) The recreational trail sign, the standard for Maple Creek Trail and its extensions
-- (Cedarbrook too): two square dark-walnut posts with gabled caps, the dark green board with cream
-- lettering mounted between them in a walnut frame. at = the ground under its middle; alongZ = the
-- board runs along Z (lettered on both faces, read from +X and -X), else along X.
local WALNUT = { color = rgb(72, 50, 34), finish = Build.Finish.Wood }
local WALNUT_CAP = { color = rgb(56, 38, 26), finish = Build.Finish.Wood }
function WB.trailSign(parent, at, alongZ, text, board, letters, font)
	local m = WB.model(parent, "TrailSign")
	local base = CFrame.new(at) * (alongZ and CFrame.new() or CFrame.Angles(0, math.pi / 2, 0))
	local function put(name, size, x, y, z, props, turn)
		return Build.part(m, name, size, base * CFrame.new(x, y, z) * (turn or CFrame.new()), props)
	end
	for _, z in { -2.65, 2.65 } do
		put("Post", V(0.7, 5.6, 0.7), 0, 2.8, z, WALNUT)
		put("CapPlate", V(0.9, 0.16, 0.9), 0, 5.68, z, WALNUT_CAP)
		local wedge = { class = "WedgePart", color = WALNUT_CAP.color, finish = WALNUT_CAP.finish }
		put("Cap", V(0.9, 0.34, 0.45), 0, 5.93, z - 0.225, wedge)
		put("Cap", V(0.9, 0.34, 0.45), 0, 5.93, z + 0.225, wedge, CFrame.Angles(0, math.pi, 0))
	end
	put("TopRail", V(0.36, 0.3, 4.6), 0, 5.15, 0, WALNUT)
	put("BottomRail", V(0.36, 0.3, 4.6), 0, 2.85, 0, WALNUT)
	local b = put("Board", V(0.2, 2.0, 4.6), 0, 4.0, 0, { color = board or rgb(30, 56, 44) })
	for _, f in { Enum.NormalId.Left, Enum.NormalId.Right } do
		WB.signText(b, f, text, font, letters or rgb(244, 236, 214), 40)
	end
	return m
end

-- A weeping willow (GrindLineAssets.StoreWillow, base at its pivot) `height` tall at (x, y, z).
function WB.willow(parent, x, z, height, seed, y)
	local src = game:GetService("ServerStorage").GrindLineAssets:FindFirstChild("StoreWillow")
	if not src then return nil end
	local r = Random.new(seed)
	local m = src:Clone()
	local _, size = m:GetBoundingBox()
	m:ScaleTo(m:GetScale() * height / size.Y)
	m:PivotTo(CFrame.new(x, (y or 0) - height * 0.05, z) * CFrame.Angles(0, r:NextNumber(0, math.pi * 2), 0)) -- sunk to hide the forked root flare
	m.Parent = parent
	return m
end

-- The finished Westbridge root (Workspace.Westbridge) and one area model inside it.
function WB.area(name)
	local root = workspace:FindFirstChild("Westbridge") or Instance.new("Model", workspace)
	root.Name = "Westbridge"
	local old = root:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(root, name)
end

function WB.countParts(inst)
	local n = 0
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") then n += 1 end
	end
	return n
end

-- Finish a built section: give its lettering draw distances (SignDistance: each sign stops drawing
-- once it is too small to read), then count its parts. Every builder's build() ends with it.
function WB.finish(m)
	if not m then return 0 end
	require(script.Parent.SignDistance).apply(m)
	return WB.countParts(m)
end

-- (Q-T4, 2026-12-19) Walking room inside a building, measured rather than read off the plan. The
-- floor o.x0..o.x1, o.z0..o.z1 (at height o.y) in o.cell-stud squares (0.5); a square is blocked
-- where anything that collides stands between o.y + 0.4 and o.y + 5, a player's body. An open
-- square's room is the clear width there (twice its distance to the nearest blocked square, to
-- within a quarter stud). For each route { name, from, to } it finds the roomiest way and reports its
-- narrowest place and what stands either side; "NO WAY THROUGH" where nothing connects them.
-- Returns the report's lines, the narrowest first. Nothing is changed.
function WB.walkSurvey(o)
	local cell = o.cell or 0.5
	local nx, nz = math.ceil((o.x1 - o.x0) / cell), math.ceil((o.z1 - o.z0) / cell)
	local n = nx * nz
	local params = OverlapParams.new()
	params.RespectCanCollide = true
	local y0, y1 = o.y + 0.4, o.y + 5
	local box = V(cell * 0.98, y1 - y0, cell * 0.98)
	local function centre(i, k) return o.x0 + (i + 0.5) * cell, o.z0 + (k + 0.5) * cell end
	local d = table.create(n, math.huge)
	for k = 0, nz - 1 do
		for i = 0, nx - 1 do
			local cx, cz = centre(i, k)
			if #workspace:GetPartBoundsInBox(CFrame.new(cx, (y0 + y1) / 2, cz), box, params) > 0 then d[k * nx + i + 1] = 0 end
		end
		if k % 20 == 0 then task.wait() end
	end
	-- distance to the nearest blocked square (outside the survey counts as blocked): two chamfer passes
	local a, b = cell, cell * math.sqrt(2)
	local function get(i, k)
		if i < 0 or k < 0 or i >= nx or k >= nz then return 0 end
		return d[k * nx + i + 1]
	end
	for k = 0, nz - 1 do
		for i = 0, nx - 1 do
			local j = k * nx + i + 1
			d[j] = math.min(d[j], get(i - 1, k) + a, get(i, k - 1) + a, get(i - 1, k - 1) + b, get(i + 1, k - 1) + b)
		end
	end
	for k = nz - 1, 0, -1 do
		for i = nx - 1, 0, -1 do
			local j = k * nx + i + 1
			d[j] = math.min(d[j], get(i + 1, k) + a, get(i, k + 1) + a, get(i + 1, k + 1) + b, get(i - 1, k + 1) + b)
		end
	end
	local function room(j) return d[j] > 0 and 2 * d[j] - cell / 2 or 0 end
	local function index(p)
		local i, k = math.floor((p.X - o.x0) / cell), math.floor((p.Z - o.z0) / cell)
		local best, bd
		for di = -4, 4 do -- the nearest open square within 2 studs
			for dk = -4, 4 do
				local ii, kk = i + di, k + dk
				if ii >= 0 and kk >= 0 and ii < nx and kk < nz and d[kk * nx + ii + 1] > 0 then
					local dist = di * di + dk * dk
					if not bd or dist < bd then best, bd = kk * nx + ii + 1, dist end
				end
			end
		end
		return best
	end
	-- the squares within a stud of a route's ends always count as roomy enough, so an end placed
	-- beside a counter or a machine doesn't stand in for the narrowest place along the way
	local zone = {}
	local function setZone(s, e)
		table.clear(zone)
		for _, j in { s, e } do
			local i, k = (j - 1) % nx, (j - 1) // nx
			local r = math.ceil(1 / cell)
			for di = -r, r do
				for dk = -r, r do
					local ii, kk = i + di, k + dk
					if ii >= 0 and kk >= 0 and ii < nx and kk < nz and d[kk * nx + ii + 1] > 0 then zone[kk * nx + ii + 1] = true end
				end
			end
		end
	end
	-- the way from s to e using only squares with at least `t` room (its squares, or nil)
	local function way(s, e, t)
		local from, queue, head = { [s] = 0 }, { s }, 1
		while queue[head] do
			local j = queue[head]
			head += 1
			if j == e then
				local path = {}
				while j ~= 0 do table.insert(path, j); j = from[j] end
				return path
			end
			local i, k = (j - 1) % nx, (j - 1) // nx
			for _, dd in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
				local ii, kk = i + dd[1], k + dd[2]
				local jj = kk * nx + ii + 1
				if ii >= 0 and kk >= 0 and ii < nx and kk < nz and not from[jj] and (room(jj) >= t or zone[jj]) then
					from[jj] = j
					table.insert(queue, jj)
				end
			end
		end
		return nil
	end
	local out = {}
	for _, r in o.routes do
		local s, e = index(r[2]), index(r[3])
		local line
		if not (s and e) then
			line = { -1, string.format("%s: an end stands inside something (check the point)", r[1]) }
		else
			setZone(s, e)
			local lo, hi = 0, 30
			if not way(s, e, cell / 4) then
				line = { 0, string.format("%s: NO WAY THROUGH", r[1]) }
			else
				for _ = 1, 12 do
					local mid = (lo + hi) / 2
					if way(s, e, mid) then lo = mid else hi = mid end
				end
				local path = way(s, e, lo)
				local nj, nr = path[1], math.huge
				for _, j in path do
					if not zone[j] and room(j) < nr then nj, nr = j, room(j) end
				end
				if nr == math.huge then nr = room(nj) end -- a short route: all of it near its ends
				local cx, cz = centre((nj - 1) % nx, (nj - 1) // nx)
				local names, seen = {}, {}
				for _, p in workspace:GetPartBoundsInBox(CFrame.new(cx, (y0 + y1) / 2, cz), V(nr + 1.2, y1 - y0, nr + 1.2), params) do
					local who = p.Parent and p.Parent:IsA("Model") and p.Parent.Name ~= "Walls" and p.Parent or p
					local nm = who.Name .. (who ~= p and ("." .. p.Name) or "")
					if not seen[nm] then seen[nm] = true; table.insert(names, nm) end
				end
				line = { nr, string.format("%s: narrowest %.1f at (%.1f, %.1f), by %s", r[1], nr, cx, cz, table.concat(names, ", ")) }
			end
		end
		table.insert(out, line)
	end
	table.sort(out, function(p, q) return p[1] < q[1] end)
	local lines = {}
	for _, l in out do table.insert(lines, l[2]) end
	return lines
end

return WB
