--!strict
-- One house builder for every design that follows a plan: the ranch, the Cape Cod and the garage.
-- (The colonial still has its own module; moving it onto this builder is on the backlog.)
--
-- Local frame: origin at the middle of the footprint at ground level, front door facing -Z.
-- Positions across the front are "front-face x", as seen from the street (= -local X), the same
-- convention the colonial uses.
--
-- Home.build(parent, origin, plan, colors, number?) -> (Model, Info)

local Build = require(script.Parent.Build)
local Pieces = require(script.Parent.Pieces)

local Home = {}

local P = Build.Palette
local F = Build.Finish
local box = Build.box
local V = Vector3.new

local WALL = 1.0 -- wall thickness (siding layer + plaster layer)
local SIDING = 0.6

export type Colors = { siding: Color3, trim: Color3, accent: Color3, roof: Color3 }
export type Opening = { kind: string, x: number, y: number, w: number, h: number, shutters: boolean? }
export type Porch = { x0: number, x1: number, depth: number, topY: number, colH: number }
export type Plan = {
	hw: number, -- half width (X) and half depth (Z) of the outer walls
	hd: number,
	floor0: number, -- top of the ground floor
	wallTop: number,
	ceiling: number?, -- ceiling height inside (nil = no interior ceiling)
	roof: { side: boolean, pitch: number, eave: number, rake: number },
	front: { Opening },
	back: { Opening },
	sides: { Opening },
	sidesB: { Opening }?, -- the other end wall (SideWallB), if it differs from `sides`
	porch: Porch?,
	dormers: { number }?, -- front-face x of each front dormer
	chimney: number?, -- +1 / -1: brick chimney outside that end wall (local X side)
	interior: boolean?,
	inside: Color3?, -- color of the inner wall layer when there is no house interior (shops)
	frontVent: boolean?, -- false: no vent in the front gable (a window goes there instead)
}
export type Info = { doorX: number?, stepsFront: number, porch: Porch? }

-- Builders for extra kinds of opening (the storefront kit adds display windows and shop doors).
-- Each gets the wall model, the wall's face frame (+Z outward), the opening, the colors and the plan.
export type OpeningBuilder = (parent: Model, f: CFrame, o: Opening, c: Colors, plan: Plan) -> ()
Home.Openings = {} :: { [string]: OpeningBuilder }

-- Color schemes: siding, trim, shutters and door, roof. Every Maplewood house gets its own.
Home.Colors = {
	Cream = {
		siding = P.Cream,
		trim = P.Trim,
		accent = P.Navy,
		roof = P.Roof,
	} :: Colors,
	Sage = {
		siding = Color3.fromRGB(170, 190, 158),
		trim = P.Trim,
		accent = Color3.fromRGB(44, 48, 52),
		roof = Color3.fromRGB(74, 76, 82),
	} :: Colors,
	Sky = {
		siding = Color3.fromRGB(166, 196, 224),
		trim = P.Trim,
		accent = Color3.fromRGB(150, 36, 40),
		roof = Color3.fromRGB(80, 84, 96),
	} :: Colors,
	Gray = {
		siding = Color3.fromRGB(188, 190, 192),
		trim = P.Trim,
		accent = Color3.fromRGB(26, 70, 60),
		roof = Color3.fromRGB(60, 62, 70),
	} :: Colors,
	White = {
		siding = Color3.fromRGB(240, 240, 236),
		trim = Color3.fromRGB(250, 250, 248),
		accent = Color3.fromRGB(28, 28, 30),
		roof = Color3.fromRGB(52, 54, 60),
	} :: Colors,
	Butter = {
		siding = Color3.fromRGB(240, 222, 150),
		trim = P.Trim,
		accent = Color3.fromRGB(40, 78, 52),
		roof = Color3.fromRGB(96, 86, 78),
	} :: Colors,
	Tan = {
		siding = Color3.fromRGB(204, 184, 152),
		trim = Color3.fromRGB(246, 240, 228),
		accent = Color3.fromRGB(92, 58, 40),
		roof = Color3.fromRGB(88, 74, 64),
	} :: Colors,
	Rose = {
		siding = Color3.fromRGB(206, 150, 132),
		trim = P.Trim,
		accent = Color3.fromRGB(34, 36, 40),
		roof = Color3.fromRGB(66, 64, 68),
	} :: Colors,
}

