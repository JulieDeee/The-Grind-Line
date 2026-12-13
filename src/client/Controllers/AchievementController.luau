--!strict
-- Achievements on this player's screen (Milestone 5A.5; the server's AchievementService decides
-- everything):
--   * keeps the latest state (owned achievements, statistics) for the Community app
--     (AchievementController.getState, .onChanged);
--   * a newly earned achievement: a small card with its medal and name and a quiet chime, for a
--     few seconds, under the HUD's cash, level and stars (top left). It takes no input and stays
--     clear of the job card, the navigation, an event's banner and the run's own card, and it
--     waits its turn if several come at once;
--   * achievements credited on joining for past progress: one quiet card for all of them, no sound.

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

local player = Players.LocalPlayer
local C = Theme.Colors

local AchievementController = {}

export type State = {
	loaded: boolean,
	owned: { [string]: { at: number, backfilled: boolean } },
	stats: { [string]: number },
}

local state: State = { loaded = false, owned = {}, stats = {} }
local listeners: { () -> () } = {}

local SHOW_SECONDS = 4.5
local RARITY_RANK = { Bronze = 1, Silver = 2, Gold = 3, Elite = 4 }

function AchievementController.getState(): State
	return state
end

-- Called each time the server sends a new state (the Community app redraws).
function AchievementController.onChanged(listener: () -> ())
	table.insert(listeners, listener)
end

local function setState(v: any)
	if type(v) ~= "table" or type(v.owned) ~= "table" or type(v.stats) ~= "table" then
		return
	end
	state = { loaded = v.loaded == true, owned = v.owned, stats = v.stats }
	for _, listener in listeners do
		task.spawn(listener)
	end
end

type Notice = {
	achievement: Achievements.Achievement,
	title: string,
	name: string,
	sub: string,
	sound: boolean,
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
	card.Active = false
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
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 10), UDim.new(0, 18)
	pad.Parent = card
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	row.Padding = UDim.new(0, 10)
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = card
	local medalSlot = Instance.new("Frame")
	medalSlot.Name = "MedalSlot"
	medalSlot.LayoutOrder = 1
	medalSlot.BackgroundTransparency = 1
	medalSlot.Size = UDim2.fromOffset(40, 50)
	medalSlot.Parent = card
	local words = Instance.new("Frame")
	words.Name = "Words"
	words.LayoutOrder = 2
	words.BackgroundTransparency = 1
	words.Size = UDim2.fromOffset(0, 52)
	words.AutomaticSize = Enum.AutomaticSize.X
	words.Parent = card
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
	local scale = Instance.new("UIScale")
	scale.Parent = card

	local chime = Instance.new("Sound")
	chime.Name = "AchievementChime"
	chime.SoundId = Sounds.Achievement
	chime.Volume = 0.35
	chime.Parent = SoundService

	local queue: { Notice } = {}
	local showing = false

	-- (Milestone 7B) While the full-screen phone is up a notice would show behind it, so it waits.
	-- The phone's ScreenGui says so (requiring PhoneController here would be a require loop).
	local function phoneFullScreen(): boolean
		local phone = player.PlayerGui:FindFirstChild("Phone")
		return phone ~= nil and phone:GetAttribute("FullScreen") == true
	end

	local function showNext()
		if showing then
			return
		end
		if phoneFullScreen() and #queue > 0 then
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
		-- Under the HUD's column (its last pill), at the HUD's size on this screen.
		local hud = player.PlayerGui:FindFirstChild("Hud")
		local column = hud and hud:FindFirstChild("TopLeft")
		if hud and hud:IsA("ScreenGui") and column and column:IsA("GuiObject") then
			gui.IgnoreGuiInset = hud.IgnoreGuiInset
			local bottom = column.AbsolutePosition.Y
			for _, child in column:GetChildren() do
				if child:IsA("GuiObject") and child.Visible then
					bottom = math.max(bottom, child.AbsolutePosition.Y + child.AbsoluteSize.Y)
				end
			end
			card.Position = UDim2.fromOffset(column.AbsolutePosition.X, bottom + 12)
		end
		local camera = Workspace.CurrentCamera
		local view = if camera then camera.ViewportSize else Vector2.new(1280, 720)
		local size = math.clamp(math.min(view.X / 1280, view.Y / 720) * 1.1, 0.72, 1.15)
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
		task.delay(SHOW_SECONDS, function()
			card.Visible = false
			showing = false
			task.wait(0.3)
			showNext()
		end)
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
			-- After the run's own card has had a moment.
			task.delay(1.5, function()
				for _, a in list do
					local style = Achievements.RARITIES[a.rarity]
					table.insert(queue, {
						achievement = a,
						title = "ACHIEVEMENT UNLOCKED",
						name = a.name,
						sub = `{style.name}  ·  {a.group}`,
						sound = true,
					})
				end
				showNext()
			end)
		elseif kind == "Backfilled" then
			local list = sorted(arg)
			if #list == 0 then
				return
			end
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
