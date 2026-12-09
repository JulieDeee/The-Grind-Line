-- Jobs from accepted call to finished (docs/DESIGN_BRIEF_RESPONSE.md sections 2.2 and 2.3).
--
--   * Job sites are map parts with "JobType" and "Address" attributes. A house's site for one job
--     type may be several parts (the two flower beds), grouped by the lot.
--   * A site is reserved for one player from the moment its customer calls until the job ends,
--     so two players never get the same lawn. CallService skips customers whose site is taken.
--   * Phases: "Travel" (heading to the site) -> "Working" (arrived: clear the spots, see Config/Jobs)
--     -> finished or not finished. The server decides when the player has arrived.
--   * A job's work is one or more steps (gardening: weeds, leaves, plant, water). All the spots of
--     every step are laid out when the work starts; only the current step's spots can be cleared.
--     When a step has enough, its leftovers are tidied away, the player gets the next step's tool,
--     and the next step starts.
--   * The client only says which spots it cleared (JobAction); the server checks each one and
--     decides when the job is done. Pay and XP come from Config/Jobs, never from the client.
--   * Every player sees every job's work (WorkUpdate, WorkCleared): the tall grass going down as
--     someone mows, weeds being pulled.
--   * Leaving the game ends the job with no penalty.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Reputation = require(ReplicatedStorage.Shared.Config.Reputation)
local Geometry = require(ReplicatedStorage.Shared.Util.Geometry)
local Grid = require(ReplicatedStorage.Shared.Util.Grid)
local Steps = require(ReplicatedStorage.Shared.Util.Steps)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerDataService = require(script.Parent.PlayerDataService)
local EconomyService = require(script.Parent.EconomyService)
local EquipmentService = require(script.Parent.EquipmentService)
local ProgressionService = require(script.Parent.ProgressionService)
local PropService = require(script.Parent.PropService)
local ReputationService = require(script.Parent.ReputationService)

-- How close (across the ground) the player must be to any part of the site to have arrived.
local ARRIVE_DISTANCE = 6
-- Extra room on the "is the player near that spot" check, for lag between client and server.
local REACH_SLACK = 6
-- Most spots one JobAction message may clear (the client sends a few times a second).
local MAX_PER_MESSAGE = 40

local random = Random.new()

type Site = {
	id: string,
	jobType: string,
	address: string,
	parts: { BasePart },
	target: Vector3, -- where the marker goes: the middle of the site, on top of it
	reservedBy: Player?,
}

export type Phase = "Travel" | "Working"

type Job = {
	callId: string,
	npcId: string,
	jobId: string,
	siteId: string,
	phase: Phase,
	acceptedAt: number,
	-- Set when the player arrives (Working):
	startedAt: number?,
	spots: { Vector3 }, -- where the work is (grass cells, weeds, mud), on top of the site
	normals: { Vector3 }, -- which way each spot's surface faces (up, or out from the car)
	extras: { Instance }, -- things set out for the job (the soap bucket), removed when it ends
	steps: { Steps.Range }, -- which spots belong to each step, and how many each step needs
	counts: { number }, -- spots cleared in each step
	step: number, -- the step being worked on (one past the last when all are done)
	stepStartedAt: number,
	cleared: { [number]: true },
}

local JobService = {}

local sites: { [string]: Site } = {}
local siteByAddress: { [string]: string } = {} -- "16 Oak Ln|Gardening" -> site id
local jobs: { [Player]: Job } = {}
-- Finished gardens whose flowers are still planted, by site id: the work as it was when finished
-- (every spot cleared), so a player who joins later sees the flowers too.
local gardens: { [string]: { [string]: any } } = {}
local endedCallbacks: { (player: Player, finished: boolean) -> () } = {}