local function win(x: number, y: number, w: number?, h: number?, shutters: boolean?): Opening
	return { kind = "window", x = x, y = y, w = w or 3.4, h = h or 5.4, shutters = shutters ~= false }
end

-- One-story ranch: long and low, side-gabled roof, picture window, covered porch at the door.
Home.Ranch = {
	hw = 20,
	hd = 12,
	floor0 = 1.4,
	wallTop = 11.4,
	ceiling = 10.6,
	roof = { side = true, pitch = 22, eave = 1.6, rake = 1.2 },
	front = {
		{ kind = "door", x = 0, y = 1.4, w = 3.6, h = 7.4 },
		win(-11.5, 4.0, 7.2, 4.8),
		win(-5.0, 4.2, 2.6, 4.4, false),
		win(9.5, 4.0, 3.4, 4.8),
		win(15.5, 4.0, 3.4, 4.8),
	},
	back = { win(-14, 4.0), win(-6, 5.2, 3.4, 3.6, false), win(6, 4.0), win(14, 4.0) },
	sides = { win(-5, 4.0), win(5, 4.0) },
	porch = { x0 = -6.6, x1 = 6.6, depth = 6.0, topY = 10.2, colH = 6.6 },
	chimney = -1,
	interior = true,
} :: Plan

-- Cape Cod: one and a half stories, steep roof with two dormers, door in the middle under a
-- small porch.
Home.CapeCod = {
	hw = 17,
	hd = 13,
	floor0 = 1.6,
	wallTop = 11.4,
	ceiling = 10.8,
	roof = { side = true, pitch = 45, eave = 1.0, rake = 1.0 },
	front = {
		{ kind = "door", x = 0, y = 1.6, w = 3.6, h = 7.4 },
		win(-10.5, 3.9),
		win(-5.4, 3.9),
		win(5.4, 3.9),
		win(10.5, 3.9),
	},
	back = { win(-10, 3.9), win(-3, 5.2, 3.4, 3.6, false), win(4, 3.9), win(11, 3.9) },
	sides = { win(-5, 3.9), win(5, 3.9) },
	porch = { x0 = -3.6, x1 = 3.6, depth = 4.6, topY = 10.6, colH = 7.2 },
	dormers = { -7.6, 7.6 },
	chimney = 1,
	interior = true,
} :: Plan

-- One-car garage with a paneled overhead door under a street-facing gable.
Home.Garage = {
	hw = 8,
	hd = 8,
	floor0 = 0.3,
	wallTop = 9.6,
	roof = { side = false, pitch = 26, eave = 1.0, rake = 0.9 },
	front = { { kind = "garage", x = 0, y = 0.3, w = 10, h = 7.8 } },
	back = {},
	sides = { win(0, 3.4, 3.0, 3.4, false) },
} :: Plan

-- Frame on a wall's outer face: origin at (x across the face, y, on the face), +Z outward.
function Home.faceFrame(origin: CFrame, center: Vector3, outward: Vector3): CFrame
	local up = Vector3.yAxis
	return origin * CFrame.fromMatrix(center, up:Cross(outward), up)
end
local faceFrame = Home.faceFrame

-- Overhead garage door set in the opening: four panels with grooves between them.
local function garageDoor(parent: Instance, f: CFrame, o: Opening, c: Colors)
	local m = Build.model(parent, "GarageDoor")
	local x0, x1 = o.x - o.w / 2, o.x + o.w / 2
	box(m, "Panel", f, V(x0, o.y, -0.75), V(x1, o.y + o.h, -0.45), { color = c.trim })
	for i = 1, 3 do
		local y = o.y + o.h * i / 4
		box(m, "Groove", f, V(x0 + 0.1, y - 0.06, -0.47), V(x1 - 0.1, y + 0.06, -0.4), {
			color = c.trim:Lerp(Color3.new(0, 0, 0), 0.18),
		})
	end
	-- a row of small windows in the top panel
	for i = 0, 3 do
		local wx = x0 + 0.9 + i * (o.w - 1.8) / 4
		box(
			m,
			"Lite",
			f,
			V(wx + 0.25, o.y + o.h * 0.78, -0.46),
			V(wx + (o.w - 1.8) / 4 - 0.25, o.y + o.h * 0.92, -0.4),
			{
				color = P.Glass,
				finish = F.Glass,
				reflectance = 0.2,
			}
		)
	end
	-- casing around the opening
	local t = 0.55
	box(m, "CasingL", f, V(x0 - t, o.y, -0.05), V(x0, o.y + o.h + t, 0.2), { color = c.trim })
	box(m, "CasingR", f, V(x1, o.y, -0.05), V(x1 + t, o.y + o.h + t, 0.2), { color = c.trim })
	box(m, "CasingT", f, V(x0 - t, o.y + o.h, -0.05), V(x1 + t, o.y + o.h + t, 0.2), { color = c.trim })
	for _, x in { x0, x1 - 0.12 } do
		box(m, "Jamb", f, V(x, o.y, -1.0), V(x + 0.12, o.y + o.h, 0), { color = c.trim })
	end
