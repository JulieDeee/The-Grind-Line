--!strict
-- (Level 14: docs/gameplay/LEVEL_14_PLAN.md, section 5; Julie, 2026-12-26) Courses that are taught at a
-- place, in stages, and end with a credential: the forklift course at the T&L Academy is the first, and the
-- truck courses can be added to the same list. (Maplewood's courses, which count finished jobs in a skill,
-- are Config/Qualifications.)
--
--   * Free, open any time, no timer, no score, and nobody fails. A stage that's passed stays passed.
--   * Passing gives `xp` the first time only, no money, and the credential for good. Taking it again gives
--     nothing.
--   * Each stage is a list of tasks (Util/ForkliftTasks), with the pallets it starts with. The names of the
--     pallets, places and marked boxes are the ones in T&L's Config/Forklifts for that building.
--
-- No Roblox APIs (Lune tests).

local Levels = if script then require(script.Parent.Levels) else (require :: any)("./Levels")

local Training = {}

-- Are the courses open? (Both of Level 14's switches: the course needs its forklifts.)
Training.OPEN = Levels.LEVEL_14 and Levels.FORKLIFTS

export type Task = { say: string, pallet: string?, to: string?, stop: string?, forks: string? }
export type Stage = {
	name: string,
	about: string, -- on the counter's card, one line there (60 letters at most)
	load: { { pallet: string, at: string } },
	tasks: { Task },
}
export type Course = {
	id: string, -- also the credential's, in the save
	name: string, -- also the counter's button, and "Calls paused while you're at the forklift course"
	credential: string, -- "Certified Forklift Operator"
	center: string, -- the place's name
	-- its ServicePoint on the map (PlaceId, Service), and where that stands on the ground
	counter: { place: string, service: string, x: number, z: number },
	level: number,
	xp: number,
	building: string, -- whose forklifts (Config/Forklifts)
	message: string, -- the one message that tells a player about it (MessageTexts.MILESTONES)
	-- The grounds, x and z: a player who goes this far away has left the course.
	grounds: { x0: number, x1: number, z0: number, z1: number },
	-- (Julie, 2026-12-28) The certificate for passing it: what's written on it beside the player's name, the
	-- credential and the day. `picture`: the paper with its border and seal, 3:2 and with no words on it, uploaded
	-- only on Julie's yes ("": none yet, so it's drawn plain). (docs/gameplay/CERTIFICATE_PROMPT.md: where the
	-- words fit)
	certificate: { school: string, signed: string, picture: string },
	stages: { Stage },
}

-- How long a player may be off the grounds before the course ends (their passed stages are kept).
Training.AWAY_SECONDS = 20

Training.COURSES = {
	{
		id = "ForkliftOperator",
		name = "Forklift course",
		credential = "Certified Forklift Operator",
		center = "T&L Academy",
		counter = { place = "TransportAcademy", service = "Enrollment", x = -658.25, z = -860.25 },
		level = 14,
		xp = 250,
		building = "Academy",
		message = "ForkliftCourse",
		grounds = { x0 = -740, x1 = -560, z0 = -920, z1 = -740 },
		certificate = {
			school = "Transportation & Logistics Academy",
			signed = "Mrs. Ingram, T&L Academy",
			picture = "rbxassetid://106610794590234", -- (Julie's yes, 2026-12-28)
		},
		stages = {
			{
				name = "The controls",
				about = "Drive to two marked boxes, then raise and lower the forks",
				load = {},
				tasks = {
					{ stop = "Box A", say = "Drive round the cones and stop in the first marked box" },
					{ stop = "Box B", say = "Back up into the second marked box and stop" },
					{ forks = "Shelf1", say = "Raise the forks to the first shelf" },
					{ forks = "Down", say = "Lower the forks to the floor" },
				},
			},
			{
				name = "Pallets",
				about = "Move a pallet, put one up on a shelf and bring one down",
				load = {
					{ pallet = "Boxes", at = "Dock 1 west" },
					{ pallet = "Drums", at = "Dock 1 east" },
					{ pallet = "Crates", at = "Rack A shelf 1" },
				},
				tasks = {
					{ pallet = "Boxes", to = "Dock 2 west", say = "Take the boxes across to dock 2" },
					{ pallet = "Drums", to = "Rack B shelf 1", say = "Put the drums up on the first shelf" },
					{ pallet = "Crates", to = "Dock 2 east", say = "Bring the crates down to dock 2" },
				},
			},
			{
				name = "Loading the trailer",
				about = "Load two pallets into the trailer, then park the forklift",
				load = {
					{ pallet = "Boxes", at = "Dock 2 west" },
					{ pallet = "Crates", at = "Dock 2 east" },
				},
				tasks = {
					{ pallet = "Boxes", to = "Trailer left", say = "Put the boxes into the trailer" },
					{ pallet = "Crates", to = "Trailer right", say = "Put the crates in beside them" },
					{ stop = "Bay", forks = "Down", say = "Park in the forklift bay with the forks down" },
				},
			},
		},
	},
} :: { Course }

Training.byId = {} :: { [string]: Course }
for _, course in Training.COURSES do
	Training.byId[course.id] = course
end

return Training
