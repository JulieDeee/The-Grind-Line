--!strict
-- Level unlocks: what a new level opens up, said once (Util/Unlocks has the list, built from the
-- game's configs; UnlockController draws the card and the badges).
--
--   * Every second each player's level is compared with what they've been told (saved in
--     data.Unlocks). Anything open and in the game that they haven't been told about goes on a
--     card, and its phone app gets a badge until the app is opened. New jobs are only saved as
--     known: no card line (Julie, 2026-12-25) and no badge (Grind Line's is for missed calls).
--   * A level-up with nothing to list still gets a card (the level, and what comes next).
--   * Content that comes to the game later (an app's screen, a vehicle going on sale) is announced
--     the same way to players already past its level, as "New for you". New jobs alone give no card.
--   * The card waits while the player is on a job or in a community event, and is kept in the
--     save until the player has seen it, so it shows once: never again after respawning,
--     rejoining or on another server.
--   * The first check on a save credits what's already open quietly (players who were levelled
--     before this existed get no flood of old news), except a career milestone, which is always
--     announced once.
--   * (Milestone 7.5) A career milestone (Maplewood Professional at level 10) is on the same card,
--     with its own look: its rewards are given first (ProfessionalService.award), and the card
--     carries the player's work summary and what they now have. Players already at level 10 when
--     this came get it as "New in Maplewood". The card also waits while a call is ringing.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Apps = require(ReplicatedStorage.Shared.Config.Apps)
local Events = require(ReplicatedStorage.Shared.Config.Events)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Milestones = require(ReplicatedStorage.Shared.Config.Milestones)
local Rowing = require(ReplicatedStorage.Shared.Config.Rowing)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Training = require(ReplicatedStorage.Shared.Config.Training)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local Unlocks = require(ReplicatedStorage.Shared.Util.Unlocks)
local CallService = require(script.Parent.CallService)
local EventService = require(script.Parent.EventService)
local JobService = require(script.Parent.JobService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProfessionalService = require(script.Parent.ProfessionalService)

local UnlockService = {}

local CHECK_SECONDS = 1

-- (Level 15) rowing is on the card as the runs are, once it's open
local activities: { any } = table.clone(Events.LIST) :: any
if Rowing.open() then
	table.insert(activities, Rowing.NEWS)
end

local entries = Unlocks.build({
	apps = Apps.LIST,
	items = Items.LIST,
	isItemTierActive = Items.tierOpen,
	jobs = Jobs,
	npcs = NPCs,
	events = activities,
	milestones = Milestones.LIST,
	courses = if Training.OPEN then Training.COURSES else nil, -- (Level 14)
})
local byKey: { [string]: Unlocks.Entry } = {}
for _, e in entries do
	byKey[e.key] = e
end

local ready: { [Player]: boolean } = {} -- the client has asked for its state (its UI is up)
local sent: { [Player]: string } = {} -- the pending card last sent this session

local function stateOf(data: any)
	return { badges = Unlocks.badges(data.Unlocks.Unseen) }
end

local function sendState(player: Player)
	local data = PlayerDataService.get(player)
	if data then
		Net.event("UnlockUpdate"):FireClient(player, "State", stateOf(data))
	end
end

-- Compares the player's level with what they've been told; queues a card and badges for what's new.
local function check(player: Player)
	local data = PlayerDataService.get(player) :: any
	if not data then
		return
	end
	local level = Levels.ofData(data).level
	local u = data.Unlocks
	if not u.Started then
		PlayerDataService.update(player, function(d: any)
			d.Unlocks.Started = true
			d.Unlocks.Level = level
			for _, e in Unlocks.quietAt(entries, level) do
				d.Unlocks.Known[e.key] = true
			end
		end)
		return
	end
	if level < u.Level then
		-- only a Studio test resets levels; nothing to announce
		PlayerDataService.update(player, function(d: any)
			d.Unlocks.Level = level
		end)
		return
	end
	-- badges this build no longer gives (job types on Grind Line, from the first version)
	local stale = false
	for key in u.Unseen do
		local e = byKey[key]
		stale = stale or e == nil or e.badge == false
	end
	if stale then
		PlayerDataService.update(player, function(d: any)
			for key in d.Unlocks.Unseen do
				local e = byKey[key]
				if e == nil or e.badge == false then
					d.Unlocks.Unseen[key] = nil
				end
			end
		end)
		sendState(player)
	end
	local fresh = Unlocks.fresh(entries, level, u.Known)
	if #fresh == 0 and level <= u.Level then
		return
	end
	local lines = Unlocks.onCard(fresh)
	PlayerDataService.update(player, function(d: any)
		local un = d.Unlocks
		for _, e in fresh do
			un.Known[e.key] = true
			if e.badge ~= false then
				un.Unseen[e.key] = e.app
			end
		end
		if level > un.Level or #lines > 0 then
			local pending = un.Pending or { From = un.Level, To = level, Keys = {} }
			pending.To = math.max(pending.To, level)
			for _, e in lines do
				table.insert(pending.Keys, e.key)
			end
			un.Pending = pending
		end
		un.Level = math.max(un.Level, level)
	end)
	if #fresh > 0 then
		sendState(player)
	end
end

local function busy(player: Player): boolean
	return JobService.onJob(player)
		or EventService.isTakingPart(player)
		or CallService.isBusy(player) -- (a ringing call, or an accepted job)
		or CallService.isPaused(player) -- (Level 14: on a course)
end

-- The card for the saved pending unlocks.
local function cardFor(player: Player, pending: any)
	local list = {}
	for _, key in pending.Keys do
		local e = byKey[key]
		if e then
			table.insert(list, e)
		end
	end
	local nextLevel, nextEntry = Unlocks.nextAfter(entries, pending.To)
	if nextLevel and nextLevel > Levels.MAX_LEVEL then
		nextLevel, nextEntry = nil, nil -- (Level 12) work waiting for a level that isn't open yet
	end
	list = Unlocks.onCard(list) -- (a card saved before 2026-12-25 may still hold jobs)
	list = Unlocks.joined(list) -- (the wall paintings are one line; the save holds each one's key)
	local milestoneId = Unlocks.milestoneOf(list)
	local milestone = if milestoneId then ProfessionalService.cardFor(player, milestoneId) else nil
	return {
		from = pending.From,
		to = pending.To,
		count = #pending.Keys,
		entries = list,
		nextLevel = nextLevel,
		nextName = nextEntry and nextEntry.name,
		milestone = milestone,
	}
end

-- The player closed a card: its lines are done. What came in after it was sent (held back while a call rings, say)
-- waits for a card of its own, from the level this one told of. New lines are only ever added at the end, so the
-- closed card had the first `count`. (2026-12-31: with anything newer waiting, nothing was ticked off, and the closed
-- card's lines came once more)
local function shown(player: Player, to: unknown, count: unknown)
	if type(to) ~= "number" or type(count) ~= "number" or count ~= count then
		return
	end
	PlayerDataService.update(player, function(d: any)
		local pending = d.Unlocks.Pending
		if not pending or not (to <= pending.To) then
			return
		end
		local rest = {}
		for i, key in pending.Keys do
			if i > count then
				table.insert(rest, key)
			end
		end
		if #rest == 0 and to == pending.To then
			d.Unlocks.Pending = nil
		else
			pending.From, pending.Keys = math.max(pending.From, to), rest
		end
	end)
	sent[player] = nil -- (7.5) a later card that happens to match it still goes out
end

-- Sends the waiting card when the player is free, once per session (the save keeps it until seen).
local function deliver(player: Player)
	local data = PlayerDataService.get(player) :: any
	local pending = data and data.Unlocks.Pending
	if not pending or not ready[player] or busy(player) then
		return
	end
	local signature = `{pending.From}-{pending.To}-{#pending.Keys}`
	if sent[player] == signature then
		return
	end
	sent[player] = signature
	local card = cardFor(player, pending)
	if #card.entries == 0 and card.to == card.from then
		shown(player, card.to, card.count) -- only jobs were on it: nothing to show
		return
	end
	if card.milestone then
		-- its rewards first, so the card lists only what the player really has
		ProfessionalService.award(player)
		card = cardFor(player, pending)
	end
	Net.event("UnlockUpdate"):FireClient(player, "Card", card)
end

-- The player opened an app: its new things have been seen.
local function seen(player: Player, appId: unknown)
	if type(appId) ~= "string" then
		return
	end
	local changed = false
	PlayerDataService.update(player, function(d: any)
		for key, app in d.Unlocks.Unseen do
			if app == appId then
				d.Unlocks.Unseen[key] = nil
				changed = true
			end
		end
	end)
	if changed then
		sendState(player)
	end
end

-- Studio testing (DevService): forget every unlock, so the next check credits the current level
-- quietly and new levels are announced again.
function UnlockService.devReset(player: Player)
	PlayerDataService.update(player, function(d: any)
		d.Unlocks = { Started = false, Level = 0, Known = {}, Unseen = {} }
	end)
	sent[player] = nil
	sendState(player)
end

function UnlockService.entries(): { Unlocks.Entry }
	return entries
end

function UnlockService.Start()
	local getLimiter = RateLimiter.new(3, 0.5)
	Net.func("GetUnlocks").OnServerInvoke = function(player: Player)
		if not getLimiter:allow(player) then
			return nil
		end
		local data = PlayerDataService.get(player)
		if not data then
			return nil
		end
		ready[player] = true
		sent[player] = nil -- a fresh UI: send any waiting card again
		return stateOf(data)
	end

	local actionLimiter = RateLimiter.new(8, 2)
	Net.event("UnlockAction").OnServerEvent
		:Connect(function(player: Player, action: unknown, a: unknown, b: unknown)
			if not actionLimiter:allow(player) then
				return
			end
			if action == "Shown" then
				shown(player, a, b)
			elseif action == "Seen" then
				seen(player, a)
			end
		end)

	Players.PlayerRemoving:Connect(function(player)
		ready[player] = nil
		sent[player] = nil
	end)

	task.spawn(function()
		while true do
			task.wait(CHECK_SECONDS)
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(function()
					check(player)
					deliver(player)
				end)
				if not ok then
					warn(`[Unlocks] {player.Name}: {err}`)
				end
			end
		end
	end)
end

return UnlockService
