--!strict
-- Owning, buying and choosing items, on a player's saved data. InventoryService calls these
-- inside one PlayerDataService.update, so a purchase's checks, the payment and the ownership
-- happen together or not at all.
-- No requires and no Roblox APIs (items come in as arguments), so it can be unit-tested with Lune.
--
-- Saved shape (Template.Inventory):
--   Items       = { [itemId] = { boughtAt, price } }  owned items (free Standard ones aren't listed);
--                 a piece of furniture bought more than once has `count` (home buying, 2026-12-27)
--   Equipped    = { [slot] = itemId }                 the tool used for that slot on every job
--   JobEquipped = { [jobId] = { [slot] = itemId } }   a different choice for one job, in saves from
--                 before 2026-12-24 (Julie: "could we get rid of this and just on / off for all
--                 jobs"). Always there, and empty once `settle` has made one choice of them

export type Owned = { boughtAt: number, price: number, migrated: boolean?, count: number? }

export type ItemLike = {
	id: string,
	slot: string,
	price: number,
	jobs: { string },
	available: boolean,
	currency: string?, -- "Robux": bought through Roblox, never with cash
	category: string?, -- Furniture, Clothing, Accessory: cosmetic, never a tool in use (Milestone 7)
	needs: string?, -- another item that must be owned first (Milestone 7A)
	orNeeds: { string }?, -- or any one of these (2026-12-25: the basket goes on either bicycle)
	tier: number?, -- 1 Standard, 2 Pro, 3 Commercial (Config/Items)
}

export type Lookup = (id: string) -> ItemLike?

local Inventory = {}

local COSMETIC = { Furniture = true, Clothing = true, Accessory = true }

-- Cosmetic items aren't tools: they're never "in use" for a slot or a job. Where furniture stands is
-- the home layout (Data Homes, Util/HomeLayout); what's worn is the outfit (Data Wardrobe, Util/Outfit).
function Inventory.isCosmetic(item: ItemLike): boolean
	return item.category ~= nil and COSMETIC[item.category] == true
end

-- Vehicle accessories (Milestone 7A) aren't tools either: they're fitted to a vehicle in the Garage
-- (Inventory.VehicleFit, Util/Cargo), never "in use" for a job.
function Inventory.isFitted(item: ItemLike): boolean
	return item.category == "VehicleAccessory"
end

-- Why a purchase or a choice was refused. The client shows its own text for each.
Inventory.REASONS = {
	Unknown = "Unknown", -- no such item
	NotForSale = "NotForSale",
	Owned = "Owned",
	Requirements = "Requirements",
	Funds = "Funds",
	NotOwned = "NotOwned",
	WrongJob = "WrongJob",
	Needs = "Needs", -- another item must be owned first
	Changed = "Changed", -- they own another number of these than the page showed
}

local function inv(data: any): any
	return data.Inventory
end

function Inventory.owns(data: any, item: ItemLike): boolean
	if item.price == 0 and (item :: any).grant == nil then
		return true -- Standard: free for everyone (a given piece is owned only once given)
	end
	return inv(data).Items[item.id] ~= nil
end

-- How many of an item they own (home buying, 2026-12-27: a second sofa furnishes a second home).
function Inventory.copies(data: any, itemId: string): number
	local owned = inv(data).Items[itemId]
	if owned == nil then
		return 0
	end
	local count = if type(owned) == "table" then owned.count else nil
	return if type(count) == "number" and count >= 1 and count < math.huge then math.floor(count) else 1
end

-- Is the item this one goes on owned, or being bought with it (`buying`)? (Items.needsMet is the
-- screens' copy.)
function Inventory.hasNeeds(data: any, item: ItemLike, buying: { [string]: boolean }?): boolean
	local function have(id: string): boolean
		return inv(data).Items[id] ~= nil or (buying ~= nil and buying[id] == true)
	end
	if item.needs == nil or have(item.needs) then
		return true
	end
	for _, id in item.orNeeds or {} do
		if have(id) then
			return true
		end
	end
	return false
end

-- What it goes on, in words: Shopping's own (the client's ShopApps.needsWords). "Needs either bicycle"
-- once the other one is on sale at the player's `level` (the Road Bike, Level 13), else its first need
-- by name. `get` is Items.get.
function Inventory.needsWords(item: ItemLike, level: number, get: (id: unknown) -> any): string
	for _, id in item.orNeeds or {} do
		local other = get(id)
		if other and other.available and ((other.requires and other.requires.level) or 0) <= level then
			return "Needs either bicycle"
		end
	end
	local needed = get(item.needs)
	return `Needs the {if needed then needed.name else item.needs}`
end

-- Checks a purchase without changing anything. requirementsMet comes from Items.requirementsMet.
-- `have`: how many the page showed as owned. With it, furniture can be bought again; a second tap shows an
-- old number and is refused, so it never buys a third.
function Inventory.canBuy(
	data: any,
	item: ItemLike?,
	requirementsMet: boolean,
	have: number?
): (boolean, string?)
	if not item then
		return false, Inventory.REASONS.Unknown
	end
	if (item :: any).grant ~= nil then
		return false, Inventory.REASONS.NotForSale -- given, never sold (the level 10 cap)
	end
	if item.price <= 0 or item.price ~= math.floor(item.price) then
		return false, Inventory.REASONS.Owned -- free items are already everyone's
	end
	if not item.available or item.currency == "Robux" then
		return false, Inventory.REASONS.NotForSale
	end
	if have ~= nil and item.category == "Furniture" then
		if have ~= Inventory.copies(data, item.id) then
			return false, Inventory.REASONS.Changed
		end
	elseif Inventory.owns(data, item) then
		return false, Inventory.REASONS.Owned
	end
	if not requirementsMet then
		return false, Inventory.REASONS.Requirements
	end
	if not Inventory.hasNeeds(data, item) then
		return false, Inventory.REASONS.Needs
	end
	-- Written as "not >=" so a broken (NaN) balance is refused too.
	if type(data.Cash) ~= "number" or not (data.Cash >= item.price) then
		return false, Inventory.REASONS.Funds
	end
	return true, nil
end

-- Buys: takes the price, records the item and starts using it for its slot on every job it helps.
-- (Executive Development, 2026-12-24) Unless a better tool of the slot is in use: that one stays (the
-- Commercial washer, when the Pro is bought after it). Tools only: a vehicle bought is used, as
-- before. `lookup` finds the tool in use. Changes nothing if refused.
function Inventory.buy(
	data: any,
	item: ItemLike?,
	requirementsMet: boolean,
	now: number,
	lookup: Lookup?,
	have: number?
): (boolean, string?)
	local ok, reason = Inventory.canBuy(data, item, requirementsMet, have)
	if not ok or not item then
		return false, reason
	end
	data.Cash -= item.price
	local inventory = inv(data)
	local copies = Inventory.copies(data, item.id)
	if copies > 0 then
		inventory.Items[item.id].count = copies + 1 -- another of a piece they have: its first price stays
	else
		inventory.Items[item.id] = { boughtAt = now, price = item.price }
	end
	if Inventory.isCosmetic(item) or Inventory.isFitted(item) then
		return true, nil
	end
	local isTool = item.category == nil or item.category == "Equipment"
	local using = isTool and lookup and Inventory.equipped(data, item.slot, lookup, nil)
	local current = lookup and using and lookup(using)
	if not (current and (current.tier or 0) > (item.tier or 0)) then
		inventory.Equipped[item.slot] = item.id
	end
	return true, nil
end

-- Buys a bundle (Milestone 7A): every one of `items` the player doesn't own yet, at their own
-- prices, in one payment. Nothing is bought twice: owned items are skipped (a basket owner pays
-- only for the rack). `met(item)` says whether its requirements are met. All or nothing. Returns
-- ok, the reason, the items bought and the total paid.
function Inventory.buyBundle(
	data: any,
	items: { ItemLike },
	met: (item: ItemLike) -> boolean,
	now: number
): (boolean, string?, { ItemLike }, number)
	local missing: { ItemLike } = {}
	local buying: { [string]: boolean } = {}
	for _, item in items do
		if not Inventory.owns(data, item) then
			table.insert(missing, item)
			buying[item.id] = true
		end
	end
	if #items == 0 then
		return false, Inventory.REASONS.Unknown, {}, 0
	elseif #missing == 0 then
		return false, Inventory.REASONS.Owned, {}, 0
	end
	local total = 0
	for _, item in missing do
		if (item :: any).grant ~= nil or not item.available or item.currency == "Robux" then
			return false, Inventory.REASONS.NotForSale, {}, 0
		end
		if item.price <= 0 or item.price ~= math.floor(item.price) then
			return false, Inventory.REASONS.NotForSale, {}, 0
		end
		if not met(item) then
			return false, Inventory.REASONS.Requirements, {}, 0
		end
		if not Inventory.hasNeeds(data, item, buying) then
			return false, Inventory.REASONS.Needs, {}, 0
		end
		total += item.price
	end
	if type(data.Cash) ~= "number" or not (data.Cash >= total) then
		return false, Inventory.REASONS.Funds, {}, total
	end
	data.Cash -= total
	for _, item in missing do
		inv(data).Items[item.id] = { boughtAt = now, price = item.price }
	end
	return true, nil, missing, total
end

-- Chooses an owned item for its slot, on every job it helps (Julie, 2026-12-24: one on/off a tool).
function Inventory.select(data: any, item: ItemLike?): (boolean, string?)
	if not item then
		return false, Inventory.REASONS.Unknown
	end
	if not Inventory.owns(data, item) then
		return false, Inventory.REASONS.NotOwned
	end
	if Inventory.isCosmetic(item) or Inventory.isFitted(item) then
		return false, Inventory.REASONS.WrongJob -- not a tool (placed in Home, fitted in the Garage)
	end
	inv(data).Equipped[item.slot] = item.id
	return true, nil
end

-- The item id in use for a slot, on every job: the player's choice, else the free Standard one
-- (standardId; nil when the slot has none). A choice of something no longer owned or unknown is
-- skipped.
function Inventory.equipped(data: any, slot: string, lookup: Lookup, standardId: string?): string?
	local id = inv(data).Equipped[slot]
	local item = if type(id) == "string" then lookup(id) else nil
	if item and item.slot == slot and Inventory.owns(data, item) then
		return id
	end
	return standardId
end

-- (Executive Development, 2026-12-24) A save from when a tool could be chosen job by job: a slot's
-- choices become one, the best tool the player was using on any job. A slot with no by-job choice
-- stays as it is. Run when the save loads; once done, there's nothing left to settle. True if it
-- changed anything.
function Inventory.settle(data: any, lookup: Lookup): boolean
	local inventory = inv(data)
	local best: { [string]: ItemLike } = {}
	local any = false
	for _, choice in inventory.JobEquipped do
		any = true
		if type(choice) ~= "table" then
			continue
		end
		for slot, id in choice do
			local item = if type(id) == "string" then lookup(id) else nil
			if item and item.slot == slot and Inventory.owns(data, item) then
				local now = best[slot]
				if not now or (item.tier or 0) > (now.tier or 0) then
					best[slot] = item
				end
			end
		end
	end
	for slot, item in best do
		local id = Inventory.equipped(data, slot, lookup, nil)
		local current = id and lookup(id)
		if not current or (item.tier or 0) > (current.tier or 0) then
			inventory.Equipped[slot] = item.id
		end
	end
	table.clear(inventory.JobEquipped)
	return any
end

return Inventory
