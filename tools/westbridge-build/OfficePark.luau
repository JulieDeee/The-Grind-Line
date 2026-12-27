--!nocheck
-- (World Development, 2026-12-24) Site 23, the Business District's two offices: the home of Julie's
-- office cleaning gig (sweep both floors, the lot's litter, windows, pressure-wash the lot, leaves).
-- Julie approved them on 2026-12-24 ("i approve the office buildings") from sheets 36, 37 and 41
-- (tools/westbridge-plan/office-park.luau, the floor plans as agreed with Interior Design). Grind Line
-- Test ONLY; see README.md to run, in this order:
--   OfficePark.build("Site")    -- the greybox block set aside; the lot, walks, lawns, green, drives,
--                                  the Loop's new sidewalk, Market Street's kerb cut, 17 trees, 6 lamps
--   OfficePark.build("OfficeA") -- the west office: its shell, floors, inside walls, stair, lights, roof
--   OfficePark.build("FurnitureA") -- office A furnished to Interior Design's plan (below)
--   OfficePark.build("OfficeB") -- the east office, its mirror image (a turn of its own, after A's
--                                  pictures), then FurnitureB
--   OfficePark.report()         -- parts, lights (none may cast shadows), windows, the stairs measured
--
-- Two offices 70 x 50, two storeys, 26 high to the coping, mirror images either side of a 15-wide
-- walk. Limestone piers every 5 with the glass between them (two panes a bay, a mullion between), a
-- precast spandrel band over the ground storey, a frieze and coping; 93 windows a building (7 frosted,
-- behind the cleaning store and the restrooms), named Glass so the window jobs find them; the entrance
-- on the lot side under a canopy with the office's name on its fascia (the accent pier beside it),
-- a side door onto the walk between the offices. Inside, every floor hard for sweeping: ground, the
-- open office (polished concrete), the lobby and corridor (stone tiles), two restrooms and the break
-- room (tiles), the cleaning store under the stair (sealed concrete); upper, four offices and the
-- meeting room (wood-look vinyl), the corridor and hall (stone tiles), the copy and supply room
-- (sealed concrete). A half-landing stair built with Stairs.luau (flights 7.4 wide, 11 risers of
-- 0.56 by 1.16 each). 16 lights a building, none casting shadows: one in every room with a door.
-- The furniture is Interior Design's plan (docs/world/OFFICE_PARK_FURNISHING.md, 9e664ef; sheet 42),
-- built here as its own section, FurnitureA or FurnitureB: library pieces from GrindLineAssets, the
-- Urban Living pieces as map pieces from the home catalog's cached meshes (ServerStorage
-- PropMeshCache; Props.luau unchanged), the rest built from parts; and the floor finishes as the
-- plan writes them (section 2). Gameplay places the task spots and its two carts.
--
-- Three things differ from the sheets, on purpose (World Development, 2026-12-24):
-- 1. The whole site stands 5 further north (NORTH below). The sheets took Commerce Way's north
--    sidewalk from the greybox (z -786 to -781), but CommercePark.luau built Commerce Way 32 wide, so
--    the sidewalk is z -791 to -786. Moved, the front lawn keeps its 8 and its 4 trees; the green, held
--    by Market Street's sidewalk, keeps 67 of its depth (72 drawn).
-- 2. The floors stand at 0.8 and 13.2 (the sheets' 0.6 and 13, plus 0.2): level with every Westbridge
--    sidewalk, so nothing steps between the streets, the walks round the offices and both doors.
-- 3. The stair climbs in 22 risers of 0.564, 11 a flight (the sheets: 20 of 0.62): Stairs.flight
--    allows a rise of 0.6 at most. The plan is the sheets': the lower flight from v 30.8 to the
--    landing at v 42.4, the upper flight back from it to the corridor at v 30.8; the landing at 7.0.
-- Every window is two panes (sheet 37), each a part named Glass: 186 panes a building, 14 frosted.
-- Market Street's south sidewalk is cut by ResidentialStreets.linden too; after Linden Court is
-- rebuilt, run Site again (it starts again from the sidewalk it finds).
--
-- Set aside to ServerStorage.GreyboxReplaced/OfficePark, never deleted: the greybox's site 23 block.
-- Market Street's south sidewalk (the greybox's) is cut at the drive: the west piece keeps the
-- greybox part, the east one is a clone tagged OfficeParkCut, and the first size is kept in
-- OfficeParkSize and OfficeParkPosition attributes, so a rerun starts again from it.
-- Coordinates in studs; north is -Z; Commerce Way is south of the offices, the lot north of them.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Stairs = require(script.Parent.Stairs)
local K = require(script.Parent.CPKit)
local H = require(script.Parent.Hospitality)
local TP = require(script.Parent.TradeProducts)

local OP = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local F = Build.Finish

----------------------------------------------------------------------------------------------------
-- The plan's numbers (sheets 36 and 41; z moved NORTH)
----------------------------------------------------------------------------------------------------
local NORTH = 5
local function N(z) return z - NORTH end -- a z on the sheets to the place

local LOT_Y, WALK_Y = 0.2, 0.8 -- the lot's asphalt (as the roads), the walks (as the sidewalks)
local LAWN_Y = 0.3 -- lawn parts, as Lakeside's
local FLOOR1, FLOOR2 = 0.8, 13.2 -- the floors' tops
local SKIN = 0.02 -- the floor finishes over the slabs
local CEIL1, CEIL2 = 12.6, 24.4 -- the slabs' undersides: the ceilings
local ROOF_Y = 25.0 -- the roof deck's top
local COPING = 26 -- the parapet's coping, 25.6 to 26
local GLASS1, GLASS2 = { 1, 10 }, { 15, 23 } -- the two storeys of glass
local DOOR_H = 8.2 -- the doors' heads above their floor
local DOOR_TOP = FLOOR1 + DOOR_H
local RISERS = 11 -- a flight
local RISE, GOING = (FLOOR2 - FLOOR1) / (2 * RISERS), 1.16
local LANDING = FLOOR1 + RISERS * RISE

local W, D, BAY = 70, 50, 5
local ZFRONT, ZBACK = N(-800), N(-850) -- the Commerce Way face (south) and the lot face (north)
-- `title` is the office's name on its signs, the entrance canopy's fascia and the lobby's board: the
-- one place to change it (Julie, 2026-12-25: "we should definitely name them"; office A is Lakewalk
-- Realty; "just over the entrance is ok": no lettering on the street side). Office B is Fernway
-- Property Care, a company that looks after homes and apartment grounds (Julie, 2026-12-26: "yes i
-- like this idea", and its touches "Yes, add them"; OFFICE B stood in before). `name` stays the
-- letter: the sections, their Office attribute and the accent colours are keyed by it.
local OFFICES = {
	A = { name = "A", title = "LAKEWALK REALTY", x0 = 410, x1 = 480, side = -1 }, -- u runs west from x 480
	B = { name = "B", title = "FERNWAY PROPERTY CARE", x0 = 495, x1 = 565, side = 1 }, -- u runs east from x 495
}
local GAP = { 480, 495 }

-- the streets as built
local COMMERCE_WALK = { -791, -786 } -- Commerce Way's north sidewalk (CommercePark.luau)
local MARKET_WALK = { -1029, -1024 } -- Market Street's south sidewalk (the greybox's)
local LOOP_X = 572 -- the Loop's west edge (CommercePark.luau's LOOP_E)
local LOOP_WALK = { 566, 572 } -- new: the Loop's sidewalk on its west side, as ask A's strip

-- walks round every face (the standing for a pole, a ladder or a lift, 6 wide or more)
local FRONT_WALK = { N(-800), N(-794) }
local LAWN = { N(-794), COMMERCE_WALK[1] } -- the front lawn, to Commerce Way's sidewalk
local BACK_WALK = { N(-858), N(-850) }
local WEST_WALK = { 404, 410 }
local LAWN_PATH = { 485.5, 489.5 }

-- the lot: 48 spaces in four rows of 9 x 15 stalls, two 13-wide aisles, a planted island
local LOT = { x0 = 410, x1 = 566, z0 = N(-952), z1 = N(-858) }
local DRIVE_W = { 410, 423 } -- in and out from Market Street, through the green
local ROWS = { { N(-873), N(-858) }, { N(-901), N(-886) }, { N(-924), N(-909) }, { N(-952), N(-937) } }
local AISLES = { { N(-886), N(-873) }, { N(-937), N(-924) } } -- the second runs on to the Loop
local ISLAND = { N(-909), N(-901) }
local STALL0, STALLW, STALLS = 423, 9, 13
local WALKWAY = 8 -- the 8th stall's width in every row is the marked walkway (x 486 to 495)
local ROW_END = { 540, 553 }
local ACCESSIBLE = { 7, 9 } -- row A, either side of the walkway
local GREEN = { x0 = 404, x1 = 566, z0 = MARKET_WALK[2], z1 = LOT.z0 }
local GREEN_WALK = { 486, 495 }
local TREES = {
	front = { { 418, N(-790) }, { 460, N(-790) }, { 515, N(-790) }, { 558, N(-790) } },
	island = { { 436, N(-905) }, { 458, N(-905) }, { 478, N(-905) }, { 503, N(-905) }, { 525, N(-905) } },
	rowEnds = { { 546.5, N(-865.5) }, { 546.5, N(-893.5) }, { 546.5, N(-916.5) }, { 546.5, N(-944.5) } },
	green = { { 440, -982 }, { 470, -1004 }, { 520, -990 }, { 550, -1008 } }, -- held by Market Street
}
local LAMPS = { { 427, N(-905) }, { 447, N(-905) }, { 514, N(-905) }, { 549, N(-905) }, { 455, N(-856) }, { 520, N(-856) } }

-- Inside, in each office's own terms (sheet 41): u along it from the walk between the offices (u 0)
-- to its far end (u 70), v from the Commerce Way face (v 0) to the lot face (v 50). The walls are 0.6
-- outside and 0.4 inside (0.2 between the restrooms).
local STAIR = { u0 = 15.4, u1 = 30.6, mid = { 22.8, 23.2 }, foot = 30.8, back = 49.4 }
STAIR.top = STAIR.foot + (RISERS - 1) * GOING -- the lower flight's top riser: the landing from here (42.4)
STAIR.upFoot = STAIR.top -- the upper flight's first riser, on the landing's edge
STAIR.head = STAIR.upFoot - (RISERS - 1) * GOING -- its top riser: the corridor from here (30.8)

----------------------------------------------------------------------------------------------------
-- Looks
----------------------------------------------------------------------------------------------------
local STONE = { color = rgb(221, 213, 196), finish = { material = Enum.Material.Limestone } }
local PRECAST = { color = rgb(207, 198, 179), finish = { material = Enum.Material.Limestone } } -- the spandrel band
local COPE = { color = rgb(185, 176, 158), finish = { material = Enum.Material.Limestone } }
local BASE = { color = rgb(118, 116, 110), finish = { material = Enum.Material.Slate } }
local FRAME = { color = rgb(58, 61, 66), finish = F.Metal } -- dark anodised aluminium
-- the same for posts, mullions, the meeting stile and rails: walk-through (the glass beside them
-- is the barrier), as the camera's occlusion pops in on any thin solid part passing between it
-- and the head (found on the stair in the Play of 2026-12-25)
local THIN = { color = FRAME.color, finish = FRAME.finish, collide = false }
local GLASS = { color = rgb(143, 179, 204), finish = F.Glass, transparency = 0.55, reflectance = 0.1 }
-- frosted: opal, as the Glass material shows the scene behind it clearly at any transparency
local FROSTED = { color = rgb(222, 230, 234), finish = { material = Enum.Material.SmoothPlastic }, transparency = 0.12, reflectance = 0.08 }
local LEAF = { color = rgb(143, 179, 204), finish = F.Glass, transparency = 0.6, reflectance = 0.1, collide = false }
local CANOPY = { color = rgb(46, 49, 53), finish = F.Metal }
local SOFFIT = { color = rgb(238, 236, 230), shadow = false }
local ACCENT = {
	A = { color = rgb(63, 111, 143), finish = F.Metal },
	B = { color = rgb(143, 106, 63), finish = F.Metal },
}
local MEMBRANE = { color = rgb(141, 143, 147), finish = { material = Enum.Material.Rubber }, shadow = false }
local PLANT = { color = rgb(154, 156, 160), finish = F.Metal }
local PLASTER = { color = rgb(242, 238, 230), finish = F.Plaster }
local CEILING = { color = rgb(246, 244, 238), finish = F.Plaster }
local PART_GLASS = { color = rgb(169, 200, 219), finish = F.Glass, transparency = 0.7 }
local DOOR_LEAF = { color = rgb(214, 204, 186), finish = F.Wood, collide = false } -- open, against the wall
local HANDLE = { color = rgb(170, 174, 178), finish = F.Metal, collide = false, shadow = false }
local LIGHT_PANEL = { color = rgb(255, 246, 228), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }
-- the floors (all hard), as Interior Design's plan writes them (section 2)
local FLOORS = {
	concrete = { color = rgb(200, 198, 192), finish = { material = Enum.Material.Concrete }, reflectance = 0.05 }, -- polished, Sawyer's
	stoneTile = { color = rgb(230, 225, 216), finish = { material = Enum.Material.Marble } }, -- Premier Automotive's hall
	tile = { color = rgb(196, 194, 188), finish = { material = Enum.Material.CeramicTiles } },
	sealed = { color = rgb(168, 168, 164), finish = { material = Enum.Material.Concrete } },
	vinyl = { color = rgb(196, 160, 116), finish = F.Hardwood }, -- wood-look, the Academy's oak
	slab = { color = rgb(168, 168, 164), finish = { material = Enum.Material.Concrete } },
}
-- the stair: oak, the rest Stairs' own; its handrails, brackets and newel walk-through, as THIN
local SL = {
	tread = { color = rgb(200, 164, 116), finish = F.Wood },
	rail = { color = Stairs.Look.rail.color, finish = Stairs.Look.rail.finish, collide = false },
	post = { color = Stairs.Look.post.color, finish = Stairs.Look.post.finish, collide = false },
}
local KERB = { color = rgb(186, 188, 190), finish = { material = Enum.Material.Concrete } }
local PAVERS = L.pavers
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local PAINT = L.paint
local SANS = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
local WHITE_TEXT = rgb(252, 250, 244)

----------------------------------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------------------------------
local LIGHTS = 0

local function R(parent, name, x0, z0, x1, z1, y0, y1, look)
	return WB.rect(parent, name, math.min(x0, x1), math.min(z0, z1), math.max(x0, x1), math.max(z0, z1), y0, y1, look)
end

-- an office's terms to the place
local function X(o, u) return if o.side < 0 then o.x1 - u else o.x0 + u end
local function Z(v) return ZFRONT - v end
local function RU(parent, name, o, u0, v0, u1, v1, y0, y1, look)
	return R(parent, name, X(o, u0), Z(v0), X(o, u1), Z(v1), y0, y1, look)
end
local function xs(o, u0, u1)
	local a, b = X(o, u0), X(o, u1)
	return math.min(a, b), math.max(a, b)
end

-- The four outer faces: a along the face (0 to len), d out from its outer plane (negative is in).
local FACES = {
	front = { len = W, box = function(a0, a1, d0, d1) return a0, -d1, a1, -d0 end },
	back = { len = W, box = function(a0, a1, d0, d1) return a0, D + d0, a1, D + d1 end },
	walk = { len = D, box = function(a0, a1, d0, d1) return -d1, a0, -d0, a1 end },
	["end"] = { len = D, box = function(a0, a1, d0, d1) return W + d0, a0, W + d1, a1 end },
}
local FACE_ORDER = { "front", "back", "walk", "end" }
local function onFace(parent, name, o, face, a0, a1, y0, y1, d0, d1, look)
	local u0, v0, u1, v1 = FACES[face].box(a0, a1, d0, d1)
	return RU(parent, name, o, u0, v0, u1, v1, y0, y1, look)
end
-- the part face that looks out of an office face
local function outNormal(o, face)
	if face == "front" then return Enum.NormalId.Back end
	if face == "back" then return Enum.NormalId.Front end
	return if (face == "walk") == (o.side < 0) then Enum.NormalId.Right else Enum.NormalId.Left
end

