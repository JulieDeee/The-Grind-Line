--!strict
-- (Commercial Pressure Washer, 2026-12-24) Where the surface cleaner goes: a round floor head pushed
-- along in front, a wand up from its swivel, and a handlebar held in both hands.
--   * solve: the bar and the two fists on this body, worked out from its own arms, so both hands are
--     on the grips whatever its size. The bar stays there; only the head and the wand move.
--   * place: the head on the ground in front. With a wall, a rail or a column in the way it comes in
--     toward the feet, and when there's no room left even there it tips up on its back edge; with one
--     beside it, it moves over. So it never goes through what a player can't walk through.
-- The head is only what is seen: the work is done in the step's own circle (Config/Items: reach and
-- ahead), checked by the server as for every other tool.
--
-- Everything is in the character's root space: x right, y up, z back (the player faces -z). Plain
-- numbers, no Roblox types, so Lune tests it. EquipmentService builds the pose; each screen moves the
-- head (CleanerMotion).

-- (in Roblox by instance; in Lune, which has no `script`, by path)
local BroomPose = if script then require(script.Parent.BroomPose) else (require :: any)("./BroomPose")

local CleanerPose = {}

type Vec = { x: number, y: number, z: number }
type Arm = { shoulder: Vec, length: number, palm: Vec }
type Fist = { at: Vec, right: Vec, up: Vec, back: Vec, grip: Vec, reach: number }
export type Pose = {
	bar: Vec, -- the handlebar's middle
	right: Fist,
	left: Fist,
	fits: boolean, -- both hands within REACH of their shoulders (false: as near as they go)
}
export type Room = {
	ahead: number?, -- studs from the root to the nearest thing in the head's way (nil: clear)
	left: number?, -- and from the head's middle to one on its left and right
	right: number?,
}
export type Place = {
	x: number, -- the head's middle, from the root
	y: number, -- its underside's middle, above the floor (0 lying flat)
	z: number,
	tilt: number, -- radians, its front edge up
}

CleanerPose.RADIUS = 1.5 -- the head's
CleanerPose.HUB = 0.62 -- the swivel, above the head's underside
CleanerPose.GAP = 0.12 -- kept between the head and what's in its way
CleanerPose.TOES = 0.55 -- the head's back edge at least this far in front of the body's middle
CleanerPose.SHIFT = 0.8 -- sideways at most
-- The arms nearly straight, as one is pushed (measured in Studio, 2026-12-24): a hand can't turn far at
-- its wrist, so with bent arms or the hands closer than the shoulders it stops 0.2 to 0.3 off the bar.
CleanerPose.REACH = 0.97 -- each hand at most this share of its arm from its shoulder
CleanerPose.GRIP = 0.13 -- each fist this far outside its shoulder (times the body's size)
CleanerPose.FRONT = 0.45 -- the bar this far in front of the chest (times the body's size)
CleanerPose.LOWEST = 2.0 -- and at least this far above the floor (times the body's size): the hips

local v = BroomPose.v

-- The bar and the fists for a body: its arms, the floor's height, the front of its chest and its
-- size (1 for a body whose middle is 3 studs up). The bar as low as both hands reach, from the hips up.
function CleanerPose.solve(right: Arm, left: Arm, floor: number, front: number, body: number): Pose
	local z = front - CleanerPose.FRONT * body
	local wide = math.abs(right.shoulder.x - left.shoulder.x) / 2 + CleanerPose.GRIP * body
	local best: Pose? = nil
	local bestReach = math.huge
	local y = floor + CleanerPose.LOWEST * body
	local top = math.max(right.shoulder.y, left.shoulder.y)
	while y <= top + 1e-6 do
		-- each fist closes round the bar from above, its thumb toward the middle
		local r = BroomPose.fist(v(wide, y, z), v(-1, 0, 0), right)
		local l = BroomPose.fist(v(-wide, y, z), v(1, 0, 0), left)
		local reach = math.max(r.reach, l.reach)
		if reach < bestReach then
			bestReach = reach
			best = { bar = v(0, y, z), right = r, left = l, fits = reach <= CleanerPose.REACH }
		end
		if reach <= CleanerPose.REACH then
			break
		end
		y += 0.05
	end
	return best :: Pose
end

-- Where the head lies, `ahead` in front with this room round it, swung `sway` to the side.
function CleanerPose.place(ahead: number, body: number, room: Room, sway: number): Place
	local r, gap = CleanerPose.RADIUS, CleanerPose.GAP
	local toes = CleanerPose.TOES * body
	local near = math.min(ahead, toes + r)
	local far, tilt = ahead, 0
	if room.ahead then
		far = math.min(ahead, room.ahead - gap - r)
		if far < near then
			-- no room to lie flat: up on its back edge, as far as it takes
			local depth = math.clamp((room.ahead - gap - toes) / (2 * r), 0.05, 1)
			tilt = math.acos(depth)
			far = toes + r * depth
		end
	end
	local most = CleanerPose.SHIFT
	local x = math.clamp(sway, -most, most)
	local leftmost = if room.left then r + gap - room.left else -math.huge
	local rightmost = if room.right then room.right - r - gap else math.huge
	if leftmost > rightmost then
		x = (leftmost + rightmost) / 2 -- narrower than the head: down its middle
	else
		x = math.clamp(x, leftmost, rightmost)
	end
	return { x = math.clamp(x, -most, most), y = r * math.sin(tilt), z = -far, tilt = tilt }
end

-- The swivel's place (the wand's lower end) for a head lying there, `ground` above the floor.
function CleanerPose.hub(place: Place, floor: number, ground: number): Vec
	-- the swivel stands on the head, so it leans back with it
	return v(
		place.x,
		floor + ground + place.y + CleanerPose.HUB * math.cos(place.tilt),
		place.z + CleanerPose.HUB * math.sin(place.tilt)
	)
end

return CleanerPose
