-- A rower for Commons Lake: steers the game's own boat (Util/BoatDrive, Config/Boats) round a course the way a thumb
-- on a phone would. For the tests (tests/rowing.luau) and tools/westbridge-plan/rowing-check.luau.
local Boats = require("../src/shared/Config/Boats")
local BoatDrive = require("../src/shared/Util/BoatDrive")
local BoatGuide = require("../src/shared/Util/BoatGuide")

local LAKE, H = Boats.LAKE, Boats.HANDLING
local Rower = {}

-- ahead: studs it looks ahead; late: seconds behind what it sees; wobble: how unsteady the thumb is
Rower.STYLES = {
	{ name = "steady", ahead = 7, late = 0.12, wobble = 0 },
	{ name = "ordinary", ahead = 6, late = 0.25, wobble = 0.35 },
	{ name = "careless", ahead = 6, late = 0.35, wobble = 0.6 },
}

local function wrap(a)
	return (a + math.pi) % (2 * math.pi) - math.pi
end

-- The line someone would take: a smooth curve through the middle of every gate, 20 points to a gate.
function Rower.line(course)
	local pts = { { LAKE.start.x, LAKE.start.z } }
	for _, g in Boats.gates(course) do
		local far = if g.short == g.reach then 0 else Boats.PASS
		table.insert(pts, { g.x + g.outX * far, g.z + g.outZ * far })
	end
	local last, before = pts[#pts], pts[#pts - 1]
	table.insert(pts, { last[1] + (last[1] - before[1]) * 0.4, last[2] + (last[2] - before[2]) * 0.4 })
	local out = {}
	for i = 1, #pts - 1 do
		local a, b, c, d = pts[math.max(1, i - 1)], pts[i], pts[i + 1], pts[math.min(#pts, i + 2)]
		for k = 0, 19 do
			local t = k / 20
			local q = {}
			for j = 1, 2 do
				q[j] = 0.5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t ^ 2 + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t ^ 3)
			end
			table.insert(out, q)
		end
	end
	return out
end

function Rower.new(course, style, seed)
	return {
		path = Rower.line(course),
		gates = Boats.gates(course),
		style = style,
		random = seed or 1,
		state = BoatDrive.new(LAKE.start),
		at = 1,
		gate = 1,
		seen = {},
		wobble = 0,
		back = false,
		-- how it went
		time = 0,
		studs = 0,
		guided = 0,
		tightest = math.huge,
		missed = 0,
		done = false,
	}
end

-- (its own dice, so every run is the same on any machine)
local function dice(r)
	r.random = (r.random * 48271) % 2147483647
	return r.random / 2147483647
end

function Rower.step(r, dt)
	if r.done then
		return
	end
	local s, path, style = r.state, r.path, r.style
	table.insert(r.seen, { x = s.x, z = s.z, heading = s.heading })
	local v = r.seen[math.max(1, #r.seen - math.floor(style.late / dt))]
	local function off(k)
		return (path[k][1] - s.x) ^ 2 + (path[k][2] - s.z) ^ 2
	end
	-- the nearest place on the line, only ever onward, then `ahead` of it
	for k = r.at, math.min(#path, r.at + 30) do
		if off(k) <= off(r.at) then
			r.at = k
		end
	end
	local k, far = r.at, 0
	while k < #path and far < style.ahead do
		far += math.sqrt((path[k + 1][1] - path[k][1]) ^ 2 + (path[k + 1][2] - path[k][2]) ^ 2)
		k += 1
	end
	local tx, tz = path[k][1], path[k][2]
	if r.back then
		-- it went past: back to the buoy that's still lit
		local g = r.gates[r.gate]
		tx, tz = g.x + g.outX * 6, g.z + g.outZ * 6
	end
	r.wobble += (dice(r) * 2 - 1) * style.wobble * math.sqrt(dt) * 3 - r.wobble * dt * 1.5
	local a = math.clamp(wrap(math.atan2(tz - v.z, tx - v.x) - v.heading) * 1.6 + r.wobble, -1.45, 1.45)
	local ahead, steer = BoatDrive.stick(math.sin(a), math.cos(a))
	local x0, z0 = s.x, s.z
	if BoatDrive.step(H, s, { row = ahead, steer = steer }, LAKE, dt) then
		r.guided += dt
	end
	r.studs += math.sqrt((s.x - x0) ^ 2 + (s.z - z0) ^ 2)
	if s.speed > 6 and math.abs(s.turn) > 0.05 then
		r.tightest = math.min(r.tightest, s.speed / math.abs(s.turn))
	end
	if BoatDrive.passed(r.gates[r.gate], x0, z0, s.x, s.z) then
		r.gate += 1
		r.back = false
		r.done = r.gate > #r.gates
	elseif not r.back and r.at > 20 * r.gate + 14 then
		r.missed += 1
		r.back = true
		r.at = math.max(1, 20 * r.gate - 10)
	end
	r.time += dt
end

----------------------------------------------------------------------------------------------------
-- A rower who doesn't know the course: they follow the gold arrows on the water (Util/BoatGuide) and nothing else, the
-- way BoatController keeps them. `trouble`: { turn = which buoy it happens at, seconds = how long they look away and
-- row on, steer = the way they lean on the thumb meanwhile }.
----------------------------------------------------------------------------------------------------
function Rower.led(course, style, seed, trouble)
	local r = Rower.new(course, style, seed)
	r.trouble = trouble
	r.redrawn = 0
	r.since = 0
	r.longest = 0 -- between two buoys
	r.passedAt = 0
	r.way = BoatGuide.way(LAKE, r.gates, 1, Boats.PASS, LAKE.start, r.state)
	r.at = 1
	return r
end

function Rower.follow(r, dt)
	if r.done then
		return
	end
	local s, style = r.state, r.style
	table.insert(r.seen, { x = s.x, z = s.z, heading = s.heading })
	local v = r.seen[math.max(1, #r.seen - math.floor(style.late / dt))]
	local off
	r.at, off = BoatGuide.follow(r.way, r.at, s)
	r.since += dt
	if off and r.since > 0.35 then
		r.way = BoatGuide.way(LAKE, r.gates, r.gate, Boats.PASS, LAKE.start, s)
		assert(r.way, `no way to buoy {r.gate} from {s.x}, {s.z}, {s.heading}`)
		r.at, r.since = 1, 0
		r.redrawn += 1
	end
	local to = r.way.points[math.min(#r.way.points, r.at + style.ahead)]
	r.wobble += (dice(r) * 2 - 1) * style.wobble * math.sqrt(dt) * 3 - r.wobble * dt * 1.5
	local a = math.clamp(wrap(math.atan2(to.z - v.z, to.x - v.x) - v.heading) * 1.6 + r.wobble, -1.45, 1.45)
	local row, steer = BoatDrive.stick(math.sin(a), math.cos(a))
	local t = r.trouble
	if t and r.gate == t.turn and r.time - r.passedAt > (t.after or 0) and (t.done or 0) < t.seconds then
		t.done = (t.done or 0) + dt
		row, steer = 1, t.steer
	end
	local x0, z0 = s.x, s.z
	BoatDrive.step(H, s, { row = row, steer = steer }, LAKE, dt)
	r.studs += math.sqrt((s.x - x0) ^ 2 + (s.z - z0) ^ 2)
	if BoatDrive.passed(r.gates[r.gate], x0, z0, s.x, s.z) then
		r.gate += 1
		r.done = r.gate > #r.gates
		r.longest = math.max(r.longest, r.time - r.passedAt)
		r.passedAt = r.time
		if not r.done then
			r.way = BoatGuide.way(LAKE, r.gates, r.gate, Boats.PASS, LAKE.start, s)
			assert(r.way, `no way to buoy {r.gate}`)
			r.at, r.since = 1, 0
		end
	end
	r.time += dt
end

return Rower
