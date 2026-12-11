--!strict
-- The two-story Colonial house (style 1 of the planned five), assembled from kit pieces.
--
-- Local frame: origin at the middle of the footprint at ground level, front door facing -Z.
-- 30 x 26 footprint, 2-stud brick foundation, two 11-stud stories, 32 degree front gable, covered
-- front porch with columns and railings. Inside: open living room and kitchen downstairs, a stair,
-- and two rooms upstairs. The front door opens (DoorService).
--
-- Colonial.build(parent, origin, style) -> Model. `style` picks colors, so one layout gives many
-- variations (siding, trim, shutters and door, roof).

local Build = require(script.Parent.Build)
local Pieces = require(script.Parent.Pieces)

local Colonial = {}

local P = Build.Palette
local F = Build.Finish
local box = Build.box
local V = Vector3.new

export type Style = { siding: Color3, trim: Color3, accent: Color3, roof: Color3 }

Colonial.Styles = {
	Cream = { siding = P.Cream, trim = P.Trim, accent = P.Navy, roof = P.Roof } :: Style,
	Sage = {
		siding = Color3.fromRGB(176, 196, 164),
		trim = P.Trim,
		accent = Color3.fromRGB(44, 48, 52),
		roof = Color3.fromRGB(74, 76, 82),
	} :: Style,
	Sky = {
		siding = Color3.fromRGB(170, 200, 228),
		trim = P.Trim,
		accent = Color3.fromRGB(150, 36, 40),
		roof = Color3.fromRGB(80, 84, 96),
	} :: Style,
	Gray = {
		siding = Color3.fromRGB(196, 198, 200),
		trim = P.Trim,
		accent = Color3.fromRGB(26, 70, 60),
		roof = Color3.fromRGB(60, 62, 70),
	} :: Style,
}

-- Dimensions
local HW, HD = 15, 13 -- half width (X) and half depth (Z) of the outer walls
local WALL = 1.0 -- wall thickness (0.6 siding layer + 0.4 plaster layer)
local SIDING = 0.6
local FLOOR0 = 2.0 -- ground floor height (top of foundation)
local FLOOR1 = 13.0
local WALL_TOP = 24.0
local SIDING_BOTTOM = 2.2
local WIN_W, WIN_H, SILL = 3.6, 5.8, 2.6
local DOOR_W, DOOR_H = 3.6, 7.4

-- Frame on a wall's outer face: origin at (x across the face, y, on the face), +Z outward.
local function faceFrame(origin: CFrame, center: Vector3, outward: Vector3): CFrame
	local up = Vector3.yAxis
	return origin * CFrame.fromMatrix(center, up:Cross(outward), up)
end

type Opening = { kind: string, x: number, y: number, w: number, h: number, shutters: boolean? }

-- One exterior wall: siding layer outside, plaster layer inside, openings cut through both, and
-- the windows and doors set into the openings.
local function wall(
	house: Model,
	origin: CFrame,
	name: string,
	center: Vector3, -- outer face, middle, ground level
	outward: Vector3,
	sidingHalf: number,
	plasterHalf: number,
	openings: { Opening },
	style: Style
): CFrame
	local f = faceFrame(origin, center, outward)
	local m = Build.model(house, name)
	local siding = box(m, "Siding", f, V(-sidingHalf, SIDING_BOTTOM, -SIDING), V(sidingHalf, WALL_TOP, 0), {
		color = style.siding,
		finish = F.Siding,
	})
	local plaster = box(m, "Plaster", f, V(-plasterHalf, FLOOR0, -WALL), V(plasterHalf, WALL_TOP, -SIDING), {
		color = P.Plaster,
		finish = F.Plaster,
	})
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
				trim = style.trim,
				accent = style.accent,
			})
		elseif o.kind == "door" then
			Pieces.door(m, of, { w = o.w, h = o.h, wall = WALL, trim = style.trim, accent = style.accent })
		end
	end
	return f
end

local function win(x: number, floor: number, shutters: boolean?): Opening
	return { kind = "window", x = x, y = floor + SILL, w = WIN_W, h = WIN_H, shutters = shutters }
end

-- Front porch on the front face frame `f` (x across the front as seen from the street).
local PORCH_X0, PORCH_X1, PORCH_D = -2.6, 15.0, 7.0

