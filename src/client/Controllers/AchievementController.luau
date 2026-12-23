--!strict
-- Achievements on this player's screen (Milestone 5A.5; the server's AchievementService decides
-- everything):
--   * keeps the latest state (owned achievements, statistics) for the Community app
--     (AchievementController.getState, .onChanged);
--   * a newly earned achievement: a small card with its medal and name and a quiet chime, for a
--     few seconds, under the HUD's cash, level and stars (top left; beside them while the steering
--     control is there: Notices.medalSpot). It stays clear of the job
--     card, the navigation, an event's banner and the run's own card, and it waits its turn if
--     several come at once. "See it" (Julie, 2026-12-22) opens the medal in the Community app. It
--     isn't there while the player drives, rides or gets a call: the card alone takes no input;
--   * achievements credited on joining for past progress: one quiet card for all of them, no sound.
--     Its "See it" opens the Achievements tab;
--   * which new medals the player hasn't looked at yet this session (the dots in the phone).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Achievements = require(ReplicatedStorage.Shared.Config.Achievements)
local AchievementLogic = require(ReplicatedStorage.Shared.Util.AchievementLogic)
local Net = require(ReplicatedStorage.Shared.Net)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Medal = require(script.Parent.Medal)
local Notices = require(script.Parent.Parent.Phone.Notices)

local player = Players.LocalPlayer
local C = Theme.Colors

local AchievementController = {}

export type State = {
	loaded: boolean,
	owned: { [string]: { at: number, backfilled: boolean } },
	stats: { [string]: number },
	card: { string }?, -- the medals picked for the player's card (nil: the server doesn't keep them)
}

local state: State = { loaded = false, owned = {}, stats = {} }
local listeners: { () -> () } = {}
local unseen: { [string]: boolean } = {} -- medals earned this session and not looked at yet
-- Opens a medal (or, without an id, the Achievements tab) in the phone, and whether it can now.
local openMedal: ((id: string?) -> ())? = nil
local canOpen: (() -> boolean)? = nil

local SHOW_SECONDS = 4.5
local WIDEST = 330 -- about the widest notice, in design px: a long medal name and "See it"
local RARITY_RANK = { Bronze = 1, Silver = 2, Gold = 3, Elite = 4 }

function AchievementController.getState(): State
	return state
end

-- The medals earned this session that the player hasn't looked at, and "they've looked".
function AchievementController.getUnseen(): { [string]: boolean }
	return unseen
end

function AchievementController.markSeen()
	unseen = {}
end

-- What the notice's "See it" does (CommunityApp sets it; requiring the phone here would be a loop).
function AchievementController.setOpener(open: (id: string?) -> (), can: () -> boolean)
	openMedal, canOpen = open, can
end

-- Called each time the server sends a new state (the Community app redraws), or a medal is new.
function AchievementController.onChanged(listener: () -> ())
	table.insert(listeners, listener)
end

local function changed()
	for _, listener in listeners do
		task.spawn(listener)
	end
end

local function setState(v: any)
	if type(v) ~= "table" or type(v.owned) ~= "table" or type(v.stats) ~= "table" then
		return
	end
	state = {
		loaded = v.loaded == true,
		owned = v.owned,
		stats = v.stats,
		card = if type(v.card) == "table" then v.card else nil,
	}
	changed()
end

-- Saves the medals picked for the player's card (up to three). The server answers with the list it
-- kept. Yields; false if it didn't save.
function AchievementController.setCard(ids: { string }): boolean
	local ok, kept = pcall(function()
		return Net.func("SetCardMedals"):InvokeServer(ids)
	end)
	if not ok or type(kept) ~= "table" then
		return false
	end
	state.card = kept
	changed()
	return true
end

type Notice = {
	achievement: Achievements.Achievement,
	title: string,
	name: string,
	sub: string,
	sound: boolean,
	opens: string?, -- the medal "See it" opens; nil: the Achievements tab
}

