--!strict
-- (FOR APPROVAL) Commerce Park's junctions for city tractor-trailers (Class A road practice).
-- Checks every turn a tractor-trailer, box truck and van would make on the streets as built in
-- Grind Line Test (read 2026-12-16), today and with the proposed corner changes, on a drivable-
-- ground grid (road-grid.luau) so rounded kerbs and widened corners are checked as drawn.
-- Planning only: nothing in the game reads this, and no road is changed.
--   used by junctions-picture.luau: lune run tools/westbridge-plan/junctions-picture
--
-- Turn rules (the usual ones for trucks on local streets):
--   * a truck starts its turn in its own lane (it doesn't swing into the oncoming lane first);
--   * during the turn it may use the whole width of the street it turns into;
--   * it finishes anywhere on that street and then moves back into its lane (big trucks may use
--     the whole street they turn into, the usual rule for local streets);
--   * it never runs over a kerb or a grass edge, keeps 1.5 from lamps, signs and fences, and stays off
--     flush private paving (loading aprons, car parks) and the oncoming lane.

local sim = require("./truck-sim")
local G = require("./road-grid")
local V = sim.vehicles

local M = {}

type Rect = { x0: number, x1: number, z0: number, z1: number }
local function R(x0, x1, z0, z1): Rect return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 } end
local function inR(r: Rect, x: number, z: number): boolean return x >= r.x0 and x <= r.x1 and z >= r.z0 and z <= r.z1 end

-- The streets as built (asphalt, bike lanes included)
M.ROADS = {
	cw = R(-594, 594, -786, -754), -- Commerce Way
	gw = R(-594, 594, -451, -419), -- Gateway Drive
	loopN = R(-594, -572, -1029, -786), -- Westbridge Loop north of Commerce Way
	loopS = R(-594, -572, -754, -451), -- Westbridge Loop between Commerce Way and Gateway Drive
	srN = R(-412, -388, -856, -786), -- the Service Road's north arm (to the turning circle)
	srS = R(-412, -388, -754, -451), -- the Service Road
}
M.CIRCLE = { x = -400, z = -856, r = 22, island = 6 } -- the turning circle and its tree island
-- The academy (site 36, approved layout): gate 2 and the truck court behind it
M.GATE2 = R(-598, -594, -784, -756)
-- the approved yard behind gate 2: the court in front of the docks and the open yard down to the
-- inspection canopy (academy-layout.luau)
M.COURT = R(-695, -598, -780, -734)
M.COURT2 = R(-647, -598, -790, -780)
M.COURT3 = R(-646, -598, -734, -668)

-- Things beside the corners (read from Grind Line Test). If a change puts one of them on the new
-- road it is listed as moving; otherwise it is an obstacle like a kerb.
M.ITEMS = {
	{ name = "street lamp (Copper Spoon side)", x = -452, z = -753.5, r = 1.5 },
	{ name = "street lamp (site 8 side)", x = -372, z = -753.5, r = 1.5 },
	{ name = "WB Produce's entrance sign", x = -414.5, z = -466, r = 1.5 },
	{ name = "street lamp (WB Produce side)", x = -452, z = -451.5, r = 1.5 },
	{ name = "Star Laundry's sign", x = -386, z = -470, r = 1.5 },
	{ name = "street lamp (Gateway Drive, Star Laundry side)", x = -372, z = -451.7, r = 1.5 },
	{ name = "the Commerce Park sign", x = -400, z = -404, r = 7 },
	{ name = "street lamp (Gateway Drive's west end)", x = -572, z = -418.5, r = 1.5 },
	{ name = "Sawyer's corner sign", x = -568, z = -798, r = 3.5 },
	{ name = "the inspection canopy's column", x = -645.5, z = -668, r = 1 },
	{ name = "the inspection canopy's column", x = -624.5, z = -668, r = 1 },
}

