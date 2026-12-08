-- Studio-only test buttons (see client DevPanelController). Does nothing in a live server.
-- Lets us check rewards, levels, stars and saving before real jobs exist.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local EconomyService = require(script.Parent.EconomyService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)
local ReputationService = require(script.Parent.ReputationService)

local DevService = {}

local ACTIONS: { [string]: (player: Player) -> () } = {
	-- Simulates finishing Mrs. Henderson's garden job.
	FinishJob = function(player)
		local job = Jobs.Gardening
		EconomyService.addCash(player, job.pay, `Job: {job.displayName}`)
		ProgressionService.addXp(player, job.xp)
		ReputationService.recordJobFinished(player)
	end,
	NotFinished = function(player)
		ReputationService.recordJobNotFinished(player)
	end,
	Reset = function(player)
		PlayerDataService.update(player, function(data)
			data.Cash = 0
			data.TotalXP = 0
			data.Stars = 0
			data.Stats.JobsCompleted = 0
			data.Stats.JobsNotFinished = 0
			data.Stats.LifetimeEarnings = 0
			table.clear(data.Bank.Transactions)
		end)
		EconomyService.sendHistory(player)
	end,
}

function DevService.Start()
	if not RunService:IsStudio() then
		return
	end

	local limiter = RateLimiter.new(5, 2)
	Net.event("DevAction").OnServerEvent:Connect(function(player: Player, action: unknown)
		if type(action) ~= "string" or not limiter:allow(player) then
			return
		end
		local handler = ACTIONS[action]
		if handler then
			handler(player)
		end
	end)
end

return DevService
