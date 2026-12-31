--!strict
-- The certificate for passing a course taught at a place (Julie, 2026-12-28; docs/gameplay/CERTIFICATE_PROMPT.md):
-- Config/Training's forklift course has the first. The game writes the player's own name, the credential and the
-- day on the course's paper (Util/CertificateLayout).
--   * It comes up by itself while the server says there's one to show (TrainingUpdate's view.certificate): when
--     the last stage is passed, with the XP under it, and once for a player who passed before there were any.
--     Every view repeats it until the player has closed it (TrainingAction "Seen"), so one that was cut short
--     comes back; it never opens twice or starts over.
--   * It keeps the level-up card's rules: it waits for a job, a run and their reward cards, and it steps aside
--     for a ringing call, an open phone, a drive or a ride. A level-up card at the same moment comes after it;
--     one that's up already is read first.
--   * Skills, Career: tapping the credential opens it again, over the phone (CertificateController.Open).

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local CertificateLayout = require(ReplicatedStorage.Shared.Util.CertificateLayout)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Net = require(ReplicatedStorage.Shared.Net)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Training = require(ReplicatedStorage.Shared.Config.Training)
local EventController = require(script.Parent.EventController)
local PhoneController = require(script.Parent.PhoneController)
local TrainingController = require(script.Parent.TrainingController)

local C = Theme.Colors
local F = Theme.Fonts
local LETTERS = Enum.Font.Merriweather
local PEN = Enum.Font.Fondamento -- the signature

local PAPER = Color3.fromRGB(249, 239, 220) -- the picture's own ivory, until it's there
local BORDER = Color3.fromRGB(24, 50, 110)
local INK = Color3.fromRGB(20, 38, 74)
local INK_SOFT = Color3.fromRGB(74, 68, 54)
local INK_GOLD = Color3.fromRGB(128, 88, 14)
local LINE_GOLD = Color3.fromRGB(199, 154, 58)
local LINE_INK = Color3.fromRGB(141, 134, 116)

local OVER_HUD, OVER_PHONE = 8, 11 -- (with the level-up card; the phone is 10)
-- How long a job's or a run's own reward card stays up (UnlockController's).
local AFTER_JOB_REWARD = 4.4
local AFTER_EVENT_REWARD = 6
local PICTURE_WAIT = 3 -- seconds it waits for its picture; then the plain paper will do
local FIRST_TAP = 0.8 -- just come up, it takes no taps: one may be meant for a call that has gone (QA, 2026-12-31)
local TICK = 0.1

local player = Players.LocalPlayer

local CertificateController = {}

type View = { [string]: any } -- Util/TrainingRules.view

local gui: any = nil
local up: View? = nil -- on the screen now
local opened = false -- `up` was opened from the phone
local closed: { [string]: boolean } = {} -- by the player, so a view still on its way doesn't bring it back
local begun: { [string]: boolean } = {} -- has been up: it comes back as soon as it can be seen
local pictures: { [string]: number } = {} -- asked for at; -math.huge once it's here
local onJob = false
local rewardUntil = 0
local tapsFrom = 0
local chime: Sound? = nil

local function make(className: string, props: { [string]: any }, children: { Instance }?): any
	local inst = Instance.new(className)
	for k, v in props do
		if k ~= "Parent" then
			(inst :: any)[k] = v
		end
	end
	if children then
		for _, child in children do
			child.Parent = inst
		end
	end
	inst.Parent = props.Parent
	return inst
end

local function corner(r: number): Instance
	return make("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function certificateOf(view: View): any
	local course = Training.byId[view.id]
	return course and course.certificate
end

-- The one to show now, if there is one.
local function due(): View?
	for _, view in TrainingController.views() do
		if type(view.certificate) == "table" and not closed[view.id] and certificateOf(view) then
			return view
		end
	end
	return nil
end

-- Asks for the paper's picture ahead of time.
local function fetch(view: View)
	local paper = certificateOf(view)
	local picture = if paper then paper.picture else ""
	if picture == "" or pictures[picture] then
		return
	end
	pictures[picture] = os.clock()
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ make("ImageLabel", { Image = picture }) })
		end)
		pictures[picture] = -math.huge
	end)
end

local function pictureHere(view: View): boolean
	local asked = pictures[certificateOf(view).picture]
	return asked == nil or os.clock() - asked >= PICTURE_WAIT
end

----------------------------------------------------------------------------------------------------
-- The card
----------------------------------------------------------------------------------------------------

local function measure(words: string, font: Enum.Font): (size: number) -> number
	return function(size)
		return TextService:GetTextSize(words, size, font, Vector2.new(10000, 1000)).X
	end
