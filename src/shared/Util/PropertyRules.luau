--!strict
-- (Level 15) What's saved of a player's whole properties, and the rules for it (docs/gameplay/LEVEL_15_IDEAS.md
-- section 1; the properties are Config/Properties). A small part of its own, `Properties`: older saves get it by
-- themselves, so the save keeps its version.
--
-- Stops and properties are saved by name, never by number, so a changed list can't mark the wrong one done; a
-- name that's gone is dropped. Nothing here pays: a stop pays as the job it is, in the same save update that
-- marks it done (JobService.complete).
--
-- Pure: every function takes the save and, where chance or the time counts, those too.

local Properties = require("../Config/Properties")

type Property = Properties.Property

export type Saved = {
	Open: string, -- the property being done ("" for none), one at a time
	Done: { [string]: boolean }, -- its finished stops (job ids)
	Wait: number, -- ordinary calls until the next property; -1 until the first is drawn
	Rang: { [string]: number }, -- property id -> os.time() it last rang (they take turns)
	Taken: { [string]: boolean }, -- property id -> the player has had it once
	Finished: { [string]: number }, -- property id -> os.time() its last stop was finished
	Asked: { [string]: number }, -- Mr. Langford's two invitations (Config/Properties VISITS): when
	Met: boolean, -- the player has been at his desk
	Regular: string, -- this work regularly: "Yes", "No", or "" (not asked)
	Told: { string }, -- the hints used since they last began again
}
-- What the rules need to know about the player now.
export type Standing = { level: number, skill: number, preferred: string? }
export type Roll = (from: number, to: number) -> number -- a whole number, both ends included

local PropertyRules = {}

function PropertyRules.empty(): Saved
	return {
		Open = "",
		Done = {},
		Wait = -1,
		Rang = {},
		Taken = {},
		Finished = {},
		Asked = {},
		Met = false,
		Regular = "",
		Told = {},
	}
end

-- The player's part, with anything missing, broken or gone from the lists put right.
function PropertyRules.of(data: any): Saved
	local saved = data.Properties
	if type(saved) ~= "table" then
		saved = {}
		data.Properties = saved
	end
	for key, value in PropertyRules.empty() :: any do
		if type(saved[key]) ~= type(value) then
			saved[key] = value
		end
	end
	local property = Properties.byId[saved.Open]
	if not property then
		saved.Open = ""
		saved.Done = {}
	else
		for jobId in table.clone(saved.Done) do
			if not table.find(property.stops, jobId) then
				saved.Done[jobId] = nil
			end
		end
		if next(PropertyRules.left(saved, property)) == nil then
			saved.Open = "" -- (every stop still on the list was done before the list changed)
			saved.Done = {}
		end
	end
	return saved
end

-- The stops still to do, in the list's order.
function PropertyRules.left(saved: Saved, property: Property): { string }
	local out = {}
	for _, jobId in property.stops do
		if saved.Done[jobId] ~= true then
			table.insert(out, jobId)
		end
	end
	return out
end

-- The property being done, if there's one, and its stops still to do.
function PropertyRules.current(data: any): (Property?, { string })
	local saved = PropertyRules.of(data)
	local property = Properties.byId[saved.Open]
	return property, if property then PropertyRules.left(saved, property) else {}
end

