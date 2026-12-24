--!strict
-- Maplewood Park: the neighborhood's park on the map's lawn (x -190 to -110, z -190 to -30), next
-- to the apartment. A paved promenade runs from the Main Street sidewalk to a round plaza with a
-- carved stone fountain, a loop path circles the plaza, a path leads north to a white gazebo and
-- a side path runs down past the apartment. Natural planting beds in a quiet palette (white,
-- lavender, soft pink and greens), shade trees, birches, wood-and-iron benches, black lamps and a
-- framed park sign on stone piers at the entrance.
--
-- The map keeps only the lawn (tools/build-map.luau "Park", GREYBOX_PARK = false).
--
-- Rebuild in Studio (Edit mode), then save the place:
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Park).build(); kit:Destroy()

local Workspace = game:GetService("Workspace")

local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local Storefront = require(script.Parent.Storefront)

local Park = {}

local V = Vector3.new
local box = Build.box

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local SIDEWALK = -22 -- the Main Street sidewalk's park side
local SIDEWALK_TOP = 0.8
local C = V(-150, 0, -108) -- the fountain
local PLAZA_R = 15
local LOOP_A, LOOP_B = 30, 56 -- the loop path's half-widths across (x) and along (z)
local GAZEBO = V(-150, 0, -177)
local PATH_TOP = 0.35

local PAVERS = { color = rgb(196, 188, 172), finish = { material = Enum.Material.Pavement } }
local BRICK = { color = rgb(146, 94, 76), finish = { material = Enum.Material.Brick } }
local STONE = { color = rgb(212, 204, 188), finish = { material = Enum.Material.Limestone } }
local DARK_STONE = { color = rgb(118, 116, 110), finish = { material = Enum.Material.Slate } }
local MULCH = { color = rgb(92, 64, 46), finish = { material = Enum.Material.Ground } }

----------------------------------------------------------------------------------------------------
-- Shapes
----------------------------------------------------------------------------------------------------

-- GrassService keeps grass blades off the world-aligned box of anything marked NoGrass, so curved
-- and round pieces get an invisible world-aligned marker over them instead.
local function noGrass(parent: Instance, x0: number, z0: number, x1: number, z1: number)
	local p = box(parent, "NoGrass", CFrame.new(), V(x0, 0, z0), V(x1, 0.2, z1), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	p.CanQuery = false
	p.CanTouch = false
	p:SetAttribute("NoGrass", true)
end

-- A flat strip `width` wide on the ground from a to b (y ignored), up to `top`.
local function strip(
	parent: Instance,
	name: string,
	a: Vector3,
	b: Vector3,
	width: number,
	top: number,
	props
): BasePart
	local a2, b2 = V(a.X, 0, a.Z), V(b.X, 0, b.Z)
	local len = (b2 - a2).Magnitude
	local mid = (a2 + b2) / 2
	return Build.part(parent, name, V(width, top, len), CFrame.lookAt(mid, b2) + V(0, top / 2, 0), props)
end

-- A flat disc on the ground, from y0 to y1.
local function disc(
	parent: Instance,
	name: string,
	at: Vector3,
	r: number,
	y0: number,
	y1: number,
	props
): BasePart
	local p = props or {}
	return Build.part(
		parent,
		name,
		V(y1 - y0, r * 2, r * 2),
		CFrame.new(at.X, (y0 + y1) / 2, at.Z) * CFrame.Angles(0, 0, math.pi / 2),
		{
			color = p.color,
			finish = p.finish,
			shape = Enum.PartType.Cylinder,
			collide = p.collide,
			shadow = p.shadow,
			transparency = p.transparency,
			reflectance = p.reflectance,
		}
	)
end

-- A ring (low wall) from radius r0 to r1, y0 to y1, out of n straight pieces.
local function ring(
	parent: Instance,
	name: string,
	at: Vector3,
	r0: number,
	r1: number,
	y0: number,
	y1: number,
	n: number,
	props
)
	local parts = {}
	local rm = (r0 + r1) / 2
	local len = 2 * math.pi * r1 / n + 0.05
	for i = 0, n - 1 do
		local a = i / n * math.pi * 2
		local cf = CFrame.new(at.X, (y0 + y1) / 2, at.Z) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -rm)
		table.insert(parts, Build.part(nil, name, V(len, y1 - y0, r1 - r0), cf, props))
	end
	return Build.merge(parent, name, parts, true)
