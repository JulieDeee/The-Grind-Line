--!strict
-- A home's saved furniture layout (Milestone 7.1; Config/Lifestyle): which piece stands in each spot
-- and which decoration is in each decoration place. Saved by home (Homes.Layouts[homeId]), so a
-- later private home reads the same layout (`carry`), and nothing bought is lost or bought again.
--
-- Only owned pieces can be placed; putting a piece away keeps it owned. Each copy owned stands in one
-- place at a time. (Home buying, 2026-12-27: across every home, which Data/HomeSave keeps; this module
-- works on one home's layout.)
--
-- A furniture spot takes its `kind` of piece, a decoration place its `kind`: "Living.Sofa" takes a Sofa.
-- The studio's spots have no kind; there the id is the kind.
--
-- Pure Luau with no requires: homes and items come in as arguments, so Lune can test it.

export type Layout = { Spots: { [string]: string }, Decor: { [string]: string } }

local HomeLayout = {}

function HomeLayout.empty(): Layout
	return { Spots = {}, Decor = {} }
end

-- (2026-12-27, before homes are sold: docs/world/HOME_BUYING_SAVE_AND_STEPS.md) The home this server
-- shows a player whose saved home is `current`, and whether to leave the save as it is. A home this
-- server doesn't know is one bought on a newer version: the player sees the first home (the studio)
-- here, and the save still says where they live. Only a save with no home at all gets the first one.
function HomeLayout.shown(current: unknown, getHome: (id: unknown) -> any, firstId: string): (any, boolean)
	local keep = type(current) == "string" and current ~= ""
	return getHome(current) or getHome(firstId), keep
end

local function spotOf(home: any, id: string): any
	for _, s in home.spots do
		if s.id == id then
			return s
		end
	end
	return nil
end

-- What a furniture spot takes.
function HomeLayout.kindOf(spot: any): string
	return spot.kind or spot.id
end

local function decorOf(home: any, id: string): any
	for _, d in home.decor do
		if d.id == id then
			return d
		end
	end
	return nil
end

-- Can this item go in this place? Returns ok, and why not:
-- "NotFurniture", "NoPlace", "WrongPlace", "NotOwned".
function HomeLayout.canPlace(home: any, item: any, placeId: string, owns: boolean): (boolean, string?)
	if type(item) ~= "table" or item.category ~= "Furniture" then
		return false, "NotFurniture"
	end
	local spot = spotOf(home, placeId)
	local place = decorOf(home, placeId)
	if not spot and not place then
		return false, "NoPlace"
	end
	if spot and item.spot ~= HomeLayout.kindOf(spot) then
		return false, "WrongPlace"
	end
	if place and item.decor ~= place.kind then
		return false, "WrongPlace"
	end
	if not owns then
		return false, "NotOwned"
	end
	return true, nil
end

-- How many copies of a piece stand in this layout.
function HomeLayout.count(layout: Layout, itemId: string): number
	local n = 0
	for _, part in { layout.Spots, layout.Decor } do
		for _, v in part do
			n += if v == itemId then 1 else 0
		end
	end
	return n
end

-- Takes one copy of a piece out of where it stands in this layout (the first by its place's id).
function HomeLayout.lift(layout: Layout, itemId: string): boolean
	for _, part in { layout.Spots, layout.Decor } do
		local first: string? = nil
		for k, v in part do
			if v == itemId and (first == nil or k < first) then
				first = k
			end
		end
		if first then
			part[first] = nil
			return true
		end
	end
	return false
end

-- Puts a piece in a place (whatever stood there goes back to storage, still owned). `spare`: a copy
-- that stands nowhere is put there; without it, the one standing in this home moves. Returns ok, why.
function HomeLayout.place(
	layout: Layout,
	home: any,
	item: any,
	placeId: string,
	owns: boolean,
	spare: boolean?
): (boolean, string?)
	local ok, why = HomeLayout.canPlace(home, item, placeId, owns)
	if not ok then
		return false, why
	end
	if not spare then
		HomeLayout.lift(layout, item.id)
	end
	if spotOf(home, placeId) then
		layout.Spots[placeId] = item.id
	else
		layout.Decor[placeId] = item.id
	end
	return true, nil
end

-- Clears a place; the piece stays owned.
function HomeLayout.remove(layout: Layout, placeId: string): string?
	local was = layout.Spots[placeId] or layout.Decor[placeId]
	layout.Spots[placeId] = nil
	layout.Decor[placeId] = nil
	return was
end

-- The places in a home that take this piece, in the home's order (the living room first).
function HomeLayout.placesFor(home: any, item: any): { string }
	local out = {}
	if type(item) ~= "table" then
		return out
	end
	for _, spot in if item.spot then home.spots else home.decor do
		local kind = if item.spot then HomeLayout.kindOf(spot) else spot.kind
		if kind == (item.spot or item.decor) then
			table.insert(out, spot.id)
		end
	end
	return out
end

-- The first of them with nothing in it.
function HomeLayout.firstFree(layout: Layout, home: any, item: any): string?
	for _, placeId in HomeLayout.placesFor(home, item) do
		if not (layout.Spots[placeId] or layout.Decor[placeId]) then
			return placeId
		end
	end
	return nil
end

-- The pieces standing in a home, in the home's order: furniture first, then decorations.
function HomeLayout.pieces(layout: Layout, home: any): { string }
	local out = {}
	for _, spot in home.spots do
		table.insert(out, layout.Spots[spot.id])
	end
	for _, place in home.decor do
		table.insert(out, layout.Decor[place.id])
	end
	return out
end

-- Brings pieces into a home, in the order given: each to the first free place of its kind in `into`,
-- which is changed. Returns, for each of `itemIds`, whether it found a place.
function HomeLayout.carry(itemIds: { string }, into: Layout, home: any, getItem: (string) -> any): { boolean }
	local placed = {}
	for i, itemId in itemIds do
		local item = getItem(itemId)
		local placeId = HomeLayout.firstFree(into, home, item)
		placed[i] = placeId ~= nil and HomeLayout.place(into, home, item, placeId, true, true)
	end
	return placed
end

-- A saved layout as it should be for this home: places that exist, items that fit them and are
-- owned, each piece in one place only. (Home buying) `copies`: how many of a piece are owned, if not
-- just one, and `used`: how many already stand in the homes before this one, which it adds to.
function HomeLayout.clean(
	raw: unknown,
	home: any,
	getItem: (string) -> any,
	owns: (string) -> boolean,
	copies: ((string) -> number)?,
	used: { [string]: number }?
): Layout
	local out = HomeLayout.empty()
	if type(raw) ~= "table" then
		return out
	end
	local r = raw :: any
	local count: { [string]: number } = used or {}
	for _, part in { "Spots", "Decor" } do
		if type(r[part]) == "table" then
			local keys = {}
			for k in r[part] do
				if type(k) == "string" then
					table.insert(keys, k)
				end
			end
			table.sort(keys)
			for _, placeId in keys do
				local itemId = r[part][placeId]
				local most = if copies and type(itemId) == "string" then copies(itemId) else 1
				if type(itemId) == "string" and (count[itemId] or 0) < most then
					local item = getItem(itemId)
					if item and HomeLayout.canPlace(home, item, placeId, owns(itemId)) then
						local isSpot = spotOf(home, placeId) ~= nil
						if (part == "Spots") == isSpot then
							out[part][placeId] = itemId
							count[itemId] = (count[itemId] or 0) + 1
						end
					end
				end
			end
		end
	end
	return out
end

return HomeLayout
