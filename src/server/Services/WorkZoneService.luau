--!strict
-- (Level 11) Closed work areas, the job's side (Julie, 2026-12-21: "if the player is driving a bike
-- or vehicle the yellow dots should stop them right before the sign gets put up. they cant go any
-- farther"). While a job with a closed area (Config/WorkBarriers) is worked:
--   * the area is closed (WorkBarrierService, T&L's): a ridden bike or a driven vehicle stops at its
--     edge, people on foot walk through, and whatever was inside is let out;
--   * it's marked: traffic cones round it, caution tape between them, yellow dots on the ground
--     under the tape and a "Workers present" sign, WorkArea.MARKERS_IN inside the edge (Util/WorkZone),
--     seen by everyone.
-- JobService closes it as the work starts and opens it on every end: finished, quit, timed out,
-- cancelled, or the worker leaving the game (and here too, if the worker leaves, as a safety net).
-- A call for it isn't offered while a ridden bike or a vehicle is in the area (occupied).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local WorkArea = require(ReplicatedStorage.Shared.Util.WorkArea)
local WorkZone = require(ReplicatedStorage.Shared.Util.WorkZone)
local WorkBarriers = require(ReplicatedStorage.Shared.Config.WorkBarriers)
local WorkBarrierService = require(script.Parent.WorkBarrierService)

local WorkZoneService = {}

WorkZoneService.SIGN_TITLE = "WORKERS PRESENT"
WorkZoneService.SIGN_TEXT = "No bikes or vehicles beyond this point"

local TAPE_YELLOW = Color3.fromRGB(250, 204, 21)
local CONE_ORANGE = Color3.fromRGB(240, 96, 20)
local SIGN_HEIGHT = 3.2 -- the A-frame's top
local SIGN_WIDTH = 2.6
local SIGN_LEAN = math.rad(14) -- each board from upright
local CONE_HEIGHT = 2.3 -- studs (the Academy's cone, scaled to it if it's far off)
local DOT_SIZE = 0.8
local TAPE_WORDS_SEEN = 60 -- studs: the tape's lettering is drawn only this close
-- (T&L's review, 2026-12-23) The markers stand on the ground under them: the dock aprons are
-- sunken truck wells, their floor 3.2 below the boxes' y. A ray from just above the box's y (so it
-- starts under the Spa's canopy) down past a well's floor, through nothing that moves or is drawn
-- for a job; the box's y where it hits nothing.
local GROUND_ABOVE = 1
local GROUND_DOWN = 6
local GROUND_SKIP = { "WorkZones", "WorkBarriers", "Vehicles", "DrivenVehicles", "JobMarkers" }

local drawn: { [string]: Model } = {}
local closed: { [string]: WorkBarriers.Area } = {}
local owners: { [string]: Player } = {}
local folder: Folder? = nil
local watching = false

local function zoneFolder(): Folder
	if folder and folder.Parent then
		return folder
	end
	local f = Instance.new("Folder")
	f.Name = "WorkZones"
	f.Parent = Workspace
	folder = f
	return f
end

local function still(part: BasePart)
	part.Anchored = true
	part.CanCollide = false -- the worker walks through (the barrier itself is T&L's panels)
	part.CanTouch = false
	part.CanQuery = false
end

-- A traffic cone: the Academy's (ServerStorage.GrindLineAssets.AcademyCone), or a plain one.
local function cone(): Model
	local assets = ServerStorage:FindFirstChild("GrindLineAssets")
	local source = assets and assets:FindFirstChild("AcademyCone")
	local model: Model
	if source and source:IsA("Model") then
		model = source:Clone()
	elseif source and source:IsA("BasePart") then
		model = Instance.new("Model")
		source:Clone().Parent = model
	else
		model = Instance.new("Model")
		local body = Instance.new("Part")
		body.Shape = Enum.PartType.Cylinder
		body.Size = Vector3.new(2.2, 0.9, 0.9)
		body.CFrame = CFrame.Angles(0, 0, math.rad(90))
		body.Color = CONE_ORANGE
		body.Material = Enum.Material.SmoothPlastic
		body.Parent = model
		model.PrimaryPart = body
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			still(d)
		elseif d:IsA("LuaSourceContainer") then
			d:Destroy()
		end
	end
	local _, size = model:GetBoundingBox()
	if size.Y > 0.1 and (size.Y < CONE_HEIGHT * 0.6 or size.Y > CONE_HEIGHT * 1.6) then
		model:ScaleTo(model:GetScale() * CONE_HEIGHT / size.Y)
	end
	model.Name = "Cone"
	return model
end

local function groundParams(): RaycastParams
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local skip: { Instance } = {}
	for _, name in GROUND_SKIP do
		local f = Workspace:FindFirstChild(name)
		if f then
			table.insert(skip, f)
		end
	end
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(skip, p.Character)
		end
	end
	params.FilterDescendantsInstances = skip
	return params
end

-- The ground under a marker's spot, and which way it faces (up where nothing is hit).
type Ground = (p: { x: number, y: number, z: number }) -> (Vector3, Vector3)
local function groundFinder(): Ground
	local params = groundParams()
	local seen: { [string]: { Vector3 } } = {}
	return function(p)
		local key = `{math.floor(p.x * 100 + 0.5)},{math.floor(p.z * 100 + 0.5)}`
		local known = seen[key]
		if not known then
			local from = Vector3.new(p.x, p.y + GROUND_ABOVE, p.z)
			local hit = Workspace:Raycast(from, Vector3.new(0, -GROUND_DOWN, 0), params)
			known = if hit
				then { Vector3.new(p.x, hit.Position.Y, p.z), hit.Normal }
				else { Vector3.new(p.x, p.y, p.z), Vector3.yAxis }
			seen[key] = known
		end
		return known[1], known[2]
	end
end

-- The model standing on the ground at `at`, facing `facing`.
local function stand(model: Model, at: Vector3, facing: Vector3)
	model:PivotTo(CFrame.lookAt(at, at + facing))
	local cf, size = model:GetBoundingBox()
	model:PivotTo(model:GetPivot() + Vector3.new(0, at.Y - (cf.Position.Y - size.Y / 2), 0))
end

-- Lettering on a part's face. rows: { text, top, bottom } as fractions of the face, each scaled to fit.
local function printed(part: BasePart, face: Enum.NormalId, rows: { { any } }, color: Color3)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.LightInfluence = 1
	gui.ClipsDescendants = true
	gui.Parent = part
	for _, row in rows do
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0.06, row[2])
		label.Size = UDim2.fromScale(0.88, row[3] - row[2])
		label.Font = Enum.Font.GothamBlack
		label.TextColor3 = color
		label.TextScaled = true
		label.TextWrapped = true
		label.Text = row[1]
		label.Parent = gui
	end
end

-- A strip of caution tape between two cones' tops.
local function tapeStrip(parent: Model, a: Vector3, b: Vector3)
	local length = (b - a).Magnitude
	if length < 0.1 then
		return
	end
	local strip = Instance.new("Part")
	strip.Name = "CautionTape"
	strip.Size = Vector3.new(0.04, 0.24, length)
	strip.CFrame = CFrame.lookAt((a + b) / 2, b)
	strip.Color = TAPE_YELLOW
	strip.Material = Enum.Material.SmoothPlastic
	strip.CastShadow = false
	still(strip)
	-- "CAUTION" every 2 studs or so, read from both sides, close up only (one label a side)
	local words = string.rep("CAUTION   ", math.max(1, math.floor(length / 2)))
	for _, face in { Enum.NormalId.Left, Enum.NormalId.Right } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.MaxDistance = TAPE_WORDS_SEEN
		gui.Parent = strip
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Position = UDim2.fromScale(0, 0.1)
		label.Size = UDim2.fromScale(1, 0.8)
		label.Font = Enum.Font.GothamBlack
		label.TextColor3 = Color3.fromRGB(20, 20, 20)
		label.TextScaled = true
		label.Text = words
		label.Parent = gui
	end
	strip.Parent = parent
end

-- The A-frame sign on the tape line, its front board facing out. `title`: its first line.
local function signBoard(parent: Model, at: Vector3, facing: Vector3, title: string)
	local sign = Instance.new("Model")
	sign.Name = "WorkersPresentSign"
	local base = CFrame.lookAt(at, at + facing)
	local length = SIGN_HEIGHT / math.cos(SIGN_LEAN)
	local spread = math.sin(SIGN_LEAN) * length / 2
	for _, front in { true, false } do
		local board = Instance.new("Part")
		board.Name = if front then "Front" else "Back"
		board.Size = Vector3.new(SIGN_WIDTH, length, 0.12)
		board.Color = Color3.fromRGB(245, 245, 240)
		board.Material = Enum.Material.SmoothPlastic
		-- the boards meet at the top, their feet apart: the front one out towards the traffic
		board.CFrame = base
			* CFrame.new(0, SIGN_HEIGHT / 2, if front then -spread else spread)
			* CFrame.Angles(if front then SIGN_LEAN else -SIGN_LEAN, 0, 0)
		still(board)
		local face = if front then Enum.NormalId.Front else Enum.NormalId.Back
		local rows = { { title, 0.1, 0.42 }, { WorkZoneService.SIGN_TEXT, 0.5, 0.86 } }
		printed(board, face, rows, Color3.fromRGB(190, 20, 20))
		board.Parent = sign
	end
	sign.Parent = parent
end

local function draw(key: string, area: WorkBarriers.Area)
	local model = Instance.new("Model")
	model.Name = key
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local cones, tape = WorkZone.layout(area.boxes, WorkArea.MARKERS_IN, nil, area.edges)
	local ground = groundFinder()
	-- the tape runs between the cones' tops, each cone on the ground under it
	local sample = cone()
	local _, size = sample:GetBoundingBox()
	local up = Vector3.new(0, math.max(1, size.Y * 0.85), 0)
	sample:Destroy()
	for i, p in cones do
		local c = cone()
		c.Name = `Cone{i}`
		stand(c, (ground(p)), Vector3.new(0, 0, -1))
		c.Parent = model
	end
	for _, t in tape do
		tapeStrip(model, ground(t.a) + up, ground(t.b) + up)
	end
	for i, p in WorkZone.dots(tape) do
		local at, normal = ground(p)
		-- flat on the ground, a ramp's too: the disc's axis (its X) along the ground's normal
		local side = if math.abs(normal.Z) < 0.9 then Vector3.zAxis else Vector3.xAxis
		local across = (side - normal * normal:Dot(side)).Unit
		local dot = Instance.new("Part")
		dot.Name = `Dot{i}`
		dot.Shape = Enum.PartType.Cylinder
		dot.Size = Vector3.new(0.06, DOT_SIZE, DOT_SIZE)
		dot.CFrame = CFrame.fromMatrix(at + normal * 0.04, normal, across)
		dot.Color = TAPE_YELLOW
		dot.Material = Enum.Material.SmoothPlastic
		dot.CastShadow = false
		still(dot)
		dot.Parent = model
	end
	local signs = { { side = area.sign or "S" } :: WorkBarriers.SignAt }
	for _, more in area.moreSigns or {} do
		table.insert(signs, more)
	end
	for _, s in signs do
		local sign = WorkZone.sign(area.boxes, WorkArea.MARKERS_IN, s.side, s.along, area.edges)
		if sign then
			local out = Vector3.new(sign.facing.x, 0, sign.facing.z)
			-- a stud inside the tape, so the tape runs in front of it
			local at = Vector3.new(sign.at.x, sign.at.y, sign.at.z) - out
			local title = area.title or WorkZoneService.SIGN_TITLE
			signBoard(model, (ground({ x = at.X, y = at.Y, z = at.Z })), out, title)
		end
	end
	model.Parent = zoneFolder()
	drawn[key] = model
end

-- Closes the area and marks it. `key`: the job's work area (one job there at a time). False, and
-- nothing closed or drawn, if WorkBarrierService refuses a box.
function WorkZoneService.close(key: string, area: WorkBarriers.Area, owner: Player?): boolean
	WorkZoneService.open(key)
	if not WorkBarrierService.close(key, area.boxes, owner, area.behind) then
		return false
	end
	closed[key] = area
	if owner then
		owners[key] = owner
	end
	local ok, problem = pcall(draw, key, area)
	if not ok then
		warn(`[WorkZone] {key}: the markers weren't drawn ({problem})`)
	end
	if not watching then
		watching = true
		Players.PlayerRemoving:Connect(function(player)
			for k, p in owners do
				if p == player then
					WorkZoneService.open(k)
				end
			end
		end)
	end
	return true
end

-- Opens the area and takes its markers away (nothing happens if it isn't closed).
function WorkZoneService.open(key: string)
	WorkBarrierService.open(key)
	closed[key] = nil
	owners[key] = nil
	local model = drawn[key]
	drawn[key] = nil
	if model then
		model:Destroy()
	end
end

function WorkZoneService.isClosed(key: string): boolean
	return WorkBarrierService.isClosed(key)
end

-- Is a ridden bike or a vehicle that's out (parked or driven) in the area, or on the ground behind
-- it? A call for it isn't offered while one is.
function WorkZoneService.occupied(area: WorkBarriers.Area): boolean
	return WorkBarrierService.occupied(area.boxes, area.behind)
end

-- (For truck deliveries and the courier vans, once they book: VehicleSafetyService) Does a closed
-- area turn this kind of booking away now (Config/WorkBarriers `refuses`: "Docks", "CourierLane",
-- "SpaCars")?
function WorkZoneService.refuses(kind: string): boolean
	for _, area in closed do
		if area.refuses and table.find(area.refuses, kind) then
			return true
		end
	end
	return false
end

-- (For truck deliveries and the academy's courses, once they book their ground: VehicleSafetyService)
-- May a vehicle be booked onto this ground now? Never into a closed work area.
function WorkZoneService.canBook(boxes: { WorkArea.Box }): boolean
	local bodies = {}
	for _, b in boxes do
		local size = Vector3.new(b.x1 - b.x0, 2, b.z1 - b.z0)
		local at = CFrame.new((b.x0 + b.x1) / 2, b.y + 1, (b.z0 + b.z1) / 2)
		table.insert(bodies, WorkBarrierService.body(at, size))
	end
	return not WorkBarrierService.blocks(bodies)
end

return WorkZoneService
