--!strict
-- (Level 15, rowing; agreed with Transportation & Logistics, 2026-12-28; not in Studio yet) What World adds at Commons Lake for rowing, as numbers: the lap, the nine
-- buoys, the boat's start, the Row button's place and the "Rowing" sign. Julie's decisions of 2026-12-24
-- (docs/gameplay/ROWING_PLAN.md section 8): nine small buoys, eight just inside the lap and one in the middle, seen at
-- night; a sign at the deck; the Row button at the deck's far end, out of the run club's way. Nothing already at the
-- lake moves, the deck's railing included. Transportation & Logistics checks the courses against the shore and may move
-- a buoy (docs/world/LAKE_ROWING.md). LakeRowing.luau builds these; tools/westbridge-plan/lake-rowing.luau checks and
-- draws them. No requires and no Roblox APIs (Lune).
-- Coordinates in studs, north is -Z.

local RW = {}

-- The lake as built (Commons.luau): the basin, the water's top, the deck from the north path, its railing on both
-- sides and across the far end (posts at x -114.75 and -105.25, z -654 and -635.25).
RW.LAKE = { x0 = -175, x1 = -45, z0 = -655, z1 = -540, r = 14 }
RW.WATER_Y = -0.75
RW.DECK = { x0 = -115, x1 = -105, z0 = -657, z1 = -635, top = 0.6, railX = { -114.75, -105.25 }, railZ = -635.25, entryZ = -654 }
-- the side railings' inner faces (Studio, 2026-12-28: each 0.47 thick round its posts' line)
RW.DECK.railIn = { -114.515, -105.485 }
-- The run club's lake route passes the deck on the lake path, along z -658 (Config/Events, WB_LAKE_ROUTE)
RW.RUN_Z = -658

-- The lap: the longest level oval whose every point keeps the boat's middle 9 from the shore and the deck
-- (Transportation & Logistics' rule), read in Studio's Edit on 2026-12-28 from a 1-stud map of the open water (the
-- shore's grass and earth, its rocks and reeds, the deck): 252.2 round, the lap Gameplay's four courses were worked
-- out from. Its north end passes 9.1 off the deck's end; its closest point to the shore, at the west end, is 8.7 on
-- the map's 1-stud grid.
RW.LAP = { x = -114, z = -596.5, ax = 49.5, az = 29.5, length = 252.2 }

-- The buoys: eight at equal distances round the lap (31.5 apart), half a gap either side of the boat's start, each 6
-- in from the lap, so a boat rowing round them on the lap (10.5 across with its oars out) passes outside with room;
-- numbered clockwise seen from above (north up), from the deck. The ninth stands at the lap's middle, for the figure
-- eight. Each is 16.4 or more from the shore, a rock or a reed (read in Studio, 2026-12-28).
RW.INSET = 6
RW.BUOYS = {
	{ x = -95.91, z = -617.78 },
	{ x = -73.05, z = -604.15 },
	{ x = -77.35, z = -584.14 },
	{ x = -103.15, z = -573.77 },
	{ x = -132.09, z = -575.22 },
	{ x = -154.95, z = -588.85 },
	{ x = -150.65, z = -608.86 },
	{ x = -124.85, z = -619.23 },
	{ x = -114.00, z = -596.50, middle = true },
}

-- Where the boat starts: on the lap where it crosses the deck's middle line, just past the deck's end, heading along the
-- lap toward buoy 1 (east; 93 degrees from north toward east). Transportation & Logistics' to settle.
RW.START = { x = -110, z = -625.9, heading = 93 }

-- The Row button's place: the deck's far end, its middle, 1.35 in from the end railing, at a player's chest. 21 from
-- the run club's route on the path. Gameplay puts its button on the invisible RowPoint here.
RW.ROW = { x = -110, y = 3.2, z = -636.6 }

-- The sign: a timber post on the deck's west side just inside its entrance, the board on top, "Rowing" on both faces
-- (toward the path, north, and down the deck, south), in the Commons' civic green and cream serif, under a timber
-- cap. The cap is 0.26 clear of the west railing; 6.3 of the deck is left beside it to walk; 4.7 from the run route.
RW.SIGN = { x = -113.0, z = -653.3, post = 0.36, w = 2.4, h = 0.9, y0 = 3.3, thick = 0.16, text = "Rowing" }

-- The buoys' look: an inflatable racing mark, a smooth glossy body with a domed top, a dark collar at the waterline and
-- a reflective band near the top that glows a little at night (Neon), so it shows without a light of its own. 1.5
-- across and 2.45 out of the water. Orange round the lap; the middle one yellow, so it reads as the figure eight's
-- mark. Nothing collides or casts a shadow; boats pass through them.
RW.BUOY = {
	d = 1.5,
	under = 0.5, -- under the water
	body = 1.7, -- the body's height out of the water; the dome adds half the width
	color = { 255, 112, 32 },
	middleColor = { 242, 196, 40 },
	collar = { 52, 50, 48 },
	band = { y = 1.0, h = 0.22, color = { 218, 218, 206 } }, -- y: its bottom, above the water
}

return RW