end

-- A point on the loop path at angle t (0 = east, pi/2 = south), and its outward direction.
local function loopAt(t: number, out: number?): (Vector3, Vector3)
	local x, z = LOOP_A * math.cos(t), LOOP_B * math.sin(t)
	local n = V(math.cos(t) / LOOP_A, 0, math.sin(t) / LOOP_B).Unit
	return C + V(x, 0, z) + n * (out or 0), n
end

----------------------------------------------------------------------------------------------------
-- Paths
----------------------------------------------------------------------------------------------------

local function paths(m: Instance)
	local walks = Build.model(m, "Paths")
	local marks = Build.model(m, "NoGrassMarks")
	local function walk(a: Vector3, b: Vector3, width: number, edged: boolean?)
		strip(walks, "Path", a, b, width, PATH_TOP, PAVERS)
		if edged then
			local d = V(b.X - a.X, 0, b.Z - a.Z).Unit
			local side = V(-d.Z, 0, d.X) * (width / 2 + 0.3)
			for _, s in { side, -side } do
				strip(walks, "Edging", a + s, b + s, 0.6, PATH_TOP + 0.05, BRICK)
			end
		end
		local w = width / 2 + 0.6
		noGrass(
			marks,
			math.min(a.X, b.X) - w,
			math.min(a.Z, b.Z) - w,
			math.max(a.X, b.X) + w,
			math.max(a.Z, b.Z) + w
		)
	end

	-- the promenade from the sidewalk to the plaza, brick-edged
	walk(V(C.X, 0, SIDEWALK), V(C.X, 0, C.Z + PLAZA_R - 0.5), 8, true)
	-- north to the gazebo, and east-west across to the loop
	walk(V(C.X, 0, C.Z - PLAZA_R + 0.5), V(C.X, 0, GAZEBO.Z + 8), 6, true)
	walk(V(C.X - PLAZA_R + 0.5, 0, C.Z), V(C.X - LOOP_A, 0, C.Z), 5)
	walk(V(C.X + PLAZA_R - 0.5, 0, C.Z), V(C.X + LOOP_A, 0, C.Z), 5)

	-- the loop around the plaza: short straight pieces along an oval
	local n = 64
	for i = 0, n - 1 do
		local a = loopAt(i / n * math.pi * 2)
		local b = loopAt((i + 1) / n * math.pi * 2)
		local d = (b - a).Unit
		walk(a - d * 0.3, b + d * 0.3, 5)
	end

	-- side path from the loop down past the apartment to the sidewalk
	local tz = -70
	local t = math.asin((tz - C.Z) / LOOP_B)
	local start = loopAt(t)
	walk(start, V(-103, 0, tz), 5)
	walk(V(-103, 0, tz - 2.5), V(-103, 0, SIDEWALK), 5)

	-- both paths slope up to the raised sidewalk (a wedge is high at its +Z end, the sidewalk's side)
	for _, at in { { x = C.X, w = 8 }, { x = -103, w = 5 } } do
		Build.part(
			walks,
			"PathRamp",
			V(at.w, SIDEWALK_TOP - PATH_TOP, 3),
			CFrame.new(at.x, PATH_TOP + (SIDEWALK_TOP - PATH_TOP) / 2, SIDEWALK - 1.5),
			{ class = "WedgePart", color = PAVERS.color, finish = PAVERS.finish }
		)
	end

	-- the fountain plaza: pavers with a brick band at the edge and around the basin
	local plaza = Build.model(m, "Plaza")
	disc(plaza, "Band", C, PLAZA_R + 0.9, 0, PATH_TOP - 0.01, BRICK)
	disc(plaza, "Pavers", C, PLAZA_R, 0, PATH_TOP, PAVERS)
	disc(plaza, "Band", C, 9.8, 0, PATH_TOP + 0.01, BRICK)
	noGrass(marks, C.X - PLAZA_R - 1.5, C.Z - PLAZA_R - 1.5, C.X + PLAZA_R + 1.5, C.Z + PLAZA_R + 1.5)

	-- the gazebo's round pad
	disc(plaza, "Band", GAZEBO, 10.8, 0, PATH_TOP - 0.01, BRICK)
	disc(plaza, "Pavers", GAZEBO, 10, 0, PATH_TOP, PAVERS)
	noGrass(marks, GAZEBO.X - 11.5, GAZEBO.Z - 11.5, GAZEBO.X + 11.5, GAZEBO.Z + 11.5)
end

----------------------------------------------------------------------------------------------------
-- Fountain
----------------------------------------------------------------------------------------------------

local function fountain(m: Instance)
	local f = Build.model(m, "Fountain")
	-- basin: a carved stone wall with a wide coping, a dark floor and still water
	disc(f, "BasinFloor", C, 7.6, PATH_TOP, 1.0, DARK_STONE)
	ring(f, "BasinWall", C, 7.4, 8.3, PATH_TOP, 2.0, 32, STONE)
	ring(f, "Coping", C, 7.1, 8.7, 2.0, 2.4, 32, STONE)
	disc(f, "Water", C, 7.5, 1.55, 1.65, {
		color = rgb(74, 116, 122),
		finish = { material = Enum.Material.Glass },
		transparency = 0.3,
		reflectance = 0.12,
		collide = false,
		shadow = false,
	})
	local piece = Scene.place(f, "ParkFountain", CFrame.new(C.X, 1.0, C.Z))
	-- water spilling from the top bowl, and a light mist where it lands
	if piece then
		local _, size = piece:GetBoundingBox()
		local spout = Build.part(f, "Spout", V(0.4, 0.4, 0.4), CFrame.new(C.X, 1.0 + size.Y - 1.1, C.Z), {
			transparency = 1,
			collide = false,
			shadow = false,
		})
		spout.CanQuery = false
		local drops = Instance.new("ParticleEmitter")
		drops.Name = "Water"
		drops.Texture = "rbxasset://textures/particles/smoke_main.dds"
		drops.Color = ColorSequence.new(rgb(226, 238, 242))
		drops.LightEmission = 0.15
		drops.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.45),
			NumberSequenceKeypoint.new(0.7, 0.6),
			NumberSequenceKeypoint.new(1, 1),
		})
		drops.Size =
			NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0.55) })
		drops.Speed = NumberRange.new(3, 4.5)
		drops.SpreadAngle = Vector2.new(35, 35)
		drops.Acceleration = V(0, -26, 0)
		drops.Lifetime = NumberRange.new(0.7, 0.95)
		drops.Rate = 70
		drops.EmissionDirection = Enum.NormalId.Top
		drops.Parent = spout
	end
	local mist = Build.part(f, "Mist", V(9, 0.2, 9), CFrame.new(C.X, 1.7, C.Z), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	mist.CanQuery = false
	local spray = Instance.new("ParticleEmitter")
	spray.Name = "Mist"
	spray.Texture = "rbxasset://textures/particles/smoke_main.dds"
	spray.Color = ColorSequence.new(rgb(236, 244, 246))
	spray.Transparency =
		NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.82), NumberSequenceKeypoint.new(1, 1) })
	spray.Size =
		NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.8), NumberSequenceKeypoint.new(1, 1.8) })
	spray.Speed = NumberRange.new(0.4, 1)
	spray.Lifetime = NumberRange.new(1, 1.6)
	spray.Rate = 10
	spray.EmissionDirection = Enum.NormalId.Top
	spray.Shape = Enum.ParticleEmitterShape.Cylinder
	spray.Parent = mist
