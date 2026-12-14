-- Maplewood's traffic (Milestone 4C), drawn on this screen. The server writes each vehicle's route
-- and speed plan (ReplicatedStorage.TrafficStates; TrafficService); this works out from them and
-- the server clock where each one is every frame (Util/Drive), so every player sees the same
-- traffic. Drawing choices below only change how much is drawn on this screen, never where a
-- vehicle is.
--   * Bodies come from ReplicatedStorage.Vehicles, painted the vehicle's color. A body going out of
--     range is put away and reused for the next vehicle of its type (Config/Traffic KEEP_SECONDS),
--     and at most one is made per frame.
--   * Drawn within a distance of the camera (Config/Traffic DRAW_LEVELS) that steps down while this
--     screen's frames run slow. Beyond NEAR a body moves FAR_RATE times a second and its wheels,
--     lights and signals aren't updated.
--   * Near: the wheels turn with the distance driven and the front ones steer, the brake lights
--     come on while it slows or stands, a turn signal flashes before and through a turn, and its
--     engine is heard, louder and higher with speed.
--   * Nothing on a body collides, can be clicked or hit by tools and raycasts, or touches anything.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Residents = require(ReplicatedStorage.Shared.Config.Residents)
local Traffic = require(ReplicatedStorage.Shared.Config.Traffic)
local Drive = require(ReplicatedStorage.Shared.Util.Drive)
local LongText = require(ReplicatedStorage.Shared.Util.LongText)

local TrafficController = {}

local BRAKE_ON = Color3.fromRGB(255, 34, 26)
local LEVEL_WINDOW = 3 -- seconds of frame times behind each draw-distance decision

type Wheel = { joint: Weld, base: CFrame, front: boolean }

type Body = {
	typeName: string,
	model: Model,
	root: BasePart,
	wheels: { Wheel },
	wheelRadius: number,
	paint: { BasePart },
	brakes: { { part: BasePart, color: Color3 } },
	signals: { [string]: { BasePart } }, -- "L" / "R"
	player: AudioPlayer,
	braking: boolean?,
	lit: string?, -- the signal side lit
	sounding: boolean,
	parkedAt: number?,
}

type Vehicle = {
	state: Configuration,
	serial: number?,
	typeName: string?,
	kind: Traffic.VehicleType?,
	color: Color3?,
	path: Drive.Path?,
	turns: { { any } },
	motion: Drive.Motion?,
	body: Body?,
	wait: number,
}

local vehicles: { [Configuration]: Vehicle } = {}
local spare: { [string]: { Body } } = {}
local container: Folder
local library: Folder?
local level = 1
local frameTimes: { number } = {}
local levelChecked = 0

----------------------------------------------------------------------------------------------------
-- Bodies
----------------------------------------------------------------------------------------------------
local function makeBody(typeName: string): Body?
	local kind = Traffic.TYPES[typeName]
	local source = kind and library and library:FindFirstChild(kind.model)
	if not (source and source:IsA("Model")) then
		return nil
	end
	local model = source:Clone()
	local root = model.PrimaryPart :: BasePart
	local body: Body = {
		typeName = typeName,
		model = model,
		root = root,
		wheels = {},
		wheelRadius = (model:GetAttribute("WheelRadius") :: number?) or 1.2,
		paint = {},
		brakes = {},
		signals = { L = {}, R = {} },
		player = Instance.new("AudioPlayer"),
		sounding = false,
	}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			if d:GetAttribute("Paint") then
				table.insert(body.paint, d)
			end
			if d:GetAttribute("Brake") then
				table.insert(body.brakes, { part = d, color = d.Color })
				d.Material = Enum.Material.SmoothPlastic
				d.Color = d.Color:Lerp(Color3.new(0, 0, 0), 0.45)
			end
			if d.Name:match("^Signal") then
				table.insert(body.signals[if d.Name:sub(-1) == "L" then "L" else "R"], d)
			end
		elseif d:IsA("Weld") and d.Name == "Joint" then
			local wheel = d.Parent and d.Parent.Parent
			table.insert(body.wheels, {
				joint = d,
				base = d.C0,
				front = wheel ~= nil and wheel.Name:sub(1, 6) == "WheelF",
			})
		end
	end
	-- its engine
	local player = body.player
	player.Asset = Traffic.ENGINE_SOUND
	player.Looping = true
	player.Volume = Traffic.ENGINE_VOLUME
	player.Parent = root
	local emitter = Instance.new("AudioEmitter")
	emitter:SetDistanceAttenuation({
		[0] = 1,
		[Traffic.SOUND_DISTANCE * 0.3] = 0.45,
		[Traffic.SOUND_DISTANCE] = 0,
	})
	emitter.Parent = root
	local wire = Instance.new("Wire")
	wire.SourceInstance = player
	wire.TargetInstance = emitter
	wire.Parent = root
	model.Parent = container
	return body
