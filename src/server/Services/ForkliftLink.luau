--!strict
-- (Level 14) The one way Gameplay's code reaches the forklifts. ForkliftService is Transportation &
-- Logistics' (the driving, the lifting, the pallets, who may get in); the training course (TrainingService)
-- and the forklift jobs (JobService) use it only through here. Until it's in the game, every call here says
-- there's no forklift: the course says "Opening soon" and no forklift job rings.
--
-- What it does and what it reports: gameplay-level14-handover-2026-12-26.md, section B, agreed with T&L.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ForkliftTasks = require(ReplicatedStorage.Shared.Util.ForkliftTasks)

local ForkliftLink = {}

export type Load = { { pallet: string, at: string } }

local found = script.Parent:FindFirstChild("ForkliftService")
local service: any = if found and found:IsA("ModuleScript") then (require :: any)(found) else nil

-- Are the forklifts in the game?
function ForkliftLink.ready(): boolean
	return service ~= nil
end

-- Room for one more in this building?
function ForkliftLink.isFree(building: string): boolean
	return service ~= nil and service.isFree(building) == true
end

-- Keeps a forklift for the player, with its pallets, until `finish`. Again while they're using it: the
-- pallets are swapped and it goes back to its bay. False: no room.
function ForkliftLink.begin(player: Player, building: string, load: Load): boolean
	return service ~= nil and service.begin(player, building, load) == true
end

-- The tasks as they stand: what the markers show, and where each pallet may go down.
function ForkliftLink.show(player: Player, run: ForkliftTasks.Run?)
	if service then
		service.aim(player, if run then ForkliftTasks.aim(run) else nil)
		service.accepts(player, if run then ForkliftTasks.accepts(run) else {})
	end
end

-- Ends it and clears everything away. Safe when there's nothing to end.
function ForkliftLink.finish(player: Player)
	if service then
		service.finish(player)
	end
end

-- Runs callback(player, event) for everything a player does with their forklift.
local callbacks: { (player: Player, event: ForkliftTasks.Event) -> () } = {}
function ForkliftLink.onEvent(callback: (player: Player, event: ForkliftTasks.Event) -> ())
	table.insert(callbacks, callback)
	if service and #callbacks == 1 then
		service.onEvent(function(player: Player, event: ForkliftTasks.Event)
			for _, each in callbacks do
				task.spawn(each, player, event)
			end
		end)
	end
end

return ForkliftLink
