-- Vehicle traffic (Milestone 4C, Config/Traffic): drives the cars, SUVs, pickups and vans through
-- Maplewood. Each vehicle is a route (Util/Drive) and a speed plan; a few times a second this
-- decides, for each one, whether to keep its speed, speed up or slow, and only when that changes
-- writes the new plan to ReplicatedStorage.TrafficStates.<Vehicle n> ("Motion"). Its route is
-- written once as it comes in ("Route"). Every screen draws it from those (TrafficController), so
-- nothing is moved here and nothing is sent while a vehicle holds its speed. No physics: the
-- vehicles touch nothing, so they can't hurt, push or trap anyone, or move anything.
--
-- What a driver looks out for, each decision:
--   * its speed: the street's, slower through junctions and turns;
--   * at a junction, its turn: an all-way stop first means a full stop at the line; then it goes
--     when nothing already in the junction crosses its way, nobody who got there first is still
--     waiting to cross its way, its way out is clear, and nobody is on a crosswalk it's about to
--     cross. First come, first through, so nobody waits forever;
--   * crosswalks: it stops short while anyone is on one or about to step onto it
--     (PedestrianService.crossing);
--   * whatever is on the road ahead in its way: another vehicle (it follows, keeping a gap),
--     a player, or one of the neighborhood's people. Someone who stays in the way is eased past
--     slowly after a wait (PLAYER_WAIT, PERSON_WAIT);
--   * stuck for long (STUCK_SECONDS): let through the junction holding it, then if still stuck it
--     leaves (once no player is near) and another comes in elsewhere.
-- At the end of its route (the end of a street) it leaves; after a moment another comes in at the
-- end of a street nobody is near.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Residents = require(ReplicatedStorage.Shared.Config.Residents)
local Traffic = require(ReplicatedStorage.Shared.Config.Traffic)
local Drive = require(ReplicatedStorage.Shared.Util.Drive)
local LongText = require(ReplicatedStorage.Shared.Util.LongText)
local PedestrianService = require(script.Parent.PedestrianService)
local ResidentService = require(script.Parent.ResidentService)

local TrafficService = {}

local MUST_BRAKE = 0.9 -- of BRAKING: brake now, to a stop or a speed, when it takes this much
local APART = 8.5 -- two ways through a junction this far apart (studs) can be taken at once
local YIELD_LOOK = 30 -- how near a give-way junction a vehicle asks for its turn
local DISTRICT = Districts.Maplewood -- the streets this drives (Config/Traffic) are Maplewood's

