--!strict
-- Maplewood Professional and the Skills app (Milestone 7.5; Config/Milestones, Util/WorkHistory).
--
--   * A milestone's permanent rewards, once each, on reaching its level or on joining already there:
--     the cap (WardrobeService.grant: owned, free, never put on for you), the Career achievement
--     (AchievementService, no notice of its own) and Mr. Collins's message (MessageService, saved
--     at once). Each is checked against the save, so respawning, rejoining or another server never
--     gives one twice. The level-up card (UnlockService) calls award() before it shows, so the card
--     only lists what the player really has.
--   * The Skills app reads the player's work history from the server (GetSkills), and gets it
--     again after every finished job (SkillsUpdate). Read only: skill XP is still given only by
--     JobService, by the same rules as before.
-- Nothing here gives cash, XP, skill XP, stars or bonuses.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Milestones = require(ReplicatedStorage.Shared.Config.Milestones)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local Retention = require(ReplicatedStorage.Shared.Config.Retention)
local Net = require(ReplicatedStorage.Shared.Net)
local QualConfig = require(ReplicatedStorage.Shared.Config.Qualifications)
local Qualifications = require(ReplicatedStorage.Shared.Util.Qualifications)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local SkillLevels = require(ReplicatedStorage.Shared.Util.SkillLevels)
local WorkHistory = require(ReplicatedStorage.Shared.Util.WorkHistory)
local Training = require(ReplicatedStorage.Shared.Config.Training)
local TrainingRules = require(ReplicatedStorage.Shared.Util.TrainingRules)
local AchievementService = require(script.Parent.AchievementService)
local CallService = require(script.Parent.CallService)
local InventoryService = require(script.Parent.InventoryService)
local JobService = require(script.Parent.JobService)
local MessageService = require(script.Parent.MessageService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local WardrobeService = require(script.Parent.WardrobeService)

local ProfessionalService = {}

local function levelOf(data: any): number
	return Levels.ofData(data).level
end

-- Gives every milestone reward due at the player's level that they don't have yet. Safe to call
-- any number of times.
function ProfessionalService.award(player: Player)
	local data = PlayerDataService.get(player)
	if not data then
		return
	end
	local reached = Milestones.reached(levelOf(data))
	if #reached == 0 then
		return
	end
	WardrobeService.grant(player) -- the cap (Lifestyle `grant` level), once
	AchievementService.check(player) -- Maplewood Professional, once
	for _, m in reached do
		if m.message then
			MessageService.milestone(player, m.message) -- once (MessageState.Milestones)
		end
	end
end

-- What the level-up card shows for a milestone: the summary, and what the player now has.
function ProfessionalService.cardFor(player: Player, id: string): { [string]: any }?
	local m = Milestones.byId[id]
	local data = PlayerDataService.get(player) :: any
	if not m or not data then
		return nil
	end
	local items = type(data.Inventory) == "table" and data.Inventory.Items or {}
	return {
		id = m.id,
		level = m.level,
		name = m.name,
		headline = m.headline,
		tagline = m.tagline,
		emblem = m.emblem,
		app = m.app,
		cap = if m.cap and items[m.cap] ~= nil then m.cap else nil,
		achievement = if m.achievement
				and type(data.Achievements) == "table"
				and data.Achievements[m.achievement] ~= nil
			then m.achievement
			else nil,
		message = if m.message and MessageService.milestoneSent(player, m.message) then "Collins" else nil,
		summary = WorkHistory.summary(data, Skills.LIST, Jobs),
	}
end

local function viewFor(player: Player)
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local view = WorkHistory.view(data, Skills.LIST, Jobs, levelOf(data))
	-- (Milestone 9.1) each skill's level, from its saved XP
	for _, s in view.skills do
		local p = SkillLevels.progress(s.xp)
		local sk = s :: any
		sk.level, sk.nextAt, sk.toNext, sk.levelFraction, sk.maxLevel =
			p.level, p.nextAt, p.toNext, p.fraction, p.max
	end
	-- (Milestone 9.2) the course in progress, and the courses and certificates held
	local activeId, jobs = Qualifications.active(data, QualConfig.courseById)
	local active = if activeId then QualConfig.courseById[activeId] else nil
	(view :: any).career = {
		training = if active
			then {
				id = active.id,
				skill = active.skill,
				name = active.name,
				jobs = jobs,
				of = active.jobs,
				minPercent = active.minPercent,
			}
			else nil,
		trained = Qualifications.held(data, "Trained", QualConfig.courseById),
		certified = Qualifications.held(data, "Certified", QualConfig.certificationById),
		-- (Level 14) credentials from a taught course (Certified Forklift Operator), tied to no skill
		credentials = TrainingRules.credentials(data, Training.COURSES),
	}
	-- (Milestone 9.4) career guidance from the player's own record (suggestions only)
	-- (QA, 2026-12-20) Only jobs open at the player's level are named, the ones a customer would
	-- call about now first; a skill with none open yet isn't suggested. (The Skills app's own
	-- job list, `jobTypes`, still shows every job that builds the skill.)
	local level = levelOf(data)
	local callable = CallService.callableJobs(player)
	local jobsFor = {}
	for _, s in view.skills do
		jobsFor[s.id] = WorkHistory.openJobsFor(s.id, Jobs, level, callable)
	end
	local guidance = Qualifications.nextSteps(data, {
		skills = Skills.LIST,
		courses = QualConfig.COURSES,
		certs = QualConfig.CERTIFICATIONS,
		xpOf = function(id: string): number
			local xp = (data :: any).SkillXP
			return if type(xp) == "table" and type(xp[id]) == "number" then xp[id] else 0
		end,
		levelOf = function(xp: number): number
			return SkillLevels.levelFor(xp)
		end,
		xpFor = function(level: number): number?
			return SkillLevels.xpFor(level)
		end,
		jobsFor = jobsFor,
		shared = WorkHistory.QUALITY_SKILL,
	}, 4);
	(view :: any).career.interests = guidance.interests;
	(view :: any).career.steps = guidance.steps
	-- (Milestone 10.3) today's featured skill (the same on every server)
	local featured, endsIn = Retention.featuredSkill(os.time())
	for _, s in Skills.LIST do
		if s.id == featured then
			(view :: any).featured = {
				id = s.id,
				name = s.name,
				icon = s.icon,
				bonus = math.floor(Retention.FEATURED_SKILL_BONUS * 100 + 0.5),
				endsIn = endsIn,
			}
		end
	end
	return view
