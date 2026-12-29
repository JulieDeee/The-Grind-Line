--!strict
-- (Level 15) How the row boat moves, frame by frame (docs/world/NEXT_RIDES_PROPOSAL.md, section 2). Pure Luau, no
-- Roblox APIs: the rower's screen runs it, the server checks with it and the Lune tests row it. The forklift's
-- and the pickup's steps are separate and unchanged.
--
-- A pose is the boat's middle: x, z and the heading in radians, 0 facing east (+x) and +90 degrees south, so
-- + turns right (as in Util/ForkliftDrive).
--
-- It can't sink, tip over or leave the lake: there is no such state. Its middle never comes nearer the shore than
-- `hard`, which is more than half its length, so no part of it can touch land whichever way it points and it can
-- turn round anywhere. From `soft` in, a boat heading for the shore is turned along it.

local BoatDrive = {}

export type Handling = {
	topSpeed: number, -- studs/s
	backSpeed: number, -- rowing backward
	accel: number, -- studs/s², getting under way
	brake: number, -- pulling the other way
	glide: number, -- seconds: how slowly it loses speed with the oars up
	turnRate: number, -- radians/s: the most the heading turns
	turnTime: number, -- seconds to reach most of that, and to stop turning
	stroke: number, -- seconds for one stroke at full speed
}

export type Pose = { x: number, z: number, heading: number }
export type State = { x: number, z: number, heading: number, speed: number, turn: number }
export type Input = { row: number, steer: number } -- both -1 to 1: + forward, + right
export type Shore = { { number } } -- the water's edge, corner by corner: { x, z }
export type Lake = { shore: Shore, soft: number, hard: number }

function BoatDrive.new(pose: Pose): State
	return { x = pose.x, z = pose.z, heading = pose.heading, speed = 0, turn = 0 }
end

local function wrap(a: number): number
	return (a + math.pi) % (2 * math.pi) - math.pi
end

