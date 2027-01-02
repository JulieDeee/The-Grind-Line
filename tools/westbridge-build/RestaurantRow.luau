--!nocheck
-- Restaurant Row (site 17): four places facing Bridge Square from its south side, between the boulevard and the
-- event space, built to the approved drawing (Julie, 2026-12-31: "approve the restaurant row drawings",
-- docs/world/APPROVALS_2026-12-31.md item 6; picture 48, docs/world/westbridge/48-restaurant-row.svg, from
-- tools/westbridge-plan/downtown-sites.luau; the plan docs/world/DOWNTOWN_SITES_17_18_22.md section 1):
--   Fountain Coffee   x 40 to 70    red brick, two storeys, a deep green shopfront, a striped awning
--   Buttercup Bakery  x 70 to 110   cream render under a curved Dutch gable, a powder-blue shopfront
--   Piazza Kitchen    x 110 to 150  ochre plaster, three arched doors, green shutters, a tile roof
--   WB Grill          x 150 to 190  dark brick, black steel windows, a steel canopy with its name
-- The shells meet Interior Design's plan of the insides (tools/westbridge-plan/restaurant-row-interiors.luau): outer
-- walls 1 thick, inside faces at z -904 and -873, the party walls 69.5 to 70.5, 109.5 to 110.5 and 149.5 to 150.5,
-- the end walls' inside faces at x 41 and 189; its front and back doors.
-- Built in stages, each its own section (Executive Development, 2026-12-31): Shell (the four places' walls, floors,
-- roofs and fronts), Site (the frontage walk, the corner strip, the east strip), Terraces (on the square's south
-- walk), Lane (the back yards, the service lane and the drive, with Transportation & Logistics' three kerbs:
-- docs/world/RESTAURANT_ROW_VANS.md, Executive Development's ruling of 2026-12-31), Inside (Interior Design's plan,
-- picture 51, by Gameplay's names for the wiping jobs: its own module, RestaurantRowInside.luau, 2027-01-01).
-- Rules (section 1.6): each place under 2,000 parts and 16 lights, none casting shadows; signs glow by their
-- material, no Metal on anything seen (it reads brass on phones), no Fabric on awnings; doors 4 wide; each place its
-- own model; its fixed panes named "Glass" (washed where their tops are 12 or lower; door leaves are DoorGlass, not
-- washed); awnings and canopies 6 deep at most; they, the balconies and the blade signs walk-through (nobody stands
-- on them to reach a roof); a WorkEntrance at each front door. No customers, jobs, pay or JobType: the WorkEntrances' Site is the place's name, read by nothing yet.
-- The four pieces still to be generated (Julie's yes) get marked places, so nothing waits on them: Model
-- "PiecePlace" (Piece = Parasol, EspressoMachine, BarStool or PizzaOven), pivot where the piece stands, facing its
-- front. Grind Line Test ONLY; runs inside the kit clone (README.md):
--   require(kit.RestaurantRow).build("Shell")   -- or "Site", "Terraces", "Lane", "Inside" (after the Shell), "All"
--   require(kit.RestaurantRow).report()          -- read-only
--   require(kit.RestaurantRow).remove()          -- takes it all out and puts back what it set aside
-- What it sets aside (never deletes) goes to ServerStorage.GreyboxReplaced.RestaurantRow, each piece with its old
-- place (RR_From): the greybox's site 17 (its volume and roof), Bridge Square's four walk benches, and the two
-- sidewalks the Lane crosses (the boulevard's east walk and Commerce Way's north walk), whose pieces outside the
-- openings (RR_Cut) stand in their place until remove() puts the whole walks back.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local K = require(script.Parent.CPKit)
local Scene = require(script.Parent.Scene)

local RR = {}
local V, rgb = WB.V, WB.rgb
local wall, onFace = K.wall, K.onFace
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball
RR.NAME = "RestaurantRow"
RR.KEY = "RestaurantRow"

----------------------------------------------------------------------------------------------------
-- The plan (picture 48)
----------------------------------------------------------------------------------------------------
local FRONT, BACK = -905, -872 -- the outside faces
local IN_F, IN_B = -904, -873 -- the inside faces (Interior Design's)
local FLOOR = 0.8 -- level with the square and the frontage walk
local CEIL0, CEIL1 = 12.0, 12.6 -- the ground floor's ceiling; the closed upper floor above
local FRONTAGE = { x0 = 30, x1 = 190, z0 = -910, z1 = -905 } -- the row's own walk, in the square's pavers
local CORNER = { x0 = 30, x1 = 40, z0 = -905, z1 = -862 } -- the paved corner strip: the way on foot to the back yards
-- the planted strip at the east end, beside the drive: it stops 3 short of the lane (z -865, not -862), so a cargo van
-- backing into the grill's bay clears it (Transportation & Logistics' third kerb, Executive Development's ruling)
local EAST = { x0 = 190, x1 = 196, z0 = -910, z1 = -865 }

local PLACES = {
	{ key = "coffee", model = "FountainCoffee", name = "Fountain Coffee", kind = "Coffee shop", x0 = 40, x1 = 70, top = 25.6,
		door = { 41.3, 45.9 }, back = { 51, 55 } },
	{ key = "bakery", model = "ButtercupBakery", name = "Buttercup Bakery", kind = "Bakery", x0 = 70, x1 = 110, top = 20.2,
		door = { 87.5, 92.5 }, back = { 81, 85 } },
	{ key = "trattoria", model = "PiazzaKitchen", name = "Piazza Kitchen", kind = "Trattoria", x0 = 110, x1 = 150, top = 22.4,
		door = { 127.5, 132.5 }, back = { 133, 137 } },
	{ key = "grill", model = "WBGrill", name = "WB Grill", kind = "Grill", x0 = 150, x1 = 190, top = 27.0,
		door = { 182.9, 187.5 }, back = { 173, 177 } },
}
RR.PLACES = PLACES
-- the inside, between the walls (the party walls split down their middles: each place owns its half)
local function inside(p)
	return (p.x0 == 40 and 41 or p.x0 + 0.5), (p.x1 == 190 and 189 or p.x1 - 0.5)
end

----------------------------------------------------------------------------------------------------
-- Looks (picture 48's colours)
----------------------------------------------------------------------------------------------------
local M = Enum.Material
local function look(r, g, b, mat, extra)
	local t = { color = rgb(r, g, b), finish = { material = mat or M.SmoothPlastic } }
	for k, v in extra or {} do t[k] = v end
	return t
end
local FINE = { collide = false, shadow = false } -- small trim: walk-through, no shadow
-- the bakery's window boxes: the flowers stand on the box's top (12.9 to 13.6, 0.7 out from the wall), their
-- middles 0.4 out so they spill a little over its front, at 0.6 of their bed height (the phlox 1.08 tall,
-- the catmint 0.9; about 1.17 across, so three fill the 4.2 box)
local BOX_SOIL, BOX_FLOWER = 13.58, { out = 0.4, scale = 0.6 }
local L = {
	brick = look(156, 74, 58, M.Brick), brickDark = look(122, 54, 40, M.Brick),
	stone = look(214, 206, 190, M.Limestone), stoneDark = look(179, 168, 143, M.Limestone),
	green = look(47, 74, 58), greenDark = look(37, 57, 46), gold = look(217, 180, 90),
	-- (the bakery's. Ready for Julie's yes, not used yet: a warmer cream, rgb(250, 222, 168): beside today's on the shaded
	-- front in Studio, today's reads a cool grey and this the warmest and least green of four tried, 2027-01-01)
	cream = look(239, 227, 198, M.Plaster), white = look(246, 244, 238), blue = look(134, 169, 196), navy = look(43, 63, 92),
	ochre = look(211, 151, 95, M.Plaster), travertine = look(232, 210, 180, M.Limestone), tiles = look(166, 83, 58, M.ClayRoofTiles),
	terracotta = look(166, 83, 58), shutter = look(65, 96, 63), slat = look(47, 74, 46), bracket = look(90, 58, 42, M.Wood),
	charBrick = look(77, 63, 58, M.Brick), archBrick = look(106, 86, 80, M.Brick), granite = look(59, 60, 66, M.Granite),
	steel = look(42, 43, 47, M.SmoothPlastic, { reflectance = 0.03 }), -- black steel, painted (no Metal: it reads brass on phones)
	iron = look(34, 34, 36, M.SmoothPlastic, FINE),
	charcoal = look(56, 50, 46, M.Plastic), -- WB Grill's back door leaf: its black steel read navy indoors in play
	glass = look(157, 183, 198, M.Glass, { transparency = 0.5, reflectance = 0.12 }), -- Copper Spoon's
	leaf = look(157, 183, 198, M.Glass, { transparency = 0.5, reflectance = 0.12, collide = false }), -- a door leaf: walk through
	roundGlass = look(70, 92, 112, M.Glass, { transparency = 0.2, reflectance = 0.2, collide = false, shadow = false }),
	blind = look(233, 228, 216, M.SmoothPlastic, FINE),
	shade = look(255, 226, 170, M.Neon, FINE), -- a window lamp's shade, lit by its material
	lamp = look(243, 217, 138, M.Neon, FINE),
	membrane = look(141, 145, 150, M.Concrete), ceiling = look(244, 242, 236, M.Plaster),
	soil = look(84, 60, 42, M.Ground, FINE),
	-- the floors: each place's front-of-house finish from Interior Design's plan (the back rooms' go in with the insides)
	oak = look(200, 170, 128, M.WoodPlanks), creamTile = look(238, 231, 214, M.CeramicTiles),
	cotto = look(220, 164, 126, M.CeramicTiles), polished = look(186, 183, 177, M.Concrete),
	pavers = look(216, 205, 180, M.Pavement), -- the square's (the Enterprise Center's)
	lawn = WB.Look.lawn,
	ghost = { transparency = 1, collide = false, shadow = false },
}
local SIGN = {
	coffee = Font.new("rbxasset://fonts/families/Balthazar.json", Enum.FontWeight.Regular),
	bakery = Font.new("rbxasset://fonts/families/JosefinSans.json", Enum.FontWeight.Bold),
	trattoria = Font.new("rbxasset://fonts/families/RomanAntique.json", Enum.FontWeight.Regular),
	grill = Font.new("rbxasset://fonts/families/BuilderExtended.json", Enum.FontWeight.Bold),
}

----------------------------------------------------------------------------------------------------
-- Helpers
----------------------------------------------------------------------------------------------------
-- the faces: a runs along x on the front and back, along z on the ends; out +1 or -1
local F = { runsX = true, t = FRONT, out = -1 }
local BK = { runsX = true, t = BACK, out = 1 }
local W = { runsX = false, t = 40, out = -1 }
local E = { runsX = false, t = 190, out = 1 }
local function outFace(f)
	if f.runsX then return f.out > 0 and Enum.NormalId.Back or Enum.NormalId.Front end
	return f.out > 0 and Enum.NormalId.Right or Enum.NormalId.Left
end
-- a point on face f: a along it, y up, d out from it
local function fp(f, a, y, d)
	local t = f.t + f.out * d
	return if f.runsX then V(a, y, t) else V(t, y, a)
end
-- with(a, b): a look with b's fields over a's
local function with(a, b)
	local t = table.clone(a)
	for k, v in b do t[k] = v end
	return t
end
local function named(p, name)
	if p then p.Name = name end
	return p
end

-- lettering on a part's face (WB.signText), kept inside its board; `glow` lights it by itself (no light)
local function text(part, face, s, font, color, glow)
	local gui = WB.signText(part, face, s, font, color, 40)
	if glow then
		gui.LightInfluence = 0
		gui.Brightness = glow
	end
	local lab = gui:FindFirstChildOfClass("TextLabel")
	lab.Size = UDim2.fromScale(0.94, 0.8)
	lab.Position = UDim2.fromScale(0.03, 0.1)
	return gui
end
-- letters on face f between a0 and a1, y0 to y1: on a board (`board`), or straight on the wall
local function lettering(parent, f, a0, a1, y0, y1, s, font, color, board, d, glow)
	local p = onFace(parent, f, board and "SignBoard" or "Lettering", a0, a1, y0, y1, d or 0, (d or 0) + 0.1, board or L.ghost)
	if not board then p.CanQuery = false end
	text(p, outFace(f), s, font, color, glow)
	return p
end

-- A window in a wall opening a0..a1, y0..y1 on face f: the pane set back (named Glass), a frame round it, `cols`
-- columns of glazing bars and rails at the heights given. o: frame (look), fw (frame width), d (how far the frame
-- stands proud of the pane, default 0.12), name (the pane's name)
local function window(parent, f, a0, a1, y0, y1, o)
	o = o or {}
	local fr, fw = o.frame or L.white, o.fw or 0.3
	local pane = onFace(parent, f, o.name or "Glass", a0, a1, y0, y1, -0.55, -0.45, o.glass or L.glass)
	local d0, d1 = -0.62, -0.32
	for _, s in { { a0, a0 + fw, y0, y1 }, { a1 - fw, a1, y0, y1 }, { a0, a1, y1 - fw, y1 }, { a0, a1, y0, y0 + fw } } do
		onFace(parent, f, "Frame", s[1], s[2], s[3], s[4], d0, d1, fr)
	end
	local cols = o.cols or 1
	for k = 1, cols - 1 do
		local a = a0 + k * (a1 - a0) / cols
		onFace(parent, f, "Bar", a - fw * 0.35, a + fw * 0.35, y0, y1, -0.6, -0.4, fr)
	end
	for _, y in o.rails or {} do onFace(parent, f, "Rail", a0, a1, y - fw * 0.4, y + fw * 0.4, -0.6, -0.4, fr) end
	return pane
end

-- A door in a wall opening a0..a1 from the floor: two walk-through leaves (DoorGlass, not washed) under a transom
-- rail at `transom`, the transom light above it a fixed pane (Glass) to `top`; a kick plate, push bars.
local function door(parent, f, a0, a1, transom, top, fr)
	local m = WB.model(parent, "Door")
	local fw = 0.3
	local mid = (a0 + a1) / 2
	for _, s in { { a0, mid }, { mid, a1 } } do
		onFace(m, f, "DoorGlass", s[1] + fw, s[2] - 0.05, FLOOR + 0.9, transom - 0.12, -0.55, -0.45, L.leaf)
		for _, b in { { s[1], s[1] + fw }, { s[2] - fw * 0.5, s[2] } } do
			onFace(m, f, "Stile", b[1], b[2], FLOOR, transom, -0.62, -0.38, with(fr, FINE))
		end
		onFace(m, f, "KickPlate", s[1] + fw, s[2] - 0.05, FLOOR, FLOOR + 0.9, -0.62, -0.38, with(fr, FINE))
		onFace(m, f, "PushBar", s[1] + 0.7, s[2] - 0.6, 3.6, 3.8, -0.36, -0.28, L.iron)
	end
	onFace(m, f, "Rail", a0, a1, transom - 0.15, transom + 0.15, -0.62, -0.38, fr)
	if top > transom + 0.4 then window(m, f, a0, a1, transom + 0.15, top, { frame = fr, fw = 0.25 }) end
	return m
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
	local cf = CFrame.fromMatrix((p0 + p1) / 2, along, across)
	return Build.part(parent, name, V(len, h, math.abs(d1 - d0)), cf, lk)
end

-- A round-headed opening in face f's wall (t0..t1 thick): its sides a0..a1 (= the centre ± r) straight up to the
-- springing `ys`, a half circle above (top ys + r). The wall's hole is the whole rectangle a0..a1 to ys + r: this
-- fills its two top corners (the spandrels) with the wall's look, and sets a ring of `ring` look (w wide) round the
-- curve, standing proud. Returns the hole.
local ARC = 8 -- straight pieces to a half circle
local function arch(parent, f, xc, r, ys, wallLook, ring, w, keystone)
	local tm = f.t - f.out * 0.5 -- the wall's middle plane
	local function at(a, y) return if f.runsX then V(a, y, tm) else V(tm, y, a) end
	local pts = {}
	for k = 0, ARC do
		local th = math.pi * k / ARC
		table.insert(pts, { xc + r * math.cos(th), ys + r * math.sin(th) })
	end
	for k = 1, ARC do
		local c = if k <= ARC / 2 then { xc + r, ys + r } else { xc - r, ys + r }
		local p, q = pts[k], pts[k + 1]
		WB.triangle(parent, "Spandrel", at(c[1], c[2]), at(p[1], p[2]), at(q[1], q[2]), 1, wallLook)
	end
	if ring then
		local rr = r + w / 2
		for k = 1, ARC do
			local th0, th1 = math.pi * (k - 1) / ARC, math.pi * k / ARC
			local grow = 1.06
			local thm = (th0 + th1) / 2
			local half = rr * math.sin((th1 - th0) / 2) * grow
			local cx, cy = xc + rr * math.cos(thm), ys + rr * math.sin(thm)
			-- the piece runs along the curve's tangent at its middle
			local ta, ty = -math.sin(thm), math.cos(thm)
			slant(parent, "Arch", f, cx - ta * half, cy - ty * half, cx + ta * half, cy + ty * half, w, 0, 0.22, ring)
		end
		if keystone then onFace(parent, f, "Keystone", xc - 0.55, xc + 0.55, ys + r - 0.15, ys + r + w + 0.25, 0, 0.32, ring) end
	end
	return { xc - r, xc + r, FLOOR, ys + r }
end

-- glazing bars fanning out over a round head's light (in the pane's plane)
local function fanBars(parent, f, xc, r, ys, fr, n)
	for k = 1, n - 1 do
		local th = math.pi * k / n
		slant(parent, "Bar", f, xc, ys, xc + r * math.cos(th), ys + r * math.sin(th), 0.12, -0.6, -0.4, fr)
	end
end

-- the closed upper floor: a drawn blind behind each upper window (as at Town Hall)
local function blind(parent, f, a0, a1, y0, y1)
	return onFace(parent, f, "Blind", a0 - 0.05, a1 + 0.05, y0, y1, -1.4, -1.3, L.blind)
end
-- a lamp in an upper window, on the sill in front of the blind (its shade lit by its material, no light)
local function windowLamp(parent, f, a, y)
	local m = WB.model(parent, "WindowLamp")
	local c = fp(f, a, y, -1.05)
	Build.part(m, "Base", V(0.26, 0.2, 0.26), CFrame.new(c + V(0, 0.1, 0)), with(L.iron, {}))
	Build.part(m, "Stem", V(0.08, 0.6, 0.08), CFrame.new(c + V(0, 0.5, 0)), with(L.iron, {}))
	Build.part(m, "Shade", V(0.5, 0.42, 0.5), CFrame.new(c + V(0, 0.98, 0)), L.shade)
	return m
end

-- A sash window (the coffee shop's upper floor): stone lintel and sill, a meeting rail, a blind behind
local function sash(parent, f, xc, w, y0, y1, rail, lintel, sill, fr)
	window(parent, f, xc - w / 2, xc + w / 2, y0, y1, { frame = fr or L.white, cols = 2, rails = { rail }, fw = 0.26 })
	onFace(parent, f, "Lintel", xc - w / 2 - 0.5, xc + w / 2 + 0.5, y1, y1 + 0.8, 0, 0.2, lintel)
	onFace(parent, f, "Sill", xc - w / 2 - 0.3, xc + w / 2 + 0.3, y0 - 0.6, y0, -0.5, 0.35, sill)
	blind(parent, f, xc - w / 2, xc + w / 2, y0, y1)
end

-- A striped awning a0..a1 on face f: fixed to the wall at `y`, `depth` out, its front edge `drop` lower, a valance
-- below the front edge; stripes `n` across. Scallops hang under the valance where `scallop` is set. Walk-through,
-- as every awning and canopy here (2027-01-01, in Studio): from a terrace table a player could jump onto one, and
-- from there by the sills and ledges above to a roof; nobody stands on them now.
local function awning(parent, f, a0, a1, y, depth, drop, n, c1, c2, scallop)
	local m = WB.model(parent, "Awning", { Depth = depth })
	local w = (a1 - a0) / n
	local len = math.sqrt(depth * depth + drop * drop)
	for k = 0, n - 1 do
		local lk = with(if k % 2 == 0 then c1 else c2, { shadow = true, collide = false })
		local a = a0 + (k + 0.5) * w
		-- the sloped cover: from the wall (d 0, y) down to the front (d depth, y - drop)
		local p0, p1 = fp(f, a, y, 0), fp(f, a, y - drop, depth)
		-- its local Z runs down the slope, its top faces up
		local along = (p1 - p0).Unit
		local side = if f.runsX then V(1, 0, 0) else V(0, 0, 1)
		if along:Cross(side).Y < 0 then side = -side end
		Build.part(m, "Cover", V(w + 0.02, 0.12, len), CFrame.fromMatrix((p0 + p1) / 2, side, along:Cross(side), -along), lk)
		onFace(m, f, "Valance", a - w / 2 - 0.01, a + w / 2 + 0.01, y - drop - 0.7, y - drop, depth - 0.06, depth + 0.06, with(lk, FINE))
		if scallop then
			local s = fp(f, a, y - drop - 0.7, depth)
			Build.part(m, "Scallop", V(0.12, w * 0.98, w * 0.98), CFrame.new(s) * CFrame.Angles(0, if f.runsX then math.pi / 2 else 0, 0), with(lk, { shape = CYL, collide = false, shadow = false }))
		end
	end
	-- the arms: two thin black rods from the wall to the front edge
	for _, a in { a0 + 0.3, a1 - 0.3 } do
		local p0, p1 = fp(f, a, y - drop - 1.4, 0.05), fp(f, a, y - drop, depth - 0.1)
		Build.part(m, "Arm", V(0.1, 0.1, (p1 - p0).Magnitude), CFrame.lookAt((p0 + p1) / 2, p1), L.iron)
	end
	return m
end

-- A blade sign standing out from face f at a, y0 to y1: an iron bracket, a board with the name on both faces
local function blade(parent, f, a, y0, y1, out, board, s, font, color)
	local m = WB.model(parent, "BladeSign")
	local t0, t1 = 0.5, out
	local p = if f.runsX
		then WB.rect(m, "Board", a - 0.12, math.min(f.t + f.out * t0, f.t + f.out * t1), a + 0.12, math.max(f.t + f.out * t0, f.t + f.out * t1), y0, y1 - 0.35, board)
		else WB.rect(m, "Board", math.min(f.t + f.out * t0, f.t + f.out * t1), a - 0.12, math.max(f.t + f.out * t0, f.t + f.out * t1), a + 0.12, y0, y1 - 0.35, board)
	p.CastShadow = false
	p.CanCollide = false -- nobody perches on a blade sign (its top was a step up to the cornices)
	for _, face in (if f.runsX then { Enum.NormalId.Left, Enum.NormalId.Right } else { Enum.NormalId.Front, Enum.NormalId.Back }) do text(p, face, s, font, color, 1) end
	onFace(m, f, "Bracket", a - 0.08, a + 0.08, y1 - 0.25, y1, 0, out + 0.2, L.iron)
	onFace(m, f, "WallPlate", a - 0.3, a + 0.3, y0 - 0.2, y1 + 0.2, 0, 0.1, L.iron)
	return m
end

-- a box over the inside (u0..u1 in x), y0..y1, from the inside faces
local function slab(parent, name, x0, x1, y0, y1, lk)
	return WB.rect(parent, name, x0, IN_F, x1, IN_B, y0, y1, lk)
end

-- a wall's top coping on face f
local function coping(parent, f, a0, a1, y, lk)
	return onFace(parent, f, "Coping", a0, a1, y, y + 0.6, -1.15, 0.35, lk)
end

-- the back of each place: its wall with the back door (4 wide, a walk-through steel leaf, a canopy and a lamp lit
-- by its material), upper windows with blinds, the coping at the top
local function backWall(m, p, wallLook, top, uppers, frameLook, leafLook)
	local holes = { { p.back[1], p.back[2], FLOOR, 8.4 } }
	for _, a in uppers do table.insert(holes, { a - 1.5, a + 1.5, 15, 19.5 }) end
	wall(m, "BackWall", true, p.x0, p.x1, BACK - 1, BACK, 0, top, holes, wallLook)
	local d = WB.model(m, "BackDoor", { Width = p.back[2] - p.back[1] })
	onFace(d, BK, "DoorLeaf", p.back[1] + 0.25, p.back[2] - 0.25, FLOOR, 8.15, -0.55, -0.45, with(leafLook or frameLook, { collide = false }))
	for _, s in { { p.back[1], p.back[1] + 0.25, FLOOR, 8.4 }, { p.back[2] - 0.25, p.back[2], FLOOR, 8.4 }, { p.back[1], p.back[2], 8.15, 8.4 } } do
		onFace(d, BK, "Frame", s[1], s[2], s[3], s[4], -0.62, -0.32, with(frameLook, FINE)) -- walk-through: 4 clear
	end
	onFace(d, BK, "PushBar", p.back[1] + 0.6, p.back[2] - 0.6, 3.6, 3.8, -0.36, -0.28, L.iron)
	onFace(d, BK, "Canopy", p.back[1] - 0.8, p.back[2] + 0.8, 9.0, 9.25, 0, 2.2, with(L.steel, { collide = false })) -- walk-through (a jump from the bins)
	onFace(d, BK, "Lamp", (p.back[1] + p.back[2]) / 2 - 0.35, (p.back[1] + p.back[2]) / 2 + 0.35, 9.6, 10.4, 0, 0.35, L.lamp)
	for _, a in uppers do
		window(m, BK, a - 1.5, a + 1.5, 15, 19.5, { frame = frameLook, cols = 1, rails = { 17.4 }, fw = 0.22 })
		blind(m, BK, a - 1.5, a + 1.5, 15, 19.5)
	end
	coping(m, BK, p.x0, p.x1, top - 0.6, L.stoneDark)
end

-- the floor, the ground floor's ceiling and the roof deck of a place
local function floors(m, p, floorLook, roofY)
	local a, b = inside(p)
	slab(m, "Floor", a, b, 0, FLOOR, floorLook)
	slab(m, "Ceiling", a, b, CEIL0, CEIL1, L.ceiling)
	if roofY then slab(m, "Roof", a, b, roofY - 0.6, roofY, L.membrane) end
end

-- a place's half of a party wall (or its end wall) at x, from z FRONT+1 to BACK-1: x0..x1 thick
local function sideWall(m, name, x0, x1, top, lk, holes)
	return wall(m, name, false, IN_F, IN_B, x0, x1, 0, top, holes, lk)
end

----------------------------------------------------------------------------------------------------
-- The places' fronts
----------------------------------------------------------------------------------------------------
local FRONTS = {}

-- Fountain Coffee: red brick, two storeys, a stone cornice; a deep green shopfront with gold letters, display
-- windows with transom lights; a green-and-cream striped awning; three sash windows above; its door on the corner
-- and a window on the boulevard side
function FRONTS.coffee(m, p)
	local x0, x1 = p.x0, p.x1
	local DISPLAY = { { 48.0, 57.2 }, { 58.2, 68.6 } }
	local UP = { 46, 55, 64 }
	local SIDE = { -900, -892 } -- the window on the boulevard (west) side
	local SIDE_UP = { -898, -886, -876 }
	local holes = { { p.door[1], p.door[2], FLOOR, 8.6 } }
	for _, w in DISPLAY do table.insert(holes, { w[1], w[2], 2.0, 8.8 }) end
	for _, a in UP do table.insert(holes, { a - 2.2, a + 2.2, 14.2, 20.9 }) end
	-- the walls: the front (with the corner), the west end on the boulevard, the party wall's half
	wall(m, "FrontWall", true, x0, x1, FRONT, FRONT + 1, 0, 23.2, holes, L.brick)
	local wh = { { SIDE[1], SIDE[2], 2.0, 8.8 } }
	for _, z in SIDE_UP do table.insert(wh, { z - 2.2, z + 2.2, 14.2, 20.9 }) end
	sideWall(m, "WestWall", 40, 41, 23.2, L.brick, wh)
	sideWall(m, "PartyWall", 69.5, 70, 23.2, L.brick)
	-- the parapet in a darker brick over a stone cornice, a stone coping (round the front and the boulevard side)
	onFace(m, F, "Cornice", x0 - 0.4, x1, 22.4, 23.2, 0, 0.35, L.stone)
	onFace(m, W, "Cornice", FRONT - 0.4, BACK, 22.4, 23.2, 0, 0.35, L.stone)
	WB.rect(m, "Parapet", x0, FRONT, x1, FRONT + 0.8, 23.2, 25, L.brickDark)
	WB.rect(m, "Parapet", x0, FRONT + 0.8, x0 + 0.8, BACK, 23.2, 25, L.brickDark)
	WB.rect(m, "Parapet", x1 - 0.5, FRONT + 0.8, x1, BACK, 23.2, 25, L.brickDark)
	WB.rect(m, "Coping", x0 - 0.4, FRONT - 0.4, x1, FRONT + 1.0, 25, 25.6, L.stone)
	WB.rect(m, "Coping", x0 - 0.4, FRONT + 1.0, x0 + 1.0, BACK, 25, 25.6, L.stone)
	WB.rect(m, "Coping", x1 - 0.7, FRONT + 1.0, x1, BACK, 25, 25.6, L.stone)
	-- the upper floor: sash windows with stone lintels and sills, blinds drawn; a lamp in the middle window
	for _, a in UP do sash(m, F, a, 4.4, 14.2, 20.9, 17.6, L.stone, L.stone) end
	for _, z in SIDE_UP do sash(m, W, z, 4.4, 14.2, 20.9, 17.6, L.stone, L.stone) end
	windowLamp(m, F, 55, 14.2)
	onFace(m, F, "StringCourse", x0, x1, 12.4, 13.0, 0, 0.3, L.stone)
	onFace(m, W, "StringCourse", FRONT, -888, 12.4, 13.0, 0, 0.3, L.stone)
	-- the green shopfront: a timber face over the brick with the same openings, a sign band, the corner post
	wall(m, "Shopfront", true, x0 + 0.3, x1 - 0.3, FRONT - 0.25, FRONT, FLOOR, 12.4, holes, L.green)
	wall(m, "Shopfront", false, FRONT + 0.3, -888.5, 39.75, 40, FLOOR, 12.4, { { SIDE[1], SIDE[2], 2.0, 8.8 } }, L.green)
	WB.rect(m, "CornerPost", 39.55, FRONT - 0.45, 40.3, FRONT + 0.3, FLOOR, 12.6, L.green)
	for _, a in { 47.0, 57.7, 69.3 } do onFace(m, F, "Pilaster", a - 0.4, a + 0.4, FLOOR, 10.0, 0.25, 0.45, L.green) end
	local band = onFace(m, F, "SignBand", x0 + 0.6, x1 - 0.6, 10.0, 12.0, 0.25, 0.5, L.greenDark)
	band.Name = "SignBand"
	lettering(m, F, x0 + 2, x1 - 2, 10.2, 11.8, "FOUNTAIN COFFEE", SIGN.coffee, rgb(217, 180, 90), nil, 0.5, 1)
	onFace(m, W, "SignBand", -903.5, -890, 10.0, 12.0, 0.25, 0.5, L.greenDark)
	lettering(m, W, -902.5, -891, 10.3, 11.7, "FOUNTAIN COFFEE", SIGN.coffee, rgb(217, 180, 90), nil, 0.5, 1)
	-- the door on the corner (its transom light above), the display windows with their transom lights
	door(m, F, p.door[1], p.door[2], 7.4, 8.6, L.green)
	for _, w in DISPLAY do window(m, F, w[1], w[2], 2.0, 8.8, { frame = L.green, cols = 3, rails = { 7.4 } }) end
	window(m, W, SIDE[1], SIDE[2], 2.0, 8.8, { frame = L.green, cols = 2, rails = { 7.4 } })
	-- the striped awning over the display windows (4.5 deep), its brass-free iron arms
	awning(m, F, 47.6, 69.0, 9.9, 4.5, 1.2, 9, L.green, look(240, 232, 212), false)
	-- the blade sign at the upper floor, between the first two windows
	blade(m, F, 50.5, 14.2, 17.4, 3.4, L.greenDark, "FOUNTAIN COFFEE", SIGN.coffee, rgb(217, 180, 90))
	floors(m, p, L.oak, 23.2)
	backWall(m, p, L.brick, 25.6, { 46, 64 }, L.green)
	return { door = p.door }
end

-- Buttercup Bakery: cream render under a curved Dutch gable with a round window, a powder-blue shopfront with a
-- navy name band, blue-and-white scalloped awnings, four windows above with blue shutters and window boxes
local GABLE = { { 78, 20 }, { 80.5, 21.2 }, { 82, 23 }, { 84, 24.2 }, { 84, 26.2 }, { 86.2, 27.2 }, { 88.2, 27.2 }, { 90, 28.8 } }
function FRONTS.bakery(m, p)
	local x0, x1 = p.x0, p.x1
	local DISPLAY = { { 72.5, 85.5 }, { 94.5, 107.5 } }
	local UP = { 75, 85, 95, 105 }
	local holes = { { p.door[1], p.door[2], FLOOR, 8.4 } }
	for _, w in DISPLAY do table.insert(holes, { w[1], w[2], 1.8, 8.4 }) end
	for _, a in UP do table.insert(holes, { a - 1.8, a + 1.8, 13.6, 18.4 }) end
	wall(m, "FrontWall", true, x0, x1, FRONT, FRONT + 1, 0, 19.5, holes, L.cream)
	sideWall(m, "PartyWall", 70, 70.5, 19.5, L.cream)
	sideWall(m, "PartyWall", 109.5, 110, 19.5, L.cream)
	-- the white cornice and the parapet round the roof
	onFace(m, F, "Cornice", x0 - 0.3, x1 + 0.3, 19.5, 20.2, -1.0, 0.3, L.white)
	WB.rect(m, "Parapet", x0, FRONT + 1, x0 + 0.5, BACK, 19.5, 20.2, L.white)
	WB.rect(m, "Parapet", x1 - 0.5, FRONT + 1, x1, BACK, 19.5, 20.2, L.white)
	-- the Dutch gable: the wall under its curved outline, a stone coping along it, a ball at the top, the round window
	local tm = FRONT + 0.5
	local function gableSide(sx)
		local function X(x) return 90 + sx * (x - 90) end
		for i = 1, #GABLE - 1 do
			local a, b = GABLE[i], GABLE[i + 1]
			if b[1] ~= a[1] then
				if a[2] > 20.01 then WB.rect(m, "Gable", math.min(X(a[1]), X(b[1])), FRONT, math.max(X(a[1]), X(b[1])), FRONT + 1, 20, a[2], L.cream) end
				if b[2] > a[2] then WB.triangle(m, "Gable", V(X(a[1]), a[2], tm), V(X(b[1]), a[2], tm), V(X(b[1]), b[2], tm), 1, L.cream) end
			end
			local lo, hi = a, b
			slant(m, "GableCoping", F, X(lo[1]), lo[2] + 0.15, X(hi[1]), hi[2] + 0.15, 0.4, -1.15, 0.2, L.stoneDark)
		end
	end
	WB.rect(m, "Gable", 78, FRONT, 102, FRONT + 1, 19.5, 20, L.cream)
	gableSide(1)
	gableSide(-1)
	Build.part(m, "Finial", V(0.7, 0.7, 0.7), CFrame.new(90, 29.2, tm), with(L.stoneDark, { shape = BALL }))
	local rc = fp(F, 90, 24.4, 0.06)
	Build.part(m, "RoundWindowFrame", V(0.16, 3.4, 3.4), CFrame.new(rc) * CFrame.Angles(0, math.pi / 2, 0), with(L.white, { shape = CYL, shadow = false }))
	named(Build.part(m, "Glass", V(0.18, 2.8, 2.8), CFrame.new(fp(F, 90, 24.4, 0.1)) * CFrame.Angles(0, math.pi / 2, 0), with(L.roundGlass, { shape = CYL })), "Glass")
	for _, k in { 0, 1 } do onFace(m, F, "Bar", 90 - (k == 0 and 1.4 or 0.05), 90 + (k == 0 and 1.4 or 0.05), 24.4 - (k == 0 and 0.05 or 1.4), 24.4 + (k == 0 and 0.05 or 1.4), 0.14, 0.22, L.white) end
	-- four windows above: blue shutters, brown window boxes of real flowers, blinds drawn; a lamp in one.
	-- (Executive Development, 2027-01-01: real flowers, light on triangles, not balls) Each box holds the light
	-- phlox (pink-red and white) between two light catmints (lavender): Julie's window-box clumps, about
	-- 1,480 triangles each, as the townhomes' boxes hold them. They're walk-through, as Scene.place leaves
	-- them, and tagged FarPlant like the townhomes' boxes, so they fade out far off.
	for i, a in UP do
		window(m, F, a - 1.8, a + 1.8, 13.6, 18.4, { frame = L.white, cols = 2, rails = { 16 }, fw = 0.24 })
		blind(m, F, a - 1.8, a + 1.8, 13.6, 18.4)
		for _, sx in { -1, 1 } do onFace(m, F, "Shutter", a + sx * 1.9 - 0.8, a + sx * 1.9 + 0.8, 13.6, 18.4, 0, 0.12, with(L.blue, { shadow = false })) end
		onFace(m, F, "WindowBox", a - 2.1, a + 2.1, 12.9, 13.6, 0, 0.7, with(L.bracket, FINE))
		for k = -1, 1 do
			local kind = if k == 0 then "ParkPhloxLow" else "ParkCatmintLow"
			local at = CFrame.new(fp(F, a + k * 1.25, BOX_SOIL, BOX_FLOWER.out)) * CFrame.Angles(0, (i * 3 + k) * 1.7, 0)
			local clump = Scene.place(m, kind, at, BOX_FLOWER.scale)
			for _, d in if clump then clump:GetDescendants() else {} do
				if d:IsA("BasePart") then d:AddTag("FarPlant") end
			end
		end
		if i == 2 then windowLamp(m, F, a, 13.6) end
	end
	onFace(m, F, "Band", x0, x1, 11.9, 12.4, 0, 0.35, L.white)
	-- the powder-blue shopfront, the navy band with the name, the door, the display windows, two awnings
	wall(m, "Shopfront", true, x0 + 0.4, x1 - 0.4, FRONT - 0.25, FRONT, FLOOR, 11.9, holes, L.blue)
	onFace(m, F, "SignBand", x0 + 0.8, x1 - 0.8, 9.8, 11.6, 0.25, 0.5, L.navy)
	lettering(m, F, 76, 104, 9.95, 11.45, "BUTTERCUP BAKERY", SIGN.bakery, rgb(246, 239, 220), nil, 0.5, 1)
	for _, a in { 71.0, 86.4, 93.6, 109.0 } do onFace(m, F, "Pilaster", a - 0.35, a + 0.35, FLOOR, 9.8, 0.25, 0.45, L.navy) end
	door(m, F, p.door[1], p.door[2], 7.2, 8.4, L.navy)
	for _, w in DISPLAY do window(m, F, w[1], w[2], 1.8, 8.4, { frame = L.white, cols = 3 }) end
	for _, w in DISPLAY do awning(m, F, w[1], w[2], 9.7, 3.5, 1.0, 7, L.blue, L.white, true) end
	blade(m, F, 80, 13.4, 16.8, 3.2, L.navy, "BUTTERCUP BAKERY", SIGN.bakery, rgb(246, 239, 220))
	floors(m, p, L.creamTile, 19.5)
	backWall(m, p, L.cream, 20.2, { 76, 96, 104 }, L.navy)
	return { door = p.door }
end

-- Piazza Kitchen: warm ochre plaster, a terracotta tile roof on brackets; three tall arched doors onto the terrace
-- (the middle one opens, the outer two are fixed), each with fixed side lights and a fixed fanlight (top 11.3);
-- green louvred shutters and small balconies above, lanterns between the doors
local ARCHES = { 117, 130, 143 }
local AR, AYS = 3.3, 8.0 -- the arched doors: 6.6 wide, springing at 8 (top 11.3)
local ROOF = { eave = 22.3, ridge = 26.9, front = FRONT - 1.2, back = BACK + 1.2, mid = (FRONT + BACK) / 2, hipTop = 113.5 }
function FRONTS.trattoria(m, p)
	local x0, x1 = p.x0, p.x1
	local UP = { 115, 125, 135, 145 }
	local holes = {}
	for _, xc in ARCHES do table.insert(holes, { xc - AR, xc + AR, FLOOR, AYS + AR }) end
	for _, a in UP do table.insert(holes, { a - 1.65, a + 1.65, 13.4, 19 }) end
	wall(m, "FrontWall", true, x0, x1, FRONT, FRONT + 1, 0, p.top, holes, L.ochre)
	sideWall(m, "PartyWall", 110, 110.5, p.top, L.ochre)
	sideWall(m, "PartyWall", 149.5, 150, p.top, L.ochre)
	-- the travertine base course between the arched doors, not across them: they open from the floor (built across the
	-- whole front first, it stood 0.8 high in the doorway: found in Studio, 2027-01-01)
	local bc = x0
	for _, xc in ARCHES do
		onFace(m, F, "BaseCourse", bc, xc - AR - 0.6, FLOOR, 1.6, 0, 0.12, L.travertine)
		bc = xc + AR + 0.6
	end
	onFace(m, F, "BaseCourse", bc, x1, FLOOR, 1.6, 0, 0.12, L.travertine)
	-- the arched doors: the spandrels, a travertine surround with a keystone, the doors and their lights
	for i, xc in ARCHES do
		arch(m, F, xc, AR, AYS, L.ochre, L.travertine, 0.6, true)
		onFace(m, F, "Jamb", xc - AR - 0.6, xc - AR, FLOOR, AYS, 0, 0.22, L.travertine)
		onFace(m, F, "Jamb", xc + AR, xc + AR + 0.6, FLOOR, AYS, 0, 0.22, L.travertine)
		local leaf0, leaf1 = xc - 2.1, xc + 2.1 -- the leaves 4.2 wide between fixed side lights
		if i == 2 then
			door(m, F, leaf0, leaf1, AYS - 0.4, AYS - 0.4, L.shutter)
		else
			-- a fixed door: the same leaves, glazed and shut (not washed: they're door leaves)
			local d = WB.model(m, "FixedDoor")
			for _, s in { { leaf0, xc }, { xc, leaf1 } } do
				onFace(d, F, "DoorGlass", s[1] + 0.3, s[2] - 0.05, FLOOR + 0.9, AYS - 0.52, -0.55, -0.45, L.glass)
				onFace(d, F, "KickPlate", s[1] + 0.3, s[2] - 0.05, FLOOR, FLOOR + 0.9, -0.62, -0.38, L.shutter)
				for _, b in { { s[1], s[1] + 0.3 }, { s[2] - 0.15, s[2] } } do onFace(d, F, "Stile", b[1], b[2], FLOOR, AYS - 0.4, -0.62, -0.38, L.shutter) end
			end
			onFace(d, F, "Rail", leaf0, leaf1, AYS - 0.55, AYS - 0.25, -0.62, -0.38, L.shutter)
		end
		for _, s in { { xc - AR, leaf0 }, { leaf1, xc + AR } } do
			window(m, F, s[1], s[2], FLOOR, AYS, { frame = L.shutter, fw = 0.22, rails = { 1.7 } })
		end
		-- the fanlight over the transom (its corners hidden by the spandrels), glazing bars fanning out
		onFace(m, F, "Transom", xc - AR, xc + AR, AYS - 0.4, AYS, -0.62, -0.38, L.shutter)
		window(m, F, xc - AR, xc + AR, AYS, AYS + AR, { frame = L.shutter, fw = 0.18 })
		fanBars(m, F, xc, AR, AYS, L.shutter, 4)
	end
	-- lanterns between the doors (lit by their material)
	for _, a in { 123.5, 136.5 } do
		onFace(m, F, "LanternArm", a - 0.08, a + 0.08, 8.3, 8.5, 0, 0.7, L.iron)
		local c = fp(F, a, 7.5, 0.7)
		Build.part(m, "Lantern", V(0.7, 1.0, 0.7), CFrame.new(c), L.lamp)
		Build.part(m, "LanternCap", V(0.9, 0.18, 0.9), CFrame.new(c + V(0, 0.58, 0)), L.iron)
	end
	-- the name painted across the frieze under the eave (between the arches and the balconies there's only 1 stud,
	-- and the middle arch's keystone stands in it)
	lettering(m, F, 113.5, 146.5, 19.35, 20.85, "PIAZZA KITCHEN", SIGN.trattoria, rgb(90, 42, 28), nil, 0, 1)
	-- the upper floor: French windows behind small iron balconies, louvred shutters, blinds; a lamp in one
	for i, a in UP do
		window(m, F, a - 1.65, a + 1.65, 13.4, 19, { frame = L.white, cols = 2, rails = { 16.6 }, fw = 0.22 })
		blind(m, F, a - 1.65, a + 1.65, 13.4, 19)
		for _, sx in { -1, 1 } do
			local c = a + sx * 2.55
			onFace(m, F, "Shutter", c - 0.85, c + 0.85, 13.4, 19, 0, 0.1, with(L.shutter, { shadow = false }))
			for y = 13.8, 18.6, 0.8 do onFace(m, F, "Louvre", c - 0.75, c + 0.75, y, y + 0.14, 0.1, 0.16, L.slat) end
		end
		-- (walk-through, as the awnings: from the festoon frame's rails or the doors' jambs a player could land on one,
		-- and from there the bakery's cornice is within half a stud of a jump)
		onFace(m, F, "Balcony", a - 2.0, a + 2.0, 13.1, 13.4, 0, 1.0, with(L.travertine, { shadow = false, collide = false }))
		onFace(m, F, "BalconyRail", a - 1.9, a + 1.9, 14.5, 14.62, 0.85, 0.97, L.iron)
		for k = -2, 2 do onFace(m, F, "Baluster", a + k * 0.9 - 0.04, a + k * 0.9 + 0.04, 13.4, 14.5, 0.87, 0.95, L.iron) end
		if i == 3 then windowLamp(m, F, a, 13.4) end
	end
	-- the eave: a terracotta fascia and soffit on dark timber brackets
	onFace(m, F, "Fascia", x0, x1, 21.7, 22.3, 1.1, 1.25, L.terracotta)
	onFace(m, F, "Soffit", x0, x1, 21.8, 22.0, 0, 1.15, L.terracotta)
	for a = x0 + 1, x1 - 0.9, 3.25 do onFace(m, F, "Bracket", a - 0.25, a + 0.25, 21.0, 21.8, 0, 1.0, with(L.bracket, { shadow = false })) end
	-- the hipped tile roof: the west end hipped over the bakery, the east end against the grill's taller wall
	local e, r = ROOF.eave, ROOF.ridge
	local rise, run = r - e, ROOF.mid - ROOF.front
	local slope = math.sqrt(rise * rise + run * run)
	local ang = math.atan2(rise, run)
	local roof = WB.model(m, "Roof")
	local xe = x1 - 0.05
	Build.part(roof, "Tiles", V(xe - ROOF.hipTop, 0.4, slope), CFrame.new((ROOF.hipTop + xe) / 2, (e + r) / 2, (ROOF.front + ROOF.mid) / 2) * CFrame.Angles(-ang, 0, 0), L.tiles)
	Build.part(roof, "Tiles", V(xe - ROOF.hipTop, 0.4, slope), CFrame.new((ROOF.hipTop + xe) / 2, (e + r) / 2, (ROOF.back + ROOF.mid) / 2) * CFrame.Angles(ang, 0, 0), L.tiles)
	WB.triangle(roof, "Tiles", V(x0, e, ROOF.front), V(ROOF.hipTop, e, ROOF.front), V(ROOF.hipTop, r, ROOF.mid), 0.4, L.tiles)
	WB.triangle(roof, "Tiles", V(x0, e, ROOF.back), V(ROOF.hipTop, e, ROOF.back), V(ROOF.hipTop, r, ROOF.mid), 0.4, L.tiles)
	WB.triangle(roof, "Tiles", V(x0, e, ROOF.front), V(x0, e, ROOF.back), V(ROOF.hipTop, r, ROOF.mid), 0.4, L.tiles)
	Build.part(roof, "Ridge", V(xe - ROOF.hipTop, 0.5, 0.5), CFrame.new((ROOF.hipTop + xe) / 2, r + 0.15, ROOF.mid) * CFrame.Angles(math.pi / 4, 0, 0), L.terracotta)
	for _, z in { ROOF.front, ROOF.back } do
		local a, b = V(x0, e + 0.2, z), V(ROOF.hipTop, r + 0.2, ROOF.mid)
		Build.part(roof, "Hip", V(0.4, 0.4, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), L.terracotta)
	end
	-- the pizza oven's chimney, through the back slope over the oven (Interior Design's P16: x 123.5 to 129.5,
	-- z -879 to -873), standing clear of the ridge
	WB.rect(roof, "Chimney", 125, -877.5, 128, -874.5, 21, 29.4, L.ochre)
	WB.rect(roof, "ChimneyCap", 124.7, -877.8, 128.3, -874.2, 29.4, 29.8, L.terracotta)
	WB.rect(roof, "Flue", 125.9, -876.6, 127.1, -875.4, 29.8, 30.8, L.iron)
	-- under the roof: a gable wall closing it at the east, the ground ceiling
	WB.triangle(roof, "EastGable", V(149.75, e, FRONT), V(149.75, e, BACK), V(149.75, r - 0.2, ROOF.mid), 0.5, L.ochre)
	floors(m, p, L.cotto, nil)
	slab(m, "Attic", 110.5, 149.5, 21.4, 21.9, L.ceiling)
	backWall(m, p, L.ochre, p.top, { 118, 128, 145 }, L.shutter)
	return { door = p.door }
end

-- WB Grill: dark brick with a stone cornice; a black steel grid window and the door below, under a black steel
-- canopy with the name in warm letters (lit by their material); three tall steel windows in brick arches above
local GRILL_UP = { 157, 170, 183 }
local GR, GYS = 4.0, 19.2 -- the upper arches: 8 wide, springing at 19.2 (top 23.2), the brick ring 0.6 round them
function FRONTS.grill(m, p)
	local x0, x1 = p.x0, p.x1
	local BIG = { 151.5, 182.5 }
	local holes = { { p.door[1], p.door[2], FLOOR, 9.0 }, { BIG[1], BIG[2], FLOOR, 10.4 } }
	for _, xc in GRILL_UP do table.insert(holes, { xc - GR, xc + GR, 13.8, GYS + GR }) end
	wall(m, "FrontWall", true, x0, x1, FRONT, FRONT + 1, 0, 26.4, holes, L.charBrick)
	sideWall(m, "PartyWall", 150, 150.5, 26.4, L.charBrick)
	sideWall(m, "EastWall", 189, 190, 26.4, L.charBrick, { { -898 - 1.6, -898 + 1.6, 15, 20 }, { -884 - 1.6, -884 + 1.6, 15, 20 } })
	-- the stone cornice and coping, round the front and the east side
	onFace(m, F, "Cornice", x0 - 0.4, x1 + 0.4, 24.0, 24.9, 0, 0.4, L.stone)
	onFace(m, E, "Cornice", FRONT - 0.4, BACK + 0.4, 24.0, 24.9, 0, 0.4, L.stone)
	WB.rect(m, "Coping", x0, FRONT - 0.4, x1 + 0.4, FRONT + 1.0, 26.4, 27, L.stone)
	WB.rect(m, "Coping", x1 - 1.0, FRONT + 1.0, x1 + 0.4, BACK + 0.4, 26.4, 27, L.stone)
	WB.rect(m, "Coping", x0, FRONT + 1.0, x0 + 0.5, BACK, 26.4, 27, L.stone)
	-- the granite plinth along the foot of the front, broken at the door (across it, it stood 0.6 high in the doorway:
	-- found in Studio, 2027-01-01); under the big window it's the window's stall riser
	onFace(m, F, "Plinth", x0, p.door[1], FLOOR, 1.4, 0, 0.1, L.granite)
	onFace(m, F, "Plinth", p.door[2], x1, FLOOR, 1.4, 0, 0.1, L.granite)
	-- the upper floor: tall steel windows under brick arches, their round heads fanned with bars, blinds
	for i, xc in GRILL_UP do
		arch(m, F, xc, GR, GYS, L.charBrick, L.archBrick, 0.6, false)
		onFace(m, F, "Jamb", xc - GR - 0.5, xc - GR, 13.8, GYS, 0, 0.18, L.archBrick)
		onFace(m, F, "Jamb", xc + GR, xc + GR + 0.5, 13.8, GYS, 0, 0.18, L.archBrick)
		window(m, F, xc - GR, xc + GR, 13.8, GYS, { frame = L.steel, cols = 4, rails = { 16.2, 18.6 }, fw = 0.22 })
		window(m, F, xc - GR, xc + GR, GYS, GYS + GR, { frame = L.steel, fw = 0.22 })
		fanBars(m, F, xc, GR, GYS, L.steel, 4)
		blind(m, F, xc - GR, xc + GR, 13.8, GYS + GR)
		onFace(m, F, "Sill", xc - GR - 0.4, xc + GR + 0.4, 13.3, 13.8, -0.5, 0.35, L.stone)
		if i == 2 then windowLamp(m, F, xc, 13.8) end
	end
	for _, z in { -898, -884 } do
		window(m, E, z - 1.6, z + 1.6, 15, 20, { frame = L.steel, cols = 2, rails = { 17.5 }, fw = 0.22 })
		blind(m, E, z - 1.6, z + 1.6, 15, 20)
	end
	-- the steel grid window (fixed panes to 10.4: washed from the walk), the door, the canopy and its letters
	window(m, F, BIG[1], BIG[2], FLOOR, 10.4, { frame = L.steel, cols = 10, rails = { 8.2 }, fw = 0.25 })
	onFace(m, F, "Pier", BIG[2], p.door[1], FLOOR, 10.4, 0, 0.1, L.granite)
	door(m, F, p.door[1], p.door[2], 8.2, 9.0, L.steel)
	local canopy = WB.model(m, "Canopy", { Depth = 4 })
	local open = with(L.steel, { collide = false }) -- walk-through, as the awnings (from the festoon frame's rails)
	onFace(canopy, F, "Canopy", x0 + 0.5, x1 - 0.5, 10.6, 11.0, 0, 4.0, open)
	onFace(canopy, F, "Fascia", x0 + 0.5, x1 - 0.5, 10.6, 11.3, 3.8, 4.0, open)
	for _, a in { x0 + 1.5, (x0 + x1) / 2, x1 - 1.5 } do
		local p0, p1 = fp(F, a, 14.8, 0.05), fp(F, a, 11.05, 3.9)
		Build.part(canopy, "Tie", V(0.12, 0.12, (p1 - p0).Magnitude), CFrame.lookAt((p0 + p1) / 2, p1), L.iron)
	end
	-- the name stands on the canopy's front edge, warm letters lit by their material
	lettering(canopy, F, 160, 180, 11.3, 13.3, "WB GRILL", SIGN.grill, rgb(255, 217, 154), nil, 3.85, 1.4)
	blade(m, F, 176.5, 14.4, 17.8, 3.4, L.steel, "WB GRILL", SIGN.grill, rgb(255, 217, 154))
	floors(m, p, L.polished, 25.8)
	WB.rect(m, "Parapet", x0 + 0.5, BACK - 1, x1 - 1, BACK, 25.8, 26.4, L.charBrick)
	backWall(m, p, L.charBrick, 27.0, { 160, 184 }, L.steel, L.charcoal)
	return { door = p.door }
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
-- Each piece set aside keeps its old parent twice: the path (RR_From, to read) and the parent itself (an ObjectValue,
-- RR_FromParent), which is what remove() goes by. A path alone can name the wrong one where siblings share a name:
-- Bridge Square's six crossings are each a "Landing", and the boulevard's walk came from the fifth (found in Studio,
-- 2027-01-01: by the path, remove() would have put the whole walk in the first and left its cut pieces standing).
local LINK = "RR_FromParent"
local function setAside(inst)
	if not inst then return 0 end
	inst:SetAttribute("RR_From", fullPath(inst.Parent))
	local link = inst:FindFirstChild(LINK) or Instance.new("ObjectValue")
	link.Name = LINK
	link.Value = inst.Parent
	link.Parent = inst
	WB.setAside(inst, RR.KEY)
	return 1
end
local function oldParent(c)
	local link = c:FindFirstChild(LINK)
	local p = link and link:IsA("ObjectValue") and link.Value
	if p and p:IsDescendantOf(game) then return p end
	local to = c:GetAttribute("RR_From")
	return to and byPath(to)
end
local function restore()
	local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
	local g = keep and keep:FindFirstChild(RR.KEY)
	local back, lost = 0, 0
	if g then
		-- first the pieces the Lane left where it cut a sidewalk (RR_Cut), so the whole walk goes back
		for _, c in g:GetChildren() do
			local parent = oldParent(c)
			if parent then
				for _, q in parent:GetChildren() do
					if q:GetAttribute("RR_Cut") then q:Destroy() end
				end
			end
		end
		for _, c in g:GetChildren() do
			local parent = oldParent(c)
			if parent then
				c:SetAttribute("RR_From", nil)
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

local function root()
	local wb = workspace:FindFirstChild("Westbridge") or WB.model(workspace, "Westbridge")
	return wb:FindFirstChild(RR.NAME) or WB.model(wb, RR.NAME, { Site = 17, SiteName = "Restaurant Row", Area = "Downtown" })
end
local function placeModel(p)
	local r = root()
	return r:FindFirstChild(p.model) or WB.model(r, p.model, { Business = p.name, Site = 17, Kind = p.kind })
end
local function section(parent, name)
	local old = parent:FindFirstChild(name)
	if old then old:Destroy() end
	return WB.model(parent, name)
end

local function shell()
	local aside = 0
	local g = workspace:FindFirstChild("WestbridgeGreybox")
	local sites = g and g:FindFirstChild("Sites")
	local site = sites and sites:FindFirstChild("17 Restaurant row")
	if site then
		for _, c in site:GetChildren() do aside += setAside(c) end -- the greybox's volume and roof
	end
	local n = 0
	for _, p in PLACES do
		local m = section(placeModel(p), "Shell")
		local info = FRONTS[p.key](m, p)
		local mid = (info.door[1] + info.door[2]) / 2
		WB.workEntrance(m, V(mid, FLOOR, FRONT + 0.5), V(0, 0, -1), p.name, "front door")
		n += WB.finish(m)
	end
	return n, string.format("four places' shells; %d greybox pieces set aside", aside)
end

-- The Site: the frontage walk in the square's pavers (its first 4 from the glass kept clear: Gameplay's window
-- washing), the paved corner strip (the way on foot from the square to the back yards: three bike hoops by the
-- boulevard's sidewalk and a bench against the coffee shop's wall, 6 clear between), the planted strip at the east end
local function site()
	local m = section(root(), "Site")
	WB.rect(m, "FrontageWalk", FRONTAGE.x0, FRONTAGE.z0, FRONTAGE.x1, FRONTAGE.z1, 0, FLOOR, L.pavers)
	WB.rect(m, "CornerStrip", CORNER.x0, CORNER.z0, CORNER.x1, CORNER.z1, 0, FLOOR, L.pavers)
	WB.noGrass(m, FRONTAGE.x0, FRONTAGE.z0, FRONTAGE.x1, FRONTAGE.z1)
	WB.noGrass(m, CORNER.x0, CORNER.z0, CORNER.x1, CORNER.z1)
	local bikes = WB.model(m, "BikeHoops")
	for _, z in { -884, -880, -876 } do K.bikeHoop(bikes, V(31.4, FLOOR, z), L.steel) end
	local bench = WB.bench(m, V(39.0, FLOOR, -880), V(30, FLOOR, -880))
	if bench then bench.Name = "CornerBench" end
	WB.rect(m, "EastStrip", EAST.x0, EAST.z0, EAST.x1, EAST.z1, 0, 0.7, L.lawn)
	WB.hedge(m, V(193.4, 0, -902), V(193.4, 0, -868), 17, 0.7)
	return WB.finish(m), "the frontage walk, the corner strip (3 bike hoops, a bench), the east strip"
end

-- The terraces, on Bridge Square's south walk (z -926 to -911.5): each place's own model, Table1.. each holding its
-- Table (solid) and Chair1 to Chair4 (walk-through, as inside); two rows of tables 8.8 apart, so each table is
-- reached from both sides; a clear way of 6 at every front door and 6 before the tree grates. A marked place for a
-- parasol through every table but the grill's (PiecePlace, Piece = Parasol, its canopy's colour): the grill's
-- terrace is under a black steel frame with festoon lights lit by their material. Bridge Square gives way as Julie
-- agreed: its four movable benches on the south walk are set aside, two bins move 8 south into the tree line.
local TERR = { z0 = -926, z1 = -911.5, rows = { -923.15, -914.35 }, pitch = 7.2 }
local TERRACES = {
	coffee = { segs = { { 47, 69 } }, parasol = "#2f5a44" },
	bakery = { segs = { { 71, 87 }, { 93, 109 } }, parasol = "#5f88aa" },
	trattoria = { segs = { { 111, 127 }, { 133, 149 } }, parasol = "#e9dfc6" },
	grill = { segs = { { 151, 181 } } },
}
RR.TERRACES = TERRACES
local function tablesOn(seg)
	local n = math.floor((seg[2] - seg[1]) / TERR.pitch)
	local out = {}
	local x = (seg[1] + seg[2]) / 2 - (n - 1) * TERR.pitch / 2
	for _ = 1, n do
		for _, z in TERR.rows do table.insert(out, { x, z }) end
		x += TERR.pitch
	end
	return out
end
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
	return m
end
-- a marked place for a piece still to be generated: its pivot where it stands, facing its front
local function piecePlace(parent, piece, at, facing, attrs)
	local m = Instance.new("Model")
	m.Name = "PiecePlace"
	m:SetAttribute("Piece", piece)
	for k, v in attrs or {} do m:SetAttribute(k, v) end
	m.WorldPivot = CFrame.lookAt(at, at + facing)
	m.Parent = parent
	return m
end
RR.piecePlace = piecePlace
-- a café set (Bridge Square's): the table, four chairs round it facing it
local function cafeSet(parent, name, at)
	local set = WB.model(parent, name)
	local tbl = asset(set, "CafeTable", at, V(0, 0, 1), 2.6, true)
	if tbl then tbl.Name = "Table" end
	local tr, cd = 1.2, 1.4
	if tbl then
		local _, s = tbl:GetBoundingBox()
		tr = math.max(s.X, s.Z) / 2
	end
	local probe = asset(set, "CafeChair", at, V(0, 0, 1), 3.1, false)
	if probe then
		local _, s = probe:GetBoundingBox()
		cd = math.max(s.X, s.Z)
		probe:Destroy()
	end
	local d = tr + cd / 2 - 0.3
	for k, dir in { V(0, 0, -1), V(1, 0, 0), V(0, 0, 1), V(-1, 0, 0) } do
		local c = asset(set, "CafeChair", at + dir * d, -dir, 3.1, false)
		if c then c.Name = "Chair" .. k end
	end
	return set
end
-- the grill's festoon frame: black steel posts at the terrace's edges, rails along and across at 8.3, strings of
-- warm bulbs (Neon, no lights) sagging across between the posts and along both sides
local FESTOON = { h = 8.6, sag = 0.6, step = 1.9 }
local function festoon(m, seg)
	local f = WB.model(m, "FestoonFrame")
	local z0, z1 = TERR.z0 + 0.4, TERR.z1 - 0.4
	local xs = {}
	for x = seg[1] + 0.5, seg[2] - 0.4, 7.25 do table.insert(xs, x) end
	for _, x in xs do
		for _, z in { z0, z1 } do
			WB.rect(f, "Post", x - 0.2, z - 0.2, x + 0.2, z + 0.2, FLOOR, FLOOR + FESTOON.h, L.steel)
			WB.rect(f, "BasePlate", x - 0.4, z - 0.4, x + 0.4, z + 0.4, FLOOR, FLOOR + 0.06, L.steel)
		end
		WB.rect(f, "RailAcross", x - 0.12, z0, x + 0.12, z1, FLOOR + FESTOON.h - 0.3, FLOOR + FESTOON.h, L.steel)
	end
	for _, z in { z0, z1 } do WB.rect(f, "RailAlong", xs[1], z - 0.12, xs[#xs], z + 0.12, FLOOR + FESTOON.h - 0.3, FLOOR + FESTOON.h, L.steel) end
	local bulb = with(L.lamp, { color = rgb(255, 226, 154), shape = BALL })
	local function bulbs(a, b)
		local len = (b - a).Magnitude
		local n = math.max(2, math.floor(len / FESTOON.step))
		local prev
		for k = 0, n do
			local t = k / n
			local p = a:Lerp(b, t) - V(0, FESTOON.sag * 4 * t * (1 - t), 0)
			if k > 0 and k < n then Build.part(f, "Bulb", V(0.26, 0.3, 0.26), CFrame.new(p - V(0, 0.18, 0)), bulb) end
			if prev then Build.part(f, "Cable", V(0.05, 0.05, (p - prev).Magnitude), CFrame.lookAt((p + prev) / 2, p), L.iron) end
			prev = p
		end
	end
	local y = FLOOR + FESTOON.h - 0.32
	for _, x in xs do bulbs(V(x, y, z0), V(x, y, z1)) end
	for i = 1, #xs - 1 do
		for _, z in { z0, z1 } do bulbs(V(xs[i], y, z), V(xs[i + 1], y, z)) end
	end
	return f
end
-- Bridge Square gives way (Julie's yes, APPROVALS_2026-12-31 item 6): its builder reads SQ.TERRACES, so a rebuild
-- keeps it; this does the same to the square as it stands
local BINS_TO = { LitterBin5 = V(71, 0, -934), LitterBin6 = V(151, 0, -934) }
local function squareGivesWay()
	local sq = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("BridgeSquare")
	local fu = sq and sq:FindFirstChild("Furniture")
	if not fu then return 0, 0 end
	local benches, bins = 0, 0
	local bm = fu:FindFirstChild("Benches")
	for i = 1, 4 do
		local b = bm and bm:FindFirstChild("WalkBench" .. i)
		if b then benches += setAside(b) end
	end
	local binM = fu:FindFirstChild("Bins")
	for name, to in BINS_TO do
		local b = binM and binM:FindFirstChild(name)
		if b and not b:GetAttribute("RR_Moved") then
			local at = b:GetPivot()
			local move = V(to.X - at.Position.X, 0, to.Z - at.Position.Z)
			b:PivotTo(at + move)
			b:SetAttribute("RR_Moved", move)
			bins += 1
		end
	end
	return benches, bins
end
local function terraces()
	table.clear(missing)
	local n, tables = 0, 0
	for _, p in PLACES do
		local t = TERRACES[p.key]
		local m = section(placeModel(p), "Terrace")
		local k = 0
		for _, seg in t.segs do
			for _, at in tablesOn(seg) do
				k += 1
				local set = cafeSet(m, "Table" .. k, V(at[1], FLOOR, at[2]))
				if t.parasol then piecePlace(set, "Parasol", V(at[1], FLOOR, at[2]), V(0, 0, -1), { Canopy = t.parasol }) end
			end
			if not t.parasol then festoon(m, seg) end
		end
		tables += k
		n += WB.finish(m)
	end
	local benches, bins = squareGivesWay()
	local miss = {}
	for kind, c in missing do table.insert(miss, kind .. " x" .. c) end
	return n, string.format("%d tables; Bridge Square: %d benches set aside, %d bins moved%s", tables, benches, bins,
		#miss > 0 and ("; NOT IN THE LIBRARY: " .. table.concat(miss, ", ")) or "")
end

-- The Lane: the back yards, the service lane and the drive (picture 48), with Transportation & Logistics' three kerbs
-- (docs/world/RESTAURANT_ROW_VANS.md; Executive Development's ruling, 2026-12-31, as small fits to the approved
-- drawing). All of it at the sidewalks' height (0.8), level with the back doors and the corner strip: a van climbs
-- once, over a sloped kerb at each street, and both sidewalks run straight across the openings in their own material
-- and at their own height (on asphalt the guide would count them as road). One way, east: in from the boulevard (a
-- right turn across its bike lane and sidewalk), out by the drive to Commerce Way (two way: the units' way in too).
-- Vans back into the bays. Signs and paint as the page lists. Buildings, terraces and bays don't move, and no tree
-- comes out: if anything stands where the lane goes, the Lane builds nothing and says what's there.
local LANE = { x0 = 30, x1 = 196, z0 = -862, z1 = -851, kerb = -850 } -- 11 wide; site 34 starts at z -850
local ROWX = { 40, 190 } -- the four places, end to end: the back yards behind them
local BLVD_WALK = { 24, 30 } -- the boulevard's east sidewalk (the greybox's)
local DRIVE = { x0 = 196, x1 = 212, z0 = -874, z1 = -791 } -- 16 wide, to Commerce Way's north sidewalk
local CW_WALK = { -791, -786 } -- Commerce Way's north sidewalk (CommercePark's)
local BAYZ = { -871, -862 } -- the van bays, 9 deep (1 off the back wall), 22 long
local KERB_RUN = 2 -- a sloped kerb: from the road (0.2) to the walk (0.8) over 2, set into the walk
local ROAD_Y = 0.2
-- the three kerbs: the mouth's south corner cut back 16 along the lane and 4 along the boulevard (a taper, (40, -851)
-- to (24, -847)); the lane's inside corner at the drive cut back 3 (a taper); the planted strip beside the drive
-- stopping 3 short of the lane (EAST, z -865)
local FLARE = { along = 16, back = 4 }
local CORNER_CUT = 3
local YARDS = { -- side by side, so no parked van covers a door (Gameplay's list); the coffee shop shares the bakery's bay
	coffee = { bins = { 41.5, 48.5 }, bike = { 55.5, 57.5 } },
	bakery = { bay = { 58, 80 }, bins = { 101.5, 108.5 }, bike = { 85.5, 87.5 } },
	trattoria = { bay = { 110.5, 132.5 }, bins = { 141.5, 148.5 }, bike = { 137.5, 139.5 } },
	grill = { bay = { 150.5, 172.5 }, bins = { 181.5, 188.5 }, bike = { 177.5, 179.5 } },
}
RR.LANE, RR.DRIVE, RR.YARDS, RR.FLARE, RR.CORNER_CUT = LANE, DRIVE, YARDS, FLARE, CORNER_CUT
local LK = {
	asphalt = WB.Look.asphalt, -- Westbridge's roads'
	yard = look(178, 174, 166, M.Concrete), -- plain concrete, washed (picture 48)
	kerb = look(196, 193, 186, M.Concrete),
	paint = WB.Look.paint, yellow = WB.Look.yellow,
	blue = { color = rgb(74, 120, 186), finish = { material = M.Concrete }, collide = false, shadow = false },
	binBlack = look(44, 46, 50, M.Plastic), binBlue = look(46, 92, 160, M.Plastic), lid = look(30, 31, 34, M.Plastic),
	screen = look(122, 84, 54, M.WoodPlanks),
	blade = look(30, 86, 62), -- Westbridge's street-sign green
	red = look(196, 30, 36), white = look(246, 244, 238),
	post = look(42, 43, 47, M.SmoothPlastic, { reflectance = 0.03 }), -- painted, no Metal
}
local ROAD_FONT = Font.fromEnum(Enum.Font.BuilderSansBold) -- the street signs'

-- A wedge from y0 up to y1 over (x0..x1, z0..z1), rising towards dir ("E", "W", "N" = -Z, "S" = +Z)
local function wedge(parent, name, x0, z0, x1, z1, y0, y1, dir, lk)
	local w, d = x1 - x0, z1 - z0
	local turn = ({ S = 0, N = math.pi, E = math.pi / 2, W = -math.pi / 2 })[dir]
	local size = (dir == "N" or dir == "S") and V(w, y1 - y0, d) or V(d, y1 - y0, w)
	return Build.part(parent, name, size, CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2) * CFrame.Angles(0, turn, 0), with(lk, { class = "WedgePart" }))
end
-- A flat triangle of paving from the ground to the lane's top
local function paveTri(parent, name, a, b, c, lk)
	local y = FLOOR / 2
	return WB.triangle(parent, name, V(a[1], y, a[2]), V(b[1], y, b[2]), V(c[1], y, c[2]), FLOOR, lk)
end
-- A painted outline; `open` leaves out the side at z1 (a bay open to the lane)
local function outline(parent, x0, z0, x1, z1, w, lk, open)
	local y0, y1 = FLOOR, FLOOR + 0.03
	WB.rect(parent, "Line", x0, z0, x1, z0 + w, y0, y1, lk)
	if not open then WB.rect(parent, "Line", x0, z1 - w, x1, z1, y0, y1, lk) end
	WB.rect(parent, "Line", x0, z0 + w, x0 + w, open and z1 or z1 - w, y0, y1, lk)
	WB.rect(parent, "Line", x1 - w, z0 + w, x1, open and z1 or z1 - w, y0, y1, lk)
end
-- A painted arrow at `at` along `dir`, 9 long (the head 3 of it)
local function arrow(parent, at, dir)
	local m = WB.model(parent, "Arrow")
	local p, side, up = V(at.X, 0, at.Z), V(-dir.Z, 0, dir.X), V(0, FLOOR + 0.02, 0)
	WB.strip(m, "Paint", p, p + dir * 6, 1.0, FLOOR, FLOOR + 0.03, LK.paint)
	WB.triangle(m, "Head", p + dir * 9 + up, p + dir * 6 + side * 2 + up, p + dir * 6 - side * 2 + up, 0.03, LK.paint)
	return m
end

-- A street's sidewalk cut round a box: each plain unrotated block named Sidewalk with the walk's top (0.8) is set aside
-- (RR_From: remove() puts it back) and its pieces outside the box go back in its place, each marked RR_Cut. Returns
-- how many were cut and the walk's look, so the sloped kerb is in the walk's own material.
local function cutWalk(x0, z0, x1, z1)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { root() }
	local hits = workspace:GetPartBoundsInBox(CFrame.new((x0 + x1) / 2, 0.4, (z0 + z1) / 2), V(x1 - x0 - 0.02, 0.6, z1 - z0 - 0.02), params)
	local n, lk = 0, nil
	for _, p in hits do
		local at = p.CFrame
		if p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Name == "Sidewalk" and at.RightVector.X > 0.99999 and at.UpVector.Y > 0.99999
			and math.abs(at.Y + p.Size.Y / 2 - FLOOR) < 0.05 then
			local b0, b1 = at.Position - p.Size / 2, at.Position + p.Size / 2
			local function piece(a0, a1, c0, c1)
				if a1 - a0 > 0.01 and c1 - c0 > 0.01 then
					local q = p:Clone()
					q.Size = V(a1 - a0, p.Size.Y, c1 - c0)
					q.CFrame = CFrame.new((a0 + a1) / 2, at.Y, (c0 + c1) / 2)
					q:SetAttribute("RR_Cut", true)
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
	return n, lk
end
-- A sloped kerb set into a walk: its base from the ground to the road's top, the wedge from there to the walk's
local function kerbRamp(parent, x0, z0, x1, z1, dir, lk)
	WB.rect(parent, "KerbBase", x0, z0, x1, z1, 0, ROAD_Y, lk)
	return wedge(parent, "SlopedKerb", x0, z0, x1, z1, ROAD_Y, FLOOR, dir, lk)
end

-- What stands where the Lane goes, above the walks' height (a tree, a lamp, a sign, a wall), not this row's own and
-- not an invisible label: a list of what and where, empty when the way is clear
local function inTheWay(boxes)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { root() }
	local seen, out = {}, {}
	for _, b in boxes do
		local hits = workspace:GetPartBoundsInBox(CFrame.new((b[1] + b[3]) / 2, 30.45, (b[2] + b[4]) / 2), V(b[3] - b[1] - 0.1, 59.1, b[4] - b[2] - 0.1), params)
		for _, p in hits do
			if not (p.Transparency >= 0.99 and not p.CanCollide) and not p:IsA("Terrain") then
				local thing = if p.Parent and p.Parent:IsA("Model") then p.Parent else p -- a tree's or a lamp's model
				if not seen[thing] then
					seen[thing] = true
					local at = p.CFrame.Position
					table.insert(out, string.format("%s (%.0f, %.0f, %.1f up) in the %s", thing:GetFullName(), at.X, at.Z, at.Y - p.Size.Y / 2, b[5]))
				end
			end
		end
	end
	return out
end

-- A sign board on two posts, its plane along X at z, read from the south ("S") or the north ("N"): `words` on its
-- upper part; `arrow` (+1 east, -1 west) a white one-way arrow, made of parts, along its foot
local function postSign(parent, name, x0, x1, z, y0, y1, board, f, words, arrowDir)
	local m = WB.model(parent, name)
	local s = f == "S" and 1 or -1
	for _, x in { x0 + 0.5, x1 - 0.5 } do
		WB.rect(m, "Post", x - 0.12, math.min(z - s * 0.1, z - s * 0.34), x + 0.12, math.max(z - s * 0.1, z - s * 0.34), 0, y1, LK.post)
	end
	local b = WB.rect(m, "Board", x0, z - 0.08, x1, z + 0.08, y0, y1, board)
	local ty0 = arrowDir and y0 + (y1 - y0) * 0.36 or y0
	local face = WB.rect(m, "Lettering", x0, math.min(z + s * 0.09, z + s * 0.11), x1, math.max(z + s * 0.09, z + s * 0.11), ty0, y1, L.ghost)
	face.CanQuery = false
	text(face, f == "S" and Enum.NormalId.Back or Enum.NormalId.Front, words, ROAD_FONT, rgb(246, 244, 238))
	if arrowDir then
		local ay, zf = y0 + (y1 - y0) * 0.2, z + s * 0.1
		local tail, neck, tip = (x0 + x1) / 2 - arrowDir * 1.5, (x0 + x1) / 2 + arrowDir * 0.9, (x0 + x1) / 2 + arrowDir * 1.6
		WB.rect(m, "Arrow", math.min(tail, neck), math.min(zf - 0.02, zf + 0.02), math.max(tail, neck), math.max(zf - 0.02, zf + 0.02), ay - 0.12, ay + 0.12, LK.white)
		WB.triangle(m, "ArrowHead", V(tip, ay, zf), V(neck, ay + 0.42, zf), V(neck, ay - 0.42, zf), 0.04, LK.white)
	end
	return m, b
end
-- A round sign on a post at (x, z), facing n (horizontal): red, a white bar; `words` on a plate below it
local function roundSign(parent, name, x, z, n, words)
	local m = WB.model(parent, name)
	WB.rect(m, "Post", x - 0.12, z - 0.12, x + 0.12, z + 0.12, 0, 7.6, LK.post)
	local cf = CFrame.fromMatrix(V(x, 6.6, z) + n * 0.2, n, V(0, 1, 0))
	Build.part(m, "Disc", V(0.08, 2.4, 2.4), cf, with(LK.red, { shape = CYL }))
	Build.part(m, "Bar", V(0.04, 0.5, 1.7), cf * CFrame.new(0.06, 0, 0), LK.white)
	local plate = Build.part(m, "Plate", V(0.06, 0.62, 2.2), CFrame.fromMatrix(V(x, 4.95, z) + n * 0.2, n, V(0, 1, 0)), LK.white)
	text(plate, Enum.NormalId.Right, words, ROAD_FONT, rgb(160, 24, 30))
	return m
end
-- A stop sign (an octagon: two crossed boards and four corner wedges) on a post at (x, z), facing n (the traffic it
-- stops comes towards it along -n), as the Junction's
local function stopSign(parent, x, z, n)
	local m = WB.model(parent, "StopSign")
	WB.rect(m, "Post", x - 0.12, z - 0.12, x + 0.12, z + 0.12, 0, 7.6, LK.post)
	local cf = CFrame.fromMatrix(V(x, 6.6, z) + n * 0.2, V(0, 1, 0):Cross(n), V(0, 1, 0), n)
	local w, s = 2.4, 2.4 * 0.4142
	Build.box(m, "Board", cf, V(-w / 2, -s / 2, 0), V(w / 2, s / 2, 0.08), LK.red)
	Build.box(m, "Board", cf, V(-s / 2, -w / 2, 0), V(s / 2, w / 2, 0.08), LK.red)
	for _, c in { { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } } do
		local function P(u, v) return (cf * CFrame.new(u, v, 0.04)).Position end
		WB.triangle(m, "Corner", P(c[1] * s / 2, c[2] * w / 2), P(c[1] * w / 2, c[2] * s / 2), P(c[1] * s / 2, c[2] * s / 2), 0.08, LK.red)
	end
	local face = Build.part(m, "Face", V(w * 0.9, s, 0.02), cf * CFrame.new(0, 0, 0.1), L.ghost)
	face.CanQuery = false
	text(face, Enum.NormalId.Back, "STOP", ROAD_FONT, rgb(246, 244, 238))
	return m
end

local SIGN_AT = {
	lane = { x0 = 31.5, x1 = 36.5, z = -846 }, -- the mouth's south corner, on the grass beyond the taper
	noEntry = { x = 193.5, z = -866 }, -- the lane's east end, its north side, in the planted strip
	stop = { x = 192.5, z = CW_WALK[1] - 2.2 }, -- beside the drive's west edge, before the sidewalk: 3.5 back from the edge,
	-- so a cargo van turning in from Commerce Way keeps all its room (body 1.9 from the sign; T&L's simulator, 2026-12-31)
}
local function lane()
	local mouthZ = LANE.z1 + FLARE.back -- -847
	local boxes = {
		{ LANE.x0, LANE.z0, LANE.x1, LANE.z1, "lane" },
		{ 40, LANE.z1, DRIVE.x0 - CORNER_CUT, LANE.kerb, "lane's south kerb" },
		{ BLVD_WALK[2], LANE.z1, BLVD_WALK[1] + FLARE.along, mouthZ, "mouth's cut corner" },
		{ DRIVE.x0 - CORNER_CUT, LANE.z1, DRIVE.x0, LANE.z1 + CORNER_CUT, "drive's cut corner" },
		{ EAST.x0, EAST.z1, EAST.x1, LANE.z0, "planted strip's old end" },
		{ ROWX[1], BACK, ROWX[2], LANE.z0, "back yards" },
		{ DRIVE.x0, DRIVE.z0, DRIVE.x1, CW_WALK[2], "drive" },
		{ BLVD_WALK[1], LANE.z0, BLVD_WALK[1] + KERB_RUN, mouthZ, "boulevard's sloped kerb" },
		{ SIGN_AT.lane.x0, SIGN_AT.lane.z - 0.6, SIGN_AT.lane.x1, SIGN_AT.lane.z + 0.6, "lane sign's place" },
		{ SIGN_AT.noEntry.x - 1.3, SIGN_AT.noEntry.z - 1.3, SIGN_AT.noEntry.x + 1.3, SIGN_AT.noEntry.z + 1.3, "no-entry sign's place" },
		{ SIGN_AT.stop.x - 1.3, SIGN_AT.stop.z - 1.3, SIGN_AT.stop.x + 1.3, SIGN_AT.stop.z + 1.3, "stop sign's place" },
	}
	local hit = inTheWay(boxes)
	if #hit > 0 then
		return 0, "NOT BUILT, nothing touched: in the way: " .. table.concat(hit, "; ")
	end
	local m = section(root(), "Lane")
	-- the paving, all at 0.8
	local pv = WB.model(m, "Paving")
	WB.rect(pv, "BackYard", ROWX[1], BACK, ROWX[2], LANE.z0, 0, FLOOR, LK.yard)
	WB.rect(pv, "Lane", LANE.x0, LANE.z0, LANE.x1, LANE.z1, 0, FLOOR, LK.asphalt)
	-- the mouth's south corner: the taper from (40, -851) towards (24, -847), east of the sidewalk
	local zAt = LANE.z1 + FLARE.back * (1 - (BLVD_WALK[2] - BLVD_WALK[1]) / FLARE.along) -- -848.5 at x 30
	paveTri(pv, "MouthCorner", { BLVD_WALK[2], LANE.z1 }, { BLVD_WALK[1] + FLARE.along, LANE.z1 }, { BLVD_WALK[2], zAt }, LK.asphalt)
	WB.rect(pv, "LaneKerb", BLVD_WALK[1] + FLARE.along, LANE.z1, DRIVE.x0 - CORNER_CUT, LANE.kerb, 0, FLOOR + 0.2, LK.kerb)
	paveTri(pv, "DriveCorner", { DRIVE.x0 - CORNER_CUT, LANE.z1 }, { DRIVE.x0, LANE.z1 }, { DRIVE.x0, LANE.z1 + CORNER_CUT }, LK.asphalt)
	WB.rect(pv, "StripEnd", EAST.x0, EAST.z1, EAST.x1, LANE.z0, 0, FLOOR, LK.asphalt)
	WB.rect(pv, "Drive", DRIVE.x0, DRIVE.z0, DRIVE.x1, DRIVE.z1, 0, FLOOR, LK.asphalt)
	WB.noGrass(pv, ROWX[1], BACK, ROWX[2], LANE.z0)
	WB.noGrass(pv, LANE.x0, LANE.z0, LANE.x1, mouthZ)
	WB.noGrass(pv, EAST.x0, EAST.z1, EAST.x1, LANE.z0)
	WB.noGrass(pv, DRIVE.x0, DRIVE.z0, DRIVE.x1, DRIVE.z1)
	-- both sidewalks straight across, their street edge sloped
	local walks = WB.model(m, "Sidewalks")
	local notes = {}
	local nB, lkB = cutWalk(BLVD_WALK[1], LANE.z0, BLVD_WALK[1] + KERB_RUN, mouthZ)
	if nB > 0 then kerbRamp(walks, BLVD_WALK[1], LANE.z0, BLVD_WALK[1] + KERB_RUN, mouthZ, "E", lkB) else table.insert(notes, "the boulevard's sidewalk wasn't found, its kerb isn't sloped") end
	local nC, lkC = cutWalk(DRIVE.x0, CW_WALK[2] - KERB_RUN, DRIVE.x1, CW_WALK[2])
	if nC > 0 then kerbRamp(walks, DRIVE.x0, CW_WALK[2] - KERB_RUN, DRIVE.x1, CW_WALK[2], "N", lkC) else table.insert(notes, "Commerce Way's sidewalk wasn't found, its kerb isn't sloped") end
	-- the back yards: bin stores (a pad, timber screens at its ends, two black bins and a blue one) and bike stops
	local yd = WB.model(m, "Yards")
	for _, p in PLACES do
		local y = YARDS[p.key]
		local ym = WB.model(yd, p.model, { Business = p.name })
		local b0, b1, z0, z1 = y.bins[1], y.bins[2], BACK + 0.5, BACK + 4.5
		WB.rect(ym, "BinPad", b0, z0, b1, z1, FLOOR, FLOOR + 0.1, LK.kerb)
		WB.rect(ym, "BinScreen", b0, z0, b0 + 0.3, z1, FLOOR + 0.1, FLOOR + 4.2, LK.screen)
		WB.rect(ym, "BinScreen", b1 - 0.3, z0, b1, z1, FLOOR + 0.1, FLOOR + 4.2, LK.screen)
		for k = 0, 2 do
			local x = b0 + 0.45 + k * 2.05
			WB.rect(ym, "Bin", x, z0 + 0.4, x + 1.9, z0 + 2.6, FLOOR + 0.1, FLOOR + 3.3, k == 2 and LK.binBlue or LK.binBlack)
			WB.rect(ym, "BinLid", x - 0.05, z0 + 0.35, x + 1.95, z0 + 2.75, FLOOR + 3.3, FLOOR + 3.45, LK.lid)
		end
		outline(ym, y.bike[1], BACK + 0.5, y.bike[2], BACK + 5.5, 0.2, LK.blue)
	end
	-- paint: the bays (yellow, open to the lane), the lane's one-way arrows, the drive's stop line
	local mk = WB.model(m, "Markings")
	for _, p in PLACES do
		local bay = YARDS[p.key].bay
		if bay then outline(mk, bay[1], BAYZ[1], bay[2], BAYZ[2], 0.3, LK.yellow, true) end
	end
	for _, x in { 50, 90, 130, 170 } do arrow(mk, V(x, 0, (LANE.z0 + LANE.z1) / 2), V(1, 0, 0)) end
	WB.rect(mk, "StopLine", DRIVE.x0 + 0.3, CW_WALK[1] - 1.6, (DRIVE.x0 + DRIVE.x1) / 2, CW_WALK[1] - 1.0, FLOOR, FLOOR + 0.03, LK.paint)
	-- signs
	local sg = WB.model(m, "Signs")
	postSign(sg, "ServiceLaneSign", SIGN_AT.lane.x0, SIGN_AT.lane.x1, SIGN_AT.lane.z, 4.2, 7.4, LK.blade, "S", "SERVICE LANE\nDeliveries only", 1)
	roundSign(sg, "NoEntrySign", SIGN_AT.noEntry.x, SIGN_AT.noEntry.z, V(1, 0, 0), "NO ENTRY")
	stopSign(sg, SIGN_AT.stop.x, SIGN_AT.stop.z, V(0, 0, -1))
	local n = WB.finish(m)
	return n, string.format("the back yards, the lane and the drive with the three kerbs; %d sidewalk pieces cut and set aside%s", nB + nC,
		#notes > 0 and ("; " .. table.concat(notes, "; ")) or "")
end

-- The insides (Interior Design's plan): RestaurantRowInside.luau, required only when they're built
local function insides()
	return require(script.Parent.RestaurantRowInside).build({
		places = PLACES,
		placeModel = placeModel,
		section = section,
		piecePlace = piecePlace,
	})
end

local SECTIONS = { { "Shell", shell }, { "Site", site }, { "Terraces", terraces }, { "Lane", lane }, { "Inside", insides } }

function RR.build(which)
	which = which or "All"
	local out = {}
	for _, s in SECTIONS do
		if which == "All" or which == s[1] then
			local n, note = s[2]()
			table.insert(out, string.format("%s: %s (%d parts)", s[1], note or "", n))
		end
	end
	local line = "[RestaurantRow] " .. table.concat(out, " | ")
	print(line)
	return line
end

function RR.report()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(RR.NAME)
	if not r then return "[RestaurantRow] not built" end
	local out = {}
	for _, p in PLACES do
		local m = r:FindFirstChild(p.model)
		if m then
			local parts, lights, shadows, glass, washed = 0, 0, 0, 0, 0
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					parts += 1
					if d.Name == "Glass" then
						glass += 1
						if d.Position.Y + d.Size.Y / 2 <= 12.01 then washed += 1 end
					end
				elseif d:IsA("Light") then
					lights += 1
					if d.Shadows then shadows += 1 end
				end
			end
			table.insert(out, string.format("%s %d parts, %d lights (%d shadows), %d Glass (%d to 12)", p.name, parts, lights, shadows, glass, washed))
		end
	end
	local line = "[RestaurantRow] " .. table.concat(out, " | ")
	print(line)
	return line
end

function RR.remove()
	local wb = workspace:FindFirstChild("Westbridge")
	local r = wb and wb:FindFirstChild(RR.NAME)
	if r then r:Destroy() end
	local back, lost = restore()
	local sq = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("BridgeSquare")
	local binM = sq and sq:FindFirstChild("Furniture") and sq.Furniture:FindFirstChild("Bins")
	for name in BINS_TO do
		local b = binM and binM:FindFirstChild(name)
		local move = b and b:GetAttribute("RR_Moved")
		if move then
			b:PivotTo(b:GetPivot() - move)
			b:SetAttribute("RR_Moved", nil)
			back += 1
		end
	end
	local line = string.format("[RestaurantRow] removed%s; %d pieces put back%s", r and "" or " (it wasn't built)", back, lost > 0 and string.format(", %d kept in GreyboxReplaced.%s", lost, RR.KEY) or "")
	print(line)
	return line
end

return RR
