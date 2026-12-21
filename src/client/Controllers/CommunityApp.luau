-- The phone's Community app (Milestone 5A.4; docs/gameplay/MILESTONE_5A_PLAN.md): the hub for
-- community events, Fitness and (from Phase 5A.5) achievements. Three tabs:
--   * Events: every event in Config/Events, each with its picture, live status and countdown,
--     meeting point, level, how long it lasts, rewards, a reminder switch and Get Directions;
--   * My Fitness: Fitness level, Fitness XP and the bar to the next level, walking speed, the
--     next speed, community runs finished and the distance they covered;
--   * Achievements (Milestone 5A.5): the collection, earned medals with their dates and locked
--     ones with their progress (AchievementController's state from the server).
-- PhoneController draws it inside its app view (CommunityApp.screens). Nothing is decided here:
-- the events and statistics are the server's (EventService's views through EventController, the
-- FitnessXP and WalkSpeed attributes), and the reminder switch goes to the server, which saves it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Achievements = require(ReplicatedStorage.Shared.Config.Achievements)
local Events = require(ReplicatedStorage.Shared.Config.Events)
local Fitness = require(ReplicatedStorage.Shared.Config.Fitness)
local AchievementLogic = require(ReplicatedStorage.Shared.Util.AchievementLogic)
local Community = require(ReplicatedStorage.Shared.Util.Community)
local EventClock = require(ReplicatedStorage.Shared.Util.EventClock)
local EventRoute = require(ReplicatedStorage.Shared.Util.EventRoute)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local AchievementController = require(script.Parent.AchievementController)
local EventController = require(script.Parent.EventController)
local Medal = require(script.Parent.Medal)
local NavigationController = require(script.Parent.NavigationController)

local player = Players.LocalPlayer
local C = Theme.Colors

-- Forest green: the Community app's own accent (the rest of the phone is emerald and navy).
local FOREST = Color3.fromRGB(22, 101, 52)
local FOREST_DARK = Color3.fromRGB(20, 83, 45)
local FOREST_LIGHT = Color3.fromRGB(220, 252, 231)
local MINT = Color3.fromRGB(187, 247, 208)
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local GOLD_BG = Color3.fromRGB(254, 243, 199)
local GOLD_INK = Color3.fromRGB(146, 64, 14)
local TOUCH = 44 -- smallest touch target, in phone points

local CommunityApp = {}

type Tab = "Events" | "Fitness" | "Achievements"
local TABS: { { id: Tab, label: string } } = {
	{ id = "Events", label = "Events" },
	{ id = "Fitness", label = "My Fitness" },
	{ id = "Achievements", label = "Achievements" },
}

local ctx: { [string]: any } = {}
local tab: Tab = "Events"
-- (8.3) This week's Community Board from LeaderboardService (LeaderboardUpdate), or nil.
local weekly: { [string]: any }? = nil
-- (Milestone 10.4) This week's goals from RetentionService (GoalsUpdate), or nil.
local goals: { [string]: any }? = nil
local onJob = false
-- Reminder switches pressed but not yet confirmed by the server (event id -> the new value).
local pendingReminder: { [string]: boolean } = {}
-- The countdowns on screen, updated in place every half second (no redraw).
type Live = { eventId: string, label: string, countdown: TextLabel }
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

-- When the run after this one gathers (for "Upcoming" once a run is over).
local function nextStart(event: Events.Event, t: number): number
	local at = EventClock.at(event, t)
	if at.phase == "Upcoming" then
		return at.run.start
	end
	return at.run.start + event.schedule.period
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
	return Community.status(run, t, nextStart(event, t), if event.kind == "Gathering" then "Social" else nil)
end

local function capitalized(s: string): string
	return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end

----------------------------------------------------------------------------------------------------
-- Pieces
----------------------------------------------------------------------------------------------------

