--!nocheck
-- (World Development, 2026-12-22; redrawn 2026-12-24) Site 23, the Business District's offices: the
-- home of Julie's office cleaning gig (sweep, parking-lot trash, windows, pressure-wash the lot,
-- leaves). Julie approved site 23 for it on 2026-12-22 ("yes draw them but as we level up i want to
-- be able to wash all the windows 2 stories to sky scrapers. we try to make it happen"), and on
-- 2026-12-24 asked "will the offices be big enough to get inside and clean? or should we do 2
-- offices that are big enough to have cleaning jobs on floors 1 and 2?". Executive Development
-- recommended her two-office version, so the three 45 x 35 offices are redrawn as two of 70 x 50,
-- both floors open to players: an inside stair, hard floors to sweep on each floor, the windows as
-- before (the ground storey by pole, the upper by ladder later), the shared lot, the trees and the
-- green kept, at most 16 lights a building and none casting shadows.
-- Julie approved the offices on 2026-12-24 ("i approve the office buildings"). The sheets were then
-- brought in line with the builder (tools/westbridge-build/OfficePark.luau): the whole site 5
-- further north (Commerce Way was built 32 wide, its north sidewalk at z -791 to -786), the floors
-- at 0.8 and 13.2 (level with the sidewalks), the stair in 22 risers of 0.564 (the shared Stairs
-- builder allows 0.6 at most).
-- Planning only: nothing in the game reads this.
--   lune run tools/westbridge-plan/office-park
-- Writes docs/world/westbridge/36-office-park-plan.svg, 37-office-park-concept.svg and
-- 41-office-park-floor-plans.svg. Coordinates are studs, as in the greybox
-- (tools/westbridge-greybox/Build.luau): north is -Z, drawn up.

local fs = require("@lune/fs")

local C = {
	ink = "#1d1d1d", grey = "#555", light = "#8a8d92",
	asphalt = "#6f6f73", walk = "#c9ccd1", pavers = "#d8cdb4", lawn = "#6f9a4c", ground = "#86a85f",
	tree = "#4f8a3c", treeEdge = "#2f5226", trunk = "#6b5440", mulch = "#7a6248", hedge = "#4f7d3c",
	stone = "#ddd5c4", stoneDark = "#b9b09e", frame = "#3a3d42", glass = "#8fb3cc", glassDark = "#5f8aa8",
	frosted = "#d3e0e8", spandrel = "#cfc6b3", roof = "#8d8f93", canopy = "#2e3135", paint = "#f4f4ee",
	yellow = "#d6b03e", blue = "#2f6fb5", sky = "#eef3f6",
	car = { "#b8bcc2", "#3d4a5c", "#8a2f2f", "#e6e6e2", "#2f3a33", "#5a5f66" },
	reach = "#E07B00", person = "#2f5f8f", skin = "#c58c6c",
	-- the floors (all hard, for sweeping)
	fConcrete = "#e4e1da", fTile = "#ece6d8", fOak = "#dcc7a3", fWet = "#dbe5ea", fVinyl = "#e6dfcf",
	fWood = "#e9dcc2", fStore = "#d6d6d1", wall = "#4a4d52", glassWall = "#a9c8db", furniture = "#b9bcc1",
	furnitureEdge = "#7d8086", light = "#ffd27a",
}

local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function f1(n) return string.format("%.1f", n) end
-- a size as it's written on the drawings: 68.8, 6, 14.4
local function g(n)
	local str = string.format("%.1f", n)
	return (str:gsub("%.0$", ""))
end

----------------------------------------------------------------------------------------------------
-- The layout (studs)
----------------------------------------------------------------------------------------------------
-- Streets (the greybox's and what's built): Commerce Way's north sidewalk and Market Street's south
-- sidewalk, the Loop (east)'s asphalt (CommercePark.luau's LOOP_E, x 572 to 594)
local COMMERCE = { walk = { -791, -786 }, road = { -786, -754 }, south = { -754, -749 } } -- as built, 32 wide
local MARKET = { road = { -1051, -1029 }, walk = { -1029, -1024 } }
local LOOP = { 572, 594 }
local LOOP_WALK = { 566, 572 } -- new: a 6-wide sidewalk on the Loop's west side, as ask A's strip

-- The two offices: 70 x 50, two storeys, 26 high to the coping, mirror images either side of the
-- 15-wide walk between them. Each is drawn in its own terms: u along the building from that walk
-- (u 0) to its far end (u 70), v from the Commerce Way face (v 0) to the lot face (v 50).
local W, D = 70, 50
local OFFICES = {
	{ name = "A", x0 = 410, x1 = 480, side = -1, accent = "#3f6f8f" }, -- u runs west from x 480
	{ name = "B", x0 = 495, x1 = 565, side = 1, accent = "#8f6a3f" }, -- u runs east from x 495
}
local GAP = { 480, 495 }
local ZFRONT, ZBACK = -805, -855 -- the Commerce Way face (south) and the lot face (north)
local H = { floor1 = 0.8, floor2 = 13.2, coping = 26, glass1 = { 1, 10 }, glass2 = { 15, 23 }, landing = 7.0 }
local BAY = 5 -- piers every 5: 14 bays on the long faces, 10 on the ends
local function ox(o, u) return if o.side == -1 then o.x1 - u else o.x0 + u end
local function oz(v) return ZFRONT - v end
local function W4(o, u0, v0, u1, v1)
	local xa, xb, za, zb = ox(o, u0), ox(o, u1), oz(v0), oz(v1)
	return math.min(xa, xb), math.min(za, zb), math.max(xa, xb), math.max(za, zb)
end
local SECTION_U = 27 -- sheet 36's section: through office A's upper flight

-- Walks round every face (also the standing for a ladder or a lift, at least 6 wide)
local FRONT_WALK = { -805, -799 } -- z
local LAWN = { -799, -791 } -- the front lawn to Commerce Way's sidewalk
local BACK_WALK = { -863, -855 } -- z, the entrances' side
local WEST_WALK = { 404, 410 } -- x
local LAWN_PATH = { 485.5, 489.5 } -- x: Commerce Way's sidewalk to the walk between the offices

-- The lot: as drawn on 2026-12-22, moved 15 north for the deeper offices and 5 more with them. Rows of 9 x 15 stalls
-- either side of 13-wide aisles, an island with trees between the two halves, a drive at each end; a
-- marked walkway across it to the walk between the offices
local LOT = { x0 = 410, x1 = 566, z0 = -957, z1 = -863 }
local DRIVE_W, DRIVE_E = { 410, 423 }, { 553, 566 }
local ROWS = { { -878, -863 }, { -906, -891 }, { -929, -914 }, { -957, -942 } } -- A, B, C, D (z)
local AISLES = { { -891, -878 }, { -942, -929 } }
local ISLAND = { -914, -906 }
local STALL0, STALLW, STALLS = 423, 9, 13 -- 13 a row from x 423; the 8th is the walkway
local WALKWAY = 8
local ROW_END = { 540, 553 } -- each row's planted end island
local ACCESSIBLE = { 7, 9 } -- in row A, either side of the walkway
-- The green between the lot and Market Street, its walk, the trees (the same 17)
local GREEN = { x0 = 404, x1 = 566, z0 = -1024, z1 = -957 }
local TREES = {
	front = { { 418, -795 }, { 460, -795 }, { 515, -795 }, { 558, -795 } },
	island = { { 436, -910 }, { 458, -910 }, { 478, -910 }, { 503, -910 }, { 525, -910 } },
	rowEnds = { { 546.5, -870.5 }, { 546.5, -898.5 }, { 546.5, -921.5 }, { 546.5, -949.5 } },
	green = { { 440, -982 }, { 470, -1004 }, { 520, -990 }, { 550, -1008 } },
}
local LAMPS = { { 427, -910 }, { 447, -910 }, { 514, -910 }, { 549, -910 }, { 455, -861 }, { 520, -861 } }

-- the elevation looks south from the lot, so east is on the left
local function MX(x) return 400 + 572 - x end

local function stallX(i) return STALL0 + (i - 1) * STALLW end

