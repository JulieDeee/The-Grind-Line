--!strict
-- How the arms and tools move while working (code-driven, no animation assets).
-- The server puts IKControls on the character (EquipmentService):
--   * two-handed tools (mower, rake): each hand goes to a grip on the tool's handle.
--   * a tool in the right hand: the hand goes to a target point near the body, which every
--     player's screen moves along the tool's motion below (ToolMotionController).
-- `hand` is where the right hand works, from the character's root: x right, y up, z back
-- (so −z is in front). `wave` is the motion around it, `size` how far (studs), `rate` how fast
-- (times a second). `turn` tips the hand (degrees, fingers forward when positive) to suit how far
-- the arm reaches out, and `grip` turns the tool in the hand (degrees, tip down when negative):
-- tools are built for a hand hanging at the side. A new tool only needs an entry here.
-- Plain numbers (no Roblox types until handAt), so Lune can test it.

local ToolMotion = {}

export type Wave = "Stab" | "Circle" | "Wipe" | "Sweep" | "Bob" | "Push" | "Stroke"
export type Motion = {
	hand: { number }?, -- x, y, z; nil: two-handed, the hands hold the handle
	wave: Wave,
	size: number,
	rate: number,
	turn: number?,
	grip: number?,
	-- A tool that must not poke into a wall: points on it at rest, { height above the root, how far
	-- in front }. Each screen slides the tool (or the hand that holds it) back until those points stay
	-- clear of a wall.
	wall: { { number } }?,
}

-- The window pole (EquipmentService.windowPole): its foot, its middle and the front of its head.
local POLE = { { -1.0, 0.85 }, { 1.5, 1.21 }, { 4.5, 1.85 } }
-- (Level 15) and with a pole 3 longer, for Town Hall's tall windows
local LONG_POLE = { { -1.0, 0.85 }, { 1.5, 1.21 }, { 4.5, 1.65 }, { 7.47, 2.27 } }

local TOOLS: { [string]: Motion } = {
	-- Digging: down into the bed and back up.
	Trowel = {
		hand = { 0.7, -1.15, -1.35 },
		wave = "Stab",
		size = 0.35,
		rate = 1.6,
		turn = 25,
		grip = -80,
	},
	-- Held out over the bed, rocking gently as it pours.
	WateringCan = {
		hand = { 0.95, -0.35, -1.35 },
		wave = "Bob",
		size = 0.1,
		rate = 0.7,
		turn = 40,
		grip = -70,
	},
	-- Scrubbing in small circles.
	Sponge = { hand = { 0.55, 0.1, -1.75 }, wave = "Circle", size = 0.3, rate = 1.3, turn = 70 },
	-- (Level 12) The same, reaching down to a toilet's bowl or a sink.
	ScrubSponge = {
		hand = { 0.5, -0.95, -1.7 },
		wave = "Circle",
		size = 0.28,
		rate = 1.5,
		turn = 60,
	},
	-- Wiping side to side.
	Cloth = { hand = { 0.45, 0.2, -1.75 }, wave = "Wipe", size = 0.45, rate = 1, turn = 70 },
	-- Aiming the spray back and forth.
	Hose = {
		hand = { 0.6, 0.35, -1.75 },
		wave = "Sweep",
		size = 0.4,
		rate = 0.55,
		turn = 70,
		grip = -70,
	},
	-- Holding a dog's leash: the hand a little forward and low, bobbing as the dog tugs.
	Leash = { hand = { 0.75, -0.95, -0.9 }, wave = "Bob", size = 0.06, rate = 0.9, turn = 20 },
	-- Window tools on a pole, moved whole like the rake (EquipmentService): the strip washer wiped
	-- side to side, the squeegee pulled down the glass in strokes.
	-- Standing close to the house, the pole slides back so its head rests on the glass.
	Washer = { wave = "Wipe", size = 0.45, rate = 0.9, wall = POLE },
	Squeegee = { wave = "Stroke", size = 0.55, rate = 0.75, wall = POLE },
	LongWasher = { wave = "Wipe", size = 0.45, rate = 0.9, wall = LONG_POLE },
	LongSqueegee = { wave = "Stroke", size = 0.55, rate = 0.75, wall = LONG_POLE },
	-- The leaf blower, held at the hip: swept side to side across the ground in front.
	Blower = { wave = "Sweep", size = 0.35, rate = 0.6 },
	-- A grocery bag hugged in front, bobbing a little with each step.
	Bags = { wave = "Bob", size = 0.05, rate = 1.8 },
	Box = { wave = "Bob", size = 0.05, rate = 1.8 }, -- a Hartwell order
	ShoppingBag = { wave = "Bob", size = 0.05, rate = 1.8 }, -- a Threads order
	-- House cleaning: a trash bag hanging from the left hand, swinging a little; the dust cloth
	-- wiped side to side low over a tabletop; the vacuum brush pushed out and pulled back.
	TrashBag = { wave = "Bob", size = 0.06, rate = 1.6 },
	DustCloth = { hand = { 0.5, -1.25, -1.75 }, wave = "Wipe", size = 0.5, rate = 1.1, turn = 55 },
	Vacuum = { wave = "Push", size = 0.55, rate = 0.9 },
	-- Fence painting: the brush stroked up and down a picket, held out with the fingers forward so
	-- the bristles meet the wood.
	Brush = { hand = { 0.5, -1.15, -1.3 }, wave = "Stroke", size = 0.45, rate = 1.4, turn = 80 },
	-- (Level 13) A paint roller on a pole, rolled out along the ground and back: as far as both arms
	-- of a small body reach.
	Roller = { wave = "Push", size = 0.3, rate = 0.9 },
	WhiteRoller = { wave = "Push", size = 0.3, rate = 0.9 },
	GreenRoller = { wave = "Push", size = 0.3, rate = 0.9 },
	-- (Level 14) The Paint Sprayer: at a fence, held level near the body and swept side to side, drawn
	-- back when the player stands right up against the boards; over the ground, low and tipped down.
	Sprayer = {
		hand = { 0.75, -0.25, -1.15 },
		wave = "Sweep",
		size = 0.4,
		rate = 0.55,
		turn = 75,
		grip = -75,
		wall = { { 0, 1.95 } },
	},
	GroundSprayer = {
		hand = { 0.75, -0.75, -1.3 },
		wave = "Sweep",
		size = 0.35,
		rate = 0.55,
		turn = 45,
		grip = -90,
	},
	-- Pressure washing: the gun held low in both hands, the jet swept side to side.
	PressureWasher = { wave = "Sweep", size = 0.4, rate = 0.7 },
	-- The Commercial washer's round floor head, swung gently side to side (CleanerMotion moves it).
	SurfaceCleaner = { wave = "Sweep", size = 0.35, rate = 0.45 },
	-- Two-handed: the rake head is pulled in and pushed out. (The mower just rolls along with the
	-- player; its hands stay on the grip without an entry here.)
	Rake = { wave = "Push", size = 0.45, rate = 0.85 },
	-- Floor sweeping: the push broom pushed out along the floor and drawn back.
	Broom = { wave = "Push", size = 0.4, rate = 0.9, wall = { { -2.5, 3.6 } } }, -- head kept off the shelves
}