-- Lettering on a board with a margin all round: WB.signText's label fills its face (TextScaled), so
-- it is drawn smaller, mx of the width and my of the height clear at each side (2026-12-25: the name
-- board's and the meeting room screen's letters touched their edges in office A's pictures).
local FASCIA_MARGIN = { 0.04, 0.16 } -- the entrance canopy's name: of its width, of its height
local function boardText(part, face, text, color, pps, mx, my)
	local gui = WB.signText(part, face, text, SANS, color, pps)
	local label = gui:FindFirstChildOfClass("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(1 - 2 * mx, 1 - 2 * my)
	return gui
end

-- Every bay of an office (sheet 41): glass, frosted or a door.
local function bayKind(face, mid, storey)
	if storey == 1 then
		if face == "back" and mid > 5 and mid < 15 then return "door" end -- the entrance, two bays
		if face == "back" and mid > 15 and mid < 50 then return "frosted" end -- the store and the restrooms
		if face == "walk" and mid > 40 and mid < 45 then return "door" end -- the side door
	end
	return "glass"
end
local ENTRANCE = { 5.5, 14.5, door = { 7, 13 } } -- the back face, u
local SIDE_DOOR = { 40.5, 44.5 } -- the walk face, v

-- the pieces of a0..a1 between the gaps { { g0, g1 } }
local function spans(a0, a1, gaps)
	local out, a = {}, a0
	local sorted = table.clone(gaps or {})
	table.sort(sorted, function(p, q) return p[1] < q[1] end)
	for _, g in sorted do
		if g[1] > a then table.insert(out, { a, g[1] }) end
		a = math.max(a, g[2])
	end
	if a1 > a then table.insert(out, { a, a1 }) end
	return out
end

-- a ramp from (x0, z0) to (x1, z1), y0 at its foot to y1 at its head, rising towards `up` (a unit
-- vector along X or Z)
local function ramp(parent, name, x0, z0, x1, z1, y0, y1, up, look)
	local c = V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	local along = if math.abs(up.X) > 0.5 then x1 - x0 else z1 - z0
	local across = if math.abs(up.X) > 0.5 then z1 - z0 else x1 - x0
	local p = table.clone(look)
	p.class = "WedgePart"
	-- the ramp's bed down to the ground, so no gap shows under its foot
	if y0 > 0.01 then R(parent, name .. "Bed", x0, z0, x1, z1, 0, y0, look) end
	-- a WedgePart is full height at its back (+Z): face its front away from the head
	return Build.part(parent, name, V(math.abs(across), y1 - y0, math.abs(along)), CFrame.lookAt(c, c - up), p)
end

local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- A ceiling light: a panel under the ceiling at (u, v) with its light, no shadows.
local function ceilingLight(parent, o, u, v, ceiling)
	local p = RU(parent, "LightPanel", o, u - 1.2, v - 1.2, u + 1.2, v + 1.2, ceiling - 0.08, ceiling, LIGHT_PANEL)
	K.light(p, nil, 0.8, 22, rgb(255, 238, 214))
	LIGHTS += 1
	return p
end

-- A wall in an office's terms: along u at v0..v1 (runsU) or along v at u0..u1, a0..a1 along it, with
-- openings { a0, a1, y0, y1 } (K.wall cuts it round them).
local function wallU(parent, name, o, v0, v1, a0, a1, y0, y1, holes, look)
	local m = WB.model(parent, name)
	local h = {}
	for _, hole in holes or {} do
		local p, q = X(o, hole[1]), X(o, hole[2])
		table.insert(h, { math.min(p, q), math.max(p, q), hole[3], hole[4] })
	end
	local x0, x1 = xs(o, a0, a1)
	K.wall(m, name, true, x0, x1, math.min(Z(v0), Z(v1)), math.max(Z(v0), Z(v1)), y0, y1, h, look)
	return m
end
local function wallV(parent, name, o, u0, u1, a0, a1, y0, y1, holes, look)
	local m = WB.model(parent, name)
	local h = {}
	for _, hole in holes or {} do
		local p, q = Z(hole[1]), Z(hole[2])
		table.insert(h, { math.min(p, q), math.max(p, q), hole[3], hole[4] })
	end
	local x0, x1 = xs(o, u0, u1)
	K.wall(m, name, false, math.min(Z(a0), Z(a1)), math.max(Z(a0), Z(a1)), x0, x1, y0, y1, h, look)
	return m
end

-- An open door in a wall's opening: its head trim, and the leaf at its hinge, square to the wall,
-- swung into the room (never colliding), with a handle. The wall runs along u (alongU) or v; the
-- opening is a0..a1 along it, the wall's faces t0..t1 across; the leaf goes towards `into` (+1: the
-- larger u or v) from the hinge at `hinge` (a0 or a1).
local function openDoor(parent, o, alongU, a0, a1, t0, t1, y0, hinge, into)
	local m = WB.model(parent, "Door")
	local head = y0 + DOOR_H
	local function box(name, p0, p1, q0, q1, ya, yb, look) -- p along the wall, q across it
		if alongU then return RU(m, name, o, p0, q0, p1, q1, ya, yb, look) end
		return RU(m, name, o, q0, p0, q1, p1, ya, yb, look)
	end
	box("DoorHead", a0, a1, t0 - 0.05, t1 + 0.05, head - 0.15, head, FRAME)
	box("DoorFrame", a0, a0 + 0.1, t0 - 0.05, t1 + 0.05, y0, head, FRAME)
	box("DoorFrame", a1 - 0.1, a1, t0 - 0.05, t1 + 0.05, y0, head, FRAME)
	local width = a1 - a0 - 0.2
	local face = if into > 0 then t1 else t0
	local h0 = if hinge == a0 then a0 + 0.1 else a1 - 0.25
	box("DoorLeaf", h0, h0 + 0.15, math.min(face, face + into * width), math.max(face, face + into * width), y0 + 0.05, head - 0.2, DOOR_LEAF)
	local q = face + into * (width - 0.35)
	box("Handle", h0 - 0.08, h0 + 0.23, math.min(q, q + 0.12), math.max(q, q + 0.12), y0 + 3.2, y0 + 3.36, HANDLE)
	return m
end

local function greybox(path)
	local node = workspace:FindFirstChild("WestbridgeGreybox")
	for part in string.gmatch(path, "[^/]+") do node = node and node:FindFirstChild(part) end
	return node
end
local function business()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	return wb:FindFirstChild("Business") or Build.model(wb, "Business", { Area = "Westbridge Business District" })
end
local function park()
	local b = business()
	return b:FindFirstChild("OfficePark") or Build.model(b, "OfficePark", { Site = 23, SiteName = "Office buildings" })
end
local function section(name, attrs)
	local root = park()
	local old = root:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(root, name, attrs)
end

----------------------------------------------------------------------------------------------------
-- The site
----------------------------------------------------------------------------------------------------
-- Market Street's south sidewalk (the greybox's), cut at the drive: the west piece keeps the part,
-- the east piece is a clone tagged OfficeParkCut; a rerun starts again from the first size.
local MARKET_RAMP = 3
local function cutMarket()
	local market = greybox("Roads/Market Street")
	assert(market, "OfficePark: the greybox's Market Street not found")
	for _, d in market:GetChildren() do
		if d:GetAttribute("OfficeParkCut") then d:Destroy() end
	end
	local zc = (MARKET_WALK[1] + MARKET_WALK[2]) / 2
	local walk
	for _, p in market:GetChildren() do
		if p.Name == "Sidewalk" and p:IsA("BasePart") then
			local s = p:GetAttribute("OfficeParkSize") or p.Size
			local c = p:GetAttribute("OfficeParkPosition") or p.Position
			if math.abs(c.Z - zc) < 0.2 and c.X - s.X / 2 < DRIVE_W[1] and c.X + s.X / 2 > DRIVE_W[2] then walk = p end
		end
	end
	assert(walk, "OfficePark: Market Street's south sidewalk at x 410 to 423 not found")
	local s = walk:GetAttribute("OfficeParkSize") or walk.Size
	local c = walk:GetAttribute("OfficeParkPosition") or walk.Position
	walk:SetAttribute("OfficeParkSize", s)
	walk:SetAttribute("OfficeParkPosition", c)
	local a0, a1 = c.X - s.X / 2, c.X + s.X / 2
	-- the drive and a kerb ramp's width either side of it
	for k, span in { { a0, DRIVE_W[1] - MARKET_RAMP }, { DRIVE_W[2] + MARKET_RAMP, a1 } } do
		local p = walk
		if k > 1 then
			p = walk:Clone()
			for name in p:GetAttributes() do p:SetAttribute(name, nil) end
			p:SetAttribute("OfficeParkCut", true)
			p.Parent = market
		end
		p.Size = V(span[2] - span[1], s.Y, s.Z)
		p.Position = V((span[1] + span[2]) / 2, c.Y, c.Z)
	end
	return c.Y + s.Y / 2
end

-- The white wheelchair symbol in an accessible stall, centred at (x, z), its top towards `up`
-- (CommercePark.luau's, at the lot's height).
local function wheelchairSymbol(parent, x, z, up)
	local m = WB.model(parent, "WheelchairSymbol")
	local s, Y = 1.2, LOT_Y
	local right = V(-up.Z, 0, up.X)
	local function at(u, v) return V(x, 0, z) + up * (u * s) + right * (v * s) end
	WB.disc(m, "Wheel", at(-0.9, -0.1), 1.75 * s, Y, Y + 0.04, PAINT)
	WB.disc(m, "WheelHole", at(-0.9, -0.1), 1.3 * s, Y, Y + 0.06, BLUE)
	WB.disc(m, "Head", at(2.6, -0.5), 0.5 * s, Y, Y + 0.08, PAINT)
	WB.strip(m, "Back", at(1.8, -0.75), at(-0.5, -0.45), 0.55 * s, Y, Y + 0.08, PAINT)
	WB.strip(m, "Seat", at(-0.5, -0.7), at(-0.5, 1.2), 0.55 * s, Y, Y + 0.08, PAINT)
	WB.strip(m, "Leg", at(-0.5, 1.0), at(-2.2, 1.7), 0.5 * s, Y, Y + 0.08, PAINT)
	WB.strip(m, "Arm", at(1.1, -0.6), at(1.1, 0.8), 0.45 * s, Y, Y + 0.08, PAINT)
	return m
end

local function accessibleSign(parent, x, z)
	WB.rect(parent, "SignPost", x - 0.12, z - 0.12, x + 0.12, z + 0.12, WALK_Y, 5.9, L.metal)
	local b = WB.rect(parent, "AccessibleSign", x - 0.9, z - 0.15, x + 0.9, z + 0.15, 4.0, 6.0, { color = rgb(40, 92, 168) })
	for _, f in { Enum.NormalId.Front, Enum.NormalId.Back } do
		WB.signText(b, f, "ACCESSIBLE\nPARKING", SANS, WHITE_TEXT, 40)
	end
end

-- a raised planted island: a concrete kerb, the lawn set in it
local function island(parent, x0, z0, x1, z1)
	local m = WB.model(parent, "Island")
	WB.rect(m, "Kerb", x0, z0, x1, z1, 0, 0.6, KERB)
	WB.rect(m, "Lawn", x0 + 0.5, z0 + 0.5, x1 - 0.5, z1 - 0.5, 0.6, 0.62, L.lawn)
	return m
end

local function site()
	local m = section("Site")
	-- the greybox block: set aside, never deleted
	WB.setAside(greybox("Sites/23 Office buildings"), "OfficePark")
	local marketTop = cutMarket()

	-- the walks round the offices, level with the sidewalks (and the ground floors)
	local wk = WB.model(m, "Walks")
	local walks = {
		{ "FrontWalk", WEST_WALK[1], FRONT_WALK[1], LOOP_WALK[1], FRONT_WALK[2] },
		{ "BackWalk", WEST_WALK[1], BACK_WALK[1], LOOP_WALK[1], BACK_WALK[2] },
		{ "WestWalk", WEST_WALK[1], ZBACK, WEST_WALK[2], ZFRONT },
		{ "WalkBetween", GAP[1], ZBACK, GAP[2], ZFRONT },
		{ "EastWalk", OFFICES.B.x1, ZBACK, LOOP_WALK[1], ZFRONT },
		{ "LawnPath", LAWN_PATH[1], LAWN[1], LAWN_PATH[2], LAWN[2] },
	}
	for _, w in walks do
		WB.rect(wk, w[1], w[2], w[3], w[4], w[5], 0, WALK_Y, PAVERS)
		WB.noGrass(wk, w[2], w[3], w[4], w[5])
	end
	-- the Loop's new sidewalk, from Market Street's to Commerce Way's, broken at the drive from the
	-- lot's second aisle, with a kerb ramp down to the drive either side
	local a2 = AISLES[2]
	WB.rect(wk, "LoopSidewalk", LOOP_WALK[1], MARKET_WALK[2], LOOP_WALK[2], a2[1] - 3, 0, WALK_Y, L.walk)
	WB.rect(wk, "LoopSidewalk", LOOP_WALK[1], a2[2] + 3, LOOP_WALK[2], COMMERCE_WALK[1], 0, WALK_Y, L.walk)
	ramp(wk, "KerbRamp", LOOP_WALK[1], a2[1] - 3, LOOP_WALK[2], a2[1], LOT_Y, WALK_Y, V(0, 0, -1), L.walk)
	ramp(wk, "KerbRamp", LOOP_WALK[1], a2[2], LOOP_WALK[2], a2[2] + 3, LOT_Y, WALK_Y, V(0, 0, 1), L.walk)
	WB.noGrass(wk, LOOP_WALK[1], MARKET_WALK[2], LOOP_WALK[2], COMMERCE_WALK[1])
	-- the green's walk, from Market Street's sidewalk to the lot's walkway, a ramp down into the lot
	WB.rect(wk, "GreenWalk", GREEN_WALK[1], GREEN.z0, GREEN_WALK[2], GREEN.z1 - 4, 0, WALK_Y, PAVERS)
	ramp(wk, "KerbRamp", GREEN_WALK[1], GREEN.z1 - 4, GREEN_WALK[2], GREEN.z1, LOT_Y, WALK_Y, V(0, 0, -1), PAVERS)
	WB.noGrass(wk, GREEN_WALK[1], GREEN.z0, GREEN_WALK[2], GREEN.z1)

	-- the lawns: the front lawn (its path through it), the green (its walk and the drive through it),
	-- the west strip beside the lot
	local lw = WB.model(m, "Lawns")
	for _, p in spans(WEST_WALK[1], LOOP_WALK[1], { LAWN_PATH }) do
		WB.rect(lw, "FrontLawn", p[1], LAWN[1], p[2], LAWN[2], 0, LAWN_Y, L.lawn)
	end
	for _, p in spans(GREEN.x0, GREEN.x1, { DRIVE_W, GREEN_WALK }) do
		WB.rect(lw, "Green", p[1], GREEN.z0, p[2], GREEN.z1 - 1, 0, LAWN_Y, L.lawn)
	end
	WB.rect(lw, "Lawn", WEST_WALK[1], LOT.z0, LOT.x0 - 0.5, BACK_WALK[1], 0, LAWN_Y, L.lawn)

	-- the lot: asphalt to the walks' kerbs, the drives, kerbs on its open sides
	local lot = WB.model(m, "Lot")
	WB.rect(lot, "Asphalt", LOT.x0, LOT.z0, LOT.x1, LOT.z1, 0, LOT_Y, L.asphalt)
	WB.rect(lot, "Asphalt", DRIVE_W[1], MARKET_WALK[1], DRIVE_W[2], LOT.z0, 0, LOT_Y, L.asphalt) -- to Market Street
	WB.rect(lot, "Asphalt", LOT.x1, a2[1], LOOP_X, a2[2], 0, LOT_Y, L.asphalt) -- to the Loop
	WB.noGrass(lot, LOT.x0, LOT.z0, LOT.x1, LOT.z1)
	WB.noGrass(lot, DRIVE_W[1], MARKET_WALK[1], DRIVE_W[2], LOT.z0)
	for _, p in spans(DRIVE_W[2], LOT.x1, { GREEN_WALK }) do
		WB.rect(lot, "Kerb", p[1], GREEN.z1 - 1, p[2], GREEN.z1, 0, 0.6, KERB)
	end
	WB.rect(lot, "Kerb", LOT.x0 - 0.5, LOT.z0, LOT.x0, BACK_WALK[1], 0, 0.6, KERB)
	WB.rect(lot, "Kerb", DRIVE_W[1] - 0.5, GREEN.z0, DRIVE_W[1], LOT.z0, 0, 0.6, KERB)
	WB.rect(lot, "Kerb", DRIVE_W[2], GREEN.z0, DRIVE_W[2] + 0.5, GREEN.z1 - 1, 0, 0.6, KERB)
	-- Market Street's kerb cut: the sidewalk cut back a ramp's width either side of the drive, the
	-- ramps down to it in those gaps
	ramp(lot, "KerbRamp", DRIVE_W[1] - MARKET_RAMP, MARKET_WALK[1], DRIVE_W[1], MARKET_WALK[2], LOT_Y, marketTop, V(-1, 0, 0), L.walk)
	ramp(lot, "KerbRamp", DRIVE_W[2], MARKET_WALK[1], DRIVE_W[2] + MARKET_RAMP, MARKET_WALK[2], LOT_Y, marketTop, V(1, 0, 0), L.walk)
	WB.noGrass(lot, DRIVE_W[1] - MARKET_RAMP, MARKET_WALK[1], DRIVE_W[2] + MARKET_RAMP, MARKET_WALK[2])

	-- the paint: stall lines, the marked walkway across every row and aisle, the accessible stalls,
	-- stop lines on the way out
	local pt = WB.model(m, "Paint")
	local function paint(name, x0, z0, x1, z1, look) return WB.rect(pt, name, x0, z0, x1, z1, LOT_Y, LOT_Y + 0.03, look or PAINT) end
	local wx0 = STALL0 + (WALKWAY - 1) * STALLW
	local wx1 = wx0 + STALLW
	for r, row in ROWS do
		for k = 0, STALLS do
			local x = STALL0 + k * STALLW
			paint("StallLine", x - 0.15, row[1], x + 0.15, row[2])
		end
		for zz = row[1] + 1, row[2] - 2.4, 3 do paint("Walkway", wx0 + 1, zz, wx1 - 1, zz + 1.4) end
		if r == 1 then
			for _, i in ACCESSIBLE do
				local x0 = STALL0 + (i - 1) * STALLW
				WB.rect(pt, "AccessibleStall", x0 + 0.15, row[1] + 0.15, x0 + STALLW - 0.15, row[2], LOT_Y, LOT_Y + 0.02, BLUE)
				wheelchairSymbol(pt, x0 + STALLW / 2, (row[1] + row[2]) / 2, V(0, 0, 1))
				accessibleSign(pt, x0 + STALLW / 2, BACK_WALK[1] + 0.6)
			end
		end
	end
	for _, a in AISLES do
		for xx = wx0 + 1, wx1 - 2, 2.2 do paint("Walkway", xx, a[1] + 0.5, xx + 1.1, a[2] - 0.5) end
	end
	paint("StopLine", (DRIVE_W[1] + DRIVE_W[2]) / 2, GREEN.z0 + 1.5, DRIVE_W[2], GREEN.z0 + 2.1) -- out to Market Street
	paint("StopLine", LOT.x1 - 2.1, (a2[1] + a2[2]) / 2, LOT.x1 - 1.5, a2[2]) -- out to the Loop
	paint("CenterLine", (DRIVE_W[1] + DRIVE_W[2]) / 2 - 0.15, GREEN.z0 + 3, (DRIVE_W[1] + DRIVE_W[2]) / 2 + 0.15, LOT.z0 - 2, L.yellow)
	-- the curb ramp from the walkway between the accessible stalls up to the back walk
	ramp(pt, "CurbRamp", wx0 + 0.5, ROWS[1][2] - 4, wx1 - 0.5, ROWS[1][2], LOT_Y, WALK_Y, V(0, 0, 1), KERB)

	-- the islands: the long one between the two halves (the walkway across it at the lot's level),
	-- one at each row's end
	local isl = WB.model(m, "Islands")
	for _, p in spans(STALL0, ROW_END[2], { { wx0, wx1 } }) do island(isl, p[1], ISLAND[1], p[2], ISLAND[2]) end
	for _, row in ROWS do island(isl, ROW_END[1], row[1], ROW_END[2], row[2]) end
	WB.rect(isl, "Crossing", wx0, ISLAND[1], wx1, ISLAND[2], 0, LOT_Y + 0.02, PAVERS)

	-- the 17 trees and the 6 lamps (no shadows)
	local tr = WB.model(m, "Trees")
	local seed = 2300
	local function plant(list, kind, scale, y)
		for _, t in list do
			seed += 1
			WB.tree(tr, kind, t[1], t[2], scale, seed, y)
		end
	end
	plant(TREES.front, "StoreBirch", 0.8, LAWN_Y) -- narrow, so the glass behind stays clear to wash
	plant(TREES.island, "StoreMaple", 0.85, 0.6)
	plant(TREES.rowEnds, "StoreMaple", 0.75, 0.6)
	plant({ TREES.green[1], TREES.green[3] }, "StoreOak", 0.9, LAWN_Y)
	plant({ TREES.green[2], TREES.green[4] }, "StoreMaple", 0.9, LAWN_Y)
	local lp = WB.model(m, "Lamps")
	for _, l in LAMPS do
		local onIsland = l[2] > ISLAND[1] and l[2] < ISLAND[2]
		WB.lamp(lp, V(l[1], if onIsland then 0.6 else WALK_Y, l[2]))
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- An office
----------------------------------------------------------------------------------------------------
local function shellOf(m, o)
	local sh = WB.model(m, "Shell")
	local top = COPING - 0.4 -- the piers stop under the coping
	-- the four corner piers, square
	for _, c in { { 0, 0 }, { W, 0 }, { 0, D }, { W, D } } do
		local u0 = if c[1] == 0 then -0.3 else W - 0.6
		local v0 = if c[2] == 0 then -0.3 else D - 0.6
		RU(sh, "Pier", o, u0, v0, u0 + 0.9, v0 + 0.9, 0, top, STONE)
	end
	for _, face in FACE_ORDER do
		local len = FACES[face].len
		local doors = {}
		if face == "back" then doors = { { ENTRANCE[1], ENTRANCE[2] } } end
		if face == "walk" then doors = { SIDE_DOOR } end
		-- the piers between the bays; over the entrance the middle one starts at the spandrel
		for a = BAY, len - BAY, BAY do
			local look = if face == "back" and a == 15 then ACCENT[o.name] else STONE
			local y0 = if face == "back" and a == 10 then GLASS1[2] else 0
			onFace(sh, "Pier", o, face, a - 0.5, a + 0.5, y0, top, -0.6, 0.3, look)
		end
		-- the bands: the base course (broken at the doors), the spandrel, the frieze, the coping
		for _, p in spans(0.6, len - 0.6, doors) do
			onFace(sh, "BaseCourse", o, face, p[1], p[2], 0, GLASS1[1], -0.6, 0.15, BASE)
		end
		onFace(sh, "Spandrel", o, face, 0.6, len - 0.6, GLASS1[2], GLASS2[1], -0.6, 0.12, PRECAST)
		onFace(sh, "Frieze", o, face, 0.6, len - 0.6, GLASS2[2], top, -0.6, 0.12, STONE)
		local long = face == "front" or face == "back"
		onFace(sh, "Coping", o, face, if long then -0.45 else 0.8, if long then len + 0.45 else len - 0.8, top, COPING, -0.8, 0.45, COPE)
		-- the glass: two panes a bay and a mullion, the frames' sill and head along each storey
		for storey, gl in { GLASS1, GLASS2 } do
			for b = 0, len / BAY - 1 do
				local a0 = math.max(b * BAY + 0.5, 0.6)
				local a1 = math.min((b + 1) * BAY - 0.5, len - 0.6)
				local mid = (b + 0.5) * BAY
				local kind = bayKind(face, mid, storey)
				if kind ~= "door" then
					local look = if kind == "frosted" then FROSTED else GLASS
					for _, pane in { { a0, mid - 0.06 }, { mid + 0.06, a1 } } do
						local g = onFace(sh, "Glass", o, face, pane[1], pane[2], gl[1], gl[2], -0.5, -0.4, look)
						g:SetAttribute("Storey", storey)
						g:SetAttribute("Face", face)
					end
					onFace(sh, "Mullion", o, face, mid - 0.08, mid + 0.08, gl[1], gl[2], -0.58, -0.3, THIN)
				end
			end
			for _, p in spans(0.6, len - 0.6, if storey == 1 then doors else {}) do
				onFace(sh, "Sill", o, face, p[1], p[2], gl[1], gl[1] + 0.15, -0.58, -0.3, FRAME)
				onFace(sh, "Head", o, face, p[1], p[2], gl[2] - 0.15, gl[2], -0.58, -0.3, FRAME)
			end
		end
	end

	-- the entrance: two bays of storefront on the lot side, the double door in the middle, a
	-- transom over it, glazed sidelights; walk-through glass leaves, as Star Laundry's
	local en = WB.model(sh, "Entrance")
	local e0, e1, d0, d1 = ENTRANCE[1], ENTRANCE[2], ENTRANCE.door[1], ENTRANCE.door[2]
	onFace(en, "Threshold", o, "back", e0, e1, 0, FLOOR1, -0.6, 0.3, BASE)
	for _, s in { { e0, d0 }, { d1, e1 } } do
		onFace(en, "Sidelight", o, "back", s[1], s[2], FLOOR1, GLASS1[2], -0.5, -0.4, GLASS)
	end
	-- (the meeting stile between the leaves is walk-through, as they are: one clear way in, not two
	-- narrow ones with a post to catch on)
	for _, a in { e0, d0, (d0 + d1) / 2, d1, e1 } do
		local stile = a == (d0 + d1) / 2
		onFace(en, "DoorFrame", o, "back", a - 0.1, a + 0.1, FLOOR1, GLASS1[2], -0.6, -0.3, if stile then THIN else FRAME)
	end
	onFace(en, "DoorHead", o, "back", e0, e1, DOOR_TOP, DOOR_TOP + 0.2, -0.6, -0.3, FRAME)
	onFace(en, "Transom", o, "back", d0, d1, DOOR_TOP + 0.2, GLASS1[2], -0.5, -0.4, GLASS)
	local mid = (d0 + d1) / 2
	for _, l in { { d0 + 0.1, mid - 0.1 }, { mid + 0.1, d1 - 0.1 } } do
		onFace(en, "DoorLeaf", o, "back", l[1], l[2], FLOOR1 + 0.05, DOOR_TOP, -0.48, -0.42, LEAF)
	end
	for _, a in { mid - 0.5, mid + 0.4 } do
		onFace(en, "Pull", o, "back", a, a + 0.1, FLOOR1 + 2.8, FLOOR1 + 5.4, -0.42, -0.2, HANDLE)
	end
	-- the side door onto the walk between the offices
	local sd = WB.model(sh, "SideDoor")
	local s0, s1 = SIDE_DOOR[1], SIDE_DOOR[2]
	onFace(sd, "Threshold", o, "walk", s0, s1, 0, FLOOR1, -0.6, 0.3, BASE)
	for _, a in { s0, s1 } do onFace(sd, "DoorFrame", o, "walk", a, a + (if a == s0 then 0.2 else -0.2), FLOOR1, GLASS1[2], -0.6, -0.3, FRAME) end
	onFace(sd, "DoorHead", o, "walk", s0, s1, DOOR_TOP, DOOR_TOP + 0.2, -0.6, -0.3, FRAME)
	onFace(sd, "Transom", o, "walk", s0 + 0.2, s1 - 0.2, DOOR_TOP + 0.2, GLASS1[2], -0.5, -0.4, GLASS)
	onFace(sd, "DoorLeaf", o, "walk", s0 + 0.2, s1 - 0.2, FLOOR1 + 0.05, DOOR_TOP, -0.48, -0.42, LEAF)
	onFace(sd, "Pull", o, "walk", s1 - 0.7, s1 - 0.6, FLOOR1 + 2.8, FLOOR1 + 5.4, -0.42, -0.2, HANDLE)

	-- the canopies: over the entrance (4 out, the office's name on its fascia, two tie rods back to
	-- the wall) and over the side door (1.5 out)
	local cn = WB.model(sh, "Canopies")
	onFace(cn, "Canopy", o, "back", 4, 16, 10.4, 11.2, 0.12, 4, CANOPY)
	onFace(cn, "Soffit", o, "back", 4.1, 15.9, 10.36, 10.4, 0.2, 3.7, SOFFIT)
	local fascia = onFace(cn, "Fascia", o, "back", 4, 16, 11.2, 12.4, 3.7, 4, ACCENT[o.name])
	-- clear of the fascia's edges (2026-12-25: a company's name is longer than a letter); the label is
	-- 13 times as wide as it is high, so a name stays on one line (TextWrapped stays on: turning it off
	-- turns TextScaled off too, and the letters fall to size 8)
	boardText(fascia, outNormal(o, "back"), o.title, WHITE_TEXT, 50, FASCIA_MARGIN[1], FASCIA_MARGIN[2])
	for _, a in { 5, 15 } do -- back to the piers either side of the entrance
		rod(cn, "TieRod", V(X(o, a), 12.3, Z(D + 3.6)), V(X(o, a), 16.5, Z(D + 0.3)), 0.12, FRAME)
	end
	onFace(cn, "Canopy", o, "walk", s0 - 1, s1 + 1, 10.4, 11.2, 0.12, 1.5, CANOPY)
	return sh