end

local function paint(body: Body, color: Color3)
	for _, p in body.paint do
		p.Color = color
	end
end

local function park(v: Vehicle)
	local body = v.body
	if not body then
		return
	end
	v.body = nil
	body.player:Stop()
	body.sounding = false
	body.model.Parent = nil
	body.parkedAt = os.clock()
	spare[body.typeName] = spare[body.typeName] or {}
	table.insert(spare[body.typeName], body)
end

-- A body for a vehicle: one put away, or a new one (at most one new a frame: `allowNew`).
local function bodyFor(v: Vehicle, allowNew: boolean): Body?
	local typeName = v.typeName :: string
	local list = spare[typeName]
	local body: Body? = nil
	if list and #list > 0 then
		body = table.remove(list)
		local b = body :: Body
		b.parkedAt = nil
		b.model.Parent = container
	elseif allowNew then
		body = makeBody(typeName)
	end
	if body then
		paint(body, v.color or Color3.new(1, 1, 1))
		body.braking = nil
		body.lit = nil
		v.body = body
	end
	return body
end

local function setBraking(body: Body, on: boolean)
	if body.braking == on then
		return
	end
	body.braking = on
	for _, b in body.brakes do
		b.part.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		b.part.Color = if on then BRAKE_ON else b.color:Lerp(Color3.new(0, 0, 0), 0.45)
	end
end

local function setSignal(body: Body, side: string?)
	if body.lit == side then
		return
	end
	body.lit = side
	for name, parts in body.signals do
		for _, p in parts do
			p.Transparency = if name == side then 0 else 1
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Reading what the server sent
----------------------------------------------------------------------------------------------------
local function readRoute(v: Vehicle)
	local json = LongText.get(v.state, "Route") -- (11.4) StringValues, not attributes
	if type(json) ~= "string" or json == "" then
		v.serial, v.path, v.motion = nil, nil, nil
		park(v)
		return
	end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, json)
	if not ok or type(data) ~= "table" then
		return
	end
	local kind = Traffic.TYPES[data.type]
	if not kind then
		return
	end
	if v.body and v.body.typeName ~= data.type then
		park(v)
	end
	v.serial = data.serial
	v.typeName = data.type
	v.kind = kind
	local rgb = Traffic.COLORS[data.color] or { 230, 230, 230 }
	v.color = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
	if v.body then
		paint(v.body, v.color)
	end
	v.path = Drive.path(data.pts)
	v.turns = data.turns or {}
	v.motion = nil
	-- the motion may have come first
	local text = LongText.get(v.state, "Motion")
	if type(text) == "string" then
		local serial, m = Drive.decode(text)
		if serial == v.serial then
			v.motion = m
		end
	end
end

local function readMotion(v: Vehicle)
	local text = LongText.get(v.state, "Motion")
	if type(text) ~= "string" then
		return
	end
	local serial, m = Drive.decode(text)
	if serial and serial == v.serial then
		v.motion = m
	end
end

local function add(state: Instance)
	if not state:IsA("Configuration") or vehicles[state] then
		return
	end
	local v: Vehicle = { state = state, turns = {}, wait = 0 }
	vehicles[state] = v
	LongText.onChanged(state, "Route", function()
		readRoute(v)
	end)
	LongText.onChanged(state, "Motion", function()
		readMotion(v)
	end)
	readRoute(v)
	readMotion(v)
end