end

-- One exterior wall: siding outside, plaster inside, openings cut through both, and the windows
-- and doors set into the openings.
local function wall(
	house: Model,
	origin: CFrame,
	plan: Plan,
	name: string,
	center: Vector3,
	outward: Vector3,
	sidingHalf: number,
	plasterHalf: number,
	openings: { Opening },
	c: Colors
): CFrame
	local f = faceFrame(origin, center, outward)
	local m = Build.model(house, name)
	local sidingBottom = math.max(plan.floor0 + 0.2, 0.5)
	local siding =
		box(m, "Siding", f, V(-sidingHalf, sidingBottom, -SIDING), V(sidingHalf, plan.wallTop, 0), {
			color = c.siding,
			finish = F.Siding,
		})
	local plaster = box(
		m,
		"Plaster",
		f,
		V(-plasterHalf, plan.floor0, -WALL),
		V(plasterHalf, plan.wallTop, -SIDING),
		{ color = if plan.interior then P.Plaster else plan.inside or c.siding, finish = F.Plaster }
	)
	local holesA, holesB = {}, {}
	for _, o in openings do
		table.insert(holesA, Build.hole(f, V(o.x - o.w / 2, o.y, -2), V(o.x + o.w / 2, o.y + o.h, 1)))
		table.insert(holesB, Build.hole(f, V(o.x - o.w / 2, o.y, -2), V(o.x + o.w / 2, o.y + o.h, 1)))
	end
	Build.cut(siding, holesA)
	Build.cut(plaster, holesB)
	for _, o in openings do
		local of = f * CFrame.new(o.x, o.y, 0)
		if o.kind == "window" then
			Pieces.window(m, of, {
				w = o.w,
				h = o.h,
				wall = WALL,
				shutters = o.shutters,
				trim = c.trim,
				accent = c.accent,
			})
		elseif o.kind == "door" then
			Pieces.door(m, of, { w = o.w, h = o.h, wall = WALL, trim = c.trim, accent = c.accent })
		elseif o.kind == "garage" then
			garageDoor(m, f, o, c)
		elseif Home.Openings[o.kind] then
			Home.Openings[o.kind](m, f, o, c, plan)
		end
	end
	return f
end

local function lightFixture(parent: Instance, cf: CFrame, range: number)
	local fixture =
		Build.part(parent, "CeilingLight", V(0.3, 1.6, 1.6), cf * CFrame.Angles(0, 0, math.rad(90)), {
			color = Color3.fromRGB(255, 246, 226),
			finish = { material = Enum.Material.Neon },
			shape = Enum.PartType.Cylinder,
			collide = false,
			shadow = false,
		})
	local source = Instance.new("Attachment")
	source.Name = "LightSource"
	source.Parent = fixture
	source.WorldPosition = cf.Position - Vector3.new(0, 2.2, 0)
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 222, 176)
	light.Brightness = 1.1
	light.Range = range
	light.Shadows = true
	light.Parent = source
end
Home.lightFixture = lightFixture

-- Covered porch on the front face frame `f`: deck on a brick base, columns, railings beside the
-- steps, a low shed roof from the wall out past the beam, a ceiling light and concrete steps.
local WALK_TOP = 0.4 -- the front walk the porch steps come down to (Maplewood)

