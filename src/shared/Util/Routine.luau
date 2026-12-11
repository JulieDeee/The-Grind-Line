--!strict
-- A resident's plan (Milestone 4A): what they do from a start time on, as walks along a list of
-- points and holds in one spot. Pure math with no Roblox services, so the server and every
-- player's screen get the same answer from the same plan and the same server clock, and it can be
-- tested with Lune. The server writes a plan when a resident starts something new; screens work
-- out where the resident is from it every frame (ResidentController), and the server can ask where
-- they are without moving anything (ResidentService.where).

local Routine = {}

-- A point on the ground: x and z (the screen finds the height).
export type Point = { number }

-- Walk along `points` at `speed` studs a second (moving with `pose`, "Walk" unless it says
-- otherwise: "Run" for a jogger), or stand at the end of the last walk for `seconds` facing `face`
-- (yaw, radians; 0 faces -Z) with `pose` (an animation name, Config/Residents). A stand can be
-- `at` a spot a short step away instead (sitting down on a bench seat, then standing up in front
-- of it again); the legs after it carry on from there.
export type Leg = {
	walk: { Point }?,
	speed: number?,
	seconds: number?,
	pose: string?,
	face: number?,
	at: Point?,
}

export type Plan = {
	t0: number, -- server time the plan starts
	activity: string, -- what it's for (an activity id, or "Safe": keeping clear of a job)
	legs: { Leg },
}

-- Where a resident is at a moment, and what they're doing.
export type State = {
	x: number,
	z: number,
	yaw: number, -- which way they face (0 = -Z)
	moving: boolean,
	pose: string, -- the walk's pose while moving ("Walk" unless the leg says otherwise)
	speed: number, -- studs a second while moving, 0 standing
	leg: number, -- which leg (past the end: the last)
	done: boolean, -- the plan is over (they hold the last pose)
}

-- The yaw that faces from (x0, z0) toward (x1, z1). A CFrame.Angles(0, yaw, 0) looks that way.
function Routine.yaw(x0: number, z0: number, x1: number, z1: number): number
	return math.atan2(-(x1 - x0), -(z1 - z0))
end

local function length(points: { Point }): number
	local n = 0
	for i = 2, #points do
		n += math.sqrt((points[i][1] - points[i - 1][1]) ^ 2 + (points[i][2] - points[i - 1][2]) ^ 2)
	end
	return n
end

-- Seconds a leg takes.
function Routine.legSeconds(leg: Leg): number
	if leg.walk then
		return length(leg.walk) / math.max(leg.speed or 4, 0.1)
	end
	return leg.seconds or 0
end

-- Seconds the whole plan takes.
function Routine.duration(plan: Plan): number
	local n = 0
	for _, leg in plan.legs do
		n += Routine.legSeconds(leg)
	end
	return n
end

