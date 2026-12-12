-- Server entry point. Loads services in order, calls Init() on all, then Start() on all.
-- Init: set up state, no yielding. Start: connect events, may yield.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

local SERVICE_ORDER = {
	"GrassService",
	"PropService",
	"PlayerDataService",
	"MovementService",
	"EconomyService",
	"InventoryService",
	"ProgressionService",
	"ReputationService",
	"EquipmentService",
	"JobService",
	"ContactService",
	"CallService",
	"AchievementService",
	"EventService",
	"DevService",
	"DoorService",
	"ResidentService",
	"PedestrianService",
	"TrafficService",
	"DoorwayService",
}

Net.createAll()

local services = {}
for _, name in SERVICE_ORDER do
	services[name] = require(script.Services:WaitForChild(name))
end

for _, name in SERVICE_ORDER do
	local service = services[name]
	if service.Init then
		service.Init()
	end
end

for _, name in SERVICE_ORDER do
	local service = services[name]
	if service.Start then
		task.spawn(service.Start)
	end
end

print("[The Grind Line] Server ready")
