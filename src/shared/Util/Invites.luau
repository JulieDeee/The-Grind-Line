--!strict
-- Invitations between players (Milestone 8; docs/gameplay/MILESTONE_8_PLAN.md, section 3): the
-- rules, as pure Luau for Lune. InviteService keeps one state for the server and asks here whether
-- an invitation may go, records it, and answers, expires and clears it.
--
-- One system for every kind. Milestone 8 uses "Event" (come to the Running Club or the Evening
-- Social). Later kinds plug in with their own policy: "Visit" with private property
-- (docs/world/FUTURE_PROPERTY_BACKLOG.md), "Party", "Partnership", "Subcontract", "JobOffer".
--
-- The safeguards, the same for every kind:
--   * the invitee's setting: Everyone (in this server), Friends, or NoOne;
--   * blocking either way (Roblox's block list, from each player's own screen);
--   * never to someone on a job or a call (`busy`);
--   * one open invitation per pair (either direction counts as the same pair's conversation);
--   * after a decline or an expiry, nothing to that player for COOLDOWN seconds;
--   * after AUTO_DECLINE_AFTER declines from the same player, theirs are refused for the session;
--   * at most PER_MINUTE invitations sent a minute.
-- A refusal never says which rule: the inviter sees "Not this time" for anything about the invitee
-- (their setting, a block, declines), so nothing private leaks.

local Invites = {}

export type Kind = "Event"
export type Setting = "Everyone" | "Friends" | "NoOne"

Invites.SETTINGS = { "Everyone", "Friends", "NoOne" } :: { Setting }
Invites.DEFAULT_SETTING = "Everyone" :: Setting
Invites.SETTING_LABEL = {
	Everyone = "Everyone in this server",
	Friends = "Friends only",
	NoOne = "No one",
} :: { [Setting]: string }

Invites.COOLDOWN = 300 -- seconds after a decline or an expiry before the same pair again
Invites.AUTO_DECLINE_AFTER = 3 -- declines from one player before theirs are refused this session
Invites.PER_MINUTE = 3 -- invitations a player may send in any 60 seconds
Invites.EXPIRES = 60 -- seconds an invitation stays open, unless its kind closes it sooner

-- What each kind may do. `expires`: the longest it stays open (the caller can close it sooner, as
-- an event's gathering ends).
Invites.KINDS = {
	Event = { expires = 300 },
} :: { [string]: { expires: number } }

-- Why an invitation can't go. The inviter sees MESSAGES[reason]; the private reasons all read the
-- same.
export type Reason =
	"Self"
	| "UnknownKind"
	| "NotAccepting"
	| "Busy"
	| "AlreadyInvited"
	| "Cooldown"
	| "TooMany"
	| "Closed"

Invites.MESSAGES = {
	Self = "You can't invite yourself",
	UnknownKind = "That can't be sent",
	NotAccepting = "Not this time",
	Busy = "Not this time", -- (8, your decision) never tells the sender the player is working
	AlreadyInvited = "You've already invited them",
	Cooldown = "Not this time",
	TooMany = "Slow down: try again in a minute",
	Closed = "That's no longer open",
} :: { [Reason]: string }

-- One side of an invitation, as the server sees it right now.
export type Person = {
	userId: number,
	setting: Setting,
	blocked: { [number]: boolean }, -- user ids this person has blocked (from their own screen)
	busy: boolean, -- on a job or a call
}

export type Invite = {
	id: number,
	kind: string,
	from: number,
	to: number,
	payload: { [string]: any },
	sentAt: number,
	expiresAt: number,
}

export type State = {
	nextId: number,
	open: { [number]: Invite },
	cooldownUntil: { [string]: number }, -- "from:to" -> time
	declines: { [string]: number }, -- "from:to" -> declines this session
	sent: { [number]: { number } }, -- user id -> recent send times
}

function Invites.new(): State
	return { nextId = 1, open = {}, cooldownUntil = {}, declines = {}, sent = {} }
end

local function pairKey(from: number, to: number): string
	return `{from}:{to}`
end

function Invites.isSetting(value: unknown): boolean
	return value == "Everyone" or value == "Friends" or value == "NoOne"
end

-- A saved setting made right (anything else is the default).
function Invites.setting(value: unknown): Setting
	return if Invites.isSetting(value) then value :: Setting else Invites.DEFAULT_SETTING
end

-- Does `to` accept invitations from `from`? (Their setting and both block lists.) `friends`: are
-- they Roblox friends.
function Invites.accepts(from: Person, to: Person, friends: boolean): boolean
	if to.blocked[from.userId] or from.blocked[to.userId] then
		return false
	end
	if to.setting == "NoOne" then
		return false
	end
	if to.setting == "Friends" and not friends then
		return false
	end
	return true
end

local function recentSends(state: State, userId: number, now: number): { number }
	local kept = {}
	for _, t in state.sent[userId] or {} do
		if now - t < 60 then
			table.insert(kept, t)
		end
	end
	state.sent[userId] = kept
	return kept
end

-- The open invitation between these two, either way, if any.
function Invites.between(state: State, a: number, b: number): Invite?
	for _, invite in state.open do
		if (invite.from == a and invite.to == b) or (invite.from == b and invite.to == a) then
			return invite
		end
	end
	return nil
end

-- May `from` invite `to` now? `open`: is the thing invited to still open (an event's window).
function Invites.check(
	state: State,
	kind: string,
	from: Person,
	to: Person,
	friends: boolean,
	open: boolean,
	now: number
): (boolean, Reason?)
	if from.userId == to.userId then
		return false, "Self"
	end
	if not Invites.KINDS[kind] then
		return false, "UnknownKind"
	end
	if not open then
		return false, "Closed"
	end
	if #recentSends(state, from.userId, now) >= Invites.PER_MINUTE then
		return false, "TooMany"
	end
	if not Invites.accepts(from, to, friends) then
		return false, "NotAccepting"
	end
	if (state.declines[pairKey(from.userId, to.userId)] or 0) >= Invites.AUTO_DECLINE_AFTER then
		return false, "NotAccepting"
	end
	if Invites.between(state, from.userId, to.userId) then
		return false, "AlreadyInvited"
	end
	if (state.cooldownUntil[pairKey(from.userId, to.userId)] or 0) > now then
		return false, "Cooldown"
	end
	if to.busy then
		return false, "Busy"
	end
	return true, nil
end

-- Records a checked invitation. `closesAt`: when the thing invited to closes, if sooner than the
-- kind's own expiry.
function Invites.send(
	state: State,
	kind: string,
	from: number,
	to: number,
	payload: { [string]: any },
	now: number,
	closesAt: number?
): Invite
	local expiresAt = now + Invites.KINDS[kind].expires
	if closesAt and closesAt < expiresAt then
		expiresAt = closesAt
	end
	local invite: Invite = {
		id = state.nextId,
		kind = kind,
		from = from,
		to = to,
		payload = payload,
		sentAt = now,
		expiresAt = expiresAt,
	}
	state.nextId += 1
	state.open[invite.id] = invite
	local sends = state.sent[from] or {}
	table.insert(sends, now)
	state.sent[from] = sends
	return invite
end

-- The invitee answers. Only the invitee can, and only while it's open. A decline starts the pair's
-- cooldown and counts towards the automatic decline. Returns the invitation answered.
function Invites.answer(state: State, id: number, by: number, accept: boolean, now: number): Invite?
	local invite = state.open[id]
	if not invite or invite.to ~= by or now >= invite.expiresAt then
		return nil
	end
	state.open[id] = nil
	if not accept then
		local key = pairKey(invite.from, invite.to)
		state.cooldownUntil[key] = now + Invites.COOLDOWN
		state.declines[key] = (state.declines[key] or 0) + 1
	end
	return invite
end

-- Takes out every invitation past its time, starting each pair's cooldown (an unanswered
-- invitation counts as "not now", but not as a decline). Returns them.
function Invites.expire(state: State, now: number): { Invite }
	local gone = {}
	for id, invite in state.open do
		if now >= invite.expiresAt then
			state.open[id] = nil
			state.cooldownUntil[pairKey(invite.from, invite.to)] = now + Invites.COOLDOWN
			table.insert(gone, invite)
		end
	end
	table.sort(gone, function(a, b)
		return a.id < b.id
	end)
	return gone
end

-- Closes every open invitation `match` picks (an event's window closed, say), without a cooldown.
function Invites.close(state: State, match: (Invite) -> boolean): { Invite }
	local gone = {}
	for id, invite in state.open do
		if match(invite) then
			state.open[id] = nil
			table.insert(gone, invite)
		end
	end
	table.sort(gone, function(a, b)
		return a.id < b.id
	end)
	return gone
end

-- A player left: their open invitations, sent and received, go (returned, so the other side's
-- card can close). Cooldowns and declines about them are dropped too: they're per session.
function Invites.clearPlayer(state: State, userId: number): { Invite }
	local gone = Invites.close(state, function(invite)
		return invite.from == userId or invite.to == userId
	end)
	local prefix, suffix = `{userId}:`, `:{userId}`
	for _, map in { state.cooldownUntil, state.declines } :: { { [string]: number } } do
		for key in map do
			if string.sub(key, 1, #prefix) == prefix or string.sub(key, -#suffix) == suffix then
				map[key] = nil
			end
		end
	end
	state.sent[userId] = nil
	return gone
end

-- The open invitations sent to this player, oldest first.
function Invites.openFor(state: State, userId: number): { Invite }
	local list = {}
	for _, invite in state.open do
		if invite.to == userId then
			table.insert(list, invite)
		end
	end
	table.sort(list, function(a, b)
		return a.id < b.id
	end)
	return list
end

return Invites
