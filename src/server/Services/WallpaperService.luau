-- Phone wallpapers (2026-12-13; Config/Wallpapers, Data/WallpaperSave). Cosmetic only.
--
-- Every decision is made here, never on the client: the client sends only an action and a
-- wallpaper id.
--   * "Use": puts an owned or free wallpaper on the phone (saved).
--   * "Buy" a Cash wallpaper: the checks, the payment, the ownership and the Bank entry happen in
--     one PlayerDataService.update, so it lands whole or not at all; a second tap finds it owned.
--   * "Buy" a Robux wallpaper: if the player doesn't own it, the server asks Roblox to show the
--     developer product's purchase prompt. Roblox then calls ProcessReceipt, which grants it once
--     per purchase id (saved with the wallpaper, so a receipt sent again is never granted twice)
--     and only reports the purchase as granted once that save is on the DataStore (ProfileStore's
--     developer product guide). If the player leaves first, Roblox sends the receipt again on
--     their next visit.
-- This is the only script that sets MarketplaceService.ProcessReceipt: the game's shared receipt
-- handler. Since 2026-12-20 it routes each receipt by its product: a wallpaper first, then an icon
-- pack (IconPackService, Julie's decision 9), else it answers as for an unknown product. Each grant
-- runs in its own PlayerDataService.update and is confirmed against its own table's Receipts.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IconPacks = require(ReplicatedStorage.Shared.Config.IconPacks)
local Wallpapers = require(ReplicatedStorage.Shared.Config.Wallpapers)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local WallpaperSave = require(script.Parent.Parent.Data.WallpaperSave)
local EconomyService = require(script.Parent.EconomyService)
local IconPackService = require(script.Parent.IconPackService)
local MetricsService = require(script.Parent.MetricsService)
local PlayerDataService = require(script.Parent.PlayerDataService)

local WallpaperService = {}

export type Result = { ok: boolean, message: string? }

local function lookup(id: string): WallpaperSave.WallpaperLike?
	return Wallpapers.get(id)
end

-- What the phone gets: the wallpaper in use and the bought ones.
function WallpaperService.snapshot(player: Player): { [string]: any }?
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local owned = {}
	local saved = (data :: any).Wallpapers
	if saved and type(saved.Owned) == "table" then
		for id in saved.Owned do
			if Wallpapers.get(id) then
				owned[id] = true
			end
		end
	end
	return {
		current = WallpaperSave.current(data, lookup, Wallpapers.DEFAULT),
		owned = owned,
	}
end

local function send(player: Player, message: string?)
	local view = WallpaperService.snapshot(player)
	if view then
		view.message = message
		Net.event("WallpaperUpdate"):FireClient(player, view)
	end
end

local function refusal(reason: string?, w: Wallpapers.Wallpaper?, data: any): string
	if reason == WallpaperSave.REASONS.Funds and w and data then
		return `Need {Format.cash(w.price - data.Cash)} more`
	elseif reason == WallpaperSave.REASONS.Owned then
		return "You already own this wallpaper"
	elseif reason == WallpaperSave.REASONS.NotOwned then
		return "Buy this wallpaper first"
	elseif reason == WallpaperSave.REASONS.NotForSale then
		return "This wallpaper isn't sold for cash"
	end
	return "Unknown wallpaper"
end

function WallpaperService.use(player: Player, id: unknown): Result
	local w = Wallpapers.get(id)
	local ok, reason = false, WallpaperSave.REASONS.Unknown :: string?
	local updated = PlayerDataService.update(player, function(data)
		ok, reason = WallpaperSave.select(data, w)
	end)
	if not updated then
		return { ok = false, message = "Your save is still loading" }
	end
	if not ok then
		return { ok = false, message = refusal(reason, w, nil) }
	end
	send(player)
	return { ok = true }
end

function WallpaperService.buy(player: Player, id: unknown): Result
	local w = Wallpapers.get(id)
	if not w then
		return { ok = false, message = "Unknown wallpaper" }
	end
	local data = PlayerDataService.get(player)
	if not data then
		return { ok = false, message = "Your save is still loading" }
	end
	if w.kind == "Robux" then
		if WallpaperSave.owns(data, w) then
			return { ok = false, message = refusal(WallpaperSave.REASONS.Owned, w, data) }
		end
		local productId = w.productId :: number
		local ok = pcall(function()
			MarketplaceService:PromptProductPurchase(player, productId)
		end)
		if not ok then
			return { ok = false, message = "Roblox couldn't open the purchase. Try again in a moment." }
		end
		return { ok = true }
	end
	local ok, reason = false, WallpaperSave.REASONS.Unknown :: string?
	local updated = PlayerDataService.update(player, function(d)
		ok, reason = WallpaperSave.buy(d, w, os.time())
		if ok then
			EconomyService.logTransaction(
				d,
				-w.price,
				`{Wallpapers.PURCHASE_LABEL}: {w.name}`,
				Wallpapers.PURCHASE_LABEL,
				`Wallpaper:{w.id}`
			)
		end
	end)
	if not updated then
		return { ok = false, message = "Your save is still loading" }
	end
	if not ok then
		return { ok = false, message = refusal(reason, w, PlayerDataService.get(player)) }
	end
	EconomyService.sendHistory(player)
	send(player)
	MetricsService.cashOut(player, w.price, `Wallpaper:{w.id}`, "Wallpapers")
	return { ok = true }
end

-- What a receipt is for: the item, its table's save rules, and what the player is told.
type Sale = {
	item: WallpaperSave.WallpaperLike,
	saver: WallpaperSave.Saver,
	tell: (player: Player) -> (),
}

-- Routes a product: a wallpaper first, then an icon pack, else nil (an unknown product).
local function saleFor(productId: unknown): Sale?
	local w = Wallpapers.forProduct(productId)
	if w then
		return {
			item = w,
			saver = WallpaperSave,
			tell = function(player: Player)
				send(player, `{w.name} is yours. It's on your phone now.`)
			end,
		}
	end
	local p = IconPacks.forProduct(productId)
	if p then
		return {
			item = p,
			saver = IconPackService.SAVE,
			tell = function(player: Player)
				IconPackService.send(player, `{p.name} is yours. Tap Use to put it on your phone.`)
			end,
		}
	end
	return nil
end

-- Roblox's receipt for a developer product (wallpapers and icon packs are sold for Robux).
local function processReceipt(receipt): Enum.ProductPurchaseDecision
	local sale = saleFor(receipt.ProductId)
	if not sale then
		warn(`[WallpaperService] a receipt for an unknown product {receipt.ProductId}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local item, saver = sale.item, sale.saver
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	while not PlayerDataService.isLoaded(player) and player.Parent == Players do
		task.wait(0.5)
	end
	local purchaseId = tostring(receipt.PurchaseId)
	local granted = false
	local updated = PlayerDataService.update(player, function(data)
		granted = saver.grant(data, item, purchaseId, os.time())
	end)
	if not updated then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if granted then
		sale.tell(player)
	end
	local saved = PlayerDataService.confirmSaved(player, function(savedData)
		local s = savedData[saver.TABLE]
		return type(s) == "table"
			and type(s.Receipts) == "table"
			and table.find(s.Receipts, purchaseId) ~= nil
	end)
	return if saved
		then Enum.ProductPurchaseDecision.PurchaseGranted
		else Enum.ProductPurchaseDecision.NotProcessedYet
end

-- (Studio tests) the receipt handler, to call with a made-up receipt.
WallpaperService.processReceipt = processReceipt

function WallpaperService.Start()
	MarketplaceService.ProcessReceipt = processReceipt

	local limiter = RateLimiter.new(4, 1)
	Net.func("WallpaperAction").OnServerInvoke = function(player: Player, action: unknown, id: unknown)
		if type(action) ~= "string" or type(id) ~= "string" or not limiter:allow(player) then
			return { ok = false, message = "Slow down a little" }
		end
		if action == "Use" then
			return WallpaperService.use(player, id)
		elseif action == "Buy" then
			return WallpaperService.buy(player, id)
		end
		return { ok = false, message = "Unknown action" }
	end
	Net.func("GetWallpapers").OnServerInvoke = function(player: Player)
		return WallpaperService.snapshot(player)
	end
	PlayerDataService.onLoaded(function(player: Player)
		send(player)
	end)
end

return WallpaperService
