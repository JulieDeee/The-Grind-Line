--!strict
-- The customers' bodies (Milestone 4A, docs/world/CHARACTER_STANDARD.md): which character model
-- each customer has, the places on their property they spend time, the walks between them and
-- what they do there. Keyed by the customer's id in Config/NPCs: a resident is never a new
-- customer record, only that customer's body (tested). Their name, portrait, jobs, relationship
-- and saved stats stay in Config/NPCs and the player's data, untouched.
--
-- ResidentService (server) picks what each resident does next and writes it as a plan
-- (Util/Routine); every player's screen draws them from it (ResidentController). Places are world
-- x and z; the screen finds the ground. Facing is a point to look toward.
--
-- Built so far: Mrs. Henderson (the prototype and the standard for the rest).

export type Activity = {
	id: string,
	at: string, -- a node in `nodes`
	pose: string, -- an animation in `animations`
	seconds: { number }, -- how long, at least and at most
	weight: number, -- how likely it's picked next (never the same one twice in a row)
	face: { number }?, -- a point to face while doing it (x, z)
}

export type Resident = {
	npcId: string, -- Config/NPCs id
	model: string, -- ReplicatedStorage.Residents.<model>
	property: string, -- the address their jobs reserve (Config/NPCs address)
	walkSpeed: number, -- studs a second
	animations: { [string]: string }, -- pose name -> animation asset id ("Walk", "Idle" required)
	-- How fast each animation plays (1 = as made). The walk is matched to the walk speed.
	animationSpeeds: { [string]: number }?,
	-- The walk animation's own pace: studs a second at which its feet don't slide.
	walkAnimationPace: number,
	-- Degrees to straighten their back while walking, if the walk leans more than suits them.
	walkUpright: number?,
	-- How much of the walk animation shows (0-1). Below 1 their standing pose stays mixed in
	-- underneath, for shorter, gentler steps and calmer arms. walkAnimationPace is measured with it.
	walkWeight: number?,
	nodes: { [string]: { number } }, -- named spots (x, z)
	links: { { string } }, -- which spots connect by a straight walk
	activities: { Activity },
	-- On longer walks, sometimes a short pause partway (looking about).
	pause: { chance: number, seconds: { number }, pose: string, minWalk: number },
	-- While a player has an accepted job at their property: where they go instead (by job id,
	-- or `default`), keeping out of the way. They walk there; they never vanish or jump.
	safe: { [string]: Activity },
}

