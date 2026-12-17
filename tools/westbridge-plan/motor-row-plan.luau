--!strict
-- (FOR APPROVAL, Milestone 12.4) Motor Row, the revised concept: seven businesses on Gateway Drive,
-- Commerce Way and Loop East. The layout data shared by motor-row-moves.luau (the truck checks) and
-- motor-row.luau (the site plan). Planning only: nothing in the game reads this, nothing is built.
-- World studs as in the greybox: x east, z south (north is -z, drawn up); 1 stud is about 1 ft.
-- Streets read from Grind Line Test (2026-12-17): Gateway Drive z -451..-419 (bike lanes 4, lanes 12),
-- Commerce Way z -786..-754, Loop East x 572..594 (22, no sidewalks), the sidewalks 5 wide.

local P = {}

export type Rect = { x0: number, x1: number, z0: number, z1: number, name: string? }
local function R(x0: number, x1: number, z0: number, z1: number, name: string?): Rect
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, name = name }
end
P.R = R

-- The streets as built
P.GATEWAY = R(-594, 594, -451, -419, "Gateway Drive")
P.COMMERCE = R(-594, 594, -786, -754, "Commerce Way")
P.LOOP_EAST = R(572, 594, -754, -451, "Loop East")
P.LOOP_EAST_N = R(572, 594, -1029, -786, "Loop East (north)")
P.WALK_GATEWAY = R(30, 572, -456, -451) -- Gateway's north sidewalk
P.WALK_COMMERCE = R(30, 572, -754, -749) -- Commerce Way's south sidewalk
-- (later) the Eastgate Connector: Gateway's east end out to x 760, then south to Brookhaven Road:
-- two 12 lanes (the blueprint's 24) in line with Gateway's travel lanes, and 4 shoulders where
-- Gateway has its bike lanes, so its kerbs line up with Gateway's
P.CONNECTOR = R(594, 760, -451, -419, "the Eastgate Connector (later)")

-- New with Motor Row: sidewalks on both sides of Loop East, and the connector's north walk later
P.WALK_LOOP_W = R(567, 572, -749, -456)
P.WALK_LOOP_E = R(594, 599, -749, -456)

-- The land: the block (the Commons' east path and lamps end at x 202.3) and the strip east of Loop
-- East (open ground to the world's edge at x 700, outside the original district line at x 600)
P.BLOCK = R(204, 567, -749, -456)
P.STRIP = R(599, 698, -749, -456)

-- The lots
P.LOTS = {
	premier = R(204, 285, -597, -456, "Premier Automotive"),
	economy = R(285, 361, -597, -456, "Economy Motors"),
	service = R(204, 285, -749, -603, "Westbridge Auto Service"),
	collision = R(285, 361, -749, -603, "Motor Row Collision & Recovery"),
	travel = R(364, 567, -749, -456, "Westbridge Travel Center"),
	spa = R(599, 698, -560, -456, "Precision Auto Spa"),
	commercial = R(599, 698, -749, -566, "Westbridge Commercial Motors"),
}
P.MIDWALK = R(204, 361, -603, -597) -- the walk from the Commons into Motor Row

-- The Travel Center's truck side: drive-through lanes, all 14 wide and pointing north. A truck turns
-- in off Gateway Drive onto the truck apron, lines up with its lane, drives straight in, and leaves
-- by driving straight out to the north, round the exit court and out onto Loop East. No reversing.
-- (The simulator, 2026-12-17: a 53-ft rig needs about 120 of straight run after its turn off Gateway
-- Drive to line up between parked rigs, and the exit court 83 to turn round.)
P.LANE_W = 14
P.LANE_Z1 = -580 -- the lanes' south end
P.LANE_Z0 = P.LANE_Z1 - 84 -- each lane 84 long: one 53-ft rig, or two box trucks one behind the other
P.APRON = R(366, 510, P.LANE_Z1, -456, "the truck apron") -- trucks line up for their lane here
P.APRON_FLARE = R(510, 545, -510, -456, "the apron's east flare") -- for the turn into the diesel lanes
P.LANES = {} -- { x = centre, kind = "park" | "diesel", n }
do
	local x = 368
	for n = 1, 6 do
		table.insert(P.LANES, { x = x + 7, kind = "park", n = n, x0 = x, x1 = x + 14 })
		x += 14
	end
	x += 3 -- a pump island
	for n = 1, 3 do
		table.insert(P.LANES, { x = x + 7, kind = "diesel", n = n, x0 = x, x1 = x + 14 })
		x += 14 + 3
	end
end
P.ISLANDS = {} -- the pump islands between and beside the diesel lanes (3 wide)
for _, l in P.LANES do
	if l.kind == "diesel" then
		-- beside the cab of a rig drawn up to the lane's north end
		table.insert(P.ISLANDS, R(l.x0 - 3, l.x0, P.LANE_Z0 + 4, P.LANE_Z0 + 44, "a pump island"))
		if l.n == 3 then table.insert(P.ISLANDS, R(l.x1, l.x1 + 3, P.LANE_Z0 + 4, P.LANE_Z0 + 44, "a pump island")) end
	end
end
P.DIESEL_CANOPY = R(451, 506, P.LANE_Z0, P.LANE_Z0 + 48, "the diesel canopy")
-- the lines between parking lanes are paint only; a low kerb runs between the parking lanes and the
-- diesel lanes
P.EXIT_COURT = R(366, 567, -747, P.LANE_Z0, "the exit court") -- trucks turn here and leave by Loop East

-- The car side, east of the truck lanes: cars never use the truck apron (a kerb and planting between)
P.DRIVERS_WALK = R(506, 512, P.LANE_Z0, P.LANE_Z1, "the drivers' walk") -- from the lanes to the drivers' door
P.BUILDING = R(514, 565, -654, -600, "the travel center building") -- store, restrooms, showers, lounge
P.STORE_STALLS = R(516, 565, -600, -582) -- 5 parking spaces in front of the store
P.CAR_AISLE = R(512, 567, -582, -558)
P.CAR_IN = R(567, 572, -582, -564, "the car entrance (both ways)")
P.CANOPY = R(516, 563, -556, -530, "the car fuel canopy")
P.CAR_ISLANDS = { R(527, 530, -552, -534), R(549, 552, -552, -534) } -- 2 dispensers on each
P.CAR_EXIT_LANE = R(512, 567, -530, -514)
P.CAR_OUT = R(567, 572, -530, -514, "the car exit")
P.CORNER = R(545, 567, -510, -456, "the corner: planting and the price sign")

-- Where the trucks cross the sidewalks (from motor-row-checks.luau's swept paths, 2026-12-17)
P.TRUCK_GATE = R(366, 544, -456, -451, "the truck entrance") -- across Gateway's sidewalk
P.EXIT_GATE = R(567, 572, -739, -655, "the truck exit onto Loop East")

return P
