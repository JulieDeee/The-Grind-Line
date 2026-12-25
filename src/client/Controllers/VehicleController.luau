--!strict
-- Vehicles on this player's screen (Milestone 6.2; the server's VehicleService decides who rides,
-- where and how fast):
--   * every rider's pedals (playtest 2026-12-13): they turn with the rider's speed and the feet
--     follow them; stopped, the right foot goes down to the ground. The pose itself is the server's
--     IKControls (VehicleService.poseRider), which every screen sees; this only moves the pedals.
--   * your own lean: you and the bike tilt slightly into turns. Only on your screen.
--   * the sounds of every bike being ridden nearby: tyres and chain while moving, louder with
--     speed, and a soft freewheel tick when slowing to a stop. 3D, from the bike (Audio API).
--   * your parked bike: a "Ride" prompt that only you get (the server checks it's yours anyway).
--   * the Spoke & Pedal counter (Milestone 6.3): "Buy" opens the bike in Shopping with its Buy
--     sheet up, so the counter and the app are one purchase (the server's BuyItem). Once you own
--     every bike on sale it opens Shopping's Vehicles (the cargo basket, rack and kit, Milestone
--     7A) while a part isn't yours, then the Garage.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Items = require(ReplicatedStorage.Shared.Config.Items)
local Net = require(ReplicatedStorage.Shared.Net)
local Vehicles = require(ReplicatedStorage.Shared.Config.Vehicles)
local PhoneController = require(script.Parent.PhoneController)
local ShopApps = require(script.Parent.ShopApps)

local player = Players.LocalPlayer

local VehicleController = {}

local MOVING = 1.5 -- studs/s: below this the bike counts as stopped
local FADE = 6 -- how quickly sounds and the lean follow (per second)
local PROMPT_REACH = Vehicles.PARK.reach - 1 -- a little inside the server's own check

type Rider = {
	character: Model,
	bike: Model,
	vehicle: Vehicles.Vehicle,
	root: BasePart,
	frame: BasePart?, -- the part hanging from the VehicleMount weld
	roll: AudioPlayer?,
	freewheel: AudioPlayer?,
	audio: { Instance },
	volume: number,
	wasMoving: boolean,
	crank: number, -- the pedals' turn (radians)
	footDown: number, -- 0 pedaling .. 1 stopped with the right foot on the ground
	-- (the Road Bike, 2026-12-25) its wheels and cranks, on the server's TurnWelds
	turning: { { weld: Weld, base: CFrame, wheel: boolean } },
	wheel: number, -- the wheels' turn (radians)
	-- own rider only
	own: boolean,
	mount: Weld?,
	baseC0: CFrame?,
	lean: number,
	lastYaw: number?,
}

local riders: { [Model]: Rider } = {} -- by bike model

local function flatSpeed(part: BasePart): number
	local v = part.AssemblyLinearVelocity
	return Vector3.new(v.X, 0, v.Z).Magnitude
end

local function yawOf(cf: CFrame): number
	local look = cf.LookVector
	return math.atan2(-look.X, -look.Z)
end

local function audioOn(r: Rider)
	local frame = r.frame
	if not frame then
		return
	end
	local emitter = Instance.new("AudioEmitter")
	emitter.Name = "BikeSound"
	pcall(function()
		-- full volume close by, gone by 90 studs
		(emitter :: any):SetDistanceAttenuation({ [0] = 1, [20] = 0.6, [50] = 0.2, [90] = 0 })
	end)
	emitter.Parent = frame
	local function newPlayer(asset: string, looping: boolean): AudioPlayer
		local p = Instance.new("AudioPlayer")
		p.Asset = asset
		p.Looping = looping
		p.Volume = 0
		p.Parent = frame
		local wire = Instance.new("Wire")
		wire.SourceInstance = p
		wire.TargetInstance = emitter
		wire.Parent = p
		table.insert(r.audio, p)
		return p
	end
	table.insert(r.audio, emitter)
	r.roll = newPlayer(r.vehicle.sounds.roll, true)
	r.freewheel = newPlayer(r.vehicle.sounds.freewheel, false)
	local roll = r.roll :: AudioPlayer
	-- start somewhere in the loop, so two bikes never sound identical
	task.defer(function()
		if roll.IsReady and roll.TimeLength > 2 then
			roll.TimePosition = math.random() * (roll.TimeLength - 1)
		end
		roll:Play()
	end)
end

local function startOwn(r: Rider)
	r.own = true
	local mount = r.frame and r.frame:FindFirstChild("VehicleMount")
	if mount and mount:IsA("Weld") then
		r.mount = mount
		r.baseC0 = mount.C0
	end
end

local function stopOwn(r: Rider)
	r.own = false
end

-- (playtest 2026-12-13) Radians the cranks turn for each stud ridden on a full-size bike (about
-- 75 turns a minute at the bicycle's speed).
local CRANK_TURN = 0.31
-- (2026-12-25) Wheels and cranks turn only on bikes this near the camera (studs).
local TURN_REACH = 160

-- Moves a rider's pedals (the attachments the server's IKControls aim the feet at): round the
-- cranks while moving; stopped, the right foot down beside the bike. The sole sits on the pedal.
local function turnPedals(r: Rider, speed: number, moving: boolean, dt: number, k: number)
	local rider = r.vehicle.rider
	local frame = r.frame
	if not (rider and frame) then
		return
	end
	local left = frame:FindFirstChild("RidePedalLeft")
	local right = frame:FindFirstChild("RidePedalRight")
	if not (left and left:IsA("Attachment") and right and right:IsA("Attachment")) then
		return
	end
	local fit = (r.bike:GetAttribute("RiderFit") :: number?) or 1
	if moving then
		r.crank = (r.crank + speed * (rider.crankTurn or CRANK_TURN) / fit * dt) % (2 * math.pi)
	end
	local turn = if rider.forward then -r.crank else r.crank
	r.footDown += ((if moving then 0 else 1) - r.footDown) * k
	local c, radius = rider.crank, rider.crankRadius
	local function pedal(x: number, angle: number): Vector3
		return Vector3.new(rider.pedalX * x, c[2] + radius * math.sin(angle), c[3] - radius * math.cos(angle))
			* fit
	end
	local function sole(side: string): Vector3
		local foot = r.character:FindFirstChild(`{side}Foot`)
		return Vector3.new(0, if foot and foot:IsA("BasePart") then foot.Size.Y / 2 else 0.3, 0)
	end
	left.Position = pedal(-1, turn + math.pi) + sole("Left")
	local ground = Vector3.new(rider.pedalX + 0.5, rider.ground, c[3]) * fit
	right.Position = pedal(1, turn):Lerp(ground, r.footDown) + sole("Right")
end

-- (the Road Bike, 2026-12-25) Turns the wheels by the distance ridden, and the cranks with the
-- pedals above. Only on this screen, as the lean is.
local function turnParts(r: Rider, speed: number, moving: boolean, dt: number)
	local rider = r.vehicle.rider
	local camera = Workspace.CurrentCamera
	if not (moving and rider and r.frame and camera) or #r.turning == 0 then
		return
	end
	if (r.frame.Position - camera.CFrame.Position).Magnitude > TURN_REACH then
		return
	end
	local fit = (r.bike:GetAttribute("RiderFit") :: number?) or 1
	r.wheel = (r.wheel + speed * dt / ((rider.wheelRadius or 1) * fit)) % (2 * math.pi)
	for _, t in r.turning do
		t.weld.C0 = t.base * CFrame.Angles(-(if t.wheel then r.wheel else r.crank), 0, 0)
	end
end

local function addRider(character: Model, bike: Model)
	if riders[bike] then
		return
	end
	local vehicle = Vehicles.get(bike:GetAttribute("VehicleId"))
	local root = character:FindFirstChild("HumanoidRootPart")
	if not vehicle or not (root and root:IsA("BasePart")) then
		return
	end
	local frame: BasePart? = nil
	for _, d in bike:GetDescendants() do
		if d:IsA("Weld") and d.Name == "VehicleMount" and d.Part1 then
			frame = d.Part1
		end
	end
	local r: Rider = {
		character = character,
		bike = bike,
		vehicle = vehicle,
		root = root,
		frame = frame,
		audio = {},
		volume = 0,
		wasMoving = false,
		crank = 0,
		footDown = 1,
		turning = {},
		wheel = 0,
		own = false,
		lean = 0,
	}
	for _, d in bike:GetDescendants() do
		if d:IsA("Weld") and d.Name == "TurnWeld" and d.Parent then
			table.insert(r.turning, { weld = d, base = d.C0, wheel = d.Parent:GetAttribute("Turns") == "Wheel" })
		end
	end
	riders[bike] = r
	audioOn(r)
	if character == player.Character then
		startOwn(r)
	end
end

local function removeRider(bike: Model)
	local r = riders[bike]
	if not r then
		return
	end
	riders[bike] = nil
	stopOwn(r)
	for _, inst in r.audio do
		inst:Destroy()
	end
end

-- Watches a character for a bike being fixed to it (the server parents it there while riding).
local function watchCharacter(character: Model)
	local function check(child: Instance)
		if child:IsA("Model") and child:GetAttribute("VehicleId") then
			-- the mount weld arrives with the model; give replication a moment
			task.delay(0.1, function()
				if child.Parent == character then
					addRider(character, child)
				end
			end)
		end
	end
	for _, child in character:GetChildren() do
		check(child)
	end
	character.ChildAdded:Connect(check)
	character.ChildRemoved:Connect(function(child)
		if child:IsA("Model") and riders[child] then
			removeRider(child)
		end
	end)
end

local function watchPlayer(p: Player)
	if p.Character then
		watchCharacter(p.Character)
	end
	p.CharacterAdded:Connect(watchCharacter)
end

-- Your parked bike gets a Ride prompt that only you see.
local function watchParked(bike: Instance)
	if not bike:IsA("Model") or bike:GetAttribute("Owner") ~= player.UserId then
		return
	end
	-- (11.2, streaming) a bike parked far away has no parts on this screen yet, and its parts can
	-- leave and come back (taking the prompt with them): the prompt is made again when they arrive
	-- (the server streams a bike whole, Atomic)
	-- the prompt is on only while the bike is parked: once you ride, the same model moves onto your
	-- character
	local function parkedNow()
		local prompt = bike:FindFirstChild("RidePrompt", true)
		if prompt and prompt:IsA("ProximityPrompt") then
			prompt.Enabled = bike.Parent ~= nil
				and bike.Parent.Name == "Vehicles"
				and bike.Parent.Parent == Workspace
		end
	end
	if not bike:GetAttribute("RideWatched") then
		bike:SetAttribute("RideWatched", true)
		bike.DescendantAdded:Connect(function(d)
			if d:IsA("BasePart") then
				task.defer(watchParked, bike)
			end
		end)
		-- (Q-T11, 2026-12-19) connected once per bike, not again each time its parts stream back in
		bike:GetPropertyChangedSignal("Parent"):Connect(parkedNow)
	end
	local frame: BasePart? = nil
	for _, d in bike:GetDescendants() do
		if d:IsA("BasePart") and (not frame or d.Size.Magnitude > frame.Size.Magnitude) then
			frame = d
		end
	end
	if not frame or bike:FindFirstChild("RidePrompt", true) then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "RidePrompt"
	prompt.ActionText = "Ride"
	prompt.ObjectText = "Your bike"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = PROMPT_REACH
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = frame
	parkedNow()
	prompt.Triggered:Connect(function()
		Net.event("VehicleAction"):FireServer("Ride")
	end)
end

-- The Spoke & Pedal counter: the bicycles on sale there, the next one you don't own first.
local COUNTER = { "MainStreet", "BikeShop", "Counter", "PurchasePoint" }
-- the Cruiser's level: it's offered here before you can buy it, as it always was
local COUNTER_LEVEL = 5

local function counterOffer(): Items.ItemDef?
	for _, v in Vehicles.LIST do
		local item = Items.get(v.id)
		-- (2026-12-25: and that your level can buy, so a bike for later never hides the baskets)
		local need = item and item.requires and item.requires.level or 1
		local level = tonumber(player:GetAttribute("Level")) or 1
		if
			v.kind == "Bicycle"
			and item
			and item.available
			and (level >= need or need <= COUNTER_LEVEL)
			and not ShopApps.ownsItem(item.id)
		then
			return item
		end
	end
	return nil
end

-- (Milestone 7A) Once you have the bike: a cargo part (the basket, the rack) you don't own yet.
local function cargoLeft(): boolean
	for _, item in Items.shopList("Vehicle") do
		if item.category == "VehicleAccessory" and item.available and not ShopApps.ownsItem(item.id) then
			return true
		end
	end
	return false
end

local function watchCounter()
	local point: Instance? = Workspace:WaitForChild(COUNTER[1], 60)
	for i = 2, #COUNTER do
		point = point and point:WaitForChild(COUNTER[i], 30)
	end
	if not (point and point:IsA("BasePart")) then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "CounterPrompt"
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.HoldDuration = 0
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	local function refresh()
		local item = counterOffer()
		local cargo = not item and cargoLeft()
		prompt.ActionText = if item then "Buy" elseif cargo then "Shop" else "Open Garage"
		prompt.ObjectText = if item
			then `{item.name} · {Items.priceText(item)}`
			elseif cargo then "Baskets and racks"
			else "Spoke & Pedal"
	end
	refresh()
	prompt.PromptShown:Connect(refresh)
	-- a purchase changes it at once, even while it's on screen (after Shopping has the new inventory)
	Net.event("InventoryUpdate").OnClientEvent:Connect(function()
		task.defer(refresh)
	end)
	prompt.Triggered:Connect(function()
		local item = counterOffer()
		if item then
			PhoneController.OpenShop(nil, item.id, true)
		elseif cargoLeft() then
			PhoneController.OpenShop("Vehicle")
		else
			PhoneController.Open("Garage")
		end
	end)
	prompt.Parent = point
end

local function update(dt: number)
	local k = math.min(1, dt * FADE)
	for bike, r in riders do
		if not bike.Parent then
			removeRider(bike)
			continue
		end
		local speed = flatSpeed(r.root)
		local moving = speed > MOVING
		-- sound: louder with speed; a freewheel tick on slowing to a stop
		local target = if moving then math.clamp(speed / r.vehicle.speed, 0.25, 1) * 0.55 else 0
		r.volume += (target - r.volume) * k
		if r.roll then
			r.roll.Volume = r.volume
			r.roll.PlaybackSpeed = 0.85 + 0.3 * math.clamp(speed / r.vehicle.speed, 0, 1)
		end
		if r.wasMoving and not moving and r.freewheel then
			local fw = r.freewheel
			fw.TimePosition = 0
			fw.Volume = 0.35
			fw:Play()
			task.delay(1.1, function()
				fw:Stop()
			end)
		end
		r.wasMoving = moving

		turnPedals(r, speed, moving, dt, k)
		turnParts(r, speed, moving, dt)

		-- your own riding: lean into turns
		if r.own then
			local yaw = yawOf(r.root.CFrame)
			local turnRate = 0
			if r.lastYaw and dt > 0 then
				local d = yaw - r.lastYaw
				d = (d + math.pi) % (2 * math.pi) - math.pi
				turnRate = d / dt
			end
			r.lastYaw = yaw
			local maxLean = math.rad(r.vehicle.leanDegrees)
			local wanted = if moving
				then math.clamp(
					turnRate * 0.12 * math.clamp(speed / r.vehicle.speed, 0, 1),
					-maxLean,
					maxLean
				)
				else 0
			r.lean += (wanted - r.lean) * k
			local mount, base = r.mount, r.baseC0
			if mount and base and mount.Parent then
				local ground = Vector3.new(0, -((r.bike:GetAttribute("GroundOffset") :: number?) or 3), 0)
				mount.C0 = CFrame.new(ground) * CFrame.Angles(0, 0, r.lean) * CFrame.new(-ground) * base
			end
		end
	end
end

function VehicleController.Start()
	for _, p in Players:GetPlayers() do
		watchPlayer(p)
	end
	Players.PlayerAdded:Connect(watchPlayer)

	task.spawn(function()
		local folder = Workspace:WaitForChild("Vehicles", 30)
		if not folder then
			return
		end
		for _, bike in folder:GetChildren() do
			watchParked(bike)
		end
		folder.ChildAdded:Connect(function(bike)
			task.delay(0.1, function()
				watchParked(bike)
			end)
		end)
	end)

	task.spawn(watchCounter)

	RunService.RenderStepped:Connect(update)
end

return VehicleController
