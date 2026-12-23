--!strict
-- Public profiles (Milestone 8; docs/gameplay/MILESTONE_8_PLAN.md, section 4): the card another
-- player in this server sees from the phone's People tab. Built from the save by Util/PublicProfile,
-- field by field, so cash, the Bank, inventory, the home's layout, contacts, messages and settings
-- never leave the server. Career earnings only with the player's own "Show career earnings".
--
-- Only for players in this server, and not between two players where either has blocked the other.
-- Not named ProfileService, so it can't be confused with the save library.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Achievements = require(ReplicatedStorage.Shared.Config.Achievements)
local AchievementLogic = require(ReplicatedStorage.Shared.Util.AchievementLogic)
local Fitness = require(ReplicatedStorage.Shared.Config.Fitness)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local MedalView = require(ReplicatedStorage.Shared.Util.MedalView)
local Milestones = require(ReplicatedStorage.Shared.Config.Milestones)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local Net = require(ReplicatedStorage.Shared.Net)
local PublicProfile = require(ReplicatedStorage.Shared.Util.PublicProfile)
local QualConfig = require(ReplicatedStorage.Shared.Config.Qualifications)
local Qualifications = require(ReplicatedStorage.Shared.Util.Qualifications)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local SkillLevels = require(ReplicatedStorage.Shared.Util.SkillLevels)
local WorkHistory = require(ReplicatedStorage.Shared.Util.WorkHistory)
local Inventory = require(script.Parent.Parent.Data.Inventory)
local PlayerDataService = require(script.Parent.PlayerDataService)
local InviteService = require(script.Parent.InviteService)

local PlayerCardService = {}

local achievementIds: { [string]: boolean } = {}
for _, a in Achievements.LIST do
	achievementIds[a.id] = true
end

-- The highest career milestone reached ("Maplewood Professional"), if any.
local function titleFor(level: number): string?
	local best = nil
	for _, m in Milestones.LIST do
		if level >= m.level and (best == nil or m.level > best.level) then
			best = m
		end
	end
	return best and best.name
end

-- The vehicle they own (the dearest, if more than one).
local function vehicleOf(data: any): string?
	local best = nil
	for _, item in Items.LIST do
		if
			item.category == "Vehicle"
			and Inventory.owns(data, item)
			and (best == nil or item.price > best.price)
		then
			best = item
		end
	end
	return best and best.name
end

-- The public card for `target`, or nil if it can't be shown.
function PlayerCardService.cardFor(target: Player): PublicProfile.Card?
	local data = PlayerDataService.get(target)
	if not data then
		return nil
	end
	local d = data :: any
	local level = Levels.ofData(d).level
	-- the home's address (its `name` is written for its owner: "Your studio")
	local home = Lifestyle.HOMES[d.Homes and d.Homes.Current] or Lifestyle.HOMES[Lifestyle.FIRST_HOME]
	-- (Phone, Julie 2026-12-22) the three medals on the card: their picks, or their three best
	local owned = AchievementLogic.owned(d, Achievements.LIST)
	local shown = MedalView.shown(d.CardMedals, Achievements.LIST, owned)
	return PublicProfile.build(d, {
		userId = target.UserId,
		name = target.Name,
		displayName = target.DisplayName,
		level = level,
		title = titleFor(level),
		fitnessLevel = Fitness.fromXp(d.Fitness and d.Fitness.XP or 0).level,
		skills = Skills.LIST,
		jobs = Jobs :: any,
		achievementIds = achievementIds,
		achievementsTotal = #Achievements.LIST,
		shown = shown,
		homeName = if home then (home :: any).address else "Maplewood",
		vehicle = vehicleOf(d),
		summary = WorkHistory.summary,
		levelOf = function(xp: number): number
			return SkillLevels.levelFor(xp)
		end,
		qualifications = function(save: any)
			return {
				trained = Qualifications.held(save, "Trained", QualConfig.courseById),
				certified = Qualifications.held(save, "Certified", QualConfig.certificationById),
			}
		end,
	})
end

function PlayerCardService.Start()
	local limiter = RateLimiter.new(4, 1)
	Net.func("GetProfile").OnServerInvoke = function(player: Player, userId: unknown)
		if not limiter:allow(player) or type(userId) ~= "number" then
			return nil
		end
		local target = Players:GetPlayerByUserId(userId)
		if not target or (target ~= player and InviteService.blockedEitherWay(player, target)) then
			return nil
		end
		return PlayerCardService.cardFor(target)
	end
end

return PlayerCardService