end

local function drawPaper(view: View, fit: CertificateLayout.Fit, card: Instance)
	local certificate = certificateOf(view)
	local paper = make("Frame", {
		Name = "Paper",
		Position = UDim2.fromOffset(CertificateLayout.PAD, CertificateLayout.PAD),
		Size = UDim2.fromOffset(fit.paper.w, fit.paper.h),
		BackgroundColor3 = BORDER,
		BorderSizePixel = 0,
		Parent = card,
	})
	-- plain paper, under the picture until it's here, and for a course that has none yet
	make("Frame", {
		Name = "Plain",
		Position = UDim2.fromScale(0.04, 0.06),
		Size = UDim2.fromScale(0.92, 0.88),
		BackgroundColor3 = PAPER,
		BorderSizePixel = 0,
		Parent = paper,
	}, { make("UIStroke", { Color = LINE_GOLD, Thickness = 2 }) })
	if certificate.picture ~= "" then
		make("ImageLabel", {
			Name = "Picture",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = certificate.picture,
			ZIndex = 2,
			Parent = paper,
		})
	end
	local function write(name: string, words: string, font: Enum.Font, color: Color3)
		local at = CertificateLayout.place(fit, name, measure(words, font))
		make("TextLabel", {
			Name = name,
			Position = UDim2.fromOffset(at.x, at.y),
			Size = UDim2.fromOffset(at.w, at.h),
			BackgroundTransparency = 1,
			Font = font,
			Text = words,
			TextSize = at.size,
			TextColor3 = color,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 3,
			Parent = paper,
		})
	end
	local function rule(name: string, color: Color3)
		local at = CertificateLayout.RULES[name]
		make("Frame", {
			Name = name,
			Position = UDim2.fromScale(at.x, at.y),
			Size = UDim2.new(at.w, 0, 0, math.max(1, math.round(fit.scale))),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = paper,
		})
	end
	write("Title", "Certificate of Completion", LETTERS, INK)
	write("School", certificate.school, LETTERS, INK_SOFT)
	write("Name", player.DisplayName, LETTERS, INK)
	rule("UnderName", LINE_GOLD)
	write("Credential", view.credential, LETTERS, INK_GOLD)
	local day = Format.date(tonumber(view.earnedAt) or 0, true)
	if day ~= "" then -- (as in Skills: no day saved, none said)
		local short = CertificateLayout.day(fit, day, function(words, size)
			return measure(words, LETTERS)(size)
		end)
		write("Day", short, LETTERS, INK)
		rule("UnderDay", LINE_INK)
	end
	local who, office = CertificateLayout.signed(certificate.signed)
	write("Signature", who, PEN, INK)
	rule("UnderSignature", LINE_INK)
	write("Office", office, LETTERS, INK_SOFT)
end

local close: () -> ()

local function draw()
	local view = up
	if not view then
		return
	end
	local old = gui:FindFirstChild("Card")
	if old then
		old:Destroy()
	end
	local fit = CertificateLayout.fit(gui.AbsoluteSize.X, gui.AbsoluteSize.Y)
	local card = make("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(fit.card.w, fit.card.h),
		BackgroundColor3 = C.Navy,
		Active = true, -- a tap on the card is never one on the world behind it
		Parent = gui,
	}, {
		corner(12),
		make("UIStroke", { Color = C.Gold, Thickness = 2 }),
		make("UIScale", { Name = "Grow", Scale = 1 }),
	})
	drawPaper(view, fit, card)
	local foot = make("Frame", {
		Name = "Foot",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -CertificateLayout.PAD),
		Size = UDim2.fromOffset(fit.foot, CertificateLayout.FOOT),
		BackgroundTransparency = 1,
		Parent = card,
	})
	-- the XP it gave, only when they've just passed
	local xp = if opened or type(view.certificate) ~= "table" then nil else tonumber(view.certificate.xp)
	if xp then
		make("TextLabel", {
			Name = "XP",
			Size = UDim2.fromScale(0.36, 1),
			BackgroundTransparency = 1,
			Font = F.Heavy,
			Text = `+{xp} XP`,
			TextSize = 22,
			TextColor3 = C.Gold,
			Parent = foot,
		})
	end
	local go = make("TextButton", {
		Name = "Go",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(if xp then 0.64 else 1, 1),
		BackgroundColor3 = C.EmeraldDark,
		Font = F.Heavy,
		Text = if opened then "Close" else "Continue",
		TextSize = 18,
		TextColor3 = C.White,
		Parent = foot,
	}, { corner(12) })
	go.Activated:Connect(function()
		if os.clock() >= tapsFrom then
			close()
		end
	end)
end

