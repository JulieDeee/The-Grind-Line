-- The customers' bodies (Milestone 4A): what each resident (Config/Residents) is doing. One plan
-- per resident at a time (Util/Routine: walks and holds from a start time), written as a JSON
-- attribute on ReplicatedStorage.ResidentStates.<customer id> only when it changes. Every player's
-- screen draws the resident from that (ResidentController), so the same resident is in the same
-- place for everyone in the server, and nothing is sent or moved on the server between changes.
--
-- Their routine: a weighted pick of their activities, never the same one twice running, each held
-- for a random time, with a short settle before setting off and sometimes a pause partway along a
-- longer walk. While a player has an accepted job at their property, they walk (from wherever
-- they are) to their safe spot for that job and wait there; when it ends they carry on.
--
-- Ready for later work (greetings, conversations, recognition, referrals): `where` gives a
-- resident's position at any moment, worked out from the plan.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Residents = require(ReplicatedStorage.Shared.Config.Residents)
local Routine = require(ReplicatedStorage.Shared.Util.Routine)
local JobService = require(script.Parent.JobService)

local ResidentService = {}

type Live = {
	def: Residents.Resident,
	state: Configuration,
	plan: Routine.Plan,
	last: string?, -- the last activity id
	safeFor: string?, -- the job id they're keeping clear of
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
	l.state:SetAttribute("Plan", HttpService:JSONEncode(plan))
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

nextPlan = function(l: Live)
	if l.safeFor then
		local safe = l.def.safe[l.safeFor] or l.def.safe.default
		publish(l, planFor(l, safe, { 0.3, 0.6 }))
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
			if jobId or wasSafe then
				nextPlan(l)
			end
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
			checkJobs()
		end
	end)
end

return ResidentService
