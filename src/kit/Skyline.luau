--!strict
-- The distant city north of Maplewood: the player's future. Three rows of buildings, 700 to 1150
-- studs out, getting taller toward the middle:
--   * glass towers with chamfered corners, vertical fins, setbacks and varied crowns (slanted, stepped
--     or a rooftop screen),
--   * round glass towers and thin glass slabs with sloped tops,
--   * stone setback towers with dark window bays, cornices and copper pyramid crowns (the old
--     financial district),
--   * brick and stone mid-rises with cornices, some with rooftop water tanks,
-- and one signature tower at the end of the Maple Ave view: tapering in five setbacks, with a lit
-- open crown and a spire. It is a landmark for later (attribute Landmark = "SignatureTower").
--
-- Atmospheric perspective: every color is blended toward the sky's haze by distance, so the far
-- rows are paler and lower in contrast than the near ones.
--
-- Mobile: nothing collides, casts shadows or takes raycasts, and each building's pieces are merged
-- by color into a few solids, so the whole city is a few hundred parts. No interiors.
--
-- The map's Skyline folder is empty (tools/build-map.luau, GREYBOX_SKYLINE = false).
-- Rebuild in Studio (Edit mode), then save the place:
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Skyline).build(); kit:Destroy()

local GeometryService = game:GetService("GeometryService")
local Workspace = game:GetService("Workspace")

local Build = require(script.Parent.Build)

local Skyline = {}

local V = Vector3.new

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local HAZE = rgb(188, 202, 216) -- the sky near the horizon
local VIEW_Z = 0 -- distances are measured from Main Street

local M = Enum.Material
local GLASS = {
	rgb(84, 106, 124), -- blue-gray
	rgb(148, 158, 166), -- silver
	rgb(56, 64, 74), -- dark slate
	rgb(112, 98, 84), -- bronze
	rgb(94, 110, 108), -- green-gray
}
local STONE = {
	{ color = rgb(206, 200, 186), material = M.Limestone },
	{ color = rgb(188, 172, 148), material = M.Sandstone },
	{ color = rgb(150, 148, 142), material = M.Granite },
	{ color = rgb(222, 220, 212), material = M.Concrete },
}
local BRICK = {
	{ color = rgb(136, 90, 72), material = M.Brick },
	{ color = rgb(156, 118, 92), material = M.Brick },
	{ color = rgb(112, 84, 74), material = M.Brick },
}
local WINDOW = rgb(46, 54, 62)
local COPPER = rgb(104, 146, 128)
local METAL = rgb(160, 164, 166)

----------------------------------------------------------------------------------------------------
-- One building: pieces collected by color and material, merged when it is done
----------------------------------------------------------------------------------------------------

type Building = {
	model: Model,
	haze: number,
	groups: { [string]: { BasePart } },
	reflect: { [string]: number },
}

local function newBuilding(parent: Instance, name: string, z: number): Building
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	-- 700 studs out: 0.22 toward the haze; 1150 out: 0.5
	local k = math.clamp(0.22 + (math.abs(z - VIEW_Z) - 700) / 450 * 0.28, 0.15, 0.6)
	return { model = m, haze = k, groups = {}, reflect = {} }
end

local function piece(
	b: Building,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	opts: { shape: Enum.PartType?, class: string?, reflect: number?, neon: boolean? }?
)
	local o = opts or {}
	local c = if o.neon then color else color:Lerp(HAZE, b.haze)
	local mat = if o.neon then M.Neon else material
	local p = Build.part(nil, "Piece", size, cf, {
		color = c,
		finish = { material = mat },
		collide = false,
		shadow = false,
		shape = o.shape,
		class = o.class,
	})
	local key = c:ToHex() .. mat.Name
	b.groups[key] = b.groups[key] or {}
	table.insert(b.groups[key], p)
	if o.reflect then
		b.reflect[key] = o.reflect
	end
end

