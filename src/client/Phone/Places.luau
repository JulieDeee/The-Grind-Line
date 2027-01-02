--!strict
-- The phone's districts, read from Config/Districts (P12.2 L1 and L3; Julie, 2026-12-18): the Maps
-- list, the district named on the home screen, and Contacts' groups. A new district, place or
-- customer comes in through config; no phone file names one.
--
-- Pure: `districts` is Config/Districts, so Lune can test it with sample districts.

local Places = {}

export type Place = {
	name: string,
	detail: string,
	to: string?, -- a way there: a Config/Messages PLACES entry
}
export type Section = { id: string, name: string, places: { Place } }

-- District ids in Maps order: by `order`, then the level that opens them, then name.
local function ordered(districts: any): { string }
	local ids = {}
	for id, d in districts do
		if type(d) == "table" and type(d.name) == "string" then
			table.insert(ids, id)
		end
	end
	table.sort(ids, function(a, b)
		local x, y = districts[a], districts[b]
		local ox, oy = x.order or math.huge, y.order or math.huge
		if ox ~= oy then
			return ox < oy
		elseif x.unlockLevel ~= y.unlockLevel then
			return x.unlockLevel < y.unlockLevel
		end
		return x.name < y.name
	end)
	return ids
end
Places.ordered = ordered

-- Maps: each district the player has reached, the one they're in first, with the places open at
-- their level. A district with none isn't listed. `extras`: places that come with a feature, by
-- district, after its own.
function Places.sections(
	districts: any,
	level: number,
	here: string?,
	extras: { [string]: { any } }?
): { Section }
	local out: { Section } = {}
	for _, id in ordered(districts) do
		local d = districts[id]
		local places: { Place } = {}
		for _, list in { d.places or {}, extras and extras[id] or {} } do
			for _, p in list do
				if level >= (p.level or d.unlockLevel) then
					table.insert(places, { name = p.name, detail = p.detail, to = p.to })
				end
			end
		end
		if #places > 0 then
			local section = { id = id, name = d.name, places = places }
			if id == here then
				table.insert(out, 1, section)
			else
				table.insert(out, section)
			end
		end
	end
	return out
end

-- The name of the district at a spot; between districts, the last one (`last`), else the first.
function Places.at(districts: any, x: number, z: number, last: string?): string
	local id = districts.at(x, z) or last or districts.HOME
	return id
end

function Places.nameOf(districts: any, id: string): string
	local d = districts[id]
	return if d then d.name else id
end

-- A customer's place with its district ("3 Birch Ct · Maplewood"), once: "Maplewood Park" already
-- says it. With `districts` a place that names any of them is left as it is: a job can be in another
-- district than its customer's (Ms. Parker's wedding is at Maplewood's Community Center).
function Places.line(place: string, district: string, districts: any?): string
	local named = string.find(place, district, 1, true) ~= nil
	local known: any = districts or {}
	for _, id in ordered(known) do
		named = named or string.find(place, known[id].name, 1, true) ~= nil
	end
	return if named then place else `{place} · {district}`
end

-- The Grind Line with no calls yet: the player's district, and which levels' jobs can call
-- (`inWindow`: Config/Calls'). With `fallback` (CallState) calls can come from below those levels, so
-- it doesn't name them.
function Places.waiting(
	name: string,
	level: number,
	inWindow: (offer: number, level: number) -> boolean,
	fallback: boolean?
): string
	if fallback then
		return "Customers will call you here when they need a hand. Keep your phone handy."
	end
	local from = level
	for n = level, 1, -1 do
		if inWindow(n, level) then
			from = n
		end
	end
	local jobs = if from == level then `Level {level} jobs` else `jobs from Levels {from} to {level}`
	return `You're in {name}. Customers can call you with {jobs}. Keep your phone handy.`
end

export type Group = { id: string, name: string, met: { any }, total: number }

-- Contacts: the customers met so far, by district and then name. A district shows once the player
-- has met someone there or can be called from it. `customers` is Config/NPCs, `isMet` by its ids.
function Places.contacts(
	districts: any,
	customers: { [string]: any },
	level: number,
	isMet: (string) -> boolean
): { Group }
	local groups: { [string]: Group } = {}
	for id, npc in customers do
		local where = districts.districtOf(npc.district)
		local group = groups[where]
		if not group then
			group = { id = where, name = Places.nameOf(districts, where), met = {}, total = 0 }
			groups[where] = group
		end
		group.total += 1
		if isMet(id) then
			table.insert(group.met, npc)
		end
	end
	local out = {}
	for _, id in ordered(districts) do
		local group = groups[id]
		if group and (#group.met > 0 or level >= districts[id].unlockLevel) then
			table.sort(group.met, function(a, b)
				return a.displayName < b.displayName
			end)
			table.insert(out, group)
		end
	end
	return out
end

return Places
