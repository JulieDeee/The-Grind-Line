--!strict
-- Achievements (Milestone 5A.5; docs/gameplay/MILESTONE_5A_PLAN.md): recognition for what a player
-- has done in The Grind Line. One list for every part of a player's life (Career, Business,
-- Fitness, Community, Wealth, Lifestyle, Exploration). Phase 5A.5 added the seven Running Club
-- medals; Phase 7.5 the one Career achievement, Maplewood Professional (level 10).
--   * An achievement is earned when one of the player's statistics (Util/AchievementLogic STATS,
--     read from the save on the server) reaches its requirement.
--   * The server unlocks it (AchievementService), saves when, and never takes it back.
--   * Rewards are recognition only for now. `rewards` is for later cosmetic items and player titles;
--     nothing reads it yet, and every entry here leaves it empty.
-- No Roblox APIs (Lune tests).

local Levels = if script then require(script.Parent.Levels) else (require :: any)("./Levels")
local Rowing = if script then require(script.Parent.Rowing) else (require :: any)("./Rowing")

export type Category =
	"Career"
	| "Business"
	| "Fitness"
	| "Community"
	| "Wealth"
	| "Lifestyle"
	| "Exploration"
export type Rarity = "Bronze" | "Silver" | "Gold" | "Elite"

-- What earns it: a statistic (an id in AchievementLogic.STATS) reaching `count`.
export type Requirement = {
	stat: string,
	count: number,
	unit: string, -- one of it ("run")
	units: string, -- more than one ("runs")
}

-- Later: a cosmetic item or a player title that comes with it (not built yet).
export type Reward = {
	kind: "Title" | "Cosmetic",
	id: string,
}

export type Achievement = {
	id: string, -- saved key; never rename or reuse
	name: string,
	description: string, -- how to earn it
	category: Category,
	group: string, -- the heading it shows under ("Running Club")
	icon: string, -- emoji for the group and the notification
	emblem: string, -- what's struck on the medal's face
	rarity: Rarity,
	requirement: Requirement,
	rewards: { Reward }?,
	-- "LevelCard": announced by the level-up card (a milestone), never by its own notice, so the
	-- player gets one celebration. It still shows in the collection. "HomePage": the phone's "Welcome
	-- home" page announces it (home buying).
	announcedBy: string?,
	-- (Level 11) The customers (Config/NPCs ids) a job must be finished for, one each: its statistic
	-- counts those served (AchievementLogic.customersServed, from the saved Stats.ByJob).
	customers: { string }?,
}

local Achievements = {}

-- The order the collection shows categories in, and their names.
Achievements.CATEGORIES = {
	{ id = "Career", name = "Career" },
	{ id = "Business", name = "Business" },
	{ id = "Fitness", name = "Fitness" },
	{ id = "Community", name = "Community" },
	{ id = "Wealth", name = "Wealth" },
	{ id = "Lifestyle", name = "Lifestyle" },
	{ id = "Exploration", name = "Exploration" },
} :: { { id: Category, name: string } }

-- How each rarity's medal looks: RGB triples (no Color3 here, for Lune). `face` is the metal's
-- gradient (light, mid, dark), `rim` its edge, `ribbon` the two ribbon colors, `ink` the emblem.
export type MedalStyle = {
	name: string,
	face: { { number } },
	rim: { number },
	ribbon: { { number } },
	ink: { number },
}

Achievements.RARITIES = {
	Bronze = {
		name = "Bronze",
		face = { { 240, 190, 140 }, { 205, 127, 50 }, { 150, 85, 35 } },
		rim = { 120, 66, 26 },
		ribbon = { { 22, 101, 52 }, { 20, 83, 45 } },
		ink = { 92, 48, 16 },
	},
	Silver = {
		name = "Silver",
		face = { { 250, 251, 252 }, { 196, 202, 210 }, { 140, 148, 160 } },
		rim = { 110, 118, 130 },
		ribbon = { { 30, 64, 120 }, { 23, 47, 92 } },
		ink = { 60, 68, 80 },
	},
	Gold = {
		name = "Gold",
		face = { { 255, 236, 160 }, { 245, 184, 61 }, { 190, 128, 20 } },
		rim = { 150, 98, 10 },
		ribbon = { { 153, 27, 27 }, { 120, 20, 20 } },
		ink = { 110, 66, 6 },
	},
	-- Purple and platinum.
	Elite = {
		name = "Platinum",
		face = { { 252, 252, 255 }, { 214, 214, 230 }, { 160, 156, 186 } },
		rim = { 109, 40, 217 },
		ribbon = { { 124, 58, 237 }, { 76, 29, 149 } },
		ink = { 76, 29, 149 },
	},
} :: { [Rarity]: MedalStyle }

