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

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Shared.Config.Items)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local Net = require(ReplicatedStorage.Shared.Net)
local HomeLayout = require(ReplicatedStorage.Shared.Util.HomeLayout)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local Inventory = require(script.Parent.Parent.Data.Inventory)
local PlayerDataService = require(script.Parent.PlayerDataService)
local PropService = require(script.Parent.PropService)

local HomeService = {}

export type Result = { ok: boolean, message: string? }

local MESSAGES = {
	WrongPlace = "That doesn't go there",
	NotOwned = "You don't own that yet",
	NoPlace = "There's no such place in your home",
	NotFurniture = "That isn't furniture",
}

local function getItem(id: string): any
	return Items.get(id)
end

local function ownsIn(data: any): (string) -> boolean
	return function(id: string): boolean
		local item = Items.get(id)
		return item ~= nil and Inventory.owns(data, item)
	end
end

-- The player's home and its layout, made right: a home this server can show, and a layout with only
-- owned pieces in places that fit them (a piece taken out of the catalog is simply left in storage).
-- A saved home it doesn't know stays saved (HomeLayout.shown), and so does that home's layout.
local function homeOf(data: any): (any, HomeLayout.Layout)
	local homes = data.Homes
	local home, keep = HomeLayout.shown(homes.Current, Lifestyle.home, Lifestyle.FIRST_HOME)
	if not keep then
		homes.Current = home.id
	end
	local layout = HomeLayout.clean(homes.Layouts[home.id], home, getItem, ownsIn(data))
	homes.Layouts[home.id] = layout
	return home, layout
end

-- What the player's screen needs: the home they live in (as this server can show it), and what
-- stands where.
function HomeService.snapshot(player: Player): any
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local home = HomeLayout.shown(data.Homes.Current, Lifestyle.home, Lifestyle.FIRST_HOME)
	local layout = data.Homes.Layouts[home.id] or HomeLayout.empty()
	return { current = home.id, spots = table.clone(layout.Spots), decor = table.clone(layout.Decor) }
end

function HomeService.send(player: Player)
	Net.event("HomeUpdate"):FireClient(player, HomeService.snapshot(player))
end

-- Called by InventoryService.buy inside its save update, right after a purchase: a new piece goes in
-- its spot (what stood there stays owned, in storage); a decoration takes the first free place of its
-- kind, if there is one. Returns whether it was placed.
function HomeService.autoPlace(data: any, item: any): boolean
	if type(item) ~= "table" or item.category ~= "Furniture" then
		return false
	end
	local home, layout = homeOf(data)
	if item.spot then
		return (HomeLayout.place(layout, home, item, item.spot, true))
	end
	for _, place in home.decor do
		if place.kind == item.decor and not layout.Decor[place.id] then
			return (HomeLayout.place(layout, home, item, place.id, true))
		end
	end
	return false
end

-- ("Place", placeId, itemId): an owned piece in its place. ("Clear", placeId): put it away.
-- ("Restore"): the home's own furniture back (every piece stays owned).
function HomeService.act(player: Player, action: string, placeId: string?, itemId: string?): Result
	local result: Result = { ok = false, message = "Unknown action" }
	local updated = PlayerDataService.update(player, function(data)
		local home, layout = homeOf(data)
		if action == "Place" and placeId and itemId then
			local item = Items.get(itemId)
			local owned = item ~= nil and Inventory.owns(data, item)
			local ok, why = HomeLayout.place(layout, home, item, placeId, owned)
			result = { ok = ok, message = if ok then nil else MESSAGES[why or ""] or "Can't place that" }
		elseif action == "Clear" and placeId then
			HomeLayout.remove(layout, placeId)
			result = { ok = true }
		elseif action == "Restore" then
			data.Homes.Layouts[home.id] = HomeLayout.empty()
			result = { ok = true }
		end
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

	Net.func("HomeAction").OnServerInvoke = function(player: Player, action: unknown, a: unknown, b: unknown)
		if type(action) ~= "string" or (action ~= "Place" and action ~= "Clear" and action ~= "Restore") then
			return { ok = false, message = "Unknown action" }
		end
		if
			(a ~= nil and (type(a) ~= "string" or #a > 64)) or (b ~= nil and (type(b) ~= "string" or #b > 64))
		then
			return { ok = false, message = "Unknown action" }
		end
		if not actionLimiter:allow(player) then
			return { ok = false, message = "One moment" }
		end
		return HomeService.act(player, action, a :: string?, b :: string?)
	end

	-- A save's layout is cleaned once when it loads (a piece no longer sold, a place that moved).
	PlayerDataService.onLoaded(function(player)
		PlayerDataService.update(player, function(data)
			homeOf(data)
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
