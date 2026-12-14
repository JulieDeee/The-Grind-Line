-- Generates the Maplewood greybox map as Rojo model files in map/.
-- (2026-12-14) Rojo no longer syncs these into Workspace.Map: the saved place is the source of truth
-- (its trees are MeshParts this generator doesn't make). Bring a regenerated section in by hand
-- with Insert from File; never TreeLine or Trees. See README.md, "Map".
--
--   lune run tools/build-map            -- all sections
--   lune run tools/build-map Roads      -- one section
--   lune run tools/build-map check      -- walk-distance report only
--
-- Coordinates: studs, Y up, ground top at Y = 0. North is -Z (toward the skyline).
-- Main Street runs east-west along Z = 0, Maple Ave runs north-south along X = 0.
-- Job sites are parts with a "JobType" attribute (LawnMowing / Gardening / CarWash).

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local MaplewoodLots = require("../src/kit/MaplewoodLots")

local Instance = roblox.Instance
local Vector3 = roblox.Vector3
local CFrame = roblox.CFrame
local Color3 = roblox.Color3
local Enum = roblox.Enum
local Vector2 = roblox.Vector2
local UDim2 = roblox.UDim2
local Font = roblox.Font

local OUT_DIR = process.env.MAP_DIR or "map" -- MAP_DIR: write somewhere else for testing
local WALK_SPEED = 16 -- Roblox default studs per second
local MAX_WALK_SECONDS = 25
local GRASS_AREA = 248 -- half-size of the terrain-grass area; a multiple of 4 (terrain voxel size)
local GRASS_CELL = 4 -- one terrain voxel

----------------------------------------------------------------------------------------------------
-- Palette: muted, real-world colors. Realism comes mostly from Lighting (Future + Atmosphere,
-- see default.project.json) plus Roblox's PBR materials, so every surface names a material.
----------------------------------------------------------------------------------------------------
local COLORS = {
	Grass = Color3.fromRGB(96, 138, 66),
	TallGrass = Color3.fromRGB(82, 122, 54),
	ParkGrass = Color3.fromRGB(92, 134, 62),
	Road = Color3.fromRGB(128, 128, 130), -- tints the GL_Asphalt texture (dark on its own)
	Sidewalk = Color3.fromRGB(163, 167, 174),
	Dash = Color3.fromRGB(214, 176, 62),
	Crosswalk = Color3.fromRGB(225, 225, 220),
	Driveway = Color3.fromRGB(176, 174, 168),
	Soil = Color3.fromRGB(84, 60, 42),
	Water = Color3.fromRGB(52, 88, 96),
	Trunk = Color3.fromRGB(86, 68, 54),
	BirchBark = Color3.fromRGB(222, 218, 208),
	Leaves = Color3.fromRGB(70, 104, 48),
	LeavesDark = Color3.fromRGB(52, 84, 38),
	LeavesLight = Color3.fromRGB(98, 128, 60),
	White = Color3.fromRGB(236, 234, 228),
	Navy = Color3.fromRGB(38, 42, 48), -- used as charcoal / dark metal
	Emerald = Color3.fromRGB(30, 86, 62), -- deep green (street signs, trims)
	Gold = Color3.fromRGB(156, 118, 66), -- muted mustard (rug)
	Wood = Color3.fromRGB(150, 112, 76),
	Gravel = Color3.fromRGB(168, 154, 128),
	Glass = Color3.fromRGB(58, 72, 82), -- reflective glass on solid walls
	ClearGlass = Color3.fromRGB(170, 190, 200), -- see-through windows
	RoofA = Color3.fromRGB(60, 60, 62),
	RoofB = Color3.fromRGB(92, 72, 60),
	Trim = Color3.fromRGB(238, 236, 230),
	AptWall = Color3.fromRGB(214, 204, 188),
	Foundation = Color3.fromRGB(140, 138, 132),
	Brick = Color3.fromRGB(128, 70, 54),
	Knob = Color3.fromRGB(176, 140, 78),
	Coping = Color3.fromRGB(120, 118, 112),
	AwningGreen = Color3.fromRGB(36, 78, 58),
	AwningRed = Color3.fromRGB(108, 40, 40),
	AwningNavy = Color3.fromRGB(42, 50, 66),
}

-- Shutter / front-door accent per house
local ACCENTS = {
	Color3.fromRGB(36, 50, 72), -- navy
	Color3.fromRGB(38, 66, 48), -- hunter green
	Color3.fromRGB(100, 36, 34), -- oxblood
	Color3.fromRGB(84, 94, 100), -- slate
}

-- Exterior finish per house: siding, brick or stucco
local HOUSE_FINISHES = {
	{ color = Color3.fromRGB(224, 218, 204), material = Enum.Material.WoodPlanks },
	{ color = Color3.fromRGB(128, 70, 54), material = Enum.Material.Brick },
	{ color = Color3.fromRGB(170, 180, 182), material = Enum.Material.WoodPlanks },
	{ color = Color3.fromRGB(206, 196, 174), material = Enum.Material.Plaster },
	{ color = Color3.fromRGB(150, 160, 142), material = Enum.Material.WoodPlanks },
	{ color = Color3.fromRGB(140, 82, 62), material = Enum.Material.Brick },
	{ color = Color3.fromRGB(232, 230, 224), material = Enum.Material.WoodPlanks },
	{ color = Color3.fromRGB(192, 176, 152), material = Enum.Material.Plaster },
}

----------------------------------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------------------------------
type Props = { [string]: any }

local function new(className: string, parent: any?, props: Props?): any
	local inst = Instance.new(className)
	for k, v in props or {} do
		inst[k] = v
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

local function basePart(
	className: string,
	parent: any,
	name: string,
	size: any,
	cf: any,
	color: any,
	material: any?
)
	local p = new(className, parent, {
		Name = name,
		Anchored = true,
		Size = size,
		CFrame = cf,
		Color = color,
		Material = material or Enum.Material.SmoothPlastic,
		TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth,
	})
	return p
end

-- Axis-aligned box from min/max corners: {x, y, z}.
local function box(
	parent: any,
	name: string,
	min: { number },
	max: { number },
	color: any,
	material: any?
): any
	local size = Vector3.new(max[1] - min[1], max[2] - min[2], max[3] - min[3])
	local center = CFrame.new((min[1] + max[1]) / 2, (min[2] + max[2]) / 2, (min[3] + max[3]) / 2)
	return basePart("Part", parent, name, size, center, color, material)
end

-- A ramp so paving meets a raised sidewalk (or drops to the street) without a step: a wedge from
-- `low` up to `high`, lying along `axis` ("x" or "z") from `loAt` (its low end) to `hiAt` (its high
-- end), and from a0 to a1 across. Its bottom is at `low`.
local function ramp(
	parent: any,
	name: string,
	axis: string,
	a0: number,
	a1: number,
	hiAt: number,
	loAt: number,
	low: number,
	high: number,
	color: any,
	material: any?
): any
	local len, mid, y = math.abs(hiAt - loAt), (hiAt + loAt) / 2, (low + high) / 2
	-- a wedge is high at its local +Z end
	local cf
	if axis == "z" then
		cf = CFrame.new((a0 + a1) / 2, y, mid) * CFrame.Angles(0, if hiAt > loAt then 0 else math.pi, 0)
	else
		cf = CFrame.new(mid, y, (a0 + a1) / 2)
			* CFrame.Angles(0, if hiAt > loAt then math.pi / 2 else -math.pi / 2, 0)
	end
	return basePart("WedgePart", parent, name, Vector3.new(a1 - a0, high - low, len), cf, color, material)
end

local function model(parent: any?, name: string, attributes: Props?): any
	local m = new("Model", parent, { Name = name })
	for k, v in attributes or {} do
		m:SetAttribute(k, v)
	end
	return m
end

local function folder(parent: any?, name: string): any
	return new("Folder", parent, { Name = name })
end

local function noCollide(p: any): any
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	return p
end

-- Upright cylinder (Roblox cylinders lie along X, so rotate 90 degrees about Z).
local function cylinder(
	parent: any,
	name: string,
	x: number,
	z: number,
	y0: number,
	height: number,
	diameter: number,
	color: any,
	material: any?
)
	local cf = CFrame.new(x, y0 + height / 2, z) * CFrame.Angles(0, 0, math.rad(90))
	local p = basePart("Part", parent, name, Vector3.new(height, diameter, diameter), cf, color, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function ball(parent: any, name: string, x: number, y: number, z: number, diameter: number, color: any)
	local p =
		basePart("Part", parent, name, Vector3.new(diameter, diameter, diameter), CFrame.new(x, y, z), color)
	p.Shape = Enum.PartType.Ball
	return p
end

-- Sign text on one face of a part. Face "Front" is the part's -Z side.
local function sign(p: any, text: string, face: string, textColor: any?, bg: any?)
	local gui = new("SurfaceGui", p, {
		Name = "Sign",
		Face = Enum.NormalId[face],
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = 40,
		LightInfluence = 0,
	})
	new("TextLabel", gui, {
		Name = "Text",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = if bg then 0 else 1,
		BackgroundColor3 = bg or Color3.new(1, 1, 1),
		Text = text,
		TextScaled = true,
		TextColor3 = textColor or COLORS.Navy,
		FontFace = Font.fromEnum(Enum.Font.BuilderSansBold),
	})
	return gui
end

-- Deterministic pseudo-random numbers seeded by position, so trees vary but rebuild identically.
local function rng(seedA: number, seedB: number): (lo: number, hi: number) -> number
	local state = math.floor(math.abs(seedA * 7919 + seedB * 104729 + 12345)) % 2147483646 + 1
	return function(lo: number, hi: number): number
		state = (state * 16807) % 2147483647
		return lo + (state / 2147483647) * (hi - lo)
	end
end

-- A cylinder limb from a start point: yaw turns it around Y, tilt raises it from horizontal.
-- Returns the part and the limb's end point.
local function limb(
	parent: any,
	name: string,
	start: any,
	yaw: number,
	tilt: number,
	length: number,
	diameter: number,
	color: any
)
	local dir = Vector3.new(math.cos(yaw) * math.cos(tilt), math.sin(tilt), -math.sin(yaw) * math.cos(tilt))
	local mid = start + dir * (length / 2)
	local cf = CFrame.new(mid.X, mid.Y, mid.Z) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, tilt)
	local p =
		basePart("Part", parent, name, Vector3.new(length, diameter, diameter), cf, color, Enum.Material.Wood)
	p.Shape = Enum.PartType.Cylinder
	return p, start + dir * length
end

----------------------------------------------------------------------------------------------------
-- Mesh trees. tools/build-trees grows the meshes (assets/trees/*.obj); once they're imported into
-- Studio and their IDs saved with tools/import-tree-ids, every tree uses them. Until then the
-- part-built trees below are used. Each piece is a Part + SpecialMesh rather than a MeshPart,
-- because Rojo can live-sync SpecialMesh.MeshId but not MeshPart.MeshId.
----------------------------------------------------------------------------------------------------
local TREE_BOUNDS = serde.decode("json", fs.readFile("assets/trees/bounds.json"))
local TREE_IDS_FILE = process.env.TREE_IDS or "assets/trees/mesh-ids.json"
local TREE_IDS = if fs.isFile(TREE_IDS_FILE) then serde.decode("json", fs.readFile(TREE_IDS_FILE)) else nil
local MESH_TREE_SCALE = 0.8 -- in-game size relative to the generated mesh at scale 1

-- Color per species and piece. SpecialMeshes render plain (no material texture), so color does the work.
local TREE_LOOK = {
	Maple = {
		Bark = Color3.fromRGB(78, 62, 50),
		LeavesSun = Color3.fromRGB(96, 128, 58),
		LeavesShade = Color3.fromRGB(60, 92, 42),
	},
	Oak = {
		Bark = Color3.fromRGB(86, 74, 62),
		LeavesSun = Color3.fromRGB(86, 116, 54),
		LeavesShade = Color3.fromRGB(52, 82, 40),
	},
	Birch = {
		Bark = Color3.fromRGB(226, 222, 212),
		BarkMarks = Color3.fromRGB(44, 42, 40),
		LeavesSun = Color3.fromRGB(122, 150, 68),
		LeavesShade = Color3.fromRGB(82, 112, 50),
	},
	Pine = {
		Bark = Color3.fromRGB(80, 60, 46),
		LeavesSun = Color3.fromRGB(52, 86, 56),
		LeavesShade = Color3.fromRGB(32, 58, 40),
	},
}

local function shiftColor(c: any, amount: number): any
	return Color3.new(
		math.clamp(c.R + amount, 0, 1),
		math.clamp(c.G + amount, 0, 1),
		math.clamp(c.B + amount, 0, 1)
	)
end

-- Species for a tree spot. kind: "Birch" (narrow spots), "Woods" (tree line; includes pines),
-- or nil for a yard/street mix of maples, oaks and birches.
local function pickSpecies(r: (number, number) -> number, kind: string?): string
	local roll = r(0, 1)
	if kind == "Birch" then
		return "Birch"
	elseif kind == "Woods" then
		return if roll < 0.45
			then "Pine"
			elseif roll < 0.65 then "Oak"
			elseif roll < 0.85 then "Maple"
			else "Birch"
	end
	return if roll < 0.4 then "Maple" elseif roll < 0.78 then "Oak" else "Birch"
end

local function meshTree(parent: any, x: number, z: number, scale: number, species: string)
	local r = rng(x * 3 + 1, z * 5 + 2)
	local m = model(parent, "Tree", { Kind = species })
	local k = scale * MESH_TREE_SCALE * r(0.92, 1.08)
	local base = CFrame.new(x, 0, z) * CFrame.Angles(0, r(0, math.pi * 2), 0)
	local tint = r(-0.035, 0.035)
	local look = TREE_LOOK[species]
	for group, b in TREE_BOUNDS[species].groups do
		local entry = TREE_IDS[species] and TREE_IDS[species][group]
		if entry then
			-- Where the piece sits in the uploaded tree. Uploading a .glb turns the whole tree half a turn,
			-- so mesh-ids.json records each piece's measured center; older files fall back to the OBJ's.
			local c = entry.center or b.center
			local p = basePart(
				"Part",
				m,
				group,
				Vector3.new(b.size[1], b.size[2], b.size[3]) * k,
				base * CFrame.new(c[1] * k, c[2] * k, c[3] * k),
				if group == "BarkMarks" then look[group] else shiftColor(look[group], tint)
			)
			noCollide(p)
			new("SpecialMesh", p, {
				MeshType = Enum.MeshType.FileMesh,
				MeshId = `rbxassetid://{entry.id}`,
				-- A SpecialMesh draws the mesh at its uploaded size times Scale, and the uploaded size is
				-- nativeScale times the OBJ size, so divide to get k times the OBJ size.
				Scale = Vector3.new(1, 1, 1) * (k / entry.nativeScale),
			})
		end
	end
	-- The mesh pieces don't collide; an invisible post stops players walking through the trunk.
	local trunk = cylinder(
		m,
		"TrunkCollider",
		x,
		z,
		0,
		8,
		TREE_BOUNDS[species].trunkRadius * 2 * k,
		look.Bark,
		Enum.Material.Wood
	)
	trunk.Transparency = 1
	trunk.CanQuery = false
	trunk.CastShadow = false
	return m
end

-- Natural-looking tree from parts: tapered trunk, angled branches, and a canopy of overlapping
-- leaf clusters in three greens. Used until the mesh trees are imported (see meshTree above).
-- kind = "Birch", "Woods" (tree line) or nil (yard/street mix).
local function tree(parent: any, x: number, z: number, scale: number?, kind: string?)
	local s = scale or 1
	local r = rng(x, z)
	if TREE_IDS then
		return meshTree(parent, x, z, s, pickSpecies(r, kind))
	end
	local k = if kind == "Birch" then "Birch" elseif r(0, 1) < 0.22 then "Birch" else "Broadleaf"
	local birch = k == "Birch"
	local m = model(parent, "Tree", { Kind = k })
	local bark = if birch then COLORS.BirchBark else COLORS.Trunk

	-- Trunk: three tapering segments with a slight lean
	local height = (if birch then 13 else 9) * s * r(0.85, 1.15)
	local diameter = (if birch then 1.2 else 2.3) * s
	local leanYaw, leanTilt = r(0, math.pi * 2), math.rad(90 - r(0, 6))
	local point = Vector3.new(x, 0, z)
	for i = 1, 3 do
		local _, top = limb(
			m,
			"Trunk",
			point,
			leanYaw,
			leanTilt,
			height / 3 + 0.3,
			diameter * (1 - (i - 1) * 0.18),
			bark
		)
		point = top - Vector3.new(0, 0.3, 0)
	end
	local top = point

	-- Branches
	local ends = {}
	local branches = if birch then 3 else math.floor(r(4, 6))
	for i = 1, branches do
		local h = height * r(0.55, 0.9)
		local start = Vector3.new(x + (top.X - x) * h / height, h, z + (top.Z - z) * h / height)
		local yaw = (i / branches) * math.pi * 2 + r(-0.5, 0.5)
		local _, tip = limb(
			m,
			"Branch",
			start,
			yaw,
			math.rad(r(30, 55)),
			(if birch then 3 else 4.5) * s * r(0.8, 1.2),
			diameter * 0.35,
			bark
		)
		table.insert(ends, tip)
	end

	-- Canopy: clusters around the crown and at each branch tip
	local radius = (if birch then 4.2 else 6.5) * s
	local center = top + Vector3.new(0, radius * 0.35, 0)
	local greens = { COLORS.Leaves, COLORS.LeavesDark, COLORS.LeavesLight, COLORS.Leaves }
	local function cluster(pos, size)
		local leaf = ball(m, "Leaves", pos.X, pos.Y, pos.Z, size, greens[math.floor(r(1, #greens + 0.999))])
		leaf.Material = Enum.Material.LeafyGrass
		return leaf
	end
	cluster(center, radius * 1.3)
	for _ = 1, (if birch then 5 else 7) do
		local a = r(0, math.pi * 2)
		local d = radius * r(0.3, 0.75)
		cluster(
			center + Vector3.new(math.cos(a) * d, r(-0.4, 0.5) * radius, math.sin(a) * d),
			radius * r(0.7, 1.05)
		)
	end
	for _, tip in ends do
		cluster(tip + Vector3.new(0, radius * 0.15, 0), radius * r(0.6, 0.9))
	end
	return m
end
----------------------------------------------------------------------------------------------------
-- Trim helpers. All of these are for walls whose surface faces along Z.
--   zFace = Z of the wall surface, out = -1 if the trim sticks out toward -Z, +1 toward +Z.
----------------------------------------------------------------------------------------------------
local function zSpan(zFace: number, out: number, depth: number): (number, number)
	local a, b = zFace, zFace + out * depth
	return math.min(a, b), math.max(a, b)
end

type CasingOpts = { width: number?, depth: number?, sill: boolean?, apron: boolean?, color: any? }

-- Casing around an opening x0..x1, y0..y1. Doors: no sill (casing runs to the floor).
-- Windows: sill = true adds a projecting sill and (optionally) an apron under it.
local function casing(
	parent: any,
	x0: number,
	x1: number,
	y0: number,
	y1: number,
	zFace: number,
	out: number,
	opts: CasingOpts?
)
	local o = opts or {}
	local w = o.width or 0.7
	local d = o.depth or 0.3
	local color = o.color or COLORS.Trim
	local za, zb = zSpan(zFace, out, d)
	local m = folder(parent, "Casing")
	box(m, "Left", { x0 - w, y0, za }, { x0, y1, zb }, color)
	box(m, "Right", { x1, y0, za }, { x1 + w, y1, zb }, color)
	local ha, hb = zSpan(zFace, out, d + 0.15)
	box(m, "Head", { x0 - w - 0.25, y1, ha }, { x1 + w + 0.25, y1 + w + 0.15, hb }, color)
	box(
		m,
		"HeadCap",
		{ x0 - w - 0.45, y1 + w + 0.15, ha },
		{ x1 + w + 0.45, y1 + w + 0.4, hb + (if out > 0 then 0.15 else 0) },
		color
	)
	if o.sill then
		local sa, sb = zSpan(zFace, out, d + 0.5)
		box(m, "Sill", { x0 - w - 0.35, y0 - 0.35, sa }, { x1 + w + 0.35, y0, sb }, color)
		if o.apron then
			box(m, "Apron", { x0 - w, y0 - 1.3, za }, { x1 + w, y0 - 0.35, zb }, color)
		end
	end
	return m
end

-- Glass pane with a cross of muntins, set on a wall surface.
local function glassPane(
	parent: any,
	x0: number,
	x1: number,
	y0: number,
	y1: number,
	zFace: number,
	out: number,
	transparency: number?
)
	local ga, gb = zSpan(zFace, out, 0.1)
	local clear = (transparency or 0) > 0.3
	local g = box(
		parent,
		"Glass",
		{ x0, y0, ga },
		{ x1, y1, gb },
		if clear then COLORS.ClearGlass else COLORS.Glass,
		Enum.Material.Glass
	)
	g.Transparency = transparency or 0
	g.Reflectance = if clear then 0.05 else 0.2
	local ma, mb = zSpan(zFace, out, 0.2)
	local mx, my = (x0 + x1) / 2, (y0 + y1) / 2
	box(parent, "Muntin", { mx - 0.12, y0, ma }, { mx + 0.12, y1, mb }, COLORS.Trim)
	box(parent, "Muntin", { x0, my - 0.12, ma }, { x1, my + 0.12, mb }, COLORS.Trim)
	return g
end

-- A complete framed window on a solid wall: glass, muntins, casing with sill, optional shutters.
local function framedWindow(
	parent: any,
	x0: number,
	x1: number,
	y0: number,
	y1: number,
	zFace: number,
	out: number,
	shutterColor: any?
)
	local m = model(parent, "Window")
	glassPane(m, x0, x1, y0, y1, zFace, out)
	casing(m, x0, x1, y0, y1, zFace, out, { sill = true, apron = true })
	if shutterColor then
		local sa, sb = zSpan(zFace, out, 0.25)
		local sw = (x1 - x0) * 0.42
		for _, s in { { x0 - 0.7 - 0.3 - sw, x0 - 1.0 }, { x1 + 1.0, x1 + 1.0 + sw } } do
			local sh = box(m, "Shutter", { s[1], y0 - 0.2, sa }, { s[2], y1 + 0.2, sb }, shutterColor)
			-- louver lines
			for i = 1, 5 do
				local ly = y0 + (y1 - y0) * i / 6
				local la, lb = zSpan(zFace, out, 0.32)
				box(m, "Louver", { s[1] + 0.25, ly - 0.06, la }, { s[2] - 0.25, ly + 0.06, lb }, shutterColor)
			end
			sh.Name = "Shutter"
		end
	end
	return m
end

-- Panelled front door with casing and a knob.
local function frontDoor(
	parent: any,
	x0: number,
	x1: number,
	y0: number,
	y1: number,
	zFace: number,
	out: number,
	color: any
)
	local m = model(parent, "FrontDoor")
	local da, db = zSpan(zFace, out, 0.15)
	box(m, "Slab", { x0, y0, da }, { x1, y1, db }, color)
	local pa, pb = zSpan(zFace, out, 0.25)
	local inset = 0.6
	local midY = y0 + (y1 - y0) * 0.45
	box(m, "PanelLow", { x0 + inset, y0 + 0.8, pa }, { x1 - inset, midY - 0.4, pb }, color)
	local top = box(
		m,
		"Lite",
		{ x0 + inset, midY + 0.4, pa },
		{ x1 - inset, y1 - 0.8, pb },
		COLORS.Glass,
		Enum.Material.Glass
	)
	top.Reflectance = 0.2
	local ka, kb = zSpan(zFace, out, 0.5)
	box(m, "Knob", { x1 - 1.0, y0 + 3.4, ka }, { x1 - 0.6, y0 + 3.8, kb }, COLORS.Knob, Enum.Material.Metal)
	casing(m, x0, x1, y0, y1, zFace, out, { width = 0.8 })
	return m
end

----------------------------------------------------------------------------------------------------
-- Layout constants
----------------------------------------------------------------------------------------------------
local HALF = 232 -- playable area is -232..232 on X and Z (deepened from 200 for full-size houses with backyards)
local ROAD_HALF = 14 -- main roads are 28 wide
local WALK = 8 -- sidewalk width
local CURB = 0.8 -- sidewalk height
local BIRCH_Z = 126 -- Birch Ct center line (Oak Ln lots are 86 deep, Birch Ct lots 88)
local BIRCH_HALF = 10

local LOT_W = 64
local LOT_CENTERS_X = { -126, -54, 54, 126 }
local OAK_FRONT_Z = ROAD_HALF + WALK -- 22
local BIRCH_FRONT_Z = BIRCH_Z + BIRCH_HALF + WALK -- 128

-- The studio floor sits 1.6 above the plaza, three steps up (the building is in src/kit/Apartment.luau).
-- The ground floor is split down the middle (PARTY_X): studio 1A, the player's, on the west and 2A,
-- Mr. Davis's, on the east, the same studio mirrored, so their front doors are side by side.
local APT = { minX = -98, maxX = -42, minZ = -62, maxZ = -26, height = 15.6, floor = 2.4 }
local PARTY_X = -70 -- the wall between 1A and 2A (0.5 thick, built by the kit)
local DOOR = { x = -74, z = APT.maxZ, w = 4.2, h = 8.4 } -- 1A's front door, faces the road (south)
local DOOR_2A = { x = -66, z = APT.maxZ, w = 4.2, h = 8.4 } -- 2A's, beside it
local SPAWN = { x = -83, z = -51 }

-- The houses themselves are built in Studio from the kit (src/kit/Maplewood.luau) and saved in the
-- place. The map keeps each lot's job sites (lawn, beds, driveway, parked car), the front walk and the
-- mailbox. Set this to true to bring back the old code-built greybox houses.
local GREYBOX_HOUSES = false
-- The shops are built in Studio from the kit too (src/kit/MainStreet.luau -> Workspace.MainStreet).
-- With this off the map keeps the plaza and an invisible ShopId marker on each shop's site.
local GREYBOX_SHOPS = false
-- The apartment building (walls, windows, roof, porch, sign) is built in Studio from the kit too
-- (src/kit/Apartment.luau -> Workspace.Apartment). With this off the map keeps only the plaza and
-- the studio inside: floor, trim, furniture, furniture slots, light and spawn.
local GREYBOX_APARTMENT = false
-- Maplewood Park (paths, fountain, beds, trees, benches, lamps, gazebo, sign) is built in Studio from
-- the kit too (src/kit/Park.luau -> Workspace.Park). With this off the map keeps only the lawn.
local GREYBOX_PARK = false
-- The distant city is built in Studio from the kit too (src/kit/Skyline.luau -> Workspace.Skyline).
-- With this off the map's Skyline folder is empty.
local GREYBOX_SKYLINE = false
-- The Community Center (brick hall facing Maple Ave, its lawn, flagpole and sign) is built in Studio
-- from the kit too (src/kit/CommunityCenter.luau -> Workspace.CommunityCenter). With this off the
-- map keeps only the path from Main Street, which ends at the center's south walk.
local GREYBOX_COMMUNITY_CENTER = false

----------------------------------------------------------------------------------------------------
-- Sections
----------------------------------------------------------------------------------------------------
local sections = {}
local sectionOrder = {}
local function section(name: string, build: () -> any)
	sections[name] = build
	table.insert(sectionOrder, name)
end

section("Ground", function()
	local root = folder(nil, "Ground")
	-- The neighborhood ("Area") is replaced by terrain grass when the game runs (see the Grass section
	-- and GrassService); the land around it stays as parts.
	local A = GRASS_AREA
	local area = box(root, "Area", { -A, -2, -A }, { A, 0, A }, COLORS.Grass, Enum.Material.Grass)
	area:SetAttribute("TerrainGrass", "Replace")
	box(root, "North", { -700, -2, -640 }, { 700, 0, -A }, COLORS.Grass, Enum.Material.Grass)
	box(root, "South", { -700, -2, A }, { 700, 0, 320 }, COLORS.Grass, Enum.Material.Grass)
	box(root, "West", { -700, -2, -A }, { -A, 0, A }, COLORS.Grass, Enum.Material.Grass)
	box(root, "East", { A, -2, -A }, { 700, 0, A }, COLORS.Grass, Enum.Material.Grass)
	-- Invisible walls keep players inside the Phase 1 neighborhood.
	local walls = folder(root, "Boundary")
	local H = 80
	for _, w in
		{
			{ { -HALF - 12, 0, -HALF - 12 }, { HALF + 12, H, -HALF - 10 } },
			{ { -HALF - 12, 0, HALF + 10 }, { HALF + 12, H, HALF + 12 } },
			{ { -HALF - 12, 0, -HALF - 12 }, { -HALF - 10, H, HALF + 12 } },
			{ { HALF + 10, 0, -HALF - 12 }, { HALF + 12, H, HALF + 12 } },
		}
	do
		local p = box(walls, "Wall", w[1], w[2], COLORS.White)
		p.Transparency = 1
		p.CastShadow = false
	end
	return root
end)

section("Roads", function()
	local root = folder(nil, "Roads")
	local y0, y1 = 0, 0.2

	-- Main Street (east-west) and Maple Ave (north-south)
	box(
		root,
		"MainStreet",
		{ -HALF - 10, y0, -ROAD_HALF },
		{ HALF + 10, y1, ROAD_HALF },
		COLORS.Road,
		Enum.Material.Asphalt
	)
	box(
		root,
		"MapleAve",
		{ -ROAD_HALF, y0, -HALF - 10 },
		{ ROAD_HALF, y1, HALF + 10 },
		COLORS.Road,
		Enum.Material.Asphalt
	)
	box(
		root,
		"BirchCt",
		{ -HALF - 10, y0, BIRCH_Z - BIRCH_HALF },
		{ HALF + 10, y1, BIRCH_Z + BIRCH_HALF },
		COLORS.Road,
		Enum.Material.Asphalt
	)
	for _, road in root:GetChildren() do
		road.MaterialVariant = "GL_Asphalt" -- weathered asphalt (MaterialService, default.project.json)
	end

	-- Road paint: thin, no collision or shadow, a little rough so it reads as paint on asphalt.
	local function paint(parent: any, name: string, a: { number }, b: { number }, color: any)
		local p = noCollide(
			box(parent, name, { a[1], y1, a[2] }, { b[1], y1 + 0.03, b[2] }, color, Enum.Material.Concrete)
		)
		p.CastShadow = false
		return p
	end
	local R = ROAD_HALF
	local XWALK = 6 -- crosswalk width
	local STOP = R + XWALK + 1.5 -- stop lines sit 1.5 studs before a crosswalk
	local SOLID = 48 -- double yellow center line from the stop lines out to here

	-- Mid-block crosswalk on Main Street in front of the shops, lined up with the path to the
	-- Community Center (x 73 to 79)
	local SHOP_X = 76

	-- Center lines: dashed yellow, with a double solid line near the intersection and the shop
	-- crosswalk, where passing isn't allowed
	local lines = folder(root, "CenterLines")
	local function clear(c: number, near: { number }, half: number): boolean
		for _, n in near do
			if math.abs(c - n) < half then
				return false
			end
		end
		return true
	end
	for x = -HALF, HALF - 1, 16 do
		if clear(x + 4, { 0 }, SOLID + 4) and clear(x + 4, { SHOP_X }, 22) then
			paint(lines, "Dash", { x, -0.3 }, { x + 8, 0.3 }, COLORS.Dash)
		end
	end
	for z = -HALF, HALF - 1, 16 do
		if clear(z + 4, { 0 }, SOLID + 4) and clear(z + 4, { BIRCH_Z }, BIRCH_HALF + 4) then
			paint(lines, "Dash", { -0.3, z }, { 0.3, z + 8 }, COLORS.Dash)
		end
	end
	local function double(alongX: boolean, from: number, to: number)
		for _, o in { -0.45, 0.45 } do
			if alongX then
				paint(lines, "DoubleYellow", { from, o - 0.15 }, { to, o + 0.15 }, COLORS.Dash)
			else
				paint(lines, "DoubleYellow", { o - 0.15, from }, { o + 0.15, to }, COLORS.Dash)
			end
		end
	end
	double(true, STOP, SOLID)
	double(true, -SOLID, -STOP)
	double(false, STOP, SOLID)
	double(false, -SOLID, -STOP)
	double(true, SHOP_X - 18, SHOP_X - XWALK / 2 - 3)
	double(true, SHOP_X + XWALK / 2 + 3, SHOP_X + 18)

	-- Crosswalks: wide bars running with the traffic, on each street leaving the intersection
	local cross = folder(root, "Crosswalks")
	for i = -12, 10, 4 do
		paint(cross, "Stripe", { i, -R - XWALK }, { i + 2, -R }, COLORS.Crosswalk) -- across Maple Ave, north
		paint(cross, "Stripe", { i, R }, { i + 2, R + XWALK }, COLORS.Crosswalk) -- across Maple Ave, south
		paint(cross, "Stripe", { -R - XWALK, i }, { -R, i + 2 }, COLORS.Crosswalk) -- across Main St, west
		paint(cross, "Stripe", { R, i }, { R + XWALK, i + 2 }, COLORS.Crosswalk) -- across Main St, east
		paint(cross, "Stripe", { SHOP_X - XWALK / 2, i }, { SHOP_X + XWALK / 2, i + 2 }, COLORS.Crosswalk) -- at the shops
	end
	-- Stop lines across the lane coming toward each crosswalk (traffic keeps right)
	local stops = folder(root, "StopLines")
	paint(stops, "StopLine", { -R + 0.6, -STOP - 0.8 }, { -0.9, -STOP }, COLORS.Crosswalk) -- southbound, from the north
	paint(stops, "StopLine", { 0.9, STOP }, { R - 0.6, STOP + 0.8 }, COLORS.Crosswalk) -- northbound, from the south
	paint(stops, "StopLine", { STOP, -R + 0.6 }, { STOP + 0.8, -0.9 }, COLORS.Crosswalk) -- westbound, from the east
	paint(stops, "StopLine", { -STOP - 0.8, 0.9 }, { -STOP, R - 0.6 }, COLORS.Crosswalk) -- eastbound, from the west
	local shopStop = SHOP_X + XWALK / 2 + 3
	paint(stops, "StopLine", { shopStop, -R + 0.6 }, { shopStop + 0.8, -0.9 }, COLORS.Crosswalk)
	paint(
		stops,
		"StopLine",
		{ 2 * SHOP_X - shopStop - 0.8, 0.9 },
		{ 2 * SHOP_X - shopStop, R - 0.6 },
		COLORS.Crosswalk
	)

	-- Parallel parking in front of the shops: a lane line and bay dividers every 20 studs
	local parking = folder(root, "Parking")
	local LANE = -R + 8
	for _, run in { { 24, SHOP_X - XWALK / 2 - 4 }, { SHOP_X + XWALK / 2 + 4, 172 } } do
		paint(parking, "LaneLine", { run[1], LANE - 0.15 }, { run[2], LANE + 0.15 }, COLORS.Crosswalk)
		local bays = math.max(1, math.floor((run[2] - run[1]) / 20 + 0.5))
		for i = 0, bays do
			local x = run[1] + (run[2] - run[1]) * i / bays
			paint(parking, "BayLine", { x - 0.15, -R + 0.6 }, { x + 0.15, LANE }, COLORS.Crosswalk)
		end
	end

	-- Sidewalks (raised curbs)
	local walks = folder(root, "Sidewalks")
	local function walk(min, max)
		box(
			walks,
			"Sidewalk",
			{ min[1], 0, min[2] },
			{ max[1], CURB, max[2] },
			COLORS.Sidewalk,
			Enum.Material.Concrete
		)
	end
	local W = WALK
	-- along Main Street
	walk({ -HALF - 10, -R - W }, { -R, -R })
	walk({ R, -R - W }, { HALF + 10, -R })
	walk({ -HALF - 10, R }, { -R, R + W })
	walk({ R, R }, { HALF + 10, R + W })
	-- along Maple Ave
	walk({ -R - W, -HALF - 10 }, { -R, -R - W })
	walk({ R, -HALF - 10 }, { R + W, -R - W })
	walk({ -R - W, R + W }, { -R, BIRCH_Z - BIRCH_HALF - W })
	walk({ R, R + W }, { R + W, BIRCH_Z - BIRCH_HALF - W })
	walk({ -R - W, BIRCH_Z + BIRCH_HALF + W }, { -R, HALF + 10 })
	walk({ R, BIRCH_Z + BIRCH_HALF + W }, { R + W, HALF + 10 })
	-- along Birch Ct
	local b0, b1 = BIRCH_Z - BIRCH_HALF, BIRCH_Z + BIRCH_HALF
	walk({ -HALF - 10, b0 - W }, { -R, b0 })
	walk({ R, b0 - W }, { HALF + 10, b0 })
	walk({ -HALF - 10, b1 }, { -R, b1 + W })
	walk({ R, b1 }, { HALF + 10, b1 + W })
	-- A footpath across the green at the west end of the block, from Main Street's south sidewalk
	-- to Birch Ct's north one (the dog walks around the block take it). Low, like the park paths.
	box(
		walks,
		"GreenPath",
		{ -203, 0, R + W },
		{ -197, 0.3, b0 - W },
		COLORS.Sidewalk,
		Enum.Material.Concrete
	)
	-- sloping up to each sidewalk at its ends
	ramp(
		walks,
		"GreenPathRamp",
		"z",
		-203,
		-197,
		R + W,
		R + W + 3,
		0.3,
		CURB,
		COLORS.Sidewalk,
		Enum.Material.Concrete
	)
	ramp(
		walks,
		"GreenPathRamp",
		"z",
		-203,
		-197,
		b0 - W,
		b0 - W - 3,
		0.3,
		CURB,
		COLORS.Sidewalk,
		Enum.Material.Concrete
	)

	local signs = folder(root, "StreetSigns")
	-- Street name signs at the corners. The post stands behind the plate, so the text is only on
	-- the side facing the street. facing = -1: text faces -Z (north), +1: text faces +Z (south).
	local function streetSign(x, z, text, facing)
		cylinder(signs, "Post", x, z, CURB, 11.5, 0.5, COLORS.Navy, Enum.Material.Metal)
		local za, zb = zSpan(z + facing * 0.3, facing, 0.3) -- plate just in front of the post
		local plate = box(signs, "Plate", { x - 4, CURB + 9, za }, { x + 4, CURB + 11, zb }, COLORS.Emerald)
		sign(plate, text, if facing < 0 then "Front" else "Back", COLORS.White)
		-- Brackets tying the plate to the post
		local ba, bb = zSpan(z, facing, 0.35)
		box(signs, "Bracket", { x - 0.3, CURB + 9.3, ba }, { x + 0.3, CURB + 9.6, bb }, COLORS.Navy).Material =
			Enum.Material.Metal
		box(signs, "Bracket", { x - 0.3, CURB + 10.4, ba }, { x + 0.3, CURB + 10.7, bb }, COLORS.Navy).Material =
			Enum.Material.Metal
		box(
			signs,
			"PostCap",
			{ x - 0.4, CURB + 11.5, z - 0.4 },
			{ x + 0.4, CURB + 11.8, z + 0.4 },
			COLORS.Navy
		)
	end
	streetSign(-R - 3, -R - 3, "Main St  /  Maple Ave", 1) -- NW corner, faces the intersection
	streetSign(R + 3, R + 3, "Oak Ln", -1) -- SE corner, faces Main St
	streetSign(R + 3, b0 - 3, "Birch Ct", 1) -- faces Birch Ct
	return root
end)

section("Apartment", function()
	local root = model(nil, "MaplewoodApartments", { PlaceId = "StarterApartment" })
	local a = APT
	local floorTop = APT.floor
	local shellRoot = if GREYBOX_APARTMENT then root else nil -- nil: the kit builds it instead
	local t = 1 -- wall thickness
	local H = a.height

	-- Front plaza between building and sidewalk
	box(
		root,
		"Plaza",
		{ a.minX, 0, a.maxZ },
		{ a.maxX, CURB, -ROAD_HALF - WALK },
		COLORS.Sidewalk,
		Enum.Material.Concrete
	)

	-- Ground-floor studio (the player's unit)
	local unit = model(root, "StudioUnit")
	local shell = if GREYBOX_APARTMENT then unit else nil
	box(
		unit,
		"Floor",
		{ a.minX, 0, a.minZ },
		{ a.maxX, floorTop, a.maxZ },
		COLORS.Wood,
		Enum.Material.WoodPlanks
	)
	local wallColor = COLORS.AptWall
	local wb, wt = floorTop + 4, floorTop + 10 -- window bottom / top
	-- West / east walls
	box(
		shell,
		"WallWest",
		{ a.minX, floorTop, a.minZ },
		{ a.minX + t, H, a.maxZ },
		wallColor,
		Enum.Material.Plaster
	)
	box(
		shell,
		"WallEast",
		{ a.maxX - t, floorTop, a.minZ },
		{ a.maxX, H, a.maxZ },
		wallColor,
		Enum.Material.Plaster
	)

	-- South (front) wall: door opening 6 x 9, plus a window east of the door
	local d0, d1, dTop = DOOR.x - DOOR.w / 2, DOOR.x + DOOR.w / 2, floorTop + DOOR.h
	local fw0, fw1 = -58, -50
	local zf0, zf1 = a.maxZ - t, a.maxZ -- inner / outer surface
	box(shell, "WallFrontLeft", { a.minX, floorTop, zf0 }, { d0, H, zf1 }, wallColor, Enum.Material.Plaster)
	box(shell, "WallFrontAboveDoor", { d0, dTop, zf0 }, { d1, H, zf1 }, wallColor, Enum.Material.Plaster)
	box(shell, "WallFrontMid", { d1, floorTop, zf0 }, { fw0, H, zf1 }, wallColor, Enum.Material.Plaster)
	box(
		shell,
		"WallFrontBelowWindow",
		{ fw0, floorTop, zf0 },
		{ fw1, wb, zf1 },
		wallColor,
		Enum.Material.Plaster
	)
	box(shell, "WallFrontAboveWindow", { fw0, wt, zf0 }, { fw1, H, zf1 }, wallColor, Enum.Material.Plaster)
	box(shell, "WallFrontRight", { fw1, floorTop, zf0 }, { a.maxX, H, zf1 }, wallColor, Enum.Material.Plaster)

	-- North (back) wall with a window looking toward the skyline
	local w0, w1 = -76, -64
	local zb0, zb1 = a.minZ, a.minZ + t -- outer / inner surface
	box(shell, "WallBackLeft", { a.minX, floorTop, zb0 }, { w0, H, zb1 }, wallColor, Enum.Material.Plaster)
	box(shell, "WallBackRight", { w1, floorTop, zb0 }, { a.maxX, H, zb1 }, wallColor, Enum.Material.Plaster)
	box(shell, "WallBackBelow", { w0, floorTop, zb0 }, { w1, wb, zb1 }, wallColor, Enum.Material.Plaster)
	box(shell, "WallBackAbove", { w0, wt, zb0 }, { w1, H, zb1 }, wallColor, Enum.Material.Plaster)

	-- Trim: jamb linings, casings both sides, sills and aprons
	local trim = folder(unit, "Trim")
	local shellTrim = if GREYBOX_APARTMENT then trim else nil
	local function jambs(x0, x1, y0, y1, zIn, zOut, withSill)
		box(shellTrim, "Jamb", { x0, y0, zIn }, { x0 + 0.25, y1, zOut }, COLORS.Trim)
		box(shellTrim, "Jamb", { x1 - 0.25, y0, zIn }, { x1, y1, zOut }, COLORS.Trim)
		box(shellTrim, "HeadJamb", { x0, y1 - 0.25, zIn }, { x1, y1, zOut }, COLORS.Trim)
		if withSill then
			box(shellTrim, "SillJamb", { x0, y0, zIn }, { x1, y0 + 0.25, zOut }, COLORS.Trim)
		end
	end
	-- Front door
	jambs(d0, d1, floorTop, dTop, zf0, zf1, false)
	casing(shellTrim, d0, d1, floorTop, dTop, zf0, -1, { width = 0.8 }) -- inside
	casing(shellTrim, d0, d1, floorTop, dTop, zf1, 1, { width = 0.8 }) -- outside
	-- Front window
	jambs(fw0, fw1, wb, wt, zf0, zf1, true)
	glassPane(shellTrim, fw0 + 0.25, fw1 - 0.25, wb + 0.25, wt - 0.25, (zf0 + zf1) / 2, 1, 0.6)
	glassPane(shellTrim, fw0 + 0.25, fw1 - 0.25, wb + 0.25, wt - 0.25, (zf0 + zf1) / 2, -1, 0.6)
	casing(shellTrim, fw0, fw1, wb, wt, zf0, -1, { sill = true, apron = true }) -- inside
	casing(shellTrim, fw0, fw1, wb, wt, zf1, 1, { sill = true }) -- outside
	-- Back window
	jambs(w0, w1, wb, wt, zb0, zb1, true)
	glassPane(shellTrim, w0 + 0.25, w1 - 0.25, wb + 0.25, wt - 0.25, (zb0 + zb1) / 2, 1, 0.6)
	glassPane(shellTrim, w0 + 0.25, w1 - 0.25, wb + 0.25, wt - 0.25, (zb0 + zb1) / 2, -1, 0.6)
	casing(shellTrim, w0, w1, wb, wt, zb1, 1, { sill = true, apron = true }) -- inside
	casing(shellTrim, w0, w1, wb, wt, zb0, -1, { sill = true }) -- outside

	-- Baseboards and crown molding around each studio (a gap at its door)
	local unit2 = model(root, "Unit2A")
	local trim2 = folder(unit2, "Trim")
	local iz0, iz1 = a.minZ + t, a.maxZ - t -- inner faces
	local bb, bd = 0.8, 0.25 -- baseboard height / depth
	for _, u in
		{
			{ trim, a.minX + t, PARTY_X - 0.25, DOOR },
			{ trim2, PARTY_X + 0.25, a.maxX - t, DOOR_2A },
		}
	do
		local into, ix0, ix1, door = u[1], u[2], u[3], u[4]
		local g0, g1 = door.x - door.w / 2 - 0.8, door.x + door.w / 2 + 0.8
		local function ring(name, y0, y1, depth, skipDoor)
			box(into, name, { ix0, y0, iz0 }, { ix1, y1, iz0 + depth }, COLORS.Trim) -- back
			box(into, name, { ix0, y0, iz0 }, { ix0 + depth, y1, iz1 }, COLORS.Trim) -- west
			box(into, name, { ix1 - depth, y0, iz0 }, { ix1, y1, iz1 }, COLORS.Trim) -- east
			if skipDoor then
				box(into, name, { ix0, y0, iz1 - depth }, { g0, y1, iz1 }, COLORS.Trim)
				box(into, name, { g1, y0, iz1 - depth }, { ix1, y1, iz1 }, COLORS.Trim)
			else
				box(into, name, { ix0, y0, iz1 - depth }, { ix1, y1, iz1 }, COLORS.Trim) -- front
			end
		end
		ring("Baseboard", floorTop, floorTop + bb, bd, true)
		ring("BaseboardCap", floorTop + bb, floorTop + bb + 0.15, bd + 0.1, true)
		ring("Crown", H - 0.5, H, 0.3, false)
		ring("CrownLower", H - 0.9, H - 0.5, 0.18, false)
	end

	-- Interior door, standing open against the wall
	local door = model(shell, "Door")
	box(door, "Slab", { d0 + 0.3, floorTop, zf0 - 5.6 }, { d0 + 0.7, dTop - 0.3, zf0 }, ACCENTS[1])
	box(
		door,
		"Knob",
		{ d0 + 0.7, floorTop + 3.6, zf0 - 5.0 },
		{ d0 + 1.0, floorTop + 4.0, zf0 - 4.6 },
		COLORS.Knob,
		Enum.Material.Metal
	)

	-- Entrance canopy outside
	box(
		shellRoot,
		"DoorCanopy",
		{ d0 - 2.5, dTop + 1.6, zf1 },
		{ d1 + 2.5, dTop + 2.2, zf1 + 3.5 },
		COLORS.Emerald
	)
	local unitNumber = box(
		shellRoot,
		"UnitNumber",
		{ d1 + 1.2, dTop - 3, zf1 },
		{ d1 + 3.2, dTop - 1, zf1 + 0.2 },
		COLORS.Navy
	)
	sign(unitNumber, "1A", "Back", COLORS.White)

	-- Furniture (see furnishAt below)
	local function furnish(f)
		-- Bed: wooden frame with a headboard against the north wall, a mattress, a duvet that drapes
		-- over the sides and foot with its top turned down, and two soft pillows.
		do
			local bed = model(f, "Bed")
			local x0, x1, zHead, zFoot = -96, -88, -61, -48
			local frameWood = Color3.fromRGB(104, 74, 52)
			local sheet = Color3.fromRGB(242, 240, 234)
			local duvet = Color3.fromRGB(122, 146, 172)
			local duvetFold = Color3.fromRGB(226, 224, 216)
			local y = floorTop
			-- Legs and frame rails
			for _, c in
				{
					{ x0, zHead + 0.4 },
					{ x1 - 0.5, zHead + 0.4 },
					{ x0, zFoot - 0.5 },
					{ x1 - 0.5, zFoot - 0.5 },
				}
			do
				box(
					bed,
					"Leg",
					{ c[1], y, c[2] },
					{ c[1] + 0.5, y + 0.6, c[2] + 0.5 },
					frameWood,
					Enum.Material.Wood
				)
			end
			box(
				bed,
				"Frame",
				{ x0, y + 0.6, zHead + 0.4 },
				{ x1, y + 1.3, zFoot },
				frameWood,
				Enum.Material.Wood
			)
			box(
				bed,
				"Headboard",
				{ x0 - 0.2, y, zHead },
				{ x1 + 0.2, y + 5, zHead + 0.4 },
				frameWood,
				Enum.Material.Wood
			)
			box(
				bed,
				"HeadboardCap",
				{ x0 - 0.35, y + 5, zHead - 0.05 },
				{ x1 + 0.35, y + 5.25, zHead + 0.55 },
				frameWood,
				Enum.Material.Wood
			)
			-- Mattress with a fitted sheet. Smooth finishes: the Fabric texture reads as carpet.
			local top = y + 2.5
			box(
				bed,
				"Mattress",
				{ x0 + 0.15, y + 1.3, zHead + 0.45 },
				{ x1 - 0.15, top, zFoot - 0.15 },
				sheet
			)
			-- Duvet: a thick top layer with rounded edges, hanging over both sides and the foot, turned
			-- down below the pillows.
			local zTurn = zHead + 4.6
			local rd = 0.3 -- radius of the duvet's rounded edges
			local duvetTop = top + 0.4
			local dx0, dx1, dz1 = x0 - 0.1, x1 + 0.1, zFoot + 0.1 -- outer surface of the drapes
			local function soft(name: string, size: any, cf: any, shape: any)
				local p = basePart("Part", bed, name, size, cf, duvet)
				p.Shape = shape
				return p
			end
			box(bed, "Duvet", { dx0 + rd, top, zTurn }, { dx1 - rd, duvetTop, dz1 - rd }, duvet)
			for _, ex in { dx0 + rd, dx1 - rd } do
				-- Rounded side edges (cylinders lying along the bed)
				soft(
					"DuvetEdge",
					Vector3.new(dz1 - rd - zTurn, rd * 2, rd * 2),
					CFrame.new(ex, duvetTop - rd, (zTurn + dz1 - rd) / 2) * CFrame.Angles(0, math.rad(90), 0),
					Enum.PartType.Cylinder
				)
				-- Rounded foot corners
				soft(
					"DuvetCorner",
					Vector3.new(rd * 2, rd * 2, rd * 2),
					CFrame.new(ex, duvetTop - rd, dz1 - rd),
					Enum.PartType.Ball
				)
			end
			soft(
				"DuvetEdge",
				Vector3.new(dx1 - dx0 - rd * 2, rd * 2, rd * 2),
				CFrame.new((dx0 + dx1) / 2, duvetTop - rd, dz1 - rd),
				Enum.PartType.Cylinder
			)
			-- Drapes hanging down the sides and foot, under the rounded edges
			box(bed, "DuvetSide", { dx0, y + 1.5, zTurn }, { dx0 + 0.15, duvetTop - rd, dz1 - rd }, duvet)
			box(bed, "DuvetSide", { dx1 - 0.15, y + 1.5, zTurn }, { dx1, duvetTop - rd, dz1 - rd }, duvet)
			box(bed, "DuvetFoot", { dx0 + rd, y + 1.5, dz1 - 0.15 }, { dx1 - rd, duvetTop - rd, dz1 }, duvet)
			for _, ex in { dx0 + rd, dx1 - rd } do
				soft(
					"DuvetCorner",
					Vector3.new(duvetTop - rd - (y + 1.5), rd * 2, rd * 2),
					CFrame.new(ex, (duvetTop - rd + y + 1.5) / 2, dz1 - rd)
						* CFrame.Angles(0, 0, math.rad(90)),
					Enum.PartType.Cylinder
				)
			end
			-- The turned-down edge: a soft roll of the duvet's lighter underside
			local fold = basePart(
				"Part",
				bed,
				"DuvetFold",
				Vector3.new(dx1 - dx0, 0.6, 0.6),
				CFrame.new((dx0 + dx1) / 2, duvetTop - 0.1, zTurn + 0.15),
				duvetFold
			)
			fold.Shape = Enum.PartType.Cylinder
			-- Pillows: soft rounded shapes, leaning slightly back against the headboard
			for i, px in { x0 + 2.05, x1 - 2.05 } do
				local pillow = basePart(
					"Part",
					bed,
					"Pillow",
					Vector3.new(3.5, 1.0, 2.3),
					CFrame.new(px, top + 0.45, zHead + 1.85)
						* CFrame.Angles(math.rad(-14), math.rad(if i == 1 then 2 else -3), 0),
					COLORS.White
				)
				new("SpecialMesh", pillow, { MeshType = Enum.MeshType.Sphere })
			end
		end

		-- Desk beside the bed, against the north wall: a wooden top on slim dark metal legs, an open
		-- laptop, a phone standing in its charging dock, and an office chair pulled up to it.
		do
			local desk = model(f, "Desk")
			local x0, x1, zb, zf = -86.5, -79.5, -60.6, -57.6
			local y = floorTop
			local top = y + 3.6
			local metal = COLORS.Navy
			box(desk, "Top", { x0, top - 0.25, zb }, { x1, top, zf }, COLORS.Wood, Enum.Material.Wood)
			for _, lx in { x0 + 0.15, x1 - 0.45 } do
				for _, lz in { zb + 0.15, zf - 0.45 } do
					box(
						desk,
						"Leg",
						{ lx, y, lz },
						{ lx + 0.3, top - 0.25, lz + 0.3 },
						metal,
						Enum.Material.Metal
					)
				end
			end
			box(
				desk,
				"BackRail",
				{ x0 + 0.15, top - 0.6, zb + 0.15 },
				{ x1 - 0.15, top - 0.25, zb + 0.35 },
				metal,
				Enum.Material.Metal
			)

			-- Laptop: silver base with a dark keyboard, screen hinged at the back and tilted away
			local silver = Color3.fromRGB(186, 190, 196)
			local lx, lzBack = -83.6, -59.6
			noCollide(
				box(
					desk,
					"LaptopBase",
					{ lx - 0.95, top, lzBack },
					{ lx + 0.95, top + 0.08, lzBack + 1.3 },
					silver,
					Enum.Material.Metal
				)
			)
			noCollide(
				box(
					desk,
					"LaptopKeys",
					{ lx - 0.8, top + 0.08, lzBack + 0.2 },
					{ lx + 0.8, top + 0.09, lzBack + 0.8 },
					Color3.fromRGB(44, 46, 52)
				)
			)
			local hinge = CFrame.new(lx, top + 0.08, lzBack) * CFrame.Angles(math.rad(-15), 0, 0)
			local lid = hinge * CFrame.new(0, 0.62, 0.03)
			noCollide(
				basePart(
					"Part",
					desk,
					"LaptopScreen",
					Vector3.new(1.9, 1.24, 0.06),
					lid,
					silver,
					Enum.Material.Metal
				)
			)
			noCollide(
				basePart(
					"Part",
					desk,
					"LaptopDisplay",
					Vector3.new(1.74, 1.08, 0.01),
					lid * CFrame.new(0, 0, 0.035),
					Color3.fromRGB(30, 72, 128),
					Enum.Material.Neon
				)
			)

			-- Phone dock: a small dark stand with the phone leaning back in it, screen lit
			local px, pz = -81.2, -59.3
			noCollide(
				box(
					desk,
					"PhoneDock",
					{ px - 0.35, top, pz - 0.3 },
					{ px + 0.35, top + 0.15, pz + 0.3 },
					Color3.fromRGB(36, 38, 44)
				)
			)
			local phoneCf = CFrame.new(px, top + 0.12, pz - 0.05)
				* CFrame.Angles(math.rad(-15), 0, 0)
				* CFrame.new(0, 0.45, 0)
			noCollide(
				basePart(
					"Part",
					desk,
					"Phone",
					Vector3.new(0.46, 0.9, 0.07),
					phoneCf,
					Color3.fromRGB(20, 22, 26)
				)
			)
			noCollide(
				basePart(
					"Part",
					desk,
					"PhoneScreen",
					Vector3.new(0.4, 0.8, 0.01),
					phoneCf * CFrame.new(0, 0, 0.04),
					Color3.fromRGB(16, 185, 129),
					Enum.Material.Neon
				)
			)

			-- Office chair facing the desk: five-spoke base on casters, a gas column, seat and backrest
			local cx, cz = -83, -55.6
			local fabric = Color3.fromRGB(52, 56, 64)
			for i = 0, 4 do
				local angle = math.rad(i * 72 + 18)
				local spoke = CFrame.new(cx, y + 0.3, cz) * CFrame.Angles(0, angle, 0)
				basePart(
					"Part",
					desk,
					"ChairSpoke",
					Vector3.new(0.18, 0.15, 1.1),
					spoke * CFrame.new(0, 0, 0.55),
					metal,
					Enum.Material.Metal
				)
				local tip = (spoke * CFrame.new(0, 0, 1.05)).Position
				noCollide(ball(desk, "ChairCaster", tip.X, y + 0.14, tip.Z, 0.28, metal))
			end
			cylinder(desk, "ChairColumn", cx, cz, y + 0.35, 1.5, 0.25, metal, Enum.Material.Metal)
			box(desk, "ChairSeat", { cx - 1, y + 1.85, cz - 1 }, { cx + 1, y + 2.25, cz + 1 }, fabric)
			box(
				desk,
				"ChairPost",
				{ cx - 0.15, y + 2.0, cz + 0.9 },
				{ cx + 0.15, y + 2.9, cz + 1.1 },
				metal,
				Enum.Material.Metal
			)
			basePart(
				"Part",
				desk,
				"ChairBack",
				Vector3.new(1.9, 1.8, 0.3),
				CFrame.new(cx, y + 3.6, cz + 1.1) * CFrame.Angles(math.rad(8), 0, 0),
				fabric
			)
		end

		-- Kitchenette in the north-east corner: sage cabinets with brass pulls under a light stone
		-- counter, a sink, a small oven with a cooktop and hood, upper cabinets, a tiled backsplash,
		-- and a fridge in the corner.
		do
			local kit = model(f, "Kitchenette")
			local x0, x1 = -58, -47 -- counter run; the fridge stands from x1 to the east wall
			local zb, zf = -60.6, -58.25 -- back (clear of the baseboard) and cabinet fronts
			local y = floorTop
			local counterY = y + 3.9
			local sage = Color3.fromRGB(126, 150, 130)
			local sageDark = Color3.fromRGB(92, 112, 96)
			local brass = Color3.fromRGB(196, 160, 92)
			local steel = Color3.fromRGB(190, 194, 198)
			local stone = Color3.fromRGB(232, 229, 222)
			local gap = 0.12

			box(kit, "Cabinets", { x0, y + 0.35, zb }, { x1, counterY, zf - 0.02 }, sageDark)
			box(kit, "Kick", { x0, y, zb }, { x1, y + 0.35, zf - 0.2 }, Color3.fromRGB(40, 42, 46))
			box(
				kit,
				"Counter",
				{ x0 - 0.1, counterY, zb - 0.05 },
				{ x1, counterY + 0.25, zf + 0.2 },
				stone,
				Enum.Material.Marble
			)
			local top = counterY + 0.25
			local function barPull(cf: any, length: number, vertical: boolean)
				noCollide(
					basePart(
						"Part",
						kit,
						"Pull",
						if vertical then Vector3.new(0.12, length, 0.12) else Vector3.new(length, 0.12, 0.12),
						cf,
						brass,
						Enum.Material.Metal
					)
				)
			end

			-- Cabinet doors and drawers (west of the oven)
			local ovenX0 = x1 - 3.5
			local doors = 3
			local dw = (ovenX0 - x0 - gap * (doors + 1)) / doors
			for i = 0, doors - 1 do
				local dx0 = x0 + gap + i * (dw + gap)
				local dx1 = dx0 + dw
				box(kit, "Door", { dx0, y + 0.35 + gap, zf - 0.02 }, { dx1, y + 2.85, zf + 0.08 }, sage)
				box(
					kit,
					"Drawer",
					{ dx0, y + 2.85 + gap, zf - 0.02 },
					{ dx1, counterY - gap, zf + 0.08 },
					sage
				)
				local handleX = if i % 2 == 0 then dx1 - 0.3 else dx0 + 0.3
				barPull(CFrame.new(handleX, y + 2.3, zf + 0.14), 0.7, true)
				barPull(CFrame.new((dx0 + dx1) / 2, (y + 2.85 + counterY) / 2, zf + 0.14), 0.8, false)
			end

			-- Oven under the cooktop: dark door with a window, steel handle and a knob strip
			local ox0, ox1 = ovenX0 + gap, x1 - gap
			box(
				kit,
				"OvenDoor",
				{ ox0, y + 0.35 + gap, zf - 0.02 },
				{ ox1, y + 3.0, zf + 0.08 },
				Color3.fromRGB(34, 34, 38)
			)
			noCollide(
				box(
					kit,
					"OvenWindow",
					{ ox0 + 0.45, y + 0.9, zf + 0.08 },
					{ ox1 - 0.45, y + 2.3, zf + 0.1 },
					Color3.fromRGB(58, 60, 66),
					Enum.Material.Glass
				)
			)
			barPull(CFrame.new((ox0 + ox1) / 2, y + 2.65, zf + 0.2), ox1 - ox0 - 0.6, false)
			box(
				kit,
				"OvenControls",
				{ ox0, y + 3.0 + gap, zf - 0.02 },
				{ ox1, counterY - gap, zf + 0.06 },
				steel,
				Enum.Material.Metal
			)
			for k = 1, 4 do
				local kx = ox0 + (ox1 - ox0) * k / 5
				local knob = basePart(
					"Part",
					kit,
					"Knob",
					Vector3.new(0.12, 0.26, 0.26),
					CFrame.new(kx, (y + 3.0 + counterY) / 2, zf + 0.12) * CFrame.Angles(0, math.rad(90), 0),
					Color3.fromRGB(40, 40, 44)
				)
				knob.Shape = Enum.PartType.Cylinder
				noCollide(knob)
			end
			-- Cooktop: black glass with two burner rings
			local cookX = (ox0 + ox1) / 2
			noCollide(
				box(
					kit,
					"Cooktop",
					{ ox0 + 0.1, top, zb + 0.3 },
					{ ox1 - 0.1, top + 0.04, zf - 0.1 },
					Color3.fromRGB(22, 22, 26),
					Enum.Material.Glass
				)
			)
			for _, bz in { zb + 0.95, zf - 0.75 } do
				local burner = basePart(
					"Part",
					kit,
					"Burner",
					Vector3.new(0.02, 0.9, 0.9),
					CFrame.new(cookX, top + 0.05, bz) * CFrame.Angles(0, 0, math.rad(90)),
					Color3.fromRGB(70, 72, 78)
				)
				burner.Shape = Enum.PartType.Cylinder
				noCollide(burner)
			end

			-- Sink: a steel basin rim with a darker bowl, and a gooseneck faucet at the back
			local sx0, sx1 = x0 + 1.6, x0 + 4.4
			noCollide(
				box(
					kit,
					"SinkRim",
					{ sx0, top, zb + 0.35 },
					{ sx1, top + 0.03, zf - 0.15 },
					steel,
					Enum.Material.Metal
				)
			)
			noCollide(
				box(
					kit,
					"SinkBowl",
					{ sx0 + 0.2, top + 0.03, zb + 0.55 },
					{ sx1 - 0.2, top + 0.04, zf - 0.35 },
					Color3.fromRGB(120, 124, 130),
					Enum.Material.Metal
				)
			)
			local fx = (sx0 + sx1) / 2
			noCollide(cylinder(kit, "Faucet", fx, zb + 0.2, top, 1.3, 0.16, steel, Enum.Material.Metal))
			noCollide(
				box(
					kit,
					"Spout",
					{ fx - 0.07, top + 1.2, zb + 0.2 },
					{ fx + 0.07, top + 1.34, zb + 1.0 },
					steel,
					Enum.Material.Metal
				)
			)
			noCollide(
				box(
					kit,
					"SpoutTip",
					{ fx - 0.07, top + 1.0, zb + 0.88 },
					{ fx + 0.07, top + 1.2, zb + 1.0 },
					steel,
					Enum.Material.Metal
				)
			)

			-- Backsplash (white tile), upper cabinets, and a steel hood over the cooktop
			box(
				kit,
				"Backsplash",
				{ x0, top, -61 },
				{ x1, y + 7.0, -60.9 },
				Color3.fromRGB(240, 238, 232),
				Enum.Material.Brick
			)
			local uy0, uy1 = y + 7.0, y + 10.2
			local uzf = -59.3
			box(kit, "UpperCabinets", { x0, uy0, -60.95 }, { ovenX0, uy1, uzf - 0.02 }, sageDark)
			local uw = (ovenX0 - x0 - gap * 3) / 2
			for i = 0, 1 do
				local ux0 = x0 + gap + i * (uw + gap)
				box(
					kit,
					"UpperDoor",
					{ ux0, uy0 + gap, uzf - 0.02 },
					{ ux0 + uw, uy1 - gap, uzf + 0.08 },
					sage
				)
				barPull(
					CFrame.new(if i == 0 then ux0 + uw - 0.3 else ux0 + 0.3, uy0 + 0.6, uzf + 0.14),
					0.7,
					true
				)
			end
			box(
				kit,
				"Hood",
				{ ovenX0 + 0.05, y + 7.6, -60.95 },
				{ x1 - 0.05, y + 8.2, -59.0 },
				steel,
				Enum.Material.Metal
			)
			box(
				kit,
				"HoodChimney",
				{ cookX - 0.6, y + 8.2, -60.95 },
				{ cookX + 0.6, uy1, -60.0 },
				steel,
				Enum.Material.Metal
			)

			-- Fridge in the corner: stainless, freezer on top, long handles
			local rx0, rx1 = x1 + 0.1, -43.4
			local rzf = -57.7
			box(kit, "Fridge", { rx0, y + 0.1, zb }, { rx1, y + 7.6, rzf }, steel, Enum.Material.Metal)
			noCollide(
				box(
					kit,
					"FridgeSeam",
					{ rx0, y + 5.15, rzf },
					{ rx1, y + 5.25, rzf + 0.02 },
					Color3.fromRGB(110, 114, 120)
				)
			)
			local hx = rx0 + 0.35
			barPull(CFrame.new(hx, y + 3.4, rzf + 0.15), 2.6, true)
			barPull(CFrame.new(hx, y + 6.2, rzf + 0.15), 1.4, true)
		end
		-- Dresser against the west wall, in the same wood as the bed: short legs, an overhanging top,
		-- two small drawers over two wide ones (the darker body shows through the gaps between them),
		-- brass bar pulls, a lamp and a photo on top, and a mirror on the wall above.
		do
			local dresser = model(f, "Dresser")
			local xb, xf = -96.6, -94.2 -- back (clear of the baseboard) and front of the body
			local z0, z1 = -41, -33
			local y = floorTop
			local wood = Color3.fromRGB(104, 74, 52) -- matches the bed frame
			local shadow = Color3.fromRGB(62, 43, 30)
			local brass = Color3.fromRGB(196, 160, 92)
			local legH, topY = 0.5, y + 4.35
			for _, c in { { xb, z0 }, { xf - 0.4, z0 }, { xb, z1 - 0.4 }, { xf - 0.4, z1 - 0.4 } } do
				box(
					dresser,
					"Leg",
					{ c[1] + 0.05, y, c[2] + 0.05 },
					{ c[1] + 0.35, y + legH, c[2] + 0.35 },
					wood,
					Enum.Material.Wood
				)
			end
			box(dresser, "Body", { xb, y + legH, z0 }, { xf, topY, z1 }, shadow, Enum.Material.Wood)
			box(
				dresser,
				"Top",
				{ xb - 0.05, topY, z0 - 0.15 },
				{ xf + 0.15, topY + 0.25, z1 + 0.15 },
				wood,
				Enum.Material.Wood
			)
			-- Side panels in the light wood, so only the front gaps look dark
			box(dresser, "Side", { xb, y + legH, z0 }, { xf, topY, z0 + 0.15 }, wood, Enum.Material.Wood)
			box(dresser, "Side", { xb, y + legH, z1 - 0.15 }, { xf, topY, z1 }, wood, Enum.Material.Wood)
			box(
				dresser,
				"Kick",
				{ xf - 0.1, y + legH, z0 },
				{ xf, y + legH + 0.2, z1 },
				wood,
				Enum.Material.Wood
			)

			local gap = 0.12
			local fz0, fz1 = z0 + 0.15 + gap, z1 - 0.15 - gap -- drawer area across the front
			local function pull(zc: number, yc: number, length: number)
				noCollide(
					box(
						dresser,
						"Pull",
						{ xf + 0.1, yc - 0.06, zc - length / 2 },
						{ xf + 0.22, yc + 0.06, zc + length / 2 },
						brass,
						Enum.Material.Metal
					)
				)
			end
			local function drawer(za: number, zb: number, ya: number, yb: number, pulls: { number })
				box(dresser, "Drawer", { xf, ya, za }, { xf + 0.1, yb, zb }, wood, Enum.Material.Wood)
				for _, frac in pulls do
					pull(za + (zb - za) * frac, (ya + yb) / 2, if #pulls == 1 then 0.8 else 1.0)
				end
			end
			local yRow = y + legH + 0.2 + gap
			for row, h in { 1.15, 1.15, 0.85 } do
				if row < 3 then
					drawer(fz0, fz1, yRow, yRow + h, { 0.25, 0.75 })
				else
					local zm = (fz0 + fz1) / 2
					drawer(fz0, zm - gap / 2, yRow, yRow + h, { 0.5 })
					drawer(zm + gap / 2, fz1, yRow, yRow + h, { 0.5 })
				end
				yRow += h + gap
			end

			-- On top: a small lamp with a warm glow, and a framed photo
			local onTop = topY + 0.25
			local lx, lz = -95.5, z1 - 1.2
			noCollide(cylinder(dresser, "LampBase", lx, lz, onTop, 0.9, 0.8, Color3.fromRGB(222, 214, 200)))
			noCollide(
				cylinder(dresser, "LampStem", lx, lz, onTop + 0.9, 0.5, 0.12, brass, Enum.Material.Metal)
			)
			local shade = noCollide(
				cylinder(dresser, "LampShade", lx, lz, onTop + 1.3, 0.9, 1.4, Color3.fromRGB(246, 238, 220))
			)
			new("PointLight", shade, { Color = Color3.fromRGB(255, 214, 160), Brightness = 0.6, Range = 10 })
			local photoCf = CFrame.new(-96.2, onTop + 0.6, z0 + 2) * CFrame.Angles(0, 0, math.rad(12)) -- leans back against the wall
			noCollide(
				basePart("Part", dresser, "PhotoFrame", Vector3.new(0.12, 1.2, 1.5), photoCf, COLORS.Navy)
			)
			noCollide(
				basePart(
					"Part",
					dresser,
					"Photo",
					Vector3.new(0.02, 0.9, 1.2),
					photoCf * CFrame.new(0.07, 0, 0),
					Color3.fromRGB(126, 168, 196)
				)
			)

			-- Mirror on the wall above, in a wooden frame
			local zm, mw = (z0 + z1) / 2, 2.6 -- center and half-width
			local my0, my1 = topY + 1.2, topY + 5.6
			box(
				dresser,
				"MirrorFrame",
				{ -97, my0, zm - mw },
				{ -96.8, my1, zm + mw },
				wood,
				Enum.Material.Wood
			)
			local glass = box(
				dresser,
				"Mirror",
				{ -96.8, my0 + 0.3, zm - mw + 0.3 },
				{ -96.75, my1 - 0.3, zm + mw - 0.3 },
				Color3.fromRGB(196, 210, 218),
				Enum.Material.Glass
			)
			glass.Reflectance = 0.35
		end
		-- Rug in the living area, between the sofa spot and the TV spot
		box(f, "Rug", { -58, floorTop, -47 }, { -47, floorTop + 0.1, -35 }, COLORS.Gold, Enum.Material.Fabric)
		-- Houseplant: a snake plant in a ceramic pot. Tall pointed leaves fan out from the soil, each a
		-- flat blade with a two-wedge tip, in two greens.
		do
			local plant = model(f, "Plant")
			local px, pz = -61, -58.6 -- between the window and the kitchenette
			local y = floorTop
			local potColor = Color3.fromRGB(222, 214, 200)
			cylinder(plant, "Saucer", px, pz, y, 0.15, 2.5, potColor, Enum.Material.SmoothPlastic)
			cylinder(plant, "Pot", px, pz, y + 0.15, 1.8, 2.1, potColor, Enum.Material.SmoothPlastic)
			cylinder(plant, "PotRim", px, pz, y + 1.75, 0.35, 2.4, potColor, Enum.Material.SmoothPlastic)
			local soilTop = y + 1.95
			cylinder(
				plant,
				"Soil",
				px,
				pz,
				soilTop - 0.1,
				0.1,
				1.95,
				Color3.fromRGB(58, 44, 34),
				Enum.Material.Ground
			)
			local r = rng(px, pz)
			local dark, light = Color3.fromRGB(46, 84, 50), Color3.fromRGB(88, 128, 62)
			local LEAVES = 11
			for i = 1, LEAVES do
				local angle = (i / LEAVES) * math.pi * 2 + r(-0.25, 0.25)
				local inner = i % 3 == 0 -- a few short upright leaves in the middle
				local h = if inner then r(2.2, 2.9) else r(3.0, 4.4)
				local w = r(0.45, 0.6)
				local tipH = w * 1.3
				local tilt = math.rad(if inner then r(2, 6) else r(8, 18))
				local base = CFrame.new(px, soilTop - 0.05, pz)
					* CFrame.Angles(0, angle, 0)
					* CFrame.new(0, 0, if inner then 0.15 else r(0.3, 0.55))
					* CFrame.Angles(tilt, r(-0.4, 0.4), 0)
				local color = if i % 2 == 0 then dark else light
				local blade = basePart(
					"Part",
					plant,
					"Leaf",
					Vector3.new(w, h, 0.1),
					base * CFrame.new(0, h / 2, 0),
					color
				)
				noCollide(blade)
				-- Pointed tip: two wedges, tall edges meeting in the middle of the blade
				for side = -1, 1, 2 do
					local tip = basePart(
						"WedgePart",
						plant,
						"LeafTip",
						Vector3.new(0.1, tipH, w / 2),
						base
							* CFrame.new(side * w / 4, h + tipH / 2, 0)
							* CFrame.Angles(0, -side * math.pi / 2, 0),
						color
					)
					noCollide(tip)
				end
			end
		end
	end

	-- Each studio gets the same furniture (built where it stood when the studio filled the whole
	-- ground floor, then moved to its spot in the half). 1A: the bed and desk along the back wall,
	-- the kitchenette along the wall to 2A, the dresser on the west wall with a plant in the
	-- front corner beside it, and the living area (rug, sofa and TV slots) by the front windows. 2A is 1A mirrored, so its door
	-- is beside 1A's; Mr. Davis lives there (house cleaning: the kit's Unit2A, src/kit/Apartment.luau).
	local FROM = {
		Bed = { -92, -54.5, 0 },
		Desk = { -83, -57.4, 0 },
		Kitchenette = { -50.75, -59.25, 0 },
		Plant = { -61.15, -58.6, 0 },
		Dresser = { -95.5, -37, 0 },
		Rug = { -52.5, -41, 0 },
	}
	local function spot(s)
		return CFrame.new(s[1], 0, s[2]) * CFrame.Angles(0, math.rad(s[3]), 0)
	end
	local function furnishAt(into, layout)
		local f = folder(into, "Furniture")
		furnish(f)
		for _, piece in f:GetChildren() do
			local move = spot(layout[piece.Name]) * spot(FROM[piece.Name]):Inverse()
			local parts = if piece:IsA("BasePart") then { piece } else {}
			for _, d in piece:GetDescendants() do
				if d:IsA("BasePart") then
					table.insert(parts, d)
				end
			end
			for _, p in parts do
				p.CFrame = move * p.CFrame
			end
		end
	end
	furnishAt(unit, {
		Bed = { -92, -54.5, 0 },
		Desk = { -83, -57.4, 0 },
		Kitchenette = { -72, -53.65, -90 },
		Plant = { -95.3, -30.4, 90 },
		Dresser = { -95.5, -38, 0 },
		Rug = { -79.4, -38, 0 },
	})
	furnishAt(unit2, {
		Bed = { -48, -54.5, 0 },
		Desk = { -57, -57.4, 0 },
		Kitchenette = { -68, -53.65, 90 },
		Plant = { -44.7, -30.4, -90 },
		Dresser = { -44.5, -38, 180 },
		Rug = { -60.6, -38, 0 },
	})

	-- Empty furniture slots in 1A (future purchases), shaded on the floor with a label. The TV stands
	-- against the wall to 2A and the sofa faces it across the rug, both centered on z = -38.
	local slots = folder(unit, "FurnitureSlots")
	for _, s in { { "TV", -72.35, -42, -70.25, -34 }, { "Sofa", -89, -42.5, -85, -33.5 } } do
		local slot = box(
			slots,
			s[1] .. "Slot",
			{ s[2], floorTop + 0.1, s[3] },
			{ s[4], floorTop + 0.15, s[5] },
			COLORS.Emerald
		)
		slot.Transparency = 0.6
		noCollide(slot)
		slot:SetAttribute("FurnitureSlot", s[1])
		local gui = new("SurfaceGui", slot, {
			Name = "Label",
			Face = Enum.NormalId.Top,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			PixelsPerStud = 40,
			LightInfluence = 0,
		})
		new("TextLabel", gui, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(60, 200),
			BackgroundTransparency = 1,
			Rotation = 90,
			Text = "+ " .. s[1],
			TextSize = 44,
			TextColor3 = COLORS.White,
			FontFace = Font.fromEnum(Enum.Font.BuilderSansBold),
		})
	end

	-- A ceiling light in each studio
	for _, u in { { unit, -83.6 }, { unit2, -56.4 } } do
		local lamp = box(
			u[1],
			"CeilingLamp",
			{ u[2] - 2, H - 0.6, -46 },
			{ u[2] + 2, H, -42 },
			COLORS.White,
			Enum.Material.Neon
		)
		new("PointLight", lamp, { Range = 30, Brightness = 1.5, Color = Color3.fromRGB(255, 236, 210) })
	end

	-- Spawn: by the bed, facing the door
	local spawn = new("SpawnLocation", unit, {
		Name = "PlayerSpawn",
		Anchored = true,
		Size = Vector3.new(6, 1, 6),
		CFrame = CFrame.new(SPAWN.x, floorTop + 0.5, SPAWN.z) * CFrame.Angles(0, math.rad(180), 0),
		Transparency = 1,
		CanCollide = false,
		Neutral = true,
		Duration = 0,
	})
	spawn.TopSurface = Enum.SurfaceType.Smooth

	-- Upper floors (other residents) and roof trim
	box(
		shellRoot,
		"UpperFloors",
		{ a.minX, H, a.minZ },
		{ a.maxX, H + 18, a.maxZ },
		COLORS.AptWall,
		Enum.Material.Plaster
	)
	box(
		shellRoot,
		"FloorBand",
		{ a.minX - 0.3, H - 0.4, a.maxZ - 0.1 },
		{ a.maxX + 0.3, H + 0.6, a.maxZ + 0.35 },
		COLORS.Trim
	)
	box(
		shellRoot,
		"RoofTrim",
		{ a.minX - 1, H + 18, a.minZ - 1 },
		{ a.maxX + 1, H + 19.5, a.maxZ + 1 },
		COLORS.Emerald
	)
	for i = 0, 5 do
		local x = a.minX + 5 + i * 8.6
		local m = model(shellRoot, "UpperWindow")
		glassPane(m, x, x + 5, H + 5, H + 12, a.maxZ, 1)
		casing(m, x, x + 5, H + 5, H + 12, a.maxZ, 1, { sill = true })
	end
	for _, cx4 in { a.minX, a.maxX } do
		box(
			shellRoot,
			"CornerBoard",
			{ cx4 - 0.4, 0, a.maxZ - 0.4 },
			{ cx4 + 0.4, H + 18, a.maxZ + 0.4 },
			COLORS.Trim
		)
	end
	local nameplate = box(
		shellRoot,
		"Nameplate",
		{ -82, H + 13, a.maxZ },
		{ -58, H + 17, a.maxZ + 0.3 },
		COLORS.Navy
	)
	sign(nameplate, "MAPLEWOOD APARTMENTS", "Back", COLORS.White)
	return root
end)

local function buildLot(
	parent: any,
	street: string,
	number: number,
	cx: number,
	frontZ: number,
	colorIndex: number
)
	local address = `{number} {street}`
	local lotId = (street:gsub(" ", "")) .. tostring(number)
	local lot = model(parent, lotId, { Address = address, LotId = lotId })
	local x0 = cx - LOT_W / 2
	local function X(lx)
		return x0 + lx
	end
	local function Z(lz)
		return frontZ + lz
	end

	-- Front lawn (lawn mowing job site). It reaches back to the house's flower beds.
	local planned = MaplewoodLots.Houses[lotId]
	local design = if planned then planned.design else "Ranch"
	local lawn = box(
		lot,
		"Lawn",
		{ X(2), 0, Z(1) },
		{ X(46), 0.3, Z(MaplewoodLots.LawnEnd[design]) },
		COLORS.TallGrass,
		Enum.Material.Grass
	)
	lawn:SetAttribute("JobType", "LawnMowing")
	lawn:SetAttribute("Address", address)
	lawn:SetAttribute("TerrainGrass", "Replace")

	-- Flower beds against the front of the house, either side of the porch (gardening job site,
	-- two parts). Where they go depends on the house design (src/kit/MaplewoodLots.luau).
	for i, b in MaplewoodLots.Beds[design] do
		local bed = box(
			lot,
			"GardenBed",
			{ X(b.x0), 0, Z(b.z0) },
			{ X(b.x1), 0.6, Z(b.z0 + 4) },
			COLORS.Soil,
			Enum.Material.Ground
		)
		bed:SetAttribute("JobType", "Gardening")
		bed:SetAttribute("Address", address)
		bed:SetAttribute("SitePart", i)
		-- edging
		box(
			lot,
			"BedEdging",
			{ X(b.x0) - 0.3, 0, Z(b.z0 - 0.3) },
			{ X(b.x1) + 0.3, 0.8, Z(b.z0) },
			Color3.fromRGB(198, 164, 124), -- warm sandstone, like the benchmark beds
			Enum.Material.Cobblestone
		)
	end

	-- Driveway (car wash job site)
	local drive = box(
		lot,
		"Driveway",
		{ X(48), 0, Z(0) },
		{ X(62), 0.35, Z(46) },
		COLORS.Driveway,
		Enum.Material.Concrete
	)
	drive:SetAttribute("JobType", "CarWash")
	drive:SetAttribute("Address", address)
	-- The drive slopes up to the sidewalk, and a curb cut takes it down into the street.
	ramp(lot, "DriveRamp", "z", X(48), X(62), Z(0), Z(4), 0.35, CURB, COLORS.Driveway, Enum.Material.Concrete)
	ramp(
		lot,
		"DriveApron",
		"z",
		X(48),
		X(62),
		Z(-WALK),
		Z(-WALK - 2),
		0.2, -- the street's top
		CURB,
		COLORS.Driveway,
		Enum.Material.Concrete
	)

	-- The family car, parked nose-in toward the garage: a realistic sedan (Config/Props "Car", put in
	-- by PropService when the game runs; it's what gets washed). This invisible box marks where.
	local carBox = box(
		lot,
		"ParkedCar",
		{ X(51.85), 0.35, Z(24.2) },
		{ X(58.15), 4.71, Z(35.8) },
		COLORS.Driveway
	)
	carBox.CFrame = carBox.CFrame * CFrame.Angles(0, math.pi, 0)
	carBox.Transparency = 1
	carBox.CanCollide = false
	carBox:SetAttribute("Prop", "Car")

	-- The front walk runs right up to the sidewalk and slopes up to meet it.
	ramp(lot, "WalkRamp", "z", X(20), X(25), Z(0), Z(3), 0.4, CURB, COLORS.Sidewalk, Enum.Material.Concrete)
	if not GREYBOX_HOUSES then
		box(
			lot,
			"FrontWalk",
			{ X(20), 0, Z(0) },
			{ X(25), 0.4, Z(34) },
			COLORS.Sidewalk,
			Enum.Material.Concrete
		)
	end
	if GREYBOX_HOUSES then
		-- House style alternates: 1 = one-story with covered porch, 2 = two-story with portico
		local style = if colorIndex % 2 == 1 then 1 else 2
		local finish = HOUSE_FINISHES[(colorIndex - 1) % #HOUSE_FINISHES + 1]
		local houseColor, houseMat = finish.color, finish.material
		local accent = ACCENTS[(colorIndex - 1) % #ACCENTS + 1]
		local roofColor = if colorIndex % 4 < 2 then COLORS.RoofA else COLORS.RoofB
		local hx0, hx1, hz0, hz1 = X(4), X(46), Z(42), Z(62)
		local hH = if style == 1 then 13 else 22
		local house = model(lot, "House", { Style = style })

		box(house, "Walls", { hx0, 0, hz0 }, { hx1, hH, hz1 }, houseColor, houseMat)
		box(
			house,
			"Foundation",
			{ hx0 - 0.3, 0, hz0 - 0.3 },
			{ hx1 + 0.3, 1.2, hz1 + 0.3 },
			COLORS.Foundation,
			Enum.Material.Concrete
		)
		-- Corner boards
		for _, cx3 in { hx0, hx1 } do
			box(
				house,
				"CornerBoard",
				{ cx3 - 0.35, 1.2, hz0 - 0.35 },
				{ cx3 + 0.35, hH, hz0 + 0.35 },
				COLORS.Trim
			)
			box(
				house,
				"CornerBoard",
				{ cx3 - 0.35, 1.2, hz1 - 0.35 },
				{ cx3 + 0.35, hH, hz1 + 0.35 },
				COLORS.Trim
			)
		end
		if style == 2 then
			-- Band board between floors
			box(house, "BandBoard", { hx0 - 0.3, 11, hz0 - 0.3 }, { hx1 + 0.3, 11.6, hz0 }, COLORS.Trim)
		end

		-- Front windows (with sills, aprons and shutters)
		local winLow, winHigh = 4.5, 9.5
		framedWindow(house, X(8), X(14), winLow, winHigh, hz0, -1, accent)
		framedWindow(house, X(33), X(39), winLow, winHigh, hz0, -1, accent)
		if style == 2 then
			framedWindow(house, X(8), X(14), 13.5, 18.5, hz0, -1, accent)
			framedWindow(house, X(19.5), X(25.5), 13.5, 18.5, hz0, -1, nil)
			framedWindow(house, X(33), X(39), 13.5, 18.5, hz0, -1, accent)
		end
		-- Side windows (plain glass with a sill; trim helpers are front-facing only)
		for _, side in { { hx0 - 0.1, hx0 }, { hx1, hx1 + 0.1 } } do
			local g = box(
				house,
				"SideWindow",
				{ side[1], winLow, hz0 + 7 },
				{ side[2], winHigh, hz0 + 13 },
				COLORS.Glass,
				Enum.Material.Glass
			)
			g.Reflectance = 0.2
		end

		-- Front walk, porch / portico and door
		local stepTop = if style == 1 then 1.4 else 0.7
		local walkEnd = if style == 1 then 34 else 39
		box(
			lot,
			"FrontWalk",
			{ X(20), 0, Z(0) },
			{ X(25), 0.4, Z(walkEnd) },
			COLORS.Sidewalk,
			Enum.Material.Concrete
		)
		if style == 1 then
			local porch = model(house, "Porch")
			box(
				porch,
				"Deck",
				{ X(15), 0, hz0 - 6 },
				{ X(30), stepTop, hz0 },
				COLORS.Wood,
				Enum.Material.WoodPlanks
			)
			box(
				porch,
				"Step",
				{ X(19), 0, Z(34) },
				{ X(26), 0.7, hz0 - 6 },
				COLORS.Wood,
				Enum.Material.WoodPlanks
			)
			for _, colX in { 15.2, 29.0 } do
				box(
					porch,
					"Column",
					{ X(colX), stepTop, hz0 - 6 },
					{ X(colX + 0.8), 10.4, hz0 - 5.2 },
					COLORS.Trim
				)
				box(
					porch,
					"ColumnBase",
					{ X(colX) - 0.2, stepTop, hz0 - 6.2 },
					{ X(colX + 0.8) + 0.2, stepTop + 0.6, hz0 - 5 },
					COLORS.Trim
				)
			end
			-- Railings between columns and house, leaving the steps open
			for _, span in { { 15.2, 19 }, { 26, 29.8 } } do
				box(
					porch,
					"Rail",
					{ X(span[1]), stepTop + 2.6, hz0 - 5.9 },
					{ X(span[2]), stepTop + 2.9, hz0 - 5.5 },
					COLORS.Trim
				)
				for bx = span[1] + 0.6, span[2] - 0.3, 0.9 do
					box(
						porch,
						"Baluster",
						{ X(bx), stepTop, hz0 - 5.8 },
						{ X(bx + 0.2), stepTop + 2.6, hz0 - 5.6 },
						COLORS.Trim
					)
				end
			end
			box(
				porch,
				"Roof",
				{ X(14.5), 10.4, hz0 - 6.6 },
				{ X(30.5), 11.0, hz0 },
				roofColor,
				Enum.Material.Slate
			)
			box(porch, "Fascia", { X(14.5), 9.9, hz0 - 6.8 }, { X(30.5), 10.6, hz0 - 6.5 }, COLORS.Trim)
		else
			local portico = model(house, "Portico")
			box(
				portico,
				"Step",
				{ X(18), 0, hz0 - 3 },
				{ X(27), stepTop, hz0 },
				COLORS.Sidewalk,
				Enum.Material.Concrete
			)
			for _, colX in { 18.6, 25.8 } do
				box(
					portico,
					"Column",
					{ X(colX), stepTop, hz0 - 2.8 },
					{ X(colX + 0.6), 10.0, hz0 - 2.2 },
					COLORS.Trim
				)
			end
			box(
				portico,
				"Roof",
				{ X(18), 10.0, hz0 - 3.4 },
				{ X(27), 10.6, hz0 },
				roofColor,
				Enum.Material.Slate
			)
			box(portico, "Fascia", { X(18), 9.5, hz0 - 3.6 }, { X(27), 10.2, hz0 - 3.3 }, COLORS.Trim)
		end
		frontDoor(house, X(20), X(25), stepTop, stepTop + 8, hz0, -1, accent)
		-- Porch light: a realistic black wall lantern (Config/Props "PorchLantern", put in by PropService
		-- when the game runs). This box marks where it goes; its back faces the wall.
		local lampBox = box(
			house,
			"PorchLight",
			{ X(25.9), stepTop + 5.2, hz0 - 1.3 },
			{ X(27.2), stepTop + 7, hz0 },
			COLORS.Knob,
			Enum.Material.Neon
		)
		lampBox.CFrame = lampBox.CFrame * CFrame.Angles(0, math.pi, 0)
		lampBox:SetAttribute("Prop", "PorchLantern")

		-- Roof: two tilted slabs meeting at a ridge running east-west
		local depth = hz1 - hz0
		local angle = math.rad(28)
		local slab = (depth / 2 + 1.5) / math.cos(angle)
		local ridgeZ = (hz0 + hz1) / 2
		local rise = (depth / 2) * math.tan(angle)
		local width = hx1 - hx0 + 3
		local cx2 = (hx0 + hx1) / 2
		local slabY = hH + rise / 2 + 0.5
		for _, side in { -1, 1 } do
			-- side -1 = front slope (rises toward +Z), side 1 = back slope
			local offset = side * (slab / 2) * math.cos(angle)
			local cf = CFrame.new(cx2, slabY, ridgeZ + offset) * CFrame.Angles(side * angle, 0, 0)
			basePart("Part", house, "Roof", Vector3.new(width, 1, slab), cf, roofColor, Enum.Material.Slate)
		end
		box(
			house,
			"RidgeCap",
			{ cx2 - width / 2, hH + rise + 0.6, ridgeZ - 0.7 },
			{ cx2 + width / 2, hH + rise + 1.3, ridgeZ + 0.7 },
			roofColor,
			Enum.Material.Slate
		)
		-- Fascia boards along both eaves
		local eaveY = slabY - (slab / 2) * math.sin(angle)
		box(
			house,
			"Fascia",
			{ hx0 - 1.5, eaveY - 1.2, hz0 - 1.9 },
			{ hx1 + 1.5, eaveY - 0.1, hz0 - 1.4 },
			COLORS.Trim
		)
		box(
			house,
			"Fascia",
			{ hx0 - 1.5, eaveY - 1.2, hz1 + 1.4 },
			{ hx1 + 1.5, eaveY - 0.1, hz1 + 1.9 },
			COLORS.Trim
		)
		box(
			house,
			"Soffit",
			{ hx0 - 1.5, eaveY - 1.2, hz0 - 1.5 },
			{ hx1 + 1.5, eaveY - 0.9, hz0 },
			COLORS.Trim
		)
		-- Gable ends (stacked boards fill the triangle) with a rake trim board
		for i = 0, 5 do
			local frac = i / 6
			local half = (depth / 2) * (1 - frac)
			local y = hH + rise * frac
			for _, ex in { hx0, hx1 - 0.6 } do
				box(
					house,
					"Gable",
					{ ex, y, ridgeZ - half },
					{ ex + 0.6, y + rise / 6, ridgeZ + half },
					houseColor,
					houseMat
				)
			end
		end
		-- Gable vent
		for _, ex in { hx0 - 0.15, hx1 } do
			box(
				house,
				"GableVent",
				{ ex, hH + rise * 0.35, ridgeZ - 1.5 },
				{ ex + 0.15, hH + rise * 0.65, ridgeZ + 1.5 },
				COLORS.Trim
			)
		end
		-- Chimney through the back slope
		local chX = hx1 - 9
		box(
			house,
			"Chimney",
			{ chX, hH - 2, ridgeZ + 2 },
			{ chX + 3.4, hH + rise + 4, ridgeZ + 5.4 },
			COLORS.Brick,
			Enum.Material.Brick
		)
		box(
			house,
			"ChimneyCap",
			{ chX - 0.3, hH + rise + 4, ridgeZ + 1.7 },
			{ chX + 3.7, hH + rise + 4.5, ridgeZ + 5.7 },
			COLORS.Foundation,
			Enum.Material.Concrete
		)

		-- Garage with a panelled door
		local garage = model(lot, "Garage")
		box(garage, "Walls", { X(47), 0, Z(46) }, { X(63), 11, Z(62) }, houseColor, houseMat)
		box(
			garage,
			"Foundation",
			{ X(47) - 0.3, 0, Z(46) - 0.3 },
			{ X(63) + 0.3, 1.2, Z(62) + 0.3 },
			COLORS.Foundation,
			Enum.Material.Concrete
		)
		box(
			garage,
			"RoofCap",
			{ X(46.5), 11, Z(45.5) },
			{ X(63.5), 11.8, Z(62.5) },
			roofColor,
			Enum.Material.Slate
		)
		box(garage, "Fascia", { X(46.5), 10.5, Z(45.3) }, { X(63.5), 11.2, Z(45.6) }, COLORS.Trim)
		local gz = Z(46)
		box(garage, "Door", { X(49), 0.35, gz - 0.15 }, { X(61), 9, gz }, COLORS.Trim)
		for _, gy in { 2.5, 4.6, 6.7 } do
			box(
				garage,
				"PanelGroove",
				{ X(49.3), gy - 0.08, gz - 0.25 },
				{ X(60.7), gy + 0.08, gz - 0.15 },
				COLORS.Sidewalk
			)
		end
		for i = 0, 3 do
			local wx = 49.8 + i * 2.85
			local g = box(
				garage,
				"DoorWindow",
				{ X(wx), 7.2, gz - 0.25 },
				{ X(wx + 2.2), 8.4, gz - 0.15 },
				COLORS.Glass,
				Enum.Material.Glass
			)
			g.Reflectance = 0.2
		end
		casing(garage, X(49), X(61), 0.35, 9, gz, -1, { width = 0.8 })

		-- House number beside the door, to the right of the porch light: brass digits on a dark plaque
		local plaque = box(
			house,
			"HouseNumber",
			{ X(27.4), stepTop + 5.4, hz0 - 0.12 },
			{ X(29.6), stepTop + 6.7, hz0 },
			COLORS.Navy,
			Enum.Material.Metal
		)
		sign(plaque, tostring(number), "Front", Color3.fromRGB(226, 190, 112)).LightInfluence = 0.4
	end

	-- Curbside mailbox: a round-topped metal box on a wooden post, door facing the street, red
	-- flag on the side, and the address on both sides like real stick-on mailbox numbers.
	local mailbox = model(lot, "Mailbox")
	local mx, mz0, mz1 = X(4), Z(1.6), Z(4.2) -- box runs from the street end (mz0) back
	local my = 3.4 -- bottom of the box
	local mw, mh = 1.3, 0.75 -- width, height of the straight sides
	local metal = Color3.fromRGB(34, 34, 36)
	box(
		mailbox,
		"Post",
		{ mx - 0.22, 0, mz0 + 1.3 - 0.22 },
		{ mx + 0.22, my, mz0 + 1.3 + 0.22 },
		COLORS.White,
		Enum.Material.Wood
	)
	box(mailbox, "Body", { mx - mw / 2, my, mz0 }, { mx + mw / 2, my + mh, mz1 }, metal, Enum.Material.Metal)
	local dome = basePart(
		"Part",
		mailbox,
		"Top",
		Vector3.new(mz1 - mz0, mw, mw),
		CFrame.new(mx, my + mh, (mz0 + mz1) / 2) * CFrame.Angles(0, math.rad(90), 0),
		metal,
		Enum.Material.Metal
	)
	dome.Shape = Enum.PartType.Cylinder
	-- Door at the street end, with a small latch
	box(
		mailbox,
		"Door",
		{ mx - mw / 2 - 0.03, my - 0.03, mz0 - 0.08 },
		{ mx + mw / 2 + 0.03, my + mh, mz0 },
		metal,
		Enum.Material.Metal
	)
	local doorTop = basePart(
		"Part",
		mailbox,
		"DoorTop",
		Vector3.new(0.08, mw + 0.06, mw + 0.06),
		CFrame.new(mx, my + mh, mz0 - 0.04) * CFrame.Angles(0, math.rad(90), 0),
		metal,
		Enum.Material.Metal
	)
	doorTop.Shape = Enum.PartType.Cylinder
	box(
		mailbox,
		"Latch",
		{ mx - 0.12, my + mh + 0.25, mz0 - 0.16 },
		{ mx + 0.12, my + mh + 0.4, mz0 - 0.08 },
		COLORS.Knob,
		Enum.Material.Metal
	)
	-- Flag (down) on the house-side face
	local flagRed = Color3.fromRGB(178, 40, 36)
	box(
		mailbox,
		"FlagArm",
		{ mx + mw / 2, my + 0.6, mz0 + 0.5 },
		{ mx + mw / 2 + 0.06, my + 0.72, mz1 - 0.3 },
		flagRed,
		Enum.Material.Metal
	)
	box(
		mailbox,
		"Flag",
		{ mx + mw / 2, my + 0.35, mz0 + 0.3 },
		{ mx + mw / 2 + 0.06, my + 0.85, mz0 + 0.8 },
		flagRed,
		Enum.Material.Metal
	)
	-- Address on both sides (the longest, "9 Birch Ct", fits on one line)
	for _, side in { -1, 1 } do
		local face = mx + side * (mw / 2 + 0.01)
		local label = box(
			mailbox,
			"Address",
			{ math.min(face, face + side * 0.02), my + 0.04, mz0 + 0.85 },
			{ math.max(face, face + side * 0.02), my + 0.58, mz1 - 0.08 },
			metal
		)
		label.Transparency = 1
		noCollide(label)
		sign(label, address, if side == 1 then "Right" else "Left", COLORS.White).LightInfluence = 1
	end

	-- Tree in the side yard between this house and its western neighbor
	if GREYBOX_HOUSES then
		tree(lot, X(-4), Z(54), 0.9)
	end
	return lot
end

section("Houses", function()
	local root = folder(nil, "Houses")
	local oak = folder(root, "OakLn")
	local birch = folder(root, "BirchCt")
	local oakNumbers = { 12, 14, 16, 18 }
	local birchNumbers = { 3, 5, 7, 9 }
	for i, cx in LOT_CENTERS_X do
		buildLot(oak, "Oak Ln", oakNumbers[i], cx, OAK_FRONT_Z, i)
		buildLot(birch, "Birch Ct", birchNumbers[i], cx, BIRCH_FRONT_Z, i + 4)
	end
	return root
end)

section("Shops", function()
	local root = folder(nil, "Shops")
	local front = -ROAD_HALF - WALK -- -22
	box(
		root,
		"Plaza",
		{ ROAD_HALF + WALK, 0, -34 },
		{ 226, CURB, front },
		COLORS.Sidewalk,
		Enum.Material.Concrete
	)
	local shops = {
		{
			id = "Grocery",
			name = "MAPLE MARKET",
			x0 = 26,
			x1 = 72,
			color = COLORS.Brick,
			awning = COLORS.AwningGreen,
			material = Enum.Material.Brick,
		},
		{
			id = "BikeShop",
			name = "SPOKE & PEDAL",
			x0 = 80,
			x1 = 120,
			color = Color3.fromRGB(214, 204, 184),
			awning = COLORS.AwningRed,
			material = Enum.Material.Plaster,
		},
		{
			id = "Clothing",
			name = "THREADS",
			x0 = 128,
			x1 = 168,
			color = Color3.fromRGB(200, 192, 176),
			awning = COLORS.AwningNavy,
			material = Enum.Material.Limestone,
		},
		{
			id = "Hardware",
			name = "HARTWELL HARDWARE",
			x0 = 178,
			x1 = 218,
			color = Color3.fromRGB(150, 58, 48),
			awning = COLORS.AwningNavy,
			material = Enum.Material.WoodPlanks,
		},
	}
	for _, s in shops do
		local m = model(root, s.id, { ShopId = s.id })
		local z0, z1, H = -64, -34, 16
		if not GREYBOX_SHOPS then
			local site = box(m, "Site", { s.x0, 0, z0 }, { s.x1, H, z1 }, s.color, s.material)
			site.Transparency = 1
			site.CanCollide = false
			site.CanQuery = false
			site.CanTouch = false
			site.CastShadow = false
			continue
		end
		box(m, "Building", { s.x0, 0, z0 }, { s.x1, H, z1 }, s.color, s.material)
		box(
			m,
			"Storefront",
			{ s.x0 + 4, CURB, z1 - 0.1 },
			{ s.x1 - 4, 10, z1 + 0.2 },
			COLORS.Glass,
			Enum.Material.Glass
		).Reflectance =
			0.2
		local doorX = (s.x0 + s.x1) / 2
		box(m, "Door", { doorX - 3, CURB, z1 }, { doorX + 3, 9, z1 + 0.3 }, COLORS.Navy)
		-- Awning tilted out over the sidewalk
		local cf = CFrame.new((s.x0 + s.x1) / 2, 11.2, z1 + 2.6) * CFrame.Angles(math.rad(-18), 0, 0)
		basePart("Part", m, "Awning", Vector3.new(s.x1 - s.x0, 0.5, 5.6), cf, s.awning, Enum.Material.Fabric)
		local signPart = box(
			m,
			"SignBoard",
			{ s.x0 + 4, 12.5, z1 },
			{ s.x1 - 4, 15.5, z1 + 0.3 },
			COLORS.White
		)
		sign(signPart, s.name, "Back", COLORS.Navy)
		box(
			m,
			"RoofCap",
			{ s.x0 - 0.5, H, z0 - 0.5 },
			{ s.x1 + 0.5, H + 1.2, z1 + 0.5 },
			COLORS.Coping,
			Enum.Material.Concrete
		)
	end
	-- Bike rack in front of Spoke & Pedal (bicycle purchase spot, Day 11)
	if GREYBOX_SHOPS then
		local rack = model(root, "BikeRack", { ShopId = "BikeShop" })
		for i = 0, 3 do
			box(rack, "Hoop", { 92 + i * 4, CURB, -27.2 }, { 92.4 + i * 4, CURB + 3, -26.8 }, COLORS.Navy).Material =
				Enum.Material.Metal
		end
		box(rack, "Rail", { 92, CURB + 2.6, -27.2 }, { 104.4, CURB + 3, -26.8 }, COLORS.Navy).Material =
			Enum.Material.Metal
	end

	-- Community center
	if GREYBOX_COMMUNITY_CENTER then
		local cc = model(root, "CommunityCenter", { PlaceId = "CommunityCenter" })
		box(
			cc,
			"Building",
			{ 40, 0, -150 },
			{ 120, 18, -104 },
			Color3.fromRGB(196, 188, 170),
			Enum.Material.Limestone
		)
		box(cc, "RoofCap", { 39, 18, -151 }, { 121, 19.5, -103 }, COLORS.Coping, Enum.Material.Concrete)
		box(cc, "Doors", { 74, 0, -104 }, { 86, 10, -103.7 }, COLORS.Glass, Enum.Material.Glass).Reflectance =
			0.2
		local ccSign = box(cc, "SignBoard", { 60, 12, -104 }, { 100, 16, -103.7 }, COLORS.White)
		sign(ccSign, "MAPLEWOOD COMMUNITY CENTER", "Back", COLORS.Navy)
		box(cc, "Path", { 73, 0, -103 }, { 79, CURB, -34 }, COLORS.Sidewalk, Enum.Material.Concrete)
	else
		-- the path from Main Street to the center's south walk (z -66.3)
		box(
			root,
			"CommunityCenterPath",
			{ 73, 0, -66.3 },
			{ 79, CURB, -34 },
			COLORS.Sidewalk,
			Enum.Material.Concrete
		)
	end
	return root
end)

section("Park", function()
	local root = model(nil, "MaplewoodPark", { PlaceId = "Park" })
	local x0, x1, z0, z1 = -190, -110, -190, -30
	box(root, "Lawn", { x0, 0, z0 }, { x1, 0.25, z1 }, COLORS.ParkGrass, Enum.Material.Grass):SetAttribute(
		"TerrainGrass",
		"Replace"
	)
	if not GREYBOX_PARK then
		return root
	end
	-- Loop path
	local p = 0.3
	box(root, "Path", { x0 + 10, 0, z0 + 10 }, { x1 - 10, p, z0 + 16 }, COLORS.Gravel, Enum.Material.Pebble)
	box(root, "Path", { x0 + 10, 0, z1 - 16 }, { x1 - 10, p, z1 - 10 }, COLORS.Gravel, Enum.Material.Pebble)
	box(root, "Path", { x0 + 10, 0, z0 + 10 }, { x0 + 16, p, z1 - 10 }, COLORS.Gravel, Enum.Material.Pebble)
	box(root, "Path", { x1 - 16, 0, z0 + 10 }, { x1 - 10, p, z1 - 10 }, COLORS.Gravel, Enum.Material.Pebble)
	box(root, "Path", { x1 - 10, 0, -58 }, { -98, p, -52 }, COLORS.Gravel, Enum.Material.Pebble) -- to the apartment side
	-- Pond and fountain
	cylinder(root, "PondEdge", -150, -110, 0, 0.6, 34, COLORS.Sidewalk, Enum.Material.Concrete)
	local pond = cylinder(root, "Pond", -150, -110, 0, 0.7, 30, COLORS.Water, Enum.Material.Glass)
	pond.Transparency = 0.15
	cylinder(root, "Fountain", -150, -110, 0, 4, 3, COLORS.White, Enum.Material.Marble)
	-- Benches
	for _, b in { { -172, -70 }, { -128, -70 }, { -172, -150 }, { -128, -150 } } do
		local m = model(root, "Bench")
		box(
			m,
			"Seat",
			{ b[1] - 4, 1.6, b[2] - 1 },
			{ b[1] + 4, 2, b[2] + 1 },
			COLORS.Wood,
			Enum.Material.Wood
		)
		box(
			m,
			"Back",
			{ b[1] - 4, 2, b[2] + 0.6 },
			{ b[1] + 4, 4, b[2] + 1 },
			COLORS.Wood,
			Enum.Material.Wood
		)
		box(
			m,
			"LegL",
			{ b[1] - 3.6, 0, b[2] - 0.8 },
			{ b[1] - 3, 1.6, b[2] + 0.8 },
			COLORS.Navy,
			Enum.Material.Metal
		)
		box(
			m,
			"LegR",
			{ b[1] + 3, 0, b[2] - 0.8 },
			{ b[1] + 3.6, 1.6, b[2] + 0.8 },
			COLORS.Navy,
			Enum.Material.Metal
		)
	end
	-- Park sign by the street
	local plate = box(root, "Sign", { -160, 0.3, -30.5 }, { -140, 4.3, -30 }, COLORS.Emerald)
	sign(plate, "MAPLEWOOD PARK", "Back", COLORS.White)
	-- Trees
	local trees = folder(root, "Trees")
	for _, t in
		{
			{ -182, -182 },
			{ -118, -182 },
			{ -182, -38 },
			{ -118, -38 },
			{ -182, -110 },
			{ -118, -110 },
			{ -150, -182 },
			{ -150, -40 },
			{ -170, -95 },
			{ -130, -128 },
		}
	do
		tree(trees, t[1], t[2], 1.1)
	end
	return root
end)

section("Trees", function()
	local root = folder(nil, "StreetTrees")
	-- Along Main Street, just behind the sidewalk (not on it): between the lots and past the ends of
	-- the block. Never on a front lawn, which is a mowing job.
	for _, x in { -190, -168, -90, 90, 168, 190 } do
		tree(root, x, ROAD_HALF + WALK + 5, 0.8)
	end
	-- North of the apartment, east side fill, and the corners of the map
	for _, t in
		{
			{ -90, -80 },
			{ -60, -90 },
			{ -36, -120 },
			{ -80, -150 },
			{ -50, -180 },
			{ 30, -180 },
			{ 140, -120 },
			{ 170, -160 },
			{ 185, -90 },
			{ 140, -180 },
			{ -190, HALF - 10 },
			{ 190, HALF - 10 },
			{ 0 - 40, HALF - 5 },
			{ 40, HALF - 5 },
		}
	do
		tree(root, t[1], t[2], 1)
	end
	return root
end)

section("TreeLine", function()
	-- Woods around the edge of the neighborhood: frames the area and hides the open ground
	-- between Maplewood and the city.
	local root = folder(nil, "TreeLine")
	local r = rng(3, 17)
	-- (2026-12-14, your call) The perimeter is thinned by 15%: these 23 spots of the north back row
	-- (spot 1 = the west end, x about -292; 38 spots) stay empty. They were the least visible
	-- tree-line trees, hidden behind the front row. The trees themselves are kept in the place, in
	-- ServerStorage.TreeLineThinned. Each tree's look is seeded by its own position, so leaving these
	-- out changes no other tree. Details: docs/gameplay/PERFORMANCE_RESULTS_2026-12-14.md.
	local THINNED_BACK_ROW = {}
	for _, spot in { 1, 3, 4, 5, 7, 8, 12, 15, 17, 19, 21, 22, 23, 25, 26, 27, 28, 30, 32, 34, 36, 37, 38 } do
		THINNED_BACK_ROW[spot] = true
	end
	for _, row in { -HALF - 18, -HALF - 34 } do
		local spot = 0
		for x = -300, 300, 16 do
			spot += 1
			-- (the random numbers are drawn for every spot, so the rows keep their exact positions)
			local tx = x + r(-5, 5) + (if row == -HALF - 34 then 8 else 0)
			local tz = row + r(-4, 4)
			local scale = r(0.95, 1.45)
			if not (row == -HALF - 34 and THINNED_BACK_ROW[spot]) then
				tree(root, tx, tz, scale, "Woods")
			end
		end
	end
	for x = -300, 300, 20 do
		tree(root, x + r(-5, 5), HALF + 20 + r(-4, 4), r(0.9, 1.3), "Woods")
	end
	for z = -HALF, HALF, 20 do
		tree(root, -HALF - 20 + r(-4, 4), z + r(-5, 5), r(0.9, 1.3), "Woods")
		tree(root, HALF + 20 + r(-4, 4), z + r(-5, 5), r(0.9, 1.3), "Woods")
	end
	return root
end)

section("Skyline", function()
	-- Distant downtown (future districts): glass and stone towers with setbacks, floor lines,
	-- window strips, parapets and rooftop equipment. The Atmosphere haze in Lighting softens it.
	-- Not reachable; no collision or shadows.
	local root = folder(nil, "Skyline")
	if not GREYBOX_SKYLINE then
		return root
	end
	local r = rng(11, 29)
	-- Facade finishes. Glass curtain walls in several tints, plus solid facades (stone, concrete,
	-- brick, metal panel) that get punched window bands. Weighted so no one color dominates.
	local DARK_WINDOW = Color3.fromRGB(32, 36, 40)
	local FINISHES = {
		{ name = "blue glass", color = Color3.fromRGB(58, 76, 90), glass = true, weight = 2 },
		{ name = "black glass", color = Color3.fromRGB(26, 28, 32), glass = true, weight = 1 },
		{ name = "bronze glass", color = Color3.fromRGB(84, 68, 54), glass = true, weight = 2 },
		{ name = "silver glass", color = Color3.fromRGB(148, 154, 158), glass = true, weight = 2 },
		{ name = "green-gray glass", color = Color3.fromRGB(78, 92, 86), glass = true, weight = 1 },
		{
			name = "dark gray concrete",
			color = Color3.fromRGB(92, 94, 96),
			material = Enum.Material.Concrete,
			weight = 2,
		},
		{
			name = "light gray stone",
			color = Color3.fromRGB(198, 196, 190),
			material = Enum.Material.Limestone,
			weight = 2,
		},
		{
			name = "white concrete",
			color = Color3.fromRGB(222, 220, 214),
			material = Enum.Material.Concrete,
			weight = 1,
		},
		{
			name = "brown brick",
			color = Color3.fromRGB(118, 78, 60),
			material = Enum.Material.Brick,
			weight = 2,
		},
		{
			name = "tan stone",
			color = Color3.fromRGB(178, 160, 134),
			material = Enum.Material.Sandstone,
			weight = 2,
		},
		{
			name = "charcoal panel",
			color = Color3.fromRGB(56, 58, 62),
			material = Enum.Material.Metal,
			weight = 1,
		},
		{
			name = "warm gray panel",
			color = Color3.fromRGB(132, 126, 118),
			material = Enum.Material.Metal,
			weight = 1,
		},
	}
	local totalWeight = 0
	for _, f in FINISHES do
		totalWeight += f.weight
	end
	local function pickFinish()
		local roll = r(0, totalWeight)
		for _, f in FINISHES do
			roll -= f.weight
			if roll <= 0 then
				return f
			end
		end
		return FINISHES[#FINISHES]
	end
	-- Slight per-building shade shift so two towers with the same finish still differ a little.
	local function shade(c: Color3, amount: number): Color3
		return Color3.new(
			math.clamp(c.R + amount, 0, 1),
			math.clamp(c.G + amount, 0, 1),
			math.clamp(c.B + amount, 0, 1)
		)
	end
	local function deco(p)
		noCollide(p)
		p.CastShadow = false
		return p
	end

	local function tower(x: number, z: number, w: number, d: number, h: number)
		local m = model(root, "Tower")
		local finish = pickFinish()
		local glassy = finish.glass == true
		local color = shade(finish.color, r(-0.03, 0.03))
		local material = if glassy then Enum.Material.Glass else finish.material
		-- Trim (floor lines, mullions) is a little lighter than dark facades and darker than light ones.
		local lum = color.R * 0.3 + color.G * 0.59 + color.B * 0.11
		local trim = shade(color, if lum < 0.45 then 0.12 else -0.14)
		local tiers = if h > 140 then 3 elseif h > 70 then 2 else 1
		local y, tw, td = 0, w, d
		for i = 1, tiers do
			local th = if i == tiers then h - y else h * (if i == 1 then 0.55 else 0.25)
			local body = deco(
				box(
					m,
					"Body",
					{ x - tw / 2, y, z - td / 2 },
					{ x + tw / 2, y + th, z + td / 2 },
					color,
					material
				)
			)
			if glassy then
				body.Reflectance = 0.25
			end
			-- Floor lines (every 6 studs ~ one story)
			local lineColor = trim
			for fy = y + 6, y + th - 2, 6 do
				deco(
					box(
						m,
						"FloorLine",
						{ x - tw / 2 - 0.2, fy, z - td / 2 - 0.2 },
						{ x + tw / 2 + 0.2, fy + 0.5, z + td / 2 + 0.2 },
						lineColor,
						Enum.Material.Metal
					)
				)
			end
			-- City-facing (south) side: solid facades get vertical window bands; glass curtain walls
			-- get thin mullions so they read as panels, not one sheet.
			if not glassy then
				local cols = math.max(2, math.floor(tw / 5))
				for c = 0, cols - 1 do
					local cx = x - tw / 2 + (c + 0.5) * tw / cols
					local half = tw / cols * 0.3
					local strip = deco(
						box(
							m,
							"WindowBand",
							{ cx - half, y + 1.5, z + td / 2 },
							{ cx + half, y + th - 1, z + td / 2 + 0.15 },
							DARK_WINDOW,
							Enum.Material.Glass
						)
					)
					strip.Reflectance = 0.2
				end
			else
				local cols = math.max(2, math.floor(tw / 4))
				for c = 1, cols - 1 do
					local cx = x - tw / 2 + c * tw / cols
					deco(
						box(
							m,
							"Mullion",
							{ cx - 0.2, y, z + td / 2 },
							{ cx + 0.2, y + th, z + td / 2 + 0.2 },
							trim,
							Enum.Material.Metal
						)
					)
				end
			end
			deco(
				box(
					m,
					"Parapet",
					{ x - tw / 2 - 0.3, y + th, z - td / 2 - 0.3 },
					{ x + tw / 2 + 0.3, y + th + 1.2, z + td / 2 + 0.3 },
					Color3.fromRGB(118, 118, 116),
					Enum.Material.Concrete
				)
			)
			y += th
			if i < tiers then
				tw *= 0.78
				td *= 0.78
			end
		end
		-- Rooftop equipment
		for _ = 1, 2 do
			local mw = tw * r(0.2, 0.35)
			local ox, oz = r(-tw / 4, tw / 4), r(-td / 4, td / 4)
			deco(
				box(
					m,
					"Mechanical",
					{ x + ox - mw / 2, y + 1.2, z + oz - mw / 2 },
					{ x + ox + mw / 2, y + 1.2 + r(3, 6), z + oz + mw / 2 },
					Color3.fromRGB(150, 150, 146),
					Enum.Material.Metal
				)
			)
		end
		if h > 170 then
			deco(
				cylinder(
					m,
					"Spire",
					x,
					z,
					y + 1.2,
					r(20, 40),
					1.2,
					Color3.fromRGB(170, 170, 170),
					Enum.Material.Metal
				)
			)
		end
	end

	-- Three rows: low-rise edge of town, mid-rise, then the tall downtown core
	local rows = {
		{ z = -300, depth = 10, w = { 22, 38 }, h = { 18, 40 }, gap = { 6, 18 } },
		{ z = -390, depth = 20, w = { 20, 38 }, h = { 50, 130 }, gap = { 4, 14 } },
		{ z = -490, depth = 25, w = { 28, 50 }, h = { 100, 230 }, gap = { 6, 16 } },
	}
	for _, row in rows do
		local x = -360
		while x < 360 do
			local w = r(row.w[1], row.w[2])
			local d = w * r(0.8, 1.2)
			tower(x + w / 2, row.z + r(-row.depth, row.depth), w, d, r(row.h[1], row.h[2]))
			x += w + r(row.gap[1], row.gap[2])
		end
	end
	return root
end)

section("Grass", function()
	-- Where real terrain grass (with blades) grows. Roblox only grows grass blades on Terrain, and Rojo
	-- can't sync terrain, so this section only marks the spots; GrassService fills them with terrain
	-- when the game starts. The neighborhood is split into 4-stud cells (one terrain voxel, so terrain
	-- edges stay crisp). A cell gets bladed Grass if nothing hard sits on the ground there (roads,
	-- sidewalks, driveways, paths, flower beds, buildings, water), with a margin so blades don't poke
	-- through edges. The rest of the area gets bladeless LeafyGrass terrain.
	local root = folder(nil, "Grass")
	local A, C = GRASS_AREA, GRASS_CELL
	root:SetAttribute("AreaHalfSize", A)
	local n = (2 * A) // C
	local MARGIN = 0.5
	local blocked: { [number]: boolean } = {}

	local function inTree(p: any): boolean
		local node = p.Parent
		while node do
			if node.Name == "Tree" then
				return true
			end
			node = node.Parent
		end
		return false
	end

	local blockers = {}
	for _, name in { "Roads", "Apartment", "Houses", "Shops", "Park" } do
		for _, p in sections[name]():GetDescendants() do
			if
				p:IsA("BasePart")
				and p.Transparency < 0.95
				and p:GetAttribute("TerrainGrass") == nil
				and not inTree(p)
			then
				local cf, s = p.CFrame, p.Size
				local x0, x1, y0, y1, z0, z1 =
					math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
				for _, sx in { -0.5, 0.5 } do
					for _, sy in { -0.5, 0.5 } do
						for _, sz in { -0.5, 0.5 } do
							local w = cf:PointToWorldSpace(Vector3.new(sx * s.X, sy * s.Y, sz * s.Z))
							x0, x1 = math.min(x0, w.X), math.max(x1, w.X)
							y0, y1 = math.min(y0, w.Y), math.max(y1, w.Y)
							z0, z1 = math.min(z0, w.Z), math.max(z1, w.Z)
						end
					end
				end
				-- Only things on the ground; thin posts (signs, mailboxes, lamp poles) can stand in grass.
				local thin = (x1 - x0) < 1.2 and (z1 - z0) < 1.2
				if y0 < 1 and y1 > -0.5 and not thin then
					table.insert(blockers, { x0, x1, z0, z1 })
					local i0 = math.max(0, math.floor((x0 - MARGIN + A) / C))
					local i1 = math.min(n - 1, math.ceil((x1 + MARGIN + A) / C) - 1)
					local j0 = math.max(0, math.floor((z0 - MARGIN + A) / C))
					local j1 = math.min(n - 1, math.ceil((z1 + MARGIN + A) / C) - 1)
					for i = i0, i1 do
						for j = j0, j1 do
							blocked[i * n + j] = true
						end
					end
				end
			end
		end
	end

	-- Merge free cells into as few rectangles as possible (greedy: run along X, then grow along Z).
	local used: { [number]: boolean } = {}
	local function free(i: number, j: number): boolean
		local k = i * n + j
		return not blocked[k] and not used[k]
	end
	local zones, grassCells = {}, 0
	for j = 0, n - 1 do
		for i = 0, n - 1 do
			if free(i, j) then
				local i2 = i
				while i2 + 1 < n and free(i2 + 1, j) do
					i2 += 1
				end
				local j2 = j
				local function rowFree(jj: number): boolean
					for ii = i, i2 do
						if not free(ii, jj) then
							return false
						end
					end
					return true
				end
				while j2 + 1 < n and rowFree(j2 + 1) do
					j2 += 1
				end
				for ii = i, i2 do
					for jj = j, j2 do
						used[ii * n + jj] = true
					end
				end
				grassCells += (i2 - i + 1) * (j2 - j + 1)
				local zone = box(
					root,
					"Zone",
					{ -A + i * C, -1, -A + j * C },
					{ -A + (i2 + 1) * C, 0, -A + (j2 + 1) * C },
					COLORS.Grass,
					Enum.Material.Grass
				)
				zone.Transparency = 1
				zone.CastShadow = false
				noCollide(zone)
				table.insert(zones, { -A + i * C, -A + j * C, (i2 - i + 1) * C, (j2 - j + 1) * C })
			end
		end
	end
	print(
		string.format(
			"grass: %d zones, %.0f%% of the neighborhood has grass blades",
			#zones,
			grassCells / (n * n) * 100
		)
	)

	-- Debug view: build/grass-mask.svg (green = blades, gray = no blades, outlines = what blocked it)
	local S = 2
	local svg = {
		string.format(
			'<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">',
			2 * A * S,
			2 * A * S
		),
		string.format('<rect width="%d" height="%d" fill="rgb(150,150,150)"/>', 2 * A * S, 2 * A * S),
	}
	for _, z in zones do
		table.insert(
			svg,
			string.format(
				'<rect x="%d" y="%d" width="%d" height="%d" fill="rgb(96,150,70)" stroke="rgb(70,120,50)" stroke-width="0.5"/>',
				(z[1] + A) * S,
				(z[2] + A) * S,
				z[3] * S,
				z[4] * S
			)
		)
	end
	for _, b in blockers do
		table.insert(
			svg,
			string.format(
				'<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="none" stroke="rgb(60,60,60)" stroke-width="0.6"/>',
				(b[1] + A) * S,
				(b[3] + A) * S,
				(b[2] - b[1]) * S,
				(b[4] - b[3]) * S
			)
		)
	end
	table.insert(svg, "</svg>")
	if not fs.isDir("build") then
		fs.writeDir("build")
	end
	fs.writeFile("build/grass-mask.svg", table.concat(svg, "\n"))
	return root
end)
----------------------------------------------------------------------------------------------------
-- Walk-distance check: every job site must be within MAX_WALK_SECONDS of the spawn.
-- "Walk" = spawn -> door, then straight line from the door x DETOUR (lawns are open, but houses
-- are in the way). "Sidewalk" = door -> site along the street grid only, the slowest sensible route.
-- The check passes on "walk"; "sidewalk" is printed for comparison.
----------------------------------------------------------------------------------------------------
local DETOUR = 1.2

local function centerOf(p: any)
	local pos = p.CFrame.Position
	return pos.X, pos.Z
end

local function checkDistances(houses: any): boolean
	local maxStuds = WALK_SPEED * MAX_WALK_SECONDS
	local spawnToDoor = math.abs(DOOR.x - SPAWN.x) + math.abs(DOOR.z - SPAWN.z)
	local worst, worstGrid, ok = 0, 0, true
	print(string.format("%-12s %-11s %9s %13s", "Address", "Job", "walk (s)", "sidewalk (s)"))
	for _, p in houses:GetDescendants() do
		local job = p:GetAttribute("JobType")
		if job then
			local x, z = centerOf(p)
			local dx, dz = x - DOOR.x, z - DOOR.z
			local walk = spawnToDoor + math.sqrt(dx * dx + dz * dz) * DETOUR
			local grid = spawnToDoor + math.abs(dx) + math.abs(dz)
			worst = math.max(worst, walk / WALK_SPEED)
			worstGrid = math.max(worstGrid, grid / WALK_SPEED)
			if walk > maxStuds then
				ok = false
			end
			print(
				string.format(
					"%-12s %-11s %9.1f %13.1f%s",
					p:GetAttribute("Address"),
					job,
					walk / WALK_SPEED,
					grid / WALK_SPEED,
					if walk > maxStuds then "  TOO FAR" else ""
				)
			)
		end
	end
	print(
		string.format(
			"Farthest job site: %.1f s walking (%.1f s on sidewalks only), limit %d s -> %s",
			worst,
			worstGrid,
			MAX_WALK_SECONDS,
			if ok then "OK" else "FAIL"
		)
	)
	return ok
end

----------------------------------------------------------------------------------------------------
-- Main
----------------------------------------------------------------------------------------------------
local function write(name: string, root: any)
	root.Name = name
	if not fs.isDir(OUT_DIR) then
		fs.writeDir(OUT_DIR)
	end
	fs.writeFile(`{OUT_DIR}/{name}.rbxmx`, roblox.serializeModel({ root }, true))
	local count = #root:GetDescendants() + 1
	print(`wrote {OUT_DIR}/{name}.rbxmx ({count} instances)`)
end

local arg = process.args[1] or "all"
if arg == "check" then
	if not checkDistances(sections.Houses()) then
		process.exit(1)
	end
elseif arg == "all" then
	for _, name in sectionOrder do
		write(name, sections[name]())
	end
	if not checkDistances(sections.Houses()) then
		process.exit(1)
	end
elseif sections[arg] then
	write(arg, sections[arg]())
else
	error(`unknown section "{arg}". Sections: {table.concat(sectionOrder, ", ")}, all, check`)
end