-- How many risers from the porch floor down to a front walk walkTop high (about 0.6 each).
function Colonial.stepCount(walkTop: number): number
	return math.max(1, math.floor((FLOOR0 - walkTop) / 0.6 + 0.5))
end

-- How far in front of the front wall the steps reach, coming down to a walk walkTop high.
function Colonial.stepsFront(walkTop: number): number
	return PORCH_D + (Colonial.stepCount(walkTop) - 1) * 1.1
end
-- walkTop: the height of the front walk the steps come down to. Without it there are three steps
-- down to the ground (the benchmark scene).
local function porch(house: Model, f: CFrame, style: Style, walkTop: number?)
	local m = Build.model(house, "Porch")
	-- brick base and painted deck
	box(
		m,
		"PorchBase",
		f,
		V(PORCH_X0, -0.5, 0),
		V(PORCH_X1 + 0.15, FLOOR0 - 0.25, PORCH_D),
		{ color = Color3.new(1, 1, 1), finish = F.Brick }
	)
	box(
		m,
		"PorchDeck",
		f,
		V(PORCH_X0 - 0.1, FLOOR0 - 0.25, 0),
		V(PORCH_X1 + 0.25, FLOOR0, PORCH_D + 0.12),
		{ color = P.PorchFloor, finish = F.PaintedDeck }
	)

	-- columns, beam, railings
	local colZ = PORCH_D - 0.62
	local colH = 8.6
	local cols = { PORCH_X0 + 0.62, 3.6, PORCH_X1 - 0.62 }
	for _, x in cols do
		Pieces.column(m, f * CFrame.new(x, FLOOR0, colZ), colH, style.trim)
	end
	local beamY = FLOOR0 + colH
	box(
		m,
		"Beam",
		f,
		V(PORCH_X0 - 0.05, beamY, colZ - 0.7),
		V(PORCH_X1 + 0.05, beamY + 1.1, colZ + 0.7),
		{ color = style.trim }
	)
	local railH = 3.0
	local stepsX0, stepsX1 = -1.6, 3.0
	Pieces.railing(
		m,
		f * CFrame.new(cols[2] + 0.48, FLOOR0, colZ),
		cols[3] - cols[2] - 0.96,
		railH,
		style.trim
	)
	-- side railings, wall to column
	for _, x in { cols[1], cols[3] } do
		Pieces.railing(
			m,
			f * CFrame.new(x, FLOOR0, 0.1) * CFrame.Angles(0, -math.rad(90), 0),
			colZ - 0.58,
			railH,
			style.trim
		)
	end

	-- shed roof, wall to past the beam
	local topY = 14.4
	local reach = PORCH_D + 0.9
	local slope = math.atan2(topY - (beamY + 1.1 + 0.75), colZ)
	local t = 0.6
	local d = V(0, -math.sin(slope), math.cos(slope))
	local n = V(0, math.cos(slope), math.sin(slope))
	local L = reach / math.cos(slope)
	local x0, x1 = PORCH_X0 - 0.5, PORCH_X1 + 0.5
	local mid = V((x0 + x1) / 2, topY, 0) + d * (L / 2)
	Build.part(
		m,
		"PorchRoof",
		V(x1 - x0, t, L),
		f * CFrame.fromMatrix(mid - n * (t / 2), V(1, 0, 0), n),
		{ color = style.roof, finish = F.Shingles }
	)
	-- sloped trim boards over the roof's cut ends
	for _, ex in { x0, x1 } do
		Build.part(
			m,
			"RakeTrim",
			V(0.32, 0.95, L + 0.12),
			f * CFrame.fromMatrix(V(ex, mid.Y, mid.Z) - n * 0.32, V(1, 0, 0), n),
			{
				color = style.trim,
			}
		)
	end
	local frontTop = topY - reach * math.tan(slope)
	box(
		m,
		"Fascia",
		f,
		V(x0, frontTop - 0.9, reach),
		V(x1, frontTop + 0.05, reach + 0.3),
		{ color = style.trim }
	)
	box(m, "Flashing", f, V(x0, topY - 0.1, 0), V(x1, topY + 0.25, 0.35), { color = style.trim })
	-- ceiling (soft blue, the classic porch ceiling) and the gable-end boards that close the sides
	box(
		m,
		"Ceiling",
		f,
		V(PORCH_X0 - 0.05, beamY + 1.0, 0),
		V(PORCH_X1 + 0.05, beamY + 1.1, reach),
		{ color = P.PorchCeiling, collide = false }
	)
	for _, side in { { x0, x0 + 0.3 }, { x1 - 0.3, x1 } } do
		local rise = topY - (beamY + 1.0)
		local cx = (side[1] + side[2]) / 2
		Build.part(
			m,
			"EndBoard",
			V(side[2] - side[1], rise, reach),
			f * CFrame.new(cx, beamY + 1.0 + rise / 2, reach / 2) * CFrame.Angles(0, math.pi, 0),
			{
				class = "WedgePart",
				color = style.trim,
			}
		)
	end
	local light = Build.part(
		m,
		"CeilingLight",
		V(0.25, 1.1, 1.1),
		f * CFrame.new(1.0, beamY + 0.88, 3.2) * CFrame.Angles(0, 0, math.rad(90)),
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

	-- concrete steps down to the walk (the last rise ends on the walk itself)
	local base = walkTop or 0
	local count = if walkTop then Colonial.stepCount(walkTop) else 3
	local stepRise = (FLOOR0 - base) / count
	for i = 1, if walkTop then count - 1 else count do
		local z0 = PORCH_D + (i - 1) * 1.1
		box(
			m,
			"Step",
			f,
			V(stepsX0, -0.3, PORCH_D - 0.05),
			V(stepsX1, FLOOR0 - i * stepRise, z0 + 1.1),
			{ color = P.Concrete, finish = F.Concrete }
		)
	end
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
	-- The light shines from a little below the fixture so it reaches the ceiling too (Roblox has
	-- no bounced light indoors, so a light flush with the ceiling leaves it dark).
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

-- Floors, ceilings, partitions, stair, kitchen and lights. Furniture is placed by the caller
-- (Colonial.furnish) because it comes from separate meshes.
local STAIR_X0, STAIR_X1 = -14.0, -10.6
local STAIR_Z0, STEPS, RUN = -4.5, 13, 1.0
local function interior(house: Model, origin: CFrame)
	local m = Build.model(house, "Interior")
	local IX, IZ = HW - WALL, HD - WALL
	box(
		m,
		"GroundFloor",
		origin,
		V(-IX, FLOOR0 - 1, -IZ),
		V(IX, FLOOR0, IZ),
		{ color = P.Floor, finish = F.Hardwood }
	)
	local stairTop = STAIR_Z0 + STEPS * RUN
	local upper = box(
		m,
		"UpperFloor",
		origin,
		V(-IX, FLOOR1 - 0.9, -IZ),
		V(IX, FLOOR1, IZ),
		{ color = P.Floor, finish = F.Hardwood }
	)
	local ceiling = box(
		m,
		"Ceiling",
		origin,
		V(-IX, FLOOR1 - 1.0, -IZ),
		V(IX, FLOOR1 - 0.9, IZ),
		{ color = P.Plaster, finish = F.Plaster }
	)
	Build.cut(
		upper,
		{ Build.hole(origin, V(STAIR_X0 - 1, FLOOR1 - 2, STAIR_Z0), V(STAIR_X1, FLOOR1 + 1, stairTop)) }
	)
	Build.cut(
		ceiling,
		{ Build.hole(origin, V(STAIR_X0 - 1, FLOOR1 - 2, STAIR_Z0), V(STAIR_X1, FLOOR1 + 1, stairTop)) }
	)
	box(
		m,
		"UpperCeiling",
		origin,
		V(-IX, 23.0, -IZ),
		V(IX, 23.2, IZ),
		{ color = P.Plaster, finish = F.Plaster }
	)

	local function partition(name, a: Vector3, b: Vector3, holes: { { Vector3 } }?)
		local p = box(m, name, origin, a, b, { color = P.Plaster, finish = F.Plaster })
		local cuts = {}
		for _, h in holes or {} do
			table.insert(cuts, Build.hole(origin, h[1], h[2]))
		end
		return Build.cut(p, cuts)
	end
	-- downstairs: living room in front, kitchen and dining behind, wide cased opening between
	partition(
		"KitchenWall",
		V(STAIR_X1, FLOOR0, 1.0),
		V(IX, FLOOR1 - 1, 1.5),
		{ { V(-7.5, FLOOR0, 0), V(0.5, FLOOR0 + 8, 3) } }
	)
	-- stair wall upstairs, closet wall over the stair foot, bedroom wall with a door
	partition(
		"StairWall",
		V(STAIR_X1, FLOOR1, -IZ),
		V(STAIR_X1 + 0.5, 23.0, IZ),
		{ { V(STAIR_X1 - 1, FLOOR1, stairTop + 0.2), V(STAIR_X1 + 2, FLOOR1 + 7.4, stairTop + 3.4) } }
	)
	partition("ClosetWall", V(-IX, FLOOR1, STAIR_Z0 - 0.5), V(STAIR_X1, 23.0, STAIR_Z0))
	partition(
		"BedroomWall",
		V(STAIR_X1 + 0.5, FLOOR1, 0.5),
		V(IX, 23.0, 1.0),
		{ { V(4, FLOOR1, 0), V(7.4, FLOOR1 + 7.4, 2) } }
	)

	Pieces.stairs(
		m,
		origin * CFrame.new((STAIR_X0 + STAIR_X1) / 2, FLOOR0, STAIR_Z0),
		STAIR_X1 - STAIR_X0,
		STEPS,
		(FLOOR1 - FLOOR0) / STEPS,
		RUN
	)
	-- handrail along the open side of the stair: newel post, rail and balusters
	local railX = STAIR_X1 - 0.15
	local rise = (FLOOR1 - FLOOR0) / STEPS
	local rail = {}
	table.insert(
		rail,
		box(
			nil,
			"Newel",
			origin,
			V(railX - 0.3, FLOOR0, STAIR_Z0 - 0.3),
			V(railX + 0.3, FLOOR0 + 3.8, STAIR_Z0 + 0.3),
			{ color = P.Trim }
		)
	)
	for i = 1, STEPS - 1 do
		local z = STAIR_Z0 + (i - 0.5) * RUN
		local y = FLOOR0 + i * rise
		table.insert(
			rail,
			box(
				nil,
				"Baluster",
				origin,
				V(railX - 0.09, y, z - 0.09),
				V(railX + 0.09, y + 3.0, z + 0.09),
				{ color = P.Trim }
			)
		)
	end
	local railLen = math.sqrt((STEPS * RUN) ^ 2 + (STEPS * rise) ^ 2)
	local pitch = math.atan2(STEPS * rise, STEPS * RUN)
	table.insert(
		rail,
		Build.part(
			nil,
			"Rail",
			V(0.3, 0.24, railLen),
			origin
				* CFrame.new(railX, FLOOR0 + 3.5 + STEPS * rise / 2, STAIR_Z0 + STEPS * RUN / 2)
				* CFrame.Angles(-pitch, 0, 0),
			{ color = P.Trim }
		)
	)
	Build.merge(m, "StairRail", rail, true)

	-- kitchen along the back wall: base cabinets, counter, sink, range, upper cabinets, fridge
	local cab = Color3.fromRGB(122, 150, 140)
	local back = IZ
	box(m, "BaseCabinets", origin, V(-2, FLOOR0, back - 2.1), V(10, FLOOR0 + 3.0, back), { color = cab })
	box(
		m,
		"Counter",
		origin,
		V(-2.2, FLOOR0 + 3.0, back - 2.3),
		V(10.1, FLOOR0 + 3.25, back),
		{ color = Color3.fromRGB(236, 232, 224), finish = { material = Enum.Material.Marble } }
	)
	for i = 0, 5 do
		local x = -2 + i * 2
		box(
			m,
			"CabinetDoor",
			origin,
			V(x + 0.12, FLOOR0 + 0.4, back - 2.16),
			V(x + 1.88, FLOOR0 + 2.4, back - 2.1),
			{ color = cab:Lerp(Color3.new(1, 1, 1), 0.08) }
		)
		box(
			m,
			"Pull",
			origin,
			V(x + 0.9, FLOOR0 + 2.0, back - 2.24),
			V(x + 1.1, FLOOR0 + 2.08, back - 2.16),
			{ color = P.Brass, finish = F.Metal }
		)
	end
	box(
		m,
		"Sink",
		origin,
		V(1.6, FLOOR0 + 3.1, back - 1.9),
		V(4.4, FLOOR0 + 3.27, back - 0.4),
		{ color = Color3.fromRGB(200, 204, 208), finish = F.Metal }
	)
	box(
		m,
		"Faucet",
		origin,
		V(2.9, FLOOR0 + 3.25, back - 0.4),
		V(3.1, FLOOR0 + 4.3, back - 0.2),
		{ color = Color3.fromRGB(200, 204, 208), finish = F.Metal }
	)
	box(
		m,
		"Range",
		origin,
		V(6.1, FLOOR0 + 3.25, back - 2.0),
		V(8.4, FLOOR0 + 3.32, back - 0.2),
		{ color = Color3.fromRGB(30, 30, 34) }
	)
	for _, span in { { -2, 0.6 }, { 5.4, 10 } } do
		box(
			m,
			"UpperCabinets",
			origin,
			V(span[1], FLOOR0 + 5.4, back - 1.2),
			V(span[2], FLOOR0 + 8.6, back),
			{ color = cab }
		)
	end
	box(
		m,
		"Fridge",
		origin,
		V(10.3, FLOOR0, back - 2.4),
		V(13.6, FLOOR0 + 6.8, back - 0.1),
		{ color = Color3.fromRGB(214, 216, 220), finish = F.Metal }
	)

	-- lights
	lightFixture(m, origin * CFrame.new(7, FLOOR1 - 1.15, -6), 22)
	lightFixture(m, origin * CFrame.new(5, FLOOR1 - 1.15, 6.5), 20)
	lightFixture(m, origin * CFrame.new(-6, FLOOR1 - 1.15, -7), 16)
	lightFixture(m, origin * CFrame.new(2, 22.85, -6), 20)
	lightFixture(m, origin * CFrame.new(2, 22.85, 6.5), 18)
	lightFixture(m, origin * CFrame.new(-12.3, 22.85, 10.5), 12)
end

function Colonial.build(parent: Instance, origin: CFrame, style: Style?, walkTop: number?): Model
	local s = style or Colonial.Styles.Cream
	Pieces.resetCache()
	local house = Build.model(parent, "House", { Style = "Colonial" })

	-- brick foundation
	local brick = { color = Color3.new(1, 1, 1), finish = F.Brick }
	box(
		house,
		"Foundation",
		origin,
		V(-HW - 0.15, -0.5, -HD - 0.15),
		V(HW + 0.15, FLOOR0 - 1, HD + 0.15),
		brick
	)
	-- the brick shows up to the siding; inside, it stops under the walls so floors stay clear
	for _, r in
		{
			{ V(-HW - 0.15, FLOOR0 - 1, -HD - 0.15), V(HW + 0.15, SIDING_BOTTOM, -HD + SIDING) },
			{ V(-HW - 0.15, FLOOR0 - 1, HD - SIDING), V(HW + 0.15, SIDING_BOTTOM, HD + 0.15) },
			{ V(-HW - 0.15, FLOOR0 - 1, -HD), V(-HW + SIDING, SIDING_BOTTOM, HD) },
			{ V(HW - SIDING, FLOOR0 - 1, -HD), V(HW + 0.15, SIDING_BOTTOM, HD) },
		}
	do
		local ring = box(house, "FoundationWall", origin, r[1], r[2], brick)
		if r[1].Z < -HD then
			-- the front door opening (door centered at front-face x 1.0, i.e. local x -1.0)
			Build.cut(ring, {
				Build.hole(
					origin,
					V(-1.0 - DOOR_W / 2, FLOOR0, -HD - 1),
					V(-1.0 + DOOR_W / 2, FLOOR0 + 1, -HD + 1)
				),
			})
		end
	end

	-- walls (front, back, sides) with their windows and doors
	local front = wall(house, origin, "FrontWall", V(0, 0, -HD), V(0, 0, -1), HW, HW - WALL, {
		win(-7.5, FLOOR0),
		{ kind = "door", x = 1.0, y = FLOOR0, w = DOOR_W, h = DOOR_H },
		win(8.5, FLOOR0),
		win(-7.5, FLOOR1),
		win(7.5, FLOOR1),
	}, s)
	wall(house, origin, "BackWall", V(0, 0, HD), V(0, 0, 1), HW, HW - WALL, {
		win(-7.5, FLOOR0),
		{ kind = "window", x = 3.0, y = FLOOR0 + 3.6, w = WIN_W, h = 4.4, shutters = true },
		win(-7.5, FLOOR1),
		win(7.5, FLOOR1),
	}, s)
	for _, side in { 1, -1 } do
		wall(
			house,
			origin,
			if side == 1 then "SideWallA" else "SideWallB",
			V(side * HW, 0, 0),
			V(side, 0, 0),
			HD - SIDING,
			HD - WALL,
			{
				win(-5.5, FLOOR0),
				win(5.5, FLOOR0),
				win(-5.5, FLOOR1),
				win(5.5, FLOOR1),
			},
			s
		)
	end

	-- corner boards, frieze under the eaves, band across each gable
	local trim = Build.model(house, "Trim")
	for _, sx in { 1, -1 } do
		for _, sz in { 1, -1 } do
			box(
				trim,
				"CornerBoard",
				origin,
				V(sx * (HW - 0.85), SIDING_BOTTOM, sz * (HD - 0.85)),
				V(sx * (HW + 0.25), WALL_TOP, sz * (HD + 0.25)),
				{ color = s.trim }
			)
		end
		box(
			trim,
			"Frieze",
			origin,
			V(sx * (HW + 0.2), WALL_TOP - 1.1, -HD),
			V(sx * HW, WALL_TOP, HD),
			{ color = s.trim }
		)
	end
	for _, sz in { 1, -1 } do
		box(
			trim,
			"GableBand",
			origin,
			V(-HW - 0.6, WALL_TOP - 0.5, sz * HD),
			V(HW + 0.6, WALL_TOP + 0.55, sz * (HD + 0.35)),
			{ color = s.trim }
		)
		box(
			trim,
			"GableShelf",
			origin,
			V(-HW - 0.9, WALL_TOP + 0.55, sz * HD),
			V(HW + 0.9, WALL_TOP + 0.8, sz * (HD + 0.6)),
			{ color = s.trim }
		)
	end

	-- roof, front gable facing the street
	local ridge = Pieces.gableRoof(house, origin * CFrame.new(0, WALL_TOP, 0), {
		halfW = HW,
		length = HD * 2,
		pitch = 32,
		eave = 1.4,
		rake = 1.2,
		thick = 0.7,
		roof = s.roof,
		trim = s.trim,
		gable = s.siding,
		gableDepth = SIDING,
		downspoutTo = 0,
	})
	for _, sz in { -1, 1 } do
		Pieces.gableVent(
			house,
			faceFrame(origin, V(0, WALL_TOP + ridge * 0.42, sz * HD), V(0, 0, sz)),
			2.4,
			3.0,
			s.trim
		)
	end

	porch(house, front, s, walkTop)
	interior(house, origin)
	return house
end

-- Where furniture goes, in the house's local frame (name -> CFrame at the floor, facing -Z).
Colonial.FurnitureSpots = {
	Sofa = CFrame.new(7, FLOOR0, -7.6) * CFrame.Angles(0, math.pi, 0),
	Armchair = CFrame.new(12.2, FLOOR0, -3.2) * CFrame.Angles(0, -math.rad(110), 0),
	TV = CFrame.new(7, FLOOR0, 0.1),
	Plant = CFrame.new(12.6, FLOOR0, -10.6),
	Dining = CFrame.new(4.6, FLOOR0, 5.0),
	Bed = CFrame.new(7, FLOOR1, -3.6) * CFrame.Angles(0, math.pi, 0),
	BedroomPlant = CFrame.new(-8.6, FLOOR1, -10.6),
	OfficePlant = CFrame.new(-8.6, FLOOR1, 10.4),
}
Colonial.Rugs = {
	{
		cf = CFrame.new(7, FLOOR0, -4.4),
		size = Vector3.new(9, 0.06, 6.5),
		color = Color3.fromRGB(196, 176, 150),
	},
	{
		cf = CFrame.new(7, FLOOR1, -4.4),
		size = Vector3.new(8, 0.06, 7),
		color = Color3.fromRGB(170, 186, 204),
	},
}

-- A furnished living room for House Cleaning (2026-12-11, docs/gameplay/HOUSE_JOBS_PLAN.md), in a
-- house already built: placeholders for the same realistic furniture as the upstairs apartments
-- (PropService fits the meshes when the server starts), and the floor the cleaning works on. The
-- house is "House" in its lot (its GroundFloor gives the frame). In the house's frame: the TV on
-- its stand against the kitchen wall, the coffee table and the sofa facing it with its back to the
-- front windows, a side table at the sofa's end, the bookshelf on the side wall between its
-- windows, and a lounge chair with a side table in the front corner by the stair. The front door
-- swings in on the hinge at x 0.6 (to z -9), so that corner and the way from the door to the
-- kitchen opening stay clear.
--
-- In Studio (Edit mode), then save the place:
--   local kit = game.ServerStorage.GrindLineKit:Clone()
--   require(kit.Colonial).furnish(workspace.Maplewood.BirchCt7.House, "7 Birch Ct"); kit:Destroy()
local FURNITURE_SCALE = 1.3 -- times the size it was generated at (the apartments use 1.5)
function Colonial.furnish(house: Model, address: string): Model
	local old = house:FindFirstChild("LivingRoom")
	if old then
		old:Destroy()
	end
	local floor = house:FindFirstChild("GroundFloor", true) :: BasePart
	local origin = CFrame.new(
		floor.Position.X,
		floor.Position.Y + floor.Size.Y / 2 - FLOOR0,
		floor.Position.Z
	) * floor.CFrame.Rotation
	local m = Build.model(house, "LivingRoom", { Address = address, CleaningJob = "HomeCleaning" })
	local function piece(name: string, size: Vector3, x: number, z: number, face: Vector3, dusty: number?)
		local s = size * FURNITURE_SCALE
		local at = origin * V(x, FLOOR0 + s.Y / 2, z)
		local look = origin:VectorToWorldSpace(face.Unit)
		local p = Build.part(m, name, s, CFrame.lookAt(at, at + look), {
			transparency = 1,
			collide = false,
			shadow = false,
		})
		p.CanQuery = false
		p:SetAttribute("Prop", name)
		if dusty then
			p:SetAttribute("Dusty", dusty * FURNITURE_SCALE)
		end
		return p
	end
	local X, Z = V(1, 0, 0), V(0, 0, 1)
	piece("TVStand", V(5, 1.792, 1.511), 7.5, 1.0 - 1.511 * FURNITURE_SCALE / 2, -Z, 1.79)
	local tv = piece("Television", V(3.595, 2.6, 0.775), 7.5, 1.0 - 1.511 * FURNITURE_SCALE / 2, -Z)
	tv.CFrame += Vector3.new(0, 1.792 * FURNITURE_SCALE, 0)
	piece("CoffeeTable", V(3.602, 1.182, 2.2), 7.5, -4.3, Z, 1.16)
	piece("Sofa", V(7, 2.462, 2.613), 7.3, -9.0, Z)
	piece("SideTable", V(1.6, 2.414, 1.596), 12.95, -9.2, Z, 1.3)
	piece("Bookshelf", V(3.444, 4.885, 1.3), HW - WALL - 0.05 - 1.3 * FURNITURE_SCALE / 2, -1.5, -X)
	piece("LoungeChair", V(2.644, 3.2, 3.983), -9.3, -8.6, V(1, 0, 0.6))
	piece("SideTable", V(1.6, 2.414, 1.596), -12.6, -5.9, Z, 1.3)
	-- the floor the cleaning works on: the living room, from the front wall to the kitchen wall
	-- (the stair's foot and the furniture are left out where the spots are laid)
	local IX, IZ = HW - WALL, HD - WALL
	local area =
		box(m, "LivingArea", origin, V(-IX + 0.2, FLOOR0, -IZ + 0.2), V(IX - 0.2, FLOOR0 + 0.2, 0.8), {
			transparency = 1,
			collide = false,
			shadow = false,
		})
	area.CanQuery = false
	area.CanTouch = false
	return m
end

Colonial.Dimensions = {
	halfWidth = HW,
	halfDepth = HD,
	floor0 = FLOOR0,
	floor1 = FLOOR1,
	porchFront = PORCH_D, -- the porch reaches this far in front of the front wall
	stepsFront = PORCH_D + 3.3, -- three steps to the ground (the benchmark); see Colonial.stepsFront
	walkX = 1.0, -- front walk centered on the door (front-face x, = -local X)
}

return Colonial