-- A box from (x0, y0, z0) to (x1, y1, z1), world axes.
local function block(
	b: Building,
	x0: number,
	y0: number,
	z0: number,
	x1: number,
	y1: number,
	z1: number,
	color: Color3,
	material: Enum.Material,
	opts: any?
)
	local lo, hi = V(x0, y0, z0):Min(V(x1, y1, z1)), V(x0, y0, z0):Max(V(x1, y1, z1))
	piece(b, hi - lo, CFrame.new((lo + hi) / 2), color, material, opts)
end

-- An upright cylinder.
local function column(
	b: Building,
	x: number,
	z: number,
	y0: number,
	y1: number,
	r: number,
	color: Color3,
	material: Enum.Material,
	opts: any?
)
	local o = table.clone(opts or {})
	o.shape = Enum.PartType.Cylinder
	piece(
		b,
		V(y1 - y0, r * 2, r * 2),
		CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, 0, math.pi / 2),
		color,
		material,
		o
	)
end

-- A box footprint w x d with its corners cut back by c (an octagon when c > 0).
local function prism(
	b: Building,
	x: number,
	z: number,
	y0: number,
	y1: number,
	w: number,
	d: number,
	c: number,
	color: Color3,
	material: Enum.Material,
	opts: any?
)
	if c <= 0.01 then
		block(b, x - w / 2, y0, z - d / 2, x + w / 2, y1, z + d / 2, color, material, opts)
		return
	end
	block(b, x - w / 2, y0, z - d / 2 + c, x + w / 2, y1, z + d / 2 - c, color, material, opts)
	block(b, x - w / 2 + c, y0, z - d / 2, x + w / 2 - c, y1, z + d / 2, color, material, opts)
	local s = c * math.sqrt(2)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			piece(
				b,
				V(s, y1 - y0, s),
				CFrame.new(x + sx * (w / 2 - c), (y0 + y1) / 2, z + sz * (d / 2 - c))
					* CFrame.Angles(0, math.pi / 4, 0),
				color,
				material,
				opts
			)
		end
	end
end

local function finish(b: Building)
	for key, parts in b.groups do
		local result: BasePart = parts[1]
		if #parts > 1 then
			local ok, out = pcall(function()
				return GeometryService:UnionAsync(parts[1], table.move(parts, 2, #parts, 1, {}), {
					CollisionFidelity = Enum.CollisionFidelity.Box,
					RenderFidelity = Enum.RenderFidelity.Automatic,
					SplitApart = false,
				})
			end)
			if ok and out and out[1] then
				result = out[1]
				result.Color = parts[1].Color;
				(result :: any).UsePartColor = true
				result.Material = parts[1].Material
				for _, p in parts do
					p:Destroy()
				end
			else
				for _, p in parts do
					p.Parent = b.model
				end
				result = nil :: any
			end
		end
		if result then
			result.Name = "Piece"
			result.Parent = b.model
		end
		for _, p in (if result then { result } else parts) do
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = false
			p.Reflectance = (b.reflect[key] or 0) * (1 - b.haze)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Building types
----------------------------------------------------------------------------------------------------

type Rand = (number, number) -> number

