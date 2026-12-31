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
-- Plants that belong to the map have sets of their own (COURTYARD, OPEN_GROUND: FarPlantController).
--
-- Pure Luau: no Roblox APIs, no requires.

local FarFlowers = {}

-- A set of distances. A garden bed's are the ones just below, and what's used where none is given.
export type Range = { NEAR: number, START: number, GONE: number, BAND: number, FADE_SECONDS: number }

-- Distances from the camera, in studs. A plant is about 2 across. (Tried in Studio, 2026-12-26, across
-- Willow Crescent: with none drawn at 200 the bare soil could be made out; at 240, only much enlarged.)
FarFlowers.NEAR = 60 -- nearer than this a plant is there at once, however fast the player came
FarFlowers.START = 160 -- nearer than this a bed is whole
FarFlowers.GONE = 240 -- and from here on nothing of it is drawn
FarFlowers.BAND = 20 -- a plant fades over this much of the way

FarFlowers.FADE_SECONDS = 1.5 -- and never faster than this, from a car either
FarFlowers.CHECK_SECONDS = 0.1
FarFlowers.REST_SECONDS = 4 -- a bed just finished is left alone until its flowers have stopped growing

-- The townhomes' window boxes, front gardens and terraces (Residential, 2026-12-26): down the courtyard
-- both rows are over the triangles a view may have, so their plants go this near. A plant is some 25 pixels
-- high there on a computer's screen. The fade is quicker than a bed's: at 1.5 seconds one coming nearer on
-- a bike (29 studs a second) would still see a plant jump from a quarter see-through to solid.
FarFlowers.COURTYARD = { NEAR = 30, START = 50, GONE = 80, BAND = 12, FADE_SECONDS = 1 } :: Range

-- Flower beds on open ground, seen right across it (Willow Crescent Park, 2026-12-28): its 36 clumps draw
-- about 288,000 triangles from any distance, and the homes' front walks across the street look at them from
-- some 145 studs. A clump there is about as high on the screen as a townhome's plant at 80. A car passes on
-- Market Street at 50 studs a second, so NEAR is the courtyard's: at 50 a clump would still be a fifth
-- see-through and jump to solid.
FarFlowers.OPEN_GROUND = { NEAR = 30, START = 90, GONE = 140, BAND = 20, FADE_SECONDS = 1.5 } :: Range

local BEDS: Range = {
	NEAR = FarFlowers.NEAR,
	START = FarFlowers.START,
	GONE = FarFlowers.GONE,
	BAND = FarFlowers.BAND,
	FADE_SECONDS = FarFlowers.FADE_SECONDS,
}

-- From 0 to 1, never near each other for two that come one after the other (steps of the golden ratio).
function FarFlowers.spread(index: number): number
	return (index * 0.618034) % 1
end

-- A plant's turn to go, from 0 (the first) to 1: the front row's before the back row's, and never two
-- neighbours one after the other (`index`: its place in the bed).
function FarFlowers.turn(tall: boolean, index: number): number
	return (if tall then 0.5 else 0) + 0.5 * FarFlowers.spread(index)
end

-- How see-through a plant should be from this far: 0 solid, 1 not drawn.
function FarFlowers.wanted(distance: number, turn: number, range: Range?): number
	local r = range or BEDS
	local from = r.START + turn * (r.GONE - r.BAND - r.START)
	return math.clamp((distance - from) / r.BAND, 0, 1)
end

-- How see-through it is after `seconds` more: on its way there from `now`, no faster than FADE_SECONDS.
function FarFlowers.toward(
	now: number,
	wanted: number,
	distance: number,
	seconds: number,
	range: Range?
): number
	local r = range or BEDS
	if distance < r.NEAR then
		return wanted
	end
	local most = seconds / r.FADE_SECONDS
	return math.clamp(wanted, now - most, now + most)
end

return FarFlowers
