--!strict
-- TEMPORARY (2026-12-17, checklist Q-B2): finds out why the bicycle sometimes turns hard left on a
-- phone while the joystick is held straight forward. It only watches; it changes nothing about
-- riding. It runs in Grind Line Test and Studio only, and only while you're on a bike.
--
-- How riding steers (for reading the report): the game has no steering of its own. The joystick
-- direction is turned by the camera's direction (Roblox's camera-relative movement), and the
-- character, with the bike welded on, turns to face that at once. On a phone Roblox's camera is
-- "Follow" by default, which turns by itself. So the bike turns whenever the camera turns, the
-- joystick moves, or something knocks the rider round. Each report says which came first.
--
-- When the bike turns more than 40 degrees in 0.6 s while the joystick stays straight, it prints a
-- report starting "[BikeTurn]" to the Developer Console (Log, Client) and shows a notification.
-- A sharp turn with the joystick moving is printed too (no notification), in case a thumb slipped.
-- Remove this file (and its line in init.client.luau) once the cause is fixed.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local BikeTurnDiagnostic = {}

local TEST_PLACE = 120349618372230 -- Grind Line Test
local KEEP = 4 -- seconds of history kept
local WINDOW = 0.6 -- a "sudden" turn happens within this many seconds
local TURN = 40 -- degrees: a turn this big within WINDOW is reported
local STICK_TURN = 60 -- degrees: the same, when the joystick moved too
local STRAIGHT = 20 -- the joystick counts as straight within this many degrees of the camera's forward
local AFTER = 0.5 -- seconds recorded after the turn before reporting
local COOLDOWN = 5

type Frame = {
	t: number,
	dt: number,
	bike: number, -- compass heading of the rider, degrees clockwise from north
	cam: number, -- compass heading of the camera
	stick: number?, -- the joystick's direction relative to the camera (0 = straight forward); nil = no input
	speed: number,
	slip: number, -- angle between where the rider is going and where they face
	pos: Vector3,
	camDist: number,
	spin: number, -- the rider's turn rate, degrees a second (physics)
	hits: { BasePart }?, -- solid parts touching the rider's body
	panX: number, -- pixels: sideways movement of fingers the game didn't use (the camera's touches)
	thumbX: number, -- pixels: sideways movement of fingers the game used (the joystick)
	touchEvents: { string }?,
}

local player = Players.LocalPlayer
local frames: { Frame } = {}
local streamed: { { t: number, name: string } } = {}
local pending: { at: number, from: number, to: number, kind: string }? = nil
local lastReport = -math.huge
local reports = 0
local panX, thumbX = 0, 0
local touchEvents: { string } = {}
local lastCam: number? = nil -- the camera's heading the frame before

local function compass(v: Vector3): number
	return math.deg(math.atan2(v.X, -v.Z))
end

-- b minus a, from -180 to 180 (negative = to the left)
local function diff(a: number, b: number): number
	return (b - a + 180) % 360 - 180
end

local function side(n: number): string
	return if n < 0 then "LEFT" else "RIGHT"
end

local function partName(p: BasePart): string
	local model = p:FindFirstAncestorOfClass("Model")
	local name = p:GetFullName():gsub("^Workspace%.", "")
	if #name > 70 then
		name = "..." .. name:sub(-67)
	end
	local seen = if p.Transparency >= 0.95 then " (INVISIBLE)" else ""
	return `{if model then model.Name .. ": " else ""}{name}{seen}`
end

local function say(line: string)
	print("[BikeTurn] " .. line)
end

