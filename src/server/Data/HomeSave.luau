--!strict
-- Owning homes and what stands in them, on a player's saved data (home buying, 2026-12-27;
-- docs/world/HOME_BUYING_SAVE_AND_STEPS.md, docs/gameplay/HOME_BUYING_SERVER.md). HomeService and
-- HomeBuyingService call these inside one PlayerDataService.update.
--
-- A save update doesn't undo itself, so every step here makes all its checks first and then only changes
-- that can't fail: a home is paid for and owned, or nothing happened.
--
-- Saved shape (Template.Homes):
--   Current   = the home they live in
--   Layouts   = { [homeId] = { Spots, Decor } }
--   Owned     = { [homeId] = { boughtAt, price, currency = "Cash", level, spent? } }   never the studio
--   Interiors = { [homeId] = { Look, Changes, Bought } }                       Util/InteriorRecord
--   Visit     = { [homeId] = { met, rooms = { [roomId] = true } } }            the design visit
--   Calls     = { [group] = { answer, rings, at } }                            Mr. Lockwood's calls
-- `price` is the home's full price, whatever was traded in for it, and `level` the player's when they
-- bought it: a later rule for what homes are worth can use both, for homes already bought too. `spent` is what
-- they've paid for its paint, floors, looks and metal finishes over time, for the same rule: it can't be worked
-- out afterwards. It's missing until they pay for one, and nothing reads or shows it yet.
--
-- No requires and no Roblox APIs: the homes, items and paint come in as `World`, so Lune tests it all.

export type Sale = { id: string, group: string, level: number, price: number }
export type Owned = { boughtAt: number, price: number, currency: string, level: number, spent: number? }
export type Standing = { level: number }

export type World = {
	first: string, -- the studio
	groups: { string }, -- Condo, Townhome, House
	home: (id: unknown) -> any, -- a home this server can show (Config/Homes.get)
	sale: (id: unknown) -> any, -- what it costs and needs, while homes are for sale (Homes.sale)
	forSale: () -> { any },
	later: () -> { any }, -- the groups with none for sale yet
	trading: () -> boolean, -- can a home be traded in? (Homes.TRADE_IN)
	plan: (id: string) -> any, -- its rooms (Homes.plan)
	item: (id: string) -> any, -- Items.get
	copies: (data: any, id: string) -> number, -- how many of a piece they own (Inventory.copies)
	basics: (data: any) -> { any }, -- the bed and sofa they don't own, with what one costs
	layout: any, -- Util/HomeLayout
	record: any, -- Util/InteriorRecord
}

local HomeSave = {}

local PARTS = { "Layouts", "Owned", "Interiors", "Visit", "Calls" }
local DAY = 86400

local function tableOf(v: unknown): any
	return if type(v) == "table" then v else {}
end

-- Do they have this home? The studio is everybody's.
function HomeSave.owns(data: any, w: World, homeId: unknown): boolean
	if homeId == w.first then
		return true
	end
	return type(homeId) == "string" and type(tableOf(data.Homes.Owned)[homeId]) == "table"
end

-- The home they live in, as this server can show it: the studio if it can't.
function HomeSave.shown(data: any, w: World): any
	local home = w.layout.shown(data.Homes.Current, w.home, w.first)
	return if HomeSave.owns(data, w, home.id) then home else w.home(w.first)
end

-- The homes they have that this server can show: the one they live in first, the rest by id.
function HomeSave.list(data: any, w: World): { string }
	local shown = HomeSave.shown(data, w).id
	local rest = {}
	if shown ~= w.first then
		table.insert(rest, w.first)
	end
	for id in tableOf(data.Homes.Owned) do
		if id ~= shown and id ~= w.first and HomeSave.owns(data, w, id) and w.home(id) then
			table.insert(rest, id)
		end
	end
	table.sort(rest)
	return { shown, table.unpack(rest) }
end

local function copiesIn(data: any, w: World): (string) -> number
	return function(id: string): number
		return w.copies(data, id)
	end
end

-- Puts the save's homes right: when it loads, and before every change. Each copy of a piece stands once,
-- counted in the home they live in first. A home this server doesn't know, and what's in it, is left
-- exactly as it is. A known home they don't own can't be lived in.
function HomeSave.settle(data: any, w: World)
	local homes = data.Homes
	for _, part in PARTS do
		if type(homes[part]) ~= "table" then
			homes[part] = {}
		end
	end
	local home, keep = w.layout.shown(homes.Current, w.home, w.first)
	if not keep or not HomeSave.owns(data, w, home.id) then
		homes.Current = w.first
	end
	local copies = copiesIn(data, w)
	local used: { [string]: number } = {}
	for _, id in HomeSave.list(data, w) do
		homes.Layouts[id] = w.layout.clean(
			homes.Layouts[id],
			w.home(id),
			w.item,
			function(itemId: string): boolean
				return copies(itemId) > 0
			end,
			copies,
			used
		)
	end