----------------------------------------------------------------------------------------------------
-- The shore
----------------------------------------------------------------------------------------------------
-- How far a point is from the water's edge (negative on land), and the way straight out from it.
function BoatDrive.clearance(shore: Shore, x: number, z: number): (number, number, number)
	local inside, best, bx, bz = false, math.huge, 0, 0
	local n = #shore
	for i = 1, n do
		local a, b = shore[i], shore[i % n + 1]
		local ax, az, dx, dz = a[1], a[2], b[1] - a[1], b[2] - a[2]
		if (az > z) ~= (b[2] > z) and x < dx * (z - az) / dz + ax then
			inside = not inside
		end
		local t = math.clamp(((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz), 0, 1)
		local ox, oz = x - (ax + dx * t), z - (az + dz * t)
		local d = ox * ox + oz * oz
		if d < best then
			best, bx, bz = d, ox, oz
		end
	end
	local far = math.sqrt(best)
	if far < 1e-9 then
		return 0, 0, 0
	end
	local sign = if inside then 1 else -1
	return far * sign, bx / far * sign, bz / far * sign
end

-- The nearest place to x, z that the boat's middle may be, or nil if there's none close by.
function BoatDrive.keepIn(lake: Lake, x: number, z: number): (number?, number?)
	for _ = 1, 6 do
		local far, nx, nz = BoatDrive.clearance(lake.shore, x, z)
		if far >= lake.hard - 1e-3 then
			return x, z
		end
		local by = lake.hard - far
		x += nx * by
		z += nz * by
	end
	return nil, nil
end

----------------------------------------------------------------------------------------------------
-- What the thumb means
----------------------------------------------------------------------------------------------------
local DEADZONE = 0.12

-- A thumbstick (x right, y up) as rowing and steering. Up and to one side is still full speed: how far the thumb
-- is from the middle is the speed, and how far to the side is the turn. Straight to one side turns it on the spot.
function BoatDrive.stick(x: number, y: number): (number, number)
	local size = math.min(1, math.sqrt(x * x + y * y))
	if size < DEADZONE then
		return 0, 0
	end
	local ux, uy = x / math.sqrt(x * x + y * y), y / math.sqrt(x * x + y * y)
	local push = (size - DEADZONE) / (1 - DEADZONE)
	-- up to 60 degrees to a side is all speed, then less and less until straight sideways is none
	local row = math.clamp(math.abs(uy) / 0.5, 0, 1) * push * (if uy < 0 then -1 else 1)
	-- the first few degrees off straight don't steer, so a thumb held up goes straight on
	local side = math.max(0, math.abs(ux) - 0.1) / 0.9
	return row, (if ux < 0 then -1 else 1) * math.min(1, side * 1.25) ^ 1.3 * push
end

----------------------------------------------------------------------------------------------------
-- One frame
----------------------------------------------------------------------------------------------------
-- Moves `s` on by `dt` in place. Returns whether the shore is turning it.
function BoatDrive.step(h: Handling, s: State, input: Input, lake: Lake, dt: number): boolean
	local row, steer = math.clamp(input.row, -1, 1), math.clamp(input.steer, -1, 1)
	local want = row * (if row < 0 then h.backSpeed else h.topSpeed)
	if want * s.speed < 0 then
		s.speed = if s.speed > 0 then math.max(0, s.speed - h.brake * dt) else math.min(0, s.speed + h.brake * dt)
	elseif math.abs(want) >= math.abs(s.speed) then
		s.speed = if want > s.speed then math.min(want, s.speed + h.accel * dt) else math.max(want, s.speed - h.accel * dt)
	else
		-- it glides down to it, and the last bit is short
		s.speed = want + (s.speed - want) * math.exp(-dt / h.glide)
		if math.abs(s.speed - want) < 0.05 then
			s.speed = want
		end
	end

	-- backing, it turns the way the stern is steered, as a car does
	local turnWant = steer * h.turnRate * (if s.speed < -0.5 then -1 else 1)

	-- the shore turns it along itself
	local guided = false
	local far, nx, nz = BoatDrive.clearance(lake.shore, s.x, s.z)
	local way = if s.speed >= 0 then s.heading else s.heading + math.pi
	if far < lake.soft and math.abs(s.speed) > 0.2 then
		local toward = -(math.cos(way) * nx + math.sin(way) * nz)
		if toward > 0.02 then
			guided = true
			-- along the shore, whichever way is nearer; straight at it, the way they're steering
			local right = wrap(math.atan2(nz, nx) - way) -- the way out, to its right or left
			local side = if math.abs(right) > math.pi - 0.05 and steer ~= 0 then math.sign(turnWant) elseif right >= 0 then 1 else -1
			local share = math.clamp((lake.soft - far) / (lake.soft - lake.hard), 0, 1)
			local push = side * h.turnRate * 1.3 * math.min(1, toward * 3)
			turnWant += (push - turnWant) * share
		end
	end
	s.turn += (turnWant - s.turn) * (1 - math.exp(-dt * 3 / h.turnTime))
	if math.abs(s.turn) < 1e-3 and turnWant == 0 then
		s.turn = 0
	end
	s.heading = wrap(s.heading + s.turn * dt)

	local ds = s.speed * dt
	local x, z = s.x + math.cos(s.heading) * ds, s.z + math.sin(s.heading) * ds
	local kx, kz = BoatDrive.keepIn(lake, x, z)
	if not kx or not kz then
		s.speed = 0
		return true
	end
	local pushed = math.sqrt((kx - x) ^ 2 + (kz - z) ^ 2)
	if pushed > 1e-4 and ds ~= 0 then
		-- held at the edge: only as fast as it still gets along
		local along = math.sqrt((kx - s.x) ^ 2 + (kz - s.z) ^ 2) / math.abs(ds)
		s.speed *= 1 - math.min(1, dt * 4) * (1 - math.clamp(along, 0.25, 1))
	end
	s.x, s.z = kx, kz
	return guided
end

----------------------------------------------------------------------------------------------------
-- The oars, for how it looks on every screen
----------------------------------------------------------------------------------------------------
-- One oar at `phase` (0 to 1 is one stroke): where its handle is in its sweep (1 the stern end, where the pull starts,
-- to -1), and how high the blade is over the water (studs, negative in it). The first 45% is the pull
-- with the blade in the water; the rest swings it back through the air. `pull`: 1 rows forward, -1 backward.
BoatDrive.DIP = 0.35
BoatDrive.LIFT = 0.55
function BoatDrive.oar(phase: number, pull: number): (number, number)
	local p = phase % 1
	if pull < 0 then
		p = 1 - p
	end
	local swing: number
	local rise: number
	if p < 0.45 then
		local t = p / 0.45
		swing = math.cos(math.pi * t)
		rise = -BoatDrive.DIP * math.sin(math.pi * t) ^ 0.5
	else
		local t = (p - 0.45) / 0.55
		swing = -math.cos(math.pi * t)
		rise = BoatDrive.LIFT * math.sin(math.pi * t)
	end
	return swing * math.min(1, math.abs(pull)), rise
end

-- The rower's hips lean with it: `surge` is BoatDrive.lean by how hard they row. + back, radians.
function BoatDrive.back(surge: number): number
	return math.rad(-12 + surge * 20)
end

-- A rower, measured from their own body: the hip joint's place in the boat (y up, z toward the stern), a shoulder from
-- it when upright (x out, y up, z behind them), the arm's length to the wrist, and the wrist to the palm.
export type Rower = { hipY: number, hipZ: number, x: number, y: number, z: number, arm: number, hand: number }
export type Fit = { lock: { x: number, y: number, z: number }, outboard: number, grip: number }

-- The slope of the oar that puts its blade `rise` over the water.
function BoatDrive.dip(fit: Fit, rise: number): number
	return math.asin(math.clamp((fit.lock.y - rise) / fit.outboard, -0.6, 0.6))
end

-- The hand on the handle, in the boat: palm down, thumb toward the other hand, the fingers over it and a little down.
-- `side`: 1 the boat's right (the rower's left hand), -1 its left. The wrist gives half of the oar's angle.
BoatDrive.FINGERS = math.rad(30)
function BoatDrive.hold(fit: Fit, side: number, swing: number, dip: number): CFrame
	local g = fit.grip * math.cos(dip)
	local at = Vector3.new(side * (fit.lock.x - g * math.cos(swing)), fit.lock.y + fit.grip * math.sin(dip) + 0.06, fit.lock.z + g * math.sin(swing))
	local y, z = Vector3.new(0, math.sin(BoatDrive.FINGERS), -math.cos(BoatDrive.FINGERS)), Vector3.new(side, 0, 0)
	return CFrame.new(at) * CFrame.Angles(0, swing * side * 0.5, 0) * CFrame.fromMatrix(Vector3.zero, y:Cross(z), y, z)
