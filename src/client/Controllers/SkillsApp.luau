--!strict
-- The phone's Skills app (Milestone 7.5; docs/gameplay/MILESTONE_7_PLAN.md). Opens with the first
-- career milestone (Config/Apps, Config/Milestones). Three tabs:
--   * Overview: the player's level and recognition, their total professional experience, their
--     strongest skills and their work history (all from the save, via the server).
--   * My Skills: every skill in Config/Skills, even at 0 XP, with its level (Milestone 9.1,
--     Util/SkillLevels) and a bar to the next level. Tap one for its description, the jobs that give
--     it, and its work record (jobs finished, average quality, perfect jobs).
--   * Career: (Milestone 9) the next steps from the player's own record (Util/Qualifications
--     .nextSteps: suggestions only), the course in progress (with Drop), the courses and
--     certificates held, and what's planned later.
--
-- Read only: ProfessionalService sends the history (GetSkills, and SkillsUpdate after every finished
-- job or career change). Nothing here changes skill XP, which only finished jobs give; the one
-- button that changes anything is "Drop this course" (CareerAction, checked on the server).
--
-- (Levels 11–30, L5; docs/gameplay/PHONE_LEVEL_11_30_DATA.md) No level number or district name is
-- typed in here: the milestones, districts, skill levels and course numbers come from config
-- (Util/SkillsView). The credentials of taught courses (Level 14, Config/Training) show on the Career
-- tab: held with the day, and a tap opens the certificate (CertificateController); or where they're taught once
-- the player's level opens them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Milestones = require(ReplicatedStorage.Shared.Config.Milestones)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Net = require(ReplicatedStorage.Shared.Net)
local Qualifications = require(ReplicatedStorage.Shared.Config.Qualifications)
local SkillLevels = require(ReplicatedStorage.Shared.Util.SkillLevels)
local SkillsView = require(ReplicatedStorage.Shared.Util.SkillsView)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Training = require(ReplicatedStorage.Shared.Config.Training)
local TrainingController = require(script.Parent.TrainingController)

local C = Theme.Colors
local F = Theme.Fonts

local ORANGE = Color3.fromRGB(234, 88, 12) -- the app's color (Config/Apps)
local ORANGE_DARK = Color3.fromRGB(154, 52, 18)
local ORANGE_LIGHT = Color3.fromRGB(255, 237, 213)
local INK = C.Navy
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local TRACK = Color3.fromRGB(226, 232, 240)
local GREEN =
	Color3.fromRGB(Milestones.COLORS.green[1], Milestones.COLORS.green[2], Milestones.COLORS.green[3])
local GOLD = Color3.fromRGB(Milestones.COLORS.gold[1], Milestones.COLORS.gold[2], Milestones.COLORS.gold[3])
local CREAM =
	Color3.fromRGB(Milestones.COLORS.cream[1], Milestones.COLORS.cream[2], Milestones.COLORS.cream[3])
local TOUCH = 44 -- smallest touch target, in phone points

local TABS = {
	{ id = "Overview", name = "Overview" },
	{ id = "MySkills", name = "My Skills" },
	{ id = "Career", name = "Career" },
}

local SkillsApp = {}

local function certificates(): any
	-- required late: CertificateController requires PhoneController, which requires this
	return require(script.Parent.CertificateController) :: any
end

local ctx: { [string]: any } = {}
local view: any = nil -- WorkHistory.view from the server
local tab = "Overview"
local nextTab: string? = nil -- the tab the app opens on next, instead of the Overview
local expanded: { [string]: boolean } = {}

local function make(...)
	return ctx.make(...)
end

local function text(props)
	return ctx.text(props)
end

local function corner(r: number)
	return ctx.corner(r)
end

-- 12345 -> "12,345"
local function commas(n: number): string
	local s = tostring(math.floor(n))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:gsub("^,", ""))
end

local function card(parent: Instance, order: number, name: string, bg: Color3?): Frame
	return make("Frame", {
		Name = name,
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = bg or C.White,
		Parent = parent,
	}, {
		corner(14),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 12),
		}),
		make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
end

