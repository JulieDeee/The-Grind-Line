--!strict
-- (Level 11) The jobs whose work area closes while it's worked (Julie, 2026-12-21: "if the player
-- is driving a bike or vehicle the yellow dots should stop them right before the sign gets put up.
-- they cant go any farther"): the work that's on ground vehicles also use, such as the dock aprons,
-- Junction's rear lane and truck court, the Travel Center's diesel lanes and truck parking, and the
-- Spa's pay lanes and vacuum bays.
--
-- While the job is worked, a ridden bike or a driven vehicle stops at the area's edge and people on
-- foot walk through (WorkBarrierService, T&L's). Traffic cones, caution tape, yellow dots and a sign
-- stand WorkArea.MARKERS_IN (3 studs) inside it (WorkZoneService). The area opens again whenever the
-- job ends: finished, quit or cancelled, or the worker leaving the game.
--
-- The boxes are T&L's, checked against the roads, the public walks and every counter and drop-off
-- point (tl-level11-area-boxes-2026-12-23.md). Never grow one: grown, eight would reach a road or a
-- walk. The job's own work (Config/Leaves WASH_BY_JOB, Config/Grounds BY_JOB) is the box 3 in, so
-- it's inside the tape. Square to the world, at least 2 studs each way; y is the road's height, 0.2
-- (the barrier reaches 5 below it, over a truck well's floor).
--   behind: ground whose only way out is through the area (a truck well behind its court). It stays
--     open, and whoever is on it as the area closes may drive out through.
--   sign: the side the sign stands on, where vehicles come from (N: -Z, S: +Z, E: +X, W: -X;
--     the south side if not given).
--   refuses: the bookings turned away while it's closed (WorkZoneService.refuses): "Docks" (a truck
--     at a dock it cuts off), "CourierLane" (Junction's one-way courier lane, out only along the rear
--     lane) and "SpaCars" (the pay lanes are the Spa's only way in). Nothing books yet: truck
--     deliveries and the academy's courses will.
-- Never closed together (one lock each: the jobs' shared ground): D1 with D2, the two truck-parking
-- halves, any two of Junction's three.
--
-- No requires and no Roblox APIs (Lune tests).

local WorkBarriers = {}

export type Box = { x0: number, x1: number, z0: number, z1: number, y: number }
export type Side = "N" | "S" | "E" | "W"
export type Area = { boxes: { Box }, behind: { Box }?, sign: Side?, refuses: { string }? }

local function box(x0: number, x1: number, z0: number, z1: number): Box
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1, y = 0.2 }
end

-- Junction's truck well, behind its court (its docks open only onto it)
local JUNCTION_WELL = box(-332, -292, -860, -795)

WorkBarriers.BY_JOB = {
	-- Commerce Park's dock aprons: the Service Road at x -412 (never past it), the trucks from there
	ProduceApronWashNorth = { boxes = { box(-452, -412, -544, -516.5) }, sign = "E" },
	ProduceApronWashSouth = { boxes = { box(-452, -412, -516.5, -489) }, sign = "E" },
	HarvestApronWashNorth = { boxes = { box(-452, -412, -642, -614.5) }, sign = "E" },
	HarvestApronWashSouth = { boxes = { box(-452, -412, -614.5, -587) }, sign = "E" },
	SawyerApronWash = { boxes = { box(-452, -412, -844, -816) }, sign = "E" },
	-- Junction's three: all four docks shut while the well or the court is closed; while the rear
	-- lane is, the courier lane has no way out forwards
	JunctionApronWash = { boxes = { JUNCTION_WELL }, sign = "W", refuses = { "Docks" } },
	JunctionTruckCourtCleanup = {
		boxes = { box(-388, -332, -860, -806) },
		behind = { JUNCTION_WELL, box(-388, -332, -806, -795) }, -- the well, and the court's south strip
		sign = "W",
		refuses = { "Docks" },
	},
	JunctionRearLaneCleanup = {
		boxes = { box(-388, -207, -878, -860) },
		behind = { box(-226, -207, -860, -791) }, -- the courier lane
		sign = "W",
		refuses = { "CourierLane" },
	},
	-- The Travel Center: trucks in from Gateway Drive, to the south
	DieselLaneWashD1 = { boxes = { box(469, 483, -664, -580) }, sign = "S" },
	DieselLaneWashD2 = { boxes = { box(486, 500, -664, -580) }, sign = "S" },
	TruckParkingCleanupA = { boxes = { box(366, 424, -664, -580) }, sign = "S" },
	TruckParkingCleanupB = { boxes = { box(424, 466, -664, -580) }, sign = "S" },
	-- The Spa: cars in off the Loop at the pay lanes' west end; the vacuum bays from the aisle, east
	SpaPayLaneWash = {
		boxes = { box(602, 652, -560, -536.5) },
		behind = { box(652, 698, -560, -536.5) }, -- the turn into the tunnel
		sign = "W",
		refuses = { "SpaCars" },
	},
	SpaVacuumBayWash = { boxes = { box(599, 619.5, -519, -471) }, sign = "E" }, -- the Loop's walk at x 599
} :: { [string]: Area }

function WorkBarriers.forJob(jobId: string): Area?
	return WorkBarriers.BY_JOB[jobId]
end

return WorkBarriers