local function scanSites()
	local map = Workspace:WaitForChild("Map", 30)
	if not map then
		warn("[JobService] No Workspace.Map; there are no job sites")
		return
	end
	for _, part in map:GetDescendants() do
		local jobType = part:GetAttribute("JobType")
		local address = part:GetAttribute("Address")
		if part:IsA("BasePart") and type(jobType) == "string" and type(address) == "string" then
			local lotId = part.Parent and part.Parent:GetAttribute("LotId") or address
			local id = `{lotId}:{jobType}`
			local site = sites[id]
			if not site then
				site = { id = id, jobType = jobType, address = address, parts = {}, target = Vector3.zero }
				sites[id] = site
				siteByAddress[`{address}|{jobType}`] = id
			end
			table.insert(site.parts, part)
		end
	end
	-- The pin goes on the site's first part (SitePart 1), not between parts: two garden beds
	-- can be far apart, and a pin between them would be too far from either to count as there.
	for _, site in sites do
		table.sort(site.parts, function(a, b)
			return (a:GetAttribute("SitePart") or 1) < (b:GetAttribute("SitePart") or 1)
		end)
		local first = site.parts[1]
		site.target = first.Position + Vector3.new(0, first.Size.Y / 2, 0)
	end
	-- Every customer's jobs must have a site at their address.
	for id, npc in NPCs do
		for _, jobId in npc.jobs do
			if not siteByAddress[`{npc.address}|{jobId}`] then
				warn(`[JobService] {id} offers {jobId} but {npc.address} has no {jobId} site`)
			end
		end
	end
end

local function hasArrived(player: Player, site: Site): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return false
	end
	local pos = root.Position
	for _, p in site.parts do
		local half = p.Size / 2
		local c = p.Position
		local d =
			Geometry.distanceToRect(pos.X, pos.Z, c.X - half.X, c.Z - half.Z, c.X + half.X, c.Z + half.Z)
		if d <= ARRIVE_DISTANCE then
			return true
		end
	end
	return false
end

