-- Your home (Milestone 7.2; docs/gameplay/MILESTONE_7_PLAN.md): where your furniture stands, saved
-- by home (Data Homes.Layouts, Util/HomeLayout). The server keeps the layout and checks every change;
-- each player's own screen builds their home from it (HomeController). Nothing here is in the shared
-- world: no parts, no collision, nothing another player could bump into or see.
--
-- Buying goes through InventoryService.buy like any item (level, price, the Bank). A new piece is put
-- in its place straight away, inside the same save update (autoPlace). Putting a piece away keeps it
-- owned; "Restore" brings back the studio's own furniture. No upkeep, no wear, no bonus of any kind.
--
-- The client only ever sends a place id and an item id; ownership, the place and the piece's fit are
-- all checked here.
--
-- (Home buying, 2026-12-27) A player can have more homes than one: the rules for what stands where, across
-- all of them, are Data/HomeSave's, and buying one is HomeBuyingService's. Until homes are for sale
-- (Levels.HOMES_FOR_SALE) the studio is the only home there is, and all of this works as it always has.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Homes = require(ReplicatedStorage.Shared.Config.Homes)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local Net = require(ReplicatedStorage.Shared.Net)
local HomeLayout = require(ReplicatedStorage.Shared.Util.HomeLayout)
local InteriorRecord = require(ReplicatedStorage.Shared.Util.InteriorRecord)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local HomeSave = require(script.Parent.Parent.Data.HomeSave)
local Inventory = require(script.Parent.Parent.Data.Inventory)
local PlayerDataService = require(script.Parent.PlayerDataService)
local PropService = require(script.Parent.PropService)

local HomeService = {}

export type Result = { ok: boolean, message: string?, from: string? }

local MESSAGES = {
	WrongPlace = "That doesn't go there",
	NotOwned = "You don't own that yet",
	NoPlace = "There's no such place in your home",
	NotFurniture = "That isn't furniture",
	NotYours = "That isn't your home",
}

-- What the save's rules (Data/HomeSave) work with: this server's homes, items and paint. HomeBuyingService
-- uses the same one. While homes aren't for sale (Config/Homes.open) it holds the studio alone.
HomeService.WORLD = {
	first = Lifestyle.FIRST_HOME,
	groups = Homes.GROUPS,
	home = Homes.get,
	sale = Homes.sale,
	forSale = Homes.forSale,
	later = Homes.later,
	trading = function(): boolean
		return Homes.TRADE_IN == true
	end,
	plan = Homes.plan,
	item = function(id: string): any
		return Items.get(id)
	end,
	copies = function(data: any, id: string): number
		local item = Items.get(id)
		if item == nil or not Inventory.owns(data, item) then
			return 0
		end
		return math.max(Inventory.copies(data, id), 1)
	end,
	basics = function(data: any): { any }
		local out = {}
		for _, kind in { "Bed", "Sofa" } do
			local owned, price = false, nil :: number?
			for _, item in Items.LIST do
				if (item :: any).spot == kind and item.available then
					owned = owned or Inventory.owns(data, item)
					price = math.min(price or item.price, item.price)
				end
			end
			if not owned and price then
				table.insert(out, { kind = kind, price = price })
			end
		end
		return out
	end,
	layout = HomeLayout,
	record = InteriorRecord,
} :: HomeSave.World
local WORLD = HomeService.WORLD

-- What the player's screen needs: the home they live in (as this server can show it), and what
-- stands where. While homes are for sale, `homes` too: every home they have, with its furniture, paint and
-- design visit (docs/gameplay/HOME_BUYING_SERVER.md).
function HomeService.snapshot(player: Player): any
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local home = HomeSave.shown(data, WORLD)
	local layout = data.Homes.Layouts[home.id] or HomeLayout.empty()
	return {
		current = home.id,
		spots = table.clone(layout.Spots),
		decor = table.clone(layout.Decor),
		homes = if Homes.open()
			then HomeSave.view(data, WORLD, { level = Levels.ofData(data).level })
			else nil,
	}
