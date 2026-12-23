--!strict
-- Driving (Vehicle Gameplay M1; docs/gameplay/VEHICLE_GAMEPLAY_PLAN.md, sections 2.3 to 2.10): the
-- "Seated" path, beside the bicycle's "Carried" path in VehicleService (which doesn't change).
--
--   * Rigging at spawn: a driven vehicle is a copy of its approved library model
--     (ServerStorage.GrindLineAssets), rigged here: its parts welded to its biggest collision box,
--     its wheels on joints the screens turn, seats, lamps (off and invisible until lit), door
--     prompts. The library model itself never changes.
--   * Only the server makes driven vehicles, and every one has an owner. Until vehicles are
--     approved for players, the only ones are testers' (DriveTestService).
--   * Only the server seats anyone: the seats can't be walked into (CanTouch off). The owner drives;
--     anyone else rides only with the owner's yes.
--   * The driver's device moves the vehicle: the server gives it control when they sit and keeps it
--     there. Four times a second the server checks speed, jumps and the map's edge, with generous
--     margins. It never drags a moving vehicle back: a clear cheat stops and parks it where it is.
--   * Parked: level on the ground, anchored, nobody's physics.
--   * Getting in on a bike: the rider gets off first, and the bike parks clear of every motor
--     vehicle (VehicleService); it never rides along (Q-T6, 2026-12-19). (Nothing is written on the
--     player for a seat: a player's attributes share 1024 bytes, and on a well-used save a new one
--     is refused. Q-T6's `Driving` and `DrivingSeat` were, which stopped getting in halfway: seated,
--     no controls, no way out. Removed 2026-12-19. Ask DrivingService.isSeated instead.)
--   * Getting out: beside your door on clear ground, else the other side, else behind or ahead.
--   * Vehicles pass through people (the "Vehicles" collision group doesn't meet "Players").

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Vehicles = require(ReplicatedStorage.Shared.Config.Vehicles)
local Net = require(ReplicatedStorage.Shared.Net)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local CollisionService = require(script.Parent.CollisionService)
local MovementService = require(script.Parent.MovementService)
local VehicleService = require(script.Parent.VehicleService)
local WorkBarrierService = require(script.Parent.WorkBarrierService)

local DrivingService = {}

local CHECK_SECONDS = 0.25
local REACH = 16 -- studs from a seat to get in
local JUMP = 25 -- studs beyond what the limit allows in one check: a jump the game didn't make
local OVER_CHECKS = 3 -- checks in a row over the limit before it counts
local REQUEST_SECONDS = 30 -- how long a ride request waits for the owner
local RESUME_SECONDS = 3 -- after the server stops a vehicle, the driver may go on after this
-- (B2, 2026-12-18) When the driver's connection stalls, the server's copy of the vehicle stands still
-- and then catches up in one go. A check during the stall would see that catch-up as a jump and stop
-- the vehicle behind where its driver sees it: a pull-back. So while nothing fresh has come from the
-- driver's device the check waits, and the next one allows for the whole time since the last fresh
-- position (never more than the vehicle could really drive in that time).
local STALE_SECONDS = CHECK_SECONDS
-- (2026-12-18) Where a vehicle is put down (spawned, reset): the most its wheels either side may differ
-- in height. Its collision boxes clear a kerb, so without this it could be put across a kerb or onto a
-- median's planting. Slopes along the road are fine.
local MAX_STEP = 0.35

export type Ride = {
	id: string,
	driven: Vehicles.Driven,
	model: Model,
	root: BasePart,
	colliders: { BasePart },
	seats: { Seat },
	owner: Player,
	test: boolean,
	driver: Player?,
	lastPos: Vector3,
	lastAt: number,
	over: number,
	stops: number,
	fixes: number, -- times control had to be given back to the driver
	stalls: number, -- checks that waited for the driver's connection
	safe: CFrame?,
	safeAt: number,
	requests: { [Player]: { seat: number, at: number } },
}

local rides: { [Model]: Ride } = {}
local seatedIn: { [Player]: Ride } = {}
local seatedAt: { [Player]: number } = {}
local savedJump: { [Player]: { number } } = {}

local folder: Folder

local function assets(): Instance?
	return ServerStorage:FindFirstChild("GrindLineAssets")
end

local function humanoidOf(player: Player): (Humanoid?, BasePart?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	return humanoid, if hrp and hrp:IsA("BasePart") then hrp else nil
end

local function notice(player: Player, text: string)
	Net.event("DriveUpdate"):FireClient(player, "Notice", text)
end

-- Everything the queries below should look through: the vehicle itself and every character.
local function ignoring(model: Model): { Instance }
	local list: { Instance } = { model }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(list, p.Character)
		end
	end
	return list
end

-- The vehicle's heading on the ground: its forward direction, flattened.
local function flatLook(cf: CFrame): Vector3
	local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
	if look.Magnitude < 0.2 then
		look = Vector3.new(cf.UpVector.X, 0, cf.UpVector.Z) -- standing on its nose or tail
	end
	return if look.Magnitude > 1e-3 then look.Unit else Vector3.new(0, 0, -1)
end

-- The vehicle's solid boxes, standing at `pivot` (where it is, without one).
local function bodies(ride: Ride, pivot: CFrame?)
	local current = ride.model:GetPivot()
	local list = {}
	for _, box in ride.colliders do
		local cf = if pivot then pivot * current:ToObjectSpace(box.CFrame) else box.CFrame
		table.insert(list, WorkBarrierService.body(cf, box.Size))
	end
	return list
end

-- Would the vehicle's collision boxes fit at `pivot` without touching anything solid? Never in a
-- closed work area, unless `closed` says that's allowed (it was in there already).
local function fits(ride: Ride, pivot: CFrame, closed: boolean?): boolean
	if not closed and WorkBarrierService.blocks(bodies(ride, pivot)) then
		return false
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignoring(ride.model)
	params.RespectCanCollide = true
	local current = ride.model:GetPivot()
	for _, box in ride.colliders do
		local rel = current:ToObjectSpace(box.CFrame)
		local hits = Workspace:GetPartBoundsInBox(pivot * rel * CFrame.new(0, 0.3, 0), box.Size * 0.95, params)
		if #hits > 0 then
			return false
		end
	end
	return true
end

-- The ground under a point (looking down from a little above it), or nil.
local function groundAt(model: Model, at: Vector3, above: number?, depth: number?): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignoring(model)
	params.RespectCanCollide = true
	return Workspace:Raycast(at + Vector3.new(0, above or 6, 0), Vector3.new(0, -((above or 6) + (depth or 14)), 0), params)
end

-- A level pose on the ground at `at` facing `look`, its wheels on the ground; and how much higher one
-- side's wheels stand than the other's there (a kerb, a median's edge; a wheel over nothing is too much).
local function levelAt(ride: Ride, at: Vector3, look: Vector3): (CFrame, number)
	local w = ride.driven.wheels
	local base = CFrame.lookAt(at, at + look)
	local sum, n = 0, 0
	local side = { 0, 0 }
	for _, z in { w.front, w.rear } do
		for i, x in { -w.track / 2, w.track / 2 } do
			local hit = groundAt(ride.model, (base * CFrame.new(x, 0, z)).Position)
			if hit then
				sum += hit.Position.Y
				n += 1
				side[i] += hit.Position.Y
			end
		end
	end
	local y = if n > 0 then sum / n else at.Y
	local p = Vector3.new(at.X, y, at.Z)
	local step = if n == 4 then math.abs(side[1] - side[2]) / 2 else math.huge
	return CFrame.lookAt(p, p + look), step
end

----------------------------------------------------------------------------------------------------
-- Rigging at spawn

local LAMP_COLOR = {
	Head = Color3.fromRGB(255, 246, 222),
	Tail = Color3.fromRGB(255, 34, 24),
	Brake = Color3.fromRGB(255, 34, 24),
	Reverse = Color3.fromRGB(250, 250, 255),
	Signal = Color3.fromRGB(255, 150, 20),
}

-- A part the physics and queries ignore: the model's looks (it keeps its shadows), seats, lamps.
local function passive(part: BasePart)
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true
end

local function rig(d: Vehicles.Driven, at: CFrame): (Model?, BasePart?, { BasePart }, { Seat })
	local source = assets() and (assets() :: Instance):FindFirstChild(d.id)
	if not source or not source:IsA("Model") then
		warn(`[Driving] no library model {d.id}`)
		return nil, nil, {}, {}
	end
	local model = source:Clone()
	model:PivotTo(at)
	local pivot = model:GetPivot()

	-- the root: the biggest collision box
	local root: BasePart?, best = nil, 0
	local colliders: { BasePart } = {}
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.CanCollide then
			table.insert(colliders, p)
			local v = p.Size.X * p.Size.Y * p.Size.Z
			if v > best then
				root, best = p, v
			end
		end
	end
	if not root then
		warn(`[Driving] {d.id} has no collision box`)
		model:Destroy()
		return nil, nil, {}, {}
	end
	local body = root :: BasePart
	model.PrimaryPart = body
	body.PivotOffset = body.CFrame:ToObjectSpace(pivot) -- the pivot stays on the ground between the axles

	-- wheels on joints, everything else welded to the root
	local w = d.wheels
	local wheels = Instance.new("Folder")
	wheels.Name = "Wheels"
	for _, p in model:GetDescendants() do
		if not p:IsA("BasePart") or p == body then
			continue
		end
		p.Anchored = false
		local lp = pivot:PointToObjectSpace(p.Position)
		local axle = if math.abs(lp.Z - w.front) < w.radius * 0.8 then "Front"
			elseif math.abs(lp.Z - w.rear) < w.radius * 0.8 then "Rear"
			else nil
		if not p.CanCollide and axle and math.abs(lp.Y - w.radius) < w.radius * 0.5 and math.abs(lp.X) > w.track * 0.3 then
			local side = if lp.X < 0 then -1 else 1
			local hub = pivot * CFrame.new(side * w.track / 2, w.radius, if axle == "Front" then w.front else w.rear)
			local joint = Instance.new("Motor6D")
			joint.Name = `{axle}{if side < 0 then "L" else "R"}`
			joint.Part0 = body
			joint.Part1 = p
			joint.C0 = body.CFrame:ToObjectSpace(hub)
			joint.C1 = p.CFrame:ToObjectSpace(hub)
			joint:SetAttribute("Axle", axle)
			joint:SetAttribute("Side", side)
			joint.Parent = wheels
			passive(p)
		else
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = body
			weld.Part1 = p
			weld.Parent = p
			if p.CanCollide then
				p.CollisionGroup = CollisionService.VEHICLES
				p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0, 1, 1)
			else
				passive(p)
			end
		end
	end
	wheels.Parent = model
	body.Anchored = true
	body.CollisionGroup = CollisionService.VEHICLES
	body.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0, 1, 1)

	-- the rear axle's middle: the point the driving step moves
	local axlePoint = Instance.new("Attachment")
	axlePoint.Name = "RearAxle"
	axlePoint.CFrame = body.CFrame:ToObjectSpace(pivot * CFrame.new(0, w.radius, w.rear))
	axlePoint.Parent = body

	-- seats (the first is the driver's), invisible and closed to walking into
	local seats: { Seat } = {}
	for i, s in d.seats do
		local seat = Instance.new("Seat")
		seat.Name = `Seat{i}`
		seat.Size = Vector3.new(1.6, 0.2, 1.6)
		seat.CFrame = pivot * CFrame.new(s.x, s.y - 0.1, s.z)
		seat.Transparency = 1
		passive(seat)
		seat.CastShadow = false
		seat.Anchored = false
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = body
		weld.Part1 = seat
		weld.Parent = seat
		seat.Parent = model
		seats[i] = seat
		-- its door: the owner's "Drive", or "Get in" (the owner's yes for anyone else). A middle
		-- seat has no door of its own: it's through the side door of its row (DrivingService.enter).
		if math.abs(s.x) > 0.5 then
			local door = Instance.new("Attachment")
			door.Name = `Door{i}`
			local side = if s.x > 0 then 1 else -1
			door.CFrame = body.CFrame:ToObjectSpace(pivot * CFrame.new(side * (d.sides + 0.4), s.y + 0.6, s.z))
			door.Parent = body
			local prompt = Instance.new("ProximityPrompt")
			prompt.Name = "Enter"
			prompt.ActionText = if i == 1 then "Drive" else "Get in"
			prompt.ObjectText = d.name
			prompt.HoldDuration = 0
			prompt.MaxActivationDistance = 8
			prompt.RequiresLineOfSight = false
			prompt:SetAttribute("Seat", i)
			prompt.Parent = door
		end
	end

	-- lamps: invisible while off (the approved model shows), lit by each screen
	local lamps = Instance.new("Folder")
	lamps.Name = "Lamps"
	for _, lamp in d.lamps do
		local sides = if lamp.mirror then { -1, 1 } else { 0 }
		for _, side in sides do
			local x = if side > 0 then -lamp.x else lamp.x
			local yaw = if side > 0 then -lamp.yaw else lamp.yaw
			local p = Instance.new("Part")
			p.Name = lamp.kind .. (if side < 0 then "L" elseif side > 0 then "R" else "")
			p.Size = Vector3.new(lamp.w, lamp.h, 0.05)
			p.CFrame = pivot * CFrame.new(x, lamp.y, lamp.z) * CFrame.Angles(0, math.rad(yaw), 0)
			p.Color = LAMP_COLOR[lamp.kind]
			p.Material = Enum.Material.Neon
			p.Transparency = 1
			passive(p)
			p.CastShadow = false
			p.Anchored = false
			p:SetAttribute("Kind", lamp.kind)
			p:SetAttribute("Side", side)
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = body
			weld.Part1 = p
			weld.Parent = p
			p.Parent = lamps
		end
	end
	lamps.Parent = model
	-- one soft beam for both headlights, no shadows (the library standard); screens switch it
	local beamAt = Instance.new("Attachment")
	beamAt.Name = "Headlights"
	local front = 0
	for _, lamp in d.lamps do
		if lamp.kind == "Head" then
			front = lamp.z
		end
	end
	beamAt.CFrame = body.CFrame:ToObjectSpace(pivot * CFrame.new(0, w.radius * 2.2, front - 0.3) * CFrame.Angles(math.rad(-8), 0, 0))
	beamAt.Parent = body
	local beam = Instance.new("SpotLight")
	beam.Face = Enum.NormalId.Front
	beam.Angle = 80
	beam.Range = 60
	beam.Brightness = 2.5
	beam.Shadows = false
	beam.Color = LAMP_COLOR.Head
	beam.Enabled = false
	beam.Parent = beamAt

	model:SetAttribute("Driven", d.id)
	model:SetAttribute("DriverId", 0)
	model:SetAttribute("Lights", false)
	model:SetAttribute("Signal", "")
	model:SetAttribute("Brake", false)
	model:SetAttribute("Reverse", false)
	model:SetAttribute("Horn", false)
	model.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
	return model, body, colliders, seats
end

----------------------------------------------------------------------------------------------------
-- Parking, recovery, stopping

-- Level on the ground under its wheels, keeping its heading, anchored: parked, nobody's physics.
function DrivingService.park(ride: Ride)
	local pivot = ride.model:GetPivot()
	local cf = levelAt(ride, pivot.Position, flatLook(pivot))
	ride.root.AssemblyLinearVelocity = Vector3.zero
	ride.root.AssemblyAngularVelocity = Vector3.zero
	ride.root.Anchored = true
	ride.model:PivotTo(cf)
end

local function place(ride: Ride, cf: CFrame)
	ride.root.Anchored = true
	ride.model:PivotTo(cf)
	ride.lastPos = ride.root.Position
	ride.lastAt = os.clock()
	if ride.driver then
		ride.root.Anchored = false
		ride.root:SetNetworkOwner(ride.driver)
	end
end

-- Upright on the nearest clear spot: here, then up to 24 studs around, then the last safe spot.
function DrivingService.reset(ride: Ride, why: string?): boolean
	local pivot = ride.model:GetPivot()
	local look = flatLook(pivot)
	local here = pivot.Position
	local tries = { Vector3.zero }
	for _, r in { 6, 12, 18, 24 } do
		for k = 0, 7 do
			local a = k * math.pi / 4
			table.insert(tries, Vector3.new(math.cos(a) * r, 0, math.sin(a) * r))
		end
	end
	for _, off in tries do
		local at = here + off
		local hit = groundAt(ride.model, at, 10, 30)
		if hit and hit.Normal.Y > 0.85 then
			local cf, step = levelAt(ride, hit.Position, look)
			if step <= MAX_STEP and fits(ride, cf) then
				place(ride, cf)
				print(`[Driving] {ride.owner.Name}'s {ride.id} reset ({why or "asked"})`)
				return true
			end
		end
	end
	if ride.safe and fits(ride, ride.safe) then
		place(ride, ride.safe)
		print(`[Driving] {ride.owner.Name}'s {ride.id} back to its last safe spot ({why or "asked"})`)
		return true
	end
	-- in the middle of a work area that closed round it: upright where it is, and it drives out
	if WorkBarrierService.blocks(bodies(ride)) then
		local hit = groundAt(ride.model, here, 10, 30)
		local cf, step = levelAt(ride, if hit then hit.Position else here, look)
		if hit and step <= MAX_STEP and fits(ride, cf, true) then
			place(ride, cf)
			print(`[Driving] {ride.owner.Name}'s {ride.id} reset inside a closed work area ({why or "asked"})`)
			return true
		end
	end
	return false
end

-- Would the vehicle fit, level on the ground at `at` facing `look`? Returns the pose if so.
function DrivingService.poseAt(ride: Ride, at: Vector3, look: Vector3): CFrame?
	local cf, step = levelAt(ride, at, look)
	return if step <= MAX_STEP and fits(ride, cf) then cf else nil
end

-- Moves it (and whoever is in it) to a pose found by poseAt. The streaming is the caller's.
function DrivingService.moveTo(ride: Ride, cf: CFrame)
	place(ride, cf)
end

-- The server's checks acted: stop and park it where it is (never dragged back along the road).
local function stop(ride: Ride, why: string)
	ride.stops += 1
	ride.over = 0
	DrivingService.park(ride)
	warn(`[Driving] stopped {ride.owner.Name}'s {ride.id}: {why}`)
	if ride.driver then
		notice(ride.driver, "The vehicle was stopped by the server's checks.")
		local driver = ride.driver
		task.delay(RESUME_SECONDS, function()
			if ride.driver == driver and rides[ride.model] and ride.root.Anchored then
				ride.root.Anchored = false
				ride.root:SetNetworkOwner(driver)
				ride.lastPos = ride.root.Position
				ride.lastAt = os.clock()
			end
		end)
	end
end

----------------------------------------------------------------------------------------------------
-- Seats

local function seatIndex(ride: Ride, player: Player): number?
	local humanoid = humanoidOf(player)
	for i, seat in ride.seats do
		if humanoid and seat.Occupant == humanoid then
			return i
		end
	end
	return nil
end

-- Beside the seat's door on clear ground; else the other side; else behind; else ahead.
local function exitSpot(ride: Ride, index: number): CFrame?
	local d = ride.driven
	local s = d.seats[index] or d.seats[1]
	local side = if s.x > 0 then 1 else -1
	local out = d.sides + 2.4
	local pivot = ride.model:GetPivot()
	local tries = {
		Vector3.new(side * out, 0, s.z),
		Vector3.new(-side * out, 0, s.z),
		Vector3.new(0, 0, d.length / 2 + 3),
		Vector3.new(0, 0, -d.length / 2 - 3),
	}
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignoring(ride.model)
	params.RespectCanCollide = true
	for _, t in tries do
		local at = (pivot * CFrame.new(t)).Position
		local hit = groundAt(ride.model, at, 8, 12)
		if hit and hit.Normal.Y > 0.7 then
			local stand = hit.Position + Vector3.new(0, 3, 0)
			if #Workspace:GetPartBoundsInBox(CFrame.new(stand + Vector3.new(0, 0.4, 0)), Vector3.new(2.2, 4.6, 2.2), params) == 0 then
				return CFrame.lookAt(stand, stand + flatLook(pivot))
			end
		end
	end
	return nil
end

function DrivingService.rideOf(player: Player): Ride?
	return seatedIn[player]
end

function DrivingService.isSeated(player: Player): boolean
	return seatedIn[player] ~= nil
end

function DrivingService.sit(player: Player, ride: Ride, index: number): (boolean, string?)
	local humanoid, hrp = humanoidOf(player)
	local seat = ride.seats[index]
	if not humanoid or not hrp or humanoid.Health <= 0 then
		return false, "Not now"
	elseif seatedIn[player] then
		return false, "Already in a vehicle"
	elseif not seat or seat.Occupant then
		return false, "That seat is taken"
	elseif (hrp.Position - seat.Position).Magnitude > REACH then
		return false, "Too far from the door"
	elseif index == 1 and player ~= ride.owner then
		return false, "Only its owner drives it"
	elseif not ride.root.Anchored and ride.root.AssemblyLinearVelocity.Magnitude > 4 then
		return false, "Wait until it stops"
	end
	if VehicleService.isRiding(player) then
		-- (no safe spot beside the door sends the bike back to the Garage: say so; Julie 2026-12-19)
		local _, put = VehicleService.getOff(player)
		if put then
			notice(player, put)
		end
	end
	-- no jumping out: "Get out" puts them somewhere safe
	savedJump[player] = { humanoid.JumpPower, humanoid.JumpHeight }
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	seat:Sit(humanoid)
	seatedIn[player] = ride
	seatedAt[player] = os.clock()
	ride.model:AddPersistentPlayer(player)
	local d = ride.driven
	MovementService.setVehicleSpeed(player, d.handling.topSpeed, d.limit)
	if index == 1 then
		ride.driver = player
		ride.root.Anchored = false
		ride.root:SetNetworkOwner(player)
		ride.model:SetAttribute("DriverId", player.UserId)
		ride.lastPos = ride.root.Position
		ride.lastAt = os.clock()
		ride.over = 0
	end
	Net.event("DriveUpdate"):FireClient(player, "Seat", {
		role = if index == 1 then "Driver" else "Passenger",
		model = ride.model,
		name = ride.model.Name,
		id = ride.id,
		seat = index,
	})
	print(`[Driving] {player.Name} in seat {index} of {ride.owner.Name}'s {ride.id}`)
	return true, nil
end

-- Out of the vehicle: beside the door (unless they died or left). The driver leaving parks it.
function DrivingService.leave(player: Player, why: string?)
	local ride = seatedIn[player]
	if not ride then
		return
	end
	local index = seatIndex(ride, player) or 1
	seatedIn[player] = nil
	seatedAt[player] = nil
	local humanoid, hrp = humanoidOf(player)
	for _, seat in ride.seats do
		local weld = seat:FindFirstChild("SeatWeld")
		if weld and weld:IsA("Weld") and player.Character and weld.Part1 and weld.Part1:IsDescendantOf(player.Character) then
			weld:Destroy()
		end
	end
	if humanoid then
		humanoid.Sit = false
		local jump = savedJump[player]
		if jump then
			humanoid.JumpPower = jump[1]
			humanoid.JumpHeight = jump[2]
		end
	end
	savedJump[player] = nil
	MovementService.setVehicleSpeed(player, nil)
	if player ~= ride.owner and ride.model.Parent then
		ride.model:RemovePersistentPlayer(player)
	end
	if ride.driver == player then
		ride.driver = nil
		ride.model:SetAttribute("DriverId", 0)
		ride.model:SetAttribute("Brake", false)
		ride.model:SetAttribute("Reverse", false)
		ride.model:SetAttribute("Horn", false)
		ride.model:SetAttribute("Signal", "")
		DrivingService.park(ride)
	end
	if hrp and humanoid and humanoid.Health > 0 and why ~= "Left" and why ~= "Respawn" then
		local spot = exitSpot(ride, index)
		if spot and player.Character then
			player.Character:PivotTo(spot)
		end
	end
	if player.Parent == Players then
		Net.event("DriveUpdate"):FireClient(player, "Seat", nil)
	end
end

----------------------------------------------------------------------------------------------------
-- Making and removing driven vehicles

-- A driven copy of library model `id` for `owner`, parked at `at` (a pivot on the ground). Test
-- vehicles never touch the inventory, the Garage, money or XP.
function DrivingService.spawn(owner: Player, id: string, at: CFrame, test: boolean): Ride?
	local d = Vehicles.driven(id)
	if not d then
		return nil
	end
	local model, root, colliders, seats = rig(d, at)
	if not model or not root then
		return nil
	end
	model.Name = `{d.id}_{owner.UserId}`
	model:SetAttribute("OwnerId", owner.UserId)
	model:SetAttribute("Test", test)
	local ride: Ride = {
		id = d.id,
		driven = d,
		model = model,
		root = root,
		colliders = colliders,
		seats = seats,
		owner = owner,
		test = test,
		driver = nil,
		lastPos = root.Position,
		lastAt = os.clock(),
		over = 0,
		stops = 0,
		fixes = 0,
		stalls = 0,
		safe = nil,
		safeAt = 0,
		requests = {},
	}
	model.Parent = folder
	model:AddPersistentPlayer(owner)
	rides[model] = ride
	-- the level ground under its wheels
	DrivingService.park(ride)
	ride.safe = model:GetPivot()

	for _, d2 in model:GetDescendants() do
		if d2:IsA("ProximityPrompt") and d2.Name == "Enter" then
			d2.Triggered:Connect(function(player: Player)
				DrivingService.enter(player, ride, d2:GetAttribute("Seat") :: number)
			end)
		end
	end
	return ride
end

function DrivingService.remove(ride: Ride)
	for player, r in seatedIn do
		if r == ride then
			DrivingService.leave(player, "Removed")
		end
	end
	rides[ride.model] = nil
	ride.model:Destroy()
end

function DrivingService.ridesOf(owner: Player): { Ride }
	local list = {}
	for _, ride in rides do
		if ride.owner == owner then
			table.insert(list, ride)
		end
	end
	return list
end

-- (Level 11, the vehicle safety rule: docs/gameplay/VEHICLE_SAFETY_RULE.md) Every vehicle out in the
-- world, seated or parked, as a fresh read-only record: changing one changes nothing here. `cframe`
-- and `size` are the whole model's box (GetBoundingBox), so a longer vehicle, or a trailer in the
-- same model later, is covered without any change. A handful of rides, so once a second is cheap.
export type RideView = {
	model: Model,
	root: BasePart,
	id: string, -- the library model (Config/Vehicles.DRIVEN)
	kind: Vehicles.Kind,
	class: Vehicles.Class,
	owner: Player,
	test: boolean, -- a tester's vehicle (the Drive test panel)
	driven: boolean, -- someone is in the driver's seat
	seated: boolean, -- someone is in any seat
	moving: boolean, -- faster than walking pace
	cframe: CFrame,
	size: Vector3,
}

function DrivingService.rides(): { RideView }
	local list: { RideView } = {}
	for model, ride in rides do
		if model.Parent then
			local seated = false
			for _, seat in ride.seats do
				if seat.Occupant then
					seated = true
					break
				end
			end
			local cframe, size = model:GetBoundingBox()
			table.insert(list, {
				model = model,
				root = ride.root,
				id = ride.id,
				kind = ride.driven.kind,
				class = ride.driven.class,
				owner = ride.owner,
				test = ride.test,
				driven = ride.driver ~= nil,
				seated = seated,
				moving = not ride.root.Anchored and ride.root.AssemblyLinearVelocity.Magnitude > 4,
				cframe = cframe,
				size = size,
			})
		end
	end
	return list
end

-- A door prompt: the owner drives or sits; anyone else asks the owner first.
function DrivingService.enter(player: Player, ride: Ride, index: number)
	if not rides[ride.model] or type(index) ~= "number" then
		return
	end
	if player == ride.owner then
		local ok, why = DrivingService.sit(player, ride, index)
		local asked = ride.driven.seats[index]
		if not ok and why == "That seat is taken" and asked then
			-- through the same door: the middle seat of that row
			for i, s in ride.driven.seats do
				if math.abs(s.x) <= 0.5 and math.abs(s.z - asked.z) < 1 then
					ok, why = DrivingService.sit(player, ride, i)
					break
				end
			end
		end
		if not ok and why then
			notice(player, why)
		end
		return
	end
	if index == 1 then
		notice(player, "Only its owner drives it")
		return
	end
	if ride.owner.Parent ~= Players then
		return
	end
	ride.requests[player] = { seat = index, at = os.clock() }
	Net.event("DriveUpdate"):FireClient(ride.owner, "Request", { userId = player.UserId, name = player.DisplayName })
	notice(player, `Asked {ride.owner.DisplayName} for a ride`)
end

-- The owner's answer to a ride request: seat them in the seat they asked for, or any free one.
local function answer(owner: Player, userId: unknown, yes: unknown)
	if type(userId) ~= "number" or type(yes) ~= "boolean" then
		return
	end
	local asker = Players:GetPlayerByUserId(userId)
	if not asker then
		return
	end
	for _, ride in rides do
		local req = ride.requests[asker]
		if ride.owner == owner and req then
			ride.requests[asker] = nil
			if not yes then
				notice(asker, `{owner.DisplayName} said no this time`)
				return
			end
			if os.clock() - req.at > REQUEST_SECONDS then
				return
			end
			local order = { req.seat }
			for i = 2, #ride.seats do
				if i ~= req.seat then
					table.insert(order, i)
				end
			end
			for _, i in order do
				if not ride.seats[i].Occupant then
					local ok, why = DrivingService.sit(asker, ride, i)
					if not ok and why then
						notice(asker, why)
					end
					return
				end
			end
			notice(asker, "No free seat")
			return
		end
	end
end

----------------------------------------------------------------------------------------------------
-- The checks, 4 times a second

local function check()
	local now = os.clock()
	for model, ride in rides do
		if not model.Parent or ride.owner.Parent ~= Players then
			DrivingService.remove(ride)
			continue
		end
		for asker, req in ride.requests do
			if now - req.at > REQUEST_SECONDS or asker.Parent ~= Players then
				ride.requests[asker] = nil
			end
		end
		-- someone no longer in their seat (they died, or the seat weld broke) is taken out
		for player, r in seatedIn do
			if r == ride and now - (seatedAt[player] or 0) > 1 and not seatIndex(ride, player) then
				DrivingService.leave(player, "Seat")
			end
		end
		local driver = ride.driver
		if not driver then
			continue
		end
		local d = ride.driven
		local root = ride.root
		if root.Anchored then
			ride.lastPos = root.Position
			ride.lastAt = now
			continue
		end
		-- who moves it: the driver, always
		local ok, owner = pcall(root.GetNetworkOwner, root)
		if ok and owner ~= driver then
			ride.fixes += 1
			root:SetNetworkOwner(driver)
		end
		if root.ReceiveAge > STALE_SECONDS then
			-- (a vehicle standing still sends nothing either: only a moving one's silence is a stall)
			if root.AssemblyLinearVelocity.Magnitude > 2 then
				ride.stalls += 1
				model:SetAttribute("Stalls", ride.stalls)
			end
			continue
		end
		local p = root.Position
		local dt = math.max(now - ride.lastAt, 1e-3)
		local flat = Vector3.new(p.X - ride.lastPos.X, 0, p.Z - ride.lastPos.Z).Magnitude
		ride.lastPos = p
		ride.lastAt = now
		if flat > d.limit * dt + JUMP then
			stop(ride, `a jump of {math.floor(flat)} studs`)
		elseif flat / dt > d.limit then
			ride.over += 1
			if ride.over >= OVER_CHECKS then
				stop(ride, `{math.floor(flat / dt)} studs/s, over its limit of {d.limit}`)
			end
		else
			ride.over = 0
		end
		if p.Y < -40 or Vector3.new(p.X, 0, p.Z).Magnitude > 4000 then
			DrivingService.reset(ride, "off the map")
		end
		-- remember the last spot it was upright and slow on
		local up = root.CFrame.UpVector.Y
		if up > 0.9 and flat / dt < 20 and now - ride.safeAt > 2 then
			ride.safe = levelAt(ride, model:GetPivot().Position, flatLook(model:GetPivot()))
			ride.safeAt = now
		end
		model:SetAttribute("Stops", ride.stops)
		model:SetAttribute("Fixes", ride.fixes)
		model:SetAttribute("Stalls", ride.stalls)
	end
end

----------------------------------------------------------------------------------------------------

function DrivingService.Init()
	folder = Instance.new("Folder")
	folder.Name = "DrivenVehicles"
	folder.Parent = Workspace
end

function DrivingService.Start()
	-- (closed work areas) every vehicle out, parked or driven
	WorkBarrierService.addSource(function()
		local list = {}
		for model, ride in rides do
			if model.Parent then
				local driver = ride.driver
				table.insert(list, {
					key = model :: Instance,
					bodies = bodies(ride),
					setPass = function(passing: boolean)
						for _, box in ride.colliders do
							box.CollisionGroup = if passing
								then CollisionService.VEHICLES_LEAVING
								else CollisionService.VEHICLES
						end
					end,
					tell = if driver
						then function(text: string)
							notice(driver, text)
						end
						else nil,
				})
			end
		end
		return list
	end)
	-- lamps and the horn change often; getting out, resetting and answering have their own allowance
	local looks = RateLimiter.new(24, 12)
	local asks = RateLimiter.new(6, 2)
	Net.event("DriveAction").OnServerEvent:Connect(function(player: Player, action: unknown, a: unknown, b: unknown)
		if type(action) ~= "string" then
			return
		end
		local limiter = if action == "Lamps" or action == "Horn" then looks else asks
		if not limiter:allow(player) then
			return
		end
		local ride = seatedIn[player]
		if action == "GetOut" then
			if ride then
				DrivingService.leave(player, "GetOut")
			end
		elseif action == "Answer" then
			answer(player, a, b)
		elseif ride and ride.driver == player then
			if action == "Reset" then
				if not DrivingService.reset(ride, "the driver asked") then
					notice(player, "No clear spot nearby")
				end
			elseif action == "Lamps" and type(a) == "table" then
				local t = a :: any
				ride.model:SetAttribute("Lights", t.lights == true)
				ride.model:SetAttribute("Brake", t.brake == true)
				ride.model:SetAttribute("Reverse", t.reverse == true)
				local signal = t.signal
				ride.model:SetAttribute("Signal", if signal == "Left" or signal == "Right" or signal == "Hazard" then signal else "")
			elseif action == "Horn" then
				ride.model:SetAttribute("Horn", a == true)
			end
		end
	end)

	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc >= CHECK_SECONDS then
			acc = 0
			check()
		end
	end)

	local function watch(player: Player)
		player.CharacterRemoving:Connect(function()
			DrivingService.leave(player, "Respawn")
		end)
	end
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		DrivingService.leave(player, "Left")
		for _, ride in DrivingService.ridesOf(player) do
			DrivingService.remove(ride)
		end
		savedJump[player] = nil
		looks:forget(player)
		asks:forget(player)
	end)
end

return DrivingService