local function porch(
	house: Model,
	f: CFrame,
	plan: Plan,
	o: Porch,
	doorX: number,
	c: Colors,
	number: string?
): number
	local m = Build.model(house, "Porch")
	local floor = plan.floor0
	box(m, "PorchBase", f, V(o.x0, -0.5, 0), V(o.x1 + 0.15, floor - 0.25, o.depth), {
		color = Color3.new(1, 1, 1),
		finish = F.Brick,
	})
	box(m, "PorchDeck", f, V(o.x0 - 0.1, floor - 0.25, 0), V(o.x1 + 0.25, floor, o.depth + 0.12), {
		color = P.PorchFloor,
		finish = F.PaintedDeck,
	})

	-- columns: evenly spaced, no more than 13 studs apart, and none in front of the steps
	local colZ = o.depth - 0.62
	local span = (o.x1 - 0.62) - (o.x0 + 0.62)
	local stepsX0, stepsX1 = doorX - 2.3, doorX + 2.3
	local cols = {}
	for n = 1, 8 do
		local list, clear = {}, true
		for i = 0, n do
			local x = o.x0 + 0.62 + span * i / n
			table.insert(list, x)
			if x > stepsX0 - 0.7 and x < stepsX1 + 0.7 then
				clear = false
			end
		end
		if clear and span / n <= 13 then
			cols = list
			break
		end
	end
	if #cols == 0 then
		cols = { o.x0 + 0.62, o.x1 - 0.62 }
	end
	for _, x in cols do
		Pieces.column(m, f * CFrame.new(x, floor, colZ), o.colH, c.trim)
	end
	local beamY = floor + o.colH
	box(
		m,
		"Beam",
		f,
		V(o.x0 - 0.05, beamY, colZ - 0.7),
		V(o.x1 + 0.05, beamY + 1.1, colZ + 0.7),
		{ color = c.trim }
	)
	if number then
		Home.number(m, f, doorX, beamY + 0.55, number, colZ + 0.7)
	end

	-- railings between columns, except where the steps come up
	local railH = 3.0
	if floor > 1.0 then
		for i = 1, #cols - 1 do
			local a, b = cols[i], cols[i + 1]
			if b < stepsX0 or a > stepsX1 then
				Pieces.railing(m, f * CFrame.new(a + 0.48, floor, colZ), b - a - 0.96, railH, c.trim)
			end
		end
	end

	-- shed roof, wall to past the beam
	local reach = o.depth + 0.9
	local slope = math.atan2(math.max(o.topY - (beamY + 1.1 + 0.75), 0.2), colZ)
	local t = 0.6
	local d = V(0, -math.sin(slope), math.cos(slope))
	local nrm = V(0, math.cos(slope), math.sin(slope))
	local L = reach / math.cos(slope)
	local x0, x1 = o.x0 - 0.5, o.x1 + 0.5
	local mid = V((x0 + x1) / 2, o.topY, 0) + d * (L / 2)
	Build.part(
		m,
		"PorchRoof",
		V(x1 - x0, t, L),
		f * CFrame.fromMatrix(mid - nrm * (t / 2), V(1, 0, 0), nrm),
		{
			color = c.roof,
			finish = F.Shingles,
		}
	)
	for _, ex in { x0, x1 } do
		Build.part(
			m,
			"RakeTrim",
			V(0.32, 0.95, L + 0.12),
			f * CFrame.fromMatrix(V(ex, mid.Y, mid.Z) - nrm * 0.32, V(1, 0, 0), nrm),
			{ color = c.trim }
		)
	end
	local frontTop = o.topY - reach * math.tan(slope)
	box(m, "Fascia", f, V(x0, frontTop - 0.9, reach), V(x1, frontTop + 0.05, reach + 0.3), { color = c.trim })
	box(m, "Ceiling", f, V(o.x0 - 0.05, beamY + 1.0, 0), V(o.x1 + 0.05, beamY + 1.1, reach), {
		color = P.PorchCeiling,
		collide = false,
	})
	-- boards closing the gap between the ceiling and the sloped roof at each end
	for _, side in { { x0, x0 + 0.3 }, { x1 - 0.3, x1 } } do
		local rise = o.topY - (beamY + 1.0)
		if rise > 0.3 then
			Build.part(
				m,
				"EndBoard",
				V(side[2] - side[1], rise, reach),
				f
					* CFrame.new((side[1] + side[2]) / 2, beamY + 1.0 + rise / 2, reach / 2)
					* CFrame.Angles(0, math.pi, 0),
				{ class = "WedgePart", color = c.trim }
			)
		end
	end
	local light = Build.part(
		m,
		"CeilingLight",
		V(0.25, 1.1, 1.1),
		f * CFrame.new(doorX, beamY + 0.88, math.min(3.2, o.depth / 2)) * CFrame.Angles(0, 0, math.rad(90)),
		{
			color = Color3.fromRGB(255, 244, 220),
			finish = { material = Enum.Material.Neon },
			shape = Enum.PartType.Cylinder,
			collide = false,
		}
	)
	local glow = Instance.new("PointLight")
	glow.Color = Color3.fromRGB(255, 214, 160)
	glow.Brightness = 0.6
	glow.Range = 14
	-- No shadow: in daylight a porch light does nothing visible, and each shadowed light costs a
	-- shadow map every frame (Milestone 4G).
	glow.Shadows = false
	glow.Parent = light

	-- concrete steps down to the front walk, which is WALK_TOP high: the last rise ends on the walk
	-- itself, so no step is buried in the ground
	local steps = math.max(1, math.floor((floor - WALK_TOP) / 0.6 + 0.5))
	local rise = (floor - WALK_TOP) / steps
	for i = 1, steps - 1 do
		local z0 = o.depth + (i - 1) * 1.1
		box(m, "Step", f, V(stepsX0, -0.3, o.depth - 0.05), V(stepsX1, floor - i * rise, z0 + 1.1), {
			color = P.Concrete,
			finish = F.Concrete,
		})
	end
	return o.depth + (steps - 1) * 1.1