end

-- Sends the Skills app the player's work history.
function ProfessionalService.send(player: Player)
	local view = viewFor(player)
	if view then
		Net.event("SkillsUpdate"):FireClient(player, view)
	end
end

-- Studio testing (DevService): "Reset" takes back the milestones' rewards and records, so the save is
-- like one already at its level before Phase 7.5 (the next unlock check announces and gives them
-- again, as for an existing level 10 player).
function ProfessionalService.dev(player: Player, what: string): any
	if what ~= "Reset" then
		return nil
	end
	PlayerDataService.update(player, function(d: any)
		for _, m in Milestones.LIST do
			if m.cap then
				d.Inventory.Items[m.cap] = nil
				for slot, id in d.Wardrobe.Worn do
					if id == m.cap then
						d.Wardrobe.Worn[slot] = nil
					end
				end
			end
			if m.achievement and type(d.Achievements) == "table" then
				d.Achievements[m.achievement] = nil
			end
			if type(d.MessageState) == "table" and type(d.MessageState.Milestones) == "table" then
				d.MessageState.Milestones[m.message or m.id] = nil
			end
			d.Unlocks.Known[`Milestone:{m.id}`] = nil
			d.Unlocks.Known[`App:{m.app}`] = nil
			d.Unlocks.Unseen[`App:{m.app}`] = nil
		end
		d.Unlocks.Pending = nil
		local list = type(d.Messages) == "table" and d.Messages.List or {}
		for i = #list, 1, -1 do
			if list[i].Kind == "Milestone" then
				table.remove(list, i)
			end
		end
	end)
	InventoryService.refresh(player)
	WardrobeService.dress(player)
	AchievementService.send(player)
	MessageService.send(player)
	return true
end

function ProfessionalService.Start()
	local limiter = RateLimiter.new(4, 1)
	Net.func("GetSkills").OnServerInvoke = function(player: Player)
		if not limiter:allow(player) then
			return nil
		end
		return viewFor(player)
	end

	-- after the job's pay, skill XP and records are saved (JobService runs these last)
	JobService.onCompleted(function(player: Player)
		ProfessionalService.send(player)
	end)

	PlayerDataService.onLoaded(function(player: Player)
		ProfessionalService.award(player) -- players already at level 10
		player:GetAttributeChangedSignal("Level"):Connect(function()
			ProfessionalService.award(player)
		end)
	end)
	Players.PlayerRemoving:Connect(function(player)
		limiter:forget(player)
	end)
end

return ProfessionalService
