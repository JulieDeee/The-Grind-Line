-- The customers' bodies (Milestone 4A): what each resident (Config/Residents) is doing. One plan
-- per resident at a time (Util/Routine: walks and holds from a start time), written as a JSON
-- attribute on ReplicatedStorage.ResidentStates.<customer id> only when it changes. Every player's
-- screen draws the resident from that (ResidentController), so the same resident is in the same
-- place for everyone in the server, and nothing is sent or moved on the server between changes.
--
-- Their routine: a weighted pick of their activities, never the same one twice running, each held
-- for a random time, with a short settle before setting off and sometimes a pause partway along a
-- longer walk. While a player has an accepted job at their property, they walk (from wherever
-- they are) to their safe spot for that job and wait there, a few seconds at a time
-- (Residents.WAITING): watching the player work, at ease, looking about, a small step, now and then
-- over to another spot off the work. When the job ends they carry on.
--
-- Ready for later work (greetings, conversations, recognition, referrals): `where` gives a
-- resident's position at any moment, worked out from the plan.

local HttpService = game:GetService("HttpService")
local PhysicsService = game:GetService("PhysicsService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Residents = require(ReplicatedStorage.Shared.Config.Residents)
local Routine = require(ReplicatedStorage.Shared.Util.Routine)
local LongText = require(ReplicatedStorage.Shared.Util.LongText)
local JobService = require(script.Parent.JobService)

local ResidentService = {}

type Live = {
	def: Residents.Resident,
	state: Configuration,
	plan: Routine.Plan,
	last: string?, -- the last activity id
	safeFor: string?, -- the job id they're keeping clear of
	spot: string?, -- while keeping clear: the waiting spot they're at (or headed to)
	lastWait: string?, -- while keeping clear: the last kind of waiting moment (Residents.WAITING)
	token: number, -- bumped by every new plan, so an older plan's timer does nothing
	random: Random,
}

local live: { [string]: Live } = {}

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function between(r: Random, range: { number }): number
	return range[1] + r:NextNumber() * (range[2] - range[1])
end

local nextPlan: (l: Live) -> ()

local function publish(l: Live, plan: Routine.Plan)
	l.plan = plan
	l.token += 1
	local token = l.token
	LongText.set(l.state, "Plan", HttpService:JSONEncode(plan)) -- (11.4) longer than an attribute allows
	l.state:SetAttribute("Activity", plan.activity)
	local left = Routine.duration(plan) - (now() - plan.t0)
	task.delay(math.max(left, 0.1), function()
		if l.token == token then
			nextPlan(l)
		end
	end)
end

-- A plan from where they are now to an activity: a settle, the walk (maybe with a pause partway)
-- and the activity itself.
local function planFor(l: Live, activity: Residents.Activity, settle: { number }): Routine.Plan
	local def, r = l.def, l.random
	local t = now()
	local here = Routine.at(l.plan, t)
	local legs: { Routine.Leg } = {}
	local pts = Routine.route(def.nodes, def.links, here.x, here.z, activity.at)
	local walkLength = 0
	for i = 2, #pts do
		walkLength += math.sqrt((pts[i][1] - pts[i - 1][1]) ^ 2 + (pts[i][2] - pts[i - 1][2]) ^ 2)
	end
	if walkLength > 0.5 then
		if not here.moving then
			table.insert(legs, { seconds = between(r, settle), pose = here.pose })
		end
		local p = def.pause
		if walkLength >= p.minWalk and r:NextNumber() < p.chance then
			-- stop partway: at a corner if there is one, else halfway
			if #pts < 3 then
				local a, b = pts[1], pts[2]
				table.insert(pts, 2, { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2 })
			end
			local k = r:NextInteger(2, #pts - 1)
			table.insert(legs, { walk = table.move(pts, 1, k, 1, {}), speed = def.walkSpeed })
			table.insert(legs, { seconds = between(r, p.seconds), pose = p.pose })
			table.insert(legs, { walk = table.move(pts, k, #pts, 1, {}), speed = def.walkSpeed })
		else
			table.insert(legs, { walk = pts, speed = def.walkSpeed })
		end
	else
		table.insert(legs, { walk = { pts[1] }, speed = def.walkSpeed })
	end
	local at = def.nodes[activity.at]
	local face = activity.face
	table.insert(legs, {
		seconds = between(r, activity.seconds),
		pose = activity.pose,
		face = if face then Routine.yaw(at[1], at[2], face[1], face[2]) else nil,
	})
	return { t0 = t, activity = activity.id, legs = legs }
end

local function pick(l: Live): Residents.Activity
	local total = 0
	for _, a in l.def.activities do
		if a.id ~= l.last then
			total += a.weight
		end
	end
	local roll = l.random:NextNumber() * total
	local chosen = l.def.activities[1]
	for _, a in l.def.activities do
		if a.id ~= l.last then
			chosen = a
			roll -= a.weight
			if roll < 0 then
				break
			end
		end
	end
	return chosen
end

local WAIT_KINDS = { "watch", "lookAround", "rest", "step", "move" }

-- Where the player working at this resident's property is (x, z), when they're near enough to
-- watch from (x, z).
local function workerNear(l: Live, x: number, z: number): (number?, number?)
	local player = JobService.workerAt(l.def.property)
	local character = player and player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return nil, nil
	end
	local p = root.Position
	if (p.X - x) ^ 2 + (p.Z - z) ^ 2 > Residents.WATCH_RANGE ^ 2 then
		return nil, nil
	end
	return p.X, p.Z
end

-- One moment of waiting out of a player's way (Residents.WAITING), at their waiting spot (walking
-- there along their own paths first, if they aren't at it): watching the player, at ease, looking
-- about, after a small step, or over at their other spot.
local function waitPlan(l: Live, safe: Residents.Activity): Routine.Plan
	local def, r = l.def, l.random
	local t = now()
	local here = Routine.at(l.plan, t)
	-- the kind of moment: never the same kind twice running
	local options, total = {}, 0
	for _, kind in WAIT_KINDS do
		if
			kind ~= l.lastWait
			and (kind ~= "step" or safe.roam == true)
			and (kind ~= "move" or safe.also ~= nil)
		then
			table.insert(options, kind)
			total += Residents.WAITING[kind].weight
		end
	end
	local kind = options[#options]
	local roll = r:NextNumber() * total
	for _, k in options do
		roll -= Residents.WAITING[k].weight
		if roll < 0 then
			kind = k
			break
		end
	end
	l.lastWait = kind
	local moment = Residents.WAITING[kind]
	local spot = l.spot or safe.at
	if kind == "move" then
		spot = if spot == safe.at then safe.also :: string else safe.at
	end
	l.spot = spot
	local at = def.nodes[spot]
	local away = math.sqrt((here.x - at[1]) ^ 2 + (here.z - at[2]) ^ 2)
	local nearSpot = away <= Residents.STEP[2] + 0.3
	-- where they stand for it: the spot; a small step from it; or, already near it, where they are
	local standX, standZ = at[1], at[2]
	if kind == "step" then
		local a = r:NextNumber() * 2 * math.pi
		local d = between(r, Residents.STEP)
		standX, standZ = at[1] + math.cos(a) * d, at[2] + math.sin(a) * d
	elseif nearSpot then
		standX, standZ = here.x, here.z
	end
	local legs: { Routine.Leg } = {}
	if not nearSpot then
		if not here.moving then
			table.insert(legs, { seconds = between(r, { 0.3, 0.6 }), pose = here.pose })
		end
		local pts = Routine.route(def.nodes, def.links, here.x, here.z, spot)
		if kind == "step" then
			table.insert(pts, { standX, standZ })
		end
		table.insert(legs, { walk = pts, speed = def.walkSpeed })
	elseif math.abs(standX - here.x) + math.abs(standZ - here.z) > 0.2 then
		table.insert(legs, { walk = { { here.x, here.z }, { standX, standZ } }, speed = def.walkSpeed * 0.7 })
	else
		table.insert(legs, { walk = { { here.x, here.z } } })
	end
	-- which way they face: the player, when watching (or just arrived at their other spot) and
	-- the player is near; otherwise their usual way
	local fx, fz = nil, nil
	if kind == "watch" or kind == "move" then
		fx, fz = workerNear(l, standX, standZ)
	end
	local face = safe.face
	local yaw = if fx and fz
		then Routine.yaw(standX, standZ, fx, fz)
		elseif face then Routine.yaw(standX, standZ, face[1], face[2])
		else nil
	table.insert(legs, { seconds = between(r, moment.seconds), pose = moment.pose, face = yaw })
	return { t0 = t, activity = safe.id, legs = legs }
end

nextPlan = function(l: Live)
	if l.safeFor then
		local safe = l.def.safe[l.safeFor] or l.def.safe.default
		publish(l, waitPlan(l, safe))
		return
	end
	local activity = pick(l)
	l.last = activity.id
	publish(l, planFor(l, activity, { 0.8, 2.2 }))
end

-- Starts or ends keeping clear of a job at their property.
local function checkJobs()
	for _, l in live do
		local jobId = JobService.activeAt(l.def.property)
		if jobId ~= l.safeFor then
			local wasSafe = l.safeFor ~= nil
			l.safeFor = jobId
			l.spot = nil
			l.lastWait = nil
			if jobId or wasSafe then
				nextPlan(l)
			end
		end
	end
end

-- A plan that ran out a while ago without a next one (its timer lost): moved on now. Standing
-- at an activity or a waiting spot is a plan still running, so it's left alone.
local function checkOverdue()
	local t = now()
	for id, l in live do
		if t - l.plan.t0 - Routine.duration(l.plan) > Residents.OVERDUE then
			warn(`[ResidentService] {id}'s plan ran out without a next one; moving them on`)
			nextPlan(l)
		end
	end
end

-- Where a resident is right now (or at server time `t`; x, z on the ground) and what they're
-- doing; nil if there's no such resident.
function ResidentService.where(npcId: string, t: number?): Routine.State?
	local l = live[npcId]
	return l and Routine.at(l.plan, t or now())
end

-- Every resident's customer id.
function ResidentService.ids(): { string }
	local out = {}
	for id in live do
		table.insert(out, id)
	end
	table.sort(out)
	return out
end

-- The activity a resident is on ("Safe" while keeping clear of a job).
function ResidentService.activity(npcId: string): string?
	local l = live[npcId]
	return l and l.plan.activity
end

-- The collision group every drawn body (customers and pedestrians, ResidentController) goes in.
-- It touches nothing, so nobody walking about can block or push a player. (Roblox turns a
-- humanoid's torso collision back on, so switching CanCollide off isn't enough.) Only the server
-- can make the group; it reaches every screen from here.
local BODY_GROUP = "Residents"

function ResidentService.Init()
	PhysicsService:RegisterCollisionGroup(BODY_GROUP)
	for _, group in PhysicsService:GetRegisteredCollisionGroups() do
		PhysicsService:CollisionGroupSetCollidable(BODY_GROUP, group.name, false)
	end
end

function ResidentService.Start()
	local folder = Instance.new("Folder")
	folder.Name = "ResidentStates"
	local models = ReplicatedStorage:FindFirstChild("Residents")
	for id, def in Residents.list do
		if not NPCs[id] or not (models and models:FindFirstChild(def.model)) then
			warn(`[ResidentService] {id} has no customer record or no model; not placed`)
			continue
		end
		local state = Instance.new("Configuration")
		state.Name = id
		state:SetAttribute("NpcId", id)
		state:SetAttribute("Model", def.model)
		state:SetAttribute("WalkSpeed", def.walkSpeed)
		state.Parent = folder
		-- start partway into a first activity, standing at it
		local r = Random.new()
		local first = def.activities[r:NextInteger(1, #def.activities)]
		local at = def.nodes[first.at]
		local l: Live = {
			def = def,
			state = state,
			plan = { t0 = now(), activity = first.id, legs = { { walk = { { at[1], at[2] } } } } },
			last = first.id,
			token = 0,
			random = r,
		}
		live[id] = l
		local plan = planFor(l, first, { 0, 0 })
		plan.t0 -= r:NextNumber() * Routine.duration(plan) * 0.5
		publish(l, plan)
	end
	folder.Parent = ReplicatedStorage
	task.spawn(function()
		while true do
			task.wait(Residents.CHECK_SECONDS)
			-- (Milestone 11.6) one error skips this tick, never the loop for the whole server
			local ok, problem = pcall(function()
				checkJobs()
				checkOverdue()
			end)
			if not ok then
				warn(`[ResidentService] tick: {problem}`)
			end
		end
	end)
end

return ResidentService
