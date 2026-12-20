-- Phone icon packs (2026-12-20, Julie's decision 9; Config/IconPacks, Data/WallpaperSave). Cosmetic
-- only.
--
-- Every decision is made here, never on the client: the client sends only an action and a pack id.
--   * "Use": puts an owned or free pack on the phone (saved). Standard is always free.
--   * "Buy" a Cash pack: the checks, the payment, the ownership and the Wallet entry happen in one
--     PlayerDataService.update, so it lands whole or not at all; a second tap finds it owned. It
--     isn't put on the phone: the player taps Use.
--   * "Buy" a Robux pack (only once Config/IconPacks.ROBUX_ON_SALE is on: off until Julie approves
--     purchase testing): if the player doesn't own it, the server asks Roblox to show the pack's
--     developer product. Roblox's receipt goes to WallpaperService's receipt handler (the game's
--     only one), which hands a pack's receipt to IconPackService.grantReceipt.
-- Saved in the player's save (Template.IconPacks), never as Player attributes.

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IconPacks = require(ReplicatedStorage.Shared.Config.IconPacks)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local WallpaperSave = require(script.Parent.Parent.Data.WallpaperSave)
local EconomyService = require(script.Parent.EconomyService)
local MetricsService = require(script.Parent.MetricsService)
local PlayerDataService = require(script.Parent.PlayerDataService)

local IconPackService = {}

-- The save's IconPacks table, with the wallpapers' rules.
local PackSave = WallpaperSave.forTable("IconPacks", { useOnBuy = false })
IconPackService.SAVE = PackSave

export type Result = { ok: boolean, message: string? }

local function lookup(id: string): WallpaperSave.WallpaperLike?
	return IconPacks.get(id)
end

-- What the phone gets: the pack in use and the bought ones.
function IconPackService.snapshot(player: Player): { [string]: any }?
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local owned = {}
	local saved = (data :: any).IconPacks
	if saved and type(saved.Owned) == "table" then
		for id in saved.Owned do
			if IconPacks.get(id) then
				owned[id] = true
			end
		end
	end
	return {
		current = PackSave.current(data, lookup, IconPacks.DEFAULT),
		owned = owned,
	}
end

function IconPackService.send(player: Player, message: string?)
	local view = IconPackService.snapshot(player)
	if view then
		view.message = message
		Net.event("IconPackUpdate"):FireClient(player, view)
	end
end

local function refusal(reason: string?, p: IconPacks.Pack?, data: any): string
	if reason == PackSave.REASONS.Funds and p and data and type(data.Cash) == "number" then
		return `Need {Format.cash(p.price - data.Cash)} more`
	elseif reason == PackSave.REASONS.Owned then
		return "You already own this icon pack"
	elseif reason == PackSave.REASONS.NotOwned then
		return "Buy this icon pack first"
	elseif reason == PackSave.REASONS.NotForSale then
		return "This icon pack isn't sold for cash"
	end
	return "Unknown icon pack"
end

function IconPackService.use(player: Player, id: unknown): Result
	local p = IconPacks.get(id)
	local ok, reason = false, PackSave.REASONS.Unknown :: string?
	local updated = PlayerDataService.update(player, function(data)
		ok, reason = PackSave.select(data, p)
	end)
	if not updated then
		return { ok = false, message = "Your save is still loading" }
	end
	if not ok then
		return { ok = false, message = refusal(reason, p, nil) }
	end
	IconPackService.send(player)
	return { ok = true }
end

function IconPackService.buy(player: Player, id: unknown): Result
	local p = IconPacks.get(id)
	if not p then
		return { ok = false, message = "Unknown icon pack" }
	end
	local data = PlayerDataService.get(player)
	if not data then
		return { ok = false, message = "Your save is still loading" }
	end
	if p.kind == "Robux" then
		if PackSave.owns(data, p) then
			return { ok = false, message = refusal(PackSave.REASONS.Owned, p, data) }
		end
		local productId = p.productId
		-- (Julie, 2026-12-20) no Roblox purchase window until she approves purchase testing
		if not productId or not IconPacks.ROBUX_ON_SALE then
			return { ok = false, message = "This icon pack is coming soon" }
		end
		local ok = pcall(function()
			MarketplaceService:PromptProductPurchase(player, productId)
		end)
		if not ok then
			return { ok = false, message = "Roblox couldn't open the purchase. Try again in a moment." }
		end
		return { ok = true }
	end
	local ok, reason = false, PackSave.REASONS.Unknown :: string?
	local updated = PlayerDataService.update(player, function(d)
		ok, reason = PackSave.buy(d, p, os.time())
		if ok then
			EconomyService.logTransaction(
				d,
				-p.price,
				`{IconPacks.PURCHASE_LABEL}: {p.name}`,
				IconPacks.PURCHASE_LABEL,
				`IconPack:{p.id}`
			)
		end
	end)
	if not updated then
		return { ok = false, message = "Your save is still loading" }
	end
	if not ok then
		return { ok = false, message = refusal(reason, p, PlayerDataService.get(player)) }
	end
	EconomyService.sendHistory(player)
	IconPackService.send(player, `{p.name} is yours. Tap Use to put it on your phone.`)
	MetricsService.cashOut(player, p.price, `IconPack:{p.id}`, "IconPacks")
	return { ok = true }
end

function IconPackService.Start()
	local limiter = RateLimiter.new(4, 1)
	Net.func("IconPackAction").OnServerInvoke = function(player: Player, action: unknown, id: unknown)
		if type(action) ~= "string" or type(id) ~= "string" or not limiter:allow(player) then
			return { ok = false, message = "Slow down a little" }
		end
		if action == "Use" then
			return IconPackService.use(player, id)
		elseif action == "Buy" then
			return IconPackService.buy(player, id)
		end
		return { ok = false, message = "Unknown action" }
	end
	Net.func("GetIconPacks").OnServerInvoke = function(player: Player)
		return IconPackService.snapshot(player)
	end
	PlayerDataService.onLoaded(function(player: Player)
		IconPackService.send(player)
	end)
end

return IconPackService