-- Named plots and edges, for saying what a truck comes close to
local function plotName(x: number, z: number): string
	if x < -412 and x > -572 and z > -754 and z < -656 then return "Copper Spoon's corner" end
	if x > -388 and z > -754 and z < -656 then return "site 8's corner (not built)" end
	if x < -412 and x > -572 and z < -786 then return "Sawyer's corner" end
	if x > -388 and z < -786 and z > -900 then return "site 10's corner (not built)" end
	if x < -412 and x > -572 and z < -451 and z > -550 then return "WB Produce's corner" end
	if x > -388 and z < -451 and z > -550 then return "Star Laundry's corner" end
	if z > -419 then return "Gateway Drive's south side (sidewalk, trees, Commerce Park sign)" end
	if x >= -572 and x < -540 and z < -451 and z > -550 then return "WB Produce's car park" end
	if x < -598 and z < -460 then return "the academy's fence (site 36)" end
	if x < -594 and z < -460 then return "the academy's frontage walk" end
	if x < -594 then return "open ground west of the Loop" end
	if x > -572 and x < -540 and z > -754 and z < -656 then return "Copper Spoon's car park" end
	return "a kerb"
end

export type Design = {
	fillets: { { cx: number, cz: number, sx: number, sz: number, r: number, name: string } },
	flares: { Rect },
	gate2Extra: number?, -- studs the gate 2 opening is widened to the south
	aprons: boolean?, -- private loading aprons count as drivable (dock moves only)
	cars: { Rect }?, -- cars waiting at stop lines (kept 1.5 from, like a lamp)
	walks: { any }?, -- ground that becomes a kerbed island or walk (never run over): a Rect, and optionally
	-- `within = { x, z, r }`, only the part of it within that circle
}

local function inFillet(f, x: number, z: number): boolean
	local u, v = f.sx * (x - f.cx), f.sz * (z - f.cz)
	if u < 0 or v < 0 or u > f.r or v > f.r then return false end
	return (u - f.r) ^ 2 + (v - f.r) ^ 2 >= f.r * f.r
end

local APRONS = {
	R(-452, -412, -749, -456), -- the west column's loading aprons (WB Produce, Keystone, Copper Spoon)
	R(-388, -348, -749, -456), -- the east column's (Star Laundry, Brightwater, site 8)
	R(-452, -412, -844, -816), -- Sawyer's truck well
	R(-388, -205, -831, -791), -- site 10's apron (planned)
}
M.APRONS = APRONS
-- Car parks beside the Loop: flush with the road, no kerb
local LOTS = { R(-572, -556, -749, -456) }

-- What is at (x, z) under a design: nil for road, otherwise its name and a level (road-grid.luau):
-- 2 for a lamp, sign or fence (kept 1.5 from), 1 for a kerb or grass edge (never run over), 0 for flush
-- ground a truck only stays off (a private apron, a car park, the oncoming lane).
function M.ground(design: Design, mask: { Rect }?): (number, number) -> (string?, number)
	return function(x: number, z: number): (string?, number)
		for _, it in M.ITEMS do
			if (x - it.x) ^ 2 + (z - it.z) ^ 2 <= it.r * it.r then
				-- an item on ground the design turns into road moves; otherwise it stands
				local onNew = false
				for _, f in design.fillets do if inFillet(f, x, z) then onNew = true end end
				for _, r in design.flares do if inR(r, x, z) then onNew = true end end
				if not onNew then return it.name, 2 end
			end
		end
		for _, r in design.cars or {} do
			if inR(r, x, z) then return "a car waiting at the stop line", 2 end
		end
		if mask then
			for _, r in mask do
				if inR(r, x, z) then return "the oncoming lane", 0 end
			end
		end
		for _, r in M.ROADS do if inR(r, x, z) then return nil, 0 end end
		local dc = math.sqrt((x - M.CIRCLE.x) ^ 2 + (z - M.CIRCLE.z) ^ 2)
		if dc <= M.CIRCLE.r then
			if dc <= M.CIRCLE.island then return "the turning circle's island", 1 end
			return nil, 0
		end
		local g2 = M.GATE2
		if inR(R(g2.x0, g2.x1, g2.z0, g2.z1 + (design.gate2Extra or 0)), x, z) then return nil, 0 end
		if inR(M.COURT, x, z) or inR(M.COURT2, x, z) or inR(M.COURT3, x, z) then return nil, 0 end
		for _, f in design.fillets do if inFillet(f, x, z) then return nil, 0 end end
		for _, r in design.flares do if inR(r, x, z) then return nil, 0 end end
		for _, w in design.walks or {} do
			local c = w.within
			if inR(w, x, z) and (not c or (x - c.x) ^ 2 + (z - c.z) ^ 2 <= c.r * c.r) then return w.name or "a new kerbed island", 1 end
		end
		for _, r in APRONS do
			if inR(r, x, z) then
				if design.aprons then return nil, 0 end
				return plotName(x, z) .. " (its loading apron)", 0
			end
		end
		for _, r in LOTS do if inR(r, x, z) then return plotName(x, z), 0 end end
		local name = plotName(x, z)
		return name, if string.find(name, "fence") then 2 else 1
	end