end

----------------------------------------------------------------------------------------------------
-- Planting
----------------------------------------------------------------------------------------------------

-- A natural bed: overlapping round patches of mulch, planted in bands from the edge in. Realistic clumps like the house beds' reference: white alyssum and lavender
-- catmint at the edge, pink phlox, cosmos and violet salvia behind, fountain grass, boxwood and a
-- few white hydrangeas in the middle (no yellow or red, so the beds stay quiet). `discs` are {dx, dz, r} around `at`. `low` keeps it to the edge band (under the sign).
type Disc = { number }
local EDGE = { "ParkAlyssum", "ParkAlyssum", "ParkCatmint", "ParkAlyssum" }
local MIDDLE = { "ParkPhlox", "ParkCatmint", "Cosmos", "ParkSalvia", "ParkPhlox" }
local CENTER_PLANTS = { "ParkGrass", "ParkSalvia", "Boxwood", "ParkGrass", "ParkHydrangea" }

local function bed(
	m: Instance,
	at: Vector3,
	discs: { Disc },
	seed: number,
	low: boolean?,
	tree: string?
): Model
	local b = Build.model(m, "Bed")
	local r = Random.new(seed)
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, d in discs do
		local c = at + V(d[1], 0, d[2])
		disc(b, "Mulch", c, d[3], 0, 0.3, MULCH)
		x0, x1 = math.min(x0, c.X - d[3]), math.max(x1, c.X + d[3])
		z0, z1 = math.min(z0, c.Z - d[3]), math.max(z1, c.Z + d[3])
	end
	noGrass(b, x0 - 0.5, z0 - 0.5, x1 + 0.5, z1 + 0.5)
	-- how far inside the bed a point is (negative: outside)
	local function depth(p: Vector3): number
		local best = -math.huge
		for _, d in discs do
			local c = at + V(d[1], 0, d[2])
			best = math.max(best, d[3] - V(p.X - c.X, 0, p.Z - c.Z).Magnitude)
		end
		return best
	end
	local step = 1.25 -- packed, so little mulch shows between plants
	for x = x0 + 0.8, x1 - 0.5, step do
		for z = z0 + 0.8, z1 - 0.5, step do
			local p = V(x + r:NextNumber(-0.45, 0.45), 0, z + r:NextNumber(-0.45, 0.45))
			local dp = depth(p)
			if dp > 0.55 then
				local list = if dp < 1.5 or low then EDGE elseif dp < 2.8 then MIDDLE else CENTER_PLANTS
				local kind = list[r:NextInteger(1, #list)]
				Scene.place(
					b,
					kind,
					CFrame.new(p.X, 0.3, p.Z) * CFrame.Angles(0, r:NextNumber(0, math.pi * 2), 0),
					r:NextNumber(0.95, 1.25) * (if kind == "ParkAlyssum" then 1.5 else 1) -- alyssum is small; full mounds
				)
			end
		end
	end
	if tree then
		Scene.place(b, tree, CFrame.new(at.X, 0.3, at.Z) * CFrame.Angles(0, r:NextNumber(0, 6), 0), 0.65)
	end
	return b
end

local function planting(m: Instance)
	local beds = Build.model(m, "Beds")
	-- both sides of the entrance
	bed(beds, V(-163, 0, -37), { { 0, 0, 4 }, { -5, 1, 3.2 }, { 4.6, -0.6, 2.8 }, { -9, 1.6, 2.4 } }, 11)
	bed(beds, V(-137, 0, -37), { { 0, 0, 4 }, { 5, 1, 3.2 }, { -4.6, -0.6, 2.8 }, { 9, 1.6, 2.4 } }, 12)
	-- the four corners around the plaza
	for i, s in { { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } } do
		bed(
			beds,
			C + V(16.5 * s[1], 0, 16.5 * s[2]),
			{ { 0, 0, 3.6 }, { 2.2 * s[1], -1.5 * s[2], 2.6 }, { -1.8 * s[1], 2.2 * s[2], 2.4 } },
			20 + i
		)
	end
	-- beside the gazebo
	bed(beds, GAZEBO + V(-15, 0, -1), { { 0, 0, 3.2 }, { -2, -3, 2.4 }, { 1.5, 3, 2.2 } }, 31)
	bed(beds, GAZEBO + V(15, 0, -1), { { 0, 0, 3.2 }, { 2, -3, 2.4 }, { -1.5, 3, 2.2 } }, 32)
	-- two beds outside the loop, each around a flowering dogwood
	bed(
		beds,
		V(-182, 0, -74),
		{ { 0, 0, 3.6 }, { 1, 3.6, 2.8 }, { -0.6, -3.8, 2.8 } },
		41,
		false,
		"StoreDogwood"
	)
	bed(
		beds,
		V(-118, 0, -142),
		{ { 0, 0, 3.6 }, { -1, 3.6, 2.8 }, { 0.6, -3.8, 2.8 } },
		42,
		false,
		"StoreDogwood"
	)

	-- shade trees and a few birches (trunks on the lawn at least 7 studs from a path's middle,
	-- canopies over the paths)
	local trees = Build.model(m, "Trees")
	local r = Random.new(7)
	for _, t in
		{
			{ "StoreOak", -180, -44, 0.9 },
			{ "StoreMaple", -121, -45, 0.95 },
			{ "StoreOak", -121, -174, 0.95 },
			{ "StoreMaple", -180, -176, 1.0 },
			{ "StoreMaple", -175, -60, 0.85 },
			{ "StoreOak", -125, -60, 0.8 },
			{ "StoreBlossom", -176, -156, 0.75 },
			{ "StoreMaple", -124, -156, 0.85 },
			{ "StoreBirch", -186.5, -100, 0.8 },
			{ "StoreBirch", -187, -112, 0.72 },
			{ "StoreBirch", -185.5, -123, 0.85 },
			{ "StoreBirch", -114, -96, 0.8 },
			{ "StoreBirch", -113.5, -110, 0.7 },
		}
	do
		Scene.place(trees, t[1], CFrame.new(t[2], 0, t[3]) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), t[4])
	end
end

----------------------------------------------------------------------------------------------------
-- Furnishings
----------------------------------------------------------------------------------------------------

local function lamp(m: Instance, at: Vector3)
	local scale = 0.85
	local post = Scene.place(m, "StreetLamp", CFrame.new(at.X, 0, at.Z), scale)
	if not post then
		return
	end
	local bulb = Build.part(post, "Bulb", V(0.5, 0.5, 0.5), CFrame.new(at.X, 11.6 * scale, at.Z), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 206, 150)
	light.Brightness = 1
	light.Range = 18
	light.Shadows = false
	light.Parent = bulb
end

-- A bench at `at` facing toward `facing`.
local function bench(m: Instance, at: Vector3, facing: Vector3, y: number?)
	local base = V(at.X, y or 0, at.Z)
	Scene.place(m, "Bench", CFrame.lookAt(base, V(facing.X, base.Y, facing.Z)))
end

local function furnishings(m: Instance)
	local stuff = Build.model(m, "Furnishings")
	-- benches around the fountain, facing it, and along the loop, facing the path
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		bench(stuff, C + V(math.cos(a), 0, math.sin(a)) * 12.6, C, PATH_TOP)
	end
	local pads = Build.model(m, "BenchPads")
	for _, deg in { 25, 155, 205, 335, 62, 118, 242, 298 } do
		local p, n = loopAt(math.rad(deg), 2.5 + 1.6)
		strip(pads, "Pad", p - V(-n.Z, 0, n.X) * 2.8, p + V(-n.Z, 0, n.X) * 2.8, 3.4, PATH_TOP, PAVERS)
		noGrass(pads, p.X - 3.4, p.Z - 3.4, p.X + 3.4, p.Z + 3.4)
		bench(stuff, p, p - n, PATH_TOP)
	end
	-- lamps (fewer, Julie 2026-12-24; docs/world/STREET_LAMPS_PLAN.md section 1): the entrance pair at
	-- the promenade's start and its east lamp halfway, two of the plaza's four (22 and 202 degrees, by
	-- the cross paths), the gazebo's west lamp and the side path's. The loop's two, the gazebo's east
	-- lamp and the other two promenade and plaza lamps were taken out.
	lamp(stuff, V(C.X - 6.2, 0, -42))
	lamp(stuff, V(C.X + 6.2, 0, -42))
	lamp(stuff, V(C.X + 6.2, 0, -76))
	for _, deg in { 22, 202 } do
		local a = math.rad(deg)
		lamp(stuff, C + V(math.cos(a), 0, math.sin(a)) * (PLAZA_R + 2))
	end
	lamp(stuff, GAZEBO + V(-6.5, 0, 9.5))
	lamp(stuff, V(-106.6, 0, -46))
end

-- The park sign at the entrance: a dark green board with a cream frame and lettering between two
-- capped stone piers, with low flowers at its foot. Lettered on both sides.
local function parkSign(m: Instance)
	local s = Build.model(m, "ParkSign")
	local at = V(-166, 0, -28.2)
	local f = CFrame.new(at) -- faces +Z, the street
	local style = {
		text = "MAPLEWOOD PARK",
		board = rgb(34, 64, 50),
		frame = rgb(236, 230, 214),
		ink = rgb(242, 234, 210),
		font = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold),
	}
	local sign = Storefront.sign(s, f, 0, 1.9, 12, 3.2, style)
	-- the same lettering on the park side
	local board = sign:FindFirstChild("Board") :: BasePart
	local back = board:FindFirstChildOfClass("SurfaceGui")
	if back then
		local front = back:Clone()
		front.Face = Enum.NormalId.Front
		front.Parent = board
	end
	for _, x in { -7.1, 7.1 } do
		box(s, "Pier", f, V(x - 0.8, 0, -0.55), V(x + 0.8, 5.9, 0.85), STONE)
		box(s, "Cap", f, V(x - 1.05, 5.9, -0.8), V(x + 1.05, 6.3, 1.1), STONE)
		Build.part(s, "Ball", V(0.9, 0.9, 0.9), f * CFrame.new(x, 6.7, 0.15), {
			color = STONE.color,
			finish = STONE.finish,
			shape = Enum.PartType.Ball,
		})
	end
	box(s, "Rail", f, V(-6.3, 1.2, -0.05), V(6.3, 1.6, 0.6), { color = style.frame })
	bed(m, at + V(0, 0, 2.0), {
		{ 0, 0, 2 },
		{ -3, 0, 2 },
		{ 3, 0, 2 },
		{ -6, 0.1, 1.9 },
		{ 6, 0.1, 1.9 },
		{ -8.4, 0.3, 1.6 },
		{ 8.4, 0.3, 1.6 },
	}, 51, true)
