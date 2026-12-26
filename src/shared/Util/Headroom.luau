--!strict
-- Headroom (2026-12-25): the sums behind HeadroomController. A full jump lifts a player's head about
-- 6.4 studs, and heads aren't solid in Roblox, so under a room's 10-stud ceiling it went 1.2 through.
-- No Roblox APIs, so it can be tested with Lune.
local Headroom = {}

Headroom.LOOK = 14 -- studs up from the middle of the player: how far a ceiling matters
Headroom.CLEAR = 1.2 -- studs left over the head, for the step up onto what a jump lands on (a chair's back)
Headroom.LEAST = 1.2 -- studs: with less room than this (up on a bed), no jump at all
Headroom.GAP = 0.15 -- studs kept between a head and the ceiling, up on something
Headroom.LOW = 0.1 -- the lowest a stance goes: the body right down on what it stands on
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

-- The fastest someone may still go up, in the `dt` seconds until the next look, `clear` studs under the
-- ceiling (in the air: CLEAR).
function Headroom.rise(speed: number, head: number, ceiling: number?, dt: number, clear: number?): number
	if ceiling == nil or speed <= 0 then
		return speed
	end
	local left = ceiling - head - (clear or Headroom.CLEAR)
	return math.min(speed, math.max(0, left) / math.max(dt, 1 / 240))
end

-- How high a body stands (its HipHeight) on something `room` studs under the ceiling: as ever where it
-- fits, and else lower, so the head stays under. `upper`: from the hips to the top of the head.
function Headroom.hip(normal: number, upper: number, room: number?): number
	if room == nil then
		return normal
	end
	return math.min(normal, math.max(Headroom.LOW, room - Headroom.GAP - upper))
end

-- Can the tallest player stand on something whose top is `room` studs under the ceiling? (QA,
-- 2026-12-25: up on 2B's bed a tall player's head was 1.1 studs through the ceiling for as long as they
-- stood there.) Where they can't, nobody gets up on it (PropService.keepOff).
function Headroom.fits(room: number): boolean
	return room >= Headroom.TALLEST
end

return Headroom
