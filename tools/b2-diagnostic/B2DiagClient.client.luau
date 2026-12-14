-- B2 diagnostic (TEST COPIES ONLY, never production): the phone half.
-- Watches your own character every frame and catches "pulls": moving against the way you're
-- steering, moving sideways to it, or moving with nothing steering. Each pull is saved with the
-- 2 seconds before it and everything until it ends:
--   * where your phone has you, and where the SERVER has you (B2DiagServer), and the gap
--   * the steering direction (MoveDirection) against the real movement, and the camera's facing
--   * corrections (snaps), frame time, ping, the server's frame rate
--   * touches on the screen (is a finger on the thumbstick side?) and solid parts nearby
--     streaming in or out
-- On screen: a small bar with the counts, a "Pulled!" button to mark one yourself, and "Log" to
-- show everything as text you can select and copy. Goes in StarterPlayerScripts of a test copy;
-- Rojo never syncs tools/, so it can't reach the live game.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

local SAMPLE = 0.1 -- seconds between saved snapshots
local BEFORE = 2 -- seconds kept before a pull
local AFTER = 1 -- seconds kept after a pull ends
local LONGEST = 10 -- seconds: a pull's record stops growing after this
local KEEP = 8 -- pulls kept (a log a phone can copy)
local NEAR = 150 -- studs: "nearby" for streaming

-- What the server last said (B2DiagServer).
local server = nil :: {
	at: number,
	pos: Vector3,
	vel: Vector3,
	move: Vector3,
	state: string,
	fps: number,
	worst: number,
}?
local stateEvent = ReplicatedStorage:WaitForChild("B2DiagState", 30)
if stateEvent then
	stateEvent.OnClientEvent:Connect(function(at, pos, vel, move, state, fps, worst)
		server = { at = at, pos = pos, vel = vel, move = move, state = state, fps = fps, worst = worst }
	end)
end

-- Touches: how many fingers are down, and is one on the thumbstick side (left 40%, lower half)?
local touches: { [InputObject]: boolean } = {}
local function thumbSide(input: InputObject): boolean
	local camera = Workspace.CurrentCamera
	local size = camera and camera.ViewportSize or Vector2.new(1, 1)
	return input.Position.X < size.X * 0.4 and input.Position.Y > size.Y * 0.5
end
UserInputService.TouchStarted:Connect(function(input)
	touches[input] = thumbSide(input)
end)
UserInputService.TouchEnded:Connect(function(input)
	touches[input] = nil
end)

-- Solid parts near you streaming out and in since the last snapshot.
local streamedOut, streamedIn = 0, 0
local function nearSolid(d: Instance): boolean
	if not d:IsA("BasePart") or not d.CanCollide then
		return false
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root or d:IsDescendantOf(character) then
		return false
	end
	return (d.Position - root.Position).Magnitude < NEAR
end
Workspace.DescendantRemoving:Connect(function(d)
	if nearSolid(d) then
		streamedOut += 1
	end
end)
Workspace.DescendantAdded:Connect(function(d)
	if nearSolid(d) then
		streamedIn += 1
	end
end)

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function f1(n: number): string
	return string.format("%.1f", n)
end
local function xz(v: Vector3): string
	return "(" .. f1(v.X) .. "," .. f1(v.Z) .. ")"
end

