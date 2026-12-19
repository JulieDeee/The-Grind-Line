--!nocheck
-- (Milestone 12.3f) Trade products: recognizable display goods for the builders' merchant and, later,
-- the plumbing, electrical, construction and property maintenance businesses. First used by Sawyer
-- Lumber & Building Supply (the 2026-12-16 refinement pass: "break up the repetition").
-- Light by design:
--   * small parts with no collision, no shadow and no touch (bins and stacks you can bump keep both);
--   * generated props shared from ServerStorage.GrindLineAssets, one mesh each, instanced:
--     TradeFaucet, TradeSinkDisplay, TradeDrill, TradeCircularSaw, TradeToolbox, TradeHammer,
--     TradeWrench, and two loose-heap shapes (TradePileCone, TradePileMound, one mesh part each);
--   * hand-drawn images (tools/westbridge-build/textures, with the scripts that draw them): the
--     GL_TradeDrywall, GL_TradeInsulation and GL_TradeMulch material variants, the breaker panel and
--     switch board decals;
--   * a framed whiteboard (TP.whiteboard, TP.writeBoard) and four loose materials (TP.Piles).
-- Every display is built in a frame `f`: its origin is the centre of the display's base (on a shelf
-- or the floor), its LookVector faces the customer and its RightVector runs along the display.
-- Grind Line Test only (the builders that call it assert the place).

local Build = require(script.Parent.Build)

local TP = {}
local V = Vector3.new
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
local PI = math.pi
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function look(c, mat, extra)
	local t = { color = c, finish = { material = mat or Enum.Material.SmoothPlastic } }
	for k, v in extra or {} do t[k] = v end
	return t
end

TP.Look = {
	pvc = look(rgb(242, 242, 238)),
	cpvc = look(rgb(226, 212, 168)),
	copper = look(rgb(198, 118, 70), Enum.Material.Metal, { reflectance = 0.12 }),
	emt = look(rgb(184, 190, 194), Enum.Material.Metal, { reflectance = 0.06 }),
	greyPvc = look(rgb(128, 132, 136)),
	flex = look(rgb(236, 120, 40), Enum.Material.Plastic),
	steel = look(rgb(176, 180, 184), Enum.Material.Metal),
	panel = look(rgb(190, 194, 198), Enum.Material.Metal),
	dark = look(rgb(36, 38, 42)),
	tray = look(rgb(52, 58, 64), Enum.Material.Plastic),
	white = look(rgb(244, 244, 240)),
	slate = look(rgb(59, 70, 78)),
	spool = look(rgb(150, 112, 70), Enum.Material.Wood),
	wood = look(rgb(176, 138, 92), Enum.Material.Wood),
	paper = look(rgb(236, 234, 228), Enum.Material.Plaster),
	strap = look(rgb(30, 30, 32), Enum.Material.Plastic),
	drywall = { color = rgb(255, 255, 255), finish = { material = Enum.Material.Plaster, variant = "GL_TradeDrywall" } },
	insulation = { color = rgb(255, 255, 255), finish = { material = Enum.Material.Plastic, variant = "GL_TradeInsulation" } },
}
TP.Image = { panel = "rbxassetid://112935645043450", switches = "rbxassetid://88377900792976" }
-- the wire on spools: 14/2 white, 12/2 yellow, 10/2 orange, 6/3 black, 12/2 blue (in conduit)
TP.Cable = { rgb(240, 240, 236), rgb(236, 196, 40), rgb(232, 116, 36), rgb(34, 34, 36), rgb(40, 96, 176) }
-- The four loose materials, for TP.pile in builders' yards, landscaping and construction jobs (also
-- ready-made in GrindLineAssets as TradePileSand, TradePileGravel, TradePileMulch, TradePileTopsoil):
-- the look, the shape (sand and gravel slump into smooth cones, mulch and topsoil stay lumpy), a
-- typical height in a 5 x 6.6 bay, and what each is for. Mulch is the hand-drawn GL_TradeMulch wood
-- chips, tinted to a reddish brown (2026-12-16: lighter and redder than the dark, earthy topsoil).
TP.Piles = {
	sand = { look = { color = rgb(216, 196, 154), finish = { material = Enum.Material.Sand } }, shape = "TradePileCone", h = 2.0, use = "Construction and paving" },
	gravel = { look = { color = rgb(160, 156, 148), finish = { material = Enum.Material.Pebble } }, shape = "TradePileCone", h = 2.4, use = "Driveways, pathways and drainage" },
	mulch = { look = { color = rgb(128, 120, 136), finish = { material = Enum.Material.Ground, variant = "GL_TradeMulch" } }, shape = "TradePileMound", h = 2.7, use = "Residential and commercial landscaping" },
	topsoil = { look = { color = rgb(84, 66, 52), finish = { material = Enum.Material.Ground } }, shape = "TradePileMound", h = 2.4, use = "Gardening, planting and lawn installation" },
}

