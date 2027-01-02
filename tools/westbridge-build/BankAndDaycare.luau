--!nocheck
-- First Westbridge Bank and Doggie Daycare (site 18): Commerce Way's south side, between Commerce Park's east lot and
-- the boulevard, the Commons behind, built to the approved drawing (Julie, 2026-12-31: picture 49,
-- docs/world/westbridge/49-bank-and-daycare.svg, from tools/westbridge-plan/downtown-sites.luau; the plan
-- docs/world/DOWNTOWN_SITES_17_18_22.md section 2; the names, APPROVALS_2026-12-31 items 3 to 5):
--   First Westbridge Bank  x -94 to -45    limestone over granite, four arched windows, a columned porch with a clock
--   the shared car park    x -137 to -94   Transportation & Logistics' plan A (BANK_AND_DAYCARE_VANS.md, item 15)
--   Doggie Daycare         x -186 to -140  white painted brick, long low steel windows, a gabled porch with a paw
--   its play yard          x -189 to -139, z -718 to -696, and option A's path to the Commons Loop (item 9)
-- The shells meet Interior Design's plan of the insides (tools/westbridge-plan/bank-daycare-interiors.luau): outer
-- walls 1 thick, the bank's inside faces at x -93 and -46, z -741 and -703, the daycare's at x -185 and -141, z -741
-- and -719; their doors: the bank's bronze doors x -73.7 to -65.3 and its courier's door (3 wide, z -706 to -703, on
-- the west wall), the daycare's front door (5 wide in the porch), its staff door (4 wide, z -727 to -723, on the
-- east wall) and its yard door (x -183 to -177). The bank's floor is at 1.6, up two steps from the walk, as the
-- drawing's porch has it; the daycare's at the walk's 0.8.
-- Built in sections, each its own model: Shell (the two buildings: walls, floors, roofs, fronts, doors, the cash
-- machine), Site (the front strip, the corner, Commerce Way's two lamps moved into the strip, the lawns and the bank's
-- garden), CarPark (the drive across Commerce Way's south walk, the stalls, the bay, the bin store, the signs), Yard
-- (the daycare's, under its model: the fence and gates, the agility pieces, the pool on its pad, the sail, and the
-- path to the Loop). The insides come later, in a module of their own from Interior Design's plan, as Restaurant Row's.
-- Rules (as Restaurant Row's, section 1.6): each place under 2,000 parts and 16 lights, none casting shadows; signs
-- and lamps lit by their material; no Metal on anything seen (it reads brass on phones), no Fabric on awnings or the
-- sail; doors a job goes through 4 wide or more; fixed panes named "Glass" (washed where their tops are 12 or lower);
-- awnings and canopies 6 deep at most and walk-through. No customers, jobs, pay or JobType, so no WorkEntrance yet:
-- every way in names a customer's address (Gameplay's test in tests/run.luau, Level 11); BD.ENTRANCES keeps the two
-- front doors' spots for Gameplay to tag once the places have customers, as Restaurant Row's came with Level 18.
-- Nothing is taken out: what stands in a section's way (a tree, a lamp, a bench, a wall) stops it, NOT BUILT, with a
-- list of what and where, except a tree in the corner, which keeps its ground: the paving leaves it a pit.
-- Pieces not in the library yet (the dog bowls, pictures first) get marked places, so nothing waits on them: Model
-- "PiecePlace" (Piece = DogWaterBowl), pivot where the piece stands, facing its front. Grind Line Test ONLY; runs
-- inside the kit clone (README.md):
--   require(kit.BankAndDaycare).build("Shell")   -- or "Site", "CarPark", "Yard", "All"
--   require(kit.BankAndDaycare).report()          -- read-only
--   require(kit.BankAndDaycare).remove()          -- takes it all out and puts back what it set aside
-- What it sets aside (never deletes) goes to ServerStorage.GreyboxReplaced.BankAndDaycare, each piece with its old
-- place (BD_From): the greybox's site 18 (its volume and roof), Commerce Way's two south-walk lamps at x -132 and -52,
-- and the south walk where the drive crosses it, whose pieces outside the sloped kerb (BD_Cut) stand in its place
-- until remove() puts the whole walk back.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local K = require(script.Parent.CPKit)
local Scene = require(script.Parent.Scene)

local BD = {}
local V, rgb = WB.V, WB.rgb
local wall, onFace = K.wall, K.onFace
local CYL = Enum.PartType.Cylinder
BD.NAME = "BankAndDaycare"
BD.KEY = "BankAndDaycare"
local GREYBOX = "18 Shops and the bank branch"

----------------------------------------------------------------------------------------------------
-- The plan (picture 49)
----------------------------------------------------------------------------------------------------
local WALK = 0.8 -- Commerce Way's sidewalks, the front strip, the car park, the walks and the yard
local BED = 0.7 -- the beds and lawns, a little under the walks
local EDGE_Y = 0.95 -- the beds' stone edges
local ROAD_Y = 0.2
local KERB_RUN = 2 -- a sloped kerb: from the road (0.2) to the walk (0.8) over 2, set into the walk
local CW_WALK = { -754, -749 } -- Commerce Way's south sidewalk (CommercePark's)
-- the front strip: the plan's 6 from the site's edge (z -748), and the 1 between it and the walk's back, so no gap
local STRIP = { z0 = -749, z1 = -742 }
local CORNER = { x0 = -45, x1 = -30, z0 = -749, z1 = -728 } -- paved, to the boulevard's west sidewalk (x -30)
local BANK = {
	x0 = -94, x1 = -45, z0 = -742, z1 = -702, floor = 1.6, wall = 27.2, top = 30,
	porch = { -75.5, -63.5 }, windows = { -89, -80.5, -58.5, -50 }, piers = { -84.75, -54.25 },
	door = { -73.7, -65.3 }, courier = { -706, -703 }, cash = { -739.85, -737.15 },
}
local CARE = {
	x0 = -186, x1 = -140, z0 = -742, z1 = -718, floor = WALK, wall = 15.2, apex = 21.4,
	door = { -149.6, -144.4 }, bay = { -153, -141 }, staff = { -727, -723 }, yardDoor = { -183, -177 },
	big = { -185, -160 }, small = { -159.5, -155.5 },
}
local YARD = { x0 = -189, x1 = -139, z0 = -718, z1 = -696, h = 5, gate = { -146, -140 } }
local PEN = { x0 = -183, x1 = -177, z0 = -718, z1 = -715 } -- the two gates in a row: the yard door, then the pen's
local DOGPATH = { x0 = -146, x1 = -140, z0 = -696, z1 = -673, loopTop = 0.3 } -- to the Commons Loop's north edge
local DOGWAIT = { -146, -702, -140, -696 } -- (Gameplay) where two dogs wait, kept clear
local PARK = { x0 = -137, x1 = -94, z0 = -742, z1 = -696, aisle = { -125, -109 }, mouth = 4 }
local DROP = { x0 = -137, x1 = -129, z0 = -742, z1 = -725 } -- the drop-off space, a car parked along the drive
local EASTROW = { x0 = -109, x1 = -95, z0 = -742, z1 = -706 } -- four stalls of 9, the first accessible
local BAY = { x0 = -132, x1 = -121, z0 = -718, z1 = -696 } -- the delivery bay, 11 x 22, open to the drive's end
local CARE_WALK = { x0 = -140, x1 = -137, z0 = -742, z1 = -718 } -- the daycare's walk, along its east wall
local FENCE_WALK = { x0 = -139, x1 = -137, z0 = -718, z1 = -696 } -- on along the yard's fence to the car park's end
local END_KERB = { x0 = -139, x1 = -94, z0 = -696, z1 = -695 }
local WALL_KERB = { x0 = -95, x1 = -94, z0 = -742, z1 = -707 } -- along the bank's wall: the cars' noses stop 1 short
local COURIER_SPOT = { -99, -706, -94, -701 } -- (Interior Design) the hand-over spot outside the courier's door
local BINS = { x0 = -102, x1 = -95, z0 = -700.6, z1 = -696.2 } -- the bin store, at the car park's end ("B")
local GARDEN = { x0 = -94, x1 = -45, z0 = -702, z1 = -695 } -- the bank's garden strip
local SIDE = { x0 = -190, x1 = -186, z0 = -742, z1 = -718 } -- the lawn beside the daycare's west wall
-- Commerce Way's two south-walk lamps, into the strip behind (STREET_LAMPS_PLAN.md, 2026-12-24; the bank's 2 west,
-- before a pier, not a window)
local LAMPS = {
	{ from = V(-132, 0, -753.3), to = V(-132, 0, -745.5), pad = true },
	{ from = V(-52, 0, -753.3), to = V(-54.25, 0, -745.5) },
}
local P_SIGN = { x = -104.4, z = -746.5 } -- the car park's sign, in the bed on the bank's side, 2.8 from the drive
local POOL = { x = -176, z = -701, r = 2.6 }
local POOLPAD = { -181.5, -705, -170.5, -697 } -- (Gameplay) 11 x 8, the yard washer's place
local PAD_Y = 0.85
local SAIL = { { -165, -704, 10.0 }, { -150, -699, 9.0 }, { -156, -708, 8.4 } }
local BOWLS = { { -168, -717.3 }, { -165.4, -717.3 } } -- water bowls by the back wall, 3 clear before each
local JUMPS = { -152, -148, -144 }
BD.BANK, BD.CARE, BD.YARD, BD.PEN, BD.DOGPATH, BD.DOGWAIT = BANK, CARE, YARD, PEN, DOGPATH, DOGWAIT
BD.PARK, BD.DROP, BD.EASTROW, BD.BAY, BD.BINS, BD.COURIER_SPOT = PARK, DROP, EASTROW, BAY, BINS, COURIER_SPOT
BD.LAMPS, BD.STRIP, BD.CORNER, BD.CW_WALK, BD.POOLPAD, BD.BOWLS = LAMPS, STRIP, CORNER, CW_WALK, POOLPAD, BOWLS
BD.CARE_WALK, BD.FENCE_WALK, BD.GREYBOX = CARE_WALK, FENCE_WALK, GREYBOX

----------------------------------------------------------------------------------------------------
-- Looks (picture 49's colours)
----------------------------------------------------------------------------------------------------
local M = Enum.Material
local function look(r, g, b, mat, extra)
	local t = { color = rgb(r, g, b), finish = { material = mat or M.SmoothPlastic } }
	for k, v in extra or {} do t[k] = v end
	return t
end
local FINE = { collide = false, shadow = false } -- small trim: walk-through, no shadow
local L = {
	-- the bank: limestone over charcoal granite, bronze painted (no Metal)
	stone = look(214, 206, 190, M.Limestone), stoneDark = look(179, 168, 143, M.Limestone),
	surround = look(196, 185, 159, M.Limestone), pier = look(221, 214, 198, M.Limestone),
	frieze = look(207, 198, 178, M.Limestone), column = look(230, 223, 207, M.Limestone),
	granite = look(59, 60, 66, M.Granite),
	bronze = look(92, 74, 51, M.SmoothPlastic, { reflectance = 0.05 }),
	leafBronze = look(106, 86, 64, M.SmoothPlastic, { reflectance = 0.04, collide = false }), -- a door leaf: walk through
	panel = look(84, 67, 47, M.SmoothPlastic, FINE),
	glass = look(109, 143, 163, M.Glass, { transparency = 0.45, reflectance = 0.15 }),
	clock = look(247, 242, 228, M.SmoothPlastic, FINE), hands = look(58, 46, 34, M.SmoothPlastic, FINE),
	-- the daycare: white painted brick, black steel (painted), sage and cream
	white = look(236, 234, 228, M.Brick), porch = look(244, 243, 239, M.Brick),
	coping = look(185, 182, 174, M.Concrete),
	steel = look(42, 43, 47, M.SmoothPlastic, { reflectance = 0.03 }),
	charcoal = look(56, 50, 46, M.Plastic), -- a steel door leaf (Restaurant Row's: black steel read navy)
	sage = look(125, 154, 122), cream = look(238, 240, 230),
	timber = look(176, 122, 74, M.Wood), roof = look(85, 82, 75, M.RoofShingles),
	pawWhite = look(250, 250, 246, M.SmoothPlastic, FINE),
	leaf = look(157, 183, 198, M.Glass, { transparency = 0.5, reflectance = 0.12, collide = false }),
	iron = look(34, 34, 36, M.SmoothPlastic, FINE), lamp = look(243, 217, 138, M.Neon, FINE),
	membrane = look(141, 145, 150, M.Concrete), ceiling = look(244, 242, 236, M.Plaster),
	-- the floors: each place's front-of-house finish from Interior Design's plan (the rest go in with the insides)
	hallFloor = look(222, 214, 196, M.CeramicTiles), careFloor = look(180, 192, 168, M.Rubber),
	-- the ground
	pavers = look(216, 205, 180, M.Pavement), -- the square's
	walk = WB.Look.walk, asphalt = WB.Look.asphalt, mulch = WB.Look.mulch, lawn = WB.Look.lawn,
	kerb = look(196, 193, 186, M.Concrete), edge = look(118, 116, 110, M.Slate),
	turf = look(92, 148, 64, M.Grass), -- artificial grass: one even green
	paint = WB.Look.paint, yellow = WB.Look.yellow,
	blue = { color = rgb(40, 92, 168), finish = { material = M.Concrete }, collide = false, shadow = false },
	signBlue = look(47, 109, 181), post = look(43, 43, 46, M.SmoothPlastic, { reflectance = 0.03 }),
	screen = look(122, 84, 54, M.WoodPlanks),
	binBlack = look(44, 46, 50, M.Plastic), binBlue = look(46, 92, 160, M.Plastic), lid = look(30, 31, 34, M.Plastic),
	-- the yard
	rail = look(30, 32, 34), -- the dog run's black railing (WillowCrescentPark's)
	ramp = look(217, 164, 65, M.Wood), slat = look(122, 90, 38, M.Wood, FINE),
	jumpPost = look(240, 240, 236), jumpBar = look(47, 109, 181),
	poolWall = look(70, 140, 200, M.Plastic), poolFloor = look(150, 205, 230, M.Plastic),
	water = look(127, 196, 230, M.Glass, { transparency = 0.35, collide = false, shadow = false }),
	sail = look(239, 236, 222, M.SmoothPlastic, { collide = false }), sailPost = look(62, 64, 68),
	ghost = { transparency = 1, collide = false, shadow = false },
}
local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold) -- Town Hall's
local CARE_FONT = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular)
local ROAD_FONT = Font.fromEnum(Enum.Font.BuilderSansBold) -- the street signs'
local WHITE = rgb(255, 255, 255)

