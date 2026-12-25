-- Unit tests for pure Luau modules (no Roblox APIs). Run from the project root:
--   lune run tests/run

local Levels = require("../src/shared/Config/Levels")
local Reputation = require("../src/shared/Config/Reputation")
local Apps = require("../src/shared/Config/Apps")
local Calls = require("../src/shared/Config/Calls")
local Jobs = require("../src/shared/Config/Jobs")
local Quality = require("../src/shared/Config/Quality")
local ToolMotion = require("../src/shared/Config/ToolMotion")
local Windows = require("../src/shared/Config/Windows")
local Groceries = require("../src/shared/Config/Groceries")
local Leaves = require("../src/shared/Config/Leaves")
local Floors = require("../src/shared/Config/Floors")
local Grounds = require("../src/shared/Config/Grounds")
local NPCs = require("../src/shared/Config/NPCs")
local MaplewoodLots = require("../src/kit/MaplewoodLots")
local Format = require("../src/shared/Util/Format")
local Geometry = require("../src/shared/Util/Geometry")
local Grid = require("../src/shared/Util/Grid")
local Steps = require("../src/shared/Util/Steps")
local Dialogue = require("../src/shared/Util/Dialogue")
local DogWalks = require("../src/shared/Config/DogWalks")
local RateLimiter = require("../src/shared/Util/RateLimiter")
local Migrations = require("../src/server/Data/Migrations")
local Skills = require("../src/shared/Config/Skills")
local Residents = require("../src/shared/Config/Residents")
local Pedestrians = require("../src/shared/Config/Pedestrians")
local Routine = require("../src/shared/Util/Routine")
local Traffic = require("../src/shared/Config/Traffic")
local Drive = require("../src/shared/Util/Drive")
local Ambience = require("../src/shared/Config/Ambience")
local Districts = require("../src/shared/Config/Districts")
local Scenery = require("../src/shared/Config/Scenery")
local Items = require("../src/shared/Config/Items")
local Garage = require("../src/shared/Util/Garage")
local Inventory = require("../src/server/Data/Inventory")
local Wallpapers = require("../src/shared/Config/Wallpapers")
local WallpaperSave = require("../src/server/Data/WallpaperSave")
local Gear = require("../src/shared/Util/Gear")
local Events = require("../src/shared/Config/Events")
local EventClock = require("../src/shared/Util/EventClock")
local EventRoute = require("../src/shared/Util/EventRoute")
local Fitness = require("../src/shared/Config/Fitness")
local Movement = require("../src/shared/Util/Movement")
local Community = require("../src/shared/Util/Community")
local Achievements = require("../src/shared/Config/Achievements")
local AchievementLogic = require("../src/shared/Util/AchievementLogic")
local Vehicles = require("../src/shared/Config/Vehicles")
local Chassis = require("../src/shared/Util/Chassis")
local VehicleRules = require("../src/shared/Util/VehicleRules")
local WorkArea = require("../src/shared/Util/WorkArea")
local WorkZone = require("../src/shared/Util/WorkZone")
local WorkBarriers = require("../src/shared/Config/WorkBarriers")
local Unlocks = require("../src/shared/Util/Unlocks")
local Lifestyle = require("../src/shared/Config/Lifestyle")
local MessagesConfig = require("../src/shared/Config/Messages")
local Inbox = require("../src/shared/Util/Inbox")
local MessageTexts = require("../src/shared/Config/MessageTexts")
local MessageRules = require("../src/shared/Util/MessageRules")
local HomeLayout = require("../src/shared/Util/HomeLayout")
local Outfit = require("../src/shared/Util/Outfit")
local Milestones = require("../src/shared/Config/Milestones")
local WorkHistory = require("../src/shared/Util/WorkHistory")
local Pacing = require("../src/shared/Util/Pacing")
local CargoConfig = require("../src/shared/Config/Cargo")
local Cargo = require("../src/shared/Util/Cargo")
local Deliveries = require("../src/shared/Config/Deliveries")
local DeliveryRoute = require("../src/shared/Util/DeliveryRoute")
local PhoneLayout = require("../src/shared/Util/PhoneLayout")
local Invites = require("../src/shared/Util/Invites")
local Leaderboards = require("../src/shared/Util/Leaderboards")
local SkillLevels = require("../src/shared/Util/SkillLevels")
local QualConfig = require("../src/shared/Config/Qualifications")
local QualRules = require("../src/shared/Util/Qualifications")
local CareerCenters = require("../src/shared/Config/CareerCenters")
local PublicProfile = require("../src/shared/Util/PublicProfile")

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

test("max level caps at MAX_LEVEL (12 since Level 11) and keeps extra XP", function()
	local total = 0
	for _, n in Levels.XP_TO_NEXT do
		total += n
	end
	local info = Levels.fromTotalXp(total + 99)
	eq(Levels.MAX_LEVEL, 12, "Westbridge's first two levels")
	eq(info.level, Levels.MAX_LEVEL, "level")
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

-- Level 11: Westbridge's steps and the banked-XP rule (MILESTONE_12_3_PLAN.md section 5) ---------
test("Julie's curve (2026-12-20): 250, 500, 750, 1,500 and 3,000 from Level 7; 1 to 7 unchanged", function()
	-- docs/world/DIRECTIVE_2026-12-20_LEVEL_11_12_EXPANSION.md section 2, exactly
	local julie = { 25, 60, 90, 120, 150, 180, 250, 500, 750, 1500, 3000 }
	eq(#Levels.XP_TO_NEXT, #julie, "eleven steps, to Level 12")
	for n, xp in julie do
		eq(Levels.XP_TO_NEXT[n], xp, `{n} -> {n + 1}`)
		eq(Migrations.CURVE_AFTER[n], xp, `the curve move's copy, {n} -> {n + 1}`)
	end
	for n = 1, 6 do
		eq(Migrations.CURVE_BEFORE[n], julie[n], `{n} -> {n + 1} as it was`)
	end
	eq(Levels.xpToReach(1), 0, "level 1 starts at 0")
	eq(Levels.xpToReach(2), 25, "level 2")
	eq(Levels.xpToReach(7), 625, "Level 7 at 625, as before")
	eq(Levels.xpToReach(8), 875, "Level 8 at 875")
	eq(Levels.xpToReach(9), 1375, "Level 9 at 1,375")
	eq(Levels.xpToReach(10), 2125, "Maplewood's 2,125")
	eq(Levels.xpToReach(11), 3625, "Level 11 at 3,625")
	eq(Levels.xpToReach(12), 6625, "Level 12 at 6,625")
	local ten = Levels.fromTotalXp(2125)
	eq(ten.level, 10, "Level 10")
	eq(ten.xpForNext, 1500, "Level 10's bar is out of 1,500")
	eq(ten.isMax, false, "Level 10 is not the cap")
	eq(Levels.fromTotalXp(3624).level, 10, "one short of Level 11")
	eq(Levels.fromTotalXp(3625).level, 11, "Level 11")
	eq(Levels.fromTotalXp(3625).xpForNext, 3000, "out of 3,000")
	eq(Levels.fromTotalXp(6624).level, 11, "one short of Level 12")
	eq(Levels.fromTotalXp(6625).level, 12, "Level 12")
	-- Maplewood's pacing models stop at 10
	local maplewood = Levels.curveTo(Levels.MAPLEWOOD_MAX_LEVEL)
	eq(#maplewood, 9, "nine Maplewood steps")
	local sum = 0
	for _, n in maplewood do
		sum += n
	end
	eq(sum, 2125, "Maplewood's curve: Julie's")
end)

test("Level 11: leveling XP is the lifetime total less what was set aside", function()
	eq(Levels.levelXp({ TotalXP = 3000, UnleveledXP = 255 }), 2745, "less what was set aside")
	eq(Levels.levelXp({ TotalXP = 500 }), 500, "nothing set aside (a save from before the update)")
	eq(Levels.levelXp({ TotalXP = 100, UnleveledXP = 400 }), 0, "never below 0")
	eq(Levels.levelXp({ TotalXP = 100, UnleveledXP = -50 }), 100, "a negative amount is ignored")
	eq(Levels.levelXp({}), 0, "no XP")
	eq(Levels.levelXp(nil), 0, "no save")
	eq(Levels.levelXp({ TotalXP = "x", UnleveledXP = "y" } :: any), 0, "bad values")
	eq(Levels.ofData({ TotalXP = 3880, UnleveledXP = 255 }).level, 11, "the level comes from it")
	-- (2026-12-20) plus what the curve move credited
	eq(Levels.levelXp({ TotalXP = 1000, UnleveledXP = 0, CurveCreditXP = 300 }), 1300, "plus the credit")
	eq(Levels.levelXp({ TotalXP = 3000, UnleveledXP = 255, CurveCreditXP = 880 }), 3625, "both")
	eq(Levels.levelXp({ TotalXP = 100, UnleveledXP = 400, CurveCreditXP = 40 }), 40, "the credit on its own")
	eq(Levels.levelXp({ TotalXP = 500, CurveCreditXP = -40 }), 500, "a negative credit is ignored")
	eq(Levels.levelXp({ TotalXP = 500, CurveCreditXP = "x" } :: any), 500, "a bad credit is ignored")
	eq(Levels.levelXp({ TotalXP = 500, CurveCreditXP = 40.9 }), 540, "fractions rounded down")
	eq(Levels.ofData({ TotalXP = 3000, UnleveledXP = 255, CurveCreditXP = 880 }).level, 11, "Level 11 kept")
end)

test("Level 11: banked XP, the one-time save update (5 -> 6)", function()
	-- (2026-12-20) the step keeps the curve it shipped with; the curve move then puts the level on Julie's
	eq(Migrations.LEVEL_11_STARTS_AT, 2745, "the step's copy is unchanged")
	eq(Migrations.startOn(Migrations.CURVE_BEFORE, 11), 2745, "Level 11's start on the curve it shipped with")
	local function migrated(totalXp: any): any
		local data = { DataVersion = 5, TotalXP = totalXp, Cash = 77, SkillXP = { Cleaning = 40 } }
		local ok, msg = Migrations.run(data)
		eq(ok, true, msg)
		eq(data.DataVersion, 6, "version 6")
		eq(data.Cash, 77, "cash untouched")
		eq(data.SkillXP.Cleaning, 40, "skill XP untouched")
		return data
	end
	-- below Level 10: nothing changes
	local low = migrated(400)
	eq(low.UnleveledXP, 0, "nothing set aside")
	eq(Levels.ofData(low).level, Levels.fromTotalXp(400).level, "same level as before")
	-- 600 past Level 10: starts Level 11's 1,400 with 600 done
	local some = migrated(1345 + 600)
	eq(some.UnleveledXP, 0, "all of it counts")
	eq(Levels.ofData(some).level, 10, "still Level 10")
	eq(Levels.ofData(some).xpIntoLevel, 600, "600 done (of Julie's 1,500 since 2026-12-20)")
	-- exactly 1,400 past Level 10: Level 11 at once, nothing set aside
	local exact = migrated(2745)
	eq(exact.UnleveledXP, 0, "nothing set aside")
	eq(Levels.ofData(exact).level, 11, "Level 11 the moment Westbridge opens")
	eq(Levels.ofData(exact).xpIntoLevel, 0, "0 of 3,000")
	-- far past it: Level 11 with 0 of 3,000; the rest is set aside, never lost
	local lots = migrated(10000)
	eq(lots.UnleveledXP, 10000 - 2745, "the rest set aside")
	eq(lots.TotalXP, 10000, "the lifetime total keeps all of it")
	eq(Levels.ofData(lots).level, 11, "never carries past Level 11")
	eq(Levels.ofData(lots).xpIntoLevel, 0, "Level 12 needs XP earned at Level 11")
	-- then XP earned at Level 11 counts in full
	lots.TotalXP += 1500
	eq(Levels.ofData(lots).level, 11, "still Level 11")
	eq(Levels.ofData(lots).xpIntoLevel, 1500, "1,500 of 3,000")
	lots.TotalXP += 1500
	eq(Levels.ofData(lots).level, 12, "Level 12 after 3,000 more")
	-- runs once: loading again changes nothing
	local before, credit = lots.UnleveledXP, lots.CurveCreditXP
	eq((Migrations.run(lots)), true, "loads again")
	eq(lots.UnleveledXP, before, "not set aside twice")
	eq(lots.CurveCreditXP, credit, "not credited twice")
	-- odd saves
	eq(migrated(nil).UnleveledXP, 0, "no TotalXP")
	eq(migrated("abc").UnleveledXP, 0, "a bad TotalXP")
	eq(migrated(2800.7).UnleveledXP, 55, "fractions rounded down")
	eq(migrated(-20).UnleveledXP, 0, "negative")
end)

-- (2026-12-20) Julie: "Preserve existing player levels and earned progression when implementing these
-- changes." The curve move: every save made on the curve before keeps its level and the XP into it.
test("Julie's curve: the curve move keeps every level and the XP into it, once, and nothing else", function()
	local BEFORE = Migrations.CURVE_BEFORE
	local function oldLevel(xp: number): (number, number)
		local level = Migrations.levelOn(BEFORE, xp)
		return level, xp - Migrations.startOn(BEFORE, level)
	end
	local CREDIT = { 0, 0, 0, 0, 0, 0, 0, 40, 300, 780, 880, 880 }
	local count = 0
	for level = 1, 12 do
		local start = Migrations.startOn(BEFORE, level)
		local width = BEFORE[level] or 5000
		for _, into in { 0, 1, width // 2, width - 1, 2999 } do
			if into < width then
				for _, aside in { 0, 600 } do
					local data = {
						DataVersion = 6,
						TotalXP = start + into + aside,
						UnleveledXP = aside,
						Cash = 77,
						SkillXP = { Cleaning = 40 },
					}
					local wasLevel, wasInto = oldLevel(Levels.levelXp(data))
					eq(wasLevel == level and wasInto == into, true, `L{level} {into}: the save before`)
					eq((Migrations.run(data)), true, `L{level} {into}: updated`)
					local info = Levels.ofData(data)
					eq(info.level, level, `L{level} {into}: the same level`)
					eq(info.xpIntoLevel, into, `L{level} {into}: the same XP into it`)
					eq(data.CurveCreditXP, CREDIT[level], `L{level}: the credit`)
					eq(data.TotalXP, start + into + aside, "the lifetime total untouched")
					eq(data.UnleveledXP, aside, "the set-aside untouched")
					eq(
						data.Cash == 77 and data.SkillXP.Cleaning == 40 and data.DataVersion == 6,
						true,
						"the rest"
					)
					-- XP earned from now counts in full on Julie's curve
					if not info.isMax then
						data.TotalXP += info.xpForNext - info.xpIntoLevel
						eq(
							Levels.ofData(data).level,
							level + 1,
							`L{level} {into}: levels up on Julie's curve`
						)
						eq(Levels.ofData(data).xpForNext, Levels.XP_TO_NEXT[level + 1] or 0, "the next step")
					end
					-- once: loading again changes nothing
					local credit = data.CurveCreditXP
					data.TotalXP += 123
					eq((Migrations.run(data)), true, "loads again")
					eq(data.CurveCreditXP, credit, "never credited again")
					count += 1
				end
			end
		end
	end
	eq(count, 100, "every level, 4 or 5 points in each, with and without XP set aside")
	-- a version 5 save: the Westbridge step first (its set-aside as shipped), then the move
	local v5 = { DataVersion = 5, TotalXP = 3345 }
	eq((Migrations.run(v5)), true, "a version 5 save")
	eq(
		v5.DataVersion == 6 and v5.UnleveledXP == 600 and v5.CurveCreditXP == 880,
		true,
		"set aside, then credited"
	)
	eq(Levels.ofData(v5).level == 11 and Levels.ofData(v5).xpIntoLevel == 0, true, "Level 11, 0 of 3,000")
	local v5b = { DataVersion = 5, TotalXP = 900 }
	eq((Migrations.run(v5b)), true, "a version 5 save at Level 8")
	eq(Levels.ofData(v5b).level == 8 and Levels.ofData(v5b).xpIntoLevel == 65, true, "Level 8, 65 of 500")
	-- new players start on Julie's curve, with nothing credited (the template: the next test)
	local new = { DataVersion = Migrations.CURRENT_VERSION, TotalXP = 1200, CurveCreditXP = 0 }
	eq((Migrations.run(new)), true, "a new player's save")
	eq(new.CurveCreditXP, 0, "nothing credited")
	eq(
		Levels.ofData(new).level == 8 and Levels.ofData(new).xpIntoLevel == 325,
		true,
		"1,200 XP: Level 8, 325 of 500"
	)
	eq(Migrations.levelOn(BEFORE, 1200), 9, "(Level 9 on the curve before)")
	-- a save without a TotalXP, or with a bad one
	local bare = { DataVersion = 6 }
	eq((Migrations.run(bare)), true, "no XP")
	eq(bare.CurveCreditXP, 0, "nothing to credit")
	local odd: any = { DataVersion = 6, TotalXP = "x", CurveCreditXP = "y" }
	eq((Migrations.run(odd)), true, "bad values")
	eq(odd.CurveCreditXP, 0, "a bad credit is set once, from the XP")
	-- all or nothing: a failing step leaves no credit either
	local failing = { DataVersion = 5, TotalXP = 3345 }
	local steps = table.clone(Migrations.STEPS)
	steps[5] = function()
		error("stop")
	end
	eq((Migrations.run(failing, steps)), false, "refused")
	eq(
		failing.CurveCreditXP == nil and failing.UnleveledXP == nil and failing.DataVersion == 5,
		true,
		"as it was"
	)
	-- only on version 6 saves: an update that stops at an earlier version doesn't run it
	local early = { DataVersion = 1, TotalXP = 3345 }
	eq((Migrations.run(early, Migrations.STEPS, 3)), true, "to version 3")
	eq(early.CurveCreditXP, nil, "not before the Westbridge step")
end)

test("Level 11: every level read uses leveling XP, and new saves start with nothing set aside", function()
	local fs = require("@lune/fs")
	for _, dir in { "src/server/Services", "src/server", "src/client/Controllers", "src/shared/Util" } do
		for _, name in fs.readDir(dir) do
			if name:match("%.luau$") then
				local text = fs.readFile(`{dir}/{name}`)
				eq(text:find("fromTotalXp(data.TotalXP", 1, true), nil, `{name}: Levels.ofData, not TotalXP`)
				eq(text:find("fromTotalXp(d.TotalXP", 1, true), nil, `{name}: Levels.ofData, not TotalXP`)
			end
		end
	end
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find("UnleveledXP = 0,", 1, true) ~= nil, true, "new players: nothing set aside")
	eq(
		template:find("CurveCreditXP = 0,", 1, true) ~= nil,
		true,
		"new players: nothing credited (2026-12-20)"
	)
	local dev = fs.readFile("src/server/Services/DevService.luau")
	local _, resets = dev:gsub("data%.UnleveledXP = 0", "")
	eq(resets, 2, "DevService's SetLevel and Reset clear it")
	local _, credits = dev:gsub("data%.CurveCreditXP = 0", "")
	eq(credits, 2, "and the curve credit")
	local tester = fs.readFile("src/server/Data/TesterStart.luau")
	eq(tester:find("data.CurveCreditXP = 0", 1, true) ~= nil, true, "a tester start: nothing credited")
	local Metrics = require("../src/shared/Util/Metrics")
	eq(Metrics.MAX_FUNNEL_LEVEL, Levels.MAX_LEVEL, "the Levels funnel reaches the top level")
end)

test("Level 11: Westbridge's district calls from Level 11; Districts.at says where a spot is", function()
	local w = Districts.Westbridge
	eq(w ~= nil and w.unlockLevel, 11, "Westbridge from Level 11")
	eq(select(1, Districts.calls("Westbridge", 10)), false, "not at Level 10")
	local open, starter = Districts.calls("Westbridge", 11)
	eq(open and not starter, true, "at 11, and no starter shortcut across town")
	eq(Districts.at(0, 0), "Maplewood", "Maplewood's middle")
	eq(Districts.at(0, -600), "Westbridge", "over the creek")
	eq(Districts.at(0, -342), "Maplewood", "on the creek line: the first by name")
	eq(Districts.at(5000, 0), nil, "off the map: no district")
	local src = require("@lune/fs").readFile("src/server/Services/PedestrianService.luau")
		.. require("@lune/fs").readFile("src/server/Services/TrafficService.luau")
	eq(select(2, src:gsub("Districts%.Maplewood", "")) >= 2, true, "walkers and traffic still run Maplewood's entry by name")
end)

test("Levels 11–12: no travel allowance and no new-customer bonus (Julie, 2026-12-19 evening)", function()
	local fs = require("@lune/fs")
	for _, name in { "TRAVEL", "TRAVEL_XP_PER_DOLLAR", "NEW_CUSTOMER_BONUS", "travelFor", "travelXp", "newCustomerFor" } do
		eq((Calls :: any)[name], nil, `Config/Calls has no {name}`)
	end
	local js = fs.readFile("src/server/Services/JobService.luau")
	local cs = fs.readFile("src/server/Services/CallService.luau")
	local hud = fs.readFile("src/client/Controllers/HudController.luau")
	for _, src in { js, cs, hud } do
		eq(src:find("Travel allowance", 1, true), nil, "no allowance anywhere")
		eq(src:find("newCustomer", 1, true), nil, "no bonus field anywhere")
		eq(src:find("New customer", 1, true), nil, "no bonus line anywhere")
	end
	eq(cs:find("travel =", 1, true), nil, "a call carries no allowance")
	-- a finished job pays its pay and the quality tip, and its own XP: nothing else
	local complete = js:match("function JobService%.complete(.-)\nend\n")
	eq(complete ~= nil, true, "JobService.complete found")
	eq(complete:find("total = pay + tip,", 1, true) ~= nil, true, "the reward card's total")
	eq(complete:find("ProgressionService.addXp(player, xp)", 1, true) ~= nil, true, "the job's XP only")
	local _, payments = complete:gsub("EconomyService%.addCash%(", "")
	eq(payments, 2, "two payments: the pay and the tip")
	local quit = js:match("function JobService%.abandon(.-)\nend\n") or ""
	eq(quit:find("addCash", 1, true), nil, "abandoning pays nothing")
	-- and the texts players see say nothing about either
	local texts = fs.readFile("src/shared/Config/MessageTexts.luau") .. fs.readFile("src/shared/Config/NPCs.luau")
	for _, word in { "allowance", "bonus" } do
		eq(texts:lower():find(word, 1, true), nil, `no "{word}" in the messages or customers' lines`)
	end
end)

-- (Julie, 2026-12-19 evening, permanent) Calls come for work from the player's level and the five
-- below it, and the rule follows the level on its own.
test("the six-level window: calls only for work from the player's level and the five below", function()
	eq(Calls.LEVELS_BELOW, 5, "the player's level and the five below")
	eq(Calls.WINDOW, Levels.V6, "it comes with version 6 (Studio only until Julie approves)")
	eq(Calls.WINDOW, true, "Lune runs as version 6")
	eq(Calls.inWindow(6, 11) and Calls.inWindow(11, 11), true, "Level 11: 6 to 11")
	eq(Calls.inWindow(5, 11) or Calls.inWindow(12, 11), false, "not 5, not 12")
	eq(Calls.inWindow(15, 20) and not Calls.inWindow(14, 20), true, "Level 20: 15 to 20")
	eq(Calls.inWindow(55, 60) and not Calls.inWindow(54, 60), true, "Level 60: 55 to 60")
	eq(Calls.inWindow(1, 1) and Calls.inWindow(1, 6) and not Calls.inWindow(1, 7), true, "Level 1's work until Level 6")
	-- an offer's level: the higher of its job's and its customer's, or the job's for starter work
	eq(Calls.offerLevel(1, 6), 6, "a Level 6 customer's Level 1 job is Level 6 work")
	eq(Calls.offerLevel(8, 1), 8, "a Level 8 job for a Level 1 customer is Level 8 work")
	eq(Calls.offerLevel(1, 6, true), 1, "starter work rings before its customer is due")
	eq(Calls.offerLevel(4, nil), 4, "no customer level")
	-- CallService chooses what rings with it, and nothing else
	local cs = require("@lune/fs").readFile("src/server/Services/CallService.luau")
	local offers = cs:match("function CallService%.offersFor(.-)\nend\n") or ""
	eq(offers:find("if Calls.inWindow(offerLevel, level) then", 1, true) ~= nil, true, "offersFor keeps to the window")
	eq(select(2, cs:gsub("Calls%.inWindow%(", "")), 1, "and only there")
	-- every level to the top has work in several kinds, from several customers, and room for
	-- players at once (one job per customer's property at a time): measured from the roster, with
	-- every Westbridge customer met
	for level = 1, Levels.MAX_LEVEL do
		local jobs, kinds, customers = {}, {}, {}
		local nJobs, nKinds, nCustomers, deliveries, all = 0, 0, 0, 0, 0
		for npcId, npc in NPCs do
			if type(npc) ~= "table" or npc.id ~= npcId then
				continue
			end
			local open, starterOk = Districts.calls(npc.district, level)
			for _, jobId in npc.jobs do
				local job = Jobs[jobId]
				local starter = starterOk and job.starter == true
				local ready = level >= npc.levelRequired or starter
				local offerLevel = Calls.offerLevel(job.unlockLevel, npc.levelRequired, starter)
				if
					open
					and ready
					and level >= job.unlockLevel
					and Calls.inWindow(offerLevel, level)
					and not Calls.retired(jobId, level)
				then
					all += 1
					if Calls.isDelivery(job) then
						deliveries += 1
					end
					if not jobs[jobId] then
						jobs[jobId], nJobs = true, nJobs + 1
					end
					for skill in job.skills or {} do
						if skill ~= "CustomerService" and not kinds[skill] then
							kinds[skill], nKinds = true, nKinds + 1
						end
					end
					if not customers[npcId] then
						customers[npcId], nCustomers = true, nCustomers + 1
					end
				end
			end
		end
		local least = if level == 1 then 1 else 3
		eq(nJobs >= least, true, `Level {level}: {nJobs} kinds of job`)
		eq(nKinds >= (if level <= 2 then 1 else 3), true, `Level {level}: {nKinds} skills`)
		eq(nCustomers >= (if level == 1 then 3 else 8), true, `Level {level}: {nCustomers} customers can call`)
		if level >= 11 then
			eq(deliveries / all <= 0.5, true, `Level {level}: deliveries are {deliveries} of {all} offers`)
		end
	end
end)

-- (Julie, 2026-12-24: "Yes, use the plan") The Level 12 ladder and the dealer details' weight.
local function mainSkillOf(job: any): string?
	local main, best = nil, 0
	for skill, amount in job.skills or {} do
		if skill ~= "CustomerService" and amount > best then
			main, best = skill, amount
		end
	end
	return main
end
local function ownersOf(jobId: string): { string }
	local ids = {}
	for npcId, npc in NPCs do
		if type(npc) == "table" and npc.id == npcId and table.find(npc.jobs, jobId) then
			table.insert(ids, npcId)
		end
	end
	table.sort(ids)
	return ids
end
-- What can ring at a level by the roster (every customer met, every property free), with the
-- ladder or without it: job id -> true, and customer -> how many of their jobs.
local function ringable(level: number, ladder: boolean): ({ [string]: boolean }, { [string]: number })
	local jobs, customers = {}, {}
	for npcId, npc in NPCs do
		if type(npc) ~= "table" or npc.id ~= npcId then
			continue
		end
		local open, starterOk = Districts.calls(npc.district, level)
		for _, jobId in npc.jobs do
			local job = Jobs[jobId]
			local starter = starterOk and job.starter == true
			local ready = level >= npc.levelRequired or starter
			local offerLevel = Calls.offerLevel(job.unlockLevel, npc.levelRequired, starter)
			if
				open
				and ready
				and not job.pending
				and level >= job.unlockLevel
				and Calls.inWindow(offerLevel, level)
				and not (ladder and Calls.retired(jobId, level))
			then
				jobs[jobId] = true
				customers[npcId] = (customers[npcId] or 0) + 1
			end
		end
	end
	return jobs, customers
end

test(
	"the Level 12 ladder (Julie, 2026-12-24): twelve shorter jobs stop ringing, each customer's longer one stays",
	function()
		local n = 0
		for jobId, from in Calls.RETIRED_FROM do
			n += 1
			local job = Jobs[jobId]
			eq(
				job ~= nil and not job.pending and job.unlockLevel == 11,
				true,
				`{jobId}: an approved Level 11 job`
			)
			eq(from, 12, `{jobId}: from Level 12`)
			eq(Calls.retired(jobId, 11), false, `{jobId}: rings at Level 11 as before`)
			eq(Calls.retired(jobId, 12) and Calls.retired(jobId, 13), true, `{jobId}: not from Level 12`)
			eq(Calls.isDelivery(job), false, `{jobId}: not a delivery`)
			local owners = ownersOf(jobId)
			eq(#owners, 1, `{jobId}: one customer`)
			-- the same customer keeps a longer job of the same kind (its main skill), still ringing.
			-- (2026-12-24) Four are apart: since Julie's pay cut, at the measured times, the forecourt
			-- wash each of their customers keeps is the shorter one. It's still the same kind of work.
			local kept = ({
				ProduceApronWashNorth = "ProduceForecourtWash",
				ProduceApronWashSouth = "ProduceForecourtWash",
				DieselLaneWashD1 = "ForecourtWash",
				DieselLaneWashD2 = "ForecourtWash",
			} :: { [string]: string })[jobId]
			local longer = nil
			for _, other in NPCs[owners[1]].jobs do
				local o = Jobs[other]
				if
					o
					and not o.pending
					and not Calls.RETIRED_FROM[other]
					and o.unlockLevel <= from
					and mainSkillOf(o) == mainSkillOf(job)
					and (o.estimatedSeconds > job.estimatedSeconds or other == kept)
				then
					longer = other
				end
			end
			eq(longer ~= nil, true, `{jobId}: {owners[1]} keeps other work of the same kind`)
		end
		eq(n, 12, "twelve jobs")
		eq(Calls.retired("YardCleanup", 12) or Calls.retired("HarvestAisleSweep", 1), false, "nothing else")
		-- the rules at every level: no customer, pro tool or skill loses its last job there; Event
		-- Serving and every delivery stay; Level 11 as it is, and Level 12 twelve fewer
		for level = 1, Levels.MAX_LEVEL do
			local before, hadCustomers = ringable(level, false)
			local after, hasCustomers = ringable(level, true)
			for npcId in hadCustomers do
				eq(hasCustomers[npcId] ~= nil, true, `Level {level}: {npcId} keeps a job`)
			end
			for _, item in Items.LIST do
				if item.tier == 2 and item.category == "Equipment" then
					local had, has = false, false
					for _, j in item.jobs or {} do
						had = had or before[j] == true
						has = has or after[j] == true
					end
					eq(has or not had, true, `Level {level}: the {item.id} keeps a job`)
				end
			end
			local skillsAfter = {}
			for j in after do
				skillsAfter[mainSkillOf(Jobs[j]) or ""] = true
			end
			for j in before do
				local skill = mainSkillOf(Jobs[j])
				if skill then
					eq(skillsAfter[skill], true, `Level {level}: {skill} keeps a job`)
				end
			end
			local nBefore, nAfter, dBefore, dAfter = 0, 0, 0, 0
			for j in before do
				nBefore += 1
				dBefore += if Calls.isDelivery(Jobs[j]) then 1 else 0
			end
			for j in after do
				nAfter += 1
				dAfter += if Calls.isDelivery(Jobs[j]) then 1 else 0
			end
			eq(dAfter, dBefore, `Level {level}: every delivery stays`)
			eq(after.EventServing == before.EventServing, true, `Level {level}: Event Serving as before`)
			if level <= 11 then
				eq(nAfter, nBefore, `Level {level}: every job as before`)
			else
				eq(nBefore - nAfter, 12, `Level {level}: {nBefore} jobs, {nAfter} with the ladder`)
			end
		end
		-- Only what rings reads the list (CallService.offersFor and callableJobs). A call that already
		-- rang, an accepted job, its pay and XP, and the save never see it.
		local fs = require("@lune/fs")
		local cs = fs.readFile("src/server/Services/CallService.luau")
		local offers = cs:match("function CallService%.offersFor(.-)\nend\n") or ""
		local callable = cs:match("function CallService%.callableJobs(.-)\nend\n") or ""
		eq(
			offers:find("and not Calls.retired(jobId, level)", 1, true) ~= nil,
			true,
			"offersFor leaves them out"
		)
		eq(callable:find("and not Calls.retired(jobId, level)", 1, true) ~= nil, true, "so does callableJobs")
		eq(select(2, cs:gsub("Calls%.retired%(", "")), 2, "and nothing else in CallService reads it")
		local readers = {}
		local function walk(dir: string)
			for _, name in fs.readDir(dir) do
				local path = `{dir}/{name}`
				if fs.isDir(path) then
					walk(path)
				elseif string.find(name, "%.luau$") then
					local src = fs.readFile(path)
					if
						string.find(src, "Calls.retired", 1, true)
						or string.find(src, "RETIRED_FROM", 1, true)
					then
						table.insert(readers, path)
					end
				end
			end
		end
		walk("src")
		table.sort(readers)
		eq(
			table.concat(readers, ", "),
			"src/server/Services/CallService.luau, src/shared/Config/Calls.luau",
			"nothing else in the game reads the list"
		)
	end
)

test(
	"the dealer details' weight (Julie, 2026-12-24): the five count as five job types in the pick",
	function()
		eq(Calls.FAMILY_WEIGHTS.DealerDetails, 5, "five")
		for family in Calls.FAMILY_WEIGHTS do
			local used = false
			for _, f in Calls.FAMILIES do
				used = used or f == family
			end
			eq(used, true, `{family} is a family`)
		end
		eq(Calls.familyWeight("FleetDetail"), 5, "a dealer detail")
		eq(Calls.familyWeight("GroceryRoute"), 1, "the delivery routes as before")
		eq(Calls.familyWeight("YardCleanup"), 1, "any other job as before")
		-- the pick itself: the five managers' details and one other job, nothing else in the way. Every
		-- roll is tried, so the shares are exact: 5 in 6 for the five together. It was 2 in 3 (in a pick
		-- this small the customer balance holds the other job to twice the average customer's chance).
		local list = {}
		for _, jobId in
			{
				"CollectionDetail",
				"FleetDetail",
				"LotDetail",
				"ServiceDetail",
				"ShowroomDetail",
				"YardCleanup",
			}
		do
			table.insert(list, { jobId = jobId, npcId = ownersOf(jobId)[1], siteId = jobId })
		end
		local function share(): number
			local dealers, rolls = 0, 600
			for k = 0, rolls - 1 do
				local picked = Calls.pickCall(list, {
					level = 11,
					recent = {},
					finished = {},
					rung = {},
					done = function()
						return 1
					end,
					districtOf = function(npcId: string): string
						return Districts.districtOf(NPCs[npcId].district)
					end,
					mechanicOf = function(jobId: string): string
						return Calls.mechanic(jobId, Jobs[jobId])
					end,
					random = function()
						return (k + 0.5) / rolls
					end,
				})
				if picked and Calls.familyOf(picked.jobId) == "DealerDetails" then
					dealers += 1
				end
			end
			return dealers / rolls
		end
		eq(math.abs(share() - 5 / 6) < 0.01, true, `the five together: {share()}`)
		local saved = Calls.FAMILY_WEIGHTS.DealerDetails
		Calls.FAMILY_WEIGHTS.DealerDetails = nil
		local before = share()
		Calls.FAMILY_WEIGHTS.DealerDetails = saved
		eq(math.abs(before - 2 / 3) < 0.01, true, `as it was: {before}`)
		-- the session rotation still counts the family as one: what has rung is kept by family
		local calls = require("@lune/fs").readFile("src/shared/Config/Calls.luau")
		local pick = calls:match("function Calls%.pickCall(.-)\nend\n") or ""
		eq(pick:find("ctx.rung[Calls.familyOf(offer.jobId)]", 1, true) ~= nil, true, "the rotation by family")
	end
)

test(
	"the Level 12 ladder: reaching Level 12 with one of the twelve ringing, accepted or half done",
	function()
		-- QA's harness runs the game's own CallService, ContactService and MessageService (tools/call-sim)
		local Harness = require("../tools/call-sim/harness")
		local L = Harness.loader(nil)
		local EPOCH = 1_800_000_000
		-- a settled Level 11 save: every customer met with two of each of their jobs done, the bike with
		-- its basket and panniers
		local function settled()
			local welcome = MessageTexts.WESTBRIDGE_WELCOME.id
			local data = {
				Contacts = {},
				MessageState = {
					Started = EPOCH - 86400 * 7,
					Intros = {},
					Milestones = { [welcome] = EPOCH - 86400 },
					LastIntro = EPOCH - 86400,
					LastAny = EPOCH - 3600,
				},
				Stats = { ByJob = {}, LargestRoute = 4 },
				Inventory = {
					Items = { CruiserBicycle = 1, FrontCargoBasket = 1, RearRackPanniers = 1 },
					VehicleFit = {
						CruiserBicycle = { FrontCargo = "FrontCargoBasket", RearCargo = "RearRackPanniers" },
					},
				},
				Settings = { PreferredWork = "" },
				Training = { Course = "", Jobs = {} },
			}
			for id, npc in NPCs do
				if type(npc) == "table" and npc.id == id and npc.levelRequired <= 11 then
					local byJob, done = {}, 0
					for _, jobId in npc.jobs do
						if Jobs[jobId] and not Jobs[jobId].pending and Jobs[jobId].unlockLevel <= 11 then
							byJob[jobId] = 2
							done += 2
							data.Stats.ByJob[jobId] = (data.Stats.ByJob[jobId] or 0) + 2
						end
					end
					data.Contacts[id] =
						{ unlocked = true, jobsDone = done, byJob = byJob, metAt = EPOCH - 86400 }
					local home = Districts.districtOf(npc.district) == Districts.HOME
					data.MessageState.Intros[id] = if home then 0 else EPOCH - 86400
				end
			end
			return data
		end
		local function world(seed: number)
			local rings = {}
			local w = Harness.newWorld(L, {
				seed = seed,
				level = 11,
				stars = 3,
				data = settled(),
				joinedAgo = 1800,
				onRing = function(_, call)
					table.insert(rings, call)
				end,
			})
			w.at = "Westbridge"
			w.rings = rings
			return w
		end
		local function offered(w): { [string]: boolean }
			local set = {}
			for _, offer in (w.CallService.offersFor(w.player)) do
				set[offer.jobId] = true
			end
			return set
		end
		local function counts(w, jobId: string, owner: string): (number, number)
			return w.data.Stats.ByJob[jobId] or 0, w.data.Contacts[owner].byJob[jobId] or 0
		end

		-- 1. Ringing when the player reaches Level 12: answered at Level 12, done and counted
		do
			local w = world(1)
			local jobId = "HarvestAisleSweep"
			local owner = ownersOf(jobId)[1]
			eq(offered(w)[jobId], true, "it rings at Level 11")
			local stats, contact = counts(w, jobId, owner)
			eq(w.CallService.ringJob(w.player, jobId, owner), true, "ringing")
			local id = w.lastRingId
			w.level = 12
			eq(offered(w)[jobId], nil, "at Level 12 it rings no more")
			w.answer("Accept", id, 2)
			w.advance(3)
			eq(w.job and w.job.call.jobId, jobId, "answered at Level 12: the job starts")
			w.advance(45) -- half done
			w.finishJob()
			local stats2, contact2 = counts(w, jobId, owner)
			eq(
				stats2 == stats + 1 and contact2 == contact + 1,
				true,
				"finished: counted, on the customer's record"
			)
			eq(w.CallService.getActive(w.player), nil, "the call is over")
		end
		-- 2. Accepted at Level 11 and half done when the player reaches Level 12: finished and counted
		do
			local w = world(2)
			local jobId = "DieselLaneWashD1"
			local owner = ownersOf(jobId)[1]
			local stats, contact = counts(w, jobId, owner)
			eq(w.CallService.ringJob(w.player, jobId, owner), true, "ringing")
			w.answer("Accept", w.lastRingId, 2)
			w.advance(3)
			eq(w.job and w.job.call.jobId, jobId, "accepted at Level 11")
			w.advance(50)
			w.level = 12 -- half done
			w.advance(50)
			eq(w.job and w.job.call.jobId, jobId, "still under way at Level 12")
			w.finishJob()
			local stats2, contact2 = counts(w, jobId, owner)
			eq(
				stats2 == stats + 1 and contact2 == contact + 1,
				true,
				"finished: counted, on the customer's record"
			)
		end
		-- 3. Missed at Level 11: it can still be called back at Level 12 (a missed call never blocks)
		do
			local w = world(3)
			local jobId = "SpaPayLaneWash"
			local owner = ownersOf(jobId)[1]
			eq(w.CallService.ringJob(w.player, jobId, owner), true, "ringing")
			local id = w.lastRingId
			w.advance(Calls.RING_SECONDS + 1) -- missed
			w.level = 12
			eq(w.CallService.isBusy(w.player), false, "nothing ringing")
			w.handlers.CallAction(w.player, "CallBack", id)
			local last = w.rings[#w.rings]
			eq(last and last.jobId == jobId and last.npcId == owner, true, "called back at Level 12")
		end
		-- 4. At Level 12 none of the twelve rings again, over 60 calls all taken; what was earned and
		-- counted before stays
		do
			local w = world(4)
			w.level = 12
			local before = table.clone(w.data.Stats.ByJob)
			w.onJobStart = function(wd)
				wd.job.endsAt = wd.clock + 5
			end
			local answered = 0
			local guard = 0
			while #w.rings < 60 and guard < 400000 do
				if #w.rings > answered then
					answered = #w.rings
					w.answer("Accept", w.rings[answered].id, 1)
				end
				w.advance(0.25)
				guard += 1
			end
			eq(#w.rings, 60, "60 calls")
			local retired = 0
			for _, call in w.rings do
				retired += if Calls.retired(call.jobId, 12) then 1 else 0
			end
			eq(retired, 0, "none of the twelve")
			for jobId in Calls.RETIRED_FROM do
				eq(w.data.Stats.ByJob[jobId], before[jobId], `{jobId}: the two done before are kept`)
			end
		end
	end
)
-- (Julie, 2026-12-19 late) The window is approved, Maplewood included, with: a fallback when the
-- window has too little; Preferred Work kept; nothing under way interrupted by a level-up;
-- customers kept in Contacts; relationships, stars, skills and history kept.
test("the six-level window's fallback, and Julie's requirements for the window", function()
	local fs = require("@lune/fs")
	local jobs = {
		A = { skills = { Cleaning = 10 } },
		B = { skills = { Cleaning = 10 } },
		C = { skills = { Landscaping = 10 } },
		D = { skills = { AnimalCare = 10 } },
		E = { skills = { AnimalCare = 10 } },
		F = { skills = { Logistics = 10 } },
	}
	local function offer(jobId, npcId)
		return { jobId = jobId, npcId = npcId, siteId = npcId .. "Site" }
	end
	local function free(c)
		return offer(c.jobId, c.npcId)
	end
	local function kinds(list)
		local seen, out = {}, {}
		for _, o in list do
			if not seen[o.jobId] then
				seen[o.jobId] = true
				table.insert(out, o.jobId)
			end
		end
		table.sort(out)
		return table.concat(out, ",")
	end
	eq(Calls.FALLBACK_MIN_JOBS, 3, "three, so the pick can avoid the last two jobs")
	-- enough in the window: nothing changes
	local enough = { offer("A", "n1"), offer("B", "n2"), offer("C", "n3") }
	local older = {
		{ jobId = "F", npcId = "o1", level = 4 },
		{ jobId = "D", npcId = "o2", level = 3 },
		{ jobId = "E", npcId = "o3", level = 2 },
	}
	local out, fallback = Calls.widen(enough, older, free, nil, jobs)
	eq(#out == 3 and fallback == false, true, "three kinds: no fallback")
	local same, f0 = Calls.widen(enough, {}, free, "AnimalCare", jobs)
	eq(same == enough and f0 == false, true, "nothing below the window: as it was")
	-- too few: the nearest level below first, a whole level at a time, until there are three
	out, fallback = Calls.widen({ offer("A", "n1") }, older, free, nil, jobs)
	eq(kinds(out), "A,D,F", "Levels 4 then 3 come back, not 2")
	eq(fallback, true, "and it says so")
	-- the call rules still decide: work that isn't free now is skipped
	out = Calls.widen({ offer("A", "n1") }, older, function(c)
		return if c.jobId == "F" then nil else free(c)
	end, nil, jobs)
	eq(kinds(out), "A,D,E", "a busy property is skipped, the next level comes back")
	-- nothing in the window at all: as much as there is
	out, fallback = Calls.widen({}, older, free, nil, jobs)
	eq(kinds(out) == "D,E,F" and fallback, true, "an empty window still has calls")
	-- a whole level comes back together, not part of it
	local sameLevel = {
		{ jobId = "D", npcId = "o1", level = 4 },
		{ jobId = "E", npcId = "o2", level = 4 },
		{ jobId = "F", npcId = "o3", level = 4 },
	}
	out = Calls.widen({ offer("A", "n1"), offer("B", "n2") }, sameLevel, free, nil, jobs)
	eq(kinds(out), "A,B,D,E,F", "all of Level 4")
	-- Preferred Work (or a course): the skill with nothing in the window gets its nearest work back
	out, fallback = Calls.widen(enough, older, free, "AnimalCare", jobs)
	eq(kinds(out), "A,B,C,D", "Animal Care's nearest level, only that skill")
	eq(fallback, true, "and it says so")
	out, fallback = Calls.widen(enough, older, free, "Cleaning", jobs)
	eq(#out == 3 and fallback == false, true, "a skill with work in the window: nothing added")
	out = Calls.widen(enough, older, free, "Fitness", jobs)
	eq(#out, 3, "a skill nobody has: nothing added")
	local deep = {
		{ jobId = "F", npcId = "o1", level = 4 },
		{ jobId = "D", npcId = "o2", level = 2 },
		{ jobId = "E", npcId = "o3", level = 2 },
		{ jobId = "D", npcId = "o4", level = 1 },
	}
	out = Calls.widen(enough, deep, free, "AnimalCare", jobs)
	eq(#out, 5, "both of Level 2's dog walks, not Level 1's")
	-- the roster: at every level, every skill the player has reached work in still has work to lean
	-- to (Animal Care has none in the window from Level 10), with everyone free
	for level = 1, Levels.MAX_LEVEL do
		local inside, below = {}, {}
		local skills = {}
		for npcId, npc in NPCs do
			if type(npc) ~= "table" or npc.id ~= npcId then
				continue
			end
			local open, starterOk = Districts.calls(npc.district, level)
			for _, jobId in npc.jobs do
				local job = Jobs[jobId]
				local starter = starterOk and job.starter == true
				if open and (level >= npc.levelRequired or starter) and level >= job.unlockLevel then
					local offerLevel = Calls.offerLevel(job.unlockLevel, npc.levelRequired, starter)
					for skill in job.skills or {} do
						skills[skill] = true
					end
					if Calls.inWindow(offerLevel, level) then
						table.insert(inside, offer(jobId, npcId))
					elseif Calls.belowWindow(offerLevel, level) then
						table.insert(below, { jobId = jobId, npcId = npcId, level = offerLevel })
					end
				end
			end
		end
		for skill in skills do
			local got = Calls.widen(inside, below, free, skill, Jobs)
			local has = false
			for _, o in got do
				if (Jobs[o.jobId].skills or {})[skill] then
					has = true
				end
			end
			eq(has, true, `Level {level}: Preferred Work "{skill}" still has calls`)
		end
	end
	-- CallService: the fallback after every call rule, with the course or preferred skill
	local cs = fs.readFile("src/server/Services/CallService.luau")
	local offersFor = cs:match("function CallService%.offersFor(.-)\nend\n") or ""
	eq(offersFor:find("return Calls.widen(out, older, function(c)", 1, true) ~= nil, true, "offersFor widens")
	eq(offersFor:find("return available(player, c.npcId, c.jobId)", 1, true) ~= nil, true, "only free work comes back")
	eq(offersFor:find("and level >= job.unlockLevel", 1, true) ~= nil, true, "only unlocked work")
	eq(
		offersFor:find("and customerCalls(player, npcId, jobId, level, stars)", 1, true) ~= nil,
		true,
		"only customers who call"
	)
	eq(
		offersFor:find("and not job.pending", 1, true) ~= nil,
		true,
		"(Wave A) nothing pending Julie's approval"
	)
	local next = cs:match("local function offerNext(.-)\nend\n") or ""
	local f1 = next:find("local focus, share = Calls.focusFor(", 1, true)
	local f2 = next:find("CallService.offersFor(player, focus)", 1, true)
	local f3 = next:find("Calls.focusOffers(offers, focus, Jobs", 1, true)
	eq(f1 ~= nil and f2 ~= nil and f3 ~= nil and f1 < f2 and f2 < f3, true, "the focus is known before the offers")
	eq(cs:find("fallback = s.fallback,", 1, true) ~= nil, true, "the phone hears of the fallback")
	-- nothing under way is interrupted: the window only chooses what rings next. A call ringing, a
	-- job under way and a missed call's call-back don't go through it, and a level-up doesn't touch
	-- calls (JobService only reports it)
	local callBack = cs:match("Calls%.canCallBack%(call%)(.-)ring%(player, s, call%.npcId") or ""
	eq(#callBack > 0 and callBack:find("inWindow", 1, true) == nil and callBack:find("offersFor", 1, true) == nil, true, "a call-back isn't held to the window")
	eq(select(2, cs:gsub("CallService%.offersFor%(", "")) , 2, "offersFor is used only to choose the next call (and its definition)")
	local progression = fs.readFile("src/server/Services/ProgressionService.luau")
	eq(progression:find("CallService", 1, true) == nil, true, "a level-up never reaches the calls")
	-- customers stay in Contacts; relationships, stars, skills and history are kept: the window and
	-- its fallback never write the save
	local window = cs:match("local function offerLevelOf(.-)\nlocal function offerNext") or ""
	eq(#window > 0, true, "found")
	eq(window:find("PlayerDataService.update", 1, true) == nil and window:find("Contacts", 1, true) == nil, true, "never writes the save")
	local callsSource = fs.readFile("src/shared/Config/Calls.luau")
	local widen = callsSource:match("function Calls%.widen(.-)\nend\n") or ""
	eq(#widen > 0 and widen:find("Contacts", 1, true) == nil and widen:find("Stars", 1, true) == nil, true, "pure")
end)

test("Levels 11–12: Westbridge's 11 customers, their jobs and where each is done", function()
	local WorkSites = require("../src/shared/Config/WorkSites")
	local fs = require("@lune/fs")
	local AREAS = { CommercePark = true, MotorRow = true, Commons = true }
	-- Julie's new portraits (2026-12-19), as docs/gameplay/CUSTOMER_PORTRAIT_REGISTER.md lists them
	local PORTRAITS = {
		Ortiz = "136379213647585", Becker = "111928550106367", Moretti = "71059082753638",
		Sawyer = "109451657438329", Chen = "73481481813686", Vasquez = "114465086556244",
		Parker = "102089332060133", Hayes = "73813278289023", Bennett = "115632929263425",
		Dawson = "108141066703651", Delgado = "120743905155581",
		-- (Julie's playtest, 2026-12-20, 494d71c) the Motor Row managers
		Young = "82442032755975", Quinn = "109447044813972", Ellis = "134633640979494",
		Jensen = "71035559657058", Turner = "90733150110668",
		-- (Level 13, being built) the parks supervisor and the Academy's facilities manager
		Tran = "123314749734912", Ingram = "79794743722778",
	}
	local register = require("@lune/fs").readFile("docs/gameplay/CUSTOMER_PORTRAIT_REGISTER.md")
	for name, assetId in PORTRAITS do
		eq(register:find(`%*%*M[rs]s?%. {name}%*%*[^\n]*| {assetId} |`) ~= nil, true, `{name}'s id is the register's`)
	end
	local count = 0
	for id, npc in NPCs do
		if npc.district == nil then
			continue
		end
		count += 1
		eq(npc.district, "Westbridge", `{id} is in Westbridge`)
		-- (Julie, 2026-12-19 evening) a customer's level is the lowest of their jobs'
		local lowest = math.huge
		for _, jobId in npc.jobs do
			lowest = math.min(lowest, Jobs[jobId].unlockLevel)
		end
		eq(npc.levelRequired, lowest, `{id} calls from Level {lowest}`)
		eq(Jobs[npc.jobs[1] ].unlockLevel, lowest, `{id} asks for their Level {lowest} work first`)
		eq(npc.starsRequired, 0, `{id}: no stars beyond the Maplewood record`)
		eq(AREAS[npc.area :: string], true, `{id} is in a part of town`)
		eq(npc.kind == "Business" or npc.kind == "Community", true, `{id} kind`)
		eq(PORTRAITS[id] ~= nil, true, `{id} has one of Julie's new portraits`)
		eq(npc.portrait, if PORTRAITS[id] then `rbxassetid://{PORTRAITS[id]}` else nil, `{id}: its portrait (the register)`)
		for _, jobId in npc.jobs do
			local job = Jobs[jobId]
			eq(npc.needs[jobId] ~= nil and #npc.needs[jobId] > 0, true, `{id} says what {jobId} they need`)
			eq(job ~= nil, true, `{id}: {jobId} is a job`)
			-- (or Level 13, for the deliveries that move up with Level 12's new jobs: Calls.MOVED_UP)
			local moved = Calls.LEVEL_12_SETTLED and Calls.MOVED_UP[jobId] == job.unlockLevel
			local later = job.unlockLevel == 13 and job.pending == true -- (Level 13, being built)
			eq(job.unlockLevel == 11 or job.unlockLevel == 12 or moved or later, true, `{jobId}: Level 11 or 12`)
			eq(job.xp > 0 and job.pay > 0, true, `{jobId}: its own pay and XP`)
			local base = job.like or jobId
			if base == "WindowCleaning" then
				eq(Windows.buildingFor(jobId, npc.address) ~= nil, true, `{jobId}: {npc.address}'s glass`)
			elseif base == "LeafBlowing" then
				eq(Leaves.placeFor(jobId, npc.address) ~= nil, true, `{jobId}: {npc.address}'s place`)
			elseif base == "PressureWashing" then
				eq(Leaves.washFor(jobId, npc.address) ~= nil, true, `{jobId}: {npc.address}'s paving`)
			elseif base == "FloorSweeping" then
				eq(Floors.placeFor(jobId, npc.address) ~= nil, true, `{jobId}: {npc.address}'s floor`)
			elseif base == "GroundsCleanup" then
				eq(Grounds.placesFor(jobId, npc.address) ~= nil, true, `{jobId}: {npc.address}'s grounds`)
			elseif Calls.isDelivery(job) then
				local order = Groceries.ORDERS[jobId]
				eq(order ~= nil and (order.at ~= nil or order.counter ~= nil), true, `{jobId} has a pickup`)
				-- (Level 12) a route's counters are its own (Config/Deliveries)
				local route = job.cargoRoute and Deliveries.byId[job.cargoRoute]
				local drops = if route then route.drops else order.drops
				eq(drops ~= nil and #drops > 0, true, `{jobId} goes to a counter`)
				for _, drop in drops or {} do
					eq(#drop.name > 0 and (drop.at ~= nil or drop.counter ~= nil), true, `{jobId} to {drop.name}`)
				end
				eq(order.slots >= 3, true, `{jobId}: several out at once`)
			else
				local found = false
				for _, site in WorkSites.LIST do
					found = found or (site.address == npc.address and site.jobId == jobId)
				end
				eq(found, true, `{jobId} has its site in Config/WorkSites`)
			end
		end
	end
	eq(count, 18, "18 Westbridge customers (Level 13's two since 2026-12-25)")
	for _, site in WorkSites.LIST do
		eq(
			Jobs[site.jobId] ~= nil and (site.areas ~= nil or site.at ~= nil or site.layout ~= nil or site.fleet ~= nil or site.home ~= nil),
			true,
			`{site.jobId} site`
		)
	end
	-- (Julie, 2026-12-21) the Town Hall lawn is the whole lawn, not strips between its trees
	for _, site in WorkSites.LIST do
		if site.jobId == "TownHallLawn" then
			local a = (site.areas :: { any })[1]
			eq(
				#(site.areas :: { any }) == 1 and a.x0 == -97.5 and a.x1 == -38 and a.z0 == -506 and a.z1 == -457,
				true,
				"the Town Hall lawn: one area, the whole lawn"
			)
		end
	end
	eq(Jobs.TownHallLawn.pay == 440 and Jobs.TownHallLawn.xp == 275, true, "the Town Hall lawn: $440 and 275 XP, as before")
	-- (Julie, 2026-12-21: "i think the shaded grass should go back to normal") tufts under a canopy
	do
		local props = fs.readFile("src/shared/Config/Props.luau")
		local wc = fs.readFile("src/client/Controllers/WorkController.luau")
		local jsrc = fs.readFile("src/server/Services/JobService.luau")
		eq(
			props:find('GrassTuftShade = withLook(', 1, true) ~= nil and props:find('"GrassTuftShade"\n\t),', 1, true) ~= nil,
			true,
			"the shaded tuft: the same tuft with the look saved in the place"
		)
		eq(
			jsrc:find('CollectionService:AddTag(d, "TreeTrunk")', 1, true) ~= nil
				and wc:find('CollectionService:GetTagged("TreeTrunk")', 1, true) ~= nil,
			true,
			"the server tags the trunks; the client finds the trees over a lawn by the tag"
		)
		eq(
			wc:find('(underCanopy(w, w.spots[index]) and meshTemplate("GrassTuftShade"))\n\t\tor meshTemplate("GrassTuft")', 1, true)
				~= nil,
			true,
			"under a canopy the shaded tuft, else (or if it's missing) the plain one"
		)
	end
	-- Event setup (job 10): like planting, a mark for every piece, each step its own
	local setup = Jobs.EventSetup
	eq(setup.pay == 500 and setup.xp == 340, true, "Event setup: $500 and 340 XP (the framework)")
	local event
	for _, site in WorkSites.LIST do
		if site.jobId == "EventSetup" then
			event = site.layout
		end
	end
	local perStep, onLawn = {}, true
	for _, mark in event.marks do
		perStep[mark.step] = (perStep[mark.step] or 0) + 1
		-- on the event lawn (x 42 to 178, z -658 to -526), south of the bandstand's beds (z -615.5)
		onLawn = onLawn and mark.x > 42 and mark.x < 178 and mark.z > -615.5 and mark.z < -526
	end
	eq(onLawn, true, "every mark on the open lawn")
	-- (Level 12, "Yes, add work", 2026-12-22) 100 chairs, then five banquet tables, then their cloths
	eq(#setup.steps, 3, "chairs, then tables, then cloths")
	eq(perStep[1] == 100 and perStep[2] == 5 and perStep[3] == 5, true, "100 chairs, 5 tables and 5 cloths")
	for s, step in setup.steps do
		eq(step.kind == "Setup" and step.surface == "Layout" and step.tool == "Hands", true, `setup step {s}`)
		eq(step.pace ~= nil and step.maxPerSecond > step.pace, true, `setup step {s}: paced, and the server allows it`)
	end
	local seconds = perStep[1] / setup.steps[1].pace + perStep[2] / setup.steps[2].pace + perStep[3] / setup.steps[3].pace
	eq(seconds >= setup.minSeconds and seconds <= setup.estimatedSeconds, true, `setting out takes {seconds} s`)
	local jss = fs.readFile("src/server/Services/JobService.luau")
	eq(jss:find("setOutPiece(job, index)", 1, true) ~= nil, true, "the server sets each piece down")
	eq(jss:find("if job.setupItems and not finished then\n\t\tclearSetOut(job.siteId)", 1, true) ~= nil, true, "an unfinished setup leaves nothing")
	-- the amounts in docs/gameplay/LEVEL_11_JOB_INVENTORY.md section 2; (2026-12-23) the five Julie
	-- approved at the framework's pay, at their measured times
	local PAY = {
		MarketRestock = 315,
		DryGoodsRun = 315,
		KitchenSupply = 125,
		CateringDrop = 250,
		HartwellRestock = 250,
		GarmentCollection = 155,
		LinenDelivery = 125,
		ShopParcels = 315,
		-- (combined jobs, 2026-12-23) TownHallDocuments is a round now, pending until measured
		StorefrontWindows = 315,
		FrontageLeaves = 65, -- (Julie, 2026-12-24: "cut the pay") from 315, at its measured time
		WarehouseSweep = 250,
		ForecourtWash = 95, -- (the same) from 375
	}
	-- (Julie's playtest, 2026-12-20, d291fdf) the Exterior Detail goes by its cars: five, the cap,
	-- are its approved 150 s for $315 and 225 XP (Config/Detailing)
	for _, jobId in { "ExteriorDetail", "LotDetail", "ShowroomDetail", "ServiceDetail", "CollectionDetail", "FleetDetail", "ContractDetail" } do
		local sizes = Jobs[jobId].carSizes
		local five = sizes and sizes[#sizes]
		eq(five and five.cars == 5 and five.pay == 315 and five.xp == 225 and five.estimatedSeconds == 150, true, `{jobId}: five cars, $315, 225 XP, 150 s`)
		eq(Jobs[jobId].pay == sizes[1].pay and sizes[1].cars == 2 and sizes[1].level == 11, true, `{jobId}: its own pay is two cars'`)
		eq(Jobs[jobId].unlockLevel, 11, `{jobId} from Level 11`)
		eq(Jobs[jobId].skills.AutomotiveCare ~= nil, true, `{jobId}: Automotive Care`)
	end
	for jobId, pay in PAY do
		eq(Jobs[jobId] and Jobs[jobId].pay, pay, `{jobId} pays ${pay}`)
	end
	-- XP is each job's own number, never worked out from pay: since 2026-12-20 the framework's
	-- (Julie's approvals; tools/pay-xp/framework), 70 a minute counting 25 s for the call
	local XP = {
		MarketRestock = 205, KitchenSupply = 110, GarmentCollection = 130,
		WarehouseSweep = 170, ForecourtWash = 80, FrontageLeaves = 65,
	}
	for jobId, xp in XP do
		eq(Jobs[jobId].xp, xp, `{jobId}: {xp} XP`)
	end
	-- (Julie, 2026-12-19 evening) Level 11 is Maplewood's kinds of work at a larger scale; Level 12
	-- the commercial supplier, catering, event and business delivery jobs
	local LEVEL = {
		StorefrontWindows = 11, FrontageLeaves = 11, WarehouseSweep = 11, ForecourtWash = 11,
		ExteriorDetail = 11, YardCleanup = 11, TownHallLawn = 11,
		MarketRestock = 12, DryGoodsRun = 12, KitchenSupply = 12, CateringDrop = 12,
		HartwellRestock = 12, GarmentCollection = 12, LinenDelivery = 12, ShopParcels = 12,
		EventSetup = 12,
		-- (Wave A, checkpoint 1) approved by Julie, 2026-12-20
		ProduceRackSweep = 11, ProduceForecourtWash = 11, HarvestAisleSweep = 11, HarvestStripLeaves = 11,
		SawyerForecourtLeaves = 11, JunctionForecourtLeaves = 11, TownHallSweep = 11,
		TownHallForecourtLeaves = 11,
		-- (Julie's playtest, 2026-12-20: 494d71c, 8d27bf1) the managers' lot details and Mr.
		-- Delgado's contract details, priced by the framework
		LotDetail = 11, ShowroomDetail = 11, ServiceDetail = 11, CollectionDetail = 11, FleetDetail = 11,
		ContractDetail = 11,
		-- (Wave A, checkpoint 2) measured in Studio and priced by the framework (2026-12-22)
		ProduceStagingSweep = 11, ProduceLotCleanup = 11, HarvestCrossAisleSweep = 11,
		HarvestServiceWash = 11, HarvestLotCleanup = 11, SawyerCarParkWashNorth = 11,
		SawyerCarParkWashSouth = 11, SawyerCarParkCleanup = 11, SawyerStaffLotCleanup = 11,
		-- (Julie 2026-12-22: "approve the two short window jobs") under the framework's 70 s, approved
		ProduceWindows = 11, JunctionOfficeWindows = 11,
		-- (Level 12, Julie's decision 6 and 2026-12-21) measured in Studio and priced by the framework
		-- (2026-12-22)
		ProduceRound = 12, ParcelRound = 12, LinenRound = 12, CollectionRoute = 12, EventTearDown = 12,
		EventServing = 12,
		-- (2026-12-23) four of Level 11's ready ten, measured in Studio at 70 s or more and priced by
		-- the framework
		TravelCenterWindows = 11, SawyerStoreSweep = 11,
		-- (2026-12-23, the measuring turn) the rest of Level 11, measured in Studio and priced by the
		-- framework: the five combined jobs, the last 14 and the three rounds
		TravelCenterShopSweep = 11, TravelCenterLawn = 11, SpaWindows = 11, TownHallPorticoWash = 11,
		SpaVacuumBayWash = 11, ProduceApronWashNorth = 11, ProduceApronWashSouth = 11,
		HarvestApronWashNorth = 11, HarvestApronWashSouth = 11, SawyerApronWash = 11, JunctionApronWash = 11,
		JunctionRearLaneCleanup = 11, JunctionTruckCourtCleanup = 11, DieselLaneWashD1 = 11,
		DieselLaneWashD2 = 11, TruckParkingCleanupA = 11, TruckParkingCleanupB = 11, SpaPayLaneWash = 11,
		TownHallDocuments = 11, MotorRowParcelRound = 11, WestParcelRound = 11,
	}
	if Calls.LEVEL_12_SETTLED then
		for jobId, level in Calls.MOVED_UP do
			LEVEL[jobId] = level -- the six that move up with Level 12's new jobs
		end
	end
	-- Jobs built but pending: none offered until each is measured in Studio and priced by the
	-- framework. (2026-12-23) None left: the last 21 of Level 11 were measured and priced.
	-- (2026-12-24) Level 12's eight new jobs, on (one not ready at the save goes back to pending)
	local PENDING: { [string]: number } = {
		StarLaundrySweep = 12, BrightwaterSweep = 12, LakesideSweep = 12, CopperSpoonSweep = 12,
		WillowYardOne = 12, WillowYardTwo = 12, TruckStopCleaning = 12, CarTrunkOrders = 12,
		-- (Level 13, off: docs/gameplay/LEVEL_13_PLAN.md) the six Level 11 businesses' (their own test)
		HarvestInside = 13, ProduceInside = 13, JunctionInside = 13, SawyerInside = 13,
		TravelCenterInside = 13, SpaInside = 13, HarvestGrounds = 13, ProduceGrounds = 13,
		JunctionGrounds = 13, SawyerGrounds = 13, TravelCenterGrounds = 13,
		-- the four Level 12 businesses', Town Hall's and the two homes'
		StarLaundryInside = 13, BrightwaterInside = 13, LakesideInside = 13, CopperSpoonInside = 13,
		StarLaundryGrounds = 13, BrightwaterGrounds = 13, LakesideGrounds = 13, CopperSpoonGrounds = 13,
		TownHallInside = 13, TownHallGrounds = 13, WillowYardDriveOne = 13, WillowYardDriveTwo = 13,
		-- the five dealers', the Academy's and the Commons'
		CommercialMotorsInside = 13, CollisionInside = 13, AutoServiceInside = 13, EconomyInside = 13,
		PremierInside = 13, AcademyInside = 13, EventLawnSouthwest = 13, EventLawnSoutheast = 13, SouthGreen = 13,
	}
	local n, nPending = 0, 0
	for jobId, job in Jobs do
		if job.unlockLevel >= 11 and job.pending then
			nPending += 1
			eq(job.unlockLevel, PENDING[jobId], `{jobId} (pending): Level {PENDING[jobId]}`)
		elseif PENDING[jobId] then
			nPending += 1 -- (Level 12's eight, once they ring: their own test)
			eq(job.unlockLevel, PENDING[jobId], `{jobId}: Level {PENDING[jobId]}`)
		elseif job.unlockLevel >= 11 then
			n += 1
			eq(job.unlockLevel, LEVEL[jobId], `{jobId}: Level {LEVEL[jobId]}`)
		end
	end
	eq(
		n,
		70,
		"70 Westbridge jobs: the inventory's 14, the yard, the lawn, checkpoint 1's 8, the six details, checkpoint 2's 11, Level 12's six, the ready ten's five, the last 14 and the three rounds"
	)
	eq(nPending, 40, "Level 12's eight new jobs and Level 13's 32; every other one is measured and priced")
	for jobId in LEVEL do
		eq(Jobs[jobId].pending, nil, `{jobId} is approved, never pending`)
	end
	for jobId, level in LEVEL do
		eq(Jobs[jobId] ~= nil and Jobs[jobId].unlockLevel, level, `{jobId} exists at Level {level}`)
	end
	-- Maplewood's jobs on commercial sites: the same steps (copies), the same tools
	local LIKE = {
		StorefrontWindows = "WindowCleaning",
		FrontageLeaves = "LeafBlowing",
		WarehouseSweep = "FloorSweeping",
		ForecourtWash = "PressureWashing",
		ExteriorDetail = "CarWash",
		LotDetail = "CarWash",
		ShowroomDetail = "CarWash",
		ServiceDetail = "CarWash",
		CollectionDetail = "CarWash",
		FleetDetail = "CarWash",
		ContractDetail = "CarWash",
		YardCleanup = "GroundsCleanup",
		TownHallLawn = "GroundsMowing",
	}
	for jobId, base in LIKE do
		local job, from = Jobs[jobId], Jobs[base]
		eq(job.like, base, `{jobId} works like {base}`)
		eq(#job.steps, #from.steps, `{jobId}: {base}'s steps`)
		for i, step in from.steps do
			eq(job.steps[i].kind == step.kind and job.steps[i] ~= step, true, `{jobId} step {i}: its own copy`)
		end
		local slots, baseSlots = {}, {}
		for slot in Items.forJob(jobId) do
			table.insert(slots, slot)
		end
		for slot in Items.forJob(base) do
			table.insert(baseSlots, slot)
		end
		table.sort(slots)
		table.sort(baseSlots)
		eq(table.concat(slots, ","), table.concat(baseSlots, ","), `{jobId}: {base}'s tools`)
	end
	local orders = {}
	for id, job in Jobs do
		eq(orders[job.order], nil, `{id}'s order is its own`)
		orders[job.order] = id
	end
	local js = fs.readFile("src/server/Services/JobService.luau")
	eq(js:find("addWorkSites(markers)", 1, true) ~= nil, true, "JobService makes WorkSites' sites")
	eq(js:find("if order and order.drops and #order.drops > 0 then", 1, true) ~= nil, true, "a package goes to a counter")
	local cs = fs.readFile("src/server/Services/CallService.luau")
	eq(
		cs:find("Districts.districtOf(npc.district) ~= Districts.HOME and not knows(player, npcId)", 1, true) ~= nil,
		true,
		"Westbridge's customers call only once the player knows them"
	)
end)

-- (Combined jobs, 2026-12-23) The places a neighbouring job's step is worked at (Config/Jobs Step
-- `from`), each with the job it's a step of: no job of their own. (Level 13) An older job's own place,
-- worked at by the one that takes its place, isn't one of them; and of two jobs at one, the earlier.
local STEP_PLACE: { [string]: string } = {}
for id, job in Jobs do
	for _, step in job.steps do
		local place = step.from
		local host = if place then STEP_PLACE[place] else nil
		if place and not Jobs[place] and (not host or job.unlockLevel < Jobs[host].unlockLevel) then
			STEP_PLACE[place] = id
		end
	end
end
test("Wave A checkpoint 1: own areas and locks, today's unchanged, nothing pending offered", function()
	-- (Julie 2026-12-19 late, L4: Wave A) the first eight, from docs/gameplay/WAVE_A_PLAN.md.
	-- (Julie, 2026-12-24: "cut the pay") four of them, and the travel center's Forecourt Wash and
	-- Mr. Ortiz's Frontage Leaf Clearing, at the times measured in Studio that day at 60 fps
	local CP1 = {
		ProduceRackSweep = { npc = "Ortiz", like = "FloorSweeping", seconds = 135, pay = 280, xp = 185 },
		ProduceForecourtWash = {
			npc = "Ortiz",
			like = "PressureWashing",
			seconds = 60,
			pay = 125,
			xp = 100,
		},
		HarvestAisleSweep = { npc = "Becker", like = "FloorSweeping", seconds = 90, pay = 190, xp = 135 },
		HarvestStripLeaves = { npc = "Becker", like = "LeafBlowing", seconds = 30, pay = 65, xp = 65 },
		SawyerForecourtLeaves = { npc = "Sawyer", like = "LeafBlowing", seconds = 30, pay = 65, xp = 65 },
		JunctionForecourtLeaves = { npc = "Hayes", like = "LeafBlowing", seconds = 75, pay = 155, xp = 115 },
		TownHallSweep = { npc = "Bennett", like = "FloorSweeping", seconds = 75, pay = 155, xp = 115 },
		TownHallForecourtLeaves = {
			npc = "Bennett",
			like = "LeafBlowing",
			seconds = 15,
			pay = 30,
			xp = 45,
		},
	}
	local TABLE =
		{ FloorSweeping = Floors.BY_JOB, LeafBlowing = Leaves.BY_JOB, PressureWashing = Leaves.WASH_BY_JOB }
	local function owners(jobId: string): { string }
		local out = {}
		for id, npc in NPCs do
			if type(npc) == "table" and npc.id == id and table.find(npc.jobs, jobId) then
				table.insert(out, id)
			end
		end
		return out
	end
	for jobId, want in CP1 do
		local job = Jobs[jobId]
		eq(job ~= nil, true, `{jobId} is a job`)
		eq(job.like, want.like, `{jobId} works like {want.like}`)
		eq(job.pending, nil, `{jobId}: approved by Julie (2026-12-20), so calls offer it`)
		eq(job.unlockLevel, 11, `{jobId}: Level 11`)
		eq(table.concat(owners(jobId), ","), want.npc, `{jobId}: only {want.npc} wants it`)
		eq(TABLE[want.like][jobId] ~= nil, true, `{jobId} has its own area`)
		eq(job.estimatedSeconds, want.seconds, `{jobId}: measured at {want.seconds} s`)
		-- Julie's figures (2026-12-20), which are the framework's: $125 a minute, 70 XP a minute + 25 s
		eq(job.pay, want.pay, `{jobId}: \${want.pay}`)
		eq(job.xp, want.xp, `{jobId}: {want.xp} XP`)
		eq(want.pay, math.floor(125 * want.seconds / 60 / 5 + 0.5) * 5, `{jobId}: pay by the framework`)
		eq(want.xp, math.floor(70 * (want.seconds + 25) / 60 / 5 + 0.5) * 5, `{jobId}: XP by the framework`)
		eq(job.work ~= Jobs[want.like].work, true, `{jobId}: the call names its area ("{job.work}")`)
		eq(MessageTexts.FAMILY[jobId], MessageTexts.FAMILY[want.like], `{jobId}: {want.like}'s thank-you`)
		local npc = NPCs[want.npc]
		eq(npc.needs[jobId] ~= nil and #npc.needs[jobId] > 0, true, `{want.npc} says what {jobId} they need`)
		local slots, baseSlots = {}, {}
		for slot in Items.forJob(jobId) do
			table.insert(slots, slot)
		end
		for slot in Items.forJob(want.like) do
			table.insert(baseSlots, slot)
		end
		table.sort(slots)
		table.sort(baseSlots)
		eq(
			#slots > 0 and table.concat(slots, ",") == table.concat(baseSlots, ","),
			true,
			`{jobId}: {want.like}'s tools`
		)
		for _, item in Items.LIST do
			if table.find(item.jobs, want.like) then
				eq(
					table.find(item.jobs, jobId) ~= nil,
					true,
					`{item.id} helps {jobId} as it helps {want.like}`
				)
			end
		end
	end
	-- Every job with its own area is a job of that kind, wanted by one customer ((combined jobs) or
	-- a place a neighbouring job's step is worked at)
	for kind, byJob in TABLE do
		for jobId, place in byJob do
			local host = STEP_PLACE[jobId]
			if host then
				eq(Jobs[jobId], nil, `{jobId}: a step of {host} now, no job of its own`)
				eq(#owners(host), 1, `{jobId}: {host} has one customer`)
			else
				eq(Jobs[jobId] ~= nil and Jobs[jobId].like, kind, `{jobId}'s own area is for {kind}`)
				eq(#owners(jobId), 1, `{jobId}: one customer`)
			end
			eq(#place.areas > 0, true, `{jobId}: an area`)
		end
	end
	for jobId, place in Leaves.BY_JOB do
		eq(#place.piles >= 1, true, `{jobId}: somewhere to pile the leaves`)
		if not STEP_PLACE[jobId] and Jobs[jobId].unlockLevel < 13 then -- (the later ones': their own test)
			eq(place.minSeconds, Jobs[jobId].minSeconds, `{jobId}: its area's minimum is the job's`)
		end
		for _, area in place.areas do
			eq(area.y ~= nil, true, `{jobId}: its own y (World's Studio check 3)`)
		end
	end
	-- Today's jobs keep their places and locks exactly (checkpoint 2's have their own: their test)
	local function ownPlace(jobId: string): boolean
		return Floors.BY_JOB[jobId] ~= nil
			or Grounds.BY_JOB[jobId] ~= nil
			or Windows.BY_JOB[jobId] ~= nil
			or Leaves.WASH_BY_JOB[jobId] ~= nil
	end
	for id, npc in NPCs do
		if type(npc) ~= "table" or npc.id ~= id then
			continue
		end
		for _, jobId in npc.jobs do
			local job = Jobs[jobId]
			if job and not job.pending and not CP1[jobId] and not (job.order >= 61 and ownPlace(jobId)) then
				local floor, ownFloor = Floors.placeFor(jobId, npc.address)
				local leaves, ownLeaves = Leaves.placeFor(jobId, npc.address)
				local wash, ownWash = Leaves.washFor(jobId, npc.address)
				eq(ownFloor or ownLeaves or ownWash, false, `{id}'s {jobId}: no own area yet`)
				eq(floor, Floors.PLACES[npc.address], `{id}'s {jobId}: the same floor`)
				eq(leaves, Leaves.PLACES[npc.address], `{id}'s {jobId}: the same leaves`)
				eq(wash, Leaves.PLACES[npc.address], `{id}'s {jobId}: the same paving`)
			end
		end
	end
	-- Work areas (what gets reserved): a job's own is its ground or its own name, never an address
	local grounds: { [string]: string } = {}
	for kind, byJob in TABLE do
		for jobId, place in byJob do
			local npc = NPCs[owners(STEP_PLACE[jobId] or jobId)[1]]
			local ground = if kind == "FloorSweeping"
				then Floors.jobProperty(jobId, npc.address, place)
				else Leaves.jobProperty(jobId, npc.address, place)
			grounds[jobId] = ground
			eq(ground ~= Floors.property(npc.address), true, `{jobId}: not the address's floor`)
			if place.ground == nil then
				eq(ground ~= npc.address, true, `{jobId}: its own work area`)
				for other, g in grounds do
					eq(other == jobId or g ~= ground, true, `{jobId} and {other}: separate work areas`)
				end
			end
		end
	end
	-- Mr. Ortiz's forecourt wash is the same ground as his FrontageLeaves (whose work area is the
	-- address), so the two never run at once
	eq(
		grounds.ProduceForecourtWash,
		"Westbridge Produce",
		"the forecourt wash shares FrontageLeaves's ground"
	)
	eq(NPCs.Ortiz.address, "Westbridge Produce", "FrontageLeaves's work area is the address")
	-- Outdoor areas on different grounds never overlap (the same paving would be two players' work)
	local outdoor = {}
	for address, place in Leaves.PLACES do
		for _, a in place.areas do
			table.insert(outdoor, { ground = address, a = a, name = address })
		end
	end
	for _, byJob in { Leaves.BY_JOB, Leaves.WASH_BY_JOB } do
		for jobId, place in byJob do
			for _, a in place.areas do
				table.insert(outdoor, { ground = grounds[jobId], a = a, name = jobId })
			end
		end
	end
	for i, p in outdoor do
		for j = i + 1, #outdoor do
			local q = outdoor[j]
			if p.ground ~= q.ground then
				local apart = math.abs(p.a.x - q.a.x) >= (p.a.w + q.a.w) / 2
					or math.abs(p.a.z - q.a.z) >= (p.a.d + q.a.d) / 2
				eq(apart, true, `{p.name} and {q.name} don't overlap`)
			end
		end
	end
	-- Floors on different grounds at one height never overlap
	local floors = {}
	for address, place in Floors.PLACES do
		for _, a in place.areas do
			table.insert(floors, { ground = Floors.property(address), a = a, y = place.y, name = address })
		end
	end
	for jobId, place in Floors.BY_JOB do
		for _, a in place.areas do
			table.insert(floors, { ground = grounds[jobId], a = a, y = place.y, name = jobId })
		end
	end
	for i, p in floors do
		for j = i + 1, #floors do
			local q = floors[j]
			if p.ground ~= q.ground and math.abs(p.y - q.y) < 2 then
				local apart = p.a.x1 <= q.a.x0 or q.a.x1 <= p.a.x0 or p.a.z1 <= q.a.z0 or q.a.z1 <= p.a.z0
				eq(apart, true, `{p.name} and {q.name} floors don't overlap`)
			end
		end
	end
	-- Each keep-out lies inside its floor (a typo would leave it doing nothing)
	for jobId, place in Floors.BY_JOB do
		for _, k in place.keepOut do
			local inside = false
			for _, a in place.areas do
				inside = inside or (k.x0 < a.x1 and a.x0 < k.x1 and k.z0 < a.z1 and a.z0 < k.z1)
			end
			eq(inside, true, `{jobId}: its keep-out ({k.x0}, {k.z0}) is on its floor`)
		end
	end
	-- The code: the builders read the job's own area first, keep the address's lock otherwise, and
	-- set `around` so a floor or yard still counts as at the customer's place
	local fs = require("@lune/fs")
	local js = fs.readFile("src/server/Services/JobService.luau")
	eq(
		select(
			2,
			js:gsub(
				"if place and own then\n\t\t\tproperty, around = Leaves.jobProperty%(jobId, npc.address, place%), npc.address",
				""
			)
		),
		2,
		"leaves and washes: their own lock and the place around"
	)
	eq(
		js:find("local place, own = Leaves.placeFor(jobId, npc.address)", 1, true) ~= nil,
		true,
		"leaves: the job's own area first"
	)
	eq(
		js:find("local place, own = Leaves.washFor(jobId, npc.address)", 1, true) ~= nil,
		true,
		"washes: the job's own paving first"
	)
	eq(
		js:find("local place, own = Floors.placeFor(jobId, npc.address)", 1, true) ~= nil,
		true,
		"floors: the job's own floor first"
	)
	eq(
		js:find(
			"then Floors.jobProperty(jobId, npc.address, place)\n\t\t\t\telse Floors.property(npc.address),",
			1,
			true
		) ~= nil,
		true,
		"floors: today's lock otherwise"
	)
	eq(
		js:find("local place = Leaves.placeFor(job.jobId, site.address)", 1, true) ~= nil,
		true,
		"the leaf minimum is the job's own area's"
	)
	eq(js:find("Leaves.PLACES[", 1, true), nil, "nothing else reads the leaf places by address")
	eq(js:find("Floors.PLACES[", 1, true), nil, "nothing else reads the floors by address")
	local nav = fs.readFile("src/client/Controllers/NavigationController.luau")
	eq(
		nav:find("local place = Floors.placeFor(info.jobId, info.address)", 1, true) ~= nil,
		true,
		"the guide knows the job's own floor"
	)
	eq(nav:find("Floors.PLACES[", 1, true), nil, "the guide doesn't read the floors by address")
	-- Nothing pending rings; the Studio dev panel still rings it, to time it
	local cs = fs.readFile("src/server/Services/CallService.luau")
	local offersFor = cs:match("function CallService%.offersFor(.-)\nend\n") or ""
	eq(offersFor:find("and not job.pending", 1, true) ~= nil, true, "offersFor skips pending jobs")
	local ring = cs:match("function CallService%.ringJob(.-)\nend\n") or ""
	eq(#ring > 0 and ring:find("pending", 1, true) == nil, true, "RingJob (Studio only) still rings them")
end)
test("Wave A checkpoint 2: own areas and locks, shared grounds, sized and priced by the framework", function()
	-- (Julie 2026-12-21: "lets get the next 12 jobs finished for level 11") the inventory's WA-CP2 rows
	local CP2 = {
		ProduceStagingSweep = { npc = "Ortiz", like = "FloorSweeping", table = Floors.BY_JOB },
		ProduceWindows = { npc = "Ortiz", like = "WindowCleaning", table = Windows.BY_JOB },
		ProduceLotCleanup = { npc = "Ortiz", like = "GroundsCleanup", table = Grounds.BY_JOB },
		HarvestCrossAisleSweep = { npc = "Becker", like = "FloorSweeping", table = Floors.BY_JOB },
		HarvestServiceWash = { npc = "Becker", like = "PressureWashing", table = Leaves.WASH_BY_JOB },
		HarvestLotCleanup = { npc = "Becker", like = "GroundsCleanup", table = Grounds.BY_JOB },
		SawyerCarParkWashNorth = { npc = "Sawyer", like = "PressureWashing", table = Leaves.WASH_BY_JOB },
		SawyerCarParkWashSouth = { npc = "Sawyer", like = "PressureWashing", table = Leaves.WASH_BY_JOB },
		SawyerCarParkCleanup = { npc = "Sawyer", like = "GroundsCleanup", table = Grounds.BY_JOB },
		SawyerStaffLotCleanup = { npc = "Sawyer", like = "GroundsCleanup", table = Grounds.BY_JOB },
		JunctionOfficeWindows = { npc = "Hayes", like = "WindowCleaning", table = Windows.BY_JOB },
		TownHallPorticoWash = { npc = "Bennett", like = "PressureWashing", table = Leaves.WASH_BY_JOB },
	}
	local function owners(jobId: string): { string }
		local out = {}
		for id, npc in NPCs do
			if type(npc) == "table" and npc.id == id and table.find(npc.jobs, jobId) then
				table.insert(out, id)
			end
		end
		return out
	end
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end
	-- each one's time in Studio (2026-12-22: game time at full speed, arrival to the reward), to
	-- the nearest 15 s, the framework's rule
	local MEASURED = {
		ProduceStagingSweep = 105, -- 103.9 s
		HarvestCrossAisleSweep = 135, -- 140.1 and 139.3 s
		-- 77.2 s; (2026-12-24) round the customers' cars, each piece by hand, 75.7 s
		ProduceLotCleanup = 75,
		HarvestLotCleanup = 75, -- 78.6 s
		SawyerCarParkCleanup = 90, -- 84.0 s
		SawyerStaffLotCleanup = 90, -- 89.1 s
		HarvestServiceWash = 75, -- 72.2 s
		SawyerCarParkWashNorth = 75, -- 79.6 s
		SawyerCarParkWashSouth = 75, -- 78.2 s
		TownHallPorticoWash = 90, -- 92.5 s
		-- all the glass in reach: under the framework's 70 s, priced at its time; Julie approved both
		-- (2026-12-22: "approve the two short window jobs")
		ProduceWindows = 60, -- 56.7 s
		JunctionOfficeWindows = 30, -- 26.3 s (31.3 s once)
	}
	local EXCEPTION = { ProduceWindows = true, JunctionOfficeWindows = true }
	-- (combined jobs, 2026-12-23) the portico wash with Town Hall's front windows as its second and
	-- third steps: measured whole at 81.1 s (2026-12-24, the median of five), at 75 (their test)
	local COMBINED = { TownHallPorticoWash = 75 }
	local n = 0
	for jobId, want in CP2 do
		n += 1
		local job = Jobs[jobId]
		eq(job ~= nil, true, `{jobId} is a job`)
		eq(job.like, want.like, `{jobId} works like {want.like}`)
		eq(job.unlockLevel, 11, `{jobId}: Level 11`)
		eq(table.concat(owners(jobId), ","), want.npc, `{jobId}: only {want.npc} wants it`)
		eq(want.table[jobId] ~= nil, true, `{jobId} has its own area`)
		-- the framework (approved 2026-12-20): 70 s to 5 minutes, $125 a minute, 70 XP a minute
		-- with 25 s for the call, 10% more XP for several steps
		local s = job.estimatedSeconds
		eq(s, COMBINED[jobId] or MEASURED[jobId], `{jobId}: its measured {MEASURED[jobId]} s`)
		if not EXCEPTION[jobId] then
			eq(s >= 70 and s <= 300, true, `{jobId}: {s} s is within the framework's 70 s to 5 minutes`)
		end
		eq(job.pending, nil, `{jobId}: priced by the framework, offered`)
		eq(job.minSeconds < s, true, `{jobId}: its minimum is under its time`)
		eq(job.pay, r5(125 * s / 60), `{jobId}: pay by the framework`)
		local m = if #job.steps >= 2 then 1.1 else 1
		eq(job.xp, r5(70 * (s + 25) / 60 * m), `{jobId}: XP by the framework`)
		eq(job.work ~= Jobs[want.like].work, true, `{jobId}: the call names its area ("{job.work}")`)
		eq(MessageTexts.FAMILY[jobId], MessageTexts.FAMILY[want.like], `{jobId}: {want.like}'s thank-you`)
		local npc = NPCs[want.npc]
		eq(npc.needs[jobId] ~= nil and #npc.needs[jobId] > 0, true, `{want.npc} says what {jobId} they need`)
		local slots, baseSlots = {}, {}
		for slot in Items.forJob(jobId) do
			table.insert(slots, slot)
		end
		for slot in Items.forJob(want.like) do
			table.insert(baseSlots, slot)
		end
		table.sort(slots)
		table.sort(baseSlots)
		-- (Julie, 2026-12-24) a sweep whose first step is the litter has the litter picker's place too
		if job.steps[1].tool == "TrashBag" and job.steps[2] and not baseSlots[2] then
			table.insert(baseSlots, "TrashBag")
		end
		if not COMBINED[jobId] then -- (a combined job has its added steps' tools too: their test)
			eq(table.concat(slots, ","), table.concat(baseSlots, ","), `{jobId}: {want.like}'s tools`)
		end
		for _, item in Items.LIST do
			if table.find(item.jobs, want.like) then
				eq(table.find(item.jobs, jobId) ~= nil, true, `{item.id} helps {jobId} as it helps {want.like}`)
			end
		end
		-- the steps are copies, never Maplewood's own
		for i, step in job.steps do
			for _, other in Jobs[want.like].steps do
				eq(step ~= other, true, `{jobId} step {i}: its own copy`)
			end
		end
	end
	eq(n, 12, "checkpoint 2's 12")
	-- The two warehouse sweeps: the litter first (an apartment cleaning's step), then the sweep
	for _, jobId in { "ProduceStagingSweep", "HarvestCrossAisleSweep" } do
		local steps = Jobs[jobId].steps
		eq(#steps, 2, `{jobId}: two steps`)
		eq(steps[1].kind == "Trash" and steps[1].surface == "Room", true, `{jobId}: the litter first`)
		eq(steps[2].kind == "Dust" and steps[2].tool == "Broom", true, `{jobId}: then the sweep`)
	end
	-- Every job in the new tables is a job of that kind, wanted by one customer
	for jobId, places in Grounds.BY_JOB do
		local host = STEP_PLACE[jobId] -- (Level 13) an inside job's step's litter
		if host then
			eq(Jobs[jobId], nil, `{jobId}: a step of {host}, no job of its own`)
		else
			eq(Jobs[jobId] ~= nil and Jobs[jobId].like, "GroundsCleanup", `{jobId}'s litter place is for cleanups`)
		end
		eq(#owners(host or jobId), 1, `{jobId}: one customer`)
		for _, place in places do
			eq(host ~= nil or place.minSeconds == Jobs[jobId].minSeconds, true, `{jobId}: its place's minimum is the job's`)
			for _, a in place.areas do
				-- World's rule 2: the lots are the stalls and walkways, never the Loop (x < -572)
				eq(a.x0 >= -572 and a.x0 < a.x1 and a.z0 < a.z1, true, `{jobId}: off the Loop`)
			end
		end
	end
	for jobId, place in Windows.BY_JOB do
		local host = STEP_PLACE[jobId] -- (combined jobs) a neighbouring job's steps' glass
		if host then
			eq(Jobs[jobId], nil, `{jobId}: a step of {host} now, no job of its own`)
		else
			eq(Jobs[jobId] ~= nil and Jobs[jobId].like, "WindowCleaning", `{jobId}'s glass is for windows`)
		end
		eq(#owners(host or jobId), 1, `{jobId}: one customer`)
		eq(Windows.buildingFor(jobId, "nowhere"), place.building, `{jobId}: its own building`)
		eq(place.maxSpots >= Windows.MAX_SPOTS, true, `{jobId}: the whole building's glass at once`)
	end
	-- Junction's east face stands in the courier lane (the vehicle rule): left out
	eq(Windows.keptOut(Windows.BY_JOB.JunctionOfficeWindows, -224, -810), true, "the courier lane is kept out")
	eq(Windows.keptOut(Windows.BY_JOB.JunctionOfficeWindows, -240, -797), false, "the south face is in")
	-- (2026-12-24) Town Hall's east pane is stood at only in the boxwood bed: left out, wherever in
	-- the bed (2.5 to 5 studs from the glass at z -470.5) or either side of its middle (x -105.5)
	local townHall = Windows.BY_JOB.TownHallWindows
	for _, at in { { -105.5, -468 }, { -106.7, -467 }, { -104.3, -466 }, { -105.5, -465.5 } } do
		eq(
			Windows.keptOut(townHall, at[1], at[2]),
			true,
			`Town Hall's east pane, stood at {at[1]}, {at[2]}: out`
		)
	end
	-- the portico's panes and the next window west (x -114.5) stay
	for _, x in { -152.5, -142.5, -132.5, -114.5 } do
		eq(Windows.keptOut(townHall, x, -468), false, `Town Hall, stood at {x}: in`)
	end
	-- Shared grounds: one lock where the work is on the same paving
	local function washGround(jobId: string): string
		local npc = NPCs[owners(jobId)[1]]
		return Leaves.jobProperty(jobId, npc.address, Leaves.WASH_BY_JOB[jobId] or Leaves.BY_JOB[jobId])
	end
	eq(washGround("SawyerCarParkWashNorth"), "Sawyer Lumber car park", "the car park's north half")
	eq(washGround("SawyerCarParkWashSouth"), "Sawyer Lumber car park", "and its south half: one ground")
	eq(Grounds.BY_JOB.SawyerCarParkCleanup[1].name, "Sawyer Lumber car park", "the car park's litter too")
	eq(washGround("TownHallPorticoWash"), washGround("TownHallForecourtLeaves"), "the forecourt's wash and leaves")
	eq(Windows.BY_JOB.ProduceWindows.ground, washGround("ProduceForecourtWash"), "Produce's glass: the forecourt")
	eq(
		Windows.BY_JOB.JunctionOfficeWindows.ground,
		washGround("JunctionForecourtLeaves"),
		"Junction's glass: the forecourt"
	)
	-- Each litter place is its own work area, apart from the car park's shared one and the closed
	-- areas T&L never closes together (Config/WorkBarriers): Junction's, the truck parking's halves
	local together =
		{ ["Junction Freight & Parcel truck ground"] = 1, ["Westbridge Travel Center truck parking"] = 1 }
	local names = {}
	for _, places in Grounds.PLACES do
		for _, place in places do
			names[place.name] = true
		end
	end
	for jobId, places in Grounds.BY_JOB do
		for _, place in places do
			if together[place.name] and names[place.name] then
				together[place.name] += 1
				continue
			end
			eq(names[place.name], nil, `{jobId}: {place.name} is its own`)
			names[place.name] = true
		end
	end
	-- The code: the builders read the job's own glass and litter first, the address's otherwise
	local fs = require("@lune/fs")
	local js = fs.readFile("src/server/Services/JobService.luau")
	eq(
		js:find("local places, own = Grounds.placesFor(jobId, npc.address)", 1, true) ~= nil,
		true,
		"litter: the job's own place first"
	)
	eq(js:find("Grounds.PLACES[", 1, true), nil, "nothing else reads the litter places by address")
	eq(
		js:find("(Windows.buildingFor(jobId, address))", 1, true) ~= nil,
		true,
		"windows: the job's own building first"
	)
	eq(
		js:find("property = if own then own.ground else npc.address,", 1, true) ~= nil,
		true,
		"windows: today's lock otherwise"
	)
	eq(js:find("site.maxSpots or Windows.MAX_SPOTS", 1, true) ~= nil, true, "windows: the job's own spot limit")
end)
test("Level 11's ready ten: own areas and locks, shared grounds, measured and priced (2026-12-23)", function()
	-- (Julie 2026-12-23: "i want to finish all level 11 jobs today marking level 11 completed")
	-- Checkpoint 3 from Executive Development's Motor Row areas (c4a7960), Sawyer's #10 (decision
	-- 3) and decision 8's two window jobs
	local WorkSites = require("../src/shared/Config/WorkSites")
	-- (Combined jobs, 2026-12-23) the other five (#23 A, #23 B, #26, #27 and Town Hall's windows)
	-- are steps of a neighbouring job now, worked at their own places (their test)
	local TEN = {
		TravelCenterShopSweep = { npc = "Dawson", like = "FloorSweeping", own = Floors.BY_JOB },
		TravelCenterWindows = { npc = "Dawson", like = "WindowCleaning", own = Windows.BY_JOB },
		TravelCenterLawn = { npc = "Dawson", like = "GroundsMowing" },
		SpaWindows = { npc = "Delgado", like = "WindowCleaning", own = Windows.BY_JOB },
		SawyerStoreSweep = { npc = "Sawyer", like = "FloorSweeping", own = Floors.BY_JOB },
	}
	local function owners(jobId: string): { string }
		local out = {}
		for id, npc in NPCs do
			if type(npc) == "table" and npc.id == id and table.find(npc.jobs, jobId) then
				table.insert(out, id)
			end
		end
		return out
	end
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end
	-- (2026-12-23) all five measured in Studio at 70 s or more (the three combined ones measured whole)
	local MEASURED = {
		TravelCenterWindows = true,
		TravelCenterLawn = true,
		SawyerStoreSweep = true,
		SpaWindows = true,
		TravelCenterShopSweep = true,
	}
	local lawn
	for _, site in WorkSites.LIST do
		if site.jobId == "TravelCenterLawn" then
			lawn = site
		end
	end
	local n = 0
	for jobId, want in TEN do
		n += 1
		local job = Jobs[jobId]
		eq(job ~= nil and job.like, want.like, `{jobId} works like {want.like}`)
		eq(job.unlockLevel, 11, `{jobId}: Level 11`)
		eq(MEASURED[jobId], true, `{jobId}: measured at 70 s or more`)
		eq(job.pending, nil, `{jobId}: measured and priced, offered`)
		eq(table.concat(owners(jobId), ","), want.npc, `{jobId}: only {want.npc} wants it`)
		eq(if want.own then want.own[jobId] ~= nil else lawn ~= nil, true, `{jobId} has its own area`)
		-- priced by the framework at its estimate, to the nearest 15 s, until it's measured
		local s = job.estimatedSeconds
		eq(s % 15, 0, `{jobId}: {s} s, to the nearest 15 s`)
		eq(job.minSeconds < s, true, `{jobId}: its minimum is under its time`)
		eq(job.pay, r5(125 * s / 60), `{jobId}: pay by the framework`)
		local m = if #job.steps >= 2 then 1.1 else 1
		eq(job.xp, r5(70 * (s + 25) / 60 * m), `{jobId}: XP by the framework`)
		eq(job.work ~= Jobs[want.like].work, true, `{jobId}: the call names its area ("{job.work}")`)
		eq(MessageTexts.FAMILY[jobId], MessageTexts.FAMILY[want.like], `{jobId}: {want.like}'s thank-you`)
		local npc = NPCs[want.npc]
		eq(npc.needs[jobId] ~= nil and #npc.needs[jobId] > 0, true, `{want.npc} says what {jobId} they need`)
		for _, item in Items.LIST do
			if table.find(item.jobs, want.like) then
				eq(table.find(item.jobs, jobId) ~= nil, true, `{item.id} helps {jobId} as it helps {want.like}`)
			end
		end
		for i, step in job.steps do
			for _, other in Jobs[want.like].steps do
				eq(step ~= other, true, `{jobId} step {i}: its own copy`)
			end
		end
	end
	eq(n, 5, "the five left of the ten")
	-- Each floor's keep-outs are on its floor, and some of the floor is left to sweep
	for _, jobId in { "TravelCenterShopSweep", "SpaBaySweep", "SawyerStoreSweep" } do
		local place = Floors.BY_JOB[jobId]
		for _, box in place.keepOut do
			local on = false
			for _, a in place.areas do
				on = on or (box.x0 < a.x1 and box.x1 > a.x0 and box.z0 < a.z1 and box.z1 > a.z0)
			end
			eq(on, true, `{jobId}: its keep-out at x {box.x0} is on its floor`)
		end
	end
	eq(Floors.BY_JOB.SpaBaySweep.y, 0.25, "the bays' floor is 0.25, below the reception's step")
	-- Sawyer's #10: the warehouse and the showroom, the pickup cage kept out
	eq(#Floors.BY_JOB.SawyerStoreSweep.areas, 2, "Sawyer: the warehouse and the showroom")
	eq(Floors.BY_JOB.SawyerStoreSweep.keepOut[1].z0, -846, "Sawyer: the pickup cage kept out")
	-- Each leaf area's piles are on it ((combined jobs) each a step of a neighbouring job now)
	for _, jobId in { "TravelCenterCornerLeaves", "TravelCenterWalkLeaves", "SpaBirchLeaves" } do
		local place = Leaves.BY_JOB[jobId]
		eq(STEP_PLACE[jobId] ~= nil, true, `{jobId}: a neighbouring job's step is worked there`)
		for _, pile in place.piles do
			local on = false
			for _, a in place.areas do
				on = on or (math.abs(pile[1] - a.x) <= a.w / 2 and math.abs(pile[2] - a.z) <= a.d / 2)
			end
			eq(on, true, `{jobId}: its pile at {pile[1]}, {pile[2]} is on it`)
		end
	end
	-- The corner lawn: its mowing and its leaves are one ground, kept south of z -514 (the cars
	-- leaving east), inside the Travel Center's lot (x 364..567, z -749..-456)
	eq(Leaves.BY_JOB.TravelCenterCornerLeaves.ground, lawn.property, "the corner lawn: one lock")
	for _, a in lawn.areas do
		eq(a.z0 >= -514 and a.z1 <= -456 and a.x0 >= 364 and a.x1 <= 567, true, `the lawn at x {a.x0}: on the lot`)
	end
	for _, a in Leaves.BY_JOB.TravelCenterCornerLeaves.areas do
		eq(a.z - a.d / 2 >= -514, true, `the corner leaves at z {a.z}: south of the exit`)
	end
	-- Town Hall's glass is stood on the forecourt, its leaves' and its wash's ground
	eq(
		Windows.BY_JOB.TownHallWindows.ground,
		Leaves.BY_JOB.TownHallForecourtLeaves.ground,
		"Town Hall's glass: the forecourt"
	)
	eq(Windows.BY_JOB.TownHallWindows.building[3], "TownHall", "Town Hall's own model")
	eq(Windows.BY_JOB.SpaWindows.building[3], "AutoSpa", "the Spa's own model")
	eq(Windows.BY_JOB.TravelCenterWindows.building[4], "Store", "the Travel Center's store")
end)
test("Combined jobs: a short neighbour as a step at its own place, one lock, measured whole", function()
	-- (Executive Development, 2026-12-23: "combine them, not price them short"; Julie, "yes use the
	-- plan") each job, the place its added steps are worked at, which steps those are, its time
	-- measured whole in Studio (2026-12-23, 60 fps, arrival to the reward) and what's priced
	local WorkSites = require("../src/shared/Config/WorkSites")
	local COMBINED = {
		TravelCenterLawn = {
			place = "TravelCenterCornerLeaves",
			steps = { 1 },
			measured = 113.6,
			s = 120,
		},
		-- the store and lounge, then the drivers' walk out of the drivers' door
		TravelCenterShopSweep = {
			place = "TravelCenterWalkLeaves",
			steps = { 2 },
			measured = 77.1,
			s = 75,
		},
		-- the birch bed, then the bays' wash
		SpaVacuumBayWash = { place = "SpaBirchLeaves", steps = { 1 }, measured = 114.0, s = 120 },
		-- the glass, then into the bays by the staff room's side door (100 studs on the path)
		SpaWindows = { place = "SpaBaySweep", steps = { 3 }, measured = 111.7, s = 105 },
		-- (2026-12-24, 2 panes) the median of 73.6, 74.0, 81.1, 82.3 and 85.2 s
		TownHallPorticoWash = { place = "TownHallWindows", steps = { 2, 3 }, measured = 81.1, s = 75 },
	}
	-- a step's tool: the kind of place it's worked at (JobService's FROM_KIND)
	local KIND =
		{ Blower = Leaves.BY_JOB, Broom = Floors.BY_JOB, Washer = Windows.BY_JOB, Squeegee = Windows.BY_JOB }
	local BASE = {
		Blower = "LeafBlowing",
		Broom = "FloorSweeping",
		Washer = "WindowCleaning",
		Squeegee = "WindowCleaning",
	}
	local function owner(jobId: string): any
		for id, npc in NPCs do
			if type(npc) == "table" and npc.id == id and table.find(npc.jobs, jobId) then
				return npc
			end
		end
		return nil
	end
	-- the work areas (locks) a job's own places hold
	local function groundsOf(jobId: string, address: string): { string }
		local out = {}
		if Leaves.BY_JOB[jobId] then
			table.insert(out, Leaves.jobProperty(jobId, address, Leaves.BY_JOB[jobId]))
		end
		if Leaves.WASH_BY_JOB[jobId] then
			table.insert(out, Leaves.jobProperty(jobId, address, Leaves.WASH_BY_JOB[jobId]))
		end
		if Floors.BY_JOB[jobId] then
			table.insert(out, Floors.jobProperty(jobId, address, Floors.BY_JOB[jobId]))
		end
		if Windows.BY_JOB[jobId] then
			table.insert(out, Windows.BY_JOB[jobId].ground)
		end
		for _, place in Grounds.BY_JOB[jobId] or {} do
			table.insert(out, place.name)
		end
		for _, site in WorkSites.LIST do
			if site.jobId == jobId then
				table.insert(out, site.property or site.address)
			end
		end
		return out
	end
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end
	local n = 0
	for jobId, want in COMBINED do
		n += 1
		local job, npc = Jobs[jobId], owner(jobId)
		eq(job ~= nil and npc ~= nil, true, `{jobId}: a customer's job`)
		eq(
			job.unlockLevel == 11 and job.pending == nil,
			true,
			`{jobId}: Level 11, measured whole and offered`
		)
		-- priced by the framework at its measured time, to the nearest 15 s
		local s = job.estimatedSeconds
		eq(s, want.s, `{jobId}: {want.s} s`)
		eq(math.abs(want.measured - s) <= 7.5, true, `{jobId}: its measured {want.measured} s rounds to {s}`)
		eq(s >= 70 and s <= 300, true, `{jobId}: within the framework's 70 s to 5 minutes`)
		eq(job.minSeconds < s, true, `{jobId}: its minimum is under its time`)
		eq(job.pay, r5(125 * s / 60), `{jobId}: pay by the framework`)
		eq(job.xp, r5(70 * (s + 25) / 60 * 1.1), `{jobId}: XP by the framework (two steps: +10%)`)
		local main = 0
		for skill, amount in job.skills do
			main += if skill == "CustomerService" then 0 else amount
		end
		eq(
			main == r5(50 * s / 60) and job.skills.CustomerService == 10,
			true,
			`{jobId}: its skills for its time`
		)
		-- the added steps: worked at the place, which has no job of its own
		eq(
			Jobs[want.place] == nil and MessageTexts.FAMILY[want.place] == nil,
			true,
			`{want.place}: no job of its own`
		)
		eq(STEP_PLACE[want.place], jobId, `{want.place}: {jobId}'s step`)
		local tools = {}
		for i, step in job.steps do
			local added = table.find(want.steps, i) ~= nil
			eq(
				step.from,
				if added then want.place else nil,
				`{jobId} step {i}: {if added then want.place else "its own site"}`
			)
			if added then
				eq(
					KIND[step.tool] and KIND[step.tool][want.place] ~= nil,
					true,
					`{jobId} step {i}: a {step.tool} place`
				)
				tools[BASE[step.tool]] = true
			end
			if step.sameSpotsAs then
				local same = job.steps[step.sameSpotsAs]
				eq(
					step.sameSpotsAs < i and same.from == step.from,
					true,
					`{jobId} step {i}: an earlier step's spots`
				)
			end
		end
		-- the job's tools cover its added steps
		local slots = {}
		for slot in Items.forJob(jobId) do
			slots[slot] = true
		end
		for base in tools do
			for slot in Items.forJob(base) do
				eq(slots[slot], true, `{jobId}: {base}'s {slot}`)
			end
		end
		-- one lock: the place's work area is the job's own, or one no other job holds
		local place = KIND[job.steps[want.steps[1]].tool][want.place]
		local ground = if place.y and place.areas[1].x0
			then Floors.jobProperty(want.place, npc.address, place)
			elseif place.building then place.ground
			else Leaves.jobProperty(want.place, npc.address, place)
		local own = table.find(groundsOf(jobId, npc.address), ground) ~= nil
		if not own then
			for otherId, other in NPCs do
				if type(other) == "table" and other.id == otherId then
					for _, j in other.jobs do
						-- (Level 13) but for the job that takes this one's place, which holds it too
						eq(
							Jobs[jobId].outgrownBy ~= j and table.find(groundsOf(j, other.address), ground),
							if Jobs[jobId].outgrownBy == j then false else nil,
							`{want.place}'s {ground}: not {j}'s`
						)
					end
				end
			end
		end
	end
	eq(n, 5, "five combined")
	-- the corner lawn and the portico wash share their places' grounds; the walk, the birch bed and
	-- the bays are their own
	eq(
		Leaves.BY_JOB.TravelCenterCornerLeaves.ground,
		"Westbridge Travel Center corner lawn",
		"the corner lawn"
	)
	eq(Windows.BY_JOB.TownHallWindows.ground, Leaves.WASH_BY_JOB.TownHallPorticoWash.ground, "the forecourt")
	-- the server lays a step's spots out at its place, blows its leaves to that place's piles and
	-- leaves the bags there; the job holds only its own site
	local js = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	for _, needle in
		{
			"local at = stepSite(job, s) or site",
			"positions = layoutYardSpots(at, step)",
			"positions, faces = layoutWindowSpots(at, step)",
			"piles = pilesOf(job),",
			"bagLeaves(pilesOf(job))",
			"local site = stepSite(job, job.step)",
			"else FROM_KIND[step.tool]",
			"if place and kind == base and not seen[place] then",
		}
	do
		eq(js:find(needle, 1, true) ~= nil, true, `JobService: {needle}`)
	end
end)
-- (2026-12-24, docs/gameplay/LEVEL_12_COMBINED_JOBS_PLAN.md) Level 12's eight new jobs, each with who
-- calls about it, its time in Studio to the nearest 15 s and its thank-you family; and the deliveries
-- that move up for them.
local LEVEL_12_MOVES = {
	KitchenSupply = true,
	LinenDelivery = true,
	GarmentCollection = true,
	ParcelRound = true,
	ProduceRound = true,
	HartwellRestock = true,
}
local EIGHT = {
	StarLaundrySweep = { npc = "Chen", s = 90, family = "Sweeping" }, -- 91.7 s
	BrightwaterSweep = { npc = "Vasquez", s = 75, family = "Sweeping" }, -- 71.2 and 71.6 s
	LakesideSweep = { npc = "Parker", s = 75, family = "Sweeping" }, -- 78.4 s
	CopperSpoonSweep = { npc = "Moretti", s = 75, family = "Sweeping" }, -- 80.2 s
	WillowYardOne = { npc = "Chen", s = 90, family = "Garden" }, -- 82.8 s
	WillowYardTwo = { npc = "Vasquez", s = 75, family = "Garden" }, -- 72.9 s
	TruckStopCleaning = { npc = "Dawson", s = 90, family = "Restrooms" }, -- 89.0 s
	CarTrunkOrders = { npc = "Ortiz", s = 75, family = "Orders" }, -- 73.0 s
}
test("Level 12's eight new jobs: on, each priced by the framework", function()
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end
	local on = 0
	for jobId, want in EIGHT do
		local job = Jobs[jobId]
		eq(job ~= nil and job.unlockLevel, 12, `{jobId}: Level 12`)
		on += if job.pending then 0 else 1
		local owners = {}
		for id, npc in NPCs do
			if type(npc) == "table" and npc.id == id and table.find(npc.jobs, jobId) then
				table.insert(owners, id)
			end
		end
		eq(table.concat(owners, ","), want.npc, `{jobId}: only {want.npc} wants it`)
		local needs = NPCs[want.npc].needs[jobId]
		eq(needs ~= nil and #needs > 0, true, `{want.npc} says what {jobId} they need`)
		eq(MessageTexts.FAMILY[jobId], want.family, `{jobId}: its thank-you`)
		eq(MessageTexts.THANKS[want.family] ~= nil, true, `{want.family}: thank-yous`)
		local s = job.estimatedSeconds
		eq(s, want.s, `{jobId}: {want.s} s`)
		eq(s >= 70 and s <= 300 and s % 15 == 0, true, `{jobId}: 70 s to 5 min, to the nearest 15 s`)
		local work = require("../tools/economy/real-times")[jobId].work
		eq(math.floor(work / 15 + 0.5) * 15, s, `{jobId}: its time is the measured one, {work} s`)
		eq(job.minSeconds < s, true, `{jobId}: its minimum is under its time`)
		eq(job.pay, r5(125 * s / 60), `{jobId}: pay by the framework`)
		eq(job.xp, r5(70 * (s + 25) / 60 * 1.1), `{jobId}: XP by the framework, one factor`)
		local main = 0
		for skill, amount in job.skills do
			main += if skill == "CustomerService" then 0 else amount
		end
		eq(main, r5(50 * s / 60), `{jobId}: its skills by the framework`)
		eq(job.skills.CustomerService, 10, `{jobId}: Customer Service 10`)
		eq(Calls.isDelivery(job), false, `{jobId}: not a delivery`)
	end
	-- the settled list is on exactly when they are
	eq(Calls.LEVEL_12_SETTLED, on > 0, "the older jobs change in the same save as the new ones")
	-- a job still being timed isn't announced in a level's news
	local Unlocks = require("../src/shared/Util/Unlocks")
	for _, e in Unlocks.build({ jobs = Jobs, npcs = NPCs }) do
		local id = string.match(e.key, "^Job:(.+)$")
		if id and Jobs[id].pending then
			eq(e.available, false, `{id}: no news before it rings`)
		end
	end
end)
test("Level 12's settled list (Julie, 2026-12-24): two stop, six deliveries open at Level 13, 64 left", function()
	eq(Jobs.TravelCenterShopSweep.outgrownBy, "TruckStopCleaning", "the store sweep stops for the truck stop")
	eq(Jobs.ProduceLotCleanup.outgrownBy, "CarTrunkOrders", "the west lot stops for the trunk orders")
	local n = 0
	for jobId, level in Calls.MOVED_UP do
		n += 1
		eq(level, 13, `{jobId}: Level 13`)
		eq(Calls.isDelivery(Jobs[jobId]), true, `{jobId}: a delivery`)
		eq(Jobs[jobId].unlockLevel, if Calls.LEVEL_12_SETTLED then 13 else 12, `{jobId}: Level 12 until then`)
		eq(LEVEL_12_MOVES[jobId], true, `{jobId}: one of the six`)
	end
	eq(n, 6, "six deliveries")
	-- what can ring at Level 12: today, and once the eight and the list are on
	local function count(settled: boolean): (number, number, { [string]: number })
		local open = {}
		local who = {}
		for npcId, npc in NPCs do
			if type(npc) ~= "table" or npc.id ~= npcId then
				continue
			end
			local calls, starterOk = Districts.calls(npc.district, 12)
			for _, jobId in npc.jobs do
				local job = Jobs[jobId]
				local starter = starterOk and job.starter == true
				local new = EIGHT[jobId] ~= nil
				local moves = Calls.MOVED_UP[jobId] -- Level 12 before, Level 13 after
				local level = if not moves then job.unlockLevel elseif settled then moves else 12
				if
					calls
					and (12 >= npc.levelRequired or starter)
					and (if new then settled else true)
					and level <= 12
					and Calls.inWindow(Calls.offerLevel(level, npc.levelRequired, starter), 12)
					and not Calls.retired(jobId, 12)
				then
					open[jobId] = npcId
				end
			end
		end
		local jobs, deliveries = 0, 0
		for jobId, npcId in open do
			local bigger = Jobs[jobId].outgrownBy
			if not (bigger and open[bigger]) then
				jobs += 1
				deliveries += if Calls.isDelivery(Jobs[jobId]) then 1 else 0
				who[npcId] = (who[npcId] or 0) + 1
			end
		end
		return jobs, deliveries, who
	end
	local now, nowDeliveries, nowWho = count(false)
	eq(now, 64, "64 today")
	eq(nowDeliveries, 16, "16 of them deliveries")
	local after, deliveries, who = count(true)
	eq(after, 64, "64 with the new eight")
	eq(deliveries, 10, "10 of them deliveries")
	for npcId in nowWho do
		eq((who[npcId] or 0) > 0, true, `{npcId} still has a job`)
	end
	for npcId, jobs in { Becker = 7, Bennett = 5, Chen = 3, Dawson = 5, Delgado = 4, Hayes = 8, Moretti = 3, Ortiz = 6, Parker = 3, Sawyer = 6, Vasquez = 3 } do
		eq(who[npcId], jobs, `{npcId}: {jobs} jobs`)
	end
	-- the news card at Level 12 never points to a level that isn't open
	local us = require("@lune/fs").readFile("src/server/Services/UnlockService.luau")
	eq(us:find("if nextLevel and nextLevel > Levels.MAX_LEVEL then", 1, true) ~= nil, true, "no Level 13 yet")
end)
test("Level 12's inside jobs: each building's own floor, then its windows from outside", function()
	local grounds = {}
	for jobId, building in
		{
			StarLaundrySweep = { "StarLaundry", "StarLaundryWindows" },
			BrightwaterSweep = { "BrightwaterLinen", "BrightwaterWindows" },
			LakesideSweep = { "LakesideEventRentals", "LakesideWindows" },
			CopperSpoonSweep = { "CopperSpoon", "CopperSpoonWindows" },
		}
	do
		local job = Jobs[jobId]
		local npc = NPCs[EIGHT[jobId].npc]
		eq(job.like, "FloorSweeping", `{jobId}: found as a floor sweep`)
		eq(#job.steps, 3, `{jobId}: the sweep, the wash, the squeegee`)
		eq(job.steps[1].from, nil, `{jobId}: its own floor first`)
		eq(job.steps[2].from == building[2] and job.steps[3].from == building[2], true, `{jobId}: its windows`)
		eq(job.steps[3].sameSpotsAs, 2, `{jobId}: the squeegee dries what was washed`)
		eq(STEP_PLACE[building[2]], jobId, `{building[2]}: only its step`)
		local place, own = Floors.placeFor(jobId, npc.address)
		eq(own and place ~= nil, true, `{jobId}: its own floor`)
		for _, box in (place :: any).keepOut do
			local on = false
			for _, a in (place :: any).areas do
				on = on or (box.x0 < a.x1 and box.x1 > a.x0 and box.z0 < a.z1 and box.z1 > a.z0)
			end
			eq(on, true, `{jobId}: its keep-out at x {box.x0} is on its floor`)
		end
		local glass = Windows.BY_JOB[building[2]]
		eq(glass.building[3], building[1], `{jobId}: its own building's glass`)
		eq(grounds[glass.ground], nil, `{glass.ground}: one job's`)
		grounds[glass.ground] = jobId
		-- the tools that help today's sweeps and window jobs help it
		local slots = {}
		for slot in Items.forJob(jobId) do
			slots[slot] = true
		end
		for _, base in { "FloorSweeping", "WindowCleaning" } do
			for slot in Items.forJob(base) do
				eq(slots[slot], true, `{jobId}: {base}'s {slot}`)
			end
		end
	end
	-- (2026-12-24) glass is wiped from the ground at any height the pole reaches, by the screen's
	-- rule and the server's, also in a job inside a building: The Copper Spoon's top row, 8.4 over
	-- the ground, was refused for ever
	eq(Windows.inPole(8.4) and Windows.inPole(Windows.POLE), true, "the top of a tall window")
	eq(Windows.inPole(Windows.POLE + 3) or Windows.inPole(-3), false, "never the next storey's or the cellar's")
	local wc = require("@lune/fs").readFile("src/client/Controllers/WorkController.luau")
	eq(wc:find(`below, above = 0, {Windows.POLE} -- from the feet up`, 1, true) ~= nil, true, "the screen's reach")
	-- from inside, glass on the far side of its wall counts as far, so the guide leads out to it
	local js = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	eq(js:find("then Windows.inPole(spot.Y - (root.Position.Y - 3))", 1, true) ~= nil, true, "the server's reach")
	-- Brightwater's floor goes on to the van door and along the docks, round the staged lanes
	local hall = Floors.BY_JOB.BrightwaterSweep.areas
	eq(Floors.within(hall, -318, -580) and Floors.within(hall, -333.5, -590), true, "Brightwater: the van door, the docks")
	eq(Floors.within(hall, -326, -590) or Floors.within(hall, -326, -603), false, "Brightwater: no staged lane")
	eq(js:find("if glass and job.normals[i] and (at - spot):Dot(job.normals[i]) <= 0 then", 1, true) ~= nil, true, "the guide")
end)
test("Level 12's yard jobs: the customer's home, its own lawn, then its front beds", function()
	local WorkSites = require("../src/shared/Config/WorkSites")
	for jobId, want in
		{
			WillowYardOne = { home = "1 Willow Crescent", beds = "WillowBedsOne" },
			WillowYardTwo = { home = "2 Willow Crescent", beds = "WillowBedsTwo" },
		}
	do
		local job = Jobs[jobId]
		local npc = NPCs[EIGHT[jobId].npc]
		eq(job.place, `{want.home}, Westbridge`, `{jobId}: the call names the house`)
		eq(#job.steps, 1 + #Jobs.GroundsGardening.steps, `{jobId}: the mowing, then the beds`)
		eq(job.steps[1].kind == "Grass" and job.steps[1].from == nil, true, `{jobId}: the front lawn first`)
		for s = 2, #job.steps do
			eq(job.steps[s].from, want.beds, `{jobId} step {s}: at the beds`)
			local same = Jobs.GroundsGardening.steps[s - 1].sameSpotsAs
			eq(job.steps[s].sameSpotsAs, if same then same + 1 else nil, `{jobId} step {s}: its own step's spots`)
		end
		local entry = nil
		for _, site in WorkSites.LIST do
			if site.jobId == jobId then
				eq(entry, nil, `{jobId}: one place`)
				entry = site
			end
		end
		eq(entry ~= nil and entry.address, npc.address, `{jobId}: {npc.displayName}'s`)
		eq(entry.home, want.home, `{jobId}: their home`)
		eq(entry.beds, want.beds, `{jobId}: its beds`)
		-- (2026-12-24) the beds are worked by hand, plant by plant; Maplewood's own beds are as they were
		for s = 1, #job.steps do
			eq(job.steps[s].pace ~= nil, s > 1, `{jobId} step {s}: by hand`)
		end
	end
	for _, step in Jobs.GroundsGardening.steps do
		eq(step.pace, nil, "Maplewood's gardening: unchanged")
	end
	eq(WorkSites.PINE_CLEAR, 4, "no mowing within 4 studs of a pine")
	local js = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	for _, needle in
		{
			"positions = onOwnLawn(at.lot, positions)", -- never a neighbour's lawn
			"p.CFrame:PointToObjectSpace(", -- arriving at a turned house
			"site.home or site.address", -- the job card's address
		}
	do
		eq(js:find(needle, 1, true) ~= nil, true, `JobService: {needle}`)
	end
end)
test("Truck Stop Cleaning: the restrooms' paper and grime, then today's store and lounge floor", function()
	local job = Jobs.TruckStopCleaning
	eq(#job.steps, 3, "three steps")
	local paper, scrub, sweep = job.steps[1], job.steps[2], job.steps[3]
	eq(paper.kind == "Trash" and paper.litter, "ToiletPaper", "1: toilet paper")
	eq(paper.threshold, 1, "every piece goes in the bag")
	eq(scrub.kind == "Scrub" and scrub.surface, "Fixture", "2: the toilets and sinks")
	eq(sweep.kind == "Dust" and sweep.from == nil, true, "3: the store and the lounge, its own floor")
	eq(paper.from == "TruckStopRestrooms" and scrub.from == paper.from, true, "both at the restrooms")
	eq(STEP_PLACE.TruckStopRestrooms, "TruckStopCleaning", "only this job's")
	local store, today = Floors.BY_JOB.TruckStopCleaning, Floors.BY_JOB.TravelCenterShopSweep
	eq(store.areas == today.areas and store.keepOut == today.keepOut, true, "the same floor as today's sweep")
	eq(store.ground ~= nil and store.ground == today.ground, true, "never both at once")
	eq(today.sign, nil, "the sign is only the truck stop's")
	-- the sign stands in the store, on no dust and out of the doors to the restrooms
	local sign = store.sign
	eq(Floors.within(store.areas, sign[1], sign[2]), true, "the sign: in the store")
	eq(sign[1] > 541 and sign[1] < 550, true, "between the two restroom doors")
	-- the restrooms: on the floor's height, the fixtures the builder puts there
	local rooms = Floors.BY_JOB.TruckStopRestrooms
	eq(rooms.y, today.y, "one floor")
	local fs = require("@lune/fs")
	local builder = fs.readFile("tools/westbridge-build/TravelCenter.luau")
	eq(table.concat(rooms.fixtures.under, "."), "Westbridge.MotorRow.TravelCenter.Interior.Washrooms", "where they are")
	for name in rooms.fixtures.names do
		eq(builder:find(`EK.prop(rm, "{name}"`, 1, true) ~= nil, true, `{name}: in the restrooms`)
	end
	-- only the two restrooms': the shower rooms behind them have a toilet and a sink each
	local counted = 0
	for name in rooms.fixtures.rooms do
		counted += 1
		eq(builder:find(`wr.{name}`, 1, true) ~= nil, true, `{name}: a room there`)
		eq(name:find("Shower", 1, true), nil, `{name}: not a shower room`)
	end
	eq(counted, 2, "two restrooms")
	for _, box in rooms.keepOut do
		local on = false
		for _, a in rooms.areas do
			on = on or (box.x0 < a.x1 and box.x1 > a.x0 and box.z0 < a.z1 and box.z1 > a.z0)
		end
		eq(on, true, `the restrooms: the keep-out at x {box.x0} is on their floor`)
	end
	-- the screens keep the grime on the fixtures and draw it
	local wc = fs.readFile("src/client/Controllers/WorkController.luau")
	eq(wc:find('or step.surface == "Fixture"', 1, true) ~= nil, true, "grime stays where it is")
	eq(wc:find('kind == "Scrub"', 1, true) ~= nil and wc:find("Scrub = true,", 1, true) ~= nil, true, "drawn from the start")
	-- nothing Julie hasn't approved is in it
	for _, path in { "src/server/Services/JobService.luau", "src/client/Controllers/WorkController.luau" } do
		local src = string.lower(fs.readFile(path))
		for _, word in { "stink", "plunger", "out of order", "poop" } do
			eq(src:find(word, 1, true), nil, `{path}: no {word}`)
		end
	end
end)
test("Car-Trunk Orders: the counter and the cars take turns, on foot, one box at a time", function()
	local WorkSites = require("../src/shared/Config/WorkSites")
	local JobCard = require("../src/shared/Util/JobCard")
	local job, orders = Jobs.CarTrunkOrders, WorkSites.TRUNK_ORDERS
	eq(#job.steps, 1, "one step")
	local step = job.steps[1]
	eq(step.orders and step.inOrder and step.surface == "Route", true, "stops in order, counted as orders")
	eq(step.route ~= "Delivery", true, "not a delivery")
	eq(#orders.cars, 5, "five cars")
	-- (2026-12-24) three of the orders are two boxes: five trips measured 45 s, eight 73
	eq(#orders.trips == 8 and #orders.boxes == 8, true, "eight boxes, a trip each")
	eq(#step.stops, 16, "sixteen stops")
	-- (QA, 2026-12-24: the box for one car was taken at the next one's spot, 9.0 studs off against a
	-- reach of 9.2.) Wherever a player loads one car, the server refuses the box for any other.
	eq(type(step.slack), "number", "the step has its own room for lag")
	local furthest = step.reach + step.slack
	eq(furthest >= step.reach + 2, true, "and still some, for lag")
	for a, one in orders.cars do
		for b, two in orders.cars do
			local apart = math.sqrt((one.x - two.x) ^ 2 + (one.z - two.z) ^ 2)
			eq(a == b or apart - step.reach > furthest, true, `{two.name}'s box isn't taken at {one.name}`)
		end
		local toCounter = math.sqrt((one.x - orders.counter.x) ^ 2 + (one.z - orders.counter.z) ^ 2)
		eq(toCounter - step.reach > furthest, true, `nor picked up at {one.name}`)
	end
	local server = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	eq(server:find("tool.reach + tool.ahead + (step.slack or REACH_SLACK)", 1, true) ~= nil, true, "and the server asks it")
	local names, loads = {}, {}
	for _, car in orders.trips do
		loads[car] = (loads[car] or 0) + 1
	end
	for car = 1, 5 do
		eq(loads[car] == 1 or loads[car] == 2, true, `car {car}: one box or two`)
	end
	for a, one in orders.boxes do
		for b = 1, a - 1 do
			local two = orders.boxes[b]
			eq(math.abs(one[1] - two[1]) >= 1.6 or math.abs(one[2] - two[2]) >= 1, true, `boxes {b} and {a}: apart`)
		end
	end
	for k, stop in step.stops do
		if k % 2 == 1 then
			eq(stop, orders.counter, `stop {k}: the counter`)
			eq(stop.load, nil, "nothing's loaded there")
			eq(JobCard.order(k - 1, 16, stop.name):find(`Box {(k + 1) // 2} of 8`, 1, true), 1, `stop {k}: its box`)
			eq(JobCard.order(k - 1, 16, stop.name):find("Pick it up at the order counter", 1, true) ~= nil, true, "pick up")
		else
			names[stop.name] = (names[stop.name] or 0) + 1
			eq(JobCard.order(k - 1, 16, stop.name):find(`Load it into {stop.name}`, 1, true) ~= nil, true, "load")
			eq(math.abs(stop.load[1] - stop.x) > 1.5 and stop.load[3] == stop.z, true, `{stop.name}: its trunk`)
		end
	end
	-- the cars are the builder's: the same colours, kinds, places and trunk heights
	local builder = require("@lune/fs").readFile("tools/westbridge-build/Produce.luau")
	local tall = { sedan = 3.2, SUV = 3.4 }
	local n = 0
	for kind, colour, z in builder:gmatch('{ kind = "(%a+)", paint = "%a+", color = "(%a+)", z = (%-[%d%.]+) }') do
		n += 1
		local car = orders.cars[n]
		local kindName = if kind == "SUV" then "SUV" else "sedan"
		eq(car.name, `the {colour} {kindName}`, `car {n}: its name`)
		eq(car.z, tonumber(z), `car {n}: its place`)
		eq(car.load[2], tall[kindName], `car {n}: its trunk's height`)
	end
	eq(n, 5, "the builder's five")
	eq(builder:find("local LOAD_X = -554.2", 1, true) ~= nil and orders.cars[1].x == -554.2, true, "on the walkway")
	-- the accessible stall stays empty, and the West Lot Cleanup's guide leads clear of every car
	local lot = require("../src/shared/Config/Grounds").BY_JOB.ProduceLotCleanup[1].areas
	eq(#lot, 2, "the walkway and the stalls")
	eq((lot[1].x0 + lot[1].x1) / 2 == -554 and lot[1].y == 0.8, true, "to the walkway's middle")
	for _, car in orders.cars do
		eq(math.abs(car.z + 469.5) > 8, true, `{car.name}: not in the accessible stall`)
		eq(car.x, -554.2, `{car.name}: loaded from the walkway`)
	end
	for n, car in orders.cars do
		eq(names[car.name], loads[n], `{car.name}: its boxes`)
	end
	-- the tip: its own time for eight boxes, a little over the estimate
	local target = step.orderSeconds * #orders.trips
	eq(target >= job.estimatedSeconds and target <= job.estimatedSeconds * 1.5, true, "the full tip can be earned")
	-- on foot, with the box in hand only from the counter to the car
	local js = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	eq(js:find("step.stops ~= nil and not step.orders", 1, true) ~= nil, true, "never ridden")
	eq(js:find("elseif job.counts[1] % 2 == 1 then", 1, true) ~= nil, true, "a box after each counter stop")
	-- the stop is on the pickup counter's own floor, clear of Market Restock's order on the counter
	local site = nil
	for _, entry in WorkSites.LIST do
		site = if entry.jobId == "CarTrunkOrders" then entry else site
	end
	eq(site.at[1] == orders.counter.x and site.at[3] == orders.counter.z, true, "starts at the counter")
	for _, box in orders.boxes do
		eq(math.abs(box[1] - Groceries.ORDERS.MarketRestock.shelf[1]) > 4, true, "not where Market Restock's stands")
	end
end)
test("Level 12's six: measured in Studio and priced by the framework, offered at Level 12", function()
	-- (Julie's decision 6 and 2026-12-21; Executive Development 2026-12-22: "Build 1 to 6 now") each
	-- one's time in Studio (2026-12-22, game time at full speed, arrival to the reward; a round's
	-- ride along the guide's paths at the bike's speed, with each counter's hand-over), to the
	-- nearest 15 s, the framework's rule
	local MEASURED = {
		ProduceRound = 75, -- 77.0 s
		ParcelRound = 75, -- 68.3 s
		LinenRound = 75, -- 69.4 s
		CollectionRoute = 75, -- 69.3 s (Star Laundry's three bags handed over together)
		EventTearDown = 105, -- 100.0 s (40 chairs, then 5 tables, at Event Setup's pace)
		EventServing = 90, -- 85.1 s (the trays' ride 32 s, then the 20 plates set and cleared)
	}
	-- the main skill: 50 XP a minute of the job, as Level 12's other jobs; 10 of the other
	local MAIN = {
		ProduceRound = "Logistics",
		ParcelRound = "Logistics",
		LinenRound = "Logistics",
		CollectionRoute = "Logistics",
		EventTearDown = "PropertyMaintenance",
		EventServing = "CustomerService",
	}
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end
	local n = 0
	for jobId, s in MEASURED do
		n += 1
		local job = Jobs[jobId]
		eq(job ~= nil, true, `{jobId} is a job`)
		local level = if Calls.LEVEL_12_SETTLED then Calls.MOVED_UP[jobId] or 12 else 12
		eq(job.unlockLevel, level, `{jobId}: Level {level}`)
		eq(job.pending, nil, `{jobId}: priced by the framework, offered`)
		eq(job.estimatedSeconds, s, `{jobId}: its measured {s} s`)
		eq(s >= 70 and s <= 300, true, `{jobId}: {s} s is within the framework's 70 s to 5 minutes`)
		eq(job.minSeconds < s, true, `{jobId}: its minimum is under its time`)
		eq(job.pay, r5(125 * s / 60), `{jobId}: pay by the framework`)
		-- the factors: several steps or stops (a round's three packages), gear (the bike's cargo)
		local several = #job.steps >= 2 or (job.routeSizes ~= nil and job.routeSizes[1].packages >= 3)
		local gear = job.cargoRoute ~= nil or job.requiredItem ~= nil
		local m = 1 + 0.1 * ((if several then 1 else 0) + (if gear then 1 else 0))
		eq(job.xp, r5(70 * (s + 25) / 60 * m), `{jobId}: XP by the framework`)
		eq(job.skills[MAIN[jobId]], r5(50 * s / 60), `{jobId}: {MAIN[jobId]} for its time`)
		local other = if MAIN[jobId] == "CustomerService" then "Logistics" else "CustomerService"
		eq(job.skills[other], 10, `{jobId}: {other} 10`)
		local count = 0
		for _ in job.skills do
			count += 1
		end
		eq(count, 2, `{jobId}: two skills`)
		if job.cargoRoute then
			-- the route's own size is the job's (the phone's offer and the reward agree)
			local size = Deliveries.byId[jobId].sizes[1]
			eq(#Deliveries.byId[jobId].sizes, 1, `{jobId}: one size`)
			eq(size.pay, job.pay, `{jobId}: its size's pay`)
			eq(size.xp, job.xp, `{jobId}: its size's XP`)
			eq(size.estimatedSeconds, s, `{jobId}: its size's time`)
			eq(size.packages, 3, `{jobId}: three packages`)
		end
	end
	eq(n, 6, "Level 12's six")
	-- the guide (seen in Studio 2026-12-22): serving's ride leads to the stop, then its plates lead to
	-- the lawn's middle, never back to the kitchen door where the job starts
	local js = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	eq(
		js:find('and stepDef.surface == "Route"\n\t\t\tthen nextStop(job)', 1, true) ~= nil,
		true,
		"stops only on a ride"
	)
	eq(js:find("then site.layoutAt", 1, true) ~= nil, true, "then the lawn")
	eq(js:find("layoutAt = Vector3.new(x, layout.y, z)", 1, true) ~= nil, true, "the lawn's middle")
	-- (2026-12-23) the plates' marks show on the cocktail tables' tops, not on the grass under them:
	-- the client keeps a layout mark's own height (the tables don't collide, so the ground below is
	-- the lawn)
	local wc = require("@lune/fs").readFile("src/client/Controllers/WorkController.luau")
	local keeps = 'or step.surface == "Fence"\n\t\t\t\t\tor step.surface == "Layout"\n\t\t\t\tthen spot'
	eq(wc:find(keeps, 1, true) ~= nil, true, "a layout's marks keep their height")
	local WorkSites = require("../src/shared/Config/WorkSites")
	local serving
	for _, site in WorkSites.LIST do
		if site.jobId == "EventServing" then
			serving = site
		end
	end
	local plates = 0
	for _, mark in serving.layout.marks do
		if mark.item == "ServingPlate" then
			plates += 1
			eq(mark.y, WorkSites.COCKTAIL_TOP, "a plate's mark is on its table's top")
		end
	end
	eq(plates, 20, "serving's 20 plates")
end)
test("Level 12's nine: the added work, the boxes put away and the trips back", function()
	-- (Julie, 2026-12-21: "Yes, add work"; 2026-12-22: the five's added work approved, and the four
	-- keep their pay) each delivery's steps after the hand-over, in order: P = boxes put away, "to
	-- Pickup" = back with the empties, "to Drop" = the rest of the order to the same drop
	local PLAN = {
		MarketRestock = { 5, "Pickup", "Drop", 4 }, -- (Maple Market's nine places)
		DryGoodsRun = { 5, "Pickup", "Drop", 4 }, -- (5 + 4, to reach its 150)
		KitchenSupply = { 3, "Pickup", "Drop", 3 },
		CateringDrop = { 3, "Pickup", "Drop", 3, "Pickup" },
		HartwellRestock = { 4, "Pickup" },
		GarmentCollection = { 4, "Pickup" },
		LinenDelivery = { 4, "Pickup" },
		ShopParcels = { 3, "Pickup", "Drop", 3 },
	}
	local WorkSites = require("../src/shared/Config/WorkSites")
	for id, plan in PLAN do
		local def = Jobs[id]
		eq(#def.steps, 1 + #plan, `{id}: the hand-over, then {#plan} more`)
		eq(def.steps[1].route == "Delivery" and def.steps[1].kind == "Drop", true, `{id}: delivered first`)
		local boxes = 0
		for k, want in plan do
			local step = def.steps[k + 1]
			if type(want) == "number" then
				eq(
					step.putAway == want and step.kind == "Setup" and step.surface == "Layout",
					true,
					`{id} step {k + 1}: {want} put away`
				)
				eq(
					step.tool == "Hands" and step.threshold == 1 and step.smallMarks == true,
					true,
					`{id} step {k + 1}: by hand, every one`
				)
				eq(step.maxPerSecond > step.pace, true, `{id} step {k + 1}: paced, and the server allows it`)
				eq(step.reach, 3, `{id} step {k + 1}: reached from the floor beside its place`)
				boxes += want
			else
				eq(
					step.to == want
						and step.kind == "Drop"
						and step.surface == "Route"
						and step.inOrder == true,
					true,
					`{id} step {k + 1}: to the {want}`
				)
				eq(step.tool, def.steps[1].tool, `{id} step {k + 1}: carried as the order is`)
				eq(
					string.find(step.label, "{place}", 1, true) ~= nil,
					true,
					`{id} step {k + 1}: names where it goes`
				)
			end
		end
		-- every drop the order can go to has a place for every box
		for _, drop in Groceries.ORDERS[id].drops do
			local marks = Groceries.STORES[drop.name]
			eq(marks ~= nil and #marks >= boxes, true, `{id}: {boxes} places at {drop.name}`)
		end
	end
	-- the places at each business: apart, on its floor
	for name, marks in Groceries.STORES do
		for i, m in marks do
			for j = i + 1, #marks do
				local o = marks[j]
				eq(
					math.sqrt((m.x - o.x) ^ 2 + (m.z - o.z) ^ 2) >= 1.79,
					true,
					`{name}: places {i} and {j} apart`
				)
			end
		end
	end
	-- Maple Market's nine (the aisle end kept clear); the bandstand's on its two buffet tables, set
	-- out while the job is on
	eq(#Groceries.STORES["Maple Market's counter"], 9, "Maple Market: nine places")
	local props = Groceries.STORE_PROPS["the bandstand"]
	eq(#props, 2, "the bandstand: two buffet tables")
	for _, m in Groceries.STORES["the bandstand"] do
		local on = false
		for _, prop in props do
			-- each table 6 long along z and 2.5 across, 2.5 high
			on = on
				or (
					prop.asset == "EventBanquetTable"
					and math.abs(m.x - prop.x) < 1.25
					and math.abs(m.z - prop.z) <= 3
					and math.abs(m.y - (prop.y + 2.5)) < 0.01
				)
		end
		eq(on, true, `the bandstand's place at {m.z}: on a buffet table's top`)
	end
	-- (World, 2026-12-23) Star Laundry's four bags hang on its second garment rail, set out while the
	-- job is on: World's hang points (Hang1..Hang4, 1.8 apart on the rail's top at 8.15)
	local rail = Groceries.STORE_PROPS["Star Laundry's counter"]
	eq(#rail == 1 and rail[1].asset == "LaundryGarmentRail", true, "Star Laundry: the garment rail")
	local r = rail[1]
	eq(r.x == -267 and r.y == 0.8 and r.z == -505 and r.facing == 90, true, "on World's spot")
	local hangs = Groceries.STORES["Star Laundry's counter"]
	local bags = 0
	for _, step in Jobs.GarmentCollection.steps do
		bags += step.putAway or 0
	end
	eq(#hangs, bags, "a hang point for every bag")
	for k, m in hangs do
		local z = -507.7 + 1.8 * (k - 1)
		local at = m.x == -267 and m.y == 8.15 and math.abs(m.z - z) < 1e-6
		eq(m.hang == true and at, true, `hang point {k}`)
	end
	local js = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	local hung = js:find("if hang then 0.03 - half else half", 1, true) ~= nil
	eq(hung, true, "a bag on the rail hangs from its handles")
	local wc = require("@lune/fs").readFile("src/client/Controllers/WorkController.luau")
	local reach = wc:find("elseif step.putAway then\n\t\t\t\tbelow, above = 4, 8", 1, true) ~= nil
	eq(reach and 8.15 - 0.85 < 8, true, "the client reaches the rail's top from the floor")
	-- the four keep their approved pay; (Executive Development, 2026-12-23) their XP is the
	-- framework's for their measured times, 10% more for the added work's steps
	for _, id in { "MarketRestock", "DryGoodsRun", "ShopParcels" } do
		local t = Jobs[id].estimatedSeconds
		eq(Jobs[id].pay, 315, `{id}: $315, as approved`)
		local xp = math.floor(70 * (t + 25) / 60 * 1.1 / 5 + 0.5) * 5
		eq(Jobs[id].xp, xp, `{id}: the framework's XP for {t} s`)
	end
	eq(Jobs.DryGoodsRun.xp == 225 and Jobs.ShopParcels.xp == 225, true, "Dry Goods and Shop Parcels: 225 XP")
	-- (Executive Development, 2026-12-23) never both versions of one route: once the bigger Level 12
	-- job can ring for a player, its Level 11 version stops ringing for them
	-- (Julie, "yes use the plan", 2026-12-23) its first two, Fresh Produce Order and Kitchen
	-- Ingredients, are retired: their routes are Market Restock's and Kitchen Supply's alone
	eq(Jobs.ProduceOrder == nil and Jobs.KitchenIngredients == nil, true, "both retired")
	for id, job in Jobs do
		if type(job) == "table" and job.outgrownBy then
			local bigger = Jobs[job.outgrownBy]
			local later = bigger ~= nil and bigger.unlockLevel > job.unlockLevel
			eq(later, true, `{id}: its bigger version comes later`)
			eq(bigger and bigger.outgrownBy ~= id, true, `{id}: its bigger version isn't outgrown by it`)
		end
	end
	local produce = { outgrownBy = "MarketRestock" } -- a job Market Restock outgrows
	eq(Calls.outgrown(produce, { MarketRestock = true }, Jobs), true, "Market Restock rings: no Produce Order")
	eq(Calls.outgrown(produce, { KitchenSupply = true }, Jobs), false, "only its own bigger version counts")
	eq(Calls.outgrown(produce, {}, Jobs), false, "with no Market Restock, Produce Order rings")
	eq(Calls.outgrown(Jobs.MarketRestock, { MarketRestock = true }, Jobs), false, "the bigger job itself rings")
	-- (Level 13) a bigger version with a bigger one itself: the first doesn't come back when the middle
	-- one stops for the last
	local shop, stop = Jobs.TravelCenterShopSweep, Jobs.TruckStopCleaning
	eq(Calls.outgrown(shop, { TruckStopCleaning = true }, Jobs), true, "Level 12: the truck stop, no store sweep")
	eq(Calls.outgrown(shop, { TravelCenterInside = true }, Jobs), true, "Level 13: no store sweep")
	eq(Calls.outgrown(stop, { TravelCenterInside = true }, Jobs), true, "nor the truck stop")
	eq(Calls.outgrown(stop, { TruckStopCleaning = true }, Jobs), false, "with no later one, the truck stop rings")
	local css = require("@lune/fs").readFile("src/server/Services/CallService.luau")
	local leftOut = css:find("and not Calls.outgrown(job, open, Jobs)", 1, true) ~= nil
	eq(leftOut, true, "offersFor leaves an outgrown job out")
	leftOut = css:find("if Calls.outgrown(Jobs[jobId], out, Jobs) then", 1, true) ~= nil
	eq(leftOut, true, "so does callableJobs")
	eq(Jobs.MarketRestock.estimatedSeconds, 135, "Market Restock: its measured 135 s (nine places cap it)")
	-- (2026-12-23) the five at the framework's pay for their measured times: $125 a minute; XP 70 a
	-- minute counting 25 s for the call, 10% more for their steps; the main skill 50 a minute
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end
	local five = { "KitchenSupply", "CateringDrop", "HartwellRestock", "GarmentCollection", "LinenDelivery" }
	for _, id in five do
		local job = Jobs[id]
		local t = job.estimatedSeconds
		eq(job.pay, r5(125 * t / 60), `{id}: the framework's pay for {t} s`)
		eq(job.xp, r5(70 * (t + 25) / 60 * 1.1), `{id}: the framework's XP for {t} s`)
		local main = 0
		for _, amount in job.skills do
			main = math.max(main, amount)
		end
		eq(main, r5(50 * t / 60), `{id}: its main skill for {t} s`)
	end
	eq(
		Jobs.EventSetup.pay == 500 and Jobs.EventSetup.xp == 340,
		true,
		"Event Setup: $500 and 340 XP, as approved"
	)
	-- Event Setup's bigger event: a cloth on each banquet table's top; the tear-down and serving
	-- keep the four rows and the cocktail tables (their prices were measured on them)
	local layouts = {}
	for _, site in WorkSites.LIST do
		if site.layout then
			layouts[site.jobId] = site.layout
		end
	end
	local tables, cloths = {}, {}
	for _, mark in layouts.EventSetup.marks do
		if mark.step == 2 then
			eq(mark.item, "EventBanquetTableBare", "a bare banquet table first")
			tables[`{mark.x},{mark.z}`] = true
		elseif mark.step == 3 then
			eq(
				mark.item == "EventTableCloth" and math.abs((mark.y or 0) - 2.62) < 0.01,
				true,
				"the cloth's mark on the top"
			)
			cloths[`{mark.x},{mark.z}`] = true
		end
	end
	for at in cloths do
		eq(tables[at], true, `a cloth on the table at {at}`)
	end
	eq(Jobs.EventSetup.steps[3].label, "Dress the tables", "then the tables dressed")
	for _, id in { "EventTearDown", "EventServing" } do
		local chairs, cocktail = 0, 0
		for _, mark in layouts[id].marks do
			chairs += if mark.item == "EventChiavari" then 1 else 0
			cocktail += if mark.item == "EventCocktailTable" then 1 else 0
		end
		eq(chairs == 40 and cocktail == 5, true, `{id}: still 40 chairs and 5 cocktail tables`)
	end
	-- the engine (JobService): stops named by spot index (marks come between the trips), the
	-- trips' stops, the boxes' places, the whole job's time to beat, and the current step's load
	local files = require("@lune/fs")
	local js = files.readFile("src/server/Services/JobService.luau")
	for _, piece in
		{
			"names[#job.spots + #positions] = stop.name",
			'local stops = if step.to == "Pickup" and job.pickupStop',
			'elseif step.to == "Drop" then legs.Delivery',
			'local marks = Groceries.STORES[job.dropOff or ""] or {}',
			"job.storeUsed = used + step.putAway",
			"job.targetSeconds = (job.targetSeconds :: number) * (1 + trips) + boxes * Groceries.PUT_AWAY_SECONDS",
			"job.minSeconds = (job.minSeconds or 0) * (1 + trips)",
			'if step.kind == "Setup" and step.putAway then\n\t\t\t\tputAwayPiece(job, index)',
			'if stepDef and stepDef.kind ~= "Drop" then',
			"EquipmentService.give(player, tool, 0, job.jobId)",
			"then Jobs[job.jobId].pickupName -- ((Level 12) the empties go back)",
			"stored:Destroy()",
			"propsOut[drop] = job",
			"if not propsOut[p.name] then",
			"setOutStoreProps(job, drop) -- ((Level 12) set out while the job is on)",
			"propsOut[at] = nil",
			'local drape = source and source:FindFirstChild("Cloth", true)',
		}
	do
		eq(js:find(piece, 1, true) ~= nil, true, `JobService: {piece:sub(1, 60)}`)
	end
	eq(js:find("table.insert(job.stopNames", 1, true), nil, "no stop name by position in the list")
	local wc = files.readFile("src/client/Controllers/WorkController.luau")
	eq(
		wc:find("if after and after.putAway then", 1, true) ~= nil,
		true,
		"no doorstep bag when the boxes are put away"
	)
	eq(wc:find("step.smallMarks == true", 1, true) ~= nil, true, "a box's place: the small grey cross")
end)
test("Level 11: Westbridge's welcome, then one introduction at a time; a missed call blocks none", function()
	local f = MessagesConfig.FREQUENCY
	local gap = f.westbridge.gapSeconds
	local state = MessageRules.emptyState()
	state.Started = 1
	local done: { [string]: number } = {}
	local now, level, joined = 100000, 11, 0
	local function args(): MessageRules.WestbridgeArgs
		return {
			config = MessagesConfig,
			texts = MessageTexts,
			level = level,
			unlockLevel = Districts.Westbridge.unlockLevel,
			known = function(id)
				return done[id] ~= nil or state.Intros[id] ~= nil
			end,
			jobsDone = function(id)
				return done[id] or 0
			end,
			levelOf = function(id)
				return NPCs[id].levelRequired
			end,
			joinedAt = joined,
			now = now,
			state = state,
		}
	end
	level = 10
	eq(MessageRules.westbridgeDue(args()), nil, "nothing at Level 10")
	level = 11
	joined = now - 10
	eq(MessageRules.westbridgeDue(args()), nil, "nothing in the quiet after joining")
	joined = 0
	local m = MessageRules.westbridgeDue(args()) :: MessageRules.Outgoing
	eq(m and m.kind, "District", "Mr. Collins's welcome first")
	eq(m.from == "Collins" and m.text == MessageTexts.WESTBRIDGE_WELCOME.text, true, "his words")
	MessageRules.remember(state, m, now)
	eq(state.Milestones.WestbridgeWelcome, now, "sent once, remembered")
	eq(MessageRules.westbridgeDue(args()), nil, "then a gap")
	-- No job done for anyone: the five from Maplewood's owners, then Priya Shah's; the ones that
	-- wait on a first job come 20 minutes after the customer they wait on.
	local order = {}
	for _ = 1, 30 do
		now += gap
		local msg = MessageRules.westbridgeDue(args())
		if msg then
			eq(msg.kind, "NewCustomer", "an introduction")
			table.insert(order, table.concat(msg.about :: { string }, "+"))
			MessageRules.remember(state, msg, now)
		end
	end
	eq(
		table.concat(order, ","),
		"Bennett,Ortiz,Sawyer,Hayes,Delgado,Becker,Dawson,Young+Quinn+Ellis+Jensen+Turner",
		"Level 11's customers met, Mrs. Bennett first (L2), none blocked by a missed call"
	)
	eq(state.Intros.Collins, nil, "the sender isn't the one introduced")
	now += f.westbridge.fallbackSeconds * 2
	eq(MessageRules.westbridgeDue(args()), nil, "and Level 12's wait for Level 12")
	-- (2026-12-19 evening) Level 12's four come once the player reaches Level 12
	level = 12
	local order12 = {}
	for _ = 1, 30 do
		now += gap
		local msg = MessageRules.westbridgeDue(args())
		if msg then
			table.insert(order12, table.concat(msg.about :: { string }, "+"))
			MessageRules.remember(state, msg, now)
		end
	end
	eq(table.concat(order12, ","), "Chen,Parker,Vasquez,Moretti", "then Level 12's, the same way")
	now += f.westbridge.fallbackSeconds * 2
	eq(MessageRules.westbridgeDue(args()), nil, "and then no more")
	level = 11
	-- A finished job for Mr. Ortiz brings Mrs. Becker at the next gap; a customer already in
	-- Contacts (they called) isn't introduced.
	state = MessageRules.emptyState()
	state.Started = 1
	done = { Sawyer = 0 }
	MessageRules.remember(state, MessageRules.westbridgeDue(args()) :: any, now)
	now += gap
	MessageRules.remember(state, MessageRules.westbridgeDue(args()) :: any, now)
	eq(state.Intros.Bennett, now, "Mrs. Bennett first")
	now += gap
	MessageRules.remember(state, MessageRules.westbridgeDue(args()) :: any, now)
	eq(state.Intros.Ortiz, now, "Mr. Ortiz")
	done.Ortiz = 1
	local order2 = {}
	for _ = 1, 4 do
		now += gap
		local msg = MessageRules.westbridgeDue(args())
		if msg then
			table.insert(order2, table.concat(msg.about :: { string }, "+"))
			MessageRules.remember(state, msg, now)
		end
	end
	eq(table.concat(order2, ","), "Hayes,Becker,Delgado", "Mrs. Becker as soon as Mr. Ortiz's job is done")
	-- Maplewood's own introductions leave Westbridge's customers to this chain
	local plain = MessageRules.introsDue(NPCs, MessageTexts, 11, 5, {}, MessageRules.emptyState())
	for _, id in plain do
		eq(NPCs[id].district, nil, `{id} is Maplewood's`)
	end
	local ms = require("@lune/fs").readFile("src/server/Services/MessageService.luau")
	local tick = ms:match("local function tick(.-)\nend\n") or ""
	local a = tick:find("westbridgeDue", 1, true)
	local b = tick:find("if occupied(player) then", 1, true)
	eq(a ~= nil and b ~= nil and a < b, true, "MessageService: not held during a job")
end)

test("Level 11: deliveries can't dominate calls (at most DELIVERY_SHARE_MAX from Level 11)", function()
	eq(Calls.deliveryShareFor(10), nil, "Maplewood's levels: calls as approved")
	eq(Calls.deliveryShareFor(11), Calls.DELIVERY_SHARE_MAX, "from Westbridge on")
	eq(Calls.DELIVERY_SHARE_MAX > 0 and Calls.DELIVERY_SHARE_MAX < 0.5, true, "a real cap")
	eq(Calls.isDelivery(Jobs.GroceryDelivery) and Calls.isDelivery(Jobs.GroceryRoute), true, "orders and routes")
	eq(Calls.isDelivery(Jobs.LawnMowing) or Calls.isDelivery(nil), false, "work on site isn't")
	-- the share a pick gives deliveries, swept over the job roll (the customer roll stays 0)
	local function shareOf(offers: { any }, cap: any?): number
		local n, hits = 2000, 0
		for i = 0, n - 1 do
			local rolls, k = { (i + 0.5) / n, 0 }, 0
			local pick = Calls.pickOffer(offers, {}, nil, function()
				k += 1
				return rolls[k] or 0
			end, cap)
			if pick and pick.jobId:sub(1, 1) == "D" then
				hits += 1
			end
		end
		return hits / n
	end
	local cap = {
		share = 0.3,
		isDelivery = function(jobId: string): boolean
			return jobId:sub(1, 1) == "D"
		end,
	}
	local mixed = {}
	for i = 1, 9 do
		table.insert(mixed, { jobId = `D{i}`, npcId = `n{i}`, siteId = `s{i}` })
	end
	for i = 1, 3 do
		table.insert(mixed, { jobId = `W{i}`, npcId = `m{i}`, siteId = `t{i}` })
	end
	eq(math.abs(shareOf(mixed) - 0.75) < 0.002, true, "uncapped: 9 deliveries of 12 job types")
	eq(math.abs(shareOf(mixed, cap) - 0.3) < 0.002, true, "capped: deliveries 30% of calls")
	local few = { mixed[1], mixed[10], mixed[11], mixed[12], { jobId = "W4", npcId = "m4", siteId = "t4" } }
	eq(math.abs(shareOf(few, cap) - 0.2) < 0.002, true, "under the cap: unchanged (1 of 5)")
	local onlyDeliveries = { mixed[1], mixed[2], mixed[3] }
	eq(shareOf(onlyDeliveries, cap), 1, "Preferred Work on deliveries: every call still rings")
	eq(shareOf({ mixed[10], mixed[11] }, cap), 0, "no deliveries on offer: nothing to scale")
	local csrc = require("@lune/fs").readFile("src/server/Services/CallService.luau")
	eq(csrc:find("local deliveryShare = Calls.deliveryShareFor(level)", 1, true) ~= nil, true, "CallService caps")
	eq(csrc:find("cap = cap,", 1, true) ~= nil, true, "the cap goes to the Level 11 pick")
	eq(csrc:find("end, cap)", 1, true) ~= nil, true, "the cap goes to the pick")
	local focusAt = csrc:find("Calls.focusOffers(offers", 1, true)
	local pickAt = csrc:find("Calls.pickOffer(offers", 1, true)
	eq(focusAt ~= nil and pickAt ~= nil and focusAt < pickAt, true, "focus narrows first, so preferred work keeps its lean")
end)

test("Level 11 (L1, Julie 2026-12-19 late): the call rules, one rule at a time", function()
	-- one roll per pick: swept evenly, the share of picks that pass `want`
	local function share(offers: { Calls.Offer }, ctx: any, want: (Calls.Offer) -> boolean): number
		local n, hits = 4000, 0
		for i = 0, n - 1 do
			ctx.random = function()
				return (i + 0.5) / n
			end
			local pick = Calls.pickCall(offers, ctx)
			if pick and want(pick) then
				hits += 1
			end
		end
		return hits / n
	end
	local district: { [string]: string } = {}
	local function ctxFor(level: number?): any
		return {
			level = level or 11,
			recent = {},
			finished = {},
			done = function()
				return 1
			end,
			districtOf = function(npcId: string): string
				return district[npcId] or "Maplewood"
			end,
			mechanicOf = function(jobId: string): string
				return jobId
			end,
			random = function()
				return 0
			end,
		}
	end
	local function o(jobId: string, npcId: string, wb: boolean?): Calls.Offer
		if wb then
			district[npcId] = "Westbridge"
		end
		return { jobId = jobId, npcId = npcId, siteId = `{npcId}:{jobId}` }
	end
	local function isWB(p: Calls.Offer): boolean
		return district[p.npcId] == "Westbridge"
	end
	local function near(a: number, b: number): boolean
		return math.abs(a - b) < 0.003
	end
	eq(Calls.pickCall({}, ctxFor()), nil, "nothing to offer")
	-- Julie's split: Westbridge 70% once 4 of its jobs can ring, whatever Maplewood has
	local maple = {}
	for i = 1, 12 do
		table.insert(maple, o(`M{i}`, `m{i}`))
	end
	local function with(n: number): { Calls.Offer }
		local list = table.clone(maple)
		for i = 1, n do
			table.insert(list, o(`W{i}`, `w{i}`, true))
		end
		return list
	end
	eq(near(share(with(5), ctxFor(), isWB), 0.7), true, "5 Westbridge jobs: 70%")
	eq(near(share(with(4), ctxFor(), isWB), 0.7), true, "4: 70%")
	eq(near(share(with(2), ctxFor(), isWB), 0.35), true, "the ramp: 2 jobs, 35%")
	eq(near(share(with(1), ctxFor(), isWB), 0.175), true, "1 job, 17.5% (not 70% for one customer)")
	eq(share(with(0), ctxFor(), isWB), 0, "none: every call from Maplewood")
	eq(
		share({ o("W1", "w1", true), o("W2", "w2", true) }, ctxFor(), isWB),
		1,
		"nothing in Maplewood: Westbridge"
	)
	eq(near(share(with(4), ctxFor(12), isWB), 0.7), true, "Level 12 too")
	eq(near(share(with(4), ctxFor(13), isWB), 0.85), true, "Level 13: 85% (Julie, 2026-12-24)")
	eq(near(share(with(2), ctxFor(13), isWB), 0.425), true, "its ramp: 2 jobs, half of it")
	eq(near(share(with(4), ctxFor(14), isWB), 4 / 16), true, "from Level 14: no split (job-first)")
	-- one customer's two jobs count as two of the ramp's four
	local two = table.clone(maple)
	table.insert(two, o("W1", "w1", true))
	table.insert(two, o("W2", "w1", true))
	eq(near(share(two, ctxFor(), isWB), 0.35), true, "the ramp counts jobs, not customers")
	-- the rotation: never the same assignment twice in a row, the last 6 weighted down
	local three = { o("A", "a"), o("B", "b"), o("C", "c") }
	local ctx = ctxFor(14)
	local function is(jobId: string): (Calls.Offer) -> boolean
		return function(p)
			return p.jobId == jobId
		end
	end
	eq(near(share(three, ctx, is("A")), 1 / 3), true, "nothing recent: even")
	ctx.recent = { { jobId = "A", npcId = "a" } }
	eq(share(three, ctx, is("A")), 0, "never twice in a row")
	eq(Calls.pickCall({ three[1] }, ctx), three[1], "unless it's the only call")
	ctx.recent = { { jobId = "B", npcId = "b" }, { jobId = "A", npcId = "a" } }
	-- A at 0.25, and its customer called 2 calls back (a half): 0.125; B (the last caller) 0; C 1
	eq(near(share(three, ctx, is("A")), 0.125 / 1.125), true, "two calls back: a quarter, the rules together")
	ctx.recent = {
		{ jobId = "X", npcId = "x" },
		{ jobId = "Y", npcId = "y" },
		{ jobId = "Z", npcId = "z" },
		{ jobId = "A", npcId = "a" },
	}
	eq(near(share(three, ctx, is("A")), 0.5 / 2.5), true, "four back: a half")
	ctx.recent = {}
	for i = 1, 6 do
		table.insert(ctx.recent, { jobId = `X{i}`, npcId = `x{i}` })
	end
	table.insert(ctx.recent, { jobId = "A", npcId = "a" })
	eq(near(share(three, ctx, is("A")), 1 / 3), true, "seven back: forgotten")
	-- the last caller: none while anyone else can call; a customer in the last 3 calls, a half
	local mix = { o("A", "a"), o("B", "a"), o("C", "c") }
	ctx.recent = { { jobId = "Q", npcId = "a" } }
	eq(share(mix, ctx, is("C")), 1, "the last caller doesn't call straight back")
	ctx.recent = { { jobId = "Q", npcId = "q" }, { jobId = "R", npcId = "a" } }
	eq(near(share(mix, ctx, is("C")), 1 / 2), true, "a customer two calls back: half each job")
	-- the last call's kind of work at half
	ctx.recent = { { jobId = "C", npcId = "q" } }
	eq(near(share(three, ctx, is("C")), 0.5 / 2.5), true, "the same kind of work: a half")
	-- finished this session: a quarter for 8 calls; never done: double
	ctx.recent = {}
	ctx.finished = { [Calls.key("a", "A")] = 3 }
	eq(near(share(three, ctx, is("A")), 0.25 / 2.25), true, "finished 3 calls ago: a quarter")
	ctx.finished = { [Calls.key("a", "A")] = 8 }
	eq(near(share(three, ctx, is("A")), 1 / 3), true, "8 calls on: back to normal")
	ctx.finished = {}
	ctx.done = function(jobId: string): number
		return if jobId == "A" then 0 else 3
	end
	eq(near(share(three, ctx, is("A")), 2 / 4), true, "never done: double")
	ctx.done = function()
		return 1
	end
	-- (2026-12-20) the session's rotation: 0.35 for each time a job has rung this session more than
	-- the least-rung job on offer
	ctx.rung = { A = 1 }
	eq(near(share(three, ctx, is("A")), 0.35 / 2.35), true, "rung once this session: 0.35")
	ctx.rung = { A = 1, B = 1 }
	eq(near(share(three, ctx, is("C")), 1 / 1.7), true, "the one that hasn't rung comes round first")
	ctx.rung = { A = 3, B = 3, C = 3 }
	eq(near(share(three, ctx, is("A")), 1 / 3), true, "all rung as often: even again")
	ctx.rung = { A = 1 }
	local shared = { o("A", "a"), o("A", "b"), o("C", "c"), o("D", "d") }
	eq(near(share(shared, ctx, is("A")), 0.35 / 2.35), true, "by job: two customers' same job, one share")
	ctx.rung = nil
	-- no customer more than 3 times in any 10 calls, while anyone else can call
	ctx.recent = {
		{ jobId = "X", npcId = "x" },
		{ jobId = "Y", npcId = "y" },
		{ jobId = "Q", npcId = "a" },
		{ jobId = "Z", npcId = "z" },
		{ jobId = "Q", npcId = "a" },
		{ jobId = "W", npcId = "w" },
		{ jobId = "Q", npcId = "a" },
	}
	eq(share(three, ctx, is("A")), 0, "three calls in the last 9: not a fourth in 10")
	eq(Calls.pickCall({ three[1] }, ctx), three[1], "unless nobody else can call")
	table.insert(ctx.recent, 1, { jobId = "V", npcId = "v" })
	table.insert(ctx.recent, 1, { jobId = "U", npcId = "u" })
	table.insert(ctx.recent, 1, { jobId = "T", npcId = "t" })
	eq(share(three, ctx, is("A")) > 0, true, "once the first of the three is 10 calls back")
	ctx.recent = {}
	eq(Calls.SESSION_CALLS_KEPT, 16, "CallService keeps the last 16 calls (10 minutes at the quickest)")
	local csrc = require("@lune/fs").readFile("src/server/Services/CallService.luau")
	eq(csrc:find("rung = s.rung,", 1, true) ~= nil, true, "CallService passes the session's rings")
	-- the customer balance: Mr. Collins with 5 jobs is held to twice the average customer
	local busy =
		{ o("J1", "collins"), o("J2", "collins"), o("J3", "collins"), o("J4", "collins"), o("J5", "collins") }
	for i = 1, 4 do
		table.insert(busy, o(`K{i}`, `k{i}`))
	end
	local function by(npcId: string): (Calls.Offer) -> boolean
		return function(p)
			return p.npcId == npcId
		end
	end
	-- (QA's R11) 5 customers: Mr. Collins cut so he's twice the average after the cut, not before:
	-- with the 4 others at 1, he's at 2·4 ÷ (5 − 2) = 8/3, so 8/3 of 20/3, 2/5 of the calls
	local c = share(busy, ctx, by("collins"))
	eq(near(c, 2 / 5), true, `Mr. Collins twice the average, once cut ({c})`)
	-- the limit itself: nobody over; one over; two over (cut together); never with two customers
	eq(Calls.balanceLimit({ a = 1, b = 1, c = 1 }, 2), nil, "nobody over: no limit")
	eq(near(Calls.balanceLimit({ a = 5, b = 1, c = 1, d = 1, e = 1 }, 2) :: number, 8 / 3), true, "one over")
	local two = { a = 6, b = 6, c = 1, d = 1, e = 1, f = 1, g = 1, h = 1 }
	local limit = Calls.balanceLimit(two, 2) :: number
	eq(near(limit, 2 * 6 / (8 - 4)), true, `two over, cut together ({limit})`)
	eq(near(limit / ((2 * limit + 6) / 8), 2), true, "each exactly twice the average after the cut")
	eq(Calls.balanceLimit({ a = 9, b = 1 }, 2), nil, "two customers: nobody can be over twice")
	-- QA's Maplewood case: 16 customers, two big ones, 8 with only the shared wash
	local mapleWeights: { [string]: number } = { collins = 9, foster = 9 }
	for i = 1, 6 do
		mapleWeights[`m{i}`] = 3
	end
	for i = 1, 8 do
		mapleWeights[`w{i}`] = 0.5
	end
	local mapleLimit = Calls.balanceLimit(mapleWeights, 2) :: number
	local mapleSum = 2 * mapleLimit + 6 * 3 + 8 * 0.5
	eq(near(mapleLimit / (mapleSum / 16), 2), true, "Maplewood's two biggest at twice the average, not above")
	-- (QA's R11 on f71d286) late in a 1,000-call session: Mr. Collins and Mr. Foster near 1, the 14
	-- others on jobs rung 34 times more (0.35^34). The others' total is summed, not left over.
	local u = 0.35 ^ 34
	local late: { [string]: number } =
		{ collins = 2.3, foster = 1.175, alvarez = 0.777 * u, grant = 0.777 * u }
	for i, w in { 0.5, 0.5, 0.277, 0.277, 0.027, 0.027, 0.027, 0.027, 0.027, 0.027, 0.027, 0.027 } do
		late[`m{i}`] = w * u
	end
	local lateLimit = Calls.balanceLimit(late, 2) :: number
	local lateSum, lateTop = 0, 0
	for _, w in late do
		local cut = math.min(w, lateLimit)
		lateSum += cut
		lateTop = math.max(lateTop, cut)
	end
	local lateRatio = lateTop / (lateSum / 16)
	eq(near(lateRatio, 2), true, `chances 16 orders apart: the biggest at twice the average ({lateRatio})`)
	-- the delivery cap holds within each district
	ctx.cap = {
		share = 0.3,
		isDelivery = function(jobId: string): boolean
			return jobId:sub(1, 1) == "D"
		end,
	}
	local deliv = {}
	for i = 1, 6 do
		table.insert(deliv, o(`D{i}`, `d{i}`))
	end
	for i = 1, 2 do
		table.insert(deliv, o(`W{i}`, `n{i}`))
	end
	eq(near(share(deliv, ctx, is("D1")) * 6, 0.3), true, "deliveries 30% of calls")
	-- (QA's R11) the balance holds after the cap too: a customer with 5 jobs, 4 delivery customers,
	-- 3 others. Both can hold: he ends at twice the average, deliveries at 30%.
	local isDeliv = function(p: Calls.Offer): boolean
		return p.jobId:sub(1, 1) == "D"
	end
	local both = {}
	for i = 1, 5 do
		table.insert(both, o(`W{i}`, "big"))
	end
	for i = 1, 4 do
		table.insert(both, o(`D{i}`, `d{i}`))
	end
	for i = 1, 3 do
		table.insert(both, o(`N{i}`, `n{i}`))
	end
	local bigShare = share(both, ctx, by("big"))
	eq(near(share(both, ctx, isDeliv), 0.3), true, "deliveries still 30%")
	eq(bigShare * 8 <= 2.02, true, `his share at most twice the average with the cap ({bigShare * 8}×)`)
	-- where both can't hold (one customer without deliveries, two small delivery customers), the
	-- cap comes last and holds
	local clash = { o("D1", "d1"), o("D2", "d2") }
	for i = 1, 10 do
		table.insert(clash, o(`W{i}`, "big"))
	end
	eq(near(share(clash, ctx, isDeliv), 0.3), true, "the delivery cap holds over the balance")
	ctx.cap = nil
	-- the same roll picks the same call, whatever order the offers came in
	local a, b = with(5), with(5)
	table.sort(b, function(x, y)
		return x.npcId > y.npcId
	end)
	local fixedCtx = ctxFor()
	fixedCtx.random = function()
		return 0.42
	end
	eq((Calls.pickCall(a, fixedCtx) :: any).siteId, (Calls.pickCall(b, fixedCtx) :: any).siteId, "stable")
	-- kinds of work: every delivery is one; a Westbridge job is the job it works like
	eq(Calls.mechanic("TownHallDocuments", Jobs.TownHallDocuments), "Delivery", "a delivery")
	eq(Calls.mechanic("WarehouseSweep", Jobs.WarehouseSweep), Jobs.WarehouseSweep.like, "works like")
	eq(Calls.mechanic("LawnMowing", Jobs.LawnMowing), "LawnMowing", "a Maplewood job")
	-- CallService: the new rules from Level 11, Maplewood's as approved below it
	local csrc = require("@lune/fs").readFile("src/server/Services/CallService.luau")
	eq(csrc:find("local rules = level >= Calls.RULES_FROM_LEVEL", 1, true) ~= nil, true, "from Level 11")
	eq(csrc:find("\tif rules then\n\t\t-- (Level 11, L1) the rotation", 1, true) ~= nil, true, "the pick from Level 11")
	eq(csrc:find("pick = Calls.pickCall(offers, {", 1, true) ~= nil, true, "Calls.pickCall")
	eq(csrc:find("pick = Calls.pickOffer(offers, s.recentJobs", 1, true) ~= nil, true, "pickOffer below it")
	eq(
		csrc:find("s.finishedAt[Calls.key(s.active.npcId, s.active.jobId)] = s.callCount", 1, true) ~= nil,
		true,
		"finished"
	)
end)

test("Level 11 (L1): a Level 11 session with today's customers (all known, every site free)", function()
	-- today's offers: each customer's jobs up to Level 11 (Maplewood's six-level window aside)
	local offers = {}
	local wbJobs = {}
	for npcId, npc in NPCs do
		if type(npc) == "table" and npc.id == npcId and npc.levelRequired <= 11 then
			for _, jobId in npc.jobs do
				local job = Jobs[jobId]
				if
					job
					and not job.pending -- (Wave A) not offered before Julie approves its pay
					and job.unlockLevel <= 11
					and (npc.district == nil or job.unlockLevel == 11)
				then
					table.insert(offers, { jobId = jobId, npcId = npcId, siteId = `{npcId}:{jobId}` })
					if npc.district then
						wbJobs[Calls.key(npcId, jobId)] = true
					end
				end
			end
		end
	end
	local nWB = 0
	for _ in wbJobs do
		nWB += 1
	end
	-- today's 8, checkpoint 1's 8 (approved by Julie, 2026-12-20), the five managers' lot details
	-- and Mr. Delgado's contract details (her playtest, 2026-12-20), and checkpoint 2's 10 (priced by
	-- the framework, 2026-12-22), and its two window jobs (Julie, 2026-12-22)
	-- and four of the ready ten, measured in Studio (2026-12-23); (the measuring turn, 2026-12-23)
	-- the five combined jobs, the last 14 and the three rounds, measured and priced
	eq(nWB, 55, "55 Westbridge assignments at Level 11 today")
	math.randomseed(11)
	local rand = math.random
	local sessions, calls = 300, 50
	local westbridge, total, allEight, repeats = 0, 0, 0, 0
	local ringsIn: { [string]: number } = {} -- the sessions each Westbridge job rang in
	local byCustomer: { [string]: number } = {}
	-- (2026-12-20) a job several customers offer (the managers' lot details) shares one job's
	-- chance, so the jobs are what all ring; each of those customers is checked on their own
	local wbJobIds: { [string]: number } = {}
	for key in wbJobs do
		local jobId = Calls.familyOf(string.split(key, "|")[2])
		wbJobIds[jobId] = (wbJobIds[jobId] or 0) + 1
	end
	local nJobIds = 0
	for _ in wbJobIds do
		nJobIds += 1
	end
	local jobRingsIn: { [string]: number } = {}
	for _ = 1, sessions do
		local done: { [string]: number } = {}
		local recent, finishedAt, count = {}, {}, 0
		local rung: { [string]: boolean } = {}
		local rings: { [string]: number } = {} -- the session's rotation, as CallService counts it
		for _ = 1, calls do
			local finished = {}
			for key, at in finishedAt do
				finished[key] = count - at
			end
			local pick = Calls.pickCall(offers, {
				level = 11,
				recent = recent,
				finished = finished,
				rung = rings,
				done = function(jobId)
					return done[jobId] or 0
				end,
				districtOf = function(npcId)
					return Districts.districtOf(NPCs[npcId].district)
				end,
				mechanicOf = function(jobId)
					return Calls.mechanic(jobId, Jobs[jobId])
				end,
				random = rand,
				cap = {
					share = Calls.deliveryShareFor(11) :: number,
					isDelivery = function(jobId)
						return Calls.isDelivery(Jobs[jobId])
					end,
				},
			}) :: Calls.Offer
			count += 1
			total += 1
			if recent[1] and recent[1].jobId == pick.jobId and recent[1].npcId == pick.npcId then
				repeats += 1
			end
			table.insert(recent, 1, { jobId = pick.jobId, npcId = pick.npcId })
			if #recent > Calls.SESSION_CALLS_KEPT then
				table.remove(recent)
			end
			local family = Calls.familyOf(pick.jobId)
			rings[family] = (rings[family] or 0) + 1
			local key = Calls.key(pick.npcId, pick.jobId)
			if wbJobs[key] then
				westbridge += 1
				rung[key] = true
			end
			byCustomer[pick.npcId] = (byCustomer[pick.npcId] or 0) + 1
			-- every other call accepted and finished
			if rand() < 0.5 then
				done[pick.jobId] = (done[pick.jobId] or 0) + 1
				finishedAt[key] = count
			end
		end
		local n, rungJob = 0, {}
		for key in rung do
			rungJob[Calls.familyOf(string.split(key, "|")[2])] = true
		end
		for jobId in rungJob do
			n += 1
			jobRingsIn[jobId] = (jobRingsIn[jobId] or 0) + 1
		end
		if n == nJobIds then
			allEight += 1
		end
		for key in wbJobs do
			if rung[key] then
				ringsIn[key] = (ringsIn[key] or 0) + 1
			end
		end
	end
	local wbShare = westbridge / total
	eq(repeats, 0, "never the same assignment twice in a row")
	eq(wbShare > 0.67 and wbShare < 0.73, true, `Westbridge {math.floor(wbShare * 1000) / 10}% of calls`)
	-- (2026-12-20) with checkpoint 1's 8, all 16 together rang in 187 of 300 sessions until the
	-- session's rotation (Calls.SESSION_RING_WEIGHT, Calls.CUSTOMER_IN_CALLS); then about 285. With
	-- the five managers and Mr. Delgado's contract details (Julie's playtest, 2026-12-20), 18 jobs
	-- from 16 customers share the 35 or so Westbridge calls of a session, and the customer balance
	-- gives Mrs. Bennett's four jobs a little less each (about 90% of sessions): all 18 together in
	-- about half of them. (2026-12-22) With checkpoint 2's 10, 28 jobs share those 35 or so calls,
	-- so all together is 2 sessions in 300, and each job rings in 69% to 99% of them: Mr. Sawyer's
	-- six share his calls (69% to 77% each). R3's figure (QA's call simulator) was set for 8 jobs; QA
	-- proposes the new one to Executive Development (docs/gameplay/LEVEL_11_12_JOB_INVENTORY.md).
	-- Until then the checks hold what today's inventory gives. (2026-12-23) With four of the ready
	-- ten, 32 jobs: Mr. Sawyer's seven share his calls (61% to 70% each). (The measuring turn,
	-- 2026-12-23) With the last 21 priced, 51 jobs share those calls: each rings in 52% to 62% of
	-- sessions, and a lot detail five customers share in 16% to 24%. (2026-12-24, Julie's yes) The
	-- dealer details now count as five job types in the pick (Calls.FAMILY_WEIGHTS), and twelve
	-- shorter jobs stop ringing at Level 12 (Calls.RETIRED_FROM): the tests above them.
	if nJobIds <= 18 then
		eq(allEight / sessions >= 0.45, true, `all {nJobIds} jobs ring in a 50-call session: {allEight} of {sessions}`)
	end
	-- and each on its own
	local floor = if nJobIds <= 18 then 0.85 elseif nJobIds <= 32 then 0.6 else 0.45
	local sharedFloor = if nJobIds <= 32 then 0.2 else 0.12
	for jobId in wbJobIds do
		local share = (jobRingsIn[jobId] or 0) / sessions
		eq(share >= floor, true, `{jobId} rings in {math.floor(share * 1000) / 10}% of 50-call sessions`)
	end
	-- each customer's own: in 9 of 10 sessions (today's inventory: the floor above), or for a job
	-- five customers share (a lot detail), in about one in four
	for key in wbJobs do
		local share = (ringsIn[key] or 0) / sessions
		local shared = wbJobIds[Calls.familyOf(string.split(key, "|")[2])] > 1
		eq(share >= (if shared then sharedFloor else floor), true, `{key} rings in {math.floor(share * 1000) / 10}% of 50-call sessions`)
	end
	local top, topShare = "", 0
	for npcId, n in byCustomer do
		if n / total > topShare then
			top, topShare = npcId, n / total
		end
	end
	eq(topShare < 0.2, true, `the busiest customer, {top}, {math.floor(topShare * 1000) / 10}%`)
	print(
		string.format(
			"    L1 at Level 11: Westbridge %.1f%%, all %d jobs in %d of %d sessions, busiest %s %.1f%%, Mr. Collins %.1f%%",
			wbShare * 100,
			nJobIds,
			allEight,
			sessions,
			top,
			topShare * 100,
			(byCustomer.Collins or 0) / total * 100
		)
	)
end)

test("Level 11 (L2): Mrs. Bennett's documents run first, her introduction before it", function()
	local first = Calls.FIRST_CALL
	eq(first.npcId == "Bennett" and first.jobId == "TownHallDocuments", true, "her documents run")
	eq(Jobs.TownHallDocuments.unlockLevel, 11, "a Level 11 job")
	eq(table.find(NPCs.Bennett.jobs, first.jobId) ~= nil, true, "hers")
	eq(Calls.firstCallPending(11, 0), true, "at Level 11, never done")
	eq(Calls.firstCallPending(11, 1), false, "done once: never again")
	eq(Calls.firstCallPending(10, 0) or Calls.firstCallPending(12, 0), false, "Level 11 only")
	local function step(over: { [string]: any }): string?
		local a: any = { level = 11, doneCount = 0, rings = 0, callsSince = 0, known = true, waited = 0 }
		for k, v in over do
			a[k] = v
		end
		return Calls.firstCallStep(a)
	end
	eq(step({}), "ring", "known: her call is next")
	eq(step({ known = false }), "wait", "not introduced yet: calls wait")
	eq(step({ known = false, waited = first.waitSeconds }), nil, "at most 60 s, then the normal pick")
	eq(step({ introAge = 2 }), "wait", "introduced 2 s ago: her message is read first")
	eq(step({ introAge = first.afterIntroSeconds }), "ring", "then her call")
	eq(step({ introAge = 2, waited = first.waitSeconds }), nil, "still never more than 60 s")
	eq(step({ rings = 1, callsSince = 1 }), nil, "declined or missed: not straight back")
	eq(step({ rings = 1, callsSince = first.again }), "ring", "once more after two other calls")
	eq(step({ rings = 2, callsSince = 9 }), nil, "never a third time in a session")
	eq(step({ doneCount = 1 }), nil, "done: the rotation")
	eq(step({ level = 12 }), nil, "not at Level 12")
	-- (QA's FC3) between her two rings, hers stays out of the normal pick, so it comes back after
	-- two other calls and never sooner
	local function held(over: { [string]: any }): boolean
		local a: any = { level = 11, doneCount = 0, rings = 0, callsSince = 0, known = true, waited = 0 }
		for k, v in over do
			a[k] = v
		end
		return Calls.firstCallHeld(a)
	end
	eq(held({ rings = 1, callsSince = 0 }), true, "declined: held")
	eq(held({ rings = 1, callsSince = first.again - 1 }), true, "one call on: still held")
	eq(held({ rings = 1, callsSince = first.again }), false, "its return is due: not held")
	eq(held({}), false, "before it first rings: not held (it rings first anyway)")
	eq(held({ rings = 2, callsSince = 0 }), false, "after its second ring: the rotation (never done ×2)")
	eq(held({ rings = 1, doneCount = 1 }), false, "done: not held")
	eq(held({ rings = 1, level = 12 }), false, "not at Level 12")
	local offers = {
		{ npcId = "Bennett", jobId = "TownHallDocuments", siteId = "a" },
		{ npcId = "Bennett", jobId = "TownHallLawn", siteId = "b" },
		{ npcId = "Hayes", jobId = "WarehouseSweep", siteId = "c" },
	}
	local without = Calls.withoutFirstCall(offers)
	eq(#without, 2, "only the documents run left out")
	eq(without[1].jobId ~= first.jobId and without[2].jobId ~= first.jobId, true, "her other work stays")
	local alone = Calls.withoutFirstCall({ offers[1] })
	eq(#alone, 1, "nothing else on offer: a call still comes")
	-- CallService takes it out before the focus and the pick
	local svc = require("@lune/fs").readFile("src/server/Services/CallService.luau")
	local heldAt = svc:find("offers = Calls.withoutFirstCall(offers)", 1, true)
	local focusAt = svc:find("offers = Calls.focusOffers(offers", 1, true)
	eq(heldAt ~= nil and focusAt ~= nil and heldAt < focusAt, true, "CallService holds it before the pick")
	eq(svc:find("return false, Calls.firstCallHeld(args)", 1, true) ~= nil, true, "from the same args")
	-- the messages: the welcome, then hers 30 s later, the others 3 minutes apart
	local f = MessagesConfig.FREQUENCY
	eq(f.westbridge.firstGapSeconds, 30, "30 seconds after the welcome")
	eq(MessageTexts.WESTBRIDGE_INTROS[1].about[1], "Bennett", "hers is first in the chain")
	local state = MessageRules.emptyState()
	state.Started = 1
	local now, joined = 500000, 500000 - 5
	local contacts: { [string]: boolean } = {}
	local firstCall: string? = "Bennett"
	local function args(): MessageRules.WestbridgeArgs
		return {
			config = MessagesConfig,
			texts = MessageTexts,
			level = 11,
			unlockLevel = Districts.Westbridge.unlockLevel,
			known = function(id)
				return contacts[id] == true or state.Intros[id] ~= nil
			end,
			jobsDone = function()
				return 0
			end,
			levelOf = function(id)
				return NPCs[id].levelRequired
			end,
			joinedAt = joined,
			now = now,
			state = state,
			firstCall = firstCall,
		}
	end
	-- reaching Level 11 (or joining at it without the welcome): the welcome at once, quiet or not
	local m = MessageRules.westbridgeDue(args()) :: MessageRules.Outgoing
	eq(m and m.kind, "District", "the welcome at once")
	MessageRules.remember(state, m, now)
	now += 29
	eq(MessageRules.westbridgeDue(args()), nil, "29 s: not yet")
	now += 1
	m = MessageRules.westbridgeDue(args()) :: MessageRules.Outgoing
	eq(m and m.about and m.about[1], "Bennett", "30 s after the welcome: Mrs. Bennett")
	MessageRules.remember(state, m, now)
	firstCall = nil -- her call is under way
	now += f.westbridge.gapSeconds - 1
	eq(MessageRules.westbridgeDue(args()), nil, "the others keep their 3-minute gaps")
	joined = 0
	now += 1
	m = MessageRules.westbridgeDue(args()) :: MessageRules.Outgoing
	eq(m and m.about and m.about[1], "Ortiz", "then Mr. Ortiz")
	-- a save like Julie's: Level 11 for a while, the welcome long ago, Mr. Hayes and later
	-- customers met (introduced or called), Mrs. Bennett's introduction never had
	state = MessageRules.emptyState()
	state.Started = 1
	now = 900000
	state.Milestones.WestbridgeWelcome = now - 86400
	state.Intros.Ortiz, state.Intros.Sawyer, state.Intros.Hayes = now - 80000, now - 79000, now - 78000
	contacts = { Becker = true, Dawson = true, Delgado = true }
	state.LastIntro = now - 78000
	joined = now - 3
	firstCall = "Bennett"
	m = MessageRules.westbridgeDue(args()) :: MessageRules.Outgoing
	eq(m and m.about and m.about[1], "Bennett", "her save: Mrs. Bennett's introduction at once")
	eq(m.from, "Collins", "from Mr. Collins")
	MessageRules.remember(state, m, now)
	eq(state.Intros.Bennett, now, "remembered: she calls from now on")
	eq(MessageRules.westbridgeDue(args()), nil, "nothing else in the quiet start")
	-- once she's known (or the run's done), the quiet start holds again for everything else
	firstCall = nil
	state = MessageRules.emptyState()
	state.Started = 1
	eq(MessageRules.westbridgeDue(args()), nil, "no first call pending: the quiet start as before")
	-- the services: her introduction is asked for before her call, without a require loop
	local fs = require("@lune/fs")
	local csrc = fs.readFile("src/server/Services/CallService.luau")
	local msrc = fs.readFile("src/server/Services/MessageService.luau")
	eq(
		csrc:find("require(script.Parent.MessageService)", 1, true),
		nil,
		"CallService doesn't require MessageService"
	)
	eq(msrc:find("CallService.setIntroducer(westbridgeNow)", 1, true) ~= nil, true, "MessageService sends it")
	eq(
		msrc:find("firstCall = if Calls.firstCallPending(level, tonumber(byJob[first.jobId]) or 0)", 1, true)
			~= nil,
		true,
		"MessageService knows when her run is still to come"
	)
	local offerAt = csrc:find("local function offerNext", 1, true) :: number
	local firstAt = csrc:find("local handled, held = firstCall(player, s, data)", offerAt, true)
	local focusAt = csrc:find("offers = Calls.focusOffers(offers", offerAt, true)
	eq(firstAt ~= nil and focusAt ~= nil and firstAt < focusAt, true, "before any pick")
	eq(csrc:find("JobService.isFree", 1, true) ~= nil, true, "only at a free site (available)")
	-- (L3) her papers are carried in a document box, not Hartwell's taped box
	eq(Groceries.ORDERS.TownHallDocuments.carry, "DocumentBox", "a document box")
	local props = fs.readFile("src/shared/Config/Props.luau")
	eq(
		props:find('DocumentBox = single("DocumentBox", ', 1, true) ~= nil,
		true,
		"a prop every screen can draw"
	)
	eq(Groceries.ORDERS.HardwareDelivery.carry, "HartwellBox", "Hartwell's orders keep their box")
end)

test("Precision Auto Spa (World's check, 2026-12-20): a library car's body takes the rays", function()
	local fs = require("@lune/fs")
	local js = fs.readFile("src/server/Services/JobService.luau")
	local a = js:find("local function layoutCarSpots", 1, true) :: number
	local b = js:find("\nend\n", a, true) :: number
	local body = js:sub(a, b)
	local on = body:find("p.CanQuery = true", 1, true)
	local first = body:find("\t\t\t\t\tcast(\n", 1, true) -- the first ray (not `local function cast(`)
	local back = body:find("p.CanQuery = false", 1, true)
	local last = body:find("cast(cf * Vector3.new(x, hy + 2, z)", 1, true)
	eq(on ~= nil and first ~= nil and on < first, true, "queries on before the first ray")
	eq(back ~= nil and last ~= nil and back > last, true, "and back off after the last")
	eq(body:find("if not p.CanQuery then", 1, true) ~= nil, true, "only the parts that had them off")
	eq(body:find("pcall(function()", 1, true) ~= nil, true, "put back even if a cast fails")
	eq(body:find("task.wait", 1, true) == nil and body:find(":Wait()", 1, true) == nil, true, "no yield")
end)

test("Level 11 (L6, Julie 2026-12-19 late): leading inside, and the work named on the way", function()
	local fs = require("@lune/fs")
	local js = fs.readFile("src/server/Services/JobService.luau")
	local nav = fs.readFile("src/client/Controllers/NavigationController.luau")
	local hud = fs.readFile("src/client/Controllers/HudController.luau")
	-- every job has its work in words: the card and the pin name it on the way
	for id, job in Jobs do
		if type(job) == "table" and job.steps then
			eq(type(job.work) == "string" and #job.work > 0, true, `{id} has its work in words`)
		end
	end
	eq(Jobs.WarehouseSweep.work, "a floor sweep", "Mr. Hayes's floor sweep")
	local short = (string.gsub(Jobs.WarehouseSweep.work, "^an? ", ""))
	eq(short, "floor sweep", "the pin's words")
	eq((string.gsub(Jobs.EventSetup.work, "^an? ", "")), "event setup", '"an" too')
	-- the server: a floor is inside; arriving means standing on it; the update names the work and
	-- the building's way in
	eq(js:find("keepOut = place.keepOut,\n\t\t\tindoor = true,", 1, true) ~= nil, true, "floors are inside")
	eq(
		js:find(
			"if d <= (if site.indoor then 0 elseif site.floorY then 1.5 else ARRIVE_DISTANCE) then",
			1,
			true
		) ~= nil,
		true,
		"on the floor"
	)
	eq(js:find("work = Jobs[job.jobId].work,", 1, true) ~= nil, true, "the work words go to the guide")
	eq(
		js:find('CollectionService:GetTagged("WorkEntrance")', 1, true) ~= nil,
		true,
		"the way in: World's tag"
	)
	eq(js:find('entrance:GetAttribute("Site") == address', 1, true) ~= nil, true, "matched by its Site")
	eq(
		js:find('elseif dirt then LEFT_NAMES[if stepDef then stepDef.tool else ""] or "Dusty floor"', 1, true) ~= nil,
		true,
		"then the nearest dust ((Level 13) or litter, leaves, grimy paving, uncut grass)"
	)
	local far = tonumber(js:match("local DIRT_FAR, DIRT_NEAR = (%d+), %d+"))
	local near = tonumber(js:match("local DIRT_FAR, DIRT_NEAR = %d+, (%d+)"))
	eq(
		far ~= nil and near ~= nil and far > near,
		true,
		"the dust guide turns on further out than it turns off"
	)
	-- every way in World tags names a customer's address (Config/NPCs), so a job's site matches it.
	-- A tag is set directly (Junction) or through WB.workEntrance(parent, at, out, site, label)
	-- (World, 0ada81a). Junction's is a floor place; Wave A's floors come with the groundwork.
	local addresses: { [string]: boolean } = {}
	for _, npc in NPCs do
		if type(npc) == "table" and type(npc.address) == "string" then
			addresses[npc.address] = true
		end
	end
	local waysIn: { [string]: boolean } = {}
	local function wayIn(file: string, site: string?)
		eq(
			site ~= nil and addresses[site] == true,
			true,
			`{file}: the way in to {site} is a customer's address`
		)
		waysIn[site or "?"] = true
	end
	for _, file in fs.readDir("tools/westbridge-build") do
		if file:match("%.luau$") then
			local src = fs.readFile(`tools/westbridge-build/{file}`)
			local at = 1
			while true do
				local tagAt = src:find(':AddTag("WorkEntrance")', at, true)
				if not tagAt then
					break
				end
				local before = src:sub(math.max(1, tagAt - 400), tagAt)
				-- the helper's own body: its Site comes from each call, read below
				if not before:find("function WB.workEntrance(", 1, true) then
					local site = nil
					for s in before:gmatch('SetAttribute%("Site", "([^"]+)"%)') do
						site = s
					end
					wayIn(file, site)
				end
				at = tagAt + 1
			end
			for line in src:gmatch("[^\n]+") do
				local call = line:find("WB.workEntrance(", 1, true)
				if call and not line:find("function WB.workEntrance(", 1, true) then
					wayIn(file, line:match('"([^"]+)", "[^"]+"%)%s*$'))
				end
			end
		end
	end
	eq(waysIn["Junction Freight & Parcel"], true, "Junction's staff entrance is tagged")
	eq(Floors.PLACES["Junction Freight & Parcel"] ~= nil, true, "Junction's way in is a floor place")
	-- the guide: the way in first, unless the player is on the floor already, then the floor
	eq(nav:find('and typeof(info.entrance) == "Vector3"', 1, true) ~= nil, true, "the guide reads the way in")
	eq(nav:find("and not onFloor(info)", 1, true) ~= nil, true, "not from the floor itself")
	eq(
		nav:find(
			"if current.atEntrance and (flatDistance <= ENTRANCE_REACHED or onFloor(current)) then",
			1,
			true
		) ~= nil,
		true,
		"then the floor"
	)
	eq(
		nav:find(
			'if current.phase == "Travel" and not current.atEntrance then shortWork(current.work)',
			1,
			true
		) ~= nil,
		true,
		"the pin names the work"
	)
	-- the card: the distance first, then the place and the work
	eq(
		hud:find("`📍 {Format.distance(distance)}  ·  {headTo(current)}{workWords(current)}`", 1, true)
			~= nil,
		true,
		"the card"
	)
	eq(hud:find("📍 Head to", 1, true), nil, "no more 'Head to' cut off before the distance")
end)

test("Level 11: a job may work like a Maplewood job (Config/Jobs like), its sites found the same way", function()
	for id, def in Jobs do
		if def.like then
			eq(Jobs[def.like] ~= nil, true, `{id} works like a real job`)
			eq(def.like ~= id and Jobs[def.like].like == nil, true, `{id}: one step, never a chain`)
		end
	end
	local src = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	for _, base in { "WindowCleaning", "LeafBlowing", "FloorSweeping", "GroundsCleanup", "PressureWashing" } do
		eq(src:find(`table.find(npc.jobs, "{base}")`, 1, true), nil, `{base}: no fixed job id`)
		eq(src:find(`customersFor("{base}")`, 1, true) ~= nil, true, `{base}'s sites follow like`)
	end
	eq(src:find('job.jobId == "LeafBlowing"', 1, true), nil, "leaf blowing's minimum follows like")
	eq(src:find('job.jobId == "GroundsCleanup"', 1, true), nil, "grounds cleanup's minimum follows like")
end)

test("Level 11 (D5): message buttons may open the Wallet and Home; senders may name a path", function()
	local Msgs = require("../src/shared/Config/Messages")
	eq(Msgs.BUTTON_APPS.Bank, true, "the Wallet (app id Bank)")
	eq(Msgs.BUTTON_APPS.Home, true, "Home")
	for id in Msgs.BUTTON_APPS do
		eq(Apps.get(id) ~= nil, true, `{id} is an app`)
	end
	local src = require("@lune/fs").readFile("src/shared/Config/Messages.luau")
	eq(src:find("\tpath: { string }?,", 1, true) ~= nil, true, "Sender.path for Directions outside Main Street")
end)

test("Level 11: Studio plays on its own copy of a save and never writes the real one", function()
	local SaveKeys = require("../src/server/Data/SaveKeys")
	eq(SaveKeys.real(42), "Player_42", "the published game's key, unchanged")
	eq(SaveKeys.session(42, false), "Player_42", "the published game opens the real save")
	eq(SaveKeys.session(42, true), "Studio_Player_42", "Studio opens its copy")
	eq(#SaveKeys.session(9999999999, true) <= 50, true, "within ProfileStore's 50-character keys")
	-- when a copy is made
	eq(SaveKeys.needsCopy({ FirstJoinTime = 0 }), true, "a fresh Studio save is filled")
	eq(SaveKeys.needsCopy({ FirstJoinTime = 123 }), false, "a played copy is kept")
	eq(SaveKeys.needsCopy({ FirstJoinTime = 0, StudioCopiedAt = 5 }), false, "a reset copy stays reset")
	eq(SaveKeys.needsCopy({ FirstJoinTime = 123, StudioRecopy = true }), true, "Fresh copy asked for")
	eq(SaveKeys.needsCopy(nil), false, "no data")
	-- the copy: everything from the real save, nothing shared, nothing left from before
	local real = { DataVersion = 5, TotalXP = 3000, Inventory = { Items = { Mop = { price = 1 } } } }
	local copy: any = { DataVersion = 6, TotalXP = 0, FirstJoinTime = 0, Leftover = true, StudioRecopy = true }
	SaveKeys.fill(copy, real, 777)
	eq(copy.DataVersion, 5, "the real save's version, then migrated as any old save")
	eq(copy.TotalXP, 3000, "its XP")
	eq(copy.Inventory.Items.Mop.price, 1, "its items")
	eq(copy.Leftover, nil, "nothing left from the template")
	eq(copy.StudioCopiedAt, 777, "marked as copied")
	eq(copy.StudioRecopy, nil, "the request is cleared")
	copy.Inventory.Items.Mop.price = 99
	copy.TotalXP = 5
	eq(real.Inventory.Items.Mop.price, 1, "the real save isn't changed through the copy")
	eq(real.TotalXP, 3000, "the real save isn't changed")
	eq((real :: any).StudioCopiedAt, nil, "nothing written into the real save")
	-- migrating the copy moves only the copy to version 6
	eq((Migrations.run(copy)), true, "the copy migrates")
	eq(copy.DataVersion, 6, "the copy is at version 6")
	eq(real.DataVersion, 5, "the real save stays at version 5")
	-- PlayerDataService opens the session key and only reads the real one
	local fs = require("@lune/fs")
	local pds = fs.readFile("src/server/Services/PlayerDataService.luau")
	eq(pds:find("StartSessionAsync(SaveKeys.session(player.UserId, IS_STUDIO, tester ~= nil)", 1, true) ~= nil, true, "session key")
	eq(pds:find("store:GetAsync(SaveKeys.real(player.UserId))", 1, true) ~= nil, true, "the real save is only read")
	local _, sessions = pds:gsub("StartSessionAsync%(", "")
	eq(sessions, 1, "one place opens a save")
	eq(pds:find("\"Player_\"", 1, true), nil, "no other real-key path")
end)

-- Reputation -----------------------------------------------------------------
test("Level 11: the testers' shortcut opens a Level 10 or 11 test save, never the tester's own", function()
	local SaveKeys = require("../src/server/Data/SaveKeys")
	local TesterStart = require("../src/server/Data/TesterStart")
	-- the keys: a test save never shares a key with a real save or Studio's copy
	eq(SaveKeys.session(42, false, true), "Tester_Player_42", "Grind Line Test's test save")
	eq(SaveKeys.session(42, true, true), "Studio_Tester_Player_42", "Studio's test save, apart from both")
	eq(SaveKeys.session(42, false, false), "Player_42", "a tester's own save, unchanged")
	eq(SaveKeys.session(42, false, nil), "Player_42", "everyone else, unchanged")
	eq(#SaveKeys.session(9999999999, true, true) <= 50, true, "within ProfileStore's 50-character keys")
	eq(SaveKeys.testerChoice(42, false) ~= SaveKeys.testerChoice(42, true), true, "Studio's choice kept apart")
	-- who: listed ids only
	eq(TesterStart.isListed("111, 42,7", 42), true, "listed")
	eq(TesterStart.isListed("111,421", 42), false, "a longer id isn't a match")
	eq(TesterStart.isListed(nil, 42), false, "no list: nobody")
	eq(TesterStart.isListed(42, 42), false, "only a text list")
	-- a list longer than one attribute's 50 characters, split across LevelTesters, LevelTesters2...
	eq(TesterStart.listName(1), "LevelTesters", "the first part")
	eq(TesterStart.listName(2), "LevelTesters2", "the second")
	eq(TesterStart.isListed("1111111111,2222222222,3333333333,4444444444" .. "," .. "5555555555", 5555555555), true, "an id in a later part")
	-- a stored choice, checked
	eq(TesterStart.choice({ mode = "Test", level = 11, startId = 5 }).level, 11, "a good choice")
	eq(TesterStart.choice({ mode = "Test", level = 12, startId = 5 }), nil, "only Level 10 or 11")
	eq(TesterStart.choice({ mode = "Hack", level = 11, startId = 5 }), nil, "only Test or Own")
	eq(TesterStart.choice({ mode = "Test", level = 11 }), nil, "needs its start")
	eq(TesterStart.choice("Test"), nil, "not a table")
	local choice = { mode = "Test", level = 11, startId = 900 }
	eq(TesterStart.needsStart({}, choice), true, "a test save never started")
	eq(TesterStart.needsStart({ TesterStart = { StartId = 900 } }, choice), false, "Continue keeps it")
	eq(TesterStart.needsStart({ TesterStart = { StartId = 800 } }, choice), true, "New starts it again")
	-- the start: a template with what a player at the level has
	local template = {
		DataVersion = 6,
		Cash = 0,
		TotalXP = 0,
		UnleveledXP = 0,
		Stars = 0,
		Contacts = {},
		Stats = { JobsCompleted = 0, ByJob = {} },
		Inventory = { Items = {}, Equipped = {} },
		FirstJoinTime = 0,
	}
	for _, level in TesterStart.LEVELS do
		local save: any = { Cash = 99999, Leftover = true, TotalXP = 50, Contacts = { Ortiz = {} } }
		local c = { mode = "Test", level = level, startId = level * 10 }
		local slots = { CruiserBicycle = Items.get("CruiserBicycle").slot }
		TesterStart.fill(save, c, { template = template, xpToNext = Levels.XP_TO_NEXT, npcs = NPCs, slots = slots }, 1000)
		eq(Levels.ofData(save).level, level, `Level {level} exactly`)
		eq(Levels.ofData(save).xpIntoLevel, 0, "at its start")
		eq(save.Leftover, nil, "nothing left from before")
		eq(save.Cash, TesterStart.START[level].cash, "the start's cash")
		eq(save.Contacts.Ortiz, nil, "Westbridge's customers aren't met: the introductions bring them")
		local met = 0
		for id, npc in NPCs do
			if npc.district == nil and npc.levelRequired <= level then
				met += 1
				eq(save.Contacts[id] ~= nil, true, `{id} met by Level {level}`)
				eq(save.Contacts[id].jobsDone, 1, `{id}: one finished job`)
			elseif npc.district == nil then
				eq(save.Contacts[id], nil, `{id} not open yet`)
			end
		end
		eq(met >= 15, true, "Maplewood's customers")
		eq(save.Stats.JobsCompleted >= met, true, "at least a job each")
		eq(save.Stars, save.Stats.JobsCompleted, "stars from finished jobs")
		eq(save.Inventory.Items.CruiserBicycle ~= nil, true, "the bicycle, to reach Westbridge")
		eq(save.Inventory.Equipped.Transport, "CruiserBicycle", "in use")
		eq(save.TesterStart.Level, level, "marked as a test save")
		eq(TesterStart.needsStart(save, c), false, "and not started again on the next join")
		eq(save.FirstJoinTime, 0, "a new save, so the game greets it as one")
	end
	eq(next(template.Contacts), nil, "the template is never changed")
	eq(next(template.Inventory.Items), nil, "nothing shared with the template")
	-- the template has every table the start fills
	local fs = require("@lune/fs")
	local src = fs.readFile("src/server/Data/Template.luau")
	for _, field in { "Contacts = {}", "ByJob = {}", "Items = {}", "Equipped = {}" } do
		eq(src:find(field, 1, true) ~= nil, true, `the template's {field}`)
	end
	-- the live game: nobody is a tester, so every save opens as before
	local service = fs.readFile("src/server/Services/TesterSaveService.luau")
	eq(service:find("return IS_STUDIO or game.PlaceId == TEST_PLACE_ID", 1, true) ~= nil, true, "Grind Line Test and Studio only")
	eq(service:find("local TEST_PLACE_ID = 120349618372230", 1, true) ~= nil, true, "Grind Line Test's place")
	eq(service:find("for i = 1, TesterStart.LIST_PARTS do", 1, true) ~= nil, true, "every part of the list is read")
	local pds = fs.readFile("src/server/Services/PlayerDataService.luau")
	eq(pds:find("SaveKeys.session(player.UserId, IS_STUDIO, tester ~= nil)", 1, true) ~= nil, true, "the test save only when chosen")
	eq(pds:find("IS_STUDIO and tester == nil and not fillStudioCopy", 1, true) ~= nil, true, "a Studio test save is never a copy")
end)

test("the planted beds are realistic (2026-12-24, block flowers in 2 Plays of 3): drawn once the plants are here", function()
	local src = require("@lune/fs").readFile("src/client/Controllers/WorkController.luau")
	local fn = src:match("local function waitForPlants%(%)(.-)\nend\n")
	eq(fn ~= nil, true, "waitForPlants")
	eq(fn:find("os.clock() + PLANTS_WAIT", 1, true) ~= nil, true, "never for ever")
	eq(fn:find("{ TALL_FLOWERS, LOW_FLOWERS }", 1, true) ~= nil, true, "every plant a bed has")
	-- asked for after the wait, so a bed somebody started weeding meanwhile isn't drawn in flower
	local waited = src:find("\t\twaitForPlants()\n", 1, true)
	local asked = src:find('Net.func("GetWork"):InvokeServer()', 1, true)
	eq(waited ~= nil and asked ~= nil and waited < asked, true, "then what's planted")
	eq(src:find('Net.func("GetWork"):InvokeServer()', asked + 1, true), nil, "asked for in one place")
	-- (Config/Props `single` marks a plant forClients: PropService puts it in PropMeshes)
	local props = require("@lune/fs").readFile("src/shared/Config/Props.luau")
	for _, list in { "TALL_FLOWERS", "LOW_FLOWERS" } do
		for name in src:match("local " .. list .. " = (%b{})"):gmatch('"(%w+)"') do
			eq(props:find(`\t{name} = single("{name}"`, 1, true) ~= nil, true, `{name}: sent to every player`)
		end
	end
end)

test("the planted beds are realistic: a flower drawn too early changes to its plant when that comes", function()
	local src = require("@lune/fs").readFile("src/client/Controllers/WorkController.luau")
	local make = src:match("local function makeFlower%(.-\nend\n")
	eq(make ~= nil, true, "makeFlower")
	local noted = make:find("early[flower] = { kind = kind, tall = tall }", 1, true)
	local blocks = make:find("FLOWER_MIDDLE", 1, true)
	eq(noted ~= nil and blocks ~= nil and noted > blocks, true, "every block flower is noted")
	eq(make:find("correctEarly()", noted, true) ~= nil, true, "and watched for")
	local fn = src:match("local function correctEarly%(%)(.-)\nend\n")
	eq(fn ~= nil, true, "correctEarly")
	eq(fn:find("while next(early) do", 1, true) ~= nil, true, "until every one is realistic")
	eq(fn:find("os.clock", 1, true), nil, "however late the plants are")
	eq(fn:find("if not flower.Parent then", 1, true) ~= nil, true, "a flower that's gone is forgotten")
	eq(fn:find("blocks:Destroy()", 1, true) ~= nil, true, "the blocks go")
	-- as grown and as watered as it was
	for _, name in { "Bloom", "Grown" } do
		eq(fn:find(`flower:GetAttribute("{name}")`, 1, true) ~= nil, true, `{name} put back`)
		local set = src:match("local function setBloom%(.-\nend\n")
		local at = set:find(`flower:SetAttribute("{name}"`, 1, true)
		eq(at ~= nil and at < set:find('if plant:GetAttribute("Mesh")', 1, true), true, `{name} kept for both looks`)
	end
end)

test("Q-T8: every server starts with the garden beds planted, and Gardening is unchanged", function()
	local fs = require("@lune/fs")
	local src = fs.readFile("src/server/Services/JobService.luau")
	local startAt = src:find("function JobService.Start()", 1, true)
	local plantAt = src:find("\tplantGardens() -- (Q-T8)", 1, true)
	local getWorkAt = src:find("Net.func(\"GetWork\").OnServerInvoke", 1, true)
	eq(startAt ~= nil and plantAt ~= nil and getWorkAt ~= nil, true, "planted in Start")
	eq(plantAt > startAt and plantAt < getWorkAt, true, "before anyone can ask for the finished work")
	local fn = src:match("local function plantGardens%(%)(.-)\nend\n")
	eq(fn ~= nil, true, "plantGardens")
	eq(fn:find("site.jobType ~= \"Gardening\" or kept[id]", 1, true) ~= nil, true, "Gardening sites only, never over kept work")
	-- (Julie, 2026-12-24) and the marked beds at the Westbridge houses, which are never a job site
	eq(fn:find("local beds = markedBeds()", 1, true) ~= nil, true, "the marked beds too")
	local marked = src:match("local function markedBeds%(%)(.-)\nend\n")
	eq(marked:find('GetAttribute("StartsPlanted") == "Gardening"', 1, true) ~= nil, true, "Residential's marker")
	eq(marked:find("sites[", 1, true) == nil and marked:find("siteByAddress", 1, true) == nil, true, "never a place a call can go")
	eq(fn:find("sites[id] = ", 1, true), nil, "nor made one here")
	eq(fn:find("startWork(job, site)", 1, true) ~= nil, true, "laid out as the job lays it out")
	eq(fn:find("kept[id] = done", 1, true) ~= nil, true, "kept like a finished job's work")
	eq(fn:find("Instance.new", 1, true), nil, "nothing placed in the world")
	-- the job itself: same pay, work and cells
	local g = Jobs.Gardening
	eq(g.pay, 50, "pay")
	eq(g.xp, 25, "XP")
	eq(#g.steps, 4, "weeds, leaves, plant, water")
	eq(g.steps[3].kind, "Plant", "planting")
	eq(g.steps[3].cellSize, 2, "a flower every 2 studs")
	eq(g.steps[3].coverage, 1, "every free cell")
	eq(g.lasting ~= false, true, "its finished work stays")
end)

test("Level 11: a customer is only ever Mr., Mrs. or Ms. and their surname (Julie, 2026-12-19)", function()
	local Texts = require("../src/shared/Config/MessageTexts")
	-- every customer's surname (the last word of their name), and the first names in use
	local surnames, firstNames = {}, {}
	for _, npc in NPCs do
		local words = {}
		for w in npc.displayName:gmatch("%S+") do
			table.insert(words, w)
		end
		surnames[words[#words]] = true
		if #words > 1 and not words[1]:find("%.$") then
			firstNames[words[1]] = true -- (a name written without a title, e.g. a Maplewood one)
		end
	end
	local function check(text: string, where: string)
		for name in surnames do
			local at = 1
			while true do
				local i, j = text:find("%f[%a]" .. name .. "%f[%A]", at)
				if not i then
					break
				end
				local before = text:sub(math.max(1, i - 5), i - 1)
				local titled = before:find("Mrs%. $") or before:find("Mr%. $") or before:find("Ms%. $")
				local business = text:sub(j + 1, j + 7) == " Lumber" -- Sawyer Lumber, the business
				eq(titled ~= nil or business, true, `{where}: "{name}" with its title`)
				at = j + 1
			end
		end
		for name in firstNames do
			eq(text:find("%f[%a]" .. name .. "%f[%A]") == nil, true, `{where}: no first name ({name})`)
		end
	end
	local function walk(value: any, where: string)
		if type(value) == "string" then
			check(value, where)
		elseif type(value) == "table" then
			for k, v in value do
				walk(v, `{where}.{tostring(k)}`)
			end
		end
	end
	-- every customer, Maplewood's included (Ms. Shah, Ms. Reed and Ms. Harper, 2026-12-19): no
	-- first name and no "Miss"
	for id, npc in NPCs do
		eq(
			npc.displayName:match("^Mrs?%. %u%a+$") ~= nil or npc.displayName:match("^Ms%. %u%a+$") ~= nil,
			true,
			`{id}: "{npc.displayName}"`
		)
		walk(npc.lines, id)
		walk(npc.needs, id)
	end
	check(Texts.WESTBRIDGE_WELCOME.text, "the welcome")
	for _, entry in Texts.WESTBRIDGE_INTROS do
		check(entry.text, `the introduction of {entry.about[1]}`)
	end
	for id, text in Texts.INTROS do
		check(text, `the introduction of {id}`)
	end
	-- the first names and titles these three used to have
	local said = {}
	local function collect(value: any)
		if type(value) == "string" then
			table.insert(said, value)
		elseif type(value) == "table" then
			for _, v in value do
				collect(v)
			end
		end
	end
	for _, npc in NPCs do
		table.insert(said, npc.displayName)
		collect(npc.lines)
		collect(npc.needs)
	end
	collect(Texts.INTROS)
	local all = table.concat(said, "\n")
	for _, old in { "Priya", "Miss " } do
		eq(all:find(old, 1, true), nil, `nobody is called "{old}" any more`)
	end
end)

-- (2026-12-19, Julie's conditions for publishing version 6) A save update is all or nothing: a
-- step that fails leaves the save exactly as it was loaded.
test("a save update is all or nothing: a failed step leaves the save as it was", function()
	local fs = require("@lune/fs")
	local V5Start = require("../src/server/Data/V5Start")
	local save = { DataVersion = 1, Cash = 10, Stats = { ByJob = { Gardening = 2 } }, Keep = { 1, 2 } }
	local original = V5Start.deepCopy(save)
	local steps = {
		[1] = function(d)
			d.Cash = 999
			d.Stats.ByJob.Gardening = 0
			d.Added = true
		end,
		[2] = function(d)
			d.Keep = nil
			error("boom", 0)
		end,
	}
	local ok, msg = Migrations.run(save, steps, 3)
	eq(ok, false, "refused")
	eq(msg ~= nil and msg:find("left as it was", 1, true) ~= nil and msg:find("boom", 1, true) ~= nil, true, msg)
	eq(#V5Start.differences(original, save), 0, "not a single change, not even the first step's")
	-- a missing step: the same
	local ok2 = Migrations.run(save, { [1] = steps[1] }, 3)
	eq(ok2, false, "a missing step is refused")
	eq(#V5Start.differences(original, save), 0, "and changes nothing")
	-- when every step finishes, the save takes all of it, removals included
	steps[2] = function(d)
		d.Keep = nil
	end
	local top = save
	eq((Migrations.run(save, steps, 3)), true, "all steps")
	eq(save == top and save.DataVersion == 3 and save.Cash == 999 and save.Added == true and save.Keep == nil, true, "the result, in the same table")
	-- PlayerDataService: a failed update ends the session with the save unchanged, and says so
	local src = fs.readFile("src/server/Services/PlayerDataService.luau")
	eq(src:find("player:Kick(if newer then MSG_NEWER_DATA else MSG_LOAD_FAILED)", 1, true) ~= nil, true, "the right message")
end)

-- (2026-12-19, for QA's SAVE_FORMAT_V6_CHECK.md Part B) Studio's version 5 start: the save update
-- from 5 to 6 runs at load on a version 5 save, and changes nothing but the version and the XP set
-- aside.
test("Studio's version 5 start: the 5 -> 6 update runs on it and changes nothing else", function()
	local fs = require("@lune/fs")
	local V5Start = require("../src/server/Data/V5Start")
	-- the real template (it requires Migrations by its Studio path)
	local Template = require("@lune/luau").load(fs.readFile("src/server/Data/Template.luau"), {
		debugName = "Template",
		environment = {
			script = { Parent = { Migrations = Migrations } },
			require = function(m)
				return m
			end,
		},
	})()
	eq(Template.DataVersion, 6, "the template is version 6 (Lune runs as version 6)")
	-- the attribute (at most 50 characters)
	eq(V5Start.parse("xp=4000").xp, 4000, "xp=")
	eq(V5Start.parse(2745).xp, 2745, "a bare number")
	eq(V5Start.parse("5745").xp, 5745, "a number as text")
	local s = V5Start.parse("xp=4000 cash=1234 stars=12 fail") :: any
	eq(s.cash == 1234 and s.stars == 12 and s.fail == true, true, "cash, stars, fail")
	eq(V5Start.parse("cash=10"), nil, "no XP: no start")
	eq(V5Start.parse("xp=4000 teleport"), nil, "an unknown word: no start")
	eq(V5Start.parse(nil) == nil and V5Start.parse(true) == nil, true, "nothing")
	eq(#V5Start.ATTRIBUTE <= 50, true, "a short name")
	local function context()
		local slots = {}
		for _, id in V5Start.SAMPLE.items do
			eq(Items.get(id) ~= nil, true, `{id} is an item`)
			slots[id] = Items.get(id).slot
		end
		local wear
		for _, item in Lifestyle.forSale() do
			if item.category == "Clothing" and item.wear and (wear == nil or item.id < wear.id) then
				wear = { slot = item.wear, id = item.id }
			end
		end
		eq(wear ~= nil, true, "a piece of clothing to wear")
		return {
			template = Template,
			slots = slots,
			contact = { id = "Henderson", job = NPCs.Henderson.jobs[1] },
			wear = wear,
			furniture = { home = Lifestyle.FIRST_HOME, spot = "Bed", id = "SampleBed" },
			achievement = "FirstJob",
		}
	end
	-- QA's A1 totals: each moves to version 6 with only the version, the XP set aside and (2026-12-20)
	-- the curve move's credit changed
	local CREDIT = { 0, 0, 0, 0, 0, 0, 0, 40, 300, 780, 880, 880 }
	for _, xp in { 0, 1344, 1345, 2744, 2745, 2746, 5745, 50000 } do
		local data = {}
		V5Start.fill(data, V5Start.parse(`xp={xp}`) :: any, context(), 1000000)
		eq(data.DataVersion == 5 and data.UnleveledXP == nil and data.TotalXP == xp, true, `{xp}: a version 5 save`)
		eq(data.Inventory.Items.CruiserBicycle ~= nil and next(data.Wardrobe.Worn) ~= nil, true, `{xp}: things to keep`)
		local before = V5Start.deepCopy(data)
		eq((Migrations.run(data)), true, `{xp}: updated`)
		local changed = V5Start.differences(before, data)
		local set = math.max(0, xp - Migrations.LEVEL_11_STARTS_AT)
		local was = math.min(Migrations.levelOn(Migrations.CURVE_BEFORE, xp), 11)
		local want =
			{ "DataVersion: 5 -> 6", `UnleveledXP: nil -> {set}`, `CurveCreditXP: nil -> {CREDIT[was]}` }
		table.sort(want)
		eq(
			table.concat(changed, " | "),
			table.concat(want, " | "),
			`{xp}: only the version, the XP set aside and the credit`
		)
		local info = Levels.ofData(data)
		eq(info.level, was, `{xp}: the level it had, never past Level 11 from old XP`)
	end
	-- "fail": the update stops half way and the save is exactly as it was
	local data = {}
	V5Start.fill(data, V5Start.parse("xp=4000 fail") :: any, context(), 1000000)
	local before = V5Start.deepCopy(data)
	local ok = Migrations.run(data, V5Start.failingSteps(Migrations.STEPS))
	eq(ok, false, "refused")
	eq(#V5Start.differences(before, data), 0, "the save exactly as it was")
	-- "full": a pro item in every tool slot and every skill, and still only the version changes
	local full = V5Start.parse("xp=4000 full") :: any
	eq(full.full == true and full.fail == false, true, "full")
	eq(V5Start.parse("xp=4000").full, false, "not full unless asked")
	local ctx = context()
	ctx.tools = { ProLeafBlower = Items.get("ProLeafBlower").slot }
	local skillIds = {}
	for _, skill in Skills.LIST do
		table.insert(skillIds, skill.id)
	end
	ctx.skills = skillIds
	data = {}
	V5Start.fill(data, full, ctx, 1000000)
	for _, skill in Skills.LIST do
		eq((data.SkillXP[skill.id] or 0) >= 200, true, `full: {skill.id} has XP`)
	end
	eq(data.SkillXP.Landscaping, 600, "full: a sample skill's XP kept")
	before = V5Start.deepCopy(data)
	eq((Migrations.run(data)), true, "full: updated")
	eq(
		table.concat(V5Start.differences(before, data), " | "),
		"CurveCreditXP: nil -> 880 | DataVersion: 5 -> 6 | UnleveledXP: nil -> 1255",
		"full: only the version, the XP set aside and the credit"
	)
	local pdsFull = fs.readFile("src/server/Services/PlayerDataService.luau")
	eq(pdsFull:find("and not Inventory.isCosmetic(item)\n\t\t\t\tand not Inventory.isFitted(item)", 1, true) ~= nil, true, "full: tools by Data/Inventory's rule")
	-- the differences say where and what
	local d = V5Start.differences({ a = 1, b = { c = 2 }, x = 9 }, { a = 1, b = { c = 3 }, y = 1, x = 9 }, { x = true })
	eq(table.concat(d, " | "), "b.c: 2 -> 3 | y: nil -> 1", "paths, before and after")
	-- PlayerDataService: only in Studio, never on a tester's save, and before the update
	local src = fs.readFile("src/server/Services/PlayerDataService.luau")
	local load = src:match("local function onPlayerAdded(.-)\nend\n") or ""
	local a1 = load:find("local v5 = if IS_STUDIO and tester == nil then studioV5Start(profile) else nil", 1, true)
	local a2 = load:find("Migrations.run(profile.Data", 1, true)
	eq(a1 ~= nil and a2 ~= nil and a1 < a2, true, "Studio only, before the update")
	eq(src:find("ServerStorage:GetAttribute(V5Start.ATTRIBUTE)", 1, true) ~= nil, true, "from ServerStorage's attribute")
end)

test("Studio's made-up receipts and refused save: what they read, and only in Studio (QA, 2026-12-19)", function()
	local fs = require("@lune/fs")
	local StudioReceipt = require("../src/server/Data/StudioReceipt")
	local s = StudioReceipt.parse("send") :: any
	eq(s ~= nil and s.id == nil and s.twice == false and s.leave == false, true, "send: the defaults")
	s = StudioReceipt.parse("") :: any
	eq(s ~= nil and s.product == nil and s.wallpaper == nil, true, "nothing: the defaults too")
	s = StudioReceipt.parse("id=a1 wallpaper=VinylFire twice leave") :: any
	eq(s.id == "a1" and s.wallpaper == "VinylFire" and s.twice and s.leave, true, "every word")
	s = StudioReceipt.parse("product=12345 user=99") :: any
	eq(s.product == 12345 and s.user == 99, true, "a product and a player by number")
	eq(StudioReceipt.parse("product=abc"), nil, "a product must be a number")
	eq(StudioReceipt.parse("user=-3"), nil, "so must a player")
	eq(StudioReceipt.parse("id=has space"), nil, "an id is one word")
	eq(StudioReceipt.parse("id=" .. string.rep("x", 41)), nil, "at most 40 characters")
	eq(StudioReceipt.parse("id=a;b"), nil, "letters, digits, - and _ only")
	eq(StudioReceipt.parse("wallpaper=VinylFire product=1"), nil, "not both")
	eq(StudioReceipt.parse("refund"), nil, "an unknown word")
	eq(StudioReceipt.parse(5), nil, "not text")
	eq(#StudioReceipt.summary(string.rep("y", 40), "NotProcessedYet", 12.34) <= 50, true, "the summary fits 50")
	eq(StudioReceipt.summary("a1", "PurchaseGranted", 0.42), "a1: PurchaseGranted 0.4s", "the summary")
	-- wired only in Studio: DevService connects it after its IsStudio return, and the refused save
	-- is read only when IS_STUDIO
	local dev = fs.readFile("src/server/Services/DevService.luau")
	local start = dev:find("function DevService.Start()", 1, true) :: number
	local gate = dev:find("if not RunService:IsStudio() then\n\t\treturn\n\tend", start, true)
	local watch = dev:find("GetAttributeChangedSignal(StudioReceipt.ATTRIBUTE)", 1, true)
	eq(gate ~= nil and watch ~= nil and watch > (gate :: number), true, "the receipts are connected after the Studio check")
	eq(dev:find("GetAttributeChangedSignal(StudioReceipt.SAVE_FAIL)", 1, true) ~= nil, true, "and the refused save's note")
	eq(dev:find("WallpaperService.processReceipt, receipt", 1, true) ~= nil, true, "through the game's own handler")
	local pds = fs.readFile("src/server/Services/PlayerDataService.luau")
	eq(
		pds:find("if IS_STUDIO and ServerStorage:GetAttribute(StudioReceipt.SAVE_FAIL) == true then", 1, true) ~= nil,
		true,
		"PlayerDataService reads StudioSaveFail only in Studio"
	)
	local _, reads = pds:gsub("StudioReceipt%.", "")
	eq(reads, 1, "and only there")
end)

test("the testers' save shortcut is hidden while seated in a vehicle (QA's driving retest, finding 2)", function()
	local src = require("@lune/fs").readFile("src/client/Controllers/TesterController.luau")
	local built = src:match("local function build%(%)(.-)\nend\n") or ""
	eq(built:find('player:GetAttributeChangedSignal("DrivingRole"):Connect(seated)', 1, true) ~= nil, true, "follows DrivingRole")
	eq(built:find("toggle.Visible = not inVehicle", 1, true) ~= nil, true, "the button hides while seated")
	eq(built:find("panel.Visible = false", 1, true) ~= nil, true, "the panel closes")
	local driving = require("@lune/fs").readFile("src/client/Controllers/DrivingController.luau")
	eq(driving:find('"DrivingRole", kind)', 1, true) ~= nil and driving:find('"DrivingRole", nil)', 1, true) ~= nil, true, "DrivingController sets and clears DrivingRole")
end)

test("the Player's attributes stay within Roblox's 1,024 bytes (2026-12-19)", function()
	local fs = require("@lune/fs")
	local PlayerAttributes = require("../src/shared/Util/PlayerAttributes")
	-- the list's worst case, with the margin
	eq(PlayerAttributes.LIMIT, 1024, "Roblox's total")
	eq(PlayerAttributes.BUDGET <= PlayerAttributes.LIMIT - 128, true, "a margin of at least 128 bytes")
	local server, client = PlayerAttributes.worstCase("server"), PlayerAttributes.worstCase("client")
	eq(server <= client and client <= PlayerAttributes.BUDGET, true, `within the budget ({server} on the server, {client} on a player's own screen, of {PlayerAttributes.BUDGET})`)
	local seen = {}
	for _, entry in PlayerAttributes.LIST do
		eq(seen[entry.name], nil, `{entry.name} listed once`)
		seen[entry.name] = true
		eq(#entry.name <= 50, true, `{entry.name}: a short name`)
		eq(entry.kind ~= "string" or (entry.maxLength ~= nil and entry.maxLength <= 50), true, `{entry.name}: a string's longest value`)
	end
	-- every Player attribute any script writes is listed, and none is made from a pattern
	local function walk(dir: string, out: { string })
		for _, name in fs.readDir(dir) do
			local p = `{dir}/{name}`
			if fs.isDir(p) then
				walk(p, out)
			elseif name:match("%.luau$") then
				table.insert(out, p)
			end
		end
		return out
	end
	local writes, found = 0, {}
	for _, file in walk("src", {}) do
		local source = fs.readFile(file)
		for _, pattern in {
			'[%w_]*[Pp]layer:SetAttribute%(%s*"([^"]+)"',
			'[Pp]layer%.SetAttribute,%s*[%w_.]+,%s*"([^"]+)"',
			'mark%(player,%s*"([^"]+)"',
			'PlayerAttributes%.set%([%w_]+,%s*"([^"]+)"',
			'set%(player,%s*"([^"]+)"',
		} do
			for name in source:gmatch(pattern) do
				writes += 1
				found[name] = true
				eq(PlayerAttributes.find(name) ~= nil, true, `{file}: "{name}" is in Util/PlayerAttributes`)
			end
		end
		eq(source:find("[Pp]layer:SetAttribute%(%s*`") == nil, true, `{file}: no Player attribute made from a pattern`)
		if file:find("ClothingLoader", 1, true) then
			for name in source:gmatch('note%("([^"]+)"') do
				writes += 1
				found[name] = true
				eq(PlayerAttributes.find(name) ~= nil, true, `ClothingLoader: "{name}" is in Util/PlayerAttributes`)
			end
		end
	end
	eq(writes >= #PlayerAttributes.LIST, true, `the writes found ({writes})`)
	-- and the list stays honest: a name nothing writes any more comes off it, freeing its room
	for _, entry in PlayerAttributes.LIST do
		eq(found[entry.name], true, `{entry.name} ({entry.owner}) is still written somewhere`)
	end
	-- the two unread groups are gone
	local pds = fs.readFile("src/server/Services/PlayerDataService.luau")
	local inventory = fs.readFile("src/server/Services/InventoryService.luau")
	eq(pds:find("SkillXP_{", 1, true), nil, "no SkillXP_ attributes")
	eq(inventory:find("Equip_{", 1, true), nil, "no Equip_ attributes")
	-- Gameplay's services write only through `set`
	for _, file in { "PlayerDataService", "InventoryService", "MovementService" } do
		local source = fs.readFile(`src/server/Services/{file}.luau`)
		eq(source:find("player:SetAttribute(", 1, true), nil, `{file}: only through PlayerAttributes.set`)
	end
	local publish = pds:match("local function publishAttributes(.-)\nend\n") or ""
	eq(publish:find("set(player, \"Cash\", data.Cash)", 1, true) ~= nil, true, "publishAttributes through set")
	eq(pds:find('PlayerAttributes.set(player, "DataLoaded", true)', 1, true) ~= nil, true, "DataLoaded through set")
	-- `set` on a Player that refuses past 1,024 bytes: never throws, warns once, keeps the old value
	local function fakePlayer()
		local attrs: { [string]: any } = {}
		local p = { Name = "Tester", attrs = attrs }
		function p.GetAttribute(_, name)
			return attrs[name]
		end
		function p.SetAttribute(_, name, value)
			local was = attrs[name]
			attrs[name] = value
			if PlayerAttributes.estimate(attrs) > 1024 then
				attrs[name] = was
				error("Attribute total payload exceeds 1024 bytes", 0)
			end
		end
		return p
	end
	local p = fakePlayer()
	eq(PlayerAttributes.set(p :: any, "Cash", 5), true, "set")
	eq(p.attrs.Cash, 5, "the value")
	p.attrs.Filler = string.rep("x", 980) -- 996 bytes with Cash: no room for Stars
	eq(PlayerAttributes.set(p :: any, "Stars", 3), false, "refused, without throwing")
	eq(p.attrs.Stars, nil, "nothing written")
	eq(PlayerAttributes.set(p :: any, "Cash", 5), true, "the same value is never rewritten")
	eq(PlayerAttributes.set(p :: any, "Cash", 6), true, "a change within the room left")
	-- every listed attribute at its worst fits the fake Player, with the margin to spare
	local q = fakePlayer()
	for _, entry in PlayerAttributes.LIST do
		local value = if entry.kind == "string" then string.rep("x", entry.maxLength or 50) elseif entry.kind == "boolean" then true else 1e9
		eq(PlayerAttributes.set(q :: any, entry.name, value), true, `{entry.name} fits`)
	end
	eq(PlayerAttributes.estimate(q.attrs) <= PlayerAttributes.BUDGET, true, "all of them within the budget")
	-- `update` refreshes the attributes under a pcall, so nothing after a landed change can stop the
	-- caller: a job completion, a purchase, a Robux receipt (WallpaperService.processReceipt)
	local updateFn = pds:match("function PlayerDataService%.update(.-)\nend\n") or ""
	eq(updateFn:find("local ok, err = pcall(publishAttributes, player, profile.Data)", 1, true) ~= nil, true, "update: under a pcall")
	eq(updateFn:find("\n\tpublishAttributes(player", 1, true), nil, "update: no bare publishAttributes")
	local wallpaper = fs.readFile("src/server/Services/WallpaperService.luau")
	local receipt = wallpaper:match("local function processReceipt(.-)\nend\n") or ""
	eq(receipt:find("SetAttribute", 1, true), nil, "the receipt handler writes no attribute itself")
	eq(receipt:find("PlayerDataService.update(player", 1, true) ~= nil and receipt:find("PlayerDataService.confirmSaved(player", 1, true) ~= nil, true, "the receipt goes through update, then confirmSaved")
end)

test('version 6 is published (Julie, 2026-12-19 late: "publish level 11 and 12")', function()
	local luau = require("@lune/luau")
	local Migrations = require("../src/server/Data/Migrations")
	local TesterStart = require("../src/server/Data/TesterStart")
	eq(Levels.V6_APPROVED, true, "approved (Config/Levels)")
	eq(Migrations.V6_APPROVED, true, "approved (Data/Migrations)")
	eq(Levels.V6, true, "Lune runs as version 6")
	eq(Levels.MAX_LEVEL, 12, "Lune: levels to 12")
	eq(Migrations.CURRENT_VERSION, 6, "Lune: version 6")
	-- each module run as a Roblox server would run it: in Studio, and published. `old` runs it as
	-- the last version 5 build did (V6_APPROVED false), for what an older server does.
	local function load(path: string, isStudio: boolean, old: boolean?): any
		local game = {
			GetService = function(_, name)
				assert(name == "RunService", "only RunService")
				return {
					IsStudio = function()
						return isStudio
					end,
				}
			end,
		}
		local env = {
			game = game,
			typeof = function(v)
				return if v == game then "Instance" else typeof(v)
			end,
		}
		local source = require("@lune/fs").readFile(path)
		if old then
			local swapped, n = source:gsub("%.V6_APPROVED = true", ".V6_APPROVED = false")
			assert(n == 1, "one switch")
			source = swapped
		end
		return luau.load(source, { debugName = path, environment = env })()
	end
	local studioLevels = load("src/shared/Config/Levels.luau", true)
	local liveLevels = load("src/shared/Config/Levels.luau", false)
	local studioMigrations = load("src/server/Data/Migrations.luau", true)
	local liveMigrations = load("src/server/Data/Migrations.luau", false)
	local oldMigrations = load("src/server/Data/Migrations.luau", false, true)
	eq(studioLevels.MAX_LEVEL, 12, "Studio: levels to 12")
	eq(studioMigrations.CURRENT_VERSION, 6, "Studio: version 6")
	eq(liveLevels.MAX_LEVEL, 12, "published: levels to 12, as in Studio")
	eq(liveMigrations.CURRENT_VERSION, 6, "published: version 6, as in Studio")
	eq(oldMigrations.CURRENT_VERSION, 5, "the last version 5 build: version 5")
	-- a published server moves a version 5 save to version 6 (the banked-XP rule)
	local save = { DataVersion = 5, TotalXP = 4000 }
	eq(liveMigrations.run(save), true, "a version 5 save loads on a published server")
	eq(save.DataVersion, 6, "and moves to version 6")
	eq(liveLevels.ofData(save).level, 11, "4,000 XP: Level 11")
	eq(liveLevels.ofData(save).xpIntoLevel, 0, "at its start: past Level 10 counts up to the full 1,400")
	-- once moved, the last version 5 build refuses it, and changes nothing
	local moved = { DataVersion = 6, TotalXP = 4000, UnleveledXP = save.UnleveledXP }
	local ok, message = oldMigrations.run(moved)
	eq(ok, false, "a version 5 build refuses a version 6 save")
	eq(
		(message or ""):find("is newer than server version", 1, true) ~= nil,
		true,
		"as newer (the player is told the server is out of date)"
	)
	eq(moved.DataVersion, 6, "the save is left as it was")
	eq(moved.UnleveledXP, save.UnleveledXP, "nothing in it changed")
	-- the six-level window: published as in Studio
	local callsSource = require("@lune/fs").readFile("src/shared/Config/Calls.luau")
	local function calls(levels: any): any
		return luau.load(
			(
				callsSource:gsub(
					'local Levels = if script then require%(script%.Parent%.Levels%) else %(require :: any%)%("%./Levels"%)',
					"local Levels = ..."
				)
			),
			{ debugName = "Calls" }
		)(levels)
	end
	local liveCalls, studioCalls = calls(liveLevels), calls(studioLevels)
	eq(liveCalls.WINDOW, true, "published: the window")
	eq(studioCalls.WINDOW, true, "Studio: the window")
	eq(liveCalls.inWindow(1, 10), false, "published: Level 10's calls are from Levels 5–10")
	eq(liveCalls.belowWindow(1, 10), true, "published: Level 1's work is below Level 10's window")
	-- the testers' shortcut: Levels 10 and 11 where the server has them (never 12: Julie plays it)
	eq(table.concat(TesterStart.levelsUpTo(10), ","), "10", "a server to Level 10: only Level 10")
	eq(table.concat(TesterStart.levelsUpTo(liveLevels.MAX_LEVEL), ","), "10,11", "published: 10 and 11")
	local service = require("@lune/fs").readFile("src/server/Services/TesterSaveService.luau")
	eq(service:find("TesterStart.levelsUpTo(Levels.MAX_LEVEL)", 1, true) ~= nil, true, "the panel's levels")
	eq(
		service:find("or (level :: number) > Levels.MAX_LEVEL then", 1, true) ~= nil,
		true,
		"New refuses a level above it"
	)
end)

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

test("Robux prices use Roblox's Robux icon, never R$ (Julie, 2026-12-18)", function()
	local icon = utf8.char(0xE002)
	eq(Format.ROBUX_ICON, icon, "U+E002, drawn by Roblox's fonts")
	eq(Format.robux(5), `{icon} 5`)
	eq(Format.robux(150), `{icon} 150`)
	eq(Format.robux(1500), `{icon} 1,500`)
	-- every place a Robux price is shown goes through Format.robux
	local fs = require("@lune/fs")
	local SHOWN = {
		"src/shared/Config/Wallpapers.luau",
		"src/shared/Config/IconPacks.luau",
		"src/shared/Config/Items.luau",
		"src/client/Controllers/WallpaperApp.luau",
		"src/client/Controllers/UnlockController.luau",
	}
	for _, path in SHOWN do
		for line in fs.readFile(path):gmatch("[^\n]+") do
			if not line:match("^%s*%-%-") then
				eq(line:find("R$", 1, true), nil, `{path}: {line}`)
			end
		end
	end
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

-- Dog walking -----------------------------------------------------------------
test("window cleaning", function()
	local job = Jobs.WindowCleaning
	local kinds = {}
	for _, step in job.steps do
		table.insert(kinds, `{step.kind}/{step.tool}`)
		eq(step.surface, "Window", "on the glass")
		eq(
			step.pace ~= nil and step.pace < step.maxPerSecond,
			true,
			"the stroke pace stays under the speed limit"
		)
	end
	eq(table.concat(kinds, ","), "Grime/Washer,Squeegee/Squeegee", "wash, then squeegee")
	eq(job.steps[2].sameSpotsAs, 1, "the squeegee wipes the washed spots")
	-- A house pane (3 x 4.9 studs) gets a few spots; a shop window a row of them.
	eq(#Windows.cells(3, 4.9, 1.5), 6, "2 across, 3 up")
	eq(#Windows.cells(23.1, 6.3, 1.5), 15 * 4, "a display window")
	local first = Windows.cells(3, 4.9, 1.5)[1]
	eq(math.abs(first[1] + 0.75) < 1e-9 and first[2] < 0, true, "cells start bottom left")
	-- Panes are taken nearest the front first, whole, up to the most spots a job has.
	local chosen = Windows.choose({ 6, 6, 40, 6 }, { 5, 1, 3, 9 }, 20)
	eq(table.concat(chosen, ","), "2,1,4", "the near panes that fit, the big one skipped")
	eq(#Windows.choose({ 120 }, { 1 }, 90), 1, "always at least one pane")
	-- Every window customer's building is a house or listed; nobody in a second-floor unit.
	for id, npc in NPCs do
		if table.find(npc.jobs, "WindowCleaning") then
			eq(npc.kind ~= "Apartment", true, `{id}: no apartment window jobs (2B is upstairs)`)
			if npc.kind ~= "Homeowner" then
				eq(Windows.BUILDINGS[npc.address] ~= nil, true, `{id}'s building is listed`)
			end
		end
	end
end)

test(
	"window cleaning: a pane's outdoor side, however the glass is turned (World's Studio check, 2026-12-19)",
	function()
		-- The thin axis is through the glass, then the one standing up, then the one across.
		local through, up, across = Windows.axes({ 6, 8, 0.2 }, { 0, 1, 0 })
		eq(`{through},{up},{across}`, "3,2,1", "a house-kit pane: thin along its own z")
		through, up, across = Windows.axes({ 0.2, 8, 6 }, { 0, 1, 0 })
		eq(
			`{through},{up},{across}`,
			"1,2,3",
			"an unturned pane facing east or west: thin along x, across along z"
		)
		through, up, across = Windows.axes({ 6, 0.2, 8 }, { 0, 0, 1 })
		eq(`{through},{up},{across}`, "2,3,1", "turned on its side: its z stands up")
		eq(Windows.axes({ 6, 0.2, 8 }, { 0, 1, 0 }), nil, "lying flat (a skylight) isn't a window")
		eq(Windows.axes({ 6, 8, 0.2 }, { 0.7, 0.7, 0 }), nil, "leaning, with nothing upright")
		through = Windows.axes({ 0.2, 8, 0.2 }, { 0, 1, 0 })
		eq(through, 3, "on a tie the thin one is z, the house kit's way")
		-- Open sky on one side decides; with sky on both, a level look clearly farther; else nobody
		-- can tell. (Sky counts a little way out along the look, so an awning's side has it.)
		local street, room = { sky = true, reach = 60 }, { sky = false, reach = 14 }
		eq(Windows.outdoor(street, room), 1, "the side under open sky")
		eq(Windows.outdoor(room, street), -1, "the other side under open sky")
		eq(
			Windows.outdoor({ sky = false, reach = 30 }, { sky = false, reach = 38 }),
			nil,
			"a partition: neither clearly"
		)
		-- An Enterprise Center interview booth: a long lobby one way, a short one the other, a
		-- ceiling over both. Reach alone never decides it.
		eq(
			Windows.outdoor({ sky = false, reach = 60 }, { sky = false, reach = 25 }),
			nil,
			"a booth in a lobby: no sky either side, however far one looks"
		)
		eq(Windows.outdoor(street, { sky = true, reach = 55 }), nil, "a booth in the open: neither clearly")
		eq(
			Windows.outdoor({ sky = true, reach = 20 }, { sky = true, reach = 30 }),
			-1,
			"sky on both sides: a margin of exactly 10 is enough"
		)
		eq(
			Windows.SKY_SEARCH < 10.5 and Windows.SKY_SEARCH >= 7.5,
			true,
			"the sky search measured on the place"
		)
		-- Builders mark glass that isn't a window by this name (Executive Development's Premier).
		eq(Windows.NOT_WINDOW, "NotWindow", "the builders' marker keeps its name")
		-- (Level 11) A leaf or wash area can give its own ground height.
		for address, place in Leaves.PLACES do
			for i, area in place.areas do
				eq(
					area.y == nil or type(area.y) == "number",
					true,
					`{address} area {i}: y is a number if given`
				)
			end
		end
	end
)

test("grocery delivery", function()
	local job = Jobs.GroceryDelivery
	eq(#job.steps, 1, "one step: deliver")
	local step = job.steps[1]
	eq(`{step.kind}/{step.tool}/{step.route}`, "Drop/Bags/Delivery", "carry the bags to the door")
	eq(job.tipFrom, "Time", "the tip comes from how quickly it got there")
	eq(job.pickupName ~= nil, true, "the pin names the counter on the way")
	-- On time: 20%; up to half as long again: 10%; later: just the pay.
	eq(Groceries.quality(30, 40), 1, "on time")
	eq(Groceries.quality(55, 40), 0.95, "a bit late")
	eq(Groceries.quality(61, 40), 0.85, "late")
	-- A walk of 160 studs is 10 s at walking pace; the target allows a quarter more plus 8 s.
	eq(Groceries.targetSeconds(160), 21, "target time")
	eq(Groceries.minSeconds(240), 10, "nobody gets 240 studs away in under 10 s")
	-- Where each customer's order goes.
	for id, npc in NPCs do
		if table.find(npc.jobs, "GroceryDelivery") then
			local drop = Groceries.dropOffKind(npc.kind, npc.address)
			if npc.kind == "Apartment" then
				eq(drop, "Apartment", `{id}: the apartment building's door`)
			elseif npc.kind == "Business" then
				eq(drop, nil, `{id}: a market order goes to a house`)
			else
				eq(drop, npc.address, `{id}: their own door`)
			end
		end
	end
	eq(#Groceries.MARKET_ORDERS >= 4, true, "market orders go to several houses")
	-- More orders go to houses than to the apartment building's one door.
	local toHouses, toApartments = 0, 0
	for _, npc in NPCs do
		if table.find(npc.jobs, "GroceryDelivery") then
			if npc.kind == "Apartment" then
				toApartments += 1
			else
				toHouses += 1
			end
		end
	end
	eq(toHouses > toApartments, true, `grocery customers: {toHouses} to houses, {toApartments} to apartments`)
end)

test("leaf blowing", function()
	local job = Jobs.LeafBlowing
	eq(`{job.unlockLevel}/{job.pay}/{job.xp}`, "5/150/65", "level 5, , 65 XP (the spec)")
	-- The minimum by place (2026-12-11; was the spec's 50 s): 30 s at a house, less where there
	-- are fewer leaves. The job's own minSeconds is the smallest, so no place is held longer.
	eq(Leaves.HOUSE_MIN_SECONDS, 30, "30 s at a house lawn")
	local smallest = Leaves.HOUSE_MIN_SECONDS
	local westbridge = {}
	for _, npc in NPCs do
		if npc.district ~= nil then
			westbridge[npc.address] = true
		end
	end
	for name, place in Leaves.PLACES do
		if westbridge[name] then
			-- (Level 11) a Westbridge place: its own job's minimum (FrontageLeaves, ForecourtWash)
			eq(place.minSeconds >= 10, true, `{name} minimum`)
			continue
		end
		eq(place.minSeconds >= 10 and place.minSeconds <= Leaves.HOUSE_MIN_SECONDS, true, `{name} minimum`)
		smallest = math.min(smallest, place.minSeconds)
	end
	eq(job.minSeconds, smallest, "the job's minimum is the smallest place's")
	eq(Leaves.PLACES["Maple Market"].minSeconds, 15, "a shop sidewalk: 15 s (about 20 s to blow)")
	eq(#job.steps, 1, "one step: blow the leaves into the piles")
	local step = job.steps[1]
	eq(`{step.kind}/{step.tool}/{step.surface}`, "Blow/Blower/Yard", "fallen leaves, the blower")
	eq(
		step.pace ~= nil and step.pace <= step.maxPerSecond,
		true,
		"the blower works within the server's speed limit"
	)
	-- A house's lawn (the house behind it, +z): two piles on the street edge, either side of the walk.
	local piles = Leaves.lawnPiles(46, 39.5, 44, 33, 46, 80)
	eq(#piles, 2, "two piles")
	eq(
		`{piles[1][1]},{piles[1][2]} {piles[2][1]},{piles[2][2]}`,
		"35,26 57,26",
		"a quarter in from each end, 3 in from the street"
	)
	-- A lawn beside its house (the house to the -x side): the piles go on the far +x edge.
	piles = Leaves.lawnPiles(0, 0, 20, 40, -30, 0)
	eq(`{piles[1][1]},{piles[2][1]}`, "7,7", "the edge away from the house")
	eq(Leaves.nearestPile({ { 0, 0 }, { 10, 0 } }, 7, 1), 2, "leaves go to the nearest pile")
	-- Every customer who wants leaves blown has somewhere for them: a house lawn or a listed place.
	for id, npc in NPCs do
		if table.find(npc.jobs, "LeafBlowing") then
			local place = Leaves.PLACES[npc.address]
			eq(place ~= nil or npc.kind == "Homeowner", true, `{id}: has leaves to blow`)
			if place then
				eq(#place.areas > 0 and #place.piles > 0, true, `{id}: areas and piles`)
			end
		end
	end
end)

test("house cleaning", function()
	local job = Jobs.HouseCleaning
	eq(
		`{job.unlockLevel}/{job.pay}/{job.xp}/{job.estimatedSeconds}`,
		"6/175/75/60",
		"level 6, $175, 75 XP, 60 s"
	)
	local kinds = {}
	for _, step in job.steps do
		table.insert(kinds, `{step.kind}/{step.tool}/{step.surface}`)
	end
	eq(
		table.concat(kinds, " "),
		"Trash/TrashBag/Room Wipe/DustCloth/Furniture Dust/Vacuum/Room",
		"pick up the trash, dust the furniture, vacuum the floor"
	)
	-- All the trash must go (it isn't counted in the tip); the dusting and vacuuming are measured.
	eq(job.steps[1].threshold, 1, "every piece of trash")
	eq(Quality.isMeasured(job.steps[1].threshold, job.completionThreshold), false, "trash not in the tip")
	eq(Quality.isMeasured(job.steps[2].threshold, job.completionThreshold), true, "dusting in the tip")
	eq(Quality.isMeasured(job.steps[3].threshold, job.completionThreshold), true, "vacuuming in the tip")
	-- Only the apartments with a cleaning site in the building kit (2A downstairs, 2B upstairs) have it.
	for id, npc in NPCs do
		if table.find(npc.jobs, "HouseCleaning") then
			eq(
				npc.address == "Maplewood Apts 2A" or npc.address == "Maplewood Apts 2B",
				true,
				`{id}: an apartment with a cleaning site`
			)
		end
	end
end)

test("fence painting", function()
	local job = Jobs.FencePainting
	eq(
		`{job.unlockLevel}/{job.pay}/{job.xp}/{job.estimatedSeconds}`,
		"7/200/85/60",
		"level 7, $200, 85 XP, 60 s"
	)
	eq(#job.steps, 1, "one step")
	local step = job.steps[1]
	eq(`{step.kind}/{step.tool}/{step.surface}`, "Paint/Brush/Fence", "paint the fence with a brush")
	eq(type(step.pace), "number", "painted picket by picket")
	-- Every customer who wants it has a picket fence (src/kit/Fences.luau builds these lots').
	local fenced = {}
	for _, id in MaplewoodLots.Fences do
		fenced[(string.gsub(id, "^(%a-)(%u%l+)(%d+)$", "%3 %1 %2"))] = true -- OakLn12 -> 12 Oak Ln
	end
	for id, npc in NPCs do
		if table.find(npc.jobs, "FencePainting") then
			eq(fenced[npc.address] ~= nil, true, `{id}: {npc.address} has a fence`)
		end
	end
	eq(#MaplewoodLots.Fences, 4, "four fenced lots")
end)

test("pressure washing", function()
	local job = Jobs.PressureWashing
	eq(
		`{job.unlockLevel}/{job.pay}/{job.xp}/{job.estimatedSeconds}`,
		"8/250/100/75",
		"level 8, $250, 100 XP, 75 s"
	)
	eq(#job.steps, 1, "one step")
	local step = job.steps[1]
	eq(`{step.kind}/{step.tool}/{step.surface}`, "Stain/PressureWasher/Paving", "wash the paving")
	-- Every customer who wants it has paving: a house's driveway, or a leaf blowing place.
	for id, npc in NPCs do
		if table.find(npc.jobs, "PressureWashing") then
			local house = string.match(npc.address, "^%d+ %a+ %a+$") ~= nil
			eq(house or Leaves.PLACES[npc.address] ~= nil, true, `{id}: {npc.address} has paving`)
		end
	end
end)

test("dog walks", function()
	local job = Jobs.DogWalking
	local parts = {}
	for s, step in job.steps do
		table.insert(parts, `{step.route}`)
		eq(step.surface, "Route", `walk step {s} is on the route`)
		eq(step.tool, "Leash", `walk step {s} holds the leash`)
		eq(step.inOrder, true, `walk step {s} goes in order`)
	end
	eq(table.concat(parts, ","), "Out,Extras,Back", "out, extras, home")
	eq(job.steps[2].threshold, 0, "the extra stops can be skipped")
	eq(job.tipFrom, "Extras", "the tip comes from the extra stops")
	eq(job.lasting, false, "nothing stays after a walk")
	eq(DogWalks.MIN_SECONDS, job.minSeconds, "route check uses the job's minimum time")

	-- Tips: no extras = base pay, one = 10%, both = 20%.
	eq(Quality.tip(job.pay, DogWalks.quality(0, 2)), 0, "no extra stops: base pay")
	eq(Quality.tip(job.pay, DogWalks.quality(1, 2)), 10, "one extra stop: 10%")
	eq(Quality.tip(job.pay, DogWalks.quality(2, 2)), 20, "both extra stops: 20%")

	-- Every dog-walking customer has a dog of a known breed and coat, and a pickup with routes.
	local walkers = 0
	for id, npc in NPCs do
		if table.find(npc.jobs, "DogWalking") then
			walkers += 1
			local dog = npc.dog
			eq(dog ~= nil, true, `{id} has a dog`)
			local breed = dog and DogWalks.BREEDS[dog.breed]
			eq(breed ~= nil, true, `{id}'s dog's breed is known`)
			if dog and breed and dog.coat then
				eq(breed.coats[dog.coat] ~= nil, true, `{id}'s dog's coat is known`)
			end
			local pickup = DogWalks.PICKUPS[npc.address]
			eq(pickup ~= nil and #pickup.routes > 0, true, `{id} has a pickup with routes`)
			for _, routeId in if pickup then pickup.routes else {} do
				local route = DogWalks.ROUTES[routeId]
				eq(route ~= nil, true, `{id} route {routeId} exists`)
				if route then
					eq(#route.out > 0 and #route.extras == 2, true, `{routeId}: stops and 2 extras`)
					-- Long enough that walking it takes the minimum time, even skipping the extras.
					local base = DogWalks.length(route, pickup, false)
					local full = DogWalks.length(route, pickup, true)
					eq(
						base / DogWalks.WALK_SPEED >= job.minSeconds,
						true,
						`{id} {routeId}: {math.floor(base)} studs takes the minimum time`
					)
					eq(full > base, true, `{id} {routeId}: the extras are extra walking`)
				end
			end
		end
	end
	eq(walkers >= 4, true, "several customers want dog walks")
	-- The player's own apartment is never a pickup.
	eq(DogWalks.PICKUPS["Maplewood Apts 1A"], nil, "no dog at the player's studio")
end)

-- Calls ----------------------------------------------------------------------
test("the 17 customers", function()
	-- Job types that come in Stage C (customers may list them before they exist).
	local PLANNED = {
		DogWalking = true,
		WindowCleaning = true,
		GroceryDelivery = true,
		LeafBlowing = true,
		HouseCleaning = true,
		FencePainting = true,
		PressureWashing = true,
	}
	local kinds, names, count = {}, {}, 0
	local westbridge = 0
	for id, npc in NPCs do
		eq(npc.id, id, `{id} id`)
		if npc.district ~= nil then
			westbridge += 1 -- (Level 11) checked in their own test
			names[npc.displayName] = true
			continue
		end
		count += 1
		eq(names[npc.displayName], nil, `{id} has a unique name`)
		names[npc.displayName] = true
		kinds[npc.kind] = (kinds[npc.kind] or 0) + 1
		eq(#npc.jobs > 0, true, `{id} has jobs`)
		for _, jobId in npc.jobs do
			eq(Jobs[jobId] ~= nil or PLANNED[jobId] == true, true, `{id} job {jobId} is known`)
			eq(npc.needs[jobId] ~= nil and #npc.needs[jobId] > 0, true, `{id} says what {jobId} they need`)
		end
		for _, tier in { "first", "returning", "regular" } do
			local lines = (npc.lines :: any)[tier]
			eq(#lines >= 2, true, `{id} has 2+ {tier} lines`)
			for _, line in lines do
				eq(line:find("{need}", 1, true) ~= nil, true, `{id} {tier} line says what they need`)
			end
		end
		eq(npc.levelRequired >= 1 and npc.levelRequired <= 10, true, `{id} level in 1-10`)
		eq(npc.starsRequired >= 0, true, `{id} stars`)
		eq(npc.address ~= "Maplewood Apts 1A", true, `{id} isn't in the player's studio`)
	end
	eq(count, 17, "17 customers in Maplewood")
	eq(westbridge, 18, "(Level 11) and 18 in Westbridge (Level 13's two since 2026-12-25)")
	eq(kinds.Homeowner, 8, "8 homeowners")
	eq(kinds.Apartment, 3, "3 apartment residents")
	eq(kinds.Business, 4, "4 business owners")
	eq(kinds.Community, 2, "2 community representatives")
	for _, id in { "Henderson", "Alvarez", "Priya", "Brooks", "Rivera", "Nguyen", "Grant", "Kim" } do
		eq(NPCs[id] and NPCs[id].kind, "Homeowner", `{id} is kept`)
	end
	-- Met gradually: no level brings in more than 5 new customers (5 at level 4 since
	-- Hartwell Hardware and Threads joined it, 2026-12-11).
	local perLevel = {}
	for _, npc in NPCs do
		if npc.district == nil then
			perLevel[npc.levelRequired] = (perLevel[npc.levelRequired] or 0) + 1
		end
	end
	for level, n in perLevel do
		eq(n <= 5, true, `level {level} brings {n} customers`)
	end
end)

-- Who could call a player of this level and stars, with jobs that exist (sites aside).
local function offersAt(level: number, stars: number): { Calls.Offer }
	local out = {}
	for npcId, npc in NPCs do
		local ready = level >= npc.levelRequired and stars >= npc.starsRequired
		for _, jobId in npc.jobs do
			local job = Jobs[jobId]
			-- (a pending job is never offered: CallService)
			if job and not job.pending and (ready or job.starter) and level >= job.unlockLevel then
				table.insert(out, { jobId = jobId, npcId = npcId, siteId = npc.address })
			end
		end
	end
	return out
end

test("starter work at 0 stars", function()
	for level = 1, Levels.MAX_LEVEL do
		local n = 0
		for _, offer in offersAt(level, 0) do
			if Jobs[offer.jobId].unlockLevel == 1 then
				n += 1
			end
		end
		-- Several, so other players taking some still leaves work.
		eq(n >= 3, true, `level {level} at 0 stars has starter work ({n})`)
	end
end)

test("grocery delivery is a starter job", function()
	local grocers, other = {}, 0
	for _, offer in offersAt(1, 0) do
		if offer.jobId == "GroceryDelivery" then
			grocers[offer.npcId] = true
		elseif Jobs[offer.jobId].unlockLevel > 1 then
			other += 1
		end
		local npc = NPCs[offer.npcId]
		if not Jobs[offer.jobId].starter then
			eq(
				npc.levelRequired <= 1 and npc.starsRequired == 0,
				true,
				`{offer.npcId} calls about {offer.jobId} early`
			)
		end
	end
	for id, npc in NPCs do
		if table.find(npc.jobs, "GroceryDelivery") then
			eq(grocers[id], true, `{id} orders groceries from the start`)
		end
	end
	eq(other, 0, "only level 1 jobs at level 1")
end)

test("house cleaning in two big homes", function()
	-- 2026-12-11: Mrs. Grant and Mr. Alvarez, from level 9; the same steps as an apartment's.
	local job = Jobs.HomeCleaning
	eq(job.displayName, "House Cleaning", "name")
	eq(job.unlockLevel, 9, "level 9")
	for i, step in Jobs.HouseCleaning.steps do
		eq(job.steps[i].kind, step.kind, `step {i}`)
		eq(job.steps[i].tool, step.tool, `step {i} tool`)
	end
	local callers = {}
	for _, offer in offersAt(9, 5) do
		if offer.jobId == "HomeCleaning" then
			callers[offer.npcId] = true
		end
	end
	eq(callers.Grant and callers.Alvarez, true, "Mrs. Grant and Mr. Alvarez call")
	for _, offer in offersAt(8, 5) do
		assert(offer.jobId ~= "HomeCleaning", "not before level 9")
	end
end)

test("every house has mowing, gardening, groceries and driveway washing", function()
	-- All eight homeowners offer them (2026-12-11), each from their own level and stars; groceries
	-- from level 1 (a starter job).
	local homes = 0
	for _, npc in NPCs do
		if npc.kind == "Homeowner" then
			homes += 1
			for _, jobId in { "LawnMowing", "Gardening", "GroceryDelivery", "PressureWashing" } do
				assert(table.find(npc.jobs, jobId), `{npc.displayName} offers {jobId}`)
				assert(npc.needs[jobId] and #npc.needs[jobId] >= 1, `{npc.displayName} says why ({jobId})`)
			end
		end
	end
	eq(homes, 8, "eight houses")
	eq(Jobs.HouseCleaning.displayName, "Apartment Cleaning", "the apartment job's name")
end)

test("grounds cleanup in the park and at the center", function()
	-- A starter job from Mrs. Foster and Mr. Collins (2026-12-11).
	local callers = {}
	for _, offer in offersAt(1, 0) do
		callers[offer.jobId .. "|" .. offer.npcId] = true
	end
	eq(callers["GroundsCleanup|Foster"], true, "Mrs. Foster calls about litter from the start")
	eq(callers["GroundsCleanup|Collins"], true, "Mr. Collins calls about litter from the start")
	eq(#Grounds.PLACES["Maplewood Park"], 2, "the park's paths and the playground")
	-- each place's own minimum time (2026-12-16); the job's is the smallest, so none is held longer
	local smallest = math.huge
	for _, places in Grounds.PLACES do
		for _, place in places do
			eq(place.minSeconds >= 10 and place.minSeconds <= Jobs.GroundsCleanup.estimatedSeconds, true, `{place.name} minimum`)
			smallest = math.min(smallest, place.minSeconds)
		end
	end
	eq(Jobs.GroundsCleanup.minSeconds, smallest, "the cleanup's minimum is the smallest place's")
	eq(Grounds.PLACES["Maplewood Park"][2].minSeconds, 10, "the playground: 10 s")
	local jsrc = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	eq(jsrc:find('worksLike%(job%.jobId%) == "GroundsCleanup" then%s+%-%-[^\n]*\n%s+job%.minSeconds = site%.minSeconds') ~= nil, true, "JobService: the cleanup's minimum is its place's")
	eq(jsrc:find("minSeconds = place%.minSeconds,") ~= nil, true, "JobService: each litter site carries its place's minimum")
	local names = {}
	for address, places in Grounds.PLACES do
		local npcAt = false
		for _, npc in NPCs do
			for _, jobId in npc.jobs do
				local job = Jobs[jobId]
				if npc.address == address and job and (job.like or job.id) == "GroundsCleanup" then
					npcAt = true
				end
			end
		end
		eq(npcAt, true, `someone at {address} wants the litter picked up`)
		for _, place in places do
			-- its own work area: not the place's (leaves, mowing, washing) or its floor's
			eq(place.name ~= address and place.name ~= Floors.property(address), true, place.name)
			eq(names[place.name], nil, `{place.name} named once`)
			names[place.name] = true
			assert(#place.areas >= 1, place.name)
			for _, a in place.areas do
				eq(a.x1 > a.x0 and a.z1 > a.z0 and a.y >= 0 and a.y < 1, true, `{place.name} area`)
			end
		end
	end
end)

test("floor sweeping in the shops and the lobby", function()
	-- A starter job: all five call about it from level 1 with 0 stars (2026-12-11).
	local sweepers = {}
	for _, offer in offersAt(1, 0) do
		if offer.jobId == "FloorSweeping" then
			sweepers[offer.npcId] = true
		end
	end
	for _, id in { "Russo", "Cooper", "Harper", "Wilson", "Collins" } do
		eq(sweepers[id], true, `{id} calls about sweeping from the start`)
	end
	-- Every customer who wants it has a floor, and every floor has a customer.
	local wanted = {}
	for id, npc in NPCs do
		for _, jobId in npc.jobs do
			local job = Jobs[jobId]
			if job and (job.like or job.id) == "FloorSweeping" then
				-- (Wave A) a job's own floor (BY_JOB) or its customer's address's
				local _, own = Floors.placeFor(jobId, npc.address)
				if not own then
					wanted[npc.address] = true
				end
				eq(Floors.placeFor(jobId, npc.address) ~= nil, true, `{id} has a floor to sweep ({jobId})`)
			end
		end
	end
	for address, place in Floors.PLACES do
		eq(wanted[address], true, `someone at {address} wants it swept`)
		eq(Floors.property(address) ~= address, true, `{address} floor is its own work area`)
		for _, a in place.areas do
			eq(a.x0 < a.x1 and a.z0 < a.z1, true, `{address} area has a size`)
			if address == "Junction Freight & Parcel" then
				-- (Level 11) inside the hub's walls (tools/westbridge-build/Junction.luau: x -292 to
				-- -226, z -860 to -800)
				eq(a.x0 >= -292 and a.x1 <= -226 and a.z0 >= -860 and a.z1 <= -800, true, `{address} area is inside`)
			elseif address ~= "Community Center" then
				-- inside the shop (floors z -35 to -63), a stud in from the front wall
				eq(a.z1 <= -36 and a.z0 >= -63, true, `{address} area is inside`)
			end
		end
	end
end)

test("hardware and Threads deliveries", function()
	-- Starter jobs from Mr. Wilson and Miss Harper (2026-12-11), each picked up at its own counter.
	local callers = {}
	for _, offer in offersAt(1, 0) do
		callers[offer.jobId .. "|" .. offer.npcId] = true
	end
	eq(callers["HardwareDelivery|Wilson"], true, "Mr. Wilson sends orders from the start")
	eq(callers["ThreadsDelivery|Harper"], true, "Miss Harper sends orders from the start")
	-- Every delivery job has its counter and what it's carried in; the shops send several at once.
	for id, job in Jobs do
		if job.steps[1].route == "Delivery" then
			local order = Groceries.ORDERS[id]
			eq(order ~= nil, true, `{id} has a counter`)
			eq(type(order.carry) == "string" and order.scale > 0, true, `{id} carry prop`)
			-- (a delivery route, Milestone 7A, comes later: a relationship and the bike's cargo first)
			-- (Level 11) Westbridge's businesses send one package to another counter
			eq(
				job.pickupName ~= nil and (job.starter or job.cargoRoute ~= nil or order.drops ~= nil),
				true,
				`{id} is a starter job with a pickup`
			)
		end
	end
	eq(Groceries.ORDERS.HardwareDelivery.slots, 3, "3 hardware orders at once")
	eq(Groceries.ORDERS.ThreadsDelivery.slots, 3, "3 Threads orders at once")
	eq(Groceries.ORDERS.GroceryDelivery.slots, 1, "groceries unchanged")
	eq(Groceries.slotProperty("Threads", 2) ~= "Threads", true, "an order holds only itself")
	-- A shop's order goes to a house nobody else is delivering to, while one is free.
	local busy = {}
	for i = 1, #Groceries.MARKET_ORDERS - 1 do
		busy[Groceries.MARKET_ORDERS[i]] = true
	end
	for _ = 1, 5 do
		eq(
			Groceries.pickHouse(busy, function(n)
				return n
			end),
			Groceries.MARKET_ORDERS[#Groceries.MARKET_ORDERS],
			"the free house"
		)
	end
	for _, address in Groceries.MARKET_ORDERS do
		busy[address] = true
	end
	eq(table.find(
		Groceries.MARKET_ORDERS,
		Groceries.pickHouse(busy, function(_n)
			return 1
		end)
	) ~= nil, true, "all busy: still a house")
end)

test("calls vary", function()
	local offers = offersAt(Levels.MAX_LEVEL, 20)
	-- Luau's own generator, seeded so the test always runs the same (a hand-rolled LCG here had
	-- consecutive numbers that leaned on some jobs: Fence Painting came up a third less).
	math.randomseed(7)
	local function random(): number
		return math.random()
	end
	local recentJobs, last = {}, nil
	local byJob, byNpc, repeats = {}, {}, 0
	-- (12,000 since Milestone 7A's 20th job type: at 3,000 a job with one customer, who is often
	-- the last caller, could land just under the bar by chance; 16,000 with Level 12's eight new jobs)
	local CALLS = 16000
	-- Enough calls that a customer with only one job (of several kinds) still comes up.
	for _ = 1, CALLS do
		local pick = Calls.pickOffer(offers, recentJobs, last, random) :: Calls.Offer
		if pick.npcId == last then
			repeats += 1
		end
		byJob[pick.jobId] = (byJob[pick.jobId] or 0) + 1
		byNpc[pick.npcId] = (byNpc[pick.npcId] or 0) + 1
		table.insert(recentJobs, 1, pick.jobId)
		recentJobs[3] = nil
		last = pick.npcId
	end
	eq(repeats, 0, "the same customer never calls twice in a row")
	-- job families offered (a delivery route shares one with the other routes, Calls.FAMILIES): each
	-- should get at least 3/4 of an even share, split among its job types
	local families, members = 0, {}
	for jobId in byJob do
		local family = Calls.familyOf(jobId)
		if not members[family] then
			families += 1
		end
		members[family] = (members[family] or 0) + 1
	end
	-- (2026-12-20) a family's calls together; a member of a big family (the five Motor Row details
	-- share one, about 50 calls each here) at least half its part, as chance spreads them
	local byFamily = {}
	for jobId, n in byJob do
		local family = Calls.familyOf(jobId)
		byFamily[family] = (byFamily[family] or 0) + n
	end
	for family, n in byFamily do
		eq(n > CALLS / families * 0.75, true, `{family} comes up often enough`)
	end
	for _, offer in offers do
		local size = members[Calls.familyOf(offer.jobId)]
		local share = CALLS / families / size
		eq((byJob[offer.jobId] or 0) > share * (if size > 1 then 0.5 else 0.75), true, `{offer.jobId} comes up often enough`)
		eq((byNpc[offer.npcId] or 0) > 20, true, `{offer.npcId} calls sometimes`)
	end
end)

test("what customers say", function()
	local first = function(_n: number)
		return 1
	end
	eq(Dialogue.tierFor(0), "first", "no jobs yet: introduction")
	eq(Dialogue.tierFor(1), "returning", "1 job: returning")
	eq(Dialogue.tierFor(Dialogue.REGULAR_AFTER - 1), "returning", "just under regular")
	eq(Dialogue.tierFor(Dialogue.REGULAR_AFTER), "regular", "regular")
	eq(
		Dialogue.lineFor(NPCs.Henderson, "Gardening", { jobsDone = 0 }, Jobs, first),
		"Hi! I heard you're available for some garden work. My garden is getting out of control: "
			.. "weeds everywhere and leaves all over the beds. Would you be interested in helping me out?",
		"Mrs. Henderson's first call"
	)
	eq(
		Dialogue.lineFor(NPCs.Henderson, "Gardening", { jobsDone = 1, lastJob = "Gardening" }, Jobs, first),
		"Hello again! You did such a wonderful job on the garden. My garden is getting out of control: "
			.. "weeds everywhere and leaves all over the beds. I could use your help again.",
		"returning"
	)
	eq(
		Dialogue.lineFor(NPCs.Rivera, "Gardening", { jobsDone = 2, lastJob = "Gardening" }, Jobs, function(n)
			return n
		end):sub(1, 40),
		"Hello again! The garden came out lovely.",
		"{last} starting a sentence gets a capital"
	)
	-- Every customer, job and history fills in completely.
	for id, npc in NPCs do
		for _, jobId in npc.jobs do
			if Jobs[jobId] then
				for _, history in { { jobsDone = 0 }, { jobsDone = 1, lastJob = jobId }, { jobsDone = 5 } } do
					for pickAt = 1, 2 do
						local line = Dialogue.lineFor(npc, jobId, history :: any, Jobs, function(n)
							return math.min(pickAt, n)
						end)
						eq(line:find("{", 1, true), nil, `{id} {jobId} line is filled in: {line}`)
						eq(line:sub(1, 1) == line:sub(1, 1):upper(), true, `{id} line starts with a capital`)
					end
				end
			end
		end
	end
	-- (2026-12-20) Every line reads right with every one of the customer's jobs: no "your a
	-- document run", and no "was" or "looks" after plural words ("the papers was handled").
	for id, npc in NPCs do
		for _, list in npc.lines do
			for _, template in list do
				for _, jobId in npc.jobs do
					local job = Jobs[jobId]
					if job then
						local filled = template:gsub("{work}", job.work)
						eq(filled:find("your an? ") == nil, true, `{id}: "{filled}"`)
						if job.work:find("[^s]s$") then
							eq(
								template:find("{work} is ", 1, true),
								nil,
								`{id}: "{template}" with "{job.work}"`
							)
						end
						if job.done:find("[^s]s$") then
							for _, verb in { " was ", " is ", " looks ", " still looks " } do
								eq(
									template:find("{last}" .. verb, 1, true),
									nil,
									`{id}: "{template}" after "{job.done}"`
								)
							end
						end
					end
				end
			end
		end
	end
end)

test("job-first calls", function()
	local function fixed(...)
		local values = { ... }
		local i = 0
		return function()
			i += 1
			return values[(i - 1) % #values + 1]
		end
	end
	local offers: { Calls.Offer } = {
		{ jobId = "Gardening", npcId = "Henderson", siteId = "a" },
		{ jobId = "Gardening", npcId = "Brooks", siteId = "b" },
		{ jobId = "LawnMowing", npcId = "Alvarez", siteId = "c" },
	}
	eq(Calls.pickOffer({}, {}, nil, fixed(0)), nil, "nothing to offer")
	-- Sorted job ids: Gardening, LawnMowing. A low roll picks Gardening, a high one mowing.
	eq(Calls.pickOffer(offers, {}, nil, fixed(0.1, 0)).jobId, "Gardening", "low roll")
	eq(Calls.pickOffer(offers, {}, nil, fixed(0.9, 0)).jobId, "LawnMowing", "high roll")
	-- Gardening was just offered: its weight drops to 0.25 of 1.25, so a 0.3 roll is mowing.
	eq(
		Calls.pickOffer(offers, { "Gardening" }, nil, fixed(0.3, 0)).jobId,
		"LawnMowing",
		"recent job less likely"
	)
	eq(Calls.pickOffer(offers, { "Gardening" }, nil, fixed(0.1, 0)).jobId, "Gardening", "but still possible")
	-- Second to last: weight 0.5 of 1.5, so a 0.4 roll is mowing.
	eq(
		Calls.pickOffer(offers, { "CarWash", "Gardening" }, nil, fixed(0.4, 0)).jobId,
		"LawnMowing",
		"2nd last"
	)
	-- Only one job type: offered even though it was just offered.
	local one = { offers[1], offers[2] }
	eq(Calls.pickOffer(one, { "Gardening" }, nil, fixed(0.99, 0)).jobId, "Gardening", "only job type repeats")
	-- The last caller is skipped when someone else wants the job (sorted: Brooks, Henderson).
	eq(Calls.pickOffer(one, {}, "Brooks", fixed(0, 0)).npcId, "Henderson", "skip the last caller")
	eq(Calls.pickOffer({ offers[1] }, {}, "Henderson", fixed(0, 0)).npcId, "Henderson", "unless nobody else")
	-- A job only the last caller wants is skipped while someone else has work.
	local solo = {
		{ jobId = "A", npcId = "X", siteId = "x" },
		{ jobId = "B", npcId = "Y", siteId = "y" },
	}
	eq(Calls.pickOffer(solo, {}, "X", fixed(0, 0)).npcId, "Y", "no second call in a row")
	eq(Calls.pickOffer(solo, {}, "X", fixed(0.99, 0)).npcId, "Y", "whatever the roll")
	eq(Calls.pickOffer({ solo[1] }, {}, "X", fixed(0, 0)).npcId, "X", "unless only they have work")
end)

test("quitting again soon waits longer", function()
	eq(Calls.gapAfterQuit({ 100 }, 100, 8), 8, "a first quit: the normal wait")
	eq(Calls.gapAfterQuit({ 200, 100 }, 200, 8), 30, "a second within 5 minutes")
	eq(Calls.gapAfterQuit({ 300, 200, 100 }, 300, 8), 60, "a third")
	eq(Calls.gapAfterQuit({ 400, 300, 200, 100 }, 400, 8), 90, "a fourth or more")
	eq(Calls.gapAfterQuit({ 1000, 100 }, 1000, 8), 8, "an old quit doesn't count")
end)

test("the approved job table", function()
	local want = {
		Gardening = { 1, 50, 25, 30 },
		LawnMowing = { 2, 75, 35, 30 },
		-- Minimum 10 s since 2026-12-13 (was 35): a quick, honest wash takes 12–21 s.
		CarWash = { 2, 100, 45, 10 },
		DogWalking = { 3, 100, 45, 45 },
		WindowCleaning = { 4, 125, 55, 45 },
		-- A starter job since 2026-12-09 (the spec had level 4, $125, 55 XP). The 60 s target is the
		-- trip itself: each delivery gets its own target and minimum from the distance
		-- (Config/Groceries), so the job-wide floor is small.
		GroceryDelivery = { 1, 45, 20, 5 },
		-- The park and the Community Center (2026-12-09): bigger beds and lawns, levels 6 and 7.
		-- (2026-12-24) Minimum 25 s (was 60), and 45 (was 100): the two beds take 40 to 50 s.
		GroundsGardening = { 6, 175, 75, 25 },
		GroundsMowing = { 7, 225, 95, 70 },
		-- The Community Center's whole garden (2026-12-10): four beds, level 9.
		CenterGardening = { 9, 400, 160, 45 },
	}
	for id, w in want do
		local job = Jobs[id]
		eq(job.unlockLevel, w[1], `{id} level`)
		eq(job.pay, w[2], `{id} pay`)
		eq(job.xp, w[3], `{id} XP`)
		eq(job.minSeconds, w[4], `{id} minimum time`)
		eq(job.estimatedSeconds >= job.minSeconds, true, `{id} estimate is realistic`)
	end
	local orders = {}
	for id, job in Jobs do
		eq(orders[job.order], nil, `{id} order is unique`)
		orders[job.order] = id
		local moved = Calls.LEVEL_12_SETTLED and Calls.MOVED_UP[id] == job.unlockLevel -- (Level 13)
		local later = job.unlockLevel == 13 and job.pending == true -- (Level 13, being built)
		eq(job.unlockLevel >= 1 and (job.unlockLevel <= Levels.MAX_LEVEL or moved or later), true, `{id} level in range`)
	end
	eq(NPCs.Priya.starsRequired, 1, "car wash customers call from 1 star")
	eq(NPCs.Kim.starsRequired, 1, "car wash customers call from 1 star")
end)

test("quality and tips", function()
	eq(Quality.tip(100, 0.85), 0, "85%: base pay only")
	eq(Quality.tip(100, 0.9499), 0, "just under 95%")
	eq(Quality.tip(100, 19 / 20), 10, "95%: 10% tip")
	eq(Quality.tip(75, 0.99), 8, "99%: 10%, rounded")
	eq(Quality.tip(75, 1), 15, "100%: 20% tip")
	eq(select(2, Quality.tierFor(1)), "Perfect", "perfect label")
	eq(select(2, Quality.tierFor(0.9)), nil, "no label below 95%")
	eq(Quality.isMeasured(nil, 0.85), true, "a normal step is measured")
	eq(Quality.isMeasured(1, 0.85), false, "a must-do-all step is not")
	-- Gardening: weeds 18/20, leaves 20/20, planting and watering (mandatory) don't count.
	local q = Quality.average({ true, true, false, false }, { 18, 20, 10, 10 }, { 20, 20, 10, 10 })
	eq(q, 0.95, "average of the measured steps")
	eq(Quality.average({ false }, { 3 }, { 3 }), 1, "nothing measured: full quality")
	eq(Quality.average({ true }, { 0 }, { 0 }), 1, "an empty step doesn't count")
	eq(Quality.percent(0.996), 99, "99.6% is not shown as 100%")
	eq(Quality.percent(1), 100, "100%")
	eq(Steps.canMoveOn({ first = 1, last = 20, needed = 20, minimum = 17 }, 16), false, "under the minimum")
	eq(Steps.canMoveOn({ first = 1, last = 20, needed = 20, minimum = 17 }, 17), true, "at the minimum")
	eq(Steps.canMoveOn({ first = 1, last = 6, needed = 6 }, 5), false, "mandatory: all of it")
end)

test("several customers call brand-new players, one customer per house", function()
	local newbie, houses = 0, {}
	for id, npc in NPCs do
		if npc.starsRequired == 0 then
			newbie += 1
		end
		eq(houses[npc.address], nil, `{id} shares {npc.address}`)
		houses[npc.address] = id
	end
	eq(newbie >= 3, true, "at least 3 customers for new players")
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

-- Job work -------------------------------------------------------------------
-- A stand-in for Roblox's Random (Lune has none): counts up so picks are repeatable.
local function fakeRandom()
	local n = 0
	return {
		NextInteger = function(_self, lo: number, hi: number): number
			n += 1
			return lo + n % (hi - lo + 1)
		end,
	}
end

test("a lawn becomes a grid of about 2-stud cells", function()
	local cols, rows = Grid.layout(44, 33, 2)
	eq(cols, 22, "cols")
	eq(rows, 17, "rows (16.5 rounds up)")
	local x, z = Grid.cellOffset(1, 1, cols, rows, 44, 33)
	eq(x, -21, "first cell x")
	eq(math.abs(z + 33 / 2 - 33 / 34) < 1e-9, true, "first cell z")
	local lastX = Grid.cellOffset(cols, rows, cols, rows, 44, 33)
	eq(lastX, 21, "last cell x")
	local oneCols, oneRows = Grid.layout(0.5, 0.5, 2)
	eq(oneCols + oneRows, 2, "a tiny part still gets one cell")
end)

test("every job's steps make sense, and lawns are fully covered", function()
	local tools = {
		Mower = true,
		Trowel = true,
		Rake = true,
		WateringCan = true,
		Hose = true,
		Sponge = true,
		ScrubSponge = true, -- (Level 12) the truck stop's restrooms
		Cloth = true,
		Leash = true,
		Washer = true,
		Squeegee = true,
		Bags = true,
		Blower = true,
		TrashBag = true,
		Brush = true,
		PressureWasher = true,
		DustCloth = true,
		Vacuum = true,
		Broom = true,
		Box = true,
		ShoppingBag = true,
		Hands = true, -- (Level 11) event setup
	}
	for id, job in Jobs do
		eq(#job.steps >= 1, true, `{id} has steps`)
		for s, step in job.steps do
			eq(type(step.label), "string", `{id} step {s} label`)
			if step.surface ~= "Route" then -- a walk's stops come from Config/DogWalks, not a grid
				eq(step.coverage > 0 and step.coverage <= 1, true, `{id} step {s} coverage`)
			end
			eq(step.maxPerSecond > 0, true, `{id} step {s} speed limit`)
			eq(tools[step.tool], true, `{id} step {s} tool`)
			if step.sameSpotsAs then
				eq(step.sameSpotsAs < s, true, `{id} step {s} reuses an earlier step`)
			end
			if step.kind == "Water" then
				local from = step.sameSpotsAs and job.steps[step.sameSpotsAs]
				eq(from and from.kind, "Plant", `{id} step {s} waters planted flowers`)
			end
		end
	end
	eq(Jobs.LawnMowing.steps[1].coverage, 1, "the whole lawn gets mowed")
	local garden = {}
	for _, step in Jobs.Gardening.steps do
		table.insert(garden, step.kind)
	end
	eq(table.concat(garden, ","), "Weed,Leaves,Plant,Water", "gardening: weeds, leaves, plant, water")
	local wash = {}
	for s, step in Jobs.CarWash.steps do
		table.insert(wash, `{step.kind}/{step.tool}`)
		eq(step.surface, "Car", `car wash step {s} is on the car`)
		if s > 1 then
			eq(step.sameSpotsAs, 1, `car wash step {s} works where the mud was`)
		end
	end
	eq(table.concat(wash, ","), "Mud/Sponge,Rinse/Hose,Polish/Cloth", "car wash: scrub, rinse, polish")
end)

test("job steps", function()
	-- 10 weeds (need 9), 6 holes (need all 6), 6 waterings (need all 6)
	local ranges = {
		{ first = 1, last = 10, needed = 9 },
		{ first = 11, last = 16, needed = 6 },
		{ first = 17, last = 22, needed = 6 },
	}
	eq(Steps.current(ranges, { 0, 0, 0 }), 1, "starts on step 1")
	eq(Steps.current(ranges, { 8, 0, 0 }), 1, "8 of 9 weeds")
	eq(Steps.current(ranges, { 9, 0, 0 }), 2, "enough weeds: step 2")
	eq(Steps.current(ranges, { 10, 6, 5 }), 3, "one flower left to water")
	eq(Steps.current(ranges, { 10, 6, 6 }), 4, "all done")
	eq(
		Steps.current({ { first = 1, last = 0, needed = 0 }, ranges[2] }, { 0, 0 }),
		2,
		"an empty step is skipped"
	)
	eq(Steps.of(ranges, 1), 1, "first spot")
	eq(Steps.of(ranges, 16), 2, "last of step 2")
	eq(Steps.of(ranges, 23), nil, "past the end")
	eq(Steps.matching(ranges, 17, 3, 2), 11, "watering spot 17 is flower 11")
	eq(Steps.matching(ranges, 22, 3, 2), 16, "last flower")
	eq(Steps.matching(ranges, 16, 2, 1), 6, "same place in the other step")
	eq(Grid.needed(0, 0.85), 0, "no spots, none needed")
	eq(#Grid.pick(0, 0.5, fakeRandom()), 0, "no cells, no spots")
end)

test("picking spots", function()
	local all = Grid.pick(10, 1, fakeRandom())
	eq(#all, 10, "coverage 1 takes all")
	local some = Grid.pick(10, 0.3, fakeRandom())
	eq(#some, 3, "30% of 10")
	local seen = {}
	for i, v in some do
		eq(seen[v], nil, "no repeats")
		seen[v] = true
		eq(v >= 1 and v <= 10, true, "in range")
		if i > 1 then
			eq(v > some[i - 1], true, "in order")
		end
	end
	eq(#Grid.pick(3, 0.01, fakeRandom()), 1, "always at least one")
end)

test("spots needed to finish", function()
	eq(Grid.needed(374, 0.85), 318, "lawn")
	eq(Grid.needed(20, 0.85), 17, "garden")
	eq(Grid.needed(20, 1), 20, "all")
	eq(Grid.needed(1, 0.1), 1, "at least one")
end)

test("server speed check", function()
	eq(Grid.fastEnough(Grid.BURST, 0, 25), true, "a first burst is fine")
	eq(Grid.fastEnough(Grid.BURST + 1, 0, 25), false, "but no more at once")
	eq(Grid.fastEnough(260, 10, 25), true, "25 a second for 10 s")
	eq(Grid.fastEnough(300, 10, 25), false, "too fast")
end)

test("tool motion", function()
	for name, motion in ToolMotion.TOOLS do
		for i = 0, 40 do
			local x, y, z = ToolMotion.offset(motion, i * 0.037)
			local far = math.sqrt(x * x + y * y + z * z)
			eq(far <= motion.size * 1.05 + 1e-9, true, `{name} stays within its size`)
		end
		if motion.hand then
			eq(#motion.hand, 3, `{name} hand is x, y, z`)
			eq(motion.hand[3] < 0, true, `{name} works in front of the body`)
			-- Within an arm's reach of the right shoulder (about 1, 1.3, 0 from the root).
			local dx, dy, dz = motion.hand[1] - 1, motion.hand[2] - 1.3, motion.hand[3]
			eq(math.sqrt(dx * dx + dy * dy + dz * dz) < 3.2, true, `{name} is within reach`)
		end
	end
	local x, y, z = ToolMotion.offset(ToolMotion.TOOLS.Sponge, 0)
	eq(x, ToolMotion.TOOLS.Sponge.size, "a circle starts at its right edge")
	eq(y == 0 and z == 0, true, "a circle stays in its plane")
end)

test("group dog walk", function()
	local job = Jobs.GroupDogWalk
	eq(#job.steps, 4, "collect, walk, extras, home")
	eq(
		`{job.steps[1].route}/{job.steps[2].route}/{job.steps[3].route}/{job.steps[4].route}`,
		"Collect/Out/Extras/Back",
		"the parts"
	)
	eq(job.tipFrom, "Extras", "the tip comes from the extra stops")
	-- The owner's table: 1 dog at level 3 is the dog walk; 2, 3 and 4 dogs at levels 4, 5 and 6.
	eq(`{Jobs.DogWalking.unlockLevel}/{Jobs.DogWalking.pay}/{Jobs.DogWalking.xp}`, "3/100/45", "one dog")
	for _, w in { { 4, 2, 125, 55 }, { 5, 3, 150, 65 }, { 6, 4, 175, 75 }, { 9, 4, 175, 75 } } do
		local size = DogWalks.packFor(job, w[1])
		eq(size and size.dogs, w[2], `level {w[1]}: {w[2]} dogs`)
		local pay, xp = DogWalks.terms(job, w[2])
		eq(`{pay}/{xp}`, `{w[3]}/{w[4]}`, `{w[2]} dogs pay and XP`)
		eq(Quality.tip(pay, 1), math.floor(w[3] * 0.2 + 0.5), `{w[2]} dogs: the biggest tip is 20%`)
	end
	eq(DogWalks.packFor(job, 3), nil, "no group walks before level 4")
	eq(`{DogWalks.terms(Jobs.Gardening, nil)}`, "50", "other jobs keep their own pay")
	-- Every dog owner offers it, has something to say about it, and their dog has a nature.
	local owners = {}
	for id, npc in NPCs do
		if npc.dog then
			table.insert(owners, npc.address)
			eq(table.find(npc.jobs, "GroupDogWalk") ~= nil, true, `{id} offers group walks`)
			eq(npc.needs.GroupDogWalk ~= nil and #npc.needs.GroupDogWalk > 0, true, `{id} says why`)
			eq(DogWalks.NATURES[npc.dog.nature or ""] ~= nil, true, `{npc.dog.name} has a nature`)
			eq(npc.levelRequired <= job.unlockLevel, true, `{id} calls by level 4`)
		end
	end
	eq(#owners >= 4, true, "enough dogs for a group of 4")
	-- The pack: the caller first, then the nearest dogs.
	for _, caller in owners do
		for n = 2, 4 do
			local pack = DogWalks.choosePack(caller, owners, n)
			eq(#pack, n, `{caller}: {n} dogs`)
			eq(pack[1], caller, "the caller's dog first")
			local dogs = {}
			for _, address in pack do
				table.insert(dogs, { name = address, address = address })
			end
			for _, routeId in DogWalks.GROUP_ROUTES do
				local route = DogWalks.ROUTES[routeId]
				local collect, _, _, back, collectDogs, backDogs = DogWalks.groupLegs(route, dogs)
				eq(#collect, n - 1, "a stop for each other dog")
				-- Every dog goes home, the caller's last, at its own door.
				local home = {}
				for k, slot in backDogs do
					if slot > 0 then
						table.insert(home, slot)
						local p = DogWalks.PICKUPS[pack[slot]]
						eq(back[k].x == p.x and back[k].z == p.z, true, "taken to its own door")
					end
				end
				eq(#home, n, "every dog goes home")
				eq(home[#home], 1, "the caller's dog last")
				eq(#collectDogs, n - 1, "every other dog is picked up")
				-- The shortest walk can't beat the minimum time at walking pace.
				local seconds = DogWalks.groupLength(route, dogs, false) / DogWalks.WALK_SPEED
				eq(
					seconds >= job.minSeconds,
					true,
					`{caller} {n} dogs {routeId}: {math.floor(seconds)} s walk`
				)
			end
		end
	end
end)

-- Professional skills -----------------------------------------------------------
test("the seven skills, each once", function()
	local seen = {}
	for _, skill in Skills.LIST do
		eq(seen[skill.id], nil, `{skill.id} twice`)
		seen[skill.id] = true
		eq(Skills.isSkill(skill.id), true, skill.id)
	end
	eq(#Skills.LIST, 7, "skills")
	eq(Skills.isSkill("Juggling"), false, "unknown skill")
	eq(Skills.isSkill(nil), false, "nil")
end)

test("every job awards known skills, in whole amounts", function()
	for id, job in Jobs do
		local award = job.skills
		assert(award and next(award), `{id} awards no skill experience`)
		eq(Skills.isValidAward(award), true, `{id} award`)
		for _, size in job.pack or {} do
			assert(size.skills, `{id} {size.dogs} dogs has no award`)
			eq(Skills.isValidAward(size.skills), true, `{id} {size.dogs} dogs award`)
		end
	end
end)

test("skill experience doesn't change pay or XP", function()
	-- The approved job table test checks pay and XP; here, the award is only read, never added to them.
	local job = Jobs.LawnMowing
	local award = Skills.awardFor(job)
	eq(award.Landscaping, 35, "Landscaping")
	eq(award.CustomerService, 5, "Customer Service")
	eq(job.pay, 75, "pay")
	eq(job.xp, 35, "XP")
	award.Landscaping = 999
	eq(Jobs.LawnMowing.skills.Landscaping, 35, "the config is never changed through an award")
end)

test("a group dog walk awards by how many dogs went", function()
	local walk = Jobs.GroupDogWalk
	eq(Skills.awardFor(walk, 2).AnimalCare, 55, "2 dogs")
	eq(Skills.awardFor(walk, 3).AnimalCare, 65, "3 dogs")
	eq(Skills.awardFor(walk, 4).AnimalCare, 75, "4 dogs")
	eq(Skills.awardFor(walk, 4).CustomerService, 5, "4 dogs, customer service")
	eq(Skills.awardFor(walk, 7).AnimalCare, 55, "an unknown size: the job's own award")
	eq(Skills.awardFor(Jobs.DogWalking, 3).AnimalCare, 45, "a single walk ignores a dog count")
end)

test("a bad award in the config never reaches a save", function()
	local award = Skills.awardFor({
		skills = { Landscaping = 10, Juggling = 5, Cleaning = -3, Logistics = 2.5, AnimalCare = 0 },
	})
	eq(award.Landscaping, 10, "good entry")
	eq(award.Juggling, nil, "unknown skill")
	eq(award.Cleaning, nil, "negative")
	eq(award.Logistics, nil, "fraction")
	eq(award.AnimalCare, nil, "zero")
	eq(next(Skills.awardFor({})), nil, "no award: nothing")
end)

test("awards add up in the saved totals", function()
	local totals = { Landscaping = 10 }
	Skills.add(totals, { Landscaping = 25, CustomerService = 5 })
	Skills.add(totals, { CustomerService = 5 })
	eq(totals.Landscaping, 35, "Landscaping")
	eq(totals.CustomerService, 10, "Customer Service")
end)

test("the skill backfill credits finished jobs once", function()
	local data = {
		DataVersion = 1,
		TotalXP = 500,
		Stats = {
			JobsCompleted = 12, -- 2 from before ByJob existed: not credited
			ByJob = { Gardening = 3, LawnMowing = 1, GroupDogWalk = 2, FencePainting = 4, OldJob = 9 },
		},
	}
	eq((Migrations.run(data)), true, "migrated")
	eq(data.DataVersion, Migrations.CURRENT_VERSION, "version")
	local s = data.SkillXP
	eq(s.Landscaping, 3 * 25 + 35, "Landscaping")
	eq(s.AnimalCare, 2 * 55, "group walks at the 2-dog award")
	eq(s.PropertyMaintenance, 4 * 85, "Property Maintenance")
	eq(s.CustomerService, (3 + 1 + 2 + 4) * 5, "Customer Service")
	eq(s.Cleaning, nil, "nothing for skills not earned")
	eq(data.TotalXP, 500, "player XP untouched")
	eq(data.Stats.ByJob.Gardening, 3, "job counts untouched")
	-- Loading the save again: already up to date, so nothing more.
	eq((Migrations.run(data)), true, "loads again")
	eq(s.Landscaping, 3 * 25 + 35, "not credited twice")
	eq(s.CustomerService, 50, "not credited twice")
end)

test("the skill backfill handles saves with no job counts", function()
	local old = { DataVersion = 1, Stats = { JobsCompleted = 3 } }
	eq((Migrations.run(old)), true, "migrated")
	eq(next(old.SkillXP), nil, "nothing to credit")
	local ancient = { Cash = 5 } -- from before versions existed
	eq((Migrations.run(ancient)), true, "migrated")
	eq(type(ancient.SkillXP), "table", "SkillXP made")
	-- A new player's save is already at the current version: never backfilled.
	local new =
		{ DataVersion = Migrations.CURRENT_VERSION, SkillXP = {}, Stats = { ByJob = { Gardening = 5 } } }
	eq((Migrations.run(new)), true, "new player")
	eq(new.SkillXP.Landscaping, nil, "new players aren't backfilled")
end)

test("the backfill only names real jobs and skills", function()
	for jobId, award in Migrations.SKILL_BACKFILL do
		assert(Jobs[jobId], `{jobId} is not a job`)
		eq(Skills.isValidAward(award), true, `{jobId} backfill award`)
	end
	-- Jobs added after the backfill shipped (2026-12-09) could not have been finished before it, so
	-- they are never in it; every older job is.
	local added = {
		CenterGardening = true,
		FloorSweeping = true,
		HardwareDelivery = true,
		ThreadsDelivery = true,
		GroundsCleanup = true,
		HomeCleaning = true,
		ThreadsRoute = true, -- (Milestone 7A)
		GroceryRoute = true,
		HardwareRoute = true,
		MixedRoute = true,
	}
	for jobId, job in Jobs do
		if added[jobId] or job.unlockLevel >= 11 then -- (Level 11's jobs too)
			eq(Migrations.SKILL_BACKFILL[jobId], nil, `{jobId} came after the backfill`)
		else
			assert(Migrations.SKILL_BACKFILL[jobId], `{jobId} has no backfill award`)
		end
	end
end)

test("skill experience grows with job quality", function()
	eq(Skills.multiplierFor(0.85), 1, "85%")
	eq(Skills.multiplierFor(0.8999), 1, "89.99% is 89% on the card")
	eq(Skills.multiplierFor(0.90), 1.10, "90%")
	eq(Skills.multiplierFor(0.94), 1.10, "94%")
	eq(Skills.multiplierFor(0.95), 1.25, "95%")
	eq(Skills.multiplierFor(0.996), 1.25, "99.6% is 99% on the card")
	eq(Skills.multiplierFor(1), 1.5, "100%")
	eq(Skills.multiplierFor(0.5), 1, "below 85% (dev panel only)")
	local mow = Jobs.LawnMowing
	eq(Skills.awardFor(mow, nil, 0.85).Landscaping, 35, "85%")
	eq(Skills.awardFor(mow, nil, 0.92).Landscaping, 39, "90%: 38.5 rounds up")
	eq(Skills.awardFor(mow, nil, 0.97).Landscaping, 44, "95%: 43.75 rounds up")
	eq(Skills.awardFor(mow, nil, 1).Landscaping, 53, "100%: 52.5 rounds up")
	eq(Skills.awardFor(mow, nil, 0.92).CustomerService, 6, "5 x 1.10")
	eq(Skills.awardFor(mow, nil, 1).CustomerService, 8, "5 x 1.50")
	eq(Skills.awardFor(Jobs.GroupDogWalk, 4, 1).AnimalCare, 113, "4-dog walk at 100%: 112.5")
	eq(Skills.awardFor(mow).Landscaping, 35, "no quality given: 1.00x")
	eq(mow.pay, 75, "pay unchanged")
	eq(mow.xp, 35, "XP unchanged")
end)

test("the quality bonus tiers are in order and never below 1x", function()
	local last = math.huge
	for _, tier in Skills.QUALITY_BONUS do
		assert(tier.at < last, "tiers go from highest to lowest")
		assert(tier.multiplier >= 1, "no tier takes experience away")
		last = tier.at
	end
end)

test("each skill keeps a work record", function()
	local stats = {}
	local award = Skills.awardFor(Jobs.WindowCleaning, nil, 1)
	Skills.record(stats, award, 100)
	Skills.record(stats, Skills.awardFor(Jobs.HouseCleaning, nil, 0.9), 90)
	local cleaning = stats.Cleaning
	eq(cleaning.jobs, 2, "Cleaning jobs")
	eq(cleaning.perfect, 1, "perfect")
	eq(Skills.lifetimeAverage(cleaning), 95, "lifetime average")
	eq(Skills.recentAverage(cleaning), 95, "recent average")
	eq(stats.PropertyMaintenance.jobs, 1, "window cleaning only")
	eq(stats.CustomerService.jobs, 2, "every job")
	eq(stats.Logistics, nil, "skills not earned have no record")
	eq(Skills.lifetimeAverage(nil), nil, "no record: no average")
end)

test("the recent average covers the last 20 jobs, so standing can improve", function()
	local stats = {}
	local award = { Landscaping = 35 }
	for _ = 1, 30 do
		Skills.record(stats, award, 85)
	end
	for _ = 1, 20 do
		Skills.record(stats, award, 100)
	end
	local rec = stats.Landscaping
	eq(#rec.recent, 20, "only 20 kept")
	eq(Skills.recentAverage(rec), 100, "the last 20 were perfect")
	eq(Skills.lifetimeAverage(rec), (30 * 85 + 20 * 100) / 50, "lifetime keeps everything")
	eq(rec.jobs, 50, "jobs")
	eq(rec.perfect, 20, "perfect")
end)

test("work records start from the job counts, without made-up quality", function()
	local data = {
		DataVersion = 2,
		SkillXP = { Landscaping = 110 },
		Stats = { ByJob = { Gardening = 3, LawnMowing = 1, WindowCleaning = 2 } },
	}
	eq((Migrations.run(data)), true, "migrated")
	eq(data.SkillStats.Landscaping.jobs, 4, "Landscaping jobs")
	eq(data.SkillStats.CustomerService.jobs, 6, "Customer Service jobs")
	eq(data.SkillStats.Cleaning.jobs, 2, "Cleaning jobs")
	eq(data.SkillStats.Landscaping.rated, 0, "no quality yet")
	eq(Skills.recentAverage(data.SkillStats.Landscaping), nil, "not rated yet")
	eq(data.SkillXP.Landscaping, 110, "skill experience untouched")
	eq((Migrations.run(data)), true, "loads again")
	eq(data.SkillStats.Landscaping.jobs, 4, "not counted twice")
	-- a job afterwards adds to the backfilled record
	Skills.record(data.SkillStats, { Landscaping = 35 }, 100)
	eq(data.SkillStats.Landscaping.jobs, 5, "jobs")
	eq(Skills.lifetimeAverage(data.SkillStats.Landscaping), 100, "average of rated jobs only")
end)

test("the window pole reaches the glass from every stand distance", function()
	local job = Jobs.WindowCleaning
	for _, step in job.steps do
		for _, out in Windows.STAND do
			-- the tool works `ahead` in front of the player; the glass must be within `reach` of it
			eq(math.abs(out - step.ahead) <= step.reach, true, `{step.label} from {out} studs out`)
		end
	end
end)

test("residents are customers' bodies, not new customers", function()
	local n = 0
	for id, def in Residents.list do
		n += 1
		local npc = NPCs[id]
		eq(npc ~= nil, true, `{id} is a customer`)
		eq(def.npcId, id, `{id} keyed by its customer id`)
		eq(def.property, npc.address, `{id} keeps clear of jobs at their own address`)
		eq(def.animations.Walk ~= nil and def.animations.Idle ~= nil, true, `{id} can walk and idle`)
		-- every spot used is a node, every link joins nodes, and every node can be reached
		for _, l in def.links do
			eq(def.nodes[l[1]] ~= nil and def.nodes[l[2]] ~= nil, true, `{id} link {l[1]}-{l[2]}`)
		end
		local first = next(def.nodes)
		for name in def.nodes do
			eq(Routine.path(def.nodes, def.links, first, name) ~= nil, true, `{id} can walk to {name}`)
		end
		local seen = {}
		for _, a in def.activities do
			eq(def.nodes[a.at] ~= nil, true, `{id} {a.id} is at a node`)
			eq(def.animations[a.pose] ~= nil, true, `{id} {a.id} has its animation`)
			eq(a.seconds[1] > 0 and a.seconds[2] >= a.seconds[1], true, `{id} {a.id} lasts a while`)
			eq(seen[a.id], nil, `{id} {a.id} listed once`)
			seen[a.id] = true
		end
		eq(#def.activities >= 4, true, `{id} has a varied routine`)
		eq(def.safe.default ~= nil, true, `{id} has somewhere to wait during a job`)
		for jobId, a in def.safe do
			eq(def.nodes[a.at] ~= nil, true, `{id} waits at a node during {jobId}`)
		end
		eq(def.walkSpeed > 0 and def.walkSpeed < 16, true, `{id} walks slower than a player`)
	end
	eq(Residents.list.Henderson.npcId, "Henderson", "the prototype is Mrs. Henderson")
	-- every customer lives in Maplewood
	local customers = 0
	for id, npc in NPCs do
		if npc.district ~= nil then
			continue -- (Level 11) Westbridge's customers have no bodies yet
		end
		customers += 1
		eq(Residents.list[id] ~= nil, true, `{id} has a body`)
	end
	eq(n, customers, "one resident per customer")
	-- neighbors who share a front (the apartment building) never stand in the same spot
	local taken: { [string]: string } = {}
	for id, def in Residents.list do
		for name, p in def.nodes do
			local key = `{p[1]},{p[2]}`
			eq(taken[key] == nil or taken[key] == id, true, `{id} {name} is their own spot`)
			taken[key] = id
		end
	end
end)

test("residents are drawn nearest first, fewer and closer when frames run slow", function()
	local levels = Residents.DRAW_LEVELS
	eq(#levels >= 2, true, "more than one drawing level")
	eq(levels[1].distance, Residents.DRAW_DISTANCE, "the first level draws as far as before")
	for i = 2, #levels do
		eq(levels[i].distance < levels[i - 1].distance, true, `level {i} draws closer`)
		eq(levels[i].count < levels[i - 1].count, true, `level {i} draws fewer`)
	end
	eq(levels[1].count >= 16, true, "a quick screen can draw every customer")
	eq(Residents.SLOW_FRAME > Residents.QUICK_FRAME, true, "a gap between stepping down and back up")
	eq(Residents.NEAR < Residents.FAR and Residents.FAR <= Residents.DRAW_DISTANCE, true, "update bands")
	eq(Residents.MID_RATE > Residents.FAR_RATE, true, "farther residents update less often")
end)

test("a resident's plan: walks and holds over time", function()
	local plan: Routine.Plan = {
		t0 = 100,
		activity = "Test",
		legs = {
			{ seconds = 2, pose = "Idle" },
			{ walk = { { 0, 0 }, { 0, -8 }, { 6, -8 } }, speed = 4 },
			{ seconds = 5, pose = "Tend", face = 1.5 },
		},
	}
	eq(Routine.duration(plan), 2 + 14 / 4 + 5, "duration")
	local s = Routine.at(plan, 101)
	eq(s.moving, false, "settling first")
	eq(s.pose, "Idle", "settle pose")
	s = Routine.at(plan, 103)
	eq(s.moving, true, "walking")
	eq(s.x, 0, "on the first stretch")
	eq(s.z, -4, "4 studs along")
	eq(math.abs(s.yaw) < 1e-9, true, "facing -Z")
	s = Routine.at(plan, 104.5)
	eq(s.z, -8, "round the corner")
	eq(math.abs(s.x - 2) < 1e-9, true, "2 studs into the second stretch")
	eq(math.abs(s.yaw - Routine.yaw(0, -8, 6, -8)) < 1e-9, true, "facing +X")
	s = Routine.at(plan, 108)
	eq(s.moving, false, "arrived")
	eq(s.pose, "Tend", "doing the activity")
	eq(s.yaw, 1.5, "facing the activity")
	eq(s.x, 6, "at the end of the walk")
	s = Routine.at(plan, 200)
	eq(s.done, true, "plan over")
	eq(s.pose, "Tend", "holds the last pose")
	eq(Routine.at(plan, 50).pose, "Idle", "before the start: where it begins")
end)

test("a resident's walks follow the links, by the shortest way", function()
	local nodes = { A = { 0, 0 }, B = { 10, 0 }, C = { 10, 10 }, D = { 0, 10 } }
	local links = { { "A", "B" }, { "B", "C" }, { "C", "D" } }
	local p = Routine.path(nodes, links, "A", "D")
	eq(p and table.concat(p, ""), "ABCD", "around, not across")
	-- starting partway along B-C, heading for D: on to C, not back to B
	local r = Routine.route(nodes, links, 10, 6, "D")
	eq(#r, 3, "here, C, D")
	eq(r[2][1] == 10 and r[2][2] == 10, true, "via C")
	-- already there
	eq(#Routine.route(nodes, links, 0, 10, "D"), 1, "no walk")
	eq(Routine.path(nodes, { { "A", "B" } }, "A", "D"), nil, "no way")
end)

test("a walk leg can be a jog, and says how fast it goes", function()
	local plan: Routine.Plan = {
		t0 = 0,
		activity = "Jog",
		legs = {
			{ walk = { { 0, 0 }, { 0, -20 } }, speed = 10, pose = "Run" },
			{ seconds = 3, pose = "Idle" },
		},
	}
	local s = Routine.at(plan, 1)
	eq(s.moving, true, "running")
	eq(s.pose, "Run", "the leg's pose")
	eq(s.speed, 10, "the leg's speed")
	s = Routine.at(plan, 2.5)
	eq(s.moving and 0 or s.speed, 0, "standing: no speed")
	eq(s.pose, "Idle", "then standing")
	-- an ordinary walk is still "Walk"
	local walk =
		Routine.at({ t0 = 0, activity = "", legs = { { walk = { { 0, 0 }, { 8, 0 } }, speed = 4 } } }, 1)
	eq(walk.pose, "Walk", "default walk pose")
	eq(walk.speed, 4, "walk speed")
end)

test("a pause before setting off stands where the walk starts, not at the map's center", function()
	local plan: Routine.Plan = {
		t0 = 100,
		activity = "Door",
		legs = {
			{ seconds = 2, pose = "Look" },
			{ walk = { { 64, -28.5 }, { 49, -26 } }, speed = 5 },
		},
	}
	for _, t in { 99, 100, 101.5 } do
		local s = Routine.at(plan, t)
		eq(s.x, 64, `x at {t}`)
		eq(s.z, -28.5, `z at {t}`)
		eq(s.moving, false, `standing at {t}`)
		eq(s.pose, "Look", `pose at {t}`)
	end
	-- facing the way they'll set off (west, a little south)
	local s = Routine.at(plan, 101)
	eq(math.abs(s.yaw - Routine.yaw(64, -28.5, 49, -26)) < 1e-9, true, "facing along the walk")
end)

test("pedestrians: a library of bodies and a small, adjustable crowd", function()
	local kinds = {}
	local n = 0
	for name, t in Pedestrians.TEMPLATES do
		n += 1
		eq(t.model, name, `{name} model name`)
		kinds[t.kind] = (kinds[t.kind] or 0) + 1
		eq(Pedestrians.SPEEDS[t.kind] ~= nil, true, `{name} has a walking speed`)
		eq(t.walkAnimationPace > 0 and t.runAnimationPace > 0, true, `{name} has paces`)
	end
	eq(n, 10, "ten bodies")
	eq(kinds.man, 3, "three men")
	eq(kinds.woman, 3, "three women")
	eq(kinds.teen, 2, "two teenagers")
	eq(kinds.senior, 2, "two seniors")
	local total = 0
	for role, count in Districts.Maplewood.pedestrians do
		total += count
		eq(Pedestrians.MANNERS[role] ~= nil, true, `{role} has manners`)
		local bodies = 0
		for _, t in Pedestrians.TEMPLATES do
			if t.roles[role] then
				bodies += 1
			end
		end
		eq(bodies >= math.min(count, 2), true, `enough bodies for {role}s`)
	end
	eq(total, 6, "6 out at once in Maplewood")
	eq(Districts.Maplewood.pedestrians.dog, 2, "two dog walkers")
	local roleCounts = Districts.Maplewood.pedestrians
	eq(roleCounts.jogger >= 1 and roleCounts.jogger <= 2, true, "one or two joggers")
	eq(roleCounts.shopper >= 1 and roleCounts.shopper <= 3, true, "one to three shoppers")
	eq(roleCounts.casual >= 2 and roleCounts.casual <= 5, true, "two to five strolling")
	for _, pose in { "Walk", "Run", "Idle", "Look" } do
		eq(Pedestrians.ANIMATIONS[pose] ~= nil, true, `{pose} animation`)
	end
	-- each dog walker's dog is one of the job's breeds (their own copy)
	eq(next(DogWalks.BREEDS) ~= nil, true, "dog breeds to choose from")
	-- drawing levels match the customers' (stepped down together)
	eq(#Pedestrians.DRAW_LEVELS, #Residents.DRAW_LEVELS, "same number of levels")
	for i = 2, #Pedestrians.DRAW_LEVELS do
		local a, b = Pedestrians.DRAW_LEVELS[i - 1], Pedestrians.DRAW_LEVELS[i]
		eq(b.distance < a.distance and b.count < a.count, true, `level {i} draws fewer, closer`)
	end
	eq(Pedestrians.DRAW_LEVELS[1].count >= total, true, "a quick screen can draw everyone")
end)

test("pedestrians keep to sidewalks and paths, and cross only at crosswalks", function()
	local nodes, links = Pedestrians.nodes, Pedestrians.links
	for _, l in links do
		eq(nodes[l[1]] ~= nil and nodes[l[2]] ~= nil, true, `link {l[1]}-{l[2]}`)
	end
	for name in nodes do
		eq(Routine.path(nodes, links, "N_Park", name) ~= nil, true, `can walk to {name}`)
	end
	local crossing = {}
	for _, c in Pedestrians.CROSSWALKS do
		crossing[`{c.a}|{c.b}`] = c.id
		crossing[`{c.b}|{c.a}`] = c.id
	end
	-- the streets (tools/build-map.luau): Main St |z| < 14, Maple Ave |x| < 14, Birch Ct z 116-136
	local function onRoad(x: number, z: number): boolean
		return math.abs(z) < 14 or math.abs(x) < 14 or (z > 116 and z < 136)
	end
	-- the crosswalks' painted bars (6 wide), where crossing is allowed
	local function onCrosswalk(x: number, z: number): boolean
		return (math.abs(x) < 14 and z >= -20 and z <= -14)
			or (math.abs(x) < 14 and z >= 14 and z <= 20)
			or (math.abs(z) < 14 and x >= -20 and x <= -14)
			or (math.abs(z) < 14 and x >= 14 and x <= 20)
			or (math.abs(z) < 14 and x >= 73 and x <= 79)
	end
	-- the house lots: x 64 wide around -126, -54, 54, 126; Oak Ln z 22-108, Birch Ct z 144-232
	local function onLot(x: number, z: number): boolean
		for _, cx in { -126, -54, 54, 126 } do
			if math.abs(x - cx) < 32 and ((z > 22 and z < 108) or (z > 144 and z < 232)) then
				return true
			end
		end
		return false
	end
	-- each way along a link: its lane to the right of the middle
	for _, l in links do
		local a, b = nodes[l[1]], nodes[l[2]]
		local len = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
		local ux, uz = (b[1] - a[1]) / len, (b[2] - a[2]) / len
		local lane = (if crossing[`{l[1]}|{l[2]}`] then Pedestrians.CROSS_LANE else Pedestrians.LANE)
		for i = 0, math.ceil(len * 2) do
			local f = math.min(1, i / (len * 2))
			for _, side in { -lane, 0, lane } do
				local x = a[1] + (b[1] - a[1]) * f - uz * side
				local z = a[2] + (b[2] - a[2]) * f + ux * side
				if crossing[`{l[1]}|{l[2]}`] then
					if onRoad(x, z) then
						eq(onCrosswalk(x, z), true, `{l[1]}-{l[2]} stays on the crosswalk at {x},{z}`)
					end
				else
					eq(onRoad(x, z), false, `{l[1]}-{l[2]} keeps off the street at {x},{z}`)
				end
				eq(onLot(x, z), false, `{l[1]}-{l[2]} keeps off the lots at {x},{z}`)
			end
		end
	end
	-- stops, joggers' points and the edges are all on the network
	local roles = Districts.Maplewood.pedestrians
	local seen = {}
	for _, s in Pedestrians.STOPS do
		eq(nodes[s.at] ~= nil, true, `stop {s.at} is a node`)
		eq(seen[s.at], nil, `one stop at {s.at}`)
		seen[s.at] = true
		eq(Pedestrians.ANIMATIONS[s.pose] ~= nil, true, `stop {s.at} pose`)
		eq(s.seconds[1] > 0 and s.seconds[2] >= s.seconds[1], true, `stop {s.at} lasts a while`)
		for role in s.weights do
			eq(roles[role] ~= nil, true, `stop {s.at}: {role} is a role`)
		end
		eq(s.property == nil or (function()
			for _, npc in NPCs do
				if npc.address == s.property then
					return true
				end
			end
			return false
		end)(), true, `stop {s.at}: its property is a customer's address`)
	end
	for role in roles do
		if role ~= "jogger" then
			local n = 0
			for _, s in Pedestrians.STOPS do
				if (s.weights[role] or 0) > 0 then
					n += 1
				end
			end
			eq(n >= 4, true, `{role}s have places to go`)
		end
	end
	for _, name in Pedestrians.JOG_TO do
		eq(nodes[name] ~= nil, true, `jog point {name}`)
	end
	for _, name in Pedestrians.EDGES do
		eq(nodes[name] ~= nil, true, `edge {name}`)
	end
end)

-- Active businesses and public spaces (Milestone 4D) --------------------------
test("a stand can be a short step away, and what follows carries on from there", function()
	local plan: Routine.Plan = {
		t0 = 0,
		activity = "Bench",
		legs = {
			{ walk = { { 0, 0 }, { 10, 0 } }, speed = 5 },
			{ seconds = 1, pose = "Idle", face = 0 },
			{ seconds = 10, pose = "Sit", face = 0, at = { 10, 1 } },
			{ seconds = 1, pose = "Idle", face = 0, at = { 10, 0 } },
		},
	}
	local s = Routine.at(plan, 2.5)
	eq(s.x == 10 and s.z == 0 and s.pose == "Idle", true, "turns round in front first")
	s = Routine.at(plan, 6)
	eq(s.x == 10 and s.z == 1 and s.pose == "Sit" and not s.moving, true, "sits on the seat")
	s = Routine.at(plan, 13.5)
	eq(s.x == 10 and s.z == 0 and s.pose == "Idle", true, "stands up in front again")
	s = Routine.at(plan, 20)
	eq(s.done and s.x == 10 and s.z == 0, true, "the plan ends where they stood up")
end)

-- Fixtures inside the buildings (x0, z0, x1, z1), from the place: walks keep clear of them.
local FIXTURES = {
	{ 35.9, -53.3, 43.1, -48 }, -- Maple Market: the west aisle's shelves
	{ 54.9, -53.3, 62.1, -48 }, -- the east aisle's shelves
	{ 27, -59.9, 28.8, -48.5 }, -- canned goods (west wall)
	{ 69.2, -59.8, 71, -42.2 }, -- cereal and snacks (east wall)
	{ 28, -62.7, 70, -60.6 }, -- dairy case, bakery, drinks cooler (back wall)
	{ 29.4, -38.6, 42.6, -36 }, -- produce tables in the windows
	{ 55.4, -38.6, 68.6, -36 },
	{ 28.6, -33.7, 43.2, -31.1 }, -- produce stands on the sidewalk
	{ 54.8, -33.7, 69.4, -31.1 },
	{ 87.7, -49.6, 88.3, -44.4 }, -- Spoke & Pedal: the bicycles on the floor
	{ 99.7, -49.6, 100.3, -44.4 },
	{ 92.9, -49.7, 95.1, -44.3 }, -- the bicycle between them
	{ 85.2, -38.4, 106.8, -35.4 }, -- the window platform
	{ 86.9, -29.9, 96.1, -27.5 }, -- the bike rack out front
	{ 140.6, -38.4, 163.4, -35.4 }, -- Threads: the window platform
	{ 181.5, -38.4, 204.5, -35.4 }, -- Hartwell Hardware: the window platform
	{ 181, -46.8, 194, -44.2 }, -- the two rows of shelving
	{ 181, -53.8, 194, -51.2 },
	{ 197, -50, 203, -43 }, -- the stand of mowers and pressure washers
	{ 179.2, -62.95, 201, -60.8 }, -- the wall shelves at the back
	{ 54, -104.5, 59, -102.7 }, -- the Community Center lobby bench
}
for _, x in { 138, 148, 158 } do
	table.insert(FIXTURES, { x - 2.6, -47.9, x + 2.6, -46.1 }) -- Threads' racks, two rows
	table.insert(FIXTURES, { x - 2.6, -53.9, x + 2.6, -52.1 })
end

-- How far (x, z) is outside a box (negative: inside).
local function outside(box: { number }, x: number, z: number): number
	local dx = math.max(box[1] - x, x - box[3])
	local dz = math.max(box[2] - z, z - box[4])
	if dx <= 0 and dz <= 0 then
		return math.max(dx, dz)
	end
	return math.sqrt(math.max(dx, 0) ^ 2 + math.max(dz, 0) ^ 2)
end

-- Every point (with a lane either side) along the links of a network.
local function alongLinks(
	nodes: { [string]: { number } },
	links: { { string } },
	laneOf: (a: string, b: string) -> number,
	visit: (x: number, z: number, what: string) -> ()
)
	for _, l in links do
		local a, b = nodes[l[1]], nodes[l[2]]
		local len = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
		local ux, uz = (b[1] - a[1]) / len, (b[2] - a[2]) / len
		local lane = laneOf(l[1], l[2])
		for i = 0, math.ceil(len * 4) do
			local f = math.min(1, i / (len * 4))
			for _, side in { -lane, 0, lane } do
				visit(
					a[1] + (b[1] - a[1]) * f - uz * side,
					a[2] + (b[2] - a[2]) * f + ux * side,
					`{l[1]}-{l[2]}`
				)
			end
		end
	end
end

test("inside: shoppers and owners keep clear of counters, purchase points and fixtures", function()
	local doorway = {}
	for _, d in Pedestrians.DOORWAYS do
		doorway[`{d.a}|{d.b}`], doorway[`{d.b}|{d.a}`] = true, true
	end
	for _, l in Pedestrians.NARROW do
		doorway[`{l[1]}|{l[2]}`], doorway[`{l[2]}|{l[1]}`] = true, true
	end
	local crossing = {}
	for _, c in Pedestrians.CROSSWALKS do
		crossing[`{c.a}|{c.b}`], crossing[`{c.b}|{c.a}`] = true, true
	end
	local function pedLane(a: string, b: string): number
		return if doorway[`{a}|{b}`]
			then 0
			elseif crossing[`{a}|{b}`] then Pedestrians.CROSS_LANE
			else Pedestrians.LANE
	end
	local CLEAR = 0.6 -- the middle of anyone walking stays this far from a fixture's edge
	local function check(x: number, z: number, what: string)
		for i, box in Pedestrians.KEEP_CLEAR do
			eq(outside(box, x, z) >= CLEAR, true, `{what} keeps clear of purchase point {i} at {x},{z}`)
		end
		for i, box in FIXTURES do
			eq(outside(box, x, z) >= CLEAR, true, `{what} keeps clear of fixture {i} at {x},{z}`)
		end
	end
	alongLinks(Pedestrians.nodes, Pedestrians.links, pedLane, check)
	for id, def in Residents.list do
		alongLinks(def.nodes, def.links, function()
			return 0
		end, function(x, z, what)
			check(x, z, `{id} {what}`)
		end)
	end
	-- the doors: walked straight through, down the middle
	for _, d in Pedestrians.DOORWAYS do
		local a, b = Pedestrians.nodes[d.a], Pedestrians.nodes[d.b]
		eq(Routine.path(Pedestrians.nodes, Pedestrians.links, "N_Park", d.b) ~= nil, true, `{d.b} reachable`)
		local f = (d.z - a[2]) / (b[2] - a[2])
		local x = a[1] + (b[1] - a[1]) * f
		local z = a[2] + (b[2] - a[2]) * f
		if b[2] == a[2] then
			f = (d.x - a[1]) / (b[1] - a[1])
			x, z = d.x, a[2]
		end
		eq(f > 0 and f < 1, true, `{d.a}-{d.b} goes through its door`)
		eq(math.abs(x - d.x) < 0.5 and math.abs(z - d.z) < 0.5, true, `{d.a}-{d.b} through the middle`)
	end
end)

test("inside: shops to browse, a counter before leaving, and the lobby", function()
	local areas: { [string]: { stops: number, counters: number, property: string } } = {}
	for _, s in Pedestrians.STOPS do
		if s.area then
			local a = areas[s.area] or { stops = 0, counters = 0, property = s.property :: string }
			areas[s.area] = a
			eq(s.property, a.property, `{s.at}: one property per building`)
			if s.checkout then
				a.counters += 1
			else
				a.stops += 1
			end
			eq(s.weights.dog == nil, true, `{s.at}: no dogs inside`)
		end
	end
	for _, name in { "Market", "Bikes", "Clothes" } do
		eq(areas[name] ~= nil and areas[name].stops >= 4, true, `{name}: displays to browse`)
		eq(areas[name] and areas[name].counters, 1, `{name}: one counter`)
	end
	eq(areas.Center ~= nil and areas.Center.stops >= 2 and areas.Center.counters == 0, true, "the lobby")
	for _, s in Pedestrians.STOPS do
		if s.at == "M_Checkout" then
			eq(s.busyWith, "GroceryDelivery", "the market counter stays free for a grocery pickup")
		end
	end
	eq(Pedestrians.STAY > 0 and Pedestrians.STAY < 1, true, "they leave in the end")
	eq(Pedestrians.TO_COUNTER > 0 and Pedestrians.TO_COUNTER < 1, true, "the counter now and then")
	-- the shop owners work inside, mostly at the till, and wait there during a job
	for id, shop in
		{ Russo = "Maple Market", Cooper = "Spoke & Pedal", Harper = "Threads", Wilson = "Hartwell Hardware" }
	do
		local def = Residents.list[id]
		eq(def.property, shop, `{id} keeps {shop}`)
		for name, p in def.nodes do
			eq(p[2] < -39, true, `{id} {name} is inside`)
		end
		local till, total = 0, 0
		for _, a in def.activities do
			total += a.weight
			if a.at == "Till" then
				till += a.weight
			end
		end
		eq(till / total >= 0.45, true, `{id} is mostly at the till`)
		eq(def.safe.default.at, "Till", `{id} waits at the till during a job`)
		-- no dust to sweep where they work (Config/Floors)
		local tillAt = def.nodes.Till
		eq(
			Floors.within(Floors.PLACES[shop].keepOut, tillAt[1], tillAt[2]),
			true,
			`no sweeping at {id}'s till`
		)
	end
	-- Mr. Collins greets visitors in the lobby, and waits there during a job
	local collins = Residents.list.Collins
	eq(collins.safe.default.at, "Reception", "Mr. Collins waits at reception")
	local reception = false
	for _, a in collins.activities do
		reception = reception or a.at == "Reception"
	end
	eq(reception, true, "Mr. Collins has a reception spot")
	-- Mrs. Foster's park routine is as it was
	eq(#Residents.list.Foster.activities, 6, "Mrs. Foster keeps her routine")
end)

test("benches: walk up, turn round, sit on the seat, stand up again", function()
	local n = 0
	for _, b in Pedestrians.BENCHES do
		local front, seat = Pedestrians.benchSpots(b)
		eq(Pedestrians.nodes[b.id] ~= nil, true, `{b.id} is on the network`)
		eq(math.abs(b.lx * b.lx + b.lz * b.lz - 1) < 0.02, true, `{b.id} faces one way`)
		local toSeat = math.sqrt((seat[1] - b.x) ^ 2 + (seat[2] - b.z) ^ 2)
		local toFront = math.sqrt((front[1] - b.x) ^ 2 + (front[2] - b.z) ^ 2)
		eq(toSeat < 0.5 and toFront > 1 and toFront < 2.5, true, `{b.id} seat and front`)
	end
	for _, s in Pedestrians.STOPS do
		if s.sit then
			n += 1
			eq(s.pose, "Sit", `{s.at} sits`)
			eq(s.face ~= nil, true, `{s.at} faces out from the bench`)
		end
	end
	eq(n, #Pedestrians.BENCHES, "every bench is a stop")
	eq(Pedestrians.ANIMATIONS.Sit ~= nil, true, "a sitting animation")
	for name, t in Pedestrians.TEMPLATES do
		eq(t.sitLift > 1 and t.sitLift < 2, true, `{name} sits on the seat`)
	end
end)

-- Traffic (Milestone 4C) -----------------------------------------------------
-- A seeded stand-in for Roblox's Random, for routes.
local function seeded(seed: number)
	local x = seed
	local function nextNumber(): number
		x = (x * 1103515245 + 12345) % 2147483648
		return x / 2147483648
	end
	return {
		NextNumber = function(_self, lo: number?, hi: number?): number
			local f = nextNumber()
			if lo and hi then
				return lo + (hi - lo) * f
			end
			return f
		end,
		NextInteger = function(_self, lo: number, hi: number): number
			return math.min(hi, lo + math.floor(nextNumber() * (hi - lo + 1)))
		end,
	}
end

local function near(a: number, b: number, what: string, within: number?)
	if math.abs(a - b) > (within or 1e-6) then
		error(`{what}: expected {b}, got {a}`, 2)
	end
end

test("a vehicle speeds up to its speed and holds it", function()
	local m = { t0 = 10, s0 = 5, v0 = 0, a = 6, vT = 24 }
	local s, v = Drive.motion(m, 12)
	near(v, 12, "speed after 2 s")
	near(s, 5 + 12, "distance after 2 s")
	s, v = Drive.motion(m, 20)
	near(v, 24, "held speed")
	near(s, 5 + 48 + 24 * 6, "distance: 4 s speeding up, 6 s at 24")
	s, v = Drive.motion(m, 9)
	near(s, 5, "before it starts, where it was")
end)

test("braking to a stop stops exactly where it was planned to", function()
	local v0, d = 26, 40
	local m = { t0 = 0, s0 = 100, v0 = v0, a = -(v0 * v0) / (2 * d), vT = 0 }
	local s, v = Drive.motion(m, 60)
	near(v, 0, "stopped")
	near(s, 140, "stopped at the line", 1e-6)
end)

test("a speed plan survives being sent", function()
	local m = { t0 = 1796950000.125, s0 = 12.5, v0 = 26, a = -7.25, vT = 0 }
	local serial, back = Drive.decode(Drive.encode(42, m))
	eq(serial, 42, "route serial")
	local b = back :: any
	near(b.t0, m.t0, "t0", 1e-3)
	near(b.a, m.a, "a", 1e-3)
	eq(Drive.decode("nonsense"), nil, "bad text is ignored")
end)

test("paths carry straight on past their ends", function()
	local p = Drive.path({ { 0, 0 }, { 10, 0 }, { 10, 10 } })
	eq(p.length, 20, "length")
	local x, z = Drive.at(p, 15)
	near(x, 10, "x")
	near(z, 5, "z")
	x, z = Drive.at(p, -3)
	near(x, -3, "before the start")
	x, z = Drive.at(p, 23)
	near(z, 13, "past the end")
end)

test("a body faces its way along the road and steers into a turn", function()
	local straight = Drive.path({ { -100, 4.5 }, { 100, 4.5 } })
	local x, z, yaw, steer = Drive.pose(straight, 50, 4.67, 4.6)
	near(x, -50, "middle x")
	near(z, 4.5, "keeps its lane")
	near(yaw, -math.pi / 2, "faces east (+x)")
	near(steer, 0, "wheels straight")
	local route = Drive.route(Traffic, seeded(1), "MainEast", { "R" })
	local turn = route.turns[1]
	local _, _, _, s2 = Drive.pose(route.path, (turn.s0 + turn.s1) / 2, 4.67, 4.6)
	eq(s2 < -0.05, true, "right turn steers right")
end)

test("going straight along Main Street keeps right and meets its crosswalks in order", function()
	local route = Drive.route(Traffic, seeded(1), "MainEast", { "S" })
	near(route.path.length, 484, "end to end")
	eq(#route.turns, 0, "no turns")
	eq(#route.boxes, 1, "one junction")
	eq(route.boxes[1].id, "MainMaple", "Main and Maple")
	local ids = {}
	for _, c in route.crossings do
		table.insert(ids, c.id)
	end
	eq(table.concat(ids, " "), "MainWest MainEast Shops", "crosswalks")
	-- stopping short of the crosswalks puts the front behind the painted stop lines (-21.9, 69.6)
	local x = Drive.at(route.path, route.crossings[1].sEnter - route.crossings[1].stopGap)
	near(x, -22.3, "behind the line at Maple", 0.3)
	x = Drive.at(route.path, route.crossings[3].sEnter - route.crossings[3].stopGap)
	near(x, 69.2, "behind the line at the shops", 0.3)
	x = Drive.at(route.path, route.boxes[1].sEnter - route.boxes[1].stopBack)
	near(x, -22.3, "the all-way stop at the same line", 0.3)
end)

test("every route keeps to its side of the road and ends at the end of a street", function()
	local r = seeded(7)
	local turned = { L = 0, R = 0 }
	for _ = 1, 200 do
		local route = Drive.route(Traffic, r)
		for _, t in route.turns do
			turned[t.dir] += 1
		end
		local path = route.path
		local ex, ez = Drive.at(path, path.length)
		eq(math.abs(ex) == Traffic.EDGE or math.abs(ez) == Traffic.EDGE, true, "ends at an edge")
		local s = 0
		while s <= path.length do
			local x, z = Drive.at(path, s)
			local dx, dz = Drive.direction(path, s)
			-- on asphalt: Main (|z|<14), Maple (|x|<14) or Birch (116..136), kept 3.2 from the edge
			local margin = math.max(14 - math.abs(z), 14 - math.abs(x), 10 - math.abs(z - 126))
			if margin < 3.2 then
				error(`off the road at {x}, {z} (margin {margin})`)
			end
			-- outside the junctions, to the right of the road's middle
			local inJunction = math.abs(x) < 14 and (math.abs(z) < 14 or math.abs(z - 126) < 10)
			if not inJunction then
				local cx = if dz ~= 0 then 0 else x
				local cz = if dx ~= 0 then (if math.abs(z - 126) < 10 then 126 else 0) else z
				local rightX, rightZ = -dz, dx
				if (x - cx) * rightX + (z - cz) * rightZ <= 0 then
					error(`on the wrong side at {x}, {z}`)
				end
			end
			s += 3
		end
	end
	eq(turned.L > 20 and turned.R > 20, true, "turns both ways")
end)

test("ways through a junction that cross can't be taken at once; opposite ways can", function()
	local function box(lane: string, choice: string)
		-- its way through Main and Maple (northbound on Maple meets Birch Court first)
		for _, b in Drive.route(Traffic, seeded(3), lane, { choice, choice }).boxes do
			if b.id == "MainMaple" then
				return b
			end
		end
		error("no Main and Maple")
	end
	local east, west = box("MainEast", "S"), box("MainWest", "S")
	local north = box("MapleNorth", "S")
	eq(Drive.apart(east.points, west.points) > 8.5, true, "east and west straight on")
	eq(Drive.apart(east.points, north.points) < 1, true, "east crosses north")
	eq(Drive.apart(box("MainEast", "R").points, west.points) > 8.5, true, "a right turn and the far lane")
	eq(Drive.apart(box("MainEast", "L").points, box("MainWest", "L").points) < 8.5, true, "two left turns")
end)

test("traffic settings hang together", function()
	eq(Districts.Maplewood.vehicles, 3, "3 vehicles in Maplewood")
	local walkways = {}
	for _, c in Pedestrians.CROSSWALKS do
		walkways[c.id] = true
	end
	for _, c in Traffic.CROSSWALKS do
		eq(walkways[c.id], true, `crosswalk {c.id} is the pedestrians'`)
	end
	for name, t in Traffic.TYPES do
		eq(t.length > t.width and t.width > 5, true, `{name} size`)
		for _, color in t.colors do
			eq(Traffic.COLORS[color] ~= nil, true, `{name} color {color}`)
		end
	end
	eq(Traffic.HARD_BRAKING > Traffic.BRAKING, true, "hard braking is harder")
end)

test("the apartment stoop: one resident, never in front of a door", function()
	-- the stoop deck (x -78.5 to -61.5, z -26 to -23.6) and its two front doors (3 wide)
	local doors = { -75.9, -67.9 }
	local users = {}
	for id, def in Residents.list do
		local spots = table.clone(def.activities)
		for _, a in def.safe do
			table.insert(spots, a)
		end
		for _, a in spots do
			local p = def.nodes[a.at]
			if p[1] >= -78.5 and p[1] <= -61.5 and p[2] >= -26 and p[2] <= -23.6 then
				users[id] = true
				for _, x in doors do
					-- half a door plus a body's half-width
					eq(math.abs(p[1] - x) >= 2.5, true, `{id} {a.id} stands clear of the door at x {x}`)
				end
			end
		end
	end
	local count = 0
	for _ in users do
		count += 1
	end
	eq(count <= 1, true, "at most one resident spends time on the stoop")
end)

test("Mrs. Foster tends the planted flower beds, not the bare garden-job beds", function()
	local foster = Residents.list.Foster
	local tends = 0
	for _, a in foster.activities do
		if a.pose == "Tend" then
			tends += 1
			-- the planted beds by the entrance run z -42 to -32; the job-site soil is at z -68
			eq(a.face[2] >= -42 and a.face[2] <= -32, true, `{a.id} faces a planted bed`)
			local p = foster.nodes[a.at]
			eq(p[2] >= -42 and p[2] <= -32, true, `{a.id} stands beside it`)
			eq(a.seconds[2] <= 20, true, `{a.id} isn't bent over for long`)
		end
	end
	eq(tends, 2, "both beds")
end)

-- Atmosphere -------------------------------------------------------------------
local function soundId(id: string, what: string)
	eq(string.match(id, "^rbxassetid://%d+$") ~= nil, true, `{what} id`)
end

local function fadeCurve(curve: { [number]: number }, what: string)
	local far, last = -1, 1
	for distance, share in curve do
		eq(share >= 0 and share <= 1, true, `{what} share at {distance}`)
		if distance > far then
			far, last = distance, share
		end
	end
	eq(last, 0, `{what} is silent at its far end`)
end

test("background sounds are quiet layers with real recordings", function()
	for name, layer in { Town = Ambience.Town, Wind = Ambience.Wind } do
		soundId(layer.id, name)
		eq(layer.volume > 0 and layer.volume <= 1, true, `{name} volume`)
	end
	soundId(Ambience.Fountain.id, "fountain")
	fadeCurve(Ambience.Fountain.fade, "fountain")
	eq(Ambience.PARK_WIND > Ambience.Wind.volume and Ambience.PARK_WIND <= 1, true, "more wind in the park")
	for _, id in Ambience.Birds.ids do
		soundId(id, "birds")
	end
	fadeCurve(Ambience.Birds.fade, "birds")
	for _, range in
		{ Ambience.Birds.FIRST_WAIT, Ambience.Birds.GAP, Ambience.Birds.LENGTH, Ambience.Birds.SPEED }
	do
		eq(range[1] > 0 and range[1] <= range[2], true, "bird timing")
	end
	eq(Ambience.Birds.GAP[1] > Ambience.Birds.LENGTH[2] + 3, true, "birds rest between songs")
	eq(Ambience.Birds.NEAR < Ambience.Birds.FAR, true, "bird distance")
	eq(Ambience.DUCK > 0 and Ambience.DUCK < 1, true, "ambience dips under important sounds")
	eq(Ambience.INDOOR_OUTSIDE > 0 and Ambience.INDOOR_OUTSIDE < 1, true, "outdoors is quieter indoors")
	eq(
		Ambience.INDOOR_HIGH_GAIN < Ambience.INDOOR_MID_GAIN and Ambience.INDOOR_MID_GAIN <= 0,
		true,
		"muffled"
	)
end)

test("every room has a sound, and homes are the default", function()
	eq(Ambience.RoomSounds.Home ~= nil, true, "home sound")
	for building, kind in Ambience.ROOMS do
		eq((Ambience.RoomSounds :: any)[kind] ~= nil, true, `{building} -> {kind}`)
	end
	for kind, layer in Ambience.RoomSounds :: any do
		soundId(layer.id, kind)
		eq(layer.volume > 0 and layer.volume <= 1, true, `{kind} volume`)
	end
end)

test("footsteps: every ground has a walking loop at walking pace and natural pitch", function()
	for material, kind in Ambience.FLOORS do
		eq((Ambience.Footsteps :: any)[kind] ~= nil, true, `{material} -> {kind}`)
	end
	for kind, step in Ambience.Footsteps :: any do
		soundId(step.id, kind)
		-- the pitch shift that undoes the speed-up must be within what Roblox allows (0.5-2)
		eq(1 / step.speed >= 0.5 and 1 / step.speed <= 2, true, `{kind} pitch`)
		eq(step.volume > 0 and step.volume <= 1, true, `{kind} volume`)
	end
	eq(Ambience.FLOORS.Grass, "Grass", "grass")
	eq(Ambience.FLOORS.Concrete, "Pavement", "sidewalk")
	eq(Ambience.FLOORS.WoodPlanks, "Wood", "shop floors")
	eq(Ambience.FLOORS.Marble, "Hard", "grocery floor")
end)

test("fountain water falls from each rim into the water below", function()
	local f = Scenery.Fountain
	eq(Ambience.Fountain.x == f.x and Ambience.Fountain.z == f.z, true, "sound comes from the fountain")
	local park = Ambience.PARK
	eq(
		math.abs(f.x - park.x) < park.width / 2 and math.abs(f.z - park.z) < park.depth / 2,
		true,
		"in the park"
	)
	for i, fall in f.falls do
		eq(fall.fromY > fall.toY, true, `fall {i} goes down`)
		eq(fall.toRadius >= fall.fromRadius, true, `fall {i} spills outward`)
		eq(fall.streams >= 8 and fall.streams <= 40, true, `fall {i} streams`)
		if i > 1 then
			-- lands in the pool below the previous bowl, outside it
			eq(fall.fromY <= f.falls[i - 1].toY, true, `fall {i} is below fall {i - 1}`)
			eq(fall.fromRadius > f.falls[i - 1].toRadius, true, `fall {i} is the wider bowl`)
		end
	end
	for _, r in f.ripples do
		local landing = false
		for _, fall in f.falls do
			if math.abs(fall.toY - r.y) < 0.05 and r.radius >= fall.toRadius then
				landing = true
			end
		end
		eq(landing, true, `ripples at {r.y} are where water lands`)
	end
end)

test("trees sway gently and butterflies stay over the park's beds", function()
	local s = Scenery.Sway
	eq(s.LEAN > 0 and s.LEAN <= 1.5, true, "a gentle lean")
	eq(s.MAX_TREES <= 30 and s.RANGE <= 120 and s.UPDATES <= 30, true, "only nearby trees")
	eq(s.BREEZE > 0 and s.BREEZE <= 8, true, "a light breeze")
	local b = Scenery.Butterflies
	local park = Ambience.PARK
	local count = 0
	for _, bed in b.beds do
		count += bed.count
		eq(
			math.abs(bed.x - park.x) < park.width / 2 and math.abs(bed.z - park.z) < park.depth / 2,
			true,
			"bed in park"
		)
	end
	eq(count >= 3 and count <= 12, true, "a few butterflies")
	eq(b.HEIGHT[1] < b.HEIGHT[2] and b.REST[1] < b.REST[2], true, "ranges")
end)

test("near-only effects (Star Laundry's steam) switch off at a distance", function()
	local n = Scenery.NearOnly
	eq(n.TAG, "NearOnlyEffect", "the tag the Westbridge builders put on the emitters")
	eq(n.SHOW_WITHIN >= 100 and n.SHOW_WITHIN <= 400, true, "seen from the nearby streets, culled beyond")
	eq(n.CHECK_EVERY > 0 and n.CHECK_EVERY <= 1, true, "checked often enough")
end)

test("districts 11.7: customers call from districts the player has reached; starters only at home", function()
	eq(Districts.HOME, "Maplewood", "the first district")
	eq(Districts.districtOf(nil), "Maplewood", "no district: Maplewood")
	eq(Districts.Maplewood.unlockLevel, 1, "Maplewood from the start")
	eq(select(1, Districts.calls(nil, 1)), true, "a Maplewood customer calls a new player")
	eq(select(2, Districts.calls(nil, 1)), true, "and may ring about a starter job")
	eq(select(1, Districts.calls("Nowhere", 50)), false, "an unknown district never calls")
	-- a made-up second district, added and taken away again
	Districts.TestTown = table.clone(Districts.Maplewood)
	Districts.TestTown.name, Districts.TestTown.unlockLevel = "TestTown", 11
	eq(select(1, Districts.calls("TestTown", 10)), false, "not before its level")
	local open, starter = Districts.calls("TestTown", 11)
	eq(open and not starter, true, "from its level, but no starter shortcut")
	Districts.TestTown = nil
	-- every customer today is in a known district
	for id, npc in NPCs do
		eq(Districts[Districts.districtOf(npc.district)] ~= nil, true, `{id}'s district`)
	end
	-- the call filter asks the districts first
	local cs = require("@lune/fs").readFile("src/server/Services/CallService.luau")
	eq(
		cs:find("Districts.calls(npc.district, level)", 1, true) ~= nil,
		true,
		"CallService filters by district"
	)
end)

test("districts D1: the phone's Maps order, each district's ground and its places", function()
	local orders, list = {}, {}
	for name, d in Districts do
		table.insert(list, d)
		if d.order then
			eq(orders[d.order], nil, `{name}'s Maps order is its own`)
			orders[d.order] = name
		end
		local a = d.area
		if a then
			eq(a.minX < a.maxX and a.minZ < a.maxZ, true, `{name}'s area is a rectangle`)
		end
		for i, p in d.places or {} do
			eq(#p.name > 0, true, `{name} place {i} has a name`)
			eq(#p.detail > 0 and #p.detail <= 48, true, `{name} place {i} has one short line`)
			eq(p.level == nil or p.level >= d.unlockLevel, true, `{name} place {i} not before its district`)
		end
	end
	-- no two districts' ground overlaps, so a player stands in one at most
	for i = 1, #list do
		for j = i + 1, #list do
			local a, b = list[i].area, list[j].area
			if a and b then
				local overlap = a.minX < b.maxX and b.minX < a.maxX and a.minZ < b.maxZ and b.minZ < a.maxZ
				eq(overlap, false, `{list[i].name} and {list[j].name} don't overlap`)
			end
		end
	end
	local m, w = Districts.Maplewood, Districts.Westbridge
	eq(m.order, 1, "Maplewood first in Maps")
	eq(#m.places, 5, "Maplewood's five places, as the phone has shown them since Milestone 8")
	eq(m.places[1].name, "Maplewood Apartments", "the player's home first")
	eq(w.order, 2, "Westbridge second")
	eq(w.area.maxZ, m.area.minZ, "the two meet at Maple Creek's south bank")
	eq(#w.places, 4, "Westbridge's four finished areas")
	-- Westbridge's customers call from Level 11, never about starter jobs
	eq(w.unlockLevel, 11, "Westbridge from Level 11")
	eq(select(1, Districts.calls("Westbridge", 10)), false, "not before Level 11")
	local open, starter = Districts.calls("Westbridge", 11)
	eq(open and not starter, true, "from Level 11, with no starter shortcut")
	-- nobody walks or drives in Westbridge yet: the services run Maplewood's entry by name
	eq(next(w.pedestrians), nil, "no walkers in Westbridge")
	eq(w.vehicles, 0, "no traffic in Westbridge")
	local fs = require("@lune/fs")
	for _, file in { "PedestrianService", "TrafficService" } do
		local src = fs.readFile(`src/server/Services/{file}.luau`)
		eq(src:find("= Districts.Maplewood", 1, true) ~= nil, true, `{file} runs Maplewood's entry only`)
	end
end)

test("Maplewood stays a quiet neighborhood, set by district", function()
	for name, d in Districts do
		eq(d.name, name, `{name} is named`)
		eq(d.vehicles >= 0 and d.pedestrianAway[1] <= d.pedestrianAway[2], true, `{name} settings`)
		eq(d.vehicleRespawn[1] <= d.vehicleRespawn[2], true, `{name} respawn range`)
		for role in d.pedestrians do
			eq(Pedestrians.MANNERS[role] ~= nil, true, `{name} {role}s are a known role`)
		end
	end
	local m = Districts.Maplewood
	eq(m.kind, "Residential", "Maplewood is residential")
	local people = 0
	for _, n in m.pedestrians do
		people += n
	end
	-- a quiet suburb: well under the first 11 people and 5 vehicles (and the 9 and 4 after)
	eq(people, 6, "6 people out walking")
	eq(m.vehicles, 3, "3 vehicles")
	-- much longer between arrivals than at first (6-20 s and 2-8 s)
	eq(m.pedestrianAway[1] >= 20 and m.pedestrianAway[2] >= 45, true, "people arrive now and then")
	eq(m.vehicleRespawn[1] >= 10 and m.vehicleRespawn[2] >= 30, true, "vehicles arrive now and then")
	-- the 17 named customers aren't part of these numbers: every one is still placed
	local customers = 0
	for _ in Residents.list do
		customers += 1
	end
	eq(customers, 17, "all 17 customers")
end)

test("customers keep moving a little while they wait out a job", function()
	local kinds = 0
	for kind, w in Residents.WAITING do
		kinds += 1
		eq(w.weight > 0, true, `{kind} happens`)
		eq(w.seconds[1] >= 2 and w.seconds[2] <= 12, true, `{kind} is a short moment, not a long freeze`)
		eq(Residents.list.Henderson.animations[w.pose] ~= nil, true, `{kind} uses an existing animation`)
	end
	eq(kinds, 5, "watch, look around, rest, step, move")
	eq(Residents.STEP[1] > 0 and Residents.STEP[2] <= 1.5, true, "small steps only")
	eq(Residents.WATCH_RANGE >= 30, true, "they watch a player working nearby")
	for id, def in Residents.list do
		for jobId, a in def.safe do
			eq(a.seconds[1] >= 60, true, `{id} waits as long as {jobId} takes`)
			local also = a.also
			if also then
				eq(def.nodes[also] ~= nil, true, `{id}'s other spot for {jobId} is a node`)
				eq(Routine.path(def.nodes, def.links, a.at, also) ~= nil, true, `{id} can walk between spots`)
			end
		end
	end
	-- homeowners: during lawn work, by the driveway corner and out on the driveway, never the lawn
	-- (each lot: the walk at lot x 22.5, the lawn x 2-46, the driveway x 48-62)
	for id, def in Residents.list do
		local mow = def.safe.LawnMowing
		if mow and mow.also then
			local lotX = def.nodes.Driveway[1] - (def.nodes.WalkMid[1] - 22.5)
			eq(lotX >= 48 and lotX <= 62, true, `{id}'s driveway spot is on the driveway`)
			eq(
				#(Routine.path(def.nodes, def.links, mow.at, mow.also) :: { string }),
				2,
				`{id} goes straight over`
			)
			eq(def.safe.LeafBlowing.also, mow.also, `{id} uses the same spots for leaf blowing`)
		end
	end
	eq(Residents.list.Alvarez.safe.LawnMowing.also, "Driveway", "Mr. Alvarez moves between two spots")
	-- no small steps where there's no room (behind a counter, on the apartment porch, by the curb)
	eq(Residents.list.Morgan.safe.default.roam, nil, "Mrs. Morgan stays put on the porch")
	eq(Residents.list.Davis.safe.default.roam, nil, "Mr. Davis keeps off the street")
	eq(Residents.OVERDUE > 0 and Residents.OVERDUE <= 10, true, "a lost plan is noticed")
end)

test("stuck people and vehicles recover out of sight", function()
	local s = Pedestrians.STUCK
	eq(s.TRIES >= 2 and s.WAIT[1] > 0 and s.WAIT[2] <= 10, true, "a few looks around first")
	eq(s.SEEN >= 60, true, "they only head off where nobody sees")
	eq(Pedestrians.OVERDUE > 0 and Pedestrians.OVERDUE <= 10, true, "a lost plan is noticed")
	eq(Traffic.STUCK_SECONDS >= 15, true, "waiting at a junction or crosswalk isn't stuck")
	eq(Traffic.STUCK_SEEN >= 60, true, "vehicles only leave where nobody sees")
	eq((Traffic :: any).STUCK_LIMIT, nil, "no vehicle is taken off in sight")
end)

-- Milestone 5.1: item catalog, purchases, choosing tools, inventory save -----------------------
local APPROVED_ITEMS = {
	{ "ProGardeningKit", "Pro Gardening Kit", 150, 2 },
	{ "WideDeckMower", "Wide-Deck Mower", 250, 3 },
	{ "CarDetailingKit", "Car Detailing Kit", 200, 3 },
	{ "MultiDogLeash", "Multi-Dog Leash", 250, 4 },
	{ "ProSqueegee", "Pro Squeegee", 250, 5 },
	{ "CruiserBicycle", "Cruiser Bicycle", 300, 5 },
	{ "ProLeafBlower", "Pro Leaf Blower", 350, 6 },
	{ "ProVacuum", "Pro Vacuum", 400, 7 },
	{ "ProPaintbrush", "Pro Paintbrush", 450, 8 },
	{ "ProPressureWasher", "Pro Pressure Washer", 600, 9 },
	-- (Julie 2026-12-22: "we should add the broom and picker to the to buy list")
	{ "ProPushBroom", "Pro Push Broom", 700, 11 },
	{ "ProLitterPicker", "Pro Litter Picker", 700, 11 },
	-- (Julie 2026-12-24: "approve level 11 commercial pressure washer for $1200")
	{ "CommercialPressureWasher", "Commercial Pressure Washer", 1200, 11 },
}
-- (2026-12-23) Level 11's broom and picker waited here for their held models and pictures; both on
-- sale since (Executive Development, on Julie's approval).
-- (2026-12-24) So is the Commercial Pressure Washer: Julie approved its picture. Level 13's two wait
-- now, on the Pro's look until they have their own.
local WAITING_FOR_ART: { [string]: boolean } = { CommercialWindowKit = true, CommercialCarWashKit = true }
-- (Julie 2026-12-24: "Yes, $800 each") Level 13's two tools, hidden until Julie has seen each one's
-- name, time saved and picture: the slot's Pro, the price, the level.
local HIDDEN_ITEMS = {
	CommercialWindowKit = { pro = "ProSqueegee", price = 800, level = 13 },
	CommercialCarWashKit = { pro = "CarDetailingKit", price = 800, level = 13 },
}

test("the approved catalog: names, prices and levels, $5,800 in all", function()
	local total, paid = 0, 0
	for _, row in APPROVED_ITEMS do
		local item = Items.get(row[1])
		assert(item, `missing {row[1]}`)
		eq(item.name, row[2], row[1])
		eq(item.price, row[3], `{row[1]} price`)
		eq(item.requires.level, row[4], `{row[1]} level`)
		eq(item.brand, if item.category == "Vehicle" then "Spoke & Pedal" else "Hartwell", `{row[1]} brand`)
		eq(item.tier, if row[1] == "CommercialPressureWasher" then 3 else 2, `{row[1]}'s tier`)
		total += item.price
	end
	eq(total, 5800, "catalog total")
	for _, item in Items.LIST do
		-- (furniture and clothing join the catalog in Milestone 7, tested with Lifestyle below)
		-- (and the bike's cargo accessories in Milestone 7A, tested below)
		local other = item.category == "Furniture"
			or item.category == "VehicleAccessory"
			or (item :: any).wear
		paid += if item.price > 0 and not other and not HIDDEN_ITEMS[item.id] then 1 else 0
	end
	eq(paid, #APPROVED_ITEMS, "no other tools or vehicles for sale")
end)

test("item ids are unique and every item has what the shop needs", function()
	local seen = {}
	for _, item in Items.LIST do
		assert(not seen[item.id], `duplicate {item.id}`)
		seen[item.id] = true
		eq(Items.get(item.id), item, item.id)
		assert(#item.name > 0 and #item.description > 0 and #item.benefits.summary > 0, item.id)
		assert(Items.PURCHASE_LABEL[item.category], `{item.id} category label`)
		assert(Items.tierOpen(item), `{item.id}: its tier is on sale, or it's sold by itself`)
		eq(item.soldAlone == true, item.id == "CommercialPressureWasher" or HIDDEN_ITEMS[item.id] ~= nil, `{item.id}: sold by itself`)
		assert(item.price >= 0 and item.price == math.floor(item.price), `{item.id} whole price`)
		for _, jobId in item.jobs do
			assert(Jobs[jobId], `{item.id}: unknown job {jobId}`)
		end
		if item.model then
			assert(item.slot ~= "", item.id)
		end
	end
	eq(Items.get("Nope"), nil, "unknown id")
	eq(Items.get(42), nil, "not a string")
	eq(Items.fullName(Items.get("ProGardeningKit") :: any), "Hartwell Pro Gardening Kit", "full name")
end)

test("Hartwell looks: each tool is shown and used in its own tier's look (Phase 5.4)", function()
	local fs = require("@lune/fs")
	local source = fs.readFile("src/shared/Config/Hartwell.luau")
	local looks: { [string]: { base: string, tier: number } } = {}
	local count = 0
	for name, base, tier in source:gmatch('\n\t(%w+) = {%s*base = "(%w+)",%s*tier = (%d)') do
		looks[name] = { base = base, tier = tonumber(tier) :: number }
		count += 1
	end
	eq(count, 34, "15 Standard looks, 17 Pro looks and the Commercial washer's two")
	local SUFFIX = { "Std", "Pro", "Com" }
	-- (2026-12-24) a tier's own machine: what the job sets out by its name, a mesh of its own
	local OWN = { WasherMachineCom = "WasherTrolley" }
	local props = fs.readFile("src/shared/Config/Props.luau")
	for name, look in looks do
		eq(look.base, OWN[name] or name:sub(1, -4), `{name}'s mesh`)
		eq(name:sub(-3), SUFFIX[look.tier], `{name} is named for its tier`)
		assert(props:find("\n\t" .. look.base .. " = ", 1, true), `{look.base} is in Config/Props`)
	end
	for _, item in Items.LIST do
		if WAITING_FOR_ART[item.id] then
			eq(item.available, false, `{item.id}: not on sale before its look is approved`)
		end
		for _, name in item.preview or { item.model } do
			local look = looks[name]
			if look then
				eq(look.tier, if WAITING_FOR_ART[item.id] then 2 else item.tier, `{item.id}: {name} is its own tier's look`)
			elseif item.category ~= "Vehicle" and item.category ~= "VehicleAccessory" then -- (a vehicle's picture is the vehicle itself)
				eq(item.tier, 1, `{item.id}: {name} (no Hartwell look) is only a Standard tool`)
			end
		end
		if item.tier >= 2 and item.category == "Equipment" and item.slot ~= "Leash" then
			eq(looks[item.model or ""] ~= nil, true, `{item.id} has a Pro look`)
		end
	end
	-- Every Pro tool is physically different: built bigger (a stretch) or with add-ons. (The
	-- pressure washer's machine, left beside the job, is the same size; its gun is longer.)
	for name, look in looks do
		if look.tier >= 2 and name ~= "WasherMachinePro" and not OWN[name] then
			local from = source:find("\n\t" .. name .. " = {", 1, true) :: number
			local entry = source:sub(from, source:find("}", from + #name + 6, true) :: number)
			local stretched = entry:find("stretch = V", 1, true) ~= nil
			local addons = source:find("\n\t" .. name .. " = {\n\t\t{", 1, true) ~= nil
			eq(stretched or addons, true, `{name} looks different from the Standard tool`)
		end
	end
end)

test("the bicycle is on sale with the Garage (Milestone 6.3)", function()
	local bike = Items.get("CruiserBicycle") :: any
	eq(bike.category, "Vehicle", "category")
	eq(bike.available, true, "for sale")
	eq(bike.availableNote, nil, "no 'coming' note")
	eq(bike.brand, "Spoke & Pedal", "sold by Spoke & Pedal")
	eq(Items.fullName(bike), "Spoke & Pedal Cruiser Bicycle", "the Bank's name for it")
	eq(Items.PURCHASE_LABEL[bike.category], "Vehicle Purchase", "the Bank's label")
	eq(bike.benefits.travelSpeed, 26, "speed")
	for _, item in Items.LIST do
		eq(
			item.available,
			(item :: any).grant == nil and not WAITING_FOR_ART[item.id],
			`{item.id} on sale (a given piece never is)`
		)
	end
end)

test("five Hartwell tiers, Standard and Professional active, gold only for Elite", function()
	eq(#Items.TIERS, 5, "tiers")
	local names = { "Standard", "Professional", "Commercial", "Industrial", "Elite" }
	for i, tier in Items.TIERS do
		eq(tier.id, i, "id")
		eq(tier.name, names[i], "name")
		eq(tier.active, i <= 2, `{tier.name} active`)
		local s = tier.colors.secondary
		assert(s[1] <= 30 and s[2] <= 30 and s[3] <= 30, `{tier.name} pairs with black`)
	end
	local gold = Items.TIERS[5].colors.primary
	eq(Items.TIERS[5].metallic, true, "Elite is metallic")
	for i = 1, 4 do
		local c = Items.TIERS[i].colors.primary
		local isGold = c[1] > 180 and c[2] > 140 and c[3] < 100 and math.abs(c[1] - gold[1]) < 40
		assert(not isGold, `{Items.TIERS[i].name} must not be gold`)
		assert(not Items.TIERS[i].metallic, `{Items.TIERS[i].name} isn't metallic`)
	end
end)

test("every job but the deliveries has a free Standard tool", function()
	for jobId in Jobs do
		local slots = Items.forJob(jobId)
		local any = false
		for slot, list in slots do
			any = true
			eq(list[1].price, 0, `{jobId} {slot}: Standard first and free`)
			eq(list[1].tier, 1, `{jobId} {slot}: tier`)
		end
		if Jobs[jobId].steps[1].route == "Delivery" then
			eq(any, false, "no tools for deliveries")
		elseif Jobs[jobId].steps[1].tool == "Hands" or Jobs[jobId].steps[1].stops then
			-- (Level 12) event serving: the trays carried, then the plates by hand
			eq(any, false, `{jobId}: carried by hand (Level 11 event setup)`) -- no tool to buy
		else
			assert(any, `{jobId} has a Standard tool`)
		end
	end
	eq(Items.standardFor("Transport"), nil, "no standard vehicle: you walk")
end)

test("each item's job values name real steps and beat the standard ones", function()
	for _, item in Items.LIST do
		local steps = item.benefits.steps
		if steps then
			for kind, tune in steps do
				local found = false
				for _, jobId in item.jobs do
					for _, step in Jobs[jobId].steps do
						if step.kind == kind then
							found = true
							local better = false
							for field, value in tune do
								local base = (step :: any)[field]
								assert(base, `{item.id} {kind}.{field}: the step has no {field}`)
								assert(value >= base, `{item.id} {jobId} {kind}.{field} {value} < {base}`)
								better = better or value > base
							end
							assert(better, `{item.id} {jobId} {kind}: no improvement`)
						end
					end
				end
				assert(found, `{item.id}: no step of kind {kind} in its jobs`)
			end
		end
	end
end)

test("the multi-dog leash speeds are the approved ones, and the dogs keep up", function()
	local leash = Items.get("MultiDogLeash") :: any
	local speeds = leash.benefits.walkSpeedByDogs
	eq(#speeds, 4, "1 to 4 dogs")
	eq(speeds[1], 9, "1 dog")
	eq(speeds[2], 9, "2 dogs")
	eq(speeds[3], 9.5, "3 dogs")
	eq(speeds[4], 10, "4 dogs")
	eq(leash.benefits.sniffScale, 0.5, "half the sniffs")
	local slowest = math.huge
	for _, nature in DogWalks.NATURES do
		slowest = math.min(slowest, nature.pace)
	end
	for _, speed in speeds do
		assert(speed > DogWalks.WALK_SPEED, "faster than the standard leash")
		assert(1.6 * speed * slowest > speed, "the slowest dog can catch up")
	end
end)

test("a first purchase takes about 3 early jobs, and the shop opens in time", function()
	local cheapest = math.huge
	local earliest = math.huge
	for _, item in Items.LIST do
		if item.price > 0 and item.available then
			cheapest = math.min(cheapest, item.price)
			earliest = math.min(earliest, item.requires.level or 1)
		end
	end
	local earlyPay = Jobs.Gardening.pay * 1.1
	assert(cheapest <= 3 * earlyPay, `cheapest {cheapest} vs 3 jobs {3 * earlyPay}`)
	assert((Apps.get("Shopping") :: any).unlockLevel <= earliest, "Shopping open by the first item's level")
end)

test("phone apps unlock at the approved levels", function()
	local want = {
		Shopping = 1, -- (P12.2, approved 2026-12-18) with Phone Studio in it from the start
		Inventory = 2,
		Home = 2,
		Community = 3,
		Messages = 5,
		Garage = 5,
		Skills = 10,
		Wallpapers = 2, -- (Julie, 2026-12-21) in Shopping's Phone Studio
	}
	for id, lv in want do
		local app = Apps.get(id)
		assert(app, `missing app {id}`)
		eq(app.unlockLevel, lv, id)
	end
	eq(#Apps.LIST, 11, "11 on the home screen (Home joined in Milestone 7.2; Wallpapers left on 2026-12-21)")
end)

test("wallpapers: no app of their own, in Shopping › Phone Studio from Level 2", function()
	-- Julie, 2026-12-21: "start wallpaper at level 2 so we can get rid of the app and move it all
	-- over to shopping". The id stays (saves, unlock records, links); it is only off the home screen.
	local w = Apps.get("Wallpapers") :: any
	eq(w ~= nil, true, "the id is still found")
	eq(w.host, "Shopping", "it lives in Shopping")
	eq(w.unlockLevel, 2, "from Level 2, though Shopping opens at Level 1 (P12.2)")
	for _, app in Apps.LIST do
		eq(app.id ~= "Wallpapers", true, "not on the home screen")
		eq(app.host, nil, `{app.id}: a home-screen app has no host`)
	end
	for _, app in Apps.HOSTED do
		eq(Apps.get(app.host) ~= nil and Apps.get(app.host).host == nil, true, `{app.id}: its host is an app`)
	end
	-- the level-up card announces the home screen's apps only: no "new app" for the wallpapers
	for _, e in Unlocks.build({ apps = Apps.LIST }) do
		eq(e.key ~= "App:Wallpapers", true, "no Wallpapers app on the card")
	end
end)

test("requirements: level now, skill, certification and business later", function()
	local item = table.clone(Items.get("ProSqueegee") :: any)
	eq((Items.requirementsMet(item, { level = 4 })), false, "level 4")
	local _, text = Items.requirementsMet(item, { level = 4 })
	eq(text, "Reach level 5", "text")
	eq((Items.requirementsMet(item, { level = 5 })), true, "level 5")
	item.requires = { level = 1, certification = "WindowPro" }
	eq((Items.requirementsMet(item, { level = 10 })), false, "no certification")
	eq(
		(Items.requirementsMet(item, { level = 10, certifications = { WindowPro = true } })),
		true,
		"certified"
	)
	item.requires = { skill = { id = "Cleaning", xp = 500 }, businessLevel = 2 }
	eq(
		(Items.requirementsMet(item, { level = 10, skillXP = { Cleaning = 499 }, businessLevel = 2 })),
		false,
		"skill"
	)
	eq(
		(Items.requirementsMet(item, { level = 10, skillXP = { Cleaning = 500 }, businessLevel = 1 })),
		false,
		"business"
	)
	eq(
		(Items.requirementsMet(item, { level = 10, skillXP = { Cleaning = 500 }, businessLevel = 2 })),
		true,
		"all met"
	)
end)

local function newSave(cash: number): any
	return {
		Cash = cash,
		TotalXP = 0,
		Inventory = { Items = {}, Equipped = {}, JobEquipped = {} },
	}
end

local function lookupItem(id: string): any
	return Items.get(id)
end

test("buying with enough cash: paid once, owned and used straight away", function()
	local data = newSave(200)
	local gloves = Items.get("ProGardeningKit") :: any
	local ok, reason = Inventory.buy(data, gloves, true, 1000)
	eq(ok, true, reason)
	eq(data.Cash, 50, "paid 150")
	eq(data.Inventory.Items.ProGardeningKit.price, 150, "price kept")
	eq(data.Inventory.Items.ProGardeningKit.boughtAt, 1000, "time kept")
	eq(Inventory.owns(data, gloves), true, "owned")
	eq(
		Inventory.equipped(data, "GardenHands", lookupItem, "StandardGardenHands"),
		"ProGardeningKit",
		"in use"
	)
end)

test("refused purchases change nothing", function()
	local gloves = Items.get("ProGardeningKit") :: any
	local poor = newSave(149)
	local ok, reason = Inventory.buy(poor, gloves, true, 1)
	eq(ok, false)
	eq(reason, "Funds")
	eq(poor.Cash, 149, "cash kept")
	eq(next(poor.Inventory.Items), nil, "nothing owned")
	eq(next(poor.Inventory.Equipped), nil, "nothing chosen")

	local young = newSave(1000)
	ok, reason = Inventory.buy(young, gloves, false, 1)
	eq(reason, "Requirements")
	eq(young.Cash, 1000, "level: cash kept")
	eq(next(young.Inventory.Items), nil, "level: nothing owned")

	-- The bicycle: refused below level 5, then bought once only (Milestone 6.3).
	local cyclist = newSave(1000)
	local bike = Items.get("CruiserBicycle")
	ok, reason = Inventory.buy(cyclist, bike, false, 1)
	eq(reason, "Requirements")
	eq(cyclist.Cash, 1000, "bike, level: cash kept")
	eq(cyclist.Inventory.Items.CruiserBicycle, nil, "bike, level: not owned")
	ok, reason = Inventory.buy(cyclist, bike, true, 1)
	eq(ok, true, "bike bought")
	eq(cyclist.Cash, 700, "bike: $300 taken")
	eq(cyclist.Inventory.Items.CruiserBicycle.price, 300, "bike: price recorded")
	ok, reason = Inventory.buy(cyclist, bike, true, 2)
	eq(reason, "Owned")
	eq(cyclist.Cash, 700, "bike twice: nothing more taken")
	eq(cyclist.Inventory.Items.CruiserBicycle.boughtAt, 1, "bike twice: the first purchase stands")
	local rider = newSave(1000)

	ok, reason = Inventory.buy(rider, nil, true, 1)
	eq(reason, "Unknown")
	ok, reason = Inventory.buy(rider, Items.get("StandardMower"), true, 1)
	eq(ok, false, "standard tools aren't sold")
	eq(rider.Cash, 1000, "standard: cash kept")
end)

test("buying twice (a double tap) charges once", function()
	local data = newSave(1000)
	local mower = Items.get("WideDeckMower") :: any
	eq((Inventory.buy(data, mower, true, 1)), true, "first")
	local ok, reason = Inventory.buy(data, mower, true, 2)
	eq(ok, false, "second")
	eq(reason, "Owned")
	eq(data.Cash, 750, "charged once")
	eq(data.Inventory.Items.WideDeckMower.boughtAt, 1, "first purchase kept")
end)

test("cash never goes below zero", function()
	local data = newSave(600)
	eq((Inventory.buy(data, Items.get("ProPressureWasher"), true, 1)), true, "exact cash")
	eq(data.Cash, 0, "to zero")
	eq((Inventory.buy(data, Items.get("ProGardeningKit"), true, 1)), false, "then nothing")
	eq(data.Cash, 0, "still zero")
	local odd = newSave(0 / 0) -- NaN cash is refused, never spent
	eq((Inventory.buy(odd, Items.get("ProGardeningKit"), true, 1)), false, "bad cash")
end)

test("switching between pro and standard tools", function()
	local data = newSave(1000)
	local gloves = Items.get("ProGardeningKit") :: any
	local std = Items.get("StandardGardenHands") :: any
	local function using()
		return Inventory.equipped(data, "GardenHands", lookupItem, "StandardGardenHands")
	end
	eq(using(), "StandardGardenHands", "standard before buying")
	eq((Inventory.select(data, gloves)), false, "can't use what you don't own")
	local _, reason = Inventory.select(data, gloves)
	eq(reason, "NotOwned")
	Inventory.buy(data, gloves, true, 1)
	eq(using(), "ProGardeningKit", "in use once bought")
	eq((Inventory.select(data, std)), true, "back to standard")
	eq(using(), "StandardGardenHands", "standard everywhere")
	eq((Inventory.select(data, gloves)), true, "on again")
	eq(using(), "ProGardeningKit", "everywhere")
	eq((Inventory.select(data, nil)), false, "unknown item")
	-- A choice pointing at something not owned (or unknown) falls back to Standard.
	data.Inventory.Equipped.Mower = "WideDeckMower"
	eq(Inventory.equipped(data, "Mower", lookupItem, "StandardMower"), "StandardMower", "not owned")
	data.Inventory.Equipped.Mower = "Nope"
	eq(Inventory.equipped(data, "Mower", lookupItem, "StandardMower"), "StandardMower", "unknown")
	data.Inventory.Equipped.Mower = "ProGardeningKit"
	eq(Inventory.equipped(data, "Mower", lookupItem, "StandardMower"), "StandardMower", "wrong slot")
end)

-- (Julie, 2026-12-24: "could we get rid of this and just on / off for all jobs")
test("one on/off a tool, for every job; an old save's by-job choices become the best tool in use", function()
	local data = newSave(3000)
	-- as a save from before: the leash bought, then Standard on one job; a mower on one job only
	Inventory.buy(data, Items.get("MultiDogLeash"), true, 1)
	Inventory.buy(data, Items.get("WideDeckMower"), true, 1)
	Inventory.select(data, Items.get("StandardMower"))
	data.Inventory.JobEquipped = {
		GroupDogWalk = { Leash = "StandardLeash" },
		GroundsMowing = { Mower = "WideDeckMower" },
	}
	Inventory.buy(data, Items.get("CarDetailingKit"), true, 1)
	Inventory.select(data, Items.get("StandardCarCare"))
	-- a tool never bought, one that no longer exists and one in the wrong place count for nothing
	data.Inventory.JobEquipped.CenterGardening = { GardenHands = "ProGardeningKit" }
	data.Inventory.JobEquipped.WindowCleaning = { WindowTools = "Nope", Blower = "WideDeckMower" }
	data.Inventory.JobEquipped.LawnMowing = "damaged"
	local before = {}
	for id in data.Inventory.Items do
		before[id] = true
	end
	eq(Inventory.settle(data, lookupItem), true, "settled once, when the save loads")
	for id in before do
		eq(data.Inventory.Items[id] ~= nil, true, `{id}: still owned`)
	end
	local function using(slot: string): string?
		return Inventory.equipped(data, slot, lookupItem, `Standard{slot}`)
	end
	eq(using("Leash"), "MultiDogLeash", "a bought tool isn't off because of an old choice")
	eq(using("Mower"), "WideDeckMower", "the best tool it was using, on any job")
	eq(using("CarCare"), "StandardCarCare", "no choice by job: as the player left it")
	eq(using("GardenHands"), "StandardGardenHands", "not owned")
	eq(using("WindowTools"), "StandardWindowTools", "unknown")
	eq(using("Blower"), "StandardBlower", "the wrong place")
	eq(type(data.Inventory.JobEquipped), "table", "the save keeps its shape")
	eq(next(data.Inventory.JobEquipped), nil, "nothing left to settle")
	-- so the player's own choice after that stays, however often the save loads
	Inventory.select(data, Items.get("StandardMower"))
	eq(Inventory.settle(data, lookupItem), false, "the next load changes nothing")
	eq(using("Mower"), "StandardMower", "off, as chosen")
	-- three washers in one place: Standard, Pro, Commercial
	local pro, com = Items.get("ProPressureWasher") :: any, table.clone(Items.get("CommercialPressureWasher") :: any)
	com.available = true
	local function washer()
		return Inventory.equipped(data, "PressureWasher", lookupItem, "StandardPressureWasher")
	end
	eq(washer(), "StandardPressureWasher", "none bought")
	data.Cash = 5000
	eq((Inventory.buy(data, pro, true, 1, lookupItem)), true, "the Pro")
	eq(washer(), "ProPressureWasher", "in use")
	eq((Inventory.buy(data, com, true, 1, lookupItem)), true, "the Commercial")
	eq(washer(), "CommercialPressureWasher", "in use")
	-- (Executive Development) the other way round: the better one stays in use
	data.Inventory.Items.ProPressureWasher = nil
	eq((Inventory.buy(data, pro, true, 1, lookupItem)), true, "the Pro after the Commercial")
	eq(Inventory.owns(data, pro), true, "owned")
	eq(washer(), "CommercialPressureWasher", "the better washer stays in use")
	data.Inventory.Items.ProPressureWasher = nil
	Inventory.select(data, Items.get("StandardPressureWasher"))
	eq((Inventory.buy(data, pro, true, 1, lookupItem)), true, "with the Commercial switched off")
	eq(washer(), "ProPressureWasher", "the new one is used: only a better tool in use stays")
	-- an old save that used all three, each on its own jobs
	for _, order in { { "ProPressureWasher", "CommercialPressureWasher", "StandardPressureWasher" }, { "CommercialPressureWasher", "StandardPressureWasher", "ProPressureWasher" } } do
		data.Inventory.Equipped.PressureWasher = order[1]
		data.Inventory.JobEquipped = {
			PressureWashing = { PressureWasher = order[2] },
			ProduceApronWashNorth = { PressureWasher = order[3] },
		}
		for _ = 1, 2 do -- and safe to run twice
			Inventory.settle(data, lookupItem)
			eq(washer(), "CommercialPressureWasher", `mixed choices, {order[1]} on every job: the best of them`)
			eq(next(data.Inventory.JobEquipped), nil, "cleared")
		end
	end
	-- and one whose best washer is owned but used nowhere: the best it uses, not the best it owns
	data.Inventory.Equipped.PressureWasher = "StandardPressureWasher"
	data.Inventory.JobEquipped = { PressureWashing = { PressureWasher = "ProPressureWasher" } }
	Inventory.settle(data, lookupItem)
	eq(washer(), "ProPressureWasher", "the Commercial was off everywhere, so it stays off")
	-- never two tools of one kind and one tier, so "better" always has an answer
	local tiers = {}
	for _, item in Items.LIST do
		if item.category == "Equipment" then
			local key = `{item.slot} {item.tier}`
			eq(tiers[key], nil, `{item.id}: another {key}`)
			tiers[key] = item.id
		end
	end
	for _, id in { "ProPressureWasher", "StandardPressureWasher", "CommercialPressureWasher" } do
		eq((Inventory.select(data, Items.get(id))), true, id)
		eq(washer(), id, "one at a time, on every job")
	end
	-- the server takes no job with the choice
	local service = require("@lune/fs").readFile("src/server/Services/InventoryService.luau")
	eq(service:find('Net.func("SelectItem").OnServerInvoke = function(player: Player, itemId: unknown)', 1, true) ~= nil, true, "SelectItem")
	eq(service:find("jobEquipped = data.Inventory.JobEquipped,", 1, true) ~= nil, true, "the phone sees whether anything is left to settle")
	eq(service:find("Inventory.settle(data, lookup)", 1, true) ~= nil, true, "settled when the save loads")
	eq(service:find("Inventory.buy(data, item, met, os.time(), lookup)", 1, true) ~= nil, true, "a purchase knows what's in use")
end)

test("the Shopping app's tabs and lists", function()
	local ids = {}
	for _, c in Items.SHOP_CATEGORIES do
		table.insert(ids, c.id)
	end
	eq(table.concat(ids, ","), "Equipment,Vehicle,Clothing,Accessory,Furniture", "tabs")
	local equipment = Items.shopList("Equipment")
	eq(#equipment, 12, "11 pro tools and the Commercial washer")
	eq(equipment[1].id, "ProGardeningKit", "cheapest first")
	eq(equipment[#equipment - 3].id, "ProPressureWasher", "then level 9")
	eq(equipment[#equipment - 1].id, "ProPushBroom", "Level 11's two")
	eq(equipment[#equipment].id, "CommercialPressureWasher", "and the dearest last")
	eq(equipment[#equipment].available and equipment[#equipment].availableNote == nil, true, "on sale")
	-- (2026-12-24) the Commercial washer's picture is approved: it's shown and on sale (hidden, it would
	-- be both unlisted and off sale); and nothing on sale is ever left out
	local washer = Items.get("CommercialPressureWasher") :: any
	eq(washer.available == true and washer.unlisted == nil, true, "in Shopping, on sale")
	for _, item in Items.LIST do
		eq(item.unlisted == true and item.available, false, `{item.id}: on sale, so shown`)
	end
	for i = 2, #equipment do
		assert((equipment[i - 1].requires.level or 0) <= (equipment[i].requires.level or 0), "by level")
	end
	for _, item in equipment do
		assert(not Items.isStandard(item), `{item.id} is free`)
	end
	local vehicles = Items.shopList("Vehicle")
	eq(#vehicles, 3, "the bicycle and its two cargo accessories (Milestone 7A)")
	eq(vehicles[1].id, "CruiserBicycle", "the bicycle first")
	eq(vehicles[1].available, true, "on sale (Milestone 6.3)")
	-- clothing: the Threads pieces whose models or art are made (Milestone 7.3)
	for _, tab in { "Clothing", "Accessory" } do
		local made = 0
		for id in Lifestyle.MADE_CLOTHING do
			local piece = Lifestyle.get(id) :: any
			if piece.category == tab and not piece.grant then -- (the level 10 cap is given, not sold)
				made += 1
			end
		end
		eq(#Items.shopList(tab :: any), made, `{tab}: the pieces made so far`)
	end
	-- furniture: the pieces whose models are made (Milestone 7.2)
	local made = 0
	for _ in Lifestyle.MADE do
		made += 1
	end
	eq(#Items.shopList("Furniture"), made, "Furniture lists the made pieces")
	eq(Items.priceText(Items.get("ProPressureWasher") :: any), "$600", "price")
	eq(Items.priceText(Items.get("StandardMower") :: any), "Free", "free")
end)

test("a Robux item can't be bought with cash", function()
	-- None are listed yet; the user plans some (2026-12-11).
	local robux = table.clone(Items.get("ProGardeningKit") :: any)
	robux.currency = "Robux"
	eq(Items.priceText(robux), `{utf8.char(0xE002)} 150`, "shown in Robux, with the Robux icon")
	local data = newSave(1000)
	local ok, reason = Inventory.buy(data, robux, true, 1)
	eq(ok, false, "refused")
	eq(reason, "NotForSale", "reason")
	eq(data.Cash, 1000, "cash kept")
	for _, item in Items.LIST do
		eq(Items.isRobux(item), false, `{item.id} is a cash item`)
	end
end)

test("two players' inventories never mix", function()
	local a, b = newSave(500), newSave(500)
	Inventory.buy(a, Items.get("ProGardeningKit"), true, 1)
	eq(b.Cash, 500, "b's cash")
	eq(next(b.Inventory.Items), nil, "b owns nothing")
	eq(Inventory.owns(b, Items.get("ProGardeningKit") :: any), false, "b doesn't own a's gloves")
end)

test("saves upgrade to the inventory format safely (version 3 -> 4 -> 5)", function()
	eq(Migrations.CURRENT_VERSION, 6, "version (6 since Level 11's banked XP)")
	local data = {
		DataVersion = 3,
		Cash = 1234,
		TotalXP = 2500,
		Stars = 7,
		SkillXP = { Landscaping = 300 },
		SkillStats = { Landscaping = { jobs = 4 } },
		Contacts = { Henderson = { unlocked = true, jobsDone = 3 } },
		Bank = { Transactions = { { amount = 50, reason = "Job: Lawn Mowing", time = 1 } } },
		Inventory = { Items = { GardenGloves = true, ProVacuum = true, Broken = false, [5] = true } },
	}
	local ok, msg = Migrations.run(data)
	eq(ok, true, msg)
	eq(data.DataVersion, Migrations.CURRENT_VERSION, "version")
	eq(data.Cash, 1234, "cash")
	eq(data.TotalXP, 2500, "xp")
	eq(data.UnleveledXP, 0, "under Level 11's start: nothing set aside")
	eq(data.Stars, 7, "stars")
	eq(data.SkillXP.Landscaping, 300, "skill xp")
	eq(data.SkillStats.Landscaping.jobs, 4, "skill record")
	eq(data.Contacts.Henderson.jobsDone, 3, "contacts")
	eq(#data.Bank.Transactions, 1, "bank")
	eq(data.Inventory.Items.GardenGloves, nil, "old id gone")
	eq(data.Inventory.Items.ProGardeningKit.migrated, true, "renamed and kept")
	eq(data.Inventory.Items.ProVacuum.price, 0, "kept")
	eq(data.Inventory.Items.Broken, nil, "false isn't owned")
	eq(data.Inventory.Items[5], nil, "bad keys dropped")
	eq(type(data.Inventory.Equipped), "table", "Equipped")
	eq(type(data.Inventory.JobEquipped), "table", "JobEquipped")

	local bare = { DataVersion = 3, Cash = 5 }
	eq((Migrations.run(bare)), true, "no inventory at all")
	eq(type(bare.Inventory.Items), "table", "made")
	eq(bare.Cash, 5, "cash")

	local oldest = { Cash = 10, Stats = { ByJob = { Gardening = 2 } }, Inventory = { Items = {} } }
	eq((Migrations.run(oldest)), true, "version 1 runs every step")
	eq(oldest.DataVersion, Migrations.CURRENT_VERSION, "to the current version")
	eq(oldest.UnleveledXP, 0, "no TotalXP at all: nothing set aside")
	eq(oldest.SkillXP.Landscaping, 50, "earlier steps still run")
end)

test("the Pro Garden Gloves become the Pro Gardening Kit, keeping purchases and choices (4 -> 5)", function()
	local data = {
		DataVersion = 4,
		Cash = 900,
		Inventory = {
			Items = {
				ProGardenGloves = { boughtAt = 1000, price = 150 },
				WideDeckMower = { boughtAt = 5, price = 250 },
			},
			Equipped = { GardenHands = "ProGardenGloves", Mower = "WideDeckMower" },
			JobEquipped = {
				CenterGardening = { GardenHands = "ProGardenGloves" },
				GroundsGardening = { GardenHands = "StandardGardenHands" },
			},
		},
	}
	local ok, msg = Migrations.run(data)
	eq(ok, true, msg)
	eq(data.DataVersion, Migrations.CURRENT_VERSION, "version")
	local inv = data.Inventory
	eq(inv.Items.ProGardenGloves, nil, "old id gone")
	eq(inv.Items.ProGardeningKit.boughtAt, 1000, "purchase time kept")
	eq(inv.Items.ProGardeningKit.price, 150, "price kept")
	eq(inv.Items.WideDeckMower.price, 250, "other items kept")
	eq(inv.Equipped.GardenHands, "ProGardeningKit", "in use on every job")
	eq(inv.Equipped.Mower, "WideDeckMower", "other choices kept")
	eq(inv.JobEquipped.CenterGardening.GardenHands, "ProGardeningKit", "one job")
	eq(inv.JobEquipped.GroundsGardening.GardenHands, "StandardGardenHands", "a Standard choice stays")
	eq(data.Cash, 900, "cash")
	-- The kit is a real item, and the gloves are no longer one.
	local kit = Items.get("ProGardeningKit") :: any
	eq(kit.price, 150, "same price")
	eq(kit.requires.level, 2, "same level")
	eq(kit.slot, "GardenHands", "same slot")
	eq(Items.get("ProGardenGloves"), nil, "gloves gone from the catalog")
	eq(
		Inventory.equipped(data, "GardenHands", lookupItem, nil),
		"ProGardeningKit",
		"the kit is used"
	)
	-- A save with no inventory, or never owned the gloves, is fine.
	local bare = { DataVersion = 4, Cash = 3 }
	eq((Migrations.run(bare)), true, "no inventory")
	eq(bare.Cash, 3, "cash")
end)

-- Equipment benefits (Milestone 5.3, Util/Gear) -----------------------------------------------
local function unlockEntriesFor(items: { any }): { any }
	return Unlocks.build({ items = items, isItemTierActive = Items.tierOpen })
end
-- The items a player uses on a job: their choice by slot, else the free Standard one.
local function gearFor(jobId: string, chosen: { [string]: string }?): { [string]: any }
	local items = {}
	for slot in Items.forJob(jobId) do
		local id = chosen and chosen[slot] or `Standard{slot}`
		items[slot] = Items.get(id)
	end
	return items
end

test("Level 13's window kit and car wash kit: $800 each, nowhere to be seen or bought yet", function()
	for id, want in HIDDEN_ITEMS do
		local item, pro = Items.get(id) :: any, Items.get(want.pro) :: any
		eq(item.price == want.price and item.requires.level == want.level, true, `{id}: $800 from Level 13`)
		eq(item.tier == 3 and item.soldAlone == true, true, `{id}: Commercial, sold by itself`)
		eq(item.unlisted == true and item.available == false, true, `{id}: hidden and off sale`)
		eq(item.slot == pro.slot and item.jobs == pro.jobs, true, `{id}: the Pro's place and its jobs`)
		for _, shown in Items.shopList("Equipment") do
			eq(shown.id == id, false, `{id}: not in Shopping`)
		end
		for _, e in unlockEntriesFor({ item }) do
			eq(e.available, false, `{id}: no news of it`)
		end
		-- every job it helps: faster than the Pro in each of its steps, and never refused or held back
		for _, jobId in item.jobs do
			local def = Jobs[jobId]
			local mine = Gear.tune(def, gearFor(jobId, { [item.slot] = id }))
			local pros = Gear.tune(def, gearFor(jobId, { [item.slot] = want.pro }))
			for s, step in def.steps do
				local t, p = mine.steps[s], pros.steps[s]
				if not item.benefits.steps[step.kind] then
					eq(t.maxPerSecond, step.maxPerSecond, `{jobId} step {s}: unchanged`)
					continue
				end
				eq(t.reach > p.reach, true, `{jobId} step {s}: wider than the Pro`)
				if step.pace then
					eq((t.pace :: number) > (p.pace :: number), true, `{jobId} step {s}: and faster`)
					eq(math.abs(t.maxPerSecond / (t.pace :: number) - step.maxPerSecond / step.pace) < 1e-9, true, `{jobId} step {s}: the same margin`)
				end
			end
		end
	end
end)

local PRO_TOOLS = {
	"ProGardeningKit",
	"WideDeckMower",
	"CarDetailingKit",
	"MultiDogLeash",
	"ProSqueegee",
	"ProLeafBlower",
	"ProVacuum",
	"ProPaintbrush",
	"ProPressureWasher",
	"ProPushBroom",
	"ProLitterPicker",
}

test("Standard tools leave every job exactly as it was", function()
	for jobId, def in Jobs do
		local tuned = Gear.tune(def, gearFor(jobId))
		eq(tuned.minScale, 1, `{jobId} minimum`)
		eq(#tuned.items, 0, `{jobId} pro items`)
		eq(tuned.walkSpeeds, nil, `{jobId} walk speeds`)
		for s, step in def.steps do
			local t = tuned.steps[s]
			eq(t.reach, step.reach, `{jobId} step {s} reach`)
			eq(t.ahead, step.ahead, `{jobId} step {s} ahead`)
			eq(t.pace, step.pace, `{jobId} step {s} pace`)
			eq(t.maxPerSecond, step.maxPerSecond, `{jobId} step {s} limit`)
			eq(t.burstScale, 1, `{jobId} step {s} burst`)
		end
		eq(Gear.walkSpeed(tuned, 4), DogWalks.WALK_SPEED, `{jobId} walks at the usual speed`)
	end
	eq(Gear.BASE_WALK_SPEED, DogWalks.WALK_SPEED, "Gear's walk speed is the dog walks' one")
end)

test("the 11 pro tools each improve every job they're sold for", function()
	eq(#PRO_TOOLS, 11, "11 tools")
	for _, id in PRO_TOOLS do
		local item = Items.get(id) :: any
		assert(
			item and item.tier == 2 and (item.available or WAITING_FOR_ART[id]),
			`{id} is a pro tool on sale`
		)
		for _, jobId in item.jobs do
			local def = Jobs[jobId]
			local tuned = Gear.tune(def, gearFor(jobId, { [item.slot] = id }))
			eq(tuned.items[1], id, `{id} named in use on {jobId}`)
			local better = tuned.walkSpeeds ~= nil
			for s, step in def.steps do
				local t, change = tuned.steps[s], item.benefits.steps and item.benefits.steps[step.kind]
				assert(t.reach >= step.reach, `{id} never shortens {jobId} step {s}'s reach`)
				assert((t.pace or 0) >= (step.pace or 0), `{id} never slows {jobId} step {s}`)
				if change then
					better = true
					eq(t.itemId, id, `{jobId} step {s} uses {id}`)
					eq(t.reach, change.reach or step.reach, `{jobId} step {s} reach`)
					eq(t.ahead, change.ahead or step.ahead, `{jobId} step {s} ahead`)
					if step.pace then
						eq(t.pace, change.pace or step.pace, `{jobId} step {s} pace`)
					end
				else
					eq(t.reach, step.reach, `{jobId} step {s} untouched`)
					eq(t.maxPerSecond, step.maxPerSecond, `{jobId} step {s} limit untouched`)
				end
			end
			assert(better, `{id} does something on {jobId}`)
		end
	end
end)

test("Level 11's pro broom and litter picker: every sweep, every litter job", function()
	local broom, picker = Items.get("ProPushBroom") :: any, Items.get("ProLitterPicker") :: any
	for _, item in { broom, picker } do
		eq(item.requires.level, 11, `{item.id}: Level 11`)
		eq(item.price, 700, `{item.id}: $700`)
		eq(item.available == true and item.availableNote == nil, true, `{item.id}: on sale (2026-12-23)`)
	end
	eq(broom.slot, "Broom", "the broom takes the standard broom's place")
	eq(picker.slot, "TrashBag", "the picker takes the standard bags' place")
	for jobId, job in Jobs do
		for _, step in job.steps do
			if step.tool == "Broom" then
				eq(table.find(broom.jobs, jobId) ~= nil, true, `the Pro Push Broom sweeps {jobId}`)
			elseif step.tool == "TrashBag" then
				eq(table.find(picker.jobs, jobId) ~= nil, true, `the Pro Litter Picker picks up at {jobId}`)
			end
		end
	end
end)

-- (Julie, 2026-12-24) The Pro Litter Picker did nothing on the litter in two warehouse sweeps and the
-- two home cleanings: a job a tool helps with was missing from its list.
test("a pro tool helps on every job that has its step", function()
	local checked = 0
	for _, item in Items.LIST do
		local steps = item.tier > 1 and item.category == "Equipment" and item.benefits.steps
		if not steps then
			continue
		end
		-- the job tools of this slot (the vacuum and the broom both sweep up Dust, so by the tool)
		local tools: { [string]: boolean } = {}
		for _, jobId in item.jobs do
			for _, step in Jobs[jobId].steps do
				if steps[step.kind] and not (item.slot == "Broom" and step.tool ~= "Broom") and not (item.slot == "Vacuum" and step.tool ~= "Vacuum") then
					tools[step.tool] = true
				end
			end
		end
		for jobId, job in Jobs do
			for s, step in job.steps do
				if steps[step.kind] and tools[step.tool] then
					eq(table.find(item.jobs, jobId) ~= nil, true, `{item.id}: {jobId}'s step {s} ({step.label})`)
					local tuned = Gear.tune(job, { [item.slot] = item } :: any)
					eq(tuned.steps[s].itemId, item.id, `{item.id} is used on {jobId}'s step {s}`)
					checked += 1
				end
			end
		end
		-- and never a job it does nothing for
		for _, jobId in item.jobs do
			local used = false
			for _, step in Jobs[jobId].steps do
				used = used or (steps[step.kind] ~= nil and tools[step.tool] == true)
			end
			eq(used, true, `{item.id} has work to do at {jobId}`)
		end
	end
	eq(checked > 90, true, `{checked} steps`)
	for _, jobId in { "HarvestCrossAisleSweep", "ProduceStagingSweep", "HouseCleaning", "HomeCleaning" } do
		eq(table.find((Items.get("ProLitterPicker") :: any).jobs, jobId) ~= nil, true, `Julie's: {jobId}`)
	end
	-- its longer arm never takes litter through a wall (a room next door)
	local src = require("@lune/fs").readFile("src/client/Controllers/WorkController.luau")
	eq(src:find("and d2 > step%.reach %* step%.reach\n%s+and wallBetween%(") ~= nil, true, "past the job's own reach: a clear line")
end)

-- (Julie, 2026-12-24, on the Produce Forecourt Wash: "i finish before the timer") ----------------
test("minimum times: a player who doesn't stop never waits", function()
	local function tuned(jobId: string, ids: { [string]: string }): any
		return Gear.tune(Jobs[jobId], gearFor(jobId, ids))
	end
	-- nonstop work: the spots each step needs, at its tool's rate; none for a tool that takes in all it reaches
	eq(Gear.nonstop(tuned("ProduceForecourtWash", {}), { 160 }), 50, "160 marks at 3.2 a second")
	eq(Gear.nonstop(tuned("ProduceForecourtWash", { PressureWasher = "ProPressureWasher" }), { 160 }), 40, "the Pro: 4")
	eq(Gear.nonstop(tuned("ProduceWindows", {}), { 120, 60 }), 30, "two window steps at 6")
	eq(Gear.nonstop(tuned("GroundsGardening", {}), { 5, 5, 5, 5 }), nil, "a garden: it depends on the walking")
	-- every job whose steps all work at a rate, at a big place and at a small one, with every tool
	local sets = {
		{},
		{ PressureWasher = "ProPressureWasher", WindowTools = "ProSqueegee", Blower = "ProLeafBlower", Paintbrush = "ProPaintbrush" },
		{ PressureWasher = "CommercialPressureWasher" },
	}
	local jobsChecked = 0
	for jobId, job in Jobs do
		local rated = true
		for _, step in job.steps do
			rated = rated and step.pace ~= nil
		end
		if not rated then
			continue
		end
		jobsChecked += 1
		for _, set in sets do
			local tools = tuned(jobId, set)
			for _, n in { 12, 40, 120, 180, 400 } do
				local needed = table.create(#job.steps, Grid.needed(n, job.completionThreshold))
				local least = Gear.minimum(job.minSeconds, tools, needed)
				eq(least < (Gear.nonstop(tools, needed) :: number), true, `{jobId}, {n} spots: done before its minimum`)
				eq(least <= job.minSeconds * tools.minScale, true, `{jobId}: never more than its own`)
			end
		end
	end
	eq(jobsChecked > 30, true, `{jobsChecked} jobs`)
	-- the marks counted in Studio (Julie's wash: 183), with the job's own minimum
	local pro = tuned("ProduceForecourtWash", { PressureWasher = "ProPressureWasher" })
	eq(Jobs.ProduceForecourtWash.minSeconds * pro.minScale < Grid.needed(183, 0.85) / pro.steps[1].pace, true, "Julie's wash")
	-- where the walking counts: well under a quick player's time (measured in Studio)
	for jobId, job in Jobs do
		local rated = true
		for _, step in job.steps do
			rated = rated and step.pace ~= nil
		end
		-- (a job at its tool's own rate is held to the exact rule above instead)
		eq(rated or job.minSeconds <= 0.6 * job.estimatedSeconds, true, `{jobId}: its minimum is {job.minSeconds} of {job.estimatedSeconds} s`)
	end
	eq(Jobs.GroundsGardening.minSeconds <= 0.65 * 40, true, "Grounds Gardening: done in 40 to 50 s")
	-- and the server asks Gear, with what each step needs
	local src = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	eq(src:find("return Gear.minimum(base, job.gear, needed)", 1, true) ~= nil, true, "JobService")
	eq(src:find("needed[s] = range.minimum or range.needed", 1, true) ~= nil, true, "what the player may finish with")
end)

-- (Level 12) the car-trunk orders: five boxes are ten stops, counter and car in turn -------------
test("job card: car-trunk orders are counted by the box, and say what to do with this one", function()
	local JobCard = require("../src/shared/Util/JobCard")
	local cars = { "the blue sedan", "the red SUV", "the white sedan", "the green SUV", "the silver sedan" }
	for stop = 0, 9 do
		local n = stop // 2 + 1
		local car = stop % 2 == 1
		eq(
			JobCard.order(stop, 10, if car then cars[n] else "the order counter"),
			`Box {n} of 5  ·  {if car then `Load it into {cars[n]}` else "Pick it up at the order counter"}`,
			`stop {stop + 1}`
		)
	end
	eq(JobCard.order(10, 10, nil):sub(1, 10), "Box 5 of 5", "never a sixth")
	eq(JobCard.order(1, 2, nil), "Box 1 of 1  ·  Load it into the car", "a stop with no name")
	eq(JobCard.order(0, 0, nil), "Box 1 of 1  ·  Pick it up at the counter", "before the count arrives")
	-- the card: "Finishing up…" first, and no clock without a time for the tip
	local hud = require("@lune/fs").readFile("src/client/Controllers/HudController.luau")
	local finishing = hud:find('setStatus("Finishing up…")', 1, true) :: number
	local orders = hud:find("elseif current and stepDef and stepDef.orders then", 1, true) :: number
	local delivery = hud:find("elseif current and stepDef and current.dueAt and current.place then", 1, true) :: number
	eq(finishing < orders and orders < delivery, true, "in that order")
	eq(hud:sub(orders, delivery):find("if current.dueAt then\n\t\t\t\tdeliveryLine = line", 1, true) ~= nil, true, "the clock")
	-- no job is marked before its stops take turns: an odd count would leave an order half done
	for jobId, job in Jobs do
		for _, step in job.steps do
			if step.orders then
				eq(step.surface, "Route", jobId)
				eq(step.inOrder, true, jobId)
			end
		end
	end
end)

-- (Julie, 2026-12-24, on the Dry Goods Run: "the first stop was 4 min timer and then there was a 2nd
-- timer for 2 min im not sure what the issue is") ----------------------------------------------
test("job card: a delivery always says what to do now, and what happened to the tip", function()
	local JobCard = require("../src/shared/Util/JobCard")
	eq(JobCard.tip(192, 312), "Full tip: 3:12 left")
	eq(JobCard.tip(0.2, 60), "Full tip: 0:01 left", "never 0:00 while it can still be earned")
	eq(JobCard.tip(0, 118), "Full tip missed  ·  smaller tip: 1:58 left", "the second countdown says why")
	eq(JobCard.tip(-60, 0), "No tip now, but they still need it")
	-- every delivery with added work, step by step: the step, its own words and where to
	local seen = 0
	for jobId, job in Jobs do
		local added = false
		for _, step in job.steps do
			added = added or step.putAway ~= nil
		end
		if not added then
			continue
		end
		seen += 1
		local lines = {}
		for s, step in job.steps do
			local line = JobCard.delivery({
				step = s,
				steps = #job.steps,
				label = step.label,
				place = if step.to == "Pickup" then job.pickupName else "Maple Market's counter",
				cleared = 0,
				needed = step.putAway or 1,
				putAway = step.putAway ~= nil,
			})
			eq(line:sub(1, 11), `Step {s} of {#job.steps}`, jobId)
			eq(line:find("[{}]"), nil, `{jobId}: {line}`)
			eq(lines[line], nil, `{jobId}: every step reads differently`)
			lines[line] = true
			if step.putAway then
				eq(line:find(step.label, 1, true) ~= nil and line:sub(-#` (0/{step.putAway})`) == ` (0/{step.putAway})`, true, line)
			end
		end
	end
	eq(seen, 8, "the eight deliveries with added work")
	local function dry(step: number, cleared: number): string
		local s = Jobs.DryGoodsRun.steps[step]
		return JobCard.delivery({ step = step, steps = 5, label = s.label, place = if s.to == "Pickup" then "Harvest Foods' counter" else "Maple Market's counter", cleared = cleared, needed = s.putAway or 1, putAway = s.putAway ~= nil })
	end
	eq(dry(1, 0), "Step 1 of 5  ·  Deliver to Maple Market's counter")
	eq(dry(2, 3), "Step 2 of 5  ·  Shelve the dry goods (3/5)")
	eq(dry(3, 0), "Step 3 of 5  ·  Take the empty cases back to Harvest Foods' counter")
	eq(dry(4, 0), "Step 4 of 5  ·  Bring the rest to Maple Market's counter")
	-- one trip, and the routes
	eq(JobCard.delivery({ step = 1, steps = 1, label = "Deliver to {place}", place = "16 Oak Ln", cleared = 0, needed = 1 }), "Deliver to 16 Oak Ln")
	local function stop(n: number, place: string, left: number, pickup: boolean?): string
		return JobCard.delivery({ step = 1, steps = 1, label = "Deliver to {place}", place = place, cleared = n - 1, needed = 4, packages = 3, delivered = 3 - left, pickup = pickup })
	end
	eq(stop(1, "Westbridge Auto Service's check-in", 3), "Stop 1 of 4  ·  Deliver to Westbridge Auto Service's check-in  ·  3 packages left")
	eq(stop(2, "Sawyer Lumber's checkout", 2, true), "Stop 2 of 4  ·  Pick up at Sawyer Lumber's checkout")
	eq(stop(4, "Threads' counter", 1), "Stop 4 of 4  ·  Deliver to Threads' counter  ·  1 package left", "a counter it's handed over at")
	eq(JobCard.delivery({ step = 1, steps = 1, label = "Deliver to {place}", place = "100% Fresh", cleared = 0, needed = 1 }), "Deliver to 100% Fresh", "any name")
	-- the clock only ever changes the tip's line
	local fs = require("@lune/fs")
	local hud = fs.readFile("src/client/Controllers/HudController.luau")
	eq(hud:find("setStatus(`Deliver to", 1, true), nil, "no line of its own over the step's")
	eq(hud:find("setStatus(deliveryLine, JobCard.tip(", 1, true) ~= nil, true, "the step's line stays")
	-- (Department 12) the tip's line comes with every box, so the card never jumps; and "Finishing up"
	-- wins at the end: the clock has no line to write then
	eq(hud:find("setStatus(line, JobCard.tip(", 1, true) ~= nil, true, "both lines at once")
	local cleared = assert(hud:find("\t\tdeliveryLine = nil\n\t\tif fraction >= 1 and step >= #steps then\n\t\t\tsetStatus(\"Finishing up…\")", 1, true), "Finishing up")
	eq(cleared < (hud:find("deliveryLine = line", 1, true) :: number), true, "first")
	eq(hud:find("if current.phase == \"Working\" and deliveryLine then", 1, true) ~= nil, true, "no line, no clock")
	local src = fs.readFile("src/server/Services/JobService.luau")
	eq(src:find("pickingUp = if stop and job.pickupAt then job.pickupAt[stop] ~= nil else nil,", 1, true) ~= nil, true, "the server says which stops are pickups")
end)

test("the Commercial Pressure Washer: every washing job, by itself, no range (2026-12-24)", function()
	local item = Items.get("CommercialPressureWasher") :: any
	local pro = Items.get("ProPressureWasher") :: any
	eq(item.slot, "PressureWasher", "the pressure washer's place")
	eq(pro.available, true, "the Pro stays on sale")
	eq(table.concat(item.jobs, ","), table.concat(pro.jobs, ","), "the same jobs as the Pro")
	for jobId, job in Jobs do
		for _, step in job.steps do
			if step.tool == "PressureWasher" then
				eq(table.find(item.jobs, jobId) ~= nil, true, `it washes {jobId}`)
			end
		end
	end
	for _, jobId in item.jobs do
		local def = Jobs[jobId]
		local mine = Gear.tune(def, gearFor(jobId, { PressureWasher = "CommercialPressureWasher" }))
		local pros = Gear.tune(def, gearFor(jobId, { PressureWasher = "ProPressureWasher" }))
		for s, step in def.steps do
			local t, p = mine.steps[s], pros.steps[s]
			if step.kind ~= "Stain" then
				eq(t.maxPerSecond, step.maxPerSecond, `{jobId} step {s}: only the washing changes`)
				continue
			end
			eq(t.reach > p.reach and (t.pace :: number) > (p.pace :: number), true, `{jobId}: wider and faster than the Pro`)
			-- (Executive Development) an honest player is never refused: the server allows as much more
			-- than the tool's own rate as it does for the Standard washer, now and with the pre-launch
			-- limits (1.25 times a player's rate: gameplay-job-speed-limits-prelaunch-2026-12-24.md)
			eq(math.abs(t.maxPerSecond / (t.pace :: number) - step.maxPerSecond / step.pace) < 1e-9, true, `{jobId}: the same margin`)
			for second = 0, 120, 0.5 do
				local count = math.floor((t.pace :: number) * second) + 1
				eq(Grid.fastEnough(count, second, t.maxPerSecond, Grid.BURST * t.burstScale), true, `{jobId}: {count} marks in {second} s`)
				eq(count <= second * 1.25 * (t.pace :: number) + Grid.BURST * t.burstScale, true, `{jobId}: and before launch`)
			end
			-- and its earliest finish is well under the time of a job done twice as fast
			eq(def.minSeconds * mine.minScale <= 0.5 * def.estimatedSeconds, true, `{jobId}: the minimum time never holds it back`)
		end
	end
	-- the Commercial range isn't on sale: this one item is announced as itself, once it's sold
	eq(Items.tier(item).active, false, "the tier stays inactive")
	eq(Items.tierOpen(item), true, "but this one can be sold")
	eq(Items.tierOpen({ tier = 3 } :: any), false, "and no other Commercial tool")
	local entry
	for _, e in unlockEntriesFor({ item }) do
		entry = e
	end
	eq(`{entry.name} {entry.level} {entry.available}`, "Commercial Pressure Washer 11 true", "its own unlock card")
	local hidden = table.clone(item)
	hidden.available = false
	for _, e in unlockEntriesFor({ hidden }) do
		entry = e
	end
	eq(entry.available, false, "no unlock card while it's off sale")
end)

test("the surface cleaner's pose (2026-12-24): both fists on the bar, its head out of the walls", function()
	local CleanerPose = require("../src/shared/Util/CleanerPose")
	local BroomPose = require("../src/shared/Util/BroomPose")
	local V = BroomPose.v
	local r, gap = CleanerPose.RADIUS, CleanerPose.GAP
	local AHEAD = (Items.get("CommercialPressureWasher") :: any).benefits.steps.Stain.ahead
	for _, body in { 0.8, 1, 1.25 } do
		local name = `a body {body}`
		local function arm(x: number): any
			return { shoulder = V(x * body, 1.25 * body, 0), length = 1.67 * body, palm = V(0, -0.15 * body, 0) }
		end
		local floor, front = -3 * body, -0.6 * body
		local pose = CleanerPose.solve(arm(1), arm(-1), floor, front, body)
		eq(pose.fits, true, `{name}: both hands reach`)
		eq(pose.bar.z < front, true, `{name}: the bar in front of the chest`)
		eq(pose.bar.y - floor >= CleanerPose.LOWEST * body - 1e-6, true, `{name}: no lower than the hips`)
		for side, f in { [1] = pose.right, [-1] = pose.left } do
			eq(f.grip.x * side > 0 and f.grip.y == pose.bar.y and f.grip.z == pose.bar.z, true, `{name}: on the bar`)
			eq(math.abs(BroomPose.dot(f.up, V(1, 0, 0))) < 1e-9, true, `{name}: the fist square across it`)
			eq(f.up.y > 0, true, `{name}: the wrist above it`)
			eq(f.at.x * side > 0, true, `{name}: the hands apart`)
			-- (measured in Studio) a wrist only turns so far: straight arms, outside the shoulders
			eq(f.grip.x * side > body, true, `{name}: outside its shoulder`)
			eq(f.reach > 0.9 and f.reach <= CleanerPose.REACH, true, `{name}: the arm nearly straight ({f.reach})`)
		end
		-- clear ground: flat, where it washes
		local lies = CleanerPose.place(AHEAD, body, {}, 0)
		eq(`{lies.x} {lies.y} {lies.z} {lies.tilt}`, `0 0 {-AHEAD} 0`, `{name}: flat, {AHEAD} in front`)
		-- a wall anywhere in front: no part of the head past it, nor behind the toes
		for away = 1.15 * body, AHEAD + r + 1, 0.05 do
			local p = CleanerPose.place(AHEAD, body, { ahead = away }, 0)
			local depth = r * math.cos(p.tilt)
			eq(-p.z + depth <= away + 1e-6, true, `{name}: a wall at {away}`)
			eq(-p.z - depth >= CleanerPose.TOES * body - 1e-6, true, `{name}: in front of the toes, a wall at {away}`)
			eq(p.y >= 0 and p.tilt >= 0 and p.tilt < math.pi / 2, true, `{name}: on the ground`)
		end
		-- something beside it: it moves over, whichever way it was swinging
		for _, sway in { -0.35, 0, 0.35 } do
			for near = 1, r + gap, 0.1 do
				local a = CleanerPose.place(AHEAD, body, { left = near }, sway)
				eq(a.x - r >= -near + gap - 1e-9, true, `{name}: {near} on the left`)
				local b = CleanerPose.place(AHEAD, body, { right = near }, sway)
				eq(b.x + r <= near - gap + 1e-9, true, `{name}: {near} on the right`)
			end
		end
		eq(CleanerPose.place(AHEAD, body, { left = 1.2, right = 1.4 }, 0.3).x - 0.1 < 1e-9, true, `{name}: a gap narrower than it: down its middle`)
	end
end)

test("the push broom's pose (2026-12-23): both fists round the handle, in reach, on every body", function()
	local BroomPose = require("../src/shared/Util/BroomPose")
	local V = BroomPose.v
	-- An R15 body's arms as Studio reports them (EquipmentService armOf, handOf), scaled with it:
	-- shoulders 1 stud either side and 1.25 above the root's middle, 1.67 from there to the hand's
	-- middle, the palm 0.15 below it. Small, standard and tall (the root's middle 2.25, 3 and 4 up).
	local AHEAD = 3.2 -- the floor sweeping's (Config/Jobs)
	local SWEEP = 1.7 -- and the circle it clears
	for _, body in { 0.75, 1, 4 / 3 } do
		local function arm(x: number): any
			return {
				shoulder = V(x * body, 1.25 * body, 0),
				length = 1.67 * body,
				palm = V(0, -0.15 * body, 0),
			}
		end
		local right, left = arm(1), arm(-1)
		local floor, front = -3 * body + 0.03, -0.7 * body
		local pose = BroomPose.solve(right, left, floor, front, AHEAD, body)
		local name = `a body {body}`
		eq(pose.fits, true, `{name}: both hands reach`)
		eq(
			pose.right.reach <= BroomPose.REACH[1] and pose.left.reach <= BroomPose.REACH[2],
			true,
			`{name}: in reach`
		)
		-- the head on the floor, inside the circle the sweeping clears (the work doesn't change)
		eq(math.abs(pose.foot.y - floor) < 1e-9, true, `{name}: on the floor`)
		local off = math.sqrt(pose.foot.x ^ 2 + (pose.foot.z + AHEAD) ^ 2)
		eq(
			off <= BroomPose.NEARER + BroomPose.SIDE * body and off < SWEEP,
			true,
			`{name}: the head where it sweeps`
		)
		-- both fists on the handle: the upper one at its top (the end above it), the lower one below
		local u = BroomPose.up(pose.lean)
		for _, f in { pose.right, pose.left } do
			local along = BroomPose.dot(BroomPose.sub(f.grip, pose.foot), u)
			local miss =
				BroomPose.len(BroomPose.sub(BroomPose.sub(f.grip, pose.foot), BroomPose.mul(u, along)))
			eq(miss < 1e-6, true, `{name}: a fist round the handle`)
			-- the hand's own axes: square, the handle through it front to back, the thumb up the handle
			eq(
				math.abs(BroomPose.dot(f.right, f.up)) + math.abs(BroomPose.dot(f.up, f.back)) < 1e-6,
				true,
				`{name}: square`
			)
			eq(BroomPose.dot(f.back, u) < -0.999, true, `{name}: the thumb up the handle`)
			eq(f.at.z <= front, true, `{name}: in front of the chest`)
		end
		local length = BroomPose.MESH_Y * pose.scale
		eq(math.abs(pose.top / length - BroomPose.TOP) < 1e-9, true, `{name}: the upper fist near the top`)
		eq(
			pose.top - pose.low >= BroomPose.GAP[1] * body - 1e-9,
			true,
			`{name}: the lower fist apart from it`
		)
		eq(
			pose.right.at.y <= right.shoulder.y - BroomPose.BELOW * right.length,
			true,
			`{name}: below the shoulder`
		)
		eq(pose.right.at.y > pose.left.at.y, true, `{name}: right above left`)
		-- the strokes (Config/ToolMotion's "Push", along the broom's own z) never ask a hand to go
		-- farther than its arm, by more than a fist's grip
		local stroke = ToolMotion.TOOLS.Broom.size
		local z = V(0, -math.sin(pose.lean), math.cos(pose.lean))
		for _, k in { -stroke, stroke } do
			for _, pair in { { pose.right, right }, { pose.left, left } } do
				local at = BroomPose.add(pair[1].at, BroomPose.mul(z, k))
				local reach = BroomPose.len(BroomPose.sub(at, pair[2].shoulder)) / pair[2].length
				eq(reach <= 1.05, true, `{name}: a stroke in reach ({reach})`)
			end
		end
	end
	-- an unusual body that can't reach: the closest pose, never nothing
	local wide = function(x: number): any
		return { shoulder = V(x * 1.6, 1.25, 0), length = 1.3, palm = V(0, -0.15, 0) }
	end
	local pose = BroomPose.solve(wide(1), wide(-1), -2.97, -0.7, AHEAD, 1)
	eq(pose.fits, false, "out of reach")
	eq(pose.scale > 0 and pose.right ~= nil and pose.left ~= nil, true, "still a pose")
	-- the server builds it from this body's arms, each fist on IK by its place and turn
	local src = require("@lune/fs").readFile("src/server/Services/EquipmentService.luau")
	local b = src:sub(
		(src:find("local function broom(", 1, true)),
		(src:find("-- Something held in the right hand", 1, true))
	)
	eq(b:find('BroomPose.solve(arm("Right"), arm("Left")', 1, true) ~= nil, true, "from the body's arms")
	eq(
		b:find("armTo(character, humanoid, side, target, true)", 1, true) ~= nil,
		true,
		"each fist by its turn too"
	)
end)

test("the server's checks grow with a pro tool, so its work is never refused", function()
	for _, id in PRO_TOOLS do
		local item = Items.get(id) :: any
		for _, jobId in item.jobs do
			local def = Jobs[jobId]
			local tuned = Gear.tune(def, gearFor(jobId, { [item.slot] = id }))
			for s, step in def.steps do
				local t = tuned.steps[s]
				if step.pace then
					-- A paced tool clears pace spots a second: still inside the limit, with the
					-- same headroom as the standard tool.
					assert(t.pace <= t.maxPerSecond, `{jobId} step {s}: pace within the limit`)
					assert(
						t.maxPerSecond / t.pace >= step.maxPerSecond / step.pace - 1e-9,
						`{jobId} step {s}: same headroom`
					)
				else
					-- A wider tool takes in (reach ratio)^2 as much at once.
					local need = step.maxPerSecond * (t.reach / step.reach) ^ 2
					assert(t.maxPerSecond >= need - 1e-9, `{jobId} step {s}: limit {t.maxPerSecond} < {need}`)
					-- A quick turn sweeps the wider tool through that much more at once, too.
					assert(t.burstScale >= (t.reach / step.reach) ^ 2 - 1e-9, `{jobId} step {s}: burst grows`)
				end
				-- Not a free pass: at most twice the standard limit.
				assert(t.maxPerSecond <= step.maxPerSecond * 2, `{jobId} step {s}: limit stays sensible`)
			end
			-- The minimum time comes down by the biggest gain, and never below half.
			if not tuned.walkSpeeds then
				assert(tuned.minScale < 1, `{jobId} minimum comes down with {id}`)
				assert(tuned.minScale >= 0.5, `{jobId} minimum stays above half`)
			end
		end
	end
end)

test("a pro tool only helps the jobs it's for", function()
	-- The mower on a garden job, the vacuum on floor sweeping (both have a Dust step, but the
	-- broom is its own tool), the gloves on a car wash: nothing changes.
	local cases = {
		{ "Gardening", { Mower = "WideDeckMower" } },
		{ "FloorSweeping", { Vacuum = "ProVacuum" } },
		{ "CarWash", { GardenHands = "ProGardeningKit" } },
		{ "GroundsCleanup", { Vacuum = "ProVacuum", Blower = "ProLeafBlower" } },
	}
	for _, case in cases do
		local jobId, chosen = case[1], case[2]
		local items = gearFor(jobId)
		for slot, id in chosen do
			items[slot] = Items.get(id)
		end
		local tuned = Gear.tune(Jobs[jobId], items)
		eq(tuned.minScale, 1, `{jobId} minimum`)
		eq(#tuned.items, 0, `{jobId} uses no pro tool`)
		for s, step in Jobs[jobId].steps do
			eq(tuned.steps[s].reach, step.reach, `{jobId} step {s}`)
		end
	end
	-- The bicycle is no job tool.
	local bike = Items.get("CruiserBicycle") :: any
	eq(#bike.jobs, 0, "bicycle helps no job")
end)

test("the Multi-Dog Leash walks faster with more dogs, and its walks may end sooner", function()
	for _, jobId in { "DogWalking", "GroupDogWalk" } do
		local tuned = Gear.tune(Jobs[jobId], gearFor(jobId, { Leash = "MultiDogLeash" }))
		eq(Gear.walkSpeed(tuned, 1), 9, `{jobId} 1 dog`)
		eq(Gear.walkSpeed(tuned, 2), 9, `{jobId} 2 dogs`)
		eq(Gear.walkSpeed(tuned, 3), 9.5, `{jobId} 3 dogs`)
		eq(Gear.walkSpeed(tuned, 4), 10, `{jobId} 4 dogs`)
		eq(Gear.walkSpeed(tuned, 0), 8, `{jobId} no dog yet`)
		eq(tuned.sniffScale, 0.5, `{jobId} sniffs half as often`)
		-- The minimum shrinks exactly as the walk does, so it still fits the shortest walk.
		eq(Gear.walkMinScale(tuned, 4), 0.8, `{jobId} minimum with 4 dogs`)
		local shortest = DogWalks.MIN_SECONDS * DogWalks.WALK_SPEED -- studs
		assert(
			DogWalks.MIN_SECONDS * Gear.walkMinScale(tuned, 1) <= shortest / Gear.walkSpeed(tuned, 1) + 1e-9,
			`{jobId} minimum fits the shortest walk at 9`
		)
	end
	-- Without it, the usual 8 and the usual minimum.
	local plain = Gear.tune(Jobs.DogWalking, gearFor("DogWalking"))
	eq(Gear.walkSpeed(plain, 4), 8, "standard leash")
	eq(Gear.walkMinScale(plain, 4), 1, "standard minimum")
end)

test("a screen reads the server's tool values, ignoring bad ones", function()
	local def = Jobs.PressureWashing
	local tuned = Gear.tune(def, gearFor("PressureWashing", { PressureWasher = "ProPressureWasher" }))
	local read = Gear.read(def, tuned.steps)
	eq(read[1].reach, 2.2, "reach")
	eq(read[1].ahead, 4.2, "ahead")
	eq(read[1].pace, 4.0, "pace")
	-- Nothing sent, or junk: the job's own values.
	for _, junk in { nil, "x", { { reach = -1, ahead = 0 / 0, pace = math.huge } }, { { reach = "far" } } } do
		local r = Gear.read(def, junk)
		eq(r[1].reach, def.steps[1].reach, "fallback reach")
		eq(r[1].ahead, def.steps[1].ahead, "fallback ahead")
		eq(r[1].pace, def.steps[1].pace, "fallback pace")
	end
	-- An ahead of 0 (the gloves work at the player) is kept.
	local garden = Gear.read(Jobs.Gardening, { { reach = 3.2, ahead = 0 } })
	eq(garden[1].ahead, 0, "zero ahead")
	eq(garden[1].reach, 3.2, "gloves' reach")
end)

test("the Pro Gardening Kit helps all four gardening steps", function()
	for _, jobId in { "Gardening", "GroundsGardening", "CenterGardening" } do
		local def = Jobs[jobId]
		local std = Gear.tune(def, gearFor(jobId))
		local pro = Gear.tune(def, gearFor(jobId, { GardenHands = "ProGardeningKit" }))
		for s, step in def.steps do
			eq(pro.steps[s].reach > std.steps[s].reach, true, `{jobId} {step.kind} wider`)
			eq(pro.steps[s].ahead, std.steps[s].ahead, `{jobId} {step.kind} same ahead`)
		end
	end
end)

test("pay, XP, skills and stars don't depend on equipment", function()
	-- The tool values are all Gear returns: nothing about money or progress.
	local tuned = Gear.tune(Jobs.LawnMowing, gearFor("LawnMowing", { Mower = "WideDeckMower" })) :: any
	for _, key in { "pay", "xp", "skills", "tip", "stars", "estimatedSeconds" } do
		eq(tuned[key], nil, key)
	end
	eq(Jobs.LawnMowing.pay, 75, "mowing pay")
	eq(Jobs.Gardening.pay, 50, "garden pay")
end)

-- Community events (Milestone 5A.1) ----------------------------------------------------------------

test("community events: each has what the scheduler needs", function()
	local seen = {}
	for _, e in Events.LIST do
		eq(seen[e.id], nil, `{e.id} unique`)
		seen[e.id] = true
		eq(Events.byId[e.id], e, `{e.id} lookup`)
		eq(type(e.displayName) == "string" and #e.displayName > 0, true, `{e.id} name`)
		eq(
			e.schedule.period > 0 and e.schedule.offset >= 0 and e.schedule.offset < e.schedule.period,
			true,
			`{e.id} schedule`
		)
		eq(e.gatherSeconds > 0 and e.durationSeconds > 0 and e.completedSeconds >= 0, true, `{e.id} times`)
		local total = e.gatherSeconds + e.durationSeconds + e.completedSeconds + (e.notifyBefore or 0)
		eq(total < e.schedule.period, true, `{e.id} fits in its period`)
		eq(e.minPlayers >= 1, true, `{e.id} needs a real player`)
		eq(e.meetingPoint.radius > 0, true, `{e.id} meeting point`)
		if e.kind == "Route" then
			-- (12ad) its routes, each with checkpoints, its own time limit and rewards; the event's
			-- durationSeconds is the longest of them
			local routes = e.routes :: { Events.Route }
			eq(routes ~= nil and #routes > 0, true, `{e.id} routes`)
			local longest = 0
			local ids = {}
			for i, r in routes do
				eq(ids[r.id], nil, `{e.id} route {i} id unique`)
				ids[r.id] = true
				eq(type(r.name) == "string" and #r.name > 0, true, `{e.id} route {i} name`)
				eq(#r.checkpoints > 0, true, `{e.id} {r.id} checkpoints`)
				eq(r.durationSeconds > 0, true, `{e.id} {r.id} time limit`)
				eq(type(r.rewards), "table", `{e.id} {r.id} rewards`)
				longest = math.max(longest, r.durationSeconds)
			end
			eq(e.durationSeconds, longest, `{e.id} durationSeconds is its longest route's`)
			eq(next(e.rewards), nil, `{e.id}: the rewards are each route's`)
		else
			eq(e.routes, nil, `{e.id} has no routes`)
		end
	end
end)

test("community events reward only Fitness XP and player XP", function()
	for _, e in Events.LIST do
		local all = { { id = e.id, rewards = e.rewards } }
		for _, r in e.routes or {} do
			table.insert(all, { id = `{e.id} {r.id}`, rewards = r.rewards })
		end
		for _, entry in all do
			for key, value in entry.rewards :: any do
				eq(key == "fitnessXp" or key == "playerXp", true, `{entry.id} rewards {key}`)
				eq(
					type(value) == "number" and value >= 0 and value == math.floor(value),
					true,
					`{entry.id} {key} amount`
				)
			end
		end
	end
end)

-- (12ad) The run clubs Julie approved on 2026-12-21: each club's routes in turn, in this order.
local CLUB_ROUTES = {
	RunningClub = { "ParkLoop", "MainStreet", "Shops", "GreenBirch" },
	WestbridgeRunningClub = { "Bridge", "CommonsLoop", "CommonsEast", "CommonsWest", "Lake" },
}

-- Each route's time limit (s), Fitness XP and XP, as approved: the limit is the length at 9
-- studs/s up to the next 15 s; the rewards today's rate per minute of running (100 and 25 for the
-- Main Street route's 58.6 s) times the route's measured time, Fitness XP to the nearest 5.
local ROUTE_TERMS = {
	ParkLoop = { "The Park Loop", 75, 65, 16 },
	MainStreet = { "Main Street and the Community Center", 120, 100, 25 },
	Shops = { "Main Street Shops", 90, 80, 20 },
	GreenBirch = { "The Green and Birch Ct", 120, 110, 27 },
	Bridge = { "Over the Bridge", 60, 55, 14 },
	CommonsLoop = { "The Commons Loop", 120, 110, 28 },
	CommonsEast = { "Commons East", 75, 65, 17 },
	CommonsWest = { "Commons West", 105, 85, 22 },
	Lake = { "Town Hall and the Lake", 90, 80, 19 },
}

-- Every club's every route, with its club.
local function eachClubRoute(): { { club: Events.Event, route: Events.Route, index: number } }
	local out = {}
	for _, e in Events.LIST do
		for i, r in e.routes or {} do
			table.insert(out, { club = e, route = r, index = i })
		end
	end
	return out
end

test("the Maplewood Running Club is the approved one", function()
	local rc = Events.byId.RunningClub
	eq(rc.requires.level, 3, "level 3")
	eq(rc.schedule.period, 3600, "every hour")
	eq(rc.schedule.offset, 0, "on the hour")
	eq(rc.notifyBefore, 300, "reminder 5 minutes before")
	eq(rc.gatherSeconds, 60, "60 s gathering")
	eq(rc.minPlayers, 1, "one real player is enough")
	eq(rc.meetingPoint.x, -150, "the fountain")
	eq(rc.meetingPoint.z, -108, "the fountain")
	eq(rc.pacers ~= nil and rc.banner ~= nil, true, "its pacers and banner")
	-- (12ad) four routes in turn; the second is Milestone 5A.2's, with its 100 Fitness XP and 25 XP
	local ids = {}
	for _, r in rc.routes :: { Events.Route } do
		table.insert(ids, r.id)
	end
	eq(table.concat(ids, ","), table.concat(CLUB_ROUTES.RunningClub, ","), "the routes, in turn")
	local main = Events.routeFor(rc, 2) :: Events.Route
	eq(main.rewards.fitnessXp, 100, "100 Fitness XP")
	eq(main.rewards.playerXp, 25, "25 player XP")
	-- About a minute of running at the base speed (16), and 2 minutes at most to finish it.
	local m = rc.meetingPoint
	local seconds = EventRoute.length(main :: any, m.x, m.z) / 16
	eq(seconds >= 50 and seconds <= 90, true, `run length {math.floor(seconds)} s`)
	eq(main.durationSeconds >= seconds * 1.6, true, "time to finish at the base speed")
	eq(main.durationSeconds <= 120, true, "2 minutes at most")
end)

test("the Westbridge Running Club is the approved one (12ad)", function()
	local wb = Events.byId.WestbridgeRunningClub
	eq(wb ~= nil, true, "it exists")
	eq(wb.displayName, "Westbridge Running Club", "its name")
	eq(wb.kind, "Route", "a run")
	eq(wb.requires.level, 11, "from Level 11")
	eq(wb.schedule.period, 3600, "every hour")
	eq(wb.schedule.offset, 1800, "at half past: Maplewood's 30-minute mark")
	eq(wb.notifyBefore, 300, "reminder at :25")
	eq(wb.gatherSeconds, 60, "60 s gathering")
	eq(wb.minPlayers, 1, "one real player is enough")
	eq(wb.pacers, nil, "no pacers yet")
	-- (2026-12-23) its own countdown banner, on World's spot by the running arch
	local wbb = wb.banner :: any
	eq(wbb ~= nil and wbb.x == 62 and wbb.z == -502.5 and wbb.width == 15, true, "its banner by the arch")
	eq(math.abs(wbb.z - -509.5) >= 5, true, "clear of the arch's south post")
	eq(wb.meetingPoint.x == 62 and wb.meetingPoint.z == -500, true, "the plaza by the running arch")
	local ids = {}
	for _, r in wb.routes :: { Events.Route } do
		table.insert(ids, r.id)
	end
	eq(table.concat(ids, ","), table.concat(CLUB_ROUTES.WestbridgeRunningClub, ","), "five routes, in turn")
	-- the Community app lists it between Maplewood's club and the Evening Social
	local order = {}
	for _, e in Events.LIST do
		table.insert(order, e.id)
	end
	eq(table.concat(order, ","), "RunningClub,WestbridgeRunningClub,EveningSocial", "the cards' order")
	eq(table.concat(Events.RUNNING_CLUBS, ","), "RunningClub,WestbridgeRunningClub", "the two clubs")
	eq(
		table.concat(AchievementLogic.RUNNING_CLUBS, ","),
		table.concat(Events.RUNNING_CLUBS, ","),
		"the achievements count the same clubs"
	)
end)

test("running clubs: each route's time limit and rewards are the approved ones (12ad)", function()
	local seen = 0
	for _, entry in eachClubRoute() do
		local e, r = entry.club, entry.route
		local terms = ROUTE_TERMS[r.id]
		eq(terms ~= nil, true, `{e.id} {r.id} approved`)
		seen += 1
		eq(r.name, terms[1], `{r.id} name`)
		eq(r.durationSeconds, terms[2], `{r.id} time limit`)
		eq(r.rewards.fitnessXp, terms[3], `{r.id} Fitness XP`)
		eq(r.rewards.playerXp, terms[4], `{r.id} XP`)
		eq(r.radius == 9 and r.rise == 12, true, `{r.id} checkpoint size`)
		-- the rule: its length at 9 studs/s, up to the next 15 s; never over 2 minutes
		local m = e.meetingPoint
		local length = EventRoute.length(r :: any, m.x, m.z)
		eq(r.durationSeconds, math.ceil(length / 9 / 15) * 15, `{r.id} limit from its {math.floor(length)} studs`)
		eq(r.durationSeconds <= 120, true, `{r.id} 2 minutes at most`)
		eq(r.durationSeconds >= length / 9, true, `{r.id} time for a slow player`)
		eq(r.durationSeconds >= length / 16 * 1.5, true, `{r.id} time to finish at the base speed`)
		-- a minute pays the same everywhere: within rounding of the Main Street route's rate
		local main = Events.routeFor(Events.byId.RunningClub, 2) :: Events.Route
		local mainLength = EventRoute.length(main :: any, -150, -108)
		local share = length / mainLength
		eq(math.abs(r.rewards.fitnessXp - 100 * share) <= 5, true, `{r.id} Fitness XP for its length`)
		eq(math.abs(r.rewards.playerXp - 25 * share) <= 2, true, `{r.id} XP for its length`)
	end
	eq(seen, 9, "four Maplewood routes and five Westbridge ones")
	-- what a run gives is its route's
	local rc = Events.byId.RunningClub
	eq(Events.rewardsFor(rc, 1).fitnessXp, 65, "the Park Loop's")
	eq(Events.rewardsFor(rc, nil).fitnessXp, 65, "the first route's without a turn")
	eq(next(Events.rewardsFor(Events.byId.EveningSocial, nil)), nil, "the Evening Social: none")
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/EventService.luau")
	eq(service:find("local rewards = Events.rewardsFor(event, rs.run.route)", 1, true) ~= nil, true, "rewarded by the route")
	eq(service:find("event.rewards", 1, true), nil, "never the event's own rewards")
end)

test("event clock: the same start for any clock time, and the phases in order", function()
	local rc = Events.byId.RunningClub
	local hour = 1797048000 -- a whole UTC hour
	eq(hour % 3600, 0, "test hour")
	local function at(t)
		return EventClock.at(rc, t)
	end
	eq(at(hour - 301).phase, "Upcoming", "before")
	eq(at(hour - 301).run.start, hour, "next start")
	eq(at(hour).phase, "Gathering", "on the hour")
	eq(at(hour + 59.9).phase, "Gathering", "gathering")
	-- (12ad) this hour's run takes its route in turn, with that route's time limit
	local limit = (Events.routeFor(rc, EventClock.routeAt(rc, hour)) :: Events.Route).durationSeconds
	local endsAt = hour + 60 + limit
	eq(at(hour + 60).phase, "Active", "run starts")
	eq(at(endsAt - 1).phase, "Active", "running")
	eq(at(endsAt).phase, "Completed", "time up")
	eq(at(endsAt + rc.completedSeconds - 1).phase, "Completed", "completed shows")
	eq(at(endsAt + rc.completedSeconds).phase, "Upcoming", "then upcoming")
	eq(at(endsAt + rc.completedSeconds).run.start, hour + 3600, "the next hour")
	-- Every second of an hour maps to that hour's (or the next hour's) run, never another.
	for s = 0, 3599, 7 do
		local now = at(hour + s)
		eq(now.run.start == hour or now.run.start == hour + 3600, true, `second {s}`)
		eq(EventClock.key("RunningClub", now.run), `RunningClub:{math.floor(now.run.start)}`, "key")
	end
	-- A Studio test start replaces the schedule for one run only.
	local test0 = hour + 1000
	eq(EventClock.at(rc, test0 + 10, test0).phase, "Gathering", "test run gathers")
	eq(EventClock.at(rc, test0 + 70, test0).phase, "Active", "test run runs")
	eq(EventClock.at(rc, test0 + 500, test0).phase, "Upcoming", "then the schedule again")
	eq(EventClock.at(rc, test0 + 500, test0).run.start, hour + 3600, "next real run")
end)

test("event clock: a club's routes in turn, one a run, each with its own time (12ad)", function()
	local hour = 1797048000 -- a whole UTC hour
	for _, id in { "RunningClub", "WestbridgeRunningClub" } do
		local e = Events.byId[id]
		local n = #(e.routes :: { Events.Route })
		local first = EventClock.lastStart(e, hour)
		local seen = {}
		for k = 0, 2 * n - 1 do
			local start = first + k * 3600
			local index = EventClock.routeAt(e, start) :: number
			-- the next run takes the next route, round and round
			eq(index, (EventClock.routeAt(e, first) :: number + k - 1) % n + 1, `{id} run {k}`)
			seen[index] = true
			local run = EventClock.runAt(e, start)
			eq(run.route, index, `{id} run {k} carries its route`)
			local r = Events.routeFor(e, run.route) :: Events.Route
			eq(run.endsAt - run.activeAt, r.durationSeconds, `{id} run {k}: {r.id}'s own time`)
			-- any moment of the run (and the reminder before it) finds the same route
			for _, t in { start - 200, start + 30, run.activeAt + 1, run.endsAt - 1, run.endsAt + 5 } do
				local at = EventClock.at(e, t)
				eq(at.run.start, start, `{id} run {k} at {t - start}`)
				eq(at.run.route, index, `{id} run {k} route at {t - start}`)
			end
			eq(EventClock.at(e, run.endsAt - 0.01).phase, "Active", `{id} run {k} active to its limit`)
			eq(EventClock.at(e, run.endsAt).phase, "Completed", `{id} run {k} then completed`)
		end
		for i = 1, n do
			eq(seen[i], true, `{id} route {i} comes round`)
		end
	end
	-- Westbridge's runs at half past, Maplewood's on the hour
	eq(EventClock.at(Events.byId.WestbridgeRunningClub, hour).run.start, hour + 1800, "Westbridge at :30")
	eq(EventClock.at(Events.byId.RunningClub, hour + 1).run.start, hour, "Maplewood at :00")
	-- a Studio test run can pick its route, and keeps it from the reminder to the end
	local rc = Events.byId.RunningClub
	local test0 = hour + 1000
	local turn = EventClock.routeAt(rc, test0)
	local pick = (turn :: number) % 4 + 1
	eq(EventClock.at(rc, test0 - 100, test0, pick).run.route, pick, "upcoming: the route picked")
	eq(EventClock.at(rc, test0 + 10, test0, pick).run.route, pick, "gathering: the route picked")
	local picked = Events.routeFor(rc, pick) :: Events.Route
	local active = EventClock.at(rc, test0 + 60 + picked.durationSeconds - 1, test0, pick)
	eq(active.phase == "Active" and active.run.route == pick, true, "running: its own time limit")
	eq(EventClock.at(rc, test0 + 10, test0).run.route, turn, "no pick: the run's turn")
	-- events without routes have none
	eq(EventClock.routeAt(Events.byId.EveningSocial, hour), nil, "the Evening Social")
	eq(EventClock.runAt(Events.byId.EveningSocial, hour).route, nil, "its runs")
	eq(Events.routeFor(Events.byId.EveningSocial, 1), nil, "no route")
end)

test("event notices: 5 and 1 minute before, on a job too, counted once shown (2026-12-23)", function()
	local rc = Events.byId.RunningClub
	local hour = 1797048000
	local run = EventClock.at(rc, hour - 600).run
	eq(run.start, hour, "the run")
	local before = rc.notifyBefore
	eq(before, 300, "five minutes before")
	-- the window: from :55:00 until the start, not only its first moment
	eq(EventClock.reminderOpen(before, run, hour - 301), false, "too early")
	eq(EventClock.reminderOpen(before, run, hour - 300), true, "opens at :55")
	eq(EventClock.reminderOpen(before, run, hour - 120), true, "still open at :58")
	eq(EventClock.reminderOpen(before, run, hour - 0.1), true, "until the start")
	eq(EventClock.reminderOpen(before, run, hour), false, "not once it has started")
	eq(EventClock.reminderOpen(nil, run, hour - 120), false, "an event without reminders")
	-- (2026-12-23, Julie: "a small notice for 10 sec or so and then maybe another notice 1 min
	-- before the run starts") two notices: 1 from :55, 2 from :59, none before or once it starts
	local again = rc.notifyAgain
	eq(again, 60, "and again a minute before")
	eq(EventClock.noticeDue(before, again, run, hour - 301), 0, "none before :55")
	eq(EventClock.noticeDue(before, again, run, hour - 300), 1, "the first at :55")
	eq(EventClock.noticeDue(before, again, run, hour - 61), 1, "still the first at :58:59")
	eq(EventClock.noticeDue(before, again, run, hour - 60), 2, "the second at :59")
	eq(EventClock.noticeDue(before, again, run, hour), 0, "none once it has started")
	eq(EventClock.noticeDue(before, nil, run, hour - 30), 1, "an event with one notice")
	eq(EventClock.noticeDue(nil, again, run, hour - 30), 0, "an event without reminders")
	for _, id in { "RunningClub", "WestbridgeRunningClub", "EveningSocial" } do
		local e = Events.byId[id]
		eq(e.notifyBefore == 300 and e.notifyAgain == 60, true, `{id}: 5 minutes and 1 minute before`)
	end
	eq(Events.NOTICE_SECONDS, 10, "each shows for 10 seconds")
	-- offered to everyone who can take part, on a job or not; again every NOTICE_RESEND seconds
	-- until the screen says it showed it; then never again in the run
	local R = Events.NOTICE_RESEND
	local t0 = hour - 300
	local shown, offered = {}, {}
	local function offer(players, due, t)
		return EventClock.toRemind(players, shown, offered, due, t, R)
	end
	local me = { { id = 1, on = true, free = true } }
	eq(#offer({ { id = 1, on = true, free = false } }, 1, t0), 0, "below the event's level: none")
	eq(#offer(me, 1, t0), 1, "offered at :55")
	eq(#offer(me, 1, t0 + 1), 0, "not every second")
	eq(#offer(me, 1, t0 + R), 1, "again until it's shown")
	EventClock.noticeShown(shown, 1, 1, 1)
	eq(shown[1], 1, "the screen showed the first")
	eq(#offer(me, 1, t0 + 3 * R), 0, "shown: never again")
	-- a screen can't claim a notice that isn't due, or one after the start
	EventClock.noticeShown(shown, 1, 2, 1)
	eq(shown[1], 1, "not the second before :59")
	local late = {}
	EventClock.noticeShown(late, 9, 1, 0)
	eq(late[9], nil, "nothing after the start")
	EventClock.noticeShown(late, 9, 3, 2)
	eq(late[9], nil, "no third notice")
	-- the second at :59, at once, though the first was offered moments ago
	offered[1] = { stage = 1, at = hour - 61 }
	eq(#offer(me, 2, hour - 60), 1, "the second, at once")
	EventClock.noticeShown(shown, 1, 2, 2)
	eq(#offer(me, 2, hour - 30), 0, "shown: done for the run")
	-- the first never shown when the second comes: only the second (the screen drops the first)
	local s2, o2 = {}, {}
	eq(#EventClock.toRemind(me, s2, o2, 2, hour - 50, R), 1, "the second offered")
	EventClock.noticeShown(s2, 1, 2, 2)
	eq(s2[1], 2, "and it counts for both")
	eq(#EventClock.toRemind(me, s2, o2, 2, hour - 20, R), 0, "nothing more")
	-- several players: each one separately; a switched-off one never
	local many = offer({
		{ id = 2, on = true, free = true },
		{ id = 3, on = false, free = true },
		{ id = 4, on = true, free = true },
	}, 1, t0)
	eq(#many == 2 and many[1] == 2 and many[2] == 4, true, "both players with it on")
	eq(offered[3], nil, "the switched-off player never")
	-- nothing due, nothing offered
	eq(#EventClock.toRemind(me, {}, {}, 0, hour + 5, R), 0, "after the start")
	-- the next run starts with a fresh record: everyone gets both again
	eq(#EventClock.toRemind(me, {}, {}, 1, t0 + 3600, R), 1, "next run: again")
	-- the server: on a job too, counted once the screen says so, for that run only
	local files = require("@lune/fs")
	local es = files.readFile("src/server/Services/EventService.luau")
	for _, piece in
		{
			"free = PlayerDataService.isLoaded(player)\n\t\t\t\t\tand ProgressionService.getLevel(player) >= rs.event.requires.level,",
			'FireClient(byId[id], "Reminder", rs.event.id, due, rs.run.start)',
			'if action == "Shown" then',
			"start == rs.run.start",
			"EventClock.noticeShown(rs.shown, player.UserId, on, due)",
		}
	do
		eq(es:find(piece, 1, true) ~= nil, true, `EventService: {piece:sub(1, 50)}`)
	end
	eq(es:find("not CallService.isBusy(player),", 1, true), nil, "a call or a job no longer holds it back")
	-- the screen: beside the job, after a ringing call or the reward card, said once shown
	local ec = files.readFile("src/client/Controllers/EventController.luau")
	for _, piece in
		{
			"p.IsRinging()",
			'hud:FindFirstChild("JobReward", true)',
			'Net.event("EventAction"):FireServer("Shown", first.id, first.stage, first.start)',
			"noticeButton.Visible = not atTheWheel() and not named",
			"showingUntil = t + Events.NOTICE_SECONDS",
			"string.upper(cfg.displayName)",
			"title.Text = heading",
		}
	do
		eq(ec:find(piece, 1, true) ~= nil, true, `EventController: {piece:sub(1, 50)}`)
	end
	eq(ec:find("MAPLEWOOD RUNNING CLUB", 1, true), nil, "no club's name written into the banner")
	eq(
		ec:find("banner.Visible = text ~= nil and not onJob", 1, true) ~= nil,
		true,
		"the run's banner: not on a job"
	)
end)

test("route check: in order, at a real speed, never twice", function()
	local route = {
		radius = 9,
		rise = 12,
		checkpoints = { { x = 0, z = 100 }, { x = 100, z = 100 }, { x = 100, z = 0 } },
	}
	local p = EventRoute.start(0, 0, 0)
	local function at(x, z, t)
		return EventRoute.step(route, p, x, 0, z, 0, t, 24)
	end
	-- Skipping ahead doesn't count.
	eq(at(100, 100, 30), false, "checkpoint 2 first")
	eq(p.reached, 0, "nothing yet")
	-- Teleporting there in no time doesn't count; being there at a real pace does.
	eq(at(0, 100, 0.5), false, "too fast")
	eq(at(0, 100, 10), true, "checkpoint 1")
	eq(at(0, 100, 11), false, "the same one again")
	eq(p.reached, 1, "one")
	-- Too high above the path (flying) doesn't count.
	eq(EventRoute.step(route, p, 100, 30, 100, 0, 30, 24), false, "too high")
	eq(at(100, 100, 20), true, "checkpoint 2")
	eq(EventRoute.finished(route, p), false, "not yet")
	eq(at(100, 0, 30), true, "checkpoint 3")
	eq(EventRoute.finished(route, p), true, "finished")
	eq(at(100, 0, 40), false, "nothing after the end")
	eq(math.floor(p.distance + 0.5), 300, "distance")
	-- A runner at the fastest Fitness speed (21) along the route is never refused.
	local q = EventRoute.start(0, 0, 0)
	local t = 0
	for _, cp in route.checkpoints do
		local leg = math.sqrt((cp.x - q.lastX) ^ 2 + (cp.z - q.lastZ) ^ 2)
		t += leg / 21
		eq(EventRoute.step(route, q, cp.x, 0, cp.z, 0, t, Events.MAX_SPEED), true, "fit runner")
	end
	eq(Events.MAX_SPEED > 21, true, "the check allows the top Fitness speed")
end)

test("event saves: new fields with safe defaults, no save version change", function()
	local fs = require("@lune/fs")
	local src = fs.readFile("src/server/Data/Template.luau")
	eq(src:find("EventReminders = true", 1, true) ~= nil, true, "reminders on by default")
	eq(src:find("Events = {}", 1, true) ~= nil, true, "event statistics")
	eq(src:find("Fitness = { XP = 0 }", 1, true) ~= nil, true, "Fitness XP")
	eq(Migrations.CURRENT_VERSION, 6, "no migration needed for events (6 is Level 11's banked XP)")
end)

-- Maplewood Running Club (Milestone 5A.2) ---------------------------------------------------------

local RC_LANDMARKS = {
	"the gazebo",
	"the park loop",
	"the Community Center",
	"Main Street shops",
	"Oak Ln",
	"the fountain",
}

-- 2026-12-12: the route used to go up the playground's dead-end path and back, so runners had to
-- turn right round to find the next ring. No turn on any route is sharper than a street corner.
test("running club routes: never double back", function()
	for _, entry in eachClubRoute() do
		local e, r = entry.club, entry.route
		local prev = { x = e.meetingPoint.x, z = e.meetingPoint.z }
		local route = r.checkpoints
		for i, cp in route do
			local nxt = route[i + 1]
			if nxt then
				local a1 = math.atan2(cp.z - prev.z, cp.x - prev.x)
				local a2 = math.atan2(nxt.z - cp.z, nxt.x - cp.x)
				local turn = math.deg(math.abs((a2 - a1 + math.pi) % (2 * math.pi) - math.pi))
				eq(turn <= 120, true, `{r.id} checkpoint {i}: a {math.floor(turn)}° turn`)
			end
			prev = cp
		end
	end
end)

test("running club routes: 2 minutes at most, starting and finishing at the club", function()
	for _, entry in eachClubRoute() do
		local e, r = entry.club, entry.route
		local m = e.meetingPoint
		local length = EventRoute.length(r :: any, m.x, m.z)
		eq(r.durationSeconds <= 120, true, `{r.id} 2 minutes at most`)
		-- anyone at 9 studs/s (well below walking) still finishes in time
		eq(r.durationSeconds >= length / 9, true, `{r.id} time for a slow player`)
		-- the pacers (Maplewood) finish inside the time: the lead and the sweep behind
		local p = e.pacers
		if p then
			eq(r.durationSeconds >= length / p.leadSpeed + 10, true, `{r.id} lead pacer finishes`)
			eq(r.durationSeconds >= length / p.sweepSpeed + p.sweepDelay + 10, true, `{r.id} sweep finishes`)
		end
		-- the finish ring reaches well into the meeting point's circle, and no checkpoint is a long
		-- way from the one before (a runner can always see the next ring)
		local last = r.checkpoints[#r.checkpoints]
		local d = math.sqrt((last.x - m.x) ^ 2 + (last.z - m.z) ^ 2)
		eq(d - r.radius <= m.radius - 3, true, `{r.id} finishes at {m.name}`)
		local prev = { x = m.x, z = m.z }
		for i, cp in r.checkpoints do
			eq(math.sqrt((cp.x - prev.x) ^ 2 + (cp.z - prev.z) ^ 2) <= 90, true, `{r.id} checkpoint {i} in sight`)
			prev = cp
		end
		-- named landmarks along the way, the last one the finish
		eq(type(last.name) == "string", true, `{r.id} the finish has a name`)
	end
	-- Milestone 5A.2's route, unchanged: the same length and landmarks
	local rc = Events.byId.RunningClub
	local main = Events.routeFor(rc, 2) :: any
	local length = EventRoute.length(main, rc.meetingPoint.x, rc.meetingPoint.z)
	eq(length >= 900 and length <= 1200, true, `length {math.floor(length)}`)
	local lead = length / rc.pacers.leadSpeed
	eq(lead >= 60 and lead <= 90, true, `lead pacer {math.floor(lead)} s`)
	local names = {}
	for _, cp in main.checkpoints do
		if cp.name then
			table.insert(names, cp.name)
		end
	end
	eq(table.concat(names, " > "), table.concat(RC_LANDMARKS, " > "), "landmarks")
	local first = main.checkpoints[1]
	eq(math.sqrt((first.x + 150) ^ 2 + (first.z + 108) ^ 2) <= 22, true, "starts at the fountain")
end)

-- The crosswalks each Maplewood route uses (12ad), in order.
local MAPLEWOOD_CROSSINGS = {
	ParkLoop = {},
	MainStreet = { "MapleNorth", "Shops", "MapleSouth", "MainWest" },
	Shops = { "MainWest", "MapleSouth", "Shops", "MapleNorth" },
	GreenBirch = { "MainWest", "MainWest" },
}

test("running club routes: Maplewood's roads crossed only on the crosswalks", function()
	local crosswalks = {}
	for _, c in Pedestrians.CROSSWALKS do
		crosswalks[c.id] = c
	end
	local rc = Events.byId.RunningClub
	for _, r in rc.routes :: { Events.Route } do
		local route = r.checkpoints
		local crossed = {}
		local prev = rc.meetingPoint :: any
		for i, cp in route do
			-- Main Street (z -14..14), Maple Ave (x -14..14) or Birch Ct (z 116..136), at the curb or in
			local onRoad = function(x, z)
				return math.abs(z) < 14 or math.abs(x) < 14 or (z > 116 and z < 136)
			end
			local mx, mz = (prev.x + cp.x) / 2, (prev.z + cp.z) / 2
			if cp.cross then
				local c = crosswalks[cp.cross]
				eq(c ~= nil, true, `{r.id} checkpoint {i} crosswalk {cp.cross}`)
				table.insert(crossed, cp.cross)
				-- the crossing runs along its crosswalk: between its two corners' nodes, within 3 studs
				local a, b = Pedestrians.nodes[c.a], Pedestrians.nodes[c.b]
				local cx, cz = (a[1] + b[1]) / 2, (a[2] + b[2]) / 2
				eq(
					math.abs(mx - cx) <= 3 and math.abs(mz - cz) <= 3,
					true,
					`{r.id} checkpoint {i} crosses at the paint`
				)
				eq(
					math.sqrt((cp.x - prev.x) ^ 2 + (cp.z - prev.z) ^ 2) <= 45,
					true,
					`{r.id} checkpoint {i} straight across`
				)
			else
				-- any other stretch stays off the roadway in the middle of the stretch
				eq(onRoad(mx, mz), false, `{r.id}: stretch into checkpoint {i} stays on the sidewalk`)
			end
			prev = cp
		end
		eq(table.concat(crossed, ","), table.concat(MAPLEWOOD_CROSSINGS[r.id], ","), `{r.id} crosses at`)
	end
end)

-- (12ad) Westbridge's painted crosswalks (Transport & Logistics, 2026-12-21): x and z ranges, and
-- the way across. The boulevard's asphalt is x -24..24 (z -243..-1150); Gateway Drive's z
-- -451..-419 either side of it. Westbridge has no traffic yet, so these aren't in Config/Pedestrians
-- or Config/Traffic; the routes name them for when it does.
local WESTBRIDGE_CROSSWALKS = {
	GatewayWest = { x = { -30, -24 }, z = { -451, -419 }, axis = "z" },
	GatewayEast = { x = { 24, 30 }, z = { -451, -419 }, axis = "z" },
	LoopSouth = { x = { -24, 24 }, z = { -519, -511 }, axis = "x" },
	LoopNorth = { x = { -24, 24 }, z = { -674, -666 }, axis = "x" },
	TrailCrossing = { x = { -24, 24 }, z = { -336, -326 }, axis = "x" },
}

local WESTBRIDGE_CROSSINGS = {
	Bridge = { "GatewayEast", "TrailCrossing", "GatewayWest", "LoopSouth" },
	CommonsLoop = { "LoopSouth", "LoopNorth" },
	CommonsEast = {},
	CommonsWest = { "LoopSouth", "LoopSouth" },
	Lake = { "LoopSouth", "LoopSouth" },
}

test("running club routes: Westbridge's roads crossed only on the painted crosswalks (12ad)", function()
	local function onAsphalt(x: number, z: number): boolean
		local boulevard = math.abs(x) < 24 and z < -243 and z > -1150
		local gateway = math.abs(x) >= 24 and z > -451 and z < -419
		return boulevard or gateway
	end
	local wb = Events.byId.WestbridgeRunningClub
	for _, r in wb.routes :: { Events.Route } do
		local crossed = {}
		local prev = wb.meetingPoint :: any
		for i, cp in r.checkpoints do
			local mx, mz = (prev.x + cp.x) / 2, (prev.z + cp.z) / 2
			if cp.cross then
				local c = WESTBRIDGE_CROSSWALKS[cp.cross]
				eq(c ~= nil, true, `{r.id} checkpoint {i} crosswalk {cp.cross}`)
				table.insert(crossed, cp.cross)
				-- the middle of the stretch on the paint, both ends off the asphalt, straight across
				eq(
					mx >= c.x[1] and mx <= c.x[2] and mz >= c.z[1] and mz <= c.z[2],
					true,
					`{r.id} checkpoint {i} crosses on {cp.cross}'s paint`
				)
				eq(onAsphalt(prev.x, prev.z) or onAsphalt(cp.x, cp.z), false, `{r.id} checkpoint {i} from curb to curb`)
				local dx, dz = math.abs(cp.x - prev.x), math.abs(cp.z - prev.z)
				local along, aside = if c.axis == "x" then dx else dz, if c.axis == "x" then dz else dx
				eq(along > 0 and aside <= along, true, `{r.id} checkpoint {i} straight across (45° at most)`)
			else
				-- every other stretch stays off the asphalt, at both ends and in the middle
				for _, f in { 0.25, 0.5, 0.75 } do
					local x, z = prev.x + (cp.x - prev.x) * f, prev.z + (cp.z - prev.z) * f
					eq(onAsphalt(x, z), false, `{r.id}: stretch into checkpoint {i} stays off the road`)
				end
			end
			prev = cp
		end
		eq(table.concat(crossed, ","), table.concat(WESTBRIDGE_CROSSINGS[r.id], ","), `{r.id} crosses at`)
	end
	-- none of them is one of Maplewood's (no pacers, and no traffic gives way there yet)
	for _, c in Pedestrians.CROSSWALKS do
		eq(WESTBRIDGE_CROSSWALKS[c.id], nil, `{c.id} is Maplewood's`)
	end
end)

-- (12ad) Things over a path that a checkpoint's ground, found from above (EventService and
-- EventController's groundAt), would be taken for: footprints measured in Studio, 2026-12-21, with
-- a stud to spare. The running arch's banner frame (x 61.6..62.4, 12.5 up) stopped every Westbridge
-- finish counting until the finish moved clear of it.
local OVER_THE_PATHS = {
	{ name = "the running arch (Westbridge Commons)", x = { 60.6, 63.4 }, z = { -522, -508 } },
}

test("running clubs: no checkpoint under the running arch (12ad)", function()
	for _, entry in eachClubRoute() do
		for i, cp in entry.route.checkpoints do
			for _, o in OVER_THE_PATHS do
				local under = cp.x >= o.x[1] and cp.x <= o.x[2] and cp.z >= o.z[1] and cp.z <= o.z[2]
				eq(under, false, `{entry.route.id} checkpoint {i} under {o.name}`)
			end
		end
	end
	-- the finish is just past it, the way each route comes in, and its ring still reaches it
	local wb = Events.byId.WestbridgeRunningClub
	for _, r in wb.routes :: { Events.Route } do
		local n = #r.checkpoints
		local last, before = r.checkpoints[n], r.checkpoints[n - 1]
		eq(last.z, -515, `{r.id} finishes on the loop path`)
		eq(math.abs(last.x - 62) <= 3 and math.abs(last.x - 62) < r.radius, true, `{r.id} finishes at the arch`)
		eq((last.x - 62) * (before.x - 62) < 0, true, `{r.id} finishes past the arch, not before it`)
	end
end)

test("running club pacers: two joggers from the existing people, slower than any player", function()
	local rc = Events.byId.RunningClub
	local p = rc.pacers :: any
	eq(p.leadSpeed < 16 and p.sweepSpeed < p.leadSpeed, true, "lead below base speed, sweep behind")
	eq(#p.waitSpots, 2, "two pacers")
	eq(Pedestrians.nodes[p.via] ~= nil, true, "they come by a node of the walking network")
	for i, s in p.waitSpots do
		local d = math.sqrt((s[1] - rc.meetingPoint.x) ^ 2 + (s[2] - rc.meetingPoint.z) ^ 2)
		eq(d <= rc.meetingPoint.radius, true, `wait spot {i} at the meeting point`)
	end
	-- (12ad) a route that sets off up the promenade has the pacers wait on that side of the
	-- fountain, nearer its first checkpoint than the usual spots
	for _, r in rc.routes :: { Events.Route } do
		local start = r.pacerStart
		local first = r.checkpoints[1]
		local spots = if start then start.waitSpots else p.waitSpots
		eq(start == nil or Pedestrians.nodes[start.via] ~= nil, true, `{r.id} pacers come by a node`)
		for i, s in spots do
			local d = math.sqrt((s[1] - rc.meetingPoint.x) ^ 2 + (s[2] - rc.meetingPoint.z) ^ 2)
			eq(d <= rc.meetingPoint.radius, true, `{r.id} wait spot {i} at the meeting point`)
			-- on the first checkpoint's side of the fountain (the plaza's middle, z -108)
			eq((s[2] + 108) * (first.z + 108) > 0, true, `{r.id} wait spot {i} on the way out`)
		end
	end
	eq(Events.byId.WestbridgeRunningClub.pacers, nil, "Westbridge: none yet")
	-- the neighborhood's people: still 6, one of them the jogger; both runners' bodies exist
	local total = 0
	for _, n in Districts.Maplewood.pedestrians do
		total += n
	end
	eq(total, 6, "Maplewood's people")
	eq(Districts.Maplewood.pedestrians.jogger, 1, "one jogger out at a time")
	for _, body in { "ManRunner", "WomanRunner" } do
		eq(
			Pedestrians.TEMPLATES[body] ~= nil and Pedestrians.TEMPLATES[body].roles.jogger == true,
			true,
			body
		)
	end
end)

test("running club progress: grows along the route, 100% only when the server says", function()
	for _, entry in eachClubRoute() do
		local route = entry.route :: any
		local m = entry.club.meetingPoint
		local last = 0
		for i = 0, #route.checkpoints - 1 do
			local cp = route.checkpoints[i + 1]
			local prev = if i == 0 then { x = m.x, z = m.z } else route.checkpoints[i]
			for _, f in { 0, 0.5, 1 } do
				local x, z = prev.x + (cp.x - prev.x) * f, prev.z + (cp.z - prev.z) * f
				local now = EventRoute.fraction(route, m.x, m.z, i, x, z)
				eq(now >= last - 1e-9, true, `{route.id} checkpoint {i + 1} at {f}`)
				eq(now < 1, true, `{route.id} below 100% until finished`)
				last = now
			end
		end
		eq(EventRoute.fraction(route, m.x, m.z, #route.checkpoints, m.x, m.z), 1, `{route.id} finished`)
		eq(EventRoute.nextLandmark(route, #route.checkpoints), nil, `{route.id} none after the end`)
	end
	local main = Events.routeFor(Events.byId.RunningClub, 2) :: any
	eq(EventRoute.nextLandmark(main, 0), "the gazebo", "first landmark")
	eq(EventRoute.nextLandmark(main, #main.checkpoints - 1), "the fountain", "last landmark")
end)

test("event clock: a Studio test run can be upcoming, with its reminder first", function()
	local rc = Events.byId.RunningClub
	local hour = 1797048000
	local soon = hour + 1200 -- a test run 20 minutes past the hour
	local before = EventClock.at(rc, soon - 300, soon)
	eq(before.phase, "Upcoming", "upcoming")
	eq(before.run.start, soon, "the test run is next")
	eq(EventClock.at(rc, soon + 1, soon).phase, "Gathering", "then it gathers")
	-- a test run later than the next scheduled one doesn't push that one back
	eq(EventClock.at(rc, hour + 1000, hour + 3700).run.start, hour + 3600, "the hour still comes first")
end)

-- Fitness and movement speed (Milestone 5A.3) -----------------------------------------------------

test("fitness: the approved thresholds and speeds, level by level", function()
	local approved = {
		{ 0, 16 },
		{ 100, 16.5 },
		{ 500, 17 },
		{ 1000, 17.5 },
		{ 2000, 18 },
		{ 3500, 18.5 },
		{ 5000, 19 },
		{ 7500, 19.5 },
		{ 10000, 20 },
		{ 15000, 21 },
	}
	eq(Fitness.MAX_LEVEL, 10, "ten levels")
	for level, row in approved do
		local xp, speed = row[1], row[2]
		local at = Fitness.fromXp(xp)
		eq(at.level, level, `{xp} XP`)
		eq(at.speed, speed, `level {level} speed`)
		eq(Fitness.xpForLevel(level), xp, `level {level} starts at`)
		if xp > 0 then
			local below = Fitness.fromXp(xp - 1)
			eq(below.level, level - 1, `{xp - 1} XP is still the level before`)
			eq(below.speed, approved[level - 1][2], `{xp - 1} XP speed`)
		end
	end
end)

test("fitness: XP keeps adding up past level 10, speed stops at 21", function()
	for _, xp in { 15000, 20000, 99999, 1e9 } do
		local at = Fitness.fromXp(xp)
		eq(at.level, 10, `{xp} XP level`)
		eq(at.speed, 21, `{xp} XP speed`)
		eq(at.isMax, true, "top level")
	end
	local data = { Fitness = { XP = 14990 } }
	local before, after = Fitness.addTo(data, 100)
	eq(before.level, 9, "before")
	eq(after.level, 10, "after")
	Fitness.addTo(data, 100000)
	eq(data.Fitness.XP, 115090, "kept beyond level 10")
	eq(Fitness.speedFor(data.Fitness.XP), 21, "capped")
end)

test("fitness: from Fitness XP only, never down, anything odd counts as 0", function()
	eq(Fitness.fromXp(nil).level, 1, "nil")
	eq(Fitness.fromXp(0 / 0).level, 1, "NaN")
	eq(Fitness.fromXp(-50).level, 1, "negative")
	eq(Fitness.fromXp(250).xpIntoLevel, 150, "into level 2")
	eq(Fitness.fromXp(250).xpForNext, 400, "level 2 to 3")
	local data = { Fitness = { XP = 600 } }
	for _, bad in { -100, 0, 0 / 0 } do
		local before, after = Fitness.addTo(data, bad)
		eq(after.level, before.level, `adding {bad}`)
	end
	eq(data.Fitness.XP, 600, "never goes down")
	-- an old save with no Fitness yet gets one
	local old: any = {}
	Fitness.addTo(old, 100)
	eq(old.Fitness.XP, 100, "made for an old save")
	-- a Main Street run gives exactly one level 1 -> 2 step at 100 Fitness XP; (12ad) any two runs
	-- of either club reach it
	local main = Events.routeFor(Events.byId.RunningClub, 2) :: Events.Route
	eq(Fitness.fromXp(main.rewards.fitnessXp :: number).level, 2, "one Main Street run reaches level 2")
	for _, entry in eachClubRoute() do
		local xp = entry.route.rewards.fitnessXp :: number
		eq(Fitness.fromXp(2 * xp).level >= 2, true, `two {entry.route.id} runs reach level 2`)
	end
end)

test("movement: job restriction, then vehicle, then Fitness, then 16", function()
	local fit = Fitness.speedFor(15000) -- 21
	eq(select(1, Movement.decide(nil, nil)), 16, "nothing: 16")
	eq(select(2, Movement.decide(nil, Fitness.speedFor(0))), "Default", "level 1: default")
	local s, from = Movement.decide({}, fit)
	eq(s, 21, "fitness speed")
	eq(from, "Fitness", "from fitness")
	s, from = Movement.decide({ vehicle = 26 }, fit)
	eq(s, 26, "vehicle beats fitness")
	eq(from, "Vehicle", "from vehicle")
	s, from = Movement.decide({ job = 8, vehicle = 26 }, fit)
	eq(s, 8, "a job restriction beats everything")
	eq(from, "Job", "from job")
	-- dog walking: Standard 8 and the Pro leash's 9-10, whatever the Fitness
	local leash = (Items.get("MultiDogLeash") :: any).benefits.walkSpeedByDogs :: { number }
	for _, xp in { 0, 5000, 15000 } do
		eq(
			Movement.decide({ job = DogWalks.WALK_SPEED }, Fitness.speedFor(xp)),
			DogWalks.WALK_SPEED,
			`standard walk at {xp}`
		)
		for dogs, speed in leash do
			eq(
				Movement.decide({ job = speed }, Fitness.speedFor(xp)),
				speed,
				`pro leash, {dogs} dogs, at {xp}`
			)
		end
	end
end)

test("movement: the fastest fit player is never taken for a cheat", function()
	local top = Fitness.MAX_SPEED
	eq(Events.MAX_SPEED > top * 1.1, true, "running club limit above 21 with room")
	eq(Groceries.MAX_SPEED > top * 1.1, true, "delivery limit above 21 with room")
	-- every Running Club route at 21 studs/s: every checkpoint counts the moment it's reached
	for _, entry in eachClubRoute() do
		local route = entry.route :: any
		local m = entry.club.meetingPoint
		local p = EventRoute.start(m.x, m.z, 0)
		local x, z, t = m.x, m.z, 0
		for i, cp in route.checkpoints do
			local leg = math.sqrt((cp.x - x) ^ 2 + (cp.z - z) ^ 2)
			t += leg / top
			x, z = cp.x, cp.z
			local counted = EventRoute.step(route, p, cp.x, 0, cp.z, 0, t, Events.MAX_SPEED)
			eq(counted, true, `{route.id} checkpoint {i} at 21 studs/s`)
		end
		eq(p.reached, #route.checkpoints, `{route.id} finished`)
		eq(t <= route.durationSeconds, true, `{route.id} inside its time`)
	end
end)

test("fitness: saved Fitness XP and run stats are kept by every save step", function()
	local data: any = {
		DataVersion = Migrations.CURRENT_VERSION,
		Fitness = { XP = 2350 },
		Events = {
			RunningClub = { Joined = 9, Completed = 7, Distance = 12600, LastRewarded = "RunningClub:1" },
		},
	}
	eq(Migrations.run(data), true, "loads")
	eq(data.Fitness.XP, 2350, "Fitness XP kept")
	eq(data.Events.RunningClub.Completed, 7, "runs kept")
	eq(data.Events.RunningClub.Distance, 12600, "distance kept")
	eq(Fitness.fromXp(data.Fitness.XP).level, 5, "level from XP, not from runs")
end)

-- Community app (Milestone 5A.4) -------------------------------------------------------------------

test("community app: opens at player Level 3", function()
	local app = Apps.get("Community") :: any
	eq(app ~= nil, true, "the app exists")
	eq(Apps.isUnlocked(app, 2), false, "locked at Level 2")
	eq(Apps.isUnlocked(app, 3), true, "open at Level 3")
	eq(Apps.label(app, 2), "Community\nLv 3", "the home screen shows the level")
end)

test("community app: countdown and live status", function()
	eq(Community.clock(45), "0:45", "seconds")
	eq(Community.clock(725), "12:05", "minutes")
	eq(Community.clock(3723), "1:02:03", "hours")
	eq(Community.clock(-5), "0:00", "never below 0")
	eq(Community.clock(0.2), "0:01", "rounds up")
	local rc = Events.byId.RunningClub
	local run = EventClock.runAt(rc, 7200) -- a run gathering at 2:00 UTC
	-- (12ad) the third route's turn: Main Street Shops, 1:30 to finish
	eq(run.route, 3, "2:00 UTC: route 3")
	eq(run.endsAt - run.activeAt, 90, "its own time limit")
	local after = 7200 + rc.schedule.period
	local function at(t: number)
		return Community.status(run, t, after)
	end
	eq(at(7200 - 300).label, "Upcoming", "five minutes before")
	eq(at(7200 - 300).detail, "Starts in 5:00", "its countdown")
	eq(at(7200).label, "Gathering", "the gathering")
	eq(at(7200 + 15).detail, "Run starts in 0:45", "the gathering's countdown")
	eq(at(run.activeAt).label, "In Progress", "the run")
	eq(at(run.activeAt + 30).detail, "1:00 left", "time left (1:30 allowed)")
	eq(at(run.endsAt).label, "Upcoming", "over: the next run is upcoming")
	eq(at(run.endsAt).detail, `Starts in {Community.clock(after - run.endsAt)}`, "counting to the next")
	-- the real schedule: at 1:59:30 the next run is 30 s away
	local now = EventClock.at(rc, 7200 - 30)
	eq(now.phase, "Upcoming", "the clock agrees")
	eq(Community.status(now.run, 7200 - 30, now.run.start).detail, "Starts in 0:30", "from the clock")
end)

test("community app: My Fitness at all ten levels", function()
	local base = Fitness.DEFAULT_SPEED
	local expected = {
		{ "0%", "16.5 at Level 2" },
		{ "+3.1%", "17 at Level 3" },
		{ "+6.3%", "17.5 at Level 4" },
		{ "+9.4%", "18 at Level 5" },
		{ "+12.5%", "18.5 at Level 6" },
		{ "+15.6%", "19 at Level 7" },
		{ "+18.8%", "19.5 at Level 8" },
		{ "+21.9%", "20 at Level 9" },
		{ "+25%", "21 at Level 10" },
		{ "+31.3%", "All speeds unlocked" },
	}
	for level, step in Fitness.LEVELS do
		local card = Community.fitness(step.xp, Fitness.fromXp(step.xp), Fitness.LEVELS, base)
		eq(card.level, level, `level at {step.xp} XP`)
		eq(card.speed, Community.speed(step.speed), `speed at level {level}`)
		eq(card.faster, expected[level][1], `percent at level {level}`)
		eq(card.nextUnlock, expected[level][2], `next unlock at level {level}`)
		eq(card.fraction, if level == 10 then 1 else 0, `bar starts empty at level {level}`)
		eq(card.totalXp, Community.number(step.xp), `total XP at level {level}`)
		local nextStep = Fitness.LEVELS[level + 1]
		if nextStep then
			-- halfway between this level's threshold and the next one's
			local mid = step.xp + (nextStep.xp - step.xp) / 2
			local half = Community.fitness(mid, Fitness.fromXp(mid), Fitness.LEVELS, base)
			eq(half.fraction, 0.5, `halfway bar at level {level}`)
			eq(
				half.progress,
				`{Community.number(mid - step.xp)} / {Community.number(nextStep.xp - step.xp)} XP to Level {level + 1}`,
				`progress text at level {level}`
			)
			local below = nextStep.xp - 1
			local almost = Community.fitness(below, Fitness.fromXp(below), Fitness.LEVELS, base)
			eq(almost.level, level, `1 XP short of level {level + 1}`)
			eq(almost.fraction < 1, true, `bar not full 1 XP short of level {level + 1}`)
		end
	end
	eq(Community.speed(17.5), "17.5", "half speeds")
	eq(Community.speed(18), "18", "whole speeds")
end)

test("community app: the top Fitness level keeps counting XP", function()
	local base = Fitness.DEFAULT_SPEED
	for _, xp in { 15000, 15100, 99999 } do
		local card = Community.fitness(xp, Fitness.fromXp(xp), Fitness.LEVELS, base)
		eq(card.isMax, true, `max at {xp}`)
		eq(card.level, 10, `level 10 at {xp}`)
		eq(card.fraction, 1, `full bar at {xp}`)
		eq(card.speed, "21", `top speed at {xp}`)
		eq(card.totalXp, Community.number(xp), `total shown at {xp}`)
	end
	eq(Community.number(99999), "99,999", "commas")
	eq(Community.number(1350), "1,350", "commas")
	eq(Community.number(100), "100", "no comma")
end)

test("community app: runs and distance come from the saved event statistics", function()
	local views = {
		{ id = "RunningClub", kind = "Route", stats = { completed = 3, distance = 3150, joined = 4 } },
		{ id = "CycleClub", kind = "Route", stats = { completed = 1, distance = 2000 } },
		{ id = "Market", kind = "Attend", stats = { completed = 5, distance = 0 } }, -- not a run
		{ id = "Broken", kind = "Route" }, -- no stats yet
		"junk",
	}
	local runs, distance = Community.runTotals(views)
	eq(runs, 4, "runs over Route events only")
	eq(distance, 5150, "distance over Route events only")
	eq(Community.runTotals({}), 0, "none")
	eq(Community.distance(0), "0 m", "nothing yet")
	eq(Community.distance(1050), "294 m", "one run")
	eq(Community.distance(10000), "2.8 km", "kilometres")
	eq(Community.minutes(300), "5 min", "reminder time")
	eq(Community.minutes(120), "2 min", "run time")
	eq(Community.minutes(90), "90 s", "odd seconds")
	eq(Community.reminderTimes(300, nil), "5 min", "one reminder")
	eq(Community.reminderTimes(300, 60), "5 min and 1 min", "two reminders")
end)

test("community app: every event has its listing, and reminders are saved per event", function()
	for _, event in Events.LIST do
		eq(type(event.icon), "string", `{event.id} icon`)
		eq(type(event.blurb) == "string" and #event.blurb > 0, true, `{event.id} blurb`)
		eq(
			event.image == nil or string.match(event.image, "^rbxassetid://%d+$") ~= nil,
			true,
			`{event.id} image`
		)
	end
	local fs = require("@lune/fs")
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find("RemindersOff = {},", 1, true) ~= nil, true, "the save has the reminder switches")
	local service = fs.readFile("src/server/Services/EventService.luau")
	eq(service:find('action == "Remind" and Events.byId[eventId]', 1, true) ~= nil, true, "only real events")
	eq(
		service:find("and remindersOn(data, rs.event.id)", 1, true) ~= nil,
		true,
		"reminders honour the switch"
	)
	-- still one reward per run: the run key is checked and saved in the same update
	eq(service:find("if stats.LastRewarded == rs.key then", 1, true) ~= nil, true, "no second reward")
end)

-- Achievements (Milestone 5A.5) -------------------------------------------------

local function saveWithRuns(runs: number?, extra: { [string]: any }?): { [string]: any }
	local data: { [string]: any } = {
		Events = if runs then { RunningClub = { Joined = runs, Completed = runs, Distance = 0 } } else {},
		Fitness = { XP = 0 },
		Achievements = {},
	}
	for k, v in extra or {} do
		data[k] = v
	end
	return data
end

test("achievements: the seven Running Club medals, configured in full", function()
	local expected = {
		{ "First Steps", 1, "Bronze" },
		{ "Neighborhood Runner", 5, "Bronze" },
		{ "Dedicated Runner", 15, "Silver" },
		{ "Maplewood Athlete", 30, "Silver" },
		{ "Running Club Champion", 50, "Gold" },
		{ "Maplewood Legend", 100, "Gold" },
		{ "Elite Athlete", 150, "Elite" },
	}
	local medals = {}
	for _, a in Achievements.LIST do
		if a.group == "Running Club" then
			table.insert(medals, a)
		end
	end
	eq(#medals, #expected, "how many medals")
	eq(
		#Achievements.LIST,
		#expected + 15,
		"and Maplewood Professional (7.5), the three Community ones (8.2), Skilled and Expert (9.1), two certificate ones (9.3), Known Around Westbridge (Level 11), the six work medals"
	)
	local categories = {}
	for _, c in Achievements.CATEGORIES do
		categories[c.id] = true
	end
	for _, id in { "Career", "Business", "Fitness", "Community", "Wealth", "Lifestyle", "Exploration" } do
		eq(categories[id], true, `category {id}`)
	end
	for i, a in medals do
		eq(a.name, expected[i][1], `name {i}`)
		eq(a.requirement.count, expected[i][2], `{a.name} runs`)
		eq(a.requirement.stat, "RunningClubRuns", `{a.name} counts finished runs`)
		eq(a.rarity, expected[i][3], `{a.name} rarity`)
		eq(a.category, "Fitness", `{a.name} category`)
		eq(Achievements.byId[a.id], a, `{a.name} lookup`)
		eq(Achievements.RARITIES[a.rarity] ~= nil, true, `{a.name} medal style`)
		eq(
			type(a.icon) == "string" and type(a.emblem) == "string" and #a.description > 0,
			true,
			`{a.name} text`
		)
		eq(a.rewards == nil or #a.rewards == 0, true, `{a.name}: recognition only`)
		eq(AchievementLogic.STATS[a.requirement.stat] ~= nil, true, `{a.name} statistic exists`)
	end
	eq(Achievements.RARITIES.Elite.name, "Platinum", "the elite medal is platinum")
end)

test("achievements: every threshold unlocks exactly at its count, once", function()
	local data = saveWithRuns(0)
	local all: { string } = {}
	for runs = 0, 160 do
		data.Events.RunningClub.Completed = runs
		local new = AchievementLogic.unlock(data, Achievements.LIST, 1000 + runs, false)
		for _, id in new do
			table.insert(all, `{id}@{runs}`)
		end
	end
	eq(
		table.concat(all, " "),
		"RunFirstSteps@1 RunNeighborhoodRunner@5 RunDedicatedRunner@15 RunMaplewoodAthlete@30 RunClubChampion@50 RunMaplewoodLegend@100 RunEliteAthlete@150",
		"unlock order"
	)
	eq(data.Achievements.RunFirstSteps.At, 1001, "unlock time kept")
	eq(data.Achievements.RunEliteAthlete.At, 1150, "elite time")
	eq(data.Achievements.RunFirstSteps.Backfilled, nil, "earned live")
	-- checking again changes nothing
	eq(#AchievementLogic.unlock(data, Achievements.LIST, 9999, false), 0, "no duplicates")
	eq(data.Achievements.RunFirstSteps.At, 1001, "original time kept")
end)

test("achievements: never lost, even if the statistic goes down", function()
	local data = saveWithRuns(20)
	AchievementLogic.unlock(data, Achievements.LIST, 50, false)
	data.Events.RunningClub.Completed = 0
	eq(#AchievementLogic.unlock(data, Achievements.LIST, 60, false), 0, "nothing new")
	eq(data.Achievements.RunDedicatedRunner.At, 50, "still owned")
	local n = AchievementLogic.summary(Achievements.LIST, data.Achievements)
	eq(n, 3, "still three")
end)

test("achievements: past runs are credited once, marked as past progress", function()
	local data = saveWithRuns(37) -- a save from before achievements
	data.Achievements = nil -- Reconcile adds it; the rules cope without it too
	local new = AchievementLogic.unlock(data, Achievements.LIST, 777, true)
	eq(
		table.concat(new, ","),
		"RunFirstSteps,RunNeighborhoodRunner,RunDedicatedRunner,RunMaplewoodAthlete",
		"credited"
	)
	eq(data.Achievements.RunMaplewoodAthlete.Backfilled, true, "marked")
	eq(#AchievementLogic.unlock(data, Achievements.LIST, 800, true), 0, "a second join credits nothing")
	eq(AchievementLogic.backfillText({ "First Steps" }), "First Steps unlocked for your past progress", "one")
	eq(
		AchievementLogic.backfillText(new),
		"4 achievements unlocked for your past progress",
		"one notice for four"
	)
end)

test("achievements: only finished Running Club runs count, never Fitness", function()
	-- maximum Fitness, lots of player XP, joined runs and other events: no medal
	local data = saveWithRuns(nil, {
		Fitness = { XP = 99999 },
		TotalXP = 50000,
		Events = {
			RunningClub = { Joined = 40, Completed = 0, Distance = 0 },
			MorningYoga = { Joined = 9, Completed = 9, Distance = 0 },
		},
	})
	eq(#AchievementLogic.unlock(data, Achievements.LIST, 1, false), 0, "nothing for Fitness XP or joining")
	eq(AchievementLogic.stats(data).RunningClubRuns, 0, "the statistic")
	-- bad values are read as nothing
	data.Events.RunningClub.Completed = "12" :: any
	eq(AchievementLogic.stats(data).RunningClubRuns, 0, "text")
	data.Events.RunningClub.Completed = 0 / 0
	eq(AchievementLogic.stats(data).RunningClubRuns, 0, "NaN")
	eq(AchievementLogic.stats({}).RunningClubRuns, 0, "empty save")
end)

test("achievements: both Running Clubs' runs count (12ad)", function()
	-- Julie, 2026-12-21: Westbridge runs count towards the Running Club achievements and
	-- RunClubChampion; each club keeps its own record in the save
	local data = saveWithRuns(3, {
		Events = {
			RunningClub = { Joined = 3, Completed = 3, Distance = 0, Together = 1 },
			WestbridgeRunningClub = { Joined = 2, Completed = 2, Distance = 0, Together = 2 },
		},
	})
	local s = AchievementLogic.stats(data)
	eq(s.RunningClubRuns, 5, "3 in Maplewood and 2 in Westbridge")
	eq(s.RunsTogether, 3, "runs together in either")
	eq(s.CommunityActivities, 1, "a run in either club is the running activity, once")
	AchievementLogic.unlock(data, Achievements.LIST, 100, false)
	eq(data.Achievements.RunNeighborhoodRunner ~= nil, true, "5 runs: Neighborhood Runner")
	-- a Westbridge run alone is a first run
	local only = saveWithRuns(nil, { Events = { WestbridgeRunningClub = { Joined = 1, Completed = 1, Distance = 0 } } })
	AchievementLogic.unlock(only, Achievements.LIST, 200, false)
	eq(only.Achievements.RunFirstSteps ~= nil, true, "First Steps from a Westbridge run")
	eq(Achievements.byId.RunFirstSteps.description, "Finish your first Running Club run.", "First Steps' words")
	eq(Achievements.byId.RunClubChampion.requirement.stat, "RunningClubRuns", "the Champion counts both clubs")
	-- the profile card's runs: both clubs
	local card = PublicProfile.build({ Events = data.Events }, {
		userId = 1,
		name = "a",
		displayName = "A",
		level = 11,
		title = "",
		fitnessLevel = 1,
		skills = {},
		jobs = {},
		achievementIds = {},
		achievementsTotal = 0,
		summary = function()
			return {}
		end,
	} :: any)
	eq(card.fitness.runs, 5, "the profile's runs, both clubs")
end)

test("achievements: progress, completion and the client's view", function()
	local five = Achievements.byId.RunNeighborhoodRunner
	local p = AchievementLogic.progress(five, { RunningClubRuns = 3 })
	eq(p.text, "3 / 5 runs", "text")
	eq(p.left, 2, "left")
	eq(p.fraction, 0.6, "fraction")
	eq(
		AchievementLogic.progress(Achievements.byId.RunFirstSteps, { RunningClubRuns = 0 }).text,
		"0 / 1 run",
		"one run"
	)
	eq(AchievementLogic.progress(five, { RunningClubRuns = 40 }).current, 5, "capped")
	local function pct(n: number): number
		local owned = {}
		for i = 1, n do
			owned[Achievements.LIST[i].id] = true
		end
		local _, _, percent = AchievementLogic.summary(Achievements.LIST, owned)
		return percent
	end
	-- 22 achievements since the six work medals (2026-12-23)
	eq(#Achievements.LIST, 22, "how many")
	eq(pct(0), 0, "0 of 22")
	eq(pct(1), 5, "1 of 22")
	eq(pct(11), 50, "11 of 22")
	eq(pct(21), 95, "21 of 22")
	eq(pct(22), 100, "all")
	local data = saveWithRuns(6)
	AchievementLogic.unlock(data, Achievements.LIST, 123, false)
	local view = AchievementLogic.view(data, Achievements.LIST)
	eq(view.loaded, true, "loaded")
	eq(view.owned.RunNeighborhoodRunner.at, 123, "owned time")
	eq(view.owned.RunNeighborhoodRunner.backfilled, false, "not backfilled")
	eq(view.owned.RunDedicatedRunner, nil, "not owned")
	eq(view.stats.RunningClubRuns, 6, "statistic")
	eq(view.owned ~= data.Achievements, true, "a copy, not the save")
end)

test("achievements: saved, checked after each confirmed run, and nothing paid", function()
	local fs = require("@lune/fs")
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find("Achievements = {},", 1, true) ~= nil, true, "the save has achievements")
	local events = fs.readFile("src/server/Services/EventService.luau")
	local rewardAt = events:find("local function reward(", 1, true)
	local checkAt = events:find("AchievementService.check(player)", 1, true)
	local givenAt = events:find("if given then", 1, true)
	eq(
		rewardAt ~= nil and checkAt ~= nil and givenAt ~= nil and checkAt > givenAt,
		true,
		"checked after a reward"
	)
	local service = fs.readFile("src/server/Services/AchievementService.luau")
	for _, word in { "Cash", "Fitness", "Stars", "SkillXP", "WalkSpeed", "MarketplaceService" } do
		eq(service:find(word, 1, true), nil, `the service never touches {word}`)
	end
	-- (7.5) it reads TotalXP for the level, never changes it
	eq(service:find("TotalXP +=", 1, true), nil, "never adds XP")
	eq(service:find("TotalXP =", 1, true), nil, "never sets XP")
	eq(service:find("run(player, true)", 1, true) ~= nil, true, "past progress checked on joining")
end)

-- Vehicles (Milestone 6.1) ------------------------------------------------------------------------

test("vehicles: the Cruiser Bicycle, $300 at level 5, 26 studs/s, the Garage at level 5", function()
	local bike = Vehicles.byId.CruiserBicycle
	eq(bike ~= nil, true, "the bike is a vehicle")
	local item = Items.get("CruiserBicycle") :: any
	eq(item.price, 300, "price")
	eq(item.requires.level, 5, "level")
	eq(item.slot, "Transport", "slot")
	eq(bike.speed, 26, "speed")
	eq(bike.speed, item.benefits.travelSpeed, "the catalog says the same speed")
	eq(bike.kind, "Bicycle", "kind")
	eq(bike.mount, "Carried", "carried by the rider")
	local garage
	for _, app in Apps.LIST do
		if app.id == "Garage" then
			garage = app
		end
	end
	eq(garage and garage.unlockLevel, 5, "the Garage app")
	-- every vehicle is an item in the Transport slot, and its limit is its speed plus the margin
	for _, v in Vehicles.LIST do
		local it = Items.get(v.id) :: any
		eq(it ~= nil and it.slot == "Transport", true, `{v.id} is a Transport item`)
		eq(v.limit, v.speed + Vehicles.MARGIN, `{v.id} limit`)
		eq(v.speed > Fitness.MAX_SPEED, true, `{v.id} is faster than top Fitness`)
	end
end)

test("vehicles: each one says how riding looks and sounds (Phase 6.2)", function()
	for _, v in Vehicles.LIST do
		eq(
			type(v.animations.ride) == "string" and v.animations.ride:match("^rbxassetid://%d+$") ~= nil,
			true,
			`{v.id} ride animation`
		)
		eq(
			type(v.animations.stop) == "string" and v.animations.stop:match("^rbxassetid://%d+$") ~= nil,
			true,
			`{v.id} stop animation`
		)
		eq(v.animations.paceAt > 0 and v.animations.paceAt <= v.speed, true, `{v.id} pedaling pace speed`)
		eq(v.sounds.roll:match("^rbxassetid://%d+$") ~= nil, true, `{v.id} rolling sound`)
		eq(v.sounds.freewheel:match("^rbxassetid://%d+$") ~= nil, true, `{v.id} freewheel sound`)
		-- a slight lean only, and a seat that stays near the ground
		eq(v.leanDegrees > 0 and v.leanDegrees <= 12, true, `{v.id} lean is slight`)
		eq(v.seatRaise >= 0 and v.seatRaise <= 2, true, `{v.id} seat raise`)
	end
end)

test("vehicles: the bicycle fits its rider's legs (playtest 2026-12-13)", function()
	local bike = Vehicles.byId.CruiserBicycle
	local r = bike.rider :: any
	eq(r ~= nil, true, "the bicycle says where its rider sits")
	-- the saddle is above the cranks, the grips ahead of the saddle, the ground under it all
	eq(r.saddle[2] > r.crank[2] + r.crankRadius and r.grip[3] < r.saddle[3], true, "saddle, cranks and grips")
	eq(r.ground < r.crank[2] - r.crankRadius, true, "the pedals clear the ground")
	eq(r.leanDegrees > 0 and r.leanDegrees <= 35, true, "a modest forward lean")
	-- a standard avatar (legs about 2 studs) gets a smaller bike; long legs the full size
	local standard = Vehicles.fitScale(bike, 2)
	eq(standard > 0.6 and standard < 0.8, true, `standard legs: {standard}`)
	eq(Vehicles.fitScale(bike, 2.4) > standard, true, "longer legs, a bigger bike")
	eq(Vehicles.fitScale(bike, 6), Vehicles.FIT.max, "never over its full size")
	eq(Vehicles.fitScale(bike, 0.5), Vehicles.FIT.min, "never under the smallest")
	eq(Vehicles.fitScale(bike, 0), 1, "no R15 legs: full size")
	-- the bottom pedal is within the legs' reach at the fitted size
	local drop = (r.saddle[2] - (r.crank[2] - r.crankRadius)) * standard
	eq(drop <= 2 * Vehicles.FIT.legReach + 1e-6, true, "the feet reach the lowest pedal")
end)

test("vehicles: the riding pose comes from server IKControls, not client-only animations", function()
	local files = require("@lune/fs")
	local server = files.readFile("src/server/Services/VehicleService.luau")
	local client = files.readFile("src/client/Controllers/VehicleController.luau")
	eq(server:find('Instance.new("IKControl")', 1, true) ~= nil, true, "the server makes IKControls")
	eq(server:find("table.insert(s.welds, ik)", 1, true) ~= nil, true, "they go when the rider gets off")
	eq(client:find("LoadAnimation", 1, true), nil, "no client-only riding animation (unseen by others)")
	eq(client:find("RidePedalLeft", 1, true) ~= nil, true, "every screen turns the pedals")
end)

test("vehicles: riding sets the speed, Fitness never changes it, getting off gives Fitness back", function()
	local bike = Vehicles.byId.CruiserBicycle
	local topFitness = Fitness.MAX_SPEED
	eq(Movement.decide({ vehicle = bike.speed }, topFitness), 26, "riding at top Fitness")
	eq(Movement.decide({ vehicle = bike.speed }, nil), 26, "riding at no Fitness")
	local _, from = Movement.decide({ vehicle = bike.speed }, topFitness)
	eq(from, "Vehicle", "the mode is Vehicle")
	eq(Movement.decide({}, 18), 18, "off the bike: Fitness speed again")
	eq(Movement.decide({ job = 8, vehicle = bike.speed }, 20), 8, "a job's pace still comes first")
end)

test("vehicles: anti-cheat limit by movement mode, never raised for walking", function()
	local bike = Vehicles.byId.CruiserBicycle
	eq(VehicleRules.limitFor(nil, Vehicles.WALK_LIMIT), 24, "walking")
	eq(VehicleRules.limitFor(bike.limit, Vehicles.WALK_LIMIT), 30, "on the bike")
	eq(Vehicles.WALK_LIMIT, Events.MAX_SPEED, "the run's walking limit")
	eq(Vehicles.WALK_LIMIT, Groceries.MAX_SPEED, "the deliveries' walking limit")
	eq(Vehicles.WALK_LIMIT > Fitness.MAX_SPEED, true, "walking's limit is above top Fitness")
end)

test("vehicles 11.5: every entry is complete, and a future van or car fits the same rules", function()
	for _, v in Vehicles.LIST do
		local ok, why = Vehicles.check(v)
		eq(ok, true, `{v.id} is complete ({why})`)
		eq(v.speed > Fitness.MAX_SPEED, true, `{v.id} is faster than the fastest walk`)
	end
	eq(Vehicles.byId.CruiserBicycle.class, "Personal", "the bike is personal transport")
	eq(Vehicles.byId.CruiserBicycle.seats, 1, "one rider")
	-- a commercial van as Westbridge would add it (not in the game): the same checks pass, it gets the
	-- vehicle's own anti-cheat limit, and its load space comes from Config/Cargo's BUILT_IN
	local van = table.clone(Vehicles.byId.CruiserBicycle) :: any
	van.id, van.kind, van.mount, van.class, van.seats = "TestVan", "Commercial", "Seated", "Commercial", 2
	van.speed, van.limit = 40, 40 + Vehicles.MARGIN
	eq((Vehicles.check(van)), true, "a van entry passes")
	eq(VehicleRules.limitFor(van.limit, Vehicles.WALK_LIMIT), 44, "its own limit")
	local Cargo = require("../src/shared/Util/Cargo")
	local CargoConfig = require("../src/shared/Config/Cargo")
	CargoConfig.BUILT_IN.TestVan = 12
	eq(Cargo.capacity("TestVan", nil), 12, "built-in load space, no accessories needed")
	CargoConfig.BUILT_IN.TestVan = nil
	-- what's refused
	local bad = table.clone(van)
	bad.limit = 99
	eq(select(2, Vehicles.check(bad)), "limit", "a limit that isn't speed + margin")
	bad = table.clone(van)
	bad.class = "Fleet"
	eq(select(2, Vehicles.check(bad)), "class", "an unknown class")
	bad = table.clone(van)
	bad.seats = 0
	eq(select(2, Vehicles.check(bad)), "seats", "no seats")
	-- one place sets every player's speed, and the limit follows the mode the server chose
	local movement = require("@lune/fs").readFile("src/server/Services/MovementService.luau")
	eq(movement:find("function MovementService.limitFor", 1, true) ~= nil, true, "one limit lookup")
end)

test("vehicles: who can ride, and when", function()
	local function sit(over: { [string]: any }?): any
		local s: { [string]: any } = {
			loaded = true,
			owns = true,
			level = 5,
			unlockLevel = 5,
			alive = true,
			job = nil,
			onEvent = false,
		}
		for k, v in over or {} do
			s[k] = v
		end
		return s
	end
	local function why(over: { [string]: any }?): string
		local ok, reason = VehicleRules.canRide(sit(over))
		return if ok then "ok" else reason :: string
	end
	eq(why(), "ok", "an owner at level 5")
	eq(why({ owns = false }), "NotOwned", "not owned (someone else's bike)")
	eq(why({ level = 4 }), "Level", "below level 5")
	eq(why({ loaded = false }), "NotLoaded", "save loading")
	eq(why({ alive = false }), "Dead", "dead")
	-- (Q-T6, 2026-12-19) never on the bike while seated: in a pickup it would ride along
	eq(why({ seated = true }), "Seated", "seated in a vehicle")
	eq(why({ seated = false }), "ok", "not seated")
	eq(VehicleRules.message("Seated"), "Get out of the vehicle first", "seated message")
	eq(why({ onEvent = true }), "Event", "the Running Club is on foot")
	eq(why({ job = { phase = "Travel" } }), "ok", "riding to a job")
	eq(why({ job = { phase = "Working" } }), "Working", "off for the work")
	-- (2026-12-14, your call) a single delivery is ridden all the way, like a route: VehicleService
	-- gives it no onFoot and `rides`, at the counter and on the way to the door
	eq(why({ job = { phase = "Travel" } }), "ok", "ride to the shop's counter")
	eq(why({ job = { phase = "Working", rides = true } }), "ok", "ride the bag to the door")
	local vs = require("@lune/fs").readFile("src/server/Services/VehicleService.luau")
	eq(why({ job = { phase = "Working", onFoot = "DogWalk" } }), "DogWalk", "dog walks are walked")
	eq(why({ job = { phase = "Working", onFoot = "Mowing" } }), "Mowing", "mowing is walked")
	-- every job is ridden to; deliveries (single or route) are ridden all the way
	eq(
		vs:find(
			'onFoot = if JobService%.isDelivery%(job%)%s+then nil%s+elseif job%.phase == "Travel" then nil'
		) ~= nil,
		true,
		"VehicleService: no on-foot rule on the way to any job, nor for any delivery"
	)
	eq(vs:find("rides = JobService%.isRidden%(job%)") ~= nil, true, "VehicleService: every delivery rides")
	-- (Level 12) isRidden: every delivery, or the step of a job's own stops (event serving's trays)
	local ridden = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	eq(
		ridden:find("function JobService%.isRidden%(job: Job%): boolean%s+if JobService%.isDelivery%(job%) then%s+return true") ~= nil,
		true,
		"JobService.isRidden: every delivery rides"
	)
	eq(ridden:find("return step ~= nil and step%.stops ~= nil") ~= nil, true, "isRidden: a step of the job's own stops")
	-- the bag is handed over on foot (the server refuses it from the bike), and its minimum time is
	-- at the fastest vehicle's limit
	local js = require("@lune/fs").readFile("src/server/Services/JobService.luau")
	eq(
		js:find('not job%.parcels and step%.kind == "Drop" and vehicleCheck%(player%)') ~= nil,
		true,
		"JobService: a single delivery's bag isn't handed over from the bike"
	)
	eq(
		js:find("job%.minSeconds = DeliveryRoute%.minSeconds%(%(at %- from%)%.Magnitude, fastest%)") ~= nil,
		true,
		"JobService: a single delivery's minimum time is at bike speed"
	)
	-- the on-foot jobs are real jobs, and every delivery job starts with a Delivery route
	for jobId, kind in Vehicles.ON_FOOT do
		eq(Jobs[jobId] ~= nil, true, `{jobId} is a job`)
		eq(VehicleRules.message(kind) ~= "Not right now", true, `{kind} has a message`)
	end
	local deliveries = 0
	for _, job in Jobs :: any do
		if type(job) == "table" and job.steps and job.steps[1] and job.steps[1].route == "Delivery" then
			deliveries += 1
		end
	end
	eq(deliveries >= 3, true, "grocery, hardware and Threads deliveries found")
	eq(VehicleRules.message("Event"), "The run is on foot", "message")
end)

test("vehicles: parking only somewhere safe", function()
	local good = {
		ground = true,
		upright = 1,
		road = false,
		roofed = false,
		doorDistance = 50,
		inWorkArea = false,
		blocked = false,
	}
	local function why(over: { [string]: any }): string
		local spot = table.clone(good) :: any
		for k, v in over do
			spot[k] = v
		end
		local ok, reason = VehicleRules.spotOk(spot, Vehicles.PARK)
		return if ok then "ok" else reason :: string
	end
	eq(why({}), "ok", "open sidewalk")
	eq(why({ ground = false }), "NoGround", "no ground")
	eq(why({ upright = 0.7 }), "Slope", "a slope")
	eq(why({ roofed = true }), "Indoors", "indoors")
	eq(why({ road = true }), "Road", "the road")
	eq(why({ doorDistance = 5 }), "Doorway", "a doorway")
	eq(why({ inWorkArea = true }), "WorkArea", "someone's work area")
	eq(why({ blocked = true }), "Blocked", "something in the way")
	-- (Q-T6, 2026-12-19) a bike was seen floating where a pickup had been: never on, in or under a
	-- motor vehicle, and only on ground within a step of the rider's feet
	eq(why({ byVehicle = true }), "Vehicle", "on, in or under a motor vehicle")
	eq(Vehicles.PARK.maxStep, 2, "a step of 2 at most")
	eq(why({ step = 1.5 }), "ok", "up a curb")
	eq(why({ step = -1.5 }), "ok", "down a curb")
	eq(why({ step = 4.2 }), "Step", "a pickup's bed or a roof")
	eq(why({ step = -3 }), "Step", "well below the rider")
	eq(why({ step = nil }), "ok", "no rider to measure from (getting it out)")
	local fs = require("@lune/fs")
	local vsrc = fs.readFile("src/server/Services/VehicleService.luau")
	local dsrc = fs.readFile("src/server/Services/DrivingService.luau")
	for _, c in
		{
			{ vsrc, "seated = humanoid ~= nil and humanoid%.SeatPart ~= nil", "bike: seated from the seat" },
			{ vsrc, "spot%.step = ground%.Y %- feet", "bike: the step from the rider's feet" },
			{ vsrc, "spot%.byVehicle = byVehicle%(", "bike: parked clear of motor vehicles" },
			{
				vsrc,
				'elseif sit%.seated then%s+return false, VehicleRules%.message%("Seated"%)',
				"bike: not brought seated",
			},
			{ vsrc, "GetPartBoundsInBox%(box, size %+", "bike: motor vehicles found round the spot" },
			-- (the Driving and DrivingSeat attributes were removed 2026-12-19: see "getting in and the
			-- bike's mounting never fail on a player's full attributes")
			{
				dsrc,
				"if VehicleService%.isRiding%(player%) then%s+%-%-[^\n]*%s+local _, put = VehicleService%.getOff%(player%)",
				"driving: bike off first",
			},
			-- (Julie, 2026-12-19) no safe spot sends the bike back to the Garage, and the player is told
			{
				dsrc,
				"local _, put = VehicleService%.getOff%(player%)%s+if put then%s+notice%(player, put%)",
				"driving: the bike's back-in-the-Garage message is shown",
			},
		}
	do
		eq(c[1]:find(c[2]) ~= nil, true, c[3])
	end
	-- the places tried: all within the parking ring, the player's right side first
	local ring = VehicleRules.ring(Vehicles.PARK.nearest, Vehicles.PARK.farthest)
	eq(#ring >= 36, true, "enough places tried")
	for _, o in ring do
		local d = math.sqrt(o.x * o.x + o.z * o.z)
		eq(d >= Vehicles.PARK.nearest - 1e-6 and d <= Vehicles.PARK.farthest + 1e-6, true, "within the ring")
	end
	eq(ring[1].x > 0 and math.abs(ring[1].z) < 1e-6, true, "right side first")
end)

test("vehicles: the service guards ownership, one vehicle out, the run on foot", function()
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/VehicleService.luau")
	for _, needle in
		{
			"InventoryService.owns", -- ownership from the saved inventory
			"EventService.isTakingPart", -- the run is on foot
			"JobService.getJob", -- jobs and deliveries
			"MovementService.setVehicleSpeed(player, vehicle.speed, vehicle.limit)", -- speed and limit
			"MovementService.setVehicleSpeed(player, nil)", -- back to Fitness speed
			"part.CanCollide = false", -- blocks nothing
			"s.model or build(", -- the same model reused, never a second one
		}
	do
		eq(service:find(needle, 1, true) ~= nil, true, needle)
	end
	for _, word in { "Cash", "TotalXP", "Stars", "SkillXP", "MarketplaceService", "SetNetworkOwner" } do
		eq(service:find(word, 1, true), nil, `the service never touches {word}`)
	end
	local item = Items.get("CruiserBicycle") :: any
	eq(item.available, true, "on sale with the Garage app (Phase 6.3)")
end)

-- Level unlocks ---------------------------------------------------------------------------------

local function unlockEntries()
	return Unlocks.build({
		apps = Apps.LIST,
		items = Items.LIST,
		isItemTierActive = Items.tierOpen,
		jobs = Jobs,
		npcs = NPCs,
		events = Events.LIST,
		milestones = Milestones.LIST,
	})
end

local function keysOf(list: { any }): { [string]: any }
	local out = {}
	for _, e in list do
		out[e.key] = e
	end
	return out
end

test("unlocks: built from every config, keys unique, each seen in a real app", function()
	local entries = unlockEntries()
	local seen = {}
	for _, e in entries do
		eq(seen[e.key], nil, `duplicate {e.key}`)
		seen[e.key] = true
		eq(Apps.get(e.app) ~= nil, true, `{e.key} opens a real app ({e.app})`)
		eq(type(e.level) == "number" and e.level >= 1, true, `{e.key} level`)
	end
	eq(seen["App:Shopping"], true, "apps")
	eq(seen["Item:CruiserBicycle"], true, "vehicles")
	eq(seen["Job:CarWash"], true, "jobs")
	eq(seen["Event:RunningClub"], true, "events")
	-- sorted by level
	for i = 2, #entries do
		eq(entries[i - 1].level <= entries[i].level, true, "by level")
	end
end)

test("unlocks: only what's really in the game is announced", function()
	local open = keysOf(Unlocks.openAt(unlockEntries(), 99))
	eq(open["App:Skills"] ~= nil, true, "Skills is announced (Milestone 7.5)")
	eq(open["Milestone:MaplewoodProfessional"] ~= nil, true, "so is Maplewood Professional")
	eq(open["App:Messages"] ~= nil, true, "Messages is announced (Milestone 7.4)")
	eq(open["App:Garage"] ~= nil, true, "the Garage is announced (Milestone 6.3)")
	eq(open["Item:CruiserBicycle"] ~= nil, true, "so is the bike")
	for _, item in Items.LIST do
		if Items.isStandard(item) then
			eq(open[`Item:{item.id}`], nil, `free {item.id} isn't news`)
		end
	end
	for key, e in open do
		eq(e.available, true, `{key} available`)
	end
end)

test("unlocks: level 2 opens Inventory, level-2 equipment and jobs", function()
	local entries = unlockEntries()
	local known = {}
	for _, e in Unlocks.openAt(entries, 1) do
		known[e.key] = true
	end
	local fresh = keysOf(Unlocks.fresh(entries, 2, known))
	eq(fresh["App:Shopping"], nil, "Shopping is open from Level 1 (P12.2)")
	eq(fresh["App:Inventory"] ~= nil, true, "Inventory")
	eq(fresh["App:GrindLine"], nil, "nothing from level 1 again")
	for _, item in Items.LIST do
		if item.available and item.price > 0 and item.requires.level == 2 then
			local e = fresh[`Item:{item.id}`]
			eq(e ~= nil, true, `{item.id} at level 2`)
			eq(e.price, item.price, `{item.id} price`)
			eq(e.detail, item.benefits.summary, `{item.id} benefit`)
			-- (7.2) a decoration opens the Home app, where it's arranged; everything else Shopping
			eq(e.app, if item.category == "Furniture" then "Home" else "Shopping", `{item.id} opens its app`)
		end
	end
	for id, job in Jobs :: any do
		if type(job) == "table" and job.unlockLevel == 2 then
			eq(fresh[`Job:{id}`] ~= nil, true, `{id} calls from level 2`)
		end
	end
	for _, e in fresh do
		eq(e.level, 2, `{e.key} is a level-2 unlock`)
	end
	-- the Running Club comes at level 3, in the Community app
	local three = keysOf(Unlocks.fresh(entries, 3, keysOf(Unlocks.openAt(entries, 2))))
	eq(three["Event:RunningClub"] and three["Event:RunningClub"].app, "Community", "the run")
	eq(three["App:Community"] ~= nil, true, "the Community app")
	-- bigger group walks
	local five = keysOf(Unlocks.fresh(entries, 5, keysOf(Unlocks.openAt(entries, 4))))
	eq(five["JobPack:GroupDogWalk:5"] ~= nil, true, "3-dog walks at level 5")
end)

test("unlocks: Grind Line's badge stays for missed calls (job types are card-only)", function()
	local grindLine = 0
	for _, e in unlockEntries() do
		if e.app == "GrindLine" and e.kind == "Opportunity" then
			grindLine += 1
			eq(e.badge, false, `{e.key} no badge`)
		elseif e.kind == "Milestone" then
			eq(e.badge, false, `{e.key}: its app's own entry badges it`)
		else
			eq(e.badge, nil, `{e.key} badges its app`)
		end
	end
	eq(grindLine > 0, true, "job types are still on the card")
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/UnlockService.luau")
	eq(service:find("if e.badge ~= false then", 1, true) ~= nil, true, "only badged entries")
end)

test("running club: leaving holds until you walk out of the gathering area", function()
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/EventService.luau")
	eq(
		service:find("if not inside then\n\t\t\t\trs.left[player] = nil", 1, true) ~= nil,
		true,
		"only being outside clears it"
	)
	eq(
		service:find("if not here then\n\t\t\t\trs.left[player] = nil", 1, true),
		nil,
		"not being unable to join"
	)
end)

test("unlocks: badges, affordability and what's next", function()
	local badges =
		Unlocks.badges({ ["Item:A"] = "Shopping", ["Item:B"] = "Shopping", ["App:Inventory"] = "Inventory" })
	eq(badges.Shopping, 2, "two new in Shopping")
	eq(badges.Inventory, 1, "one in Inventory")
	local item = {
		key = "Item:X",
		kind = "Equipment",
		name = "X",
		level = 2,
		app = "Shopping",
		available = true,
		price = 150,
	}
	local note, can = Unlocks.affordText(item :: any, 200)
	eq(note, "You can afford it", "afford")
	eq(can, true, "afford flag")
	note, can = Unlocks.affordText(item :: any, 40)
	eq(note, "$110 more to go", "save up")
	eq(can, false, "can't afford yet")
	local robux = table.clone(item) :: any
	robux.currency = "Robux"
	eq((Unlocks.affordText(robux, 1000)), "Robux item", "Robux never says cash")
	local nextLevel, nextEntry = Unlocks.nextAfter(unlockEntries(), 1)
	eq(nextLevel, 2, "level 2 opens something")
	eq(nextEntry ~= nil and nextEntry.available, true, "and it's real")
end)

test("unlocks: the Garage and the bike open at level 5, and come once to players already past it", function()
	local entries = unlockEntries()
	local at5 = keysOf(Unlocks.fresh(entries, 5, keysOf(Unlocks.openAt(entries, 4))))
	local app, bike = at5["App:Garage"], at5["Item:CruiserBicycle"]
	eq(app ~= nil and app.kind == "App" and app.app == "Garage", true, "the Garage app at level 5")
	eq(bike ~= nil and bike.kind == "Vehicle", true, "the bike at level 5, as a vehicle")
	eq(bike.price, 300, "its price")
	eq(bike.app, "Shopping", "opened in Shopping")
	eq(type(bike.detail) == "string" and bike.detail:find("26", 1, true) ~= nil, true, "its benefit")
	eq((Unlocks.affordText(bike, 250)), "$50 more to go", "not affordable yet")
	eq((Unlocks.affordText(bike, 300)), "You can afford it", "affordable")
	-- A level 7 player who had seen everything before 6.3: only the Garage and the bike are new,
	-- once ("New in Maplewood"), and nothing after they're known.
	local known = {}
	for _, e in Unlocks.openAt(entries, 7) do
		if e.key ~= "App:Garage" and e.key ~= "Item:CruiserBicycle" then
			known[e.key] = true
		end
	end
	local news = keysOf(Unlocks.fresh(entries, 7, known))
	local count = 0
	for _ in news do
		count += 1
	end
	eq(count, 2, "two new things")
	eq(news["App:Garage"] ~= nil and news["Item:CruiserBicycle"] ~= nil, true, "the Garage and the bike")
	known["App:Garage"], known["Item:CruiserBicycle"] = true, true
	eq(#Unlocks.fresh(entries, 7, known), 0, "once only")
end)

test("garage: where each vehicle is, and the buttons that fit", function()
	local function labels(actions)
		local out = {}
		for _, a in actions do
			table.insert(out, a.label .. (if a.enabled then "" else "(off)"))
		end
		return table.concat(out, ",")
	end
	local v = Garage.emptyView()
	v.owned = { "CruiserBicycle" }
	v.why = { CruiserBicycle = {} }
	eq(Garage.status(v, "CruiserBicycle"), "Stored", "in the Garage")
	eq(labels(Garage.actions(v, "CruiserBicycle")), "Ride here,Retrieve", "stored: ride or retrieve")
	v.out = "CruiserBicycle"
	eq(Garage.status(v, "CruiserBicycle"), "Parked", "parked")
	eq(labels(Garage.actions(v, "CruiserBicycle")), "Ride here,Bring here,Store", "parked away from you")
	v.near = true
	eq(labels(Garage.actions(v, "CruiserBicycle")), "Ride,Bring here,Store", "parked beside you")
	v.riding = true
	eq(Garage.status(v, "CruiserBicycle"), "Riding", "riding")
	eq(labels(Garage.actions(v, "CruiserBicycle")), "Get off,Store", "riding: get off or store")
	-- reasons from the server grey out the button and show underneath
	v.out, v.riding, v.near = nil, false, false
	v.why = { CruiserBicycle = { ride = "Deliveries are on foot" } }
	local actions = Garage.actions(v, "CruiserBicycle")
	eq(labels(actions), "Ride here(off),Retrieve", "no riding on a delivery; retrieving is fine")
	eq(Garage.reason(actions), "Deliveries are on foot", "the reason")
	v.why = {
		CruiserBicycle = { ride = "Step outside to get your bike", bring = "Step outside to get your bike" },
	}
	eq(labels(Garage.actions(v, "CruiserBicycle")), "Ride here(off),Retrieve(off)", "indoors")
	-- Get off and Store are always there for a bike that's out
	v.why = { CruiserBicycle = { ride = "x", bring = "y" } }
	v.out, v.riding = "CruiserBicycle", true
	eq(labels(Garage.actions(v, "CruiserBicycle")), "Get off,Store", "a rider can always get off")
end)

test("garage: the collection's count and value, and junk from the network", function()
	local items = function(id)
		return Items.get(id) :: any
	end
	local none = Garage.collection(Vehicles.LIST, items, {})
	eq(none.count, 0, "an empty Garage")
	eq(none.value, 0, "worth nothing")
	local one = Garage.collection(Vehicles.LIST, items, { CruiserBicycle = { boughtAt = 1, price = 300 } })
	eq(one.count, 1, "one bike")
	eq(one.value, 300, "$300")
	eq(one.ids[1], "CruiserBicycle", "listed")
	-- given in Studio (price 0) or an old save: the catalog's price
	eq(
		Garage.collection(Vehicles.LIST, items, { CruiserBicycle = { price = 0 } }).value,
		300,
		"catalog price"
	)
	-- equipment isn't a vehicle
	eq(Garage.collection(Vehicles.LIST, items, { ProGardeningKit = { price = 150 } }).count, 0, "no tools")
	eq(Garage.speedText(26, 16), "26 studs/s · about 1.6× walking", "speed text")
	eq(Garage.paceText(26, 16), "About 1.6× your walking speed", "pace text")
	local known = function(id)
		return Vehicles.get(id) ~= nil
	end
	local clean = Garage.cleanView({
		owned = { "CruiserBicycle", "Spaceship", 5 },
		out = "Spaceship",
		riding = true,
		why = { CruiserBicycle = { ride = 7, bring = "Step outside" }, [3] = {} },
	}, known)
	eq(#clean.owned, 1, "unknown vehicles dropped")
	eq(clean.out, nil, "unknown vehicle not out")
	eq(clean.riding, false, "not riding nothing")
	eq(clean.why.CruiserBicycle.ride, nil, "a non-text reason dropped")
	eq(clean.why.CruiserBicycle.bring, "Step outside", "a reason kept")
	eq(Garage.cleanView("junk", known).riding, false, "junk")
	eq(Garage.signature(clean) ~= Garage.signature(Garage.emptyView()), true, "signature changes")
end)

test("garage: the counter and Shopping are one purchase; the Garage app is on and teal", function()
	local fs = require("@lune/fs")
	local counter = fs.readFile("src/client/Controllers/VehicleController.luau")
	eq(
		counter:find("PhoneController.OpenShop(nil, item.id, true)", 1, true) ~= nil,
		true,
		"the counter opens the Buy sheet"
	)
	eq(counter:find('Net.func("BuyItem")', 1, true), nil, "the counter has no purchase of its own")
	local garage = fs.readFile("src/client/Controllers/GarageApp.luau")
	eq(garage:find('Net.func("BuyItem")', 1, true), nil, "nor does the Garage")
	local shop = fs.readFile("src/client/Controllers/ShopApps.luau")
	local _, buys = shop:gsub('Net%.func%("BuyItem"%)', "")
	eq(buys, 1, "one place sends BuyItem")
	local app = Apps.get("Garage") :: any
	eq(app.unlockLevel, 5, "Garage at level 5")
	eq(app.available, nil, "Garage built")
	eq(app.color[1] == 15 and app.color[2] == 118 and app.color[3] == 110, true, "teal")
	for _, other in Apps.LIST do
		if other.id ~= "Garage" then
			local same = other.color[1] == 15 and other.color[2] == 118 and other.color[3] == 110
			eq(same, false, `{other.id} has its own color`)
		end
	end
	for _, kind in { "Bicycle", "Motorcycle", "Car", "Pickup", "Luxury", "Commercial" } do
		eq(type((Vehicles.KIND_NAME :: any)[kind]), "string", `the Garage can name a {kind}`)
	end
end)

test("unlocks: a future config plugs in (a vehicle on sale, a new app)", function()
	local entries = Unlocks.build({
		apps = { { id = "Careers", name = "Careers", icon = "💼", unlockLevel = 12 } },
		items = {
			{
				id = "Scooter",
				name = "Scooter",
				category = "Vehicle",
				price = 900,
				requires = { level = 12 },
				benefits = { summary = "Faster" },
				available = true,
			},
		},
	})
	local fresh = keysOf(Unlocks.fresh(entries, 12, {}))
	eq(fresh["App:Careers"] ~= nil, true, "a new app is announced")
	eq(fresh["Item:Scooter"].kind, "Vehicle", "a vehicle is a vehicle")
	eq(#Unlocks.fresh(entries, 11, {}), 0, "nothing before its level")
end)

test("unlocks: the service saves once, holds for jobs and events, and the old banner is gone", function()
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/UnlockService.luau")
	for _, needle in
		{
			"return JobService.getJob(player) ~= nil", -- never during work
			"or EventService.isTakingPart(player)", -- or an event
			"or CallService.isBusy(player)", -- (7.5) or a ringing call
			"d.Unlocks.Known[e.key] = true", -- told once
			"if not u.Started then", -- old progress credited quietly
			"d.Unlocks.Pending = nil", -- cleared only when seen
		}
	do
		eq(service:find(needle, 1, true) ~= nil, true, needle)
	end
	local hud = fs.readFile("src/client/Controllers/HudController.luau")
	eq(hud:find("LEVEL UP!", 1, true), nil, "one level-up notice, not two")
	local client = fs.readFile("src/client/Controllers/UnlockController.luau")
	eq(client:find("ResetOnSpawn = false", 1, true) ~= nil, true, "survives respawning")
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find("Unlocks = { Started = false", 1, true) ~= nil, true, "saved")
end)

-- Milestone 7.1: the lifestyle foundation and the pacing model --------------------------------

test("lifestyle: optional, cosmetic, for keeps, and on sale only once its model is made", function()
	local ids = {}
	for _, item in Lifestyle.ITEMS do
		eq(ids[item.id], nil, `{item.id} once`)
		ids[item.id] = true
		local made = Lifestyle.MADE[item.id] == true or Lifestyle.MADE_CLOTHING[item.id] == true
		eq(
			Lifestyle.MADE[item.id] == nil or item.category == "Furniture",
			true,
			`{item.id}: MADE is furniture, MADE_CLOTHING clothing`
		)
		eq(Items.get(item.id) ~= nil, made, `{item.id} in the shop's catalog only once made`)
		eq(item.available, made and item.grant == nil, `{item.id} on sale only once made (never if given)`)
		eq(item.listed, made, `{item.id} listed only once made`)
		local flat = item.look == "Shirt2D" or item.look == "Pants2D"
		eq(item.model, if made and not flat then item.id else nil, `{item.id}: its prop, named as its id`)
		eq(item.art ~= nil, made and flat, `{item.id}: flat art once made`)
		eq(#item.jobs, 0, `{item.id} helps no job`)
		local benefitKeys = 0
		for _ in item.benefits do
			benefitKeys += 1
		end
		eq(benefitKeys, 1, `{item.id}: a line of text, no gameplay benefit`)
		eq(item.currency, "Cash", `{item.id}: no Robux in Milestone 7`)
		eq(
			item.category == "Furniture" or item.category == "Clothing" or item.category == "Accessory",
			true,
			item.id
		)
	end
	-- nothing a career needs points at a lifestyle piece
	for _, item in Items.LIST do
		for key in item.requires do
			eq(
				key == "level" or key == "skill" or key == "certification" or key == "businessLevel",
				true,
				`{item.id} requires {key}`
			)
		end
	end
	for id, job in Jobs do
		eq(
			job.requiredItem == nil or Lifestyle.get(job.requiredItem) == nil,
			true,
			`{id} needs no lifestyle piece`
		)
	end
	for _, event in Events.LIST do
		for key in event.requires or {} do
			eq(key, "level", `{event.id} requires only a level`)
		end
	end
	-- the level 10 cap is never in Shopping, and isn't free for everyone like a Standard tool
	local cap = Items.get("MaplewoodProfessionalCap")
	if cap then
		eq(Items.isStandard(cap), false, "the cap isn't a Standard item")
		eq(table.find(Items.shopList("Accessory"), cap), nil, "the cap isn't sold")
	end
	-- the Home app is on the phone from level 2 (7.2)
	local homeApp = Apps.get("Home") :: any
	eq(homeApp ~= nil and homeApp.unlockLevel, 2, "Home app at level 2")
end)

test(
	"lifestyle: three collections to mix and match, and draft prices that never compete with tools",
	function()
		eq(#Lifestyle.COLLECTIONS, 3, "three collections")
		local home = Lifestyle.home(Lifestyle.FIRST_HOME) :: any
		local cheapestFirstPay = math.huge
		for _, job in Jobs do
			if job.unlockLevel <= 1 then
				cheapestFirstPay = math.min(cheapestFirstPay, job.pay)
			end
		end
		local toolAt: { [number]: number } = {}
		for _, item in Items.LIST do
			local lv = item.requires.level or 1
			if item.price > 0 and item.category == "Equipment" then
				toolAt[lv] = math.min(toolAt[lv] or math.huge, item.price)
			end
		end
		for _, spot in home.spots do
			local prices = {}
			for _, c in Lifestyle.COLLECTIONS do
				local piece = Lifestyle.get(`{c.id}{spot.id}`) :: any
				eq(piece ~= nil, true, `{c.name} has a {spot.name}`)
				eq(piece.spot, spot.id, "stands in its spot")
				prices[piece.price] = true
			end
			local n = 0
			for _ in prices do
				n += 1
			end
			eq(n, 1, `{spot.id}: the same price in every collection`)
		end
		for _, c in Lifestyle.COLLECTIONS do
			local kinds = {}
			for _, item in Lifestyle.ITEMS do
				if item.collection == c.id and item.decor then
					kinds[item.decor] = true
				end
			end
			eq(kinds.Wall and kinds.Tabletop, true, `{c.name} has wall and tabletop decorations`)
		end
		for _, item in Lifestyle.ITEMS do
			local lv = item.requires.level or 1
			eq(lv >= 2 and lv <= 10, true, `{item.id}: levels 2 to 10`)
			if lv == 2 and not item.grant then
				eq(
					item.price <= cheapestFirstPay,
					true,
					`{item.id}: a level-2 piece costs less than one job pays`
				)
			end
			if toolAt[lv] then
				eq(
					item.price < toolAt[lv],
					true,
					`{item.id}: cheaper than the Pro tool opening at level {lv}`
				)
			end
		end
	end
)

test("threads: the approved catalog, 15 to buy for $1,125 and the level 10 cap (7.3)", function()
	local fs = require("@lune/fs")
	local APPROVED = {
		{ "ThreadsBaseballCap", "Baseball Cap", 2, 25, "Head", "Headwear" },
		{ "ThreadsSunglasses", "Sunglasses", 2, 30, "Face", "Eyewear" },
		{ "ThreadsClassicTShirt", "Classic T-Shirt", 2, 35, "Shirt", "Tops" },
		{ "ThreadsEverydayRunners", "Everyday Runners", 2, 45, "Feet", "Footwear" },
		{ "ThreadsHiVisVest", "Hi-Vis Work Vest", 3, 40, "Vest", "Workwear" },
		{ "ThreadsCanvasBackpack", "Canvas Backpack", 4, 50, "Back", "Back" },
		{ "ThreadsWorkShirt", "Hartwell Work Shirt", 4, 60, "Shirt", "Workwear" },
		{ "ThreadsBeanie", "Knit Beanie", 5, 35, "Head", "Headwear" },
		{ "ThreadsHoodie", "Casual Hoodie", 5, 75, "Shirt", "Tops" },
		{ "ThreadsPerformanceRunners", "Performance Runners", 5, 85, "Feet", "Footwear" },
		{ "ThreadsDenimJacket", "Denim Jacket", 6, 90, "Shirt", "Outerwear" },
		{ "ThreadsDenimJeans", "Classic Denim Jeans", 6, 85, "Pants", "Bottoms" },
		{ "ThreadsWristwatch", "Wristwatch", 8, 120, "Wrist", "Wrist" },
		{ "ThreadsLeatherJacket", "Leather Jacket", 10, 200, "Shirt", "Outerwear" },
		{ "ThreadsEliteRunners", "Maplewood Elite Runners", 10, 150, "Feet", "Footwear" },
	}
	local total, sold = 0, 0
	for _, row in APPROVED do
		local item = Lifestyle.get(row[1]) :: any
		assert(item, `{row[1]} is in the catalog`)
		eq(item.name, row[2], row[1])
		eq(item.requires.level, row[3], `{row[1]} level`)
		eq(item.price, row[4], `{row[1]} price`)
		eq(item.wear, row[5], `{row[1]} slot`)
		eq(item.group, row[6], `{row[1]} Wardrobe group`)
		eq(item.brand, "Threads", row[1])
		eq(item.design, "Approved", row[1])
		eq(item.currency, "Cash", `{row[1]}: cash only`)
		total += item.price
	end
	for _, item in Lifestyle.ITEMS do
		if item.wear and not item.grant then
			sold += 1
		end
	end
	eq(sold, 15, "15 pieces to buy")
	eq(total, 1125, "the catalog's total")
	-- how each kind is worn: 2D art for tops and pants, 3D for the rest, a shoe on each foot
	for _, item in Lifestyle.ITEMS do
		if item.wear then
			local look = item.look
			if item.wear == "Shirt" then
				eq(look, "Shirt2D", `{item.id}: a top is flat art`)
			elseif item.wear == "Pants" then
				eq(look, "Pants2D", `{item.id}: pants are flat art`)
			elseif item.wear == "Feet" then
				eq(look, "Shoes3D", `{item.id}: a shoe on each foot`)
			else
				eq(look, "Accessory3D", `{item.id}: 3D, on top`)
			end
			eq(table.find(Lifestyle.WEAR_SLOTS, item.wear :: any) ~= nil, true, `{item.id}: a known slot`)
			local groupKnown = false
			for _, g in Lifestyle.WARDROBE_GROUPS do
				groupKnown = groupKnown or g.id == item.group
			end
			eq(groupKnown, true, `{item.id}: a known group`)
			eq(item.benefits.summary, "Clothing: for your look only.", `{item.id}: cosmetic only`)
		end
	end
	-- the level 10 cap: given, never sold or listed in Shopping
	local cap = Lifestyle.get("MaplewoodProfessionalCap") :: any
	eq(cap.price, 0, "given, not sold")
	eq(cap.grant.level, 10, "at level 10")
	eq(cap.available, false, "never on sale")
	eq(cap.wear, "Head", "a cap")
	-- the whole catalog is made (the three samples approved 2026-12-12, then the rest): every 3D
	-- piece has its prop, every flat piece its art
	local props = fs.readFile("src/shared/Config/Props.luau")
	local made, onSale, total = 0, 0, 0
	for _, item in Lifestyle.ITEMS do
		if item.wear then
			eq(Lifestyle.MADE_CLOTHING[item.id], true, `{item.id} made`)
			eq(item.listed, true, `{item.id} listed`)
			made += 1
			if item.look == "Shirt2D" or item.look == "Pants2D" then
				eq(type(Lifestyle.ART[item.id]), "string", `{item.id}: its art`)
				eq(item.art, Lifestyle.ART[item.id], `{item.id}: worn as its art`)
				eq(item.model, nil, `{item.id}: no 3D model`)
			else
				eq(item.model, item.id, `{item.id}: its model`)
				eq(
					props:find(`{item.id} = furniture(`, 1, true) ~= nil
						or props:find(`{item.id} = withLook(`, 1, true) ~= nil,
					true,
					`{item.id}: kept on the server, sent on demand`
				)
			end
			if not item.grant then
				eq(item.available, true, `{item.id} on sale`)
				onSale += 1
				total += item.price
			end
		end
	end
	eq(made, 16, "15 to buy and the level 10 cap")
	eq(onSale, 15, "15 on sale")
	eq(total, 1125, "$1,125 in all")
	for id in Lifestyle.MADE_CLOTHING do
		eq(
			Lifestyle.get(id) ~= nil and (Lifestyle.get(id) :: any).wear ~= nil,
			true,
			`{id} is a clothing piece`
		)
	end
end)

test("threads: the outfit, one piece a slot, only what you own, my own avatar (7.3)", function()
	local function owns(set)
		return function(item)
			return set[item.id] == true
		end
	end
	local cap = Lifestyle.get("ThreadsBaseballCap")
	local jacket = Lifestyle.get("ThreadsDenimJacket")
	local runners = Lifestyle.get("ThreadsEverydayRunners")
	local beanie = table.clone(Lifestyle.get("ThreadsBeanie") :: any) -- as if not made yet
	beanie.listed, beanie.model = false, nil
	local worn = {}
	eq(Outfit.wear(worn, cap, false), false, "not owned: refused")
	eq(next(worn), nil, "nothing changed")
	eq(Outfit.wear(worn, beanie, true), false, "not made: refused")
	eq(Outfit.wear(worn, nil, true), false, "unknown: refused")
	eq(Outfit.wear(worn, cap, true), true, "the cap on")
	eq(Outfit.wear(worn, jacket, true), true, "the jacket on")
	eq(Outfit.wear(worn, runners, true), true, "the runners on")
	eq(worn.Head, "ThreadsBaseballCap", "the cap on the head")
	eq(worn.Shirt, "ThreadsDenimJacket", "the jacket is the top")
	eq(worn.Feet, "ThreadsEverydayRunners", "the runners on the feet")
	-- a second head piece replaces the first (conflicts never stack)
	local ok, _, replaced = Outfit.wear(worn, Lifestyle.get("ThreadsBeanie"), true)
	eq(ok, true, "a beanie on")
	eq(replaced, "ThreadsBaseballCap", "it replaced the cap")
	eq(worn.Head, "ThreadsBeanie", "one head piece")
	eq(Outfit.remove(worn, "Head"), true, "taken off")
	eq(Outfit.remove(worn, "Head"), false, "nothing left there")
	eq(Outfit.remove(worn, 5), false, "a bad slot")
	-- a preview is a copy: the outfit itself never changes
	local tried = Outfit.withPreview(worn, cap)
	eq(tried.Head, "ThreadsBaseballCap", "trying on the cap")
	eq(worn.Head, nil, "the saved outfit unchanged")
	-- cleaning a saved outfit: unknown slots, wrong slots, unowned or unmade pieces dropped
	local dirty = {
		Head = "ThreadsDenimJacket",
		Shirt = "ThreadsDenimJacket",
		Feet = "ThreadsEverydayRunners",
		Back = "Nope",
		Hat = "ThreadsBaseballCap",
	}
	local clean =
		Outfit.clean(dirty, Lifestyle.WEAR_SLOTS, Lifestyle.get, owns({ ThreadsDenimJacket = true }))
	eq(clean.Shirt, "ThreadsDenimJacket", "kept")
	eq(clean.Head, nil, "a jacket isn't a hat")
	eq(clean.Feet, nil, "not owned")
	eq(clean.Back, nil, "unknown piece")
	eq(clean.Hat, nil, "unknown slot")
	eq(next(Outfit.clean("junk", Lifestyle.WEAR_SLOTS, Lifestyle.get, owns({}))), nil, "junk saves are empty")
	-- my own avatar: everything off at once
	Outfit.restore(worn)
	eq(next(worn), nil, "all off")
	eq(
		#Outfit.pieces(
			{ Shirt = "ThreadsDenimJacket", Head = "ThreadsBaseballCap" },
			Lifestyle.WEAR_SLOTS,
			Lifestyle.get
		),
		2,
		"pieces in slot order"
	)
end)

test("threads: the level 10 cap is given once, at 10, and only once it's made (7.3)", function()
	local fs = require("@lune/fs")
	local cap = table.clone(Lifestyle.get("MaplewoodProfessionalCap") :: any)
	local function none(_)
		return false
	end
	eq(#Outfit.grantsDue({ cap }, 10, none), cap.listed and 1 or 0, "not given before it's made")
	cap.listed = true
	eq(#Outfit.grantsDue({ cap }, 9, none), 0, "not before level 10")
	eq(#Outfit.grantsDue({ cap }, 10, none), 1, "at level 10")
	eq(#Outfit.grantsDue({ cap }, 14, none), 1, "and to players already past it")
	eq(#Outfit.grantsDue({ cap }, 10, function()
		return true
	end), 0, "once only")
	-- never paid for: a free piece can't be bought, and isn't everyone's like a Standard tool
	local data = { Cash = 1000, Inventory = { Items = {}, Equipped = {}, JobEquipped = {} } }
	eq(Inventory.owns(data, cap), false, "not owned until given")
	eq((Inventory.buy(data, cap, true, 0)), false, "can't be bought")
	eq(select(2, Inventory.canBuy(data, cap, true)), Inventory.REASONS.NotForSale, "refused as not for sale")
	eq(cap.availableNote, "Given free at level 10, never sold", "and says why")
	eq(data.Cash, 1000, "nothing charged")
	local service = fs.readFile("src/server/Services/WardrobeService.luau")
	eq(service:find("Outfit.grantsDue(Lifestyle.ITEMS, level", 1, true) ~= nil, true, "given by the server")
	eq(service:find('GetAttributeChangedSignal("Level")', 1, true) ~= nil, true, "on reaching the level")
	eq(service:find("players already at level 10 get the cap too", 1, true) ~= nil, true, "and on joining")
	-- made now, but handed out only with the level 10 milestone (Phase 7.5)
	eq(Lifestyle.get("MaplewoodProfessionalCap").listed, true, "the cap is made")
	eq(Lifestyle.GRANTS_ON, true, "handed out since Phase 7.5")
	eq(service:find("if not Lifestyle.GRANTS_ON", 1, true) ~= nil, true, "the server waits for the switch")
	eq(Items.get("MaplewoodProfessionalCap") ~= nil, true, "wearable once owned")
	for _, category in Items.SHOP_CATEGORIES do
		for _, item in Items.shopList(category.id) do
			eq(item.id ~= "MaplewoodProfessionalCap", true, "never in Shopping")
		end
	end
end)

test("threads: your hair under hats, Hide unless the player keeps it (7.3, F07.3)", function()
	local fs = require("@lune/fs")
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find("Wardrobe = { Worn = {}, HideHair = false }", 1, true) ~= nil, true, "saved")
	eq(template:find("HatHair: string?", 1, true) ~= nil, true, "the choice is saved")
	local service = fs.readFile("src/server/Services/WardrobeService.luau")
	eq(service:find('action == "HideHair"', 1, true) ~= nil, true, "a Wardrobe action")
	eq(service:find('if arg ~= "on" and arg ~= "off" then', 1, true) ~= nil, true, "only on or off")
	eq(
		service:find('return if wardrobeOf(data).HatHair == "Keep" then "Keep" else "Hide"', 1, true) ~= nil,
		true,
		"hidden unless kept (F07.2: big hair swallowed the hats)"
	)
	eq(service:find("hair = hairOf(data),", 1, true) ~= nil, true, "used on every dressing")
	local dresser = fs.readFile("src/server/Services/Dresser.luau")
	eq(
		dresser:find('if item.wear == "Head" and hideHair then', 1, true) ~= nil,
		true,
		"hair hidden only while a head piece is on"
	)
	eq(dresser:find("hideOwn(character, { A.Hair })", 1, true) ~= nil, true, "hidden, not removed")
	eq(dresser:find("character:SetAttribute(HAIR_COVERS, true)", 1, true) ~= nil, true, "kept hair that covers the hat is told")
	local inventory = fs.readFile("src/server/Services/InventoryService.luau")
	eq(inventory:find("hideHair = hideHair", 1, true) ~= nil, true, "the phone is told")
	local shop = fs.readFile("src/client/Controllers/ShopApps.luau")
	eq(shop:find("Your hair under hats", 1, true) ~= nil, true, "the choice in the Wardrobe")
	eq(shop:find("hairChoice(priceCard, 6)", 1, true) ~= nil, true, "and on every hat's page")
end)

test("threads: safe changes, modern bodies, fast taps (F07.3)", function()
	local fs = require("@lune/fs")
	local fit = fs.readFile("src/shared/Util/ClassicFit.luau")
	eq(fit:find('FindFirstChildOfClass("SurfaceAppearance")', 1, true) ~= nil, true, "a PBR skin blocks classic clothing")
	local inventory = fs.readFile("src/server/Services/InventoryService.luau")
	eq(inventory:find("ClassicFit.blocks(player.Character, item)", 1, true) ~= nil, true, "never sold to a body that can't show it")
	local service = fs.readFile("src/server/Services/WardrobeService.luau")
	eq(service:find("local why = unfit(player, item)", 1, true) ~= nil, true, "nor tried on or worn")
	eq(service:find("WardrobeService.READY_WAIT", 1, true) ~= nil, true, "a saved outfit waits for the screen")
	eq(service:find("if generation[player] ~= mine then", 1, true) ~= nil, true, "the newest change wins")
	local dresser = fs.readFile("src/server/Services/Dresser.luau")
	eq(dresser:find("if skip[item.id] or not Dresser.canShow(character, item, aside) then", 1, true) ~= nil, true, "left off, own clothes on")
	local before = dresser:find("Everything is worked out before anything comes off", 1, true) or 0
	local off = dresser:find("Dresser.undress(character)\n\tlocal worn = 0", 1, true) or 0
	eq(before > 0 and off > before, true, "worked out first, then one step")
	local loader = fs.readFile("src/client/Controllers/ClothingLoader.luau")
	eq(loader:find("ContentProvider:PreloadAsync", 1, true) ~= nil, true, "loaded at join")
	eq(loader:find("load(plan.first)", 1, true) ~= nil, true, "the first part, before Ready")
	eq(loader:find('InvokeServer("Ready", failed)', 1, true) ~= nil, true, "the server is told")
	local order = fs.readFile("src/client/init.client.luau")
	eq(order:find('"ClothingLoader"', 1, true) ~= nil, true, "started on every screen")
	local shop = fs.readFile("src/client/Controllers/ShopApps.luau")
	eq(shop:find("ClothingLoader.ensure(item)", 1, true) ~= nil, true, "loaded before it's sent")
	eq(shop:find("One moment: still changing your outfit", 1, true) ~= nil, true, "a tap mid-change is answered")
	eq(shop:find('"Wear it now"', 1, true) ~= nil, true, "Wear right after buying")
	eq(shop:find('"Not for your avatar"', 1, true) ~= nil, true, "said before anyone pays")
end)

test("threads: Part R, a whole outfit goes on and the Wardrobe tells the truth (v86 failure)", function()
	local fs = require("@lune/fs")
	local ClothingPlan = require("../src/shared/Util/ClothingPlan")
	-- every attribute list fits Roblox's 50 characters, however full the outfit
	local order = ClothingPlan.order(Lifestyle.ITEMS)
	eq(#order > 0, true, "the wearable pieces are numbered")
	local every = ClothingPlan.encode(order, order)
	eq(#every <= ClothingPlan.ATTRIBUTE_LIMIT, true, `the longest list is {#every} characters`)
	local outfit = {}
	for _, item in Lifestyle.ITEMS do
		local piece = item :: any
		if type(piece.wear) == "string" and not table.find(outfit, piece.id) and #outfit < 8 then
			table.insert(outfit, piece.id)
		end
	end
	eq(table.concat(ClothingPlan.decode(ClothingPlan.encode(outfit, order), order), ","), table.concat(outfit, ","), "read back the same")
	eq(#ClothingPlan.decode("zz,,", order), 0, "nonsense reads as nothing")
	-- a catalog of 1,296 pieces still numbers
	local huge: { string } = {}
	for i = 1, 1296 do
		table.insert(huge, "P" .. i)
	end
	eq(ClothingPlan.decode(ClothingPlan.encode({ "P1296", "P37" }, huge), huge)[1], "P1296", "the last piece")
	-- the server never lets an attribute stop the dressing, and says what is actually on
	local service = fs.readFile("src/server/Services/WardrobeService.luau")
	eq(service:find('table.concat(ids, ",")', 1, true), nil, "no long id lists")
	eq(service:find("target:SetAttribute(name, value)", 1, true) ~= nil, true, "attributes set safely")
	eq(service:find('mark(character, "ThreadsOn", ClothingPlan.encode(on, ORDER))', 1, true) ~= nil, true, "what's on the body")
	local dresser = fs.readFile("src/server/Services/Dresser.luau")
	eq(dresser:find("table.insert(on, item.id)", 1, true) ~= nil, true, "counted only once it's on")
	eq(dresser:find("if not held(handle, character) then", 1, true) ~= nil, true, "a 3D piece must be held to the body")
	eq(dresser:find('d:IsA("RigidConstraint")', 1, true) ~= nil, true, "the Avatar Joint Upgrade's accessory joint")
	-- (Part R) a modern body's skin is never set aside: classic clothing draws wrong on those bodies
	eq(dresser:find("setSkinAside", 1, true), nil, "the avatar's skin is never touched")
	-- the phone says "Wearing" only for what is on the body
	local shop = fs.readFile("src/client/Controllers/ShopApps.luau")
	eq(
		shop:find('if showing(item)\n\t\t\t\t\tthen "✓ Wearing"\n\t\t\t\t\telseif unfitHere(item) then "Saved, can\'t show here"\n\t\t\t\t\telse "Saved, not showing"', 1, true)
			~= nil,
		true,
		"Wearing only when on, and why not"
	)
	eq(shop:find("Saved, but not showing on your avatar", 1, true) ~= nil, true, "the Wardrobe says when it isn't")
	eq(shop:find('GetAttributeChangedSignal("ThreadsOn")', 1, true) ~= nil, true, "redrawn when it changes")
	eq(shop:find("while not showing(item) and waited < WEAR_CONFIRM_SECONDS do", 1, true) ~= nil, true, "a tap waits to see it on")
end)

test("threads: clothing loading scales with the catalog (F07.3)", function()
	local ClothingPlan = require("../src/shared/Util/ClothingPlan")
	local small = { Cap = { "m1", "t1" }, Tee = { "p1" }, Runners = { "m2", "t1" } }
	local plan = ClothingPlan.atJoin(small, nil, nil, 10)
	eq(plan.mode, "all", "a small catalog loads whole")
	eq(#plan.first, 4, "each piece of content once (a shared texture counted once)")
	eq(#plan.soon, 0, "nothing left for later")
	-- past the budget: own outfit first, then owned pieces while the budget lasts, nothing else
	local big: { [string]: { string } } = {}
	for i = 1, 40 do
		big["Item" .. i] = { "mesh" .. i, "tex" .. i }
	end
	plan = ClothingPlan.atJoin(big, { "Item1", "Item2" }, { "Item2", "Item3", "Item4", "Item5" }, 8)
	eq(plan.mode, "some", "a big catalog doesn't load whole")
	eq(table.concat(plan.first, ","), "mesh1,tex1,mesh2,tex2", "the player's outfit first")
	eq(table.concat(plan.soon, ","), "mesh3,tex3,mesh4,tex4", "then what they own, up to the budget")
	eq(#ClothingPlan.atJoin(big, {}, {}, 8).first, 0, "nothing worn: nothing waited for")
	-- other players' outfits, as their characters list them (Part R: two characters a piece)
	local bigOrder: { string } = {}
	for i = 1, 40 do
		table.insert(bigOrder, "Item" .. i)
	end
	local listed = ClothingPlan.encode({ "Item1", "Nope", "Item1", "Item2" }, bigOrder)
	eq(table.concat(ClothingPlan.wearing(listed, big, bigOrder), ","), "Item1,Item2", "known pieces, once each")
	eq(#ClothingPlan.wearing(nil, big, bigOrder), 0, "no attribute: nothing")
	-- today's catalog (16 pieces) still loads whole at join, as F07.3 was tested
	local count = 0
	for _, item in Lifestyle.ITEMS do
		local piece = item :: any
		if type(piece.art) == "string" then
			count += 1
		elseif type(piece.wear) == "string" and piece.model then
			count += 2 -- a mesh and its texture
		end
	end
	eq(count > 0 and count <= ClothingPlan.JOIN_BUDGET, true, `today's {count} pieces of content fit the budget`)
	-- wired up: the loader follows the plan, other players' outfits are listed, pages prefetch
	local fs = require("@lune/fs")
	local loader = fs.readFile("src/client/Controllers/ClothingLoader.luau")
	eq(loader:find("ClothingPlan.atJoin(content, worn, owned)", 1, true) ~= nil, true, "own outfit first when big")
	eq(loader:find('GetAttributeChangedSignal("ThreadsWearing")', 1, true) ~= nil, true, "others' outfits load")
	eq(loader:find("loadQuietly(plan.soon)", 1, true) ~= nil, true, "owned pieces load in the background")
	eq(loader:find("ContentProvider.RequestQueueSize > ClothingLoader.QUIET_QUEUE", 1, true) ~= nil, true, "after the game's own downloads")
	local service = fs.readFile("src/server/Services/WardrobeService.luau")
	eq(service:find('mark(character, "ThreadsWearing", ClothingPlan.encode(ids, ORDER))', 1, true) ~= nil, true, "each character lists its outfit")
	eq(service:find('what == "Mine"', 1, true) ~= nil, true, "the screen can ask for its own outfit")
	local shop = fs.readFile("src/client/Controllers/ShopApps.luau")
	eq(select(2, shop:gsub("ClothingLoader.prefetch%(item%)", "")) >= 2, true, "product page and Wardrobe prefetch")
end)

test("threads: Wearing only for what shows over the player's own clothes (2026-12-19)", function()
	local fs = require("@lune/fs")
	local own = fs.readFile("src/shared/Util/OwnClothes.luau")
	eq(own:find("wrap.ReferenceOrigin.Position.Y <= OwnClothes.SOLE", 1, true) ~= nil, true, "measured on the mannequin it was made on")
	-- between Roblox's own pants (2.43 to 2.49 below the reference origin) and the outfit with sneakers (2.58)
	local sole = tonumber(own:match("OwnClothes%.SOLE = (%-?[%d%.]+)"))
	eq(sole ~= nil and sole < -2.49 and sole > -2.58, true, "the sole line sits between ankle-length pants and built-in shoes")
	eq(own:find('item.wear ~= "Feet"', 1, true) ~= nil, true, "the feet only: every other piece showed over layered clothes")
	eq(own:find("Feet = { A.LeftShoe, A.RightShoe }", 1, true) ~= nil, true, "own layered shoes are set aside, so they don't count")
	local dresser = fs.readFile("src/server/Services/Dresser.luau")
	eq(dresser:find("local COVERS = OwnClothes.COVERS", 1, true) ~= nil, true, "one list of what's set aside")
	eq(dresser:find("return not OwnClothes.hides(character, item, aside, own)", 1, true) ~= nil, true, "never put on hidden")
	eq(dresser:find("local aside = OwnClothes.setAside(goingOn)", 1, true) ~= nil, true, "what this outfit sets aside doesn't hide it")
	eq(dresser:find("for _, accessory in folder:GetChildren() do", 1, true) ~= nil, true, "own clothes kept aside now come back later, so they count")
	local inventory = fs.readFile("src/server/Services/InventoryService.luau")
	eq(inventory:find("OwnClothes.hides(player.Character, item)", 1, true) ~= nil, true, "never sold while hidden")
	local service = fs.readFile("src/server/Services/WardrobeService.luau")
	eq(service:find("OwnClothes.hides(player.Character, item)", 1, true) ~= nil, true, "nor tried on or worn")
	local shop = fs.readFile("src/client/Controllers/ShopApps.luau")
	eq(shop:find("and not OwnClothes.hides(character, item)", 1, true) ~= nil, true, "Wearing only if it shows")
	eq(shop:find('"Hidden by your own clothes"', 1, true) ~= nil, true, "said before anyone pays")
	eq(shop:find('"⚠ Saved, but hidden by your own clothes"', 1, true) ~= nil, true, "and in the Wardrobe")
end)

test("threads: nothing on the Player, and no attribute can stop a change (2026-12-19)", function()
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/WardrobeService.luau")
	eq(service:find("mark(player", 1, true), nil, "no testing notes on the Player (ThreadsLeftOff, ThreadsScreenWait)")
	eq(service:find("target:SetAttribute(name, nil)", 1, true) ~= nil, true, "a refused list is cleared, never left stale")
	local loader = fs.readFile("src/client/Controllers/ClothingLoader.luau")
	eq(loader:find("LocalPlayer:SetAttribute", 1, true), nil, "no join notes on the Player (ThreadsJoin…)")
	local attributes = fs.readFile("src/shared/Util/PlayerAttributes.luau")
	eq(attributes:find('e("Threads', 1, true), nil, "and none in Util/PlayerAttributes")
	local dresser = fs.readFile("src/server/Services/Dresser.luau")
	eq(dresser:find("ThreadsOriginal", 1, true), nil, "the own pictures kept on the server, not in attributes")
	eq(dresser:find("ThreadsHidden", 1, true), nil, "and the own pieces' transparency")
	eq(dresser:find("hairCovers = true", 1, true) ~= nil, true, "the hair note worked out during the change")
	eq(
		dresser:find("pcall(function()\n\t\t\tcharacter:SetAttribute(HAIR_COVERS, true)", 1, true) ~= nil,
		true,
		"and written after it, where a refusal can't stop it"
	)
end)

test("threads: bought like any item, worn from the purchase card, cosmetic only, seen by everyone (7.3, F07.3)", function()
	local fs = require("@lune/fs")
	local runners = Items.get("ThreadsEverydayRunners") :: any
	local data = {
		Cash = 100,
		TotalXP = 0,
		Inventory = { Items = {}, Equipped = {}, JobEquipped = {} },
		Wardrobe = { Worn = {} },
	}
	eq((Inventory.buy(data, runners, false, 0)), false, "level checked")
	eq((Inventory.buy(data, runners, true, 0)), true, "bought")
	eq(data.Cash, 55, "$45 taken")
	eq((Inventory.buy(data, runners, true, 0)), false, "never twice")
	eq(data.Cash, 55, "not charged twice")
	eq(data.Inventory.Equipped[runners.slot], nil, "never a tool")
	local poor = { Cash = 10, Inventory = { Items = {}, Equipped = {}, JobEquipped = {} } }
	eq((Inventory.buy(poor, runners, true, 0)), false, "cash checked")
	local inventory = fs.readFile("src/server/Services/InventoryService.luau")
	-- (F07.3) not put on by buying: the purchase card's "Wear it now" loads it first
	eq(inventory:find("Outfit.wear(data.Wardrobe.Worn, item, true)", 1, true), nil, "not worn by buying")
	eq(data.Wardrobe.Worn[runners.wear], nil, "the outfit unchanged")
	eq(Items.PURCHASE_LABEL.Clothing, "Clothing Purchase", "the Bank line")
	-- dressed on the server (everyone sees it), never changing collision or movement
	local dresser = fs.readFile("src/server/Services/Dresser.luau")
	for _, needle in
		{
			"part.CanCollide = false",
			"part.CanTouch = false",
			"part.CanQuery = false",
			"part.Massless = true",
		}
	do
		eq(dresser:find(needle, 1, true) ~= nil, true, needle)
	end
	eq(dresser:find("WalkSpeed", 1, true), nil, "no speed change")
	eq(dresser:find(":Destroy()", 1, true) ~= nil, true, "takes off only what it added")
	eq(dresser:find("handle.Transparency = 1", 1, true) ~= nil, true, "the avatar's own pieces only hidden")
	local wardrobe = fs.readFile("src/server/Services/WardrobeService.luau")
	eq(wardrobe:find("CharacterAppearanceLoaded", 1, true) ~= nil, true, "dressed again on every spawn")
	eq(wardrobe:find("RateLimiter.new", 1, true) ~= nil, true, "rate-limited")
	for _, word in { "XP", "Reputation", "Fitness", "Cash" } do
		eq(wardrobe:find(`data.{word}`, 1, true), nil, `the Wardrobe never touches {word}`)
	end
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find("Wardrobe = { Worn = {}, HideHair = false }", 1, true) ~= nil, true, "saved")
	local order = fs.readFile("src/server/init.server.luau")
	local a, b = order:find('"InventoryService"', 1, true), order:find('"WardrobeService"', 1, true)
	eq(a ~= nil and b ~= nil and a < b, true, "WardrobeService after InventoryService")
	-- the level-up card names clothing under its own heading
	local entries = Unlocks.build({ items = Items.LIST })
	local found = false
	for _, e in entries do
		if e.key == "Item:ThreadsBaseballCap" then
			found = true
			eq(e.kind, "Clothing", "its own section")
			eq(e.app, "Shopping", "opens Shopping")
			eq(e.level, 2, "at level 2")
		end
		eq(e.key ~= "Item:MaplewoodProfessionalCap", true, "the given cap isn't announced as for sale")
	end
	eq(found, true, "the cap is announced")
end)

test("lifestyle: the studio's spots fit around what's already there", function()
	local home = Lifestyle.home("Studio1A") :: any
	local function overlap(a: any, b: any, margin: number): boolean
		return math.abs(a.x - b.x) < (a.w + b.w) / 2 - margin
			and math.abs(a.z - b.z) < (a.d + b.d) / 2 - margin
	end
	local b = home.bounds
	for _, s in home.spots do
		eq(s.x - s.w / 2 >= b.minX and s.x + s.w / 2 <= b.maxX, true, `{s.id} inside the studio (x)`)
		eq(s.z - s.d / 2 >= b.minZ and s.z + s.d / 2 <= b.maxZ, true, `{s.id} inside the studio (z)`)
		for _, c in home.clear do
			eq(overlap(s, c, 0), false, `{s.id} keeps the {c.name} clear`)
		end
		for _, k in home.keep do
			if s.replaces ~= k.name then
				eq(overlap(s, k, 0), false, `{s.id} clear of the {k.name}`)
			end
		end
		for _, o in home.spots do
			if o ~= s and s.id ~= "Rug" and o.id ~= "Rug" then
				eq(overlap(s, o, 0), false, `{s.id} clear of {o.id}`)
			end
		end
	end
	local markers = {}
	for _, s in home.spots do
		if s.marker then
			markers[s.marker] = s.id
		end
	end
	eq(markers.TVSlot, "TV", "the TV marker kept")
	eq(markers.SofaSlot, "Sofa", "the sofa marker kept")
	for _, p in home.decor do
		eq(
			p.x >= b.minX - 0.5 and p.x <= b.maxX + 0.5 and p.z >= b.minZ - 0.5 and p.z <= b.maxZ + 0.5,
			true,
			`{p.id} in the studio`
		)
	end
end)

test("home layout: place, swap, put away, and carry into a private home later", function()
	local home = Lifestyle.home("Studio1A") :: any
	local owned = {
		ModernComfortSofa = true,
		UrbanLivingSofa = true,
		NaturalRetreatPottedFern = true,
		UrbanLivingSkylinePrint = true,
	}
	local function owns(id: string): boolean
		return owned[id] == true
	end
	local layout = HomeLayout.empty()
	local sofa = Lifestyle.get("ModernComfortSofa")
	eq(HomeLayout.place(layout, home, sofa, "Sofa", true), true, "a sofa in the sofa spot")
	eq(select(2, HomeLayout.place(layout, home, sofa, "TV", true)), "WrongPlace", "not in the TV spot")
	eq(
		select(2, HomeLayout.place(layout, home, Lifestyle.get("NaturalRetreatSofa"), "Sofa", false)),
		"NotOwned",
		"only what you own"
	)
	eq(
		select(2, HomeLayout.place(layout, home, Items.get("CruiserBicycle"), "Sofa", true)),
		"NotFurniture",
		"not a bike"
	)
	eq(select(2, HomeLayout.place(layout, home, sofa, "Attic", true)), "NoPlace", "no such place")
	HomeLayout.place(layout, home, Lifestyle.get("UrbanLivingSofa"), "Sofa", true)
	eq(layout.Spots.Sofa, "UrbanLivingSofa", "swapped (the other sofa is still owned, in storage)")
	HomeLayout.place(layout, home, Lifestyle.get("NaturalRetreatPottedFern"), "Desk", true)
	eq(
		select(2, HomeLayout.place(layout, home, Lifestyle.get("UrbanLivingSkylinePrint"), "Desk", true)),
		"WrongPlace",
		"prints go on walls"
	)
	HomeLayout.place(layout, home, Lifestyle.get("UrbanLivingSkylinePrint"), "FrontWall", true)
	HomeLayout.place(layout, home, Lifestyle.get("UrbanLivingSkylinePrint"), "BedWall", true)
	eq(layout.Decor.FrontWall, nil, "one place at a time")
	eq(layout.Decor.BedWall, "UrbanLivingSkylinePrint", "moved")
	eq(HomeLayout.remove(layout, "BedWall"), "UrbanLivingSkylinePrint", "put away")
	-- a later private home with only some of the spots and one wall: what fits moves, the rest is kept
	local private = {
		spots = { { id = "Sofa" }, { id = "TV" } },
		decor = { { id = "LoungeWall", kind = "Wall" }, { id = "Shelf", kind = "Tabletop" } },
	}
	HomeLayout.place(layout, home, Lifestyle.get("UrbanLivingSkylinePrint"), "FrontWall", true)
	owned.ModernComfortFloorLamp = true
	HomeLayout.place(layout, home, Lifestyle.get("ModernComfortFloorLamp"), "FloorLamp", true)
	local moved, left = HomeLayout.carry(layout, private, Lifestyle.get)
	eq(moved.Spots.Sofa, "UrbanLivingSofa", "the sofa moves in")
	eq(moved.Decor.LoungeWall, "UrbanLivingSkylinePrint", "the print finds a wall")
	eq(moved.Decor.Shelf, "NaturalRetreatPottedFern", "the fern finds a tabletop")
	eq(#left, 1, "one piece has no spot there")
	eq(left[1], "ModernComfortFloorLamp", "kept in storage, still owned")
	-- a saved layout is cleaned: unknown, unowned, misplaced and doubled pieces go
	local cleaned = HomeLayout.clean({
		Spots = {
			Sofa = "UrbanLivingSofa",
			TV = "ModernComfortSofa",
			Bookshelf = "NaturalRetreatBookshelf",
			Attic = "X",
		},
		Decor = { FrontWall = "UrbanLivingSofa", Desk = "NaturalRetreatPottedFern" },
	}, home, Lifestyle.get, owns)
	eq(cleaned.Spots.Sofa, "UrbanLivingSofa", "kept")
	eq(cleaned.Spots.TV, nil, "a sofa isn't a TV")
	eq(cleaned.Spots.Bookshelf, nil, "not owned")
	eq(cleaned.Spots.Attic, nil, "no such spot")
	eq(cleaned.Decor.FrontWall, nil, "a sofa isn't a decoration")
	eq(cleaned.Decor.Desk, "NaturalRetreatPottedFern", "kept")
	eq(next(HomeLayout.clean("junk", home, Lifestyle.get, owns).Spots), nil, "junk -> empty")
end)

test("messages: four kinds now, careers and business later, never job offers", function()
	local on = {}
	for id, kind in MessagesConfig.KINDS do
		eq(kind.id, id, id)
		if kind.enabled then
			table.insert(on, id)
		end
	end
	table.sort(on)
	eq(
		table.concat(on, ","),
		"Community,District,Milestone,NewCustomer,ShopNews,Thanks",
		"the four approved kinds, (7.5) the milestone's one message and (Level 11) the Westbridge welcome"
	)
	eq(MessagesConfig.KINDS.Career.enabled, false, "careers later")
	eq(MessagesConfig.KINDS.Business.enabled, false, "business later")
	for id in MessagesConfig.KINDS do
		eq(
			id:lower():find("job") == nil and id:lower():find("offer") == nil,
			true,
			"job offers stay on Grind Line"
		)
	end
	eq(MessagesConfig.SHOPS.CommunityCenter.npc, "Collins", "Mr. Collins writes for the Community Center")
	eq(NPCs.Collins ~= nil, true, "and he exists")
	local box = Inbox.empty()
	local m = Inbox.add(
		box,
		MessagesConfig,
		"Thanks",
		"Henderson",
		"Thank you!",
		100,
		{ Label = "Open Grind Line", Kind = "OpenApp", Target = "GrindLine" }
	)
	eq(m and m.Id, 1, "added")
	eq(m and m.Button and m.Button.Target, "GrindLine", "with its button")
	eq(select(2, Inbox.add(box, MessagesConfig, "Career", "Collins", "A course", 101)), "KindOff", "not yet")
	eq(
		select(2, Inbox.add(box, MessagesConfig, "JobOffer", "Henderson", "Mow?", 101)),
		"UnknownKind",
		"never"
	)
	local junkButton = Inbox.add(
		box,
		MessagesConfig,
		"ShopNews",
		"Threads",
		"New in",
		102,
		{ Label = "Go", Kind = "Teleport", Target = "x" }
	)
	eq(junkButton and junkButton.Button, nil, "only known buttons")
	Inbox.add(box, MessagesConfig, "Thanks", "Henderson", "Again, thanks", 103)
	eq(Inbox.unread(box), 3, "three unread")
	eq(Inbox.unreadBy(box).Henderson, 2, "two from Mrs. Henderson")
	eq(table.concat(Inbox.threads(box), ","), "Henderson,Threads", "latest sender first")
	eq(Inbox.markRead(box, "Henderson"), 2, "read")
	eq(Inbox.unread(box), 1, "one left")
	for i = 1, MessagesConfig.CAP + 5 do
		Inbox.add(box, MessagesConfig, "Community", "CommunityCenter", `Run {i}`, 200 + i)
	end
	eq(#box.List, MessagesConfig.CAP, "capped")
	eq(box.List[1].Text, `Run {MessagesConfig.CAP + 5}`, "newest first")
	local long = Inbox.add(box, MessagesConfig, "Thanks", "Henderson", string.rep("a", 1000), 999)
	eq(long and #long.Text, MessagesConfig.TEXT_MAX, "kept short")
	local cleaned = Inbox.clean({
		List = {
			{ Id = 7, Kind = "Thanks", From = "Henderson", Text = "Hi", At = 1, Read = true },
			{ Id = "x" },
			"junk",
			{ Id = 9, Kind = "Nope", From = "A", Text = "B", At = 1 },
		},
		NextId = 3,
	}, MessagesConfig)
	eq(#cleaned.List, 1, "bad entries dropped")
	eq(cleaned.NextId, 8, "ids never reused")
	eq(#Inbox.clean(nil, MessagesConfig).List, 0, "nothing -> empty")
end)

-- Phase 7.4: the Messages app's words and rules (Config/MessageTexts, Util/MessageRules).
local function msgPick(n: number): number
	return 1 + (0 * n)
end

local function allMessageTexts(): { string }
	local out = {}
	for _, set in MessageTexts.THANKS do
		for _, line in set.great do
			table.insert(out, line)
		end
		for _, line in set.good do
			table.insert(out, line)
		end
	end
	for _, lines in MessageTexts.RELATION do
		for _, line in lines do
			table.insert(out, line)
		end
	end
	for _, byJob in MessageTexts.SPECIAL do
		for _, lines in byJob do
			for _, line in lines do
				table.insert(out, line)
			end
		end
	end
	for _, line in MessageTexts.INTROS do
		table.insert(out, line)
	end
	for _, shop in MessageTexts.SHOP_LINES do
		for _, line in shop.lines do
			table.insert(out, line)
		end
		if shop.range then
			table.insert(out, shop.range)
		end
	end
	for _, line in MessageTexts.PRODUCT_LINES do
		table.insert(out, line)
	end
	for _, info in MessageTexts.STORE_INFO do
		table.insert(out, info.text)
	end
	for _, m in MessageTexts.COMMUNITY do
		for _, line in m.texts do
			table.insert(out, line)
		end
	end
	return out
end

local function validButton(b: any): boolean
	if not MessagesConfig.BUTTONS[b.Kind] then
		return false
	elseif b.Kind == "OpenApp" then
		return MessagesConfig.BUTTON_APPS[b.Target] == true and Apps.get(b.Target) ~= nil
	elseif b.Kind == "Directions" then
		return MessagesConfig.PLACES[b.Target] ~= nil
	elseif b.Kind == "Product" then
		return Items.get(b.Target) ~= nil
	elseif b.Kind == "Contact" then
		return NPCs[b.Target] ~= nil
	end
	return false
end

test("Level 11's bicycle rounds: eight deliveries on three rounds, fixed pay, measured", function()
	-- (Executive Development, 2026-12-23: "the ten bicycle deliveries as a few rounds, each with three
	-- or four stops, at least 70 s of real work, and fixed pay so riding further never pays more")
	-- each round's packages: its approved destinations and who calls, by the eight they replace
	local ROUNDS = {
		MotorRowParcelRound = {
			caller = "Hayes",
			s = 90,
			measured = 87.4,
			drops = {
				{ "Westbridge Auto Service's check-in", 279, -685.8 }, -- Hardware Order: Auto Service
				{ "Economy Motors' welcome desk", 347.4, -576 }, -- Parcel: Economy Motors
				{ "Premier Automotive's reception", 269.3, -556.5 }, -- Parcel: Premier Automotive
			},
		},
		WestParcelRound = {
			caller = "Hayes",
			s = 90,
			measured = 84.8, -- with the walk to the bike at Lakeside
			drops = {
				{ "Town Hall's reception", -142.5, -478.15 }, -- Office Parcel: Town Hall
				{ "Lakeside Event Rentals' reception", -271, -697.7 }, -- Event Supplies: Lakeside
				{ "the T&L Academy's enrollment counter", -658.25, -860.25 }, -- Maintenance Supplies
			},
		},
		TownHallDocuments = {
			caller = "Bennett",
			s = 90,
			measured = 91.6, -- the lobby's hand-over and pickup one visit
			drops = {
				{ "the Community Center's lobby" }, -- Community Notices (its counter)
				{ "Town Hall's reception", -142.5, -478.15 }, -- the papers it was (approved)
				{ "the T&L Academy's enrollment counter", -658.25, -860.25 }, -- Documents: T&L Academy
			},
		},
	}
	-- the eight they replace, and the two retired (Julie, "yes use the plan"): no job, order,
	-- customer or thank-you left
	for _, id in
		{
			"HardwareAutoService",
			"AcademySupplies",
			"ParcelEconomy",
			"ParcelPremier",
			"OfficeParcel",
			"EventSupplies",
			"AcademyDocuments",
			"CommunityNotices",
			"ProduceOrder",
			"KitchenIngredients",
		}
	do
		eq(
			Jobs[id] == nil and Groceries.ORDERS[id] == nil and MessageTexts.FAMILY[id] == nil,
			true,
			`{id}: on a round`
		)
		for npcId, npc in NPCs do
			if type(npc) == "table" and npc.id == npcId then
				eq(
					table.find(npc.jobs, id) == nil and npc.needs[id] == nil,
					true,
					`{id}: not {npcId}'s alone`
				)
			end
		end
	end
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end
	-- the path sums: the straight line × 1.15 at the bike's 26 studs a second, 3 s at the start and
	-- 8 s at each counter after, the model that gives Level 12's rounds 72 and 74 s (68 to 77 measured)
	local COUNTER = { CommunityCenter = { 52, -118 } } -- the lobby's service point
	local function point(p: any): { x: number, z: number }
		if p.at then
			return { x = p.at[1], z = p.at[3] }
		end
		local c = COUNTER[p.counter[1]]
		return { x = c[1], z = c[2] }
	end
	local n = 0
	for id, want in ROUNDS do
		n += 1
		local job, route = Jobs[id], Deliveries.byId[id]
		eq(job ~= nil and job.cargoRoute == id and route ~= nil, true, `{id}: a round`)
		eq(job.unlockLevel == 11 and job.pending == nil, true, `{id}: Level 11, measured and offered`)
		eq(Calls.isDelivery(job), true, `{id}: the delivery mechanic`)
		eq(route.caller, want.caller, `{id}: {want.caller}'s`)
		eq(
			table.find(NPCs[want.caller].jobs, id) ~= nil and #NPCs[want.caller].needs[id] > 0,
			true,
			`{id}: {want.caller} asks for it`
		)
		eq(MessageTexts.FAMILY[id], "Delivery", `{id}: a delivery's thank-you`)
		-- one size: fixed pay, whatever the ride (riding further never pays more)
		eq(#route.sizes, 1, `{id}: one size, one pay`)
		local size = route.sizes[1]
		eq(size.level == 11 and size.packages == 3, true, `{id}: three packages from Level 11`)
		eq(size.packages <= 4, true, `{id}: within the bike's 4 units (T&L)`)
		eq(table.concat(route.transport, ","), "Bicycle", `{id}: on the bike`)
		local s = size.estimatedSeconds
		eq(s, want.s, `{id}: {want.s} s`)
		eq(s % 15 == 0 and s >= 70 and s <= 300, true, `{id}: {s} s, within 70 s to 5 minutes`)
		eq(size.pay == job.pay and job.pay == r5(125 * s / 60), true, `{id}: pay by the framework`)
		-- three or more stops and a cargo route: +20%
		eq(size.xp == job.xp and job.xp == r5(70 * (s + 25) / 60 * 1.2), true, `{id}: XP by the framework`)
		eq(
			size.skills.Logistics == r5(50 * s / 60) and size.skills.CustomerService == 10,
			true,
			`{id}: skills`
		)
		-- each package to its approved destination
		eq(#route.drops, #want.drops, `{id}: {#want.drops} destinations`)
		for i, d in want.drops do
			local drop = route.drops[i]
			eq(drop.name, d[1], `{id}: package {i} to {d[1]}`)
			if d[2] then
				eq(drop.at[1] == d[2] and drop.at[3] == d[3], true, `{id}: {d[1]}'s spot`)
			else
				eq(drop.counter and drop.counter[1], "CommunityCenter", `{id}: the lobby's counter`)
			end
		end
		-- its start holds a route slot; each later pickup is a counter on the way
		local start = Groceries.ORDERS[route.pickups[1]]
		eq(route.pickups[1], id, `{id}: starts at its own counter`)
		eq(start.slotName == "route" and start.slots == Deliveries.ROUTE_SLOTS, true, `{id}: a route slot`)
		local stops, pickupStop = {}, {}
		for k = 2, #route.pickups do
			local order = Groceries.ORDERS[route.pickups[k]]
			eq(
				order ~= nil and order.pickupName ~= nil and order.drops == nil,
				true,
				`{id}: pickup {k} on the way`
			)
			table.insert(stops, { kind = "Pickup", at = point(order) })
			pickupStop[route.pickups[k]] = #stops
		end
		local categories = Deliveries.categoriesFor(route, size.packages)
		for i, category in categories do
			local from = route.pickupFor[category]
			eq(from ~= nil and table.find(route.pickups, from) ~= nil, true, `{id}: package {i}'s counter`)
			eq(Deliveries.WEIGHT[category] ~= nil, true, `{id}: {category} has its share`)
			local drop = route.drops[(i - 1) % #route.drops + 1]
			table.insert(stops, { kind = "Drop", at = point(drop), needs = pickupStop[from] })
		end
		local order, length = DeliveryRoute.bestOrder(point(start), stops)
		local seen = {}
		for _, k in order do
			local need = stops[k].needs
			eq(need == nil or seen[need] == true, true, `{id}: each package after its pickup`)
			seen[k] = true
		end
		local seconds = length * 1.15 / 26 + 3 + 8 * #stops
		eq(seconds >= 70, true, `{id}: {math.floor(seconds)} s of riding and handing over, at least 70`)
		-- (2026-12-23) measured in Studio: the ride along the paths, every pickup and hand-over played
		eq(math.abs(want.measured - s) <= 7.5, true, `{id}: its measured {want.measured} s rounds to {s} s`)
	end
	eq(n, 3, "three rounds")
	-- Town Hall Documents is still Level 11's first call, and its saved counts are its own
	eq(Calls.FIRST_CALL.jobId, "TownHallDocuments", "the first Level 11 call")
end)

test("messages 7.4: every job can be thanked, every customer introduces themselves", function()
	for id, job in Jobs do
		if type(job) == "table" and job.id == id then
			local family = MessageTexts.FAMILY[id]
			eq(family ~= nil and MessageTexts.THANKS[family] ~= nil, true, `{id} has thank-yous`)
		end
	end
	for jobId, family in MessageTexts.FAMILY do
		eq(Jobs[jobId] ~= nil, true, `{jobId} is a real job`)
		local set = MessageTexts.THANKS[family]
		eq(set ~= nil and #set.great >= 2 and #set.good >= 2, true, `{family}: variations`)
	end
	for npcId, byJob in MessageTexts.SPECIAL do
		eq(NPCs[npcId] ~= nil, true, `{npcId} is a customer`)
		for jobId in byJob do
			eq(table.find(NPCs[npcId].jobs, jobId) ~= nil, true, `{npcId} really asks for {jobId}`)
		end
	end
	for npcId, npc in NPCs do
		if type(npc) == "table" and npc.id == npcId and npc.district == nil then
			eq(type(MessageTexts.INTROS[npcId]), "string", `{npcId} introduces themselves`)
		end
	end
	-- (Level 11) every Westbridge customer is introduced once, by someone they know
	local introduced = {}
	local introLevel: number? = nil
	for i, entry in MessageTexts.WESTBRIDGE_INTROS do
		eq(NPCs[entry.from] ~= nil, true, `introduction {i} is from a customer`)
		eq(validButton(entry.button) and entry.button.Kind == "Directions", true, `introduction {i} has directions`)
		eq(#entry.text > 0 and #entry.about > 0, true, `introduction {i} has words`)
		for _, id in entry.about do
			eq(NPCs[id] ~= nil and NPCs[id].district ~= nil, true, `introduction {i}: {id} is in Westbridge`)
			eq(introduced[id], nil, `{id} introduced once`)
			introduced[id] = i
		end
		if entry.after then
			-- the customer it waits on comes earlier in the chain (or is from Maplewood)
			local at = introduced[entry.after]
			eq(NPCs[entry.after].district == nil or (at ~= nil and at < i), true, `introduction {i} waits on an earlier one`)
		end
		-- its sender is met first: a Maplewood customer or one introduced before it
		eq(NPCs[entry.from].district == nil or (introduced[entry.from] or i) < i, true, `introduction {i}'s sender is known`)
		-- (2026-12-19 evening) one level per introduction, Level 11's before Level 12's
		local level = NPCs[entry.about[1] ].levelRequired
		for _, id in entry.about do
			eq(NPCs[id].levelRequired, level, `introduction {i}: one level`)
		end
		eq(level >= (introLevel or 0), true, `introduction {i}: in level order`)
		introLevel = level
	end
	for npcId, npc in NPCs do
		if npc.district ~= nil then
			eq(introduced[npcId] ~= nil, true, `{npcId} is introduced`)
			eq(MessageTexts.INTROS[npcId], nil, `{npcId} comes through Westbridge's introductions`)
		end
	end
	eq(MessageTexts.WESTBRIDGE_WELCOME.from, "Collins", "Mr. Collins welcomes the player to Westbridge")
	eq(
		MessageTexts.WESTBRIDGE_WELCOME.text,
		"Congratulations! You've built a great reputation here in Maplewood. Businesses across Westbridge are looking for reliable people like you, and I've been putting in a good word. Keep an eye on your phone — new opportunities are coming your way.",
		"the welcome, word for word (Julie, 2026-12-19)"
	)
	for npcId, b in MessageTexts.INTRO_BUTTONS do
		eq(NPCs[npcId] ~= nil and validButton(b), true, `{npcId}'s introduction button`)
	end
	for id, shop in MessagesConfig.SHOPS do
		eq(shop.npc ~= nil and NPCs[shop.npc :: string] ~= nil, true, `{id} has an owner who writes`)
	end
	for shopId, s in MessageTexts.SHOP_LINES do
		eq(MessagesConfig.SHOPS[shopId] ~= nil and MessagesConfig.PLACES[shopId] ~= nil, true, shopId)
	end
	for id in MessageTexts.PRODUCT_LINES do
		eq(Items.get(id) ~= nil or table.find(Lifestyle.WEAR_SLOTS, id) ~= nil, true, `{id} is real`)
	end
	for _, m in MessageTexts.COMMUNITY do
		eq(NPCs[m.from] ~= nil and (m.from == "Collins" or m.from == "Foster"), true, `{m.id} sender`)
		eq(m.event == nil or Events.byId[m.event] ~= nil, true, `{m.id}: a real event`)
		eq(m.button == nil or validButton(m.button), true, `{m.id} button`)
	end
	eq(
		MessagesConfig.PLACES.Fountain.at[1],
		Events.byId.RunningClub.meetingPoint.x,
		"the fountain is the meeting point"
	)
end)

test("messages 7.4: the words promise nothing and sell nothing that isn't there", function()
	for _, line in allMessageTexts() do
		local lower = string.lower(line)
		eq(#line <= MessagesConfig.TEXT_MAX and #line > 10, true, `length: {line}`)
		for _, word in
			{
				"$",
				"% off",
				"discount",
				"sale",
				"xp",
				"reward",
				"bonus",
				"limited",
				"hurry",
				"today only",
				"free",
			}
		do
			eq(string.find(lower, word, 1, true), nil, `"{word}" in: {line}`)
		end
		for _, word in { "can you", "could you", "would you be able" } do
			eq(string.find(lower, word, 1, true), nil, `no job offers ("{word}"): {line}`)
		end
		eq(select(2, string.gsub(line, "{", "")), select(2, string.gsub(line, "}", "")), `braces: {line}`)
	end
	-- the examples from the brief are used word for word
	eq(
		MessageTexts.SPECIAL.Henderson.Gardening[1],
		"My garden looks absolutely wonderful! Thank you for taking such good care of it.",
		"Henderson"
	)
	eq(
		MessageTexts.INTROS.Wilson,
		"Welcome to Hartwell Hardware. It's always good to know someone reliable in the neighborhood.",
		"Wilson"
	)
	eq(
		MessageRules.fill("Thanks for walking {dog}. {dog} loved it!", { dog = "Pepper" }),
		"Thanks for walking Pepper. Pepper loved it!",
		"fill"
	)
	eq(
		MessageRules.fill("The {item} is in. {summary} Come see!", { item = "Bike" }),
		"The Bike is in. Come see!",
		"a missing blank drops out"
	)
end)

test("messages 7.4: thank-yous by quality, relationship, chance and cooldowns", function()
	local function thanks(over: { [string]: any }): (any, string?)
		local a: any = {
			config = MessagesConfig,
			texts = MessageTexts,
			npc = NPCs.Davis,
			jobId = "DogWalking",
			job = Jobs.DogWalking,
			quality = 1,
			jobsDone = 1,
			now = 100000,
			state = MessageRules.emptyState(),
			roll = 0,
			pick = msgPick,
		}
		for k, v in over do
			a[k] = v
		end
		return MessageRules.thanks(a)
	end
	local m = thanks({})
	eq(m and m.kind, "Thanks", "sent")
	eq(m and m.from, "Davis", "from Mr. Davis")
	eq(m and m.text, "Thanks for taking care of Pepper. She certainly enjoyed her walk!", "his own words")
	eq(m and m.button, nil, "the service adds Contacts")
	local generic = thanks({
		pick = function(n)
			return n
		end,
	})
	eq(generic and generic.text:find("Pepper", 1, true) ~= nil, true, "the dog's name filled in")
	eq(generic and generic.text:find("{", 1, true), nil, "no blanks left")
	eq(select(2, thanks({ quality = 0.5 })), "Quality", "poor work: no thanks")
	eq(select(2, thanks({ roll = 0.7 })), "Chance", "not every job (new 60%)")
	eq(thanks({ roll = 0.5 }) ~= nil, true, "new customers thank most often")
	eq(select(2, thanks({ roll = 0.5, jobsDone = 3 })), "Chance", "returning 30%")
	eq(select(2, thanks({ roll = 0.25, jobsDone = 9 })), "Chance", "regular 20%")
	eq(MessageRules.relationship(1), "New", "first job")
	eq(MessageRules.relationship(4), "Returning", "returning")
	eq(MessageRules.relationship(5), "Regular", "regular")
	local state = MessageRules.emptyState()
	MessageRules.remember(state, m :: any, 100000)
	eq(select(2, thanks({ state = state, now = 100000 + 600 })), "CustomerCooldown", "same customer: 30 min")
	eq(
		select(2, thanks({ state = state, npc = NPCs.Henderson, jobId = "Gardening", now = 100000 + 60 })),
		"Cooldown",
		"anyone: 7 min"
	)
	eq(
		thanks({ state = state, npc = NPCs.Henderson, jobId = "Gardening", now = 100000 + 600 }) ~= nil,
		true,
		"after 7 min"
	)
	eq(state.LastAny, nil, "a thank-you doesn't hold back the routine messages")
	local great = thanks({ npc = NPCs.Brooks, jobId = "CarWash", job = Jobs.CarWash, quality = 1 })
	local good = thanks({ npc = NPCs.Brooks, jobId = "CarWash", job = Jobs.CarWash, quality = 0.8 })
	eq(
		great and great.text,
		MessageTexts.THANKS.Car.great[1] .. " " .. MessageTexts.RELATION.New[1],
		"great work, new customer"
	)
	eq(
		good and good.text,
		MessageTexts.THANKS.Car.good[1] .. " " .. MessageTexts.RELATION.New[1],
		"good work"
	)
end)

test("messages 7.4: introductions come once, only when the customer is really ready", function()
	local state = MessageRules.emptyState()
	local due = MessageRules.introsDue(NPCs :: any, MessageTexts, 5, 2, { Henderson = true }, state)
	local set = {}
	for _, id in due do
		set[id] = true
	end
	eq(set.Henderson, nil, "met on a call: no introduction")
	eq(set.Cooper, true, "Mr. Cooper (level 5, 2 stars)")
	eq(set.Collins, nil, "Mr. Collins needs level 6")
	eq(set.Reed, nil, "Miss Reed needs level 6")
	eq(due[1], "Cooper", "the newest first")
	local few = MessageRules.introsDue(NPCs :: any, MessageTexts, 5, 1, {}, state)
	eq(table.find(few, "Cooper"), nil, "stars matter too")
	local m = MessageRules.intro(MessageTexts, "Harper")
	eq(m.kind, "NewCustomer", "an introduction")
	eq(
		m.text,
		"Hello! I'm Ms. Harper, the owner of Threads on Main Street. I hear you've been doing some excellent work around Maplewood.",
		"her words"
	)
	eq(m.button and m.button.Kind, "Directions", "directions to Threads")
	MessageRules.remember(state, MessageRules.intro(MessageTexts, "Cooper"), 50)
	eq(
		table.find(MessageRules.introsDue(NPCs :: any, MessageTexts, 5, 2, {}, state), "Cooper"),
		nil,
		"once only"
	)
	eq(MessagesConfig.KINDS.NewCustomer.keep, true, "kept when old messages are trimmed")
end)

local function shopArgs(over: { [string]: any }): any
	local owned = over.owned or {}
	local a: any = {
		config = MessagesConfig,
		texts = MessageTexts,
		items = Items.LIST,
		tierName = function(item)
			-- (as MessageService's) only a range that's on sale is announced as one
			local t = Items.tier(item)
			return if t and t.active then t.name else nil
		end,
		level = 5,
		owns = function(id)
			local item = Items.get(id)
			return owned[id] == true or (item ~= nil and Items.isStandard(item))
		end,
		bestTier = function(slot)
			local best = 0
			for id in owned do
				local item = Items.get(id)
				if item and item.category == "Equipment" and item.slot == slot then
					best = math.max(best, item.tier)
				end
			end
			return best
		end,
		knows = function(npcId)
			return (over.knows or { Cooper = true, Harper = true, Wilson = true, Russo = true })[npcId]
				== true
		end,
		wearSlot = function(item)
			local piece = Lifestyle.get(item.id)
			return piece and (piece :: any).wear
		end,
		now = 100000,
		state = over.state or MessageRules.emptyState(),
		pick = msgPick,
	}
	for k, v in over do
		if a[k] ~= nil and k ~= "knows" and k ~= "state" then
			a[k] = v
		end
	end
	return a
end

test("messages: the first Commercial tool is never announced as a range (2026-12-24)", function()
	local sold = table.clone(Items.get("CommercialPressureWasher") :: any)
	sold.available = true
	local a = shopArgs({ level = 12, owned = { ProPressureWasher = true } })
	a.items = { sold }
	for _ = 1, 8 do
		local news = MessageRules.shopNews(a)
		if not news then
			break
		end
		if news.key:sub(1, 5) == "info:" then
			break -- (a store's own news: the washer has been announced)
		end
		eq(news.text:find("equipment range", 1, true), nil, news.text)
		eq(news.key, "CommercialPressureWasher", "about the washer itself")
		MessageRules.remember(a.state, news, 100000)
		a.state.ShopBy = {}
	end
	local asIs = shopArgs({ level = 12 })
	local hidden = table.clone(Items.get("CommercialPressureWasher") :: any)
	hidden.available = false
	asIs.items = { hidden }
	local quiet = MessageRules.shopNews(asIs)
	eq(quiet == nil or quiet.key ~= "CommercialPressureWasher", true, "silent while it's off sale")
end)

test("messages 7.4: shop news is about real products the player can buy and doesn't own", function()
	local m = MessageRules.shopNews(shopArgs({}))
	local firstItem = m and Items.get(string.match(m.key, "([^|]+)$"))
	eq(firstItem and firstItem.requires.level, 5, "what level 5 just opened comes first")
	eq(m and m.button and m.button.Kind, "Product", "opens the product in Shopping")
	-- the bike, when it comes, in the brief's words
	local bikeState = MessageRules.emptyState()
	local bike = nil
	for _ = 1, 10 do
		local news = MessageRules.shopNews(shopArgs({ state = bikeState }))
		if not news or news.key == "CruiserBicycle" then
			bike = news
			break
		end
		MessageRules.remember(bikeState, news, 100000)
		bikeState.ShopBy = {}
	end
	eq(bike and bike.from, "Cooper", "Mr. Cooper writes about the bike")
	eq(bike and bike.text, MessageTexts.PRODUCT_LINES.CruiserBicycle, "the brief's line")
	local state = MessageRules.emptyState()
	local sent = {}
	for _ = 1, 80 do
		local news = MessageRules.shopNews(shopArgs({ state = state, owned = { CruiserBicycle = true } }))
		if not news then
			break
		end
		-- every message: a real item this player can buy now, not owned
		local itemId = string.match(news.key, "([^|]+)$")
		local item = Items.get(itemId)
		if item then
			eq(
				item.available == true and item.price > 0 and not Items.isRobux(item),
				true,
				`{itemId} on sale`
			)
			eq(((item.requires and item.requires.level) or 1) <= 5, true, `{itemId} open at level 5`)
			eq(itemId ~= "CruiserBicycle", true, "never what's owned")
			eq(sent[itemId], nil, `{itemId} advertised once`)
			sent[itemId] = true
		end
		MessageRules.remember(state, news, 100000)
		state.ShopBy = {} -- (spacing tested below)
	end
	eq(
		MessageRules.shopNews(shopArgs({ state = state, owned = { CruiserBicycle = true } })),
		nil,
		"runs out: nothing invented"
	)
	local runners = 0
	for _, line in allMessageTexts() do
		if line == MessageTexts.PRODUCT_LINES.Feet then
			runners += 1
		end
	end
	eq(runners, 1, "the running shoes line exists once")
	-- nobody writes before the player knows them
	eq(MessageRules.shopNews(shopArgs({ knows = {} })), nil, "strangers don't advertise")
	-- the same shop at most once an hour
	local s2 = MessageRules.emptyState()
	MessageRules.remember(s2, m :: any, 100000)
	local next = MessageRules.shopNews(shopArgs({ state = s2, owned = { CruiserBicycle = true } }))
	eq(next ~= nil and m ~= nil and next.from ~= m.from, true, "another shop meanwhile")
	-- Professional equipment: the range line first, then each piece
	local hw = MessageRules.shopNews(shopArgs({ knows = { Wilson = true } }))
	eq(hw and hw.text, MessageTexts.SHOP_LINES.Hartwell.range:gsub("{tier}", "Professional"), "the range")
end)

test("messages 7.4: community messages only about what's really on", function()
	local function community(level: number, stats: any, state: any, now: number?): any
		return MessageRules.community({
			texts = MessageTexts,
			events = Events.byId :: any,
			level = level,
			eventStats = stats,
			now = now or 100000,
			state = state or MessageRules.emptyState(),
			pick = msgPick,
		})
	end
	local m = community(5, {})
	eq(m and m.key, "community:RunningClubInvite", "an invitation to the run")
	eq(m and m.from, "Collins", "from Mr. Collins")
	eq(
		m and m.text,
		"The Maplewood Running Club meets at the fountain every hour, on the hour. We'd love to see you there!",
		"real time and place"
	)
	local joined = community(5, { RunningClub = { Joined = 1, Completed = 0 } })
	eq(joined and joined.key, "community:ParkDay", "joined already: no invitation")
	local done = community(5, { RunningClub = { Joined = 2, Completed = 1 } })
	eq(done and done.key, "community:RunningClubRegular", "a runner: see you again")
	local below = community(2, {})
	eq(below and below.key, "community:ParkDay", "the run needs level 3")
	local state = MessageRules.emptyState()
	for _ = 1, 3 do
		local c = community(5, {}, state)
		if c then
			MessageRules.remember(state, c, 100000)
		end
	end
	eq(community(5, {}, state, 100000 + 3600), nil, "each once (the park every 4 hours)")
	local again = community(5, {}, state, 100000 + 4 * 3600)
	eq(again and again.key, "community:ParkDay", "the park again later")
end)

test("messages 7.4: one at a time, spaced, quiet after joining, a small first inbox", function()
	local function due(over: { [string]: any }): any
		local state = over.state or MessageRules.emptyState()
		local a: any = {
			config = MessagesConfig,
			texts = MessageTexts,
			npcs = NPCs,
			level = 5,
			stars = 2,
			met = over.met or { Henderson = true, Russo = true, Harper = true, Wilson = true },
			joinedAt = over.joinedAt or 0,
			now = 100000,
			state = state,
			shop = shopArgs({ state = state }),
			community = {
				texts = MessageTexts,
				events = Events.byId,
				level = 5,
				eventStats = {},
				now = 100000,
				state = state,
				pick = msgPick,
			},
		}
		return a
	end
	local first, metIntros = MessageRules.firstInbox(due({}))
	eq(#first <= MessagesConfig.FREQUENCY.firstInbox, true, "small")
	eq(first[1] and first[1].from, "Cooper", "the customer just ready introduces himself")
	eq(table.find(metIntros, "Henderson") ~= nil, true, "met ones are marked, never sent")
	local kinds = {}
	for _, m in first do
		kinds[m.kind] = (kinds[m.kind] or 0) + 1
	end
	eq((kinds.NewCustomer or 0) <= 2, true, "at most two introductions")
	eq(kinds.Thanks, nil, "no thank-you backlog")
	eq(MessageRules.nextDue(due({})), nil, "nothing before Messages has opened")
	local state = MessageRules.emptyState()
	state.Started = 1
	eq(MessageRules.nextDue(due({ state = state, joinedAt = 100000 - 30 })), nil, "quiet after joining")
	local m = MessageRules.nextDue(due({ state = state }))
	eq(m and m.kind, "NewCustomer", "introductions first")
	MessageRules.remember(state, m, 100000)
	eq(MessageRules.nextDue(due({ state = state })), nil, "then a gap")
	state.LastAny = 100000 - MessagesConfig.FREQUENCY.minGapSeconds
	local n = MessageRules.nextDue(due({ state = state }))
	eq(n ~= nil and n.kind ~= "NewCustomer", true, "the next introduction waits its own gap")
end)

test("messages 7.4: retention keeps introductions, saves stay compatible", function()
	local box = Inbox.empty()
	Inbox.add(box, MessagesConfig, "NewCustomer", "Cooper", "Hello", 1)
	for i = 1, MessagesConfig.CAP + 10 do
		Inbox.add(box, MessagesConfig, "Thanks", "Henderson", `Thanks {i}`, 1 + i)
	end
	eq(#box.List, MessagesConfig.CAP, "capped")
	eq(box.List[#box.List].Kind, "NewCustomer", "the introduction is kept")
	eq(Inbox.markAllRead(box), MessagesConfig.CAP, "mark all read")
	eq(Inbox.unread(box), 0, "none left")
	local clean = MessageRules.cleanState({ Intros = { Cooper = 5, Bad = "x" }, Started = "no", LastAny = 9 })
	eq(clean.Intros.Cooper, 5, "kept")
	eq(clean.Intros.Bad, nil, "junk dropped")
	eq(clean.Started, nil, "bad start")
	eq(clean.LastAny, 9, "times kept")
	eq(next(MessageRules.cleanState(nil).Advertised), nil, "old saves: empty history")
	local fs = require("@lune/fs")
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find("MessageState = {", 1, true) ~= nil, true, "saved for new players")
	-- messages give nothing: the service never pays, levels or rates
	local service = fs.readFile("src/server/Services/MessageService.luau")
	for _, call in { "addCash", "addXp", "recordJob", "Skills.add", "Stars =", "Stars +=" } do
		eq(service:find(call, 1, true), nil, `MessageService doesn't call {call}`)
	end
	eq(MessagesConfig.NOTIFY.phoneToast ~= nil, true, "notifications configurable")
	eq(MessagesConfig.CAP, 60, "retention limit")
end)

-- Level 10: Maplewood Professional (Milestone 7.5) ------------------------------------------------

local fs = require("@lune/fs")

test("level 10 7.5: the milestone, configured, and announced once through the level-up card", function()
	local m = Milestones.byId.MaplewoodProfessional
	eq(m ~= nil and m.level, 10, "Maplewood Professional at level 10")
	eq(m.headline, "Maplewood Professional", "headline")
	eq(m.tagline, "You arrived with nothing. You've earned the trust of an entire community.", "tagline")
	eq(m.app, "Skills", "opens the Skills app")
	local skillsApp = Apps.get("Skills") :: any
	eq(skillsApp.unlockLevel, 10, "Skills at level 10")
	eq(skillsApp.available ~= false, true, "and in the game")
	local cap = Lifestyle.get(m.cap) :: any
	eq(cap and cap.grant and cap.grant.level, 10, "the cap is the level 10 grant")
	local a = Achievements.byId[m.achievement]
	eq(a ~= nil and a.category, "Career", "a Career achievement")
	eq(MessageTexts.MILESTONES[m.message] ~= nil, true, "Mr. Collins's message exists")

	local entries = unlockEntries()
	local e = keysOf(entries)["Milestone:MaplewoodProfessional"]
	eq(e ~= nil and e.level, 10, "on the card at level 10")
	eq(e.always, true, "never credited quietly")
	eq(e.badge, false, "no badge of its own (the Skills app has one)")
	-- a save first checked at level 10 (from before the unlock system) still gets the card
	local quiet = keysOf(Unlocks.quietAt(entries, 10))
	eq(quiet["Milestone:MaplewoodProfessional"], nil, "not credited quietly")
	eq(quiet["App:Skills"] ~= nil, true, "the app is")
	local known = {}
	for key in quiet do
		known[key] = true
	end
	local fresh = Unlocks.fresh(entries, 10, known)
	eq(#fresh, 1, "only the milestone is left to announce")
	eq(Unlocks.milestoneOf(fresh), "MaplewoodProfessional", "found on the card")
	-- a player at level 10 before 7.5 (Skills and the milestone new to them): one card with both
	local before = {}
	for _, x in Unlocks.openAt(entries, 10) do
		if x.key ~= "App:Skills" and x.key ~= "Milestone:MaplewoodProfessional" then
			before[x.key] = true
		end
	end
	eq(#Unlocks.fresh(entries, 10, before), 2, "existing level 10 save: the milestone and Skills, once")
	eq(Unlocks.milestoneOf(Unlocks.fresh(entries, 9, {})), nil, "nothing at level 9")
	local nextLevel = Unlocks.nextAfter(entries, 9)
	eq(nextLevel, 10, "level 9's card points to level 10")
end)

test("Known Around Westbridge: a job for each of Level 11's 12 customers, past jobs counted", function()
	local a = Achievements.byId.KnownAroundWestbridge
	local twelve = a.customers :: { string }
	eq(a.category, "Career", "Career")
	eq(a.group, "Westbridge", "under Westbridge")
	eq(a.rarity, "Gold", "gold")
	eq(a.emblem, "12", "12 on its face")
	eq(a.rewards == nil or #a.rewards == 0, true, "recognition only")
	eq(a.requirement.count, 12, "all 12")
	eq(
		table.concat(twelve, ","),
		"Bennett,Ortiz,Becker,Sawyer,Hayes,Dawson,Delgado,Young,Quinn,Ellis,Jensen,Turner",
		"Level 11's 12 customers"
	)
	-- each is a Level 11 customer with work a call offers, and no job is another customer's too, so
	-- the saved jobs by job tell whose each one was
	local owner = {}
	for id, npc in NPCs do
		if type(npc) == "table" and npc.jobs then
			for _, jobId in npc.jobs do
				if table.find(twelve, id) or table.find(twelve, owner[jobId]) then
					eq(owner[jobId], nil, `{jobId}: one customer's`)
				end
				owner[jobId] = id
			end
		end
	end
	for _, id in twelve do
		local npc = NPCs[id]
		eq(npc ~= nil and npc.levelRequired, 11, `{id}: a Level 11 customer`)
		local offered = false
		for _, jobId in npc.jobs do
			local job = Jobs[jobId]
			offered = offered or (job ~= nil and not job.pending and job.unlockLevel <= 11)
		end
		eq(offered, true, `{id}: a call offers their work at Level 11`)
	end
	-- the statistic, from the save's jobs by job
	local byJob = { TownHallLawn = 2, ForecourtWash = 1, LawnMowing = 9, LotDetail = 0 }
	local data = { Stats = { ByJob = byJob }, Achievements = {} }
	eq(AchievementLogic.customersServed(data, twelve, NPCs :: any), 2, "two served")
	eq(AchievementLogic.customersServed({}, twelve, NPCs :: any), 0, "a blank save")
	local function served(): { [string]: number }
		return { WestbridgeCustomers = AchievementLogic.customersServed(data, twelve, NPCs :: any) }
	end
	for _, id in twelve do
		if id ~= "Turner" then
			byJob[NPCs[id].jobs[1]] = 1
		end
	end
	local new = AchievementLogic.unlock(data, Achievements.LIST, 100, true, served())
	eq(table.find(new, a.id), nil, "11 of 12: not yet")
	eq(AchievementLogic.progress(a, served()).text, "11 / 12 customers", "the progress")
	byJob.FleetDetail = 1
	eq(AchievementLogic.unlock(data, Achievements.LIST, 200, true, served())[1], a.id, "all 12: earned")
	eq(data.Achievements.KnownAroundWestbridge.Backfilled, true, "past jobs counted on joining")
	-- the server: its statistic, and a check after a job for one of them
	local service = fs.readFile("src/server/Services/AchievementService.luau")
	local worked = service:find("AchievementLogic.customersServed(data, a.customers, NPCs :: any)", 1, true)
	eq(worked ~= nil, true, "worked out from the save")
	local career = fs.readFile("src/server/Services/CareerService.luau")
	local checked = career:find("AchievementService.jobFinished(player, info.npcId)", 1, true)
	eq(checked ~= nil, true, "checked after a job")
end)
test("work medals (Julie, 2026-12-23): six on saved counts, past work counted, recognition only", function()
	local MedalArt = require("../src/shared/Config/MedalArt")
	local expected = {
		{ "WorkHardWorker", "Hard Worker", "Finish 100 jobs.", "JobsFinished", 100, "Silver" },
		{ "WorkGrindVeteran", "Grind Veteran", "Finish 500 jobs.", "JobsFinished", 500, "Gold" },
		{ "WorkGrindLegend", "Grind Legend", "Finish 1,000 jobs.", "JobsFinished", 1000, "Elite" },
		{ "WorkPerfectionist", "Perfectionist", "Earn Perfect on 100 jobs.", "PerfectJobs", 100, "Gold" },
		{
			"WorkSpecialDelivery",
			"Special Delivery",
			"Deliver 500 packages.",
			"PackagesDelivered",
			500,
			"Silver",
		},
		{
			"WorkGoalGetter",
			"Goal Getter",
			"Finish all of a week's goals in 10 different weeks.",
			"GoalWeeks",
			10,
			"Gold",
		},
	}
	local work = {}
	for _, a in Achievements.LIST do
		if a.group == "Work" then
			table.insert(work, a)
		end
	end
	eq(#work, #expected, "six")
	for i, row in expected do
		local a = work[i]
		eq(a.id, row[1], `{i}: its id is its picture's file name`)
		eq(a.name, row[2], `{a.id} name`)
		eq(a.description, row[3], `{a.id} wording`)
		eq(a.requirement.stat, row[4], `{a.id} count`)
		eq(a.requirement.count, row[5], `{a.id} target`)
		eq(a.rarity, row[6], `{a.id} metal`)
		eq(a.category, "Career", `{a.id} under Career`)
		eq(a.rewards == nil and a.announcedBy == nil and a.customers == nil, true, `{a.id}: recognition only`)
		eq(AchievementLogic.STATS[a.requirement.stat] ~= nil, true, `{a.id}: read from the save`)
		-- Julie's pictures (uploaded with her yes, 2026-12-23): in colour, and grey until it's earned
		eq(MedalArt[a.id] ~= nil and MedalArt[a.id].locked ~= nil, true, `{a.id}: both pictures`)
	end
	-- each count is one saved number; a save from before it, or a damaged one, reads 0
	local blank = AchievementLogic.stats({})
	for _, stat in { "JobsFinished", "PerfectJobs", "PackagesDelivered", "GoalWeeks" } do
		eq(blank[stat], 0, `{stat}: a blank save`)
	end
	eq(AchievementLogic.stats({ Stats = "x", Goals = 5 }).GoalWeeks, 0, "a damaged save")
	local function save(jobs: number, perfect: number, packages: number, weeks: number): any
		return {
			Stats = { JobsCompleted = jobs, PerfectJobs = perfect, PackagesDelivered = packages },
			Goals = { Weeks = weeks },
			Achievements = {},
		}
	end
	local function earned(data: any, backfilled: boolean): string
		local out = {}
		for _, id in AchievementLogic.unlock(data, Achievements.LIST, 50, backfilled) do
			if Achievements.byId[id].group == "Work" then
				table.insert(out, id)
			end
		end
		table.sort(out)
		return table.concat(out, ",")
	end
	eq(earned(save(99, 99, 499, 9), false), "", "one short of each")
	eq(
		earned(save(100, 100, 500, 10), false),
		"WorkGoalGetter,WorkHardWorker,WorkPerfectionist,WorkSpecialDelivery",
		"each exactly at its count"
	)
	eq(earned(save(1000, 0, 0, 0), false), "WorkGrindLegend,WorkGrindVeteran,WorkHardWorker", "1,000 jobs")
	-- past work, on joining: saved as backfilled, once, and announced in one notice for all
	local d = save(1200, 150, 800, 12)
	eq(#string.split(earned(d, true), ","), 6, "all six for past work")
	for _, a in work do
		eq(d.Achievements[a.id].Backfilled, true, `{a.id}: past progress`)
	end
	eq(
		AchievementLogic.backfillText({ "a", "b", "c", "d", "e", "f" }),
		"6 achievements unlocked for your past progress"
	)
	eq(earned(d, false), "", "never twice")
	-- the save itself: only the medals are written, never the counts
	eq(
		d.Stats.JobsCompleted + d.Stats.PerfectJobs + d.Stats.PackagesDelivered + d.Goals.Weeks,
		2162,
		"counts kept"
	)
	local stats = AchievementLogic.stats(save(37, 12, 140, 3))
	eq(AchievementLogic.progress(Achievements.byId.WorkHardWorker, stats).text, "37 / 100 jobs", "jobs")
	eq(AchievementLogic.progress(Achievements.byId.WorkPerfectionist, stats).text, "12 / 100 Perfect jobs")
	eq(AchievementLogic.progress(Achievements.byId.WorkSpecialDelivery, stats).text, "140 / 500 packages")
	eq(AchievementLogic.progress(Achievements.byId.WorkGoalGetter, stats).text, "3 / 10 weeks", "weeks")
	-- (Executive Development) "1,000" with its comma, as the description writes it
	local legend = Achievements.byId.WorkGrindLegend
	eq(AchievementLogic.progress(legend, stats).text, "37 / 1,000 jobs", "the server's line")
	local MedalView = require("../src/shared/Util/MedalView")
	eq(MedalView.progress(legend, stats).text, "37 of 1,000 jobs", "the phone's line")
	eq(MedalView.moreText(legend, MedalView.progress(legend, stats)), "963 more jobs", "what's left")
	eq(MedalView.moreText(legend, MedalView.progress(legend, {})), "1,000 more jobs", "none yet")
	eq(MedalView.progress(legend, { JobsFinished = 1200 }).text, "1,000 of 1,000 jobs", "capped")
	local rows = { { 0, "0" }, { 999, "999" }, { 1000, "1,000" }, { 1234567, "1,234,567" } }
	for _, row in rows do
		eq(MedalView.number(row[1]), row[2], `{row[1]}`)
	end
	local view = fs.readFile("src/client/Phone/AchievementsView.luau")
	eq(view:find("<b>{p.current} of {p.target}", 1, true), nil, "the tab's lines use them too")
	eq(view:find("tostring(p.current)", 1, true), nil, "and the medal's page")
	eq(view:find("{p.left} more to go", 1, true), nil, 'and "1,000 more to go"')
	-- the drawn medal (until the pictures are in): "1000" smaller, so it stays inside the ring
	local medal = fs.readFile("src/client/Controllers/Medal.luau")
	eq(medal:find("if #a.emblem >= 4 then 0.23", 1, true) ~= nil, true, "four figures fit")
	-- the server: after a job, after a finished week, and on joining with one notice
	local service = fs.readFile("src/server/Services/AchievementService.luau")
	local afterJob = service:find("local read = AchievementLogic.STATS[a.requirement.stat]", 1, true)
	eq(afterJob ~= nil, true, "a job that reaches a count")
	local retention = fs.readFile("src/server/Services/RetentionService.luau")
	eq(
		retention:find("AchievementService.check(player) -- (work medals)", 1, true) ~= nil,
		true,
		"a finished week"
	)
	eq(
		service:find([[if backfilled then "Backfilled" else "Unlocked"]], 1, true) ~= nil,
		true,
		"one notice on joining"
	)
end)
test("level 10 7.5: the Career achievement by level only, once, with no notice of its own", function()
	local a = Achievements.byId.MaplewoodProfessional
	eq(a.requirement.stat, "PlayerLevel", "earned by the level")
	eq(a.requirement.count, 10, "level 10")
	eq(a.announcedBy, "LevelCard", "the card is its one celebration")
	eq(a.rewards == nil or #a.rewards == 0, true, "no reward of its own")
	local data = { Achievements = {} }
	local new = AchievementLogic.unlock(data, Achievements.LIST, 100, false, { PlayerLevel = 9 })
	eq(#new, 0, "not at level 9")
	new = AchievementLogic.unlock(data, Achievements.LIST, 200, true, { PlayerLevel = 10 })
	eq(new[1], "MaplewoodProfessional", "at level 10 (a save already there: backfilled)")
	eq(data.Achievements.MaplewoodProfessional.At, 200, "with its time")
	eq(#AchievementLogic.unlock(data, Achievements.LIST, 300, false, { PlayerLevel = 10 }), 0, "once")
	eq(AchievementLogic.view(data, Achievements.LIST, { PlayerLevel = 10 }).stats.PlayerLevel, 10, "progress")
	eq(AchievementLogic.stats({}).PlayerLevel, nil, "only the server knows the level")
	local service = fs.readFile("src/server/Services/AchievementService.luau")
	eq(service:find('a.announcedBy ~= "LevelCard"', 1, true) ~= nil, true, "no separate notice")
end)

test("level 10 7.5: Mr. Collins's message, once, kept, honest about Westbridge", function()
	local msg = MessageTexts.MILESTONES.MaplewoodProfessional
	eq(msg.from, "Collins", "from Mr. Collins")
	eq(NPCs.Collins ~= nil, true, "his existing identity and portrait")
	eq(#msg.text <= MessagesConfig.TEXT_MAX, true, `fits ({#msg.text} of {MessagesConfig.TEXT_MAX})`)
	eq(msg.text:find("When the time comes", 1, true) ~= nil, true, "Westbridge is for later")
	for _, word in { "$", "reward", "travel", "today", "right now", "head to", "discount", "XP" } do
		eq(msg.text:find(word, 1, true), nil, `promises nothing ({word})`)
	end
	eq(MessagesConfig.KINDS.Milestone.keep, true, "kept when the inbox trims")
	eq(MessagesConfig.KINDS.Career.enabled, false, "career messages stay off")
	eq(MessagesConfig.KINDS.Business.enabled, false, "business messages stay off")
	-- kept past 70 routine messages
	local box = Inbox.empty()
	local saved = Inbox.add(box, MessagesConfig, "Milestone", msg.from, msg.text, 1, msg.button)
	eq(saved ~= nil, true, "added")
	eq(saved and saved.Button and saved.Button.Target, "Skills", "its button opens Skills")
	for i = 1, 70 do
		Inbox.add(box, MessagesConfig, "Thanks", "Davis", `thanks {i}`, 1 + i)
	end
	local found = false
	for _, m in box.List do
		found = found or m.Kind == "Milestone"
	end
	eq(found, true, "never trimmed")
	eq(#box.List, MessagesConfig.CAP, "the list still capped")
	-- remembered in the save, once
	eq(next(MessageRules.emptyState().Milestones), nil, "new saves: none sent")
	local state = MessageRules.cleanState({ Milestones = { MaplewoodProfessional = 55 } })
	eq(state.Milestones.MaplewoodProfessional, 55, "kept by cleaning")
	eq(next(MessageRules.cleanState(nil).Milestones), nil, "old saves safe")
	local service = fs.readFile("src/server/Services/MessageService.luau")
	eq(service:find("if state.Milestones[id] then", 1, true) ~= nil, true, "once")
	eq(service:find("state.Milestones[id] = now", 1, true) ~= nil, true, "saved with the message")
end)

test("level 10 7.5: the work history comes from the save only", function()
	local data = {
		Cash = 40,
		Stars = 9,
		Stats = {
			JobsCompleted = 12,
			LifetimeEarnings = 1500,
			TipsEarned = 200,
			PerfectJobs = 3,
			ByJob = { LawnMowing = 5, CarWash = 5, DogWalking = 2, Gone = 50 },
		},
		SkillXP = { Landscaping = 175, AutomotiveCare = 225, CustomerService = 60, Bogus = 999 },
		SkillStats = { CustomerService = { jobs = 12, rated = 10, qualityTotal = 935, perfect = 3 } },
		Contacts = { Davis = { jobsDone = 2 }, Reed = { jobsDone = 0 }, Kim = { jobsDone = 1 } },
	}
	local s = WorkHistory.summary(data, Skills.LIST, Jobs)
	eq(s.jobs, 12, "jobs")
	eq(s.earnings, 1500, "career earnings")
	eq(s.bank, 40, "the Bank balance, apart")
	eq(s.tips, 200, "tips")
	eq(s.perfect, 3, "perfect jobs")
	eq(s.customers, 2, "customers served (met but never worked for: not counted)")
	eq(s.stars, 9, "reputation")
	eq(s.skillXp, 460, "skill XP (unknown skills left out)")
	eq(s.quality, 94, "average quality of rated jobs")
	eq(s.rated, 10, "and how many were rated")
	eq(s.topSkill and s.topSkill.id, "AutomotiveCare", "most experienced skill")
	eq(s.topJob and s.topJob.id, "CarWash", "most finished job (a tie goes A to Z; unknown jobs left out)")
	local empty = WorkHistory.summary({}, Skills.LIST, Jobs)
	eq(empty.jobs + empty.earnings + empty.skillXp, 0, "an empty save: zeros")
	eq(empty.quality, nil, "no quality before the first rated job")
	eq(empty.topSkill, nil, "no strongest skill yet")
	eq(empty.topJob, nil, "no most finished job yet")
	local list = WorkHistory.skills(data, Skills.LIST, Jobs)
	eq(#list, #Skills.LIST, "every skill shown")
	eq(list[1].id, Skills.LIST[1].id, "in the config's order")
	local byId = {}
	for _, v in list do
		byId[v.id] = v
	end
	eq(byId.AnimalCare.xp, 0, "a skill with no experience still shows, at 0")
	eq(byId.AnimalCare.average, nil, "and no average")
	eq(byId.CustomerService.average, 94, "a skill's own average")
	eq(table.find(byId.Landscaping.jobTypes, "Lawn Mowing") ~= nil, true, "its job types")
	eq(table.find(byId.AnimalCare.jobTypes, "Group Dog Walk") ~= nil, true, "including group walks")
	-- every job gives Customer Service, so its record is the record of every rated job
	for id, job in Jobs do
		if type(job) == "table" and job.skills then
			eq(job.skills[WorkHistory.QUALITY_SKILL] ~= nil, true, `{id} gives Customer Service`)
			for _, size in job.pack or {} do
				if size.skills then
					eq(size.skills[WorkHistory.QUALITY_SKILL] ~= nil, true, `{id} group walk`)
				end
			end
		end
	end
	for _, skill in Skills.LIST do
		eq(#skill.icon > 0 and #skill.description > 0, true, `{skill.id} has an icon and description`)
	end
	-- the summary changes nothing
	eq(data.Cash, 40, "read only")
end)

test("level 10 7.5: the cap and the rewards: once, free, nothing paid, XP still kept", function()
	eq(Lifestyle.GRANTS_ON, true, "the cap is given")
	local owned: { [string]: boolean } = {}
	local function owns(item)
		return owned[item.id] == true
	end
	eq(#Outfit.grantsDue(Lifestyle.ITEMS, 9, owns), 0, "not at level 9")
	local due = Outfit.grantsDue(Lifestyle.ITEMS, 10, owns)
	eq(#due == 1 and due[1].id, "MaplewoodProfessionalCap", "the cap at level 10")
	owned.MaplewoodProfessionalCap = true
	eq(#Outfit.grantsDue(Lifestyle.ITEMS, 10, owns), 0, "once")
	local service = fs.readFile("src/server/Services/ProfessionalService.luau")
	for _, call in { "addCash", "addXp", "Skills.add", "Stars =", "Stars +=", "SkillXP[", "TotalXP +=" } do
		eq(service:find(call, 1, true), nil, `ProfessionalService doesn't call {call}`)
	end
	for _, call in
		{ "WardrobeService.grant(player)", "AchievementService.check(player)", "MessageService.milestone(" }
	do
		eq(service:find(call, 1, true) ~= nil, true, call)
	end
	local wardrobe = fs.readFile("src/server/Services/WardrobeService.luau")
	local grantAt = wardrobe:find("function WardrobeService.grant", 1, true) or 0
	local grantEnd = wardrobe:find("\nend\n", grantAt, true) or 0
	local grant = wardrobe:sub(grantAt, grantEnd)
	eq(grant:find("price = 0", 1, true) ~= nil, true, "free")
	eq(grant:find("Worn", 1, true), nil, "never put on for the player")
	eq(grant:find("addCash", 1, true) == nil and grant:find("spend", 1, true) == nil, true, "no Bank entry")
	local unlock = fs.readFile("src/server/Services/UnlockService.luau")
	eq(
		unlock:find("ProfessionalService.award(player)", 1, true) ~= nil,
		true,
		"rewards given before the card"
	)
	-- regular XP at the cap: still saved (TotalXP), shown as MAX; nothing changed in 7.5
	local total = 0
	for _, n in Levels.XP_TO_NEXT do
		total += n
	end
	local info = Levels.fromTotalXp(total + 500)
	eq(info.level, Levels.MAX_LEVEL, "level 10 is the cap")
	eq(info.isMax, true, "shown as MAX")
	eq(info.xpIntoLevel, 500, "XP past level 10 is kept in the save")
end)

-- The planned Milestone 7 content, for the pacing model: everything that opens by level once 7.2 to
-- 7.5 are in (Messages and Skills open, the Home app, lifestyle pieces on sale, the cap given).
local function plannedPacing(policy: string, overhead: number, seconds: number?): any
	local apps = {}
	for _, a in Apps.LIST do
		local c = table.clone(a)
		c.available = true
		table.insert(apps, c)
	end
	local items = {}
	for _, item in Items.LIST do
		-- each lifestyle piece once, from Lifestyle below, whether or not it's made yet
		if item.available and not Lifestyle.get(item.id) then
			table.insert(items, item)
		end
	end
	for _, item in Lifestyle.ITEMS do
		local c = table.clone(item)
		c.available = true
		table.insert(items, c)
	end
	local unlocks = {}
	for _, e in Unlocks.build({ apps = apps, items = items, jobs = Jobs, npcs = NPCs, events = Events.LIST }) do
		table.insert(unlocks, { key = e.key, level = e.level, name = e.name })
	end
	local buys = {}
	for _, item in Items.LIST do
		if item.price > 0 and item.available and not Lifestyle.get(item.id) then
			table.insert(buys, {
				id = item.id,
				name = item.name,
				price = item.price,
				level = item.requires.level or 1,
				kind = "Tool",
			})
		end
	end
	for _, item in Lifestyle.ITEMS do
		table.insert(buys, {
			id = item.id,
			name = item.name,
			price = item.price,
			level = item.requires.level or 1,
			kind = "Lifestyle",
			group = item.spot or (if item.decor then `Decor.{item.decor}` else item.id),
			grant = item.grant and item.grant.level,
		})
	end
	local jobs = {}
	for id, j in Jobs do
		table.insert(jobs, {
			id = id,
			pay = j.pay,
			xp = j.xp,
			unlockLevel = j.unlockLevel,
			estimatedSeconds = j.estimatedSeconds,
		})
	end
	return Pacing.run({
		xpToNext = Levels.XP_TO_NEXT,
		jobs = jobs,
		overheadSeconds = overhead,
		unlocks = unlocks,
		buys = buys,
		limits = { ["Decor.Wall"] = 2, ["Decor.Tabletop"] = 1 },
		policy = policy :: any,
		seconds = seconds or 100 * 60,
	})
end

-- When a run has bought every tool up to Level 10 (nil if it never did): the model's levels.
local function allToolsAt(r: any): number?
	local tools = {}
	for _, item in Items.LIST do
		if
			item.price > 0
			and item.available
			and (item.requires.level or 1) <= 10
			and not Lifestyle.get(item.id)
		then
			tools[item.name] = true
		end
	end
	local left, last = 0, nil
	for _ in tools do
		left += 1
	end
	for _, e in r.events do
		if e.kind == "Bought" and tools[e.what] then
			tools[e.what] = nil
			left -= 1
			last = e.t
		end
	end
	return if left == 0 then last else nil
end

test("pacing: something new about every 10 minutes to level 10 (the success measure)", function()
	-- 60 s between jobs (the next call, answering, getting there, the reward card); 90 s for a slower player
	-- (2026-12-20) all the way to level 10 on Julie's curve, which takes longer than 90 minutes now
	for _, overhead in { 60, 90 } do
		local r = plannedPacing("Balanced", overhead, 160 * 60)
		eq(r.levelAt[10] ~= nil, true, `{overhead} s a job: level 10 reached`)
		local gap, from = Pacing.longestGap(r.events, r.levelAt[10])
		eq(
			gap <= 10 * 60,
			true,
			`{overhead} s a job: the longest wait is {Pacing.clock(gap)} from {Pacing.clock(from)}`
		)
	end
	local r = plannedPacing("Balanced", 60, 160 * 60)
	-- Julie's curve (2026-12-20) makes Levels 7 to 10 more substantial: with today's Maplewood XP,
	-- level 10 at 115:07 (80:41 on the curve before, inside Milestone 7's 70 to 100 minutes)
	eq(
		r.levelAt[10] ~= nil and r.levelAt[10] > 100 * 60 and r.levelAt[10] < 130 * 60,
		true,
		`level 10 in about 100 to 130 minutes on Julie's curve ({Pacing.clock(r.levelAt[10] or 0)})`
	)
	local firstLifestyle
	for _, e in r.events do
		if e.kind == "Bought" and Lifestyle.get(e.what) == nil then
			for _, item in Lifestyle.ITEMS do
				if item.name == e.what then
					firstLifestyle = firstLifestyle or e.t
				end
			end
		end
	end
	eq(firstLifestyle ~= nil and firstLifestyle < 15 * 60, true, "something of your own within 15 minutes")
	local given = false
	for _, e in r.events do
		if e.kind == "Given" and e.what == "Maplewood Professional Cap" then
			given = e.level == 10
		end
	end
	eq(given, true, "the cap at level 10")
	eq(Pacing.clock(83.4), "1:23", "clock text")
end)

test("pacing: lifestyle purchases never change career progress", function()
	-- (2026-12-20) long enough to reach level 10 on Julie's curve
	local none = plannedPacing("None", 60, 160 * 60)
	eq(none.levelAt[10] ~= nil, true, "level 10 reached")
	for _, policy in { "Balanced", "LifestyleFirst" } do
		local r = plannedPacing(policy, 60, 160 * 60)
		for lv = 2, 10 do
			eq(r.levelAt[lv], none.levelAt[lv], `{policy}: level {lv} at the same moment`)
		end
		eq(r.jobs, none.jobs, `{policy}: the same jobs`)
	end
	-- a player who buys tools first and then decorates and dresses still owns every tool in the
	-- game. With the approved Threads catalog (7.3, $1,125, up from $650) that takes longer than the
	-- 100 minutes of 7.1: measured, not rebalanced (MILESTONE_7_PLAN.md, Phase 7.3 report).
	local none = allToolsAt(plannedPacing("None", 60, 200 * 60))
	local balanced = allToolsAt(plannedPacing("Balanced", 60, 200 * 60))
	print(
		`    every tool owned: tools only {Pacing.clock(none or -1)}, balanced {Pacing.clock(balanced or -1)}`
	)
	eq(none ~= nil and balanced ~= nil, true, "a balanced buyer still owns every tool")
	eq((balanced :: number) <= 120 * 60, true, "within two hours of play")
end)

test("lifestyle: homes and messages are saved for new players", function()
	local fs = require("@lune/fs")
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find('Homes = { Current = "Studio1A", Layouts = {} }', 1, true) ~= nil, true, "homes")
	eq(template:find("Messages = { List = {}, NextId = 1 }", 1, true) ~= nil, true, "messages")
	eq(Lifestyle.home(Lifestyle.FIRST_HOME) ~= nil, true, "the first home exists")
end)

-- Milestone 7.2: Home and the Home app ---------------------------------------------------------

test("home: furniture is bought like any item, kept for good, and never becomes a tool", function()
	local data = newSave(500)
	local sofa = Items.get("UrbanLivingSofa") :: any
	assert(sofa, "the Urban Living sofa is on sale")
	eq(sofa.category, "Furniture", "furniture")
	eq(Inventory.isCosmetic(sofa), true, "cosmetic")
	eq(Inventory.isCosmetic(Items.get("ProGardeningKit") :: any), false, "a tool isn't")
	local ok, reason = Inventory.buy(data, sofa, true, 1000)
	eq(ok, true, reason)
	eq(data.Cash, 300, "paid $200")
	eq(Inventory.owns(data, sofa), true, "owned for good")
	eq(next(data.Inventory.Equipped), nil, "no tool slot set")
	eq(next(data.Inventory.JobEquipped), nil, "no job's tools changed")
	local chose = Inventory.select(data, sofa)
	eq(chose, false, "not chosen as a tool (its place is in the Home app)")
	-- the same level and price as the other collections' sofas (equal collection pricing)
	for _, id in { "ModernComfortSofa", "NaturalRetreatSofa" } do
		local other = Items.get(id) :: any
		eq(other.price, sofa.price, `{id} price`)
		eq(other.requires.level, sofa.requires.level, `{id} level`)
	end
end)

test("home: a placed piece needs owning, the right place, and switching is free", function()
	local home = Lifestyle.home(Lifestyle.FIRST_HOME) :: any
	local layout = HomeLayout.empty()
	local urban, natural = Items.get("UrbanLivingSofa") :: any, Items.get("NaturalRetreatSofa") :: any
	eq((HomeLayout.place(layout, home, urban, "Sofa", false)), false, "not owned")
	eq((HomeLayout.place(layout, home, urban, "TV", true)), false, "a sofa isn't a TV")
	eq((HomeLayout.place(layout, home, urban, "Sofa", true)), true, "owned, its spot")
	eq((HomeLayout.place(layout, home, natural, "Sofa", true)), true, "switched")
	eq(layout.Spots.Sofa, "NaturalRetreatSofa", "the other sofa stands there now")
	eq(HomeLayout.remove(layout, "Sofa"), "NaturalRetreatSofa", "put away")
	eq(layout.Spots.Sofa, nil, "the spot is free again")
end)

test("home: level unlocks name each piece in full and open the Home app", function()
	local found = 0
	for _, e in unlockEntries() do
		if e.key == "Item:UrbanLivingSofa" then
			found += 1
			eq(e.kind, "Home", "its own section")
			eq(e.name, "Urban Living Sofa", "full name")
			eq(e.app, "Home", "opens the Home app")
			eq(e.level, 5, "level 5")
		elseif e.key == "Item:ProGardeningKit" then
			eq(e.kind, "Equipment", "tools unchanged")
			eq(e.app, "Shopping", "tools still open Shopping")
		end
	end
	eq(found, 1, "the sofa's unlock")
	local client = require("@lune/fs").readFile("src/client/Controllers/UnlockController.luau")
	eq(
		client:find('{ kind = "Home", title = "FOR YOUR HOME" }', 1, true) ~= nil,
		true,
		"a section on the card"
	)
end)

test("home: drawn on each player's own screen, out of everyone's way", function()
	local fs = require("@lune/fs")
	local view = fs.readFile("src/client/Controllers/HomeController.luau")
	for _, needle in
		{
			"d.CanCollide = false",
			"d.CanTouch = false",
			"d.CanQuery = false",
			"d.Anchored = true",
			"LocalTransparencyModifier",
		}
	do
		eq(view:find(needle, 1, true) ~= nil, true, needle)
	end
	local service = fs.readFile("src/server/Services/HomeService.luau")
	for _, kind in { '"Part"', '"MeshPart"', '"Model"', '"Folder"' } do
		eq(service:find(`Instance.new({kind}`, 1, true), nil, `the server makes no furniture parts ({kind})`)
	end
	eq(service:find("Inventory.owns(data, item)", 1, true) ~= nil, true, "ownership checked on the server")
	local inventory = fs.readFile("src/server/Services/InventoryService.luau")
	eq(
		inventory:find("HomeService.autoPlace(data, item)", 1, true) ~= nil,
		true,
		"a new piece goes in its place"
	)
	eq(
		inventory:find("not Inventory.isCosmetic(item) and not table.find(SLOTS", 1, true) ~= nil,
		true,
		"furniture and clothing are no tool slots"
	)
	local order = fs.readFile("src/server/init.server.luau")
	local a, b = order:find('"InventoryService"', 1, true), order:find('"HomeService"', 1, true)
	eq(a ~= nil and b ~= nil and a < b, true, "HomeService starts after InventoryService")
	-- every made piece has its prop, sent on demand (not shared with every client)
	local props = fs.readFile("src/shared/Config/Props.luau")
	for id in Lifestyle.MADE do
		local found = props:find(`{id} = furniture%(%s*"{id}"`) or props:find(`{id} = tvSet%(%s*"{id}"`)
		eq(found ~= nil, true, `{id} prop, on demand`)
	end
end)

test("home: the whole catalog of 36 is made and on sale, none Coming Soon (7.2)", function()
	local made, furniture = 0, 0
	for _ in Lifestyle.MADE do
		made += 1
	end
	eq(made, 36, "36 pieces made")
	for _, item in Lifestyle.ITEMS do
		if item.category == "Furniture" then
			furniture += 1
			eq(item.available, true, `{item.id} on sale`)
			eq(item.listed, true, `{item.id} listed`)
			eq(item.model, item.id, `{item.id} has its model`)
		end
	end
	eq(furniture, 36, "3 collections of 10 spot pieces and 2 decorations")
	eq(#Items.shopList("Furniture"), 36, "all 36 in Shopping")
end)

test("home: furniture loads on demand, never the whole catalog at once (7.2)", function()
	local fs = require("@lune/fs")
	local props = fs.readFile("src/shared/Config/Props.luau")
	local helper = props:match("local function furniture%(.-\nend")
	eq(
		helper ~= nil and helper:find("prop.forClients = nil", 1, true) ~= nil,
		true,
		"not copied to every client"
	)
	eq(helper ~= nil and helper:find("prop.onDemand = true", 1, true) ~= nil, true, "sent on demand")
	local tv = props:match("local function tvSet%(.-\nend")
	eq(tv ~= nil and tv:find("forClients", 1, true) == nil, true, "TV sets on demand too")
	local prop = fs.readFile("src/server/Services/PropService.luau")
	eq(prop:find('pieces.Name = "HomePieceMeshes"', 1, true) ~= nil, true, "templates kept on the server")
	eq(prop:find("pieces.Parent = ServerStorage", 1, true) ~= nil, true, "in ServerStorage")
	-- the whole catalogue builds in the background after the world is ready (playtest 2026-12-13:
	-- a piece a player asks for is built at once, not after the whole catalogue)
	local a, b =
		prop:find("readyEvent:Fire()", 1, true), prop:find("PropService.ensureHomePiece(name)\n", 1, true)
	eq(
		a ~= nil and b ~= nil and a < b,
		true,
		"the catalogue built after the world is ready, never holding up the map"
	)
	local service = fs.readFile("src/server/Services/HomeService.luau")
	eq(
		service:find("PropService.waitForHomePieces()", 1, true),
		nil,
		"a request never waits for the whole catalogue"
	)
	eq(
		service:find("PropService.ensureHomePiece(name)", 1, true) ~= nil,
		true,
		"the pieces asked for are built at once"
	)
	eq(service:find("HomeService.MAX_PIECES = 32", 1, true) ~= nil, true, "a cap per player")
	eq(
		service:find('(item.category == "Furniture" or (item :: any).wear) and item.model', 1, true) ~= nil,
		true,
		"only furniture (and 3D clothing, 7.3) is sent"
	)
	eq(
		service:find('gui:FindFirstChild("HomePieces")', 1, true) ~= nil,
		true,
		"into that player's own PlayerGui"
	)
	eq(service:find("made.Enabled = false", 1, true) ~= nil, true, "a store, never drawn")
	eq(service:find("nameList(raw, 12)", 1, true) ~= nil, true, "requests checked and limited")
	local pieces = fs.readFile("src/client/Controllers/Pieces.luau")
	eq(pieces:find("Pieces.KEEP_RECENT = 8", 1, true) ~= nil, true, "older pieces given back")
	eq(
		pieces:find("table.insert(recent, 1, piece.Name)", 1, true) ~= nil,
		true,
		"a lost give-back is put right"
	)
	eq(service:find("releaseLimiter:allow(player)", 1, true) ~= nil, true, "give-backs have their own limit")
	eq(pieces:find('Net.event("ReleasePieces")', 1, true) ~= nil, true, "released to the server")
	local shop = fs.readFile("src/client/Controllers/ShopApps.luau")
	eq(shop:find("whenVisible(tile", 1, true) ~= nil, true, "pictures load when scrolled to")
	local home = fs.readFile("src/client/Controllers/HomeController.luau")
	eq(home:find('FindFirstChild("PropMeshes")', 1, true), nil, "the home doesn't read the shared catalog")
	eq(home:find("Pieces.pin(wanted)", 1, true) ~= nil, true, "the home keeps its own pieces")
	eq(home:find("store.ChildAdded:Connect", 1, true) ~= nil, true, "a late piece redraws the home")
	eq(service:find("return nil -- busy", 1, true) ~= nil, true, "busy isn't mistaken for refused")
	eq(pieces:find("if ok and sent == nil then", 1, true) ~= nil, true, "the screen asks again when busy")
end)

-- Milestone 7A.1: cargo and delivery routes -----------------------------------------------------

test("7A: cargo accessories are the approved items, prices and levels", function()
	local basket, rack = Items.get("FrontCargoBasket"), Items.get("RearRackPanniers")
	assert(basket and rack, "both listed")
	eq(basket.price, 100, "basket price")
	eq(basket.requires.level, 5, "basket level")
	eq(rack.price, 100, "rack price")
	eq(rack.requires.level, 7, "rack level")
	eq(rack.needs, "FrontCargoBasket", "the rack needs the basket")
	eq(basket.category, "VehicleAccessory", "category")
	eq(CargoConfig.accessory("FrontCargoBasket").units, 2, "basket carries 2")
	eq(CargoConfig.accessory("RearRackPanniers").units, 2, "rack adds 2")
	local bike = Items.get("CruiserBicycle")
	eq(bike and bike.price, 300, "bike unchanged")
	eq(bike.price + basket.price + rack.price, 500, "a fully equipped bike is $500")
	local kit = Items.bundle("ProDeliveryKit")
	assert(kit, "the kit bundle")
	eq(#kit.items, 2, "two parts")
	-- the Vehicles tab: the bike first, then its accessories
	local tab = Items.shopList("Vehicle")
	eq(tab[1].id, "CruiserBicycle", "bike first")
	eq(tab[2].id, "FrontCargoBasket", "then the basket")
	eq(tab[3].id, "RearRackPanniers", "then the rack")
	eq(#Items.shopList("VehicleAccessory"), 0, "no tab of their own")
end)

local function cargoSave(level: number, cash: number)
	return {
		Cash = cash,
		TotalXP = 0,
		Inventory = {
			Items = { CruiserBicycle = { boughtAt = 0, price = 300 } },
			Equipped = {},
			JobEquipped = {},
			VehicleFit = {},
		},
		level = level,
	}
end

test("7A: buying the rack needs the basket; nothing is bought twice", function()
	local d = cargoSave(7, 1000)
	local rack = Items.get("RearRackPanniers") :: any
	local basket = Items.get("FrontCargoBasket") :: any
	local ok, reason = Inventory.buy(d, rack, true, 1)
	eq(ok, false, "rack alone refused")
	eq(reason, "Needs", "needs the basket")
	eq(d.Cash, 1000, "nothing charged")
	ok = Inventory.buy(d, basket, true, 1)
	eq(ok, true, "basket bought")
	eq(d.Inventory.Equipped.FrontCargo, nil, "fitted in the Garage, not 'in use'")
	ok, reason = Inventory.buy(d, basket, true, 1)
	eq(reason, "Owned", "no second basket")
	ok = Inventory.buy(d, rack, true, 2)
	eq(ok, true, "then the rack")
	eq(d.Cash, 800, "$200 in all")
	local okSel, why = Inventory.select(d, basket)
	eq(okSel, false, "an accessory isn't chosen like a tool")
	eq(why, "WrongJob", "fitted in the Garage")
end)

test("7A: the delivery kit bundle charges only for missing parts, all or nothing", function()
	local kit = Items.bundle("ProDeliveryKit") :: any
	local parts = {}
	for _, id in kit.items do
		table.insert(parts, Items.get(id) :: any)
	end
	local function metAt(level)
		return function(item)
			return (Items.requirementsMet(item, { level = level }))
		end
	end
	-- a new player at 7: both parts, $200, one payment
	local d = cargoSave(7, 500)
	local ok, reason, bought, total = Inventory.buyBundle(d, parts, metAt(7), 1)
	eq(ok, true, "bought")
	eq(#bought, 2, "both parts")
	eq(total, 200, "$200")
	eq(d.Cash, 300, "charged once")
	eq(
		d.Inventory.Items.FrontCargoBasket ~= nil and d.Inventory.Items.RearRackPanniers ~= nil,
		true,
		"owns both"
	)
	-- again: nothing to buy
	ok, reason = Inventory.buyBundle(d, parts, metAt(7), 2)
	eq(reason, "Owned", "already complete")
	eq(d.Cash, 300, "not charged")
	-- a basket owner: $100 for the rack only
	local d2 = cargoSave(7, 500)
	Inventory.buy(d2, parts[1], true, 1)
	ok, reason, bought, total = Inventory.buyBundle(d2, parts, metAt(7), 2)
	eq(ok and #bought, 1, "only the rack")
	eq(total, 100, "$100 with the basket")
	eq(d2.Cash, 300, "$200 in all, never twice")
	-- level 6: the rack isn't unlocked, so nothing is bought (not even the basket)
	local d3 = cargoSave(6, 500)
	ok, reason = Inventory.buyBundle(d3, parts, metAt(6), 1)
	eq(reason, "Requirements", "level 7 needed")
	eq(d3.Inventory.Items.FrontCargoBasket, nil, "nothing bought")
	eq(d3.Cash, 500, "nothing charged")
	-- not enough cash: nothing changes
	local d4 = cargoSave(7, 150)
	ok, reason, _, total = Inventory.buyBundle(d4, parts, metAt(7), 1)
	eq(reason, "Funds", "short")
	eq(total, 200, "the price asked")
	eq(d4.Cash, 150, "not charged")
	-- no bike: the basket (and so the kit) needs it
	local d5 = cargoSave(7, 500)
	d5.Inventory.Items.CruiserBicycle = nil
	ok, reason = Inventory.buyBundle(d5, parts, metAt(7), 1)
	eq(reason, "Needs", "needs the bike")
	eq(d5.Cash, 500, "not charged")
	ok, reason = Inventory.buy(d5, parts[1], true, 1)
	eq(reason, "Needs", "the basket alone needs the bike too")
end)

test("7A: capacity comes from fitted accessories; fitting is checked", function()
	eq(Cargo.capacity("CruiserBicycle", {}), 0, "a plain bike carries nothing")
	eq(Cargo.capacity("CruiserBicycle", { FrontCargo = "FrontCargoBasket" }), 2, "basket: 2")
	eq(
		Cargo.capacity("CruiserBicycle", { FrontCargo = "FrontCargoBasket", RearCargo = "RearRackPanniers" }),
		4,
		"both: 4"
	)
	eq(Cargo.capacity("CruiserBicycle", { FrontCargo = "RearRackPanniers" }), 0, "wrong slot ignored")
	eq(Cargo.canCarry("CruiserBicycle", { FrontCargo = "FrontCargoBasket" }, "Standard", 2), true, "2 fit")
	eq(Cargo.canCarry("CruiserBicycle", { FrontCargo = "FrontCargoBasket" }, "Standard", 3), false, "3 don't")
	eq(Cargo.canCarry("CruiserBicycle", { FrontCargo = "FrontCargoBasket" }, "Large", 1), false, "too big")
	eq(Cargo.canCarry("CruiserBicycle", {}, "Standard", 1), false, "nothing fitted")
	local owned = { CruiserBicycle = true, FrontCargoBasket = true }
	local function owns(id)
		return owned[id] == true
	end
	eq((Cargo.canFit("CruiserBicycle", "FrontCargoBasket", owns, false)), true, "fits")
	eq(select(2, Cargo.canFit("CruiserBicycle", "RearRackPanniers", owns, false)), "NotOwned", "not owned")
	eq(
		select(2, Cargo.canFit("CruiserBicycle", "FrontCargoBasket", owns, true)),
		"Busy",
		"not during a route"
	)
	eq(
		select(2, Cargo.canFit("Hatchback", "FrontCargoBasket", owns, false)),
		"VehicleNotOwned",
		"no such car"
	)
	eq(select(2, Cargo.canFit("CruiserBicycle", "Nope", owns, false)), "Unknown", "unknown")
	local clean = Cargo.clean(
		"CruiserBicycle",
		{ FrontCargo = "FrontCargoBasket", RearCargo = "RearRackPanniers", X = 5 },
		owns
	)
	eq(clean.FrontCargo, "FrontCargoBasket", "kept")
	eq(clean.RearCargo, nil, "not owned: dropped")
	eq(clean.X, nil, "junk dropped")
	local fit = Cargo.fit({}, "FrontCargoBasket")
	eq(fit.FrontCargo, "FrontCargoBasket", "fitted")
	Cargo.remove(fit, "FrontCargoBasket")
	eq(fit.FrontCargo, nil, "removed")
end)

test("7A: routes have the approved levels, sizes and pay", function()
	local function size(id, packages)
		return Deliveries.sizeOf(Deliveries.get(id) :: any, packages) :: any
	end
	eq(size("GroceryRoute", 2).pay, 90, "grocery double")
	eq(size("ThreadsRoute", 2).pay, 90, "Threads double")
	eq(size("HardwareRoute", 2).pay, 100, "hardware double")
	eq(size("GroceryRoute", 3).pay, 135, "grocery triple")
	eq(size("ThreadsRoute", 3).pay, 135, "Threads triple")
	eq(size("HardwareRoute", 3).pay, 150, "hardware triple")
	eq(size("MixedRoute", 4).pay, 225, "mixed")
	eq(size("GroceryRoute", 2).level, 5, "level 5")
	eq(size("HardwareRoute", 2).level, 6, "level 6")
	eq(size("ThreadsRoute", 3).level, 7, "level 7")
	eq(size("HardwareRoute", 3).level, 8, "level 8")
	eq(size("MixedRoute", 4).level, 10, "level 10")
	for _, r in Deliveries.LIST do
		for _, s in r.sizes do
			-- XP keeps the existing ratio to pay (about 0.44, as every job); (Level 12) Westbridge's
			-- rounds go by the pay and XP framework (their own test)
			local ratio = s.xp / s.pay
			assert(s.level >= 11 or (ratio > 0.4 and ratio < 0.48), `{r.id} {s.packages}: XP ratio {ratio}`)
			eq(s.skills.Logistics ~= nil, true, `{r.id}: Logistics`)
		end
	end
	local threads = Deliveries.get("ThreadsRoute") :: any
	eq(Deliveries.sizeFor(threads, 4, 4), nil, "nothing below level 5")
	eq(Deliveries.sizeFor(threads, 5, 0), nil, "no cargo, no route")
	eq(Deliveries.sizeFor(threads, 7, 2).packages, 2, "level 7 with a basket: a double")
	eq(Deliveries.sizeFor(threads, 7, 4).packages, 3, "level 7 with the kit: a triple")
	eq(Deliveries.sizeFor(Deliveries.get("MixedRoute") :: any, 10, 2), nil, "mixed needs the kit")
	-- single deliveries unchanged
	eq(Jobs.GroceryDelivery.pay, 45, "single still $45")
	eq(Jobs.ThreadsDelivery.unlockLevel, 1, "single still level 1")
end)

test("7A: package shares add up exactly to the route's pay", function()
	for _, r in Deliveries.LIST do
		for _, s in r.sizes do
			local weights = {}
			for _, c in Deliveries.categoriesFor(r, s.packages) do
				table.insert(weights, Deliveries.WEIGHT[c])
			end
			local shares = DeliveryRoute.shares(s.pay, weights)
			local sum = 0
			for _, v in shares do
				sum += v
				eq(v == math.floor(v), true, "whole dollars")
			end
			eq(sum, s.pay, `{r.id} {s.packages}: shares add up`)
		end
	end
	local mixed = DeliveryRoute.shares(225, { 45, 45, 50, 45 })
	eq(mixed[1] + mixed[2] + mixed[3] + mixed[4], 225, "mixed exact")
	eq(mixed[3] > mixed[1], true, "hardware worth a little more")
	local odd = DeliveryRoute.shares(100, { 1, 1, 1 })
	eq(odd[1] + odd[2] + odd[3], 100, "thirds still exact")
end)

test("7A: settlement pays full, partial or nothing, once", function()
	local function pkgs(states)
		local out = {}
		for i, s in states do
			table.insert(out, { id = `P{i}`, share = 45, state = s, stop = i })
		end
		return out
	end
	local pay, finished, n = DeliveryRoute.settle(pkgs({ "Delivered", "Delivered", "Delivered" }), 135)
	eq(pay, 135, "full pay")
	eq(finished, true, "finished")
	eq(n, 3, "three delivered")
	pay, finished, n = DeliveryRoute.settle(pkgs({ "Delivered", "Loaded", "Carried" }), 135)
	eq(pay, 45, "one share")
	eq(finished, false, "not finished")
	eq(n, 1, "one delivered")
	pay, finished = DeliveryRoute.settle(pkgs({ "Loaded", "Waiting" }), 90)
	eq(pay, 0, "nothing delivered, nothing paid")
	eq(finished, false, "not finished")
	-- states only move forward (hands <-> bike is the one exception)
	eq(DeliveryRoute.canMove("Waiting", "Carried"), true, "picked up")
	eq(DeliveryRoute.canMove("Carried", "Loaded"), true, "loaded")
	eq(DeliveryRoute.canMove("Loaded", "Carried"), true, "taken off at a stop")
	eq(DeliveryRoute.canMove("Carried", "Delivered"), true, "handed over")
	eq(DeliveryRoute.canMove("Loaded", "Delivered"), false, "never delivered from the bike")
	eq(DeliveryRoute.canMove("Delivered", "Carried"), false, "never undelivered")
	eq(DeliveryRoute.canMove("Delivered", "Delivered"), false, "never delivered twice")
	eq(DeliveryRoute.canMove("Waiting", "Delivered"), false, "never skipped")
end)

test("7A: routes take the shortest order over pickups and drops", function()
	-- a counter at the origin, doors along a line: visited outward, not zig-zagging
	local stops = {
		{ kind = "Drop", at = { x = 300, z = 0 } },
		{ kind = "Drop", at = { x = 100, z = 0 } },
		{ kind = "Drop", at = { x = 200, z = 0 } },
	}
	local order, len = DeliveryRoute.bestOrder({ x = 0, z = 0 }, stops :: any)
	eq(table.concat(order, ","), "2,3,1", "outward")
	eq(len, 300, "length")
	-- a drop never comes before its pickup, even when the door is nearer
	local mixed = {
		{ kind = "Pickup", at = { x = 0, z = 100 } },
		{ kind = "Drop", at = { x = 0, z = 10 }, needs = 1 },
	}
	order = DeliveryRoute.bestOrder({ x = 0, z = 0 }, mixed :: any)
	eq(table.concat(order, ","), "1,2", "pickup first")
	-- the whole sequence is weighed, not the nearest next stop: nearest-next would go to the door at
	-- 10 first and come back
	local seq = {
		{ kind = "Drop", at = { x = -10, z = 0 } },
		{ kind = "Drop", at = { x = 30, z = 0 } },
		{ kind = "Drop", at = { x = 60, z = 0 } },
	}
	local o2, l2 = DeliveryRoute.bestOrder({ x = 0, z = 0 }, seq :: any)
	eq(table.concat(o2, ","), "1,2,3", "the short way")
	eq(l2, 80, "10 back, then out to 60")
	-- target and minimum times
	local legs = DeliveryRoute.legs({ x = 0, z = 0 }, stops :: any, { 2, 3, 1 })
	eq(#legs, 3, "three legs")
	local timing = { speed = 26, slack = 1.25, pathFactor = 1.3, stopSeconds = 8, pickupSeconds = 10 }
	eq(
		DeliveryRoute.targetSeconds(legs, stops :: any, { 2, 3, 1 }, timing),
		math.ceil(300 * 1.3 / 26 * 1.25 + 24),
		"target"
	)
	eq(DeliveryRoute.minSeconds(300, 30), 10, "no faster than the bike's limit")
end)

test("7A: the new save fields default to empty", function()
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find("VehicleFit = {},", 1, true) ~= nil, true, "VehicleFit")
	eq(template:find("PackagesDelivered = 0,", 1, true) ~= nil, true, "PackagesDelivered")
	eq(template:find("LargestRoute = 0,", 1, true) ~= nil, true, "LargestRoute")
end)
local function ok(condition: boolean, what: string)
	eq(condition, true, what)
end

test("cargo in the Garage (Milestone 7A.2): checked view, its text, and a change redraws", function()
	local known = function(id: string)
		return id == "CruiserBicycle"
	end
	local raw = {
		owned = { "CruiserBicycle" },
		cargo = {
			CruiserBicycle = {
				capacity = 4,
				accessories = {
					{
						id = "FrontCargoBasket",
						name = "Front Cargo Basket",
						units = 2,
						owned = true,
						fitted = true,
					},
					{
						id = "RearRackPanniers",
						name = "Rear Rack and Panniers",
						units = 2,
						owned = false,
						fitted = true,
					},
					"junk",
				},
			},
			Hatchback = { capacity = 9, accessories = {} },
		},
	}
	local v = Garage.cleanView(raw, known)
	local c = (v.cargo :: any).CruiserBicycle
	eq(c.capacity, 4, "capacity")
	eq(#c.accessories, 2, "junk dropped")
	eq(c.accessories[2].fitted, false, "not owned is never fitted")
	eq((v.cargo :: any).Hatchback, nil, "unknown vehicle dropped")
	eq(Garage.cargoText(c), "Carries 4 packages", "text")
	eq(Garage.cargoText(nil), "No cargo fitted", "none")
	eq(Garage.cargoText({ capacity = 0, accessories = {} }), "No cargo fitted", "zero")
	local before = Garage.signature(v)
	raw.cargo.CruiserBicycle.capacity = 2
	raw.cargo.CruiserBicycle.accessories[1].fitted = false
	ok(Garage.signature(Garage.cleanView(raw, known)) ~= before, "a change redraws")
	eq(
		Garage.cleanView("junk", known).cargo and next(Garage.cleanView("junk", known).cargo :: any),
		nil,
		"junk"
	)
end)

test("cargo props (Milestone 7A.2): the basket and panniers are realistic props sent to clients", function()
	local props = fs.readFile("src/shared/Config/Props.luau")
	for _, a in CargoConfig.ACCESSORIES do
		-- a single(...) prop: one generated mesh, sent to clients, not solid
		ok(
			props:find(`{a.prop} = single(`, 1, true) ~= nil
				or props:find(`{a.prop} = single(\n\t\t"{a.prop}"`, 1, true) ~= nil,
			`{a.id} has its prop {a.prop}`
		)
		local item = Items.get(a.id)
		eq(item and item.model, a.prop, `{a.id}'s picture is its prop`)
		ok(a.offset[2] > 1.5 and a.offset[2] < 3.4, `{a.id} sits on the bike, under its top`)
	end
end)
test("routes 7A.3: the Threads Route job, its pay by packages, eligibility and call share", function()
	local job = Jobs.ThreadsRoute
	eq(job.cargoRoute, "ThreadsRoute", "its route")
	eq(job.unlockLevel, 5, "from level 5")
	eq(job.steps[1].route, "Delivery", "door to door")
	eq(job.steps[1].inOrder, true, "stops in order")
	eq(table.find(NPCs.Harper.jobs, "ThreadsRoute") ~= nil, true, "Miss Harper calls for it")
	eq(Groceries.ORDERS.ThreadsRoute.slots, Deliveries.ROUTE_SLOTS, "6 routes out at once")
	eq(
		Groceries.slotProperty("Threads", 2, "route") ~= Groceries.slotProperty("Threads", 2),
		true,
		"route slots apart"
	)
	-- pay, XP and time by the number of packages; anything else is the smallest size's
	local pay, xp = DogWalks.terms(job, 3)
	eq(pay, 135, "3 packages pay")
	eq(xp, 60, "3 packages XP")
	pay = DogWalks.terms(job, 2)
	eq(pay, 90, "2 packages pay")
	eq(DogWalks.terms(Jobs.ThreadsDelivery, nil), 45, "a single delivery unchanged")
	eq(Skills.awardFor(job, 3).Logistics, 60, "3 packages' Logistics")
	eq(Skills.awardFor(job, 2).Logistics, 40, "2 packages' Logistics")
	-- offered after 2 finished single deliveries, with room for 2 packages
	local route = Deliveries.byId.ThreadsRoute
	eq(Deliveries.eligible(route, 7, 4, {}, 0), nil, "no singles yet")
	eq(Deliveries.eligible(route, 7, 4, { ThreadsDelivery = 1 }, 0), nil, "one single")
	eq((Deliveries.eligible(route, 7, 4, { ThreadsDelivery = 2 }, 0) :: any).packages, 3, "a triple at 7")
	eq((Deliveries.eligible(route, 6, 4, { ThreadsDelivery = 2 }, 0) :: any).packages, 2, "a double at 6")
	eq((Deliveries.eligible(route, 7, 2, { ThreadsDelivery = 2 }, 0) :: any).packages, 2, "basket only: 2")
	eq(Deliveries.eligible(route, 7, 0, { ThreadsDelivery = 9 }, 0), nil, "no cargo, no route")
	eq(Deliveries.eligible(route, 4, 4, { ThreadsDelivery = 9 }, 0), nil, "level 4")
	-- the routes share one job type's chance among calls
	eq(Calls.familyOf("ThreadsRoute"), Calls.familyOf("GroceryRoute"), "one family")
	eq(Calls.familyOf("ThreadsDelivery"), "ThreadsDelivery", "others alone")
	local offers = {
		{ jobId = "Gardening", npcId = "A", siteId = "a" },
		{ jobId = "ThreadsRoute", npcId = "B", siteId = "b" },
		{ jobId = "GroceryRoute", npcId = "C", siteId = "c" },
	}
	local count = {}
	math.randomseed(3)
	for _ = 1, 2000 do
		local pick = Calls.pickOffer(offers, {}, nil, function()
			return math.random()
		end) :: Calls.Offer
		count[pick.jobId] = (count[pick.jobId] or 0) + 1
	end
	eq(count.Gardening > 850, true, "gardening keeps about half")
	eq((count.ThreadsRoute or 0) + (count.GroceryRoute or 0) < 1150, true, "the routes share the rest")
	-- a route is ridden at every phase; a single delivery and other work still aren't
	local function sit(job: any)
		return {
			loaded = true,
			owns = true,
			level = 7,
			unlockLevel = 5,
			alive = true,
			job = job,
			onEvent = false,
		}
	end
	eq(VehicleRules.canRide(sit({ phase = "Working", rides = true })), true, "a route at its stops")
	eq(VehicleRules.canRide(sit({ phase = "Travel", rides = true })), true, "a route on the way")
	eq(select(2, VehicleRules.canRide(sit({ phase = "Working" }))), "Working", "other work on foot")
	-- (2026-12-14) a single delivery rides too, at the counter and on to the door
	eq(VehicleRules.canRide(sit({ phase = "Working", rides = true })), true, "a single delivery ridden")
	eq(VehicleRules.message("Loaded"), "Deliver your packages first", "put away refused while loaded")
	-- partial pay: the delivered packages' shares only, which add up to the route's pay
	local shares = DeliveryRoute.shares(135, { 45, 45, 45 })
	eq(shares[1] + shares[2] + shares[3], 135, "shares add up")
	local packages = {
		{ id = "1-P1", share = shares[1], state = "Delivered", stop = 1 },
		{ id = "1-P2", share = shares[2], state = "Loaded", stop = 2 },
		{ id = "1-P3", share = shares[3], state = "Carried", stop = 3 },
	}
	local pay, finished, count = DeliveryRoute.settle(packages :: any, 135)
	eq(pay, 45, "one of three paid")
	eq(finished, false, "not finished")
	eq(count, 1, "one delivered")
end)
test("routes 7A.4: the four routes, their pay, eligibility, level cards and the news", function()
	-- pay, XP and level by size (approved 2026-12-12)
	local expect = {
		{ "GroceryRoute", 2, 90, 40, 5 },
		{ "GroceryRoute", 3, 135, 60, 7 },
		{ "ThreadsRoute", 2, 90, 40, 5 },
		{ "ThreadsRoute", 3, 135, 60, 7 },
		{ "HardwareRoute", 2, 100, 45, 6 },
		{ "HardwareRoute", 3, 150, 65, 8 },
		{ "MixedRoute", 4, 225, 100, 10 },
	}
	for _, e in expect do
		local job = Jobs[e[1]]
		eq(job ~= nil and job.cargoRoute == e[1], true, `{e[1]} is a route job`)
		local pay, xp = DogWalks.terms(job, e[2])
		eq(pay, e[3], `{e[1]} {e[2]} pay`)
		eq(xp, e[4], `{e[1]} {e[2]} XP`)
		local size = Deliveries.sizeOf(Deliveries.byId[e[1]], e[2]) :: any
		eq(size.level, e[5], `{e[1]} {e[2]} level`)
		eq(Groceries.ORDERS[e[1]].slotName, "route", `{e[1]} holds a route slot`)
	end
	-- a single delivery is unchanged
	eq(DogWalks.terms(Jobs.GroceryDelivery, nil), Jobs.GroceryDelivery.pay, "single grocery pay unchanged")
	-- callers
	eq(
		table.find(NPCs.Russo.jobs, "GroceryRoute") ~= nil
			and table.find(NPCs.Russo.jobs, "MixedRoute") ~= nil,
		true,
		"Mr. Russo"
	)
	eq(table.find(NPCs.Wilson.jobs, "HardwareRoute") ~= nil, true, "Mr. Wilson")
	-- Main Street: only after a finished route of 3, at level 10 with room for 4
	local mixed = Deliveries.byId.MixedRoute
	eq(Deliveries.eligible(mixed, 10, 4, {}, 2), nil, "after doubles only: no")
	eq((Deliveries.eligible(mixed, 10, 4, {}, 3) :: any).packages, 4, "after a triple: 4 packages")
	eq(Deliveries.eligible(mixed, 10, 2, {}, 3), nil, "basket only: no")
	eq(Deliveries.eligible(mixed, 9, 4, {}, 3), nil, "level 9: no")
	-- the Main Street route's whole sequence: each package after its counter
	local start = { x = 36, z = -43 }
	local stops = {
		{ kind = "Pickup", at = { x = 138, z = -55 } },
		{ kind = "Pickup", at = { x = 211, z = -53 } },
		{ kind = "Drop", at = { x = -126, z = 53 } },
		{ kind = "Drop", at = { x = 125, z = 176 }, needs = 1 },
		{ kind = "Drop", at = { x = 53, z = 54 }, needs = 2 },
		{ kind = "Drop", at = { x = -54, z = 176 } },
	}
	local order = DeliveryRoute.bestOrder(start, stops :: any)
	local at = {}
	for k, i in order do
		at[i] = k
	end
	eq(#order, 6, "every stop once")
	eq(at[4] > at[1] and at[5] > at[2], true, "each package after its counter")
	-- level cards: the bigger sizes, and the accessories as vehicle gear
	local entries = Unlocks.build({ jobs = Jobs, items = Items.LIST, npcs = NPCs })
	local byKey = {}
	for _, entry in entries do
		byKey[entry.key] = entry
	end
	eq(byKey["Job:ThreadsRoute"] ~= nil and byKey["Job:ThreadsRoute"].level, 5, "Threads Route at 5")
	eq(
		byKey["JobRoute:ThreadsRoute:7"] ~= nil and byKey["JobRoute:ThreadsRoute:7"].name,
		"Threads Route: 3 packages",
		"triples at 7"
	)
	eq(byKey["JobRoute:HardwareRoute:8"] ~= nil, true, "hardware triples at 8")
	eq(byKey["Job:MixedRoute"] ~= nil and byKey["Job:MixedRoute"].level, 10, "Main Street at 10")
	eq(
		byKey["Item:FrontCargoBasket"] ~= nil and byKey["Item:FrontCargoBasket"].kind,
		"Vehicle",
		"the basket as vehicle gear"
	)
	-- the work history counts route packages
	eq(WorkHistory.summary({ Stats = { PackagesDelivered = 7 } }, {}, {}).packages, 7, "packages delivered")
	-- Mr. Cooper's cargo news: only with what it goes on
	eq(
		MessageTexts.PRODUCT_LINES.FrontCargoBasket ~= nil
			and MessageTexts.PRODUCT_LINES.RearRackPanniers ~= nil,
		true,
		"news texts"
	)
end)
test("routes 7A.5: Mr. Cooper's cargo news only with what it goes on", function()
	local function allNews(level: number, owned: { [string]: boolean }): { [string]: string }
		local state = MessageRules.emptyState()
		local got = {}
		for _ = 1, 120 do
			local news = MessageRules.shopNews(shopArgs({ state = state, owned = owned, level = level }))
			if not news then
				break
			end
			got[string.match(news.key, "([^|]+)$") :: string] = news.text
			MessageRules.remember(state, news, 100000)
			state.ShopBy = {}
		end
		return got
	end
	local noBike = allNews(10, {})
	eq(noBike.FrontCargoBasket, nil, "no bike: no basket news")
	local bikeAt4 = allNews(4, { CruiserBicycle = true })
	eq(bikeAt4.FrontCargoBasket, nil, "level 4: not yet")
	local bikeAt7 = allNews(7, { CruiserBicycle = true })
	eq(
		bikeAt7.FrontCargoBasket,
		MessageTexts.PRODUCT_LINES.FrontCargoBasket,
		"bike at 7: the basket, in its line"
	)
	eq(bikeAt7.RearRackPanniers, nil, "no basket: no rack news")
	local basketAt7 = allNews(7, { CruiserBicycle = true, FrontCargoBasket = true })
	eq(basketAt7.RearRackPanniers, MessageTexts.PRODUCT_LINES.RearRackPanniers, "basket at 7: the rack")
	eq(basketAt7.FrontCargoBasket, nil, "never what's owned")
end)

-- Milestone 7B: the phone's layouts ---------------------------------------------
test("phone 7B: desktop keeps today's phone", function()
	local L = PhoneLayout.choose(false, 1736, 741, true)
	eq(L.kind, "Desktop", "kind")
	eq(L.w, 300, "w")
	eq(L.h, 620, "h")
	eq(L.full, false, "not full")
	eq(L.scale, math.clamp(741 * 0.74 / 620, 0.55, 1.05), "today's scale")
	-- a narrow desktop window is still the desktop phone, and never turns upright
	eq(PhoneLayout.choose(false, 400, 800, false).kind, "Desktop", "narrow window")
	eq(PhoneLayout.wantsSensor(false, 400, 800, true, true, false), false, "desktop never rotates")
end)

test("phone 7B: upright phones fill the screen with body text of 16 px or more", function()
	-- safe areas measured in Studio's device simulator (UI px), and some smaller and larger phones
	for _, size in { { 359, 682 }, { 402, 812 }, { 440, 900 }, { 375, 620 }, { 393, 790 } } do
		local L = PhoneLayout.choose(true, size[1], size[2], false)
		eq(L.kind, "Portrait", `{size[1]}x{size[2]} kind`)
		eq(L.full, true, "full")
		assert(math.abs(L.w * L.scale - size[1]) < 0.01, "fills the width")
		assert(math.abs(L.h * L.scale - size[2]) < 0.01, "fills the height")
		assert(PhoneLayout.shown(12, L) >= 16 - 1e-9, `12 px body shows at {PhoneLayout.shown(12, L)}`)
		assert(L.w >= PhoneLayout.MIN_PORTRAIT_W and L.w <= PhoneLayout.W + 1e-9, `design width {L.w}`)
	end
	-- short upright phones drop the big clock, tall ones keep it
	eq(PhoneLayout.choose(true, 359, 682, false).compact, true, "A06 short")
	eq(PhoneLayout.choose(true, 440, 900, false).compact, false, "Pro Max tall")
end)

test("phone 7B: a very narrow phone still gets the widest design it can", function()
	local L = PhoneLayout.choose(true, 320, 540, false)
	eq(L.kind, "Portrait", "kind")
	eq(L.w, PhoneLayout.MIN_PORTRAIT_W, "260 wide")
	assert(PhoneLayout.shown(12, L) > 14.7, "about 14.8 px")
end)

test("phone 7B: sideways phones: today's phone, or the expanded one at a readable size", function()
	local L = PhoneLayout.choose(true, 705, 280, false)
	eq(L.kind, "Landscape", "kind")
	eq(L.compact, true, "the short phone")
	eq(L.h, PhoneLayout.H_COMPACT, "h")
	eq(L.scale, (280 - 16) / 470, "today's scale")
	local E = PhoneLayout.choose(true, 705, 280, true)
	eq(E.kind, "Expanded", "expanded")
	eq(E.full, true, "full")
	assert(PhoneLayout.shown(12, E) >= 16 - 1e-9, "16 px body")
	assert(E.h >= PhoneLayout.MIN_EXPANDED_H, "tall enough for the rail")
	-- a very short screen trades a little size for the rail's height
	local short = PhoneLayout.choose(true, 640, 240, true)
	eq(short.h, PhoneLayout.MIN_EXPANDED_H, "200 high")
	assert(short.w > PhoneLayout.W + PhoneLayout.RAIL, "wider than the phone and its rail")
end)

test("phone 7B: tablets keep the phone panel, capped, and never turn upright", function()
	local L = PhoneLayout.choose(true, 1180, 762, true)
	eq(L.kind, "Tablet", "iPad landscape")
	eq(L.full, false, "not full")
	assert(L.scale <= PhoneLayout.TABLET_MAX, "capped")
	eq(PhoneLayout.choose(true, 820, 1100, false).kind, "Tablet", "iPad upright is still a panel")
	eq(PhoneLayout.choose(true, 820, 1100, false).scale, PhoneLayout.TABLET_MAX, "the cap")
	eq(PhoneLayout.wantsSensor(true, 1180, 762, true, true, false), false, "no rotation")
end)

test("phone 7B: the screen turns upright only when the player opens it with rotation on", function()
	eq(PhoneLayout.wantsSensor(true, 705, 280, true, true, false), true, "opened, rotation on")
	eq(PhoneLayout.wantsSensor(true, 359, 682, true, true, false), true, "same when already upright")
	eq(PhoneLayout.wantsSensor(true, 705, 280, false, true, false), false, "closed")
	eq(PhoneLayout.wantsSensor(true, 705, 280, true, false, false), false, "rotation off")
	eq(PhoneLayout.wantsSensor(true, 705, 280, true, true, true), false, "raised by a call")
end)

test("phone 7B: no text in the phone or its apps is below the minimum size", function()
	local fs = require("@lune/fs")
	local min = PhoneLayout.TEXT.Min
	local files = {
		"PhoneController",
		"ShopApps",
		"CommunityApp",
		"GarageApp",
		"HomeApp",
		"MessagesApp",
		"SkillsApp",
		"PeopleApp",
	}
	local found = 0
	for _, name in files do
		local source = fs.readFile(`src/client/Controllers/{name}.luau`)
		-- every literal "TextSize = n" and "if ... then n else n" size (MaxTextSize caps are TextScaled
		-- drawings, not reading text)
		for line in string.gmatch(source, "[^\n]+") do
			local sizes = string.match(line, "%f[%w]TextSize = (.+)$")
			-- (sizes worked out from an icon's size, like `size * 0.48`, scale with the icon)
			if sizes and not string.find(sizes, "*", 1, true) then
				for n in string.gmatch(sizes, "%f[%w](%d+)%f[%W]") do
					local v = tonumber(n) :: number
					found += 1
					assert(v >= min, `{name}: "{line:gsub("^%s+", "")}" is under {min}`)
				end
			end
		end
	end
	assert(found > 200, `checked {found} sizes`)
end)


-- Milestone 8: invitations and public profiles ---------------------------------------------------

local function person(id: number, setting: string?, blocked: { [number]: boolean }?, busy: boolean?)
	return { userId = id, setting = setting or "Everyone", blocked = blocked or {}, busy = busy == true }
end

test("social 8: invitations follow the invitee's setting and both block lists", function()
	local s = Invites.new()
	local a, b = person(1), person(2)
	eq(Invites.check(s, "Event", a, b, false, true, 0), true, "everyone in the server")
	eq(
		select(2, Invites.check(s, "Event", a, person(2, "Friends"), false, true, 0)),
		"NotAccepting",
		"friends only"
	)
	eq(Invites.check(s, "Event", a, person(2, "Friends"), true, true, 0), true, "a friend")
	eq(select(2, Invites.check(s, "Event", a, person(2, "NoOne"), true, true, 0)), "NotAccepting", "no one")
	eq(
		select(2, Invites.check(s, "Event", a, person(2, "Everyone", { [1] = true }), false, true, 0)),
		"NotAccepting",
		"blocked by the invitee"
	)
	eq(
		select(2, Invites.check(s, "Event", person(1, "Everyone", { [2] = true }), b, false, true, 0)),
		"NotAccepting",
		"the inviter blocked them"
	)
	eq(select(2, Invites.check(s, "Event", a, a, false, true, 0)), "Self", "not yourself")
	eq(
		select(2, Invites.check(s, "Event", a, person(2, nil, nil, true), false, true, 0)),
		"Busy",
		"not on a job"
	)
	eq(select(2, Invites.check(s, "Event", a, b, false, false, 0)), "Closed", "the event's window closed")
	eq(select(2, Invites.check(s, "Party", a, b, false, true, 0)), "UnknownKind", "only known kinds")
	eq(Invites.MESSAGES.NotAccepting, Invites.MESSAGES.Cooldown, "private refusals read the same")
	eq(
		Invites.MESSAGES.Busy,
		Invites.MESSAGES.NotAccepting,
		"a busy player reads the same too (your decision)"
	)
	eq(Invites.setting("Bogus"), "Everyone", "the default")
	eq(Invites.setting("Friends"), "Friends", "a saved setting")
end)

test("social 8: one open invitation per pair, cooldowns, auto-decline and the send limit", function()
	local s = Invites.new()
	local a, b, c, d, e = person(1), person(2), person(3), person(4), person(5)
	local inv = Invites.send(s, "Event", 1, 2, { eventId = "RunningClub" }, 0, 100)
	eq(inv.expiresAt, 100, "closes with the event's window")
	eq(select(2, Invites.check(s, "Event", a, b, false, true, 1)), "AlreadyInvited", "one at a time")
	eq(select(2, Invites.check(s, "Event", b, a, false, true, 1)), "AlreadyInvited", "either way")
	eq(Invites.answer(s, inv.id, 1, true, 2), nil, "only the invitee answers")
	assert(Invites.answer(s, inv.id, 2, false, 2), "declined")
	eq(Invites.answer(s, inv.id, 2, true, 3), nil, "answered once")
	eq(select(2, Invites.check(s, "Event", a, b, false, true, 3)), "Cooldown", "5 minutes after a decline")
	eq(Invites.check(s, "Event", a, b, false, true, 2 + Invites.COOLDOWN), true, "then again")
	-- three declines: refused for the session
	local t = 1000
	for _ = 1, 2 do
		local i = Invites.send(s, "Event", 1, 2, {}, t, nil)
		Invites.answer(s, i.id, 2, false, t + 1)
		t += Invites.COOLDOWN + 61
	end
	eq(select(2, Invites.check(s, "Event", a, b, false, true, t)), "NotAccepting", "after 3 declines")
	eq(Invites.check(s, "Event", b, a, false, true, t), true, "the other way is separate")
	-- the send limit
	local s2 = Invites.new()
	Invites.send(s2, "Event", 1, 2, {}, 0, nil)
	Invites.send(s2, "Event", 1, 3, {}, 1, nil)
	Invites.send(s2, "Event", 1, 4, {}, 2, nil)
	eq(select(2, Invites.check(s2, "Event", a, e, false, true, 3)), "TooMany", "3 a minute")
	eq(Invites.check(s2, "Event", a, e, false, true, 61), true, "a minute later")
	-- expiry starts a cooldown, a closed window doesn't
	local gone = Invites.expire(s2, Invites.KINDS.Event.expires + 2)
	eq(#gone, 3, "all three expired")
	eq(select(2, Invites.check(s2, "Event", a, c, false, true, 400)), "Cooldown", "after an expiry")
	local i5 = Invites.send(s2, "Event", 4, 5, { eventId = "X" }, 400, nil)
	eq(#Invites.close(s2, function(i)
		return i.payload.eventId == "X"
	end), 1, "closed")
	eq(Invites.check(s2, "Event", d, e, false, true, 401), true, "no cooldown after a close")
	eq(i5.id > 0, true, "ids")
	-- leaving clears the player's invitations and session records
	local s3 = Invites.new()
	local x = Invites.send(s3, "Event", 7, 8, {}, 0, nil)
	Invites.answer(s3, x.id, 8, false, 1)
	Invites.send(s3, "Event", 9, 7, {}, 2, nil)
	eq(#Invites.clearPlayer(s3, 7), 1, "the open one went")
	eq(Invites.check(s3, "Event", person(7), person(8), false, true, 3), true, "cooldown dropped")
	eq(#Invites.openFor(s3, 7), 0, "nothing left for them")
end)

test("social 8: a public profile never carries cash, the Bank, inventory or the home layout", function()
	local save = {
		Cash = 98765,
		TotalXP = 5000,
		Stars = 4,
		FirstJoinTime = 1796000000,
		SkillXP = { Lawn = 300, Cleaning = 120, Delivery = 120, Pets = 10 },
		Stats = {
			JobsCompleted = 42,
			PerfectJobs = 7,
			LifetimeEarnings = 4321,
			PackagesDelivered = 9,
			LargestRoute = 4,
		},
		Bank = { Transactions = { { amount = 50, text = "Job" } } },
		Inventory = { Items = { MowerPro = true }, Equipped = {} },
		Homes = {
			Current = "Studio1A",
			Layouts = {
				Studio1A = {
					Spots = { Sofa = "UrbanLivingSofa", Bed = "" },
					Decor = { Wall1 = "UrbanLivingSkylinePrint" },
				},
			},
		},
		Contacts = { Henderson = { jobsDone = 3 } },
		Messages = { List = { { text = "secret" } } },
		Settings = { ShowEarnings = false, Vibrate = true },
		Events = { RunningClub = { Completed = 5 } },
		Achievements = { FirstRun = 1796000100, Gone = 1, MaplewoodProfessional = 1796000200 },
	}
	local skills = {
		{ id = "Lawn", name = "Lawn Care", icon = "🌿" },
		{ id = "Cleaning", name = "Cleaning", icon = "🧽" },
		{ id = "Delivery", name = "Delivery", icon = "📦" },
		{ id = "Pets", name = "Pet Care", icon = "🐕" },
	}
	local ctx = {
		userId = 1,
		name = "player1",
		displayName = "Player One",
		level = 10,
		title = "Maplewood Professional",
		fitnessLevel = 3,
		skills = skills,
		jobs = {},
		achievementIds = { FirstRun = true, MaplewoodProfessional = true },
		achievementsTotal = 15,
		homeName = "Maplewood Apartments, Studio 1A",
		vehicle = "Bicycle",
		summary = WorkHistory.summary,
	}
	local card = PublicProfile.build(save, ctx)
	eq(card.career.jobs, 42, "jobs")
	eq(card.career.professionalXp, 550, "Professional XP (all skills)")
	eq(card.career.earnings, nil, "earnings hidden by default")
	eq(#card.career.topSkills, 3, "top three")
	eq(card.career.topSkills[1].id, "Lawn", "most first")
	eq(card.career.topSkills[2].id, "Cleaning", "ties in the skill list's order")
	eq(card.lifestyle.pieces, 2, "pieces standing (an empty spot isn't one)")
	eq(card.fitness.runs, 5, "runs")
	eq(table.concat(card.achievements.earned, ","), "FirstRun,MaplewoodProfessional", "only ones that exist")
	-- every key that comes out, all the way down
	local allowed = {
		userId = true,
		name = true,
		displayName = true,
		level = true,
		title = true,
		stars = true,
		since = true,
		career = true,
		jobs = true,
		perfect = true,
		professionalXp = true,
		packages = true,
		largestRoute = true,
		topSkills = true,
		id = true,
		icon = true,
		xp = true,
		level = true, -- (9) a top skill's level
		trained = true, -- (9) skill ids
		certified = true, -- (9) skill ids
		weeklyGoals = true, -- (10.4) weeks with all weekly goals done (an emblem, like achievements)
		earnings = true,
		fitness = true,
		runs = true,
		achievements = true,
		earned = true,
		total = true,
		lifestyle = true,
		home = true,
		pieces = true,
		vehicle = true,
	}
	local function walk(t: any, path: string)
		for k, v in t do
			if type(k) == "string" then
				assert(allowed[k], `unexpected key {path}.{k}`)
			end
			if type(v) == "table" then
				walk(v, `{path}.{k}`)
			end
			assert(v ~= 98765, `cash leaked at {path}.{k}`)
			assert(v ~= 4321, `earnings leaked at {path}.{k}`)
		end
	end
	walk(card, "card")
	save.Settings.ShowEarnings = true
	eq(PublicProfile.build(save, ctx).career.earnings, 4321, "earnings when the player opts in")
	-- (9.1) skill levels when the server passes them
	ctx.levelOf = function(xp)
		return SkillLevels.levelFor(xp)
	end
	save.Settings.ShowEarnings = false
	local withLevels = PublicProfile.build(save, ctx)
	eq(withLevels.career.topSkills[1].level, 2, "Lawn 300 XP is level 2")
	walk(withLevels, "card")
end)

-- Milestone 9.1: skill levels -----------------------------------------------------------------------

test("skills 9.1: levels 1 to 10 from saved skill XP, at the approved thresholds", function()
	eq(
		table.concat(SkillLevels.THRESHOLDS, ","),
		"0,200,500,1000,1750,2750,4000,5500,7500,10000",
		"thresholds"
	)
	eq(SkillLevels.levelFor(0), 1, "new")
	eq(SkillLevels.levelFor(199), 1, "just under")
	eq(SkillLevels.levelFor(200), 2, "level 2 at 200")
	eq(SkillLevels.levelFor(1749), 4, "just under 5")
	eq(SkillLevels.levelFor(1750), 5, "level 5 at 1,750")
	eq(SkillLevels.levelFor(10000), 10, "level 10 at 10,000")
	eq(SkillLevels.levelFor(999999), 10, "the top for now")
	eq(SkillLevels.levelFor(-5), 1, "nonsense is level 1")
	eq(SkillLevels.levelFor(0 / 0), 1, "NaN is level 1")
	local p = SkillLevels.progress(620)
	eq(p.level, 3, "620 XP")
	eq(p.toNext, 380, "380 to level 4")
	eq(math.floor(p.fraction * 100), 24, "24% of the way")
	local top = SkillLevels.progress(12000)
	eq(top.nextAt, nil, "nothing above 10 yet")
	eq(top.fraction, 1, "a full bar")
	eq(top.max, 10, "ten levels in Maplewood")
	-- an existing save keeps its progress: the level is worked out, never stored
	local save = { SkillXP = { Landscaping = 1800, Cleaning = 450 } }
	eq(SkillLevels.ofSkill(save, "Landscaping"), 5, "an existing player's level")
	eq(SkillLevels.ofSkill(save, "AnimalCare"), 1, "an untouched skill")
	eq(SkillLevels.highest(save, { { id = "Landscaping" }, { id = "Cleaning" } }), 5, "highest")
	-- every skill on its own
	local raised = SkillLevels.raised(
		{ Landscaping = 1700, CustomerService = 190 },
		{ Landscaping = 1760, CustomerService = 205 }
	)
	eq(#raised, 2, "two skills went up together")
	eq(
		raised[1].id .. raised[1].to .. raised[2].id .. raised[2].to,
		"CustomerService2Landscaping5",
		"each its own level"
	)
end)

test("skills 9.1: built to go past 10 for later districts", function()
	SkillLevels.EXTENSIONS = { 13000, 16500, 9000 } -- the last isn't higher, so it's ignored
	eq(#SkillLevels.thresholds(), 12, "levels 11 and 12 added")
	eq(SkillLevels.levelFor(13000), 11, "level 11")
	eq(SkillLevels.levelFor(20000), 12, "level 12")
	eq(SkillLevels.progress(10000).toNext, 3000, "10 now has a next level")
	SkillLevels.EXTENSIONS = {}
	eq(SkillLevels.levelFor(20000), 10, "back to Maplewood's 10")
	eq(SkillLevels.MAPLEWOOD_CAP, 10, "Maplewood's cap")
end)

test("skills 9.1: levels are recognition only", function()
	local fs = require("@lune/fs")
	for _, path in
		{
			"src/shared/Util/SkillLevels.luau",
			"src/server/Services/CareerService.luau",
		}
	do
		local source = fs.readFile(path)
		for _, banned in { "EconomyService", "addCash", "addXp", "Skills.add(", "ReputationService", "Stars" } do
			eq(source:find(banned, 1, true), nil, `{path} never uses {banned}`)
		end
	end
	local skilled = Achievements.byId.CareerSkilled
	eq(skilled.requirement.stat .. skilled.requirement.count, "TopSkillLevel5", "Skilled: any skill at 5")
	eq(Achievements.byId.CareerExpert.requirement.count, 10, "Expert: any skill at 10")
	eq(skilled.reward, nil, "no reward")
end)

-- Milestone 9.2: training courses ------------------------------------------------------------------

test("training 9.2: one free course per skill at the Community Center, as approved", function()
	eq(#QualConfig.COURSES, #Skills.LIST, "a course for every skill")
	local seen = {}
	for _, course in QualConfig.COURSES do
		assert(Skills.isSkill(course.skill), `{course.id} names a real skill`)
		assert(not seen[course.skill], `one Maplewood course for {course.skill}`)
		seen[course.skill] = true
		eq(course.skillLevel, 3, `{course.id}: skill level 3`)
		eq(course.jobs, 3, `{course.id}: 3 assignments`)
		eq(course.minPercent, 85, `{course.id}: 85% or better`)
		eq(course.fee, 0, `{course.id}: free`)
		eq(course.tier, "Foundation", `{course.id}: foundation tier`)
		assert(CareerCenters.byId[course.center], `{course.id}: a real center`)
		eq(CareerCenters.byId[course.center].status, "Open", `{course.id}: at an open center`)
	end
	eq(#QualConfig.coursesAt("MaplewoodCommunityCenter"), 7, "all seven at the Community Center")
	eq(#QualConfig.coursesAt("WestbridgeEnterpriseCenter"), 0, "nothing at Westbridge yet")
end)

test("training 9.2: starting, counting only qualifying assignments, finishing, dropping", function()
	local courses = QualConfig.courseById
	local course = courses.LandscapingCourse
	local data = { Training = { Course = "", Jobs = 0 }, Trained = {}, Certified = {} }
	local ok, why = QualRules.canEnroll(data, course, 2, courses)
	eq(ok, false, "not at level 2")
	eq(why, "Level", "says why")
	ok = QualRules.canEnroll(data, course, 3, courses)
	eq(ok, true, "level 3 can start")
	QualRules.enroll(data, course)
	eq(QualRules.active(data, courses), "LandscapingCourse", "on")
	-- one course at a time
	local _, busy = QualRules.canEnroll(data, courses.CleaningCourse, 9, courses)
	eq(busy, "Busy", "one course at a time")
	local _, active = QualRules.canEnroll(data, course, 9, courses)
	eq(active, "Active", "already on")
	-- what counts
	local good = { skills = { Landscaping = 25, CustomerService = 5 }, percent = 85 }
	local low = { skills = { Landscaping = 25, CustomerService = 5 }, percent = 84 }
	local other = { skills = { Cleaning = 30, CustomerService = 5 }, percent = 100 }
	eq(QualRules.recordJob(data, low, 100, courses), nil, "84% doesn't count")
	eq(
		QualRules.recordJob(data, other, 100, courses),
		nil,
		"another skill's job doesn't count (and isn't blocked)"
	)
	eq(QualRules.recordJob(data, { percent = 100 }, 100, courses), nil, "no award, no count")
	local result, n = QualRules.recordJob(data, good, 100, courses)
	eq(result .. n, "Counted1", "85% counts")
	eq(data.Training.Jobs, 1, "saved")
	-- carries on between sessions: the save alone says where it is
	local reloaded = { Training = { Course = "LandscapingCourse", Jobs = 1 }, Trained = {} }
	eq(select(2, QualRules.active(reloaded, courses)), 1, "kept after rejoining")
	QualRules.recordJob(data, good, 101, courses)
	result, n = QualRules.recordJob(data, good, 102, courses)
	eq(result .. n, "Finished3", "the third finishes it")
	eq(data.Trained.LandscapingCourse, 102, "trained for good, with the time")
	eq(QualRules.active(data, courses), nil, "no course on now")
	eq(select(2, QualRules.canEnroll(data, course, 9, courses)), "Trained", "can't take it twice")
	eq(QualRules.recordJob(data, good, 103, courses), nil, "nothing counts after")
	eq(data.Trained.LandscapingCourse, 102, "the time doesn't change")
	-- dropping
	QualRules.enroll(data, courses.CleaningCourse)
	QualRules.recordJob(data, other, 104, courses)
	QualRules.drop(data)
	eq(QualRules.active(data, courses), nil, "dropped")
	eq(data.Trained.CleaningCourse, nil, "not trained")
	-- a saved course that no longer exists is no course
	eq(QualRules.active({ Training = { Course = "Gone", Jobs = 2 } }, courses), nil, "unknown course")
end)

test("training 9.2: never changes pay, XP, skill XP, stars or jobs", function()
	local fs = require("@lune/fs")
	for _, path in
		{
			"src/shared/Util/Qualifications.luau",
			"src/shared/Config/Qualifications.luau",
			"src/shared/Config/CareerCenters.luau",
			"src/server/Services/CareerService.luau",
		}
	do
		local source = fs.readFile(path)
		for _, banned in
			{
				"EconomyService",
				"addCash",
				"addXp",
				"Skills.add(",
				"ReputationService",
				".Cash",
				"TotalXP",
				"Stars",
				"CallService",
			}
		do
			eq(source:find(banned, 1, true), nil, `{path} never uses {banned}`)
		end
		-- reads skill XP (for levels) but never writes it
		eq(source:find("SkillXP%b[]%s*=[^=]"), nil, `{path} never writes skill XP`)
		eq(source:find("SkillXP%s*=[^=]"), nil, `{path} never replaces skill XP`)
	end
	local source = fs.readFile("src/server/Services/CareerService.luau")
	assert(
		source:find("nearDesk(player, desk)", 1, true),
		"enrolling and certifying need the player at the desk"
	)
end)

test("certifications 9.3: requirements as approved, permanent", function()
	local courses = QualConfig.courseById
	eq(#QualConfig.CERTIFICATIONS, 7, "one per skill")
	for _, cert in QualConfig.CERTIFICATIONS do
		eq(
			cert.skillLevel .. "/" .. cert.rated .. "/" .. cert.average .. "/" .. cert.fee,
			"5/5/90/0",
			cert.id
		)
		assert(
			courses[cert.course] and courses[cert.course].skill == cert.skill,
			`{cert.id} needs its own course`
		)
	end
	local cert = QualConfig.certificationById.LandscapingCertified
	local function save(recent)
		return {
			Trained = { LandscapingCourse = 1 },
			Certified = {},
			SkillStats = { Landscaping = { recent = recent } },
		}
	end
	local ok, why = QualRules.canCertify(save({ 95, 95, 95, 95, 95 }), cert, 4, courses)
	eq(why, "Level", "level 5 needed")
	ok, why = QualRules.canCertify(
		{ Trained = {}, SkillStats = { Landscaping = { recent = { 99, 99, 99, 99, 99 } } } },
		cert,
		5,
		courses
	)
	eq(why, "Course", "the course needed")
	ok, why = QualRules.canCertify(save({ 100, 100, 100, 100 }), cert, 5, courses)
	eq(why, "Rated", "at least 5 rated assignments")
	ok, why = QualRules.canCertify(save({ 90, 90, 89, 90, 90 }), cert, 5, courses)
	eq(why, "Average", "89.8% isn't 90%")
	ok = QualRules.canCertify(save({ 90, 90, 90, 90, 90 }), cert, 5, courses)
	eq(ok, true, "exactly 90% over 5 is enough")
	-- only the recent ones count (the save keeps the last 20)
	local twenty = {}
	for i = 1, 20 do
		twenty[i] = if i <= 2 then 70 else 95
	end
	local avg, n = QualRules.recent(save(twenty), "Landscaping")
	eq(n, 20, "up to 20")
	eq(math.floor(avg * 10), 925, "their average")
	local data = save({ 92, 92, 92, 92, 92 })
	QualRules.certify(data, cert, 500)
	QualRules.certify(data, cert, 900)
	eq(data.Certified.LandscapingCertified, 500, "issued once, never changed")
	eq(select(2, QualRules.canCertify(data, cert, 5, courses)), "Certified", "already")
	-- a later quality drop doesn't take it away
	data.SkillStats.Landscaping.recent = { 10, 10, 10, 10, 10 }
	eq(QualRules.isCertified(data, cert.id), true, "permanent")
	eq(
		table.concat(QualRules.held(data, "Certified", QualConfig.certificationById), ","),
		"LandscapingCertified",
		"held"
	)
	-- the one requirement check later content uses
	local levels = function(skill)
		return if skill == "Landscaping" then 6 else 1
	end
	eq(QualRules.meets(data, { certified = "LandscapingCertified" }, levels), true, "certified")
	eq(QualRules.meets(data, { certified = "CleaningCertified" }, levels), false, "not certified")
	eq(QualRules.meets(data, { skill = "Landscaping", skillLevel = 6 }, levels), true, "level")
	eq(QualRules.meets(data, { skill = "Landscaping", skillLevel = 7 }, levels), false, "level too low")
	eq(QualRules.meets(data, { trained = "LandscapingCourse" }, levels), true, "trained")
end)

test("certifications 9.3: the wall, the achievements", function()
	local known = QualConfig.certificationById
	local people = {
		{ name = "Ana", certified = { LandscapingCertified = 100, CleaningCertified = 300 } },
		{ name = "Ben", certified = { AnimalCareCertified = 200 } },
		{ name = "Cal", certified = {} },
		{ name = "Dee", certified = { Gone = 999 } },
		{ name = "Eve", certified = { LogisticsCertified = 200 } },
	}
	local wall = QualRules.wall(people, known, 6)
	eq(#wall, 3, "one frame per certified player; none for the uncertified or unknown")
	eq(
		wall[1].name .. wall[1].id .. wall[1].more,
		"AnaCleaningCertified1",
		"newest certificate first, with the count of others"
	)
	eq(wall[2].name .. wall[3].name, "BenEve", "ties by name")
	eq(#QualRules.wall(people, known, 2), 2, "no more than the frames")
	local certified = Achievements.byId.CareerCertified
	eq(certified.requirement.stat .. certified.requirement.count, "Certifications1", "first certificate")
	eq(Achievements.byId.CareerMasterOfAll.requirement.count, #QualConfig.CERTIFICATIONS, "all seven")
	eq(certified.reward, nil, "recognition only")
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/AchievementService.luau")
	assert(
		service:find('Certifications = #Qualifications.held(data, "Certified"', 1, true),
		"the statistic counts certificates held"
	)
end)

test("guidance 9.4: next steps from the player's own record, never restricting", function()
	local function ctxFor(xp)
		return {
			skills = Skills.LIST,
			courses = QualConfig.COURSES,
			certs = QualConfig.CERTIFICATIONS,
			xpOf = function(id)
				return xp[id] or 0
			end,
			levelOf = function(n)
				return SkillLevels.levelFor(n)
			end,
			xpFor = function(level)
				return SkillLevels.xpFor(level)
			end,
			jobsFor = { AnimalCare = { "Dog Walking" }, Cleaning = { "Apartment Cleaning" } },
			shared = "CustomerService",
		}
	end
	-- a new player: nothing worked yet, one thing to try
	local fresh = QualRules.nextSteps({}, ctxFor({}), 4)
	eq(#fresh.interests, 0, "no interests yet")
	eq(#fresh.steps, 1, "just a suggestion to try")
	eq(fresh.steps[1].kind, "Try", "try something")
	-- a landscaper who also cleans: interests from jobs actually done (Customer Service, which every
	-- job gives, isn't an interest)
	local xp = { Landscaping = 600, Cleaning = 150, CustomerService = 400 }
	local data = {
		SkillXP = xp,
		SkillStats = { Landscaping = { jobs = 12 }, Cleaning = { jobs = 4 }, CustomerService = { jobs = 16 } },
	}
	local g = QualRules.nextSteps(data, ctxFor(xp), 4)
	eq(table.concat(g.interests, ","), "Landscaping,Cleaning", "most worked first, Customer Service left out")
	eq(g.steps[1].skill .. ":" .. g.steps[1].kind, "Landscaping:Train", "level 3: the course is open")
	eq(g.steps[2].skill .. ":" .. g.steps[2].kind, "Cleaning:Grow", "level 1: grow")
	eq(g.steps[2].text, "350 XP to level 3, then its course opens.", "how far to the course's level")
	eq(g.steps[#g.steps].kind, "Try", "always one untried skill last")
	assert(#g.steps <= 4, "no more than asked")
	-- on a course
	data.Training = { Course = "LandscapingCourse", Jobs = 2 }
	g = QualRules.nextSteps(data, ctxFor(xp), 4)
	eq(g.steps[1].kind, "Course", "the course in progress")
	-- trained, then the certificate's checks in turn
	data.Training = { Course = "", Jobs = 0 }
	data.Trained = { LandscapingCourse = 1 }
	g = QualRules.nextSteps(data, ctxFor(xp), 4)
	eq(g.steps[1].text, "1150 XP to level 5, then you can be certified.", "level first")
	xp.Landscaping = 1800
	data.SkillStats.Landscaping.recent = { 95, 95 }
	g = QualRules.nextSteps(data, ctxFor(xp), 4)
	eq(g.steps[1].text, "3 more rated jobs in it, then you can be certified.", "then rated jobs")
	data.SkillStats.Landscaping.recent = { 95, 80, 85, 88, 90 }
	g = QualRules.nextSteps(data, ctxFor(xp), 4)
	eq(g.steps[1].text, "Your recent average is 87%; 90% needed to be certified.", "then the average")
	data.SkillStats.Landscaping.recent = { 95, 95, 95, 95, 95 }
	eq(QualRules.nextSteps(data, ctxFor(xp), 4).steps[1].kind, "Certify", "ready")
	data.Certified = { LandscapingCertified = 1 }
	eq(QualRules.nextSteps(data, ctxFor(xp), 4).steps[1].kind, "Certified", "certified")
	-- changing direction keeps everything: the record only grows
	xp.AnimalCare = 900
	data.SkillStats.AnimalCare = { jobs = 30 }
	g = QualRules.nextSteps(data, ctxFor(xp), 4)
	eq(g.interests[1], "AnimalCare", "the new direction leads")
	eq(QualRules.isCertified(data, "LandscapingCertified"), true, "the old certificate stays")
	-- nothing here restricts: it never changes the save
	local before = #QualRules.held(data, "Certified", QualConfig.certificationById)
	QualRules.nextSteps(data, ctxFor(xp), 4)
	eq(#QualRules.held(data, "Certified", QualConfig.certificationById), before, "read only")
	eq(SkillLevels.xpFor(5), 1750, "xpFor")
end)

test("next steps (QA, 2026-12-20): only a job open at the player's level is named", function()
	-- QA's case on 304a10d: a Level 10 player with nothing tried read "Jobs like Forecourt Leaf
	-- Clearing build it", Westbridge's Level 11 work
	local at10 = WorkHistory.openJobsFor("Landscaping", Jobs, 10)
	eq(table.find(at10, "Forecourt Leaf Clearing"), nil, "no Westbridge job at Level 10")
	assert(table.find(at10, "Garden Cleanup") and table.find(at10, "Leaf Blowing"), "Maplewood's are named")
	assert(
		table.find(WorkHistory.openJobsFor("Landscaping", Jobs, 11), "Forecourt Leaf Clearing"),
		"open from Level 11"
	)
	-- never a job above the level or awaiting Julie's approval, for any skill at any level
	local function openAt(name: string, level: number): boolean
		for _, job in Jobs do
			if
				type(job) == "table"
				and job.displayName == name
				and not job.pending
				and type(job.unlockLevel) == "number"
				and job.unlockLevel <= level
			then
				return true
			end
		end
		return false
	end
	for level = 1, 12 do
		for _, skill in Skills.LIST do
			for _, name in WorkHistory.openJobsFor(skill.id, Jobs, level) do
				assert(openAt(name, level), `{name} named for {skill.id} at Level {level}`)
			end
		end
	end
	-- the ones a customer would call about now first, then the rest, each A to Z, each name once
	local made = {
		A = { displayName = "Alpha", unlockLevel = 1, skills = { Landscaping = 1 } },
		B = { displayName = "Bravo", unlockLevel = 1, skills = { Landscaping = 1 } },
		C = { displayName = "Charlie", unlockLevel = 1, skills = { Landscaping = 1 } },
		C2 = { displayName = "Charlie", unlockLevel = 1, skills = { Landscaping = 1 } },
		D = { displayName = "Delta", unlockLevel = 3, skills = { Landscaping = 1 } },
		E = { displayName = "Echo", unlockLevel = 1, pending = true, skills = { Landscaping = 1 } },
		F = { displayName = "Foxtrot", unlockLevel = 1, skills = { Cleaning = 1 } },
	}
	local open2 = WorkHistory.openJobsFor("Landscaping", made, 2)
	eq(table.concat(open2, ","), "Alpha,Bravo,Charlie", "open, A to Z")
	eq(
		table.concat(WorkHistory.openJobsFor("Landscaping", made, 2, { C2 = true, B = true, D = true }), ","),
		"Bravo,Charlie,Alpha",
		"callable first; a locked one never, even if called"
	)
	eq(
		table.concat(WorkHistory.openJobsFor("Landscaping", made, 3, { D = true }), ","),
		"Delta,Alpha,Bravo,Charlie",
		"Delta from Level 3"
	)
	-- a skill with no open job is skipped: the next one not tried yet is suggested instead
	local function guidance(jobsFor)
		return QualRules.nextSteps({}, {
			skills = Skills.LIST,
			courses = QualConfig.COURSES,
			certs = QualConfig.CERTIFICATIONS,
			xpOf = function()
				return 0
			end,
			levelOf = function(n)
				return SkillLevels.levelFor(n)
			end,
			xpFor = function(level)
				return SkillLevels.xpFor(level)
			end,
			jobsFor = jobsFor,
			shared = "CustomerService",
		}, 4)
	end
	local function tryStep(g)
		for _, step in g.steps do
			if step.kind == "Try" then
				return step
			end
		end
		return nil
	end
	local skipped = tryStep(guidance({ Landscaping = {}, AnimalCare = { "Dog Walking" } }))
	eq(skipped and skipped.skill, "AnimalCare", "Landscaping had none open")
	eq(tryStep(guidance({ Landscaping = {} })), nil, "no locked job is ever named")
	-- QA's save at Level 10: the suggestion is Maplewood's
	local jobsFor = {}
	for _, skill in Skills.LIST do
		jobsFor[skill.id] = WorkHistory.openJobsFor(skill.id, Jobs, 10)
	end
	local step = tryStep(guidance(jobsFor))
	assert(step and step.skill == "Landscaping", "Landscaping is still the one to try")
	eq(step.text:find("Forecourt", 1, true), nil, `no Westbridge job: {step.text}`)
	-- the server passes the open jobs, by the call rules, not every job that builds the skill
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/ProfessionalService.luau")
	assert(
		service:find("jobsFor[s.id] = WorkHistory.openJobsFor(s.id, Jobs, level, callable)", 1, true),
		"ProfessionalService names open jobs"
	)
	eq(service:find("jobsFor[s.id] = s.jobTypes", 1, true), nil, "not every job")
	local calls = fs.readFile("src/server/Services/CallService.luau")
	local from = calls:find("function CallService.callableJobs", 1, true)
	assert(from, "CallService.callableJobs")
	local body = calls:sub(from, calls:find("\nend\n", from, true))
	for _, rule in
		{
			"not job.pending",
			"level >= job.unlockLevel",
			"customerCalls(player, npcId, jobId, level, stars)",
		}
	do
		assert(body:find(rule, 1, true), `callableJobs checks {rule}, as offersFor does`)
	end
	eq(body:find("Calls.inWindow", 1, true), nil, "the window still only chooses what rings")
end)

test("centers 9.4: Maplewood open, Westbridge planned only", function()
	local maplewood = CareerCenters.byId.MaplewoodCommunityCenter
	eq(maplewood.status, "Open", "Maplewood open")
	eq(maplewood.tier, "Foundation", "foundation")
	eq(
		maplewood.desks.Training .. "," .. maplewood.desks.Certification,
		"CareerTraining,Certifications",
		"its desks"
	)
	local westbridge = CareerCenters.byId.WestbridgeEnterpriseCenter
	eq(westbridge.status, "Planned", "Westbridge not built")
	eq(next(westbridge.desks), nil, "no desks")
	eq(#CareerCenters.open(), 1, "one open center")
	for _, offer in
		{
			"AdvancedTraining",
			"SpecializedCertification",
			"BusinessRegistration",
			"Licensing",
			"EmployeeRecruitment",
			"CommercialContracts",
		}
	do
		assert(table.find(westbridge.offers, offer), `Westbridge plans {offer}`)
	end
end)

-- Milestone 8.2: community activities -------------------------------------------------------------

test("social 8.2: the Evening Social is approved as planned and never overlaps the Running Club", function()
	local es = Events.byId.EveningSocial
	local rc = Events.byId.RunningClub
	assert(es, "the Evening Social exists")
	eq(es.kind, "Gathering", "kind")
	eq(es.schedule.period, 3600, "hourly")
	eq(es.schedule.offset, 45 * 60, "at a quarter to")
	eq(es.durationSeconds, 180, "3 minutes")
	eq(next(es.rewards), nil, "no XP or money: achievement only")
	eq(es.meetingPoint.name, "the park gazebo", "at the gazebo")
	-- each event's whole window, reminder to the end of Completed, within the hour
	local function window(e: any): (number, number)
		local from = e.schedule.offset - (e.notifyBefore or 0)
		return from, e.schedule.offset + e.gatherSeconds + e.durationSeconds + e.completedSeconds
	end
	local a1, a2 = window(rc)
	local b1, b2 = window(es)
	a1 = a1 % 3600
	-- the Running Club's reminder starts at :55 of the hour before
	eq(b2 <= a1 or b2 <= a1 + 3600, true, "the Social is over before the run's reminder")
	eq(b1 >= a2, true, "the Social's reminder comes after the run is over")
	-- guests stand inside the meeting circle, and there are two or three of them
	local cfg = es.guests :: any
	eq(#cfg.spots >= 2 and #cfg.spots <= 3, true, "two or three residents")
	for i, spot in cfg.spots do
		local dx, dz = spot[1] - es.meetingPoint.x, spot[2] - es.meetingPoint.z
		eq(dx * dx + dz * dz <= es.meetingPoint.radius ^ 2, true, `guest {i} inside the circle`)
	end
	eq(
		Community.status({ start = 100, activeAt = 160, endsAt = 340, doneAt = 370 }, 130, 3700, "Social").detail,
		"Social starts in 0:30",
		"its own word"
	)
	eq(
		Community.status({ start = 100, activeAt = 160, endsAt = 340, doneAt = 370 }, 130, 3700).detail,
		"Run starts in 0:30",
		"runs unchanged"
	)
end)

test("social 8.2: community achievements read their own records", function()
	local function save(runs: number, together: number, socials: number)
		return {
			Events = {
				RunningClub = { Joined = runs, Completed = runs, Distance = 0, Together = together },
				EveningSocial = { Joined = socials, Completed = socials, Distance = 0 },
			},
			Achievements = {},
		}
	end
	local s = AchievementLogic.stats(save(3, 1, 0))
	eq(s.RunsTogether, 1, "runs together")
	eq(s.EveningSocials, 0, "socials")
	eq(s.CommunityActivities, 1, "one of two activities")
	eq(AchievementLogic.stats(save(0, 0, 2)).CommunityActivities, 1, "the Social alone")
	eq(AchievementLogic.stats(save(9, 0, 9)).CommunityActivities, 2, "both, counted once each")
	eq(AchievementLogic.stats({}).CommunityActivities, 0, "an empty save")
	local function unlocked(data: any): string
		local ids = AchievementLogic.unlock(data, Achievements.LIST, 1, false)
		local out = {}
		for _, id in ids do
			if Achievements.byId[id].category == "Community" then
				table.insert(out, id)
			end
		end
		table.sort(out)
		return table.concat(out, ",")
	end
	eq(unlocked(save(5, 0, 0)), "", "running alone earns no Community medal")
	eq(unlocked(save(1, 1, 0)), "CommunityRunningMates", "a run together")
	eq(unlocked(save(1, 0, 1)), "CommunityRegular", "one of each")
	eq(unlocked(save(1, 1, 5)), "CommunityGoodNeighbor,CommunityRegular,CommunityRunningMates", "all three")
	for _, id in { "CommunityRunningMates", "CommunityRegular", "CommunityGoodNeighbor" } do
		local a = Achievements.byId[id]
		eq(a.category, "Community", `{id} category`)
		eq(AchievementLogic.STATS[a.requirement.stat] ~= nil, true, `{id} statistic`)
		eq(a.rewards == nil, true, `{id} recognition only`)
	end
	-- no Clean-up achievement (removed 2026-12-13)
	for _, a in Achievements.LIST do
		eq(string.find(string.lower(a.name), "clean", 1, true), nil, `{a.name} isn't a Clean-up medal`)
	end
end)

-- Milestone 8.3: leaderboards ---------------------------------------------------------------------

test("leaderboards 8.3: weeks start Monday 00:00 UTC and are named by ISO week", function()
	local mon = 1797206400 -- Monday 2026-12-14 00:00 UTC
	eq(Leaderboards.weekStart(mon), mon, "a Monday midnight starts a week")
	eq(Leaderboards.weekStart(mon - 1), mon - 7 * 86400, "a second before is the week before")
	eq(Leaderboards.weekEnd(mon - 1), mon, "which ends at that midnight")
	eq(Leaderboards.weekKey(mon - 1), "2026_50", "Sunday 13 December: week 50")
	eq(Leaderboards.weekKey(mon), "2026_51", "Monday 14 December: week 51")
	eq(Leaderboards.weekKey(mon + 6 * 86400 + 86399), "2026_51", "to the end of Sunday")
	eq(Leaderboards.weekKey(1798761600), "2026_53", "1 January 2027 is in 2026's week 53")
	eq(Leaderboards.weekKey(1799020800), "2027_01", "Monday 4 January 2027: week 1")
	eq(Leaderboards.weekKey(1766966400), "2026_01", "Monday 29 December 2025: 2026's week 1")
	eq(
		Leaderboards.weekIndex(mon - 1),
		Leaderboards.FIRST_WEEK,
		"the week of 7 December is the board's first"
	)
	eq(Leaderboards.resetsIn(mon - 3 * 86400), "Resets in 3 days", "days")
	eq(Leaderboards.resetsIn(mon - 5 * 3600), "Resets in 5 hours", "hours")
	eq(Leaderboards.resetsIn(mon - 90), "Resets in 2 min", "minutes")
end)

test("leaderboards 8.3: the weekly count restarts each week and leaves lifetime stats alone", function()
	local mon = 1797206400
	local data: any = { Stats = { JobsCompleted = 40 }, Weekly = { Week = "", Jobs = 0 } }
	eq(Leaderboards.addJob(data, mon - 100), 1, "first job of week 50")
	eq(Leaderboards.addJob(data, mon - 50), 2, "second")
	eq(Leaderboards.weekCount(data, mon - 10), 2, "counted")
	eq(Leaderboards.weekCount(data, mon), 0, "a new week starts at 0")
	eq(Leaderboards.addJob(data, mon + 10), 1, "and counts from 1")
	eq(data.Weekly.Week, "2026_51", "the save knows which week")
	eq(data.Stats.JobsCompleted, 40, "lifetime statistics untouched")
	eq(Leaderboards.weekCount({}, mon), 0, "an old save")
	eq(Leaderboards.weekCount({ Weekly = { Week = "2026_51", Jobs = 0 / 0 } }, mon), 0, "a bad value")
	-- Professional XP: every skill in the list, nothing else
	local skills = { { id = "Lawn" }, { id = "Cleaning" } }
	eq(
		Leaderboards.professionalXp({ SkillXP = { Lawn = 120, Cleaning = 30, Gone = 999 } }, skills),
		150,
		"sum"
	)
	eq(Leaderboards.professionalXp({}, skills), 0, "none")
end)

test("leaderboards 8.3: one weekly store, each value carrying its week", function()
	local mon = 1797206400 -- Monday 2026-12-14, week 2 of the board
	eq(Leaderboards.encode(mon - 1, 12), 1000012, "week 1, 12 jobs")
	eq(Leaderboards.encode(mon, 3), 2000003, "week 2, 3 jobs")
	eq(Leaderboards.decode(2000003, mon + 86400), 3, "this week's value")
	eq(Leaderboards.decode(1000012, mon + 86400), 0, "last week's value counts as none")
	eq(Leaderboards.decode("x", mon), 0, "not a number")
	local lo, hi = Leaderboards.range(mon + 3600)
	eq(lo, 2000001, "at least one job this week")
	eq(hi, 2999999, "and below next week")
	eq(1000012 < lo, true, "last week's entries fall below this week's range")
	eq(Leaderboards.encode(mon, 5e6), 2999999, "capped")
	eq(Leaderboards.encode(mon + 40 * 52 * 7 * 86400, 1) < 2 ^ 31, true, "small numbers for 40 years")
	eq(Leaderboards.WEEKLY_STORE, "WeeklyJobs", "one fixed store (one RTBF template)")
end)

test("leaderboards 8.3: ranks merge this server's players over the last read", function()
	local read = {
		{ userId = 1, value = 30 },
		{ userId = 2, value = 25 },
		{ userId = 3, value = 25 },
		{ userId = 4, value = 4 },
	}
	-- player 4 is here and has finished more since the read; player 9 is here with none
	local list = Leaderboards.merge(read, { [4] = 26, [9] = 0 })
	eq(#list, 4, "zeros left out")
	eq(list[1].userId, 1, "first")
	eq(list[2].userId, 4, "the fresher count from the save")
	eq(Leaderboards.rank(list, 4), 2, "second")
	eq(Leaderboards.rank(list, 2), 3, "a tie shares a place")
	eq(Leaderboards.rank(list, 3), 3, "both third")
	eq(Leaderboards.rank(list, 9), nil, "not on the board yet")
	eq(Leaderboards.userIdOf("User_123"), 123, "key")
	eq(Leaderboards.userIdOf("Player_123"), nil, "only our keys")
	eq(Leaderboards.keyFor(55), "User_55", "the RTBF pattern")
end)

test("leaderboards 8.4: late or repeated writes never lower a score or count a job twice", function()
	local mon = 1797206400
	-- this week: 5 from a retry after 6 was written from another server
	eq(
		Leaderboards.keepHigher(Leaderboards.encode(mon, 6), Leaderboards.encode(mon, 5)),
		nil,
		"the older 5 is dropped"
	)
	eq(
		Leaderboards.keepHigher(Leaderboards.encode(mon, 5), Leaderboards.encode(mon, 6)),
		2000006,
		"the newer 6 is kept"
	)
	eq(
		Leaderboards.keepHigher(Leaderboards.encode(mon, 6), Leaderboards.encode(mon, 6)),
		nil,
		"the same again writes nothing"
	)
	-- last week's high count never beats this week's first job
	eq(
		Leaderboards.keepHigher(Leaderboards.encode(mon - 60, 900), Leaderboards.encode(mon, 1)),
		2000001,
		"a new week replaces it"
	)
	-- and a late retry of last week's value can't come back over this week's
	eq(
		Leaderboards.keepHigher(Leaderboards.encode(mon, 1), Leaderboards.encode(mon - 60, 900)),
		nil,
		"the old week stays out"
	)
	eq(Leaderboards.keepHigher(nil, 2000001), 2000001, "a first write")
	-- the rollover: a save whose count is from last week shows 0 this week, then 1 after a job
	local data: any = { Weekly = { Week = "2026_50", Jobs = 900 } }
	eq(Leaderboards.weekCount(data, mon), 0, "last week's count is not carried forward")
	eq(Leaderboards.addJob(data, mon + 5), 1, "the first job of the week is 1, not 901")
	local service = require("@lune/fs").readFile("src/server/Services/LeaderboardService.luau")
	eq(service:find("keepHigher", 1, true) ~= nil, true, "the service writes with keepHigher")
	eq(service:find("SetAsync", 1, true), nil, "and never a plain SetAsync")
end)

test("leaderboards 8.3: only finished jobs count, and a place on a board pays nothing", function()
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/LeaderboardService.luau")
	eq(service:find("JobService.onCompleted", 1, true) ~= nil, true, "counts JobService's finished jobs")
	for _, banned in
		{ "EconomyService", "addCash", "ProgressionService.addXp", "EventService", "Stats.JobsCompleted" }
	do
		eq(service:find(banned, 1, true), nil, `never {banned}`)
	end
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find('Weekly = { Week = "", Jobs = 0 }', 1, true) ~= nil, true, "the save's weekly record")
	-- a delivery route finishes once: JobService's completion runs once per job
	local jobs = fs.readFile("src/server/Services/JobService.luau")
	local _, n = string.gsub(jobs, "for _, callback in completedCallbacks do", "")
	eq(n, 1, "one place calls the finished-job listeners")
end)

test("course focus 10.2: about half of calls build the course's skill, the rest are other work", function()
	eq(Calls.COURSE_FOCUS_SHARE, 0.5, "approved share")
	local offers = {}
	for jobId, job in Jobs do
		if type(job) == "table" and job.unlockLevel and job.unlockLevel <= 10 then
			table.insert(offers, { jobId = jobId, npcId = "N", siteId = jobId })
		end
	end
	eq(#Calls.focusOffers(offers, nil, Jobs, 0), #offers, "no course: every offer")
	local function share(skill: string): number
		local inSkill, n = 0, 0
		for i = 1, 2000 do
			local list = Calls.focusOffers(offers, skill, Jobs, (i - 0.5) / 2000)
			local pick = Calls.pickOffer(list, {}, nil, function()
				return ((i * 7919) % 1000) / 1000
			end)
			n += 1
			if pick and (Jobs[pick.jobId].skills[skill] or 0) > 0 then
				inSkill += 1
			end
		end
		return inSkill / n
	end
	for _, skill in { "AutomotiveCare", "AnimalCare", "Landscaping", "Logistics" } do
		local s = share(skill)
		eq(s > 0.45 and s < 0.55, true, `{skill}: {math.floor(s * 100)}% of calls build it`)
	end
	-- Customer Service: every job builds it, so nothing changes
	eq(#Calls.focusOffers(offers, "CustomerService", Jobs, 0.9), #offers, "a skill every job gives")
	-- nothing in the skill free right now: every offer still rings (focus never stops a call)
	local noCar = {}
	for _, o in offers do
		if o.jobId ~= "CarWash" then
			table.insert(noCar, o)
		end
	end
	eq(#Calls.focusOffers(noCar, "AutomotiveCare", Jobs, 0.1), #noCar, "no car wash free: all offers")
	-- (QA, 2026-12-20) never the same customer twice in a row: when only the last caller has the
	-- skill's work, all offers stay; anyone else's work in the skill is still chosen
	local car = { jobId = "CarWash", npcId = "Delgado", siteId = "car" }
	local mixed = { car, { jobId = "LeafBlowing", npcId = "Kim", siteId = "leaves" } }
	eq(Calls.focusOffers(mixed, "AutomotiveCare", Jobs, 0.1)[1], car, "his work, when he didn't call last")
	eq(#Calls.focusOffers(mixed, "AutomotiveCare", Jobs, 0.1, nil, "Kim"), 1, "someone else called last")
	eq(
		#Calls.focusOffers(mixed, "AutomotiveCare", Jobs, 0.1, nil, "Delgado"),
		2,
		"he called last: all offers"
	)
	eq(#Calls.focusOffers(mixed, "AutomotiveCare", Jobs, 0.9, nil, "Delgado"), 1, "the other side as before")
	eq(#Calls.focusOffers(mixed, "AutomotiveCare", Jobs, 0.9, nil, "Kim"), 2, "either side: all offers")
	local twoCars = { car, { jobId = "CarWash", npcId = "Grant", siteId = "car2" }, mixed[2] }
	eq(
		#Calls.focusOffers(twoCars, "AutomotiveCare", Jobs, 0.1, nil, "Delgado"),
		2,
		"another car still focused"
	)
	-- only offers that passed every call rule are chosen from
	for _, o in Calls.focusOffers(offers, "AnimalCare", Jobs, 0.1) do
		eq(table.find(offers, o) ~= nil, true, "chosen from the allowed offers")
	end
	local service = require("@lune/fs").readFile("src/server/Services/CallService.luau")
	eq(service:find("Calls.focusOffers(offers", 1, true) ~= nil, true, "the call picker uses it")
	eq(service:find("share, s.lastCaller, recent, now)", 1, true) ~= nil, true, "with the last caller")
	eq(
		service:find("local offers, fallback = CallService.offersFor(player, focus)", 1, true) ~= nil,
		true,
		"after every call rule"
	)
end)

test("preferred work: optional, about half of calls, a course first, saved, free to change", function()
	eq(Calls.PREFERRED_WORK_SHARE, 0.5, "approved share")
	-- the default is any work: no focus at all
	local skill, share = Calls.focusFor(nil, nil)
	eq(skill, nil, "no preference, no course: any available work")
	eq(share, 0, "no lean")
	skill, share = Calls.focusFor(nil, "Landscaping")
	eq(skill, "Landscaping", "the preferred skill")
	eq(share, Calls.PREFERRED_WORK_SHARE, "its share")
	-- an active training course takes priority; never both at once
	skill, share = Calls.focusFor("AutomotiveCare", "Landscaping")
	eq(skill, "AutomotiveCare", "the course comes first")
	eq(share, Calls.COURSE_FOCUS_SHARE, "the course's share")
	-- about half of calls, among offers every rule allowed, falling back when none are free
	local offers = {}
	for jobId, job in Jobs do
		if type(job) == "table" and job.unlockLevel and job.unlockLevel <= 10 then
			table.insert(offers, { jobId = jobId, npcId = "N", siteId = jobId })
		end
	end
	for _, s in Skills.LIST do
		local focus, sh = Calls.focusFor(nil, s.id)
		local inSkill = 0
		for i = 1, 2000 do
			local list = Calls.focusOffers(offers, focus, Jobs, (i - 0.5) / 2000, sh)
			local pick = Calls.pickOffer(list, {}, nil, function()
				return ((i * 7919) % 1000) / 1000
			end)
			if pick and (Jobs[pick.jobId].skills[s.id] or 0) > 0 then
				inSkill += 1
			end
		end
		local got = inSkill / 2000
		if s.id == "CustomerService" then
			eq(got, 1, "every job builds Customer Service")
		else
			eq(got > 0.45 and got < 0.55, true, `{s.id}: {math.floor(got * 100)}% of calls`)
		end
	end
	local noCar = {}
	for _, o in offers do
		if o.jobId ~= "CarWash" then
			table.insert(noCar, o)
		end
	end
	local focus, sh = Calls.focusFor(nil, "AutomotiveCare")
	eq(#Calls.focusOffers(noCar, focus, Jobs, 0.1, sh), #noCar, "no car wash free: other work rings")
	-- the server: saved, validated, any time, no cost; calls lean only through focusOffers
	local service = fs.readFile("src/server/Services/CallService.luau")
	eq(
		service:find("Calls.focusFor(course and course.skill, s.preferred)", 1, true) ~= nil,
		true,
		"course first"
	)
	eq(service:find('elseif action == "Prefer" then', 1, true) ~= nil, true, "the Grind Line setting")
	eq(service:find("Skills.isSkill(callId)", 1, true) ~= nil, true, "only a real skill or Any")
	eq(service:find('PreferredWork = preferred or ""', 1, true) ~= nil, true, "saved")
	local prefer = service:match('elseif action == "Prefer" then(.-)elseif action == "Duty"') or ""
	for _, word in { "Cash", "XP", "Stars", "trySpend", "addCash" } do
		eq(prefer:find(word, 1, true), nil, `changing it never touches {word}`)
	end
	local template = fs.readFile("src/server/Data/Template.luau")
	eq(template:find('PreferredWork = "",', 1, true) ~= nil, true, "defaults to any available work")
	-- (P12.2 step 1: the Grind Line app has its own module)
	local phone = fs.readFile("src/client/Controllers/GrindLineApp.luau")
	eq(phone:find("preferredCard(body, nextOrder())", 1, true) ~= nil, true, "in the Grind Line app")
end)

test("economy model 10.1: the audit's tables from the real configs, and its rules", function()
	local EconomyModel = require("../src/shared/Util/EconomyModel")
	local config = {
		jobs = Jobs,
		xpToNext = Levels.XP_TO_NEXT,
		tip = Quality.tip,
		skillMultiplier = function(q: number)
			return Skills.multiplierFor(q)
		end,
	}
	print("  Economy model (MILESTONE_10_PLAN.md sections 3-4; estimates, not measurements):")
	for _, p in EconomyModel.PROFILES do
		local marks = EconomyModel.toLevels(config, p)
		local row = {}
		for _, level in { 1, 5, 10 } do
			local r = EconomyModel.rates(config, EconomyModel.openAt(config, level), p)
			table.insert(row, `L{level} ${math.floor(r.cashPerHour + 0.5)}/h`)
		end
		print(
			`    {p.name}: {table.concat(row, ", ")}; Level 10 at {EconomyModel.clock(marks[10].seconds)}, ${math.floor(
				marks[10].cash
			)} earned`
		)
	end
	-- the audit's figures (2026-12-13), so the model stays the one the decisions were made on. The
	-- audit used the curve before Julie's (2026-12-20), so these run on that curve (Data/Migrations'
	-- copy); today's curve is printed above and checked after.
	local auditConfig = table.clone(config)
	auditConfig.xpToNext = Migrations.CURVE_BEFORE
	local audit = EconomyModel.toLevels(auditConfig, EconomyModel.PROFILES[2])
	-- (2026-12-15: 80:05 before the two Community Center gardening estimates were shortened to what
	-- the B2 logs measured; pay and XP unchanged)
	eq(EconomyModel.clock(audit[10].seconds), "77:53", "Intermediate: Level 10 at 77:53")
	eq(math.floor(audit[10].cash), 3355, "Intermediate: $3,355 earned by Level 10")
	-- Julie's curve (2026-12-20), with today's Maplewood pay and XP: Level 10 takes longer
	local mid = EconomyModel.toLevels(config, EconomyModel.PROFILES[2])
	eq(EconomyModel.clock(mid[10].seconds), "113:31", "Intermediate on Julie's curve: Level 10 at 113:31")
	eq(#EconomyModel.openAt(config, 10), 23, "23 job types by Level 10")
	-- better players earn more and level faster; nobody reaches Level 10 without playing
	local b, e =
		EconomyModel.toLevels(config, EconomyModel.PROFILES[1]),
		EconomyModel.toLevels(config, EconomyModel.PROFILES[3])
	eq(b[10].seconds > mid[10].seconds and mid[10].seconds > e[10].seconds, true, "skill makes it quicker")
	eq(e[10].seconds > 30 * 60, true, "even an experienced player plays over 30 minutes")
	-- Cherry-picking (only the 3 best-paid jobs a minute; a declined call costs the wait and most of
	-- a ring), as found on 2026-12-13: intermediate and experienced players gain at most +4%; a slow
	-- beginner gains +9% to +20% at Levels 7-10 (long jobs cost them most). Payouts stay unchanged
	-- until real job times are in (MILESTONE_10_PLAN.md); this checks it never gets worse.
	for level = 4, 10 do
		for _, p in EconomyModel.PROFILES do
			local all, picked = EconomyModel.cherryPick(config, level, p, 3, Calls.DECLINE_GAP_SECONDS + 5)
			local limit = if p.name == "Beginner" then 1.21 else 1.05
			eq(
				picked < all * limit,
				true,
				`L{level} {p.name}: cherry-picking ${math.floor(picked)}/h, every call ${math.floor(all)}/h`
			)
		end
	end
end)

test("analytics 10.1: event names and fields inside Roblox's limits; measurement only", function()
	local Metrics = require("../src/shared/Util/Metrics")
	local names = 0
	for key, name in Metrics.EVENTS do
		names += 1
		eq(key, name, "event key is its name")
		eq(Metrics.validName(name), true, `{name} is a valid name`)
	end
	eq(names <= 100, true, "under 100 custom event names")
	eq(Metrics.validName("a,b"), false, "no commas")
	eq(Metrics.validName("__x"), false, "no reserved prefix")
	eq(Metrics.levelField(3), "L3", "level field")
	eq(Metrics.awayBand(0.5), "Same day", "away band")
	eq(Metrics.awayBand(3), "2-6 days", "away band")
	eq(Metrics.awayBand(45), "30+ days", "away band")
	local f = Metrics.fields("CarWash", nil, "L2")
	eq(f.CustomField01 == "CarWash" and f.CustomField02 == nil and f.CustomField03 == "L2", true, "fields")
	local total, work, wait = Metrics.jobTimes(100, 110, 130, 135)
	eq(total == 35 and work == 20 and wait == 5, true, "job times")
	local _, _, none = Metrics.jobTimes(100, 110, nil, 135)
	eq(none, 0, "no done time: no wait counted")
	-- within Roblox's limits: 115+ shop items is over the 100 SKUs, so the SKU is the shop (the item
	-- is a custom field)
	local shops = {}
	for _, item in Items.LIST do
		shops[item.category] = true
	end
	for _, item in Lifestyle.ITEMS do
		shops[item.category] = true
	end
	local skus = 0
	for _ in shops do
		skus += 1
	end
	eq(skus < 20, true, `{skus} shop SKUs`)
	eq(#Metrics.ONBOARDING <= 100, true, "onboarding steps")
	-- measurement only: the service never pays, charges or levels anyone
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/MetricsService.luau")
	for _, banned in
		{ "addCash", "trySpend", "data.Cash +=", "data.Cash -=", "TotalXP +=", "SkillXP", "FireClient" }
	do
		eq(service:find(banned, 1, true), nil, `MetricsService never uses {banned}`)
	end
	eq(service:find("require(script.Parent.JobService)", 1, true), nil, "requires no game service (no loops)")
	-- every hook is in place
	for file, hook in
		{
			["src/server/Services/EconomyService.luau"] = "MetricsService.cashIn(",
			["src/server/Services/InventoryService.luau"] = "MetricsService.cashOut(",
			["src/server/Services/JobService.luau"] = "MetricsService.jobFinished(",
			["src/server/Services/CallService.luau"] = "MetricsService.call(",
			["src/server/Services/CareerService.luau"] = '"CourseFinished"',
			["src/server/Services/EventService.luau"] = '"EventJoined"',
		}
	do
		eq(fs.readFile(file):find(hook, 1, true) ~= nil, true, `{file} logs {hook}`)
	end
end)

test("featured skill 10.3: every skill once a week, +25% skill XP only, no cash or XP", function()
	local Retention = require("../src/shared/Config/Retention")
	eq(Retention.FEATURED_SKILL_BONUS, 0.25, "approved bonus (provisional)")
	eq(#Retention.FEATURED_ORDER, #Skills.LIST, "all seven skills rotate")
	for _, id in Retention.FEATURED_ORDER do
		eq(Skills.isSkill(id), true, `{id} is a skill`)
	end
	-- any 7 days in a row feature each skill once
	local start = 1797120000 + 3600 * 5
	for offset = 0, 6 do
		local seen = {}
		for d = 0, 6 do
			seen[(Retention.featuredSkill(start + (offset + d) * 86400))] = true
		end
		local n = 0
		for _ in seen do
			n += 1
		end
		eq(n, 7, "seven days, seven skills")
	end
	local _, left = Retention.featuredSkill(86400 * 100 + 600)
	eq(left, 86400 - 600, "seconds until midnight UTC")
	-- the bonus: only the featured skill, only if the job builds it, at least +1
	local award = { Landscaping = 25, CustomerService = 5 }
	eq(Retention.applyFeatured(award, "Landscaping"), 7, "25 -> +7 (rounded up)")
	eq(award.Landscaping == 32 and award.CustomerService == 5, true, "other skills unchanged")
	local small = { CustomerService = 1 }
	eq(Retention.applyFeatured(small, "CustomerService"), 1, "at least +1")
	local none = { Cleaning = 20 }
	eq(Retention.applyFeatured(none, "AutomotiveCare"), 0, "a job that doesn't build it gains nothing")
	eq(none.AutomotiveCare, nil, "and isn't given the skill")
	-- the server: added to the skill award only, after the quality bonus; pay and XP untouched
	local fs = require("@lune/fs")
	local jobs = fs.readFile("src/server/Services/JobService.luau")
	local award1 = jobs:find("local skills = Skills.awardFor(def, count, quality)", 1, true)
	local apply = jobs:find("Retention.applyFeatured(skills, featured)", 1, true)
	local save = jobs:find("Skills.add(d.SkillXP, skills)", 1, true)
	eq(
		award1 ~= nil and apply ~= nil and save ~= nil and award1 < apply and apply < save,
		true,
		"award, bonus, save"
	)
	for _, banned in { "featuredExtra +", "+ featuredExtra", "pay + featured", "xp + featured" } do
		eq(jobs:find(banned, 1, true), nil, `never {banned}`)
	end
	local view = fs.readFile("src/server/Services/ProfessionalService.luau")
	eq(view:find("Retention.featuredSkill(os.time())", 1, true) ~= nil, true, "the Skills app is told")
end)

test("weekly goals 10.4: optional, counted once, rewarded once, nothing lost", function()
	local Retention = require("../src/shared/Config/Retention")
	-- three goals a week, one from each slot, every goal reachable by anyone who plays
	for week = 0, 8 do
		local goals = Retention.goalsFor(week)
		eq(#goals, 3, "three goals")
		for _, g in goals do
			eq(g.target >= 1 and g.target <= 10, true, `{g.id} target`)
			eq(
				g.text:lower():find("streak") == nil and g.text:lower():find("daily") == nil,
				true,
				"no streaks"
			)
		end
	end
	-- recording: each job counts once per goal, even if reported twice (the course after the job)
	local data: any = {}
	local key, week = "2026_51", 2919
	local goals = Retention.goalsFor(week)
	local growth = goals[3]
	local newly, finished = Retention.record(data, key, week, { "Job", "Featured" }, "job1")
	eq(data.Goals.Week, key, "this week's state")
	Retention.record(data, key, week, { "Course" }, "job1")
	if table.find(growth.kinds, "Course") and table.find(growth.kinds, "Featured") then
		eq(data.Goals.Progress[growth.id], 1, "a featured job counted for a course counts once")
	end
	eq(finished, false, "not finished yet")
	-- finish everything: a week is completed once
	local done = false
	for i = 1, 12 do
		local _, f = Retention.record(
			data,
			key,
			week,
			{ "Job", "Excellent", "Perfect", "Featured", "Course", "Event" },
			`j{i}`
		)
		if f then
			eq(done, false, "finished only once")
			done = true
		end
	end
	eq(done, true, "all three done")
	eq(data.Goals.Weeks, 1, "one week on the profile")
	local _, again = Retention.record(data, key, week, { "Job" }, "late")
	eq(again, false, "never rewarded twice in a week")
	-- a new week starts over; weeks completed and rewards are never reduced
	data.Goals.Rewards = { "ThreadsSunglasses" }
	Retention.record(data, "2026_52", week + 1, { "Job" }, "n1")
	eq(data.Goals.Weeks, 1, "kept")
	eq(#data.Goals.Rewards, 1, "kept")
	eq(data.Goals.Completed, false, "a new week")
	-- an unfinished week just ends: no penalty, nothing taken
	Retention.record(data, "2026_54", week + 3, { "Job" }, "n2")
	eq(data.Goals.Weeks, 1, "missing weeks costs nothing")
	-- the reward track: existing, cosmetic shop pieces, skipping owned ones
	for _, id in Retention.WEEKLY_REWARDS do
		local item = Lifestyle.get(id)
		eq(item ~= nil, true, `{id} exists`)
		if item then
			eq(
				item.category == "Clothing" or item.category == "Accessory" or item.category == "Furniture",
				true,
				`{id} is cosmetic`
			)
			eq(item.price > 0 and item.price <= 100, true, `{id} is a modest piece`)
		end
	end
	eq(
		Retention.nextReward(function(id)
			return id == "ThreadsSunglasses"
		end),
		"NaturalRetreatPottedFern",
		"skips owned"
	)
	eq(
		Retention.nextReward(function()
			return true
		end),
		nil,
		"after the track: the emblem only"
	)
	-- the view
	local view = Retention.view(data, "2026_54", week + 3, 3600)
	eq(#view.goals, 3, "three rows")
	eq(view.weeks, 1, "weeks completed")
	-- the server: no cash, XP or skill XP; counted from confirmed events only
	local fs = require("@lune/fs")
	local service = fs.readFile("src/server/Services/RetentionService.luau")
	for _, banned in { "addCash", "addXp", "TotalXP", "SkillXP", "data.Cash" } do
		eq(service:find(banned, 1, true), nil, `RetentionService never uses {banned}`)
	end
	eq(service:find("JobService.onCompleted", 1, true) ~= nil, true, "finished, paid jobs")
	eq(
		fs.readFile("src/server/Services/CareerService.luau")
			:find('RetentionService.record(player, { "Course" }', 1, true) ~= nil,
		true,
		"course counts"
	)
	eq(
		fs.readFile("src/server/Services/EventService.luau")
			:find('RetentionService.record, player, { "Event" }', 1, true) ~= nil,
		true,
		"events, once a run"
	)
	eq(fs.readFile("src/server/Data/Template.luau"):find("Goals = {", 1, true) ~= nil, true, "the save")
end)

test("economic framework 10.5: hours-of-play prices, no compounding, deferred costs off", function()
	local Economy = require("../src/shared/Config/Economy")
	local fs = require("@lune/fs")
	-- every entity the approval lists is in the framework
	local kinds = {}
	for _, e in Economy.CATALOG do
		kinds[e.kind] = true
		eq(e.opens >= 11 and e.opens <= 20, true, `{e.id} opens in Westbridge`)
		eq(e.hours[1] <= e.hours[2], true, `{e.id} hours`)
	end
	for _, k in
		{
			"Vehicle",
			"Property",
			"Training",
			"Certification",
			"Business",
			"BusinessAccount",
			"Equipment",
			"Employee",
			"Contract",
			"Expansion",
		}
	do
		eq(kinds[k], true, `framework has {k}`)
	end
	for _, id in
		{
			"CompactCar",
			"Pickup",
			"CargoVan",
			"PrivateApartment",
			"Townhouse",
			"House",
			"BidContract",
			"ServiceAgreement",
		}
	do
		eq(Economy.byId[id] ~= nil, true, id)
	end
	-- income bands only rise; Level 10's matches the measured model (about $3,400 an hour)
	local last = 0
	for level = 1, 20 do
		local band = Economy.incomeAt(level)
		eq(band >= last, true, `band at {level} rises`)
		last = band
	end
	eq(Economy.incomeAt(10), 3400, "Level 10 anchor")
	-- prices sit in their hours of play
	local car = Economy.byId.CompactCar
	local low, high = Economy.priceRange(car)
	eq(low, 20000, "car low")
	eq(high, 30000, "car high")
	eq(Economy.priceFits(car, 25000), true, "a car at $25,000 fits")
	eq(Economy.priceFits(car, 5000), false, "a cheap car doesn't")
	-- Maplewood money keeps its value but doesn't skip several goals: 10 hours of Level-10 play
	-- buys at most the first Westbridge goal or two
	local saved = 10 * Economy.incomeAt(10)
	local firstThree = 0
	for _, id in { "CompactCar", "CargoVan", "BusinessRegistration" } do
		firstThree += (Economy.priceRange(Economy.byId[id]))
	end
	eq(firstThree > saved, true, "savings shorten goals, never skip three")
	eq(saved >= (Economy.priceRange(car)), true, "but they still buy something real")
	-- assignment pay follows the band; bigger cargo pays more per job, never less
	local small = Economy.assignmentPay(11, 5, "Small")
	eq(Economy.assignmentPay(11, 5, "Large") > small, true, "large cargo pays more")
	eq(
		math.abs(small * 12 * Economy.WORK_SHARE - Economy.incomeAt(11)) < 50,
		true,
		"an hour of 5-minute jobs ~ the band"
	)
	-- employees: paid only from the jobs they finish; the owner never loses money by hiring
	for _, pay in { 1, 7, 45, 333, 10000 } do
		local wage, owner = Economy.splitPay(pay)
		eq(wage + owner, pay, "the split adds up")
		eq(owner >= 0 and wage >= 0, true, "never negative")
	end
	eq(Economy.ownerHourly(0, 30, 100), 0, "no employees, no employee income")
	eq(
		Economy.ownerHourly(1000, 30, 100),
		Economy.ownerHourly(5, 30, 100),
		"capped by the work available: no compounding"
	)
	-- contracts: no deposits, fair bids
	eq(Economy.CONTRACT.deposit, 0, "no deposits")
	eq(Economy.bidValid(100, 100), true, "standard bid")
	eq(Economy.bidValid(50, 100), false, "no undercutting below 80%")
	eq(Economy.bidValid(150, 100), false, "no gouging above 120%")
	-- deferred: operating costs and offline income off; balances private; no cash cap
	eq(Economy.OPERATING_COSTS.enabled, false, "operating costs off")
	for k, v in Economy.OPERATING_COSTS :: any do
		if k ~= "enabled" then
			eq(v, 0, `{k} is zero`)
		end
	end
	eq(Economy.OFFLINE_INCOME.enabled, false, "offline income off")
	eq(Economy.BUSINESS_ACCOUNT.public, false, "business balances private")
	eq((Economy :: any).CASH_CAP, nil, "no cash cap")
	-- banked XP: to the next district's first level, never past it
	eq(Economy.bankedLevelXp(50000, 400), 400, "capped at one level")
	eq(Economy.bankedLevelXp(120, 400), 120, "less is kept as is")
	-- no gameplay in Milestone 10: nothing in the game reads the framework yet
	for _, dir in { "src/server/Services", "src/client/Controllers" } do
		for _, name in fs.readDir(dir) do
			local text = fs.readFile(`{dir}/{name}`)
			eq(text:find("Config.Economy", 1, true), nil, `{name} doesn't use the framework yet`)
		end
	end
end)

-- Phone wallpapers (2026-12-13) -------------------------------------------------
test("wallpapers: 22 free, 22 cash, 27 Robux, unique ids, pictures, thumbnails and products", function()
	eq(#Wallpapers.ofKind("Free"), 22, "free")
	eq(#Wallpapers.ofKind("Cash"), 22, "cash")
	eq(#Wallpapers.ofKind("Robux"), 27, "Robux")
	local ids, images, products = {}, {}, {}
	for _, w in Wallpapers.LIST do
		assert(not ids[w.id], `duplicate id {w.id}`)
		ids[w.id] = true
		assert(w.image:match("^rbxassetid://%d+$"), `{w.id} picture`)
		assert(not images[w.image], `{w.id} shares a picture`)
		images[w.image] = true
		-- a thumbnail of its own, never the full picture (2026-12-18)
		assert(w.thumb:match("^rbxassetid://%d+$"), `{w.id} thumbnail`)
		assert(not images[w.thumb], `{w.id}'s thumbnail is another picture`)
		images[w.thumb] = true
		-- one or more known themes, none twice
		assert(#w.themes >= 1, `{w.id} has a theme`)
		local seen = {}
		for _, theme in w.themes do
			assert(table.find(Wallpapers.THEMES, theme), `{w.id}: unknown theme {theme}`)
			assert(not seen[theme], `{w.id}: {theme} twice`)
			seen[theme] = true
		end
		eq(Wallpapers.get(w.id), w, w.id)
		if w.kind == "Robux" then
			assert(type(w.productId) == "number", `{w.id} has a product`)
			assert(not products[w.productId], `{w.id} shares a product`)
			products[w.productId] = true
			eq(Wallpapers.forProduct(w.productId), w, `{w.id} by product`)
			eq(w.price, 10, `{w.id} costs 10 Robux`) -- Julie's choice, 2026-12-20 (was 5)
		else
			eq(w.productId, nil, `{w.id} has no product`)
			eq(w.price, if w.kind == "Free" then 0 else Wallpapers.CASH_PRICE, `{w.id} price`)
		end
	end
	eq(Wallpapers.get(Wallpapers.DEFAULT).kind, "Free", "the default is free")
	eq(Wallpapers.DEFAULT, "BlueHour", "Julie's pick (2026-12-18)")
	eq(Wallpapers.get("GreenRibbons").kind, "Free", "the old default stays free")
	eq(Wallpapers.forProduct(123), nil, "unknown product")
	eq(Wallpapers.get(5), nil, "not a string")
	eq(Wallpapers.CASH_PRICE, 300, "the user's price")
	eq(Wallpapers.priceText(Wallpapers.get("PaintSplash")), "$300", "cash price text")
	eq(Wallpapers.priceText(Wallpapers.get("ChromeWave")), `{utf8.char(0xE002)} 10`, "Robux price text")
	eq(Wallpapers.priceText(Wallpapers.get("SprayWall")), "Free", "free price text")
end)

test("wallpapers: buying with cash, using, never twice", function()
	local function lookup(id: string)
		return Wallpapers.get(id)
	end
	local data: any = { Cash = 450, Wallpapers = { Current = "", Owned = {}, Receipts = {} } }
	eq(WallpaperSave.current(data, lookup, Wallpapers.DEFAULT), "BlueHour", "the default")
	local splash = Wallpapers.get("PaintSplash")
	eq(WallpaperSave.owns(data, splash), false, "not owned yet")
	-- not owned: can't be used
	local ok, reason = WallpaperSave.select(data, splash)
	eq(ok, false)
	eq(reason, "NotOwned")
	-- free ones are everyone's
	ok = WallpaperSave.select(data, Wallpapers.get("MegaShark"))
	eq(ok, true, "free one used")
	eq(WallpaperSave.current(data, lookup, Wallpapers.DEFAULT), "MegaShark")
	-- free and Robux ones aren't sold for cash
	eq(select(2, WallpaperSave.buy(data, Wallpapers.get("MegaShark"), 1)), "NotForSale", "free")
	eq(select(2, WallpaperSave.buy(data, Wallpapers.get("ChromeWave"), 1)), "NotForSale", "Robux")
	eq(data.Cash, 450, "nothing taken")
	-- buy
	ok = WallpaperSave.buy(data, splash, 42)
	eq(ok, true, "bought")
	eq(data.Cash, 150, "price taken")
	eq(data.Wallpapers.Owned.PaintSplash.price, 300)
	eq(data.Wallpapers.Owned.PaintSplash.currency, "Cash")
	eq(WallpaperSave.current(data, lookup, Wallpapers.DEFAULT), "PaintSplash", "on the phone at once")
	-- never twice
	ok, reason = WallpaperSave.buy(data, splash, 43)
	eq(ok, false)
	eq(reason, "Owned")
	eq(data.Cash, 150, "not charged again")
	-- not enough cash
	ok, reason = WallpaperSave.buy(data, Wallpapers.get("SkatePark"), 44)
	eq(ok, false)
	eq(reason, "Funds")
	eq(data.Cash, 150)
	-- a broken balance is refused
	local broken: any = { Cash = 0 / 0, Wallpapers = { Current = "", Owned = {}, Receipts = {} } }
	eq(select(2, WallpaperSave.buy(broken, splash, 1)), "Funds", "NaN cash")
	-- an unknown saved choice falls back to the default; a save without the field is repaired
	local old: any = { Cash = 0 }
	eq(WallpaperSave.current(old, lookup, Wallpapers.DEFAULT), "BlueHour", "no field")
	old.Wallpapers.Current = "Gone"
	eq(WallpaperSave.current(old, lookup, Wallpapers.DEFAULT), "BlueHour", "unknown id")
	old.Wallpapers.Current = "ChromeWave"
	eq(WallpaperSave.current(old, lookup, Wallpapers.DEFAULT), "BlueHour", "not owned")
	-- a player who picked Green Ribbons keeps it after the default changed (2026-12-18)
	old.Wallpapers.Current = "GreenRibbons"
	eq(WallpaperSave.current(old, lookup, Wallpapers.DEFAULT), "GreenRibbons", "a picked one is kept")
end)

test("wallpapers: the 35 of 2026-12-13 keep their ids, pictures, prices and products", function()
	-- kind, picture id and (Robux) developer product, as shipped; saves and receipts depend on them
	local SHIPPED = {
		GreenRibbons = "Free 89809887403254",
		CleanGreen = "Free 99908746688197",
		CleanTeal = "Free 135697977407002",
		MaplewoodDusk = "Free 131844460095002",
		CityGlow = "Free 75668078497697",
		NeonGamingRoom = "Free 87818883606964",
		MegaShark = "Free 96684514499491",
		BunnyCloud = "Free 84526910932558",
		PuppyPile = "Free 97525351698495",
		SprayWall = "Free 136056095338097",
		PaintSplash = "Cash 135417079744898",
		SkatePark = "Cash 82522660699764",
		BoomboxBurst = "Cash 110643575911646",
		NeonSkyline = "Cash 127563722496298",
		KittenGarden = "Cash 127723571241481",
		PuppyBalloons = "Cash 95707151833355",
		PandaTreats = "Cash 90806019609624",
		DragonStorm = "Cash 105265712554508",
		DirtBikeJump = "Cash 87143939623034",
		Astronaut = "Cash 93810239887501",
		VinylFire = "Robux 83720137408362 3745422413",
		AutobahnBlur = "Robux 84990997498825 3745422553",
		PunkPatch = "Robux 100862300547439 3745422559",
		AmpStack = "Robux 114131130055297 3745422566",
		DripTag = "Robux 117893426212175 3745422571",
		SplashGalaxy = "Robux 125955385355629 3745422743",
		SprayCanBurst = "Robux 77434961446926 3745422747",
		Rooftop = "Robux 73717995128110 3745422752",
		ElectricRiff = "Robux 78909700491440 3745422758",
		MoshColors = "Robux 85562367456620 3745422763",
		TrackDay = "Robux 128205768490407 3745422895",
		EuroNightMarket = "Robux 70888073489544 3745422903",
		ChromeWave = "Robux 104576708725397 3745422909",
		PaintPour = "Robux 134189949109836 3745422917",
		StageLights = "Robux 100467451819229 3745422923",
	}
	local count = 0
	for id, spec in SHIPPED do
		count += 1
		local w = Wallpapers.get(id)
		assert(w, `{id} is still there`)
		local kind, image, product = spec:match("^(%a+) (%d+) ?(%d*)$")
		eq(w.kind, kind, `{id} kind`)
		eq(w.image, `rbxassetid://{image}`, `{id} picture`)
		eq(w.productId, if product ~= "" then tonumber(product) else nil, `{id} product`)
	end
	eq(count, 35, "all 35")
end)

test("wallpapers: themes filter, and unpriced designs stay hidden", function()
	-- THEMES has no repeats
	local seen = {}
	for _, theme in Wallpapers.THEMES do
		assert(not seen[theme], `{theme} twice`)
		seen[theme] = true
	end
	-- no filter: the list as it is
	local all = Wallpapers.LIST
	eq(Wallpapers.withTheme(all, nil), all, "all")
	-- a theme: only its wallpapers, in list order
	local animals = Wallpapers.withTheme(all, "Animals")
	assert(#animals > 0, "some animals")
	local last = 0
	for _, w in animals do
		assert(Wallpapers.hasTheme(w, "Animals"), `{w.id} is an animal`)
		local at = table.find(all, w) :: number
		assert(at > last, "list order")
		last = at
	end
	eq(#Wallpapers.withTheme(all, "Nope"), 0, "unknown theme")
	-- themesIn: only themes with something to show, in THEMES order
	local free = Wallpapers.ofKind("Free")
	local themes = Wallpapers.themesIn(free)
	local at = 0
	for _, theme in themes do
		assert(#Wallpapers.withTheme(free, theme) > 0, `{theme} has a free one`)
		local i = table.find(Wallpapers.THEMES, theme) :: number
		assert(i > at, "THEMES order")
		at = i
	end
	eq(table.find(themes, "Fantasy"), nil, "no free fantasy wallpaper, so no chip")
	eq(#Wallpapers.themesIn({}), 0, "nothing, no themes")
	-- designs not in the shop yet: unique ids that aren't in LIST, two pictures each, never usable
	-- (empty again: the 12 Julie made Robux on 2026-12-18 got their developer products that day)
	eq(#Wallpapers.PENDING, 0, "nothing waits")
	local pictures = {}
	for _, w in Wallpapers.LIST do
		pictures[w.image] = w.id
		pictures[w.thumb] = w.id
	end
	local designIds = {}
	for _, d in Wallpapers.PENDING do
		eq(Wallpapers.get(d.id), nil, `{d.id} is not for sale or use`)
		assert(not designIds[d.id], `duplicate design {d.id}`)
		designIds[d.id] = true
		assert(d.name ~= "" and d.id:match("^%w+$"), `{d.id} name`)
		assert(d.image:match("^rbxassetid://%d+$"), `{d.id} picture`)
		assert(d.thumb:match("^rbxassetid://%d+$") and d.thumb ~= d.image, `{d.id} thumbnail`)
		for _, picture in { d.image, d.thumb } do
			assert(not pictures[picture], `{d.id} shares a picture with {pictures[picture]}`)
			pictures[picture] = d.id
		end
		assert(#d.themes > 0, `{d.id} has a theme`)
		for _, theme in d.themes do
			assert(table.find(Wallpapers.THEMES, theme), `{d.id}: unknown theme {theme}`)
		end
	end
	-- held back (brand logos and a face; a camera brand's stripe) or removed by Julie: never in the
	-- shop and never waiting
	for _, id in { "SneakerCollage", "InstantCamera", "SneakerSplash", "SleepyKitten", "ArtSupplies" } do
		eq(designIds[id], nil, `{id} is not waiting`)
		eq(Wallpapers.get(id), nil, `{id} is not in the shop`)
	end
	-- Julie's prices for the 2026-12-18 batch: 11 free, 12 cash and 12 Robux, all in the shop
	local split = {
		Free = {
			"PastelGarden",
			"MountainTrail",
			"WaveShapes",
			"DesertDunes",
			"BotanicalLeaves",
			"BoldShapes",
			"LakeCabin",
			"RainyCity",
			"MoonlitSea",
			"MistyForest",
			"SeaCliffs",
		},
		Cash = {
			"SkateSunset",
			"SpaceFloat",
			"RedPanda",
			"SunsetCourt",
			"Mixtape",
			"SeaTurtle",
			"DinoValley",
			"PastelRainbow",
			"KoiPond",
			"OceanSunset",
			"MountainDreamer",
			"NightCourt",
		},
	}
	for kind, ids in split do
		for _, id in ids do
			local w = Wallpapers.get(id)
			eq(w and w.kind, kind, `{id} is {kind}`)
		end
	end
	-- the 12 Robux ones and the developer products made for them on 2026-12-18 (receipts depend on them)
	local ROBUX = {
		PixelKingdom = 3747852885,
		MoonlitForest = 3747852887,
		HoverCity = 3747852892,
		CrystalCave = 3747852894,
		NightCarnival = 3747852899,
		NeonHeadphones = 3747852904,
		CyberCity = 3747852990,
		MountainRoad = 3747852996,
		NorthernLights = 3747853005,
		LightTrails = 3747853011,
		CoastCruiser = 3747853021,
		CozyDesk = 3747853026,
	}
	local robuxCount = 0
	for id, product in ROBUX do
		robuxCount += 1
		local w = Wallpapers.get(id)
		eq(w and w.kind, "Robux", `{id} is Robux`)
		eq(w and w.productId, product, `{id} product`)
		eq(Wallpapers.forProduct(product), w, `{id} found by its product`)
	end
	eq(robuxCount, 12, "12 Robux")
	-- 36 before the batch, 35 added: 71 in the shop
	eq(#Wallpapers.LIST, 71, "71 wallpapers in the shop")
end)

test("wallpapers: the same screen, hosted by Shopping › Phone Studio", function()
	-- P12.2: Phone Studio hosts this same screen, so nothing about wallpapers is built twice. The
	-- screen is public, and only its host (ctx.isShowing) says whether it is on view, so updates
	-- redraw it there. Since 2026-12-21 it is not an app of its own (Julie).
	local fs = require("@lune/fs")
	local src = fs.readFile("src/client/Controllers/WallpaperApp.luau")
	eq(src:find("\nWallpaperApp%.render = render\n") ~= nil, true, "the screen is public")
	eq(src:find("WallpaperApp.screens", 1, true), nil, "no app screen of its own")
	eq(src:find("return ctx.isShowing ~= nil and ctx.isShowing() == true", 1, true) ~= nil, true, "the host says")
	eq(src:find('ctx.appId() == "Wallpapers"', 1, true), nil, "never the old app's id")
	local _, uses = src:gsub("showing%(%)", "")
	eq(uses, 4, "showing() defined once and used by show, updates and the first load")
	-- drawn from the host's order on, with its own Back (the list keeps its place)
	eq(src:find("local function render(body: Instance, order: number?)", 1, true) ~= nil, true, "from an order")
	for _, n in { "LayoutOrder = 1,", "filters(body, 2)", "ctx.card(body, 3,", "bigButton(body, 4," } do
		eq(src:find(n, 1, true), nil, `nothing at a fixed order: {n}`)
	end
	-- (P12.2 step 3) "‹ Wallpapers" in the phone's header goes back to the list
	eq(src:find("function WallpaperApp.back(", 1, true) ~= nil, true, "its Back")
	-- the phone: the old id opens Phone Studio's Wallpapers; no app screen; updates redraw the tab
	local phone = fs.readFile("src/client/Controllers/PhoneController.luau")
	local open = phone:match("\nl?o?c?a?l? ?function openApp%(.-\nend\n") or ""
	local locked = open:find("if not Apps.isUnlocked(app, level()) then", 1, true)
	local hosted = open:find("if app.host then\n\t\topenApp(app.host)", 1, true)
	eq(locked ~= nil and hosted ~= nil and locked < hosted, true, "locked first, then the host")
	eq(open:find("ShopApps.showStudio(app.id)", 1, true) ~= nil, true, "at the Wallpapers tab")
	eq(phone:find("Shell.legacy(appId, WallpaperApp", 1, true), nil, "no Wallpapers app screen")
	eq(phone:find("isShowing = ShopApps.showingWallpapers,", 1, true) ~= nil, true, "Phone Studio says")
	-- Shopping: the two tabs, Wallpapers first; each sub-screen's page and Back
	local shop = fs.readFile("src/client/Controllers/ShopApps.luau")
	for _, line in {
		'{ id = "Wallpapers", name = "Wallpapers" },\n\t{ id = "IconPacks", name = "Icon packs" },',
		"WallpaperApp.render(body, order + 1)",
		"IconPackApp.render(body, order + 1)",
		"WallpaperApp.render(body, 2)",
		'if studioTab == "Wallpapers"\n\t\t\t\tthen WallpaperApp.back(true)\n\t\t\t\telse IconPackApp.back(true)',
		'studioTab = "Wallpapers" -- Phone Studio opens on its first tab',
		"function ShopApps.showStudio(tab: string)",
		'and studioTab == "Wallpapers"',
		'and studioTab == "IconPacks"',
		-- (T&L's review) the Wallpapers tab opens at the Wallpapers id's own level, whatever Shopping's
		"if not app or Apps.isUnlocked(app, ctx.level()) then",
		"local tabs = openTabs()",
		"Visible = #tabs > 1,",
		"openTabs() -- (the tab on view is an open one)",
	} do
		eq(shop:find(line, 1, true) ~= nil, true, `ShopApps: {line}`)
	end
	eq(shop:find('ctx.openApp("Wallpapers")', 1, true), nil, "no link out to the old app")
end)

test("wallpapers: a Robux receipt grants once", function()
	local data: any = { Cash = 0, Wallpapers = { Current = "", Owned = {}, Receipts = {} } }
	local chrome = Wallpapers.get("ChromeWave") :: any
	eq(WallpaperSave.grant(data, chrome, "p1", 10), true, "granted")
	eq(data.Wallpapers.Owned.ChromeWave.currency, "Robux")
	eq(data.Wallpapers.Current, "ChromeWave", "on the phone")
	eq(WallpaperSave.receiptSeen(data, "p1"), true)
	eq(WallpaperSave.grant(data, chrome, "p1", 11), false, "the same receipt again")
	eq(data.Wallpapers.Owned.ChromeWave.boughtAt, 10, "kept as it was")
	eq(data.Cash, 0, "no cash involved")
	-- the receipt list is capped, oldest dropped
	for i = 1, WallpaperSave.MAX_RECEIPTS + 5 do
		WallpaperSave.grant(data, chrome, `q{i}`, 12)
	end
	eq(#data.Wallpapers.Receipts, WallpaperSave.MAX_RECEIPTS, "capped")
	eq(WallpaperSave.receiptSeen(data, `q{WallpaperSave.MAX_RECEIPTS + 5}`), true, "newest kept")
end)

test("the save template has wallpapers", function()
	local text = fs.readFile("src/server/Data/Template.luau")
	assert(text:find('Wallpapers = { Current = "", Owned = {}, Receipts = {} }', 1, true), "template field")
	-- only WallpaperService sets ProcessReceipt
	for _, dir in { "src/server/Services", "src/client/Controllers" } do
		for _, name in fs.readDir(dir) do
			local body = fs.readFile(`{dir}/{name}`)
			if body:find("ProcessReceipt =", 1, true) then
				eq(name, "WallpaperService.luau", "one ProcessReceipt")
			end
		end
	end
end)

-- Icon packs (2026-12-20, Julie's decision 9) ---------------------------------------------

local IconPacks = require("../src/shared/Config/IconPacks")
local PackV5Start = require("../src/server/Data/V5Start")
local PackSave = WallpaperSave.forTable("IconPacks", { useOnBuy = false })

local function packLookup(id: string)
	return IconPacks.get(id)
end

test("icon packs: Standard and Julie's 23 packs, their prices, and the 253 uploaded icons", function()
	eq(#IconPacks.LIST, 24, "Standard and 23 packs")
	local standard = IconPacks.LIST[1]
	eq(standard.id == IconPacks.DEFAULT and standard.kind == "Free" and standard.price == 0, true, "Standard first, free")
	-- Julie's prices (2026-12-20: 13 packs, then 10 more); Rose Gold Society was Champagne Society
	local PRICES = {
		SugarPop = "Free 0",
		RetroRemix = "Free 0",
		WildTerrain = "Free 0",
		ComicRush = "Free 0",
		MatchaMood = "Free 0",
		CoastalEscape = "Cash 300",
		BotanicalBliss = "Cash 300",
		SunsetBoulevard = "Cash 300",
		StreetEdition = "Cash 400",
		ArcticFrost = "Cash 400",
		PixelOverdrive = "Cash 500",
		HeavyDuty = "Cash 500",
		Blueprint = "Cash 500",
		TurboX = "Cash 750",
		NeonNights = "Robux 10",
		CosmicDreams = "Robux 10",
		MidnightCarbon = "Robux 10",
		HoloWave = "Robux 10",
		MoonlightClub = "Robux 10",
		RoseGoldSociety = "Robux 15",
		HeritageClub = "Robux 15",
		RoyalPrestige = "Robux 20",
		EmeraldEmpire = "Robux 20",
	}
	local seen = {}
	for i = 2, #IconPacks.LIST do
		local p = IconPacks.LIST[i]
		eq(`{p.kind} {p.price}`, PRICES[p.id], `{p.id}'s price`)
		seen[p.id] = true
		local count = 0
		for app, image in p.icons do
			count += 1
			eq(table.find(IconPacks.APPS, app) ~= nil, true, `{p.id}: {app} is one of the 11`)
			eq(image:match("^rbxassetid://%d+$") ~= nil, true, `{p.id}: {app}'s picture`)
		end
		eq(count, 11, `{p.id}: 11 icons`)
		eq(p.name:find("Champagne", 1, true), nil, `{p.id}: Julie's rename`)
	end
	for id in PRICES do
		eq(seen[id], true, `{id} listed`)
	end
	eq(IconPacks.get("RoseGoldSociety").name, "Rose Gold Society", "the new name")
	eq(IconPacks.get("ChampagneSociety"), nil, "the old id never shipped")
	for _, app in IconPacks.APPS do
		eq(Apps.get(app) ~= nil, true, `{app} is an app`)
	end
	eq(#IconPacks.ofKind("Free"), 6, "Standard and five free packs")
	eq(#IconPacks.ofKind("Cash"), 9, "nine for game cash")
	eq(#IconPacks.ofKind("Robux"), 9, "nine for Robux")
	-- the list runs Free, then cash, then Robux, each cheapest first (the shop's order)
	local RANK = { Free = 0, Cash = 1, Robux = 2 }
	for i = 2, #IconPacks.LIST do
		local a, b = IconPacks.LIST[i - 1], IconPacks.LIST[i]
		eq(RANK[a.kind] < RANK[b.kind] or (a.kind == b.kind and a.price <= b.price), true, `{a.id} before {b.id}`)
	end
	eq(IconPacks.get(5), nil, "not a string")
	eq(IconPacks.get("Nope"), nil, "unknown")
	eq(IconPacks.priceText(IconPacks.get("SugarPop")), "Free")
	eq(IconPacks.priceText(IconPacks.get("TurboX")), "$750")
	eq(IconPacks.priceText(IconPacks.get("RoseGoldSociety")), `{utf8.char(0xE002)} 15`, "the Robux icon")
	-- every id is the one uploaded and recorded in docs/gameplay/ICON_PACKS.md (slots 12a and 12q)
	local doc = fs.readFile("docs/gameplay/ICON_PACKS.md")
	local DOC_APPS = {
		["Grind Line"] = "GrindLine",
		Wallet = "Bank",
		Maps = "Maps",
		Contacts = "Contacts",
		Shopping = "Shopping",
		Inventory = "Inventory",
		Home = "Home",
		Community = "Community",
		Messages = "Messages",
		Garage = "Garage",
		Skills = "Skills",
	}
	local all, checked = {}, 0
	for id, rest in doc:gmatch("\n%- %*%*[^*]+%*%* %(`(%w+)`[^)]*%): ([^\n]+)") do
		local p = IconPacks.get(id) :: any
		eq(p ~= nil, true, `{id} from the doc`)
		for name, n in rest:gmatch("([%a ]+) (%d+)") do
			name = name:gsub("^%s+", "")
			eq(p.icons[DOC_APPS[name]], `rbxassetid://{n}`, `{id}: {name}`)
			eq(all[n], nil, `{n} used once`)
			all[n] = true
			checked += 1
		end
	end
	eq(checked, 253, "all 253 checked against the doc")
	-- the one lookup the phone uses: the pack's own, else Standard's, else nil (built-in)
	eq(IconPacks.icon("NeonNights", "Garage"), IconPacks.get("NeonNights").icons.Garage, "the pack's own")
	eq(IconPacks.icon("NeonNights", "Wallpapers"), standard.icons.Wallpapers, "an app the pack lacks: Standard's")
	eq(IconPacks.icon("Gone", "Maps"), standard.icons.Maps, "an unknown pack: Standard")
	eq(IconPacks.icon(nil, "Maps"), standard.icons.Maps, "none: Standard")
	-- products: none made yet; a pack's product is never a wallpaper's
	for _, p in IconPacks.LIST do
		if p.kind ~= "Robux" then
			eq(p.productId, nil, `{p.id}: only Robux packs have products`)
		elseif p.productId then
			eq(Wallpapers.forProduct(p.productId), nil, `{p.id}'s product isn't a wallpaper's`)
			eq(IconPacks.forProduct(p.productId), p, `{p.id} by product`)
		end
	end
	for _, w in Wallpapers.LIST do
		if w.productId then
			eq(IconPacks.forProduct(w.productId), nil, `{w.id}'s product isn't a pack's`)
		end
	end
	eq(IconPacks.forProduct("123"), nil, "not a number")
end)

test("icon packs: bought with cash, used, never twice, and never put on by buying", function()
	local data: any = { Cash = 299 }
	eq(PackSave.current(data, packLookup, IconPacks.DEFAULT), "Standard", "no table: Standard")
	eq(type(data.IconPacks), "table", "the table is made")
	eq(data.Wallpapers, nil, "the wallpapers' table isn't touched")
	eq((PackSave.select(data, IconPacks.get("SugarPop"))), true, "a free pack, any time")
	eq(PackSave.current(data, packLookup, IconPacks.DEFAULT), "SugarPop")
	local coastal = IconPacks.get("CoastalEscape")
	eq(PackSave.owns(data, coastal), false, "not owned yet")
	eq(select(2, PackSave.select(data, coastal)), "NotOwned", "can't use it before buying")
	eq(select(2, PackSave.buy(data, coastal, 1)), "Funds", "$1 short")
	eq(data.Cash, 299, "nothing taken")
	data.Cash = 1000
	eq((PackSave.buy(data, coastal, 42)), true, "bought")
	eq(data.Cash, 700, "$300 taken")
	local entry = data.IconPacks.Owned.CoastalEscape
	eq(entry.boughtAt == 42 and entry.price == 300 and entry.currency == "Cash", true, "recorded")
	eq(PackSave.current(data, packLookup, IconPacks.DEFAULT), "SugarPop", "not put on: the player taps Use")
	eq(select(2, PackSave.buy(data, coastal, 43)), "Owned", "never twice")
	eq(data.Cash, 700, "nothing taken the second time")
	eq(select(2, PackSave.buy(data, IconPacks.get("WildTerrain"), 1)), "NotForSale", "free")
	eq(select(2, PackSave.buy(data, IconPacks.get("NeonNights"), 1)), "NotForSale", "Robux: through Roblox only")
	eq(select(2, PackSave.buy(data, nil, 1)), "Unknown")
	eq((PackSave.select(data, coastal)), true, "Use")
	eq(PackSave.current(data, packLookup, IconPacks.DEFAULT), "CoastalEscape")
	eq((PackSave.select(data, IconPacks.get("Standard"))), true, "back to Standard, free")
	eq(PackSave.owns(data, coastal), true, "and still owned")
	eq(data.IconPacks.Owned.SugarPop, nil, "free packs are never listed")
	eq(data.Wallpapers, nil, "still no wallpapers' table")
	-- a wallpaper purchase never touches the packs
	local both: any = { Cash = 1000, IconPacks = { Current = "SugarPop", Owned = {}, Receipts = {} } }
	WallpaperSave.buy(both, Wallpapers.get("PaintSplash"), 1)
	eq(both.IconPacks.Current == "SugarPop" and next(both.IconPacks.Owned) == nil, true, "packs untouched")
	-- broken or old values are repaired, and fall back to Standard
	local broken: any = { Cash = 0 / 0, IconPacks = "x" }
	eq(PackSave.current(broken, packLookup, IconPacks.DEFAULT), "Standard", "a broken table")
	eq(type(broken.IconPacks.Owned) == "table" and type(broken.IconPacks.Receipts) == "table", true, "rebuilt")
	eq(select(2, PackSave.buy(broken, coastal, 1)), "Funds", "NaN cash is refused")
	broken.IconPacks = { Current = 7, Owned = 5, Receipts = "y" }
	eq(PackSave.current(broken, packLookup, IconPacks.DEFAULT), "Standard", "broken fields")
	eq(broken.IconPacks.Current == "" and type(broken.IconPacks.Owned) == "table", true, "repaired")
	broken.IconPacks.Current = "ChampagneSociety"
	eq(PackSave.current(broken, packLookup, IconPacks.DEFAULT), "Standard", "an unknown pack")
	broken.IconPacks.Current = "TurboX"
	eq(PackSave.current(broken, packLookup, IconPacks.DEFAULT), "Standard", "a pack not owned")
end)

test("icon packs: a Robux receipt grants once, is capped, and is kept apart from the wallpapers'", function()
	local data: any = { Cash = 0 }
	local rose = IconPacks.get("RoseGoldSociety") :: any
	eq(PackSave.grant(data, rose, "p1", 10), true, "granted")
	local entry = data.IconPacks.Owned.RoseGoldSociety
	eq(entry.currency == "Robux" and entry.price == 15 and entry.boughtAt == 10, true, "recorded")
	eq(data.IconPacks.Current, "", "not put on by itself")
	eq(PackSave.receiptSeen(data, "p1"), true)
	eq(PackSave.grant(data, rose, "p1", 11), false, "the same receipt again: never twice")
	eq(PackSave.grant(data, rose, "p2", 12), true, "another receipt for a pack already owned is recorded")
	eq(data.IconPacks.Owned.RoseGoldSociety.boughtAt, 10, "and the first entry kept")
	eq(PackSave.grant(data, IconPacks.get("SugarPop") :: any, "p3", 13), true, "a free pack's receipt is recorded")
	eq(data.IconPacks.Owned.SugarPop, nil, "but a free pack is never listed")
	eq(data.Cash, 0, "no cash involved")
	eq(WallpaperSave.receiptSeen(data, "p1"), false, "the wallpapers' receipts are their own")
	eq(type(data.Wallpapers), "table", "(reading made the wallpapers' table)")
	WallpaperSave.grant(data, Wallpapers.get("ChromeWave") :: any, "w1", 14)
	eq(PackSave.receiptSeen(data, "w1"), false, "and the packs' theirs")
	for i = 1, PackSave.MAX_RECEIPTS + 5 do
		PackSave.grant(data, rose, `q{i}`, 15)
	end
	eq(#data.IconPacks.Receipts, PackSave.MAX_RECEIPTS, "capped at 100")
	eq(PackSave.receiptSeen(data, "p1"), false, "oldest out first")
	eq(PackSave.receiptSeen(data, `q{PackSave.MAX_RECEIPTS + 5}`), true, "newest kept")
	eq(PackSave.MAX_RECEIPTS, 100)
	eq(PackSave.TABLE == "IconPacks" and WallpaperSave.TABLE == "Wallpapers", true, "each its own table")
end)

-- ProfileStore 1.0.3's own ReconcileTable (ServerPackages isn't in git), which PlayerDataService's
-- profile:Reconcile() runs on every save as it loads.
local function reconcile(target: any, template: any)
	for k, v in template do
		if type(k) == "string" then
			if target[k] == nil then
				target[k] = if type(v) == "table" then PackV5Start.deepCopy(v) else v
			elseif type(target[k]) == "table" and type(v) == "table" then
				reconcile(target[k], v)
			end
		end
	end
end


test("icon packs: the save field — the template, older saves, test saves and the version 5 rehearsal", function()
	local V5Start = PackV5Start
	local TesterStart = require("../src/server/Data/TesterStart")
	local text = fs.readFile("src/server/Data/Template.luau")
	eq(text:find('IconPacks = { Current = "", Owned = {}, Receipts = {} },', 1, true) ~= nil, true, "the template's field")
	local Template = require("@lune/luau").load(text, {
		debugName = "Template",
		environment = {
			script = { Parent = { Migrations = Migrations } },
			require = function(m)
				return m
			end,
		},
	})()
	eq(Template.DataVersion, 6, "no DataVersion change")
	eq(Template.IconPacks.Current == "" and next(Template.IconPacks.Owned) == nil and next(Template.IconPacks.Receipts) == nil, true, "empty")
	-- a version 6 save from before (no IconPacks): Reconcile adds the table and changes nothing else
	local old: any = V5Start.deepCopy(Template)
	old.IconPacks = nil
	old.Cash, old.TotalXP, old.Stars = 4321, 3000, 20
	old.Wallpapers = { Current = "PaintSplash", Owned = { PaintSplash = { boughtAt = 5, price = 300, currency = "Cash" } }, Receipts = { "w9" } }
	local before = V5Start.deepCopy(old)
	reconcile(old, Template)
	eq(table.concat(V5Start.differences(before, old), " | "), "IconPacks: nil -> {…}", "only the new table")
	eq(old.IconPacks.Current, "", "Standard")
	eq(old.Wallpapers.Current == "PaintSplash" and old.Wallpapers.Receipts[1] == "w9", true, "the wallpapers kept")
	eq(PackSave.current(old, packLookup, IconPacks.DEFAULT), "Standard")
	eq(old.IconPacks ~= Template.IconPacks and old.IconPacks.Owned ~= Template.IconPacks.Owned, true, "nothing shared with the template")
	-- a save that has packs keeps them
	old.IconPacks.Owned.TurboX = { boughtAt = 7, price = 750, currency = "Cash" }
	old.IconPacks.Current = "TurboX"
	reconcile(old, Template)
	eq(old.IconPacks.Current == "TurboX" and old.IconPacks.Owned.TurboX.price == 750, true, "kept as it was")
	eq(next(Template.IconPacks.Owned), nil, "the template is never changed")
	-- a new test save starts from the template, so it has the table
	local save: any = { Cash = 1 }
	local c = { mode = "Test", level = 11, startId = 3 }
	TesterStart.fill(save, c, { template = Template, xpToNext = Levels.XP_TO_NEXT, npcs = NPCs, slots = {} }, 1000)
	eq(type(save.IconPacks) == "table" and save.IconPacks.Current == "", true, "a fresh test save has it")
	-- the version 5 rehearsal: a version 5 save never had it; Reconcile's line is expected
	local v5: any = {}
	V5Start.fill(v5, V5Start.parse("xp=4000") :: any, { template = Template, slots = {} }, 1000000)
	eq(v5.IconPacks, nil, "a version 5 save has no IconPacks")
	local v5Before = V5Start.deepCopy(v5)
	eq((Migrations.run(v5)), true, "updated")
	reconcile(v5, Template)
	local lines = V5Start.differences(v5Before, v5)
	eq(
		table.concat(lines, " | "),
		`CurveCreditXP: nil -> 880 | DataVersion: 5 -> 6 | IconPacks: nil -> \{…\} | UnleveledXP: nil -> {4000 - Migrations.LEVEL_11_STARTS_AT}`,
		"the four expected lines (the curve move's credit, 2026-12-20)"
	)
	local pds = fs.readFile("src/server/Services/PlayerDataService.luau")
	eq(pds:find('or line:match("^IconPacks:")', 1, true) ~= nil, true, "PlayerDataService counts it as expected")
	eq(pds:find('or line:match("^CurveCreditXP:")', 1, true) ~= nil, true, "the credit too")
	eq(pds:find("profile:Reconcile()", 1, true) ~= nil, true, "every save is reconciled as it loads")
end)

test("icon packs: the shared receipt handler, the service, and no Player attributes", function()
	local ws = fs.readFile("src/server/Services/WallpaperService.luau")
	local sale = ws:match("local function saleFor%(productId: unknown%): Sale%?(.-)\nend\n") or ""
	local wAt = sale:find("Wallpapers.forProduct(productId)", 1, true)
	local pAt = sale:find("IconPacks.forProduct(productId)", 1, true)
	eq(wAt ~= nil and pAt ~= nil and wAt < pAt, true, "a wallpaper first, then a pack")
	eq(sale:find("saver = IconPackService.SAVE", 1, true) ~= nil, true, "a pack's grant uses the packs' table")
	local handler = ws:match("local function processReceipt%(receipt%): Enum.ProductPurchaseDecision(.-)\nend\n") or ""
	eq(handler:find("warn(`[WallpaperService] a receipt for an unknown product", 1, true) ~= nil, true, "unknown: as before")
	eq(handler:find("granted = saver.grant(data, item, purchaseId, os.time())", 1, true) ~= nil, true, "each grant in its own update")
	eq(handler:find("local s = savedData[saver.TABLE]", 1, true) ~= nil, true, "confirmed against its own table's Receipts")
	-- the service: the checks, the payment, ownership and the Wallet entry in one update
	local svc = fs.readFile("src/server/Services/IconPackService.luau")
	local buy = svc:match("function IconPackService.buy%(player: Player, id: unknown%): Result(.-)\nend\n") or ""
	local upd = buy:find("PlayerDataService.update(player, function(d)", 1, true)
	local paid = buy:find("PackSave.buy(d, p, os.time())", 1, true)
	local logged = buy:find("EconomyService.logTransaction(", 1, true)
	local closed = buy:find("\tend)\n", upd or 1, true)
	eq(upd ~= nil and paid ~= nil and logged ~= nil and closed ~= nil, true, "found")
	eq(upd < paid and paid < logged and logged < closed, true, "all in one update")
	eq(buy:find('return { ok = false, message = "This icon pack is coming soon" }', 1, true) ~= nil, true, "no product yet: no prompt")
	-- (Julie, 2026-12-20) Robux packs stay off sale until she approves purchase testing: no
	-- purchase window can open, whatever products exist
	eq(IconPacks.ROBUX_ON_SALE, false, "Robux packs are off sale")
	local gate = buy:find("if not productId or not IconPacks.ROBUX_ON_SALE then", 1, true)
	local prompt = buy:find("MarketplaceService:PromptProductPurchase(player, productId)", 1, true)
	eq(gate ~= nil and prompt ~= nil and gate < prompt, true, "the off-sale check comes before the only prompt")
	local _, prompts = svc:gsub("PromptProductPurchase", "")
	eq(prompts, 1, "one prompt in the service")
	eq(svc:find('WallpaperSave.forTable("IconPacks", { useOnBuy = false })', 1, true) ~= nil, true, "the wallpapers' rules")
	-- nothing as Player attributes (Roblox: 1,024 bytes per instance, 50 characters a string)
	for _, path in { "src/server/Services/IconPackService.luau", "src/shared/Config/IconPacks.luau", "src/server/Data/WallpaperSave.luau" } do
		eq(fs.readFile(path):find("SetAttribute", 1, true), nil, `{path} writes no attributes`)
	end
	-- started, with its three remotes
	local init = fs.readFile("src/server/init.server.luau")
	eq(init:find('\t"IconPackService",', 1, true) ~= nil, true, "the service starts")
	local net = fs.readFile("src/shared/Net.luau")
	for _, remote in { 'IconPackAction = "RemoteFunction"', 'IconPackUpdate = "RemoteEvent"', 'GetIconPacks = "RemoteFunction"' } do
		eq(net:find(remote, 1, true) ~= nil, true, remote)
	end
	-- QA's made-up receipts: pack=<id>, and G2d's product is neither a wallpaper nor a pack
	local StudioReceipt = require("../src/server/Data/StudioReceipt")
	local s = StudioReceipt.parse("id=k1 pack=NeonNights") :: any
	eq(s.id == "k1" and s.pack == "NeonNights", true, "pack=")
	eq(StudioReceipt.parse("pack=NeonNights product=1"), nil, "one of them")
	eq(StudioReceipt.parse("wallpaper=VinylFire pack=NeonNights"), nil, "one of them, again")
	local dev = fs.readFile("src/server/Services/DevService.luau")
	eq(dev:find('name = spec.product, "neither a wallpaper nor an icon pack"', 1, true) ~= nil, true, "G2d's name")
	eq(dev:find("IconPackService.SAVE.receiptSeen(data, id)", 1, true) ~= nil, true, "a pack's receipt is checked on leaving too")
end)

-- Shopping › Phone Studio › Icon packs (Julie, 2026-12-20: "you can add the icon packs to the
-- shopping page"): what each pack shows, and the phone's icons with the pack in use ------------
test("phone studio: each icon pack's tag, status and button, from the server's view", function()
	local PackView = require("../src/client/Phone/PackView")
	local v = PackView.new(IconPacks)
	local R = utf8.char(0xE002)
	local std, sugar, coastal, neon = IconPacks.get("Standard"), IconPacks.get("SugarPop"), IconPacks.get("CoastalEscape"), IconPacks.get("NeonNights")
	assert(std and sugar and coastal and neon, "the packs")
	-- a new player: Standard in use, the free packs free, cash packs for sale, Robux coming soon
	eq(v.current, "Standard", "Standard to start")
	eq(v:state(std), "InUse")
	eq(v:tag(std), "In use")
	eq(select(1, v:button(std)), "In use")
	eq(select(2, v:button(std)), nil, "nothing to tap")
	eq(v:state(sugar), "Free")
	eq(v:status(sugar), "Free for everyone")
	local label, action = v:button(sugar)
	eq(`{label}|{action}`, "Use this icon pack|Use", "a free pack: Use")
	eq(v:state(coastal), "Buy")
	eq(v:tag(coastal), "$300", "the cash price")
	eq(v:status(coastal), "$300 from your Wallet · buy once, keep it")
	label, action = v:button(coastal)
	eq(`{label}|{action}`, "Buy for $300|Buy", "a cash pack: Buy")
	eq(v:state(neon), "Soon")
	eq(v:tag(neon), `{R} 10`, "the Robux price with the Robux icon")
	eq(v:status(neon), `{R} 10 through Roblox · coming soon`)
	label, action = v:button(neon)
	eq(`{label}|{tostring(action)}`, "Coming soon|nil", "no Buy for a Robux pack")
	-- the server's view: an owned cash pack in use
	eq(v:setView({ current = "CoastalEscape", owned = { CoastalEscape = true, Nope = true, SugarPop = "yes" } }), true)
	eq(v:state(coastal), "InUse")
	eq(v.owned.Nope, nil, "an unknown pack is dropped")
	eq(v.owned.SugarPop, nil, "only true counts")
	eq(v:state(std), "Free", "Standard: free, to go back to")
	eq(select(2, v:button(std)), "Use", "Use on Standard goes back")
	v:setView({ current = "TurboX", owned = { CoastalEscape = true } })
	eq(v:state(coastal), "Owned", "bought, not in use")
	eq(v:tag(coastal), "Owned")
	eq(select(2, v:button(coastal)), "Use")
	eq(v.current, "TurboX", "the server's word on what's in use")
	v:setView({ current = "Gone" })
	eq(v.current, "Standard", "an unknown pack in use counts as Standard")
	eq(v:setView("nope"), false, "not a view")
	-- Robux packs stay coming soon while off sale, even with a product, and while there's none
	local saved = IconPacks.ROBUX_ON_SALE
	IconPacks.ROBUX_ON_SALE = true
	eq(v:state(neon), "Soon", "on sale but no product yet")
	local withProduct = table.clone(neon) :: any
	withProduct.productId = 123
	eq(v:state(withProduct), "Buy", "on sale with a product: Buy")
	eq(select(1, v:button(withProduct)), `Buy for {R} 10`)
	IconPacks.ROBUX_ON_SALE = false
	eq(v:state(withProduct), "Soon", "off sale: coming soon, product or not")
	IconPacks.ROBUX_ON_SALE = saved
	-- how many the player can use
	v:setView({ current = "Standard", owned = { CoastalEscape = true } })
	local have, total = v:count()
	eq(have, #IconPacks.ofKind("Free") + 1, "the free ones and the bought one")
	eq(total, #IconPacks.LIST)
	-- pictures: Roblox's smaller copy of each uploaded picture, Standard's too (P12.2 step 2)
	local n = sugar.icons.GrindLine:match("%d+")
	eq(v:picture("SugarPop", "GrindLine", PackView.SMALL), `rbxthumb://type=Asset&id={n}&w=150&h=150`)
	eq((PackView :: any).LARGE, nil, "one size everywhere: each icon fetched once (Julie, 2026-12-21)")
	local standard = IconPacks.get("Standard").icons.GrindLine:match("%d+")
	eq(v:picture("Standard", "GrindLine", PackView.SMALL), `rbxthumb://type=Asset&id={standard}&w=150&h=150`)
	eq(v:picture("SugarPop", "NotAnApp", PackView.SMALL), nil, "an app the pack has no icon for")
	eq(v:image("GrindLine"), v:picture("Standard", "GrindLine", PackView.SMALL), "Standard in use: its own pictures")
	eq(v:image("NotAnApp"), nil, "an app with no picture: the built-in icon")
	v:setView({ current = "SugarPop" })
	eq(v:image("Bank"), PackView.picture(v, "SugarPop", "Bank", PackView.SMALL), "the pack in use draws the icons")
	for _, app in PackView.ROW_APPS do
		eq(table.find(IconPacks.APPS, app) ~= nil, true, `{app} is one of a pack's 11`)
	end
	-- the background fetch (Julie, 2026-12-21: the packs took a while to load): the pack in use first,
	-- then each pack's row in the list's order, then the rest of each pack's page; each picture once
	local kinds = { "Free", "Cash", "Robux" }
	local q = v:preloadList(kinds)
	local all, rows = {}, 0
	for _, p in IconPacks.LIST do
		for _, app in IconPacks.APPS do
			local image = v:picture(p.id, app, PackView.SMALL)
			if image then
				all[image] = true
			end
		end
	end
	local wanted = 0
	for _ in all do
		wanted += 1
	end
	local seen = {}
	for _, image in q do
		eq(seen[image], nil, "each picture once")
		seen[image] = true
		eq(all[image], true, "only pack pictures")
	end
	eq(#q, wanted, "every pack picture")
	for i, app in IconPacks.APPS do
		eq(q[i], v:picture("SugarPop", app, PackView.SMALL), `the pack in use first: {app}`)
	end
	local firstOther
	for _, kind in kinds do
		for _, p in IconPacks.ofKind(kind :: any) do
			if p.id ~= "SugarPop" and v:picture(p.id, "GrindLine", PackView.SMALL) then
				firstOther = firstOther or p
			end
		end
	end
	eq(q[#IconPacks.APPS + 1], v:picture(firstOther.id, PackView.ROW_APPS[1], PackView.SMALL), "then the list's rows")
	for _, p in IconPacks.LIST do
		local row = v:picture(p.id, PackView.ROW_APPS[1], PackView.SMALL)
		local page = v:picture(p.id, "Skills", PackView.SMALL)
		if p.id ~= "SugarPop" and row and page then
			rows += 1
			eq(table.find(q, row) < table.find(q, page), true, `{p.id}: its row before its page`)
		end
	end
	eq(rows > 20, true, "the other packs' rows")
	v:setView({ current = "Standard" })
	eq(#v:preloadList(kinds), wanted, "Standard in use: the same pictures")
end)

test("phone studio: in Shopping, its Back, the phone's icons, and nothing bought on the client", function()
	local shop = fs.readFile("src/client/Controllers/ShopApps.luau")
	local app = fs.readFile("src/client/Controllers/IconPackApp.luau")
	local phone = fs.readFile("src/client/Controllers/PhoneController.luau")
	local view = fs.readFile("src/client/Phone/PackView.luau")
	-- Shopping's Phone Studio category: after the others, the wallpapers and the icon packs
	for _, line in {
		'local PHONE_STUDIO = "PhoneStudio"',
		"id = PHONE_STUDIO,\n\t\tname = \"Phone Studio\",", -- (its block, after the others)
		"IconPackApp.render(body, order + 1)",
		"IconPackApp.back(true)",
		"IconPackApp.init({",
	} do
		eq(shop:find(line, 1, true) ~= nil, true, `ShopApps: {line}`)
	end
	eq(shop:find("PhoneStudio", 1, true) ~= nil and fs.readFile("src/shared/Config/Items.luau"):find("PhoneStudio", 1, true) == nil, true, "not one of Config/Items' categories")
	-- the client only asks: Use or Buy through IconPackAction; never a purchase window of its own
	eq(app:find('Net.func("IconPackAction"):InvokeServer(action, p.id)', 1, true) ~= nil, true, "asks the server")
	-- (Julie, 2026-12-21: the packs took a while to load) fetched in the background after the packs
	-- arrive, a few at a time, in the list's order; an icon on its way shows a soft tile
	for _, line in {
		"local queue = view:preloadList(kinds)",
		"ContentProvider:PreloadAsync(batch)",
		"preload() -- (after the pack in use is known: its icons come first)",
		"then PLACEHOLDER",
		"picture.BackgroundTransparency = if picture.IsLoaded then 1 else 0",
		"image.BackgroundTransparency = 1",
	} do
		eq(app:find(line, 1, true) ~= nil, true, `IconPackApp: {line}`)
	end
	eq(app:find("PackView.LARGE", 1, true), nil, "one picture size")
	local wait = tonumber(app:match("local PRELOAD_AFTER = (%d+)"))
	local batch = tonumber(app:match("local PRELOAD_BATCH = (%d+)"))
	eq(wait ~= nil and wait >= 5, true, "after the world has loaded")
	eq(batch ~= nil and batch >= 1 and batch <= 11, true, "a few at a time")
	for _, src in { app, view, shop } do
		eq(src:find("PromptProductPurchase", 1, true), nil, "no purchase window on the client")
		eq(src:find("MarketplaceService", 1, true), nil, "no MarketplaceService on the client")
	end
	eq(app:find("R$", 1, true), nil, "the Robux icon, never R$")
	-- every pack, in the three sections; Standard is the first free one
	eq(IconPacks.LIST[1].id, "Standard", "Standard first")
	for _, kind in { '{ kind = "Free", title = "Free" }', '{ kind = "Cash", title = "Buy with cash" }', '{ kind = "Robux", title = "Robux" }' } do
		eq(app:find(kind, 1, true) ~= nil, true, `the section {kind}`)
	end
	-- the phone: the pack in use draws the apps' icons (Phone/HomeScreen dims a locked one) and the header
	eq(phone:find("image = IconPackApp.image(app.id),", 1, true) ~= nil, true, "the home screen's icons")
	eq(phone:find("packPicture(ui.appIcon, IconPackApp.image(app.id), 9)", 1, true) ~= nil, true, "the header too")
	eq(phone:find("IconPackApp.onChange(function()\n\t\trefreshHome()", 1, true) ~= nil, true, "redrawn when the pack changes")
	-- phone files: no district names or level numbers typed in (Department 12's rule)
	for _, src in { app, view } do
		for _, word in { "Maplewood", "Westbridge", "Cedarbrook", "Level 1", "Level 2" } do
			eq(src:find(word, 1, true), nil, `no "{word}"`)
		end
	end
	-- the phone writes no Player attributes
	for _, src in { app, view } do
		eq(src:find("SetAttribute", 1, true), nil, "no attributes")
	end
end)

-- Performance pass (2026-12-14) ----------------------------------------------------

test("the route guide leaves nothing on the player, and has no solid line", function()
	local nav = fs.readFile("src/client/Controllers/NavigationController.luau")
	local clear = nav:match("local function clearGuide%(%)(.-)\nend") or ""
	-- (2026-12-24) there is no beam any more, so nothing of the guide's is on the player
	assert(clear:find("guide.folder:Destroy()", 1, true), "clearGuide takes the whole guide away")
	eq(nav:find('Instance.new("Beam")', 1, true), nil, "never a solid line")
	eq(nav:find('Instance.new("Attachment")', 1, true), nil, "nothing left on the player")
	assert(nav:find("REPLAN_TRAVELLED", 1, true), "the route is planned again after riding a long way")
end)

test("prop meshes come from the saved cache first", function()
	local props = fs.readFile("src/server/Services/PropService.luau")
	local cacheAt = props:find('FindFirstChild("PropMeshCache")', 1, true)
	local loadAt = props:find("CreateMeshPartAsync", 1, true)
	assert(cacheAt and loadAt and cacheAt < loadAt, "the saved cache is checked before loading a mesh")
	-- the furniture a player sees still comes only from their own home (unchanged)
	local home = fs.readFile("src/server/Services/HomeService.luau")
	assert(home:find("Inventory.owns(data, item)", 1, true), "placing furniture still checks ownership")
end)

test("streaming: trees and far dogs come back", function()
	local trees = fs.readFile("src/client/Controllers/Trees.luau")
	assert(trees:find('d.Name == "TrunkCollider"', 1, true), "trees without attributes are picked up again")
	local dogs = fs.readFile("src/client/Controllers/DogController.luau")
	assert(dogs:find("if watched[character] then", 1, true), "a character is watched once")
	assert(dogs:find("FAR = 300", 1, true), "far dogs aren't animated")
end)

test("the town generator keeps the 15% tree-line thinning", function()
	local map = fs.readFile("tools/build-map.luau")
	local list = map:match("for _, spot in (%b{}) do\n%s*THINNED_BACK_ROW%[spot%] = true")
	assert(list, "the thinned back-row spots are listed")
	local n = 0
	for _ in string.gmatch(list, "%d+") do
		n += 1
	end
	eq(n, 23, "23 of the north back row's 38 spots stay empty (15% of the 155-tree line)")
	assert(
		map:find("row == -HALF - 34 and THINNED_BACK_ROW[spot]", 1, true),
		"only the north back row is thinned"
	)
end)

test("Rojo never manages Workspace.Map (it would overwrite the saved place's trees)", function()
	local project = require("@lune/serde").decode("json", fs.readFile("default.project.json"))
	local workspace = project.tree.Workspace
	assert(workspace, "the project still sets Terrain under Workspace")
	eq(workspace.Map, nil, "Workspace.Map is not in the Rojo project")
	eq(workspace["$path"], nil, "Workspace itself isn't synced from a folder")
end)

-- Driving (Vehicle Gameplay M0, docs/gameplay/VEHICLE_GAMEPLAY_PLAN.md) ---------------------------

local PICKUP = (Vehicles.DRIVEN.WorkPickup :: any).handling :: Chassis.Handling

test("driving: the work pickup's approved standard is locked (the user's approval, 2026-12-18)", function()
	-- Approved after the user's phone test of Grind Line Test version 70. Changing any of these
	-- needs the user's approval first; then update this list with the date.
	local approved = {
		wheelbase = 13.44,
		turnRadius = 25.3,
		topSpeed = 50,
		reverseSpeed = 12,
		accelTime = 5,
		launch = 1.1,
		throttleRamp = 0.3,
		brakeDecel = 26,
		brakeRamp = 0.15,
		coastDecel = 5,
		steerTime = 0.45,
		touchSteerTime = 0.6,
		returnTime = 0.35,
		steerCurve = 1.3,
		cornerGrip = 30,
		reverseHold = 0.35,
	}
	local h = PICKUP :: any
	for key, v in approved do
		eq(h[key], v, `the approved {key}`)
	end
	for key in h do
		eq(approved[key] ~= nil, true, `{key} is new: add it to the approved list once the user approves it`)
	end
	eq((Vehicles.DRIVEN.WorkPickup :: any).limit, 62, "the server's limit, 50 + 12")
	eq(Chassis.DEADZONE, 0.05, "the slider's dead zone")
	eq(Chassis.SETTLE, 0.06, "the steering's settling")
end)

-- Drives a chassis for `seconds` with fixed pedals, 60 frames a second; returns the state.
local function driveFor(h: Chassis.Handling, s: Chassis.State, input: Chassis.Input, seconds: number): Chassis.State
	for _ = 1, math.floor(seconds * 60 + 0.5) do
		Chassis.step(h, s, input, 1 / 60)
	end
	return s
end

test("driving: every driven entry is complete, and none is something players can own", function()
	local n = 0
	for id, d in Vehicles.DRIVEN do
		n += 1
		local ok, why = Vehicles.checkDriven(d)
		eq(ok, true, `{id}: {why}`)
		eq(d.id, id, `{id} is filed under its own id`)
		eq(Vehicles.get(id), nil, `{id} isn't in the owned list (no buying or saving)`)
		eq(Items.get(id), nil, `{id} isn't a shop item`)
		eq(Vehicles.driven(id), d, `{id} found by id`)
	end
	eq(n >= 1, true, "at least the work pickup")
	-- the checks catch mistakes
	local bad = table.clone(Vehicles.DRIVEN.WorkPickup) :: any
	bad.limit = 99
	eq(select(2, Vehicles.checkDriven(bad)), "limit", "a limit that isn't top speed + margin")
	bad = table.clone(Vehicles.DRIVEN.WorkPickup) :: any
	bad.seats = { { x = 1.5, y = 3.4, z = -2.6 } }
	eq(select(2, Vehicles.checkDriven(bad)), "seats", "the driver sits on the left")
	bad = table.clone(Vehicles.DRIVEN.WorkPickup) :: any
	bad.handling = table.clone(bad.handling)
	bad.handling.turnRadius = 10
	eq(select(2, Vehicles.checkDriven(bad)), "turnRadius", "a turning radius shorter than the wheelbase")
end)

test("driving: the work pickup's figures (top 50, reverse 12, 0 to top in about 5 s; retuned 2026-12-18)", function()
	local d = Vehicles.DRIVEN.WorkPickup
	eq(PICKUP.topSpeed, 50, "top speed")
	eq(PICKUP.reverseSpeed, 12, "reverse")
	eq(PICKUP.wheelbase, 13.44, "the model's Wheelbase")
	eq(PICKUP.turnRadius, 25.3, "the model's TurnRadius")
	eq(d.limit, 62, "the server's limit")
	eq(#d.seats, 5, "a crew cab seats 5")
	-- from a standstill, full gas reaches the top speed in about its accelTime, and not much sooner
	local s = driveFor(PICKUP, Chassis.new(), { gas = 1, brake = 0, steer = 0 }, PICKUP.accelTime - 0.5)
	eq(s.speed < PICKUP.topSpeed and s.speed > PICKUP.topSpeed * 0.85, true, `nearly there at 4.5 s: {s.speed}`)
	driveFor(PICKUP, s, { gas = 1, brake = 0, steer = 0 }, 0.5 + PICKUP.throttleRamp + 0.1)
	near(s.speed, PICKUP.topSpeed, "top speed by 5 s and the gas's ramp", 0.2)
	driveFor(PICKUP, s, { gas = 1, brake = 0, steer = 0 }, 3)
	near(s.speed, PICKUP.topSpeed, "and never past it", 1e-9)
	-- a gentle start, not a sluggish one: half the top speed in 2 to 3 s
	local g = driveFor(PICKUP, Chassis.new(), { gas = 1, brake = 0, steer = 0 }, 2.5)
	eq(g.speed > PICKUP.topSpeed * 0.45 and g.speed < PICKUP.topSpeed * 0.6, true, `half speed at 2.5 s: {g.speed}`)
	local first = driveFor(PICKUP, Chassis.new(), { gas = 1, brake = 0, steer = 0 }, 1 / 60)
	eq(first.speed < Chassis.pull(PICKUP.topSpeed, PICKUP.accelTime, 0, PICKUP.launch) / 60, true, "the gas comes on over its ramp")
	-- the pull: launch times the average at a standstill, easing off toward the top; launch 1 is even
	eq(Chassis.pull(50, 5, 0, 1.1) > Chassis.pull(50, 5, 40, 1.1), true, "eases off toward the top")
	near(Chassis.pull(50, 5, 0, 1), 10, "launch 1 pulls evenly", 1e-9)
	near(Chassis.pull(50, 5, 30, 1), 10, "all the way", 1e-9)
end)

test("driving: full lock runs the front axle on the model's turning circle (as the truck checks)", function()
	for id, d in Vehicles.DRIVEN do
		local h = d.handling :: Chassis.Handling
		local front, rear = Chassis.circles(h)
		near(front, h.turnRadius, `{id} front axle circle`, 1e-9)
		near(rear, math.sqrt(h.turnRadius ^ 2 - h.wheelbase ^ 2), `{id} rear axle circle`, 1e-9)
		-- drive a full circle at walking pace on full lock and measure it
		local pose = { x = 0, z = 0, heading = 0 }
		local angle = Chassis.maxAngle(h)
		local minX, maxX, minZ, maxZ = 0, 0, 0, 0
		local fminX, fmaxX = math.huge, -math.huge
		for _ = 1, 4000 do
			Chassis.advance(h, pose, 0.05, angle)
			minX, maxX = math.min(minX, pose.x), math.max(maxX, pose.x)
			minZ, maxZ = math.min(minZ, pose.z), math.max(maxZ, pose.z)
			local fx = pose.x + math.cos(pose.heading) * h.wheelbase
			fminX, fmaxX = math.min(fminX, fx), math.max(fmaxX, fx)
		end
		near((maxX - minX) / 2, rear, `{id} rear axle's measured radius`, 0.02)
		near((maxZ - minZ) / 2, rear, `{id} it's a circle`, 0.02)
		near((fmaxX - fminX) / 2, h.turnRadius, `{id} front axle's measured radius`, 0.02)
	end
	-- the pickup's own figures: full lock about 32 degrees, the rear axle on a 21.4 circle
	near(math.deg(Chassis.maxAngle(PICKUP)), 32.08, "pickup full lock", 0.01)
	near(select(2, Chassis.circles(PICKUP)), 21.43, "pickup rear axle circle", 0.01)
end)

-- (2026-12-19, Julie's report: couldn't get out, the pedals did nothing) "Get out" holds the stop
-- pedal until the vehicle has stopped. In reverse that pedal is the gas: holding the brake there drove
-- it backwards at full reverse speed for good.
test("driving: Get out stops it in either gear, reversing too", function()
	local function stopsFrom(gear: Chassis.Gear, speed: number): (number, Chassis.Gear)
		local s = { speed = speed, steer = 0, gear = gear, held = 0, gas = 0, brake = 0 }
		for i = 1, 60 * 8 do
			local gas, brake = Chassis.stopping(s)
			Chassis.step(PICKUP, s, { gas = gas, brake = brake, steer = 0 }, 1 / 60)
			if math.abs(s.speed) < 1 then
				return i / 60, s.gear
			end
		end
		return math.huge, s.gear
	end
	local backT, backGear = stopsFrom("Reverse", -PICKUP.reverseSpeed)
	eq(backT < 3, true, `stops from full reverse within 3 s (took {backT})`)
	eq(backGear, "Reverse", "still in reverse when it stops: it never pulls away forward")
	local fwdT = stopsFrom("Drive", PICKUP.topSpeed)
	eq(fwdT < 8, true, `stops from top speed within 8 s (took {fwdT})`)
	eq(select(2, Chassis.stopping({ speed = 0, steer = 0, gear = "Drive", held = 0 })), 1, "the brake in drive, as before")
end)

-- (2026-12-19, the cause of Julie's report) A player's attributes share 1024 bytes, and on a
-- well-used save Roblox refuses a new one. Getting in wrote two (version 87's Q-T6), and the refusal
-- stopped it halfway: seated, jumping off, no controls sent, no way out.
test("driving: getting in and the bike's mounting never fail on a player's full attributes", function()
	local fs = require("@lune/fs")
	local driving = fs.readFile("src/server/Services/DrivingService.luau")
	eq(driving:find("player:SetAttribute", 1, true), nil, "DrivingService writes no attribute on the player")
	local vehicles = fs.readFile("src/server/Services/VehicleService.luau")
	local mount = vehicles:match("s%.riding = true(.-)return true")
	ok(mount ~= nil, "found the end of mounting")
	local guarded = (mount :: string):find('pcall(player.SetAttribute, player, "Riding", true)', 1, true)
	local setSpeed = (mount :: string):find("MovementService.setVehicleSpeed", 1, true)
	ok(guarded ~= nil, "the bike's Riding is set in a pcall")
	ok(setSpeed ~= nil and guarded ~= nil and guarded > setSpeed, "after everything else in mounting")
	eq((mount :: string):find('player:SetAttribute("Riding"', 1, true), nil, "no unguarded Riding write")
	-- the screen's own copy: DrivingRole is set in a pcall, after the controls are on
	local controller = fs.readFile("src/client/Controllers/DrivingController.luau")
	eq(controller:find('player:SetAttribute("DrivingRole"', 1, true), nil, "no unguarded DrivingRole write")
	local begin = controller:match("local function begin%(.-\nend\n")
	ok(begin ~= nil, "found begin")
	local role = (begin :: string):find('pcall(player.SetAttribute, player, "DrivingRole", kind)', 1, true)
	local controls = (begin :: string):find("context.Enabled = true", 1, true)
	local shown = (begin :: string):find("gui.Enabled = true", 1, true)
	ok(role ~= nil, "DrivingRole is set in a pcall")
	ok(role ~= nil and controls ~= nil and shown ~= nil and role > controls and role > shown, "after the controls are on")
end)

test("driving: the vehicle safety rule's list of rides is read-only and complete", function()
	local fs = require("@lune/fs")
	local driving = fs.readFile("src/server/Services/DrivingService.luau")
	local body = driving:match("function DrivingService%.rides%(%): { RideView }(.-)\nend\n")
	ok(body ~= nil, "DrivingService.rides() is there")
	-- fresh records, never the service's own table or rides
	eq((body :: string):find("return rides", 1, true), nil, "never hands out its own table")
	eq((body :: string):find("table.insert(list, ride)", 1, true), nil, "never hands out a Ride itself")
	for _, field in { "model", "root", "id", "kind", "class", "owner", "test", "driven", "seated", "moving", "cframe", "size" } do
		ok((body :: string):find("\t\t\t\t" .. field .. " = ", 1, true) ~= nil, `each record has {field}`)
	end
	ok((body :: string):find("model:GetBoundingBox()", 1, true) ~= nil, "the whole model's box")
	ok((body :: string):find("if model.Parent then", 1, true) ~= nil, "only vehicles still in the world")
	-- it only reads: nothing is written while listing
	for _, write in { ":SetAttribute(", ".Anchored =", ":Destroy(", "rides[", "seatedIn[" } do
		eq((body :: string):find(write, 1, true), nil, `listing never does {write}`)
	end
end)

test("driving: the testers' readout shows only while seated, in the strip under the drive controls", function()
	local fs = require("@lune/fs")
	local src = fs.readFile("src/client/Controllers/DriveTestController.luau")
	local drive = fs.readFile("src/client/Controllers/DrivingController.luau")
	-- (Julie, 2026-12-19) it covered the assignment card at the top middle. UI/UX & Phone's place: on a
	-- phone the strip under the steer slider and the pedals, with a keyboard over the keys hint
	ok(src:find("local TOUCH_AT, KEYS_AT = UDim2.new(0.5, 0, 1, -4), UDim2.new(0.5, 0, 1, -40)", 1, true) ~= nil, "bottom middle")
	ok(src:find("local TOUCH_MAX, KEYS_MAX = Vector2.new(400, 28), Vector2.new(560, 28)", 1, true) ~= nil, "at most 400 x 28 on a phone")
	ok(src:find("readout.AnchorPoint = Vector2.new(0.5, 1)", 1, true) ~= nil, "anchored at its bottom")
	ok(src:find("readout.Position = if touch then TOUCH_AT else KEYS_AT", 1, true) ~= nil, "placed for the controls in use")
	eq(src:find("readout.Position = UDim2.new(0.5, 0, 0,", 1, true), nil, "never at the top middle")
	-- the controls it fits under: the slider and the pedals from 36 up, the keys hint 24 high at 10 up
	ok(drive:find("slider.Position = UDim2.new(0, 28, 1, -36)", 1, true) ~= nil, "the steer slider starts 36 up")
	ok(drive:find("gasPedal.Position = UDim2.new(1, -28 - shift, 1, -36)", 1, true) ~= nil, "the gas pedal starts 36 up")
	ok(drive:find("brakePedal.Position = UDim2.new(1, -136 - shift, 1, -36)", 1, true) ~= nil, "the brake starts 36 up")
	ok(drive:find("keysHint.Position = UDim2.new(0.5, 0, 1, -10)", 1, true) ~= nil, "the keys hint at 10 up")
	ok(drive:find("keysHint.Size = UDim2.fromOffset(720, 24)", 1, true) ~= nil, "the keys hint 24 high")
	-- hidden until seated in a vehicle: nothing on foot or on the bike, and no on/off button
	ok(src:find("readout.Visible = false", 1, true) ~= nil, "hidden when built")
	ok(src:find("readout.Visible = seated", 1, true) ~= nil, "shown only while seated")
	eq(src:find("Not in a vehicle", 1, true), nil, "no line on foot")
	-- the readings the test steps use are all still there
	for _, word in { "frame %.1f ms", "ping %d ms", "corrections %d", "stops %d", "fixes %d", "stalls %d", "studs/s" } do
		ok(src:find(word, 1, true) ~= nil, `shows {word}`)
	end
end)

test("driving: steering eases in, settles, comes back smoothly when let go", function()
	local s = Chassis.new()
	Chassis.step(PICKUP, s, { gas = 0, brake = 0, steer = 1 }, 1 / 60)
	eq(s.steer > 0 and s.steer < 0.1, true, "no snap to full lock in one frame")
	driveFor(PICKUP, s, { gas = 0, brake = 0, steer = 1 }, PICKUP.steerTime + 0.4)
	near(s.steer, 1, "full lock after steerTime, settling in", 1e-6)
	-- let go: back to straight within returnTime and the settling, never past the middle
	local back = { speed = 0, steer = 1, gear = "Drive" :: Chassis.Gear, held = 0 }
	local lowest = 1
	for _ = 1, math.floor((PICKUP.returnTime + 0.4) * 60) do
		Chassis.step(PICKUP, back, { gas = 0, brake = 0, steer = 0 }, 1 / 60)
		lowest = math.min(lowest, back.steer)
	end
	near(back.steer, 0, "back to the middle when let go", 1e-6)
	eq(lowest >= 0, true, "and never swings past it")
	-- each frame's change is small, slowing as it arrives (no jerk at the end)
	local t = { speed = 0, steer = 1, gear = "Drive" :: Chassis.Gear, held = 0 }
	local steps = {}
	for i = 1, 40 do
		local before = t.steer
		Chassis.step(PICKUP, t, { gas = 0, brake = 0, steer = 0 }, 1 / 60)
		steps[i] = before - t.steer
	end
	eq(steps[1] <= 1 / 60 / PICKUP.returnTime + 1e-9, true, "no faster than returnTime's rate")
	local last = 0
	for i = 40, 1, -1 do
		if steps[i] > 1e-9 then
			last = i
			break
		end
	end
	eq(last > 1 and steps[last] < steps[1] * 0.5, true, "the last steps are small ones")
	-- a phone's slider turns at touchSteerTime's rate
	local p = Chassis.new()
	Chassis.step(PICKUP, p, { gas = 0, brake = 0, steer = 1, touch = true }, 1 / 60)
	near(p.steer, 1 / 60 / PICKUP.touchSteerTime, "the phone's rate", 1e-9)
end)

test("driving: the lock eases off progressively with speed, and comes back as it slows", function()
	local full = Chassis.maxAngle(PICKUP)
	near(Chassis.reach(PICKUP, 0), 1, "all of it at a standstill", 1e-12)
	eq(Chassis.reach(PICKUP, 10) > 0.995, true, "all but nothing at 10 (parking, docks, yards)")
	eq(Chassis.reach(PICKUP, 15) > 0.99, true, "nearly all at 15 (junction turns)")
	eq(Chassis.reach(PICKUP, 20) > 0.97, true, "nearly all at 20 (town corners)")
	-- a town corner at 25 studs/s still fits in a 25-stud circle (full lock is 21.4)
	local at25 = Chassis.reach(PICKUP, 25) * full
	eq(PICKUP.wheelbase / math.tan(at25) < 25, true, "a 25-stud corner at 25 studs/s")
	-- smooth and always less as the speed rises: no step anywhere
	local prev = 1
	for i = 1, 600 do
		local v = i * 0.1
		local r = Chassis.reach(PICKUP, v)
		eq(r <= prev + 1e-12, true, `never more at {v}`)
		eq(prev - r < 0.01, true, `no sudden change at {v}`)
		prev = r
	end
	-- at speed a turn's sideways pull stays within cornerGrip
	for _, v in { 25, 30, 40, 50, 60 } do
		local a = Chassis.reach(PICKUP, v) * full
		eq(v * v * math.tan(a) / PICKUP.wheelbase <= PICKUP.cornerGrip * 1.01, true, `within the grip at {v}`)
	end
	-- at the top speed gentler than the first settings' 53 degrees a second, but still a turn
	local fast = { speed = PICKUP.topSpeed, steer = 0, gear = "Drive" :: Chassis.Gear, held = 0 }
	driveFor(PICKUP, fast, { gas = 1, brake = 0, steer = 1 }, 2)
	near(fast.steer, Chassis.reach(PICKUP, PICKUP.topSpeed), "steady at speed", 1e-6)
	local yaw = Chassis.yawRate(PICKUP, fast)
	near(yaw, PICKUP.topSpeed * math.tan(fast.steer * full) / PICKUP.wheelbase, "yaw rate", 1e-9)
	eq(math.deg(yaw) < 40, true, `gentle at the top: {math.deg(yaw)} degrees a second`)
	eq(math.deg(yaw) > 30, true, `but not numb: {math.deg(yaw)} degrees a second`)
	eq(yaw > 0, true, "steering right turns right")
	-- slowing with the wheel held over: the lock grows back a little each frame, never a jump
	local slow = { speed = PICKUP.topSpeed, steer = fast.steer, gear = "Drive" :: Chassis.Gear, held = 0 }
	local before, jump = slow.steer, 0
	for _ = 1, 150 do
		Chassis.step(PICKUP, slow, { gas = 0, brake = 0.4, steer = 1 }, 1 / 60)
		jump = math.max(jump, math.abs(slow.steer - before))
		before = slow.steer
	end
	eq(jump <= 1 / 60 / PICKUP.steerTime + 1e-9, true, "no faster than the steering's own rate")
	-- a point ahead of the rear axle swings out to the side of the turn; one on the right slows
	local fwd, side = Chassis.pointVelocity(10, 0.5, 13.44, 0)
	eq(fwd, 10, "a point on the centreline moves at the rear axle's speed")
	near(side, 6.72, "and swings right", 1e-9)
	eq(select(1, Chassis.pointVelocity(10, 0.5, 0, 2)), 9, "the inside of a right turn goes slower")
end)

test("driving: the slider is finer in the middle, with a small dead zone; keys are unchanged", function()
	eq(Chassis.shape(PICKUP, 0), 0, "straight")
	eq(Chassis.shape(PICKUP, Chassis.DEADZONE * 0.9), 0, "a thumb resting near the middle steers nothing")
	eq(Chassis.shape(PICKUP, -Chassis.DEADZONE * 0.9), 0, "either side")
	eq(Chassis.shape(PICKUP, 1), 1, "a key, or the slider at its end, is full")
	eq(Chassis.shape(PICKUP, -1), -1, "both ways")
	near(Chassis.shape(PICKUP, -0.5), -Chassis.shape(PICKUP, 0.5), "the same both ways", 1e-12)
	eq(Chassis.shape(PICKUP, 0.5) < 0.42, true, "halfway along is under half the steering")
	eq(Chassis.shape(PICKUP, 0.5) > 0.33, true, "but a part-way thumb still turns")
	eq(Chassis.shape(PICKUP, 0.25) < 0.18, true, "small movements make small corrections")
	local prev = 0
	for i = 1, 100 do
		local y = Chassis.shape(PICKUP, i / 100)
		eq(y >= prev, true, `more slider is never less steering ({i})`)
		prev = y
	end
	-- held near the middle, nothing pulls
	local s = Chassis.new()
	s.speed = 30
	driveFor(PICKUP, s, { gas = 0.5, brake = 0, steer = 0.03, touch = true }, 3)
	eq(s.steer, 0, "a slight resting offset doesn't pull")
end)

test("driving: brakes, stopping distance, and an automatic's reverse", function()
	-- full brake from the top speed stops within the stopping distance
	local s = { speed = PICKUP.topSpeed, steer = 0, gear = "Drive" :: Chassis.Gear, held = 0 }
	local travelled, frames = 0, 0
	while s.speed > 0 and frames < 1000 do
		Chassis.step(PICKUP, s, { gas = 0, brake = 1, steer = 0 }, 1 / 60)
		travelled += s.speed / 60
		frames += 1
	end
	local expected = Chassis.stoppingDistance(PICKUP, PICKUP.topSpeed)
	near(travelled, expected, `stopped from 50 in about {expected} studs`, 1.5)
	eq(expected < 50, true, "a pickup stops from 34 mph inside 50 studs")
	eq(frames / 60 < 2, true, `and in under 2 seconds: {frames / 60}`)
	eq(s.gear, "Drive", "still in drive the moment it stops")
	-- responsive but never a jolt: the brake is fully on within brakeRamp
	local b = { speed = 30, steer = 0, gear = "Drive" :: Chassis.Gear, held = 0 }
	Chassis.step(PICKUP, b, { gas = 0, brake = 1, steer = 0 }, 1 / 60)
	eq(30 - b.speed < (PICKUP.brakeDecel + PICKUP.coastDecel) / 60, true, "the first frame's braking is part of it")
	driveFor(PICKUP, b, { gas = 0, brake = 1, steer = 0 }, PICKUP.brakeRamp)
	eq(b.brake, 1, "fully on after brakeRamp")
	driveFor(PICKUP, b, { gas = 0, brake = 0, steer = 0 }, 1 / 60)
	eq(b.brake, 0, "and off at once when let go")
	-- keeping the brake down at a standstill engages reverse after reverseHold, then drives back
	driveFor(PICKUP, s, { gas = 0, brake = 1, steer = 0 }, PICKUP.reverseHold + 0.05)
	eq(s.gear, "Reverse", "the brake held at a standstill engages reverse")
	driveFor(PICKUP, s, { gas = 0, brake = 1, steer = 0 }, 5)
	near(s.speed, -PICKUP.reverseSpeed, "backs up at its reverse speed", 1e-6)
	eq(PICKUP.reverseSpeed <= 12, true, "slow enough to back onto a dock")
	-- gas brakes while reversing, then holding it goes back to drive
	driveFor(PICKUP, s, { gas = 1, brake = 0, steer = 0 }, 2)
	eq(s.gear, "Drive", "gas held at a standstill is drive again")
	eq(s.speed > 0, true, "and it moves forward")
	-- a short dab of the brake at a standstill doesn't change gear
	local t = Chassis.new()
	driveFor(PICKUP, t, { gas = 0, brake = 1, steer = 0 }, PICKUP.reverseHold * 0.5)
	driveFor(PICKUP, t, { gas = 0, brake = 0, steer = 0 }, 0.2)
	eq(t.gear, "Drive", "a dab of the brake stays in drive")
	-- rolling backwards in drive (pushed, or down a slope) is brought to a stop, not sped up
	local r = { speed = -5, steer = 0, gear = "Drive" :: Chassis.Gear, held = 0 }
	driveFor(PICKUP, r, { gas = 1, brake = 0, steer = 0 }, 0.5)
	eq(r.speed >= 0, true, "gas stops a backward roll first")
	-- no pedal: it coasts down to a stop, never below zero
	local c = { speed = 20, steer = 0, gear = "Drive" :: Chassis.Gear, held = 0 }
	driveFor(PICKUP, c, { gas = 0, brake = 0, steer = 0 }, 10)
	eq(c.speed, 0, "coasts to a stop")
	eq(c.gear, "Drive", "and stays in drive")
end)

test("driving: a trailer settles in behind its tractor on a steady turn (for M7)", function()
	-- the 53-ft van's kingpin to axle, about 47; the tractor's rear axle on a 60 circle
	local wb2, R = 47.3, 60
	local th, ph = 0, 0
	for _ = 1, 20000 do
		local ds = 0.1
		th += ds / R
		ph = Chassis.trailerHeading(th - ds / R * 0.5, ph, ds, wb2)
	end
	-- in a steady turn the trailer's axle runs on a circle sqrt(R^2 - wb2^2) inside the tractor's
	local articulation = th - ph
	near(math.sin(articulation), wb2 / R, "the steady articulation angle", 0.01)
	-- straight ahead it lines up again
	for _ = 1, 10000 do
		ph = Chassis.trailerHeading(th, ph, 0.1, wb2)
	end
	near(ph, th, "in line again after a straight", 1e-3)
end)

-- The phone kit (P12.2 step 1) ---------------------------------------------------------------
do
	local Tokens = require("../src/client/Phone/Tokens")
	local Nav = require("../src/client/Phone/Nav")
	local Store = require("../src/client/Phone/Store")
	local Notices = require("../src/client/Phone/Notices")

	test("a new medal's notice: under the HUD's column, beside it while the steering is there", function()
		-- the iPhone 7 held sideways, in Studio (2026-12-23): cash, level, stars, Ride
		local pills = {
			{ x = 12, y = 9, w = 96, h = 31 },
			{ x = 12, y = 46, w = 172, h = 36 },
			{ x = 12, y = 88, w = 61, h = 32 },
			{ x = 12, y = 125, w = 69, h = 45 },
		}
		local x, y = Notices.medalSpot(12, 9, pills, 48, nil)
		eq(`{x},{y}`, "12,182", "on foot: under Ride")
		x, y = Notices.medalSpot(12, 9, pills, 48, 196)
		eq(`{x},{y}`, "89,122", "at the wheel: beside Ride, above the steering")
		table.remove(pills)
		x, y = Notices.medalSpot(12, 9, pills, 48, 196)
		eq(`{x},{y}`, "12,132", "no bike yet: there's room under the stars")
		x, y = Notices.medalSpot(12, 9, pills, 48, 500)
		eq(`{x},{y}`, "12,132", "a bigger screen: as before")
		-- with the small phone up, "Bigger phone" is under Ride: the notice waits for it to go
		local bigger = { x = 88, y = 212, w = 138, h = 44 }
		eq(Notices.meets({ x = 12, y = 182, w = 238, h = 48 }, bigger), true, "covered with a bike")
		eq(Notices.meets({ x = 12, y = 132, w = 238, h = 48 }, bigger), false, "clear without one")
		eq(Notices.meets({ x = 12, y = 164, w = 238, h = 48 }, bigger), false, "touching isn't covering")
		local src = require("@lune/fs").readFile("src/client/Controllers/AchievementController.luau")
		eq(src:find("if #queue > 0 and phoneInTheWay() then", 1, true) ~= nil, true, "asked before each notice")
		eq(src:find('phone:GetAttribute("FullScreen") == true', 1, true) ~= nil, true, "the full-screen phone as before")
	end)

	test("no text uses a character the game's font hasn't got (it shows a crooked square)", function()
		-- (seen in Studio in Builder Sans, 2026-12-23)
		local fs = require("@lune/fs")
		local found = {}
		local function look(dir)
			for _, name in fs.readDir(dir) do
				local path = `{dir}/{name}`
				if fs.isDir(path) then
					look(path)
				else
					for i, line in fs.readFile(path):split("\n") do
						local code = line:match("^(.-)%s*%-%-[^\"]*$") or line
						for _, bad in { "▾", "▴", "▸", "✕" } do
							if code:find(bad, 1, true) then
								table.insert(found, `{path}:{i} {bad}`)
							end
						end
					end
				end
			end
		end
		look("src/client")
		look("src/shared") -- (Gameplay, 2026-12-23) Config/Jobs' step labels show in the HUD too
		eq(table.concat(found, "\n"), "", "use a drawn icon, or › and ×")
	end)

	test("phone kit: text sizes match PhoneLayout, Hero is 34, nothing under Min", function()
		for name, size in PhoneLayout.TEXT do
			eq(Tokens.TEXT[name].size, size, `{name} size`)
		end
		eq(Tokens.TEXT.Hero.size, 34, "Hero")
		for name, style in Tokens.TEXT do
			assert(style.size >= PhoneLayout.TEXT.Min, `{name} is under Min`)
			assert(string.find(style.font, "^BuilderSans") ~= nil, `{name} is Builder Sans`)
		end
	end)

	test("phone kit: the approved colours (P12.2 tokens and the Shopping design)", function()
		local function rgb(c, r, g, b, what)
			eq(c[1], r, `{what} red`)
			eq(c[2], g, `{what} green`)
			eq(c[3], b, `{what} blue`)
		end
		local C = Tokens.COLORS
		rgb(C.Shell, 15, 27, 45, "shell")
		rgb(C.ShellRaised, 23, 42, 69, "shell raised")
		rgb(C.Page, 244, 246, 248, "page")
		rgb(C.InkMuted, 81, 98, 122, "ink muted")
		rgb(C.Money, 16, 185, 129, "money")
		rgb(C.Gold, 245, 184, 61, "gold")
		rgb(C.Danger, 239, 68, 68, "danger")
		rgb(C.Charcoal, 0x1B, 0x1C, 0x21, "charcoal")
		rgb(C.AccentOnDark, 0x7A, 0xA2, 0xFF, "accent on charcoal")
		-- no pink anywhere (Julie, 2026-12-18): no colour with red high, green low and blue high
		for name, c in C do
			assert(not (c[1] > 200 and c[2] < 140 and c[3] > 140), `{name} is pink`)
		end
		eq(Tokens.surface("Dark").page, C.Charcoal, "dark page")
		eq(Tokens.surface(nil).page, C.Page, "light by default")
	end)

	test("phone kit: corners, gaps and touch targets", function()
		eq(Tokens.CORNER.Button, 12, "button")
		eq(Tokens.CORNER.Card, 16, "card")
		eq(Tokens.SCREEN_SIDE, 16, "screen side")
		eq(Tokens.BETWEEN_CARDS, 12, "between cards")
		eq(Tokens.target(24), 44, "an icon keeps a 44 px target")
		eq(Tokens.target(52), 52, "bigger stays")
		eq(Tokens.MOTION.Slide, 0.28, "the approved slide")
	end)

	test("phone kit: buttons, every variant and state", function()
		local accent = { 79, 143, 249 }
		local p = Tokens.button("Primary", "Normal", accent)
		eq(p.fill, accent, "primary fill")
		eq(p.active, true, "primary takes taps")
		local pressed = Tokens.button("Primary", "Pressed", accent)
		assert(pressed.fill[1] < accent[1] and pressed.fill[3] < accent[3], "pressed is darker")
		local off = Tokens.button("Primary", "Disabled", accent)
		eq(off.active, false, "disabled takes no taps")
		assert(off.transparency > 0, "disabled fades")
		local busy = Tokens.button("Secondary", "Busy", accent)
		eq(busy.active, false, "busy takes no taps")
		eq(busy.label, "…", "busy label")
		eq(Tokens.button("Outline", nil, accent).stroke, accent, "outline")
		eq(Tokens.button("Quiet", nil, accent).fill, nil, "quiet has no fill")
		eq(Tokens.button("Danger").fill, Tokens.COLORS.Danger, "danger")
		eq(Tokens.button("Primary").fill, Tokens.COLORS.Money, "Buy is emerald by default")
		local dark = Tokens.button("Secondary", nil, accent, Tokens.surface("Dark"))
		assert(dark.fill[1] < 120, "a secondary button on charcoal stays dark")
	end)

	test("phone kit: pills carry a word, prices use the game's formats", function()
		for _, kind in { "Free", "Owned", "Equipped", "Locked", "Cash", "Robux", "New" } do
			local look = Tokens.pill(kind, 5, Format.cash, Format.robux)
			assert(#look.text > 0, `{kind} has a word`)
		end
		eq(Tokens.pill("Locked", 12).text, "Level 12", "locked")
		eq(Tokens.pill("Cash", 1250, Format.cash).text, Format.cash(1250), "cash")
		local robux = Tokens.pill("Robux", 99, Format.cash, Format.robux).text
		eq(robux, Format.robux(99), "robux")
		assert(string.find(robux, "R$", 1, true) == nil, "never R$")
	end)

	test("phone kit: badges cap at 9+", function()
		eq(Tokens.badgeText(0), nil, "none")
		eq(Tokens.badgeText(3), "3", "three")
		eq(Tokens.badgeText(9), "9", "nine")
		eq(Tokens.badgeText(37), "9+", "capped")
	end)

	test("phone kit: grids are two across, three in Expanded", function()
		eq(Tokens.columns("Portrait"), 2, "portrait")
		eq(Tokens.columns("Desktop"), 2, "desktop")
		eq(Tokens.columns("Expanded"), 3, "expanded")
		eq(Tokens.cellWidth(268, 2), 128, "two in 268")
	end)

	test("phone kit: navigation opens routes and Back goes home at the first screen", function()
		local nav = Nav.new()
		eq(nav:route(), nil, "home")
		nav:open("Shopping/PhoneStudio/Ringtones", { id = "Classic" })
		eq(nav.app, "Shopping", "app")
		eq(nav:route(), "Shopping/PhoneStudio/Ringtones", "route")
		eq(nav:top().params.id, "Classic", "params on the last screen")
		eq(nav:back(), true, "back pops")
		eq(nav:route(), "Shopping/PhoneStudio", "one up")
		eq(nav:back(), true, "back pops again")
		eq(nav:back(), false, "at the first screen")
		nav:push("Product", { id = "Rake" })
		eq(nav:route(), "Shopping/Product", "pushed")
		nav:open("Wallet")
		eq(nav:route(), "Wallet", "opening replaces the stack")
		nav:home()
		eq(nav.app, nil, "home again")
		nav:push("Ignored")
		eq(nav:route(), nil, "nothing to push on the home screen")
	end)

	test("phone kit: stores tell listeners, and hidden apps redraw once when shown", function()
		local wallet = Store.new(100)
		local seen = {}
		local stop = wallet:subscribe(function(v)
			table.insert(seen, v)
		end)
		wallet:set(150)
		wallet:update(function(v)
			return v + 50
		end)
		eq(#seen, 2, "told twice")
		eq(wallet:get(), 200, "value")
		stop()
		wallet:set(10)
		eq(#seen, 2, "stopped")

		local calls = Store.new({})
		local draws = 0
		local watch = Store.watch({ wallet, calls }, false, function()
			draws += 1
		end)
		wallet:set(1)
		calls:set({ 1 })
		wallet:set(2)
		eq(draws, 0, "hidden: no drawing")
		eq(watch.dirty(), true, "marked dirty")
		watch.shown()
		eq(draws, 1, "one redraw when shown")
		wallet:set(3)
		eq(draws, 2, "shown: draws at once")
		watch.hidden()
		watch.shown()
		eq(draws, 2, "nothing changed: no redraw")
		watch.stop()
		wallet:set(4)
		eq(draws, 2, "stopped")
	end)

	test("phone kit: notices wait while the phone rings, in order, without repeats", function()
		local q = Notices.new(3)
		q:hold(true)
		q:push({ text = "New message from Mrs. Carter" })
		q:push({ text = "Invitation from a friend" })
		q:push({ text = "New message from Mrs. Carter" })
		eq(q:take(), nil, "held while it rings")
		q:push({ text = "Ringer on", now = true })
		eq(q:take().text, "Ringer on", "the player's own tap shows at once")
		eq(q:take(), nil, "the rest still wait")
		q:hold(false)
		eq(q:take().text, "New message from Mrs. Carter", "first in order")
		eq(q:take().text, "Invitation from a friend", "then the next")
		eq(q:take(), nil, "no repeat")
		q:hold(true)
		for i = 1, 5 do
			q:push({ text = `Notice {i}` })
		end
		eq(q:size(), 3, "only the newest few are kept")
		q:hold(false)
		eq(q:take().text, "Notice 3", "the oldest were dropped")
	end)

	test("phone kit: portraits keep the initials fallback Contacts and calls use", function()
		eq(Tokens.initials("Mrs. Carter"), "C", "titles skipped")
		eq(Tokens.initials("Dana Ortiz"), "DO", "two initials")
		eq(Tokens.initials("Mary Ann Lee"), "MA", "at most two")
		-- the same colour as PhoneController's portraitColor for the same id
		local id = "carter"
		local sum = 0
		for i = 1, #id do
			sum += string.byte(id, i)
		end
		eq(Tokens.portraitColor(id), Tokens.PORTRAIT[sum % 4 + 1], "colour by id")
	end)

	-- The components, built off Studio with Lune's Roblox classes. Taps are recorded so the tests
	-- can press them.
	local roblox = require("@lune/roblox")
	local handlers = {}
	local env = {
		Instance = roblox.Instance,
		Color3 = roblox.Color3,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Vector2 = roblox.Vector2,
		Enum = roblox.Enum,
		ColorSequence = roblox.ColorSequence,
		connect = function(inst, event, fn)
			handlers[inst] = handlers[inst] or {}
			handlers[inst][event] = fn
		end,
	}
	local function tap(inst)
		local h = handlers[inst]
		assert(h and h.Activated, `{inst.Name} isn't tappable`)
		h.Activated()
	end
	local Kit = require("../src/client/Phone/Kit")
	local function rgbOf(c)
		return { math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5) }
	end
	local function same(c, want, what)
		local got = rgbOf(c)
		assert(
			got[1] == want[1] and got[2] == want[2] and got[3] == want[3],
			`{what}: {table.concat(got, ",")}`
		)
	end
	-- Every tap target the kit built under `root` is at least 44 px tall (and wide, if fixed).
	local function targets(root)
		for _, d in root:GetDescendants() do
			if d:IsA("GuiButton") and d.Active and handlers[d] and handlers[d].Activated then
				local s = d.Size
				if s.Y.Scale == 0 and d.AutomaticSize ~= roblox.Enum.AutomaticSize.Y then
					assert(s.Y.Offset >= 44, `{d.Name} is {s.Y.Offset} px tall`)
				end
				if s.X.Scale == 0 and d.AutomaticSize ~= roblox.Enum.AutomaticSize.X then
					assert(s.X.Offset >= 44, `{d.Name} is {s.X.Offset} px wide`)
				end
			end
		end
	end
	local function fonts(root)
		for _, d in root:GetDescendants() do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
				assert(d.TextSize >= PhoneLayout.TEXT.Min, `{d.Name} text is {d.TextSize}`)
			end
		end
	end

	test("phone kit: a page's header, back and body", function()
		local kit = Kit.new(env, { accent = { 85, 201, 251 } })
		local screen = roblox.Instance.new("Frame")
		local went = 0
		local page = kit.scaffold(screen, {
			title = "Messages",
			icon = "✉️",
			back = function()
				went += 1
			end,
			action = { text = "New", onTap = function() end },
		})
		eq(page.header.Parent, page.root, "header")
		eq(page.body.ClassName, "ScrollingFrame", "body scrolls")
		eq(page.header.Title.Text, "Messages", "title")
		page.setTitle("Inbox")
		eq(page.header.Title.Text, "Inbox", "title changes")
		tap(page.header.Back)
		eq(went, 1, "back")
		same(page.root.BackgroundColor3, Tokens.COLORS.Page, "light page")
		page.onLayout({ kind = "Expanded" })
		eq(page.header.Visible, false, "Expanded moves the header to the rail")
		page.onLayout({ kind = "Portrait" })
		eq(page.header.Visible, true, "and back")
		targets(page.root)
		fonts(page.root)
	end)

	test("phone kit: buttons paint every state and only Normal ones answer", function()
		local kit = Kit.new(env, { accent = { 79, 143, 249 } })
		local holder = roblox.Instance.new("Frame")
		local taps = 0
		local b = kit.button(holder, {
			text = "Buy",
			onTap = function()
				taps += 1
			end,
		})
		eq(b.root.Size.Y.Offset, 44, "44 px tall")
		same(b.root.BackgroundColor3, { 79, 143, 249 }, "primary in the app colour")
		tap(b.root)
		eq(taps, 1, "tapped")
		b.setState("Busy")
		eq(b.root.Text, "…", "busy")
		tap(b.root)
		eq(taps, 1, "busy ignores taps")
		b.setState("Disabled")
		eq(b.root.Active, false, "disabled")
		tap(b.root)
		eq(taps, 1, "disabled ignores taps")
		b.setState("Normal")
		eq(b.root.Text, "Buy", "label back")
		local outline = kit.button(holder, { text = "Details", variant = "Outline" })
		eq(outline.root.BackgroundTransparency, 1, "outline has no fill")
		eq(outline.root:FindFirstChildOfClass("UIStroke").Enabled, true, "outline stroke")
	end)

	test("phone kit: tabs select in the app colour, on charcoal in the dark", function()
		local kit = Kit.new(env, { accent = { 79, 143, 249 } })
		local holder = roblox.Instance.new("Frame")
		local picked
		local tabs = kit.tabs(holder, {
			items = { "All", "Free", "Owned" },
			selected = 1,
			onSelect = function(i)
				picked = i
			end,
		})
		eq(tabs.root.Size.Y.Offset, 44, "tabs are full targets")
		tap(tabs.root.Owned)
		eq(picked, 3, "picked")
		eq(tabs.root.Owned:GetAttribute("Selected"), true, "selected")
		eq(tabs.root.All:GetAttribute("Selected"), false, "others not")
		same(tabs.root.Owned.Fill.BackgroundColor3, { 79, 143, 249 }, "app colour")
		local darkTabs = kit.variant({ surface = "Dark" }).tabs(holder, { items = { "A", "B" } })
		same(darkTabs.root.A.Fill.BackgroundColor3, Tokens.COLORS.AccentOnDark, "accent on charcoal")
	end)

	test("phone kit: rows, pills, badges and portraits", function()
		local kit = Kit.new(env)
		local holder = roblox.Instance.new("Frame")
		local opened = false
		local row = kit.row(holder, {
			title = "Mrs. Carter",
			subtitle = "Oak Ln · 3 jobs",
			avatar = { name = "Mrs. Carter", id = "carter" },
			chevron = true,
			onTap = function()
				opened = true
			end,
		})
		eq(row.Portrait.Text, "C", "initials without a picture")
		eq(row.Portrait:FindFirstChild("Photo"), nil, "no photo")
		tap(row)
		eq(opened, true, "row opens")
		local pictured = kit.avatar(holder, { name = "Dana Ortiz", id = "dana", portrait = "rbxassetid://1" })
		eq(pictured.Text, "", "a picture hides the initials")
		eq(pictured.Photo.Image, "rbxassetid://1", "photo")
		-- Studio's sample screen (2026-12-19): the portrait was square with a border
		eq(row.Portrait:FindFirstChildOfClass("UICorner") ~= nil, true, "the portrait is round")
		eq(row.Portrait.BorderSizePixel, 0, "no border")
		eq(row.BorderSizePixel, 0, "no border on the row either")

		local robux = kit.pill(holder, { kind = "Robux", value = 99 })
		eq(robux.Label.Text, Format.robux(99), "robux pill")
		local locked = kit.pill(holder, { kind = "Locked", value = 12 })
		eq(locked.Label.Text, "Level 12", "locked has a word")
		eq(locked.Icon.Text, "🔒", "and an icon")

		local icon = roblox.Instance.new("Frame")
		eq(kit.badge(icon, { count = 0 }), nil, "no badge at 0")
		eq(kit.badge(icon, { count = 37 }).Count.Text, "9+", "capped")
		eq(kit.badge(icon, { dot = true }).Size.X.Offset, 10, "dot")
		fonts(holder)
		targets(holder)
	end)

	test("phone kit: empty categories are never shown; grids are 2 or 3 across", function()
		local kit = Kit.new(env, { surface = "Dark", accent = { 79, 143, 249 } })
		local holder = roblox.Instance.new("Frame")
		local grid = kit.grid(holder, { columns = Tokens.columns("Expanded") })
		eq(grid:GetAttribute("Columns"), 3, "three in Expanded")
		eq(kit.categoryBlock(grid, { title = "Ringtones", count = 0 }), nil, "empty: not shown")
		local block = kit.categoryBlock(grid, { title = "Wallpapers", count = 71, onTap = function() end })
		eq(block.Caption.Count.Text, "71 items", "count")
		eq(kit.categoryBlock(grid, { title = "Bikes", count = 1 }).Caption.Count.Text, "1 item", "one")
		local tile = kit.productTile(grid, {
			title = "Pro Rake",
			icon = "🧹",
			tier = "PRO",
			pill = { kind = "Cash", value = 350 },
		})
		eq(tile.Title.Text, "Pro Rake", "tile name")
		eq(tile.Pill.Label.Text, Format.cash(350), "price")
		eq(tile.Picture.Tier:FindFirstChildOfClass("TextLabel").Text, "PRO", "tier tag")
		-- Studio's sample screen (2026-12-19): the cells had no height, and the charcoal came out black
		local aspect = grid:FindFirstChildOfClass("UIGridLayout"):FindFirstChildOfClass("UIAspectRatioConstraint")
		eq(aspect.DominantAxis, roblox.Enum.DominantAxis.Width, "a cell's height follows its width")
		eq(aspect.AspectType, roblox.Enum.AspectType.ScaleWithParentSize, "from the cell's width")
		local page = kit.scaffold(holder, { title = "Shopping" })
		same(page.root.BackgroundColor3, Tokens.COLORS.White, "white under the gradient (it multiplies)")
		local gradient = page.root:FindFirstChildOfClass("UIGradient")
		same(gradient.Color.Keypoints[1].Value, Tokens.COLORS.Charcoal, "charcoal at the top")
		same(gradient.Color.Keypoints[2].Value, Tokens.COLORS.CharcoalDeep, "deeper at the bottom")
		fonts(holder)
	end)

	test("phone kit: the sheet confirms or cancels, with cost and balance", function()
		local kit = Kit.new(env)
		local screen = roblox.Instance.new("Frame")
		local bought, cancelled = 0, 0
		local sheet = kit.sheet(screen, {
			title = "Buy Pro Rake?",
			cost = Format.cash(350),
			balance = Format.cash(1200),
			confirm = {
				text = "Buy",
				onTap = function()
					bought += 1
				end,
			},
			onCancel = function()
				cancelled += 1
			end,
		})
		eq(sheet.panel.Cost.Value.Text, Format.cash(350), "cost")
		eq(sheet.panel.Balance.Value.Text, Format.cash(1200), "balance")
		tap(sheet.panel.Buttons.Confirm)
		eq(bought, 1, "confirmed")
		eq(sheet.root.Parent, nil, "closed")
		local again = kit.sheet(screen, {
			title = "Sure?",
			confirm = { text = "Yes" },
			onCancel = function()
				cancelled += 1
			end,
		})
		tap(again.root)
		eq(cancelled, 1, "tapping outside cancels")
		targets(screen)
	end)

	test("phone kit: banner, balance hero and empty state", function()
		local kit = Kit.new(env)
		local holder = roblox.Instance.new("Frame")
		local opened = false
		local banner = kit.banner(holder, {
			icon = "✉️",
			title = "New message",
			line = "Mrs. Carter",
			onTap = function()
				opened = true
			end,
		})
		tap(banner)
		eq(opened, true, "banner opens its app")
		same(banner.BackgroundColor3, Tokens.COLORS.ShellRaised, "banner on navy 2")
		local hero =
			kit.balanceHero(holder, { label = "Wallet", amount = Format.cash(1200), line = "Level 4" })
		eq(hero.Amount.TextSize, 34, "Hero size")
		same(hero.BackgroundColor3, Tokens.COLORS.Shell, "dark card")
		local empty = kit.emptyState(
			holder,
			{
				icon = "📭",
				line = "No messages yet",
				action = { text = "Open Maps", onTap = function() end },
			}
		)
		eq(empty.Line.Text, "No messages yet", "line")
		eq(empty.Action.ClassName, "TextButton", "one action")
		fonts(holder)
		targets(holder)
	end)

	-- (P12.2 rule) Colours, text sizes and corners come from the kit: no kit file sets its own.
	-- Apps join this list as they move onto the kit.
	test("phone kit: tokens only, no file sets its own colours, text sizes or corners", function()
		local fs = require("@lune/fs")
		for _, file in { "Kit", "Nav", "Store", "Notices", "Badges", "Shell", "CallHistory", "AchievementsView", "CommunityView", "Parts", "Glyphs" } do
			local source = fs.readFile(`src/client/Phone/{file}.luau`)
			for line in source:gmatch("[^\n]+") do
				local code = line:gsub("%-%-.*$", "")
				assert(not code:find("Color3%.fromRGB%(%s*%d"), `{file}: {line}`)
				assert(not code:find("Color3%.new%(%s*%d"), `{file}: {line}`)
				assert(not code:find("TextSize%s*=%s*%d"), `{file}: {line}`)
				assert(not code:find("CornerRadius%s*=%s*UDim%.new%(%s*0%s*,%s*%d"), `{file}: {line}`)
			end
		end
	end)
end

-- The phone's badges (Level 11 playtest fix 5, P12.2 decision 5) -----------------------------
do
	local Badges = require("../src/client/Phone/Badges")

	test("badges: a number for things waiting, a dot for new unlocks, 9+ above nine", function()
		local function shows(waiting, unlocks, kind, label)
			local k, l = Badges.look(waiting, unlocks)
			eq(k, kind, `{waiting} waiting, {unlocks} unlocks: kind`)
			eq(l, label, `{waiting} waiting, {unlocks} unlocks: label`)
		end
		shows(0, 0, "None", "")
		shows(1, 0, "Number", "1")
		shows(9, 0, "Number", "9")
		shows(10, 0, "Number", "9+")
		shows(14, 0, "Number", "9+")
		shows(0, 1, "Dot", "")
		shows(0, 6, "Dot", "") -- Level 10's six unlocks: one dot, never "6"
		shows(2, 5, "Number", "2") -- unlocks never add to the number
	end)

	test("badges: the phone button sums what's waiting across the apps", function()
		local k, l = Badges.total({ GrindLine = 1, Messages = 3 }, { Home = 3, Shopping = 2 })
		eq(k, "Number", "kind")
		eq(l, "4", "calls and messages only")
		k, l = Badges.total({}, { Skills = 1 })
		eq(k, "Dot", "only unlocks: a dot")
		k, l = Badges.total({ GrindLine = 0, Messages = 0 }, {})
		eq(k, "None", "nothing")
		k, l = Badges.total({ Messages = 12 }, { Home = 3 })
		eq(l, "9+", "the playtest's 14 would read 9+")
	end)

	test("badges: which missed calls still count", function()
		local function call(id, npc, status, calledBack)
			return { id = id, npcId = npc, status = status, calledBack = calledBack }
		end
		-- newest first, as the server sends it
		eq(Badges.missed({ call("1", "hayes", "Declined") }, {}), 0, "a declined call never counts")
		eq(Badges.missed({ call("1", "hayes", "Missed") }, {}), 1, "a call that rang out counts")
		eq(Badges.missed({ call("1", "hayes", "Missed", true) }, {}), 0, "called back")
		eq(Badges.missed({ call("1", "hayes", "Missed") }, { ["1"] = true }), 0, "looked at")
		for _, answered in { "Accepted", "Finished", "NotFinished" } do
			eq(
				Badges.missed({ call("2", "hayes", answered), call("1", "hayes", "Missed") }, {}),
				0,
				`a later {answered} call from the same customer`
			)
		end
		eq(
			Badges.missed({ call("2", "bennett", "Finished"), call("1", "hayes", "Missed") }, {}),
			1,
			"a later call from someone else doesn't clear it"
		)
		eq(
			Badges.missed({ call("2", "hayes", "Missed"), call("1", "hayes", "Finished") }, {}),
			1,
			"an earlier answered call doesn't clear a newer missed one"
		)
		eq(
			Badges.missed({ call("3", "hayes", "Missed"), call("2", "hayes", "Missed") }, {}),
			2,
			"two missed calls from one customer are two"
		)
	end)

	-- A long Level 11 session, played event by event (accepts, declines, calls that ring out during
	-- a ride, call-backs, Grind Line opened, messages arriving and read). The expected counts are
	-- kept by hand as things happen; the phone's are worked out from the server's recent list.
	test("badges: a 50-call session keeps every count right", function()
		local MAX_RECENT = require("../src/shared/Config/Calls").MAX_RECENT
		local npcs = { "hayes", "bennett", "sawyer", "ortiz", "kim", "lane" }
		local recent, seen = {}, {}
		local pending: { [string]: string } = {} -- missed call id -> customer, still waiting
		local unread, unlocks = 0, { Home = 3, Shopping = 2, Skills = 1 }
		local seed = 11
		local function roll(n)
			seed = (seed * 1103515245 + 12345) % 2147483648
			return seed % n + 1
		end
		local function add(c)
			table.insert(recent, 1, c)
			while #recent > MAX_RECENT do
				local gone = table.remove(recent)
				pending[gone.id] = nil
			end
		end
		local function answered(npc)
			for id, who in pending do
				if who == npc then
					pending[id] = nil
				end
			end
		end
		local function check(step)
			local want = 0
			for _ in pending do
				want += 1
			end
			local got = Badges.missed(recent, seen)
			eq(got, want, `step {step}: missed calls`)
			local k, l = Badges.total({ GrindLine = got, Messages = unread }, unlocks)
			local waiting = want + unread
			if waiting > 9 then
				eq(l, "9+", `step {step}: button`)
			elseif waiting > 0 then
				eq(l, tostring(waiting), `step {step}: button`)
			else
				eq(k, if next(unlocks) then "Dot" else "None", `step {step}: button`)
			end
		end
		local maxWaiting = 0
		for i = 1, 50 do
			local npc = npcs[roll(#npcs)]
			local id = tostring(i)
			local r = roll(10)
			if r <= 4 then -- accepted and finished
				add({ id = id, npcId = npc, status = if roll(4) == 1 then "NotFinished" else "Finished" })
				answered(npc)
				unread += 1 -- the customer's thank-you
			elseif r <= 7 then -- declined: never counts, no message
				add({ id = id, npcId = npc, status = "Declined" })
			else -- rang out (often mid-ride)
				add({ id = id, npcId = npc, status = "Missed" })
				pending[id] = npc
			end
			check(`{i} (call)`)
			if i % 3 == 0 then -- a Westbridge message every few calls
				unread += 1
			end
			if i % 7 == 0 then -- the player calls back the newest missed call
				for _, c in recent do
					if c.status == "Missed" and not c.calledBack then
						c.calledBack = true
						pending[c.id] = nil
						add({ id = `{id}b`, npcId = c.npcId, status = "Accepted" })
						answered(c.npcId)
						break
					end
				end
			end
			if i % 11 == 0 then -- opens Grind Line: every missed call is seen
				for _, c in recent do
					if c.status == "Missed" then
						seen[c.id] = true
						pending[c.id] = nil
					end
				end
			end
			if i % 13 == 0 then -- reads the messages
				unread = 0
			end
			if i == 20 then -- opens Home, Shopping and Skills: the unlock dots clear
				unlocks = {}
			end
			check(`{i} (after)`)
			local waiting = 0
			for _ in pending do
				waiting += 1
			end
			maxWaiting = math.max(maxWaiting, waiting + unread)
		end
		assert(maxWaiting > 9, "the session reaches 9+ at least once")
	end)
end

-- The pin label's text follows the HUD's scale (Level 11, Gameplay's call 2026-12-20) ---------
test("pin label: its text shrinks with the HUD on phones, the rest of the pin stays", function()
	local fs = require("@lune/fs")
	local nav = fs.readFile("src/client/Controllers/NavigationController.luau")
	local hudSrc = fs.readFile("src/client/Controllers/HudController.luau")
	local full = tonumber(nav:match("local TAG_TEXT = (%d+)"))
	eq(full, 15, "the label's desktop text size")
	eq(
		nav:find("return math.round(TAG_TEXT * math.min(scale, 1))", 1, true) ~= nil,
		true,
		"the size is the HUD's scale times 15, never above 15"
	)
	-- the HUD's scale on the smallest and largest screens (HudController's rescale)
	local low, high = hudSrc:match("%* 1%.1, ([%d%.]+), ([%d%.]+)%)")
	eq(low ~= nil and high ~= nil, true, "the HUD's scale range is found")
	local function size(scale: number): number
		return math.round((full :: number) * math.min(scale, 1))
	end
	eq(size(tonumber(low) :: number), 11, "the smallest phone (UIScale 0.72): 11 pt")
	eq(size(1), 15, "at full scale: 15 pt")
	eq(size(tonumber(high) :: number), 15, "a big screen (UIScale 1.15): still 15 pt")
	-- buildGuide's pin is unchanged apart from the text size, so fix 7's box (50 px down, 26 tall) holds
	for _, line in {
		"billboard.Size = UDim2.fromOffset(220, 90)",
		"tag.AnchorPoint = Vector2.new(0.5, 0)",
		"tag.Position = UDim2.fromOffset(110, 50)",
		"tag.Size = UDim2.fromOffset(0, 26)",
		"tag.AutomaticSize = Enum.AutomaticSize.X",
		"tag.TextSize = tagTextSize()",
	} do
		eq(nav:find(line, 1, true) ~= nil, true, `buildGuide: {line}`)
	end
	eq(nav:find("tag.TextSize = 15", 1, true), nil, "no fixed 15 pt left in buildGuide")
	-- each frame the size follows the HUD, so a rotated or resized screen follows too
	eq(
		nav:find("local textSize = tagTextSize()\n\tif g.label.TextSize ~= textSize then", 1, true) ~= nil,
		true,
		"update keeps the text size in step with the HUD"
	)
	-- the words stay whole, the distance last
	eq(
		nav:find("g.label.Text = `{name}  ·  {Format.distance(flatDistance)}`", 1, true) ~= nil,
		true,
		"the label still ends with the distance"
	)
end)

-- The active assignment card's job and customer wrap (Julie's playtest 2026-12-20, section 7) ------
test("assignment card: the job and the customer wrap, never cut off", function()
	local fs = require("@lune/fs")
	local hud = fs.readFile("src/client/Controllers/HudController.luau")
	eq(hud:find("TextTruncate", 1, true), nil, "nothing in the HUD is cut off with an ellipsis")
	local function block(name: string): string
		local from = hud:find(`local {name} = `, 1, true)
		assert(from, `{name} is built`)
		return hud:sub(from, (hud:find("\n\tlocal ", from + 1, true) :: number))
	end
	local title = block("trackerName")
	for _, line in {
		"AutomaticSize = Enum.AutomaticSize.Y",
		"TextWrapped = true",
		"TextSize = TITLE_SIZE",
	} do
		eq(title:find(line, 1, true) ~= nil, true, `the card's title: {line}`)
	end
	local reward = block("rewardTitle")
	eq(reward:find("TextWrapped = true", 1, true) ~= nil, true, "the Job complete title wraps")
	eq(reward:find("AutomaticSize = Enum.AutomaticSize.Y", 1, true) ~= nil, true, "and grows")
	-- titleLine measures with the card's own width, padding and size, and the title uses it
	for _, line in {
		"tracker.Size = UDim2.fromOffset(TRACKER_WIDTH, 0)",
		"padding(tracker, TRACKER_PAD, 10)",
		"TextService:GetTextSize(one, TITLE_SIZE, Theme.Fonts.Bold, Vector2.new(math.huge, math.huge)).X",
		"if width <= (TRACKER_WIDTH - 2 * TRACKER_PAD) * TITLE_FIT then",
		"local TITLE_FIT = 0.9",
		"return `{title}\\n{who}`",
		"titleLine(if def then def.displayName else \"Job\", if npc then npc.displayName else \"\")",
	} do
		eq(hud:find(line, 1, true) ~= nil, true, `HudController: {line}`)
	end
	-- the card grows to fit (the status line, the hint and now the title all wrap)
	eq(hud:find("tracker.AutomaticSize = Enum.AutomaticSize.Y", 1, true) ~= nil, true, "the card grows")
end)


-- The phone's app contract and the Grind Line call history (P12.2 step 1; Level 11 fix 4) -------
do
	local Shell = require("../src/client/Phone/Shell")
	local CallHistory = require("../src/client/Phone/CallHistory")
	local Tokens = require("../src/client/Phone/Tokens")

	test("phone shell: opening runs the every-open resets, hides the last app, then shows", function()
		local log = {}
		local shell = Shell.new()
		shell:add({
			id = "A",
			show = function(route)
				table.insert(log, `show A {#route}`)
			end,
			hide = function()
				table.insert(log, "hide A")
			end,
			draw = function()
				table.insert(log, "draw A")
			end,
		})
		shell:add({ id = "B", draw = function() end })
		shell:everyOpen(function(id)
			table.insert(log, `reset {id}`)
		end)
		eq(shell:show("A"), true, "A opens")
		eq(table.concat(log, ","), "reset A,show A 0", "hooks, then the app's own show")
		table.clear(log)
		eq(shell:draw("body"), true, "A draws")
		eq(log[1], "draw A", "draw goes to the open app")
		table.clear(log)
		shell:show("B")
		eq(table.concat(log, ","), "hide A,reset B", "the last app hides first")
		table.clear(log)
		-- an app with no screen yet still opens and the resets still run ("Coming soon")
		eq(shell:show("Soon"), false, "unregistered")
		eq(shell.open, "Soon", "open anyway")
		eq(table.concat(log, ","), "reset Soon", "resets still run")
		eq(shell:draw("body"), false, "nothing to draw")
		eq(shell:back(), false, "Back goes home")
		shell:home()
		eq(shell.open, nil, "home")
	end)

	test("phone shell: the old app modules keep their screens, resets and Back", function()
		local resets, backs = {}, {}
		local module = {
			screens = { Shopping = function() end, Inventory = function() end },
			reset = function(id)
				table.insert(resets, id or "?")
			end,
			back = function(id)
				table.insert(backs, id)
				return id == "Shopping"
			end,
		}
		local shell = Shell.new()
		shell:add(Shell.legacy("Shopping", module, { resetOnHide = true }))
		shell:add(Shell.legacy("Inventory", module))
		shell:add(Shell.legacy("Garage", { screens = { Garage = function() end }, reset = function()
			table.insert(resets, "Garage")
		end }, { resetOnShow = true }))
		shell:show("Shopping")
		eq(#resets, 0, "no reset on show unless asked")
		eq(shell:back(), true, "Shopping's back is asked with its own id")
		eq(backs[1], "Shopping", "its id")
		shell:show("Inventory")
		eq(resets[1], "Shopping", "Shopping resets when it hides")
		eq(shell:back(), false, "Inventory at its first screen")
		shell:show("Garage")
		eq(resets[2], "Garage", "the Garage resets as it opens")
		eq(shell:get("Garage") ~= nil, true, "registered")
	end)

	-- Today's opening rules, as PhoneController's openApp had them before the shell: every open
	-- resets Shopping, Community, People, Messages and Skills(id); the Garage, Home and Wallpapers
	-- reset only for themselves; the Grind Line marks its missed calls seen.
	test("phone shell: opening any app resets exactly what openApp reset before", function()
		local log = {}
		local function mod(name, ids)
			local screens = {}
			for _, id in ids do
				screens[id] = function() end
			end
			return {
				screens = screens,
				reset = function(id)
					table.insert(log, if name == "Skills" then `Skills:{id}` else name)
				end,
			}
		end
		local shop, community, garage = mod("Shop", { "Shopping", "Inventory" }), mod("Community", { "Community" }), mod("Garage", { "Garage" })
		local home, messages, skills = mod("Home", { "Home" }), mod("Messages", { "Messages" }), mod("Skills", { "Skills" })
		local wallpapers = mod("Wallpapers", { "Wallpapers" })
		local shell = Shell.new()
		for _, id in { "Bank", "Maps", "Contacts" } do
			shell:add({ id = id, draw = function() end })
		end
		shell:add({
			id = "GrindLine",
			show = function()
				table.insert(log, "seen")
			end,
		})
		for id in shop.screens do
			shell:add(Shell.legacy(id, shop, { resetOnHide = true }))
		end
		shell:everyOpen(function()
			shop.reset()
		end)
		shell:add(Shell.legacy("Community", community))
		shell:everyOpen(function()
			community.reset()
		end)
		shell:everyOpen(function()
			table.insert(log, "People")
		end)
		shell:add(Shell.legacy("Garage", garage, { resetOnShow = true }))
		shell:add(Shell.legacy("Home", home, { resetOnShow = true }))
		shell:add(Shell.legacy("Messages", messages))
		shell:everyOpen(function()
			messages.reset()
		end)
		shell:add(Shell.legacy("Skills", skills))
		shell:everyOpen(function(id)
			skills.reset(id)
		end)
		shell:add(Shell.legacy("Wallpapers", wallpapers, { resetOnShow = true }))
		local function before(id)
			local out = { "Shop", "Community", "People" }
			if id == "Garage" then
				table.insert(out, "Garage")
			end
			if id == "Home" then
				table.insert(out, "Home")
			end
			table.insert(out, "Messages")
			table.insert(out, `Skills:{id}`)
			if id == "Wallpapers" then
				table.insert(out, "Wallpapers")
			end
			if id == "GrindLine" then
				table.insert(out, "seen")
			end
			table.sort(out)
			return table.concat(out, ",")
		end
		for _, id in
			{ "GrindLine", "Bank", "Maps", "Contacts", "Shopping", "Inventory", "Home", "Community", "Messages", "Garage", "Skills", "Wallpapers", "Business" }
		do
			shell:home()
			table.clear(log)
			shell:show(id)
			-- (going home from Shopping resets it too, as goHome did; that is outside this open)
			table.sort(log)
			eq(table.concat(log, ","), before(id), id)
		end
	end)

	-- Recent calls, newest first, as the server sends them.
	local function call(id, npcId, jobId, status, time, calledBack)
		return { id = id, npcId = npcId, jobId = jobId, status = status, time = time, calledBack = calledBack }
	end
	local recent = {
		call("c7", "foster", "sweep", "Missed", 700),
		call("c6", "collins", "sweep", "Finished", 600),
		call("c5", "foster", "sweep", "Declined", 500),
		call("c4", "russo", "lawn", "Missed", 400, true),
		call("c3", "collins", "sweep", "Finished", 300),
		call("c2", "russo", "lawn", "Finished", 200),
		call("c1", "nguyen", "route", "NotFinished", 100),
	}

	test("call history: one row per customer, newest first, with its own calls", function()
		local customers = CallHistory.group(recent)
		eq(#customers, 4, "four customers")
		eq(customers[1].npcId, "foster", "newest first")
		eq(customers[2].npcId, "collins", "then Collins")
		eq(#customers[1].calls, 2, "Mrs. Foster called twice")
		eq(customers[1].calls[1].id, "c7", "her calls newest first")
		eq(customers[1].latest.id, "c7", "latest")
		eq(#customers[2].calls, 2, "Collins twice")
		eq(customers[4].npcId, "nguyen", "oldest last")
	end)

	test("call history: one Call back per customer, only while the newest call allows it", function()
		local customers = CallHistory.group(recent)
		eq(customers[1].callBack and customers[1].callBack.id, "c7", "Foster: her newest, missed")
		eq(customers[2].callBack, nil, "Collins: his newest was done")
		eq(customers[3].callBack, nil, "Russo: already called back")
		-- a declined newest call can be called back too (Calls.canCallBack)
		local declined = CallHistory.group({ call("d1", "davis", "sweep", "Declined", 10) })
		eq(declined[1].callBack and declined[1].callBack.id, "d1", "declined")
		eq(declined[1].needsPlayer, false, "a declined call never needs the player")
	end)

	test("call history: the Missed tab holds the missed calls still waiting", function()
		local customers = CallHistory.group(recent)
		local missed = CallHistory.missed(customers)
		eq(#missed, 1, "only Mrs. Foster")
		eq(missed[1].npcId, "foster", "Foster")
		-- answered after the miss: no longer waiting
		local later = CallHistory.group({
			call("b", "wilson", "sweep", "Finished", 20),
			call("a", "wilson", "sweep", "Missed", 10),
		})
		eq(later[1].needsPlayer, false, "answered since")
		eq(#CallHistory.missed(later), 0, "none waiting")
	end)

	test("call history: a finished job shows what was actually paid, tip included", function()
		local payments = {
			{ amount = 45, reason = "Tip: Mr. Collins", time = 652 },
			{ amount = 250, reason = "Job: Floor sweep", time = 650 },
			{ amount = -80, reason = "Shop: Gloves", time = 500 },
			{ amount = 250, reason = "Job: Floor sweep", time = 350 },
			{ amount = 30, reason = "Tip: Mr. Russo", time = 999 }, -- far later: not this job's tip
			{ amount = 300, reason = "Job: Lawn mowing", time = 260 },
			{ amount = 120, reason = "Job: Parcel route (3 of 5)", time = 150 },
		}
		local jobs = { sweep = "Floor sweep", lawn = "Lawn mowing", route = "Parcel route" }
		local npcs = { collins = "Mr. Collins", russo = "Mr. Russo", foster = "Mrs. Foster", nguyen = "Mr. Nguyen" }
		local paid = CallHistory.paid(recent, payments, function(id)
			return jobs[id]
		end, function(id)
			return npcs[id]
		end)
		eq(paid.c6, 295, "Collins' second sweep: $250 and his $45 tip")
		eq(paid.c3, 250, "his first sweep: its own payment, no tip")
		eq(paid.c2, 300, "Russo's lawn: the tip 739 s later isn't this job's")
		eq(paid.c1, 120, "a part-done route: what the route paid")
		eq(paid.c7, nil, "a missed call paid nothing")
		-- a payment that dropped out of the last 25: nothing found, the base pay shows instead
		local none = CallHistory.paid({ call("x", "collins", "sweep", "Finished", 5) }, {}, function(id)
			return jobs[id]
		end, function(id)
			return npcs[id]
		end)
		eq(none.x, nil, "no payment, no amount")
	end)

	test("phone kit: a call's result pill carries a word", function()
		for _, status in { "Finished", "NotFinished", "Missed", "Declined", "Accepted", "Ringing" } do
			local look = Tokens.pill(CallHistory.pillFor(status) :: any)
			assert(#look.text > 0 and look.text ~= "New", `{status} has its own word`)
		end
		eq(Tokens.pill("Missed").text, "Missed", "missed")
		eq(Tokens.pill("Done").text, "Done", "done")
	end)

	-- The screen, built with the kit off Studio.
	local roblox = require("@lune/roblox")
	local handlers = {}
	local env = {
		Instance = roblox.Instance,
		Color3 = roblox.Color3,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Vector2 = roblox.Vector2,
		Enum = roblox.Enum,
		ColorSequence = roblox.ColorSequence,
		connect = function(inst, event, fn)
			handlers[inst] = handlers[inst] or {}
			handlers[inst][event] = fn
		end,
	}
	local function tap(inst)
		local h = handlers[inst]
		assert(h and h.Activated, `{inst.Name} isn't tappable`)
		h.Activated()
	end
	local Kit = require("../src/client/Phone/Kit")
	local look = {
		name = function(id)
			return ({ foster = "Mrs. Foster", collins = "Mr. Collins", russo = "Mr. Russo", nguyen = "Mr. Nguyen" })[id]
				or id
		end,
		place = function(id, jobId)
			return if jobId == "yard" then "1 Home St" elseif id == "foster" then "Oak Ln" else nil
		end,
		portrait = function()
			return nil
		end,
		job = function(id)
			return ({ sweep = "Floor sweep", lawn = "Lawn mowing", route = "Parcel route" })[id] or id
		end,
		basePay = function()
			return 250
		end,
		ago = function(s)
			return `{s}s ago`
		end,
		cash = Format.cash,
	}
	local function rows(body, name)
		local list = {}
		for _, child in body:GetChildren() do
			if child.Name == name then
				table.insert(list, child)
			end
		end
		table.sort(list, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		return list
	end
	local function build(view, act)
		local kit = Kit.new(env, { accent = { 61, 220, 151 } })
		local body = roblox.Instance.new("ScrollingFrame")
		local base = {
			tab = 1,
			recent = recent,
			paid = { c6 = 295 },
			busy = false,
			now = 1000,
			emptyLine = "Customers will call you here.",
		}
		for k, v in view do
			base[k] = v
		end
		local last = CallHistory.draw(kit, body, 2, base, look, act or {
			onTab = function() end,
			onOpen = function() end,
			onCallBack = function() end,
		})
		return body, last
	end

	test("call history screen: All lists each customer once, missed ones in red with Call back", function()
		local opened, calledBack = nil, nil
		local body, last = build({}, {
			onTab = function() end,
			onOpen = function(id)
				opened = id
			end,
			onCallBack = function(id)
				calledBack = id
			end,
		})
		local list = rows(body, "Customer")
		eq(#list, 4, "four rows")
		assert(list[1].LayoutOrder > 2, "after what the app drew above")
		assert(last >= list[#list].LayoutOrder, "returns the next order")
		eq(list[1]:GetAttribute("Alert"), true, "Mrs. Foster in red")
		eq(list[2]:GetAttribute("Alert"), nil, "Collins not")
		local fosterButton = list[1]:FindFirstChild("RowButton")
		assert(fosterButton, "Foster has Call back")
		eq(list[2]:FindFirstChild("RowButton"), nil, "one Call back per customer, only where allowed")
		local lines = list[1]:FindFirstChild("Lines")
		local sub = lines and lines:FindFirstChild("Subtitle")
		assert(sub and sub.Text:find("Oak Ln", 1, true) and sub.Text:find("2 calls", 1, true), "job, place, calls")
		local collinsSub = list[2]:FindFirstChild("Lines"):FindFirstChild("Subtitle")
		assert(collinsSub.Text:find(Format.cash(295), 1, true), "what was actually paid")
		tap(fosterButton)
		eq(calledBack, "c7", "calls back her newest call")
		eq(fosterButton.Text, "Calling…", "and says so")
		eq(fosterButton.Active, false, "once")
		tap(list[2])
		eq(opened, "collins", "a row opens that customer's calls")
		local tabs = body:FindFirstChild("HistoryTabs")
		assert(tabs and tabs:FindFirstChild("Missed (1)"), "the Missed tab counts the waiting customers")
	end)

	-- (Level 12) Mrs. Chen's yard job is at her home: its row must not name the laundry
	test("call history screen: a row names the place of its own newest job", function()
		local yard = table.clone(recent[1])
		yard.npcId, yard.jobId = "foster", "yard"
		local body = build({ recent = { yard } })
		local sub = rows(body, "Customer")[1]:FindFirstChild("Lines"):FindFirstChild("Subtitle")
		assert(sub.Text:find("yard · 1 Home St", 1, true), sub.Text)
		assert(not sub.Text:find("Oak Ln", 1, true), sub.Text)
		local app = require("@lune/fs").readFile("src/client/Controllers/GrindLineApp.luau")
		assert(app:find("return job and job.place or npc and npc.place or nil", 1, true), "in the app: the job's, then theirs")
	end)

	test("call history screen: no Call back while a call rings or a job is under way", function()
		local body = build({ busy = true })
		for _, row in rows(body, "Customer") do
			eq(row:FindFirstChild("RowButton"), nil, row.Name)
			assert(row:FindFirstChild("Trailing"), "the result pill instead")
		end
	end)

	test("call history screen: the Missed tab, and an empty one", function()
		local body = build({ tab = 2 })
		eq(#rows(body, "Customer"), 1, "Mrs. Foster only")
		local empty = build({ tab = 2, recent = { recent[2] } })
		eq(#rows(empty, "Customer"), 0, "no rows")
		assert(empty:FindFirstChild("Empty"), "says there are none")
	end)

	test("call history screen: one customer's calls, with the paid amount and one Call back", function()
		local body = build({ selected = "collins" })
		local calls = rows(body, "Call")
		eq(#calls, 2, "his two calls")
		eq(calls[1]:FindFirstChild("Value").Text, Format.cash(295), "the newest: actually paid")
		eq(calls[2]:FindFirstChild("Value").Text, Format.cash(250), "no payment found: the base pay")
		eq(body:FindFirstChild("CallBack"), nil, "nothing to call back")
		local foster = build({ selected = "foster" })
		assert(foster:FindFirstChild("CallBack"), "Foster's Call back at the top")
		eq(#rows(foster, "Call"), 2, "her two calls")
		-- a customer whose calls all dropped out of the last 20 falls back to the list
		local gone = build({ selected = "nobody" })
		eq(#rows(gone, "Customer"), 4, "the list")
	end)

	test("phone: the Grind Line app names no district and PhoneController asks the shell", function()
		local fs = require("@lune/fs")
		local app = fs.readFile("src/client/Controllers/GrindLineApp.luau")
		assert(not app:find("Maplewood", 1, true), "no district name in the app")
		local phone = fs.readFile("src/client/Controllers/PhoneController.luau")
		assert(not phone:find("GrindLine = function(body)", 1, true), "the Grind Line moved out")
		assert(phone:find("shell:show(id)", 1, true), "openApp asks the shell")
		assert(phone:find("if shell:back() then", 1, true), "Back asks the shell")
		assert(not phone:find("ShopApps.back(state.appId)", 1, true), "no Back by app name")
		assert(not phone:find("ui.heldToast", 1, true), "notices go through the queue")
		assert(phone:find("holdToasts(true)", 1, true) and phone:find("holdToasts(false)", 1, true), "held through calls")
		-- (T&L's review) a notice put away by a call comes back after it, but the player's own
		-- (already seen) doesn't show twice
		local hold = phone:match("local function holdToasts%(held: boolean%)(.-)\nend\n") or ""
		assert(hold:find("if not ui.toastNow then\n\t\t\t\tnotices:push({ text = ui.toastText.Text })", 1, true), "own notices aren't put back")
		assert(phone:find("ui.toastNow = notice.now == true", 1, true), "the showing notice remembers whose it is")
	end)
end


-- Phone Levels 11–30: L4 Garage, L5 Skills, L6 Home and L8 Messages (UI/UX & Phone, second session;
-- docs/gameplay/PHONE_LEVEL_11_30_DATA.md). Sample entries come from tests/fixtures only. ----------
do
	local PhoneFixtures = require("./fixtures/phone_levels_11_30")
	local SkillsView = require("../src/shared/Util/SkillsView")
	local HomeView = require("../src/shared/Util/HomeView")
	local MessagesView = require("../src/shared/Util/MessagesView")
	local fx = PhoneFixtures

	local function labelsOf(actions): string
		local out = {}
		for _, a in actions do
			table.insert(out, a.label .. (if a.enabled then "" else "(off)"))
		end
		return table.concat(out, ",")
	end

	-- a Garage view with this vehicle out (or stored), ridden or near
	local function viewWith(id: string, out: boolean, riding: boolean, near: boolean)
		local v = Garage.emptyView()
		v.owned = { id }
		v.out = if out then id else nil
		v.riding = riding
		v.near = near
		v.why = { [id] = {} }
		return v
	end

	local function eachStatus(id: string, mount: string?): string
		local all = {}
		for _, s in { { false, false, false }, { true, false, false }, { true, false, true }, { true, true, false } } do
			table.insert(all, labelsOf(Garage.actions(viewWith(id, s[1], s[2], s[3]), id, mount)))
		end
		return table.concat(all, " | ")
	end

	test("phone L4 Garage: with the bicycle alone, it reads as before", function()
		local bike = Vehicles.get("CruiserBicycle") :: any
		eq(Garage.mountOf(bike), "Carried", "the bicycle is ridden")
		eq(
			eachStatus("CruiserBicycle", Garage.mountOf(bike)),
			"Ride here,Retrieve | Ride here,Bring here,Store | Ride,Bring here,Store | Get off,Store",
			"today's buttons"
		)
		eq(eachStatus("CruiserBicycle", Garage.mountOf(bike)), eachStatus("CruiserBicycle", nil), "same as before")
		eq(Garage.statusText("Riding", "Carried"), "Riding now", "riding")
		eq(Garage.statusText("Parked", "Carried"), "Parked outside", "parked")
		eq(Garage.statusText("Stored", "Seated"), "In the Garage", "stored")
		eq(Garage.noun(bike.kind), "bike", "Directions to your bike")
		eq(Garage.icon(bike.kind), "🚲", "the riding pill's icon")
		local groups = Garage.groups({ "CruiserBicycle" }, function(id)
			return (Vehicles.get(id) :: any).class
		end)
		eq(#groups, 1, "one group")
		eq(groups[1].heading, nil, "no heading while every vehicle is personal")
		eq(#Garage.groups({}, function()
			return nil
		end), 0, "no vehicles, no groups")
		for level = 1, 60 do
			eq(#Garage.upcoming(Vehicles.LIST, Items.get :: any, {}, level), 0, `nothing coming at Level {level}`)
		end
		local src = require("@lune/fs").readFile("src/client/Controllers/GarageApp.luau")
		ok(src:find("Garage.actions(view, vehicle.id, mount)", 1, true) ~= nil, "the card words its buttons by mount")
		ok(src:find("Garage.groups(c.ids", 1, true) ~= nil, "the cards are grouped by class")
		ok(src:find("Vehicles.DRIVEN", 1, true) == nil, "the Garage never reads DRIVEN")
	end)

	test("phone L4 Garage: a car or truck is driven, and a vehicle without mount too", function()
		local byId = {}
		for _, v in fx.garage.vehicles do
			byId[v.id] = v
		end
		for _, id in { "FixtureCompactCar", "FixtureBoxTruck", "FixturePickup" } do
			local mount = Garage.mountOf(byId[id])
			eq(mount, "Seated", `{id} is driven`)
			eq(
				eachStatus(id, mount),
				"Drive here,Retrieve | Drive here,Bring here,Store | Drive,Bring here,Store | Get out,Store",
				`{id}'s buttons`
			)
			eq(Garage.statusText("Riding", mount), "Driving now", `{id}: driving now`)
		end
		eq(Garage.mountOf(byId.FixtureCargoBike), "Carried", "a second bicycle is ridden")
		eq(Garage.mountOf(nil), "Seated", "nothing known: Seated")
		eq(Garage.noun("Car"), "car", "your car")
		eq(Garage.noun("Pickup"), "pickup", "your pickup")
		eq(Garage.noun("Commercial"), "vehicle", "your vehicle")
		eq(Garage.noun(nil), "vehicle", "no kind")
		for kind in Vehicles.KIND_NAME do
			eq(type(Garage.icon(kind)), "string", `an icon for {kind}`)
		end
		-- a disabled reason still shows on the Seated words
		local v = viewWith("FixtureCompactCar", false, false, false)
		v.why = { FixtureCompactCar = { ride = "Indoors", bring = "Indoors" } }
		eq(labelsOf(Garage.actions(v, "FixtureCompactCar", "Seated")), "Drive here(off),Retrieve(off)", "off")
		eq(Garage.reason(Garage.actions(v, "FixtureCompactCar", "Seated")), "Indoors", "the reason")
	end)

	test("phone L4 Garage: grouped by class once more than personal vehicles are owned", function()
		local byId = {}
		for _, v in fx.garage.vehicles do
			byId[v.id] = v
		end
		local classOf = function(id)
			return byId[id] and byId[id].class
		end
		local personal = Garage.groups({ "CruiserBicycle", "FixtureCompactCar" }, classOf)
		eq(#personal, 1, "two personal vehicles: one group")
		eq(personal[1].heading, nil, "and no heading")
		eq(table.concat(personal[1].ids, ","), "CruiserBicycle,FixtureCompactCar", "in the Garage's order")
		local mixed = Garage.groups({ "FixtureBoxTruck", "CruiserBicycle", "FixturePickup", "FixtureCompactCar" }, classOf)
		eq(#mixed, 2, "personal and commercial")
		eq(mixed[1].heading, "Personal vehicles", "personal first")
		eq(table.concat(mixed[1].ids, ","), "CruiserBicycle,FixtureCompactCar", "personal ones")
		eq(mixed[2].heading, "Commercial vehicles", "then commercial")
		eq(table.concat(mixed[2].ids, ","), "FixtureBoxTruck,FixturePickup", "commercial ones")
		local only = Garage.groups({ "FixtureBoxTruck" }, classOf)
		eq(#only, 1, "a commercial vehicle alone")
		eq(only[1].heading, "Commercial vehicles", "keeps its heading")
		local odd = Garage.groups({ "CruiserBicycle", "X" }, function(id)
			return if id == "X" then "Fleet" else "Personal"
		end)
		eq(odd[2].heading, "Fleet vehicles", "a class the Garage doesn't know comes last")
		for _, c in Garage.CLASSES do
			eq(c.id == "Personal" or c.id == "Commercial", true, `{c.id} is a Config/Vehicles class`)
		end
	end)

	test("phone L4 Garage: a vehicle with an approved level is locked, never with a price", function()
		local items = function(id)
			return fx.garage.items[id]
		end
		local owned = { CruiserBicycle = { price = 300 }, FixtureCompactCar = { price = 9000 } }
		for level = 1, 60 do
			local list = Garage.upcoming(fx.garage.vehicles, items, owned, level)
			eq(#list, 2, `two coming at Level {level}`)
			eq(list[1].id, "FixtureCargoVan", "by level: the van first")
			eq(list[2].id, "FixtureLuxurySedan", "then the sedan")
			eq(Garage.upcomingText(list[1]), if level >= 14 then "Coming soon" else "🔒 Level 14", `van at {level}`)
			eq(Garage.upcomingText(list[2]), if level >= 60 then "Coming soon" else "🔒 Level 60", `sedan at {level}`)
			for _, u in list do
				eq((u :: any).price, nil, "no price")
				eq(u.id ~= "FixtureNoLevelCoupe", true, "no level: not shown")
				eq(owned[u.id], nil, "never one the player owns")
			end
		end
		-- (T&L, 2026-12-20) a level and not on sale isn't enough: only an announced vehicle shows
		local quiet = { { id = "FixtureQuietVan", kind = "Van" }, { id = "FixtureNoVan", kind = "Van" } }
		local quietItems = function(id): any
			if id == "FixtureQuietVan" then
				return { id = id, name = "Fixture Quiet Van", available = false, requires = { level = 14 } }
			elseif id == "FixtureNoVan" then
				return { id = id, name = "Fixture No Van", available = false, announced = false, requires = { level = 14 } }
			end
			return nil
		end
		for level = 1, 60 do
			eq(#Garage.upcoming(quiet, quietItems, {}, level), 0, `not announced: nothing at Level {level}`)
		end
		local yes = Garage.upcoming(quiet, function(id): any
			local item = quietItems(id)
			if item and id == "FixtureQuietVan" then
				item = table.clone(item)
				item.announced = true
			end
			return item
		end, {}, 1)
		eq(#yes == 1 and yes[1].id, "FixtureQuietVan", "once announced, it shows")
		-- the collection is what's owned from LIST, never a test drive
		local c = Garage.collection(fx.garage.vehicles, items :: any, {
			CruiserBicycle = { price = 300 },
			FixtureBoxTruck = { price = 40000 },
			[fx.garage.driven] = { price = 1 },
		})
		eq(c.count, 2, "two owned")
		eq(c.value, 40300, "their value")
		eq(table.concat(c.ids, ","), "CruiserBicycle,FixtureBoxTruck", "in LIST's order, no test drive")
		local src = require("@lune/fs").readFile("src/client/Controllers/GarageApp.luau")
		local coming = src:match("local function upcomingCard.-\nend\n")
		ok(coming ~= nil, "the coming card is found")
		ok((coming :: string):find("price", 1, true) == nil, "the coming card shows no price")
		ok((coming :: string):find("button(", 1, true) == nil, "and no button")
	end)

	-- today's recognition lines, as they were typed into the Skills app before L5
	local function todayRecognition(level: number)
		local reached = level >= 10
		return {
			title = if reached then "🎓  MAPLEWOOD PROFESSIONAL" else "🎓  YOUR PROFESSIONAL EXPERIENCE",
			line = if reached
				then `Level {level}  ·  Recognized by Maplewood for your work`
				else `Level {level}  ·  Maplewood Professional at level 10`,
			career = if reached then "Maplewood Professional" else `Level {level} in Maplewood`,
		}
	end

	test("phone L5 Skills: with today's config every line reads as before", function()
		for level = 1, 10 do
			local r = SkillsView.recognition(level, Milestones.LIST, Districts)
			local was = todayRecognition(level)
			eq(r.title, was.title, `title at Level {level}`)
			eq(r.line, was.line, `line at Level {level}`)
			eq(r.career, was.career, `career at Level {level}`)
			eq(r.reached ~= nil, level >= 10, `green from the milestone at {level}`)
		end
		eq(
			SkillsView.levelsNote(#SkillLevels.thresholds()),
			"Every skill has its own level, from 1 to 10, and grows with every job that uses it. The "
				.. "bar shows the way to the next level. Tap a skill for its jobs and record.",
			"the levels' range"
		)
		eq(
			SkillsView.courseNote(QualConfig.COURSES, QualConfig.TIERS[1].id),
			"Free courses at the Community Center's Training Center (north wing), once a skill is at "
				.. "level 3. A course is your next 3 assignments in that skill at 85% or better.",
			"the course line"
		)
		eq(
			SkillsView.certNote(QualConfig.CERTIFICATIONS, QualConfig.TIERS[1].id),
			"Get certified at the Community Center's Certification Office (south wing): a skill at "
				.. "level 5, its course finished, and 90% or better over your recent work in it (at least 5 "
				.. "rated assignments). Free and permanent.",
			"the certificate line"
		)
		eq(SkillsView.courseNote(QualConfig.COURSES, "Advanced"), nil, "no advanced course yet")
		local cards = SkillsView.credentialCards((QualConfig :: any).CREDENTIALS, QualConfig.TIERS, {}, function()
			return nil
		end)
		eq(#cards, 0, "no credentials yet: the Advanced tier stays hidden")
		-- past Level 10 with today's config: still Maplewood Professional, now in Westbridge
		for level = 11, 60 do
			local r = SkillsView.recognition(level, Milestones.LIST, Districts)
			eq(r.title, "🎓  MAPLEWOOD PROFESSIONAL", `title at {level}`)
			eq(r.line, `Level {level}  ·  Recognized by Maplewood for your work`, `line at {level}`)
			eq(r.career, "Maplewood Professional", `career at {level}`)
		end
	end)

	test("phone L5 Skills: milestones and districts up to Level 60", function()
		local d = fx.districts
		for level = 1, 60 do
			local expected = if level >= 60
				then "FixtureSummit"
				elseif level >= 31 then "FixtureHarbor"
				elseif level >= 21 then "FixtureHills"
				elseif level >= 11 then "Westbridge"
				else "Maplewood"
			eq(SkillsView.districtAt(d, level), expected, `the district at Level {level}`)
			local r = SkillsView.recognition(level, fx.skills.milestones, d)
			local reached = if level >= 60
				then "Fixture Summit Milestone"
				elseif level >= 20 then "Fixture Westbridge Milestone"
				elseif level >= 10 then "Maplewood Professional"
				else nil
			eq(r.reached and r.reached.name, reached, `reached at {level}`)
			local nextName = if level < 10
				then "Maplewood Professional"
				elseif level < 20 then "Fixture Westbridge Milestone"
				elseif level < 60 then "Fixture Summit Milestone"
				else nil
			eq(r.next and r.next.name, nextName, `next at {level}`)
			if reached then
				eq(r.career, reached, `career at {level}`)
				eq(r.title, `🎓  {string.upper(reached)}`, `title at {level}`)
			else
				eq(r.career, `Level {level} in Maplewood`, `career at {level}`)
				eq(r.line, `Level {level}  ·  Maplewood Professional at level 10`, `line at {level}`)
			end
		end
		eq(SkillsView.recognition(25, fx.skills.milestones, d).line, "Level 25  ·  Recognized by Westbridge for your work", "by its district")
		eq(SkillsView.recognition(60, fx.skills.milestones, d).line, "Level 60  ·  Recognized by FixtureSummit for your work", "Level 60")
		eq(SkillsView.recognition(5, {}, d).line, "Level 5", "no milestones at all")
		eq(SkillsView.districtAt({}, 5), nil, "no districts")
		eq(SkillsView.recognition(5, {}, {}).career, "Level 5", "no district to name")
		local order = {}
		for _, x in SkillsView.districtList(d) do
			table.insert(order, x.name)
		end
		eq(table.concat(order, ","), table.concat(fx.districtOrder, ","), "the phone's order")
		eq(
			SkillsView.levelsNote(#fx.skills.thresholds),
			"Every skill has its own level, from 1 to 15, and grows with every job that uses it. The "
				.. "bar shows the way to the next level. Tap a skill for its jobs and record.",
			"more skill levels"
		)
	end)

	test("phone L5 Skills: credentials under their tier, held or not held", function()
		local centers = function(id: string): string?
			return fx.skills.centers[id]
		end
		local cards = SkillsView.credentialCards(fx.skills.credentials, QualConfig.TIERS, { "ClassB", "LandscapingCertified" }, centers)
		eq(#cards, 2, "the Foundation and Advanced tiers")
		eq(cards[1].tier, "Foundation", "lowest tier first")
		eq(cards[1].name, "Foundation", "its name")
		eq(#cards[1].rows, 1, "one foundation credential")
		eq(cards[1].rows[1].detail, nil, "no vehicle, no center: no detail")
		eq(cards[2].tier, "Advanced", "then Advanced")
		eq(#cards[2].rows, 3, "the academy's three; a course is never a credential")
		local rows = cards[2].rows
		eq(rows[1].id .. rows[2].id .. rows[3].id, "ForkliftOperatorClassBClassA", "in list order")
		eq(rows[1].held, false, "not held")
		eq(rows[2].held, true, "held: in the server's career.credentials")
		eq(rows[3].held, false, "not held")
		eq(rows[1].detail, "Forklift", "a center the phone can't name is left out")
		eq(rows[3].detail, "Day cab with a 28-ft pup  ·  Fixture Enterprise Center", "the vehicle and the center")
		for _, card in cards do
			for _, row in card.rows do
				eq(row.id ~= "FixtureNoTier", true, "a tier that isn't in TIERS isn't shown")
			end
		end
		eq(#SkillsView.credentialCards(nil, QualConfig.TIERS, nil, centers), 0, "none: no cards")
		eq(#SkillsView.credentialCards({ { id = 1 } } :: any, QualConfig.TIERS, nil, centers), 0, "junk is skipped")
		local src = require("@lune/fs").readFile("src/client/Controllers/SkillsApp.luau")
		ok(src:find("(Qualifications :: any).CREDENTIALS", 1, true) ~= nil, "Skills reads the credentials")
		ok(
			src:find("Qualifications.TIERS,\n\t\theld.credentials,", 1, true) ~= nil,
			"held, from the server's own credentials list (Gameplay), never the certificates list"
		)
		-- before the server sends its credentials list (none in config yet), none is held
		local certOnly = SkillsView.credentialCards(fx.skills.credentials, QualConfig.TIERS, nil, centers)
		for _, card in certOnly do
			for _, row in card.rows do
				eq(row.held, false, `{row.id}: no credentials list, not held`)
			end
		end
	end)

	test("phone L6 Home: the studio reads as before, with its type and district", function()
		local studio = Lifestyle.HOMES[Lifestyle.FIRST_HOME] :: any
		eq(HomeView.typeName(studio), "Studio", "D4: its type")
		eq(HomeView.districtName(studio, Districts.HOME), "Maplewood", "D4: its district")
		eq(HomeView.shared(studio), true, "a shared building")
		eq(
			HomeView.restoreText(studio),
			"Puts every piece away (you keep them all) and brings back the studio's own bed and rug.",
			"the Restore line"
		)
		eq(
			HomeView.planKey(studio),
			"Gold: the front door. Grey: the studio's own furniture. Tap a number to furnish it.",
			"the floor plan's key"
		)
		eq(HomeView.previewAway(studio), "Previewing in your studio for a minute: head home to see it", "preview")
		local mine = HomeView.owned(Lifestyle.HOMES :: any, Lifestyle.FIRST_HOME, nil)
		eq(#mine, 1, "one home")
		eq(mine[1].id, Lifestyle.FIRST_HOME, "the studio")
		eq(#HomeView.owned(Lifestyle.HOMES :: any, Lifestyle.FIRST_HOME, Lifestyle.FIRST_HOME), 1, "not twice")
		for level = 1, 60 do
			eq(#HomeView.upcoming(Lifestyle.HOMES :: any, mine, level), 0, `nothing coming at Level {level}`)
		end
		local src = require("@lune/fs").readFile("src/client/Controllers/HomeApp.luau")
		ok(src:find("for _, h in Lifestyle.HOMES do", 1, true) == nil, "Properties never lists every home")
		ok(src:find("HomeView.owned(", 1, true) ~= nil, "it lists the player's own")
		ok(
			src:find("New places to live will be listed here in a future update. Everything you own moves with you.", 1, true) ~= nil,
			"More homes keeps its words"
		)
	end)

	-- (2026-12-23, found with QA's measurements) the plan's height left the phone's zoom in, so the
	-- room was drawn too flat on a small phone and too tall on one held upright
	test("phone Home: the floor plan keeps the room's true shape at every zoom", function()
		local studio = Lifestyle.HOMES[Lifestyle.FIRST_HOME] :: any
		local b = studio.bounds
		local width, depth = b.maxX - b.minX, b.maxZ - b.minZ
		local design = 212 -- the plan's width in design points
		for _, zoom in { 0.55, 0.665, 1, 1.05, 4 / 3, 1.6 } do
			local tall = HomeView.planHeight(width, depth, design * zoom, zoom)
			eq(tall, 166, `the same height before a zoom of {zoom}`)
			local shape = (tall * zoom) / (design * zoom)
			ok(math.abs(shape - width / depth) < 0.005, `the room's own shape at {zoom}`)
		end
		eq(HomeView.planHeight(width, depth, 0, 1), 0, "nothing measured yet")
		eq(HomeView.planHeight(width, 0, 100, 1), 0, "no room, no height")
		eq(HomeView.planHeight(width, depth, 100, 0), 0, "no zoom, no height")
		local src = require("@lune/fs").readFile("src/client/Controllers/HomeApp.luau")
		ok(src:find("local z = zoom(holder)", 1, true) ~= nil, "the app takes the zoom out")
		ok(src:find("page.AbsoluteSize.Y / z", 1, true) ~= nil, "of the page's height too")
	end)

	-- (2026-12-23, seen on the iPhone 17 Pro) in its true shape the plan was taller than the bigger
	-- sideways phone's screen
	test("phone Home: the whole plan fits the bigger sideways phone, with its names beside it", function()
		for id, h in Lifestyle.HOMES :: any do
			local b = h.bounds
			local width, depth = b.maxX - b.minX, b.maxZ - b.minZ
			for _, places in { #h.spots, #h.decor } do
				-- held upright and the small sideways phone: right across, the list below
				for _, at in { { 212, 470 }, { 228, 440 }, { 330, 700 } } do
					local up = HomeView.planLayout(width, depth, at[1], at[2], places)
					eq(up.beside, false, `{id}: across at {at[1]}`)
					eq(up.wide, at[1], `{id}: the card's width at {at[1]}`)
					eq(up.tall, HomeView.planHeight(width, depth, at[1], 1), `{id}: the room's shape at {at[1]}`)
				end
				-- iPhone 7 and iPhone 17 Pro, the bigger sideways phone
				for _, at in { { 351, 231 }, { 375, 231 }, { 413, 236 } } do
					local L = HomeView.planLayout(width, depth, at[1], at[2], places)
					eq(L.beside, true, `{id}: names beside at {at[1]}`)
					ok(L.tall <= at[2] - 48, `{id}: all of it on the screen at {at[1]} ({L.tall})`)
					ok(L.wide + 10 + HomeView.NAMES <= at[1], `{id}: room for the names at {at[1]}`)
					ok(math.abs(L.tall / L.wide - width / depth) < 0.01, `{id}: still the room's shape`)
					ok(L.high >= L.down * HomeView.NAME, `{id}: room for {L.down} names down`)
					ok(L.down * 2 >= places, `{id}: in at most two columns`)
				end
			end
		end
		eq(HomeView.planLayout(26, 33, 375, 0, 10).beside, false, "nothing known of the screen yet")
		-- a finger's height on the phone's zoom of 4/3 there
		ok(HomeView.NAME * 4 / 3 >= 44, "each name is big enough to tap")
	end)

	-- (2026-12-23, seen in Studio) number 2 stood on "Bed" and number 3 touched "Desk"
	test("phone Home: the home's own pieces keep their names clear of the places and numbers", function()
		local function over(p: any, o: any): boolean
			return math.min(p.x + p.w, o.x + o.w) - math.max(p.x, o.x) > 1.01
				and math.min(p.y + p.h, o.y + o.h) - math.max(p.y, o.y) > 1.01
		end
		for id, h in Lifestyle.HOMES :: any do
			local b = h.bounds
			local width, depth = b.maxX - b.minX, b.maxZ - b.minZ
			for _, wide in { 185, 212, 234, 260, 330 } do
				local tall = HomeView.planHeight(width, depth, wide, 1)
				local function area(q: any): any
					return { x = q.u * wide, y = q.v * tall, w = q.su * wide, h = q.sv * tall }
				end
				for _, decorations in { false, true } do
					local boxes, replaced = {}, {}
					for i, s in if decorations then h.decor else h.spots do
						boxes[i] = HomeView.planBox(b, s.x, s.z, if decorations then 3.5 else s.w, if decorations then 6 else s.d)
						if not decorations and s.replaces then
							replaced[s.replaces] = true
						end
					end
					local covers = {}
					for _, q in boxes do
						table.insert(covers, area(q))
					end
					for _, p in HomeView.planNumbers(boxes, wide, tall) do
						table.insert(covers, { x = p.x - 12, y = p.y - 12, w = 24, h = 24 })
					end
					for _, k in h.keep do
						if not replaced[k.name] then
							local piece = area(HomeView.planBox(b, k.x, k.z, k.w, k.d))
							local at = HomeView.planLabel(piece, #k.name, covers)
							local what = `{id} {k.name} at {wide}, decorations {decorations}`
							ok(at ~= nil, `{what}: has a name`)
							if at then
								for _, o in covers do
									ok(not over(at, o), `{what}: nothing on it`)
								end
								ok(at.x >= piece.x - 0.01 and at.x + at.w <= piece.x + piece.w + 0.01, `{what}: on the piece across`)
								ok(at.y >= piece.y - 0.01 and at.y + at.h <= piece.y + piece.h + 0.01, `{what}: on the piece down`)
								ok(math.min(at.h, at.w / (#k.name * 0.6)) >= 7, `{what}: readable ({at.w} by {at.h})`)
							end
						end
					end
				end
			end
		end
		eq(HomeView.planLabel({ x = 0, y = 0, w = 10, h = 10 }, 3, { { x = -1, y = -1, w = 20, h = 20 } }), nil, "all covered")
		local bed = HomeView.planLabel({ x = 0, y = 0, w = 100, h = 60 }, 3, { { x = 60, y = 20, w = 40, h = 24 } })
		eq(bed and bed.w, 60, "of two that fit the name, the roomier")
	end)

	test("phone Home: a number on every place of the plan, none touching, the same as its row (Julie, 2026-12-23)", function()
		local size = HomeView.NUMBER
		local function check(what: string, boxes: { any }, wide: number, tall: number)
			local at = HomeView.planNumbers(boxes, wide, tall)
			eq(#at, #boxes, `{what}: one each`)
			for i, p in at do
				ok(p.x >= size / 2 and p.x <= wide - size / 2, `{what} {i}: inside across`)
				ok(p.y >= size / 2 and p.y <= tall - size / 2, `{what} {i}: inside down`)
				for j = i + 1, #at do
					local apart = math.sqrt((p.x - at[j].x) ^ 2 + (p.y - at[j].y) ^ 2)
					ok(apart >= size, `{what}: {i} and {j} don't touch ({apart})`)
				end
			end
			return at
		end
		for id, h in Lifestyle.HOMES :: any do
			local b = h.bounds
			local width, depth = b.maxX - b.minX, b.maxZ - b.minZ
			for _, wide in { 185, 212, 234, 260, 330 } do
				local tall = HomeView.planHeight(width, depth, wide, 1)
				local spots, decor = {}, {}
				for i, s in h.spots do
					spots[i] = HomeView.planBox(b, s.x, s.z, s.w, s.d)
				end
				for i, d in h.decor do
					decor[i] = HomeView.planBox(b, d.x, d.z, 3.5, 6)
				end
				local at = check(`{id} furniture at {wide}`, spots, wide, tall)
				check(`{id} decorations at {wide}`, decor, wide, tall)
				-- each number is on its own place, or reaches it
				for i, p in at do
					local q = spots[i]
					local dx = math.max(q.u * wide - p.x, 0, p.x - (q.u + q.su) * wide)
					local dy = math.max(q.v * tall - p.y, 0, p.y - (q.v + q.sv) * tall)
					ok(math.sqrt(dx * dx + dy * dy) < size / 2, `{id}: {h.spots[i].name}'s number is on it`)
				end
			end
		end
		-- places on top of each other still get a number each
		local same = {}
		for i = 1, 6 do
			same[i] = { u = 0.4, v = 0.4, su = 0.1, sv = 0.1 }
		end
		check("six in one place", same, 212, 166)
		eq(#HomeView.planNumbers({}, 212, 166), 0, "no places")
		-- the plan and the list number a place the same way, and a row is 44 points on the small phone
		local src = require("@lune/fs").readFile("src/client/Controllers/HomeApp.luau")
		ok(src:find("for n, s in h.spots do", 1, true) ~= nil, "the plan counts the spots in order")
		ok(src:find("placeRow(body, 3 + i, i, s, true)", 1, true) ~= nil, "and so does the list")
		ok(src:find("for n, d in h.decor do", 1, true) ~= nil, "decorations: the plan")
		ok(src:find("placeRow(body, 3 + i, i, d, false)", 1, true) ~= nil, "decorations: the list")
		-- no names on the plan's places: only in the list beside it
		local _, named = src:gsub("Text = p%.place%.name", "")
		eq(named, 1, "one place writes them")
		ok(src:find("Text = p%.place%.name,[^}]-Parent = name,") ~= nil, "in the names beside the plan")
		ok(src:find("local name = make%(\"TextButton\", {[^}]-Parent = beside,") ~= nil, "which stand beside it")
		local row = tonumber(src:match("local function placeRow.-Size = UDim2%.new%(1, 0, 0, (%d+)%)"))
		ok(row ~= nil and row * 0.665 >= 44, `a row for a finger ({row})`)
	end)

	test("phone L6 Home: only the player's homes are theirs; homes with a level show locked", function()
		local homes = table.clone(Lifestyle.HOMES :: any)
		for id, h in fx.home.homes do
			homes[id] = h
		end
		local mine = HomeView.owned(homes, Lifestyle.FIRST_HOME, nil)
		eq(#mine, 1, "only the studio, however many homes there are")
		local moved = HomeView.owned(homes, Lifestyle.FIRST_HOME, "FixtureApartment")
		eq(#moved, 2, "the studio and where they live")
		eq(moved[2].id, "FixtureApartment", "the current home second")
		eq(#HomeView.owned(homes, Lifestyle.FIRST_HOME, "Nowhere"), 1, "an unknown current home is left out")
		for level = 1, 60 do
			local list = HomeView.upcoming(homes, mine, level)
			eq(#list, 3, `three coming at Level {level}`)
			eq(list[1].home.id .. list[2].home.id .. list[3].home.id, "FixtureTownhouseFixtureHouseFixtureSummitHouse", "by level")
			eq(HomeView.upcomingText(list[1]), if level >= 14 then "Coming soon" else "🔒 Level 14", `townhouse at {level}`)
			eq(HomeView.upcomingText(list[3]), if level >= 60 then "Coming soon" else "🔒 Level 60", `level 60 home at {level}`)
			for _, u in list do
				eq((u :: any).price, nil, "no price")
				eq(u.home.id ~= "FixtureApartment" and u.home.id ~= "FixtureBare", true, "no level: not shown")
			end
		end
		local livingThere = HomeView.upcoming(homes, HomeView.owned(homes, Lifestyle.FIRST_HOME, "FixtureTownhouse"), 20)
		eq(#livingThere, 2, "the home they live in is never coming")
		local town = fx.home.homes.FixtureTownhouse :: any
		eq(table.concat(HomeView.labels(town, Districts.HOME), ","), "Townhome,Westbridge", "type and district")
		eq(HomeView.shared(town), false, "a townhome is a home of one's own")
		eq(HomeView.shared(fx.home.homes.FixtureApartment :: any), true, "an apartment is shared")
		eq(
			HomeView.restoreText(town),
			"Puts every piece away (you keep them all) and brings back the townhome's own bed, desk and rug.",
			"its own pieces"
		)
		eq(HomeView.restoreText(fx.home.homes.FixtureHouse :: any), "Puts every piece away (you keep them all).", "none")
		eq(
			HomeView.planKey(fx.home.homes.FixtureHouse :: any),
			"Gold: the front door. Grey: the house's own furniture. Tap a number to furnish it.",
			"a house's key"
		)
		local bare = fx.home.homes.FixtureBare :: any
		eq(table.concat(HomeView.labels(bare, Districts.HOME), ","), "Studio,Maplewood", "without D4: as before")
		eq(HomeView.districtName(fx.home.homes.FixtureSummitHouse :: any, Districts.HOME), "FixtureSummit", "Level 60's")
		-- Residential (2026-12-20): a home's level is `level`, like Lifestyle's bought things; the old
		-- name `unlockLevel` is never read, and a price never shows.
		local oldName = { FixtureOldName = { id = "FixtureOldName", name = "Fixture Old Name", unlockLevel = 14 } }
		eq(#HomeView.upcoming(oldName :: any, {}, 1), 0, "unlockLevel is not a home's level")
		local priced = { FixturePriced = { id = "FixturePriced", name = "Fixture Priced", level = 14, price = 900 } }
		local p = HomeView.upcoming(priced :: any, {}, 1)
		eq(#p == 1 and HomeView.upcomingText(p[1]), "🔒 Level 14", "the level, never the price")
	end)

	test("phone L8 Messages: the inbox names the districts the player has reached", function()
		local today = "Maplewood's residents, shops and the Community Center write to you here as you work around town."
		for level = 1, 10 do
			local names = MessagesView.reached(Districts, level)
			eq(table.concat(names, ","), "Maplewood", `Level {level}`)
			eq(MessagesView.emptyText(names), today, `as before at Level {level}`)
		end
		for level = 11, 60 do
			eq(table.concat(MessagesView.reached(Districts, level), ","), "Maplewood,Westbridge", `Level {level}`)
		end
		eq(
			MessagesView.emptyText(MessagesView.reached(Districts, 11)),
			"Residents, shops and businesses in Maplewood and Westbridge write to you here as you work around town.",
			"two districts"
		)
		for level = 1, 60 do
			local expected = {}
			for _, name in fx.districtOrder do
				if fx.districts[name].unlockLevel <= level then
					table.insert(expected, name)
				end
			end
			eq(table.concat(MessagesView.reached(fx.districts, level), ","), table.concat(expected, ","), `samples at {level}`)
		end
		eq(
			MessagesView.joined(MessagesView.reached(fx.districts, 60)),
			"Maplewood, Westbridge, FixtureHills, FixtureSummit and FixtureHarbor",
			"five, in the phone's order"
		)
		eq(MessagesView.joined({}), "", "none")
		eq(MessagesView.emptyText({}), "Residents, shops and the Community Center write to you here as you work around town.", "none reached")
		eq(MessagesView.footer(Districts.districtOf(nil)), "Messages from Maplewood can't be replied to.", "as before")
		eq(MessagesView.footer(Districts.districtOf("Westbridge")), "Messages from Westbridge can't be replied to.", "Westbridge")
		eq(MessagesView.footer(nil), "These messages can't be replied to.", "no district")
	end)

	test("phone L8 Messages: Directions reach a shop by its path; the Wallet and Home buttons", function()
		local shops = fx.messages.shops
		local path, name = MessagesView.shopPath(shops, "FixtureWarehouseShop")
		eq(table.concat(path :: { string }, "/"), "Westbridge/CommercePark/FixtureSupply", "D5: its path")
		eq(name, "Fixture Supply", "and its name")
		path = MessagesView.shopPath(shops, "FixtureMainStreetShop")
		eq(table.concat(path :: { string }, "/"), "MainStreet/FixtureBooks", "without a path: MainStreet[place]")
		eq(MessagesView.shopPath(shops, "FixtureNowhere"), nil, "neither: nil")
		eq(MessagesView.shopPath(shops, "Unknown"), nil, "unknown: nil")
		-- every shop the game has today is reached as before (a PLACES entry, or its own path)
		for id, shop in MessagesConfig.SHOPS do
			local known = (MessagesConfig.PLACES :: any)[id] ~= nil or MessagesView.shopPath(MessagesConfig.SHOPS :: any, id) ~= nil
			ok(known or shop.place == nil, `{id}: Directions as before`)
		end
		eq(MessagesConfig.BUTTON_APPS.Bank, true, "D5: a button may open the Wallet")
		eq(MessagesConfig.BUTTON_APPS.Home, true, "D5: and Home")
		local src = require("@lune/fs").readFile("src/client/Controllers/MessagesApp.luau")
		ok(src:find('b.Kind == "OpenApp" and Messages.BUTTON_APPS[b.Target]', 1, true) ~= nil, "buttons follow BUTTON_APPS")
		ok(src:find("MessagesView.shopPath(Messages.SHOPS", 1, true) ~= nil, "Directions fall back to the shop's path")
		ok(src:find("(Messages.PLACES :: any)[id]", 1, true) ~= nil, "PLACES first, as before")
	end)

	test("phone L4–L8: no level number or district name is typed into the four apps", function()
		local fs = require("@lune/fs")
		local files = {
			"src/client/Controllers/GarageApp.luau",
			"src/client/Controllers/SkillsApp.luau",
			"src/client/Controllers/HomeApp.luau",
			"src/client/Controllers/MessagesApp.luau",
			"src/shared/Util/Garage.luau",
			"src/shared/Util/SkillsView.luau",
			"src/shared/Util/HomeView.luau",
			"src/shared/Util/MessagesView.luau",
		}
		local names = { "Cedarbrook", "Brookhaven" }
		for name in Districts do
			table.insert(names, name)
		end
		for _, file in files do
			local code = {}
			for line in string.gmatch(fs.readFile(file), "[^\n]+") do
				local bare = line:gsub("%-%-.*$", "")
				table.insert(code, bare)
			end
			local text = table.concat(code, "\n")
			for _, name in names do
				eq(text:find(name, 1, true), nil, `{file}: "{name}" comes from config`)
			end
			eq(text:match("[Ll]evel %d"), nil, `{file}: no level number in its text`)
			eq(text:match("[Ll]evel[%w%.%(%)]*%s*[<>]=?%s*%d"), nil, `{file}: no level compared with a number`)
		end
	end)

	test("phone L4–L8: sample entries live only in the test fixture", function()
		local fs = require("@lune/fs")
		local ids = {}
		local function collect(t: any)
			for k, v in t do
				if type(k) == "string" and k:match("^Fixture") then
					ids[k] = true
				end
				if type(v) == "string" and v:match("^Fixture") then
					ids[v] = true
				elseif type(v) == "table" then
					collect(v)
				end
			end
		end
		collect(fx)
		ok(next(ids) ~= nil, "the fixture has sample ids")
		local function scan(dir: string)
			for _, name in fs.readDir(dir) do
				local path = `{dir}/{name}`
				if fs.isDir(path) then
					scan(path)
				elseif name:match("%.luau$") then
					local text = fs.readFile(path)
					for id in ids do
						eq(text:find(id, 1, true), nil, `{path} holds the sample "{id}"`)
					end
				end
			end
		end
		scan("src")
	end)
end

-- (Julie's Level 11 and 12 playtest, 2026-12-20) Gameplay's fixes: the repeat rule, the busy
-- customer's trim, the panes in turn, the details' cars.
test("playtest 2026-12-20, section 3: no customer three times in 10 minutes, nor the same job twice", function()
	local offer = { npcId = "Delgado", jobId = "ExteriorDetail", siteId = "x" }
	local other = { npcId = "Delgado", jobId = "ContractDetail", siteId = "y" }
	eq(Calls.heldBack(offer, {}, 1000), false, "nothing rung yet")
	local recent = { { npcId = "Delgado", jobId = "ExteriorDetail", at = 900 }, { npcId = "Ortiz", jobId = "ProduceRackSweep", at = 800 } }
	eq(Calls.heldBack(offer, recent, 1000), true, "the last caller")
	recent = { { npcId = "Ortiz", jobId = "ProduceRackSweep", at = 950 }, { npcId = "Delgado", jobId = "ExteriorDetail", at = 900 } }
	eq(Calls.heldBack(offer, recent, 1000), true, "the same job within 10 minutes")
	eq(Calls.heldBack(other, recent, 1000), false, "his other job: one call of his in 10 minutes")
	eq(Calls.heldBack(offer, recent, 1000 + 600), false, "10 minutes on, the same job again")
	recent = {
		{ npcId = "Ortiz", jobId = "ProduceRackSweep", at = 990 },
		{ npcId = "Delgado", jobId = "ContractDetail", at = 900 },
		{ npcId = "Becker", jobId = "StorefrontWindows", at = 800 },
		{ npcId = "Delgado", jobId = "ExteriorDetail", at = 700 },
	}
	eq(Calls.heldBack(offer, recent, 1000), true, "two of his in 10 minutes: no third")
	eq(Calls.heldBack(offer, recent, 1301), false, "once the first is 10 minutes old")
	eq(Calls.heldBack(other, recent, 1301), true, "but not the job he rang about 7 minutes ago")
	eq(Calls.REPEAT_WINDOW_SECONDS == 600 and Calls.CUSTOMER_IN_WINDOW == 2 and Calls.ASSIGNMENT_IN_WINDOW == 1, true, "the window")
	local cs = fs.readFile("src/server/Services/CallService.luau")
	eq(cs:find("table.insert(s.calls, 1, { jobId = jobId, npcId = npcId, at = os.clock() })", 1, true) ~= nil, true, "each call's time is kept")
	eq(cs:find("now = os.clock(),", 1, true) ~= nil, true, "the pick knows the time")
end)

test("playtest 2026-12-20, section 3: a busy customer's biggest shares are trimmed first", function()
	-- three own jobs (a whole share each) and a shared one (an eighth), held to 1.5 in all
	local out = Calls.trimTo({ 1, 1, 1, 0.125 }, { 1, 1, 1, 1 }, 1.5)
	local total = 0
	for _, w in out do
		total += w
	end
	eq(math.abs(total - 1.5) < 1e-9, true, "they add up to the limit")
	eq(out[4], 0.125, "the shared job keeps its share")
	eq(math.abs(out[1] - (1.5 - 0.125) / 3) < 1e-9, true, "the own jobs share the rest")
	-- the rotation's factors stay: a job rung less keeps more
	out = Calls.trimTo({ 1, 1 }, { 2, 1 }, 1.5)
	eq(math.abs(out[1] - 1) < 1e-9 and math.abs(out[2] - 0.5) < 1e-9, true, "the factors stay")
end)

test("playtest 2026-12-20, section 3: a building's panes in groups, taken in turn", function()
	-- ten panes in a row, 1 apart, 20 spots each; 90 spots a job: groups of 4, 4 and 2 (left out)
	local spots, distances = {}, {}
	for i = 1, 10 do
		spots[i], distances[i] = 20, i
	end
	local groups = Windows.groups(spots, distances, function(a, b)
		return math.abs(a - b)
	end, 90)
	eq(#groups, 2, "two groups (the last, half the size, is left out)")
	eq(table.concat(groups[1], ","), "1,2,3,4", "the front's first")
	eq(table.concat(groups[2], ","), "5,6,7,8", "then the next ones")
	eq(#Windows.groups({ 20, 20 }, { 1, 2 }, function(a, b)
		return math.abs(a - b)
	end, 90), 1, "a small building: one group, as before")
	local js = fs.readFile("src/server/Services/JobService.luau")
	eq(js:find("site.turn = (site.turn or 0) + 1", 1, true) ~= nil, true, "each job takes the next group")
	eq(js:find("rotatingSlots[key] = true", 1, true) ~= nil, true, "Mrs. Foster's two places take turns")
end)

test("playtest 2026-12-20: detailing goes by its cars (2 at Level 11 to 5 at Level 14)", function()
	local Detailing = require("../src/shared/Config/Detailing")
	local WorkSites = require("../src/shared/Config/WorkSites")
	eq(Detailing.carsFor(10), nil, "nothing below Level 11")
	eq(Detailing.carsFor(11), 2, "2 at Level 11")
	eq(Detailing.carsFor(12), 3, "3 at Level 12")
	eq(Detailing.carsFor(13), 4, "4 at Level 13")
	eq(Detailing.carsFor(14), 5, "5 at Level 14")
	eq(Detailing.carsFor(30), 5, "5 is the cap")
	-- (QA's pre-save Play, 2026-12-21) no vehicle more than an SUV's work
	eq(Detailing.MAX_SPOTS_PER_CAR, 20, "an SUV's 20 spots a step")
	eq(Detailing.widerGap(1.8, 67, 0.3), nil, "an SUV's 67 places (20 spots): as before")
	eq(Detailing.widerGap(1.8, 47, 0.3), nil, "a sedan's 47 places (14 spots): as before")
	local wider = Detailing.widerGap(1.8, 120, 0.3) :: number
	eq(wider ~= nil and math.abs(wider - 1.8 * math.sqrt(36 / 20)) < 1e-9, true, "a fleet truck's 36 spots: further apart")
	eq(wider ~= nil and math.floor(120 * (1.8 / wider) ^ 2 * 0.3 + 0.5) <= 20, true, "about an SUV's spots after")
	eq(Detailing.widerGap(2, 25, 1) ~= nil, true, "every place a spot (coverage 1): 25 is over")
	local last = 0
	for _, size in Detailing.sizes() do
		local s = size.estimatedSeconds
		eq(s >= 70 and s <= 300, true, `{size.cars} cars: {s} s, within the framework's 70 s to 5 minutes`)
		eq(size.pay, math.floor(125 * s / 60 / 5 + 0.5) * 5, `{size.cars} cars: $125 a minute`)
		eq(size.xp, math.floor(70 * (s + 25) / 60 * 1.1 / 5 + 0.5) * 5, `{size.cars} cars: the framework's XP`)
		eq(size.pay > last, true, `{size.cars} cars pay more than fewer`)
		eq(size.minSeconds < Detailing.measured(size.cars), true, `{size.cars} cars: a steady player never waits`)
		last = size.pay
		for _, jobId in { "ExteriorDetail", "LotDetail", "ShowroomDetail", "ServiceDetail", "CollectionDetail", "FleetDetail", "ContractDetail" } do
			local pay, xp, seconds = DogWalks.terms(Jobs[jobId], size.cars)
			eq(pay == size.pay and xp == size.xp and seconds == s, true, `{jobId}, {size.cars} cars: its terms`)
			eq(Skills.awardFor(Jobs[jobId], size.cars).AutomotiveCare, size.skills.AutomotiveCare, `{jobId}, {size.cars} cars: its skill XP`)
		end
	end
	-- every manager's lot, and the contract details on the companies that hired the Spa
	local fleets = {}
	for _, site in WorkSites.LIST do
		if site.fleet then
			fleets[`{site.address}|{site.jobId}`] = site.fleet
			for _, business in site.fleet do
				eq(Detailing.LOTS[business] ~= nil, true, `{business}'s lot is known`)
			end
		end
	end
	for id, npc in NPCs do
		for _, jobId in npc.jobs do
			if Jobs[jobId] and Jobs[jobId].carSizes then
				eq(fleets[`{npc.address}|{jobId}`] ~= nil, true, `{id}'s {jobId} has its cars`)
			end
		end
		for _, jobId in npc.jobs do
			if Calls.familyOf(jobId) == "DealerDetails" then
				local fleet = fleets[`{npc.address}|{jobId}`]
				eq(fleet and #fleet == 1 and fleet[1] == npc.address, true, `{id}: their own lot`)
			end
		end
	end
	eq(table.concat(fleets["Precision Auto Spa|ContractDetail"], ","), table.concat(Detailing.CONTRACT_LOTS, ","), "the contract lots")
	-- held when it rings, paid by the cars it took, shown on the card
	local cs = fs.readFile("src/server/Services/CallService.luau")
	eq(cs:find("local cars = JobService.chooseCars(", 1, true) ~= nil, true, "a detail's cars are held when it rings")
	eq(cs:find("and JobService.carsReady(player, siteId)", 1, true) ~= nil, true, "offered only with cars free")
	local js = fs.readFile("src/server/Services/JobService.luau")
	eq(js:find("elseif job.carModels and def.carSizes then #job.carModels", 1, true) ~= nil, true, "paid by its cars")
	eq(js:find("positions, faces = layoutCarSpots(site, step, job.carModels)", 1, true) ~= nil, true, "every car's spots")
	-- (Gameplay's Studio check, slot 12u, 2026-12-21) the spots go on the paint, never on a bigger
	-- vehicle's invisible CabCollider or BedCollider; and a detail takes cars no detail had lately
	eq(js:find("p.Transparency >= 0.99 or p.Name:find(\"Collider$\")", 1, true) ~= nil, true, "only what can be seen")
	eq(js:find("detailedAt[car] = os.clock()", 1, true) ~= nil, true, "each detail's cars are noted")
	eq(js:find("if not detailedLately(car) then", 1, true) ~= nil, true, "the first car is one not done lately")
	eq(js:find("pendingCars[player] = nil -- (QA", 1, true) ~= nil, true, "a leaving player's held cars are let go")
	eq(js:find("if site.car and fromSide > work.reach + work.ahead then", 1, true) ~= nil, true, "no roof spot out of reach")
	eq(
		js:find("local wider = if site.car then Detailing.widerGap(gap, #cells, work.coverage) else nil", 1, true) ~= nil,
		true,
		"a big library vehicle's spots further apart (Maplewood's car as before)"
	)
	local pc = fs.readFile("src/client/Controllers/PhoneController.luau")
	eq(pc:find("elseif cars then `{job.displayName} · {cars} cars`", 1, true) ~= nil, true, "the card shows the cars")
end)

test("playtest 2026-12-20, section 4: nothing laid out under a vehicle or up on something", function()
	local js = fs.readFile("src/server/Services/JobService.luau")
	eq(js:find("local SPOT_HEADROOM = 4.5", 1, true) ~= nil, true, "head height kept clear")
	eq(js:find("d:GetAttribute(\"Vehicle\") ~= nil or (type(asset) == \"string\" and asset:find(\"Trailer\") ~= nil)", 1, true) ~= nil, true, "parked vehicles and trailers")
	eq(js:find("and not underHidden(top.Position, near)", 1, true) ~= nil, true, "colliders that take no queries")
	eq(js:find("down.RespectCanCollide = true", 1, true) ~= nil, true, "a piece goes down onto what a player walks on")
end)

-- Closed work areas (Julie, 2026-12-21): a bike or a vehicle stops at the edge, people walk through,
-- and nobody is ever shut in.
do
	local AREA = { { x0 = 0, x1 = 40, z0 = 0, z1 = 30, y = 0 } }
	-- a solid box `w` wide, `l` long, turned `deg`, its middle at x, z
	local function body(x: number, z: number, w: number, l: number, deg: number, y: number?)
		local a = math.rad(deg)
		local ax, az, bx, bz = math.cos(a), math.sin(a), -math.sin(a), math.cos(a)
		local corners = {}
		for _, i in { -0.5, 0.5 } do
			for _, j in { -0.5, 0.5 } do
				for _, h in { 0.5, 6 } do
					table.insert(corners, {
						x = x + ax * w * i + bx * l * j,
						y = (y or 0) + h,
						z = z + az * w * i + bz * l * j,
					})
				end
			end
		end
		return { corners = corners, axes = { { x = ax, z = az }, { x = bx, z = bz } } }
	end

	test("Closed work areas: a vehicle against the barrier isn't let in, at any angle", function()
		eq(WorkArea.passes(AREA, { body(-4, 15, 8, 20, 0) }, false, false), false, "side on, touching")
		eq(WorkArea.passes(AREA, { body(-3.5, 15, 8, 20, 0) }, false, false), false, "pressed half a stud in")
		-- parked at 45 degrees off the corner: the square round it is well inside, the truck isn't
		eq(WorkArea.passes(AREA, { body(-8, -8, 8, 30, 45) }, false, false), false, "across the corner")
		eq(WorkArea.over(AREA[1], body(-8, -8, 8, 30, 45), 0), false, "not over it at all")
		eq(WorkArea.passes(AREA, { body(60, 15, 8, 20, 30) }, false, false), false, "well away")
		-- a rider's body pressed against it
		eq(WorkArea.passes(AREA, { body(-0.5, 15, 2, 2, 20) }, false, false), false, "a rider at the dots")
	end)

	test("Closed work areas: whatever is inside is let out, once", function()
		local inside, halfOut, out =
			body(20, 15, 8, 20, 10), body(-3.5, 15, 8, 20, 0), body(-4.1, 15, 8, 20, 0)
		eq(WorkArea.passes(AREA, { inside }, false, false), true, "found inside")
		eq(WorkArea.passes(AREA, { halfOut }, false, true), true, "over the line as it closes")
		eq(WorkArea.passes(AREA, { halfOut }, true, false), true, "still on its way out")
		eq(WorkArea.passes(AREA, { out }, true, false), false, "out: the pass ends")
		eq(WorkArea.passes(AREA, { out }, false, false), false, "and it's stopped again")
		eq(WorkArea.passes(AREA, { body(20, 15, 8, 20, 0, 30) }, false, false), false, "on a bridge above")
		local narrow = { { x0 = 0, x1 = 2, z0 = 0, z1 = 30, y = 0 } }
		eq(WorkArea.passes(narrow, { body(1, 15, 2, 2, 0) }, false, false), true, "in a narrow area")
	end)

	test("Closed work areas: nobody is shut in behind one (the Spa's turn, Junction's well)", function()
		local behind = { { x0 = 40, x1 = 80, z0 = 0, z1 = 30, y = 0 } } -- a dead end past AREA
		local beyond = body(60, 15, 8, 20, 90)
		eq(WorkArea.passes(AREA, { beyond }, false, true, behind), true, "there as it closes")
		eq(WorkArea.passes(AREA, { beyond }, true, false, behind), true, "or drove on into it, let out")
		eq(WorkArea.passes(AREA, { body(20, 15, 8, 20, 90) }, true, false, behind), true, "back through")
		eq(WorkArea.passes(AREA, { body(-12, 15, 8, 20, 90) }, true, false, behind), false, "out: it ends")
		eq(WorkArea.passes(AREA, { beyond }, false, false, behind), false, "there later, by another way")
		eq(WorkArea.passes(AREA, { beyond }, false, true), false, "only where the ground is named")
	end)

	-- (Studio, 2026-12-23) with CanTouch off too, the path map left the ground out, and trails crossed
	test("Closed work areas: the ground that costs the trail more is one the path map sees", function()
		local source = require("@lune/fs").readFile("src/server/Services/WorkBarrierService.luau")
		assert(source:find("ground.CanTouch = true", 1, true), "touch on, so it's in the path map")
		assert(source:find("ground.CanQuery = false", 1, true), "and still out of every ground and parking check")
		assert(source:find("ground.CanCollide = false", 1, true), "and solid to nobody")
		-- 25 still sent a trail across the rear lane, whose way round is 180 studs longer
		local navigation = require("@lune/fs").readFile("src/client/Controllers/NavigationController.luau")
		local cost = tonumber(navigation:match("WorkArea = (%d+)"))
		assert(cost and cost >= 100, "dear enough to go round, but still a way in")
		-- and a trail already drawn is drawn again as an area closes or opens
		assert(navigation:find("areas.ChildAdded:Connect(changed)", 1, true), "closing")
		assert(navigation:find("areas.ChildRemoved:Connect(changed)", 1, true), "opening")
	end)
	test("Closed work areas: the panels close every side and stand on nothing outside", function()
		local b = AREA[1]
		local panels = WorkArea.panels(b)
		eq(#panels, 4)
		local west, east, north, south = false, false, false, false
		for _, p in panels do
			local x0, x1, z0, z1 = p.x - p.sx / 2, p.x + p.sx / 2, p.z - p.sz / 2, p.z + p.sz / 2
			eq(x0 >= b.x0 and x1 <= b.x1 and z0 >= b.z0 and z1 <= b.z1, true, "inside the box")
			eq(p.y + p.sy / 2, b.y + WorkArea.HEIGHT, "its top")
			eq(p.y - p.sy / 2, b.y - WorkArea.BELOW, "its foot")
			west = west or (x0 == b.x0 and p.sz == 30)
			east = east or (x1 == b.x1 and p.sz == 30)
			north = north or (z0 == b.z0 and p.sx == 40)
			south = south or (z1 == b.z1 and p.sx == 40)
		end
		eq(west and east and north and south, true, "all four")
		eq(WorkArea.boxOk(b), true)
		eq(WorkArea.boxOk({ x0 = 5, x1 = 0, z0 = 0, z1 = 9, y = 0 }), false, "back to front")
		eq(WorkArea.boxOk({ x0 = 0, x1 = 9, z0 = 0, z1 = 9 }), false, "no ground")
		eq(WorkArea.contains(AREA, 20, 3, 15, 0), true)
		eq(WorkArea.contains(AREA, -1, 3, 15, 0), false)
		eq(WorkArea.contains(AREA, -1, 3, 15, 2), true, "within the margin")
		eq(VehicleRules.message("WorkArea") ~= "Not right now", true, "a reason to show")
	end)
end

-- (Level 13, docs/gameplay/LEVEL_13_PLAN.md) The six Level 11 businesses' one inside job and one
-- outside job each, the four Level 12 businesses' and Town Hall's, the two homes', the five dealers' and
-- the Academy's, and the Commons' lawns: who calls, what it takes the place of, and the places on its
-- round after its own.
local THIRTEEN = {
	HarvestInside = {
		npc = "Becker",
		family = "Inside",
		older = { "HarvestCrossAisleSweep", "StorefrontWindows", "HarvestLotCleanup" },
		round = { "StorefrontWindows", "HarvestLotCleanup" },
	},
	ProduceInside = {
		npc = "Ortiz",
		family = "Inside",
		older = { "ProduceRackSweep", "ProduceWindows" },
		round = { "ProduceWindows", "ProduceLotCleanup" },
	},
	JunctionInside = {
		npc = "Hayes",
		family = "Inside",
		older = { "WarehouseSweep", "JunctionOfficeWindows", "JunctionTruckCourtCleanup" },
		round = { "JunctionOfficeWindows", "JunctionTruckCourtCleanup" },
	},
	SawyerInside = {
		npc = "Sawyer",
		family = "Inside",
		older = { "SawyerStoreSweep", "YardCleanup" },
		round = { "YardCleanup" },
	},
	TravelCenterInside = {
		npc = "Dawson",
		family = "Restrooms",
		older = { "TruckStopCleaning", "TravelCenterWindows" },
		round = { "TruckStopRestrooms", "TravelCenterWindows" },
	},
	SpaInside = {
		npc = "Delgado",
		family = "Inside",
		older = { "SpaWindows" },
		round = { "SpaWindows", "SpaPayLaneCleanup" },
	},
	HarvestGrounds = {
		npc = "Becker",
		family = "Outside",
		older = { "HarvestStripLeaves", "HarvestApronWashNorth", "HarvestApronWashSouth" },
		round = { "HarvestApronWash" },
	},
	ProduceGrounds = {
		npc = "Ortiz",
		family = "Outside",
		older = { "FrontageLeaves", "ProduceForecourtWash" },
		round = { "ProduceForecourtWash" },
	},
	JunctionGrounds = {
		npc = "Hayes",
		family = "Outside",
		older = { "JunctionForecourtLeaves", "JunctionApronWash" },
		round = { "JunctionApronWash" },
	},
	SawyerGrounds = {
		npc = "Sawyer",
		family = "Outside",
		older = {
			"SawyerForecourtLeaves",
			"SawyerCarParkWashNorth",
			"SawyerCarParkWashSouth",
			"SawyerApronWash",
		},
		round = { "SawyerCarParkWash", "SawyerApronWash" },
	},
	TravelCenterGrounds = {
		npc = "Dawson",
		family = "Outside",
		older = { "ForecourtWash", "TruckParkingCleanupA" },
		round = { "TruckParkingCleanupA" },
	},
	StarLaundryInside = {
		npc = "Chen",
		family = "Inside",
		older = { "StarLaundrySweep" },
		round = { "StarLaundryWindows", "StarEastLotCleanup" },
	},
	BrightwaterInside = {
		npc = "Vasquez",
		family = "Inside",
		older = { "BrightwaterSweep" },
		round = { "BrightwaterWindows", "BrightwaterLotCleanup" },
	},
	LakesideInside = {
		npc = "Parker",
		family = "Inside",
		older = { "LakesideSweep" },
		round = { "LakesideWindows", "LakesideYardCleanup" },
	},
	CopperSpoonInside = {
		npc = "Moretti",
		family = "Inside",
		older = { "CopperSpoonSweep" },
		round = { "CopperSpoonWindows", "SpoonLotCleanup" },
	},
	TownHallInside = { npc = "Bennett", family = "Sweeping", older = { "TownHallSweep" }, round = {} },
	StarLaundryGrounds = { npc = "Chen", family = "Outside", older = {}, round = { "StarApronWash" } },
	BrightwaterGrounds = { npc = "Vasquez", family = "Outside", older = {}, round = { "LinenApronWash" } },
	LakesideGrounds = { npc = "Parker", family = "Outside", older = {}, round = { "LakesideApronWash" } },
	CopperSpoonGrounds = { npc = "Moretti", family = "Outside", older = {}, round = { "SpoonCourtWash" } },
	TownHallGrounds = {
		npc = "Bennett",
		family = "Outside",
		older = { "TownHallForecourtLeaves", "TownHallPorticoWash" },
		round = { "TownHallPorticoWash", "TownHallWindows" },
	},
	WillowYardDriveOne = {
		npc = "Chen",
		family = "Garden",
		older = { "WillowYardOne" },
		round = { "WillowBedsOne", "WillowDriveOne" },
	},
	WillowYardDriveTwo = {
		npc = "Vasquez",
		family = "Garden",
		older = { "WillowYardTwo" },
		round = { "WillowBedsTwo", "WillowDriveTwo" },
	},
	CommercialMotorsInside = {
		npc = "Turner",
		family = "Sweeping",
		older = {},
		round = { "CommercialMotorsWindows" },
	},
	CollisionInside = { npc = "Jensen", family = "Sweeping", older = {}, round = { "CollisionWindows" } },
	AutoServiceInside = { npc = "Ellis", family = "Sweeping", older = {}, round = { "AutoServiceWindows" } },
	EconomyInside = { npc = "Young", family = "Sweeping", older = {}, round = { "EconomyWindows" } },
	PremierInside = { npc = "Quinn", family = "Sweeping", older = {}, round = { "PremierMapleLeaves" } },
	AcademyInside = { npc = "Ingram", family = "Sweeping", older = {}, round = { "AcademyWindows" } },
	EventLawnSouthwest = { npc = "Tran", family = "Lawn", older = {}, round = { "EventLawnPathWest" } },
	EventLawnSoutheast = { npc = "Tran", family = "Lawn", older = {}, round = { "EventLawnPathEast" } },
	SouthGreen = { npc = "Tran", family = "Lawn", older = {}, round = { "LakePathSouth" } },
}
test("Level 13's 32 new jobs: off, priced by the framework, each in place of its older jobs", function()
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end
	-- off: levels stop at 12, and nothing of it is offered
	eq(Levels.LEVEL_13, false, "Level 13 is off")
	eq(Levels.MAX_LEVEL == 12 and #Levels.XP_TO_NEXT == 11, true, "levels stop at 12")
	local n, replaced = 0, 0
	for jobId, want in THIRTEEN do
		n += 1
		local job = Jobs[jobId]
		eq(job ~= nil and job.unlockLevel, 13, `{jobId}: Level 13`)
		eq(job.pending, true, `{jobId}: no call offers it yet`)
		local owners = {}
		for id, npc in NPCs do
			if type(npc) == "table" and npc.id == id and table.find(npc.jobs, jobId) then
				table.insert(owners, id)
			end
		end
		eq(table.concat(owners, ","), want.npc, `{jobId}: only {want.npc} wants it`)
		local npc = NPCs[want.npc]
		eq(npc.needs[jobId] ~= nil and #npc.needs[jobId] > 0, true, `{want.npc} says what {jobId} they need`)
		eq(MessageTexts.FAMILY[jobId], want.family, `{jobId}: its thank-you`)
		eq(MessageTexts.THANKS[want.family] ~= nil, true, `{want.family}: thank-yous`)
		-- the plan's estimate, priced by the framework (one factor, for its steps), until it's timed
		local s = job.estimatedSeconds
		eq(s >= 70 and s <= 300 and s % 15 == 0, true, `{jobId}: 70 s to 5 min, to the nearest 15 s`)
		eq(job.minSeconds < s, true, `{jobId}: its minimum is under its time`)
		eq(job.pay, r5(125 * s / 60), `{jobId}: pay by the framework`)
		local factor = if #job.steps > 1 then 1.1 else 1 -- (Town Hall's sweep is one step)
		eq(job.xp, r5(70 * (s + 25) / 60 * factor), `{jobId}: XP by the framework`)
		local main = 0
		for skill, amount in job.skills do
			main += if skill == "CustomerService" then 0 else amount
		end
		eq(main, r5(50 * s / 60), `{jobId}: its skills by the framework`)
		eq(job.skills.CustomerService, 10, `{jobId}: Customer Service 10`)
		-- what it takes the place of, all the same customer's
		for _, older in want.older do
			replaced += 1
			eq(Jobs[older].outgrownBy, jobId, `{older}: stops for {jobId}`)
			eq(table.find(npc.jobs, older) ~= nil, true, `{older}: {want.npc}'s too`)
			eq(Calls.outgrown(Jobs[older], { [jobId] = true }, Jobs), true, `{older}: no call with {jobId} on`)
			eq(Calls.outgrown(Jobs[older], {}, Jobs), false, `{older}: rings until then`)
		end
	end
	eq(n, 32, "32 jobs, the plan's list")
	eq(replaced, 35, "in place of 35 older ones")
	for id, job in Jobs do
		local by = job.outgrownBy
		if by and THIRTEEN[by] then
			eq(table.find(THIRTEEN[by].older, id) ~= nil, true, `{id}: on {by}'s list`)
		end
	end
	eq(Jobs.ProduceLotCleanup.outgrownBy, "CarTrunkOrders", "the west lot's cleanup had stopped already")
	eq(Calls.splitFor(13) and Calls.splitFor(13).share, 0.85, "85% of calls from Westbridge")
	eq(Calls.splitFor(12) and Calls.splitFor(12).share, 0.7, "70% before it")
end)
test("Level 13's 32 new jobs: their older jobs' own places, all held, closed one at a time", function()
	local WorkSites = require("../src/shared/Config/WorkSites")
	local BASE = {
		Mower = "GroundsMowing",
		Rake = "GroundsGardening",
		Trowel = "GroundsGardening",
		WateringCan = "GroundsGardening",
		Hands = "GroundsGardening",
		Blower = "LeafBlowing",
		Broom = "FloorSweeping",
		Washer = "WindowCleaning",
		Squeegee = "WindowCleaning",
		PressureWasher = "PressureWashing",
		TrashBag = "GroundsCleanup",
	}
	-- a job's or place's work area at an address, as JobService finds it by its kind
	local function ground(id: string, kind: string, address: string): string?
		-- a lawn, or a customer's home with its beds and its driveway (Config/WorkSites)
		for _, entry in WorkSites.LIST do
			if entry.address == address and (entry.jobId == id or entry.beds == id or entry.drive == id) then
				return entry.property or entry.home or address
			end
		end
		if kind == "FloorSweeping" then
			local place, own = Floors.placeFor(id, address)
			return if own then Floors.jobProperty(id, address, place :: any) else place and Floors.property(address)
		elseif kind == "LeafBlowing" then
			local place, own = Leaves.placeFor(id, address)
			return if own then Leaves.jobProperty(id, address, place :: any) else place and address
		elseif kind == "PressureWashing" then
			local place, own = Leaves.washFor(id, address)
			return if own then Leaves.jobProperty(id, address, place :: any) else place and address
		elseif kind == "WindowCleaning" then
			local building, own = Windows.buildingFor(id, address)
			return if own then own.ground else building and address
		end
		local places = Grounds.placesFor(id, address)
		return places and places[1].name
	end
	local function stepKind(step: any): string
		return if step.from and Floors.BY_JOB[step.from] then "FloorSweeping" else BASE[step.tool]
	end
	for jobId, want in THIRTEEN do
		local job, address = Jobs[jobId], NPCs[want.npc].address
		local own = ground(jobId, job.like, address)
		eq(own ~= nil, true, `{jobId}: its own site`)
		local held = { [own :: string] = true }
		local round, slots = {}, {}
		for slot in Items.forJob(jobId) do
			slots[slot] = true
		end
		for i, step in job.steps do
			if step.from then
				local kind = stepKind(step)
				local at = ground(step.from, kind, address)
				eq(at ~= nil, true, `{jobId} step {i}: {step.from} is a place at {address}`)
				held[at :: string] = true
				if not table.find(round, step.from) then
					table.insert(round, step.from)
				end
			end
			-- the tools that help this step's kind of work help it
			for slot in Items.forJob(BASE[step.tool] or "") do
				eq(slots[slot], true, `{jobId} step {i}: {BASE[step.tool]}'s {slot}`)
			end
			if step.sameSpotsAs then
				local same = job.steps[step.sameSpotsAs]
				eq(step.sameSpotsAs < i and same.from == step.from, true, `{jobId} step {i}: at an earlier step's spots`)
				-- (the squeegee dries what was washed; the watering can waters what was planted)
				eq(step.tool ~= "Squeegee" or same.tool == "Washer", true, `{jobId} step {i}: washed first`)
			end
			-- its steps are copies, never an older job's own
			for _, older in want.older do
				for _, other in Jobs[older].steps do
					eq(step ~= other, true, `{jobId} step {i}: its own copy`)
				end
			end
		end
		eq(table.concat(round, ","), table.concat(want.round, ","), `{jobId}: its round`)
		-- every older job's area is held, so the two are never worked at once
		for _, older in want.older do
			local at = ground(older, Jobs[older].like, address)
			eq(at ~= nil and held[at] == true, true, `{jobId} holds {older}'s {at}`)
		end
		-- it closes only its steps' places, never its own site for the whole round
		eq(WorkBarriers.forJob(jobId), nil, `{jobId}: no area closed all the way round`)
		for _, older in want.older do
			local closes = WorkBarriers.forJob(older)
			if closes then
				local kept = false
				for _, place in round do
					local area = WorkBarriers.forJob(place)
					for _, b in if area then area.boxes else {} do
						kept = kept
							or (b.x0 <= closes.boxes[1].x0 and b.x1 >= closes.boxes[1].x1 and b.z0 <= closes.boxes[1].z0 and b.z1 >= closes.boxes[1].z1)
					end
				end
				eq(kept, true, `{jobId}: {older}'s ground still closes while it's worked`)
			end
		end
	end
	-- Commerce Park's west side: each wash is inside its closed box, 3 in; The Copper Spoon's service
	-- yard is behind the kitchen, on foot only
	for _, place in { "HarvestApronWash", "StarApronWash", "LinenApronWash", "LakesideApronWash", "SpoonCourtWash" } do
		local closed = WorkBarriers.BY_JOB[place].boxes[1]
		for i, a in Leaves.WASH_BY_JOB[place].areas do
			if place == "SpoonCourtWash" and i == 2 then
				eq(a.x + a.w / 2 <= closed.x0 - 3, true, "the service yard: clear of the court")
				continue
			end
			eq(a.x - a.w / 2 >= closed.x0 + 3 and a.x + a.w / 2 <= closed.x1 - 3, true, `{place} {i}: 3 in, east and west`)
			eq(a.z - a.d / 2 >= closed.z0 + 3 and a.z + a.d / 2 <= closed.z1 - 3, true, `{place} {i}: 3 in, north and south`)
		end
	end
	-- the four lots' litter keeps to its stalls and the paving behind, off the Loop
	for _, place in { "StarEastLotCleanup", "BrightwaterLotCleanup", "LakesideYardCleanup", "SpoonLotCleanup" } do
		for _, a in Grounds.BY_JOB[place][1].areas do
			eq(a.x1 <= -218 and a.x0 >= -572, true, `{place}: between the two lots' aisles`)
		end
	end
	-- the Commons' lawns: clear of the event setup's last tables, and apart; their litter keeps off the
	-- lawns and the cycling loop (z -518 to -512, tools/westbridge-build/Commons.luau)
	do
		local south, lawns = -math.huge, {}
		for _, entry in WorkSites.LIST do
			if entry.address == "Westbridge Commons" then
				lawns[entry.jobId] = entry
			elseif entry.jobId == "EventSetup" then
				for _, mark in (entry.layout :: any).marks do
					south = math.max(south, mark.z)
				end
			end
		end
		local west, east, green = lawns.EventLawnSouthwest, lawns.EventLawnSoutheast, lawns.SouthGreen
		for _, entry in { west, east } do
			local a = entry.areas[1]
			eq(a.z0 >= south + 10, true, `{entry.jobId}: at least 10 from the event's last tables`)
			eq(a.z1 <= -526, true, `{entry.jobId}: inside the gravel path`)
		end
		eq(west.areas[1].x1 <= east.areas[1].x0, true, "the two corners don't meet")
		eq(west.property ~= east.property and east.property ~= green.property, true, "three work areas")
		for _, a in green.areas do
			eq(a.z0 >= -534 and a.z1 <= -518, true, "the south green: between the lake path and the cycling loop")
		end
		for _, place in { "EventLawnPathWest", "EventLawnPathEast", "LakePathSouth" } do
			for _, a in Grounds.BY_JOB[place][1].areas do
				eq(a.z1 <= -522, true, `{place}: off the cycling loop`)
			end
		end
	end
	-- the records room joins the older sweep's own two rooms
	local hall, whole = Floors.BY_JOB.TownHallSweep, Floors.BY_JOB.TownHallInside
	eq(#whole.areas, #hall.areas + 1, "Town Hall: one more room")
	for i, a in hall.areas do
		local b = whole.areas[i]
		eq(a.x0 == b.x0 and a.x1 == b.x1 and a.z0 == b.z0 and a.z1 == b.z1, true, `Town Hall's room {i}: as before`)
	end
	for i, k in hall.keepOut do
		local b = whole.keepOut[i]
		eq(k.x0 == b.x0 and k.x1 == b.x1 and k.z0 == b.z0 and k.z1 == b.z1, true, `Town Hall's counter {i}: still kept out`)
	end
	-- the two halves put together, no more: the wash, and the closed box
	for whole, halves in
		{
			HarvestApronWash = { "HarvestApronWashNorth", "HarvestApronWashSouth" },
			SawyerCarParkWash = { "SawyerCarParkWashNorth", "SawyerCarParkWashSouth" },
		}
	do
		local place = Leaves.WASH_BY_JOB[whole]
		for i, a in place.areas do
			local z0, z1 = math.huge, -math.huge
			for _, half in halves do
				local h = Leaves.WASH_BY_JOB[half]
				local b = h.areas[i]
				eq(b.x == a.x and b.w == a.w and b.y == a.y, true, `{whole}: {half}'s width and height`)
				eq(h.ground, place.ground, `{whole}: {half}'s ground`)
				z0, z1 = math.min(z0, b.z - b.d / 2), math.max(z1, b.z + b.d / 2)
			end
			eq(a.z - a.d / 2 == z0 and a.z + a.d / 2 == z1, true, `{whole}: from one half's edge to the other's`)
		end
	end
	local apron = WorkBarriers.BY_JOB.HarvestApronWash.boxes[1]
	local north, south = WorkBarriers.BY_JOB.HarvestApronWashNorth.boxes[1], WorkBarriers.BY_JOB.HarvestApronWashSouth.boxes[1]
	eq(apron.x0 == north.x0 and apron.x1 == north.x1 and apron.z0 == north.z0, true, "the north half's box")
	eq(north.z1 == south.z0 and apron.z1 == south.z1, true, "and the south half's")
	local lanes = WorkBarriers.BY_JOB.SpaPayLaneCleanup
	eq(lanes, WorkBarriers.BY_JOB.SpaPayLaneWash, "the pay lanes close as for their wash")
	local litter, b = Grounds.BY_JOB.SpaPayLaneCleanup[1], lanes.boxes[1]
	local a = litter.areas[1]
	eq(a.x0 == b.x0 + 3 and a.x1 == b.x1 - 3 and a.z0 == b.z0 + 3 and a.z1 == b.z1 - 3, true, "the litter 3 in")
	eq(litter.name, Leaves.WASH_BY_JOB.SpaPayLaneWash.ground, "never with the wash")
	-- the server: every area held, one closed at a time, the guide and the machine to each place
	local js = fs.readFile("src/server/Services/JobService.luau")
	for _, needle in
		{
			'TrashBag = "GroundsCleanup"', -- a lot's litter as a step
			"for _, area in stepAreas(site) do", -- isFree
			"local hold = stepAreas(sites[siteId])", -- reserve
			"area, key = WorkBarriers.forJob(step.from)", -- closeArea
			"job.closedArea == key and job.closedShape == area", -- two areas under one key are two areas
			"local elsewhere = site ~= nil and job.step > 1 and site ~= stepSite(job, 1)", -- the guide
			"if washerDue(player, job) then",
			"sites[id] = sites[id]", -- a home is one site, whichever of its yard jobs is done
			"placeAt(entry.drive, paving)", -- its driveway and front walk
		}
	do
		eq(js:find(needle, 1, true) ~= nil, true, `JobService: {needle}`)
	end
	local moves = select(2, string.gsub(js, "\n%s*stepBegun%(player, job%)\n", ""))
	eq(moves, 2, "a step moved on by the player, and one that's done")
	-- the screens: a later place's marks one step ahead, never the whole round at once
	local wc = fs.readFile("src/client/Controllers/WorkController.luau")
	eq(wc:find("if SHOWN_FROM_START[step.kind] and not step.from then", 1, true) ~= nil, true, "the job's own from the start")
	eq(wc:find("if ahead and ahead.from and SHOWN_FROM_START[ahead.kind] then", 1, true) ~= nil, true, "then one ahead")
end)

-- (Level 11) A closed work area's markers and its job (Util/WorkZone, Config/WorkBarriers,
-- WorkZoneService, JobService): cones, tape, dots and sign 3 studs in, and open on every end.
test("Closed work areas: cones, tape, dots and sign stand 3 in, round the outside only", function()
	local one = { { x0 = 0, x1 = 40, z0 = 0, z1 = 30, y = 0.2 } }
	local cones, tape = WorkZone.layout(one, WorkArea.MARKERS_IN)
	local inX, inZ = { [3] = true, [37] = true }, { [3] = true, [27] = true }
	local length = 0
	for _, t in tape do
		local d = math.sqrt((t.b.x - t.a.x) ^ 2 + (t.b.z - t.a.z) ^ 2)
		eq(d <= WorkZone.SPACING + 1e-6, true, "cones at most 8 apart")
		length += d
		local onLine = (inX[t.a.x] and inX[t.b.x]) or (inZ[t.a.z] and inZ[t.b.z])
		eq(onLine == true, true, "on the line 3 in")
	end
	eq(math.abs(length - 2 * (34 + 24)) < 1e-6, true, "all the way round")
	eq(#cones, #tape, "a closed ring: one cone a strip")
	for _, c in cones do
		eq(c.y, 0.2, "on the ground")
	end
	local dots = WorkZone.dots(tape)
	eq(#dots > #cones, true, "dots between the cones")
	for _, d in dots do
		local onLine = inX[math.floor(d.x * 1000 + 0.5) / 1000] or inZ[math.floor(d.z * 1000 + 0.5) / 1000]
		eq(onLine == true, true, "a dot on the tape line")
	end
	local sign = WorkZone.sign(one, WorkArea.MARKERS_IN, "E") :: any
	eq(`{sign.at.x} {sign.at.z} {sign.facing.x} {sign.facing.z}`, "37 15 1 0", "the east side, facing out")
	eq((WorkZone.sign(one, WorkArea.MARKERS_IN) :: any).at.z, 27, "the south side if not given")
	local placed = WorkZone.sign(one, WorkArea.MARKERS_IN, "S", 30) :: any
	eq(`{placed.at.x} {placed.at.z}`, "30 27", "at a given place on its side")
	eq((WorkZone.sign(one, WorkArea.MARKERS_IN, "S", 90) :: any).at.x, 37, "kept on the tape line")
	-- two boxes side by side (an L): no tape across where the work goes on, none inside either
	local two = { one[1], { x0 = 40, x1 = 60, z0 = 0, z1 = 10, y = 0.2 } }
	local _, joined = WorkZone.layout(two, WorkArea.MARKERS_IN)
	local round = 0
	for _, t in joined do
		local mx, mz = (t.a.x + t.b.x) / 2, (t.a.z + t.b.z) / 2
		local across = math.abs(mx - 40) < 0.01 and mz > 3 and mz < 7
		eq(across, false, "no tape between the two boxes")
		eq(WorkArea.contains(two, mx, 0.2, mz, 0), true, "inside the area")
		round += math.sqrt((t.b.x - t.a.x) ^ 2 + (t.b.z - t.a.z) ^ 2)
	end
	-- the L's outline 3 in: 54 + 4 + 17 + 20 + 37 + 24
	eq(math.abs(round - 156) < 1e-6, true, `round the outside only ({round})`)
end)

test("Closed work areas: the last 14, their work inside the tape, one at a time where T&L says", function()
	local function key(b: { [string]: number }): string
		return `{b.x0} {b.x1} {b.z0} {b.z1} {b.y}`
	end
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end
	-- (2026-12-23) each one's time in Studio at 60 fps, arrival to the reward, to the nearest 15 s
	local MEASURED = {
		ProduceApronWashNorth = 105, -- 102.4 s
		ProduceApronWashSouth = 105, -- 100.3 s
		HarvestApronWashNorth = 105, -- 101.1 s
		HarvestApronWashSouth = 105, -- 101.1 s
		SawyerApronWash = 75, -- 78.6 s
		JunctionApronWash = 135, -- 135.9 s
		JunctionRearLaneCleanup = 105, -- 98.8 s
		JunctionTruckCourtCleanup = 120, -- 115.5 s
		DieselLaneWashD1 = 105, -- 107.8 s
		DieselLaneWashD2 = 105, -- 107.9 s
		TruckParkingCleanupA = 120, -- 118.6 s
		TruckParkingCleanupB = 90, -- 93.3 s
		SpaPayLaneWash = 90, -- 97.1 s
		SpaVacuumBayWash = 120, -- 114.0 s, the birch bed first
	}
	local n = 0
	for jobId, area in WorkBarriers.BY_JOB do
		if STEP_PLACE[jobId] then
			continue -- (Level 13) only a step's place: its own test
		end
		n += 1
		local job = Jobs[jobId]
		eq(job.unlockLevel == 11 and job.pending == nil, true, `{jobId}: Level 11, measured and offered`)
		local s = job.estimatedSeconds
		eq(s, MEASURED[jobId], `{jobId}: its measured time`)
		eq(
			s >= 70 and s <= 300 and job.minSeconds < s,
			true,
			`{jobId}: 70 s to 5 minutes, its minimum under it`
		)
		-- the framework (approved 2026-12-20): $125 a minute, 70 XP a minute with 25 s for the call
		-- (+10% for several steps), 50 main skill a minute and 10 Customer Service
		eq(job.pay, r5(125 * s / 60), `{jobId}: pay by the framework`)
		local m = if #job.steps >= 2 then 1.1 else 1
		eq(job.xp, r5(70 * (s + 25) / 60 * m), `{jobId}: XP by the framework`)
		local main = 0
		for skill, amount in job.skills do
			main += if skill == "CustomerService" then 0 else amount
		end
		eq(
			main == r5(50 * s / 60) and job.skills.CustomerService == 10,
			true,
			`{jobId}: its skills for its time`
		)
		local b = area.boxes[1]
		local tape = { x0 = b.x0 + 3, x1 = b.x1 - 3, z0 = b.z0 + 3, z1 = b.z1 - 3, y = b.y }
		eq(b.y, 0.2, `{jobId}: the road's height`)
		local wash = Leaves.WASH_BY_JOB[jobId]
		local places = Grounds.BY_JOB[jobId]
		eq((wash ~= nil) ~= (places ~= nil), true, `{jobId}: a wash or a cleanup`)
		local work
		if wash then
			eq(job.like, "PressureWashing")
			-- (measured 2026-12-23) a truck well is two boxes, its floor at -3 and its ramp at the
			-- road's height: together they reach across the box 3 in, each the tape's depth
			work = { x0 = math.huge, x1 = -math.huge, z0 = tape.z0, z1 = tape.z1, y = 0.2 }
			for _, a in wash.areas do
				local well = #wash.areas == 2 and a.y == -3
				eq(a.y == 0.2 or well, true, `{jobId}: the road's height, or a well's floor`)
				eq(a.z - a.d / 2, tape.z0, `{jobId}: the tape's depth`)
				eq(a.z + a.d / 2, tape.z1, `{jobId}: the tape's depth`)
				work.x0 = math.min(work.x0, a.x - a.w / 2)
				work.x1 = math.max(work.x1, a.x + a.w / 2)
			end
		else
			eq(job.like, "GroundsCleanup")
			work = places[1].areas[1]
		end
		eq(key(work), key(tape), `{jobId}: the work is the box 3 in, inside the tape`)
		eq(MessageTexts.FAMILY[jobId] ~= nil, true, `{jobId}: a message family`)
	end
	eq(n, 14, "the last 14")
	-- (measured 2026-12-23) the five dock aprons and Junction's are truck wells: the floor and the ramp
	for _, jobId in
		{
			"ProduceApronWashNorth",
			"ProduceApronWashSouth",
			"HarvestApronWashNorth",
			"HarvestApronWashSouth",
			"SawyerApronWash",
			"JunctionApronWash",
		}
	do
		local areas = Leaves.WASH_BY_JOB[jobId].areas
		eq(#areas, 2, `{jobId}: the well's floor and its ramp`)
		eq(areas[1].y, -3, `{jobId}: the floor first`)
		eq(areas[2].y, 0.2, `{jobId}: then the ramp, at the road's height`)
	end
	-- never closed together: one lock (the shared ground) for each group
	local function lock(jobId: string): string
		local wash = Leaves.WASH_BY_JOB[jobId]
		return if wash then wash.ground else Grounds.BY_JOB[jobId][1].name
	end
	local groups = {
		{ "DieselLaneWashD1", "DieselLaneWashD2" },
		{ "TruckParkingCleanupA", "TruckParkingCleanupB" },
		{ "JunctionApronWash", "JunctionRearLaneCleanup", "JunctionTruckCourtCleanup" },
	}
	for _, group in groups do
		for _, jobId in group do
			eq(lock(jobId), lock(group[1]), `{jobId} waits for {group[1]}`)
		end
	end
	eq(lock("SpaPayLaneWash") ~= lock("SpaVacuumBayWash"), true, "the Spa's two apart")
	-- T&L's ground behind: nobody shut in
	eq(#(WorkBarriers.BY_JOB.JunctionTruckCourtCleanup.behind :: any), 2, "the well and the south strip")
	eq((WorkBarriers.BY_JOB.SpaPayLaneWash.refuses :: any)[1], "SpaCars", "the Spa takes no cars")
	eq((WorkBarriers.BY_JOB.JunctionRearLaneCleanup.refuses :: any)[1], "CourierLane")
	-- (T&L) a second sign on the rear lane, facing the courier lane where vans come in
	local rear = WorkBarriers.BY_JOB.JunctionRearLaneCleanup
	local more = (rear.moreSigns :: any)[1]
	local seen = WorkZone.sign(rear.boxes, WorkArea.MARKERS_IN, more.side, more.along) :: any
	eq(`{seen.at.x} {seen.at.z} {seen.facing.z}`, "-216.5 -863 1", "the rear lane's sign to the courier lane")
end)

test("Closed work areas: every job's boxes sound, and its area opens on every end", function()
	for jobId, area in WorkBarriers.BY_JOB do
		eq(Jobs[jobId] ~= nil or STEP_PLACE[jobId] ~= nil, true, `{jobId}: a job, or a step's place`)
		eq(#area.boxes >= 1, true, `{jobId}: a box`)
		for _, list in { area.boxes, area.behind or {} } do
			for _, b in list do
				eq(WorkArea.boxOk(b), true, `{jobId}: a sound box`)
			end
		end
	end
	local src = fs.readFile("src/server/Services/JobService.luau")
	-- finish (finished, quit, timed out, cancelled) and dropFor (the worker leaving) open it first
	local finish = string.match(src, "local function finish%(.-\nend\n") or ""
	eq(string.find(finish, "openArea(job)", 1, true) ~= nil, true, "finish opens it")
	local drop = string.match(src, "function JobService%.dropFor%(.-\nend\n") or ""
	eq(string.find(drop, "openArea(job)", 1, true) ~= nil, true, "leaving opens it")
	eq(select(2, string.gsub(src, "\n%s*finish%(player", "")) >= 3, true, "every end goes through finish")
	eq(string.find(src, "closeArea(player, job, site)", 1, true) ~= nil, true, "closed as the work starts")
	local zone = fs.readFile("src/server/Services/WorkZoneService.luau")
	eq(string.find(zone, "PlayerRemoving", 1, true) ~= nil, true, "and if the owner leaves, as a backstop")
	-- (T&L's review) the markers stand on the ground under them, the truck wells' floor too
	eq(string.find(zone, "Workspace:Raycast(from", 1, true) ~= nil, true, "each marker finds its ground")
	eq(string.find(zone, "stand(c, (ground(p))", 1, true) ~= nil, true, "the cones on it")
end)

test("Level 13's closed areas: off the roads, clear of every stop and each other", function()
	local ROADS = {
		{ x0 = -412, x1 = -388, z0 = -878, z1 = -456 }, -- the Service Road
		{ x0 = -594, x1 = -572, z0 = -900, z1 = -400 }, -- the Loop, west
	}
	local function meet(a, b): boolean
		return a.x0 < b.x1 and b.x0 < a.x1 and a.z0 < b.z1 and b.z0 < a.z1
	end
	local all: { { name: string, box: any } } = {}
	-- each under its step's place (Gameplay: the businesses' outside jobs)
	for _, name in { "HarvestApronWash", "StarApronWash", "LinenApronWash", "LakesideApronWash", "SpoonCourtWash" } do
		local area = WorkBarriers.BY_JOB[name]
		for _, b in area.boxes do
			eq(WorkArea.boxOk(b), true, `{name}: a sound box`)
			eq(b.y, 0.2, `{name}: the road's height`)
			for _, road in ROADS do
				eq(meet(b, road), false, `{name}: off the road`)
			end
			table.insert(all, { name = name, box = b })
		end
		-- its sign, tape and dots stand inside it
		local sign = WorkZone.sign(area.boxes, WorkArea.MARKERS_IN, area.sign) :: any
		eq(WorkArea.contains(area.boxes, sign.at.x, 0.2, sign.at.z, 0), true, `{name}: its sign inside`)
	end
	eq(#all, 5, "Harvest's whole apron, the three new ones and the van court")
	for i, a in all do
		for j = i + 1, #all do
			eq(meet(a.box, all[j].box), false, `{a.name} and {all[j].name} apart`)
		end
	end
	-- Harvest's is exactly today's two halves
	local n, s = WorkBarriers.BY_JOB.HarvestApronWashNorth.boxes[1], WorkBarriers.BY_JOB.HarvestApronWashSouth.boxes[1]
	local whole = WorkBarriers.BY_JOB.HarvestApronWash.boxes[1]
	eq(
		`{whole.x0} {whole.x1} {whole.z0} {whole.z1}`,
		`{n.x0} {n.x1} {n.z0} {s.z1}`,
		"the two halves together"
	)
	-- every counter and drop-off, wherever it's written in the two configs, is 2 clear of them
	local stops = 0
	local function walk(t: any, seen: { [any]: boolean })
		if type(t) ~= "table" or seen[t] then
			return
		end
		seen[t] = true
		local at = t.at
		if type(at) == "table" and type(at[1]) == "number" and type(at[3]) == "number" then
			stops += 1
			for _, a in all do
				eq(WorkArea.contains({ a.box }, at[1], 0.8, at[3], 2), false, `{a.name}: clear of a stop at {at[1]}, {at[3]}`)
			end
		end
		for _, v in t do
			walk(v, seen)
		end
	end
	walk(Deliveries, {})
	walk(Groceries, {})
	eq(stops >= 20, true, `the stops were found ({stops})`)
end)

-- The Achievements tab, a medal's page and a player's card (Julie approved the look, 2026-12-22) --
do
	local MedalView = require("../src/shared/Util/MedalView")
	local MedalArt = require("../src/shared/Config/MedalArt")
	local DISTRICTS = MedalView.districtNames(Districts)
	local LIST, CATEGORIES = Achievements.LIST, Achievements.CATEGORIES
	-- 8 medals earned December 12 to 18; the example player of the approved pictures
	local function day(n)
		return 1765500000 + n * 86400
	end
	local OWNED = {
		RunFirstSteps = { at = day(0) },
		CommunityRunningMates = { at = day(1) },
		CommunityRegular = { at = day(1) },
		RunNeighborhoodRunner = { at = day(2) },
		CareerSkilled = { at = day(3) },
		MaplewoodProfessional = { at = day(4), backfilled = true },
		RunDedicatedRunner = { at = day(5) },
		CareerCertified = { at = day(6) },
	}
	local STATS = { RunningClubRuns = 21, EveningSocials = 4 }
	local function ids(list)
		local out = {}
		for _, a in list do
			table.insert(out, a.id)
		end
		return table.concat(out, ",")
	end

	test("achievements tab: the count, metals, newest and closest medals", function()
		local m = MedalView.metals(LIST, OWNED)
		eq(m.Bronze + m.Silver + m.Gold + m.Elite, 8, "all eight counted")
		eq(MedalView.newest(LIST, OWNED).id, "CareerCertified", "the latest date")
		eq(MedalView.newest(LIST, {}), nil, "none yet")
		local close = MedalView.closest(LIST, OWNED, STATS)
		eq(close[1].id, "CommunityGoodNeighbor", "4 of 5 comes before 21 of 30")
		eq(close[2].id, "RunMaplewoodAthlete", "then 21 of 30")
		eq(close[3].id, "RunClubChampion", "then 21 of 50")
		eq(#close, 3, "at most three")
		eq(#MedalView.closest(LIST, {}, {}), 0, "only medals already started")
		local p = MedalView.progress(Achievements.byId.CommunityGoodNeighbor, STATS)
		eq(p.current, 4)
		eq(p.left, 1)
		eq(MedalView.progress(Achievements.byId.RunFirstSteps, { RunningClubRuns = 9 }).text, "1 of 1 run", "capped, one of it")
		eq(MedalView.moreText(Achievements.byId.RunMaplewoodAthlete, MedalView.progress(Achievements.byId.RunMaplewoodAthlete, STATS)), "9 more runs")
	end)

	test("achievements tab: every medal shows once, under its heading, whatever Show picks", function()
		local seen, total = {}, 0
		for _, s in MedalView.sections(LIST, OWNED, CATEGORIES, "All", DISTRICTS) do
			eq(#s.medals, s.count, `{s.title}: all of them`)
			for _, a in s.medals do
				assert(not seen[a.id], `{a.id} twice`)
				seen[a.id] = true
				total += 1
			end
		end
		eq(total, #LIST, "none left out")
		eq(MedalView.sections(LIST, OWNED, CATEGORIES, nil, DISTRICTS)[1].title, "Districts", "a district's medal")
		-- the menu's numbers are what each choice shows; no empty kind
		for _, k in MedalView.kinds(LIST, OWNED, CATEGORIES) do
			local n = 0
			for _, s in MedalView.sections(LIST, OWNED, CATEGORIES, k.id, DISTRICTS) do
				n += #s.medals
			end
			eq(n, k.count, `Show: {k.name}`)
			assert(n > 0, `{k.name} is empty`)
		end
		local all = {}
		for _, a in LIST do
			all[a.id] = { at = 1 }
		end
		for _, k in MedalView.kinds(LIST, all, CATEGORIES) do
			assert(k.id ~= "NotEarned", "nothing left to earn: no such choice")
		end
		eq(MedalView.kindName(MedalView.kinds(LIST, OWNED, CATEGORIES), "Gone"), "All", "an unknown choice")
	end)

	test("achievements: a medal's kind, set and next one", function()
		local runner = Achievements.byId.RunDedicatedRunner
		eq(MedalView.kindLine(runner, CATEGORIES, DISTRICTS), "Running Club · Fitness")
		eq(MedalView.kindLine(Achievements.byId.MaplewoodProfessional, CATEGORIES, DISTRICTS), `{Achievements.byId.MaplewoodProfessional.group} · Districts`)
		local set = MedalView.setOf(runner, LIST, DISTRICTS)
		eq(#set, 7, "the seven Running Club medals")
		eq(MedalView.nextIn(set, OWNED).id, "RunMaplewoodAthlete")
		eq(MedalView.metalName(Achievements.byId.RunEliteAthlete, Achievements.RARITIES), "PLATINUM")
	end)

	test("achievements: a player's card shows their picks, or their three best", function()
		-- until they pick: rarest first, then newest
		eq(table.concat(MedalView.shown(nil, LIST, OWNED), ","), "CareerCertified,MaplewoodProfessional,RunDedicatedRunner")
		eq(table.concat(MedalView.shown({}, LIST, OWNED), ","), "CareerCertified,MaplewoodProfessional,RunDedicatedRunner")
		eq(table.concat(MedalView.shown({ "RunFirstSteps" }, LIST, OWNED), ","), "RunFirstSteps", "one pick isn't padded")
		-- the server keeps only medals they own, each once, three at most
		eq(
			table.concat(MedalView.cleanPicks({ "RunFirstSteps", "Nope", 7, "RunFirstSteps", "RunEliteAthlete", "CareerSkilled", "CommunityRegular", "CareerCertified" }, LIST, OWNED), ","),
			"RunFirstSteps,CareerSkilled,CommunityRegular"
		)
		eq(#MedalView.cleanPicks("x", LIST, OWNED), 0, "not a list")
		eq(#MedalView.shown({ "RunEliteAthlete" }, LIST, {}), 0, "no medals, nothing to show")
	end)

	test("medal pictures: only real medals, each with an asset; a round cut never", function()
		local used = {}
		for id, art in MedalArt do
			assert(Achievements.byId[id], `{id} isn't an achievement`)
			for _, asset in { art.image, art.locked or `{id} has no grey copy` } do
				eq(used[asset], nil, `{id}: a picture of its own`)
				used[asset] = id
			end
			assert(string.find(art.image, "^rbxassetid://%d+$"), `{id}: {art.image}`)
			assert(art.locked == nil or string.find(art.locked, "^rbxassetid://%d+$"), `{id}: locked`)
		end
		local src = require("@lune/fs").readFile("src/client/Controllers/Medal.luau")
		local pic = src:sub((src:find("local function picture", 1, true)), (src:find("function Medal.new", 1, true)))
		eq(pic:find("UICorner", 1, true), nil, "Julie's outlines aren't cut to a circle")
		eq(src:find("🔒", 1, true), nil, "the lock is drawn, not an emoji")
	end)

	test("achievements: the notice opens its medal, and takes no input while driving or in a call", function()
		local src = require("@lune/fs").readFile("src/client/Controllers/AchievementController.luau")
		for what, line in
			{
				["the title"] = "title = \"NEW ACHIEVEMENT\"",
				["it opens its own medal"] = "opens = a.id,",
				["a plain notice unless it can open"] = "tap.Visible = can",
				["no \"See it\" on a plain one"] = "see.Visible = can",
				["asked again when it's tapped"] = "if n and openMedal and openable() then",
				["and when driving or riding starts or ends"] = "{ \"DrivingRole\", \"Riding\" }",
			}
		do
			eq(src:find(line, 1, true) ~= nil, true, what)
		end
	end)

	-- The screens, built off Studio with Lune's Roblox classes and a stand-in medal.
	local roblox = require("@lune/roblox")
	local handlers = {}
	local env = {
		Instance = roblox.Instance,
		Color3 = roblox.Color3,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Vector2 = roblox.Vector2,
		Enum = roblox.Enum,
		ColorSequence = roblox.ColorSequence,
		connect = function(inst, event, fn)
			handlers[inst] = handlers[inst] or {}
			handlers[inst][event] = fn
		end,
	}
	local Kit = require("../src/client/Phone/Kit")
	local View = require("../src/client/Phone/AchievementsView")
	local function depsFor(surface)
		return {
			kit = Kit.new(env, { surface = surface, accent = { 22, 101, 52 } }),
			achievements = Achievements,
			districts = DISTRICTS,
			medal = function(parent, a, size, locked)
				local f = roblox.Instance.new("Frame")
				f.Name = "Medal"
				f:SetAttribute("Id", a.id)
				f:SetAttribute("Size", size)
				f:SetAttribute("Locked", locked)
				f.Parent = parent
				return f
			end,
			date = function(at, long)
				return if long then `long {at}` else `short {at}`
			end,
		}
	end
	local function tap(inst)
		local h = handlers[inst]
		assert(h and h.Activated, `{inst.Name} isn't tappable`)
		h.Activated()
	end
	local function find(root, name)
		local d = root:FindFirstChild(name, true)
		assert(d, `no {name}`)
		return d
	end
	-- every tap target is at least 44 px where its size is fixed, and no text is under 12
	local function sound(root)
		for _, d in root:GetDescendants() do
			if d:IsA("GuiButton") and handlers[d] then
				if d.Size.Y.Scale == 0 and d.AutomaticSize ~= roblox.Enum.AutomaticSize.Y then
					assert(d.Size.Y.Offset >= 44, `{d.Name} is {d.Size.Y.Offset} px tall`)
				end
				if d.Size.X.Scale == 0 then
					assert(d.Size.X.Offset >= 44, `{d.Name} is {d.Size.X.Offset} px wide`)
				end
			end
			if d:IsA("TextLabel") and d.Text ~= "" then
				assert(d.TextSize >= 12, `{d.Name}: {d.TextSize}`)
			end
		end
	end
	local STATE = { owned = OWNED, stats = STATS }
	local NONE = { owned = {}, stats = {} }

	test("achievements tab: builds on the light and the charcoal page, and every medal opens", function()
		for _, surface in { "Light", "Dark" } do
			local body = roblox.Instance.new("Frame")
			local opened, toggled = nil, 0
			local actions = {
				open = function(id)
					opened = id
				end,
				setShow = function() end,
				toggleMenu = function()
					toggled += 1
				end,
			}
			View.tab(body, 2, depsFor(surface), { state = STATE, show = "All", unseen = { CareerCertified = true } }, actions)
			sound(body)
			eq(find(find(body, "Summary"), "Earned").Text, "8", "the count")
			eq(find(find(body, "Summary"), "Total").Text, `of {#LIST}`)
			tap(find(body, "Newest"))
			eq(opened, "CareerCertified", "the newest opens")
			tap(find(find(body, "Close"), "CommunityGoodNeighbor"))
			eq(opened, "CommunityGoodNeighbor", "a close one opens")
			tap(find(body, "Show"))
			eq(toggled, 1, "Show opens the menu")
			eq(body:FindFirstChild("Menu", true), nil, "closed until then")
			-- each medal is in the list once, locked if it isn't earned
			local n = 0
			for _, d in body:GetDescendants() do
				local size = d:GetAttribute("Size")
				if d.Name == "Medal" and d.Parent.Name ~= "Newest" and size ~= View.SIZE.Close then
					n += 1
					eq(d:GetAttribute("Locked"), OWNED[d:GetAttribute("Id")] == nil, d:GetAttribute("Id"))
				end
			end
			eq(n, #LIST, "every medal")
			local certified
			for _, d in body:GetDescendants() do
				if d.Name == "CareerCertified" and d:FindFirstChild("Outline") then
					certified = d
				end
			end
			assert(certified, "a medal not looked at yet is outlined")
			eq(find(certified, "Earned").Text, `Earned short {OWNED.CareerCertified.at}`, "its date")
		end
	end)

	test("achievements tab: the Show menu, a new player, and three across when wide", function()
		local body = roblox.Instance.new("Frame")
		local shown
		local actions = {
			open = function() end,
			toggleMenu = function() end,
			setShow = function(id)
				shown = id
			end,
		}
		View.tab(body, 2, depsFor("Light"), { state = STATE, show = "Fitness", menuOpen = true, width = 500 }, actions)
		sound(body)
		local menu = find(body, "Menu")
		eq(find(menu, "Fitness"):GetAttribute("Selected"), true, "ticked")
		eq(find(menu, "All"):GetAttribute("Selected"), false)
		tap(find(menu, "NotEarned"))
		eq(shown, "NotEarned", "a choice")
		eq(find(find(body, "Show"), "Label").Text, "Show: Fitness", "the button says it")
		eq(find(find(body, "Show"), "Icon"):GetAttribute("Glyph"), "Up", "its arrow: open")
		eq(#find(body, "Row"):GetChildren() - 1, 3, "three across (and the row's layout)")
		eq(body:FindFirstChild("CareerSkilled", true), nil, "only that kind")
		-- a new player: no newest, nothing close, every medal locked
		local empty = roblox.Instance.new("Frame")
		View.tab(empty, 2, depsFor("Light"), { state = NONE, show = "All" }, actions)
		sound(empty)
		eq(find(find(empty, "Summary"), "Earned").Text, "0")
		eq(empty:FindFirstChild("Newest", true), nil)
		eq(empty:FindFirstChild("Close"), nil)
	end)

	test("achievements: a medal's own page, earned and not", function()
		local set, opened
		local actions = {
			open = function(id)
				opened = id
			end,
			setCard = function(id, on)
				set = `{id} {on}`
			end,
		}
		local body = roblox.Instance.new("Frame")
		View.page(body, 1, depsFor("Dark"), { id = "RunDedicatedRunner", state = STATE, canPick = true, picked = false, pickedCount = 2 }, actions)
		sound(body)
		eq(find(find(body, "Metal"), "Label").Text, "SILVER")
		eq(find(find(body, "Earned"), "When").Text, `✓  Earned long {OWNED.RunDedicatedRunner.at}`)
		tap(find(body, "ShowOnCard"))
		eq(set, "RunDedicatedRunner true", "onto the card")
		eq(find(find(body, "Set"), "Next").Text, "Next: Maplewood Athlete · 9 more runs")
		tap(find(find(body, "Set"), "RunEliteAthlete"))
		eq(opened, "RunEliteAthlete", "another of the set")
		eq(body:FindFirstChild("Progress"), nil, "earned: no progress")
		-- three already on the card: this one can't go on until one comes off, but a shown one can
		local full = roblox.Instance.new("Frame")
		View.page(full, 1, depsFor("Light"), { id = "RunDedicatedRunner", state = STATE, canPick = true, picked = false, pickedCount = 3 }, actions)
		eq(handlers[find(full, "ShowOnCard")], nil, "not tappable")
		eq(find(find(full, "ShowOnCard"), "Note").Text, "You're showing 3. Turn one off first.")
		local on = roblox.Instance.new("Frame")
		View.page(on, 1, depsFor("Light"), { id = "RunDedicatedRunner", state = STATE, canPick = true, picked = true, pickedCount = 3 }, actions)
		tap(find(on, "ShowOnCard"))
		eq(set, "RunDedicatedRunner false", "off the card")
		-- a server without the saved picks: no switch
		local old = roblox.Instance.new("Frame")
		View.page(old, 1, depsFor("Light"), { id = "RunDedicatedRunner", state = STATE }, actions)
		eq(old:FindFirstChild("ShowOnCard"), nil)
		-- not earned
		local locked = roblox.Instance.new("Frame")
		View.page(locked, 1, depsFor("Dark"), { id = "RunMaplewoodAthlete", state = STATE, canPick = true }, actions)
		sound(locked)
		eq(find(find(locked, "Progress"), "Current").Text, "21")
		eq(find(find(locked, "Progress"), "Target").Text, "of 30 runs")
		eq(find(find(locked, "Progress"), "Left").Text, "9 more to go")
		eq(locked:FindFirstChild("ShowOnCard"), nil, "nothing to show yet")
		eq(find(find(locked, "Hero"), "Medal"):GetAttribute("Locked"), true)
		eq(View.page(roblox.Instance.new("Frame"), 1, depsFor("Light"), { id = "Gone", state = STATE }, actions), 1, "an unknown medal draws nothing")
	end)

	test("achievements: another player's card, their list and a medal of theirs keep dates private", function()
		local opened, all
		local actions = {
			open = function(id)
				opened = id
			end,
			seeAll = function()
				all = true
			end,
		}
		local holder = roblox.Instance.new("Frame")
		View.case(holder, 1, depsFor("Light"), { shown = { "CareerCertified", "Gone", "RunDedicatedRunner" }, earned = 8, total = #LIST }, actions)
		sound(holder)
		tap(find(holder, "RunDedicatedRunner"))
		eq(opened, "RunDedicatedRunner")
		eq(holder:FindFirstChild("Gone", true), nil, "an unknown medal is left out")
		eq(find(holder, "SeeAll").Text, "See all 8 medals ›")
		tap(find(holder, "SeeAll"))
		eq(all, true)
		local none = roblox.Instance.new("Frame")
		View.case(none, 1, depsFor("Light"), { shown = {}, earned = 0, total = #LIST }, actions)
		eq(find(none, "Empty").Text, "No medals yet.")
		local list = roblox.Instance.new("Frame")
		View.earnedList(list, 1, depsFor("Light"), { "CareerCertified", "RunFirstSteps" }, nil, actions.open)
		sound(list)
		eq(#find(list, "Row"):GetChildren() - 1, 2, "both")
		local page = roblox.Instance.new("Frame")
		View.publicPage(page, 1, depsFor("Light"), "CareerCertified", "Their dates and progress are private.")
		for _, root in { holder, list, page } do
			for _, d in root:GetDescendants() do
				if d:IsA("TextLabel") then
					eq(d.Text:find("short ", 1, true) or d.Text:find("long ", 1, true), nil, `a date on {d.Name}`)
				end
			end
		end
	end)
end

-- Community's Events and Fitness tabs (approved by Julie, 2026-12-23: pictures D and E) -------
do
	local Community = require("../src/shared/Util/Community")
	local EventClock = require("../src/shared/Util/EventClock")
	local Events = require("../src/shared/Config/Events")
	local Fitness = require("../src/shared/Config/Fitness")
	local Achievements = require("../src/shared/Config/Achievements")
	local Tokens = require("../src/client/Phone/Tokens")
	local Glyphs = require("../src/client/Phone/Glyphs")
	local View = require("../src/client/Phone/CommunityView")
	local Kit = require("../src/client/Phone/Kit")

	local function nextStart(event, t)
		local at = EventClock.at(event, t)
		return if at.phase == "Upcoming" then at.run.start else at.run.start + event.schedule.period
	end

	test("community: what's coming up, soonest first, from Config/Events only", function()
		local hour = 3600 * 495000
		-- every minute of an hour: each event once, in time order, at its own next start
		for minute = 0, 59 do
			local now = hour + minute * 60 + 7
			local list = Community.upcoming(Events.LIST, now, nextStart)
			eq(#list, #Events.LIST, "each event once")
			for i, e in list do
				assert(e.startsAt > now, `{e.id} at :{minute} has already started`)
				assert(e.startsAt - now <= Events.byId[e.id].schedule.period, `{e.id}: not its next start`)
				eq(EventClock.lastStart(Events.byId[e.id], e.startsAt), e.startsAt, `{e.id}: on its timetable`)
				eq(e.level, Events.byId[e.id].requires.level)
				eq(e.meeting, Events.byId[e.id].meetingPoint.name)
				assert(i == 1 or list[i - 1].startsAt <= e.startsAt, "in time order")
			end
		end
		-- a day ahead (the Calendar later): every start, still in order, and nothing past the end
		local day = Community.upcoming(Events.LIST, hour, nextStart, 86400)
		local expected = 0
		for _, e in Events.LIST do
			expected += 86400 // e.schedule.period
		end
		eq(#day, expected, "every start of the day")
		for i, e in day do
			assert(e.startsAt <= hour + 86400 and (i == 1 or day[i - 1].startsAt <= e.startsAt), "in order")
		end
		eq(#Community.upcoming({}, hour, nextStart), 0)
	end)

	test("community: the words for times, XP, days and who's there", function()
		eq(Community.inWords(900), "in 15 min")
		eq(Community.inWords(841), "in 15 min", "minutes round up")
		eq(Community.inWords(20), "in 1 min", "never 0")
		eq(Community.inWords(-5), "in 1 min")
		eq(Community.inWords(3600), "in 1 h")
		eq(Community.inWords(4500), "in 1 h 15 min")
		eq(Community.daysLeft(0), "1 day left")
		eq(Community.daysLeft(86400), "1 day left")
		eq(Community.daysLeft(86401 * 2), "3 days left")
		eq(Community.whoText({ "Maya", "Theo" }, 3, true), "Maya, Theo and you")
		eq(Community.whoText({ "Maya" }, 1, false), "Maya")
		eq(Community.whoText({}, 1, true), "just you so far")
		eq(Community.whoText({ "A", "B", "C" }, 7, true), "A, B, C, 3 more and you", "names, then the rest")
		eq(Community.whoText({}, 0, false), "")
		-- the XP is each route's own, read from Config/Events
		for _, e in Events.LIST do
			local text = Community.fitnessXpText(e)
			local low, high = math.huge, 0
			for _, r in e.routes or {} do
				low, high = math.min(low, r.rewards.fitnessXp or 0), math.max(high, r.rewards.fitnessXp or 0)
			end
			if e.kind == "Route" then
				eq(text, if low == high then `+{high} XP` else `+{low} to {high} XP`, e.id)
			else
				eq(text, nil, `{e.id} gives no Fitness XP`)
			end
		end
	end)

	test("community board: the top three and you, or everyone", function()
		local function board(mine, rank, jobs)
			local top = {}
			for i = 1, 10 do
				top[i] = { rank = i, name = `P{i}`, jobs = 30 - i, me = i == mine }
			end
			return { top = top, me = { rank = rank, jobs = jobs } }
		end
		local function ranks(rows)
			local out = {}
			for _, r in rows do
				table.insert(out, `{r.rank}{if r.me then "*" else ""}`)
			end
			return table.concat(out, " ")
		end
		eq(ranks(Community.boardRows(board(4, 4, 26), false)), "1 2 3 4*")
		eq(ranks(Community.boardRows(board(2, 2, 28), false)), "1 2* 3", "already in the three")
		eq(ranks(Community.boardRows(board(nil, 57, 2), false)), "1 2 3 57*", "outside the ten")
		eq(ranks(Community.boardRows(board(nil, 57, 2), true)), "1 2 3 4 5 6 7 8 9 10 57*")
		eq(ranks(Community.boardRows(board(nil, nil, 0), false)), "1 2 3", "no jobs yet")
		eq(#Community.boardRows({}, false), 0)
		eq(Community.boardRows(board(4, 4, 26), false)[4].name, "You")
		eq(Community.boardPlace({ rank = 4, jobs = 12 }), "You're #4")
		eq(Community.boardPlace({ jobs = 1, beyond = true }), "Outside the top 100")
		eq(Community.boardPlace({ jobs = 0 }), "Not on the board yet")
		eq(Community.boardPlace(nil), "Not on the board yet")
	end)

	local roblox = require("@lune/roblox")
	local handlers = {}
	local env = {
		Instance = roblox.Instance,
		Color3 = roblox.Color3,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Vector2 = roblox.Vector2,
		Enum = roblox.Enum,
		ColorSequence = roblox.ColorSequence,
		NumberSequence = roblox.NumberSequence,
		NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
		connect = function(inst, event, fn)
			handlers[inst] = handlers[inst] or {}
			handlers[inst][event] = fn
		end,
	}
	local deps = {
		kit = Kit.new(env, { surface = "Dark", accent = Tokens.COLORS.RoyalBlue }),
		icon = function(parent, size)
			local f = roblox.Instance.new("Frame")
			f.Name = "AppIcon"
			f.Size = roblox.UDim2.fromOffset(size, size)
			f.Parent = parent
			return f
		end,
		medal = function(parent, a, size, locked)
			local f = roblox.Instance.new("Frame")
			f.Name = "Medal"
			f:SetAttribute("Size", size)
			f:SetAttribute("Locked", locked)
			f.Parent = parent
			return f
		end,
	}
	local function frame()
		return roblox.Instance.new("Frame")
	end
	local function find(root, name)
		local d = root:FindFirstChild(name, true)
		assert(d, `no {name}`)
		return d
	end
	local function tap(inst)
		local h = handlers[inst]
		assert(h and h.Activated, `{inst.Name} isn't tappable`)
		h.Activated()
	end
	-- Everything a finger can hit is 44 px or more where its size is fixed (or fills its row), no text
	-- is under 12, and no emoji is drawn (they look different on every device).
	local function sound(root)
		for _, d in root:GetDescendants() do
			if d:IsA("GuiButton") and handlers[d] then
				if d.Size.Y.Scale == 0 and d.AutomaticSize ~= roblox.Enum.AutomaticSize.Y then
					assert(d.Size.Y.Offset >= 44, `{d.Name} is {d.Size.Y.Offset} px tall`)
				end
				if d.Size.X.Scale == 0 then
					assert(d.Size.X.Offset >= 44, `{d.Name} is {d.Size.X.Offset} px wide`)
				end
			end
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
				assert(d.TextSize >= 12, `{d.Name}: {d.TextSize}`)
				for _, code in utf8.codes(d.Text) do
					assert(code < 0x2600 or code == 0x2713, `{d.Name} has an emoji: {d.Text}`)
				end
			end
		end
	end

	test("phone icons: every one draws inside its square", function()
		local n = 0
		for name in Glyphs.SHAPES do
			n += 1
			local icon = Glyphs.draw(deps.kit, frame(), name, 24, { 255, 255, 255 })
			assert(#icon:GetChildren() > 0, `{name} is empty`)
			for _, d in icon:GetChildren() do
				local x, y = d.Position.X.Scale, d.Position.Y.Scale
				local turn = math.rad(d.Rotation)
				local w, h = d.Size.X.Scale, d.Size.Y.Scale
				-- the ends of a stroke, or a circle's edge
				local half = if d.Name == "Line" then math.abs(math.cos(turn)) * w / 2 else w / 2
				local tall = if d.Name == "Line" then math.abs(math.sin(turn)) * w / 2 else h / 2
				assert(x - half >= -0.01 and x + half <= 1.01, `{name} sticks out sideways`)
				assert(y - tall >= -0.01 and y + tall <= 1.01, `{name} sticks out up or down`)
			end
		end
		assert(n >= 12)
		eq(pcall(Glyphs.draw, deps.kit, frame(), "Nope", 24, { 0, 0, 0 }), false, "an unknown name is an error")
	end)

	local MAPLE, WEST, SOCIAL
	for _, e in Events.LIST do
		if e.kind == "Gathering" then
			SOCIAL = e
		elseif MAPLE then
			WEST = e
		else
			MAPLE = e
		end
	end
	local function model(e, over)
		local m = {
			id = e.id,
			name = e.displayName,
			image = e.image,
			glyph = if e.kind == "Route" then "Runner" else "Note",
			phase = "Upcoming",
			clock = "14:40",
			starts = "4:00",
			away = "in 15 min",
			level = e.requires.level,
			locked = false,
			reminder = true,
			reminderTimes = "5 min and 1 min",
			directions = "Go",
			canInvite = false,
			meeting = e.meetingPoint.name,
			route = if e.routes then { title = "Next run", text = e.routes[1].name } else nil,
			gives = { title = "For finishing", text = "+65 Fitness XP" },
			howLong = "Up to 75 s",
			blurb = e.blurb,
			xp = Community.fitnessXpText(e),
		}
		for k, v in over or {} do
			m[k] = v
		end
		return m
	end
	local function recorder()
		local log = {}
		local live = {}
		local actions = {
			live = function(id, kind, label)
				live[`{id}/{kind}`] = label
			end,
		}
		for _, name in { "open", "directions", "invite", "remind", "seeBoard", "seeLevels", "seeMedals" } do
			actions[name] = function(...)
				local said = { name }
				for _, v in { ... } do
					table.insert(said, tostring(v))
				end
				table.insert(log, table.concat(said, " "))
			end
		end
		return actions, log, live
	end
	local GOALS = {
		rows = {
			{ text = "Finish 8 assignments", progress = 8, target = 8, done = true },
			{ text = "Take part in a community event", progress = 0, target = 1, done = false },
		},
		completed = false,
		weeks = 2,
	}
	local BOARD = {
		place = "You're #4",
		jobs = 12,
		rows = { { rank = 1, name = "A", jobs = 30, me = false }, { rank = 4, name = "You", jobs = 12, me = true } },
		more = true,
	}

	test("community events: the one on now leads, then what's coming, the goals and the board", function()
		for _, width in { 232, 248, 376, 531 } do
			local actions, log, live = recorder()
			local body = frame()
			View.header(body, 1, deps, "Community")
			local lead = model(SOCIAL, {
				phase = "Gathering",
				clock = "0:40",
				canInvite = true,
				here = { count = "3 here", who = "Maya, Theo and you" },
			})
			View.events(body, 2, deps, {
				width = width,
				lead = { lead },
				leadNow = true,
				coming = { model(MAPLE), model(WEST, { locked = true }) },
				goals = GOALS,
				daysLeft = "3 days left",
				board = BOARD,
			}, actions)
			sound(body)
			local card = find(body, SOCIAL.id)
			eq(find(card, "Status"):GetAttribute("Phase"), "Gathering", `{width}: its status`)
			eq(live[`{SOCIAL.id}/Clock`].Text, "0:40", "the countdown is handed over to tick")
			tap(find(card, "Directions"))
			tap(card)
			eq(table.concat(log, ","), `directions {SOCIAL.id},open {SOCIAL.id}`, `{width}: directions, and its page`)
			table.clear(log)
			-- a sideways card too narrow for both buttons keeps Directions (Invite is on its page)
			local wide = width < View.SIDE_BY_SIDE or (width - Tokens.BETWEEN_CARDS) / 2 >= View.TWO_BUTTONS
			eq(card:FindFirstChild("Invite", true) ~= nil, wide, `{width}: Invite`)
			eq(body:FindFirstChild("SideBySide") ~= nil, width >= View.SIDE_BY_SIDE, `{width}: side by side`)
			local list = find(body, "List")
			local run = find(list, MAPLE.id)
			assert(live[`{MAPLE.id}/When`], "its time ticks too")
			assert(find(run, "When").Text:find("4:00", 1, true) and find(run, "When").Text:find("in 15 min", 1, true))
			if wide then
				tap(find(run, "Bell"))
				eq(log[1], `remind {MAPLE.id} false`, "the bell turns its reminder off")
			end
			-- an event above the player's level: one grey line, no time and no bell
			local far = find(list, WEST.id)
			eq(find(far, "Opens").Text, `Opens at Level {WEST.requires.level}`)
			eq(far:FindFirstChild("When", true), nil)
			eq(far:FindFirstChild("Bell", true), nil)
			eq(live[`{WEST.id}/When`], nil)
			-- the goals and the board
			local got = {}
			for _, d in find(body, "Goals"):GetDescendants() do
				if d.Name == "Got" then
					got[d.Text] = true
				end
			end
			assert(got["Done"] and got["0 of 1"], "each goal's progress")
			eq(find(find(body, "Board"), "You").Text, "You're #4")
			table.clear(log)
			tap(find(body, "SeeAll"))
			eq(log[1], "seeBoard", "the whole ten")
		end
	end)

	test("community events: nothing on, nothing sent yet, and a player not on the board", function()
		local actions = recorder()
		local body = frame()
		View.events(body, 1, deps, { width = 248, lead = { model(SOCIAL) }, leadNow = false, coming = {} }, actions)
		sound(body)
		eq(find(body, "Caption").Text, "UP NEXT", "the next one leads when nothing is on")
		eq(find(find(body, SOCIAL.id), "Status"):GetAttribute("Phase"), "Upcoming")
		eq(find(body, SOCIAL.id):FindFirstChild("Invite", true), nil, "no invitations yet")
		eq(body:FindFirstChild("List"), nil, "nothing else coming")
		local empty = frame()
		View.events(empty, 1, deps, {
			width = 376,
			lead = {},
			leadNow = false,
			coming = {},
			board = { place = "Not on the board yet", jobs = 0, rows = {}, more = false },
		}, actions)
		sound(empty)
		eq(find(empty, "Waiting").Text.Text, "Checking the schedule…")
		eq(find(empty, "Join").Text, "Finish a job this week to join it.")
		eq(find(empty, "Empty").Text.Text, "Nobody has finished a job yet this week.")
		eq(empty:FindFirstChild("SeeAll", true), nil)
	end)

	test("community: an event's own page has everything its old card had", function()
		local actions, log = recorder()
		local page = frame()
		View.eventPage(page, 1, deps, model(MAPLE), actions)
		sound(page)
		local said = {}
		for _, d in page:GetDescendants() do
			if d:IsA("TextLabel") then
				said[d.Text] = true
			end
		end
		for _, line in
			{
				MAPLE.displayName,
				"until it starts, at 4:00",
				MAPLE.meetingPoint.name,
				MAPLE.routes[1].name,
				"+65 Fitness XP",
				"Up to 75 s",
				`Level {MAPLE.requires.level} and up · you can join`,
				"5 min and 1 min before it starts",
				MAPLE.blurb,
				"Get Directions",
			}
		do
			assert(said[line], `missing: {line}`)
		end
		tap(find(page, "Directions"))
		tap(find(page, "Tap"))
		eq(table.concat(log, ","), `directions {MAPLE.id},remind {MAPLE.id} false`)
		-- while running, the run's own guide leads: no directions; and what they're doing shows
		local running = frame()
		View.eventPage(running, 1, deps, model(MAPLE, { phase = "In Progress", directions = "None", part = "You're running: 2 of 8 checkpoints." }), actions)
		sound(running)
		eq(running:FindFirstChild("Directions", true), nil)
		eq(find(running, "Part").Text, "You're running: 2 of 8 checkpoints.")
		eq(find(running, "Until").Text, "left")
		-- directions on: the button stops them; above the player's level: what it takes
		local stop = frame()
		View.eventPage(stop, 1, deps, model(WEST, { directions = "Stop", locked = true, reminder = false }), actions)
		eq(find(find(stop, "Directions"), "Label").Text, "Stop")
		local seen = false
		for _, d in stop:GetDescendants() do
			seen = seen or (d:IsA("TextLabel") and d.Text == `Level {WEST.requires.level} and up · reach Level {WEST.requires.level} to join`)
		end
		eq(seen, true, "the level it takes")
	end)

	test("community fitness: the level, ten speeds, the runs that give XP and the club's medals", function()
		local set = {}
		for _, a in Achievements.LIST do
			if a.requirement.stat == "RunningClubRuns" then
				table.insert(set, { medal = a, owned = a.requirement.count <= 15 })
			end
		end
		assert(#set >= 7, "the Running Club's medals")
		for _, xp in { 0, 1350, Fitness.LEVELS[Fitness.MAX_LEVEL].xp + 500 } do
			local info = Fitness.fromXp(xp)
			local f = Community.fitness(xp, info, Fitness.LEVELS, Fitness.DEFAULT_SPEED)
			local actions, log = recorder()
			local body = frame()
			View.fitness(body, 1, deps, {
				fitness = {
					level = f.level,
					maxLevel = Fitness.MAX_LEVEL,
					totalXp = f.totalXp,
					fraction = f.fraction,
					xpLeft = Community.number(info.xpForNext - info.xpIntoLevel),
					xpInto = Community.number(info.xpIntoLevel),
					xpFor = Community.number(info.xpForNext),
					isMax = f.isMax,
					speed = f.speed,
					nextUnlock = f.nextUnlock,
					slowest = "16",
					fastest = "21",
				},
				jobPace = if xp == 0 then "12" else nil,
				stats = { { title = "Runs finished", value = "21", note = "club runs" }, { title = "Distance", value = "6.2 km", note = "on those runs" } },
				clubs = { model(MAPLE), model(WEST, { locked = true }) },
				medals = { title = "Running Club medals", got = 3, medals = set },
			}, actions)
			sound(body)
			eq(find(find(body, "FitnessLevel"), "TotalXp").Text, `{Community.number(xp)} XP`)
			local lit = 0
			for _, d in find(body, "Steps"):GetChildren() do
				lit += if d:GetAttribute("Lit") then 1 else 0
			end
			eq(lit, info.level, "a step lit for each level reached")
			eq(#find(body, "Steps"):GetChildren(), Fitness.MAX_LEVEL)
			eq(body:FindFirstChild("JobPace") ~= nil, xp == 0, "a job with its own pace says so")
			eq(find(find(body, MAPLE.id), "Xp").Text, Community.fitnessXpText(MAPLE), "what a run gives")
			eq(find(body, MAPLE.id).AutomaticSize, roblox.Enum.AutomaticSize.Y, "a club's row is as tall as its words")
			eq(find(body, WEST.id).Size.Y.Offset, 64, "one not open yet is a short line")
			eq(find(find(body, "Medals"), "Got").Text, `3 of {#set} ›`)
			tap(find(body, "SeeLevels"))
			tap(find(body, MAPLE.id))
			tap(find(body, "Medals"))
			eq(table.concat(log, ","), `seeLevels,open {MAPLE.id},seeMedals`)
			local n = 0
			for _, d in find(body, "Medals"):GetDescendants() do
				n += if d.Name == "Medal" then 1 else 0
			end
			eq(n, #set, "every medal in the row")
		end
		-- the whole table: every level, this one marked
		local rows = {}
		for i, step in Fitness.LEVELS do
			rows[i] = { xp = Community.number(step.xp), speed = Community.speed(step.speed) }
		end
		local levels = frame()
		View.levels(levels, 1, deps, { level = 4, rows = rows })
		sound(levels)
		local here = {}
		for _, d in find(levels, "Levels"):GetChildren() do
			if d:GetAttribute("Here") then
				table.insert(here, d.LayoutOrder)
			end
		end
		eq(table.concat(here, ","), "4")
	end)

	test("community tabs: one selected, a dot for a new medal, and the others switch", function()
		local went
		local body = frame()
		View.tabs(body, 1, deps, { selected = "Events", dot = true }, function(id)
			went = id
		end)
		sound(body)
		local total = 0
		for _, t in View.TABS do
			total += t.share
			eq(find(body, t.id):GetAttribute("Selected"), t.id == "Events", t.id)
		end
		assert(math.abs(total - 1) < 0.001, "the tabs fill the bar")
		eq(handlers[find(body, "Events")], nil, "the open tab does nothing")
		tap(find(body, "Fitness"))
		eq(went, "Fitness")
		assert(find(body, "Achievements"):FindFirstChild("NewDot"), "the dot")
	end)

	test("community board page: everyone, and when it starts again", function()
		local page = frame()
		View.board(page, 1, deps, { board = BOARD, foot = "Starts again Monday" })
		sound(page)
		eq(find(page, "Foot").Text, "Starts again Monday")
		eq(page:FindFirstChild("SeeAll", true), nil)
	end)
end

-- Three medals on a player's card (Phone, Julie 2026-12-22): Gameplay's server side.
test("Card medals: the picks are saved clean, the card shows them or the three best", function()
	local MedalView = require("../src/shared/Util/MedalView")
	local LIST = Achievements.LIST
	-- three medals of different metals, earned at different times
	local byRarity = {}
	for _, a in LIST do
		byRarity[a.rarity] = byRarity[a.rarity] or a.id
	end
	local ids = {}
	for _, r in { "Bronze", "Silver", "Gold" } do
		eq(byRarity[r] ~= nil, true, `a {r} medal to test with`)
		table.insert(ids, byRarity[r])
	end
	local save = {
		Achievements = {
			[ids[1]] = { At = 300 },
			[ids[2]] = { At = 200, Backfilled = true },
			[ids[3]] = { At = 100 },
			Gone = { At = 400 }, -- a medal since removed
		},
	}
	local owned = AchievementLogic.owned(save, LIST)
	eq(owned[ids[1]].at, 300, "owned: when")
	eq(owned[ids[2]].backfilled, true, "owned: backfilled")
	eq(owned.Gone, nil, "owned: only medals that still exist")
	eq(AchievementLogic.view(save, LIST).owned[ids[3]].at, 100, "the view's owned is the same")
	-- what SetCardMedals keeps: owned, known, once, three at most, in the player's order
	local kept = MedalView.cleanPicks({ ids[3], "Gone", ids[3], 7, ids[1] }, LIST, owned)
	eq(#kept == 2 and kept[1] == ids[3] and kept[2] == ids[1], true, "kept: theirs, in order")
	eq(#MedalView.cleanPicks("everything", LIST, owned), 0, "a bad request keeps nothing")
	-- the card: the picks, never padded; with none, the three best (rarest first)
	save.CardMedals = { ids[1] }
	local shown = MedalView.shown(save.CardMedals, LIST, AchievementLogic.owned(save, LIST))
	eq(#shown == 1 and shown[1] == ids[1], true, "a player who picks one shows one")
	save.CardMedals = nil
	shown = MedalView.shown(save.CardMedals, LIST, AchievementLogic.owned(save, LIST))
	eq(#shown == 3 and shown[1] == ids[3] and shown[3] == ids[1], true, "no picks: Gold, Silver, Bronze")
	-- the public card carries the ids the server worked out, and no dates
	local card = PublicProfile.build(save, {
		userId = 1,
		name = "player1",
		displayName = "Player One",
		level = 11,
		fitnessLevel = 1,
		skills = {},
		jobs = {},
		achievementIds = {},
		achievementsTotal = #LIST,
		homeName = "Maplewood",
		summary = WorkHistory.summary,
		shown = shown,
	})
	eq(card.achievements.shown, shown, "the card's three")
	-- the server: the remote, rate-limited, saving only cleanPicks; the state's card; the public card
	local src = fs.readFile("src/server/Services/AchievementService.luau")
	eq(src:find('Net.func("SetCardMedals")', 1, true) ~= nil, true, "SetCardMedals answers")
	eq(src:find("RateLimiter.new(4, 1)", 1, true) ~= nil, true, "rate-limited like GetProfile")
	eq(src:find("data.CardMedals = if #kept > 0 then kept else nil", 1, true) ~= nil, true, "saved clean")
	eq(src:find("view.card = MedalView.cleanPicks(", 1, true) ~= nil, true, "the state says what's picked")
	local net = fs.readFile("src/shared/Net.luau")
	eq(net:find('SetCardMedals = "RemoteFunction"', 1, true) ~= nil, true, "the remote exists")
	local cards = fs.readFile("src/server/Services/PlayerCardService.luau")
	local three = "MedalView.shown(d.CardMedals, Achievements.LIST, owned)"
	eq(cards:find(three, 1, true) ~= nil, true, "the public card's three")
end)

-- The home screen, the Wallet, Maps and Contacts (P12.2 steps 2 and 5, L1 and L3) ----------------
do
	local roblox = require("@lune/roblox")
	local Districts = require("../src/shared/Config/Districts")
	local PhoneTokens = require("../src/client/Phone/Tokens")
	local KitModule = require("../src/client/Phone/Kit")
	local HomeScreen = require("../src/client/Phone/HomeScreen")
	local WalletView = require("../src/client/Phone/WalletView")
	local Places = require("../src/client/Phone/Places")
	local handlers = {}
	local env = {
		Instance = roblox.Instance,
		Color3 = roblox.Color3,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Vector2 = roblox.Vector2,
		Enum = roblox.Enum,
		ColorSequence = roblox.ColorSequence,
		ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
		connect = function(inst, event, fn)
			handlers[inst] = handlers[inst] or {}
			handlers[inst][event] = fn
		end,
	}
	local kit = KitModule.new(env, {})
	local function tap(inst)
		local h = handlers[inst]
		assert(h and h.Activated, `{inst.Name} isn't tappable`)
		h.Activated()
	end
	local function appsAt(lv: number, waiting: any?, new: any?, noPictures: boolean?)
		local out = {}
		for _, a in Apps.LIST do
			table.insert(out, {
				id = a.id,
				name = a.name,
				emoji = a.icon,
				color = a.color,
				image = if noPictures then nil else IconPacks.icon("Standard", a.id),
				level = a.unlockLevel,
				unlocked = Apps.isUnlocked(a, lv),
				dock = a.dock == true,
				waiting = (waiting or {})[a.id] or 0,
				new = (new or {})[a.id] or 0,
			})
		end
		return out
	end
	local STANDARD = { expanded = false, compact = false, width = 276, height = 596 }
	local function build(shape: any, apps: any)
		local parent, opened, tracked = roblox.Instance.new("Frame"), {}, {}
		local screen = HomeScreen.new(kit, parent, {
			open = function(id)
				table.insert(opened, id)
			end,
			track = function(p)
				table.insert(tracked, p)
			end,
		})
		screen.place(shape)
		screen.draw(apps)
		return screen, opened, tracked, parent
	end
	local function names(holder): { string }
		local list = {}
		for _, c in holder:GetChildren() do
			if c:IsA("GuiObject") then
				table.insert(list, c)
			end
		end
		table.sort(list, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		for i, c in list do
			list[i] = c.Name
		end
		return list
	end

	test("home screen: the four core apps are in the dock and only there; the bigger phone shows all 11", function()
		local screen = build(STANDARD, appsAt(11))
		eq(table.concat(names(screen.dock), " "), "GrindLine Bank Maps Contacts", "the dock")
		eq(
			table.concat(names(screen.grid), " "),
			"Shopping Inventory Home Community Messages Garage Skills",
			"the grid holds the other seven"
		)
		eq(screen.dock.Visible, true, "a dock")
		screen.place({ expanded = true, compact = true, width = 562, height = 274 })
		eq(#names(screen.grid), #Apps.LIST, "turned bigger: every app in the grid")
		eq(#names(screen.dock), 0, "none left in the dock")
		eq(screen.dock.Visible, false, "and no dock")
		screen.place(STANDARD)
		eq(#names(screen.grid) + #names(screen.dock), #Apps.LIST, "turned back: each app once")
	end)

	test("home screen: a locked app shows its own icon dimmed, a lock and its level", function()
		local screen, opened, tracked = build(STANDARD, appsAt(1, { Messages = 4 }, { Skills = 1 }))
		local tile = screen.grid.Garage
		eq(tile.Icon.Picture.Image, IconPacks.icon("Standard", "Garage"), "its own picture")
		assert(tile.Icon.Picture.ImageTransparency > 0.3, "dimmed")
		eq(tile.Icon:FindFirstChild("Lock") ~= nil, true, "a lock")
		eq(tile.Label.Text, "Garage", "its name")
		eq(tile:FindFirstChild("Level").Text, `Lv {Apps.get("Garage").unlockLevel}`, "its level, in gold")
		eq(screen.grid.Messages.Icon:FindFirstChild("Badge"), nil, "no badge on a locked app")
		tap(tile)
		eq(opened[1], "Garage", "a tap still reaches the phone (which shakes it and says when)")
		eq(screen.iconOf("Garage"), tile.Icon, "the icon to shake")
		eq(screen.iconOf("Bank"), screen.dock.Bank.Icon, "in the dock too")
		eq(screen.iconOf("Nope"), nil, "an app that isn't there")
		local unlocked = 0
		for _, a in Apps.LIST do
			unlocked += if Apps.isUnlocked(a, 1) then 1 else 0
		end
		eq(#tracked, unlocked, "open apps' pictures show their tile until they load")
	end)

	test("home screen: numbers for things waiting, a dot for something new", function()
		local screen = build(STANDARD, appsAt(60, { GrindLine = 2, Messages = 12 }, { Shopping = 1, Messages = 1 }))
		eq(screen.dock.GrindLine.Icon.Badge.Count.Text, "2", "missed calls")
		eq(screen.grid.Messages.Icon.Badge.Count.Text, "9+", "more than nine; a number wins over a dot")
		eq(screen.grid.Shopping.Icon.Badge:FindFirstChild("Count"), nil, "a dot has no number")
		eq(screen.grid.Garage.Icon:FindFirstChild("Badge"), nil, "nothing new: nothing")
		eq(screen.grid.Garage:FindFirstChild("Level"), nil, "an open app has no level under it")
	end)

	test("home screen: an app without a picture keeps its built-in icon", function()
		local screen = build(STANDARD, appsAt(1, nil, nil, true))
		eq(screen.dock.Maps.Icon.Emoji.Text, Apps.get("Maps").icon, "the emoji")
		eq(screen.grid.Skills.Icon:FindFirstChild("Lock") ~= nil, true, "locked the same way")
	end)

	test("home screen: the Wallet card, the clock and the date line in every shape", function()
		local screen, opened = build(STANDARD, appsAt(11))
		screen.setWallet("$1,250,000", "Level 11 · 1,204 ★", "$1.2M")
		screen.setClock("3:36", "Friday · Westbridge · 72°", "Friday · Westbridge")
		eq(screen.widget.Cash.Text, "$1,250,000")
		eq(screen.widget.Info.Text, "Level 11 · 1,204 ★")
		eq(screen.widget.Label.Text, "WALLET", "never Bank")
		tap(screen.widget)
		eq(opened[1], "Bank", "opens the Wallet (its id is still Bank)")
		eq(screen.date.Text, "Friday · Westbridge · 72°")
		screen.place({ expanded = true, compact = true, width = 562, height = 274 })
		eq(screen.date.Text, "Friday · Westbridge", "beside the bigger phone's apps: the short line")
		eq(screen.widget.Info.Visible, false, "and a smaller card")
		eq(screen.widget.Cash.Text, "$1.2M", "a big balance short, so it stays inside the card")
		eq(screen.clock.Visible and screen.date.Visible, true)
		screen.place({ expanded = true, compact = true, width = 433, height = 200 })
		eq(screen.date.Visible, false, "the shortest screens: no date, so nothing overlaps")
		screen.place({ expanded = false, compact = true, width = 276, height = 446 })
		eq(screen.clock.Visible or screen.date.Visible, false, "a short phone: the status bar's time only")
		eq(screen.widget.Cash.Text, "$1,250,000", "whole again")
		eq(screen.grid.ScrollingEnabled, true, "more rows than fit: the apps scroll")
		eq(screen.grid.AutomaticCanvasSize.Name, "Y")
	end)

	-- A child's top and bottom in design px, inside `height`.
	local function span(inst, height: number): (number, number)
		local top = inst.Position.Y.Scale * height + inst.Position.Y.Offset
		local tall = inst.Size.Y.Scale * height + inst.Size.Y.Offset
		top -= inst.AnchorPoint.Y * tall
		return top, top + tall
	end

	test("home screen: nothing overlaps on any phone, and two rows of apps fit", function()
		-- UI px of real screens inside Roblox's safe insets, both ways up, and a desktop
		local shapes = { PhoneLayout.choose(false, 1920, 1080, false), PhoneLayout.choose(true, 1180, 760, false) }
		for _, s in { { 568, 262 }, { 667, 317 }, { 667, 339 }, { 705, 324 }, { 750, 344 }, { 852, 335 }, { 932, 372 } } do
			table.insert(shapes, PhoneLayout.choose(true, s[1], s[2], false))
			table.insert(shapes, PhoneLayout.choose(true, s[1], s[2], true))
			table.insert(shapes, PhoneLayout.choose(true, s[2], s[1], false))
		end
		for _, L in shapes do
			local bezel = if L.full then 0 else 12
			local w, h = L.w - bezel * 2, L.h - bezel * 2
			local what = `{L.kind} {math.floor(w)} x {math.floor(h)}`
			local screen = build({ expanded = L.kind == "Expanded", compact = L.compact, width = w, height = h }, appsAt(1))
			local layout = screen.grid:FindFirstChildOfClass("UIGridLayout")
			local cell = layout.CellSize
			local across = layout.FillDirectionMaxCells
			local _, widgetEnd = span(screen.widget, h)
			local gridTop, gridEnd = span(screen.grid, h)
			local gridWidth = w * screen.grid.Size.X.Scale + screen.grid.Size.X.Offset
			assert(cell.X.Offset * across <= gridWidth, `{what}: {across} apps fit across`)
			assert(cell.X.Offset >= HomeScreen.ICON + 4, `{what}: room between icons`)
			if L.kind == "Expanded" then
				eq(across, if w >= 490 then 6 else 5, `{what}: apps across`)
				assert(widgetEnd <= h - 90, `{what}: the card clears the phone's buttons`)
				assert(gridEnd <= h, `{what}: the grid ends on the screen`)
			else
				eq(across, 4, `{what}: four across`)
				if screen.date.Visible then
					local _, dateEnd = span(screen.date, h)
					local cardTop = span(screen.widget, h)
					assert(dateEnd <= cardTop, `{what}: the date clears the card`)
				end
				assert(widgetEnd <= gridTop, `{what}: the card clears the apps`)
				local dockTop = span(screen.dock, h)
				assert(gridEnd <= dockTop, `{what}: the apps clear the dock`)
				local rows = math.ceil(#names(screen.grid) / across)
				local need = 8 + rows * cell.Y.Offset + (rows - 1) * layout.CellPadding.Y.Offset
				if h >= 440 then
					assert(need <= gridEnd - gridTop, `{what}: every app shows without scrolling`)
				end
			end
		end
	end)

	test("home screen: its text is never too small and its tap targets are 44 px", function()
		local _, _, _, parent = build(STANDARD, appsAt(1, { GrindLine = 3 }))
		local checked = 0
		for _, d in parent:GetDescendants() do
			if d:IsA("TextLabel") and d.Text ~= "" then
				local limit = d:FindFirstChildOfClass("UITextSizeConstraint")
				assert((if limit then limit.MinTextSize else d.TextSize) >= PhoneTokens.TEXT.Min.size, d.Name)
				checked += 1
			elseif d:IsA("TextButton") and d.Size.Y.Offset > 0 then
				assert(d.Size.Y.Offset >= 44, `{d.Name} is {d.Size.Y.Offset} px tall`)
			end
		end
		assert(checked >= 15, `checked {checked}`)
	end)

	test("icon packs: Standard has a picture for every app, and a pack without one falls back to it", function()
		for _, a in Apps.LIST do
			local image = IconPacks.icon("Standard", a.id)
			assert(image and image:find("^rbxassetid://%d+$"), a.id)
			for _, b in Apps.LIST do
				eq(a.id == b.id or image ~= IconPacks.icon("Standard", b.id), true, `{a.id} and {b.id} differ`)
			end
		end
	end)

	-- The Wallet
	local NOW = 1766500000 -- a Tuesday, 14:26 UTC
	local HOUR, DAY = 3600, 86400
	local function utc(t: number)
		return os.date("!*t", math.floor(t)) :: any
	end
	local PAYMENTS = {
		{ amount = 85, reason = "Job: Lawn Mowing", time = NOW - 600 },
		{ amount = 15, reason = "Tip: Mrs. Henderson", time = NOW - 600 },
		{ amount = -350, reason = "Equipment Purchase: Hartwell Pro Leaf Blower", time = NOW - HOUR },
		{ amount = -300, reason = "Wallpaper Purchase: Neon Skyline", time = NOW - DAY },
		{ amount = 40, reason = "Job: Package Delivery (2 of 3)", time = NOW - 4 * DAY },
		{ amount = 5, reason = "Welcome bonus", time = NOW - 40 * DAY },
	}
	local function wallet(list): (any, { string }, number)
		local body, went = roblox.Instance.new("Frame"), {}
		local nextOrder = WalletView.draw(kit, body, 1, {
			balance = "$1,250",
			level = 11,
			stars = "1,204",
			payments = list,
			keeps = 25,
			now = NOW,
			dateOf = utc,
			cash = Format.cash,
			jobIcons = { ["Lawn Mowing"] = "🌿", ["Package Delivery"] = "📦" },
		}, {
			grindLine = function()
				table.insert(went, "GrindLine")
			end,
		})
		return body, went, nextOrder
	end
	local function ordered(body)
		local list = body:GetChildren()
		table.sort(list, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		return list
	end

	test("Wallet: the balance first, then every payment by day, money in green", function()
		local body, _, nextOrder = wallet(PAYMENTS)
		local list = ordered(body)
		eq(list[1].Name, "Balance", "first")
		eq(list[1].Inside.Amount.Text, "$1,250")
		eq(list[1].Inside.Pills.Level.Label.Text, "Level 11")
		eq(list[1].Inside.Pills.Stars.Label.Text, "1,204 ★ reputation")
		eq(list[2].Caption.Text, "RECENT ACTIVITY")
		eq(list[2].Note.Text, "your last 25 payments", "as many as the server keeps")
		local days, rows = {}, 0
		for _, c in list do
			if c.Name == "Day" then
				table.insert(days, c.Text)
			elseif c.Name == "Payments" then
				for _, r in c:GetChildren() do
					rows += if r.Name == "Payment" then 1 else 0
				end
			end
		end
		eq(table.concat(days, " | "), "TODAY | YESTERDAY | FRIDAY | NOV 13")
		eq(rows, #PAYMENTS, "every payment")
		eq(nextOrder, #list + 1, "what follows goes after it")
		local today = {}
		for _, r in list[4]:GetChildren() do
			if r.Name == "Payment" then
				table.insert(today, r)
			end
		end
		table.sort(today, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		eq(today[1].Words:FindFirstChild("Name").Text, "Lawn Mowing", "what it was for")
		eq(today[1].Words.Kind.Text, "Job · 2:16\u{00A0}PM", "its kind and the time (PM stays with it)")
		eq(today[1].Amount.Text, "+$85", "money in has a plus")
		eq(today[3].Words.Kind.Text, "Equipment purchase · 1:26\u{00A0}PM")
		eq(today[3].Amount.Text, "−$350", "money out has a minus")
		assert(today[1].Amount.TextColor3 ~= today[3].Amount.TextColor3, "and only money in is green")
		eq(today[1].Tile.Icon.Text, "🌿", "the job's own picture")
	end)

	test("Wallet: a first day says what fills it and opens the Grind Line", function()
		local body, went = wallet({})
		local empty = body.Empty
		eq(empty.Title.Text, "No payments yet")
		eq(empty.Line.Text, "Take a job from the Grind Line. Your pay and tips will show up here.")
		tap(empty.GrindLine)
		eq(went[1], "GrindLine", "the button")
		eq(body.Balance.Inside.Amount.Text, "$1,250", "the balance still shows")
	end)

	test("Wallet: days turn at the player's own midnight, whatever their time zone", function()
		local label = WalletView.dayLabel
		eq(label(NOW, NOW, utc), "Today")
		eq(label(NOW + 5, NOW, utc), "Today", "a server clock a moment ahead")
		eq(label(NOW - 14 * HOUR, NOW, utc), "Today", "00:26 the same day")
		eq(label(NOW - 15 * HOUR, NOW, utc), "Yesterday", "23:26 the day before")
		eq(label(NOW - 6 * DAY, NOW, utc), "Wednesday", "within the week")
		eq(label(NOW - 7 * DAY, NOW, utc), "Dec 16", "a week ago: its date")
		eq(label(NOW - 400 * DAY, NOW, utc), "Nov 18, 2024", "another year")
		local function tokyo(t: number)
			return utc(t + 9 * HOUR)
		end
		eq(label(NOW - 15 * HOUR, NOW, tokyo), "Today", "the same payment, nine hours east")
		eq(label(NOW - 24 * HOUR, NOW, tokyo), "Yesterday")
		-- New Year's Eve and Day share neither year nor yearday
		local newYear = 1767225600 + HOUR -- 2026-01-01 01:00 UTC
		eq(label(newYear - 2 * HOUR, newYear, utc), "Yesterday", "over New Year")
	end)

	test("Wallet: a payment's kind, name, picture and time", function()
		local kind, name = WalletView.split("Vehicle Purchase: Ridgeback 1500: Work Truck")
		eq(kind, "Vehicle Purchase")
		eq(name, "Ridgeback 1500: Work Truck", "only the first colon splits")
		eq(WalletView.split("Welcome bonus"), nil, "no kind")
		eq(select(2, WalletView.split("Welcome bonus")), "Welcome bonus")
		local icons = { ["Package Delivery"] = "📦" }
		eq(WalletView.iconOf("Job", "Package Delivery (2 of 3)", true, icons), "📦", "a route cut short")
		eq(WalletView.iconOf("Job", "Something New", true, icons), "💼", "a job with no picture yet")
		eq(WalletView.iconOf("Tip", "Mrs. Henderson", true, icons), "💵")
		eq(WalletView.iconOf("Wallpaper Purchase", "Neon Skyline", false, icons), "🖼️")
		eq(WalletView.iconOf("Furniture Purchase", "Sofa", false, icons), "🛒")
		eq(WalletView.timeText(utc(1766448000)), "12:00\u{00A0}AM", "midnight")
		eq(WalletView.timeText(utc(1766448000 + 12 * HOUR + 300)), "12:05\u{00A0}PM", "noon")
		assert(WalletView.amountWidth("−$12,500") > WalletView.amountWidth("+$85"), "bigger amounts get more room")
	end)

	-- Maps and Contacts
	test("Maps: the districts reached, the player's first, each with the places open to them", function()
		local one = Places.sections(Districts, 1, "Maplewood")
		eq(#one, 1, "Level 1: only the first district")
		eq(one[1].name, "Maplewood")
		eq(#one[1].places, 5, "its five places, as before")
		eq(one[1].places[1].name, "Maplewood Apartments")
		local eleven = Places.sections(Districts, 11, "Maplewood")
		eq(#eleven, 2, "Level 11: Westbridge too")
		eq(eleven[2].name, "Westbridge")
		eq(#eleven[2].places, 4, "its four approved places")
		eq(Places.sections(Districts, 11, "Westbridge")[1].name, "Westbridge", "standing there: first")
		eq(Places.sections(Districts, 10, "Westbridge")[1].name, "Maplewood", "not before its level")
	end)

	-- (P12.2 section 7: tested with sample levels up to 60 and more districts)
	local SAMPLE: any = {
		A = { name = "Maple", unlockLevel = 1, order = 1, places = { { name = "Park", detail = "x" } } },
		B = { name = "Harbor", unlockLevel = 30, places = { { name = "Pier", detail = "x" }, { name = "Yacht Club", detail = "x", level = 45 } } },
		C = { name = "Summit", unlockLevel = 60, places = { { name = "Tower", detail = "x" } } },
		D = { name = "Later", unlockLevel = 1 },
		HOME = "A",
		districtOf = function(d)
			return d or "A"
		end,
		at = function(x)
			return if x < 0 then "A" elseif x > 100 then "B" else nil
		end,
	}
	test("Maps and the date line: new districts come in from config alone, up to Level 60", function()
		local function list(lv, here)
			local out = {}
			for _, s in Places.sections(SAMPLE, lv, here) do
				table.insert(out, `{s.name} {#s.places}`)
			end
			return table.concat(out, ", ")
		end
		eq(list(29, "A"), "Maple 1")
		eq(list(30, "A"), "Maple 1, Harbor 1", "a place can open later than its district")
		eq(list(45, "B"), "Harbor 2, Maple 1", "the player's district first")
		eq(list(60, "A"), "Maple 1, Harbor 2, Summit 1", "a district with no places isn't listed")
		eq(Places.at(SAMPLE, -5, 0, "B"), "A", "where they stand")
		eq(Places.at(SAMPLE, 50, 0, "B"), "B", "between districts: the last one")
		eq(Places.at(SAMPLE, 50, 0, nil), "A", "nowhere yet: the first")
		eq(Places.nameOf(Districts, "Westbridge"), "Westbridge")
		eq(Places.nameOf(Districts, "Nope"), "Nope", "never an error")
	end)

	test("Contacts: customers met, grouped by district", function()
		local customers = {
			zoe = { id = "zoe", displayName = "Zoe" },
			adam = { id = "adam", displayName = "Adam" },
			kim = { id = "kim", displayName = "Kim", district = "B" },
			lee = { id = "lee", displayName = "Lee", district = "C" },
		}
		local function groups(lv, met)
			local out = {}
			for _, g in Places.contacts(SAMPLE, customers, lv, function(id)
				return met[id] == true
			end) do
				local list = {}
				for _, npc in g.met do
					table.insert(list, npc.displayName)
				end
				table.insert(out, `{g.name} {#g.met}/{g.total} {table.concat(list, "+")}`)
			end
			return table.concat(out, " | ")
		end
		eq(groups(5, { zoe = true, adam = true }), "Maple 2/2 Adam+Zoe", "by name; districts not reached aren't named")
		eq(groups(30, { zoe = true }), "Maple 1/2 Zoe | Harbor 0/1 ", "reached, nobody met yet")
		eq(groups(5, { kim = true }), "Maple 0/2  | Harbor 1/1 Kim", "someone met always shows")
		eq(Places.line("3 Birch Ct", "Maplewood"), "3 Birch Ct · Maplewood", "each row names its district")
		eq(Places.line("Maplewood Park", "Maplewood"), "Maplewood Park", "once")
		-- the real customers all fall in a real district
		local total = 0
		for _, g in Places.contacts(Districts, NPCs, 60, function()
			return true
		end) do
			total += g.total
		end
		local all = 0
		for _ in NPCs do
			all += 1
		end
		eq(total, all, "everyone is in one")
	end)
end


-- The Community app itself, run off Studio with stand-in services (2026-12-23): what's open, Back,
-- the buttons, the ticking countdowns and turning the phone.
do
	local fs = require("@lune/fs")
	local luau = require("@lune/luau")
	local roblox = require("@lune/roblox")
	local Community = require("../src/shared/Util/Community")
	local EventClock = require("../src/shared/Util/EventClock")
	local Events = require("../src/shared/Config/Events")
	local RealKit = require("../src/client/Phone/Kit")
	local modules = {
		Achievements = require("../src/shared/Config/Achievements"),
		Districts = require("../src/shared/Config/Districts"),
		Events = Events,
		Fitness = require("../src/shared/Config/Fitness"),
		Community = Community,
		EventClock = EventClock,
		EventRoute = require("../src/shared/Util/EventRoute"),
		Format = require("../src/shared/Util/Format"),
		MedalView = require("../src/shared/Util/MedalView"),
		AchievementsView = require("../src/client/Phone/AchievementsView"),
		CommunityView = require("../src/client/Phone/CommunityView"),
		Tokens = require("../src/client/Phone/Tokens"),
	}
	roblox.implementMethod("Instance", "GetPropertyChangedSignal", function(inst, name)
		return {
			Connect = function(_, fn)
				inst:SetAttribute("Watches", name)
				modules.onSize = fn
				return { Disconnect = function() end }
			end,
		}
	end)

	-- a phone with the app in it. `at`: the server's clock (UTC seconds)
	local function phone(at: number, level: number)
		local p: any = { now = at, level = level, open = true, up = true, width = 248, rail = false, sent = {}, toasts = {}, draws = 0, unseen = {} }
		local handlers = {}
		local waiting, later = {}, {}
		local signals = {}
		local attributes = { FitnessXP = 1350, WalkSpeed = 17.5, WalkSpeedFrom = "Fitness" }
		local function view(e)
			local on = EventClock.at(e, p.now)
			local run = on.run
			return {
				id = e.id,
				kind = e.kind,
				name = e.displayName,
				phase = on.phase,
				start = run.start,
				activeAt = run.activeAt,
				endsAt = run.endsAt,
				doneAt = run.doneAt,
				reminder = true,
				stats = { completed = 21, distance = 22142 },
				route = if run.route then { index = run.route } else nil,
				meeting = { name = e.meetingPoint.name },
				together = p.together,
				me = p.me,
			}
		end
		local medalState = { loaded = true, owned = { RunFirstSteps = { at = 1 } }, stats = { RunningClubRuns = 21 }, card = {} }
		local controllers = {
			AchievementController = {
				getState = function()
					return medalState
				end,
				getUnseen = function()
					return p.unseen
				end,
				markSeen = function()
					p.unseen = {}
				end,
				onChanged = function(fn)
					p.medalsChanged = fn
				end,
				setOpener = function() end,
				setCard = function(ids)
					p.card = ids
					return true
				end,
			},
			EventController = {
				getViews = function()
					local out = {}
					for _, e in Events.LIST do
						table.insert(out, view(e))
					end
					return if p.noViews then {} else out
				end,
				onChanged = function(fn)
					p.eventsChanged = fn
				end,
				onReminder = function() end,
			},
			Medal = {
				new = function(parent, a, size, locked, onDark)
					local f = roblox.Instance.new("Frame")
					f.Name = "Medal"
					f:SetAttribute("Id", a.id)
					f:SetAttribute("OnDark", onDark == true)
					f.Parent = parent
					return f
				end,
			},
			NavigationController = {
				directionsTo = function()
					return p.going
				end,
				setDirections = function(_, name)
					p.going = name
				end,
				onDirectionsChanged = function() end,
			},
			Net = {
				event = function(name)
					return {
						FireServer = function(_, ...)
							table.insert(p.sent, table.concat({ name, tostring((...)), tostring((select(2, ...))), tostring((select(3, ...))) }, " "))
						end,
						OnClientEvent = {
							Connect = function(_, fn)
								signals[name] = fn
							end,
						},
					}
				end,
				func = function()
					return {
						InvokeServer = function()
							return { goals = { { text = "Finish 8 assignments", progress = 9, target = 8, done = true } }, endsIn = 200000, weeks = 1 }
						end,
					}
				end,
			},
		}
		local kitEnv = {
			Instance = roblox.Instance,
			Color3 = roblox.Color3,
			UDim = roblox.UDim,
			UDim2 = roblox.UDim2,
			Vector2 = roblox.Vector2,
			Enum = roblox.Enum,
			ColorSequence = roblox.ColorSequence,
			connect = function(inst, _, fn)
				handlers[inst] = fn
			end,
		}
		controllers.Kit = {
			new = function(_, options)
				p.surface = options.surface
				return RealKit.new(kitEnv, options)
			end,
		}
		-- `a.b.c` in a require is just the last name here
		local function path(name: string): any
			return setmetatable({ name = name }, {
				__index = function(_, key)
					return path(key)
				end,
			})
		end
		local player = {
			GetAttribute = function(_, name)
				return attributes[name]
			end,
			GetAttributeChangedSignal = function(_, name)
				return {
					Connect = function(_, fn)
						signals[name] = fn
					end,
				}
			end,
			FindFirstChild = function()
				return nil
			end,
		}
		local services = {
			Players = { LocalPlayer = player },
			ReplicatedStorage = path("ReplicatedStorage"),
			RunService = {
				Heartbeat = {
					Wait = function()
						table.insert(later, coroutine.running())
						coroutine.yield()
					end,
				},
			},
			Workspace = {
				GetServerTimeNow = function()
					return p.now
				end,
			},
		}
		local app = luau.load(fs.readFile("src/client/Controllers/CommunityApp.luau"), {
			debugName = "CommunityApp",
			environment = {
				game = {
					GetService = function(_, name)
						return services[name]
					end,
				},
				script = path("CommunityApp"),
				require = function(at_)
					local found = controllers[at_.name] or modules[at_.name]
					assert(found, `no stand-in for {at_.name}`)
					return found
				end,
				Vector2 = roblox.Vector2,
				Vector3 = roblox.Vector3,
				DateTime = {
					fromUnixTimestamp = function()
						return {
							FormatLocalTime = function()
								return "Dec 1"
							end,
						}
					end,
				},
				task = {
					spawn = function(fn)
						coroutine.wrap(fn)()
					end,
					delay = function(_, fn)
						p.delayed = fn
					end,
					wait = function()
						table.insert(waiting, coroutine.running())
						coroutine.yield()
					end,
				},
			},
		})()
		local body = roblox.Instance.new("ScrollingFrame")
		p.body, p.app = body, app
		function p.render()
			p.draws += 1
			for _, child in body:GetChildren() do
				child:Destroy()
			end
			app.screens.Community(body)
		end
		app.init({
			renderApp = p.render,
			renderWhenUp = p.render,
			showToast = function(text)
				table.insert(p.toasts, text)
			end,
			level = function()
				return p.level
			end,
			close = function()
				p.closed = true
			end,
			appId = function()
				return if p.open then "Community" else nil
			end,
			scrollTop = function()
				body.CanvasPosition = roblox.Vector2.new(0, 0)
			end,
			openPeople = function()
				p.people = true
			end,
			width = function()
				return p.width
			end,
			hasRail = function()
				return p.rail
			end,
			isUp = function()
				return p.up
			end,
			setDot = function(on)
				p.dot = on
			end,
			setBack = function(label)
				p.back = label
			end,
			drawIcon = function(parent, size)
				local f = roblox.Instance.new("Frame")
				f.Name = "AppIcon"
				f.Size = roblox.UDim2.fromOffset(size, size)
				f.Parent = parent
				return f
			end,
		})
		local function resume(list)
			local run = table.clone(list)
			table.clear(list)
			for _, thread in run do
				local ok, err = coroutine.resume(thread)
				assert(ok, err)
			end
		end
		function p.tick(seconds)
			p.now += seconds
			resume(waiting)
		end
		function p.frame()
			resume(later)
		end
		function p.fire(name, ...)
			signals[name](...)
		end
		function p.set(name, value)
			attributes[name] = value
			signals[name]()
		end
		function p.find(name, root)
			local d = (root or body):FindFirstChild(name, true)
			assert(d, `no {name} on screen`)
			return d
		end
		function p.shown(name)
			return body:FindFirstChild(name, true) ~= nil
		end
		function p.tap(inst)
			assert(handlers[inst], `{inst.Name} isn't tappable`)
			handlers[inst]()
		end
		function p.turned()
			modules.onSize()
		end
		app.reset()
		p.render()
		return p
	end

	local HOUR = 3600 * 495000
	local function eventOf(kind, n)
		for _, e in Events.LIST do
			if e.kind == kind then
				n -= 1
				if n == 0 then
					return e
				end
			end
		end
		error("no such event")
	end
	local MAPLE, WEST, SOCIAL = eventOf("Route", 1), eventOf("Route", 2), eventOf("Gathering", 1)

	test("community app: opens on Events, in time order, and every page goes Back to its tab", function()
		-- ten seconds into the Social's gathering
		local p = phone(HOUR + SOCIAL.schedule.offset + 10, 12)
		eq(p.surface, "Dark", "the charcoal page")
		eq(p.back, "Home")
		eq(p.find("Status", p.find(SOCIAL.id)):GetAttribute("Phase"), "Gathering", "the Social leads")
		eq(p.shown("AppHeader"), true, "its icon and name")
		local list = p.find("List")
		assert(p.find(MAPLE.id, list).LayoutOrder < p.find(WEST.id, list).LayoutOrder, "Maplewood's run comes first")
		-- an event's page, and back to where the list was
		p.body.CanvasPosition = roblox.Vector2.new(0, 140)
		p.tap(p.find(MAPLE.id, list))
		eq(p.back, "Events", "Back says where it goes")
		eq(p.shown("Tabs"), false, "a page, not the tab")
		eq(p.body.CanvasPosition.Y, 0, "from its top")
		eq(p.app.back(), true)
		p.render()
		p.frame()
		eq(p.back, "Home")
		eq(p.body.CanvasPosition.Y, 140, "where the list was")
		eq(p.app.back(), false, "at a tab, Back closes the app")
		-- the board
		p.fire("LeaderboardUpdate", { top = { { rank = 1, name = "A", jobs = 9 }, { rank = 2, name = "B", jobs = 8 }, { rank = 3, name = "C", jobs = 7 }, { rank = 4, name = "D", jobs = 6, me = true } }, me = { rank = 4, jobs = 6 }, resets = "Starts again soon" })
		p.tap(p.find("SeeAll"))
		assert(p.find("Foot").Text:find("Starts again soon", 1, true), "the whole board")
		eq(p.app.back(), true)
		-- fitness: every level, and a club's page goes back to Fitness
		p.render()
		p.tap(p.find("Fitness"))
		p.tap(p.find("SeeLevels"))
		eq(p.back, "Fitness")
		eq(p.shown("Levels"), true)
		eq(p.app.back(), true)
		p.render()
		p.tap(p.find(MAPLE.id))
		eq(p.back, "Fitness", "opened from Fitness")
		-- opening the app again starts over
		p.app.reset()
		p.render()
		eq(p.find("Events", p.find("Tabs")):GetAttribute("Selected"), true)
	end)

	test("community app: the countdowns tick without drawing again, and a change of status draws once", function()
		local start = HOUR + SOCIAL.schedule.offset
		local p = phone(start - 400, 12)
		local before = p.draws
		eq(p.find("Clock").Text, "6:40")
		eq(p.shown("Invite"), false, "too early to invite")
		p.tick(60)
		eq(p.find("Clock").Text, "5:40", "ticked")
		eq(p.draws, before, "in place")
		p.tick(41)
		eq(p.draws, before + 1, "invitations opened: drawn again")
		p.tap(p.find("Invite"))
		eq(p.people, true, "the People tab")
		p.tick(start + 1 - p.now)
		eq(p.draws, before + 2, "it started gathering")
		eq(p.find("Status"):GetAttribute("Phase"), "Gathering")
		p.tick(start + SOCIAL.gatherSeconds + 1 - p.now)
		eq(p.find("Status"):GetAttribute("Phase"), "In Progress")
		-- over: the next one leads instead, and nothing is on
		p.tick(start + SOCIAL.gatherSeconds + SOCIAL.durationSeconds + 1 - p.now)
		eq(p.find("Caption").Text, "UP NEXT")
		eq(p.shown(MAPLE.id), true)
		-- closed or on the medals, nothing ticks
		p.open = false
		local n = p.draws
		p.tick(3600)
		eq(p.draws, n, "a closed app isn't drawn")
	end)

	test("community app: reminders, directions and a job", function()
		local p = phone(HOUR + 120, 12)
		p.tap(p.find("Bell"))
		eq(p.sent[1]:find("EventAction Remind", 1, true), 1, "to the server")
		eq(p.sent[1]:sub(-5), "false", "off")
		eq(p.find("Bell"):GetAttribute("On"), false, "shown straight away")
		p.tap(p.find("Directions"))
		assert(p.going, "directions on")
		eq(p.delayed ~= nil, true, "the phone goes down")
		p.render()
		eq(p.find("Label", p.find("Directions")).Text, "Stop")
		p.tap(p.find("Directions"))
		eq(p.going, nil, "off again")
		-- on a job, directions wait and the phone stays up; the event says the job comes first
		local q = phone(HOUR + SOCIAL.schedule.offset + 10, 12)
		q.fire("JobUpdate", { id = "x" })
		eq(q.find("Part").Text, "Your job comes first: you can join once it's done.")
		q.tap(q.find("Directions"))
		eq(q.toasts[#q.toasts], "Directions show once your job is done")
		eq(q.delayed, nil, "the phone stays up")
		-- running: no directions, and the checkpoints
		local r = phone(HOUR + MAPLE.schedule.offset + 70, 12)
		r.me = { status = "Running", done = 2, total = 8 }
		r.together = { count = 3, others = { "Maya", "Theo" } }
		r.eventsChanged()
		eq(r.find("Part").Text, "You're running: 2 of 8 checkpoints.")
		assert(r.find("Who").Text:find("3 runners", 1, true), r.find("Who").Text)
		eq(r.shown("Directions"), false, "the run's own guide leads")
	end)

	test("community app: a locked club, turning the phone, and before anything has loaded", function()
		local p = phone(HOUR + 120, 5)
		eq(p.find("Opens", p.find(WEST.id)).Text, `Opens at Level {WEST.requires.level}`)
		-- turned sideways and made bigger: the rail has the header, the two cards sit side by side
		local n = p.draws
		p.turned()
		eq(p.draws, n, "the same width: nothing to do")
		p.width, p.rail = 531, true
		p.turned()
		eq(p.draws, n + 1)
		eq(p.shown("SideBySide"), true)
		eq(p.shown("AppHeader"), false)
		local q = phone(HOUR + 120, 5)
		q.noViews = true
		q.eventsChanged()
		eq(q.find("Text", q.find("Waiting")).Text, "Checking the schedule…")
	end)

	test("community app: medals open from Achievements, Fitness and the notice", function()
		local p = phone(HOUR + 120, 12)
		p.unseen = { RunFirstSteps = true }
		p.medalsChanged()
		eq(p.dot, true, "a dot on the app")
		eq(p.shown("NewDot"), true, "and on the tab")
		p.tap(p.find("Achievements"))
		eq(p.dot, false, "seen")
		eq(p.shown("Outline"), true, "outlined this visit")
		p.tap(p.find("RunDedicatedRunner"))
		eq(p.back, "Achievements")
		for _, d in p.body:GetDescendants() do
			if d.Name == "Medal" then
				eq(d:GetAttribute("OnDark"), true, "drawn for the charcoal page")
			end
		end
		p.app.back()
		p.render()
		p.tap(p.find("Fitness"))
		p.tap(p.find("Medals"))
		eq(p.find("Achievements", p.find("Tabs")):GetAttribute("Selected"), true, "the club's medals")
		-- the notice opens one medal, and Back goes to all of them
		p.app.reset()
		p.app.showMedal("RunFirstSteps")
		p.render()
		eq(p.back, "Achievements")
		p.tap(p.find("ShowOnCard"))
		eq(p.card[1], "RunFirstSteps", "onto the card")
		eq(p.app.back(), true)
		p.render()
		eq(p.shown("AllMedals"), true)
	end)
end


test("the phone draws the new home screen, the Wallet, Maps and Contacts from config (P12.2)", function()
	local phone = require("@lune/fs").readFile("src/client/Controllers/PhoneController.luau")
	for what, line in
		{
			["the grid and dock"] = "homeScreen.draw(apps)",
			["the pack in use, Standard or another, on every app"] = "image = IconPackApp.image(app.id),",
			["pictures keep a tile until they load"] = "track = IconPackApp.watch,",
			["laid out with the phone"] = "homeScreen.place({ expanded = expanded, compact = L.compact, width = sw, height = sh })",
			["the player's own district in the date line"] = "Places.nameOf(Districts, here())",
			["Maps from the districts"] = "Places.sections(Districts, level(), here())",
			["Contacts by district"] = "Places.contacts(Districts, customers, level(),",
			["the Wallet"] = "WalletView.draw(walletKit, body, 1, {",
			["a locked app's own shake"] = "homeScreen.iconOf(app.id)",
		}
	do
		eq(phone:find(line, 1, true) ~= nil, true, what)
	end
	-- the 25 it says is the 25 the server keeps
	local economy = require("@lune/fs").readFile("src/server/Services/EconomyService.luau")
	eq(phone:match("PAYMENTS_KEPT = (%d+)"), economy:match("MAX_TRANSACTIONS = (%d+)"), "as many payments as the server keeps")
	-- phone files: no district names typed in (Department 12's rule)
	for line in phone:gmatch("[^\n]+") do
		if not line:match("^%s*%-%-") then
			for _, word in { "Maplewood", "Westbridge", "Cedarbrook" } do
				eq(line:find(word, 1, true), nil, `no "{word}": {line}`)
			end
		end
	end
	-- and the phone writes no Player attributes
	eq(phone:find("player:SetAttribute", 1, true), nil, "no attributes")
end)


-- Shopping's flat clothes shown worn (2026-12-23).
do
	local WornView = require("../src/client/Phone/WornView")

	test("Shopping: the flat clothes are shown worn, everything else as before", function()
		local worn = {}
		for _, item in Lifestyle.ITEMS do
			if WornView.can(item) then
				table.insert(worn, item.id)
			end
		end
		table.sort(worn)
		eq(
			table.concat(worn, " "),
			"ThreadsClassicTShirt ThreadsDenimJacket ThreadsDenimJeans ThreadsHoodie ThreadsLeatherJacket ThreadsWorkShirt",
			"the six flat pieces"
		)
		eq(WornView.can(nil), false, "no product")
		eq(WornView.can({ look = "Shirt2D" }), false, "its art isn't made yet")
		eq(WornView.can({ look = "Accessory3D", art = "rbxassetid://1" }), false, "a 3D piece keeps its picture")
		for look, parts in WornView.PARTS do
			ok(#parts <= 8, `{look}: only the parts it covers`)
			ok(table.find(parts, "Head") == nil, `{look}: no head`)
		end
		local src = require("@lune/fs").readFile("src/client/Controllers/ShopApps.luau")
		local _, uses = src:gsub("worn = true", "")
		eq(uses, 3, "the banner, the cards and the product page; not the Wardrobe")
		-- (Fashion) a plain body, never the player's, and refused where classic clothing can't show
		ok(src:find("WornView.attach(tile, item, flat, ClassicFit.blocked)", 1, true) ~= nil, "ClassicFit is asked")
		local own = require("@lune/fs").readFile("src/client/Phone/WornView.luau")
		ok(own:find("LocalPlayer", 1, true) == nil, "never the player's own body")
		ok(own:find("FromUserId", 1, true) == nil, "nor anyone else's")
	end)

	-- (Fashion, 2026-12-23) nothing tells us a figure has been drawn, so the wait leaves room for a slow
	-- phone; the flat picture is up all that time
	test("Shopping: the flat picture stays up while a slow phone draws the figure", function()
		ok(WornView.HOLD >= 2, `long enough ({WornView.HOLD})`)
		local own = require("@lune/fs").readFile("src/client/Phone/WornView.luau")
		local wait = own:find("task.wait(WornView.HOLD)", 1, true)
		local gone = own:find("flat.Visible = false", 1, true)
		ok(wait ~= nil and gone ~= nil and wait < gone, "it goes only after the wait")
		ok(own:find("flat.Visible = false", gone + 1, true) == nil, "and nowhere else")
	end)

	-- (Executive Development, 2026-12-23) legs that just ended at the cuffs read as shorts
	test("Shopping: worn jeans stand in plain shoes", function()
		for _, cuff in { { 1, 1 }, { 0.8, 1.1 } } do
			local width, depth = cuff[1], cuff[2]
			local s = WornView.shoe(width, depth)
			ok(s.wide < width and s.wide > width * 0.7, "narrower than the cuff, so the hem stands out")
			ok(s.tall >= width * 0.3, "tall enough to see on a card")
			ok(s.heel < depth / 2, "the heel is under the cuff")
			ok(s.toe + s.wide / 2 >= depth / 2 + 0.2 * width, "the toe shows in front of it")
			ok(s.toe + s.wide / 2 <= depth, "and isn't a clown's")
		end
		local own = require("@lune/fs").readFile("src/client/Phone/WornView.luau")
		ok(own:find('for _, side in { "Left", "Right" } do\n\t\tlocal cuff = figure:FindFirstChild(side .. "Foot")', 1, true) ~= nil, "one under each cuff; none on a shirt, which has no legs")
		local a, b = own:find("figure:FindFirstChild(side .. \"Foot\")", 1, true), own:find("figure:GetBoundingBox()", 1, true)
		ok(a ~= nil and b ~= nil and a < b, "there before the camera is placed, so they're in the picture")
	end)

	test("Shopping: only the cards on screen have a figure", function()
		-- a list 200 tall at 100, with cards 80 tall
		local function near(top: number, has: boolean): boolean
			return WornView.wanted(top, 80, 100, 200, has)
		end
		eq(near(150, false), true, "on screen")
		eq(near(330, false), true, "just below")
		eq(near(345, false), false, "further below: not made")
		eq(near(345, true), true, "but one already there stays")
		eq(near(425, true), false, "until it's well away")
		eq(near(-25, false), false, "well above: not made")
		eq(near(-185, true), false, "gone above")
		eq(WornView.wanted(150, 0, 100, 200, false), false, "not laid out yet")
		-- thirty cards in two columns, scrolled down and back up: never more than a few at once
		local has = {}
		for step = 0, 800 do
			local scroll = if step <= 400 then step * 5 else (800 - step) * 5
			local n = 0
			for i = 0, 29 do
				local top = 100 + (i // 2) * 150 - scroll
				has[i] = WornView.wanted(top, 140, 100, 200, has[i] == true)
				n += if has[i] then 1 else 0
			end
			ok(n <= 8, `a few ({n} at {scroll})`)
			ok(n >= 2, "the ones on screen are there")
		end
		-- the whole figure fits the picture: from the front, and from a little above and to either side
		-- (each corner's place in the picture worked out here: 1 is the picture's edge)
		local roblox = require("@lune/roblox")
		for _, size in { { 4, 3, 1 }, { 2, 4, 1.4 }, { 1, 1, 1 } } do
			for _, from in { { 0, 0, -1 }, { -0.2, 0.08, -1 }, { -0.42, 0.1, -1 }, { 0.6, 0.3, -1 } } do
				for _, shape in { 0.8, 1, 1.35, 3 } do
					local d = WornView.distance(size[1], size[2], size[3], from, shape)
					local eye = roblox.Vector3.new(from[1], from[2], from[3]).Unit
					local right = eye:Cross(roblox.Vector3.new(0, 1, 0)).Unit
					local up = right:Cross(eye).Unit
					local edge = 0
					for corner = 0, 7 do
						local at = roblox.Vector3.new(
							size[1] * (corner % 2 - 0.5),
							size[2] * (corner // 2 % 2 - 0.5),
							size[3] * (corner // 4 - 0.5)
						)
						local reach = (d - at:Dot(eye)) * math.tan(math.rad(WornView.FOV / 2))
						edge = math.max(edge, math.abs(at:Dot(right)) / reach / shape, math.abs(at:Dot(up)) / reach)
					end
					ok(edge <= 0.9, `room at the cuffs and the hem ({edge})`)
					ok(edge >= 0.85, `and not small ({edge})`)
				end
			end
		end
	end)
end

-- Shopping itself, run off Studio with stand-in services (P12.2 step 3): what shows at each level,
-- what's new, going in and Back, and buying.
do
	local fs = require("@lune/fs")
	local luau = require("@lune/luau")
	local roblox = require("@lune/roblox")
	local RealKit = require("../src/client/Phone/Kit")
	local Shelf = require("../src/client/Phone/Shelf")
	local ShopView = require("../src/client/Phone/ShopView")
	local ShopTokens = require("../src/client/Phone/Tokens")
	local ToolChoice = require("../src/client/Phone/ToolChoice")
	local E = roblox.Enum
	local modules = {
		NPCs = NPCs,
		ToolChoice = ToolChoice,
		Apps = Apps,
		Hartwell = { LOOKS = {} },
		Items = Items,
		Jobs = Jobs,
		Lifestyle = Lifestyle,
		Format = Format,
		Tokens = ShopTokens,
		Shelf = Shelf,
		ShopView = ShopView,
		WornView = { attach = function() end },
		ClothingPlan = require("../src/shared/Util/ClothingPlan"),
		IconPacks = IconPacks,
		PackView = require("../src/client/Phone/PackView"),
		Wallpapers = Wallpapers,
		Theme = {
			Colors = setmetatable({}, {
				__index = function(_, name)
					return if name == "White" then roblox.Color3.new(1, 1, 1) else roblox.Color3.fromRGB(15, 27, 45)
				end,
			}),
			Fonts = { Heavy = E.Font.BuilderSansExtraBold, Bold = E.Font.BuilderSansBold, Medium = E.Font.BuilderSansMedium },
		},
	}
	local taps = {}
	local function signal(inst)
		return {
			Connect = function(_, fn)
				taps[inst] = fn
				return { Disconnect = function() end }
			end,
		}
	end
	roblox.implementProperty("GuiButton", "Activated", signal, function() end)
	pcall(function() -- (the Community test may have done it already)
		roblox.implementMethod("Instance", "GetPropertyChangedSignal", function()
			return {
				Connect = function()
					return { Disconnect = function() end }
				end,
			}
		end)
	end)

	-- a phone with Shopping in it
	local function shopPhone(level: number, options: { [string]: any }?)
		local o = options or {}
		local p: any = { level = level, width = o.width or 248, toasts = {}, sent = {}, opened = {}, cash = o.cash or 100000 }
		local waiting = {}
		local signals = {}
		local kitEnv = {
			Instance = roblox.Instance,
			Color3 = roblox.Color3,
			UDim = roblox.UDim,
			UDim2 = roblox.UDim2,
			Vector2 = roblox.Vector2,
			Enum = E,
			ColorSequence = roblox.ColorSequence,
			ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
			connect = function(inst, _, fn)
				taps[inst] = fn
			end,
		}
		p.env = kitEnv
		local plain = RealKit.new(kitEnv, {})
		local function path(name: string): any
			return setmetatable({ name = name }, {
				__index = function(_, key)
					if key == "FindFirstChild" or key == "WaitForChild" then
						return function() end
					end
					return path(key)
				end,
			})
		end
		local character = {
			GetAttribute = function(_, name)
				return if name == "ThreadsOn" then p.on else nil
			end,
			GetAttributeChangedSignal = function()
				return { Connect = function() end }
			end,
		}
		local player = {
			Character = character,
			CharacterAdded = { Connect = function() end },
			GetAttribute = function(_, name)
				return if name == "Cash" then p.cash else nil
			end,
		}
		local function screen(name)
			return {
				init = function(given)
					p[name .. "Context"] = given
				end,
				reset = function() end,
				isOnPage = function()
					return p[name .. "Page"] == true
				end,
				back = function()
					local was = p[name .. "Page"] == true
					p[name .. "Page"] = false
					return was
				end,
				render = function(body, order)
					local f = roblox.Instance.new("Frame")
					f.Name = name .. "Screen"
					f.LayoutOrder = order
					f.Size = roblox.UDim2.new(1, 0, 0, 40)
					f.Parent = body
				end,
			}
		end
		local controllers = {
			Kit = {
				new = function(_, opts)
					p.kit = RealKit.new(kitEnv, opts)
					return p.kit
				end,
			},
			Pieces = { get = function() end },
			ClassicFit = {
				MESSAGE = "Classic clothing can't show on your avatar.",
				blocks = function(_, item)
					return p.unfit == item.id
				end,
			},
			OwnClothes = {
				MESSAGE = "Your own clothes would hide it.",
				hides = function()
					return false
				end,
			},
			ClothingLoader = {
				prefetch = function(item)
					p.prefetched = item.id
				end,
				state = function()
					return "ready"
				end,
				isReady = function()
					return true
				end,
				ensure = function()
					return "ready"
				end,
			},
			WallpaperApp = screen("Wallpaper"),
			IconPackApp = screen("IconPack"),
			Net = {
				func = function(name)
					return {
						InvokeServer = function(_, ...)
							if name == "GetWallpapers" then
								return { current = o.wallpaper, owned = o.wallpapers or {} }
							elseif name == "GetIconPacks" then
								return { current = o.pack, owned = o.packs or {} }
							end
							table.insert(p.sent, table.concat({ name, tostring((...)) }, " "))
							return p.answer or { ok = true }
						end,
					}
				end,
				event = function()
					return { FireServer = function() end, OnClientEvent = { Connect = function() end } }
				end,
			},
		}
		local services = {
			ReplicatedStorage = path("ReplicatedStorage"),
			ContentProvider = {},
			SoundService = { FindFirstChild = function() end },
		}
		local function load(name: string): any
			return luau.load(fs.readFile(`src/client/Controllers/{name}.luau`), {
			debugName = name,
			environment = {
				game = {
					GetService = function(_, name)
						return services[name]
					end,
				},
				script = path(name),
				require = function(at)
					local found = controllers[at.name] or modules[at.name]
					assert(found, `no stand-in for {at.name}`)
					return found
				end,
				Instance = roblox.Instance,
				Vector2 = roblox.Vector2,
				Vector3 = roblox.Vector3,
				CFrame = roblox.CFrame,
				UDim = roblox.UDim,
				UDim2 = roblox.UDim2,
				Color3 = roblox.Color3,
				ColorSequence = roblox.ColorSequence,
				NumberSequence = roblox.NumberSequence,
				Enum = E,
				task = {
					spawn = function(fn)
						coroutine.wrap(fn)()
					end,
					defer = function() end,
					delay = function() end,
					wait = function()
						table.insert(waiting, coroutine.running())
						return coroutine.yield()
					end,
				},
			},
			})()
		end
		if o.real then -- (Phone Studio's own two screens, instead of the stand-ins)
			controllers.WallpaperApp = load("WallpaperApp")
			controllers.IconPackApp = load("IconPackApp")
		end
		local app = load("ShopApps")
		local view = roblox.Instance.new("Frame")
		view.Size = roblox.UDim2.fromOffset(p.width + 28, 560)
		local body = roblox.Instance.new("ScrollingFrame")
		body.Parent = view
		p.view, p.body, p.app = view, body, app
		function p.render()
			for _, child in body:GetChildren() do
				child:Destroy()
			end
			app.screens[p.appId or "Shopping"](body)
		end
		local context = {
			-- (with what the engine would measure: the page's width, and pictures there at once)
			make = function(class, props, children)
				local inst = plain.make(class, props, children)
				if inst:IsA("GuiObject") then
					inst.AbsoluteSize = roblox.Vector2.new(p.width, 100)
				end
				if inst:IsA("ImageLabel") then
					inst.IsLoaded = true
				end
				return inst
			end,
			corner = plain.corner,
			text = function(props)
				local base = { BackgroundTransparency = 1, TextSize = 14, Font = E.Font.BuilderSansBold }
				for k, v in props do
					base[k] = v
				end
				return plain.make("TextLabel", base)
			end,
			card = function() end,
			sectionTitle = function(parent, order, title)
				return plain.text("Min", { Text = title, LayoutOrder = order, Parent = parent })
			end,
			showToast = function(text)
				table.insert(p.toasts, text)
			end,
			renderApp = p.render,
			openApp = function(id)
				table.insert(p.opened, id)
			end,
			level = function()
				return p.level
			end,
			player = player,
			appView = view,
			appId = function()
				return p.appId or "Shopping"
			end,
			scrollTop = function() end,
			closePhone = function() end,
			width = function()
				return p.width
			end,
			setBack = function(label)
				p.back = label
			end,
		}
		app.init(context)
		if o.real then
			local own = table.clone(context) :: any
			own.card, own.sectionTitle = app.studioCard, app.studioTitle
			own.setWallpaper = function(image)
				p.wallpaper = image
			end
			own.isShowing = app.showingWallpapers
			controllers.WallpaperApp.init(own)
		end
		function p.own(...)
			local owned = {}
			for _, id in { ... } do
				owned[id] = {}
			end
			app.setInventory({ owned = owned, worn = o.worn or {} })
		end
		p.own()
		function p.shown(name)
			return body:FindFirstChild(name, true) ~= nil
		end
		function p.find(name, root)
			local d = (root or body):FindFirstChild(name, true)
			assert(d, `no {name} on screen`)
			return d
		end
		function p.tap(inst)
			assert(taps[inst], `{inst.Name} isn't tappable`)
			taps[inst]()
		end
		-- the phone's Back button (PhoneController): draws again when the app went back a screen
		function p.goBack()
			local went = app.back("Shopping")
			if went then
				p.render()
			end
			return went
		end
		function p.cards()
			local out = {}
			for _, d in p.find("Products"):GetChildren() do
				if d:IsA("TextButton") then
					out[d.LayoutOrder] = d.Name
				end
			end
			return out
		end
		function p.blocks()
			local out = {}
			for _, d in p.find("Categories"):GetDescendants() do
				if d:IsA("TextButton") then
					table.insert(out, d)
				end
			end
			table.sort(out, function(a, b)
				return a.LayoutOrder < b.LayoutOrder
			end)
			return out
		end
		function p.words(root)
			local out = {}
			for _, d in (root or body):GetDescendants() do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
					table.insert(out, d.Text)
				end
			end
			return table.concat(out, " | ")
		end
		app.reset()
		p.render()
		return p
	end
	--PREVIEW

	local function names(p): string
		local out = {}
		for _, b in p.blocks() do
			local count = b:FindFirstChild("Count", true)
			table.insert(out, b.Name .. (if count then " " .. count.Label.Text else ""))
		end
		return table.concat(out, ", ")
	end

	test("shopping: at Level 1 only Phone Studio, full width, and when the next opens (P12.2 step 3)", function()
		local p = shopPhone(1)
		eq(names(p), "PhoneStudio")
		eq(p.blocks()[1].Size.X.Scale, 1, "full width")
		eq(p.blocks()[1].Art.Size.Y.Offset, 150, "and taller")
		local art = p.blocks()[1].Art.Size
		eq(`{art.X.Scale} {art.X.Offset}`, "1 0", "its photo as wide as the page")
		-- on the biggest sideways phones it would be a thin strip: a shorter photo, its name beside it
		local big = shopPhone(1, { width = 532 })
		art = big.blocks()[1].Art.Size
		eq(`{art.X.Scale} {art.X.Offset} {art.Y.Offset}`, "0 345 150", "at most 2.3 times its height")
		eq(big.blocks()[1].Names.Size.X.Offset, -357, "the name has the rest")
		-- (an iPhone 17 Pro sideways, seen in Studio: under the photo, its name was below the fold)
		art = shopPhone(1, { width = 438 }).blocks()[1].Art.Size
		eq(`{art.X.Scale} {art.X.Offset} {art.Y.Offset}`, "0 286 150", "a narrower photo, the name's 140 beside it")
		-- every page: the photo keeps its shape, and a name beside it has its room
		for width = 280, 640, 2 do
			local photo, height = ShopView.photoBeside(width), ShopView.photoHeight(width)
			local shape = (photo or width) / height
			assert(shape >= 1.7 and shape <= 2.3, `{width}: {shape}`)
			assert(not photo or width - photo >= 152, `{width}: the name's room`)
			assert(height <= 178, `{width}: not much taller`)
		end
		-- a small phone sideways keeps the full width, a little taller
		art = shopPhone(1, { width = 376 }).blocks()[1].Art.Size
		eq(`{art.X.Scale} {art.X.Offset} {art.Y.Offset}`, "1 0 164")
		-- three across: a little taller only on the largest phones
		for width, height in { [376] = 80, [532] = 80, [595] = 90 } do
			eq(shopPhone(10, { width = width }).blocks()[1].Art.Size.Y.Offset, height, `{width}`)
		end
		eq(p.shown("Banner"), false, "nothing new to buy yet")
		eq(p.find("More").Text.Text, "More categories appear here as you level up. The next opens at Level 2.")
		eq(p.find("Note").Text, "Icon packs", "what's inside at this level (the wallpapers open at Level 2)")
		eq(p.back, "Home")
		eq(p.goBack(), false, "Back goes home")
		-- inside: no tab bar for one tab
		p.tap(p.blocks()[1])
		eq(p.back, "Shopping")
		eq(p.find("StudioTabs").Visible, false)
		eq(p.shown("IconPackScreen"), true, "the icon packs")
		eq(p.goBack(), true)
		eq(names(p), "PhoneStudio", "back at the blocks")
	end)

	test("shopping: the categories and counts of the approved pictures (Levels 2 and 10)", function()
		eq(names(shopPhone(2)), "Equipment 1, Clothing 2, Accessory 2, Furniture 6, PhoneStudio")
		local p = shopPhone(10)
		eq(names(p), "Equipment 9, Vehicle 3, Clothing 10, Accessory 5, Furniture 36, PhoneStudio")
		local labels = {}
		for _, b in p.blocks() do
			table.insert(labels, b.Names.Label.Text)
		end
		eq(table.concat(labels, ", "), "Equipment, Vehicles, Clothing, Accessories, Home & Furnishings, Phone Studio")
		eq(p.shown("More"), false, "no note once there's more than one")
		eq(p.shown("New"), false, "nothing new: no dots")
		eq(p.shown("Banner"), false, "and no banner")
		-- two across, or three on a wide page
		eq(#p.find("Row"):GetChildren() - 1, 2, "two across")
		eq(#shopPhone(10, { width = 531 }).find("Row"):GetChildren() - 1, 3, "three on the bigger sideways phone")
		eq(#shopPhone(10, { width = 376 }).find("Row"):GetChildren() - 1, 3, "and on a small sideways one")
	end)

	test("shopping: nothing shows before its level, and everything after it, at every level", function()
		for level = 1, 30 do
			local p = shopPhone(level)
			local seen = {}
			local counts = {}
			for _, b in p.blocks() do
				if b.Name ~= "PhoneStudio" then
					counts[b.Name] = tonumber(b:FindFirstChild("Count", true).Label.Text)
				end
			end
			do
				for id, count in counts do
					p.app.show(id)
					local cards = p.cards()
					local products = 0
					for _, card in cards do
						local item = Items.get(card) or Lifestyle.get(card)
						if item then
							products += 1
							seen[card] = true
							assert((item.requires.level or 0) <= level, `{card} at Level {level}`)
						else
							assert(Items.bundle(card), card)
						end
					end
					eq(products, count, `{id} at Level {level}: the block's number is its products`)
				end
			end
			for _, category in Items.SHOP_CATEGORIES do
				for _, item in Items.shopList(category.id) do
					eq(seen[item.id] == true, (item.requires.level or 0) <= level, `{item.id} at Level {level}`)
				end
			end
		end
	end)

	test("shopping: the same products, prices and order as before, and a product's own page", function()
		local p = shopPhone(10)
		p.app.show("Clothing")
		local want = {}
		for i, item in Items.shopList("Clothing") do
			want[i] = item.id
			local card = p.find(item.id)
			eq(card.Price.Amount.Text, Format.cash(item.price), item.id)
		end
		eq(table.concat(p.cards(), " "), table.concat(want, " "))
		eq(p.find("CategoryHeading").Line.Heading.Text, "Clothing")
		eq(p.find("CategoryHeading").Note.Text, "10 products")
		p.tap(p.find("ThreadsLeatherJacket"))
		eq(p.back, "Clothing", "‹ Clothing")
		eq(p.prefetched, "ThreadsLeatherJacket", "clothing starts loading (F07.3)")
		assert(p.words():find("Buy for $200", 1, true), "its Buy button")
		eq(p.goBack(), true)
		eq(p.back, "Shopping")
		eq(p.shown("Products"), true, "back in the category")
		eq(p.goBack(), true)
		eq(p.shown("Categories"), true, "then the blocks")
		eq(p.goBack(), false, "then home")
	end)

	test("shopping: what's new, in the approved words, until it's been looked at", function()
		-- Level 2, all of it unseen (furniture is counted under the Home app)
		local p = shopPhone(2)
		p.app.setUnseen(6, 7)
		p.render()
		eq(p.find("Banner").Words.Caption.Level.Text, "NEW AT LEVEL 2")
		eq(p.find("Banner").Words.Title.Text, "11 new products")
		eq(p.find("Banner").Words.Text.Text, "Clothes, tools and home decor")
		for _, b in p.blocks() do
			eq(b:FindFirstChild("New", true) ~= nil, b.Name ~= "PhoneStudio", b.Name)
		end
		-- Level 10: the two pieces of clothing and the three rugs
		p = shopPhone(10)
		p.app.setUnseen(2, 3)
		p.render()
		eq(p.find("Banner").Words.Title.Text, "5 new products")
		eq(p.find("Banner").Words.Text.Text, "Including the Leather Jacket")
		p.tap(p.find("Banner"))
		eq(p.find("CategoryHeading").Note.Text, "10 products · 2 new", "the banner opens its category")
		eq(p.find("ThreadsLeatherJacket"):FindFirstChild("NewTag", true) ~= nil, true)
		eq(p.find("ThreadsClassicTShirt"):FindFirstChild("NewTag", true), nil)
		-- looking at one and coming back keeps its tag; leaving the category clears it
		p.tap(p.find("ThreadsLeatherJacket"))
		p.goBack()
		eq(p.find("ThreadsLeatherJacket"):FindFirstChild("NewTag", true) ~= nil, true, "still New while the category is open")
		p.goBack()
		eq(p.find("Banner").Words.Title.Text, "3 new products", "the rugs are left")
		assert(p.find("Banner").Words.Text.Text:find("^Including the "), "one of them named")
		eq(p.find("Clothing"):FindFirstChild("New", true), nil, "seen")
		eq(p.find("Furniture"):FindFirstChild("New", true) ~= nil, true)
		-- the Home app still counts its three, but these have been seen here
		p.app.show("Furniture")
		p.goBack()
		p.app.setUnseen(0, 3)
		p.render()
		eq(p.shown("Banner"), false, "hides when nothing is new")
		eq(p.shown("New"), false)
	end)

	test("shopping: the banner lists only what can be bought now", function()
		-- Level 5: the bicycle leads; its basket needs it first
		local p = shopPhone(5)
		p.app.setUnseen(6, 3)
		p.render()
		eq(p.find("Banner").Words.Text.Text, "Including the Cruiser Bicycle")
		local before = tonumber(p.find("Banner").Words.Title.Text:match("%d+"))
		p.own("CruiserBicycle")
		p.render()
		eq(tonumber(p.find("Banner").Words.Title.Text:match("%d+")), before, "the bicycle is owned, and its basket can be bought")
		-- (2026-12-23) Level 11's two tools are on sale: new at Level 11, never "Coming soon"
		p = shopPhone(11)
		p.app.setUnseen(2, 0)
		p.render()
		local newThere = false
		for _, b in p.blocks() do
			if b.Name == "Equipment" then
				newThere = b:FindFirstChild("New", true) ~= nil
			end
		end
		eq(newThere, true, "Level 11's two on sale there are new")
		p.app.show("Equipment")
		for _, id in { "ProPushBroom", "ProLitterPicker" } do
			local remark = p.find(id):FindFirstChild("Remark", true)
			eq(remark == nil or remark.Text ~= "Coming soon", true, `{id}: on sale, not "Coming soon"`)
		end
	end)

	test("shopping: owned, worn, and why something can't be bought yet, on the cards", function()
		local p = shopPhone(10, { worn = { Shirt = "ThreadsHoodie" } })
		p.own("ThreadsClassicTShirt", "ThreadsHoodie")
		p.unfit = "ThreadsLeatherJacket"
		p.app.show("Clothing")
		eq(p.find("ThreadsClassicTShirt").Price.Owned.Label.Text, "Owned")
		eq(p.find("ThreadsClassicTShirt").Price.Amount.Visible, true, "with what it cost")
		eq(p.find("ThreadsHoodie").Price.Owned.Label.Text, "Saved", "worn, but not on the body: never 'Wearing' (Part R)")
		eq(p.find("ThreadsWorkShirt").Price:FindFirstChild("Owned"), nil)
		eq(p.find("ThreadsLeatherJacket"):FindFirstChild("Remark", true).Text, "Not for your avatar", "said before anyone pays")
		-- the bicycle's parts, and the kit after them
		p.app.show("Vehicle")
		eq(table.concat(p.cards(), " "), "CruiserBicycle FrontCargoBasket RearRackPanniers ProDeliveryKit")
		eq(p.find("CategoryHeading").Note.Text, "3 products · 1 kit")
		eq(p.find("FrontCargoBasket"):FindFirstChild("Remark", true).Text, "Needs the Cruiser Bicycle")
		p.tap(p.find("ProDeliveryKit"))
		eq(p.toasts[1], "Includes the Front Cargo Basket and the Rear Rack and Panniers. 🔒 Needs the Cruiser Bicycle")
		p.own("CruiserBicycle", "FrontCargoBasket")
		p.render()
		eq(p.find("ProDeliveryKit").Price.Amount.Text, "$100", "only the part that's missing")
		p.own("CruiserBicycle", "FrontCargoBasket", "RearRackPanniers")
		p.render()
		eq(p.find("ProDeliveryKit").Price.Owned.Label.Text, "Owned")
		p.tap(p.find("ProDeliveryKit"))
		eq(p.opened[1], "Garage")
		-- the kit waits for its last part's level
		local five = shopPhone(5)
		five.app.show("Vehicle")
		eq(table.concat(five.cards(), " "), "CruiserBicycle FrontCargoBasket")
	end)

	test("shopping: buying is still one confirm sheet, and never wears a garment (F07.3)", function()
		local p = shopPhone(10, { cash = 500 })
		p.app.show(nil, "ThreadsLeatherJacket", true)
		local sheet = p.find("PurchaseSheet", p.view)
		local words = p.words(sheet)
		for _, w in { "Confirm purchase", "Leather Jacket", "Price", "$200", "Your balance", "$500", "After purchase", "$300", "Cancel", "Confirm" } do
			assert(words:find(w, 1, true), `the sheet says {w}`)
		end
		eq(#p.sent, 0, "nothing sent yet")
		local function button(label)
			for _, d in p.find("PurchaseSheet", p.view):GetDescendants() do
				if d:IsA("TextButton") and d.Text == label then
					return d
				end
			end
			error(`no {label} button`)
		end
		p.tap(button("Confirm"))
		eq(table.concat(p.sent, ", "), "BuyItem ThreadsLeatherJacket", "one purchase, and nothing put on")
		words = p.words(p.find("PurchaseSheet", p.view))
		for _, w in { "Purchase complete", "Wear it now", "Done", "Your Wallet shows the payment." } do
			assert(words:find(w, 1, true), `then {w}`)
		end
		-- a refusal closes the sheet and says why
		p = shopPhone(10)
		p.answer = { ok = false, message = "Not enough cash" }
		p.app.show(nil, "CruiserBicycle", true)
		p.tap(button("Confirm"))
		eq(p.toasts[1], "Not enough cash")
		eq(p.view:FindFirstChild("PurchaseSheet", true), nil)
		-- Cancel buys nothing
		p.app.show(nil, "CruiserBicycle", true)
		local sent = #p.sent
		p.tap(button("Cancel"))
		eq(#p.sent, sent)
	end)

	-- (2026-12-23, seen on the iPhone 7) the sheet stood under "Smaller", home and close, and its top
	-- was off the screen
	test("shopping: on the bigger sideways phone the purchase sheet fits beside the buttons", function()
		local Layout = require("../src/shared/Util/PhoneLayout")
		local p = shopPhone(10, { cash = 500 })
		local rail = roblox.Instance.new("Frame")
		rail.Name = "Rail"
		rail.Size = roblox.UDim2.new(0, Layout.RAIL, 1, 0)
		rail.Visible = false
		rail.Parent = p.view
		local function panel()
			return p.find("Panel", p.find("PurchaseSheet", p.view))
		end
		-- what's in it, top to bottom, when every line of text is one line high
		local function tall(inner)
			local pad = inner:FindFirstChildWhichIsA("UIPadding")
			local sum, n = pad.PaddingTop.Offset + pad.PaddingBottom.Offset, 0
			for _, c in inner:GetChildren() do
				if c:IsA("GuiObject") then
					sum += math.max(c.Size.Y.Offset, if c:IsA("TextLabel") then c.TextSize * 1.25 else 0)
					n += 1
				end
			end
			return sum + (n - 1) * 8
		end
		p.app.show(nil, "ThreadsLeatherJacket", true)
		eq(panel().Size.X.Offset, -20, "no strip: right across")
		eq(panel().Position.Y.Offset, -30, "above the home bar")
		rail.Visible = true
		p.render()
		eq(panel().Size.X.Offset, -20 - Layout.RAIL, "beside the strip")
		eq(panel().Position.X.Offset, Layout.RAIL / 2, "in the middle of what's left")
		ok(tall(panel()) <= 200, `short enough to confirm ({tall(panel())})`)
		local words = p.words(p.find("PurchaseSheet", p.view))
		for _, w in { "Confirm purchase", "Leather Jacket", "Price", "$200", "Your balance", "$500", "After purchase", "$300", "Cancel", "Confirm" } do
			assert(words:find(w, 1, true), `the sheet still says {w}`)
		end
		for _, d in panel():GetDescendants() do
			if d:IsA("TextButton") and d.Text == "Confirm" then
				p.tap(d)
				break
			end
		end
		ok(tall(panel()) <= 200, `and when it's bought ({tall(panel())})`)
		words = p.words(p.find("PurchaseSheet", p.view))
		for _, w in { "Purchase complete", "Wear it now", "Done", "Your Wallet shows the payment." } do
			assert(words:find(w, 1, true), `then {w}`)
		end
	end)

	test("shopping: a link to something not reached yet opens its category, never the product", function()
		local p = shopPhone(3)
		p.app.show(nil, "ThreadsHoodie")
		eq(p.toasts[1], "Casual Hoodie unlocks at Level 5")
		eq(p.shown("Products"), true)
		eq(p.find("CategoryHeading").Line.Heading.Text, "Clothing")
		-- a category with nothing reached: the blocks
		p.app.show(nil, "FrontCargoBasket", true)
		eq(p.shown("Categories"), true)
		eq(p.view:FindFirstChild("PurchaseSheet", true), nil, "and no sheet")
		-- a bike part opens in Vehicles, and says it's the shop's, not a Pro tool
		p = shopPhone(7)
		p.app.show(nil, "RearRackPanniers")
		eq(p.back, "Vehicles")
		local words = p.words()
		eq(words:find("Professional", 1, true), nil, "no tool tier")
		assert(words:find("Spoke & Pedal", 1, true), "its shop")
		assert(words:find("Choose what's fitted in the Garage app.", 1, true), "vehicle wording")
		p.goBack()
		eq(p.find("CategoryHeading").Line.Heading.Text, "Vehicles", "no dead end")
	end)

	test("shopping: Phone Studio inside, and links to it", function()
		local p = shopPhone(2)
		eq(p.WallpaperContext, nil, "the phone sets the wallpapers up")
		eq(p.IconPackContext.card, p.app.studioCard, "drawn with the page's own card")
		p.app.showStudio("Wallpapers")
		eq(p.back, "Shopping")
		eq(p.find("CategoryHeading").Line.Heading.Text, "Phone Studio")
		eq(p.find("StudioTabs").Visible, true)
		eq(p.shown("WallpaperScreen"), true)
		eq(p.app.showingWallpapers(), true, "updates redraw it")
		p.tap(p.find("IconPacks"))
		eq(p.shown("IconPackScreen"), true)
		eq(p.app.showingWallpapers(), false)
		-- one pack's page: Back names the list, and goes there first
		p.IconPackPage = true
		p.render()
		eq(p.back, "Icon packs")
		eq(p.shown("StudioTabs"), false)
		eq(p.goBack(), true)
		eq(p.back, "Shopping")
		eq(p.goBack(), true)
		eq(p.back, "Home")
	end)

	test("phone studio: the wallpapers as approved, in three groups with their prices, on charcoal", function()
		local C = ShopTokens.COLORS
		local cash, free = Wallpapers.ofKind("Cash"), Wallpapers.ofKind("Free")
		local p = shopPhone(10, { real = true, wallpaper = "BlueHour", wallpapers = { [cash[2].id] = true } })
		p.app.showStudio("Wallpapers")
		local words = p.words()
		for _, w in {
			`FREE · {#free}`,
			`{Format.cash(Wallpapers.CASH_PRICE)} EACH · {#cash}`,
			`PREMIUM · {Format.robux(Wallpapers.ROBUX_PRICE)} EACH · {#Wallpapers.ofKind("Robux")}`,
			"All",
			"Owned",
		} do
			assert(words:find(w, 1, true), `says {w}`)
		end
		eq(words:find("R$", 1, true), nil, "the Robux icon")
		local tiles = 0
		for _, d in p.body:GetDescendants() do
			if d:IsA("ImageButton") then
				tiles += 1
				local w = Wallpapers.get(d.Name)
				local want = if d.Name == "BlueHour"
					then "✓ In use"
					elseif w.kind == "Free" then "Free"
					elseif d.Name == cash[2].id then "✓ Owned"
					else Wallpapers.priceText(w)
				eq(d.Tag.Text, want, d.Name)
				eq(d:FindFirstChildOfClass("UIStroke") ~= nil, d.Name == "BlueHour", "the one in use has the ring")
			end
		end
		eq(tiles, #Wallpapers.LIST, "all of them")
		local grid = p.find("Grid"):FindFirstChildOfClass("UIGridLayout")
		assert(grid.CellSize.X.Offset * 3 + 16 <= 248, "three across")
		-- a filter, a picture large, Back to the list, and one purchase asked of the server
		p.tap(p.find("Owned"))
		local shown = 0
		for _, d in p.body:GetDescendants() do
			shown += if d:IsA("ImageButton") then 1 else 0
		end
		eq(shown, #free + 1, "the free ones and the one bought")
		p.tap(p.find(cash[2].id))
		eq(p.back, "Wallpapers")
		eq(p.shown("StudioTabs"), false)
		assert(p.words():find("Use this wallpaper", 1, true), "Use, never Buy, for an owned one")
		eq(p.goBack(), true)
		eq(p.back, "Shopping")
		p.tap(p.find("All"))
		p.tap(p.find(cash[1].id))
		for _, d in p.body:GetDescendants() do
			if d:IsA("TextButton") and d.Text == `Buy for {Format.cash(Wallpapers.CASH_PRICE)}` then
				local c = d.BackgroundColor3
				eq(math.round(c.B * 255), C.RoyalBlue[3], "a royal-blue button")
				p.tap(d)
				break
			end
		end
		eq(#p.sent, 1, "asked once")
	end)

	test("phone studio: the icon packs on charcoal, a pack's page and Back", function()
		local p = shopPhone(1, { real = true })
		p.tap(p.blocks()[1])
		eq(p.back, "Shopping")
		for _, pack in IconPacks.LIST do
			eq(p.shown(pack.id), true, pack.id)
		end
		eq(p.find("Standard").Tag.Text, "In use")
		p.tap(p.find("Standard"))
		eq(p.back, "Icon packs")
		for _, d in p.body:GetDescendants() do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
				assert(d.TextSize >= ShopTokens.TEXT.Min.size, `{d.Text}: {d.TextSize}`)
			end
		end
		eq(p.goBack(), true)
		eq(p.shown("Standard"), true, "the list")
		eq(#p.sent, 0, "looking buys nothing")
	end)

	test("shopping: drawn again when the phone grows with it open (2026-12-23)", function()
		local p = shopPhone(12)
		p.appId = "Shopping"
		local function rowOf(n: number): number
			local count = 0
			for _, d in p.blocks()[n].Parent:GetChildren() do
				count += if d:IsA("TextButton") then 1 else 0
			end
			return count
		end
		eq(rowOf(1), 2, "two across")
		p.app.refit()
		eq(rowOf(1), 2, "the same width: nothing changes")
		p.width = 500
		p.app.refit()
		eq(rowOf(1), 3, "three across on the bigger phone")
		p.width = 248
		p.appId = "Wallet"
		p.app.refit()
		eq(rowOf(1), 3, "another app is on: left alone")
	end)

	test("shopping: a lighter shelf behind clothes and accessories only (Fashion, 2026-12-23)", function()
		local p = shopPhone(12)
		local C = ShopTokens.COLORS
		local function shelf(id)
			local top = p.find(id).Shelf:FindFirstChildOfClass("UIGradient").Color.Keypoints[1].Value
			return `{math.round(top.R * 255)},{math.round(top.G * 255)},{math.round(top.B * 255)}`
		end
		p.app.show("Clothing")
		eq(shelf("ThreadsHoodie"), table.concat(C.WearLight, ","), "a hoodie")
		-- no line across the picture: its straight foot goes on from the shelf's own light there
		local whole = p.find("ThreadsHoodie").Shelf
		local top, foot = whole:FindFirstChildOfClass("UIGradient").Color.Keypoints, whole.Foot
		local at = 1 - foot.Size.Y.Offset / whole.Size.Y.Offset
		local want = top[1].Value:Lerp(top[#top].Value, at)
		local got = foot:FindFirstChildOfClass("UIGradient").Color.Keypoints
		assert(math.abs(got[1].Value.R - want.R) < 0.01 and math.abs(got[1].Value.B - want.B) < 0.01, "the same light")
		eq(got[#got].Value, top[#top].Value, "to the same dark")
		p.app.show("Accessory")
		eq(shelf("ThreadsBaseballCap"), table.concat(C.WearLight, ","), "a cap")
		p.app.show("Equipment")
		eq(shelf("ProGardeningKit"), table.concat(C.ShelfLight, ","), "a tool as before")
		p.app.show("Vehicle")
		eq(shelf("CruiserBicycle"), table.concat(C.ShelfLight, ","), "the bicycle as before")
	end)

	test("shopping: on charcoal, with Inventory and the Garage's pictures as they were", function()
		local p = shopPhone(10)
		local C = ShopTokens.COLORS
		local function is(color, c, what)
			eq(`{math.round(color.R * 255)},{math.round(color.G * 255)},{math.round(color.B * 255)}`, table.concat(c, ","), what)
		end
		p.app.show("Equipment")
		is(p.find("ProGardeningKit").BackgroundColor3, C.CardDark, "a dark card")
		p.app.show(nil, "ProGardeningKit")
		is(p.find("Card").BackgroundColor3, C.CardDark, "and on the product's page")
		eq(p.find("Band").Position.X.Offset, 12, "the picture's stripe stops where the round corners start")
		eq(p.find("Band").Size.X.Offset, -24, "at both ends")
		local holder = roblox.Instance.new("Frame")
		local light = p.app.picture(holder, Items.get("ProGardeningKit"), roblox.UDim2.fromOffset(60, 60))
		is(light.BackgroundColor3, { 233, 237, 242 }, "a light picture for the light apps")
		eq(light.Band.Size, roblox.UDim2.new(1, 0, 0, 5), "with its stripe as it was")
		p.appId = "Inventory"
		p.own("ProGardeningKit")
		p.render()
		is(p.find("Card").BackgroundColor3, C.White, "Inventory stays light")
		p.appId = nil
		p.render()
		is(p.find("Card").BackgroundColor3, C.CardDark, "and Shopping dark again")
	end)

	-- (Executive Development, 2026-12-24) the first Commercial tool: three washers for the same jobs.
	-- A made-up one, so this doesn't wait for the real one or change with it.
	local function withCommercial(fn: (any) -> ())
		local get = Items.get
		local sample = table.clone(get("ProPressureWasher") :: any)
		sample.id, sample.name, sample.tier, sample.price = "SampleWasher", "Commercial Pressure Washer", 3, 1200
		sample.requires = { level = 11 }
		table.insert(Items.LIST, sample)
		Items.get = function(id)
			return if id == sample.id then sample else get(id)
		end
		local ok, err = pcall(fn, sample)
		Items.get = get
		table.remove(Items.LIST, table.find(Items.LIST, sample))
		if not ok then
			error(err, 0)
		end
	end
	-- the choice each switch shows as on, by its buttons
	local function switches(p): { any }
		local out = {}
		local function look(root)
			for _, d in root:GetChildren() do
				if d.Name == "Switch" then
					local row = { labels = {}, on = nil, buttons = {} }
					for _, b in d:GetDescendants() do
						if b:IsA("TextButton") then
							row.labels[b.LayoutOrder] = b.Text
							row.buttons[b.Text] = b
							if b.BackgroundTransparency == 0 then
								assert(row.on == nil, "one choice is on")
								row.on = b.Text
							end
						end
					end
					table.insert(out, row)
				else
					look(d)
				end
			end
		end
		look(p.body)
		return out
	end

	test("inventory: three washers share one card and one switch, for every job", function()
		withCommercial(function(sample)
			local jobs = #sample.jobs
			local p = shopPhone(12)
			p.appId = "Inventory"
			local function own(inUse, byJob)
				p.app.setInventory({
					owned = { ProPressureWasher = {}, SampleWasher = {}, ProPushBroom = {} },
					equipped = { PressureWasher = inUse, Broom = "ProPushBroom" },
					jobEquipped = byJob or {},
				})
				p.render()
			end
			own("SampleWasher")
			local all = switches(p)
			eq(#all, 2, "one for the washers and one for the broom; none by job")
			eq(table.concat(all[1].labels, " "), "Standard Pro Commercial")
			eq(all[1].on, "Commercial")
			eq(table.concat(all[2].labels, " "), "Standard Pro", "a tool alone keeps its two halves")
			eq(all[2].on, "Pro")
			eq(p.words():find("BY JOB", 1, true), nil, "(Julie, 2026-12-24) no switches by job")
			ok(p.words():find("✓ In use on every job", 1, true) ~= nil, "the Commercial washer")
			ok(p.words():find("Not in use", 1, true) ~= nil, "and the Pro")
			-- a tap asks the server for that very tool, on every job
			p.tap(all[1].buttons.Pro)
			eq(p.sent[#p.sent], "SelectItem ProPressureWasher")
			eq(p.toasts[#p.toasts], "Pro Pressure Washer on every job")
			p.tap(all[1].buttons.Standard)
			eq(p.sent[#p.sent], `SelectItem {(Items.standardFor("PressureWasher") :: any).id}`)
			eq(p.toasts[#p.toasts], "Standard tools on every job")
			-- an old save with a job of its own choice: nothing shows as on, and any tap puts it right
			own("SampleWasher", { PressureWashing = { PressureWasher = "ProPressureWasher" } })
			all = switches(p)
			eq(all[1].on, nil, "not one tool for every job")
			eq(all[2].on, "Pro", "the broom isn't touched by it")
			ok(p.words():find(`In use on {jobs - 1} of {jobs} jobs`, 1, true) ~= nil, "it says so")
			p.tap(all[1].buttons.Commercial)
			eq(p.sent[#p.sent], "SelectItem SampleWasher", "every one can be tapped")
			own("SampleWasher", { PressureWashing = { PressureWasher = "SampleWasher" } })
			eq(switches(p)[1].on, "Commercial", "the same choice twice is one")
			-- nothing owned but the Commercial one
			p.app.setInventory({ owned = { SampleWasher = {} }, equipped = {} })
			p.render()
			eq(table.concat(switches(p)[1].labels, " "), "Standard Commercial", "never called Pro")
			eq(switches(p)[1].on, "Standard")
		end)
	end)

	test("inventory: the switches fit every phone, 44 px high and wide", function()
		local three = {}
		for i = 1, 3 do
			three[i] = { id = `{i}`, label = ToolChoice.SHORT[i] }
		end
		local five = table.clone(three)
		for i = 4, 5 do
			five[i] = { id = `{i}`, label = ToolChoice.SHORT[i] }
		end
		for _, page in { 232, 248, 376, 531, 595 } do
			local width = page - 24 - 6
			eq(#ToolChoice.rows(three, width), 1, `three beside each other at {page}`)
			for _, choices in { three, five } do
				local seen = 0
				for _, row in ToolChoice.rows(choices, width) do
					local whole = 0
					for _, cell in row do
						seen += 1
						whole += cell.share
						local px = cell.share * width - 2
						ok(px >= 44 - 2, `{choices[cell.index].label}: {px} px at {page}`)
						ok(#choices[cell.index].label * 7 <= px, `{choices[cell.index].label} has its room at {page}`)
					end
					ok(math.abs(whole - 1) < 0.001, "the row is filled")
				end
				eq(seen, #choices, "every choice is there")
			end
		end
		local halves = ToolChoice.rows({ three[1], three[2] }, 126)
		eq(`{#halves} {halves[1][1].share} {halves[1][2].share}`, "1 0.5 0.5", "two are halves, as before")
		withCommercial(function()
			for _, page in { 232, 248, 376, 595 } do
				local p = shopPhone(12, { width = page })
				p.appId = "Inventory"
				p.app.setInventory({ owned = { ProPressureWasher = {}, SampleWasher = {} }, equipped = {} })
				p.render()
				for _, badge in { p.find("Hartwell", p.find("ProPressureWasher")), p.find("Hartwell", p.find("SampleWasher")) } do
					local letters = 0
					for _, label in badge:GetChildren() do
						if label:IsA("TextLabel") and label.Visible then
							letters += #label.Text
						end
					end
					ok(letters > 0 and letters * 8.2 + 18 <= page - 24 - 82, `the badge fits at {page}`)
				end
			end
		end)
	end)

	test("shopping: a tool's words fit three tiers", function()
		withCommercial(function(sample)
			local p = shopPhone(12)
			local function page(id, equipped)
				p.app.setInventory({
					owned = { ProPressureWasher = {}, SampleWasher = {} },
					equipped = { PressureWasher = equipped },
				})
				p.app.show(nil, id)
				return p.words()
			end
			ok(page("ProPressureWasher", "SampleWasher"):find("Not in use: you chose your Commercial Pressure Washer.", 1, true) ~= nil)
			ok(page("SampleWasher", nil):find("Not in use: you chose Standard tools.", 1, true) ~= nil)
			ok(page("SampleWasher", "SampleWasher"):find("In use on every job it fits.", 1, true) ~= nil)
			ok(p.words():find("Standard and Pro", 1, true) == nil, "not just the two")
			local badge = {}
			for _, label in p.find("Hartwell"):GetChildren() do
				if label:IsA("TextLabel") and label.Visible then
					badge[label.LayoutOrder] = label.Text
				end
			end
			eq(table.concat(badge, " "), "HARTWELL COMMERCIAL", "its badge, on its page")
			-- bought: used at once, in few words; or a better one stays in use
			local names = ToolChoice.jobNames(sample.jobs, tostring, function() end)
			eq(
				ToolChoice.bought("Hartwell X", names),
				`Hartwell X is yours. It's now selected for all {#sample.jobs} jobs it fits.`
			)
			eq(ToolChoice.bought("X", { "A", "B" }), "X is yours. It's now selected for A and B.")
			eq(ToolChoice.usedOn(names), `Used on {#sample.jobs} jobs. Shopping lists them on the tool's page.`)
			eq(ToolChoice.usedOn({ "A", "B", "C" }), "Used on A, B and C.")
			eq(ToolChoice.bought("X", { "A" }, "Y"), "X is yours. Your Y stays in use. Switch any time in Inventory.")
			for _, case in {
				{ inUse = "SampleWasher", says = "Your Commercial Pressure Washer stays in use." },
				{ inUse = "ProPressureWasher", says = "It's now selected for all" },
				{ says = "It's now selected for all" }, -- the server's list isn't here yet
			} do
				p = shopPhone(12)
				p.app.setInventory({ owned = { SampleWasher = {} }, equipped = {} })
				p.app.show(nil, "ProPressureWasher", true)
				local function button(label)
					for _, d in p.view.PurchaseSheet:GetDescendants() do
						if d:IsA("TextButton") and d.Text == label then
							return d
						end
					end
					error(`no {label}`)
				end
				p.app.setInventory({ owned = { SampleWasher = {} }, equipped = { PressureWasher = case.inUse } })
				p.tap(button("Confirm"))
				ok(p.words(p.view.PurchaseSheet):find(case.says, 1, true) ~= nil, case.says)
			end
		end)
	end)

	test("shopping: every tier's name can be read on its badge", function()
		for _, tier in Items.TIERS do
			local on = tier.colors.secondary
			ok(ShopTokens.contrast(ShopTokens.legible(tier.colors.primary, on), on) >= 4.5, tier.name)
		end
		local function same(tier)
			local c = Items.TIERS[tier].colors
			return table.concat(ShopTokens.legible(c.primary, c.secondary), ",") == table.concat(c.primary, ",")
		end
		ok(same(1) and same(2), "Standard and Pro keep their colours")
	end)

	test("shopping: two customers' jobs of one name say whose they are", function()
		local names = ToolChoice.jobNames({ "a", "b", "c" }, function(id)
			return if id == "c" then "Aisle Sweep" else "Dock Wash"
		end, function(id)
			return if id == "a" then "Mrs. Becker" else nil
		end)
		eq(table.concat(names, " | "), "Dock Wash (Mrs. Becker) | Dock Wash | Aisle Sweep")
		-- the real ones: no tool's list has the same line twice
		local p = shopPhone(12)
		for _, item in Items.shopList("Equipment", 12) do
			p.app.show(nil, item.id)
			local seen = {}
			for _, d in p.body:GetDescendants() do
				if d:IsA("TextLabel") and d.Text:sub(1, #"• ") == "• " then
					ok(not seen[d.Text], `{item.id}: {d.Text} once`)
					seen[d.Text] = true
				end
			end
		end
	end)

	test("shopping: words are never too small or cut off, and nothing overlaps, on every phone", function()
		for _, width in { 232, 248, 376, 531 } do
			local across = ShopView.cardsAcross(width)
			local each = (width - 10 * (across - 1)) / across
			assert(each >= 111, `cards {each} wide at {width}`)
			for _, level in { 1, 2, 10, 12 } do
				local p = shopPhone(level, { width = width })
				p.app.setUnseen(3, 3)
				p.render()
				local pages = { "" }
				for _, b in p.blocks() do
					table.insert(pages, b.Name)
				end
				for _, page in pages do
					if page ~= "" and page ~= "PhoneStudio" then
						p.app.show(page)
						for _, card in p.find("Products"):GetChildren() do
							if card:IsA("TextButton") then
								local lines = ShopView.lines(card.Label.Text, each - 20)
								assert(lines * 17 <= card.Label.Size.Y.Offset, `{card.Label.Text} needs {lines} lines`)
								assert(card.Label.Position.Y.Offset + card.Label.Size.Y.Offset <= card.Price.Position.Y.Offset, "the name ends above the price")
								local grid = p.find("Products"):FindFirstChildOfClass("UIGridLayout")
								assert(card.Price.Position.Y.Offset + 24 < grid.CellSize.Y.Offset, "the price is inside the card")
							end
						end
					end
					for _, d in p.body:GetDescendants() do
						if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
							assert(d.TextSize >= ShopTokens.TEXT.Min.size, `{d.Name}: {d.TextSize}`)
						end
					end
				end
			end
		end
		-- an owned product's pill never covers its price
		local function fits(price, label, width)
			local priced, check = ShopView.ownedFits(price, label, width)
			return `{priced} {check}`
		end
		eq(fits("$35", "Owned", 99), "true false", "never touching")
		eq(fits("$35", "Owned", 110), "true true")
		eq(fits("$300", "Owned", 99), "true false", "the check mark goes first")
		eq(fits("$1,250", "Wearing", 99), "false false", "then the price")
		eq(fits("$1,250", "Wearing", 150), "true true")
		eq(ShopView.lines("Hartwell Work Shirt", 98), 2)
		eq(ShopView.lines("Beanie", 98), 1)
		eq(ShopView.lines("Professional Bicycle Delivery Kit", 98), 3)
	end)

	test("shopping: category names are all one size, and the longest stays inside its tile", function()
		local names = {}
		for _, category in Items.SHOP_CATEGORIES do
			table.insert(names, category.name)
		end
		eq(ShopView.nameSize(names, 116), 12, "two across")
		eq(ShopView.nameSize({ "Clothing" }, 116), 13, "never bigger than usual")
		eq(ShopView.nameSize(names, 60), 12, "never smaller than the phone's smallest text (it wraps)")
	end)

	test("phone: what Transportation's and Executive Development's reviews asked for", function()
		local fs = require("@lune/fs")
		local phone = fs.readFile("src/client/Controllers/PhoneController.luau")
		local look = phone:match("\npageLook = function%(%)(.-)\nend\n") or ""
		assert(look:find("elseif rail then", 1, true) and look:find("ui.appIcon.Position = UDim2.fromOffset(54, 11)", 1, true), "a light app after a charcoal one gets its header back")
		assert(look:find("if inShop() and state.h < 226 then", 1, true), "the shortest phone: the cash clears Smaller")
		-- the icon's rule, worked through (setBack runs last, so it decides)
		assert(not look:find("appIcon.Visible = false", 1, true), "one rule for the icon")
		local rule = phone:match("\nlocal function setBack%(.-\n\tui%.appIcon%.Visible = ([^\n]+)\n") or ""
		for _, case in
			{
				-- rail, named, in Shopping, phone's height, shown
				{ true, false, true, 225, false },
				{ true, false, true, 226, true },
				{ true, false, false, 200, true },
				{ false, true, true, 200, true },
				{ false, false, true, 700, false },
			}
		do
			local shown = require("@lune/luau").load("return " .. rule, {
				environment = {
					rail = case[1],
					named = case[2],
					inShop = function()
						return case[3]
					end,
					state = { h = case[4] },
				},
			})()
			eq(shown, case[5], `the header's icon: rail {case[1]}, Shopping {case[3]}, {case[4]} px tall`)
		end
		assert(not phone:find("icon.Text = if vibrate", 1, true), "the bell is drawn")
		assert(phone:find("Glyphs.draw(walletKit, icon, if vibrate then \"Vibrate\" else \"Bell\", 15, ink)", 1, true), "bell or vibrate")
		eq(Format.count(1204), "1,204")
		eq(Format.count(0), "0")
	end)

	test("shopping: the cash beside the name is short, whatever the balance", function()
		for amount, want in
			{ [0] = "$0", [1250] = "$1,250", [999999] = "$999,999", [1000000] = "$1M", [12345678] = "$12.3M", [999999999] = "$999M", [2500000000] = "$2.5B" }
		do
			eq(Shelf.shortCash(amount, Format.cash), want)
		end
	end)

	test("shopping: every category has its photo's place, all of them or none", function()
		local ShopArt = require("../src/client/Phone/ShopArt")
		for _, category in Items.SHOP_CATEGORIES do
			assert(ShopArt[category.id], category.id)
		end
		assert(ShopArt.PhoneStudio, "and Phone Studio")
		local photos, places = 0, 0
		for id, art in ShopArt do
			assert(art.image == "" or art.image:find("^rbxassetid://%d+$"), id)
			places += 1
			photos += if art.image == "" then 0 else 1
		end
		assert(photos == 0 or photos == places, "all the photos or none: the page never mixes them with emoji")
	end)

	test("shopping: a wide block shows its photo's middle, or lower when that would cut the products off", function()
		local ShopArt = require("../src/client/Phone/ShopArt")
		eq(ShopView.rows({ 1024, 683 }, 0.9, 130 / 88), nil, "upright: the whole height")
		local top, rows = ShopView.rows({ 1000, 600 }, 0.7, 2)
		eq(`{top} {rows}`, "50 500", "the middle")
		top, rows = ShopView.rows({ 1000, 600 }, 0.95, 2)
		eq(`{top} {rows}`, "70 500", "lower")
		top, rows = ShopView.rows({ 1000, 600 }, 1, 2)
		eq(`{top} {rows}`, "100 500", "never past the bottom")
		-- three across on every sideways phone, and Phone Studio alone
		for id, art in ShopArt do
			for shape = 1.5, 2.4, 0.05 do
				local from, tall = ShopView.rows(art.size, art.reach, shape)
				if from and tall then
					local height = art.size[2]
					assert(from >= 0 and from + tall <= height, `{id} {shape}: inside the photo`)
					assert(from + tall >= art.reach * height - 2, `{id} {shape}: its products are in it`)
				end
			end
		end
	end)

	test("shopping: new means what the player hasn't seen", function()
		local all = {}
		for _, category in Items.SHOP_CATEGORIES do
			for _, item in Items.shopList(category.id, 6) do
				table.insert(all, item)
			end
		end
		local function count(set)
			local n = 0
			for _ in set do
				n += 1
			end
			return n
		end
		eq(count(Shelf.unseen(all, 6, 0, 0)), 0, "all seen")
		local latest = Shelf.unseen(all, 6, 1, 0)
		for id in latest do
			eq(Items.get(id).requires.level, 6, `{id}: the latest level only`)
		end
		eq(count(Shelf.unseen(all, 6, 999, 999)), #all, "never opened: everything reached")
	end)
end

test("grind line: the empty screen names the player's district and the levels that can call (P12.2 L2)", function()
	local Places = require("../src/client/Phone/Places")
	local function line(name, level)
		return Places.waiting(name, level, Calls.inWindow)
	end
	eq(line("Here", 1), "You're in Here. Customers can call you with Level 1 jobs. Keep your phone handy.")
	for level = 2, 60 do
		local from = level
		while from > 1 and Calls.inWindow(from - 1, level) do
			from -= 1
		end
		eq(line("Here", level), `You're in Here. Customers can call you with jobs from Levels {from} to {level}. Keep your phone handy.`)
	end
	local fs = require("@lune/fs")
	local app = fs.readFile("src/client/Controllers/GrindLineApp.luau")
	assert(app:find("Places.waiting(ctx.districtName(), ctx.level(), Calls.inWindow, state.fallback)", 1, true), "in the app")
	local phone = fs.readFile("src/client/Controllers/PhoneController.luau")
	assert(phone:find("districtName = function(): string", 1, true), "where the player stands")
	eq(
		Places.waiting("Here", 11, Calls.inWindow, true),
		"Customers will call you here when they need a hand. Keep your phone handy.",
		"calls coming from below the window: no levels promised (T&L)"
	)
	-- the caller's district on the call card, with room for a third line on the bigger sideways phone
	-- ((Level 12) a yard job names the customer's home instead of their business)
	assert(
		phone:find("ui.callPlace.Text = `📍 {Places.line(job.place or npc.place, home)}`", 1, true),
		"the caller's district"
	)
	assert(app:find("is expecting you at {activeJob.place or activeNpc.place}.", 1, true), "the job's own place")
	assert(phone:find("math.max(16, math.ceil(placeHeight) - 16)", 1, true), "room for the lines it takes")
end)

-- (QA, 2026-12-23) The phone's own code for raising it, answering and declining, with the rest left
-- out: a missed or declined call used to leave it up on the app it was last left on.
test("phone: a call it was raised for puts it away again, whatever app it was left on", function()
	local source = require("@lune/fs").readFile("src/client/Controllers/PhoneController.luau"):gsub("\r\n", "\n")
	local function part(from: string, to: string): string
		local a = source:find(from, 1, true)
		local b = a and source:find(to, a, true)
		assert(a and b, `PhoneController has "{from}"`)
		return source:sub(a, b - 1)
	end
	local flags = part("	if open and not state.open then\n", "	applyScreen()\n")
	local calling = part("-- After a missed or declined call", "-- (Vehicle Gameplay, 2026-12-18) While the player drives")
	local rangOut = part("		-- Rang out before the player answered", "	end\n	if state.open and state.appId")
	local lift = part("			setOpen(state.open and dy", "\n		end\n") -- the finger leaves the handle
	local function phone(appId: string?)
		local state = { open = false, auto = false, appId = appId, scale = 1 }
		local ring, calls = { id = nil :: string? }, { ringing = nil :: any }
		local sent = {}
		local raise, respond, missed, lifted = require("@lune/luau").load(
			"local state, ring, calls, Net, openApp = ...\nlocal DISMISS_DRAG = 60\n"
				.. "local function hideCall() ring.id = nil end\n"
				.. "local function setOpen(open: boolean, auto: boolean?)\n"
				.. flags
				.. "end\n"
				.. calling
				.. "return setOpen, respond, function()\n"
				.. rangOut
				.. "end, function(dy: number)\n"
				.. lift
				.. "\nend\n"
		)(state, ring, calls, {
			event = function()
				return {
					FireServer = function(_, action)
						table.insert(sent, action)
					end,
				}
			end,
		}, function(id)
			state.appId = id
		end)
		return {
			state = state,
			sent = sent,
			raise = raise,
			ring = function()
				ring.id, calls.ringing = "call", { id = "call" }
				if not state.open then
					raise(true, true) -- (as showCall does)
				end
			end,
			decline = function()
				respond("Decline")
			end,
			accept = function()
				respond("Accept")
			end,
			missed = missed,
			lift = lifted, -- (how far down the handle was pulled)
		}
	end
	for _, app in { "home", "Shopping", "GrindLine", "Maps" } do
		local left = if app == "home" then nil else app
		for _, ending in { "missed", "decline" } do
			local p = phone(left)
			p.ring()
			eq(p.state.open, true, "the call raises it")
			p[ending]()
			eq(p.state.open, false, `{app}, {ending}: away again`)
			eq(p.state.appId, left, "and it still remembers the app")
			-- open before the call: it stays up on what the player was doing
			p = phone(left)
			p.raise(true)
			p.ring()
			p[ending]()
			eq(p.state.open, true, `{app}, {ending}: the player had it open`)
			-- pulled down and raised by the player while it rings: theirs, so it stays
			p = phone(left)
			p.ring()
			p.raise(false)
			p.raise(true)
			p[ending]()
			eq(p.state.open, true, `{app}, {ending}: the player raised it`)
			-- put away while it rings: nothing brings it back
			p = phone(left)
			p.ring()
			p.raise(false)
			p[ending]()
			eq(p.state.open, false, `{app}, {ending}: still away`)
			-- a pull on the handle too short to close it changes nothing
			p = phone(left)
			p.ring()
			p.lift(10)
			eq(p.state.open, true, "still up")
			p[ending]()
			eq(p.state.open, false, `{app}, {ending}: after a short pull`)
			-- the call ends with a finger still on the handle: lifting it doesn't bring the phone back
			p = phone(left)
			p.ring()
			p[ending]()
			p.lift(10)
			eq(p.state.open, false, `{app}, {ending}: the call ended during the pull`)
			-- the player's own phone, a short pull and a long one, with no call
			p = phone(left)
			p.raise(true)
			p.lift(10)
			eq(p.state.open, true)
			eq(p.state.auto, false, "still the player's")
			p.lift(100)
			eq(p.state.open, false)
		end
	end
	local p = phone("Shopping")
	p.ring()
	p.accept()
	eq(p.state.open, false, "answered: away, for the pin and the trail")
	eq(p.state.appId, "GrindLine")
	eq(table.concat(p.sent, " "), "Accept")
end)

-- The guide's dots always lead the way (Julie, 2026-12-24: the solid yellow line) --------------
do
	local GuideRoute = require("../src/shared/Util/GuideRoute")
	local function at(x, z)
		return { x = x, y = 0, z = z }
	end
	-- a flat world: `where(x, z)` names the ground a place is on (nil: nobody can stand there). Two places
	-- on the same ground have a route. A search that fails takes 2 s from the open ground and is short
	-- from a shut-off place, as in Studio.
	local function flatWorld(where)
		local w = { time = 0, slow = 0, quick = 0, on = true }
		w.path = function(a, b)
			local from, to = where(a.x, a.z), where(b.x, b.z)
			if from ~= nil and from == to then
				w.time += 0.1
				return GuideRoute.line(a, b)
			end
			if from == "open" then
				w.time += 2
				w.slow += 1
			else
				w.time += 0.01
				w.quick += 1
			end
			return nil
		end
		w.stand = function(p)
			return if where(p.x, p.z) then at(p.x, p.z) else nil
		end
		w.wanted = function()
			return w.on
		end
		w.clear = function()
			return true
		end
		return w
	end
	local function ends(plan, target)
		local last = plan.points[#plan.points]
		return math.abs(last.x - target.x) + math.abs(last.z - target.z) < 0.01
	end
	local function close(a, b)
		return math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2)
	end

	test("guide: a route to the job is one search, and nothing changes", function()
		local w = flatWorld(function()
			return "open"
		end)
		local plan = GuideRoute.plan(w, at(0, 0), at(300, 0), nil)
		eq(plan.whole, true)
		eq(plan.via, nil)
		eq(w.slow + w.quick, 0)
	end)
	test("guide: a job under a car (a detail) is led to beside the car, then on", function()
		local w = flatWorld(function(x, z)
			return if math.abs(x - 300) < 8 and math.abs(z) < 4 then nil else "open"
		end)
		local plan = GuideRoute.plan(w, at(0, 0), at(300, 0), nil)
		eq(plan.whole, false)
		eq(plan.straight, false)
		eq(close(plan.via, at(300, 0)) <= 7.01, true, "right beside it")
		eq(ends(plan, at(300, 0)), true, "and on to the job")
		eq(w.slow, 2, "two slow searches, the usual and the tight")
	end)
	test("guide: a job in a shut-off room is led to the closest place outside it", function()
		local function where(x, z)
			local dx, dz = math.abs(x - 300), math.abs(z)
			if dx < 10 and dz < 10 then
				return "room"
			end
			return if dx < 11.5 and dz < 11.5 then nil else "open"
		end
		local w = flatWorld(where)
		local plan = GuideRoute.plan(w, at(0, 0), at(300, 0), nil)
		eq(plan.straight, false)
		eq(where(plan.via.x, plan.via.z), "open")
		eq(close(plan.via, at(300, 0)) <= 16.01, true, "just outside")
		eq(ends(plan, at(300, 0)), true)
		eq(w.slow, 2, "two slow searches: the rest are asked from inside the room")
		-- the next time for the same job: one search
		local before = w.slow + w.quick
		local again = GuideRoute.plan(w, at(100, 0), at(300, 0), plan.via)
		eq(again.via, plan.via)
		eq(w.slow + w.quick, before, "no failed search again")
		-- inside at last: never led back out
		local inside = GuideRoute.plan(w, at(306, 0), at(300, 0), plan.via)
		eq(inside.whole, true)
	end)
	test("guide: through a door too tight for the usual search (the Auto Spa's bays)", function()
		-- a room at x 195 to 205 whose one door only the tight search fits
		local w = flatWorld(function(x)
			return if x > 195 then "room" else "open"
		end)
		local usual, searches = w.path, 0
		local tight = 0
		w.path = function(a, b, narrow)
			searches += 1
			if narrow then
				tight += 1
				return GuideRoute.line(a, b)
			end
			return usual(a, b)
		end
		local plan = GuideRoute.plan(w, at(0, 0), at(200, 0), nil)
		eq(plan.whole, true)
		eq(plan.straight, false)
		eq(plan.via.tight, true)
		eq(math.abs(close(plan.via, at(200, 0)) - 45) <= 3.5, true, "the tight stretch is the last 45 studs")
		eq(ends(plan, at(200, 0)), true)
		eq(searches, 3)
		for i = 2, #plan.points do
			eq(close(plan.points[i], plan.points[i - 1]) <= GuideRoute.SPACING + 0.01, true, "no gap in the dots")
		end
		-- the next time: the usual route to there, then the tight stretch, and no slow search
		local before = w.slow
		local again = GuideRoute.plan(w, at(100, 0), at(200, 0), plan.via)
		eq(again.whole, true)
		eq(again.via, plan.via)
		eq(ends(again, at(200, 0)), true)
		eq(w.slow, before)
		-- and out again, from inside
		local out = GuideRoute.plan(w, at(200, 0), at(0, 0), nil)
		eq(out.whole, true)
		eq(ends(out, at(0, 0)), true)
	end)
	test("guide: a job whose streets aren't loaded yet is led part of the way", function()
		local w = flatWorld(function(x)
			return if x < 800 then "open" else nil
		end)
		local plan = GuideRoute.plan(w, at(0, 0), at(1000, 0), nil)
		eq(plan.straight, false)
		eq(plan.via.x < 800, true)
		eq(plan.via.x >= 700, true, "nearly as far as they're loaded")
		-- only the first 200 studs loaded: still along the streets as far as they go
		w = flatWorld(function(x)
			return if x < 200 then "open" else nil
		end)
		plan = GuideRoute.plan(w, at(0, 0), at(1000, 0), nil)
		eq(plan.straight, false)
		eq(plan.via.x >= 100, true)
	end)
	test("guide: a player squeezed against a rack still gets the whole route", function()
		local w = flatWorld(function(x, z)
			return if math.abs(x) < 2 and math.abs(z) < 2 then nil else "open"
		end)
		local plan = GuideRoute.plan(w, at(0, 0), at(300, 0), nil)
		eq(plan.whole, true)
		eq(w.slow, 0)
	end)
	test("guide: boxed in at a counter, the trail starts in view, not through the window", function()
		-- the player's own spot is shut in; the job's side of them (x over 2) is behind glass
		local w = flatWorld(function(x, z)
			return if math.abs(x) < 2 and math.abs(z) < 2 then nil else "open"
		end)
		w.clear = function(_, b)
			return b.x < 2
		end
		local plan = GuideRoute.plan(w, at(0, 0), at(200, 0), nil)
		eq(plan.whole, true)
		eq(plan.points[1].x < 2, true)
		eq(close(plan.points[1], at(0, 0)) <= 4.1, true, "a step away")
	end)
	test("guide: boxed in on a strip (Junction's, between the window and the rope)", function()
		-- the strip is z -1 to 1, x -10 to 10; the way out is across the rope, z over 1
		local w = flatWorld(function(x, z)
			if math.abs(x) < 10 and math.abs(z) <= 1 then
				return "strip"
			end
			return if z < -1 and math.abs(x) < 10 then nil else "open"
		end)
		local plan = GuideRoute.plan(w, at(0, 0), at(200, 0), nil)
		eq(plan.whole, true)
		eq(plan.points[1].z > 1, true)
		eq(w.slow, 0)
	end)
	test("guide: no holes in the dots where the search leaves points out", function()
		local filled = GuideRoute.fill({ at(0, 0), at(3, 0), at(160, 0), at(163, 0) })
		for i = 2, #filled do
			eq(close(filled[i], filled[i - 1]) <= 4.5, true, `point {i}`)
		end
		eq(filled[1].x, 0)
		eq(filled[#filled].x, 163)
		eq(#GuideRoute.fill({ at(0, 0), at(3, 0), at(6, 0) }), 3, "nothing added to a good one")
		eq(#GuideRoute.fill({}), 0)
	end)

	test("the guide goes round parked cars where the search left a stretch out", function()
		-- a row of cars between x 10 and 50, z -1 to 10: the usual search gives only its two ends
		local tight = 0
		local w: any = {
			path = function(a, b, narrow)
				if narrow then
					tight += 1
					local out = GuideRoute.line(a, at(10, -4))
					for _, stretch in { GuideRoute.line(at(10, -4), at(50, -4)), GuideRoute.line(at(50, -4), b) } do
						table.move(stretch, 1, #stretch, #out + 1, out)
					end
					return out
				end
				return { at(3, 0), at(6, 0), at(54, 0), b }
			end,
			stand = function(p)
				return p
			end,
			clear = function()
				return true
			end,
			wanted = function()
				return true
			end,
		}
		local plan = GuideRoute.plan(w, at(0, 0), at(57, 0), nil)
		eq(plan.whole, true)
		eq(tight, 1, "one short search, for the stretch left out")
		for i, p in plan.points do
			eq(p.x > 12 and p.x < 48 and p.z > -1, false, "no dot on a car")
			if i > 1 then
				local last = plan.points[i - 1]
				eq(math.sqrt((p.x - last.x) ^ 2 + (p.z - last.z) ^ 2) <= GuideRoute.HOLE, true, "no hole")
			end
		end
		-- a stretch the tight search can't walk, or only by a long way round, is joined straight
		w.path = function(_, b, narrow)
			return if narrow then { at(30, 300), b } else { at(3, 0), at(30, 0), b }
		end
		local far = GuideRoute.mend(w, { at(3, 0), at(30, 0) })
		eq(#far, 2)
		w.path = function()
			return nil
		end
		eq(#GuideRoute.mend(w, { at(3, 0), at(30, 0) }), 2)
		-- and only so many are looked for
		local many = {}
		for i = 0, 30 do
			table.insert(many, at(i * 20, 0))
		end
		local n = 0
		w.path = function()
			n += 1
			return nil
		end
		GuideRoute.mend(w, many)
		eq(n, GuideRoute.MENDS)
	end)
	test("guide: with no route at all, dots straight toward the job, and few searches", function()
		local w = flatWorld(function(x)
			return if x < 100 then "open" else "far"
		end)
		local plan = GuideRoute.plan(w, at(0, 0), at(1000, 0), nil)
		eq(plan.straight, true)
		eq(#plan.points > 60, true, "enough dots for the trail")
		eq(#plan.points <= GuideRoute.STRAIGHT_POINTS, true)
		eq(w.slow <= 2 + 2 * GuideRoute.FAR_SEARCHES, true, `{w.slow} slow searches`)
		eq(w.quick <= GuideRoute.NEAR_CHECKS, true)
		eq(#GuideRoute.places(at(0, 0), at(300, 0), GuideRoute.STEP), 16, "rings of its own: nothing further back")
		-- the job ends while it's looking: it stops
		w.on = false
		eq(GuideRoute.plan(w, at(0, 0), at(1000, 0), nil), nil)
	end)
	test("guide: the places tried are closest first and never beside the player", function()
		local places = GuideRoute.places(at(0, 0), at(300, 0))
		eq(places[1].x, 296.5, "the player's side first")
		local last = 0
		for i, p in places do
			local d = close(p, at(300, 0))
			eq(d >= last - 0.01, true, `place {i} in order`)
			eq(d <= 260.01, true)
			last = d
		end
		eq(#GuideRoute.line(at(0, 0), at(0, 0)), 0)
	end)
	test("guide: always dots", function()
		local nav = require("@lune/fs").readFile("src/client/Controllers/NavigationController.luau")
		eq(nav:find("GuideRoute.plan(", 1, true) ~= nil, true)
		eq(nav:find("beam", 1, true), nil, "no beam left")
		eq(nav:find("(not routeStraight and offRoute > OFF_ROUTE)", 1, true) ~= nil, true, "no search storm")
	end)
end

-- Mr. Ortiz's Car-Trunk Orders (Level 12): the five customers' cars, as the builder sets them out.
test("trunk orders: five cars, each its own color, backed into the stalls with the walkway clear", function()
	local src = require("@lune/fs").readFile("tools/westbridge-build/Produce.luau")
	local kinds, colors, last = { Sedan = 0, SUV = 0 }, {}, -469.5 -- (the accessible stall's middle, since the academy's corner moved it; no car there)
	for kind, color, z in src:gmatch('kind = "(%a+)", paint = "%a+", color = "(%a+)", z = (%-[%d%.]+)') do
		kinds[kind] += 1
		eq(colors[color], nil, `{color} once only: the job card names the car by it`)
		colors[color] = kind
		eq(tonumber(z), last - 9, "the next stall north")
		last = tonumber(z)
	end
	eq(kinds.Sedan, 3)
	eq(kinds.SUV, 2)
	eq(colors.red ~= colors.green, true, "red and green, easily mixed up, are different kinds of car")
	eq(colors.silver or colors.burgundy, nil, "nor silver beside white, nor burgundy beside red")
	eq(src:find("at + V(-1, 0, 0)", 1, true) ~= nil, true, "nose to the Loop, trunk to the walkway")
	-- (Julie, 2026-12-24) today's cars, not the new library ones, which aren't approved
	local from = src:find("function Produce.customerCars()", 1, true) :: number
	local section = src:sub(from, src:find("CustomerCars: 5 in the west lot", from, true))
	eq(section:find('ReplicatedStorage"):FindFirstChild("Vehicles")', 1, true) ~= nil, true, "today's cars")
	eq(section:find("GrindLineAssets", 1, true), nil, "none of the new ones")
end)

print(`\n{passed} passed, {failed} failed`)
if failed > 0 then
	error("tests failed")
end