local function runs(count: number): Requirement
	return { stat = "RunningClubRuns", count = count, unit = "run", units = "runs" }
end

Achievements.LIST = {
	{
		id = "RunFirstSteps",
		name = "First Steps",
		description = "Finish your first Running Club run.",
		category = "Fitness",
		group = "Running Club",
		icon = "🏃",
		emblem = "1",
		rarity = "Bronze",
		requirement = runs(1),
	},
	{
		id = "RunNeighborhoodRunner",
		name = "Neighborhood Runner",
		description = "Finish 5 Running Club runs.",
		category = "Fitness",
		group = "Running Club",
		icon = "🏃",
		emblem = "5",
		rarity = "Bronze",
		requirement = runs(5),
	},
	{
		id = "RunDedicatedRunner",
		name = "Dedicated Runner",
		description = "Finish 15 Running Club runs.",
		category = "Fitness",
		group = "Running Club",
		icon = "🏃",
		emblem = "15",
		rarity = "Silver",
		requirement = runs(15),
	},
	{
		id = "RunMaplewoodAthlete",
		name = "Maplewood Athlete",
		description = "Finish 30 Running Club runs.",
		category = "Fitness",
		group = "Running Club",
		icon = "🏃",
		emblem = "30",
		rarity = "Silver",
		requirement = runs(30),
	},
	{
		id = "RunClubChampion",
		name = "Running Club Champion",
		description = "Finish 50 Running Club runs.",
		category = "Fitness",
		group = "Running Club",
		icon = "🏃",
		emblem = "50",
		rarity = "Gold",
		requirement = runs(50),
	},
	{
		id = "RunMaplewoodLegend",
		name = "Maplewood Legend",
		description = "Finish 100 Running Club runs.",
		category = "Fitness",
		group = "Running Club",
		icon = "🏃",
		emblem = "100",
		rarity = "Gold",
		requirement = runs(100),
	},
	{
		id = "RunEliteAthlete",
		name = "Elite Athlete",
		description = "Finish 150 Running Club runs.",
		category = "Fitness",
		group = "Running Club",
		icon = "🏃",
		emblem = "150",
		rarity = "Elite",
		requirement = runs(150),
	},
	-- Career (Milestone 7.5). The level comes from the server (AchievementService works it out from
	-- TotalXP), as `PlayerLevel`. Its reward is the commemorative cap, given with the milestone
	-- (Config/Milestones), not here.
	{
		id = "MaplewoodProfessional",
		name = "Maplewood Professional",
		description = "Reach level 10: Maplewood's first professional milestone.",
		category = "Career",
		group = "Maplewood",
		icon = "🎓",
		emblem = "10",
		rarity = "Gold",
		requirement = { stat = "PlayerLevel", count = 10, unit = "level", units = "levels" },
		announcedBy = "LevelCard",
	},
	-- (Julie, 2026-12-22: "i do like the known around westbridge medal") A job finished for each of
	-- Level 11's 12 customers, past jobs counted: worked out from the saved jobs by job
	-- (Stats.ByJob) and each customer's jobs in Config/NPCs, so the save doesn't change. No job is
	-- shared between two customers (a Lune test keeps it so). Recognition only.
	{
		id = "KnownAroundWestbridge",
		name = "Known Around Westbridge",
		description = "Finish a job for each of Westbridge's 12 Level 11 customers.",
		category = "Career",
		group = "Westbridge",
		icon = "🌉",
		emblem = "12",
		rarity = "Gold",
		requirement = { stat = "WestbridgeCustomers", count = 12, unit = "customer", units = "customers" },
		customers = {
			"Bennett",
			"Ortiz",
			"Becker",
			"Sawyer",
			"Hayes",
			"Dawson",
			"Delgado",
			"Young",
			"Quinn",
			"Ellis",
			"Jensen",
			"Turner",
		},
	},
	-- Skill levels (Milestone 9.1; docs/gameplay/MILESTONE_9_PLAN.md, section 2). Recognition only.
	{
		id = "CareerSkilled",
		name = "Skilled",
		description = "Reach level 5 in any professional skill.",
		category = "Career",
		group = "Professional skills",
		icon = "📈",
		emblem = "5",
		rarity = "Silver",
		requirement = { stat = "TopSkillLevel", count = 5, unit = "level", units = "levels" },
	},
	{
		id = "CareerExpert",
		name = "Expert",
		description = "Reach level 10 in any professional skill.",
		category = "Career",
		group = "Professional skills",
		icon = "🏆",
		emblem = "10",
		rarity = "Gold",
		requirement = { stat = "TopSkillLevel", count = 10, unit = "level", units = "levels" },
	},
	-- Certifications (Milestone 9.3). Recognition only.
	{
		id = "CareerCertified",
		name = "Certified",
		description = "Earn your first professional certificate at the Certification Office.",
		category = "Career",
		group = "Professional skills",
		icon = "📜",
		emblem = "1",
		rarity = "Gold",
		requirement = { stat = "Certifications", count = 1, unit = "certificate", units = "certificates" },
	},
	{
		id = "CareerMasterOfAll",
		name = "Certified in Everything",
		description = "Be certified in all seven professional skills.",
		category = "Career",
		group = "Professional skills",
		icon = "🌟",
		emblem = "7",
		rarity = "Elite",
		requirement = { stat = "Certifications", count = 7, unit = "certificate", units = "certificates" },
	},
	-- (Julie, 2026-12-23: "yes add all five but we should also have a 500 jobs completed") The six
	-- work medals, under their own "Work" heading. Each reads a count the save already keeps
	-- (Util/AchievementLogic STATS), so past work counts and the save doesn't change. Recognition
	-- only. Pictures: assets/Medals/<id>.png, uploaded only with Julie's yes (Config/MedalArt);
	-- until then they show the drawn medal. Grind Veteran's name and metal are Executive
	-- Development's proposal.
	{
		id = "WorkHardWorker",
		name = "Hard Worker",
		description = "Finish 100 jobs.",
		category = "Career",
		group = "Work",
		icon = "🧰",
		emblem = "100",
		rarity = "Silver",
		requirement = { stat = "JobsFinished", count = 100, unit = "job", units = "jobs" },
	},
	{
		id = "WorkGrindVeteran",
		name = "Grind Veteran",
		description = "Finish 500 jobs.",
		category = "Career",
		group = "Work",
		icon = "🧰",
		emblem = "500",
		rarity = "Gold",
		requirement = { stat = "JobsFinished", count = 500, unit = "job", units = "jobs" },
	},
	{
		id = "WorkGrindLegend",
		name = "Grind Legend",
		description = "Finish 1,000 jobs.",
		category = "Career",
		group = "Work",
		icon = "🧰",
		emblem = "1000",
		rarity = "Elite",
		requirement = { stat = "JobsFinished", count = 1000, unit = "job", units = "jobs" },
	},
	{
		id = "WorkPerfectionist",
		name = "Perfectionist",
		description = "Earn Perfect on 100 jobs.",
		category = "Career",
		group = "Work",
		icon = "🧰",
		emblem = "100",
		rarity = "Gold",
		requirement = { stat = "PerfectJobs", count = 100, unit = "Perfect job", units = "Perfect jobs" },
	},
	{
		id = "WorkSpecialDelivery",
		name = "Special Delivery",
		description = "Deliver 500 packages.",
		category = "Career",
		group = "Work",
		icon = "🧰",
		emblem = "500",
		rarity = "Silver",
		requirement = { stat = "PackagesDelivered", count = 500, unit = "package", units = "packages" },
	},
	{
		id = "WorkGoalGetter",
		name = "Goal Getter",
		description = "Finish all of a week's goals in 10 different weeks.",
		category = "Career",
		group = "Work",
		icon = "🧰",
		emblem = "10",
		rarity = "Gold",
		requirement = { stat = "GoalWeeks", count = 10, unit = "week", units = "weeks" },
	},
	-- Community (Milestone 8.2; docs/gameplay/MILESTONE_8_PLAN.md, section 6). Recognition only.
	-- (12ad, Julie, 2026-12-21) The group is "Neighbors", no longer "Maplewood community": both
	-- Running Clubs' runs count towards Running Mates and Community Regular. Shown only, never saved.
	{
		id = "CommunityRunningMates",
		name = "Running Mates",
		description = "Finish a Running Club run that another player finishes too.",
		category = "Community",
		group = "Neighbors",
		icon = "🤝",
		emblem = "2",
		rarity = "Bronze",
		requirement = { stat = "RunsTogether", count = 1, unit = "run together", units = "runs together" },
	},
	{
		id = "CommunityRegular",
		name = "Community Regular",
		description = "Finish a Running Club run and stay to the end of an Evening Social.",
		category = "Community",
		group = "Neighbors",
		icon = "🏘️",
		emblem = "★",
		rarity = "Bronze",
		requirement = { stat = "CommunityActivities", count = 2, unit = "activity", units = "activities" },
	},
	{
		id = "CommunityGoodNeighbor",
		name = "Good Neighbor",
		description = "Stay to the end of 5 Evening Socials.",
		category = "Community",
		group = "Neighbors",
		icon = "🎶",
		emblem = "5",
		rarity = "Silver",
		requirement = { stat = "EveningSocials", count = 5, unit = "Social", units = "Socials" },
	},
} :: { Achievement }

