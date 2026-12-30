--!strict
-- (Level 15) What's saved of a player's rowing, and the rules for it (docs/gameplay/ROWING_PLAN.md): whose turn each
-- course is, which boat, the two rewarded rows an hour, and rowing points. Pure: every function takes the save, and
-- the time where it counts (os.time()).

local Boats = require("../Config/Boats")
local Fitness = require("../Config/Fitness")
local Rowing = require("../Config/Rowing")

export type Saved = {
	Rows: number, -- finished, ever: the medals and the boat go by it
	Points: number, -- rowing points; only ever added to
	Turn: number, -- the next row's course (Config/Boats COURSES, in turn)
	Hour: number, -- the clock hour (os.time() // 3600) the rewarded rows below belong to
	Rewarded: number, -- how many in that hour gave Fitness XP and XP
}

-- What one finished row gave.
export type Given = {
	fitnessXp: number, -- (0 for both when the hour's two are used)
	playerXp: number,
	points: number,
	rows: number, -- now
	totalPoints: number, -- now
	clubBoat: boolean, -- the next row is the first in the club boat
	cedarbrook: boolean, -- this one reached the points Cedarbrook's rowing asks for
	fitnessBefore: Fitness.LevelInfo,
	fitnessAfter: Fitness.LevelInfo,
}

local RowingRules = {}

local function whole(n: unknown): number
	return if type(n) == "number" and n == n and n < math.huge then math.max(0, math.floor(n)) else 0
end

-- The player's part of the save, with anything missing or broken put right. An older save has none yet: 0 rows.
function RowingRules.of(data: any): Saved
	local saved = data.Rowing
	if type(saved) ~= "table" then
		saved = {}
		data.Rowing = saved
	end
	for _, key in { "Rows", "Points", "Turn", "Hour", "Rewarded" } do
		saved[key] = whole(saved[key])
	end
	if saved.Turn < 1 or saved.Turn > #Boats.COURSES then
		saved.Turn = 1
	end
	return saved
end

-- The same without touching the save (for showing it).
local function read(data: any): Saved
	local saved = if type(data) == "table" and type(data.Rowing) == "table"
		then table.clone(data.Rowing)
		else {}
	return RowingRules.of({ Rowing = saved })
end

function RowingRules.nextCourse(data: any): Boats.Course
	return Boats.COURSES[read(data).Turn]
end

-- The lake boat for the first ten finished rows, the club boat after.
function RowingRules.boat(data: any): string
	return if read(data).Rows < Rowing.CLUB_BOAT_AFTER then "Lake" else "Club"
end

-- A row sets off: the next one is the next course. (Now, not at the finish: nobody is held to a course they couldn't
-- finish, and nobody gets the same one twice running.)
function RowingRules.setOff(data: any)
	local saved = RowingRules.of(data)
	saved.Turn = saved.Turn % #Boats.COURSES + 1
end

-- How many rows still give Fitness XP and XP in this clock hour.
function RowingRules.rewardsLeft(data: any, now: number): number
	local saved = read(data)
	return if saved.Hour == now // 3600
		then math.max(0, Rowing.REWARDED_AN_HOUR - saved.Rewarded)
		else Rowing.REWARDED_AN_HOUR
end

-- When they do again: the next hour. nil while they do now.
function RowingRules.rewardsAgainAt(data: any, now: number): number?
	return if RowingRules.rewardsLeft(data, now) > 0 then nil else (now // 3600 + 1) * 3600
end

-- A finished row, all of it in one go: its points, its place in the count, and its reward if the hour has one left.
function RowingRules.finish(data: any, courseId: string, now: number): Given
	local reward = Rowing.REWARDS[courseId]
	local paid = reward ~= nil and RowingRules.rewardsLeft(data, now) > 0
	local saved = RowingRules.of(data)
	local points = saved.Points
	saved.Rows += 1
	saved.Points += Rowing.POINTS
	if paid then
		local hour = now // 3600
		saved.Rewarded = if saved.Hour == hour then saved.Rewarded + 1 else 1
		saved.Hour = hour
	end
	local fitnessXp = if paid then reward.fitnessXp else 0
	local playerXp = if paid then reward.playerXp else 0
	local before, after = Fitness.addTo(data, fitnessXp)
	data.TotalXP += playerXp
	return {
		fitnessXp = fitnessXp,
		playerXp = playerXp,
		points = Rowing.POINTS,
		rows = saved.Rows,
		totalPoints = saved.Points,
		clubBoat = saved.Rows == Rowing.CLUB_BOAT_AFTER,
		cedarbrook = points < Rowing.CEDARBROOK_POINTS and saved.Points >= Rowing.CEDARBROOK_POINTS,
		fitnessBefore = before,
		fitnessAfter = after,
	}
end

-- What a screen shows of it (docs/gameplay/ROWING_SERVER.md).
function RowingRules.view(data: any, now: number): { [string]: any }
	local saved = read(data)
	local course = Boats.COURSES[saved.Turn]
	local reward = Rowing.REWARDS[course.id]
	return {
		level = Rowing.LEVEL,
		rows = saved.Rows,
		points = saved.Points,
		pointsFor = Rowing.CEDARBROOK_POINTS,
		next = {
			id = course.id,
			name = course.name,
			seconds = reward.seconds,
			fitnessXp = reward.fitnessXp,
			playerXp = reward.playerXp,
		},
		boat = RowingRules.boat(data),
		rewardsLeft = RowingRules.rewardsLeft(data, now),
		againAt = RowingRules.rewardsAgainAt(data, now),
	}
end

-- The Row button's two lines for one player: what it does, and the line over it. `clock` writes a time the player's
-- own way; `refused`: why their last press did nothing, for a moment.
function RowingRules.button(
	view: any,
	level: number,
	clock: (at: number) -> string,
	refused: string?
): (string, string)
	if level < Rowing.LEVEL then
		return `Opens at Level {Rowing.LEVEL}`, "Rowing"
	elseif refused then
		return "Row", refused
	elseif not view then
		return "Row", Rowing.BUTTON.name
	elseif view.againAt then
		return "Row", `{view.next.name}  ·  Fitness reward again at {clock(view.againAt)}`
	end
	return "Row", `Next: {view.next.name}`
end

return RowingRules
