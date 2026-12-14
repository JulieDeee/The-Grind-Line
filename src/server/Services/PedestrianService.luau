-- Neighborhood pedestrians (Milestone 4B, Config/Pedestrians): people out walking, dog walking,
-- jogging and window shopping around Maplewood. Built the same way as the customers' bodies
-- (ResidentService): one plan at a time per pedestrian (Util/Routine), written as a JSON attribute
-- on ReplicatedStorage.PedestrianStates.<id> only when it changes, and drawn on every player's
-- screen from it (ResidentController). Everyone in the server sees the same people in the same
-- places; nothing is sent or moved on the server while they walk.
--
-- Each pedestrian heads for a place their role likes (Config/Pedestrians STOPS; joggers just run
-- on), along the walking network, keeping to the right so people pass each other. At a crosswalk
-- they stop at the curb and look both ways, then cross. Sometimes they pause partway, and now and
-- then they head off out of the neighborhood; a little later someone else (another body from the
-- library, same role) comes in from the far end of another street. A place where a player has a
-- job running is skipped, and anyone stopped there moves on.
--
-- Ready for traffic (Milestone 4C): `crossing(id)` says who is on a crosswalk, or about to step
-- onto it, right now; and `where(id)` where any pedestrian is.
--
-- Milestone 4D: they go into the shops and the Community Center lobby (through the doors, walked
-- down the middle; DoorwayService opens them). Inside, they often go on to another display, and
-- in a shop now and then up to the counter, after which they leave the building. The market's
-- counter stays free while anyone has a grocery order to pick up. At a bench they sit a while.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)
local Pedestrians = require(ReplicatedStorage.Shared.Config.Pedestrians)
local Routine = require(ReplicatedStorage.Shared.Util.Routine)
local LongText = require(ReplicatedStorage.Shared.Util.LongText)
local JobService = require(script.Parent.JobService)

local PedestrianService = {}

local CHECK_SECONDS = 1 -- how often jobs at the places they stop (and plans run out) are checked
local DISTRICT = Districts.Maplewood -- the walking network here (Config/Pedestrians) is Maplewood's

type Crossing = { id: string, from: number, to: number }

type Walker = {
	id: string,
	role: string,
	template: string,
	state: Configuration,
	plan: Routine.Plan,
	node: string, -- where the current plan ends
	stop: Pedestrians.Stop?, -- the place they're headed for or stopped at
	speed: number, -- walking (or running) speed, studs a second
	crossings: { Crossing },
	token: number, -- bumped by every new plan, so an older plan's timer does nothing
	random: Random,
	failures: number, -- goes in a row with nowhere to go next (Pedestrians.STUCK)
	-- Milestone 5A.2: borrowed by a community event (a pacer), following only its plans; and, for
	-- someone who isn't the jogger, their own role to go back to afterwards.
	event: boolean?,
	loan: { role: string }?,
}

local walkers: { [string]: Walker } = {}
local taken: { [Pedestrians.Stop]: string } = {} -- stop -> the pedestrian using it
local crosswalkOf: { [string]: string } = {} -- "a|b" -> crosswalk id
for _, c in Pedestrians.CROSSWALKS do
	crosswalkOf[`{c.a}|{c.b}`] = c.id
	crosswalkOf[`{c.b}|{c.a}`] = c.id
end
local middle: { [string]: boolean } = {} -- "a|b" -> walked down the middle (a door, a tight way)
for _, d in Pedestrians.DOORWAYS do
	middle[`{d.a}|{d.b}`] = true
	middle[`{d.b}|{d.a}`] = true
end
for _, l in Pedestrians.NARROW do
	middle[`{l[1]}|{l[2]}`] = true
	middle[`{l[2]}|{l[1]}`] = true
end

local nodes = Pedestrians.nodes

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function between(r: Random, range: { number }): number
	return range[1] + r:NextNumber() * (range[2] - range[1])
end

local function distance(a: Routine.Point, b: Routine.Point): number
	return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2)
end

local function walkLength(points: { Routine.Point }): number
	local n = 0
	for i = 2, #points do
		n += distance(points[i - 1], points[i])
	end
	return n
end

