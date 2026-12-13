--!strict
-- Career milestones (Milestone 7.5; docs/gameplay/MILESTONE_7_PLAN.md): a level that marks a chapter
-- of the player's working life, presented once on the level-up card with its own look.
--
-- Level 10 is Maplewood Professional. Reaching it (or joining already there) gives, once each and
-- server-side (ProfessionalService):
--   * the Skills app (Config/Apps, unlocked by level like any app);
--   * the Maplewood Professional Cap (Config/Lifestyle `grant`), never sold, never put on for you;
--   * the Maplewood Professional achievement (Config/Achievements, Career);
--   * Mr. Collins's message (Config/MessageTexts MILESTONES), kept from inbox trimming.
-- Nothing here pays: no cash, XP, skill XP, stars or bonuses. The cap is the milestone's reward.
--
-- The card (Util/Unlocks kind "Milestone") is announced once, through the level-unlock system: held
-- during a job, an event or a ringing call, and saved until seen, so a player who leaves first sees
-- it on the next visit.
--
-- Later chapters (Westbridge at level 11 and on) are roadmap only (docs/world/MAPLEWOOD_ROADMAP.md).
-- No requires and no Roblox APIs (Lune tests).

export type Milestone = {
	id: string, -- saved key ("Milestone:<id>" in Unlocks, MessageState.Milestones); never rename
	level: number,
	name: string,
	headline: string,
	tagline: string,
	emblem: string, -- the big text on the emblem
	app: string, -- the app it opens (its card line's Open button)
	cap: string?, -- the Lifestyle item given (its `grant` level must match)
	achievement: string?, -- the Achievements id that recognises it
	message: string?, -- the MessageTexts.MILESTONES key Mr. Collins sends
}

local Milestones = {}

Milestones.LIST = {
	{
		id = "MaplewoodProfessional",
		level = 10,
		name = "Maplewood Professional",
		headline = "Maplewood Professional",
		tagline = "You arrived with nothing. You've earned the trust of an entire community.",
		emblem = "10",
		app = "Skills",
		cap = "MaplewoodProfessionalCap",
		achievement = "MaplewoodProfessional",
		message = "MaplewoodProfessional",
	},
} :: { Milestone }

-- The look (RGB, no Color3 here for Lune): forest green and gold.
Milestones.COLORS = {
	green = { 20, 83, 45 },
	greenDark = { 12, 52, 28 },
	greenLight = { 34, 120, 68 },
	gold = { 234, 179, 8 },
	goldLight = { 253, 224, 71 },
	cream = { 254, 249, 231 },
}

Milestones.byId = {} :: { [string]: Milestone }
for _, m in Milestones.LIST do
	assert(Milestones.byId[m.id] == nil, `duplicate milestone {m.id}`)
	Milestones.byId[m.id] = m
end

-- The milestones reached at this level, lowest first.
function Milestones.reached(level: number): { Milestone }
	local out = {}
	for _, m in Milestones.LIST do
		if level >= m.level then
			table.insert(out, m)
		end
	end
	return out
end

return Milestones
