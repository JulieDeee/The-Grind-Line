--!strict
-- (Level 14) How a forklift drives and lifts, frame by frame (docs/world/FORKLIFT_DRIVING_PROPOSAL.md,
-- sections 1 and 3). Pure Luau, no Roblox APIs: the driver's screen runs it, the server checks with it
-- and the Lune tests drive it. The pickup's step (Util/Chassis) is separate and unchanged.
--
-- A pose is the middle of the DRIVE axle, at the front (Util/Chassis' is the rear axle): x, z and the
-- heading in radians, 0 facing east (+x) and +90 degrees south, so + turns right. The back wheels
-- steer, so the front axle stays on its line and the back swings out: at full lock it turns about a
-- point `tightest` beside the axle's middle, the 0.9 that every aisle and yard was checked with
-- (tools/westbridge-plan/forklift-routes*.luau).
--
-- It can't tip and nothing falls off: there is no such state. It moves only to where its outline is
-- clear of everything solid and inside the marked work area, and otherwise stops where it is. If it's
-- already touching something (it was put down badly) it may only move out, never further in, so it
-- can't be trapped.

local ForkliftDrive = {}

export type Handling = {
	wheelbase: number, -- studs between the axles
	tightest: number, -- the drive axle's middle at full lock: the radius it turns on
	topSpeed: number, -- studs/s, forward and back alike
	slowSpeed: number, -- in Slow, near a pallet, or with the forks above carrying height
	accel: number, -- studs/s²
	brake: number, -- studs/s², letting go or pressing the other way
	turnRate: number, -- radians/s: the most the heading turns. Tighter turns are driven slower
	steerTime: number, -- seconds from straight to full lock (keys and sticks)
	touchSteerTime: number, -- the same on a phone's slider
	steerCurve: number, -- 1 is even; more makes the middle finer
	liftSpeed: number, -- studs/s
}

export type Pose = { x: number, z: number, heading: number }

export type State = {
	x: number,
	z: number,
	heading: number,
	speed: number, -- + forward
	steer: number, -- -1 to 1, + right
	lift: number, -- the forks' height over the floor
	stop: number, -- which of the lift's stops they're at or moving to (an index)
}

export type Input = {
	drive: number, -- -1 (Back) to 1 (Forward)
	steer: number, -- -1 (left) to 1 (right)
	slow: boolean?,
	touch: boolean?,
}

-- A stop of the forks. `floor`: only empty forks go there by themselves (a pallet is set down at a
-- place instead).
export type Stop = { name: string, y: number, floor: boolean? }

-- What's carried: a pallet with its load.
export type Load = { width: number, depth: number, height: number }

-- Something solid: a box standing square, turned by `turn` radians, from y0 to y1 over the floor.
export type Solid = { x: number, z: number, hx: number, hz: number, turn: number?, y0: number, y1: number }
export type Area = { { x0: number, x1: number, z0: number, z1: number } }
-- Where the floor isn't level: from `y0` at z0 to `y1` at z1 (a dock plate up to a trailer, the
-- trailer's own floor). Everywhere else it's 0.
export type Rise = { x0: number, x1: number, z0: number, z1: number, y0: number, y1: number }
export type World = { area: Area, solids: { Solid }, rises: { Rise }? }

-- The forklift's outline, ahead of the drive axle's middle (+) and behind it (-), to half its width
-- (CPKit.forklift, measured; the better-looking one is made to the same size).
ForkliftDrive.SIZE = {
	rear = 5.55,
	mast = 1.82, -- the carriage's face, where a load stops
	fork = 5.30,
	half = 1.95,
	mastHalf = 1.6,
	forkHalf = 1.0,
	bodyTop = 7.55,
	mastTop = 7.9,
	forkY0 = 0.05,
	forkY1 = 0.25, -- a pallet's bottom, when carried
}
ForkliftDrive.GAP = 0.03 -- between the carriage and the load
ForkliftDrive.CLEAR = 0.2 -- how far a loaded pallet is lifted over its shelf
ForkliftDrive.CARRY = 0.6 -- the forks' height for driving with a pallet

-- Lining up: how far off still counts (studs to a side, studs along, radians).
ForkliftDrive.SIDE = 0.5
ForkliftDrive.ALONG = 0.6
ForkliftDrive.TURN = math.rad(8)
ForkliftDrive.LEVEL = 0.35 -- the forks' height against the shelf's

local SIZE = ForkliftDrive.SIZE
local DEADZONE = 0.05
local TOUCH = 1e-3 -- outlines may meet this closely

function ForkliftDrive.new(pose: Pose): State
	return { x = pose.x, z = pose.z, heading = pose.heading, speed = 0, steer = 0, lift = 0, stop = 1 }
end

----------------------------------------------------------------------------------------------------
-- Turning
----------------------------------------------------------------------------------------------------
-- The back wheels' angle at full lock.
function ForkliftDrive.maxAngle(h: Handling): number
	return math.atan(h.wheelbase / h.tightest)
end

-- How sharply it turns (1 / the radius, + right) with the steering at `steer`.
function ForkliftDrive.curve(h: Handling, steer: number): number
	return math.tan(steer * ForkliftDrive.maxAngle(h)) / h.wheelbase
end

-- A pose moved along by `ds` (negative backwards) on a curve.
function ForkliftDrive.along(p: Pose, ds: number, curve: number): Pose
	local turn = ds * curve
	if math.abs(turn) < 1e-9 then
		return { x = p.x + math.cos(p.heading) * ds, z = p.z + math.sin(p.heading) * ds, heading = p.heading }
	end
	local r = 1 / curve
	local h = p.heading + turn
	return {
		x = p.x + r * (math.sin(h) - math.sin(p.heading)),
		z = p.z - r * (math.cos(h) - math.cos(p.heading)),
		heading = h,
	}
end

----------------------------------------------------------------------------------------------------
-- Its outline, and what it meets
----------------------------------------------------------------------------------------------------
export type Piece = { a: number, b: number, half: number, y0: number, y1: number }

-- The outline's pieces in its own frame: a to b ahead of the axle, half wide, y0 to y1 high.
function ForkliftDrive.pieces(lift: number, load: Load?): { Piece }
	local list: { Piece } = {
		{ a = -SIZE.rear, b = 1, half = SIZE.half, y0 = 0.15, y1 = SIZE.bodyTop },
		-- the mast's inner channels rise with the forks
		{ a = 1, b = SIZE.mast, half = SIZE.mastHalf, y0 = 0.15, y1 = SIZE.mastTop + lift },
		{ a = SIZE.mast, b = SIZE.fork, half = SIZE.forkHalf, y0 = lift + SIZE.forkY0, y1 = lift + SIZE.forkY1 },
	}
	if load then
		local a = SIZE.mast + ForkliftDrive.GAP
		table.insert(list, {
			a = a,
			b = a + load.depth,
			half = load.width / 2,
			y0 = lift + SIZE.forkY1,
			y1 = lift + SIZE.forkY1 + load.height,
		})
	end
	return list
end

-- How far a piece reaches into a solid (0 or less: apart), by the separating axes of the two boxes.
local function into(p: Pose, piece: Piece, s: Solid): number
	if piece.y1 <= s.y0 + TOUCH or piece.y0 >= s.y1 - TOUCH then
		return 0
	end
	local ux, uz = math.cos(p.heading), math.sin(p.heading)
	local mid, hl, hw = (piece.a + piece.b) / 2, (piece.b - piece.a) / 2, piece.half
	local dx, dz = s.x - (p.x + ux * mid), s.z - (p.z + uz * mid)
	local reach = hl + hw + s.hx + s.hz
	if math.abs(dx) > reach or math.abs(dz) > reach then
		return 0
	end
	local t = s.turn or 0
	local vx, vz = math.cos(t), math.sin(t)
	local c, d = math.abs(ux * vx + uz * vz), math.abs(ux * vz - uz * vx)
	local deep = hl + s.hx * c + s.hz * d - math.abs(dx * ux + dz * uz)
	deep = math.min(deep, hw + s.hx * d + s.hz * c - math.abs(-dx * uz + dz * ux))
	deep = math.min(deep, s.hx + hl * c + hw * d - math.abs(dx * vx + dz * vz))
	deep = math.min(deep, s.hz + hl * d + hw * c - math.abs(-dx * vz + dz * vx))
	return if deep > TOUCH then deep else 0
end

-- How far a point is outside the work area (0 inside).
local function outside(area: Area, x: number, z: number): number
	local best = math.huge
	for _, r in area do
		local dx = math.max(r.x0 - x, x - r.x1, 0)
		local dz = math.max(r.z0 - z, z - r.z1, 0)
		best = math.min(best, math.sqrt(dx * dx + dz * dz))
		if best <= 0 then
			return 0
		end
	end
	return best
end

-- The floor's height at a point (the drive axle's middle: that's what the forklift stands on).
function ForkliftDrive.floorAt(world: World, x: number, z: number): number
	if world.rises then
		for _, r in world.rises do
			if x >= r.x0 and x <= r.x1 and z >= r.z0 and z <= r.z1 then
				return r.y0 + (r.y1 - r.y0) * (z - r.z0) / (r.z1 - r.z0)
			end
		end
	end
	return 0
end

-- How deep it is into anything solid, and how far outside the work area, at a pose. Both 0: clear.
-- `lift` is the forks' height over the floor it's standing on.
function ForkliftDrive.trouble(world: World, p: Pose, lift: number, load: Load?): (number, number)
	local solid, edge = 0, 0
	local floor = ForkliftDrive.floorAt(world, p.x, p.z)
	local ux, uz = math.cos(p.heading), math.sin(p.heading)
	for _, piece in ForkliftDrive.pieces(lift, load) do
		piece.y0 += floor
		piece.y1 += floor
		for _, s in world.solids do
			solid = math.max(solid, into(p, piece, s))
		end
		-- its rim, a point at least every stud: an area of several boxes has inside corners
		local n = math.max(1, math.ceil(piece.b - piece.a))
		local m = math.max(1, math.ceil(piece.half * 2))
		for i = 0, n do
			local a = piece.a + (piece.b - piece.a) * i / n
			for j = 0, m, if i == 0 or i == n then 1 else m do
				local r = -piece.half + piece.half * 2 * j / m
				edge = math.max(edge, outside(world.area, p.x + ux * a - uz * r, p.z + uz * a + ux * r))
			end
		end
	end
	return solid, if edge > TOUCH then edge else 0
end

function ForkliftDrive.clear(world: World, p: Pose, lift: number, load: Load?): boolean
	local solid, edge = ForkliftDrive.trouble(world, p, lift, load)
	return solid == 0 and edge == 0
end

-- Clear with `room` studs to spare from everything solid: a spot anyone can drive out of (Reset).
function ForkliftDrive.roomy(world: World, p: Pose, lift: number, load: Load?, room: number): boolean
	local near: { Solid } = {}
	for _, s in world.solids do
		local far = s.hx + s.hz + room + 8
		if math.abs(s.x - p.x) < far and math.abs(s.z - p.z) < far then
			table.insert(near, { x = s.x, z = s.z, hx = s.hx + room, hz = s.hz + room, turn = s.turn, y0 = s.y0, y1 = s.y1 })
		end
	end
	return ForkliftDrive.clear({ area = world.area, solids = near, rises = world.rises }, p, lift, load)
end

-- Is all of it (forks too) inside a marked box? Half a stud over the line still counts.
function ForkliftDrive.within(p: Pose, box: { x: number, z: number, hx: number, hz: number }): boolean
	local ux, uz = math.cos(p.heading), math.sin(p.heading)
	for _, c in { { -SIZE.rear, SIZE.half }, { -SIZE.rear, -SIZE.half }, { SIZE.mast, SIZE.half }, { SIZE.mast, -SIZE.half }, { SIZE.fork, SIZE.forkHalf }, { SIZE.fork, -SIZE.forkHalf } } do
		local x, z = p.x + ux * c[1] - uz * c[2], p.z + uz * c[1] + ux * c[2]
		if math.abs(x - box.x) > box.hx + 0.5 or math.abs(z - box.z) > box.hz + 0.5 then
			return false
		end
	end
	return true
end

----------------------------------------------------------------------------------------------------
-- One frame
----------------------------------------------------------------------------------------------------
local function toward(now: number, want: number, by: number): number
	return if now < want then math.min(want, now + by) else math.max(want, now - by)
end

-- The most it may drive at now.
function ForkliftDrive.limit(h: Handling, s: State, slow: boolean?): number
	local top = if slow or s.lift > ForkliftDrive.CARRY + 0.05 then h.slowSpeed else h.topSpeed
	local curve = math.abs(ForkliftDrive.curve(h, s.steer))
	return if curve > 1e-6 then math.min(top, h.turnRate / curve) else top
end

export type Hit = "Solid" | "Edge"

-- Moves `s` on by `dt` in place. Returns what stopped it, if anything did: something solid, or the
-- work area's edge.
function ForkliftDrive.step(h: Handling, s: State, input: Input, world: World, load: Load?, dt: number): Hit?
	-- the steering, with a dead zone in the middle
	local a = math.abs(math.clamp(input.steer, -1, 1))
	a = if a <= DEADZONE then 0 else ((a - DEADZONE) / (1 - DEADZONE)) ^ h.steerCurve
	s.steer = toward(s.steer, math.sign(input.steer) * a, dt / (if input.touch then h.touchSteerTime else h.steerTime))

	-- the speed: Forward and Back go straight from one to the other
	local limit = ForkliftDrive.limit(h, s, input.slow)
	local want = math.clamp(input.drive, -1, 1) * limit
	local easing = want * s.speed < 0 or math.abs(want) < math.abs(s.speed)
	s.speed = toward(s.speed, want, (if easing then h.brake else h.accel) * dt)
	-- never faster round a bend than its turning rate: held to it exactly, so the back never whips
	local curve = ForkliftDrive.curve(h, s.steer)
	if math.abs(curve) > 1e-6 then
		local most = h.turnRate / math.abs(curve)
		s.speed = math.clamp(s.speed, -most, most)
	end
	if s.speed == 0 then
		return nil
	end

	-- the way: in short pieces, so nothing thin is stepped over, each only if it's clear or gets it out
	local left = s.speed * dt
	local solid, edge = ForkliftDrive.trouble(world, s, s.lift, load)
	while math.abs(left) > 1e-6 do
		-- (the back corner travels up to seven times as far as the axle at full lock)
		local most = 0.25 / (1 + 6.2 * math.abs(curve))
		local ds = math.clamp(left, -most, most)
		local moved = false
		for _, share in { 1, 0.5, 0.2 } do
			local to = ForkliftDrive.along(s, ds * share, curve)
			local solid2, edge2 = ForkliftDrive.trouble(world, to, s.lift, load)
			if solid2 <= solid and edge2 <= edge then
				s.x, s.z, s.heading = to.x, to.z, to.heading
				solid, edge = solid2, edge2
				moved = share == 1
				break
			end
		end
		if not moved then
			s.speed = 0
			local to = ForkliftDrive.along(s, ds, curve)
			local solid2 = ForkliftDrive.trouble(world, to, s.lift, load)
			return if solid2 > solid then "Solid" else "Edge"
		end
		left -= ds
	end
	return nil
end

----------------------------------------------------------------------------------------------------
-- The forks
----------------------------------------------------------------------------------------------------
-- The height of a stop for these forks: a pallet is carried a little over its shelf.
function ForkliftDrive.stopHeight(stop: Stop, loaded: boolean): number
	return if loaded and stop.y > ForkliftDrive.CARRY then stop.y + ForkliftDrive.CLEAR else stop.y
end

-- The stop above (dir 1) or below (-1), or nil at the end. Loaded forks skip the floor.
function ForkliftDrive.nextStop(stops: { Stop }, now: number, dir: number, loaded: boolean): number?
	local i = now + dir
	local stop = stops[i]
	if not stop or (loaded and stop.floor) then
		return nil
	end
	return i
end

-- Moves the forks toward their stop, slowing in at the end. They wait at anything in the way, over
-- or under. Returns true once they're there.
function ForkliftDrive.liftStep(h: Handling, s: State, stops: { Stop }, world: World, load: Load?, dt: number): boolean
	local want = ForkliftDrive.stopHeight(stops[s.stop], load ~= nil)
	local left = want - s.lift
	if math.abs(left) < 1e-4 then
		s.lift = want
		return true
	end
	local speed = math.clamp(math.abs(left) * 5, 0.25, h.liftSpeed)
	local to = toward(s.lift, want, speed * dt)
	local solid = ForkliftDrive.trouble(world, s, s.lift, load)
	local solid2 = ForkliftDrive.trouble(world, s, to, load)
	if solid2 > solid then
		return false
	end
	s.lift = to
	return to == want
end

----------------------------------------------------------------------------------------------------
-- Lining up with a pallet, or a place for one
----------------------------------------------------------------------------------------------------
-- Where the middle of a carried pallet is.
function ForkliftDrive.loadAt(p: Pose, depth: number): (number, number)
	local a = SIZE.mast + ForkliftDrive.GAP + depth / 2
	return p.x + math.cos(p.heading) * a, p.z + math.sin(p.heading) * a
end

export type Aim = {
	along: number, -- studs still to drive forward (- too far in)
	side: number, -- studs the target is to the right (- left)
	turn: number, -- radians the target is turned to the right
	ready: boolean,
	why: string?, -- when it isn't: "Drive in", "Back up a little", "Move over" or "Straighten up"
}

-- How the forks stand to a pallet or a place whose middle is x, z and whose length lies along
-- `heading`. A pallet can be taken from either end.
function ForkliftDrive.aim(p: Pose, x: number, z: number, heading: number, depth: number): Aim
	local lx, lz = ForkliftDrive.loadAt(p, depth)
	local dx, dz = x - lx, z - lz
	local ux, uz = math.cos(p.heading), math.sin(p.heading)
	local along, side = dx * ux + dz * uz, -dx * uz + dz * ux
	local turn = (heading - p.heading + math.pi / 2) % math.pi - math.pi / 2
	local why: string? = nil
	if math.abs(turn) > ForkliftDrive.TURN then
		why = "Straighten up"
	elseif math.abs(side) > ForkliftDrive.SIDE then
		why = "Move over"
	elseif along > ForkliftDrive.ALONG then
		why = "Drive in"
	elseif along < -ForkliftDrive.ALONG then
		why = "Back up a little"
	end
	return { along = along, side = side, turn = turn, ready = why == nil, why = why }
end

-- The last bit of error, taken out for a driver who has lined up roughly, lets go of the steering and drives
-- in: it's eased sideways and round onto the pallet's (or the place's) middle line, a little for each stud it
-- would travel, so also while it's held up at the edge of a rack. Never into anything. Steering it there
-- instead would swing the load wide, and a shelf has half a stud either side (tried on the plans, 2026-12-27).
-- `speed` is how fast the driver wants to go, forward only. True while it's helping.
ForkliftDrive.HELP_SIDE = 1.2 -- the axle's middle from that line
ForkliftDrive.HELP_ALONG = 6
ForkliftDrive.HELP_TURN = math.rad(20)
local EASE_SIDE, EASE_TURN = 0.35, math.rad(8) -- for each stud
function ForkliftDrive.help(s: State, aim: Aim, speed: number, world: World, load: Load?, dt: number): boolean
	if
		speed <= 0
		or aim.along > ForkliftDrive.HELP_ALONG
		or aim.along < -ForkliftDrive.ALONG
		or math.abs(aim.turn) > ForkliftDrive.HELP_TURN
	then
		return false
	end
	-- how far the line is to the axle's right
	local reach = SIZE.mast + ForkliftDrive.GAP + 2 + aim.along
	local off = aim.side * math.cos(aim.turn) - reach * math.sin(aim.turn)
	if math.abs(off) > ForkliftDrive.HELP_SIDE then
		return false
	end
	local ds = speed * dt
	local side = math.clamp(off, -EASE_SIDE * ds, EASE_SIDE * ds)
	local turn = math.clamp(aim.turn, -EASE_TURN * ds, EASE_TURN * ds)
	local solid, edge = ForkliftDrive.trouble(world, s, s.lift, load)
	for _, share in { { 1, 1 }, { 0, 1 }, { 1, 0 } } do
		local h = s.heading + aim.turn -- (sideways is square to the line)
		local to = { x = s.x - math.sin(h) * side * share[1], z = s.z + math.cos(h) * side * share[1], heading = s.heading + turn * share[2] }
		local solid2, edge2 = ForkliftDrive.trouble(world, to, s.lift, load)
		if solid2 <= solid and edge2 <= edge then
			s.x, s.z, s.heading = to.x, to.z, to.heading
			break
		end
	end
	return true
end

-- How neatly it was lined up, 1 exact to 0 at the edge of what counts. For the rating, never to fail.
function ForkliftDrive.neatness(aim: Aim): number
	local off = math.max(math.abs(aim.side) / ForkliftDrive.SIDE, math.abs(aim.turn) / ForkliftDrive.TURN)
	return math.clamp(1 - off, 0, 1)
end

return ForkliftDrive
