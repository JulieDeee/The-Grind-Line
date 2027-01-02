--!strict
-- The Messages app's server side (Milestone 7.4; docs/gameplay/MILESTONE_7_PLAN.md). Maplewood's
-- residents, shop owners and community leaders write to the player: thank-yous after a finished job,
-- introductions from customers the player can now work for, shop news about real products, and
-- community messages about what's really on. Util/MessageRules decides; Config/Messages says how
-- often; Config/MessageTexts has the words.
--
-- Server-authoritative: the client only reads and marks read. Messages give nothing (no cash, XP,
-- skill XP or reputation) and are never job offers. Nothing pops up: the app's badge counts unread.
-- Below level 5 nothing is sent (customers who become eligible meanwhile still introduce themselves
-- once Messages opens, in its small first inbox).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Apps = require(ReplicatedStorage.Shared.Config.Apps)
local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Events = require(ReplicatedStorage.Shared.Config.Events)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local MessageTexts = require(ReplicatedStorage.Shared.Config.MessageTexts)
local Messages = require(ReplicatedStorage.Shared.Config.Messages)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Rowing = require(ReplicatedStorage.Shared.Config.Rowing)
local Net = require(ReplicatedStorage.Shared.Net)
local Inbox = require(ReplicatedStorage.Shared.Util.Inbox)
local MessageRules = require(ReplicatedStorage.Shared.Util.MessageRules)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local ReputationService = require(script.Parent.ReputationService)
local JobService = require(script.Parent.JobService)
local EventService = require(script.Parent.EventService)
local CallService = require(script.Parent.CallService)

if Rowing.open() then -- (Level 15) the boats are out
	table.insert(MessageTexts.COMMUNITY, 1, MessageTexts.ROWING)
end

local MessageService = {}

local random = Random.new()
local joinedAt: { [Player]: number } = {}

local function unlockLevel(): number
	local app = Apps.get("Messages") :: any
	return if app then app.unlockLevel else 5
end

local function pick(n: number): number
	return random:NextInteger(1, math.max(1, n))
end

-- The saved box and state, cleaned (old saves made safe). Call inside PlayerDataService.update.
local function boxOf(data: any): Inbox.Box
	data.Messages = Inbox.clean(data.Messages, Messages)
	return data.Messages
end

local function stateOf(data: any): MessageRules.State
	data.MessageState = MessageRules.cleanState(data.MessageState)
	return data.MessageState
end

