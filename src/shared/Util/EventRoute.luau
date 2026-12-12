--!strict
-- The server's check for a "Route" event (Milestone 5A.1): checkpoints reached in order, each no
-- sooner than the straight distance from the last one at Events.MAX_SPEED. A real route is never
-- shorter than a straight line, so a runner always passes; teleporting, skipping ahead or repeating
-- a checkpoint never counts. Pure functions, so Lune tests can run them.

local EventRoute = {}

export type Route = { radius: number, rise: number, checkpoints: { { x: number, z: number } } }

export type Progress = {
	reached: number, -- checkpoints reached, in order (0 = none yet)
	lastAt: number, -- when the last one was reached (the start of the run for the first)
	lastX: number, -- where it was (the meeting point for the first)
	lastZ: number,
	distance: number, -- studs between the checkpoints reached, along the route's straight legs
}

function EventRoute.start(startX: number, startZ: number, at: number): Progress
	return { reached = 0, lastAt = at, lastX = startX, lastZ = startZ, distance = 0 }
end

function EventRoute.finished(route: Route, p: Progress): boolean
	return p.reached >= #route.checkpoints
end

-- The next checkpoint, if any.
function EventRoute.nextCheckpoint(route: Route, p: Progress): { x: number, z: number }?
	return route.checkpoints[p.reached + 1]
end

-- A runner at (x, y, z) at time `now`. Returns true if this reaches the next checkpoint (and moves
-- the progress on). `groundY` is the checkpoint's ground height; `maxSpeed` studs per second.
function EventRoute.step(
	route: Route,
	p: Progress,
	x: number,
	y: number,
	z: number,
	groundY: number,
	now: number,
	maxSpeed: number
): boolean
	local cp = route.checkpoints[p.reached + 1]
	if not cp then
		return false
	end
	local dx, dz = x - cp.x, z - cp.z
	if dx * dx + dz * dz > route.radius * route.radius or math.abs(y - groundY) > route.rise then
		return false
	end
	-- Straight distance from where the last checkpoint was really counted (its own spot): the
	-- earliest a runner could be here.
	local leg = math.sqrt((cp.x - p.lastX) ^ 2 + (cp.z - p.lastZ) ^ 2)
	local soonest = math.max(0, leg - 2 * route.radius) / maxSpeed
	if now - p.lastAt < soonest then
		return false -- too fast: not counted now (it counts if they're still there once it could be)
	end
	p.reached += 1
	p.lastAt = now
	p.lastX, p.lastZ = cp.x, cp.z
	p.distance += leg
	return true
end

-- Total length of the route's straight legs from a starting spot (shown before a run).
function EventRoute.length(route: Route, startX: number, startZ: number): number
	local total, x, z = 0, startX, startZ
	for _, cp in route.checkpoints do
		total += math.sqrt((cp.x - x) ^ 2 + (cp.z - z) ^ 2)
		x, z = cp.x, cp.z
	end
	return total
end

return EventRoute