-- The on-screen bar.
local gui = Instance.new("ScreenGui")
gui.Name = "B2Diag"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000
gui.IgnoreGuiInset = false -- below Roblox's top bar
local bar = Instance.new("Frame")
bar.Size = UDim2.fromOffset(330, 30)
bar.Position = UDim2.new(0.5, -165, 0, 4)
bar.BackgroundColor3 = Color3.new(0, 0, 0)
bar.BackgroundTransparency = 0.35
bar.Parent = gui
local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -130, 1, 0)
label.Position = UDim2.fromOffset(6, 0)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.new(1, 1, 1)
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextSize = 13
label.Font = Enum.Font.GothamMedium
label.Text = "B2"
label.Parent = bar
local function button(text: string, x: number, color: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(58, 24)
	b.Position = UDim2.new(1, x, 0, 3)
	b.BackgroundColor3 = color
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextSize = 13
	b.Font = Enum.Font.GothamBold
	b.Text = text
	b.Parent = bar
	return b
end
local markButton = button("Pulled!", -126, Color3.fromRGB(200, 60, 60))
local logButton = button("Log", -64, Color3.fromRGB(60, 110, 200))
local logBox = Instance.new("TextBox")
logBox.Size = UDim2.new(0.9, 0, 0.75, 0)
logBox.Position = UDim2.new(0.05, 0, 0.12, 0)
logBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
logBox.TextColor3 = Color3.new(1, 1, 1)
logBox.TextSize = 11
logBox.Font = Enum.Font.Code
logBox.TextXAlignment = Enum.TextXAlignment.Left
logBox.TextYAlignment = Enum.TextYAlignment.Top
logBox.MultiLine = true
logBox.ClearTextOnFocus = false
logBox.TextWrapped = true
logBox.Visible = false
logBox.Parent = gui
gui.Parent = player:WaitForChild("PlayerGui")

-- Recording.
type Snap = string
local ring: { Snap } = {}
local incidents: { { title: string, lines: { Snap } } } = {}
local current: { title: string, lines: { Snap }, started: number, cleanSince: number? }? = nil
local pulls, marks, snaps = 0, 0, 0
local badTime = 0
local lastPos: Vector3? = nil
local sinceSample = 0
local worstFrame = 0
local flagSet: { [string]: boolean } = {} -- what happened since the last snapshot
local biggestSnap = 0
local started = os.clock()

local function snapshot(root: BasePart, humanoid: Humanoid, vel: Vector3, flags: string): Snap
	local camera = Workspace.CurrentCamera
	local look = camera and flat(camera.CFrame.LookVector) or Vector3.zero
	local move = flat(humanoid.MoveDirection)
	local dot = if move.Magnitude > 0.05 and vel.Magnitude > 0.5 then move.Unit:Dot(vel.Unit) else 0
	local fingers, thumb = 0, false
	for _, onThumb in touches do
		fingers += 1
		thumb = thumb or onThumb
	end
	local s = string.format(
		"%6.1fs me %s v%s %s steer %s dot %s cam %s | ping %d fr %dms fingers %d%s | str -%d/+%d",
		os.clock() - started,
		xz(root.Position),
		xz(vel),
		f1(vel.Magnitude),
		xz(move),
		f1(dot),
		xz(look),
		math.floor(player:GetNetworkPing() * 1000 + 0.5),
		math.floor(worstFrame * 1000 + 0.5),
		fingers,
		if thumb then " (thumb)" else "",
		streamedOut,
		streamedIn
	)
	if server then
		local gap = flat(server.pos - root.Position).Magnitude
		s ..= string.format(
			" | SERVER %s v%s steer %s %s gap %s age %dms sfps %d",
			xz(server.pos),
			xz(flat(server.vel)),
			xz(flat(server.move)),
			server.state,
			f1(gap),
			math.floor((Workspace:GetServerTimeNow() - server.at) * 1000 + 0.5),
			math.floor(server.fps + 0.5)
		)
	end
	if flags ~= "" then
		s ..= " | " .. flags
	end
	streamedOut, streamedIn = 0, 0
	worstFrame = 0
	return s
end

local function startIncident(why: string)
	if current then
		return
	end
	local lines = table.clone(ring)
	current = {
		title = string.format("%s at %.1fs", why, os.clock() - started),
		lines = lines,
		started = os.clock(),
	}
end

local function finishIncident()
	if not current then
		return
	end
	table.insert(incidents, { title = current.title, lines = current.lines })
	if #incidents > KEEP then
		table.remove(incidents, 1)
	end
	current = nil
end

markButton.Activated:Connect(function()
	marks += 1
	-- your own mark: saved like a pull (the 2 seconds before, and 1 second after)
	finishIncident()
	startIncident("YOU MARKED A PULL #" .. marks)
	if current then
		current.cleanSince = os.clock()
	end
end)

logButton.Activated:Connect(function()
	if logBox.Visible then
		logBox.Visible = false
		return
	end
	local out = {
		string.format(
			"B2 diagnostic: %d pulls caught, %d marked by you, %d snaps, %.0f s recorded",
			pulls,
			marks,
			snaps,
			os.clock() - started
		),
	}
	for i, incident in incidents do
		table.insert(out, "")
		table.insert(out, "#" .. i .. " " .. incident.title)
		for _, line in incident.lines do
			table.insert(out, line)
		end
	end
	if current then
		table.insert(out, "")
		table.insert(out, "(in progress) " .. current.title)
	end
	logBox.Text = table.concat(out, "\n")
	logBox.Visible = true
end)

RunService.Heartbeat:Connect(function(dt)
	worstFrame = math.max(worstFrame, dt)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (root and humanoid) or dt <= 0 then
		lastPos = nil
		return
	end
	local pos = root.Position
	local vel = if lastPos then flat(pos - lastPos) / dt else Vector3.zero
	local step = if lastPos then flat(pos - lastPos).Magnitude else 0
	lastPos = pos

	-- a correction: further in one frame than the character can move
	local cap = math.max(humanoid.WalkSpeed, 16)
	if step > cap * dt * 1.6 + 0.3 then
		snaps += 1
		flagSet.SNAP = true
		biggestSnap = math.max(biggestSnap, step)
	end

	-- a pull: moving against or across the steering, or moving with nothing steering
	local move = flat(humanoid.MoveDirection)
	local speed = vel.Magnitude
	local bad = false
	if speed > 4 then
		if move.Magnitude > 0.1 then
			-- split the movement into along the steering and sideways to it
			local along = vel:Dot(move.Unit)
			local sideways = (vel - move.Unit * along).Magnitude
			if along < -2 then
				bad = true
				flagSet.AGAINST = true
			elseif sideways > 6 then
				bad = true
				flagSet.ACROSS = true
			end
		elseif humanoid.FloorMaterial ~= Enum.Material.Air then
			bad = true
			flagSet.UNSTEERED = true
		end
	end
	if bad then
		badTime += dt
	else
		badTime = math.max(0, badTime - dt * 2)
	end
	if badTime > 0.25 and not current then
		pulls += 1
		startIncident("PULL #" .. pulls)
	end

	sinceSample += dt
	if sinceSample >= SAMPLE then
		sinceSample = 0
		local names = {}
		for name in flagSet do
			table.insert(names, if name == "SNAP" then string.format("SNAP %.1f", biggestSnap) else name)
		end
		table.sort(names)
		local snap = snapshot(root, humanoid, vel, table.concat(names, " "))
		table.clear(flagSet)
		biggestSnap = 0
		table.insert(ring, snap)
		while #ring > BEFORE / SAMPLE do
			table.remove(ring, 1)
		end
		if current then
			table.insert(current.lines, snap)
			if badTime == 0 then
				current.cleanSince = current.cleanSince or os.clock()
			else
				current.cleanSince = nil
			end
			local now = os.clock()
			if
				(current.cleanSince and now - current.cleanSince >= AFTER)
				or now - current.started > LONGEST
			then
				finishIncident()
			end
		end
	end

	label.Text = string.format(
		"B2  pulls %d  marked %d  snaps %d  ping %d",
		pulls,
		marks,
		snaps,
		math.floor(player:GetNetworkPing() * 1000 + 0.5)
	)
end)
