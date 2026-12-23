--!strict
-- A player's public profile (Milestone 8; docs/gameplay/MILESTONE_8_PLAN.md, section 4): what
-- another player in the server may see, built from the save on the server (PlayerCardService).
--
-- Built field by field from a fixed list, never by copying the save, so nothing private can slip
-- through: no cash or Bank, no transactions, no inventory or storage, no prices, no home layout, no
-- contacts, no messages, no settings. Career earnings only when the player has turned on "Show
-- career earnings" (Settings.ShowEarnings, off by default). A Lune test feeds a full save in and
-- checks every key that comes out.
--
-- Pure Luau with no requires (the configs and WorkHistory.summary come in through `ctx`), for Lune.

local PublicProfile = {}

-- (Milestone 9) `level`: the skill's level (Util/SkillLevels), when the server passes levelOf.
export type Skill = { id: string, name: string, icon: string, xp: number, level: number? }

export type Card = {
	userId: number,
	name: string, -- @username
	displayName: string,
	level: number,
	title: string?, -- the highest career milestone reached ("Maplewood Professional")
	stars: number,
	since: number, -- first joined (os.time), 0 if unknown
	career: {
		jobs: number,
		perfect: number,
		professionalXp: number,
		packages: number,
		largestRoute: number,
		topSkills: { Skill }, -- up to 3, most experience first
		earnings: number?, -- only with Settings.ShowEarnings
		-- (Milestone 9) the course and certification ids the player holds (Config/Qualifications)
		trained: { string }?,
		certified: { string }?,
		-- (Milestone 10.4) weeks with all three weekly goals done (the profile emblem)
		weeklyGoals: number?,
	},
	fitness: { level: number, runs: number },
	-- (Phone, Julie 2026-12-22) `shown`: the up to three medals on the card, the ones they picked or
	-- their three best (Util/MedalView.shown, worked out by the server; no dates)
	achievements: { earned: { string }, total: number, shown: { string }? },
	lifestyle: { home: string, pieces: number, vehicle: string? },
}

export type Context = {
	userId: number,
	name: string,
	displayName: string,
	level: number,
	title: string?,
	fitnessLevel: number,
	skills: { any }, -- Config/Skills LIST
	jobs: { [string]: any }, -- Config/Jobs
	achievementIds: { [string]: boolean }, -- every achievement that exists
	achievementsTotal: number,
	homeName: string,
	vehicle: string?,
	summary: (data: any, skills: { any }, jobs: { [string]: any }) -> any, -- WorkHistory.summary
	levelOf: ((xp: number) -> number)?, -- (9) SkillLevels.levelFor
	qualifications: ((data: any) -> { trained: { string }, certified: { string } })?, -- (9)
	shown: { string }?, -- (Phone, 2026-12-22) the card's medals (MedalView.shown)
}

PublicProfile.TOP_SKILLS = 3

local function tableOf(v: unknown): { [any]: any }
	return if type(v) == "table" then v :: any else {}
end

local function count(v: unknown): number
	if type(v) ~= "number" or v ~= v or v < 0 then
		return 0
	end
	return math.floor(v)
end

-- How many pieces of furniture and decoration stand in the player's current home.
function PublicProfile.pieces(data: any): number
	local homes = tableOf(tableOf(data).Homes)
	local layout = tableOf(tableOf(homes.Layouts)[homes.Current])
	local n = 0
	for _, itemId in tableOf(layout.Spots) do
		if type(itemId) == "string" and itemId ~= "" then
			n += 1
		end
	end
	for _, itemId in tableOf(layout.Decor) do
		if type(itemId) == "string" and itemId ~= "" then
			n += 1
		end
	end
	return n
end

-- The skills with the most experience, up to TOP_SKILLS, ties by the skill list's order.
function PublicProfile.topSkills(data: any, skills: { any }, levelOf: ((xp: number) -> number)?): { Skill }
	local xp = tableOf(tableOf(data).SkillXP)
	local list: { Skill } = {}
	for _, skill in skills do
		local n = count(xp[skill.id])
		if n > 0 then
			table.insert(list, {
				id = skill.id,
				name = skill.name,
				icon = skill.icon or "",
				xp = n,
				level = if levelOf then levelOf(n) else nil,
			})
		end
	end
	local order = {}
	for i, skill in skills do
		order[skill.id] = i
	end
	table.sort(list, function(a, b)
		if a.xp ~= b.xp then
			return a.xp > b.xp
		end
		return (order[a.id] or 0) < (order[b.id] or 0)
	end)
	local top = {}
	for i = 1, math.min(PublicProfile.TOP_SKILLS, #list) do
		top[i] = list[i]
	end
	return top
end

-- The achievements earned (ids that exist, sorted), from the save's Achievements (id -> when).
function PublicProfile.earned(data: any, ids: { [string]: boolean }): { string }
	local list = {}
	for id, when in tableOf(tableOf(data).Achievements) do
		if type(id) == "string" and ids[id] and when ~= nil and when ~= false then
			table.insert(list, id)
		end
	end
	table.sort(list)
	return list
end

function PublicProfile.build(data: any, ctx: Context): Card
	local d = tableOf(data)
	local stats = tableOf(d.Stats)
	local summary = tableOf(ctx.summary(d, ctx.skills, ctx.jobs))
	local events = tableOf(d.Events)
	-- (12ad) both Running Clubs' finished runs (Config/Events ids)
	local runs = count(tableOf(events.RunningClub).Completed)
		+ count(tableOf(events.WestbridgeRunningClub).Completed)
	local show = tableOf(d.Settings).ShowEarnings == true
	local quals = if ctx.qualifications then ctx.qualifications(d) else nil
	return {
		userId = ctx.userId,
		name = ctx.name,
		displayName = ctx.displayName,
		level = ctx.level,
		title = ctx.title,
		stars = count(d.Stars),
		since = count(d.FirstJoinTime),
		career = {
			jobs = count(summary.jobs),
			perfect = count(summary.perfect),
			professionalXp = count(summary.skillXp),
			packages = count(summary.packages),
			largestRoute = count(stats.LargestRoute),
			topSkills = PublicProfile.topSkills(d, ctx.skills, ctx.levelOf),
			earnings = if show then count(summary.earnings) else nil,
			trained = if quals then quals.trained else nil,
			certified = if quals then quals.certified else nil,
			weeklyGoals = count(type(d.Goals) == "table" and d.Goals.Weeks or 0),
		},
		fitness = { level = ctx.fitnessLevel, runs = runs },
		achievements = {
			earned = PublicProfile.earned(d, ctx.achievementIds),
			total = ctx.achievementsTotal,
			shown = ctx.shown,
		},
		lifestyle = { home = ctx.homeName, pieces = PublicProfile.pieces(d), vehicle = ctx.vehicle },
	}
end

return PublicProfile