-- (Home buying, 2026-12-27; named on the phone pages Julie approved that day) In the collection once homes are
-- for sale. Its picture (assets/Medals/FirstHome.png) isn't uploaded yet: until then it's a drawn medal.
Achievements.FIRST_HOME = {
	id = "FirstHome",
	name = "First Home",
	description = "Buy your first home.",
	category = "Lifestyle",
	group = "Home",
	icon = "🏠",
	emblem = "1",
	rarity = "Gold",
	requirement = { stat = "HomesOwned", count = 1, unit = "home", units = "homes" },
	announcedBy = "HomePage",
} :: Achievement
if Levels.HOMES_FOR_SALE then
	table.insert(Achievements.LIST, Achievements.FIRST_HOME)
end

-- (Level 17; named on the company's pages) In the collection once companies are open. Its picture
-- (assets/Medals/FirstCompany.png) waits for Julie's own yes: until it's uploaded it's a drawn medal.
Achievements.FIRST_COMPANY = {
	id = "FirstCompany",
	name = "Open for Business",
	description = "Register your first company.",
	category = "Business",
	group = "Business",
	icon = "🏪",
	emblem = "1",
	rarity = "Silver",
	requirement = { stat = "CompaniesOwned", count = 1, unit = "company", units = "companies" },
} :: Achievement
if Levels.COMPANIES then
	table.insert(Achievements.LIST, Achievements.FIRST_COMPANY)
end

-- (Level 15; docs/gameplay/ROWING_PLAN.md section 5) Rowing's five, in the collection once it's open. The counts are the
-- ones on Julie's pictures (assets/Medals/Row*.png), which aren't uploaded yet: until then they're drawn medals.
local function rows(id: string, name: string, count: number, rarity: Rarity): Achievement
	return {
		id = id,
		name = name,
		description = if count == 1
			then "Finish your first row on Commons Lake."
			else `Finish {count} rows on Commons Lake.`,
		category = "Fitness",
		group = "Rowing",
		icon = "🚣",
		emblem = tostring(count),
		rarity = rarity,
		requirement = { stat = "RowsFinished", count = count, unit = "row", units = "rows" },
	}
end
Achievements.ROWING = {
	rows("RowFirstStrokes", "First Strokes", 1, "Bronze"),
	rows("RowLakeRegular", "Lake Regular", 10, "Bronze"),
	rows("RowSteadyRower", "Steady Rower", 25, "Silver"),
	rows("RowChampion", "Rowing Champion", 50, "Gold"),
	rows("RowLegend", "Legend of the Lake", 100, "Elite"),
} :: { Achievement }
if Rowing.open() then
	for _, a in Achievements.ROWING do
		table.insert(Achievements.LIST, a)
	end
end

Achievements.byId = {} :: { [string]: Achievement }
for _, a in Achievements.LIST do
	assert(Achievements.byId[a.id] == nil, `duplicate achievement id {a.id}`)
	Achievements.byId[a.id] = a
end

return Achievements
