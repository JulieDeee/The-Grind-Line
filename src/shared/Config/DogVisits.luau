--!strict
-- (Level 16, off; docs/gameplay/LEVEL_16_PLAN.md section 3) Dog Visits: five dogs whose owners are at work, each at
-- home. At every one, in any order of homes: let the dog out onto the grass, fill its two bowls, and throw it the ball.
-- The dogs, the bowls and the ball are only on the player's own screen (DogVisitController). What may be done when is
-- in Util/DogVisitRules, the same for the server and the screen.
--
-- The places are from the homes' builders (tools/westbridge-build/Residential.luau; the porches as Config/Porches has
-- them), in studs; read from the map in Studio on 2026-12-31, clear of the trees, the lamp and the walls, and gone over
-- by Residential the same day (Duke's straight run, and Skip off the ramp's line). Pure data, no Roblox APIs.

local Porches = require("./Porches")

export type Home = {
	npcId: string, -- whose dog it is (Config/NPCs `dog`)
	at: string, -- the home
	dog: { number }, -- where it waits, and comes back to { x, y, z }
	faces: { number }, -- which way it looks there { x, z }
	food: { number }, -- its two bowls { x, y, z }
	water: { number },
	by: { number }?, -- the way out, off the porch or round what's in the way { x, z }
	grass: { number }, -- where it goes when it's let out { x, z }
	ball: { number }, -- where the ball lands { x, z }
	stand: { number }, -- where the guide leads, and the work begins { x, y, z }
}

local DogVisits = {}

DogVisits.THROWS = 2 -- of the ball, at each home
-- (seconds) From letting it out till it's back and wants to play, and from a throw till it has brought the ball back.
DogVisits.BACK = 7
DogVisits.FETCH = 5.5
-- How fast they go there and back (studs a second), and how long a dog sniffs about on the grass before it comes back.
DogVisits.TROT = 9
DogVisits.RUN = 11
DogVisits.SNIFF = 1.5
DogVisits.THROW = 0.9 -- the ball's flight; the dog sets off as it's thrown
DogVisits.PROMPT = 8 -- how near a button shows (studs); the server lets its job's `reach` and a little more
DogVisits.SLACK = 1 -- what the server lets a message be late or early by
-- The guide goes quiet this near the home that's being done, and leaves it for another one only when that's nearer by
-- the second number.
DogVisits.NEAR = 16
DogVisits.NEARER = 20

-- A home on Willow Crescent: the dog on the porch before the front door, the bowls against the wall to its right (to
-- the left of someone looking at the house, on the crescent's west side), and the lawn on the driveway's side, `side` 1
-- or -1 along the wall, which is clear of the lot's trees.
local function crescent(npcId: string, number: number, side: number): Home
	local porch = Porches.LIST[`WillowCrescent{number}`]
	local door = porch.steps -- (the front door is before the steps)
	local function at(along: number, out: number): (number, number)
		return Porches.place(porch, along, out)
	end
	local dx, dz = at(door, 2.2)
	local fx, fz = at(door + 3, 1.5) -- (clear of the door's and the window's trim)
	local wx, wz = at(door + 4.3, 1.5)
	local bx, bz = at(door, porch.shape.foot + 1)
	local gx, gz = at(7 * side, 15)
	local tx, tz = at(10 * side, 20)
	local sx, sz = at(door, 6.5) -- the top step: from the walk the dog is just out of its button's reach (QA, 2027-01-01)
	return {
		npcId = npcId,
		at = `{number} Willow Crescent`,
		dog = { dx, porch.y, dz },
		faces = { porch.ox, porch.oz },
		food = { fx, porch.y, fz },
		water = { wx, porch.y, wz },
		by = { bx, bz },
		grass = { gx, gz },
		ball = { tx, tz },
		stand = { sx, porch.y, sz },
	}
end

DogVisits.HOMES = {
	crescent("Chen", 1, -1),
	crescent("Vasquez", 2, -1),
	crescent("Bennett", 3, 1),
	-- The townhomes' front gardens are railed off: Duke waits on the walk outside his gate, and plays on the long lawn
	-- across it, between its birches.
	{
		npcId = "Ellis",
		at = "7 Linden Court",
		dog = { -431.2, 0.32, -975.9 },
		faces = { 0, 1 },
		food = { -427, 0.32, -976.4 },
		water = { -425.6, 0.32, -976.4 },
		by = { -433, -969.5 },
		grass = { -437, -969.5 },
		ball = { -447, -969.5 }, -- (straight along, between the street lamp and the bench)
		stand = { -431.4, 0.3, -973.6 },
	},
	-- Skip waits on the landing before block A's entrance, and plays on the courtyard's lawn.
	{
		npcId = "Young",
		at = "Linden Court Apartments",
		dog = { -337.6, 0.32, -965 },
		faces = { 1, 0 },
		food = { -337.2, 0.32, -966.4 },
		water = { -337.2, 0.32, -963.6 },
		grass = { -331, -955 },
		ball = { -323, -953 },
		stand = { -343, 0.32, -964.2 },
	},
} :: { Home }

-- Where the work begins, from any of them (Config/WorkSites `areas`): a small place before each home.
function DogVisits.areas(): { { x0: number, x1: number, z0: number, z1: number, y: number } }
	local out = {}
	for _, home in DogVisits.HOMES do
		local x, y, z = home.stand[1], home.stand[2], home.stand[3]
		table.insert(out, { x0 = x - 2, x1 = x + 2, z0 = z - 2, z1 = z + 2, y = y })
	end
	return out
end

return DogVisits
