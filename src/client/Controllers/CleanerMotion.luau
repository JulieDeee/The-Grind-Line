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

-- Things between these heights above the ground are in the head's way: from kerbs, steps and low walls
-- (measured in Studio: from 0.7 up, its rim went into a truck well's wall) to a handrail's top bar (up
-- to 1.3, it went under the rail between two posts).
local LOW, HIGH = 0.3, 3.2
local ABOVE = 0.7 -- and where the ground itself rises ahead (a ramp's foot), only what's this far up
local SLOPE = 0.5 -- a surface facing up at least this much is ground, not something in the way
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
	-- How the ground rises ahead of the feet (a ramp: what's in the way is measured along it).
	local here = Workspace:Raycast(
		(at * CFrame.new(0, -feet + STEP, 0)).Position,
		Vector3.new(0, -2 * STEP, 0),
		params
	)
	local lean = if here and here.Normal.Y > 0.8 then at:VectorToObjectSpace(here.Normal) else Vector3.yAxis
	local rise = lean.Z / lean.Y -- (studs up for each stud forward)
	local across = -lean.X / lean.Y -- (and to the right)

	-- What's ahead, as wide as the head, from the body's middle out (so a rail's posts are found too).
	local far = ahead + r + gap
	local function inFront(from: number): number?
		local hit = Workspace:Blockcast(
			at * CFrame.new(0, -feet + (from + HIGH) / 2, 0),
			Vector3.new(2 * r, HIGH - from, 0.1),
			at:VectorToWorldSpace(Vector3.new(0, rise * far, -far)),
			params
		)
		if not hit then
			return nil
		elseif hit.Normal.Y > SLOPE then
			return if from < ABOVE then inFront(ABOVE) else nil
		end
		return hit.Distance / math.sqrt(1 + rise * rise)
	end
	local room: CleanerPose.Room = { ahead = inFront(LOW) }
	-- What's beside it, where it would lie.
	local lies = CleanerPose.place(ahead, body, room, 0)
	local wide = r + gap + CleanerPose.SHIFT
	local function beside(way: number): number?
		local hit = Workspace:Blockcast(
			at * CFrame.new(0, -feet - lies.z * rise + (LOW + HIGH) / 2, lies.z),
			Vector3.new(0.1, HIGH - LOW, r),
			at:VectorToWorldSpace(Vector3.new(way * wide, way * wide * across, 0)),
			params
		)
		return if hit and hit.Normal.Y <= SLOPE then hit.Distance / math.sqrt(1 + across * across) else nil
	end
	room.left, room.right = beside(-1), beside(1)
	local swing = ToolMotion.offset(ToolMotion.TOOLS.SurfaceCleaner, t)
	local want = CleanerPose.place(ahead, body, room, swing)
	-- The ground under it. From a kerb or a step down to lower ground, it rests on the edge while its
	-- near side is still over it.
	local function groundAt(z: number): (number?, Vector3)
		local under = Workspace:Raycast(
			(at * CFrame.new(want.x, -feet + STEP, z)).Position,
			Vector3.new(0, -2 * STEP, 0),
			params
		)
		if not under then
			return nil, Vector3.yAxis
		end
		return under.Position.Y - (at.Position.Y - feet),
			if under.Normal.Y > 0.8 then under.Normal else Vector3.yAxis
	end
	local depth = r * math.cos(want.tilt)
	local below, slope = groundAt(want.z)
	local near, nearSlope = groundAt(want.z + depth)
	local ground = below or 0
	if near and near + rise * depth - ground > LOW then
		ground, slope = near + rise * depth, nearSlope
	end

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