----------------------------------------------------------------------------------------------------
-- Inside (office A's terms; office B is its mirror image)
----------------------------------------------------------------------------------------------------
-- The stair: a half-landing stair. The lower flight climbs from the ground corridor to a landing
-- across the stair's whole width at 7.0; the upper flight climbs back beside it to the upper
-- corridor. 11 steps a flight, 0.564 high and 1.16 deep (drawn first as 10 of 0.62, the Academy's
-- 0.625; the shared Stairs builder allows 0.6 at most).
local STAIR = {
	u0 = 15.4, u1 = 30.6, mid = { 22.8, 23.2 }, foot = 30.8, top = 42.4, back = 49.4,
	risers = 11, rise = (13.2 - 0.8) / 22, going = 1.16,
}
-- the walls are 0.6 outside, 0.4 inside (0.2 between the restrooms); rooms are inside sizes.
-- Agreed with Interior Design (2026-12-24): corridors 6; main aisles 6; 4 everywhere else a player
-- sweeps and 4 along the window walls, measured from where the chairs go (each desk and table spot
-- keeps 3 behind its edge for its chairs); entrances 6, room doors 4, 5 deep x the door's width plus
-- 1 each side kept clear inside (the store's outside it, in the lobby); nothing tall in front of
-- glass; nothing on the stair or within 5 of its foot or head; every room with a door has its own
-- light.
local GROUND = {
	rooms = {
		{ "Open office", 0.6, 0.6, 69.4, 24, C.fConcrete, "polished concrete" },
		{ "Corridor", 0.6, 24.4, 69.4, 30.4, C.fTile, "stone tiles" },
		{ "Lobby", 0.6, 30.4, 15, 49.4, C.fTile, "stone tiles" },
		{ "Lower flight", STAIR.u0, STAIR.foot, STAIR.mid[1], STAIR.top, C.fOak, "oak treads" },
		{ "Restroom", 31, 30.8, 40.5, 49.4, C.fWet, "tiles" },
		{ "Restroom", 40.7, 30.8, 50.2, 49.4, C.fWet, "tiles" },
		{ "Break room", 50.6, 30.8, 69.4, 49.4, C.fWet, "tiles" },
	},
	-- the cleaning store: under the landing and the upper flight (5.8 high or more)
	store = { { STAIR.u0, STAIR.top, STAIR.u1, STAIR.back }, { STAIR.mid[2], STAIR.foot, STAIR.u1, STAIR.top } },
	walls = {
		-- the open office's glass partition to the corridor, two 6-wide openings
		{ 0.6, 24, 8, 24.4, "glass" }, { 14, 24, 54, 24.4, "glass" }, { 60, 24, 69.4, 24.4, "glass" },
		-- the corridor's north wall: the lobby and the lower flight open onto it
		{ STAIR.mid[1], 30.4, 31.2, 30.8 }, { 35.2, 30.4, 45.5, 30.8 }, { 49.5, 30.4, 56.5, 30.8 }, { 60.5, 30.4, 69.4, 30.8 },
		-- the lobby | the stair (the store's door), the flights, the stair | the restrooms, between the restrooms, the break room
		{ 15, 30.4, 15.4, 44 }, { 15, 48, 15.4, 49.4 },
		{ STAIR.mid[1], STAIR.foot, STAIR.mid[2], STAIR.top },
		{ 30.6, 30.4, 31, 49.4 }, { 40.5, 30.8, 40.7, 49.4 }, { 50.2, 30.4, 50.6, 49.4 },
	},
	-- kept clear (dashed): 5 deep inside every door, the door's width plus 1 each side
	clear = {
		{ 7, 19, 15, 24 }, { 53, 19, 61, 24 }, -- the open office's two openings
		{ 6, 44.4, 14, 49.4 }, -- inside the entrance
		{ 0.6, 39.5, 5.6, 45.5 }, -- inside the side door
		{ 10, 43, 15, 49 }, -- outside the store's door, in the lobby
		{ 31, 30.8, 36.2, 35.8 }, { 44.5, 30.8, 50.2, 35.8 }, { 55.5, 30.8, 61.5, 35.8 }, -- restrooms, break room
		{ STAIR.u0, 25.4, STAIR.mid[1], 30.4 }, -- the stair's foot
	},
	-- each desk and table spot with its 3 for chairs (dotted)
	spots = {},
	furniture = {},
	lights = { { 13, 14 }, { 35, 14 }, { 57, 14 }, { 4.8, 34 }, { 38.3, 47 }, { 42.9, 47 }, { 61.4, 47.2 }, { 19, 44 } },
}
local UPPER = {
	rooms = {
		{ "Office 1", 0.6, 0.6, 17.5, 24, C.fWood, "wood-look vinyl" },
		{ "Office 2", 17.9, 0.6, 34.8, 24, C.fWood, "wood-look vinyl" },
		{ "Office 3", 35.2, 0.6, 52.1, 24, C.fWood, "wood-look vinyl" },
		{ "Office 4", 52.5, 0.6, 69.4, 24, C.fWood, "wood-look vinyl" },
		{ "Corridor", 0.6, 24.4, 69.4, 30.4, C.fTile, "stone tiles" },
		{ "Upper hall", 0.6, 30.4, 15, 49.4, C.fTile, "stone tiles" },
		{ "Upper flight", STAIR.mid[2], STAIR.foot, STAIR.u1, STAIR.top, C.fOak, "oak treads" },
		{ "Meeting room", 31, 30.8, 57, 49.4, C.fWood, "wood-look vinyl" },
		{ "Copy and supply room", 57.4, 30.8, 69.4, 49.4, C.fStore, "sealed concrete" },
	},
	walls = {
		-- the offices' front wall to the corridor, a 4-wide door each
		{ 0.6, 24, 7.05, 24.4 }, { 11.05, 24, 24.35, 24.4 }, { 28.35, 24, 41.65, 24.4 }, { 45.65, 24, 58.95, 24.4 }, { 62.95, 24, 69.4, 24.4 },
		{ 17.5, 0.6, 17.9, 24 }, { 34.8, 0.6, 35.2, 24 }, { 52.1, 0.6, 52.5, 24 },
		-- the corridor's north side: the hall open, a glass guard over the lower flight, the upper flight's head
		{ STAIR.u0, 30.4, STAIR.mid[2], 30.8, "glass" },
		{ 30.6, 30.4, 52.5, 30.8 }, { 56.5, 30.4, 61.5, 30.8 }, { 65.5, 30.4, 69.4, 30.8 },
		{ 15, 30.4, 15.4, 49.4, "glass" }, -- the hall looks onto the stair
		{ STAIR.mid[1], STAIR.foot, STAIR.mid[2], STAIR.top, "glass" }, -- the upper flight's guard
		{ 30.6, 30.4, 31, 49.4 }, { 57, 30.4, 57.4, 49.4 },
	},
	clear = {
		{ 6.05, 19, 12.05, 24 }, { 23.35, 19, 29.35, 24 }, { 40.65, 19, 46.65, 24 }, { 57.95, 19, 63.95, 24 },
		{ 51.5, 30.8, 57, 35.8 }, { 60.5, 30.8, 66.5, 35.8 },
		{ STAIR.mid[2], 25.4, STAIR.u1, 30.4 }, -- the stair's head
	},
	spots = {},
	furniture = {},
	lights = { { 9.05, 21.3 }, { 26.35, 21.3 }, { 43.65, 21.3 }, { 60.95, 21.3 }, { 35, 27.4 }, { 43.5, 47.4 }, { 63.4, 36.6 }, { 12.4, 46 } },
}

-- The furniture, only to show the walking room (Interior Design furnishes): { u0, v0, u1, v1, kind }
do
	local fg, sg = GROUND.furniture, GROUND.spots
	for _, pu in { 5, 21, 37, 53 } do
		-- a group of four desks back to back, a chair at each; the spot keeps 3 for the chairs
		for _, d in { { pu, 7.6 }, { pu + 5, 7.6 }, { pu, 10.2 }, { pu + 5, 10.2 } } do table.insert(fg, { d[1], d[2], d[1] + 5, d[2] + 2.6 }) end
		for _, cu in { pu + 1.7, pu + 6.7 } do
			table.insert(fg, { cu, 5.6, cu + 1.6, 7.2, "chair" })
			table.insert(fg, { cu, 13.2, cu + 1.6, 14.8, "chair" })
		end
		table.insert(sg, { pu, 4.6, pu + 10, 15.8 })
	end
	table.insert(fg, { 9, 33, 11, 40 }) -- the reception desk, facing both doors
	table.insert(fg, { 11.6, 35.7, 13.2, 37.3, "chair" })
	table.insert(sg, { 9, 33, 14, 40 })
	table.insert(fg, { 50.6, 33, 53.2, 45.4 }) -- the break room's counter on the inside wall: sink, fridge, coffee
	table.insert(fg, { 57.4, 38.8, 65.4, 42.4 }) -- its table for eight
	for _, cu in { 57.9, 59.9, 61.9, 63.9 } do
		table.insert(fg, { cu, 36.6, cu + 1.6, 38.2, "chair" })
		table.insert(fg, { cu, 43, cu + 1.6, 44.6, "chair" })
	end
	table.insert(sg, { 57.4, 35.8, 65.4, 45.4 })
	-- the restrooms: two stalls along the side wall, clear of the frosted glass; the sinks by the door
	table.insert(fg, { 31, 36.8, 36, 41.1, "stall" }); table.insert(fg, { 31, 41.1, 36, 45.4, "stall" })
	table.insert(fg, { 37.5, 30.8, 40.5, 32.8 })
	table.insert(fg, { 45.2, 36.8, 50.2, 41.1, "stall" }); table.insert(fg, { 45.2, 41.1, 50.2, 45.4, "stall" })
	table.insert(fg, { 40.7, 30.8, 43.7, 32.8 })
	-- the store: shelves on the inside wall, the mop sink, the cart's place (9 or more of headroom)
	table.insert(fg, { 29.4, 31, 30.6, 40 })
	table.insert(fg, { 23.2, 31, 25.2, 33 })
	table.insert(fg, { 24.6, 35, 27.6, 39, "cart" })

	local fu, su = UPPER.furniture, UPPER.spots
	for _, c in { 9.05, 26.35, 43.65, 60.95 } do
		table.insert(fu, { c - 2.5, 7.6, c + 2.5, 10.4 }) -- a desk facing the door
		table.insert(fu, { c - 0.8, 5.4, c + 0.8, 7, "chair" })
		table.insert(fu, { c - 2.3, 11, c - 0.7, 12.6, "chair" })
		table.insert(fu, { c + 0.7, 11, c + 2.3, 12.6, "chair" })
		table.insert(su, { c - 2.5, 4.6, c + 2.5, 13.4 })
	end
	-- a cabinet in each, on a partition (nothing tall in front of glass)
	for _, u0 in { 15.9, 17.9, 35.2, 52.5 } do table.insert(fu, { u0, 13, u0 + 1.6, 19 }) end
	table.insert(fu, { 38.5, 38.1, 48.5, 42.1 }) -- the meeting table for ten
	for _, cu in { 39.2, 41.2, 43.2, 45.2, 47.2 } do
		table.insert(fu, { cu - 0.8, 36.2, cu + 0.8, 37.8, "chair" })
		table.insert(fu, { cu - 0.8, 42.4, cu + 0.8, 44, "chair" })
	end
	table.insert(su, { 35.5, 35.1, 51.5, 45.1 })
	table.insert(fu, { 31, 37, 31.4, 43 }) -- its screen, on the stair's wall
	table.insert(fu, { 57.4, 30.8, 60.4, 33.8 }) -- the copier, in the inside corner
	table.insert(fu, { 57.4, 38, 59.4, 45.4 }) -- shelves on the partition
	table.insert(fu, { 66.5, 30.8, 69.4, 33.8, "hatch" }) -- the roof hatch, its fixed ladder on the corridor wall
	table.insert(fu, { 63.4, 38, 65.4, 42, "cart" }) -- the upstairs cart's place
	table.insert(fu, { 13, 34, 15, 42 }) -- low seats in the upper hall, by the stair's glass
end

-- Every bay of an office: glass, frosted or a door
local function bayKind(face, mid, storey)
	if storey == 1 then
		if face == "back" and mid > 5 and mid < 15 then return "door" end -- the entrance, two bays
		if face == "back" and mid > 15 and mid < 50 then return "frosted" end -- the store and the restrooms
		if face == "walk" and mid > 40 and mid < 45 then return "door" end -- the side door
	end
	return "glass"
end
local FACES = { { "front", W }, { "back", W }, { "walk", D }, { "end", D } }
local WINDOWS, FROSTED = 0, 0
for _, face in FACES do
	for b = 0, face[2] / BAY - 1 do
		for storey = 1, 2 do
			local k = bayKind(face[1], b * BAY + BAY / 2, storey)
			if k ~= "door" then WINDOWS += 1 end
			if k == "frosted" then FROSTED += 1 end
		end
	end
end

local function area(list)
	local a = 0
	for _, r in list do a += (r[4] - r[2]) * (r[5] - r[3]) end
	return a
end
local STORE_AREA = 0
for _, r in GROUND.store do STORE_AREA += (r[3] - r[1]) * (r[4] - r[2]) end

----------------------------------------------------------------------------------------------------
-- Drawing
----------------------------------------------------------------------------------------------------
local function sheet(w, h, title, sub)
	local s = { out = {} }
	function s.add(str) table.insert(s.out, str) end
	function s.text(x, y, str, size, extra)
		s.add(string.format('<text x="%s" y="%s" font-size="%s" %s>%s</text>', f1(x), f1(y), tostring(size or 12), extra or ('fill="' .. C.ink .. '"'), esc(str)))
	end
	function s.lines(x, y, list, size, gap, extra)
		for i, str in list do
			local bold = string.sub(str, 1, 1) == "#"
			s.text(x, y + (i - 1) * (gap or 16), bold and string.sub(str, 2) or str, size, bold and ('font-weight="700" fill="' .. C.ink .. '"') or extra)
		end
	end
	function s.write(path)
		local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="#ffffff"/>', w, h, w, h, w, h)
		local t = string.format('<text x="24" y="34" font-size="22" font-weight="800" fill="%s">%s</text><text x="24" y="56" font-size="13" fill="%s">%s</text>', C.ink, esc(title), C.grey, esc(sub))
		fs.writeFile(path, head .. t .. table.concat(s.out, "\n") .. "</svg>")
		print(path)
	end
	return s
end

-- a view: world (a, b) to the page; flipB draws b upward (elevations and sections)
local function view(s, ox_, oy_, a0, b0, k, flipB)
	local v = { k = k }
	function v.px(a) return ox_ + (a - a0) * k end
	function v.py(b) return if flipB then oy_ - (b - b0) * k else oy_ + (b - b0) * k end
	function v.rect(xa, za, xb, zb, fill, extra)
		local x, y = math.min(v.px(xa), v.px(xb)), math.min(v.py(za), v.py(zb))
		s.add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s" %s/>', f1(x), f1(y), f1(math.abs(v.px(xb) - v.px(xa))), f1(math.abs(v.py(zb) - v.py(za))), fill, extra or ""))
	end
	function v.circle(a, b, r, fill, extra)
		s.add(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" %s/>', f1(v.px(a)), f1(v.py(b)), f1(r * k), fill, extra or ""))
	end
	function v.ellipse(a, b, ra, rb, fill, extra)
		s.add(string.format('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" %s/>', f1(v.px(a)), f1(v.py(b)), f1(ra * k), f1(rb * k), fill, extra or ""))
	end
	function v.line(pts, stroke, w, extra)
		local t = {}
		for _, p in pts do table.insert(t, f1(v.px(p[1])) .. "," .. f1(v.py(p[2]))) end
		s.add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="round" %s/>', table.concat(t, " "), stroke, f1(w), extra or ""))
	end
	function v.poly(pts, fill, extra)
		local t = {}
		for _, p in pts do table.insert(t, f1(v.px(p[1])) .. "," .. f1(v.py(p[2]))) end
		s.add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
	end
	function v.label(a, b, str, size, extra)
		local look = extra or ('fill="' .. C.ink .. '"')
		local halo = if string.find(look, "stroke=", 1, true) then 'stroke-width="3" paint-order="stroke"' else 'stroke="#ffffff" stroke-width="3" paint-order="stroke"'
		s.add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" %s %s>%s</text>', f1(v.px(a)), f1(v.py(b)), tostring(size or 11), halo, look, esc(str)))
	end
	function v.dim(a0_, b0_, a1, b1, str, size, off)
		v.line({ { a0_, b0_ }, { a1, b1 } }, C.grey, 1.2)
		for _, p in { { a0_, b0_ }, { a1, b1 } } do v.circle(p[1], p[2], 0.35 * 3.5 / k, C.grey) end
		v.label((a0_ + a1) / 2 + (off and off[1] or 0), (b0_ + b1) / 2 + (off and off[2] or 0), str, size or 10, 'fill="' .. C.grey .. '" font-weight="700"')
	end
	return v
end

local function panel(s, x, y, w, h, title)
	s.add(string.format('<rect x="%d" y="%d" width="%d" height="%d" fill="#ffffff" stroke="#c9ccd1" stroke-width="1.5" rx="6"/>', x, y, w, h))
	if title then s.text(x + 14, y + 24, title, 15, 'font-weight="700" fill="' .. C.ink .. '"') end
end

local function tree(v, x, z, r)
	v.circle(x, z, r, C.tree, 'fill-opacity="0.8" stroke="' .. C.treeEdge .. '" stroke-width="1"')
	v.circle(x, z, 0.6, C.trunk)
end

-- A car seen from above, 6.5 x 13, nosing toward `dir` (+1: +z, -1: -z)
local function carTop(v, x, z, dir, col)
	v.rect(x - 3.2, z - 6.5, x + 3.2, z + 6.5, col, 'rx="1.6" stroke="#222" stroke-width="0.6"')
	local wz = z + dir * 2.8
	v.rect(x - 2.6, wz - 1.4, x + 2.6, wz + 1.4, "#2b3440", 'rx="0.6"')
end

----------------------------------------------------------------------------------------------------
-- Sheet 36: the plan and the section
----------------------------------------------------------------------------------------------------
local function plan(s, ox_, oy_, k)
	local x0, z0, x1, z1 = 392, -1052, 600, -749
	local v = view(s, ox_, oy_, x0, z0, k, false)
	v.rect(x0, z0, x1, z1, C.ground)
	-- streets
	v.rect(x0, MARKET.road[1], x1, MARKET.road[2], C.asphalt)
	v.label(470, (z0 + MARKET.road[2]) / 2, "Market Street", 11, 'fill="#ffffff" stroke="' .. C.asphalt .. '"')
	v.rect(x0, MARKET.walk[1], LOOP[1], MARKET.walk[2], C.walk)
	v.rect(x0, COMMERCE.road[1], x1, z1, C.asphalt)
	v.label(470, (COMMERCE.road[1] + z1) / 2, "Commerce Way", 11, 'fill="#ffffff" stroke="' .. C.asphalt .. '"')
	v.rect(x0, COMMERCE.walk[1], LOOP[1], COMMERCE.walk[2], C.walk)
	v.rect(x0, COMMERCE.south[1], x1, COMMERCE.south[2], C.walk)
	v.rect(LOOP[1], MARKET.road[2], LOOP[2], COMMERCE.road[1], C.asphalt)
	v.label((LOOP[1] + LOOP[2]) / 2, -960, "Westbridge Loop", 11, 'fill="#ffffff" stroke="' .. C.asphalt .. '" transform="rotate(-90 ' .. f1(v.px((LOOP[1] + LOOP[2]) / 2)) .. " " .. f1(v.py(-960)) .. ')"')
	v.rect(LOOP_WALK[1], MARKET.walk[2], LOOP_WALK[2], COMMERCE.walk[1], C.walk, 'stroke="' .. C.reach .. '" stroke-width="1.2" stroke-dasharray="5 3"')
	v.label(398, -905, "site 22 (small business premises)", 9, 'fill="' .. C.grey .. '" transform="rotate(-90 ' .. f1(v.px(398)) .. " " .. f1(v.py(-905)) .. ')"')

	-- the green, its walk and trees
	v.rect(GREEN.x0, GREEN.z0, GREEN.x1, GREEN.z1, C.lawn)
	v.rect(486, GREEN.z0, 495, GREEN.z1, C.pavers)
	-- the front lawn, its path to the walk between the offices, the walks round the offices (the
	-- ladder and lift standing, hatched)
	v.rect(WEST_WALK[1], LAWN[1], GREEN.x1, LAWN[2], C.lawn)
	v.rect(LAWN_PATH[1], LAWN[1], LAWN_PATH[2], LAWN[2], C.pavers)
	s.add('<defs><pattern id="standing" width="6" height="6" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="6" height="6" fill="' .. C.pavers .. '"/><line x1="0" y1="0" x2="0" y2="6" stroke="' .. C.reach .. '" stroke-width="1.2" stroke-opacity="0.55"/></pattern></defs>')
	local hatch = "url(#standing)"
	v.rect(WEST_WALK[1], FRONT_WALK[1], GREEN.x1, FRONT_WALK[2], hatch)
	v.rect(WEST_WALK[1], BACK_WALK[1], GREEN.x1, BACK_WALK[2], hatch)
	v.rect(WEST_WALK[1], BACK_WALK[1], WEST_WALK[2], FRONT_WALK[2], hatch)
	v.rect(GAP[1], BACK_WALK[1], GAP[2], FRONT_WALK[2], hatch)
	v.rect(565, BACK_WALK[1], 566, FRONT_WALK[2], hatch)

	-- the lot
	v.rect(LOT.x0, LOT.z0, LOT.x1, LOT.z1, C.asphalt)
	v.rect(DRIVE_W[1], GREEN.z0, DRIVE_W[2], LOT.z0, C.asphalt) -- the way in from Market Street
	v.rect(LOT.x1, AISLES[2][1], LOOP[1], AISLES[2][2], C.asphalt) -- the way in from the Loop
	v.rect(DRIVE_W[1], MARKET.walk[1], DRIVE_W[2], MARKET.walk[2], C.walk, 'stroke="' .. C.paint .. '" stroke-width="1" stroke-dasharray="3 2"')
	v.rect(LOOP_WALK[1], AISLES[2][1], LOOP_WALK[2], AISLES[2][2], C.walk, 'stroke="' .. C.paint .. '" stroke-width="1" stroke-dasharray="3 2"')
	v.rect(STALL0, ISLAND[1], ROW_END[2], ISLAND[2], C.lawn, 'stroke="#ffffff" stroke-width="1"')
	local cars = 0
	for r, row in ROWS do
		v.rect(ROW_END[1], row[1], ROW_END[2], row[2], C.lawn, 'stroke="#ffffff" stroke-width="1"')
		local nose = if r % 2 == 1 then 1 else -1 -- rows A and C nose south, B and D north
		for i = 1, STALLS do
			local xa = stallX(i)
			if i == WALKWAY then
				-- the marked walkway across the row
				for zz = row[1] + 1, row[2] - 2, 3 do v.rect(xa + 1, zz, xa + STALLW - 1, zz + 1.4, C.paint) end
			else
				v.line({ { xa, row[1] }, { xa, row[2] } }, C.paint, 1)
				v.line({ { xa + STALLW, row[1] }, { xa + STALLW, row[2] } }, C.paint, 1)
				if r == 1 and (i == ACCESSIBLE[1] or i == ACCESSIBLE[2]) then
					v.rect(xa + 0.3, row[1] + 0.3, xa + STALLW - 0.3, row[2] - 0.3, C.blue)
					v.label(xa + STALLW / 2, (row[1] + row[2]) / 2, "♿", 11, 'fill="#ffffff" stroke="' .. C.blue .. '"')
				elseif (i * 3 + r * 5) % 4 ~= 0 then
					carTop(v, xa + STALLW / 2, (row[1] + row[2]) / 2, nose, C.car[(i + r) % #C.car + 1])
					cars += 1
				end
			end
		end
	end
	for _, a in AISLES do
		local xa = stallX(WALKWAY)
		for xx = xa + 1, xa + STALLW - 2, 2.2 do v.rect(xx, a[1] + 0.5, xx + 1.1, a[2] - 0.5, C.paint) end
	end
	local xa = stallX(WALKWAY)
	v.rect(xa, ISLAND[1], xa + STALLW, ISLAND[2], C.pavers)
	v.label((DRIVE_W[1] + DRIVE_W[2]) / 2, -985, "IN / OUT", 9, 'fill="#ffffff" stroke="' .. C.asphalt .. '" transform="rotate(-90 ' .. f1(v.px((DRIVE_W[1] + DRIVE_W[2]) / 2)) .. " " .. f1(v.py(-985)) .. ')"')

	-- the offices
	for _, o in OFFICES do
		v.rect(o.x0, ZBACK, o.x1, ZFRONT, C.roof, 'stroke="' .. C.frame .. '" stroke-width="1.5"')
		v.rect(o.x0 + 0.6, ZBACK + 0.6, o.x1 - 0.6, ZFRONT - 0.6, "#a3a5a9")
		-- glass all round (the ground storey and the upper storey line up)
		for _, e in { { o.x0, ZBACK, o.x1, ZBACK + 0.6 }, { o.x0, ZFRONT - 0.6, o.x1, ZFRONT }, { o.x0, ZBACK, o.x0 + 0.6, ZFRONT }, { o.x1 - 0.6, ZBACK, o.x1, ZFRONT } } do
			v.rect(e[1], e[2], e[3], e[4], C.glassDark)
		end
		local a, b, c, d = W4(o, 4, 50, 16, 54)
		v.rect(a, b, c, d, C.canopy) -- the entrance canopy on the lot side
		a, b, c, d = W4(o, 0, 39.5, -1.5, 45.5)
		v.rect(a, b, c, d, C.canopy) -- the side door's canopy, on the walk between the offices
		a, b, c, d = W4(o, 65.4, 45.4, 69.4, 49.4)
		v.rect(a, b, c, d, "#6f7277") -- the roof hatch and its ladder
		a, b, c, d = W4(o, 30, 8, 42, 16)
		v.rect(a, b, c, d, "#9a9ca0", 'stroke="#6f7277" stroke-width="1"') -- the plant on the roof
		local cx = (o.x0 + o.x1) / 2
		v.label(cx, (ZBACK + ZFRONT) / 2 - 7, "Office " .. o.name, 14, 'fill="#ffffff" stroke="#333" font-weight="700"')
		v.label(cx, (ZBACK + ZFRONT) / 2 - 1, "70 × 50 · 2 storeys · 26 high", 9, 'fill="#ffffff" stroke="#333"')
		v.label(cx, (ZBACK + ZFRONT) / 2 + 4, "both floors open to players", 9, 'fill="#ffffff" stroke="#333"')
		a = ox(o, 10)
		v.label(a, ZBACK - 6.3, "entrance", 8, 'fill="#ffffff" stroke="#333"')
	end
	-- the section line through office A's stair
	local sx = ox(OFFICES[1], SECTION_U)
	v.line({ { sx, BACK_WALK[1] - 2 }, { sx, FRONT_WALK[2] + 1 } }, C.reach, 1.6, 'stroke-dasharray="7 4"')
	for _, zz in { BACK_WALK[1] - 2, FRONT_WALK[2] + 1 } do
		v.poly({ { sx, zz - 1.4 }, { sx + 4, zz }, { sx, zz + 1.4 } }, C.reach)
	end
	v.label(sx - 6, FRONT_WALK[2] + 4, "section", 8, 'fill="' .. C.reach .. '" font-weight="700"')

	-- trees and lamps
	for _, group in { TREES.front, TREES.island, TREES.rowEnds, TREES.green } do
		for _, t in group do tree(v, t[1], t[2], group == TREES.front and 3.6 or 5) end
	end
	for _, l in LAMPS do v.circle(l[1], l[2], 0.9, "#ffd27a", 'stroke="#2b2b2b" stroke-width="1.2"') end

	-- labels and dimensions
	v.label(470, -1012, "the green: kept, with its 4 trees", 10, 'fill="#ffffff" stroke="#3d5f2c"')
	v.dim(LOT.x0, LOT.z0 - 4, LOT.x1, LOT.z0 - 4, "the lot: 48 spaces (2 accessible), moved 20 north", 10, { 0, -2.2 })
	v.label((LOOP_WALK[1] + LOOP_WALK[2]) / 2, -1000, "new sidewalk", 8, 'fill="' .. C.reach .. '" font-weight="700" transform="rotate(-90 ' .. f1(v.px((LOOP_WALK[1] + LOOP_WALK[2]) / 2)) .. " " .. f1(v.py(-1000)) .. ')"')
	v.label(440, (LAWN[1] + LAWN[2]) / 2, "front lawn: 4 trees", 8, 'fill="#ffffff" stroke="#3d5f2c"')
	v.label((GAP[1] + GAP[2]) / 2, -830, "walk 15", 8, 'fill="#ffffff" stroke="#6b5a3a" transform="rotate(-90 ' .. f1(v.px((GAP[1] + GAP[2]) / 2)) .. " " .. f1(v.py(-830)) .. ')"')
	-- north arrow, scale bar
	s.add(string.format('<g transform="translate(%s,%s)"><circle r="22" cy="2" fill="#ffffff" fill-opacity="0.85"/><polygon points="0,-16 7,5 0,0 -7,5" fill="#222"/><text y="18" font-size="12" font-weight="700" text-anchor="middle">N</text></g>', f1(v.px(x1) - 22), f1(v.py(z0) + 46)))
	s.add(string.format('<g transform="translate(%s,%s)"><rect x="-6" y="-18" width="%s" height="30" fill="#ffffff" fill-opacity="0.85" rx="4"/><rect width="%s" height="6" fill="#fff" stroke="#222"/><rect width="%s" height="6" fill="#222"/><text x="%s" y="-4" font-size="11" text-anchor="end">20 studs</text></g>', f1(v.px(x0) + 12), f1(v.py(z1) - 16), f1(20 * k + 12), f1(20 * k), f1(10 * k), f1(20 * k)))
	return cars
end

-- A person (5 tall) standing at (a, y0) in an elevation or section, an arm up to `reach`
local function person(v, a, y0, reach, dir)
	dir = dir or 1
	v.rect(a - 0.55, y0, a + 0.55, y0 + 3.9, C.person)
	v.circle(a, y0 + 4.5, 0.55, C.skin)
	if reach then
		v.line({ { a + dir * 0.3, y0 + 3.6 }, { a + dir * 0.9, reach } }, C.skin, 2)
		v.rect(a + dir * 0.5, reach - 0.15, a + dir * 1.6, reach + 0.25, C.frame)
	end
end

-- A person sweeping: a broom held down and ahead
local function sweeper(v, a, y0, dir)
	person(v, a, y0, nil, dir)
	v.line({ { a + dir * 0.2, y0 + 3.2 }, { a + dir * 2.2, y0 + 0.4 } }, "#8a6a3a", 1.6)
	v.rect(a + dir * 2.2 - 0.6, y0, a + dir * 2.2 + 0.6, y0 + 0.5, "#c9a060")
end

-- A cleaning cart, 4 long and 3.4 high, seen from the side
local function cart(v, a, y0)
	v.rect(a - 2, y0 + 0.6, a + 2, y0 + 3.4, "#3f7f9f", 'stroke="#22323c" stroke-width="0.8"')
	v.rect(a - 1.6, y0 + 3.4, a + 1.6, y0 + 4.2, "#e0c040")
	for _, w in { a - 1.4, a + 1.4 } do v.circle(w, y0 + 0.35, 0.35, "#222") end
end

-- The upper flight's profile in a section along v: { v, y } from the landing up to the corridor
local function flightProfile()
	local pts = { { STAIR.top, H.landing } }
	for i = 1, STAIR.risers do
		local vv = STAIR.top - (i - 1) * STAIR.going
		local y = H.landing + i * STAIR.rise
		table.insert(pts, { vv, y })
		table.insert(pts, { vv - STAIR.going, y })
	end
	return pts
end
local function lowerProfile()
	local pts = { { STAIR.foot, H.floor1 } }
	for i = 1, STAIR.risers do
		local vv = STAIR.foot + (i - 1) * STAIR.going
		local y = H.floor1 + i * STAIR.rise
		table.insert(pts, { vv, y })
		table.insert(pts, { vv + STAIR.going, y })
	end
	return pts
end

-- The section through office A's upper flight (u 27), looking east: the lot's row A to Commerce Way's
-- sidewalk. Drawn with z running left (north) to right (south).
local function section(s, ox_, oy_, k)
	local z0, z1 = -881, -787
	local v = view(s, ox_, oy_, z0, 0, k, true)
	local function Z(vv) return ZFRONT - vv end
	v.rect(z0, 0, z1, 32, C.sky)
	v.rect(z0, -1, z1, 0, "#8a7356")
	v.rect(COMMERCE.walk[1], 0, z1, 0.8, C.walk)
	v.rect(LAWN[1], 0, LAWN[2], 0.3, C.lawn)
	v.rect(FRONT_WALK[1], 0, FRONT_WALK[2], 0.32, C.pavers)
	v.rect(BACK_WALK[1], 0, BACK_WALK[2], 0.32, C.pavers)
	v.rect(z0, 0, ROWS[1][2], 0.2, C.asphalt)
	-- the office: the shell, the rooms inside, the slabs
	v.rect(ZBACK, 0, ZFRONT, H.coping, C.stone, 'stroke="' .. C.frame .. '" stroke-width="1"')
	v.rect(Z(49.4), H.floor1, Z(0.6), H.coping - 0.6, "#f6f3ec")
	v.rect(Z(30.8), H.floor2 - 0.6, Z(0.6), H.floor2, C.stoneDark) -- the upper floor
	v.rect(ZBACK, H.coping - 0.6, ZFRONT, H.coping, C.stoneDark) -- the roof
	v.rect(ZBACK, 0, ZFRONT, H.floor1, C.stoneDark)
	-- partitions: the open office's glass, the corridor's wall; upstairs the offices' wall (its door cut)
	v.rect(Z(24), H.floor1, Z(24.4), H.floor2 - 0.6, C.glassWall)
	v.rect(Z(24), H.floor2, Z(24.4), H.coping - 0.6, C.wall)
	v.rect(Z(24) + 0.01, H.floor2, Z(24.4) - 0.01, H.floor2 + 8, "#f6f3ec")
	v.rect(Z(30.4), H.floor1, Z(30.8), H.floor2 - 0.6, C.wall)
	-- the stair: the store under the landing and the upper flight, the landing, the upper flight (cut)
	v.poly({ { Z(30.8), H.floor1 }, { Z(30.8), H.floor2 - 0.6 }, { Z(STAIR.top), H.landing - 0.4 }, { Z(STAIR.back), H.landing - 0.4 }, { Z(STAIR.back), H.floor1 } }, C.fStore)
	v.label(Z(40.5), 3.6, "cleaning store", 8, 'fill="' .. C.grey .. '"')
	v.rect(Z(STAIR.top), H.landing - 0.4, Z(STAIR.back), H.landing, C.fOak, 'stroke="#8a6a3a" stroke-width="0.8"')
	local pts = {}
	for _, p in flightProfile() do table.insert(pts, { Z(p[1]), p[2] }) end
	table.insert(pts, { Z(30.8), H.floor2 - 0.6 })
	table.insert(pts, { Z(STAIR.top), H.landing - 0.4 })
	v.poly(pts, C.fOak, 'stroke="#8a6a3a" stroke-width="0.8"')
	-- its glass guard, 3.5 above the pitch
	v.poly({ { Z(STAIR.top), H.landing + 3.5 }, { Z(30.8), H.floor2 + 3.5 }, { Z(30.8), H.floor2 }, { Z(STAIR.top), H.landing } }, C.glassWall, 'fill-opacity="0.45"')
	v.line({ { Z(STAIR.top), H.landing + 3.5 }, { Z(30.8), H.floor2 + 3.5 } }, C.frame, 1.2)
	-- the glass each storey: the Commerce Way face, and the lot face (frosted on the ground here)
	for _, z in { ZBACK, ZFRONT - 0.6 } do
		v.rect(z, H.glass1[1], z + 0.6, H.glass1[2], if z == ZBACK then C.frosted else C.glass)
		v.rect(z, H.glass2[1], z + 0.6, H.glass2[2], C.glass)
	end
	-- the rooms' names
	v.label(Z(12), 11.2, "open office", 9, 'fill="' .. C.grey .. '"')
	v.label(Z(12), 24, "office 2", 9, 'fill="' .. C.grey .. '"')
	v.label(Z(27.4), 11.2, "corridor", 8, 'fill="' .. C.grey .. '"')
	v.label(Z(27.4), 24, "corridor", 8, 'fill="' .. C.grey .. '"')
	v.label(Z(44), 20, "the stair", 9, 'fill="' .. C.grey .. '"')
	-- players: sweeping both floors and the stair; the pole on the front walk; a ladder on the back
	-- walk at the upper glass (two bays from the entrance, so no canopy is in the way)
	sweeper(v, Z(12), H.floor1, 1)
	sweeper(v, Z(14), H.floor2, 1)
	sweeper(v, Z(36.6), H.landing + STAIR.rise * 5, -1)
	person(v, ZFRONT + 1.6, 0.32, 9.6, -1)
	local foot, top = ZBACK - 5, ZBACK - 0.3
	for _, dz in { 0, 1.0 } do v.line({ { foot + dz, 0.32 }, { top + dz * 0.2, 23.5 } }, "#9a9a9a", 2) end
	for y = 1.5, 23, 1.5 do
		local zz = foot + (top - foot) * (y - 0.32) / (23.5 - 0.32)
		v.line({ { zz, y }, { zz + 0.9, y } }, "#9a9a9a", 1.2)
	end
	local fz = foot + (top - foot) * (13 - 0.32) / (23.5 - 0.32)
	person(v, fz - 0.9, 13, 21.5, 1)
	-- dimensions, on the lot side
	local function hdim(y0, y1, str)
		local z = -877
		v.line({ { z, y0 }, { z, y1 } }, C.reach, 1.4)
		for _, y in { y0, y1 } do v.line({ { z - 0.6, y }, { BACK_WALK[1] - 0.5, y } }, C.reach, 0.8, 'stroke-dasharray="3 3" stroke-opacity="0.7"') end
		s.text(v.px(z) + 6, v.py((y0 + y1) / 2) + 4, str, 10, 'fill="' .. C.reach .. '" font-weight="700"')
	end
	hdim(H.glass1[1], H.glass1[2], "ground glass 1–10: the pole, from the walk")
	hdim(H.glass2[1], H.glass2[2], "upper glass 15–23: from a ladder")
	v.dim(ZBACK, 28.5, ZFRONT, 28.5, "50 deep · 26 high to the coping · floors at 0.8 and 13.2", 9, { 0, 1.2 })
	v.label((BACK_WALK[1] + BACK_WALK[2]) / 2, -2.6, "back walk 8", 9, 'fill="' .. C.grey .. '"')
	v.label((FRONT_WALK[1] + FRONT_WALK[2]) / 2, -2.6, "front walk 6", 9, 'fill="' .. C.grey .. '"')
	v.label((LAWN[1] + LAWN[2]) / 2, -2.6, "lawn", 9, 'fill="' .. C.grey .. '"')
	v.label((ROWS[1][1] + ROWS[1][2]) / 2 - 3, -2.6, "the lot", 9, 'fill="' .. C.grey .. '"')
	v.label(-867, 30.4, "north (the lot)", 9, 'fill="' .. C.grey .. '"')
	v.label(-795, 30.4, "south (Commerce Way)", 9, 'fill="' .. C.grey .. '"')
end

local s = sheet(1640, 1200, "36 · The offices on site 23: the plan (approved 2026-12-24)",
	"Two larger two-storey offices round the same shared lot, both floors open to players for cleaning jobs. Approved by Julie; drawn as the builder places them (5 further north, floors at 0.8 and 13.2). Not built yet.")
panel(s, 24, 72, 790, 1112, "The plan")
local cars = plan(s, 40, 108, 3.55)
panel(s, 830, 72, 786, 430, "Section through office A's stair, looking east")
section(s, 846, 446, 8.0)
panel(s, 830, 518, 786, 666, "What each office has")
s.lines(846, 562, {
	"#Two offices, both floors open to players (Julie, 2026-12-24)",
	"• Each 70 × 50 (was 45 × 35), two storeys, floors at 0.8 and 13.2, 26 high to the coping; mirror images",
	"  either side of a 15-wide walk. They take the room the third office freed, and 15 more in depth.",
	string.format("• About %d square studs of hard floor to sweep downstairs and %d upstairs (sheet 41).", math.floor(area(GROUND.rooms) / 10 + 0.5) * 10, math.floor(area(UPPER.rooms) / 10 + 0.5) * 10),
	"• Ground: lobby, open office, corridor, break room, two restrooms, a cleaning store under the stair.",
	"  Upper: four offices, a meeting room, a copy and supply room, the upper hall. A stair inside.",
	"#Windows: every one washable as players level up",
	string.format("• 48 bays a storey (14 on each long face, 10 on each end) between stone piers 5 apart, two panes each;"),
	string.format("  3 are doors. %d windows a building, all regular (%d frosted, behind the store and restrooms).", WINDOWS, FROSTED),
	"• Ground storey, glass 1 to 10 high: the pole, from the walk. Upper, 15 to 23: from a ladder later.",
	"• A paved walk at least 6 wide on every face (hatched): front 6, back 8, the walk between the offices",
	"  15, the west walk 6, the Loop's new sidewalk on the east. T&L's 12 × 12 lift stands still fit.",
	"• A roof hatch with a fixed ladder in each copy and supply room.",
	"#The parking lot, the trees and the green: kept",
	string.format("• The same 48 spaces, 2 accessible by the walkway (drawn with %d cars), moved 20 north.", cars),
	"• In from Market Street (through the green) and from the Loop; 6 lot lamps, no shadows.",
	"• The same 17 library trees: 5 on the island, 4 at the rows' ends, 4 on the front lawn, 4 on the green.",
	"• The green keeps 67 of its 87 depth, its walk and its 4 trees.",
	"#Inside: walking room agreed with Interior Design; 16 lights a building, none casting shadows",
	"#Gameplay places the task spots; T&L the equipment; Interior Design furnishes.",
}, 12, 20, 'fill="' .. C.ink .. '"')
s.write("docs/world/westbridge/36-office-park-plan.svg")

----------------------------------------------------------------------------------------------------
-- Sheet 37: the concept (the lot side, and one bay close up)
----------------------------------------------------------------------------------------------------
-- An office's lot-side face (north), drawn as an elevation looking south (east on the left): piers
-- every 5, the glass, the spandrel band, the coping, the canopy
local function facade(v, o)
	local X = MX
	v.rect(X(o.x0), 0, X(o.x1), H.coping, C.stone, 'stroke="' .. C.frame .. '" stroke-width="1"')
	for b = 0, W / BAY - 1 do
		local a0, a1 = o.x0 + b * BAY + 0.5, o.x0 + (b + 1) * BAY - 0.5
		local mid = (a0 + a1) / 2
		local um = if o.side == -1 then o.x1 - mid else mid - o.x0
		for storey, gl in { H.glass1, H.glass2 } do
			local kind = bayKind("back", um, storey)
			if kind == "door" then
				v.rect(X(a1), 0.3, X(a0), 9.6, C.glassDark, 'stroke="' .. C.frame .. '" stroke-width="1.2"')
			else
				v.rect(X(a1), gl[1], X(a0), gl[2], kind == "frosted" and C.frosted or C.glass, 'stroke="' .. C.frame .. '" stroke-width="1.2"')
				v.line({ { X((a0 + a1) / 2), gl[1] }, { X((a0 + a1) / 2), gl[2] } }, C.frame, 0.8)
				if kind ~= "frosted" then
					v.poly({ { X(a1) + 0.6, gl[2] - 0.6 }, { X(a1) + 2.2, gl[2] - 0.6 }, { X(a1) + 0.6, gl[1] + 3 } }, "#ffffff", 'fill-opacity="0.35"')
				end
			end
		end
	end
	v.rect(X(o.x0), 10.2, X(o.x1), 14.8, C.spandrel)
	v.rect(X(o.x0) + 0.3, H.coping - 0.6, X(o.x1) - 0.3, H.coping, C.stoneDark)
	local e0, e1 = ox(o, 4), ox(o, 16)
	v.rect(X(e0), 10.4, X(e1), 11.2, C.canopy)
	v.rect(X(e0), 11.2, X(e1), 12.4, o.accent)
	v.label(X((e0 + e1) / 2), 11.8, "OFFICE " .. o.name, 9, 'fill="#ffffff" font-weight="700" stroke="' .. o.accent .. '"')
	-- the double door in the entrance's glass
	local c = ox(o, 10)
	v.rect(X(c - 3), 0.3, X(c + 3), 8.6, "#4d7894", 'stroke="' .. C.frame .. '" stroke-width="1.4"')
	v.line({ { X(c), 0.3 }, { X(c), 8.6 } }, C.frame, 1.2)
	-- the accent pier at the entrance
	local p = ox(o, 15.3)
	v.rect(X(p - 0.3), 0, X(p + 0.3), H.coping - 0.6, o.accent)
end

local function carSide(v, a, col)
	v.rect(a - 6.5, 0.9, a + 6.5, 3.6, col, 'rx="1.2" stroke="#222" stroke-width="0.6"')
	v.poly({ { a - 3.8, 3.6 }, { a - 2.4, 5.6 }, { a + 2.8, 5.6 }, { a + 4.4, 3.6 } }, col, 'stroke="#222" stroke-width="0.6"')
	v.poly({ { a - 3.2, 3.7 }, { a - 2.1, 5.3 }, { a + 2.5, 5.3 }, { a + 3.8, 3.7 } }, "#3a4656")
	for _, w in { a - 4.2, a + 4.2 } do v.circle(w, 1.0, 1.0, "#222") end
end

local function elevationTree(v, a, h, w)
	v.rect(a - 0.4, 0, a + 0.4, h * 0.42, C.trunk)
	v.ellipse(a, h * 0.66, w / 2, h * 0.34, C.tree, 'fill-opacity="0.88" stroke="' .. C.treeEdge .. '" stroke-width="1"')
end

local POLE_X, LADDER_X = 427, 535 -- the break room's glass at office A; the meeting room's at office B

local function concept(s, ox_, oy_, k)
	-- looking south from the lot at the two lot-side faces: east (office B) on the left
	local a0, a1 = 400, 572
	local v = view(s, ox_, oy_, a0, 0, k, true)
	local X = MX
	v.rect(a0, 0, a1, 36, C.sky)
	v.rect(a0, -1.2, a1, 0, "#6f6f73")
	v.rect(a0, 0, a1, 0.32, C.pavers)
	for _, o in OFFICES do facade(v, o) end
	-- a few of row A's cars in front (none in the accessible stalls by the walkway)
	for i, x in { 436.5, 445.5, 517.5, 526.5 } do carSide(v, X(x), C.car[i % #C.car + 1]) end
	-- the gig, early and late: a player washing ground glass with the pole at office A; a player on a
	-- ladder at office B's upper glass
	person(v, X(POLE_X), 0.32, 9.4)
	local lx = X(LADDER_X)
	for _, r in { lx - 0.6, lx + 0.6 } do v.line({ { r, 0.32 }, { r, 23.5 } }, "#9a9a9a", 2) end
	for y = 1.5, 23, 1.5 do v.line({ { lx - 0.6, y }, { lx + 0.6, y } }, "#9a9a9a", 1.2) end
	person(v, lx, 13, 21.6)
	v.label(X(LADDER_X), 30.6, "later: the upper storey from a ladder", 11, 'fill="' .. C.reach .. '" font-weight="700"')
	v.label(X(POLE_X), -2.6, "early rungs: the ground storey with the pole, from the walk", 11, 'fill="' .. C.reach .. '" font-weight="700"')
	v.label(X(487.5), -2.6, "the walk between", 9, 'fill="' .. C.grey .. '"')
	for _, o in OFFICES do v.label(X((o.x0 + o.x1) / 2), 34, "Office " .. o.name, 12, 'font-weight="700" fill="' .. C.ink .. '"') end
end

-- From above the lot: an orthographic view from the north-east, 32 degrees down (east on the left,
-- the lot in front, Commerce Way at the back). Ground first, then every object far to near.
local PHI = math.rad(32)
local CP, SP, R2 = math.cos(PHI), math.sin(PHI), math.sqrt(0.5)
local function proj(x, y, z) return (-x - z) * R2, y * CP + (z - x) * R2 * SP end
local function depth(x, y, z) return (z - x) * R2 * CP - y * SP end

local function axon(s, ox_, oy_, w, h)
	local REGION = { x0 = 398, x1 = 596, z0 = -967, z1 = -768 }
	local sx0, sx1, sy0, sy1 = math.huge, -math.huge, math.huge, -math.huge
	for _, c in { { REGION.x0, REGION.z0 }, { REGION.x1, REGION.z0 }, { REGION.x1, REGION.z1 }, { REGION.x0, REGION.z1 } } do
		for _, y in { 0, 30 } do
			local a, b = proj(c[1], y, c[2])
			sx0, sx1, sy0, sy1 = math.min(sx0, a), math.max(sx1, a), math.min(sy0, b), math.max(sy1, b)
		end
	end
	local k = math.min(w / (sx1 - sx0), h / (sy1 - sy0))
	local cx, cy = ox_ + (w - (sx1 - sx0) * k) / 2, oy_ + (h - (sy1 - sy0) * k) / 2
	local function pt(x, y, z)
		local a, b = proj(x, y, z)
		return cx + (a - sx0) * k, cy + (sy1 - b) * k
	end
	local function poly(pts, fill, extra)
		local t = {}
		for _, p in pts do
			local a, b = pt(p[1], p[2], p[3])
			table.insert(t, f1(a) .. "," .. f1(b))
		end
		return string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or "")
	end
	local function line(p, q, stroke, wd, extra)
		local a, b = pt(p[1], p[2], p[3])
		local c, d = pt(q[1], q[2], q[3])
		return string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s" stroke-linecap="round" %s/>', f1(a), f1(b), f1(c), f1(d), stroke, f1(wd), extra or "")
	end
	local function ground(x0, z0, x1, z1, fill, y, extra)
		y = y or 0
		return poly({ { x0, y, z0 }, { x1, y, z0 }, { x1, y, z1 }, { x0, y, z1 } }, fill, extra)
	end
	-- a box's three faces seen from the north-east: the north face, the east face, the top
	local function box(x0, y0, z0, x1, y1, z1, top, north, east, extra)
		return poly({ { x0, y0, z0 }, { x1, y0, z0 }, { x1, y1, z0 }, { x0, y1, z0 } }, north, extra)
			.. poly({ { x1, y0, z0 }, { x1, y0, z1 }, { x1, y1, z1 }, { x1, y1, z0 } }, east, extra)
			.. poly({ { x0, y1, z0 }, { x1, y1, z0 }, { x1, y1, z1 }, { x0, y1, z1 } }, top, extra)
	end

	s.add(string.format('<clipPath id="axclip"><rect x="%d" y="%d" width="%d" height="%d" rx="4"/></clipPath><g clip-path="url(#axclip)">', ox_, oy_, w, h))
	s.add(string.format('<rect x="%d" y="%d" width="%d" height="%d" fill="%s"/>', ox_, oy_, w, h, "#dfe9ef"))

	-- the ground
	local G = {}
	local function gr(str) table.insert(G, str) end
	gr(ground(REGION.x0 - 40, REGION.z0 - 40, REGION.x1 + 40, REGION.z1 + 40, C.ground))
	gr(ground(REGION.x0 - 40, COMMERCE.road[1], LOOP[2], REGION.z1 + 40, C.asphalt))
	gr(ground(REGION.x0 - 40, COMMERCE.walk[1], LOOP[1], COMMERCE.walk[2], C.walk, 0.8))
	gr(ground(LOOP[1], REGION.z0 - 40, LOOP[2], COMMERCE.road[1], C.asphalt))
	gr(ground(LOOP[2], REGION.z0 - 40, LOOP[2] + 5, COMMERCE.walk[2], C.walk, 0.8))
	for z = REGION.z0 - 40, COMMERCE.road[1] - 8, 14 do gr(line({ 583, 0.02, z }, { 583, 0.02, z + 7 }, C.yellow, 0.35 * k)) end
	for x = REGION.x0 - 40, LOOP[1] - 8, 14 do gr(line({ x, 0.02, -770 }, { x + 7, 0.02, -770 }, C.yellow, 0.35 * k)) end
	gr(ground(LOOP_WALK[1], REGION.z0 - 40, LOOP_WALK[2], COMMERCE.walk[1], C.walk, 0.8))
	gr(ground(GREEN.x0, REGION.z0 - 40, GREEN.x1, GREEN.z1, C.lawn, 0.3))
	gr(ground(486, REGION.z0 - 40, 495, GREEN.z1, C.pavers, 0.32))
	gr(ground(WEST_WALK[1], LAWN[1], GREEN.x1, LAWN[2], C.lawn, 0.3))
	gr(ground(LAWN_PATH[1], LAWN[1], LAWN_PATH[2], LAWN[2], C.pavers, 0.32))
	gr(ground(WEST_WALK[1], FRONT_WALK[1], GREEN.x1, FRONT_WALK[2], C.pavers, 0.32))
	gr(ground(WEST_WALK[1], BACK_WALK[1], GREEN.x1, BACK_WALK[2], C.pavers, 0.32))
	gr(ground(WEST_WALK[1], BACK_WALK[1], WEST_WALK[2], FRONT_WALK[2], C.pavers, 0.32))
	gr(ground(GAP[1], BACK_WALK[1], GAP[2], FRONT_WALK[2], C.pavers, 0.32))
	gr(ground(LOT.x0, LOT.z0, LOT.x1, LOT.z1, C.asphalt, 0.2))
	gr(ground(LOT.x1, AISLES[2][1], LOOP[1], AISLES[2][2], C.asphalt, 0.21))
	gr(ground(DRIVE_W[1], REGION.z0 - 40, DRIVE_W[2], LOT.z0, C.asphalt, 0.21))
	gr(ground(STALL0, ISLAND[1], ROW_END[2], ISLAND[2], C.lawn, 0.4, 'stroke="#d8d8d0" stroke-width="1"'))
	for r, row in ROWS do
		gr(ground(ROW_END[1], row[1], ROW_END[2], row[2], C.lawn, 0.4, 'stroke="#d8d8d0" stroke-width="1"'))
		for i = 1, STALLS do
			local xa = stallX(i)
			if i == WALKWAY then
				for zz = row[1] + 1, row[2] - 2, 3 do gr(ground(xa + 1, zz, xa + STALLW - 1, zz + 1.4, C.paint, 0.22)) end
			else
				gr(line({ xa, 0.22, row[1] }, { xa, 0.22, row[2] }, C.paint, 0.25 * k))
				gr(line({ xa + STALLW, 0.22, row[1] }, { xa + STALLW, 0.22, row[2] }, C.paint, 0.25 * k))
				if r == 1 and (i == ACCESSIBLE[1] or i == ACCESSIBLE[2]) then
					gr(ground(xa + 0.3, row[1] + 0.3, xa + STALLW - 0.3, row[2] - 0.3, C.blue, 0.22))
				end
			end
		end
	end
	for _, a in AISLES do
		local xa = stallX(WALKWAY)
		for xx = xa + 1, xa + STALLW - 2, 2.2 do gr(ground(xx, a[1] + 0.5, xx + 1.1, a[2] - 0.5, C.paint, 0.22)) end
	end
	gr(ground(stallX(WALKWAY), ISLAND[1], stallX(WALKWAY) + STALLW, ISLAND[2], C.pavers, 0.42))
	s.add(table.concat(G, "\n"))

	-- the objects, far to near
	local items = {}
	local function item(d, str) table.insert(items, { d = d, s = str }) end
	local function office(o)
		local x0, x1, zb, zf = o.x0, o.x1, ZBACK, ZFRONT
		local t = {}
		local function add(str) table.insert(t, str) end
		add(box(x0, 0, zb, x1, H.coping, zf, C.roof, "#cfc7b6", "#e4dccb", 'stroke="' .. C.frame .. '" stroke-width="0.8"'))
		-- the coping, the roof hatch, the plant on the roof
		add(poly({ { x0, H.coping, zb }, { x1, H.coping, zb }, { x1, H.coping, zf }, { x0, H.coping, zf } }, "none", 'stroke="' .. C.stoneDark .. '" stroke-width="' .. f1(0.6 * k) .. '"'))
		local a, b, c, d = W4(o, 65.4, 45.4, 69.4, 49.4)
		add(box(a, H.coping, b, c, H.coping + 1.2, d, "#77797d", "#6a6c70", "#8a8c90"))
		a, b, c, d = W4(o, 30, 8, 42, 16)
		add(box(a, H.coping, b, c, H.coping + 3, d, "#9a9ca0", "#86888c", "#a8aaae"))
		-- the bands
		add(poly({ { x0, 10.2, zb }, { x1, 10.2, zb }, { x1, 14.8, zb }, { x0, 14.8, zb } }, "#c4bba8"))
		add(poly({ { x1, 10.2, zb }, { x1, 10.2, zf }, { x1, 14.8, zf }, { x1, 14.8, zb } }, "#d6cdb9"))
		-- the glass: the north face (the lot face, 14 bays) and the east face (10)
		for bb = 0, W / BAY - 1 do
			local a0, a1 = x0 + bb * BAY + 0.5, x0 + (bb + 1) * BAY - 0.5
			local mid = (a0 + a1) / 2
			local um = if o.side == -1 then o.x1 - mid else mid - o.x0
			for gi, gl in { H.glass1, H.glass2 } do
				local kind = bayKind("back", um, gi)
				local top = if kind == "door" then 9.6 else gl[2]
				local bot = if kind == "door" then 0.3 else gl[1]
				local fill = if kind == "door" then C.glassDark elseif kind == "frosted" then C.frosted else C.glass
				add(poly({ { a0, bot, zb - 0.05 }, { a1, bot, zb - 0.05 }, { a1, top, zb - 0.05 }, { a0, top, zb - 0.05 } }, fill, 'stroke="' .. C.frame .. '" stroke-width="0.8"'))
				add(line({ (a0 + a1) / 2, bot, zb - 0.06 }, { (a0 + a1) / 2, top, zb - 0.06 }, C.frame, 0.6))
				if kind == "glass" then add(poly({ { a0 + 0.5, gl[2] - 0.6, zb - 0.07 }, { a0 + 1.8, gl[2] - 0.6, zb - 0.07 }, { a0 + 0.5, gl[1] + 3, zb - 0.07 } }, "#ffffff", 'fill-opacity="0.3"')) end
			end
		end
		local eastFace = if o.side == -1 then "walk" else "end"
		for bb = 0, D / BAY - 1 do
			local c0, c1 = zb + bb * BAY + 0.5, zb + (bb + 1) * BAY - 0.5
			local vm = ZFRONT - (c0 + c1) / 2
			for gi, gl in { H.glass1, H.glass2 } do
				local kind = bayKind(eastFace, vm, gi)
				local top = if kind == "door" then 9.6 else gl[2]
				local bot = if kind == "door" then 0.3 else gl[1]
				add(poly({ { x1 + 0.05, bot, c0 }, { x1 + 0.05, bot, c1 }, { x1 + 0.05, top, c1 }, { x1 + 0.05, top, c0 } }, kind == "door" and C.glassDark or "#a3c3d8", 'stroke="' .. C.frame .. '" stroke-width="0.8"'))
				add(line({ x1 + 0.06, bot, (c0 + c1) / 2 }, { x1 + 0.06, top, (c0 + c1) / 2 }, C.frame, 0.6))
			end
		end
		if eastFace == "walk" then
			-- the side door's canopy
			add(box(x1, 9.6, oz(45.5), x1 + 1.5, 10.1, oz(39.5), "#3e4247", C.canopy, "#45494e"))
		end
		-- the entrance: the accent pier, the canopy, the sign
		local e0, e1 = ox(o, 4), ox(o, 16)
		local ea, eb = math.min(e0, e1), math.max(e0, e1)
		local p = ox(o, 15.3)
		add(poly({ { p - 0.3, 0, zb - 0.1 }, { p + 0.3, 0, zb - 0.1 }, { p + 0.3, H.coping - 0.6, zb - 0.1 }, { p - 0.3, H.coping - 0.6, zb - 0.1 } }, o.accent))
		add(box(ea, 10.4, zb - 4, eb, 11, zb, "#3e4247", C.canopy, "#45494e"))
		add(poly({ { ea - 0.2, 11.1, zb - 0.15 }, { eb + 0.2, 11.1, zb - 0.15 }, { eb + 0.2, 12.4, zb - 0.15 }, { ea - 0.2, 12.4, zb - 0.15 } }, o.accent))
		local lx, ly = pt((ea + eb) / 2, 11.75, zb - 0.2)
		add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" fill="#ffffff" font-weight="700">OFFICE %s</text>', f1(lx), f1(ly), f1(0.95 * k), o.name))
		item(depth((x0 + x1) / 2, 13, (zb + zf) / 2), table.concat(t, "\n"))
	end
	for _, o in OFFICES do office(o) end
	-- trees: a trunk and a two-tone crown (maples and oaks from the library)
	local function treeAt(x, z, r, hgt, tone)
		local t = { line({ x, 0, z }, { x, hgt * 0.5, z }, C.trunk, 0.7 * k) }
		local a, b = pt(x, hgt * 0.68, z)
		table.insert(t, string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="%s" stroke-width="1"/>', f1(a), f1(b), f1(r * k), tone, C.treeEdge))
		table.insert(t, string.format('<circle cx="%s" cy="%s" r="%s" fill="#ffffff" fill-opacity="0.12"/>', f1(a - r * k * 0.3), f1(b - r * k * 0.3), f1(r * k * 0.55)))
		item(depth(x, 0, z) - 0.01, table.concat(t))
	end
	local tones = { "#5b8f3e", "#4f8436", "#6a9a45", "#55893a" }
	local n = 0
	for _, group in { TREES.front, TREES.island, TREES.rowEnds } do
		for _, t in group do
			n += 1
			treeAt(t[1], t[2], group == TREES.front and 3.8 or 4.8, group == TREES.front and 18 or 20, tones[n % #tones + 1])
		end
	end
	-- lamps
	for _, l in LAMPS do
		item(depth(l[1], 0, l[2]), line({ l[1], 0, l[2] }, { l[1], 16, l[2] }, "#3b3d40", 0.35 * k) .. box(l[1] - 0.6, 15.6, l[2] - 1.5, l[1] + 0.6, 16.2, l[2] + 1.5, "#3b3d40", "#2b2d30", "#45474a"))
	end
	-- cars, in the same stalls as the plan
	for r, row in ROWS do
		for i = 1, STALLS do
			if i ~= WALKWAY and not (r == 1 and (i == ACCESSIBLE[1] or i == ACCESSIBLE[2])) and (i * 3 + r * 5) % 4 ~= 0 then
				local x, z = stallX(i) + STALLW / 2, (row[1] + row[2]) / 2
				local col = C.car[(i + r) % #C.car + 1]
				local cz = z + (r % 2 == 1 and 1.2 or -1.2)
				item(depth(x, 0, z), box(x - 3.2, 0.6, z - 6.5, x + 3.2, 3.2, z + 6.5, col, col, col, 'stroke="#222" stroke-width="0.5"')
					.. box(x - 2.8, 3.2, cz - 3.2, x + 2.8, 4.8, cz + 3.2, col, "#2b3440", "#34404e", 'stroke="#222" stroke-width="0.5"'))
			end
		end
	end
	-- the gig, early and late: a player with the pole at office A's ground glass; a player on a ladder
	-- at office B's upper glass
	local function personAt(x, y, z, reachY)
		local t = { line({ x, y, z }, { x, y + 3.6, z }, C.person, 1.1 * k) }
		local a, b = pt(x, y + 4.4, z)
		table.insert(t, string.format('<circle cx="%s" cy="%s" r="%s" fill="%s"/>', f1(a), f1(b), f1(0.55 * k), C.skin))
		table.insert(t, line({ x, y + 3.4, z }, { x + 0.4, reachY, ZBACK - 0.3 }, C.skin, 0.35 * k))
		return table.concat(t)
	end
	item(depth(POLE_X, 0, ZBACK - 1.4), personAt(POLE_X, 0.32, ZBACK - 1.4, 9.2))
	local LX, FOOT, TOP = LADDER_X, ZBACK - 5, ZBACK - 0.3
	local ladder = {}
	for _, xr in { LX - 0.6, LX + 0.6 } do table.insert(ladder, line({ xr, 0.32, FOOT }, { xr, 23.5, TOP }, "#9a9a9a", 0.3 * k)) end
	for y = 1.5, 23, 1.5 do
		local zz = FOOT + (TOP - FOOT) * (y - 0.32) / (23.5 - 0.32)
		table.insert(ladder, line({ LX - 0.6, y, zz }, { LX + 0.6, y, zz }, "#9a9a9a", 0.2 * k))
	end
	local LZ = FOOT + (TOP - FOOT) * (13 - 0.32) / (23.5 - 0.32) - 0.8
	table.insert(ladder, personAt(LX, 13, LZ, 21.4))
	item(depth(LX, 0, FOOT), table.concat(ladder))

	table.sort(items, function(a, b) return a.d > b.d end)
	for _, it in items do s.add(it.s) end

	-- numbered markers, and their legend in the empty corner
	local function marker(x, y, z, num, dx, dy)
		local a, b = pt(x, y, z)
		s.add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1.6"/>', f1(a), f1(b), f1(a + dx), f1(b + dy), C.reach))
		s.add(string.format('<circle cx="%s" cy="%s" r="11" fill="%s" stroke="#ffffff" stroke-width="2"/><text x="%s" y="%s" font-size="13" font-weight="800" text-anchor="middle" dominant-baseline="central" fill="#ffffff">%d</text>', f1(a + dx), f1(b + dy), C.reach, f1(a + dx), f1(b + dy), num))
	end
	marker(POLE_X, 9, ZBACK - 1.4, 1, 40, 46)
	marker(LX, 21, LZ, 2, 46, -34)
	local legend = { "1  early rungs: the ground storey's glass, with the pole from the walk", "2  later: the upper storey's glass, from a ladder" }
	s.add(string.format('<rect x="%d" y="%d" width="480" height="60" rx="6" fill="#ffffff" fill-opacity="0.9" stroke="#c9ccd1"/>', ox_ + 14, oy_ + 14))
	for i, str in legend do
		s.add(string.format('<text x="%d" y="%d" font-size="13" font-weight="700" fill="%s">%s</text>', ox_ + 28, oy_ + 14 + 24 * i, C.reach, esc(str)))
	end
	local function tag(x, y, z, str, size)
		local a, b = pt(x, y, z)
		s.add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" font-weight="700" fill="#ffffff" stroke="#333" stroke-width="3" paint-order="stroke">%s</text>', f1(a), f1(b), tostring(size or 13), esc(str)))
	end
	for _, o in OFFICES do tag((o.x0 + o.x1) / 2, H.coping + 4, -830, "Office " .. o.name) end
	tag(600, 0.3, -768, "Commerce Way", 12)
	tag(583, 0.3, -935, "Westbridge Loop", 12)
	tag(470, 0.4, -963, "the green", 12)
	s.add("</g>")
end

-- One bay close up, with its heights
local function bay(s, ox_, oy_, k)
	local v = view(s, ox_, oy_, 0, 0, k, true)
	v.rect(-2, 0, 13, 28, C.sky)
	v.rect(-2, -0.6, 13, 0, "#8a7356")
	v.rect(0, 0, 11, H.coping, C.stone, 'stroke="' .. C.frame .. '" stroke-width="1"')
	for _, b in { { 0.5, 5 }, { 6, 10.5 } } do
		for _, gl in { H.glass1, H.glass2 } do
			v.rect(b[1], gl[1], b[2], gl[2], C.glass, 'stroke="' .. C.frame .. '" stroke-width="1.4"')
			v.line({ { (b[1] + b[2]) / 2, gl[1] }, { (b[1] + b[2]) / 2, gl[2] } }, C.frame, 1)
		end
	end
	v.rect(0, 10.2, 11, 14.8, C.spandrel)
	v.rect(-0.3, H.coping - 0.6, 11.3, H.coping, C.stoneDark)
	local function mark(y, str)
		v.line({ { 11.6, y }, { 12.4, y } }, C.reach, 1.2)
		s.text(v.px(12.6), v.py(y) + 4, str, 10, 'fill="' .. C.reach .. '" font-weight="700"')
	end
	mark(1, "1"); mark(10, "10"); mark(15, "15"); mark(23, "23"); mark(26, "26 coping")
	s.text(v.px(-2), oy_ + 22, "Two bays: stone piers 5 apart, the glass in two panes", 11, 'fill="' .. C.grey .. '"')
end

local s2 = sheet(1640, 1520, "37 · The offices on site 23: the concept (approved 2026-12-24)",
	"From above the lot, and the lot side: two two-storey offices in light stone with dark bronze frames and blue-grey glass, each with its own colour at the door. Approved by Julie; not built yet.")
panel(s2, 24, 72, 1592, 660, "From above the lot (looking south-west)")
axon(s2, 40, 108, 1560, 610)
panel(s2, 24, 748, 1592, 420, "The lot side (looking south)")
concept(s2, 60, 1132, 8.6)
panel(s2, 24, 1184, 420, 320, "A bay close up")
bay(s2, 70, 1462, 8.6)
panel(s2, 460, 1184, 1156, 320, "Washing every window, as players level up (Julie, 2026-12-22)")
s2.lines(476, 1226, {
	"#Here, on site 23",
	"• The ground storey's glass (1 to 10 high): the pole, from the walks. The early rungs of the gig.",
	"• The upper storey's glass (15 to 23): from a ladder later, on walks at least 6 wide on every face.",
	string.format("• %d windows a building, %d for the two; regular panes everywhere (5-stud bays, two panes each).", WINDOWS, WINDOWS * 2),
	"• Inside, both floors open: the floor plans are on sheet 41.",
	"#The towers and the campus: in their plans",
	"• Towers (Downtown's 19 and 20, and the Enterprise Center): T&L's roof unit on rails with an 8-wide cradle, one bay a drop;",
	"  a roof rail round each roof edge, a roof bay to park it, a landing pad at each drop's foot on flat paving,",
	"  fins and ledges no deeper than the cradle's 2.5 stand-off, podium roofs clear for the cradle to pass.",
	"• The campus (26, up to about 50 high): T&L's tracked lift, with room for its 12 × 12 stands at every face.",
	"#The look",
	"• Light limestone piers and bands, dark bronze frames, blue-grey glass, a stone coping; flat roofs.",
	"• Each office has its own colour at the entrance (A blue, B bronze) under a dark canopy; frosted glass",
	"  behind the restrooms and the store. Lot lamps like Westbridge's streets, no shadows; trees from the library.",
}, 12, 18, 'fill="' .. C.ink .. '"')
s2.write("docs/world/westbridge/37-office-park-concept.svg")

----------------------------------------------------------------------------------------------------
-- Sheet 41: the floor plans (office A; office B is its mirror image) and the stair
----------------------------------------------------------------------------------------------------
local A = OFFICES[1]
local function floorPlan(s, ox_, oy_, k, storey)
	local F = if storey == 1 then GROUND else UPPER
	-- north up: x 407 to 483 across, z -858 to -802 down the page
	local v = view(s, ox_, oy_, 407, -858, k, false)
	local function R(u0, v0, u1, v1, fill, extra)
		local a, b, c, d = W4(A, u0, v0, u1, v1)
		v.rect(a, b, c, d, fill, extra)
	end
	local function P(u, vv) return { ox(A, u), oz(vv) } end
	local function L(u, vv, str, size, extra) v.label(ox(A, u), oz(vv), str, size, extra) end
	-- outside: the walks
	v.rect(407, -858, 483, -802, C.pavers)
	-- the floors
	for _, r in F.rooms do R(r[2], r[3], r[4], r[5], r[6]) end
	if storey == 1 then
		for _, r in GROUND.store do R(r[1], r[2], r[3], r[4], C.fStore) end
	else
		-- the void over the lower flight and the landing (the landing at 7.0 below)
		R(STAIR.u0, STAIR.foot, STAIR.mid[1], STAIR.top, "#f3efe6")
		R(STAIR.u0, STAIR.top, STAIR.u1, STAIR.back, "#efe6d3")
		for i = 1, STAIR.risers - 1 do
			local vv = STAIR.foot + i * STAIR.going
			v.line({ P(STAIR.u0, vv), P(STAIR.mid[1], vv) }, "#cbbd9f", 0.8, 'stroke-dasharray="3 3"')
		end
	end
	-- the stair's treads and its arrows
	local function treads(u0, u1)
		for i = 1, STAIR.risers - 1 do
			local vv = STAIR.foot + i * STAIR.going
			v.line({ P(u0, vv), P(u1, vv) }, "#8a6a3a", 1)
		end
	end
	local function arrow(u, v0, v1, str)
		v.line({ P(u, v0), P(u, v1) }, C.ink, 1.4)
		local tip = P(u, v1)
		local back = if v1 > v0 then -0.9 else 0.9
		v.poly({ tip, P(u - 0.7, v1 + back), P(u + 0.7, v1 + back) }, C.ink)
		L(u, (v0 + v1) / 2, str, 9, 'fill="' .. C.ink .. '" font-weight="700"')
	end
	if storey == 1 then
		treads(STAIR.u0, STAIR.mid[1])
		arrow((STAIR.u0 + STAIR.mid[1]) / 2, STAIR.foot + 0.6, STAIR.top - 0.4, "up " .. STAIR.risers)
		R(STAIR.u0, STAIR.top, STAIR.u1, STAIR.back, "none", 'stroke="#8a6a3a" stroke-width="1" stroke-dasharray="5 3"')
			else
		treads(STAIR.mid[2], STAIR.u1)
		arrow((STAIR.mid[2] + STAIR.u1) / 2, STAIR.foot + 0.6, STAIR.top - 0.4, "down " .. STAIR.risers)
		L((STAIR.u0 + STAIR.u1) / 2, 45.6, "landing 7.0", 9, 'fill="#6b5440"')
		L((STAIR.u0 + STAIR.mid[1]) / 2, 38, "open to", 8, 'fill="' .. C.grey .. '"')
		L((STAIR.u0 + STAIR.mid[1]) / 2, 36.6, "below", 8, 'fill="' .. C.grey .. '"')
	end
	-- the kept-clear areas
	for _, c in F.clear do R(c[1], c[2], c[3], c[4], C.reach, 'fill-opacity="0.10" stroke="' .. C.reach .. '" stroke-width="1" stroke-dasharray="4 3"') end
	-- each desk and table spot with its room for chairs (dotted)
	for _, sp in F.spots do R(sp[1], sp[2], sp[3], sp[4], "none", 'stroke="#7d8086" stroke-width="1" stroke-dasharray="1.5 2.5"') end
	-- the furniture
	for _, f in F.furniture do
		local kind = f[5]
		if kind == "chair" then
			R(f[1], f[2], f[3], f[4], "#9fa3a8", 'rx="2"')
		elseif kind == "stall" then
			R(f[1], f[2], f[3], f[4], "none", 'stroke="' .. C.furnitureEdge .. '" stroke-width="1"')
			local a, b, c, d = W4(A, f[1], f[2], f[3], f[4])
			v.ellipse((a + c) / 2, (b + d) / 2, 1.1, 0.8, "#ffffff", 'stroke="' .. C.furnitureEdge .. '" stroke-width="0.8"')
		elseif kind == "cart" then
			R(f[1], f[2], f[3], f[4], "#3f7f9f", 'fill-opacity="0.25" stroke="#3f7f9f" stroke-width="1.2" stroke-dasharray="3 2"')
			local a, b, c, d = W4(A, f[1], f[2], f[3], f[4])
			v.label((a + c) / 2, (b + d) / 2, "cart", 8, 'fill="#22323c"')
		elseif kind == "hatch" then
			R(f[1], f[2], f[3], f[4], "#6f7277", 'stroke="#333" stroke-width="1"')
			local a, b, c, d = W4(A, f[1], f[2], f[3], f[4])
			v.label((a + c) / 2, (b + d) / 2, "roof", 7, 'fill="#ffffff" stroke="#333"')
		else
			R(f[1], f[2], f[3], f[4], C.furniture, 'stroke="' .. C.furnitureEdge .. '" stroke-width="0.8"')
		end
	end
	-- the walls: the outer wall with its bays, the partitions
	R(0, 0, W, D, "none", 'stroke="' .. C.frame .. '" stroke-width="' .. f1(0.6 * k) .. '"')
	-- the outer wall's bays: glass, frosted or a door (drawn as the floor)
	local function bays(face, n, at)
		for b = 0, n - 1 do
			local a0, a1 = b * BAY + 0.5, (b + 1) * BAY - 0.5
			local kind = bayKind(face, b * BAY + BAY / 2, storey)
			local fill = if kind == "door" then C.fTile elseif kind == "frosted" then C.frosted else C.glass
			if face == "front" or face == "back" then
				local vv = if face == "front" then 0 else D
				if kind == "door" then a0, a1 = b * BAY, (b + 1) * BAY end
				R(a0, vv - 0.3, a1, vv + 0.3, fill)
			else
				local uu = if face == "walk" then 0 else W
				R(uu - 0.3, a0, uu + 0.3, a1, fill)
			end
		end
	end
	bays("front", W / BAY); bays("back", W / BAY); bays("walk", D / BAY); bays("end", D / BAY)
	if storey == 1 then
		-- the entrance's double door (6) in its two bays, the side door (4)
		R(7, D - 0.3, 13, D + 0.3, C.glassDark)
		R(-0.3, 40.5, 0.3, 44.5, C.glassDark)
	end
	for _, w in F.walls do
		R(w[1], w[2], w[3], w[4], if w[5] == "glass" then C.glassWall else C.wall, if w[5] == "glass" then 'stroke="#5f8aa8" stroke-width="0.6"' else "")
	end
	-- the lights
	local lights = F.lights
	for _, l in lights do v.circle(ox(A, l[1]), oz(l[2]), 0.75, C.light, 'stroke="#2b2b2b" stroke-width="1.2"') end
	-- the rooms' names, sizes and floors
	for _, r in F.rooms do
		local cu, cv = (r[2] + r[4]) / 2, (r[3] + r[5]) / 2
		local name, wd, dp = r[1], r[4] - r[2], r[5] - r[3]
		if name == "Lower flight" or name == "Upper flight" then
			L(cu, STAIR.foot - 0.9 + (if storey == 1 then 0 else 0), "", 8)
		elseif name == "Open office" then
			L(cu, 20.4, name .. " " .. g(wd) .. " × " .. g(dp), 12, 'fill="' .. C.ink .. '" font-weight="700"')
			L(cu, 18.4, "16 desks in four groups · " .. r[7], 9, 'fill="' .. C.grey .. '"')
		elseif name == "Corridor" then
			L(55, cv, name .. " " .. g(wd) .. " × " .. g(dp) .. " · " .. r[7], 10, 'fill="' .. C.ink .. '" font-weight="700"')
		elseif string.sub(name, 1, 6) == "Office" then
			L(cu, 17.4, name, 11, 'fill="' .. C.ink .. '" font-weight="700"')
			L(cu, 15.8, g(wd) .. " × " .. g(dp), 10, 'fill="' .. C.grey .. '"')
		elseif name == "Restroom" then
			local lu = if cu < 40 then 38.3 else 42.9
			L(lu, 42.2, name, 8, 'fill="' .. C.ink .. '" font-weight="700"')
			L(lu, 40.9, g(wd) .. " × " .. g(dp), 8, 'fill="' .. C.grey .. '"')
		elseif name == "Copy and supply room" then
			L(cu + 1, 48, "Copy and", 9, 'fill="' .. C.ink .. '" font-weight="700"')
			L(cu + 1, 46.7, "supply room", 9, 'fill="' .. C.ink .. '" font-weight="700"')
			L(cu + 1, 45.4, g(wd) .. " × " .. g(dp), 9, 'fill="' .. C.grey .. '"')
		elseif name == "Meeting room" then
			L(cu, 47.4 - 13.6, name .. " " .. g(wd) .. " × " .. g(dp), 9, 'fill="' .. C.ink .. '" font-weight="700"')
		elseif name == "Lobby" then
			L(4.8, 38.6, name, 10, 'fill="' .. C.ink .. '" font-weight="700"')
			L(4.8, 37.1, g(wd) .. " × " .. g(dp), 9, 'fill="' .. C.grey .. '"')
		elseif name == "Break room" then
			L(cu + 2, 47.3 - 13.2, name .. " " .. g(wd) .. " × " .. g(dp), 9, 'fill="' .. C.ink .. '" font-weight="700"')
		else
			L(cu, cv + 0.8, name, 10, 'fill="' .. C.ink .. '" font-weight="700"')
			L(cu, cv - 0.7, g(wd) .. " × " .. g(dp), 9, 'fill="' .. C.grey .. '"')
		end
	end
	if storey == 1 then
		L(22.4, 47.9, "Cleaning store (under the stair)", 8, 'fill="' .. C.ink .. '" font-weight="700"')
		L(22.4, 46.6, "5.8 high or more · sealed concrete", 7, 'fill="' .. C.grey .. '"')
		L(11.5, 31.8, "reception", 8, 'fill="' .. C.grey .. '"')
	else
		L(14, 43.2, "seats", 8, 'fill="' .. C.grey .. '"')
	end
	-- dimensions outside: the length across the lot face, the depth along the far end
	v.dim(ox(A, 0), -857, ox(A, W), -857, "70", 10, { 0, -0.9 })
	v.dim(408.2, oz(0), 408.2, oz(D), "50", 10, { -0.9, 0 })
	-- the walking room's key numbers
	if storey == 1 then
		v.dim(ox(A, 10), oz(0.6), ox(A, 10), oz(4.6), "4", 8, { -1.0, 0 })
		v.dim(ox(A, 10), oz(15.8), ox(A, 10), oz(24), "8.2", 8, { -1.4, 0 })
		v.dim(ox(A, 15), oz(10.2), ox(A, 21), oz(10.2), "6", 8, { 0, -0.9 })
		v.dim(ox(A, 3), oz(24.4), ox(A, 3), oz(30.4), "6", 8, { -1.0, 0 })
		v.dim(ox(A, STAIR.u0), oz(31.6), ox(A, STAIR.mid[1]), oz(31.6), "7.4", 8, { 0, 0.9 })
	else
		v.dim(ox(A, 3), oz(24.4), ox(A, 3), oz(30.4), "6", 8, { -1.0, 0 })
		v.dim(ox(A, STAIR.mid[2]), oz(31.6), ox(A, STAIR.u1), oz(31.6), "7.4", 8, { 0, 0.9 })
	end
	-- the faces' names
	L(55, D + 1.9, "the lot side", 9, 'fill="' .. C.grey .. '"')
	L(W / 2, -1.9, "Commerce Way side", 9, 'fill="' .. C.grey .. '"')
	v.label(482, oz(18), "the walk between the offices", 9, 'fill="' .. C.grey .. '" transform="rotate(90 ' .. f1(v.px(482)) .. " " .. f1(v.py(oz(18))) .. ')"')
	if storey == 1 then
		L(10, D + 0.95, "entrance", 8, 'fill="' .. C.ink .. '" font-weight="700"')
		v.label(482, oz(42.5), "side door", 8, 'fill="' .. C.ink .. '" font-weight="700" transform="rotate(90 ' .. f1(v.px(482)) .. " " .. f1(v.py(oz(42.5))) .. ')"')
	end
end

-- The stair, a section through the lower flight looking at the upper flight beyond
local function stairSection(s, ox_, oy_, k)
	local v0, v1 = 19, 52
	local v = view(s, ox_, oy_, v0, 0, k, true)
	v.rect(v0, 0, v1, 18, "#fbfaf7")
	v.rect(v0, 0, 50, H.floor1, C.stoneDark)
	-- the outer wall at the lot face
	v.rect(49.4, 0, 50, 18, C.stone)
	v.rect(49.4, H.glass1[1], 50, H.glass1[2], C.frosted)
	v.rect(49.4, H.glass2[1], 50, 18, C.glass)
	v.rect(50, 0, v1, 0.32, C.pavers)
	-- the upper floor (the corridor), the corridor's wall below it
	v.rect(v0, H.floor2 - 0.6, 30.8, H.floor2, C.stoneDark)
	-- the upper flight beyond (seen): its profile, the wall under it (the store's), its guard
	local pts = {}
	for _, p in flightProfile() do table.insert(pts, p) end
	table.insert(pts, { 30.8, H.floor2 - 0.6 })
	table.insert(pts, { STAIR.top, H.landing - 0.4 })
	v.poly({ { 30.8, H.floor1 }, { 30.8, H.floor2 - 0.6 }, { STAIR.top, H.landing - 0.4 }, { STAIR.top, H.floor1 } }, "#e2ded6")
		v.poly(pts, "#eadcc2", 'stroke="#b89c6e" stroke-width="1"')
	v.poly({ { STAIR.top, H.landing + 3.5 }, { 30.8, H.floor2 + 3.5 }, { 30.8, H.floor2 }, { STAIR.top, H.landing } }, C.glassWall, 'fill-opacity="0.4"')
	v.line({ { STAIR.top, H.landing + 3.5 }, { 30.8, H.floor2 + 3.5 } }, C.frame, 1.4)
	v.label(37.6, 11.4, "the upper flight, beyond (its glass guard)", 8, 'fill="' .. C.grey .. '"')
	-- the guard round the well at the upper corridor
	v.rect(30.4, H.floor2, 30.8, H.floor2 + 3.5, C.glassWall, 'fill-opacity="0.6"')
	v.line({ { 30.4, H.floor2 + 3.5 }, { 30.8, H.floor2 + 3.5 } }, C.frame, 1.4)
	-- the lower flight (cut, solid to the floor) and the landing
	local lp = lowerProfile()
	table.insert(lp, { STAIR.top, H.floor1 })
	v.poly(lp, C.fOak, 'stroke="#8a6a3a" stroke-width="1"')
	v.rect(STAIR.top, H.landing - 0.4, STAIR.back, H.landing, C.fOak, 'stroke="#8a6a3a" stroke-width="1"')
	v.rect(STAIR.top, H.floor1, STAIR.back, H.landing - 0.4, C.fStore, 'stroke="#9a9a96" stroke-width="0.8"')
	v.label((STAIR.top + STAIR.back) / 2, 3.9, "cleaning store", 9, 'fill="' .. C.ink .. '" font-weight="700"')
	v.label((STAIR.top + STAIR.back) / 2, 2.8, "5.8 high", 8, 'fill="' .. C.grey .. '"')
	-- the corridor at both floors; nothing within 5 of the foot or the head
	v.rect(25.8, H.floor1, 30.8, H.floor1 + 0.15, C.reach, 'fill-opacity="0.5"')
	v.rect(25.8, H.floor2, 30.8, H.floor2 + 0.15, C.reach, 'fill-opacity="0.5"')
	v.label(28.3, H.floor1 + 0.9, "kept clear 5", 8, 'fill="' .. C.reach .. '" font-weight="700"')
	v.label(28.3, H.floor2 + 0.9, "kept clear 5", 8, 'fill="' .. C.reach .. '" font-weight="700"')
	v.label(23, H.floor1 + 8.6, "ground corridor", 9, 'fill="' .. C.grey .. '"')
	v.label(21.6, H.floor2 + 4.9, "upper corridor", 9, 'fill="' .. C.grey .. '"')
	-- players: one sweeping down the lower flight, one on the landing, one with a cart upstairs
	sweeper(v, 35.4, H.floor1 + 4 * STAIR.rise, -1)
	person(v, 46.2, H.landing, nil, 1)
	cart(v, 21.6, H.floor2)
	person(v, 24.6, H.floor2, nil, -1)
	-- dimensions
	local function hmark(y, str)
		v.line({ { 50.4, y }, { 51.2, y } }, C.reach, 1.4)
		s.text(v.px(50.4) - 4, v.py(y) - 4, str, 10, 'fill="' .. C.reach .. '" font-weight="700" text-anchor="end"')
	end
	hmark(H.floor1, "0.8")
	hmark(H.landing, "landing 7.0")
	hmark(H.floor2, "13.2")
	v.dim(STAIR.foot, -1.0, STAIR.top, -1.0, string.format("%d steps · %.2f high · %.2f deep", STAIR.risers, STAIR.rise, STAIR.going), 9, { 0, -0.9 })
	v.dim(STAIR.top, -1.0, STAIR.back, -1.0, "landing 7", 9, { 0, -0.9 })
	s.text(v.px(v0), oy_ + 58, "Each flight is 7.4 wide between its walls and guards (the plans); glass guards 3.5 high with handrails on every open side.", 10, 'fill="' .. C.grey .. '"')
end

local s3 = sheet(1640, 1240, "41 · The offices on site 23: the floor plans (approved 2026-12-24)",
	"Office A's two storeys; office B is its mirror image across the walk between them. Sizes in studs, inside the walls. The furniture only shows the walking room: Interior Design furnishes. Approved by Julie; not built yet.")
panel(s3, 24, 72, 790, 640, "Ground floor (floor at 0.8)")
floorPlan(s3, 46, 112, 9.6, 1)
panel(s3, 830, 72, 786, 640, "Upper floor (floor at 13.2)")
floorPlan(s3, 850, 112, 9.6, 2)
panel(s3, 24, 728, 790, 496, "The stair: a section through the lower flight")
stairSection(s3, 48, 1150, 19.5)
panel(s3, 830, 728, 786, 496, "Cleaning on both floors")
local legendY = 770
s3.add(string.format('<rect x="846" y="%d" width="16" height="10" fill="%s" fill-opacity="0.10" stroke="%s" stroke-dasharray="4 3"/>', legendY - 9, C.reach, C.reach))
s3.text(868, legendY, "kept clear", 11, 'fill="' .. C.ink .. '"')
s3.add(string.format('<circle cx="950" cy="%d" r="6" fill="%s" stroke="#2b2b2b" stroke-width="1.2"/>', legendY - 4, C.light))
s3.text(962, legendY, "a light (none casts shadows)", 11, 'fill="' .. C.ink .. '"')
s3.add(string.format('<rect x="1140" y="%d" width="18" height="6" fill="%s" stroke="#5f8aa8" stroke-width="0.6"/>', legendY - 7, C.glassWall))
s3.text(1164, legendY, "glass partition or guard", 11, 'fill="' .. C.ink .. '"')
s3.add(string.format('<rect x="1330" y="%d" width="18" height="6" fill="%s"/>', legendY - 7, C.frosted))
s3.text(1354, legendY, "frosted window", 11, 'fill="' .. C.ink .. '"')
s3.add(string.format('<rect x="1470" y="%d" width="16" height="10" fill="none" stroke="#7d8086" stroke-dasharray="1.5 2.5"/>', legendY - 9))
s3.text(1492, legendY, "spot + chairs", 11, 'fill="' .. C.ink .. '"')
s3.lines(846, 800, {
	"#Hard floors to sweep, on each floor",
	string.format("• Ground: about %d square studs (polished concrete in the open office; stone tiles in the lobby", math.floor(area(GROUND.rooms) / 10 + 0.5) * 10),
	"  and corridor; tiles in the restrooms and the break room; oak treads on the stair).",
	string.format("• Upper: about %d (wood-look vinyl in the offices and the meeting room, stone tiles in the corridor", math.floor(area(UPPER.rooms) / 10 + 0.5) * 10),
	"  and hall, sealed concrete in the copy and supply room). Finishes proposed by Interior Design.",
	string.format("• A cart on each floor: in the cleaning store under the stair (%d square studs, its door 4 from", math.floor(STORE_AREA + 0.5)),
	"  the lobby) and in the copy and supply room upstairs. A player carries the broom up the stair.",
	"#Walking room round the furniture (agreed with Interior Design, 2026-12-24)",
	"• Corridors 6; main aisles 6 (the open office's is 8.2); 4 everywhere else a player sweeps, and 4",
	"  along the window walls. Measured from where the chairs go: each desk and table spot (dotted)",
	"  keeps 3 behind its edge for its chairs, and the meeting table 3 all round.",
	"• Entrances 6, room doors 4; kept clear inside every door (dashed): 5 deep, its width plus 1 each",
	"  side. The store's is outside it, in the lobby. Nothing on the stair, nor within 5 of its foot or head.",
	"• Nothing tall in front of glass: cabinets, shelves, the copier and the break room's counter stand",
	"  on inside walls; the restrooms' stalls are 4 from the frosted glass.",
	"#Lights: 16 a building, none casting shadows; every room with a door has its own",
	"• Ground 8: open office 3 (it lights the corridor through the glass), lobby 1, a restroom 1 each,",
	"  break room 1, the store 1. Upper 8: an office 1 each, meeting room 1, copy and supply room 1,",
	"  corridor 1, the upper hall 1, which lights the stair through its glass wall.",
	"#Windows as before",
	string.format("• 48 bays a storey, two panes each, 3 doors: %d windows a building (%d frosted). The ground", WINDOWS, FROSTED),
	"  storey's by pole from the walks, the upper storey's by ladder later.",
}, 12, 19, 'fill="' .. C.ink .. '"')
s3.write("docs/world/westbridge/41-office-park-floor-plans.svg")
