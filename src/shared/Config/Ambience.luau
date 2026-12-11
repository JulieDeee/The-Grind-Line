--!strict
-- Background sound for Maplewood (AmbienceController): a quiet outdoor bed of the small town,
-- leaves in the wind (more of it in the park), the park fountain you hear as you walk up to it,
-- now and then a few birds singing from a nearby tree, a quiet room sound inside each business
-- and home, and footsteps that change with the ground underfoot.
--
-- All recordings are free Creator Store sounds; most are from Pro Sound Effects (a verified
-- creator). Volumes were set from each recording's measured loudness, so the layers sit well
-- under the phone's ringtone, the cash sound and the work sounds. While one of those plays,
-- everything here dips (DUCK).

local Ambience = {}

-- A looping layer: `id` is the recording, `volume` its level at full strength.
export type Layer = { id: string, volume: number }

-- The town all around you, outdoors: birds, a dog far off, a car going by now and then, distant
-- yard work. Pro Sound Effects "Small Town Ambience 3" (62 s loop).
Ambience.Town = { id = "rbxassetid://9112874328", volume = 0.9 } :: Layer

-- Leaves rustling in the wind. Pro Sound Effects "Leaves Rustle Wind Blowing Through Trees 1"
-- (76 s). Quiet in the streets, a little more in the park (PARK_WIND).
Ambience.Wind = { id = "rbxassetid://9116258071", volume = 0.2 } :: Layer
Ambience.PARK_WIND = 0.42

-- The park, as a box on the ground: x and z of the centre, then width (x) and depth (z). It keeps
-- to the park's paths and lawns, clear of the apartment building to the east.
Ambience.PARK = { x = -142, z = -100, width = 88, depth = 164 }

-- The fountain: water falling from both bowls into the pool. Pro Sound Effects "Waterfall Steady
-- Stream 2" (38 s). Heard from where it stands, full within a few steps, gone by about 55 studs.
Ambience.Fountain = {
	id = "rbxassetid://9120552671",
	volume = 0.45,
	x = -150,
	y = 4,
	z = -108,
	-- distance (studs) -> share of the volume
	fade = { [0] = 1, [7] = 1, [18] = 0.45, [35] = 0.12, [55] = 0 } :: { [number]: number },
}

-- Birds: every so often (GAP seconds), a few seconds (LENGTH) of birdsong from a tree near you,
-- picked at random from one of two recordings, at a random point in it and a slightly different
-- speed each time, so it doesn't repeat. Only outdoors.
Ambience.Birds = {
	ids = {
		"rbxassetid://4915214793", -- birdsong that came with the Creator Store maple tree (51 s)
		"rbxassetid://9112831284", -- Pro Sound Effects "Morning Birds 1" (36 s)
	},
	volume = 0.6,
	FIRST_WAIT = { 12, 25 },
	GAP = { 22, 50 },
	LENGTH = { 3, 7 },
	SPEED = { 0.94, 1.06 },
	-- how far away the singing tree may be, and how high up in it
	NEAR = 12,
	FAR = 38,
	HEIGHT = 9,
	fade = { [0] = 1, [15] = 0.7, [40] = 0.25, [70] = 0 } :: { [number]: number },
}

-- Room sounds, one per kind of room. Every model named "Interior" in the world is a room, and so
-- are the player's apartment units (ROOM_MODELS); the building a room belongs to picks the kind
-- (ROOMS), and anything not listed is a home.
Ambience.RoomSounds = {
	-- Shoppers and trolleys, things set on shelves. Pro Sound Effects "Supermarket Activity
	-- Moving Items Along Cabinet" (37 s).
	Market = { id = "rbxassetid://9126010354", volume = 0.75 } :: Layer,
	-- A calm room with the air on. Pro Sound Effects office hallway room tone (36 s).
	Shop = { id = "rbxassetid://9112817848", volume = 0.7 } :: Layer,
	-- A big airy hall, a door now and then, voices far off. Pro Sound Effects "Hospital Hallway
	-- Outside Airy Tone 1" (88 s).
	Hall = { id = "rbxassetid://9114828616", volume = 0.4 } :: Layer,
	-- The same quiet room tone as the shops, softer.
	Home = { id = "rbxassetid://9112817848", volume = 0.35 } :: Layer,
}
Ambience.ROOMS = {
	Grocery = "Market",
	BikeShop = "Shop",
	Clothing = "Shop",
	Hardware = "Shop",
	CommunityCenter = "Hall",
} :: { [string]: string }
Ambience.ROOM_MODELS = { "Interior", "StudioUnit", "Unit2A" }
-- Rooms and trees under these are left out (the test lot far outside town).
Ambience.SKIP = { "EnvironmentTest" }

-- Indoors, the town and the wind carry on but quieter and muffled (as through walls).
Ambience.INDOOR_OUTSIDE = 0.35
Ambience.INDOOR_HIGH_GAIN = -22 -- dB, the top of the outdoor sound, indoors
Ambience.INDOOR_MID_GAIN = -6

-- While the ringtone or the cash sound plays, everything here drops to this share.
Ambience.DUCK = 0.35
-- Sounds tagged with this play over the ambience.
Ambience.KEEP_AUDIBLE_TAG = "KeepAudible"
-- How quickly levels move toward where they're going (per second; higher is faster).
Ambience.FADE_RATE = 2.2

-- Footsteps: the walking loop for each kind of ground. `speed` brings each recording's steps in
-- time with a walking character (16 studs/s, a step every 0.34 s); the pitch is put back with a
-- pitch shift (1/speed), so the steps don't sound squeaky. Volumes are matched to Roblox's own
-- footsteps.
export type Step = { id: string, speed: number, volume: number }
Ambience.Footsteps = {
	-- "Footsteps Grass Walking Loop" (3.8 s)
	Grass = { id = "rbxassetid://79517244477372", speed = 1.44, volume = 0.08 } :: Step,
	-- footsteps on brick (4 s)
	Pavement = { id = "rbxassetid://91557584218550", speed = 1.44, volume = 0.5 } :: Step,
	-- footsteps on wood (3.4 s)
	Wood = { id = "rbxassetid://71387640148003", speed = 1.32, volume = 0.4 } :: Step,
	-- footsteps on concrete (14 s), for the hard shop floors
	Hard = { id = "rbxassetid://6362185620", speed = 1.65, volume = 0.42 } :: Step,
}
-- The ground's material -> which footsteps. Anything else keeps Roblox's own footsteps.
Ambience.FLOORS = {
	Grass = "Grass",
	LeafyGrass = "Grass",
	Ground = "Grass",
	Mud = "Grass",
	Sand = "Grass",
	Concrete = "Pavement",
	Pavement = "Pavement",
	Asphalt = "Pavement",
	Brick = "Pavement",
	Cobblestone = "Pavement",
	Slate = "Pavement",
	Limestone = "Pavement",
	Granite = "Pavement",
	Rock = "Pavement",
	Sandstone = "Pavement",
	Basalt = "Pavement",
	WoodPlanks = "Wood",
	Wood = "Wood",
	Marble = "Hard",
	CeramicTiles = "Hard",
} :: { [string]: string }

return Ambience
