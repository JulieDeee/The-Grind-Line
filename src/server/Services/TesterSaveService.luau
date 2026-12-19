--!strict
-- The testers' shortcut (Level 11, approved by Julie 2026-12-19): a listed tester can play a test
-- save that starts at Level 10 or 11 (Data/TesterStart), and go back to their own save at any time.
-- The client's panel is TesterController.
--
--   * Where: Grind Line Test and Studio. Anywhere else (the live game) this does nothing at all:
--     nobody is a tester, no choice is read, and every save opens as it always has.
--   * Who: in Studio, everyone in the test (the local test players). In Grind Line Test, only the
--     accounts in the server-only setting ServerStorage's "LevelTesters" attribute: user ids,
--     separated by commas. Roblox refuses attribute text over 50 characters (Fashion, 2026-12-19),
--     about four ids, so more go in "LevelTesters2", "LevelTesters3" and so on, up to 9. It's never
--     in the code, the docs or anything sent to players.
--   * Never touching real progress: a test save has its own key (Data/SaveKeys). While a tester plays
--     it, their own save isn't opened, read or written. Their choice is kept in this service's own
--     small store ("TesterSaves"), never in a save. Every change is logged in the output.
--   * Changing save means a rejoin: the choice is stored, then the tester is teleported back into
--     the place (in Studio: stop and play again), and the next join opens the save chosen.
--   * Studio is shared by every department's session, all playing as the same account, so there a
--     test save opens for one play only: the play after it is on the usual Studio copy again,
--     unless "Continue" is pressed.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local TeleportService = game:GetService("TeleportService")

local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local SaveKeys = require(script.Parent.Parent.Data.SaveKeys)
local TesterStart = require(script.Parent.Parent.Data.TesterStart)

local TesterSaveService = {}

local TEST_PLACE_ID = 120349618372230 -- Grind Line Test
local STORE_NAME = "TesterSaves"
local IS_STUDIO = RunService:IsStudio()

type Seen = {
	stored: TesterStart.Choice?, -- what the store held on joining (or was set since)
	test: boolean, -- playing the test save now
}
local seen: { [Player]: Seen } = {}

local function enabled(): boolean
	return IS_STUDIO or game.PlaceId == TEST_PLACE_ID
end

local function isTester(player: Player): boolean
	if not enabled() then
		return false
	end
	if IS_STUDIO then
		return true
	end
	local lists: { string } = {}
	for i = 1, TesterStart.LIST_PARTS do
		local list = ServerStorage:GetAttribute(TesterStart.listName(i))
		if type(list) == "string" then
			table.insert(lists, list)
		end
	end
	return TesterStart.isListed(table.concat(lists, ","), player.UserId)
end

TesterSaveService.isTester = isTester

local function store(): DataStore
	return DataStoreService:GetDataStore(STORE_NAME)
end

local function log(player: Player, text: string)
	print(`[TesterSave] {player.Name}: {text}`)
end

-- The panel's state, sent to testers only.
local function send(player: Player, message: string?)
	local s = seen[player]
	if not s or not isTester(player) then
		return
	end
	local stored = s.stored
	Net.event("TesterSaveUpdate"):FireClient(player, {
		test = s.test,
		level = if stored then stored.level else nil, -- the test save's start, if there is one
		levels = TesterStart.levelsUpTo(Levels.MAX_LEVEL), -- (no Level 11 before version 6 is published)
		studio = IS_STUDIO,
		message = message,
	})
end

