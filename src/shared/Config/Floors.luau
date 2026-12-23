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
export type Place = { y: number, areas: { Area }, keepOut: { Area }, ground: string? }

-- How a floor's work area is named (what gets reserved).
function Floors.property(address: string): string
	return `{address} floor`
end

-- (Wave A) A job's own work area (what gets reserved), when it has its own place: its `ground`,
-- or its own name.
function Floors.jobProperty(jobId: string, address: string, place: Place): string
	return place.ground or `{address} · {jobId}`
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
	-- (checkpoint 3) Westbridge Travel Center #21: the shop, in by the front doors (a WorkEntrance at
	-- (539.5, 0.8, -605.5)). Kept out: the coffee bar's staff side, the west-wall shelves, the
	-- restroom shelf, the coolers, the checkout and its aisle, and the doors' service point; the
	-- gondolas take no dust under them. (2026-12-23) The shop alone measured 44.5 s in Studio, so
	-- the drivers' lounge next door joins it (Executive Development's audit and "Yes, add work"), in
	-- by the doorway at x 518..523; its furniture takes no dust under it.
	TravelCenterShopSweep = {
		y = 0.8,
		areas = {
			{ x0 = 515, x1 = 564, z0 = -628.75, z1 = -607 }, -- the shop
			{ x0 = 515, x1 = 535.9, z0 = -653, z1 = -629.25 }, -- the drivers' lounge
		},
		keepOut = {
			{ x0 = 524, x1 = 535.5, z0 = -628.75, z1 = -626.4 }, -- the coffee bar
			{ x0 = 515, x1 = 517, z0 = -628.75, z1 = -607 }, -- the west-wall shelves
			{ x0 = 543.2, x1 = 547.8, z0 = -628.75, z1 = -626.75 }, -- the restroom shelf
			{ x0 = 561.3, x1 = 564, z0 = -627.5, z1 = -609.5 }, -- the coolers
			{ x0 = 545, x1 = 556, z0 = -620, z1 = -609 }, -- the checkout and its aisle
			{ x0 = 536.5, x1 = 542.5, z0 = -609, z1 = -606 }, -- the doors' service point
		},
	},
	-- (Combined jobs, 2026-12-23: the Spa windows' last step, worked here, Config/Jobs `from`)
	-- (checkpoint 3) Precision Auto Spa #26: the three detailing bays (floor 0.25), in by the
	-- reception door (a WorkEntrance at (638.3, 0.8, -531.9)) and the staff side's bay door. Kept out:
	-- bay 1's work zone (ExteriorDetail's car), bay 3's sedan and the detailing carts.
	SpaBaySweep = {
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
} :: { [string]: Place }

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
