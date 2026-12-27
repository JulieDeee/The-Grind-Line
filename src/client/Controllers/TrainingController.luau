--!strict
-- (Level 14, Department 12) The courses taught at a place, on the player's screen: the T&L Academy's forklift
-- course is the first (Config/Training). The server sends each one as it stands (TrainingUpdate,
-- Util/TrainingRules.view):
--   * "Open": the player used its counter, and its card comes up: the stages, a tick for each one passed, and
--     one button, or why it can't start now. The button sends TrainingAction, and the server checks everything.
--   * "State": on joining, at each new level and after every change. It's kept for the Skills app
--     (TrainingController.views), and a card that's up is drawn again.
-- While a course is under way it's on the job card (HudController), which also shows the server's messages.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Format = require(ReplicatedStorage.Shared.Util.Format)
local Net = require(ReplicatedStorage.Shared.Net)
local Training = require(ReplicatedStorage.Shared.Config.Training)
local Theme = require(ReplicatedStorage.Shared.Theme)

local C = Theme.Colors
local F = Theme.Fonts

local INK = C.Navy
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local LINE = Color3.fromRGB(226, 232, 240)
local HELD_INK = Color3.fromRGB(6, 95, 70)
local TOUCH = 44
-- The card's sizes: on a phone held sideways it's wider and tighter, so the three stages and the button all
-- show at once.
local SHORT = 400 -- a screen this short, in points
type Sizes = { widest: number, head: number, foot: number, edge: number, gap: number }
local USUAL: Sizes = { widest = 460, head = 62, foot = 68, edge = 12, gap = 6 }
local TIGHT: Sizes = { widest = 640, head = 54, foot = 60, edge = 8, gap = 4 }
local WALK_AWAY = 18 -- studs from where the card opened before it closes by itself (the Center's desks' too)
local PRESS_AGAIN = 1 -- seconds before the button takes a second press, while the server answers

local player = Players.LocalPlayer

local TrainingController = {}

type View = { [string]: any } -- Util/TrainingRules.view
local views: { [string]: View } = {} -- each course as it stands, by its id
local changed: { () -> () } = {}

local ui: { [string]: any } = {}
local openedAt: Vector3? = nil

local function make(className: string, props: { [string]: any }, children: { Instance }?): any
	local inst = Instance.new(className)
	for k, v in props do
		if k ~= "Parent" then
			(inst :: any)[k] = v
		end
	end
	for _, child in children or {} do
		child.Parent = inst
	end
	inst.Parent = props.Parent
	return inst
end

