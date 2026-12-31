-- Client entry point. Starts each controller in order.

local CONTROLLER_ORDER = {
	-- (Level 14) the taught courses' counter card, and how they stand for Skills. First, so it's the first to
	-- listen to TrainingUpdate: Roblox gives what came before that (the one on joining) to one listener only.
	"TrainingController",
	"HudController",
	"ClothingLoader", -- (F07.3) loads the Threads pictures and models at join, before anyone wears them
	"PhoneController",
	"NavigationController",
	"WorkController",
	"ToolMotionController",
	"HoseController",
	"DogController",
	"DogVisitController", -- (Level 16) the five dogs at home, their bowls and ball; idle until that job starts
	"ResidentController",
	"HelperController", -- (Config/Helper) the helpers on whole properties; idle until there's one
	"TrafficController",
	"AmbienceController",
	"SceneryController",
	"FarPlantController", -- (2026-12-26) the townhomes' plants fade out far away, on your screen only
	"EventController",
	"SocialController", -- (Milestone 8) invitations and the block list
	"CareerController", -- (Milestone 9) skill level-ups, the Training Center and Certification Office
	"AchievementController",
	"CertificateController", -- (2026-12-28) the certificate for passing a course, before the level-up card
	"UnlockController",
	"VehicleController",
	"DrivingController", -- (Vehicle Gameplay M1) driving, riding along, and every driven vehicle's wheels, lamps and sounds
	"ForkliftController", -- (Level 14) driving a forklift: the controls, the camera, the pallets and markers
	"BoatController", -- (Level 15) rowing: the controls, the camera, the buoys, and every boat's oars
	"RowingController", -- (Level 15) the Row button's words; idle until rowing opens
	"RowFinishController", -- (Level 15) the card after a finished row; idle until rowing opens
	"DriveTestController", -- (Vehicle Gameplay M0) the testers' panel and readout; testers only
	"TesterController", -- (Level 11) the testers' Level 10/11 test saves; testers only
	"BikeTurnDiagnostic", -- TEMPORARY (2026-12-17, checklist Q-B2): Grind Line Test and Studio only
	"HomeController", -- (Milestone 7.2) your home's furniture, on your screen only
	"HomeTestEntry", -- TEMPORARY (2026-12-20): the owner-only test entry to the shut homes; Grind Line Test only; on the pre-launch removal list
	"InteriorController", -- (Interior Design, 2026-12-21) inside a home: its blinds raised and room lights on, on your screen only
	"HomeTestInside", -- TEMPORARY (2026-12-27): the switch between the looks inside condo A2, testers only; Grind Line Test only; on the pre-launch removal list
	"CameraZoneController", -- (2026-12-25) a closer camera on the few marked stairs where it jumps
	"HeadroomController", -- (2026-12-25) heads stay under low ceilings: a jump is only as high as the room
	"DevPanelController",
}

for _, name in CONTROLLER_ORDER do
	local controller = require(script.Controllers:WaitForChild(name))
	if controller.Start then
		task.spawn(controller.Start)
	end
end
