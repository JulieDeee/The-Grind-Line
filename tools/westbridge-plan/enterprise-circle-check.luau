--!strict
-- (FOR APPROVAL, the Enterprise Center: ENTERPRISE_CENTER_PLAN.md section 8, "before building") Can
-- the car, the SUV and the van turn round the circle at the boulevard's end? Each drives the half
-- circle the plan uses (in northbound on the east side, round, out southbound on the west side)
-- at every steering angle it has, centred on the circle. The script reports how close its body
-- comes to the outer kerb and how close its inner rear wheel comes to the island, for the circle as
-- drawn (outer radius 24) and as proposed (28, built). The sedan and SUV are T&L's new models as
-- measured (VEHICLE_LIBRARY.md section 16; overhangs split evenly), at the planning turning radii;
-- until 2026-12-19 this used planning sizes.
--   lune run tools/westbridge-plan/enterprise-circle-check
local sim = require("./truck-sim")

local ISLAND, SPARE = 10, 1
local DESIGNS = { { "as drawn", 24, -1192 }, { "proposed", 28, -1188 } } -- { name, outer radius, centre z }

local function vehicle(v: any): any
	v.steer = math.asin(v.wb / v.ctr)
	v.length = v.fo + v.wb + v.ro
	return v
end
local cars = {
	vehicle({ key = "sedan", name = "Sedan (measured)", w = 6.4, fo = 2.785, wb = 10.03, ro = 2.785, ctr = 17.5 }),
	vehicle({ key = "suv", name = "SUV (measured)", w = 7.3, fo = 2.85, wb = 10.10, ro = 2.85, ctr = 19 }),
	sim.vehicles.van,
	sim.models.van,
}

-- the half circle about (0, cz) at steering angle delta: in heading north on the east side
local function halfCircle(v: any, delta: number, cz: number)
	local rr = v.wb / math.tan(delta)
	return sim.run(v, sim.pose(rr, cz, -90), { { turn = -math.deg(delta), to = 90 } }, 0.25)
end

for _, d in DESIGNS do
	local name, outerR, cz = d[1], d[2], d[3]
	print(string.format("The turning circle %s: centre (0, %d), outer kerb %d, island %d", name, cz, outerR, ISLAND))
	for _, v in cars do
		local best, bestMargin, bestOuter, bestInner = 0, -math.huge, 0, 0
		local smallest = math.huge
		for k = 40, 100 do -- 40% to 100% of full lock
			local poses = halfCircle(v, v.steer * k / 100, cz)
			local outer, inner = sim.radii(v, poses, 0, cz)
			local margin = math.min(outerR - outer, inner - ISLAND)
			if margin > bestMargin then best, bestMargin, bestOuter, bestInner = k, margin, outer, inner end
			if inner >= ISLAND + SPARE then smallest = math.min(smallest, outer + SPARE) end
		end
		local function say(gap: number): string
			return if gap >= 0 then string.format("%.1f clear", gap) else string.format("OVER by %.1f", -gap)
		end
		print(string.format("  %-24s %.1f x %.1f: best at %d%% lock; body out to %.1f (kerb: %s); inner wheel at %.1f (island: %s); needs an outer radius of %.1f",
			v.name, v.length, v.w, best, bestOuter, say(outerR - bestOuter), bestInner, say(bestInner - ISLAND), smallest))
	end
end
