--!strict
-- (Level 14) The working forklifts, on the server (docs/world/FORKLIFT_DRIVING_PROPOSAL.md; the calls and
-- events were agreed with Gameplay, 2026-12-26). It needs none of Gameplay's services: the course and the
-- forklift jobs hold a forklift with `begin`, say what goes where with `aim` and `accepts`, hear what
-- happened through `onEvent`, and let go with `finish`.
--
--   * Every player gets their own forklift and their own pallets, so nobody waits for or blocks anyone else.
--     Forklifts pass through each other and through people. Only the player it's for can get in.
--   * The driver's device moves it (Util/ForkliftDrive), and the server checks: where it is and how fast it
--     got there, the forks' height, and every pallet picked up or set down (Util/ForkliftWork). The server
--     keeps the only real list of what stands where.
--   * Stops in a marked box, and leaving one, come from the server's own look at it.
--   * Nothing is saved, and nothing here pays or fails anyone.
--   * Who may drive one isn't decided here: whoever calls `begin` has checked it.
--
-- A forklift is a copy of the approved model (ServerStorage.GrindLineAssets), rigged here: one unseen part at
-- the middle of its drive axle, with everything else on it. It has no collisions of its own, because its
-- driving never goes where it doesn't fit.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Forklifts = require(ReplicatedStorage.Shared.Config.Forklifts)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Net = require(ReplicatedStorage.Shared.Net)
local ForkliftDrive = require(ReplicatedStorage.Shared.Util.ForkliftDrive)
local ForkliftWork = require(ReplicatedStorage.Shared.Util.ForkliftWork)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local DrivingService = require(script.Parent.DrivingService)
local MovementService = require(script.Parent.MovementService)
local VehicleService = require(script.Parent.VehicleService)

local ForkliftService = {}

-- The model to copy: the better-looking one once Julie has approved it, else the one parked in the warehouses.
local MODELS = { "WorkingForklift", "AcademyForklift" }
local CHECK_SECONDS = 0.2
local REACH = 14 -- studs from the seat to get in
local FAR = 2 -- studs between where the driver says it is and where the server sees it
local JUMP = 6 -- studs more than it can drive in one check: a jump the game didn't make
local ROOM = 0.75 -- studs all round that make a spot a clear one, for Reset
local OUTSIDE = 1.5 -- studs over the work area's edge before it's put back
local SPEED_LIMIT = Forklifts.HANDLING.topSpeed * 1.5

export type Event = {
	kind: string, -- GotIn, GotOut, Stopped, Left, Forks, PickedUp, SetDown, WentBack, Bumped, Gone
	first: boolean?,
	box: string?,
	height: string?, -- "Down", "Carry" or "Shelf1". GotOut always means they're coming down too
	pallet: string?,
	from: string?,
	place: string?,
	square: number?, -- 0 to 1
}

type Session = {
	player: Player,
	name: string, -- the building's
	building: Forklifts.Building,
	stops: { ForkliftDrive.Stop },
	work: ForkliftWork.Work,
	aim: { pallet: string?, to: string }?,
	model: Model,
	root: BasePart,
	seat: Seat,
	driving: boolean,
	begun: boolean, -- they've been in it since `begin`
	stop: number, -- where the forks were last sent, from which height, and when
	liftFrom: number,
	liftAt: number,
	reached: number?, -- the last stop the forks came to rest at
	last: ForkliftDrive.Pose,
	lastAt: number,
	clear: ForkliftDrive.Pose, -- the last clear spot
	watch: ForkliftWork.Watch,
	jump: { number }?,
	bumpedAt: number,
	test: boolean, -- from the testers' panel, not a course or a job
}

