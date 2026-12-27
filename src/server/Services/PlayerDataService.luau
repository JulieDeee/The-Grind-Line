-- Loads, saves and exposes player data using ProfileStore (session-locked, auto-saving).
--
-- Other services must change data only through PlayerDataService.update(), which also
-- republishes the HUD attributes (Cash, Level, Stars...) that replicate to the client.
--
-- Safety rules:
--   * If a profile can't be loaded, the player is kicked. We never let them play on
--     default data, because that could later overwrite their real save.
--   * Data saved by a newer server version is never touched by an older server.
--   * In Studio without "Enable Studio Access to API Services", ProfileStore uses an
--     in-memory mock store automatically (data resets when the test session ends).
--   * (Level 11, 2026-12-19) Studio never writes a real save. It plays as the developer's own
--     account, so it opens its own copy of each save, made from the real one, which it only reads
--     (Data/SaveKeys). The published game opens the real saves, as before.
--   * (Level 11, the testers' shortcut, 2026-12-19) A listed tester in Grind Line Test (or anyone in
--     Studio) who chose a test save plays one that starts at Level 10 or 11 (TesterSaveService,
--     Data/TesterStart). Their own save isn't opened at all meanwhile. Nobody else is affected.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ProfileStore = require(ServerStorage:WaitForChild("ServerPackages"):WaitForChild("ProfileStore"))
local Fitness = require(ReplicatedStorage.Shared.Config.Fitness)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local Net = require(ReplicatedStorage.Shared.Net)
local Invites = require(ReplicatedStorage.Shared.Util.Invites)
local PlayerAttributes = require(ReplicatedStorage.Shared.Util.PlayerAttributes)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local Migrations = require(script.Parent.Parent.Data.Migrations)
local Inventory = require(script.Parent.Parent.Data.Inventory)
local SaveKeys = require(script.Parent.Parent.Data.SaveKeys)
local StudioReceipt = require(script.Parent.Parent.Data.StudioReceipt)
local Template = require(script.Parent.Parent.Data.Template)
local TesterStart = require(script.Parent.Parent.Data.TesterStart)
local V5Start = require(script.Parent.Parent.Data.V5Start)
local TesterSaveService = require(script.Parent.TesterSaveService)

export type PlayerData = Template.PlayerData

local STORE_NAME = "PlayerData"
local IS_STUDIO = RunService:IsStudio()

local MSG_LOAD_FAILED =
	"We couldn't load your Grind Line save. Your progress is safe — please rejoin in a moment."
local MSG_SESSION_TAKEN = "Your save was opened on another server. Please rejoin."
local MSG_NEWER_DATA = "This server is out of date. Please rejoin to get the latest version."

local PlayerDataService = {}

local store
local profiles: { [Player]: any } = {}
local loadedCallbacks: { (player: Player, data: PlayerData) -> () } = {}
-- (Milestone 7A) callback(player) as the player leaves, just before their save is written and
-- released (and on a server shutdown, best effort): anything owed then (a partial delivery route)
-- goes into that save. Must not yield.
local releaseCallbacks: { (player: Player) -> () } = {}

-- (Milestone 11.6) Players whose before-release work has run (once per session).
local released: { [Player]: boolean } = {}

local function beforeRelease(player: Player)
	if released[player] then
		return
	end
	released[player] = true
	for _, callback in releaseCallbacks do
		local ok, problem = pcall(callback, player)
		if not ok then
			warn(`[PlayerDataService] before release: {problem}`)
		end
	end
end

-- (2026-12-19) Every write goes through PlayerAttributes.set, which can't throw: on a full Player
-- a refused write used to stop the job completion or purchase that called `update`, after its data
-- change had landed. Each name is in Util/PlayerAttributes' budget. (No SkillXP_ attributes since
-- 2026-12-19: nothing read them, as the Skills app asks the server, and they cost about 270 bytes.)
local function publishAttributes(player: Player, data: PlayerData)
	local info = Levels.ofData(data)
	local set = PlayerAttributes.set
	set(player, "Cash", data.Cash)
	set(player, "Level", info.level)
	set(player, "XPIntoLevel", info.xpIntoLevel)
	set(player, "XPForNext", info.xpForNext)
	-- Set last: the client HUD refreshes the level display when TotalXP changes.
	set(player, "TotalXP", data.TotalXP)
	set(player, "Stars", data.Stars)
	set(player, "Vibrate", data.Settings.Vibrate)
	set(player, "EventReminders", data.Settings.EventReminders ~= false)
	-- (7B) the phone's layout settings
	set(player, "RotatePortrait", data.Settings.RotatePortrait ~= false)
	set(player, "PhoneExpanded", data.Settings.PhoneExpanded == true)
	-- (Milestone 8) who can invite me, and career earnings on my profile
	set(player, "InviteFrom", Invites.setting(data.Settings.InviteFrom))
	set(player, "ShowEarnings", data.Settings.ShowEarnings == true)
	-- Fitness (Milestone 5A.3): the level first, as MovementService picks up the speed when
	-- FitnessXP changes.
	local fitnessXp = data.Fitness and data.Fitness.XP or 0
	set(player, "FitnessLevel", Fitness.fromXp(fitnessXp).level)
	set(player, "FitnessXP", fitnessXp)