local function line(parent: Instance, order: number, props: { [string]: any }): TextLabel
	local base: { [string]: any } = {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextColor3 = INK,
		Font = F.Medium,
		TextSize = 13,
		Parent = parent,
	}
	for k, v in props do
		base[k] = v
	end
	return text(base)
end

local function heading(parent: Instance, order: number, s: string)
	line(parent, order, { Text = s, Font = F.Heavy, TextSize = 12, TextColor3 = INK_MUTED })
end

-- A label on the left and its value on the right (a work-history line), with an optional note.
local function stat(parent: Instance, order: number, label: string, value: string, note: string?)
	local holder = make("Frame", {
		Name = label,
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = parent,
	}, { make("UIListLayout", { Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder }) })
	-- (7B) the label and value wrap onto more lines rather than being cut off
	local top = make("Frame", {
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 22),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = holder,
	})
	text({
		Size = UDim2.new(0.55, 0, 0, 22),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = label,
		TextColor3 = INK_MUTED,
		Font = F.Medium,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = top,
	})
	text({
		Name = "Value",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0.45, 0, 0, 22),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = value,
		TextColor3 = INK,
		Font = F.Bold,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = top,
	})
	if note then
		line(holder, 2, { Text = note, TextColor3 = INK_MUTED, TextSize = 12 })
	end
end

-- (9.1) A bar: the way through a skill's current level to the next.
local function bar(parent: Instance, order: number, fraction: number)
	local track = make("Frame", {
		Name = "Bar",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = TRACK,
		Parent = parent,
	}, { corner(3) })
	if fraction > 0 then
		make("Frame", {
			Size = UDim2.fromScale(math.clamp(fraction, 0.03, 1), 1),
			BackgroundColor3 = ORANGE,
			Parent = track,
		}, { corner(3) })
	end
end

