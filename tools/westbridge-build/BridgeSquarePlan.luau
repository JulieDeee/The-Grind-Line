--!nocheck
-- Bridge Square's design: the one source the plan (tools/westbridge-plan/bridge-square.luau, its checks and
-- picture) and the builder (BridgeSquare.luau) both read, so what's built is what was agreed
-- (docs/world/OUTDOOR_SPACES_AND_CORNER_SHOP.md section 3). Plain Luau, no Roblox types: it runs in Lune and in
-- ServerStorage.WestbridgeKit. World x, z in studs, north is -Z.

----------------------------------------------------------------------------------------------------
-- The design
----------------------------------------------------------------------------------------------------
-- (its pavers run on to the backs of the boulevard's and Market Street's sidewalks, x 30 and z -1024, so no strip
-- of grass is left between)
local SQ = { x0 = 30, x1 = 190, z0 = -1024, z1 = -910 } -- warm pavers (the Enterprise Center's: 216,205,180)
SQ.KERB = 1.5 -- a sandstone band round the edge
-- the streets beside it (the greybox's): Market Street's asphalt and sidewalks, the boulevard's
local MARKET = { asphalt = { -1051, -1029 }, south = { -1029, -1024 }, north = { -1056, -1051 } }
local BLVD = { asphalt = 24, walk = 30 } -- the east half: asphalt to x 24, sidewalk to 30
local REST = { x0 = 40, x1 = 190, z0 = -905, z1 = -862 } -- Restaurant row (site 17), not built

-- The fountain in the middle: a round sandstone basin, Maplewood Park's generated two-tier fountain at
-- its centre (1.6 times), water; a clear ring of 6 round it (Gameplay), its outer edge a darker band
SQ.FOUNTAIN = { x = 111, z = -966, r = 11, ring = 6 }
-- An invisible wall over the basin so nobody climbs the fountain (QA, 2026-12-28): off until Executive Development's yes
SQ.FOUNTAIN_GUARD = false
-- The open piece for markets and events, washed in parts (Gameplay: about 60 x 40, level, free of tables,
-- planters and the townspeople's paths)
SQ.EVENT = { x0 = 138, x1 = 178, z0 = -998, z1 = -938 }
-- Where people walk (kept clear of the event piece): along Market Street, along the south, in from the
-- boulevard to the fountain, round the fountain, and between the fountain and the event piece
SQ.PATHS = {
	{ "Market Street promenade", 32, -1022, 190, -1006 },
	{ "the south walk (Restaurant row's terraces later)", 32, -930, 190, -910 },
	{ "in from the boulevard", 32, -978, 94, -954 },
	{ "between the fountain and the event piece", 128, -1006, 138, -930 },
}
-- The sitting area, in one place (Gameplay): eight tables with four chairs each and four benches, square to
-- the square's edges, every one 4 or more clear on at least two sides
SQ.TABLES = {}
for _, z in { -998, -986 } do
	for _, x in { 57, 67, 77, 87 } do table.insert(SQ.TABLES, { x, z }) end
end
SQ.TABLE_SET = 4.4 -- a table and its four chairs, across
SQ.SIT_BENCHES = { { 57, -1004.6 }, { 67, -1004.6 }, { 77, -1004.6 }, { 87, -1004.6 } } -- facing south
-- Raised planters: flat painted sides (cream), a sandstone coping, Maplewood's dense planting; each
-- reached from two sides or more (Gameplay: their sides could be painted later)
SQ.PLANTERS = {
	{ "the boulevard's entrance, north", 36, -984, 48, -979 }, { "the boulevard's entrance, south", 36, -953, 48, -948 },
	{ "the south garden, west", 54, -949, 70, -944 }, { "the south garden, east", 76, -949, 92, -944 },
	{ "the north-east corner", 180, -1004, 188, -1000 }, { "the south-east corner", 180, -944, 188, -940 },
}
-- The planters' flowers kept inside their sides (Executive Development, 2026-12-28: in S7 leaves came out
-- through the cream sides under the coping). Each clump, as placed, is measured by rays and moved in just enough
-- that nothing under the coping passes the side's outer face, nor anything in the coping its edge, less `margin`.
-- `shrink`: a clump wider than its planter even in the middle (the two corner planters' Daisies, 3.2 inside) is
-- made only as much smaller as it needs; false leaves it in the middle, 0.3 to 0.4 out. No clump comes out.
-- nil puts back the planting as first built (2026-12-28, 03:26).
SQ.CLUMPS_INSIDE = { margin = 0.05, shrink = true }
-- Benches beyond the sitting area: round the fountain (outside its ring, facing in), by the south garden,
-- and four movable ones on the south walk until the terraces come
-- (Julie, 2026-12-31: "approve the restaurant row drawings", APPROVALS_2026-12-31.md item 6) Restaurant Row's terraces
-- take the south walk: its four movable benches go, and two bins move 8 south into the tree line (SQ.BINS)
SQ.TERRACES = true
local function round(r, deg) return { 111 + r * math.cos(math.rad(deg)), -966 + r * math.sin(math.rad(deg)) } end
SQ.BENCHES = {
	-- (round the fountain: two north of it and two south, at 19 from its middle, facing it)
	{ 62, -951, 62, -966 }, { 84, -951, 84, -966 },
}
SQ.WALK_BENCHES = { { 53, -926, 53, -940 }, { 89, -926, 89, -940 }, { 133, -926, 133, -940 }, { 169, -926, 169, -940 } }
if not SQ.TERRACES then
	for _, b in SQ.WALK_BENCHES do table.insert(SQ.BENCHES, b) end
end
for _, a in { 70, 110, 250, 290 } do
	local q = round(19, a)
	table.insert(SQ.BENCHES, 1, { q[1], q[2], 111, -966 })
end
-- Trees in tree grates (4 x 4, flush): maples, a quarter smaller near the walks (Julie, 2026-12-26)
SQ.TREES = {}
for _, x in { 44, 62, 80, 98, 124, 142, 160, 178 } do
	table.insert(SQ.TREES, { "Maple", x, -1013 }) -- along Market Street
	table.insert(SQ.TREES, { "Maple", x, -934 }) -- along the south walk
end
for _, t in { { 62, -992 }, { 82, -992 }, { 184, -985 }, { 184, -951 } } do table.insert(SQ.TREES, { "Maple", t[1], t[2] }) end
SQ.TRI = { Maple = 8558 }
-- The maples' crowns (Executive Development, 2026-12-28): the same tree and crown on a taller clear trunk, so the
-- lowest leaves are `clear` above the paving where people walk or sit; `share` 0.8 makes the crown a fifth smaller
-- as well. Julie chooses in the morning: nil puts back the maples as first built (2026-12-28, 03:26), whose leaves
-- hang to head height over the walks and seats.
SQ.MAPLE_CROWN = { share = 1, clear = 8 }
-- Lamps: Westbridge's cast-iron street lamp, full size (13); one light each, range 18, no shadows (at most 16)
SQ.LAMPS = {
	{ 53, -1013 }, { 89, -1013 }, { 133, -1013 }, { 169, -1013 }, -- between the Market Street trees
	{ 53, -934 }, { 89, -934 }, { 133, -934 }, { 169, -934 }, -- between the south trees
	round(18.5, 45), round(18.5, 135), round(18.5, 225), round(18.5, 315), -- round the fountain, outside its ring
}
SQ.BINS = { { 52, -1004.6 }, { 92, -1004.6 }, { 111 + 15.2, -966 - 11 }, { 111 - 15.2, -966 + 11 }, { 72, -926 }, { 151, -926 } }
-- (the terraces) two bins move 8 south into the tree line, between the grates; SQ.BINS_BEFORE keeps where they stood
SQ.BINS_MOVED = { [5] = { 71, -934 }, [6] = { 151, -934 } }
SQ.BINS_BEFORE = {}
if SQ.TERRACES then
	for i, to in SQ.BINS_MOVED do
		SQ.BINS_BEFORE[i] = SQ.BINS[i]
		SQ.BINS[i] = to
	end
end
-- Bollards at the square's two openings: no cars (Gameplay). T&L (2026-12-28): Premier Automotive's,
-- 0.64 thick and 4.9 apart (4.26 clear: a player walks through, the narrowest car, 6.4, can't); the
-- mid-block crossing's landing with the gap on the axis, and four across the way in from the boulevard
-- between its two planters (z -979 to -953), 5.2 apart. None at the junction crossing: it lands on the
-- boulevard's sidewalk. (A pickup clears a 0.6 kerb, so the square isn't sealed; T&L and World: the
-- openings only.)
SQ.BOLLARD = 0.64
-- Julie, 2026-12-28 ("yes to all", APPROVALS_2026-12-28.md number 5): the planters' sides in stone, the same sandstone as
-- their coping and the square's band ("cream" puts back the painted cream sides as first built), and the eight posts black,
-- a smooth near-black leaned a touch warm, not Metal ("steel" puts back the smooth grey). Metal reads brass on phones, and
-- a cool dark grey reads navy in the shade.
SQ.PLANTER_SIDES = "stone"
SQ.POSTS = "black"
SQ.BOLLARDS = {
	{ 103.65, -1022.6 }, { 108.55, -1022.6 }, { 113.45, -1022.6 }, { 118.35, -1022.6 },
	{ 37, -973.8 }, { 37, -968.6 }, { 37, -963.4 }, { 37, -958.2 },
}
-- Crossings, agreed with T&L (2026-12-28): 6 wide, painted as Maplewood's, kerb ramps let into the
-- sidewalk (as at Linden Court), stop lines; World paints them with the square, and T&L adds them to
-- Traffic.CROSSWALKS under these names when Westbridge's traffic starts (nothing in Config now).
-- { name, x0, x1, z0, z1, stop lines { x0, x1, z0, z1 } }
SQ.CROSSINGS = {
	{ "MarketEast", 24, 30, -1051, -1029, { { 31.1, 31.7, -1051, -1040 } } }, -- the boulevard sidewalk's own line; westbound stop line x 31.4
	{ "MarketSquare", 108, 114, -1051, -1029, { { 105.7, 106.3, -1040, -1029 }, { 115.7, 116.3, -1051, -1040 } } },
	{ "BoulevardMarketSouth", -24, 24, -1024, -1018, { { 3, 24, -1016.9, -1016.3 } } }, -- northbound stop line z -1016.6
}
-- The greybox leaves out the sidewalk's four corner pieces at the junction (the boulevard's sidewalks stop at
-- z -1024 and -1056, Market's start at x 30): the crossings land on them, so they're filled with it
SQ.CORNERS = { { 24, 30, -1029, -1024 }, { 24, 30, -1056, -1051 }, { -30, -24, -1029, -1024 }, { -30, -24, -1056, -1051 } } -- (the fourth, north-west, has no crossing yet: filled so the junction looks finished, T&L)
-- Room for a café's outdoor tables (Julie, 2026-12-28: Ms. Sterling "could be a cafe if were going to have
-- one in downtown"). Space only: no café is planned or approved. On the south walk, on the fountain's
-- axis, in front of the middle of Restaurant row; a walk of 6 is left between it and the tree grates.
SQ.CAFE = { x0 = 95, x1 = 127, z0 = -926, z1 = -911.5 }
-- Work areas, shown on the picture for Julie (Gameplay's proposal, docs/gameplay/PARK_SHOP_SQUARE_JOBS.md):
-- Square Wash does one part a visit, with the fountain's ring each time
SQ.WASH = {
	{ "Wash 1: the promenade", 31.5, -1022.5, 188.5, -1006 },
	{ "Wash 2: the event space", 138, -998, 178, -938 },
	{ "Wash 3: the sitting area and the way in", 31.5, -1006, 128, -954 },
	{ "Wash 4: the south garden and walk", 31.5, -954, 188.5, -911.5 },
}
-- Market Day Setup's six stall tables (8 x 3) and 24 chairs, on the event space
SQ.STALLS = {}
for _, x in { 147, 169 } do
	for _, z in { -984, -968, -952 } do table.insert(SQ.STALLS, { x, z }) end
end
return { SQ = SQ, MARKET = MARKET, BLVD = BLVD, REST = REST }