end

-- The moves. start: rear axle {x, z, heading}; lat: which coordinate is the lane offset and its
-- range; dir and the heading at the end; finish: the lane the rear axle must end in (coordinate,
-- range); mask: the oncoming lane before the junction; box: the area checked.
M.MOVES = {
	{ key = "A_right", name = "Commerce Way east, right onto the Service Road", corner = "A",
		start = { -540, -764, 0 }, lat = "z", range = { -765.5, -762.5 }, dir = "R", to = 90,
		finish = { "x", -407.25, -392.75 }, mask = { R(-594, -412, -786, -770) }, box = { -620, -250, -900, -540 } },
	{ key = "B_right", name = "the Service Road south, right onto Gateway Drive", corner = "B",
		start = { -406, -560, 90 }, lat = "x", range = { -407.5, -404.5 }, dir = "R", to = 180,
		finish = { "z", -446.25, -423.75 }, mask = { R(-400, -388, -754, -451) }, box = { -720, -300, -640, -380 } },
	{ key = "C_right", name = "Gateway Drive west, right onto the Loop", corner = "C",
		start = { -470, -441, 180 }, lat = "z", range = { -442.5, -439.5 }, dir = "R", to = 270,
		finish = { "x", -589.25, -576.75 }, mask = { R(-572, 594, -435, -419) }, box = { -700, -380, -720, -380 } },
	{ key = "D_left", name = "the Loop north, left into gate 2", corner = "gate 2",
		start = { -577.5, -660, 270 }, lat = "x", range = { -578.5, -576.5 }, dir = "L", to = 180,
		finish = { "z", -783, -757 }, mask = { R(-594, -583, -754, -451) }, box = { -705, -480, -860, -560 }, tail = { { align = 40 } } },
	-- the other way round (left turns), for the drivers' side of the Service Road's docks
	{ key = "C_left", name = "the Loop south, left onto Gateway Drive", corner = "C",
		start = { -588.5, -560, 90 }, lat = "x", range = { -589.5, -587.5 }, dir = "L", to = 0,
		finish = { "z", -446.25, -423.75 }, mask = { R(-583, -572, -754, -451) }, box = { -700, -250, -720, -380 } },
	{ key = "B_left", name = "Gateway Drive east, left onto the Service Road", corner = "B",
		start = { -520, -429, 0 }, lat = "z", range = { -430.5, -427.5 }, dir = "L", to = 270,
		finish = { "x", -407.25, -392.75 }, mask = { R(-594, -412, -451, -435) }, box = { -600, -250, -900, -380 } },
	{ key = "A_left_out", name = "the Service Road north, left onto Commerce Way", corner = "A",
		start = { -394, -660, 270 }, lat = "x", range = { -395.5, -392.5 }, dir = "L", to = 180,
		finish = { "z", -781.25, -758.75 }, mask = { R(-412, -400, -754, -451) }, box = { -720, -300, -900, -620 } },
	{ key = "A_right_east", name = "the Service Road north, right onto Commerce Way", corner = "A east",
		start = { -394, -660, 270 }, lat = "x", range = { -395.5, -392.5 }, dir = "R", to = 0,
		finish = { "z", -781.25, -758.75 }, mask = { R(-412, -400, -754, -451) }, box = { -560, -200, -900, -620 } },
	-- Sawyer (site 9) and site 10 on the Service Road's north arm
	{ key = "A_left_in", name = "Commerce Way east, left onto the Service Road's north arm", corner = "A",
		start = { -520, -764, 0 }, lat = "z", range = { -765.5, -762.5 }, dir = "L", to = 270,
		finish = { "x", -407.25, -392.75 }, mask = { R(-594, -412, -786, -770) }, box = { -620, -250, -900, -660 }, tail = { { d = 20 } } },
	{ key = "A_right_out", name = "the north arm south, right onto Commerce Way", corner = "A",
		start = { -406, -815, 90 }, lat = "x", range = { -407.5, -404.5 }, dir = "R", to = 180,
		finish = { "z", -781.25, -758.75 }, mask = { R(-400, -388, -856, -786) }, box = { -620, -250, -1060, -660 } },
	{ key = "A_left_cross", name = "Commerce Way west, left onto the Service Road", corner = "A",
		start = { -330, -776, 180 }, lat = "z", range = { -777.5, -774.5 }, dir = "L", to = 90,
		finish = { "x", -407.25, -392.75 }, mask = { R(-388, 594, -770, -754) }, box = { -620, -200, -860, -540 } },
	-- deliveries from Westbridge Boulevard along Gateway Drive and Commerce Way (from the east)
	{ key = "B_right_in", name = "Gateway Drive west, right onto the Service Road", corner = "B east",
		start = { -330, -441, 180 }, lat = "z", range = { -442.5, -439.5 }, dir = "R", to = 270,
		finish = { "x", -407.25, -392.75 }, mask = { R(-388, 594, -435, -419) }, box = { -560, -250, -640, -380 } },
	{ key = "B_left_out", name = "the Service Road south, left onto Gateway Drive", corner = "B",
		start = { -406, -560, 90 }, lat = "x", range = { -407.5, -404.5 }, dir = "L", to = 0,
		finish = { "z", -446.25, -423.75 }, mask = { R(-400, -388, -754, -451) }, box = { -600, -200, -640, -380 } },
	{ key = "A_right_in", name = "Commerce Way west, right onto the north arm", corner = "A east",
		start = { -330, -776, 180 }, lat = "z", range = { -777.5, -774.5 }, dir = "R", to = 270,
		finish = { "x", -407.25, -392.75 }, mask = { R(-388, 594, -770, -754) }, box = { -560, -250, -900, -700 }, tail = { { d = 20 } } },
	{ key = "A_left_out2", name = "the north arm south, left onto Commerce Way", corner = "A",
		start = { -406, -815, 90 }, lat = "x", range = { -407.5, -404.5 }, dir = "L", to = 0,
		finish = { "z", -781.25, -758.75 }, mask = { R(-400, -388, -856, -786) }, box = { -560, -200, -900, -700 } },
	-- out of gate 2 to the south (the round the other way)
	{ key = "D_right_out", name = "gate 2, right onto the Loop south", corner = "gate 2",
		start = { -640, -770, 0 }, lat = "z", range = { -774, -766 }, dir = "R", to = 90,
		finish = { "x", -589.25, -576.75 }, mask = {}, box = { -705, -480, -860, -540 } },
}

