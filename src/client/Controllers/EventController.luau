--!strict
-- Community events on screen (Milestones 5A.1 and 5A.2; the server's EventService decides
-- everything):
--   * a reminder before an event, if the player has reminders on: (2026-12-23, Julie) a small
--     notice under the HUD's left column, 5 minutes and again 1 minute before, on a job too;
--   * a temporary banner over the way in to the meeting point (Config/Events `banner`), from the
--     reminder time until the run is over, with the countdown on it;
--   * while one gathers: the HUD banner with the countdown, and a circle where to stand;
--   * running: the HUD banner shows how much of the route is done, the next landmark and the time
--     left, with a Leave button (no penalty) and a progress bar under it. The navigation guide
--     (NavigationController) leads to the next checkpoint; the two after it show as faint rings;
--   * a confirmed completion: confetti and a summary card.
-- Everything drawn here is only on this player's screen. Only the notice shows during a job. The phone's
-- Community app (Milestone 5A.4, CommunityApp) shows the schedule and Fitness, from the same views
-- (EventController.getViews, .onChanged).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")

local Events = require(ReplicatedStorage.Shared.Config.Events)
local EventRoute = require(ReplicatedStorage.Shared.Util.EventRoute)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local HudLayout = require(ReplicatedStorage.Shared.Util.HudLayout)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local NavigationController = require(script.Parent.NavigationController)
local TrainingController = require(script.Parent.TrainingController)

local player = Players.LocalPlayer
local C = Theme.Colors

-- (2026-12-23) PhoneController requires the Community app, which requires this module, so it's
-- looked up when it's needed rather than at the top.
local function phone(): any
	local ok, found = pcall(function()
		return require(script.Parent.PhoneController) :: any
	end)
	return if ok then found else nil
end