local function label(props: { [string]: any }): TextLabel
	local base: { [string]: any } = {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextColor3 = C.Navy,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v in props do
		base[k] = v
	end
	return ctx.text(base)
end

local function list(parent: Instance, padding: number)
	ctx.make("UIListLayout", {
		Padding = UDim.new(0, padding),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent,
	})
end

local function pad(parent: Instance, x: number, y: number)
	ctx.make("UIPadding", {
		PaddingLeft = UDim.new(0, x),
		PaddingRight = UDim.new(0, x),
		PaddingTop = UDim.new(0, y),
		PaddingBottom = UDim.new(0, y),
		Parent = parent,
	})
end

-- A white rounded panel that grows with what's in it.
local function panel(parent: Instance, order: number, color: Color3?): Frame
	local f = ctx.make("Frame", {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = color or C.White,
		Parent = parent,
	}, { ctx.corner(16) })
	return f
end

-- The three tabs along the top.
local function tabBar(body: Instance)
	local bar = ctx.make("Frame", {
		Name = "Tabs",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, TOUCH + 6),
		BackgroundColor3 = C.White,
		Parent = body,
	}, { ctx.corner(14) })
	pad(bar, 3, 3)
	ctx.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = bar,
	})
	for i, t in TABS do
		local selected = t.id == tab
		local b = ctx.make("TextButton", {
			Name = t.id,
			LayoutOrder = i,
			Size = UDim2.fromScale(1 / #TABS, 1),
			BackgroundColor3 = FOREST,
			BackgroundTransparency = if selected then 0 else 1,
			AutoButtonColor = not selected,
			Text = t.label,
			TextColor3 = if selected then C.White else INK_MUTED,
			Font = Theme.Fonts.Bold,
			TextSize = 13,
			Parent = bar,
		}, { ctx.corner(11) })
		b.Activated:Connect(function()
			if tab ~= t.id then
				tab = t.id
				ctx.renderApp()
				ctx.scrollTop()
			end
		end)
	end
end

-- A small rounded tag: the event's status.
local function statusPill(parent: Instance, status: string): Frame
	local bg, ink = FOREST_LIGHT, FOREST
	if status == "Gathering" then
		bg, ink = GOLD_BG, GOLD_INK
	elseif status == "In Progress" then
		bg, ink = FOREST, C.White
	end
	local pill = ctx.make("Frame", {
		Name = "Status",
		Size = UDim2.fromOffset(0, 24),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = bg,
		Parent = parent,
	}, { ctx.corner(12) })
	pad(pill, 10, 0)
	ctx.text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = if status == "Upcoming" then "Upcoming" else `● {status}`,
		TextColor3 = ink,
		TextSize = 12,
		Parent = pill,
	})
	return pill
end

-- One line of an event's details: an emoji, what it is, and the value under it.
local function detailRow(parent: Instance, order: number, icon: string, title: string, value: string)
	local row = ctx.make("Frame", {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = parent,
	})
	ctx.text({
		Size = UDim2.fromOffset(26, 32),
		Text = icon,
		TextSize = 16,
		Parent = row,
	})
	local words = ctx.make("Frame", {
		Position = UDim2.fromOffset(32, 0),
		Size = UDim2.new(1, -32, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = row,
	})
	list(words, 0)
	label({
		LayoutOrder = 1,
		Text = string.upper(title),
		TextColor3 = INK_MUTED,
		TextSize = 12,
		Parent = words,
	})
	label({ LayoutOrder = 2, Text = value, Font = Theme.Fonts.Bold, TextSize = 13, Parent = words })
end

-- A full-width button, TOUCH high. `style`: "primary" (forest green) or "quiet" (outlined).
local function wideButton(
	parent: Instance,
	order: number,
	caption: string,
	style: "primary" | "quiet",
	onPress: () -> ()
): TextButton
	local primary = style == "primary"
	local b = ctx.make("TextButton", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = if primary then FOREST else C.White,
		Text = caption,
		TextColor3 = if primary then C.White else FOREST,
		Font = Theme.Fonts.Bold,
		TextSize = 15,
		Parent = parent,
	}, { ctx.corner(12) })
	if not primary then
		ctx.make("UIStroke", {
			Color = FOREST,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = b,
		})
	end
	b.Activated:Connect(onPress)
	return b
end

