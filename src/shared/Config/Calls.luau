--!strict
-- Incoming job calls: timing, who calls next, and how a call's outcome is shown.
-- See docs/DESIGN_BRIEF_RESPONSE.md section 2.6 and mockups/index.html section 7.

local Calls = {}

Calls.FIRST_CALL_SECONDS = 10 -- after the player's data loads
Calls.RING_SECONDS = 12 -- unanswered after this -> missed
Calls.IDLE_GAP_SECONDS = 45 -- after a missed call
Calls.DECLINE_GAP_SECONDS = 20
Calls.AFTER_JOB_MIN_SECONDS = 5 -- next call after a job ends (finished or not)
Calls.AFTER_JOB_MAX_SECONDS = 12
Calls.MAX_RECENT = 20
Calls.FIRST_CALLER = "Henderson" -- a brand-new player's first call is always her garden

export type Status = "Ringing" | "Missed" | "Declined" | "Accepted" | "Finished" | "NotFinished"

-- What the server sends the phone about one call.
export type CallInfo = {
	id: string,
	npcId: string,
	jobId: string,
	siteId: string?, -- the job site reserved for this call (see JobService)
	status: Status,
	time: number, -- os.time() when the call came in
	ringEndsAt: number?, -- server time (Workspace:GetServerTimeNow) when an unanswered call is missed
	isCallBack: boolean?, -- the player called this customer back, so the phone doesn't ring
	calledBack: boolean?, -- on a missed/declined call: already called back
}

export type CallState = {
	ringing: CallInfo?,
	active: CallInfo?, -- the accepted job in progress (one at a time)
	recent: { CallInfo }, -- newest first
}

type Caller = { starsRequired: number }

-- Who calls next: a customer whose star requirement is met, avoiding a repeat of the last caller
-- when anyone else can call. `random(n)` returns a whole number from 1 to n.
function Calls.pickCaller(
	npcs: { [string]: Caller },
	stars: number,
	lastCallerId: string?,
	random: (n: number) -> number
): string?
	local eligible = {}
	for id, npc in npcs do
		if stars >= npc.starsRequired and id ~= lastCallerId then
			table.insert(eligible, id)
		end
	end
	if
		#eligible == 0
		and lastCallerId
		and npcs[lastCallerId]
		and stars >= npcs[lastCallerId].starsRequired
	then
		return lastCallerId
	end
	if #eligible == 0 then
		return nil
	end
	table.sort(eligible) -- stable order, so the same random number always picks the same caller
	return eligible[random(#eligible)]
end

-- A missed or declined call can be called back once, if nothing else is going on.
function Calls.canCallBack(call: CallInfo): boolean
	return (call.status == "Missed" or call.status == "Declined") and not call.calledBack
end

-- Short word for a call's outcome in Recent calls.
function Calls.statusLabel(status: Status): string
	if status == "Ringing" then
		return "Ringing"
	elseif status == "Missed" then
		return "Missed"
	elseif status == "Declined" then
		return "Declined"
	elseif status == "Accepted" then
		return "In progress"
	elseif status == "Finished" then
		return "Done"
	end
	return "Not finished"
end

return Calls