end

-- The gazebo mesh's own collision is one rough block, so it gets none and simple invisible pieces
-- instead: the floor, the eight posts and the railings. The mesh has railings on seven sides and an
-- open side, its way in; it is turned (Park.build) so the opening faces the path from the fountain
-- (+Z), and the collision leaves that side open too.
local GAZEBO_FLOOR = 0.52 -- the mesh's deck, above its base
local GAZEBO_SIDE = 8 -- center to the middle of a railing
local function gazeboCollision(g: Model)
	for _, d in g:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
		end
	end
	local floor = PATH_TOP + GAZEBO_FLOOR
	local hidden = { transparency = 1, shadow = false }
	local c = Build.model(g, "Collision")
	disc(c, "Floor", GAZEBO, GAZEBO_SIDE + 0.4, 0, floor, hidden)
	local side = 2 * GAZEBO_SIDE * math.tan(math.rad(22.5))
	for k = 0, 7 do
		local a = math.rad(k * 45)
		if k ~= 0 then -- k 0 is the +Z side, the way in
			Build.part(
				c,
				"Railing",
				V(side, 3.2, 0.6),
				CFrame.new(GAZEBO.X, floor + 1.6, GAZEBO.Z)
					* CFrame.Angles(0, a, 0)
					* CFrame.new(0, 0, GAZEBO_SIDE),
				hidden
			)
		end
		Build.part(
			c,
			"Post",
			V(0.9, 9, 0.9),
			CFrame.new(GAZEBO.X, floor + 4.5, GAZEBO.Z)
				* CFrame.Angles(0, a + math.rad(22.5), 0)
				* CFrame.new(0, 0, GAZEBO_SIDE / math.cos(math.rad(22.5))),
			hidden
		)
	end
