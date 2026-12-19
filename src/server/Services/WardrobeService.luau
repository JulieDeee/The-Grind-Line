-- The Wardrobe (Milestone 7.3; docs/gameplay/CLOTHING_DESIGNS.md): what each player wears from
-- Threads, saved (Data Wardrobe.Worn, Util/Outfit) and put on their character here on the server,
-- so everyone sees it (Dresser).
--
-- The client only sends an item id, a slot or "on"/"off". Ownership, the slot and the piece are
-- checked here. One piece per slot: wearing a cap takes off the beanie. "Restore" (My own avatar)
-- takes off everything from Threads at once; the player's own avatar was never changed, so it's
-- exactly as it was. A preview puts one piece on for a minute and is never saved.
--
-- "Your hair under hats" (F07.3; Data Wardrobe.HatHair, "Keep" or "Hide", Hide unless chosen) is
-- the player's own choice, saved like the outfit: while a Threads hat is on, their hair is hidden
-- (never removed) unless they keep it, and it shows again the moment the hat comes off or they go
-- back to their own avatar. (7.3's "Hide my hair under hats" switch, off by default, hid big hair's
-- hats: F07.2.)
--
-- (F07.3) Safe changes:
--   * each player's screen loads the Threads clothing when they join (all of it while the catalog is
--     small, else their own outfit first: Util/ClothingPlan, WardrobeLoad "Mine") and says when it
--     has (ClothingLoader, WardrobeLoad "Ready"); a saved outfit waits for it, so a layered top
--     never comes off before the Threads top can be drawn (F07.2's see-through torso). Each
--     character's ThreadsWearing lists what it wears, so other screens load that too;
--   * a piece whose picture failed on the wearer's screen, or a classic top or pants on a body that
--     can't show it (Util/ClassicFit), stays off and the player's own clothes stay on;
--   * fast taps: the newest change wins, an older one still waiting is dropped.
--
-- (Part R) Each character's ThreadsOn lists what is actually on its body after each dressing
-- (Dresser), and the phone says "Wearing" only for those: a saved piece that isn't on says so. The
-- lists are written short (Util/ClothingPlan.encode): Roblox refuses attribute text over 50
-- characters, and the refusal stopped every outfit of three or more pieces from going on (v86).
--
-- Clothing is cosmetic only: nothing here touches pay, XP, skill XP, reputation, Fitness, speed or
-- collision. The level 10 cap is given here, once, to anyone at level 10 (on reaching it or on
-- joining; Lifestyle.GRANTS_ON, on since Phase 7.5, with ProfessionalService's milestone). It's
-- owned, never put on: the player chooses to wear it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local ClassicFit = require(ReplicatedStorage.Shared.Util.ClassicFit)
local OwnClothes = require(ReplicatedStorage.Shared.Util.OwnClothes)
local ClothingPlan = require(ReplicatedStorage.Shared.Util.ClothingPlan)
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

-- (F07.3) Each player's screen: whether it has loaded the Threads pictures, and which failed.
WardrobeService.READY_WAIT = 10 -- longest a saved outfit waits for the screen, in seconds
local screens: { [Player]: { ready: boolean, failed: { [string]: boolean } } } = {}
-- (F07.3) The newest dressing per player: an older one still waiting is dropped.
local generation: { [Player]: number } = {}
-- (F07.3) The 3D pieces' meshes and textures, for screens to load at join (built once).
type PieceContent = { mesh: { string }, image: { string } }
local assetList: { [string]: PieceContent }? = nil
-- (Part R) The wearable pieces' numbering for the short lists (ClothingPlan.encode).
local ORDER = ClothingPlan.order(Lifestyle.ITEMS)

-- (Part R) An attribute set so it can never stop the dressing.
local function mark(target: Instance, name: string, value: any)
	local ok, err = pcall(function()
		target:SetAttribute(name, value)
	end)
	if not ok then
		warn(`[Wardrobe] {name}: {err}`)
		-- (2026-12-19) never leave the last value standing: the phone would read an old list
		pcall(function()
			target:SetAttribute(name, nil)
		end)
	end
end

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

-- (F07.3) "Hide" (the default) or "Keep": the player's hair under a Threads hat.
local function hairOf(data: any): string
	return if wardrobeOf(data).HatHair == "Keep" then "Keep" else "Hide"
end

-- Puts the saved outfit (and any preview) on the player's character.
function WardrobeService.dress(player: Player, given: Model?)
	local character = given or player.Character
	local data = PlayerDataService.get(player)
	if not (character and data) then
		return
	end
	generation[player] = (generation[player] or 0) + 1
	local mine = generation[player]
	-- the 3D clothing meshes (built once, after the world, before the furniture)
	PropService.waitForWearPieces()
	-- (F07.3) the player's screen has the Threads pictures (or has given up on them)
	local waitedReady = 0
	while
		not (screens[player] and screens[player].ready)
		and waitedReady < WardrobeService.READY_WAIT
		and player.Parent
	do
		waitedReady += task.wait(0.1)
	end
	-- A new body can arrive before it's the player's character or in the world: wait briefly.
	local waited = 0
	while (player.Character ~= character or not character.Parent) and waited < 5 do
		waited += task.wait(0.1)
	end
	if player.Character ~= character or not character.Parent then
		return
	end
	if generation[player] ~= mine then
		return -- a newer change is on its way: it puts on the latest outfit
	end
	local worn = cleaned(data)
	local preview = previews[player]
	if preview then
		worn = Outfit.withPreview(worn, preview.item)
	end
	local pieces = Outfit.pieces(worn, Lifestyle.WEAR_SLOTS, Lifestyle.get)
	-- (F07.3) what this character wears, for other screens to load (ClothingLoader; set before the
	-- change so they start at once)
	local ids: { string } = {}
	for _, piece in pieces do
		table.insert(ids, piece.id)
	end
	mark(character, "ThreadsWearing", ClothingPlan.encode(ids, ORDER))
	local screen = screens[player]
	local done, result, _, on = pcall(Dresser.dress, character, pieces, PropService.homePiece, {
		hideHair = hairOf(data) == "Hide",
		hair = hairOf(data),
		skip = if screen then screen.failed else nil,
	})
	if not done then
		warn(`[Wardrobe] dressing {player.Name}: {result}`)
		on = {}
	end
	-- (Part R) what is actually on the body: the phone says "Wearing" only for these
	mark(character, "ThreadsOn", ClothingPlan.encode(on, ORDER))
	-- (2026-12-19) nothing more on the Player: its attributes share 1,024 bytes with every other
	-- department's, and the testing notes that were here (ThreadsLeftOff, ThreadsScreenWait) were
	-- never read
end

-- (F07.3) The 3D pieces' meshes and textures, item id -> { mesh = ids, image = ids }
-- (ClothingLoader loads them; it needs to know which is which: a bare id is guessed wrong).
function WardrobeService.assets(): { [string]: PieceContent }
	if assetList then
		return assetList
	end
	PropService.waitForWearPieces()
	local out: { [string]: PieceContent } = {}
	for _, item in Lifestyle.ITEMS do
		local piece = item :: any
		local template = piece.wear and piece.model and PropService.homePiece(piece.model)
		if template then
			local content: PieceContent = { mesh = {}, image = {} }
			local function add(list: { string }, value: unknown)
				if type(value) == "string" and value ~= "" and not table.find(list, value) then
					table.insert(list, value)
				end
			end
			local all = template:GetDescendants()
			table.insert(all, template)
			for _, d in all do
				if d:IsA("MeshPart") then
					add(content.mesh, d.MeshId)
					add(content.image, d.TextureID)
				elseif d:IsA("SurfaceAppearance") then
					for _, key in { "ColorMap", "NormalMap", "RoughnessMap", "MetalnessMap" } do
						pcall(function()
							add(content.image, (d :: any)[key])
						end)
					end
				end
			end
			out[piece.id] = content
		end
	end
	assetList = out
	return out
end

-- (F07.3) Why a piece can't go on this player now, or nil.
local function unfit(player: Player, item: any): string?
	if ClassicFit.blocks(player.Character, item) then
		return ClassicFit.MESSAGE
	end
	-- (2026-12-19) nor one the player's own clothes, kept on, would hide (Util/OwnClothes)
	if OwnClothes.hides(player.Character, item) then
		return OwnClothes.MESSAGE
	end
	local screen = screens[player]
	if screen and type(item) == "table" and screen.failed[item.id] then
		return "That piece hasn't loaded on your screen. Try again in a moment."
	end
	return nil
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
		local why = unfit(player, item)
		if why then
			return { ok = false, message = why }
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
			local wardrobe = wardrobeOf(data)
			wardrobe.HatHair = if arg == "on" then "Hide" else "Keep"
			wardrobe.HideHair = arg == "on" -- (7.3's switch, kept in step)
		end)
		if not updated then
			return { ok = false, message = "Your save is still loading" }
		end
		task.spawn(WardrobeService.dress, player)
		InventoryService.refresh(player)
		return { ok = true }
	end

	if action == "Wear" and item then
		local why = unfit(player, item)
		if why then
			return { ok = false, message = why } -- owned, and still owned: only not put on
		end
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

	-- (F07.3) Each screen asks for the 3D pieces' content to load, then says when it's ready.
	local loadLimiter = RateLimiter.new(6, 10)
	Net.func("WardrobeLoad").OnServerInvoke = function(player: Player, what: unknown, list: unknown)
		if not loadLimiter:allow(player) then
			return nil
		end
		if what == "Assets" then
			return WardrobeService.assets()
		elseif what == "Mine" then
			-- (F07.3) a large catalog: the screen loads this player's own outfit first, then what they own
			local waited = 0
			while not PlayerDataService.isLoaded(player) and waited < 8 and player.Parent do
				waited += task.wait(0.2)
			end
			local data = PlayerDataService.get(player)
			if not data then
				return nil
			end
			local worn: { string } = {}
			for _, piece in Outfit.pieces(cleaned(data), Lifestyle.WEAR_SLOTS, Lifestyle.get) do
				table.insert(worn, piece.id)
			end
			local owned: { string } = {}
			for _, item in Lifestyle.ITEMS do
				local piece = item :: any
				if type(piece.wear) == "string" and Inventory.owns(data, piece) then
					table.insert(owned, piece.id)
				end
			end
			return { worn = worn, owned = owned }
		elseif what == "Ready" then
			local failed: { [string]: boolean } = {}
			if type(list) == "table" then
				for i, id in list :: { any } do
					if type(i) == "number" and i <= 32 and type(id) == "string" and Lifestyle.get(id) then
						failed[id] = true
					end
				end
			end
			local before = screens[player]
			screens[player] = { ready = true, failed = failed }
			-- a piece that failed before and has loaded since goes on now
			if before and before.ready then
				for id in before.failed do
					if not failed[id] then
						task.spawn(WardrobeService.dress, player)
						break
					end
				end
			end
			return true
		end
		return nil
	end

	-- (F07.3) Buying clothing no longer puts it on (the purchase card offers "Wear it now"), so a
	-- purchase changes nothing here; a piece being tried on stays on for the rest of its minute.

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
		screens[player] = nil
		generation[player] = nil
		limiter:forget(player)
		loadLimiter:forget(player)
	end)

	PlayerDataService.onLoaded(function(player)
		WardrobeService.grant(player) -- players already at level 10 get the cap too
		if player.Character and player:HasAppearanceLoaded() then
			WardrobeService.dress(player)
		end
	end)
end

return WardrobeService
