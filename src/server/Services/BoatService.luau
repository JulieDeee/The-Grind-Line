--!strict
-- (Level 15) The row boats on Commons Lake, on the server (docs/world/NEXT_RIDES_PROPOSAL.md, section 2). It needs none
-- of Gameplay's services: they put a player in a boat with `begin`, hear what happened through `onEvent`, and bring
-- them back with `finish`.
--
--   * Every player gets a boat of their own, for as long as they row. Boats pass through each other and through
--     people, so nobody can block the deck or a lap.
--   * The rower's device moves it (Util/BoatDrive), and the server checks: how far it got, that it's on the water,
--     and every buoy, passed in its order. What it didn't see for itself doesn't count.
--   * Out of the boat always means back on the deck, whoever ends it and why.
--   * Nothing is saved, and nothing here pays anyone.
--   * Who may row, and when, isn't decided here: whoever calls `begin` has checked it.
--
-- A boat is a copy of its model in ServerStorage.GrindLineAssets, rigged here: one unseen part at its middle on the
-- water, which is what moves; everything else hangs from it on a joint that each screen rocks (BoatController). It
-- has no collisions of its own, because its rowing never goes where it doesn't fit.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Boats = require(ReplicatedStorage.Shared.Config.Boats)
local Net = require(ReplicatedStorage.Shared.Net)
local BoatDrive = require(ReplicatedStorage.Shared.Util.BoatDrive)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local DrivingService = require(script.Parent.DrivingService)
local ForkliftService = require(script.Parent.ForkliftService)
local MovementService = require(script.Parent.MovementService)
local VehicleService = require(script.Parent.VehicleService)

local BoatService = {}

local LAKE = Boats.LAKE
local HANDLING = Boats.HANDLING
local FIT = Boats.FIT
local CHECK_SECONDS = 0.1
local OFF_WATER = 2.5 -- studs over or under the water before it's put back
local SEAT_SECONDS = 1 -- to be in the seat after `begin`, before being out of it counts

export type Event = {
	kind: string, -- "Passed" (a buoy: turn, of), "Finished" (the last one), "Out" (it ended before that; why)
	turn: number?,
	of: number?,
	seconds: number?, -- "Finished": from getting in to the last buoy
	why: string?, -- "Out": "Stopped", "Respawn", "Left" or "Lost"
}

type Session = {
	player: Player,
	boat: Boats.Boat,
	course: Boats.Course?,
	gates: { BoatDrive.Gate },
	turn: number, -- the next gate
	model: Model,
	root: BasePart,
	seat: Seat,
	watch: BoatDrive.Watch,
	heading: number,
	lastAt: number,
	since: number,
	jump: { number }?,
	test: boolean,
}