-- The points of a walk kept to the right of the path's middle: `lanes[i]` studs for the stretch
-- from point i to i + 1 (the first and last points stay where they are). At each corner the walk
-- turns where the two kept-right lines meet, so it stays parallel to each stretch.
local function keepRight(points: { Routine.Point }, lanes: { number }): { Routine.Point }
	local out: { Routine.Point } = {}
	local function right(a: Routine.Point, b: Routine.Point): (number, number)
		local dx, dz = b[1] - a[1], b[2] - a[2]
		local len = math.sqrt(dx * dx + dz * dz)
		if len < 1e-6 then
			return 0, 0
		end
		return -dz / len, dx / len
	end
	for i, p in points do
		if i == 1 or i == #points then
			table.insert(out, { p[1], p[2] })
			continue
		end
		local ax, az = right(points[i - 1], p)
		local bx, bz = right(p, points[i + 1])
		local la, lb = lanes[i - 1], lanes[i]
		-- where the line `la` to the right of the stretch in meets the line `lb` right of the one out
		local det = ax * bz - az * bx
		if math.abs(det) < 0.05 then
			-- (nearly) straight on, or a turn back: step to the right of the way in
			table.insert(out, { p[1] + ax * la, p[2] + az * la })
		else
			local ca, cb = la, lb -- q . a = p . a + la, q . b = p . b + lb, relative to p
			local qx = (ca * bz - az * cb) / det
			local qz = (ax * cb - ca * bx) / det
			local reach = math.sqrt(qx * qx + qz * qz)
			local most = 2.5 * math.max(la, lb) -- a sharp corner: don't swing wide
			if reach > most then
				qx, qz = qx * most / reach, qz * most / reach
			end
			table.insert(out, { p[1] + qx, p[2] + qz })
		end
	end
	return out
end