-- Lays a grid over each site part and picks which cells get a spot (all of them for a lawn).
-- Cells with something solid on them get no spot: the front walk and porch step across a lawn,
-- the mailbox post in its corner. (Players standing there don't count.)
local function layoutSpots(site: Site, work: Jobs.Step): { Vector3 }
	local ignore: { Instance } = table.clone(site.parts)
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(ignore, player.Character)
		end
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local function blocked(at: CFrame, size: Vector3): boolean
		for _, hit in Workspace:GetPartBoundsInBox(at, size, params) do
			if hit.CanCollide and hit.Transparency < 1 then
				return true
			end
		end
		return false
	end

	local cells = {}
	for _, part in site.parts do
		local cols, rows = Grid.layout(part.Size.X, part.Size.Z, work.cellSize)
		-- Looks just above the part's top, over most of the cell.
		local probe = Vector3.new(part.Size.X / cols * 0.7, 0.8, part.Size.Z / rows * 0.7)
		for row = 1, rows do
			for col = 1, cols do
				local x, z = Grid.cellOffset(col, row, cols, rows, part.Size.X, part.Size.Z)
				local top = part.CFrame * CFrame.new(x, part.Size.Y / 2, z)
				if not blocked(top * CFrame.new(0, 0.45, 0), probe) then
					table.insert(cells, top.Position)
				end
			end
		end
	end
	local spots = {}
	for _, index in Grid.pick(#cells, work.coverage, random) do
		table.insert(spots, cells[index])
	end
	return spots
end

-- The car parked at a car-wash site (PropService puts it in the lot when the server starts).
local function carAt(site: Site): Model?
	local lot = site.parts[1] and site.parts[1].Parent
	local car = lot and lot:FindFirstChild("Car")
	return if car and car:IsA("Model") then car else nil
end

-- Spots on the car's sides and top. Rays from outside the car find its real surface, so the mud
-- sits on the paint; each spot also gets the way the surface faces there.
local function layoutCarSpots(site: Site, work: Jobs.Step): ({ Vector3 }, { Vector3 })
	PropService.waitUntilReady()
	local car = carAt(site)
	if not car then
		warn(`[JobService] no car at {site.address}`)
		return {}, {}
	end
	local cf, size = car:GetBoundingBox()
	local body = {}
	for _, p in car:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "Lights" then
			table.insert(body, p)
		end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = body
	local cells, normals = {}, {}
	local gap = work.cellSize
	local function cast(from: Vector3, direction: Vector3)
		local hit = Workspace:Raycast(from, direction, params)
		if not hit or hit.Normal.Y < -0.3 then
			return
		end
		for _, other in cells do
			if (other - hit.Position).Magnitude < gap * 0.6 then
				return -- the top and side rays can land close together on a curved edge
			end
		end
		table.insert(cells, hit.Position)
		table.insert(normals, hit.Normal)
	end
	local hx, hy, hz = size.X / 2, size.Y / 2, size.Z / 2
	-- Both sides, from above the wheels' middle up to the windows.
	for z = -hz + gap * 0.75, hz - gap * 0.5, gap do
		for y = -hy + 1, hy - 0.6, gap * 0.8 do
			for _, side in { -1, 1 } do
				cast(
					cf * Vector3.new(side * (hx + 2), y, z),
					cf:VectorToWorldSpace(Vector3.new(-side * (hx + 2), 0, 0))
				)
			end
		end
	end
	-- The top: hood, roof and trunk.
	for z = -hz + gap * 0.75, hz - gap * 0.5, gap do
		for x = -hx + 0.8, hx - 0.8, gap do
			cast(cf * Vector3.new(x, hy + 2, z), cf:VectorToWorldSpace(Vector3.new(0, -(size.Y + 2), 0)))
		end
	end
	local spots, faces = {}, {}
	for _, index in Grid.pick(#cells, work.coverage, random) do
		table.insert(spots, cells[index])
		table.insert(faces, normals[index])
	end
	return spots, faces
end

-- A soap bucket set down on the driveway beside the car (gone when the job ends).
local function setOutBucket(job: Job, site: Site)
	local car = carAt(site)
	if not car then
		return
	end
	local cf, size = car:GetBoundingBox()
	local scale = 0.9
	local ground = cf.Position.Y - size.Y / 2
	local at = cf * CFrame.new(size.X / 2 + 1.5, 0, -size.Z * 0.2)
	local bucket = PropService.build(
		"Bucket",
		CFrame.new(at.X, ground + 1.431 * scale / 2, at.Z)
			* CFrame.Angles(0, math.rad(random:NextNumber(0, 360)), 0),
		scale,
		car.Parent
	)
	if bucket then
		table.insert(job.extras, bucket)
	end
end

-- The player got to the site: lay out every step's spots and start the clock.
local function startWork(job: Job, site: Site)
	local def = Jobs[job.jobId]
	job.phase = "Working"
	job.startedAt = os.clock()
	job.stepStartedAt = os.clock()
	job.spots, job.normals, job.steps, job.counts = {}, {}, {}, {}
	for s, step in def.steps do
		local same = step.sameSpotsAs and job.steps[step.sameSpotsAs]
		local positions: { Vector3 }, faces: { Vector3 }
		if same then
			positions = table.move(job.spots, same.first, same.last, 1, {})
			faces = table.move(job.normals, same.first, same.last, 1, {})
		elseif step.surface == "Car" then
			positions, faces = layoutCarSpots(site, step)
		else
			positions = layoutSpots(site, step)
			faces = table.create(#positions, Vector3.yAxis)
		end
		local first = #job.spots + 1
		table.move(positions, 1, #positions, first, job.spots)
		table.move(faces, 1, #faces, first, job.normals)
		job.steps[s] = {
			first = first,
			last = #job.spots,
			needed = Grid.needed(#positions, step.threshold or def.completionThreshold),
		}
		job.counts[s] = 0
	end
	job.step = Steps.current(job.steps, job.counts)
	if def.steps[1] and def.steps[1].surface == "Car" then
		setOutBucket(job, site)
	end
end

local function removeExtras(job: Job)
	for _, extra in job.extras do
		extra:Destroy()
	end
	table.clear(job.extras)
end

-- The current step's progress: step, spots cleared, spots needed. After the last step: the last
-- step, full.
local function progress(job: Job): (number, number, number)
	local last = #job.steps
	if last == 0 then
		return 1, 0, 0
	end
	local s = math.min(job.step, last)
	local needed = job.steps[s].needed
	return s, if job.step > last then needed else job.counts[s], needed
end

local function send(player: Player, message: string?)
	local job = jobs[player]
	local site = job and sites[job.siteId]
	if job and site then
		local step, cleared, needed = progress(job)
		Net.event("JobUpdate"):FireClient(player, {
			callId = job.callId,
			npcId = job.npcId,
			jobId = job.jobId,
			address = site.address,
			target = site.target,
			phase = job.phase,
			step = step,
			clearedCount = cleared,
			needed = needed,
		}, message)
	else
		Net.event("JobUpdate"):FireClient(player, nil, message)
	end
end

-- What everyone's screen needs to show a job's work (the spots and which are cleared).
local function workInfo(job: Job)
	local cleared = {}
	for index in job.cleared do
		table.insert(cleared, index)
	end
	return {
		callId = job.callId,
		siteId = job.siteId,
		jobId = job.jobId,
		spots = job.spots,
		normals = job.normals,
		steps = job.steps,
		cleared = cleared,
	}
end

local function finish(player: Player, finished: boolean, message: string?)
	local job = jobs[player]
	if not job then
		return
	end
	jobs[player] = nil
	JobService.release(player, job.siteId)
	EquipmentService.take(player)
	removeExtras(job)
	if job.phase == "Working" and finished and job.jobId == "Gardening" then
		-- The flowers stay planted (everyone sees them) until the next gardening job there starts.
		local garden = workInfo(job)
		garden.cleared = {}
		for index in job.spots do
			table.insert(garden.cleared, index)
		end
		gardens[job.siteId] = garden
	end
	if job.phase == "Working" then
		Net.event("WorkUpdate"):FireAllClients(player.UserId, nil, finished)
	end
	send(player, message)
	for _, callback in endedCallbacks do
		task.spawn(callback, player, finished)
	end
end

-- The site where this customer wants this job done, if the map has one.
function JobService.siteFor(npcId: string, jobId: string): string?
	local npc = NPCs[npcId]
	return npc and siteByAddress[`{npc.address}|{jobId}`]
end

-- True if nobody else has the site reserved.
function JobService.isFree(siteId: string, player: Player?): boolean
	local site = sites[siteId]
	return site ~= nil and (site.reservedBy == nil or site.reservedBy == player)
end

function JobService.reserve(player: Player, siteId: string): boolean
	if not JobService.isFree(siteId, player) then
		return false
	end
	sites[siteId].reservedBy = player
	return true
end

function JobService.release(player: Player, siteId: string?)
	local site = siteId and sites[siteId]
	if site and site.reservedBy == player then
		site.reservedBy = nil
	end
end

-- The player accepted a call: the job starts with the walk there. The site must already be
-- reserved for them (CallService reserves it when the call rings).
function JobService.begin(player: Player, call: Calls.CallInfo)
	local siteId = call.siteId
	if not siteId or not JobService.reserve(player, siteId) or jobs[player] then
		return
	end
	jobs[player] = {
		callId = call.id,
		npcId = call.npcId,
		jobId = call.jobId,
		siteId = siteId,
		phase = "Travel",
		acceptedAt = os.clock(),
		spots = {},
		normals = {},
		extras = {},
		steps = {},
		counts = {},
		step = 1,
		stepStartedAt = 0,
		cleared = {},
	}
	send(player)
end

function JobService.getJob(player: Player): Job?
	return jobs[player]
end

-- Job done: pay, XP and +1 star, then the next call comes. The player's screen shows a reward
-- card (JobReward), sent before the money so the card is up when the cash starts counting.
function JobService.complete(player: Player)
	local job = jobs[player]
	local data = PlayerDataService.get(player)
	if not job or not data then
		return
	end
	local def = Jobs[job.jobId]
	local levelBefore = Levels.fromTotalXp(data.TotalXP).level
	local levelAfter = Levels.fromTotalXp(data.TotalXP + def.xp).level
	local starsBefore = data.Stars
	Net.event("JobReward"):FireClient(player, {
		npcId = job.npcId,
		jobId = job.jobId,
		pay = def.pay,
		xp = def.xp,
		level = levelAfter,
		leveledUp = levelAfter > levelBefore,
		stars = Reputation.apply(starsBefore, Reputation.FINISHED) - starsBefore,
	})
	EconomyService.addCash(player, def.pay, `Job: {def.displayName}`)
	ProgressionService.addXp(player, def.xp)
	ReputationService.recordJobFinished(player)
	finish(player, true)
end

-- Accepted but not finished (quit or out of time): −1 star.
function JobService.abandon(player: Player)
	if not jobs[player] then
		return
	end
	ReputationService.recordJobNotFinished(player)
	finish(player, false)
end

-- Runs callback(player, finished) whenever a job ends (CallService uses it to time the next call).
function JobService.onEnded(callback: (player: Player, finished: boolean) -> ())
	table.insert(endedCallbacks, callback)
end

-- Finishes the job once every step is done and enough time has passed.
local function finishIfDone(player: Player, job: Job)
	local def = Jobs[job.jobId]
	if
		job.phase == "Working"
		and job.startedAt
		and job.step > #job.steps
		and os.clock() - job.startedAt >= def.minSeconds
	then
		JobService.complete(player)
	end
end

-- The current step has enough: tidy away its leftovers (added to `tidied`) and move on to the
-- next step, handing the player its tool. Repeats if the next step needs nothing.
local function advance(player: Player, job: Job, tidied: { number })
	local def = Jobs[job.jobId]
	while job.step <= #job.steps and job.counts[job.step] >= job.steps[job.step].needed do
		local range = job.steps[job.step]
		for index = range.first, range.last do
			if not job.cleared[index] then
				job.cleared[index] = true
				job.counts[job.step] += 1
				table.insert(tidied, index)
			end
		end
		local previous = def.steps[job.step]
		job.step = Steps.current(job.steps, job.counts)
		job.stepStartedAt = os.clock()
		local nextStep = def.steps[job.step]
		if nextStep and nextStep.tool ~= previous.tool then
			EquipmentService.give(player, nextStep.tool, nextStep.ahead)
		end
	end
end

-- The client says it cleared these spots (indices into job.spots). Each one is checked: it exists,
-- belongs to the current step, isn't already cleared, the player is near it, and the player isn't
-- clearing faster than the step allows. Refused spots are sent back so the client puts them back.
local function clearSpots(player: Player, indices: unknown)
	local job = jobs[player]
	if not job or job.phase ~= "Working" or not job.startedAt or type(indices) ~= "table" then
		return
	end
	local list = indices :: { unknown }
	if #list == 0 or #list > MAX_PER_MESSAGE then
		return
	end
	local def = Jobs[job.jobId]
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local refused = {}
	local accepted = {}
	for _, value in list do
		if type(value) ~= "number" or value ~= math.floor(value) or not job.spots[value] then
			continue
		end
		local index = value :: number
		if job.cleared[index] then
			continue
		end
		local s = job.step
		local step, range = def.steps[s], job.steps[s]
		if not step or not range or index < range.first or index > range.last then
			table.insert(refused, index) -- not this step's spot
			continue
		end
		local spot = job.spots[index]
		local reach = step.reach + step.ahead + REACH_SLACK
		local near = root ~= nil
			and Vector3.new(spot.X - root.Position.X, 0, spot.Z - root.Position.Z).Magnitude <= reach
		local elapsed = os.clock() - job.stepStartedAt
		if near and Grid.fastEnough(job.counts[s] + 1, elapsed, step.maxPerSecond) then
			job.cleared[index] = true
			job.counts[s] += 1
			table.insert(accepted, index)
			advance(player, job, accepted)
		else
			table.insert(refused, index)
		end
	end
	local step, cleared, needed = progress(job)
	Net.event("JobProgress"):FireClient(player, step, cleared, needed, refused)
	if #accepted > 0 then
		Net.event("WorkCleared"):FireAllClients(player.UserId, accepted)
	end
	finishIfDone(player, job)
end

function JobService.Init()
	scanSites()
end

function JobService.Start()
	Players.PlayerRemoving:Connect(function(player)
		-- No penalty for leaving; just free the site.
		local job = jobs[player]
		jobs[player] = nil
		if job then
			JobService.release(player, job.siteId)
			removeExtras(job)
			if job.phase == "Working" then
				Net.event("WorkUpdate"):FireAllClients(player.UserId, nil, false)
			end
		end
		for _, site in sites do
			if site.reservedBy == player then
				site.reservedBy = nil
			end
		end
	end)

	-- A player who joins sees the work already going on (user id -> work), and the finished gardens
	-- whose flowers are still planted (site id -> work).
	local askLimiter = RateLimiter.new(3, 0.5)
	Net.func("GetWork").OnServerInvoke = function(player: Player)
		local list = {}
		local kept = {}
		if askLimiter:allow(player) then
			for owner, job in jobs do
				if job.phase == "Working" then
					list[tostring(owner.UserId)] = workInfo(job)
				end
			end
			for siteId, garden in gardens do
				kept[siteId] = garden
			end
		end
		return list, kept
	end

	local limiter = RateLimiter.new(20, 10)
	Net.event("JobAction").OnServerEvent:Connect(function(player: Player, indices: unknown)
		if limiter:allow(player) then
			clearSpots(player, indices)
		end
	end)

	-- Watch players heading to a job (the work starts when they reach the site), and finish jobs
	-- that were waiting on the minimum time.
	task.spawn(function()
		while true do
			task.wait(0.2)
			for player, job in jobs do
				local site = sites[job.siteId]
				if job.phase == "Travel" and site and hasArrived(player, site) then
					startWork(job, site)
					gardens[job.siteId] = nil -- clients take the old flowers away when this work starts
					local first = Jobs[job.jobId].steps[math.min(job.step, #job.steps)]
					EquipmentService.give(player, first.tool, first.ahead)
					Net.event("WorkUpdate"):FireAllClients(player.UserId, workInfo(job))
					send(player)
				elseif job.phase == "Working" then
					finishIfDone(player, job)
				end
			end
		end
	end)
end

return JobService
