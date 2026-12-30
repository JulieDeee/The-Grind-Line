-- (Level 15, off) The card after a finished row (Department 12; docs/gameplay/ROWING_PLAN.md section 6): the course and
-- its time, Fitness XP, XP and rowing points, a new level, and what the row opened. It looks as the run's own card
-- does (EventController). Its words are Util/RowingCard's; the figures are RowingService's ("Reward").

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Rowing = require(ReplicatedStorage.Shared.Config.Rowing)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local RowingCard = require(ReplicatedStorage.Shared.Util.RowingCard)

local player = Players.LocalPlayer
local C = Theme.Colors

local RowFinishController = {}

local SECONDS = 12 -- how long it stays, as the run's
local WIDTH = 300

local function make(class: string, props: { [string]: any }, children: { Instance }?): any
	local inst = Instance.new(class)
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

local function corner(radius: UDim): UICorner
	return make("UICorner", { CornerRadius = radius })
end

-- A server time on the player's own clock: "4:00".
local function clock(at: number): string
	local t = os.date("*t", math.floor(at + 0.5))
	return Format.clock(t.hour * 60 + t.min)
end

-- Confetti from the player for a moment, as after a run.
local function confetti()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return
	end
	local a = make("Attachment", { Position = Vector3.new(0, 2.5, 0), Parent = root })
	local e = make("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/sparkles_main.dds",
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C.Gold),
			ColorSequenceKeypoint.new(0.5, C.Emerald),
			ColorSequenceKeypoint.new(1, C.White),
		}),
		Size = NumberSequence.new(0.35, 0.15),
		Lifetime = NumberRange.new(1.2, 2),
		Speed = NumberRange.new(10, 18),
		SpreadAngle = Vector2.new(40, 40),
		Acceleration = Vector3.new(0, -22, 0),
		Drag = 1.5,
		RotSpeed = NumberRange.new(-200, 200),
		Rate = 0,
		LightEmission = 0.4,
		Parent = a,
	})
	e:Emit(70)
	task.delay(3, function()
		a:Destroy()
	end)
end

function RowFinishController.Start()
	if not Rowing.open() then
		return
	end
	local gui = make("ScreenGui", { Name = "RowFinish", ResetOnSpawn = false, DisplayOrder = 4 })
	local scale = make("UIScale", { Scale = 1 })
	local list = make("UIListLayout", {
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	local card = make("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.42),
		Size = UDim2.fromOffset(WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.Navy,
		BackgroundTransparency = 0.05,
		Visible = false,
		Parent = gui,
	}, {
		scale,
		list,
		corner(Theme.CornerCard),
		make("UIStroke", { Color = C.Gold, Thickness = 2 }),
		make("UIPadding", {
			PaddingTop = UDim.new(0, 16),
			PaddingBottom = UDim.new(0, 14),
			PaddingLeft = UDim.new(0, 18),
			PaddingRight = UDim.new(0, 18),
		}),
	})
	local function line(name: string, order: number, size: number, color: Color3, bold: boolean): TextLabel
		return make("TextLabel", {
			Name = name,
			LayoutOrder = order,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, size + 6),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = if bold then Theme.Fonts.Bold else Theme.Fonts.Medium,
			TextSize = size,
			TextColor3 = color,
			TextWrapped = true,
			Text = "",
			Parent = card,
		})
	end
	local title = line("Title", 1, 24, C.Gold, true)
	local name = line("Course", 2, 14, C.OffWhite, false)
	local xp = line("Xp", 3, 20, C.White, true)
	-- the points: what this row gave, all of them, and the bar toward what they're for
	local points = make("Frame", {
		Name = "Points",
		LayoutOrder = 4,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 34),
		Parent = card,
	})
	local function half(which: string, x: number, wide: number, color: Color3): TextLabel
		return make("TextLabel", {
			Name = which,
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(x, 0),
			Position = UDim2.fromScale(x, 0),
			Size = UDim2.new(wide, 0, 0, 20),
			Font = Theme.Fonts.Bold,
			TextSize = 14,
			TextColor3 = color,
			TextXAlignment = if x == 0 then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right,
			Text = "",
			Parent = points,
		})
	end
	local gave = half("Gave", 0, 0.62, C.Gold)
	local total = half("Total", 1, 0.38, C.OffWhite)
	local fill = make("Frame", {
		Name = "Fill",
		BackgroundColor3 = C.Gold,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(0, 1),
	}, { corner(Theme.CornerPill) })
	make("Frame", {
		Name = "Bar",
		Position = UDim2.fromOffset(0, 24),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = C.Navy3,
		BorderSizePixel = 0,
		Parent = points,
	}, { corner(Theme.CornerPill), fill })
	local news = line("News", 5, 18, C.Emerald, true)
	local notes = line("Notes", 6, 14, C.OffWhite, false)
	local done = make("TextButton", {
		Name = "Done",
		LayoutOrder = 7,
		Size = UDim2.fromOffset(150, 44),
		BackgroundColor3 = C.EmeraldDark,
		Font = Theme.Fonts.Bold,
		TextSize = 17,
		TextColor3 = C.White,
		Text = "",
		Parent = card,
	}, { corner(Theme.CornerPill) })
	gui.Parent = player:WaitForChild("PlayerGui")

	local function fit()
		local tall = list.AbsoluteContentSize.Y / scale.Scale + 30 -- (its padding)
		local y, s = RowingCard.place(gui.AbsoluteSize.Y, tall)
		scale.Scale = s
		card.Position = UDim2.new(0.5, 0, 0, y)
	end
	list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local token = 0
	local function hide()
		token += 1
		card.Visible = false
	end
	done.Activated:Connect(hide)

	Net.event("RowingUpdate").OnClientEvent:Connect(function(kind: any, arg: any)
		if type(arg) ~= "table" then
			return
		elseif kind == "State" and arg.rowing then
			hide() -- (off on the next one)
		elseif kind == "Reward" then
			local f = RowingCard.finish(arg, clock)
			title.Text, name.Text, done.Text = f.title, f.name, f.button
			xp.Text, xp.Visible = f.xp or "", f.xp ~= nil
			gave.Text, total.Text = f.points, f.total
			fill.Size = UDim2.fromScale(f.fraction, 1)
			news.Text, news.Visible = table.concat(f.news, "\n"), #f.news > 0
			notes.Text, notes.Visible = table.concat(f.notes, "\n"), #f.notes > 0
			token += 1
			local mine = token
			card.Visible = true
			fit()
			confetti()
			task.delay(SECONDS, function()
				if token == mine then
					card.Visible = false
				end
			end)
		end
	end)
end

return RowFinishController
