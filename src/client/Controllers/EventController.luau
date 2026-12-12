--!strict
-- Community events on screen (Milestone 5A.1; the server's EventService decides everything):
--   * a reminder before an event, if the player has reminders on;
--   * while one gathers: a banner with the countdown, and a circle where to stand;
--   * taking part: the banner says how far along you are, with a Leave button (no penalty), and a
--     ring and a light column mark the next checkpoint;
--   * a confirmed completion: the rewards.
-- Everything drawn here is only on this player's screen. Nothing shows during a job. The phone's
-- Community app (Milestone 5A.4) will show the schedule and Fitness.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)

local player = Players.LocalPlayer
local C = Theme.Colors

local EventController = {}

local views: { { [string]: any } } = {}
local onJob = false
local flash: { text: string, untilAt: number }? = nil
local shownLeft: { [string]: boolean } = {} -- runs whose "you left" message has shown

local function clock(seconds: number): string
	seconds = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- A flat ring of short glowing pieces on the ground (cheap on phones: no meshes, no shadows).
local function ring(parent: Instance, radius: number, pieces: number, color: Color3): Model
	local model = Instance.new("Model")
	model.Name = "Ring"
	local length = 2 * math.pi * radius / pieces * 0.6
	for i = 1, pieces do
		local a = (i / pieces) * 2 * math.pi
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Material = Enum.Material.Neon
		p.Color = color
		p.Transparency = 0.25
		p.Size = Vector3.new(length, 0.12, 0.5)
		p.CFrame = CFrame.new(math.cos(a) * radius, 0, math.sin(a) * radius)
			* CFrame.Angles(0, -a + math.pi / 2, 0)
		p.Parent = model
	end
	model.Parent = parent
	return model
end

local function place(model: Model, x: number, y: number, z: number, centerOffset: CFrame?)
	local base = CFrame.new(x, y + 0.08, z)
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then
			local rel = p:GetAttribute("Rel") :: CFrame?
			if not rel then
				rel = p.CFrame
				p:SetAttribute("Rel", rel)
			end
			p.CFrame = base * (centerOffset or CFrame.identity) * (rel :: CFrame)
		end
	end
end

function EventController.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Events"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.DisplayOrder = 4

	-- The banner: top-center, below the HUD's toast.
	local banner = Instance.new("Frame")
	banner.Name = "Banner"
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.Position = UDim2.new(0.5, 0, 0, 60)
	banner.Size = UDim2.fromOffset(0, 44)
	banner.AutomaticSize = Enum.AutomaticSize.X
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
	label.Size = UDim2.fromOffset(0, 44)
	label.AutomaticSize = Enum.AutomaticSize.X
	label.Font = Theme.Fonts.Bold
	label.TextSize = 16
	label.TextColor3 = C.White
	label.RichText = true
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
	gui.Parent = player:WaitForChild("PlayerGui")

	-- Markers in the world (this player's screen only).
	local folder = Instance.new("Folder")
	folder.Name = "EventMarkers"
	folder.Parent = Workspace
	local meetingRing: Model? = nil
	local checkpoint: Model? = nil

	local function setMeetingRing(view: { [string]: any }?)
		if view then
			local m = view.meeting
			if not meetingRing then
				meetingRing = ring(folder, m.radius, 36, C.Emerald)
			end
			place(meetingRing :: Model, m.x, m.y, m.z)
		elseif meetingRing then
			meetingRing:Destroy()
			meetingRing = nil
		end
	end

	local function setCheckpoint(spot: { [string]: any }?)
		if spot then
			if not checkpoint then
				local model = ring(folder, 5, 16, C.Gold)
				local column = Instance.new("Part")
				column.Name = "Column"
				column.Shape = Enum.PartType.Cylinder
				column.Anchored, column.CanCollide, column.CanQuery, column.CanTouch, column.CastShadow =
					true, false, false, false, false
				column.Material = Enum.Material.Neon
				column.Color = C.Gold
				column.Transparency = 0.55
				column.Size = Vector3.new(24, 1.2, 1.2)
				column.CFrame = CFrame.new(0, 12, 0) * CFrame.Angles(0, 0, math.pi / 2)
				column.Parent = model
				checkpoint = model
			end
			place(checkpoint :: Model, spot.x, spot.y, spot.z)
		elseif checkpoint then
			checkpoint:Destroy()
			checkpoint = nil
		end
	end

	local leaveId: string? = nil
	leave.Activated:Connect(function()
		if leaveId then
			Net.event("EventAction"):FireServer("Leave", leaveId)
		end
	end)

	-- What to show now, from the latest views and the clock.
	local function render()
		local t = Workspace:GetServerTimeNow()
		local text: string? = nil
		local showLeave = false
		local ringView, nextSpot = nil, nil
		leaveId = nil
		for _, v in views do
			local me = v.me
			if me and me.status == "Running" then
				text =
					`🏃 {v.name}  ·  checkpoint {me.done + 1} of {me.total}  ·  {clock(v.endsAt - t)} left`
				showLeave, leaveId, nextSpot = true, v.id, me.next
				break
			elseif me and me.status == "Gathered" and v.phase == "Gathering" then
				text = `✅ You're in!  The run starts in {clock(v.activeAt - t)}. Stay in the circle.`
				showLeave, leaveId, ringView = true, v.id, v
				break
			elseif v.phase == "Gathering" and v.canJoin and not onJob then
				text = `🏃 {v.name} is gathering at {v.meeting.name}  ·  {clock(v.activeAt - t)}`
				ringView = v
			end
		end
		if not text and flash and t < flash.untilAt then
			text = flash.text
		end
		setMeetingRing(ringView)
		setCheckpoint(nextSpot)
		banner.Visible = text ~= nil and not onJob
		label.Text = text or ""
		leave.Visible = showLeave
	end

	local function setViews(v: any)
		if type(v) == "table" then
			views = v
			for _, view in views do
				local me = view.me
				local runKey = `{view.id}:{view.start}`
				if me and me.status == "Left" and me.note and not shownLeft[runKey] then
					shownLeft[runKey] = true
					flash = {
						text = `{me.note}  ·  you're out of the {view.name}. No penalty.`,
						untilAt = Workspace:GetServerTimeNow() + 5,
					}
				end
			end
		end
		render()
	end

	Net.event("EventUpdate").OnClientEvent:Connect(function(kind: any, arg: any)
		if kind == "Reminder" then
			for _, v in views do
				if v.id == arg then
					flash = {
						text = `⏰ {v.name} starts in {clock(v.start - Workspace:GetServerTimeNow())} at {v.meeting.name}`,
						untilAt = Workspace:GetServerTimeNow() + 8,
					}
				end
			end
			render()
		elseif kind == "Reward" and type(arg) == "table" then
			local parts = {}
			if (arg.fitnessXp or 0) > 0 then
				table.insert(parts, `+{arg.fitnessXp} Fitness XP`)
			end
			if (arg.playerXp or 0) > 0 then
				table.insert(parts, `+{arg.playerXp} XP`)
			end
			if arg.leveledUp then
				table.insert(parts, `Level {arg.level}!`)
			end
			flash = {
				text = `🏅 {arg.name} complete!  {table.concat(parts, "  ·  ")}`,
				untilAt = Workspace:GetServerTimeNow() + 8,
			}
			render()
		else
			setViews(kind)
		end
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
	-- The countdowns tick on their own.
	task.spawn(function()
		while true do
			task.wait(0.5)
			render()
		end
	end)
end

return EventController