end

----------------------------------------------------------------------------------------------------
-- Buying, and trading in
----------------------------------------------------------------------------------------------------

-- What a home gives back when it's traded in. THE ONE PLACE this is decided: the phone shows this number,
-- and the purchase uses it. Today it's the price paid (Julie, 2026-12-27: she wants homes to gain value and
-- is still thinking about how). `_player` is for that rule: their level now, beside `owned.level`.
function HomeSave.tradeInValue(owned: any, _player: Standing): number
	local price = tableOf(owned).price
	if type(price) ~= "number" or not (price > 0 and price < math.huge) then
		return 0
	end
	return math.floor(price)
end

export type BuyRequest = { home: string?, price: number?, trade: string?, value: number? }

-- Whether this purchase can go through, changing nothing. Returns ok, why not, and what the traded home
-- gives back.
function HomeSave.canBuy(data: any, w: World, player: Standing, req: BuyRequest): (boolean, string?, number)
	local sale = w.sale(req.home)
	if not sale then
		return false, "NotForSale", 0
	elseif HomeSave.owns(data, w, sale.id) then
		return false, "Owned", 0 -- (a second tap ends here)
	elseif not (player.level >= sale.level) then
		return false, "Level", 0
	elseif req.price ~= sale.price then
		return false, "Changed", 0
	end
	local value = 0
	if req.trade ~= nil then
		if not w.trading() then
			return false, "NoTrade", 0
		elseif req.trade == w.first or not HomeSave.owns(data, w, req.trade) or not w.home(req.trade) then
			return false, "NotYours", 0
		end
		value = HomeSave.tradeInValue(data.Homes.Owned[req.trade], player)
		if value <= 0 then
			return false, "NotYours", 0
		elseif req.value ~= value then
			return false, "Changed", value
		elseif value >= sale.price then
			return false, "WorthMore", value -- a trade-in can never hand out cash
		end
	end
	-- (written as "not >=" so a broken balance is refused too)
	if type(data.Cash) ~= "number" or not (data.Cash + value >= sale.price) then
		return false, "Funds", value
	end
	return true, nil, value
end

export type Bought = { paid: number, value: number, from: string? }

-- Buys a home, trading another in if asked. The traded home goes with its layout, paint and visit; its
-- furniture stays owned, in storage. If they lived there, they live in the new one now.
function HomeSave.buy(
	data: any,
	w: World,
	player: Standing,
	req: BuyRequest,
	now: number
): (boolean, string?, Bought?)
	HomeSave.settle(data, w)
	local ok, why, value = HomeSave.canBuy(data, w, player, req)
	if not ok then
		return false, why, nil
	end
	local sale, trade = w.sale(req.home), req.trade
	local homes = data.Homes
	local from: string? = HomeSave.shown(data, w).id
	local paid = sale.price - value
	data.Cash -= paid
	homes.Owned[sale.id] = { boughtAt = now, price = sale.price, currency = "Cash", level = player.level }
	homes.Layouts[sale.id] = w.layout.empty()
	homes.Interiors[sale.id] = nil
	homes.Visit[sale.id] = nil
	if trade then
		for _, part in { "Owned", "Layouts", "Interiors", "Visit" } do
			homes[part][trade] = nil
		end
		if homes.Current == trade then
			homes.Current = sale.id
		end
		if from == trade then
			from = nil
		end
	end
	return true, nil, { paid = paid, value = value, from = from }
end

-- Lives in a home they have.
function HomeSave.live(data: any, w: World, homeId: unknown): (boolean, string?)
	if not HomeSave.owns(data, w, homeId) or not w.home(homeId) then
		return false, "NotYours"
	end
	data.Homes.Current = homeId
	return true, nil
end

----------------------------------------------------------------------------------------------------
-- Furniture, across every home
----------------------------------------------------------------------------------------------------

-- The home a change is for: the one named, if it's theirs, or the one they live in.
local function homeFor(data: any, w: World, homeId: string?): any
	if homeId == nil then
		return HomeSave.shown(data, w)
	end
	return if HomeSave.owns(data, w, homeId) then w.home(homeId) else nil
