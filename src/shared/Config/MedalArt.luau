--!strict
-- Julie's own medal pictures (2026-12-22; prompts in docs/gameplay/MEDAL_PROMPTS.md). Each is a
-- square picture with a see-through background, made from the prompt: her originals are in
-- assets/Medals, and the ones the game uses in assets/Medals/ready/<achievement id>.png (that
-- folder stays out of git).
--
--   [achievement id] = {
--     image = the full-colour picture's asset,
--     locked = its grey copy's asset (tools/medals/Make-MedalPictures.ps1 makes both from the original),
--   }
--
-- A medal with a picture shows it everywhere (the tab, its page, the notice, a player's card). A
-- medal without one keeps today's drawn medal, so the pictures can come in a few at a time. A
-- picture is never cut to a circle: the medals have different outlines (round, six-sided,
-- sunburst, scalloped). A locked medal shows its grey copy with the lock on top; without a grey
-- copy it shows the drawn locked medal.
--
-- Uploaded 2026-12-23: the 22 medals in the game (the six work medals last). 2026-12-29: rowing's five (Julie:
-- "Yes to all three"), seen once rowing opens. Julie's other 16 wait in assets/Medals until their achievements
-- are built.
-- No requires and no Roblox APIs (Lune tests check every id is a real achievement).

export type Art = { image: string, locked: string? }

local MedalArt: { [string]: Art } = {
	RunFirstSteps = {
		image = "rbxassetid://97190046886218",
		locked = "rbxassetid://120206064477037",
	},
	RunNeighborhoodRunner = {
		image = "rbxassetid://103789674457025",
		locked = "rbxassetid://70761992791378",
	},
	RunDedicatedRunner = {
		image = "rbxassetid://76205708320376",
		locked = "rbxassetid://124588179383407",
	},
	RunMaplewoodAthlete = {
		image = "rbxassetid://73391224044858",
		locked = "rbxassetid://126095338528774",
	},
	RunClubChampion = {
		image = "rbxassetid://124801336965770",
		locked = "rbxassetid://99567585225268",
	},
	RunMaplewoodLegend = {
		image = "rbxassetid://82918429273844",
		locked = "rbxassetid://135994246550145",
	},
	RunEliteAthlete = {
		image = "rbxassetid://111922279855143",
		locked = "rbxassetid://133309771741386",
	},
	CareerSkilled = {
		image = "rbxassetid://98493350221690",
		locked = "rbxassetid://78207228058582",
	},
	CareerExpert = {
		image = "rbxassetid://86540014134782",
		locked = "rbxassetid://138155027340067",
	},
	CareerCertified = {
		image = "rbxassetid://105971502429932",
		locked = "rbxassetid://127656608130707",
	},
	CareerMasterOfAll = {
		image = "rbxassetid://139962857896272",
		locked = "rbxassetid://131043088113724",
	},
	CommunityRunningMates = {
		image = "rbxassetid://76389842489728",
		locked = "rbxassetid://107548743229722",
	},
	CommunityRegular = {
		image = "rbxassetid://74428946113856",
		locked = "rbxassetid://104147182317791",
	},
	CommunityGoodNeighbor = {
		image = "rbxassetid://138621441830053",
		locked = "rbxassetid://89319455208403",
	},
	MaplewoodProfessional = {
		image = "rbxassetid://86576523634426",
		locked = "rbxassetid://119304052876080",
	},
	KnownAroundWestbridge = {
		image = "rbxassetid://137279904989473",
		locked = "rbxassetid://80637086325482",
	},
	WorkHardWorker = {
		image = "rbxassetid://104343364206051",
		locked = "rbxassetid://117281072185172",
	},
	WorkGrindVeteran = {
		image = "rbxassetid://102931364379162",
		locked = "rbxassetid://133245472287776",
	},
	WorkGrindLegend = {
		image = "rbxassetid://110408690212412",
		locked = "rbxassetid://109899292572739",
	},
	WorkPerfectionist = {
		image = "rbxassetid://133786770257440",
		locked = "rbxassetid://123192005356386",
	},
	WorkSpecialDelivery = {
		image = "rbxassetid://112539755480736",
		locked = "rbxassetid://124999056326938",
	},
	WorkGoalGetter = {
		image = "rbxassetid://134097971957756",
		locked = "rbxassetid://118957145672218",
	},
	RowFirstStrokes = {
		image = "rbxassetid://87475873822214",
		locked = "rbxassetid://83068406255127",
	},
	RowLakeRegular = {
		image = "rbxassetid://134853704945757",
		locked = "rbxassetid://131593448641623",
	},
	RowSteadyRower = {
		image = "rbxassetid://87950790216304",
		locked = "rbxassetid://77707999406641",
	},
	RowChampion = {
		image = "rbxassetid://87440638285028",
		locked = "rbxassetid://85038700132366",
	},
	RowLegend = {
		image = "rbxassetid://123739957573917",
		locked = "rbxassetid://114240137803960",
	},
}

return MedalArt