----------------------------------------------------------------------------------------------------
-- Helpers (Restaurant Row's)
----------------------------------------------------------------------------------------------------
-- a face: a runs along x on the fronts and backs, along z on the sides; t the outside plane; out +1 or -1
local function face(runsX, t, out)
	return { runsX = runsX, t = t, out = out }
end
local F = {
	bank = face(true, BANK.z0, -1), bankBack = face(true, BANK.z1, 1),
	bankW = face(false, BANK.x0, -1), bankE = face(false, BANK.x1, 1),
	porch = face(true, BANK.z0 - 3, -1), -- the porch's front: the pediment's face
	care = face(true, CARE.z0, -1), bay = face(true, CARE.z0 - 1, -1), careBack = face(true, CARE.z1, 1),
	careW = face(false, CARE.x0, -1), careE = face(false, CARE.x1, 1),
}
local function outFace(f)
	if f.runsX then return f.out > 0 and Enum.NormalId.Back or Enum.NormalId.Front end
	return f.out > 0 and Enum.NormalId.Right or Enum.NormalId.Left
end
-- a point on face f: a along it, y up, d out from it
local function fp(f, a, y, d)
	local t = f.t + f.out * d
	return if f.runsX then V(a, y, t) else V(t, y, a)
end
local function with(a, b)
	local t = table.clone(a)
	for k, v in b do t[k] = v end
	return t
end

-- lettering on a part's face, kept inside its board; `glow` lights it by itself (no light)
local function text(part, f, s, font, color, glow)
	local gui = WB.signText(part, f, s, font, color, 40)
	if glow then
		gui.LightInfluence = 0
		gui.Brightness = glow
	end
	local lab = gui:FindFirstChildOfClass("TextLabel")
	lab.Size = UDim2.fromScale(0.94, 0.8)
	lab.Position = UDim2.fromScale(0.03, 0.1)
	return gui
end
-- letters straight on face f between a0 and a1, y0 to y1, d out
local function lettering(parent, f, a0, a1, y0, y1, s, font, color, d)
	local p = onFace(parent, f, "Lettering", a0, a1, y0, y1, d or 0, (d or 0) + 0.1, L.ghost)
	p.CanQuery = false
	text(p, outFace(f), s, font, color)
	return p
end

-- A rotated box in face f's plane: from point (a0, y0) to (a1, y1) along it, h across, d0..d1 out
local function slant(parent, name, f, a0, y0, a1, y1, h, d0, d1, lk)
	local p0, p1 = fp(f, a0, y0, (d0 + d1) / 2), fp(f, a1, y1, (d0 + d1) / 2)
	local len = (p1 - p0).Magnitude
	local up = V(0, 1, 0)
	local along = (p1 - p0).Unit
	local n = if f.runsX then V(0, 0, 1) else V(1, 0, 0)
	local across = n:Cross(along).Unit
	if across:Dot(up) < 0 then across = -across end
	return Build.part(parent, name, V(len, h, math.abs(d1 - d0)), CFrame.fromMatrix((p0 + p1) / 2, along, across), lk)
end

-- A round head over a rectangular hole xc ± r (its springing at ys, its top ys + r): the two top corners (the
-- spandrels) filled with the wall's look in the wall's middle plane, 1 thick
local ARC = 8 -- straight pieces to a half circle
local function spandrels(parent, f, xc, r, ys, lk)
	local tm = f.t - f.out * 0.5
	local function at(a, y) return if f.runsX then V(a, y, tm) else V(tm, y, a) end
	local pts = {}
	for k = 0, ARC do
		local th = math.pi * k / ARC
		table.insert(pts, { xc + r * math.cos(th), ys + r * math.sin(th) })
	end
	for k = 1, ARC do
		local c = if k <= ARC / 2 then { xc + r, ys + r } else { xc - r, ys + r }
		local p, q = pts[k], pts[k + 1]
		WB.triangle(parent, "Spandrel", at(c[1], c[2]), at(p[1], p[2]), at(q[1], q[2]), 1, lk)
	end
end
-- a ring of ARC pieces round a half circle in face f's plane: centre xc, springing ys, radii r0..r1, d0..d1 out
local function ring(parent, name, f, xc, ys, r0, r1, d0, d1, lk)
	local rr, w = (r0 + r1) / 2, r1 - r0
	for k = 1, ARC do
		local th0, th1 = math.pi * (k - 1) / ARC, math.pi * k / ARC
		local thm = (th0 + th1) / 2
		local half = rr * math.sin((th1 - th0) / 2) * 1.06
		local cx, cy = xc + rr * math.cos(thm), ys + rr * math.sin(thm)
		local ta, ty = -math.sin(thm), math.cos(thm)
		slant(parent, name, f, cx - ta * half, cy - ty * half, cx + ta * half, cy + ty * half, w, d0, d1, lk)
	end
end
-- glazing bars fanning out over a round head's light (in the pane's plane)
local function fanBars(parent, f, xc, r, ys, fr, n)
	for k = 1, n - 1 do
		local th = math.pi * k / n
		slant(parent, "Bar", f, xc, ys, xc + r * math.cos(th), ys + r * math.sin(th), 0.12, -0.6, -0.4, fr)
	end
end

-- A window in a wall opening a0..a1, y0..y1 on face f: the pane set back (named Glass), a frame round it, `cols`
-- columns of glazing bars and rails at the heights given. o: frame (look), fw (frame width)
local function window(parent, f, a0, a1, y0, y1, o)
	o = o or {}
	local fr, fw = o.frame or L.steel, o.fw or 0.3
	local m = WB.model(parent, "Window")
	local pane = onFace(m, f, "Glass", a0, a1, y0, y1, -0.55, -0.45, L.glass)
	for _, s in { { a0, a0 + fw, y0, y1 }, { a1 - fw, a1, y0, y1 }, { a0, a1, y1 - fw, y1 }, { a0, a1, y0, y0 + fw } } do
		onFace(m, f, "Frame", s[1], s[2], s[3], s[4], -0.62, -0.32, fr)
	end
	local cols = o.cols or 1
	for k = 1, cols - 1 do
		local a = a0 + k * (a1 - a0) / cols
		onFace(m, f, "Bar", a - fw * 0.35, a + fw * 0.35, y0, y1, -0.6, -0.4, fr)
	end
	for _, y in o.rails or {} do onFace(m, f, "Rail", a0, a1, y - fw * 0.4, y + fw * 0.4, -0.6, -0.4, fr) end
	return m, pane
end

-- A glazed double door in a wall opening a0..a1 from `floor`: two walk-through leaves (DoorGlass, not washed) under
-- a transom rail at `transom`, the transom light above it a fixed pane (Glass) to `top`; a kick plate, push bars.
local function door(parent, f, a0, a1, floor, transom, top, fr)
	local m = WB.model(parent, "Door", { Width = a1 - a0 })
	local fw = 0.3
	local mid = (a0 + a1) / 2
	for _, s in { { a0, mid }, { mid, a1 } } do
		onFace(m, f, "DoorGlass", s[1] + fw, s[2] - 0.05, floor + 0.9, transom - 0.12, -0.55, -0.45, L.leaf)
		for _, b in { { s[1], s[1] + fw }, { s[2] - fw * 0.5, s[2] } } do
			onFace(m, f, "Stile", b[1], b[2], floor, transom, -0.62, -0.38, with(fr, FINE))
		end
		onFace(m, f, "KickPlate", s[1] + fw, s[2] - 0.05, floor, floor + 0.9, -0.62, -0.38, with(fr, FINE))
		onFace(m, f, "PushBar", s[1] + 0.7, s[2] - 0.6, floor + 2.8, floor + 3.0, -0.36, -0.28, L.iron)
	end
	onFace(m, f, "Rail", a0, a1, transom - 0.15, transom + 0.15, -0.62, -0.38, fr)
	if top > transom + 0.4 then window(m, f, a0, a1, transom + 0.15, top, { frame = fr, fw = 0.25 }) end
	return m
end

-- A steel service door a0..a1 from `floor` to `top`: a walk-through leaf in a frame, a push bar, a walk-through
-- canopy and a lamp lit by its material over it (Restaurant Row's back doors)
local function serviceDoor(parent, f, a0, a1, floor, top, name)
	local d = WB.model(parent, name, { Width = a1 - a0 })
	onFace(d, f, "DoorLeaf", a0 + 0.25, a1 - 0.25, floor, top - 0.25, -0.55, -0.45, with(L.charcoal, { collide = false }))
	for _, s in { { a0, a0 + 0.25, floor, top }, { a1 - 0.25, a1, floor, top }, { a0, a1, top - 0.25, top } } do
		onFace(d, f, "Frame", s[1], s[2], s[3], s[4], -0.62, -0.32, with(L.steel, FINE))
	end
	onFace(d, f, "PushBar", a0 + 0.6, a1 - 0.6, floor + 2.8, floor + 3.0, -0.36, -0.28, L.iron)
	onFace(d, f, "Canopy", a0 - 0.8, a1 + 0.8, top + 0.6, top + 0.85, 0, 2.2, with(L.steel, { collide = false }))
	onFace(d, f, "Lamp", (a0 + a1) / 2 - 0.35, (a0 + a1) / 2 + 0.35, top + 1.2, top + 2.0, 0, 0.35, L.lamp)
	return d
end

-- A striped awning a0..a1 on face f: fixed to the wall at `y`, `depth` out, its front edge `drop` lower, a valance
-- and scallops below the front edge; stripes `n` across. Walk-through, as every awning and canopy here.
local function awning(parent, f, a0, a1, y, depth, drop, n, c1, c2)
	local m = WB.model(parent, "Awning", { Depth = depth })
	local w = (a1 - a0) / n
	local len = math.sqrt(depth * depth + drop * drop)
	for k = 0, n - 1 do
		local lk = with(if k % 2 == 0 then c1 else c2, { shadow = true, collide = false })
		local a = a0 + (k + 0.5) * w
		local p0, p1 = fp(f, a, y, 0), fp(f, a, y - drop, depth)
		local along = (p1 - p0).Unit
		local side = if f.runsX then V(1, 0, 0) else V(0, 0, 1)
		if along:Cross(side).Y < 0 then side = -side end
		Build.part(m, "Cover", V(w + 0.02, 0.12, len), CFrame.fromMatrix((p0 + p1) / 2, side, along:Cross(side), -along), lk)
		onFace(m, f, "Valance", a - w / 2 - 0.01, a + w / 2 + 0.01, y - drop - 0.7, y - drop, depth - 0.06, depth + 0.06, with(lk, FINE))
		local s = fp(f, a, y - drop - 0.7, depth)
		Build.part(m, "Scallop", V(0.12, w * 0.98, w * 0.98), CFrame.new(s) * CFrame.Angles(0, if f.runsX then math.pi / 2 else 0, 0), with(lk, { shape = CYL, collide = false, shadow = false }))
	end
	for _, a in { a0 + 0.3, a1 - 0.3 } do
		local p0, p1 = fp(f, a, y - drop - 1.4, 0.05), fp(f, a, y - drop, depth - 0.1)
		Build.part(m, "Arm", V(0.1, 0.1, (p1 - p0).Magnitude), CFrame.lookAt((p0 + p1) / 2, p1), L.iron)
	end
	return m
end

-- a thin disc on a face running along x, facing -z (its front at z, standing d0..d1 out)
local function faceDisc(parent, name, x, y, z, dia, d0, d1, lk)
	return Build.part(parent, name, V(d1 - d0, dia, dia), CFrame.new(x, y, z - (d0 + d1) / 2) * CFrame.Angles(0, math.pi / 2, 0), with(lk, { shape = CYL }))
end
-- an upright round post from y0 to y1
local function post(parent, name, x, z, y0, y1, dia, lk)
	return Build.part(parent, name, V(y1 - y0, dia, dia), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, 0, math.pi / 2), with(lk, { shape = CYL }))
