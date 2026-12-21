-- New-player times (Gameplay, 2026-12-21): an ESTIMATE of a player's first attempt at each job,
-- worked out from the measured steady times in real-times.luau, so it follows them when they're
-- measured again. Used by monitor.luau --new. The table it went into, and what's measured and what's
-- estimated: gameplay-new-player-times-2026-12-21.md (Executive Development's notes).
--
-- A first attempt doesn't know where the work is: it searches, misses spots and goes back (the work
-- x 1.4; x 1.1 on a delivery or a dog walk, which follow the trail), and it reads the phone's
-- instruction, picks up each tool for the first time and finds the work area or each door (the
-- allowances below, in seconds). The time is never under the job's minimum (monitor.luau applies it).
local Jobs = require("../../src/shared/Config/Jobs")
local REAL = require("./real-times")

local SEARCH = 1.4 -- 1.25 is the economy model's Beginner (MILESTONE_10_PLAN section 1)
local TRAIL = 1.1
local READ = 5 -- each step's instruction
local TOOL = 10 -- the first tool, from the hotbar
local BAND_TOOL = 20 -- the washer and squeegee: facing and height bands to learn
local NEXT_TOOL = 5 -- each later step's new tool
local FIND_OUT, FIND_IN = 5, 15 -- the work area: at the pin outdoors, through a door indoors
local STOP = 5 -- each counter or door on a delivery (the trail leads to it)

local INDOOR = {
	FloorSweeping = true,
	HouseCleaning = true,
	HomeCleaning = true,
	WarehouseSweep = true,
	HarvestAisleSweep = true,
	ProduceRackSweep = true,
	TownHallSweep = true,
}
local BAND = { Washer = true, Squeegee = true, PressureWasher = true }
-- a route's counter and doors (a single delivery: the counter, then the door)
local ROUTE_STOPS = { GroceryRoute = 4, ThreadsRoute = 4, HardwareRoute = 4, MixedRoute = 6 }

-- the first-time allowance and the factor on the work
local function firstTime(id: string, def: any): (number, number)
	local steps = def.steps or {}
	local first = steps[1]
	if first and first.inOrder and first.tool == "Leash" then
		return READ + TOOL, TRAIL
	elseif first and first.inOrder then
		return READ + STOP * (ROUTE_STOPS[id] or 2), TRAIL
	end
	local allow = READ * #steps + (if INDOOR[id] then FIND_IN else FIND_OUT)
	local seen = {}
	for i, step in steps do
		local tool = step.tool or "Hands"
		if tool ~= "Hands" and not seen[tool] then
			seen[tool] = true
			allow += if BAND[tool] then BAND_TOOL elseif i == 1 then TOOL else NEXT_TOOL
		end
	end
	return allow, SEARCH
end

local out = {}
for id, real in REAL do
	local def = Jobs[id]
	if def then
		local allow, factor = firstTime(id, def)
		out[id] = { work = real.work * factor + allow, min = real.min }
	end
end
return out
