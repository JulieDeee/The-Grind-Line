-- The phone's Community app (Milestone 5A.4; docs/gameplay/MILESTONE_5A_PLAN.md): the hub for
-- community events, Fitness and achievements. Its look was approved by Julie (Achievements on
-- 2026-12-22, Events and Fitness on 2026-12-23), on the charcoal page. Three tabs:
--   * Events: the event that's on now (or the next one), what's coming up, the week's goals and the
--     Community Board. Each event has its own page;
--   * Fitness: the level, walking speed, runs, the events that give Fitness XP, rowing (Level 15) and
--     the Running Club's and rowing's medals;
--   * Achievements (Milestone 5A.5): every medal, and each medal's own page.
-- Phone/CommunityView and Phone/AchievementsView draw the screens; this file holds what's open and
-- turns the server's views into what they show. PhoneController draws it inside its app view
-- (CommunityApp.screens). Nothing is decided here: the events and statistics are the server's
-- (EventService's views through EventController, the FitnessXP and WalkSpeed attributes), and the
-- reminder switch goes to the server, which saves it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Achievements = require(ReplicatedStorage.Shared.Config.Achievements)
local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Events = require(ReplicatedStorage.Shared.Config.Events)
local Fitness = require(ReplicatedStorage.Shared.Config.Fitness)
local Rowing = require(ReplicatedStorage.Shared.Config.Rowing)
local Community = require(ReplicatedStorage.Shared.Util.Community)
local EventClock = require(ReplicatedStorage.Shared.Util.EventClock)
local EventRoute = require(ReplicatedStorage.Shared.Util.EventRoute)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local MedalView = require(ReplicatedStorage.Shared.Util.MedalView)
local RowingCard = require(ReplicatedStorage.Shared.Util.RowingCard)
local Net = require(ReplicatedStorage.Shared.Net)
local AchievementController = require(script.Parent.AchievementController)
local EventController = require(script.Parent.EventController)
local MapsApp = require(script.Parent.MapsApp)
local Medal = require(script.Parent.Medal)
local NavigationController = require(script.Parent.NavigationController)
local AchievementsView = require(script.Parent.Parent.Phone.AchievementsView)
local CommunityView = require(script.Parent.Parent.Phone.CommunityView)
local KitModule = require(script.Parent.Parent.Phone.Kit)
local Tokens = require(script.Parent.Parent.Phone.Tokens)

local player = Players.LocalPlayer

local CommunityApp = {}

type Tab = "Events" | "Fitness" | "Achievements"

-- A page opened from a tab: an event's, a medal's, the whole board or every Fitness level.
-- `scroll` is where the tab's list was.
type Page = { kind: "Event" | "Medal" | "Board" | "Levels", id: string?, scroll: number }

local ctx: { [string]: any } = {}
local tab: Tab = "Events"
local page: Page? = nil
-- (8.3) This week's Community Board from LeaderboardService (LeaderboardUpdate), or nil.
local weekly: { [string]: any }? = nil
-- (Milestone 10.4) This week's goals from RetentionService (GoalsUpdate), or nil.
local goals: { [string]: any }? = nil
-- (Level 15) The player's rowing from RowingService (GetRowing, RowingUpdate), or nil while it's off.
local rowing: { [string]: any }? = nil
local rowingHour = 0 -- the clock hour it was sent in: its rewards are that hour's
local nextTab: Tab? = nil -- the tab the app opens on next time, if not Events
local onJob = false
-- Reminder switches pressed but not yet confirmed by the server (event id -> the new value).
local pendingReminder: { [string]: boolean } = {}
-- The Achievements tab: the kind shown, whether its menu is down, and the medals outlined as new
-- this visit.
local medals: { show: string, menu: boolean, fresh: { [string]: boolean } } =
	{ show = MedalView.ALL, menu = false, fresh = {} }
local savingCard = false
local dotted = false
local screen: ScrollingFrame? = nil -- the phone's app body, once the app has been drawn
local drawnShape = "" -- how the screen on now was laid out (shapeOf)
-- The countdowns on screen, updated in place every half second (no redraw).
type Live = { eventId: string, kind: "Clock" | "When", label: TextLabel, state: string }
local live: { Live } = {}

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function viewOf(eventId: string): { [string]: any }?
	for _, v in EventController.getViews() do
		if type(v) == "table" and v.id == eventId then
			return v
		end
	end
	return nil
end

----------------------------------------------------------------------------------------------------
-- One event, in the screens' words
----------------------------------------------------------------------------------------------------

-- When the run after this one gathers (for "Upcoming" once a run is over).
local function nextStart(event: Events.Event, t: number): number
	local at = EventClock.at(event, t)
	if at.phase == "Upcoming" then
		return at.run.start
	end
	return at.run.start + event.schedule.period
end

-- The event's next start after `t`: the server's, or the timetable's once that one has begun.
local function startsAt(event: Events.Event, t: number): number
	local view = viewOf(event.id)
	local start = view and tonumber(view.start)
	return if start and start > t then start else nextStart(event, t)
end

-- (12ad) The route of the run on now, or of the next run: the view's, except once a run is over,
-- when the card already counts down to the next one (the server's view moves on a little later).
local function routeOf(event: Events.Event, view: { [string]: any }): (Events.Route?, number)
	local list = event.routes
	if not list or #list == 0 then
		return nil, 0
	end
	local index = if type(view.route) == "table" then tonumber(view.route.index) else nil
	if view.phase == "Completed" then
		index = EventClock.routeAt(event, nextStart(event, now()))
	end
	local n = if index and list[index] then index else 1
	return list[n], n
end

local function statusOf(event: Events.Event, view: { [string]: any }): Community.Status
	local t = now()
	local run = {
		start = tonumber(view.start) or 0,
		activeAt = tonumber(view.activeAt) or 0,
		endsAt = tonumber(view.endsAt) or 0,
		doneAt = tonumber(view.doneAt) or 0,
	}
	return Community.status(run, t, nextStart(event, t))
end

-- (8.2) Invitations can be sent from the event's reminder time until its gathering ends.
local function canInvite(event: Events.Event, status: Community.Status): boolean
	return status.label == "Gathering"
		or (status.label == "Upcoming" and status.seconds <= (event.notifyBefore or 0))
end

-- What a countdown can't show by itself: when this changes, the screen is drawn again.
local function stateOf(event: Events.Event, status: Community.Status): string
	return `{status.label}/{canInvite(event, status)}`
end

local function reminderTimes(event: Events.Event): string
	return Community.reminderTimes(event.notifyBefore, event.notifyAgain)
end

local function capitalized(s: string): string
	return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end

-- A server time on the player's own clock, as the phone's status bar shows it: "4:00".
local function clockTime(at: number): string
	local t = os.date("*t", math.floor(at + 0.5))
	return Format.clock(t.hour * 60 + t.min)
end

local function directionsName(event: Events.Event): string
	return `{event.displayName} · {capitalized(event.meetingPoint.name)}`
end

-- This player's part in the run on now, or why they can't join it yet.
local function partOf(event: Events.Event, view: { [string]: any }, status: Community.Status): string?
	local social = event.kind == "Gathering" -- (8.2) the Evening Social
	local me = view.me
	if type(me) == "table" then
		if me.status == "Gathered" then
			return if social
				then "You're at the gazebo: you'll be signed in when it starts."
				else "You're at the meeting point: you'll be signed in when the run starts."
		elseif me.status == "Running" then
			return if social
				then "You're at the Social: stay by the gazebo until the end."
				else `You're running: {me.done or 0} of {me.total or 0} checkpoints.`
		elseif me.status == "Finished" then
			return if social
				then "You stayed to the end. See you at the next one!"
				else "You finished this run. See you at the next one!"
		end
	end
	if onJob and status.label ~= "Upcoming" then
		return if social
			then "Your job comes first: you can join once it's done."
			else "Your job comes first: you can join a run once it's done."
	end
	return nil
end

-- (8.2) Who else is there: "3 here", "Maya, Theo and you".
local function hereOf(
	event: Events.Event,
	view: { [string]: any },
	status: Community.Status
): { count: string, who: string }?
	local together = view.together
	if type(together) ~= "table" or (together.count or 0) <= 0 or status.label == "Upcoming" then
		return nil
	end
	local n: number = together.count
	local running = event.kind == "Route" and status.label == "In Progress"
	return {
		count = `{n} {if running then (if n == 1 then "runner" else "runners") else "here"}`,
		who = Community.whoText(
			together.others or {},
			n,
			type(view.me) == "table" and view.me.status ~= "Left"
		),
	}
end

local function modelOf(event: Events.Event, view: { [string]: any }): CommunityView.EventModel
	local status = statusOf(event, view)
	local social = event.kind == "Gathering"
	local m = event.meetingPoint
	local locked = ctx.level() < event.requires.level
	local start = startsAt(event, now())
	-- (12ad) the route this run takes, in turn: "The Park Loop · 177 m · 1:15"
	local route, number = routeOf(event, view)
	local routeLine = nil
	if route then
		local length = Community.distance(EventRoute.length(route :: any, m.x, m.z))
		routeLine = {
			title = `{if status.label == "Upcoming" then "Next run" else "This run"} · route {number} of {#(event.routes or {})}`,
			text = `{route.name} · {length} · {Community.clock(route.durationSeconds)}`,
		}
	end
	local given = if route then route.rewards else event.rewards
	local rewards = {}
	if (given.fitnessXp or 0) > 0 then
		table.insert(rewards, `+{given.fitnessXp} Fitness XP`)
	end
	if (given.playerXp or 0) > 0 then
		table.insert(rewards, `+{given.playerXp} XP`)
	end
	local reminder: boolean? = nil
	if event.notifyBefore then
		reminder = pendingReminder[event.id]
		if reminder == nil then
			reminder = view.reminder ~= false
		end
	end
	-- (not while running: the run's own guide leads)
	local running = type(view.me) == "table" and view.me.status == "Running"
	local limit = if route then route.durationSeconds else event.durationSeconds
	return {
		id = event.id,
		name = event.displayName,
		image = event.image,
		glyph = if social then "Note" else "Runner",
		phase = status.label,
		clock = Community.clock(status.seconds),
		starts = clockTime(start),
		away = Community.inWords(start - now()),
		level = event.requires.level,
		locked = locked,
		reminder = reminder,
		reminderTimes = reminderTimes(event),
		directions = if running
			then "None"
			elseif NavigationController.directionsTo() == directionsName(event) then "Stop"
			else "Go",
		canInvite = canInvite(event, status) and not locked and ctx.openPeople ~= nil,
		here = hereOf(event, view, status),
		part = partOf(event, view, status),
		meeting = capitalized(m.name),
		route = routeLine,
		gives = {
			title = if social then "For staying to the end" else "For finishing",
			text = if #rewards > 0 then table.concat(rewards, " · ") else "Community achievements (no XP)",
		},
		howLong = `Up to {Community.minutes(limit)}, after {Community.minutes(event.gatherSeconds)} to gather`,
		blurb = event.blurb,
		xp = Community.fitnessXpText(event),
	}
end

-- Every event the server has sent, soonest first, with the ones above the player's level last (in
-- the order they open).
local function eventModels(): { CommunityView.EventModel }
	local open, locked = {}, {}
	for _, coming in Community.upcoming(Events.LIST :: any, now(), startsAt) do
		local event = Events.byId[coming.id]
		local view = event and viewOf(coming.id)
		if event and view then
			local m = modelOf(event, view)
			table.insert(if m.locked then locked else open, m)
		end
	end
	table.sort(locked, function(a, b)
		return a.level < b.level
	end)
	return table.move(locked, 1, #locked, #open + 1, open)
end

----------------------------------------------------------------------------------------------------
-- Drawing
----------------------------------------------------------------------------------------------------

-- Both views draw with the same kit: charcoal, with royal blue buttons.
local kit: any = nil
local function kitOf(): any
	kit = kit or KitModule.new(nil, { surface = "Dark", accent = Tokens.COLORS.RoyalBlue })
	return kit
end

-- A medal on the charcoal page: the locked ones are dimmer.
local function medalOnDark(
	parent: Instance,
	a: Achievements.Achievement,
	size: number,
	locked: boolean
): Frame
	return Medal.new(parent, a, size, locked, true)
end

local viewDeps: CommunityView.Deps? = nil
local function depsOf(): CommunityView.Deps
	if not viewDeps then
		viewDeps = { kit = kitOf(), icon = ctx.drawIcon, medal = medalOnDark }
	end
	return viewDeps :: CommunityView.Deps
end

local medalDeps: AchievementsView.Deps? = nil
local function medalDepsOf(): AchievementsView.Deps
	if not medalDeps then
		medalDeps = {
			kit = kitOf(),
			achievements = Achievements,
			districts = MedalView.districtNames(Districts :: any),
			medal = medalOnDark,
			date = Format.date,
		}
	end
	return medalDeps :: AchievementsView.Deps
end

-- How a width lays the screens out: they're drawn again when the phone turns to another one.
local function shapeOf(width: number): string
	return `{ctx.hasRail()}/{width >= CommunityView.SIDE_BY_SIDE}/{AchievementsView.columns(width)}`
end

-- Runs `fn` once the screen has been laid out again (until then it's too short to scroll far).
local function afterLayout(fn: () -> ())
	task.spawn(function()
		RunService.Heartbeat:Wait()
		fn()
	end)
end

-- The dot on the app's icon while a new medal hasn't been looked at. Returns true if it changed.
local function showDots(): boolean
	local on = next(AchievementController.getUnseen()) ~= nil
	if on == dotted then
		return false
	end
	dotted = on
	ctx.setDot(on)
	return true
end

-- Back to how the Achievements tab opens: every medal shown, none outlined.
local function leaveMedals()
	medals.show, medals.menu, medals.fresh = MedalView.ALL, false, {}
end

local function openPage(kind: any, id: string?)
	-- (a medal opened from another medal's page keeps the list's place)
	local scroll = if page then page.scroll elseif screen then screen.CanvasPosition.Y else 0
	page = { kind = kind, id = id, scroll = scroll }
	medals.menu = false
	ctx.renderApp()
	ctx.scrollTop()
end

local function openTab(id: Tab)
	tab, page = id, nil
	leaveMedals()
	ctx.renderApp()
	ctx.scrollTop()
end

----------------------------------------------------------------------------------------------------
-- What the buttons do
----------------------------------------------------------------------------------------------------

local function toggleDirections(id: string)
	local event = Events.byId[id]
	local name = directionsName(event)
	local m = event.meetingPoint
	if NavigationController.directionsTo() == name then
		NavigationController.setDirections(nil)
		ctx.showToast("Directions off")
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		local dx, dz = root.Position.X - m.x, root.Position.Z - m.z
		if dx * dx + dz * dz <= m.radius * m.radius then
			ctx.showToast(`You're already at {m.name}`)
			return
		end
	end
	NavigationController.setDirections(Vector3.new(m.x, m.y, m.z), name, m.radius)
	ctx.showToast(
		if onJob then "Directions show once your job is done" else `Follow the gold trail to {m.name}`
	)
	if not onJob then
		task.delay(0.6, ctx.close)
	end
end

local function setReminder(id: string, on: boolean)
	local event = Events.byId[id]
	pendingReminder[id] = on
	Net.event("EventAction"):FireServer("Remind", id, on)
	ctx.showToast(
		if on
			then `⏰  We'll remind you {reminderTimes(event)} before the {event.displayName}`
			else "Reminder off"
	)
	ctx.renderApp()
end

-- "Running Club medals 3 of 7": every medal of the club's (or rowing's), opened at them.
local function medalsFor(stat: string): { MedalView.MedalLike }
	local set = {}
	for _, a in Achievements.LIST do
		if a.requirement.stat == stat then
			table.insert(set, a)
		end
	end
	return set
end
local CLUB, ROWS = "RunningClubRuns", "RowsFinished"

local function openMedalsAt(group: string)
	openTab("Achievements")
	afterLayout(function()
		if not screen or tab ~= "Achievements" or page then
			return
		end
		for _, child in screen:GetChildren() do
			if child:IsA("GuiObject") and child:GetAttribute("Section") == group then
				local y = child.AbsolutePosition.Y - screen.AbsolutePosition.Y
				screen.CanvasPosition = Vector2.new(0, math.max(0, screen.CanvasPosition.Y + y))
				return
			end
		end
	end)
end

local eventActions = {
	open = function(id: string)
		openPage("Event", id)
	end,
	directions = toggleDirections,
	invite = function()
		ctx.openPeople() -- (8.2) the People tab picks who
	end,
	remind = setReminder,
	seeBoard = function()
		openPage("Board")
	end,
	seeLevels = function()
		openPage("Levels")
	end,
	seeMedals = function()
		openMedalsAt(medalsFor(CLUB)[1].group)
	end,
	rowDirections = function()
		MapsApp.toggle(MapsApp.DECK)
	end,
	seeRowingMedals = function()
		openMedalsAt(medalsFor(ROWS)[1].group)
	end,
	live = function(id: string, kind: any, label: TextLabel)
		local event = Events.byId[id]
		local view = viewOf(id)
		if event and view then
			table.insert(
				live,
				{ eventId = id, kind = kind, label = label, state = stateOf(event, statusOf(event, view)) }
			)
		end
	end,
}

----------------------------------------------------------------------------------------------------
-- The tabs and pages
----------------------------------------------------------------------------------------------------

local function boardModel(w: { [string]: any }, all: boolean): { [string]: any }
	local me = w.me or {}
	return {
		place = Community.boardPlace(me),
		jobs = tonumber(me.jobs) or 0,
		rows = Community.boardRows(w, all),
		more = not all and #(w.top or {}) > 3,
	}
end

local function goalsModel(g: { [string]: any }): { [string]: any }
	local rows = {}
	for _, row in g.goals do
		local target = math.max(1, tonumber(row.target) or 1)
		table.insert(rows, {
			text = tostring(row.text),
			progress = math.min(tonumber(row.progress) or 0, target),
			target = target,
			done = row.done == true,
		})
	end
	return { rows = rows, completed = g.completed == true, weeks = g.weeks }
end

local function eventsTab(body: Instance, order: number)
	local lead, coming = {}, {}
	for _, m in eventModels() do
		table.insert(if m.phase ~= "Upcoming" and not m.locked then lead else coming, m)
	end
	local on = #lead > 0
	if not on and coming[1] and not coming[1].locked then
		lead = { table.remove(coming, 1) }
	end
	local g = if goals and type(goals.goals) == "table" then goals else nil
	CommunityView.events(body, order, depsOf(), {
		width = ctx.width(),
		lead = lead,
		leadNow = on,
		coming = coming,
		goals = if g then goalsModel(g) else nil,
		daysLeft = if g then Community.daysLeft(tonumber(g.endsIn) or 0) else nil,
		board = if weekly then boardModel(weekly, false) else nil,
	}, eventActions)
end

-- A set of medals and how many the player has, or nil until they've loaded.
local function medalSet(stat: string): { [string]: any }?
	local st = AchievementController.getState()
	local list, got = {}, 0
	if not st.loaded then
		return nil
	end
	for _, a in medalsFor(stat) do
		local owned = st.owned[a.id] ~= nil
		got += if owned then 1 else 0
		table.insert(list, { medal = a, owned = owned })
	end
	return if #list > 0 then { title = `{list[1].medal.group} medals`, got = got, medals = list } else nil
end

local function rowingModel(view: { [string]: any }): RowingCard.Card
	local list = {}
	for _, a: any in medalsFor(ROWS) do
		table.insert(list, { name = a.name, count = a.requirement.count })
	end
	return RowingCard.fitness(view, ctx.level(), list, MapsApp.leadingTo(MapsApp.DECK), now(), clockTime)
end

local function fitnessTab(body: Instance, order: number)
	local xp = tonumber(player:GetAttribute("FitnessXP")) or 0
	local info = Fitness.fromXp(xp)
	local f = Community.fitness(xp, info, Fitness.LEVELS, Fitness.DEFAULT_SPEED)
	local runs, distance = Community.runTotals(EventController.getViews())
	-- how to earn more: the events that give Fitness XP
	local clubs = {}
	for _, m in eventModels() do
		if m.xp then
			table.insert(clubs, m)
		end
	end
	CommunityView.fitness(body, order, depsOf(), {
		fitness = {
			level = f.level,
			maxLevel = Fitness.MAX_LEVEL,
			totalXp = f.totalXp,
			fraction = f.fraction,
			xpLeft = Community.number(info.xpForNext - info.xpIntoLevel),
			xpInto = Community.number(info.xpIntoLevel),
			xpFor = Community.number(info.xpForNext),
			isMax = f.isMax,
			speed = f.speed,
			nextUnlock = f.nextUnlock,
			slowest = Community.speed(Fitness.LEVELS[1].speed),
			fastest = Community.speed(Fitness.MAX_SPEED),
		},
		-- A job with its own pace (a dog walk) sets the speed while it lasts (MovementService).
		jobPace = if player:GetAttribute("WalkSpeedFrom") == "Job"
			then Community.speed(tonumber(player:GetAttribute("WalkSpeed")) or 0)
			else nil,
		stats = {
			{ title = "Runs finished", value = Community.number(runs), note = "club runs" },
			{ title = "Distance", value = Community.distance(distance), note = "on those runs" },
		},
		clubs = clubs,
		rowing = if rowing then rowingModel(rowing) else nil,
		medals = medalSet(CLUB),
		-- (not below rowing's level: its card is one quiet line there)
		rowingMedals = if rowing and ctx.level() >= Rowing.LEVEL then medalSet(ROWS) else nil,
	}, eventActions)
end

local function levelsPage(body: Instance, order: number)
	local rows = {}
	for i, step in Fitness.LEVELS do
		rows[i] = { xp = Community.number(step.xp), speed = Community.speed(step.speed) }
	end
	local info = Fitness.fromXp(tonumber(player:GetAttribute("FitnessXP")) or 0)
	CommunityView.levels(body, order, depsOf(), { level = info.level, rows = rows })
end

local function boardPage(body: Instance, order: number, w: { [string]: any })
	local foot = `{w.resets or ""} (Monday 00:00 UTC) · on the board in the Community Center`
	if w.preview then
		foot ..= " · Studio preview: this server only"
	end
	CommunityView.board(body, order, depsOf(), { board = boardModel(w, true), foot = foot })
end

-- "Show on my card": asks the server to save the medals picked, which sends the new state back.
local function setCard(id: string, on: boolean)
	local st = AchievementController.getState()
	local ids = {}
	for _, pick in st.card or {} do
		if pick ~= id then
			table.insert(ids, pick)
		end
	end
	if on then
		table.insert(ids, id)
	end
	if savingCard then
		return
	end
	savingCard = true
	task.spawn(function()
		local ok = AchievementController.setCard(ids)
		savingCard = false
		if not ok then
			ctx.showToast("That didn't save. Try again.")
		end
	end)
end

local function openMedal(id: string)
	openPage("Medal", id)
end

local function achievementsTab(body: Instance, order: number, id: string?)
	local st = AchievementController.getState()
	if not st.loaded then
		kitOf().card(body, {
			name = "Loading",
			title = "Loading your achievements…",
			subtitle = "They'll show here in a moment.",
			order = order,
		})
		return
	end
	-- new medals keep their gold outline for this visit; their dots go once they're on screen
	for new in AchievementController.getUnseen() do
		medals.fresh[new] = true
	end
	if ctx.isUp() then
		AchievementController.markSeen()
		showDots()
	end
	if id then
		local card = st.card or {}
		AchievementsView.page(body, order, medalDepsOf(), {
			id = id,
			state = st,
			canPick = st.card ~= nil,
			picked = table.find(card, id) ~= nil,
			pickedCount = #card,
		}, { open = openMedal, setCard = setCard })
		return
	end
	AchievementsView.tab(body, order, medalDepsOf(), {
		state = st,
		show = medals.show,
		menuOpen = medals.menu,
		unseen = medals.fresh,
		width = ctx.width(),
	}, {
		open = openMedal,
		setShow = function(kind: string)
			medals.show, medals.menu = kind, false
			ctx.renderApp()
		end,
		toggleMenu = function()
			medals.menu = not medals.menu
			ctx.renderApp()
		end,
	})
end

-- Draws the page that's open. False if what it shows isn't there (any more).
local function drawPage(body: Instance, p: Page): boolean
	if p.kind == "Event" and p.id then
		local event, view = Events.byId[p.id], viewOf(p.id)
		if event and view then
			CommunityView.eventPage(body, 1, depsOf(), modelOf(event, view), eventActions)
			return true
		end
	elseif p.kind == "Board" and weekly then
		boardPage(body, 1, weekly)
		return true
	elseif p.kind == "Levels" then
		levelsPage(body, 1)
		return true
	elseif p.kind == "Medal" and p.id and Achievements.byId[p.id] then
		achievementsTab(body, 1, p.id)
		return true
	end
	return false
end

-- Remembers the app's body, and draws the screen again when the phone turns to a width that lays it
-- out another way (the rest re-flows by itself).
local function watchWidth(body: Instance)
	if screen or not body:IsA("ScrollingFrame") then
		return
	end
	screen = body
	body:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if ctx.appId() == "Community" and shapeOf(ctx.width()) ~= drawnShape then
			ctx.renderApp()
		end
	end)
end

CommunityApp.screens = {
	Community = function(body: Instance)
		live = {}
		watchWidth(body)
		drawnShape = shapeOf(ctx.width())
		if page and drawPage(body, page) then
			ctx.setBack(tab)
			return
		end
		page = nil
		ctx.setBack("Home")
		local order = 1
		-- (sideways, the rail already has the app's icon and name)
		if not ctx.hasRail() then
			CommunityView.header(body, order, depsOf(), "Community")
			order += 1
		end
		CommunityView.tabs(
			body,
			order,
			depsOf(),
			{ selected = tab, dot = tab ~= "Achievements" and next(AchievementController.getUnseen()) ~= nil },
			openTab :: any
		)
		order += 1
		if tab == "Events" then
			eventsTab(body, order)
		elseif tab == "Fitness" then
			fitnessTab(body, order)
		else
			achievementsTab(body, order)
		end
	end,
}

-- The app was opened: it starts on Events.
function CommunityApp.reset()
	tab, page, nextTab = nextTab or "Events", nil, nil
	leaveMedals()
end

-- (Level 15) The app opens on its Fitness tab next time (the level-up card's line for rowing).
function CommunityApp.openOnFitness()
	nextTab = "Fitness"
end

-- The header's Back: from a page to its tab, where the list was. False: the app closes.
function CommunityApp.back(): boolean
	local from = page
	if not from then
		return false
	end
	page = nil
	local on = tab
	afterLayout(function()
		if screen and tab == on and not page then
			screen.CanvasPosition = Vector2.new(0, from.scroll)
		end
	end)
	return true
end

-- Opens the Achievements tab, at one medal's page if `id` is given (the notice's "See it").
function CommunityApp.showMedal(id: string?)
	tab = "Achievements"
	leaveMedals()
	page = if id then { kind = "Medal", id = id, scroll = 0 } else nil
end

local function isOpen(): boolean
	return ctx.appId and ctx.appId() == "Community"
end

local function redrawIfOpen()
	if isOpen() then
		ctx.renderApp()
	end
end

-- Draws again unless the medals are on screen (events, goals and the board don't show there).
local function redrawEvents()
	if tab ~= "Achievements" then
		redrawIfOpen()
	end
end

function CommunityApp.init(context: { [string]: any })
	ctx = context
	-- The server's views: statuses, statistics and reminders. A confirmed reminder replaces the
	-- switch's pending value.
	EventController.onChanged(function()
		for id, value in pendingReminder do
			local v = viewOf(id)
			if v and (v.reminder ~= false) == value then
				pendingReminder[id] = nil
			end
		end
		redrawEvents()
	end)
	-- (2026-12-17) A reminder that arrives while the phone covers the game screen's notice (which waits
	-- until the phone goes down) shows on the phone: full screen, or a small sideways one (2026-12-26).
	EventController.onReminder(function(eventId: string)
		local v = viewOf(eventId)
		if v and EventController.phoneCovers() then
			ctx.showToast(`⏰ {v.name} starts soon at {v.meeting.name}`)
		end
	end)
	-- Achievements: a new state from the server (an unlock, or the save loading), or a new medal the
	-- player hasn't looked at (a dot on the app and on the tab).
	AchievementController.onChanged(function()
		if (showDots() or tab ~= "Events") and isOpen() then
			ctx.renderWhenUp()
		end
	end)
	AchievementController.setOpener(ctx.openMedal, ctx.canOpenMedal)
	NavigationController.onDirectionsChanged(redrawEvents)
	-- (10.4) weekly goals: asked for once, then pushed after every change
	Net.event("GoalsUpdate").OnClientEvent:Connect(function(view: any)
		if type(view) == "table" then
			goals = view
			if tab == "Events" then
				redrawIfOpen()
			end
		end
	end)
	task.spawn(function()
		local ok, view = pcall(function()
			return Net.func("GetGoals"):InvokeServer()
		end)
		if ok and type(view) == "table" and not goals then
			goals = view
			if tab == "Events" then
				redrawIfOpen()
			end
		end
	end)
	Net.event("LeaderboardUpdate").OnClientEvent:Connect(function(view: any)
		if type(view) == "table" then
			weekly = view
			if tab == "Events" then
				redrawIfOpen()
			end
		end
	end)
	Net.event("JobUpdate").OnClientEvent:Connect(function(info: any)
		local busy = type(info) == "table"
		if busy ~= onJob then
			onJob = busy
			redrawEvents()
		end
	end)
	-- (Level 15) rowing: sent on joining and after every row
	if Rowing.open() then
		local function setRowing(view: any)
			if type(view) == "table" then
				rowing = view
				rowingHour = now() // 3600
				if tab == "Fitness" then
					redrawIfOpen()
				end
			end
		end
		Net.event("RowingUpdate").OnClientEvent:Connect(function(kind: any, view: any)
			if kind == "State" then
				setRowing(view)
			end
		end)
		task.spawn(function()
			local ok, view = pcall(function()
				return Net.func("GetRowing"):InvokeServer()
			end)
			if ok and not rowing then
				setRowing(view)
			end
		end)
	end
	for _, attribute in { "FitnessXP", "WalkSpeedFrom" } do
		player:GetAttributeChangedSignal(attribute):Connect(function()
			if tab == "Fitness" then
				redrawIfOpen()
			end
		end)
	end
	-- The countdowns tick in place; a status that changes (Upcoming → Gathering → In Progress), or
	-- invitations opening, draws the screen again.
	task.spawn(function()
		while true do
			task.wait(0.5)
			-- (the hour is over: all of its rows give Fitness XP again, whether one was used or both)
			local r, hour = rowing, now() // 3600
			if r and hour > rowingHour then
				rowingHour = hour
				local changed = r.againAt ~= nil or r.rewardsLeft ~= Rowing.REWARDED_AN_HOUR
				r.againAt = nil
				r.rewardsLeft = Rowing.REWARDED_AN_HOUR
				if changed and tab == "Fitness" then
					redrawIfOpen()
				end
			end
			if isOpen() and #live > 0 then
				for _, entry in live do
					local event = Events.byId[entry.eventId]
					local view = event and viewOf(entry.eventId)
					if event and view then
						local status = statusOf(event, view)
						if stateOf(event, status) ~= entry.state then
							ctx.renderApp()
							break
						end
						if entry.kind == "Clock" then
							entry.label.Text = Community.clock(status.seconds)
						else
							local start = startsAt(event, now())
							entry.label.Text = CommunityView.whenText(
								kitOf(),
								clockTime(start),
								Community.inWords(start - now())
							)
						end
					end
				end
			end
		end
	end)
end

return CommunityApp