local function hide()
	up, opened = nil, false
	gui.Enabled = false
end

local function show(view: View, fromPhone: boolean)
	up, opened = view, fromPhone
	gui.DisplayOrder = if fromPhone then OVER_PHONE else OVER_HUD
	gui.Dim.Active = fromPhone -- the phone under it takes no taps; walking goes on otherwise
	draw()
	tapsFrom = if fromPhone then 0 else os.clock() + FIRST_TAP
	gui.Enabled = true
	if fromPhone or begun[view.id] then
		return -- (it's back after a call: no second entrance)
	end
	begun[view.id] = true
	local grow = gui.Card.Grow
	grow.Scale = 0.6
	TweenService
		:Create(grow, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
		:Play()
	if chime then
		SoundService:PlayLocalSound(chime)
	end
end

-- The button. The server hears it once, from the one that was still to be seen.
close = function()
	local view = up
	if not view then
		return
	end
	hide()
	local now = due()
	if now and now.id == view.id then
		closed[view.id] = true
		Net.event("TrainingAction"):FireServer("Seen", view.id)
	end
end

----------------------------------------------------------------------------------------------------
-- When it's up
----------------------------------------------------------------------------------------------------

-- On a touch screen the open phone stands in the middle, full screen or not; a computer's stands at the side.
local function phoneInFront(): boolean
	return PhoneController.IsFullScreen()
		or (PhoneController.IsOpen() and UserInputService.PreferredInput == Enum.PreferredInput.Touch)
end

local function onTheRoad(): boolean
	return player:GetAttribute("DrivingRole") ~= nil or player:GetAttribute("Riding") == true
end

local function levelCardUp(): boolean
	local card = gui.Parent:FindFirstChild("LevelUnlocks")
	return card ~= nil and card.Enabled
end

local function onARun(): boolean
	for _, event in EventController.getViews() do
		local status = event.me and event.me.status
		if status == "Gathered" or status == "Running" then
			return true
		end
	end
	return false
end

local function step()
	if opened then
		-- over the phone: it goes with it, and a call needs the phone
		if PhoneController.IsRinging() or not PhoneController.IsOpen() or onTheRoad() then
			hide()
		end
		return
	end
	local view = due()
	local covered = PhoneController.IsRinging() or phoneInFront() or onTheRoad() or levelCardUp()
	if not view or covered then
		if up then
			hide()
		end
	elseif up and up.id == view.id then
		up = view -- (the server sends it again with every change: the same one stays)
	elseif begun[view.id] or not (onJob or onARun() or os.clock() < rewardUntil or not pictureHere(view)) then
		show(view, false)
	end
end

-- Is one still to be shown (the level-up card waits for it), and is one on the screen?
function CertificateController.IsDue(): boolean
	return due() ~= nil
end

function CertificateController.IsUp(): boolean
	return up ~= nil
end

-- Skills: the certificate of a credential the player holds, over the phone.
function CertificateController.Open(courseId: string)
	for _, view in TrainingController.views() do
		if
			view.id == courseId
			and view.state == "Held"
			and certificateOf(view)
			and not PhoneController.IsRinging()
		then
			fetch(view)
			show(view, true)
		end
	end
end

function CertificateController.Start()
	gui = make("ScreenGui", {
		Name = "Certificate",
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ClipToDeviceSafeArea = false, -- (the dim reaches the screen's edges)
		Enabled = false,
		Parent = player:WaitForChild("PlayerGui"),
	}, {
		make("Frame", {
			Name = "Dim",
			Position = UDim2.fromOffset(-200, -200),
			Size = UDim2.new(1, 400, 1, 400),
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
		}),
	})
	if Sounds.Achievement ~= "" then
		chime = make("Sound", { SoundId = Sounds.Achievement, Volume = 0.5, Parent = gui })
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(draw) -- the screen turned

	Net.event("JobUpdate").OnClientEvent:Connect(function(info: unknown)
		onJob = type(info) == "table"
	end)
	Net.event("JobReward").OnClientEvent:Connect(function()
		rewardUntil = math.max(rewardUntil, os.clock() + AFTER_JOB_REWARD)
	end)
	Net.event("EventUpdate").OnClientEvent:Connect(function(kind: unknown)
		if kind == "Reward" then
			rewardUntil = math.max(rewardUntil, os.clock() + AFTER_EVENT_REWARD)
		end
	end)
	local function ahead()
		for _, view in TrainingController.views() do
			if view.running or view.certificate then
				fetch(view)
			end
		end
	end
	TrainingController.onChange(ahead)
	ahead()
	while true do
		step()
		task.wait(TICK)
	end
end

return CertificateController
