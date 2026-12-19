-- SUPERSEDED 2026-12-19 (evening, Julie's directive; docs/world/MASTER_DEVELOPMENT_ROADMAP.md
-- section 0): the travel allowance, the new-customer bonus, XP worked out from pay (0.4 a dollar,
-- below) and the single Level 11 job set this models are all gone. Jobs now pay a fixed amount and
-- the quality tip, XP is set on its own, and the commercial jobs are Level 12's. Kept as the
-- record of the 12.3 proposal: don't use its figures for current numbers.
--
-- (Milestone 12.3) Maplewood vs Westbridge earnings, per job, per minute and per hour, with the
-- time split into waiting, answering, travel, work and the reward card. Maplewood's jobs come from
-- the real configs (Config/Jobs, Config/Calls, Config/Quality); Westbridge's are the PROPOSED
-- Level 11 assignments in docs/world/MILESTONE_12_3_PLAN.md section 5. A model, not a measurement.
-- Run from the project root:  lune run tools/westbridge-plan/earnings

local Jobs = require("../../src/shared/Config/Jobs")
local Calls = require("../../src/shared/Config/Calls")
local Quality = require("../../src/shared/Config/Quality")

-- Time between jobs, from the real call settings and the playtest travel times (game seconds).
local WAIT = (Calls.AFTER_JOB_MIN_SECONDS + Calls.AFTER_JOB_MAX_SECONDS) / 2 -- next call after a job
local ANSWER = 4 -- reading the call card and tapping Accept
local CARD = 5 -- the reward card
-- Maplewood: an average trip of about 250 studs between properties (bike 25.7 st/s, walking 15.9).
local MW_TRAVEL = { bike = 250 / 25.7, walk = 250 / 15.9 }
-- Westbridge: Maplewood -> Commerce Park was 42.3 s by bike and 68.3 s walking (12.2 playtest);
-- between Commerce Park docks, about 150 studs.
local WB_FROM_MW = { bike = 42.3, walk = 68.3 }
local WB_LOCAL = { bike = 150 / 25.7, walk = 150 / 15.9 }

local function tip(pay: number, q: number): number
	return Quality.tip(pay, q)
end

-- Maplewood at Level 10: every job type open at 10, picked evenly (as the economy model does).
local mw = {}
for id, job in Jobs do
	if type(job) == "table" and type(job.unlockLevel) == "number" and job.unlockLevel <= 10 then
		table.insert(mw, { id = id, pay = job.pay, xp = job.xp, work = job.estimatedSeconds })
	end
end
table.sort(mw, function(a, b)
	return a.pay / a.work > b.pay / b.work
end)

-- Westbridge Level 11 (PROPOSED): work pay, allowance from Maplewood, minutes of work (incl. the
-- delivery leg), XP; `local` = starts in Maplewood (no getting-there trip).
local wb = {
	{ id = "Market restock", pay = 235, allow = 65, min = 2.5, xp = 120 },
	{ id = "Cold-room sort", pay = 280, allow = 65, min = 3, xp = 140 },
	{ id = "Dry goods run", pay = 235, allow = 65, min = 2.5, xp = 120 },
	{ id = "Kitchen supply", pay = 140, allow = 65, min = 1.5, xp = 80 },
	{ id = "Event catering drop", pay = 235, allow = 65, min = 2.5, xp = 120 },
	{ id = "Hartwell restock", pay = 235, allow = 65, min = 2.5, xp = 120 },
	{ id = "Yard tidy", pay = 280, allow = 65, min = 3, xp = 140 },
	{ id = "Garment collection", pay = 235, allow = 0, min = 2.5, xp = 95, startsInMaplewood = true },
	{ id = "Fold and sort", pay = 235, allow = 65, min = 2.5, xp = 120 },
	{ id = "Fresh linen delivery", pay = 235, allow = 65, min = 2.5, xp = 120 },
	{ id = "Event setup", pay = 375, allow = 65, min = 4, xp = 175 },
	{ id = "Parcel sort", pay = 280, allow = 65, min = 3, xp = 140 },
	{ id = "Shop parcels", pay = 235, allow = 65, min = 2.5, xp = 120 },
	{ id = "Commons lawn care", pay = 330, allow = 45, min = 3.5, xp = 150 },
	{ id = "Town Hall documents", pay = 190, allow = 0, min = 2, xp = 75, startsInMaplewood = true },
}

-- (2026-12-15) The provisionally approved rate: $125 per minute of work (was $94).
local RATE = 125
for _, j in wb do
	j.pay = math.floor(RATE * j.min / 5 + 0.5) * 5
	j.xp = math.floor(0.4 * (j.pay + j.allow) / 5 + 0.5) * 5
end

local out = {}
local function line(s: string)
	table.insert(out, s)
