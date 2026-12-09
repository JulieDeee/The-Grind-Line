--!strict
-- Maplewood Apartments, the player's building: two stories of sage lap siding with white trim, a
-- side-gabled roof with a small front gable over the middle, a band between the floors, a
-- gabled entrance porch three steps up, the building sign, window boxes and flower beds.
--
-- It is the shell only. The player's studio inside (floor, furniture, furniture slots, light and
-- spawn) comes from the map (tools/build-map.luau "Apartment", GREYBOX_APARTMENT = false), and
-- this building fits around it: same footprint, the studio floor at FLOOR, its ceiling at UP.
--
-- Rebuild in Studio (Edit mode), then save the place:
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Apartment).build(); kit:Destroy()

local Workspace = game:GetService("Workspace")

local Build = require(script.Parent.Build)
local Home = require(script.Parent.Home)
local Pieces = require(script.Parent.Pieces)
local Scene = require(script.Parent.Scene)
local Storefront = require(script.Parent.Storefront)

local Apartment = {}

local P = Build.Palette
local F = Build.Finish
local box = Build.box
local V = Vector3.new

-- Matches the map's APT and DOOR: x -98 to -42, z -62 to -26, door at x -70 facing the street.
local CENTER = V(-70, 0, -44)
local PLAZA = 0.8 -- the paving in front (the map's plaza, from the wall out 4 studs)
local FLOOR = 2.4 -- the studio floor (APT.floor)
local UP = 15.6 -- the studio ceiling and the upstairs floor (APT.height)
local UPPER_Y = 18.4 -- upstairs window sills
local GROUND_Y = 5.4 -- ground floor window sills

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function win(x: number, y: number, w: number, h: number): Home.Opening
	return { kind = "window", x = x, y = y, w = w, h = h, shutters = false }
end

local function upper(x: number): Home.Opening
	return win(x, UPPER_Y, 4.4, 6.0)
end

Apartment.Plan = {
	hw = 28,
	hd = 18,
	floor0 = FLOOR,
	wallTop = 29,
	roof = { side = true, pitch = 38, eave = 1.2, rake = 1.0 },
	front = {
		{ kind = "door", x = 0, y = FLOOR, w = 4.2, h = 8.4 },
		win(-19.5, GROUND_Y, 4.4, 6.6),
		win(-12.5, GROUND_Y, 4.4, 6.6),
		win(12.5, GROUND_Y, 4.4, 6.6),
		win(19.5, GROUND_Y, 4.4, 6.6),
		upper(-19.5),
		upper(-12.5),
		win(-2.35, UPPER_Y, 4.3, 6.0), -- the pair over the porch
		win(2.35, UPPER_Y, 4.3, 6.0),
		upper(12.5),
		upper(19.5),
	},
	back = { win(0, FLOOR + 4, 12, 6), upper(-19.5), upper(-9), upper(9), upper(19.5) },
	sides = { upper(-8), upper(8) },
	inside = rgb(214, 204, 188), -- the studio's wall color
} :: Home.Plan

Apartment.Colors = Home.Colors.Sage

-- The gabled entrance porch: a stoop three steps up, two columns, a little pediment roof and a
-- light, with the unit number beside it. Front face frame (z out from the wall).
local function porch(m: Instance, f: CFrame, c: Home.Colors)
	local p = Build.model(m, "Porch")
	local w, depth = 8.6, 2.3
	local x0, x1 = -w / 2, w / 2
	local brick = { color = Color3.new(1, 1, 1), finish = F.Brick }
	box(p, "StoopBase", f, V(x0, PLAZA - 0.3, 0), V(x1, FLOOR - 0.25, depth), brick)
	box(p, "StoopDeck", f, V(x0 - 0.1, FLOOR - 0.25, 0), V(x1 + 0.1, FLOOR, depth + 0.1), {
		color = P.Concrete,
		finish = F.Concrete,
	})
	local steps = 3
	local rise = (FLOOR - PLAZA) / steps
	for i = 1, steps - 1 do -- the last rise ends on the plaza
		box(p, "Step", f, V(-2.6, PLAZA - 0.3, depth), V(2.6, FLOOR - i * rise, depth + i * 0.55), brick)
	end
	-- columns, beam and ceiling
	local colH = 8.9
	local beamY = FLOOR + colH
	for _, x in { x0 + 0.6, x1 - 0.6 } do
		Pieces.column(p, f * CFrame.new(x, FLOOR, depth - 0.6), colH, c.trim)
	end
	box(p, "Beam", f, V(x0 - 0.1, beamY, depth - 1.2), V(x1 + 0.1, beamY + 0.9, depth), { color = c.trim })
	for _, x in { x0 - 0.1, x1 - 0.5 } do
		box(p, "SideBeam", f, V(x, beamY, 0), V(x + 0.6, beamY + 0.9, depth), { color = c.trim })
	end
	box(p, "Ceiling", f, V(x0, beamY + 0.8, 0), V(x1, beamY + 0.9, depth), {
		color = P.PorchCeiling,
		collide = false,
	})
	Pieces.gableRoof(p, f * CFrame.new(0, beamY + 0.9, (depth + 0.6) / 2), {
		halfW = w / 2 + 0.3,
		length = depth + 0.6,
		pitch = 36,
		eave = 0.35,
		rake = 0.35,
		thick = 0.45,
		roof = c.roof,
		trim = c.trim,
		gable = c.trim,
		gableDepth = 0.3,
	})
	local lamp = Build.part(
		p,
		"PorchLight",
		V(0.2, 1.1, 1.1),
		f * CFrame.new(0, beamY + 0.7, depth / 2) * CFrame.Angles(0, 0, math.rad(90)),
		{
			color = rgb(255, 244, 220),
			finish = { material = Enum.Material.Neon },
			shape = Enum.PartType.Cylinder,
			collide = false,
			shadow = false,
		}
	)
	local glow = Instance.new("PointLight")
	glow.Color = rgb(255, 214, 160)
	glow.Brightness = 0.8
	glow.Range = 14
	glow.Shadows = false
	glow.Parent = lamp
	-- unit number: a small black plaque beside the porch
	Storefront.sign(m, f, x1 + 1.5, FLOOR + 4.6, 1.8, 1.6, {
		text = "1A",
		board = rgb(30, 32, 34),
		frame = rgb(30, 32, 34),
		ink = rgb(250, 250, 248),
		font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
	})
end

-- A raised bed on the plaza against the front wall: stone border, mulch, boxwood and flowers.
local function bed(m: Instance, f: CFrame, x0: number, x1: number, seed: number)
	local b = Build.model(m, "FlowerBed")
	local depth = 3.2
	local top = PLAZA + 0.5
	box(b, "Mulch", f, V(x0, PLAZA, 0), V(x1, top, depth), { color = P.Mulch, finish = F.Mulch })
	local stone = { color = rgb(198, 164, 124), finish = { material = Enum.Material.Cobblestone } }
	local e = 0.4
	Build.merge(b, "Border", {
		box(nil, "Edging", f, V(x0 - e, PLAZA, depth), V(x1 + e, top + 0.25, depth + e), stone),
		box(nil, "Edging", f, V(x0 - e, PLAZA, 0), V(x0, top + 0.25, depth), stone),
		box(nil, "Edging", f, V(x1, PLAZA, 0), V(x1 + e, top + 0.25, depth), stone),
	}, true)
	local rng = Random.new(seed)
	-- boxwood at the ends and between the windows, flowers in two rows in front
	local inner = if x0 < 0 then x1 else x0
	local outer = if x0 < 0 then x0 else x1
	local dir = if x0 < 0 then -1 else 1
	for _, d in { 1.8, 11.5, math.abs(outer - inner) - 1.6 } do
		Scene.place(
			b,
			"Boxwood",
			f * CFrame.new(inner + dir * d, top, 1.4) * CFrame.Angles(0, rng:NextNumber(0, 6), 0),
			1.0
		)
	end
	Scene.place(b, "Hydrangea", f * CFrame.new(inner + dir * 6.6, top, 1.3), 0.9)
	local kinds = { "Petunias", "Alyssum", "Cosmos", "Daisies", "Petunias", "Geraniums" }
	local n = 0
	for x = math.min(x0, x1) + 0.9, math.max(x0, x1) - 0.9, 1.5 do
		n += 1
		Scene.place(
			b,
			kinds[(n + seed) % #kinds + 1],
			f * CFrame.new(x, top, 2.5) * CFrame.Angles(0, rng:NextNumber(0, 6), 0),
			rng:NextNumber(0.75, 0.95)
		)
	end
	return b
end

function Apartment.build(): Model
	local old = Workspace:FindFirstChild("Apartment")
	if old then
		old:Destroy()
	end
	local plan, c = Apartment.Plan, Apartment.Colors
	local m = Build.model(Workspace, "Apartment", { NoGrass = true })
	-- Home frame: front (-Z) faces the street (+Z world), face x = world x
	local origin = CFrame.new(CENTER) * CFrame.Angles(0, math.pi, 0)
	local house = Home.build(m, origin, plan, c)
	house.Name = "Building"
	local hw, hd = plan.hw, plan.hd
	local faces = {
		FrontWall = { Home.faceFrame(origin, V(0, 0, -hd), V(0, 0, -1)), hw, plan.front },
		BackWall = { Home.faceFrame(origin, V(0, 0, hd), V(0, 0, 1)), hw, plan.back },
		SideWallA = { Home.faceFrame(origin, V(hw, 0, 0), V(1, 0, 0)), hd, plan.sides },
		SideWallB = { Home.faceFrame(origin, V(-hw, 0, 0), V(-1, 0, 0)), hd, plan.sides },
	}
	local f = faces.FrontWall[1]

	-- plain collision around the many openings, the band between the floors, and blinds half
	-- drawn in the upstairs windows (the upstairs is other residents' homes)
	for name, face in faces do
		local wall = house:FindFirstChild(name)
		if wall then
			Storefront.solidWall(wall, face[1], face[2], plan.wallTop, face[3])
		end
		local half = face[2] + (if name:find("Side") then 0 else 0.25)
		box(house, "FloorBand", face[1], V(-half, UP, 0), V(half, UP + 0.9, 0.25), { color = c.trim })
		for _, o in face[3] do
			if o.y > UP then
				box(
					house,
					"Blind",
					face[1],
					V(o.x - o.w / 2 + 0.3, o.y + o.h * 0.5, -1.4),
					V(o.x + o.w / 2 - 0.3, o.y + o.h - 0.3, -1.3),
					{
						color = rgb(244, 238, 226),
						collide = false,
						shadow = false,
					}
				)
			end
		end
	end

	-- the studio's ceiling (the upstairs floor)
	box(house, "StudioCeiling", origin, V(-hw + 1, UP, -hd + 1), V(hw - 1, UP + 0.3, hd - 1), {
		color = plan.inside or P.Plaster,
		finish = F.Plaster,
	})

	-- the small front gable over the middle, and the building sign under it
	Storefront.crossGable(m, origin, plan, c, 12, 18, 42)
	Storefront.sign(m, f, 0, 25.3, 23, 2.3, {
		text = "MAPLEWOOD APARTMENTS",
		board = rgb(30, 32, 34),
		frame = rgb(30, 32, 34),
		ink = rgb(250, 250, 248),
		font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
	})

	porch(m, f, c)

	-- wooden window boxes under the two ground floor windows east of the door
	local wood = { siding = c.siding, trim = rgb(150, 96, 60), accent = c.accent, roof = c.roof }
	for _, x in { 12.5, 19.5 } do
		Storefront.windowBox(m, f, x, GROUND_Y - 0.25, 5.0, wood)
	end

	-- flower beds either side of the porch
	bed(m, f, -27.4, -5.2, 1)
	bed(m, f, 5.2, 27.4, 2)
	return m
end

return Apartment