end

-- The furthest toward the stern the handle can be (radians from square to the boat) with the hand still on it.
BoatDrive.ARM = 0.97 -- the arm never quite straight
function BoatDrive.within(fit: Fit, r: Rower, back: number, dip: number): number
	local x = fit.lock.x - r.x
	local y = fit.lock.y + fit.grip * math.sin(dip) + r.hand * math.sin(BoatDrive.FINGERS) - (r.hipY + r.y * math.cos(back) - r.z * math.sin(back))
	local z = fit.lock.z - r.hand * math.cos(BoatDrive.FINGERS) - (r.hipZ - r.y * math.sin(back) - r.z * math.cos(back))
	local g = fit.grip * math.cos(dip)
	local arm = r.arm * BoatDrive.ARM
	-- |the shoulder to the wrist|² <= arm², with the hand g from the lock at this angle
	local k = (arm * arm - x * x - y * y - z * z - g * g) / (2 * g)
	return math.atan2(x, z) + math.asin(math.clamp(k / math.sqrt(x * x + z * z), -1, 1))
end

-- The handle's sweep for this rower: its middle and half its width (radians). As far forward as they reach leaning
-- in, and what that loses is made up at the other end, by their body.
BoatDrive.SWEEP = { far = math.rad(33), half = math.rad(33), near = math.rad(-42) }
function BoatDrive.sweep(fit: Fit, r: Rower?): (number, number)
	local S = BoatDrive.SWEEP
	if not r then
		return 0, S.half
	end
	local dip = BoatDrive.dip(fit, 0)
	local far = S.far
	while true do
		local near = math.max(S.near, far - 2 * S.half)
		local mid, half = (far + near) / 2, (far - near) / 2
		local fits = true
		for i = -4, 4 do
			fits = fits and mid + half * i / 4 <= BoatDrive.within(fit, r, BoatDrive.back(-i / 4), dip)
		end
		if fits or far <= math.rad(-20) then
			return mid, half
		end
		far -= math.rad(1)
	end
