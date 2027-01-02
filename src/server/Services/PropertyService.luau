-- (Level 15, off; docs/gameplay/LEVEL_15_IDEAS.md section 1) Whole properties, in stops: when one calls, going on
-- with the next stop, "Carry on later", and meeting Mr. Langford at his desk. The properties are
-- Config/Properties, the rules and what's saved Util/PropertyRules; a stop is worked, paid and quit as any job
-- (JobService), and JobService marks it done in the same save update as its pay. The phone's side:
-- docs/gameplay/WHOLE_PROPERTIES_SERVER.md.
--
-- All of it waits for Levels.LEVEL_15: while that's off, nothing here reads or changes a save, no property rings,
-- there's no button at the desk, and every request is refused.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Messages = require(ReplicatedStorage.Shared.Config.Messages)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Properties = require(ReplicatedStorage.Shared.Config.Properties)
local Net = require(ReplicatedStorage.Shared.Net)
local PropertyRules = require(ReplicatedStorage.Shared.Util.PropertyRules)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local SkillLevels = require(ReplicatedStorage.Shared.Util.SkillLevels)
local CallService = require(script.Parent.CallService)
local ContactService = require(script.Parent.ContactService)
local DrivingService = require(script.Parent.DrivingService)
local JobService = require(script.Parent.JobService)
local MessageService = require(script.Parent.MessageService)
local MetricsService = require(script.Parent.MetricsService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local ReputationService = require(script.Parent.ReputationService)
local VehicleService = require(script.Parent.VehicleService)

type Property = Properties.Property
export type Result = { ok: boolean, message: string?, [string]: any }

local PropertyService = {}

local random = Random.new()
local function roll(from: number, to: number): number
	return random:NextInteger(from, to)
end

-- Mr. Langford's call to come by, being made now, and how often one never got to the screen.
local ringing: { [Player]: { visit: string, heard: boolean } } = {}
local unheard: { [Player]: number } = {}
local atDesk: { [Player]: { property: string? } } = {} -- his card is open: the property he's offering

local TAKEN = "Somebody's working at every stop that's left. Try again in a few minutes"
local NOTHING_DUE = "Nothing needs doing right now. He'll call when something does"
local MESSAGES = {
	Closed = "That isn't open yet",
	Busy = "One moment",
	OnJob = "Finish your job first",
	Ringing = "Answer your call first",
	Paused = "That can wait until you're done here",
	Nothing = "There's no property waiting",
	Away = "Come up to the desk first",
	Unknown = "That didn't work. Please try again",
}
local function refuse(reason: string, message: string?): Result
	return { ok = false, reason = reason, message = message or MESSAGES[reason] or MESSAGES.Unknown }
end

local function standingOf(player: Player, data: any): PropertyRules.Standing
	local xp = if type(data.SkillXP) == "table"
		then tonumber(data.SkillXP[Properties.REGULAR_SKILL]) or 0
		else 0
	return {
		level = ProgressionService.getLevel(player),
		skill = SkillLevels.levelFor(xp),
		preferred = if type(data.Settings) == "table" then data.Settings.PreferredWork else nil,
	}
end

-- Is one of a property's stops being worked, headed to, or about to follow the one just done?
-- (A stop done for the player's own company is its visit's: CompanyService.)
local function atStop(player: Player): boolean
	local active = CallService.getActive(player)
	return CallService.follows(player)
		or (active ~= nil and active.visit == nil and Properties.ofStop(active.jobId) ~= nil)
end

-- (Level 17) Is one of its stops in a contract the player has signed? Then it's done on a visit, and the property
-- neither calls nor waits at the desk.
local function signed(player: Player, property: Property): boolean
	local jobs = CallService.signedJobs(player)
	for _, jobId in property.stops do
		if jobs[jobId] then
			return true
		end
	end
	return false
end

-- How things stand, for the phone (docs/gameplay/WHOLE_PROPERTIES_SERVER.md).
function PropertyService.view(player: Player): { [string]: any }?
	local data = PlayerDataService.get(player)
	if not data or not Properties.open() then
		return nil
	end
	local property = PropertyRules.current(data)
	local saved = PropertyRules.of(data)
	return {
		open = if property then PropertyRules.view(saved, property, Jobs) else nil,
		-- it waits on the phone ("Carry on"): no stop of it is being worked, headed to, or about to follow
		waiting = property ~= nil and not atStop(player),
		desk = {
			met = saved.Met,
			regular = saved.Regular,
			mayAsk = PropertyRules.mayBeRegular(standingOf(player, data)),
		},
	}
end

local function send(player: Player, why: string?, extra: any?)
	local view = PropertyService.view(player)
	if view then
		Net.event("PropertyUpdate"):FireClient(player, why or "State", view, extra)
	end
end

-- Among these stops, the nearest to the player that's free now.
local function nearestFree(player: Player, property: Property, stops: { string }): Calls.Offer?
	local best: Calls.Offer?, near = nil, math.huge
	for _, jobId in stops do
		local siteId = JobService.siteFor(property.npcId, jobId, player)
		if siteId and JobService.isFree(siteId, player) then
			local away = JobService.distanceTo(player, siteId)
			if not best or away < near then
				best, near = { jobId = jobId, npcId = property.npcId, siteId = siteId }, away
			end
		end
	end
	return best
end

-- A property this player could have now, with the stop it would start with. `from`: only this customer's.
local function offerOf(player: Player, data: any, from: string?): (Calls.Offer?, Property?)
	local stars = ReputationService.getStars(player)
	for _, property in PropertyRules.turns(data, standingOf(player, data)) do
		local npc = NPCs[property.npcId]
		if
			(from == nil or property.npcId == from)
			and (if from then PropertyRules.atDesk(data, property) else PropertyRules.mayRing(data, property))
			and npc
			and stars >= npc.starsRequired
			and not signed(player, property)
		then
			local offer = nearestFree(player, property, property.stops)
			if offer then
				return offer, property
			end
		end
	end
	return nil, nil
end

-- CallService's side ------------------------------------------------------------------------------

local hooks: CallService.PropertyHooks = {
	due = function(player: Player)
		local data = PlayerDataService.get(player)
		if not data then
			return nil, nil
		end
		local standing = standingOf(player, data)
		-- (his invitation comes first: until he has asked, ordinary calls carry on, and he calls at the next free moment)
		if
			PropertyRules.visitDue(data, standing, roll) == "First"
			or not PropertyRules.due(data, standing, roll)
		then
			return nil, nil
		end
		local offer, property = offerOf(player, data)
		return offer, if property then PropertyRules.view(nil, property, Jobs) else nil
	end,
	again = function(player: Player, id: string)
		local data = PlayerDataService.get(player)
		local property = Properties.byId[id]
		if
			not data
			or not property
			or PropertyRules.current(data)
			or ProgressionService.getLevel(player) < property.level
			or signed(player, property)
		then
			return nil, nil
		end
		return nearestFree(player, property, property.stops), PropertyRules.view(nil, property, Jobs)
	end,
	rang = function(player: Player, id: string?)
		PlayerDataService.update(player, function(data)
			PropertyRules.rang(data, standingOf(player, data), roll, os.time(), id)
		end)
	end,
	accepted = function(player: Player, id: string)
		PlayerDataService.update(player, function(data)
			PropertyRules.take(data, id)
		end)
		MetricsService.event(player, "PropertyTaken", 1, id)
		task.defer(send, player)
	end,
	ended = function(player: Player, jobId: string, finished: boolean, _reason: string): number?
		local property = Properties.ofStop(jobId)
		if not property then
			return nil
		end
		task.defer(send, player)
		local data = PlayerDataService.get(player)
		local open = data and PropertyRules.current(data)
		return if finished and open == property then Properties.NEXT_STOP_SECONDS else nil
	end,
	goOn = function(player: Player): boolean
		-- (nobody asked: a notice says why nothing follows; the phone shows the answer to its own button)
		local result = PropertyService.goOn(player)
		if result.reason == "Taken" then
			JobService.tell(player, TAKEN)
		end
		return result.ok
	end,
	changed = function(player: Player)
		task.defer(send, player)
	end,
}

-- Starts the nearest stop that's free of the property being done. If somebody's at every one that's left, it
-- waits on the phone, and the result says so.
function PropertyService.goOn(player: Player): Result
	local data = PlayerDataService.get(player)
	local property, left = nil, {}
	if data then
		property, left = PropertyRules.current(data)
	end
	if not property then
		return refuse("Nothing")
	end
	local offer = nearestFree(player, property, left)
	if not offer or not CallService.take(player, offer) then
		task.defer(send, player)
		return refuse("Taken", TAKEN)
	end
	task.defer(send, player)
	return { ok = true }
end

-- The line after the last stop, a little later. It's used up only once it's in the player's messages.
local function onCompleted(player: Player, info: { jobId: string, stop: any? })
	local stop = info.stop
	if not stop then
		return
	end
	MetricsService.event(
		player,
		if stop.last then "PropertyFinished" else "PropertyStop",
		1,
		stop.id,
		info.jobId
	)
	if not stop.last then
		return
	end
	local delay = Messages.FREQUENCY.thanks.delay
	task.delay(random:NextInteger(delay[1], delay[2]), function()
		if player.Parent ~= Players then
			return
		end
		local hint = nil
		PlayerDataService.update(player, function(data)
			hint = PropertyRules.hint(data, stop.id, roll)
		end)
		if hint then
			MessageService.fromCustomer(player, (hint :: any).from, "Thanks", (hint :: any).text)
		end
	end)
end

-- Meeting Mr. Langford ----------------------------------------------------------------------------

local DESK = Properties.DESK
local function deskButton(): Vector3
	return Vector3.new(DESK.button[1], DESK.button[2], DESK.button[3])
end

local function nearDesk(player: Player): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return root ~= nil and ((root :: BasePart).Position - deskButton()).Magnitude <= DESK.near
end

-- He has asked, once: his words stay in Messages with the way there.
local function haveAsked(player: Player, visit: string)
	PlayerDataService.update(player, function(data)
		PropertyRules.asked(data, visit, standingOf(player, data), roll, os.time())
	end)
	ContactService.introduce(player, Properties.MANAGER)
	MessageService.fromCustomer(player, Properties.MANAGER, "NewCustomer", Properties.VISITS[visit], {
		Label = `Directions to {Messages.PLACES[DESK.place].name}`,
		Kind = "Directions",
		Target = DESK.place,
	})
	send(player)
end

local function endCall(player: Player)
	if ringing[player] then
		ringing[player] = nil
		send(player, "Call", nil)
	end
end

-- He calls to ask the player to come by, if it's time (PropertyRules.visitDue). CallService asks when an ordinary
-- call is about to ring; returns how long those wait for his. Not while driving or riding, nor with a level-up
-- card waiting: at the next free moment then. It counts once the phone says it's on the screen ("Heard"); one
-- that couldn't get there twice (they were driving each time, too) is only sent as a message, so calls about
-- properties carry on without it.
function PropertyService.callIfDue(player: Player): number?
	local data: any = PlayerDataService.get(player)
	if not data or ringing[player] or (type(data.Unlocks) == "table" and data.Unlocks.Pending) then
		return nil
	end
	local visit = PropertyRules.visitDue(data, standingOf(player, data), roll)
	if not visit then
		return nil
	end
	local tries = unheard[player] or 0
	if tries >= Properties.UNHEARD_TRIES then
		unheard[player] = nil
		haveAsked(player, visit)
		return nil
	elseif DrivingService.isSeated(player) or VehicleService.isRiding(player) then
		unheard[player] = tries + 1
		return nil
	end
	local call = { visit = visit, heard = false }
	ringing[player] = call
	send(player, "Call", {
		visit = visit,
		npcId = Properties.MANAGER,
		line = Properties.VISITS[visit],
		seconds = Calls.RING_SECONDS,
	})
	task.delay(Calls.RING_SECONDS, function()
		if ringing[player] == call then
			unheard[player] = if call.heard then nil else (unheard[player] or 0) + 1
			endCall(player)
		end
	end)
	return Calls.RING_SECONDS + Calls.AFTER_JOB_MIN_SECONDS
end

-- His card, as it opens at the desk. `ask`: he asks about the work regularly first. `offer`: the property he has
-- for them now, with his words (`line`). `carryOn`: theirs is waiting, and can go on from here. `message`: why
-- there's nothing to take.
local function deskCard(player: Player): any
	local data: any = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local standing = standingOf(player, data)
	local saved = PropertyRules.of(data)
	local card: any = { npcId = Properties.MANAGER }
	local open = PropertyRules.current(data)
	if saved.Regular == "" and PropertyRules.mayBeRegular(standing) then
		card.ask = Properties.VISITS.Regular
	end
	if open then
		card.carryOn = not CallService.goesOn(player)
	elseif JobService.getJob(player) == nil then
		local offer, property = offerOf(player, data, Properties.MANAGER)
		if offer and property then
			card.offer = PropertyRules.view(nil, property, Jobs)
			card.line = NPCs[property.npcId].needs[offer.jobId][1]
		else
			card.message = NOTHING_DUE
		end
	end
	return card
end

function PropertyService.openDesk(player: Player)
	local data = PlayerDataService.get(player)
	if not data then
		return
	elseif ProgressionService.getLevel(player) < Properties.LEVEL then
		JobService.tell(player, `{DESK.name} has work for you from Level {Properties.LEVEL}`)
		return
	end
	endCall(player)
	if not PropertyRules.of(data).Met then
		PlayerDataService.update(player, function(d)
			PropertyRules.of(d).Met = true
		end)
		ContactService.introduce(player, Properties.MANAGER)
		MetricsService.event(player, "MetLangford", 1)
	end
	CallService.hold(player, Properties.CARD_WAIT)
	local card = deskCard(player)
	if card and card.ask then
		-- (asked here, so he doesn't call about it as well)
		PlayerDataService.update(player, function(d)
			PropertyRules.asked(d, "Regular", standingOf(player, d), roll, os.time())
		end)
	end
	atDesk[player] = { property = card and card.offer and card.offer.id }
	send(player, "Desk", card)
end

-- What the phone asks for --------------------------------------------------------------------------

local STEPS: { [string]: (player: Player, value: unknown) -> Result } = {}

-- "Carry on": the property that's waiting goes on with the nearest stop that's free.
function STEPS.CarryOn(player: Player): Result
	local data = PlayerDataService.get(player)
	if not data or not PropertyRules.current(data) then
		return refuse("Nothing")
	elseif CallService.goesOn(player) then
		return refuse("OnJob")
	elseif CallService.isPaused(player) then
		return refuse("Paused")
	elseif ringing[player] or not CallService.isFree(player) then
		return refuse("Ringing")
	end
	return PropertyService.goOn(player)
end

-- "Carry on later", until the next stop's work begins. It costs nothing.
function STEPS.Later(player: Player): Result
	if JobService.onJob(player) then
		return refuse("OnJob")
	end
	CallService.stopHere(player)
	send(player)
	return { ok = true }
end

-- The rest isn't wanted any more: free too, and never in the middle of a stop.
function STEPS.GiveUp(player: Player): Result
	if JobService.onJob(player) then
		return refuse("OnJob")
	end
	local id = nil
	PlayerDataService.update(player, function(data)
		id = PropertyRules.of(data).Open
		if not PropertyRules.giveUp(data) then
			id = nil
		end
	end)
	if not id then
		return refuse("Nothing")
	end
	if atStop(player) then
		CallService.stopHere(player)
	end
	MetricsService.event(player, "PropertyGivenUp", 1, id :: any)
	send(player)
	return { ok = true }
end

-- His call: it's on the screen; the player is coming; or not.
function STEPS.Heard(player: Player): Result
	local call = ringing[player]
	if not call or call.heard then
		return refuse("Nothing")
	end
	call.heard = true
	unheard[player] = nil
	haveAsked(player, call.visit)
	return { ok = true }
end
function STEPS.Come(player: Player): Result
	if not ringing[player] then
		return refuse("Nothing")
	end
	STEPS.Heard(player)
	endCall(player)
	CallService.hold(player, Properties.VISIT_WAIT)
	return { ok = true, place = DESK.place } -- (Config/Messages PLACES: the guide leads there)
end
function STEPS.NotNow(player: Player): Result
	if ringing[player] then
		STEPS.Heard(player)
		endCall(player)
	end
	return { ok = true }
end

-- At his desk: the property he offered, as if they had taken the call.
function STEPS.Take(player: Player): Result
	local desk = atDesk[player]
	local data = PlayerDataService.get(player)
	local property = if desk and desk.property then Properties.byId[desk.property] else nil
	if not data or not property then
		return refuse("Nothing")
	elseif not nearDesk(player) then
		return refuse("Away")
	elseif PropertyRules.current(data) or CallService.goesOn(player) then
		return refuse("OnJob")
	elseif not PropertyRules.atDesk(data, property) or signed(player, property) then
		atDesk[player] = nil -- (a card left open: they've had it since, by phone)
		return refuse("Nothing", NOTHING_DUE)
	elseif CallService.isPaused(player) then
		return refuse("Paused")
	elseif not CallService.isFree(player) then
		return refuse("Ringing")
	end
	local offer = nearestFree(player, property, property.stops)
	if not offer then
		return refuse("Taken", TAKEN)
	end
	PlayerDataService.update(player, function(d)
		PropertyRules.take(d, property.id)
		PropertyRules.rang(d, standingOf(player, d), roll, os.time(), property.id)
	end)
	MetricsService.event(player, "PropertyTaken", 1, property.id, "Desk")
	atDesk[player] = nil
	return PropertyService.goOn(player)
end
function STEPS.Regular(player: Player, value: unknown): Result
	if not atDesk[player] or not nearDesk(player) then
		return refuse("Away")
	end
	local ok = false
	PlayerDataService.update(player, function(data)
		ok = PropertyRules.answer(data, standingOf(player, data), roll, value)
	end)
	if not ok then
		return refuse("Unknown")
	end
	MetricsService.event(player, "PropertyRegular", 1, value :: string)
	send(player)
	return { ok = true }
end
function STEPS.Close(player: Player): Result
	atDesk[player] = nil
	CallService.letGo(player)
	return { ok = true }
end

function PropertyService.act(player: Player, action: unknown, value: unknown): Result
	if not Properties.open() then
		return refuse("Closed")
	end
	local step = if type(action) == "string" then STEPS[action] else nil
	if not step or not PlayerDataService.get(player) then
		return refuse("Unknown")
	end
	return step(player, value)
end

-- The button at his desk: the game's own, over the middle of the desk, so it's there with or without him.
local function setUpDesk()
	local part = Instance.new("Part")
	part.Name = "LangfordDesk"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1)
	part.Position = deskButton()
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Talk"
	prompt.ObjectText = DESK.name
	prompt.MaxActivationDistance = DESK.reach
	prompt.RequiresLineOfSight = false
	prompt.Parent = part
	prompt.Triggered:Connect(PropertyService.openDesk)
	part.Parent = Workspace
end

function PropertyService.Start()
	local getLimiter = RateLimiter.new(4, 1)
	local actLimiter = RateLimiter.new(6, 2)
	Net.func("GetProperty").OnServerInvoke = function(player: Player)
		return if getLimiter:allow(player) then PropertyService.view(player) else nil
	end
	Net.func("PropertyAct").OnServerInvoke = function(player: Player, action: unknown, value: unknown)
		if not actLimiter:allow(player) then
			return refuse("Busy")
		end
		return PropertyService.act(player, action, value)
	end
	if not Properties.open() then
		return
	end
	CallService.setProperties(hooks)
	CallService.setVisitor(PropertyService.callIfDue)
	JobService.onCompleted(onCompleted)
	setUpDesk()
	PlayerDataService.onLoaded(function(player: Player)
		send(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		ringing[player] = nil
		unheard[player] = nil
		atDesk[player] = nil
	end)
end

return PropertyService