end
-- a board sloping in the x-y plane from (x0, y0) up to (x1, y1), `thick` thick, its underside on that line,
-- z0..z1 deep
local function slopeBoard(parent, name, x0, y0, x1, y1, thick, z0, z1, lk, past)
	local p0, p1 = V(x0, y0, 0), V(x1, y1, 0)
	local along = (p1 - p0).Unit
	local n = V(-along.Y, along.X, 0)
	if n.Y < 0 then n = -n end
	past = past or 0
	local len = (p1 - p0).Magnitude + past * 2
	local c = (p0 + p1) / 2 + n * (thick / 2)
	return Build.part(parent, name, V(len, thick, z1 - z0), CFrame.fromMatrix(V(c.X, c.Y, (z0 + z1) / 2), along, n), lk)
end

-- The library's pieces: a copy of `kind` standing at `at` (its box's bottom middle), its front toward `facing`,
-- scaled to `height` if given; solid or walk-through. Returns it and its size in its own frame (width, height,
-- depth along `facing`), or nil if the library hasn't got it (counted in `missing`).
local missing = {}
local function asset(parent, kind, at, facing, height, solid)
	local lib = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
	local src = lib and lib:FindFirstChild(kind)
	if not src then
		missing[kind] = (missing[kind] or 0) + 1
		return nil
	end
	local m = src:Clone()
	local _, s0 = m:GetBoundingBox()
	if height and s0.Y > 0 then m:ScaleTo(m:GetScale() * height / s0.Y) end
	local boxCF, size = m:GetBoundingBox()
	local off = m:GetPivot():ToObjectSpace(boxCF)
	m:PivotTo(CFrame.lookAt(at, at + V(facing.X, 0, facing.Z)) * CFrame.new(0, size.Y / 2, 0) * off:Inverse())
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = solid == true
			d.CanTouch = false
		elseif d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	m.Parent = parent
	return m, size
end
-- a marked place for a piece still to come: its pivot where it stands, facing its front
local function piecePlace(parent, piece, at, facing, attrs)
	local m = Instance.new("Model")
	m.Name = "PiecePlace"
	m:SetAttribute("Piece", piece)
	for k, v in attrs or {} do m:SetAttribute(k, v) end
	m.WorldPivot = CFrame.lookAt(at, at + facing)
	m.Parent = parent
	return m
end
BD.piecePlace = piecePlace

-- A painted outline; `open` leaves out one side ("z0" or "z1")
local function outline(parent, x0, z0, x1, z1, w, lk, open)
	local y0, y1 = WALK, WALK + 0.03
	local a, b = if open == "z0" then z0 else z0 + w, if open == "z1" then z1 else z1 - w
	if open ~= "z0" then WB.rect(parent, "Line", x0, z0, x1, z0 + w, y0, y1, lk) end
	if open ~= "z1" then WB.rect(parent, "Line", x0, z1 - w, x1, z1, y0, y1, lk) end
	WB.rect(parent, "Line", x0, a, x0 + w, b, y0, y1, lk)
	WB.rect(parent, "Line", x1 - w, a, x1, b, y0, y1, lk)
end
-- A painted arrow at `at` along `dir`, 9 long (the head 3 of it)
local function arrow(parent, at, dir)
	local m = WB.model(parent, "Arrow")
	local p, side, up = V(at.X, 0, at.Z), V(-dir.Z, 0, dir.X), V(0, WALK + 0.02, 0)
	WB.strip(m, "Paint", p, p + dir * 6, 1.0, WALK, WALK + 0.03, L.paint)
	WB.triangle(m, "Head", p + dir * 9 + up, p + dir * 6 + side * 2 + up, p + dir * 6 - side * 2 + up, 0.03, L.paint)
	return m
end
-- The white wheelchair symbol in an accessible stall (Commerce Park's), centred at (x, z), its top towards `up`
local function wheelchairSymbol(parent, x, z, up)
	local m = WB.model(parent, "WheelchairSymbol")
	local s, Y = 1.2, WALK
	local right = V(-up.Z, 0, up.X)
	local function at(u, v) return V(x, 0, z) + up * (u * s) + right * (v * s) end
	WB.disc(m, "Wheel", at(-0.9, -0.1), 1.75 * s, Y, Y + 0.04, L.paint)
	WB.disc(m, "WheelHole", at(-0.9, -0.1), 1.3 * s, Y, Y + 0.06, L.blue)
	WB.disc(m, "Head", at(2.6, -0.5), 0.5 * s, Y, Y + 0.08, L.paint)
	WB.strip(m, "Back", at(1.8, -0.75), at(-0.5, -0.45), 0.55 * s, Y, Y + 0.08, L.paint)
	WB.strip(m, "Seat", at(-0.5, -0.7), at(-0.5, 1.2), 0.55 * s, Y, Y + 0.08, L.paint)
	WB.strip(m, "Leg", at(-0.5, 1.0), at(-2.2, 1.7), 0.5 * s, Y, Y + 0.08, L.paint)
	WB.strip(m, "Arm", at(1.1, -0.6), at(1.1, 0.8), 0.45 * s, Y, Y + 0.08, L.paint)
	return m
end
-- A wedge from y0 up to y1 over (x0..x1, z0..z1), rising towards dir ("E", "W", "N" = -Z, "S" = +Z)
local function wedge(parent, name, x0, z0, x1, z1, y0, y1, dir, lk)
	local w, d = x1 - x0, z1 - z0
	local turn = ({ S = 0, N = math.pi, E = math.pi / 2, W = -math.pi / 2 })[dir]
	local size = (dir == "N" or dir == "S") and V(w, y1 - y0, d) or V(d, y1 - y0, w)
	return Build.part(parent, name, size, CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2) * CFrame.Angles(0, turn, 0), with(lk, { class = "WedgePart" }))
end
-- Paving over x0..x1, z0..z1 up to y1, round the holes given ({ x0, z0, x1, z1 }, inside the box)
local function paveAround(parent, name, x0, z0, x1, z1, holes, y1, lk)
	local cuts = { x0, x1 }
	for _, h in holes do
		for _, x in { h[1], h[3] } do
			if x > x0 and x < x1 then table.insert(cuts, x) end
		end
	end
	table.sort(cuts)
	for i = 1, #cuts - 1 do
		local a, b = cuts[i], cuts[i + 1]
		if b - a > 0.01 then
			local mid = (a + b) / 2
			local col = {}
			for _, h in holes do
				if mid > h[1] and mid < h[3] then table.insert(col, { h[2], h[4] }) end
			end
			table.sort(col, function(p, q) return p[1] < q[1] end)
			local z = z0
			for _, c in col do
				if math.min(c[1], z1) - z > 0.01 then WB.rect(parent, name, a, z, b, math.min(c[1], z1), 0, y1, lk) end
				z = math.max(z, c[2])
			end
			if z1 - z > 0.01 then WB.rect(parent, name, a, z, b, z1, 0, y1, lk) end
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Sections
----------------------------------------------------------------------------------------------------
local function fullPath(inst)
	local names = {}
	while inst and inst ~= game do
		table.insert(names, 1, inst.Name)
		inst = inst.Parent
	end
	return table.concat(names, "/")
end
local function byPath(path)
	local node = game
	for name in string.gmatch(path, "[^/]+") do
		node = if node == game then (game:FindFirstChild(name) or (name == "Workspace" and workspace) or nil) else node and node:FindFirstChild(name)
		if not node then return nil end
	end
	return node
end
-- Each piece set aside keeps its old parent twice: the path (BD_From, to read) and the parent itself (an ObjectValue,
-- BD_FromParent), which is what remove() goes by (a path alone can name the wrong one where siblings share a name)
-- (an attribute's string is 50 characters at most: a longer path keeps its last 47, after "...", to read; the greybox's
-- "Workspace/WestbridgeGreybox/Sites/18 Shops and the bank branch" is 62)
local LINK = "BD_FromParent"
local function shortPath(path)
	return if #path <= 50 then path else "..." .. path:sub(#path - 46)
end
BD.shortPath = shortPath
local function setAside(inst)
	if not inst then return 0 end
	inst:SetAttribute("BD_From", shortPath(fullPath(inst.Parent)))
	local link = inst:FindFirstChild(LINK) or Instance.new("ObjectValue")
	link.Name = LINK
	link.Value = inst.Parent
	link.Parent = inst
	WB.setAside(inst, BD.KEY)
	return 1
end
local function oldParent(c)
	local link = c:FindFirstChild(LINK)
	local p = link and link:IsA("ObjectValue") and link.Value
	if p and p:IsDescendantOf(game) then return p end
	local to = c:GetAttribute("BD_From")
	return to and to:sub(1, 3) ~= "..." and byPath(to) or nil
end
local function keptFolder()
	local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
	return keep and keep:FindFirstChild(BD.KEY)
end
local function restore()
	local g = keptFolder()
	local back, lost = 0, 0
	if g then
		-- first the pieces left where the drive cut the sidewalk (BD_Cut), so the whole walk goes back
		for _, c in g:GetChildren() do
			local parent = oldParent(c)
			if parent then
				for _, q in parent:GetChildren() do
					if q:GetAttribute("BD_Cut") then q:Destroy() end
				end
			end
		end
		for _, c in g:GetChildren() do
			local parent = oldParent(c)
			if parent then
				c:SetAttribute("BD_From", nil)
				local link = c:FindFirstChild(LINK)
				if link then link:Destroy() end
				c.Parent = parent
				back += 1
			else
				lost += 1
			end
		end
		if #g:GetChildren() == 0 then g:Destroy() end
	end
	return back, lost
end

local PLACES = {
	bank = { model = "FirstWestbridgeBank", name = "First Westbridge Bank", kind = "Bank" },
	care = { model = "DoggieDaycare", name = "Doggie Daycare", kind = "Pet daycare" },
}
BD.PLACES = PLACES
-- the two front doors' ways in, for Gameplay's WorkEntrances once the places have customers: the doorway's middle at
-- floor level, facing the street
BD.ENTRANCES = {
	{ site = PLACES.bank.name, at = V((BANK.door[1] + BANK.door[2]) / 2, BANK.floor, BANK.z0 + 0.5), out = V(0, 0, -1), label = "front door" },
	{ site = PLACES.care.name, at = V((CARE.door[1] + CARE.door[2]) / 2, CARE.floor, CARE.z0), out = V(0, 0, -1), label = "front door" },
}
local function root()
	local wb = workspace:FindFirstChild("Westbridge") or WB.model(workspace, "Westbridge")
	return wb:FindFirstChild(BD.NAME) or WB.model(wb, BD.NAME, { Site = 18, SiteName = "First Westbridge Bank, Doggie Daycare", Area = "Downtown" })
