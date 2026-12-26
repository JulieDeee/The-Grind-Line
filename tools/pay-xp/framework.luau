--!nocheck
-- The pay and XP framework (Gameplay, 2026-12-20; Julie's directive of that day, section 2, and
-- docs/gameplay/PAY_XP_FRAMEWORK.md): every Westbridge job's pay and XP from its measured time, and
-- the check that Westbridge earns more XP a minute than any Maplewood job a Level 11 player is
-- offered. It reads Config/Jobs; it changes nothing.
--
--   lune run tools/pay-xp/framework [-- --xp <XP a minute>]
local Jobs = require("../../src/shared/Config/Jobs")
local process = require("@lune/process")

local PAY_RATE = 125 -- $ a measured minute (approved 2026-12-15)
local XP_RATE = 70 -- XP a minute of the job, its call and handover counted
for i, a in process.args do
	if a == "--xp" then
		XP_RATE = tonumber(process.args[i + 1])
	end
end
local CALL_SECONDS = 25 -- each job's call and handover, counted in its XP (not its pay)
local FACTOR, FACTOR_CAP = 0.1, 0.3
-- the per-call time around a job (WESTBRIDGE_EARNINGS_COMPARISON.md: wait 8.5 s, answer 4 s, the
-- reward card 5 s, travel between properties by bike: Maplewood 10 s, Westbridge 6 s)
local AROUND = { Maplewood = 27.5, Westbridge = 23.5 }
local MARGIN = 0.10 -- Westbridge's lowest XP a minute beats Maplewood's best by at least this

-- Measured times (s, to the nearest 15), slot 12h (2026-12-20): targets as the server lays them out,
-- a steady player's route through them, calibrated on today's approved job of the same kind (whose
-- approved time is its measurement by construction). Jobs not here use their approved
-- `estimatedSeconds`.
local MEASURED = {
	ProduceRackSweep = 135,
	ProduceForecourtWash = 60, -- (2026-12-24, in Studio at 60 fps: the six Julie had cut)
	HarvestAisleSweep = 90,
	HarvestStripLeaves = 30, -- (2026-12-24)
	SawyerForecourtLeaves = 30, -- (2026-12-24)
	JunctionForecourtLeaves = 75,
	TownHallSweep = 75,
	TownHallForecourtLeaves = 15, -- (2026-12-24)
	WarehouseSweep = 120, -- reference (sweeps)
	FrontageLeaves = 30, -- (2026-12-24)
	ForecourtWash = 45, -- (2026-12-24)
}

local function r5(x)
	return math.floor(x / 5 + 0.5) * 5
end

-- The factors, from the job's own config: several steps or stops; gear beyond the free kit (a
-- delivery route's cargo, a required item); a qualification.
local function factors(j)
	local out = {}
	local stops = 0
	for _, s in j.steps do
		if s.kind == "Drop" or s.kind == "Stop" then
			stops += s.count or (if s.stops then #s.stops else 1)
		end
	end
	-- (Level 12) a delivery route: a stop for each package (its one step counts the first)
	local route = j.routeSizes and j.routeSizes[1]
	if j.cargoRoute and route then
		stops += route.packages - 1
	end
	if #j.steps >= 2 or stops >= 3 then
		table.insert(out, "steps")
	end
	if j.cargoRoute or j.requiredItem then
		table.insert(out, "gear")
	end
	if j.qualification or (j.requires and j.requires.qualification) then
		table.insert(out, "qualification")
	end
	return out
end

local function price(id, j)
	local seconds = MEASURED[id] or j.estimatedSeconds
	local f = factors(j)
	local m = 1 + math.min(FACTOR_CAP, FACTOR * #f)
	return {
		seconds = seconds,
		measured = MEASURED[id] ~= nil,
		factors = f,
		pay = r5(PAY_RATE * seconds / 60),
		xp = r5(XP_RATE * (seconds + CALL_SECONDS) / 60 * m),
	}
end

local function perMinute(xp, seconds, around)
	return xp * 60 / (seconds + around)
end

-- Maplewood: what a Level 11 player is offered (the six-level window, unlocked at 6 to 10)
local maple, best, bestId = {}, 0, nil
for id, j in Jobs do
	if type(j) == "table" and j.unlockLevel and j.unlockLevel >= 6 and j.unlockLevel <= 10 then
		local r = perMinute(j.xp, j.estimatedSeconds, AROUND.Maplewood)
		table.insert(maple, { id = id, j = j, r = r })
		if r > best then
			best, bestId = r, id
		end
	end
end
table.sort(maple, function(a, b)
	return a.r > b.r
end)

local west = {}
for id, j in Jobs do
	if type(j) == "table" and j.unlockLevel and j.unlockLevel >= 11 then
		table.insert(west, { id = id, j = j, p = price(id, j) })
	end
end
table.sort(west, function(a, b)
	if a.j.unlockLevel ~= b.j.unlockLevel then
		return a.j.unlockLevel < b.j.unlockLevel
	elseif (a.j.pending or false) ~= (b.j.pending or false) then
		return not a.j.pending
	end
	return a.id < b.id
end)

print(
	("Framework: $%d a measured minute; %d XP a minute of the job with %d s for its call and handover; +%d%% XP a factor (at most +%d%%).\n"):format(
		PAY_RATE,
		XP_RATE,
		CALL_SECONDS,
		FACTOR * 100,
		FACTOR_CAP * 100
	)
)
print(
	"| Job | Level | State | Time | Factors | Pay now → framework | XP now → framework | XP a minute, all in |"
)
print("|---|---|---|---|---|---|---|---|")
local lowest, lowestId = math.huge, nil
for _, w in west do
	local p = w.p
	local r = perMinute(p.xp, p.seconds, AROUND.Westbridge)
	if r < lowest then
		lowest, lowestId = r, w.id
	end
	print(
		("| `%s` | %d | %s | %d s%s | %s | $%d → $%d | %d → %d | %.1f |"):format(
			w.id,
			w.j.unlockLevel,
			if w.j.pending then "built, pending" else "playable",
			p.seconds,
			if p.measured then " (measured)" else "",
			if #p.factors > 0 then table.concat(p.factors, ", ") else "–",
			w.j.pay,
			p.pay,
			w.j.xp,
			p.xp,
			r
		)
	)
end
print("\n| Maplewood job (Level 11's window) | Level | Pay | XP | Time (config) | XP a minute, all in |")
print("|---|---|---|---|---|---|")
for _, m in maple do
	print(
		("| `%s` | %d | $%d | %d | %d s | %.1f |"):format(
			m.id,
			m.j.unlockLevel,
			m.j.pay,
			m.j.xp,
			m.j.estimatedSeconds,
			m.r
		)
	)
end
local ok = lowest >= best * (1 + MARGIN)
print(
	("\n**The Maplewood check:** Westbridge's lowest is %.1f XP a minute (`%s`); Maplewood's best is %.1f (`%s`): %+.0f%%, %s (at least +%d%%)."):format(
		lowest,
		lowestId,
		best,
		bestId,
		(lowest / best - 1) * 100,
		if ok then "passes" else "FAILS",
		MARGIN * 100
	)
)
if not ok then
	process.exit(1)
end
