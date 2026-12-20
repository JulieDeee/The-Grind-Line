--!nocheck
-- QA's check of a change to the level curve (Julie's directive, 2026-12-20, section 2: the XP
-- needed from 7 -> 8 on becomes 250, 500, 750, 1,500, 3,000). It runs the game's own Config/Levels,
-- Data/Migrations, Data/Template and Util/PlayerAttributes, read from git, against fixtures built
-- like real saves (Studio's API access stays off, so real saves can't be read): Julie's Level 11
-- shape, Maplewood saves at Levels 6 to 10, a Level 12 save, saves still at version 5 (never opened
-- since Westbridge), and a new player.
--
--   lune run tools/xp-check/run -- --rev <commit with the move> [--base <commit before>] [--out f]
--
-- --base defaults to origin/main: what players have now. If --rev's curve isn't Julie's yet, the run
-- puts Julie's curve into --rev's Levels with no new save step, to show what the curve alone would
-- do (the problem the move must solve).
--
-- Checks, per fixture:
--   C1 no demotion: the level after the move is at least the level before;
--   C2 nothing lost or duplicated: every save field is as it was (TotalXP, Cash, skills, stats,
--      contacts, items, purchases and the rest), except the fields the move is allowed to set
--      (DataVersion, and any field Template gains at --rev);
--   C3 progress: 0 <= XP into the level < the XP for the next (or the max level);
--   C4 the move runs once: running the save update again changes nothing;
--   C5 earning still levels up: adding exactly the XP for the next level gives the next level;
--   C6 banked XP: a version 5 save still gets the Westbridge step's set-aside first (UnleveledXP);
--   C7 the level attributes (Level, XPIntoLevel, XPForNext, TotalXP) fit Util/PlayerAttributes'
--      budget with the rest of a full Player's attributes (worst case under 1,024 bytes).

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")

local args = process.args
local function arg(name: string): string?
	for i, a in args do
		if a == name then
			return args[i + 1] or ""
		end
	end
	return nil
end
local REV = arg("--rev")
local BASE = arg("--base") or "origin/main"
local OUT = arg("--out")

local JULIE = { 25, 60, 90, 120, 150, 180, 250, 500, 750, 1500, 3000 }

local function read(rev: string?, path: string): string
	if rev == nil then
		return fs.readFile(path)
	end
	local r = process.exec("git", { "show", `{rev}:{path}` })
	if not r.ok then
		error(`git show {rev}:{path}: {r.stderr}`)
	end
	return r.stdout
end

-- A module with no requires (Levels, Migrations, PlayerAttributes), or Template with its one
-- require of Migrations.
local function load(rev: string?, path: string, migrations: any?): any
	local env = { script = { Parent = { Migrations = migrations } } }
	env.require = function(m)
		return m
	end
	return luau.load(read(rev, path), { debugName = `{rev or "tree"}:{path}`, environment = env })()
end

local function deepCopy(v: any): any
	if type(v) ~= "table" then
		return v
	end
	local o = {}
	for k, x in v do
		o[k] = deepCopy(x)
	end
	return o
end

