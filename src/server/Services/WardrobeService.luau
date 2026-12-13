-- The Wardrobe (Milestone 7.3; docs/gameplay/CLOTHING_DESIGNS.md): what each player wears from
-- Threads, saved (Data Wardrobe.Worn, Util/Outfit) and put on their character here on the server,
-- so everyone sees it (Dresser).
--
-- The client only sends an item id, a slot or "on"/"off". Ownership, the slot and the piece are
-- checked here. One piece per slot: wearing a cap takes off the beanie. "Restore" (My own avatar)
-- takes off everything from Threads at once; the player's own avatar was never changed, so it's
-- exactly as it was. A preview puts one piece on for a minute and is never saved.
--
-- "Hide my hair under hats" (Data Wardrobe.HideHair, off by default) is the player's own choice,
-- saved like the outfit: while a head piece is on, their hair is hidden (never removed), and it
-- shows again the moment the hat comes off or they go back to their own avatar.
--
-- Clothing is cosmetic only: nothing here touches pay, XP, skill XP, reputation, Fitness, speed or
-- collision. The level 10 cap is given here, once, to anyone at level 10 (on reaching it or on
-- joining; Lifestyle.GRANTS_ON, on since Phase 7.5, with ProfessionalService's milestone). It's
-- owned, never put on: the player chooses to wear it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local Net = require(ReplicatedStorage.Shared.Net)
local Outfit = require(ReplicatedStorage.Shared.Util.Outfit)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local Inventory = require(script.Parent.Parent.Data.Inventory)
local Dresser = require(script.Parent.Dresser)
local InventoryService = require(script.Parent.InventoryService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local PropService = require(script.Parent.PropService)

local WardrobeService = {}

WardrobeService.PREVIEW_SECONDS = 60

export type Result = { ok: boolean, message: string?, preview: string? }

-- A piece on for a minute, per player (not saved). token: a newer preview ends the older one's timer.
local previews: { [Player]: { item: any, token: number } } = {}
local nextToken = 0

local function wardrobeOf(data: any): any
	if type(data.Wardrobe) ~= "table" then
		data.Wardrobe = { Worn = {}, HideHair = false }
	end
	if type(data.Wardrobe.Worn) ~= "table" then
		data.Wardrobe.Worn = {}
	end
	return data.Wardrobe
end

local function wornOf(data: any): Outfit.Worn
	return wardrobeOf(data).Worn
end

-- The saved outfit, with anything no longer owned or wearable dropped.
local function cleaned(data: any): Outfit.Worn
	return Outfit.clean(wornOf(data), Lifestyle.WEAR_SLOTS, Lifestyle.get, function(item)
		return Inventory.owns(data, item)
	end)
end

-- Puts the saved outfit (and any preview) on the player's character.
function WardrobeService.dress(player: Player, given: Model?)
	local character = given or player.Character
	local data = PlayerDataService.get(player)
	if not (character and data) then
		return
	end
	-- the 3D clothing meshes (built once, after the world, before the furniture)
	PropService.waitForWearPieces()
	-- A new body can arrive before it's the player's character or in the world: wait briefly.
	local waited = 0
	while (player.Character ~= character or not character.Parent) and waited < 5 do
		waited += task.wait(0.1)
	end
	if player.Character ~= character or not character.Parent then
		return
	end
	local worn = cleaned(data)
	local preview = previews[player]
	if preview then
		worn = Outfit.withPreview(worn, preview.item)
	end
	Dresser.dress(
		character,
		Outfit.pieces(worn, Lifestyle.WEAR_SLOTS, Lifestyle.get),
		PropService.homePiece,
		{ hideHair = wardrobeOf(data).HideHair == true }
	)
end

local function endPreview(player: Player)
	previews[player] = nil
end

-- Gives the pieces due at the player's level (the level 10 cap), once, free (no Bank entry). Only
-- while given pieces are switched on (Lifestyle.GRANTS_ON, on since Phase 7.5).
function WardrobeService.grant(player: Player): { string }
	local given: { string } = {}
	local level = player:GetAttribute("Level")
	if not Lifestyle.GRANTS_ON or type(level) ~= "number" then
		return given
	end
	PlayerDataService.update(player, function(data)
		local due = Outfit.grantsDue(Lifestyle.ITEMS, level, function(item)
			return Inventory.owns(data, item)
		end)
		for _, item in due do
			data.Inventory.Items[item.id] = { boughtAt = os.time(), price = 0 }
			table.insert(given, item.id)
		end
	end)
	if #given > 0 then
		InventoryService.refresh(player)
	end
	return given
end

local MESSAGES = {
	[Outfit.REASONS.Unknown] = "Unknown item",
	[Outfit.REASONS.NotWearable] = "That can't be worn yet",
	[Outfit.REASONS.NotOwned] = "You don't own this yet",
	[Outfit.REASONS.NotWorn] = "Nothing to take off there",
}

-- One Wardrobe action. Returns { ok, message?, preview? }.
function WardrobeService.act(player: Player, action: string, arg: string?): Result
	local item = if arg then Lifestyle.get(arg) else nil
	if action == "Preview" then
		if not Outfit.isWearable(item) then
			return { ok = false, message = MESSAGES.NotWearable }
		end
		nextToken += 1
		local token = nextToken
		previews[player] = { item = item, token = token }
		task.spawn(WardrobeService.dress, player)
		task.delay(WardrobeService.PREVIEW_SECONDS, function()
			local p = previews[player]
			if p and p.token == token then
				endPreview(player)
				WardrobeService.dress(player)
			end
		end)
		return { ok = true, preview = (item :: any).id }
	elseif action == "EndPreview" then
		endPreview(player)
		task.spawn(WardrobeService.dress, player)
		return { ok = true }
	elseif action == "HideHair" then
		if arg ~= "on" and arg ~= "off" then
			return { ok = false, message = "Couldn't change that" }
		end
		local updated = PlayerDataService.update(player, function(data)
			wardrobeOf(data).HideHair = arg == "on"
		end)
		if not updated then
			return { ok = false, message = "Your save is still loading" }
		end
		task.spawn(WardrobeService.dress, player)
		InventoryService.refresh(player)
		return { ok = true }
	end

	local ok, reason = false, Outfit.REASONS.Unknown :: string?
	local updated = PlayerDataService.update(player, function(data)
		local worn = wornOf(data)
		if action == "Wear" then
			ok, reason = Outfit.wear(worn, item, item ~= nil and Inventory.owns(data, item :: any))
		elseif action == "Remove" then
			ok, reason = Outfit.remove(worn, arg)
		elseif action == "Restore" then
			Outfit.restore(worn)
			ok, reason = true, nil
		end
	end)
	if not updated then
		return { ok = false, message = "Your save is still loading" }
	end
	if not ok then
		return { ok = false, message = MESSAGES[reason or ""] or "Couldn't change that" }
	end
	endPreview(player) -- a real change ends any try-on
	task.spawn(WardrobeService.dress, player)
	InventoryService.refresh(player)
	return { ok = true }
end

local ACTIONS =
	{ Wear = true, Remove = true, Restore = true, Preview = true, EndPreview = true, HideHair = true }

function WardrobeService.Start()
	local limiter = RateLimiter.new(10, 3)
	Net.func("WardrobeAction").OnServerInvoke = function(player: Player, action: unknown, arg: unknown)
		if type(action) ~= "string" or not ACTIONS[action] then
			return { ok = false, message = "Unknown action" }
		end
		if arg ~= nil and (type(arg) ~= "string" or #arg > 64) then
			return { ok = false, message = "Unknown item" }
		end
		if not limiter:allow(player) then
			return { ok = false, message = "One moment" }
		end
		return WardrobeService.act(player, action, arg :: string?)
	end

	InventoryService.onBought(function(player, item)
		if (item :: any).wear then
			endPreview(player)
			WardrobeService.dress(player)
		end
	end)

	local function watch(player: Player)
		-- dressed on every spawn, once the avatar's own look has loaded (so it's never overwritten).
		-- The event can fire before player.Character is the new body, so dress the body it names.
		player.CharacterAppearanceLoaded:Connect(function(character: Model)
			WardrobeService.dress(player, character)
		end)
		player:GetAttributeChangedSignal("Level"):Connect(function()
			WardrobeService.grant(player)
		end)
	end
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		previews[player] = nil
		limiter:forget(player)
	end)

	PlayerDataService.onLoaded(function(player)
		WardrobeService.grant(player) -- players already at level 10 get the cap too
		if player.Character and player:HasAppearanceLoaded() then
			WardrobeService.dress(player)
		end
	end)
end

return WardrobeService
