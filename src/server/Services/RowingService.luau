--!strict
-- (Level 15, off; docs/gameplay/ROWING_PLAN.md, ROWING_SERVER.md) Rowing on Commons Lake, from the Row button at the
-- end of the deck to the reward. Transportation & Logistics' BoatService does the rowing: it puts a player in a boat,
-- checks every buoy in its order and how fast they got there, and has them back on the deck whoever ends it. This
-- decides who may row, which course and boat it is, and what a finished row gives.
--
--   * Any time, no sign-up: players at Level 15 who aren't on a job or in a run.
--   * Calls wait while they row, and come back on the deck.
--   * A finished row is saved in one update: rowing points and the count always, Fitness XP and XP for the first two
--     each hour (Util/RowingRules). A row that isn't finished gives nothing and costs nothing.
--   * No money and no tip: it isn't a job.
--
-- Closed until Config/Rowing.open(): until then there's no button, and nothing here reads or changes a save.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Rowing = require(ReplicatedStorage.Shared.Config.Rowing)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local RowingRules = require(ReplicatedStorage.Shared.Util.RowingRules)
local AchievementService = require(script.Parent.AchievementService)
local BoatService = require(script.Parent.BoatService)
local CallService = require(script.Parent.CallService)
local DrivingService = require(script.Parent.DrivingService)
local EventService = require(script.Parent.EventService)
local JobService = require(script.Parent.JobService)
local MetricsService = require(script.Parent.MetricsService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local ProgressionService = require(script.Parent.ProgressionService)

local RowingService = {}

local WHY = {
	Job = "Finish your job first, then row",
	Event = "Finish your run first, then row",
	Busy = "Finish what you're doing first, then row",
	Full = "Every boat is out. Try again in a minute",
	Boat = "That didn't work. Please try again",
}

-- The rows begun here. (The testers' panel begins its own, with BoatService: they're none of this one's.)
type Row = { course: string, name: string, boat: string }
local rows: { [Player]: Row } = {}

-- How rowing stands for this player; nil before their save has loaded.
function RowingService.view(player: Player): { [string]: any }?
	local data = PlayerDataService.get(player)
	if not data then
		return nil
	end
	local view = RowingRules.view(data, os.time())
	view.open = Rowing.open()
	local row = rows[player]
	view.rowing = if row then row.course else nil
	return view
end

local function send(player: Player)
	if player.Parent == Players then
		Net.event("RowingUpdate"):FireClient(player, "State", RowingService.view(player))
	end
end

function RowingService.isRowing(player: Player): boolean
	return rows[player] ~= nil
end

-- Why they can't row just now (nil: they can).
local function whyNot(player: Player): string?
	-- (on the way to a whole property's next stop is no job yet: that stop waits on the phone, as for a run)
	if JobService.onJob(player) or (CallService.getActive(player) and not JobService.between(player)) then
		return WHY.Job
	elseif EventService.isTakingPart(player) then
		return WHY.Event
	elseif CallService.isPaused(player) or DrivingService.isSeated(player) then
		return WHY.Busy
	elseif not BoatService.isFree() then
		return WHY.Full
	end
	return nil
end

-- The button. Under Level 15 it only says when rowing opens, on the player's own screen.
function RowingService.row(player: Player)
	local data = PlayerDataService.get(player)
	if
		not Rowing.open()
		or not data
		or rows[player]
		or ProgressionService.getLevel(player) < Rowing.LEVEL
	then
		return
	end
	local why = whyNot(player)
	if why then
		Net.event("RowingUpdate"):FireClient(player, "Refused", why)
		return
	end
	local course, boat = RowingRules.nextCourse(data), RowingRules.boat(data)
	if not BoatService.begin(player, boat, course.id) then
		Net.event("RowingUpdate"):FireClient(player, "Refused", WHY.Boat)
		return
	end
	rows[player] = { course = course.id, name = course.name, boat = boat }
	PlayerDataService.update(player, RowingRules.setOff)
	CallService.setPaused(player, Rowing.PAUSE) -- (a call ringing now is turned down, at no cost)
	send(player)
end

local function reward(player: Player, row: Row, seconds: number)
	local given: RowingRules.Given? = nil
	local before, after = 1, 1
	PlayerDataService.update(player, function(data: any)
		before = Levels.ofData(data).level
		given = RowingRules.finish(data, row.course, os.time())
		after = Levels.ofData(data).level
	end)
	local g = given
	if not g then
		return
	end
	MetricsService.event(player, "RowFinished", math.floor(seconds + 0.5), row.course, row.boat)
	Net.event("RowingUpdate"):FireClient(player, "Reward", {
		course = row.course,
		name = row.name,
		seconds = seconds,
		fitnessXp = g.fitnessXp,
		playerXp = g.playerXp,
		points = g.points,
		rows = g.rows,
		totalPoints = g.totalPoints,
		pointsFor = Rowing.CEDARBROOK_POINTS,
		clubBoat = g.clubBoat,
		cedarbrook = g.cedarbrook,
		againAt = RowingRules.rewardsAgainAt(PlayerDataService.get(player), os.time()),
		level = after,
		leveledUp = after > before,
		fitnessLevel = g.fitnessAfter.level,
		fitnessLevelUp = g.fitnessAfter.level > g.fitnessBefore.level,
		walkSpeed = g.fitnessAfter.speed,
	})
	AchievementService.check(player)
end

local function onBoat(player: Player, event: BoatService.Event)
	local row = rows[player]
	if not row or (event.kind ~= "Finished" and event.kind ~= "Out") then
		return
	end
	rows[player] = nil -- (first: whatever comes after, a row is over once)
	if event.kind == "Finished" then
		BoatService.finish(player) -- back on the deck
	end
	CallService.endPause(player, Rowing.PAUSE)
	if event.kind == "Finished" then
		reward(player, row, event.seconds or 0)
	elseif event.why ~= "Left" then
		MetricsService.event(player, "RowStopped", 1, row.course, event.why)
	end
	send(player)
end

-- The button: the game's own, at the end of the deck. Its words are each player's own (RowingController).
local function setUpButton()
	local b = Rowing.BUTTON
	local part = Instance.new("Part")
	part.Name = "RowButton"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1)
	part.Position = Vector3.new(b.x, b.y, b.z)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Row"
	prompt.ActionText = "Row"
	prompt.ObjectText = b.name
	prompt.MaxActivationDistance = b.reach
	prompt.RequiresLineOfSight = false
	prompt.Parent = part
	CollectionService:AddTag(prompt, b.tag)
	prompt.Triggered:Connect(RowingService.row)
	part.Parent = Workspace
end

function RowingService.Start()
	local limiter = RateLimiter.new(4, 1)
	Net.func("GetRowing").OnServerInvoke = function(player: Player)
		return if limiter:allow(player) then RowingService.view(player) else nil
	end
	if not Rowing.open() then
		return
	end
	BoatService.onEvent(onBoat)
	setUpButton()
	PlayerDataService.onLoaded(function(player: Player)
		send(player)
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		rows[player] = nil
		limiter:forget(player)
	end)
end

return RowingService