end

local function floorsOf(m, o)
	local fl = WB.model(m, "Floors")
	-- the ground slab, and each room's finish (its top the floor, 0.8)
	RU(fl, "Slab", o, 0.6, 0.6, W - 0.6, D - 0.6, 0, FLOOR1 - SKIN, FLOORS.slab)
	local y0, y1 = FLOOR1 - SKIN, FLOOR1
	for _, r in {
		{ "OpenOffice", 0.6, 0.6, 69.4, 24.2, FLOORS.concrete },
		{ "Corridor", 0.6, 24.2, 69.4, 30.6, FLOORS.stoneTile },
		{ "Lobby", 0.6, 30.6, 15.2, 49.4, FLOORS.stoneTile },
		{ "StairFoot", 15.2, 30.6, 23, STAIR.top, FLOORS.stoneTile }, -- under the lower flight
		{ "Restroom", 30.8, 30.6, 40.6, 49.4, FLOORS.tile },
		{ "Restroom", 40.6, 30.6, 50.4, 49.4, FLOORS.tile },
		{ "BreakRoom", 50.4, 30.6, 69.4, 49.4, FLOORS.tile },
		{ "Store", 15.2, STAIR.top, 30.8, 49.4, FLOORS.sealed }, -- the cleaning store, under the landing
		{ "Store", 23, 30.6, 30.8, STAIR.top, FLOORS.sealed }, -- and under the upper flight
	} do
		RU(fl, r[1], o, r[2], r[3], r[4], r[5], y0, y1, r[6])
	end
	-- the upper floor: its slab round the stair (the ground floor's ceiling underneath), the finishes
	y0, y1 = FLOOR2 - SKIN, FLOOR2
	-- (the upper flight's top riser stands on the corridor's edge, v 30.8, so the opening is the
	-- stair's whole plan)
	for _, s in {
		{ 0.6, 0.6, 69.4, STAIR.head }, { 0.6, STAIR.head, STAIR.u0, 49.4 }, { STAIR.u1, STAIR.head, 69.4, 49.4 },
	} do
		RU(fl, "UpperSlab", o, s[1], s[2], s[3], s[4], CEIL1, y0, CEILING)
	end
	for _, r in {
		{ "Office1", 0.6, 0.6, 17.7, 24.2, FLOORS.vinyl },
		{ "Office2", 17.7, 0.6, 35.0, 24.2, FLOORS.vinyl },
		{ "Office3", 35.0, 0.6, 52.3, 24.2, FLOORS.vinyl },
		{ "Office4", 52.3, 0.6, 69.4, 24.2, FLOORS.vinyl },
		{ "Corridor", 0.6, 24.2, 69.4, 30.6, FLOORS.stoneTile },
		{ "Corridor", STAIR.u0, 30.6, STAIR.u1, STAIR.head, FLOORS.stoneTile }, -- to the stair's edge
		{ "UpperHall", 0.6, 30.6, STAIR.u0, 49.4, FLOORS.stoneTile },
		{ "MeetingRoom", 30.8, 30.6, 57.2, 49.4, FLOORS.vinyl },
		{ "CopyRoom", 57.2, 30.6, 69.4, 49.4, FLOORS.sealed },
	} do
		RU(fl, r[1], o, r[2], r[3], r[4], r[5], y0, y1, r[6])
	end
	-- the roof: its deck (the upper ceiling underneath) and the membrane on it
	RU(fl, "RoofDeck", o, 0.6, 0.6, W - 0.6, D - 0.6, CEIL2, ROOF_Y, CEILING)
	RU(fl, "Membrane", o, 0.6, 0.6, W - 0.6, D - 0.6, ROOF_Y, ROOF_Y + 0.04, MEMBRANE)
	return fl
end

-- A glass partition along u at v0..v1 (or a guard, `height` high): a shoe, the glass, a head rail
-- (or a handrail), posts every 4.5 or so; openings { a0, a1 } with a head over them and glass above.
local function glassU(parent, name, o, v0, v1, a0, a1, y0, y1, openings, height)
	local m = WB.model(parent, name)
	local top = if height then y0 + height else y1
	for _, p in spans(a0, a1, openings) do
		RU(m, "Shoe", o, p[1], v0, p[2], v1, y0, y0 + 0.2, FRAME)
		local g = RU(m, "PartitionGlass", o, p[1], v0 + 0.15, p[2], v1 - 0.15, y0 + 0.2, top - 0.12, PART_GLASS)
		g:SetAttribute("NotWindow", true)
		if height then RU(m, "Handrail", o, p[1], v0 - 0.02, p[2], v1 + 0.02, top - 0.12, top, THIN) end
		local n = math.max(1, math.floor((p[2] - p[1]) / 4.5 + 0.5))
		for k = 0, n do
			local a = p[1] + (p[2] - p[1]) * k / n
			RU(m, "Post", o, math.max(p[1], a - 0.06), v0 + 0.1, math.min(p[2], a + 0.06), v1 - 0.1, y0 + 0.2, top - 0.12, THIN)
		end
	end
	local head = y0 + DOOR_H
	for _, op in openings or {} do
		RU(m, "DoorHead", o, op[1], v0, op[2], v1, head, head + 0.2, FRAME)
		local g = RU(m, "PartitionGlass", o, op[1], v0 + 0.15, op[2], v1 - 0.15, head + 0.2, y1 - 0.12, PART_GLASS)
		g:SetAttribute("NotWindow", true)
	end
	if not height then RU(m, "HeadRail", o, a0, v0 - 0.02, a1, v1 + 0.02, y1 - 0.12, y1, FRAME) end -- along the ceiling
	return m
end
local function glassV(parent, name, o, u0, u1, a0, a1, y0, y1, height)
	local m = WB.model(parent, name)
	local top = if height then y0 + height else y1
	RU(m, "Shoe", o, u0, a0, u1, a1, y0, y0 + 0.2, FRAME)
	local g = RU(m, "PartitionGlass", o, u0 + 0.15, a0, u1 - 0.15, a1, y0 + 0.2, top - 0.12, PART_GLASS)
	g:SetAttribute("NotWindow", true)
	RU(m, if height then "Handrail" else "HeadRail", o, u0 - 0.02, a0, u1 + 0.02, a1, top - 0.12, top, if height then THIN else FRAME)
	local n = math.max(1, math.floor((a1 - a0) / 4.5 + 0.5))
	for k = 0, n do
		local a = a0 + (a1 - a0) * k / n
		RU(m, "Post", o, u0 + 0.1, math.max(a0, a - 0.06), u1 - 0.1, math.min(a1, a + 0.06), y0 + 0.2, top - 0.12, THIN)
	end
	return m
end

local function insideOf(m, o)
	local wl = WB.model(m, "Walls")
	local g0, g1 = FLOOR1 - SKIN, CEIL1
	local door = function(a0, a1) return { a0, a1, g0, DOOR_TOP } end
	-- the ground floor (sheet 41): the open office's glass partition with its two openings
	glassU(wl, "OpenOfficeGlass", o, 24, 24.4, 0.6, 69.4, g0, g1, { { 8, 14 }, { 54, 60 } })
	-- the corridor's north wall: the store's side under the upper flight, the restrooms' and the break
	-- room's doors (the lobby and the lower flight open onto the corridor)
	wallU(wl, "CorridorWall", o, 30.4, 30.8, STAIR.mid[1], 69.4, g0, g1, { door(31.2, 35.2), door(45.5, 49.5), door(56.5, 60.5) }, PLASTER)
	openDoor(wl, o, true, 31.2, 35.2, 30.4, 30.8, FLOOR1, 31.2, 1)
	openDoor(wl, o, true, 45.5, 49.5, 30.4, 30.8, FLOOR1, 49.5, 1)
	openDoor(wl, o, true, 56.5, 60.5, 30.4, 30.8, FLOOR1, 56.5, 1)
	-- the lobby | the stair, with the cleaning store's door (under the landing: its head 6)
	wallV(wl, "LobbyWall", o, 15, STAIR.u0, 30.4, 49.4, g0, g1, { { 44, 48, g0, FLOOR1 + 5.2 } }, PLASTER)
	local st = WB.model(wl, "StoreDoor")
	RU(st, "DoorHead", o, 14.95, 44, 15.45, 48, FLOOR1 + 5.05, FLOOR1 + 5.2, FRAME)
	RU(st, "DoorLeaf", o, STAIR.u0, 47.75, STAIR.u0 + 3.6, 47.9, FLOOR1 + 0.05, FLOOR1 + 5.0, DOOR_LEAF)
	-- the stair | the restrooms, between the restrooms, the restrooms | the break room
	-- (the cross walls start behind the corridor wall, so no two walls overlap)
	wallV(wl, "StairWall", o, STAIR.u1, 31, 30.8, 49.4, g0, g1, {}, PLASTER)
	wallV(wl, "RestroomWall", o, 40.5, 40.7, 30.8, 49.4, g0, g1, {}, PLASTER)
	wallV(wl, "BreakRoomWall", o, 50.2, 50.6, 30.8, 49.4, g0, g1, {}, PLASTER)

	-- the upper floor: the offices' wall onto the corridor (a door each) and the partitions between them
	local u0, u1 = FLOOR2 - SKIN, CEIL2
	local udoor = function(a0, a1) return { a0, a1, u0, FLOOR2 + DOOR_H } end
	local function openUp(alongU, a0, a1, t0, t1, hinge, into)
		return openDoor(wl, o, alongU, a0, a1, t0, t1, FLOOR2, hinge, into)
	end
	wallU(wl, "OfficesWall", o, 24, 24.4, 0.6, 69.4, u0, u1, { udoor(7.05, 11.05), udoor(24.35, 28.35), udoor(41.65, 45.65), udoor(58.95, 62.95) }, PLASTER)
	for _, d in { { 7.05, 11.05 }, { 24.35, 28.35 }, { 41.65, 45.65 }, { 58.95, 62.95 } } do
		openUp(true, d[1], d[2], 24, 24.4, d[1], -1)
	end
	for _, u in { 17.5, 34.8, 52.1 } do wallV(wl, "OfficePartition", o, u, u + 0.4, 0.6, 24, u0, u1, {}, PLASTER) end
	-- round the stair: a glass guard along the corridor over the lower flight (the upper flight's own
	-- guard carries on along its open side); the hall's glass wall onto the stair; the stair | the
	-- meeting room
	glassU(wl, "StairGuard", o, 30.4, 30.8, STAIR.u0, STAIR.mid[2], FLOOR2, CEIL2, {}, 3.5)
	glassV(wl, "HallGlass", o, 15, STAIR.u0, 30.4, 49.4, FLOOR2, CEIL2)
	wallV(wl, "StairWall", o, STAIR.u1, 31, 30.8, 49.4, u0, u1, {}, PLASTER)
	-- the corridor's north wall: the meeting room's and the copy room's doors; the wall between them
	wallU(wl, "CorridorWall", o, 30.4, 30.8, STAIR.u1, 69.4, u0, u1, { udoor(52.5, 56.5), udoor(61.5, 65.5) }, PLASTER)
	openUp(true, 52.5, 56.5, 30.4, 30.8, 56.5, 1)
	-- (2026-12-25) the copy room's door hangs at its far side, so it stands open away from the copier
	-- (hung at 61.5 it stood beside the copier and seemed to cross it from the doorway)
	openUp(true, 61.5, 65.5, 30.4, 30.8, 65.5, 1)
	wallV(wl, "CopyRoomWall", o, 57, 57.4, 30.8, 49.4, u0, u1, {}, PLASTER)
	-- the roof hatch in the copy room's corner by the corridor wall, its fixed ladder on that wall
	-- (scenery: the rungs never collide)
	local hatch = WB.model(wl, "RoofHatch")
	RU(hatch, "HatchFrame", o, 66.5, 30.8, 69.4, 33.8, CEIL2 - 0.1, CEIL2, FRAME)
	RU(hatch, "HatchLid", o, 66.7, 31.0, 69.2, 33.6, CEIL2 - 0.06, CEIL2, CANOPY)
	for _, u in { 67.1, 68.8 } do RU(hatch, "LadderRail", o, u - 0.06, 30.8, u + 0.06, 31.3, FLOOR2, CEIL2, { color = FRAME.color, finish = F.Metal, collide = false }) end
	for y = FLOOR2 + 1, CEIL2 - 0.6, 1 do RU(hatch, "Rung", o, 67.1, 31.0, 68.8, 31.12, y, y + 0.1, { color = FRAME.color, finish = F.Metal, collide = false }) end
	return wl
end

local function stairOf(m, o)
	local st = WB.model(m, "Stair")
	-- Stairs wants its sides { the lower x side, the higher x side }; u falls with x in office A
	local function sides(atU0, atU1) return if o.side < 0 then { atU1, atU0 } else { atU0, atU1 } end
	local a0, a1 = xs(o, STAIR.u0, STAIR.mid[1])
	-- the lower flight climbs from the corridor north to the landing: the lobby wall on one side, the
	-- spine on the other, a handrail on each (Lakeside's dog-leg); filled under it
	Stairs.flight(st, "LowerFlight", { axis = "Z", dir = -1, at = Z(STAIR.foot), from = a0, to = a1, y = FLOOR1, risers = RISERS, rise = RISE, going = GOING, sides = sides("wall", "wall"), under = "closed", look = SL })
	-- the landing, from just short of both flights' end risers (as Lakeside's) to the back wall
	local l0, l1 = xs(o, STAIR.u0, STAIR.u1)
	Stairs.landing(st, "Landing", l0, Z(STAIR.back), l1, Z(STAIR.top - 0.1), LANDING, SL, 0.4)
	-- the upper flight climbs back south beside it to the corridor, a glass guard on its open side,
	-- the wall on the other; its underside is the cleaning store's ceiling
	local b0, b1 = xs(o, STAIR.mid[2], STAIR.u1)
	local _, up = Stairs.flight(st, "UpperFlight", { axis = "Z", dir = 1, at = Z(STAIR.upFoot), from = b0, to = b1, y = LANDING, risers = RISERS, rise = RISE, going = GOING, sides = sides("guard", "wall"), under = "open", look = SL })
	-- the spine between the flights, up to the upper flight's underside (the ceiling at its head)
	local s0, s1 = xs(o, STAIR.mid[1], STAIR.mid[2])
	local zA, zB = Z(STAIR.foot), Z(STAIR.top)
	Stairs.spandrel(st, "Spine", "Z", zA, math.min(CEIL1, up.underside(zA)), zB, math.min(CEIL1, up.underside(zB)), s0, s1, FLOOR1 - SKIN, Stairs.Look.soffit)
	return st, up
end

local function lightsOf(m, o)
	local lt = WB.model(m, "Lights")
	-- sheet 41: ground, the open office 3, the lobby, a restroom each, the break room, the store (under
	-- the landing); upper, an office each, the corridor, the meeting room, the copy room, the hall
	for _, p in { { 13, 14 }, { 35, 14 }, { 57, 14 }, { 4.8, 34 }, { 38.3, 47 }, { 42.9, 47 }, { 61.4, 47.2 } } do
		ceilingLight(lt, o, p[1], p[2], CEIL1)
	end
	ceilingLight(lt, o, 19, 44, LANDING - 0.4) -- the cleaning store, under the landing's slab
	for _, p in { { 9.05, 21.3 }, { 26.35, 21.3 }, { 43.65, 21.3 }, { 60.95, 21.3 }, { 35, 27.4 }, { 43.5, 47.4 }, { 63.4, 36.6 }, { 12.4, 46 } } do
		ceilingLight(lt, o, p[1], p[2], CEIL2)
	end
	return lt
end

local function roofOf(m, o)
	local rf = WB.model(m, "Roof")
	-- the rooftop unit (sheet 36), its louvres and fan; the hatch's curb and lid over the copy room
	RU(rf, "RooftopUnit", o, 30, 8, 42, 16, ROOF_Y, ROOF_Y + 3.2, PLANT)
	for k = 0, 4 do
		local u = 31 + k * 2.2
		RU(rf, "Louvre", o, u, 7.9, u + 1.4, 8, ROOF_Y + 0.6, ROOF_Y + 2.6, FRAME)
	end
	local c = V(X(o, 38.5), ROOF_Y + 3.2, Z(12))
	WB.disc(rf, "FanGuard", c, 2.2, c.Y, c.Y + 0.25, FRAME)
	RU(rf, "HatchCurb", o, 66.3, 30.6, 69.4, 34.0, ROOF_Y, ROOF_Y + 0.7, PLANT)
	RU(rf, "HatchLid", o, 66.2, 30.5, 69.4, 34.1, ROOF_Y + 0.7, ROOF_Y + 0.85, CANOPY)
	return rf
end

local function office(key)
	local o = OFFICES[key]
	local m = section("Office" .. key, { Office = key, NoGrass = true })
	shellOf(m, o)
	floorsOf(m, o)
	insideOf(m, o)
	stairOf(m, o)
	lightsOf(m, o)
	roofOf(m, o)
	return m
end

----------------------------------------------------------------------------------------------------
-- The furniture (Interior Design, docs/world/OFFICE_PARK_FURNISHING.md section 3, 9e664ef): the
-- plan's rects in each office's own (u, v), heights from each floor's top. Chairs are walk-through;
-- computers, clocks, prints and other small pieces don't collide; desks, counters, tables, stalls,
-- shelving and the bigger pieces do. No lights: the 16 stay as sheet 41 puts them.
----------------------------------------------------------------------------------------------------
local OAK = { color = rgb(176, 132, 88), finish = F.Wood } -- the Enterprise Center's desks
local PANEL = { color = rgb(48, 50, 54), finish = F.Metal } -- their dark panel ends
local DESK_SCREEN = { color = rgb(118, 128, 138), finish = F.Fabric }
local WALNUT = { color = rgb(92, 64, 44), finish = F.Wood } -- Collision & Recovery's counter
local QUARTZ = { color = rgb(234, 232, 226), finish = { material = Enum.Material.Marble } }
local CABINET = { color = rgb(196, 160, 116), finish = F.Wood } -- the Academy's oak
local STEEL = { color = rgb(190, 194, 198), finish = F.Metal }
local WALL_TILE = { color = rgb(242, 242, 238), finish = { material = Enum.Material.CeramicTiles }, collide = false, shadow = false } -- the Travel Center's
local STALL = { color = rgb(206, 210, 212), finish = F.Metal } -- the Travel Center's partitions
local STALL_DOOR = { color = rgb(206, 210, 212), finish = F.Metal, collide = false }
local MIRROR = { color = rgb(196, 206, 212), finish = F.Glass, reflectance = 0.5, collide = false, shadow = false }
local WALL_SCREEN = { color = rgb(22, 24, 28), finish = F.Glass, reflectance = 0.15, collide = false }
local BUCKET = { color = rgb(234, 188, 34), finish = { material = Enum.Material.Plastic } }
local SHELF_FRAME = { color = rgb(70, 76, 82), finish = F.Metal, collide = false } -- the shelving's one solid part is its Bounds
local function small(c, mat) return { color = c, finish = { material = mat or Enum.Material.SmoothPlastic }, collide = false, shadow = false } end

-- an office's direction (fu along u, fv along v) in the place
local function dirOf(o, fu, fv) return V(o.side * fu, 0, -fv).Unit end
local function at(o, u, v, y) return V(X(o, u), y, Z(v)) end
-- the part face that looks along +u (sign 1) or -u (-1), +v or -v
local function faceU(o, sign) return if o.side * sign > 0 then Enum.NormalId.Right else Enum.NormalId.Left end
local function faceV(sign) return if sign > 0 then Enum.NormalId.Front else Enum.NormalId.Back end

-- A library piece (GrindLineAssets), its base centred at (u, v) on y, its front toward (fu, fv).
local function lib(parent, kind, o, u, v, y, fu, fv, mode)
	return H.prop(parent, kind, at(o, u, v, y), dirOf(o, fu, fv), nil, mode)
end
-- The library's desk computer: its screen toward its user, on the (tu, tv) side.
local function computer(parent, o, u, v, y, tu, tv)
	local t = dirOf(o, tu, tv)
	return H.prop(parent, "DeskComputer", at(o, u, v, y), V(t.Z, 0, -t.X), nil, "tiny")
end

-- (2026-12-26) Julie's framed paintings (Interior Design's hand-over, wall-frame-2026-12-25): one frame
-- model for each shape, shared by every painting of that shape (uploaded 2026-12-26 as Models
-- 95604841160787, 103409485245274 and 138068643221324; these are their meshes, in PropMeshCache).
-- Roblox's importer turned all three round: their pictures face +Z, their flat backs -Z (the .glb
-- files have the picture on -Z), so each painting on them carries `back`, a half turn
local FRAME_WIDE, FRAME_TALL, FRAME_SQUARE = 117205779062839, 75381397955683, 101411136241682
local WIDE, TALL, SQUARE = V(4.5, 2.73, 0.3), V(3.04, 3.7, 0.3), V(4, 4, 0.18)

