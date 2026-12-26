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

-- A piece's full name: with its collection's ("Urban Living Sofa": they share piece names), or a
-- painting's own.
function HomeView.pieceName(item: { [string]: any }): string
	return if item.collection then `{item.brand} {item.name}` else item.name
end

-- Every piece that can go in a place, collection by collection, then the ones in no collection
-- (Julie's paintings, 2026-12-25). `isSpot`: a furniture spot, else a decoration place.
function HomeView.pieces(
	items: { { [string]: any } },
	collections: { { id: string } },
	place: { [string]: any },
	isSpot: boolean
): { any }
	local known: { [string]: boolean } = {}
	local out = {}
	local function add(wanted: (item: { [string]: any }) -> boolean)
		for _, item in items do
			if item.category == "Furniture" and wanted(item) then
				if (isSpot and item.spot == place.id) or (not isSpot and item.decor == place.kind) then
					table.insert(out, item)
				end
			end
		end
	end
	for _, c in collections do
		known[c.id] = true
		add(function(item)
			return item.collection == c.id
		end)
	end
	add(function(item)
		return not (item.collection and known[item.collection])
	end)
	return out
end

-- Where a piece stands now, if that's another of these places ("Over the bed"): it's not in storage,
-- and placing it here moves it. `standing`: what's in a place now, an item id.
function HomeView.elsewhere(
	places: { { [string]: any } },
	standing: (placeId: string) -> string?,
	itemId: string,
	placeId: string
): string?
	for _, place in places do
		if place.id ~= placeId and standing(place.id) == itemId then
			return place.name
		end
	end
	return nil
end

-- The same pieces, the player's own first.
function HomeView.ownFirst(pieces: { any }, owns: (id: string) -> boolean): { any }
	local mine, rest = {}, {}
	for _, item in pieces do
		table.insert(if owns(item.id) then mine else rest, item)
	end
	return table.move(rest, 1, #rest, #mine + 1, mine)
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
		.. "number to furnish it."
end

export type Bounds = { minX: number, maxX: number, minZ: number, maxZ: number }
export type Box = { u: number, v: number, su: number, sv: number }

-- Where a piece at `x`, `z`, `w` by `d`, lies on the plan, as shares of its width and height: its
-- left and top edge (u, v) and its size (su, sv). Kept inside the plan (a wall decoration sits on
-- the wall itself).
function HomeView.planBox(b: Bounds, x: number, z: number, w: number, d: number): Box
	local width, depth = b.maxX - b.minX, b.maxZ - b.minZ
	local su, sv = math.min(1, d / depth), math.min(1, w / width)
	return {
		u = math.clamp((b.maxZ - (z + d / 2)) / depth, 0, 1 - su),
		v = math.clamp((x - w / 2 - b.minX) / width, 0, 1 - sv),
		su = su,
		sv = sv,
	}
end

HomeView.NUMBER = 24 -- a plan number's size in design points

-- (Julie, 2026-12-23: numbers on the floor plan, not names) The middle of each place's number, in
-- the plan's design points, in the order of `boxes`. The smallest places come first and take their
-- own middle; a larger one with something standing on it (the rug, under the coffee table) takes a
-- free corner. No two numbers touch, and none leaves the plan.
function HomeView.planNumbers(boxes: { Box }, wide: number, tall: number): { { x: number, y: number } }
	local size = HomeView.NUMBER
	local r = size / 2
	local order = {}
	for i in boxes do
		table.insert(order, i)
	end
	table.sort(order, function(i, j)
		local a, b = boxes[i].su * boxes[i].sv, boxes[j].su * boxes[j].sv
		if a ~= b then
			return a < b
		end
		return i < j
	end)
	local out: { { x: number, y: number } } = {}
	local done: { number } = {}
	local function inside(x: number, y: number): { x: number, y: number }
		return {
			x = math.clamp(x, r + 1, math.max(r + 1, wide - r - 1)),
			y = math.clamp(y, r + 1, math.max(r + 1, tall - r - 1)),
		}
	end
	local function free(p: { x: number, y: number }): boolean
		for _, j in done do
			local q = out[j]
			if (p.x - q.x) ^ 2 + (p.y - q.y) ^ 2 < (size + 1) ^ 2 then
				return false
			end
		end
		return true
	end
	-- on a smaller place that stands on this one
	local function covered(p: { x: number, y: number }): boolean
		for _, j in done do
			local b = boxes[j]
			if
				p.x > b.u * wide
				and p.x < (b.u + b.su) * wide
				and p.y > b.v * tall
				and p.y < (b.v + b.sv) * tall
			then
				return true
			end
		end
		return false
	end
	for _, i in order do
		local b = boxes[i]
		local left, top = b.u * wide, b.v * tall
		local right, bottom = left + b.su * wide, top + b.sv * tall
		local middle = inside((left + right) / 2, (top + bottom) / 2)
		local tries = {
			middle,
			inside(left + r + 2, bottom - r - 2),
			inside(right - r - 2, bottom - r - 2),
			inside(left + r + 2, top + r + 2),
			inside(right - r - 2, top + r + 2),
		}
		-- then around it, further and further out
		for ring = 1, 8 do
			for turn = 0, 7 do
				local angle = turn * math.pi / 4
				local reach = ring * r
				table.insert(
					tries,
					inside(middle.x + math.cos(angle) * reach, middle.y + math.sin(angle) * reach)
				)
			end
		end
		local pick: { x: number, y: number }? = nil
		for _, p in tries do
			if free(p) and not covered(p) then
				pick = p
				break
			end
		end
		if not pick then
			for _, p in tries do
				if free(p) then
					pick = p
					break
				end
			end
		end
		out[i] = pick or middle
		table.insert(done, i)
	end
	return out
end

-- The floor plan's height in the phone's design points, for a room `width` across and `depth` long
-- (its long side lies across the plan). `shown` is the plan's measured width on the screen, which
-- has the phone's zoom in it; a height is set before the zoom, so the zoom comes out first.
function HomeView.planHeight(width: number, depth: number, shown: number, zoom: number): number
	if depth <= 0 or zoom <= 0 then
		return 0
	end
	return math.floor(shown / zoom * width / depth + 0.5)
end

HomeView.NAMES = 156 -- the names beside the plan: at least how wide, and how tall each one is
HomeView.NAME = 33

export type PlanLayout = { wide: number, tall: number, high: number, beside: boolean, down: number }

-- How the plan lies on its card, in design points: `room` is the card's width inside, `window` the
-- list's height (0: not known) and `places` how many numbers there are. Right across the card, with
-- the list below, unless that would be taller than the screen (the bigger sideways phone): then the
-- whole plan fits the screen, with the numbered names beside it, `down` to a column. `high` is what
-- the two take.
function HomeView.planLayout(
	width: number,
	depth: number,
	room: number,
	window: number,
	places: number
): PlanLayout
	local down = if places > 5 then math.ceil(places / 2) else places
	local tall = HomeView.planHeight(width, depth, room, 1)
	local most = window - 48 -- the card's edge and its heading
	local wide = room - HomeView.NAMES - 10
	if window <= 0 or tall <= most or wide < 150 then
		return { wide = room, tall = tall, high = tall, beside = false, down = down }
	end
	wide = math.floor(math.min(wide, most * depth / width))
	tall = HomeView.planHeight(width, depth, wide, 1)
	return {
		wide = wide,
		tall = tall,
		high = math.max(tall, down * (HomeView.NAME + 2) - 2),
		beside = true,
		down = down,
	}
end

-- The note after previewing a piece away from home.
function HomeView.previewAway(home: HomeLike): string
	return `Previewing in {string.lower(home.name)} for a minute: head home to see it`
end

export type Area = { x: number, y: number, w: number, h: number }

-- (2026-12-23) Where the name of one of the home's own pieces goes: the part of the piece (`at`, in
-- the plan's design points) that no place or number (`others`) covers, picked so the name can be
-- written largest, then the roomiest. `letters` is how long the name is. nil when it's all covered.
function HomeView.planLabel(at: Area, letters: number, others: { Area }): Area?
	local function size(p: Area): number
		return math.min(p.h, p.w / (math.max(letters, 1) * 0.6), 12)
	end
	local function better(p: Area, q: Area): boolean
		local a, b = size(p), size(q)
		return if a ~= b then a > b else p.w * p.h > q.w * q.h
	end
	local left: Area? = at
	for _, o in others do
		local p = left
		if not p then
			break
		end
		local over = math.min(p.x + p.w, o.x + o.w) - math.max(p.x, o.x)
		local down = math.min(p.y + p.h, o.y + o.h) - math.max(p.y, o.y)
		if over > 1 and down > 1 then
			local best: Area? = nil
			for _, part in
				{
					{ x = p.x, y = o.y + o.h, w = p.w, h = p.y + p.h - o.y - o.h }, -- under it
					{ x = p.x, y = p.y, w = p.w, h = o.y - p.y }, -- over it
					{ x = p.x, y = p.y, w = o.x - p.x, h = p.h }, -- left of it
					{ x = o.x + o.w, y = p.y, w = p.x + p.w - o.x - o.w, h = p.h }, -- right of it
				} :: { Area }
			do
				if part.w > 0 and part.h > 0 and (not best or better(part, best)) then
					best = part
				end
			end
			left = best
		end
	end
	return left
end

return HomeView