end

-- A front dormer on a side-gabled roof: a small sided box with a window and its own gable roof.
local function dormer(house: Model, origin: CFrame, plan: Plan, fx: number, c: Colors)
	local m = Build.model(house, "Dormer")
	local tan = math.tan(math.rad(plan.roof.pitch))
	local lx = -fx
	local hwD, depth = 2.7, 7.5
	local zf = -plan.hd + 2.4
	local yRoof = plan.wallTop + 2.4 * tan + 0.5 -- roof surface where the dormer front stands
	local top = yRoof + 5.4
	local df = faceFrame(origin, V(lx, 0, zf), V(0, 0, -1))
	local front = box(m, "Front", df, V(-hwD, yRoof - 0.8, -SIDING), V(hwD, top, 0), {
		color = c.siding,
		finish = F.Siding,
	})
	local winY, winW, winH = yRoof + 0.9, 2.6, 3.4
	Build.cut(front, { Build.hole(df, V(-winW / 2, winY, -2), V(winW / 2, winY + winH, 1)) })
	Pieces.window(m, df * CFrame.new(0, winY, 0), {
		w = winW,
		h = winH,
		wall = SIDING,
		shutters = false,
		trim = c.trim,
		accent = c.accent,
	})
	for _, s in { -1, 1 } do
		box(m, "Cheek", origin, V(lx + s * hwD, yRoof - 2.4, zf), V(lx + s * (hwD - 0.4), top, zf + depth), {
			color = c.siding,
			finish = F.Siding,
		})
		box(m, "CornerBoard", df, V(s * (hwD - 0.5), yRoof - 0.8, -0.1), V(s * (hwD + 0.1), top, 0.15), {
			color = c.trim,
		})
	end
	Pieces.gableRoof(m, origin * CFrame.new(lx, top, zf + depth / 2), {
		halfW = hwD,
		length = depth,
		pitch = 40,
		eave = 0.45,
		rake = 0.5,
		thick = 0.45,
		roof = c.roof,
		trim = c.trim,
		gable = c.siding,
		gableDepth = 0.4,
	})
end

