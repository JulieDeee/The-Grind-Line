--!strict
-- The driving step (Vehicle Gameplay M0; docs/gameplay/VEHICLE_GAMEPLAY_PLAN.md, section 2.2): what
-- the pedals and the steering do to a driven vehicle, frame by frame. Pure Luau, no Roblox APIs, so
-- the driver's screen runs it (DrivingController), the Lune tests check it, and the server could run
-- the same step one day.
--
-- How a vehicle turns: about the middle of its rear axle, as in the truck simulator
-- (tools/westbridge-plan/truck-sim.luau) that checked every yard, dock and junction.
--   * At full lock the middle of the FRONT axle runs on a circle of `turnRadius` (the model's
--     TurnRadius attribute), so full lock is asin(wheelbase / turnRadius).
--   * The middle of the rear axle then runs on a circle of wheelbase / tan(angle).
--   * The heading turns at speed * tan(angle) / wheelbase radians a second.
-- Signs: speed + is forward, steer + is to the right, and a + yaw rate turns the vehicle right
-- (clockwise seen from above). A pose's heading is as the simulator's: 0 faces east (+x), +90 south.
--
-- The pedals, as an automatic: gas speeds up and brake slows. Holding the brake at a standstill
-- engages reverse; then the brake pedal drives backwards and gas brakes. Holding gas at a standstill
-- goes back to drive.
--
-- Every figure that sets how a vehicle drives is in its Handling (Config/Vehicles), so each vehicle
-- can have its own character: speed, acceleration, braking and steering, set one by one.

local Chassis = {}

export type Handling = {
	wheelbase: number, -- studs between the axles (the model's Wheelbase)
	turnRadius: number, -- the front axle's middle at full lock (the model's TurnRadius)
	-- speed
	topSpeed: number, -- studs/s forward
	reverseSpeed: number, -- studs/s backward (slow, for parking and backing onto docks)
	-- acceleration
	accelTime: number, -- seconds from a standstill to the top speed, full gas, level road
	launch: number, -- the pull at a standstill against its average: 1 is even all the way; more is
	-- a stronger start that eases off toward the top (1 to 1.4)
	throttleRamp: number, -- seconds for the gas to come fully on when pressed (a button or key is
	-- all or nothing; this keeps the start smooth)
	-- braking
	brakeDecel: number, -- studs/s² with the brake fully down
	brakeRamp: number, -- seconds for the brake to come fully on (short: responsive, never a jolt)
	coastDecel: number, -- studs/s² with neither pedal (engine braking and rolling)
	-- steering
	steerTime: number, -- seconds from straight ahead to full lock (keys and sticks)
	touchSteerTime: number, -- the same on a phone's steering slider
	returnTime: number, -- seconds from full lock back to straight once the steering is let go
	steerCurve: number, -- the slider's and stick's feel: 1 is even; more makes the middle finer
	cornerGrip: number, -- studs/s²: the most sideways pull a turn may ask for. All of the lock is
	-- there at low speeds; above them the lock eases off, smoothly, so a turn at speed stays gentle
	reverseHold: number, -- seconds holding the other pedal at a standstill to change direction
}

export type Gear = "Drive" | "Reverse"

export type State = {
	speed: number, -- studs/s along the vehicle (+ forward)
	steer: number, -- -1 to 1: the share of full lock (+ right)
	gear: Gear,
	held: number, -- seconds the other pedal has been held at a standstill
	gas: number?, -- the pedals as they are now (0 to 1), easing on toward what's pressed
	brake: number?,
}

export type Input = {
	gas: number, -- 0 to 1
	brake: number, -- 0 to 1
	steer: number, -- -1 (left) to 1 (right)
	touch: boolean?, -- steering from a phone's slider
}

export type Pose = { x: number, z: number, heading: number } -- the rear axle's middle; radians

