--!strict
-- HeadroomController (2026-12-25; Julie, of the truck stop's restrooms: "i kept getting stuck in
-- ceiling", and of Maplewood's house cleaning: "your head gets stuck in the ceiling when you are trying
-- to clean"). Under a low ceiling, anywhere in the game, a jump is only as high as the room
-- (Util/Headroom), so the head stays under it. On a slow phone the game carries a jump on for longer, so
-- in the air it's slowed under the ceiling. Outside and in tall rooms everything is as before.
-- The ceiling is looked for over the player and a step ahead (over the head only: a dresser or a fence
-- in front is no ceiling), so no room needs anything marked in it.
-- It's all on this player's own screen, for their own character; nothing goes to the server.
--
-- On a touch screen Roblox jumps for the player at what they walk into. In a home that stays: it's the
-- way over a coffee table (in Maplewood Apts 2B a piece of trash lies behind a gap too narrow to walk
-- through). Nobody gets up on the taller furniture under a low ceiling (PropService.keepOff).
-- In a camera zone (the restrooms, the narrow stairs) it's off, and where the zone says NoClimbing (the
-- restrooms, all on one floor) nobody climbs up onto a toilet or a sink by walking at it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CameraZoneController = require(script.Parent.CameraZoneController)
local Headroom = require(ReplicatedStorage.Shared.Util.Headroom)

local HeadroomController = {}

local BODY = Vector3.new(1.2, 0.4, 1.2) -- what goes up: a head
local AHEAD = 3 -- studs: about how far a player walks while a jump goes up

local NONE = 0.01 -- a JumpPower for no jump: never 0, which is the server's own (a rider, a driver)

local player = Players.LocalPlayer
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = true

local normal = 0 -- the player's own JumpPower: the server's (0 on a bike or at the wheel)
local set: number? = nil -- the one put on last here: any other is the server's
local whose: Humanoid? = nil

local function over(at: Vector3): number?
	local hit = Workspace:Blockcast(CFrame.new(at), BODY, Vector3.new(0, Headroom.LOOK, 0), params)
	return if hit then hit.Position.Y else nil
end

local function check(dt: number)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local head = character and character:FindFirstChild("Head")
	if not (character and humanoid and root and head and root:IsA("BasePart") and head:IsA("BasePart")) then
		return
	end
	if whose ~= humanoid then
		whose, set = humanoid, nil
		params.FilterDescendantsInstances = { character }
	end
	if humanoid.JumpPower ~= set then
		normal, set = humanoid.JumpPower, nil
	end
	local at = root.Position
	local top = head.Position.Y + head.Size.Y / 2
	local ceiling = over(at)
	local state = humanoid:GetState()
	if state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall then
		local speed = root.AssemblyLinearVelocity
		local rise = Headroom.rise(speed.Y, top, ceiling, dt)
		if rise < speed.Y then
			root.AssemblyLinearVelocity = Vector3.new(speed.X, rise, speed.Z)
		end
	end
	local way = humanoid.MoveDirection
	if way.Magnitude > 0.1 then
		local from, step = Vector3.new(at.X, top, at.Z), way.Unit * AHEAD
		if not Workspace:Raycast(from, step, params) then
			local next = over(from + step)
			if next and (ceiling == nil or next < ceiling) then
				ceiling = next
			end
		end
	end
	if normal > 0 then
		local power = math.max(NONE, Headroom.jump(normal, top, ceiling, Workspace.Gravity))
		if math.abs(power - humanoid.JumpPower) > NONE / 2 then
			humanoid.JumpPower = power
			set = humanoid.JumpPower -- (as the engine keeps it, to compare with)
		end
	end
	local zone = CameraZoneController.zone()
	local jumps = player.AutoJumpEnabled and zone == nil and (normal == 0 or humanoid.JumpPower > 1)
	if humanoid.AutoJumpEnabled ~= jumps then
		humanoid.AutoJumpEnabled = jumps
	end
	local climbs = not (zone and zone:GetAttribute("NoClimbing") == true)
	if humanoid:GetStateEnabled(Enum.HumanoidStateType.Climbing) ~= climbs then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, climbs)
	end
end

function HeadroomController.Start()
	RunService.PreSimulation:Connect(check)
end

return HeadroomController