local function corner(r: number): Instance
	return make("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function pad(x: number, y: number): Instance
	return make("UIPadding", {
		PaddingLeft = UDim.new(0, x),
		PaddingRight = UDim.new(0, x),
		PaddingTop = UDim.new(0, y),
		PaddingBottom = UDim.new(0, y),
	})
end

local function text(props: { [string]: any }): TextLabel
	local all: { [string]: any } = {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = F.Medium,
		TextSize = 14,
		TextColor3 = INK,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v in props do
		all[k] = v
	end
	return make("TextLabel", all)
end

local function rootPosition(): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if root then root.Position else nil
end

local function isOpen(): boolean
	return ui.gui ~= nil and ui.gui.Enabled
end

local function close()
	if ui.gui then
		ui.gui.Enabled = false
	end
	openedAt = nil
end

-- As tall as what's in it, and never past the screen: then the stages scroll between the title and the
-- button, which always show. (The ScreenGui's own area, inside the top bar and the safe insets.)
local function fit()
	if not ui.card then
		return
	end
	local screen: Vector2 = ui.gui.AbsoluteSize
	local at = if screen.Y < SHORT then TIGHT else USUAL
	ui.head.Size = UDim2.new(1, 0, 0, at.head)
	ui.place.Position = UDim2.fromOffset(16, at.head - 54 + 5)
	ui.title.Position = UDim2.fromOffset(16, at.head - 54 + 22)
	ui.list.Position = UDim2.fromOffset(0, at.head)
	ui.list.Size = UDim2.new(1, 0, 1, -(at.head + at.foot))
	ui.edge.PaddingTop, ui.edge.PaddingBottom = UDim.new(0, at.edge), UDim.new(0, at.edge)
	ui.layout.Padding = UDim.new(0, at.gap)
	ui.foot.Size = UDim2.new(1, 0, 0, at.foot)
	local tall = at.head + at.foot + ui.layout.AbsoluteContentSize.Y + 2 * at.edge
	ui.card.Size = UDim2.fromOffset(math.min(at.widest, screen.X - 24), math.min(tall, screen.Y - 16))
end

local function build()
	local gui = make("ScreenGui", {
		Name = "CourseCounter",
		ResetOnSpawn = false,
		DisplayOrder = 45, -- (with the Community Center's desks)
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		Enabled = false,
		Parent = player:WaitForChild("PlayerGui"),
	})
	local card = make("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = C.OffWhite,
		Active = true, -- a tap on the card is never one on the world behind it
		Parent = gui,
	}, { corner(18), make("UIStroke", { Color = C.Gold, Thickness = 2 }) })
	local head = make("Frame", {
		Name = "Head",
		BackgroundColor3 = C.Navy,
		Parent = card,
	}, { corner(18) })
	make("Frame", { -- square off the header's lower corners
		Position = UDim2.new(0, 0, 1, -18),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundColor3 = C.Navy,
		BorderSizePixel = 0,
		Parent = head,
	})
	ui.place = text({
		Name = "Place",
		Size = UDim2.new(1, -76, 0, 16),
		AutomaticSize = Enum.AutomaticSize.None,
		Font = F.Heavy,
		TextSize = 13,
		TextColor3 = C.Gold,
		Parent = head,
	})
	ui.title = text({
		Name = "Title",
		Size = UDim2.new(1, -76, 0, 26),
		AutomaticSize = Enum.AutomaticSize.None,
		Font = F.Heavy,
		TextSize = 22,
		TextColor3 = C.White,
		Parent = head,
	})
	local x = make("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(TOUCH, TOUCH),
		BackgroundColor3 = C.White,
		BackgroundTransparency = 0.85,
		Text = "X", -- (the game's font has no ✕)
		TextColor3 = C.White,
		Font = F.Heavy,
		TextSize = 20,
		Parent = head,
	}, { corner(22) })
	x.Activated:Connect(close)
	local layout = make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder })
	ui.edge = pad(12, 12)
	ui.list = make("ScrollingFrame", {
		Name = "Stages",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		ScrollBarImageColor3 = C.GoldDark,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = card,
	}, { ui.edge, layout })
	ui.foot = make("Frame", {
		Name = "Foot",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		BackgroundTransparency = 1,
		Parent = card,
	}, { pad(12, 8) }) -- (44 points for a finger, at its tightest)
	ui.gui, ui.card, ui.head, ui.layout = gui, card, head, layout
	fit()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
end

-- A stage: its number, or a tick once it's passed; its name and what the player does.
local function stageRow(
	order: number,
	number: number,
	stage: { name: string, about: string, passed: boolean }
)
	local row = make("Frame", {
		Name = `Stage{number}`,
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		Parent = ui.list,
	}, { corner(12), pad(10, 8), make("UIStroke", { Color = LINE, Thickness = 1 }) })
	make("TextLabel", {
		Name = "Mark",
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = if stage.passed then C.EmeraldDark else LINE,
		Text = if stage.passed then "✓" else tostring(number),
		TextColor3 = if stage.passed then C.White else INK,
		Font = F.Heavy,
		TextSize = 16,
		Parent = row,
	}, { corner(14) })
	local words = make("Frame", {
		Name = "Words",
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -38, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = row,
	}, { make("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }) })
	text({ Name = "Name", LayoutOrder = 1, Text = stage.name, Font = F.Bold, TextSize = 17, Parent = words })
	text({ Name = "About", LayoutOrder = 2, Text = stage.about, TextColor3 = INK_MUTED, Parent = words })
end

local function clear(holder: Instance)
	for _, child in holder:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function show(course: View)
	if not ui.gui then
		build()
	end
	clear(ui.list)
	clear(ui.foot)
	ui.place.Text = string.upper(course.center)
	ui.title.Text = course.name

	if course.state == "Held" then
		local day = Format.date(tonumber(course.earnedAt) or 0, true)
		local held = make("Frame", {
			Name = "Held",
			LayoutOrder = 1,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = C.EmeraldLight,
			Parent = ui.list,
		}, { corner(12), pad(12, 8), make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })
		text({
			LayoutOrder = 1,
			Text = `✓  {course.credential}`,
			TextColor3 = HELD_INK,
			Font = F.Heavy,
			TextSize = 17,
			Parent = held,
		})
		text({
			LayoutOrder = 2,
			Text = if day ~= "" then `Earned {day}. It's yours for good.` else "It's yours for good.",
			TextColor3 = HELD_INK,
			Parent = held,
		})
	else
		text({
			Name = "Intro",
			LayoutOrder = 1,
			Text = `Free, with no timer, and nobody fails. Pass every stage and you're a {course.credential}.`,
			TextColor3 = INK_MUTED,
			Parent = ui.list,
		})
	end
	for i, stage in course.stages do
		stageRow(1 + i, i, stage)
	end

	if course.button and not course.why then
		local leaving = course.running == true
		local go = make("TextButton", {
			Name = "Go",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = if leaving then C.Navy3 else C.EmeraldDark,
			Text = course.button,
			TextColor3 = C.White,
			Font = F.Heavy,
			TextSize = 18,
			Parent = ui.foot,
		}, { corner(14) })
		local pressed = -math.huge
		go.Activated:Connect(function()
			if os.clock() - pressed >= PRESS_AGAIN then
				pressed = os.clock()
				Net.event("TrainingAction"):FireServer(if leaving then "Leave" else "Start", course.id)
			end
		end)
	else
		-- why it can't start now, in the button's place and plainly not a button
		make("TextLabel", {
			Name = "Why",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = LINE,
			Text = course.why or "Closed for now",
			TextColor3 = INK_MUTED,
			Font = F.Bold,
			TextSize = 16,
			TextWrapped = true,
			Parent = ui.foot,
		}, { corner(14) })
	end

	ui.list.CanvasPosition = Vector2.zero
	fit()
	if not isOpen() then
		openedAt = rootPosition()
		ui.gui.Enabled = true
	end
end

-- Every course as it stands for this player, in Config/Training's order (Skills).
function TrainingController.views(): { View }
	local out = {}
	for _, course in Training.COURSES do
		table.insert(out, views[course.id])
	end
	return out
end

-- Runs callback after every change to one of them.
function TrainingController.onChange(callback: () -> ())
	table.insert(changed, callback)
end

function TrainingController.Start()
	Net.event("TrainingUpdate").OnClientEvent:Connect(function(why: unknown, view: unknown)
		if type(view) ~= "table" or type((view :: any).id) ~= "string" then
			return
		end
		local course = view :: View
		views[course.id] = course
		if why == "Open" then
			show(course)
		elseif isOpen() then
			if course.running then
				close() -- it has started: the job card has it now
			else
				show(course)
			end
		end
		for _, callback in changed do
			callback()
		end
	end)
	-- walking away closes it
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.5 then
			return
		end
		elapsed = 0
		if isOpen() then
			local at = rootPosition()
			if not at or not openedAt or (at - openedAt).Magnitude > WALK_AWAY then
				close()
			end
		end
	end)
end

return TrainingController