-- Where the resident is `t` (server time) into the plan.
function Routine.at(plan: Plan, t: number): State
	local x, z, yaw, pose = 0, 0, 0, "Idle"
	-- Standing before their first walk (a moment's pause before setting off): where that walk
	-- starts, which is where they already are, facing the way it goes.
	for _, leg in plan.legs do
		local pts = leg.walk
		if pts and #pts > 0 then
			x, z = pts[1][1], pts[1][2]
			for s = 2, #pts do
				if math.abs(pts[s][1] - x) + math.abs(pts[s][2] - z) > 1e-3 then
					yaw = Routine.yaw(x, z, pts[s][1], pts[s][2])
					break
				end
			end
			break
		end
	end
	local elapsed = math.max(0, t - plan.t0)
	for i, leg in plan.legs do
		local secs = Routine.legSeconds(leg)
		if leg.walk then
			local pts = leg.walk
			if #pts == 0 then
				continue
			end
			if #pts == 1 then
				x, z = pts[1][1], pts[1][2]
			end
			-- along the walk: find the segment
			local go = if elapsed < secs then elapsed * (leg.speed or 4) else math.huge
			for s = 2, #pts do
				local a, b = pts[s - 1], pts[s]
				local d = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
				if d > 1e-3 then
					yaw = Routine.yaw(a[1], a[2], b[1], b[2])
				end
				if go <= d then
					local f = if d > 1e-3 then go / d else 1
					return {
						x = a[1] + (b[1] - a[1]) * f,
						z = a[2] + (b[2] - a[2]) * f,
						yaw = yaw,
						moving = true,
						pose = leg.pose or "Walk",
						speed = leg.speed or 4,
						leg = i,
						done = false,
					}
				end
				go -= d
				x, z = b[1], b[2]
			end
			pose = "Idle"
		else
			if leg.at then
				x, z = leg.at[1], leg.at[2]
			end
			if leg.face then
				yaw = leg.face
			end
			pose = leg.pose or "Idle"
			if elapsed < secs then
				return {
					x = x,
					z = z,
					yaw = yaw,
					moving = false,
					pose = pose,
					speed = 0,
					leg = i,
					done = false,
				}
			end
		end
		elapsed -= secs
	end
	return { x = x, z = z, yaw = yaw, moving = false, pose = pose, speed = 0, leg = #plan.legs, done = true }
end

-- The node nearest a point.
function Routine.nearest(nodes: { [string]: Point }, x: number, z: number): string?
	local best, bestD = nil, math.huge
	for name, p in nodes do
		local d = (p[1] - x) ^ 2 + (p[2] - z) ^ 2
		if d < bestD or (d == bestD and best and name < best) then
			best, bestD = name, d
		end
	end
	return best
end

-- Walking distance from every node to `to` along the links, and the next node on the way there.
local function toward(nodes: { [string]: Point }, links: { { string } }, to: string)
	local near: { [string]: { string } } = {}
	for _, l in links do
		near[l[1]] = near[l[1]] or {}
		near[l[2]] = near[l[2]] or {}
		table.insert(near[l[1]], l[2])
		table.insert(near[l[2]], l[1])
	end
	local dist: { [string]: number } = { [to] = 0 }
	local nextOf: { [string]: string } = {}
	local open = { [to] = true }
	while next(open) do
		local cur, curD = nil, math.huge
		for n in open do
			if dist[n] < curD or (dist[n] == curD and cur and n < cur) then
				cur, curD = n, dist[n]
			end
		end
		assert(cur, "an open node")
		open[cur] = nil
		for _, n in near[cur] or {} do
			local a, b = nodes[cur], nodes[n]
			local d = curD + math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
			if dist[n] == nil or d < dist[n] then
				dist[n], nextOf[n] = d, cur
				open[n] = true
			end
		end
	end
	return dist, nextOf
end

-- The nodes from `from` to `to` along the links (the shortest walk), both ends included; nil if
-- there's no way.
function Routine.path(
	nodes: { [string]: Point },
	links: { { string } },
	from: string,
	to: string
): { string }?
	local dist, nextOf = toward(nodes, links, to)
	if dist[from] == nil then
		return nil
	end
	local out = { from }
	while out[#out] ~= to do
		table.insert(out, nextOf[out[#out]])
	end
	return out
end

-- The points of a walk from (x, z) to node `to`, along the links. A resident is always at a node or
-- partway along a link, so the walk starts at that node, or at whichever end of that link makes it
-- shorter: it never cuts across. The first point is (x, z); a point within half a stud of the one
-- before it is skipped.
function Routine.route(
	nodes: { [string]: Point },
	links: { { string } },
	x: number,
	z: number,
	to: string
): { Point }
	local dist = toward(nodes, links, to)
	local nearest = Routine.nearest(nodes, x, z)
	local candidates = { [nearest or to] = true }
	local n = nearest and nodes[nearest]
	if n and (n[1] - x) ^ 2 + (n[2] - z) ^ 2 > 0.25 then
		-- partway along a link from the nearest node: the link whose line passes closest
		local other, otherD = nil, math.huge
		for _, l in links do
			local m = if l[1] == nearest then l[2] elseif l[2] == nearest then l[1] else nil
			if m then
				local p = nodes[m]
				local ux, uz = p[1] - n[1], p[2] - n[2]
				local len2 = ux * ux + uz * uz
				local f = if len2 > 0 then math.clamp(((x - n[1]) * ux + (z - n[2]) * uz) / len2, 0, 1) else 0
				local d = (n[1] + ux * f - x) ^ 2 + (n[2] + uz * f - z) ^ 2
				if d < otherD then
					other, otherD = m, d
				end
			end
		end
		if other then
			candidates[other] = true
		end
	end
	local start, best = to, math.huge
	for name in candidates do
		local d = dist[name]
		if d == nil then
			continue
		end
		local p = nodes[name]
		local total = math.sqrt((p[1] - x) ^ 2 + (p[2] - z) ^ 2) + d
		if total < best - 1e-6 or (math.abs(total - best) <= 1e-6 and name < start) then
			start, best = name, total
		end
	end
	local out: { Point } = { { x, z } }
	for _, name in Routine.path(nodes, links, start, to) or { to } do
		local p = nodes[name]
		local last = out[#out]
		if (p[1] - last[1]) ^ 2 + (p[2] - last[2]) ^ 2 > 0.25 then
			table.insert(out, { p[1], p[2] })
		end
	end
	return out
end

return Routine
