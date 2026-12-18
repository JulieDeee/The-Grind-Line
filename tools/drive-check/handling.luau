--!nocheck
-- Prints how a driven vehicle handles, frame by frame at 60 fps, from Util/Chassis and its figures
-- in Config/Vehicles: times to speed, stopping, how much lock it may use and how sharply it turns at
-- each speed, the slider's feel and how the steering comes back. Read-only.
--   lune run tools/drive-check/handling [vehicle id]   (default WorkPickup)
local process = require("@lune/process")
local Chassis = require("../../src/shared/Util/Chassis")
local Vehicles = require("../../src/shared/Config/Vehicles")

local id = process.args[1] or "WorkPickup"
local d = Vehicles.DRIVEN[id]
assert(d, `no driven vehicle {id}`)
local h = d.handling
local DT = 1 / 60

local function run(s, input, seconds, each)
	for i = 1, math.floor(seconds / DT + 0.5) do
		Chassis.step(h, s, input, DT)
		if each then
			each(i * DT, s)
		end
	end
	return s
end

print(`{d.name}: top {h.topSpeed}, reverse {h.reverseSpeed}, server limit {d.limit}`)

-- speed from a standstill, full gas
local marks, s = {}, Chassis.new()
local quarter, half, ninety
run(s, { gas = 1, brake = 0, steer = 0 }, 7, function(t, st)
	quarter = quarter or (st.speed >= h.topSpeed * 0.25 and t) or nil
	half = half or (st.speed >= h.topSpeed * 0.5 and t) or nil
	ninety = ninety or (st.speed >= h.topSpeed * 0.98 and t) or nil
	for _, m in { 1, 2, 3, 4, 5 } do
		if math.abs(t - m) < DT / 2 then
			table.insert(marks, string.format("%ds %.1f", m, st.speed))
		end
	end
end)
print(string.format("full gas: 25%% at %.2fs, half at %.2fs, 98%% at %.2fs; %s", quarter, half, ninety, table.concat(marks, ", ")))
print(string.format("pull at a standstill %.1f, at half speed %.1f, near the top %.1f studs/s²",
	Chassis.pull(h.topSpeed, h.accelTime, 0, h.launch), Chassis.pull(h.topSpeed, h.accelTime, h.topSpeed / 2, h.launch),
	Chassis.pull(h.topSpeed, h.accelTime, h.topSpeed * 0.95, h.launch)))

-- braking from the top
local b = { speed = h.topSpeed, steer = 0, gear = "Drive", held = 0 }
local dist, t = 0, 0
while b.speed > 0 and t < 20 do
	Chassis.step(h, b, { gas = 0, brake = 1, steer = 0 }, DT)
	dist += b.speed * DT
	t += DT
end
print(string.format("full brake from %d: stops in %.1f studs, %.2f s (formula %.1f)", h.topSpeed, dist, t, Chassis.stoppingDistance(h, h.topSpeed)))
local tap = { speed = 30, steer = 0, gear = "Drive", held = 0 }
run(tap, { gas = 0, brake = 1, steer = 0 }, 0.1)
print(string.format("a 0.1 s tap of the brake at 30 takes off %.1f studs/s", 30 - tap.speed))

-- reverse
local r = Chassis.new()
local rt
run(r, { gas = 0, brake = 1, steer = 0 }, 4, function(t2, st)
	rt = rt or (st.speed <= -h.reverseSpeed * 0.98 and t2) or nil
end)
print(string.format("reverse: holding brake from a stop backs at %.1f, 98%% reached %.2f s after pressing", r.speed, rt or -1))

-- steering at each speed
print("speed  lock share  angle  turn rate  sideways pull  turning circle (rear axle)")
for _, v in { 0, 5, 10, 15, 20, 25, 30, 40, 50, 60 } do
	local share = Chassis.reach(h, v)
	local ang = share * Chassis.maxAngle(h)
	local yaw = v * math.tan(ang) / h.wheelbase
	local rad = if ang > 0 then h.wheelbase / math.tan(ang) else math.huge
	print(string.format("%5d  %10.2f  %5.1f°  %6.1f°/s  %9.1f  %8.1f", v, share, math.deg(ang), math.deg(yaw), v * yaw, rad))
end

-- the slider's curve
local row = {}
for _, x in { 0.04, 0.1, 0.25, 0.5, 0.75, 1 } do
	table.insert(row, string.format("%.2f→%.2f", x, Chassis.shape(h, x)))
end
print("slider (thumb → steering): " .. table.concat(row, "  "))

-- steering in and back
local st = Chassis.new()
local full
run(st, { gas = 0, brake = 0, steer = 1, touch = true }, 2, function(t2, x)
	full = full or (x.steer >= 0.98 and t2) or nil
end)
local back
run(st, { gas = 0, brake = 0, steer = 0, touch = true }, 2, function(t2, x)
	back = back or (math.abs(x.steer) <= 0.02 and t2) or nil
end)
print(string.format("phone: 98%% of full lock in %.2f s from straight; let go, within 2%% of straight in %.2f s", full or -1, back or -1))
-- holding full right while slowing from 50 to 10: the lock grows back smoothly (biggest frame step)
local sl = { speed = h.topSpeed, steer = 0, gear = "Drive", held = 0 }
run(sl, { gas = 0, brake = 0, steer = 1 }, 1)
local prev, jump = sl.steer, 0
run(sl, { gas = 0, brake = 0.6, steer = 1 }, 4, function(_, x)
	jump = math.max(jump, math.abs(x.steer - prev))
	prev = x.steer
end)
print(string.format("full right held while braking from the top: biggest change in one frame %.3f of the lock (speed now %.1f)", jump, sl.speed))
