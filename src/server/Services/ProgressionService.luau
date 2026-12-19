-- XP and levels. Players store total XP; level is derived from Config/Levels.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local PlayerDataService = require(script.Parent.PlayerDataService)

local ProgressionService = {}

-- Returns (applied, newLevel, leveledUp).
function ProgressionService.addXp(player: Player, amount: number): (boolean, number, boolean)
	assert(type(amount) == "number" and amount > 0 and amount == math.floor(amount), `bad XP amount {amount}`)

	local before, after = 1, 1
	local applied = PlayerDataService.update(player, function(data)
		before = Levels.ofData(data).level
		data.TotalXP += amount
		after = Levels.ofData(data).level
	end)
	return applied, after, after > before
end

function ProgressionService.getLevel(player: Player): number
	local data = PlayerDataService.get(player)
	return data and Levels.ofData(data).level or 1
end

return ProgressionService
