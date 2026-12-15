-- B2 diagnostic v9: the phone half. Also in the live game for bug B2, with your approval
-- (2026-12-14); remove it from there once B2 is closed.
-- Records your own character continuously (10 times a second) and every correction the moment it
-- happens, and sends it all to the server half (B2DiagServer), which saves it in the
-- experience's data store. Nothing needs copying off the phone.
--
-- Each sample: where the phone has you, speed, steering (MoveDirection), camera facing, ping, the
-- worst frame time, fingers on the screen (and on the thumbstick side), Roblox's streaming pause,
-- parts streaming in and out (everywhere, and solid ones near you), the server's view of you, and
-- the true phone-against-server gap (the server's position compared with where the phone had you
-- at that same moment).
-- Each SNAP (a correction: further in one frame than a character can move): its size and
-- direction against your steering (BACK = pulled backwards), from where to where, and the state
-- around it.
-- On screen: a bar with the counts, "Pulled!" to mark one yourself, and "Log" for the recent
-- trace. Goes in StarterPlayerScripts (beside Rojo's "Client" folder); Rojo never syncs tools/, so
-- it is added and removed by hand.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

local SAMPLE = 0.1 -- seconds between trace lines
local SEND_EVERY = 2 -- seconds between uploads
local NEAR = 150 -- studs: "near you" for streaming
local SHOWN = 200 -- trace lines shown by the Log button

local started = os.clock()
local function now(): number
	return os.clock() - started
end

local stateEvent = ReplicatedStorage:WaitForChild("B2DiagState", 30)
local upload = ReplicatedStorage:WaitForChild("B2DiagUpload", 30)

-- Lines waiting to be sent, and the recent ones kept for the Log button.
local pending: { string } = {}
local recent: { string } = {}
local saved = 0
local function emit(line: string)
	table.insert(pending, line)
	table.insert(recent, line)
	if #recent > SHOWN then
		table.remove(recent, 1)
	end
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end
local function f1(n: number): string
	return string.format("%.1f", n)
end
local function xz(v: Vector3): string
	return "(" .. f1(v.X) .. "," .. f1(v.Z) .. ")"
end

-- Where the phone had you, by server time (the last 3 seconds), for the true gap.
type Mark = { at: number, pos: Vector3 }
local history: { Mark } = {}
local function phoneAt(at: number): Vector3?
	local best, bestDiff = nil, math.huge
	for _, m in history do
		local d = math.abs(m.at - at)
		if d < bestDiff then
			best, bestDiff = m.pos, d
		end
	end
	return if bestDiff < 0.1 then best else nil
end

-- The server's view (B2DiagServer).
local server = nil :: {
	at: number,
	pos: Vector3,
	vel: Vector3,
	move: Vector3,
	state: string,
	fps: number,
	worst: number,
}?
local gapNow, gapWorst = 0, 0
if stateEvent then
	stateEvent.OnClientEvent:Connect(function(at, pos, vel, move, state, fps, worst, mem, players, up, send)
		server = {
			at = at,
			pos = pos,
			vel = vel,
			move = move,
			state = state,
			fps = fps,
			worst = worst,
			mem = mem or 0,
			players = players or 0,
			up = up or 0,
			send = send or -1,
		}
		local mine = phoneAt(at)
		if mine then
			gapNow = flat(pos - mine).Magnitude
			gapWorst = math.max(gapWorst, gapNow)
		end
	end)
end

-- Touches: fingers down, and one on the thumbstick side (left 40%, lower half)?
local touches: { [InputObject]: boolean } = {}
UserInputService.TouchStarted:Connect(function(input)
	local camera = Workspace.CurrentCamera
	local size = camera and camera.ViewportSize or Vector2.new(1, 1)
	touches[input] = input.Position.X < size.X * 0.4 and input.Position.Y > size.Y * 0.5
end)
UserInputService.TouchEnded:Connect(function(input)
	touches[input] = nil
end)
local function fingers(): (number, boolean)
	local n, thumb = 0, false
	for _, onThumb in touches do
		n += 1
		thumb = thumb or onThumb
	end
	return n, thumb
end

-- Streaming: parts arriving and leaving everywhere, and solid ones near you.
local allIn, allOut, nearIn, nearOut = 0, 0, 0, 0
local function near(d: BasePart): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return root ~= nil
		and d.CanCollide
		and not d:IsDescendantOf(character)
		and (d.Position - root.Position).Magnitude < NEAR
end
Workspace.DescendantAdded:Connect(function(d)
	if d:IsA("BasePart") then
		allIn += 1
		if near(d) then
			nearIn += 1
		end
	end
end)
Workspace.DescendantRemoving:Connect(function(d)
	if d:IsA("BasePart") then
		allOut += 1
		if near(d) then
			nearOut += 1
		end
	end
end)
-- (v7) What gets created in each frame, by where it goes (a screen in PlayerGui, or a top-level
-- part of Workspace), so a long frame's line says what it was busy building.
local frameMade: { [string]: number } = {}
local lastFrameMade: { [string]: number } = {}
local guiIn, guiOut = 0, 0
local function topOf(d: Instance, root: Instance): string
	local node = d
	while node.Parent and node.Parent ~= root do
		node = node.Parent
	end
	return node.Name
end
local function made(key: string)
	frameMade[key] = (frameMade[key] or 0) + 1
end
Workspace.DescendantAdded:Connect(function(d)
	made("ws:" .. topOf(d, Workspace))
end)
local playerGui = player:WaitForChild("PlayerGui")
playerGui.DescendantAdded:Connect(function(d)
	guiIn += 1
	made("gui:" .. topOf(d, playerGui))
end)
playerGui.DescendantRemoving:Connect(function()
	guiOut += 1
end)
-- (v9) What goes in each frame too, by where it was.
local frameGone: { [string]: number } = {}
Workspace.DescendantRemoving:Connect(function(d)
	local key = "ws:" .. topOf(d, Workspace)
	frameGone[key] = (frameGone[key] or 0) + 1
end)
-- (v9) The engine's own timings for the frame (ms): drawing on the CPU and on the graphics chip,
-- physics, and the script step; plus how many things exist. If drawing and physics are small in a
-- long frame, the time went to scripts or to what came in from the server. Each read in a pcall.
local function engineMs(name: string): string
	local ok, v = pcall(function()
		return (Stats :: any)[name]
	end)
	return if ok and type(v) == "number" then tostring(math.floor(v * 1000 + 0.5)) else "?"
end
local function instanceCount(): number?
	local ok, v = pcall(function()
		return Stats.InstanceCount
	end)
	return if ok then v else nil
end
local lastCount: number? = nil
-- short hitches (under 0.5 s) at most about one a second, so a slow phone can't flood the log
local longTokens, longAt = 10, os.clock()
local function summary(map: { [string]: number }): string
	local list = {}
	for key, n in map do
		table.insert(list, { key = key, n = n })
	end
	table.sort(list, function(a, b)
		return a.n > b.n
	end)
	local parts = {}
	for i = 1, math.min(6, #list) do
		table.insert(parts, list[i].key .. " " .. list[i].n)
	end
	return if #parts > 0 then table.concat(parts, ", ") else "nothing"
end
-- (v9) Script memory from gcinfo() (KB): the LuaHeap tag read 0 on phones. A drop across a long
-- frame means the engine cleared script memory then.
local function scriptHeap(): number?
	local ok, kb = pcall(gcinfo)
	return if ok and type(kb) == "number" then kb / 1024 else nil
end
local lastHeap: number? = nil
local function mb(x: number?): string
	return if x then string.format("%.1f", x) else "?"
end

local pausedSeen = false
player:GetPropertyChangedSignal("GameplayPaused"):Connect(function()
	emit(string.format("%7.2f PAUSE %s (Roblox's streaming pause)", now(), tostring(player.GameplayPaused)))
	pausedSeen = pausedSeen or player.GameplayPaused
end)

-- The on-screen bar.
local gui = Instance.new("ScreenGui")
gui.Name = "B2Diag"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000
gui.IgnoreGuiInset = false -- below Roblox's top bar
local bar = Instance.new("Frame")
bar.Size = UDim2.fromOffset(400, 30)
bar.Position = UDim2.new(0.5, -200, 0, 4)
bar.BackgroundColor3 = Color3.new(0, 0, 0)
bar.BackgroundTransparency = 0.35
bar.Parent = gui
local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -130, 1, 0)
label.Position = UDim2.fromOffset(6, 0)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.new(1, 1, 1)
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextSize = 12
label.Font = Enum.Font.GothamMedium
label.Text = "B2 v2"
label.Parent = bar
local function button(name: string, text: string, x: number, color: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Name = name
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
local markButton = button("MarkButton", "Pulled!", -126, Color3.fromRGB(200, 60, 60))
local logButton = button("LogButton", "Log", -64, Color3.fromRGB(60, 110, 200))
local logBox = Instance.new("TextBox")
logBox.Name = "LogBox"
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

-- Counters.
local pulls, backs, stalls, marks, snaps = 0, 0, 0, 0, 0
local badTime, stallTime = 0, 0
local inPull, inStall = false, false
local lastPos: Vector3? = nil
local lastVel = Vector3.zero
local sinceSample, sinceSend = 0, 0
local worstFrame = 0
local flags: { [string]: boolean } = {}

markButton.Activated:Connect(function()
	marks += 1
	emit(string.format("%7.2f MARK #%d (you felt a pull)", now(), marks))
end)

logButton.Activated:Connect(function()
	if logBox.Visible then
		logBox.Visible = false
		return
	end
	logBox.Text = table.concat(recent, "\n")
	logBox.Visible = true
end)

emit(
	string.format(
		"%7.2f START device %s, screen %s, touch %s",
		now(),
		if UserInputService.TouchEnabled then "touch" else "no touch",
		tostring(Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize),
		tostring(UserInputService.TouchEnabled)
	)
)

RunService.Heartbeat:Connect(function(dt)
	worstFrame = math.max(worstFrame, dt)
	-- (v7) A long frame: what was created during it and in the frame before. (v9) From 0.1 s, with
	-- where the time went, what went, and the script memory before and after.
	local heap = scriptHeap()
	local count = instanceCount()
	local tNow = os.clock()
	longTokens = math.min(10, longTokens + (tNow - longAt))
	longAt = tNow
	if dt > 0.5 or (dt > 0.1 and longTokens >= 1) then
		longTokens = math.max(0, longTokens - 1)
		emit(
			string.format(
				"%7.2f LONG %dms | engine ms: frame %s draw-cpu %s draw-gpu %s physics %s scripts %s | things %s (%+d) | made: %s | frame before: %s | gone: %s | script heap %s -> %s MB",
				now(),
				math.floor(dt * 1000 + 0.5),
				engineMs("FrameTime"),
				engineMs("RenderCPUFrameTime"),
				engineMs("RenderGPUFrameTime"),
				engineMs("PhysicsStepTime"),
				engineMs("HeartbeatTime"),
				if count then tostring(count) else "?",
				if count and lastCount then count - lastCount else 0,
				summary(frameMade),
				summary(lastFrameMade),
				summary(frameGone),
				mb(lastHeap),
				mb(heap)
			)
		)
	end
	lastHeap = heap
	lastCount = count
	lastFrameMade = frameMade
	frameMade = {}
	frameGone = {}
	sinceSend += dt
	if sinceSend >= SEND_EVERY and #pending > 0 and upload then
		sinceSend = 0
		local batch = pending
		pending = {}
		saved += #batch
		upload:FireServer(batch)
	end

	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (root and humanoid) or dt <= 0 then
		lastPos = nil
		return
	end
	local pos = root.Position
	local serverNow = Workspace:GetServerTimeNow()
	table.insert(history, { at = serverNow, pos = pos })
	while #history > 0 and serverNow - history[1].at > 3 do
		table.remove(history, 1)
	end

	local move = flat(humanoid.MoveDirection)
	local step = if lastPos then flat(pos - lastPos) else Vector3.zero
	local vel = step / dt
	local cap = math.max(humanoid.WalkSpeed, 16)

	-- A correction: further in one frame than the character can move. Logged at once, with its
	-- direction against the steering (or against the way you were moving, with no steering).
	if lastPos and step.Magnitude > cap * dt * 1.6 + 0.3 then
		snaps += 1
		local ref = if move.Magnitude > 0.1
			then move.Unit
			elseif lastVel.Magnitude > 1 then lastVel.Unit
			else nil
		local along = if ref then step:Dot(ref) else 0
		local side = if ref then (step - ref * along).Magnitude else step.Magnitude
		local kind = if not ref
			then "NOREF"
			elseif along < -0.5 then "BACK"
			elseif side > math.abs(along) then "SIDE"
			else "FWD"
		if kind == "BACK" then
			backs += 1
		end
		local n, thumb = fingers()
		emit(
			string.format(
				"%7.2f SNAP %s %.2f studs (along %.2f, side %.2f) from %s to %s steer %s v-before %s state %s floor %s dt %dms ping %d gap %s fingers %d%s",
				now(),
				kind,
				step.Magnitude,
				along,
				side,
				xz(lastPos),
				xz(pos),
				xz(move),
				f1(lastVel.Magnitude),
				humanoid:GetState().Name,
				humanoid.FloorMaterial.Name,
				math.floor(dt * 1000 + 0.5),
				math.floor(player:GetNetworkPing() * 1000 + 0.5),
				f1(gapNow),
				n,
				if thumb then " (thumb)" else ""
			)
		)
		flags["SNAP-" .. kind] = true
	else
		-- A pull: moving against or across the steering, or moving with nothing steering,
		-- for a quarter of a second (snap frames are left out: they're counted above).
		local speed = vel.Magnitude
		local bad = false
		if speed > 4 then
			if move.Magnitude > 0.1 then
				local along = vel:Dot(move.Unit)
				local sideways = (vel - move.Unit * along).Magnitude
				if along < -2 then
					bad = true
					flags.AGAINST = true
				elseif sideways > 6 then
					bad = true
					flags.ACROSS = true
				end
			elseif humanoid.FloorMaterial ~= Enum.Material.Air then
				bad = true
				flags.UNSTEERED = true
			end
		end
		badTime = if bad then badTime + dt else math.max(0, badTime - dt * 2)
		if badTime > 0.25 and not inPull then
			inPull = true
			pulls += 1
			emit(string.format("%7.2f PULL #%d starts", now(), pulls))
		elseif badTime == 0 and inPull then
			inPull = false
			emit(string.format("%7.2f PULL #%d ends", now(), pulls))
		end
		-- A stall: steering, on the ground, but moving at under a third of your speed (also
		-- happens against walls: read with the positions).
		local stalled = move.Magnitude > 0.5
			and humanoid.FloorMaterial ~= Enum.Material.Air
			and speed < humanoid.WalkSpeed * 0.33
		stallTime = if stalled then stallTime + dt else 0
		if stallTime > 0.3 and not inStall then
			inStall = true
			stalls += 1
			emit(string.format("%7.2f STALL #%d starts", now(), stalls))
		elseif stallTime == 0 and inStall then
			inStall = false
			emit(string.format("%7.2f STALL #%d ends", now(), stalls))
		end
		lastVel = vel
	end
	lastPos = pos

	sinceSample += dt
	if sinceSample >= SAMPLE then
		sinceSample = 0
		local camera = Workspace.CurrentCamera
		local look = camera and flat(camera.CFrame.LookVector) or Vector3.zero
		local n, thumb = fingers()
		local names = {}
		for name in flags do
			table.insert(names, name)
		end
		table.sort(names)
		local line = string.format(
			"%7.2f T me %s v %s steer %s cam %s %s floor %s | ping %d fr %dms fingers %d%s paused %s | stream all +%d/-%d near +%d/-%d",
			now(),
			xz(pos),
			f1(vel.Magnitude),
			xz(move),
			xz(look),
			humanoid:GetState().Name,
			humanoid.FloorMaterial.Name,
			math.floor(player:GetNetworkPing() * 1000 + 0.5),
			math.floor(worstFrame * 1000 + 0.5),
			n,
			if thumb then " (thumb)" else "",
			tostring(player.GameplayPaused),
			allIn,
			allOut,
			nearIn,
			nearOut
		)
		if server then
			line ..= string.format(
				" | SERVER %s v %s steer %s %s sfps %d gap %s (worst %s) sworst %dms smem %d players %d up %d sends %d",
				xz(server.pos),
				f1(flat(server.vel).Magnitude),
				xz(flat(server.move)),
				server.state,
				math.floor(server.fps + 0.5),
				f1(gapNow),
				f1(gapWorst),
				math.floor(server.worst * 1000 + 0.5),
				math.floor(server.mem + 0.5),
				server.players,
				math.floor(server.up),
				math.floor(server.send + 0.5)
			)
		end
		line ..= string.format(" | mem %d", math.floor(Stats:GetTotalMemoryUsageMb() + 0.5))
		-- What the phone is sending (KB/s; the receive figure reads 0 on phones, so it's left
		-- out) and how many downloads (images, meshes, sounds) are waiting: a queue building up
		-- just before a slow-down would mean downloads are crowding the connection.
		local okNet, outKbps = pcall(function()
			return Stats.DataSendKbps
		end)
		if okNet then
			line ..= string.format(" net out %d", math.floor(outKbps + 0.5))
		end
		local okQueue, queue = pcall(function()
			return ContentProvider.RequestQueueSize
		end)
		if okQueue then
			line ..= string.format(" assets %d", queue)
		end
		local heap = scriptHeap()
		line ..= string.format(" gui +%d/-%d heap %s", guiIn, guiOut, mb(heap))
		guiIn, guiOut = 0, 0
		if #names > 0 then
			line ..= " | " .. table.concat(names, " ")
		end
		emit(line)
		table.clear(flags)
		allIn, allOut, nearIn, nearOut = 0, 0, 0, 0
		worstFrame = 0
		gapWorst = 0
	end

	label.Text = string.format(
		"B2v9 pulls %d back %d stall %d mark %d snaps %d | sent %d",
		pulls,
		backs,
		stalls,
		marks,
		snaps,
		saved
	)
end)
