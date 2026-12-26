--!strict
-- Headroom (2026-12-25): the sums behind HeadroomController. A full jump lifts a player's head about
-- 6.4 studs, and heads aren't solid in Roblox, so under a room's 10-stud ceiling it went 1.2 through.
-- No Roblox APIs, so it can be tested with Lune.
local Headroom = {}

Headroom.LOOK = 14 -- studs up from the middle of the player: how far a ceiling matters
Headroom.CLEAR = 1.2 -- studs left over the head, for the step up onto what a jump lands on (a chair's back)
Headroom.LEAST = 1.2 -- studs: with less room than this (up on a bed), no jump at all
-- Studs from the feet to the top of the hair, for the tallest body (7.5), and a little for its landing
Headroom.TALLEST = 7.8

local OVER = 1.25 -- a jump goes this much higher than the sum says (more on a slow phone: rise)

-- The jump that fits: the player's own (`normal`, a JumpPower), or less, so that a head whose top is at
-- `head` stops short of the ceiling. (Heights; no ceiling in reach is the open air.)
function Headroom.jump(normal: number, head: number, ceiling: number?, gravity: number): number
	if ceiling == nil then
		return normal
	end
	local room = math.max(0, ceiling - head - Headroom.CLEAR) / OVER
	return if room < Headroom.LEAST then 0 else math.min(normal, math.sqrt(2 * gravity * room))
end

-- The fastest someone in the air may still go up, in the `dt` seconds until the next look.
function Headroom.rise(speed: number, head: number, ceiling: number?, dt: number): number
	if ceiling == nil or speed <= 0 then
		return speed
	end
	return math.min(speed, math.max(0, ceiling - head - Headroom.CLEAR) / math.max(dt, 1 / 240))
end

-- Can the tallest player stand on something whose top is `room` studs under the ceiling? (QA,
-- 2026-12-25: up on 2B's bed a tall player's head was 1.1 studs through the ceiling for as long as they
-- stood there.) Where they can't, nobody gets up on it (PropService.keepOff).
function Headroom.fits(room: number): boolean
	return room >= Headroom.TALLEST
end

return Headroom