-- The home catalog's Urban Living pieces (Props.luau's furniture entries: mesh, texture, size), made
-- here as ordinary map pieces from the cached meshes; fronts face -Z as generated (`back`: +Z, so
-- the piece is turned round).
local URBAN = {
	UrbanLivingArmchair = { 103974803514408, 132498610031819, V(3.43, 3.45, 3.89) },
	UrbanLivingSideTable = { 105383903303692, 78226064763040, V(2.6, 3.72, 2.6) },
	UrbanLivingBookshelf = { 139956467596534, 125875256403938, V(4.36, 8.6, 1.5) },
	UrbanLivingRug = { 104693265358811, 104574320193028, V(12, 11, 0.15), flat = true },
	UrbanLivingTableClock = { 98241967118097, 100583842044750, V(1, 1.1, 0.46) },
	-- (2026-12-25, for the bare walls) the home catalog's botanical print (the picture as Interior
	-- Design repaired it; the old one was 84555191903734), the same as Props.luau's
	NaturalRetreatBotanicalPrint = { 110725058576311, 95165516674222, V(3.04, 3.7, 0.3) },
	-- (2026-12-26) Julie's shop paintings that hang in the offices, by Gameplay's Props ids, the
	-- pictures uploaded 2026-12-26. (The old skyline and the soft abstract no longer hang in them:
	-- the skyline's model 107705159783566 and pictures 126346684181334 and 89566955216098 retired)
	LakeSunrisePrint = { FRAME_WIDE, 116287063659501, WIDE, back = true },
	MapleStreetPrint = { FRAME_WIDE, 94684570558116, WIDE, back = true },
	CreamBicyclePrint = { FRAME_TALL, 92441838020360, TALL, back = true },
	WildflowersPrint = { FRAME_TALL, 100394869863193, TALL, back = true },
	MistyMountainsPrint = { FRAME_SQUARE, 106278702254119, SQUARE, back = true },
	MorningCoffeePrint = { FRAME_SQUARE, 98617225695112, SQUARE, back = true },
	-- (2026-12-26) Julie's eight pictures made for the offices (her yes: "Yes, upload them"): not sold,
	-- not in Props. Lakewalk Realty's (office A) in black frames, office B's in walnut, the frame's
	-- colour drawn in each picture's border
	LakewalkHomesPrint = { FRAME_WIDE, 113301735373811, WIDE, back = true },
	LakewalkTownhomesPrint = { FRAME_WIDE, 129746539511753, WIDE, back = true },
	LakewalkFrontDoorPrint = { FRAME_TALL, 94548683450119, TALL, back = true },
	LakewalkNeighborhoodPrint = { FRAME_SQUARE, 90613342202909, SQUARE, back = true },
	CopperLakePathPrint = { FRAME_WIDE, 130608251084899, WIDE, back = true },
	CopperBirchesPrint = { FRAME_WIDE, 114292490326057, WIDE, back = true },
	CopperLeavesPrint = { FRAME_TALL, 102460263614605, TALL, back = true },
	CopperShapesPrint = { FRAME_SQUARE, 110329365795488, SQUARE, back = true },
	-- (2026-12-25) the document box players carry for Town Hall (Props.luau's DocumentBox): the
	-- copy room's archive boxes
	DocumentBox = { 76996206326493, 95687281601923, V(1.25, 0.8387, 0.857) },
	-- (2026-12-26) the home catalog's potted fern (Props.luau's): office B's, on the reception counter
	-- and the break room's table
	NaturalRetreatPottedFern = { 128304327444681, 78172090424863, V(1.7, 1.6, 1.7) },
}
local function urban(parent, kind, o, u, v, y, fu, fv, solid, scale)
	local d = URBAN[kind]
	local cache = game:GetService("ServerStorage"):FindFirstChild("PropMeshCache")
	-- the cache names each mesh "<id>|<collision fidelity>": any fidelity will do here
	local src = cache and cache:FindFirstChild("rbxassetid://" .. d[1] .. "|Box")
	if not src and cache then
		local prefix = "rbxassetid://" .. d[1] .. "|"
		for _, c in cache:GetChildren() do
			if c:IsA("MeshPart") and string.sub(c.Name, 1, #prefix) == prefix then
				src = c
				break
			end
		end
	end
	if not src then
		warn("[OfficePark] no cached mesh for " .. kind)
		return nil
	end
	local p = src:Clone()
	p.Name = kind
	p.TextureID = "rbxassetid://" .. d[2]
	p.Size = d[3] * (scale or 1)
	p.Anchored = true
	p.CanCollide = solid == true
	p.CanQuery = solid == true
	p.CanTouch = false
	p.CastShadow = solid == true
	local h = if d.flat then p.Size.Z else p.Size.Y
	local c = at(o, u, v, y + h / 2)
	p.CFrame = CFrame.lookAt(c, c + dirOf(o, fu, fv))
		* (if d.flat then CFrame.Angles(math.pi / 2, 0, 0) else CFrame.new())
		* (if d.back then CFrame.Angles(0, math.pi, 0) else CFrame.new())
	p.Parent = parent
	return p
end

-- (2026-12-25) The framed prints on each office's walls, one line a place: { the catalog piece (its
-- URBAN entry), its bottom above the floor }. Change one here, then rebuild that office's furniture;
-- the two offices may differ. A print stands half its own depth (and 0.01) off its wall, so a thinner
-- or deeper frame goes in without moving anything else. Where a print of another shape goes in, give
-- it the bottom that keeps the old one's middle (the middle is the bottom plus half the height).
-- (2026-12-26) Interior Design's swaps, approved (hand-over section 3), with Julie's eight office
-- pictures in the places their prompts named (the ground corridor, two upstairs offices and the
-- meeting room): no picture twice in an office. (Before the swap the old skyline hung in
-- the corridor and the four upstairs offices, the botanical in the break room and upstairs corridor,
-- the soft abstract in the meeting room; OP.rehang() made the swap in the built offices.)
local WALL_ART = {
	A = { -- Lakewalk Realty
		corridor = { "LakewalkHomesPrint", 4.4 }, -- the ground corridor, between the restroom doors
		breakRoom = { "NaturalRetreatBotanicalPrint", 4.6 }, -- the break room, over the plant
		-- each upstairs office, over its armchair (a tall bottom at 4.9, a square at 4.8: the wide's middle)
		office1 = { "LakeSunrisePrint", 5.4 },
		office2 = { "LakewalkTownhomesPrint", 5.4 },
		office3 = { "LakewalkFrontDoorPrint", 4.9 },
		office4 = { "MistyMountainsPrint", 4.8 },
		-- the meeting room, over the table's middle
		meetingRoom = { "LakewalkNeighborhoodPrint", 3.6 },
		-- the upstairs corridor, offices 2 to 3
		upperCorridor = { "CreamBicyclePrint", 3.9 },
	},
	B = {
		corridor = { "CopperLakePathPrint", 4.4 },
		breakRoom = { "WildflowersPrint", 4.6 },
		office1 = { "CopperBirchesPrint", 5.4 },
		office2 = { "MapleStreetPrint", 5.4 },
		office3 = { "CopperLeavesPrint", 4.9 },
		office4 = { "MorningCoffeePrint", 4.8 },
		meetingRoom = { "CopperShapesPrint", 3.6 },
		upperCorridor = { "NaturalRetreatBotanicalPrint", 3.9 },
	},
}
-- Where each place's print hangs: the furniture's model it goes in, at u on the wall at v = wall,
-- facing fv along v, on that floor. (ARM_U: the upstairs offices' armchairs, the print 2.6 past each.)
local ARM_U = { 12.3, 29.6, 46.9, 52.5 }
local ART_PLACES = { "corridor", "breakRoom", "office1", "office2", "office3", "office4", "meetingRoom", "upperCorridor" }
local ART_SPOTS = {
	corridor = { "Ground", "Pictures", 40.35, 30.4, -1, FLOOR1 },
	breakRoom = { "Ground", "Pictures", 52.5, 30.8, 1, FLOOR1 },
	meetingRoom = { "Upper", "Pictures", 43.5, 30.8, 1, FLOOR2 },
	upperCorridor = { "Upper", "Pictures", 35.0, 24.4, 1, FLOOR2 },
}
for i = 1, 4 do ART_SPOTS["office" .. i] = { "Upper", "Office" .. i, ARM_U[i] + 2.6, 24, -1, FLOOR2 } end
-- Hangs office o's print for `place` in parent.
local function hangArt(parent, o, place)
	local spot = ART_SPOTS[place]
	local u, wall, fv, y = spot[3], spot[4], spot[5], spot[6]
	local art = WALL_ART[o.name][place]
	assert(art and URBAN[art[1]], "[OfficePark] no print for " .. o.name .. " " .. place)
	local depth = URBAN[art[1]][3].Z
	return urban(parent, art[1], o, u, wall + fv * (depth / 2 + 0.01), y + art[2], 0, fv)
end

-- A desk: an oak top on panel ends across it, at a0..a1 along u (the ends at `ends`).
local function desk(parent, name, o, u0, v0, u1, v1, y, h, ends)
	local m = WB.model(parent, name)
	RU(m, "Top", o, u0, v0, u1, v1, y + h - 0.2, y + h, OAK)
	for _, e in ends do RU(m, "End", o, e - 0.1, v0 + 0.2, e + 0.1, v1 - 0.2, y, y + h - 0.2, PANEL) end
	return m
end

-- A counter (Collision & Recovery's): a kick, a body and a stone top, u0..u1 x v0..v1 on y.
local function counter(parent, name, o, u0, v0, u1, v1, y, h, body, top)
	local m = WB.model(parent, name)
	RU(m, "Kick", o, u0 + 0.15, v0 + 0.15, u1 - 0.15, v1 - 0.15, y, y + 0.4, PANEL)
	RU(m, "Body", o, u0, v0, u1, v1, y + 0.4, y + h - 0.2, body)
	RU(m, "Top", o, u0 - 0.1, v0 - 0.1, u1 + 0.1, v1 + 0.1, y + h - 0.2, y + h, top or QUARTZ)
	return m
end

-- Open shelving (Collision & Recovery's): two ends, a shelf for each row of `stock` (bottom first),
-- its length along u or v, the stock toward the room (+1: the larger u or v). Its parts never
-- collide: one invisible box round it does, a plain face a body can't climb (the shelves at their
-- spacing are a ladder to a Humanoid, found in the Play of 2026-12-25).
-- (2026-12-25, Executive Development on office A's pictures: "every prop looks real, not like
-- blocks") The stock is real pieces, few and reused, so the draw calls stay low (each kind is one
-- mesh, drawn in a batch): the supplies generated in Studio for these shelves (GrindLineAssets: front
-- toward -Z, pivot at the base centre) and the home kit's document box as the archive box. Each is
-- scaled to fill its slot, to at most 1.3 times its size, its front 0.15 behind the shelf's edge;
-- false leaves a slot empty. A kind not in the place yet stands as a plain carton, so a run never
-- leaves a gap.
local CARD = Enum.Material.Cardboard
local PLAIN = Enum.Material.SmoothPlastic
local REAMS, BINDERS, ARCHIVE = "OfficeReamStack", "OfficeBinderRow", "DocumentBox"
local SPRAYS, ROLLS, JUGS = "CleaningSprayBottles", "CleaningRollPack", "CleaningJugs"
local SUPPLIES = { -- the copy room: copy paper in reams, binders, archive boxes on top
	{ REAMS, REAMS, ARCHIVE, ARCHIVE },
	{ REAMS, REAMS, REAMS, false },
	{ BINDERS, BINDERS, BINDERS, REAMS },
	{ BINDERS, BINDERS, false, ARCHIVE },
	{ ARCHIVE, ARCHIVE, ARCHIVE, ARCHIVE },
}
local CLEANING = { -- the store: floor-cleaner jugs low, toilet-roll packs, spray cleaners at hand
	{ JUGS, JUGS, ROLLS, ROLLS },
	{ ROLLS, ROLLS, ROLLS, false },
	{ SPRAYS, SPRAYS, JUGS, SPRAYS },
	{ SPRAYS, false, ROLLS, ROLLS },
}
local CARTON = { color = rgb(190, 156, 110), finish = { material = CARD }, collide = false, shadow = false }
local ASSETS = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
-- One piece of stock in a slot: `a` along the run, the shelf's front edge at `edge` across it, the
-- room toward `out`; w along, d deep, hmax high at most.
local function stockPiece(parent, kind, o, alongU, a, edge, out, y, w, d, hmax)
	local src = ASSETS and ASSETS:FindFirstChild(kind)
	local size
	if URBAN[kind] then
		size = URBAN[kind][3]
	elseif src then
		size = select(2, src:GetBoundingBox())
	end
	local fu, fv = if alongU then 0 else out, if alongU then out else 0
	if not size then
		-- not generated yet: a plain carton the slot's size
		local depth = d * 0.8
		local across = edge - out * (0.15 + depth / 2)
		local p0, p1 = a - w / 2, a + w / 2
		local q0, q1 = across - depth / 2, across + depth / 2
		if alongU then return RU(parent, "Stock", o, p0, q0, p1, q1, y, y + hmax * 0.85, CARTON) end
		return RU(parent, "Stock", o, q0, p0, q1, p1, y, y + hmax * 0.85, CARTON)
	end
	local s = math.min(1.3, w / size.X, d / size.Z, hmax / size.Y)
	local across = edge - out * (0.15 + size.Z * s / 2)
	local u, v = if alongU then a else across, if alongU then across else a
	if URBAN[kind] then return urban(parent, kind, o, u, v, y, fu, fv, false, s) end
	return H.prop(parent, kind, at(o, u, v, y), dirOf(o, fu, fv), s, "tiny")
end
local function shelving(parent, name, o, u0, v0, u1, v1, y, h, stock, out)
	local m = WB.model(parent, name)
	RU(m, "Bounds", o, u0, v0, u1, v1, y, y + h, { color = SHELF_FRAME.color, finish = { material = PLAIN }, transparency = 1, shadow = false })
	local alongU = (u1 - u0) >= (v1 - v0)
	if alongU then
		RU(m, "End", o, u0, v0, u0 + 0.15, v1, y, y + h, SHELF_FRAME)
		RU(m, "End", o, u1 - 0.15, v0, u1, v1, y, y + h, SHELF_FRAME)
	else
		RU(m, "End", o, u0, v0, u1, v0 + 0.15, y, y + h, SHELF_FRAME)
		RU(m, "End", o, u0, v1 - 0.15, u1, v1, y, y + h, SHELF_FRAME)
	end
	local n = #stock
	local step = (h - 0.3) / n
	local a0 = if alongU then u0 + 0.2 else v0 + 0.2
	local a1 = if alongU then u1 - 0.2 else v1 - 0.2
	local edge = if alongU then (if out > 0 then v1 else v0) else (if out > 0 then u1 else u0)
	local deep = (if alongU then v1 - v0 else u1 - u0) - 0.35
	local items = WB.model(m, "Stock")
	for i = 0, n - 1 do
		local sy = y + 0.25 + i * step
		RU(m, "Shelf", o, u0, v0, u1, v1, sy, sy + 0.1, SHELF_FRAME)
		local row = stock[i + 1]
		local seg = (a1 - a0) / #row
		for j, kind in row do
			if kind then
				stockPiece(items, kind, o, alongU, a0 + (j - 0.5) * seg, edge, out, sy + 0.1, seg - 0.15, deep, step - 0.35)
			end
		end
	end
	return m
end

-- A board on a wall: TP.whiteboard, its face at (u, v) on the wall, looking (fu, fv), centred at y.
local function board(parent, name, o, u, v, y, fu, fv, w, h, title, entries)
	local c = at(o, u, v, y)
	return TP.whiteboard(parent, name, CFrame.lookAt(c, c + dirOf(o, fu, fv)), w, h, title, entries)
end

-- A restroom's two stalls (the Travel Center's, 5 deep here) on the side wall at u `wall`, their
-- fronts at u `front`: partitions 1 off the floor, pilasters, the doors standing open into each
-- stall (never colliding), a head rail; the toilets against the wall facing out, the accessible
-- stall's grab bar, a paper holder in each.
local function stalls(parent, o, wall, front, y)
	local m = WB.model(parent, "Stalls")
	local out = if front > wall then 1 else -1
	local f0 = front - out * 0.1
	local TOP = y + 6.4
	for _, v in { 36.8, 40.1, 45.4 } do
		RU(m, "Partition", o, wall, v - 0.05, front, v + 0.05, y + 1.0, TOP, STALL)
	end
	-- the fronts: the accessible stall's door 3.6 wide (41.0 to 44.6), the second's 2.5 (37.2 to 39.7)
	for _, p in { { 36.8, 37.2 }, { 39.7, 41.0 }, { 44.6, 45.4 } } do
		RU(m, "Pilaster", o, f0, p[1], front, p[2], y, TOP, STALL)
	end
	RU(m, "HeadRail", o, f0, 36.8, front, 45.4, TOP - 0.15, TOP, STALL)
	for _, d in { { 41.0, 44.6, 44.6 }, { 37.2, 39.7, 39.7 } } do -- opening, hinge
		local width = d[2] - d[1]
		local hv = d[3]
		RU(m, "StallDoor", o, front - out * width, hv - 0.15, front - out * 0.1, hv - 0.05, y + 1.0, y + 6.0, STALL_DOOR)
	end
	-- the toilets, their backs to the wall, facing out: the accessible one by its grab bar (the
	-- partition at 40.1), the second in the middle of its stall
	local tu = wall + out * (2.87 / 2 + 0.05)
	for _, tv in { 41.0, 38.45 } do lib(m, "SawyerToilet", o, tu, tv, y, out, 0, "solid") end
	local gb = lib(m, "GrabBar", o, (wall + front) / 2 - out * 0.3, 40.3, y + 2.7, 0, 1, "tiny")
	for _, pv in { { 40.15, 1 }, { 36.85, 1 } } do
		RU(m, "PaperHolder", o, wall + out * 3.0, pv[1], wall + out * 3.5, pv[1] + 0.25, y + 2.4, y + 2.8, small(rgb(60, 62, 66), Enum.Material.Metal))
	end
	return m, gb
end

-- A restroom's vanity (u0..u0+3 on the corridor wall), its mirror over it, the hand dryer beside.
local function vanity(parent, o, u0, dryerU, y)
	local m = WB.model(parent, "Vanity")
	lib(m, "SawyerVanity", o, u0 + 1.5, 30.8 + 1.03, y, 0, 1, "solid")
	RU(m, "Mirror", o, u0 + 0.2, 30.8, u0 + 2.8, 30.86, y + 4.4, y + 7.4, MIRROR)
	RU(m, "MirrorFrame", o, u0 + 0.1, 30.8, u0 + 2.9, 30.84, y + 4.3, y + 7.5, small(rgb(58, 61, 66), Enum.Material.Metal))
	RU(m, "HandDryer", o, dryerU - 0.4, 30.8, dryerU + 0.4, 31.45, y + 3.6, y + 4.6, small(rgb(214, 216, 218), Enum.Material.Metal))
	return m
end

-- (2026-12-26) Each office's words on its boards: the break room's notice board, the meeting room's
-- screen and whiteboard (a title and its lines). Office A keeps its words; office B's are Fernway
-- Property Care's (docs/world/OFFICE_PARK_FURNISHING.md, section 9). Each line 50 characters at most.
local WORDS = {
	A = {
		notices = { "NOTICES", { "Team lunch \u{2014} Thursday", "Fire drill \u{2014} Friday 10:00", "Kitchen rota on the fridge" } },
		screen = "QUARTERLY REVIEW",
		whiteboard = { "PROJECT PLAN", { "Scope \u{2014} agreed", "Budget \u{2014} in review", "Launch \u{2014} next quarter" } },
	},
	B = {
		notices = { "NOTICES", { "Van keys: sign out at reception", "Mower service: Tuesday", "Boots and vests on every site" } },
		screen = "PROPERTY CARE PLAN",
		whiteboard = { "THIS SEASON", { "Spring clean-up: all sites", "Hedges: the apartments", "New beds: Willow Crescent" } },
	},
}

-- (2026-12-26) Office B's own touches as Fernway Property Care (section 9, approved: Julie, "Yes, add
-- them"). Office A has none. They're built in their own models, Ground.Fernway and Upper.Fernway, so
-- OP.fernway() can put them into the built office without a rebuild. Everything hangs flat on a wall
-- or stands on a desk, counter or table: nothing stands on the floor, collides or casts a shadow, and
-- every approved piece stays where it is.
local TOUCHES = { B = true }
local FERN_GREEN = rgb(79, 121, 66)
-- The property map's picture: Julie's own drawing, Willow Crescent on the left, the apartments in the
-- middle and the townhomes on the right, on cream paper, 1536 x 768 (assets/wall prints/
-- FernwayPropertyMap.png; uploaded with her yes, 2026-12-27: "Yes, upload all three"). It hangs whole,
-- uncropped, at 6.2 x 3.1. Nil would leave the board with plain cork, no pins and no cards.
local PROPERTY_MAP: number? = 128610120510198
-- Its pins and name cards, placed by Interior Design on the picture (docs/world/OFFICE_PARK_FURNISHING.md
-- section 9, 2026-12-27): fractions of the picture, x from its left edge and y from its top, seen from
-- the front. A red pin on open ground in each property; the cards in the cream strip under the drawings,
-- one under each property, with no pins of their own.
local MAP_PINS: { { text: string, pin: { number }, card: { number } } } = {
	{ text = "WILLOW CRESCENT", pin = { 0.2181, 0.4948 }, card = { 0.2266, 0.9479 } }, -- on the road at the bend
	{ text = "APARTMENTS", pin = { 0.5013, 0.4844 }, card = { 0.5156, 0.9479 } }, -- on the courtyard's path
	{ text = "TOWNHOMES", pin = { 0.7799, 0.4948 }, card = { 0.7799, 0.9479 } }, -- where the walkways cross
}
local MAP_W, MAP_H = 6.2, 3.1
-- a pin: a red ball head standing 0.06 off the map on a fine steel needle
local PIN = { across = 0.14, off = 0.06, look = { color = rgb(192, 57, 43), finish = { material = Enum.Material.SmoothPlastic } } }
-- a name card: lying 0.01 off the map, its name in capitals, half the card's height, semibold
local NAME_CARD = { w = 1.3, h = 0.24, thick = 0.02, off = 0.01, color = rgb(252, 252, 250), ink = rgb(40, 44, 38) }
local SEMIBOLD = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.SemiBold)
-- (2026-12-27) Mr. Langford, Fernway's property manager, at his desk in upstairs office 2, the one whose
-- door is straight across from the stair's head (section 9; Julie: "Yes, all three"). So the screen
-- doesn't hide his face, the desk computer slides 0.9 toward the desk's end and his chair 0.4 the other
-- way, both along the desk, from the desk's middle c: nothing comes out and no walk changes.
local LANGFORD = { office = 2, computer = -1.5, chair = 0.4 }
-- The hard hats (white with a fern-green band, generated: GrindLineAssets.FernwayHardHat, one mesh for
-- all four: mesh 115055734859117, texture 81162578811779, 1.3 x 0.92 x 1.2). Julie saw the one sample
-- and approved the other three (2026-12-27: "Yes, add them"); nothing new is made for them.
local HARD_HATS = true
-- The samples board's six: the name, Roblox's own material, its colour, and the town's own surface
-- (a MaterialService variant already in the place) where it has one. (2026-12-27, Julie: "yes update
-- the colors and lets see how that looks") LeafyGrass had read as dark leaf litter, and plain Ground in
-- a bark brown as nearly black. Tried side by side on the board's wall in Studio (World, 2026-12-27):
-- - Turf is Roblox's own Grass, as the town's lawns are, a little lighter than Maplewood's 82, 122, 54
--   for the room's light. Its blades show at 1.1 studs. The town's GL_Lawn (14 studs a tile) showed
--   flat green at that size, and darker in the lawn green.
-- - Bark mulch is the town's GL_Mulch2, untinted: brown wood chips. A tint multiplies its picture and
--   darkens it; GL_Mulch, 1 and 3 have darker chips with pale streaks.
local SAMPLES = {
	{ "TURF", Enum.Material.Grass, rgb(128, 168, 80) },
	{ "BARK MULCH", Enum.Material.Ground, rgb(255, 255, 255), "GL_Mulch2" },
	{ "RIVER PEBBLES", Enum.Material.Pebble, rgb(164, 160, 150) },
	{ "PAVING SLAB", Enum.Material.Pavement, rgb(188, 184, 174) },
	{ "STONE SETTS", Enum.Material.Cobblestone, rgb(128, 126, 122) },
	{ "BRICK EDGING", Enum.Material.Brick, rgb(152, 74, 54) },
}
-- a look that never collides or casts a shadow
local function trim(look) return { color = look.color, finish = look.finish, collide = false, shadow = false } end
local CORK = small(rgb(196, 158, 112), Enum.Material.Cardboard)
local CARD_TEXT = rgb(40, 42, 46)

-- (2026-12-27) Office A as Lakewalk Realty's home-buying office (docs/world/OFFICE_PARK_FURNISHING.md
-- section 10; Julie: "Yes, all three", and "yes too all" to the home-buying plan's answers). Mr. Lockwood
-- sits at his desk in upstairs office 2, across from the stair's head. Ms. Costa's interior design
-- department is next door in office 3. A directory in the lobby says who's upstairs.
-- They're built in their own models, Ground.Lakewalk and Upper.Lakewalk, so OP.lakewalk() can put
-- them into the built office without a rebuild. As in office B, everything hangs flat on a wall or lies
-- on a desk: nothing stands on the floor, collides, casts a shadow or lights, and nothing comes out.
-- Both chairs stay empty until Gameplay seats them. Their chairs and computers take Mr. Langford's two
-- slides (LANGFORD).
local LAKEWALK = { A = true }
local LAKEWALK_OFFICES = { [2] = "Lockwood", [3] = "Costa" }
local DESK_C = { 9.05, 26.35, 43.65, 60.95 } -- the upstairs offices' desks' middles, as upperFurniture's
local LAKEWALK_BLUE = { color = rgb(63, 111, 143), finish = { material = Enum.Material.Metal }, collide = false, shadow = false } -- the name board's (ACCENT.A)
local BOARD_WHITE = { color = rgb(248, 247, 243), finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false }
-- The paints and floors on offer, the Home app's (section 10's tables), until Config/Interiors exists:
-- { name, colour } and { name, material, colour }. The floors board shows them three to a row: the
-- woods, the carpets and the marble, the tiles.
-- (2026-12-27) The paints are smooth, as Config/Interiors' PAINT_MATERIAL (Julie's yes: smooth painted walls,
-- not Plaster, which read as blotchy concrete); the 12 colours are the same.
local PAINT_FINISH = { material = Enum.Material.SmoothPlastic }
local PAINTS = {
	{ "Warm White", rgb(242, 238, 230) }, { "Cream", rgb(236, 226, 204) }, { "Greige", rgb(205, 196, 182) }, { "Stone Gray", rgb(176, 176, 172) },
	{ "Charcoal", rgb(72, 74, 78) }, { "Sage", rgb(163, 177, 148) }, { "Eucalyptus", rgb(122, 142, 124) }, { "Dusty Blue", rgb(138, 162, 182) },
	{ "Navy", rgb(46, 62, 92) }, { "Terracotta", rgb(190, 114, 84) }, { "Caramel", rgb(192, 146, 100) }, { "Blush", rgb(222, 188, 178) },
}
local FLOOR_SAMPLES = {
	{ "Light Oak", Enum.Material.WoodPlanks, rgb(196, 160, 116) },
	{ "Honey Oak", Enum.Material.WoodPlanks, rgb(176, 132, 86) },
	{ "Walnut", Enum.Material.WoodPlanks, rgb(108, 76, 54) },
	{ "Oatmeal Carpet", Enum.Material.Carpet, rgb(204, 192, 172) },
	{ "Charcoal Carpet", Enum.Material.Carpet, rgb(86, 86, 90) },
	{ "Cream Marble", Enum.Material.Marble, rgb(230, 225, 216) },
	{ "White Tile", Enum.Material.CeramicTiles, rgb(230, 228, 222) },
	{ "Warm Gray Tile", Enum.Material.CeramicTiles, rgb(196, 194, 188) },
	{ "Terracotta Tile", Enum.Material.CeramicTiles, rgb(184, 126, 94) },
}
-- The three looks on Ms. Costa's desk (section 10's looks table): the living room's and the bedroom's
-- walls, the living room's floor, and the sofa's fabric.
local LOOKS = {
	{ name = "MODERN COMFORT", walls = { "Cream", "Blush" }, floor = "Light Oak", fabric = { Enum.Material.Fabric, rgb(236, 228, 212) } },
	{ name = "URBAN LIVING", walls = { "Greige", "Navy" }, floor = "Walnut", fabric = { Enum.Material.Leather, rgb(166, 104, 58) } },
	{ name = "NATURAL RETREAT", walls = { "Sage", "Eucalyptus" }, floor = "Honey Oak", fabric = { Enum.Material.Fabric, rgb(160, 172, 146) } },
}