local function report(from: number, to: number, kind: string)
	local first, last = frames[from], frames[to]
	if not first or not last then
		return
	end
	reports += 1
	local turned = 0
	for i = from + 1, to do
		turned += diff(frames[i - 1].bike, frames[i].bike)
	end
	local camTurned = 0
	for i = from + 1, to do
		camTurned += diff(frames[i - 1].cam, frames[i].cam)
	end
	local seconds = last.t - first.t
	say(
		string.format(
			"#%d (%s): turned %s %d° in %.2f s at %d studs/s. %s",
			reports,
			os.date("%H:%M:%S"),
			side(turned),
			math.round(math.abs(turned)),
			seconds,
			math.round(first.speed),
			kind
		)
	)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	say(
		string.format(
			"where: x %d z %d, on %s",
			math.round(first.pos.X),
			math.round(first.pos.Z),
			if hum then hum.FloorMaterial.Name else "?"
		)
	)
	-- Which moved first: the camera or the bike (the first frame each is 8° off where it started)?
	local camAt, bikeAt
	for i = from, to do
		if not camAt and math.abs(diff(first.cam, frames[i].cam)) > 8 then
			camAt = frames[i].t
		end
		if not bikeAt and math.abs(diff(first.bike, frames[i].bike)) > 8 then
			bikeAt = frames[i].t
		end
	end
	local order = if camAt and bikeAt
		then (if camAt < bikeAt - 0.02
			then string.format("the CAMERA moved first (%.2f s before the bike)", bikeAt - camAt)
			elseif bikeAt < camAt - 0.02 then string.format(
				"the BIKE moved first (%.2f s before the camera)",
				camAt - bikeAt
			)
			else "together")
		elseif bikeAt then "the bike turned; the camera didn't"
		else "?"
	say(
		string.format(
			"camera turned %s %d° (distance %.1f studs); %s",
			side(camTurned),
			math.round(math.abs(camTurned)),
			first.camDist,
			order
		)
	)
	-- The joystick and fingers, from 1 s before to the end.
	local stickMin, stickMax, pan, thumb, events = math.huge, -math.huge, 0, 0, {}
	local noInput = 0
	for i = 1, to do
		local f = frames[i]
		if f.t >= first.t - 1 then
			if f.stick then
				stickMin = math.min(stickMin, f.stick)
				stickMax = math.max(stickMax, f.stick)
			else
				noInput += 1
			end
			pan += f.panX
			thumb += f.thumbX
			if f.touchEvents then
				for _, e in f.touchEvents do
					table.insert(events, string.format("%s at %+.2f s", e, f.t - first.t))
				end
			end
		end
	end
	say(
		string.format(
			"joystick: %s; camera-side finger moved %d px sideways; joystick finger moved %d px sideways%s",
			if stickMin == math.huge
				then "no input"
				else string.format(
					"%+d° to %+d° from straight",
					math.round(stickMin),
					math.round(stickMax)
				),
			math.round(pan),
			math.round(thumb),
			if noInput > 0 then string.format("; no input in %d frames", noInput) else ""
		)
	)
	if #events > 0 then
		say("touches: " .. table.concat(events, ", "))
	end
	-- Anything solid touching the rider, from 1 s before.
	local hitNames, hitOrder = {}, {}
	for i = 1, to do
		local f = frames[i]
		if f.t >= first.t - 1 and f.hits then
			for _, h in f.hits do
				local n = partName(h)
				if not hitNames[n] then
					hitNames[n] = f.t - first.t
					table.insert(hitOrder, n)
				end
			end
		end
	end
	if #hitOrder == 0 then
		say("touching: nothing solid")
	else
		for k = 1, math.min(4, #hitOrder) do
			local n = hitOrder[k]
			say(string.format("touching: %s, from %+.2f s", n, hitNames[n]))
		end
	end
	local maxDt, sumDt, n, maxSlip, maxSpin = 0, 0, 0, 0, 0
	for i = 1, to do
		local f = frames[i]
		if f.t >= first.t - 1 then
			maxDt = math.max(maxDt, f.dt)
			sumDt += f.dt
			n += 1
			maxSlip = math.max(maxSlip, math.abs(f.slip))
			maxSpin = math.max(maxSpin, math.abs(f.spin))
		end
	end
	local news = {}
	for _, s in streamed do
		if s.t >= first.t - 2 and s.t <= last.t then
			table.insert(news, s.name)
		end
	end
	say(
		string.format(
			"frame time max %d ms (average %d); sideways slide max %d°; physics spin max %d°/s; solid parts streamed in nearby: %s",
			math.round(maxDt * 1000),
			math.round(sumDt / math.max(1, n) * 1000),
			math.round(maxSlip),
			math.round(maxSpin),
			if #news == 0 then "none" else table.concat(news, ", ", 1, math.min(3, #news))
		)
	)
	-- A short trace: every 0.1 s from 1 s before.
	local rows, nextT = {}, first.t - 1
	for i = 1, #frames do
		local f = frames[i]
		if f.t >= nextT and f.t <= last.t + AFTER then
			nextT = f.t + 0.1
			table.insert(
				rows,
				string.format(
					"%+.1f b%d c%d s%s v%d dt%d%s",
					f.t - first.t,
					math.round(f.bike),
					math.round(f.cam),
					if f.stick then tostring(math.round(f.stick)) else "-",
					math.round(f.speed),
					math.round(f.dt * 1000),
					if f.hits then " HIT" else ""
				)
			)
		end
	end
	say(
		"trace (time, bike heading, camera heading, joystick, speed, frame ms): " .. table.concat(rows, " | ")
	)
	if kind:find("straight") then
		pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = "Bike turn recorded",
				Text = "Developer Console, Log, Client: lines starting [BikeTurn]",
				Duration = 6,
			})
		end)
	end
end