-- The player takes a property (on the phone, or at Mr. Langford's desk). One at a time.
function PropertyRules.take(data: any, id: string): boolean
	local saved = PropertyRules.of(data)
	if not Properties.byId[id] then
		return false
	elseif saved.Open ~= "" then
		return saved.Open == id
	end
	saved.Open = id
	saved.Done = {}
	saved.Taken[id] = true
	return true
end

-- A stop has been finished and paid. `last`: the whole property is done with it. nil: it isn't a stop of the
-- property being done, or it was done already.
export type Stopped = { id: string, done: number, of: number, last: boolean }
function PropertyRules.stopDone(data: any, jobId: string, now: number): Stopped?
	local property = PropertyRules.current(data)
	local saved = PropertyRules.of(data)
	if not property or not table.find(property.stops, jobId) or saved.Done[jobId] then
		return nil
	end
	saved.Done[jobId] = true
	local left = #PropertyRules.left(saved, property)
	if left == 0 then
		saved.Finished[property.id] = now
		saved.Open = ""
		saved.Done = {}
	end
	return { id = property.id, done = #property.stops - left, of = #property.stops, last = left == 0 }
end

-- The player doesn't want the rest. The finished stops were paid; nothing's lost.
function PropertyRules.giveUp(data: any): boolean
	local saved = PropertyRules.of(data)
	if saved.Open == "" then
		return false
	end
	saved.Open = ""
	saved.Done = {}
	return true
end

-- May this player be asked about, and have, the work regularly: a high Landscaping skill, and no other Preferred
-- Work (they've told us what they'd rather do).
function PropertyRules.mayBeRegular(standing: Standing): boolean
	local preferred = standing.preferred
	return standing.skill >= Properties.REGULAR_LEVEL
		and (preferred == nil or preferred == "" or preferred == Properties.REGULAR_SKILL)
end

local function gapFor(saved: Saved, standing: Standing, roll: Roll): number
	local gap = if saved.Regular == "Yes" and PropertyRules.mayBeRegular(standing)
		then Properties.GAP_REGULAR
		else Properties.GAP
	return roll(gap[1], gap[2])
end

-- Is a property due, at the moment an ordinary call would ring? Never while one is being done: it waits on the
-- phone, with no deadline.
function PropertyRules.due(data: any, standing: Standing, roll: Roll): boolean
	local saved = PropertyRules.of(data)
	if standing.level < Properties.LEVEL or saved.Open ~= "" then
		return false
	end
	if saved.Wait < 0 then
		saved.Wait = roll(Properties.GAP_FIRST[1], Properties.GAP_FIRST[2])
	end
	return saved.Wait == 0
end

-- A call rang: a property's (`id`; or his invitation, no id but `asked`), or an ordinary one.
function PropertyRules.rang(
	data: any,
	standing: Standing,
	roll: Roll,
	now: number,
	id: string?,
	asked: boolean?
)
	local saved = PropertyRules.of(data)
	if id or asked then
		if id then
			saved.Rang[id] = now
		end
		saved.Wait = gapFor(saved, standing, roll)
	elseif saved.Open == "" and saved.Wait > 0 then
		saved.Wait -= 1
	end
end

-- The properties this player can have, the one that's waited longest first (never rung, in the list's order).
function PropertyRules.turns(data: any, standing: Standing): { Property }
	local saved = PropertyRules.of(data)
	local out, place = {}, {}
	for i, property in Properties.LIST do
		place[property.id] = i
		if standing.level >= property.level then
			table.insert(out, property)
		end
	end
	table.sort(out, function(a, b)
		local x, y = saved.Rang[a.id] or 0, saved.Rang[b.id] or 0
		if x ~= y then
			return x < y
		end
		return place[a.id] < place[b.id]
	end)
	return out
end

-- Has the player met Mr. Langford, or been asked to? Then he offers a property on the phone like any customer.
function PropertyRules.mayRing(data: any, property: Property): boolean
	local saved = PropertyRules.of(data)
	return property.npcId ~= Properties.MANAGER or saved.Met or saved.Asked.First ~= nil
end

-- Has the player met Mr. Langford, or done a property for him? He knows their lawns then.
function PropertyRules.knowsHim(saved: Saved): boolean
	if saved.Met then
		return true
	end
	for id in saved.Finished do
		local property = Properties.byId[id]
		if property and property.npcId == Properties.MANAGER then
			return true
		end
	end
	return false
end

-- Has he this property for them at his desk now? His very first, whenever they come; one he has called about, until
-- they've had it once (they may have turned the call down); any other when one is due, as on the phone, so walking up
-- doesn't bring more of them than Julie's 1 call in 10.
function PropertyRules.atDesk(data: any, property: Property): boolean
	local saved = PropertyRules.of(data)
	if property.npcId ~= Properties.MANAGER then
		return false
	elseif saved.Wait == 0 or (saved.Rang[property.id] ~= nil and not saved.Taken[property.id]) then
		return true
	end
	for _, other in Properties.LIST do
		if other.npcId == Properties.MANAGER and (saved.Taken[other.id] or saved.Rang[other.id]) then
			return false
		end
	end
	return true
end

-- The invitation to his desk that's due now ("First", "Regular"), if one is.
function PropertyRules.visitDue(data: any, standing: Standing, roll: Roll): string?
	local saved = PropertyRules.of(data)
	if standing.level < Properties.LEVEL then
		return nil
	elseif not saved.Met and saved.Asked.First == nil then
		local turn = PropertyRules.turns(data, standing)[1]
		return if turn
				and turn.npcId == Properties.MANAGER
				and PropertyRules.due(data, standing, roll)
			then "First"
			else nil
	elseif
		saved.Regular == ""
		and saved.Asked.Regular == nil
		and PropertyRules.knowsHim(saved)
		and PropertyRules.mayBeRegular(standing)
	then
		return "Regular"
	end
	return nil
end

-- He has asked (once each), whatever the player answers.
function PropertyRules.asked(data: any, visit: string, standing: Standing, roll: Roll, now: number)
	local saved = PropertyRules.of(data)
	if Properties.VISITS[visit] and saved.Asked[visit] == nil then
		saved.Asked[visit] = now
		if visit == "First" then
			PropertyRules.rang(data, standing, roll, now, nil, true)
		end
	end
end

-- At his desk: "Yes" or "No" to the work regularly, any time from Landscaping Level 8 on.
function PropertyRules.answer(data: any, standing: Standing, roll: Roll, answer: unknown): boolean
	local saved = PropertyRules.of(data)
	if (answer ~= "Yes" and answer ~= "No") or not PropertyRules.mayBeRegular(standing) then
		return false
	end
	local before = saved.Regular
	saved.Regular = answer :: string
	if answer == "Yes" and before ~= "Yes" and saved.Wait > 0 then
		saved.Wait = math.min(saved.Wait, gapFor(saved, standing, roll))
	end
	return true
end

-- The line about a company after this property's last stop: its own first, then the ones for any of that person's,
-- none twice until all have been used. nil: none of the unused ones fits.
function PropertyRules.hint(data: any, id: string, roll: Roll): Properties.Hint?
	local saved = PropertyRules.of(data)
	local property = Properties.byId[id]
	if not property then
		return nil
	end
	local used = 0
	for _, hint in Properties.HINTS do
		used += if table.find(saved.Told, hint.id) then 1 else 0
	end
	if used == #Properties.HINTS then
		saved.Told = {}
	end
	local own, any = {}, {}
	for _, hint in Properties.HINTS do
		if hint.from == property.npcId and not table.find(saved.Told, hint.id) then
			if hint.after == id then
				table.insert(own, hint)
			elseif not hint.after then
				table.insert(any, hint)
			end
		end
	end
	local from = if #own > 0 then own else any
	if #from == 0 then
		return nil
	end
	local hint = from[roll(1, #from)]
	table.insert(saved.Told, hint.id)
	return hint
end

-- What the phone shows of a property: its stops with their pay and XP (Config/Jobs `jobs`), and what's left.
function PropertyRules.view(saved: Saved?, property: Property, jobs: { [string]: any }): { [string]: any }
	local stops, pay, xp, left, done = {}, 0, 0, 0, 0
	for _, jobId in property.stops do
		local job = jobs[jobId]
		local finished = saved ~= nil and saved.Done[jobId] == true
		table.insert(stops, {
			jobId = jobId,
			name = property.names[jobId],
			pay = job.pay,
			xp = job.xp,
			done = finished,
		})
		pay += job.pay
		xp += job.xp
		if finished then
			done += 1
		else
			left += job.pay
		end
	end
	return {
		id = property.id,
		name = property.name,
		npcId = property.npcId,
		stops = stops,
		done = done,
		of = #stops,
		pay = pay,
		xp = xp,
		left = left, -- what's still to be earned, before tips
	}
end

return PropertyRules