function AchievementController.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Achievements"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 5
	gui.Parent = player:WaitForChild("PlayerGui")

	-- The card: placed under the HUD's top-left column each time it shows.
	local card = Instance.new("Frame")
	card.Name = "Unlocked"
	card.Position = UDim2.fromOffset(16, 220)
	card.Size = UDim2.fromOffset(0, 66)
	card.AutomaticSize = Enum.AutomaticSize.X
	card.BackgroundColor3 = C.Navy
	card.BackgroundTransparency = 0.06
	card.Visible = false
	card.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 16)
	corner.Parent = card
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 2
	stroke.Parent = card
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.BackgroundTransparency = 1
	content.Size = UDim2.fromScale(0, 1)
	content.AutomaticSize = Enum.AutomaticSize.X
	content.Parent = card
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 18)
	pad.Parent = content
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	row.Padding = UDim.new(0, 10)
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = content
	local medalSlot = Instance.new("Frame")
	medalSlot.Name = "MedalSlot"
	medalSlot.LayoutOrder = 1
	medalSlot.BackgroundTransparency = 1
	medalSlot.Size = UDim2.fromOffset(40, 50)
	medalSlot.Parent = content
	local words = Instance.new("Frame")
	words.Name = "Words"
	words.LayoutOrder = 2
	words.BackgroundTransparency = 1
	words.Size = UDim2.fromOffset(0, 52)
	words.AutomaticSize = Enum.AutomaticSize.X
	words.Parent = content
	local wordList = Instance.new("UIListLayout")
	wordList.VerticalAlignment = Enum.VerticalAlignment.Center
	wordList.SortOrder = Enum.SortOrder.LayoutOrder
	wordList.Parent = words
	local function line(order: number, size: number, color: Color3, font: Enum.Font): TextLabel
		local l = Instance.new("TextLabel")
		l.LayoutOrder = order
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromOffset(0, size + 4)
		l.AutomaticSize = Enum.AutomaticSize.X
		l.Font = font
		l.TextSize = size
		l.TextColor3 = color
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.Parent = words
		return l
	end
	local title = line(1, 11, C.Gold, Theme.Fonts.Bold)
	local name = line(2, 17, C.White, Theme.Fonts.Heavy)
	local sub = line(3, 12, C.Muted, Theme.Fonts.Medium)
	-- "See it": the pill shows it, and the button over the whole card is easy to hit on a small phone.
	-- Both are there only while it can be used (Transportation's review: a button could swallow a
	-- driver's touches even when it does nothing).
	local see = Instance.new("TextLabel")
	see.Name = "SeeIt"
	see.LayoutOrder = 3
	see.BackgroundColor3 = C.White
	see.BackgroundTransparency = 0.88
	see.Size = UDim2.fromOffset(62, 32)
	see.Font = Theme.Fonts.Bold
	see.TextSize = 13
	see.TextColor3 = C.Gold
	see.Text = "See it ›"
	see.Parent = content
	local seeCorner = Instance.new("UICorner")
	seeCorner.CornerRadius = UDim.new(1, 0)
	seeCorner.Parent = see
	local tap = Instance.new("TextButton")
	tap.Name = "Tap"
	tap.Text = ""
	tap.BackgroundTransparency = 1
	tap.AutoButtonColor = false
	tap.Selectable = false -- (a gamepad's selection stays where it is)
	tap.Size = UDim2.fromScale(1, 1)
	tap.ZIndex = 10
	tap.Visible = false
	tap.Parent = card
	local scale = Instance.new("UIScale")
	scale.Parent = card

	local chime = Instance.new("Sound")
	chime.Name = "AchievementChime"
	chime.SoundId = Sounds.Achievement
	chime.Volume = 0.35
	chime.Parent = SoundService

	local queue: { Notice } = {}
	local showing = false
	local current: Notice? = nil -- the notice on screen
	local showNext: () -> ()

	-- Takes `n` down (once: its time is up, or it was tapped), then the next one.
	local function hide(n: Notice)
		if current ~= n then
			return
		end
		current = nil
		card.Visible = false
		tap.Visible = false
		task.delay(0.3, function()
			showing = false
			showNext()
		end)
	end
	local function openable(): boolean
		return openMedal ~= nil and canOpen ~= nil and canOpen()
	end
	local function offer()
		local can = current ~= nil and openable()
		tap.Visible = can
		see.Visible = can
		pad.PaddingRight = UDim.new(0, if can then 10 else 18)
	end
	tap.Activated:Connect(function()
		local n = current
		if n and openMedal and openable() then
			hide(n)
			openMedal(n.opens)
		end
	end)
	-- Where the notice goes, under the HUD's column (its last pill), and the HUD's size on this screen.
	local function spot(): (number, number, number)
		local camera = Workspace.CurrentCamera
		local view = if camera then camera.ViewportSize else Vector2.new(1280, 720)
		local size = math.clamp(math.min(view.X / 1280, view.Y / 720) * 1.1, 0.72, 1.15)
		local hud = player.PlayerGui:FindFirstChild("Hud")
		local column = hud and hud:FindFirstChild("TopLeft")
		if hud and hud:IsA("ScreenGui") and column and column:IsA("GuiObject") then
			gui.IgnoreGuiInset = hud.IgnoreGuiInset
			local pills: { Notices.Rect } = {}
			for _, child in column:GetChildren() do
				if child:IsA("GuiObject") and child.Visible then
					local at, across = child.AbsolutePosition, child.AbsoluteSize
					table.insert(pills, { x = at.X, y = at.Y, w = across.X, h = across.Y })
				end
			end
			local drive = player.PlayerGui:FindFirstChild("DriveControls")
			local touch = drive and (drive :: any).Enabled and drive:FindFirstChild("Touch")
			local steer = touch and (touch :: any).Visible and touch:FindFirstChild("Steer")
			local x, y = Notices.medalSpot(
				column.AbsolutePosition.X,
				column.AbsolutePosition.Y,
				pills,
				card.Size.Y.Offset * size,
				if steer then (steer :: any).AbsolutePosition.Y else nil
			)
			return size, x, y
		end
		return size, card.Position.X.Offset, card.Position.Y.Offset
	end
	local function place(): number
		local size, x, y = spot()
		card.Position = UDim2.fromOffset(x, y)
		return size
	end
	-- they got in, or on the bike, while it was up (or out again)
	for _, attribute in { "DrivingRole", "Riding" } do
		player:GetAttributeChangedSignal(attribute):Connect(function()
			offer()
			task.delay(0.2, function() -- (once the driving controls are there, or gone)
				if current then
					place()
				end
			end)
		end)
	end

	-- (Milestone 7B) While the full-screen phone is up a notice would show behind it, so it waits.
	-- The phone's ScreenGui says so (requiring PhoneController here would be a require loop). It waits
	-- too while the buttons beside a small sideways phone ("Bigger phone") are where it goes.
	local function phoneInTheWay(): boolean
		local phone = player.PlayerGui:FindFirstChild("Phone")
		if not phone or phone:GetAttribute("FullScreen") == true then
			return phone ~= nil
		end
		local chips = phone:FindFirstChild("PhoneChips")
		if not chips or not (chips :: any).Visible then
			return false
		end
		local size, x, y = spot()
		local notice = { x = x, y = y, w = WIDEST * size, h = card.Size.Y.Offset * size }
		for _, chip in chips:GetChildren() do
			if chip:IsA("GuiButton") then
				local at, across = chip.AbsolutePosition, chip.AbsoluteSize
				if Notices.meets(notice, { x = at.X, y = at.Y, w = across.X, h = across.Y }) then
					return true
				end
			end
		end
		return false
	end

	showNext = function()
		if showing then
			return
		end
		if #queue > 0 and phoneInTheWay() then
			task.delay(1, showNext)
			return
		end
		local n = table.remove(queue, 1)
		if not n then
			return
		end
		showing = true
		for _, child in medalSlot:GetChildren() do
			child:Destroy()
		end
		local medal = Medal.new(medalSlot, n.achievement, 40, false)
		medal.Position = UDim2.fromOffset(0, 0)
		local style = Achievements.RARITIES[n.achievement.rarity]
		stroke.Color = Color3.fromRGB(style.rim[1], style.rim[2], style.rim[3])
		title.Text = n.title
		name.Text = n.name
		sub.Text = n.sub
		current = n
		offer()
		local size = place()
		scale.Scale = size * 0.85
		card.Visible = true
		TweenService
			:Create(
				scale,
				TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Scale = size }
			)
			:Play()
		if n.sound and chime.SoundId ~= "" then
			chime:Play()
		end
		task.delay(SHOW_SECONDS, hide, n)
	end

	local function sorted(ids: any): { Achievements.Achievement }
		local list = {}
		if type(ids) == "table" then
			for _, id in ids do
				local a = Achievements.byId[id]
				if a then
					table.insert(list, a)
				end
			end
		end
		return list
	end

	Net.event("AchievementUpdate").OnClientEvent:Connect(function(kind: any, arg: any)
		if kind == "State" then
			setState(arg)
		elseif kind == "Unlocked" then
			local list = sorted(arg)
			if #list == 0 then
				return
			end
			for _, a in list do
				unseen[a.id] = true
			end
			changed()
			-- After the run's own card has had a moment.
			task.delay(1.5, function()
				for _, a in list do
					local style = Achievements.RARITIES[a.rarity]
					table.insert(queue, {
						achievement = a,
						title = "NEW ACHIEVEMENT",
						name = a.name,
						sub = `{style.name}  ·  {a.group}`,
						sound = true,
						opens = a.id,
					})
				end
				showNext()
			end)
		elseif kind == "Backfilled" then
			local list = sorted(arg)
			if #list == 0 then
				return
			end
			for _, a in list do
				unseen[a.id] = true
			end
			changed()
			-- One card for all of them, showing the best medal.
			local best = list[1]
			local names = {}
			for _, a in list do
				table.insert(names, a.name)
				if RARITY_RANK[a.rarity] >= RARITY_RANK[best.rarity] then
					best = a
				end
			end
			task.delay(3, function()
				table.insert(queue, {
					achievement = best,
					title = "ACHIEVEMENTS",
					name = AchievementLogic.backfillText(names),
					sub = "See your collection in the Community app",
					sound = false,
				})
				showNext()
			end)
		end
	end)
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.func("GetAchievements"):InvokeServer()
		end)
		if ok and not state.loaded then
			setState(result)
		end
	end)
end

return AchievementController