-- The ground floor's: the key cabinet, the fern on the counter, the property map, the crew schedule,
-- the four hard hats, the fern on the break room's table.
local function groundTouches(g, o)
	local y = FLOOR1
	local fw = WB.model(g, "Fernway")
	-- the key cabinet on the stair's wall in the lobby, beside the counter's lowered end (ending at v
	-- 42.7, short of the store door's kept-clear area at 43): an oak box open behind its glass, two
	-- rows of fern-green key tags on its back, the plate on top. Its glass isn't window work.
	local kc = WB.model(fw, "KeyCabinet", { NotWindow = true })
	local wood = trim(OAK)
	RU(kc, "Back", o, 14.9, 40.3, 15.0, 42.7, y + 3.6, y + 6.4, wood)
	RU(kc, "Side", o, 14.6, 40.3, 14.9, 40.4, y + 3.6, y + 6.4, wood)
	RU(kc, "Side", o, 14.6, 42.6, 14.9, 42.7, y + 3.6, y + 6.4, wood)
	RU(kc, "Top", o, 14.6, 40.4, 14.9, 42.6, y + 6.3, y + 6.4, wood)
	RU(kc, "Bottom", o, 14.6, 40.4, 14.9, 42.6, y + 3.6, y + 3.7, wood)
	RU(kc, "CabinetGlass", o, 14.6, 40.4, 14.63, 42.6, y + 3.7, y + 6.3, { color = GLASS.color, finish = GLASS.finish, transparency = 0.55, reflectance = 0.1, collide = false, shadow = false })
	for row = 0, 1 do
		for col = 0, 4 do
			local v0 = 40.62 + col * 0.42
			RU(kc, "KeyTag", o, 14.86, v0, 14.9, v0 + 0.18, y + 4.3 + row, y + 4.75 + row, small(FERN_GREEN))
		end
	end
	local plate = RU(kc, "Plate", o, 14.66, 40.6, 14.72, 42.4, y + 6.4, y + 6.75, trim(ACCENT[o.name]))
	boardText(plate, faceU(o, -1), "PROPERTY KEYS", WHITE_TEXT, 80, 0.06, 0.18)
	-- the fern on the reception counter's high end, between the computer and the lowered end
	urban(fw, "NaturalRetreatPottedFern", o, 11.0, 37.65, y + 3.6, -1, 0)
	-- the property map on the corridor's wall, between the stair's foot (22.8) and the first restroom
	-- door (31.2), facing the open office: an oak frame 7 x 3.8 (3.6 to 7.4 high) round cork, the map
	-- 6.2 x 3.1 in its middle (2:1), a pin and a name card for each property
	local pm = WB.model(fw, "PropertyMap")
	local my = y + 5.5 -- its middle's height
	RU(pm, "Frame", o, 23.4, 30.25, 30.4, 30.4, my + 1.75, my + 1.9, wood)
	RU(pm, "Frame", o, 23.4, 30.25, 30.4, 30.4, my - 1.9, my - 1.75, wood)
	RU(pm, "Frame", o, 23.4, 30.25, 23.55, 30.4, my - 1.75, my + 1.75, wood)
	RU(pm, "Frame", o, 30.25, 30.25, 30.4, 30.4, my - 1.75, my + 1.75, wood)
	RU(pm, "Cork", o, 23.55, 30.32, 30.25, 30.4, my - 1.75, my + 1.75, CORK)
	if PROPERTY_MAP then
		local mu, face = 26.9, 30.3 -- the map's middle (u) and its face (v), which looks toward -v
		local map = RU(pm, "Map", o, mu - MAP_W / 2, face, mu + MAP_W / 2, face + 0.02, my - MAP_H / 2, my + MAP_H / 2, small(rgb(250, 250, 248)))
		local d = Instance.new("Decal")
		d.Face = faceV(-1)
		d.Texture = "rbxassetid://" .. PROPERTY_MAP
		d.Parent = map
		-- a place on the picture, in the office's terms: seen from the front, the viewer's right is +u in
		-- office B (u runs east) and -u in office A
		local function at(f: { number }): (number, number)
			return mu + o.side * (f[1] - 0.5) * MAP_W, my + (0.5 - f[2]) * MAP_H
		end
		for _, p in MAP_PINS do
			local u, h = at(p.pin)
			local r = PIN.across / 2
			Build.part(pm, "PinHead", V(PIN.across, PIN.across, PIN.across), CFrame.new(X(o, u), h, Z(face - PIN.off - r)), {
				color = PIN.look.color,
				finish = PIN.look.finish,
				shape = Enum.PartType.Ball,
				collide = false,
				shadow = false,
			})
			RU(pm, "PinNeedle", o, u - 0.01, face - PIN.off - r, u + 0.01, face, h - 0.01, h + 0.01, small(rgb(176, 178, 182), Enum.Material.Metal))
			local cu, ch = at(p.card)
			local c = NAME_CARD
			local card = RU(pm, "NameCard", o, cu - c.w / 2, face - c.off - c.thick, cu + c.w / 2, face - c.off, ch - c.h / 2, ch + c.h / 2, small(c.color))
			local gui = boardText(card, faceV(-1), p.text, c.ink, 300, 0.05, 0.25)
			gui:FindFirstChildOfClass("TextLabel").FontFace = SEMIBOLD
		end
	end
	-- the crew schedule on the corridor's wall, between the second restroom door (49.5) and the break
	-- room's (56.5), facing the open office: a whiteboard 6 x 3.5, 3.85 to 7.35 high
	board(fw, "CrewSchedule", o, 52.9, 30.4, y + 5.6, 0, -1, 6, 3.5, "CREW SCHEDULE", {
		"Crew 1: Willow Crescent lawns", "Crew 2: Apartment grounds", "Crew 3: Townhome beds and leaves",
	})
	-- a hard hat on one desk in each group: the back row's far end, past its second computer (pu + 7.5),
	-- as the sample stood; "tiny": it doesn't collide, touch or cast a shadow, and nothing moves for it
	if HARD_HATS then
		for _, pu in { 5, 21, 37, 53 } do lib(fw, "FernwayHardHat", o, pu + 9.3, 11.9, y + 3.0, 1, 0, "tiny") end
	end
	-- the fern in the middle of the break room's table for eight (Gameplay may move or drop it for a
	-- table-wiping task)
	urban(fw, "NaturalRetreatPottedFern", o, 61.2, 40.9, y + 2.5, 0, 1)
	return fw