end

local function standing(data: any, w: World, itemId: string): number
	local n = 0
	for _, id in HomeSave.list(data, w) do
		n += w.layout.count(data.Homes.Layouts[id], itemId)
	end
	return n
end

-- Puts a piece in a place. With every copy standing somewhere, one moves: from this home if it's here, else
-- from another, the one they live in last. Returns ok, why, and the home it came from if another.
function HomeSave.place(
	data: any,
	w: World,
	homeId: string?,
	placeId: string,
	itemId: string
): (boolean, string?, string?)
	HomeSave.settle(data, w)
	local home = homeFor(data, w, homeId)
	if not home then
		return false, "NotYours", nil
	end
	local item, copies = w.item(itemId), w.copies(data, itemId)
	local ok, why = w.layout.canPlace(home, item, placeId, copies > 0)
	if not ok then
		return false, why, nil
	end
	local layouts = data.Homes.Layouts
	local layout = layouts[home.id]
	if layout.Spots[placeId] == itemId or layout.Decor[placeId] == itemId then
		return true, nil, nil -- there already
	end
	local from: string? = nil
	if standing(data, w, itemId) >= copies and not w.layout.lift(layout, itemId) then
		local homes = HomeSave.list(data, w)
		for i = #homes, 1, -1 do -- (the one they live in is first)
			if w.layout.lift(layouts[homes[i]], itemId) then
				from = homes[i]
				break
			end
		end
	end
	w.layout.place(layout, home, item, placeId, true, true)
	return true, nil, from
end

function HomeSave.clear(data: any, w: World, homeId: string?, placeId: string): (boolean, string?)
	HomeSave.settle(data, w)
	local home = homeFor(data, w, homeId)
	if not home then
		return false, "NotYours"
	end
	w.layout.remove(data.Homes.Layouts[home.id], placeId)
	return true, nil
end