type Vehicle = {
	name: string,
	slot: number,
	state: Configuration,
	serial: number,
	typeName: string,
	kind: Traffic.VehicleType,
	route: Drive.Route?,
	motion: Drive.Motion,
	-- this decision's
	s: number,
	v: number,
	x: number,
	z: number,
	hx: number,
	hz: number,
	-- its junctions, by index into route.boxes
	nextBox: number, -- the first it hasn't left yet
	stopDone: { [number]: boolean },
	stoppedAt: number?, -- when it came to rest at a stop line
	granted: { [number]: boolean },
	-- someone in the way
	blocker: string?, -- who is holding it up (a person key or another vehicle's name)
	blockedSince: number?,
	easing: { [string]: number }, -- person key -> until when it eases past them
	stillSince: number?,
	nudged: boolean?, -- already let through a junction for being stuck, this time it stopped
	backAt: number?, -- off the road until then
}

type Person = { key: string, x: number, z: number, player: boolean }

type Stop = {
	p: number, -- where its middle has to be by then
	vt: number, -- the speed it has to be down to there
	kind: string, -- "zone", "line", "cross", "vehicle", "person"
	key: string?,
	optional: boolean, -- leave it if it would take more than the hardest braking
	follow: boolean?,
}

local vehicles: { Vehicle } = {}
local waiting: { [string]: { [Vehicle]: number } } = {} -- junction -> who is waiting, since when
local holders: { [string]: { [Vehicle]: number } } = {} -- junction -> who is in it (box index)
local fits: { [string]: boolean } = {} -- "moveA|moveB" -> can go at once
local random = Random.new()
local serials = 0

local function now(): number
	return Workspace:GetServerTimeNow()
end

for _, j in Traffic.JUNCTIONS do
	waiting[j.id] = {}
	holders[j.id] = {}
end

----------------------------------------------------------------------------------------------------
-- Publishing
----------------------------------------------------------------------------------------------------
local function setMotion(v: Vehicle, t: number, a: number, vT: number)
	v.motion = { t0 = t, s0 = v.s, v0 = v.v, a = a, vT = math.max(0, vT) }
	LongText.set(v.state, "Motion", Drive.encode(v.serial, v.motion)) -- (11.4) can pass 50 characters
end

local function leaveJunctions(v: Vehicle)
	for _, j in Traffic.JUNCTIONS do
		waiting[j.id][v] = nil
		holders[j.id][v] = nil
	end
end

local function takeOff(v: Vehicle, t: number)
	leaveJunctions(v)
	v.route = nil
	v.backAt = t + random:NextNumber(DISTRICT.vehicleRespawn[1], DISTRICT.vehicleRespawn[2])
	LongText.set(v.state, "Route", "")
	LongText.set(v.state, "Motion", "")
end

----------------------------------------------------------------------------------------------------
-- Coming in
----------------------------------------------------------------------------------------------------
local function pickType(): string
	local names = {}
	local total = 0
	for name, t in Traffic.TYPES do
		table.insert(names, name)
		total += t.weight
	end
	table.sort(names)
	local roll = random:NextNumber() * total
	for _, name in names do
		roll -= Traffic.TYPES[name].weight
		if roll <= 0 then
			return name
		end
	end
	return names[1]
end

local function playerNear(x: number, z: number, within: number): boolean
	for _, p in Players:GetPlayers() do
		local char = p.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local dx, dz = root.Position.X - x, root.Position.Z - z
			if dx * dx + dz * dz < within * within then
				return true
			end
		end
	end
	return false
end

local function vehicleNear(self: Vehicle, x: number, z: number, within: number): boolean
	for _, o in vehicles do
		if o ~= self and o.route then
			local dx, dz = o.x - x, o.z - z
			if dx * dx + dz * dz < within * within then
				return true
			end
		end
	end
	return false
end

-- Is distance s of a route clear of its junctions and crosswalks, with room for a body?
local function openRoad(route: Drive.Route, s: number, half: number): boolean
	for _, b in route.boxes do
		if s + half + 30 > b.sEnter - b.stopBack and s - half < b.sExit then
			return false
		end
	end
	for _, c in route.crossings do
		if s + half + 25 > c.sEnter and s - half < c.sExit then
			return false
		end
	end
	return true
end

-- Put a vehicle on the road. `anywhere` (when the server starts): partway along a route, so the
-- streets aren't empty to begin with; otherwise at the start of a street, preferring one no player
-- is near.
local function comeIn(v: Vehicle, t: number, anywhere: boolean): boolean
	local typeName = pickType()
	local kind = Traffic.TYPES[typeName]
	local half = kind.length / 2
	for try = 1, 40 do
		local route = Drive.route(Traffic, random)
		local s = 0
		if anywhere then
			s = random:NextNumber(0, route.path.length * 0.7)
			if not openRoad(route, s, half) then
				continue
			end
		end
		local x, z = Drive.at(route.path, s)
		if vehicleNear(v, x, z, Traffic.ENTRY_CLEAR) then
			continue
		end
		if not anywhere and try <= 30 and playerNear(x, z, Traffic.ENTRY_UNSEEN) then
			continue
		end
		serials += 1
		v.serial = serials
		v.typeName = typeName
		v.kind = kind
		v.route = route
		v.nextBox = 1
		v.stopDone = {}
		v.granted = {}
		v.stoppedAt = nil
		v.blocker = nil
		v.blockedSince = nil
		v.easing = {}
		v.stillSince = nil
		v.nudged = nil
		v.backAt = nil
		v.s = s
		v.v = Traffic.SPEED
		local cx, cz, yaw = Drive.pose(route.path, s, kind.frontAxle, kind.rearAxle)
		v.x, v.z, v.hx, v.hz = cx, cz, -math.sin(yaw), -math.cos(yaw)
		local colors = kind.colors
		local signals = {}
		for _, turn in route.turns do
			table.insert(signals, { turn.s0, turn.s1, turn.dir })
		end
		LongText.set(
			v.state,
			"Route",
			HttpService:JSONEncode({
				serial = v.serial,
				type = typeName,
				color = colors[random:NextInteger(1, #colors)],
				pts = route.pts,
				turns = signals,
			})
		)
		setMotion(v, t, 0, Traffic.SPEED)
		return true
	end
	return false
end

----------------------------------------------------------------------------------------------------
-- Junctions
----------------------------------------------------------------------------------------------------
local function fit(a: Drive.Box, b: Drive.Box): boolean
	local key = a.move .. "|" .. b.move
	local known = fits[key]
	if known == nil then
		known = a.move ~= b.move and Drive.apart(a.points, b.points) > APART
		fits[key] = known
		fits[b.move .. "|" .. a.move] = known
	end
	return known
end

-- Whether anything in vehicle v's way would touch its front at path point (x, z): the vehicle
-- `o` (its body as a rounded line from bumper to bumper).
local function touches(v: Vehicle, o: Vehicle, x: number, z: number): boolean
	local reach = o.kind.length / 2 - o.kind.width / 2
	local ax, az = o.x - o.hx * reach, o.z - o.hz * reach
	local bx, bz = o.x + o.hx * reach, o.z + o.hz * reach
	local ex, ez = bx - ax, bz - az
	local len2 = ex * ex + ez * ez
	local f = if len2 > 0 then math.clamp(((x - ax) * ex + (z - az) * ez) / len2, 0, 1) else 0
	local dx, dz = x - (ax + ex * f), z - (az + ez * f)
	local within = v.kind.width / 2 + o.kind.width / 2 - 0.8
	return dx * dx + dz * dz < within * within
end

local function crosswalkBusy(id: string): boolean
	return #PedestrianService.crossing(id) > 0
end

local function mayGo(v: Vehicle, index: number, since: number): boolean
	local route = v.route :: Drive.Route
	local box = route.boxes[index]
	for o, at in waiting[box.id] do
		if o ~= v and o.route and at < since then
			local theirs = o.route.boxes[o.nextBox]
			if theirs and theirs.id == box.id and not fit(box, theirs) then
				return false
			end
		end
	end
	for o, i in holders[box.id] do
		if o ~= v and o.route then
			local theirs = o.route.boxes[i]
			if theirs and not fit(box, theirs) then
				return false
			end
		end
	end
	-- its way out: no stopped or slow vehicle just past the junction
	local fo = v.kind.length / 2
	local s = box.sExit
	while s <= box.sExit + v.kind.length + 4 do
		local x, z = Drive.at(route.path, s + fo)
		for _, o in vehicles do
			if o ~= v and o.route and o.v < 3 and touches(v, o, x, z) then
				return false
			end
		end
		s += 1.5
	end
	-- the crosswalks just past it
	for _, c in route.crossings do
		if c.sEnter >= box.sEnter and c.sEnter <= box.sExit + 4 and crosswalkBusy(c.id) then
			return false
		end
	end
	return true
end

----------------------------------------------------------------------------------------------------
-- Deciding
----------------------------------------------------------------------------------------------------
local function people(): { Person }
	local out: { Person } = {}
	for _, p in Players:GetPlayers() do
		local char = p.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")
		if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
			table.insert(
				out,
				{ key = `player{p.UserId}`, x = root.Position.X, z = root.Position.Z, player = true }
			)
		end
	end
	for _, id in PedestrianService.ids() do
		local s = PedestrianService.where(id)
		if s then
			table.insert(out, { key = id, x = s.x, z = s.z, player = false })
		end
	end
	for id in Residents.list do
		local s = ResidentService.where(id)
		if s then
			table.insert(out, { key = id, x = s.x, z = s.z, player = false })
		end
	end
	return out
end

-- The stops and slow-downs ahead of vehicle v, as where its middle must be down to what speed.
local function stopsAhead(v: Vehicle, t: number, everyone: { Person }, cap: { number }): { Stop }
	local route = v.route :: Drive.Route
	local kind = v.kind
	local fo, half = kind.length / 2, kind.length / 2
	local s, speed = v.s, v.v
	local out: { Stop } = {}

	-- slower stretches: through junctions and turns
	for _, zone in route.zones do
		if s + fo >= zone.s0 and s - half <= zone.s1 then
			cap[1] = math.min(cap[1], zone.speed)
		elseif zone.s0 > s + fo then
			table.insert(out, { p = zone.s0 - fo, vt = zone.speed, kind = "zone", optional = true })
		end
	end

	-- the next junction
	while route.boxes[v.nextBox] and s - half > route.boxes[v.nextBox].sExit do
		holders[route.boxes[v.nextBox].id][v] = nil
		v.nextBox += 1
		v.stoppedAt = nil
	end
	local index = v.nextBox
	local box = route.boxes[index]
	if box and not v.granted[index] then
		local line = box.sEnter - box.stopBack - fo -- where its middle stops
		local waits = waiting[box.id]
		if s + fo > box.sEnter then
			-- already into it (came in partway, or eased past someone): carry on through
			v.granted[index] = true
			holders[box.id][v] = index
			waits[v] = nil
		else
			if box.allStop and not v.stopDone[index] then
				if speed < 0.2 and s >= line - 1.5 then
					v.stoppedAt = v.stoppedAt or t
					if t - v.stoppedAt >= Traffic.STOP_SECONDS then
						v.stopDone[index] = true
					end
				end
			end
			local asks = if box.allStop then v.stopDone[index] == true else line - s < YIELD_LOOK
			if asks and not waits[v] then
				waits[v] = t
			end
			if waits[v] and mayGo(v, index, waits[v]) then
				v.granted[index] = true
				holders[box.id][v] = index
				waits[v] = nil
			else
				table.insert(out, { p = math.max(line, s - 0.5), vt = 0, kind = "line", optional = false })
			end
		end
	end

	-- crosswalks with someone on them
	for _, c in route.crossings do
		if s + fo < c.sEnter - 0.2 and c.sEnter - s < 90 and crosswalkBusy(c.id) then
			table.insert(out, { p = c.sEnter - c.stopGap - fo, vt = 0, kind = "cross", optional = true })
		end
	end

	-- whatever is in its way on the road ahead
	local look = speed * speed / (2 * Traffic.BRAKING) + 25
	local near: { Vehicle } = {}
	for _, o in vehicles do
		if o ~= v and o.route then
			local dx, dz = o.x - v.x, o.z - v.z
			local reach = look + fo + o.kind.length / 2 + 10
			-- ahead of it, and not one that is already waiting on this one
			if
				dx * dx + dz * dz < reach * reach
				and dx * v.hx + dz * v.hz > 0
				and not (o.blocker == v.name and v.slot < o.slot)
			then
				table.insert(near, o)
			end
		end
	end
	local nearPeople: { Person } = {}
	for _, p in everyone do
		local dx, dz = p.x - v.x, p.z - v.z
		local reach = look + fo + 4
		if dx * dx + dz * dz < reach * reach and (v.easing[p.key] or 0) < t then
			table.insert(nearPeople, p)
		elseif (v.easing[p.key] or 0) >= t then
			cap[1] = math.min(cap[1], Traffic.CREEP_SPEED)
		end
	end
	if #near > 0 or #nearPeople > 0 then
		local personWithin = kind.width / 2 + 1.2
		-- what, if anything, is touched by its front k studs on
		local function blocked(k: number): (Vehicle?, Person?)
			local x, z = Drive.at(route.path, s + fo + k)
			for _, o in near do
				if touches(v, o, x, z) then
					return o, nil
				end
			end
			for _, p in nearPeople do
				local dx, dz = p.x - x, p.z - z
				if dx * dx + dz * dz < personWithin * personWithin then
					return nil, p
				end
			end
			return nil, nil
		end
		local k = 0
		while k <= look do
			local o, p = blocked(k)
			if o or p then
				-- exactly where it starts to touch, so the stop doesn't shift as it closes in
				local lo, hi = math.max(0, k - 1), k
				if k > 0 then
					for _ = 1, 6 do
						local mid = (lo + hi) / 2
						local mo, mp = blocked(mid)
						if mo or mp then
							hi = mid
						else
							lo = mid
						end
					end
				end
				if o then
					local dx, dz = Drive.direction(route.path, s + fo + hi)
					table.insert(out, {
						p = s + hi - Traffic.GAP,
						vt = math.max(0, o.v * (o.hx * dx + o.hz * dz)),
						kind = "vehicle",
						key = o.name,
						optional = false,
						follow = true,
					})
				elseif p then
					table.insert(out, {
						p = s + hi - 2.5,
						vt = 0,
						kind = if p.player then "player" else "person",
						key = p.key,
						optional = false,
					})
				end
				break
			end
			k += 1
		end
	end
	return out
end

local function decide(v: Vehicle, t: number, everyone: { Person })
	local cap = { Traffic.SPEED }
	local stops = stopsAhead(v, t, everyone, cap)
	local speed = v.v
	local allowed = cap[1]
	local need, needed = 0, nil :: Stop?
	local binding: Stop? = nil
	local bindingSpeed = math.huge
	for _, stop in stops do
		local d = stop.p - v.s
		local r = 0
		if speed > stop.vt then
			r = if d > 0.05 then (speed * speed - stop.vt * stop.vt) / (2 * d) else Traffic.HARD_BRAKING
		end
		if stop.optional and r > Traffic.HARD_BRAKING then
			continue -- too late to stop for it smoothly: carry on
		end
		local ok = math.sqrt(stop.vt * stop.vt + 2 * Traffic.BRAKING * MUST_BRAKE * math.max(0, d))
		if stop.follow then
			ok = math.min(ok, stop.vt + Traffic.FOLLOW * math.max(0, d))
		end
		if d <= 0.05 then
			ok = math.min(ok, stop.vt)
		end
		if ok < bindingSpeed then
			binding, bindingSpeed = stop, ok
		end
		allowed = math.min(allowed, ok)
		if r > need then
			need, needed = r, stop
		end
	end

	-- someone staying in the way: after a wait, ease past them
	local blocker = binding and (binding.kind == "player" or binding.kind == "person") and binding.key or nil
	if binding and binding.kind == "vehicle" then
		blocker = binding.key
	end
	if blocker ~= v.blocker then
		v.blocker = blocker
		v.blockedSince = nil
	end
	-- the wait counts from when it came to a stop for them
	if blocker and speed < 0.3 then
		v.blockedSince = v.blockedSince or t
	end
	local since = v.blockedSince
	if binding and blocker and since and (binding.kind == "player" or binding.kind == "person") then
		local wait = if binding.kind == "player" then Traffic.PLAYER_WAIT else Traffic.PERSON_WAIT
		if t - since >= wait then
			v.easing[blocker] = t + Traffic.EASE_SECONDS
		end
	end

	-- the speed plan
	local m = v.motion
	local _, mv = Drive.motion(m, t)
	local curA = if math.abs(mv - m.vT) < 1e-3 then 0 else m.a
	if needed and need >= Traffic.BRAKING * MUST_BRAKE then
		local a = -math.min(need, Traffic.HARD_BRAKING)
		if curA >= 0 or math.abs(m.a - a) > 0.15 * -a + 0.4 or math.abs(m.vT - needed.vt) > 0.3 then
			setMotion(v, t, a, needed.vt)
		end
	elseif speed > allowed + 0.4 then
		local target = math.max(0, math.floor(allowed * 2) / 2)
		if curA >= 0 or m.vT > allowed + 0.4 or m.vT < target - 1.5 then
			setMotion(v, t, -math.clamp((speed - allowed) * 1.5, 1.5, Traffic.BRAKING), target)
		end
	elseif speed < allowed - 0.6 then
		local target = math.floor(allowed * 2) / 2
		if curA <= 0 or math.abs(m.vT - target) > 1.5 then
			setMotion(v, t, Traffic.ACCELERATION, target)
		end
	elseif (curA > 0 and m.vT > allowed + 0.4) or (curA < 0 and m.vT < allowed - 1) then
		-- about right now, but heading past it: hold this speed
		setMotion(v, t, 0, speed)
	end

	-- stuck (still far longer than any wait on purpose): first let it through the junction that
	-- holds it; if it still doesn't move, it leaves, but only out of every player's sight
	if v.v < 0.3 then
		v.stillSince = v.stillSince or t
		local still = t - v.stillSince
		local route = v.route
		local box = route and route.boxes[v.nextBox]
		if still >= Traffic.STUCK_SECONDS and not v.nudged then
			v.nudged = true
			if binding and binding.kind == "line" and box then
				v.granted[v.nextBox] = true
				holders[box.id][v] = v.nextBox
				waiting[box.id][v] = nil
				warn(
					`[TrafficService] {v.name} was held {math.floor(still)} s at the {box.id} junction; let through`
				)
			end
		elseif still >= Traffic.STUCK_SECONDS * 2 and not playerNear(v.x, v.z, Traffic.STUCK_SEEN) then
			local at = `{math.floor(v.x)}, {math.floor(v.z)}`
			warn(`[TrafficService] {v.name} was stuck {math.floor(still)} s at {at}; taken off out of sight`)
			takeOff(v, t)
		end
	else
		v.stillSince = nil
		v.nudged = nil
	end
end

local function step()
	local t = now()
	-- where everyone is
	for _, v in vehicles do
		local route = v.route
		if route then
			v.s, v.v = Drive.motion(v.motion, t)
			local cx, cz, yaw = Drive.pose(route.path, v.s, v.kind.frontAxle, v.kind.rearAxle)
			v.x, v.z, v.hx, v.hz = cx, cz, -math.sin(yaw), -math.cos(yaw)
			if v.s - v.kind.length / 2 > route.path.length then
				takeOff(v, t) -- off the end of the street
			end
		elseif v.backAt and t >= v.backAt then
			if not comeIn(v, t, false) then
				v.backAt = t + 2
			end
		end
	end
	local everyone = people()
	for _, v in vehicles do
		if v.route then
			decide(v, t, everyone)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Asked by other services
----------------------------------------------------------------------------------------------------
-- Every vehicle on the road: its name, type, where it is and how fast it's going.
function TrafficService.list(): { { name: string, type: string, x: number, z: number, speed: number } }
	local out = {}
	for _, v in vehicles do
		if v.route then
			table.insert(out, { name = v.name, type = v.typeName, x = v.x, z = v.z, speed = v.v })
		end
	end
	return out
end

function TrafficService.Start()
	local library = ReplicatedStorage:FindFirstChild("Vehicles")
	for name, t in Traffic.TYPES do
		if not (library and library:FindFirstChild(t.model)) then
			warn(`[TrafficService] no ReplicatedStorage.Vehicles.{t.model}; no {name}s`)
			Traffic.TYPES[name] = nil
		end
	end
	if next(Traffic.TYPES) == nil then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "TrafficStates"
	local t = now()
	for i = 1, DISTRICT.vehicles do
		local state = Instance.new("Configuration")
		state.Name = `Vehicle{i}`
		state.Parent = folder
		local v: Vehicle = {
			name = state.Name,
			slot = i,
			state = state,
			serial = 0,
			typeName = "",
			kind = Traffic.TYPES.Sedan or (select(2, next(Traffic.TYPES)) :: Traffic.VehicleType),
			route = nil,
			motion = { t0 = t, s0 = 0, v0 = 0, a = 0, vT = 0 },
			s = 0,
			v = 0,
			x = 0,
			z = 0,
			hx = 0,
			hz = -1,
			nextBox = 1,
			stopDone = {},
			granted = {},
			easing = {},
			backAt = t + i * 3,
		}
		table.insert(vehicles, v)
		if comeIn(v, t, true) then
			v.backAt = nil
		end
	end
	folder.Parent = ReplicatedStorage
	task.spawn(function()
		while true do
			task.wait(Traffic.TICK)
			local ok, err = pcall(step)
			if not ok then
				warn(`[TrafficService] {err}`)
			end
		end
	end)
end

return TrafficService