end

-- The upper floor's: the samples board on the meeting room's corridor wall, beside the picture over
-- the table (u 46.4 to 50.4, 3.6 to 6.6 high, facing into the room): six real samples a grounds
-- company shows its clients, two rows of three, each 1.1 square over its name card (13 parts).
local function upperTouches(up, o)
	local y = FLOOR2
	local fw = WB.model(up, "Fernway")
	local sb = WB.model(fw, "SamplesBoard")
	RU(sb, "Backing", o, 46.4, 30.8, 50.4, 30.9, y + 3.6, y + 6.6, trim(OAK))
	for i, s in SAMPLES do
		local col, row = (i - 1) % 3, (i - 1) // 3
		local u0 = 46.575 + col * 1.275
		local top = y + 6.5 - row * 1.46
		RU(sb, "Sample", o, u0, 30.9, u0 + 1.1, 31.0, top - 1.1, top, { color = s[3], finish = { material = s[2], variant = s[4] }, collide = false, shadow = false })
		local card = RU(sb, "NameCard", o, u0, 30.9, u0 + 1.1, 30.93, top - 1.36, top - 1.14, small(rgb(250, 250, 246)))
		boardText(card, faceV(1), s[1], CARD_TEXT, 100, 0.04, 0.14)
	end
	-- (2026-12-27) Mr. Langford's office, office 2 (its desk's middle c = 26.35, the top u 23.85 to 28.85 x
	-- v 7.6 to 10.4, 3.0 high), set up as section 9 has it: his name by the door, Julie's map open on the
	-- desk and turned to the visitors, two rolled plans past the clock, a small fern in front of the moved
	-- screen. Nothing on the desk stands taller than 1.0, so none hides him (he sits facing the door).
	local lf = WB.model(fw, "Langford")
	local desktop = y + 3.0
	-- the plate beside the door (u 24.35 to 28.35, open into the office), flat on the corridor's side of
	-- the offices' wall (v 24.4), facing the corridor and the stair's head: fern green, white letters
	local plate = RU(lf, "NamePlate", o, 28.75, 24.4, 30.15, 24.45, y + 4.8, y + 5.6, small(FERN_GREEN))
	for _, t in { { "MR. LANGFORD", 0.35, 0.36, SANS }, { "PROPERTY MANAGER", 0.72, 0.2, SEMIBOLD } } do
		local label = boardText(plate, faceV(1), t[1], WHITE_TEXT, 150, 0.06, 0.14):FindFirstChildOfClass("TextLabel")
		label.Position, label.Size, label.FontFace = UDim2.fromScale(0.5, t[2]), UDim2.fromScale(0.88, t[3]), t[4]
	end
	-- the site plan: Julie's map printed small on a sheet 1.6 x 0.8, lying open in front of him with its top
	-- toward him, so it reads from the visitors' side (the picture on the sheet's front face, turned up)
	local toward = dirOf(o, 0, -1)
	local sheet = Build.part(lf, "SitePlan", V(1.6, 0.8, 0.01), CFrame.fromMatrix(at(o, 26.75, 9.9, desktop + 0.005), toward:Cross(V(0, -1, 0)), toward, V(0, -1, 0)), {
		color = rgb(250, 250, 248),
		finish = { material = Enum.Material.SmoothPlastic },
		collide = false,
		shadow = false,
	})
	if PROPERTY_MAP then
		local d = Instance.new("Decal")
		d.Face = Enum.NormalId.Front
		d.Texture = "rbxassetid://" .. PROPERTY_MAP
		d.Parent = sheet
	end
	-- two rolled plans of cream paper, 1.4 long and 0.18 across, lying side by side along v past the clock
	-- (u 28.35 to 28.75 x v 8.95 to 10.35)
	for _, u in { 28.45, 28.65 } do
		Build.part(lf, "RolledPlan", V(1.4, 0.18, 0.18), CFrame.new(at(o, u, 9.65, desktop + 0.09)) * CFrame.Angles(0, math.pi / 2, 0), {
			color = rgb(238, 230, 206),
			finish = { material = Enum.Material.SmoothPlastic },
			shape = Enum.PartType.Cylinder,
			collide = false,
			shadow = false,
		})
	end
	-- the home catalog's potted fern at 0.6 of its size (1.0 x 1.0 x 1.0), on the visitors' side of the
	-- screen's end, in front of the moved screen
	urban(lf, "NaturalRetreatPottedFern", o, 24.5, 9.85, desktop, 0, 1, nil, 0.6)
	return fw
end

-- (2026-12-27) Slides one of Mr. Langford's pieces along his desk in a built office (OP.fernway): the
-- model named `kind` whose middle is at (c + from, v) moves to (c + to, v). One already there stays.
local function slideAlong(office, o, kind, c, v, from, to)
	if not office then return kind .. ": no office, left alone" end
	local was, now = at(o, c + from, v, 0), at(o, c + to, v, 0)
	for _, m in office:GetChildren() do
		if m:IsA("Model") and m.Name == kind then
			local p = m:GetBoundingBox().Position
			local flat = V(p.X, 0, p.Z)
			if (flat - now).Magnitude < 0.1 then return kind .. ": already in its place" end
			if (flat - was).Magnitude < 0.1 then
				m:PivotTo(m:GetPivot() + (now - was))
				return string.format("%s: slid %.1f along the desk", kind, to - from)
			end
		end
	end
	return kind .. ": not found in its old place, left alone"
end

-- (2026-12-27) Lakewalk Realty's touches (LAKEWALK). A label in a SurfaceGui, its middle at (fx, fy) of
-- the face (from the face's left and top, as seen from the front), w x h of it. `max` caps its letters'
-- size in pixels, so a row of names reads at one size (a long name still shrinks to fit its box).
local function capText(label, max)
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize = max
	cap.Parent = label
	return label
end
local function faceLabel(gui, text, fx, fy, w, h, font, color, max)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(fx, fy)
	label.Size = UDim2.fromScale(w, h)
	label.FontFace = font
	label.TextScaled = true
	label.Text = text
	label.TextColor3 = color
	label.Parent = gui
	if max then capText(label, max) end
	return label
end

-- A name plate flat on the corridor's side of the offices' wall (v 24.4), facing the corridor: Lakewalk
-- blue, two lines of white letters (the name or department over the other).
local function lakewalkPlate(parent, o, u0, u1, y, top, bottom)
	local plate = RU(parent, "NamePlate", o, u0, 24.4, u1, 24.45, y + 4.8, y + 5.6, LAKEWALK_BLUE)
	for _, t in { { top, 0.35, 0.36, SANS }, { bottom, 0.72, 0.2, SEMIBOLD } } do
		local label = boardText(plate, faceV(1), t[1], WHITE_TEXT, 150, 0.06, 0.14):FindFirstChildOfClass("TextLabel")
		label.Position, label.Size, label.FontFace = UDim2.fromScale(0.5, t[2]), UDim2.fromScale(0.88, t[3]), t[4]
	end
	return plate
end

-- A white sample board flat on a partition: its face on the wall at u `wall`, standing out toward
-- `dir` (1 or -1 along u), over v0..v1 and y0..y1. Its title along the top, and `cols` columns of
-- samples (w along the wall x h high), each named beneath. The names go in the board's own SurfaceGui,
-- and the samples run in reading order from the viewer's left.
local function sampleBoard(parent, name, o, wall, dir, v0, v1, y0, y1, title, items, cols, w, h, look)
	local m = WB.model(parent, name)
	local out = wall + dir * 0.1
	local board = RU(m, "Board", o, math.min(wall, out), v0, math.max(wall, out), v1, y0, y1, BOARD_WHITE)
	local face = faceU(o, dir)
	local gui = boardText(board, face, title, CARD_TEXT, 150, 0.1, 0)
	local heading = gui:FindFirstChildOfClass("TextLabel")
	local H = y1 - y0
	heading.Position, heading.Size = UDim2.fromScale(0.5, 0.32 / H), UDim2.fromScale(0.8, 0.4 / H)
	-- the viewer's right along v: the face looks along n, so its right is (-n) x up
	local n = dirOf(o, dir, 0)
	local right = (-n):Cross(V(0, 1, 0))
	local s = if right:Dot(dirOf(o, 0, 1)) > 0 then 1 else -1
	local W = v1 - v0
	local gap = (W - cols * w) / (cols + 1)
	for i, it in items do
		local col, row = (i - 1) % cols, (i - 1) // cols
		local fx = (gap + w / 2 + col * (w + gap)) / W
		local v = (v0 + v1) / 2 + (fx - 0.5) * W * s
		local top = y1 - 0.65 - row * (h + 0.45)
		RU(m, "Sample", o, out, v - w / 2, out + dir * 0.02, v + w / 2, top - h, top, look(it))
		faceLabel(gui, it[1], fx, (y1 - (top - h - 0.15)) / H, (w + gap * 0.8) / W, 0.22 / H, SEMIBOLD, CARD_TEXT, 26)
	end
	return m
end

-- A look board lying on a desk, turned to the visitors (its top toward the sitter): white, 1.4 x 0.9,
-- 0.06 with its samples, the look's name along its top, then four samples 0.6 x 0.3: the living room's
-- and the bedroom's walls over the living room's floor and the sofa's fabric (section 10).
-- (2026-12-27, in Studio) Section 10 drew it 1.0 deep, but the moved screen's foot reaches v 9.46, not
-- 9.0, and the desk ends at 10.4: 0.9 is what fits between them, everything on it in the same proportions.
local LOOK_DEPTH = 0.9
local function lookBoard(parent, o, look, u, v, desktop)
	local m = WB.model(parent, "Look" .. (string.gsub(look.name, "%s", "")))
	local toward = dirOf(o, 0, -1)
	local board = Build.part(m, "Board", V(1.4, LOOK_DEPTH, 0.05), CFrame.fromMatrix(at(o, u, v, desktop + 0.025), toward:Cross(V(0, -1, 0)), toward, V(0, -1, 0)), BOARD_WHITE)
	local gui = boardText(board, Enum.NormalId.Front, look.name, CARD_TEXT, 200, 0.05, 0)
	local heading = gui:FindFirstChildOfClass("TextLabel")
	heading.Position, heading.Size = UDim2.fromScale(0.5, 0.115), UDim2.fromScale(0.9, 0.17)
	capText(heading, 26) -- the three names at one size
	-- the viewer's right on the board is its -X; along u that is s
	local s = if (-board.CFrame.RightVector):Dot(dirOf(o, 1, 0)) > 0 then 1 else -1
	local paint, floor = {}, {}
	for _, p in PAINTS do paint[p[1]] = p[2] end
	for _, f in FLOOR_SAMPLES do floor[f[1]] = f end
	local looks = {
		{ { color = paint[look.walls[1]], finish = PAINT_FINISH }, -1, 0.4 },
		{ { color = paint[look.walls[2]], finish = PAINT_FINISH }, 1, 0.4 },
		{ { color = floor[look.floor][3], finish = { material = floor[look.floor][2] } }, -1, 0.77 },
		{ { color = look.fabric[2], finish = { material = look.fabric[1] } }, 1, 0.77 },
	}
	for _, q in looks do
		local su = u + q[2] * s * 0.333
		local sv = v + (q[3] - 0.5) * LOOK_DEPTH
		local lk = q[1]
		lk.collide, lk.shadow = false, false
		RU(m, "Sample", o, su - 0.3, sv - 0.15, su + 0.3, sv + 0.15, desktop + 0.05, desktop + 0.06, lk)
	end
	return m
end

-- One of Julie's Lakewalk pictures at a fifth of its wall size (the frame and picture already in the
-- place: nothing new is made), standing on a desk facing (0, fv), leaning back 12 degrees on its back
-- bottom edge, held by a thin black strut from its back to the desk.
local function deskPhoto(parent, o, kind, u, v, desktop, fv)
	local p = urban(parent, kind, o, u, v, desktop, 0, fv, nil, 0.2)
	if not p then return nil end
	local f = dirOf(o, 0, fv)
	local edge = at(o, u, v, desktop) - f * (p.Size.Z / 2)
	local lean = math.rad(12)
	p.CFrame = CFrame.new(edge) * CFrame.fromAxisAngle(f:Cross(V(0, 1, 0)), lean) * CFrame.new(-edge) * p.CFrame
	local h = p.Size.Y
	local up = V(0, math.cos(lean), 0) - f * math.sin(lean)
	local top = edge + up * (0.55 * h) - f * 0.008
	local foot = edge - f * (0.45 * h) + V(0, 0.006, 0)
	local mid = (top + foot) / 2
	Build.part(parent, "PhotoStrut", V(0.03, 0.012, (top - foot).Magnitude), CFrame.lookAt(mid, top), { color = rgb(30, 30, 32), finish = { material = Enum.Material.SmoothPlastic }, collide = false, shadow = false })
	return p
