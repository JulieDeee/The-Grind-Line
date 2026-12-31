--!strict
-- Maplewood Community Center: a red-brick Colonial Revival hall facing Maple Ave (west), behind the
-- Main Street shops. A two-story center block with a columned portico, a white pediment and a
-- clock cupola, between two one-story wings. A front lawn with a walk, a flagpole and a monument
-- sign runs out to the Maple Ave sidewalk; the path from Main Street (between Maple Market and
-- Spoke & Pedal) ends at a side door in the south wing.
--
-- Inside, ready for the career milestones (nothing works yet). Each place where a feature will
-- hook in has an invisible "ServicePoint" part with attributes PlaceId = "CommunityCenter" and
-- Service:
--   * Lobby (center block): "MunicipalContracts" at the City Contracts desk, and
--     "CareerOpportunities" at the job board.
--   * North wing, Training Center: "CareerTraining" at the instructor's desk (classroom).
--   * South wing, Certification Office: "Certifications" at the testing desk.
--
-- Rebuild in Studio (Edit mode), then save the place:
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.CommunityCenter).build(); kit:Destroy()

local Workspace = game:GetService("Workspace")

local Build = require(script.Parent.Build)
local Home = require(script.Parent.Home)
local Pieces = require(script.Parent.Pieces)
local Scene = require(script.Parent.Scene)
local Storefront = require(script.Parent.Storefront)

local CommunityCenter = {}

local P = Build.Palette
local F = Build.Finish
local box = Build.box
local V = Vector3.new

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- Layout (world). The front faces -X, Maple Ave; its east sidewalk ends at x 22.
local SIDEWALK_X = 22
local ZC = -118 -- the center block's middle (z)
local FLOOR0 = 1.4
local CENTER_X, CENTER_HW, CENTER_HD = 66, 17, 20 -- x 46 to 86, z -135 to -101
local WING_X, WING_HW, WING_HD = 76, 12, 16 -- x 60 to 92
local SOUTH_Z, NORTH_Z = ZC + CENTER_HW + WING_HW, ZC - CENTER_HW - WING_HW -- -89 and -147
local FRONT_X = CENTER_X - CENTER_HD -- 46
local PORTICO_X = FRONT_X - 10 -- the portico's front edge
-- The strip of bare soil in front of each wing's foundation bed (Full Grounds Gardening): from x0
-- to x1, where the bed's mulch and shrubs start; it runs the bed's length.
local WING_BED = { x0 = WING_X - WING_HD - 7.6, x1 = WING_X - WING_HD - 3.6 } -- x 52.4 to 56.4
local WALK_TOP = 0.4
local STOOP = 6.7 -- a side door's stoop (3.4) and three steps (1.1 each) out from the wall
local TURN = CFrame.Angles(0, math.pi / 2, 0) -- a Home frame's front (-Z) faces -X

local BRICK = rgb(232, 214, 206) -- tints the red brick texture (GL_FoundationBrick, the same brick as the house foundations)
local WHITE = rgb(246, 244, 238)
local COLORS: Home.Colors = {
	siding = WHITE, -- gables and pediments (the walls are turned to brick after building)
	trim = WHITE,
	accent = rgb(24, 40, 32), -- shutters and doors: deep green, nearly black
	roof = rgb(64, 66, 72),
}
local STONE = { color = rgb(212, 204, 188), finish = { material = Enum.Material.Limestone } }
local PAVERS = { color = rgb(170, 104, 84), finish = { material = Enum.Material.Brick } }
local CONCRETE = { color = P.Concrete, finish = F.Concrete }
local WOOD = { color = rgb(122, 84, 54), finish = F.Wood }
local DESK = rgb(150, 110, 74)
local INSIDE = rgb(240, 234, 222)
local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)

local function win(x: number, y: number, w: number, h: number, shutters: boolean): Home.Opening
	return { kind = "window", x = x, y = y, w = w, h = h, shutters = shutters }
end

local LOWER_Y, UPPER_Y = FLOOR0 + 2.2, 15.2

CommunityCenter.Center = {
	hw = CENTER_HW,
	hd = CENTER_HD,
	floor0 = FLOOR0,
	wallTop = 25,
	roof = { side = false, pitch = 32, eave = 1.2, rake = 1.0 },
	front = {
		{ kind = "door", x = 0, y = FLOOR0, w = 4.8, h = 8.8 },
		win(-9.5, LOWER_Y, 4.2, 8.2, false),
		win(9.5, LOWER_Y, 4.2, 8.2, false),
		win(-9.5, UPPER_Y, 4.2, 6.4, false),
		win(0, UPPER_Y, 4.2, 6.4, false),
		win(9.5, UPPER_Y, 4.2, 6.4, false),
	},
	back = {
		win(-9.5, LOWER_Y, 4.2, 8.2, false),
		win(9.5, LOWER_Y, 4.2, 8.2, false),
		win(-9.5, UPPER_Y, 4.2, 6.4, false),
		win(0, UPPER_Y, 4.2, 6.4, false),
		win(9.5, UPPER_Y, 4.2, 6.4, false),
	},
	sides = {}, -- cut by hand: the wings stand against most of each side
	frontVent = false,
	inside = INSIDE,
} :: Home.Plan

CommunityCenter.Wing = {
	hw = WING_HW,
	hd = WING_HD,
	floor0 = FLOOR0,
	wallTop = 13,
	roof = { side = true, pitch = 30, eave = 1.2, rake = 0.8 },
	front = {
		win(-6.6, LOWER_Y, 3.8, 7.4, true),
		win(0, LOWER_Y, 3.8, 7.4, true),
		win(6.6, LOWER_Y, 3.8, 7.4, true),
	},
	back = {
		win(-6.6, LOWER_Y, 3.8, 7.4, false),
		win(0, LOWER_Y, 3.8, 7.4, false),
		win(6.6, LOWER_Y, 3.8, 7.4, false),
	},
	sides = {},
	inside = INSIDE,
} :: Home.Plan

local function noGrass(parent: Instance, name: string, a: Vector3, b: Vector3, props: Build.Props): BasePart
	local p = box(parent, name, CFrame.identity, a, b, props)
	p:SetAttribute("NoGrass", true)
	return p
end

-- An invisible spot where a career feature will hook in (see the header).
local function servicePoint(parent: Instance, cf: CFrame, a: Vector3, b: Vector3, service: string)
	local point = box(parent, "ServicePoint", cf, a, b, { transparency = 1, collide = false, shadow = false })
	point.CanQuery = false
	point.CanTouch = false
	point:SetAttribute("PlaceId", "CommunityCenter")
	point:SetAttribute("Service", service)
	return point
end

-- The wall model's brick and plaster layers (unions after the openings are cut).
local function layers(wall: Instance): { BasePart }
	local out = {}
	for _, c in wall:GetChildren() do
		if c:IsA("BasePart") and (c.Name == "Siding" or c.Name == "Plaster") then
			table.insert(out, c)
		end
	end
	return out
