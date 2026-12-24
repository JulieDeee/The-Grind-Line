--!strict
-- The surface cleaner's head on this screen (the Commercial Pressure Washer; Util/CleanerPose): it
-- lies on the ground in front, swings gently side to side, and keeps out of walls, rails and columns.
-- The handlebar and the hands on it stay where EquipmentService put them; the wand reaches from the
-- bar to the head's swivel, whatever its length. ToolMotionController calls `step` once a frame for
-- each player holding one.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CleanerPose = require(ReplicatedStorage.Shared.Util.CleanerPose)
local ToolMotion = require(ReplicatedStorage.Shared.Config.ToolMotion)

local CleanerMotion = {}

-- Things this far above the floor are in the head's way (a kerb or a step isn't: the head rides up).
local LOW, HIGH = 0.7, 1.3
local STEP = 1.4 -- the ground at most this much higher or lower than the feet; more is an edge

export type State = { x: number, z: number, tilt: number, ground: number }

function CleanerMotion.step(
	equipment: Instance,
	root: BasePart,
	humanoid: Humanoid,
	params: RaycastParams,
	state: State?,
	t: number,
	dt: number
): State?
	local holder = equipment:FindFirstChild("Holder")
	local wand = equipment:FindFirstChild("Wand")
	local head = equipment:FindFirstChild("Head")
	local wandWeld = wand and wand:FindFirstChild("Joint")
	local headWeld = head and head:FindFirstChild("Joint")
	local ahead = equipment:GetAttribute("Ahead")
	if
		not (
			holder
			and holder:IsA("BasePart")
			and wand
			and wand:IsA("BasePart")
			and head
			and head:IsA("BasePart")
		)
		or not (wandWeld and wandWeld:IsA("Weld") and headWeld and headWeld:IsA("Weld"))
		or type(ahead) ~= "number"
	then
		return nil -- (its parts are still arriving)
	end
	local feet = humanoid.HipHeight + root.Size.Y / 2
	local body = math.clamp(feet / 3, 0.75, 1.4)
	local r, gap = CleanerPose.RADIUS, CleanerPose.GAP
	local at = root.CFrame
	local low = -feet + (LOW + HIGH) / 2

	-- What's ahead, as wide as the head, from the body's middle out (so a rail's posts are found too).
	local front = Workspace:Blockcast(
		at * CFrame.new(0, low, 0),
		Vector3.new(2 * r, HIGH - LOW, 0.1),
		at.LookVector * (ahead + r + gap),
		params
	)
	local room: CleanerPose.Room = { ahead = if front then front.Distance else nil }
	-- What's beside it, where it would lie.
	local lies = CleanerPose.place(ahead, body, room, 0)
	local middle = (at * CFrame.new(0, low, lies.z)).Position
	local side = at.RightVector * (r + gap + CleanerPose.SHIFT)
	local onLeft = Workspace:Raycast(middle, -side, params)
	local onRight = Workspace:Raycast(middle, side, params)
	room.left = onLeft and onLeft.Distance
	room.right = onRight and onRight.Distance
	local swing = ToolMotion.offset(ToolMotion.TOOLS.SurfaceCleaner, t)
	local want = CleanerPose.place(ahead, body, room, swing)
	-- The ground under it (a ramp, a kerb).
	local under = Workspace:Raycast(
		(at * CFrame.new(want.x, -feet + STEP, want.z)).Position,
		Vector3.new(0, -2 * STEP, 0),
		params
	)
	local ground = if under then under.Position.Y - (at.Position.Y - feet) else 0
	local slope = if under and under.Normal.Y > 0.8 then under.Normal else Vector3.yAxis

	-- It gives way to a wall at once, and eases back out.
	local s = state or { x = want.x, z = want.z, tilt = want.tilt, ground = ground }
	local ease = math.min(1, dt * 8)
	s.x += (want.x - s.x) * math.min(1, dt * 14)
	s.z = if want.z > s.z then want.z else s.z + (want.z - s.z) * ease
	s.tilt = if want.tilt > s.tilt then want.tilt else s.tilt + (want.tilt - s.tilt) * ease
	s.ground += (ground - s.ground) * math.min(1, dt * 14)

	local place: CleanerPose.Place = { x = s.x, y = r * math.sin(s.tilt), z = s.z, tilt = s.tilt }
	local hub = CleanerPose.hub(place, -feet, s.ground)
	-- the head, level with the ground under it, its middle half its own height up
	local up = at:VectorToObjectSpace(slope)
	local flat = CFrame.fromMatrix(
		Vector3.new(place.x, -feet + s.ground + place.y, place.z),
		Vector3.xAxis - up * up.X,
		up
	)
	local headAt = flat * CFrame.Angles(s.tilt, 0, 0) * CFrame.new(0, head.Size.Y / 2, 0)
	local inHolder = holder.CFrame:ToObjectSpace(at)
	headWeld.C0 = inHolder * headAt
	-- the wand, from the bar to the swivel
	local top = (at:ToObjectSpace(holder.CFrame)).Position
	local foot = Vector3.new(hub.x, hub.y, hub.z)
	local length = (foot - top).Magnitude
	if math.abs(wand.Size.X - length) > 0.02 then
		wand.Size = Vector3.new(length, wand.Size.Y, wand.Size.Z)
	end
	wandWeld.C0 = inHolder * CFrame.lookAt((top + foot) / 2, foot) * CFrame.Angles(0, math.rad(90), 0)
	return s
end

return CleanerMotion
