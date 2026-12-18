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

local Chassis = {}

export type Handling = {
	wheelbase: number, -- studs between the axles (the model's Wheelbase)
	turnRadius: number, -- the front axle's middle at full lock (the model's TurnRadius)
	topSpeed: number, -- studs/s forward
	reverseSpeed: number, -- studs/s backward
	accelTime: number, -- seconds from a standstill to the top speed, full gas, level road
	brakeDecel: number, -- studs/s² with the brake fully down
	coastDecel: number, -- studs/s² with neither pedal (engine braking and rolling)
	steerTime: number, -- seconds from straight ahead to full lock
	highSpeedSteer: number, -- the share of full lock left at the top speed (steadier at speed)
	reverseHold: number, -- seconds holding the other pedal at a standstill to change direction
}

export type Gear = "Drive" | "Reverse"

export type State = {
	speed: number, -- studs/s along the vehicle (+ forward)
	steer: number, -- -1 to 1: the share of full lock (+ right)
	gear: Gear,
	held: number, -- seconds the other pedal has been held at a standstill
}

export type Input = {
	gas: number, -- 0 to 1
	brake: number, -- 0 to 1
	steer: number, -- -1 (left) to 1 (right)
}

export type Pose = { x: number, z: number, heading: number } -- the rear axle's middle; radians

-- Slower than this (studs/s) counts as standing still, for changing direction.
Chassis.STILL = 0.4
-- Returning the wheel toward the middle is this much quicker than turning it.
Chassis.RETURN = 1.6

-- The pull eases off toward the top speed: 1.2 times its average at a standstill, 0.8 at the top.
local TAPER_START, TAPER_END = 1.2, 0.8

function Chassis.new(): State
	return { speed = 0, steer = 0, gear = "Drive", held = 0 }
end

-- Full lock (radians).
function Chassis.maxAngle(h: Handling): number
	return math.asin(math.clamp(h.wheelbase / h.turnRadius, 0, 1))
end

-- The circles at full lock: the front axle's middle (the turning radius) and the rear axle's.
function Chassis.circles(h: Handling): (number, number)
	local a = Chassis.maxAngle(h)
	return h.wheelbase / math.sin(a), h.wheelbase / math.tan(a)
end

-- Acceleration (studs/s²) at full gas, at a speed, for a gear whose top is `top`, reached in `time`.
-- dv/dt = base * (S - (S - E) v / top) reaches `top` in exactly `time` with this base.
function Chassis.pull(top: number, time: number, v: number): number
	local base = top * math.log(TAPER_START / TAPER_END) / ((TAPER_START - TAPER_END) * time)
	return base * (TAPER_START - (TAPER_START - TAPER_END) * math.clamp(v / top, 0, 1))
end

-- One frame: changes `s` in place and returns it.
function Chassis.step(h: Handling, s: State, input: Input, dt: number): State
	local gas = math.clamp(input.gas, 0, 1)
	local brake = math.clamp(input.brake, 0, 1)

	-- Changing direction, only at a standstill
	local still = math.abs(s.speed) < Chassis.STILL
	local wantsOther = if s.gear == "Drive" then brake > 0.5 and gas < 0.1 else gas > 0.5 and brake < 0.1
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
		local accel = go * Chassis.pull(top, time, along)
		local decel = stop * h.brakeDecel + (if go < 0.05 then h.coastDecel else 0)
		along = math.max(0, along + (accel - decel) * dt)
		if along > top then
			along = math.max(top, along - h.brakeDecel * dt) -- over the top (downhill): eased back
		end
	end
	s.speed = along * dir

	-- Steering eases in and out, and turns less at speed
	local reach = 1 - (1 - h.highSpeedSteer) * math.clamp(math.abs(s.speed) / h.topSpeed, 0, 1)
	local target = math.clamp(input.steer, -1, 1) * reach
	local rate = dt / h.steerTime
	if math.abs(target) < math.abs(s.steer) or target * s.steer < 0 then
		rate *= Chassis.RETURN
	end
	s.steer += math.clamp(target - s.steer, -rate, rate)
	return s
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

-- How far it takes to stop from a speed, brake fully down.
function Chassis.stoppingDistance(h: Handling, speed: number): number
	return speed * speed / (2 * (h.brakeDecel + h.coastDecel))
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