end

----------------------------------------------------------------------------------------------------

-- The playground, on the open lawn east of the park beside the side path (toward the apartment):
-- a fenced square of wood-chip safety surface with a timber border, a play tower with a slide, a
-- swing set and two spring riders, benches for parents and a lamp at the gate. A short path runs
-- north from the side path's corner to the gate on the west side. The equipment is realistic
-- generated meshes (GrindLineAssets PlayStructure, SwingSet, SpringRider).
local PLAY = { x0 = -100, x1 = -74, z0 = -114, z1 = -88 }
local PLAY_TOP = 0.3 -- the safety surface
local function playground(m: Instance)
	local p = Build.model(m, "Playground")
	local cx, cz = (PLAY.x0 + PLAY.x1) / 2, (PLAY.z0 + PLAY.z1) / 2
	local gateZ = cz
	-- the path from the side path's corner (x -103, z -70) north to the gate
	strip(p, "Path", V(-104.5, 0, -70), V(-104.5, 0, gateZ), 4, PATH_TOP, PAVERS) -- clear of the fence (x -101.3)
	strip(p, "Path", V(-106.5, 0, gateZ), V(PLAY.x0, 0, gateZ), 4, PATH_TOP, PAVERS)
	noGrass(p, -107.1, gateZ - 2.6, -99.9, -70)
	-- safety surface inside a timber border: natural, undyed playground wood fiber (GL_WoodChips,
	-- 4 studs per tile, so the chips read small; a near-white color keeps the texture's own tan)
	box(p, "SafetySurface", CFrame.new(), V(PLAY.x0, 0, PLAY.z0), V(PLAY.x1, PLAY_TOP, PLAY.z1), {
		color = rgb(228, 218, 204),
		finish = { material = Enum.Material.Ground, variant = "GL_WoodChips" },
	})
	local timber = { color = rgb(120, 92, 66), finish = { material = Enum.Material.Wood } }
	for _, r in
		{
			{ V(PLAY.x0 - 0.8, 0, PLAY.z0 - 0.8), V(PLAY.x1 + 0.8, 0.6, PLAY.z0) },
			{ V(PLAY.x0 - 0.8, 0, PLAY.z1), V(PLAY.x1 + 0.8, 0.6, PLAY.z1 + 0.8) },
			{ V(PLAY.x0 - 0.8, 0, PLAY.z0), V(PLAY.x0, 0.6, PLAY.z1) },
			{ V(PLAY.x1, 0, PLAY.z0), V(PLAY.x1 + 0.8, 0.6, PLAY.z1) },
		}
	do
		box(p, "Timber", CFrame.new(), r[1], r[2], timber)
	end
	noGrass(p, PLAY.x0 - 2.2, PLAY.z0 - 2.2, PLAY.x1 + 2.2, PLAY.z1 + 2.2)
	-- black picket fence just outside the border, open at the gate (west side, 4 wide)
	local black = { color = rgb(30, 32, 34), finish = { material = Enum.Material.Metal } }
	local function fence(a: Vector3, b: Vector3)
		local d = b - a
		local len = d.Magnitude
		local f = CFrame.lookAt(a, b) -- -Z along the run
		local parts = {}
		for _, y in { 0.5, 3.1 } do
			table.insert(parts, box(nil, "Rail", f, V(-0.08, y, 0), V(0.08, y + 0.16, -len), black))
		end
		local n = math.max(1, math.floor(len / 0.55))
		for i = 0, n do
			local z = -len * i / n
			table.insert(parts, box(nil, "Picket", f, V(-0.05, 0.2, z - 0.05), V(0.05, 3.5, z + 0.05), black))
		end
		for _, z in { 0, -len } do
			table.insert(parts, box(nil, "Post", f, V(-0.16, 0, z - 0.16), V(0.16, 3.8, z + 0.16), black))
		end
		Build.merge(p, "Fence", parts, true)
	end
	local x0, x1, z0, z1 = PLAY.x0 - 1.3, PLAY.x1 + 1.3, PLAY.z0 - 1.3, PLAY.z1 + 1.3
	fence(V(x0, 0, z0), V(x1, 0, z0))
	fence(V(x1, 0, z0), V(x1, 0, z1))
	fence(V(x1, 0, z1), V(x0, 0, z1))
	fence(V(x0, 0, z1), V(x0, 0, gateZ + 2))
	fence(V(x0, 0, gateZ - 2), V(x0, 0, z0))
	-- equipment
	Scene.place(
		p,
		"PlayStructure",
		CFrame.new(cx + 3, PLAY_TOP, PLAY.z0 + 7) * CFrame.Angles(0, math.rad(-90), 0)
	)
	Scene.place(p, "SwingSet", CFrame.new(cx + 4, PLAY_TOP, PLAY.z1 - 6) * CFrame.Angles(0, 0, 0))
	Scene.place(
		p,
		"SpringRider",
		CFrame.new(PLAY.x0 + 6, PLAY_TOP, PLAY.z0 + 6) * CFrame.Angles(0, math.rad(60), 0)
	)
	Scene.place(
		p,
		"SpringRider",
		CFrame.new(PLAY.x0 + 6, PLAY_TOP, PLAY.z1 - 6) * CFrame.Angles(0, math.rad(-30), 0)
	)
	-- benches for parents, inside along the west fence, facing the equipment
	for _, z in { PLAY.z0 + 13.5 - 8, PLAY.z1 - 13.5 + 8 } do
		bench(p, V(PLAY.x0 + 1.6, 0, z), V(cx, 0, z), PLAY_TOP)
	end
	lamp(p, V(PLAY.x0 - 3.4, 0, gateZ - 3.6))
end

----------------------------------------------------------------------------------------------------
-- Job sites (JobService): Mrs. Foster's grounds work
----------------------------------------------------------------------------------------------------

-- Grounds Gardening: two long beds of bare soil, brick-edged, either side of the promenade inside
-- the loop (weeded, raked, then planted and watered). Grounds Mowing: the lawn inside the loop
-- (an oval, inside the path) and the front lawn by the sidewalk, as invisible areas; JobService
-- leaves out anything on them marked NoGrass (the beds, the walks, the plaza).
-- Add them to the park as it is, without rebuilding the rest:
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Park).jobSites(workspace.Park); kit:Destroy()
local ADDRESS = "Maplewood Park"
local SOIL = { color = rgb(84, 60, 42), finish = { material = Enum.Material.Ground } }
local GROUND = 0.25 -- the park lawn's top

