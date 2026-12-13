--!strict
-- Careers on the client (Milestone 9; docs/gameplay/MILESTONE_9_PLAN.md). CareerService sends
-- (all on CareerUpdate):
--   ("Toast", text)        a skill level-up, course progress and similar short news (the phone toast)
--   ("Desk", view)         a Community Center desk's sheet: the Training Center's courses or the
--                          Certification Office's certificates, and where the player stands
--   ("Certified", info)    a certificate was just issued
-- The sheet's buttons send CareerAction ("Enroll", id), ("Drop"), ("Certify", id), ("Close"); the
-- server checks everything (the player must be at the desk). Nothing here changes the save.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)

local C = Theme.Colors
local F = Theme.Fonts

-- The Community Center's colors (the Community Board's)
local FOREST = Color3.fromRGB(20, 83, 45)
local GOLD = Color3.fromRGB(176, 141, 66)
local CREAM = Color3.fromRGB(250, 244, 228)
local INK = C.Navy
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local LINE = Color3.fromRGB(226, 232, 240)
local MINT = Color3.fromRGB(220, 252, 231)
local AMBER_BG = Color3.fromRGB(254, 243, 199)
local AMBER_INK = Color3.fromRGB(146, 64, 14)
local TOUCH = 44
local WALK_AWAY = 18 -- studs from where the sheet opened before it closes by itself

local player = Players.LocalPlayer

local CareerController = {}

local ui: { [string]: any } = {}
local openedAt: Vector3? = nil

local phone: any = nil
local function toast(text: string)
	-- PhoneController requires a lot; loaded on first use
	if not phone then
		local ok, mod = pcall(function()
			return require(script.Parent.PhoneController) :: any
		end)
		phone = if ok then mod else nil
	end
	if phone and phone.Toast then
		phone.Toast(text)
	end
end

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

local function corner(r: number): UICorner
	return make("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function label(
	parent: Instance,
	order: number,
	text: string,
	size: number,
	color: Color3,
	font: Enum.Font
): TextLabel
	return make("TextLabel", {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Text = text,
		Font = font,
		TextSize = size,
		TextColor3 = color,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
end

local function button(
	parent: Instance,
	order: number,
	text: string,
	primary: boolean,
	onClick: () -> ()
): TextButton
	local b = make("TextButton", {
		Name = text,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = if primary then FOREST else C.White,
		Text = text,
		TextColor3 = if primary then CREAM else FOREST,
		Font = F.Bold,
		TextSize = 16,
		AutoButtonColor = true,
		Parent = parent,
	}, { corner(12) })
	if not primary then
		make("UIStroke", {
			Color = FOREST,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = b,
		})
	end
	b.Activated:Connect(onClick)
	return b
end

local function close(tell: boolean)
	if ui.gui then
		ui.gui.Enabled = false
	end
	openedAt = nil
	if tell then
		Net.event("CareerAction"):FireServer("Close")
	end
end

local function fit()
	if not ui.card or not ui.gui then
		return
	end
	-- the ScreenGui's own area (inside the top bar and safe insets), not the whole camera view,
	-- so on a phone the card never runs past the screen's edges
	local size = ui.gui.AbsoluteSize
	ui.card.Size = UDim2.fromOffset(math.min(440, size.X - 24), math.min(620, size.Y - 16))
end

local function build()
	local gui = make("ScreenGui", {
		Name = "CareerDesk",
		ResetOnSpawn = false,
		DisplayOrder = 45,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		Enabled = false,
		Parent = player:WaitForChild("PlayerGui"),
	})
	local card = make("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = CREAM,
		Parent = gui,
	}, { corner(18), make("UIStroke", { Color = GOLD, Thickness = 2 }) })
	-- the header: the center, the desk and a close button
	local head = make("Frame", {
		Name = "Head",
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundColor3 = FOREST,
		Parent = card,
	}, { corner(18) })
	make("Frame", { -- square off the header's lower corners
		Position = UDim2.new(0, 0, 1, -18),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundColor3 = FOREST,
		BorderSizePixel = 0,
		Parent = head,
	})
	ui.center = make("TextLabel", {
		Position = UDim2.fromOffset(16, 10),
		Size = UDim2.new(1, -76, 0, 16),
		BackgroundTransparency = 1,
		Font = F.Heavy,
		TextSize = 13,
		TextColor3 = GOLD,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = head,
	})
	ui.title = make("TextLabel", {
		Position = UDim2.fromOffset(16, 28),
		Size = UDim2.new(1, -76, 0, 26),
		BackgroundTransparency = 1,
		Font = F.Heavy,
		TextSize = 22,
		TextColor3 = CREAM,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = head,
	})
	local x = make("TextButton", {
		Name = "Close",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(TOUCH, TOUCH),
		BackgroundColor3 = CREAM,
		BackgroundTransparency = 0.85,
		Text = "X", -- (the game's font has no ✕)
		TextColor3 = CREAM,
		Font = F.Heavy,
		TextSize = 20,
		Parent = head,
	}, { corner(22) })
	x.Activated:Connect(function()
		close(true)
	end)
	ui.list = make("ScrollingFrame", {
		Name = "List",
		Position = UDim2.fromOffset(0, 64),
		Size = UDim2.new(1, 0, 1, -64),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = GOLD,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = card,
	}, {
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 14),
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 14),
		}),
		make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	ui.gui = gui
	ui.card = card
	fit()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
