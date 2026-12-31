--!strict
-- Invitations between players (Milestone 8; docs/gameplay/MILESTONE_8_PLAN.md, sections 3 and 7).
-- One system for every kind; Milestone 8 sends one, "Event": come to the Running Club or the
-- Evening Social while it's gathering (EventService.inviteWindow). Later kinds (Visit with private
-- property, Party, Partnership, Subcontract, JobOffer) add a policy in Util/Invites and a handler
-- here.
--
-- The rules are Util/Invites (pure, tested in Lune). This holds the server's one state and the
-- things only the server knows: who is busy (a job, a call, a ringing call), friendships (Roblox,
-- cached), each player's "Who can invite me" setting (saved), and each player's Roblox block list,
-- which only their own screen can read (sent here for this session; a screen can only ever block
-- for its own player).
--
-- Nothing a player writes is ever shown: every card is the game's own wording with Roblox display
-- names. Declines and expiries reach the inviter only as "Not this time". Invitations are never
-- saved.
--
-- Also lists the other players here for the phone's People tab (GetPeople), leaving out anyone
-- either side has blocked.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Net = require(ReplicatedStorage.Shared.Net)
local Invites = require(ReplicatedStorage.Shared.Util.Invites)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local JobService = require(script.Parent.JobService)
local CallService = require(script.Parent.CallService)
local EventService = require(script.Parent.EventService)

local InviteService = {}

local MAX_BLOCKED = 1000 -- user ids kept per player (a block list longer than this is cut)

local state = Invites.new()
local blocked: { [Player]: { [number]: boolean } } = {}
local friendCache: { [string]: boolean } = {}

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function byUserId(userId: unknown): Player?
	if type(userId) ~= "number" then
		return nil
	end
	local p = Players:GetPlayerByUserId(userId)
	return if p and p.Parent == Players then p else nil
end

-- Are these two Roblox friends? (Cached for the session; a failed check counts as no.)
function InviteService.areFriends(a: Player, b: Player): boolean
	local lo, hi = math.min(a.UserId, b.UserId), math.max(a.UserId, b.UserId)
	local key = `{lo}:{hi}`
	local cached = friendCache[key]
	if cached ~= nil then
		return cached
	end
	local ok, friends = pcall(function()
		return a:IsFriendsWith(b.UserId)
	end)
	local result = ok and friends == true
	friendCache[key] = result
	return result
end

-- Has either of these two blocked the other (on Roblox, as their screens told us)?
function InviteService.blockedEitherWay(a: Player, b: Player): boolean
	local ab, ba = blocked[a], blocked[b]
	return (ab ~= nil and ab[b.UserId] == true) or (ba ~= nil and ba[a.UserId] == true)
end

local function busy(player: Player): boolean
	return CallService.isBusy(player)
		or JobService.onJob(player)
		-- (Level 14) on a course. (Somebody at an event isn't busy here: they can be told they're there already.)
		or CallService.isPaused(player) and not EventService.isTakingPart(player)
end

local function personOf(player: Player): Invites.Person
	local data = PlayerDataService.get(player)
	local settings = data and (data :: any).Settings
	return {
		userId = player.UserId,
		setting = Invites.setting(settings and settings.InviteFrom),
		blocked = blocked[player] or {},
		busy = busy(player),
	}
end

local function note(player: Player?, text: string)
	if player then
		Net.event("SocialUpdate"):FireClient(player, "Note", text)
	end
end

local function closeCard(invite: Invites.Invite)
	local to = byUserId(invite.to)
	if to then
		Net.event("SocialUpdate"):FireClient(to, "Closed", invite.id)
	end
end

-- What the invitee's card shows (the game's own words, filled in on their screen).
local function cardFor(invite: Invites.Invite, from: Player): { [string]: any }
	return {
		id = invite.id,
		kind = invite.kind,
		fromUserId = from.UserId,
		fromName = from.DisplayName,
		eventId = invite.payload.eventId,
		eventName = invite.payload.name,
		icon = invite.payload.icon,
		place = invite.payload.place,
		startsAt = invite.payload.startsAt,
		expiresAt = invite.expiresAt,
	}
end

-- `from` invites the player with `userId` to `eventId`. Returns { ok, message }.
function InviteService.inviteToEvent(
	from: Player,
	userId: unknown,
	eventId: unknown
): { ok: boolean, message: string? }
	local to = byUserId(userId)
	if not to or not PlayerDataService.isLoaded(from) or not PlayerDataService.isLoaded(to) then
		return { ok = false, message = "They're not here any more" }
	end
	local window = if type(eventId) == "string" then EventService.inviteWindow(eventId) else nil
	local ok, reason = Invites.check(
		state,
		"Event",
		personOf(from),
		personOf(to),
		InviteService.areFriends(from, to),
		window ~= nil,
		now()
	)
	if not ok then
		return { ok = false, message = Invites.MESSAGES[reason :: Invites.Reason] }
	end
	assert(window, "checked open above")
	if ProgressionService.getLevel(to) < window.level then
		return { ok = false, message = `{window.name} opens at Level {window.level}` }
	end
	if EventService.isTakingPart(to) then
		return { ok = false, message = "They're already there" }
	end
	local invite = Invites.send(state, "Event", from.UserId, to.UserId, {
		eventId = window.eventId,
		name = window.name,
		icon = window.icon,
		place = window.meeting.name,
		startsAt = window.startsAt,
		meeting = window.meeting,
	}, now(), window.closesAt)
	Net.event("SocialUpdate"):FireClient(to, "Invite", cardFor(invite, from))
	return { ok = true, message = `Invitation sent to {to.DisplayName}` }
