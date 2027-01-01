--!strict
-- Floor sweeping (2026-12-11, docs/gameplay/STARTER_JOBS_PLAN.md): the floors swept inside the
-- Main Street shops and the Community Center lobby. Data only, so it can be tested with Lune.
-- JobService puts an invisible marker over each area and lays dust on the floor there, not under
-- the shelves, displays and counters.
--
-- Each floor is its own work area (its property is `{address} floor`), so sweeping inside doesn't
-- hold the shop's windows or sidewalk, and the other way round. The owner still waits at the till
-- (or Mr. Collins at reception) while someone sweeps: a floor counts as at their place. No dust goes
-- in `keepOut`: behind each counter, where the owner works, and round reception.
--
-- Measured from the place (2026-12-11): every shop floor is z -35 to -63 at height 0.85, from its
-- west wall to its east wall; the Community Center's center block floor is x 50 to 82, z -137 to
-- -99, at height 1.45. Each area stops a stud short of the front wall, so standing outside on the
-- sidewalk never counts as arriving. The counters are Config/Pedestrians.KEEP_CLEAR's.

local Floors = {}

export type Area = { x0: number, x1: number, z0: number, z1: number }
-- (Wave A) `ground`: a job's own floor (BY_JOB) is its own work area. Jobs that name the same
-- ground share it, so they never run at once.
-- (Level 12) `fixtures`: what's scrubbed there (a restroom's toilets and sinks), every model with one
-- of these `names` in the `under` folder of Workspace; `facing`: the way its front faces (degrees from
-- north, -Z, toward east); `from`: how far up its front the grime starts (0: from the floor; 0.5: from
-- halfway up). `sign`: where a "Wet floor" sign stands
-- while the job is on { x, z, the way it faces in degrees from north toward east }.
-- (`rooms`: the rooms under it that count)
-- (Level 15) `turned`: the way it faces where its long side runs north and south, when the same thing stands both
-- ways in a room; `flat`: only its top is wiped (a desk, a chair's seat).
-- (2026-12-25, Julie's play of the truck stop) `rooms`: each area is a room of its own. While someone
-- works there every door in them stands open, and the guide leads from one room to the next; `lead`:
-- where it leads first { x, z }, just inside the first room's door.
-- (Level 18) `outdoors`: a walk or a terrace, not a room, so the guide goes straight there and not in by a door.
export type Fixtures = {
	under: { string },
	rooms: { [string]: boolean },
	names: { [string]: { facing: number, from: number, clear: boolean?, turned: number?, flat: boolean? } },
	pin: string?, -- (Level 15) what the guide's pin calls one that's still dusty, if not "Dusty counter"
}
export type Place = {
	y: number,
	areas: { Area },
	keepOut: { Area },
	ground: string?,
	fixtures: Fixtures?,
	sign: { number }?,
	rooms: boolean?,
	lead: { number }?,
	outdoors: boolean?,
}

-- How a floor's work area is named (what gets reserved).
function Floors.property(address: string): string
	return `{address} floor`
end

-- (Wave A) A job's own work area (what gets reserved), when it has its own place: its `ground`,
-- or its own name.
function Floors.jobProperty(jobId: string, address: string, place: Place): string
	return place.ground or `{address} · {jobId}`
end

-- Which of these areas (rooms side by side) x, z is in: the nearest, up to 1 stud outside it (a sink
-- on the wall). Nil: none.
function Floors.roomAt(areas: { Area }, x: number, z: number): number?
	local best, nearest = nil, 1
	for i, a in areas do
		local dx = math.max(a.x0 - x, x - a.x1, 0)
		local dz = math.max(a.z0 - z, z - a.z1, 0)
		local d = math.sqrt(dx * dx + dz * dz)
		if d < nearest then
			best, nearest = i, d
		end
	end
	return best
end

-- True if x, z is in one of these areas.
function Floors.within(areas: { Area }, x: number, z: number): boolean
	for _, a in areas do
		if x >= a.x0 and x <= a.x1 and z >= a.z0 and z <= a.z1 then
			return true
		end
	end
	return false
end

-- The corners of a home's living room that its furniture shuts off, by job: studs from the middle of the
-- floor, the same in both houses (src/kit/Colonial.luau furnish). Nobody climbs over a chair under a low
-- ceiling any more (PropService.keepOff), so no dust lies behind the lounge chair by the stair or behind
-- the table at the sofa's far end, out of a vacuum's reach (measured in Studio, 2026-12-25).
local SHUT_CORNERS: { [string]: { Area } } = {
	HomeCleaning = {
		{ x0 = -14, x1 = -12.6, z0 = -6.5, z1 = -2 },
		{ x0 = 12.6, x1 = 14, z0 = -6.5, z1 = -5 },
	},
}

-- They, where the floor's middle is at x, z; nil for a job with none.
function Floors.shutCorners(jobId: string, x: number, z: number): { Area }?
	local corners = SHUT_CORNERS[jobId]
	if not corners then
		return nil
	end
	local out: { Area } = {}
	for i, a in corners do
		out[i] = { x0 = x + a.x0, x1 = x + a.x1, z0 = z + a.z0, z1 = z + a.z1 }
	end
	return out
end

local SHOP = { z0 = -62.4, z1 = -36 } -- a shop floor, front to back

Floors.PLACES = {
	["Maple Market"] = {
		y = 0.85,
		areas = { { x0 = 27.6, x1 = 70.4, z0 = SHOP.z0, z1 = SHOP.z1 } },
		-- the counter runs along z by the west wall; Mr. Russo works between it and the wall
		keepOut = { { x0 = 27, x1 = 32.6, z0 = -50, z1 = -37.5 } },
	},
	["Spoke & Pedal"] = {
		y = 0.85,
		areas = { { x0 = 83.6, x1 = 116.4, z0 = SHOP.z0, z1 = SHOP.z1 } },
		keepOut = { { x0 = 102, x1 = 117, z0 = -63, z1 = -56.4 } },
	},
	["Threads"] = {
		y = 0.85,
		areas = { { x0 = 129.6, x1 = 166.4, z0 = SHOP.z0, z1 = SHOP.z1 } },
		keepOut = { { x0 = 131.5, x1 = 148, z0 = -63, z1 = -59.4 } },
	},
	["Hartwell Hardware"] = {
		y = 0.85,
		areas = { { x0 = 179.6, x1 = 216.4, z0 = SHOP.z0, z1 = SHOP.z1 } },
		keepOut = { { x0 = 204, x1 = 217, z0 = -63, z1 = -57.4 } },
	},
	-- the lobby: in from the front doors (west) to the back wall, between the wings' doorways
	["Community Center"] = {
		y = 1.45,
		areas = { { x0 = 51, x1 = 81.4, z0 = -136.4, z1 = -99.6 } },
		keepOut = { { x0 = 50, x1 = 54.5, z0 = -116, z1 = -109 } }, -- reception, by the door
	},
	-- (Level 11) Junction Freight & Parcel's sort floor (Mr. Hayes), on the green walkway paint
	-- (y 0.83). The racks, the sorter and the lanes stand on most of it: spots under them are left
	-- out, so the sweep follows the walkways and the open floor.
	["Junction Freight & Parcel"] = {
		y = 0.83,
		areas = { { x0 = -291, x1 = -227, z0 = -859, z1 = -822 } },
		keepOut = {},
	},
} :: { [string]: Place }

-- (Wave A, Julie 2026-12-19 late, L4) A job's own floor, by job id. A customer can have several,
-- one per room or half, each its own work area, so two players can sweep one building side by
-- side. From World's audit (docs/world/LEVEL_11_WORK_AREAS.md, by its row numbers). Racks,
-- counters and benches leave no dust under them on their own; `keepOut` is for the staff sides
-- and the invisible ServicePoint boxes, which don't (World's rule 3).
Floors.BY_JOB = {
	-- (Level 12's inside jobs, 2026-12-24, on paper from the builders in tools/westbridge-build; the
	-- ways in are World's WorkEntrance marks) Machines, tables and carts leave no dust under them on
	-- their own. Each building's first area has open floor in its middle: the pin stands there.
	-- Star Laundry: the clean side and the soiled side, in by the front doors, round the counter and
	-- through the office. Kept out: the dock lanes and the forklift bay, the pallet jack, the
	-- washers' clean faces and the narrow gap behind them, the transfer door's landing. The boiler
	-- room, the office (its garment rail takes deliveries, Config/Groceries) and the staff room
	-- aren't in it.
	StarLaundrySweep = {
		ground = "Star Laundry plant floor", -- (Level 13) StarLaundryInside's too: never both at once
		y = 0.8,
		areas = {
			{ x0 = -300.5, x1 = -269.3, z0 = -500, z1 = -479.5 }, -- folding and packing
			{ x0 = -300.5, x1 = -269.3, z0 = -509.5, z1 = -500 }, -- the folding tables' north aisle
			{ x0 = -334, x1 = -300.5, z0 = -509.5, z1 = -479.5 }, -- the dryers and the ironer
			{ x0 = -347, x1 = -290.5, z0 = -529, z1 = -511 }, -- the soiled side
		},
		keepOut = {
			{ x0 = -347, x1 = -335, z0 = -529, z1 = -486.5 }, -- the dock lanes, the forklift bay, the corner past them
			-- (2026-12-30) two dead ends, where the last marks took a walk across the plant: the strip beside
			-- the lanes (the trail to it went out by the dock) and the pocket behind the dryers
			{ x0 = -334, x1 = -331.8, z0 = -503, z1 = -479.5 },
			{ x0 = -334, x1 = -301, z0 = -486.5, z1 = -479.5 },
			{ x0 = -334.3, x1 = -331.4, z0 = -509.8, z1 = -503.1 }, -- the pallet jack
			{ x0 = -331, x1 = -302, z0 = -510, z1 = -507 }, -- the washers' clean faces, their drain
			-- (QA, 2026-12-30) between the three clean carts, 3.6 wide: walked at a slant, a washer's front lifts you
			{ x0 = -326.2, x1 = -308.8, z0 = -507, z1 = -505.4 },
			{ x0 = -331, x1 = -302, z0 = -514.3, z1 = -510.6 }, -- behind the washers
			{ x0 = -333, x1 = -323, z0 = -529, z1 = -524 }, -- the transfer door's landing
		},
	},
	-- Brightwater Linen: the hall's two rack aisles, the cross aisle down to the van door, and the
	-- walk along the docks, behind the staged lanes (2026-12-24: the aisles alone measured 66 s, under
	-- the framework's 70). The soiled room, the lanes themselves, the dock levellers, the forklift bay
	-- and the pack tables aren't in it.
	BrightwaterSweep = {
		ground = "Brightwater Linen hall floor", -- (Level 13) BrightwaterInside's too
		y = 0.8,
		areas = {
			{ x0 = -309, x1 = -282, z0 = -624.6, z1 = -612.4 }, -- the south aisle
			{ x0 = -309, x1 = -282, z0 = -603.6, z1 = -591.4 }, -- the north aisle
			{ x0 = -320.6, x1 = -309.3, z0 = -624, z1 = -587.5 }, -- the cross aisle
			{ x0 = -325.8, x1 = -309.3, z0 = -587.5, z1 = -577.8 }, -- on to the van door
			{ x0 = -330.8, x1 = -320.6, z0 = -598.6, z1 = -594.4 }, -- between the staged lanes
			{ x0 = -336.4, x1 = -330.8, z0 = -607.4, z1 = -586 }, -- along the docks
		},
		keepOut = {},
	},
	-- Lakeside Event Rentals: the warehouse's main aisle and the staging lanes, in by the showroom.
	-- The dock levellers, the van ramp, the wash bay, tent care, the repairs and the forklift bay
	-- aren't in it.
	LakesideSweep = {
		ground = "Lakeside Event Rentals warehouse floor", -- (Level 13) LakesideInside's too
		y = 0.8,
		areas = {
			{ x0 = -330, x1 = -317, z0 = -727, z1 = -687 }, -- the main aisle, between the racks
			{ x0 = -341, x1 = -334, z0 = -727, z1 = -665 }, -- the staging lanes, round the staged kits
		},
		keepOut = {},
	},
	-- The Copper Spoon: the main kitchen, the dry store and dispatch, in by the staff entrance. The
	-- walk-in cooler and freezer, receiving (its deliveries' boxes, Config/Groceries), the dining
	-- rooms, the pastry kitchen and the plating line aren't in it.
	CopperSpoonSweep = {
		ground = "The Copper Spoon kitchen floor", -- (Level 13) CopperSpoonInside's too
		y = 0.8,
		areas = {
			{ x0 = -507.6, x1 = -489, z0 = -715.9, z1 = -696.2 }, -- the kitchen's prep side
			{ x0 = -489, x1 = -464.2, z0 = -715.9, z1 = -696.2 }, -- round the cooking island
			{ x0 = -496, x1 = -488, z0 = -695.9, z1 = -679.1 }, -- the dry store, between its two shelves (2026-12-31)
			{ x0 = -463.9, x1 = -453.1, z0 = -730.9, z1 = -716.2 }, -- dispatch
		},
		keepOut = {},
	},
	-- (checkpoint 3) Westbridge Travel Center #21: the shop, in by the front doors (a WorkEntrance at
	-- (539.5, 0.8, -605.5)). Kept out: the coffee bar's staff side, the west-wall shelves, the
	-- restroom shelf, the coolers, the checkout and its aisle, and the doors' service point; the
	-- gondolas take no dust under them. (2026-12-23) The shop alone measured 44.5 s in Studio, so
	-- the drivers' lounge next door joins it (Executive Development's audit and "Yes, add work"), in
	-- by the doorway at x 518..523; its furniture takes no dust under it. (2026-12-25) The restroom doors
	-- swing out into the shop, 3.4 studs from hinges at x 537.6 and 550.1: no dust there.
	TravelCenterShopSweep = {
		ground = "Westbridge Travel Center store", -- (Level 12) TruckStopCleaning's too: never both at once
		y = 0.8,
		areas = {
			{ x0 = 515, x1 = 564, z0 = -628.75, z1 = -607 }, -- the shop
			{ x0 = 515, x1 = 535.9, z0 = -653, z1 = -629.25 }, -- the drivers' lounge
		},
		keepOut = {
			{ x0 = 524, x1 = 535.5, z0 = -628.75, z1 = -626.4 }, -- the coffee bar
			{ x0 = 515, x1 = 517, z0 = -628.75, z1 = -607 }, -- the west-wall shelves
			{ x0 = 543.2, x1 = 547.8, z0 = -628.75, z1 = -626.75 }, -- the restroom shelf
			{ x0 = 537.3, x1 = 541.2, z0 = -628.75, z1 = -625.4 }, -- the men's door, open
			{ x0 = 549.8, x1 = 553.7, z0 = -628.75, z1 = -625.4 }, -- the women's
			{ x0 = 561.3, x1 = 564, z0 = -627.5, z1 = -609.5 }, -- the coolers
			{ x0 = 545, x1 = 556, z0 = -620, z1 = -609 }, -- the checkout and its aisle
			{ x0 = 536.5, x1 = 542.5, z0 = -609, z1 = -606 }, -- the doors' service point
		},
	},
	-- (Level 12) Truck Stop Cleaning's first two steps, worked here (Config/Jobs `from`): both
	-- restrooms, one wide open stall and a sink each, their doors swinging out into the store
	-- (tools/westbridge-build/TravelCenter.luau, restroom). The stall's partition, the toilet and the
	-- sink keep paper off their own places; kept out (2026-12-25, Julie: "it was so tight getting in
	-- there"): the floor beside and behind each toilet, out to its front.
	TruckStopRestrooms = {
		y = 0.8,
		rooms = true,
		lead = { 539.3, -631 }, -- just inside the men's door
		areas = {
			{ x0 = 536.4, x1 = 544.6, z0 = -639.6, z1 = -629.6 }, -- the men's
			{ x0 = 545.4, x1 = 553.6, z0 = -639.6, z1 = -629.6 }, -- the women's
		},
		keepOut = {
			{ x0 = 536, x1 = 539.2, z0 = -639.9, z1 = -636.8 }, -- round the men's toilet
			{ x0 = 550.8, x1 = 554, z0 = -639.9, z1 = -636.8 }, -- round the women's
		},
		fixtures = {
			under = { "Westbridge", "MotorRow", "TravelCenter", "Interior", "Washrooms" },
			-- not the three shower rooms behind them, which have a toilet and a sink each
			rooms = { MenRestroom = true, WomenRestroom = true },
			-- the whole toilet; a sink's top and the upper half of its cabinet; (2026-12-25) and the
			-- mirror over it
			names = {
				SawyerToilet = { facing = 180, from = 0 },
				SawyerVanity = { facing = 0, from = 0.5 },
				Mirror = { facing = 0, from = 0 },
			},
		},
	},
	-- (2026-12-25) and its third step: with one stall in each restroom it had grown too short for its
	-- pay. The store's two counters, from the customers' side: their tops, where no machine stands or is
	-- in the way (`clear`), and a hand's breadth of their fronts. The areas are where a player stands.
	TravelCenterCounters = {
		ground = "Westbridge Travel Center store", -- (it's on the store's own floor)
		y = 0.8,
		areas = {
			{ x0 = 524, x1 = 535.5, z0 = -626.3, z1 = -623 }, -- the coffee bar's
			{ x0 = 545, x1 = 556, z0 = -612.8, z1 = -609.5 }, -- the checkout's
		},
		keepOut = {},
		fixtures = {
			under = { "Westbridge", "MotorRow", "TravelCenter", "Interior", "Shop" },
			rooms = { CoffeeBar = true, Checkout = true },
			names = { Counter = { facing = 180, from = 0.7, clear = true } },
		},
	},
	-- (Combined jobs, 2026-12-23: the Spa windows' last step, worked here, Config/Jobs `from`)
	-- (checkpoint 3) Precision Auto Spa #26: the three detailing bays (floor 0.25), in by the
	-- staff door (a WorkEntrance at (673.7, 0.8, -530.7)) and the staff side's bay door. Kept out:
	-- bay 1's work zone (ExteriorDetail's car), bay 3's sedan and the detailing carts.
	SpaBaySweep = {
		ground = "Precision Auto Spa detailing bays", -- (Level 13) SpaInside's too: never both at once
		y = 0.25,
		areas = { { x0 = 639.6, x1 = 665.875, z0 = -523.375, z1 = -479.1 } },
		keepOut = {
			{ x0 = 642.7, x1 = 665.5, z0 = -522.8, z1 = -509.2 }, -- bay 1's work zone
			{ x0 = 645.7, x1 = 662.5, z0 = -489.8, z1 = -482.2 }, -- bay 3's sedan
			{ x0 = 638.75, x1 = 641.25, z0 = -523.375, z1 = -479.1 }, -- the detailing carts
		},
	},
	-- (checkpoint 3, Wave A #10) Sawyer Lumber ① and ②: the warehouse and the showroom, one job
	-- (Julie's decision 3 shortened the contractor counter, so the doorway between them is open).
	-- In by the store entrance. Kept out: the pickup cage (its gate is solid, so its inside can't be
	-- reached), rack 1 and the drywall stack.
	SawyerStoreSweep = {
		ground = "Sawyer Lumber store and warehouse", -- (Level 13) SawyerInside's too
		y = 0.8,
		areas = {
			{ x0 = -481.5, x1 = -453, z0 = -853, z1 = -811 }, -- the warehouse
			{ x0 = -515, x1 = -482.5, z0 = -848, z1 = -811 }, -- the showroom
		},
		keepOut = {
			{ x0 = -481.5, x1 = -477.6, z0 = -846, z1 = -834 }, -- the pickup cage
			{ x0 = -481.5, x1 = -477.5, z0 = -829, z1 = -811 }, -- rack 1
			{ x0 = -476.9, x1 = -473.6, z0 = -850.6, z1 = -842.4 }, -- the drywall stack
		},
	},
	-- Westbridge Produce ①: the racked half of the warehouse, between the three rack runs. In by
	-- the main entrance and the order-pickup hall.
	ProduceRackSweep = {
		ground = "Westbridge Produce racked aisles", -- (Level 13) ProduceInside's too
		y = 0.8,
		areas = { { x0 = -544, x1 = -481, z0 = -544, z1 = -490 } },
		keepOut = {},
	},
	-- Harvest Foods ①: the three pick aisles between the rack runs (World keeps the aisles in:
	-- they're what's swept).
	HarvestAisleSweep = {
		y = 0.8,
		areas = { { x0 = -516, x1 = -480, z0 = -637, z1 = -582 } },
		keepOut = {},
	},
	-- Town Hall ① and ②: the lobby and the municipal hall, one job, through the partition's door.
	-- Kept out: behind each counter, where staff work, and the ServicePoints in front of them.
	TownHallSweep = {
		-- the top of the interior floor's finish (Inside.Interior.Floor, measured in Studio,
		-- 2026-12-20): at the portico's 2.6 the layout's check above the floor met the finish
		-- itself, so no dust was laid out
		y = 2.65,
		areas = {
			{ x0 = -160, x1 = -125, z0 = -505, z1 = -471 },
			{ x0 = -125, x1 = -101, z0 = -505, z1 = -471 },
		},
		keepOut = {
			{ x0 = -149, x1 = -136, z0 = -486, z1 = -482.2 }, -- behind reception
			{ x0 = -147.5, x1 = -137.5, z0 = -479.8, z1 = -476.5 }, -- reception's ServicePoint
			{ x0 = -124, x1 = -102, z0 = -505, z1 = -493.2 }, -- behind the municipal counter
			{ x0 = -123, x1 = -103, z0 = -489.6, z1 = -486 }, -- its ServicePoint
		},
		ground = "Westbridge Town Hall ground floor", -- (Level 13) TownHallInside's too
	},
	-- (Level 13) the whole ground floor: the lobby and the municipal hall, as above, and the records
	-- room west of the lobby (TownHall.luau: x -184..-161.5, its shelves along both long walls)
	TownHallInside = {
		y = 2.65,
		areas = {
			{ x0 = -160, x1 = -125, z0 = -505, z1 = -471 },
			{ x0 = -125, x1 = -101, z0 = -505, z1 = -471 },
			{ x0 = -183, x1 = -162, z0 = -502.5, z1 = -473.5 }, -- the records room
		},
		keepOut = {
			{ x0 = -149, x1 = -136, z0 = -486, z1 = -482.2 },
			{ x0 = -147.5, x1 = -137.5, z0 = -479.8, z1 = -476.5 },
			{ x0 = -124, x1 = -102, z0 = -505, z1 = -493.2 },
			{ x0 = -123, x1 = -103, z0 = -489.6, z1 = -486 },
			{ x0 = -176.5, x1 = -167.5, z0 = -491, z1 = -483.5 }, -- the records desk and its ServicePoint
		},
		ground = "Westbridge Town Hall ground floor",
	},
	-- (Level 13) Motor Row's five dealers and the T&L Academy (tools/westbridge-build). Desks, lifts,
	-- cars and rugs leave no dust under them; the counters' staff sides are kept out.
	-- Westbridge Commercial Motors: the showroom, in front of the back rooms (z -737), up to the parts
	-- and service counter (x 633) and its two ServicePoints.
	CommercialMotorsInside = {
		y = 0.8,
		areas = { { x0 = 601.2, x1 = 631, z0 = -736.6, z1 = -726 } },
		keepOut = {},
		ground = "Westbridge Commercial Motors showroom",
	},
	-- Motor Row Collision & Recovery: the body shop's three bays, in by the open roll-up doors. The
	-- paint booth, the mixing and the parts rooms are behind its back wall (z -674).
	CollisionInside = {
		y = 0.25,
		areas = { { x0 = 302.6, x1 = 335, z0 = -697, z1 = -674.8 } },
		keepOut = {},
		ground = "Motor Row Collision & Recovery body shop",
	},
	-- Westbridge Auto Service: the service hall's two open bays, in by its bay doors. Never beside a car on
	-- a lift: between it and the wall or the next post there's no room to walk (measured in Studio).
	AutoServiceInside = {
		y = 0.25,
		areas = {
			{ x0 = 226, x1 = 236.4, z0 = -691, z1 = -669 },
			{ x0 = 259.8, x1 = 271.6, z0 = -690.4, z1 = -670 },
		},
		keepOut = {},
		ground = "Westbridge Auto Service hall",
	},
	-- Economy Motors: the pavilion's sales floor, in front of its back rooms (z -588)
	EconomyInside = {
		y = 0.8,
		areas = { { x0 = 326, x1 = 356, z0 = -587.4, z1 = -574 } },
		keepOut = {},
		ground = "Economy Motors sales floor",
	},
	-- Premier Automotive: the hall, round the two plinths, the handover bay and reception
	PremierInside = {
		y = 0.8,
		areas = { { x0 = 228.8, x1 = 277.8, z0 = -584.4, z1 = -554.2 } },
		keepOut = {
			{ x0 = 274.9, x1 = 278.4, z0 = -583, z1 = -564 }, -- behind the sales desks
		},
		ground = "Premier Automotive showroom",
	},
	-- The T&L Academy's ground floor (Academy.luau; the rooms of 2026-12-31, Julie): the lobby and the
	-- classroom, one open room, in strips round its two rows (its chairs aren't solid, so only the strips
	-- keep the dust from under them). The restrooms, the stair and the training warehouse aren't in it.
	AcademyInside = {
		y = 0.8,
		areas = {
			{ x0 = -666.4, x1 = -648.6, z0 = -865.6, z1 = -833.2 }, -- the lobby
			{ x0 = -693.6, x1 = -667.6, z0 = -874.6, z1 = -869 }, -- the classroom, north of the rows
			{ x0 = -693.6, x1 = -667.6, z0 = -856.4, z1 = -850.6 }, -- and south of them
			{ x0 = -673.5, x1 = -667.6, z0 = -869, z1 = -856.4 }, -- before the front row
			{ x0 = -683.6, x1 = -677.9, z0 = -869, z1 = -856.4 }, -- between the rows
			{ x0 = -693.6, x1 = -688, z0 = -869, z1 = -856.4 }, -- behind the back row
			{ x0 = -689.3, x1 = -678.6, z0 = -850.6, z1 = -836.8 }, -- its driving practice end
		},
		keepOut = {
			{ x0 = -666.75, x1 = -660.8, z0 = -867.8, z1 = -857.4 }, -- behind the enrollment counter
			{ x0 = -660.8, x1 = -656, z0 = -864.5, z1 = -856 }, -- its ServicePoint
			{ x0 = -650.8, x1 = -648.3, z0 = -860.9, z1 = -858.4 }, -- the lobby's two plants
			{ x0 = -650.8, x1 = -648.3, z0 = -835.7, z1 = -833.2 },
		},
		ground = "T&L Academy ground floor",
	},
	-- (Level 14) and upstairs, AcademyCare's second step (Academy.luau: the first floor's top 15.8): the
	-- hall and the lounge, and the staff break room (2026-12-31). The two offices and the stair aren't in it.
	AcademyUpstairs = {
		y = 15.8,
		areas = {
			{ x0 = -665.4, x1 = -648.6, z0 = -864.6, z1 = -833.8 }, -- the hall and the lounge
			{ x0 = -693.6, x1 = -667.6, z0 = -870.3, z1 = -850.6 }, -- the break room, south of the window counter
			{ x0 = -693.6, x1 = -678.6, z0 = -850.6, z1 = -835.6 }, -- its kitchen end
		},
		keepOut = {
			{ x0 = -674.5, x1 = -667.4, z0 = -872.2, z1 = -860.6 }, -- the rug, the armchairs and a plant
			{ x0 = -693.9, x1 = -688.5, z0 = -857.6, z1 = -852.2 }, -- a table with its chairs
			{ x0 = -693.9, x1 = -688.5, z0 = -846.3, z1 = -840.9 }, -- the other
			{ x0 = -651.2, x1 = -648.6, z0 = -835.8, z1 = -833.3 }, -- the lounge's plant
		},
		ground = "T&L Academy first floor",
	},
	-- (Wave A, checkpoint 2) Westbridge Produce ② with ③: the staging strip the racked aisles
	-- (ProduceRackSweep) leave, west of the dock lanes, and the order-pickup hall. The dock lanes
	-- (x -466..-453: the Deliveries ServicePoint, where trucks and forklifts work, World's rule 1)
	-- stay out; the sorting tables, conveyor, scale, forklift and pallet jack leave no dust under
	-- them on their own. In the hall the pickup counter's ServicePoint is kept out, and behind the
	-- counter (staff) and the offices west of the partition at x -528 aren't in the area. Alone,
	-- the staging strip is under a minute's work (World's ②), so the hall (③) comes with it, and the
	-- litter goes first (Config/Jobs).
	ProduceStagingSweep = {
		y = 0.8,
		areas = {
			{ x0 = -481, x1 = -466, z0 = -544, z1 = -490 }, -- the staging strip
			{ x0 = -527.4, x1 = -491, z0 = -479.4, z1 = -469 }, -- the order-pickup hall
		},
		keepOut = {
			{ x0 = -525, x1 = -497, z0 = -479, z1 = -472 }, -- the pickup counter's ServicePoint
		},
	},
	-- (Wave A, checkpoint 2) Harvest Foods ② with ③: the cross aisle west of the dock lanes and the
	-- front of house's tile floor. The dock lanes and the fleet bay (x -466..-454: the Deliveries,
	-- ForkliftBay and Fleet ServicePoints) stay out, and so do behind the will-call counter (z -596
	-- to -590, its shelving), its ServicePoint, the reception's ServicePoint and behind the
	-- reception desk, where staff sit. The cold store isn't in World's audit, so it stays out.
	HarvestCrossAisleSweep = {
		ground = "Harvest Foods cross aisle and front office", -- (Level 13) HarvestInside's too
		y = 0.8,
		areas = {
			{ x0 = -480, x1 = -466, z0 = -641, z1 = -567 }, -- the cross aisle
			{ x0 = -551, x1 = -521, z0 = -589.4, z1 = -567 }, -- the front of house
		},
		keepOut = {
			{ x0 = -549, x1 = -533, z0 = -589.6, z1 = -583 }, -- the will-call ServicePoint
			{ x0 = -534, x1 = -527.4, z0 = -580, z1 = -572 }, -- reception's ServicePoint
			{ x0 = -525.6, x1 = -521, z0 = -581, z1 = -571.5 }, -- behind the reception desk
		},
	},
	-- (Level 15) The bandstand's floor on the Commons (Commons.luau bandstand: an octagon 25 across at 110, -634, its
	-- deck's top 2.6), up its three steps on the south side: five strips inside its railings.
	BandstandFloor = {
		ground = "Westbridge Commons bandstand",
		y = 2.6,
		areas = {
			{ x0 = 98.9, x1 = 121.1, z0 = -639, z1 = -629 }, -- across the middle
			{ x0 = 101.5, x1 = 118.5, z0 = -629, z1 = -626 }, -- toward the steps
			{ x0 = 105, x1 = 115, z0 = -626, z1 = -623 },
			{ x0 = 101.5, x1 = 118.5, z0 = -642, z1 = -639 }, -- and the back
			{ x0 = 105, x1 = 115, z0 = -645, z1 = -642 },
		},
		keepOut = {},
	},
} :: { [string]: Place }

-- (Level 15) The Community Center's rooms, for Mr. Collins's mixed jobs (Config/Jobs M6), from its builder
-- (src/kit/CommunityCenter.luau): the lobby x 47..85, z -134..-102, its desk along the back at x 77; the south wing's
-- test room x 61..91, z -100..-78; the north wing's classroom x 61..91, z -158..-136. An open passage at x 70 leads
-- from the lobby to each. Desks and chairs are wiped on top, where nothing stands on them.
local WIPED = { facing = 270, from = 0, clear = true, flat = true }
local SEAT = { facing = 0, from = 0, flat = true } -- (nothing stands on one but its own back, at the edge)
local LOBBY = "Community Center floor" -- (Floors.property: today's lobby sweep's own work area)
Floors.BY_JOB.CenterLobbyWindows = {
	ground = LOBBY,
	y = 1.45,
	areas = { { x0 = 48, x1 = 75, z0 = -133.4, z1 = -102.6 } }, -- from the front doors to the desk
	keepOut = { { x0 = 47, x1 = 54.5, z0 = -116, z1 = -109 } }, -- Mr. Collins, by the door
}
Floors.BY_JOB.CenterLobbyDesk = {
	ground = LOBBY,
	y = 1.45,
	areas = { { x0 = 70, x1 = 74.5, z0 = -125, z1 = -111 } }, -- the visitors' side of the desk
	keepOut = {},
	fixtures = {
		under = { "CommunityCenter", "CenterBlock" },
		rooms = { Lobby = true },
		pin = "Dusty desk",
		names = { DeskTop = WIPED, Bench = { facing = 0, from = 0, clear = true, flat = true } },
	},
}
Floors.BY_JOB.CenterTestRoom = {
	ground = "Community Center test room",
	y = 1.45,
	areas = { { x0 = 61.6, x1 = 86, z0 = -99.4, z1 = -83.4 } }, -- between the way in, the test desk and the computers
	keepOut = {},
	fixtures = {
		under = { "CommunityCenter", "SouthWing" },
		rooms = { CertificationOffice = true },
		pin = "Dusty desk",
		names = {
			-- the test desk faces north, into the room; the three computer desks along the back wall face west
			DeskTop = { facing = 0, turned = 270, from = 0, clear = true, flat = true },
			Seat = SEAT,
		},
	},
}
Floors.BY_JOB.CenterClassroom = {
	ground = "Community Center classroom",
	y = 1.45,
	areas = {
		{ x0 = 61.6, x1 = 74, z0 = -157.4, z1 = -136.6 }, -- the open side, by the way in
		{ x0 = 74, x1 = 90.4, z0 = -157.4, z1 = -136.6 }, -- round the desks
	},
	keepOut = {
		{ x0 = 80.4, x1 = 82.6, z0 = -149.2, z1 = -136 }, -- the narrow way between the two rows of desks
		{ x0 = 75.5, x1 = 81.5, z0 = -158, z1 = -155.4 }, -- behind the teacher's desk
	},
	fixtures = {
		under = { "CommunityCenter", "NorthWing" },
		rooms = { TrainingCenter = true },
		pin = "Dusty desk",
		names = {
			DeskTop = { facing = 180, from = 0, clear = true, flat = true },
			Seat = SEAT,
		},
	},
}
Floors.BY_JOB.CenterOpenHouse = Floors.BY_JOB.CenterLobbyWindows

-- (Levels 18 and 19) Restaurant Row (World's tools/westbridge-build/RestaurantRow.luau; the insides from Interior Design's
-- docs/world/RESTAURANT_ROW_INTERIORS.md, and docs/gameplay/RESTAURANT_ROW_NAMES.md for the names they're found by). On
-- a terrace each Table1, Table2 … holds its Table and four chairs, and nothing there is swept. Inside, everything that's
-- wiped stands in the place's Inside.Guests, by what it is: what isn't there, or has another name, is never wiped (the
-- trattoria's laid tables). Only the guests' floor is swept.
do
	local TOP = { facing = 0, from = 0, flat = true }
	local function terrace(place: string, name: string, tables: number, areas: { Area })
		local sets = {}
		for n = 1, tables do
			sets[`Table{n}`] = true
		end
		return {
			ground = `{name} terrace`,
			y = 0.8,
			outdoors = true,
			areas = areas,
			keepOut = {},
			fixtures = {
				under = { "Westbridge", "RestaurantRow", place, "Terrace" },
				rooms = sets,
				pin = "Dusty table",
				names = { Table = TOP, Chair1 = SEAT, Chair2 = SEAT, Chair3 = SEAT, Chair4 = SEAT },
			},
		} :: Place
	end
	Floors.BY_JOB.CoffeeTerrace =
		terrace("FountainCoffee", "Fountain Coffee", 6, { { x0 = 47, x1 = 69, z0 = -926, z1 = -911.5 } })
	Floors.BY_JOB.BakeryTerrace = terrace("ButtercupBakery", "Buttercup Bakery", 8, {
		{ x0 = 71, x1 = 87, z0 = -926, z1 = -911.5 },
		{ x0 = 93, x1 = 109, z0 = -926, z1 = -911.5 },
	})
	Floors.BY_JOB.PiazzaTerrace = terrace("PiazzaKitchen", "Piazza Kitchen", 8, {
		{ x0 = 111, x1 = 127, z0 = -926, z1 = -911.5 },
		{ x0 = 133, x1 = 149, z0 = -926, z1 = -911.5 },
	})
	Floors.BY_JOB.GrillTerrace =
		terrace("WBGrill", "WB Grill", 8, { { x0 = 151, x1 = 181, z0 = -926, z1 = -911.5 } })
	Floors.BY_JOB.RowFrontWalk = {
		ground = "Restaurant Row front walk", -- (the windows' too, Config/Windows)
		y = 0.8,
		outdoors = true,
		areas = {
			{ x0 = 30.4, x1 = 189.6, z0 = -910, z1 = -905.4 }, -- along all four
			{ x0 = 40.4, x1 = 46.6, z0 = -926, z1 = -910 }, -- the way in from the square to each front door
			{ x0 = 87.4, x1 = 92.6, z0 = -926, z1 = -910 },
			{ x0 = 127.4, x1 = 132.6, z0 = -926, z1 = -910 },
			{ x0 = 181.6, x1 = 189.6, z0 = -926, z1 = -910 },
			{ x0 = 30.4, x1 = 39.2, z0 = -905.4, z1 = -862.5 }, -- and round the corner, beside the coffee shop
		},
		keepOut = {},
	}
	-- (`clear`: the till, the trays and the plates on a counter stay where they are, and it's wiped round them)
	local COUNTER = { facing = 0, from = 0, clear = true, flat = true }
	local BAR = { facing = 270, from = 0, clear = true, flat = true } -- (the grill's, along its east wall)
	local DISPLAY = { facing = 180, from = 0, clear = true, flat = true } -- (the bakery's, in its front windows)
	local function inside(place: string, name: string, pin: string, areas: { Area })
		return {
			ground = `{name} floor`,
			y = 0.8,
			areas = areas,
			keepOut = {},
			fixtures = {
				under = { "Westbridge", "RestaurantRow", place, "Inside" },
				rooms = { Guests = true },
				pin = pin,
				names = {
					Table = TOP, -- (nothing stands on one; the chairs' backs beside it would read as if something did)
					Counter = COUNTER,
					Bar = BAR,
					Display = DISPLAY,
					Chair = SEAT,
					Stool = SEAT,
				},
			},
		} :: Place
	end
	Floors.BY_JOB.CoffeeInside = inside("FountainCoffee", "Fountain Coffee", "Dusty table", {
		{ x0 = 41.4, x1 = 69.1, z0 = -903.6, z1 = -892 },
		{ x0 = 41.4, x1 = 50.4, z0 = -892, z1 = -885.4 }, -- before the two soft chairs
		{ x0 = 62.6, x1 = 69.1, z0 = -892, z1 = -881.5 }, -- round the counter, to the washroom
	})
	Floors.BY_JOB.BakeryInside = inside("ButtercupBakery", "Buttercup Bakery", "Dusty counter", {
		{ x0 = 86.4, x1 = 93.6, z0 = -903.6, z1 = -902.3 }, -- in at the door
		{ x0 = 70.9, x1 = 109.1, z0 = -902.3, z1 = -896.7 }, -- between the window displays and the counters
	})
	Floors.BY_JOB.PiazzaInside = inside("PiazzaKitchen", "Piazza Kitchen", "Dusty seat", {
		{ x0 = 126.6, x1 = 133.4, z0 = -903.6, z1 = -899.4 }, -- in at the door, between the banquettes
		{ x0 = 111.6, x1 = 149.1, z0 = -899.4, z1 = -886.3 }, -- from the tables to the pizza bar
		{ x0 = 140.6, x1 = 149.1, z0 = -886.3, z1 = -882.5 }, -- to the washrooms
	})
	Floors.BY_JOB.GrillInside = inside("WBGrill", "WB Grill", "Dusty table", {
		{ x0 = 173, x1 = 188.6, z0 = -903.6, z1 = -898.2 }, -- in at the door
		{ x0 = 155.2, x1 = 161.8, z0 = -903.6, z1 = -899.4 }, -- between the booths and the window's tables
		{ x0 = 155.2, x1 = 181, z0 = -898.2, z1 = -886.3 }, -- the middle, to the bar and the grill counter
		{ x0 = 150.9, x1 = 155.2, z0 = -890.8, z1 = -886.3 }, -- behind the booths
		{ x0 = 150.9, x1 = 160.7, z0 = -886.3, z1 = -882.5 }, -- to the washrooms
	})
end

-- (Level 12) Truck Stop Cleaning's last step sweeps the same floor as today's store and lounge
-- sweep. Its "Wet floor" sign stands between the men's door and the restroom shelf (Executive
-- Development's spot).
do
	local store = table.clone(Floors.BY_JOB.TravelCenterShopSweep)
	store.sign = { 542.2, -627.3, 180 }
	Floors.BY_JOB.TruckStopCleaning = store
end

-- (Level 13) A business's one inside job sweeps its older job's own floor, the same work area, so the
-- two never run at once (Config/Jobs J). Junction's sweeps its address's, the sort floor.
for jobId, older in
	{
		HarvestInside = "HarvestCrossAisleSweep",
		ProduceInside = "ProduceRackSweep",
		SawyerInside = "SawyerStoreSweep",
		TravelCenterInside = "TruckStopCleaning",
		SpaInside = "SpaBaySweep",
		StarLaundryInside = "StarLaundrySweep",
		BrightwaterInside = "BrightwaterSweep",
		LakesideInside = "LakesideSweep",
		CopperSpoonInside = "CopperSpoonSweep",
		-- (Level 14) the dealers' and the Academy's bigger jobs, the same
		CommercialMotorsCare = "CommercialMotorsInside",
		CollisionCare = "CollisionInside",
		AutoServiceCare = "AutoServiceInside",
		EconomyCare = "EconomyInside",
		PremierCare = "PremierInside",
		AcademyCare = "AcademyInside",
	}
do
	Floors.BY_JOB[jobId] = Floors.BY_JOB[older]
end

-- (Wave A) The floor a job sweeps: its own (BY_JOB), or its customer's address's (PLACES), as
-- before.
function Floors.placeFor(jobId: string, address: string): (Place?, boolean)
	local own = Floors.BY_JOB[jobId]
	if own then
		return own, true
	end
	return Floors.PLACES[address], false
end

return Floors