end

-- The homes a player has bought, by id, never the studio: the ones this server can show. None while homes
-- aren't for sale, or before the save has loaded. InteriorService (Interior Design) asks once a second.
function HomeService.homesOf(player: Player): { string }
	local data = PlayerDataService.get(player)
	local out = {}
	for _, id in if data and Homes.open() then HomeSave.list(data, WORLD) else {} do
		if id ~= WORLD.first then
			table.insert(out, id)
		end
	end
	return out
end

function HomeService.send(player: Player)
	Net.event("HomeUpdate"):FireClient(player, HomeService.snapshot(player))
end

-- Called by InventoryService.buy inside its save update, right after a purchase: a new piece goes in
-- its spot (what stood there stays owned, in storage); a decoration takes the first free place of its
-- kind, if there is one. (Home buying) `homeId` and `placeId`: where the player bought it for; without
-- them, the home they live in. Returns whether it was placed.
function HomeService.autoPlace(data: any, item: any, homeId: string?, placeId: string?): boolean
	return HomeSave.autoPlace(data, WORLD, item, homeId, placeId)
end

-- ("Place", placeId, itemId): an owned piece in its place. ("Clear", placeId): put it away.
-- ("Restore"): the home's own furniture back (every piece stays owned). `homeId`: which of their homes;
-- without it, the one they live in. `from`: the other home a piece was taken from.
function HomeService.act(
	player: Player,
	action: string,
	placeId: string?,
	itemId: string?,
	homeId: string?
): Result
	local result: Result = { ok = false, message = "Unknown action" }
	local updated = PlayerDataService.update(player, function(data)
		local ok, why, from = false, "Unknown" :: string?, nil :: string?
		if action == "Place" and placeId and itemId then
			ok, why, from = HomeSave.place(data, WORLD, homeId, placeId, itemId)
		elseif action == "Clear" and placeId then
			ok, why = HomeSave.clear(data, WORLD, homeId, placeId)
		elseif action == "Restore" then
			ok, why = HomeSave.restore(data, WORLD, homeId)
		else
			return
		end
		result =
			{ ok = ok, message = if ok then nil else MESSAGES[why or ""] or "Can't place that", from = from }
	end)
	if not updated then
		return { ok = false, message = "Your save is still loading" }
	end
	if result.ok then
		HomeService.send(player)
	end
	return result
end

----------------------------------------------------------------------------------------------------
-- Pieces on demand: a player's screen asks for the furniture it needs (its home, a preview, a
-- product picture) and gets a copy in PlayerGui.HomePieces, which only that player receives. No one
-- loads the whole catalog; the screen gives back what it no longer needs (client Pieces).
----------------------------------------------------------------------------------------------------

HomeService.MAX_PIECES = 32 -- held by one player's screen at a time (it keeps about 22 at most)

-- Prop names a screen may ask for: the models of furniture on sale.
local SENDABLE: { [string]: boolean } = {}
for _, item in Items.LIST do
	-- furniture, and (Milestone 7.3) 3D clothing for its pictures
	if (item.category == "Furniture" or (item :: any).wear) and item.model then
		SENDABLE[item.model] = true
	end
end

local function holderOf(player: Player): ScreenGui?
	local gui = player:FindFirstChildOfClass("PlayerGui")
	if not gui then
		return nil
	end
	local holder = gui:FindFirstChild("HomePieces")
	if not holder then
		local made = Instance.new("ScreenGui")
		made.Name = "HomePieces"
		made.Enabled = false -- only a store: nothing in it is ever drawn
		made.ResetOnSpawn = false
		made.Parent = gui
		holder = made
	end
	return holder :: ScreenGui
end

