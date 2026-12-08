-- Unit tests for pure Luau modules (no Roblox APIs). Run from the project root:
--   lune run tests/run

local Levels = require("../src/shared/Config/Levels")
local Reputation = require("../src/shared/Config/Reputation")
local Apps = require("../src/shared/Config/Apps")
local Calls = require("../src/shared/Config/Calls")
local Jobs = require("../src/shared/Config/Jobs")
local NPCs = require("../src/shared/Config/NPCs")
local Format = require("../src/shared/Util/Format")
local Geometry = require("../src/shared/Util/Geometry")
local RateLimiter = require("../src/shared/Util/RateLimiter")
local Migrations = require("../src/server/Data/Migrations")

local passed, failed = 0, 0

local function test(name: string, fn: () -> ())
	local ok, err = pcall(fn)
	if ok then
		passed += 1
	else
		failed += 1
		print(`FAIL  {name}\n      {err}`)
	end
end

local function eq(actual: any, expected: any, what: string?)
	if actual ~= expected then
		error(`{what or "value"}: expected {tostring(expected)}, got {tostring(actual)}`, 2)
	end
end

-- Levels ---------------------------------------------------------------------
test("new player is level 1 with 0/25 XP", function()
	local info = Levels.fromTotalXp(0)
	eq(info.level, 1, "level")
	eq(info.xpIntoLevel, 0, "into")
	eq(info.xpForNext, 25, "forNext")
	eq(info.isMax, false, "isMax")
end)

test("first job (25 XP) levels up to 2", function()
	local info = Levels.fromTotalXp(25)
	eq(info.level, 2, "level")
	eq(info.xpIntoLevel, 0, "into")
	eq(info.xpForNext, 60, "forNext")
end)

test("level boundaries are exact", function()
	eq(Levels.fromTotalXp(24).level, 1)
	eq(Levels.fromTotalXp(84).level, 2)
	eq(Levels.fromTotalXp(85).level, 3)
end)

test("max level caps at 10 and keeps extra XP", function()
	local total = 0
	for _, n in Levels.XP_TO_NEXT do
		total += n
	end
	local info = Levels.fromTotalXp(total + 99)
	eq(info.level, 10, "level")
	eq(info.isMax, true, "isMax")
	eq(info.xpForNext, 0, "forNext")
	eq(info.xpIntoLevel, 99, "into")
end)