-- Floor, ceiling, two partitions and lights. Furniture comes later (lifestyle milestone).
local function interior(house: Model, origin: CFrame, plan: Plan)
	local m = Build.model(house, "Interior")
	local IX, IZ = plan.hw - WALL, plan.hd - WALL
	box(m, "Floor", origin, V(-IX, plan.floor0 - 1, -IZ), V(IX, plan.floor0, IZ), {
		color = P.Floor,
		finish = F.Hardwood,
	})
	local ceil = plan.ceiling or (plan.wallTop - 0.6)
	box(
		m,
		"Ceiling",
		origin,
		V(-IX, ceil, -IZ),
		V(IX, ceil + 0.2, IZ),
		{ color = P.Plaster, finish = F.Plaster }
	)
	local function partition(name: string, a: Vector3, b: Vector3, hole: { Vector3 })
		local p = box(m, name, origin, a, b, { color = P.Plaster, finish = F.Plaster })
		Build.cut(p, { Build.hole(origin, hole[1], hole[2]) })
	end
	-- front rooms / back rooms, and a wall between the two halves at the back
	partition(
		"CrossWall",
		V(-IX, plan.floor0, 1.0),
		V(IX, ceil, 1.5),
		{ V(-3.5, plan.floor0, 0), V(3.5, plan.floor0 + 7.6, 3) }
	)
	partition(
		"BackWall",
		V(IX * 0.35, plan.floor0, 1.5),
		V(IX * 0.35 + 0.5, ceil, IZ),
		{ V(IX * 0.35 - 1, plan.floor0, 3), V(IX * 0.35 + 2, plan.floor0 + 7.4, 6.4) }
	)
	lightFixture(m, origin * CFrame.new(-IX * 0.5, ceil - 0.15, -IZ * 0.5), 20)
	lightFixture(m, origin * CFrame.new(IX * 0.5, ceil - 0.15, -IZ * 0.5), 20)
	lightFixture(m, origin * CFrame.new(-IX * 0.4, ceil - 0.15, IZ * 0.55), 18)
	lightFixture(m, origin * CFrame.new(IX * 0.7, ceil - 0.15, IZ * 0.55), 14)
end

-- Brass house number on a dark plaque, on a front face frame at (x, y), standing out z from it.
function Home.number(parent: Instance, f: CFrame, x: number, y: number, text: string, z: number?)
	local z0 = z or 0
	local plaque = box(parent, "HouseNumber", f, V(x - 0.7, y - 0.42, z0), V(x + 0.7, y + 0.42, z0 + 0.1), {
		color = Color3.fromRGB(28, 34, 52),
		finish = F.Metal,
	})
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- the face frame's +Z points away from the wall
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 60
	gui.LightInfluence = 0.4
	gui.Parent = plaque
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = Color3.fromRGB(226, 190, 112)
	label.Parent = gui
	return plaque
end