-- What the client is sent: the list as saved (it's small) and the unread count.
local function viewOf(player: Player): { list: { any }, unread: number }?
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local box = Inbox.clean((data :: any).Messages, Messages)
	return { list = box.List, unread = Inbox.unread(box) }
end

function MessageService.send(player: Player)
	local view = viewOf(player)
	if view then
		Net.event("MessagesUpdate"):FireClient(player, view)
	end
end

-- Customers in Contacts (met on a call).
local function metOf(data: any): { [string]: boolean }
	local out = {}
	for id in data.Contacts or {} do
		out[id] = true
	end
	return out
end

local function owns(data: any, itemId: string): boolean
	local item = Items.get(itemId)
	if item and Items.isStandard(item) then
		return true
	end
	return data.Inventory ~= nil and data.Inventory.Items[itemId] ~= nil
end

local function bestTier(data: any, slot: string): number
	local best = 0
	for id in data.Inventory and data.Inventory.Items or {} do
		local item = Items.get(id)
		if item and item.category == "Equipment" and item.slot == slot then
			best = math.max(best, item.tier)
		end
	end
	return best
end

-- Everything MessageRules needs about this player now.
local function dueArgs(
	player: Player,
	data: any,
	state: MessageRules.State,
	now: number
): MessageRules.DueArgs
	local level = ProgressionService.getLevel(player)
	local met = metOf(data)
	local function knows(npcId: string): boolean
		return met[npcId] == true or state.Intros[npcId] ~= nil
	end
	return {
		config = Messages,
		texts = MessageTexts,
		npcs = NPCs :: any,
		level = level,
		stars = ReputationService.getStars(player),
		met = met,
		joinedAt = joinedAt[player] or now,
		now = now,
		state = state,
		shop = {
			config = Messages,
			texts = MessageTexts,
			items = Items.LIST,
			tierName = function(item: any): string?
				-- (2026-12-24) only a range that's on sale is announced as one: the first Commercial
				-- tool is sold by itself
				local tier = Items.tier(item)
				return if tier and tier.active then tier.name else nil
			end,
			level = level,
			owns = function(id: string): boolean
				return owns(data, id)
			end,
			bestTier = function(slot: string): number
				return bestTier(data, slot)
			end,
			knows = knows,
			wearSlot = function(item: any): string?
				local piece = Lifestyle.get(item.id)
				return piece and (piece :: any).wear
			end,
			now = now,
			state = state,
			pick = pick,
		},
		community = {
			texts = MessageTexts,
			events = Events.byId :: any,
			level = level,
			eventStats = data.Events or {},
			now = now,
			state = state,
			pick = pick,
		},
	}
end

-- Saves one message and its history; returns true if it was added.
local function deliver(player: Player, m: MessageRules.Outgoing): boolean
	local added = false
	local now = os.time()
	PlayerDataService.update(player, function(data)
		local box = boxOf(data)
		local state = stateOf(data)
		local saved = Inbox.add(box, Messages, m.kind, m.from, m.text, now, m.button)
		if saved then
			MessageRules.remember(state, m, now)
			added = true
		end
	end)
	return added
end

-- The first inbox, when Messages opens for this player (reaching level 5, or the first join after
-- this update for a player already there). Once: MessageState.Started.
local function startFor(player: Player)
	local data = PlayerDataService.get(player)
	if not data or (data :: any).MessageState and (data :: any).MessageState.Started then
		return
	end
	if ProgressionService.getLevel(player) < unlockLevel() then
		return
	end
	local now = os.time()
	PlayerDataService.update(player, function(d)
		local state = stateOf(d)
		if state.Started then
			return
		end
		local box = boxOf(d)
		local first, metIntros = MessageRules.firstInbox(dueArgs(player, d, state, now))
		-- customers already met need no introduction: remembered as done (0), never sent
		for _, id in metIntros do
			state.Intros[id] = 0
		end
		-- oldest first, so the list reads newest at the top; a second apart for a stable order
		for i = #first, 1, -1 do
			local m = first[i]
			local at = now - (i - 1)
			if Inbox.add(box, Messages, m.kind, m.from, m.text, at, m.button) then
				MessageRules.remember(state, m, now)
			end
		end
		state.Started = now
	end)
	MessageService.send(player)
end

-- (Milestone 7.5) A career milestone's one message (Mr. Collins at level 10, MessageTexts.MILESTONES):
-- added to the inbox and remembered in the same save update, so it's sent once, on any server, and
-- never lost. Its kind is kept when the inbox trims. Not held during a job: it only adds to the
-- badge. Returns true if it was sent now.
function MessageService.milestone(player: Player, id: string): boolean
	local def = MessageTexts.MILESTONES[id]
	if not def then
		return false
	end
	local sent = false
	PlayerDataService.update(player, function(d)
		local state = stateOf(d)
		if state.Milestones[id] then
			return
		end
		local now = os.time()
		if Inbox.add(boxOf(d), Messages, "Milestone", def.from, def.text, now, def.button) then
			state.Milestones[id] = now
			sent = true
		end
	end)
	if sent then
		MessageService.send(player)
	end
	return sent
end

-- Has this milestone's message been sent?
function MessageService.milestoneSent(player: Player, id: string): boolean
	local data = PlayerDataService.get(player)
	local state = data and (data :: any).MessageState
	return type(state) == "table" and type(state.Milestones) == "table" and state.Milestones[id] ~= nil
end

-- Is now a bad moment for a routine message? (Only the badge changes either way, but nothing new
-- arrives mid-job or mid-run.)
local function occupied(player: Player): boolean
	return JobService.onJob(player) or EventService.isTakingPart(player) or CallService.isPaused(player) -- (Level 14: on a course)
end

-- (Level 11) What Westbridge's welcome and introductions need to know (MessageRules.westbridgeDue).
local function westbridgeArgs(
	player: Player,
	data: any,
	state: MessageRules.State,
	now: number
): MessageRules.WestbridgeArgs
	local contacts = if type(data.Contacts) == "table" then data.Contacts else {}
	local westbridge = Districts.Westbridge
	local level = ProgressionService.getLevel(player)
	local byJob = if type(data.Stats) == "table" and type(data.Stats.ByJob) == "table"
		then data.Stats.ByJob
		else {}
	local first = Calls.FIRST_CALL
	return {
		config = Messages,
		texts = MessageTexts,
		level = ProgressionService.getLevel(player),
		unlockLevel = if westbridge then westbridge.unlockLevel else math.huge,
		known = function(npcId: string): boolean
			return contacts[npcId] ~= nil or state.Intros[npcId] ~= nil
		end,
		jobsDone = function(npcId: string): number
			local contact = contacts[npcId]
			return if type(contact) == "table" and type(contact.jobsDone) == "number"
				then contact.jobsDone
				else 0
		end,
		levelOf = function(npcId: string): number
			local npc = NPCs[npcId]
			return if npc then npc.levelRequired else math.huge
		end,
		joinedAt = joinedAt[player] or now,
		now = now,
		state = state,
		-- (Level 11, L2) Mrs. Bennett's documents run is still to come
		firstCall = if Calls.firstCallPending(level, tonumber(byJob[first.jobId]) or 0)
			then first.npcId
			else nil,
	}
end

-- (Level 11, L2) Sends Westbridge's welcome or introduction now, if one is due: the first Level 11
-- call asks for it (CallService.setIntroducer) rather than wait for the next tick.
local function westbridgeNow(player: Player)
	local data = PlayerDataService.get(player)
	if not data or ProgressionService.getLevel(player) < unlockLevel() then
		return
	end
	local state = MessageRules.cleanState((data :: any).MessageState)
	if not state.Started then
		return
	end
	local m = MessageRules.westbridgeDue(westbridgeArgs(player, data, state, os.time()))
	if m and deliver(player, m) then
		MessageService.send(player)
	end
end

-- Sends the routine message due now, if any.
local function tick(player: Player)
	local data = PlayerDataService.get(player)
	if not data or ProgressionService.getLevel(player) < unlockLevel() then
		return
	end
	local state = MessageRules.cleanState((data :: any).MessageState)
	if not state.Started then
		startFor(player)
		return
	end
	local now = os.time()
	-- (Level 11) Westbridge's welcome and introductions aren't held during a job (only the badge
	-- changes): a player who works back to back still meets every customer.
	local westbridge = MessageRules.westbridgeDue(westbridgeArgs(player, data, state, now))
	if westbridge and deliver(player, westbridge) then
		MessageService.send(player)
		return
	end
	if occupied(player) then
		return
	end
	local m = MessageRules.nextDue(dueArgs(player, data, state, now))
	if m and deliver(player, m) then
		MessageService.send(player)
	end
end

-- After a finished job: maybe a thank-you, a little later.
local function onCompleted(
	player: Player,
	info: { npcId: string, jobId: string, quality: number, stop: any?, company: any? }
)
	if info.stop then
		return -- (Level 15) a whole property has its own line after the last stop (PropertyService)
	elseif info.company and info.company.visit and not info.company.last then
		return -- (Level 17) and a company's visit is thanked for once, at its last stop
	end
	if ProgressionService.getLevel(player) < unlockLevel() then
		return -- no backlog of thank-yous below level 5
	end
	local data = PlayerDataService.get(player)
	local npc = (NPCs :: any)[info.npcId]
	if not data or not npc then
		return
	end
	local contact = (data :: any).Contacts[info.npcId]
	local now = os.time()
	local m = MessageRules.thanks({
		config = Messages,
		texts = MessageTexts,
		npc = npc,
		jobId = info.jobId,
		job = (Jobs :: any)[info.jobId],
		quality = info.quality,
		jobsDone = if contact then contact.jobsDone else 1,
		now = now,
		state = MessageRules.cleanState((data :: any).MessageState),
		roll = random:NextNumber(),
		pick = pick,
	})
	if not m then
		return
	end
	if contact then
		m.button = { Label = "View in Contacts", Kind = "Contact", Target = info.npcId }
	end
	-- held now so another job in the meantime can't send a second one; arrives a little later
	PlayerDataService.update(player, function(d)
		MessageRules.remember(stateOf(d), m, now)
	end)
	local f = Messages.FREQUENCY.thanks
	task.delay(random:NextInteger(f.delay[1], f.delay[2]), function()
		if player.Parent ~= Players then
			return
		end
		PlayerDataService.update(player, function(d)
			Inbox.add(boxOf(d), Messages, m.kind, m.from, m.text, os.time(), m.button)
		end)
		MessageService.send(player)
	end)
end

-- (Level 15) One message from a customer about their property, now: Mr. Langford asking a player to come by (with
-- the way there), or a line after the last stop (Config/Properties). The words are the game's own.
function MessageService.fromCustomer(
	player: Player,
	npcId: string,
	kind: string,
	text: string,
	button: { Label: string, Kind: string, Target: string }?
)
	PlayerDataService.update(player, function(d)
		Inbox.add(boxOf(d), Messages, kind, npcId, text, os.time(), button)
	end)
	MessageService.send(player)
end

-- Studio testing (DevService). "Tick": the due message now, ignoring the quiet time after joining
-- and the gaps between messages. "Reset": an empty inbox and history.
function MessageService.dev(player: Player, what: string, arg: unknown?): any
	if what == "Reset" then
		PlayerDataService.update(player, function(d)
			d.Messages = Inbox.empty()
			d.MessageState = MessageRules.emptyState()
		end)
		MessageService.send(player)
		return true
	elseif what == "Tick" then
		local data = PlayerDataService.get(player)
		if not data then
			return nil
		end
		local state = MessageRules.cleanState((data :: any).MessageState)
		if not state.Started then
			startFor(player)
			return "Started"
		end
		state.LastAny, state.LastIntro, state.LastShop, state.LastCommunity = nil, nil, nil, nil
		state.ShopBy = {}
		local args = dueArgs(player, data, state, os.time())
		args.joinedAt = 0
		local m = MessageRules.nextDue(args)
		if m and deliver(player, m) then
			MessageService.send(player)
			return m.key
		end
		return "Nothing due"
	elseif what == "Thanks" and type(arg) == "table" then
		-- a thank-you as if this job had just finished (chance and cooldowns skipped)
		local a = arg :: any
		local npc = (NPCs :: any)[a.npcId]
		if not npc then
			return nil
		end
		local m = MessageRules.thanks({
			config = Messages,
			texts = MessageTexts,
			npc = npc,
			jobId = a.jobId,
			job = (Jobs :: any)[a.jobId],
			quality = a.quality or 1,
			jobsDone = a.jobsDone or 1,
			now = os.time(),
			state = MessageRules.emptyState(),
			roll = 0,
			pick = pick,
		})
		if m and deliver(player, m) then
			MessageService.send(player)
			return m.text
		end
		return nil
	end
	return nil
end

function MessageService.Start()
	JobService.onCompleted(onCompleted)
	CallService.setIntroducer(westbridgeNow) -- (Level 11, L2)

	local readLimiter = RateLimiter.new(10, 3)
	Net.func("GetMessages").OnServerInvoke = function(player: Player)
		if not readLimiter:allow(player) then
			return nil
		end
		return viewOf(player)
	end

	local actionLimiter = RateLimiter.new(10, 3)
	Net.func("MessageAction").OnServerInvoke = function(player: Player, action: unknown, from: unknown)
		if not actionLimiter:allow(player) then
			return { ok = false }
		end
		local changed = 0
		if action == "Read" and type(from) == "string" and #from <= 40 then
			PlayerDataService.update(player, function(d)
				changed = Inbox.markRead(boxOf(d), from)
			end)
		elseif action == "ReadAll" then
			PlayerDataService.update(player, function(d)
				changed = Inbox.markAllRead(boxOf(d))
			end)
		else
			return { ok = false }
		end
		local view = viewOf(player)
		if changed > 0 then
			MessageService.send(player)
		end
		return { ok = true, unread = view and view.unread or 0 }
	end

	PlayerDataService.onLoaded(function(player: Player)
		joinedAt[player] = os.time()
		MessageService.send(player)
		-- a player already at level 5 gets the first inbox soon after joining
		task.delay(8, function()
			if player.Parent == Players then
				startFor(player)
			end
		end)
		-- reaching level 5 opens Messages
		player:GetAttributeChangedSignal("Level"):Connect(function()
			if (player:GetAttribute("Level") :: number? or 0) >= unlockLevel() then
				task.delay(3, function()
					if player.Parent == Players then
						startFor(player)
					end
				end)
			end
		end)
	end)
	Players.PlayerRemoving:Connect(function(player)
		joinedAt[player] = nil
	end)

	task.spawn(function()
		while true do
			task.wait(Messages.FREQUENCY.tickSeconds)
			for _, player in Players:GetPlayers() do
				task.spawn(tick, player)
			end
		end
	end)
end

return MessageService