-- A small part: no collision, shadow or touch unless the look asks (collide = true, shadow = true).
local function bit(parent, name, size, cf, lk, shape)
	local p = Build.part(parent, name, size, cf, {
		color = lk.color, finish = lk.finish, reflectance = lk.reflectance, transparency = lk.transparency,
		collide = lk.collide == true, shadow = lk.shadow == true, shape = shape,
	})
	p.CanTouch = false
	return p
end
TP.bit = bit

-- A tube from a to b (world points), d across.
local function tube(parent, name, a, b, d, lk)
	return bit(parent, name, V((b - a).Magnitude, d, d), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, PI / 2, 0), lk, CYL)
end
TP.tube = tube

local function model(parent, name)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

local function decal(part, image)
	local d = Instance.new("Decal")
	d.Texture = image
	d.Face = Enum.NormalId.Front
	d.Parent = part
	return d
end

-- A generated prop from GrindLineAssets, its base centred on frame f, its front (-Z) facing f's
-- LookVector; `fit` scales it so its largest side is that many studs; `turn` is extra yaw.
local ASSETS = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
function TP.prop(parent, kind, f, fit, turn, solid)
	local src = ASSETS and ASSETS:FindFirstChild(kind)
	if not src then
		warn("[TradeProducts] missing asset " .. kind)
		return nil
	end
	local m = src:Clone()
	if fit then
		local _, s0 = m:GetBoundingBox()
		m:ScaleTo(m:GetScale() * fit / math.max(s0.X, s0.Y, s0.Z))
	end
	m:PivotTo(CFrame.new())
	local boxCF, size = m:GetBoundingBox()
	local off = m:GetPivot():ToObjectSpace(boxCF)
	m:PivotTo(f * CFrame.Angles(0, turn or 0, 0) * CFrame.new(0, size.Y / 2, 0) * off:Inverse())
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = solid == true
			d.CanTouch = false
			if not solid then d.CastShadow = false end
		elseif d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	m.Parent = parent
	return m
end

-- n evenly spaced positions along a display `len` long.
local function along(len, n, i)
	return -len / 2 + len * (i + 0.5) / n
end

----------------------------------------------------------------------------------------------------
-- Plumbing
----------------------------------------------------------------------------------------------------
-- One fitting, centred at frame c (facing the customer): "elbow", "tee" or "coupling".
function TP.fitting(parent, c, kind, d, lk)
	local s = d * 1.25 -- the socket
	if kind == "elbow" then
		bit(parent, "Elbow", V(s, s, s), c, lk, BALL)
		tube(parent, "Elbow", c.Position, (c * CFrame.new(0.3, 0, 0)).Position, s, lk)
		tube(parent, "Elbow", c.Position, (c * CFrame.new(0, 0.3, 0)).Position, s, lk)
	elseif kind == "tee" then
		tube(parent, "Tee", (c * CFrame.new(-0.3, 0, 0)).Position, (c * CFrame.new(0.3, 0, 0)).Position, s, lk)
		tube(parent, "Tee", c.Position, (c * CFrame.new(0, 0.3, 0)).Position, s, lk)
	else
		tube(parent, "Coupling", (c * CFrame.new(-0.18, 0, 0)).Position, (c * CFrame.new(0.18, 0, 0)).Position, s * 1.05, lk)
	end