-- Slower than this (studs/s) counts as standing still, for changing direction.
Chassis.STILL = 0.4
-- The steering's dead zone: a thumb resting this close to the slider's middle (or a stick's) steers
-- nothing, so nothing pulls to one side.
Chassis.DEADZONE = 0.05
-- Near its goal the steering settles in over about this long (seconds), instead of stopping short.
Chassis.SETTLE = 0.06
-- How sharply the lock's limit at speed rounds off at the low-speed end: higher is a tighter bend.
local REACH_SOFTNESS = 6

function Chassis.new(): State
	return { speed = 0, steer = 0, gear = "Drive", held = 0, gas = 0, brake = 0 }
end

-- Full lock (radians).
function Chassis.maxAngle(h: Handling): number
	return math.asin(math.clamp(h.wheelbase / h.turnRadius, 0, 1))
end

-- The steering asked for, from -1 to 1: a dead zone in the middle, then the curve, so that small
-- movements of a thumb or a stick make small corrections. Keys (only -1, 0 or 1) are unchanged.
function Chassis.shape(h: Handling, x: number): number
	local a = math.abs(x)
	if a <= Chassis.DEADZONE then
		return 0
	end
	a = math.min((a - Chassis.DEADZONE) / (1 - Chassis.DEADZONE), 1)
	return math.sign(x) * a ^ h.steerCurve
end

-- The share of full lock the steering may use at a speed. Slow, all of it. Faster, the angle whose
-- turn pulls sideways at cornerGrip (speed² × tan(angle) / wheelbase), so the lock eases off
-- progressively as the speed rises and comes back as it falls. A smooth curve, no sudden change.
local function soft(r: number): number
	return (1 + r ^ -REACH_SOFTNESS) ^ (-1 / REACH_SOFTNESS)
end
function Chassis.reach(h: Handling, speed: number): number
	local full = Chassis.maxAngle(h)
	local v2 = speed * speed
	if v2 < 1e-6 or full <= 0 then
		return 1
	end
	local r = math.atan(h.cornerGrip * h.wheelbase / v2) / full
	return math.min(soft(r) / soft(math.pi / 2 / full), 1)
end

-- The circles at full lock: the front axle's middle (the turning radius) and the rear axle's.
function Chassis.circles(h: Handling): (number, number)
	local a = Chassis.maxAngle(h)
	return h.wheelbase / math.sin(a), h.wheelbase / math.tan(a)
end

-- Acceleration (studs/s²) at full gas, at a speed, for a gear whose top is `top`, reached in `time`.
-- The pull starts at `launch` times its average and eases to (2 - launch) times it at the top:
-- dv/dt = base * (S - (S - E) v / top) reaches `top` in exactly `time` with this base.
function Chassis.pull(top: number, time: number, v: number, launch: number?): number
	local S = math.clamp(launch or 1.2, 1, 1.9)
	local E = 2 - S
	local share = math.clamp(v / top, 0, 1)
	if S - E < 1e-6 then
		return top / time -- even all the way
	end
	local base = top * math.log(S / E) / ((S - E) * time)
	return base * (S - (S - E) * share)
end

-- A pedal comes on over `ramp` seconds and lets go at once.
local function ease(now: number, want: number, ramp: number, dt: number): number
	if want <= now or ramp <= 0 then
		return want
	end
	return math.min(want, now + dt / ramp)
end

-- One frame: changes `s` in place and returns it.
function Chassis.step(h: Handling, s: State, input: Input, dt: number): State
	local wantGas = math.clamp(input.gas, 0, 1)
	local wantBrake = math.clamp(input.brake, 0, 1)
	local gas = ease(s.gas or 0, wantGas, h.throttleRamp, dt)
	local brake = ease(s.brake or 0, wantBrake, h.brakeRamp, dt)
	s.gas, s.brake = gas, brake

	-- Changing direction, only at a standstill (by what's pressed, not how far it has come on)
	local still = math.abs(s.speed) < Chassis.STILL
	local wantsOther = if s.gear == "Drive" then wantBrake > 0.5 and wantGas < 0.1 else wantGas > 0.5 and wantBrake < 0.1
	if still and wantsOther then
		s.held += dt
		if s.held >= h.reverseHold then
			s.gear = if s.gear == "Drive" then "Reverse" else "Drive"
			s.held = 0
			s.speed = 0
		end
	else
		s.held = 0
	end

	-- In reverse the pedals swap over
	local go, stop, top, time, dir = gas, brake, h.topSpeed, h.accelTime, 1
	if s.gear == "Reverse" then
		go, stop, top, dir = brake, gas, h.reverseSpeed, -1
		time = h.accelTime * h.reverseSpeed / h.topSpeed
	end
	local along = s.speed * dir -- speed in the gear's own direction
	if along < 0 then
		-- rolling the other way (pushed, or back down a slope): it comes to a stop
		along = math.min(0, along + (h.brakeDecel * math.max(go, stop) + h.coastDecel) * dt)
	else
		local accel = go * Chassis.pull(top, time, along, h.launch)
		local decel = stop * h.brakeDecel + (if go < 0.05 then h.coastDecel else 0)
		along = math.max(0, along + (accel - decel) * dt)
		if along > top then
			along = math.max(top, along - h.brakeDecel * dt) -- over the top (downhill): eased back
		end
	end
	s.speed = along * dir

	-- Steering: shaped (dead zone and curve), held within the lock this speed allows, and moved
	-- toward at a steady rate that settles in gently at the end. Back toward straight (let go, or
	-- the speed rising) it goes at returnTime's rate.
	local target = Chassis.shape(h, math.clamp(input.steer, -1, 1)) * Chassis.reach(h, s.speed)
	local back = math.abs(target) < math.abs(s.steer) or target * s.steer < 0
	local over = if back then h.returnTime elseif input.touch then h.touchSteerTime else h.steerTime
	local rate = dt / over
	local diff = target - s.steer
	s.steer += math.clamp(diff * math.min(1, dt / Chassis.SETTLE), -rate, rate)
	if math.abs(target - s.steer) < 1e-4 then
		s.steer = target
	end
	return s
end

-- The pedals that bring it to a stop in the gear it's in (gas, brake): "Get out" holds these until it
-- has stopped. In reverse the pedals swap over (above), so there the stop pedal is the gas. (Fixed
-- 2026-12-19: holding the brake in reverse drove it backwards at full reverse speed for good, so it
-- never stopped and the driver couldn't get out.)
function Chassis.stopping(s: State): (number, number)
	if s.gear == "Reverse" then
		return 1, 0
	end
	return 0, 1
end

-- The front wheels' angle (radians, + right).
function Chassis.angle(h: Handling, s: State): number
	return s.steer * Chassis.maxAngle(h)
end

-- How fast the heading turns (radians/s, + right).
function Chassis.yawRate(h: Handling, s: State): number
	return s.speed * math.tan(Chassis.angle(h, s)) / h.wheelbase
end

-- The velocity of a point on the vehicle `ahead` studs in front of the rear axle and `right` studs
-- to its right, given the rear axle's speed and the yaw rate: (forward, rightward) studs/s.
function Chassis.pointVelocity(speed: number, yaw: number, ahead: number, right: number): (number, number)
	return speed - right * yaw, ahead * yaw
end

-- How far it takes to stop from a speed, brake pressed fully (as it comes on over brakeRamp).
function Chassis.stoppingDistance(h: Handling, speed: number): number
	local decel = h.brakeDecel + h.coastDecel
	local ramp = h.brakeRamp
	-- during the ramp the brake builds evenly from nothing: about half its force on average
	local lost = h.brakeDecel * ramp / 2
	local v = math.max(speed - (h.coastDecel * ramp + lost), 0)
	return (speed + v) / 2 * ramp + v * v / (2 * decel)
end

-- Moves a pose along by `ds` studs (negative backwards) at the front wheels' angle `angle`.
function Chassis.advance(h: Handling, p: Pose, ds: number, angle: number): Pose
	local k = math.tan(angle) / h.wheelbase
	local mid = p.heading + 0.5 * ds * k
	p.x += math.cos(mid) * ds
	p.z += math.sin(mid) * ds
	p.heading += ds * k
	return p
end

-- (For tractor-trailers, M7) A trailer's heading after its tractor moves `ds`, its kingpin over the
-- tractor's rear axle and `kingpinToAxle` ahead of the trailer's axle (as the truck simulator).
function Chassis.trailerHeading(tractorHeading: number, trailerHeading: number, ds: number, kingpinToAxle: number): number
	local mid = trailerHeading + 0.5 * ds * math.sin(tractorHeading - trailerHeading) / kingpinToAxle
	return trailerHeading + ds * math.sin(tractorHeading - mid) / kingpinToAxle
end

return Chassis