local sessions: { [Player]: Session } = {}
local open: () -> ()
local callbacks: { (player: Player, event: Event) -> () } = {}
local folder: Folder? = nil -- (none until a forklift's first needed)

local function tell(player: Player, kind: string, data: any?)
	if player.Parent == Players then
		Net.event("ForkliftUpdate"):FireClient(player, kind, data)
	end
end

local function happened(player: Player, event: Event)
	for _, callback in callbacks do
		task.spawn(callback, player, event)
	end
end

local function humanoidOf(player: Player): (Humanoid?, BasePart?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	return humanoid, if hrp and hrp:IsA("BasePart") then hrp else nil
end

----------------------------------------------------------------------------------------------------
-- The forklift itself
----------------------------------------------------------------------------------------------------
-- A pose on a building's floor as a CFrame: the drive axle's middle, at the floor, looking ahead.
local function frame(b: Forklifts.Building, pose: ForkliftDrive.Pose): CFrame
	local world = { area = b.area, solids = {}, rises = b.rises }
	local at = Vector3.new(pose.x, b.floor + ForkliftDrive.floorAt(world, pose.x, pose.z), pose.z)
	return CFrame.lookAt(at, at + Vector3.new(math.cos(pose.heading), 0, math.sin(pose.heading)))
end

local function poseOf(cf: CFrame): ForkliftDrive.Pose
	local look = cf.LookVector
	return { x = cf.X, z = cf.Z, heading = math.atan2(look.Z, look.X) }
end

-- The copied model's drive axle on the floor, looking ahead, from its wheels: the big ones are in front.
local function axleOf(model: Model): CFrame?
	local big, small, nBig, nSmall, floor = Vector3.zero, Vector3.zero, 0, 0, math.huge
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Name == "Tyre" then
			local tall = math.max(p.Size.Y, p.Size.Z)
			floor = math.min(floor, p.Position.Y - tall / 2)
			if tall > 1.7 then
				big += p.Position
				nBig += 1
			else
				small += p.Position
				nSmall += 1
			end
		end
	end
	if nBig == 0 or nSmall == 0 then
		return nil
	end
	big /= nBig
	small /= nSmall
	local at = Vector3.new(big.X, floor, big.Z)
	return CFrame.lookAt(at, at + Vector3.new(big.X - small.X, 0, big.Z - small.Z))
end

-- A joint each screen moves by itself (the forks, the mast's inner channels, the wheels).
local function joint(root: BasePart, name: string, at: CFrame, parts: { BasePart })
	local base = Instance.new("Part")
	base.Name = name
	base.Size = Vector3.new(0.2, 0.2, 0.2)
	base.Transparency = 1
	base.CFrame = at
	base.Parent = root.Parent
	table.insert(parts, base)
	for _, p in parts do
		if p ~= base then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = base
			weld.Part1 = p
			weld.Parent = p
		end
	end
	local motor = Instance.new("Motor6D")
	motor.Name = name
	motor.Part0 = root
	motor.Part1 = base
	motor.C0 = root.CFrame:ToObjectSpace(at)
	motor.Parent = root
end

local function rig(player: Player, at: CFrame): (Model?, BasePart?, Seat?)
	local assets = ServerStorage:FindFirstChild("GrindLineAssets")
	local source: Instance? = nil
	for _, name in MODELS do
		source = source or (assets and assets:FindFirstChild(name))
	end
	if not source or not source:IsA("Model") then
		warn("[Forklift] no forklift model in GrindLineAssets")
		return nil, nil, nil
	end
	local model = source:Clone()
	local axle = axleOf(model)
	if not axle then
		warn("[Forklift] the model has no wheels to go by")
		model:Destroy()
		return nil, nil, nil
	end
	model.Name = `Forklift_{player.UserId}`

	local root = Instance.new("Part")
	root.Name = "Axle"
	root.Size = Vector3.new(3, 1, 4)
	root.Transparency = 1
	root.CFrame = axle
	root.Anchored = true
	root.RootPriority = 127 -- (seated or not, this is the part that's moved)
	root.Parent = model
	model.PrimaryPart = root
	model.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer

	local forks, channels = {}, {}
	local wheels: { [string]: { at: Vector3, parts: { BasePart } } } = {}
	local rest: { BasePart } = {}
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p ~= root then
			local where = axle:PointToObjectSpace(p.Position)
			if p.Parent and p.Parent.Name == "Carriage" then
				table.insert(forks, p)
			elseif p.Name == "InnerChannel" then
				table.insert(channels, p)
			elseif p.Name == "Tyre" or p.Name == "Hub" then
				local name = `{if where.Z < 1.5 then "Front" else "Rear"}{if where.X < 0 then "L" else "R"}`
				local w = wheels[name] or { at = p.Position, parts = {} }
				wheels[name] = w
				table.insert(w.parts, p)
			else
				table.insert(rest, p)
			end
		end
	end
	for _, p in rest do
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = p
		weld.Parent = p
	end
	joint(root, "Forks", axle, forks)
	joint(root, "Channels", axle, channels)
	for name, w in wheels do
		joint(root, name, axle.Rotation + w.at, w.parts)
	end

	-- the seat, and the way in at the left side
	local seat = Instance.new("Seat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(1.6, 0.2, 1.6)
	seat.CFrame = axle * CFrame.new(0, 3.45, 2.5)
	seat.Transparency = 1
	seat.Parent = model
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = seat
	weld.Parent = seat
	local side = Instance.new("Attachment")
	side.Name = "Step"
	side.CFrame = CFrame.new(-2.2, 3, 1)
	side.Parent = root
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Enter"
	prompt.ActionText = "Drive"
	prompt.ObjectText = "Forklift"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Parent = side

	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.Massless = p ~= root
			if p ~= root then
				p.Anchored = false
			end
		end
	end
	model:SetAttribute("OwnerId", player.UserId)
	model:SetAttribute("Lift", 0) -- the height the forks are going to
	model:SetAttribute("Carrying", "")
	model:SetAttribute("Horn", false)
	model:SetAttribute("Driven", false) -- (everyone else sees it once it's been driven)
	model:PivotTo(at)
	return model, root, seat
end

-- Stands it at a pose, empty or driven. While it's driven the driver's screen puts it there too.
local function stand(s: Session, pose: ForkliftDrive.Pose)
	s.root.Anchored = true
	s.root.CFrame = frame(s.building, pose)
	s.last = pose
	s.lastAt = os.clock()
	s.watch.still = 0
	if s.driving then
		s.root.Anchored = false
		s.root:SetNetworkOwner(s.player)
	end
	tell(s.player, "Move", pose)
end

local function sendForks(s: Session, stop: number)
	local loaded = s.work.carrying ~= nil
	s.liftFrom = ForkliftService.liftOf(s)
	s.liftAt = os.clock()
	s.stop = stop
	s.model:SetAttribute("Lift", ForkliftDrive.stopHeight(s.stops[stop], loaded))
end

-- Where the forks should be by now.
function ForkliftService.liftOf(s: any): number
	local want = ForkliftDrive.stopHeight(s.stops[s.stop], s.work.carrying ~= nil)
	local far = (os.clock() - s.liftAt) * Forklifts.HANDLING.liftSpeed
	return if want > s.liftFrom then math.min(want, s.liftFrom + far) else math.max(want, s.liftFrom - far)
end

----------------------------------------------------------------------------------------------------
-- The pallets
----------------------------------------------------------------------------------------------------
-- What stands where, to the driver. `said`: the pallet that just moved, for its little settling.
local function sendWork(s: Session, said: string?)
	local at: { [string]: string } = {}
	for id, p in s.work.pallets do
		if p.at then
			at[id] = p.at
		end
	end
	s.model:SetAttribute("Carrying", s.work.carrying or "")
	tell(s.player, "Work", { pallets = at, carrying = s.work.carrying, stop = s.stop, said = said })
end

local function wentBack(s: Session, events: { ForkliftWork.Event })
	if #events == 0 then
		return
	end
	sendWork(s)
	for _, e in events do
		happened(s.player, { kind = "WentBack", pallet = e.pallet })
	end
end

-- Where the driver says it is, if that's near where the server sees it. Its own last word is a moment old.
local function claimed(s: Session, data: unknown): (ForkliftDrive.Pose?, number)
	if type(data) ~= "table" then
		return nil, 0
	end
	local t = data :: any
	for _, key in { "x", "z", "heading", "lift" } do
		if type(t[key]) ~= "number" or t[key] ~= t[key] or math.abs(t[key]) == math.huge then
			return nil, 0
		end
	end
	local seen = poseOf(s.root.CFrame)
	if
		(t.x - seen.x) ^ 2 + (t.z - seen.z) ^ 2 > FAR * FAR
		or math.cos(t.heading - seen.heading) < math.cos(math.rad(20))
		or math.abs(t.lift - ForkliftService.liftOf(s)) > 1.2
	then
		return nil, 0
	end
	local pose = { x = t.x, z = t.z, heading = t.heading }
	local world = { area = s.building.area, solids = {}, rises = s.building.rises }
	return pose, t.lift + ForkliftDrive.floorAt(world, pose.x, pose.z)
end

-- Is there room all round it here, with what it's carrying and the pallets as they stand?
local function roomy(s: Session, pose: ForkliftDrive.Pose, lift: number): boolean
	local solids = table.clone(s.building.solids) :: { ForkliftDrive.Solid }
	for _, p in ForkliftWork.solids(s.work) do
		table.insert(solids, p)
	end
	local world = { area = s.building.area, solids = solids, rises = s.building.rises }
	return ForkliftDrive.roomy(world, pose, lift, if s.work.carrying then Forklifts.LOAD else nil, ROOM)
end

----------------------------------------------------------------------------------------------------
-- In and out
----------------------------------------------------------------------------------------------------
local function getOut(s: Session, why: string?)
	if not s.driving then
		return
	end
	s.driving = false
	local pose = poseOf(s.root.CFrame)
	s.root.Anchored = true
	s.root.CFrame = frame(s.building, pose) -- level, wherever it stopped
	local humanoid, hrp = humanoidOf(s.player)
	local weld = s.seat:FindFirstChild("SeatWeld")
	if weld then
		weld:Destroy()
	end
	if humanoid then
		humanoid.Sit = false
		if s.jump then
			humanoid.JumpPower = s.jump[1]
			humanoid.JumpHeight = s.jump[2]
		end
	end
	s.jump = nil
	MovementService.setVehicleSpeed(s.player, nil)
	s.model:SetAttribute("Horn", false)
	-- a pallet on the forks goes back to where it was picked up, and the forks come down
	local back = if s.work.carrying then ForkliftWork.putBack(s.work) else nil
	sendForks(s, 1)
	s.reached = 1
	if hrp and humanoid and humanoid.Health > 0 and why ~= "Left" and why ~= "Respawn" and s.player.Character then
		s.player.Character:PivotTo(ForkliftService.besides(s, humanoid, hrp))
	end
	tell(s.player, "Out")
	if back then
		wentBack(s, { back })
	end
	happened(s.player, { kind = "GotOut" })
end

-- The first of these places round it with room for someone to stand: on the work floor, nothing solid there
-- and no pallet (those are only on the driver's screen, so the map doesn't know them).
local function clearSpot(s: any, up: number, offsets: { Vector3 }): Vector3?
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.RespectCanCollide = true
	local skip: { Instance } = { s.model }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(skip, p.Character)
		end
	end
	params.FilterDescendantsInstances = skip
	local pallets = ForkliftWork.solids(s.work)
	for _, off in offsets do
		local p = s.root.CFrame * off
		local inside = false
		for _, r in s.building.area do
			inside = inside or (p.X > r.x0 + 1 and p.X < r.x1 - 1 and p.Z > r.z0 + 1 and p.Z < r.z1 - 1)
		end
		for _, l in pallets do
			local reach = math.max(l.hx, l.hz) + 1.2
			if math.abs(p.X - l.x) < reach and math.abs(p.Z - l.z) < reach then
				inside = false
			end
		end
		local spot = p + Vector3.new(0, up, 0)
		if inside and #Workspace:GetPartBoundsInBox(CFrame.new(spot + Vector3.new(0, 0.4, 0)), Vector3.new(2.2, 4.2, 2.2), params) == 0 then
			return spot
		end
	end
	return nil
end

-- Beside the seat: the left side, the right, behind it, else where the bay is.
function ForkliftService.besides(s: any, humanoid: Humanoid, hrp: BasePart): CFrame
	local up = humanoid.HipHeight + hrp.Size.Y / 2
	local spot = clearSpot(s, up, { Vector3.new(-3.6, 0, 1), Vector3.new(3.6, 0, 1), Vector3.new(0, 0, 7.6), Vector3.new(-3.6, 0, 4.5), Vector3.new(3.6, 0, 4.5) })
	if spot then
		return CFrame.lookAt(spot, spot + s.root.CFrame.LookVector)
	end
	local bay = frame(s.building, s.building.bay)
	return bay * CFrame.new(-3.8, up, 1)
end

local function getIn(player: Player, s: Session)
	local humanoid, hrp = humanoidOf(player)
	if player ~= s.player or s.driving or not humanoid or not hrp or humanoid.Health <= 0 then
		return
	elseif DrivingService.isSeated(player) or s.seat.Occupant or (hrp.Position - s.seat.Position).Magnitude > REACH then
		return
	end
	if VehicleService.isRiding(player) then
		VehicleService.getOff(player)
	end
	s.jump = { humanoid.JumpPower, humanoid.JumpHeight }
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	s.seat:Sit(humanoid)
	s.driving = true
	s.lastAt = os.clock()
	s.last = poseOf(s.root.CFrame)
	MovementService.setVehicleSpeed(player, Forklifts.HANDLING.topSpeed, SPEED_LIMIT)
	s.root.Anchored = false
	s.root:SetNetworkOwner(player)
	s.model:SetAttribute("Driven", true)
	tell(player, "Move", s.last)
	tell(player, "In")
	local first = not s.begun
	s.begun = true
	happened(player, { kind = "GotIn", first = first })
end

----------------------------------------------------------------------------------------------------
-- What Gameplay calls
----------------------------------------------------------------------------------------------------
local function inUse(building: string): number
	local n = 0
	for _, s in sessions do
		n += if s.name == building then 1 else 0
	end
	return n
end

function ForkliftService.isFree(building: string): boolean
	local b = Forklifts.BUILDINGS[building]
	return Levels.FORKLIFTS and b ~= nil and inUse(building) < b.most
end

function ForkliftService.isUsing(player: Player): boolean
	return sessions[player] ~= nil
end

-- Are they in its seat?
function ForkliftService.isDriving(player: Player): boolean
	local s = sessions[player]
	return s ~= nil and s.driving
end

-- Runs callback(player, event) for everything that happens. For good: there's no way to stop it.
function ForkliftService.onEvent(callback: (player: Player, event: Event) -> ())
	table.insert(callbacks, callback)
end

-- The trailer is open only while they have a forklift there, and a closed, solid box after: someone who has
-- walked into it comes out beside the bay. (Whoever was driving has been put beside the forklift already.)
local function outOfTrailer(s: Session)
	local t = s.building.trailer
	local humanoid, hrp = humanoidOf(s.player)
	local character = s.player.Character
	if not t or not humanoid or not hrp or not character or humanoid.Health <= 0 then
		return
	end
	local p, up = hrp.Position, hrp.Position.Y - s.building.floor
	if p.X > t.x0 - 1 and p.X < t.x1 + 1 and p.Z > t.z0 - 1.5 and p.Z < t.z1 + 1 and up > 0 and up < t.ceiling + 1 then
		character:PivotTo(frame(s.building, s.building.bay) * CFrame.new(-3.8, humanoid.HipHeight + hrp.Size.Y / 2, 1))
	end
end

function ForkliftService.finish(player: Player)
	local s = sessions[player]
	if not s then
		return
	end
	getOut(s, if player.Parent == Players then "Finish" else "Left")
	if player.Parent == Players then
		outOfTrailer(s)
	end
	sessions[player] = nil
	s.model:Destroy()
	tell(player, "End")
end

-- begin: holds a forklift for a player, in its bay, with `load`'s pallets at their places. Again while they have
-- one: the new pallets, and the forklift back in its bay (they stay in the seat). False: none is free, or
-- the list has a mistake in it, and then nothing has changed.
local function hold(player: Player, building: string, load: { { pallet: string, at: string } }, test: boolean): boolean
	local b = Forklifts.BUILDINGS[building]
	if not b or player.Parent ~= Players then
		return false
	end
	local pallets = {}
	for _, p in load do
		table.insert(pallets, { id = p.pallet, at = p.at })
	end
	local work, why = ForkliftWork.new(b.places, pallets, Forklifts.LOAD)
	if not work then
		warn(`[Forklift] {building}: {why}`)
		return false
	end
	local s = sessions[player]
	if s and s.name ~= building then
		if inUse(building) >= b.most then
			return false
		end
		ForkliftService.finish(player)
		s = nil :: any
	end
	if s then
		s.work = work
		s.aim = nil
		s.watch = { box = nil, still = 0 }
		s.stop, s.liftFrom, s.liftAt, s.reached = 1, 0, 0, 1
		s.model:SetAttribute("Lift", 0)
		s.model:SetAttribute("Carrying", "")
		s.begun = s.driving
	else
		if inUse(building) >= b.most then
			return false
		end
		open()
		local model, root, seat = rig(player, frame(b, b.bay))
		if not model or not root or not seat then
			return false
		end
		s = {
			player = player,
			name = building,
			building = b,
			stops = Forklifts.stops(b.shelf) :: any,
			work = work,
			aim = nil,
			model = model,
			root = root,
			seat = seat,
			driving = false,
			begun = false,
			stop = 1,
			liftFrom = 0,
			liftAt = 0,
			reached = 1,
			last = b.bay,
			lastAt = os.clock(),
			clear = b.bay,
			watch = { box = nil, still = 0 },
			jump = nil,
			bumpedAt = 0,
			test = test,
		}
		sessions[player] = s
		model.Parent = folder
		model:AddPersistentPlayer(player)
		local prompt = root:FindFirstChild("Enter", true)
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt.Triggered:Connect(function(who: Player)
				local now = sessions[who]
				if now and now.model == model then
					getIn(who, now)
				end
			end)
		end
	end
	local at: { [string]: string } = {}
	for _, p in pallets do
		at[p.id] = p.at
	end
	s.clear = b.bay
	tell(player, "Begin", { building = building, model = s.model, name = s.model.Name, pallets = at })
	stand(s, b.bay)
	return true
end

function ForkliftService.begin(player: Player, building: string, load: { { pallet: string, at: string } }): boolean
	if not Levels.FORKLIFTS then
		return false
	end
	local s = sessions[player]
	if s and s.test then -- (the real thing comes before a test)
		ForkliftService.finish(player)
		happened(player, { kind = "Gone" })
	end
	return hold(player, building, load, false)
end

-- The same for the testers' panel (DriveTestService, which checks who's asking), with the switch off too.
function ForkliftService.test(player: Player, building: string, load: { { pallet: string, at: string } }): boolean
	local s = sessions[player]
	return (s == nil or s.test) and hold(player, building, load, true)
end

-- Where a player who's been given a forklift stands to get in, facing it: in front of it, else at its side
-- (two of the bays face a wall).
function ForkliftService.beside(player: Player): CFrame?
	local s = sessions[player]
	local humanoid, hrp = humanoidOf(player)
	if not s or s.driving or not humanoid or not hrp then
		return nil
	end
	local up = humanoid.HipHeight + hrp.Size.Y / 2
	local spot = clearSpot(s, up, { Vector3.new(0, 0, -7.5), Vector3.new(-3.8, 0, -3.5), Vector3.new(3.8, 0, -3.5), Vector3.new(-4, 0, 1), Vector3.new(4, 0, 1), Vector3.new(0, 0, 7.6) })
	if not spot then
		return ForkliftService.besides(s, humanoid, hrp)
	end
	return CFrame.lookAt(spot, Vector3.new(s.seat.Position.X, spot.Y, s.seat.Position.Z))
end

-- What the markers show next: a pallet and its place, or a marked box. Nil: nothing.
function ForkliftService.aim(player: Player, aim: { pallet: string?, to: string }?)
	local s = sessions[player]
	if not s then
		return
	end
	if aim and not s.building.places[aim.to] and not s.building.boxes[aim.to] then
		warn(`[Forklift] {s.name} has no place or box called {aim.to}`)
		aim = nil
	end
	s.aim = aim
	tell(player, "Aim", aim)
end

-- Where each pallet may be set down from now on.
function ForkliftService.accepts(player: Player, accepts: { [string]: string })
	local s = sessions[player]
	if s then
		s.work.accepts = table.clone(accepts)
		tell(player, "Accepts", accepts)
	end
end

-- One pallet back to where it started; or all of them, and the forklift to its bay.
function ForkliftService.putBack(player: Player, pallet: string?)
	local s = sessions[player]
	if not s then
		return
	end
	if pallet then
		local e = ForkliftWork.sendBack(s.work, pallet)
		if e then
			wentBack(s, { e })
		end
		return
	end
	local events = ForkliftWork.reset(s.work)
	sendForks(s, 1)
	stand(s, s.building.bay)
	sendWork(s)
	wentBack(s, events)
end

----------------------------------------------------------------------------------------------------
-- What the driver asks for
----------------------------------------------------------------------------------------------------
local ACTIONS: { [string]: (s: Session, a: unknown) -> () } = {
	GetOut = function(s)
		getOut(s, "GetOut")
	end,
	Lift = function(s, a)
		if type(a) == "number" and s.stops[a] and a ~= s.stop and not (s.work.carrying and s.stops[a].floor) then
			sendForks(s, a)
			s.reached = nil
		end
	end,
	-- they've come to rest there (they wait at anything in the way, so only the driver's screen knows)
	Forks = function(s, a)
		if a ~= s.stop or s.reached == a then
			return
		end
		local want = ForkliftDrive.stopHeight(s.stops[s.stop], s.work.carrying ~= nil)
		if math.abs(ForkliftService.liftOf(s) - want) > 1.2 then
			return
		end
		s.reached = s.stop
		local stop = s.stops[s.stop]
		happened(s.player, { kind = "Forks", height = if stop.floor then "Down" else stop.name })
	end,
	PickUp = function(s, a)
		local pose, height = claimed(s, a)
		local e, why = nil, "Try that again" :: string?
		if pose then
			e, why = ForkliftWork.pickUp(s.work, pose, height)
		end
		if not e then
			sendWork(s) -- (the driver's screen was waiting for the answer)
			tell(s.player, "Notice", why)
			return
		end
		if s.stops[s.stop].floor then
			sendForks(s, 2) -- off the floor, to carrying height
		else
			sendForks(s, s.stop) -- a little over its shelf
		end
		s.reached = nil
		sendWork(s, e.pallet)
		happened(s.player, { kind = "PickedUp", pallet = e.pallet, from = e.place })
	end,
	SetDown = function(s, a)
		local pose, height = claimed(s, a)
		local e, why = nil, "Try that again" :: string?
		if pose then
			e, why = ForkliftWork.setDown(s.work, pose, height)
		end
		if not e then
			sendWork(s)
			tell(s.player, "Notice", why)
			return
		end
		sendForks(s, if s.stops[s.stop].name == "Carry" then 1 else s.stop)
		s.reached = nil
		sendWork(s, e.pallet)
		happened(s.player, { kind = "SetDown", pallet = e.pallet, place = e.place, square = e.neat })
	end,
	PutBack = function(s)
		local e = ForkliftWork.putBack(s.work)
		if e then
			sendForks(s, s.stop)
			wentBack(s, { e })
		else
			tell(s.player, "Notice", "Nothing to put back")
		end
	end,
	-- stuck: back to its last clear spot, with whatever it's carrying. Already there: to its bay
	Reset = function(s)
		local now = poseOf(s.root.CFrame)
		local to = s.clear
		local moved = (now.x - to.x) ^ 2 + (now.z - to.z) ^ 2 > 1 or math.cos(now.heading - to.heading) < math.cos(math.rad(10))
		if s.work.carrying == nil then
			sendForks(s, 1)
		elseif s.stops[s.stop].name ~= "Carry" then
			sendForks(s, 2)
		end
		s.reached = nil
		stand(s, if moved and roomy(s, to, ForkliftService.liftOf(s)) then to else s.building.bay)
		sendWork(s)
	end,
	Horn = function(s, a)
		s.model:SetAttribute("Horn", a == true)
	end,
	Bumped = function(s)
		local now = os.clock()
		if now - s.bumpedAt > 1 then
			s.bumpedAt = now
			happened(s.player, { kind = "Bumped" })
		end
	end,
}

----------------------------------------------------------------------------------------------------
-- The server's own look, five times a second
----------------------------------------------------------------------------------------------------
local function outside(b: Forklifts.Building, x: number, z: number): boolean
	for _, r in b.area do
		if x > r.x0 - OUTSIDE and x < r.x1 + OUTSIDE and z > r.z0 - OUTSIDE and z < r.z1 + OUTSIDE then
			return false
		end
	end
	return true
end

local function check(s: Session, now: number)
	if not s.model.Parent then
		-- (something removed it: let go, and say so)
		local player = s.player
		ForkliftService.finish(player)
		happened(player, { kind = "Gone" })
		return
	end
	if not s.driving then
		return
	end
	local humanoid = humanoidOf(s.player)
	if not humanoid or s.seat.Occupant ~= humanoid then
		if now - s.lastAt > 1 then
			getOut(s, "Seat")
		end
		return
	end
	local root = s.root
	local ok, owner = pcall(root.GetNetworkOwner, root)
	if ok and owner ~= s.player then
		root:SetNetworkOwner(s.player)
	end
	local pose = poseOf(root.CFrame)
	local dt = math.max(now - s.lastAt, 1e-3)
	local far = math.sqrt((pose.x - s.last.x) ^ 2 + (pose.z - s.last.z) ^ 2)
	local lifted = math.abs(root.Position.Y - frame(s.building, pose).Y)
	if far > SPEED_LIMIT * dt + JUMP or outside(s.building, pose.x, pose.z) or lifted > 3 then
		stand(s, s.last)
		return
	end
	local turned = math.abs((pose.heading - s.last.heading + math.pi) % (2 * math.pi) - math.pi)
	local still = far < 0.1 and turned < math.rad(1)
	s.last = pose
	s.lastAt = now
	if not still and roomy(s, pose, ForkliftService.liftOf(s)) then
		s.clear = pose
	end
	local box, left = ForkliftWork.watch(s.watch, pose, still, s.building.boxes, dt)
	if left then
		happened(s.player, { kind = "Left", box = left })
	end
	if box then
		happened(s.player, { kind = "Stopped", box = box })
	end
end

-- The folder they stand in, and the regular look at them: from the first one on. Screens wait for the
-- folder too (ForkliftController), so until then there's nothing of the forklifts running anywhere.
function open()
	if folder then
		return
	end
	local f = Instance.new("Folder")
	f.Name = "Forklifts"
	f.Parent = Workspace
	folder = f
	local acc = 0
	RunService.Heartbeat:Connect(function(dt)
		acc += dt
		if acc >= CHECK_SECONDS then
			acc = 0
			local now = os.clock()
			for _, s in table.clone(sessions) do
				check(s, now)
			end
		end
	end)
end

function ForkliftService.Start()
	local limiter = RateLimiter.new(12, 6)
	Net.event("ForkliftAction").OnServerEvent:Connect(function(player: Player, action: unknown, a: unknown)
		local s = sessions[player]
		local run = if type(action) == "string" then ACTIONS[action] else nil
		-- (letting go of the horn always counts: quick taps past the limit would leave it sounding)
		if s and s.driving and run and ((action == "Horn" and a ~= true) or limiter:allow(player)) then
			run(s, a)
		end
	end)

	local function watch(player: Player)
		player.CharacterRemoving:Connect(function()
			local s = sessions[player]
			if s then
				getOut(s, "Respawn")
			end
		end)
	end
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		if sessions[player] then
			ForkliftService.finish(player)
			happened(player, { kind = "Gone" })
		end
		limiter:forget(player)
	end)
end

return ForkliftService
