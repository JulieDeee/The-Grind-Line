--!strict
-- What the Home app says about homes, worked out from Config/Lifestyle (Levels 11–30, L6;
-- docs/gameplay/PHONE_LEVEL_11_30_DATA.md), so a new home needs no phone change:
--   * (D4) each home's type and district (`homeType`, `district`), shown on its card; without
--     them a home is a "Studio" in the first district, as before;
--   * the player's own homes: the first home and the one they live in. Any other home in the list
--     isn't theirs, so it's never shown as theirs;
--   * (Julie, 2026-12-19) a home with an approved level (`level`, as Lifestyle's bought things
--     have; the name is provisional until Julie approves the housing plan) that the player doesn't
--     have shows as a locked card, "🔒 Level N", never with a price or a Buy button. Without a
--     level nothing shows: buying and moving are Residential Development's feature, with its own
--     approval, and "More homes" keeps its words until then.
--   * the lines that named the studio ("the studio's own furniture") name the home's own type.
-- With today's one home every line reads exactly as it did before.
--
-- Pure Luau with no requires: the app passes the config in, so Lune tests any homes and levels.

local HomeView = {}

export type SpotLike = { id: string, replaces: string? }
export type HomeLike = {
	id: string,
	name: string,
	address: string?,
	homeType: string?,
	district: string?,
	level: number?,
	spots: { SpotLike }?,
}

-- "Studio", "Apartment", "Townhome" or "House" (without a type: "Studio", as before).
function HomeView.typeName(home: HomeLike): string
	return if type(home.homeType) == "string" and home.homeType ~= "" then home.homeType else "Studio"
end

-- The home's district, or `default` (Districts.HOME, the first district) without one.
function HomeView.districtName(home: HomeLike, default: string): string
	return if type(home.district) == "string" and home.district ~= "" then home.district else default
end

-- The card's pills: the type, and the district.
function HomeView.labels(home: HomeLike, default: string): { string }
	return { HomeView.typeName(home), HomeView.districtName(home, default) }
end

-- Is it a home in a shared building (a studio or an apartment), where each player sees only their
-- own furniture? A townhouse or a house is a home of one's own.
function HomeView.shared(home: HomeLike): boolean
	local t = HomeView.typeName(home)
	return t == "Studio" or t == "Apartment"
end

-- The player's own homes, in order: the first home (everyone has it), then the one they live in
-- now if it's another. Ids that aren't in `homes` are left out.
function HomeView.owned(homes: { [string]: HomeLike }, firstId: string, currentId: string?): { HomeLike }
	local out: { HomeLike } = {}
	if homes[firstId] then
		table.insert(out, homes[firstId])
	end
	if type(currentId) == "string" and currentId ~= firstId and homes[currentId] then
		table.insert(out, homes[currentId])
	end
	return out
end

export type Upcoming = { home: HomeLike, level: number, reached: boolean }

-- The homes that aren't the player's but have an approved level, by level, then name.
function HomeView.upcoming(
	homes: { [string]: HomeLike },
	ownedList: { HomeLike },
	level: number
): { Upcoming }
	local mine: { [string]: boolean } = {}
	for _, h in ownedList do
		mine[h.id] = true
	end
	local out: { Upcoming } = {}
	for id, h in homes do
		local need = h.level
		if not mine[id] and type(need) == "number" then
			table.insert(out, { home = h, level = need, reached = level >= need })
		end
	end
	table.sort(out, function(a, b)
		if a.level ~= b.level then
			return a.level < b.level
		end
		return a.home.name < b.home.name
	end)
	return out
end

-- A coming home's pill: "🔒 Level 14", or "Coming soon" once the level is reached but buying isn't
-- there yet.
function HomeView.upcomingText(u: Upcoming): string
	return if u.reached then "Coming soon" else `🔒 Level {u.level}`
end

-- "bed and rug", "bed, desk and rug": the home's own pieces that its spots stand in for.
local function joined(words: { string }): string
	if #words <= 1 then
		return words[1] or ""
	end
	return `{table.concat(words, ", ", 1, #words - 1)} and {words[#words]}`
end

-- The Restore card's line: what's put away and what comes back.
function HomeView.restoreText(home: HomeLike): string
	local pieces = {}
	for _, s in home.spots or {} do
		if type(s.replaces) == "string" then
			table.insert(pieces, string.lower(s.replaces))
		end
	end
	local own = string.lower(HomeView.typeName(home))
	if #pieces == 0 then
		return "Puts every piece away (you keep them all)."
	end
	return `Puts every piece away (you keep them all) and brings back the {own}'s own {joined(pieces)}.`
end

-- The floor plan's key.
function HomeView.planKey(home: HomeLike): string
	return `Gold: the front door. Grey: the {string.lower(HomeView.typeName(home))}'s own furniture. Tap a `
		.. "place to furnish it."
end

-- The note after previewing a piece away from home.
function HomeView.previewAway(home: HomeLike): string
	return `Previewing in {string.lower(home.name)} for a minute: head home to see it`
end

return HomeView
