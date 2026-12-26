--!strict
-- HeadroomController (2026-12-25; Julie, of the truck stop's restrooms: "i kept getting stuck in
-- ceiling", and of Maplewood's house cleaning: "your head gets stuck in the ceiling when you are trying
-- to clean"). Under a low ceiling, anywhere in the game, a jump is only as high as the room
-- (Util/Headroom), so the head stays under it. On a slow phone the game carries a jump on for longer, so
-- in the air it's slowed under the ceiling. Outside and in tall rooms everything is as before.
-- The ceiling is looked for over the player and a step ahead (over the head only: a dresser or a fence
-- in front is no ceiling), so no room needs anything marked in it.
-- Up on something with too little room over it (a desk in an office 8 studs high), the body stands
-- lower, its legs down in the desk, so the head and the camera stay in the room: the jump alone can't see
-- to that, since a player steps up onto anything lower than their hips. On a room's own floor, out under
-- an awning or a truck, nobody's stance changes: only once they've stepped up from where they fitted.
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
local UP = 0.3 -- studs: standing this much higher than where they last fitted, they're up on something
local EASE = 10 -- a second: how fast a stance still too high comes down (up on an edge)
local FAST = 30 -- the same, with the head through the ceiling
local STUCK = 0.15 -- seconds with the head through: then they slide back to where they last fitted
local SLIDE = 12 -- studs a second
local DROP = 12 -- the same, straight down

local player = Players.LocalPlayer
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.RespectCanCollide = true

local normal = 0 -- the player's own JumpPower: the server's (0 on a bike or at the wheel)
local set: number? = nil -- the one put on last here: any other is the server's
local whose: Humanoid? = nil
local barred = false -- no room for a jump: the jump itself is off (its pose alone lifts a head by 0.9)

local stance = 0 -- the body's own HipHeight: the server's (raised on a bike)
local low: number? = nil -- the one put on last here
local fitted: number? = nil -- the height of the floor they last fitted on
local place: Vector3? = nil -- and where that was
local extra = 0 -- lower still, up on an edge with the floor beside it under their middle
local through = 0 -- seconds the head has been through the ceiling

-- From the hips to the top of the head, standing straight: by the body's own joints (an animation's
-- nod must not move the stance).
local function upperOf(character: Model, root: BasePart, head: BasePart): number
	local sum = root.Size.Y / 2 + head.Size.Y / 2
	local lower, upper = character:FindFirstChild("LowerTorso"), character:FindFirstChild("UpperTorso")
	for _, joint in
		{
			{ root, lower, "RootRigAttachment" },
			{ lower, upper, "WaistRigAttachment" },
			{ upper, head, "NeckRigAttachment" },
		} :: { { any } }
	do
		local a = joint[1] and joint[1]:FindFirstChild(joint[3])
		local b = joint[2] and joint[2]:FindFirstChild(joint[3])
		if not (a and b) then
			return root.Size.Y / 2 + head.Position.Y + head.Size.Y / 2 - root.Position.Y
		end
		sum += a.Position.Y - b.Position.Y
	end
	return sum
end

local function over(at: Vector3): number?
	local hit = Workspace:Blockcast(CFrame.new(at), BODY, Vector3.new(0, Headroom.LOOK, 0), params)
	return if hit then hit.Position.Y else nil
end