-- Every piece in a home put away (the studio's own furniture comes back).
function HomeSave.restore(data: any, w: World, homeId: string?): (boolean, string?)
	HomeSave.settle(data, w)
	local home = homeFor(data, w, homeId)
	if not home then
		return false, "NotYours"
	end
	data.Homes.Layouts[home.id] = w.layout.empty()
	return true, nil
end

-- A piece just bought (a copy that stands nowhere yet): in the place it was bought for, else the first free
-- place of its kind. Furniture takes its only place if there's just one, as it always has. Returns whether
-- it was placed.
function HomeSave.autoPlace(data: any, w: World, item: any, homeId: string?, placeId: string?): boolean
	if type(item) ~= "table" or item.category ~= "Furniture" then
		return false
	end
	HomeSave.settle(data, w)
	local home = homeFor(data, w, homeId) or HomeSave.shown(data, w)
	local layout = data.Homes.Layouts[home.id]
	if placeId and w.layout.canPlace(home, item, placeId, true) then
		return (w.layout.place(layout, home, item, placeId, true, true))
	end
	local places = w.layout.placesFor(home, item)
	local at = w.layout.firstFree(layout, home, item)
		or (if item.spot and #places == 1 then places[1] else nil)
	if not at then
		return false
	end
	return (w.layout.place(layout, home, item, at, true, true))
end

-- The pieces "Bring my furniture" may move to a home: what stands in `from`, in its order, then what's in
-- storage. `nFrom`: how many of them stand in `from`.
local function movable(data: any, w: World, homeId: string, from: string?): ({ string }, number)
	local out: { string } = {}
	if from and from ~= homeId then
		out = w.layout.pieces(data.Homes.Layouts[from], w.home(from))
	end
	local nFrom = #out
	local ids = {}
	for id in data.Inventory.Items do
		local item = w.item(id)
		if item and item.category == "Furniture" then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	for _, id in ids do
		for _ = 1, w.copies(data, id) - standing(data, w, id) do
			table.insert(out, id)
		end
	end
	return out, nFrom
end

-- Where furniture comes from if the phone doesn't say: the home they live in, unless it's this one.
local function fromFor(data: any, w: World, homeId: string, from: string?): string?
	if from then
		return if from ~= homeId then from else nil
	end
	local shown = HomeSave.shown(data, w).id
	return if shown ~= homeId then shown else nil
end

-- "5 of your 10 pieces fit here": how many would find a free place, and of how many. For any home that's
-- for sale or theirs. Changes nothing (the save must be settled).
function HomeSave.fits(data: any, w: World, homeId: string, from: string?): (number, number)
	local home = w.home(homeId)
	if not home then
		return 0, 0
	end
	local into = w.layout.empty()
	if HomeSave.owns(data, w, homeId) and data.Homes.Layouts[homeId] then
		into = {
			Spots = table.clone(data.Homes.Layouts[homeId].Spots),
			Decor = table.clone(data.Homes.Layouts[homeId].Decor),
		}
	end
	local pieces = movable(data, w, homeId, fromFor(data, w, homeId, from))
	local n = 0
	for _, placed in w.layout.carry(pieces, into, home, w.item) do
		n += if placed then 1 else 0
	end
	return n, #pieces
end

-- Brings the furniture: each piece to the first free place of its kind. What doesn't fit stays where it
-- stands. Returns ok, why, how many moved, and of how many.
function HomeSave.bring(
	data: any,
	w: World,
	homeId: unknown,
	from: string?
): (boolean, string?, number, number)
	HomeSave.settle(data, w)
	if not HomeSave.owns(data, w, homeId) or not w.home(homeId) then
		return false, "NotYours", 0, 0
	elseif from ~= nil and not (HomeSave.owns(data, w, from) and w.home(from)) then
		return false, "NotYours", 0, 0
	end
	local id = homeId :: string
	local source = fromFor(data, w, id, from)
	local pieces, nFrom = movable(data, w, id, source)
	local moved = 0
	for i, placed in w.layout.carry(pieces, data.Homes.Layouts[id], w.home(id), w.item) do
		if placed then
			moved += 1
			if i <= nFrom then
				w.layout.lift(data.Homes.Layouts[source :: string], pieces[i])
			end
		end
	end
	return true, nil, moved, #pieces
end

----------------------------------------------------------------------------------------------------
-- Paint, floors and the design visit
----------------------------------------------------------------------------------------------------

local function recordOf(data: any, homeId: string): any
	local r = tableOf(tableOf(data.Homes.Interiors)[homeId])
	return {
		Look = if type(r.Look) == "string" then r.Look else "",
		Changes = tableOf(r.Changes),
		Bought = tableOf(r.Bought), -- the metal finishes bought for this home, kept whatever's painted
	}
end
HomeSave.recordOf = recordOf

local function planFor(data: any, w: World, homeId: unknown): any
	if homeId == w.first or not HomeSave.owns(data, w, homeId) or not w.home(homeId) then
		return nil
	end
	return w.plan(homeId :: string)
end

local function canPay(data: any, price: number): boolean
	return type(data.Cash) == "number" and data.Cash >= price
end

-- Pays for something done to a home they own, and adds it to what they've spent on it.
local function payFor(data: any, homeId: string, price: number)
	data.Cash -= price
	if price > 0 then
		local owned = data.Homes.Owned[homeId]
		local before = owned.spent
		if type(before) ~= "number" or not (before > 0 and before < math.huge) then
			before = 0
		end
		owned.spent = before + price
	end
end

export type FinishRequest = { home: string?, room: string?, group: string?, finish: string?, price: number? }

-- Paints one room, or lays its floor. Returns ok, why, and the price paid.
function HomeSave.finish(data: any, w: World, req: FinishRequest): (boolean, string?, number)
	HomeSave.settle(data, w)
	local plan = planFor(data, w, req.home)
	if not plan then
		return false, "NotYours", 0
	end
	local homeId, roomId = req.home :: string, req.room or ""
	local record = recordOf(data, homeId)
	local ok, answer = w.record.check(plan, record, roomId, req.group or "", req.finish or "")
	if not ok then
		return false, if answer == "already there" then "Same" else "NotHere", 0
	elseif req.price ~= answer then
		return false, "Changed", 0
	elseif not canPay(data, answer) then
		return false, "Funds", 0
	end
	for _, room in plan.rooms do
		if room.id == roomId then
			local after = w.record.withChange(record, room, req.group, req.finish)
			payFor(data, homeId, answer)
			data.Homes.Interiors[homeId] = after
			return true, nil, answer
		end
	end
	return false, "NotHere", 0
end

export type MetalRequest = { home: string?, room: string?, finish: string?, price: number? }

-- (Julie, 2026-12-28: "yes the finishes should cost money") Gives a kitchen or a bathroom a metal finish. Bought
-- once for a home, it stays that home's: going back to one, or to the silver every home comes with, is free.
-- Returns ok, why, and the price paid.
function HomeSave.metal(data: any, w: World, req: MetalRequest): (boolean, string?, number)
	HomeSave.settle(data, w)
	local plan = planFor(data, w, req.home)
	if not plan then
		return false, "NotYours", 0
	end
	local homeId, roomId, finish = req.home :: string, req.room or "", req.finish or ""
	local record = recordOf(data, homeId)
	local ok, answer = w.record.checkMetal(plan, record, roomId, finish)
	if not ok then
		return false, if answer == "already there" then "Same" else "NotHere", 0
	elseif req.price ~= answer then
		return false, "Changed", 0
	elseif not canPay(data, answer) then
		return false, "Funds", 0
	end
	for _, room in plan.rooms do
		if room.id == roomId then
			local after = w.record.withMetal(record, room, finish)
			payFor(data, homeId, answer)
			data.Homes.Interiors[homeId] = after
			return true, nil, answer
		end
	end
	return false, "NotHere", 0
end

export type LookRequest = { home: string?, look: string?, price: number? }

-- Gives the whole home a look, for the price of the walls and floors that change. It takes the place of the
-- rooms changed one by one. The metal finishes stay as they are.
function HomeSave.look(data: any, w: World, req: LookRequest): (boolean, string?, number)
	HomeSave.settle(data, w)
	local plan = planFor(data, w, req.home)
	if not plan then
		return false, "NotYours", 0
	end
	local look = req.look or ""
	if w.record.lookOf({ Look = look }) ~= look then
		return false, "Unknown", 0
	end
	local homeId = req.home :: string
	local record = recordOf(data, homeId)
	local price, changed = w.record.lookCost(plan, record, look)
	if #changed == 0 then
		return false, "Same", 0
	elseif req.price ~= price then
		return false, "Changed", 0
	elseif not canPay(data, price) then
		return false, "Funds", 0
	end
	payFor(data, homeId, price)
	data.Homes.Interiors[homeId] = w.record.withLook(record, look)
	return true, nil, price
end

-- The design visit: the player has met Ms. Costa, and, with a room, is done with that room.
function HomeSave.visit(data: any, w: World, homeId: unknown, roomId: string?): (boolean, string?)
	HomeSave.settle(data, w)
	local plan = planFor(data, w, homeId)
	if not plan then
		return false, "NotYours"
	end
	local known = roomId == nil
	for _, room in w.record.soldRooms(plan) do
		known = known or room.id == roomId
	end
	if not known then
		return false, "NotHere"
	end
	local before = tableOf(data.Homes.Visit[homeId])
	local rooms = tableOf(before.rooms)
	if roomId then
		rooms[roomId] = true
	end
	data.Homes.Visit[homeId] = { met = true, rooms = rooms }
	return true, nil
end

----------------------------------------------------------------------------------------------------
-- Mr. Lockwood's calls
----------------------------------------------------------------------------------------------------

local function groupIndex(w: World, group: unknown): number?
	return table.find(w.groups, group :: any)
end

local function callOf(data: any, group: string): any
	local c = tableOf(tableOf(data.Homes.Calls)[group])
	return {
		answer = if type(c.answer) == "string" then c.answer else "",
		rings = if type(c.rings) == "number" then c.rings else 0,
		at = if type(c.at) == "number" then c.at else 0,
	}
end

-- The dearest home they could trade in, in cash.
local function bestTrade(data: any, w: World, player: Standing, under: number): number
	local best = 0
	for id, owned in if w.trading() then tableOf(data.Homes.Owned) else {} do
		local value = if w.home(id) then HomeSave.tradeInValue(owned, player) else 0
		if value < under then
			best = math.max(best, value)
		end
	end
	return best
end

-- Which kind of home Mr. Lockwood should call about now, or nil. He calls when the player can really buy:
-- the level, and the cash with a trade-in, for the cheapest home of its kind. The first call is about a
-- condo; townhomes and houses are for players who already own something smaller. Any answer ends it for
-- that kind. A missed call is tried once more, on another day.
function HomeSave.callDue(data: any, w: World, player: Standing, now: number): string?
	local ownsUpTo = 0
	for id in tableOf(data.Homes.Owned) do
		local sale = w.sale(id)
		if sale then
			ownsUpTo = math.max(ownsUpTo, groupIndex(w, sale.group) or 0)
		end
	end
	for i, group in w.groups do
		if i <= ownsUpTo or (i > 1 and ownsUpTo == 0) then
			continue
		end
		local call = callOf(data, group)
		local again = call.rings == 1 and math.floor(now / DAY) ~= math.floor(call.at / DAY)
		if call.answer ~= "" or not (call.rings == 0 or again) then
			continue
		end
		for _, sale in w.forSale() do
			if
				sale.group == group
				and player.level >= sale.level
				and canPay(data, sale.price - bestTrade(data, w, player, sale.price))
			then
				return group
			end
		end
	end
	return nil
end

-- He rang (`rang`), or the player answered.
function HomeSave.rang(data: any, group: string, now: number)
	local call = callOf(data, group)
	call.rings += 1
	call.at = now
	data.Homes.Calls[group] = call
end

function HomeSave.answer(data: any, w: World, group: unknown, answer: unknown): (boolean, string?)
	if not groupIndex(w, group) or (answer ~= "NotNow" and answer ~= "Visit") then
		return false, "Unknown"
	end
	HomeSave.settle(data, w)
	local call = callOf(data, group :: string)
	call.answer = answer
	data.Homes.Calls[group :: string] = call
	return true, nil
end

-- The kind of home "Call Mr. Lockwood" is about, or nil for no such button: the last one with a "Not now", or
-- with a call nobody answered.
function HomeSave.callBack(data: any, w: World): string?
	for i = #w.groups, 1, -1 do
		local call = callOf(data, w.groups[i])
		if call.answer == "NotNow" or (call.answer == "" and call.rings > 0) then
			return w.groups[i]
		end
	end
	return nil
end

----------------------------------------------------------------------------------------------------
-- What the phone is told
----------------------------------------------------------------------------------------------------

-- Everything Find a Home, one home and the buying page need. `taken`: the addresses other players on this
-- server own, by id, never whose. The save must be settled.
function HomeSave.market(data: any, w: World, player: Standing, taken: { [string]: boolean }): any
	local homes = {}
	for _, sale in w.forSale() do
		local fits, pieces = HomeSave.fits(data, w, sale.id, nil)
		table.insert(homes, {
			id = sale.id,
			kind = sale.kind,
			group = sale.group,
			name = sale.name,
			place = sale.place,
			floor = sale.storey,
			district = sale.district,
			level = sale.level,
			price = sale.price,
			owned = HomeSave.owns(data, w, sale.id),
			quiet = not taken[sale.id],
			fits = fits,
			pieces = pieces,
			order = sale.order,
		})
	end
	table.sort(homes, function(a, b)
		local ga, gb = groupIndex(w, a.group) or 0, groupIndex(w, b.group) or 0
		if ga ~= gb then
			return ga < gb
		elseif a.price ~= b.price then
			return a.price < b.price
		elseif a.quiet ~= b.quiet then
			return a.quiet
		end
		return a.order < b.order
	end)
	local trade = {}
	for id, owned in if w.trading() then tableOf(data.Homes.Owned) else {} do
		local home, value = w.home(id), HomeSave.tradeInValue(owned, player)
		if home and value > 0 then
			table.insert(trade, { id = id, name = home.name, value = value })
		end
	end
	table.sort(trade, function(a, b)
		return if a.value ~= b.value then a.value > b.value else a.id < b.id
	end)
	return {
		open = true,
		level = player.level,
		cash = data.Cash,
		current = HomeSave.shown(data, w).id,
		homes = homes,
		later = w.later(),
		trade = trade,
		missing = w.basics(data),
		lockwood = { canCall = HomeSave.callBack(data, w) ~= nil, group = HomeSave.callBack(data, w) },
	}
end

-- Every home they have, for HomeUpdate: the furniture, the paint, the visit and what was paid.
function HomeSave.view(data: any, w: World, player: Standing): { [string]: any }
	local out = {}
	for _, id in HomeSave.list(data, w) do
		local layout = tableOf(data.Homes.Layouts[id])
		local home: any = {
			spots = table.clone(tableOf(layout.Spots)),
			decor = table.clone(tableOf(layout.Decor)),
		}
		if id ~= w.first then
			local record, visit = recordOf(data, id), tableOf(tableOf(data.Homes.Visit)[id])
			local owned = data.Homes.Owned[id]
			home.look = record.Look
			home.changes = table.clone(record.Changes)
			home.bought = w.record.boughtOf(record)
			home.met = visit.met == true
			home.rooms = table.clone(tableOf(visit.rooms))
			home.price = owned.price
			home.boughtAt = owned.boughtAt
			home.value = if w.trading() then HomeSave.tradeInValue(owned, player) else nil
		end
		out[id] = home
	end
	return out
end

return HomeSave
