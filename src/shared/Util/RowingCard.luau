--!strict
-- (Level 15, off) What the phone says about rowing (Department 12; docs/gameplay/ROWING_PLAN.md section 6): the
-- Rowing card on Community's Fitness page, and the card after a finished row. The figures are the server's
-- (Util/RowingRules' view, RowingService's "Reward"); this turns them into words. Pure: times come in, and `clock`
-- writes one the player's own way.

local Boats = require("../Config/Boats")
local Rowing = require("../Config/Rowing")
local Community = require("./Community")

-- Where the points lead. Named here until Config/Districts has the district.
local CEDARBROOK = "Cedarbrook"

export type Medal = { name: string, count: number }

export type Card = {
	locked: boolean, -- the player is below its level
	level: number,
	place: string, -- "Commons Lake"
	course: { title: string, text: string }, -- "Next course", "Buoy Weave · about 1:20" (or the one they're on)
	reward: { open: boolean, title: string, text: string }, -- what the next row gives, or when Fitness XP is back
	points: { now: string, of: string, fraction: number, note: string },
	rows: string, -- "12 rows"
	medal: string?, -- "Steady Rower · 12 of 25 rows" (nil: no medals to show)
	directions: "Go" | "Stop" | "None", -- (None: they're on the water)
}

export type Finish = {
	title: string,
	name: string, -- "Buoy Weave · 1:19"
	xp: string?, -- "+140 Fitness XP   +35 XP" (nil: the hour's two rewards are used)
	points: string, -- "+10 rowing points"
	total: string, -- "120 of 200"
	fraction: number,
	news: { string }, -- a new level, a new Fitness level
	notes: { string }, -- what this row opened, and when Fitness XP is back
	button: string,
}

local RowingCard = {}

-- 82 -> "about 1:20": a course's time is only an estimate, so to the nearest 5 seconds.
function RowingCard.about(seconds: number): string
	return `about {Community.clock(math.floor(seconds / 5 + 0.5) * 5)}`
end

local function rowsText(n: number): string
	return `{Community.number(n)} {if n == 1 then "row" else "rows"}`
end

local function xpParts(fitnessXp: number, playerXp: number): { string }
	local parts = {}
	if fitnessXp > 0 then
		table.insert(parts, `+{fitnessXp} Fitness XP`)
	end
	if playerXp > 0 then
		table.insert(parts, `+{playerXp} XP`)
	end
	return parts
end

-- The next medal by rows, and how far along it is.
local function medalText(medals: { Medal }, rows: number): string?
	local nearest: Medal? = nil
	for _, m in medals do
		if m.count > rows and (nearest == nil or m.count < nearest.count) then
			nearest = m
		end
	end
	if nearest then
		return `{nearest.name} · {Community.number(rows)} of {Community.number(nearest.count)}`
	end
	return if #medals > 0 then "You have them all" else nil
end

local function courseName(id: string): string
	for _, c in Boats.COURSES do
		if c.id == id then
			return c.name
		end
	end
	return id
end

-- The Rowing card. `view`: the server's (GetRowing). `medals`: the rowing ones. `leading`: the guide leads to the deck
-- now. `now`: the server's time.
function RowingCard.fitness(
	view: { [string]: any },
	level: number,
	medals: { Medal },
	leading: boolean,
	now: number,
	clock: (at: number) -> string
): Card
	local rows, points, needs = view.rows, view.points, math.max(1, view.pointsFor)
	-- (the rewards are back once the hour is over, without asking the server)
	local closed = view.againAt ~= nil and now < view.againAt
	local left = if view.againAt then nil else view.rewardsLeft
	-- (on the water: what this row gives; the server's `next` is already the one after it)
	local row = view.rowing and Rowing.REWARDS[view.rowing] or view.next
	local gives = table.concat(xpParts(row.fitnessXp, row.playerXp), " · ")
	return {
		locked = level < view.level,
		level = view.level,
		place = Rowing.BUTTON.name,
		course = if view.rowing
			then { title = "On the water now", text = courseName(view.rowing) }
			else {
				title = "Next course",
				text = `{view.next.name} · {RowingCard.about(view.next.seconds)}`,
			},
		reward = if closed
			then { open = false, title = "Fitness reward", text = `Fitness XP again at {clock(view.againAt)}` }
			else {
				open = true,
				title = if left then `Reward · {rowsText(left)} left this hour` else "Fitness reward",
				text = gives,
			},
		points = {
			now = Community.number(points),
			of = if points < needs then `of {Community.number(needs)} points` else "points",
			fraction = math.min(1, points / needs),
			note = if points < needs
				then `Row in {CEDARBROOK}: {Community.number(needs)} points, Level {Rowing.CEDARBROOK_LEVEL}`
				else `You can row in {CEDARBROOK} from Level {Rowing.CEDARBROOK_LEVEL}`,
		},
		rows = rowsText(rows),
		medal = medalText(medals, rows),
		directions = if view.rowing then "None" elseif leading then "Stop" else "Go",
	}
end

-- The card after a finished row. `r`: RowingService's "Reward".
function RowingCard.finish(r: { [string]: any }, clock: (at: number) -> string): Finish
	local parts = xpParts(r.fitnessXp, r.playerXp)
	local news, notes = {}, {}
	if r.leveledUp then
		table.insert(news, `Level {r.level}!`)
	end
	if r.fitnessLevelUp then
		table.insert(news, `Fitness {r.fitnessLevel}!  ·  walk speed {Community.speed(r.walkSpeed)}`)
	end
	if r.clubBoat then
		table.insert(notes, "From now on you row the club boat")
	end
	if r.cedarbrook then
		table.insert(notes, `{CEDARBROOK}'s rowing is ready for you at Level {Rowing.CEDARBROOK_LEVEL}`)
	end
	if r.againAt then
		table.insert(notes, `Fitness XP again at {clock(r.againAt)}`)
	end
	local needs = math.max(1, r.pointsFor)
	return {
		title = "Row complete! 🎉",
		name = `{r.name}  ·  {Community.clock(r.seconds)}`,
		xp = if #parts > 0 then table.concat(parts, "   ") else nil,
		points = `+{r.points} rowing points`,
		total = if r.totalPoints <= needs
			then `{Community.number(r.totalPoints)} of {Community.number(needs)}`
			else `{Community.number(r.totalPoints)} in all`,
		fraction = math.min(1, r.totalPoints / needs),
		news = news,
		notes = notes,
		button = "Nice row!",
	}
end

-- Where that card goes on a screen `high` px tall when it's `tall` px: a little above the middle, as the run's own card,
-- all of it on the screen, and smaller only where it wouldn't fit. Its middle, and its scale.
function RowingCard.place(high: number, tall: number): (number, number)
	local EDGE = 6
	local scale = math.clamp((high - EDGE * 2) / math.max(1, tall), 0.5, 1)
	local half = tall * scale / 2
	return math.max(half + EDGE, math.min(high * 0.42, high - half - EDGE)), scale
end

return RowingCard