-- The legs of a walk from (x, z) through `route` (node names) at `speed`, splitting it at the
-- crosswalks (a look both ways at the curb, then across) and maybe pausing once partway. Returns
-- the legs and the crosswalk times, starting from server time `t`.
local function walkLegs(
	w: Walker,
	x: number,
	z: number,
	route: { string },
	pose: string,
	t: number
): ({ Routine.Leg }, { Crossing })
	local manner = Pedestrians.MANNERS[w.role]
	local r = w.random
	-- the first point: the node they're at, or a spot partway along a link
	local first = route[1] and nodes[route[1]]
	local names = { if first and distance(first, { x, z }) <= 0.5 then route[1] else "" }
	local center: { Routine.Point } = { { x, z } }
	for _, name in route do
		local p = nodes[name]
		if distance(center[#center], p) > 0.5 then
			table.insert(center, { p[1], p[2] })
			table.insert(names, name)
		end
	end
	local lanes = {}
	for i = 2, #center do
		local key = `{names[i - 1]}|{names[i]}`
		lanes[i - 1] = if crosswalkOf[key]
			then Pedestrians.CROSS_LANE
			elseif middle[key] then 0 -- through a door or a tight way: down the middle
			else Pedestrians.LANE
	end
	local points = keepRight(center, lanes)
	-- Split into stretches: crosswalks on their own.
	type Stretch = { points: { Routine.Point }, cross: string? }
	local stretches: { Stretch } = {}
	local current: { Routine.Point } = { points[1] }
	for i = 2, #points do
		local cross = crosswalkOf[`{names[i - 1]}|{names[i]}`]
		if cross then
			if #current > 1 then
				table.insert(stretches, { points = current })
			end
			table.insert(stretches, { points = { points[i - 1], points[i] }, cross = cross })
			current = { points[i] }
		else
			table.insert(current, points[i])
		end
	end
	if #current > 1 then
		table.insert(stretches, { points = current })
	end
	-- Maybe one pause partway along a longer walk (never on a crosswalk).
	local pauseIn: number? = nil
	if walkLength(points) >= Pedestrians.PAUSE_MIN_WALK and r:NextNumber() < manner.pause then
		local candidates = {}
		for i, s in stretches do
			if not s.cross and walkLength(s.points) >= 12 then
				table.insert(candidates, i)
			end
		end
		if #candidates > 0 then
			pauseIn = candidates[r:NextInteger(1, #candidates)]
		end
	end
	local legs: { Routine.Leg } = {}
	local crossings: { Crossing } = {}
	local function walk(pts: { Routine.Point })
		local leg: Routine.Leg = { walk = pts, speed = w.speed, pose = if pose == "Walk" then nil else pose }
		table.insert(legs, leg)
		t += Routine.legSeconds(leg)
	end
	local function hold(seconds: number, holdPose: string, face: number?)
		table.insert(legs, { seconds = seconds, pose = holdPose, face = face })
		t += seconds
	end
	for i, s in stretches do
		if s.cross then
			local a, b = s.points[1], s.points[2]
			-- At the curb: look both ways (facing across), then cross.
			local look = between(r, manner.lookBothWays)
			local from = t
			hold(look, if w.role == "jogger" then "Idle" else "Look", Routine.yaw(a[1], a[2], b[1], b[2]))
			walk(s.points)
			table.insert(crossings, { id = s.cross, from = from, to = t })
		elseif i == pauseIn then
			-- stop somewhere along it: 30-70% of the way
			local pts = s.points
			local total = walkLength(pts)
			local at = total * (0.3 + 0.4 * r:NextNumber())
			local before: { Routine.Point } = { pts[1] }
			local rest: { Routine.Point } = {}
			local gone = 0
			for k = 2, #pts do
				local d = distance(pts[k - 1], pts[k])
				if #rest == 0 and gone + d >= at then
					local f = (at - gone) / d
					local mid = {
						pts[k - 1][1] + (pts[k][1] - pts[k - 1][1]) * f,
						pts[k - 1][2] + (pts[k][2] - pts[k - 1][2]) * f,
					}
					table.insert(before, mid)
					table.insert(rest, mid)
				end
				gone += d
				table.insert(if #rest > 0 then rest else before, pts[k])
			end
			walk(before)
			hold(between(r, manner.pauseSeconds), manner.pausePose)
			walk(rest)
		else
			walk(s.points)
		end
	end
	return legs, crossings
end

local nextPlan: (w: Walker) -> ()
local advance: (w: Walker) -> ()

local function publish(w: Walker, plan: Routine.Plan, crossings: { Crossing })
	w.plan = plan
	w.crossings = crossings
	w.token += 1
	local token = w.token
	LongText.set(w.state, "Plan", HttpService:JSONEncode(plan)) -- (11.4) longer than an attribute allows
	w.state:SetAttribute("Activity", plan.activity)
	local left = Routine.duration(plan) - (now() - plan.t0)
	task.delay(math.max(left, 0.1), function()
		if w.token == token then
			advance(w)
		end
	end)
end

local function free(w: Walker)
	if w.stop and taken[w.stop] == w.id then
		taken[w.stop] = nil
	end
	w.stop = nil
end

local function jobAt(stop: Pedestrians.Stop): boolean
	return (stop.property ~= nil and JobService.activeAt(stop.property) ~= nil)
		or (stop.busyWith ~= nil and JobService.running(stop.busyWith))
end

local function usable(w: Walker, s: Pedestrians.Stop): boolean
	return s.at ~= w.node and (taken[s] == nil or taken[s] == w.id) and not jobAt(s)
end

local function isEdge(name: string): boolean
	return table.find(Pedestrians.EDGES, name) ~= nil
end

-- A walk from where they are (`x`, `z`, at or near node `from`) to `to`, then `after` legs.
local function planTo(
	w: Walker,
	x: number,
	z: number,
	route: { string },
	activity: string,
	settle: boolean,
	after: { Routine.Leg }
)
	local t = now()
	local legs: { Routine.Leg } = {}
	local r = w.random
	if settle then
		table.insert(legs, { seconds = between(r, { 0.4, 1.4 }), pose = "Idle" })
	end
	local pose = if w.role == "jogger" then "Run" else "Walk"
	local start = t + Routine.duration({ t0 = 0, activity = "", legs = legs })
	local walk, crossings = walkLegs(w, x, z, route, pose, start)
	table.move(walk, 1, #walk, #legs + 1, legs)
	table.move(after, 1, #after, #legs + 1, legs)
	w.node = route[#route] or w.node
	publish(w, { t0 = t, activity = activity, legs = legs }, crossings)
end

-- Picks where a (non-jogging) pedestrian goes next: a stop their role likes, free, with no job
-- running there and not where they are (and not in the building `leaving`, if they've just been to
-- its counter); or now and then, off out of the neighborhood.
local function pickStop(w: Walker, leaving: string?): Pedestrians.Stop?
	local total = 0
	local options: { { stop: Pedestrians.Stop, weight: number } } = {}
	for _, s in Pedestrians.STOPS do
		local weight = s.weights[w.role] or 0
		if weight > 0 and usable(w, s) and (leaving == nil or s.area ~= leaving) then
			table.insert(options, { stop = s, weight = weight })
			total += weight
		end
	end
	local roll = w.random:NextNumber() * total
	for _, o in options do
		roll -= o.weight
		if roll <= 0 then
			return o.stop
		end
	end
	return if #options > 0 then options[#options].stop else nil
end

-- Another stop in the same building as `prev` (Milestone 4D): its counter now and then (when it
-- has one, and it's free), otherwise another display. Nil if there's nowhere free.
local function pickInside(w: Walker, prev: Pedestrians.Stop): Pedestrians.Stop?
	local counter: Pedestrians.Stop? = nil
	local total = 0
	local options: { { stop: Pedestrians.Stop, weight: number } } = {}
	for _, s in Pedestrians.STOPS do
		if s.area ~= prev.area or s == prev or not usable(w, s) then
			continue
		end
		if s.checkout then
			counter = s
		else
			local weight = math.max(s.weights[w.role] or 0, 0.05)
			table.insert(options, { stop = s, weight = weight })
			total += weight
		end
	end
	if counter and (#options == 0 or w.random:NextNumber() < Pedestrians.TO_COUNTER) then
		return counter
	end
	local roll = w.random:NextNumber() * total
	for _, o in options do
		roll -= o.weight
		if roll <= 0 then
			return o.stop
		end
	end
	return if #options > 0 then options[#options].stop else nil
end

-- What they do on arriving at a stop: stand there for a while; or, at a bench, turn round, sit down
-- on the seat, and stand up again in front of it.
local function stopLegs(w: Walker, stop: Pedestrians.Stop): { Routine.Leg }
	local r = w.random
	local at = nodes[stop.at]
	local face = stop.face
	local yaw = if face then Routine.yaw(at[1], at[2], face[1], face[2]) else nil
	local seat = stop.sit
	if seat then
		return {
			{ seconds = 0.8, pose = "Idle", face = yaw },
			{ seconds = between(r, stop.seconds), pose = "Sit", face = yaw, at = { seat[1], seat[2] } },
			{ seconds = 0.7, pose = "Idle", face = yaw, at = { at[1], at[2] } },
		}
	end
	return { { seconds = between(r, stop.seconds), pose = stop.pose, face = yaw } }
end

-- The edge farthest from every player, for someone coming in (so nobody sees them appear).
local function quietEdge(r: Random): string
	local best, bestD = Pedestrians.EDGES[r:NextInteger(1, #Pedestrians.EDGES)], -1
	for _, name in Pedestrians.EDGES do
		local p = nodes[name]
		local nearest = math.huge
		for _, player in Players:GetPlayers() do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if root then
				nearest =
					math.min(nearest, math.sqrt((root.Position.X - p[1]) ^ 2 + (root.Position.Z - p[2]) ^ 2))
			end
		end
		-- some variety when nobody's close to any edge (or nobody's here)
		nearest = math.min(nearest, 1000) + r:NextNumber() * 40
		if nearest > bestD then
			best, bestD = name, nearest
		end
	end
	return best
end

local function usedTemplates(): { [string]: number }
	local used = {}
	for _, other in walkers do
		used[other.template] = (used[other.template] or 0) + 1
	end
	return used
end

-- A body from the library for this role: one nobody's using if there is one.
local function chooseTemplate(role: string, r: Random, except: string?): string
	local used = usedTemplates()
	local best, bestUse = nil, math.huge
	local names = {}
	for name, t in Pedestrians.TEMPLATES do
		if t.roles[role] then
			table.insert(names, name)
		end
	end
	table.sort(names)
	-- shuffle, so ties go to a random one
	for i = #names, 2, -1 do
		local j = r:NextInteger(1, i)
		names[i], names[j] = names[j], names[i]
	end
	for _, name in names do
		local use = (used[name] or 0) + (if name == except then 0.5 else 0)
		if use < bestUse then
			best, bestUse = name, use
		end
	end
	assert(best, `a body for {role}`)
	return best
end

-- Gives a pedestrian a (new) body, pace and dog.
local function dress(w: Walker, except: string?)
	local r = w.random
	w.template = chooseTemplate(w.role, r, except)
	local t = Pedestrians.TEMPLATES[w.template]
	if w.role == "jogger" then
		w.speed = between(r, Pedestrians.RUN_SPEED)
	else
		w.speed = between(r, Pedestrians.SPEEDS[t.kind])
		if w.role == "dog" then
			w.speed *= Pedestrians.DOG_PACE
		elseif w.role == "shopper" then
			w.speed *= Pedestrians.SHOP_PACE
		end
	end
	w.speed = math.floor(w.speed * 100 + 0.5) / 100
	local s = w.state
	s:SetAttribute("Template", w.template)
	s:SetAttribute("Scale", math.floor(between(r, Pedestrians.SCALE) * t.size * 1000 + 0.5) / 1000)
	if w.role == "dog" then
		local breeds = {}
		for name in DogWalks.BREEDS do
			table.insert(breeds, name)
		end
		table.sort(breeds)
		local breed = breeds[r:NextInteger(1, #breeds)]
		local coats = {}
		for name in DogWalks.BREEDS[breed].coats do
			table.insert(coats, name)
		end
		table.sort(coats)
		s:SetAttribute("DogBreed", breed)
		s:SetAttribute("DogCoat", coats[r:NextInteger(1, #coats)])
		s:SetAttribute("DogSize", math.floor(between(r, Pedestrians.DOG_SIZE) * 100 + 0.5) / 100)
	end
end

nextPlan = function(w: Walker)
	local r = w.random
	local here = Routine.at(w.plan, now())
	-- Off out of the neighborhood: away a while, then back in as someone else at another edge.
	if w.plan.activity == "Leaving" then
		free(w)
		local edge = nodes[w.node]
		publish(w, {
			t0 = now(),
			activity = "Away",
			legs = { { walk = { { edge[1], edge[2] } } }, { seconds = between(r, DISTRICT.pedestrianAway) } },
		}, {})
		return
	end
	if w.plan.activity == "Away" then
		if w.loan then
			-- back from running with an event: their own role again
			w.role = w.loan.role
			w.state:SetAttribute("Role", w.role)
			w.loan = nil
		end
		dress(w, w.template)
		w.node = quietEdge(r)
		local p = nodes[w.node]
		w.plan = { t0 = now(), activity = "Arriving", legs = { { walk = { { p[1], p[2] } } } } }
		here = Routine.at(w.plan, now())
	end
	-- the stop they've just been at (when they were there for it, not moved on by a job)
	local prev = if w.stop and w.node == w.stop.at then w.stop else nil
	free(w)
	local route: { string }?
	-- Joggers run on to another point of their loop, now and then stopping for a breather.
	if w.role == "jogger" then
		local options = {}
		for _, name in Pedestrians.JOG_TO do
			if name ~= w.node then
				table.insert(options, name)
			end
		end
		local exit = r:NextNumber() < Pedestrians.MANNERS.jogger.exit and not isEdge(w.node)
		local to = if exit
			then Pedestrians.EDGES[r:NextInteger(1, #Pedestrians.EDGES)]
			else options[r:NextInteger(1, #options)]
		route = Routine.path(nodes, Pedestrians.links, w.node, to)
		if not route then
			return
		end
		local after = {}
		local breather = Pedestrians.JOG_BREATHER
		if not exit and r:NextNumber() < breather.chance then
			after = { { seconds = between(r, breather.seconds), pose = "Idle" } }
		end
		planTo(w, here.x, here.z, route, if exit then "Leaving" else "Jog", false, after)
		return
	end
	-- Everyone else: inside a building, often another stop there (until they've been to the
	-- counter); otherwise a stop anywhere, or now and then off home.
	local manner = Pedestrians.MANNERS[w.role]
	local stop: Pedestrians.Stop? = nil
	if prev and prev.area and not prev.checkout and r:NextNumber() < Pedestrians.STAY then
		stop = pickInside(w, prev)
	end
	if not stop then
		local leaving = if prev and prev.checkout then prev.area else nil
		stop = if r:NextNumber() < manner.exit and not isEdge(w.node) then nil else pickStop(w, leaving)
	end
	if not stop then
		local to = Pedestrians.EDGES[r:NextInteger(1, #Pedestrians.EDGES)]
		route = Routine.path(nodes, Pedestrians.links, w.node, to)
		if route then
			planTo(w, here.x, here.z, route, "Leaving", not here.moving, {})
		end
		return
	end
	route = Routine.path(nodes, Pedestrians.links, w.node, stop.at)
	if not route then
		return
	end
	w.stop = stop
	taken[stop] = w.id
	planTo(w, here.x, here.z, route, stop.at, not here.moving, stopLegs(w, stop))
end

-- A job started where someone is stopped (or headed): they move on.
local function checkJobs()
	for _, w in walkers do
		local stop = w.stop
		if stop and jobAt(stop) then
			local here = Routine.at(w.plan, now())
			if here.moving then
				-- partway there: head on from where they are to the nearest node, then elsewhere
				free(w)
				local points = Routine.route(nodes, Pedestrians.links, here.x, here.z, w.node)
				local nearest = Routine.nearest(
					nodes,
					points[2] and points[2][1] or here.x,
					points[2] and points[2][2] or here.z
				)
				if nearest then
					w.node = nearest
					planTo(w, here.x, here.z, { nearest }, "MovingOn", false, {})
				end
			else
				advance(w)
			end
		end
	end
end

-- How far (studs) the nearest player is from (x, z); math.huge when nobody is here.
local function playerDistance(x: number, z: number): number
	local nearest = math.huge
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			nearest = math.min(nearest, math.sqrt((root.Position.X - x) ^ 2 + (root.Position.Z - z) ^ 2))
		end
	end
	return nearest
end

-- Someone with nowhere to go next (Pedestrians.STUCK): a moment looking around where they stand,
-- then another try from the nearest point of the walking network. After a few tries they head off
-- out of the neighborhood, but only while no player is near enough to see them go.
local function stuck(w: Walker)
	local r = w.random
	local here = Routine.at(w.plan, now())
	free(w)
	w.failures += 1
	local nearest = Routine.nearest(nodes, here.x, here.z)
	if nearest then
		w.node = nearest
	end
	local standing = { walk = { { here.x, here.z } } }
	local unseen = playerDistance(here.x, here.z) > Pedestrians.STUCK.SEEN
	if w.failures >= Pedestrians.STUCK.TRIES and unseen then
		warn(`[PedestrianService] {w.id} had nowhere to go from {w.node}; off out of the neighborhood`)
		w.failures = 0
		publish(w, {
			t0 = now(),
			activity = "Away",
			legs = { standing, { seconds = between(r, DISTRICT.pedestrianAway) } },
		}, {})
	else
		publish(w, {
			t0 = now(),
			activity = "LookAround",
			legs = { standing, { seconds = between(r, Pedestrians.STUCK.WAIT), pose = "Look" } },
		}, {})
	end
end

-- On to their next plan. Nothing to go on to counts as stuck.
advance = function(w: Walker)
	if w.event then
		-- borrowed by an event: they wait where they are until it gives them a plan or lets them go
		local here = Routine.at(w.plan, now())
		publish(w, {
			t0 = now(),
			activity = "EventWait",
			legs = { { walk = { { here.x, here.z } } }, { seconds = 600, pose = "Idle", face = here.yaw } },
		}, {})
		return
	end
	local token = w.token
	nextPlan(w)
	if w.token == token then
		stuck(w)
	else
		w.failures = 0
	end
end

-- A plan that ran out a while ago without a next one (its timer lost): moved on now.
local function checkOverdue()
	local t = now()
	for _, w in walkers do
		if t - w.plan.t0 - Routine.duration(w.plan) > Pedestrians.OVERDUE then
			warn(`[PedestrianService] {w.id}'s plan ran out without a next one; moving them on`)
			advance(w)
		end
	end
end

-- Where a pedestrian is right now (or at server time `t`); nil if there's no such pedestrian.
function PedestrianService.where(id: string, t: number?): Routine.State?
	local w = walkers[id]
	return w and Routine.at(w.plan, t or now())
end

-- Every pedestrian's id (for traffic to look out for them).
function PedestrianService.ids(): { string }
	local out = {}
	for id in walkers do
		table.insert(out, id)
	end
	table.sort(out)
	return out
end

-- Who is on a crosswalk (Config/Pedestrians CROSSWALKS id) right now, or stood at its curb about
-- to step onto it. For traffic to stop for (Milestone 4C).
function PedestrianService.crossing(crosswalkId: string): { string }
	local t = now()
	local out = {}
	for id, w in walkers do
		for _, c in w.crossings do
			if c.id == crosswalkId and t >= c.from and t <= c.to then
				table.insert(out, id)
			end
		end
	end
	table.sort(out)
	return out
end

----------------------------------------------------------------------------------------------------
-- Community events (Milestone 5A.2, EventService): pacers for a group run. An event borrows the
-- jogger and, if it needs another runner, someone else from the neighborhood (out of every
-- player's sight if possible, never a dog walker) dressed in the other runner's clothes for it.
-- Nobody is added: the count stays as Districts says. While borrowed they follow only the event's
-- plans. Given back, the jogger jogs on; anyone else jogs off out of the neighborhood and later
-- comes back as their usual self.
----------------------------------------------------------------------------------------------------
local RUNNER_BODIES = { "ManRunner", "WomanRunner" } -- the neighborhood's two runners
local HOLD_SECONDS = 600 -- a borrowed runner's last stand lasts until the event gives them back

-- Wears a particular body (one of TEMPLATES), at a jogger's pace.
local function wear(w: Walker, template: string)
	local t = Pedestrians.TEMPLATES[template]
	if not t then
		return
	end
	w.template = template
	w.speed = math.floor(between(w.random, Pedestrians.RUN_SPEED) * 100 + 0.5) / 100
	w.state:SetAttribute("Template", template)
	w.state:SetAttribute(
		"Scale",
		math.floor(between(w.random, Pedestrians.SCALE) * t.size * 1000 + 0.5) / 1000
	)
end

-- Up to `count` runners for an event: their ids, the jogger first.
function PedestrianService.borrowRunners(count: number): { string }
	local chosen: { Walker } = {}
	local ids = PedestrianService.ids()
	for _, id in ids do
		local w = walkers[id]
		if #chosen < count and w.role == "jogger" and not w.event then
			table.insert(chosen, w)
		end
	end
	if #chosen < count then
		-- someone else: out of the neighborhood first, then whoever is farthest from every player
		local others = {}
		for _, id in ids do
			local w = walkers[id]
			if not w.event and w.role ~= "jogger" and w.role ~= "dog" then
				local here = Routine.at(w.plan, now())
				local away = w.plan.activity == "Away"
				table.insert(
					others,
					{ w = w, score = if away then math.huge else playerDistance(here.x, here.z) }
				)
			end
		end
		table.sort(others, function(a, b)
			return a.score > b.score
		end)
		for _, o in others do
			if #chosen >= count then
				break
			end
			local w = o.w
			w.loan = { role = w.role }
			w.role = "jogger"
			w.state:SetAttribute("Role", "jogger")
			local wearing = {}
			for _, c in chosen do
				wearing[c.template] = true
			end
			local body = RUNNER_BODIES[w.random:NextInteger(1, #RUNNER_BODIES)]
			for _, name in RUNNER_BODIES do
				if not wearing[name] and Pedestrians.TEMPLATES[name] then
					body = name
					break
				end
			end
			wear(w, body)
			table.insert(chosen, w)
		end
	end
	local out = {}
	for _, w in chosen do
		free(w)
		w.event = true
		table.insert(out, w.id)
	end
	return out
end

-- (Milestone 8.2) Residents for a "Gathering" event (the Evening Social): out-of-the-way walkers
-- first (away from the neighborhood, then farthest from every player), never joggers or dog walkers,
-- in their own clothes. Given back with releaseRunner.
function PedestrianService.borrowGuests(count: number): { string }
	local others = {}
	for _, id in PedestrianService.ids() do
		local w = walkers[id]
		if not w.event and w.role ~= "jogger" and w.role ~= "dog" then
			local here = Routine.at(w.plan, now())
			local away = w.plan.activity == "Away"
			table.insert(
				others,
				{ w = w, score = if away then math.huge else playerDistance(here.x, here.z) }
			)
		end
	end
	table.sort(others, function(a, b)
		return a.score > b.score
	end)
	local out = {}
	for _, o in others do
		if #out >= count then
			break
		end
		free(o.w)
		o.w.event = true
		table.insert(out, o.w.id)
	end
	return out
end

-- The legs of a run from (x, z) along `points` at `speed`, keeping right (each point's own lane,
-- or the usual one; across a crosswalk the crossing lane), with a glance across at each curb.
-- Returns the legs and the crosswalk times, starting from server time `t`.
local function runLegs(
	x: number,
	z: number,
	points: { { x: number, z: number, cross: string?, lane: number? } },
	speed: number,
	t: number
): ({ Routine.Leg }, { Crossing })
	local center: { Routine.Point } = { { x, z } }
	local lanes: { number } = {}
	local crossAt: { [number]: string } = {} -- stretch index -> crosswalk
	for _, p in points do
		local last = center[#center]
		if math.abs(p.x - last[1]) + math.abs(p.z - last[2]) > 0.5 then
			table.insert(center, { p.x, p.z })
			lanes[#center - 1] = p.lane or (if p.cross then Pedestrians.CROSS_LANE else Pedestrians.LANE)
			if p.cross then
				crossAt[#center - 1] = p.cross
			end
		end
	end
	local pts = keepRight(center, lanes)
	local legs: { Routine.Leg } = {}
	local crossings: { Crossing } = {}
	local current: { Routine.Point } = { pts[1] }
	local function flush()
		if #current > 1 then
			local leg: Routine.Leg = { walk = current, speed = speed, pose = "Run" }
			table.insert(legs, leg)
			t += Routine.legSeconds(leg)
		end
	end
	for i = 2, #pts do
		local cross = crossAt[i - 1]
		if cross then
			flush()
			local a, b = pts[i - 1], pts[i]
			local from = t
			local look = 0.6
			table.insert(legs, { seconds = look, pose = "Idle", face = Routine.yaw(a[1], a[2], b[1], b[2]) })
			t += look
			local leg: Routine.Leg = { walk = { a, b }, speed = speed, pose = "Run" }
			table.insert(legs, leg)
			t += Routine.legSeconds(leg)
			table.insert(crossings, { id = cross, from = from, to = t })
			current = { b }
		else
			table.insert(current, pts[i])
		end
	end
	flush()
	return legs, crossings
end

-- A borrowed runner heads (along the walking network) to node `via`, then to (x, z), arriving by
-- server time `by` if they can (they speed up to at most 16), and waits there facing `face`.
-- `pose` (Milestone 8.2): how they go ("Run", the default; "Walk" for a Social's guests).
function PedestrianService.pacerGather(
	id: string,
	via: string,
	x: number,
	z: number,
	face: number,
	by: number,
	pose: string?
)
	local w = walkers[id]
	if not w or not w.event then
		return
	end
	local t = now()
	local here = Routine.at(w.plan, t)
	local route = Routine.path(nodes, Pedestrians.links, w.node, via) or { via }
	local guess = walkLength(Routine.route(nodes, Pedestrians.links, here.x, here.z, via)) + 8
	local jog = w.speed
	w.speed = math.clamp(guess / math.max(by - t - 4, 1), jog, 16)
	local legs, crossings = walkLegs(w, here.x, here.z, route, pose or "Run", t)
	w.speed = jog
	local last = nodes[via]
	table.insert(legs, { walk = { { last[1], last[2] }, { x, z } }, speed = 6, pose = "Walk" })
	table.insert(legs, { seconds = HOLD_SECONDS, pose = "Idle", face = face })
	w.node = via
	publish(w, { t0 = t, activity = "EventGather", legs = legs }, crossings)
end

-- A borrowed runner sets off at server time `at` along `points` at `speed`, then stands at the
-- end facing `face` until given back. Returns the server time they finish.
function PedestrianService.pacerRun(
	id: string,
	points: { { x: number, z: number, cross: string?, lane: number? } },
	speed: number,
	at: number,
	face: number
): number?
	local w = walkers[id]
	if not w or not w.event then
		return nil
	end
	local t = now()
	local here = Routine.at(w.plan, t)
	local legs: { Routine.Leg } = {}
	local start = math.max(at, t)
	if start > t then
		table.insert(legs, { seconds = start - t, pose = "Idle", face = here.yaw })
	end
	local run, crossings = runLegs(here.x, here.z, points, speed, start)
	table.move(run, 1, #run, #legs + 1, legs)
	local plan = { t0 = t, activity = "EventRun", legs = legs }
	local finish = t + Routine.duration(plan)
	table.insert(legs, { seconds = HOLD_SECONDS, pose = "Idle", face = face })
	local last = points[#points]
	w.node = if last then Routine.nearest(nodes, last.x, last.z) or w.node else w.node
	publish(w, plan, crossings)
	return finish
end

-- Gives a borrowed runner back to their routine.
function PedestrianService.releaseRunner(id: string)
	local w = walkers[id]
	if not w or not w.event then
		return
	end
	w.event = false
	local here = Routine.at(w.plan, now())
	w.node = Routine.nearest(nodes, here.x, here.z) or w.node
	if w.loan then
		-- jogs off out of the neighborhood; comes back later as their usual self (nextPlan)
		local best, bestLength = nil, math.huge
		for _, edge in Pedestrians.EDGES do
			local route = Routine.path(nodes, Pedestrians.links, w.node, edge)
			if route then
				local pts = {}
				for _, name in route do
					table.insert(pts, nodes[name])
				end
				local length = walkLength(pts)
				if length < bestLength then
					best, bestLength = route, length
				end
			end
		end
		if best then
			planTo(w, here.x, here.z, best, "Leaving", true, {})
			return
		end
	end
	advance(w)
end

function PedestrianService.Start()
	local folder = Instance.new("Folder")
	folder.Name = "PedestrianStates"
	local library = ReplicatedStorage:FindFirstChild("Pedestrians")
	if not library then
		warn("[PedestrianService] no ReplicatedStorage.Pedestrians; no pedestrians")
		return
	end
	-- Only bodies that are in the place.
	for name, t in Pedestrians.TEMPLATES do
		if not library:FindFirstChild(t.model) then
			warn(`[PedestrianService] no body {t.model}; {name} left out`)
			Pedestrians.TEMPLATES[name] = nil
		end
	end
	local roles = {}
	for role in DISTRICT.pedestrians do
		table.insert(roles, role)
	end
	table.sort(roles)
	local n = 0
	for _, role in roles do
		local hasBody = false
		for _, t in Pedestrians.TEMPLATES do
			hasBody = hasBody or t.roles[role] == true
		end
		if not hasBody then
			warn(`[PedestrianService] no body for {role}s`)
			continue
		end
		for _ = 1, DISTRICT.pedestrians[role] do
			n += 1
			local id = string.format("Ped%02d", n)
			local state = Instance.new("Configuration")
			state.Name = id
			state:SetAttribute("Role", role)
			state.Parent = folder
			local w: Walker = {
				id = id,
				role = role,
				template = "",
				state = state,
				plan = { t0 = now(), activity = "Start", legs = {} },
				node = "",
				speed = 4,
				crossings = {},
				token = 0,
				random = Random.new(),
				failures = 0,
			}
			walkers[id] = w
			dress(w)
			-- Start somewhere along their way: a free place their role uses.
			local starts = {}
			if role == "jogger" then
				starts = table.clone(Pedestrians.JOG_TO)
			else
				for _, s in Pedestrians.STOPS do
					if (s.weights[role] or 0) > 0 and taken[s] == nil then
						table.insert(starts, s.at)
					end
				end
			end
			w.node = starts[w.random:NextInteger(1, #starts)]
			local p = nodes[w.node]
			w.plan = { t0 = now(), activity = "Start", legs = { { walk = { { p[1], p[2] } } } } }
			nextPlan(w)
			-- already partway along
			local back = w.random:NextNumber() * Routine.duration(w.plan) * 0.6
			w.plan.t0 -= back
			for _, c in w.crossings do
				c.from -= back
				c.to -= back
			end
			publish(w, w.plan, w.crossings)
		end
	end
	folder.Parent = ReplicatedStorage
	task.spawn(function()
		while true do
			task.wait(CHECK_SECONDS)
			-- (Milestone 11.6) one error skips this tick, never the loop for the whole server
			local ok, problem = pcall(function()
				checkJobs()
				checkOverdue()
			end)
			if not ok then
				warn(`[PedestrianService] tick: {problem}`)
			end
		end
	end)
end

return PedestrianService