-- (2026-12-23) The notice's width before the HUD's scale (the HUD's left column is 260 wide).
local NOTICE_WIDTH = 260
-- What starts lower than this on the screen is under the banner, not beside it.
local BANNER_FOOT = 116
-- One of a run's notices: 1 (notifyBefore seconds before its start) or 2 (notifyAgain).
type Notice = { id: string, stage: number, start: number }

local EventController = {}

local views: { { [string]: any } } = {}
local onJob = false
local flash: { text: string, untilAt: number, latest: number }? = nil

-- (Level 14) Is a course under way? Its card is the job card, so a run's banner keeps off it as on a job
-- (QA, 2026-12-28: the banner lay over Leave, and the tap was lost).
local function onCourse(): boolean
	for _, course in TrainingController.views() do
		if course.running then
			return true
		end
	end
	return false
end
local shownLeft: { [string]: boolean } = {} -- runs whose "you left" message has shown
local changedListeners: { () -> () } = {}
local reminderListeners: { (eventId: string) -> () } = {}

-- Every event as the server last sent it (EventService's views).
function EventController.getViews(): { { [string]: any } }
	return views
end

-- Called each time the server sends new views (the Community app redraws).
function EventController.onChanged(listener: () -> ())
	table.insert(changedListeners, listener)
end

-- (2026-12-17) Called when an event's reminder arrives (the Community app shows it on the phone
-- while the full-screen phone covers the game screen's banner).
function EventController.onReminder(listener: (eventId: string) -> ())
	table.insert(reminderListeners, listener)
end

-- A message on the banner for `seconds`. Under the phone it waits, a minute at most.
local function setFlash(text: string, seconds: number)
	local t = Workspace:GetServerTimeNow()
	flash = { text = text, untilAt = t + seconds, latest = t + 60 }
end

-- Is the phone over a run's notice? The full-screen phone covers the whole game screen. A small
-- sideways phone has "Bigger phone" beside it, which would cover the notice's Directions button once
-- the HUD's column has the bike's pill (2026-12-26, from the iPhone 7's sizes in Studio). The notice
-- waits, and the phone shows its own message meanwhile (CommunityApp).
function EventController.phoneCovers(): boolean
	local playerGui = player:FindFirstChild("PlayerGui")
	local gui = playerGui and playerGui:FindFirstChild("Phone")
	if not gui then
		return false
	end
	local chips = gui:FindFirstChild("PhoneChips") :: any
	return gui:GetAttribute("FullScreen") == true or (chips ~= nil and chips.Visible == true)
end

local function clock(seconds: number): string
	seconds = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

local function plain(p: BasePart)
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
end

-- A flat ring of short glowing pieces on the ground (cheap on phones: no meshes, no shadows).
local function ring(
	parent: Instance,
	radius: number,
	pieces: number,
	color: Color3,
	transparency: number
): Model
	local model = Instance.new("Model")
	model.Name = "Ring"
	local length = 2 * math.pi * radius / pieces * 0.6
	for i = 1, pieces do
		local a = (i / pieces) * 2 * math.pi
		local p = Instance.new("Part")
		plain(p)
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = color
		p.Transparency = transparency
		p.Size = Vector3.new(length, 0.12, 0.5)
		p:SetAttribute(
			"Rel",
			CFrame.new(math.cos(a) * radius, 0, math.sin(a) * radius) * CFrame.Angles(0, -a + math.pi / 2, 0)
		)
		p.Parent = model
	end
	model.Parent = parent
	return model
end

local function place(model: Model, at: Vector3)
	local base = CFrame.new(at + Vector3.new(0, 0.08, 0))
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then
			p.CFrame = base * (p:GetAttribute("Rel") :: CFrame)
		end
	end
end

-- The ground under (x, z): the first solid surface below a point 20 studs above `nearY` (solid
-- only, so tree leaves over a path never count).
local groundCache: { [string]: number } = {}
local function groundAt(x: number, z: number, nearY: number, ignore: { Instance }): Vector3
	local key = `{x},{z}`
	local y = groundCache[key]
	if not y then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.RespectCanCollide = true
		local skip = table.clone(ignore)
		for _, p in Players:GetPlayers() do
			if p.Character then
				table.insert(skip, p.Character)
			end
		end
		params.FilterDescendantsInstances = skip
		local hit = Workspace:Raycast(Vector3.new(x, nearY + 20, z), Vector3.new(0, -60, 0), params)
		y = if hit then hit.Position.Y else nearY
		-- (11.2, streaming) a miss may only mean the ground there hasn't streamed in yet: it's not
		-- kept, so the next look finds the real ground
		if hit then
			groundCache[key] = y
		end
	end
	return Vector3.new(x, y :: number, z)
end

-- The start and finish banner: two poles on weighted feet, a top bar and a printed vinyl banner,
-- readable from both sides. Its second line is set every render.
-- (2026-12-23) Its title is the event's name in capitals ("WESTBRIDGE RUNNING CLUB").
local function buildArch(
	parent: Instance,
	cfg: { x: number, z: number, yaw: number, width: number },
	groundY: number,
	heading: string
): (Model, { TextLabel })
	local model = Instance.new("Model")
	model.Name = "RunningClubBanner"
	local origin = CFrame.new(cfg.x, groundY, cfg.z) * CFrame.Angles(0, cfg.yaw, 0)
	local metal = Color3.fromRGB(58, 62, 68)
	local half = cfg.width / 2
	local function part(name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Name = name
		plain(p)
		p.Size = size
		p.CFrame = origin * cf
		p.Color = color
		p.Material = material
		p.Parent = model
		return p
	end
	for _, side in { -1, 1 } do
		local x = side * half
		part(
			"Foot",
			Vector3.new(1.8, 0.5, 1.8),
			CFrame.new(x, 0.25, 0),
			Color3.fromRGB(150, 150, 146),
			Enum.Material.Concrete
		)
		local pole = part(
			"Pole",
			Vector3.new(11.6, 0.45, 0.45),
			CFrame.new(x, 0.5 + 5.8, 0) * CFrame.Angles(0, 0, math.pi / 2),
			metal,
			Enum.Material.Metal
		)
		pole.Shape = Enum.PartType.Cylinder
		local cap =
			part("Cap", Vector3.new(0.6, 0.6, 0.6), CFrame.new(x, 12.35, 0), metal, Enum.Material.Metal)
		cap.Shape = Enum.PartType.Ball
	end
	local bar =
		part("Bar", Vector3.new(cfg.width, 0.25, 0.25), CFrame.new(0, 11.9, 0), metal, Enum.Material.Metal)
	bar.Shape = Enum.PartType.Cylinder
	local banner = part(
		"Banner",
		Vector3.new(cfg.width - 1.2, 3.2, 0.08),
		CFrame.new(0, 10, 0),
		C.Navy,
		Enum.Material.Fabric
	)
	-- a gold hem along the bottom, like a printed race banner
	part("Hem", Vector3.new(cfg.width - 1.2, 0.22, 0.1), CFrame.new(0, 8.5, 0), C.Gold, Enum.Material.Fabric)
	local subs: { TextLabel } = {}
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.LightInfluence = 0.6
		gui.MaxDistance = 220
		gui.Parent = banner
		local title = Instance.new("TextLabel")
		title.BackgroundTransparency = 1
		title.Size = UDim2.fromScale(1, 0.58)
		title.Font = Theme.Fonts.Bold
		title.TextScaled = true
		title.TextColor3 = C.White
		title.Text = heading
		title.Parent = gui
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0.12, 0)
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0.05, 0), UDim.new(0.05, 0)
		pad.Parent = title
		local sub = Instance.new("TextLabel")
		sub.BackgroundTransparency = 1
		sub.Position = UDim2.fromScale(0, 0.58)
		sub.Size = UDim2.fromScale(1, 0.34)
		sub.Font = Theme.Fonts.Bold
		sub.TextScaled = true
		sub.TextColor3 = C.Gold
		sub.Text = ""
		sub.Parent = gui
		table.insert(subs, sub)
	end
	model.Parent = parent
	return model, subs
end

-- Confetti from the player for a moment.
local function confetti()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return
	end
	local a = Instance.new("Attachment")
	a.Position = Vector3.new(0, 2.5, 0)
	a.Parent = root
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.Gold),
		ColorSequenceKeypoint.new(0.5, C.Emerald),
		ColorSequenceKeypoint.new(1, C.White),
	})
	e.Size = NumberSequence.new(0.35, 0.15)
	e.Lifetime = NumberRange.new(1.2, 2)
	e.Speed = NumberRange.new(10, 18)
	e.SpreadAngle = Vector2.new(40, 40)
	e.Acceleration = Vector3.new(0, -22, 0)
	e.Drag = 1.5
	e.RotSpeed = NumberRange.new(-200, 200)
	e.Rate = 0
	e.LightEmission = 0.4
	e.Parent = a
	e:Emit(70)
	task.delay(3, function()
		a:Destroy()
	end)
