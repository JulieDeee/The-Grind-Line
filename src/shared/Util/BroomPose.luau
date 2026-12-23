--!strict
-- (Executive Development, 2026-12-23: "both hands on the handle, one near the top and one lower,
-- standing and sweeping, on small, standard and tall bodies") Where the push broom goes on this
-- body, and where each fist closes round its handle, worked out from the body's own arms so both
-- hands reach it. EquipmentService then puts each arm on IK to its fist.
--
-- Before, the broom was one size at one lean, its head always `ahead` in front, and the hands were
-- sent to fixed places on its handle. Those were out of the arms' reach (most of all the lower
-- hand's), so the IK stopped short and both hands hung in the air above the handle's end (Department
-- 12's picture, 2026-12-23).
--
-- Now, for each body:
--   * the upper (right) fist is as high up the handle as is in front of the chest and in reach;
--   * the lower (left) fist is as far below it as the left arm reaches;
--   * the lean, the broom's size (so the upper fist is at BroomPose.TOP of the handle) and how much
--     nearer than `ahead` the head sits are chosen so both are in reach. The head comes at most
--     BroomPose.NEARER nearer, so it stays inside the circle the sweeping clears (`reach` 1.7, and
--     2.3 with the Pro Push Broom): the work itself doesn't change;
--   * each fist closes round the handle: the handle runs through the palm, front to back across the
--     hand, the thumb up the handle, the wrist toward its shoulder.
--
-- Everything is in the character's root space: x right, y up, z back (the player faces -z). Plain
-- numbers, no Roblox types, so the Lune tests check it on small, standard and tall bodies.

local BroomPose = {}

export type Vec = { x: number, y: number, z: number }
-- One arm as the body has it: its shoulder joint, its length from there to the hand's middle, and
-- where the palm is on the hand (the hand's grip point, in the hand's own space).
export type Arm = { shoulder: Vec, length: number, palm: Vec }
-- A hand round the handle: its middle and its axes (the hand's own x, y, z), the point of the
-- handle in its palm, and how far it is from its shoulder (a share of the arm's length).
export type Fist = { at: Vec, right: Vec, up: Vec, back: Vec, grip: Vec, reach: number }
export type Pose = {
	foot: Vec, -- the middle of the bristles' bottom edge, on the floor
	lean: number, -- radians back from upright, toward the player
	scale: number, -- the broom mesh's scale
	top: number, -- how far up the handle (studs from the foot) the upper fist is
	low: number, -- and the lower one
	right: Fist, -- the upper hand
	left: Fist, -- the lower hand
	fits: boolean, -- both hands within BroomPose.REACH of their shoulders (false: as near as they go)
}

BroomPose.MESH_Y = 2.972 -- the broom mesh's height at scale 1, from the bristles' bottom to the handle's end
BroomPose.SCALE = { 1.2, 2.0 } -- the broom's scale on a body whose middle is 3 studs up (and with the body)
BroomPose.TOP = 0.9 -- the upper fist this far up the handle (the end shows above it)
-- Each hand at most this share of its arm from its shoulder, the upper one and the lower one, so
-- the strokes (Config/ToolMotion "Push") don't pull a straight arm off the handle.
BroomPose.REACH = { 0.9, 0.94 }
BroomPose.GAP = { 0.55, 1.2 } -- the two fists this far apart on the handle (times the body's size)
BroomPose.NEARER = 1.2 -- the head at most this much nearer than `ahead` (studs)
-- The broom at most this far toward the lower hand's side (times the body's size): it's the lower
-- hand that reaches farthest, as people hold a push broom a little to one side.
BroomPose.SIDE = 0.5
BroomPose.BELOW = 0.2 -- the upper hand at least this share of its arm below the shoulder (not up at it)
BroomPose.LEAN = { 18, 44, 32 } -- the handle's lean from upright: the least, the most, the one liked best (degrees)

local function v(x: number, y: number, z: number): Vec
	return { x = x, y = y, z = z }
end
local function add(a: Vec, b: Vec): Vec
	return v(a.x + b.x, a.y + b.y, a.z + b.z)
end
local function sub(a: Vec, b: Vec): Vec
	return v(a.x - b.x, a.y - b.y, a.z - b.z)
end
local function mul(a: Vec, k: number): Vec
	return v(a.x * k, a.y * k, a.z * k)
end
local function dot(a: Vec, b: Vec): number
	return a.x * b.x + a.y * b.y + a.z * b.z
end
local function cross(a: Vec, b: Vec): Vec
	return v(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
end
local function len(a: Vec): number
	return math.sqrt(dot(a, a))
end
BroomPose.v, BroomPose.add, BroomPose.sub, BroomPose.mul = v, add, sub, mul
BroomPose.dot, BroomPose.cross, BroomPose.len = dot, cross, len

-- The handle's direction up from the foot, at `lean` (radians back toward the player).
function BroomPose.up(lean: number): Vec
	return v(0, math.cos(lean), math.sin(lean))
end

-- A fist round the handle at `grip`, the handle running up along `u`, for `arm`.
function BroomPose.fist(grip: Vec, u: Vec, arm: Arm): Fist
	-- The wrist's side: toward the shoulder, square to the handle.
	local w = sub(arm.shoulder, grip)
	local up = sub(w, mul(u, dot(w, u)))
	up = if len(up) > 1e-4 then mul(up, 1 / len(up)) else v(0, 1, 0)
	-- Across the hand, front to back: the thumb (the hand's front) up the handle.
	local back = mul(u, -1)
	local right = cross(up, back)
	-- The hand's middle, with its palm on the handle.
	local p = arm.palm
	local at = sub(grip, add(add(mul(right, p.x), mul(up, p.y)), mul(back, p.z)))
	return {
		at = at,
		right = right,
		up = up,
		back = back,
		grip = grip,
		reach = len(sub(at, arm.shoulder)) / math.max(arm.length, 1e-3),
	}
end

-- One candidate: the head `nearer` than `ahead`, the broom `side` toward the lower hand, at
-- `lean` degrees. The upper fist as high up as is below the shoulder, in front of the chest and in
-- reach; the lower one as far below it as its arm reaches. nil if they can't both reach.
local function candidate(
	right: Arm,
	left: Arm,
	floor: number,
	front: number,
	ahead: number,
	body: number,
	nearer: number,
	side: number,
	lean: number
): Pose?
	local u = BroomPose.up(math.rad(lean))
	local centre = (right.shoulder.x + left.shoulder.x) / 2
	local toward = if left.shoulder.x < right.shoulder.x then -1 else 1
	local foot = v(centre + toward * side, floor, -(ahead - nearer))
	local least = BroomPose.SCALE[1] * body * BroomPose.MESH_Y * BroomPose.TOP
	local most = BroomPose.SCALE[2] * body * BroomPose.MESH_Y * BroomPose.TOP
	local highest = right.shoulder.y - BroomPose.BELOW * right.length
	-- (from just above where the handle passes the chest's front and the shoulder's height: higher
	-- up it never fits)
	local margin = 0.5 * body
	local s = math.min(most, (front - foot.z) / u.z + margin, (highest - floor) / u.y + margin)
	while s >= least - 1e-6 do
		local upper = BroomPose.fist(add(foot, mul(u, s)), u, right)
		if upper.at.z <= front and upper.at.y <= highest then
			if upper.reach > BroomPose.REACH[1] then
				return nil -- lower down the handle it's only farther from the shoulder
			end
			local g = BroomPose.GAP[2] * body
			while g >= BroomPose.GAP[1] * body - 1e-6 do
				local lower = BroomPose.fist(add(foot, mul(u, s - g)), u, left)
				if lower.reach <= BroomPose.REACH[2] then
					return {
						foot = foot,
						lean = math.rad(lean),
						scale = s / (BroomPose.MESH_Y * BroomPose.TOP),
						top = s,
						low = s - g,
						right = upper,
						left = lower,
						fits = true,
					}
				end
				g -= 0.05
			end
			return nil -- lower down the handle the upper hand only reaches farther
		end
		s -= 0.1
	end
	return nil
end

-- The pose for a body: its two arms (the right one holds the top), the floor's height and the front
-- of its chest (root space), how far ahead the sweeping is, and the body's size (1 for a body whose
-- middle is 3 studs up). The head as near `ahead` as fits, then the broom as near the middle, then
-- the lean nearest the liked one, then the fists farthest apart.
function BroomPose.solve(
	right: Arm,
	left: Arm,
	floor: number,
	front: number,
	ahead: number,
	body: number
): Pose
	local nearer = 0
	while nearer <= BroomPose.NEARER + 1e-6 do
		local side = 0
		while side <= BroomPose.SIDE * body + 1e-6 do
			local best: Pose? = nil
			local bestKey = math.huge
			for lean = BroomPose.LEAN[1], BroomPose.LEAN[2], 2 do
				local pose = candidate(right, left, floor, front, ahead, body, nearer, side, lean)
				if pose then
					local key = math.abs(lean - BroomPose.LEAN[3]) * 10 - (pose.top - pose.low)
					if key < bestKey then
						best, bestKey = pose, key
					end
				end
			end
			if best then
				return best
			end
			side += 0.1 * body
		end
		nearer += 0.2
	end
	-- Nothing fits (an unusual body): the pose that comes closest, its hands as near as they go.
	local closest: Pose? = nil
	local worst = math.huge
	local centre = (right.shoulder.x + left.shoulder.x) / 2
	local toward = if left.shoulder.x < right.shoulder.x then -1 else 1
	local least = BroomPose.SCALE[1] * body * BroomPose.MESH_Y * BroomPose.TOP
	local most = BroomPose.SCALE[2] * body * BroomPose.MESH_Y * BroomPose.TOP
	for lean = BroomPose.LEAN[1], BroomPose.LEAN[2], 2 do
		local u = BroomPose.up(math.rad(lean))
		local foot = v(centre + toward * BroomPose.SIDE * body, floor, -(ahead - BroomPose.NEARER))
		local top = math.clamp((front - foot.z) / u.z, least, most)
		local gap = BroomPose.GAP[1] * body
		local upper = BroomPose.fist(add(foot, mul(u, top)), u, right)
		local lower = BroomPose.fist(add(foot, mul(u, top - gap)), u, left)
		local miss = math.max(upper.reach, lower.reach)
		if miss < worst then
			worst = miss
			closest = {
				foot = foot,
				lean = math.rad(lean),
				scale = top / (BroomPose.MESH_Y * BroomPose.TOP),
				top = top,
				low = top - gap,
				right = upper,
				left = lower,
				fits = false,
			}
		end
	end
	return closest :: Pose
end

return BroomPose