end
local function money(n: number): string
	return "$" .. string.format("%.0f", n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

-- One average job for a list: returns cash (base, tip at q), seconds split, xp.
local function average(list, q: number, mode: string, where: string)
	local n = #list
	local s = { wait = WAIT, answer = ANSWER, card = CARD, travel = 0, work = 0 }
	local pay, tips, allow, xp = 0, 0, 0, 0
	for _, j in list do
		local work = j.work or j.min * 60
		s.work += work / n
		pay += j.pay / n
		tips += tip(j.pay, q) / n
		xp += j.xp / n
		if where == "Maplewood" then
			s.travel += MW_TRAVEL[mode] / n
		elseif where == "fromMaplewood" then
			s.travel += (if j.startsInMaplewood then MW_TRAVEL[mode] else WB_FROM_MW[mode]) / n
			allow += j.allow / n
		else -- working in Westbridge, job to job: the allowance for getting there isn't paid
			s.travel += WB_LOCAL[mode] / n
		end
	end
	local total = s.wait + s.answer + s.card + s.travel + s.work
	local cash = pay + tips + allow
	return {
		pay = pay,
		tip = tips,
		allow = allow,
		cash = cash,
		xp = xp,
		s = s,
		total = total,
		perWorkMin = (pay + tips) / (s.work / 60),
		perMin = cash / (total / 60),
		perHour = cash / total * 3600,
		xpHour = xp / total * 3600,
		jobsHour = 3600 / total,
	}
end

line("### Per average job and per hour (model)")
line("")
line(
	"| Case | Wait | Answer | Travel | Work | Card | **Minutes per job** | Pay | Quality tip | Travel allowance | **Cash per job** | Per work minute | **Per minute, all in** | **Per hour** | XP per hour |"
)
line("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|")
local cases = {
	{ "Maplewood, Level 10, bike, 95%", mw, 0.95, "bike", "Maplewood" },
	{ "Maplewood, Level 10, bike, 100%", mw, 1, "bike", "Maplewood" },
	{ "Maplewood, Level 10, walking, 95%", mw, 0.95, "walk", "Maplewood" },
	{ "Westbridge L11, each job from Maplewood, bike, 95%", wb, 0.95, "bike", "fromMaplewood" },
	{ "Westbridge L11, job to job in Westbridge, bike, 95%", wb, 0.95, "bike", "Westbridge" },
	{ "Westbridge L11, job to job in Westbridge, bike, 100%", wb, 1, "bike", "Westbridge" },
	{ "Westbridge L11, each job from Maplewood, walking, 95%", wb, 0.95, "walk", "fromMaplewood" },
}
local results = {}
for _, c in cases do
	local r = average(c[2], c[3], c[4], c[5])
	results[c[1]] = r
	line(
		string.format(
			"| %s | %.0f s | %.0f s | %.0f s | %.0f s | %.0f s | **%.1f** | %s | %s | %s | **%s** | %s | **%s** | **%s** | %s |",
			c[1],
			r.s.wait,
			r.s.answer,
			r.s.travel,
			r.s.work,
			r.s.card,
			r.total / 60,
			money(r.pay),
			money(r.tip),
			money(r.allow),
			money(r.cash),
			money(r.perWorkMin),
			money(r.perMin),
			money(r.perHour),
			string.format("%.0f", r.xpHour)
		)
	)
end

line("")
line("### Maplewood's Level 10 jobs, best paid per minute of work first (real configs)")
line("")
line("| Job | Pay | Work time | Per work minute | With travel, wait, answer and card (bike, 95%) |")
line("|---|---|---|---|---|")
for _, j in mw do
	local r = average({ j }, 0.95, "bike", "Maplewood")
	line(
		string.format(
			"| %s | %s | %d s | %s | %s a minute · %s an hour |",
			j.id,
			money(j.pay),
			j.work,
			money(j.pay / (j.work / 60)),
			money(r.perMin),
			money(r.perHour)
		)
	)
end

line("")
line("### Westbridge's proposed Level 11 assignments (job to job in Westbridge, bike, 95%)")
line("")
line("| Assignment | Pay | Work time | Per work minute | All in, a minute · an hour | From Maplewood (with allowance), a minute · an hour |")
line("|---|---|---|---|---|---|")
for _, j in wb do
	local a = average({ j }, 0.95, "bike", "Westbridge")
	local b = average({ j }, 0.95, "bike", "fromMaplewood")
	line(
		string.format(
			"| %s | %s | %.0f s | %s | %s · %s | %s · %s |",
			j.id,
			money(j.pay),
			j.min * 60,
			money(j.pay / j.min),
			money(a.perMin),
			money(a.perHour),
			money(b.perMin),
			money(b.perHour)
		)
	)
end

print(table.concat(out, "\n"))
