--!strict
-- The phone's badge rules: P12.2 decision 5 (approved by Julie, 2026-12-18), brought in with the
-- Level 11 playtest fix 5 (approved 2026-12-19, L8).
--   * A number counts things waiting for the player: missed calls and unread messages.
--   * A dot marks something newly unlocked, with no number.
--   * Above nine the number reads "9+".
-- A declined call never counts. A missed call stops counting once the player has looked at it, called
-- the customer back, or answered a later call from that customer.
-- Pure: PhoneController draws what these return.

local Badges = {}

Badges.MAX_SHOWN = 9

-- The parts of a recent call the rules read (Calls.CallInfo has more).
export type Call = {
	id: string,
	npcId: string,
	status: string,
	calledBack: boolean?,
}

-- A call the player answered, whatever came of the job.
local ANSWERED = { Accepted = true, Finished = true, NotFinished = true }

-- How many missed calls still need the player. `recent` is newest first, as the server sends it;
-- `seen` holds the ids of missed calls the player has looked at (Grind Line opened).
function Badges.missed(recent: { Call }, seen: { [string]: boolean }): number
	local answeredSince: { [string]: boolean } = {} -- customers answered after the call being read
	local n = 0
	for _, call in recent do
		if call.status == "Missed" then
			if not call.calledBack and not seen[call.id] and not answeredSince[call.npcId] then
				n += 1
			end
		elseif ANSWERED[call.status] then
			answeredSince[call.npcId] = true
		end
	end
	return n
end

-- What one badge shows: "Number" with its text, "Dot", or "None".
function Badges.look(waiting: number, unlocks: number): (string, string)
	if waiting > 0 then
		return "Number", if waiting > Badges.MAX_SHOWN then `{Badges.MAX_SHOWN}+` else tostring(waiting)
	elseif unlocks > 0 then
		return "Dot", ""
	end
	return "None", ""
end

-- The phone button's badge: everything waiting across the apps, then any new unlock.
function Badges.total(waiting: { [string]: number }, unlocks: { [string]: number }): (string, string)
	local w, u = 0, 0
	for _, n in waiting do
		w += n
	end
	for _, n in unlocks do
		u += n
	end
	return Badges.look(w, u)
end

return Badges