end

-- How far the body leans in the same stroke: + back (toward the bow), as the pull ends (-1 to 1).
function BoatDrive.lean(phase: number): number
	local p = phase % 1
	return if p < 0.45 then -math.cos(math.pi * p / 0.45) else math.cos(math.pi * (p - 0.45) / 0.55)
end

-- How hard each oar pulls (left, right; -1 to 1) for a boat going at `speed` and turning at `turn`.
function BoatDrive.pulls(h: Handling, speed: number, turn: number): (number, number)
	local go = speed / (if speed < 0 then h.backSpeed else h.topSpeed)
	local spin = turn / h.turnRate
	return math.clamp(go + spin * 0.8, -1, 1), math.clamp(go - spin * 0.8, -1, 1)
end

----------------------------------------------------------------------------------------------------
-- The server's check
----------------------------------------------------------------------------------------------------
-- What it remembers between looks. `spare`: studs the boat may be ahead of its top speed (a late message arrives
-- with several moments' rowing in it). It fills up at a little over the top speed and never holds more than SPARE
-- (two seconds of a phone gone quiet), so over any row a boat can't average more than that, however the moves are sent.
export type Watch = { x: number, z: number, spare: number }
BoatDrive.SPARE = 22
BoatDrive.SPARE_AT_START = 4
BoatDrive.MARGIN = 1.12
BoatDrive.OVER = 1 -- studs nearer the shore than `hard` before it's put back

function BoatDrive.watch(pose: Pose): Watch
	return { x = pose.x, z = pose.z, spare = BoatDrive.SPARE_AT_START }
end

-- One look, `dt` after the last: true if the boat could have got here. False leaves the watch as it was, at the last
-- good place, for the boat to be put back to.
function BoatDrive.check(h: Handling, w: Watch, lake: Lake, x: number, z: number, dt: number): boolean
	if x ~= x or z ~= z then
		return false
	end
	local spare = math.min(BoatDrive.SPARE, w.spare + h.topSpeed * BoatDrive.MARGIN * math.max(dt, 0))
	local far = math.sqrt((x - w.x) ^ 2 + (z - w.z) ^ 2)
	if far > spare or (BoatDrive.clearance(lake.shore, x, z)) < lake.hard - BoatDrive.OVER then
		w.spare = spare
		return false
	end
	w.x, w.z, w.spare = x, z, spare - far
	return true
end

----------------------------------------------------------------------------------------------------
-- Passing a buoy
----------------------------------------------------------------------------------------------------
-- A gate: the line from a buoy out to where the boat should pass, `reach` long, and `short` the other way.
export type Gate = { x: number, z: number, outX: number, outZ: number, reach: number, short: number }

-- Did the boat's middle cross the gate between two looks at it? Either way round counts.
function BoatDrive.passed(g: Gate, x0: number, z0: number, x1: number, z1: number): boolean
	-- in the gate's own frame: `a` along the line, `b` across it
	local a0, b0 = (x0 - g.x) * g.outX + (z0 - g.z) * g.outZ, -(x0 - g.x) * g.outZ + (z0 - g.z) * g.outX
	local a1, b1 = (x1 - g.x) * g.outX + (z1 - g.z) * g.outZ, -(x1 - g.x) * g.outZ + (z1 - g.z) * g.outX
	if (b0 > 0) == (b1 > 0) then
		return false
	end
	local a = a0 + (a1 - a0) * b0 / (b0 - b1)
	return a <= g.reach and a >= -g.short
end

return BoatDrive