test("curve has an entry for every level below max", function()
	eq(#Levels.XP_TO_NEXT, Levels.MAX_LEVEL - 1)
end)

test("negative or fractional XP is handled", function()
	eq(Levels.fromTotalXp(-50).level, 1)
	eq(Levels.fromTotalXp(24.9).xpIntoLevel, 24)
end)

-- Reputation -----------------------------------------------------------------
test("finish +1, not finished -1, never below 0", function()
	eq(Reputation.apply(0, Reputation.FINISHED), 1)
	eq(Reputation.apply(5, Reputation.NOT_FINISHED), 4)
	eq(Reputation.apply(0, Reputation.NOT_FINISHED), 0)
end)

test("declines and disconnects are free", function()
	eq(Reputation.DECLINED, 0)
	eq(Reputation.DISCONNECTED, 0)
end)

-- Format ---------------------------------------------------------------------
test("cash formatting", function()
	eq(Format.cash(0), "$0")
	eq(Format.cash(50), "$50")
	eq(Format.cash(999), "$999")
	eq(Format.cash(1000), "$1,000")
	eq(Format.cash(1275), "$1,275")
	eq(Format.cash(1234567), "$1,234,567")
	eq(Format.cash(-300), "-$300")
	eq(Format.cash(49.6), "$50")
end)

-- RateLimiter ----------------------------------------------------------------
test("rate limiter allows a burst then blocks, then refills", function()
	local now = 0
	local limiter = RateLimiter.new(3, 1, function()
		return now
	end)
	eq(limiter:allow("p"), true)
	eq(limiter:allow("p"), true)
	eq(limiter:allow("p"), true)
	eq(limiter:allow("p"), false, "4th call")
	eq(limiter:allow("other"), true, "separate key")
	now = 1
	eq(limiter:allow("p"), true, "after 1s refill")
	eq(limiter:allow("p"), false)
end)

-- Migrations -----------------------------------------------------------------
test("current-version data passes unchanged", function()
	local data = { DataVersion = Migrations.CURRENT_VERSION, Cash = 10 }
	local ok = Migrations.run(data)
	eq(ok, true)
	eq(data.Cash, 10)
end)

test("missing DataVersion is treated as version 1", function()
	local data = { Cash = 10 }
	local ok = Migrations.run(data, {}, 1)
	eq(ok, true)
	eq(data.DataVersion, 1)
end)

test("steps run in order up to current", function()
	local steps = {
		[1] = function(d)
			d.Money = d.Cash
			d.Cash = nil
		end,
		[2] = function(d)
			d.Money *= 2
		end,
	}
	local data = { DataVersion = 1, Cash = 10 }
	local ok = Migrations.run(data, steps, 3)
	eq(ok, true)
	eq(data.DataVersion, 3)
	eq(data.Money, 20)
	eq(data.Cash, nil)
end)

test("newer data is refused and left untouched", function()
	local data = { DataVersion = 5, Cash = 10 }
	local ok, msg = Migrations.run(data, {}, 2)
	eq(ok, false)
	assert(msg and msg:find("newer"), "message mentions newer")
	eq(data.DataVersion, 5)
end)

test("missing step is refused", function()
	local ok = Migrations.run({ DataVersion = 1 }, {}, 2)
	eq(ok, false)
end)

test("non-table data is refused", function()
	eq((Migrations.run(nil)), false)
end)

-- Phone apps -----------------------------------------------------------------
test("phone app ids are unique and lookups work", function()
	local seen = {}
	for _, app in Apps.LIST do
		assert(not seen[app.id], `duplicate app id {app.id}`)
		seen[app.id] = true
		eq(Apps.get(app.id), app, app.id)
	end
	eq(Apps.get("Nope"), nil, "unknown id")
end)

test("phone apps unlock within the level range", function()
	for _, app in Apps.LIST do
		assert(
			app.unlockLevel >= 1 and app.unlockLevel <= Levels.MAX_LEVEL,
			`{app.id} unlockLevel out of range`
		)
	end
end)

test("dock apps are open from the start", function()
	local docked = 0
	for _, app in Apps.LIST do
		if app.dock then
			docked += 1
			eq(app.unlockLevel, 1, app.id)
		end
	end
	assert(docked >= 1 and docked <= 4, "dock holds 1 to 4 apps")
end)

test("locked apps show their unlock level", function()
	local messages = Apps.get("Messages") :: any
	eq(Apps.isUnlocked(messages, 4), false, "level 4")
	eq(Apps.isUnlocked(messages, 5), true, "level 5")
	eq(Apps.label(messages, 1), "Messages\nLv 5", "locked label")
	eq(Apps.label(messages, 5), "Messages", "unlocked label")
end)

-- Phone clock ----------------------------------------------------------------
test("phone clock is 12-hour", function()
	eq(Format.clock(0), "12:00", "midnight")
	eq(Format.clock(581), "9:41", "9:41")
	eq(Format.clock(12 * 60), "12:00", "noon")
	eq(Format.clock(14.5 * 60), "2:30", "2:30 pm")
	eq(Format.clock(23 * 60 + 59.9), "11:59", "rounds down")
	eq(Format.clock(24 * 60 + 5), "12:05", "wraps")
end)

test("how long ago", function()
	eq(Format.ago(0), "Just now", "now")
	eq(Format.ago(59), "Just now", "59 s")
	eq(Format.ago(-5), "Just now", "clock skew")
	eq(Format.ago(60), "1 min ago", "1 min")
	eq(Format.ago(3599), "59 min ago", "59 min")
	eq(Format.ago(3600), "1 hr ago", "1 hr")
	eq(Format.ago(86399), "23 hr ago", "23 hr")
	eq(Format.ago(86400), "Yesterday", "1 day")
	eq(Format.ago(2 * 86400), "2 days ago", "2 days")
end)

-- Calls ----------------------------------------------------------------------
test("every customer has a call line and real jobs", function()
	for id, npc in NPCs do
		eq(npc.id, id, `{id} id`)
		eq(type(npc.callLine) == "string" and #npc.callLine > 0, true, `{id} call line`)
		eq(#npc.jobs > 0, true, `{id} has jobs`)
		for _, jobId in npc.jobs do
			eq(Jobs[jobId] ~= nil, true, `{id} job {jobId} exists`)
		end
	end
	eq(NPCs[Calls.FIRST_CALLER] ~= nil, true, "first caller exists")
	eq(NPCs[Calls.FIRST_CALLER].starsRequired, 0, "first caller needs no stars")
end)

test("who calls next", function()
	local first = function(_n)
		return 1
	end
	local last = function(n)
		return n
	end
	-- Sorted by id: Alvarez (1 star), Henderson (0), Priya (3)
	eq(Calls.pickCaller(NPCs, 0, nil, first), "Henderson", "0 stars: only Henderson")
	eq(Calls.pickCaller(NPCs, 0, "Henderson", first), "Henderson", "only caller may repeat")
	eq(Calls.pickCaller(NPCs, 1, nil, first), "Alvarez", "1 star unlocks Alvarez")
	eq(Calls.pickCaller(NPCs, 1, "Alvarez", first), "Henderson", "avoid repeating the last caller")
	eq(Calls.pickCaller(NPCs, 2, nil, last), "Henderson", "Priya still locked at 2 stars")
	eq(Calls.pickCaller(NPCs, 3, nil, last), "Priya", "3 stars unlocks Priya")
	eq(Calls.pickCaller({}, 5, nil, first), nil, "nobody to call")
	eq(Calls.pickCaller({ A = { starsRequired = 4 } }, 1, nil, first), nil, "nobody eligible")
end)

test("call back and status labels", function()
	local call: Calls.CallInfo =
		{ id = "1", npcId = "Henderson", jobId = "Gardening", status = "Missed", time = 0 }
	eq(Calls.canCallBack(call), true, "missed")
	call.status = "Declined"
	eq(Calls.canCallBack(call), true, "declined")
	call.calledBack = true
	eq(Calls.canCallBack(call), false, "only once")
	call.calledBack = nil
	call.status = "Finished"
	eq(Calls.canCallBack(call), false, "finished")
	eq(Calls.statusLabel("Missed"), "Missed")
	eq(Calls.statusLabel("Accepted"), "In progress")
	eq(Calls.statusLabel("Finished"), "Done")
	eq(Calls.statusLabel("NotFinished"), "Not finished")
end)

-- Navigation -----------------------------------------------------------------
test("distance to a job area", function()
	-- Rectangle from (0, 0) to (10, 4)
	eq(Geometry.distanceToRect(5, 2, 0, 0, 10, 4), 0, "inside")
	eq(Geometry.distanceToRect(0, 0, 0, 0, 10, 4), 0, "on the corner")
	eq(Geometry.distanceToRect(13, 2, 0, 0, 10, 4), 3, "east of it")
	eq(Geometry.distanceToRect(5, -6, 0, 0, 10, 4), 6, "north of it")
	eq(Geometry.distanceToRect(13, 8, 0, 0, 10, 4), 5, "off a corner (3-4-5)")
end)

test("distance labels", function()
	eq(Format.distance(0), "Here", "zero")
	eq(Format.distance(1), "Here", "one stud")
	eq(Format.distance(150), "42 m", "150 studs")
	eq(Format.distance(-10), "Here", "negative")
end)

print(`\n{passed} passed, {failed} failed`)
if failed > 0 then
	error("tests failed")
end
