--!strict
-- Vehicles (Milestone 6.1, docs/gameplay/MILESTONE_6_PLAN.md): getting your vehicle out, riding,
-- parking and putting it away. Everything is decided here, on the server; the client only asks
-- (VehicleAction) and is told the result (VehicleUpdate).
--
--   * Ownership is the item catalog's (Config/Items, slot "Transport"): bought once, saved for good.
--   * One vehicle out per player, ever: getting it out again moves the same one, never a copy.
--   * Only its owner can get on, move it or put it away (the actions only ever touch the caller's
--     own vehicle; there is no seat for anyone else to use).
--   * It comes out, and parks, only somewhere safe: outdoors, on level ground off the road, clear
--     of doors, of every job's work area and of anything solid (VehicleRules.spotOk). (Q-T6,
--     2026-12-19) The ground is within a step of the rider's feet, and clear of every motor
--     vehicle, so a bike is never left in the air on a pickup or a roof.
--   * (Q-T6) Never with a motor vehicle: no riding or getting it out while seated (in a car or any
--     seat), and a rider who takes a car's seat gets off first (DrivingService.sit).
--   * Parked or ridden it touches nothing (no collision, no queries), so it can never block a
--     doorway, a shop or anyone's work, nor push anybody.
--   * Riding: MovementService's vehicle layer sets the speed (26 for the bicycle) and its own
--     anti-cheat limit, so Fitness never changes it; getting off puts the player straight back on
--     their Fitness speed. No jumping while riding.
--   * Not while working (riding to a job is fine; you get off when the work starts), never on a
--     delivery, dog walk or mowing job (Vehicles.ON_FOOT), and never in the Running Club: a few times a second every rider is checked, and
--     anyone who mayn't ride any more gets off (VehicleRules.canRide).
--   * A rider who dies or respawns gets off: the vehicle parks there if that's safe, else it's put
--     away (the Garage brings it out again anywhere). Leaving the game puts it away.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local CargoConfig = require(ReplicatedStorage.Shared.Config.Cargo)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Vehicles = require(ReplicatedStorage.Shared.Config.Vehicles)
local Net = require(ReplicatedStorage.Shared.Net)
local Cargo = require(ReplicatedStorage.Shared.Util.Cargo)
local RateLimiter = require(ReplicatedStorage.Shared.Util.RateLimiter)
local VehicleRules = require(ReplicatedStorage.Shared.Util.VehicleRules)
local CargoService = require(script.Parent.CargoService)
local CollisionService = require(script.Parent.CollisionService)
local EventService = require(script.Parent.EventService)
local InventoryService = require(script.Parent.InventoryService)
local JobService = require(script.Parent.JobService)
local MovementService = require(script.Parent.MovementService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local PropService = require(script.Parent.PropService)
local ProgressionService = require(script.Parent.ProgressionService)
local WorkBarrierService = require(script.Parent.WorkBarrierService)

local VehicleService = {}

local CHECK_SECONDS = 0.25
local PARK = Vehicles.PARK

type Jump = { usePower: boolean, power: number, height: number }
type State = {
	vehicleId: string?, -- the vehicle that's out (parked or ridden)
	model: Model?,
	riding: boolean,
	jump: Jump?, -- the humanoid's own jump, given back on getting off
	hip: number?, -- the humanoid's own hip height, given back on getting off
	welds: { Instance },
	last: string?, -- (2026-12-25) the vehicle last taken out, for a Ride that names none
}

local states: { [Player]: State } = {}
-- (Milestone 7A) The delivery route packages on each player's bike: a prop name each, in stop order
-- (JobService says when they change).
local loads: { [Player]: { string } } = {}
-- A package on the cargo is drawn this wide (its biggest side across).
local PACKAGE_WIDTH = 0.5
local folder: Folder

-- The space a vehicle needs, for the parking check (never in the world: it only measures).
local clearance = Instance.new("Part")
clearance.Anchored = true
clearance.CanCollide = false
clearance.CanQuery = false
clearance.CanTouch = false

local function stateOf(player: Player): State
	local s = states[player]
	if not s then
		s = { riding = false, welds = {} }
		states[player] = s
	end
	return s
end

local function unlockLevel(vehicle: Vehicles.Vehicle): number
	local item = Items.get(vehicle.id)
	return if item and item.requires and item.requires.level then item.requires.level else 1
end

local function owned(player: Player): { string }
	local out = {}
	for _, v in Vehicles.LIST do
		if InventoryService.owns(player, v.id) then
			table.insert(out, v.id)
		end
	end
	return out
end

-- The vehicle an action means: the one asked for, else the one out, else the last one out, else the
-- fastest owned (2026-12-25, for an owner of both bicycles; with one, it's that one).
local function pick(player: Player, asked: unknown): Vehicles.Vehicle?
	if type(asked) == "string" then
		return Vehicles.get(asked)
	end
	local s = stateOf(player)
	if s.vehicleId then
		return Vehicles.get(s.vehicleId)
	end
	local best: Vehicles.Vehicle? = nil
	for _, id in owned(player) do
		local v = Vehicles.get(id)
		if v and id == s.last then
			return v
		elseif v and (best == nil or v.speed > best.speed) then
			best = v
		end
	end
	return best
end

local function humanoidOf(player: Player): (Humanoid?, BasePart?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return humanoid, root
end

local function situation(player: Player, vehicle: Vehicles.Vehicle): VehicleRules.Situation
	local humanoid = humanoidOf(player)
	local job = JobService.getJob(player)
	return {
		loaded = PlayerDataService.get(player) ~= nil,
		owns = InventoryService.owns(player, vehicle.id),
		level = ProgressionService.getLevel(player),
		unlockLevel = unlockLevel(vehicle),
		alive = humanoid ~= nil and humanoid.Health > 0,
		job = if job
			then {
				phase = job.phase,
				-- (a delivery route, Milestone 7A, is ridden. 2026-12-14, your call: a single delivery
				-- is ridden all the way too, to the counter and on to the door; the bag is handed over
				-- on foot, as a route's packages are, and its minimum time is at the bike's speed)
				-- (playtest 2026-12-13, your call) dog walks and mowing are ridden to as well: the
				-- leash and the mower only come on arrival, and the work itself is on foot
				onFoot = if JobService.isDelivery(job)
					then nil
					elseif job.phase == "Travel" then nil
					else Vehicles.ON_FOOT[job.jobId],
				rides = JobService.isRidden(job), -- ((Level 12) or event serving's trays)
			}
			else nil,
		onEvent = EventService.isTakingPart(player),
		-- (Q-T6, 2026-12-19) in a seat (a pickup's, or any other): never on the bike, which would
		-- otherwise ride along fixed to the seated rider
		seated = humanoid ~= nil and humanoid.SeatPart ~= nil,
	}
end

-- The middle of a vehicle (its asset's pivot can sit off to one side).
local function centerOf(model: Model): Vector3
	local box = model:GetBoundingBox()
	return box.Position
end

local outdoors: (player: Player) -> boolean -- (further down, with parking)

-- Per owned vehicle, why Ride and Retrieve (Bring) can't happen right now (nil: they can), so the
-- Garage can grey them out with the reason (Milestone 6.3). The actions check it all again.
local function whyNot(player: Player, s: State): { [string]: { ride: string?, bring: string? } }
	local out = {}
	local inside: boolean? = nil -- looked up once, only if needed
	local function indoors(): boolean
		if inside == nil then
			inside = not outdoors(player)
		end
		return inside :: boolean
	end
	local _, root = humanoidOf(player)
	for _, id in owned(player) do
		local vehicle = Vehicles.get(id)
		if not vehicle then
			continue
		end
		local sit = situation(player, vehicle)
		local near = s.model ~= nil
			and s.vehicleId == id
			and root ~= nil
			and (centerOf(s.model) - root.Position).Magnitude <= PARK.reach
		local ok, reason = VehicleRules.canRide(sit)
		local ride = if not ok
			then VehicleRules.message(reason)
			elseif not near and indoors() then VehicleRules.message("Indoors")
			else nil
		local bring = if not sit.loaded
			then VehicleRules.message("NotLoaded")
			elseif sit.level < sit.unlockLevel then VehicleRules.message("Level")
			elseif not sit.alive then VehicleRules.message("Dead")
			elseif sit.seated then VehicleRules.message("Seated")
			elseif indoors() then VehicleRules.message("Indoors")
			else nil
		out[id] = { ride = ride, bring = bring }
	end
	return out
end

local function view(player: Player, message: string?)
	local s = stateOf(player)
	local parked = s.model and not s.riding and centerOf(s.model) or nil
	local _, root = humanoidOf(player)
	return {
		owned = owned(player),
		out = if s.model then s.vehicleId else nil,
		riding = s.riding,
		parkedAt = parked,
		near = parked ~= nil and root ~= nil and (parked - root.Position).Magnitude <= PARK.reach,
		why = whyNot(player, s),
		-- (Milestone 7A) each vehicle's cargo: accessories, what's fitted, capacity (CargoService)
		cargo = CargoService.viewFor(player, owned(player)),
		message = message,
	}
end

local function send(player: Player, message: string?)
	Net.event("VehicleUpdate"):FireClient(player, view(player, message))
	if message then
		print(`[Vehicles] {player.Name}: {message}`)
	end
end

----------------------------------------------------------------------------------------------------
-- Places: is a spot safe to leave a vehicle on?
----------------------------------------------------------------------------------------------------

-- Characters and vehicles never count as ground, a roof or something in the way.
local function ignoreList(): { Instance }
	local list: { Instance } = { folder }
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(list, p.Character)
		end
	end
	return list
end

local function nearestDoor(at: Vector3): number
	local best = math.huge
	for _, door in CollectionService:GetTagged("Door") do
		if door:IsA("Model") then
			local d = door:GetPivot().Position - at
			best = math.min(best, Vector3.new(d.X, 0, d.Z).Magnitude)
		end
	end
	return best
end

-- (Q-T6, 2026-12-19) Motor vehicles: a bike is never parked on, in or beside one. (A driven
-- pickup's collision boxes are solid, so probe()'s ray finds its roof as "ground": that's how a bike
-- was left on a cab roof, in the air once the pickup drove off. The step rule stops that; this
-- also keeps it clear of the sides, the mirrors and the doors.) A motor vehicle is a model with the
-- library's `Operational` or `Wheelbase` attribute, or one in DrivingService's folder.
local function inMotorVehicle(part: BasePart): boolean
	local m = part:FindFirstAncestorWhichIsA("Model")
	while m do
		if
			m:GetAttribute("Operational") ~= nil
			or m:GetAttribute("Wheelbase") ~= nil
			or (m.Parent ~= nil and m.Parent.Name == "DrivenVehicles")
		then
			return true
		end
		m = m:FindFirstAncestorWhichIsA("Model")
	end
	return false
end

-- Is any motor vehicle's solid part within the gap of the parking box `box` (a vehicle's footprint
-- where it would stand)? Beside one is fine, a gap away: a fleet lot's spaces stay usable.
local function byVehicle(box: CFrame, size: Vector3): boolean
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignoreList()
	params.RespectCanCollide = true -- (collision boxes are solid, whatever their CanQuery)
	local gap = PARK.vehicleGap * 2
	for _, part in Workspace:GetPartBoundsInBox(box, size + Vector3.new(gap, 0, gap), params) do
		if inMotorVehicle(part) then
			return true
		end
	end
	return false
end

-- Looks at a place (across the ground) and says what's there. `yaw`: the way the vehicle would face;
-- `feet`: the height of the rider's feet, when parking beside them.
local function probe(
	at: Vector3,
	yaw: CFrame,
	vehicle: Vehicles.Vehicle?,
	feet: number?
): (VehicleRules.Spot, Vector3?)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignoreList()
	params.RespectCanCollide = true -- leaves, flowers and invisible markers aren't ground or a roof
	local spot: VehicleRules.Spot = {
		ground = false,
		upright = 0,
		road = false,
		roofed = false,
		doorDistance = math.huge,
		inWorkArea = false,
		blocked = false,
	}
	local down = Workspace:Raycast(at + Vector3.new(0, 6, 0), Vector3.new(0, -14, 0), params)
	if not down then
		return spot, nil
	end
	local ground = down.Position
	spot.ground = true
	spot.upright = down.Normal.Y
	spot.road = down.Material == Enum.Material.Asphalt
	spot.roofed = Workspace:Raycast(ground + Vector3.new(0, 0.5, 0), Vector3.new(0, PARK.headroom, 0), params)
		~= nil
	spot.doorDistance = nearestDoor(ground)
	spot.inWorkArea = JobService.inWorkArea(ground, PARK.workClearance)
		or WorkBarrierService.contains(ground, PARK.workClearance)
	if feet then
		spot.step = ground.Y - feet
	end
	if vehicle then
		local overlap = OverlapParams.new()
		overlap.FilterType = Enum.RaycastFilterType.Exclude
		overlap.FilterDescendantsInstances = ignoreList()
		overlap.RespectCanCollide = true
		-- the vehicle's own shape as a box, tested against other parts' real shapes (a bounding-box
		-- test would call the whole square round a fountain or a bench full)
		local size = Vector3.new(vehicle.footprint.x, vehicle.footprint.y, vehicle.footprint.z)
		clearance.Size = size - Vector3.new(0, 0.2, 0)
		clearance.CFrame = CFrame.new(ground + Vector3.new(0, 0.3 + size.Y / 2, 0)) * yaw.Rotation
		spot.blocked = #Workspace:GetPartsInPart(clearance, overlap) > 0
		spot.byVehicle = byVehicle(clearance.CFrame, clearance.Size) -- (Q-T6)
	end
	return spot, ground
end

-- A safe place to park beside the player (facing the way they face), or nil.
local function findSpot(player: Player, vehicle: Vehicles.Vehicle): CFrame?
	local humanoid, root = humanoidOf(player)
	if not (humanoid and root) then
		return nil
	end
	local look = root.CFrame.LookVector
	local yaw = CFrame.lookAt(Vector3.zero, Vector3.new(look.X, 0, look.Z).Unit)
	local base = CFrame.new(root.Position) * yaw
	-- (Q-T6) the rider's feet (on the bike, its raised hip height puts them where its wheels are)
	local feet = root.Position.Y - root.Size.Y / 2 - humanoid.HipHeight
	for _, offset in VehicleRules.ring(PARK.nearest, PARK.farthest) do
		local at = base:PointToWorldSpace(Vector3.new(offset.x, 0, offset.z))
		local spot, ground = probe(at, yaw, vehicle, feet)
		if ground and VehicleRules.spotOk(spot, PARK) then
			return CFrame.new(ground) * yaw
		end
	end
	return nil
end

-- Is the player standing outdoors (where a vehicle can come out)?
function outdoors(player: Player): boolean
	local _, root = humanoidOf(player)
	if not root then
		return false
	end
	local spot = probe(root.Position, CFrame.identity, nil)
	return spot.ground and not spot.roofed
end

----------------------------------------------------------------------------------------------------
-- The model
----------------------------------------------------------------------------------------------------

local dressCargo: (player: Player, body: Model, vehicleId: string, s: State?) -> ()

-- The vehicle's body: a copy of its asset (ServerStorage.GrindLineAssets, the same one the Spoke &
-- Pedal window shows) at its height, touching nothing. Phase 6.2 gives the bicycle its riding look.
-- The rider's legs, from hip to ground standing (an R15 humanoid's own hip height), or 0 for a
-- rig without R15 legs.
local function legLength(player: Player): number
	local humanoid = humanoidOf(player)
	if not humanoid or humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		return 0
	end
	local s = states[player]
	return (s and s.hip) or humanoid.HipHeight
end

local function build(player: Player, vehicle: Vehicles.Vehicle): Model?
	local assets = ServerStorage:FindFirstChild("GrindLineAssets")
	local source = assets and assets:FindFirstChild(vehicle.prop)
	if not (source and source:IsA("Model")) then
		warn(`[Vehicles] missing asset {vehicle.prop} in ServerStorage.GrindLineAssets`)
		return nil
	end
	local body = source:Clone()
	local _, size = body:GetBoundingBox()
	-- (playtest 2026-12-13) made to fit its rider's legs, so the feet reach the pedals
	local fit = Vehicles.fitScale(vehicle, legLength(player))
	body:ScaleTo(body:GetScale() * vehicle.footprint.y * fit / size.Y)
	body:SetAttribute("RiderFit", fit)
	body.Name = `{vehicle.id} ({player.Name})`
	body:SetAttribute("Owner", player.UserId)
	body:SetAttribute("VehicleId", vehicle.id)
	-- (11.2, streaming) the bike reaches each screen whole, never half its parts
	body.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	for _, part in body:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Massless = true
		end
	end
	-- (2026-12-25) in the shop's own paint, over the parts that take it
	local paint = vehicle.paints and Vehicles.PAINTS[vehicle.paints[1] ]
	if paint and body:GetAttribute("Paint") ~= (vehicle.paints :: { string })[1] then
		for _, look in body:GetDescendants() do
			if look:IsA("SurfaceAppearance") then
				look.Color = Color3.new(paint[1], paint[2], paint[3])
			end
		end
	end
	-- where its pivot is from its biggest part (for placing cargo on it later, wherever it is; the
	-- bike asset is one mesh, turned the same way as its pivot)
	local main: BasePart? = nil
	for _, part in body:GetDescendants() do
		if part:IsA("BasePart") and (not main or part.Size.Magnitude > main.Size.Magnitude) then
			main = part
		end
	end
	if main then
		body:SetAttribute("FramePart", main.Name)
		body:SetAttribute("PivotFromFrame", main.CFrame:PointToObjectSpace(body:GetPivot().Position))
	end
	dressCargo(player, body, vehicle.id)
	return body
end

-- (Milestone 7A) The cargo accessories fitted to it (a basket, a rack with panniers): realistic
-- props (Config/Props) inside the body, placed from its pivot (the middle of its bottom). Like the
-- body they touch nothing and weigh nothing. Called when the body is made and again when what's
-- fitted changes: parked, they're fixed in place; ridden, they're welded to the frame.
dressCargo = function(player: Player, body: Model, vehicleId: string, s: State?)
	for _, old in body:GetChildren() do
		if old:GetAttribute("CargoAccessory") then
			old:Destroy()
		end
	end
	local mountWeld = body:FindFirstChild("VehicleMount", true)
	local frame = if mountWeld and mountWeld:IsA("Weld") then mountWeld.Part1 else nil
	-- Placed from the body's own frame part, not the model's pivot: while ridden, the parts move
	-- with the rider but a model's pivot stays where it was set.
	local pivot = body:GetPivot()
	local main = body:FindFirstChild(body:GetAttribute("FramePart") or "", true)
	local fromMain = body:GetAttribute("PivotFromFrame")
	if main and main:IsA("BasePart") and typeof(fromMain) == "Vector3" then
		pivot = main.CFrame * CFrame.new(fromMain)
	end
	-- touching nothing, weighing nothing; fixed in place, or welded to the ridden frame
	local function attach(model: Model)
		for _, part in model:GetDescendants() do
			if part:IsA("BasePart") then
				part.CanCollide = false
				part.CanQuery = false
				part.CanTouch = false
				part.Massless = true
				part.Anchored = frame == nil
				if frame then
					local fixed = Instance.new("WeldConstraint")
					fixed.Part0 = frame
					fixed.Part1 = part
					fixed.Parent = part
					if s then
						table.insert(s.welds, fixed)
					end
				end
			end
		end
		model.Parent = body
	end
	local spots: { CFrame } = {} -- where packages go, the basket's first
	local fit = (body:GetAttribute("RiderFit") :: number?) or 1 -- (the body fits its rider)
	local fitted = CargoService.fitOf(player, vehicleId)
	-- (the Road Bike, 2026-12-25) a rack of the body's own that's there only under its accessory
	for _, part in body:GetChildren() do
		local with = part:GetAttribute("WithAccessory")
		if with and part:IsA("BasePart") then
			local on = false
			for _, accessoryId in fitted do
				on = on or accessoryId == with
			end
			part.Transparency = if on then 0 else 1
		end
	end
	for _, accessoryId in fitted do
		local accessory = CargoConfig.byId[accessoryId]
		if accessory then
			local o = Cargo.offset(accessory, vehicleId)
			local at = pivot * CFrame.new(o[1] * fit, o[2] * fit, o[3] * fit)
			for _, spot in accessory.spots do
				table.insert(spots, at * CFrame.new(spot[1] * fit, spot[2] * fit, spot[3] * fit))
			end
			local model = PropService.build(accessory.prop, at, fit, nil)
			if model then
				model.Name = accessoryId
				model:SetAttribute("CargoAccessory", accessoryId)
				attach(model)
			end
		end
	end
	-- (Milestone 7A) A delivery route's loaded packages, one on each spot, their bottoms on it.
	for i, prop in loads[player] or {} do
		local spot = spots[i]
		local model = spot and PropService.build(prop, spot, 1, nil)
		if model then
			local _, size = model:GetBoundingBox()
			model:ScaleTo(model:GetScale() * PACKAGE_WIDTH * fit / math.max(size.X, size.Z, 0.05))
			local box, scaled = model:GetBoundingBox()
			local bottom = box.Position - Vector3.new(0, scaled.Y / 2, 0)
			model:PivotTo(model:GetPivot() + (spot.Position - bottom))
			model.Name = `Package {i}`
			model:SetAttribute("CargoAccessory", "Package")
			attach(model)
		end
	end
end

-- Turns the body so its long side runs along `cf`'s look, with its bottom on `cf`.
local function placeBody(body: Model, cf: CFrame)
	-- (B2 testing, 2026-12-14) The model has no PrimaryPart, so its pivot doesn't follow the parts
	-- while they're ridden (welded to the rider, turning with them). Put it back on the frame part
	-- first (the asset's pivot is turned the same way as that part); otherwise the body is placed
	-- turned by however far the rider turned on the last ride: often backwards.
	local main = body:FindFirstChild(body:GetAttribute("FramePart") or "", true)
	local fromMain = body:GetAttribute("PivotFromFrame")
	if not body.PrimaryPart and main and main:IsA("BasePart") and typeof(fromMain) == "Vector3" then
		body.WorldPivot = main.CFrame * CFrame.new(fromMain)
	end
	local box, size = body:GetBoundingBox()
	local pivotInBox = box:ToObjectSpace(body:GetPivot())
	local turn = if size.X > size.Z then CFrame.Angles(0, math.rad(90), 0) else CFrame.identity
	body:PivotTo(cf * turn * CFrame.new(0, size.Y / 2, 0) * pivotInBox)
end

local function clearWelds(s: State)
	for _, w in s.welds do
		w:Destroy()
	end
	table.clear(s.welds)
end

-- Off the vehicle: the welds go, the jump and the walking speed come back.
local function release(player: Player, s: State)
	clearWelds(s)
	local humanoid = humanoidOf(player)
	if humanoid and s.jump then
		humanoid.UseJumpPower = s.jump.usePower
		humanoid.JumpPower = s.jump.power
		humanoid.JumpHeight = s.jump.height
	end
	if humanoid and s.hip then
		humanoid.HipHeight = s.hip
	end
	s.jump = nil
	s.hip = nil
	s.riding = false
	if player.Character then
		CollisionService.setRiding(player.Character, false)
	end
	player:SetAttribute("Riding", nil) -- (the client holds back a route's hand-over while riding)
	MovementService.setVehicleSpeed(player, nil)
end

local function putAway(player: Player, s: State)
	if s.riding then
		release(player, s)
	end
	if s.model then
		s.model:Destroy()
	end
	s.model = nil
	s.vehicleId = nil
end

local function park(player: Player, s: State, vehicle: Vehicles.Vehicle, at: CFrame)
	local body = s.model or build(player, vehicle)
	if not body then
		return false
	end
	if s.riding then
		-- (Milestone 7A) Ridden, its parts moved with the rider's own screen; anchored and moved
		-- by the server, that screen could keep showing it where it was. Taken out of the world
		-- while it's parked, every screen gets it afresh where the server put it.
		body.Parent = nil
		release(player, s)
	end
	for _, part in body:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
	placeBody(body, at)
	body.Parent = folder
	s.model = body
	s.vehicleId = vehicle.id
	s.last = vehicle.id
	return true
end

-- How far the bottom of the hips is below the middle of the root standing, from the rig's own
-- Root joint (whatever is playing), or nil for a rig without one.
local function hipsDrop(character: Model): number?
	local lower = character:FindFirstChild("LowerTorso")
	local joint = lower and lower:FindFirstChild("Root")
	if not (lower and lower:IsA("BasePart") and joint) then
		return nil
	end
	local c0, c1
	if joint:IsA("Motor6D") then
		c0, c1 = joint.C0, joint.C1
	elseif joint:IsA("AnimationConstraint") and joint.Attachment0 and joint.Attachment1 then
		c0, c1 = joint.Attachment0.CFrame, joint.Attachment1.CFrame
	else
		return nil
	end
	return -(c0 * c1:Inverse()).Position.Y + lower.Size.Y / 2
end

-- (playtest 2026-12-13) The riding pose: IKControls lean the body over the bars and put the hands
-- on the grips and the feet on the pedals, for any body size. Made on the server, they reach every
-- screen (under Server Authority a pose one client makes is seen by no one else). The targets are
-- attachments on the frame; each screen turns the pedal ones (VehicleController). Everything made
-- here goes with the welds when the rider gets off.
local function poseRider(
	character: Model,
	humanoid: Humanoid,
	frame: BasePart,
	rider: Vehicles.Rider,
	fit: number,
	s: State
)
	local function point(name: string, x: number, y: number, z: number, turn: CFrame?): Attachment
		local a = Instance.new("Attachment")
		a.Name = name
		a.CFrame = CFrame.new(x * fit, y * fit, z * fit) * (turn or CFrame.identity)
		a.Parent = frame
		table.insert(s.welds, a)
		return a
	end
	local function control(
		name: string,
		kind: Enum.IKControlType,
		from: string,
		to: string,
		target: Attachment,
		pole: Attachment?,
		priority: number
	)
		local chainRoot, endEffector = character:FindFirstChild(from), character:FindFirstChild(to)
		if not (chainRoot and endEffector) then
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
		ik.Parent = humanoid
		table.insert(s.welds, ik)
	end
	local saddle, grip, crank = rider.saddle, rider.grip, rider.crank
	local lean = CFrame.Angles(-math.rad(rider.leanDegrees), 0, 0)
	-- (the upper body alone turns at the waist: a chain of one part; from the hips it barely moves)
	control(
		"RideLean",
		Enum.IKControlType.Rotation,
		"UpperTorso",
		"UpperTorso",
		point("RideLean", 0, saddle[2] + 1, saddle[3], lean),
		nil,
		if rider.leanFirst then 0 else 3 -- (a higher one is applied later)
	)
	for side, x in { Left = -1, Right = 1 } do
		local hand = point(`RideGrip{side}`, grip[1] * x, grip[2], grip[3])
		local elbow = point(`RideElbow{side}`, 2 * x, grip[2], saddle[3]) -- out to the side and back
		control(`RideHand{side}`, Enum.IKControlType.Position, `{side}UpperArm`, `{side}Hand`, hand, elbow, 2)
		local pedal = point(`RidePedal{side}`, rider.pedalX * x, crank[2], crank[3])
		local knee = point(`RideKnee{side}`, 0.9 * x, saddle[2], grip[3] - 1.5) -- ahead, over the front wheel
		control(`RideFoot{side}`, Enum.IKControlType.Position, `{side}UpperLeg`, `{side}Foot`, pedal, knee, 1)
	end
end

-- (2026-12-25) From one bicycle to the other with packages on the first: not until they're off it,
-- as it can't be put away then.
local function loadedOnOther(player: Player, s: State, vehicle: Vehicles.Vehicle): boolean
	return s.model ~= nil and s.vehicleId ~= vehicle.id and JobService.loadedCount(player) > 0
end

-- On the vehicle: fixed under the rider, facing their way, at the vehicle's speed.
local function mount(player: Player, s: State, vehicle: Vehicles.Vehicle): boolean
	local humanoid, root = humanoidOf(player)
	if not (humanoid and root) then
		return false
	end
	if s.model and s.vehicleId ~= vehicle.id then
		putAway(player, s) -- another vehicle was out: one at a time
	end
	local body = s.model or build(player, vehicle)
	if not body then
		return false
	end
	-- (B2 testing, 2026-12-15) Out of the world while it's moved under the rider and welded, so every
	-- screen gets it whole, already in place (as park() does the other way). Moved and welded where it
	-- stands, the rider's own screen (which moves the character itself with Server Authority off)
	-- could get the weld before the move and pull the rider to where the bike was parked.
	body.Parent = nil
	-- The rider is raised onto the saddle while riding (an R15 rider's hips sit on its top; any
	-- other rig goes up by seatRaise); the bike hangs from the root, its wheels on the ground.
	local hip = s.hip or humanoid.HipHeight
	local raisedHip = hip + vehicle.seatRaise
	local rider = vehicle.rider
	local drop = if rider and player.Character then hipsDrop(player.Character) else nil
	local fit = (body:GetAttribute("RiderFit") :: number?) or 1
	if rider and drop then
		raisedHip = (rider.saddle[2] - rider.ground) * fit + drop - root.Size.Y / 2
	end
	local look = root.CFrame.LookVector
	local flat = CFrame.lookAt(root.Position, root.Position + Vector3.new(look.X, 0, look.Z))
	local feet = flat * CFrame.new(0, -(root.Size.Y / 2 + raisedHip), 0)
	placeBody(body, feet)
	clearWelds(s)
	-- One part (the biggest) hangs from the root by a Weld called VehicleMount, so the rider's own
	-- screen can tilt the bike in turns (VehicleController); the rest is fixed to that part.
	local frame: BasePart? = nil
	for _, part in body:GetDescendants() do
		if part:IsA("BasePart") and (not frame or part.Size.Magnitude > frame.Size.Magnitude) then
			frame = part
		end
	end
	if not frame then
		return false
	end
	for _, part in body:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
			if part:GetAttribute("Turns") then
				-- (the Road Bike, 2026-12-25) a wheel or the cranks: each screen turns it on this weld
				-- (VehicleController); the server never does
				local turn = Instance.new("Weld")
				turn.Name = "TurnWeld"
				turn.Part0 = frame
				turn.Part1 = part
				turn.C0 = frame.CFrame:ToObjectSpace(part.CFrame)
				turn.Parent = part
				table.insert(s.welds, turn)
			elseif part ~= frame then
				local fixed = Instance.new("WeldConstraint")
				fixed.Part0 = frame
				fixed.Part1 = part
				fixed.Parent = part
				table.insert(s.welds, fixed)
			end
		end
	end
	local mountWeld = Instance.new("Weld")
	mountWeld.Name = "VehicleMount"
	mountWeld.Part0 = root
	mountWeld.Part1 = frame
	mountWeld.C0 = root.CFrame:ToObjectSpace(frame.CFrame)
	mountWeld.C1 = CFrame.identity
	mountWeld.Parent = frame
	table.insert(s.welds, mountWeld)
	-- where the wheels touch the ground, from the root (the lean turns about it)
	body:SetAttribute("GroundOffset", root.Size.Y / 2 + raisedHip)
	if rider and drop and player.Character then
		poseRider(player.Character, humanoid, frame, rider, fit, s)
	end
	body.Parent = player.Character
	s.hip = hip
	humanoid.HipHeight = raisedHip
	s.model = body
	s.vehicleId = vehicle.id
	s.last = vehicle.id
	s.riding = true
	if player.Character then
		CollisionService.setRiding(player.Character, true) -- (a closed work area stops a rider)
	end
	s.jump = { usePower = humanoid.UseJumpPower, power = humanoid.JumpPower, height = humanoid.JumpHeight }
	if not vehicle.canJump then
		humanoid.JumpPower = 0
		humanoid.JumpHeight = 0
	end
	MovementService.setVehicleSpeed(player, vehicle.speed, vehicle.limit)
	-- Last, and never fatal (2026-12-19): a player's attributes share 1024 bytes, and on a well-used
	-- save Roblox refuses a new one. Mounting is complete either way.
	local ok, err = pcall(player.SetAttribute, player, "Riding", true)
	if not ok then
		warn(`[Vehicles] {player.Name}: couldn't set Riding ({err})`)
	end
	return true
end

----------------------------------------------------------------------------------------------------
-- What a player can do
----------------------------------------------------------------------------------------------------

-- Get on: the parked vehicle if it's near, or it comes to the player (outdoors only).
function VehicleService.ride(player: Player, asked: unknown): (boolean, string?)
	local vehicle = pick(player, asked)
	if not vehicle then
		return false, VehicleRules.message("NotOwned")
	end
	local s = stateOf(player)
	if s.riding and s.vehicleId == vehicle.id then
		return true, nil
	end
	local ok, reason = VehicleRules.canRide(situation(player, vehicle))
	if not ok then
		return false, VehicleRules.message(reason)
	end
	local _, root = humanoidOf(player)
	local near = s.model ~= nil
		and s.vehicleId == vehicle.id
		and root ~= nil
		and (centerOf(s.model) - root.Position).Magnitude <= PARK.reach
	if not near and not outdoors(player) then
		return false, VehicleRules.message("Indoors")
	end
	-- (closed work areas) walked in on foot: no getting on in there. A rider caught inside as it
	-- closed keeps riding, and is let out (WorkBarrierService).
	if root and WorkBarrierService.contains(root.Position) then
		return false, VehicleRules.message("WorkArea")
	end
	if loadedOnOther(player, s, vehicle) then
		return false, VehicleRules.message("Loaded")
	end
	if not mount(player, s, vehicle) then
		return false, VehicleRules.message("NoSpot")
	end
	JobService.rideChanged(player) -- (a delivery route: getting on loads the packages)
	return true, nil
end

-- Park it beside the player (getting off first if they're on it).
function VehicleService.bring(player: Player, asked: unknown): (boolean, string?)
	local vehicle = pick(player, asked)
	if not vehicle then
		return false, VehicleRules.message("NotOwned")
	end
	local sit = situation(player, vehicle)
	if not sit.loaded or not sit.owns then
		return false, VehicleRules.message(if sit.loaded then "NotOwned" else "NotLoaded")
	elseif sit.level < sit.unlockLevel then
		return false, VehicleRules.message("Level")
	elseif sit.seated then
		return false, VehicleRules.message("Seated") -- (Q-T6) never brought to a car's seat
	elseif not outdoors(player) then
		return false, VehicleRules.message("Indoors")
	end
	local at = findSpot(player, vehicle)
	if not at then
		return false, VehicleRules.message("NoSpot")
	end
	local s = stateOf(player)
	if loadedOnOther(player, s, vehicle) then
		return false, VehicleRules.message("Loaded")
	end
	if s.model and s.vehicleId ~= vehicle.id then
		putAway(player, s)
	end
	park(player, s, vehicle, at)
	return true, nil
end

-- Get off: it parks beside the player, or is put away if there's nowhere safe to leave it.
function VehicleService.getOff(player: Player, why: string?): (boolean, string?)
	local s = stateOf(player)
	if not s.riding then
		return true, nil
	end
	local vehicle = Vehicles.get(s.vehicleId)
	local at = vehicle and findSpot(player, vehicle)
	if vehicle and at then
		park(player, s, vehicle, at)
		JobService.rideChanged(player) -- (a delivery route: the next stop's package into hands)
		return true, why
	end
	putAway(player, s)
	JobService.rideChanged(player) -- (no bike: every package in hands)
	return true,
		if why
			then `{why}. Your bike is back in the Garage`
			else "No room to park here: it's back in the Garage"
end

function VehicleService.putAway(player: Player): (boolean, string?)
	if JobService.loadedCount(player) > 0 then
		return false, VehicleRules.message("Loaded") -- (Milestone 7A) packages are on it
	end
	putAway(player, stateOf(player))
	return true, nil
end

function VehicleService.isRiding(player: Player): boolean
	local s = states[player]
	return s ~= nil and s.riding
end

----------------------------------------------------------------------------------------------------

-- Every rider, a few times a second: anyone who mayn't ride now gets off; a parked vehicle its
-- owner no longer owns is put away.
local function check()
	for player, s in states do
		local vehicle = Vehicles.get(s.vehicleId)
		if not vehicle or not s.model then
			continue
		end
		if s.riding then
			local ok, reason = VehicleRules.canRide(situation(player, vehicle))
			if not ok then
				-- (dying needs no message: the respawn says it all; nor sitting down, Q-T6: the bike
				-- simply parks beside the seat)
				local why = if reason == "Dead" or reason == "Seated"
					then nil
					else VehicleRules.message(reason)
				local _, message = VehicleService.getOff(player, why)
				send(player, message)
			end
		elseif not InventoryService.owns(player, vehicle.id) then
			putAway(player, s)
			send(player)
		end
	end
end

-- The rider's character is going (died, respawning): their vehicle parks where they were if that's
-- safe, else it goes back to the Garage.
local function onCharacterGone(player: Player)
	local s = states[player]
	if s and s.riding then
		VehicleService.getOff(player)
		send(player)
	end
end

function VehicleService.Start()
	folder = Instance.new("Folder")
	folder.Name = "Vehicles"
	folder.Parent = Workspace

	-- (Milestone 7A) Delivery routes: JobService asks whether the player is riding and whether their
	-- bike is out, and says which packages are on it.
	JobService.setVehicleCheck(function(player: Player)
		local s = states[player]
		return s ~= nil and s.riding, s ~= nil and s.model ~= nil, if s then s.vehicleId else nil
	end)
	-- (closed work areas) every rider: their own body is what the barrier stops
	WorkBarrierService.addSource(function()
		local list = {}
		for player, s in states do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if s.riding and character and root and root:IsA("BasePart") then
				table.insert(list, {
					key = character :: Instance,
					bodies = { WorkBarrierService.body(root.CFrame, root.Size) },
					setPass = function(passing: boolean)
						CollisionService.setRiding(character, not passing and stateOf(player).riding)
					end,
					tell = function(text: string)
						send(player, text)
					end,
				})
			end
		end
		return list
	end)
	JobService.onLoad(function(player: Player, props: { string })
		loads[player] = if #props > 0 then props else nil
		local s = states[player]
		if s and s.model and s.vehicleId then
			dressCargo(player, s.model, s.vehicleId, s)
		end
	end)
	-- (Milestone 7A) a cargo accessory fitted or removed: the Garage shows it at once
	CargoService.onChanged(function(player: Player, vehicleId: string)
		local s = states[player]
		if s and s.model and s.vehicleId == vehicleId then
			dressCargo(player, s.model, vehicleId, s)
		end
		send(player)
	end)

	-- Each vehicle's look for pictures (the Garage and Shopping): a copy of its asset in
	-- ReplicatedStorage.PropMeshes (made by PropService), named as its catalog item's `model`.
	task.spawn(function()
		local shared = ReplicatedStorage:WaitForChild("PropMeshes", 60)
		local assets = ServerStorage:FindFirstChild("GrindLineAssets")
		if not (shared and assets) then
			return
		end
		for _, vehicle in Vehicles.LIST do
			local asset = assets:FindFirstChild(vehicle.prop)
			if asset and not shared:FindFirstChild(vehicle.prop) then
				local copy = asset:Clone()
				for _, d in copy:GetDescendants() do
					if d:IsA("BasePart") then
						d.Anchored = true
						d.CanCollide = false
						d.CanQuery = false
						d.CanTouch = false
					elseif d:IsA("Script") or d:IsA("LocalScript") then
						d:Destroy()
					end
				end
				copy.Name = vehicle.prop
				copy.Parent = shared
			end
		end
	end)

	local function watch(player: Player)
		player.CharacterRemoving:Connect(function()
			onCharacterGone(player)
		end)
		player.CharacterAdded:Connect(function(character)
			local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
			if humanoid then
				humanoid.Died:Connect(function()
					onCharacterGone(player)
				end)
			end
		end)
	end
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player)
		local s = states[player]
		if s then
			putAway(player, s)
		end
		states[player] = nil
		loads[player] = nil
	end)

	local getLimiter = RateLimiter.new(3, 0.5)
	Net.func("GetVehicles").OnServerInvoke = function(player: Player)
		if not getLimiter:allow(player) then
			return nil
		end
		return view(player)
	end

	local actionLimiter = RateLimiter.new(4, 1)
	Net.event("VehicleAction").OnServerEvent
		:Connect(function(player: Player, action: unknown, vehicleId: unknown)
			if type(action) ~= "string" or (vehicleId ~= nil and type(vehicleId) ~= "string") then
				return
			end
			if not actionLimiter:allow(player) then
				return
			end
			local ok, message
			if action == "Ride" then
				ok, message = VehicleService.ride(player, vehicleId)
			elseif action == "Bring" then
				ok, message = VehicleService.bring(player, vehicleId)
			elseif action == "GetOff" then
				ok, message = VehicleService.getOff(player)
			elseif action == "PutAway" then
				ok, message = VehicleService.putAway(player)
			else
				return
			end
			local _ = ok
			send(player, message)
		end)

	task.spawn(function()
		while true do
			task.wait(CHECK_SECONDS)
			-- (Milestone 11.6) one error skips this tick, never the loop for the whole server
			local ok, problem = pcall(function()
				check()
			end)
			if not ok then
				warn(`[VehicleService] tick: {problem}`)
			end
		end
	end)
end

return VehicleService
