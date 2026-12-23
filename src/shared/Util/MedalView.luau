--!strict
-- What the Achievements tab, a medal's own page and a player's card show (Julie approved the look
-- on 2026-12-22: pictures 1 to 4 of the Achievements proposal, inside Community's Achievements
-- tab, with three medals on a player's card and a notice that opens the medal):
--   * the count, how many of each metal, and the newest medal;
--   * the three medals closest to being earned;
--   * every medal under its heading, one kind at a time if the player picks one ("Show");
--   * a medal's set and the next one to earn in it;
--   * the three medals on a player's card: the ones they picked, or their three best.
-- The rules for earning stay in AchievementLogic; this only orders and words what's shown.
--
-- Pure Luau with no requires and no Roblox APIs (the lists come in as arguments), so the server
-- (the card's three), the phone and Lune all use the same.

local MedalView = {}

-- How rare each metal is: the card shows the rarest first.
MedalView.RARITY_RANK = { Bronze = 1, Silver = 2, Gold = 3, Elite = 4 } :: { [string]: number }

MedalView.CARD_MAX = 3 -- medals on a player's card
MedalView.CLOSE_MAX = 3 -- medals under "Close to earning"

-- The heading for medals whose group is a district (Config/Districts names).
MedalView.DISTRICTS = "Districts"

-- "Show" choices besides the categories.
MedalView.ALL = "All"
MedalView.NOT_EARNED = "NotEarned"

type Requirement = { stat: string, count: number, unit: string, units: string }

export type MedalLike = {
	id: string,
	name: string,
	category: string,
	group: string,
	rarity: string,
	requirement: Requirement,
}

-- What the client holds for each owned medal (AchievementLogic.view).
export type OwnedView = { [string]: { at: number, backfilled: boolean? } }

export type Progress = {
	current: number, -- capped at the target
	target: number,
	fraction: number, -- 0 to 1
	left: number, -- still to do
	text: string, -- "9 of 12 customers"
}

export type Kind = { id: string, name: string, count: number }

export type Section = {
	key: string, -- the group, or "Districts"
	title: string,
	category: string,
	medals: { any },
	got: number, -- earned in this section (of all its medals, whatever "Show" hides)
	count: number, -- all its medals
}

local function whole(n: unknown): number
	if type(n) ~= "number" or n ~= n then
		return 0
	end
	return math.max(0, math.floor(n))
end

-- (Work medals, Executive Development 2026-12-23) A count as the medals write it: "1,000".
function MedalView.number(n: unknown): string
	local s = string.reverse((string.gsub(string.reverse(tostring(whole(n))), "(%d%d%d)", "%1,")))
	return if string.sub(s, 1, 1) == "," then string.sub(s, 2) else s
end

local function isOwned(owned: { [string]: any }?, id: string): boolean
	return owned ~= nil and owned[id] ~= nil
end

local function atOf(owned: { [string]: any }?, id: string): number
	local o = owned and owned[id]
	return if type(o) == "table" then whole(o.at) else 0
end

-- The index of each medal in the list, for ties.
local function indexes(list: { MedalLike }): { [string]: number }
	local out = {}
	for i, a in list do
		out[a.id] = i
	end
	return out
end

-- Progress toward one medal, in the tab's words: "9 of 12 customers".
function MedalView.progress(a: MedalLike, stats: { [string]: number }?): Progress
	local target = whole(a.requirement.count)
	local current = math.min(whole(stats and stats[a.requirement.stat]), target)
	local units = if target == 1 then a.requirement.unit else a.requirement.units
	return {
		current = current,
		target = target,
		fraction = if target > 0 then current / target else 1,
		left = target - current,
		text = `{MedalView.number(current)} of {MedalView.number(target)} {units}`,
	}
end

-- "9 more runs", "1 more Social".
function MedalView.moreText(a: MedalLike, p: Progress): string
	local units = if p.left == 1 then a.requirement.unit else a.requirement.units
	return `{MedalView.number(p.left)} more {units}`
end

-- The medals not yet earned that the player is closest to: the biggest share done first, then the
-- fewest left, then list order. Only medals already started; at most `n` (CLOSE_MAX).
function MedalView.closest(
	list: { MedalLike },
	owned: { [string]: any }?,
	stats: { [string]: number }?,
	n: number?
): { MedalLike }
	local index = indexes(list)
	local started = {}
	local progress: { [string]: Progress } = {}
	for _, a in list do
		if not isOwned(owned, a.id) then
			local p = MedalView.progress(a, stats)
			if p.current > 0 and p.left > 0 then
				progress[a.id] = p
				table.insert(started, a)
			end
		end
	end
	table.sort(started, function(x, y)
		local px, py = progress[x.id], progress[y.id]
		if px.fraction ~= py.fraction then
			return px.fraction > py.fraction
		end
		if px.left ~= py.left then
			return px.left < py.left
		end
		return index[x.id] < index[y.id]
	end)
	local out = {}
	for i = 1, math.min(#started, n or MedalView.CLOSE_MAX) do
		out[i] = started[i]
	end
	return out
end

-- How many of each metal the player has: { Bronze = 4, Silver = 2, Gold = 2, Elite = 0 }.
function MedalView.metals(list: { MedalLike }, owned: { [string]: any }?): { [string]: number }
	local out = { Bronze = 0, Silver = 0, Gold = 0, Elite = 0 }
	for _, a in list do
		if isOwned(owned, a.id) and out[a.rarity] ~= nil then
			out[a.rarity] += 1
		end
	end
	return out
end

-- The medal earned last (the latest date; on the same second, the later one in the list), or nil.
function MedalView.newest(list: { MedalLike }, owned: { [string]: any }?): MedalLike?
	local best, bestAt = nil, -1
	for _, a in list do
		if isOwned(owned, a.id) then
			local at = atOf(owned, a.id)
			if at >= bestAt then
				best, bestAt = a, at
			end
		end
	end
	return best
end

-- The heading a medal shows under: its group, or "Districts" for a district's own medal.
function MedalView.sectionKey(a: MedalLike, districts: { [string]: boolean }?): string
	if districts and districts[a.group] then
		return MedalView.DISTRICTS
	end
	return a.group
end

-- Does a medal show under "Show: `show`"?
function MedalView.shows(a: MedalLike, owned: { [string]: any }?, show: string?): boolean
	if show == nil or show == MedalView.ALL then
		return true
	elseif show == MedalView.NOT_EARNED then
		return not isOwned(owned, a.id)
	end
	return a.category == show
end

-- Every medal under its heading, in the order the categories come (`categories`, Config's
-- CATEGORIES), then the order each heading first appears in the list. With `show`, only the medals
-- that kind shows; headings left empty are dropped.
function MedalView.sections(
	list: { MedalLike },
	owned: { [string]: any }?,
	categories: { { id: string, name: string } },
	show: string?,
	districts: { [string]: boolean }?
): { Section }
	local out: { Section } = {}
	for _, category in categories do
		local byKey: { [string]: Section } = {}
		local keys: { string } = {}
		for _, a in list do
			if a.category == category.id then
				local key = MedalView.sectionKey(a, districts)
				local section = byKey[key]
				if not section then
					section =
						{ key = key, title = key, category = category.id, medals = {}, got = 0, count = 0 }
					byKey[key] = section
					table.insert(keys, key)
				end
				section.count += 1
				if isOwned(owned, a.id) then
					section.got += 1
				end
				if MedalView.shows(a, owned, show) then
					table.insert(section.medals, a)
				end
			end
		end
		for _, key in keys do
			if #byKey[key].medals > 0 then
				table.insert(out, byKey[key])
			end
		end
	end
	return out
end

-- The "Show" menu: All, each category that has medals (none empty), then "Not earned yet" while
-- any are left. Each with how many it shows.
function MedalView.kinds(
	list: { MedalLike },
	owned: { [string]: any }?,
	categories: { { id: string, name: string } }
): { Kind }
	local out: { Kind } = { { id = MedalView.ALL, name = "All", count = #list } }
	for _, category in categories do
		local n = 0
		for _, a in list do
			if a.category == category.id then
				n += 1
			end
		end
		if n > 0 then
			table.insert(out, { id = category.id, name = category.name, count = n })
		end
	end
	local left = 0
	for _, a in list do
		if not isOwned(owned, a.id) then
			left += 1
		end
	end
	if left > 0 then
		table.insert(out, { id = MedalView.NOT_EARNED, name = "Not earned yet", count = left })
	end
	return out
end

-- The name a "Show" choice reads as on its button ("Show: All", "Show: Career"); an unknown one
-- reads as All.
function MedalView.kindName(kinds: { Kind }, show: string?): string
	for _, k in kinds do
		if k.id == show then
			return k.name
		end
	end
	return "All"
end

-- The line under a medal's name on its page: "Running Club · Fitness", "Westbridge · Districts".
function MedalView.kindLine(
	a: MedalLike,
	categories: { { id: string, name: string } },
	districts: { [string]: boolean }?
): string
	if districts and districts[a.group] then
		return `{a.group} · {MedalView.DISTRICTS}`
	end
	local name = a.category
	for _, category in categories do
		if category.id == a.category then
			name = category.name
		end
	end
	return `{a.group} · {name}`
end

-- A medal's set: every medal under the same heading, in list order.
function MedalView.setOf(a: MedalLike, list: { MedalLike }, districts: { [string]: boolean }?): { MedalLike }
	local key = MedalView.sectionKey(a, districts)
	local out = {}
	for _, b in list do
		if b.category == a.category and MedalView.sectionKey(b, districts) == key then
			table.insert(out, b)
		end
	end
	return out
end

-- The first medal in a set not yet earned, or nil when the set is complete.
function MedalView.nextIn(set: { MedalLike }, owned: { [string]: any }?): MedalLike?
	for _, a in set do
		if not isOwned(owned, a.id) then
			return a
		end
	end
	return nil
end

-- The player's best medals: the rarest first, then the newest, then list order. At most `n`.
function MedalView.best(list: { MedalLike }, owned: { [string]: any }?, n: number): { string }
	local index = indexes(list)
	local mine = {}
	for _, a in list do
		if isOwned(owned, a.id) then
			table.insert(mine, a)
		end
	end
	table.sort(mine, function(x, y)
		local rx, ry = MedalView.RARITY_RANK[x.rarity] or 0, MedalView.RARITY_RANK[y.rarity] or 0
		if rx ~= ry then
			return rx > ry
		end
		local ax, ay = atOf(owned, x.id), atOf(owned, y.id)
		if ax ~= ay then
			return ax > ay
		end
		return index[x.id] < index[y.id]
	end)
	local out = {}
	for i = 1, math.min(#mine, n) do
		out[i] = mine[i].id
	end
	return out
end

-- The medals a player picked for their card, cleaned: known ids they own, each once, in their
-- order, at most CARD_MAX. Anything else is dropped. (The server saves only this.)
function MedalView.cleanPicks(ids: unknown, list: { MedalLike }, owned: { [string]: any }?): { string }
	local known = indexes(list)
	local out: { string } = {}
	local seen: { [string]: boolean } = {}
	if type(ids) ~= "table" then
		return out
	end
	for _, id in ids :: { any } do
		if #out >= MedalView.CARD_MAX then
			break
		end
		if type(id) == "string" and known[id] and isOwned(owned, id) and not seen[id] then
			seen[id] = true
			table.insert(out, id)
		end
	end
	return out
end

-- The medals on a player's card: the ones they picked (never padded with others), or, until they
-- pick, their three best.
function MedalView.shown(picks: unknown, list: { MedalLike }, owned: { [string]: any }?): { string }
	local clean = MedalView.cleanPicks(picks, list, owned)
	if #clean > 0 then
		return clean
	end
	return MedalView.best(list, owned, MedalView.CARD_MAX)
end

-- The ids of a card's medals with every unknown id dropped (an old server, or a medal removed).
function MedalView.known(ids: unknown, list: { MedalLike }): { string }
	local known = indexes(list)
	local out = {}
	if type(ids) == "table" then
		for _, id in ids :: { any } do
			if type(id) == "string" and known[id] then
				table.insert(out, id)
			end
		end
	end
	return out
end

-- The metal's name in capitals for a medal's page ("SILVER", "PLATINUM"); `rarities` is Config's
-- RARITIES (each with its `name`).
function MedalView.metalName(a: MedalLike, rarities: { [string]: { name: string } }): string
	local style = rarities[a.rarity]
	return string.upper(if style then style.name else a.rarity)
end

-- The districts' names as a set, from Config/Districts.
function MedalView.districtNames(districts: { [string]: any }): { [string]: boolean }
	local names = {}
	for _, d in districts do
		names[d.name] = true
	end
	return names
end

return MedalView
