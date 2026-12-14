--!strict
-- Owning, buying and choosing phone wallpapers, on a player's saved data (Config/Wallpapers).
-- WallpaperService calls these inside one PlayerDataService.update, so a purchase's checks, the
-- payment and the ownership happen together or not at all.
-- No requires and no Roblox APIs (wallpapers come in as arguments), so it can be unit-tested with Lune.
--
-- Saved shape (Template.Wallpapers):
--   Current  = wallpaper id in use ("" = the default, Config/Wallpapers.DEFAULT)
--   Owned    = { [id] = { boughtAt, price, currency } }  bought ones (free ones aren't listed)
--   Receipts = { purchaseId }  Robux purchases already granted, newest last (capped), so a receipt
--              Roblox sends again is never granted twice

export type WallpaperLike = { id: string, kind: string, price: number }

local WallpaperSave = {}

WallpaperSave.MAX_RECEIPTS = 100

WallpaperSave.REASONS = {
	Unknown = "Unknown",
	NotForSale = "NotForSale", -- not a Cash wallpaper (free ones are everyone's; Robux ones go through Roblox)
	Owned = "Owned",
	Funds = "Funds",
	NotOwned = "NotOwned",
}

local function save(data: any): any
	local w = data.Wallpapers
	if type(w) ~= "table" then
		w = { Current = "", Owned = {}, Receipts = {} }
		data.Wallpapers = w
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

function WallpaperSave.owns(data: any, w: WallpaperLike?): boolean
	if not w then
		return false
	end
	if w.kind == "Free" then
		return true
	end
	return save(data).Owned[w.id] ~= nil
end

-- The wallpaper id in use: the saved choice when it's known and still the player's, else the default.
function WallpaperSave.current(data: any, lookup: (id: string) -> WallpaperLike?, default: string): string
	local id = save(data).Current
	if id ~= "" and WallpaperSave.owns(data, lookup(id)) then
		return id
	end
	return default
end

-- Checks a cash purchase without changing anything.
function WallpaperSave.canBuy(data: any, w: WallpaperLike?): (boolean, string?)
	if not w then
		return false, WallpaperSave.REASONS.Unknown
	end
	if w.kind ~= "Cash" or w.price <= 0 or w.price ~= math.floor(w.price) then
		return false, WallpaperSave.REASONS.NotForSale
	end
	if WallpaperSave.owns(data, w) then
		return false, WallpaperSave.REASONS.Owned
	end
	-- Written as "not >=" so a broken (NaN) balance is refused too.
	if type(data.Cash) ~= "number" or not (data.Cash >= w.price) then
		return false, WallpaperSave.REASONS.Funds
	end
	return true, nil
end

-- Buys a Cash wallpaper: takes the price, records it and puts it on the phone. Changes nothing if
-- refused.
function WallpaperSave.buy(data: any, w: WallpaperLike?, now: number): (boolean, string?)
	local ok, reason = WallpaperSave.canBuy(data, w)
	if not ok or not w then
		return false, reason
	end
	data.Cash -= w.price
	local s = save(data)
	s.Owned[w.id] = { boughtAt = now, price = w.price, currency = "Cash" }
	s.Current = w.id
	return true, nil
end

-- Puts an owned (or free) wallpaper on the phone.
function WallpaperSave.select(data: any, w: WallpaperLike?): (boolean, string?)
	if not w then
		return false, WallpaperSave.REASONS.Unknown
	end
	if not WallpaperSave.owns(data, w) then
		return false, WallpaperSave.REASONS.NotOwned
	end
	save(data).Current = w.id
	return true, nil
end

function WallpaperSave.receiptSeen(data: any, purchaseId: string): boolean
	return table.find(save(data).Receipts, purchaseId) ~= nil
end

-- Grants a Robux wallpaper for a Roblox receipt (once per purchase id): records it and puts it on
-- the phone. Returns true if this call granted it, false if the receipt was already granted. A
-- wallpaper already owned (bought on another receipt) is kept as it was; the receipt is still
-- recorded so Roblox can be told it's handled.
function WallpaperSave.grant(data: any, w: WallpaperLike, purchaseId: string, now: number): boolean
	local s = save(data)
	if table.find(s.Receipts, purchaseId) then
		return false
	end
	table.insert(s.Receipts, purchaseId)
	while #s.Receipts > WallpaperSave.MAX_RECEIPTS do
		table.remove(s.Receipts, 1)
	end
	if s.Owned[w.id] == nil then
		s.Owned[w.id] = { boughtAt = now, price = w.price, currency = "Robux" }
	end
	s.Current = w.id
	return true
end

return WallpaperSave
