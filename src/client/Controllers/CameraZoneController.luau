--!strict
-- CameraZoneController (2026-12-25, with Residential; QA section 19's note on the landing camera): a
-- closer camera on the few stairs where it jumps. Each is marked by an unseen part tagged CameraZone,
-- with MaxZoom in studs (Util/CameraZones). Inside one, this player's own farthest zoom
-- (CameraMaxZoomDistance) eases in to it; on the way out it's as before, and the camera goes back to
-- the distance the player had chosen. Nothing goes to the server.
--
-- A player who zooms in closer inside the zone keeps that. Someone in first person, or driving,
-- notices nothing.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CameraZones = require(ReplicatedStorage.Shared.Util.CameraZones)

local CameraZoneController = {}

local CHECK = 0.1 -- seconds between checks of where the player is
local BEHIND = 2 -- studs looked at behind the camera, for something it was pushed in by

local player = Players.LocalPlayer

local current: BasePart? = nil -- the zone the player is in
local chosen = 0 -- the distance the player has chosen (0: not known yet)
local moving: RBXScriptConnection? = nil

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

-- Nothing solid just behind the camera: it's as far out as the player put it.
local function clearBehind(camera: Camera): boolean
	local from, at = camera.Focus.Position, camera.CFrame.Position
	local away = at - from
	if away.Magnitude < 0.5 then
		return true
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = if player.Character then { player.Character } else {}
	params.RespectCanCollide = true
	return Workspace:Raycast(from, away + away.Unit * BEHIND, params) == nil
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

-- The zone the point is in (the one it's in already, while it is), and whether any is near.
local function zoneAt(point: Vector3): (BasePart?, boolean)
	local near = false
	if current and current.Parent then
		if CameraZones.within(current.CFrame:PointToObjectSpace(point), current.Size, true) then
			return current, true
		end
	end
	for _, zone in CollectionService:GetTagged(CameraZones.TAG) do
		if zone:IsA("BasePart") and zone:IsDescendantOf(Workspace) then
			near = near or (zone.Position - point).Magnitude <= CameraZones.NEAR
			if CameraZones.within(zone.CFrame:PointToObjectSpace(point), zone.Size, false) then
				return zone, true
			end
		end
	end
	return nil, near
end

local function check()
	local camera = Workspace.CurrentCamera
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (camera and root and root:IsA("BasePart")) or camera.CameraType ~= Enum.CameraType.Custom then
		if current then
			current = nil
			release()
		end
		return
	end
	local zone, near = zoneAt(root.Position)
	if zone then
		if current ~= zone then
			local from = current
			current = zone
			if from == nil and chosen == 0 then
				chosen = seen(camera)
			end
			enter(zone, camera, from)
		elseif not moving then
			chosen = CameraZones.chosenInside(chosen, seen(camera), clearBehind(camera), limitOf(zone))
		end
	elseif current then
		current = nil
		leave(camera)
	elseif near and not moving then
		chosen = CameraZones.chosen(chosen, seen(camera), clearBehind(camera))
	end
end

function CameraZoneController.Start()
	while true do
		task.wait(CHECK)
		check()
	end
end

return CameraZoneController