local function same(a: any, b: any): boolean
	if type(a) ~= type(b) then
		return false
	end
	if type(a) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not same(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

local function modules(rev: string?)
	local M = {}
	M.Levels = load(rev, "src/shared/Config/Levels.luau")
	M.Migrations = load(rev, "src/server/Data/Migrations.luau")
	M.Template = load(rev, "src/server/Data/Template.luau", M.Migrations)
	M.Attrs = load(rev, "src/shared/Util/PlayerAttributes.luau")
	return M
end

local OLD = modules(BASE)
local NEW = modules(REV)
local curveIsJulie = true
for i, v in JULIE do
	if NEW.Levels.XP_TO_NEXT[i] ~= v then
		curveIsJulie = false
	end
end
local injected = false
if not curveIsJulie then
	-- the curve alone, no save step: what the move must prevent
	for i, v in JULIE do
		NEW.Levels.XP_TO_NEXT[i] = v
	end
	injected = true
end

-- Allowed to change: DataVersion, and fields Template gains at --rev (the move's own record).
local allowed = { DataVersion = true }
for k in NEW.Template do
	if OLD.Template[k] == nil then
		allowed[k] = true
	end
end

--------------------------------------------------------------------------------------------------
-- Fixtures, built like real saves at the version players have now (OLD's CURRENT_VERSION), or at
-- version 5 (a save never opened since Westbridge). Levels are the old curve's.

local now = 1_800_000_000
local function base(level: number, extra: number, opts: any?): any
	opts = opts or {}
	local d = deepCopy(OLD.Template)
	d.DataVersion = opts.version or OLD.Migrations.CURRENT_VERSION
	local start = OLD.Levels.xpToReach(level)
	d.UnleveledXP = opts.aside or 0
	d.TotalXP = start + extra + d.UnleveledXP
	if d.DataVersion < 6 then
		-- a version 5 save has no UnleveledXP yet: the Westbridge step sets it
		d.UnleveledXP = nil
		d.TotalXP = opts.total or d.TotalXP
	end
	local jobs = 6 * level + math.floor(extra / 40)
	d.Cash = 180 * level + 37 * jobs
	d.Stars = math.min(5, 1 + level // 3)
	d.SkillXP = { Cleaning = 40 * jobs, Landscaping = 35 * jobs, PropertyMaintenance = 20 * jobs, CustomerService = 10 * jobs }
	d.Stats.JobsCompleted = jobs
	d.Stats.LifetimeEarnings = 60 * jobs
	d.Stats.BaseEarnings = 52 * jobs
	d.Stats.TipsEarned = 8 * jobs
	d.Stats.ByJob = { LeafBlowing = jobs // 4, HouseCleaning = jobs // 4, LawnMowing = jobs // 5, PressureWashing = jobs // 6 }
	d.Contacts = {
		Alvarez = { unlocked = true, jobsDone = 4, byJob = { LeafBlowing = 4 }, metAt = now - 86400 * 5 },
		Collins = { unlocked = true, jobsDone = 3, byJob = { GroundsMowing = 3 }, metAt = now - 86400 * 5 },
	}
	d.Inventory.Items = { CruiserBicycle = { boughtAt = now - 86400 * 2, price = 450 } }
	if level >= 11 then
		d.Stats.ByJob.WarehouseSweep, d.Stats.ByJob.YardCleanup = 3, 3
		d.Stats.ByJob.StorefrontWindows, d.Stats.ByJob.FrontageLeaves, d.Stats.ByJob.ForecourtWash = 2, 2, 1
		d.Contacts.Hayes = { unlocked = true, jobsDone = 3, byJob = { WarehouseSweep = 3 }, metAt = now - 7200 }
		d.Contacts.Sawyer = { unlocked = true, jobsDone = 3, byJob = { YardCleanup = 3 }, metAt = now - 7200 }
		d.Inventory.Items.FrontCargoBasket = { boughtAt = now - 86400, price = 120 }
		d.Inventory.Items.RearRackPanniers = { boughtAt = now - 86400, price = 160 }
	end
	d.Wallpapers = { Current = "BlueHour", Owned = { BlueHour = { boughtAt = now - 3600, price = 25, currency = "Robux" } }, Receipts = { "R-test-1" } }
	d.FirstJoinTime, d.LastJoinTime, d.LastSeenTime = now - 86400 * 9, now - 3600, now - 60
	d.Fitness = { XP = 300 + 10 * level }
	return d
end

local FIXTURES = {
	{ key = "M6a", label = "Maplewood, Level 6 just reached", data = base(6, 0) },
	{ key = "M6b", label = "Maplewood, Level 6, 150 of 180", data = base(6, 150) },
	{ key = "M7", label = "Maplewood, Level 7, 100 of 210", data = base(7, 100) },
	{ key = "M8a", label = "Maplewood, Level 8 just reached", data = base(8, 0) },
	{ key = "M8b", label = "Maplewood, Level 8, 200 of 240", data = base(8, 200) },
	{ key = "M9", label = "Maplewood, Level 9, 150 of 270", data = base(9, 150) },
	{ key = "M10a", label = "Maplewood, Level 10 just reached", data = base(10, 0) },
	{ key = "M10b", label = "Level 10, 700 of the 1,400 to Westbridge", data = base(10, 700) },
	{ key = "M10c", label = "Level 10, 1 XP short of Level 11", data = base(10, 1399) },
	{ key = "J11a", label = "Like Julie's: Level 11 just reached, 600 XP banked aside by the Westbridge update", data = base(11, 0, { aside = 600 }) },
	{ key = "J11b", label = "Like Julie's: Level 11, 1,200 of 3,000, 300 banked aside, 9 Westbridge jobs done", data = base(11, 1200, { aside = 300 }) },
	{ key = "J11c", label = "Level 11, 1 XP short of Level 12", data = base(11, 2999) },
	{ key = "L12", label = "Level 12 (the top), 800 past its start", data = base(12, 800) },
	{ key = "V5a", label = "Version 5 save (never opened since Westbridge): 3,345 XP, Level 10 with 2,000 past its start", data = base(10, 0, { version = 5, total = 3345 }) },
	{ key = "V5b", label = "Version 5 save at Level 8 (900 XP)", data = base(8, 0, { version = 5, total = 900 }) },
}

-- The level a player sees today: the old update run first (a version 5 save is moved to 6 when it
-- opens), then the old curve.
local function levelToday(d: any): any
	local c = deepCopy(d)
	local ok, err = OLD.Migrations.run(c)
	assert(ok, err)
	return OLD.Levels.ofData(c), c
end

local lines = {}
local function out(s: string?)
	table.insert(lines, s or "")
end

local commit = process.exec("git", { "rev-parse", "--short", REV or "HEAD" })
out(`# The XP curve move, checked against save-shaped fixtures`)
out()
out(`Move: {REV or "working tree"} ({string.gsub(commit.stdout, "%s+$", "")}); before: {BASE}. Save version before {OLD.Migrations.CURRENT_VERSION}, after {NEW.Migrations.CURRENT_VERSION}.`)
out()
if injected then
	out(`**{REV or "This tree"} doesn't have Julie's curve yet,** so this run puts it into Config/Levels with no save step: it shows what the curve alone would do to today's saves.`)
	out()
end
local allowedList = {}
for k in allowed do
	table.insert(allowedList, k)
end
table.sort(allowedList)
out(`Fields the move may set: {table.concat(allowedList, ", ")}.`)
out()
out("| Fixture | Save | Level today (into / for next) | Level after (into / for next) | C1 no demotion | C2 nothing lost or added | C3 progress | C4 once | C5 levels up | C6 banked XP |")
out("|---|---|---|---|---|---|---|---|---|---|")

local fails, total = 0, 0
local function mark(ok: boolean): string
	total += 1
	if not ok then
		fails += 1
	end
	return if ok then "✅" else "❌"
end

for _, f in FIXTURES do
	local before = f.data
	local today, movedOld = levelToday(before)
	local after = deepCopy(before)
	local ok, err = NEW.Migrations.run(after)
	if not ok then
		out(`| {f.key} | {f.label} | {today.level} | update failed: {err} | ❌ | | | | | |`)
		fails += 1
		total += 1
		continue
	end
	local info = NEW.Levels.ofData(after)
	-- C2: compare with the save as the old update leaves it (a version 5 save gets UnleveledXP there)
	local changed = {}
	for k, v in movedOld do
		if not allowed[k] and not same(v, after[k]) then
			table.insert(changed, k)
		end
	end
	for k in after do
		if movedOld[k] == nil and not allowed[k] then
			table.insert(changed, `+{k}`)
		end
	end
	table.sort(changed)
	local c3 = info.xpIntoLevel >= 0 and (info.isMax or info.xpIntoLevel < info.xpForNext)
	local again = deepCopy(after)
	NEW.Migrations.run(again)
	local c4 = same(again, after)
	local c5 = true
	if not info.isMax then
		local up = deepCopy(after)
		up.TotalXP += info.xpForNext - info.xpIntoLevel
		c5 = NEW.Levels.ofData(up).level == info.level + 1
	end
	local c6 = "–"
	if before.DataVersion < 6 then
		c6 = mark(type(after.UnleveledXP) == "number" and after.UnleveledXP == movedOld.UnleveledXP)
	end
	out(`| {f.key} | {f.label} | {today.level} ({today.xpIntoLevel} / {today.xpForNext}) | {info.level} ({info.xpIntoLevel} / {info.xpForNext}) | {mark(info.level >= today.level)} | {mark(#changed == 0)}{if #changed > 0 then " " .. table.concat(changed, ", ") else ""} | {mark(c3)} | {mark(c4)} | {mark(c5)} | {c6} |`)
end
out()

-- A new player
do
	local d = deepCopy(NEW.Template)
	local ok = NEW.Migrations.run(d)
	local info = NEW.Levels.ofData(d)
	out(`**A new player** (Template at {NEW.Migrations.CURRENT_VERSION}): Level {info.level}, {info.xpIntoLevel} XP, {info.xpForNext} to the next: {mark(ok and info.level == 1 and info.xpIntoLevel == 0 and d.TotalXP == 0)}.`)
	out()
end

-- C7: the attributes
do
	local worst = NEW.Attrs.worstCase("server")
	local names = { "Level", "XPIntoLevel", "XPForNext", "TotalXP" }
	local missing = {}
	for _, n in names do
		if not NEW.Attrs.find(n) then
			table.insert(missing, n)
		end
	end
	out(`**C7, the attributes:** the server's worst case is {worst} bytes of {NEW.Attrs.LIMIT} (budget {NEW.Attrs.BUDGET}); the level attributes are {if #missing == 0 then "all in the budget list" else "missing from it: " .. table.concat(missing, ", ")}: {mark(worst <= NEW.Attrs.LIMIT and #missing == 0)}.`)
	out()
end

out(`**{total - fails} of {total} checks pass.**`)
local text = table.concat(lines, "\n")
print(text)
if OUT then
	fs.writeFile(OUT, text .. "\n")
end
