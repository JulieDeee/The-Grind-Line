--!strict
-- Owning, buying and choosing items, on a player's saved data. InventoryService calls these
-- inside one PlayerDataService.update, so a purchase's checks, the payment and the ownership
-- happen together or not at all.
-- No requires and no Roblox APIs (items come in as arguments), so it can be unit-tested with Lune.
--
-- Saved shape (Template.Inventory):
--   Items       = { [itemId] = { boughtAt, price } }  owned items (free Standard ones aren't listed)
--   Equipped    = { [slot] = itemId }                 the tool used for that slot on every job
--   JobEquipped = { [jobId] = { [slot] = itemId } }   a different choice for one job (optional)

export type Owned = { boughtAt: number, price: number, migrated: boolean? }

export type ItemLike = {
	id: string,
	slot: string,
	price: number,
	jobs: { string },
	available: boolean,
	currency: string?, -- "Robux": bought through Roblox, never with cash
	category: string?, -- Furniture, Clothing, Accessory: cosmetic, never a tool in use (Milestone 7)
	needs: string?, -- another item that must be owned first (Milestone 7A)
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

-- Checks a purchase without changing anything. requirementsMet comes from Items.requirementsMet.
function Inventory.canBuy(data: any, item: ItemLike?, requirementsMet: boolean): (boolean, string?)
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
	if Inventory.owns(data, item) then
		return false, Inventory.REASONS.Owned
	end
	if not requirementsMet then
		return false, Inventory.REASONS.Requirements
	end
	if item.needs and inv(data).Items[item.needs] == nil then
		return false, Inventory.REASONS.Needs
	end
	-- Written as "not >=" so a broken (NaN) balance is refused too.
	if type(data.Cash) ~= "number" or not (data.Cash >= item.price) then
		return false, Inventory.REASONS.Funds
	end
	return true, nil
end

-- Buys: takes the price, records the item and starts using it for its slot on every job it helps
-- (clearing any per-job choice of another tool in that slot). Changes nothing if refused.
function Inventory.buy(data: any, item: ItemLike?, requirementsMet: boolean, now: number): (boolean, string?)
	local ok, reason = Inventory.canBuy(data, item, requirementsMet)
	if not ok or not item then
		return false, reason
	end
	data.Cash -= item.price
	local inventory = inv(data)
	inventory.Items[item.id] = { boughtAt = now, price = item.price }
	if Inventory.isCosmetic(item) or Inventory.isFitted(item) then
		return true, nil
	end
	inventory.Equipped[item.slot] = item.id
	for _, jobId in item.jobs do
		local choice = inventory.JobEquipped[jobId]
		if choice then
			choice[item.slot] = nil
			if next(choice) == nil then
				inventory.JobEquipped[jobId] = nil
			end
		end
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
		if item.needs and inv(data).Items[item.needs] == nil and not buying[item.needs] then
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

-- Chooses an owned item for its slot: on every job (jobId nil: any one-job choice for that slot is
-- dropped, so it really is every job), or on one job it helps.
function Inventory.select(data: any, item: ItemLike?, jobId: string?): (boolean, string?)
	if not item then
		return false, Inventory.REASONS.Unknown
	end
	if not Inventory.owns(data, item) then
		return false, Inventory.REASONS.NotOwned
	end
	if Inventory.isCosmetic(item) or Inventory.isFitted(item) then
		return false, Inventory.REASONS.WrongJob -- not a tool (placed in Home, fitted in the Garage)
	end
	local inventory = inv(data)
	if jobId == nil then
		inventory.Equipped[item.slot] = item.id
		for jobId2, choice in inventory.JobEquipped do
			if choice[item.slot] ~= nil then
				choice[item.slot] = nil
				if next(choice) == nil then
					inventory.JobEquipped[jobId2] = nil
				end
			end
		end
		return true, nil
	end
	if not table.find(item.jobs, jobId) then
		return false, Inventory.REASONS.WrongJob
	end
	local choice = inventory.JobEquipped[jobId]
	if not choice then
		choice = {}
		inventory.JobEquipped[jobId] = choice
	end
	choice[item.slot] = item.id
	return true, nil
end

-- The item id in use for a slot (on a job, if given): the job's own choice, else the slot's,
-- else the free Standard one (standardId; nil when the slot has none). A choice of something no
-- longer owned or unknown is skipped.
function Inventory.equipped(
	data: any,
	slot: string,
	jobId: string?,
	lookup: Lookup,
	standardId: string?
): string?
	local inventory = inv(data)
	local function usable(id: unknown): boolean
		if type(id) ~= "string" then
			return false
		end
		local item = lookup(id)
		return item ~= nil and item.slot == slot and Inventory.owns(data, item)
	end
	if jobId then
		local choice = inventory.JobEquipped[jobId]
		if choice and usable(choice[slot]) then
			return choice[slot]
		end
	end
	if usable(inventory.Equipped[slot]) then
		return inventory.Equipped[slot]
	end
	return standardId
end

return Inventory