-- The reminder switch: the whole row is the button (TOUCH high).
local function reminderRow(parent: Instance, order: number, event: Events.Event, on: boolean)
	local row = ctx.make("TextButton", {
		Name = "Reminder",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, TOUCH + 6),
		BackgroundColor3 = C.OffWhite,
		AutoButtonColor = true,
		Text = "",
		Parent = parent,
	}, { ctx.corner(12) })
	ctx.text({
		Position = UDim2.fromOffset(12, 7),
		Size = UDim2.new(1, -80, 0, 18),
		Text = "⏰  Reminder",
		TextColor3 = C.Navy,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	ctx.text({
		Position = UDim2.fromOffset(12, 26),
		Size = UDim2.new(1, -80, 0, 16),
		Text = `{Community.minutes(event.notifyBefore or 0)} before it starts`,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local track = ctx.make("Frame", {
		Name = "Switch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(50, 30),
		BackgroundColor3 = if on then FOREST else Color3.fromRGB(203, 213, 225),
		Parent = row,
	}, { ctx.corner(15) })
	ctx.make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = if on then UDim2.new(1, -27, 0.5, 0) else UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = C.White,
		Parent = track,
	}, { ctx.corner(12) })
	row.Activated:Connect(function()
		local turnOn = not on
		pendingReminder[event.id] = turnOn
		Net.event("EventAction"):FireServer("Remind", event.id, turnOn)
		ctx.showToast(
			if turnOn
				then `⏰  We'll remind you {Community.minutes(event.notifyBefore or 0)} before the {event.displayName}`
				else "Reminder off"
		)
		ctx.renderApp()
	end)
end

----------------------------------------------------------------------------------------------------
-- Events tab
----------------------------------------------------------------------------------------------------

local function directionsName(event: Events.Event): string
	return `{event.displayName} · {capitalized(event.meetingPoint.name)}`
end

local function eventCard(body: Instance, order: number, event: Events.Event, view: { [string]: any })
	local card = panel(body, order)
	card.Name = event.id
	pad(card, 8, 8)
	list(card, 8)

	-- The picture, with the live status on it.
	local picture = ctx.make("ImageLabel", {
		Name = "Picture",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 128),
		BackgroundColor3 = FOREST_DARK,
		Image = event.image or "",
		ScaleType = Enum.ScaleType.Crop,
		Parent = card,
	}, { ctx.corner(12) })
	if not event.image then
		ctx.text({ Size = UDim2.fromScale(1, 1), Text = event.icon, TextSize = 48, Parent = picture })
	end
	local status = statusOf(event, view)
	local pill = statusPill(picture, status.label)
	pill.Position = UDim2.fromOffset(8, 8)

	local words = ctx.make("Frame", {
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = card,
	})
	pad(words, 6, 0)
	list(words, 8)
	label({
		LayoutOrder = 1,
		Text = event.displayName,
		Font = Theme.Fonts.Heavy,
		TextSize = 18,
		Parent = words,
	})
	label({
		LayoutOrder = 2,
		Text = event.blurb,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = words,
	})

	-- The countdown, ticking in place.
	local countdown = label({
		Name = "Countdown",
		LayoutOrder = 3,
		Text = status.detail,
		TextColor3 = FOREST,
		Font = Theme.Fonts.Heavy,
		TextSize = 22,
		Parent = words,
	})
	table.insert(live, { eventId = event.id, label = status.label, countdown = countdown })

	-- This player's part in the run on now.
	local me = view.me
	local part: string? = nil
	local social = event.kind == "Gathering" -- (8.2) the Evening Social
	if type(me) == "table" then
		if me.status == "Gathered" then
			part = if social
				then "✅  You're at the gazebo: you'll be signed in when it starts."
				else "✅  You're at the meeting point: you'll be signed in when the run starts."
		elseif me.status == "Running" then
			part = if social
				then "🎶  You're at the Social: stay by the gazebo until the end."
				else `🏃  You're running: {me.done or 0} of {me.total or 0} checkpoints.`
		elseif me.status == "Finished" then
			part = if social
				then "🏅  You stayed to the end. See you at the next one!"
				else "🏅  You finished this run. See you at the next one!"
		end
	end
	if not part and onJob and status.label ~= "Upcoming" then
		part = if social
			then "Your job comes first: you can join once it's done."
			else "Your job comes first: you can join a run once it's done."
	end
	-- (8.2) who else is coming
	local together = view.together
	if type(together) == "table" and (together.count or 0) > 0 and status.label ~= "Upcoming" then
		local names = table.clone(together.others or {})
		local more = math.max(0, together.count - #names - (if type(me) == "table" then 1 else 0))
		if more > 0 then
			table.insert(names, `{more} more`)
		end
		local who = if #names > 0 then table.concat(names, ", ") else "just you so far"
		local noun = if social then "here" else (if together.count == 1 then "runner" else "runners")
		local line = if social
			then `👋  {together.count} {noun}: {who}`
			else `👟  {together.count} {noun}: {who}`
		part = if part then `{part}\n{line}` else line
	end
	if part then
		label({
			LayoutOrder = 4,
			Text = part,
			TextColor3 = FOREST_DARK,
			Font = Theme.Fonts.Bold,
			TextSize = 12,
			Parent = words,
		})
	end

	local m = event.meetingPoint
	local req = event.requires.level
	local eligible = ctx.level() >= req
	detailRow(words, 5, "📍", "Meeting point", capitalized(m.name))
	-- (12ad) the route this run takes, in turn: "The Park Loop · 177 m · 1:15 to finish"
	local route, routeNumber = routeOf(event, view)
	if route then
		local when = if status.label == "Upcoming" then "Next run" else "This run"
		local count = #(event.routes or {})
		local length = Community.distance(EventRoute.length(route :: any, m.x, m.z))
		local finish = Community.clock(route.durationSeconds)
		detailRow(
			words,
			6,
			"🗺️",
			`{when}  ·  route {routeNumber} of {count}`,
			`{route.name}  ·  {length}  ·  {finish} to finish`
		)
	end
	detailRow(
		words,
		7,
		"⭐",
		"Level",
		if eligible
			then `Level {req} and up  ·  you can join`
			else `Level {req} and up  ·  reach Level {req} to join`
	)
	local limit = if route then route.durationSeconds else event.durationSeconds
	detailRow(
		words,
		8,
		"⏱️",
		"How long",
		`Up to {Community.minutes(limit)}, after {Community.minutes(event.gatherSeconds)} to gather`
	)
	local given = if route then route.rewards else event.rewards
	local rewards = {}
	if (given.fitnessXp or 0) > 0 then
		table.insert(rewards, `+{given.fitnessXp} Fitness XP`)
	end
	if (given.playerXp or 0) > 0 then
		table.insert(rewards, `+{given.playerXp} XP`)
	end
	detailRow(
		words,
		9,
		"🏅",
		if social then "For staying to the end" else "Rewards for finishing",
		if #rewards > 0 then table.concat(rewards, "  ·  ") else "Community achievements (no XP)"
	)

	if event.notifyBefore then
		local on = pendingReminder[event.id]
		if on == nil then
			on = view.reminder ~= false
		end
		reminderRow(words, 10, event, on)
	end

	-- Directions to the meeting point (not while running: the run's own guide leads).
	local running = type(me) == "table" and me.status == "Running"
	if not running then
		local name = directionsName(event)
		if NavigationController.directionsTo() == name then
			wideButton(words, 11, "Stop directions", "quiet", function()
				NavigationController.setDirections(nil)
				ctx.showToast("Directions off")
			end)
		else
			wideButton(words, 11, "📍  Get Directions", "primary", function()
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
					if onJob
						then "Directions show once your job is done"
						else `Follow the gold trail to {m.name}`
				)
				if not onJob then
					task.delay(0.6, ctx.close)
				end
			end)
		end
	end

	-- (8.2) Invite players here: while invitations to it can be sent (its reminder time until the
	-- gathering ends); the People tab picks who.
	local soon = status.label == "Upcoming" and status.seconds <= (event.notifyBefore or 0)
	if (status.label == "Gathering" or soon) and ctx.openPeople then
		wideButton(words, 12, "👋  Invite players here", "quiet", function()
			ctx.openPeople()
		end)
	end
end

-- (8.3) This week's Community Board: your own place (even outside the top 10) and the top 10.
-- Recognition only: jobs finished this week, no rewards, no money.
local function weeklyBoard(body: Instance, order: number): number
	ctx.sectionTitle(body, order, "Community Board · this week")
	order += 1
	local w = weekly
	if not w then
		ctx.card(body, order, "Community Board", "Checking this week's board…")
		return order + 1
	end
	local p = panel(body, order, FOREST_LIGHT)
	pad(p, 14, 12)
	list(p, 6)
	local me = w.me or {}
	local jobs = tonumber(me.jobs) or 0
	local place = if me.rank
		then `#{me.rank}`
		elseif me.beyond then "Outside the top 100"
		else "Not on the board yet"
	label({
		LayoutOrder = 1,
		Text = if jobs > 0 then `You: {place}` else "You: not on the board yet",
		TextColor3 = FOREST_DARK,
		Font = Theme.Fonts.Heavy,
		TextSize = 18,
		Parent = p,
	})
	label({
		LayoutOrder = 2,
		Text = if jobs > 0
			then `{jobs} {if jobs == 1 then "job" else "jobs"} finished this week`
			else "Finish a job this week to join the board",
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		Parent = p,
	})
	-- the top 10, one line each
	local top = w.top or {}
	if #top == 0 then
		label({
			LayoutOrder = 3,
			Text = "Nobody has finished a job yet this week.",
			TextColor3 = INK_MUTED,
			TextSize = 13,
			Parent = p,
		})
	end
	for i, row in top do
		local line = ctx.make("Frame", {
			LayoutOrder = 2 + i,
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = if row.me then MINT else C.White,
			Parent = p,
		}, { ctx.corner(8) })
		pad(line, 10, 0)
		label({
			Size = UDim2.new(0, 34, 1, 0),
			AutomaticSize = Enum.AutomaticSize.None,
			Text = `{row.rank}`,
			TextColor3 = if (tonumber(row.rank) or 99) <= 3 then GOLD_INK else FOREST,
			Font = Theme.Fonts.Heavy,
			TextSize = 13,
			TextYAlignment = Enum.TextYAlignment.Center,
			Parent = line,
		})
		label({
			Position = UDim2.fromOffset(34, 0),
			Size = UDim2.new(1, -84, 1, 0),
			AutomaticSize = Enum.AutomaticSize.None,
			Text = if row.me then `{row.name} (you)` else tostring(row.name),
			TextWrapped = false,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Font = if row.me then Theme.Fonts.Bold else Theme.Fonts.Medium,
			TextSize = 13,
			TextYAlignment = Enum.TextYAlignment.Center,
			Parent = line,
		})
		label({
			Position = UDim2.new(1, -50, 0, 0),
			Size = UDim2.new(0, 50, 1, 0),
			AutomaticSize = Enum.AutomaticSize.None,
			Text = tostring(row.jobs),
			TextColor3 = FOREST,
			Font = Theme.Fonts.Heavy,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Right,
			TextYAlignment = Enum.TextYAlignment.Center,
			Parent = line,
		})
	end
	local foot = `{w.resets or ""} (Monday 00:00 UTC) · on the board in the Community Center`
	if w.preview then
		foot ..= " · Studio preview: this server only"
	end
	label({
		LayoutOrder = 20,
		Text = foot,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = p,
	})
	return order + 1
end

-- (Milestone 10.4) This week's optional goals: progress, and what finishing all three gives.
local function weeklyGoals(body: Instance, order: number): number
	ctx.sectionTitle(body, order, "Weekly goals · optional")
	order += 1
	local g = goals
	if not g or type(g.goals) ~= "table" then
		ctx.card(body, order, "Weekly goals", "Checking this week's goals…")
		return order + 1
	end
	local p = panel(body, order, if g.completed then FOREST_LIGHT else C.White)
	pad(p, 14, 12)
	list(p, 6)
	for i, row in g.goals do
		local done = row.done == true
		label({
			LayoutOrder = i,
			Text = `{if done then "✅" else "▫️"} {row.text}  ·  {math.min(
				tonumber(row.progress) or 0,
				tonumber(row.target) or 1
			)}/{row.target}`,
			TextColor3 = if done then FOREST_DARK else C.Navy,
			Font = if done then Theme.Fonts.Bold else Theme.Fonts.Medium,
			TextSize = 13,
			Parent = p,
		})
	end
	local days = math.max(1, math.ceil((tonumber(g.endsIn) or 0) / 86400))
	label({
		LayoutOrder = 10,
		Text = if g.completed
			then "All three done this week. Your gift is in your things, and the week is on your profile."
			else `Finish all three for a gift (clothing, an accessory or decor) and a week on your profile. `
				.. `New goals in {days} {if days == 1 then "day" else "days"}; nothing is lost if a week ends unfinished.`,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = p,
	})
	local weeks = tonumber(g.weeks) or 0
	if weeks > 0 then
		label({
			LayoutOrder = 11,
			Text = `🎯 {weeks} {if weeks == 1 then "week" else "weeks"} completed`,
			TextColor3 = FOREST,
			Font = Theme.Fonts.Bold,
			TextSize = 13,
			Parent = p,
		})
	end
	return order + 1
end

local function eventsTab(body: Instance)
	live = {}
	ctx.sectionTitle(body, 2, "Community events")
	local order = 3
	for _, event in Events.LIST do
		local view = viewOf(event.id)
		if view then
			eventCard(body, order, event, view)
		else
			ctx.card(body, order, event.displayName, "Checking the schedule…")
		end
		order += 1
	end
	order = weeklyGoals(body, order)
	order = weeklyBoard(body, order)
	label({
		LayoutOrder = order,
		Text = "New community events will be listed here as they open.",
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = body,
	})
end

----------------------------------------------------------------------------------------------------
-- My Fitness tab
----------------------------------------------------------------------------------------------------

local function statTile(parent: Instance, order: number, title: string, value: string, sub: string)
	local tile = ctx.make("Frame", {
		LayoutOrder = order,
		BackgroundColor3 = C.White,
		Parent = parent,
	}, { ctx.corner(14) })
	pad(tile, 12, 10)
	list(tile, 1)
	label({
		LayoutOrder = 1,
		Text = string.upper(title),
		TextColor3 = INK_MUTED,
		TextSize = 12,
		Parent = tile,
	})
	label({
		LayoutOrder = 2,
		Text = value,
		TextColor3 = FOREST,
		Font = Theme.Fonts.Heavy,
		TextSize = 22,
		TextWrapped = false,
		Parent = tile,
	})
	label({
		LayoutOrder = 3,
		Text = sub,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = tile,
	})
end

local function fitnessTab(body: Instance)
	local xp = tonumber(player:GetAttribute("FitnessXP")) or 0
	local info = Fitness.fromXp(xp)
	local f = Community.fitness(xp, info, Fitness.LEVELS, Fitness.DEFAULT_SPEED)

	-- The level, Fitness XP and the bar to the next level.
	local hero = panel(body, 2, FOREST)
	hero.Name = "FitnessLevel"
	pad(hero, 16, 14)
	list(hero, 4)
	label({ LayoutOrder = 1, Text = "FITNESS LEVEL", TextColor3 = MINT, TextSize = 12, Parent = hero })
	local top = ctx.make("Frame", {
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundTransparency = 1,
		Parent = hero,
	})
	ctx.text({
		Name = "Level",
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = `Level {f.level}`,
		Font = Theme.Fonts.Heavy,
		TextSize = 34,
		Parent = top,
	})
	local badge = ctx.text({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = if f.isMax then "  MAX  " else `of {Fitness.MAX_LEVEL}`,
		BackgroundColor3 = C.Gold,
		BackgroundTransparency = if f.isMax then 0 else 1,
		TextColor3 = if f.isMax then C.Navy else MINT,
		TextSize = if f.isMax then 13 else 14,
		Parent = top,
	})
	if f.isMax then
		ctx.corner(13).Parent = badge
	end
	label({
		Name = "TotalXp",
		LayoutOrder = 3,
		Text = `{f.totalXp} Fitness XP`,
		TextColor3 = C.White,
		Font = Theme.Fonts.Bold,
		TextSize = 15,
		Parent = hero,
	})
	local track = ctx.make("Frame", {
		Name = "Bar",
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 10),
		BackgroundColor3 = FOREST_DARK,
		Parent = hero,
	}, { ctx.corner(5) })
	ctx.make("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(f.fraction, 1),
		BackgroundColor3 = if f.isMax then C.Gold else MINT,
		Visible = f.fraction > 0,
		Parent = track,
	}, { ctx.corner(5) })
	label({
		Name = "Progress",
		LayoutOrder = 5,
		Text = f.progress,
		TextColor3 = MINT,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = hero,
	})

	-- Four numbers.
	local runs, distance = Community.runTotals(EventController.getViews())
	local grid = ctx.make("Frame", {
		Name = "Stats",
		LayoutOrder = 3,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = body,
	})
	ctx.make("UIGridLayout", {
		CellSize = UDim2.new(0.5, -5, 0, 80),
		CellPadding = UDim2.fromOffset(10, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	statTile(grid, 1, "Walking speed", f.speed, `{f.faster} over {Fitness.DEFAULT_SPEED}`)
	if f.isMax then
		statTile(grid, 2, "Next speed", "—", "Top speed reached")
	else
		local nextSpeed = Fitness.LEVELS[f.level + 1].speed
		statTile(grid, 2, "Next speed", Community.speed(nextSpeed), `at Level {f.level + 1}`)
	end
	statTile(grid, 3, "Runs finished", Community.number(runs), "community runs")
	statTile(grid, 4, "Distance", Community.distance(distance), "on community runs")

	local order = 4
	if f.isMax then
		local done = panel(body, order, GOLD_BG)
		done.Name = "MaxLevel"
		pad(done, 14, 12)
		list(done, 2)
		label({
			LayoutOrder = 1,
			Text = "🏆  Maximum Fitness level",
			TextColor3 = GOLD_INK,
			Font = Theme.Fonts.Heavy,
			TextSize = 14,
			Parent = done,
		})
		label({
			LayoutOrder = 2,
			Text = `You walk at the top speed of {Community.speed(Fitness.MAX_SPEED)}. Your Fitness XP keeps adding up.`,
			TextColor3 = GOLD_INK,
			Font = Theme.Fonts.Medium,
			TextSize = 12,
			Parent = done,
		})
		order += 1
	end
	-- A job with its own pace (a dog walk) sets the speed while it lasts (MovementService).
	if player:GetAttribute("WalkSpeedFrom") == "Job" then
		local paceNow = tonumber(player:GetAttribute("WalkSpeed")) or 0
		ctx.card(
			body,
			order,
			`On this job you walk at {Community.speed(paceNow)}`,
			"That's the job's own pace. Your Fitness speed comes back when it's done."
		)
		order += 1
	end

	-- Every level's speed, this level marked.
	ctx.sectionTitle(body, order, "Speed by Fitness level")
	order += 1
	local ladder = panel(body, order)
	ladder.Name = "Levels"
	pad(ladder, 6, 6)
	list(ladder, 0)
	for i, step in Fitness.LEVELS do
		local here = i == f.level
		local reached = i <= f.level
		local row = ctx.make("Frame", {
			LayoutOrder = i,
			Size = UDim2.new(1, 0, 0, 28),
			BackgroundColor3 = FOREST_LIGHT,
			BackgroundTransparency = if here then 0 else 1,
			Parent = ladder,
		}, { ctx.corner(8) })
		local ink = if reached then FOREST_DARK else INK_MUTED
		ctx.text({
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.fromScale(0.4, 1),
			Text = `{if reached then "✓" else "  "}  Level {i}`,
			TextColor3 = ink,
			Font = if here then Theme.Fonts.Heavy else Theme.Fonts.Bold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
		ctx.text({
			Position = UDim2.fromScale(0.4, 0),
			Size = UDim2.fromScale(0.33, 1),
			Text = `{Community.number(step.xp)} XP`,
			TextColor3 = INK_MUTED,
			Font = Theme.Fonts.Medium,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = row,
		})
		ctx.text({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 0),
			Size = UDim2.fromScale(0.25, 1),
			Text = `speed {Community.speed(step.speed)}`,
			TextColor3 = ink,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = row,
		})
	end
	order += 1

	-- How to earn it: the events that give Fitness XP ((12ad) a club's routes give more the longer
	-- they are).
	local ways = {}
	for _, event in Events.LIST do
		local amounts = {}
		for _, r in event.routes or {} do
			table.insert(amounts, r.rewards.fitnessXp or 0)
		end
		if #amounts == 0 then
			table.insert(amounts, event.rewards.fitnessXp or 0)
		end
		local low, high = math.min(table.unpack(amounts)), math.max(table.unpack(amounts))
		if high > 0 then
			local amount = if low == high then `+{high}` else `+{low} to +{high}`
			local note = if low == high then "" else " (longer routes give more)"
			table.insert(ways, `Finish a {event.displayName} run: {amount} Fitness XP{note}.`)
		end
	end
	ctx.card(
		body,
		order,
		"Earning Fitness XP",
		`{table.concat(ways, "\n")}\nFitness never goes down, and a higher level means a faster walk everywhere except on jobs with their own pace.`
	)
end

----------------------------------------------------------------------------------------------------
-- Achievements tab (Milestone 5A.5)
----------------------------------------------------------------------------------------------------

-- "Dec 12, 2026" in the player's own time zone.
local function dateOf(at: number): string
	if at <= 0 then
		return ""
	end
	local ok, text = pcall(function()
		return DateTime.fromUnixTimestamp(at):FormatLocalTime("ll", "en-us")
	end)
	return if ok then text else ""
end

local function rarityInk(a: Achievements.Achievement): Color3
	local ink = Achievements.RARITIES[a.rarity].ink
	return Color3.fromRGB(ink[1], ink[2], ink[3])
end

-- A thin progress bar.
local function bar(
	parent: Instance,
	order: number,
	fraction: number,
	track: Color3,
	fill: Color3,
	height: number
)
	local t = ctx.make("Frame", {
		Name = "Bar",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = track,
		Parent = parent,
	}, { ctx.corner(height // 2) })
	ctx.make("Frame", {
		Name = "Fill",
		Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1),
		BackgroundColor3 = fill,
		Visible = fraction > 0,
		Parent = t,
	}, { ctx.corner(height // 2) })
end

-- One achievement: its medal, name, rarity and requirement, what it asks, and either when it was
-- earned or the progress toward it.
local function achievementRow(
	parent: Instance,
	order: number,
	a: Achievements.Achievement,
	owned: { at: number, backfilled: boolean }?,
	stats: { [string]: number }
)
	local earned = owned ~= nil
	local row = ctx.make("Frame", {
		Name = a.id,
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = parent,
	})
	pad(row, 12, 10)
	local medal = Medal.new(row, a, 46, not earned)
	medal.Position = UDim2.fromOffset(0, 0)
	local words = ctx.make("Frame", {
		Name = "Words",
		Position = UDim2.fromOffset(58, 0),
		Size = UDim2.new(1, -58, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = row,
	})
	list(words, 3)
	local req = a.requirement
	label({
		Name = "Rarity",
		LayoutOrder = 1,
		Text = string.upper(
			`{Achievements.RARITIES[a.rarity].name}  ·  {req.count} {if req.count == 1
				then req.unit
				else req.units}`
		),
		TextColor3 = if earned then rarityInk(a) else INK_MUTED,
		Font = Theme.Fonts.Bold,
		TextSize = 12,
		Parent = words,
	})
	label({
		Name = "Name",
		LayoutOrder = 2,
		Text = a.name,
		TextColor3 = if earned then C.Navy else INK_MUTED,
		Font = Theme.Fonts.Heavy,
		TextSize = 15,
		Parent = words,
	})
	label({
		Name = "Description",
		LayoutOrder = 3,
		Text = a.description,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = words,
	})
	if owned then
		local when = dateOf(owned.at)
		label({
			Name = "Earned",
			LayoutOrder = 4,
			Text = `✓  Earned {when}{if owned.backfilled then "  ·  past progress" else ""}`,
			TextColor3 = FOREST,
			Font = Theme.Fonts.Bold,
			TextSize = 12,
			Parent = words,
		})
	else
		local p = AchievementLogic.progress(a, stats)
		bar(words, 4, p.fraction, Color3.fromRGB(226, 232, 240), FOREST, 8)
		label({
			Name = "Progress",
			LayoutOrder = 5,
			Text = `{p.text}  ·  {p.left} to go`,
			TextColor3 = INK_MUTED,
			Font = Theme.Fonts.Bold,
			TextSize = 12,
			Parent = words,
		})
	end
end

local function achievementsTab(body: Instance)
	local st = AchievementController.getState()
	if not st.loaded then
		ctx.card(body, 2, "Loading your achievements…", "They'll show here in a moment.")
		return
	end
	local owned = st.owned
	local unlocked, total, percent = AchievementLogic.summary(Achievements.LIST, owned)

	-- The collection: how many, the medals in a row, the completion bar and the next goal.
	local hero = panel(body, 2, FOREST)
	hero.Name = "Collection"
	pad(hero, 16, 14)
	list(hero, 6)
	label({ LayoutOrder = 1, Text = "YOUR COLLECTION", TextColor3 = MINT, TextSize = 12, Parent = hero })
	label({
		Name = "Count",
		LayoutOrder = 2,
		Text = `{unlocked} of {total} unlocked`,
		TextColor3 = C.White,
		Font = Theme.Fonts.Heavy,
		TextSize = 24,
		Parent = hero,
	})
	local strip = ctx.make("Frame", {
		Name = "Medals",
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 33),
		BackgroundTransparency = 1,
		Parent = hero,
	})
	ctx.make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = strip,
	})
	for i, a in Achievements.LIST do
		local m = Medal.new(strip, a, 26, owned[a.id] == nil)
		m.LayoutOrder = i
	end
	bar(hero, 4, if total > 0 then unlocked / total else 0, FOREST_DARK, MINT, 10)
	local nextGoal = ""
	for _, a in Achievements.LIST do
		if owned[a.id] == nil then
			local p = AchievementLogic.progress(a, st.stats)
			local units = if p.left == 1 then a.requirement.unit else a.requirement.units
			nextGoal = `Next: {a.name}  ·  {p.left} more {units}`
			break
		end
	end
	label({
		Name = "Percent",
		LayoutOrder = 5,
		Text = `{percent}% complete`,
		TextColor3 = MINT,
		Font = Theme.Fonts.Bold,
		TextSize = 12,
		Parent = hero,
	})
	if nextGoal ~= "" then
		label({
			Name = "Next",
			LayoutOrder = 6,
			Text = nextGoal,
			TextColor3 = MINT,
			Font = Theme.Fonts.Medium,
			TextSize = 12,
			Parent = hero,
		})
	end

	-- Every achievement, by category and group, earned or not (locked ones are goals).
	local order = 3
	for _, category in Achievements.CATEGORIES do
		local groups: { string } = {}
		local byGroup: { [string]: { Achievements.Achievement } } = {}
		for _, a in Achievements.LIST do
			if a.category == category.id then
				if not byGroup[a.group] then
					byGroup[a.group] = {}
					table.insert(groups, a.group)
				end
				table.insert(byGroup[a.group], a)
			end
		end
		for _, group in groups do
			local entries = byGroup[group]
			local got = 0
			for _, a in entries do
				if owned[a.id] then
					got += 1
				end
			end
			ctx.sectionTitle(body, order, `{entries[1].icon}  {category.name} · {group}  ({got}/{#entries})`)
			order += 1
			local box = panel(body, order)
			box.Name = `{category.id}{(string.gsub(group, "%s", ""))}`
			ctx.make("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = box,
			})
			for i, a in entries do
				if i > 1 then
					ctx.make("Frame", {
						Name = "Divider",
						LayoutOrder = i * 2 - 1,
						Size = UDim2.new(1, -24, 0, 1),
						BorderSizePixel = 0,
						BackgroundColor3 = Color3.fromRGB(230, 235, 241),
						Parent = box,
					})
				end
				achievementRow(box, i * 2, a, owned[a.id], st.stats)
			end
			order += 1
		end
	end
	label({
		LayoutOrder = order,
		Text = "Achievements are recognition for what you've done. Once earned, they're yours for good.",
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = body,
	})
end

----------------------------------------------------------------------------------------------------
-- The app
----------------------------------------------------------------------------------------------------

CommunityApp.screens = {
	Community = function(body: Instance)
		live = {}
		tabBar(body)
		if tab == "Events" then
			eventsTab(body)
		elseif tab == "Fitness" then
			fitnessTab(body)
		else
			achievementsTab(body)
		end
	end,
}

-- The app was opened: it starts on Events.
function CommunityApp.reset()
	tab = "Events"
end

local function isOpen(): boolean
	return ctx.appId and ctx.appId() == "Community"
end

local function redrawIfOpen()
	if isOpen() then
		ctx.renderApp()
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
		redrawIfOpen()
	end)
	-- (2026-12-17) A reminder that arrives while the full-screen phone is up shows on the phone, since
	-- the phone covers the game screen's banner (which waits until the phone goes down).
	EventController.onReminder(function(eventId: string)
		local backdrop = player:FindFirstChild("PlayerGui")
		backdrop = backdrop and backdrop:FindFirstChild("PhoneBackdrop")
		local v = viewOf(eventId)
		if v and backdrop and backdrop:IsA("ScreenGui") and backdrop.Enabled then
			ctx.showToast(`⏰ {v.name} starts soon at {v.meeting.name}`)
		end
	end)
	-- Achievements: a new state from the server (an unlock, or the save loading).
	AchievementController.onChanged(function()
		if tab == "Achievements" then
			redrawIfOpen()
		end
	end)
	NavigationController.onDirectionsChanged(function()
		if tab == "Events" then
			redrawIfOpen()
		end
	end)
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
			redrawIfOpen()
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
			redrawIfOpen()
		end
	end)
	for _, attribute in { "FitnessXP", "WalkSpeedFrom" } do
		player:GetAttributeChangedSignal(attribute):Connect(function()
			if tab == "Fitness" then
				redrawIfOpen()
			end
		end)
	end
	-- The countdowns tick in place; a status that changes (Upcoming → Gathering → In Progress)
	-- redraws the tab.
	task.spawn(function()
		while true do
			task.wait(0.5)
			if isOpen() and tab == "Events" and #live > 0 then
				for _, entry in live do
					local event = Events.byId[entry.eventId]
					local view = event and viewOf(entry.eventId)
					if event and view then
						local status = statusOf(event, view)
						if status.label ~= entry.label then
							ctx.renderApp()
							break
						end
						entry.countdown.Text = status.detail
					end
				end
			end
		end
	end)
end

return CommunityApp
