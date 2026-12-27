-- Owned items and the tools each job uses (Milestone 5; docs/gameplay/MILESTONE_5_PLAN.md).
--
-- Purchases are decided here, never on the client: the client sends only an item id. Price,
-- level, availability and ownership come from Config/Items and the saved data. The checks, the
-- payment, the new item, the choice of tool and the Bank entry all happen inside one
-- PlayerDataService.update (no yielding), so a purchase lands whole or not at all, and a second
-- tap finds the item already owned. A refused purchase changes nothing.
--
-- Standard tools are free and owned by everyone, so no job ever needs a purchase. A new item is
-- used straight away on every job it helps; players can switch back in Inventory (Phase 5.2).
-- What each item does on the job comes in Phase 5.3: JobService will ask equippedFor().

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Homes = require(ReplicatedStorage.Shared.Config.Homes)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local ClassicFit = require(ReplicatedStorage.Shared.Util.ClassicFit)
local OwnClothes = require(ReplicatedStorage.Shared.Util.OwnClothes)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Net = require(ReplicatedStorage.Shared.Net)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local Inventory = require(script.Parent.Parent.Data.Inventory)
local EconomyService = require(script.Parent.EconomyService)
local HomeService = require(script.Parent.HomeService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local MetricsService = require(script.Parent.MetricsService)

local InventoryService = {}

export type Result = { ok: boolean, reason: string?, message: string?, placed: boolean? }
export type Want = { have: number?, home: string?, place: string? }

local function lookup(id: string): Inventory.ItemLike?
	return Items.get(id)
end

local function standingOf(data): Items.Standing
	return { level = Levels.ofData(data).level, skillXP = data.SkillXP }
end

-- Every tool slot that has items, once (furniture and clothing aren't tools: Inventory.isCosmetic).
local SLOTS: { string } = {}
for _, item in Items.LIST do
	if not Inventory.isCosmetic(item) and not table.find(SLOTS, item.slot) then
		table.insert(SLOTS, item.slot)
	end
end

local function standardId(slot: string): string?
	local item = Items.standardFor(slot)
	return item and item.id
end

-- What the player's phone gets: owned items, the tool in use per slot and per-job choices.
function InventoryService.snapshot(player: Player)
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local owned = {}
	for id, record in data.Inventory.Items do
		local count = Inventory.copies(data, id)
		-- (home buying: `count` only for a piece bought more than once)
		owned[id] =
			{ boughtAt = record.boughtAt, price = record.price, count = if count > 1 then count else nil }
	end
	local equipped = {}
	for _, slot in SLOTS do
		equipped[slot] = Inventory.equipped(data, slot, lookup, standardId(slot))
	end
	-- (Milestone 7.3) the clothing worn, slot -> item id (Util/Outfit)
	local worn = if data.Wardrobe and type(data.Wardrobe.Worn) == "table"
		then table.clone(data.Wardrobe.Worn)
		else {}
	-- (7.3, F07.3) "Your hair under hats": Hide unless the player chose Keep (Data HatHair)
	local hideHair = not (data.Wardrobe ~= nil and data.Wardrobe.HatHair == "Keep")
	return {
		owned = owned,
		equipped = equipped,
		-- an old save's by-job choices: empty once settled (Start), which the phone reads as one choice
		jobEquipped = data.Inventory.JobEquipped,
		worn = worn,
		hideHair = hideHair,
	}
end

-- Called after a purchase lands (WardrobeService dresses the player in new clothing).
local bought: { (Player, Items.ItemDef) -> () } = {}
function InventoryService.onBought(fn: (Player, Items.ItemDef) -> ())
	table.insert(bought, fn)
end

-- (2026-12-19) No Equip_<slot> attributes on the Player any more. Nothing read them (other players
-- see the tool itself, Phase 5.4), and on a well-used save they took about 460 of the Player's
-- 1,024 bytes, so Roblox refused them and later writes (Util/PlayerAttributes).
local function send(player: Player)
	Net.event("InventoryUpdate"):FireClient(player, InventoryService.snapshot(player))
end

-- Sends the inventory (and what's worn) again after another service changed it.
function InventoryService.refresh(player: Player)
	send(player)
end

local function message(reason: string?, item: Items.ItemDef?, data): string
	if reason == Inventory.REASONS.Funds and item and data then
		return `Need {Format.cash(item.price - data.Cash)} more`
	elseif reason == Inventory.REASONS.Requirements and item and data then
		local _, text = Items.requirementsMet(item, standingOf(data))
		return text or "Not unlocked yet"
	elseif reason == Inventory.REASONS.NotForSale then
		return item and item.availableNote or "Not for sale yet"
	elseif reason == Inventory.REASONS.Owned then
		return "You already own this"
	elseif reason == Inventory.REASONS.Changed then
		return "That has just changed. Please have another look"
	elseif reason == Inventory.REASONS.NotOwned then
		return "You don't own this"
	elseif reason == Inventory.REASONS.WrongJob then
		return "That isn't used on this job"
	elseif reason == Inventory.REASONS.Needs and item and item.needs then
		return Inventory.needsWords(item :: any, if data then standingOf(data).level else 1, Items.get)
	end
	return "Unknown item"
end

-- The optional second value of BuyItem as `buy` may read it, or nil if it's broken.
function InventoryService.readWant(raw: unknown): Want?
	if type(raw) ~= "table" then
		return nil
	end
	local r = raw :: any
	for _, name in { "home", "place" } do
		if r[name] ~= nil and (type(r[name]) ~= "string" or #r[name] > 64) then
			return nil
		end
	end
	if r.have ~= nil and type(r.have) ~= "number" then
		return nil
	end
	return { have = r.have, home = r.home, place = r.place }
end

-- Buys an item for the player. Returns { ok, reason, message }, and for furniture `placed`: false when
-- every place for it at home was taken (a third painting on two walls), so it waits in the Home app.
-- (Home buying, 2026-12-27) `want` = { have, home, place }: how many the page showed as owned (then furniture
-- can be bought again, for a second home), and where it's for. Ignored until homes are for sale.
function InventoryService.buy(player: Player, itemId: unknown, want: Want?): Result
	local have, homeId, placeId = nil, nil, nil
	if want and Homes.open() then
		have, homeId, placeId = want.have, want.home, want.place
	end
	local item = Items.get(itemId)
	-- (F07.3) a classic top or pants this avatar's body can't show is never sold to it (the phone
	-- says so before anyone pays; Util/ClassicFit)
	if item and (item :: any).wear and ClassicFit.blocks(player.Character, item) then
		return { ok = false, reason = "Unfit", message = ClassicFit.MESSAGE }
	end
	-- (2026-12-19) nor one the player's own clothes, kept on, would hide (Util/OwnClothes)
	if item and (item :: any).wear and OwnClothes.hides(player.Character, item) then
		return { ok = false, reason = "Unfit", message = OwnClothes.MESSAGE }
	end
	local ok, reason = false, Inventory.REASONS.Unknown :: string?
	local placed: boolean? = nil
	local updated = PlayerDataService.update(player, function(data)
		local met = item ~= nil and (Items.requirementsMet(item, standingOf(data)))
		ok, reason = Inventory.buy(data, item, met, os.time(), lookup, have)
		if ok and item then
			EconomyService.logTransaction(
				data,
				-item.price,
				`{Items.PURCHASE_LABEL[item.category]}: {Items.fullName(item)}`,
				Items.PURCHASE_LABEL[item.category],
				item.id
			)
			if item.category == "Furniture" then
				placed = HomeService.autoPlace(data, item, homeId, placeId) -- in its place at once (Milestone 7.2)
			end
			-- (F07.3) Clothing is no longer put on by buying it: the purchase card offers "Wear it
			-- now", which loads the piece on the player's screen first (ClothingLoader), so their own
			-- clothes never come off before the new piece can be drawn.
		end
	end)
	if not updated then
		return { ok = false, reason = "NotLoaded", message = "Your save is still loading" }
	end
	if not ok then
		return { ok = false, reason = reason, message = message(reason, item, PlayerDataService.get(player)) }
	end
	EconomyService.sendHistory(player)
	send(player)
	if item and item.category == "Furniture" then
		HomeService.send(player)
	end
	if item then
		MetricsService.cashOut(player, item.price, item.id, item.category) -- (Milestone 10.1)
		for _, fn in bought do
			task.spawn(fn, player, item)
		end
	end
	return { ok = true, placed = placed }
end

-- Buys a bundle (Milestone 7A: the Professional Bicycle Delivery Kit): whichever of its items the
-- player doesn't own yet, at their prices, in one payment with one Bank entry. Returns { ok,
-- reason, message, total }.
function InventoryService.buyBundle(player: Player, bundleId: unknown): Result
	local bundle = Items.bundle(bundleId)
	if not bundle then
		return { ok = false, reason = Inventory.REASONS.Unknown, message = "Unknown item" }
	end
	local items = {}
	for _, id in bundle.items do
		local item = Items.get(id)
		if not item then
			return { ok = false, reason = Inventory.REASONS.Unknown, message = "Unknown item" }
		end
		table.insert(items, item)
	end
	local ok, reason, got, total = false, Inventory.REASONS.Unknown :: string?, {}, 0
	local updated = PlayerDataService.update(player, function(data)
		local standing = standingOf(data)
		ok, reason, got, total = Inventory.buyBundle(data, items :: any, function(item)
			return (Items.requirementsMet(item :: any, standing))
		end, os.time())
		if ok then
			local names = {}
			for _, item in got do
				table.insert(names, (item :: any).name)
			end
			EconomyService.logTransaction(
				data,
				-total,
				`{Items.PURCHASE_LABEL.VehicleAccessory}: {bundle.brand} {bundle.name} ({table.concat(
					names,
					", "
				)})`,
				Items.PURCHASE_LABEL.VehicleAccessory,
				bundle.id
			)
		end
	end)
	if not updated then
		return { ok = false, reason = "NotLoaded", message = "Your save is still loading" }
	end
	if not ok then
		local data = PlayerDataService.get(player)
		local text
		if reason == Inventory.REASONS.Funds and data then
			text = `Need {Format.cash(total - data.Cash)} more`
		elseif reason == Inventory.REASONS.Owned then
			text = "You already own the whole kit"
		else
			-- the first part that can't be bought says why
			for _, item in items do
				if data and not Inventory.owns(data, item :: any) then
					local met = Items.requirementsMet(item, standingOf(data))
					local needsMissing = not Inventory.hasNeeds(data, item :: any)
						and not table.find(bundle.items, item.needs)
					if not met then
						text = message(Inventory.REASONS.Requirements, item, data)
						break
					elseif needsMissing then
						text = message(Inventory.REASONS.Needs, item, data)
						break
					end
				end
			end
		end
		return {
			ok = false,
			reason = reason,
			message = text or message(reason, nil, data),
			total = total,
		} :: any
	end
	EconomyService.sendHistory(player)
	send(player)
	for _, item in got do
		MetricsService.cashOut(player, (item :: any).price, (item :: any).id, (item :: any).category) -- (10.1)
		for _, fn in bought do
			task.spawn(fn, player, item :: any)
		end
	end
	return { ok = true, total = total } :: any
end

-- Chooses an owned item for its slot on every job (jobId nil) or one job.
function InventoryService.select(player: Player, itemId: unknown): Result
	local item = Items.get(itemId)
	local ok, reason = false, Inventory.REASONS.Unknown :: string?
	local updated = PlayerDataService.update(player, function(data)
		ok, reason = Inventory.select(data, item)
	end)
	if not updated then
		return { ok = false, reason = "NotLoaded", message = "Your save is still loading" }
	end
	if not ok then
		return { ok = false, reason = reason, message = message(reason, item, nil) }
	end
	send(player)
	return { ok = true }
end

function InventoryService.owns(player: Player, itemId: string): boolean
	local data = PlayerDataService.get(player)
	local item = Items.get(itemId)
	return data ~= nil and item ~= nil and Inventory.owns(data, item)
end

-- The items a job uses, by slot: { [slot]: ItemDef } (the player's choice, else Standard).
function InventoryService.equippedFor(player: Player, jobId: string): { [string]: Items.ItemDef }
	local result = {}
	local data = PlayerDataService.get(player)
	for slot in Items.forJob(jobId) do
		local id = if data then Inventory.equipped(data, slot, lookup, standardId(slot)) else standardId(slot)
		local item = id and Items.get(id)
		if item then
			result[slot] = item
		end
	end
	return result
end

-- Studio dev panel only (DevService): own an item without paying, or own nothing again.
function InventoryService.devGive(player: Player, itemId: unknown): boolean
	local item = Items.get(itemId)
	if not item or Items.isStandard(item) then
		return false
	end
	PlayerDataService.update(player, function(data)
		data.Inventory.Items[item.id] = { boughtAt = os.time(), price = 0 }
		data.Inventory.Equipped[item.slot] = item.id
	end)
	send(player)
	return true
end

function InventoryService.devClear(player: Player)
	PlayerDataService.update(player, function(data)
		table.clear(data.Inventory.Items)
		table.clear(data.Inventory.Equipped)
		table.clear(data.Inventory.JobEquipped)
	end)
	send(player)
end

function InventoryService.Start()
	-- an old save's by-job choices become one for every job, before any screen asks for the inventory
	PlayerDataService.onLoaded(function(_player, data)
		Inventory.settle(data, lookup)
	end)
	local buyLimiter = RateLimiter.new(3, 1)
	local selectLimiter = RateLimiter.new(6, 2)
	local getLimiter = RateLimiter.new(3, 0.5)

	Net.func("BuyItem").OnServerInvoke = function(player: Player, itemId: unknown, raw: unknown)
		local want = if raw == nil then {} else InventoryService.readWant(raw)
		if type(itemId) ~= "string" or #itemId > 64 or not want then
			return { ok = false, reason = Inventory.REASONS.Unknown, message = "Unknown item" }
		end
		if not buyLimiter:allow(player) then
			return { ok = false, reason = "Busy", message = "One moment" }
		end
		return InventoryService.buy(player, itemId, want)
	end

	Net.func("BuyBundle").OnServerInvoke = function(player: Player, bundleId: unknown)
		if type(bundleId) ~= "string" or #bundleId > 64 then
			return { ok = false, reason = Inventory.REASONS.Unknown, message = "Unknown item" }
		end
		if not buyLimiter:allow(player) then
			return { ok = false, reason = "Busy", message = "One moment" }
		end
		return InventoryService.buyBundle(player, bundleId)
	end

	Net.func("SelectItem").OnServerInvoke = function(player: Player, itemId: unknown)
		if type(itemId) ~= "string" or #itemId > 64 then
			return { ok = false, reason = Inventory.REASONS.Unknown, message = "Unknown item" }
		end
		if not selectLimiter:allow(player) then
			return { ok = false, reason = "Busy", message = "One moment" }
		end
		return InventoryService.select(player, itemId)
	end

	Net.func("GetInventory").OnServerInvoke = function(player: Player)
		if not getLimiter:allow(player) then
			return nil
		end
		return InventoryService.snapshot(player)
	end
end

return InventoryService
