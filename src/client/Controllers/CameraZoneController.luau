--!strict
-- CameraZoneController (2026-12-25, with Residential; QA section 19's note on the landing camera): a
-- closer camera on the few stairs where it jumps. Each is marked by an unseen part tagged CameraZone,
-- with MaxZoom in studs (Util/CameraZones). Inside one, this player's own farthest zoom
-- (CameraMaxZoomDistance) eases in to it; on the way out it's as before, and the camera goes back to
-- the distance the player had chosen. Nothing goes to the server.
--
-- (2026-12-25, Julie on a phone in the truck stop's restrooms: "i kept getting stuck in ceiling") It's
-- a tight place, so inside one a phone's player doesn't jump by themself at what they walk into (a
-- toilet, a partition). The jump button works as always. And where the zone says NoClimbing (the
-- restrooms, all on one floor) nobody climbs up onto a toilet or a sink by walking at it.
--
-- A player who zooms in closer inside the zone keeps that. Someone in first person, or driving,
-- notices nothing.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local CameraZones = require(ReplicatedStorage.Shared.Util.CameraZones)

local CameraZoneController = {}

local CHECK = 0.1 -- seconds between checks of where the player is
local SETTLE = 0.6 -- seconds the camera takes to get where the player's zoom sends it
local FOLLOWS = 10 -- studs: looking at a spot nearer the player than this, it's following them

local player = Players.LocalPlayer

local current: BasePart? = nil -- the zone the player is in
local chosen = 12.5 -- the distance the player has chosen (Roblox's own, to begin with)
local settled: number? = nil -- when the camera will be where the player's own zooming in sends it
local moving: RBXScriptConnection? = nil
local recent: { number } = {} -- the last few distances seen (Util/CameraZones steady)

local function stopMoving()
	if moving then
		moving:Disconnect()
		moving = nil
	end
end

-- The game's own limits (StarterPlayer's), as they are for everyone.
local widest, closest = player.CameraMaxZoomDistance, player.CameraMinZoomDistance

local function release()
	stopMoving()
	player.CameraMaxZoomDistance = widest
	player.CameraMinZoomDistance = closest
end

local function seen(camera: Camera): number
	return (camera.CFrame.Position - camera.Focus.Position).Magnitude
end

-- The player zoomed in by hand: once the camera has settled, that's their distance.
local function zoomedIn()
	settled = os.clock() + SETTLE
	table.clear(recent)
end

local function limitOf(zone: BasePart): number
	return tonumber(zone:GetAttribute("MaxZoom")) or CameraZones.MAX_ZOOM
end

-- In: the farthest zoom comes down from where the camera is to the zone's. `from`: the zone just
-- left for this one, if they touch (a stair and its landing): with the same limit nothing changes.
local function enter(zone: BasePart, camera: Camera, from: BasePart?)
	local limit = limitOf(zone)
	if from and limitOf(from) == limit then
		return
	end
	release()
	local at = math.min(math.max(seen(camera), limit), widest)
	if chosen <= limit then
		player.CameraMaxZoomDistance = limit
		return -- (closer than the limit already)
	end
	player.CameraMaxZoomDistance = at
	moving = RunService.RenderStepped:Connect(function(dt: number)
		local done
		at, done = CameraZones.step(at, limit, dt)
		player.CameraMaxZoomDistance = at
		if done then
			stopMoving()
		end
	end)
end

-- Out: the nearest zoom pushes the camera back to where the player had it, then lets go.
local function leave(camera: Camera)
	release()
	local to = math.min(chosen, widest)
	local at = seen(camera)
	if to <= at + 0.5 then
		return
	end
	moving = RunService.RenderStepped:Connect(function(dt: number)
		local done
		at, done = CameraZones.step(at, to, dt)
		player.CameraMinZoomDistance = math.clamp(at, closest, widest)
		if done then
			release()
		end
	end)
end

-- Whether this player's character gets up onto what's in its way by itself: a jump (a touch screen's
-- own help), and climbing, off only where the zone says so.
local function getsUp(on: boolean, zone: BasePart?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.AutoJumpEnabled = on and player.AutoJumpEnabled
		local climbs = zone == nil or zone:GetAttribute("NoClimbing") ~= true
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, climbs)
	end
end

-- The zone the point is in (the one it's in already, while it is).
local function zoneAt(point: Vector3): BasePart?
	if current and current.Parent then
		if CameraZones.within(current.CFrame:PointToObjectSpace(point), current.Size, true) then
			return current
		end
	end
	for _, zone in CollectionService:GetTagged(CameraZones.TAG) do
		if zone:IsA("BasePart") and zone:IsDescendantOf(Workspace) then
			if CameraZones.within(zone.CFrame:PointToObjectSpace(point), zone.Size, false) then
				return zone
			end
		end
	end
	return nil
end

local function check()
	local camera = Workspace.CurrentCamera
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (camera and root and root:IsA("BasePart")) or camera.CameraType ~= Enum.CameraType.Custom then
		if current then
			current = nil
			release()
			getsUp(true)
		end
		table.clear(recent)
		return
	end
	if moving or (camera.Focus.Position - root.Position).Magnitude > FOLLOWS then
		table.clear(recent) -- (on its way in or out, or not with them yet: just joined, or just moved)
	elseif settled == nil then
		chosen = CameraZones.chosen(chosen, CameraZones.steady(recent, seen(camera)), false)
	elseif os.clock() >= settled then
		settled = nil
		chosen = CameraZones.chosen(chosen, seen(camera), true)
	end
	local zone = zoneAt(root.Position)
	if zone and current ~= zone then
		local from = current
		current = zone
		enter(zone, camera, from)
		getsUp(false, zone)
	elseif not zone and current then
		current = nil
		leave(camera)
		getsUp(true)
	end
end

function CameraZoneController.Start()
	UserInputService.PointerAction:Connect(
		function(wheel: number, _pan: Vector2, pinch: number, processed: boolean)
			if not processed and (wheel > 0 or pinch > 0) then
				zoomedIn()
			end
		end
	)
	UserInputService.TouchPinch:Connect(
		function(_touches, _scale, velocity: number, _state, processed: boolean)
			if not processed and velocity > 0 then
				zoomedIn()
			end
		end
	)
	-- (I zooms in while it's held, so again as it's let go; R3 goes round the controller's distances)
	local function pressed(input: InputObject, processed: boolean)
		if not processed and (input.KeyCode == Enum.KeyCode.I or input.KeyCode == Enum.KeyCode.ButtonR3) then
			zoomedIn()
		end
	end
	UserInputService.InputBegan:Connect(pressed)
	UserInputService.InputEnded:Connect(pressed)
	while true do
		task.wait(CHECK)
		check()
	end
end

return CameraZoneController