ToolMotion.TOOLS = TOOLS

-- Where the motion is at time t (seconds), as x, y, z away from its resting place.
function ToolMotion.offset(motion: Motion, t: number): (number, number, number)
	local a = t * motion.rate * 2 * math.pi
	local s = motion.size
	if motion.wave == "Stab" then
		-- Down into the soil and back up, the blade pushing forward a little as it goes in.
		local dip = math.abs(math.sin(a / 2))
		return 0, -s * dip ^ 0.6, -s * 0.3 * dip
	elseif motion.wave == "Circle" then
		return math.cos(a) * s, math.sin(a) * s, 0
	elseif motion.wave == "Wipe" then
		return math.sin(a) * s, math.abs(math.cos(a)) * s * 0.15, 0
	elseif motion.wave == "Sweep" then
		return math.sin(a) * s, math.sin(a * 2) * s * 0.1, 0
	elseif motion.wave == "Push" then
		return 0, 0, math.sin(a) * s
	elseif motion.wave == "Stroke" then
		-- Down the glass and back up, drifting a little sideways between strokes.
		return math.sin(a * 0.5) * s * 0.3, math.sin(a) * s, 0
	end
	return 0, math.sin(a) * s, 0
end

-- In the game: where the right hand goes (from the root), turned as the tool needs, at time t.
-- `strength` (0 to 1) scales the motion.
function ToolMotion.handAt(motion: Motion, t: number, strength: number): CFrame
	local hand = motion.hand or { 0, 0, 0 }
	local x, y, z = ToolMotion.offset(motion, t)
	local at = Vector3.new(hand[1] + x * strength, hand[2] + y * strength, hand[3] + z * strength)
	return CFrame.new(at) * CFrame.Angles(math.rad(motion.turn or 0), 0, 0)
end

-- In the game: the offset as a Vector3, scaled by `strength`.
function ToolMotion.offsetVector(motion: Motion, t: number, strength: number): Vector3
	local x, y, z = ToolMotion.offset(motion, t)
	return Vector3.new(x, y, z) * strength
end

return ToolMotion