local function pick<T>(r: Rand, list: { T }): T
	return list[math.clamp(math.floor(r(1, #list + 1)), 1, #list)]
end

-- Vertical fins down the three faces you can see (south, east, west) of a w x d block.
local function fins(
	b: Building,
	x: number,
	z: number,
	y0: number,
	y1: number,
	w: number,
	d: number,
	c: number,
	spacing: number,
	color: Color3
)
	local n = math.max(2, math.floor((w - 2 * c) / spacing))
	for i = 0, n do
		local fx = x - w / 2 + c + i * (w - 2 * c) / n
		block(b, fx - 0.3, y0, z + d / 2 - 0.1, fx + 0.3, y1, z + d / 2 + 0.5, color, M.Metal)
	end
	local m = math.max(2, math.floor((d - 2 * c) / spacing))
	for _, sx in { -1, 1 } do
		for i = 0, m do
			local fz = z - d / 2 + c + i * (d - 2 * c) / m
			block(
				b,
				x + sx * (w / 2 + 0.2),
				y0,
				fz - 0.3,
				x + sx * (w / 2 - 0.1),
				y1,
				fz + 0.3,
				color,
				M.Metal
			)
		end
	end
end

-- Thin ledges every `every` studs around a (chamfered) block.
local function bands(
	b: Building,
	x: number,
	z: number,
	y0: number,
	y1: number,
	w: number,
	d: number,
	c: number,
	every: number,
	color: Color3
)
	for y = y0 + every, y1 - 3, every do
		prism(b, x, z, y, y + 0.8, w + 0.6, d + 0.6, c, color, M.Metal)
	end
end

local function glassTower(parent: Instance, r: Rand, x: number, z: number, w: number, d: number, h: number)
	local b = newBuilding(parent, "GlassTower", z)
	local glass = pick(r, GLASS)
	local lum = glass.R * 0.3 + glass.G * 0.59 + glass.B * 0.11
	local trim = if lum < 0.4 then METAL else glass:Lerp(Color3.new(0, 0, 0), 0.35)
	local chamfer = if r(0, 1) < 0.55 then math.min(w, d) * 0.14 else 0
	local tiers = if h > 220 then 3 elseif h > 130 then 2 else 1
	local y, tw, td = 0, w, d
	for i = 1, tiers do
		local th = if i == tiers then h - y else h * (if i == 1 then 0.58 else 0.24)
		local c = chamfer * tw / w
		prism(b, x, z, y, y + th, tw, td, c, glass, M.Glass, { reflect = 0.18 })
		fins(b, x, z, y, y + th, tw, td, c, if r(0, 1) < 0.5 then 4.5 else 7, trim)
		bands(b, x, z, y, y + th, tw, td, c, 18, trim)
		y += th
		if i < tiers then
			prism(b, x, z, y, y + 1.2, tw + 0.8, td + 0.8, c, trim, M.Metal)
			tw *= 0.8
			td *= 0.8
		end
	end
	local crown = r(0, 1)
	if crown < 0.35 then
		-- a slanted top, rising to the north
		piece(
			b,
			V(tw, tw * 0.42, td),
			CFrame.new(x, y + tw * 0.21, z) * CFrame.Angles(0, math.pi, 0),
			glass,
			M.Glass,
			{ class = "WedgePart", reflect = 0.18 }
		)
	elseif crown < 0.7 then
		-- stepped top
		for s = 1, 3 do
			local k = 1 - s * 0.2
			prism(b, x, z, y, y + 6, tw * k, td * k, chamfer * k * tw / w, trim, M.Metal)
			y += 6
		end
	else
		-- a rooftop screen and a mast
		block(b, x - tw * 0.36, y, z - td * 0.36, x + tw * 0.36, y + 10, z + td * 0.36, trim, M.Metal)
		column(b, x + tw * 0.15, z, y + 10, y + 10 + r(18, 34), 0.5, METAL, M.Metal)
	end
	finish(b)
end

local function roundTower(parent: Instance, r: Rand, x: number, z: number, w: number, h: number)
	local b = newBuilding(parent, "RoundTower", z)
	local glass = pick(r, GLASS)
	local rad = w / 2
	column(b, x, z, 0, h, rad, glass, M.Glass, { reflect = 0.2 })
	for y = 14, h - 4, 14 do
		column(b, x, z, y, y + 0.9, rad + 0.35, METAL, M.Metal)
	end
	column(b, x, z, h, h + 8, rad * 0.8, METAL, M.Metal)
	column(b, x, z, h + 8, h + 12, rad * 0.55, glass, M.Glass, { reflect = 0.2 })
	finish(b)
end

local function slabTower(parent: Instance, r: Rand, x: number, z: number, w: number, h: number)
	local b = newBuilding(parent, "SlabTower", z)
	local glass = pick(r, GLASS)
	local d = w * 0.38
	block(b, x - w / 2, 0, z - d / 2, x + w / 2, h, z + d / 2, glass, M.Glass, { reflect = 0.18 })
	-- dark end walls and a sloped top across the width
	for _, sx in { -1, 1 } do
		block(
			b,
			x + sx * w / 2 - sx * 2.5,
			0,
			z - d / 2 - 0.3,
			x + sx * w / 2 + sx * 0.3,
			h,
			z + d / 2 + 0.3,
			WINDOW:Lerp(METAL, 0.3),
			M.Metal
		)
	end
	bands(b, x, z, 0, h, w, d, 0, 12, METAL)
	local rise = w * 0.32
	piece(
		b,
		V(d, rise, w),
		CFrame.new(x, h + rise / 2, z)
			* CFrame.Angles(0, if r(0, 1) < 0.5 then math.pi / 2 else -math.pi / 2, 0),
		glass,
		M.Glass,
		{ class = "WedgePart", reflect = 0.18 }
	)
	finish(b)
end

-- Dark window bays between stone piers on the south, east and west faces.
local function bays(
	b: Building,
	x: number,
	z: number,
	y0: number,
	y1: number,
	w: number,
	d: number,
	spacing: number
)
	local n = math.max(2, math.floor(w / spacing))
	for i = 0, n - 1 do
		local cx = x - w / 2 + (i + 0.5) * w / n
		local half = w / n * 0.28
		block(
			b,
			cx - half,
			y0 + 2,
			z + d / 2,
			cx + half,
			y1 - 2,
			z + d / 2 + 0.2,
			WINDOW,
			M.Glass,
			{ reflect = 0.1 }
		)
	end
	local m = math.max(2, math.floor(d / spacing))
	for _, sx in { -1, 1 } do
		for i = 0, m - 1 do
			local cz = z - d / 2 + (i + 0.5) * d / m
			local half = d / m * 0.28
			block(
				b,
				x + sx * w / 2,
				y0 + 2,
				cz - half,
				x + sx * (w / 2 + 0.2),
				y1 - 2,
				cz + half,
				WINDOW,
				M.Glass,
				{ reflect = 0.1 }
			)
		end
	end
end

-- The old financial district: stone setback towers with cornices and a copper crown.
local function stoneTower(parent: Instance, r: Rand, x: number, z: number, w: number, d: number, h: number)
	local b = newBuilding(parent, "StoneTower", z)
	local stone = pick(r, STONE)
	local trim = stone.color:Lerp(Color3.new(1, 1, 1), 0.25)
	local shares = { 0.46, 0.24, 0.14, 0.08 }
	local scales = { 1, 0.8, 0.62, 0.46 }
	local y = 0
	for i, share in shares do
		local th = h * share
		local tw, td = w * scales[i], d * scales[i]
		block(b, x - tw / 2, y, z - td / 2, x + tw / 2, y + th, z + td / 2, stone.color, stone.material)
		bays(b, x, z, y, y + th, tw, td, 4.2)
		block(
			b,
			x - tw / 2 - 0.8,
			y + th - 1.4,
			z - td / 2 - 0.8,
			x + tw / 2 + 0.8,
			y + th,
			z + td / 2 + 0.8,
			trim,
			stone.material
		)
		y += th
	end
	-- copper pyramid crown and a finial
	local cw = w * 0.4
	for s = 0, 4 do
		local k = 1 - s * 0.2
		block(b, x - cw * k / 2, y, z - cw * k / 2, x + cw * k / 2, y + 3.2, z + cw * k / 2, COPPER, M.Metal)
		y += 3.2
	end
	column(b, x, z, y, y + r(10, 20), 0.45, METAL, M.Metal)
	finish(b)
end

-- Brick or stone mid-rises at the edge of town: window bays, a cornice, sometimes a water tank.
local function midRise(parent: Instance, r: Rand, x: number, z: number, w: number, d: number, h: number)
	local b = newBuilding(parent, "MidRise", z)
	local wall = if r(0, 1) < 0.65 then pick(r, BRICK) else pick(r, STONE)
	local cornice = wall.color:Lerp(Color3.new(1, 1, 1), 0.3)
	block(b, x - w / 2, 0, z - d / 2, x + w / 2, h, z + d / 2, wall.color, wall.material)
	bays(b, x, z, 0, h, w, d, 4)
	block(
		b,
		x - w / 2 - 0.7,
		h,
		z - d / 2 - 0.7,
		x + w / 2 + 0.7,
		h + 1.6,
		z + d / 2 + 0.7,
		cornice,
		M.Concrete
	)
	if r(0, 1) < 0.45 then
		-- a wooden water tank on a steel stand
		local tx, tz = x + r(-w / 4, w / 4), z + r(-d / 4, d / 4)
		for _, o in { { -2, -2 }, { 2, -2 }, { -2, 2 }, { 2, 2 } } do
			block(
				b,
				tx + o[1] - 0.3,
				h + 1.6,
				tz + o[2] - 0.3,
				tx + o[1] + 0.3,
				h + 7,
				tz + o[2] + 0.3,
				WINDOW,
				M.Metal
			)
		end
		column(b, tx, tz, h + 7, h + 14, 3.2, rgb(124, 96, 72), M.Wood)
		column(b, tx, tz, h + 14, h + 15.5, 2.2, rgb(124, 96, 72), M.Wood)
	else
		block(b, x - w * 0.2, h + 1.6, z - d * 0.2, x + w * 0.1, h + 6, z + d * 0.1, METAL, M.Metal)
	end
	finish(b)
end

----------------------------------------------------------------------------------------------------
-- The signature tower
----------------------------------------------------------------------------------------------------

local SIGNATURE = V(0, 0, -1000) -- straight up Maple Ave from the Main Street intersection

local function signatureTower(parent: Instance)
	local b = newBuilding(parent, "SignatureTower", SIGNATURE.Z)
	b.model:SetAttribute("Landmark", "SignatureTower")
	b.haze = 0.26 -- a little clearer than its neighbors, so it stands out
	local x, z = SIGNATURE.X, SIGNATURE.Z
	local glass = rgb(74, 98, 120)
	local silver = rgb(196, 202, 206)
	-- a stone podium
	prism(b, x, z, 0, 36, 84, 84, 12, rgb(208, 202, 190), M.Limestone)
	bays(b, x, z, 0, 36, 84, 84, 7)
	-- five tapering tiers of glass, each set back with a silver ledge
	local y = 36
	local widths = { 58, 52, 46, 39, 31 }
	local heights = { 120, 100, 84, 64, 44 }
	for i, tw in widths do
		local th = heights[i]
		local c = tw * 0.18
		prism(b, x, z, y, y + th, tw, tw, c, glass, M.Glass, { reflect = 0.22 })
		fins(b, x, z, y, y + th, tw, tw, c, 4, silver)
		prism(b, x, z, y + th - 1.5, y + th, tw + 1.4, tw + 1.4, c + 0.4, silver, M.Metal)
		y += th
	end
	-- the open crown: four tall blades at the corners, a lit ring and a spire
	local top = y
	local cw = widths[#widths]
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			piece(
				b,
				V(1.6, 46, 8),
				CFrame.new(x + sx * cw * 0.36, top + 23, z + sz * cw * 0.36)
					* CFrame.Angles(0, sx * sz * math.pi / 4, 0),
				silver,
				M.Metal
			)
		end
	end
	prism(
		b,
		x,
		z,
		top + 30,
		top + 31.2,
		cw * 0.82,
		cw * 0.82,
		cw * 0.18,
		rgb(255, 228, 176),
		M.Neon,
		{ neon = true }
	)
	prism(b, x, z, top + 44, top + 45, cw * 0.86, cw * 0.86, cw * 0.18, silver, M.Metal)
	column(b, x, z, top, top + 50, 2.4, silver, M.Metal)
	column(b, x, z, top + 50, top + 80, 1.2, silver, M.Metal)
	column(b, x, z, top + 80, top + 104, 0.5, silver, M.Metal)
	finish(b)
	-- a soft warm glow in the crown (the only light in the city)
	local glow = Build.part(b.model, "CrownGlow", V(1, 1, 1), CFrame.new(x, top + 31, z), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	glow.CanQuery = false
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 222, 170)
	light.Brightness = 2
	light.Range = 40
	light.Parent = glow
end

----------------------------------------------------------------------------------------------------

-- Seeded random numbers in [a, b).
local function rng(seed: number): Rand
	local r = Random.new(seed)
	return function(a: number, b: number): number
		return a + r:NextNumber() * (b - a)
	end
end

type Row = {
	z: number,
	jitter: number,
	half: number, -- x from -half to half
	w: { number },
	h: { number },
	gap: { number },
	kinds: { { any } }, -- { weight, "kind" }
}

local ROWS: { Row } = {
	{
		z = -700,
		jitter = 18,
		half = 1100,
		w = { 30, 56 },
		h = { 44, 110 },
		gap = { 8, 22 },
		kinds = { { 6, "mid" }, { 2, "stone" }, { 2, "glass" } },
	},
	{
		z = -865,
		jitter = 26,
		half = 900,
		w = { 30, 54 },
		h = { 96, 230 },
		gap = { 8, 20 },
		kinds = { { 4, "glass" }, { 3, "stone" }, { 1, "round" }, { 1, "slab" }, { 1, "mid" } },
	},
	{
		z = -1060,
		jitter = 40,
		half = 640,
		w = { 34, 60 },
		h = { 160, 350 },
		gap = { 10, 24 },
		kinds = { { 4, "glass" }, { 2, "stone" }, { 1.5, "round" }, { 2, "slab" } },
	},
}

local function pickKind(r: Rand, kinds: { { any } }): string
	local total = 0
	for _, k in kinds do
		total += k[1]
	end
	local roll = r(0, total)
	for _, k in kinds do
		roll -= k[1]
		if roll <= 0 then
			return k[2]
		end
	end
	return kinds[#kinds][2]
end

-- Builds the rows given (all three by default). Merging is slow, so it yields as it goes.
function Skyline.build(rows: { number }?): Model
	local root = Workspace:FindFirstChild("Skyline") :: Model?
	if not rows or not root then
		if root then
			root:Destroy()
		end
		root = Instance.new("Model")
		local m = root :: Model
		m.Name = "Skyline"
		m.Parent = Workspace
		-- ground under the city, beyond the map's land (which ends at z -640)
		local ground = Build.box(m, "CityGround", CFrame.new(), V(-1500, -2, -1400), V(1500, -0.05, -638), {
			color = rgb(110, 118, 104):Lerp(HAZE, 0.25),
			finish = { material = M.Concrete },
			collide = false,
			shadow = false,
		})
		ground.CanQuery = false
		ground.CanTouch = false
	end
	local m = root :: Model
	for i, row in ROWS do
		if rows == nil or table.find(rows, i) then
			local folder = m:FindFirstChild("Row" .. i) or Instance.new("Folder")
			folder.Name = "Row" .. i
			folder:ClearAllChildren()
			folder.Parent = m
			local r = rng(100 + i)
			local x = -row.half
			while x < row.half do
				local w = r(row.w[1], row.w[2])
				local cx = x + w / 2
				-- leave room around the signature tower
				if i == 3 and math.abs(cx - SIGNATURE.X) < 70 then
					x = SIGNATURE.X + 70
					continue
				end
				-- taller toward the middle of town
				local central = 1 - math.min(1, math.abs(cx) / row.half) ^ 1.4 * 0.55
				local h = r(row.h[1], row.h[2]) * central
				local d = w * r(0.75, 1.15)
				local z = row.z + r(-row.jitter, row.jitter)
				local kind = pickKind(r, row.kinds)
				if kind == "glass" then
					glassTower(folder, r, cx, z, w, d, h)
				elseif kind == "stone" then
					stoneTower(folder, r, cx, z, w, d, h)
				elseif kind == "round" then
					roundTower(folder, r, cx, z, w * 0.8, h)
				elseif kind == "slab" then
					slabTower(folder, r, cx, z, w * 1.2, h)
				else
					midRise(folder, r, cx, z, w, d, math.min(h, 120))
				end
				x += w + r(row.gap[1], row.gap[2])
				task.wait()
			end
		end
	end
	if rows == nil or table.find(rows, 3) then
		local old = m:FindFirstChild("SignatureTower")
		if old then
			old:Destroy()
		end
		signatureTower(m)
	end
	return m
end

return Skyline