-- Mrs. Henderson, 16 Oak Ln (a Cape Cod). Her lot runs x 22-86, z 22-108; the front walk is
-- x 42-47, the porch steps start at z 63, the beds lie either side of the porch at z 64.4-68.6.
local HENDERSON: Resident = {
	npcId = "Henderson",
	model = "Henderson",
	property = "16 Oak Ln",
	walkSpeed = 3.6, -- about 1 m/s, a relaxed pace for her age
	-- Walk: Roblox's default R15 walk (free for any game), softened for her age: shown at 60% over
	-- her standing pose, which shortens the steps and lowers the foot lift from 2 studs to 0.8.
	-- Measured on her body that way, its feet don't slide at 4.9 studs a second, so at her 3.6 it
	-- plays at 0.73 speed. It leans about 14 degrees more than she stands; 10 degrees (scaled by
	-- the 60%) straightens her, keeping a slight lean. The generated walks took steps too short
	-- for her pace (docs/world/characters/HENDERSON.md).
	walkAnimationPace = 4.9,
	walkWeight = 0.6,
	walkUpright = 10,
	animations = {
		Walk = "rbxassetid://507777826",
		-- The rest were made for her with Roblox's animation generator.
		Idle = "rbxassetid://75408011142073",
		Tend = "rbxassetid://119012900387769",
		Mail = "rbxassetid://131419049457166",
		Look = "rbxassetid://96723954034422",
	},
	nodes = {
		Porch = { 44.5, 65.6 }, -- on the porch by the front door
		Stoop = { 44.5, 61.4 }, -- the foot of the porch steps
		Watch = { 44.5, 56.5 }, -- on the walk, where she watches work on her beds
		WalkMid = { 44.5, 42 },
		WalkEnd = { 44.5, 25.5 },
		Sidewalk = { 44.5, 18.5 },
		SidewalkWest = { 26.5, 18.5 },
		Mailbox = { 26.3, 21.4 }, -- in front of her mailbox, on the sidewalk
		WestBed = { 35, 62 }, -- her roses
		EastBed = { 55.5, 62 },
		GardenView = { 37, 51 }, -- on the lawn, looking back at the house and beds
		SideFront = { 64.6, 62 }, -- by the driveway, at the corner of the house
		SideYard = { 64.6, 76 },
		BackCorner = { 64.6, 99 },
		BackYard = { 47, 102.5 },
	},
	links = {
		{ "Porch", "Stoop" },
		{ "Stoop", "Watch" },
		{ "Watch", "WalkMid" },
		{ "WalkMid", "WalkEnd" },
		{ "WalkEnd", "Sidewalk" },
		{ "Sidewalk", "SidewalkWest" },
		{ "SidewalkWest", "Mailbox" },
		{ "Stoop", "WestBed" },
		{ "Stoop", "EastBed" },
		{ "Watch", "GardenView" },
		{ "WalkMid", "GardenView" },
		{ "WestBed", "GardenView" },
		{ "EastBed", "SideFront" },
		{ "SideFront", "SideYard" },
		{ "SideYard", "BackCorner" },
		{ "BackCorner", "BackYard" },
	},
	activities = {
		{
			id = "Porch",
			at = "Porch",
			pose = "Idle",
			seconds = { 18, 40 },
			weight = 2.5,
			face = { 44.5, 20 },
		},
		{ id = "Roses", at = "WestBed", pose = "Tend", seconds = { 20, 40 }, weight = 3, face = { 35, 70 } },
		{
			id = "EastBed",
			at = "EastBed",
			pose = "Tend",
			seconds = { 15, 30 },
			weight = 2,
			face = { 55.5, 70 },
		},
		{
			id = "Mail",
			at = "Mailbox",
			pose = "Mail",
			seconds = { 7, 10 },
			weight = 1.5,
			face = { 26.3, 30 },
		},
		{
			id = "GardenView",
			at = "GardenView",
			pose = "Look",
			seconds = { 8, 16 },
			weight = 1.5,
			face = { 40, 70 },
		},
		{
			id = "BackYard",
			at = "BackYard",
			pose = "Look",
			seconds = { 15, 30 },
			weight = 1,
			face = { 55.6, 109 },
		},
		{ id = "Street", at = "WalkEnd", pose = "Idle", seconds = { 8, 15 }, weight = 1, face = { 44.5, 5 } },
	},
	pause = { chance = 0.35, seconds = { 2, 4 }, pose = "Look", minWalk = 14 },
	safe = {
		-- garden, window and grocery work: she watches from the lawn, off the front walk the
		-- player comes up and clear of the beds and door
		default = {
			id = "Safe",
			at = "GardenView",
			pose = "Idle",
			seconds = { 3600, 3600 },
			weight = 0,
			face = { 44.5, 64 },
		},
		-- leaf blowing covers the lawn and the walk: she waits by the driveway corner
		LeafBlowing = {
			id = "Safe",
			at = "SideFront",
			pose = "Idle",
			seconds = { 3600, 3600 },
			weight = 0,
			face = { 44.5, 40 },
		},
	},
}

local Residents = {
	-- Every resident, by customer id.
	list = {
		Henderson = HENDERSON,
	} :: { [string]: Resident },
	-- How far from a player a resident is drawn and animated (studs). Farther ones are hidden.
	DRAW_DISTANCE = 160,
	-- How often the server checks whether a job has started or ended at a resident's property.
	CHECK_SECONDS = 1,
}

return Residents