local function step(dt: number)
	local now = os.clock()
	if not player:GetAttribute("Riding") then
		if #frames > 0 then
			table.clear(frames)
		end
		panX, thumbX = 0, 0
		table.clear(touchEvents)
		lastCam = nil
		return
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local cam = Workspace.CurrentCamera
	if not (char and root and hum and cam) then
		return
	end
	local look = root.CFrame.LookVector
	local camLook = cam.CFrame.LookVector
	local vel = root.AssemblyLinearVelocity
	local flat = Vector3.new(vel.X, 0, vel.Z)
	local move = hum.MoveDirection
	local bike = compass(look)
	local camYaw = compass(camLook)
	-- The joystick, from the movement it asked for. The game turns it by the camera's direction as it
	-- was when the joystick was read, which may be this frame's camera or the last one's (the frame
	-- the camera swings), so the straighter of the two readings is the joystick's.
	local stick: number? = nil
	if move.Magnitude > 0.1 then
		local now1 = diff(camYaw, compass(move))
		local before = if lastCam then diff(lastCam, compass(move)) else now1
		stick = if math.abs(before) < math.abs(now1) then before else now1
	end
	lastCam = camYaw
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }
	params.RespectCanCollide = true
	params.MaxParts = 4
	-- the rider's upper body, from knee height up (the road and curbs are below it)
	local box =
		Workspace:GetPartBoundsInBox(root.CFrame * CFrame.new(0, 0.75, 0), Vector3.new(4.2, 5.5, 4.2), params)
	local f: Frame = {
		t = now,
		dt = dt,
		bike = bike,
		cam = camYaw,
		stick = stick,
		speed = flat.Magnitude,
		slip = if flat.Magnitude > 2 then diff(bike, compass(flat)) else 0,
		pos = root.Position,
		camDist = (cam.CFrame.Position - cam.Focus.Position).Magnitude,
		spin = math.deg(root.AssemblyAngularVelocity.Y),
		hits = if #box > 0 then box :: { BasePart } else nil,
		panX = panX,
		thumbX = thumbX,
		touchEvents = if #touchEvents > 0 then table.clone(touchEvents) else nil,
	}
	panX, thumbX = 0, 0
	table.clear(touchEvents)
	table.insert(frames, f)
	while frames[1] and frames[1].t < now - KEEP do
		table.remove(frames, 1)
	end
	for i = #streamed, 1, -1 do
		if streamed[i].t < now - KEEP then
			table.remove(streamed, i)
		end
	end

	if pending then
		if now >= pending.at then
			local p = pending
			pending = nil
			lastReport = now
			-- the turn's frames: find them again by time (older frames may have been trimmed)
			local from, to = 1, #frames
			for i = 1, #frames do
				if frames[i].t >= p.from then
					from = i
					break
				end
			end
			for i = #frames, 1, -1 do
				if frames[i].t <= p.to then
					to = i
					break
				end
			end
			report(from, to, p.kind)
		end
		return
	end
	if now - lastReport < COOLDOWN or f.speed < 6 then
		return
	end
	-- the oldest frame within WINDOW
	local start = #frames
	for i = #frames, 1, -1 do
		if frames[i].t < now - WINDOW then
			break
		end
		start = i
	end
	if start >= #frames or frames[start].speed < 6 then
		return -- (already moving before it: setting off towards the camera's direction is normal)
	end
	local total = 0
	local straight = true
	for i = start + 1, #frames do
		total += diff(frames[i - 1].bike, frames[i].bike)
		local s = frames[i].stick
		if s and math.abs(s) > STRAIGHT then
			straight = false
		end
	end
	if straight and math.abs(total) > TURN then
		pending = {
			at = now + AFTER,
			from = frames[start].t,
			to = now,
			kind = "Joystick straight throughout.",
		}
	elseif not straight and math.abs(total) > STICK_TURN then
		-- only when the joystick was straight for the second before the turn began
		local before = true
		for i = 1, start - 1 do
			local s = frames[i].stick
			if frames[i].t >= frames[start].t - 1 and s and math.abs(s) > STRAIGHT then
				before = false
			end
		end
		if before then
			pending = {
				at = now + AFTER,
				from = frames[start].t,
				to = now,
				kind = "The joystick moved during it (a turn you meant? if not, a thumb slip or a re-centred stick).",
			}
		end
	end
end

local function onTouch(kind: string)
	return function(input: InputObject, processed: boolean)
		if not player:GetAttribute("Riding") then
			return
		end
		if kind == "moved" then
			if processed then
				thumbX += math.abs(input.Delta.X)
			else
				panX += math.abs(input.Delta.X)
			end
		else
			local cam = Workspace.CurrentCamera
			local half = if cam then cam.ViewportSize.X / 2 else 400
			table.insert(
				touchEvents,
				string.format(
					"%s %s-side finger %s",
					if processed then "game" else "camera",
					if input.Position.X < half then "left" else "right",
					kind
				)
			)
		end
	end
end

function BikeTurnDiagnostic.Start()
	if not (game.PlaceId == TEST_PLACE or RunService:IsStudio()) then
		return
	end
	RunService:BindToRenderStep("BikeTurnDiagnostic", Enum.RenderPriority.Camera.Value + 1, step)
	UserInputService.TouchStarted:Connect(onTouch("down"))
	UserInputService.TouchEnded:Connect(onTouch("up"))
	UserInputService.TouchMoved:Connect(onTouch("moved"))
	-- solid parts arriving (streaming in) near a rider
	Workspace.DescendantAdded:Connect(function(inst)
		if not inst:IsA("BasePart") or not inst.CanCollide or not player:GetAttribute("Riding") then
			return
		end
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root and (inst.Position - root.Position).Magnitude < 40 then
			table.insert(streamed, { t = os.clock(), name = partName(inst) })
		end
	end)
	print("[BikeTurn] watching for sudden bicycle turns (temporary diagnostic, checklist Q-B2)")
end

return BikeTurnDiagnostic
