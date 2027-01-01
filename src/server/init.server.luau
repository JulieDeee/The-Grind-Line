-- Server entry point. Loads services in order, calls Init() on all, then Start() on all.
-- Init: set up state, no yielding. Start: connect events, may yield.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

local SERVICE_ORDER = {
	"CollisionService", -- (first: ResidentService turns its group off against every group made before it)
	"WorkBarrierService", -- (closed work areas: requires only CollisionService; VehicleService and DrivingService tell it who's out)
	"GrassService",
	"PropService",
	"PlayerDataService",
	"MetricsService", -- (Milestone 10.1: analytics; requires only PlayerDataService)
	"MovementService",
	"EconomyService",
	"InventoryService",
	"HomeService", -- (Milestone 7.2: after InventoryService, which places a new piece through it)
	"InteriorService", -- (Interior Design, home buying: a bought home's fittings to its owner's screen; after HomeService; closed until Levels.HOMES_FOR_SALE)
	"WardrobeService", -- (Milestone 7.3: after InventoryService and PropService)
	"CargoService", -- (Milestone 7A: after InventoryService; before JobService and VehicleService)
	"ProgressionService",
	"ReputationService",
	"EquipmentService",
	"JobService",
	"ContactService",
	"CallService",
	"AchievementService",
	"EventService",
	"VehicleService",
	"DrivingService", -- (Vehicle Gameplay M1: driven vehicles; after VehicleService and MovementService)
	"HomeBuyingService", -- (Home buying: after HomeService, AchievementService, CallService and DrivingService; closed until Levels.HOMES_FOR_SALE)
	"ForkliftService", -- (Level 14: the working forklifts; idle until a course or a job asks for one)
	"BoatService", -- (Level 15: the row boats; after DrivingService, ForkliftService and VehicleService; idle until a row starts)
	"RowingService", -- (Level 15: rowing on Commons Lake; after BoatService, AchievementService, CallService and EventService; closed until Config/Rowing.open)
	"DriveTestService", -- (Vehicle Gameplay M0: the testers' panel; Grind Line Test and Studio only)
	"TesterSaveService", -- (Level 11: the testers' Level 10/11 test saves; Grind Line Test and Studio only)
	"HomeTestService", -- TEMPORARY (2026-12-27): the furnished condo A2's models, to testers only; Grind Line Test only; on the pre-launch removal list
	"MessageService", -- (Milestone 7.4: after JobService and EventService)
	"PropertyService", -- (Level 15: whole properties; after CallService, DrivingService and MessageService; closed until Levels.LEVEL_15)
	"CompanyService", -- (Level 17: the player's own company; after PropertyService, AchievementService and EconomyService; closed until Levels.COMPANIES)
	"HelperService", -- (the helper on whole properties; after JobService and TesterSaveService; closed until Helper.OPEN)
	"ProfessionalService", -- (Milestone 7.5: level 10 rewards and the Skills app)
	"UnlockService",
	"InviteService", -- (Milestone 8: invitations and the People list; after EventService)
	"PlayerCardService", -- (Milestone 8: public profiles; after InviteService)
	"LeaderboardService", -- (Milestone 8.3: leaderstats, Professional XP, the Community Board; after JobService)
	"CareerService", -- (Milestone 9: skill levels, training, certifications; after JobService)
	"TrainingService", -- (Level 14: courses taught at a place; after CallService, EventService and ProfessionalService)
	"RetentionService", -- (Milestone 10.4: weekly goals; after JobService and InventoryService)
	"IconPackService", -- (2026-12-20: phone icon packs; its receipts come through WallpaperService)
	"WallpaperService", -- (2026-12-13: phone wallpapers; the only ProcessReceipt, shared with icon packs)
	"DevService",
	"DoorService",
	"ResidentService",
	"PedestrianService",
	"TrafficService",
	"DoorwayService",
	"PlanningLabelService", -- (Q-T10: the greybox's floating labels off in play, kept in edit view)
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
