--!strict
-- (Level 15) The way to the next buoy (Julie, 2026-12-31: "i couldnt tell which way to go especially when i was supposed
-- to go to the yellow bouy in the middle"). Pure Luau, no Roblox APIs: BoatController draws it and the Lune tests row by it.
--
-- The way is one a boat can really be rowed along: from where it is and the way it points, round the next buoy on the
-- side the course asks for, and on toward the one after. It's made of straight lines and parts of circles no tighter
-- than the boat turns, kept clear of the shore. A buoy counts whichever way round it's crossed (BoatDrive.passed), so
-- a boat that has gone past gets the shorter of the two ways back over its line.

local BoatDrive = require("./BoatDrive")

local BoatGuide = {}

export type Gate = BoatDrive.Gate
export type Lake = BoatDrive.Lake
export type Pose = BoatDrive.Pose
export type Point = { x: number, z: number, heading: number }
-- `gate`: which point is at the buoy (the ones after it lead on)
export type Way = { points: { Point }, gate: number }

BoatGuide.STEP = 1 -- studs between points
BoatGuide.PAST = 13 -- how far it leads on past the buoy
BoatGuide.OFF = 3.5 -- this far from it, or
BoatGuide.TURNED = math.rad(70) -- pointing this far from it, the boat gets a new one
BoatGuide.CLEAR = 8 -- it keeps the boat's middle this far from the shore (Boats.LAKE.hard is 7.2)

-- Circles it may use: wide ones first; the tighter ones only when they save this much, or nothing else fits. (At full
-- speed the boat turns in 7.8; slower, tighter.)
local CIRCLES = { { r = 10, cost = 0 }, { r = 8, cost = 2 }, { r = 6, cost = 9 }, { r = 4, cost = 18 } }
local BACKWARD = 5 -- crossing a buoy's line against the course has to save this much
local TAU = 2 * math.pi
local SHORE = { BoatGuide.CLEAR, 7, 5, 3 } -- the nearest to the shore it may come, best first

local function wrap(a: number): number
	return (a + math.pi) % TAU - math.pi
end

-- Where the course crosses a gate, and the way it's going there: `pass` out from the buoy, or right by it when either
-- side will do. The heading is halfway between coming from the buoy before and going to the one after.
function BoatGuide.crossing(gates: { Gate }, i: number, pass: number, start: Pose): Point
	local function at(k: number): (number, number)
		local g = gates[k]
		if not g then
			return start.x, start.z
		end
		local out = if g.short == g.reach then 0 else pass
		return g.x + g.outX * out, g.z + g.outZ * out
	end
	local x, z = at(i)
	local px, pz = at(i - 1)
	local g = gates[i]
	local nx, nz = x, z
	if gates[i + 1] then
		nx, nz = at(i + 1)
	end
	local function unit(dx: number, dz: number): (number, number)
		local n = math.sqrt(dx * dx + dz * dz)
		if n < 1e-6 then
			return 0, 0
		end
		return dx / n, dz / n
	end
	local ax, az = unit(x - px, z - pz)
	local bx, bz = unit(nx - x, nz - z)
	local dx, dz = ax + bx, az + bz
	-- never along the line it has to cross
	local over = -dx * g.outZ + dz * g.outX
	if math.abs(over) < 0.35 * math.sqrt(dx * dx + dz * dz) then
		local s = if over < 0 then -1 else 1
		dx, dz = -g.outZ * s, g.outX * s
	end
	return { x = x, z = z, heading = math.atan2(dz, dx) }
end

----------------------------------------------------------------------------------------------------
-- The shortest way between two poses for something that can't turn tighter than `r`: two arcs with a straight line or
-- a third arc between (L. E. Dubins, 1957). + turns right, as everywhere with these headings.
----------------------------------------------------------------------------------------------------
type Leg = { turn: number, long: number } -- turn: -1, 0 or 1; long: radians for an arc, or circles' radii for a line
local function ways(a: Point | Pose, b: Point, r: number): { { legs: { Leg }, long: number } }
	local dx, dz = (b.x - a.x) / r, (b.z - a.z) / r
	local d = math.sqrt(dx * dx + dz * dz)
	local th = if d > 1e-9 then math.atan2(dz, dx) else 0
	local al, be = (a.heading - th) % TAU, (b.heading - th) % TAU
	local sa, sb, ca, cb, cab = math.sin(al), math.sin(be), math.cos(al), math.cos(be), math.cos(al - be)
	local list = {}
	local function add(t1: number, l1: number, t2: number, l2: number, t3: number, l3: number)
		l1, l3 = l1 % TAU, l3 % TAU
		-- (a whole turn that's really none)
		if l1 > TAU - 1e-6 then
			l1 = 0
		end
		if l3 > TAU - 1e-6 then
			l3 = 0
		end
		table.insert(list, { legs = { { turn = t1, long = l1 }, { turn = t2, long = l2 }, { turn = t3, long = l3 } }, long = (l1 + l2 + l3) * r })
	end
	local p = 2 + d * d - 2 * cab + 2 * d * (sa - sb)
	if p >= 0 then
		local t = math.atan2(cb - ca, d + sa - sb)
		add(1, t - al, 0, math.sqrt(p), 1, be - t)
	end
	p = 2 + d * d - 2 * cab + 2 * d * (sb - sa)
	if p >= 0 then
		local t = math.atan2(ca - cb, d - sa + sb)
		add(-1, al - t, 0, math.sqrt(p), -1, t - be)
	end
	p = -2 + d * d + 2 * cab + 2 * d * (sa + sb)
	if p >= 0 then
		local q = math.sqrt(p)
		local t = math.atan2(-ca - cb, d + sa + sb) - math.atan2(-2, q)
		add(1, t - al, 0, q, -1, t - be)
	end
	p = -2 + d * d + 2 * cab - 2 * d * (sa + sb)
	if p >= 0 then
		local q = math.sqrt(p)
		local t = math.atan2(ca + cb, d - sa - sb) - math.atan2(2, q)
		add(-1, al - t, 0, q, 1, be - t)
	end
	p = (6 - d * d + 2 * cab + 2 * d * (sa - sb)) / 8
	if math.abs(p) <= 1 then
		local q = (TAU - math.acos(p)) % TAU
		local t = (al - math.atan2(ca - cb, d - sa + sb) + q / 2) % TAU
		add(-1, t, 1, q, -1, al - be - t + q)
	end
	p = (6 - d * d + 2 * cab + 2 * d * (sb - sa)) / 8
	if math.abs(p) <= 1 then
		local q = (TAU - math.acos(p)) % TAU
		local t = (-al - math.atan2(cb - ca, d + sa - sb) + q / 2) % TAU
		add(1, t, -1, q, 1, be - al - t + q)
	end
	return list
end

-- The points along one of them, `STEP` apart, from just after `from`, ending exactly at its end.
local function walk(from: Point | Pose, legs: { Leg }, r: number, long: number): { Point }
	local points = {}
	local n = math.max(1, math.ceil(long / BoatGuide.STEP))
	for i = 1, n do
		local left = long * i / n / r
		local x, z, h = from.x, from.z, from.heading
		for _, leg in legs do
			local go = math.min(left, leg.long)
			left -= go
			if leg.turn == 0 then
				x += math.cos(h) * go * r
				z += math.sin(h) * go * r
			else
				local s = leg.turn
				x += s * r * (math.sin(h + s * go) - math.sin(h))
				z -= s * r * (math.cos(h + s * go) - math.cos(h))
				h += s * go
			end
		end
		points[i] = { x = x, z = z, heading = wrap(h) }
	end
	return points
end

-- The best of them on the water, and what it costs (its length, and more for tight circles). `most`: give up over this.
local function between(lake: Lake, from: Point | Pose, to: Point, most: number): ({ Point }?, number)
	local all = {}
	for _, c in CIRCLES do
		for _, w in ways(from, to, c.r) do
			local cost = w.long + c.cost
			if cost < most then
				table.insert(all, { cost = cost, long = w.long, legs = w.legs, r = c.r })
			end
		end
	end
	table.sort(all, function(p, q)
		return p.cost < q.cost
	end)
	-- (a boat close to the shore and pointing at it has to come a little nearer to turn: then the next best will do)
	for _, clear in SHORE do
		for _, w in all do
			local points = walk(from, w.legs, w.r, w.long)
			-- it may start by the shore, if the boat is there, but has to get clear of it and never come nearer
			local last, ok = BoatDrive.clearance(lake.shore, from.x, from.z), true
			for i = 1, #points, 2 do
				local far = BoatDrive.clearance(lake.shore, points[i].x, points[i].z)
				if far < clear and far < last - 0.05 then
					ok = false
					break
				end
				last = far
			end
			if ok then
				return points, w.cost + (BoatGuide.CLEAR - clear) * 10
			end
		end
	end
	return nil, math.huge
end

-- Close to a buoy and a little off, the exact place and heading can take a whole loop to reach, and anywhere on the right
-- side counts: so then it may cross nearer or further out, and at another slant. `out`: studs from the usual place;
-- `turn`: from the usual heading; each a little dearer than the usual one.
local ELSEWHERE = {}
for _, out in { 0, -1.5, -3, 1.8, 3.5, 6 } do
	for _, turn in { 0, 20, -20, 40, -40, 60, -60 } do
		table.insert(ELSEWHERE, { out = out, turn = math.rad(turn), cost = math.abs(out) * 0.7 + math.abs(turn) / 12 })
	end
end
local LOOPS = 10 -- this much longer than straight there is a loop

local function shortest(from: Point | Pose, to: Point): number
	local least = math.huge
	for _, w in ways(from, to, CIRCLES[1].r) do
		least = math.min(least, w.long)
	end
	return least
end

-- The way from the boat to gate `i` and on. `start`: where the course begins (Boats.LAKE.start); `pass`: Boats.PASS.
function BoatGuide.way(lake: Lake, gates: { Gate }, i: number, pass: number, start: Pose, boat: Pose): Way?
	local g = gates[i]
	if not g then
		return nil
	end
	local here = BoatGuide.crossing(gates, i, pass, start)
	local onward = if gates[i + 1] then BoatGuide.crossing(gates, i + 1, pass, start) else nil
	local best: { Point }?, chosen: Point? = nil, nil
	local least = math.huge
	local function try(from: Pose, spots: { { out: number, turn: number, cost: number } }, more: number)
		for _, spot in spots do
			for k, turned in { 0, math.pi } do
				local at = { x = here.x + g.outX * spot.out, z = here.z + g.outZ * spot.out, heading = wrap(here.heading + spot.turn + turned) }
				-- (a loop on to the next buoy counts against it too)
				local extra = more + spot.cost + (if k == 2 then BACKWARD else 0) + (if onward then shortest(at, onward) else 0)
				if extra < least then
					local first, cost = between(lake, from, at, least - extra)
					if first and cost + extra < least then
						best, chosen, least = first, at, cost + extra
					end
				end
			end
		end
	end
	try(boat, { ELSEWHERE[1] }, 0)
	local straight = math.sqrt((here.x - boat.x) ^ 2 + (here.z - boat.z) ^ 2) + (if onward then shortest(here, onward) else 0)
	if least > straight + LOOPS then
		try(boat, ELSEWHERE, 0)
	end
	if not best then
		-- wedged in a corner of the shore: it turns where it is first
		for k = 1, 6 do
			for _, s in { 1, -1 } do
				try({ x = boat.x, z = boat.z, heading = boat.heading + s * k * math.pi / 6 }, { ELSEWHERE[1] }, k * 6)
			end
		end
	end
	local points, at = best, chosen
	if not points or not at then
		return nil
	end
	local gate = #points
	local after = if onward then between(lake, at, onward, math.huge) else nil
	if after then
		for k = 1, math.min(#after, math.floor(BoatGuide.PAST / BoatGuide.STEP + 0.5)) do
			table.insert(points, after[k])
		end
	else
		-- the last buoy: straight on past it
		for k = 1, 6 do
			table.insert(points, { x = at.x + math.cos(at.heading) * k, z = at.z + math.sin(at.heading) * k, heading = at.heading })
		end
	end
	return { points = points, gate = gate }
end

-- How far along it the boat is (only ever onward from `from`), and whether it needs a new one.
function BoatGuide.follow(way: Way, from: number, boat: Pose): (number, boolean)
	local best, near = from, math.huge
	for k = from, math.min(#way.points, from + 12) do
		local p = way.points[k]
		local d = (p.x - boat.x) ^ 2 + (p.z - boat.z) ^ 2
		if d < near then
			best, near = k, d
		end
	end
	local p = way.points[best]
	return best, near > BoatGuide.OFF ^ 2 or math.abs(wrap(boat.heading - p.heading)) > BoatGuide.TURNED or best > way.gate + 2
end

-- Which way the next buoy is from gate `i`, for the words on the middle one: "left", "right" or "straight on". (Not the
-- way the boat has to turn AT the next buoy: told that here, a rower turns too soon.)
function BoatGuide.after(gates: { Gate }, i: number, pass: number, start: Pose): string
	if not gates[i + 1] then
		return "straight on"
	end
	local a, b = BoatGuide.crossing(gates, i, pass, start), gates[i + 1]
	local by = BoatGuide.bearing(a.x, a.z, a.heading, b.x, b.z)
	return if by > 25 then "right" elseif by < -25 then "left" else "straight on"
end

-- Where an arrow round the screen's middle points for something off the screen: degrees from straight up, + right.
-- `yaw`: the way the camera looks, as a heading.
function BoatGuide.bearing(fromX: number, fromZ: number, yaw: number, x: number, z: number): number
	return math.deg(wrap(math.atan2(z - fromZ, x - fromX) - yaw))
end

return BoatGuide