end

-- A card in the list.
local function box(order: number, bg: Color3?): Frame
	return make("Frame", {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = bg or C.White,
		Parent = ui.list,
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

local STATE_COLORS = {
	Done = { MINT, FOREST },
	Active = { AMBER_BG, AMBER_INK },
}

local function show(view: { [string]: any })
	if not ui.gui then
		build()
	end
	for _, child in ui.list:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	ui.center.Text = string.upper(tostring(view.center or ""))
	ui.title.Text = tostring(view.title or "")
	local training = view.kind == "Training"

	local intro = box(1, CREAM)
	make("UIStroke", { Color = LINE, Thickness = 1, Parent = intro })
	label(
		intro,
		1,
		if training
			then "Free courses for every professional skill. A course is supervised practice: your next "
				.. "assignments in that skill count when they're done well. Every other job stays open as usual."
			else "Certificates are permanent: no fee and no expiry. Bring the skill to level 5, finish its "
				.. "course and keep your recent work at 90% or better.",
		15,
		INK,
		F.Medium
	)

	-- the course in progress, with Drop
	if training and type(view.active) == "table" then
		local a = view.active
		local now = box(2, AMBER_BG)
		label(now, 1, "YOUR COURSE", 13, AMBER_INK, F.Heavy)
		label(now, 2, tostring(a.name), 18, INK, F.Heavy)
		label(now, 3, `{a.jobs} of {a.of} assignments done`, 15, INK_MUTED, F.Medium)
		button(now, 4, "Drop this course", false, function()
			Net.event("CareerAction"):FireServer("Drop")
		end)
	end

	for i, row in view.rows or {} do
		local holder = box(10 + i)
		local colors = STATE_COLORS[row.state]
		if colors then
			holder.BackgroundColor3 = colors[1]
			label(
				holder,
				0,
				if row.state == "Done"
					then (if training then "✓ TRAINED" else "✓ CERTIFIED")
					else "IN PROGRESS",
				13,
				colors[2],
				F.Heavy
			)
		end
		label(holder, 1, tostring(row.label), 17, INK, F.Bold)
		label(holder, 2, tostring(row.name), 14, INK_MUTED, F.Medium)
		if training then
			label(
				holder,
				3,
				tostring(row.text),
				15,
				if row.state == "Open" then FOREST else INK_MUTED,
				F.Medium
			)
			if row.state == "Open" then
				button(holder, 4, "Start course", true, function()
					Net.event("CareerAction"):FireServer("Enroll", row.id)
				end)
			end
		elseif row.state ~= "Done" then
			for j, check in row.checks or {} do
				label(
					holder,
					2 + j,
					`{if check.met then "✓" else "○"}  {check.text}`,
					15,
					if check.met then FOREST else INK_MUTED,
					if check.met then F.Bold else F.Medium
				)
			end
			if row.state == "Open" then
				button(holder, 10, "Get certified", true, function()
					Net.event("CareerAction"):FireServer("Certify", row.id)
				end)
			end
		end
	end

	ui.gui.Enabled = true
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	openedAt = if root then root.Position else nil
end

function CareerController.Start()
	Net.event("CareerUpdate").OnClientEvent:Connect(function(kind: unknown, data: unknown)
		if kind == "Toast" and type(data) == "string" then
			toast(data)
		elseif kind == "Desk" and type(data) == "table" then
			show(data :: any)
		elseif kind == "Certified" and type(data) == "table" then
			toast(`🎓 You're now a {tostring((data :: any).name)}`)
		end
	end)
	-- walking away closes the sheet
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.5 then
			return
		end
		elapsed = 0
		if openedAt and ui.gui and ui.gui.Enabled then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if not root or (root.Position - openedAt).Magnitude > WALK_AWAY then
				close(true)
			end
		end
	end)
end

return CareerController
