-- Reputation stars: +1 for a finished job, -1 for an accepted job the player chose to quit (after
-- confirming). Declined and missed calls, disconnects, crashes, server shutdowns and jobs the
-- game cancels cost nothing. Never below 0. Rules live in Config/Reputation.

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

-- The player confirmed they are abandoning an accepted job.
function ReputationService.recordJobAbandoned(player: Player): number?
	return change(player, Reputation.NOT_FINISHED, "JobsAbandoned")
end

function ReputationService.getStars(player: Player): number
	local data = PlayerDataService.get(player)
	return data and data.Stars or 0
end

return ReputationService
