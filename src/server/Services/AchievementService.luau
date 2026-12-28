--!strict
-- Achievements (Milestone 5A.5; Config/Achievements, Util/AchievementLogic). The server alone
-- decides them:
--   * check(player) after a statistic changes (EventService calls it after a confirmed Running
--     Club completion): anything newly earned is saved with its time and announced ("Unlocked").
--   * On joining, the save is checked once for what the player did before achievements existed
--     (or before a crash): those are saved as Backfilled and announced in one quiet summary
--     ("Backfilled"), never one notice each.
-- An achievement is unlocked at most once (AchievementLogic.unlock skips owned ones, inside the
-- same save update) and is never removed. No rewards: recognition only for now.
--
-- (Milestone 7.5) The level counts too (`PlayerLevel`, from leveling XP: Config/Levels.ofData). An
-- achievement the level-up card announces (`announcedBy = "LevelCard"`, Maplewood Professional) is saved and shown in the
-- collection but gets no notice of its own: the card is its one celebration.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Achievements = require(ReplicatedStorage.Shared.Config.Achievements)
local AchievementLogic = require(ReplicatedStorage.Shared.Util.AchievementLogic)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local MedalView = require(ReplicatedStorage.Shared.Util.MedalView)
local Net = require(ReplicatedStorage.Shared.Net)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local QualConfig = require(ReplicatedStorage.Shared.Config.Qualifications)
local Qualifications = require(ReplicatedStorage.Shared.Util.Qualifications)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local SkillLevels = require(ReplicatedStorage.Shared.Util.SkillLevels)
local PlayerDataService = require(script.Parent.PlayerDataService)

local AchievementService = {}

-- Statistics worked out from other configs (AchievementLogic can't require them).
local function extraOf(data: any): { [string]: number }
	local extra = {
		PlayerLevel = Levels.ofData(data).level,
		-- (Milestone 9.1) the highest level among the professional skills
		TopSkillLevel = SkillLevels.highest(data, Skills.LIST),
		-- (Milestone 9.3) certificates held
		Certifications = #Qualifications.held(data, "Certified", QualConfig.certificationById),
	}
	-- (Level 11) the customers served, for an achievement that names them (Known Around Westbridge)
	for _, a in Achievements.LIST do
		if a.customers then
			extra[a.requirement.stat] = AchievementLogic.customersServed(data, a.customers, NPCs :: any)
		end
	end
	return extra
end

local function stateFor(player: Player): { [string]: any }
	local data = PlayerDataService.get(player)
	if not data then
		return { loaded = false, owned = {}, stats = {} }
	end
	local view = AchievementLogic.view(data, Achievements.LIST, extraOf(data))
	-- (Phone, Julie 2026-12-22) the medals picked for the player's card that they still own; the
	-- phone shows its "Show on my card" switch once this is here
	view.card = MedalView.cleanPicks((data :: any).CardMedals, Achievements.LIST, view.owned)
	return view
end

-- Sends the player their achievements and statistics (the Community app shows them).
function AchievementService.send(player: Player)
	Net.event("AchievementUpdate"):FireClient(player, "State", stateFor(player))
end

-- Unlocks whatever the player has newly earned. `backfilled`: the check on joining.
local function run(player: Player, backfilled: boolean): { string }
	local new: { string } = {}
	PlayerDataService.update(player, function(data: any)
		new = AchievementLogic.unlock(data, Achievements.LIST, os.time(), backfilled, extraOf(data))
	end)
	AchievementService.send(player)
	-- (the level-up card announces its own, and so does the phone's "Welcome home" page)
	local notice = {}
	for _, id in new do
		local a = Achievements.byId[id]
		if a and a.announcedBy ~= "LevelCard" and a.announcedBy ~= "HomePage" then
			table.insert(notice, id)
		end
	end
	if #notice > 0 then
		Net.event("AchievementUpdate")
			:FireClient(player, if backfilled then "Backfilled" else "Unlocked", notice)
	end
	if #new > 0 then
		print(
			`[Achievements] {player.Name}: {table.concat(new, ", ")}{if backfilled
				then " (past progress)"
				else ""}`
		)
	end
	return new
end

-- A statistic changed: unlock and announce anything newly earned.
function AchievementService.check(player: Player): { string }
	return run(player, false)
end

-- (Level 11) A finished job (CareerService, after it's counted in Stats.ByJob): checked only
-- when its customer is one an unowned achievement names, so most jobs cost nothing here.
-- (Work medals, 2026-12-23) or when an unowned achievement on a saved count (AchievementLogic
-- STATS: jobs, Perfect jobs, packages) has reached it. The job's counts are saved before this runs
-- (JobService), so the 100th job earns Hard Worker at once.
function AchievementService.jobFinished(player: Player, npcId: string?)
	local data = PlayerDataService.get(player)
	if not data then
		return
	end
	local owned = if type((data :: any).Achievements) == "table" then (data :: any).Achievements else {}
	for _, a in Achievements.LIST do
		if owned[a.id] == nil then
			local served = a.customers and type(npcId) == "string" and table.find(a.customers, npcId)
			local read = AchievementLogic.STATS[a.requirement.stat]
			if served or (read and read(data) >= a.requirement.count) then
				run(player, false)
				return
			end
		end
	end
end

-- Studio testing (DevService): the check a player gets on joining.
function AchievementService.devJoinCheck(player: Player): { string }
	return run(player, true)
end

function AchievementService.Start()
	local getLimiter = RateLimiter.new(3, 0.5)
	Net.func("GetAchievements").OnServerInvoke = function(player: Player)
		if not getLimiter:allow(player) then
			return nil
		end
		return stateFor(player)
	end
	-- (Phone, Julie 2026-12-22) the medals on the player's card: saved as data.CardMedals, only
	-- known ids they own, each once, three at most, in their order. An empty list goes back to their
	-- three best (the save holds nothing then). Answers with what was kept; nil if not saved.
	local cardLimiter = RateLimiter.new(4, 1)
	Net.func("SetCardMedals").OnServerInvoke = function(player: Player, ids: unknown)
		if not cardLimiter:allow(player) or not PlayerDataService.get(player) then
			return nil
		end
		local kept: { string } = {}
		PlayerDataService.update(player, function(data: any)
			local owned = AchievementLogic.owned(data, Achievements.LIST)
			kept = MedalView.cleanPicks(ids, Achievements.LIST, owned)
			data.CardMedals = if #kept > 0 then kept else nil
		end)
		AchievementService.send(player)
		return kept
	end
	PlayerDataService.onLoaded(function(player)
		run(player, true)
	end)
end

return AchievementService