local sessions: { [Player]: Session } = {}
local callbacks: { (player: Player, event: Event) -> () } = {}
local folder: Folder? = nil -- (none until a boat's first needed)
local open: () -> ()

local function tell(player: Player, kind: string, data: any?)
	if player.Parent == Players then
		Net.event("BoatUpdate"):FireClient(player, kind, data)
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

-- A pose on the water as a CFrame, looking the way the bow points.
local function frame(x: number, z: number, heading: number): CFrame
	local at = Vector3.new(x, LAKE.surface, z)
	return CFrame.lookAt(at, at + Vector3.new(math.cos(heading), 0, math.sin(heading)))
end

----------------------------------------------------------------------------------------------------
-- The boat itself
----------------------------------------------------------------------------------------------------
-- Until the approved models are in the place: a plain wooden hull of the right size, for the testers' panel only.
local function standIn(boat: Boats.Boat): Model
	local club = boat.id == "Club"
	local model = Instance.new("Model")
	model.Name = boat.model
	local function part(name: string, size: Vector3, at: CFrame, color: Color3)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = at
		p.Color = color
		p.Material = if club then Enum.Material.SmoothPlastic else Enum.Material.Wood
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end
	local side = if club then Color3.fromRGB(240, 241, 236) else Color3.fromRGB(150, 94, 48)
	local trim = if club then Color3.fromRGB(30, 56, 44) else Color3.fromRGB(104, 62, 32)
	part("Hull", Vector3.new(3.4, 0.25, 11), CFrame.new(0, 0.1, 0), trim)
	for _, s in { -1, 1 } do
		part("Hull", Vector3.new(0.2, 1.3, 9), CFrame.new(1.95 * s, 0.45, 0.9), side)
		part("Hull", Vector3.new(0.2, 1.3, 4.2), CFrame.new(1.05 * s, 0.45, -4.5) * CFrame.Angles(0, math.rad(28) * s, 0), side)
	end
	part("Hull", Vector3.new(3.9, 1.3, 0.2), CFrame.new(0, 0.45, 5.4), side)
	part("Hull", Vector3.new(3.8, 0.15, 1), CFrame.new(0, FIT.seat.y - 0.08, FIT.seat.z), trim)
	for _, s in { -1, 1 } do
		-- (made lying straight out to its side, about its oarlock)
		local lock = CFrame.new(FIT.lock.x * s, FIT.lock.y, FIT.lock.z)
		local name = if s < 0 then "OarLeft" else "OarRight"
		part(name, Vector3.new(FIT.inboard + FIT.outboard, 0.12, 0.12), lock * CFrame.new((FIT.outboard - FIT.inboard) / 2 * s, 0, 0), Color3.fromRGB(216, 180, 120))
		part(name, Vector3.new(1.1, 0.4, 0.06), lock * CFrame.new((FIT.outboard - 0.55) * s, 0, 0), trim)
	end
	return model
end

local function joint(name: string, base: BasePart, to: BasePart)
	local motor = Instance.new("Motor6D")
	motor.Name = name
	motor.Part0 = base
	motor.Part1 = to
	motor.C0 = base.CFrame:ToObjectSpace(to.CFrame)
	motor.Parent = base
end

local function unseen(name: string, at: CFrame, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(0.4, 0.4, 0.4)
	p.Transparency = 1
	p.CFrame = at
	p.Parent = parent
	return p
end

-- A copy of the boat with its joints and its seat: Root (what moves), Body (rocks on it), and an oar on each side,
-- turning in its oarlock. Every model is made with its middle on the water at 0, 0, 0 and its bow to -Z; its parts
-- called OarLeft and OarRight lie straight out to the sides (left and right as the bow looks).
local function rig(player: Player, boat: Boats.Boat): (Model, BasePart, Seat)
	local assets = ServerStorage:FindFirstChild("GrindLineAssets")
	local source = assets and assets:FindFirstChild(boat.model)
	local model: Model
	if source and source:IsA("Model") then
		model = source:Clone()
		model:PivotTo(CFrame.identity) -- (it may stand anywhere: its pivot is its middle on the water)
	else
		model = standIn(boat)
	end
	model.Name = `RowBoat_{player.UserId}`

	local parts: { BasePart } = {}
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			table.insert(parts, p)
		end
	end
	local root = unseen("Root", CFrame.identity, model)
	root.Anchored = true
	root.RootPriority = 127 -- (seated or not, this is the part that's moved)
	model.PrimaryPart = root
	local body = unseen("Body", CFrame.identity, model)
	joint("Rock", root, body)
	local oars: { [string]: BasePart } = {}
	for name, s in { OarLeft = -1, OarRight = 1 } do
		local oar = unseen(name .. "Lock", CFrame.new(FIT.lock.x * s, FIT.lock.y, FIT.lock.z), model)
		oars[name] = oar
		joint(name, body, oar)
	end
	local seat = Instance.new("Seat")
	seat.Name = "Seat"
	seat.Size = Vector3.new(1.4, 0.2, 1)
	-- the rower faces the stern
	seat.CFrame = CFrame.new(0, FIT.seat.y - 0.1, FIT.seat.z) * CFrame.Angles(0, math.pi, 0)
	seat.Transparency = 1
	seat.Parent = model
	table.insert(parts, seat)
	for _, p in parts do
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = oars[p.Name] or body
		weld.Part1 = p
		weld.Parent = p
	end
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.Massless = p ~= root
			p.Anchored = p == root
		end
	end
	model:SetAttribute("OwnerId", player.UserId)
	return model, root, seat
end

-- The rowing pose, as the bicycles' (VehicleService.poseRider): made here it reaches every screen, for any size of
-- body. The hands hold the oars' handles and the feet stay on the boards; each screen leans the rower from the hips
-- with the stroke, swings the oars as far as those arms reach (BoatDrive.sweep), and moves the holds with them.
local function pose(character: Model, humanoid: Humanoid, s: Session): { Instance }
	local made: { Instance } = {}
	local body = s.model:FindFirstChild("Body")
	if not body then
		return made
	end
	local function point(name: string, at: CFrame): Attachment
		local a = Instance.new("Attachment")
		a.Name = name
		a.CFrame = at
		a.Parent = body
		return a
	end
	local function control(name: string, kind: Enum.IKControlType, from: string, to: string, target: Instance?, pole: Attachment?, priority: number)
		local chainRoot, endEffector = character:FindFirstChild(from), character:FindFirstChild(to)
		if not (chainRoot and endEffector and target) then
			return
		end
		local ik = Instance.new("IKControl")
		ik.Name = name
		ik.Type = kind
		ik.ChainRoot = chainRoot
		ik.EndEffector = endEffector
		ik.Target = target
		ik.Pole = pole
		ik.Priority = priority
		ik.SmoothTime = 0 -- (what it follows moves smoothly already, and a late hand is off the oar)
		ik.Parent = humanoid
		table.insert(made, ik)
	end
	local back = CFrame.Angles(0, math.pi, 0) -- the rower's own way round
	control("RowLean", Enum.IKControlType.Rotation, "LowerTorso", "LowerTorso", point("RowLean", CFrame.new(0, FIT.seat.y + 0.2, FIT.seat.z) * back), nil, 0)
	-- (facing the stern, their left hand is on the boat's right)
	for side, x in { Left = 1, Right = -1 } do
		local elbow = point(`RowElbow{side}`, CFrame.new(2.2 * x, FIT.seat.y + 0.4, FIT.seat.z - 1.2))
		control(`RowHand{side}`, Enum.IKControlType.Transform, `{side}UpperArm`, `{side}Hand`, point(`RowHold{side}`, BoatDrive.hold(FIT, x, 0, BoatDrive.dip(FIT, 0.25))), elbow, 2)
		-- (by the palm, not the wrist)
		local hand, ik = character:FindFirstChild(`{side}Hand`), humanoid:FindFirstChild(`RowHand{side}`)
		local palm = hand and hand:FindFirstChild(`{side}GripAttachment`)
		if ik and ik:IsA("IKControl") and palm and palm:IsA("Attachment") then
			ik.EndEffectorOffset = CFrame.new(palm.Position)
		end
		local knee = point(`RowKnee{side}`, CFrame.new(0.75 * x, FIT.seat.y + 2.5, FIT.feet.z - 0.6))
		control(`RowFoot{side}`, Enum.IKControlType.Position, `{side}UpperLeg`, `{side}Foot`, point(`RowFoot{side}`, CFrame.new(FIT.feet.x * x, FIT.feet.y, FIT.feet.z)), knee, 1)
	end
	return made
end

-- Puts it at a place on the water and gives it to its rower.
local function stand(s: Session, x: number, z: number, heading: number)
	s.root.Anchored = true
	s.root.CFrame = frame(x, z, heading)
	s.heading = heading
	s.lastAt = os.clock()
	s.root.Anchored = false
	s.root:SetNetworkOwner(s.player)
	tell(s.player, "Move", { x = x, z = z, heading = heading })
end

----------------------------------------------------------------------------------------------------
-- In and out
----------------------------------------------------------------------------------------------------
-- Where someone stands on the deck, by its end; a few side by side.
local spots = 0
local function onDeck(humanoid: Humanoid, hrp: BasePart): CFrame
	spots = (spots + 1) % 3
	local d = LAKE.deck
	local at = Vector3.new(d.x + (spots - 1) * 2.6, d.y + humanoid.HipHeight + hrp.Size.Y / 2 + 0.05, d.z)
	return CFrame.lookAt(at, at + Vector3.new(math.cos(d.heading), 0, math.sin(d.heading)))
end

local poses: { [Player]: { Instance } } = {}

-- Takes the boat away. The player goes back on the deck, unless they've left or their character is going anyway.
local function clear(s: Session, stays: boolean)
	local player = s.player
	sessions[player] = nil
	for _, i in poses[player] or {} do
		i:Destroy()
	end
	poses[player] = nil
	local humanoid, hrp = humanoidOf(player)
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
	if player.Parent == Players then
		MovementService.setVehicleSpeed(player, nil)
	end
	if stays and humanoid and hrp and humanoid.Health > 0 and player.Character then
		hrp.AssemblyLinearVelocity = Vector3.zero
		player.Character:PivotTo(onDeck(humanoid, hrp))
	end
	s.model:Destroy()
	tell(player, "End")
end

local function out(s: Session, why: string)
	clear(s, why == "Stopped" or why == "Lost")
	happened(s.player, { kind = "Out", why = why })
end

local function hold(player: Player, boatId: string, courseId: string?, test: boolean): boolean
	local boat = Boats.BOATS[boatId]
	local course: Boats.Course? = nil
	for _, c in Boats.COURSES do
		if c.id == courseId then
			course = c
		end
	end
	local humanoid, hrp = humanoidOf(player)
	local character = player.Character
	if not boat or (courseId and not course) or not humanoid or not hrp or not character then
		return false
	elseif player.Parent ~= Players or humanoid.Health <= 0 or sessions[player] then
		return false
	elseif DrivingService.isSeated(player) or ForkliftService.isUsing(player) then
		return false
	end
	local n = 0
	for _ in sessions do
		n += 1
	end
	if n >= Boats.AT_ONCE then
		return false
	end
	if VehicleService.isRiding(player) then
		VehicleService.getOff(player)
	end
	open()
	local model, root, seat = rig(player, boat)
	local start = LAKE.start
	local s: Session = {
		player = player,
		boat = boat,
		course = course,
		gates = if course then Boats.gates(course) else {},
		turn = 1,
		model = model,
		root = root,
		seat = seat,
		watch = BoatDrive.watch(start),
		heading = start.heading,
		lastAt = os.clock(),
		since = os.clock(),
		jump = { humanoid.JumpPower, humanoid.JumpHeight },
		test = test,
	}
	sessions[player] = s
	model:PivotTo(frame(start.x, start.z, start.heading))
	model.ModelStreamingMode = Enum.ModelStreamingMode.PersistentPerPlayer
	model.Parent = folder
	model:AddPersistentPlayer(player)
	humanoid.JumpPower = 0
	humanoid.JumpHeight = 0
	character:PivotTo(seat.CFrame * CFrame.new(0, 2, 0))
	seat:Sit(humanoid)
	poses[player] = pose(character, humanoid, s)
	MovementService.setVehicleSpeed(player, HANDLING.topSpeed, HANDLING.topSpeed * 1.5)
	tell(player, "Begin", { model = model, name = model.Name, course = if course then course.id else nil })
	stand(s, start.x, start.z, start.heading)
	return true
end

----------------------------------------------------------------------------------------------------
-- What Gameplay calls
----------------------------------------------------------------------------------------------------
-- Puts them in a boat ("Lake" or "Club") by the deck, for a course from Config/Boats. False: they can't have one just
-- now (already in one, in a vehicle, or every boat is out), and then nothing has changed.
function BoatService.begin(player: Player, boat: string, course: string): boolean
	if not Boats.OPEN then
		return false
	end
	local s = sessions[player]
	if s and s.test then -- (the real thing comes before a test)
		out(s, "Stopped")
	end
	return hold(player, boat, course, false)
end

-- The same for the testers' panel (DriveTestService, which checks who's asking), before it's open too. No course: just
-- rowing about.
function BoatService.test(player: Player, boat: string, course: string?): boolean
	return hold(player, boat, course, true)
end

function BoatService.isRowing(player: Player): boolean
	return sessions[player] ~= nil
end

-- Is there a boat for them?
function BoatService.isFree(): boolean
	local n = 0
	for _ in sessions do
		n += 1
	end
	return n < Boats.AT_ONCE
end

-- Ends a row and puts them back on the deck. No "Out" event: whoever calls this knows.
function BoatService.finish(player: Player)
	local s = sessions[player]
	if s then
		clear(s, true)
	end
end

-- Runs callback(player, event) for everything that happens. For good: there's no way to stop it.
function BoatService.onEvent(callback: (player: Player, event: Event) -> ())
	table.insert(callbacks, callback)
end

----------------------------------------------------------------------------------------------------
-- The server's own look, ten times a second
----------------------------------------------------------------------------------------------------
local function check(s: Session, now: number)
	if not s.model.Parent then
		out(s, "Lost") -- (something removed it)
		return
	end
	local humanoid = humanoidOf(s.player)
	if not humanoid or s.seat.Occupant ~= humanoid then
		if now - s.since > SEAT_SECONDS then
			out(s, "Lost")
		end
		return
	end
	local root = s.root
	local ok, owner = pcall(root.GetNetworkOwner, root)
	if ok and owner ~= s.player then
		root:SetNetworkOwner(s.player)
	end
	local at = root.Position
	local x0, z0 = s.watch.x, s.watch.z
	local dt = now - s.lastAt
	s.lastAt = now
	if math.abs(at.Y - LAKE.surface) > OFF_WATER or not BoatDrive.check(HANDLING, s.watch, LAKE, at.X, at.Z, dt) then
		stand(s, s.watch.x, s.watch.z, s.heading)
		return
	end
	local look = root.CFrame.LookVector
	s.heading = math.atan2(look.Z, look.X)
	local gate = s.gates[s.turn]
	if gate and BoatDrive.passed(gate, x0, z0, at.X, at.Z) then
		local turn, of = s.turn, #s.gates
		s.turn += 1
		tell(s.player, "Next", s.turn)
		happened(s.player, { kind = "Passed", turn = turn, of = of })
		if turn == of then
			happened(s.player, { kind = "Finished", turn = turn, of = of, seconds = now - s.since })
		end
	end
end

function open()
	if folder then
		return
	end
	local f = Instance.new("Folder")
	f.Name = "RowBoats"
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

function BoatService.Start()
	local limiter = RateLimiter.new(4, 2)
	Net.event("BoatAction").OnServerEvent:Connect(function(player: Player, action: unknown)
		local s = sessions[player]
		if s and action == "Stop" and limiter:allow(player) then
			out(s, "Stopped")
		end
	end)
	local function watch(player: Player)
		player.CharacterRemoving:Connect(function()
			local s = sessions[player]
			if s then
				out(s, "Respawn")
			end
		end)
	end
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		local s = sessions[player]
		if s then
			out(s, "Left")
		end
		limiter:forget(player)
	end)
end

return BoatService