end

local function answer(player: Player, id: unknown, accept: unknown)
	if type(id) ~= "number" or type(accept) ~= "boolean" then
		return
	end
	local invite = Invites.answer(state, id, player.UserId, accept, now())
	if not invite then
		Net.event("SocialUpdate"):FireClient(player, "Closed", id)
		return
	end
	local from = byUserId(invite.from)
	if not accept then
		note(from, "Not this time")
		return
	end
	if invite.kind == "Event" then
		CallService.stopHere(player) -- (Level 15) a whole property's next stop waits on the phone meanwhile
		Net.event("SocialUpdate"):FireClient(player, "Go", invite.payload.meeting)
		note(from, `{player.DisplayName} is on the way to {invite.payload.name}`)
	end
end

local function setBlocked(player: Player, list: unknown)
	if type(list) ~= "table" then
		return
	end
	local set = {}
	local n = 0
	for _, id in list :: { any } do
		if type(id) == "number" and id == math.floor(id) and id > 0 then
			set[id] = true
			n += 1
			if n >= MAX_BLOCKED then
				break
			end
		end
	end
	blocked[player] = set
	-- close anything open between them and someone now blocked
	local gone = Invites.close(state, function(invite)
		return (invite.from == player.UserId and set[invite.to] == true)
			or (invite.to == player.UserId and set[invite.from] == true)
	end)
	for _, invite in gone do
		closeCard(invite)
	end
end

-- The other players here, for the People tab: friends first, then by name.
local function people(player: Player): { { [string]: any } }
	local list = {}
	for _, other in Players:GetPlayers() do
		if other ~= player and not InviteService.blockedEitherWay(player, other) then
			table.insert(list, {
				userId = other.UserId,
				name = other.Name,
				displayName = other.DisplayName,
				level = ProgressionService.getLevel(other),
				friend = InviteService.areFriends(player, other),
			})
		end
	end
	table.sort(list, function(a, b)
		if a.friend ~= b.friend then
			return a.friend
		end
		return string.lower(a.displayName) < string.lower(b.displayName)
	end)
	return list
end

-- Every second: invitations past their time, and event invitations whose gathering is over.
local function tick()
	local t = now()
	for _, invite in Invites.expire(state, t) do
		closeCard(invite)
		note(byUserId(invite.from), "Not this time")
	end
	local closedEvents: { [string]: boolean } = {}
	local gone = Invites.close(state, function(invite)
		if invite.kind ~= "Event" then
			return false
		end
		local id = invite.payload.eventId
		if closedEvents[id] == nil then
			closedEvents[id] = EventService.inviteWindow(id) == nil
		end
		return closedEvents[id]
	end)
	for _, invite in gone do
		closeCard(invite)
	end
	-- an invitee who took a job or a call since: the invitation stays, and they can still say no
end

function InviteService.Start()
	local sendLimiter = RateLimiter.new(4, 0.5)
	local answerLimiter = RateLimiter.new(6, 2)
	local readLimiter = RateLimiter.new(4, 1)
	local blockLimiter = RateLimiter.new(3, 0.2)

	Net.func("SendInvite").OnServerInvoke = function(
		player: Player,
		userId: unknown,
		kind: unknown,
		eventId: unknown
	)
		if not sendLimiter:allow(player) then
			return { ok = false, message = Invites.MESSAGES.TooMany }
		end
		if kind ~= "Event" then
			return { ok = false, message = Invites.MESSAGES.UnknownKind }
		end
		return InviteService.inviteToEvent(player, userId, eventId)
	end
	Net.event("InviteAnswer").OnServerEvent:Connect(function(player: Player, id: unknown, accept: unknown)
		if answerLimiter:allow(player) then
			answer(player, id, accept)
		end
	end)
	Net.event("BlockList").OnServerEvent:Connect(function(player: Player, list: unknown)
		if blockLimiter:allow(player) then
			setBlocked(player, list)
		end
	end)
	Net.func("GetPeople").OnServerInvoke = function(player: Player)
		if not readLimiter:allow(player) then
			return nil
		end
		return people(player)
	end

	Players.PlayerRemoving:Connect(function(player)
		for _, invite in Invites.clearPlayer(state, player.UserId) do
			if invite.from == player.UserId then
				closeCard(invite)
			end
		end
		blocked[player] = nil
		local id = player.UserId
		for key in friendCache do
			local a, b = string.match(key, "^(%d+):(%d+)$")
			if tonumber(a) == id or tonumber(b) == id then
				friendCache[key] = nil
			end
		end
	end)

	task.spawn(function()
		while true do
			task.wait(1)
			local ok, err = pcall(tick)
			if not ok then
				warn(`[InviteService] {err}`)
			end
		end
	end)
end

return InviteService
