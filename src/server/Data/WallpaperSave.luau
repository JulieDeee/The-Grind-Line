--!strict
-- Owning, buying and choosing phone wallpapers (Config/Wallpapers) and icon packs
-- (Config/IconPacks, 2026-12-20), on a player's saved data. One set of rules for both: the module
-- itself works on the save's Wallpapers table, and WallpaperSave.forTable("IconPacks", ...) gives
-- the same functions for the IconPacks table (Gameplay's review: the same rules, not a copy).
-- WallpaperService and IconPackService call these inside one PlayerDataService.update, so a
-- purchase's checks, the payment and the ownership happen together or not at all.
-- No requires and no Roblox APIs (items come in as arguments), so it can be unit-tested with Lune.
--
-- Saved shape (Template.Wallpapers, Template.IconPacks):
--   Current  = id in use ("" = the default: Config/Wallpapers.DEFAULT, Config/IconPacks.DEFAULT)
--   Owned    = { [id] = { boughtAt, price, currency } }  bought ones (free ones are never listed)
--   Receipts = { purchaseId }  Robux purchases already granted, newest last (capped), so a receipt
--              Roblox sends again is never granted twice
-- A missing or broken table or field is repaired the first time it's read.

export type WallpaperLike = { id: string, kind: string, price: number }

export type Options = {
	-- Buying or being granted one puts it in use at once (wallpapers). Icon packs don't: the
	-- player taps Use (docs/gameplay/ICON_PACKS.md).
	useOnBuy: boolean,
}

export type Saver = {
	TABLE: string,
	MAX_RECEIPTS: number,
	REASONS: typeof(table.freeze({
		Unknown = "Unknown",
		NotForSale = "NotForSale",
		Owned = "Owned",
		Funds = "Funds",
		NotOwned = "NotOwned",
	})),
	owns: (data: any, w: WallpaperLike?) -> boolean,
	current: (data: any, lookup: (id: string) -> WallpaperLike?, default: string) -> string,
	canBuy: (data: any, w: WallpaperLike?) -> (boolean, string?),
	buy: (data: any, w: WallpaperLike?, now: number) -> (boolean, string?),
	select: (data: any, w: WallpaperLike?) -> (boolean, string?),
	receiptSeen: (data: any, purchaseId: string) -> boolean,
	grant: (data: any, w: WallpaperLike, purchaseId: string, now: number) -> boolean,
	forTable: (name: string, options: Options) -> Saver,
}

local MAX_RECEIPTS = 100

local REASONS = table.freeze({
	Unknown = "Unknown",
	NotForSale = "NotForSale", -- not a Cash item (free ones are everyone's; Robux ones go through Roblox)
	Owned = "Owned",
	Funds = "Funds",
	NotOwned = "NotOwned",
})

local forTable: (name: string, options: Options) -> Saver

forTable = function(name: string, options: Options): Saver
	local S = {} :: Saver
	S.TABLE = name
	S.MAX_RECEIPTS = MAX_RECEIPTS
	S.REASONS = REASONS
	S.forTable = forTable

	local function save(data: any): any
		local w = data[name]
		if type(w) ~= "table" then
			w = { Current = "", Owned = {}, Receipts = {} }
			data[name] = w
		end
		if type(w.Owned) ~= "table" then
			w.Owned = {}
		end
		if type(w.Receipts) ~= "table" then
			w.Receipts = {}
		end
		if type(w.Current) ~= "string" then
			w.Current = ""
		end
		return w
	end

	function S.owns(data: any, w: WallpaperLike?): boolean
		if not w then
			return false
		end
		if w.kind == "Free" then
			return true
		end
		return save(data).Owned[w.id] ~= nil
	end

	-- The id in use: the saved choice when it's known and still the player's, else the default.
	function S.current(data: any, lookup: (id: string) -> WallpaperLike?, default: string): string
		local id = save(data).Current
		if id ~= "" and S.owns(data, lookup(id)) then
			return id
		end
		return default
	end

	-- Checks a cash purchase without changing anything.
	function S.canBuy(data: any, w: WallpaperLike?): (boolean, string?)
		if not w then
			return false, REASONS.Unknown
		end
		if w.kind ~= "Cash" or w.price <= 0 or w.price ~= math.floor(w.price) then
			return false, REASONS.NotForSale
		end
		if S.owns(data, w) then
			return false, REASONS.Owned
		end
		-- Written as "not >=" so a broken (NaN) balance is refused too.
		if type(data.Cash) ~= "number" or not (data.Cash >= w.price) then
			return false, REASONS.Funds
		end
		return true, nil
	end

	-- Buys a Cash item: takes the price and records it (and puts it in use, for wallpapers).
	-- Changes nothing if refused.
	function S.buy(data: any, w: WallpaperLike?, now: number): (boolean, string?)
		local ok, reason = S.canBuy(data, w)
		if not ok or not w then
			return false, reason
		end
		data.Cash -= w.price
		local s = save(data)
		s.Owned[w.id] = { boughtAt = now, price = w.price, currency = "Cash" }
		if options.useOnBuy then
			s.Current = w.id
		end
		return true, nil
	end

	-- Puts an owned (or free) one in use.
	function S.select(data: any, w: WallpaperLike?): (boolean, string?)
		if not w then
			return false, REASONS.Unknown
		end
		if not S.owns(data, w) then
			return false, REASONS.NotOwned
		end
		save(data).Current = w.id
		return true, nil
	end

	function S.receiptSeen(data: any, purchaseId: string): boolean
		return table.find(save(data).Receipts, purchaseId) ~= nil
	end

	-- Grants a Robux item for a Roblox receipt (once per purchase id): records it (and puts it in
	-- use, for wallpapers). Returns true if this call granted it, false if the receipt was already
	-- granted. One already owned (bought on another receipt) is kept as it was, and a free one is
	-- never listed; the receipt is still recorded so Roblox can be told it's handled.
	function S.grant(data: any, w: WallpaperLike, purchaseId: string, now: number): boolean
		local s = save(data)
		if table.find(s.Receipts, purchaseId) then
			return false
		end
		table.insert(s.Receipts, purchaseId)
		while #s.Receipts > MAX_RECEIPTS do
			table.remove(s.Receipts, 1)
		end
		if w.kind ~= "Free" and s.Owned[w.id] == nil then
			s.Owned[w.id] = { boughtAt = now, price = w.price, currency = "Robux" }
		end
		if options.useOnBuy then
			s.Current = w.id
		end
		return true
	end

	return S
end

-- The module itself is the wallpapers' rules, as before.
return forTable("Wallpapers", { useOnBuy = true })
