-- Jobs from accepted call to finished (docs/DESIGN_BRIEF_RESPONSE.md sections 2.2 and 2.3).
--
--   * Job sites are map parts with "JobType" and "Address" attributes. A house's site for one job
--     type may be several parts (the two flower beds), grouped by the lot.
--   * A site is reserved for one player from the moment its customer calls until the job ends,
--     so two players never get the same lawn. CallService skips customers whose site is taken.
--   * Phases: "Travel" (heading to the site) -> "Working" (arrived; the mini-game runs from Day 6)
--     -> finished or not finished. The server decides when the player has arrived.
--   * Leaving the game ends the job with no penalty.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Geometry = require(ReplicatedStorage.Shared.Util.Geometry)
local Net = require(ReplicatedStorage.Shared.Net)
local EconomyService = require(script.Parent.EconomyService)
local ProgressionService = require(script.Parent.ProgressionService)
local ReputationService = require(script.Parent.ReputationService)

-- How close (across the ground) the player must be to any part of the site to have arrived.
local ARRIVE_DISTANCE = 6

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
	startedAt: number?,
}

local JobService = {}

local sites: { [string]: Site } = {}
local siteByAddress: { [string]: string } = {} -- "16 Oak Ln|Gardening" -> site id
local jobs: { [Player]: Job } = {}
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

local function send(player: Player, message: string?)
	local job = jobs[player]
	local site = job and sites[job.siteId]
	if job and site then
		Net.event("JobUpdate"):FireClient(player, {
			callId = job.callId,
			npcId = job.npcId,
			jobId = job.jobId,
			address = site.address,
			target = site.target,
			phase = job.phase,
		}, message)
	else
		Net.event("JobUpdate"):FireClient(player, nil, message)
	end
end

local function finish(player: Player, finished: boolean, message: string?)
	local job = jobs[player]
	if not job then
		return
	end
	jobs[player] = nil
	JobService.release(player, job.siteId)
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
	}
	send(player)
end

function JobService.getJob(player: Player): Job?
	return jobs[player]
end

-- Job done: pay, XP and +1 star, then the next call comes. (Day 6: only after the mini-game.)
function JobService.complete(player: Player)
	local job = jobs[player]
	if not job then
		return
	end
	local def = Jobs[job.jobId]
	local npc = NPCs[job.npcId]
	EconomyService.addCash(player, def.pay, `Job: {def.displayName}`)
	ProgressionService.addXp(player, def.xp)
	ReputationService.recordJobFinished(player)
	finish(
		player,
		true,
		if npc then `+1 ★  ·  {npc.displayName}'s {string.lower(def.displayName)} is done` else nil
	)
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
		end
		for _, site in sites do
			if site.reservedBy == player then
				site.reservedBy = nil
			end
		end
	end)

	-- Watch players heading to a job; the job starts when they reach the site.
	task.spawn(function()
		while true do
			task.wait(0.2)
			for player, job in jobs do
				local site = sites[job.siteId]
				if job.phase == "Travel" and site and hasArrived(player, site) then
					job.phase = "Working"
					job.startedAt = os.clock()
					send(player)
				end
			end
		end
	end)
end

return JobService