local function jobSite(part: BasePart, jobType: string, n: number)
	part:SetAttribute("JobType", jobType)
	part:SetAttribute("Address", ADDRESS)
	part:SetAttribute("SitePart", n)
end

local function area(parent: Instance, x0: number, z0: number, x1: number, z1: number): BasePart
	local p = box(parent, "MowArea", CFrame.new(), V(x0, 0, z0), V(x1, GROUND, z1), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	p.CanQuery = false
	p.CanTouch = false
	p:SetAttribute("AvoidNoGrass", true)
	return p
end

function Park.jobSites(m: Instance): Model
	local old = m:FindFirstChild("JobSites")
	if old then
		old:Destroy()
	end
	local sites = Build.model(m, "JobSites")
	for i, x in { C.X - 9.5, C.X + 9.5 } do
		local x0, x1, z0, z1 = x - 2, x + 2, -86, -59
		local plot = Build.model(sites, "GardenBed", { NoGrass = true })
		jobSite(box(plot, "Soil", CFrame.new(), V(x0, 0, z0), V(x1, 0.6, z1), SOIL), "GroundsGardening", i)
		box(plot, "Edging", CFrame.new(), V(x0 - 0.4, 0, z0 - 0.4), V(x0, 0.8, z1 + 0.4), BRICK)
		box(plot, "Edging", CFrame.new(), V(x1, 0, z0 - 0.4), V(x1 + 0.4, 0.8, z1 + 0.4), BRICK)
		box(plot, "Edging", CFrame.new(), V(x0, 0, z0 - 0.4), V(x1, 0.8, z0), BRICK)
		box(plot, "Edging", CFrame.new(), V(x0, 0, z1), V(x1, 0.8, z1 + 0.4), BRICK)
	end
	-- the front lawn first: the pin goes there, by the entrance
	jobSite(area(sites, -190, -52, -110, -30), "GroundsMowing", 1)
	local loop = area(sites, C.X - LOOP_A + 2.5, C.Z - LOOP_B + 2.5, C.X + LOOP_A - 2.5, C.Z + LOOP_B - 2.5)
	loop:SetAttribute("Oval", true)
	jobSite(loop, "GroundsMowing", 2)
	return sites
end

function Park.build(): Model
	local old = Workspace:FindFirstChild("Park")
	if old then
		old:Destroy()
	end
	local m = Build.model(nil, "Park")
	paths(m)
	fountain(m)
	planting(m)
	furnishings(m)
	parkSign(m)
	playground(m)
	Park.jobSites(m)
	-- grass may grow right up to the gazebo; under it, nothing pokes through the floor
	-- turned half round: the mesh's open side faces -Z, and the path comes in from +Z
	local g =
		Scene.place(m, "Gazebo", CFrame.new(GAZEBO.X, PATH_TOP, GAZEBO.Z) * CFrame.Angles(0, math.pi, 0))
	if g then
		g:SetAttribute("NoGrass", true)
		gazeboCollision(g)
	end
	m.Parent = Workspace
	return m
end

return Park
