--!strict
-- Headroom (2026-12-25): the sums behind HeadroomController. A full jump lifts a player's head about
-- 6.4 studs, and heads aren't solid in Roblox, so under a room's 10-stud ceiling it went 1.2 through.
-- No Roblox APIs, so it can be tested with Lune.
local Headroom = {}

Headroom.LOW = 13 -- studs from the feet to the ceiling: under this a full jump doesn't fit
Headroom.LOOK = 14 -- studs up from the middle of the player: how far a ceiling matters
Headroom.CLEAR = 0.4 -- studs left between the head and the ceiling

local OVER = 1.25 -- a jump goes this much higher than the sum says (more on a slow phone: rise)

-- Is the ceiling low? `feet` and `ceiling` are heights; no ceiling in reach is the open air.
function Headroom.low(feet: number, ceiling: number?): boolean
	return ceiling ~= nil and ceiling - feet < Headroom.LOW
end

-- The jump that fits: the player's own (`normal`, a JumpPower), or less, so that a head whose top is at
-- `head` stops short of the ceiling.
function Headroom.jump(normal: number, head: number, ceiling: number?, gravity: number): number
	if ceiling == nil then
		return normal
	end
	local room = math.max(0, ceiling - head - Headroom.CLEAR) / OVER
	return math.min(normal, math.sqrt(2 * gravity * room))
end

-- The fastest someone in the air may still go up, in the `dt` seconds until the next look.
function Headroom.rise(speed: number, head: number, ceiling: number?, dt: number): number
	if ceiling == nil or speed <= 0 then
		return speed
	end
	return math.min(speed, math.max(0, ceiling - head - Headroom.CLEAR) / math.max(dt, 1 / 240))
end

return Headroom