function Home.build(parent: Instance, origin: CFrame, plan: Plan, c: Colors, number: string?): (Model, Info)
	Pieces.resetCache()
	local house = Build.model(parent, "House")
	local hw, hd, f0 = plan.hw, plan.hd, plan.floor0
	local brick = { color = Color3.new(1, 1, 1), finish = F.Brick }
	local doorX: number? = nil
	for _, o in plan.front do
		if o.kind == "door" then
			doorX = o.x
		end
	end

	-- foundation (a concrete slab for the garage)
	if f0 < 1 then
		box(house, "Slab", origin, V(-hw - 0.15, -0.5, -hd - 0.15), V(hw + 0.15, f0, hd + 0.15), {
			color = P.Concrete,
			finish = F.Concrete,
		})
	else
		box(
			house,
			"Foundation",
			origin,
			V(-hw - 0.15, -0.5, -hd - 0.15),
			V(hw + 0.15, f0 - 1, hd + 0.15),
			brick
		)
		local top = f0 + 0.2
		for _, r in
			{
				{ V(-hw - 0.15, f0 - 1, -hd - 0.15), V(hw + 0.15, top, -hd + SIDING) },
				{ V(-hw - 0.15, f0 - 1, hd - SIDING), V(hw + 0.15, top, hd + 0.15) },
				{ V(-hw - 0.15, f0 - 1, -hd), V(-hw + SIDING, top, hd) },
				{ V(hw - SIDING, f0 - 1, -hd), V(hw + 0.15, top, hd) },
			}
		do
			local ring = box(house, "FoundationWall", origin, r[1], r[2], brick)
			if r[1].Z < -hd and doorX then
				Build.cut(ring, {
					Build.hole(origin, V(-doorX - 1.8, f0, -hd - 1), V(-doorX + 1.8, f0 + 1, -hd + 1)),
				})
			end
		end
	end

	-- walls
	local front =
		wall(house, origin, plan, "FrontWall", V(0, 0, -hd), V(0, 0, -1), hw, hw - WALL, plan.front, c)
	wall(house, origin, plan, "BackWall", V(0, 0, hd), V(0, 0, 1), hw, hw - WALL, plan.back, c)
	for _, side in { 1, -1 } do
		wall(
			house,
			origin,
			plan,
			if side == 1 then "SideWallA" else "SideWallB",
			V(side * hw, 0, 0),
			V(side, 0, 0),
			hd - SIDING,
			hd - WALL,
			if side == 1 then plan.sides else plan.sidesB or plan.sides,
			c
		)
	end

	-- corner boards, frieze under the eaves, band across each gable
	local trim = Build.model(house, "Trim")
	local bottom = math.max(f0 + 0.2, 0.5)
	for _, sx in { 1, -1 } do
		for _, sz in { 1, -1 } do
			box(
				trim,
				"CornerBoard",
				origin,
				V(sx * (hw - 0.85), bottom, sz * (hd - 0.85)),
				V(sx * (hw + 0.25), plan.wallTop, sz * (hd + 0.25)),
				{ color = c.trim }
			)
		end
	end
	local side = plan.roof.side
	for _, s in { 1, -1 } do
		if side then
			box(
				trim,
				"Frieze",
				origin,
				V(-hw, plan.wallTop - 1.1, s * hd),
				V(hw, plan.wallTop, s * (hd + 0.2)),
				{
					color = c.trim,
				}
			)
			box(
				trim,
				"GableBand",
				origin,
				V(s * hw, plan.wallTop - 0.5, -hd - 0.6),
				V(s * (hw + 0.35), plan.wallTop + 0.55, hd + 0.6),
				{
					color = c.trim,
				}
			)
		else
			box(
				trim,
				"Frieze",
				origin,
				V(s * (hw + 0.2), plan.wallTop - 1.1, -hd),
				V(s * hw, plan.wallTop, hd),
				{
					color = c.trim,
				}
			)
			box(
				trim,
				"GableBand",
				origin,
				V(-hw - 0.6, plan.wallTop - 0.5, s * hd),
				V(hw + 0.6, plan.wallTop + 0.55, s * (hd + 0.35)),
				{
					color = c.trim,
				}
			)
		end
	end

	-- roof
	local roofFrame = origin * CFrame.new(0, plan.wallTop, 0)
	if side then
		roofFrame *= CFrame.Angles(0, math.pi / 2, 0)
	end
	local ridge = Pieces.gableRoof(house, roofFrame, {
		halfW = if side then hd else hw,
		length = if side then hw * 2 else hd * 2,
		pitch = plan.roof.pitch,
		eave = plan.roof.eave,
		rake = plan.roof.rake,
		thick = 0.7,
		roof = c.roof,
		trim = c.trim,
		gable = c.siding,
		gableDepth = SIDING,
		downspoutTo = 0,
	})
	for _, s in { -1, 1 } do
		if not side and s == -1 and plan.frontVent == false then
			continue
		end
		local vf = if side
			then faceFrame(origin, V(s * hw, plan.wallTop + ridge * 0.42, 0), V(s, 0, 0))
			else faceFrame(origin, V(0, plan.wallTop + ridge * 0.42, s * hd), V(0, 0, s))
		Pieces.gableVent(house, vf, if ridge > 6 then 2.4 else 1.6, if ridge > 6 then 3.0 else 1.8, c.trim)
	end
	for _, fx in plan.dormers or {} do
		dormer(house, origin, plan, fx, c)
	end
	if plan.chimney then
		local s = plan.chimney
		local x0, x1 = s * hw, s * (hw + 2.6)
		box(house, "Chimney", origin, V(x0, -0.5, -1.6), V(x1, plan.wallTop + ridge + 2.4, 1.6), brick)
		box(
			house,
			"ChimneyCap",
			origin,
			V(x0 - s * 0.2, plan.wallTop + ridge + 2.4, -1.8),
			V(x1 + s * 0.2, plan.wallTop + ridge + 2.8, 1.8),
			{ color = P.Concrete, finish = F.Concrete }
		)
	end

	local info: Info = { doorX = doorX, stepsFront = 0, porch = plan.porch }
	if plan.porch and doorX then
		info.stepsFront = porch(house, front, plan, plan.porch, doorX, c, number)
	elseif number and doorX then
		Home.number(house, front, doorX + 3.4, f0 + 5.8, number)
	end
	if plan.interior then
		interior(house, origin, plan)
	end
	return house, info
end

return Home