----------------------------------------------------------------------------------------------------
-- Every frame
----------------------------------------------------------------------------------------------------
local function adjustLevel(dt: number, clock: number)
	table.insert(frameTimes, dt)
	if clock - levelChecked < LEVEL_WINDOW then
		return
	end
	levelChecked = clock
	table.sort(frameTimes)
	local median = frameTimes[math.max(1, #frameTimes // 2)] or 0
	table.clear(frameTimes)
	if median > Residents.SLOW_FRAME and level < #Traffic.DRAW_LEVELS then
		level += 1
	elseif median < Residents.QUICK_FRAME and level > 1 then
		level -= 1
	end
end

local function signalSide(v: Vehicle, s: number, half: number): string?
	for _, turn in v.turns do
		if s + half >= turn[1] - Traffic.SIGNAL_AHEAD and s - half <= turn[2] then
			return turn[3]
		end
	end
	return nil
end

local function draw(v: Vehicle, t: number, at: Vector3, near: boolean)
	local body = v.body :: Body
	local kind = v.kind :: Traffic.VehicleType
	local path = v.path :: Drive.Path
	local m = v.motion :: Drive.Motion
	local s, speed = Drive.motion(m, t)
	local x, z, yaw, steer = Drive.pose(path, s, kind.frontAxle, kind.rearAxle)
	body.root.CFrame = CFrame.new(x, Traffic.ROAD_Y, z) * CFrame.Angles(0, yaw, 0)
	if not near then
		if body.sounding then
			body.player:Stop()
			body.sounding = false
		end
		return
	end
	local spin = (s / body.wheelRadius) % (2 * math.pi)
	local roll = CFrame.Angles(-spin, 0, 0)
	local steered = CFrame.Angles(0, steer, 0) * roll
	for _, w in body.wheels do
		w.joint.C0 = w.base * (if w.front then steered else roll)
	end
	setBraking(body, (m.a < -0.3 and speed > 0.05) or speed < 0.3)
	local side = signalSide(v, s, kind.length / 2)
	setSignal(body, if side and (t * Traffic.SIGNAL_RATE) % 1 < 0.5 then side else nil)
	local dx, dz = x - at.X, z - at.Z
	local heard = dx * dx + dz * dz < Traffic.SOUND_DISTANCE * Traffic.SOUND_DISTANCE
	if heard then
		local pace = math.clamp(speed / Traffic.SPEED, 0, 1.2)
		body.player.PlaybackSpeed = 0.8 + pace * 0.45
		body.player.Volume = Traffic.ENGINE_VOLUME * (0.55 + pace * 0.6)
		if not body.sounding then
			body.player:Play()
			body.sounding = true
		end
	elseif body.sounding then
		body.player:Stop()
		body.sounding = false
	end
end

function TrafficController.Start()
	library = ReplicatedStorage:WaitForChild("Vehicles", 30) :: Folder?
	local folder = ReplicatedStorage:WaitForChild("TrafficStates", 30)
	if not (library and folder) then
		return
	end
	container = Instance.new("Folder")
	container.Name = "TrafficBodies"
	container.Parent = Workspace
	folder.ChildAdded:Connect(add)
	for _, state in folder:GetChildren() do
		add(state)
	end
	RunService.PreRender:Connect(function(dt)
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local at = camera.CFrame.Position
		local t = Workspace:GetServerTimeNow()
		local clock = os.clock()
		adjustLevel(dt, clock)
		local range = Traffic.DRAW_LEVELS[level]
		local made = false
		for _, v in vehicles do
			local m, path, kind = v.motion, v.path, v.kind
			if not (m and path and kind) then
				park(v)
				continue
			end
			local s = Drive.motion(m, t)
			local x, z = Drive.at(path, s)
			local dx, dz = x - at.X, z - at.Z
			local distance = math.sqrt(dx * dx + dz * dz)
			if distance > range or s - kind.length / 2 > path.length then
				park(v)
				continue
			end
			if not v.body then
				local had = spare[v.typeName :: string] and #spare[v.typeName :: string] > 0
				if not had and made then
					continue
				end
				if not bodyFor(v, not made) then
					continue
				end
				made = made or not had
				v.wait = math.huge
			end
			local near = distance <= Traffic.NEAR
			v.wait += dt
			if not near and v.wait < 1 / Traffic.FAR_RATE then
				continue
			end
			v.wait = 0
			draw(v, t, at, near)
		end
		-- bodies put away a long time ago go
		for _, list in spare do
			for i = #list, 1, -1 do
				local b = list[i]
				if b.parkedAt and clock - b.parkedAt > Traffic.KEEP_SECONDS and #list > 2 then
					b.model:Destroy()
					table.remove(list, i)
				end
			end
		end
	end)
end

return TrafficController
