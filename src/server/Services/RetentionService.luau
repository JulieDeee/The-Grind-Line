-- (Milestone 10.4) Weekly Goals: three optional goals each week (Config/Retention), the same for
-- everyone, shown on the Community app. Opportunity, never obligation: no streaks, nothing lost when
-- a week ends unfinished, no effect on pay, XP or career progress.
--
-- Progress comes only from what the server already confirms once:
--   * a finished, paid assignment (JobService.onCompleted): Job; Excellent (95%+); Perfect (100%);
--     Featured (it built the day's featured skill);
--   * an assignment counted toward a training course (CareerService calls record "Course");
--   * a community event finished and rewarded (EventService calls record "Event").
-- Each job counts at most once per goal (its key). Finishing all three goals in a week: the week
-- counts toward the profile's Weekly goals emblem, and the next piece on the reward track (existing
-- shop items, cosmetic only) is given, once per week, in the same save change.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Retention = require(ReplicatedStorage.Shared.Config.Retention)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local Leaderboards = require(ReplicatedStorage.Shared.Util.Leaderboards)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local Inventory = require(script.Parent.Parent.Data.Inventory)
local PlayerDataService = require(script.Parent.PlayerDataService)
local AchievementService = require(script.Parent.AchievementService)
local InventoryService = require(script.Parent.InventoryService)
local JobService = require(script.Parent.JobService)
local MetricsService = require(script.Parent.MetricsService)

local RetentionService = {}

local askLimiter = RateLimiter.new(10, 10)

local function weekNow(): (string, number, number)
	local t = os.time()
	return Leaderboards.weekKey(t), Leaderboards.weekIndex(t), Leaderboards.weekEnd(t) - t
end

local function viewFor(player: Player): { [string]: any }?
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local key, index, left = weekNow()
	return Retention.view(data, key, index, left)
end

local function send(player: Player)
	local view = viewFor(player)
	if view then
		Net.event("GoalsUpdate"):FireClient(player, view)
	end
end

local function toast(player: Player, text: string)
	Net.event("CareerUpdate"):FireClient(player, "Toast", text) -- the existing career toast
end

-- Records something that happened (`kinds`), once per job `key`. Toasts each goal finished, and on
-- finishing the week gives the next reward on the track.
function RetentionService.record(player: Player, kinds: { string }, key: string?)
	local key0, index = weekNow()
	local newly, finished, reward = {}, false, nil :: string?
	PlayerDataService.update(player, function(data: any)
		newly, finished = Retention.record(data, key0, index, kinds, key)
		if finished then
			reward = Retention.nextReward(function(id: string): boolean
				local item = Lifestyle.get(id)
				return item == nil or Inventory.owns(data, item :: any)
			end)
			if reward then
				-- given like the Level 10 cap: owned, free, never put on for you
				data.Inventory.Items[reward] = { boughtAt = os.time(), price = 0 }
				table.insert(data.Goals.Rewards, reward)
			end
		end
	end)
	if #newly == 0 then
		return
	end
	for _, goal in newly do
		toast(player, `Weekly goal done: {goal.text}`)
		MetricsService.event(player, "WeeklyGoalDone", 1, goal.id)
	end
	if finished then
		local item = reward and Lifestyle.get(reward)
		toast(
			player,
			if item
				then `All three weekly goals done! A gift for you: {item.name}`
				else "All three weekly goals done! Another week on your profile"
		)
		if reward then
			InventoryService.refresh(player)
		end
		AchievementService.check(player) -- (work medals) Goal Getter: 10 weeks
	end
	send(player)
end

function RetentionService.Start()
	Net.func("GetGoals").OnServerInvoke = function(player: Player)
		if not askLimiter:allow(player) then
			return nil
		end
		return viewFor(player)
	end
	PlayerDataService.onLoaded(function(player: Player)
		send(player)
	end)
	JobService.onCompleted(function(player: Player, info: any)
		local kinds = { "Job" }
		local percent = tonumber(info.percent) or 0
		if percent >= 95 then
			table.insert(kinds, "Excellent")
		end
		if percent >= 100 then
			table.insert(kinds, "Perfect")
		end
		local featured = Retention.featuredSkill(os.time())
		if type(info.skills) == "table" and (tonumber(info.skills[featured]) or 0) > 0 then
			table.insert(kinds, "Featured")
		end
		RetentionService.record(player, kinds, info.key)
	end)
	-- a new week: everyone's card starts over (checked each minute)
	task.spawn(function()
		local current = weekNow()
		while true do
			task.wait(60)
			local key = weekNow()
			if key ~= current then
				current = key
				for _, player in Players:GetPlayers() do
					send(player)
				end
			end
		end
	end)
end

return RetentionService
