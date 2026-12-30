--!strict
-- Detailing at Motor Row (Julie's Level 11 and 12 playtest, 2026-12-20): a call details several
-- cars, more as the player's level grows, instead of one car for a big pay.
--   * d291fdf: "they should really be cleaning about 3 to 4 cars so we can make this a level thing
--     2 cars lower pay lower xp level 11, 3 cars level 12, 4 cars level 13 and so on probably cap
--     at 5 cars". Levels 13 and 14 are written in now; they're offered once the game has them
--     (Config/Levels.MAX_LEVEL is still 12).
--   * 494d71c: more Automotive Care work from the other car companies: each Motor Row business's
--     manager has their own lot detailed (Jobs.LotDetail).
--   * 8d27bf1: "it could be the auto spas job they were hired by the companies": Mr. Delgado's
--     contract details take cars at the companies that hired Precision Auto Spa
--     (Jobs.ContractDetail).
--   * dd8e71b: "maplewood stays the same" (the Car Wash isn't touched) and "each place does not
--     have to have 5 cars in it. it could be 2 here and 3 there": a job's cars can be on more than
--     one of the business's spots, or on more than one company's lot.
-- The cars are the ones parked there (from the vehicle library, `Vehicle` attribute), taken in
-- turn (JobService), so the same car isn't the one detailed every time.

local Detailing = {}

-- How many cars a call details, from the player's level: the most their level has reached.
Detailing.CARS = {
	{ level = 11, cars = 2 },
	{ level = 12, cars = 3 },
	{ level = 13, cars = 4 },
	{ level = 14, cars = 5 },
}
Detailing.MAX_CARS = 5

function Detailing.carsFor(level: number): number?
	local best: number? = nil
	for _, size in Detailing.CARS do
		if level >= size.level then
			best = size.cars
		end
	end
	return best
end

-- Where each business's cars are parked: the folder of Workspace its builder puts them in
-- (tools/westbridge-build). A lot detail takes its cars from its own address's; a contract detail
-- (Mr. Delgado) from the companies that hired the Spa.
Detailing.LOTS = {
	["Precision Auto Spa"] = { "Westbridge", "MotorRow", "AutoSpa", "Vehicles" },
	["Economy Motors"] = { "Westbridge", "MotorRow", "EconomyMotors", "Vehicles" },
	["Premier Automotive"] = { "Westbridge", "MotorRow", "PremierAutomotive", "Vehicles" },
	["Westbridge Auto Service"] = { "Westbridge", "MotorRow", "AutoService", "Vehicles" },
	["Motor Row Collision & Recovery"] = { "Westbridge", "MotorRow", "CollisionRecovery", "Vehicles" },
	["Westbridge Commercial Motors"] = { "Westbridge", "MotorRow", "CommercialMotors", "Vehicles" },
}
Detailing.CONTRACT_LOTS = {
	"Economy Motors",
	"Premier Automotive",
	"Westbridge Auto Service",
	"Motor Row Collision & Recovery",
	"Westbridge Commercial Motors",
}

-- (Level 14: docs/gameplay/LEVEL_14_PLAN.md) Only two lots have five cars a player can walk round, and no
-- parked cars are added. The other details take what they have, then finish on the lot next door, by the
-- job's id. The call says so: {here} and {more} are how many ("three cars", "two more").
-- `walk`: the seconds from one lot to the other where a fence keeps them apart (measured in Studio,
-- 2026-12-27: Collision & Recovery's and Auto Service's back lots, 300 to 360 studs round by the road).
-- Those two finish their own cars, soap to polish, before going next door (Config/Jobs `lot`): a pass
-- over all five at a time would go round three times.
Detailing.NEXT_DOOR = {
	ShowroomDetail = {
		lot = "Economy Motors",
		line = "I have {here} on show to detail, if you please, and {more} next door at Economy Motors.",
	},
	CollectionDetail = {
		lot = "Westbridge Auto Service",
		line = "I've got {here} here to wash, rinse and polish, and {more} next door at Westbridge Auto Service.",
		walk = 22,
	},
	ServiceDetail = {
		lot = "Motor Row Collision & Recovery",
		line = "No rush. I've got {here} here to detail, and {more} next door at Collision & Recovery.",
		walk = 22,
	},
	FleetDetail = {
		lot = "Precision Auto Spa",
		line = "I've got {here} on the lot to detail, and {more} next door at the Auto Spa.",
	},
	ExteriorDetail = {
		lot = "Westbridge Commercial Motors",
		line = "There's a wash, rinse and polish for {here} here at the Spa, and {more} next door at Commercial Motors.",
	},
} :: { [string]: { lot: string, line: string, walk: number? } }

local COUNT = { "one", "two", "three", "four", "five" }

-- What the customer says when the cars are on two lots; nil when they're all on their own.
function Detailing.nextDoorLine(jobId: string, here: number, more: number): string?
	local next = Detailing.NEXT_DOOR[jobId]
	if not next or here < 1 or more < 1 or not COUNT[here] or not COUNT[more] then
		return nil
	end
	local cars = if here == 1 then "car" else "cars"
	return (next.line:gsub("{here}", `{COUNT[here]} {cars}`):gsub("{more}", `{COUNT[more]} more`))
end

-- Which parked vehicles can be detailed: cars, SUVs, pickups and vans, not the tow trucks or the
-- big trucks on show (longer or taller than these, in studs), and only with room to work all
-- round them on the floor beside them (JobService: not on a lift, a rack or in the wash tunnel).
Detailing.MAX_LENGTH = 24
Detailing.MAX_HEIGHT = 9.5
Detailing.NOT_KINDS = { "tow truck" } -- (a business's own working vehicles; matched in `Vehicle`)

-- The measured time (game time, 2026-12-20), a steady player's:
--   * one car's soap, rinse and polish: 29 s on the SUV in the Spa's bay 1 (20 spots a step, the
--     spot model of slot 12h), 21 s on a sedan (14 a step); 25 s across the lots' sedans and SUVs;
--   * the next car: three passes between neighbouring cars (soap all, rinse all, polish all) and
--     the bucket by the first, about 6 s a car more.
-- To the nearest 15 s, and never under the framework's 70 s. A new player (finding the cars among
-- the others on a lot, a second pass for missed spots) takes about 1.4 times as long, plus 15 s
-- the first time on a lot (NEW_PLAYER): shown in the report, not used for the pay.
Detailing.CAR_SECONDS = 25
Detailing.NEXT_CAR_SECONDS = 6
Detailing.NEW_PLAYER = { scale = 1.4, first = 15 }
Detailing.MIN_SECONDS_PER_CAR = 15 -- the server's minimum, half a car's work (so a steady player never waits)

-- (QA's pre-save Play, 2026-12-21) The same work on every vehicle: the measured car (CAR_SECONDS) is
-- a sedan's 14 spots a step or an SUV's 20, but the bigger fleet vehicles had 34 to 38, so a Fleet
-- Detail was twice the work for the same pay. A vehicle that would get more than an SUV's spots
-- has them laid out further apart (JobService), over all of it, so it takes about an SUV's work.
Detailing.MAX_SPOTS_PER_CAR = 20

-- (Level 14) The Fleet Wash Route's vans and trucks (Config/WorkSites `vehicles`) are washed for what they
-- are, bigger than a car: this many spots a pass on each, one parked against a wall too, on the sides a
-- player can walk round. With an SUV's 20, timed in Studio, the whole round was 85 s, less work than the
-- four cars it takes the place of.
Detailing.ROUND_SPOTS = 80
Detailing.ROUND_GAP = 1.1 -- and never closer together than this

-- How far apart a vehicle's spots go so it gets no more than MAX_SPOTS_PER_CAR a step: the spacing
-- for `cells` places found `gap` apart, of which `coverage` get a spot. Nil when they're few enough.
function Detailing.widerGap(gap: number, cells: number, coverage: number): number?
	local spots = if coverage >= 1 then cells else math.clamp(math.floor(cells * coverage + 0.5), 1, cells)
	if spots <= Detailing.MAX_SPOTS_PER_CAR then
		return nil
	end
	return gap * math.sqrt(spots / Detailing.MAX_SPOTS_PER_CAR)
end

-- (Level 14) The other way for a round's van or truck: how close together its spots go to make
-- ROUND_SPOTS of them ((Level 17) or `wanted`). Nil when there are enough, or they can't go closer.
function Detailing.closerGap(gap: number, cells: number, wanted: number?): number?
	local enough = wanted or Detailing.ROUND_SPOTS
	if cells == 0 or cells >= enough or gap <= Detailing.ROUND_GAP then
		return nil
	end
	return math.max(Detailing.ROUND_GAP, gap * math.sqrt(cells / enough) * 0.95)
end

-- The framework (docs/gameplay/PAY_XP_FRAMEWORK.md, tools/pay-xp/framework.luau): $125 a measured
-- minute; 70 XP a minute of the job and its 25 s call, +10% for its three steps. Skill XP keeps
-- the Exterior Detail's approved rate (125 Automotive Care and 10 Customer Service for its 150 s).
local PAY_RATE, XP_RATE, CALL_SECONDS, STEPS_FACTOR = 125, 70, 25, 1.1
local function r5(x: number): number
	return math.floor(x / 5 + 0.5) * 5
end
local function r15(x: number): number
	return math.floor(x / 15 + 0.5) * 15
end

export type CarSize = {
	cars: number,
	level: number,
	pay: number,
	xp: number,
	estimatedSeconds: number,
	minSeconds: number,
	skills: { [string]: number },
}

function Detailing.measured(cars: number, jobId: string?): number
	local seconds = Detailing.CAR_SECONDS * cars + Detailing.NEXT_CAR_SECONDS * (cars - 1)
	local beside = if jobId and cars >= Detailing.MAX_CARS then Detailing.NEXT_DOOR[jobId] else nil
	if beside and beside.walk then
		seconds += beside.walk - Detailing.NEXT_CAR_SECONDS -- (Level 14) one of the five is a walk away
	end
	return seconds
end

function Detailing.newPlayer(cars: number): number
	return math.floor(
		Detailing.measured(cars) * Detailing.NEW_PLAYER.scale + Detailing.NEW_PLAYER.first + 0.5
	)
end

-- Every size's pay, XP, time and skills, from the framework ((Level 14) by the job, for its walk).
function Detailing.sizes(jobId: string?): { CarSize }
	local out = {}
	for _, size in Detailing.CARS do
		local seconds = math.max(70, r15(Detailing.measured(size.cars, jobId)))
		table.insert(out, {
			cars = size.cars,
			level = size.level,
			pay = r5(PAY_RATE * seconds / 60),
			xp = r5(XP_RATE * (seconds + CALL_SECONDS) / 60 * STEPS_FACTOR),
			estimatedSeconds = seconds,
			minSeconds = Detailing.MIN_SECONDS_PER_CAR * size.cars,
			skills = {
				AutomotiveCare = r5(125 * seconds / 150),
				CustomerService = math.max(5, r5(10 * seconds / 150)),
			},
		})
	end
	return out
end

return Detailing