end

-- (2026-12-27) The floor plan on Mr. Lockwood's desk: block A's flat, the first home he offers, drawn on a
-- white sheet 1.6 x 0.9 by one SurfaceGui, as section 10's "For World's builder" has it. It's drawn from
-- Residential's list of rooms (HomePlans.PLANS.AP1), so it always matches the flat and the phone's plan.
-- - Which way up: as seen from the courtyard, from above. The back of the flat is at the top, the balcony
--   along the bottom. The plan's x runs across, its z down; the flat and its balcony fill the left half.
-- - The walls draw themselves: the flat's outline in ink, each room's floor over it in the floor colour.
--   What still shows is the walls, with their doorways open.
-- - Then the windows through the outside walls, the kitchen run and the bath, the balcony with a thin
--   ink edge, and the rooms' names.
-- - On the right half, the building's name, the home's and Lakewalk Realty's.
-- No picture and no upload.
local PLAN = {
	ink = rgb(40, 44, 38), floor = rgb(237, 224, 205), glass = rgb(190, 214, 230), set = rgb(214, 210, 202), balcony = rgb(226, 226, 222),
	margin = 0.05, scale = 0.80 / 42.68, -- the sheet's studs a stud of the flat (the flat's 37 and the balcony's 5.68 in 0.8)
	sets = { Kitchen = true, Bath = true },
	-- the rooms' names: section 10's places for the living room's three parts (its lx, lz), the rest
	-- centred in their room's largest rectangle
	named = { { "LIVING", 1, 23, 1, 15.6 }, { "KITCHEN", 26, 32, 4, 14 }, { "DINING", 23.6, 36, 21.4, 36 } },
	rooms = { Bedroom1 = "BEDROOM", Bathroom = "BATH", Hall = "HALL", Balcony = "BALCONY" },
	nameHeight = 0.035,
	lines = { { "LINDEN COURT APARTMENTS", 0.41, 0.05 }, { "1-BEDROOM CONDO", 0.505, 0.04 }, { "LAKEWALK REALTY", 0.59, 0.03, rgb(63, 111, 143) } },
}
local function floorPlan(parent, o, u, v, desktop)
	local okHP, HomePlans = pcall(require, script.Parent:FindFirstChild("HomePlans"))
	local plan = okHP and type(HomePlans) == "table" and HomePlans.PLANS and HomePlans.PLANS.AP1
	if not plan then
		warn("[OfficePark] no HomePlans.PLANS.AP1 beside the builder: the floor plan sheet is left out")
		return nil
	end
	local toward = dirOf(o, 0, -1)
	local sheet = Build.part(parent, "FloorPlan", V(1.6, 0.9, 0.01), CFrame.fromMatrix(at(o, u, v, desktop + 0.005), toward:Cross(V(0, -1, 0)), toward, V(0, -1, 0)), {
		color = rgb(250, 250, 248),
		finish = { material = Enum.Material.SmoothPlastic },
		collide = false,
		shadow = false,
	})
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front -- turned up, its top toward him, so it reads from the visitors' side
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 400
	gui.LightInfluence = 0.8
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = sheet
	local W2, D2, s, m = plan.width / 2, plan.depth / 2, PLAN.scale, PLAN.margin
	-- the plan's x across from the sheet's left, its z down from the top (the flat's back wall at the top),
	-- each edge on a whole pixel of the sheet: two floors that meet share one edge, so no seam shows
	local function px(a, mid) return math.floor((m + (a + mid) * s) * gui.PixelsPerStud + 0.5) end
	local function box(name, x0, x1, z0, z1, color, z)
		local f = Instance.new("Frame")
		f.Name = name
		f.BorderSizePixel = 0
		f.BackgroundColor3 = color
		f.Position = UDim2.fromOffset(px(x0, W2), px(z0, D2))
		f.Size = UDim2.fromOffset(px(x1, W2) - px(x0, W2), px(z1, D2) - px(z0, D2))
		f.ZIndex = z
		f.Parent = gui
		return f
	end
	local function name(text, x0, x1, z0, z1)
		local fx = (m + ((x0 + x1) / 2 + W2) * s) / 1.6
		local fy = (m + ((z0 + z1) / 2 + D2) * s) / 0.9
		faceLabel(gui, text, fx, fy, (x1 - x0) * s / 1.6, PLAN.nameHeight / 0.9, SEMIBOLD, PLAN.ink).ZIndex = 5
	end
	box("Outline", -W2, W2, -D2, D2, PLAN.ink, 1)
	for _, room in plan.rooms do
		local outdoor = room.height == 0
		local floor
		for _, sf in room.surfaces do
			if sf.group == "Floor" then floor = sf end
		end
		for _, r in (floor and floor.rects) or room.rects do
			if outdoor then
				local e = 0.3 -- the balcony's edge, in the flat's studs
				box("BalconyEdge", r.x0, r.x1, r.z0, r.z1, PLAN.ink, 1)
				box("Balcony", r.x0 + e, r.x1 - e, r.z0, r.z1 - e, PLAN.balcony, 2)
			else
				box("Floor", r.x0, r.x1, r.z0, r.z1, PLAN.floor, 2)
			end
		end
		-- each window a strip through its outside wall (it faces into the room, so the wall is behind it)
		for _, w in room.windows do
			if w.faceZ ~= 0 then
				local z1 = w.z - w.faceZ * (D2 - math.abs(w.z))
				box("Window", w.x - w.width / 2, w.x + w.width / 2, math.min(w.z, z1), math.max(w.z, z1), PLAN.glass, 3)
			else
				local x1 = w.x - w.faceX * (W2 - math.abs(w.x))
				box("Window", math.min(w.x, x1), math.max(w.x, x1), w.z - w.width / 2, w.z + w.width / 2, PLAN.glass, 3)
			end
		end
		for _, p in room.sets do
			if PLAN.sets[p.kind] then box(p.kind, p.x - p.w / 2, p.x + p.w / 2, p.z - p.d / 2, p.z + p.d / 2, PLAN.set, 3) end
		end
		local label = PLAN.rooms[room.id]
		if label then
			local big, area = nil, 0
			for _, r in room.rects do
				local a = (r.x1 - r.x0) * (r.z1 - r.z0)
				if a > area then big, area = r, a end
			end
			name(label, big.x0, big.x1, big.z0, big.z1)
		end
	end
	-- section 10's three places, in the drawings' lx (= x + W/2) and lz (= D/2 - z)
	for _, n in PLAN.named do
		name(n[1], n[2] - W2, n[3] - W2, D2 - n[5], D2 - n[4])
	end
	for _, l in PLAN.lines do
		faceLabel(gui, l[1], 0.75, l[2], 0.45, l[3] / 0.9, SANS, l[4] or PLAN.ink).ZIndex = 5
	end
	return sheet
end

-- The ground floor's: the directory on the lobby's wall beside the reception's lowered end, facing the
-- lobby, where players come in (in office B this place has Fernway's key cabinet).
local function lakewalkGround(g, o)
	local y = FLOOR1
	local lw = WB.model(g, "Lakewalk")
	local d = RU(lw, "Directory", o, 14.9, 40.3, 15.0, 42.7, y + 4.2, y + 5.8, LAKEWALK_BLUE)
	local gui = boardText(d, faceU(o, -1), "UPSTAIRS", WHITE_TEXT, 150, 0.06, 0)
	local heading = gui:FindFirstChildOfClass("TextLabel")
	heading.Position, heading.Size = UDim2.fromScale(0.5, 0.23), UDim2.fromScale(0.86, 0.24)
	faceLabel(gui, "MR. LOCKWOOD, REALTOR", 0.5, 0.56, 0.88, 0.16, SEMIBOLD, WHITE_TEXT)
	faceLabel(gui, "MS. COSTA, INTERIOR DESIGN", 0.5, 0.78, 0.88, 0.16, SEMIBOLD, WHITE_TEXT)
	return lw
end

-- The upper floor's: Mr. Lockwood's office 2 and Ms. Costa's design department in office 3 (section 10).
local function lakewalkUpper(up, o)
	local y = FLOOR2
	local desktop = y + 3.0
	local lw = WB.model(up, "Lakewalk")
	-- Mr. Lockwood (office 2, c = 26.35; the desk top u 23.85 to 28.85 x v 7.6 to 10.4): his name by the
	-- door, block A's floor plan open in front of him, the keys in a tray at the clock's end on the
	-- visitors' side, two home photos at the moved screen's end, facing the visitors. Nothing on the desk
	-- stands taller than 0.8, so none hides him.
	local lk = WB.model(lw, "Lockwood")
	lakewalkPlate(lk, o, 28.75, 30.15, y, "MR. LOCKWOOD", "REALTOR")
	floorPlan(lk, o, 26.75, 9.9, desktop) -- u 25.95 to 27.55 x v 9.45 to 10.35
	local tray = WB.model(lk, "KeyTray")
	local t0 = desktop + 0.03
	RU(tray, "Tray", o, 27.75, 9.65, 28.45, 10.1, desktop, t0, trim(WALNUT))
	for _, r in { { 27.75, 9.65, 28.45, 9.68 }, { 27.75, 10.07, 28.45, 10.1 }, { 27.75, 9.68, 27.78, 10.07 }, { 28.42, 9.68, 28.45, 10.07 } } do
		RU(tray, "Rim", o, r[1], r[2], r[3], r[4], t0, t0 + 0.04, trim(WALNUT))
	end
	local BRASS = { color = rgb(181, 151, 90), finish = { material = Enum.Material.Metal }, collide = false, shadow = false }
	local STEEL = { color = rgb(170, 174, 178), finish = { material = Enum.Material.Metal }, collide = false, shadow = false }
	local alongU, alongV = dirOf(o, 1, 0), dirOf(o, 0, 1)
	-- the ring, and two keys lying from it toward the tray's far end, a little splayed
	Build.part(tray, "KeyRing", V(0.015, 0.12, 0.12), CFrame.new(at(o, 28.07, 9.93, t0 + 0.0075)) * CFrame.Angles(0, 0, math.pi / 2), { color = STEEL.color, finish = STEEL.finish, shape = Enum.PartType.Cylinder, collide = false, shadow = false })
	for _, k in { { 9.89, 8 }, { 9.97, -8 } } do
		local c = at(o, 28.24, k[1], t0 + 0.01)
		local dir = (alongU * math.cos(math.rad(k[2])) + alongV * math.sin(math.rad(k[2]))).Unit
		Build.part(tray, "Key", V(0.07, 0.02, 0.3), CFrame.lookAt(c, c + dir), BRASS)
	end
	-- the fob, by the ring: a little flat house in Lakewalk blue, 0.2 x 0.22, its roof toward him, so it
	-- stands upright for the visitors. The walls a square 0.2 x 0.12; the roof a square turned on its
	-- corner, its lower half hidden in the walls, its point 0.1 over the eaves (v 9.88); clear of the ring's
	-- edge (u 28.01), as the two lie at one height
	RU(tray, "Fob", o, 27.8, 9.88, 28.0, 10.0, t0, t0 + 0.015, LAKEWALK_BLUE)
	Build.part(tray, "FobRoof", V(0.1414, 0.014, 0.1414), CFrame.new(at(o, 27.9, 9.88, t0 + 0.007)) * CFrame.Angles(0, math.pi / 4, 0), LAKEWALK_BLUE)
	deskPhoto(lk, o, "LakewalkHomesPrint", 24.4, 9.85, desktop, 1)
	deskPhoto(lk, o, "LakewalkNeighborhoodPrint", 25.35, 9.85, desktop, 1)
	-- Ms. Costa (office 3, c = 43.65; the desk top u 41.15 to 46.15): her department's name by the door,
	-- the three look boards across the desk's visitor half, the paints on the partition toward office 4
	-- (its face u 52.1) beside the visitors' chairs, the floors on the one toward Mr. Lockwood's office
	-- (its face u 35.2), 0.9 short of the bookshelf. The look boards lie at v 9.48 to 10.38, clear of the
	-- moved screen's foot (v 8.91 to 9.46 under the first) and inside the desk's edge (10.4).
	local cs = WB.model(lw, "Costa")
	lakewalkPlate(cs, o, 39.85, 41.45, y, "INTERIOR DESIGN", "MS. COSTA")
	for i, look in LOOKS do
		lookBoard(cs, o, look, 42.05 + (i - 1) * 1.6, 9.93, desktop)
	end
	sampleBoard(cs, "PaintColors", o, 52.1, -1, 10.2, 15.2, y + 3.0, y + 7.2, "PAINT COLORS", PAINTS, 4, 0.9, 0.7, function(it)
		return { color = it[2], finish = PAINT_FINISH, collide = false, shadow = false }
	end)
	sampleBoard(cs, "Floors", o, 35.2, 1, 8.8, 13.5, y + 3.0, y + 7.4, "FLOORS", FLOOR_SAMPLES, 3, 1.2, 0.8, function(it)
		return { color = it[3], finish = { material = it[2] }, collide = false, shadow = false }
	end)
	return lw
end

local function groundFurniture(m, o)
	local y = FLOOR1
	local g = WB.model(m, "Ground")
	-- the open office: four groups of four desks back to back, a low screen between, a chair and a
	-- computer at each desk
	local oo = WB.model(g, "OpenOffice")
	for i, pu in { 5, 21, 37, 53 } do
		local grp = WB.model(oo, "DeskGroup" .. i)
		desk(grp, "FrontRow", o, pu, 7.6, pu + 10, 10.2, y, 3.0, { pu + 0.4, pu + 5, pu + 9.6 })
		desk(grp, "BackRow", o, pu, 10.2, pu + 10, 12.8, y, 3.0, { pu + 0.4, pu + 5, pu + 9.6 })
		RU(grp, "Screen", o, pu + 0.2, 10.15, pu + 9.8, 10.25, y + 3.0, y + 4.2, DESK_SCREEN)
		for _, cu in { pu + 2.5, pu + 7.5 } do
			lib(grp, "CateringConferenceChair", o, cu, 6.4, y, 0, 1, "soft")
			lib(grp, "CateringConferenceChair", o, cu, 14.0, y, 0, -1, "soft")
			computer(grp, o, cu, 9.2, y + 3.0, 0, -1)
			computer(grp, o, cu, 11.2, y + 3.0, 0, 1)
		end
	end
	-- the lobby: the reception counter with its lowered end toward the entrance, the receptionist's
	-- chair and computer, the office's name board on the stair's wall behind, a plant
	local lb = WB.model(g, "Lobby")
	counter(lb, "Reception", o, 10, 33, 12, 38.6, y, 3.6, WALNUT)
	counter(lb, "ReceptionLow", o, 10, 38.6, 12, 40, y, 2.8, WALNUT)
	lib(lb, "CateringConferenceChair", o, 13.4, 36.5, y, -1, 0, "soft")
	computer(lb, o, 11.2, 35.2, y + 3.6, 1, 0)
	local nb = RU(lb, "NameBoard", o, 14.8, 33, 15, 40, y + 5.0, y + 8.0, ACCENT[o.name])
	boardText(nb, faceU(o, -1), o.title, WHITE_TEXT, 40, 0.12, 0.24)
	lib(lb, "HousePlant", o, 13.85, 31.9, y, 0, 1, "soft")
	-- the restrooms: two stalls on each side wall, the vanity by the door, the walls tiled 4.4 high
	local rr = WB.model(g, "Restrooms")
	for k, r in { { wall = 31, front = 36, van = 37.5, dryer = 36.6, side = { 31, 40.5 }, corridor = { 35.2, 40.5 } }, { wall = 50.2, front = 45.2, van = 40.7, dryer = 44.6, side = { 40.7, 50.2 }, corridor = { 40.7, 45.5 } } } do
		local room = WB.model(rr, "Restroom" .. k)
		stalls(room, o, r.wall, r.front, y)
		vanity(room, o, r.van, r.dryer, y)
		local tiles = WB.model(room, "WallTile")
		for _, su in r.side do
			local inward = if su == r.side[1] then 1 else -1
			RU(tiles, "Tile", o, su, 30.8, su + inward * 0.03, 49.4, y, y + 4.4, WALL_TILE)
		end
		RU(tiles, "Tile", o, r.corridor[1], 30.8, r.corridor[2], 30.83, y, y + 4.4, WALL_TILE)
	end
	-- the break room: the kitchenette on the inside wall (the fridge under its 33 end, the sink, the
	-- brewer and the microwave toward the 45 end, wall cabinets over it, a tiled splashback), the
	-- table for eight on three bases, eight chairs, a plant, the notice board
	local br = WB.model(g, "BreakRoom")
	local kt = WB.model(br, "Kitchenette")
	RU(kt, "Kick", o, 50.6, 35.0, 53.05, 45.25, y, y + 0.4, PANEL)
	RU(kt, "Body", o, 50.6, 35.0, 53.2, 45.4, y + 0.4, y + 3.1, CABINET)
	RU(kt, "Top", o, 50.6, 33.0, 53.3, 45.5, y + 3.1, y + 3.3, QUARTZ)
	RU(kt, "FridgeBay", o, 50.6, 33.0, 50.8, 35.0, y, y + 3.1, CABINET)
	lib(kt, "CateringMiniFridge", o, 53.1 - 0.85, 34.0, y, 1, 0, "solid")
	RU(kt, "Basin", o, 51.3, 37.9, 52.8, 39.7, y + 3.25, y + 3.31, { color = rgb(150, 154, 158), finish = F.Metal, collide = false, shadow = false })
	lib(kt, "TradeFaucet", o, 51.0, 38.8, y + 3.3, 1, 0, "tiny")
	lib(kt, "TCCoffeeBrewer", o, 51.6, 41.6, y + 3.3, 1, 0, "tiny")
	lib(kt, "CateringMicrowave", o, 51.4, 43.9, y + 3.3, 1, 0, "tiny")
	RU(kt, "WallCabinets", o, 50.6, 33.0, 51.8, 45.4, y + 6.2, y + 8.6, CABINET)
	RU(kt, "Splashback", o, 50.6, 33.0, 50.63, 45.4, y + 3.3, y + 6.2, WALL_TILE)
	local tb = WB.model(br, "Table")
	RU(tb, "Top", o, 57.2, 39.4, 65.2, 42.4, y + 2.35, y + 2.5, OAK)
	for _, bu in { 58.4, 61.2, 64.0 } do
		RU(tb, "Column", o, bu - 0.2, 40.7, bu + 0.2, 41.1, y + 0.1, y + 2.35, PANEL)
		RU(tb, "Foot", o, bu - 0.8, 40.1, bu + 0.8, 41.7, y, y + 0.1, PANEL)
	end
	for _, cu in { 58.2, 60.2, 62.2, 64.2 } do
		lib(br, "EventBanquetChair", o, cu, 38.4, y, 0, 1, "soft")
		lib(br, "EventBanquetChair", o, cu, 43.4, y, 0, -1, "soft")
	end
	lib(br, "HousePlant", o, 51.9, 31.9, y, 1, 0, "soft")
	local words = WORDS[o.name]
	board(br, "NoticeBoard", o, 63.5, 30.8, y + 6.0, 0, 1, 3.8, 3.0, words.notices[1], words.notices[2])
	-- the cleaning store: the shelving under the landing, the mop sink and bucket beside the cart's
	-- place (Gameplay's, kept clear: 27.6 to 30.6 x 30.8 to 34.8)
	local cs = WB.model(g, "CleaningStore")
	shelving(cs, "Shelving", o, 15.4, 42.4, 22.8, 43.6, y, 5.4, CLEANING, 1)
	RU(cs, "MopSink", o, 28.6, 34.9, 30.6, 36.7, y, y + 1.6, STEEL)
	RU(cs, "MopBucket", o, 27.3, 35.2, 28.5, 36.4, y, y + 1.3, BUCKET)
	-- (2026-12-25, a small addition for the bare walls) framed prints from the home catalog: the
	-- skyline on the corridor's wall between the restroom doors, seen from the open office and the
	-- lobby; the botanical print over the break room's plant, on its corridor wall, its bottom at 4.6
	-- so the plant's leaves (4.5 high in Interior Design's plan) stay under it, and toward the corner
	-- so the open door doesn't hide it from the table (at 53.6 its edge was behind the leaf)
	-- (which print hangs where: WALL_ART)
	local pics = WB.model(g, "Pictures")
	hangArt(pics, o, "corridor")
	hangArt(pics, o, "breakRoom")
	if TOUCHES[o.name] then groundTouches(g, o) end
	if LAKEWALK[o.name] then lakewalkGround(g, o) end
	return g
end

local function upperFurniture(m, o)
	local y = FLOOR2
	local up = WB.model(m, "Upper")
	-- the four offices: a desk facing the door, the sitter's chair and two for visitors, a computer and
	-- a desk clock, a bookshelf on a partition, an armchair in the corner by the door, a print over it
	local SHELF_U = { 15.9, 17.9, 35.2, 52.5 }
	local SHELF_FACE = { -1, 1, 1, 1 }
	for i, c in { 9.05, 26.35, 43.65, 60.95 } do
		local of = WB.model(up, "Office" .. i)
		-- (2026-12-27) office B's office 2 is Mr. Langford's: his chair and the computer slid along the desk.
		-- Office A's offices 2 and 3 are Mr. Lockwood's and Ms. Costa's, with the same two slides (section 10)
		local his = TOUCHES[o.name] and i == LANGFORD.office or LAKEWALK[o.name] and LAKEWALK_OFFICES[i] ~= nil
		desk(of, "Desk", o, c - 2.5, 7.6, c + 2.5, 10.4, y, 3.0, { c - 2.2, c + 2.2 })
		lib(of, "CateringConferenceChair", o, c + (if his then LANGFORD.chair else 0), 6.2, y, 0, 1, "soft")
		lib(of, "CateringConferenceChair", o, c - 1.5, 11.8, y, 0, -1, "soft")
		lib(of, "CateringConferenceChair", o, c + 1.5, 11.8, y, 0, -1, "soft")
		computer(of, o, c + (if his then LANGFORD.computer else -0.6), 8.7, y + 3.0, 0, -1)
		-- the desk clock on the front corner at the sitter's left, turned to the sitter, clear of the
		-- screen (2026-12-25: at the back corner it stood against the screen's side)
		urban(of, "UrbanLivingTableClock", o, c + 1.9, 8.3, y + 3.0, -1.9, -2.1)
		urban(of, "UrbanLivingBookshelf", o, SHELF_U[i] + 0.8, 16.6, y, SHELF_FACE[i], 0, true)
		local au, av = ARM_U[i] + 2.6, 21.4
		local toward = V(c - au, 0, 12 - av).Unit
		urban(of, "UrbanLivingArmchair", o, au, av, y, toward.X, toward.Z, true)
		hangArt(of, o, "office" .. i)
	end
	-- the upper hall: two armchairs and a side table by the stair's glass, looking out over the walk
	local hall = WB.model(up, "UpperHall")
	urban(hall, "UrbanLivingArmchair", o, 12.4, 34.8, y, -1, 0, true)
	urban(hall, "UrbanLivingSideTable", o, 13.7, 38.7, y, -1, 0, true)
	urban(hall, "UrbanLivingArmchair", o, 12.4, 42.6, y, -1, 0, true)
	-- the meeting room: the table for ten on two dark bases, ten chairs, the rug under them, the
	-- screen on the stair's wall, the whiteboard on the partition, a plant
	local mr = WB.model(up, "MeetingRoom")
	urban(mr, "UrbanLivingRug", o, 43.5, 39.9, y, 0, 1)
	RU(mr, "TableTop", o, 38.5, 38.1, 48.5, 42.1, y + 2.8, y + 3.0, OAK)
	for _, bu in { 41, 46 } do RU(mr, "TableBase", o, bu - 0.6, 39.3, bu + 0.6, 40.9, y, y + 2.8, PANEL) end
	for _, cu in { 39.5, 41.5, 43.5, 45.5, 47.5 } do
		lib(mr, "CateringConferenceChair", o, cu, 37.0, y, 0, 1, "soft")
		lib(mr, "CateringConferenceChair", o, cu, 43.2, y, 0, -1, "soft")
	end
	local scr = RU(mr, "WallScreen", o, 31, 37, 31.2, 43, y + 3.6, y + 8.6, WALL_SCREEN)
	local words = WORDS[o.name]
	boardText(scr, faceU(o, 1), words.screen, rgb(214, 226, 238), 24, 0.16, 0.3)
	board(mr, "Whiteboard", o, 57, 40, y + 6.0, -1, 0, 6, 4, words.whiteboard[1], words.whiteboard[2])
	lib(mr, "HousePlant", o, 32.15, 31.9, y, 1, 0, "soft")
	-- the copy and supply room: the copier in the inside corner (its user's 3 in front), the shelving
	-- on the partition (built: the library's TCStockShelving is 9.2 long, the place 7.4), the cart's
	-- place (Gameplay's, kept clear: 63.4 to 65.4 x 38 to 42)
	local cp = WB.model(up, "CopyRoom")
	lib(cp, "OfficeCopier", o, 58.9, 32.3, y, 0, 1, "solid")
	shelving(cp, "Shelving", o, 57.4, 36.8, 59.4, 44.2, y, 7.0, SUPPLIES, 1)
	-- (2026-12-25, a small addition for the bare walls) framed prints from the home catalog: the
	-- abstract on the meeting room's corridor wall, over the table's middle; the botanical print on
	-- the corridor's side of the offices' wall, between offices 2 and 3
	-- (which print hangs where: WALL_ART)
	local pics = WB.model(up, "Pictures")
	hangArt(pics, o, "meetingRoom")
	hangArt(pics, o, "upperCorridor")
	if TOUCHES[o.name] then upperTouches(up, o) end
	if LAKEWALK[o.name] then lakewalkUpper(up, o) end
	return up
end

local function furnish(key)
	local o = OFFICES[key]
	local m = section("Furniture" .. key, { Office = key })
	groundFurniture(m, o)
	upperFurniture(m, o)
	return m
end

----------------------------------------------------------------------------------------------------
-- Run
----------------------------------------------------------------------------------------------------
local SECTIONS = {
	Site = site,
	OfficeA = function() return office("A") end,
	OfficeB = function() return office("B") end,
	FurnitureA = function() return furnish("A") end,
	FurnitureB = function() return furnish("B") end,
}

function OP.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local fn = SECTIONS[name]
	assert(fn, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = fn()
	return m, m and WB.finish(m) or 0, LIGHTS
end

-- The counts: parts, lights and any casting shadows, the windows (a pane each, as the window jobs
-- count them), and each office's two flights measured.
function OP.report()
	local lines = {}
	local root = park()
	for _, name in { "Site", "OfficeA", "FurnitureA", "OfficeB", "FurnitureB" } do
		local m = root:FindFirstChild(name)
		if m then
			local parts, lights, shadows, panes, frosted = 0, 0, 0, 0, 0
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					parts += 1
					if d.Name == "Glass" then
						panes += 1
						if d.Transparency < 0.4 then frosted += 1 end
					end
				elseif d:IsA("Light") then
					lights += 1
					if d.Shadows then shadows += 1 end
				end
			end
			table.insert(lines, string.format("%s: %d parts, %d lights (%d with shadows), %d panes (%d frosted)", name, parts, lights, shadows, panes, frosted))
			local st = m:FindFirstChild("Stair")
			if st then
				for _, f in { "LowerFlight", "UpperFlight" } do
					local fl = st:FindFirstChild(f)
					if fl then
						local _, line = Stairs.check(fl)
						table.insert(lines, "  " .. line)
					end
				end
			end
		end
	end
	return lines
end

-- Puts each office's `title` on its signs as built, with no rebuild (the sections hold Gameplay's task
-- spots): the entrance fascia's lettering in OfficeA/B (within FASCIA_MARGIN, as built now) and the
-- lobby board's in FurnitureA/B. Returns how many it set; run it after changing a title
-- above (and syncing the kit's copy).
function OP.retitle()
	local root = park()
	local set = 0
	for key, o in OFFICES do
		for _, where in { { "Office" .. key, "Fascia" }, { "Furniture" .. key, "NameBoard" } } do
			local m = root:FindFirstChild(where[1])
			if m then
				for _, d in m:GetDescendants() do
					if d.Name == where[2] and d:IsA("BasePart") then
						for _, l in d:GetDescendants() do
							if l:IsA("TextLabel") then
								l.Text = o.title
								if where[2] == "Fascia" then
									l.TextScaled = true -- (and so TextWrapped)
									l.AnchorPoint = Vector2.new(0.5, 0.5)
									l.Position = UDim2.fromScale(0.5, 0.5)
									l.Size = UDim2.fromScale(1 - 2 * FASCIA_MARGIN[1], 1 - 2 * FASCIA_MARGIN[2])
								end
								set += 1
							end
						end
					end
				end
			end
		end
	end
	return set
end

-- (2026-12-26) Swaps the built offices' framed prints for WALL_ART's and changes nothing else: in each
-- place the print hanging there (the BasePart named ...Print nearest the spot, in the place's model)
-- comes out and WALL_ART's goes into the same model. A print already right stays; a print carrying
-- tags or attributes (someone else's) is left alone and reported. Returns a line a place.
function OP.rehang()
	local root = park()
	local lines = {}
	for _, key in { "A", "B" } do
		local o = OFFICES[key]
		local f = root:FindFirstChild("Furniture" .. key)
		for _, place in ART_PLACES do
			local spot = ART_SPOTS[place]
			local holder = f and f:FindFirstChild(spot[1])
			local parent = holder and holder:FindFirstChild(spot[2])
			if not parent then
				table.insert(lines, key .. " " .. place .. ": no " .. spot[1] .. "." .. spot[2] .. ", nothing done")
				continue
			end
			local want = at(o, spot[3], spot[4], 0)
			local old, best = nil, 3
			for _, c in parent:GetChildren() do
				if c:IsA("BasePart") and string.sub(c.Name, -5) == "Print" then
					local d = (V(c.Position.X, 0, c.Position.Z) - want).Magnitude
					if d < best then old, best = c, d end
				end
			end
			local art = WALL_ART[key][place]
			local tex = "rbxassetid://" .. URBAN[art[1]][2]
			if old and (#old:GetTags() > 0 or next(old:GetAttributes()) ~= nil) then
				table.insert(lines, key .. " " .. place .. ": " .. old.Name .. " has tags or attributes, left alone")
			elseif old and old.Name == art[1] and old.TextureID == tex then
				table.insert(lines, key .. " " .. place .. ": " .. old.Name .. " stays")
			else
				local was = old and (old.Name .. " " .. old.TextureID:sub(14)) or "nothing"
				local p = hangArt(parent, o, place)
				if p then
					if old then old:Destroy() end
					table.insert(lines, key .. " " .. place .. ": " .. was .. " -> " .. p.Name .. " " .. p.TextureID:sub(14))
				else
					table.insert(lines, key .. " " .. place .. ": " .. art[1] .. " has no cached mesh, " .. was .. " stays")
				end
			end
		end
	end
	return lines
end

-- (2026-12-26) Puts office B's Fernway touches into the built office with no rebuild (the sections
-- hold Gameplay's task spots): the boards' words from WORDS (the notice board and the whiteboard
-- rewritten in place by TP.writeBoard, so each keeps its tags, attributes and draw distance; the
-- screen's lettering), and Ground.Fernway and Upper.Fernway built fresh (an earlier run's are
-- replaced; one carrying a tag is left alone and reported). (2026-12-27) In Mr. Langford's office, his chair
-- and the desk computer slide along the desk (LANGFORD), each only from its old place. Nothing else is
-- touched. The name on the entrance canopy and the lobby's board: OP.retitle(). Returns a line each.
function OP.fernway()
	local root = park()
	local lines = {}
	for key in TOUCHES do
		local o = OFFICES[key]
		local f = root:FindFirstChild("Furniture" .. key)
		if not f then
			table.insert(lines, key .. ": no Furniture" .. key .. ", nothing done")
			continue
		end
		local g, up = f:FindFirstChild("Ground"), f:FindFirstChild("Upper")
		local words = WORDS[key]
		local br = g and g:FindFirstChild("BreakRoom")
		local mr = up and up:FindFirstChild("MeetingRoom")
		for _, b in { { br, "NoticeBoard", words.notices }, { mr, "Whiteboard", words.whiteboard } } do
			local m = b[1] and b[1]:FindFirstChild(b[2])
			if m and m:FindFirstChild("Board") then
				TP.writeBoard(m, b[3][1], b[3][2])
				table.insert(lines, key .. " " .. b[2] .. ": " .. b[3][1] .. ", " .. #b[3][2] .. " lines")
			else
				table.insert(lines, key .. " " .. b[2] .. ": not found, left alone")
			end
		end
		local scr = mr and mr:FindFirstChild("WallScreen")
		local label = scr and scr:FindFirstChildWhichIsA("TextLabel", true)
		if label then
			label.Text = words.screen
			table.insert(lines, key .. " WallScreen: " .. words.screen)
		else
			table.insert(lines, key .. " WallScreen: not found, left alone")
		end
		for _, t in { { g, groundTouches, "Ground" }, { up, upperTouches, "Upper" } } do
			local holder = t[1]
			if not holder then
				table.insert(lines, key .. " " .. t[3] .. ": not found, nothing built")
				continue
			end
			local old = holder:FindFirstChild("Fernway")
			local tagged = false
			if old then
				for _, d in old:GetDescendants() do
					if #d:GetTags() > 0 then tagged = true break end
				end
				tagged = tagged or #old:GetTags() > 0
			end
			if tagged then
				table.insert(lines, key .. " " .. t[3] .. ".Fernway: carries tags, left alone")
				continue
			end
			if old then old:Destroy() end
			local m = t[2](holder, o)
			table.insert(lines, string.format("%s %s.Fernway: %d parts%s", key, t[3], WB.finish(m), if old then " (replaced the earlier run's)" else ""))
		end
		-- (2026-12-27) Mr. Langford's office: his chair and the desk computer slide along the desk, in place
		local his = up and up:FindFirstChild("Office" .. LANGFORD.office)
		local c = 26.35
		table.insert(lines, key .. " Office" .. LANGFORD.office .. " " .. slideAlong(his, o, "CateringConferenceChair", c, 6.2, 0, LANGFORD.chair))
		table.insert(lines, key .. " Office" .. LANGFORD.office .. " " .. slideAlong(his, o, "DeskComputer", c, 8.7, -0.6, LANGFORD.computer))
	end
	return lines
end

-- (2026-12-27) Puts office A's Lakewalk touches (LAKEWALK) into the built office with no rebuild (the
-- sections hold Gameplay's task spots): Ground.Lakewalk and Upper.Lakewalk built fresh (an earlier
-- run's are replaced; one carrying a tag is left alone and reported), and in Mr. Lockwood's and
-- Ms. Costa's offices the sitter's chair and the desk computer slide along the desk (LANGFORD's two
-- slides), each only from its old place. Nothing else is touched or taken out. Returns a line each.
function OP.lakewalk()
	local root = park()
	local lines = {}
	for key in LAKEWALK do
		local o = OFFICES[key]
		local f = root:FindFirstChild("Furniture" .. key)
		if not f then
			table.insert(lines, key .. ": no Furniture" .. key .. ", nothing done")
			continue
		end
		local g, up = f:FindFirstChild("Ground"), f:FindFirstChild("Upper")
		for _, t in { { g, lakewalkGround, "Ground" }, { up, lakewalkUpper, "Upper" } } do
			local holder = t[1]
			if not holder then
				table.insert(lines, key .. " " .. t[3] .. ": not found, nothing built")
				continue
			end
			local old = holder:FindFirstChild("Lakewalk")
			local tagged = old ~= nil and #old:GetTags() > 0
			if old and not tagged then
				for _, d in old:GetDescendants() do
					if #d:GetTags() > 0 then tagged = true break end
				end
			end
			if tagged then
				table.insert(lines, key .. " " .. t[3] .. ".Lakewalk: carries tags, left alone")
				continue
			end
			if old then old:Destroy() end
			local m = t[2](holder, o)
			table.insert(lines, string.format("%s %s.Lakewalk: %d parts%s", key, t[3], WB.finish(m), if old then " (replaced the earlier run's)" else ""))
		end
		for i = 1, #DESK_C do
			local who = LAKEWALK_OFFICES[i]
			if not who then continue end
			local of = up and up:FindFirstChild("Office" .. i)
			local c = DESK_C[i]
			table.insert(lines, key .. " Office" .. i .. " (" .. who .. ") " .. slideAlong(of, o, "CateringConferenceChair", c, 6.2, 0, LANGFORD.chair))
			table.insert(lines, key .. " Office" .. i .. " (" .. who .. ") " .. slideAlong(of, o, "DeskComputer", c, 8.7, -0.6, LANGFORD.computer))
		end
	end
	return lines
end

OP.OFFICES = OFFICES
OP.NORTH = NORTH
return OP