end
local function placeModel(p)
	local r = root()
	return r:FindFirstChild(p.model) or WB.model(r, p.model, { Business = p.name, Site = 18, Kind = p.kind })
end
local function section(parent, name)
	local old = parent:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(parent, name)
end
local function greyboxSite()
	local g = workspace:FindFirstChild("WestbridgeGreybox")
	local sites = g and g:FindFirstChild("Sites")
	return sites and sites:FindFirstChild(GREYBOX)
end

-- What's standing in the boxes given ({ x0, z0, x1, z1, where }), from just over the walks (0.9) to 5 up: a tree's
-- trunk, a lamp, a sign, a bench, a hedge, a wall (not a crown overhead, not the walks and lawns themselves, not this
-- site's own and not the greybox's site 18, which the Shell sets aside). One entry per thing: its name, where it
-- stands, whether it's a tree, and where in the box. BD.overlap is Roblox's box query (the tests give their own).
BD.overlap = function(cf, size, params)
	return workspace:GetPartBoundsInBox(cf, size, params)
end
local TREES = { StoreBirch = true, StoreMaple = true, StoreOak = true, StorePine = true, StorePine2 = true, StoreDogwood = true,
	StoreBlossom = true, MapMaple = true, MapBirch = true, TreeLarge = true, TreeSmall = true }
local function standing(boxes)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local skip = { root() }
	local gs = greyboxSite()
	if gs then table.insert(skip, gs) end
	params.FilterDescendantsInstances = skip
	local seen, out = {}, {}
	for _, b in boxes do
		local hits = BD.overlap(CFrame.new((b[1] + b[3]) / 2, 2.95, (b[2] + b[4]) / 2), V(b[3] - b[1] - 0.1, 4.1, b[4] - b[2] - 0.1), params)
		for _, p in hits do
			if not (p.Transparency >= 0.99 and not p.CanCollide) and not p:IsA("Terrain") then
				local thing, tree = if p.Parent and p.Parent:IsA("Model") then p.Parent else p, false -- a lamp's model
				local up = p.Parent
				for _ = 1, 4 do
					if not (up and up:IsA("Model")) then break end
					if up:FindFirstChild("TrunkCollider") or TREES[up.Name] then
						thing, tree = up, true
						break
					end
					up = up.Parent
				end
				if not seen[thing] then
					seen[thing] = true
					local trunk = tree and thing:FindFirstChild("TrunkCollider")
					local at = if trunk then trunk.CFrame.Position else p.CFrame.Position
					table.insert(out, { thing = thing, at = at, tree = tree, where = b[5] })
				end
			end
		end
	end
	return out
end
local function listed(hits)
	local s = {}
	for _, h in hits do
		table.insert(s, string.format("%s (%.0f, %.0f) in the %s", h.thing:GetFullName(), h.at.X, h.at.Z, h.where))
	end
	return table.concat(s, "; ")
end
local function inTheWay(boxes)
	local hits = standing(boxes)
	return #hits > 0 and listed(hits) or nil
end
-- the greybox's site 18 (its volume and roof) set aside; afterwards, nothing left to do
local function clearGreybox()
	local n, site = 0, greyboxSite()
	for _, c in (site and site:GetChildren() or {}) do n += setAside(c) end
	return n
end

----------------------------------------------------------------------------------------------------
-- The Shell: the bank
----------------------------------------------------------------------------------------------------
-- An arched window (four on the front): a stone surround round its head and sides, standing proud, a keystone, a
-- sill; in the opening a bronze frame, a mullion and Gameplay's bar at 11.6. The panes below the bar are washed from
-- the walk (their tops 11.45); the arch above is its own pane, over 12, left out.
local function bankWindow(parent, f, xc)
	local w = WB.model(parent, "Window")
	spandrels(w, f, xc, 2.5, 15.5, L.stone)
	ring(w, "Surround", f, xc, 15.5, 2.5, 3.1, 0, 0.15, L.surround)
	onFace(w, f, "Surround", xc - 3.1, xc - 2.5, 4.2, 15.5, 0, 0.15, L.surround)
	onFace(w, f, "Surround", xc + 2.5, xc + 3.1, 4.2, 15.5, 0, 0.15, L.surround)
	onFace(w, f, "Surround", xc - 2.5, xc + 2.5, 4.2, 4.6, 0, 0.15, L.surround)
	onFace(w, f, "Keystone", xc - 0.45, xc + 0.45, 17.85, 19.0, 0, 0.3, L.surround)
	onFace(w, f, "Sill", xc - 3.4, xc + 3.4, 3.2, 3.9, 0, 0.35, L.stoneDark)
	local fr = L.bronze
	onFace(w, f, "Frame", xc - 2.5, xc - 2.2, 4.6, 15.5, -0.62, -0.32, fr)
	onFace(w, f, "Frame", xc + 2.2, xc + 2.5, 4.6, 15.5, -0.62, -0.32, fr)
	onFace(w, f, "Frame", xc - 2.5, xc + 2.5, 4.6, 4.9, -0.62, -0.32, fr)
	ring(w, "Frame", f, xc, 15.5, 2.2, 2.5, -0.62, -0.32, fr)
	onFace(w, f, "Mullion", xc - 0.12, xc + 0.12, 4.9, 17.7, -0.6, -0.4, fr)
	onFace(w, f, "Bar", xc - 2.2, xc + 2.2, 11.45, 11.85, -0.6, -0.4, fr)
	onFace(w, f, "Glass", xc - 2.2, xc - 0.12, 4.9, 11.45, -0.55, -0.45, L.glass)
	onFace(w, f, "Glass", xc + 0.12, xc + 2.2, 4.9, 11.45, -0.55, -0.45, L.glass)
	onFace(w, f, "Glass", xc - 2.2, xc + 2.2, 11.85, 17.7, -0.55, -0.45, L.glass)
	return w
end

-- The bronze doors (8.4 wide, held in a bronze surround): two panelled leaves, walk-through, with tall handles; over
-- them a round-headed transom light with fanned bronze bars, a stone ring and a keystone
local function bankDoors(parent, f)
	local a0, a1, y0 = BANK.door[1], BANK.door[2], BANK.floor
	local mid = (a0 + a1) / 2
	local d = WB.model(parent, "Door", { Width = a1 - a0 })
	onFace(d, f, "Frame", a0, a0 + 0.3, y0, 12.2, -0.62, -0.32, with(L.bronze, FINE))
	onFace(d, f, "Frame", a1 - 0.3, a1, y0, 12.2, -0.62, -0.32, with(L.bronze, FINE))
	onFace(d, f, "Frame", a0, a1, 11.9, 12.5, -0.62, -0.32, L.bronze)
	for _, s in { { a0 + 0.3, mid - 0.03 }, { mid + 0.03, a1 - 0.3 } } do
		onFace(d, f, "DoorLeaf", s[1], s[2], y0, 11.9, -0.55, -0.45, L.leafBronze)
		for _, p in { { y0 + 0.8, y0 + 4.6 }, { y0 + 5.2, 11.3 } } do
			onFace(d, f, "Panel", s[1] + 0.45, s[2] - 0.45, p[1], p[2], -0.45, -0.38, L.panel)
		end
	end
	for _, x in { mid - 0.45, mid + 0.45 } do
		onFace(d, f, "Handle", x - 0.06, x + 0.06, y0 + 2.4, y0 + 5.0, -0.38, -0.26, with(L.bronze, FINE))
	end
	local t = WB.model(parent, "Transom")
	local r, ys = 4, 13.2
	spandrels(t, f, mid, r, ys, L.stone)
	onFace(t, f, "Frame", mid - r, mid - r + 0.3, 12.5, ys, -0.62, -0.32, L.bronze)
	onFace(t, f, "Frame", mid + r - 0.3, mid + r, 12.5, ys, -0.62, -0.32, L.bronze)
	ring(t, "Frame", f, mid, ys, r - 0.3, r, -0.62, -0.32, L.bronze)
	fanBars(t, f, mid, r - 0.3, ys, L.bronze, 5)
	onFace(t, f, "Glass", mid - r + 0.3, mid + r - 0.3, 12.5, ys + r - 0.3, -0.55, -0.45, L.glass)
	ring(t, "Surround", f, mid, ys, r, r + 0.5, 0, 0.15, L.surround)
	onFace(t, f, "Keystone", mid - 0.5, mid + 0.5, ys + r - 0.1, ys + r + 0.9, 0, 0.3, L.surround)
	return d
end