-- PlayerDataService, before opening a save: the test save's choice when this player is a tester
-- who chose it, otherwise nil (their own save). Yields (one store read, testers only). If the store
-- can't be read, their own save opens, as for anyone.
function TesterSaveService.choiceFor(player: Player): TesterStart.Choice?
	if not isTester(player) then
		return nil
	end
	local ok, value = pcall(function()
		return store():GetAsync(SaveKeys.testerChoice(player.UserId, IS_STUDIO))
	end)
	if not ok then
		warn(`[TesterSave] couldn't read {player.Name}'s choice, so their own save opens: {value}`)
		seen[player] = { stored = nil, test = false }
		return nil
	end
	local choice = TesterStart.choice(value)
	seen[player] = { stored = choice, test = choice ~= nil and choice.mode == "Test" }
	if IS_STUDIO and choice and choice.mode == "Test" then
		-- one play only in Studio (the next is the usual Studio copy); kept for Continue
		pcall(function()
			store():SetAsync(
				SaveKeys.testerChoice(player.UserId, true),
				{ mode = "Own", level = choice.level, startId = choice.startId }
			)
		end)
	end
	return if choice and choice.mode == "Test" then choice else nil
end

-- PlayerDataService, once the save is open: which one it is, for the panel and the output.
function TesterSaveService.opened(player: Player, choice: TesterStart.Choice?, fresh: boolean)
	if not isTester(player) then
		return
	end
	local s = seen[player] or { stored = choice, test = false }
	s.test = choice ~= nil
	seen[player] = s
	if choice then
		log(
			player,
			if fresh
				then `a new test save at Level {choice.level} (their own save isn't opened)`
				else `their Level {choice.level} test save (their own save isn't opened)`
		)
	end
	send(player)
end

-- Stores the choice for the next join, then rejoins.
local function choose(player: Player, choice: TesterStart.Choice, text: string)
	local ok, err = pcall(function()
		store():SetAsync(SaveKeys.testerChoice(player.UserId, IS_STUDIO), choice)
	end)
	if not ok then
		warn(`[TesterSave] couldn't store {player.Name}'s choice: {err}`)
		send(player, "Couldn't save the choice. Try again in a moment.")
		return
	end
	seen[player].stored = choice
	log(player, text)
	if IS_STUDIO then
		send(player, `{text}. Stop and play again to open it (in Studio, for that play only).`)
		return
	end
	send(player, `{text}. Rejoining…`)
	local teleported, terr = pcall(function()
		TeleportService:TeleportAsync(game.PlaceId, { player })
	end)
	if not teleported then
		warn(`[TesterSave] couldn't rejoin {player.Name}: {terr}`)
		player:Kick(`{text}. Rejoin the game to open it.`)
	end
end

local ACTIONS: { [string]: (player: Player, s: Seen, arg: unknown) -> () } = {
	Hello = function(player)
		send(player)
	end,
	-- A new test save at a level: its next join starts it afresh.
	New = function(player, _s, level)
		if not TesterStart.isLevel(level) or (level :: number) > Levels.MAX_LEVEL then
			return
		end
		local n = level :: number
		choose(player, { mode = "Test", level = n, startId = os.time() }, `A new Level {n} test save`)
	end,
	-- Back to the test save already started.
	Continue = function(player, s)
		local stored = s.stored
		if s.test or not stored then
			return
		end
		choose(
			player,
			{ mode = "Test", level = stored.level, startId = stored.startId },
			`Back to the Level {stored.level} test save`
		)
	end,
	-- Back to their own save (the test save is kept for Continue).
	Own = function(player, s)
		local stored = s.stored
		if not s.test or not stored then
			return
		end
		choose(
			player,
			{ mode = "Own", level = stored.level, startId = stored.startId },
			"Back to your own save"
		)
	end,
}

function TesterSaveService.Start()
	local limiter = RateLimiter.new(3, 1)
	-- connected everywhere, so every client's one "Hello" is taken (and dropped) even in the live game
	Net.event("TesterSave").OnServerEvent:Connect(function(player: Player, action: unknown, arg: unknown)
		if not enabled() or type(action) ~= "string" or not limiter:allow(player) or not isTester(player) then
			return
		end
		local s = seen[player]
		local fn = ACTIONS[action]
		if not s or not fn then
			return
		end
		fn(player, s, arg)
	end)
	Players.PlayerRemoving:Connect(function(player)
		seen[player] = nil
	end)
end

return TesterSaveService
