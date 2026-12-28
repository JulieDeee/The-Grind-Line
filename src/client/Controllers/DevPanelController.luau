-- Studio-only test buttons (bottom-left). Never shown in a live game, and the server ignores
-- these requests outside Studio anyway (see DevService).
--   * Ring a chosen job type (◀ ▶ to pick), or ring the next normal call.
--   * Set the level and stars, to test the gates.
--   * Finish the job at 85% / 95% / 100% quality, to test tips; Quit (−1 ★), Cancel (no penalty)
--     and a disconnect's cleanup (no penalty).
--   * Who can call me now, and which properties are reserved (shown here and in the output).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Events = require(ReplicatedStorage.Shared.Config.Events)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)

local C = Theme.Colors
local player = Players.LocalPlayer

local DevPanelController = {}

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

function DevPanelController.Start()
	if not RunService:IsStudio() then
		return
	end

	local remote = Net.event("DevAction")

	local jobIds = {}
	for id in Jobs do
		table.insert(jobIds, id)
	end
	table.sort(jobIds, function(a, b)
		return Jobs[a].order < Jobs[b].order
	end)
	local chosen = 1

	local gui = Instance.new("ScreenGui")
	gui.Name = "DevPanel"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 100

	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0, 1)
	frame.Position = UDim2.new(0, 16, 1, -16)
	frame.Size = UDim2.fromOffset(270, 0)
	frame.AutomaticSize = Enum.AutomaticSize.Y
	frame.BackgroundColor3 = C.Navy
	frame.BackgroundTransparency = 0.2
	frame.Parent = gui
	corner(frame, 10)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
	pad.Parent = frame
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 5)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = frame

	local order = 0
	local function nextOrder(): number
		order += 1
		return order
	end

	local title = Instance.new("TextButton")
	title.LayoutOrder = nextOrder()
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0, 16)
	title.Font = Theme.Fonts.Bold
	title.TextSize = 13
	title.TextColor3 = C.Gold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "DEV (Studio only)  ·  tap to hide"
	title.Parent = frame

	local body = Instance.new("Frame")
	body.LayoutOrder = nextOrder()
	body.BackgroundTransparency = 1
	body.Size = UDim2.fromScale(1, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.Parent = frame
	local bodyLayout = layout:Clone()
	bodyLayout.Parent = body
	local function show(open: boolean)
		body.Visible = open
		title.Text = if open then "DEV (Studio only)  ·  tap to hide" else "DEV  ·  tap to show"
		frame.Size = UDim2.fromOffset(if open then 270 else 140, 0)
	end
	title.Activated:Connect(function()
		show(not body.Visible)
	end)
	-- (Vehicle Gameplay, 2026-12-18) On a touch screen (the device emulator) it folds to a small tab at
	-- the left edge, clear of the thumbstick, the jump button and the driving controls; it opens with
	-- a tap. While the player drives it's off altogether, and back when they get out.
	local function fit()
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			frame.AnchorPoint = Vector2.new(0, 0.5)
			frame.Position = UDim2.new(0, 16, 0.5, 0)
			show(false)
		else
			frame.AnchorPoint = Vector2.new(0, 1)
			frame.Position = UDim2.new(0, 16, 1, -16)
		end
	end
	fit()
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(fit)
	-- (QA, 2026-12-28) Nor while the phone fills a touch screen: the folded tab lay over a ringing call's job
	-- name. It's back as the phone goes down. Opened, it stays: a tester wants it there.
	local phone: Instance? = nil
	local function onShown()
		local under = phone ~= nil
			and phone:GetAttribute("FullScreen") == true
			and UserInputService.PreferredInput == Enum.PreferredInput.Touch
			and not body.Visible
		gui.Enabled = player:GetAttribute("DrivingRole") ~= "Driver" and not under
	end
	player:GetAttributeChangedSignal("DrivingRole"):Connect(onShown)
	body:GetPropertyChangedSignal("Visible"):Connect(onShown)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(onShown)
	task.spawn(function()
		local up = player:WaitForChild("PlayerGui"):WaitForChild("Phone")
		up:GetAttributeChangedSignal("FullScreen"):Connect(onShown)
		phone = up
		onShown()
	end)

	-- A row of buttons sharing the width.
	local function row(buttons: { { text: string, color: Color3, onTap: () -> () } }): { TextButton }
		local r = Instance.new("Frame")
		r.LayoutOrder = nextOrder()
		r.BackgroundTransparency = 1
		r.Size = UDim2.new(1, 0, 0, 28)
		r.Parent = body
		local rl = Instance.new("UIListLayout")
		rl.FillDirection = Enum.FillDirection.Horizontal
		rl.Padding = UDim.new(0, 4)
		rl.SortOrder = Enum.SortOrder.LayoutOrder
		rl.Parent = r
		local made = {}
		local n = #buttons
		for i, def in buttons do
			local b = Instance.new("TextButton")
			b.LayoutOrder = i
			b.Size = UDim2.new(1 / n, -4 * (n - 1) / n, 1, 0)
			b.BackgroundColor3 = def.color
			b.Font = Theme.Fonts.Bold
			b.TextSize = 13
			b.TextColor3 = C.White
			b.Text = def.text
			b.AutoButtonColor = true
			corner(b, 7)
			b.Activated:Connect(def.onTap)
			b.Parent = r
			table.insert(made, b)
		end
		return made
	end
	local function send(action: string, arg: any?)
		return function()
			remote:FireServer(action, arg)
		end
	end
	local function attr(name: string): number
		return tonumber(player:GetAttribute(name)) or 0
	end

	-- Job picker and ring
	local jobRow = row({
		{
			text = "◀",
			color = C.Navy3,
			onTap = function() end,
		},
		{ text = "", color = C.Navy3, onTap = function() end },
		{ text = "▶", color = C.Navy3, onTap = function() end },
	})
	jobRow[1].Size = UDim2.new(0, 30, 1, 0)
	jobRow[3].Size = UDim2.new(0, 30, 1, 0)
	jobRow[2].Size = UDim2.new(1, -68, 1, 0)
	local function showJob()
		local def = Jobs[jobIds[chosen]]
		jobRow[2].Text = `{def.displayName}  (L{def.unlockLevel})`
	end
	jobRow[1].Activated:Connect(function()
		chosen = (chosen - 2) % #jobIds + 1
		showJob()
	end)
	jobRow[3].Activated:Connect(function()
		chosen = chosen % #jobIds + 1
		showJob()
	end)
	showJob()
	row({
		{
			text = "Ring this job",
			color = C.Emerald,
			onTap = function()
				remote:FireServer("RingJob", jobIds[chosen])
			end,
		},
		{ text = "Ring next call", color = C.Navy3, onTap = send("RingNow") },
	})

	-- Level and stars
	row({
		{
			text = "Level −",
			color = C.Navy3,
			onTap = function()
				remote:FireServer("SetLevel", attr("Level") - 1)
			end,
		},
		{
			text = "Level +",
			color = C.Navy3,
			onTap = function()
				remote:FireServer("SetLevel", attr("Level") + 1)
			end,
		},
		{
			text = "★ −",
			color = C.Navy3,
			onTap = function()
				remote:FireServer("SetStars", attr("Stars") - 1)
			end,
		},
		{
			text = "★ +",
			color = C.Navy3,
			onTap = function()
				remote:FireServer("SetStars", attr("Stars") + 1)
			end,
		},
	})

	-- Fitness (Milestone 5A.3): a level at a time, or 100 Fitness XP (one run's worth)
	row({
		{
			text = "Fit −",
			color = C.Navy3,
			onTap = function()
				remote:FireServer("SetFitnessLevel", math.max(1, attr("FitnessLevel")) - 1)
			end,
		},
		{
			text = "Fit +",
			color = C.Navy3,
			onTap = function()
				remote:FireServer("SetFitnessLevel", math.max(1, attr("FitnessLevel")) + 1)
			end,
		},
		{
			text = "+100 FXP",
			color = C.Navy3,
			onTap = function()
				remote:FireServer("SetFitnessXp", attr("FitnessXP") + 100)
			end,
		},
	})

	-- Finishing at a set quality
	row({
		{ text = "Finish 85%", color = C.Emerald, onTap = send("FinishJob", 0.85) },
		{ text = "95%", color = C.Emerald, onTap = send("FinishJob", 0.95) },
		{ text = "100%", color = C.Emerald, onTap = send("FinishJob", 1) },
	})
	row({
		{ text = "Quit (−1 ★)", color = C.Danger, onTap = send("Quit") },
		{ text = "Cancel", color = C.Navy3, onTap = send("Cancel") },
		{ text = "Disconnect", color = C.Navy3, onTap = send("Disconnect") },
	})
	-- Community events (Milestone 5A): no waiting for the hour. (12ad) Pick the club and the
	-- route first ("next" = the run's own turn).
	local clubChoices: { { id: string, route: number?, label: string } } = {}
	for _, event in Events.LIST do
		if event.routes then
			local short = string.gsub(event.displayName, " Running Club", "")
			table.insert(clubChoices, { id = event.id, route = nil, label = `{short} · next route` })
			for i, r in event.routes do
				table.insert(clubChoices, { id = event.id, route = i, label = `{short} · {i}. {r.name}` })
			end
		end
	end
	local clubChosen = 1
	local clubRow = row({
		{ text = "◀", color = C.Navy3, onTap = function() end },
		{ text = "", color = C.Navy3, onTap = function() end },
		{ text = "▶", color = C.Navy3, onTap = function() end },
	})
	clubRow[1].Size = UDim2.new(0, 30, 1, 0)
	clubRow[3].Size = UDim2.new(0, 30, 1, 0)
	clubRow[2].Size = UDim2.new(1, -68, 1, 0)
	clubRow[2].TextScaled = true
	local function showClub()
		clubRow[2].Text = clubChoices[clubChosen].label
	end
	clubRow[1].Activated:Connect(function()
		clubChosen = (clubChosen - 2) % #clubChoices + 1
		showClub()
	end)
	clubRow[3].Activated:Connect(function()
		clubChosen = clubChosen % #clubChoices + 1
		showClub()
	end)
	showClub()
	local function startClub(mode: string)
		return function()
			local c = clubChoices[clubChosen]
			remote:FireServer("StartEvent", { c.id, mode, c.route })
		end
	end
	row({
		{ text = "Run Club now", color = C.EmeraldDark, onTap = startClub("now") },
		{ text = "Start run", color = C.EmeraldDark, onTap = startClub("run") },
		{ text = "In 5 min", color = C.EmeraldDark, onTap = startClub("soon") },
	})
	row({
		{ text = "Who can call?", color = C.Navy3, onTap = send("Offers") },
		{ text = "Reset my data", color = C.Navy3, onTap = send("Reset") },
		-- (Level 11) Studio plays on a copy of the real save; this copies it again next play
		{ text = "Fresh copy", color = C.Navy3, onTap = send("RecopySave") },
	})

	local reportLabel = Instance.new("TextLabel")
	reportLabel.LayoutOrder = nextOrder()
	reportLabel.BackgroundTransparency = 1
	reportLabel.Size = UDim2.fromScale(1, 0)
	reportLabel.AutomaticSize = Enum.AutomaticSize.Y
	reportLabel.Font = Theme.Fonts.Medium
	reportLabel.TextSize = 12
	reportLabel.TextColor3 = C.OffWhite
	reportLabel.TextXAlignment = Enum.TextXAlignment.Left
	reportLabel.TextWrapped = true
	reportLabel.Text = ""
	reportLabel.Visible = false
	reportLabel.Parent = body
	Net.event("DevReport").OnClientEvent:Connect(function(text: unknown)
		if type(text) == "string" then
			reportLabel.Text = text
			reportLabel.Visible = true
		end
	end)

	gui.Parent = player:WaitForChild("PlayerGui")
end

return DevPanelController