-- The porch: a stone landing at the floor's 1.6, a step from the walk, two columns with bases and capitals, the
-- entablature and a pediment with the clock (3 o'clock, as drawn)
local function clock(parent, x, y)
	local z = F.porch.t
	local c = WB.model(parent, "Clock")
	faceDisc(c, "Rim", x, y, z, 2.5, 0, 0.1, L.bronze)
	faceDisc(c, "Face", x, y, z, 2.1, 0.1, 0.16, L.clock)
	local d0, d1 = z - 0.22, z - 0.16
	WB.rect(c, "MinuteHand", x - 0.05, d0, x + 0.05, d1, y, y + 0.8, L.hands)
	-- the hour hand to the viewer's right, looking south: west
	WB.rect(c, "HourHand", x - 0.55, d0, x, d1, y - 0.06, y + 0.06, L.hands)
	for _, t in { { 0, 0.85 }, { -0.85, 0 }, { 0, -0.85 }, { 0.85, 0 } } do
		local wx, wy = if t[1] == 0 then 0.06 else 0.14, if t[2] == 0 then 0.06 else 0.14
		WB.rect(c, "Tick", x + t[1] - wx, d0, x + t[1] + wx, d1, y + t[2] - wy, y + t[2] + wy, L.hands)
	end
	return c
end
local function porch(parent)
	local pm = WB.model(parent, "Porch")
	local a, b = BANK.porch[1], BANK.porch[2]
	local zf, zb = BANK.z0 - 3, BANK.z0
	WB.rect(pm, "Step", a - 0.5, zf - 1, b + 0.5, zf, WALK, (WALK + BANK.floor) / 2, L.stoneDark)
	WB.rect(pm, "Landing", a - 0.5, zf, b + 0.5, zb, WALK, BANK.floor, L.stoneDark)
	local cz = BANK.z0 - 1.6
	for _, x in { a + 0.9, b - 0.9 } do
		WB.rect(pm, "ColumnBase", x - 1.0, cz - 1.0, x + 1.0, cz + 1.0, BANK.floor, BANK.floor + 0.4, L.stoneDark)
		post(pm, "Column", x, cz, BANK.floor + 0.4, 17.4, 1.5, L.column)
		WB.rect(pm, "Capital", x - 1.0, cz - 1.0, x + 1.0, cz + 1.0, 17.4, 18.2, L.stoneDark)
	end
	WB.rect(pm, "Entablature", a - 0.5, zf, b + 0.5, zb, 18.2, 19.6, L.stone)
	onFace(pm, F.porch, "Cornice", a - 1.1, b + 1.1, 19.4, 19.75, -0.1, 0.35, L.stoneDark)
	local mz = (zf + zb) / 2
	WB.triangle(pm, "Pediment", V(a - 0.8, 19.6, mz), V(b + 0.8, 19.6, mz), V((a + b) / 2, 23.6, mz), zb - zf, L.stone)
	slant(pm, "Rake", F.porch, a - 1.1, 19.55, (a + b) / 2, 23.85, 0.45, -0.1, 0.3, L.stoneDark)
	slant(pm, "Rake", F.porch, (a + b) / 2, 23.85, b + 1.1, 19.55, 0.45, -0.1, 0.3, L.stoneDark)
	clock(pm, (a + b) / 2, 21.0)
	return pm
end

-- The balustrade on the roof, all round: a plinth and a cap over the walls' middle lines, solid dies at the corners,
-- over the piers and at the sides' middles, round balusters every 1.6 between
local function balustrade(parent)
	local bz = WB.model(parent, "Balustrade")
	local x0, x1, z0, z1 = BANK.x0 + 0.5, BANK.x1 - 0.5, BANK.z0 + 0.5, BANK.z1 - 0.5
	local y0, y1, y2, y3 = BANK.wall, BANK.wall + 0.3, 29.0, BANK.top
	for _, z in { z0, z1 } do
		WB.rect(bz, "Plinth", x0 - 0.6, z - 0.6, x1 + 0.6, z + 0.6, y0, y1, L.stone)
		WB.rect(bz, "Cap", x0 - 0.8, z - 0.8, x1 + 0.8, z + 0.8, y2, y3, L.stoneDark)
	end
	for _, x in { x0, x1 } do
		WB.rect(bz, "Plinth", x - 0.6, z0 + 0.6, x + 0.6, z1 - 0.6, y0, y1, L.stone)
		WB.rect(bz, "Cap", x - 0.8, z0 + 0.8, x + 0.8, z1 - 0.8, y2, y3, L.stoneDark)
	end
	local function run(line, alongX, stops)
		for i, u in stops do
			local at = if alongX then V(u, 0, line) else V(line, 0, u)
			local corner = (i == 1 or i == #stops)
			if not (corner and not alongX) then -- (the corners' dies go with the front and back)
				WB.rect(bz, "Die", at.X - 0.6, at.Z - 0.6, at.X + 0.6, at.Z + 0.6, y1, y2, L.stone)
			end
		end
		for i = 1, #stops - 1 do
			local u0, u1 = stops[i] + 0.6, stops[i + 1] - 0.6
			local n = math.max(1, math.floor((u1 - u0) / 1.6 + 0.5))
			for k = 1, n do
				local u = u0 + (k - 0.5) * (u1 - u0) / n
				local at = if alongX then V(u, 0, line) else V(line, 0, u)
				post(bz, "Baluster", at.X, at.Z, y1, y2, 0.55, L.stone)
			end
		end
	end
	for _, z in { z0, z1 } do run(z, true, { x0, BANK.piers[1], BANK.piers[2], x1 }) end
	for _, x in { x0, x1 } do run(x, false, { z0, (z0 + z1) / 2, z1 }) end
	return bz
end

-- The cash machine on the boulevard face, near the corner: the library's, its front 0.35 proud of the wall, its
-- back through the wall into Interior Design's panelled cupboard (B11); a bronze surround, a stone hood, a plate
local function cashMachine(parent)
	local f = F.bankE
	local c = WB.model(parent, "CashMachine")
	local a0, a1 = BANK.cash[1], BANK.cash[2]
	onFace(c, f, "Surround", a0 - 0.3, a0, WALK, 4.8, 0, 0.35, L.bronze) -- (clear of the granite, 0.2 proud)
	onFace(c, f, "Surround", a1, a1 + 0.3, WALK, 4.8, 0, 0.35, L.bronze)
	onFace(c, f, "Surround", a0 - 0.3, a1 + 0.3, 4.5, 4.8, 0, 0.35, L.bronze)
	onFace(c, f, "Hood", a0 - 0.6, a1 + 0.6, 4.8, 5.1, 0, 0.6, L.stoneDark)
	local plate = onFace(c, f, "Plate", a0, a1, 5.4, 6.1, 0, 0.08, L.bronze)
	text(plate, outFace(f), "CASH MACHINE", SERIF, rgb(236, 224, 196))
	local zc = (a0 + a1) / 2
	local unit, size = asset(c, "CashMachineCandidate", V(BANK.x1, WALK, zc), V(1, 0, 0), nil, true)
	if unit then
		-- its front 0.35 out from the wall
		unit:PivotTo(unit:GetPivot() + V(BANK.x1 + 0.35 - (BANK.x1 + size.Z / 2), 0, 0))
		unit.Name = "CashMachineUnit"
	end
	return c
end

local function bankShell(m)
	local b, f = BANK, F.bank
	local inX0, inX1, inZ0, inZ1 = b.x0 + 1, b.x1 - 1, b.z0 + 1, b.z1 - 1
	WB.rect(m, "Floor", inX0, inZ0, inX1, inZ1, 0, b.floor, L.hallFloor)
	WB.rect(m, "Ceiling", inX0, inZ0, inX1, inZ1, 22.0, 22.6, L.ceiling)
	WB.rect(m, "Roof", inX0, inZ0, inX1, inZ1, 26.6, b.wall, L.membrane)
	-- the openings
	local front = { { b.door[1], b.door[2], b.floor, 12.2 }, { -73.5, -65.5, 12.2, 17.2 } }
	for _, xc in b.windows do table.insert(front, { xc - 2.5, xc + 2.5, 4.6, 18.0 }) end
	local west = { { b.courier[1], b.courier[2], b.floor, 9.0 } }
	local east = { { b.cash[1], b.cash[2], WALK, 4.5 } }
	-- the walls: granite to 3.2, 0.2 proud; limestone above
	local G = 0.2
	local walls = WB.model(m, "Walls")
	wall(walls, "Granite", true, b.x0 - G, b.x1 + G, b.z0 - G, b.z0 + 1, 0, 3.2, front, L.granite)
	wall(walls, "Granite", true, b.x0 - G, b.x1 + G, b.z1 - 1, b.z1 + G, 0, 3.2, nil, L.granite)
	wall(walls, "Granite", false, inZ0, inZ1, b.x0 - G, b.x0 + 1, 0, 3.2, west, L.granite)
	wall(walls, "Granite", false, inZ0, inZ1, b.x1 - 1, b.x1 + G, 0, 3.2, east, L.granite)
	wall(walls, "Wall", true, b.x0, b.x1, b.z0, b.z0 + 1, 3.2, b.wall, front, L.stone)
	wall(walls, "Wall", true, b.x0, b.x1, b.z1 - 1, b.z1, 3.2, b.wall, nil, L.stone)
	wall(walls, "Wall", false, inZ0, inZ1, b.x0, b.x0 + 1, 3.2, b.wall, west, L.stone)
	wall(walls, "Wall", false, inZ0, inZ1, b.x1 - 1, b.x1, 3.2, b.wall, east, L.stone)
	-- the front: four arched windows, two piers, the doors under their transom
	for _, xc in b.windows do bankWindow(m, f, xc) end
	for _, x in b.piers do
		onFace(m, f, "Pier", x - 0.6, x + 0.6, 3.2, 23.2, 0, 0.3, L.pier)
		onFace(m, f, "PierCap", x - 0.8, x + 0.8, 23.2, 23.8, 0, 0.45, L.stoneDark)
	end
	bankDoors(m, f)
	porch(m)
	-- the frieze with the name (Merriweather, as Town Hall's), the cornice in two steps, all round
	local top = WB.model(m, "Cornice")
	for _, z in { { b.z0 - 0.15, b.z0 }, { b.z1, b.z1 + 0.15 } } do
		WB.rect(top, "Frieze", b.x0 - 0.15, z[1], b.x1 + 0.15, z[2], 23.8, 25.8, L.frieze)
	end
	for _, x in { { b.x0 - 0.15, b.x0 }, { b.x1, b.x1 + 0.15 } } do
		WB.rect(top, "Frieze", x[1], b.z0, x[2], b.z1, 23.8, 25.8, L.frieze)
	end
	for _, s in { { 0.3, 25.8, 26.3 }, { 0.6, 26.3, b.wall } } do
		local o = s[1]
		WB.rect(top, "Cornice", b.x0 - o, b.z0 - o, b.x1 + o, b.z0, s[2], s[3], L.stoneDark)
		WB.rect(top, "Cornice", b.x0 - o, b.z1, b.x1 + o, b.z1 + o, s[2], s[3], L.stoneDark)
		WB.rect(top, "Cornice", b.x0 - o, b.z0, b.x0, b.z1, s[2], s[3], L.stoneDark)
		WB.rect(top, "Cornice", b.x1, b.z0, b.x1 + o, b.z1, s[2], s[3], L.stoneDark)
	end
	lettering(top, f, -86.5, -52.5, 24.1, 25.5, "FIRST WESTBRIDGE BANK", SERIF, rgb(106, 92, 68), 0.16)
	balustrade(m)
	-- the courier's door on the west wall (3 wide, the wall ends there), a step up from the car park
	local cd = serviceDoor(m, F.bankW, b.courier[1], b.courier[2], b.floor, 9.0, "CourierDoor")
	WB.rect(cd, "Step", b.x0 - 1.2, b.courier[1], b.x0 - G, b.courier[2], WALK, (WALK + b.floor) / 2, L.stoneDark)
	local plate = onFace(cd, F.bankW, "Plate", b.courier[1] - 2.2, b.courier[1] - 0.5, 5.2, 5.9, 0, 0.08, L.bronze)
	text(plate, outFace(F.bankW), "DELIVERIES", SERIF, rgb(236, 224, 196))
	cashMachine(m)
end

----------------------------------------------------------------------------------------------------
-- The Shell: the daycare
----------------------------------------------------------------------------------------------------
-- The porch's gable: a triangle over the bay (0.8 past it each side), a short pitched roof of grey shingles back to
-- a second gable over the flat roof, and the sage paw in a white ring
local function gable(parent)
	local g = WB.model(parent, "Gable")
	local a, b = CARE.bay[1] - 0.8, CARE.bay[2] + 0.8
	local mid, y0, apex = (CARE.bay[1] + CARE.bay[2]) / 2, CARE.wall, CARE.apex
	local zf, zb = CARE.z0 - 1, CARE.z0 + 4
	WB.triangle(g, "GableFront", V(a, y0, zf + 0.5), V(b, y0, zf + 0.5), V(mid, apex, zf + 0.5), 1, L.porch)
	WB.triangle(g, "GableBack", V(a, y0, zb - 0.5), V(b, y0, zb - 0.5), V(mid, apex, zb - 0.5), 1, L.white)
	slopeBoard(g, "Roof", a, y0, mid, apex, 0.3, zf - 0.4, zb + 0.2, L.roof, 0.15)
	slopeBoard(g, "Roof", b, y0, mid, apex, 0.3, zf - 0.4, zb + 0.2, L.roof, 0.15)
	-- the paw: a white ring, the sage disc, a pad and four toes
	local px, py = mid, 17.6
	faceDisc(g, "PawRing", px, py, zf, 3.4, 0, 0.05, L.pawWhite)
	faceDisc(g, "Paw", px, py, zf, 3.0, 0.05, 0.1, with(L.sage, FINE))
	faceDisc(g, "PawPad", px, py - 0.35, zf, 1.15, 0.1, 0.14, L.pawWhite)
	for _, t in { { -0.62, 0.42 }, { -0.22, 0.74 }, { 0.22, 0.74 }, { 0.62, 0.42 } } do
		faceDisc(g, "PawToe", px + t[1], py + t[2], zf, 0.5, 0.1, 0.14, L.pawWhite)
	end
	return g
end

local function careShell(m)
	local c = CARE
	local inX0, inX1, inZ0, inZ1 = c.x0 + 1, c.x1 - 1, c.z0 + 1, c.z1 - 1
	WB.rect(m, "Floor", inX0, inZ0, inX1, inZ1, 0, c.floor, L.careFloor)
	WB.rect(m, "Ceiling", inX0, inZ0, inX1, inZ1, 12.0, 12.6, L.ceiling)
	WB.rect(m, "Roof", inX0, inZ0, inX1, inZ1, 14.4, 15.0, L.membrane)
	local walls = WB.model(m, "Walls")
	local doorHole = { c.door[1], c.door[2], c.floor, 8.4 }
	wall(walls, "Wall", true, c.x0, c.x1, c.z0, c.z0 + 1, 0, c.wall,
		{ { c.big[1], c.big[2], 1.0, 9.0 }, { c.small[1], c.small[2], 1.0, 9.0 }, doorHole }, L.white)
	wall(walls, "Wall", true, c.x0, c.x1, c.z1 - 1, c.z1, 0, c.wall, { { c.yardDoor[1], c.yardDoor[2], c.floor, 8.4 } }, L.white)
	wall(walls, "Wall", false, inZ0, inZ1, c.x0, c.x0 + 1, 0, c.wall, nil, L.white)
	wall(walls, "Wall", false, inZ0, inZ1, c.x1 - 1, c.x1, 0, c.wall, { { c.staff[1], c.staff[2], c.floor, 8.4 } }, L.white)
	-- the porch bay: 1 proud, brighter, its doorway open to the paving (no sill: the strip's pavers run in)
	wall(walls, "PorchBay", true, c.bay[1], c.bay[2], c.z0 - 1, c.z0, 0, c.wall, { { c.door[1], c.door[2], 0, 8.4 } }, L.porch)
	-- the coping, cut where the porch's roof goes over
	local cp = WB.model(m, "Coping")
	local ga, gb = c.bay[1] - 0.8, c.bay[2] + 0.8
	WB.rect(cp, "Coping", c.x0 - 0.35, c.z0 - 0.35, ga, c.z0 + 1.15, c.wall, c.wall + 0.6, L.coping)
	WB.rect(cp, "Coping", gb, c.z0 - 0.35, c.x1 + 0.35, c.z0 + 1.15, c.wall, c.wall + 0.6, L.coping)
	WB.rect(cp, "Coping", c.x0 - 0.35, c.z1 - 1.15, c.x1 + 0.35, c.z1 + 0.35, c.wall, c.wall + 0.6, L.coping)
	WB.rect(cp, "Coping", c.x0 - 0.35, c.z0 + 1.15, c.x0 + 1.15, c.z1 - 1.15, c.wall, c.wall + 0.6, L.coping)
	WB.rect(cp, "Coping", c.x1 - 1.15, c.z0 + 1.15, c.x1 + 0.35, c.z1 - 1.15, c.wall, c.wall + 0.6, L.coping)
	-- the front: the long low window (5 bays, a rail at 7.4) under the sage awning and the timber sign, the second
	-- window, the glazed door in the porch under a steel canopy, the gable
	local f = F.care
	window(m, f, c.big[1], c.big[2], 1.0, 9.0, { frame = L.steel, fw = 0.25, cols = 5, rails = { 7.4 } })
	awning(m, f, -185.2, -159.8, 10.8, 3.5, 0.8, 11, L.sage, L.cream)
	local board = onFace(m, f, "SignBoard", -182, -163, 11.6, 14.0, 0, 0.3, L.timber)
	text(board, outFace(f), "DOGGIE DAYCARE", CARE_FONT, rgb(58, 42, 26))
	window(m, f, c.small[1], c.small[2], 1.0, 9.0, { frame = L.steel, fw = 0.25, rails = { 7.4 } })
	door(m, F.bay, c.door[1], c.door[2], c.floor, 7.2, 8.4, L.sage)
	onFace(m, F.bay, "Canopy", c.bay[1] + 0.5, c.bay[2] - 0.5, 8.8, 9.6, 0, 2.2, with(L.steel, { collide = false }))
	gable(m)
	-- the staff door on the east wall (4 wide, to the car park's bay), the yard door on the back (to the two gates)
	serviceDoor(m, F.careE, c.staff[1], c.staff[2], c.floor, 8.4, "StaffDoor")
	door(m, F.careBack, c.yardDoor[1], c.yardDoor[2], c.floor, 7.2, 8.4, L.sage).Name = "YardDoor"
end

local function shell()
	local hit = inTheWay({
		{ BANK.x0 - 0.5, BANK.z0 - 4, BANK.x1 + 0.5, BANK.z1, "bank's place" },
		{ CARE.x0, CARE.z0 - 1, CARE.x1, CARE.z1, "daycare's place" },
	})
	if hit then return 0, "NOT BUILT, nothing touched: in the way: " .. hit end
	local aside = clearGreybox()
	local n = 0
	local bm = section(placeModel(PLACES.bank), "Shell")
	bankShell(bm)
	n += WB.finish(bm)
	local cm = section(placeModel(PLACES.care), "Shell")
	careShell(cm)
	n += WB.finish(cm)
	return n, string.format("the bank's and the daycare's shells; %d greybox pieces set aside", aside)
end

----------------------------------------------------------------------------------------------------
-- The Site: the front strip, the corner, the lamps, the lawns and the bank's garden
----------------------------------------------------------------------------------------------------
local EDGE = { "ParkAlyssum", "ParkCatmint", "ParkAlyssum", "ParkPhlox" }
-- A bed: mulch under a dark stone edge, a low box hedge along its back, a row of flowers along its front; nothing
-- planted within reach of the points in `avoid` (a lamp, a sign's post)
local function bed(parent, x0, x1, z0, z1, seed, avoid, hedge)
	local b = WB.model(parent, "Bed")
	WB.rect(b, "Mulch", x0 + 0.3, z0 + 0.3, x1 - 0.3, z1 - 0.3, 0, BED, L.mulch)
	WB.rect(b, "Edge", x0, z0, x1, z0 + 0.3, 0, EDGE_Y, L.edge)
	WB.rect(b, "Edge", x0, z1 - 0.3, x1, z1, 0, EDGE_Y, L.edge)
	WB.rect(b, "Edge", x0, z0 + 0.3, x0 + 0.3, z1 - 0.3, 0, EDGE_Y, L.edge)
	WB.rect(b, "Edge", x1 - 0.3, z0 + 0.3, x1, z1 - 0.3, 0, EDGE_Y, L.edge)
	WB.noGrass(b, x0, z0, x1, z1)
	local r = Random.new(seed)
	local function clear(x, z, room)
		for _, a in avoid or {} do
			if math.abs(x - a.X) < room and math.abs(z - a.Z) < room then return false end
		end
		return true
	end
	if hedge ~= false then
		local zh = z1 - 1.6
		local n = math.max(1, math.floor((x1 - x0 - 2.4) / 2.0)) -- (1.2 in from the ends: none hangs over the drive)
		for i = 0, n do
			local x = x0 + 1.2 + (x1 - x0 - 2.4) * i / n
			if clear(x, zh, 1.7) then
				Scene.place(b, "Boxwood", CFrame.new(x, BED, zh) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.66, 0.72))
			end
		end
	end
	local k = 0
	for x = x0 + 0.9, x1 - 0.8, 1.35 do
		k += 1
		local z = z0 + 1.1 + r:NextNumber(-0.15, 0.15)
		if clear(x, z, 1.1) then
			local kind = EDGE[(k - 1) % #EDGE + 1]
			Scene.place(b, kind, CFrame.new(x, BED, z) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.95, 1.15) * (if kind == "ParkAlyssum" then 1.5 else 1))
		end
	end
	return b
end

-- Commerce Way's two south-walk lamps into the strip behind: each found by where it stands (its box's middle within
-- 1.5), set aside, and the same lamp put up at its new spot; if it's been set aside already (a second build), just
-- put up; if it isn't found, nothing is put up and the note says so
local function lampAt(folder, at)
	for _, c in (folder and folder:GetChildren() or {}) do
		if c:IsA("Model") then
			local box = c:GetBoundingBox()
			if math.abs(box.Position.X - at.X) < 1.5 and math.abs(box.Position.Z - at.Z) < 1.5 then return c end
		end
	end
	return nil
end
local function moveLamps(parent)
	local m = WB.model(parent, "Lamps")
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	local st = cp and cp:FindFirstChild("Streetscape")
	local lamps = st and st:FindFirstChild("Lamps")
	local moved, notes = 0, {}
	for _, l in LAMPS do
		local old = lampAt(lamps, l.from)
		local kept = lampAt(keptFolder(), l.from)
		if old then setAside(old) end
		if old or kept then
			local y = WALK
			if l.pad then WB.rect(m, "LampPad", l.to.X - 0.8, l.to.Z - 0.8, l.to.X + 0.8, l.to.Z + 0.8, 0, WALK, L.walk) end
			if WB.lamp(m, V(l.to.X, y, l.to.Z)) then moved += 1 else table.insert(notes, "the library has no StreetLamp") end
		else
			table.insert(notes, string.format("Commerce Way's lamp at x %.0f wasn't found: none put up at (%.2f, %.1f)", l.from.X, l.to.X, l.to.Z))
		end
	end
	return moved, notes
end

-- The corner, paved to the boulevard's sidewalk, round any tree standing in it: each keeps a pit of 4 x 4 in mulch,
-- in a stone edge. Anything else standing there leaves the corner unpaved (noted).
local function corner(parent)
	local m = WB.model(parent, "Corner")
	local c = CORNER
	local pits, others = {}, {}
	for _, h in standing({ { c.x0, c.z0, c.x1, c.z1, "corner" } }) do
		local inside = h.at.X > c.x0 and h.at.X < c.x1 and h.at.Z > c.z0 and h.at.Z < c.z1
		if h.tree and inside then
			table.insert(pits, { math.max(c.x0, h.at.X - 2), math.max(c.z0, h.at.Z - 2), math.min(c.x1, h.at.X + 2), math.min(c.z1, h.at.Z + 2), h })
		elseif not h.tree then
			table.insert(others, h)
		end
	end
	if #others > 0 then return 0, "the corner NOT PAVED, in the way: " .. listed(others) end
	paveAround(m, "Pavers", c.x0, c.z0, c.x1, c.z1, pits, WALK, L.pavers)
	WB.noGrass(m, c.x0, c.z0, c.x1, c.z1)
	for _, p in pits do
		local pit = WB.model(m, "TreePit")
		WB.rect(pit, "Mulch", p[1] + 0.3, p[2] + 0.3, p[3] - 0.3, p[4] - 0.3, 0, BED, L.mulch)
		WB.rect(pit, "Edge", p[1], p[2], p[3], p[2] + 0.3, 0, EDGE_Y, L.edge)
		WB.rect(pit, "Edge", p[1], p[4] - 0.3, p[3], p[4], 0, EDGE_Y, L.edge)
		WB.rect(pit, "Edge", p[1], p[2] + 0.3, p[1] + 0.3, p[4] - 0.3, 0, EDGE_Y, L.edge)
		WB.rect(pit, "Edge", p[3] - 0.3, p[2] + 0.3, p[3], p[4] - 0.3, 0, EDGE_Y, L.edge)
		pit:SetAttribute("Tree", p[5].thing.Name)
	end
	return #pits, nil
end

local function site()
	local hit = inTheWay({
		{ SIDE.x0, STRIP.z0, CORNER.x0, STRIP.z1, "front strip" },
		{ SIDE.x0, SIDE.z0, SIDE.x1, SIDE.z1, "lawn beside the daycare" },
		{ SIDE.x0, YARD.z0, YARD.x0, END_KERB.z1, "lawn beside the yard" },
		{ YARD.x0, YARD.z1, YARD.x1, END_KERB.z1, "lawn behind the yard" },
		{ GARDEN.x0, GARDEN.z0, GARDEN.x1, GARDEN.z1, "bank's garden" },
	})
	if hit then return 0, "NOT BUILT, nothing touched: in the way: " .. hit end
	clearGreybox()
	local m = section(root(), "Site")
	local st = WB.model(m, "FrontStrip")
	local z0, z1 = STRIP.z0, STRIP.z1
	local lampSpots = { LAMPS[1].to, LAMPS[2].to }
	-- beds at the west end and either side of the drive; paving before the daycare (its long windows are washed from
	-- there, 2.5 to 5 out) and before the bank
	bed(st, SIDE.x0, CARE.x0, z0, z1, 181)
	WB.rect(st, "Pavers", CARE.x0, z0, PARK.x0, z1, 0, WALK, L.pavers)
	bed(st, PARK.x0, PARK.aisle[1], z0, z1, 182, lampSpots)
	bed(st, PARK.aisle[2], BANK.x0, z0, z1, 183, { V(P_SIGN.x, 0, P_SIGN.z) })
	WB.rect(st, "Pavers", BANK.x0, z0, BANK.x1, z1, 0, WALK, L.pavers)
	WB.noGrass(st, CARE.x0, z0, PARK.x0, z1)
	WB.noGrass(st, BANK.x0, z0, BANK.x1, z1)
	local pits, cornerNote = corner(m)
	local moved, notes = moveLamps(m)
	if cornerNote then table.insert(notes, cornerNote) end
	-- the lawns: beside the daycare's west wall, round the yard, and the bank's garden (a row of box along its wall)
	local lw = WB.model(m, "Lawns")
	WB.rect(lw, "Lawn", SIDE.x0, SIDE.z0, SIDE.x1, SIDE.z1, 0, BED, L.lawn)
	WB.rect(lw, "Lawn", SIDE.x0, YARD.z0, YARD.x0, END_KERB.z1, 0, BED, L.lawn)
	WB.rect(lw, "Lawn", YARD.x0, YARD.z1, DOGPATH.x0, END_KERB.z1, 0, BED, L.lawn)
	WB.rect(lw, "Lawn", DOGPATH.x1, YARD.z1, YARD.x1, END_KERB.z1, 0, BED, L.lawn)
	WB.rect(lw, "Lawn", GARDEN.x0, GARDEN.z0, GARDEN.x1, GARDEN.z1, 0, BED, L.lawn)
	local r = Random.new(184)
	for x = GARDEN.x0 + 2, GARDEN.x1 - 1.5, 2.3 do
		Scene.place(lw, "Boxwood", CFrame.new(x, BED, GARDEN.z0 + 1.4) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.85, 0.95))
	end
	return WB.finish(m), string.format("the front strip (3 beds, paving), the corner (%d tree pit%s), %d of Commerce Way's lamps moved into the strip, the lawns, the bank's garden%s",
		pits, pits == 1 and "" or "s", moved, #notes > 0 and ("; " .. table.concat(notes, "; ")) or "")
end

----------------------------------------------------------------------------------------------------
-- The CarPark (Transportation & Logistics' plan A)
----------------------------------------------------------------------------------------------------
-- A street's sidewalk cut round a box: each plain unrotated block named Sidewalk with the walk's top (0.8) is set aside
-- (BD_From: remove() puts it back) and its pieces outside the box go back in its place, each marked BD_Cut. Returns
-- how many were cut and the walk's look, so the sloped kerb is in the walk's own material. Cut already (a second
-- build), it finds the pieces it left and takes their look.
local function cutWalk(x0, z0, x1, z1)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { root() }
	local hits = BD.overlap(CFrame.new((x0 + x1) / 2, 0.4, (z0 + z1) / 2), V(x1 - x0 - 0.02, 0.6, z1 - z0 - 0.02), params)
	local n, lk = 0, nil
	for _, p in hits do
		local at = p.CFrame
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Name == "Sidewalk" and at.RightVector.X > 0.99999 and at.UpVector.Y > 0.99999
			and math.abs(at.Y + p.Size.Y / 2 - WALK) < 0.05 and not p:GetAttribute("BD_Cut") then
			local b0, b1 = at.Position - p.Size / 2, at.Position + p.Size / 2
			local function piece(a0, a1, c0, c1)
				if a1 - a0 > 0.01 and c1 - c0 > 0.01 then
					local q = p:Clone()
					q.Size = V(a1 - a0, p.Size.Y, c1 - c0)
					q.CFrame = CFrame.new((a0 + a1) / 2, at.Y, (c0 + c1) / 2)
					q:SetAttribute("BD_Cut", true)
					q.Parent = p.Parent
				end
			end
			local m0, m1 = math.max(b0.X, x0), math.min(b1.X, x1)
			piece(b0.X, m0, b0.Z, b1.Z)
			piece(m1, b1.X, b0.Z, b1.Z)
			piece(m0, m1, b0.Z, math.max(b0.Z, z0))
			piece(m0, m1, math.min(b1.Z, z1), b1.Z)
			lk = lk or { color = p.Color, finish = { material = p.Material, variant = p.MaterialVariant ~= "" and p.MaterialVariant or nil } }
			n += setAside(p)
		end
	end
	if n == 0 then
		-- cut before: the pieces it left beside the box
		local near = BD.overlap(CFrame.new((x0 + x1) / 2, 0.4, (z0 + z1) / 2), V(x1 - x0 + 2, 0.6, z1 - z0 + 2), params)
		for _, p in near do
			if p:GetAttribute("BD_Cut") then
				return 0, { color = p.Color, finish = { material = p.Material, variant = p.MaterialVariant ~= "" and p.MaterialVariant or nil } }, true
			end
		end
	end
	return n, lk, false
end
-- A sloped kerb set into a walk: its base from the ground to the road's top, the wedge from there to the walk's
local function kerbRamp(parent, x0, z0, x1, z1, dir, lk)
	WB.rect(parent, "KerbBase", x0, z0, x1, z1, 0, ROAD_Y, lk)
	return wedge(parent, "SlopedKerb", x0, z0, x1, z1, ROAD_Y, WALK, dir, lk)
end

local function carPark()
	local m0 = PARK.aisle[1] - PARK.mouth
	local m1 = PARK.aisle[2] + PARK.mouth
	local hit = inTheWay({
		{ PARK.x0, PARK.z0, PARK.x1, PARK.z1, "car park" },
		{ PARK.aisle[1], STRIP.z0, PARK.aisle[2], STRIP.z1, "drive" },
		{ m0, CW_WALK[1], m1, CW_WALK[2], "sidewalk across the drive" },
		{ CARE_WALK.x0, CARE_WALK.z0, CARE_WALK.x1, CARE_WALK.z1, "daycare's walk" },
		{ FENCE_WALK.x0, FENCE_WALK.z0, FENCE_WALK.x1, FENCE_WALK.z1, "walk by the yard" },
		{ END_KERB.x0, END_KERB.z0, END_KERB.x1, END_KERB.z1, "car park's end" },
		{ P_SIGN.x - 1.9, P_SIGN.z - 0.5, P_SIGN.x + 1.9, P_SIGN.z + 0.5, "parking sign's place" },
	})
	if hit then return 0, "NOT BUILT, nothing touched: in the way: " .. hit end
	clearGreybox()
	local m = section(root(), "CarPark")
	-- the paving, all at the walk's 0.8: the car park, the drive to the sidewalk's back, the walks, the kerbs
	local pv = WB.model(m, "Paving")
	WB.rect(pv, "CarPark", PARK.x0, PARK.z0, PARK.x1, PARK.z1, 0, WALK, L.asphalt)
	WB.rect(pv, "Drive", PARK.aisle[1], STRIP.z0, PARK.aisle[2], STRIP.z1, 0, WALK, L.asphalt)
	WB.rect(pv, "Walk", CARE_WALK.x0, CARE_WALK.z0, CARE_WALK.x1, CARE_WALK.z1, 0, WALK, L.walk)
	WB.rect(pv, "Walk", FENCE_WALK.x0, FENCE_WALK.z0, FENCE_WALK.x1, FENCE_WALK.z1, 0, WALK, L.walk)
	WB.rect(pv, "Kerb", WALL_KERB.x0, WALL_KERB.z0, WALL_KERB.x1, WALL_KERB.z1, 0, WALK + 0.2, L.kerb)
	WB.rect(pv, "EndKerb", END_KERB.x0, END_KERB.z0, END_KERB.x1, END_KERB.z1, 0, WALK + 0.2, L.kerb)
	WB.noGrass(pv, CARE_WALK.x0, PARK.z0, PARK.x1, END_KERB.z1)
	WB.noGrass(pv, PARK.aisle[1], STRIP.z0, PARK.aisle[2], STRIP.z1)
	-- Commerce Way's sidewalk straight across the drive, in its own material and at its height, its street edge
	-- sloped, 4 wider each side (the drive's two corners at the road cut back 4)
	local walks = WB.model(m, "Sidewalk")
	local notes = {}
	local n, lk, before = cutWalk(m0, CW_WALK[1], m1, CW_WALK[1] + KERB_RUN)
	if n > 0 or before then
		kerbRamp(walks, m0, CW_WALK[1], m1, CW_WALK[1] + KERB_RUN, "S", lk)
	else
		table.insert(notes, "Commerce Way's sidewalk wasn't found, its kerb isn't sloped")
	end
	-- paint: the east row's four stalls (the first accessible), the drop-off space, the bay (yellow, open to the
	-- drive's end), the end kept clear to the courier's door (yellow hatching), the drive's arrows
	local mk = WB.model(m, "Markings")
	for k = 1, 4 do
		local z = EASTROW.z0 + 9 * k
		WB.rect(mk, "StallLine", EASTROW.x0, z - 0.3, EASTROW.x1, z, WALK, WALK + 0.03, L.paint)
	end
	WB.rect(mk, "AccessibleStall", EASTROW.x0 + 1, EASTROW.z0 + 1, EASTROW.x1 - 1, EASTROW.z0 + 8, WALK, WALK + 0.02, L.blue)
	wheelchairSymbol(mk, (EASTROW.x0 + EASTROW.x1) / 2, EASTROW.z0 + 4.5, V(1, 0, 0))
	outline(mk, DROP.x0, DROP.z0, DROP.x1, DROP.z1, 0.3, L.paint)
	outline(mk, BAY.x0, BAY.z0, BAY.x1, BAY.z1, 0.3, L.yellow, "z0")
	for _, x in { -119, -116, -113, -110, -107 } do
		WB.strip(mk, "Hatch", V(x, 0, -705), V(x + 4, 0, -697), 0.3, WALK, WALK + 0.03, L.yellow)
	end
	arrow(mk, V(-121, 0, PARK.z0 + 1), V(0, 0, 1))
	arrow(mk, V(-113, 0, PARK.z0 + 10), V(0, 0, -1))
	-- the bin store at the car park's end: a pad, timber screens at its ends, two black bins and a blue one
	local bs = WB.model(m, "BinStore")
	local b0, b1, bz0, bz1 = BINS.x0, BINS.x1, BINS.z0, BINS.z1
	WB.rect(bs, "BinPad", b0, bz0, b1, bz1, WALK, WALK + 0.1, L.kerb)
	WB.rect(bs, "BinScreen", b0, bz0, b0 + 0.3, bz1, WALK + 0.1, WALK + 4.2, L.screen)
	WB.rect(bs, "BinScreen", b1 - 0.3, bz0, b1, bz1, WALK + 0.1, WALK + 4.2, L.screen)
	for k = 0, 2 do
		local x = b0 + 0.45 + k * 2.05
		WB.rect(bs, "Bin", x, bz1 - 2.6, x + 1.9, bz1 - 0.4, WALK + 0.1, WALK + 3.3, k == 2 and L.binBlue or L.binBlack)
		WB.rect(bs, "BinLid", x - 0.05, bz1 - 2.75, x + 1.95, bz1 - 0.35, WALK + 3.3, WALK + 3.45, L.lid)
	end
	-- signs: the P in the bed by the drive, the accessible stall's plate on the bank's wall, the drop-off's on the
	-- daycare's
	local sg = WB.model(m, "Signs")
	local ps = WB.model(sg, "ParkingSign")
	WB.rect(ps, "Post", P_SIGN.x - 0.12, P_SIGN.z - 0.12, P_SIGN.x + 0.12, P_SIGN.z + 0.12, BED, 7.2, L.post)
	local board = WB.rect(ps, "Board", P_SIGN.x - 1.8, P_SIGN.z - 0.15, P_SIGN.x + 1.8, P_SIGN.z + 0.15, 6.2, 8.4, L.signBlue)
	for _, fc in { Enum.NormalId.Front, Enum.NormalId.Back } do text(board, fc, "P", ROAD_FONT, WHITE) end
	local acc = onFace(sg, F.bankW, "AccessibleSign", EASTROW.z0 + 2.7, EASTROW.z0 + 6.3, 4.2, 6.0, 0, 0.12, L.signBlue)
	text(acc, outFace(F.bankW), "ACCESSIBLE\nPARKING", ROAD_FONT, WHITE)
	local drop = onFace(sg, F.careE, "DropOffSign", DROP.z0 + 4.7, DROP.z0 + 8.3, 4.6, 6.2, 0, 0.12, L.sage)
	text(drop, outFace(F.careE), "DROP-OFF", ROAD_FONT, WHITE)
	return WB.finish(m), string.format("the car park (plan A: the drive 16 wide, 5 stalls, the bay, the bin store, the signs); %d sidewalk piece%s cut and set aside%s",
		n, n == 1 and "" or "s", #notes > 0 and ("; " .. table.concat(notes, "; ")) or "")
end

----------------------------------------------------------------------------------------------------
-- The Yard (the daycare's)
----------------------------------------------------------------------------------------------------
-- The dog run's black railing (WillowCrescentPark's): two rails, pickets 0.6 apart, posts at its ends, `h` high
local function railing(parent, a, b, h, y)
	local d = b - a
	local len = d.Magnitude
	local f = CFrame.lookAt(a, b)
	local r = WB.model(parent, "Railing")
	for _, yy in { 0.6, h - 0.55 } do
		Build.box(r, "Rail", f, V(-0.08, y + yy, 0), V(0.08, y + yy + 0.16, -len), L.rail)
	end
	local n = math.max(2, math.floor(len / 0.6))
	for i = 1, n - 1 do
		local z = -len * i / n
		Build.box(r, "Picket", f, V(-0.05, y + 0.25, z - 0.05), V(0.05, y + h - 0.3, z + 0.05), L.rail)
	end
	for _, z in { 0, -len } do
		Build.box(r, "Post", f, V(-0.17, 0, z - 0.17), V(0.17, y + h, z + 0.17), L.rail)
	end
	return r
end
-- A double gate from a along dir, `width` wide: two leaves in their frames, closed, solid, a latch where they meet
local function gate(parent, a, dir, width, h, y)
	local g = WB.model(parent, "Gate", { Width = width })
	local half = width / 2
	for _, s in { 0, half } do
		local p = a + dir * s
		local f = CFrame.lookAt(p, p + dir)
		Build.box(g, "Frame", f, V(-0.08, y + 0.3, -0.1), V(0.08, y + h - 0.4, -0.25), L.rail)
		Build.box(g, "Frame", f, V(-0.08, y + 0.3, -(half - 0.25)), V(0.08, y + h - 0.4, -(half - 0.1)), L.rail)
		for _, yy in { 0.3, h - 0.55 } do
			Build.box(g, "Rail", f, V(-0.08, y + yy, -0.1), V(0.08, y + yy + 0.16, -(half - 0.1)), L.rail)
		end
		local k = math.max(2, math.floor(half / 0.6))
		for i = 1, k - 1 do
			local zz = -0.1 - (half - 0.2) * i / k
			Build.box(g, "Picket", f, V(-0.05, y + 0.3, zz - 0.05), V(0.05, y + h - 0.4, zz + 0.05), L.rail)
		end
	end
	local mid = a + dir * half
	Build.box(g, "Latch", CFrame.lookAt(mid, mid + dir), V(-0.12, y + 2.0, -0.1), V(0.12, y + 2.4, 0.1), L.rail)
	return g
end

-- the A-frame: two timber boards up to a peak 3 high, non-slip slats across them
local function aFrame(parent)
	local m = WB.model(parent, "AFrame")
	local x0, x1, z0, z1 = -166, -157, -712, -709.5
	local xm, top = (x0 + x1) / 2, WALK + 3.0
	for _, e in { x0, x1 } do
		local board = slopeBoard(m, "Board", e, WALK, xm, top, 0.24, z0, z1, L.ramp)
		local len = board.Size.X
		for k = 1, 5 do
			Build.part(m, "Slat", V(0.14, 0.08, z1 - z0 - 0.2), board.CFrame * CFrame.new(-len / 2 + len * k / 6, 0.16, 0), L.slat)
		end
	end
	WB.rect(m, "Peak", xm - 0.25, z0, xm + 0.25, z1, top - 0.1, top + 0.15, L.slat)
	return m
end

-- the splash pool: a low blue wall round a pale floor, its water a surface (walk-through), on its paved pad
local function splashPool(parent)
	local m = WB.model(parent, "SplashPool")
	local c, r = V(POOL.x, 0, POOL.z), POOL.r
	local y0 = PAD_Y
	WB.disc(m, "PoolFloor", c, r - 0.2, y0, y0 + 0.1, L.poolFloor)
	local n = 14
	for k = 0, n - 1 do
		local th = 2 * math.pi * (k + 0.5) / n
		local p = c + V(math.cos(th), 0, math.sin(th)) * (r - 0.15)
		local len = 2 * r * math.sin(math.pi / n) * 1.08
		Build.part(m, "PoolWall", V(len, 0.9, 0.3), CFrame.lookAt(V(p.X, y0 + 0.45, p.Z), V(c.X, y0 + 0.45, c.Z)), L.poolWall)
	end
	WB.disc(m, "Water", c, r - 0.3, y0 + 0.55, y0 + 0.6, L.water)
	return m
end

-- the shade sail: a smooth triangle (no Fabric) on three posts of different heights
local function shadeSail(parent)
	local m = WB.model(parent, "ShadeSail")
	local cx, cz, cy = 0, 0, 0
	for _, s in SAIL do cx, cz, cy = cx + s[1] / 3, cz + s[2] / 3, cy + s[3] / 3 end
	local pts = {}
	for _, s in SAIL do
		post(m, "Post", s[1], s[2], WALK, s[3] + 0.35, 0.4, L.sailPost)
		local p = V(s[1], s[3], s[2])
		table.insert(pts, p + (V(cx, cy, cz) - p).Unit * 0.35)
	end
	WB.triangle(m, "Sail", pts[1], pts[2], pts[3], 0.08, L.sail)
	return m
end

-- option A's path to the Commons Loop: 6 wide, in the square's pavers, from the walk-out gate (0.8) down to the
-- Loop's top (0.3) over its 23
local function dogPath(parent)
	local m = WB.model(parent, "DogPath")
	local p = DOGPATH
	local y0, y1, thick = WALK, p.loopTop, 0.8
	local len = math.sqrt((p.z1 - p.z0) ^ 2 + (y0 - y1) ^ 2)
	local n = V(0, p.z1 - p.z0, y0 - y1).Unit -- up, leaning the way it falls
	local top = V((p.x0 + p.x1) / 2, (y0 + y1) / 2, (p.z0 + p.z1) / 2)
	Build.part(m, "Path", V(p.x1 - p.x0, thick, len), CFrame.fromMatrix(top - n * (thick / 2), V(1, 0, 0), n), L.pavers)
	WB.noGrass(m, p.x0, p.z0, p.x1, p.z1)
	return m
end

local function yard()
	local hit = inTheWay({ { YARD.x0, YARD.z0, YARD.x1, YARD.z1, "yard" } })
	if hit then return 0, "NOT BUILT, nothing touched: in the way: " .. hit end
	local pathHit = inTheWay({ { DOGPATH.x0, DOGPATH.z0, DOGPATH.x1, DOGPATH.z1, "dog path's place" } })
	clearGreybox()
	local m = section(placeModel(PLACES.care), "Yard")
	local y, h = WALK, YARD.h
	-- artificial grass, the paved pad round the pool
	WB.rect(m, "Turf", YARD.x0, YARD.z0, YARD.x1, YARD.z1, 0, WALK, L.turf)
	WB.noGrass(m, YARD.x0, YARD.z0, YARD.x1, YARD.z1)
	WB.rect(m, "PoolPad", POOLPAD[1], POOLPAD[2], POOLPAD[3], POOLPAD[4], 0, PAD_Y, L.pavers)
	-- the fence, 5 high, round it (the daycare's back wall is its north side), the walk-out gate at its south-east
	local fence = WB.model(m, "Fence")
	local x0, x1, z0, z1, g0, g1 = YARD.x0, YARD.x1, YARD.z0, YARD.z1, YARD.gate[1], YARD.gate[2]
	for _, run in {
		{ V(x0, 0, z0), V(x0, 0, z1) }, { V(x0, 0, z1), V(g0, 0, z1) }, { V(g1, 0, z1), V(x1, 0, z1) },
		{ V(x1, 0, z1), V(x1, 0, z0) }, { V(x0, 0, z0), V(CARE.x0, 0, z0) }, { V(CARE.x1, 0, z0), V(x1, 0, z0) },
	} do
		railing(fence, run[1], run[2], h, y)
	end
	gate(fence, V(g0, 0, z1), V(1, 0, 0), g1 - g0, h, y).Name = "WalkOutGate"
	-- the two gates in a row: the yard door, then the pen's gate 3 on, between two short railings
	local pen = WB.model(m, "Pen")
	railing(pen, V(PEN.x0, 0, PEN.z0), V(PEN.x0, 0, PEN.z1), h, y)
	railing(pen, V(PEN.x1, 0, PEN.z0), V(PEN.x1, 0, PEN.z1), h, y)
	gate(pen, V(PEN.x0, 0, PEN.z1), V(1, 0, 0), PEN.x1 - PEN.x0, h, y).Name = "PenGate"
	-- the agility pieces: the tunnel (the library's), the A-frame, three jumps
	local ag = WB.model(m, "Agility")
	local tunnel = asset(ag, "AgilityTunnelCandidate", V(-177.6, WALK, -708.5), V(1, 0, 0), nil, true)
	if tunnel then tunnel.Name = "Tunnel" else piecePlace(ag, "AgilityTunnelCandidate", V(-177.6, WALK, -708.5), V(1, 0, 0)) end
	aFrame(ag)
	for _, x in JUMPS do
		local j = WB.model(ag, "Jump")
		local z = -712.25
		for _, s in { -1.5, 1.5 } do
			WB.rect(j, "Upright", x + s - 0.12, z - 0.12, x + s + 0.12, z + 0.12, WALK, WALK + 2.8, L.jumpPost)
			WB.rect(j, "Foot", x + s - 0.2, z - 0.6, x + s + 0.2, z + 0.6, WALK, WALK + 0.15, L.jumpPost)
		end
		Build.part(j, "Bar", V(2.76, 0.2, 0.2), CFrame.new(x, WALK + 1.4, z), with(L.jumpBar, { shape = CYL }))
	end
	splashPool(m)
	shadeSail(m)
	-- the bench by the west fence, the tap on the back wall by the bowls, the bowls' places, the bag station and its
	-- bin by the walk-out gate (the 6 x 6 where two dogs wait is left clear)
	local bench = WB.bench(m, V(-186, WALK, -714), V(-180, WALK, -714))
	if bench then bench.Name = "YardBench" end
	local tap, tapSize = asset(m, "TradeFaucet", V(-166.7, 2.6, CARE.z1), V(0, 0, 1), nil, false)
	if tap then
		tap:PivotTo(tap:GetPivot() + V(0, 0, tapSize.Z / 2))
		tap.Name = "Tap"
	else
		piecePlace(m, "TradeFaucet", V(-166.7, 2.6, CARE.z1), V(0, 0, 1))
	end
	for i, b in BOWLS do piecePlace(m, "DogWaterBowl", V(b[1], WALK, b[2]), V(0, 0, 1), { Bowl = i }) end
	local bag = asset(m, "ParkDogBagStation", V(-147.7, WALK, -697.0), V(0, 0, -1), 4.6, true)
	if bag then bag.Name = "BagStation" end
	local note = ""
	if pathHit then
		note = "; the dog path NOT BUILT, in the way: " .. pathHit
	else
		dogPath(m)
	end
	return WB.finish(m), "the yard: the fence and its gates, the agility pieces, the pool on its pad, the sail" .. (pathHit and "" or ", the path to the Loop") .. note
end

----------------------------------------------------------------------------------------------------
local SECTIONS = { { "Shell", shell }, { "Site", site }, { "CarPark", carPark }, { "Yard", yard } }

function BD.build(which)
	which = which or "All"
	table.clear(missing)
	local out = {}
	for _, s in SECTIONS do
		if which == "All" or which == s[1] then
			local n, note = s[2]()
			table.insert(out, string.format("%s: %s (%d parts)", s[1], note or "", n))
		end
	end
	local gone = {}
	for kind, n in missing do table.insert(gone, string.format("%s x%d", kind, n)) end
	table.sort(gone)
	if #gone > 0 then table.insert(out, "NOT IN THE LIBRARY: " .. table.concat(gone, ", ")) end
	local line = "[BankAndDaycare] " .. table.concat(out, " | ")
	print(line)
	return line
end

function BD.report()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(BD.NAME)
	if not r then return "[BankAndDaycare] not built" end
	local out = {}
	for _, key in { "bank", "care" } do
		local p = PLACES[key]
		local m = r:FindFirstChild(p.model)
		if m then
			local parts, lights, shadows, glass, washed = 0, 0, 0, 0, 0
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					parts += 1
					if d.Name == "Glass" then
						glass += 1
						if d.CFrame.Position.Y + d.Size.Y / 2 <= 12.01 then washed += 1 end
					end
				elseif d:IsA("Light") then
					lights += 1
					if d.Shadows then shadows += 1 end
				end
			end
			table.insert(out, string.format("%s %d parts, %d lights (%d shadows), %d Glass (%d to 12)", p.name, parts, lights, shadows, glass, washed))
		end
	end
	for _, name in { "Site", "CarPark" } do
		local s = r:FindFirstChild(name)
		if s then table.insert(out, string.format("%s %d parts", name, WB.countParts(s))) end
	end
	local kept = keptFolder()
	table.insert(out, string.format("%d pieces set aside", kept and #kept:GetChildren() or 0))
	local line = "[BankAndDaycare] " .. table.concat(out, " | ")
	print(line)
	return line
end

function BD.remove()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(BD.NAME)
	if r then r:Destroy() end
	local back, lost = restore()
	local line = string.format("[BankAndDaycare] removed%s; %d pieces put back%s", r and "" or " (it wasn't built)", back, lost > 0 and string.format(", %d kept in GreyboxReplaced.%s", lost, BD.KEY) or "")
	print(line)
	return line
end

return BD