-- Copies the asked-for pieces to the player (those not already there). Returns the names sent or
-- already held, in the order asked.
function HomeService.sendPieces(player: Player, names: { string }): { string }
	local holder = holderOf(player)
	local out = {}
	if not holder then
		return out
	end
	local held = #holder:GetChildren()
	for _, name in names do
		if SENDABLE[name] then
			if holder:FindFirstChild(name) then
				table.insert(out, name)
			elseif held < HomeService.MAX_PIECES then
				local template = PropService.homePiece(name)
				if template then
					template:Clone().Parent = holder
					held += 1
					table.insert(out, name)
				end
			end
		end
	end
	return out
end

function HomeService.releasePieces(player: Player, names: { string })
	local holder = holderOf(player)
	if not holder then
		return
	end
	for _, name in names do
		local piece = holder:FindFirstChild(name)
		if piece then
			piece:Destroy()
		end
	end
end

local function nameList(raw: unknown, max: number): { string }?
	if type(raw) ~= "table" then
		return nil
	end
	local out = {}
	for i, v in raw :: { any } do
		if type(i) ~= "number" or type(v) ~= "string" or #v > 64 or #out >= max then
			return nil
		end
		table.insert(out, v)
	end
	return out
end

function HomeService.Start()
	local pieceLimiter = RateLimiter.new(20, 8)
	local releaseLimiter = RateLimiter.new(30, 10) -- giving back is cheap; never hold pieces back
	Net.func("RequestPieces").OnServerInvoke = function(player: Player, raw: unknown)
		local names = nameList(raw, 12)
		if not names then
			return {}
		end
		if not pieceLimiter:allow(player) then
			return nil -- busy: the screen asks again shortly
		end
		-- (playtest 2026-12-13) build just these pieces now, side by side, instead of waiting for
		-- the whole catalogue (about 15 s on a new server); the rest builds in the background
		local me = coroutine.running()
		local left, waiting = 0, false
		for _, name in names do
			if SENDABLE[name] and not PropService.homePiece(name) then
				left += 1
				task.spawn(function()
					PropService.ensureHomePiece(name)
					left -= 1
					if left == 0 and waiting then
						task.spawn(me)
					end
				end)
			end
		end
		if left > 0 then
			waiting = true
			coroutine.yield()
		end
		return HomeService.sendPieces(player, names)
	end
	Net.event("ReleasePieces").OnServerEvent:Connect(function(player: Player, raw: unknown)
		local names = nameList(raw, 24)
		if names and releaseLimiter:allow(player) then
			HomeService.releasePieces(player, names)
		end
	end)

	local getLimiter = RateLimiter.new(3, 0.5)
	local actionLimiter = RateLimiter.new(6, 2)

	Net.func("GetHome").OnServerInvoke = function(player: Player)
		if not getLimiter:allow(player) then
			return nil
		end
		return HomeService.snapshot(player)
	end

	Net.func("HomeAction").OnServerInvoke = function(
		player: Player,
		action: unknown,
		a: unknown,
		b: unknown,
		homeId: unknown
	)
		if type(action) ~= "string" or (action ~= "Place" and action ~= "Clear" and action ~= "Restore") then
			return { ok = false, message = "Unknown action" }
		end
		if
			(a ~= nil and (type(a) ~= "string" or #a > 64))
			or (b ~= nil and (type(b) ~= "string" or #b > 64))
			or (homeId ~= nil and (type(homeId) ~= "string" or #homeId > 64))
		then
			return { ok = false, message = "Unknown action" }
		end
		if not actionLimiter:allow(player) then
			return { ok = false, message = "One moment" }
		end
		return HomeService.act(player, action, a :: string?, b :: string?, homeId :: string?)
	end

	-- A save's homes are put right once when it loads (a piece no longer sold, a place that moved).
	PlayerDataService.onLoaded(function(player)
		PlayerDataService.update(player, function(data)
			HomeSave.settle(data, WORLD)
		end)
		HomeService.send(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		getLimiter:forget(player)
		actionLimiter:forget(player)
		pieceLimiter:forget(player)
		releaseLimiter:forget(player)
	end)
end

return HomeService