end

-- Fittings in low open trays on a shelf, `len` long and `depth` deep: PVC and copper by default.
function TP.fittings(parent, f, len, depth, kinds)
	local m = model(parent, "Fittings")
	kinds = kinds or { "pvc", "copper", "cpvc" }
	local n = math.max(1, math.floor(len / 1.3))
	local tw = len / n
	local shapes = { "elbow", "tee", "coupling" }
	for i = 0, n - 1 do
		local x = along(len, n, i)
		local lk = TP.Look[kinds[i % #kinds + 1]]
		local d = lk == TP.Look.copper and 0.16 or 0.22
		bit(m, "Tray", V(tw - 0.08, 0.16, depth), f * CFrame.new(x, 0.08, 0), TP.Look.tray)
		for j = 0, 2 do
			local fx = x - tw / 2 + tw * (j + 0.5) / 3
			local back = (j % 2) * 0.22
			TP.fitting(m, f * CFrame.new(fx - 0.1, 0.16 + d * 0.65, -depth / 2 + 0.28 + back), shapes[(i + j) % 3 + 1], d, lk)
		end
	end
	return m
end

-- Faucets on little white display blocks.
function TP.faucets(parent, f, len, n)
	local m = model(parent, "Faucets")
	n = n or math.max(1, math.floor(len / 1.05))
	for i = 0, n - 1 do
		local x = along(len, n, i)
		bit(m, "Block", V(0.72, 0.14, 0.62), f * CFrame.new(x, 0.07, 0), TP.Look.white)
		TP.prop(m, "TradeFaucet", f * CFrame.new(x, 0.14, 0), 1.0, (i % 2 == 0) and 0.35 or -0.35)
	end
	return m
end

-- The kitchen sink display (a cabinet with its sink and faucet), standing on the floor.
function TP.sink(parent, f, fit)
	return TP.prop(parent, "TradeSinkDisplay", f, fit or 2.8, 0, true)
end

-- Pipe lengths standing in a floor bin, w wide and d deep: PVC, CPVC and copper.
function TP.pipeBin(parent, f, w, d, r, kinds)
	local m = model(parent, "PipeBin")
	r = r or Random.new(5)
	kinds = kinds or { "pvc", "pvc", "copper", "cpvc", "pvc", "copper" }
	bit(m, "Bin", V(w, 1.6, d), f * CFrame.new(0, 0.8, 0), look(rgb(59, 70, 78), Enum.Material.Metal, { collide = true, shadow = true }))
	bit(m, "Rim", V(w + 0.08, 0.1, d + 0.08), f * CFrame.new(0, 1.62, 0), TP.Look.steel)
	local cols, rows = math.max(1, math.floor(w / 0.36)), math.max(1, math.floor(d / 0.36))
	local k = 0
	for i = 0, cols - 1 do
		for j = 0, rows - 1 do
			if r:NextNumber() < 0.8 then
				k += 1
				local lk = TP.Look[kinds[k % #kinds + 1]]
				local dia = lk == TP.Look.copper and 0.14 or 0.2
				local base = f * CFrame.new(along(w - 0.2, cols, i), 1.0, along(d - 0.2, rows, j))
				local top = base * CFrame.new(r:NextNumber(-0.12, 0.12), r:NextNumber(4.8, 6.6), r:NextNumber(-0.12, 0.12))
				tube(m, "Pipe", base.Position, top.Position, dia, lk)
			end
		end
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Electrical
----------------------------------------------------------------------------------------------------
-- Wire on spools side by side, their axles along the display.
function TP.cableSpools(parent, f, len, dia, colours)
	local m = model(parent, "CableSpools")
	dia = dia or 1.3
	colours = colours or TP.Cable
	local w = dia * 0.62
	local n = math.max(1, math.floor(len / (w + 0.16)))
	for i = 0, n - 1 do
		local c = f * CFrame.new(along(len, n, i), dia / 2, 0)
		bit(m, "Cable", V(w - 0.1, dia * 0.84, dia * 0.84), c, look(colours[i % #colours + 1], Enum.Material.Plastic), CYL)
		for _, s in { -1, 1 } do bit(m, "Flange", V(0.06, dia, dia), c * CFrame.new(s * (w / 2 - 0.03), 0, 0), TP.Look.spool, CYL) end
		bit(m, "Hub", V(w + 0.04, dia * 0.22, dia * 0.22), c, TP.Look.dark, CYL)
	end
	return m
end

-- Conduit lengths in a low stack along the display (EMT and grey PVC), a coil of orange flex at the end.
function TP.conduit(parent, f, len, depth)
	local m = model(parent, "Conduit")
	local sl = len - 1.3
	local n = math.max(2, math.floor(depth / 0.26))
	for layer = 0, 1 do
		for i = 0, n - 1 - layer do
			local emt = (i + layer) % 2 == 0
			local d = emt and 0.2 or 0.24
			local z = -depth / 2 + 0.14 + i * 0.26 + layer * 0.13
			local y = 0.12 + layer * 0.21
			local a = f * CFrame.new(-len / 2, y, z)
			tube(m, emt and "EMT" or "PVCConduit", a.Position, (a * CFrame.new(sl, 0, 0)).Position, d, emt and TP.Look.emt or TP.Look.greyPvc)
		end
	end
	local cc = f * CFrame.new(len / 2 - 0.6, 0.17, 0)
	bit(m, "Flex", V(0.34, 1.1, 1.1), cc * CFrame.Angles(0, 0, PI / 2), TP.Look.flex, CYL)
	bit(m, "FlexCore", V(0.36, 0.56, 0.56), cc * CFrame.Angles(0, 0, PI / 2), TP.Look.dark, CYL)
	return m
end

-- A breaker panel on show: the box with its dead front (an image) and its door swung open.
function TP.panel(parent, f, w, h, open)
	local m = model(parent, "BreakerPanel")
	w, h = w or 1.0, h or 1.6
	local dp = 0.3
	local box = bit(m, "Panel", V(w, h, dp), f * CFrame.new(0, h / 2, 0), TP.Look.panel)
	decal(box, TP.Image.panel)
	local a = math.rad(open or 120)
	bit(m, "Door", V(w, h, 0.04), f * CFrame.new(-w / 2, h / 2, -dp / 2) * CFrame.Angles(0, a, 0) * CFrame.new(w / 2, 0, -0.03), TP.Look.panel)
	return m
end

-- Breaker panels along a display, doors open.
function TP.panels(parent, f, len, n)
	local m = model(parent, "Panels")
	n = n or math.max(1, math.floor(len / 1.7))
	for i = 0, n - 1 do
		TP.panel(m, f * CFrame.new(along(len, n, i) + 0.25, 0, 0), 1.0, 1.6, 115 + 10 * (i % 2))
	end
	return m
end

-- The switches and outlets board: twelve wall plates with price tags (an image), on a slate board.
function TP.switchBoard(parent, f, w, h)
	w, h = w or 2.0, h or 1.75
	local b = bit(parent, "SwitchBoard", V(w, h, 0.08), f * CFrame.new(0, h / 2, 0), TP.Look.slate)
	decal(b, TP.Image.switches)
	return b
end

----------------------------------------------------------------------------------------------------
-- Tools
----------------------------------------------------------------------------------------------------
-- Cordless drills and circular saws on low risers, side views to the customer.
function TP.powerTools(parent, f, len, n)
	local m = model(parent, "PowerTools")
	n = n or math.max(1, math.floor(len / 1.1))
	for i = 0, n - 1 do
		local x = along(len, n, i)
		bit(m, "Riser", V(0.86, 0.1, 0.7), f * CFrame.new(x, 0.05, 0), TP.Look.slate)
		if i % 2 == 0 then
			TP.prop(m, "TradeDrill", f * CFrame.new(x, 0.1, 0), 0.95, PI / 2 + 0.25)
		else
			TP.prop(m, "TradeCircularSaw", f * CFrame.new(x, 0.1, 0), 0.82, 0.2)
		end
	end
	return m
end

-- Toolboxes, some stacked two high (`high` = the clear height above).
function TP.toolboxes(parent, f, len, high)
	local m = model(parent, "Toolboxes")
	local n = math.max(1, math.floor(len / 1.45))
	for i = 0, n - 1 do
		local x = along(len, n, i)
		local tb = TP.prop(m, "TradeToolbox", f * CFrame.new(x, 0, 0), 1.3, (i % 2 == 0) and 0.04 or -0.05)
		if tb and i % 2 == 0 and (high or 0) >= 1.85 then
			local _, s = tb:GetBoundingBox()
			TP.prop(m, "TradeToolbox", f * CFrame.new(x + 0.05, s.Y, 0), 1.2, -0.06)
		end
	end
	return m
end

-- Hand tools hanging on peg hooks against a pegboard: a row of hammers over a row of wrenches. f's
-- origin is on the pegboard's face at the bottom of the space, `h` high.
function TP.handTools(parent, f, len, h)
	local m = model(parent, "HandTools")
	local function row(kind, n, fit, yTop, turn)
		for i = 0, n - 1 do
			local x = along(len, n, i)
			local hook = f * CFrame.new(x, yTop, 0)
			tube(m, "Hook", hook.Position, (hook * CFrame.new(0, 0.05, -0.32)).Position, 0.04, TP.Look.steel)
			local tool = TP.prop(m, kind, CFrame.new(), fit, 0)
			if tool then
				local _, s = tool:GetBoundingBox()
				tool:PivotTo(hook * CFrame.new(0, -s.Y / 2 - 0.02, -0.12) * CFrame.Angles(0, 0, turn or 0) * tool:GetBoundingBox():ToObjectSpace(tool:GetPivot()))
			end
		end
	end
	local nh = math.max(1, math.floor(len / 0.75))
	row("TradeHammer", nh, math.min(0.8, h * 0.45), h - 0.1, 0)
	row("TradeWrench", math.max(1, math.floor(len / 0.55)), math.min(0.6, h * 0.34), h * 0.44, 0)
	return m
end

----------------------------------------------------------------------------------------------------
-- Stacked stock
----------------------------------------------------------------------------------------------------
-- Drywall on a pallet: bundles of sheets (their edges drawn), each bundle set slightly off the one
-- below, a paper top sheet, a loose sheet askew, two straps. f: the stack's base centre (any yaw);
-- size: the stack's footprint and height (local X long, Y high, Z deep).
function TP.drywall(parent, f, size, r)
	local m = model(parent, "Drywall")
	r = r or Random.new(3)
	local n = math.max(2, math.floor(size.Y / 0.85 + 0.5))
	local bh = size.Y / n
	local top
	for i = 0, n - 1 do
		local dx, dz = r:NextNumber(-0.07, 0.07), r:NextNumber(-0.05, 0.05)
		top = f * CFrame.new(dx, i * bh + bh / 2, dz) * CFrame.Angles(0, r:NextNumber(-0.006, 0.006), 0)
		bit(m, "Bundle", V(size.X - 0.14, bh - 0.02, size.Z - 0.1), top, look(TP.Look.drywall.color, Enum.Material.Plaster, { finish = TP.Look.drywall.finish, collide = true, shadow = true }))
	end
	bit(m, "TopSheet", V(size.X - 0.12, 0.03, size.Z - 0.08), top * CFrame.new(0, bh / 2 + 0.005, 0), TP.Look.paper)
	if r:NextNumber() < 0.7 then
		bit(m, "LooseSheet", V(size.X - 0.3, 0.05, size.Z - 0.2), top * CFrame.new(r:NextNumber(-0.2, 0.2), bh / 2 + 0.05, r:NextNumber(-0.06, 0.06)) * CFrame.Angles(0, r:NextNumber(-0.05, 0.05), 0), TP.Look.paper)
	end
	for _, s in { -0.3, 0.3 } do
		bit(m, "Strap", V(0.08, size.Y + 0.04, size.Z + 0.02), f * CFrame.new(s * size.X, size.Y / 2, 0), TP.Look.strap)
	end
	return m
end

-- Insulation on a pallet: bagged bales in columns and layers, each a little off square.
function TP.insulation(parent, f, size, r)
	local m = model(parent, "Insulation")
	r = r or Random.new(4)
	local cols = math.max(1, math.floor(size.X / 1.7))
	local layers = math.max(1, math.floor(size.Y / 1.15))
	local cw, lh = size.X / cols, size.Y / layers
	for l = 0, layers - 1 do
		for c = 0, cols - 1 do
			local cf = f * CFrame.new(along(size.X, cols, c) + r:NextNumber(-0.05, 0.05), l * lh + lh / 2, r:NextNumber(-0.06, 0.06)) * CFrame.Angles(0, r:NextNumber(-0.035, 0.035), r:NextNumber(-0.012, 0.012))
			bit(m, "Bale", V(cw - 0.06, lh - 0.04, size.Z - r:NextNumber(0.05, 0.2)), cf, { color = TP.Look.insulation.color, finish = TP.Look.insulation.finish, collide = true, shadow = true })
		end
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Landscaping
----------------------------------------------------------------------------------------------------
-- A loose heap (sand, gravel, mulch, soil) in a bay: three broad overlapping mounds (so the ridge
-- wanders), a low fan spilling out of the front, a few flat scatterings at its foot. f: the bay
-- floor's centre, facing the open front; w wide, d deep, h high. `steep` 0 (sand: low and smooth) ..
-- 1 (mulch: higher and lumpier).
function TP.heap(parent, f, w, d, h, lk, r, steep)
	local m = model(parent, "Heap")
	r = r or Random.new(6)
	steep = steep or 0.5
	local function mound(name, sx, sy, sz, x, y, z)
		local p = bit(m, name, V(sx, sy, sz), f * CFrame.new(x, y, z) * CFrame.Angles(0, r:NextNumber(-0.4, 0.4), 0), { color = lk.color, finish = lk.finish, collide = true, shadow = true }, BALL)
		return p
	end
	local hh = h * (0.9 + 0.2 * steep)
	local side = r:NextNumber() < 0.5 and 1 or -1
	local bump = 0.1 + 0.2 * steep -- how far the side mounds stand apart from the main one
	mound("Mound", w * 0.94, hh * 2, d * 0.76, r:NextNumber(-0.15, 0.15), 0, d * 0.06)
	mound("Mound", w * 0.72, hh * 2 * r:NextNumber(0.84, 0.94), d * 0.6, side * w * bump, 0, d * 0.2)
	mound("Mound", w * 0.78, hh * 2 * r:NextNumber(0.62, 0.74), d * 0.62, -side * w * bump * 0.8, 0, -d * 0.16)
	mound("Spill", w * 0.98, 0.7 + 0.3 * (1 - steep), d * 0.56, r:NextNumber(-0.25, 0.25), 0, -d * 0.36)
	for k = 1, 2 + math.floor(steep * 2 + 0.5) do
		local s = r:NextNumber(0.6, 1.1)
		mound("Scatter", s * 1.5, s * 0.3, s, r:NextNumber(-w * 0.38, w * 0.38), 0, -d * r:NextNumber(0.5, 0.62))
	end
	return m
end

-- A loose heap from a generated pile shape, in the game's own materials (its baked texture removed):
-- TradePileCone slumps into a smooth cone (sand, gravel), TradePileMound stays lumpy (mulch, soil).
-- One solid mesh part, so it can be walked on. f: the bay floor's centre, facing the open front;
-- w wide, d deep, h high; `quarter` turns the shape 0-3 quarter turns so neighbours don't match.
-- Falls back to TP.heap's parts if the shape is missing.
function TP.pile(parent, f, w, d, h, lk, kind, quarter)
	local src = ASSETS and ASSETS:FindFirstChild(kind)
	if not src then
		warn("[TradeProducts] missing asset " .. kind)
		return TP.heap(parent, f, w, d, h, lk)
	end
	quarter = quarter or 0
	local p = src:Clone()
	p.Name = "Heap"
	p.Size = quarter % 2 == 0 and V(w, h, d) or V(d, h, w)
	p.CFrame = f * CFrame.new(0, h / 2, 0) * CFrame.Angles(0, quarter * PI / 2, 0)
	p.Color = lk.color
	p.Material = lk.finish.material
	p.MaterialVariant = lk.finish.variant or ""
	p.Anchored, p.CanCollide, p.CanTouch, p.CastShadow = true, true, false, true
	p.Parent = parent
	return p
end

-- A framed commercial whiteboard for a wall: white board, thin charcoal anodised-aluminium frame, a
-- marker tray with two markers and an eraser (9 small parts), and sharp lettering: a bold title, a
-- rule, then one bulleted entry per line, left-aligned on a fixed grid, at one size (shrunk only if
-- the longest entry would not fit). f: the centre of the board's back on the wall face, LookVector
-- out of the wall. Use it for order boards, supplier orders, delivery assignments, job lists.
-- TP.writeBoard rewrites the lettering in place, so a later live feed only has to call it; the
-- current title and entries are kept as the model's Title, EntryCount and Entry1, Entry2 ...
-- attributes (each cut to 50 characters, the most Roblox takes in an attribute's text since
-- 2026-12-19; the lettering itself is never cut).
TP.BoardFont = {
	title = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
	entry = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium),
}
local BOARD_PPS = 100 -- lettering pixels per stud: sharp up close

function TP.writeBoard(model, title, entries)
	local board = model:FindFirstChild("Board")
	if not board then return end
	local old = board:FindFirstChild("Lettering")
	local keep = old and old.MaxDistance or 0 -- its draw distance (SignDistance), kept on a rewrite
	if old then old:Destroy() end
	local function fit(s) -- the longest start of s, whole characters, within 50 bytes
		if #s <= 50 then return s end
		local last = 0
		for pos, cp in utf8.codes(s) do
			local e = pos + #utf8.char(cp) - 1
			if e > 50 then break end
			last = e
		end
		return s:sub(1, last)
	end
	model:SetAttribute("Title", fit(title))
	model:SetAttribute("Entries", nil) -- (one joined text, before 2026-12-19)
	for i = 1, math.max(#entries, model:GetAttribute("EntryCount") or 0) do
		model:SetAttribute("Entry" .. i, entries[i] and fit(entries[i]) or nil)
	end
	model:SetAttribute("EntryCount", #entries)
	local W, H = board.Size.X * BOARD_PPS, board.Size.Y * BOARD_PPS
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Lettering"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = BOARD_PPS
	gui.LightInfluence = 0.5
	-- the type, in pixels: a title 0.11 of the board's height (at most 34), entries 0.75 of that
	local PAD = math.floor(H * 0.08)
	local tSize = math.min(34, math.floor(H * 0.11))
	local eSize = math.floor(tSize * 0.75)
	local step = math.floor(eSize * 1.55)
	local TS = game:GetService("TextService")
	local function width(text, size, font)
		local ok, v = pcall(function()
			local p = Instance.new("GetTextBoundsParams")
			p.Text, p.Font, p.Size, p.Width = text, font, size, 100000
			return TS:GetTextBoundsAsync(p).X
		end)
		return ok and v or #text * size * 0.55
	end
	local bullet = "\u{2022}  "
	local widest = 0
	for _, e in entries do widest = math.max(widest, width(bullet .. e, eSize, TP.BoardFont.entry)) end
	while eSize > 10 and widest > W - 2 * PAD do -- shrink every entry together, never wrap
		widest = widest * (eSize - 1) / eSize
		eSize -= 1
		step = math.floor(eSize * 1.55)
	end
	local function label(text, x, y, w, h, size, font, colour)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position = UDim2.fromOffset(x, y)
		l.Size = UDim2.fromOffset(w, h)
		l.FontFace = font
		l.TextSize = size
		l.TextScaled = false
		l.TextWrapped = false
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = colour
		l.Text = text
		l.Parent = gui
		return l
	end
	local INK, TEXT = rgb(34, 38, 44), rgb(48, 56, 68) -- charcoal title, slate entries
	label(title, PAD, PAD, W - 2 * PAD, tSize + 4, tSize, TP.BoardFont.title, INK)
	local rule = Instance.new("Frame")
	rule.BackgroundColor3 = rgb(150, 156, 164)
	rule.BorderSizePixel = 0
	rule.Position = UDim2.fromOffset(PAD, PAD + tSize + 10)
	rule.Size = UDim2.fromOffset(W - 2 * PAD, 2)
	rule.Parent = gui
	local y = PAD + tSize + 24
	for _, e in entries do
		if y + step > H - PAD then break end -- more entries than fit: the board shows what fits
		label(bullet .. e, PAD, y, W - 2 * PAD, step, eSize, TP.BoardFont.entry, TEXT)
		y += step
	end
	gui.Parent = board
	-- stop drawing the lettering once it is too small to read (SignDistance), as everywhere in Westbridge;
	-- the title's size sets the distance, so a rewritten board keeps the one it had
	if keep > 0 then
		gui.MaxDistance = keep
	else
		local okSD, SD = pcall(require, script.Parent:FindFirstChild("SignDistance"))
		if okSD and SD then SD.apply(gui) end
	end
	return gui
end

function TP.whiteboard(parent, name, f, w, h, title, entries)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	local FW, FD = 0.08, 0.07 -- the frame's face width and depth
	local frame = look(rgb(70, 74, 80), Enum.Material.Metal, { reflectance = 0.04 })
	local white = look(rgb(250, 250, 248), Enum.Material.SmoothPlastic, { reflectance = 0.03 })
	-- (f's LookVector is out of the wall: local -Z)
	bit(m, "Board", V(w - 2 * FW + 0.02, h - 2 * FW + 0.02, 0.04), f * CFrame.new(0, 0, -0.02), white)
	bit(m, "Frame", V(w, FW, FD), f * CFrame.new(0, h / 2 - FW / 2, -FD / 2), frame)
	bit(m, "Frame", V(w, FW, FD), f * CFrame.new(0, -h / 2 + FW / 2, -FD / 2), frame)
	bit(m, "Frame", V(FW, h - 2 * FW, FD), f * CFrame.new(-w / 2 + FW / 2, 0, -FD / 2), frame)
	bit(m, "Frame", V(FW, h - 2 * FW, FD), f * CFrame.new(w / 2 - FW / 2, 0, -FD / 2), frame)
	local ty = -h / 2 - 0.03
	bit(m, "Tray", V(math.min(w * 0.45, 2.4), 0.05, 0.2), f * CFrame.new(-w * 0.18, ty, -0.1), frame)
	bit(m, "Marker", V(0.36, 0.06, 0.06), f * CFrame.new(-w * 0.18 - 0.35, ty + 0.055, -0.12), look(rgb(28, 70, 160)), CYL)
	bit(m, "Marker", V(0.36, 0.06, 0.06), f * CFrame.new(-w * 0.18 + 0.05, ty + 0.055, -0.12), look(rgb(30, 30, 32)), CYL)
	bit(m, "Eraser", V(0.34, 0.09, 0.13), f * CFrame.new(-w * 0.18 + 0.5, ty + 0.07, -0.1), look(rgb(60, 64, 70), Enum.Material.Fabric))
	TP.writeBoard(m, title, entries)
	return m
end

return TP
