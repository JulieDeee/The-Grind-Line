-- Reputation stars: +1 for a finished job, -1 for an accepted job that was quit or timed out.
-- Declined/missed calls and disconnects cost nothing. Rules live in Config/Reputation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Reputation = require(ReplicatedStorage.Shared.Config.Reputation)
local PlayerDataService = require(script.Parent.PlayerDataService)

local ReputationService = {}

local function change(player: Player, delta: number, statField: string?): number?
	local newStars: number? = nil
	PlayerDataService.update(player, function(data)
		data.Stars = Reputation.apply(data.Stars, delta)
		if statField then
			data.Stats[statField] += 1
		end
		newStars = data.Stars
	end)
	return newStars
end

-- Returns the new star count, or nil if the player's data isn't loaded.
function ReputationService.recordJobFinished(player: Player): number?
	return change(player, Reputation.FINISHED, "JobsCompleted")
end

function ReputationService.recordJobNotFinished(player: Player): number?
	return change(player, Reputation.NOT_FINISHED, "JobsNotFinished")
end

function ReputationService.getStars(player: Player): number
	local data = PlayerDataService.get(player)
	return data and data.Stars or 0
end

return ReputationService
