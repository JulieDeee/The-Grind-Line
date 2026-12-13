--!strict
-- Careers (Milestone 9; docs/gameplay/MILESTONE_9_PLAN.md): skill levels, training courses,
-- certifications and career guidance. The rules are pure and Lune-tested (Util/SkillLevels,
-- Config/Qualifications, Util/Qualifications); this is the server's part.
--
--   * Skill levels (9.1): worked out from saved skill XP. After each finished job (JobService's
--     confirmed completion, once per job) a skill that went up a level is announced.
--
-- Nothing here gives or takes cash, XP, skill XP or stars, or opens or closes a job.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local Net = require(ReplicatedStorage.Shared.Net)
local SkillLevels = require(ReplicatedStorage.Shared.Util.SkillLevels)
local AchievementService = require(script.Parent.AchievementService)
local JobService = require(script.Parent.JobService)
local PlayerDataService = require(script.Parent.PlayerDataService)

local CareerService = {}

local function skillName(id: string): string
	for _, s in Skills.LIST do
		if s.id == id then
			return `{s.icon} {s.name}`
		end
	end
	return id
end

local function toast(player: Player, text: string)
	Net.event("CareerUpdate"):FireClient(player, "Toast", text)
end

-- A finished job: announce any skill that went up a level.
local function onJob(player: Player, info: { [string]: any })
	local data = PlayerDataService.get(player)
	if not data or type(info.skills) ~= "table" then
		return
	end
	local after, before = {}, {}
	for id, gained in info.skills do
		local total = (data :: any).SkillXP[id]
		if type(total) == "number" and type(gained) == "number" then
			after[id] = total
			before[id] = math.max(0, total - gained)
		end
	end
	local raised = SkillLevels.raised(before, after)
	for _, r in raised do
		toast(player, `{skillName(r.id)} is now level {r.to}`)
	end
	if #raised > 0 then
		AchievementService.check(player) -- Skilled, Expert
	end
end

function CareerService.Start()
	JobService.onCompleted(onJob)
	Players.PlayerRemoving:Connect(function() end)
end

return CareerService
