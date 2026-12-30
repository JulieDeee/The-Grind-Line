--!strict
-- What the player's equipment does to a job (Milestone 5.3, docs/gameplay/MILESTONE_5_PLAN.md).
--
-- When a call is accepted the server works out, once, the tool values for each of the job's steps
-- from the items the player chose for it (InventoryService.equippedFor): a pro item replaces a
-- step's reach, ahead and pace (Config/Items `benefits.steps`, by the step's kind). The server's
-- own checks go up with them, so faster work is never refused:
--   * maxPerSecond (spots a second): times the pace gain for paced tools (they clear one spot at a
--     time), or the reach gain squared for the others (a wider tool takes in that much more at once).
--     The burst grace for quick turns (Grid.BURST) grows by the same amount.
--   * the job's minimum time: divided by the biggest gain in any step, so a pro finishing early is
--     never held back. A dog walk's is scaled by 8 / the leash's walking speed.
-- Standard items change nothing: every value stays the job's own. The result is per job, so one
-- player's tools never touch another player's work. Pay, tips, XP, skill XP and stars don't use it.
-- Pure Luau (no Roblox APIs, no requires), so the server, the clients and Lune all use the same.

local Gear = {}

-- A step's values with the player's tool.
export type StepTool = {
	reach: number,
	ahead: number,
	pace: number?,
	maxPerSecond: number,
	burstScale: number, -- the server's burst grace (Grid.BURST) is multiplied by this (1 = unchanged)
	itemId: string?, -- the pro item that changed it (nil: the job's own values)
}

export type Tuned = {
	steps: { StepTool },
	minScale: number, -- the job's minimum time is multiplied by this (1 = unchanged)
	walkSpeeds: { number }?, -- a dog walk with a pro leash: walking speed for 1, 2, 3, 4 dogs
	sniffScale: number?, -- a dog walk with a pro leash: dogs stop to sniff this often (0.5 = half)
	items: { string }, -- the pro items in use on this job (for the job card and the report)
}

type StepLike = {
	kind: string,
	tool: string?,
	reach: number,
	ahead: number,
	pace: number?,
	maxPerSecond: number,
}
type JobLike = { id: string, steps: { StepLike } }
type ItemLike = {
	id: string,
	tier: number,
	slot: string?,
	jobs: { string },
	benefits: {
		steps: { [string]: { reach: number?, ahead: number?, pace: number? } }?,
		walkSpeedByDogs: { number }?,
		sniffScale: number?,
	},
}

-- Walking speed on a dog walk without a pro leash (Config/DogWalks.WALK_SPEED).
Gear.BASE_WALK_SPEED = 8

local function helps(item: ItemLike, jobId: string): boolean
	return item.tier > 1 and table.find(item.jobs, jobId) ~= nil
end

-- A rinse is the hose's, or (a big rig's) the pressure washer's: only the one in hand makes it faster.
local function inHand(item: ItemLike, step: StepLike): boolean
	return (item.slot == "PressureWasher") == (step.tool == "PressureWasher")
end

-- The job's step values with these items (slot -> item; Standard ones change nothing).
function Gear.tune(def: JobLike, items: { [string]: ItemLike }): Tuned
	local result: Tuned = { steps = {}, minScale = 1, items = {} }
	local gain = 1
	for s, step in def.steps do
		local tool: StepTool = {
			reach = step.reach,
			ahead = step.ahead,
			pace = step.pace,
			maxPerSecond = step.maxPerSecond,
			burstScale = 1,
		}
		for _, item in items do
			local change = helps(item, def.id)
				and inHand(item, step)
				and item.benefits.steps
				and item.benefits.steps[step.kind]
			if change then
				tool.reach = math.max(step.reach, change.reach or step.reach)
				tool.ahead = change.ahead or step.ahead
				tool.pace = if step.pace then math.max(step.pace, change.pace or step.pace) else nil
				tool.itemId = item.id
				-- Paced tools clear one spot at a time; the others take in all they reach.
				local stepGain = if step.pace
					then (tool.pace :: number) / step.pace
					else tool.reach / step.reach
				local rate = if step.pace then stepGain else (tool.reach / step.reach) ^ 2
				tool.maxPerSecond = step.maxPerSecond * rate
				tool.burstScale = rate
				gain = math.max(gain, stepGain, tool.reach / step.reach)
			end
		end
		result.steps[s] = tool
	end
	for _, item in items do
		if helps(item, def.id) then
			table.insert(result.items, item.id)
			if item.benefits.walkSpeedByDogs then
				result.walkSpeeds = table.clone(item.benefits.walkSpeedByDogs)
				result.sniffScale = item.benefits.sniffScale
			end
		end
	end
	table.sort(result.items)
	result.minScale = 1 / gain
	return result
end

-- The least time the job's needed spots take with these tools without a moment's pause, when every
-- step's tool works at its own rate (`needed`: the spots each step has to have cleared). Nil if any
-- step's tool takes in all it reaches at once: that time depends on the walking.
function Gear.nonstop(tuned: Tuned, needed: { number }): number?
	local total = 0
	for s, tool in tuned.steps do
		if not tool.pace then
			return nil
		end
		total += (needed[s] or 0) / (tool.pace :: number)
	end
	return total
end

-- The soonest a job may finish (s): `base`, lowered as much as the tools speed the work. (Julie,
-- 2026-12-24, on the Produce Forecourt Wash: "i finish before the timer") And never more than the
-- same work done nonstop at this place, so a player who doesn't stop never waits.
Gear.NONSTOP = 0.95

function Gear.minimum(base: number, tuned: Tuned, needed: { number }): number
	local least = base * tuned.minScale
	local nonstop = Gear.nonstop(tuned, needed)
	return if nonstop then math.min(least, nonstop * Gear.NONSTOP) else least
end

-- Walking speed with this many dogs on the leash.
function Gear.walkSpeed(tuned: Tuned?, dogs: number): number
	local speeds = tuned and tuned.walkSpeeds
	if not speeds or dogs < 1 then
		return Gear.BASE_WALK_SPEED
	end
	return math.max(Gear.BASE_WALK_SPEED, speeds[math.min(dogs, #speeds)])
end

-- A dog walk's minimum time scale: the walk is only as much quicker as the leash's speed with the
-- pack this walk will have (1 dog for a single walk).
function Gear.walkMinScale(tuned: Tuned?, dogs: number): number
	return Gear.BASE_WALK_SPEED / Gear.walkSpeed(tuned, dogs)
end

-- What a screen needs to work a step the same way the server checks it: { reach, ahead, pace } by
-- step. Values that aren't sane numbers fall back to the job's own (a screen reading the server's).
function Gear.read(def: JobLike, sent: unknown): { StepTool }
	local list = {}
	local given = if type(sent) == "table" then sent :: { [number]: unknown } else {}
	for s, step in def.steps do
		local t = given[s]
		local function number(key: string, fallback: number?, least: number): number?
			local v = if type(t) == "table" then (t :: { [string]: unknown })[key] else nil
			if type(v) == "number" and v == v and v >= least and v < 50 then
				return v
			end
			return fallback
		end
		list[s] = {
			reach = number("reach", step.reach, 0.1) :: number,
			ahead = number("ahead", step.ahead, 0) :: number,
			pace = if step.pace then number("pace", step.pace, 0.1) else nil,
			maxPerSecond = step.maxPerSecond,
			burstScale = 1,
		}
	end
	return list
end

return Gear
