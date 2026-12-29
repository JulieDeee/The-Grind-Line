--!nocheck
-- Westbridge Residential (sites 27-29): the homes Julie approved on 2026-12-19
-- (docs/world/WESTBRIDGE_RESIDENTIAL_PLAN.md). Grind Line Test ONLY. Lives in
-- ServerStorage.WestbridgeKit beside WB and Stairs and runs inside the kit clone (README.md).
--
-- Julie's order (2026-12-19): one representative home of each type first, measured (parts,
-- triangles, draw calls, memory, lights, the phone), the reusable pieces optimised, and only then
-- the copies. So each home is built on its own, under Workspace.Westbridge.Residential:
--   Residential.build("Site")      -- sets the greybox's north townhome block, small home 1 and block A aside
--   Residential.build("Site", { Townhome = true, Apartments = true }) -- only those two (small home 1
--                                  -- waits for Julie's answer on its size)
--   Residential.build("Townhome")  -- LindenCourt01 (TH-1), the north row's west end
--   Residential.build("SmallHome") -- WillowCrescent1 (SH-1, the craftsman), the crescent's first
--   Residential.build("SmallHomes", { 2, 3 }) -- the crescent's homes by number (2 the first colonial,
--                                  -- 3 the first cottage), each lot's greybox set aside as it's built
--   Residential.build("Apartments") -- Linden Court Apartments block A: five AP-1 flats, the core, the
--                                     bike room and the grounds round it
--   Residential.build("ApartmentsB") -- block B: five AP-2 flats, the core, the bike room, the grounds
--                                     and the residents' parking, their greybox set aside
--   Residential.measure()          -- counts for each built home (read-only)
--   Residential.check()            -- the stairs against Stairs.STD and the walking room on each floor
--   Residential.VIEWS              -- the camera views for PerfViews (triangles, draw calls)
--
-- What is built is the SHELL of the swappable-interior standard
-- (docs/world/SWAPPABLE_INTERIOR_STANDARD.md, section 2): outside walls, roof, floors, partition
-- walls, stairs, doors, windows and blinds, with the names and tags the interior is drawn from. A
-- room's paint, flooring, kitchen, lights and furniture are drawn on the owner's screen only
-- (Interior Design), so inside everything here is plain: plaster walls and ceilings, oak floors.
--
-- Plan coordinates: lx across the front from its left end as seen from the street or courtyard, lz
-- back from the front wall's outer face, y up from the ground (Y 0). Each home maps them to the
-- world, so the two townhome rows (one facing south, one north) share one plan. Walls are plain parts
-- round each opening, never cut (a cut wall's collision can fill a doorway: TECHNIQUES.md).

local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local Pieces = require(script.Parent.Pieces)
local Home = require(script.Parent.Home)
local WB = require(script.Parent.WB)
local Stairs = require(script.Parent.Stairs)

local Residential = {}
local V, rgb = WB.V, WB.rgb

local function hex(s)
	return Color3.fromRGB(tonumber(s:sub(2, 3), 16), tonumber(s:sub(4, 5), 16), tonumber(s:sub(6, 7), 16))
end

-- The looks: Julie's eight brick and door pairs (2026-12-20), round the townhome rows in this order.
-- One shared brick material in each colour, so the variety costs no meshes or textures.
local BRICK = {
	"#9c4a3a", -- classic red
	"#7b5038", -- warm brown
	"#c9a77c", -- sandstone
	"#56575b", -- charcoal
	"#b8693f", -- terracotta
	"#e4dcc6", -- cream
	"#6d2a2c", -- burgundy
	"#8f8a84", -- weathered grey
}
local DOOR = {
	"#1f3a5f", -- navy blue
	"#2f5a3a", -- forest green
	"#36383b", -- charcoal
	"#7a1f24", -- deep red
	"#4f6475", -- slate blue
	"#7f9475", -- sage green
	"#1b1b1d", -- black
	"#1d3557", -- deep blue
}
local Look = {
	stone = { color = rgb(214, 206, 190), finish = { material = Enum.Material.Limestone } }, -- cast stone
	base = { color = rgb(112, 108, 104), finish = { material = Enum.Material.Slate } }, -- the base course
	iron = { color = rgb(28, 28, 30), finish = Build.Finish.Metal },
	frame = { color = rgb(30, 30, 32), finish = Build.Finish.Paint }, -- window frames, painted black
	plaster = { color = rgb(244, 242, 236), finish = Build.Finish.Plaster },
	ceiling = { color = rgb(250, 249, 245), finish = Build.Finish.Plaster },
	oak = { color = rgb(190, 152, 108), finish = Build.Finish.Hardwood },
	roof = { color = rgb(58, 60, 64), finish = { material = Enum.Material.Asphalt } },
	blind = { color = rgb(236, 228, 210), finish = Build.Finish.Fabric, shadow = false },
	blindRail = { color = rgb(238, 236, 230), finish = Build.Finish.Paint, shadow = false }, -- its cassette and bar
	glass = { color = rgb(176, 196, 206), finish = Build.Finish.Glass, transparency = 0.2, reflectance = 0.2, shadow = false },
	frosted = { color = rgb(222, 230, 234), finish = Build.Finish.Glass, transparency = 0.45, shadow = false },
	-- the bike room's back windows: frosted right through. Its front is glass too, and through clear-ish panes
	-- the game drew the whole city behind the block (860,000 triangles from Market Street, 2026-12-26)
	milky = { color = rgb(186, 197, 203), finish = Build.Finish.Glass, shadow = false },
	planter = { color = rgb(34, 36, 38), finish = Build.Finish.Metal },
	trim = { color = rgb(244, 242, 236), finish = Build.Finish.Paint }, -- room doors' frames
	leaf = { color = rgb(248, 246, 240), finish = Build.Finish.Paint },
	brass = { color = rgb(190, 170, 120), finish = Build.Finish.Metal },
	cream = rgb(238, 232, 214),
}
local function brick(c)
	return { color = hex(c), finish = Build.Finish.Brick }
end
-- The townhomes' brick: Roblox's own brick, tinted. The shared GL_FoundationBrick variant has a red
-- map, so tinting it turned sandstone, cream, charcoal and grey into reds (seen in Studio, 2026-12-20);
-- the plain material shows Julie's eight colours true, one shared material for every home.
local function townBrick(c)
	return { color = hex(c), finish = { material = Enum.Material.Brick } }
end

----------------------------------------------------------------------------------------------------
-- A home's frame: plan (lx, lz) to the world
----------------------------------------------------------------------------------------------------
local function frameOf(o)
	local h = { sx = o.sx, sz = o.sz }
	function h.X(lx) return o.x0 + o.sx * lx end
	function h.Z(lz) return o.z0 + o.sz * lz end
	function h.P(lx, y, lz) return V(h.X(lx), y, h.Z(lz)) end
	function h.rect(m, name, lx0, lz0, lx1, lz1, y0, y1, look)
		return WB.rect(m, name, h.X(lx0), h.Z(lz0), h.X(lx1), h.Z(lz1), y0, y1, look)
	end
	h.front = V(0, 0, -o.sz) -- the way the front faces
	h.back = -h.front
	h.right = V(o.sx, 0, 0) -- the way lx grows
	-- a face frame at plan (lx, y, lz): +Z the given outward way, +X = up x outward (on the front,
	-- +X runs the way lx grows; on the back, against it)
	function h.face(lx, lz, outward, y)
		return CFrame.fromMatrix(h.P(lx, y or 0, lz), Vector3.yAxis:Cross(outward), Vector3.yAxis)
	end
	return h
end

-- A straight wall of plain parts round its openings. along "x": at lz t0..t1, running lx s0..s1;
-- along "z": at lx t0..t1, running lz s0..s1. Each opening is { a, b, y0, y1 } along the wall (no two
-- overlapping along it).
local function wall(h, m, name, along, s0, s1, t0, t1, y0, y1, openings, look)
	local ops = table.clone(openings or {})
	table.sort(ops, function(p, q) return p[1] < q[1] end)
	local function r(a, b, ya, yb)
		if b - a < 0.01 or yb - ya < 0.01 then return end
		if along == "x" then
			h.rect(m, name, a, t0, b, t1, ya, yb, look)
		else
			h.rect(m, name, t0, a, t1, b, ya, yb, look)
		end
	end
	local s = s0
	for _, o in ops do
		local a, b = math.max(o[1], s0), math.min(o[2], s1)
		if b > a then
			r(s, a, y0, y1)
			r(a, b, y0, math.clamp(o[3], y0, y1))
			r(a, b, math.clamp(o[4], y0, y1), y1)
			s = b
		end
	end
	r(s, s1, y0, y1)
end

local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- A spaced bed (docs/world/LANDSCAPING_STANDARD.md, rule 5): mulch discs as WB.bed lays them
-- ({ dx, dz, r } from `at`, world offsets), and only the plants listed ({ kind, dx, dz, scale }),
-- with mulch between them, so a bed keeps to the planting budget (WB.bed fills every 1.25)
local function spacedBed(parent, at, discs, plants, seed, y)
	local b = WB.model(parent, "Bed")
	local r = Random.new(seed)
	local x0, x1, z0, z1 = math.huge, -math.huge, math.huge, -math.huge
	for _, d in discs do
		local c = at + V(d[1], 0, d[2])
		WB.disc(b, "Mulch", c, d[3], y, y + 0.3, WB.Look.mulch)
		x0, x1 = math.min(x0, c.X - d[3]), math.max(x1, c.X + d[3])
		z0, z1 = math.min(z0, c.Z - d[3]), math.max(z1, c.Z + d[3])
	end
	WB.noGrass(b, x0 - 0.5, z0 - 0.5, x1 + 0.5, z1 + 0.5)
	for _, p in plants do
		Scene.place(b, p[1], CFrame.new(at.X + p[2], y + 0.3, at.Z + p[3]) * CFrame.Angles(0, r:NextNumber(0, math.pi * 2), 0), p[4] or 1)
	end
	return b
end

-- A long border along plan points { lx, lz, radius }: overlapping mulch discs every 1.8 or so, their
-- size eased between the points and nudged either side of the line so the edge isn't ruled; one
-- spacedBed a stretch, so each keeps a tight no-grass box. plants: { kind, lx, lz, scale } in plan.
local function border(parent, f, pts, plants, seed, y)
	local r = Random.new(seed)
	local beds = {}
	for k = 1, #pts - 1 do
		local a, b = pts[k], pts[k + 1]
		local A, B = f.P(a[1], 0, a[2]), f.P(b[1], 0, b[2])
		local n = math.max(1, math.ceil((B - A).Magnitude / 1.8))
		local side = (B - A).Unit:Cross(Vector3.yAxis)
		local discs = {}
		for j = (if k == 1 then 0 else 1), n do
			local t = j / n
			local c = A:Lerp(B, t) + side * (if j == n and k < #pts - 1 then 0 else r:NextNumber(-0.3, 0.3))
			table.insert(discs, { c.X, c.Z, a[3] + (b[3] - a[3]) * t + r:NextNumber(-0.2, 0.15) })
		end
		table.insert(beds, spacedBed(parent, Vector3.zero, discs, {}, seed + k, y))
	end
	for _, p in plants do
		local at = f.P(p[2], 0, p[3])
		Scene.place(beds[1], p[1], CFrame.new(at.X, y + 0.3, at.Z) * CFrame.Angles(0, r:NextNumber(0, math.pi * 2), 0), p[4] or 1)
	end
	return beds
end

-- A plain iron railing from a to b (points at its foot, level), `height` tall: top and bottom rails
-- and bars every half stud, merged into one piece that players can't walk through.
local function ironRail(parent, a, b, height)
	local len = (b - a).Magnitude
	local cf = CFrame.lookAt(a, b) -- -Z along the run
	local parts = {}
	local function add(name, size, at)
		table.insert(parts, Build.part(nil, name, size, cf * at, Look.iron))
	end
	add("TopRail", V(0.14, 0.12, len), CFrame.new(0, height - 0.06, -len / 2))
	add("BottomRail", V(0.1, 0.1, len), CFrame.new(0, 0.35, -len / 2))
	local n = math.max(1, math.floor(len / 0.5))
	for k = 0, n do
		add("Bar", V(0.07, height - 0.12, 0.07), CFrame.new(0, (height - 0.12) / 2, -len * k / n))
	end
	return Build.merge(parent, "Railing", parts, true)
end

-- A brick home's window, f the face frame at the bottom middle of the opening on the outer face: a
-- black-painted frame set into the brick, the sashes' meeting rail, mullions on a wide window, the
-- glass, a cast-stone lintel and sill, and the blind inside. The blind is the standard's
-- `Blind.<Room>.Window<n>` (tag HomeBlind): everyone but the home's owner sees it drawn.
-- The shell's blind in a window (Interior Design, 2026-12-20): a fabric roller blind, fully drawn,
-- read from outside as a real one: the cloth (Blind.<Room>.Window<n>, tagged HomeBlind, as the
-- standard names it), the cassette at its head and the weighted bar at its foot (each
-- BlindHeadRail / BlindBottomBar.<Room>.Window<n>, tagged HomeBlindRail with the same Room and
-- Window, so the interior hides all three together). The cloth is one of a few neutrals, changing
-- from home to home along a street: each home sets blindCloth before its windows are built.
-- Face frame: +Z out of the wall; the cloth's back is at z, a little inside the glass.
local BLINDS = { rgb(236, 228, 210), rgb(222, 218, 208), rgb(212, 202, 186), rgb(243, 241, 235) }
local blindCloth = BLINDS[1]
local function rollerBlind(m, f, x0, x1, y0, y1, z, room, n)
	local id = room .. ".Window" .. n
	local cloth = Build.box(m, "Blind." .. id, f, V(x0, y0 + 0.14, z - 0.06), V(x1, y1 - 0.3, z), { color = blindCloth, finish = Look.blind.finish, shadow = false })
	cloth.CanCollide = false
	cloth:AddTag("HomeBlind")
	cloth:SetAttribute("Room", room)
	cloth:SetAttribute("Window", n)
	for _, r in { { "BlindHeadRail", y1 - 0.3, y1, z - 0.22, z + 0.02 }, { "BlindBottomBar", y0, y0 + 0.14, z - 0.12, z } } do
		local p = Build.box(m, r[1] .. "." .. id, f, V(x0, r[2], r[4]), V(x1, r[3], r[5]), Look.blindRail)
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p:AddTag("HomeBlindRail")
		p:SetAttribute("Room", room)
		p:SetAttribute("Window", n)
	end
	return cloth
end

local function window(parent, f, w, hh, room, n, frosted)
	local m = WB.model(parent, if room then "Window." .. room .. "." .. n else "Window")
	local b, z0, z1 = 0.22, -0.45, -0.2
	local function bar(name, x0, y0, x1, y1, za, zb)
		return Build.box(m, name, f, V(x0, y0, za or z0), V(x1, y1, zb or z1), Look.frame)
	end
	bar("FrameL", -w / 2, 0, -w / 2 + b, hh)
	bar("FrameR", w / 2 - b, 0, w / 2, hh)
	bar("FrameB", -w / 2 + b, 0, w / 2 - b, b + 0.1)
	bar("FrameT", -w / 2 + b, hh - b, w / 2 - b, hh)
	local my = hh * 0.55
	bar("MeetingRail", -w / 2 + b, my - 0.1, w / 2 - b, my + 0.1, z0 - 0.04, z1 + 0.04)
	local mullions = if w > 6 then 2 else 0
	for k = 1, mullions do
		local x = -w / 2 + w * k / (mullions + 1)
		bar("Mullion", x - 0.09, b + 0.1, x + 0.09, hh - b)
	end
	Build.box(m, "Glass", f, V(-w / 2 + b, b + 0.1, -0.36), V(w / 2 - b, hh - b, -0.32), if frosted == "milky" then Look.milky elseif frosted then Look.frosted else Look.glass)
	Build.box(m, "Lintel", f, V(-w / 2 - 0.4, hh, 0), V(w / 2 + 0.4, hh + 0.8, 0.12), Look.stone)
	-- a deep stone sill (Julie, 2026-12-20: "deeper, more defined window sills"), 0.62 proud
	Build.box(m, "Sill", f, V(-w / 2 - 0.3, -0.45, -0.5), V(w / 2 + 0.3, 0.06, 0.62), Look.stone)
	if room then -- (none in a home's common parts, such as the flats' bike room)
		rollerBlind(m, f, -w / 2 + 0.08, w / 2 - 0.08, 0.45, hh - 0.04, -0.8, room, n)
	end
	return m
end

-- The kit's six-panel door with its casing (Pieces.door), kept shut: the Door tag comes off, so
-- DoorService leaves it alone, and every piece is anchored. Returns the leaf's model, renamed.
local function shutDoor(parent, f, w, hh, wallT, accent, name)
	local before = {}
	for _, c in parent:GetChildren() do before[c] = true end
	Pieces.door(parent, f, { w = w, h = hh, wall = wallT, accent = accent, trim = Look.cream })
	local leaf
	for _, c in parent:GetChildren() do
		if not before[c] then
			if c:HasTag("Door") then
				c:RemoveTag("Door")
				c.Name = name
				leaf = c
			end
			for _, d in c:GetDescendants() do
				if d:IsA("BasePart") then d.Anchored = true end
				if d:HasTag("Door") then d:RemoveTag("Door") end
			end
		end
	end
	return leaf
end

-- A room's doorway through a partition `t` thick, f the face frame at the bottom middle of the
-- opening on the face the door opens towards: jambs and head lining the opening, a casing on both
-- faces, and the door standing open, square to the wall, on its hinge side (-1 or 1 along f's X).
-- hinge nil: a cased opening with no door.
local function roomDoor(parent, f, w, hh, t, hinge, casing)
	local m = WB.model(parent, "RoomDoor")
	local j = 0.12
	local c = casing or 0.4 -- the casings' width (narrower where a door stands close to a corner)
	local function add(name, a, b, look) return Build.box(m, name, f, a, b, look or Look.trim) end
	add("JambL", V(-w / 2, 0, -t), V(-w / 2 + j, hh, 0))
	add("JambR", V(w / 2 - j, 0, -t), V(w / 2, hh, 0))
	add("Head", V(-w / 2 + j, hh - j, -t), V(w / 2 - j, hh, 0))
	for side = 1, 2 do
		local za, zb = if side == 1 then 0 else -t - 0.08, if side == 1 then 0.08 else -t
		add("CasingL", V(-w / 2 - c, 0, za), V(-w / 2, hh + 0.4, zb))
		add("CasingR", V(w / 2, 0, za), V(w / 2 + c, hh + 0.4, zb))
		add("CasingT", V(-w / 2, hh, za), V(w / 2, hh + 0.4, zb))
	end
	if hinge == "pocket" then -- a sliding door, in the wall: its edge and pull show at one jamb
		add("Leaf", V(w / 2 - j - 0.3, 0.08, -t / 2 - 0.08), V(w / 2 - j, hh - j - 0.05, -t / 2 + 0.08), Look.leaf)
		add("Pull", V(w / 2 - j - 0.34, 3.2, -t / 2 - 0.05), V(w / 2 - j - 0.3, 3.6, -t / 2 + 0.05), Look.brass)
		return m
	end
	if not hinge then return m end
	local hx = hinge * (w / 2 - j)
	local lw = w - 2 * j - 0.1
	local cx = hx - hinge * 0.08 -- the leaf's middle
	add("Leaf", V(hx, 0.08, 0.05), V(hx - hinge * 0.16, hh - j - 0.05, 0.05 + lw), Look.leaf)
	add("Handle", V(cx - 0.2, 3.3, lw - 0.3), V(cx + 0.2, 3.5, lw - 0.1), Look.brass)
	return m
end

-- The back door to the terrace (Julie, 2026-12-20: "a rear door with glass panels, subject to
-- residential privacy requirements"): a glazed door in the door colour, kept shut, its glass
-- frosted so the kitchen stays private; a cream casing outside, jambs and head through the wall.
-- Face frame as Pieces.door's: +Z out of the wall, the wall at z -wallT..0.
local function backDoor(parent, f, w, hh, wallT, accent)
	local m = WB.model(parent, "Door.Back")
	local paint = { color = accent, finish = Build.Finish.Paint }
	local cream = { color = Look.cream, finish = Build.Finish.Paint }
	local function add(list, name, a, b, look) table.insert(list, Build.box(nil, name, f, a, b, look)) end
	local trim = {}
	add(trim, "CasingL", V(-w / 2 - 0.4, 0, 0), V(-w / 2, hh + 0.4, 0.12), cream)
	add(trim, "CasingR", V(w / 2, 0, 0), V(w / 2 + 0.4, hh + 0.4, 0.12), cream)
	add(trim, "CasingT", V(-w / 2, hh, 0), V(w / 2, hh + 0.4, 0.12), cream)
	add(trim, "JambL", V(-w / 2, 0, -wallT), V(-w / 2 + 0.12, hh, 0), cream)
	add(trim, "JambR", V(w / 2 - 0.12, 0, -wallT), V(w / 2, hh, 0), cream)
	add(trim, "Head", V(-w / 2 + 0.12, hh - 0.12, -wallT), V(w / 2 - 0.12, hh, 0), cream)
	Build.merge(m, "Trim", trim, true)
	local x0, x1, zf, zb = -w / 2 + 0.2, w / 2 - 0.2, -0.3, -0.66
	local leaf = {}
	add(leaf, "StileL", V(x0, 0.1, zb), V(x0 + 0.45, hh - 0.2, zf), paint)
	add(leaf, "StileR", V(x1 - 0.45, 0.1, zb), V(x1, hh - 0.2, zf), paint)
	add(leaf, "BottomRail", V(x0 + 0.45, 0.1, zb), V(x1 - 0.45, 2.6, zf), paint)
	add(leaf, "TopRail", V(x0 + 0.45, hh - 0.65, zb), V(x1 - 0.45, hh - 0.2, zf), paint)
	add(leaf, "GlazingBar", V(-0.08, 2.6, zb + 0.1), V(0.08, hh - 0.65, zf - 0.1), paint)
	Build.merge(m, "Leaf", leaf, true)
	Build.box(m, "Glass", f, V(x0 + 0.45, 2.6, -0.5), V(x1 - 0.45, hh - 0.65, -0.46), Look.frosted)
	Build.box(m, "Handle", f, V(x1 - 0.85, 3.4, -0.3), V(x1 - 0.7, 4.0, -0.15), Look.brass)
	Build.box(m, "Threshold", f, V(-w / 2, 0, -wallT), V(w / 2, 0.1, 0.3), Look.brass)
	return m
end

-- A small outdoor wall light: a black plate and a frosted lamp, its light casting no shadow.
local function wallLight(parent, cf)
	local m = WB.model(parent, "WallLight")
	Build.part(m, "Plate", V(0.5, 0.9, 0.08), cf, Look.iron)
	local p = Build.part(m, "Lamp", V(0.34, 0.6, 0.34), cf * CFrame.new(0, 0, 0.25), { color = rgb(255, 232, 196), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	local l = Instance.new("PointLight")
	l.Color, l.Brightness, l.Range, l.Shadows = rgb(255, 214, 160), 0.6, 12, false
	l.Parent = p
	return m
end

-- A room's ceiling light (the interior standard's shell; 12ac, approved by Julie 2026-12-21): a
-- flush round diffuser at a light point, `Light.<Room>.CeilingLight<n>` (tag HomeLight; Room and
-- Point), its light 1.0 below the ceiling and off. The screen of the player inside the home switches
-- it on (Interior Design's InteriorController: the light enabled, the diffuser Neon); nobody else
-- sees it lit. h: the home's frame; (x, z) the point on the plan; cy the ceiling's height.
local function homeLight(parent, h, room, n, x, z, cy, range)
	local p = Build.part(parent, "Light." .. room .. ".CeilingLight" .. n, V(0.14, 1.6, 1.6), CFrame.new(h.P(x, cy - 0.07, z)) * CFrame.Angles(0, 0, math.pi / 2), {
		color = rgb(255, 238, 214), finish = Build.Finish.Paint, collide = false, shadow = false, shape = Enum.PartType.Cylinder,
	})
	p.CanQuery, p.CanTouch = false, false
	p:AddTag("HomeLight")
	p:SetAttribute("Room", room)
	p:SetAttribute("Point", "CeilingLight" .. n)
	local a = Instance.new("Attachment")
	a.Name = "LightSource"
	a.Position = V(-0.93, 0, 0) -- the part's X is up: 1.0 below the ceiling
	a.Parent = p
	local l = Instance.new("PointLight")
	l.Name = "Light"
	l.Color, l.Brightness, l.Range, l.Shadows, l.Enabled = rgb(255, 233, 204), 1.2, range, false, false
	l.Parent = a
	return p
end

----------------------------------------------------------------------------------------------------
-- TH-1, the townhome: 21.7 x 38, three storeys (re-planned, 12ac; 19 x 32 until then)
----------------------------------------------------------------------------------------------------
-- Refined 2026-12-19 for the stair standard (plan section 2): the stair is a U across the middle,
-- 19 risers a storey (0.579) on goings of 1.0. Julie grew the home to 19 x 32 (2026-12-19, evening)
-- to restore the en-suite.
-- Scale review (Julie, 2026-12-20: interior doorways 3-3.5 clear, front entrances about 4 x 7-8, halls
-- about 4, stairs 4-5): each flight is now 4.2 wide (3.6 before), between partitions at lz 12.8-13.2
-- and 21.8-22.2, so the front rooms are 17 x 11.8 (13 before) and the back rooms stay 17 x 8.8.
-- Every room door is 3.6 (3.2 clear past its jambs and open leaf), its 0.4 casings clear of the walls
-- beside it; the WC's and en-suite's are 3.4 (3.0 clear; 2.6 before), as a 3.6 door's casings would run
-- into their walls. The front door is 4.2 x 7.8 and the back door 3.8 x 7.8 (3.6 x 7.4 before), and
-- the hall stays 4 wide. Interior Design's check of the furniture (2026-12-20): the front door sits at
-- lx 2.7-6.9, so its area (0.5 a side) clears the sofa's place, with the windows above it moved to
-- match; the WC runs on under flight B to lx 12.6 (5.3 long before), so the toilet faces its door with
-- the door's 4-deep area clear (the toilet could not fit in 5.3 behind a door opening in, and a door
-- opening out would stand across the hall or the stair's foot).
--   Ground: living room (front), hall, WC under the stair, kitchen and dining (back), back door to
--   a raised terrace level with the kitchen floor.
--   First: Bedroom 2 (front), hall, bathroom with laundry (back).
--   Second: main bedroom (front) with its en-suite in the front left corner, landing, Bedroom 3 or
--   a study (back; a single bed).
-- Re-planned deeper (12ac; Julie, 2026-12-21: "Re-plan them", then "Make them deeper"; picture 32;
-- approved the same day, "floor plans are approved"; the notes above are the plan before it):
-- 21.7 wide (7 a row in the rows' 152) and 38 deep, the backs where they were and the fronts 6
-- further into the courtyard. Every floor: a front room 16.5 deep across the whole width (19.7), the U
-- stair across the middle and a back room 10.1 deep. Ground: the living room (the front door opens
-- onto its 5-wide walk to the hall), the hall and the WC under flight B, the garden room (spare) with
-- the back door. First: the kitchen and dining (front), Bedroom 2 or a study (back, spare). Second:
-- the master bedroom (front, turned: the bed's head on the neighbour's wall, Interior Design 53db1f6),
-- the bathroom and laundry (back). The hall and landings are 5 clear past flight A's foot.
local TH = {
	W = 152 / 7, D = 38,
	BRICK = 0.5, INNER = 1.0, -- brick outside, a plaster lining inside it: the inner faces stand 1.0 in
	F = { 2.4, 13.4, 24.4 }, -- the storeys' floor tops (11 apart; a stoop up to the first)
	SLAB = 0.6, BOARD = 0.1, -- the floor slabs (their underside is the ceiling) and the oak on them
	ROOF = 35.4, PARAPET = 38.4,
	FP = { 17.5, 17.9 }, BP = { 26.5, 26.9 }, -- the partitions in front of and behind the stair
	SPINE = { 22.1, 22.3 }, -- between the stair's two flights (each 4.2 wide)
	WCDOOR = 3.4, -- the WC under flight B is 4.2 across: its casings fill it exactly
	WCEND = 14.1, -- the WC's end wall (lx 14.1-14.3), where flight B's underside is about 6.0 up
	HALL = 6.5, -- the hall is lx 1-6.5 (5 clear past flight A's stringer); flight A starts at lx 6.5
	LANDING = 15.5, -- the half landing, lx 15.5-20.7
	RISE = 11 / 19,
	DOOR = { w = 4.2, h = 7.8 }, -- the front door (3.96 between the jambs)
	-- the glazed back door: 3.8 (3.56 between the jambs), leaving its area (0.5 each side) a 2.4 planter place on
	-- its right and a bench, side table and planter on its left (Interior Design's terrace places)
	BACKDOOR = { w = 3.8, h = 7.8 },
	ROOMDOOR = { w = 3.6, h = 7.6 }, -- Stairs.STD's doorway
}
-- Each storey's openings in the front and back walls: windows { lx0, lx1, sill, head (above the
-- floor), room, n } and the doors { lx0, lx1 }. Upper windows line up over the door and window below.
TH.FRONT = {
	{ door = { 2.2, 6.4 }, { 10.4, 19.0, 2.4, 8.4, "Living", 1 } },
	{ { 2.0, 6.6, 2.6, 8.6, "Kitchen", 1 }, { 12.4, 17.0, 2.6, 8.6, "Kitchen", 2 } },
	{ { 2.0, 6.6, 2.6, 8.6, "Bedroom1", 1 }, { 12.4, 17.0, 2.6, 8.6, "Bedroom1", 2 } },
}
TH.BACK = {
	{ door = { 14.4, 18.2 }, { 2.8, 7.4, 2.6, 8.6, "GardenRoom", 1 } },
	{ { 2.8, 7.4, 2.6, 8.6, "Bedroom2", 1 }, { 12.4, 17.0, 2.6, 8.6, "Bedroom2", 2 } },
	-- frosted and high, over the basin and the washer
	{ { 2.8, 7.4, 4.2, 8.6, "Bathroom", 1, frosted = true }, { 12.4, 17.0, 4.2, 8.6, "Bathroom", 2, frosted = true } },
}
-- The room lights' points (12ac): { room, lx, lz, storey, range }; the WC's on flight B's soffit
TH.LIGHTS = {
	{ "Living", 8.6, 9.25, 1, 18 }, { "Living", 15.4, 9.25, 1, 18 }, { "Hall", 3.7, 22.2, 1, 14 },
	{ "WC", 9.5, 20.0, 1, 12, soffit = true }, { "GardenRoom", 10.85, 31.95, 1, 16 },
	{ "Kitchen", 15.0, 9.25, 2, 18 }, { "Kitchen", 9.6, 7.2, 2, 16 }, { "Landing", 3.7, 22.2, 2, 14 }, { "Bedroom2", 10.85, 31.95, 2, 16 },
	{ "Bedroom1", 6.0, 9.25, 3, 18 }, { "Bedroom1", 15.0, 9.25, 3, 18 }, { "Landing", 3.7, 22.2, 3, 14 }, { "Bathroom", 10.85, 31.95, 3, 16 },
}
TH.ROWS = {
	-- the north row faces south (front z -982, back -1,020): homes 1-7 from the west end
	north = function(i) return { x0 = -566 + (i - 1) * TH.W, z0 = -982, sx = 1, sz = -1 } end,
	-- the south row faces north (front -952, back -914): homes 8-14 from the west end; a home's lx 0
	-- (its left as seen from the courtyard) is its east side
	south = function(i) return { x0 = -566 + i * TH.W, z0 = -952, sx = -1, sz = 1 } end,
}

-- A marker for the camera on a stair whose landings are open to a much longer view (QA, 2026-12-25: one
-- jump of about 10 at block A's upper landing and at house 1's half landing): invisible, not solid, seen
-- by no ray. It does nothing by itself; the player's screen (Gameplay's CameraZoneController) finds it by
-- its tag and keeps the zoom to MaxZoom while the body's middle is inside
local function cameraZone(parent, h, x0, z0, x1, z1, y0, y1)
	local zone = h.rect(parent, "CameraZone", x0, z0, x1, z1, y0, y1, { transparency = 1, collide = false, shadow = false })
	zone.CanQuery, zone.CanTouch = false, false
	zone:SetAttribute("MaxZoom", 5)
	zone:AddTag("CameraZone")
	return zone
end

-- the openings of one storey's front or back wall, in the wall's terms ({ lx0, lx1, y0, y1 })
local function openingsOf(list, y)
	local ops = {}
	if list.door then table.insert(ops, { list.door[1], list.door[2], y, y + TH.DOOR.h }) end
	for _, o in ipairs(list) do table.insert(ops, { o[1], o[2], y + o[3], y + o[4] }) end
	return ops
end

-- Each plant's mesh is tagged FarPlant: the game fades it out on a player's screen when it's far off
-- (FarPlantController), because both rows' plants are over half of the courtyard's triangles
local FAR_PLANTS = { ParkAlyssum = true, ParkCatmintLow = true, ParkGrassLow = true, ParkPhloxLow = true, ParkSalvia = true, Boxwood = true }
local function tagFarPlants(m)
	for _, d in m:GetDescendants() do
		local up = d.Parent -- (in the game a plant is Boxwood > body > its mesh)
		if d:IsA("BasePart") and (FAR_PLANTS[up.Name] or FAR_PLANTS[up.Parent.Name]) then d:AddTag("FarPlant") end
	end
end

local function townhome(parent, row, i, n)
	local number = if row == "north" then i else 7 + i
	local id = string.format("LindenCourt%02d", number)
	local h = frameOf(TH.ROWS[row](i))
	local W, D, F, BR, IN = TH.W, TH.D, TH.F, TH.BRICK, TH.INNER
	local FP, BP, SP = TH.FP, TH.BP, TH.SPINE
	local look = (i - 1 + (if row == "north" then 0 else 3)) % #BRICK + 1 -- as picture 30 colours them
	local B = townBrick(BRICK[look])
	local accent = hex(DOOR[look])
	local function ceil(s) return (if s < 3 then F[s + 1] else TH.ROOF) - TH.SLAB end
	blindCloth = BLINDS[(number - 1) % #BLINDS + 1]
	-- the row's open ends, with n of its homes built (8 when it's whole): the north row's lx W side
	-- meets home i + 1, the south row's meets home i - 1
	n = n or 7
	local leftOpen = if row == "north" then i == 1 else i == n
	local rightOpen = if row == "north" then i == n else i == 1

	local m = WB.model(parent, id, {
		HomeId = id, Plan = "TH1", Mirrored = false, Address = number .. " Linden Court",
	})
	m:AddTag("Home")

	-- the storeys' floor parts the interior measures from (the standard's section 2): one per storey
	-- over the home's footprint, its top at the floor, +Z towards the front; no collision, unseen
	local floors = WB.model(m, "Floors")
	floors.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
	for s = 1, 3 do
		local at = h.P(W / 2, F[s] - 0.05, D / 2)
		local p = Build.part(floors, "Floor" .. (s - 1), V(W, 0.1, D), CFrame.fromMatrix(at, h.right, Vector3.yAxis), { transparency = 1, collide = false, shadow = false })
		p.CanQuery, p.CanTouch = false, false
		p:AddTag("HomeFloor")
		p:SetAttribute("Storey", s - 1)
	end

	local shell = WB.model(m, "Shell")
	-- the base course under the ground floor (a little proud at the front), then the brick, storey by
	-- storey round each one's openings, and the party walls to the parapet
	h.rect(shell, "BaseCourse", 0, -0.1, W, D, 0, F[1] - 0.1, Look.base)
	for s = 1, 3 do
		local y0 = if s == 1 then F[1] - 0.1 else F[s]
		local y1 = if s < 3 then F[s + 1] else TH.PARAPET
		wall(h, shell, "Brick", "x", 0, W, 0, BR, y0, y1, openingsOf(TH.FRONT[s], F[s]), B)
		wall(h, shell, "Brick", "x", 0, W, D - BR, D, y0, y1, openingsOf(TH.BACK[s], F[s]), B)
	end
	h.rect(shell, "PartyWall", 0, BR, BR, D - BR, F[1] - 0.1, TH.PARAPET, B)
	h.rect(shell, "PartyWall", W - BR, BR, W, D - BR, F[1] - 0.1, TH.PARAPET, B)
	-- cast stone: a string course over the ground floor; under the parapet a stepped cornice (Julie,
	-- 2026-12-20: "a slightly more pronounced roof cornice"): a frieze, a bed moulding and the corona
	-- standing 0.95 proud, front and back, returned round a row's open ends; the parapet's coping.
	-- Brick detailing in the wall's own brick: a corbelled band under the frieze and a band at the top
	-- floor's level, each a little proud.
	local P = TH.PARAPET
	local tiers = {
		{ "CorbelBand", 0.14, P - 2.45, P - 2.05, B },
		{ "Frieze", 0.18, P - 1.95, P - 1.0, Look.stone },
		{ "CorniceBed", 0.5, P - 1.0, P - 0.65, Look.stone },
		{ "Cornice", 0.95, P - 0.65, P, Look.stone },
	}
	local openEnds = {}
	if leftOpen then table.insert(openEnds, 0) end
	if rightOpen then table.insert(openEnds, W) end
	for _, t in tiers do
		h.rect(shell, t[1], 0, -t[2], W, 0, t[3], t[4], t[5])
		h.rect(shell, t[1], 0, D, W, D + t[2], t[3], t[4], t[5])
		for _, e in openEnds do
			local a, b = if e == 0 then -t[2] else W, if e == 0 then 0 else W + t[2]
			h.rect(shell, t[1], a, -t[2], b, D + t[2], t[3], t[4], t[5])
		end
	end
	for _, at in { { -0.15, 0 }, { D, D + 0.15 } } do
		h.rect(shell, "StringCourse", 0, at[1], W, at[2], F[2] - 0.55, F[2] - 0.05, Look.stone)
		h.rect(shell, "BrickBand", 0, at[1] + 0.03, W, at[2] - 0.03, F[3] - 0.45, F[3] - 0.05, B)
	end
	h.rect(shell, "Coping", 0, -1.05, W, BR + 0.1, P, P + 0.25, Look.stone)
	h.rect(shell, "Coping", 0, D - BR - 0.1, W, D + 1.05, P, P + 0.25, Look.stone)
	h.rect(shell, "Coping", 0, BR + 0.1, BR + 0.1, D - BR - 0.1, TH.PARAPET, TH.PARAPET + 0.25, Look.stone)
	h.rect(shell, "Coping", W - BR - 0.1, BR + 0.1, W, D - BR - 0.1, TH.PARAPET, TH.PARAPET + 0.25, Look.stone)
	for _, e in openEnds do -- over the cornice's return
		h.rect(shell, "Coping", if e == 0 then -1.05 else W, -1.05, if e == 0 then 0 else W + 1.05, D + 1.05, P, P + 0.25, Look.stone)
	end
	-- the roof: its slab (the top floor's ceiling) and a flat covering behind the parapet
	h.rect(shell, "RoofSlab", BR, BR, W - BR, D - BR, TH.ROOF - TH.SLAB, TH.ROOF, Look.ceiling)
	h.rect(shell, "Roof", BR, BR, W - BR, D - BR, TH.ROOF, TH.ROOF + 0.1, Look.roof)

	-- floors: the ground floor's oak over the base course; above, a slab and its oak round the stair
	-- (front and back zones, the hall, and the step off flight B)
	h.rect(shell, "Boards", BR, BR, W - BR, D - BR, F[1] - TH.BOARD, F[1], Look.oak)
	for s = 2, 3 do
		local y = F[s]
		for _, r in { { BR, BR, W - BR, FP[2] }, { BR, BP[1], W - BR, D - BR }, { BR, FP[2], TH.HALL, BP[1] }, { TH.HALL, FP[2], TH.HALL + 1, SP[1] } } do
			h.rect(shell, "Slab", r[1], r[2], r[3], r[4], y - TH.SLAB, y - TH.BOARD, Look.ceiling)
			h.rect(shell, "Boards", r[1], r[2], r[3], r[4], y - TH.BOARD, y, Look.oak)
		end
	end

	-- the plaster lining inside the brick, storey by storey; beside the stair well the right-hand
	-- lining runs unbroken from the ground floor to the top floor's ceiling
	for s = 1, 3 do
		local y, cy = F[s], ceil(s)
		wall(h, shell, "Lining", "x", BR, W - BR, BR, IN, y, cy, openingsOf(TH.FRONT[s], y), Look.plaster)
		wall(h, shell, "Lining", "x", BR, W - BR, D - IN, D - BR, y, cy, openingsOf(TH.BACK[s], y), Look.plaster)
		h.rect(shell, "Lining", BR, IN, IN, D - IN, y, cy, Look.plaster)
		h.rect(shell, "Lining", W - IN, IN, W - BR, FP[2], y, cy, Look.plaster)
		h.rect(shell, "Lining", W - IN, BP[1], W - BR, D - IN, y, cy, Look.plaster)
	end
	h.rect(shell, "Lining", W - IN, FP[2], W - BR, BP[1], F[1], ceil(3), Look.plaster)

	-- the windows and blinds, and the front and back doors
	for s = 1, 3 do
		for _, side in { { TH.FRONT[s], 0, h.front }, { TH.BACK[s], D, h.back } } do
			for _, o in ipairs(side[1]) do
				window(shell, h.face((o[1] + o[2]) / 2, side[2], side[3], F[s] + o[3]), o[2] - o[1], o[4] - o[3], o[5], o[6], o.frosted)
			end
		end
	end
	local fx = (TH.FRONT[1].door[1] + TH.FRONT[1].door[2]) / 2
	local fd = h.face(fx, 0, h.front, F[1])
	local front = shutDoor(shell, fd, TH.DOOR.w, TH.DOOR.h, IN, accent, "Door.Front")
	if front then front:AddTag("HomeDoor") end
	local bx = (TH.BACK[1].door[1] + TH.BACK[1].door[2]) / 2
	local bd = h.face(bx, D, h.back, F[1])
	backDoor(shell, bd, TH.BACKDOOR.w, TH.BACKDOOR.h, IN, accent)
	-- the front door's stone hood on two brackets, the house number and a lantern
	local hood = TH.DOOR.h + 1.05
	Build.box(shell, "DoorHood", fd, V(-3.4, hood, 0), V(3.4, hood + 0.35, 1.3), Look.stone)
	for _, x in { -3.2, 3.2 } do
		Build.box(shell, "HoodBracket", fd, V(x - 0.15, hood - 0.95, 0), V(x + 0.15, hood, 1.1), Look.stone)
	end
	Home.number(shell, fd, 4.0, 6.8, tostring(number), 0.02)
	Scene.place(shell, "Lantern", fd * CFrame.new(-4.05, 6.9, 0.5))
	-- at the back, a small wall light beside the back door (Julie, 2026-12-20), casting no shadow
	wallLight(shell, bd * CFrame.new(TH.BACKDOOR.w / 2 + 0.8, 6.6, 0.08))

	-- the partitions: on the ground floor only round the stair and the WC (the hall is open to the
	-- living room and the kitchen); above, the hall's walls with a door to each room
	local inner = WB.model(m, "Partitions")
	local RD = TH.ROOMDOOR
	for s = 1, 3 do
		local y, cy = F[s], ceil(s)
		if s == 1 then
			h.rect(inner, "Partition", TH.HALL - 0.1, FP[1], W - IN, FP[2], y, cy, Look.plaster)
			h.rect(inner, "Partition", TH.HALL, BP[1], W - IN, BP[2], y, cy, Look.plaster)
		else
			local door = { { 1.4, 1.4 + RD.w, y, y + RD.h } }
			wall(h, inner, "Partition", "x", IN, W - IN, FP[1], FP[2], y, cy, door, Look.plaster)
			wall(h, inner, "Partition", "x", IN, W - IN, BP[1], BP[2], y, cy, door, Look.plaster)
			local dx = 1.4 + RD.w / 2
			roomDoor(inner, h.face(dx, FP[1], h.front, y), RD.w, RD.h, FP[2] - FP[1], -1)
			roomDoor(inner, h.face(dx, BP[2], h.back, y), RD.w, RD.h, BP[2] - BP[1], 1)
		end
	end
	-- the WC under flight B: its wall to the hall, with a door, and its end wall under the flight
	local wcDoor = { FP[2] + 0.4, FP[2] + 0.4 + TH.WCDOOR }
	wall(h, inner, "Partition", "z", FP[2], SP[1], TH.HALL - 0.1, TH.HALL + 0.1, F[1], ceil(1), { { wcDoor[1], wcDoor[2], F[1], F[1] + RD.h } }, Look.plaster)
	roomDoor(inner, h.face(TH.HALL + 0.1, (wcDoor[1] + wcDoor[2]) / 2, h.right, F[1]), TH.WCDOOR, RD.h, 0.2, 1)

	-- the stair, storey by storey: flight A up the back band to the half landing, flight B back along
	-- the front band, the spine between them; on the top floor a glass guard over flight A's well
	local stair = WB.model(m, "Stair")
	local wcFlight
	local zA = { h.Z(SP[2]), h.Z(BP[1]) }
	local zB = { h.Z(FP[2]), h.Z(SP[1]) }
	table.sort(zA)
	table.sort(zB)
	for s = 1, 2 do
		local y = F[s]
		local _, A = Stairs.flight(stair, "FlightA" .. s, {
			axis = "X", dir = h.sx, at = h.X(TH.HALL), from = zA[1], to = zA[2], y = y,
			risers = 10, rise = TH.RISE, going = 1.0, sides = { "wall", "wall" },
			under = if s == 1 then "closed" else "open",
		})
		Stairs.landing(stair, "Landing" .. s, h.X(TH.LANDING), h.Z(FP[2]), h.X(W - IN), h.Z(BP[1]), A.top)
		local _, Bf = Stairs.flight(stair, "FlightB" .. s, {
			axis = "X", dir = -h.sx, at = h.X(TH.LANDING), from = zB[1], to = zB[2], y = A.top,
			risers = 9, rise = TH.RISE, going = 1.0, sides = { "wall", "wall" }, under = "open",
		})
		if s == 1 then -- the WC's end wall, up to the flight's underside
			wcFlight = Bf
			h.rect(stair, "WCEndWall", TH.WCEND, FP[2], TH.WCEND + 0.2, SP[1], F[1], Bf.underside(h.X(TH.WCEND + 0.1)), Look.plaster)
		end
	end
	h.rect(stair, "Spine", TH.HALL, SP[1], TH.LANDING, SP[2], F[1], ceil(3), Look.plaster)
	local g0, g1, gx = h.Z(SP[2]), h.Z(BP[1]), h.X(TH.HALL)
	local rail = Stairs.STD.rail
	Build.part(stair, "Guard", V(0.08, rail - 0.2, math.abs(g1 - g0)), CFrame.new(gx, F[3] + 0.1 + (rail - 0.2) / 2, (g0 + g1) / 2), Stairs.Look.glass)
	rod(stair, "Handrail", V(gx, F[3] + rail, g0), V(gx, F[3] + rail, g1), Stairs.STD.railSize, Stairs.Look.rail)

	-- the room lights (12ac): a flush fixture at each light point, off until the player inside
	-- switches it on; the WC's under flight B, turned to the soffit's slope
	local lights = WB.model(m, "Lights")
	local count = {}
	for _, q in TH.LIGHTS do
		count[q[1]] = (count[q[1]] or 0) + 1
		local p = homeLight(lights, h, q[1], count[q[1]], q[2], q[3], ceil(q[4]), q[5])
		if q.soffit and wcFlight then
			local d = -h.sx -- flight B climbs this way along X
			local slope = TH.RISE / 1.0
			local up = V(-d * slope, 1, 0).Unit -- the soffit's normal, upwards
			local at = h.P(q[2], wcFlight.underside(h.X(q[2])), q[3]) - up * 0.07
			p.CFrame = CFrame.fromMatrix(at, up, V(0, 0, 1):Cross(up), V(0, 0, 1))
		end
	end

	-- outside, the front: the stoop, the railed front garden, window boxes
	local yard = WB.model(m, "Garden")
	local sL, sR = fx - 2.8, fx + 2.8 -- 5.6 wide for the 4.2 door: 5.3 between the rails
	for k = 1, 4 do -- four steps of 0.6 on goings of 1.0, the last the platform at the door
		h.rect(yard, "Step", sL, -(4.4 - (k - 1)), sR, -0.1, (k - 1) * 0.6, k * 0.6, Look.stone)
	end
	local function nosing(lz) return 0.6 + (math.clamp(lz, -4.4, -1.4) + 4.4) * 0.6 end
	for _, sx in { sL + 0.15, sR - 0.15 } do
		local function at(lz, dy) return h.P(sx, nosing(lz) + dy, lz) end
		rod(yard, "StoopRail", at(-4.25, rail), at(-1.4, rail), 0.16, Look.iron)
		rod(yard, "StoopRail", at(-1.4, rail), at(-0.4, rail), 0.16, Look.iron)
		rod(yard, "StoopPost", at(-4.25, -0.6), at(-4.25, rail + 0.25), 0.22, Look.iron)
		for _, lz in { -3.4, -2.4, -1.4, -0.4 } do
			rod(yard, "Baluster", at(lz, 0), at(lz, rail), 0.08, Look.iron)
		end
	end
	-- (5 deep since the home grew to 32: it was 6)
	h.rect(yard, "Lawn", 0, -4.6, sL, -0.1, 0, 0.3, WB.Look.lawn)
	h.rect(yard, "Lawn", sR, -4.6, W, -0.1, 0, 0.3, WB.Look.lawn)
	h.rect(yard, "Path", sL, -5.0, sR, -4.4, 0, 0.32, WB.Look.pavers)
	h.rect(yard, "DwarfWall", 0, -5.0, sL - 0.4, -4.6, 0, 1.0, B)
	h.rect(yard, "DwarfWall", sR + 0.4, -5.0, W, -4.6, 0, 1.0, B)
	h.rect(yard, "Coping", 0, -5.05, sL - 0.4, -4.55, 1.0, 1.12, Look.stone)
	h.rect(yard, "Coping", sR + 0.4, -5.05, W, -4.55, 1.0, 1.12, Look.stone)
	for _, x in { sL - 0.4, sR } do
		h.rect(yard, "GatePier", x, -5.15, x + 0.4, -4.45, 0, 1.9, Look.stone)
	end
	ironRail(yard, h.P(0.15, 1.12, -4.8), h.P(sL - 0.4, 1.12, -4.8), 1.5)
	ironRail(yard, h.P(sR + 0.4, 1.12, -4.8), h.P(W - 0.15, 1.12, -4.8), 1.5)
	-- a spaced bed under the living room window, no tree: the library's dogwood (19 wide at the bed's
	-- scale) filled the 5-deep garden, hid the door and the window and reached into the brick. Grass
	-- either side of a salvia, 7,000 triangles (a full WB.bed here was 28,000)
	spacedBed(yard, h.P(sR + 5.8, 0, -2.4), { { -3.2, 0, 1.4 }, { 0, 0, 1.6 }, { 3.2, 0, 1.4 } },
		{ { "ParkGrassLow", -3.4, 0, 1.0 }, { "ParkSalvia", 0, 0, 1.0 }, { "ParkGrassLow", 3.4, 0, 1.0 } }, number * 17, 0.02)
	-- low boxwoods along the garden's sides (its right side always; the row's first home its left too)
	local sides = { W - 0.6 }
	if leftOpen then table.insert(sides, 0.6) end
	for _, lx in sides do
		for _, lz in { -3.9, -2.4, -0.9 } do
			Scene.place(yard, "Boxwood", CFrame.new(h.P(lx, 0.3, lz)) * CFrame.Angles(0, number + lz, 0), 1.0)
		end
	end
	-- window boxes under the upper front windows, on two iron brackets each. The phlox and catmint are
	-- World's lighter look-alikes (Julie, 2026-12-22: "go with the lighter boxes"): the same heights and
	-- places, about 27,800 triangles a home in all (47,800 with the park's own)
	for s = 2, 3 do
		for k, o in ipairs(TH.FRONT[s]) do
			local f = h.face((o[1] + o[2]) / 2, 0, h.front, F[s] + o[3])
			local w = o[2] - o[1]
			-- (hung under the deeper sill)
			Build.box(yard, "WindowBox", f, V(-w / 2, -1.45, 0.66), V(w / 2, -0.47, 1.5), Look.planter)
			for _, x in { -w / 2 + 0.6, w / 2 - 0.6 } do
				Build.box(yard, "BoxBracket", f, V(x - 0.05, -2.05, 0), V(x + 0.05, -1.45, 1.2), Look.iron)
			end
			local r = Random.new(number * 31 + s * 7 + k)
			for p = 0, 2 do
				local kind = ({ "ParkAlyssum", "ParkPhloxLow", "ParkCatmintLow" })[(p + s + k) % 3 + 1]
				local cf = f * CFrame.new(-w / 2 + 0.8 + p * (w - 1.6) / 2, -0.47, 1.08)
				Scene.place(yard, kind, CFrame.new(cf.Position) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), if kind == "ParkAlyssum" then 1.3 else 0.85)
			end
		end
	end

	-- outside, the back: a terrace level with the kitchen floor, walled to the street or the park.
	-- The lot ends 4 behind the home (Market Street's sidewalk; the Linear Park), so the terrace gains
	-- its room inside (Julie, 2026-12-20): the planter sits on the parapet, leaving the whole paving
	-- (W x 3.6) clear for the owner's own outdoor furniture, which is bought, never built in (its
	-- places are in the plan data). A privacy divider between neighbours: a brick base and piers with
	-- a dark slatted screen, 6 above the paving, on the party line. Each home builds the one on its
	-- right; at the row's ends they stand inside the lot. So a mid-row terrace's paving is clear from
	-- lx 0.2 to 18.8 (0.4 to 18.8 or 0.2 to 18.6 at the ends), 3.6 deep.
	local terrace = WB.model(m, "Terrace")
	local T0, T1 = D, D + 4 -- the strip behind the home
	local tf = F[1] -- the terrace floor, level with the kitchen's
	h.rect(terrace, "TerraceWall", 0, T0, W, T1, 0, tf - 0.1, B)
	h.rect(terrace, "Paving", 0, T0, W, T1 - 0.4, tf - 0.1, tf, WB.Look.pavers)
	h.rect(terrace, "Parapet", 0, T1 - 0.4, W, T1, tf - 0.1, tf + 1.2, B)
	h.rect(terrace, "Coping", 0, T1 - 0.85, W, T1 + 0.1, tf + 1.2, tf + 1.4, Look.stone)
	ironRail(terrace, h.P(0.4, tf + 1.4, T1 - 0.05), h.P(W - 0.4, tf + 1.4, T1 - 0.05), rail - 1.4)
	h.rect(terrace, "Planter", 1.0, T1 - 0.8, 9.5, T1 - 0.2, tf + 1.4, tf + 2.0, Look.planter)
	local r = Random.new(number * 13)
	for p = 0, 3 do
		-- one boxwood and three of the lighter grass (7,500 triangles; it was 15,000)
		local kind = ({ "Boxwood", "ParkGrassLow", "ParkGrassLow", "ParkGrassLow" })[(p + number) % 4 + 1]
		Scene.place(terrace, kind, CFrame.new(h.P(2.0 + p * 2.2, tf + 2.0, T1 - 0.5)) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), 0.75)
	end
	local dividers = { if rightOpen then W - 0.2 else W }
	if leftOpen then table.insert(dividers, 0.2) end
	local timber = { color = rgb(58, 46, 38), finish = Build.Finish.Hardwood }
	for _, x in dividers do
		h.rect(terrace, "DividerBase", x - 0.2, T0, x + 0.2, T1 - 0.4, tf, tf + 1.2, B)
		h.rect(terrace, "DividerCoping", x - 0.25, T0, x + 0.25, T1 - 0.4, tf + 1.2, tf + 1.35, Look.stone)
		h.rect(terrace, "DividerPier", x - 0.25, T1 - 1.1, x + 0.25, T1 - 0.4, tf + 1.35, tf + 6.0, B)
		local slats = {}
		for k = 0, 7 do
			local y = tf + 1.55 + k * 0.56
			table.insert(slats, h.rect(nil, "Slat", x - 0.08, T0 + 0.05, x + 0.08, T1 - 1.1, y, y + 0.42, timber))
		end
		table.insert(slats, h.rect(nil, "Post", x - 0.12, T0 + 0.05, x + 0.12, T0 + 0.35, tf + 1.35, tf + 6.0, timber))
		Build.merge(terrace, "DividerScreen", slats, true)
	end
	tagFarPlants(m)
	return m
end

----------------------------------------------------------------------------------------------------
-- SH-1, the small home: 32 x 26, two storeys, on Willow Crescent
----------------------------------------------------------------------------------------------------
-- 32 x 26 (Julie, 2026-12-20: "Increase the detached house footprint from 32 × 24 to 32 × 26 studs.
-- Proceed with the first detached house prototype using the previously proposed interior
-- improvements"; plan section 4, picture 32), to her scale review's targets (inside doors 3-3.5
-- clear, front doors about 4 x 7-8, halls about 4, stairs 4-5). The front is as approved; the house
-- is 2 deeper at the back. The outside walls are 0.7 (siding 0.4, lining 0.3): the 1.2 the wider stair
-- and corridor need comes out of the walls' insides, not the rooms, so every room keeps its width.
-- From the front door: the front hall (lz 0.7-4.3); the stair (4.2 wide) climbs straight up the
-- hall's left, 18 steps of 0.578 on goings of 1.0, to a landing across the back (lz 21.3-25.3); the
-- corridor (3.6) runs beside it to the back hall and the back door, and upstairs the gallery beside
-- the stairwell. Left: the living room (11 x 12.3) off the front hall, the kitchen and dining (11 x
-- 11.9) open to the back hall. Right: the den (10.8 x 13.3) and the bath and laundry. Upstairs:
-- Bedroom 1 (11 x 14.9) through the dressing room over the front door, the bathroom off the landing,
-- Bedroom 2 and the study off the gallery. Where a hinged leaf, open, would stand across a double
-- bed's place (the den, Bedroom 2), the door slides into the wall.
-- (That was the plan until 12ac. Re-planned for the four roomy rooms and approved by Julie on
-- 2026-12-21, "floor plans are approved": see SH below.)
--
-- Each home is built square to the world, its front facing -Z, round its own middle, and then
-- turned to face the crescent. Mirrored homes (the other side of their driveway, so the kitchen
-- always faces the drive) are the same plan with lx turned round. Three designs, three homes each,
-- each home its own colour (picture 31): a design changes the porch's columns, the shutters or
-- window boxes, the front door and its surround, and the gable, never a window or a room, so one
-- SH-1 Design Kit fits all nine.
local SH = {
	W = 32, D = 26, WALL = 0.7, SIDING = 0.4,
	F0 = 2.0, F1 = 12.4, TOP = 23.0, CEIL = 22.6, -- above the lot's ground
	SLAB = 0.6, BOARD = 0.1,
	-- Re-planned for the four roomy rooms (12ac, Julie's "Re-plan them", 2026-12-21; picture 27):
	-- downstairs the kitchen (lx 0.7-12.8) and the living room with the hall's walk (lx 12.8-31.3) open
	-- across the front, the walk 5 wide from the front door straight to the back door; the U stair at
	-- the back-left, off the back hall; upstairs the bathroom and the master bedroom across the front
	-- and a landing at the back. The living room and the bedroom run the whole depth (Julie,
	-- 2026-12-23: "remove the wall ... we do not need spare corners we need more space in the
	-- rooms"; picture 59): the landing keeps a side wall, so the bedroom still closes.
	WALK = { 13.3, 18.3 }, -- the hall's walk (lx), front door to back door: 5 clear past the stair's
	-- foot (its stringer reaches lx 13.3)
	KBACK = { 16.7, 17.1 }, -- the kitchen's back partition (its run's wall), upstairs the bathroom's
	BEDBACK = { 17.2, 17.6 }, -- upstairs, the bedroom's wall to the landing, with its door
	LANDSIDE = { 18.3, 18.7 }, -- upstairs, between the landing and the bedroom's back half
	BATHSIDE = { 13.4, 13.8 }, -- upstairs, between the bathroom and the bedroom
	FL1 = { 17.1, 21.1 }, FL2 = { 21.3, 25.3 }, -- the two flights' widths (lz); the spine between
	STAIRFOOT = 12.8, HALF = 4.8, -- flight 1's foot and flight 2's head (lx); the half landing's edge
	LANDB = 8.8, -- upstairs, the landing over flight 1's foot starts here (lx), with its guard
	RISERS = 9, -- a flight's risers (18 a storey)
	BATHDOOR = { 9.6, 13.2 }, BEDDOOR = { 14.2, 17.8 }, -- upstairs, in the back partitions (lx)
	RISE = 10.4 / 18,
	DOOR = { w = 4.2, h = 7.8 }, FRONT = 15.6, BACK = 15.3, -- the doors' middles (lx)
	BACKDOOR = { w = 3.8, h = 7.8 },
	ROOMDOOR = { w = 3.6, h = 7.6 }, -- 3.2 clear past the jambs and the open leaf
	NARROW = 3.4, -- a door close to a corner (the bathroom's, the dressing room's): 3.0 clear
	PORCH = 5, COLZ = -3.9, COLH = 8.4, -- the porch's depth, its columns' line and height
	COLUMNS = { 2.6, 11.8, 20.2, 29.4 },
	FOOT = { craftsman = 1.0, colonial = 0.7, cottage = 0.3 }, -- half each design's column foot
}
SH.COLOURS = { "#8a9a7b", "#5f7487", "#9b5a46", "#e4dcc6", "#7a7a4f", "#9a958c", "#c49a52", "#3f5a46", "#4b5d78" }
SH.STYLES = { "craftsman", "colonial", "cottage" }
SH.DOORS = { -- by design: its first, second and third home
	craftsman = { "#5a3b2a", "#7a2e2a", "#2f4a3a" },
	colonial = { "#2f3e52", "#1f1f22", "#6b2228" },
	cottage = { "#7a3b2e", "#2f6f73", "#c59a2b" },
}
SH.ROOFS = { craftsman = rgb(84, 70, 60), colonial = rgb(58, 60, 66), cottage = rgb(86, 92, 84) }
-- c: the approved body's middle (32 x 24); f the way the front faces (or a, its angle from +X towards
-- +Z); s: the driveway's side as tools/westbridge-plan/residential.luau settles it (1: the viewer's
-- left); trees: 2 to 5 a lot, one for each of SH.TREE_SPOTS in turn (the front's two, then the back
-- garden's; a maple only in the first and an oak only in front, so no crown reaches into a home). fwd: how far the front wall stands forward of
-- the approved one, so every back fence stays inside the street behind (Julie's 5B, 2026-12-20, with
-- the 32 x 26 house; plan section 3); garden: the back garden's depth to the fence (10 unless given).
-- The driveways stay on their lines, so World's kerb cuts don't move.
SH.HOMES = {
	{ c = { -548, -1092 }, f = { 1, 0 }, s = -1, trees = { "Birch", "Oak", "Pine" }, fwd = 2 },
	{ c = { -548, -1150 }, f = { 1, 0 }, s = -1, trees = { "Oak", "Pine" }, fwd = 2, asGiven = { [1] = true } },
	{ c = { -548, -1208 }, f = { 1, 0 }, s = 1, trees = { "Maple", "Pine", "Dogwood", "Birch" }, fwd = 2 },
	{ c = { -505, -1272 }, a = 29.5, s = 1, trees = { "Maple", "Pine", "Dogwood", "Birch", "Birch" } },
	-- (house 5's pine and house 6's first birch: Julie, 2026-12-26, "houses 5 and 6 approved new trees"; the dogwood
	-- and the maple planned there would have hung over the sidewalks)
	{ c = { -420, -1296 }, f = { 0, 1 }, s = -1, trees = { "Oak", "Birch", "Pine" }, fwd = 5, garden = 8 },
	{ c = { -340, -1294 }, f = { 0, 1 }, s = 1, trees = { "Birch", "Birch", "Pine", "Birch" }, fwd = 3, garden = 8 },
	{ c = { -262, -1284 }, a = 127.8, s = -1, trees = { "Oak", "Pine" }, fwd = 4.5 },
	{ c = { -218, -1215 }, f = { -1, 0 }, s = -1, trees = { "Maple", "Pine", "Dogwood" } },
	{ c = { -218, -1150 }, f = { -1, 0 }, s = -1, trees = { "Oak", "Birch", "Dogwood", "Pine", "Birch" } },
}
-- Willow Crescent's middle line: as World builds it (WestbridgeKit.WillowCrescent, WC.LINE: the plan's
-- straight runs joined by bends of radius 60), or the plan's points until that module is in the kit.
-- Asphalt 8 each side, then a sidewalk of 5
local crescent = script.Parent and script.Parent:FindFirstChild("WillowCrescent")
SH.CRES = if crescent then require(crescent).LINE else { { -470, -1051 }, { -495, -1110 }, { -495, -1185 }, { -462, -1230 }, { -400, -1256 }, { -325, -1250 }, { -272, -1211 }, { -258, -1155 }, { -275, -1095 }, { -310, -1051 } }
SH.CRES_EDGE = 13
-- The garden beds (Julie, 2026-12-24: "yes we can make them like maplewood"): raised, stone-edged beds of
-- soil against the porch, one each side of its steps, as Maplewood's are (src/kit/Lot.luau, Lot.Beds): lx
-- from and to, 4 deep. The garden job's own flowers are drawn in them (JobService's plantGardens), so
-- nothing is planted here. No JobType: Maplewood's garden calls must not come here.
SH.BEDS = { { 2.2, 12.0 }, { 19.2, 29.8 } }
SH.BED = { deep = 4, soil = 0.85, edge = 1.1, stone = 0.55 }
SH.WALKTOP = 0.8 -- the sidewalks' top (World, 2026-12-19: 0.8 on every Westbridge street)
-- The windows, as picture 32 places them: { wall, a0, a1 (lx on the front and back, lz on the
-- sides), sill and height above the floor, storey, room, n }; lights: a pair or a triple. The
-- open-plan room's blinds are all Living's (the standard's section 2).
SH.WINDOWS = {
	{ "front", 3.0, 10.5, 2.0, 5.4, 1, "Kitchen", 1, lights = 3, front = true }, -- by the table for four
	{ "front", 22.5, 28.5, 2.0, 5.4, 1, "Living", 1, front = true },
	{ "front", 3.0, 10.0, 2.4, 5.6, 2, "Bathroom", 1, lights = 2, front = true, frosted = true },
	{ "front", 14.5, 17.5, 3.0, 4.4, 2, "Bedroom1", 1 },
	{ "front", 22.5, 28.5, 2.4, 5.6, 2, "Bedroom1", 2, front = true },
	{ "back", 9.4, 12.2, 3.6, 3.8, 1, "Hall", 1 }, -- the alcove under the stair
	{ "back", 23.0, 28.0, 2.4, 5.0, 1, "Living", 3 },
	{ "back", 3.0, 10.0, 2.4, 5.6, 2, "Landing", 1, lights = 2 }, -- over the stair
	{ "back", 14.5, 17.5, 3.0, 4.4, 2, "Landing", 2 },
	{ "back", 22.0, 29.0, 2.4, 5.6, 2, "Bedroom1", 3, lights = 2 },
	{ "left", 3.0, 9.0, 2.0, 5.4, 1, "Kitchen", 2 },
	{ "left", 19.0, 23.0, 5.6, 3.8, 1, "Hall", 2 }, -- at the half landing
	{ "left", 4.0, 10.0, 3.6, 4.0, 2, "Bathroom", 2, frosted = true },
	{ "left", 18.0, 23.0, 2.4, 5.6, 2, "Landing", 3 },
	{ "right", 10.0, 16.0, 2.0, 5.4, 1, "Living", 2 },
	{ "right", 19.0, 24.0, 2.0, 5.4, 1, "Living", 4 },
	{ "right", 19.0, 24.0, 2.4, 5.6, 2, "Bedroom1", 4 }, -- (none behind the bed's head)
}
-- The room lights' points (12ac): { room, lx, lz, storey, range }
SH.LIGHTS = {
	{ "Living", 23.1, 10.3, 1, 18 }, { "Living", 15.3, 6.0, 1, 16 }, { "Kitchen", 6.4, 6.3, 1, 14 }, { "Kitchen", 6.8, 12.0, 1, 14 },
	{ "Hall", 15.8, 21.3, 1, 14 }, { "Living", 24.8, 21.4, 1, 14 },
	{ "Bedroom1", 17.5, 8.95, 2, 16 }, { "Bedroom1", 25.5, 8.95, 2, 16 }, { "Bathroom", 7.0, 8.7, 2, 16 }, { "Landing", 15.3, 21.4, 2, 14 }, { "Bedroom1", 24.5, 21.4, 2, 14 },
}
-- the front's two first (lz from the front wall), then the back garden's (lz from the back wall,
-- kept 1.5 inside the fence)
SH.TREE_SPOTS = { { 38, -12 }, { 43, -5 }, { 36.5, 8 }, { 22, 5.5 }, { 13, 8.5 } }
-- (WB.tree itself plants a street tree a quarter smaller than its scale here, never under 12 studs: Julie,
-- 2026-12-26, "make the trees near the streets, homes, building smaller"; the trunk's collider keeps its size.
-- A home's asGiven names the trees that keep their full size, because a smaller one's leaves would hang under
-- 7 studs over its driveway: Executive Development's rule 1, the same day)
SH.TREE_SCALE = { front = { Maple = 0.9 }, back = { Dogwood = 0.6 } } -- (else 1.0 in front, 0.85 behind)

local function shHome(n)
	local d = SH.HOMES[n]
	local f = if d.a then { math.cos(math.rad(d.a)), math.sin(math.rad(d.a)) } else d.f
	local mirrored = d.s == -1
	local G = 0
	-- the body's middle: the approved front wall (12 ahead of c), fwd further, then half the depth back
	local ahead = 12 + (d.fwd or 0) - SH.D / 2
	local c = { d.c[1] + f[1] * ahead, d.c[2] + f[2] * ahead }
	-- built square, the front to -Z: there the viewer's right is -X, which lx grows towards unless
	-- the home is mirrored
	local sx = if mirrored then 1 else -1
	local o = { x0 = c[1] - sx * SH.W / 2, z0 = c[2] - SH.D / 2, sx = sx, sz = 1 }
	local c3 = V(c[1], G, c[2])
	local turn = CFrame.new(c3) * CFrame.Angles(0, math.atan2(-f[1], -f[2]), 0) * CFrame.new(-c3)
	return {
		n = n, d = d, f = f, mirrored = mirrored, G = G, o = o, turn = turn,
		style = SH.STYLES[(n - 1) % 3 + 1], k = (n - 1) // 3 + 1,
		garden = d.garden or 10, -- the back garden's depth, to the fence
	}
end

-- Where plan (lx, y, lz) of a home ends up in the world, once it is turned
local function shWorld(home, lx, y, lz)
	return home.turn * frameOf(home.o).P(lx, y, lz)
end

local function distToLine(px, pz, line)
	local best = math.huge
	for i = 1, #line - 1 do
		local a, b = line[i], line[i + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local t = math.clamp(((px - a[1]) * dx + (pz - a[2]) * dz) / (dx * dx + dz * dz), 0, 1)
		best = math.min(best, math.sqrt((px - a[1] - dx * t) ^ 2 + (pz - a[2] - dz * t) ^ 2))
	end
	return best
end
-- Where the sidewalk's back edge is in front of a home, along lx (a negative lz)
local function toSidewalk(home, lx)
	local lz = -5
	while lz > -80 do
		local p = shWorld(home, lx, 0, lz)
		if distToLine(p.X, p.Z, SH.CRES) <= SH.CRES_EDGE then break end
		lz -= 0.25
	end
	return lz
end

local function wedge(parent, name, size, cf, look)
	local p = table.clone(look)
	p.class = "WedgePart"
	return Build.part(parent, name, size, cf, p)
end

-- the hinge side (1 or -1 along f's X) that folds an open door's leaf towards `dir`
local function hingeTowards(f, dir)
	return if f.XVector:Dot(dir) > 0 then 1 else -1
end

-- An SH-1 window: the kit's double-hung window in the sided wall (its casing, sill, sashes and
-- panes), a mullion between the lights of a pair or a triple, and the standard's blind inside.
local function shWindow(parent, f, w, hh, lights, room, n, frosted, trim)
	local cols = if lights == 3 then 6 elseif lights == 2 then 4 elseif w >= 4.4 then 3 else 2
	local win = Pieces.window(parent, f, { w = w, h = hh, wall = SH.WALL, cols = cols, rows = 2, shutters = false, trim = trim })
	win.Name = "Window." .. room .. "." .. n
	if lights > 1 then
		local gx0, gx1 = -w / 2 + 0.32, w / 2 - 0.32 -- where Pieces.window's panes start and end
		local bars = {}
		for k = 1, lights - 1 do
			local x = gx0 + (gx1 - gx0) * k / lights
			table.insert(bars, Build.box(nil, "Mullion", f, V(x - 0.16, 0.1, -0.68), V(x + 0.16, hh - 0.1, -0.3), { color = trim }))
		end
		Build.merge(win, "Mullions", bars, false)
	end
	local glass = win:FindFirstChild("Glass")
	if frosted and glass then
		glass.Color, glass.Transparency, glass.Reflectance = rgb(226, 232, 236), 0.5, 0.05
	end
	-- the blind just inside the room's face of the wall, clear of the sashes (z -0.62 to -0.36): the
	-- cloth between its cassette at the top and its bottom bar, as rollerBlind's (the townhomes' and
	-- the flats'), so the blind raised for the player inside keeps its cassette over the window (12ac)
	local id = room .. ".Window" .. n
	local x0, x1, y0, y1, z = -w / 2 + 0.14, w / 2 - 0.14, 0.3, hh - 0.16, -SH.WALL - 0.02
	local blind = Build.box(win, "Blind." .. id, f, V(x0, y0 + 0.14, z - 0.06), V(x1, y1 - 0.3, z), Look.blind)
	for _, r in { { "BlindHeadRail", y1 - 0.3, y1, z - 0.22, z + 0.02 }, { "BlindBottomBar", y0, y0 + 0.14, z - 0.12, z } } do
		local p = Build.box(win, r[1] .. "." .. id, f, V(x0, r[2], r[4]), V(x1, r[3], r[5]), Look.blindRail)
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p:AddTag("HomeBlindRail")
		p:SetAttribute("Room", room)
		p:SetAttribute("Window", n)
	end
	blind.CanCollide = false
	blind:AddTag("HomeBlind")
	blind:SetAttribute("Room", room)
	blind:SetAttribute("Window", n)
	return win
end

-- A panelled shutter's parts (for one merge), sw wide, f at its bottom middle on the wall's face
local function shutterParts(list, f, sw, hh, look)
	local function add(name, a, b) table.insert(list, Build.box(nil, name, f, a, b, look)) end
	add("Board", V(-sw / 2, 0, 0), V(sw / 2, hh, 0.1))
	add("StileL", V(-sw / 2, 0, 0.1), V(-sw / 2 + 0.22, hh, 0.16))
	add("StileR", V(sw / 2 - 0.22, 0, 0.1), V(sw / 2, hh, 0.16))
	for _, y in { 0, hh * 0.45 - 0.13, hh - 0.26 } do
		add("Rail", V(-sw / 2 + 0.22, y, 0.1), V(sw / 2 - 0.22, y + 0.26, 0.16))
	end
end

-- A window in the front gable (the attic's), on the gable's face: casing, sill, glass and a cross
-- of muntins; f at its bottom middle
local function gableWindow(parent, f, w, hh, trim)
	local m = WB.model(parent, "GableWindow")
	local parts = {}
	local T = { color = trim }
	local function add(name, a, b) table.insert(parts, Build.box(nil, name, f, a, b, T)) end
	add("CasingL", V(-w / 2 - 0.35, 0, 0), V(-w / 2, hh, 0.18))
	add("CasingR", V(w / 2, 0, 0), V(w / 2 + 0.35, hh, 0.18))
	add("Head", V(-w / 2 - 0.5, hh, 0), V(w / 2 + 0.5, hh + 0.4, 0.24))
	add("Sill", V(-w / 2 - 0.5, -0.25, 0), V(w / 2 + 0.5, 0, 0.3))
	add("MuntinV", V(-0.07, 0, 0.04), V(0.07, hh, 0.12))
	add("MuntinH", V(-w / 2, hh / 2 - 0.07, 0.04), V(w / 2, hh / 2 + 0.07, 0.12))
	Build.merge(m, "Trim", parts, false)
	Build.box(m, "Glass", f, V(-w / 2, 0, 0), V(w / 2, hh, 0.04), { color = rgb(44, 52, 60), finish = Build.Finish.Glass, reflectance = 0.25, shadow = false })
	return m
end

-- The colonial's round vent in the front gable (picture 31), f at its middle on the gable's face: a
-- trim ring round a dark opening, crossed by louvres
local function roundVent(parent, f, r, trim)
	local m = WB.model(parent, "RoundVent")
	local disc = f * CFrame.Angles(0, math.rad(90), 0) -- a cylinder's axis is its X: out of the wall
	Build.part(m, "Ring", V(0.3, 2 * r + 0.7, 2 * r + 0.7), disc * CFrame.new(-0.15, 0, 0), { color = trim, shape = Enum.PartType.Cylinder })
	Build.part(m, "Opening", V(0.32, 2 * r, 2 * r), disc * CFrame.new(-0.16, 0, 0), { color = rgb(70, 74, 80), shape = Enum.PartType.Cylinder })
	local slats = {}
	for k = -2, 2 do
		local y = k * r * 0.36
		local half = math.sqrt(r * r - (math.abs(y) + 0.1) ^ 2)
		table.insert(slats, Build.box(nil, "Louvre", f, V(-half, y - 0.1, 0.2), V(half, y + 0.1, 0.4), { color = trim }))
	end
	Build.merge(m, "Louvres", slats, false)
	return m
end

-- A planted window box under a window (the cottage's), f at the window's bottom middle, with the lighter
-- phlox and catmint (Julie, 2026-12-24)
local function windowBox(parent, f, w, seed)
	Build.box(parent, "WindowBox", f, V(-w / 2 - 0.2, -1.8, 0), V(w / 2 + 0.2, -0.85, 0.95), { color = rgb(90, 59, 42), finish = Build.Finish.Wood })
	local r = Random.new(seed)
	local count = math.max(2, math.floor(w / 1.7))
	for p = 0, count - 1 do
		local kind = ({ "ParkAlyssum", "ParkPhloxLow", "ParkCatmintLow", "ParkPhloxLow" })[(p + seed) % 4 + 1]
		local at = f * V(-w / 2 + 0.6 + p * (w - 1.2) / (count - 1), -0.85, 0.5)
		Scene.place(parent, kind, CFrame.new(at) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), if kind == "ParkAlyssum" then 1.3 else 0.85)
	end
end

-- The craftsman's porch column, its foot at `base`: a stone pier with a cap, a square shaft tapering
-- from 1.6 to 1.0 (a box with its four sides cut away on a slope), and a capital under the beam
local function craftsmanColumn(parent, base, height, trim)
	local m = WB.model(parent, "Column")
	local at = CFrame.new(base)
	Build.box(m, "Pier", at, V(-1.0, 0, -1.0), V(1.0, 3.0, 1.0), Look.base)
	Build.box(m, "PierCap", at, V(-1.15, 3.0, -1.15), V(1.15, 3.3, 1.15), Look.stone)
	local y0, y1 = 3.3, height - 0.5
	local H = y1 - y0
	local shaft = Build.box(m, "Shaft", at, V(-0.8, y0, -0.8), V(0.8, y1, 0.8), { color = trim })
	-- each cutter: a wedge, upside down, its upright face outside the shaft's face; its slope runs
	-- from the shaft's foot (0.8 out) to its head (0.5 out), and it reaches past both ends
	local holes = {}
	for _, out in { V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1), V(0, 0, -1) } do
		local Y = -Vector3.yAxis
		table.insert(holes, wedge(nil, "Cut", V(2.4, 1.4 * H, 0.42), CFrame.fromMatrix(base + V(0, y0 + H / 2, 0) + out * 0.65, Y:Cross(out), Y, out), { color = trim }))
	end
	Build.cut(shaft, holes)
	Build.box(m, "Capital", at, V(-0.75, y1, -0.75), V(0.75, height - 0.2, 0.75), { color = trim })
	Build.box(m, "Abacus", at, V(-0.85, height - 0.2, -0.85), V(0.85, height, 0.85), { color = trim })
	return m
end

-- (Level 15, 2026-12-29) A Willow Crescent home's railing: solid between its bars, or the route finder looks through
-- them and the gold trail leads straight at a railing instead of up the steps. Only its collision; it looks the same.
-- Studio only (CollisionFidelity can't change in a running game). In a plain build a railing is loose parts, left as is.
local function solidRailing(...)
	local rail = Pieces.railing(...)
	if rail:IsA("PartOperation") or rail:IsA("MeshPart") then
		rail.CollisionFidelity = Enum.CollisionFidelity.Box
	end
end

local function smallHome(parent, n)
	local home = shHome(n)
	local h = frameOf(home.o)
	local G, style = home.G, home.style
	local F0, F1, TOP, CEIL = G + SH.F0, G + SH.F1, G + SH.TOP, G + SH.CEIL
	local W, D, WL, SD = SH.W, SH.D, SH.WALL, SH.SIDING
	local r = SH.RISE
	local id = "WillowCrescent" .. n
	local colour = hex(SH.COLOURS[n])
	local sidingLook = { color = colour, finish = Build.Finish.Siding }
	local trim = Look.trim.color
	local T = { color = trim }
	local accent = hex(SH.DOORS[style][home.k])
	local roofColour = SH.ROOFS[style]
	local up = Vector3.yAxis
	Pieces.resetCache()

	local m = WB.model(parent, id, {
		HomeId = id, Plan = "SH1", Mirrored = home.mirrored, Address = n .. " Willow Crescent", Design = style,
	})
	m:AddTag("Home")

	-- the storeys' floor parts the interior measures from (the standard's section 2), +Z towards the
	-- front: x = lx - 16, or 16 - lx on a mirrored home, as the standard has it
	local floors = WB.model(m, "Floors")
	floors.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
	for s, y in { F0, F1 } do
		local p = Build.part(floors, "Floor" .. (s - 1), V(W, 0.1, D), CFrame.fromMatrix(h.P(W / 2, y - 0.05, D / 2), up:Cross(h.front), up), { transparency = 1, collide = false, shadow = false })
		p.CanQuery, p.CanTouch = false, false
		p:AddTag("HomeFloor")
		p:SetAttribute("Storey", s - 1)
	end
	-- the living room's floor, marked as Maplewood's homes mark theirs (src/kit/Colonial.luau), for the home
	-- jobs once their hold ends (Gameplay, 2026-12-24); it does nothing by itself
	local area = h.rect(m, "LivingArea", 12.8, 0.7, W - 0.7, D - 0.7, F0, F0 + 0.2, { transparency = 1, collide = false, shadow = false })
	area.CanQuery, area.CanTouch = false, false

	local shell = WB.model(m, "Shell")
	-- a stone foundation (a little proud), the oak floors on their slab round the stairwell, the
	-- top floor's ceiling
	h.rect(shell, "Foundation", -0.15, -0.15, W + 0.15, D + 0.15, G - 0.5, F0 - 0.1, Look.base)
	h.rect(shell, "Boards", WL, WL, W - WL, D - WL, F0 - SH.BOARD, F0, Look.oak)
	-- the upper floor round the stairwell: open over flight 2 and the half landing (lx 0.7-12.8 x lz
	-- 21.1-25.3) and over flight 1's upper half (lx 0.7-8.8 x lz 17.1-21.1)
	for _, q in { { WL, WL, W - WL, SH.FL1[1] }, { SH.LANDB, SH.FL1[1], W - WL, SH.FL1[2] }, { SH.STAIRFOOT, SH.FL1[2], W - WL, D - WL } } do
		h.rect(shell, "Slab", q[1], q[2], q[3], q[4], F1 - SH.SLAB, F1 - SH.BOARD, Look.ceiling)
		h.rect(shell, "Boards", q[1], q[2], q[3], q[4], F1 - SH.BOARD, F1, Look.oak)
	end
	h.rect(shell, "Ceiling", WL, WL, W - WL, D - WL, CEIL, CEIL + 0.1, Look.ceiling)

	-- the outside walls, storey by storey round the windows and doors: lap siding outside, a plaster
	-- lining inside
	local ops = { front = { {}, {} }, back = { {}, {} }, left = { {}, {} }, right = { {}, {} } }
	for _, w in SH.WINDOWS do
		local y = if w[6] == 1 then F0 else F1
		table.insert(ops[w[1]][w[6]], { w[2], w[3], y + w[4], y + w[4] + w[5] })
	end
	table.insert(ops.front[1], { SH.FRONT - SH.DOOR.w / 2, SH.FRONT + SH.DOOR.w / 2, F0, F0 + SH.DOOR.h })
	table.insert(ops.back[1], { SH.BACK - SH.BACKDOOR.w / 2, SH.BACK + SH.BACKDOOR.w / 2, F0, F0 + SH.BACKDOOR.h })
	for s = 1, 2 do
		local y0, y1 = if s == 1 then F0 - 0.1 else F1, if s == 1 then F1 else TOP
		local l0, l1 = if s == 1 then F0 else F1, if s == 1 then F1 - SH.SLAB else TOP
		wall(h, shell, "Siding", "x", 0, W, 0, SD, y0, y1, ops.front[s], sidingLook)
		wall(h, shell, "Siding", "x", 0, W, D - SD, D, y0, y1, ops.back[s], sidingLook)
		wall(h, shell, "Siding", "z", SD, D - SD, 0, SD, y0, y1, ops.left[s], sidingLook)
		wall(h, shell, "Siding", "z", SD, D - SD, W - SD, W, y0, y1, ops.right[s], sidingLook)
		wall(h, shell, "Lining", "x", WL, W - WL, SD, WL, l0, l1, ops.front[s], Look.plaster)
		wall(h, shell, "Lining", "x", WL, W - WL, D - WL, D - SD, l0, l1, ops.back[s], Look.plaster)
		wall(h, shell, "Lining", "z", SD, D - SD, SD, WL, l0, l1, ops.left[s], Look.plaster)
		wall(h, shell, "Lining", "z", SD, D - SD, W - WL, W - SD, l0, l1, ops.right[s], Look.plaster)
	end

	-- trim: corner boards, the band between the floors, the frieze under the side eaves, the bands
	-- and shelves under the gables
	local tm = WB.model(m, "Trim")
	for _, cx in { { -0.25, 0.85 }, { W - 0.85, W + 0.25 } } do
		for _, cz in { { -0.25, 0.85 }, { D - 0.85, D + 0.25 } } do
			h.rect(tm, "CornerBoard", cx[1], cz[1], cx[2], cz[2], F0 - 0.1, TOP, T)
		end
	end
	h.rect(tm, "Band", 0.85, -0.15, W - 0.85, 0, F1 - 0.6, F1 + 0.2, T)
	h.rect(tm, "Band", 0.85, D, W - 0.85, D + 0.15, F1 - 0.6, F1 + 0.2, T)
	h.rect(tm, "Band", -0.15, 0.85, 0, D - 0.85, F1 - 0.6, F1 + 0.2, T)
	h.rect(tm, "Band", W, 0.85, W + 0.15, D - 0.85, F1 - 0.6, F1 + 0.2, T)
	h.rect(tm, "Frieze", -0.2, 0.85, 0, D - 0.85, TOP - 1.1, TOP, T)
	h.rect(tm, "Frieze", W, 0.85, W + 0.2, D - 0.85, TOP - 1.1, TOP, T)
	for _, z in { { -0.35, 0 }, { D, D + 0.35 } } do
		h.rect(tm, "GableBand", 0.85, z[1], W - 0.85, z[2], TOP - 0.5, TOP + 0.55, T)
	end
	h.rect(tm, "GableShelf", -0.9, -0.6, W + 0.9, 0, TOP + 0.55, TOP + 0.8, T)
	h.rect(tm, "GableShelf", -0.9, D, W + 0.9, D + 0.6, TOP + 0.55, TOP + 0.8, T)

	-- the roof: a front gable (the ridge runs front to back), shingled, the gables sided; in the
	-- front gable a window (craftsman, cottage: board and batten) or a vent (colonial)
	local ridge = Pieces.gableRoof(m, CFrame.new(h.P(W / 2, TOP, D / 2)), {
		halfW = W / 2, length = D, pitch = 30, eave = 1.4, rake = 1.2, thick = 0.7,
		roof = roofColour, trim = trim, gable = colour, gableDepth = SD, downspoutTo = G,
	})
	local gableFront = h.face(W / 2, 0, h.front, TOP)
	if style == "colonial" then
		roundVent(m, gableFront * CFrame.new(0, ridge * 0.42, 0), 1.7, trim)
	else
		gableWindow(m, gableFront * CFrame.new(0, 2.4, 0), 4.4, 3.4, trim)
		if style == "cottage" then
			local battens = {}
			local tan30 = math.tan(math.rad(30))
			for x = -13.2, 13.2, 1.2 do
				local top = (W / 2 - math.abs(x)) * tan30 - 0.6
				if math.abs(x) > 3.2 and top > 1.4 then
					table.insert(battens, Build.box(nil, "Batten", gableFront, V(x - 0.12, 0.8, 0), V(x + 0.12, top, 0.1), T))
				end
			end
			Build.merge(m, "Battens", battens, false)
		end
	end
	Pieces.gableVent(m, h.face(W / 2, D, h.back, TOP + ridge * 0.42), 2.4, 3.0, trim)

	-- the windows (and the colonial's shutters, the cottage's window boxes), then the doors
	local faces = {
		front = function(a, y) return h.face(a, 0, h.front, y) end,
		back = function(a, y) return h.face(a, D, h.back, y) end,
		left = function(a, y) return h.face(0, a, -h.right, y) end,
		right = function(a, y) return h.face(W, a, h.right, y) end,
	}
	local shutters = {}
	for _, w in SH.WINDOWS do
		local width = w[3] - w[2]
		local f = faces[w[1]]((w[2] + w[3]) / 2, (if w[6] == 1 then F0 else F1) + w[4])
		shWindow(shell, f, width, w[5], w.lights or 1, w[7], w[8], w.frosted, trim)
		if w.front and style == "colonial" then
			for _, side in { -1, 1 } do
				shutterParts(shutters, f * CFrame.new(side * (width / 2 + 0.53 + 0.75), -0.02, 0), 1.5, w[5] + 0.05, { color = accent })
			end
		elseif w.front and style == "cottage" and w[6] == 1 then
			windowBox(shell, f, width, n * 11 + w[8])
		end
	end
	if #shutters > 0 then Build.merge(shell, "Shutters", shutters, false) end
	local fd = h.face(SH.FRONT, 0, h.front, F0)
	local front = shutDoor(shell, fd, SH.DOOR.w, SH.DOOR.h, WL, accent, "Door.Front")
	if front then front:AddTag("HomeDoor") end
	-- the back door glazed, its glass frosted, as the townhomes' (Julie's privacy rule)
	backDoor(shell, h.face(SH.BACK, D, h.back, F0), SH.BACKDOOR.w, SH.BACKDOOR.h, WL, accent)
	-- the number and the lantern, one each side of the door, clear of its casing (2.65 out) and of the
	-- kitchen window's (4.65 out). The colonial's kitchen shutter fills that side, so both go on the
	-- living room's: the lantern with the number under it
	local toLiving = if home.mirrored then -1 else 1 -- along fd's X (which runs against lx on a mirrored home)
	local beside = 3.76 -- the middle of the 2.2 between the casing and the living room's shutter
	if style == "colonial" then
		Home.number(shell, fd, toLiving * beside, 5.2, tostring(n), 0.02)
	else
		Home.number(shell, fd, 3.65, 6.4, tostring(n), 0.02)
	end
	local doorGlass = { color = rgb(40, 48, 56), finish = Build.Finish.Glass, reflectance = 0.3, shadow = false }
	if style == "colonial" then -- a transom between the door's head cap (8.77) and the porch ceiling (9.4), as picture 31
		local S = WB.model(shell, "Transom")
		Build.box(S, "Frame", fd, V(-2.65, 8.77, 0), V(2.65, 9.38, 0.22), T)
		Build.box(S, "Glass", fd, V(-2.1, 8.85, 0.22), V(2.1, 9.28, 0.26), doorGlass)
		for _, x in { -0.7, 0.7 } do
			Build.box(S, "Bar", fd, V(x - 0.06, 8.85, 0.26), V(x + 0.06, 9.28, 0.32), T)
		end
	elseif style == "craftsman" and front then -- three lights in the door's top
		for k = -1, 1 do
			Build.box(front, "Light", fd, V(k * 1.12 - 0.44, 5.9, -0.31), V(k * 1.12 + 0.44, 7.15, -0.16), doorGlass)
		end
	elseif front then -- the cottage: a round window, in a ring
		local disc = fd * CFrame.new(0, 6.0, 0) * CFrame.Angles(0, math.rad(90), 0)
		local glass = table.clone(doorGlass)
		glass.shape = Enum.PartType.Cylinder
		Build.part(front, "Porthole", V(0.12, 1.7, 1.7), disc * CFrame.new(0.22, 0, 0), glass)
		Build.part(front, "PortholeRing", V(0.08, 2.0, 2.0), disc * CFrame.new(0.25, 0, 0), { color = Look.brass.color, finish = Look.brass.finish, shape = Enum.PartType.Cylinder })
	end
	local lanternX = if style == "colonial" then toLiving * beside else -3.8
	Scene.place(shell, "Lantern", fd * CFrame.new(lanternX, 6.4, 0.5))

	-- the partitions (a slab's thickness short of the floor above, or up to the top floor's ceiling):
	-- downstairs the kitchen's back wall only, the living room open to the back wall; upstairs the
	-- bathroom's back and side walls and the landing's two walls to the bedroom, which wraps round it
	local inner = WB.model(m, "Partitions")
	local RD = SH.ROOMDOOR
	local low = F1 - SH.SLAB
	local KB, BB, BS, LS, FL1, FL2 = SH.KBACK, SH.BEDBACK, SH.BATHSIDE, SH.LANDSIDE, SH.FL1, SH.FL2
	local SF, HF, LB = SH.STAIRFOOT, SH.HALF, SH.LANDB
	h.rect(inner, "Partition", WL, KB[1], SF, KB[2], F0, low, Look.plaster)
	wall(h, inner, "Partition", "x", WL, BS[1], KB[1], KB[2], F1, CEIL, { { SH.BATHDOOR[1], SH.BATHDOOR[2], F1, F1 + RD.h } }, Look.plaster)
	h.rect(inner, "Partition", BS[1], WL, BS[2], BB[2], F1, CEIL, Look.plaster)
	wall(h, inner, "Partition", "x", BS[2], LS[2], BB[1], BB[2], F1, CEIL, { { SH.BEDDOOR[1], SH.BEDDOOR[2], F1, F1 + RD.h } }, Look.plaster)
	h.rect(inner, "Partition", LS[1], BB[2], LS[2], D - WL, F1, CEIL, Look.plaster)
	-- the doors open into their rooms: the bathroom's hinged on its side wall's side, the bedroom's
	-- at the foot wall's corner (Interior Design's door at the bed's foot), each leaf folding back
	-- against that wall
	local fb = h.face((SH.BATHDOOR[1] + SH.BATHDOOR[2]) / 2, KB[1], h.front, F1)
	roomDoor(inner, fb, RD.w, RD.h, KB[2] - KB[1], hingeTowards(fb, h.right))
	local fr = h.face((SH.BEDDOOR[1] + SH.BEDDOOR[2]) / 2, BB[1], h.front, F1)
	roomDoor(inner, fr, RD.w, RD.h, BB[2] - BB[1], hingeTowards(fr, -h.right))

	-- the stair, a U at the back-left off the back hall: flight 1 rises from the back hall (its foot
	-- at lx 12.8) towards the left wall, between the kitchen's back wall and the spine, filled below;
	-- the half landing across the left end; flight 2 back along the back wall to the landing upstairs,
	-- its underside plastered over an alcove open to the back hall and closed beyond it (a cupboard's
	-- side). The spine runs up to the ceiling; upstairs a glass guard on the landing over flight 1's foot
	local stair = WB.model(m, "Stair")
	local function across(lzA, kindA, lzB, kindB)
		local za, zb = h.Z(lzA), h.Z(lzB)
		if za < zb then return za, zb, { kindA, kindB } end
		return zb, za, { kindB, kindA }
	end
	local a0, a1, aSides = across(FL1[1], "wall", FL1[2], "wall")
	local _, A = Stairs.flight(stair, "Flight1", {
		axis = "X", dir = -h.sx, at = h.X(SF), from = a0, to = a1, y = F0,
		risers = SH.RISERS, rise = r, going = 1.0, sides = aSides, under = "closed",
	})
	Stairs.landing(stair, "Landing", math.min(h.X(WL), h.X(HF)), h.Z(FL1[1]), math.max(h.X(WL), h.X(HF)), h.Z(FL2[2]), A.top)
	local b0, b1, bSides = across(FL2[1], "wall", FL2[2], "wall")
	local _, B = Stairs.flight(stair, "Flight2", {
		axis = "X", dir = h.sx, at = h.X(HF), from = b0, to = b1, y = A.top,
		risers = SH.RISERS, rise = r, going = 1.0, sides = bSides, under = "open",
	})
	h.rect(stair, "Spine", HF, FL1[2], SF, FL2[1], F0, CEIL, Look.plaster)
	h.rect(stair, "CupboardSide", LB - 0.2, FL2[1], LB, FL2[2], F0, B.underside(h.X(LB - 0.1)) + 0.1, Look.plaster)
	local rail = Stairs.STD.rail
	local gx = h.X(LB + 0.1)
	local gz0, gz1 = h.Z(FL1[1]), h.Z(FL1[2])
	Build.part(stair, "Guard", V(0.08, rail - 0.2, math.abs(gz1 - gz0)), CFrame.new(gx, F1 + 0.1 + (rail - 0.2) / 2, (gz0 + gz1) / 2), Stairs.Look.glass)
	rod(stair, "Handrail", V(gx, F1 + rail, gz0), V(gx, F1 + rail, gz1), Stairs.STD.railSize, Stairs.Look.rail)
	for _, z in { gz0 + 0.15, gz1 - 0.15 } do
		Build.part(stair, "Newel", V(0.3, rail + 0.15, 0.3), CFrame.new(gx, F1 + (rail + 0.15) / 2, z), Stairs.Look.post)
	end

	-- the whole stairwell, from the back hall's floor to the ceiling upstairs, and the landing upstairs to
	-- its doors. The first reaches 4 into the hall past the stair's foot, so the camera is in before the
	-- climb starts (Gameplay's Play, 2026-12-25: the jump there fell from 10.3 to between 3.8 and 5.5)
	cameraZone(stair, h, WL, FL1[1], SF + 4, FL2[2], F0, CEIL)
	cameraZone(stair, h, SF, BB[2], LS[1], D - WL, F1, CEIL)

	-- the room lights (12ac): a flush fixture at each light point, off until the player inside
	-- switches it on
	local lights = WB.model(m, "Lights")
	local count = {}
	for _, q in SH.LIGHTS do
		count[q[1]] = (count[q[1]] or 0) + 1
		homeLight(lights, h, q[1], count[q[1]], q[2], q[3], if q[4] == 1 then low else CEIL, q[5])
	end

	-- the porch: a stone base and a painted deck, four columns (the design's), a beam, railings, a
	-- low shed roof with a pale ceiling and a light, and four steps down to the front walk
	local porch = WB.model(m, "Porch")
	local PD, CZ, CH = SH.PORCH, SH.COLZ, SH.COLH
	local foot = SH.FOOT[style]
	h.rect(porch, "PorchBase", 2, -PD, W - 2, 0, G - 0.3, F0 - 0.25, Look.base)
	h.rect(porch, "PorchDeck", 1.9, -PD - 0.12, W - 1.9, 0, F0 - 0.25, F0, { color = rgb(150, 156, 162), finish = Build.Finish.PaintedDeck })
	local first
	for i, cx in SH.COLUMNS do
		local base = h.P(cx, F0, CZ)
		if style == "cottage" then -- a slim post with a bracket each way along the beam
			h.rect(porch, "Post", cx - 0.3, CZ - 0.3, cx + 0.3, CZ + 0.3, F0, F0 + CH, T)
			for _, dir in { h.right, -h.right } do
				wedge(porch, "Bracket", V(0.25, 1.2, 1.0), CFrame.fromMatrix(base + V(0, CH - 0.6, 0) + dir * 0.8, up:Cross(dir), -up, -dir), T)
			end
		elseif i == 1 then
			first = if style == "craftsman" then craftsmanColumn(porch, base, CH, trim) else Pieces.column(porch, CFrame.new(base), CH, trim)
		else -- the first, copied
			local c = first:Clone()
			c.Parent = porch
			c:PivotTo(first:GetPivot() + (base - h.P(SH.COLUMNS[1], F0, CZ)))
		end
	end
	local beamTop = F0 + CH + 1.1
	h.rect(porch, "Beam", 1.0, CZ - 0.7, W - 1.0, CZ + 0.7, F0 + CH, beamTop, T)
	h.rect(porch, "Ceiling", 1.0, CZ + 0.7, W - 1.0, 0, beamTop - 0.1, beamTop, { color = rgb(214, 234, 236), finish = Build.Finish.Paint, collide = false })
	local railH = 3.0
	for _, run in { { SH.COLUMNS[1], SH.COLUMNS[2] }, { SH.COLUMNS[3], SH.COLUMNS[4] } } do
		solidRailing(porch, CFrame.fromMatrix(h.P(run[1] + foot, F0, CZ), h.right, up), run[2] - run[1] - 2 * foot, railH, trim)
	end
	for _, cx in { SH.COLUMNS[1], SH.COLUMNS[4] } do
		solidRailing(porch, CFrame.fromMatrix(h.P(cx, F0, -0.05), h.front, up), -0.05 - (CZ + foot), railH, trim)
	end
	-- the shed roof, from the wall down onto the beam's outer edge and past it
	local topY, t = F0 + 11.0, 0.6
	local ub, reach = -(CZ - 0.7), PD + 0.9 -- out from the wall to the beam's outer face; the eave
	local slope = 0
	for _ = 1, 4 do slope = math.atan((topY - beamTop - t / math.cos(slope)) / ub) end
	local tan = math.tan(slope)
	local pf = h.face(W / 2, 0, h.front, 0) -- +Z out from the wall
	local dd = V(0, -math.sin(slope), math.cos(slope)) -- down the roof
	local nn = V(0, math.cos(slope), math.sin(slope))
	local Lr = reach / math.cos(slope)
	local mid = V(0, topY, 0) + dd * (Lr / 2)
	local RW = W - 2
	Build.part(porch, "PorchRoof", V(RW, t, Lr), pf * CFrame.fromMatrix(mid - nn * (t / 2), V(1, 0, 0), nn), { color = roofColour, finish = Build.Finish.Shingles })
	for _, ex in { -RW / 2, RW / 2 } do
		Build.part(porch, "RakeTrim", V(0.32, 0.95, Lr + 0.12), pf * CFrame.fromMatrix(V(ex, mid.Y, mid.Z) - nn * 0.32, V(1, 0, 0), nn), T)
		-- the roof's end, closed down to the beam and the ceiling
		local rise = topY - t / math.cos(slope) - beamTop
		local endX = ex - math.sign(ex) * 0.125
		wedge(porch, "EndBoard", V(0.25, rise, ub), pf * CFrame.fromMatrix(V(endX, beamTop + rise / 2, ub / 2), V(-1, 0, 0), V(0, 1, 0), V(0, 0, -1)), T)
	end
	local frontTop = topY - reach * tan
	Build.box(porch, "Fascia", pf, V(-RW / 2, frontTop - 0.9, reach), V(RW / 2, frontTop + 0.05, reach + 0.3), T)
	Build.box(porch, "Flashing", pf, V(-RW / 2, topY - 0.1, 0), V(RW / 2, topY + 0.25, 0.35), T)
	if style == "cottage" then -- a little gable over the steps, on the fascia
		local gy, gz = frontTop + 0.05, reach + 0.5
		for _, side in { -1, 1 } do
			local toward = V(-side, 0, 0) -- its upright face towards the middle
			wedge(porch, "Pediment", V(0.4, 2.0, 3.4), pf * CFrame.fromMatrix(V(side * 1.7, gy + 1.0, gz), up:Cross(toward), up, toward), T)
			rod(porch, "PedimentRake", pf * V(side * 3.7, gy - 0.05, gz + 0.05), pf * V(0, gy + 2.2, gz + 0.05), 0.35, { color = roofColour, finish = Build.Finish.Shingles })
		end
	end
	local fixture = Build.part(porch, "CeilingLight", V(0.25, 1.1, 1.1), CFrame.new(h.P(SH.FRONT, beamTop - 0.1 - 0.125, -1.6)) * CFrame.Angles(0, 0, math.rad(90)), {
		color = rgb(255, 244, 220), finish = { material = Enum.Material.Neon }, shape = Enum.PartType.Cylinder, collide = false, shadow = false,
	})
	local glow = Instance.new("PointLight")
	glow.Color, glow.Brightness, glow.Range, glow.Shadows = rgb(255, 214, 160), 0.6, 14, false
	glow.Parent = fixture
	for k = 1, 3 do -- stacked slabs on goings of 1.0, the porch the fourth step
		h.rect(porch, "Step", SH.FRONT - 2.6, -(PD + 3 - (k - 1)), SH.FRONT + 2.6, -PD, G + (k - 1) * 0.5, G + k * 0.5, Look.stone)
	end

	-- the lot: lawn to the sidewalk, the front walk and the driveway, beds and trees; behind, a back
	-- step and a patio in a fenced garden, its gate from the drive
	local lot = WB.model(m, "Lot")
	local edges = {}
	for k = 0, 6 do
		local lx = -13 + 58 * k / 6
		edges[k] = toSidewalk(home, lx)
	end
	local fenceZ = D + home.garden -- the back fence
	for k = 1, 6 do -- in strips, each on under the sidewalk (which curves in front of some homes), and 1 past the back fence
		h.rect(lot, "Lawn", -13 + 58 * (k - 1) / 6, math.min(edges[k - 1], edges[k]), -13 + 58 * k / 6, fenceZ + 1, G - 0.1, G + 0.1, WB.Look.lawn)
	end
	-- the front lawn's marker for the mowing job (Gameplay, 2026-12-24): the lot's width, from the front
	-- wall to the sidewalk's farthest point, but never past the street to the park across it. What is
	-- solid on it (porch, beds, walks, trees, the street) gets no mowing mark, so it isn't cut out here
	local reach = 0
	for lx = -13, 45, 0.5 do
		reach = math.min(reach, toSidewalk(home, lx))
	end
	for lx = -13, 45, 0.5 do
		local lz = toSidewalk(home, lx)
		while lz > reach do
			lz -= 0.25
			local p = shWorld(home, lx, 0, lz)
			if distToLine(p.X, p.Z, SH.CRES) > SH.CRES_EDGE then
				reach = lz + 0.25
			end
		end
	end
	local front = h.rect(lot, "FrontLawn", -13, reach, 45, 0, G, G + 0.1, { transparency = 1, collide = false, shadow = false })
	front.CanQuery, front.CanTouch = false, false
	-- the front walk and the driveway run to the sidewalk's back edge, their last 6 rising to its top
	-- (0.8, World's: level across the driveway's kerb cut), so neither ends in a step
	local function rampUp(name, lx0, lx1, edge, top, look)
		local hgt = SH.WALKTOP - top
		local mid = h.P((lx0 + lx1) / 2, top + hgt / 2, edge + 3)
		local p = table.clone(look)
		p.class = "WedgePart"
		Build.part(lot, name, V(lx1 - lx0, hgt, 6), CFrame.fromMatrix(mid, up:Cross(h.front), up, h.front), p)
	end
	local concrete = { color = rgb(176, 172, 164), finish = Build.Finish.Concrete }
	local walkEdge, driveEdge = toSidewalk(home, SH.FRONT), toSidewalk(home, -7)
	h.rect(lot, "FrontWalk", SH.FRONT - 2, walkEdge, SH.FRONT + 2, -(PD + 3), G + 0.1, G + 0.2, WB.Look.pavers)
	rampUp("WalkRamp", SH.FRONT - 2, SH.FRONT + 2, walkEdge, G + 0.2, WB.Look.pavers)
	h.rect(lot, "Driveway", -12, driveEdge, -2, 16, G + 0.1, G + 0.22, concrete)
	rampUp("DrivewayRamp", -12, -2, driveEdge, G + 0.22, concrete)
	-- the sidewalk's edge curves and the ramps end square: under it, a sill fills the corner between
	for _, r in { { "WalkSill", SH.FRONT - 2, SH.FRONT + 2, walkEdge, WB.Look.pavers }, { "DrivewaySill", -12, -2, driveEdge, concrete } } do
		h.rect(lot, r[1], r[2], math.min(toSidewalk(home, r[2]), toSidewalk(home, r[3])) - 0.4, r[3], r[4], G, SH.WALKTOP - 0.05, r[5])
	end
	h.rect(lot, "GatePath", -5.6, 16, -2.4, D, G + 0.1, G + 0.2, WB.Look.pavers)
	for i, b in SH.BEDS do
		local x0, x1, z0, z1, e = b[1], b[2], -PD - SH.BED.deep, -PD, SH.BED.stone
		local bed = h.rect(lot, "GardenBed", x0, z0, x1, z1, G, G + SH.BED.soil, { color = rgb(120, 80, 54), finish = { material = Enum.Material.Ground } })
		bed:SetAttribute("StartsPlanted", "Gardening")
		bed:SetAttribute("Address", n .. " Willow Crescent")
		bed:SetAttribute("SitePart", i)
		-- (three stones, never merged: a merged piece's box covers the whole bed, and the garden job
		-- plants nothing where a solid's box stands)
		for _, r in { { x0 - e, z0 - e, x1 + e, z0 }, { x0 - e, z0, x0, z1 }, { x1, z0, x1 + e, z1 } } do
			h.rect(lot, "BedEdging", r[1], r[2], r[3], r[4], G, G + SH.BED.edge, { color = rgb(198, 164, 124), finish = { material = Enum.Material.Cobblestone } })
		end
		local a, c = h.X(x0 - e), h.X(x1 + e)
		WB.noGrass(lot, math.min(a, c), h.Z(z0 - e), math.max(a, c), h.Z(z1))
	end
	-- the back step: a deck at the floor's height under the back door (in the back wall's middle) with
	-- a railing, three steps down on its left onto the patio, towards the gate
	local bx0, bx1 = SH.BACK - 3.0, SH.BACK + 3.0
	h.rect(lot, "StepBase", bx0, D, bx1, D + 3, G, F0 - 0.2, Look.base)
	h.rect(lot, "StepDeck", bx0, D, bx1, D + 3, F0 - 0.2, F0, WB.Look.deck)
	for k = 1, 3 do
		h.rect(lot, "Step", bx0 - 3 + (k - 1), D, bx0, D + 3, G + (k - 1) * 0.5, G + k * 0.5, Look.stone)
	end
	solidRailing(lot, CFrame.fromMatrix(h.P(bx0 + 0.2, F0, D + 2.85), h.right, up), bx1 - bx0 - 0.4, railH, trim)
	solidRailing(lot, CFrame.fromMatrix(h.P(bx1 - 0.15, F0, D + 0.1), h.back, up), 2.6, railH, trim)
	h.rect(lot, "Patio", -5, D, bx0 - 3, D + 8, G + 0.1, G + 0.22, WB.Look.pavers)
	Scene.place(lot, "Lantern", h.face(SH.BACK + SH.BACKDOOR.w / 2 + 1.2, D, h.back, F0) * CFrame.new(0, 6.4, 0.5))
	-- the fence: cedar boards 5.6 high between posts round the back garden; the gate's way is open
	local fence = WB.model(lot, "Fence")
	local cedar = { color = rgb(150, 112, 78), finish = Build.Finish.Wood }
	local midZ = D + 5
	local posts = { { -6, D }, { -6, midZ }, { -6, fenceZ }, { 38, D }, { 38, midZ }, { 38, fenceZ }, { -2.2, D }, { -0.45, D }, { 32.45, D } }
	for k = 1, 5 do table.insert(posts, { -6 + 44 * k / 6, fenceZ }) end
	for _, p in posts do
		h.rect(fence, "Post", p[1] - 0.2, p[2] - 0.2, p[1] + 0.2, p[2] + 0.2, G, G + 6.0, cedar)
		h.rect(fence, "PostCap", p[1] - 0.28, p[2] - 0.28, p[1] + 0.28, p[2] + 0.28, G + 6.0, G + 6.15, cedar)
	end
	local bays = { { -6, D, -6, midZ }, { -6, midZ, -6, fenceZ }, { 38, D, 38, midZ }, { 38, midZ, 38, fenceZ }, { -2.2, D, -0.45, D }, { 32.45, D, 38, D } }
	for k = 1, 6 do table.insert(bays, { -6 + 44 * (k - 1) / 6, fenceZ, -6 + 44 * k / 6, fenceZ }) end
	for _, b in bays do
		if b[2] == b[4] then -- along lx
			h.rect(fence, "Boards", b[1] + 0.2, b[2] - 0.08, b[3] - 0.2, b[2] + 0.08, G + 0.15, G + 5.6, cedar)
			h.rect(fence, "Cap", b[1] + 0.2, b[2] - 0.14, b[3] - 0.2, b[2] + 0.14, G + 5.6, G + 5.8, cedar)
		else
			h.rect(fence, "Boards", b[1] - 0.08, b[2] + 0.2, b[1] + 0.08, b[4] - 0.2, G + 0.15, G + 5.6, cedar)
			h.rect(fence, "Cap", b[1] - 0.14, b[2] + 0.2, b[1] + 0.14, b[4] - 0.2, G + 5.6, G + 5.8, cedar)
		end
	end
	-- the back bed: four patches with a plant in the middle of each, two alyssum and two of the lighter
	-- catmint, the same at every house (Julie, 2026-12-24)
	local back, turnBy = WB.model(lot, "Bed"), Random.new(n * 23)
	for i, p in { { 19, 1.3 }, { 22.5, 1.5 }, { 26, 1.4 }, { 29.5, 1.3 } } do
		local at = h.P(p[1], G + 0.4, fenceZ - 2.4)
		WB.disc(back, "Mulch", V(at.X, 0, at.Z), p[2], G + 0.1, G + 0.4, WB.Look.mulch)
		local alyssum = i % 2 == 1
		Scene.place(back, if alyssum then "ParkAlyssum" else "ParkCatmintLow", CFrame.new(at) * CFrame.Angles(0, turnBy:NextNumber(0, 6.28), 0), if alyssum then 1.65 else 1.15)
	end
	local g0, g1 = h.X(17.2), h.X(31.3)
	WB.noGrass(back, math.min(g0, g1), h.Z(fenceZ - 4.4), math.max(g0, g1), h.Z(fenceZ - 0.4))
	for k, kind in home.d.trees do
		local s, front = SH.TREE_SPOTS[k], k <= 2
		local lx = if k == 4 and home.garden < 10 then 24.2 else s[1] -- (between the back bed's patches)
		local lz = if front then math.max(s[2], toSidewalk(home, s[1]) + 3.5) else D + math.min(s[2], home.garden - 1.5)
		WB.tree(lot, "Store" .. kind, h.X(lx), h.Z(lz), if front then SH.TREE_SCALE.front[kind] or 1.0 else SH.TREE_SCALE.back[kind] or 0.85, n * 37 + k, G + 0.1, home.d.asGiven and home.d.asGiven[k])
	end

	-- turn the home to face the crescent
	m:PivotTo(home.turn * m:GetPivot())
	return m
end

----------------------------------------------------------------------------------------------------
-- AP-1, the flats: Linden Court Apartments, block A (88 x 37, three storeys)
----------------------------------------------------------------------------------------------------
-- Refined 2026-12-19 (plan section 4, "The flats and the core"; pictures 31 and 32). Two flats a
-- floor round a middle core. On the ground floor the bike room takes the east flat's place, so the
-- block has five flats: A1 (ground, west, step-free, with a walled terrace), A2 and A3 (first floor,
-- west and east), A4 and A5 (second floor). The east flats are the west ones mirrored.
--   Block coordinates: lx from the block's west end (its left as seen from the courtyard), lz back
--   from the front wall's outer face (the front faces south, onto the courtyard).
--   A flat (plan x from its end wall, z back from the front): living, kitchen and dining across the
--   front, with a glazed door to the balcony; behind it the hall, open to the kitchen at its right
--   end; off the hall Bedroom 1 (13 x 20), a laundry closet (4.0 x 4.2), the bathroom (an L round
--   the closet) and Bedroom 2 (13 x 14.2). The front door is in the wall to the core. (12ac, approved by
--   Julie 2026-12-21: Bedroom 2's wall to the hall goes, and it is the living room's dining end.)
--   The core (lx 37-51): the lobby behind the glass entrance, open to the roof behind the tall
--   window; on each upper floor a landing with both flats' front doors and a glass guard over the
--   lobby; a U stair (20 steps of 0.58 a storey, flights 3.6 wide); no lift (stairs only, Julie
--   2026-12-19), a closed service space beside the stair.
local AP = {
	LETTER = "A", PLAN = "AP1",
	W = 88, D = 37, CORE = { 37, 51 },
	FW = 37, -- a flat's width from its end wall to the core, the wall between them (1.0) included
	MID = 44, -- the core's middle (lx)
	LAND = { 16, 23 }, -- the landings (lz); the flights start at its back
	STAIRWIN = { 44.6, 49.8 }, -- the stair's windows at the back (lx)
	BRICK = 0.5, INNER = 1.0,
	F = { 1.2, 12.8, 24.4 }, -- the storeys' floor tops (11.6 apart)
	ROOF = 36.0, PARAPET = 37.0, CORETOP = 37.6,
	BAND = { 11.6, 12.3 }, -- the stone band over the ground storey
	SLAB = 0.6, BOARD = 0.1,
	RISE = 11.6 / 20,
	-- the scale review (Julie, 2026-12-20): front doors about 4 x 7-8, room doors 3-3.5 clear, stairs
	-- 4-5 wide (each core flight is 4.4; it was 3.6)
	DOOR = { w = 4.2, h = 7.8 }, -- a flat's front door, in the wall to the core (3.96 between the jambs)
	ENTRY = { 16.6, 20.8 }, -- where it stands along that wall (plan z)
	ROOMDOOR = { w = 3.6, h = 7.6 }, -- 3.2 clear past the jambs and the open leaf (3.0 before)
	CLOSET = 3.2, -- the laundry closet's cased opening (no leaf: 2.96 clear), its casings the closet's width
	STAIR = { B = { 41.8, 46.2 }, SPINE = { 46.2, 46.6 }, A = { 46.6, 51 } }, -- the core's flights (plan x)
	BALCONY = { 8, 30, 6 }, -- plan x 8-30, 6 deep (the upper flats)
	TERRACE = { 2, 30, 6 }, -- A1's
	ORIGIN = { x0 = -388, z0 = -985, sx = 1, sz = -1 },
	GROUND = "#b48f62", UPPER = "#c9a77c", -- the bricks: darker on the ground storey
	FLATDOOR = "#2f3e52",
}
-- Each storey's openings in a flat's walls, plan terms: { along0, along1, sill, head (above the
-- floor), room, n }. The front's glazed door is the living room's second "window" (its blind).
AP.FRONT = {
	{ 2.0, 11.4, 2.6, 9.4, "Living", 1 },
	{ 12.8, 16.4, 0, 8.0, "Living", 2, door = true },
	{ 17.8, 30.0, 2.6, 9.4, "Living", 3 },
}
AP.END = { { 4, 12, 2.6, 9.4, "Living", 4 }, { 24, 32, 2.6, 8.6, "Bedroom1", 1 } }
AP.BACK = { { 16.5, 20.5, 4.0, 8.6, "Bathroom", 1, frosted = true }, { 25, 33, 2.6, 8.6, "Living", 5 } } -- (the dining end's)
-- The room lights' points (12ac, approved by Julie 2026-12-21): { room, plan x, plan z, range }, a
-- flush ceiling light each (homeLight): three in the living room and one over the dining end's table
-- (the four rooms, picture 31), one in the hall's middle
AP.LIGHTS = {
	{ "Living", 6.8, 8.3, 16 }, { "Living", 18.5, 8.3, 16 }, { "Living", 30.2, 8.3, 16 }, { "Living", 29.8, 28.9, 16 },
	{ "Hall", 19.2, 18.7, 14 }, { "Bedroom1", 7.5, 21, 14 }, { "Bedroom1", 7.5, 31, 14 },
	{ "Bathroom", 18.8, 31.2, 14 },
}
AP.BIKES = { 4, 33, 0.8, 9.4 } -- the bike room's glazed front, in the east flat's place
AP.FLATS = { -- id, storey, side (1 west, 2 east, mirrored)
	{ "A1", 1, 1 }, { "A2", 2, 1 }, { "A3", 2, 2 }, { "A4", 3, 1 }, { "A5", 3, 2 },
}

-- AP-2, block B (85 x 42; plans approved by Julie, 2026-12-23, picture 60: "remove the dining room ...
-- make the bedroom and bathroom bigger to take up that whole side"): the same block as A but for the
-- numbers here and the flats' partitions. It faces north, onto the residents' parking; lx still runs
-- from its west end, so B1 is west and the bike room east.
--   A flat: the living room and kitchen across the front (34 x 16.6), open to the way in from the front
--   door (20.6 x 5.8); the master bedroom at the back (20.4 x 17.2) with its dressing end behind the
--   living room (13 x 5.8); the bathroom and laundry beside it (13.2 x 17.2). No dining room and no
--   laundry closet: the table for four stands by the kitchen, the washer and dryer in the bathroom.
local APB = setmetatable({
	LETTER = "B", PLAN = "AP2",
	W = 85, D = 42, CORE = { 36, 49 },
	FW = 36, MID = 42.5, LAND = { 18, 25 }, STAIRWIN = { 41.3, 47.5 },
	ENTRY = { 18.6, 22.8 },
	STAIR = { B = { 39.8, 44.2 }, SPINE = { 44.2, 44.6 }, A = { 44.6, 49 } },
	BALCONY = { 7, 29, 6 }, TERRACE = { 2, 29, 6 },
	ORIGIN = { x0 = -300, z0 = -956, sx = 1, sz = 1 }, -- 4 further back than the greybox (Julie, 2026-12-23, picture 61)
	FRONT = {
		{ 2.0, 11.4, 2.6, 9.4, "Living", 1 },
		{ 12.8, 16.4, 0, 8.0, "Living", 2, door = true },
		{ 17.8, 29.0, 2.6, 9.4, "Living", 3 },
	},
	END = { { 4, 12, 2.6, 9.4, "Living", 4 }, { 28, 36, 2.6, 8.6, "Bedroom1", 1 } },
	BACK = { { 16.5, 20.5, 4.0, 8.6, "Bedroom1", 2 }, { 25, 33, 2.6, 8.6, "Bathroom", 1, frosted = true } },
	LIGHTS = {
		{ "Living", 6.8, 8.0, 16 }, { "Living", 16.5, 7.2, 16 }, { "Living", 24.0, 9.4, 16 }, { "Hall", 20.8, 20.3, 14 },
		{ "Bedroom1", 7.5, 22.6, 14 }, { "Bedroom1", 16.6, 33, 18 }, { "Bathroom", 28.2, 34.6, 18 },
	},
	BIKES = { 4, 32, 0.8, 9.4 },
	FLATS = { { "B1", 1, 1 }, { "B2", 2, 1 }, { "B3", 2, 2 }, { "B4", 3, 1 }, { "B5", 3, 2 } },
}, { __index = AP })
-- Runs f with AP standing for a block's numbers (everything below reads AP), then puts block A's back
local function onBlock(block, f)
	local was = AP
	AP = block
	local r = f()
	AP = was
	return r
end

local APLook = {
	concrete = { color = rgb(176, 172, 164), finish = Build.Finish.Concrete },
	charcoal = { color = rgb(74, 76, 80), finish = Build.Finish.Concrete }, -- the core's panels
	dark = { color = rgb(43, 43, 45), finish = Build.Finish.Metal }, -- the canopy, the sign
	steel = { color = rgb(184, 188, 192), finish = Build.Finish.Metal },
	bronze = { color = rgb(92, 78, 60), finish = Build.Finish.Metal }, -- the post boxes
	lamp = { color = rgb(255, 228, 186), finish = { material = Enum.Material.Neon }, collide = false, shadow = false },
}

local function apFrame(side) -- a flat's plan frame: the east flats mirrored
	local o = AP.ORIGIN
	return frameOf({ x0 = if side == 1 then o.x0 else o.x0 + o.sx * AP.W, z0 = o.z0, sx = if side == 1 then o.sx else -o.sx, sz = o.sz })
end
-- a distance along a face frame's X, towards the block's back whichever way the frame runs
local function apBack(hf, f, d) return if f.RightVector:Dot(hf.back) > 0 then d else -d end
local function apCeil(s) return (if s < 3 then AP.F[s + 1] else AP.ROOF) - AP.SLAB end
local function apOpenings(list, y)
	local ops = {}
	for _, o in list do table.insert(ops, { o[1], o[2], y + o[3], y + o[4] }) end
	return ops
end

-- A wall of plain parts round any openings, even two in one column (a window over a door): it is
-- sliced along its length at every opening's edge. Same terms as wall().
local function gridWall(h, m, name, along, s0, s1, t0, t1, y0, y1, holes, look)
	local cuts = { s0, s1 }
	for _, o in holes do
		table.insert(cuts, math.clamp(o[1], s0, s1))
		table.insert(cuts, math.clamp(o[2], s0, s1))
	end
	table.sort(cuts)
	local function r(a, b, ya, yb)
		if b - a < 0.01 or yb - ya < 0.01 then return end
		if along == "x" then h.rect(m, name, a, t0, b, t1, ya, yb, look) else h.rect(m, name, t0, a, t1, b, ya, yb, look) end
	end
	for i = 1, #cuts - 1 do
		local a, b = cuts[i], cuts[i + 1]
		if b - a > 0.01 then
			local spans = {}
			for _, o in holes do
				if o[1] < b - 0.005 and o[2] > a + 0.005 then table.insert(spans, { o[3], o[4] }) end
			end
			table.sort(spans, function(p, q) return p[1] < q[1] end)
			local y = y0
			for _, sp in spans do
				r(a, b, y, math.max(y, sp[1]))
				y = math.max(y, sp[2])
			end
			r(a, b, y, y1)
		end
	end
end

-- A warm light fitting: a small glowing part with a light that casts no shadow.
local function warmLight(parent, name, size, cf, range, brightness, shape)
	local p = Build.part(parent, name, size, cf, { color = APLook.lamp.color, finish = APLook.lamp.finish, collide = false, shadow = false, shape = shape })
	local l = Instance.new("PointLight")
	l.Color = rgb(255, 214, 160)
	l.Brightness = brightness or 0.7
	l.Range = range or 14
	l.Shadows = false
	l.Parent = p
	return p
end

-- The balcony's glazed door: black frames, two glazed leaves (kept shut), the stone lintel and
-- threshold, and the living room's blind inside (Blind.Living.Window2).
local function glazedDoor(parent, f, w, hh, room, n)
	local m = WB.model(parent, "Window." .. room .. "." .. n)
	local b, z0, z1 = 0.22, -0.45, -0.2
	local bars = {}
	local function bar(x0, y0, x1, y1)
		table.insert(bars, Build.box(nil, "Frame", f, V(x0, y0, z0), V(x1, y1, z1), Look.frame))
	end
	bar(-w / 2, 0, -w / 2 + b, hh)
	bar(w / 2 - b, 0, w / 2, hh)
	bar(-w / 2 + b, hh - b, w / 2 - b, hh)
	bar(-0.1, 0, 0.1, hh - b) -- the leaves' meeting stiles
	bar(-w / 2 + b, 0, -0.1, 0.7) -- their bottom rails
	bar(0.1, 0, w / 2 - b, 0.7)
	Build.merge(m, "Frame", bars, true)
	Build.box(m, "Glass", f, V(-w / 2 + b, 0.7, -0.36), V(w / 2 - b, hh - b, -0.32), Look.glass)
	Build.box(m, "Lintel", f, V(-w / 2 - 0.4, hh, 0), V(w / 2 + 0.4, hh + 0.8, 0.12), Look.stone)
	Build.box(m, "Threshold", f, V(-w / 2, -0.1, -1.0), V(w / 2, 0.02, 0.3), Look.stone)
	for _, x in { -0.4, 0.4 } do
		Build.box(m, "Handle", f, V(x - 0.06, 3.3, -0.2), V(x + 0.06, 4.4, -0.08), Look.brass)
	end
	rollerBlind(m, f, -w / 2 + 0.08, w / 2 - 0.08, 0.45, hh - 0.04, -0.8, room, n)
	return m
end

-- An upper flat's balcony: a concrete slab off the front wall and a glass guard on three sides in a
-- black channel with a black top rail (each merged into one piece).
local function balcony(parent, hf, y)
	local m = WB.model(parent, "Balcony")
	local x0, x1, d = AP.BALCONY[1], AP.BALCONY[2], AP.BALCONY[3]
	local top = y - 0.1 + 3.4
	hf.rect(m, "Slab", x0, -d, x1, 0, y - 0.7, y - 0.1, APLook.concrete)
	local glass, metal = {}, {}
	local function g(a0, b0, a1, b1) table.insert(glass, hf.rect(nil, "Glass", a0, b0, a1, b1, y + 0.1, top - 0.16, Stairs.Look.glass)) end
	local function k(a0, b0, a1, b1, ya, yb) table.insert(metal, hf.rect(nil, "Rail", a0, b0, a1, b1, ya, yb, Look.iron)) end
	g(x0 + 0.1, -d + 0.12, x1 - 0.1, -d + 0.2)
	g(x0 + 0.12, -d + 0.2, x0 + 0.2, -0.05)
	g(x1 - 0.2, -d + 0.2, x1 - 0.12, -0.05)
	k(x0, -d, x1, -d + 0.32, y - 0.1, y + 0.1) -- the channel
	k(x0, -d + 0.32, x0 + 0.32, 0, y - 0.1, y + 0.1)
	k(x1 - 0.32, -d + 0.32, x1, 0, y - 0.1, y + 0.1)
	k(x0, -d, x1, -d + 0.32, top - 0.16, top) -- the top rail
	k(x0, -d + 0.32, x0 + 0.32, 0, top - 0.16, top)
	k(x1 - 0.32, -d + 0.32, x1, 0, top - 0.16, top)
	Build.merge(m, "Guard", glass, true)
	Build.merge(m, "Rails", metal, true)
	return m
end

-- A bike rack: a hoop along plan z (the bikes stand along it), standing on the floor at y.
local function bikeRack(parent, h, x, z, y)
	local parts = {}
	for _, dz in { -1.1, 1.1 } do
		table.insert(parts, h.rect(nil, "Leg", x - 0.13, z + dz - 0.13, x + 0.13, z + dz + 0.13, y, y + 2.7, APLook.steel))
	end
	table.insert(parts, h.rect(nil, "Top", x - 0.13, z - 1.24, x + 0.13, z + 1.24, y + 2.7, y + 2.96, APLook.steel))
	return Build.merge(parent, "BikeRack", parts, true)
end

-- One flat: its floor part, lining, floor, windows and blinds, front door, partitions and room
-- doors, and its balcony (A1: the terrace). The brick outside is the block's (apExterior).
local function apFlat(parent, id, s, side)
	local hf = apFrame(side)
	blindCloth = BLINDS[(s * 2 + side) % #BLINDS + 1]
	local F, y, cy = AP.F, AP.F[s], apCeil(s)
	local IN, BR, CW = AP.INNER, AP.BRICK, AP.FW - 1 -- (CW: the inside face of the wall to the core)
	local m = WB.model(parent, "LindenApartments" .. id, {
		HomeId = "LindenApartments" .. id, Plan = AP.PLAN, Mirrored = side == 2, Address = "Flat " .. id .. ", Linden Court Apartments",
	})
	m:AddTag("Home")

	local floors = WB.model(m, "Floors")
	floors.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
	local up = Vector3.yAxis
	local fp = Build.part(floors, "Floor0", V(AP.FW, 0.1, AP.D), CFrame.fromMatrix(hf.P(AP.FW / 2, y - 0.05, AP.D / 2), up:Cross(hf.front), up), { transparency = 1, collide = false, shadow = false })
	fp.CanQuery, fp.CanTouch = false, false
	fp:AddTag("HomeFloor")
	fp:SetAttribute("Storey", 0)

	local shell = WB.model(m, "Shell")
	-- the floor (the ground floor's oak on the foundation; above, a slab whose underside is the
	-- ceiling below), and the lining inside the brick round the openings
	if s > 1 then hf.rect(shell, "Slab", BR, BR, CW, AP.D - BR, y - AP.SLAB, y - AP.BOARD, Look.ceiling) end
	hf.rect(shell, "Boards", BR, BR, CW, AP.D - BR, y - AP.BOARD, y, Look.oak)
	wall(hf, shell, "Lining", "x", BR, CW, BR, IN, y, cy, apOpenings(AP.FRONT, y), Look.plaster)
	wall(hf, shell, "Lining", "x", BR, CW, AP.D - IN, AP.D - BR, y, cy, apOpenings(AP.BACK, y), Look.plaster)
	wall(hf, shell, "Lining", "z", IN, AP.D - IN, BR, IN, y, cy, apOpenings(AP.END, y), Look.plaster)
	-- the wall to the core (plaster both sides) with the front door; it runs through the floor's slab
	wall(hf, shell, "CoreWall", "z", BR, AP.D - BR, AP.FW - 1, AP.FW, if s == 1 then y - AP.BOARD else y - AP.SLAB, cy, { { AP.ENTRY[1], AP.ENTRY[2], y, y + AP.DOOR.h } }, Look.plaster)

	for _, o in AP.FRONT do
		local f = hf.face((o[1] + o[2]) / 2, 0, hf.front, y + o[3])
		if o.door then glazedDoor(shell, f, o[2] - o[1], o[4] - o[3], o[5], o[6])
		else window(shell, f, o[2] - o[1], o[4] - o[3], o[5], o[6], o.frosted) end
	end
	for _, o in AP.END do
		window(shell, hf.face(0, (o[1] + o[2]) / 2, -hf.right, y + o[3]), o[2] - o[1], o[4] - o[3], o[5], o[6], o.frosted)
	end
	for _, o in AP.BACK do
		window(shell, hf.face((o[1] + o[2]) / 2, AP.D, hf.back, y + o[3]), o[2] - o[1], o[4] - o[3], o[5], o[6], o.frosted)
	end
	local fd = hf.face(AP.FW, (AP.ENTRY[1] + AP.ENTRY[2]) / 2, hf.right, y)
	local door = shutDoor(shell, fd, AP.DOOR.w, AP.DOOR.h, 1.0, hex(AP.FLATDOOR), "Door.Front")
	if door then door:AddTag("HomeDoor") end
	Home.number(shell, fd, apBack(hf, fd, 3.7), 5.6, id, 0.02)

	-- the partitions (plaster, floor to ceiling) and the room doors, standing open. The hall is 5.4
	-- deep. Behind it: the laundry closet (4.0 x 4.2), the bathroom (its way in 4.4 wide: 3.8 before, too
	-- narrow for a 3.6 door with its casings) and the living room's dining end (12.4 x 14.6: Bedroom 2
	-- until the four rooms, 12ac, its wall to the hall taken out).
	local P = WB.model(m, "Partitions")
	local RD = AP.ROOMDOOR
	local function dop(a, w) return { a, a + (w or RD.w), y, y + RD.h } end
	if AP.PLAN == "AP1" then
		wall(hf, P, "Partition", "x", IN, 24, 15.6, 16.0, y, cy, nil, Look.plaster) -- living / Bedroom 1 and the hall
		wall(hf, P, "Partition", "z", 16.0, AP.D - IN, 14.0, 14.4, y, cy, { dop(16.9) }, Look.plaster) -- Bedroom 1
		wall(hf, P, "Partition", "x", 14.4, 23.6, 21.4, 21.8, y, cy, { dop(14.8, AP.CLOSET), dop(19.2) }, Look.plaster) -- the hall's back
		wall(hf, P, "Partition", "z", 21.8, 26.4, 18.4, 18.8, y, cy, nil, Look.plaster) -- the laundry closet's side
		wall(hf, P, "Partition", "x", 14.4, 18.4, 26.0, 26.4, y, cy, nil, Look.plaster) -- and its back
		wall(hf, P, "Partition", "z", 21.8, AP.D - IN, 23.2, 23.6, y, cy, nil, Look.plaster) -- bathroom / the dining end
		local f1 = hf.face(14.0, 16.9 + RD.w / 2, -hf.right, y)
		roomDoor(P, f1, RD.w, RD.h, 0.4, hingeTowards(f1, hf.front)) -- Bedroom 1
		roomDoor(P, hf.face(14.8 + AP.CLOSET / 2, 21.8, hf.back, y), AP.CLOSET, RD.h, 0.4, nil) -- the laundry closet: a cased opening
		local f2 = hf.face(19.2 + RD.w / 2, 21.8, hf.back, y)
		roomDoor(P, f2, RD.w, RD.h, 0.4, hingeTowards(f2, hf.right)) -- the bathroom
	else -- AP-2: the bedroom wraps round the way in's end, the bathroom beside it, one wall to both
		wall(hf, P, "Partition", "x", IN, 14.4, 17.6, 18.0, y, cy, nil, Look.plaster) -- living / the dressing end
		wall(hf, P, "Partition", "z", 18.0, 23.8, 14.0, 14.4, y, cy, { dop(18.9) }, Look.plaster) -- Bedroom 1's door
		wall(hf, P, "Partition", "x", 14.4, CW, 23.4, 23.8, y, cy, { dop(25.0) }, Look.plaster) -- the way in's back, the bathroom's door
		wall(hf, P, "Partition", "z", 23.8, AP.D - IN, 21.4, 21.8, y, cy, nil, Look.plaster) -- bedroom / bathroom
		local f1 = hf.face(14.0, 18.9 + RD.w / 2, -hf.right, y)
		roomDoor(P, f1, RD.w, RD.h, 0.4, hingeTowards(f1, hf.front))
		local f2 = hf.face(25.0 + RD.w / 2, 23.8, hf.back, y)
		roomDoor(P, f2, RD.w, RD.h, 0.4, hingeTowards(f2, hf.right))
	end

	-- the room lights (12ac): a fixture at each light point, its light off until the player inside
	-- switches it on
	local lights = WB.model(m, "Lights")
	local count = {}
	for _, q in AP.LIGHTS do
		count[q[1]] = (count[q[1]] or 0) + 1
		homeLight(lights, hf, q[1], count[q[1]], q[2], q[3], cy, q[4])
	end

	if s > 1 then
		balcony(m, hf, y)
	else
		-- A1's terrace: level with the floor, on a brick base with a low brick wall and stone coping
		local t = WB.model(m, "Terrace")
		local x0, x1, d = AP.TERRACE[1], AP.TERRACE[2], AP.TERRACE[3]
		local B = brick(AP.GROUND)
		hf.rect(t, "TerraceWall", x0, -d, x1, -d + 0.4, 0, y + 1.2, B)
		hf.rect(t, "TerraceWall", x0, -d + 0.4, x0 + 0.4, 0, 0, y + 1.2, B)
		hf.rect(t, "TerraceWall", x1 - 0.4, -d + 0.4, x1, 0, 0, y + 1.2, B)
		hf.rect(t, "Fill", x0 + 0.4, -d + 0.4, x1 - 0.4, 0, 0, y - AP.BOARD, B)
		hf.rect(t, "Paving", x0 + 0.4, -d + 0.4, x1 - 0.4, 0, y - AP.BOARD, y, WB.Look.pavers)
		hf.rect(t, "Coping", x0 - 0.05, -d - 0.05, x1 + 0.05, -d + 0.45, y + 1.2, y + 1.4, Look.stone)
		hf.rect(t, "Coping", x0 - 0.05, -d + 0.45, x0 + 0.45, 0, y + 1.2, y + 1.4, Look.stone)
		hf.rect(t, "Coping", x1 - 0.45, -d + 0.45, x1 + 0.05, 0, y + 1.2, y + 1.4, Look.stone)
		for _, x in { x0 + 1.6, x1 - 1.6 } do
			Scene.place(t, "Boxwood", CFrame.new(hf.P(x, y, -d + 1.6)) * CFrame.Angles(0, x, 0), 1.1)
		end
	end
	return m
end

-- The block's outside: the foundation, the brick of each flat's place storey by storey round its
-- openings (the bike room's glazed front on the ground floor's east side), the stone band and
-- coping, and the roof. The core's panels are apCore's.
local function apExterior(parent, hb)
	local ext = WB.model(parent, "Exterior")
	local F, W, D, BR, FW = AP.F, AP.W, AP.D, AP.BRICK, AP.FW
	hb.rect(ext, "Foundation", 0, 0, W, D, 0, F[1] - AP.BOARD, Look.base)
	for side = 1, 2 do
		local hf = apFrame(side)
		for s = 1, 3 do
			local y0 = if s == 1 then F[1] - AP.BOARD elseif s == 2 then AP.BAND[2] else F[3]
			local y1 = if s == 1 then AP.BAND[1] elseif s == 2 then F[3] else AP.PARAPET
			local B = brick(if s == 1 then AP.GROUND else AP.UPPER)
			local front = if s == 1 and side == 2 then { { AP.BIKES[1], AP.BIKES[2], F[1] + AP.BIKES[3], F[1] + AP.BIKES[4] } } else apOpenings(AP.FRONT, F[s])
			wall(hf, ext, "Brick", "x", 0, FW, 0, BR, y0, y1, front, B)
			wall(hf, ext, "Brick", "x", 0, FW, D - BR, D, y0, y1, apOpenings(AP.BACK, F[s]), B)
			wall(hf, ext, "Brick", "z", BR, D - BR, 0, BR, y0, y1, apOpenings(AP.END, F[s]), B)
		end
		-- the band (through the brick, a little proud), and at the top a subtle stone cornice (Julie,
		-- 2026-12-20: "a subtle roof cap or cornice"): a fascia band 0.2 proud and a cap 0.45 proud,
		-- round the front, back and end; the coping over it
		local p = 0.15
		hf.rect(ext, "Band", -p, -p, FW, BR, AP.BAND[1], AP.BAND[2], Look.stone)
		hf.rect(ext, "Band", -p, D - BR, FW, D + p, AP.BAND[1], AP.BAND[2], Look.stone)
		hf.rect(ext, "Band", -p, BR, BR, D - BR, AP.BAND[1], AP.BAND[2], Look.stone)
		local P = AP.PARAPET
		for _, t in { { "CorniceBand", 0.2, P - 1.35, P - 0.55 }, { "Cornice", 0.45, P - 0.55, P } } do
			local c = t[2]
			hf.rect(ext, t[1], -c, -c, FW, 0, t[3], t[4], Look.stone)
			hf.rect(ext, t[1], -c, D, FW, D + c, t[3], t[4], Look.stone)
			hf.rect(ext, t[1], -c, 0, 0, D, t[3], t[4], Look.stone)
		end
		local q = 0.55
		hf.rect(ext, "Coping", -q, -q, FW, BR + p, P, P + 0.35, Look.stone)
		hf.rect(ext, "Coping", -q, D - BR - p, FW, D + q, P, P + 0.35, Look.stone)
		hf.rect(ext, "Coping", -q, BR + p, BR + p, D - BR - p, P, P + 0.35, Look.stone)
	end
	hb.rect(ext, "RoofSlab", BR, BR, W - BR, D - BR, AP.ROOF - AP.SLAB, AP.ROOF, Look.ceiling)
	hb.rect(ext, "Roof", BR, BR, W - BR, D - BR, AP.ROOF, AP.ROOF + 0.1, Look.roof)
	return ext
end

-- The bike room, in the east flat's place on the ground floor: concrete floor, plaster lining, the
-- glazed front, racks along the back wall with a few bikes, a light, and its door from the lobby.
local function apBikeRoom(parent)
	local hf = apFrame(2)
	local y, cy, BR, IN = AP.F[1], apCeil(1), AP.BRICK, AP.INNER
	local m = WB.model(parent, "BikeRoom")
	hf.rect(m, "Floor", BR, BR, AP.FW - 1, AP.D - BR, y - AP.BOARD, y, APLook.concrete)
	local g = AP.BIKES
	wall(hf, m, "Lining", "x", BR, AP.FW - 1, BR, IN, y, cy, { { g[1], g[2], y + g[3], y + g[4] } }, Look.plaster)
	wall(hf, m, "Lining", "x", BR, AP.FW - 1, AP.D - IN, AP.D - BR, y, cy, apOpenings(AP.BACK, y), Look.plaster)
	wall(hf, m, "Lining", "z", IN, AP.D - IN, BR, IN, y, cy, apOpenings(AP.END, y), Look.plaster)
	wall(hf, m, "CoreWall", "z", BR, AP.D - BR, AP.FW - 1, AP.FW, y - AP.BOARD, cy, { { AP.ENTRY[1], AP.ENTRY[2], y, y + AP.DOOR.h } }, Look.plaster)
	for _, o in AP.END do
		window(m, hf.face(0, (o[1] + o[2]) / 2, -hf.right, y + o[3]), o[2] - o[1], o[4] - o[3], nil, nil, o.frosted)
	end
	for _, o in AP.BACK do
		window(m, hf.face((o[1] + o[2]) / 2, AP.D, hf.back, y + o[3]), o[2] - o[1], o[4] - o[3], nil, nil, "milky")
	end
	-- one sheet of the same glass inside the back wall's brick, seen only in the two windows: the game skips
	-- what's behind one big solid piece, but not behind a wall made of small ones round its windows
	hf.rect(m, "BackGlass", BR + 0.1, AP.D - 0.39, AP.FW - 1.5, AP.D - 0.31, y + 0.2, y + 10.3, Look.milky)
	-- the glazed front: black frames in five bays, one pane, a stone sill
	local w, hh = g[2] - g[1], g[4] - g[3]
	local f = hf.face((g[1] + g[2]) / 2, 0, hf.front, y + g[3])
	local bars = {}
	local function bar(x0, y0, x1, y1) table.insert(bars, Build.box(nil, "Frame", f, V(x0, y0, -0.6), V(x1, y1, -0.3), Look.frame)) end
	bar(-w / 2, 0, -w / 2 + 0.25, hh)
	bar(w / 2 - 0.25, 0, w / 2, hh)
	bar(-w / 2 + 0.25, 0, w / 2 - 0.25, 0.25)
	bar(-w / 2 + 0.25, hh - 0.25, w / 2 - 0.25, hh)
	for k = 1, 4 do
		local x = -w / 2 + k * w / 5
		bar(x - 0.1, 0.25, x + 0.1, hh - 0.25)
	end
	Build.merge(m, "Glazing", bars, true)
	Build.box(m, "Glass", f, V(-w / 2 + 0.25, 0.25, -0.47), V(w / 2 - 0.25, hh - 0.25, -0.43), Look.glass)
	Build.box(m, "Sill", f, V(-w / 2 - 0.2, -0.3, -0.6), V(w / 2 + 0.2, 0.02, 0.3), Look.stone)
	Build.box(m, "Lintel", f, V(-w / 2 - 0.4, hh, 0), V(w / 2 + 0.4, hh + 0.8, 0.12), Look.stone)
	-- racks along the back wall, and four bikes
	local racks = WB.model(m, "Racks")
	for k = 0, 5 do
		local x = 6 + k * 4.6
		bikeRack(racks, hf, x, AP.D - 3.4, y)
		if k % 2 == 0 or k == 5 then
			local kind = if k % 4 == 0 then "Bicycle" else "BikeSport"
			Scene.place(racks, kind, CFrame.lookAt(hf.P(x + 0.7, y, AP.D - 3.4), hf.P(x + 0.7, y, AP.D - 10)))
		end
	end
	local fd = hf.face(AP.FW, (AP.ENTRY[1] + AP.ENTRY[2]) / 2, hf.right, y)
	shutDoor(m, fd, AP.DOOR.w, AP.DOOR.h, 1.0, hex(AP.FLATDOOR), "Door.BikeRoom")
	Home.number(m, fd, apBack(hf, fd, 3.4), 5.6, "Bikes", 0.02)
	warmLight(m, "CeilingLight", V(0.2, 2.2, 2.2), CFrame.new(hf.P((AP.FW - 1) / 2, cy - 0.1, AP.D / 2)) * CFrame.Angles(0, 0, math.pi / 2), 20, 0.8, Enum.PartType.Cylinder)
	return m
end

-- The core: the charcoal panels front and back (the entrance, the tall window, the stair's
-- windows), the lobby, the landings and their guards, the stair, the service space, the canopy and its sign.
local function apCore(parent, hb)
	local core = WB.model(parent, "Core")
	local F, D = AP.F, AP.D
	local c0, c1 = AP.CORE[1], AP.CORE[2]
	local ST = AP.STAIR -- 4.4-wide flights; the service space beside them gave up 1.6 (now 4.4 wide)
	local y0 = F[1] - AP.BOARD
	local MID, L0, L1, SW = AP.MID, AP.LAND[1], AP.LAND[2], AP.STAIRWIN
	local TOP = L1 + 9 -- the flights' far end, where the half landing starts
	local ENT = { MID - 5, MID + 5, y0, 10.2 }
	local TALL = { MID - 4, MID + 4, 14.6, 33.8 }
	local STAIRWIN = { { SW[1], SW[2], F[1] + 5.8 + 2.6, F[1] + 5.8 + 8.0 }, { SW[1], SW[2], F[2] + 5.8 + 2.6, F[2] + 5.8 + 8.0 } }
	gridWall(hb, core, "Panels", "x", c0, c1, 0, 1.0, y0, AP.CORETOP, { ENT, TALL }, APLook.charcoal)
	gridWall(hb, core, "Panels", "x", c0, c1, D - 0.5, D, y0, AP.CORETOP, STAIRWIN, APLook.charcoal)
	gridWall(hb, core, "Lining", "x", c0, c1, D - 1.0, D - 0.5, y0, AP.ROOF - AP.SLAB, STAIRWIN, Look.plaster)
	-- the panels' joints: one over the canopy, one at the top floor either side of the tall window
	for _, r in { { c0, c1, AP.BAND[1] + 0.3 }, { c0, TALL[1], F[3] - 0.3 }, { TALL[2], c1, F[3] - 0.3 } } do
		hb.rect(core, "Reveal", r[1], -0.04, r[2], 0, r[3] - 0.06, r[3] + 0.06, APLook.dark)
	end
	hb.rect(core, "Cap", c0 - 0.1, -0.1, c1 + 0.1, 1.1, AP.CORETOP, AP.CORETOP + 0.15, APLook.dark)
	hb.rect(core, "Cap", c0 - 0.1, D - 0.6, c1 + 0.1, D + 0.1, AP.CORETOP, AP.CORETOP + 0.15, APLook.dark)

	-- the entrance: glass doors between sidelights under a transom, kept shut
	local fe = hb.face((ENT[1] + ENT[2]) / 2, 0, hb.front, F[1])
	local ew, eh = ENT[2] - ENT[1], ENT[4] - F[1]
	local bars = {}
	local function bar(f, x0, ya, x1, yb) table.insert(bars, Build.box(nil, "Frame", f, V(x0, ya, -0.62), V(x1, yb, -0.38), Look.frame)) end
	bar(fe, -ew / 2, 0, -ew / 2 + 0.25, eh)
	bar(fe, ew / 2 - 0.25, 0, ew / 2, eh)
	bar(fe, -ew / 2 + 0.25, eh - 0.25, ew / 2 - 0.25, eh)
	bar(fe, -ew / 2 + 0.25, 7.7, ew / 2 - 0.25, 7.95) -- the transom
	for _, x in { -2.9, 2.9 } do bar(fe, x - 0.12, 0, x + 0.12, 7.7) end
	bar(fe, -0.1, 0, 0.1, 7.7) -- the doors' meeting stiles
	bar(fe, -2.78, 0, -0.1, 0.5) -- their kick rails
	bar(fe, 0.1, 0, 2.78, 0.5)
	Build.merge(core, "EntranceFrame", bars, true)
	Build.box(core, "EntranceGlass", fe, V(-ew / 2 + 0.25, 0, -0.52), V(ew / 2 - 0.25, eh - 0.25, -0.48), Look.glass)
	for _, x in { -0.5, 0.5 } do
		Build.box(core, "PullHandle", fe, V(x - 0.07, 2.6, -0.38), V(x + 0.07, 5.6, -0.24), APLook.steel)
	end
	Build.box(core, "Threshold", fe, V(-ew / 2, -0.1, -1.0), V(ew / 2, 0.02, 0.2), Look.stone)
	Build.box(core, "Intercom", fe, V(ew / 2 + 0.4, 3.6, 0), V(ew / 2 + 1.0, 5.2, 0.08), APLook.steel)

	-- the tall window over the canopy, lighting the lobby
	local ft = hb.face((TALL[1] + TALL[2]) / 2, 0, hb.front, TALL[3])
	local tw, th = TALL[2] - TALL[1], TALL[4] - TALL[3]
	bars = {}
	bar(ft, -tw / 2, 0, -tw / 2 + 0.25, th)
	bar(ft, tw / 2 - 0.25, 0, tw / 2, th)
	bar(ft, -tw / 2 + 0.25, 0, tw / 2 - 0.25, 0.25)
	bar(ft, -tw / 2 + 0.25, th - 0.25, tw / 2 - 0.25, th)
	for k = 1, 4 do bar(ft, -tw / 2 + 0.25, k * 4.2 - 0.1, tw / 2 - 0.25, k * 4.2 + 0.1) end
	Build.merge(core, "TallWindowFrame", bars, true)
	Build.box(core, "TallWindowGlass", ft, V(-tw / 2 + 0.25, 0.25, -0.52), V(tw / 2 - 0.25, th - 0.25, -0.48), Look.glass)
	-- the stair's windows at the back, over each half landing
	for _, o in STAIRWIN do
		local fw = hb.face((o[1] + o[2]) / 2, D, hb.back, o[3])
		local ww, wh = o[2] - o[1], o[4] - o[3]
		bars = {}
		bar(fw, -ww / 2, 0, -ww / 2 + 0.22, wh)
		bar(fw, ww / 2 - 0.22, 0, ww / 2, wh)
		bar(fw, -ww / 2 + 0.22, 0, ww / 2 - 0.22, 0.22)
		bar(fw, -ww / 2 + 0.22, wh - 0.22, ww / 2 - 0.22, wh)
		bar(fw, -0.09, 0.22, 0.09, wh - 0.22)
		Build.merge(core, "StairWindowFrame", bars, true)
		Build.box(core, "StairWindowGlass", fw, V(-ww / 2 + 0.22, 0.22, -0.52), V(ww / 2 - 0.22, wh - 0.22, -0.48), Look.glass)
	end

	-- the canopy over the entrance on two tie rods, the name on it, and two warm lights under it
	hb.rect(core, "Canopy", c0 - 1, -5, c1 + 1, 0, 10.8, 11.8, APLook.dark)
	for _, x in { c0 + 0.5, c1 - 0.5 } do
		rod(core, "TieRod", hb.P(x, 11.8, -4.6), hb.P(x, 16.0, 0), 0.12, Look.iron)
	end
	local sign = hb.rect(core, "Sign", MID - 5.4, -5.0, MID + 5.4, -4.8, 11.8, 13.2, APLook.dark)
	WB.signText(sign, if hb.sz < 0 then Enum.NormalId.Back else Enum.NormalId.Front, "LINDEN COURT APARTMENTS", Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold), rgb(244, 240, 230), 40)
	for _, x in { c0 + 1.2, c1 - 1.2 } do
		warmLight(core, "CanopyLight", V(0.12, 0.9, 0.9), CFrame.new(hb.P(x, 10.74, -2.5)) * CFrame.Angles(0, 0, math.pi / 2), 16, 0.9, Enum.PartType.Cylinder)
	end

	-- the lobby: a stone floor, post boxes and two plants by the door, wall lights
	local lobby = WB.model(core, "Lobby")
	hb.rect(lobby, "Floor", c0, 1.0, c1, D - 1.0, y0, F[1], Look.stone)
	hb.rect(lobby, "PostBoxes", c0, 4, c0 + 0.8, 10, F[1] + 2.6, F[1] + 6.8, APLook.bronze)
	for _, x in { c0 + 1.4, c1 - 1.4 } do
		Scene.place(lobby, "HousePlant", CFrame.new(hb.P(x, F[1], 2.6)))
	end
	for _, x in { c0 + 0.12, c1 - 0.12 } do
		warmLight(lobby, "WallLight", V(0.24, 1.4, 0.7), CFrame.new(hb.P(x, F[1] + 8.4, L0 - 5)), 18, 0.8)
	end

	-- the landings on the upper floors, each with a glass guard over the lobby and a light; the top
	-- floor's guard over the stair well
	local rail = Stairs.STD.rail
	for s = 2, 3 do
		local y = F[s]
		hb.rect(core, "LandingSlab", c0, L0, c1, L1, y - AP.SLAB, y - AP.BOARD, Look.ceiling)
		hb.rect(core, "LandingFloor", c0, L0, c1, L1, y - AP.BOARD, y, Look.stone)
		local g0, g1, gz = hb.X(c0), hb.X(c1), hb.Z(L0 + 0.1)
		Build.part(core, "Guard", V(math.abs(g1 - g0), rail - 0.2, 0.08), CFrame.new((g0 + g1) / 2, y + 0.1 + (rail - 0.2) / 2, gz), Stairs.Look.glass)
		rod(core, "Handrail", V(g0, y + rail, gz), V(g1, y + rail, gz), Stairs.STD.railSize, Stairs.Look.rail)
		warmLight(core, "LandingLight", V(0.2, 1.8, 1.8), CFrame.new(hb.P(MID, apCeil(s) - 0.1, (L0 + L1) / 2)) * CFrame.Angles(0, 0, math.pi / 2), 16, 0.7, Enum.PartType.Cylinder)
	end
	do
		local y = F[3]
		local g0, g1, gz = hb.X(ST.A[1]), hb.X(c1), hb.Z(L1 - 0.1)
		Build.part(core, "Guard", V(math.abs(g1 - g0), rail - 0.2, 0.08), CFrame.new((g0 + g1) / 2, y + 0.1 + (rail - 0.2) / 2, gz), Stairs.Look.glass)
		rod(core, "Handrail", V(g0, y + rail, gz), V(g1, y + rail, gz), Stairs.STD.railSize, Stairs.Look.rail)
	end

	-- the stair: flight A up beside the wall to the east flats, the half landing, flight B back
	-- beside the service space; the spine between the flights; closed in under the ground floor's flights
	local stair = WB.model(core, "Stair")
	for s = 1, 2 do
		local _, A = Stairs.flight(stair, "FlightA" .. s, {
			axis = "Z", dir = hb.sz, at = hb.Z(L1), from = hb.X(ST.A[1]), to = hb.X(c1), y = F[s],
			risers = 10, rise = AP.RISE, going = 1.0, sides = { "wall", "wall" }, under = if s == 1 then "closed" else "open",
		})
		Stairs.landing(stair, "Landing" .. s, hb.X(ST.B[1]), hb.Z(TOP), hb.X(c1), hb.Z(D - 1.0), A.top)
		Stairs.flight(stair, "FlightB" .. s, {
			axis = "Z", dir = -hb.sz, at = hb.Z(TOP), from = hb.X(ST.B[1]), to = hb.X(ST.B[2]), y = A.top,
			risers = 10, rise = AP.RISE, going = 1.0, sides = { "wall", "wall" }, under = if s == 1 then "closed" else "open",
		})
	end
	hb.rect(stair, "Spine", ST.SPINE[1], L1, ST.SPINE[2], TOP, F[1], apCeil(3), Look.plaster)
	hb.rect(stair, "UnderStair", ST.B[1], L1 - 0.2, ST.B[2], L1, F[1], F[1] + 5.8, Look.plaster)

	-- the stair, and the landings in front of it
	cameraZone(stair, hb, c0, L0, c1, D - 1.0, F[1], apCeil(3))

	-- no lift (Julie, 2026-12-19: stairs only): beside the stair, behind the lobby and the landings,
	-- a closed service space for the risers and meters, plain walls on every floor
	local store = WB.model(core, "ServiceSpace")
	hb.rect(store, "Wall", c0, L1, ST.B[1], L1 + 0.4, y0, apCeil(3), Look.plaster)
	hb.rect(store, "Wall", ST.B[1] - 0.4, L1 + 0.4, ST.B[1], D - 1.0, y0, apCeil(3), Look.plaster)
	return core
end

-- Grounds: the step-free way in (a forecourt level with the lobby, a gentle ramp, a paved landing),
-- the walks to Linden Court and into the courtyard, planted beds, two trees, two lamps, and the
-- planting along Market Street and beside the parking.
local function apGrounds(parent, hb)
	local g = WB.model(parent, "Grounds")
	local F = AP.F
	local B = brick(AP.GROUND)
	local y = F[1]
	hb.rect(g, "Forecourt", 34, -6, 54, 0, 0, y - AP.BOARD, B)
	hb.rect(g, "Paving", 34, -6, 54, 0, y - AP.BOARD, y, WB.Look.pavers)
	-- the ramp: 0.95 over 12 (about 1 in 12.6) down to the landing
	local rise, run = y - 0.25, 12
	local rc = hb.P(44, 0.25 + rise / 2, -6 - run / 2)
	Build.part(g, "Ramp", V(10, rise, run), CFrame.new(rc) * CFrame.Angles(0, math.atan2(-hb.front.X, -hb.front.Z), 0), { class = "WedgePart", color = WB.Look.pavers.color, finish = WB.Look.pavers.finish })
	hb.rect(g, "Landing", 36, -22, 52, -18, 0.25, 0.32, WB.Look.pavers)
	hb.rect(g, "Walk", 0, -21.5, 36, -17.5, 0.25, 0.32, WB.Look.pavers) -- west, to Linden Court
	do -- its last 6 rise to the sidewalk's top (0.8, 1 in 12.5), so the join has no step
		local hgt = SH.WALKTOP - 0.32
		local west = (hb.P(0, 0, 0) - hb.P(1, 0, 0)).Unit
		Build.part(g, "WalkRamp", V(4, hgt, 6), CFrame.fromMatrix(hb.P(3, 0.32 + hgt / 2, -19.5), Vector3.yAxis:Cross(west), Vector3.yAxis, west), { class = "WedgePart", color = WB.Look.pavers.color, finish = WB.Look.pavers.finish })
	end
	hb.rect(g, "Walk", 42, -34, 46, -22, 0.25, 0.32, WB.Look.pavers) -- south, into the courtyard
	-- beds, spaced to the planting budget (the landscaping standard: the flowers at the entrance, the
	-- lighter grass 2.5 to 3 apart with mulch between elsewhere): beside the ramp, between the
	-- terrace, the forecourt and the bike room, in front of the bike room's glazing and of A1's terrace.
	-- As first planted with WB.bed they came to about 400,000 triangles, twice a site's whole budget
	-- two long borders (Julie, 2026-12-20: "longer, natural borders instead of isolated islands"),
	-- one each side of the entrance: beside the ramp, round the forecourt's corner and along the
	-- front, joining what were six beds. The same plants and one more grass (about 1,500 triangles)
	-- (Block A's planting was 121,270), staggered front and back of the border's line
	local grassW = {}
	for k = 0, 8 do table.insert(grassW, { "ParkGrassLow", 4.6 + k * 2.75, -8.2 + (if k % 2 == 0 then 0.6 else -0.5), 1.0 }) end
	for _, p in {
		{ "Boxwood", 31.4, -6.2, 1.0 }, { "ParkGrassLow", 32.2, -2.0, 1.0 }, { "ParkGrassLow", 34.2, -8.7, 1.0 },
		{ "ParkAlyssum", 36.6, -10.2, 1.5 }, { "ParkGrassLow", 37.4, -12.0, 1.0 }, { "ParkSalvia", 36.4, -13.6, 1.1 },
		{ "ParkAlyssum", 36.8, -15.3, 1.5 },
	} do table.insert(grassW, p) end
	border(g, hb, { { 3.6, -8.4, 1.7 }, { 12, -8.3, 2.0 }, { 21, -8.1, 1.95 }, { 29.5, -7.9, 1.9 }, { 33.2, -8.8, 1.8 }, { 36.5, -11.0, 2.1 }, { 36.6, -15.6, 2.0 } }, grassW, 706, 0.25)
	border(g, hb, { { 31.4, -7.4, 1.5 }, { 32.0, -1.6, 1.55 } }, {}, 707, 0.25) -- the arm up to the wall, by the forecourt
	local grassE = {}
	for k = 0, 8 do table.insert(grassE, { "ParkGrassLow", 61.2 + k * 2.75, -3.0 + (if k % 2 == 0 then -0.6 else 0.5), 1.0 }) end
	for _, p in {
		{ "ParkAlyssum", 51.4, -15.3, 1.5 }, { "ParkSalvia", 51.6, -13.6, 1.1 }, { "ParkGrassLow", 50.8, -12.0, 1.0 },
		{ "ParkAlyssum", 51.6, -10.2, 1.5 }, { "ParkGrassLow", 54.0, -7.8, 1.0 }, { "Boxwood", 56.6, -4.6, 1.0 },
		{ "ParkGrassLow", 58.6, -2.4, 1.0 },
	} do table.insert(grassE, p) end
	border(g, hb, { { 51.5, -15.6, 2.0 }, { 51.5, -11.0, 2.1 }, { 54.8, -8.0, 1.8 }, { 57.6, -4.0, 1.8 }, { 64, -3.0, 2.3 }, { 74, -3.0, 2.5 }, { 83.6, -3.2, 2.2 } }, grassE, 705, 0.25)
	-- two of the courtyard's five trees (picture 30; the others come with block B) and two lamps on the
	-- walks (no shadows)
	WB.tree(g, "StoreMaple", hb.X(8), hb.Z(-25), 1.0, 711, 0.25)
	WB.tree(g, "StoreOak", hb.X(72), hb.Z(-20), 0.9, 712, 0.25)
	WB.lamp(g, V(hb.X(34.5), 0.32, hb.Z(-23)))
	WB.lamp(g, V(hb.X(18), 0.32, hb.Z(-23)))
	-- along Market Street (behind) and beside the parking (east): a mulch strip with boxwoods
	hb.rect(g, "Mulch", 0, AP.D, AP.W, AP.D + 2, 0, 0.2, WB.Look.mulch)
	hb.rect(g, "Mulch", AP.W, 0, AP.W + 4, AP.D + 2, 0, 0.2, WB.Look.mulch)
	for k = 0, 11 do
		local x = 4 + k * 7.3
		Scene.place(g, "Boxwood", CFrame.new(hb.P(x, 0.2, AP.D + 1)) * CFrame.Angles(0, k * 1.3, 0), 0.9)
	end
	for k = 0, 4 do
		Scene.place(g, "Boxwood", CFrame.new(hb.P(AP.W + 2, 0.2, 3.5 + k * 7.5)) * CFrame.Angles(0, k * 2.1, 0), 0.9)
	end
	return g
end

-- Block B's grounds and the residents' parking (approved by Julie, 2026-12-23, "Approve the move"; picture
-- 61). Between the block and the parking, 9 deep: a walk along the parking's edge; steps up to the
-- entrance's forecourt and, beside them, a ramp (0.88 over 12, about 1 in 13.6) with a landing at its
-- foot; planting either side; and west, the walk that joins block A's in the courtyard.
--   The parking (x -295..-215, z -1022..-965): 14 spaces of 9 x 17 in two rows with a two-way aisle of
--   21 between, two fewer than first drawn, because they stood in the way in from Market Street
--   (World's, x -262..-248). The accessible space is in front of the entrance with a 5-wide clear
--   strip beside it; the walk is flush with the parking, so there's no kerb to climb.
local PARK = {
	x0 = -295, x1 = -215, z0 = -1022, z1 = -965, Y = 0.2,
	WAYIN = { -262, -248 },
	NORTH = { -291, -282, -273, -246, -237, -228 }, -- each space's west side
	SOUTH = { -293, -284, -275, -266, -252, -243, -234, -225 },
	ACCESS = -266, WIDE = 9,
	ROWS = { { -1021, -1004 }, { -983, -966 } },
}
local function apParking(parent)
	local m = WB.model(parent, "ResidentsParking", { Spaces = #PARK.NORTH + #PARK.SOUTH })
	local Y, L = PARK.Y, WB.Look
	local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
	WB.rect(m, "Asphalt", PARK.x0, PARK.z0, PARK.x1, PARK.z1, 0, Y, L.asphalt)
	-- the kerb round three sides, open at the way in
	local k = 0.5
	WB.rect(m, "Kerb", PARK.x0, PARK.z0, PARK.x0 + k, PARK.z1, 0, 0.7, L.walk)
	WB.rect(m, "Kerb", PARK.x1 - k, PARK.z0, PARK.x1, PARK.z1, 0, 0.7, L.walk)
	WB.rect(m, "Kerb", PARK.x0 + k, PARK.z0, PARK.WAYIN[1], PARK.z0 + k, 0, 0.7, L.walk)
	WB.rect(m, "Kerb", PARK.WAYIN[2], PARK.z0, PARK.x1 - k, PARK.z0 + k, 0, 0.7, L.walk)
	-- the spaces' lines (one between neighbours) and a wheel stop at each head
	local mk = WB.model(m, "Markings")
	for r, row in { PARK.NORTH, PARK.SOUTH } do
		local a, b = PARK.ROWS[r][1], PARK.ROWS[r][2]
		local done = {}
		for _, x in row do
			for _, lx in { x, x + PARK.WIDE } do
				if not done[lx] then
					done[lx] = true
					WB.strip(mk, "Line", V(lx, 0, a), V(lx, 0, b), 0.35, Y, Y + 0.03, L.paint)
				end
			end
			local c, z = x + PARK.WIDE / 2, if r == 1 then a + 1.3 else b - 1.3
			WB.rect(m, "WheelStop", c - 2.6, z - 0.3, c + 2.6, z + 0.3, Y, Y + 0.45, L.walk)
		end
	end
	-- the accessible space: blue, the symbol, its hatched strip and a sign at its head
	local a, b = PARK.ROWS[2][1], PARK.ROWS[2][2]
	local x0 = PARK.ACCESS
	local x1, xm = x0 + PARK.WIDE, x0 + PARK.WIDE / 2
	WB.rect(mk, "AccessibleSpace", x0 + 0.3, a, x1 - 0.3, b - 1.8, Y, Y + 0.02, BLUE)
	for k2 = 0, 5 do WB.strip(mk, "Hatch", V(x1 + 0.4, 0, a + 2.8 + k2 * 2.6), V(x1 + 4.6, 0, a + 0.6 + k2 * 2.6), 0.3, Y, Y + 0.03, L.paint) end
	do
		local s, z = 1.2, (a + b) / 2 - 1
		local function at(u, v) return V(xm - v * s, 0, z + u * s) end -- its top towards the block
		WB.disc(mk, "Wheel", at(-0.9, -0.1), 1.75 * s, Y + 0.02, Y + 0.06, L.paint)
		WB.disc(mk, "WheelHole", at(-0.9, -0.1), 1.3 * s, Y + 0.02, Y + 0.08, BLUE)
		WB.disc(mk, "Head", at(2.6, -0.5), 0.5 * s, Y + 0.02, Y + 0.1, L.paint)
		for _, q in { { 1.8, -0.75, -0.5, -0.45, 0.55 }, { -0.5, -0.7, -0.5, 1.2, 0.55 }, { -0.5, 1.0, -2.2, 1.7, 0.5 }, { 1.1, -0.6, 1.1, 0.8, 0.45 } } do
			WB.strip(mk, "Symbol", at(q[1], q[2]), at(q[3], q[4]), q[5] * s, Y + 0.02, Y + 0.1, L.paint)
		end
	end
	local sx, sz = x0 + 0.4, PARK.z1 + 0.5 -- at the walk's edge, clear of the way to the ramp
	WB.rect(m, "SignPost", sx - 0.12, sz, sx + 0.12, sz + 0.24, 0.32, 6.6, APLook.steel)
	local sign = WB.rect(m, "AccessibleSign", sx - 0.9, sz - 0.1, sx + 0.9, sz, 4.4, 6.8, { color = rgb(40, 92, 168), finish = Build.Finish.Metal })
	WB.signText(sign, Enum.NormalId.Front, "ACCESSIBLE\nPARKING", Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold), rgb(255, 255, 255), 40)
	return m
end

local function apGroundsB(parent, hb)
	local g = WB.model(parent, "Grounds")
	local y, w = AP.F[1], 0.32 -- the entrance's floor, the walks' top
	local pave, B = WB.Look.pavers, brick(AP.GROUND)
	hb.rect(g, "Lawn", -5, -9, 0, AP.D + 2, 0, 0.25, WB.Look.lawn)
	hb.rect(g, "Lawn", 0, -6, 1.95, 0, 0, 0.25, WB.Look.lawn)
	-- the walk along the parking: 3 wide past the terrace, 4.5 from there east
	hb.rect(g, "Walk", -4, -9, 29.05, -6.05, 0, w, pave)
	hb.rect(g, "Walk", 29.05, -9, AP.W, -4.5, 0, w, pave)
	-- west, round the courtyard's oak, to block A's walk (x -342)
	hb.rect(g, "Walk", -4, -6.05, -1, -2.5, 0, w, pave)
	hb.rect(g, "Walk", -5, -5.5, -4, -2.5, 0, w, pave)
	hb.rect(g, "Walk", -42, -5.5, -5, -2.5, 0.25, w, pave)
	-- the forecourt, level with the lobby; two steps and the forecourt's edge, 0.29 each
	hb.rect(g, "Forecourt", 34, -4.5, 52, 0, 0, y - AP.BOARD, B)
	hb.rect(g, "Paving", 34, -4.5, 52, 0, y - AP.BOARD, y, pave)
	local r = (y - w) / 3
	hb.rect(g, "Step", 38, -6.5, 47, -4.5, w, w + r, Look.stone)
	hb.rect(g, "Step", 38, -5.5, 47, -4.5, w + r, w + 2 * r, Look.stone)
	-- the ramp, down along the bike room's front, and the landing at its foot
	hb.rect(g, "RampBase", 52, -4.5, 64, 0, 0, w, pave)
	local up = -hb.right
	Build.part(g, "Ramp", V(4.5, y - w, 12), CFrame.fromMatrix(hb.P(58, (y + w) / 2, -2.25), Vector3.yAxis:Cross(up), Vector3.yAxis, up), { class = "WedgePart", color = pave.color, finish = pave.finish })
	hb.rect(g, "Landing", 64, -4.5, 68, 0, 0, w, pave)
	-- planting (about 60,000 triangles; block A's is 121,270): between the terrace and the forecourt,
	-- before the bike room's end, and a strip along the back
	hb.rect(g, "Mulch", 29.05, -4.5, 34, 0, 0, 0.3, WB.Look.mulch)
	hb.rect(g, "Mulch", 68, -4.5, AP.W, 0, 0, 0.3, WB.Look.mulch)
	hb.rect(g, "Mulch", 0, AP.D, AP.W, AP.D + 2, 0, 0.2, WB.Look.mulch)
	for i, q in {
		{ "Boxwood", 30.8, -2.9, 1.0 }, { "Boxwood", 32.6, -1.6, 0.9 },
		{ "Boxwood", 69.8, -2.2, 1.0 }, { "ParkGrassLow", 72.0, -1.6, 1.0 }, { "ParkAlyssum", 73.2, -3.4, 1.4 },
		{ "ParkGrassLow", 74.8, -1.8, 1.0 }, { "ParkSalvia", 76.6, -2.6, 1.1 }, { "ParkGrassLow", 78.6, -1.6, 1.0 },
		{ "ParkAlyssum", 80.0, -3.4, 1.4 }, { "ParkGrassLow", 81.4, -1.8, 1.0 }, { "ParkGrassLow", 83.4, -2.8, 1.0 },
	} do
		Scene.place(g, q[1], CFrame.new(hb.P(q[2], 0.3, q[3])) * CFrame.Angles(0, i * 1.7, 0), q[4])
	end
	for i = 0, 10 do
		Scene.place(g, "Boxwood", CFrame.new(hb.P(4 + i * 7.7, 0.2, AP.D + 1)) * CFrame.Angles(0, i * 1.3, 0), 0.9)
	end
	-- the courtyard's other three trees, where picture 30 has them: slender birches by Linden Court and the
	-- middle, an oak towards this block; every crown clear of the walks and the walls
	for i, t in { { "StoreBirch", -378, -935, 1.0 }, { "StoreBirch", -360, -952, 1.0 }, { "StoreOak", -322, -930, 0.9 } } do
		WB.tree(g, t[1], t[2], t[3], t[4], 720 + i, 0.25)
	end
	apParking(g)
	return g
end

local function apartmentBlock(parent)
	local hb = frameOf(AP.ORIGIN)
	local m = WB.model(parent, "LindenCourtApartments" .. AP.LETTER, { Block = AP.LETTER, Plan = AP.PLAN })
	m:AddTag("ApartmentBlock")
	apExterior(m, hb)
	apCore(m, hb)
	apBikeRoom(m)
	for _, f in AP.FLATS do apFlat(m, f[1], f[2], f[3]) end
	if AP.LETTER == "A" then apGrounds(m, hb) else apGroundsB(m, hb) end
	return m
end

----------------------------------------------------------------------------------------------------
-- Sections
----------------------------------------------------------------------------------------------------
local function residentialRoot()
	local root = workspace:FindFirstChild("Westbridge") or Instance.new("Model", workspace)
	root.Name = "Westbridge"
	return root:FindFirstChild("Residential") or WB.model(root, "Residential")
end

-- Sets small home n's greybox (its volume and roof) aside. The greybox stands up to 17 off the
-- approved lots, and the lots are at least 58 apart
local function setHomeAside(n)
	local c, count = SH.HOMES[n].c, 0
	for _, f in workspace:GetDescendants() do
		if f.Name == "29 Small homes" and (f:IsA("Folder") or f:IsA("Model")) then
			for _, p in f:GetChildren() do
				if p:IsA("BasePart") and (p.Name == "Home SH-1" or p.Name == "Roof") and math.abs(p.Position.X - c[1]) < 20 and math.abs(p.Position.Z - c[2]) < 20 then
					WB.setAside(p, "Residential")
					count += 1
				end
			end
		end
	end
	return count
end

function Residential.build(section, only)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local res = residentialRoot()
	if section == "Site" then
		-- the greybox's north townhome block (its volume, roof and party walls), small home 1's
		-- volume and roof, and apartment block A's volume and roof; the courtyard lots, the parking,
		-- the south townhome block, block B and the other homes stay until theirs are built. only (a set
		-- such as { Townhome = true, Apartments = true }) limits it to those prototypes' greybox
		local n = 0
		local c1 = SH.HOMES[1].c
		local o = AP.ORIGIN
		for _, f in workspace:GetDescendants() do
			if f.Name == "28 Apartments" and (not only or only.Apartments) and (f:IsA("Folder") or f:IsA("Model")) then
				for _, c in f:GetChildren() do
					local p = c:IsA("BasePart") and c.Position
					if p and (c.Name == "Volume" or c.Name == "Roof") and p.X > o.x0 and p.X < o.x0 + AP.W and p.Z < o.z0 and p.Z > o.z0 - AP.D then
						WB.setAside(c, "Residential")
						n += 1
					end
				end
			end
			if f.Name == "27 Townhomes" and (not only or only.Townhome) and (f:IsA("Folder") or f:IsA("Model")) then
				for _, c in f:GetChildren() do
					if c:IsA("BasePart") and (c.Name == "Volume" or c.Name == "Roof" or c.Name == "Party wall") and c.Position.Z < -1000 then
						WB.setAside(c, "Residential")
						n += 1
					end
				end
			elseif f.Name == "29 Small homes" and (not only or only.SmallHome) and (f:IsA("Folder") or f:IsA("Model")) then
				for _, c in f:GetChildren() do
					if c:IsA("BasePart") and (c.Name == "Home SH-1" or c.Name == "Roof") and math.abs(c.Position.X - c1[1]) < 20 and math.abs(c.Position.Z - c1[2]) < 20 then
						WB.setAside(c, "Residential")
						n += 1
					end
				end
			end
		end
		return n
	elseif section == "Townhome" then
		local th = res:FindFirstChild("Townhomes") or WB.model(res, "Townhomes")
		local old = th:FindFirstChild("LindenCourt01")
		if old then old:Destroy() end
		return WB.finish(townhome(th, "north", 1))
	elseif section == "TownhomeRow" then
		-- the north row's first `only` homes (4 if not given), joined, for Julie to see a connected row
		-- before the other homes are built (her review, 2026-12-20); the last built home's far end is
		-- finished as the row's end until its neighbour is built
		local th = res:FindFirstChild("Townhomes") or WB.model(res, "Townhomes")
		local n = only or 4
		local built = {}
		for i = 1, n do
			local old = th:FindFirstChild(string.format("LindenCourt%02d", i))
			if old then old:Destroy() end
			table.insert(built, WB.finish(townhome(th, "north", i, n)))
		end
		return built
	elseif section == "TownhomeRowSouth" then
		-- the south row's first `only` homes from its west end (7 if not given): LindenCourt08 on. Its
		-- greybox (one volume, one roof) goes aside whole
		for _, f in workspace:GetDescendants() do
			if f.Name == "27 Townhomes" and (f:IsA("Folder") or f:IsA("Model")) then
				for _, c in f:GetChildren() do
					if c:IsA("BasePart") and (c.Name == "Volume" or c.Name == "Roof" or c.Name == "Party wall") and c.Position.Z > -960 then
						WB.setAside(c, "Residential")
					end
				end
			end
		end
		local th = res:FindFirstChild("Townhomes") or WB.model(res, "Townhomes")
		local n = only or 7
		local built = {}
		for i = 1, n do
			local old = th:FindFirstChild(string.format("LindenCourt%02d", 7 + i))
			if old then old:Destroy() end
			table.insert(built, WB.finish(townhome(th, "south", i, n)))
		end
		return built
	elseif section == "SmallHome" then
		local sh = res:FindFirstChild("SmallHomes") or WB.model(res, "SmallHomes")
		local old = sh:FindFirstChild("WillowCrescent1")
		if old then old:Destroy() end
		return WB.finish(smallHome(sh, 1))
	elseif section == "SmallHomes" then
		local sh = res:FindFirstChild("SmallHomes") or WB.model(res, "SmallHomes")
		local built = {}
		for _, n in only do
			setHomeAside(n)
			local old = sh:FindFirstChild("WillowCrescent" .. n)
			if old then old:Destroy() end
			table.insert(built, WB.finish(smallHome(sh, n)))
		end
		return built
	elseif section == "Apartments" then
		local ap = res:FindFirstChild("Apartments") or WB.model(res, "Apartments")
		local old = ap:FindFirstChild("LindenCourtApartmentsA")
		if old then old:Destroy() end
		return WB.finish(apartmentBlock(ap))
	elseif section == "ApartmentsB" then
		local o = APB.ORIGIN
		for _, f in workspace:GetDescendants() do -- its greybox: a volume, a roof and the parking's lot
			if f.Name == "28 Apartments" and (f:IsA("Folder") or f:IsA("Model")) then
				for _, c in f:GetChildren() do
					local q = c:IsA("BasePart") and c.Position
					local block = q and (c.Name == "Volume" or c.Name == "Roof") and math.abs(q.X - (o.x0 + APB.W / 2)) < 20 and math.abs(q.Z - (o.z0 + APB.D / 2)) < 20
					if block or c.Name == "Residents' parking" then WB.setAside(c, "Residential") end
				end
			end
		end
		local ap = res:FindFirstChild("Apartments") or WB.model(res, "Apartments")
		local old = ap:FindFirstChild("LindenCourtApartmentsB")
		if old then old:Destroy() end
		return onBlock(APB, function() return WB.finish(apartmentBlock(ap)) end)
	end
	error("Residential: no section " .. tostring(section))
end

-- Counts for each built home, and for an apartment block as a whole: parts (plain, merged, meshes),
-- lights and how many cast shadows, and the parts by the home's (or block's) models (read-only).
function Residential.measure()
	local lines = {}
	for _, home in residentialRoot():GetDescendants() do
		if home:IsA("Model") and (home:HasTag("Home") or home:HasTag("ApartmentBlock")) then -- a block's line counts its flats too
			local parts, unions, meshes, lights, shadows, casters = 0, 0, 0, 0, 0, 0
			local by = {}
			for _, sec in home:GetChildren() do
				local n = 0
				for _, d in sec:GetDescendants() do
					if d:IsA("BasePart") then
						n += 1
						parts += 1
						if d:IsA("UnionOperation") then unions += 1 end
						if d:IsA("MeshPart") then meshes += 1 end
						if d.CastShadow and d.Transparency < 1 then casters += 1 end
					elseif d:IsA("Light") then
						lights += 1
						if d.Shadows then shadows += 1 end
					end
				end
				table.insert(by, sec.Name .. " " .. n)
			end
			table.insert(lines, string.format("%s (%s): %d parts (%d merged, %d meshes), %d casting shadows; %d lights (%d with shadows) | %s",
				home.Name, home:GetAttribute("Plan"), parts, unions, meshes, casters, lights, shadows, table.concat(by, ", ")))
		end
	end
	return table.concat(lines, "\n")
end

-- The stairs against Stairs.STD (rise, going, headroom) and the walking room on each floor of
-- LindenCourt01 and WillowCrescent1 (WB.walkSurvey: the narrowest place on each route, a body 0.4-5
-- above the floor). Read-only.
local function stairLines(home, out)
	for _, f in home.Stair:GetChildren() do
		if f:GetAttribute("Risers") then
			local _, line = Stairs.check(f, { home.Floors })
			table.insert(out, line)
		end
	end
end

local function checkSmallHome(out, n)
	local home = residentialRoot():FindFirstChild("WillowCrescent" .. n, true)
	if not home then return end
	table.insert(out, "WillowCrescent" .. n .. ":")
	stairLines(home, out)
	local sh = shHome(n)
	if sh.d.a then -- homes 4 and 7 stand at an angle, and the survey's grid is square to the world
		table.insert(out, "  (turned to its corner: walk it instead)")
		return
	end
	local function P(lx, lz) return shWorld(sh, lx, 0, lz) end
	local a, b = P(0, 0), P(SH.W, SH.D)
	local routes = {
		{
			{ "front door to the back door", P(15.6, 2.5), P(15.6, 24) },
			{ "walk to the kitchen table", P(15.8, 4), P(5, 10) },
			{ "walk to the sofa's side", P(15.8, 8), P(25, 8) },
			{ "back hall to the foot of the stair", P(15.8, 20), P(14.3, 19.1) },
			{ "back hall to the alcove", P(15.8, 23.3), P(10.4, 23.3) },
			{ "back hall to the living room's back half", P(15.8, 22), P(25, 21.5) },
		},
		{
			{ "landing to the bedroom", P(15.3, 22), P(20, 10) },
			{ "landing to the bathroom", P(15.3, 22), P(7, 10) },
			{ "landing to the bedroom's back half", P(15.3, 22), P(25, 21.5) },
			{ "landing to the head of the stair", P(15.3, 23.3), P(13.4, 23.3) },
		},
	}
	for s, y in { SH.F0, SH.F1 } do
		table.insert(out, "  Floor " .. (s - 1) .. ":")
		for _, line in WB.walkSurvey({ x0 = math.min(a.X, b.X), z0 = math.min(a.Z, b.Z), x1 = math.max(a.X, b.X), z1 = math.max(a.Z, b.Z), y = sh.G + y, cell = 0.5, routes = routes[s] }) do
			table.insert(out, "    " .. line)
		end
	end
end

-- A block: the core's four flights, and the walking room on each floor (the lobby, flat 1, the
-- landings, flats 2 and 3 (mirrored), flat 4). Block B's through onBlock.
local function checkApartments(out)
	local name, k = "LindenCourtApartments" .. AP.LETTER, AP.LETTER
	local block = residentialRoot():FindFirstChild(name, true)
	if not block then
		table.insert(out, name .. " isn't built")
		return
	end
	table.insert(out, name .. ":")
	for _, f in block.Core.Stair:GetChildren() do
		if f:GetAttribute("Risers") then
			local _, line = Stairs.check(f, {})
			table.insert(out, "  " .. line)
		end
	end
	local hb = frameOf(AP.ORIGIN)
	local function P(lx, lz) return hb.P(lx, 0, lz) end
	local E, IX = (AP.ENTRY[1] + AP.ENTRY[2]) / 2, AP.FW - 1.8 -- inside a flat's front door
	local ends = if AP.PLAN == "AP1" -- each room from the way in (plan x and z): from, to
		then {
			{ "hall to Bedroom 1", 20, E, 7, 26 }, { "hall to the laundry closet", 16.4, E, 16.4, 22.8 },
			{ "hall to the bathroom", 20.7, E, 18, 31 }, { "hall to the dining end", 30, E, 25, 30 },
		}
		else { { "way in to the bedroom", 20, E, 6, 28 }, { "way in to the bathroom", 26.8, E, 27, 34 }, { "way in to the kitchen", 30, E, 29, 8 } }
	local function flat(side, name) -- a flat's routes, from its front door
		local function Q(x, z) return P(if side == 1 then x else AP.W - x, z) end
		local list = { { name .. ": front door to the balcony door", Q(IX, E), Q(14.6, 1.8) } }
		for _, r in ends do table.insert(list, { name .. ": " .. r[1], Q(r[2], r[3]), Q(r[4], r[5]) }) end
		return list
	end
	local c0, c1, L1 = AP.CORE[1], AP.CORE[2], AP.LAND[2]
	local west, east = P(c0 + 0.8, E), P(c1 - 0.8, E) -- at the two front doors
	local foot, head = P(c1 - 1.8, L1 - 0.6), P(AP.STAIR.B[2] - 1, L1 - 0.6) -- flight A's foot, flight B's head
	local routes = {
		{
			{ "entrance to the foot of the stair", P(AP.MID, 2.2), foot },
			{ "lobby to " .. k .. "1's door", P(AP.MID, 10), west },
			{ "lobby to the bike room's door", P(AP.MID, 10), east },
		},
		{ { "landing to flight A's foot", P(c0 + 3, AP.LAND[1] + 3), foot }, { "flight B's head to " .. k .. "2's door", head, west } },
		{ { "landing to " .. k .. "4's door", head, west }, { "landing to " .. k .. "5's door", head, east } },
	}
	for _, r in flat(1, k .. "1") do table.insert(routes[1], r) end
	for _, r in flat(1, k .. "2") do table.insert(routes[2], r) end
	for _, r in flat(2, k .. "3") do table.insert(routes[2], r) end
	for _, r in flat(1, k .. "4") do table.insert(routes[3], r) end
	local x0, x1 = math.min(hb.X(0), hb.X(AP.W)), math.max(hb.X(0), hb.X(AP.W))
	local z0, z1 = math.min(hb.Z(0), hb.Z(AP.D)), math.max(hb.Z(0), hb.Z(AP.D))
	for s = 1, 3 do
		table.insert(out, "  Floor " .. (s - 1) .. ":")
		for _, line in WB.walkSurvey({ x0 = x0, z0 = z0, x1 = x1, z1 = z1, y = AP.F[s], cell = 0.5, routes = routes[s] }) do
			table.insert(out, "    " .. line)
		end
	end
end

function Residential.check()
	local out = {}
	checkApartments(out)
	onBlock(APB, function() checkApartments(out) end)
	for n = 1, #SH.HOMES do checkSmallHome(out, n) end
	local home = residentialRoot():FindFirstChild("LindenCourt01", true)
	if not home then
		table.insert(out, "LindenCourt01 isn't built")
		return table.concat(out, "\n")
	end
	table.insert(out, "LindenCourt01:")
	stairLines(home, out)
	local h = frameOf(TH.ROWS.north(1))
	local function P(lx, lz) return h.P(lx, 0, lz) end
	local x0, x1 = math.min(h.X(0), h.X(TH.W)), math.max(h.X(0), h.X(TH.W))
	local z0, z1 = math.min(h.Z(0), h.Z(TH.D)), math.max(h.Z(0), h.Z(TH.D))
	local routes = {
		{ { "front door to the back door", P(4.3, 2), P(16.3, 36) }, { "hall to the WC", P(3.5, 20), P(9.5, 20) }, { "living room to flight A", P(10, 8), P(5.7, 24.4) } },
		{ { "landing to the kitchen", P(3.5, 20), P(10, 8) }, { "landing to Bedroom 2", P(3.5, 24), P(10, 32) }, { "flight B's head to flight A's foot", P(7.2, 20), P(5.7, 24.4) } },
		{ { "landing to the main bedroom", P(3.5, 20), P(10, 8) }, { "landing to the bathroom", P(3.5, 24), P(10, 32) } },
	}
	for s = 1, 3 do
		table.insert(out, "Floor " .. (s - 1) .. ":")
		for _, line in WB.walkSurvey({ x0 = x0, z0 = z0, x1 = x1, z1 = z1, y = TH.F[s], cell = 0.5, routes = routes[s] }) do
			table.insert(out, "  " .. line)
		end
	end
	return table.concat(out, "\n")
end

-- Camera views for PerfViews (name, camera, look at), in the order Julie would walk them. The
-- outside views are the measuring plan's H1-H6 (docs/gameplay/HOME_PROTOTYPES_MEASURING.md), kept
-- where they were for comparison; townhome 1's rooms refitted to the deeper plan (12ac): each from
-- the front room's right front corner across to its back left.
Residential.VIEWS = {
	{ "Townhome 1 from the courtyard", V(-556.5, 7, -972), V(-556.5, 12, -1000) },
	{ "Townhome 1 from Market Street", V(-556.5, 7, -1034), V(-556.5, 14, -1020) },
	{ "Townhome 1 living room", V(-548, 7.4, -984.5), V(-563, 5, -998) },
	{ "Townhome 1 hall and stair", V(-562.5, 8.5, -1002), V(-549, 10, -1008) },
	{ "Townhome 1 kitchen", V(-548, 18.4, -984.5), V(-563, 16, -998) },
	{ "Townhome 1 main bedroom", V(-548, 29.4, -984.5), V(-563, 27, -997) },
}
do -- small home 1's: from the crescent, its porch, the living room, the hall and stair, the garden
	local sh = shHome(1)
	local function P(lx, y, lz) return shWorld(sh, lx, y, lz) end
	for _, v in {
		{ "Small home 1 from the crescent", P(4, 7, -34), P(16, 12, 6) },
		{ "Small home 1 porch", P(26, 7.5, -12), P(16, 8, 0) },
		{ "Small home 1 living room", P(10.5, 7.5, 3), P(3, 6, 20) },
		{ "Small home 1 hall and stair", P(17.5, 7.5, 2.5), P(14, 10, 16) },
		{ "Small home 1 back garden", P(34, 6, 33), P(8, 6, 22) },
	} do
		table.insert(Residential.VIEWS, v)
	end
end
do -- apartment block A's: from the courtyard, the entrance, the lobby, flat A2's living room, the back
	local hb = frameOf(AP.ORIGIN)
	local F = AP.F
	for _, v in {
		{ "Apartments A from the courtyard", hb.P(44, 8, -48), hb.P(44, 17, 0) },
		{ "Apartments A entrance", hb.P(52, 6.5, -17), hb.P(44, 7, 0) },
		{ "Apartments A lobby", hb.P(44, F[1] + 5.5, 3), hb.P(44, F[2] + 6, 19) },
		{ "Flat A2 living room", hb.P(31, F[2] + 5.5, 13), hb.P(4, F[2] + 4, 5) },
		{ "Apartments A from Market Street", hb.P(30, 7, 50), hb.P(44, 16, 37) },
	} do
		table.insert(Residential.VIEWS, v)
	end
end
-- H6: the district from the Loop at Market Street (12ac), from just west of the Loop West's lanes
-- (their middle is x -583), looking east along Market Street with the three prototypes in view
table.insert(Residential.VIEWS, { "The district from the Loop at Market Street", V(-600, 12, -1040), V(-420, 8, -1040) })

do -- small homes 2 and 3 (the first colonial and cottage) from the crescent, as home 1's; the west side
	for _, n in { 2, 3 } do
		local sh = shHome(n)
		table.insert(Residential.VIEWS, { "Small home " .. n .. " from the crescent", shWorld(sh, 4, 7, -34), shWorld(sh, 16, 12, 6) })
	end
	table.insert(Residential.VIEWS, { "The crescent's west side", V(-492, 8, -1096), V(-540, 11, -1172) })
end

do -- apartment block B's: from the parking, the entrance, the lobby, flat B2's living room, the back
	local hb, F = frameOf(APB.ORIGIN), APB.F
	for _, v in {
		{ "Apartments B from the parking", hb.P(42.5, 8, -48), hb.P(42.5, 17, 0) },
		{ "Apartments B entrance", hb.P(50, 6.5, -17), hb.P(42.5, 7, 0) },
		{ "Apartments B lobby", hb.P(42.5, F[1] + 5.5, 3), hb.P(42.5, F[2] + 6, 21) },
		{ "Flat B2 living room", hb.P(30, F[2] + 5.5, 15), hb.P(4, F[2] + 4, 5) },
		{ "Apartments B from the Linear Park", hb.P(30, 7, 60), hb.P(42.5, 16, 42) },
	} do
		table.insert(Residential.VIEWS, v)
	end
end

return Residential
