--!strict
-- What Shopping shows, worked out from Config/Items (P12.2 step 3): the category blocks at the
-- player's level, how many products each has, what's new, and the words of the new-products banner.
--   * A product shows only once its own level is reached (Items.shopList with the level), so a
--     category with nothing reached has no block. No product's level changes.
--   * New: the server already keeps the unlocks a player hasn't seen, counted by app (Unlocks.badges:
--     furniture under Home, everything else under Shopping). Those are always the latest ones, so
--     the count says from which level on a product is new. Nothing more is saved.
-- Pure Luau: everything comes in, so Lune tests it.

export type Product = {
	id: string,
	name: string,
	category: string,
	price: number,
	available: boolean,
	requires: { level: number? },
	wear: string?,
}
export type Category = { id: string, name: string }
export type Block = { id: string, name: string, count: number, new: boolean }
export type Banner = { level: number, title: string, text: string, item: any, category: string }

local Shelf = {}

Shelf.FURNITURE = "Furniture"

function Shelf.levelOf(item: any): number
	return item.requires.level or 0
end

function Shelf.reached(item: any, level: number): boolean
	return Shelf.levelOf(item) <= level
end

-- (Julie, 2026-12-25: 11 wall paintings) What hangs on a wall has its own tab in Home & Furnishings,
-- so the furniture's list stays short.
function Shelf.isWallArt(item: any): boolean
	return item.category == Shelf.FURNITURE and item.decor == "Wall"
end

Shelf.WALL_ART = "WallArt"
Shelf.HOME_TABS = {
	{ id = "Furniture", name = "Furniture" },
	{ id = Shelf.WALL_ART, name = "Wall art" },
}
export type HomeTab = { id: string, name: string, items: { any }, new: boolean }

-- Home & Furnishings' tabs, each with its products; one with nothing in it isn't there.
function Shelf.homeTabs(items: { any }, fresh: { [string]: boolean }): { HomeTab }
	local out = {}
	for _, tab in Shelf.HOME_TABS do
		local mine, new = {}, false
		for _, item in items do
			if Shelf.isWallArt(item) == (tab.id == Shelf.WALL_ART) then
				table.insert(mine, item)
				new = new or fresh[item.id] == true
			end
		end
		if #mine > 0 then
			table.insert(out, { id = tab.id, name = tab.name, items = mine, new = new })
		end
	end
	return out
end

-- The tab it opens on: the first with something new, else the first.
function Shelf.firstTab(tabs: { HomeTab }): string?
	for _, tab in tabs do
		if tab.new then
			return tab.id
		end
	end
	return tabs[1] and tabs[1].id
end

-- One block for each category with a product (`list(category)`: what it shows at this level), in the
-- catalog's order. `fresh`: the products that are new, by id.
function Shelf.blocks(
	categories: { Category },
	list: (category: string) -> { any },
	fresh: { [string]: boolean }
): { Block }
	local out = {}
	for _, category in categories do
		local items = list(category.id)
		if #items > 0 then
			local new = false
			for _, item in items do
				new = new or fresh[item.id] == true
			end
			table.insert(out, { id = category.id, name = category.name, count = #items, new = new })
		end
	end
	return out
end

-- The level the next category opens at, for a player who has none yet (nil: some are open, or
-- nothing is for sale at any level).
function Shelf.firstLevel(items: { any }, level: number): number?
	local first: number? = nil
	for _, item in items do
		local need = Shelf.levelOf(item)
		if need <= level then
			return nil
		end
		if not first or need < first then
			first = need
		end
	end
	return first
end

-- The lowest level among the latest `count` of `items` (math.huge when none are unseen).
local function from(items: { any }, count: number): number
	if count <= 0 or #items == 0 then
		return math.huge
	end
	local levels = {}
	for _, item in items do
		table.insert(levels, Shelf.levelOf(item))
	end
	table.sort(levels, function(a, b)
		return a > b
	end)
	return levels[math.min(count, #levels)]
end

-- The new products, by id: reached, and among the unlocks the player hasn't seen (`shopping` and
-- `home`: how many of each app's are unseen). `items` are the products on sale now.
function Shelf.unseen(items: { any }, level: number, shopping: number, home: number): { [string]: boolean }
	local mine, furniture = {}, {}
	for _, item in items do
		if item.available and Shelf.reached(item, level) then
			table.insert(if item.category == Shelf.FURNITURE then furniture else mine, item)
		end
	end
	local since = from(mine, shopping)
	local homeSince = math.min(since, from(furniture, home))
	local out: { [string]: boolean } = {}
	for _, item in mine do
		if Shelf.levelOf(item) >= since then
			out[item.id] = true
		end
	end
	for _, item in furniture do
		if Shelf.levelOf(item) >= homeSince then
			out[item.id] = true
		end
	end
	return out
end

-- The kinds of new product, in the banner's words.
local KINDS = {
	{ word = "clothes", categories = { "Clothing" } },
	{ word = "accessories", categories = { "Accessory" } },
	{ word = "tools", categories = { "Equipment" } },
	{ word = "home decor", categories = { "Furniture" } },
}

-- "Clothes, tools and home decor"
local function sentence(words: { string }): string
	local joined = if #words == 1
		then words[1]
		else `{table.concat(words, ", ", 1, #words - 1)} and {words[#words]}`
	return joined:sub(1, 1):upper() .. joined:sub(2)
end

-- Which new product leads the banner: a vehicle, then a top, then the dearest.
local function rank(item: any): number
	return if item.category == "Vehicle" then 2 elseif item.wear == "Shirt" then 1 else 0
end

-- "NEW AT LEVEL 10 · 5 new products · Including the Leather Jacket": what the latest level opened,
-- and the product to picture. `items`: the new products the player can buy now. Nil when there are none.
function Shelf.banner(items: { any }): Banner?
	local level = 0
	for _, item in items do
		level = math.max(level, Shelf.levelOf(item))
	end
	local latest = {}
	local lead: any = nil
	for _, item in items do
		if Shelf.levelOf(item) == level then
			table.insert(latest, item)
			local better = lead == nil or rank(item) > rank(lead)
			if not better and rank(item) == rank(lead) then
				better = item.price > lead.price or (item.price == lead.price and item.id < lead.id)
			end
			if better then
				lead = item
			end
		end
	end
	if not lead then
		return nil
	end
	local words = {}
	for _, kind in KINDS do
		for _, item in latest do
			if table.find(kind.categories, item.category) then
				-- (clothes says it for the accessories too)
				if kind.word ~= "accessories" or words[1] ~= "clothes" then
					table.insert(words, kind.word)
				end
				break
			end
		end
	end
	return {
		level = level,
		title = if #latest == 1 then "1 new product" else `{#latest} new products`,
		text = if #latest == 1
			then lead.name
			elseif rank(lead) < 2 and #words >= 3 then sentence(words)
			else `Including the {lead.name}`,
		item = lead,
		category = if lead.category == "VehicleAccessory" then "Vehicle" else lead.category,
	}
end

-- The header's cash, short enough for its pill: "$1,250", then "$12.3M" from a million on (the
-- Wallet and every purchase show it in full).
function Shelf.shortCash(amount: number, format: (number) -> string): string
	if amount < 1e6 then
		return format(amount)
	end
	local big = amount >= 1e9
	local tenths = math.floor(amount / (if big then 1e9 else 1e6) * 10)
	local letter = if big then "B" else "M"
	return if tenths % 10 == 0 or tenths >= 1000
		then `${tenths // 10}{letter}`
		else `${tenths // 10}.{tenths % 10}{letter}`
end

return Shelf
