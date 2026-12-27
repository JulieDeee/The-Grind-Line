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

-- ForkliftService is loaded the first time it's needed, never with this module: it needs the driving code, which
-- needs the vehicles', the events' and the goals', which need JobService, which needs this module. Roblox
-- refuses such a loop, and the server doesn't start (2026-12-27, the first play with it in Studio).
local loaded = false
local service: any = nil
local function forklifts(): any
	if not loaded then
		loaded = true
		local found = script.Parent:FindFirstChild("ForkliftService")
		service = if found and found:IsA("ModuleScript") then (require :: any)(found) else nil
	end
	return service
end

-- Are the forklifts in the game?
function ForkliftLink.ready(): boolean
	return forklifts() ~= nil
end

-- Room for one more in this building?
function ForkliftLink.isFree(building: string): boolean
	local at = forklifts()
	return at ~= nil and at.isFree(building) == true
end

-- Keeps a forklift for the player, with its pallets, until `finish`. Again while they're using it: the
-- pallets are swapped and it goes back to its bay. False: no room.
function ForkliftLink.begin(player: Player, building: string, load: Load): boolean
	local at = forklifts()
	return at ~= nil and at.begin(player, building, load) == true
end

-- The tasks as they stand: what the markers show, and where each pallet may go down.
function ForkliftLink.show(player: Player, run: ForkliftTasks.Run?)
	local at = forklifts()
	if at then
		at.aim(player, if run then ForkliftTasks.aim(run) else nil)
		at.accepts(player, if run then ForkliftTasks.accepts(run) else {})
	end
end

-- Ends it and clears everything away. Safe when there's nothing to end.
function ForkliftLink.finish(player: Player)
	local at = forklifts()
	if at then
		at.finish(player)
	end
end

-- Runs callback(player, event) for everything a player does with their forklift.
local callbacks: { (player: Player, event: ForkliftTasks.Event) -> () } = {}
function ForkliftLink.onEvent(callback: (player: Player, event: ForkliftTasks.Event) -> ())
	table.insert(callbacks, callback)
	local at = forklifts()
	if at and #callbacks == 1 then
		at.onEvent(function(player: Player, event: ForkliftTasks.Event)
			for _, each in callbacks do
				task.spawn(each, player, event)
			end
		end)
	end
end

return ForkliftLink