end

-- Cuts an opening through a wall (face frame f, +Z outward, x across) and sets a window, a door
-- or (kind "passage") a cased opening in it.
-- `openAngle`: a door's swing (Pieces.door; nil swings in, 95)
local function opening(wall: Instance, f: CFrame, o: Home.Opening, wallThick: number?, openAngle: number?)
	for _, layer in layers(wall) do
		Build.cut(layer, { Build.hole(f, V(o.x - o.w / 2, o.y, -2), V(o.x + o.w / 2, o.y + o.h, 1)) })
	end
	local of = f * CFrame.new(o.x, o.y, 0)
	if o.kind == "window" then
		Pieces.window(wall, of, {
			w = o.w,
			h = o.h,
			wall = 1,
			shutters = o.shutters,
			trim = COLORS.trim,
			accent = COLORS.accent,
		})
	elseif o.kind == "door" then
		Pieces.door(wall, of, { w = o.w, h = o.h, wall = 1, trim = COLORS.trim, accent = COLORS.accent, openAngle = openAngle })
	else
		-- a cased opening through two walls back to back (the frame's face between them): boards
		-- lining the jambs and head, a casing on each room's face, and a threshold
		local d = (wallThick or 2) / 2
		local x0, x1, top = o.x - o.w / 2, o.x + o.w / 2, o.y + o.h
		local trim = { color = COLORS.trim }
		box(wall, "Lining", f, V(x0, o.y, -d), V(x0 + 0.2, top, d), trim)
		box(wall, "Lining", f, V(x1 - 0.2, o.y, -d), V(x1, top, d), trim)
		box(wall, "Lining", f, V(x0, top - 0.2, -d), V(x1, top, d), trim)
		local t = 0.5
		for _, s in { -1, 1 } do
			local z0, z1 = s * d, s * (d + 0.15)
			box(wall, "Casing", f, V(x0 - t, o.y, z0), V(x0 + 0.2, top + t, z1), trim)
			box(wall, "Casing", f, V(x1 - 0.2, o.y, z0), V(x1 + t, top + t, z1), trim)
			box(wall, "Casing", f, V(x0 - t, top - 0.2, z0), V(x1 + t, top + t, z1), trim)
		end
		box(wall, "Threshold", f, V(x0, o.y - 0.4, -d), V(x1, o.y + 0.24, d), WOOD) -- covers the foundation's top edge
	end
end

-- Brick walls and gables, no corner boards (they belong on siding), stone sills under the brick.
local function toBrick(building: Instance)
	for _, d in building:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Name == "Siding" or d.Name == "Gable" then
				d.Color = BRICK
				d.Material = Enum.Material.Brick
				d.MaterialVariant = "GL_FoundationBrick"
			elseif d.Name == "CornerBoard" then
				d:Destroy()
			end
		end
	end
end

-- One block of the building (a Home), its walls in brick, with an interior.
local function block(parent: Instance, name: string, origin: CFrame, plan: Home.Plan, ceiling: number): Model
	local m = Build.model(parent, name, { NoGrass = true })
	local house = Home.build(m, origin, plan, COLORS)
	house.Name = "Building"
	toBrick(house)
	Storefront.interior(
		m,
		origin,
		plan,
		{ floor = rgb(176, 136, 98), finish = F.Hardwood, ceiling = ceiling }
	)
	return m
end

local function sideFrame(origin: CFrame, plan: Home.Plan, s: number): CFrame
	return Home.faceFrame(origin, V(s * plan.hw, 0, 0), V(s, 0, 0))
end

-- A sign on a face frame, the same lettering on both faces when `both`.
local function sign(
	parent: Instance,
	f: CFrame,
	x: number,
	y: number,
	w: number,
	h: number,
	text: string,
	both: boolean?
)
	local s = Storefront.sign(parent, f, x, y, w, h, {
		text = text,
		board = rgb(30, 56, 44),
		frame = rgb(214, 182, 110),
		ink = rgb(244, 236, 214),
		font = SERIF,
	})
	if both then
		local board = s:FindFirstChild("Board") :: BasePart
		local gui = board:FindFirstChildOfClass("SurfaceGui")
		if gui then
			local back = gui:Clone()
			back.Face = Enum.NormalId.Front
			back.Parent = board
		end
	end
	return s
end

-- Round white column with a square plinth and capital (frame at its bottom center).
local function column(parent: Instance, f: CFrame, height: number)
	local c = { color = WHITE }
	local parts = {
		box(nil, "Plinth", f, V(-1.3, 0, -1.3), V(1.3, 0.8, 1.3), c),
		box(nil, "Torus", f, V(-1.15, 0.8, -1.15), V(1.15, 1.2, 1.15), c),
		Build.part(
			nil,
			"Shaft",
			V(height - 2.6, 1.9, 1.9),
			f * CFrame.new(0, 1.2 + (height - 2.6) / 2, 0) * CFrame.Angles(0, 0, math.pi / 2),
			{
				color = WHITE,
				shape = Enum.PartType.Cylinder,
			}
		),
		box(nil, "Echinus", f, V(-1.15, height - 1.4, -1.15), V(1.15, height - 0.7, 1.15), c),
		box(nil, "Abacus", f, V(-1.4, height - 0.7, -1.4), V(1.4, height, 1.4), c),
	}
	Build.merge(parent, "Column", parts, true)
end

-- The full-height portico: stone deck and steps, four columns, the entablature with the name,
-- and a white pediment.
local function portico(m: Instance)
	local p = Build.model(m, "Portico", { NoGrass = true })
	local w = 14.6 -- half width (z)
	local f = CFrame.new(0, 0, ZC) -- x as world x
	box(p, "Deck", f, V(PORTICO_X, 0, -w), V(FRONT_X, FLOOR0, w), STONE)
	-- three steps down to the forecourt, across the middle
	for i = 1, 3 do
		local top = FLOOR0 - i * FLOOR0 / 3
		box(p, "Step", f, V(PORTICO_X - i * 1.2, 0, -8), V(PORTICO_X - (i - 1) * 1.2, top + 0.02, 8), STONE)
	end
	local ramp = Build.part(
		p,
		"StepRamp",
		V(16, FLOOR0, 3.6),
		CFrame.new(PORTICO_X - 1.8, FLOOR0 / 2, ZC) * CFrame.Angles(0, math.pi / 2, 0),
		{
			class = "WedgePart",
			transparency = 1,
			shadow = false,
		}
	)
	ramp:SetAttribute("Collision", true)
	local top = 22
	for _, z in { -12.4, -4.4, 4.4, 12.4 } do
		column(p, CFrame.new(PORTICO_X + 1.6, FLOOR0, ZC + z), top - FLOOR0)
	end
	-- entablature: architrave, frieze (the name) and cornice
	box(p, "Architrave", f, V(PORTICO_X + 0.2, top, -w), V(FRONT_X, top + 1.0, w), { color = WHITE })
	box(p, "Frieze", f, V(PORTICO_X + 0.5, top + 1.0, -w), V(FRONT_X, top + 3.0, w), { color = WHITE })
	box(p, "Cornice", f, V(PORTICO_X - 0.3, top + 3.0, -w - 0.5), V(FRONT_X, top + 3.6, w + 0.5), {
		color = WHITE,
	})
	box(p, "Soffit", f, V(PORTICO_X + 0.5, top - 0.05, -w + 0.4), V(FRONT_X, top, w - 0.4), {
		color = rgb(236, 238, 236),
	})
	-- the name on the frieze, gilded letters
	local frieze = Build.part(p, "NameBoard", V(0.1, 1.7, 22), CFrame.new(PORTICO_X + 0.45, top + 2.0, ZC), {
		color = WHITE,
		collide = false,
	})
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Left -- -X, toward the street
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.8
	gui.Parent = frieze
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = SERIF
	label.TextScaled = true
	label.Text = "MAPLEWOOD COMMUNITY CENTER"
	label.TextColor3 = rgb(150, 116, 52)
	label.Parent = gui
	-- pediment (its ridge runs back to the building, matching the main roof's pitch)
	Pieces.gableRoof(p, CFrame.new((PORTICO_X + FRONT_X) / 2 - 0.2, top + 3.6, ZC) * TURN, {
		halfW = w + 0.2,
		length = FRONT_X - PORTICO_X + 0.6,
		pitch = 32,
		eave = 0.5,
		rake = 0.6,
		thick = 0.6,
		roof = COLORS.roof,
		trim = WHITE,
		gable = WHITE,
		gableDepth = 0.5,
		gutters = false,
	})
	-- a round window (oculus) in the pediment
	local oc = Build.part(p, "Oculus", V(0.3, 3.2, 3.2), CFrame.new(PORTICO_X - 0.15, top + 6.4, ZC), {
		color = P.Glass,
		finish = F.Glass,
		shape = Enum.PartType.Cylinder,
		reflectance = 0.2,
	})
	oc.CastShadow = false
	Build.part(p, "OculusRing", V(0.25, 3.9, 3.9), CFrame.new(PORTICO_X - 0.05, top + 6.4, ZC), {
		color = WHITE,
		shape = Enum.PartType.Cylinder,
	})
	-- lanterns either side of the door, and a fanlight over it
	for _, z in { -3.6, 3.6 } do
		Scene.place(
			p,
			"Lantern",
			CFrame.new(FRONT_X - 0.6, FLOOR0 + 6.4, ZC + z) * CFrame.Angles(0, -math.pi / 2, 0)
		)
	end
	local fan = Build.part(p, "Fanlight", V(0.2, 5.4, 5.4), CFrame.new(FRONT_X - 0.05, FLOOR0 + 8.8, ZC), {
		color = P.Glass,
		finish = F.Glass,
		shape = Enum.PartType.Cylinder,
		reflectance = 0.2,
	})
	Build.cut(fan, { Build.hole(CFrame.new(FRONT_X, FLOOR0 + 8.8 - 3, ZC), V(-1, -0.1, -3), V(1, 3, 3)) })
	return p
end

-- The cupola on the center block's ridge: a white louvered base with a clock facing the street,
-- a cornice, a copper dome and a weathervane.
local function cupola(m: Instance, ridgeY: number)
	local c = Build.model(m, "Cupola")
	local at = CFrame.new(CENTER_X - 6, ridgeY - 2.2, ZC)
	local h = 3.2
	box(c, "Base", at, V(-h, 0, -h), V(h, 6.4, h), { color = WHITE })
	box(c, "Belt", at, V(-h - 0.3, 6.4, -h - 0.3), V(h + 0.3, 6.9, h + 0.3), { color = WHITE })
	box(c, "Lantern", at, V(-h + 0.5, 6.9, -h + 0.5), V(h - 0.5, 11.4, h - 0.5), { color = WHITE })
	for k = 0, 3 do
		local face = at * CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(0, 7.4, h - 0.5)
		Pieces.gableVent(c, face, 3.0, 3.4, WHITE)
	end
	box(c, "Cornice", at, V(-h - 0.4, 11.4, -h - 0.4), V(h + 0.4, 12.0, h + 0.4), { color = WHITE })
	Build.part(c, "Drum", V(1.0, 5.6, 5.6), at * CFrame.new(0, 12.5, 0) * CFrame.Angles(0, 0, math.pi / 2), {
		color = rgb(104, 160, 140),
		finish = F.Metal,
		shape = Enum.PartType.Cylinder,
	})
	local dome = Build.part(c, "Dome", V(5.6, 5.6, 5.6), at * CFrame.new(0, 13.0, 0), {
		color = rgb(104, 160, 140),
		finish = F.Metal,
		shape = Enum.PartType.Ball,
	})
	Build.cut(dome, { Build.hole(at * CFrame.new(0, 13.0, 0), V(-4, -4, -4), V(4, 0, 4)) })
	Build.part(c, "Finial", V(0.6, 0.6, 0.6), at * CFrame.new(0, 16.1, 0), {
		color = P.Brass,
		finish = F.Metal,
		shape = Enum.PartType.Ball,
	})
	box(
		c,
		"Rod",
		at,
		V(-0.08, 16.2, -0.08),
		V(0.08, 19.2, 0.08),
		{ color = rgb(30, 30, 32), finish = F.Metal }
	)
	box(
		c,
		"Arrow",
		at,
		V(-1.6, 18.2, -0.06),
		V(1.6, 18.4, 0.06),
		{ color = rgb(30, 30, 32), finish = F.Metal }
	)
	box(c, "Tail", at, V(1.2, 17.8, -0.05), V(1.9, 18.8, 0.05), { color = rgb(30, 30, 32), finish = F.Metal })
	-- the clock, on the street (-X) face of the base
	local cf = at * CFrame.new(-h - 0.05, 3.2, 0)
	Build.part(
		c,
		"ClockRim",
		V(0.2, 4.6, 4.6),
		cf,
		{ color = rgb(30, 30, 32), finish = F.Metal, shape = Enum.PartType.Cylinder }
	)
	Build.part(c, "ClockFace", V(0.25, 4.1, 4.1), cf * CFrame.new(-0.03, 0, 0), {
		color = rgb(250, 246, 232),
		shape = Enum.PartType.Cylinder,
	})
	local ink = { color = rgb(24, 24, 26), collide = false }
	for k = 0, 11 do
		local a = k * math.pi / 6
		local long = k % 3 == 0
		Build.part(
			c,
			"Tick",
			V(0.1, if long then 0.5 else 0.3, 0.14),
			cf * CFrame.Angles(a, 0, 0) * CFrame.new(-0.17, 1.65, 0),
			ink
		)
	end
	Build.part(
		c,
		"HourHand",
		V(0.1, 1.2, 0.18),
		cf * CFrame.Angles(math.rad(-60), 0, 0) * CFrame.new(-0.2, 0.55, 0),
		ink
	)
	Build.part(
		c,
		"MinuteHand",
		V(0.1, 1.7, 0.12),
		cf * CFrame.Angles(math.rad(60), 0, 0) * CFrame.new(-0.22, 0.8, 0),
		ink
	)
	return c
end

-- A desk with a wood top on panel legs; returns its frame (top center).
local function desk(parent: Instance, cf: CFrame, w: number, d: number, h: number?)
	local top = h or 2.7
	box(parent, "DeskTop", cf, V(-w / 2, top - 0.2, -d / 2), V(w / 2, top, d / 2), WOOD)
	for _, s in { -1, 1 } do
		box(
			parent,
			"DeskSide",
			cf,
			V(s * w / 2 - 0.15, 0, -d / 2 + 0.1),
			V(s * w / 2 + 0.15 * -s, top - 0.2, d / 2 - 0.1),
			{
				color = DESK,
			}
		)
	end
	box(
		parent,
		"Modesty",
		cf,
		V(-w / 2 + 0.2, 0.8, d / 2 - 0.25),
		V(w / 2 - 0.2, top - 0.2, d / 2 - 0.1),
		{ color = DESK }
	)
end

-- A simple chair facing -Z in its frame.
local function chair(parent: Instance, cf: CFrame)
	local metal = { color = rgb(48, 50, 54), finish = F.Metal }
	box(parent, "Seat", cf, V(-0.8, 1.5, -0.8), V(0.8, 1.7, 0.8), { color = rgb(60, 82, 104) })
	box(parent, "Back", cf, V(-0.8, 1.7, 0.6), V(0.8, 3.4, 0.8), { color = rgb(60, 82, 104) })
	for _, x in { -0.65, 0.65 } do
		for _, z in { -0.65, 0.65 } do
			box(parent, "Leg", cf, V(x - 0.07, 0, z - 0.07), V(x + 0.07, 1.5, z + 0.07), metal)
		end
	end
end

-- A computer monitor on a desk top (frame at the top surface, screen facing -Z).
local function monitor(parent: Instance, cf: CFrame)
	box(
		parent,
		"Stand",
		cf,
		V(-0.3, 0, -0.2),
		V(0.3, 0.5, 0.2),
		{ color = rgb(40, 40, 44), finish = F.Metal }
	)
	box(
		parent,
		"Monitor",
		cf,
		V(-1.0, 0.5, -0.1),
		V(1.0, 1.8, 0.05),
		{ color = rgb(32, 32, 36), finish = F.Metal }
	)
	local screen = box(parent, "Screen", cf, V(-0.9, 0.6, -0.12), V(0.9, 1.7, -0.1), {
		color = rgb(120, 170, 200),
		finish = { material = Enum.Material.Neon },
		collide = false,
	})
	screen.Transparency = 0.35
end

-- A cork board with pinned notices (frame on the wall face, +Z into the room).
local function board(parent: Instance, f: CFrame, w: number, h: number, seed: number)
	box(parent, "BoardFrame", f, V(-w / 2 - 0.3, -0.3, 0), V(w / 2 + 0.3, h + 0.3, 0.2), WOOD)
	box(parent, "Cork", f, V(-w / 2, 0, 0.2), V(w / 2, h, 0.3), {
		color = rgb(188, 150, 104),
		finish = { material = Enum.Material.Sand },
	})
	local r = Random.new(seed)
	local papers = { rgb(250, 248, 240), rgb(250, 236, 160), rgb(200, 228, 246), rgb(250, 210, 200) }
	local cols, rows = math.floor(w / 2.2), math.floor(h / 2.4)
	for i = 0, cols - 1 do
		for j = 0, rows - 1 do
			if r:NextNumber() < 0.8 then
				local x = -w / 2 + (i + 0.5) * w / cols + r:NextNumber(-0.3, 0.3)
				local y = (j + 0.5) * h / rows + r:NextNumber(-0.25, 0.25)
				local pw, ph = r:NextNumber(1.2, 1.7), r:NextNumber(1.4, 2.0)
				Build.part(
					parent,
					"Notice",
					V(pw, ph, 0.04),
					f * CFrame.new(x, y, 0.33) * CFrame.Angles(0, 0, r:NextNumber(-0.08, 0.08)),
					{
						color = papers[r:NextInteger(1, #papers)],
						collide = false,
						shadow = false,
					}
				)
			end
		end
	end
end

-- (Milestone 8.3) The Community Board: this week's top 10 professionals. Maplewood's forest green,
-- muted gold and cream. On the lobby's south wall between the doorway to the south wing (x 67 to 73)
-- and the back wall (x 85), opposite the job board, facing into the hall (-Z). LeaderboardService
-- draws the names on "Face" (a SurfaceGui on its room side, NormalId.Back). Its own world frame, so
-- it can be added to the built place on its own (buildCommunityBoard) as well as with the lobby.
local BOARD_FRAME = CFrame.new(79, FLOOR0 + 2.4, -102) * CFrame.Angles(0, math.pi, 0) -- +Z into the hall
local BOARD_W, BOARD_H = 9, 8 -- a stud clear of the doorway's casing and the back wall each side
local FOREST = rgb(20, 83, 45)
local GOLD = rgb(176, 141, 66)
local CREAM = rgb(250, 244, 228)

local function communityBoard(parent: Instance): Model
	local B = Build.model(parent, "CommunityBoard")
	local f = BOARD_FRAME
	local w, h = BOARD_W, BOARD_H
	-- the forest green frame, a thin gold line inside it, then the cream face
	box(
		B,
		"Frame",
		f,
		V(-w / 2 - 0.5, -0.5, 0),
		V(w / 2 + 0.5, h + 0.5, 0.25),
		{ color = FOREST, finish = F.Wood }
	)
	box(
		B,
		"TrimTop",
		f,
		V(-w / 2 - 0.12, h, 0.25),
		V(w / 2 + 0.12, h + 0.12, 0.33),
		{ color = GOLD, finish = F.Metal }
	)
	box(
		B,
		"TrimBottom",
		f,
		V(-w / 2 - 0.12, -0.12, 0.25),
		V(w / 2 + 0.12, 0, 0.33),
		{ color = GOLD, finish = F.Metal }
	)
	box(B, "TrimLeft", f, V(-w / 2 - 0.12, 0, 0.25), V(-w / 2, h, 0.33), { color = GOLD, finish = F.Metal })
	box(B, "TrimRight", f, V(w / 2, 0, 0.25), V(w / 2 + 0.12, h, 0.33), { color = GOLD, finish = F.Metal })
	local face =
		box(B, "Face", f, V(-w / 2, 0, 0.25), V(w / 2, h, 0.3), { color = CREAM, finish = F.Plaster })
	face.CanCollide = false
	face.CastShadow = false
	-- a small brass plaque under it
	box(B, "Plaque", f, V(-2, -1.25, 0.05), V(2, -0.65, 0.15), { color = GOLD, finish = F.Metal })
	return B
end

-- Adds (or replaces) the Community Board in the built place (Studio, Edit mode):
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.CommunityCenter).buildCommunityBoard(); kit:Destroy()
function CommunityCenter.buildCommunityBoard(): Model
	local lobbyModel = (Workspace :: any).CommunityCenter.CenterBlock.Lobby
	local old = lobbyModel:FindFirstChild("CommunityBoard")
	if old then
		old:Destroy()
	end
	return communityBoard(lobbyModel)
end

-- Lobby (center block): the City Contracts desk, the job board, benches, a pendant light.
local function lobby(m: Instance, origin: CFrame)
	local f0 = FLOOR0
	local L = Build.model(m, "Lobby")
	-- the desk across the back, facing the door (local -Z is the front)
	local deskAt = origin * CFrame.new(0, f0, 11)
	box(L, "DeskBase", deskAt, V(-7, 0, -1.3), V(7, 3.6, 1.3), { color = rgb(48, 70, 58) })
	box(L, "DeskTop", deskAt, V(-7.3, 3.6, -1.5), V(7.3, 3.9, 1.5), WOOD)
	for _, x in { -3.6, 3.6 } do
		monitor(L, deskAt * CFrame.new(x, 3.9, 0.4) * CFrame.Angles(0, math.pi, 0)) -- facing the clerk
	end
	servicePoint(L, deskAt, V(-7, 0, -4.6), V(7, 6, -1.5), "MunicipalContracts")
	local back = Home.faceFrame(origin, V(0, 0, CENTER_HD - 1), V(0, 0, -1))
	sign(L, back, 0, f0 + 9.2, 14, 2.6, "CITY CONTRACTS & PERMITS")
	-- the job board on the north wall, near the front
	local north = Home.faceFrame(origin, V(CENTER_HW - 1, 0, 0), V(-1, 0, 0))
	board(L, north * CFrame.new(-9.5, f0 + 3.0, 0), 9, 5.4, 7)
	sign(L, north, -9.5, f0 + 9.0, 10, 1.8, "CAREER OPPORTUNITIES")
	servicePoint(L, north, V(-14, f0, 0), V(-5, f0 + 6, 3.5), "CareerOpportunities")
	-- benches by the south wall, an announcement board over them
	local south = Home.faceFrame(origin, V(-(CENTER_HW - 1), 0, 0), V(1, 0, 0))
	board(L, south * CFrame.new(9.5, f0 + 3.4, 0), 8, 4.6, 11)
	Scene.place(L, "Bench", south * CFrame.new(9.5, f0, 1.6) * CFrame.Angles(0, math.pi, 0))
	communityBoard(L) -- (8.3) further along the same wall

	Scene.place(L, "HousePlant", origin * CFrame.new(-CENTER_HW + 2.5, f0, -CENTER_HD + 2.5))
	Scene.place(L, "HousePlant", origin * CFrame.new(CENTER_HW - 2.5, f0, -CENTER_HD + 2.5))
	-- a pendant light hanging in the double-height hall
	local hang = origin * CFrame.new(0, 0, -3)
	box(
		L,
		"Chain",
		hang,
		V(-0.06, 14.6, -0.06),
		V(0.06, 23.2, 0.06),
		{ color = rgb(40, 40, 42), finish = F.Metal, collide = false }
	)
	local globe = Build.part(L, "Pendant", V(2.6, 2.6, 2.6), hang * CFrame.new(0, 13.4, 0), {
		color = rgb(255, 238, 200),
		finish = { material = Enum.Material.Neon },
		shape = Enum.PartType.Ball,
		collide = false,
		shadow = false,
	})
	globe.Transparency = 0.15
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 222, 176)
	light.Brightness = 1.2
	light.Range = 30
	light.Shadows = false
	light.Parent = globe
	-- a stone floor medallion inside the door
	Build.part(
		L,
		"Medallion",
		V(0.06, 8, 8),
		origin * CFrame.new(0, f0 + 0.04, -9) * CFrame.Angles(0, 0, math.pi / 2),
		{
			color = rgb(218, 210, 194),
			finish = { material = Enum.Material.Marble },
			shape = Enum.PartType.Cylinder,
			collide = false,
		}
	)
end

-- North wing, the Training Center: a classroom of desks facing a whiteboard, the instructor's desk.
local function trainingRoom(m: Instance, origin: CFrame)
	local f0 = FLOOR0
	local R = Build.model(m, "TrainingCenter")
	-- the whiteboard on the outer (north) end wall, between its windows; desks face it. The room is
	-- set east of the middle (x runs east here) so the aisle from the lobby's passage (x -6) is clear.
	local wallF = Home.faceFrame(origin, V(WING_HW - 1, 0, 0), V(-1, 0, 0))
	local bx = 2.5
	box(R, "WhiteboardFrame", wallF, V(bx - 4.8, f0 + 3.0, 0), V(bx + 4.8, f0 + 8.2, 0.2), {
		color = rgb(180, 184, 190),
		finish = F.Metal,
	})
	box(
		R,
		"Whiteboard",
		wallF,
		V(bx - 4.6, f0 + 3.2, 0.2),
		V(bx + 4.6, f0 + 8.0, 0.28),
		{ color = rgb(250, 250, 250) }
	)
	sign(R, wallF, bx, f0 + 9.0, 9.6, 1.6, "TRAINING CENTER")
	-- the instructor's desk in front of the board
	-- its front panel faces the class; the screen faces the instructor, between the desk and the board
	local inst = wallF * CFrame.new(bx, f0, 3.6)
	desk(R, inst, 5, 2.4)
	monitor(R, inst * CFrame.new(1.2, 2.7, 0.3))
	servicePoint(R, wallF, V(bx - 4, f0, 4.8), V(bx + 4, f0 + 6, 8.4), "CareerTraining")
	-- two columns of student desks, three rows, each with a chair (facing the board)
	for row = 0, 2 do
		for _, x in { bx - 1, bx + 7 } do
			local at = wallF * CFrame.new(x, f0, 10 + row * 4.4)
			desk(R, at * CFrame.Angles(0, math.pi, 0), 6, 2.2, 2.5) -- front panel toward the board
			for _, cx in { -1.5, 1.5 } do
				chair(R, at * CFrame.new(cx, 0, 2.0))
			end
		end
	end
end

-- South wing, the Certification Office: the testing desk, computer carrels, framed certificates.
local function certificationOffice(m: Instance, origin: CFrame)
	local f0 = FLOOR0
	local O = Build.model(m, "CertificationOffice")
	-- along the back (east) wall: three carrels with computers
	local backF = Home.faceFrame(origin, V(0, 0, WING_HD - 1), V(0, 0, -1))
	for _, x in { -6.5, 0, 6.5 } do
		local at = backF * CFrame.new(x, f0, 1.4)
		desk(O, at * CFrame.Angles(0, math.pi, 0), 5, 2.6)
		monitor(O, at * CFrame.new(0, 2.7, 0.9) * CFrame.Angles(0, math.pi, 0))
		box(O, "Divider", backF, V(x + 2.6, f0, 0), V(x + 2.75, f0 + 5, 2.8), { color = rgb(120, 130, 140) })
		chair(O, at * CFrame.new(0, 0, 2.6) * CFrame.Angles(0, math.pi, 0))
	end
	-- the testing desk by the inner wall, facing the room
	local deskAt = Home.faceFrame(origin, V(-(WING_HW - 1), 0, 0), V(1, 0, 0)) * CFrame.new(-6, f0, 3.0)
	box(O, "DeskBase", deskAt, V(-4.5, 0, -1.2), V(4.5, 3.6, 1.2), { color = rgb(48, 70, 58) })
	box(O, "DeskTop", deskAt, V(-4.8, 3.6, -1.4), V(4.8, 3.9, 1.4), WOOD)
	monitor(O, deskAt * CFrame.new(2.4, 3.9, -0.4)) -- facing the clerk
	servicePoint(O, deskAt, V(-4.5, 0, 1.4), V(4.5, 6, 4.6), "Certifications")
	-- the office sign over the door, framed certificates on the inner wall beside the passage
	local endF = Home.faceFrame(origin, V(-(WING_HW - 1), 0, 0), V(1, 0, 0))
	sign(O, endF, 0, f0 + 9.0, 9, 1.4, "CERTIFICATION OFFICE")
	local innerF = Home.faceFrame(origin, V(WING_HW - 1, 0, 0), V(-1, 0, 0)) -- x runs toward the back
	for i = 0, 5 do
		local x = 4 + (i % 3) * 3.4
		local y = f0 + 4.4 + math.floor(i / 3) * 2.8
		box(O, "CertFrame", innerF, V(x - 1.2, y - 0.9, 0), V(x + 1.2, y + 0.9, 0.12), {
			color = P.Brass,
			finish = F.Metal,
		})
		box(O, "Certificate", innerF, V(x - 1.0, y - 0.7, 0.12), V(x + 1.0, y + 0.7, 0.16), {
			color = rgb(240, 226, 192),
		})
	end
end

-- Passages between the center block and each wing: one cased opening through both walls.
local function passages(
	center: Model,
	south: Model,
	north: Model,
	originC: CFrame,
	originS: CFrame,
	originN: CFrame
)
	local cb = center:FindFirstChild("Building") :: Model
	for _, s in { 1, -1 } do -- +1: north side of the center (local +X)
		local wing = if s == 1 then north else south
		local wingOrigin = if s == 1 then originN else originS
		local wb = wing:FindFirstChild("Building") :: Model
		-- world x of the opening: 70, inside both blocks (center x 46-86, wing x 60-92)
		local cf = sideFrame(originC, CommunityCenter.Center, s)
		local cwall = cb:FindFirstChild(if s == 1 then "SideWallA" else "SideWallB") :: Model
		-- the side frame's x runs toward the front (s = 1) or the back (s = -1); local z = 70 - 66
		local lz = 70 - CENTER_X
		local o: Home.Opening = { kind = "passage", x = -s * lz, y = FLOOR0, w = 5, h = 8.6 }
		opening(cwall, cf, o, 2)
		-- the wing's inner wall faces the other way: its own side -s
		local wf = sideFrame(wingOrigin, CommunityCenter.Wing, -s)
		local wwall = wb:FindFirstChild(if -s == 1 then "SideWallA" else "SideWallB") :: Model
		local wz = 70 - WING_X
		for _, layer in layers(wwall) do
			Build.cut(
				layer,
				{ Build.hole(wf, V(s * wz - 2.5, FLOOR0, -2), V(s * wz + 2.5, FLOOR0 + 8.6, 1)) }
			)
		end
	end
end

-- The front lawn: the walk and forecourt, the flagpole, the monument sign, lamps, benches, beds
-- and trees; the side doors (the south one meets the Main Street path).
local function grounds(m: Instance, originS: CFrame, originN: CFrame, wings: { Model })
	local g = Build.model(m, "Grounds")
	-- forecourt in front of the portico steps, and the walk out to the sidewalk
	noGrass(g, "Forecourt", V(PORTICO_X - 11, 0, ZC - 13), V(PORTICO_X - 3.6, WALK_TOP, ZC + 13), PAVERS)
	noGrass(
		g,
		"ForecourtEdge",
		V(PORTICO_X - 11.4, 0, ZC - 13.4),
		V(PORTICO_X - 3.6, WALK_TOP - 0.05, ZC + 13.4),
		STONE
	)
	noGrass(g, "FrontWalk", V(SIDEWALK_X, 0, ZC - 4), V(PORTICO_X - 11, WALK_TOP, ZC + 4), CONCRETE)
	-- sloping up to the raised sidewalk (0.8); a wedge is high at its +Z end, turned here to face -X
	local rampLen = PORTICO_X - 11 - SIDEWALK_X
	Build.part(
		g,
		"WalkRamp",
		V(8, 0.8 - WALK_TOP, rampLen),
		CFrame.new(SIDEWALK_X + rampLen / 2, (0.8 + WALK_TOP) / 2, ZC) * CFrame.Angles(0, -math.pi / 2, 0),
		{ class = "WedgePart", color = CONCRETE.color, finish = CONCRETE.finish }
	)
	-- a walk along the south side, from the forecourt to the side door and the Main Street path
	local southDoorZ = SOUTH_Z + WING_HW + STOOP
	noGrass(
		g,
		"SouthWalk",
		V(PORTICO_X - 11, 0, ZC + 13),
		V(PORTICO_X - 6, WALK_TOP, southDoorZ + 4),
		CONCRETE
	)
	noGrass(
		g,
		"SouthWalk",
		V(PORTICO_X - 6, 0, southDoorZ),
		V(WING_X + 3, WALK_TOP, southDoorZ + 4),
		CONCRETE
	)
	-- flagpole on the forecourt's north end
	local pole = V(PORTICO_X - 7.3, WALK_TOP, ZC - 10)
	box(g, "FlagBase", CFrame.new(pole), V(-1.2, 0, -1.2), V(1.2, 0.8, 1.2), STONE)
	Build.part(
		g,
		"Pole",
		V(34, 0.5, 0.5),
		CFrame.new(pole + V(0, 0.8 + 17, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		{
			color = rgb(236, 236, 234),
			finish = F.Metal,
			shape = Enum.PartType.Cylinder,
		}
	)
	Build.part(g, "Truck", V(0.9, 0.9, 0.9), CFrame.new(pole + V(0, 35.2, 0)), {
		color = P.Brass,
		finish = F.Metal,
		shape = Enum.PartType.Ball,
	})
	-- the flag, 13 stripes and a blue field, flying toward the street side
	local flagTop = pole + V(0, 34.2, 0)
	local fw, fh = 9.5, 5.0
	local flagF = CFrame.new(flagTop + V(0, -fh / 2, fw / 2 + 0.25)) * CFrame.Angles(0, math.pi / 2, 0)
	local reds = {}
	for i = 0, 12, 2 do
		local y0 = fh / 2 - (i + 1) * fh / 13
		table.insert(
			reds,
			box(nil, "Stripe", flagF, V(-fw / 2, y0, -0.03), V(fw / 2, y0 + fh / 13, 0.03), {
				color = rgb(178, 34, 52),
				collide = false,
			})
		)
	end
	Build.merge(g, "FlagRed", reds)
	box(
		g,
		"FlagWhite",
		flagF,
		V(-fw / 2, -fh / 2, -0.02),
		V(fw / 2, fh / 2, 0.02),
		{ color = WHITE, collide = false }
	)
	box(g, "FlagBlue", flagF, V(fw / 2 - fw * 0.4, fh / 2 - fh * 7 / 13, -0.04), V(fw / 2, fh / 2, 0.04), {
		color = rgb(40, 50, 110),
		collide = false,
	})
	-- monument sign on the lawn by the sidewalk, facing the street
	local sf = CFrame.new(SIDEWALK_X + 4.5, 0, ZC - 22) * CFrame.Angles(0, -math.pi / 2, 0) -- +Z = -X
	local s = Build.model(g, "MonumentSign")
	sign(s, sf, 0, 1.9, 13, 3.8, "MAPLEWOOD COMMUNITY CENTER", true)
	for _, x in { -7.6, 7.6 } do
		box(
			s,
			"Pier",
			sf,
			V(x - 0.9, 0, -0.6),
			V(x + 0.9, 6.4, 0.9),
			{ color = BRICK, finish = { material = Enum.Material.Brick, variant = "GL_FoundationBrick" } }
		)
		box(s, "Cap", sf, V(x - 1.15, 6.4, -0.85), V(x + 1.15, 6.8, 1.15), STONE)
	end
	box(
		s,
		"Base",
		sf,
		V(-6.8, 0, -0.5),
		V(6.8, 1.6, 0.8),
		{ color = BRICK, finish = { material = Enum.Material.Brick, variant = "GL_FoundationBrick" } }
	)
	-- lamps at the corners of the forecourt, and two benches facing the walk
	for _, z in { -12, 12 } do
		local lamp = Scene.place(g, "StreetLamp", CFrame.new(PORTICO_X - 10.4, WALK_TOP, ZC + z), 0.85)
		local head = lamp and lamp:FindFirstChildWhichIsA("BasePart", true)
		if head then
			local light = Instance.new("PointLight")
			light.Color = rgb(255, 214, 160)
			light.Range = 18
			light.Brightness = 0.8
			light.Parent = head
		end
	end
	for _, z in { -7.5, 7.5 } do
		Scene.place(
			g,
			"Bench",
			-- facing across the forecourt toward the front walk (the bench model faces -Z)
			CFrame.lookAt(V(PORTICO_X - 9, WALK_TOP, ZC + z), V(PORTICO_X - 9, WALK_TOP, ZC))
		)
	end
	-- foundation beds along the front of each wing and either side of the portico: shrubs and
	-- perennials at the back, a row of small flowers in front. The wings' beds have no front row:
	-- a strip of bare soil runs along their front instead (a Full Grounds Gardening site, jobSites).
	local r = Random.new(23)
	local kinds = { "Boxwood", "ParkCatmint", "Boxwood", "ParkSalvia", "Boxwood", "ParkPhlox" }
	local function bed(x0: number, x1: number, z0: number, z1: number, frontRow: boolean)
		noGrass(
			g,
			"Mulch",
			V(x0, 0, z0),
			V(x1, 0.3, z1),
			{ color = rgb(92, 64, 46), finish = { material = Enum.Material.Ground } }
		)
		local n = 0
		for z = z0 + 1.2, z1 - 1.0, 2.2 do
			n += 1
			Scene.place(
				g,
				kinds[n % #kinds + 1],
				CFrame.new(x1 - 1.2, 0.3, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0),
				r:NextNumber(0.95, 1.2)
			)
			if frontRow then
				Scene.place(
					g,
					if n % 2 == 0 then "ParkAlyssum" else "ParkCatmint",
					CFrame.new(x0 + 1.0, 0.3, z + 1.1) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0),
					1.3
				)
			end
		end
	end
	for _, s2 in { -1, 1 } do
		local wz = if s2 == 1 then SOUTH_Z else NORTH_Z
		bed(WING_BED.x1, WING_X - WING_HD - 0.2, wz - WING_HW + 1, wz + WING_HW - 1, false)
		bed(
			FRONT_X - 3.4,
			FRONT_X - 0.2,
			if s2 == 1 then ZC + 14.8 else ZC - CENTER_HW,
			if s2 == 1 then ZC + CENTER_HW else ZC - 14.8,
			true
		)
	end
	-- shade trees at the lawn's corners
	-- by the building and its walk: a quarter smaller (Julie, 2026-12-26; Scene.streetTreeHeight)
	Scene.place(g, "StoreOak", CFrame.new(SIDEWALK_X + 12, 0, NORTH_Z - 4) * CFrame.Angles(0, 1.2, 0), 0.9, true)
	Scene.place(g, "StoreMaple", CFrame.new(SIDEWALK_X + 11, 0, SOUTH_Z + 8) * CFrame.Angles(0, 2.6, 0), 0.9, true)
	-- the wings' outer ends: the south one has the side door, which meets the path from Main Street;
	-- the north one (the classroom's whiteboard wall) has two windows
	for _, s2 in { -1, 1 } do -- -1: south wing's outer (south) end, +1: north wing's outer end
		local wing = if s2 == 1 then wings[2] else wings[1]
		local origin = if s2 == 1 then originN else originS
		local wb = wing:FindFirstChild("Building") :: Model
		local wallName = if s2 == 1 then "SideWallA" else "SideWallB"
		local wf = sideFrame(origin, CommunityCenter.Wing, s2)
		for _, wx in { -9, 9 } do
			opening(wb:FindFirstChild(wallName) :: Model, wf, win(wx, LOWER_Y, 3.6, 7.0, false))
		end
		if s2 == 1 then
			continue
		end
		local x = 0 -- the middle of the wing's depth: world x 76, in line with the Main Street path
		-- it swings out, onto the stoop's west side (QA's Level 15 play-through, 2026-12-31): swung in, it stood across
		-- the test room's way out, the gold trail's line in Lobby and Front Windows
		opening(
			wb:FindFirstChild(wallName) :: Model,
			wf,
			{ kind = "door", x = x, y = FLOOR0, w = 3.8, h = 8.0 },
			nil,
			-95
		)
		-- stoop and steps
		box(g, "Stoop", wf, V(x - 3.2, 0, 0), V(x + 3.2, FLOOR0, 3.4), CONCRETE)
		Pieces.stairs(g, wf * CFrame.new(x, 0, STOOP) * CFrame.Angles(0, math.pi, 0), 5, 3, FLOOR0 / 3, 1.1, {
			tread = P.Concrete,
			riser = P.Concrete,
		})
		Storefront.portico(g, wf, x, 7.4, FLOOR0 + 9.6, 3.6, COLORS)
		Scene.place(g, "Lantern", wf * CFrame.new(x + 2.8, FLOOR0 + 6.2, 0.35))
	end
	sign(g, sideFrame(originS, CommunityCenter.Wing, -1), 0, 14.4, 9, 1.6, "COMMUNITY CENTER")
end

----------------------------------------------------------------------------------------------------
-- Job sites (JobService): Mr. Collins's grounds work
----------------------------------------------------------------------------------------------------

-- Grounds Gardening: two long beds of bare soil, stone-edged, on the front lawn in front of each
-- wing (weeded, raked, then planted and watered). Grounds Mowing: the front lawn and the side lawn
-- past the north wing, as invisible areas; JobService leaves out anything on them marked NoGrass
-- (the beds, the walks, the forecourt).
-- Full Grounds Gardening: all four beds, the two out front and a strip of bare soil along the front
-- of each wing's foundation bed, stone-edged the same way. A part has one job, so over the front
-- beds it gets thin invisible parts of its own, flush with their soil.
-- Add them to the building as it is, without rebuilding the rest (the wings' beds lost their front
-- row of flowers to the soil strips on 2026-12-10: a place built before then needs a full build):
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.CommunityCenter).jobSites(workspace.CommunityCenter); kit:Destroy()
local ADDRESS = "Community Center"

local function jobSite(part: BasePart, jobType: string, n: number)
	part:SetAttribute("JobType", jobType)
	part:SetAttribute("Address", ADDRESS)
	part:SetAttribute("SitePart", n)
end

local function mowArea(parent: Instance, x0: number, z0: number, x1: number, z1: number): BasePart
	local p = box(parent, "MowArea", CFrame.new(), V(x0, -0.2, z0), V(x1, 0, z1), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	p.CanQuery = false
	p.CanTouch = false
	p:SetAttribute("AvoidNoGrass", true)
	return p
end

function CommunityCenter.jobSites(root: Instance): Model
	local old = root:FindFirstChild("JobSites")
	if old then
		old:Destroy()
	end
	local sites = Build.model(root, "JobSites")
	local soil = { color = rgb(84, 60, 42), finish = { material = Enum.Material.Ground } }
	-- clear of the small beds either side of the portico (x 42.6 on)
	local x0, x1 = 38, 42
	for i, z in { NORTH_Z, SOUTH_Z } do
		local z0, z1 = z - 13, z + 13
		local bed = Build.model(sites, "GardenBed", { NoGrass = true })
		jobSite(box(bed, "Soil", CFrame.new(), V(x0, 0, z0), V(x1, 0.6, z1), soil), "GroundsGardening", i)
		local all = box(bed, "FullGardenSite", CFrame.new(), V(x0, 0.5, z0), V(x1, 0.6, z1), {
			transparency = 1,
			collide = false,
			shadow = false,
		})
		all.CanTouch = false
		jobSite(all, "CenterGardening", i)
		box(bed, "Edging", CFrame.new(), V(x0 - 0.4, 0, z0 - 0.4), V(x0, 0.8, z1 + 0.4), STONE)
		box(bed, "Edging", CFrame.new(), V(x1, 0, z0 - 0.4), V(x1 + 0.4, 0.8, z1 + 0.4), STONE)
		box(bed, "Edging", CFrame.new(), V(x0, 0, z0 - 0.4), V(x1, 0.8, z0), STONE)
		box(bed, "Edging", CFrame.new(), V(x0, 0, z1), V(x1, 0.8, z1 + 0.4), STONE)
	end
	-- the wings' strips (their shrubs are behind, in the grounds' foundation beds)
	for i, z in { NORTH_Z, SOUTH_Z } do
		local z0, z1 = z - WING_HW + 1, z + WING_HW - 1
		local w0, w1 = WING_BED.x0, WING_BED.x1
		local bed = Build.model(sites, "WingBed", { NoGrass = true })
		jobSite(box(bed, "Soil", CFrame.new(), V(w0, 0, z0), V(w1, 0.6, z1), soil), "CenterGardening", 2 + i)
		box(bed, "Edging", CFrame.new(), V(w0 - 0.4, 0, z0 - 0.4), V(w0, 0.8, z1 + 0.4), STONE)
		box(bed, "Edging", CFrame.new(), V(w0, 0, z0 - 0.4), V(w1, 0.8, z0), STONE)
		box(bed, "Edging", CFrame.new(), V(w0, 0, z1), V(w1, 0.8, z1 + 0.4), STONE)
	end
	-- the front lawn first: the pin goes there (on the forecourt)
	jobSite(
		mowArea(sites, SIDEWALK_X + 1, NORTH_Z - WING_HW, FRONT_X + 10, SOUTH_Z + WING_HW + 6),
		"GroundsMowing",
		1
	)
	jobSite(
		mowArea(sites, SIDEWALK_X + 1, NORTH_Z - WING_HW - 26, WING_X + WING_HD + 2, NORTH_Z - WING_HW),
		"GroundsMowing",
		2
	)
	return sites
end

function CommunityCenter.build(): Model
	local old = Workspace:FindFirstChild("CommunityCenter")
	if old then
		old:Destroy()
	end
	local root = Build.model(Workspace, "CommunityCenter", { PlaceId = "CommunityCenter" })
	local originC = CFrame.new(CENTER_X, 0, ZC) * TURN
	local originS = CFrame.new(WING_X, 0, SOUTH_Z) * TURN
	local originN = CFrame.new(WING_X, 0, NORTH_Z) * TURN
	local center = block(root, "CenterBlock", originC, CommunityCenter.Center, 23.6)
	task.wait()
	local south = block(root, "SouthWing", originS, CommunityCenter.Wing, 11.8)
	task.wait()
	local north = block(root, "NorthWing", originN, CommunityCenter.Wing, 11.8)
	task.wait()
	-- the center block's sides: windows where they show in front of the wings, both floors
	local cb = center:FindFirstChild("Building") :: Model
	for _, s in { 1, -1 } do
		local f = sideFrame(originC, CommunityCenter.Center, s)
		local wall = cb:FindFirstChild(if s == 1 then "SideWallA" else "SideWallB") :: Model
		local x = s * 13 -- 7 studs behind the front, in front of the wing (x 46-60)
		opening(wall, f, win(x, LOWER_Y, 4.0, 8.0, false))
		opening(wall, f, win(x, UPPER_Y, 4.0, 6.4, false))
	end
	passages(center, south, north, originC, originS, originN)
	toBrick(center)
	portico(root)
	local ridge = 25 + CENTER_HW * math.tan(math.rad(32))
	cupola(root, ridge)
	lobby(center, originC)
	trainingRoom(north, originN)
	certificationOffice(south, originS)
	grounds(root, originS, originN, { south, north })
	CommunityCenter.jobSites(root)
	return root
end

return CommunityCenter
