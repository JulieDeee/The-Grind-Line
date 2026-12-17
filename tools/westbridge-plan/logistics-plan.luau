--!strict
-- (FOR PLANNING, Milestone 12.3f) Site 10, the logistics hub (concept, not built): the plan in world
-- studs, shared by logistics-checks.luau and logistics.luau (the pictures). North is -z, east is +x.
-- Planning only: nothing in the game reads this.
local P = {}

-- The site: between the Service Road's north arm (x -412..-388), Commerce Way's north sidewalk (its
-- back edge z -791), the Linear Park buffer (z -910..-880, the apartments beyond it) and unassigned
-- grass (x -205..-190, then the infill block).
P.SITE = { x0 = -388, x1 = -205, z0 = -880, z1 = -791 }
P.ARM = { x0 = -412, x1 = -388, z0 = -856, z1 = -786 } -- the north arm, its turning circle at (-400, -856) r 22
P.CIRCLE = { x = -400, z = -856, r = 22, island = 6 }
P.SAWYER_WELL = { x0 = -452, x1 = -412, z0 = -843, z1 = -817 } -- across the arm; its trucks swing 12-28 over site 10's ground
P.COMMERCE = { z0 = -786, z1 = -754 } -- Commerce Way; its north sidewalk z -791..-786
P.CORNER = { x = -388, z = -786, r = 20 } -- site 10's corner (corner 3), rounded to 20 with the academy's road changes

-- The hub's west wall is the dock face; the truck court in front of it is 96 deep to the arm (at
-- least 95, approved 2026-12-17) and stays open to the arm along its west side (no kerb or fence),
-- so it is also the open strip Sawyer's trucks swing over.
P.FACE = -292
P.HUB = { x0 = -292, x1 = -226, z0 = -860, z1 = -800 } -- the high bay, 66 x 60, parapet 32 (28 clear)
P.OFFICE = { x0 = -258, x1 = -226, z0 = -822, z1 = -800 } -- two storeys in the hub's south-east corner, glazed on both street faces
P.COURT = { x0 = -388, z0 = -860, z1 = -795 } -- trucks; z -795..-791 is the planted strip and low wall along the sidewalk
P.REAR = { z0 = -878, z1 = -860 } -- the rear lane (couriers, one way west, 18 wide), a hedge and trees behind it to z -880
P.LANE = { x0 = -226, x1 = -207 } -- the courier lane (one way north) under the load-out canopy
P.CANOPY = { x0 = -226, x1 = -212, z0 = -858, z1 = -822, h = 13 } -- over the two van stands
P.STANDS = { -- along the hub's east wall, 9 wide
	{ n = "A", z0 = -858, z1 = -840, use = "van" },
	{ n = "B", z0 = -840, z1 = -822, use = "van" },
	{ n = "C", z0 = -820, z1 = -804, use = "car and bicycle pickup, at the counter window" },
}
P.FRONT = { z0 = -800, z1 = -791 } -- the forecourt: the entrance, the parcel lockers, the bicycle rack, trees

-- Docks 14 apart (doors 9 x 10.8, as at Lakeside), numbered from the north
P.DOCKS = {
	{ n = "1", z = -852, use = "INBOUND", side = "L" },
	{ n = "2", z = -838, use = "INBOUND", side = "L" },
	{ n = "3", z = -824, use = "OUTBOUND", side = "L" },
	{ n = "4", z = -810, use = "OUTBOUND", side = "R" },
}

return P
