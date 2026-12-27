--!strict
-- A home's saved furniture layout (Milestone 7.1; Config/Lifestyle): which piece stands in each spot
-- and which decoration is in each decoration place. Saved by home (Homes.Layouts[homeId]), so a
-- later private home reads the same layout (`carry`), and nothing bought is lost or bought again.
--
-- Only owned pieces can be placed; putting a piece away keeps it owned. A piece stands in one place
-- at a time per home.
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
	if spot and item.spot ~= spot.id then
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

-- Takes a piece out of wherever it stands in this layout.
local function lift(layout: Layout, itemId: string)
	for k, v in layout.Spots do
		if v == itemId then
			layout.Spots[k] = nil
		end
	end
	for k, v in layout.Decor do
		if v == itemId then
			layout.Decor[k] = nil
		end
	end
end

-- Puts a piece in a place (whatever stood there goes back to storage, still owned). Returns ok, why.
function HomeLayout.place(
	layout: Layout,
	home: any,
	item: any,
	placeId: string,
	owns: boolean
): (boolean, string?)
	local ok, why = HomeLayout.canPlace(home, item, placeId, owns)
	if not ok then
		return false, why
	end
	lift(layout, item.id)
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

-- The layout for another home: each piece goes to the spot with the same id, each decoration to the
-- first free place of its kind. Returns the new layout and the pieces that didn't fit (still owned,
-- in storage).
function HomeLayout.carry(layout: Layout, toHome: any, getItem: (string) -> any): (Layout, { string })
	local out = HomeLayout.empty()
	local left: { string } = {}
	local spotIds = {}
	for spotId in layout.Spots do
		table.insert(spotIds, spotId)
	end
	table.sort(spotIds)
	for _, spotId in spotIds do
		local itemId = layout.Spots[spotId]
		if spotOf(toHome, spotId) then
			out.Spots[spotId] = itemId
		else
			table.insert(left, itemId)
		end
	end
	local placeIds = {}
	for placeId in layout.Decor do
		table.insert(placeIds, placeId)
	end
	table.sort(placeIds)
	for _, placeId in placeIds do
		local itemId = layout.Decor[placeId]
		local item = getItem(itemId)
		local put = false
		if item then
			local sameId = decorOf(toHome, placeId)
			if sameId and sameId.kind == item.decor and not out.Decor[placeId] then
				out.Decor[placeId] = itemId
				put = true
			else
				for _, d in toHome.decor do
					if d.kind == item.decor and not out.Decor[d.id] then
						out.Decor[d.id] = itemId
						put = true
						break
					end
				end
			end
		end
		if not put then
			table.insert(left, itemId)
		end
	end
	return out, left
end

-- A saved layout as it should be for this home: places that exist, items that fit them and are
-- owned, each piece in one place only.
function HomeLayout.clean(
	raw: unknown,
	home: any,
	getItem: (string) -> any,
	owns: (string) -> boolean
): Layout
	local out = HomeLayout.empty()
	if type(raw) ~= "table" then
		return out
	end
	local r = raw :: any
	local used: { [string]: boolean } = {}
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
				if type(itemId) == "string" and not used[itemId] then
					local item = getItem(itemId)
					if item and HomeLayout.canPlace(home, item, placeId, owns(itemId)) then
						local isSpot = spotOf(home, placeId) ~= nil
						if (part == "Spots") == isSpot then
							out[part][placeId] = itemId
							used[itemId] = true
						end
					end
				end
			end
		end
	end
	return out
end

return HomeLayout