-- How a driver may steer through a turn: one steady arc, or a tighter and a gentler arc in
-- either order (how drivers keep a trailer off the inside corner), at 55-100% of full lock.
local PLANS = {}
for _, f1 in { 1, 0.85, 0.7, 0.55 } do
	table.insert(PLANS, { { 90, f1 } })
	for _, f2 in { 1, 0.85, 0.7, 0.55 } do
		if f2 ~= f1 then
			for _, a1 in { 30, 60 } do
				table.insert(PLANS, { { a1, f1 }, { 90 - a1, f2 } })
			end
		end
	end
end

-- How far a lane's centre line is to the right of the truck's rear axle (negative: to its left)
local function rightOf(s: sim.State, axis: string, centre: number): number
	local tx, tz = if axis == "x" then centre else s.x, if axis == "z" then centre else s.z
	return (tx - s.x) * -math.sin(s.th) + (tz - s.z) * math.cos(s.th)
end

-- The lane recovery after a turn: an S (one arc, then the same arc the other way) that moves the
-- truck sideways by `shift` onto its lane's line, then straight until the trailer is in line. `frac`
-- is how hard the driver steers (1 = full lock).
local function recovery(v: sim.Vehicle, shift: number, frac: number): { any }?
	if math.abs(shift) <= 0.5 then return { { align = 80 }, { d = 10 } } end
	local k = frac * math.tan(v.steer) / v.wb
	local c = 1 - math.abs(shift) * k / 2
	if c < 0 then return nil end -- more than a quarter turn each way: not a lane change
	local deg = math.deg(math.acos(c))
	local first, second = if shift > 0 then "R" else "L", if shift > 0 then "L" else "R"
	return { G.arc(v, first, deg, frac), G.arc(v, second, deg, frac), { align = 80 }, { d = 10 } }
