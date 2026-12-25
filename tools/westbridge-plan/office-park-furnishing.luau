-- (Interior Design, 2026-12-24) Site 23's two offices, furnished on paper. Julie approved the
-- offices on 2026-12-24 ("i approve the office buildings"), from World Development's sheets 36, 37
-- and 41. This lays out both floors of office A to the walking room agreed with World (2026-12-24),
-- checks it, and draws sheet 42. Office B is its mirror image: the same (u, v) numbers in its own
-- terms. Planning only: nothing in the game reads this, and nothing is built.
--   lune run tools/westbridge-plan/office-park-furnishing
-- Writes docs/world/westbridge/42-office-park-furnishing.svg and prints the checks.
--
-- Terms, as World's office-park.luau: u along the building from the walk between the offices (u 0)
-- to its far end (u 70), v from the Commerce Way face (v 0) to the lot face (v 50). Rects are
-- { u0, v0, u1, v1 }. The rooms, walls, kept-clear areas, stair and lights are copied from
-- office-park.luau (a4ea9b9, unchanged in 5ade088); if World changes them, copy them again.
--
-- The walking room (agreed with World): corridors 6; main aisles 6; 4 everywhere else a player
-- sweeps and 4 along the window walls, measured from where the chairs go (each desk and table spot
-- keeps 3 behind its edge for its chairs); entrances 6, room doors 4, 5 deep x the door's width plus
-- 1 each side kept clear inside (the store's outside it, in the lobby); nothing tall in front of
-- glass; nothing on the stair or within 5 of its foot or head; hard floors, rugs only under the
-- meeting table or a sofa group; at most 16 lights a building, none casting shadows.

local fs = require("@lune/fs")

----------------------------------------------------------------------------------------------------
-- World's building (copied from office-park.luau)
----------------------------------------------------------------------------------------------------
local W, D = 70, 50
local STAIR = { u0 = 15.4, u1 = 30.6, mid = { 22.8, 23.2 }, foot = 30.8, top = 42.4, back = 49.4 }

local GROUND = {
	rooms = {
		{ "Open office", 0.6, 0.6, 69.4, 24, "concrete" },
		{ "Corridor", 0.6, 24.4, 69.4, 30.4, "stone" },
		{ "Lobby", 0.6, 30.4, 15, 49.4, "stone" },
		{ "Restroom", 31, 30.8, 40.5, 49.4, "tiles" },
		{ "Restroom", 40.7, 30.8, 50.2, 49.4, "tiles" },
		{ "Break room", 50.6, 30.8, 69.4, 49.4, "tiles" },
		{ "Cleaning store", STAIR.u0, STAIR.top, STAIR.u1, STAIR.back, "sealed" },
		{ "Cleaning store", STAIR.mid[2], STAIR.foot, STAIR.u1, STAIR.top, "sealed" },
	},
	walls = {
		{ 0.6, 24, 8, 24.4, "glass" }, { 14, 24, 54, 24.4, "glass" }, { 60, 24, 69.4, 24.4, "glass" },
		{ STAIR.mid[1], 30.4, 31.2, 30.8 }, { 35.2, 30.4, 45.5, 30.8 }, { 49.5, 30.4, 56.5, 30.8 }, { 60.5, 30.4, 69.4, 30.8 },
		{ 15, 30.4, 15.4, 44 }, { 15, 48, 15.4, 49.4 },
		{ STAIR.mid[1], STAIR.foot, STAIR.mid[2], STAIR.top },
		{ 30.6, 30.4, 31, 49.4 }, { 40.5, 30.8, 40.7, 49.4 }, { 50.2, 30.4, 50.6, 49.4 },
	},
	-- the lower flight: a stair, not floor (nothing on it)
	stair = { { STAIR.u0, STAIR.foot, STAIR.mid[1], STAIR.top } },
	clear = {
		{ 7, 19, 15, 24, "open office opening" }, { 53, 19, 61, 24, "open office opening" },
		{ 6, 44.4, 14, 49.4, "entrance" },
		{ 0.6, 39.5, 5.6, 45.5, "side door" },
		{ 10, 43, 15, 49, "store door (in the lobby)" },
		{ 31, 30.8, 36.2, 35.8, "restroom door" }, { 44.5, 30.8, 50.2, 35.8, "restroom door" }, { 55.5, 30.8, 61.5, 35.8, "break room door" },
		{ STAIR.u0, 25.4, STAIR.mid[1], 30.4, "the stair's foot" },
	},
	lights = { { 13, 14 }, { 35, 14 }, { 57, 14 }, { 4.8, 34 }, { 38.3, 47 }, { 42.9, 47 }, { 61.4, 47.2 }, { 19, 44 } },
	-- where a 4-wide walk starts: inside the entrance
	seed = { 10, 46.9 },
}
local UPPER = {
	rooms = {
		{ "Office 1", 0.6, 0.6, 17.5, 24, "vinyl" },
		{ "Office 2", 17.9, 0.6, 34.8, 24, "vinyl" },
		{ "Office 3", 35.2, 0.6, 52.1, 24, "vinyl" },
		{ "Office 4", 52.5, 0.6, 69.4, 24, "vinyl" },
		{ "Corridor", 0.6, 24.4, 69.4, 30.4, "stone" },
		{ "Upper hall", 0.6, 30.4, 15, 49.4, "stone" },
		{ "Meeting room", 31, 30.8, 57, 49.4, "vinyl" },
		{ "Copy and supply room", 57.4, 30.8, 69.4, 49.4, "sealed" },
	},
	walls = {
		{ 0.6, 24, 7.05, 24.4 }, { 11.05, 24, 24.35, 24.4 }, { 28.35, 24, 41.65, 24.4 }, { 45.65, 24, 58.95, 24.4 }, { 62.95, 24, 69.4, 24.4 },
		{ 17.5, 0.6, 17.9, 24 }, { 34.8, 0.6, 35.2, 24 }, { 52.1, 0.6, 52.5, 24 },
		{ STAIR.u0, 30.4, STAIR.mid[2], 30.8, "glass" },
		{ 30.6, 30.4, 52.5, 30.8 }, { 56.5, 30.4, 61.5, 30.8 }, { 65.5, 30.4, 69.4, 30.8 },
		{ 15, 30.4, 15.4, 49.4, "glass" },
		{ STAIR.mid[1], STAIR.foot, STAIR.mid[2], STAIR.top, "glass" },
		{ 30.6, 30.4, 31, 49.4 }, { 57, 30.4, 57.4, 49.4 },
	},
	-- the flights and the landing below: open, not floor
	stair = { { STAIR.u0, STAIR.foot, STAIR.u1, STAIR.back } },
	clear = {
		{ 6.05, 19, 12.05, 24, "office door" }, { 23.35, 19, 29.35, 24, "office door" }, { 40.65, 19, 46.65, 24, "office door" }, { 57.95, 19, 63.95, 24, "office door" },
		{ 51.5, 30.8, 57, 35.8, "meeting room door" }, { 60.5, 30.8, 66.5, 35.8, "copy room door" },
		{ STAIR.mid[2], 25.4, STAIR.u1, 30.4, "the stair's head" },
	},
	lights = { { 9.05, 21.3 }, { 26.35, 21.3 }, { 43.65, 21.3 }, { 60.95, 21.3 }, { 35, 27.4 }, { 43.5, 47.4 }, { 63.4, 36.6 }, { 12.4, 46 } },
	seed = { 27, 27.4 }, -- the stair's head, in the corridor
}
-- 4 along the window walls: every outside face is glass (frosted behind the ground floor's store
-- and restrooms, which still counts); the bands are kept free of furniture
local BANDS = {
	{ 0.6, 0.6, 69.4, 4.6, "Commerce Way glass" }, { 0.6, 0.6, 4.6, 49.4, "the walk's glass" },
	{ 65.4, 0.6, 69.4, 49.4, "the far end's glass" }, { 0.6, 45.4, 69.4, 49.4, "the lot side's glass" },
}

----------------------------------------------------------------------------------------------------
-- The furniture (Interior Design). Each entry: { name, rect, kind, library piece, high }.
-- kind: "spot" is a desk or table with its 3 for chairs (what the walk is measured from);
--       "piece" stands on the floor; "fitting" is fixed (stalls, counters, shelving);
--       "cart" is Gameplay's cart's place; "flat" is on a wall or the floor (no footprint).
-- Chairs and small things on desks are drawn but sit inside their spot.
----------------------------------------------------------------------------------------------------
local GF, UF = {}, {}
local function add(list, name, r, kind, lib, high, extra)
	table.insert(list, { name = name, r = r, kind = kind, lib = lib, high = high, extra = extra })
end
-- chairs to draw: { u, v, facing } (facing as "+u", "-u", "+v", "-v": the way the sitter looks)
local CHAIRS = { ground = {}, upper = {} }
local function chair(floor, u, v, facing) table.insert(CHAIRS[floor], { u, v, facing }) end

-- Ground: the open office, World's four groups of four desks (5 x 2.6 each, back to back), a chair
-- at each, the spot keeping 3 on both sides for the chairs
local GROUPS = { 5, 21, 37, 53 }
for i, pu in GROUPS do
	add(GF, "Desk group " .. i, { pu, 4.6, pu + 10, 15.8 }, "spot", "Enterprise Center's desk, a bench of four", 3.0,
		{ top = { pu, 7.6, pu + 10, 12.8 } })
	for _, cu in { pu + 2.5, pu + 7.5 } do
		chair("ground", cu, 6.4, "+v")
		chair("ground", cu, 14.0, "-v")
	end
end
-- the lobby: the reception counter on the stair's wall side, facing both doors; a plant
add(GF, "Reception", { 10, 33, 15, 40 }, "spot", "Collision & Recovery's counter with its lowered end", 3.6,
	{ top = { 10, 33, 12, 40 } })
chair("ground", 13.4, 36.5, "-u")
add(GF, "Plant", { 13, 30.8, 15, 33 }, "piece", "HousePlant", 4.5) -- in the corner, up to the counter's spot
-- the restrooms: two stalls along the side wall (Travel Center's stalls, 5 deep here), the vanity by
-- the door; mirror image in the second
add(GF, "Stalls", { 31, 36.8, 36, 45.4 }, "fitting", "Travel Center's two stalls, SawyerToilet x2", 6.4)
add(GF, "Vanity", { 37.5, 30.8, 40.5, 32.8 }, "fitting", "SawyerVanity, mirror, hand dryer", 3.0)
add(GF, "Stalls", { 45.2, 36.8, 50.2, 45.4 }, "fitting", "Travel Center's two stalls, SawyerToilet x2", 6.4)
add(GF, "Vanity", { 40.7, 30.8, 43.7, 32.8 }, "fitting", "SawyerVanity, mirror, hand dryer", 3.0)
-- the break room: the kitchenette on the inside wall, a table for eight, a plant at the counter's end
add(GF, "Kitchenette", { 50.6, 33, 53.2, 45.4 }, "fitting", "the Academy's counter, CateringMiniFridge, CateringMicrowave, TCCoffeeBrewer, TradeFaucet", 3.3)
add(GF, "Table for eight", { 57.2, 36.4, 65.2, 45.4 }, "spot", "BreakroomTable's design, 8 long", 2.5,
	{ top = { 57.2, 39.4, 65.2, 42.4 } })
for _, cu in { 58.2, 60.2, 62.2, 64.2 } do
	chair("ground", cu, 38.4, "+v")
	chair("ground", cu, 43.4, "-v")
end
add(GF, "Plant", { 50.6, 30.8, 53.2, 33 }, "piece", "HousePlant", 4.5) -- in the corner at the counter's end
-- the cleaning store (World's builder, ae98777: the floor top at 0.8, the landing's underside at 6.6,
-- the upper flight's underside from 6.6 at v 42.4 to 12.6 at v 30.8): the shelving under the landing
-- (5.4 high in its 5.8 clear), the cart's place in the corner by the corridor wall (9.7 to 11.9
-- clear: World's 9 or more), the mop sink beside it on the restroom wall, where the ceiling comes down
add(GF, "Shelving", { 15.4, 42.4, 22.8, 43.6 }, "fitting", "Collision & Recovery's shelving, 5.4 high", 5.4)
add(GF, "Cart", { 27.6, 30.8, 30.6, 34.8 }, "cart", "Gameplay's cart", 4)
add(GF, "Mop sink", { 27.2, 34.8, 30.6, 36.8 }, "fitting", "Copper Spoon's mop sink and bucket", 1.6)
-- on the walls (no footprint)
add(GF, "Name board", { 14.8, 33, 15, 40 }, "flat", "a board in the office's colour, its name in letters", 0)
add(GF, "Notice board", { 61.6, 30.8, 65.4, 31 }, "flat", "TP.whiteboard", 0)
-- (2026-12-25, ED's notes after Julie's look at office A; World's 2570412) two framed prints: the
-- corridor's, on the wall between the restroom doors; the break room's, over its plant, its bottom at
-- 4.6, clear of the plant's 4.5 (World's 3.9 if the plant reads lower in Studio)
add(GF, "Print", { 38.1, 30.1, 42.6, 30.4 }, "flat", "UrbanLivingSkylinePrint, its bottom 4.4 up", 0)
add(GF, "Print", { 52.08, 30.8, 55.12, 31.1 }, "flat", "NaturalRetreatBotanicalPrint, its bottom 4.6 up", 0)

-- Upper: the four offices, each a desk facing the door (World's), the sitter's chair and two for
-- visitors, a bookshelf on a partition, an armchair in a corner by the door
local CENTRES = { 9.05, 26.35, 43.65, 60.95 }
local SHELF_U = { 15.9, 17.9, 35.2, 52.5 } -- each office's solid partition (office 1's east, the others' west)
local ARM_U = { 12.3, 29.6, 46.9, 52.5 } -- each armchair's u0: the corner away from the glass
for i, c in CENTRES do
	add(UF, "Desk " .. i, { c - 2.5, 4.6, c + 2.5, 13.4 }, "spot", "Enterprise Center's desk, DeskComputer", 3.0,
		{ top = { c - 2.5, 7.6, c + 2.5, 10.4 } })
	chair("upper", c, 6.2, "+v")
	chair("upper", c - 1.5, 11.8, "-v")
	chair("upper", c + 1.5, 11.8, "-v")
	add(UF, "Bookshelf", { SHELF_U[i], 14.4, SHELF_U[i] + 1.6, 18.8 }, "fitting", "UrbanLivingBookshelf", 8.6)
	add(UF, "Armchair", { ARM_U[i], 18.8, ARM_U[i] + 5.2, 24 }, "piece", "UrbanLivingArmchair", 3.9)
	add(UF, "Print", { ARM_U[i] + 0.35, 23.7, ARM_U[i] + 4.85, 24 }, "flat", "UrbanLivingSkylinePrint, over the armchair", 0)
end
-- the upper hall: two armchairs and a side table by the stair's glass, looking out over the walk
add(UF, "Armchair", { 9.8, 32.2, 15, 37.4 }, "piece", "UrbanLivingArmchair", 3.9)
add(UF, "Side table", { 9.8, 37.4, 15, 40 }, "piece", "UrbanLivingSideTable (its lamp unlit)", 3.7) -- its place runs out to the chairs' fronts: the group's nook
add(UF, "Armchair", { 9.8, 40, 15, 45.2 }, "piece", "UrbanLivingArmchair", 3.9)
-- the meeting room: World's table for ten, a rug under it, the screen on the stair's wall, a
-- whiteboard on the partition, a plant in the inside corner
add(UF, "Table for ten", { 35.5, 35.1, 51.5, 45.1 }, "spot", "Enterprise Center's meeting table, 10 x 4", 3.0,
	{ top = { 38.5, 38.1, 48.5, 42.1 } })
for _, cu in { 39.5, 41.5, 43.5, 45.5, 47.5 } do
	chair("upper", cu, 37.0, "+v")
	chair("upper", cu, 43.2, "-v")
end
add(UF, "Rug", { 37.5, 34.4, 49.5, 45.4 }, "flat", "UrbanLivingRug (charcoal wool)", 0)
add(UF, "Screen", { 31, 37, 31.2, 43 }, "flat", "a screen, as the builders' wall screens", 0)
add(UF, "Whiteboard", { 56.8, 37, 57, 43 }, "flat", "TP.whiteboard", 0)
add(UF, "Plant", { 31, 30.8, 33, 32.8 }, "piece", "HousePlant", 4.5)
-- (2026-12-25) two more prints: the meeting room's, on its corridor wall over the table's middle; the
-- upper corridor's, on the offices' wall between offices 2 and 3
add(UF, "Print", { 41.5, 30.8, 45.5, 31.0 }, "flat", "ModernComfortAbstractPrint, its bottom 3.6 up", 0)
add(UF, "Print", { 33.48, 24.4, 36.52, 24.7 }, "flat", "NaturalRetreatBotanicalPrint, its bottom 3.9 up", 0)
-- the copy and supply room: the copier in the inside corner with 3 in front for its user, shelving
-- on the partition, the upstairs cart's place (World's)
add(UF, "Copier", { 57.4, 30.8, 60.4, 36.8 }, "spot", "NEW: an office copier", 4.0, { top = { 57.4, 30.8, 60.4, 33.8 } })
add(UF, "Shelving", { 57.4, 36.8, 59.4, 44.2 }, "fitting", "TCStockShelving", 7.0)
add(UF, "Cart", { 63.4, 38, 65.4, 42 }, "cart", "Gameplay's cart", 4)
-- World's roof hatch and its fixed ladder (not furniture, but the floor under it isn't walked)
add(UF, "Roof hatch", { 66.5, 30.8, 69.4, 33.8 }, "world", "World's fixed ladder", 0)

----------------------------------------------------------------------------------------------------
-- The checks
----------------------------------------------------------------------------------------------------
local function hit(a, b) return a[1] < b[3] - 1e-6 and b[1] < a[3] - 1e-6 and a[2] < b[4] - 1e-6 and b[2] < a[4] - 1e-6 end
local function blocks(f) return f.kind ~= "flat" end

local STEP = 0.1
local NU, NV = math.floor(W / STEP + 0.5), math.floor(D / STEP + 0.5)
local function cell(u, v) return math.floor(u / STEP), math.floor(v / STEP) end
local function newGrid(val)
	local g = table.create(NU * NV, val)
	return g
end
local function at(i, j) return j * NU + i + 1 end
-- mark a rect's cells (cell centres inside it)
local function paint(g, r, val)
	local i0, i1 = math.ceil(r[1] / STEP - 0.5), math.floor(r[3] / STEP - 0.5)
	local j0, j1 = math.ceil(r[2] / STEP - 0.5), math.floor(r[4] / STEP - 0.5)
	for j = math.max(j0, 0), math.min(j1, NV - 1) do
		for i = math.max(i0, 0), math.min(i1, NU - 1) do g[at(i, j)] = val end
	end
end
-- erosion by a square of half-width h (in cells): ok where no blocked cell is within h (L-infinity)
local function erode(blocked, h)
	local row = newGrid(false)
	for j = 0, NV - 1 do
		local last = -1e9
		local nearL = table.create(NU, 0)
		for i = 0, NU - 1 do
			if blocked[at(i, j)] then last = i end
			nearL[i + 1] = i - last
		end
		last = 1e9
		for i = NU - 1, 0, -1 do
			if blocked[at(i, j)] then last = i end
			row[at(i, j)] = (nearL[i + 1] > h) and (last - i > h)
		end
	end
	local out = newGrid(false)
	for i = 0, NU - 1 do
		local last = -1e9
		local nearD = table.create(NV, 0)
		for j = 0, NV - 1 do
			if not row[at(i, j)] then last = j end
			nearD[j + 1] = j - last
		end
		last = 1e9
		for j = NV - 1, 0, -1 do
			if not row[at(i, j)] then last = j end
			out[at(i, j)] = (nearD[j + 1] > h) and (last - j > h)
		end
	end
	return out
end
-- dilation by the same square: true where a marked cell is within h
local function dilate(mark, h)
	local row = newGrid(false)
	for j = 0, NV - 1 do
		local last = -1e9
		local nearL = table.create(NU, 0)
		for i = 0, NU - 1 do
			if mark[at(i, j)] then last = i end
			nearL[i + 1] = i - last
		end
		last = 1e9
		for i = NU - 1, 0, -1 do
			if mark[at(i, j)] then last = i end
			row[at(i, j)] = (nearL[i + 1] <= h) or (last - i <= h)
		end
	end
	local out = newGrid(false)
	for i = 0, NU - 1 do
		local last = -1e9
		local nearD = table.create(NV, 0)
		for j = 0, NV - 1 do
			if row[at(i, j)] then last = j end
			nearD[j + 1] = j - last
		end
		last = 1e9
		for j = NV - 1, 0, -1 do
			if row[at(i, j)] then last = j end
			out[at(i, j)] = (nearD[j + 1] <= h) or (last - j <= h)
		end
	end
	return out
end
local function flood(ok, s)
	local si, sj = cell(s[1], s[2])
	local seen = newGrid(false)
	if not ok[at(si, sj)] then return seen, false end
	local q, h = { { si, sj } }, 1
	seen[at(si, sj)] = true
	while h <= #q do
		local i, j = q[h][1], q[h][2]
		h += 1
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local a, b = i + d[1], j + d[2]
			if a >= 0 and a < NU and b >= 0 and b < NV then
				local k = at(a, b)
				if ok[k] and not seen[k] then
					seen[k] = true
					table.insert(q, { a, b })
				end
			end
		end
	end
	return seen, true
end

local function check(label, F, list)
	print("== " .. label)
	local problems = 0
	-- 1. overlaps: furniture with furniture, walls, the stair, kept-clear areas and the window bands
	for i, a in list do
		if blocks(a) and a.kind ~= "world" then
			for j = i + 1, #list do
				local b = list[j]
				if blocks(b) and hit(a.r, b.r) then problems += 1 print("  overlap: " .. a.name .. " / " .. b.name) end
			end
			for _, w in F.walls do if hit(a.r, w) then problems += 1 print("  in a wall: " .. a.name) end end
			for _, s in F.stair do if hit(a.r, s) then problems += 1 print("  on the stair: " .. a.name) end end
			for _, c in F.clear do if hit(a.r, c) then problems += 1 print("  in kept-clear (" .. c[5] .. "): " .. a.name) end end
			for _, b in BANDS do if hit(a.r, b) then problems += 1 print("  within 4 of glass (" .. b[5] .. "): " .. a.name) end end
		end
	end
	print("  overlaps, kept-clear, glass: " .. problems .. " problems")
	-- the floor: inside the outer walls, not walls, not the stair
	local blocked = newGrid(true)
	paint(blocked, { 0.6, 0.6, 69.4, 49.4 }, false)
	for _, w in F.walls do paint(blocked, w, true) end
	for _, s in F.stair do paint(blocked, s, true) end
	local floor = newGrid(false)
	for k = 1, NU * NV do floor[k] = not blocked[k] end
	for _, f in list do if blocks(f) then paint(blocked, f.r, true) end end
	-- 2. a 4-wide walk reaches every bit of free floor (a 4 x 4 square, 0.05 short for the grid)
	local h4 = math.floor((2 - 0.05) / STEP)
	local reach, ok = flood(erode(blocked, h4), F.seed)
	if not ok then print("  the seed isn't in open floor") end
	local swept = dilate(reach, h4)
	local pockets = {}
	local seenP = newGrid(false)
	for j = 0, NV - 1 do
		for i = 0, NU - 1 do
			local k = at(i, j)
			if floor[k] and not blocked[k] and not swept[k] and not seenP[k] then
				-- a pocket: its cells, its box
				local q, hh = { { i, j } }, 1
				seenP[k] = true
				local n, i0, i1, j0, j1 = 0, i, i, j, j
				while hh <= #q do
					local a, b = q[hh][1], q[hh][2]
					hh += 1
					n += 1
					i0, i1, j0, j1 = math.min(i0, a), math.max(i1, a), math.min(j0, b), math.max(j1, b)
					for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
						local x, y = a + d[1], b + d[2]
						if x >= 0 and x < NU and y >= 0 and y < NV then
							local kk = at(x, y)
							if floor[kk] and not blocked[kk] and not swept[kk] and not seenP[kk] then
								seenP[kk] = true
								table.insert(q, { x, y })
							end
						end
					end
				end
				table.insert(pockets, { n * STEP * STEP, i0 * STEP, j0 * STEP, (i1 + 1) * STEP, (j1 + 1) * STEP })
			end
		end
	end
	local big = 0
	for _, p in pockets do
		if p[1] >= 0.05 then
			big += 1
			print(string.format("  floor a 4-wide walk doesn't reach: %.2f sq at u %.1f-%.1f, v %.1f-%.1f", p[1], p[2], p[4], p[3], p[5]))
		end
	end
	print("  every free floor reached by a 4-wide walk: " .. (if big == 0 then "yes" else "no, " .. big .. " places"))
	-- 3. 6-wide walks (corridors, main aisles, the entrance): a 6 x 6 square from a to b
	local h6 = math.floor((3 - 0.05) / STEP)
	local reach6 = flood(erode(blocked, h6), F.seed6 or F.seed)
	for _, t in F.six or {} do
		local i, j = cell(t[2][1], t[2][2])
		print(string.format("  6-wide walk to %s: %s", t[1], if reach6[at(i, j)] then "yes" else "NO"))
	end
	-- 4. a 5 x 5 clear square in each restroom (for a wheelchair to turn)
	for _, rm in F.turn or {} do
		local r = rm[2]
		local found = nil
		local u = r[1]
		while u + 5 <= r[3] + 1e-6 and not found do
			local v = r[2]
			while v + 5 <= r[4] + 1e-6 and not found do
				local sq = { u, v, u + 5, v + 5 }
				local free = true
				for _, f in list do if blocks(f) and hit(sq, f.r) then free = false break end end
				if free then found = sq end
				v += 0.1
			end
			u += 0.1
		end
		print("  5 x 5 clear in " .. rm[1] .. ": " .. (if found then string.format("u %.1f-%.1f, v %.1f-%.1f", found[1], found[3], found[2], found[4]) else "NONE"))
	end
	-- 5. tall pieces (over 4.5): listed with what's behind them, to read against the glass rule
	for _, f in list do
		if f.high and f.high > 4.5 and f.kind ~= "flat" then print(string.format("  tall: %s (%.1f high) at u %.1f-%.1f, v %.1f-%.1f", f.name, f.high, f.r[1], f.r[3], f.r[2], f.r[4])) end
	end
end

GROUND.seed6 = { 10, 46.3 } -- 3 from the entrance's glass
GROUND.six = {
	{ "the corridor's far end (from the entrance)", { 66.4, 27.4 } },
	{ "the corridor at the walk's end", { 3.6, 27.4 } },
	{ "the open office's back aisle, first opening", { 11, 19.5 } },
	{ "the open office's back aisle, second opening", { 57, 19.5 } },
	{ "the aisle between groups 1 and 2", { 18, 8 } },
	{ "the aisle between groups 2 and 3", { 34, 8 } },
	{ "the aisle between groups 3 and 4", { 50, 8 } },
}
GROUND.turn = { { "the first restroom", { 31, 30.8, 40.5, 45.4 } }, { "the second restroom", { 40.7, 30.8, 50.2, 45.4 } } }
UPPER.six = {
	{ "the corridor's walk end", { 3.6, 27.4 } }, { "the corridor's far end", { 66.4, 27.4 } },
	{ "the upper hall", { 4, 40 } },
}
check("Ground floor", GROUND, GF)
check("Upper floor", UPPER, UF)

-- what's on each floor
local function count(list)
	local n = {}
	for _, f in list do n[f.lib] = (n[f.lib] or 0) + 1 end
	return n
end
print("== Chairs: ground " .. #CHAIRS.ground .. ", upper " .. #CHAIRS.upper)

----------------------------------------------------------------------------------------------------
-- Sheet 42
----------------------------------------------------------------------------------------------------
local C = {
	ink = "#1d1d1d", grey = "#555", paper = "#fbfaf7", wall = "#4a4d52", glassWall = "#a9c8db", glass = "#8fb3cc",
	frosted = "#d3e0e8", frame = "#3a3d42", reach = "#E07B00", light = "#ffd27a", stairFill = "#efe6d3",
	concrete = "#e4e1da", stone = "#ece6d8", tiles = "#dbe5ea", vinyl = "#e9dcc2", sealed = "#d6d6d1",
	oak = "#c9a46a", walnut = "#6b4a32", leather = "#b07a45", chairC = "#5d6670", fitting = "#c3c7cc",
	fittingEdge = "#6f747a", plant = "#5e8f4a", rug = "#6a6c70", cart = "#3f7f9f", band = "#8fb3cc",
}
local K = 10.5 -- px per stud
local out = {}
local function emit(s) table.insert(out, s) end
local function f1(n) return string.format("%.1f", n) end
local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end

local function plan(ox, oy, F, list, chairs, title, storey)
	-- u 0 on the right (the walk between the offices), v 0 at the bottom (Commerce Way), as sheet 41
	local function X(u) return ox + (W - u) * K end
	local function Y(v) return oy + (D - v) * K end
	local function rect(r, fill, extra)
		local x0, x1 = X(r[3]), X(r[1])
		local y0, y1 = Y(r[4]), Y(r[2])
		emit(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s" %s/>', f1(x0), f1(y0), f1(x1 - x0), f1(y1 - y0), fill, extra or ""))
	end
	local function label(u, v, s, size, extra)
		emit(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="middle" %s>%s</text>', f1(X(u)), f1(Y(v)), size, extra or 'fill="' .. C.ink .. '"', esc(s)))
	end
	emit(string.format('<text x="%s" y="%s" font-size="17" font-weight="700" fill="%s">%s</text>', f1(ox), f1(oy - 30), C.ink, esc(title)))
	-- floors
	for _, r in F.rooms do rect({ r[2], r[3], r[4], r[5] }, C[r[6]]) end
	for _, s in F.stair do rect(s, C.stairFill) end
	if storey == 1 then
		for i = 1, 9 do
			local vv = STAIR.foot + i * 1.16
			emit(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#8a6a3a" stroke-width="1"/>', f1(X(STAIR.u0)), f1(Y(vv)), f1(X(STAIR.mid[1])), f1(Y(vv))))
		end
		label(19.1, 36.6, "stair up", 10, 'fill="#6b5440" font-weight="700"')
	else
		label(19.1, 37.2, "stair", 10, 'fill="#6b5440" font-weight="700"')
		label(19.1, 35.9, "open below", 8, 'fill="#6b5440"')
	end
	-- the window bands (4 kept free along the glass), light blue
	for _, b in BANDS do rect(b, C.band, 'fill-opacity="0.13"') end
	-- kept-clear areas
	for _, c in F.clear do rect(c, C.reach, 'fill-opacity="0.10" stroke="' .. C.reach .. '" stroke-width="1" stroke-dasharray="4 3"') end
	-- furniture
	for _, f in list do
		local r = f.r
		if f.name == "Rug" then
			rect(r, C.rug, 'fill-opacity="0.35" stroke="#444" stroke-width="0.8"')
		end
	end
	for _, f in list do
		local r = f.r
		if f.kind == "spot" then
			rect(r, "none", 'stroke="#7d8086" stroke-width="1" stroke-dasharray="1.5 2.5"')
			local t = f.extra.top
			if f.name == "Copier" then
				rect(t, "#e8e8e4", 'stroke="#333" stroke-width="1.2"')
				rect({ t[1] + 0.4, t[2] + 1.8, t[3] - 0.4, t[4] - 0.3 }, "#9aa0a6")
			elseif f.name == "Reception" then
				rect(t, C.walnut, 'stroke="#2b2b2b" stroke-width="1"')
				rect({ t[1], 38.6, t[3], 40 }, "#8a6a4a", 'stroke="#2b2b2b" stroke-width="0.6"')
			else
				rect(t, C.oak, 'stroke="#5a4a32" stroke-width="1"')
				if string.sub(f.name, 1, 10) == "Desk group" then
					-- the screen between facing desks, the computers
					rect({ t[1], (t[2] + t[4]) / 2 - 0.08, t[3], (t[2] + t[4]) / 2 + 0.08 }, "#40464d")
					for _, cu in { t[1] + 2.5, t[1] + 7.5 } do
						rect({ cu - 0.9, t[2] + 1.6, cu + 0.9, t[2] + 1.9 }, "#2b2f33")
						rect({ cu - 0.9, t[4] - 1.9, cu + 0.9, t[4] - 1.6 }, "#2b2f33")
					end
				elseif string.sub(f.name, 1, 4) == "Desk" then
					rect({ (t[1] + t[3]) / 2 - 0.9, t[2] + 0.3, (t[1] + t[3]) / 2 + 0.9, t[2] + 0.6 }, "#2b2f33")
				end
			end
		elseif f.kind == "fitting" then
			if f.name == "Stalls" then
				rect(r, "#f2f4f5", 'stroke="#55606a" stroke-width="1.2"')
				-- the accessible stall toward the lot side, the second toward the door
				local mid = r[2] + 3.3
				rect({ r[1], mid - 0.08, r[3], mid + 0.08 }, "#55606a")
				local wallU = if r[1] < 40 then r[1] else r[3]
				for _, vv in { (r[2] + mid) / 2, (mid + r[4]) / 2 } do
					local u0 = if wallU == r[1] then r[1] else r[3] - 2.9
					rect({ u0, vv - 0.7, u0 + 2.9, vv + 0.7 }, "#ffffff", 'stroke="#55606a" stroke-width="0.8" rx="3"')
				end
				label((r[1] + r[3]) / 2, r[4] - 1.2, "accessible", 8, 'fill="#55606a"')
			elseif f.name == "Bookshelf" or f.name == "Shelving" then
				rect(r, if f.name == "Bookshelf" then C.walnut else C.fitting, 'stroke="#333" stroke-width="1"')
			elseif f.name == "Kitchenette" then
				rect(r, "#d9d6cf", 'stroke="#333" stroke-width="1"')
				rect({ r[1] + 0.4, 37.6, r[3] - 0.4, 40 }, "#b8c4cc", 'stroke="#555" stroke-width="0.6"') -- the sink
				rect({ r[1] + 0.2, r[2] + 0.2, r[3] - 0.2, r[2] + 2.6 }, "#f0f0ec", 'stroke="#555" stroke-width="0.6"') -- the fridge under
			elseif f.name == "Vanity" then
				rect(r, "#e8e4dc", 'stroke="#333" stroke-width="1"')
				local cu = (r[1] + r[3]) / 2
				emit(string.format('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="#ffffff" stroke="#55606a" stroke-width="0.8"/>', f1(X(cu)), f1(Y(31.9)), f1(0.9 * K), f1(0.6 * K)))
			else
				rect(r, C.fitting, 'stroke="' .. C.fittingEdge .. '" stroke-width="1"')
			end
		elseif f.kind == "piece" then
			if f.name == "Plant" then
				local cu, cv = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2
				emit(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="#2f5226" stroke-width="1"/>', f1(X(cu)), f1(Y(cv)), f1(0.95 * K), C.plant))
			elseif f.name == "Armchair" then
				local cu, cv = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2
				rect(r, "none", 'stroke="#7d8086" stroke-width="0.8" stroke-dasharray="1.5 2.5"')
				rect({ cu - 1.75, cv - 1.75, cu + 1.75, cv + 1.75 }, C.leather, 'stroke="#5a3a20" stroke-width="1" rx="4"')
			elseif f.name == "Side table" then
				local cu, cv = r[3] - 1.3, (r[2] + r[4]) / 2
				emit(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="#2b2b2b" stroke-width="1"/>', f1(X(cu)), f1(Y(cv)), f1(1.2 * K), C.walnut))
			else
				rect(r, C.fitting, 'stroke="' .. C.fittingEdge .. '" stroke-width="1"')
			end
		elseif f.kind == "cart" then
			rect(r, C.cart, 'fill-opacity="0.25" stroke="' .. C.cart .. '" stroke-width="1.2" stroke-dasharray="3 2"')
			label((r[1] + r[3]) / 2, (r[2] + r[4]) / 2, "cart", 9, 'fill="#22323c"')
		elseif f.kind == "world" then
			rect(r, "#6f7277", 'stroke="#333" stroke-width="1"')
			label((r[1] + r[3]) / 2, (r[2] + r[4]) / 2, "roof", 8, 'fill="#ffffff"')
		elseif f.kind == "flat" and f.r[3] > f.r[1] and f.name ~= "Rug" then
			rect(r, if f.name == "Print" then "#8a4f7d" else "#2b2f33")
		end
	end
	-- chairs
	for _, ch in chairs do
		local u, v = ch[1], ch[2]
		rect({ u - 0.8, v - 0.8, u + 0.8, v + 0.8 }, C.chairC, 'rx="3"')
		local back = { ["+v"] = { u - 0.8, v - 0.8, u + 0.8, v - 0.55 }, ["-v"] = { u - 0.8, v + 0.55, u + 0.8, v + 0.8 },
			["+u"] = { u - 0.8, v - 0.8, u - 0.55, v + 0.8 }, ["-u"] = { u + 0.55, v - 0.8, u + 0.8, v + 0.8 } }
		rect(back[ch[3]], "#2b2f33")
	end
	-- walls, outer glass
	for _, w in F.walls do rect(w, if w[5] == "glass" then C.glassWall else C.wall, if w[5] == "glass" then 'stroke="#5f8aa8" stroke-width="0.6"' else "") end
	rect({ 0, 0, W, D }, "none", 'stroke="' .. C.frame .. '" stroke-width="' .. f1(0.6 * K) .. '"')
	if storey == 1 then
		rect({ 7, D - 0.3, 13, D + 0.3 }, "#ece6d8")
		rect({ -0.3, 40.5, 0.3, 44.5 }, "#ece6d8")
		rect({ 15, 44, 15.4, 48 }, "#ece6d8")
		rect({ 15, D - 0.3, 50, D + 0.3 }, C.frosted)
	end
	-- the lights (World's)
	for _, l in F.lights do
		emit(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="#2b2b2b" stroke-width="1"/>', f1(X(l[1])), f1(Y(l[2])), f1(0.7 * K), C.light))
	end
	-- room names
	local function nameAt(u, v, s, size) label(u, v, s, size or 11, 'fill="' .. C.ink .. '" font-weight="700"') end
	local function noteAt(u, v, s, size) label(u, v, s, size or 9, 'fill="' .. C.grey .. '"') end
	if storey == 1 then
		nameAt(35, 22.3, "Open office · 16 desks in four groups")
		noteAt(35, 20.9, "polished concrete")
		nameAt(42, 27.4, "Corridor · stone tiles", 10)
		nameAt(5.2, 37.0, "Lobby", 10); noteAt(5.2, 35.8, "stone tiles", 8)
		noteAt(11, 41.6, "reception", 8)
		nameAt(38.3, 34.5, "Restroom", 9); nameAt(45.4, 34.5, "Restroom", 9)
		nameAt(57.5, 48.5, "Break room · tiles", 9)
		noteAt(61.2, 44.85, "table for eight", 8)
		noteAt(51.9, 46.3, "kitchenette", 8)
		nameAt(22.6, 47.6, "Cleaning store · sealed concrete", 8)
		label(21.6, 43.0, "shelving", 8, 'fill="#1d1d1d"')
		noteAt(25.2, 37.5, "mop sink", 8)
		noteAt(40.35, 29.4, "print", 8); noteAt(54.4, 31.9, "print", 8)
		noteAt(26.6, 26.6, "stair's foot", 8)
	else
		for i, c in CENTRES do
			nameAt(c, 3.4, "Office " .. i, 10)
			noteAt(c, 2.1, "wood-look vinyl", 8)
		end
		nameAt(42, 27.4, "Corridor · stone tiles", 10)
		nameAt(6.2, 47.2, "Upper hall · stone tiles", 9)
		nameAt(44, 48.6, "Meeting room · wood-look vinyl", 9)
		noteAt(43.5, 34.0, "rug under the table", 8)
		noteAt(32.2, 40, "screen", 8)
		nameAt(63.4, 47.2, "Copy and supply", 9); noteAt(63.4, 45.9, "sealed concrete", 8)
		noteAt(58.9, 34.9, "copier", 8)
		noteAt(43.5, 31.9, "print", 8); noteAt(35.0, 25.4, "print", 8)
		noteAt(26.9, 26.6, "stair's head", 8)
	end
	-- the faces
	label(35, -1.6, "Commerce Way side (glass)", 10, 'fill="' .. C.grey .. '"')
	label(35, D + 1.6, if storey == 1 then "the lot side: glass, frosted behind the store and restrooms, the entrance" else "the lot side (glass)", 10, 'fill="' .. C.grey .. '"')
	emit(string.format('<text x="%s" y="%s" font-size="10" fill="%s" text-anchor="middle" transform="rotate(90 %s %s)">the walk between the offices (glass%s)</text>',
		f1(X(0) + 16), f1(Y(25)), C.grey, f1(X(0) + 16), f1(Y(25)), if storey == 1 then ", the side door" else ""))
	-- key walking numbers
	local function dimU(u0, u1, v, s)
		emit(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1" marker-start="url(#tick)" marker-end="url(#tick)"/>', f1(X(u0)), f1(Y(v)), f1(X(u1)), f1(Y(v)), C.reach))
		label((u0 + u1) / 2, v + 0.9, s, 9, 'fill="#a85a00" font-weight="700"')
	end
	local function dimV(u, v0, v1, s)
		emit(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1" marker-start="url(#tick)" marker-end="url(#tick)"/>', f1(X(u)), f1(Y(v0)), f1(X(u)), f1(Y(v1)), C.reach))
		label(u - 1.1, (v0 + v1) / 2, s, 9, 'fill="#a85a00" font-weight="700"')
	end
	if storey == 1 then
		dimV(10, 0.6, 4.6, "4"); dimU(15, 21, 10.2, "6"); dimV(30, 15.8, 24, "8.2")
		dimU(0.6, 10, 38.6, "9.4")
		dimU(53.2, 57.2, 34.0, "4"); dimU(36, 40.5, 42, "4.5"); dimU(40.7, 45.2, 42, "4.5")
		dimU(65.2, 69.4, 40.9, "4.2")
		dimU(23.2, 27.2, 35.8, "4")
	else
		dimU(17.9, CENTRES[2] - 2.5, 9.0, "5.9")
		dimV(CENTRES[3], 13.4, 19, "5.6")
		dimU(0.6, 9.8, 34.8, "9.2")
		dimV(37, 30.8, 35.1, "4.3"); dimU(51.5, 57, 40.1, "5.5")
		dimU(59.4, 63.4, 40, "4")
	end
end

local SW, SH = 1640, 1270
emit(string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif">', SW, SH, SW, SH))
emit('<defs><marker id="tick" viewBox="0 0 2 10" refX="1" refY="5" markerWidth="2" markerHeight="10" orient="auto"><rect width="2" height="10" fill="#E07B00"/></marker></defs>')
emit(string.format('<rect width="%d" height="%d" fill="%s"/>', SW, SH, C.paper))
emit('<text x="40" y="44" font-size="24" font-weight="700" fill="#1d1d1d">Sheet 42 · Site 23\'s offices, furnished (Interior Design, for Julie)</text>')
emit('<text x="40" y="70" font-size="13" fill="#555">Office A\'s two storeys; office B is its mirror image. The walking room is the one agreed with World Development, and every piece passes it (orange numbers are the narrowest walks).</text>')
emit('<text x="40" y="90" font-size="13" fill="#555">Orange dashes: kept clear inside doors and at the stair. Blue band: the 4 kept free along the glass. Dotted: each desk and table with its 3 for chairs. Yellow dots: World\'s 16 lights. Plum bars: framed prints.</text>')
plan(40, 140, GROUND, GF, CHAIRS.ground, "Ground floor", 1)
plan(40 + W * K + 60, 140, UPPER, UF, CHAIRS.upper, "Upper floor", 2)

-- the key: what each piece is, reused or new
local rows = {
	{ "Ground floor", "" },
	{ "Open office", "16 desks as four benches of four: Enterprise Center's oak-top desks, a low screen between facing desks; 16 CateringConferenceChair; 16 DeskComputer" },
	{ "Lobby", "Reception: Collision & Recovery's counter (walnut, quartz top, a lowered end toward the entrance), DeskComputer, a CateringConferenceChair; a name board in the office's colour; HousePlant" },
	{ "Restrooms (two)", "Travel Center's two stalls (the accessible one toward the lot side), 5 deep; SawyerToilet x2, GrabBar, paper holders; SawyerVanity, mirror and hand dryer by the door" },
	{ "Break room", "The Academy's counter: CateringMiniFridge under it, a sink with TradeFaucet, CateringMicrowave and TCCoffeeBrewer on top; a table for eight in BreakroomTable's design (8 x 3); 8 EventBanquetChair; a notice board; HousePlant" },
	{ "Cleaning store", "Collision & Recovery's shelving under the landing; Copper Spoon's mop sink and bucket by the restroom wall; Gameplay's cart where the headroom is 9 or more" },
	{ "Upper floor", "" },
	{ "Offices 1 to 4", "Enterprise Center's desk facing the door, DeskComputer, 3 CateringConferenceChair; UrbanLivingBookshelf on the partition; UrbanLivingArmchair by the door; UrbanLivingSkylinePrint; UrbanLivingTableClock on the desk's front corner" },
	{ "Upper hall", "Two UrbanLivingArmchair and an UrbanLivingSideTable by the stair's glass, looking out over the walk" },
	{ "Meeting room", "Enterprise Center's meeting table (10 x 4); 10 CateringConferenceChair; UrbanLivingRug under it; a screen on the stair's wall; a whiteboard; HousePlant" },
	{ "Copy and supply", "NEW: one office copier; TCStockShelving on the partition; the upstairs cart's place; World's roof hatch" },
	{ "Both floors", "" },
	{ "Prints", "UrbanLivingSkylinePrint between the restroom doors; NaturalRetreatBotanicalPrint over the break room's plant and between offices 2 and 3; ModernComfortAbstractPrint in the meeting room" },
	{ "Shelf stock", "four to a shelf with a few gaps. NEW: copy paper reams and ring binders, with Props' DocumentBox as the archive boxes (copy room); spray cleaners, toilet-roll packs, floor-cleaner jugs (store)" },
}
local y = 140 + D * K + 70
emit(string.format('<text x="40" y="%d" font-size="16" font-weight="700" fill="#1d1d1d">What goes where (all from the library or the home catalog, except the copier and the shelf stock)</text>', y))
y += 26
for _, r in rows do
	if r[2] == "" then
		emit(string.format('<text x="40" y="%d" font-size="13" font-weight="700" fill="#a85a00">%s</text>', y, esc(r[1])))
	else
		emit(string.format('<text x="58" y="%d" font-size="12.5" font-weight="700" fill="#1d1d1d">%s</text>', y, esc(r[1])))
		emit(string.format('<text x="210" y="%d" font-size="12.5" fill="#333">%s</text>', y, esc(r[2])))
	end
	y += 21
end
y += 8
emit(string.format('<text x="40" y="%d" font-size="12.5" fill="#555">Floors as World\'s sheet 41 (proposed by Interior Design): polished concrete, stone tiles, tiles, wood-look vinyl, sealed concrete; no rugs but the one under the meeting table. No blinds: the panes stay clear to wash and show the offices. No new lights: World\'s 16, none casting shadows.</text>', y))
emit("</svg>")
fs.writeFile("docs/world/westbridge/42-office-park-furnishing.svg", table.concat(out, "\n"))
print("wrote docs/world/westbridge/42-office-park-furnishing.svg")
