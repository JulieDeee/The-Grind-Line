--!strict
-- The garden job's finished flowers, seen from far away. Near the player a bed always shows in full. From
-- START on its plants go one at a time, each fading out slowly: the low front row first (the bed's stone
-- edge hides most of it from there), then the tall row behind it. From GONE on none is drawn. Each player's
-- screen decides for itself (WorkController), by the distance to its camera.
--
-- Why: a house's 20 plants cost about 73,600 triangles at any distance, and Willow Crescent's nine houses
-- see most of each other's beds (Residential, 2026-12-24). A lighter copy of a plant saved nothing: the
-- engine's lightest version of these meshes has all their triangles.
--
-- Pure Luau: no Roblox APIs, no requires.

local FarFlowers = {}

-- Distances from the camera, in studs. A plant is about 2 across. (Tried in Studio, 2026-12-26, across
-- Willow Crescent: with none drawn at 200 the bare soil could be made out; at 240, only much enlarged.)
FarFlowers.NEAR = 60 -- nearer than this a plant is there at once, however fast the player came
FarFlowers.START = 160 -- nearer than this a bed is whole
FarFlowers.GONE = 240 -- and from here on nothing of it is drawn
FarFlowers.BAND = 20 -- a plant fades over this much of the way

FarFlowers.FADE_SECONDS = 1.5 -- and never faster than this, from a car either
FarFlowers.CHECK_SECONDS = 0.1
FarFlowers.REST_SECONDS = 4 -- a bed just finished is left alone until its flowers have stopped growing

-- A plant's turn to go, from 0 (the first) to 1: the front row's before the back row's, and never two
-- neighbours one after the other (`index`: its place in the bed; steps of the golden ratio spread out).
function FarFlowers.turn(tall: boolean, index: number): number
	return (if tall then 0.5 else 0) + 0.5 * ((index * 0.618034) % 1)
end

-- How see-through a plant should be from this far: 0 solid, 1 not drawn.
function FarFlowers.wanted(distance: number, turn: number): number
	local from = FarFlowers.START + turn * (FarFlowers.GONE - FarFlowers.BAND - FarFlowers.START)
	return math.clamp((distance - from) / FarFlowers.BAND, 0, 1)
end

-- How see-through it is after `seconds` more: on its way there from `now`, no faster than FADE_SECONDS.
function FarFlowers.toward(now: number, wanted: number, distance: number, seconds: number): number
	if distance < FarFlowers.NEAR then
		return wanted
	end
	local most = seconds / FarFlowers.FADE_SECONDS
	return math.clamp(wanted, now - most, now + most)
end

return FarFlowers