local function tabBar(body: Instance)
	local holder = make("Frame", {
		Name = "Tabs",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = ORANGE_LIGHT,
		Parent = body,
	}, {
		corner(22),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 3),
			PaddingRight = UDim.new(0, 3),
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
		}),
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 0),
		}),
	})
	for i, t in TABS do
		local selected = t.id == tab
		local b = make("TextButton", {
			Name = t.id,
			LayoutOrder = i,
			Size = UDim2.fromScale(1 / #TABS, 1),
			BackgroundColor3 = ORANGE,
			BackgroundTransparency = if selected then 0 else 1,
			Text = t.name,
			TextColor3 = if selected then C.White else ORANGE_DARK,
			Font = F.Bold,
			TextSize = 13,
			AutoButtonColor = not selected,
			Parent = holder,
		}, { corner(19) })
		b.Activated:Connect(function()
			if tab ~= t.id then
				tab = t.id
				ctx.renderApp()
				ctx.scrollTop()
			end
		end)
	end
end

local function loading(body: Instance)
	local c = card(body, 2, "Loading")
	line(c, 1, { Text = "Loading your work history…", TextColor3 = INK_MUTED })
end

-- The skills with experience, most first.
local function strongest(): { any }
	local list = {}
	for _, s in view.skills do
		if s.xp > 0 then
			table.insert(list, s)
		end
	end
	table.sort(list, function(a, b)
		return a.xp > b.xp
	end)
	return list
end

-- (L5) The recognition at this level, from Config/Milestones and Config/Districts.
local function recognition(level: number): SkillsView.Recognition
	return SkillsView.recognition(level, Milestones.LIST, Districts)
end

local function overview(body: Instance)
	local s = view.summary
	local level = view.level or 1

	-- recognition
	local r = recognition(level)
	local reached = r.reached ~= nil
	local badge = card(body, 2, "Recognition", if reached then GREEN else C.White)
	line(badge, 1, {
		Text = r.title,
		Font = F.Heavy,
		TextSize = 13,
		TextColor3 = if reached then GOLD else INK,
	})
	line(badge, 2, {
		Text = r.line,
		TextColor3 = if reached then CREAM else INK_MUTED,
		TextSize = 13,
	})

	-- total experience
	local total = card(body, 3, "Experience")
	heading(total, 1, "PROFESSIONAL EXPERIENCE")
	line(total, 2, { Text = `{commas(s.skillXp)} XP`, Font = F.Heavy, TextSize = 26 })
	line(total, 3, {
		Text = "Earned by finishing jobs, separate from your level. It keeps growing with every job.",
		TextColor3 = INK_MUTED,
		TextSize = 12,
	})

	-- strongest skills
	local top = strongest()
	local best = card(body, 4, "Strongest")
	heading(best, 1, "STRONGEST SKILLS")
	if #top == 0 then
		line(best, 2, { Text = "None yet. Finish a job to start.", TextColor3 = INK_MUTED })
	end
	for i = 1, math.min(3, #top) do
		local sk = top[i]
		stat(best, i + 1, `{sk.icon}  {sk.name}`, `Level {sk.level or 1}  ·  {commas(sk.xp)} XP`)
	end

	-- the work history
	local history = card(body, 5, "WorkHistory")
	heading(history, 1, "WORK HISTORY")
	stat(history, 2, "Jobs finished", commas(s.jobs))
	stat(
		history,
		3,
		"Career earnings",
		Format.cash(s.earnings),
		`Pay and tips from every job. Your Wallet balance now is {Format.cash(s.bank)}.`
	)
	stat(history, 4, "Tips earned", Format.cash(s.tips))
	stat(
		history,
		5,
		"Average quality",
		if s.quality then `{s.quality}%` else "Not recorded yet",
		if s.quality and s.rated < s.jobs
			then `From your {s.rated} rated jobs (quality was first recorded on Dec 10, 2026)`
			else nil
	)
	stat(history, 6, "Perfect jobs", commas(s.perfect))
	stat(history, 7, "Customers served", commas(s.customers))
	stat(history, 8, "Reputation", `★ {commas(s.stars)}`)
	stat(
		history,
		9,
		"Most finished job",
		if s.topJob then s.topJob.name else "None yet",
		if s.topJob then (if s.topJob.count == 1 then "Once" else `{commas(s.topJob.count)} times`) else nil
	)
	-- (Milestone 7A) delivery route packages handed over, once there are any
	if (tonumber(s.packages) or 0) > 0 then
		stat(history, 10, "Packages delivered", commas(s.packages), "On delivery routes")
	end
end

local function skillCard(body: Instance, order: number, sk: any)
	local open = expanded[sk.id] == true
	local holder = make("Frame", {
		Name = sk.id,
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		Parent = body,
	}, {
		corner(14),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 10),
		}),
		make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	-- the header is the button: tap to open or close
	local head = make("TextButton", {
		Name = "Head",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundTransparency = 1,
		Text = "",
		Parent = holder,
	})
	text({
		Size = UDim2.fromOffset(30, TOUCH),
		Text = sk.icon,
		TextSize = 20,
		Parent = head,
	})
	text({
		Position = UDim2.fromOffset(34, 0),
		Size = UDim2.new(1, -150, 1, 0),
		Text = sk.name,
		TextColor3 = INK,
		Font = F.Bold,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true, -- (two lines for the long names)
		Parent = head,
	})
	-- (9.1) the level, as a pill
	local pill = text({
		Name = "Level",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -22, 0.5, 0),
		Size = UDim2.fromOffset(92, 26),
		BackgroundTransparency = 0,
		BackgroundColor3 = if (sk.level or 1) > 1 then ORANGE_LIGHT else TRACK,
		Text = `Level {sk.level or 1}`,
		TextColor3 = if (sk.level or 1) > 1 then ORANGE_DARK else INK_MUTED,
		Font = F.Heavy,
		TextSize = 13,
		Parent = head,
	})
	corner(13).Parent = pill
	text({
		-- (a turned ›: the game's font has no ▾ or ▴)
		Name = "Arrow",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(18, 18),
		Rotation = if open then -90 else 90,
		Text = "›",
		TextColor3 = INK_MUTED,
		Font = F.Heavy,
		TextSize = 20,
		Parent = head,
	})
	head.Activated:Connect(function()
		expanded[sk.id] = not open
		ctx.renderApp()
	end)
	bar(holder, 2, tonumber(sk.levelFraction) or 0)
	line(holder, 3, {
		Text = if sk.toNext
			then `{commas(sk.xp)} XP  ·  {commas(sk.toNext)} XP to level {(sk.level or 1) + 1}`
			else `{commas(sk.xp)} XP  ·  the top level for now`,
		TextColor3 = INK_MUTED,
		TextSize = 12,
	})
	if not open then
		return
	end
	line(holder, 4, { Text = sk.description, TextColor3 = INK, TextSize = 13 })
	if #sk.jobTypes > 0 then
		line(holder, 5, {
			Text = `Jobs: {table.concat(sk.jobTypes, ", ")}`,
			TextColor3 = INK_MUTED,
			TextSize = 12,
		})
	end
	stat(holder, 6, "Jobs finished", commas(sk.jobs))
	stat(
		holder,
		7,
		"Average quality",
		if sk.average then `{sk.average}%` else "Not recorded yet",
		if sk.average and sk.rated < sk.jobs then `From {sk.rated} rated jobs` else nil
	)
	stat(holder, 8, "Perfect jobs", commas(sk.perfect))
	-- (9.2, 9.3) the course and certificate for this skill
	local held = view.career or {}
	local status = nil
	for _, id in held.certified or {} do
		local cert = Qualifications.certificationById[id]
		if cert and cert.skill == sk.id then
			status = `📜  {cert.name}`
		end
	end
	if not status then
		for _, id in held.trained or {} do
			local course = Qualifications.courseById[id]
			if course and course.skill == sk.id then
				status = `✓  Trained: {course.name}`
			end
		end
	end
	if not status and type(held.training) == "table" and held.training.skill == sk.id then
		status = `Course in progress: {held.training.jobs} of {held.training.of}`
	end
	if status then
		line(holder, 9, { Text = status, Font = F.Bold, TextSize = 13, TextColor3 = ORANGE_DARK })
	end
end

-- (Milestone 10.3) Today's featured skill: extra skill XP in it today. Optional; nothing to claim.
local function featuredCard(body: Instance, order: number)
	local f = view.featured
	if type(f) ~= "table" then
		return
	end
	local box = card(body, order, "Featured", CREAM)
	heading(box, 1, "TODAY'S FEATURED SKILL")
	line(box, 2, { Text = `{f.icon} {f.name}`, Font = F.Heavy, TextSize = 16 })
	local hours = math.max(1, math.ceil((tonumber(f.endsIn) or 0) / 3600))
	line(box, 3, {
		Text = `+{f.bonus}% {f.name} skill XP from jobs that build it, today only. Every skill has its `
			.. `day once a week, so there's nothing to miss.`,
		TextColor3 = INK_MUTED,
		TextSize = 12,
	})
	line(box, 4, {
		Text = `Next featured skill in about {hours} {if hours == 1 then "hour" else "hours"}`,
		TextColor3 = INK_MUTED,
		TextSize = 12,
	})
end

local function mySkills(body: Instance)
	featuredCard(body, 2)
	local note = card(body, 3, "About", ORANGE_LIGHT)
	line(note, 1, {
		Text = SkillsView.levelsNote(#SkillLevels.thresholds()),
		TextColor3 = ORANGE_DARK,
		TextSize = 12,
	})
	for i, sk in view.skills do
		skillCard(body, 3 + i, sk)
	end
end

-- (Level 14) What a taught course gives, tied to no skill: Certified Forklift Operator, with the day it was
-- earned, or where it's taught once the player's level opens it. No card with neither.
local function credentialsCard(body: Instance, order: number)
	local rows = SkillsView.credentials(TrainingController.views(), function(at: number): string
		return Format.date(at, true)
	end)
	if #rows == 0 then
		return
	end
	local box = card(body, order, "Credentials")
	heading(box, 1, "CREDENTIALS")
	for i, row in rows do
		local course = Training.byId[row.id]
		local certificate = row.held and course ~= nil and course.certificate ~= nil
		local holder = make(if certificate then "TextButton" else "Frame", {
			Name = row.id,
			LayoutOrder = 1 + i,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = if row.held then ORANGE_LIGHT else C.OffWhite,
			Parent = box,
		}, {
			corner(10),
			make("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 8),
			}),
			make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
		})
		line(holder, 1, { Text = `📜  {row.name}`, Font = F.Bold, TextSize = 14 })
		line(holder, 2, {
			Name = "Detail",
			Text = row.detail,
			TextColor3 = if row.held then ORANGE_DARK else INK_MUTED,
			TextSize = 12,
		})
		if certificate then
			holder.Text = ""
			line(holder, 3, {
				Name = "See",
				Text = "See your certificate  ›",
				Font = F.Bold,
				TextColor3 = ORANGE_DARK,
				TextSize = 14,
			})
			holder.Activated:Connect(function()
				certificates().Open(row.id)
			end)
		end
	end
end

local function career(body: Instance)
	local level = view.level or 1
	local r = recognition(level)
	local reached = r.reached ~= nil
	local now = card(body, 2, "SoFar", if reached then GREEN else C.White)
	line(now, 1, {
		Text = "YOUR CAREER SO FAR",
		Font = F.Heavy,
		TextSize = 12,
		TextColor3 = if reached then GOLD else INK_MUTED,
	})
	line(now, 2, {
		Text = r.career,
		Font = F.Heavy,
		TextSize = 18,
		TextColor3 = if reached then CREAM else INK,
	})
	line(now, 3, {
		Text = "You don't have to choose a profession. Every job you finish keeps building the skills it uses.",
		TextColor3 = if reached then CREAM else INK_MUTED,
		TextSize = 12,
	})

	credentialsCard(body, 3)

	-- (9.2) training: the course in progress and the courses finished
	local held = view.career or {}
	local names: { [string]: string } = {}
	for _, sk in view.skills do
		names[sk.id] = `{sk.icon} {sk.name}`
	end
	-- (9.4) next steps from the player's own record: suggestions, never restrictions
	local guide = card(body, 4, "NextSteps")
	heading(guide, 1, "YOUR NEXT STEPS")
	local interests = {}
	for _, id in held.interests or {} do
		table.insert(interests, names[id] or id)
	end
	line(guide, 2, {
		Text = if #interests > 0
			then `Your work so far leans to {table.concat(interests, " and ")}.`
			else "Finish a few jobs and suggestions will appear here.",
		Font = F.Bold,
		TextSize = 13,
	})
	for i, step in held.steps or {} do
		local row = make("Frame", {
			Name = `Step{i}`,
			LayoutOrder = 2 + i,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = if step.kind == "Certify" or step.kind == "Train"
				then ORANGE_LIGHT
				else C.OffWhite,
			Parent = guide,
		}, {
			corner(10),
			make("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 6),
				PaddingBottom = UDim.new(0, 8),
			}),
			make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
		})
		line(row, 1, { Text = tostring(step.label), Font = F.Bold, TextSize = 13 })
		line(row, 2, { Text = tostring(step.text), TextColor3 = INK_MUTED, TextSize = 12 })
	end
	line(guide, 20, {
		Text = "Suggestions only. Every job stays open, you can follow as many professions as you like, and "
			.. "every level, course and certificate you earn stays yours if you change direction.",
		TextColor3 = INK_MUTED,
		TextSize = 12,
	})

	local train = card(body, 5, "Training")
	heading(train, 1, "TRAINING")
	if type(held.training) == "table" then
		local t = held.training
		line(train, 2, { Text = tostring(t.name), Font = F.Heavy, TextSize = 16 })
		line(train, 3, {
			Text = `{t.jobs} of {t.of} assignments done. Your next {names[t.skill] or t.skill} jobs at `
				.. `{t.minPercent}% or better count. Every other job is open as usual.`,
			TextColor3 = INK_MUTED,
			TextSize = 12,
		})
		bar(train, 4, if (t.of or 0) > 0 then t.jobs / t.of else 0)
		local drop = make("TextButton", {
			Name = "Drop",
			LayoutOrder = 5,
			Size = UDim2.new(1, 0, 0, TOUCH),
			BackgroundColor3 = C.White,
			Text = "Drop this course",
			TextColor3 = ORANGE_DARK,
			Font = F.Bold,
			TextSize = 14,
			Parent = train,
		}, {
			corner(12),
			make(
				"UIStroke",
				{ Color = ORANGE, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }
			),
		})
		drop.Activated:Connect(function()
			Net.event("CareerAction"):FireServer("Drop")
		end)
	else
		local note = SkillsView.courseNote(Qualifications.COURSES, Qualifications.TIERS[1].id)
		if note then
			line(train, 2, {
				Text = note,
				TextColor3 = INK_MUTED,
				TextSize = 12,
			})
		end
	end
	local trained = {}
	for _, id in held.trained or {} do
		local course = Qualifications.courseById[id]
		table.insert(trained, if course then names[course.skill] or course.name else id)
	end
	if #trained > 0 then
		line(train, 6, { Text = `Trained: {table.concat(trained, ", ")}`, Font = F.Bold, TextSize = 13 })
	end

	-- (9.3) certificates
	local certs = card(body, 6, "Certificates")
	heading(certs, 1, "CERTIFICATES")
	local shown = 0
	for _, id in held.certified or {} do
		local cert = Qualifications.certificationById[id]
		if cert then
			shown += 1
			line(
				certs,
				1 + shown,
				{ Text = `📜  {cert.name}`, Font = F.Bold, TextSize = 14, TextColor3 = INK }
			)
		end
	end
	local certText = if shown > 0
		then "Permanent: no fee, no expiry. Shown on your profile and the Certification Office wall."
		else SkillsView.certNote(Qualifications.CERTIFICATIONS, Qualifications.TIERS[1].id)
	if certText then
		line(certs, 20, {
			Text = certText,
			TextColor3 = INK_MUTED,
			TextSize = 12,
		})
	end

	local later = card(body, 7, "Later")
	heading(later, 1, "LATER IN YOUR CAREER")
	line(later, 2, {
		Text = "Advanced training, specialized certifications, business registration and commercial work are "
			.. "planned for a future update. Every level, course and certificate you earn here carries over.",
		TextSize = 13,
	})
	local coming = {
		{ "💼", "Advanced careers" },
	}
	for i, c in coming do
		local row = make("Frame", {
			Name = c[2],
			LayoutOrder = 2 + i,
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			Parent = later,
		})
		text({
			Size = UDim2.new(1, -96, 1, 0),
			Text = `{c[1]}  {c[2]}`,
			TextColor3 = INK,
			Font = F.Bold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
		local pill = text({
			Name = "ComingLater",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(92, 22),
			BackgroundTransparency = 0,
			BackgroundColor3 = TRACK,
			Text = "Coming later",
			TextColor3 = INK_MUTED,
			Font = F.Bold,
			TextSize = 12,
			Parent = row,
		})
		corner(11).Parent = pill
	end
end

local function render(body: Instance)
	tabBar(body)
	if not view then
		loading(body)
		return
	end
	if tab == "MySkills" then
		mySkills(body)
	elseif tab == "Career" then
		career(body)
	else
		overview(body)
	end
end

local function setView(raw: unknown): boolean
	if
		type(raw) ~= "table"
		or type((raw :: any).summary) ~= "table"
		or type((raw :: any).skills) ~= "table"
	then
		return false
	end
	view = raw
	return true
end

local function fetch()
	task.spawn(function()
		local ok, raw = pcall(function()
			return Net.func("GetSkills"):InvokeServer()
		end)
		if ok and setView(raw) and ctx.appId() == "Skills" then
			ctx.renderApp()
		end
	end)
end

SkillsApp.screens = {
	Skills = render,
}

-- (Level 14) The app opens on its Career tab next time (the level-up card's line for a course).
function SkillsApp.openOnCareer()
	nextTab = "Career"
end

-- Opening the app starts on the Overview, with the latest history.
function SkillsApp.reset(appId: string?)
	if appId == "Skills" then
		tab, nextTab = nextTab or "Overview", nil
		fetch()
	end
end

function SkillsApp.init(context: { [string]: any })
	ctx = context
	Net.event("SkillsUpdate").OnClientEvent:Connect(function(raw: unknown)
		if setView(raw) and ctx.appId() == "Skills" then
			ctx.renderApp()
		end
	end)
	-- (Level 14) a taught course passed, or opened by a new level
	TrainingController.onChange(function()
		if tab == "Career" and ctx.appId() == "Skills" then
			ctx.renderApp()
		end
	end)
	fetch()
end

return SkillsApp
