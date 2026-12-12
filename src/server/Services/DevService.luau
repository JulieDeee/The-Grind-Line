-- Studio-only test buttons (see client DevPanelController). Does nothing in a live server: the
-- handler is only connected when RunService:IsStudio(), so ordinary players can't reach it.
-- Lets us test each job, level and star gates, quality and tips, quitting, disconnects, which
-- customers can call and property reservations.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Fitness = require(ReplicatedStorage.Shared.Config.Fitness)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local CallService = require(script.Parent.CallService)
local ContactService = require(script.Parent.ContactService)
local EconomyService = require(script.Parent.EconomyService)
local EventService = require(script.Parent.EventService)
local InventoryService = require(script.Parent.InventoryService)
local JobService = require(script.Parent.JobService)
local MovementService = require(script.Parent.MovementService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local ReputationService = require(script.Parent.ReputationService)

local DevService = {}

local function report(player: Player, text: string)
	Net.event("DevReport"):FireClient(player, text)
	print(`[Dev] {player.Name}: {text}`)
end

-- Total XP at the start of a level.
local function xpForLevel(level: number): number
	local total = 0
	for n = 1, math.clamp(level, 1, Levels.MAX_LEVEL) - 1 do
		total += Levels.XP_TO_NEXT[n]
	end
	return total
end

local ACTIONS: { [string]: (player: Player, arg: unknown) -> () } = {
	RingNow = function(player)
		CallService.ringSoon(player)
	end,
	-- Ring now with one job type (any customer who wants it; level and stars not checked).
	-- A table { jobId, npcId } rings that customer only (timing a job at the same site).
	RingJob = function(player, arg)
		local jobId, npcId = arg, nil
		if type(arg) == "table" then
			jobId, npcId = (arg :: any)[1], (arg :: any)[2]
		end
		if type(npcId) ~= "string" then
			npcId = nil
		end
		if type(jobId) ~= "string" or not Jobs[jobId] then
			return
		end
		if not CallService.ringJob(player, jobId, npcId) then
			report(player, `Can't ring {jobId}: a call or job is on, or no free property offers it`)
		end
	end,
	-- Finishes the accepted job at a set quality (0.85, 0.95 or 1), or at the real quality (no arg).
	FinishJob = function(player, quality)
		if not JobService.getJob(player) then
			report(player, "No job to finish")
			return
		end
		local q = if type(quality) == "number" then math.clamp(quality, 0, 1) else nil
		JobService.complete(player, q)
	end,
	-- The same as the player confirming Quit (−1 star once).
	Quit = function(player)
		JobService.abandon(player)
	end,
	-- The game cancels the job: no penalty.
	Cancel = function(player)
		JobService.cancel(player, "Job cancelled (dev)  ·  no penalty")
	end,
	-- What a disconnect does to the job, without leaving: no penalty, property freed.
	Disconnect = function(player)
		local stars = ReputationService.getStars(player)
		JobService.dropFor(player)
		report(
			player,
			`Disconnect cleanup ran. Stars before {stars}, after {ReputationService.getStars(player)}`
		)
	end,
	SetLevel = function(player, level)
		if type(level) ~= "number" then
			return
		end
		PlayerDataService.update(player, function(data)
			data.TotalXP = xpForLevel(math.floor(level))
		end)
	end,
	-- Sets cash directly (no Bank entry), for testing purchases.
	SetCash = function(player, cash)
		if type(cash) ~= "number" then
			return
		end
		PlayerDataService.update(player, function(data)
			data.Cash = math.max(0, math.floor(cash))
		end)
	end,
	-- Own an item without paying (a Config/Items id), or own none again.
	GiveItem = function(player, itemId)
		if not InventoryService.devGive(player, itemId) then
			report(player, `Can't give {tostring(itemId)}`)
		end
	end,
	ClearItems = function(player)
		InventoryService.devClear(player)
	end,
	SetStars = function(player, stars)
		if type(stars) ~= "number" then
			return
		end
		PlayerDataService.update(player, function(data)
			data.Stars = math.max(0, math.floor(stars))
		end)
	end,
	-- Which calls the player could get right now, and who holds which property.
	Offers = function(player)
		local lines = {}
		local level, stars = ProgressionService.getLevel(player), ReputationService.getStars(player)
		table.insert(lines, `Level {level}, {stars} ★. Calls possible now:`)
		local offers = CallService.offersFor(player)
		table.sort(offers, function(a, b)
			return if a.jobId == b.jobId then a.npcId < b.npcId else a.jobId < b.jobId
		end)
		for _, offer in offers do
			local npc = NPCs[offer.npcId]
			table.insert(lines, `  {Jobs[offer.jobId].displayName} · {npc.displayName} ({npc.address})`)
		end
		if #offers == 0 then
			table.insert(lines, "  none")
		end
		table.insert(lines, "Reserved properties:")
		local any = false
		for property, holder in JobService.reservations() do
			any = true
			table.insert(lines, `  {property} · {holder.Name}`)
		end
		if not any then
			table.insert(lines, "  none")
		end
		report(player, table.concat(lines, "\n"))
	end,
	-- Community events (Milestone 5A): start an event's gathering now on this server, or skip the
	-- rest of the gathering ("skip"), instead of waiting for the schedule.
	-- Modes: "now" (the gathering starts now), "run" (skip the rest of the gathering) and "soon"
	-- (a run in 5 minutes and 5 seconds, so its reminder comes in 5 seconds).
	StartEvent = function(player, arg)
		local eventId, mode = arg, "now"
		if type(arg) == "table" then
			eventId, mode = (arg :: any)[1], (arg :: any)[2]
		end
		if mode ~= "now" and mode ~= "run" and mode ~= "soon" then
			mode = "now"
		end
		if type(eventId) ~= "string" or not EventService.devStart(eventId, mode :: any) then
			report(player, `Can't start event {tostring(eventId)}`)
		end
	end,
	-- Fitness (Milestone 5A.3): sets Fitness XP directly (0 to 100,000), or to the start of a Fitness
	-- level (1 to 10). Walking speed follows at once (MovementService). The report says the result.
	SetFitnessXp = function(player, xp)
		if type(xp) ~= "number" or xp ~= xp or xp < 0 or xp > 100000 then
			return
		end
		PlayerDataService.update(player, function(data)
			data.Fitness = data.Fitness or { XP = 0 }
			data.Fitness.XP = math.floor(xp)
		end)
		local info = Fitness.fromXp(math.floor(xp))
		report(
			player,
			`Fitness {info.level} · {math.floor(xp)} Fitness XP · speed {MovementService.speedOf(player)}`
		)
	end,
	SetFitnessLevel = function(player, level)
		if type(level) ~= "number" or level ~= level then
			return
		end
		local xp = Fitness.xpForLevel(level)
		PlayerDataService.update(player, function(data)
			data.Fitness = data.Fitness or { XP = 0 }
			data.Fitness.XP = xp
		end)
		report(
			player,
			`Fitness {Fitness.fromXp(xp).level} · {xp} Fitness XP · speed {MovementService.speedOf(player)}`
		)
	end,
	-- Adds player XP (whole number, 1 to 1000), for testing level-ups from events.
	AddXp = function(player, amount)
		if type(amount) ~= "number" or amount < 1 or amount > 1000 then
			return
		end
		ProgressionService.addXp(player, math.floor(amount))
	end,
	Reset = function(player)
		JobService.cancel(player)
		PlayerDataService.update(player, function(data)
			data.Cash = 0
			data.TotalXP = 0
			data.Stars = 0
			for key, value in data.Stats do
				if type(value) == "number" then
					data.Stats[key] = 0
				end
			end
			data.Stats.ByJob = {}
			data.SkillXP = {}
			data.SkillStats = {}
			data.Contacts = {}
			table.clear(data.Bank.Transactions)
			data.Events = {}
			data.Fitness = { XP = 0 }
		end)
		InventoryService.devClear(player)
		EconomyService.sendHistory(player)
		ContactService.send(player)
	end,
}

function DevService.Start()
	if not RunService:IsStudio() then
		return
	end

	local limiter = RateLimiter.new(6, 2)
	Net.event("DevAction").OnServerEvent:Connect(function(player: Player, action: unknown, arg: unknown)
		if type(action) ~= "string" or not limiter:allow(player) or not RunService:IsStudio() then
			return
		end
		local handler = ACTIONS[action]
		if handler then
			handler(player, arg)
		end
	end)
end

return DevService
