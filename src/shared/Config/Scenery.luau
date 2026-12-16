--!strict
-- Small movements that make Maplewood feel alive (SceneryController), all on each player's own
-- screen: water pouring over the fountain's bowls, trees near you swaying a little in the wind,
-- and a few butterflies over the park's flower beds.

local Scenery = {}

-- The park fountain. Water spills over the rim of each bowl as a ring of thin streams (beams with
-- a moving streak, plus a few drops), and rings spread where it lands.
-- Measured from the fountain model: the top bowl's rim is 1.68 studs out at height 8.1, and it
-- drains into the middle bowl's water at 5.42; the middle bowl's rim is 3.5 out at 5.38, over
-- the pool's water at 1.68.
export type Fall = {
	streams: number, -- how many streams around the rim
	fromRadius: number,
	fromY: number,
	toRadius: number,
	toY: number,
	width: number,
	drops: number, -- drops per second
	dropSize: number,
}
export type Ripples = { radius: number, y: number, rate: number }
Scenery.Fountain = {
	x = -150,
	z = -108,
	falls = {
		{
			streams = 14,
			fromRadius = 1.68,
			fromY = 8.1,
			toRadius = 1.95,
			toY = 5.42,
			width = 0.33,
			drops = 60,
			dropSize = 0.42,
		},
		{
			streams = 26,
			fromRadius = 3.5,
			fromY = 5.38,
			toRadius = 3.8,
			toY = 1.68,
			width = 0.42,
			drops = 90,
			dropSize = 0.5,
		},
	} :: { Fall },
	ripples = {
		{ radius = 3.8, y = 1.68, rate = 16 },
		{ radius = 2.1, y = 5.42, rate = 7 },
	} :: { Ripples },
	-- the streams and drops are only drawn when you're this close (studs)
	SHOW_WITHIN = 160,
}

-- Trees: only the ones near you sway, gently, all moved by the same wind (each a little out of
-- step), so it costs little however many trees there are. A tree is any model with a part named
-- TrunkCollider; it leans from the ground, its trunk collider stays put.
Scenery.Sway = {
	RANGE = 70, -- studs from the camera
	MAX_TREES = 18, -- the nearest this many
	MAX_PARTS = 3000, -- at most this many parts moved per update
	UPDATES = 15, -- per second
	LEAN = 0.45, -- degrees, at the strongest
	-- the wind blows from the west (towards +x): trees lean along x, a little along z
	WIND_X = 1,
	WIND_Z = 0.35,
	-- seconds for one slow sway, and for the quicker flutter on top of it
	SLOW = 5.5,
	QUICK = 1.9,
	-- a light breeze for the whole world, in the same direction (studs per second): the grass
	-- grown on the lawns bends and ripples with it, and the clouds drift
	BREEZE = 3,
}

-- Butterflies over the park's flower beds: one or two at each bed, fluttering about over it and
-- sometimes settling on a flower for a moment. Only the ones near you move.
export type Bed = { x: number, y: number, z: number, count: number }
Scenery.Butterflies = {
	beds = {
		{ x = -133.4, y = 3.4, z = -91.3, count = 1 },
		{ x = -166.7, y = 3.4, z = -91.2, count = 1 },
		{ x = -133.2, y = 3.4, z = -124.8, count = 2 },
		{ x = -167.0, y = 3.3, z = -124.8, count = 1 },
		{ x = -165.0, y = 3.6, z = -37.2, count = 1 },
		{ x = -134.8, y = 3.4, z = -177.9, count = 1 },
	} :: { Bed },
	ROAM = 4, -- studs from the bed's centre
	HEIGHT = { 0.4, 2.2 }, -- flying height above the flowers
	SPEED = 1.8, -- studs per second
	REST = { 2, 5 }, -- seconds sitting on a flower
	REST_CHANCE = 0.45,
	FLAPS = 7, -- wing beats per second in flight
	SHOW_WITHIN = 80,
}

-- (12.3) Light effects in Westbridge that run only while you're near, like the fountain: any
-- particle emitter tagged TAG (Star Laundry's two steam plumes, 3 faint puffs a second each) is
-- switched on within SHOW_WITHIN studs of the camera and off beyond it.
Scenery.NearOnly = {
	TAG = "NearOnlyEffect",
	SHOW_WITHIN = 300,
	CHECK_EVERY = 0.5, -- seconds
}

return Scenery
