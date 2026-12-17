--!strict
-- Site 36, Westbridge Transportation & Logistics Academy: the layout for Class A and Class B
-- (revised 2026-12-16 for tractor-trailers). World studs; x east, z south (north is -z).
-- Shared by academy-check.luau (the clearance checks) and academy-site.luau (picture 15).
-- Planning only: nothing in the game reads this.

local L = {}

L.EDGE = -700 -- the world's west edge (invisible wall)
L.SITE = { x0 = -698, x1 = -594, z0 = -876, z1 = -460 } -- 104 x 416, approved 2026-12-16
L.PLANT = { x0 = -698, x1 = -695, z0 = -876, z1 = -460 } -- solid fence on x -698, hedge and tall trees
L.FENCE = -598 -- east fence; the frontage walk is x -598..-594
L.WALK = { x0 = -598, x1 = -594, z0 = -876, z1 = -460 }
L.PAVE = { x0 = -695, x1 = -598 } -- usable width 97

-- The academy building and the training warehouse, one building on the quiet north end
L.ACAD = { x0 = -695, x1 = -647, z0 = -876, z1 = -832 } -- 48 x 44, two storeys
L.WH = { x0 = -695, x1 = -647, z0 = -832, z1 = -780 } -- 48 x 52 training warehouse
L.DOCK_FACE = -780 -- docks on the warehouse's south face, facing the yard
L.DOCKS = { -686, -672 } -- dock door centres, 14 apart (doors 9 x 10.8, dock height 3.8)
L.GROUND_DOOR = -656 -- ground-level door centre (9 wide), at the head of the return lane

-- Car park and gate 1 (cars, on foot, bicycles), as approved
L.LOT = { x0 = -641, x1 = -598, z0 = -876, z1 = -790 }
L.GATE1 = { z0 = -832, z1 = -818 }
L.LOT_FENCE = -790 -- the car park's south fence; the truck court starts here

-- Gate 2 (trucks and vans), straight across from Commerce Way, as approved
L.GATE2 = { z0 = -784, z1 = -756 }
L.TRUCKS = { x0 = -695, x1 = -598, z0 = -790, z1 = -460 } -- the truck court and yard (paving)

-- One-way loop: in at gate 2, south through the inspection bay to the fleet shed; out of the
-- shed, north up the return lane, right at the court, out at gate 2 (or back onto a dock).
L.RETURN = { x0 = -661, x1 = -646, z0 = -734, z1 = -512 } -- northbound lane, 15 wide, between the pad and the inspection bay

-- Inspection and securement bay: covered, drive-through southbound, straight in from gate 2
L.INSPECT = { x0 = -645, x1 = -625, z0 = -668, z1 = -608 } -- 20 x 60 lane under the canopy
L.SECURE = { x0 = -623, x1 = -599, z0 = -668, z1 = -608 } -- securement station: flatbed deck, gear, forklift
L.DECK = { x0 = -616, x1 = -606.5, z0 = -661, z1 = -628 } -- static 33-ft flatbed deck, 9.5 wide

-- Skills pad (Class A and B on one pad, as on the real test): two coned lanes side by side.
-- Its north end is shared with the docks' apron, so the pad and the docks take turns.
L.PAD = { x0 = -695, x1 = -661, z0 = -734, z1 = -562 } -- 34 x 172 including the clear ends
L.ALLEY = { x0 = -691, x1 = -677, z0 = -700, z1 = -566 } -- 14 x 134: straight-line backing; the start lane for offset backing
L.OFFSET = { x0 = -677, x1 = -663, z0 = -700, z1 = -566 } -- 14 x 134, one lane over: offset backing finishes at its south end

-- Fleet shed at the Gateway Drive end: six covered back-in bays, each wide enough to walk round
-- (the walk-round inspection can also be done in a bay). Tractor-trailers in bays 2 and 3.
L.SHED = { x0 = -695, x1 = -599, z0 = -512, z1 = -460 }
L.BAYS = { -- 16 wide each
	{ key = "van", x0 = -695, x1 = -679, label = "van 1" },
	{ key = "city", x0 = -679, x1 = -663, label = "tractor-trailer 1" },
	{ key = "city", x0 = -663, x1 = -647, label = "tractor-trailer 2" },
	{ key = "box", x0 = -647, x1 = -631, label = "box truck 1" },
	{ key = "box", x0 = -631, x1 = -615, label = "box truck 2" },
	{ key = "van", x0 = -615, x1 = -599, label = "van 2" },
}

return L