end

function EventController.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Events"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 4

	-- The HUD banner: top-center, below the toast, clear of the HUD's pills (placeBanner).
	local banner = Instance.new("Frame")
	banner.Name = "Banner"
	banner.BackgroundColor3 = C.Navy
	banner.BackgroundTransparency = Theme.PanelTransparency
	banner.Visible = false
	banner.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = Theme.CornerPill
	corner.Parent = banner
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 16), UDim.new(0, 6)
	pad.Parent = banner
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal
	list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Padding = UDim.new(0, 10)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = banner
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.LayoutOrder = 1
	label.BackgroundTransparency = 1
	label.Font = Theme.Fonts.Bold
	label.TextColor3 = C.White
	label.Text = ""
	label.Parent = banner
	local leave = Instance.new("TextButton")
	leave.Name = "Leave"
	leave.LayoutOrder = 2
	leave.Size = UDim2.fromOffset(76, 34)
	leave.BackgroundColor3 = C.Navy3
	leave.Font = Theme.Fonts.Bold
	leave.TextSize = 15
	leave.TextColor3 = C.White
	leave.Text = "Leave"
	leave.Visible = false
	leave.Parent = banner
	local leaveCorner = corner:Clone()
	leaveCorner.Parent = leave
	-- how much of the route is done: a bar just under the banner
	local track = Instance.new("Frame")
	track.Name = "Progress"
	track.AnchorPoint = Vector2.new(0.5, 0)
	track.Size = UDim2.fromOffset(240, 6)
	track.BackgroundColor3 = C.Navy
	track.BackgroundTransparency = 0.2
	track.BorderSizePixel = 0
	track.Visible = false
	track.Parent = gui
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = C.Emerald
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(0, 1)
	fill.Parent = track
	for _, f in { track, fill } do
		local c = Instance.new("UICorner")
		c.CornerRadius = Theme.CornerPill
		c.Parent = f
	end

	-- The completion card: centered, with what the run gave.
	local card = Instance.new("Frame")
	card.Name = "RunComplete"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.42)
	card.Size = UDim2.fromOffset(300, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = C.Navy
	card.BackgroundTransparency = 0.05
	card.Visible = false
	card.Parent = gui
	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = Theme.CornerCard
	cardCorner.Parent = card
	local cardStroke = Instance.new("UIStroke")
	cardStroke.Color = C.Gold
	cardStroke.Thickness = 2
	cardStroke.Parent = card
	local cardPad = Instance.new("UIPadding")
	cardPad.PaddingTop, cardPad.PaddingBottom = UDim.new(0, 16), UDim.new(0, 14)
	cardPad.PaddingLeft, cardPad.PaddingRight = UDim.new(0, 18), UDim.new(0, 18)
	cardPad.Parent = card
	local cardList = Instance.new("UIListLayout")
	cardList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	cardList.Padding = UDim.new(0, 6)
	cardList.SortOrder = Enum.SortOrder.LayoutOrder
	cardList.Parent = card
	local function cardLine(order: number, size: number, color: Color3, bold: boolean): TextLabel
		local l = Instance.new("TextLabel")
		l.LayoutOrder = order
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, 0, 0, size + 6)
		l.Font = if bold then Theme.Fonts.Bold else Theme.Fonts.Medium
		l.TextSize = size
		l.TextColor3 = color
		l.TextWrapped = true
		l.Text = ""
		l.Parent = card
		return l
	end
	local cardTitle = cardLine(1, 24, C.Gold, true)
	local cardName = cardLine(2, 14, C.OffWhite, false)
	local cardXp = cardLine(3, 20, C.White, true)
	local cardLevel = cardLine(4, 18, C.Emerald, true)
	local cardStats = cardLine(5, 14, C.OffWhite, false)
	local doneButton = Instance.new("TextButton")
	doneButton.LayoutOrder = 6
	doneButton.Size = UDim2.fromOffset(150, 44)
	doneButton.BackgroundColor3 = C.EmeraldDark
	doneButton.Font = Theme.Fonts.Bold
	doneButton.TextSize = 17
	doneButton.TextColor3 = C.White
	doneButton.Text = "Nice run!"
	doneButton.Parent = card
	local doneCorner = corner:Clone()
	doneCorner.Parent = doneButton
	local cardToken = 0
	doneButton.Activated:Connect(function()
		card.Visible = false
	end)

	-- (2026-12-23, Julie: "a small notice for 10 sec or so and then maybe another notice 1 min
	-- before the run starts") The notice: under the HUD's left column (cash, level, bike), at the
	-- HUD's scale, so it's clear of the job's tracker and progress bar (top middle), the reward card
	-- (the middle) and the touch buttons and driving controls (the bottom corners). It never takes
	-- the job's place: nothing on it but a Directions button, and none while driving or riding.
	local notice = Instance.new("Frame")
	notice.Name = "EventNotice"
	notice.Size = UDim2.fromOffset(NOTICE_WIDTH, 0)
	notice.AutomaticSize = Enum.AutomaticSize.Y
	notice.BackgroundColor3 = C.Navy
	notice.BackgroundTransparency = Theme.PanelTransparency
	notice.Visible = false
	notice.Parent = gui
	local noticeCorner = Instance.new("UICorner")
	noticeCorner.CornerRadius = Theme.CornerCard
	noticeCorner.Parent = notice
	local noticeStroke = Instance.new("UIStroke")
	noticeStroke.Color = C.Gold
	noticeStroke.Thickness = 1.5
	noticeStroke.Transparency = 0.35
	noticeStroke.Parent = notice
	local noticePad = Instance.new("UIPadding")
	noticePad.PaddingTop, noticePad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 9)
	noticePad.PaddingLeft, noticePad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	noticePad.Parent = notice
	local noticeList = Instance.new("UIListLayout")
	noticeList.Padding = UDim.new(0, 3)
	noticeList.SortOrder = Enum.SortOrder.LayoutOrder
	noticeList.Parent = notice
	local noticeScale = Instance.new("UIScale")
	noticeScale.Parent = notice
	local function noticeLine(order: number, size: number, color: Color3, bold: boolean): TextLabel
		local l = Instance.new("TextLabel")
		l.LayoutOrder = order
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromScale(1, 0)
		l.AutomaticSize = Enum.AutomaticSize.Y
		l.Font = if bold then Theme.Fonts.Bold else Theme.Fonts.Medium
		l.TextSize = size
		l.TextColor3 = color
		l.TextWrapped = true
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Text = ""
		l.Parent = notice
		return l
	end
	local noticeTitle = noticeLine(1, 15, C.White, true)
	local noticeWhere = noticeLine(2, 13, C.OffWhite, false)
	local noticeButton = Instance.new("TextButton")
	noticeButton.Name = "Directions"
	noticeButton.LayoutOrder = 3
	noticeButton.Size = UDim2.fromOffset(0, 30)
	noticeButton.AutomaticSize = Enum.AutomaticSize.X
	noticeButton.BackgroundColor3 = C.EmeraldDark
	noticeButton.Font = Theme.Fonts.Bold
	noticeButton.TextSize = 14
	noticeButton.TextColor3 = C.White
	noticeButton.Text = "📍  Directions"
	noticeButton.Parent = notice
	local buttonPad = Instance.new("UIPadding")
	buttonPad.PaddingLeft, buttonPad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
	buttonPad.Parent = noticeButton
	local buttonCorner = corner:Clone()
	buttonCorner.Parent = noticeButton

	gui.Parent = player:WaitForChild("PlayerGui")

	-- Markers in the world (this player's screen only).
	local folder = Instance.new("Folder")
	folder.Name = "EventMarkers"
	folder.Parent = Workspace
	local meetingRing: Model? = nil
	local aheadRings: { Model } = {}
	-- (2026-12-23) each event's banner (Config/Events `banner`): both Running Clubs have one
	local arches: { [string]: { model: Model, subs: { TextLabel } } } = {}

	local function setMeetingRing(view: { [string]: any }?)
		if view then
			local m = view.meeting
			if not meetingRing then
				meetingRing = ring(folder, m.radius, 36, C.Emerald, 0.25)
			end
			place(meetingRing :: Model, Vector3.new(m.x, m.y, m.z))
		elseif meetingRing then
			meetingRing:Destroy()
			meetingRing = nil
		end
	end

	local function setAhead(spots: { Vector3 })
		for i = #aheadRings, #spots + 1, -1 do
			aheadRings[i]:Destroy()
			aheadRings[i] = nil
		end
		for i, spot in spots do
			if not aheadRings[i] then
				aheadRings[i] = ring(folder, 3.5, 12, C.White, 0.55)
			end
			place(aheadRings[i], spot)
		end
	end

	-- `want`: event id -> the banner's second line, for each event whose banner is up now
	local function setArches(want: { [string]: string })
		for id, a in arches do
			if not want[id] then
				a.model:Destroy()
				arches[id] = nil
			end
		end
		for id, sub in want do
			local cfg = Events.byId[id]
			local bannerCfg = cfg and cfg.banner
			if cfg and bannerCfg then
				local a = arches[id]
				if not a then
					local g = groundAt(bannerCfg.x, bannerCfg.z, cfg.meetingPoint.y, { folder })
					local model, subs = buildArch(folder, bannerCfg, g.Y, string.upper(cfg.displayName))
					a = { model = model, subs = subs }
					arches[id] = a
				end
				for _, l in (a :: any).subs do
					if l.Text ~= sub then
						l.Text = sub
					end
				end
			end
		end
	end

	-- (2026-12-23) The notices: the one waiting to show for each event, the one on screen, and per
	-- run the latest notice received and shown (`{id}:{start}` -> 1 or 2).
	local waiting: { [string]: Notice } = {}
	local showing: Notice? = nil
	local showingUntil = 0
	local received: { [string]: number } = {}
	local shown: { [string]: number } = {}
	local rewardUntil = 0 -- the job's reward card is on its way
	local directionsAsked = false

	local function viewOf(id: string): { [string]: any }?
		for _, v in views do
			if v.id == id then
				return v
			end
		end
		return nil
	end

	-- Driving or riding: the notice is the same line, with no button.
	local function atTheWheel(): boolean
		if player:GetAttribute("Riding") == true or player:GetAttribute("DrivingRole") == "Driver" then
			return true
		end
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		return humanoid ~= nil and humanoid.SeatPart ~= nil and humanoid.SeatPart:IsA("VehicleSeat")
	end

	-- A notice waits for a ringing call, the job's reward card, this run's completion card (or a row's,
	-- Level 15) and a phone that would cover it (the phone shows its own toast meanwhile).
	local function noticeClear(): boolean
		local p = phone()
		if (p and p.IsRinging and p.IsRinging()) or EventController.phoneCovers() then
			return false
		end
		if os.clock() < rewardUntil or card.Visible then
			return false
		end
		local hud = player:FindFirstChild("PlayerGui")
		local rowed = hud and hud:FindFirstChild("RowFinish")
		local rowCard = rowed and rowed:FindFirstChild("Card")
		if rowCard and rowCard:IsA("GuiObject") and rowCard.Visible then
			return false
		end
		hud = hud and hud:FindFirstChild("Hud")
		local reward = hud and hud:FindFirstChild("JobReward", true)
		return not (reward and reward:IsA("GuiObject") and reward.Visible)
	end

	-- The banner in its place, for what it says now (Util/HudLayout): clear of the HUD's pills, the
	-- computer's phone and the testers' buttons. Words that don't fit on one line there wrap.
	local function placeBanner(text: string, withLeave: boolean)
		local origin, screen = gui.AbsolutePosition, gui.AbsoluteSize
		local pg = player:FindFirstChild("PlayerGui")
		local pillsRight, pillsBottom = 0, 0
		local hud = pg and pg:FindFirstChild("Hud")
		local column = hud and hud:FindFirstChild("TopLeft")
		if hud and hud:IsA("ScreenGui") and hud.Enabled and column then
			for _, c in column:GetChildren() do
				if c:IsA("GuiObject") and c.Visible then
					local foot = c.AbsolutePosition + c.AbsoluteSize - origin
					pillsRight = math.max(pillsRight, foot.X)
					pillsBottom = math.max(pillsBottom, foot.Y)
				end
			end
		end
		if notice.Visible then -- (another event's, under the pills)
			pillsBottom = math.max(pillsBottom, notice.AbsolutePosition.Y + notice.AbsoluteSize.Y - origin.Y)
		end
		local rightEdge: number? = nil
		for name, child in { Phone = "Phone", TesterSaves = "Toggle" } do
			local other = pg and pg:FindFirstChild(name)
			local thing = other and other:FindFirstChild(child)
			if other and other:IsA("ScreenGui") and other.Enabled and thing and thing:IsA("GuiObject") then
				local at = thing.AbsolutePosition - origin
				if thing.Visible and at.Y < BANNER_FOOT and at.X > screen.X / 2 then
					rightEdge = math.min(rightEdge or at.X, at.X)
				end
			end
		end

		local beside = 22 + (if withLeave then 86 else 0) -- its ends, and the Leave button
		local function size(textSize: number, width: number): Vector2
			return TextService:GetTextSize(text, textSize, Theme.Fonts.Bold, Vector2.new(width, math.huge))
		end
		local wanted = math.ceil(size(16, math.huge).X * 1.02) + 2 + beside
		local left, top, across = HudLayout.banner(screen.X, wanted, pillsRight, pillsBottom, rightEdge)
		local oneLine = across >= wanted
		local room = across - beside
		local tall = if oneLine then 44 else math.max(44, math.ceil(size(14, room * 0.98).Y) + 12)
		-- (2027-01-02) Where it would lie over the HUD's short message (its Toast), it goes below it while that
		-- shows: two lines reach it on a computer. (Never on an upright phone: the game is only upright with the
		-- phone open, which covers both.) By the message's own height, whatever its pop is doing.
		local said = hud and hud:IsA("ScreenGui") and hud.Enabled and hud:FindFirstChild("Toast")
		if hud and said and said:IsA("GuiObject") and said.Visible then
			local zoom = hud:FindFirstChildOfClass("UIScale")
			local at, wide = said.AbsolutePosition - origin, said.AbsoluteSize.X
			local foot = at.Y + said.Size.Y.Offset * (if zoom then zoom.Scale else 1)
			if foot > top + 1 and at.Y < top + tall and at.X < left + across and at.X + wide > left then
				top = foot + HudLayout.GAP
			end
		end
		banner.Position = UDim2.fromOffset(left, top)
		banner.Size = UDim2.fromOffset(across, tall)
		label.TextSize = if oneLine then 16 else 14
		label.TextWrapped = not oneLine
		label.Size = UDim2.fromOffset(room, tall)
		track.Position = UDim2.fromOffset(left + across / 2, top + tall + 6)
	end

	-- Under the HUD's left column, at its scale.
	local function placeNotice()
		local x, y, scale = 16, 200, 1
		local pg = player:FindFirstChild("PlayerGui")
		local hud = pg and pg:FindFirstChild("Hud")
		local column = hud and hud:FindFirstChild("TopLeft")
		if hud and hud:IsA("ScreenGui") and hud.Enabled and column and column:IsA("GuiObject") then
			local bottom = column.AbsolutePosition.Y
			for _, c in column:GetChildren() do
				if c:IsA("GuiObject") and c.Visible then
					bottom = math.max(bottom, c.AbsolutePosition.Y + c.AbsoluteSize.Y)
				end
			end
			x, y = column.AbsolutePosition.X, bottom + 8
			local s = hud:FindFirstChildOfClass("UIScale")
			scale = if s then s.Scale else 1
		end
		notice.Position = UDim2.fromOffset(x, y)
		noticeScale.Scale = scale
	end

	local function directionsName(cfg: Events.Event): string
		local m = cfg.meetingPoint.name
		return `{cfg.displayName} · {string.upper(m:sub(1, 1))}{m:sub(2)}`
	end

	noticeButton.Activated:Connect(function()
		local n = showing
		local cfg = n and Events.byId[n.id]
		if not cfg then
			return
		end
		local m = cfg.meetingPoint
		NavigationController.setDirections(Vector3.new(m.x, m.y, m.z), directionsName(cfg), m.radius)
		directionsAsked = true
	end)

	-- Each tick: the notice on screen, or the next one once nothing it waits for is up.
	local function tickNotice(t: number)
		for id, n in waiting do
			if t >= n.start then
				waiting[id] = nil -- it has started: a notice now would be late
			end
		end
		-- the second notice for the run on screen takes its place at once
		if showing and waiting[showing.id] and t < showingUntil then
			showing = waiting[showing.id]
			waiting[(showing :: Notice).id] = nil
			showingUntil = t + Events.NOTICE_SECONDS
			local n = showing :: Notice
			shown[`{n.id}:{n.start}`] = n.stage
			Net.event("EventAction"):FireServer("Shown", n.id, n.stage, n.start)
		end
		if showing and (t >= showingUntil or t >= showing.start) then
			showing = nil
		end
		if not showing and next(waiting) ~= nil and noticeClear() then
			local first: Notice? = nil
			for _, n in waiting do
				if viewOf(n.id) and (first == nil or n.start < first.start) then
					first = n
				end
			end
			if first then
				waiting[first.id] = nil
				showing = first
				showingUntil = t + Events.NOTICE_SECONDS
				directionsAsked = false
				shown[`{first.id}:{first.start}`] = first.stage
				Net.event("EventAction"):FireServer("Shown", first.id, first.stage, first.start)
			end
		end
		local n = showing
		local v = n and viewOf(n.id)
		local cfg = n and Events.byId[n.id]
		if not (n and v and cfg) then
			notice.Visible = false
			return
		end
		-- the time left, as it is now
		noticeTitle.Text = `{cfg.icon} {v.name} starts in {clock(n.start - t)}`
		local which = if type(v.route) == "table" and v.route.name then `  ·  {v.route.name}` else ""
		local named = NavigationController.directionsTo() == directionsName(cfg)
		noticeWhere.Text = if directionsAsked
				and named
				and onJob
			then "Directions show once your job is done"
			elseif directionsAsked and named then `Follow the gold trail to {v.meeting.name}`
			else `At {v.meeting.name}{which}`
		noticeButton.Visible = not atTheWheel() and not named
		placeNotice()
		notice.Visible = true
	end

	local leaveId: string? = nil
	leave.Activated:Connect(function()
		if leaveId then
			Net.event("EventAction"):FireServer("Leave", leaveId)
		end
	end)

	-- (Milestone 8.2) "with Alex, Sam and 2 more": the others taking part, from the view.
	local function withText(v: { [string]: any }): string?
		local together = v.together
		if type(together) ~= "table" or type(together.others) ~= "table" or #together.others == 0 then
			return nil
		end
		local names = table.clone(together.others)
		local more = math.max(0, (together.count or 0) - 1 - #names)
		if more > 0 then
			table.insert(names, `{more} more`)
		end
		if #names == 1 then
			return `with {names[1]}`
		end
		local last = table.remove(names) :: string
		return `with {table.concat(names, ", ")} and {last}`
	end

	-- What to show now, from the latest views and the clock.
	local function render()
		local t = Workspace:GetServerTimeNow()
		local text: string? = nil
		local showLeave = false
		local ringView = nil
		local archWant: { [string]: string } = {}
		local navTarget: Vector3?, navName: string? = nil, nil
		local ahead: { Vector3 } = {}
		local percent: number? = nil
		leaveId = nil
		for _, v in views do
			local cfg = Events.byId[v.id]
			-- the banner over the way in: from the reminder time until the run is over
			if cfg and cfg.banner then
				local from = v.start - (cfg.notifyBefore or 0)
				if v.phase == "Upcoming" and t >= from then
					archWant[v.id] = `Next run in {clock(v.start - t)}  ·  Level {v.level}+`
				elseif v.phase == "Gathering" then
					archWant[v.id] = `Gather here  ·  starts in {clock(v.activeAt - t)}`
				elseif v.phase == "Active" then
					archWant[v.id] = "Run in progress  ·  Finish here"
				elseif v.phase == "Completed" then
					archWant[v.id] = "Thanks for running!"
				end
			end
			if text then
				continue
			end
			local me = v.me
			-- (12ad) the route this run takes
			local route = if cfg and type(v.route) == "table"
				then Events.routeFor(cfg, v.route.index)
				else nil
			if me and me.status == "Running" and v.phase == "Active" and cfg and route then
				local m = cfg.meetingPoint
				local i = me.done + 1
				local cp = route.checkpoints[i]
				local root = player.Character
					and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				local pos = if root then root.Position else Vector3.new(m.x, m.y, m.z)
				local f = EventRoute.fraction(route, m.x, m.z, me.done, pos.X, pos.Z)
				percent = f
				local landmark = EventRoute.nextLandmark(route, me.done) or "the finish"
				text = `🏃 {math.floor(f * 100)}%  ·  next: {landmark}  ·  {clock(v.endsAt - t)} left`
				showLeave, leaveId = true, v.id
				if cp then
					navTarget = groundAt(cp.x, cp.z, m.y, { folder })
					navName = cp.name or `Checkpoint {i} of {#route.checkpoints}`
					for k = i + 1, math.min(i + 2, #route.checkpoints) do
						local nextCp = route.checkpoints[k]
						table.insert(ahead, groundAt(nextCp.x, nextCp.z, m.y, { folder }))
					end
				end
			elseif
				me
				and me.status == "Running"
				and v.phase == "Active"
				and cfg
				and cfg.kind == "Gathering"
			then
				-- (8.2) the Evening Social: stay in the circle to the end
				percent = if (me.total or 0) > 0 then math.clamp((me.done or 0) / me.total, 0, 1) else 0
				local with = withText(v)
				text = `{cfg.icon} {v.name}  ·  {clock(v.endsAt - t)} left  ·  stay by {v.meeting.name}`
					.. (if with then `  ·  {with}` else "")
				showLeave, leaveId, ringView = true, v.id, v
			elseif me and me.status == "Gathered" and v.phase == "Gathering" then
				local what = if cfg and cfg.kind == "Gathering" then "It starts" else "The run starts"
				local with = withText(v)
				text = `✅ You're in!  {what} in {clock(v.activeAt - t)}. Stay in the circle.`
					.. (if with then `  ·  {with}` else "")
				showLeave, leaveId, ringView = true, v.id, v
			elseif v.phase == "Gathering" and v.canJoin and not onJob and not onCourse() then
				local icon = if cfg then cfg.icon else "🏃"
				text = `{icon} {v.name} is gathering at {v.meeting.name}  ·  {clock(v.activeAt - t)}`
				ringView = v
			end
		end
		-- (2026-12-27) a phone over the banner: it waits until the phone is down, a short message too
		local covered = EventController.phoneCovers()
		if flash and t < flash.untilAt then
			if covered then
				flash.untilAt = math.max(flash.untilAt, math.min(t + 4, flash.latest))
			end
			text = text or flash.text
		end
		setMeetingRing(ringView)
		setArches(archWant)
		tickNotice(t)
		setAhead(if onJob then {} else ahead)
		NavigationController.setEventTarget(if onJob then nil else navTarget, navName)
		local busy = onJob or (onCourse() and not showLeave) -- (a run they're in still has its own Leave)
		banner.Visible = text ~= nil and not busy and not covered
		label.Text = text or ""
		leave.Visible = showLeave
		track.Visible = percent ~= nil and banner.Visible
		if text and banner.Visible then
			placeBanner(text, showLeave)
		end
		fill.Size = UDim2.fromScale(percent or 0, 1)
	end

	local function setViews(v: any)
		if type(v) == "table" then
			views = v
			for _, view in views do
				local me = view.me
				local runKey = `{view.id}:{view.start}`
				if me and me.status == "Left" and me.note and not shownLeft[runKey] then
					shownLeft[runKey] = true
					setFlash(`{me.note}  ·  you're out of the {view.name}. No penalty.`, 5)
				end
			end
			for _, listener in changedListeners do
				task.spawn(listener)
			end
		end
		render()
	end

	local function rewardParts(arg: { [string]: any }): { string }
		local parts = {}
		if (arg.fitnessXp or 0) > 0 then
			table.insert(parts, `+{arg.fitnessXp} Fitness XP`)
		end
		if (arg.playerXp or 0) > 0 then
			table.insert(parts, `+{arg.playerXp} XP`)
		end
		return parts
	end

	local function showCard(arg: { [string]: any })
		cardToken += 1
		local token = cardToken
		local social = arg.kind == "Gathering" -- (8.2) the Evening Social
		cardTitle.Text = if social then "Thanks for coming! 🎉" else "Run complete! 🎉"
		cardName.Text = arg.name or ""
		cardXp.Text = if social then "Community achievements" else table.concat(rewardParts(arg), "   ")
		doneButton.Text = if social then "See you!" else "Nice run!"
		-- a new level, and a new Fitness level with its faster walking speed (Milestone 5A.3)
		local news = {}
		if arg.leveledUp then
			table.insert(news, `Level {arg.level}!`)
		end
		if arg.fitnessLevelUp and type(arg.fitnessLevel) == "number" then
			local speed = if type(arg.walkSpeed) == "number" then `  ·  walk speed {arg.walkSpeed}` else ""
			table.insert(news, `Fitness {arg.fitnessLevel}!{speed}`)
		end
		cardLevel.Text = table.concat(news, "\n")
		cardLevel.Size = UDim2.new(1, 0, 0, 24 * math.max(1, #news))
		cardLevel.Visible = #news > 0
		local stats = {}
		if type(arg.completed) == "number" and arg.completed > 0 then
			if social then
				table.insert(
					stats,
					if arg.completed == 1
						then "Your first Evening Social"
						else `Evening Socials: {arg.completed}`
				)
			else
				table.insert(
					stats,
					if arg.completed == 1 then "Your first group run" else `Group runs: {arg.completed}`
				)
			end
		end
		-- (8.2) who finished before you
		if type(arg.with) == "table" and #arg.with > 0 then
			table.insert(stats, `Finished with {table.concat(arg.with, ", ")}`)
		end
		if type(arg.distance) == "number" and arg.distance > 0 then
			table.insert(stats, Format.distance(arg.distance))
		end
		cardStats.Text = table.concat(stats, "  ·  ")
		card.Visible = true
		task.delay(12, function()
			if cardToken == token then
				card.Visible = false
			end
		end)
	end

	Net.event("EventUpdate").OnClientEvent:Connect(function(kind: any, arg: any, notice2: any, runStart: any)
		if kind == "Reminder" and type(arg) == "string" then
			-- (2026-12-23) notice 1 (5 minutes before) or 2 (1 minute before) of the run starting at
			-- `start`: it waits its turn (tickNotice). Offered again until this screen says it showed
			-- it; one already shown is said again (the server may not have heard).
			local stage = if notice2 == 2 then 2 else 1
			local view = viewOf(arg)
			local start = if type(runStart) == "number" then runStart elseif view then view.start else 0
			local key = `{arg}:{start}`
			if (shown[key] or 0) >= stage then
				Net.event("EventAction"):FireServer("Shown", arg, shown[key], start)
			elseif (received[key] or 0) < stage then
				received[key] = stage
				waiting[arg] = { id = arg, stage = stage, start = start }
				for _, listener in reminderListeners do
					task.spawn(listener, arg)
				end
				render()
			end
		elseif kind == "Reward" and type(arg) == "table" then
			local parts = rewardParts(arg)
			if arg.leveledUp then
				table.insert(parts, `Level {arg.level}!`)
			end
			if arg.fitnessLevelUp and type(arg.fitnessLevel) == "number" then
				table.insert(parts, `Fitness {arg.fitnessLevel}!`)
			end
			setFlash(
				if arg.kind == "Gathering"
					then `🎶 Thanks for coming to the {arg.name}!`
					else `🏅 {arg.name} complete!  {table.concat(parts, "  ·  ")}`,
				8
			)
			confetti()
			showCard(arg)
			render()
		else
			setViews(kind)
		end
	end)
	-- (2026-12-23) the job's reward card is coming: a notice waits for it
	Net.event("JobReward").OnClientEvent:Connect(function()
		rewardUntil = os.clock() + 1
	end)
	Net.event("JobUpdate").OnClientEvent:Connect(function(info: any)
		onJob = type(info) == "table"
		render()
	end)
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.func("GetEvents"):InvokeServer()
		end)
		if ok then
			setViews(result)
		end
	end)
	-- The countdowns and the progress tick on their own.
	task.spawn(function()
		while true do
			task.wait(0.25)
			render()
		end
	end)
end

return EventController