end

-- (Level 11) Studio only: fills a fresh (or asked-for) Studio copy from the player's real save,
-- which is only read. True when the copy is ready to use; false if the real save couldn't be read,
-- so the copy is never played on template data and filled wrongly later.
local function fillStudioCopy(player: Player, profile: any): boolean
	if not SaveKeys.needsCopy(profile.Data) then
		return true
	end
	local ok, real = pcall(function()
		return store:GetAsync(SaveKeys.real(player.UserId))
	end)
	if not ok then
		warn(`[PlayerDataService] Studio: couldn't read the real save to copy it: {real}`)
		return false
	end
	if real ~= nil and type(real.Data) == "table" then
		SaveKeys.fill(profile.Data, real.Data, os.time())
		print(`[PlayerDataService] Studio: playing on a copy of the real save (it's never written)`)
	else
		profile.Data.StudioRecopy = nil
		print("[PlayerDataService] Studio: no real save to copy; a new Studio save")
	end
	return true
end

-- (2026-12-19) Studio only: a version 5 save to start the play on, if ServerStorage's
-- StudioV5Start attribute asks for one (Data/V5Start); nil otherwise.
local function studioV5Start(profile: any): V5Start.Spec?
	local value = ServerStorage:GetAttribute(V5Start.ATTRIBUTE)
	if value == nil then
		return nil
	end
	local spec = V5Start.parse(value)
	if not spec then
		warn(`[V5Start] can't read StudioV5Start "{tostring(value)}" (try "xp=4000"); a normal Studio save`)
		return nil
	end
	local slots = {}
	for _, id in V5Start.SAMPLE.items do
		local item = Items.get(id)
		if item then
			slots[id] = item.slot
		end
	end
	local contactIds = {}
	for id, npc in NPCs do
		if npc.district == nil and npc.jobs[1] ~= nil then
			table.insert(contactIds, id)
		end
	end
	table.sort(contactIds)
	local wear = nil
	for _, item in Lifestyle.forSale() do
		if item.category == "Clothing" and item.wear and (wear == nil or item.id < wear.id) then
			wear = { slot = item.wear :: string, id = item.id }
		end
	end
	-- ("full") a pro item in every tool slot, the longest id for each (Data/Inventory's tool rule),
	-- and every skill
	local tools: { [string]: string } = {}
	local skills: { string } = {}
	if spec.full then
		for _, skill in Skills.LIST do
			table.insert(skills, skill.id)
		end
		local best: { [string]: string } = {}
		for _, item in Items.LIST do
			if
				item.slot
				and not Inventory.isCosmetic(item)
				and not Inventory.isFitted(item)
				and not Items.isStandard(item)
			then
				local was = best[item.slot]
				if was == nil or #item.id > #was or (#item.id == #was and item.id < was) then
					best[item.slot] = item.id
				end
			end
		end
		for slot, id in best do
			tools[id] = slot
		end
	end
	local contact = contactIds[1]
	V5Start.fill(profile.Data, spec, {
		template = Template :: any,
		slots = slots,
		tools = tools,
		skills = skills,
		contact = if contact then { id = contact, job = NPCs[contact].jobs[1] } else nil,
		wear = wear,
		achievement = nil,
	}, os.time())
	print(
		`[V5Start] Studio: starting on a version 5 save ({spec.xp} XP, ${spec.cash}, {spec.stars} stars{if spec.full
			then ", a pro item in every tool slot and every skill"
			else ""}{if spec.fail then ", the update set to fail" else ""})`
	)
	return spec
end

-- (Level 11) A new test save's start (Data/TesterStart).
local function startTestSave(profile: any, choice: TesterStart.Choice)
	local slots = {}
	for _, id in TesterStart.ITEMS do
		local item = Items.get(id)
		if item then
			slots[id] = item.slot
		end
	end
	TesterStart.fill(
		profile.Data,
		choice,
		{ template = Template :: any, xpToNext = Levels.XP_TO_NEXT, npcs = NPCs :: any, slots = slots },
		os.time()
	)
end

local function onPlayerAdded(player: Player)
	-- (Level 11) a listed tester's test save, if they chose one; nil (their own save) for everyone
	-- else, and always in the live game
	local tester = TesterSaveService.choiceFor(player)
	local profile = store:StartSessionAsync(SaveKeys.session(player.UserId, IS_STUDIO, tester ~= nil), {
		-- Stop retrying if the player leaves while we're waiting for the session lock.
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		if player.Parent == Players then
			player:Kick(MSG_LOAD_FAILED)
		end
		return
	end

	if IS_STUDIO and tester == nil and not fillStudioCopy(player, profile) then
		profile:EndSession()
		player:Kick(MSG_LOAD_FAILED)
		return
	end

	profile:AddUserId(player.UserId) -- GDPR / right-to-erasure support

	-- (2026-12-19) Studio only: the version 5 start, for rehearsing the save update (Data/V5Start)
	local v5 = if IS_STUDIO and tester == nil then studioV5Start(profile) else nil
	local before = if v5 then V5Start.deepCopy(profile.Data) else nil

	local ok, message =
		Migrations.run(profile.Data, if v5 and v5.fail then V5Start.failingSteps(Migrations.STEPS) else nil)
	if not ok then
		warn(`[PlayerDataService] Refusing to use data for {player.UserId}: {message}`)
		if before then
			local changed = V5Start.differences(before, profile.Data)
			print(
				`[V5Start] the update failed; the save is {if #changed == 0
					then "exactly as it was"
					else `CHANGED: {table.concat(changed, "; ")}`}`
			)
		end
		profile:EndSession() -- the save, unchanged (Migrations.run is all or nothing)
		local newer = message ~= nil and message:find("is newer than server version", 1, true) ~= nil
		player:Kick(if newer then MSG_NEWER_DATA else MSG_LOAD_FAILED)
		return
	end
	profile:Reconcile() -- fills in any fields added to Template since this save was made
	if before then
		local changed = V5Start.differences(before, profile.Data)
		local expected, other = {}, {}
		for _, line in changed do
			-- (IconPacks: Reconcile adds the table, 2026-12-20; CurveCreditXP: the curve move, 2026-12-20;
			-- Homes: Reconcile adds the parts for buying one, 2026-12-27)
			local homePart = line:match("^Homes%.(%a+):")
			if
				line:match("^DataVersion:")
				or line:match("^UnleveledXP:")
				or line:match("^IconPacks:")
				or line:match("^CurveCreditXP:")
				or (homePart and table.find(V5Start.HOME_PARTS, homePart))
			then
				table.insert(expected, line)
			else
				table.insert(other, line)
			end
		end
		local info = Levels.ofData(profile.Data)
		print(
			`[V5Start] moved to version {profile.Data.DataVersion}: {table.concat(expected, "; ")}. Level {info.level}, {info.xpIntoLevel} of {info.xpForNext}`
		)
		if #other == 0 then
			print(
				"[V5Start] nothing else changed: cash, XP, stars, skills, jobs, items, clothing, home and contacts as they were"
			)
		else
			warn(`[V5Start] ALSO CHANGED, not expected: {table.concat(other, "; ")}`)
		end
	end
	local freshTest = tester ~= nil and TesterStart.needsStart(profile.Data, tester)
	if tester and freshTest then
		startTestSave(profile, tester)
	end

	-- (Milestone 11.6) The last save, however it comes (leaving, a shutdown, or another server
	-- taking the save): what's owed is settled first, while the save is still open, so it's in this
	-- last save. A shutdown's last save is started by ProfileStore's own shutdown handler, which runs
	-- before ours, so this is where a shutdown is settled. Only a save taken by another server kicks.
	profile.OnLastSave:Connect(function(reason)
		if reason ~= "External" then
			beforeRelease(player)
		end
	end)
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		released[player] = nil
	end)
	profile.OnLastSave:Connect(function(reason)
		if reason == "External" and player.Parent == Players then
			player:Kick(MSG_SESSION_TAKEN)
		end
	end)

	if player.Parent ~= Players then
		-- Left while loading.
		profile:EndSession()
		return
	end

	profiles[player] = profile

	local data: PlayerData = profile.Data
	local now = os.time()
	if data.FirstJoinTime == 0 then
		data.FirstJoinTime = now
	end
	data.LastJoinTime = now

	publishAttributes(player, data)
	PlayerAttributes.set(player, "DataLoaded", true)
	TesterSaveService.opened(player, tester, freshTest)

	for _, callback in loadedCallbacks do
		task.spawn(callback, player, data)
	end
end

local function onPlayerRemoving(player: Player)
	local profile = profiles[player]
	if profile then
		profile:EndSession() -- settles (OnLastSave), saves and releases the session lock
	end
end

function PlayerDataService.Init()
	store = ProfileStore.New(STORE_NAME, Template)

	ProfileStore.OnError:Connect(function(message, storeName, key)
		warn(`[PlayerDataService] DataStore error ({storeName}/{key}): {message}`)
	end)
end

function PlayerDataService.Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	-- A shutdown: OnLastSave settles each player as ProfileStore saves them (11.6). This is the
	-- fallback for when ProfileStore isn't saving (Studio without API access); `released` makes sure
	-- it never runs twice for anyone.
	game:BindToClose(function()
		for player in profiles do
			beforeRelease(player)
		end
	end)
	-- Players who joined before this script ran (common in Studio).
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	-- Phone settings the player changes (saved with their data).
	local settingsLimiter = RateLimiter.new(4, 1)
	Net.event("SetSetting").OnServerEvent:Connect(function(player: Player, name: unknown, value: unknown)
		-- (Milestone 8) "Who can invite me": one of Invites.SETTINGS
		if name == "InviteFrom" then
			if Invites.isSetting(value) and settingsLimiter:allow(player) then
				PlayerDataService.update(player, function(data)
					data.Settings.InviteFrom = value
				end)
			end
			return
		end
		if
			(
				name ~= "Vibrate"
				and name ~= "EventReminders"
				and name ~= "RotatePortrait"
				and name ~= "PhoneExpanded"
				and name ~= "ShowEarnings"
			)
			or type(value) ~= "boolean"
			or not settingsLimiter:allow(player)
		then
			return
		end
		PlayerDataService.update(player, function(data)
			if name == "ShowEarnings" then
				data.Settings.ShowEarnings = value
			elseif name == "Vibrate" then
				data.Settings.Vibrate = value
			elseif name == "RotatePortrait" then
				data.Settings.RotatePortrait = value
			elseif name == "PhoneExpanded" then
				data.Settings.PhoneExpanded = value
			else
				data.Settings.EventReminders = value
			end
		end)
	end)
end

-- Read-only view of a player's data, or nil if it isn't loaded. Do not mutate it directly.
function PlayerDataService.get(player: Player): PlayerData?
	local profile = profiles[player]
	return profile and profile.Data or nil
end

function PlayerDataService.isLoaded(player: Player): boolean
	return profiles[player] ~= nil
end

-- The only way to change player data. Returns false if the player's data isn't loaded.
function PlayerDataService.update(player: Player, mutator: (data: PlayerData) -> ()): boolean
	local profile = profiles[player]
	if not profile or not profile:IsActive() then
		return false
	end
	mutator(profile.Data)
	-- (2026-12-19) The change has landed, so nothing after it may stop the caller (a job completion,
	-- a purchase, a Robux receipt): the attributes are refreshed under a pcall, on top of `set`.
	local ok, err = pcall(publishAttributes, player, profile.Data)
	if not ok then
		warn(`[PlayerDataService] {player.Name}: attributes not refreshed ({err})`)
	end
	return true
end

-- (Wallpapers, Robux receipts) Yields until the player's save as last written to the DataStore
-- passes `check` (a purchase's grant is in it), saving now and again every 10 s while waiting, as
-- ProfileStore's developer product guide does. Returns false if the player's session ended first
-- (Roblox then sends the receipt again on their next visit).
function PlayerDataService.confirmSaved(player: Player, check: (saved: any) -> boolean): boolean
	local profile = profiles[player]
	if not profile then
		return false
	end
	if profile.LastSavedData ~= nil and check(profile.LastSavedData) then
		return true
	end
	while profile:IsActive() do
		-- (2026-12-19) Studio only, for QA's purchase checks: the DataStore refusing on purpose
		-- (ServerStorage's StudioSaveFail, Data/StudioReceipt). Nothing counts as saved until it's
		-- cleared; the published game never reads it.
		if IS_STUDIO and ServerStorage:GetAttribute(StudioReceipt.SAVE_FAIL) == true then
			task.wait(10)
			continue
		end
		local last = profile.LastSavedData
		profile:Save()
		if profile.LastSavedData == last then
			profile.OnAfterSave:Wait()
		end
		if profile.LastSavedData ~= nil and check(profile.LastSavedData) then
			return true
		end
		if profile:IsActive() then
			task.wait(10)
		end
	end
	return false
end

-- (Level 11) Studio only, for the dev panel's "Fresh copy": the next Studio play copies the real
-- save again (the real save is still only read). True if it was asked for.
function PlayerDataService.studioRecopy(player: Player): boolean
	local profile = profiles[player]
	if not IS_STUDIO or not profile then
		return false
	end
	profile.Data.StudioRecopy = true
	return true
end

-- Runs callback for each player whose data finishes loading (including ones already loaded).
function PlayerDataService.beforeRelease(callback: (player: Player) -> ())
	table.insert(releaseCallbacks, callback)
end

function PlayerDataService.onLoaded(callback: (player: Player, data: PlayerData) -> ())
	table.insert(loadedCallbacks, callback)
	for player, profile in profiles do
		task.spawn(callback, player, profile.Data)
	end
end

return PlayerDataService