end

-- Finds the best way through a move: the clearance (>= 1.5 is clear), what limited it, and the poses.
-- With opts.recover = { axis, centre }, the truck must also get back into its own lane after the
-- turn (its centre within 1 of the lane's centre), which is the complete movement.
function M.move(v: sim.Vehicle, mv: any, design: Design, opts: any?)
	local b = mv.box
	local grid = G.layers(b[1], b[3], b[2], b[4], 0.5, M.ground(design, mv.mask))
	-- the search keeps the way through with the most clearance (a run stops being checked as soon
	-- as it is worse than the best so far)
	local best, bestC = nil, -3
	local lat0, lat1 = mv.range[1], mv.range[2]
	local s0 = mv.start
	local tail = mv.tail or { { align = 150 }, { d = 15 } }
	local rec = opts and opts.recover
	for _, plan in PLANS do
		for lat = lat0, lat1 + 1e-6, 1 do
			for d0 = 0, 130, 2 do
				local start = if mv.lat == "z" then sim.pose(s0[1], lat, s0[3]) else sim.pose(lat, s0[2], s0[3])
				local prog = { { d = d0 + 1e-4 } }
				for _, a in plan do table.insert(prog, G.arc(v, mv.dir, a[1], a[2])) end
				local runs = {}
				if rec then
					-- the turn, then each way of getting back into the lane: straight away or after 12
					-- more (or once the trailer is in line), steering back gently, firmly or at full lock
					for _, wait in { 0, 12 } do
						local p2 = table.clone(prog)
						if wait > 0 then table.insert(p2, { align = wait }) end
						local turned = sim.run(v, start, p2, 1)
						local mid = turned[#turned]
						local shift = rightOf(mid, rec.axis, rec.centre)
						for _, frac in { 0.5, 0.75, 1 } do
							local back = recovery(v, shift, frac)
							if back then
								local more = sim.run(v, mid, back, 1)
								local poses = table.clone(turned)
								for i = 2, #more do table.insert(poses, more[i]) end
								table.insert(runs, poses)
							end
						end
					end
				else
					for _, t in tail do table.insert(prog, t) end
					table.insert(runs, sim.run(v, start, prog, 1))
				end
				for _, poses in runs do
					local last = poses[#poses]
					local okEnd
					if rec then
						okEnd = math.abs(rightOf(last, rec.axis, rec.centre)) <= 1
					else
						local e = if mv.finish[1] == "x" then last.x else last.z
						okEnd = e >= mv.finish[2] and e <= mv.finish[3]
					end
					-- turning into the academy, the truck has to fit the gate's opening
					if mv.key == "D_left" then okEnd = last.x + (if v.wb2 then v.wb2 + (v.tro or 0) else v.ro) <= -599.5 and last.z - 4.75 >= -780 and last.z + 4.75 <= -734 end
					if okEnd then
						-- with opts.visit, every way through that fits is handed over (its clearance in full)
						local visit = opts and opts.visit
						local c, what = G.clearance2(grid, v, poses, if visit then math.min(bestC, 1.5) else bestC)
						if visit and c >= 1.5 then visit(poses, c) end
						if c > bestC then
							bestC = c
							best = { c = c, what = what, poses = poses, plan = plan, d0 = d0, lat = lat }
						end
					end
				end
			end
		end
	end
	if not best then return { c = -99, ok = false, what = "it can't finish in its lane" } end
	best.ok = best.c >= 1.5
	return best
end

-- The streets as built (no changes)
M.TODAY = { fillets = {}, flares = {} } :: Design

-- The approved changes (2026-12-16; not built): the three built corners rounded for city tractor-trailers, and gate 2's
-- south corner rounded inside site 36 (not built). Sized by _size runs: the smallest radius that
-- clears, plus about 1 to 2 studs.
-- (2026-12-17) Now as built: A and B pulled back to 18 (they were 15), and site 10's corner (20,
-- built with the academy's streets) added.
M.PROPOSED = { flares = {}, fillets = {
	{ cx = -412, cz = -754, sx = -1, sz = 1, r = 18, name = "corner A (Copper Spoon's corner)" },
	{ cx = -412, cz = -451, sx = -1, sz = -1, r = 18, name = "corner B (WB Produce's corner)" },
	{ cx = -572, cz = -451, sx = 1, sz = -1, r = 20, name = "corner C (the Loop's bend at WB Produce's car park)" },
	{ cx = -594, cz = -756, sx = -1, sz = 1, r = 12, name = "gate 2's south corner (inside site 36)" },
	{ cx = -388, cz = -786, sx = 1, sz = -1, r = 20, name = "site 10's corner (Commerce Way x the north arm)" },
}, walks = {
	-- at C, what is left of the old accessible stall becomes a grass island, its kerb 1 back from the
	-- new road edge (the curve, radius 20 round -552, -471)
	{ x0 = -572, x1 = -557, z0 = -465, z1 = -456, within = { x = -552, z = -471, r = 19 }, name = "the grass island at C" },
} } :: Design

-- The approved corners at other radii, for checking smaller ones (2026-12-16, the 28-ft pup):
-- radii like { A = 12, C = 16 }, the rest as approved, 0 leaves a corner square. At C the rest of the
-- old accessible stall stays a grass island 1 back from the road edge.
local CORNER_KEYS = { "A", "B", "C", "G", "T" }
function M.withRadii(radii: { [string]: number }): Design
	local fillets = {}
	local rc = 0
	for i, f in M.PROPOSED.fillets do
		local r = radii[CORNER_KEYS[i]] or f.r
		if CORNER_KEYS[i] == "C" then rc = r end
		if r > 0 then
			local g = table.clone(f)
			g.r = r
			table.insert(fillets, g)
		end
	end
	local walks = {}
	if rc > 1 then
		table.insert(walks, { x0 = -572, x1 = -557, z0 = -465, z1 = -456, within = { x = -572 + rc, z = -451 - rc, r = rc - 1 }, name = "the grass island at C" })
	end
	return { flares = {}, fillets = fillets, walks = walks } :: Design
end

return M