-- Up on something they don't fit on, the stance that keeps the head under the ceiling (`top`: the head's).
-- True where the head's to be held under it: not on a floor they walked along to under something low.
local function stand(
	character: Model,
	humanoid: Humanoid,
	root: BasePart,
	head: BasePart,
	top: number,
	ceiling: number?,
	dt: number
): boolean
	if humanoid.HipHeight ~= low then
		stance, low = humanoid.HipHeight, nil
	end
	local hips = root.Size.Y / 2
	local at = root.Position
	local down = Workspace:Raycast(at, Vector3.new(0, -(hips + stance + 2), 0), params)
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air
	local feet = at.Y - hips - humanoid.HipHeight
	local floor = if down then down.Position.Y elseif grounded then feet else nil
	local want, held, stuck = stance, false, false
	local above = ceiling ~= nil and top > ceiling + 0.05
	if normal == 0 or humanoid.Sit then
		extra = 0 -- on a bike or at the wheel, or sitting: as the server has it
	elseif floor == nil then
		-- high in the air; or wedged up on a window's trim, say, with nothing under the feet
		extra, held, stuck = 0, above, above
	else
		local upper = upperOf(character, root, head)
		local room = if ceiling then ceiling - floor else nil
		local on = if grounded then math.max(floor, feet) else floor
		if ceiling == nil or ceiling - on >= stance + upper then
			fitted, extra, held, stuck = floor, 0, true, above
			if grounded and not above then
				place = at
			end
		elseif fitted == nil then
			fitted = floor
		elseif on > fitted + UP or ceiling - fitted >= stance + upper then
			held, stuck = true, above
			want = Headroom.hip(stance, upper, room)
			local past = top - (ceiling - Headroom.GAP)
			if top > ceiling then
				extra = math.min(extra + past * FAST * dt, stance)
			elseif grounded and math.abs(root.AssemblyLinearVelocity.Y) < 4 then
				extra = math.clamp(extra + past * EASE * dt, 0, stance)
			end
			want = math.max(math.min(stance, Headroom.LOW), want - extra)
		else
			extra = 0
		end
	end
	if math.abs(want - humanoid.HipHeight) > 0.01 then
		humanoid.HipHeight = want
		low = if want == stance then nil else humanoid.HipHeight
	end
	-- (QA, 2026-12-26, section 24) The head through, and nothing under the feet: down. Walked into the
	-- corner by 7 Birch Court's fridge with the jump held, on a slow phone, a tall body hung there by the
	-- walls alone, and only sliding back never won: the next step pushed it in again.
	if stuck and not grounded then
		local speed = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(speed.X, math.min(speed.Y, -DROP), speed.Z)
	end
	-- (come to rest on a desk's monitor, say, where nobody fits however low they stand; or wedged)
	through = if stuck then through + dt else 0
	if through > STUCK and place then
		local back = Vector3.new(place.X - at.X, 0, place.Z - at.Z)
		if back.Magnitude > 0.1 then
			root.AssemblyLinearVelocity = back.Unit * SLIDE
				+ Vector3.new(0, math.min(0, root.AssemblyLinearVelocity.Y), 0)
		end
	end
	return held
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
		low, fitted, place, extra, through, barred = nil, nil, nil, 0, 0, false
		params.FilterDescendantsInstances = { character }
	end
	if humanoid.JumpPower ~= set then
		normal, set = humanoid.JumpPower, nil
	end
	local at = root.Position
	local top = head.Position.Y + head.Size.Y / 2
	local ceiling = over(at)
	local held = stand(character, humanoid, root, head, top, ceiling, dt)
	local state = humanoid:GetState()
	local air = state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall
	-- on their feet too, a head that's under the ceiling stays there (a piece's edge can shove a body up)
	if air or held then
		local speed = root.AssemblyLinearVelocity
		local rise = Headroom.rise(speed.Y, top, ceiling, dt, if air then nil else 0)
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
		if barred ~= (power == NONE) then
			barred = power == NONE
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, not barred)
		end
	end
	local zone = CameraZoneController.zone()
	local jumps = player.AutoJumpEnabled and zone == nil and (normal == 0 or humanoid.JumpPower > 1)
	if humanoid.AutoJumpEnabled ~= jumps then
		humanoid.AutoJumpEnabled = jumps
	end
	-- (nor where there's no room for a jump: a body walked at a desk climbs its monitor like a ladder)
	local climbs = not (barred or (zone and zone:GetAttribute("NoClimbing") == true))
	if humanoid:GetStateEnabled(Enum.HumanoidStateType.Climbing) ~= climbs then
		humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, climbs)
	end
end

function HeadroomController.Start()
	RunService.PreSimulation:Connect(check)
end

return HeadroomController
