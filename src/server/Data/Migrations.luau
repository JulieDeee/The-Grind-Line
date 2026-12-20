--!strict
-- Upgrades saved data from older versions, one step at a time.
-- No requires and, apart from the version-6 gate's Studio check below, no Roblox APIs, so it can
-- be unit-tested with Lune (which has no `game`, so it runs as version 6).
--
-- To change the shape of saved data:
--   1. Bump CURRENT_VERSION.
--   2. Add STEPS[old] = function(data) ... end that converts version old -> old + 1.
--   3. Never edit or remove an existing step once it has shipped.
-- One update runs without a version: the curve move (2026-12-20, `moveCurve` below), once per save,
-- after the steps. It is keyed on the field it adds (CurveCreditXP), which new saves start with.

local Migrations = {}

-- (Executive Development, 2026-12-19) Version 6, the save format with levels to 12 and the
-- banked-XP rule, ran only in Studio until Julie approved its publication. (Julie, 2026-12-19
-- late: "publish level 11 and 12".) It's approved, so every server runs it: a version 5 save
-- moves to version 6 when it opens (step 5 -> 6), and from then on a version 5 build refuses it
-- (`run`: "is newer than server version"). V6_APPROVED is set here AND in Config/Levels (a test
-- checks they agree).
Migrations.V6_APPROVED = true
Migrations.V6 = Migrations.V6_APPROVED
	or typeof(game) ~= "Instance"
	or game:GetService("RunService"):IsStudio()

Migrations.CURRENT_VERSION = if Migrations.V6 then 6 else 5

-- What each job gave in professional skill experience on 2026-12-09, when SkillXP was added
-- (Config/Jobs `skills`), for the backfill below. Copied here on purpose: a shipped step must
-- never change, so later changes to the job awards don't change what it gave. Group walks are
-- at the 2-dog award, because how many dogs went was never saved.
Migrations.SKILL_BACKFILL = {
	Gardening = { Landscaping = 25, CustomerService = 5 },
	LawnMowing = { Landscaping = 35, CustomerService = 5 },
	CarWash = { AutomotiveCare = 45, CustomerService = 5 },
	DogWalking = { AnimalCare = 45, CustomerService = 5 },
	GroupDogWalk = { AnimalCare = 55, CustomerService = 5 },
	WindowCleaning = { Cleaning = 30, PropertyMaintenance = 25, CustomerService = 5 },
	GroceryDelivery = { Logistics = 20, CustomerService = 10 },
	LeafBlowing = { Landscaping = 65, CustomerService = 5 },
	HouseCleaning = { Cleaning = 75, CustomerService = 5 },
	FencePainting = { PropertyMaintenance = 85, CustomerService = 5 },
	PressureWashing = { PropertyMaintenance = 70, Cleaning = 30, CustomerService = 5 },
	GroundsGardening = { Landscaping = 75, CustomerService = 10 },
	GroundsMowing = { Landscaping = 95, CustomerService = 10 },
} :: { [string]: { [string]: number } }

-- STEPS[n] upgrades data from version n to version n + 1.
Migrations.STEPS = {} :: { [number]: (data: any) -> () }

-- 1 -> 2 (2026-12-09): professional skill experience (SkillXP: skill id -> total). Credits the jobs
-- a player already finished, once: Stats.ByJob (jobs finished, by job) times SKILL_BACKFILL. It
-- runs once per save, and the new version is saved together with the experience, so it can never
-- credit twice; new players start at version 2 and are never backfilled. Jobs finished before
-- Stats.ByJob existed only count in Stats.JobsCompleted and can't be told apart, so they get
-- nothing (never more than was earned). Runs before Reconcile, so it makes SkillXP itself.
Migrations.STEPS[1] = function(data: any)
	local totals = if type(data.SkillXP) == "table" then data.SkillXP else {}
	data.SkillXP = totals
	local byJob = if type(data.Stats) == "table" then data.Stats.ByJob else nil
	if type(byJob) ~= "table" then
		return
	end
	for jobId, count in byJob do
		local award = Migrations.SKILL_BACKFILL[jobId]
		if award and type(count) == "number" and count >= 1 then
			for skill, amount in award do
				totals[skill] = (totals[skill] or 0) + amount * math.floor(count)
			end
		end
	end
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = deepCopy(v)
	end
	return out
end

-- Returns ok, message. Not ok means the data must not be used (e.g. it was saved by a newer
-- server version than this one, or a step failed); the caller should end the session and kick the
-- player.
-- (2026-12-19, before the version 6 publication) All or nothing: the steps run on a copy, and the
-- save takes the result only once every step has finished. A step that fails (an error, or a
-- missing step) leaves the save exactly as it was loaded, never half updated, so the session that
-- ends next saves the original back unchanged.
function Migrations.run(
	data: any,
	steps: { [number]: (data: any) -> () }?,
	currentVersion: number?
): (boolean, string?)
	local allSteps = steps or Migrations.STEPS
	local current = currentVersion or Migrations.CURRENT_VERSION

	if type(data) ~= "table" then
		return false, "data is not a table"
	end

	local version = data.DataVersion
	if type(version) ~= "number" then
		-- Profiles created before versioning existed are treated as version 1.
		version = 1
	end

	if version > current then
		return false, `data version {version} is newer than server version {current}`
	end
	-- the curve move runs on version 6 saves (it reads the Westbridge step's UnleveledXP)
	local curve = current >= 6 and Migrations.needsCurveMove(data)
	if version == current and not curve then
		data.DataVersion = version
		return true, nil
	end

	local work = deepCopy(data)
	local ok, err = pcall(function()
		while version < current do
			local step = allSteps[version]
			if not step then
				error(`missing migration step {version} -> {version + 1}`, 0)
			end
			step(work)
			version += 1
			work.DataVersion = version
		end
		if curve then
			Migrations.moveCurve(work)
		end
	end)
	if not ok then
		return false, `the save update failed, and the save was left as it was: {err}`
	end
	for k in data do
		if work[k] == nil then
			data[k] = nil
		end
	end
	for k, v in work do
		data[k] = v
	end
	return true, nil
end

-- 2 -> 3 (2026-12-10): each skill's work record (SkillStats, Config/Skills). Fills in how many
-- finished jobs awarded each skill, from Stats.ByJob and the same SKILL_BACKFILL table, once.
-- Quality was never saved per job, so the quality fields start at zero (`rated` = 0), and
-- averages start with the next job. Runs before Reconcile, so it makes SkillStats itself.
Migrations.STEPS[2] = function(data: any)
	local stats = if type(data.SkillStats) == "table" then data.SkillStats else {}
	data.SkillStats = stats
	local byJob = if type(data.Stats) == "table" then data.Stats.ByJob else nil
	if type(byJob) ~= "table" then
		return
	end
	for jobId, count in byJob do
		local award = Migrations.SKILL_BACKFILL[jobId]
		if award and type(count) == "number" and count >= 1 then
			for skill in award do
				local rec = stats[skill]
				if type(rec) ~= "table" then
					rec = { jobs = 0, rated = 0, qualityTotal = 0, perfect = 0, recent = {} }
					stats[skill] = rec
				end
				rec.jobs += math.floor(count)
			end
		end
	end
end

-- The Phase 1 draft item ids (Config/Items before Milestone 5), and what they became. Copied here
-- on purpose, like SKILL_BACKFILL: a shipped step must never change.
Migrations.ITEM_RENAMES = {
	GardenGloves = "ProGardenGloves",
	PushMower2 = "WideDeckMower",
	DetailKit = "CarDetailingKit",
	Bicycle = "CruiserBicycle",
} :: { [string]: string }

-- 3 -> 4 (2026-12-11, Milestone 5.1): inventory. Inventory.Items was item id -> true; each owned
-- item becomes { boughtAt, price } (0 and 0 for anything owned before, marked migrated), under
-- its Milestone 5 id. Adds Equipped and JobEquipped (empty: everyone uses the free Standard
-- tools until they buy). Nothing outside Inventory is touched. No shop existed before, so live
-- saves have no items; this keeps any Studio test items safe all the same.
Migrations.STEPS[3] = function(data: any)
	local inventory = if type(data.Inventory) == "table" then data.Inventory else {}
	data.Inventory = inventory
	local old = if type(inventory.Items) == "table" then inventory.Items else {}
	local items = {}
	for id, value in old do
		if type(id) == "string" then
			local newId = Migrations.ITEM_RENAMES[id] or id
			if type(value) == "table" then
				items[newId] = value
			elseif value == true then
				items[newId] = { boughtAt = 0, price = 0, migrated = true }
			end
		end
	end
	inventory.Items = items
	if type(inventory.Equipped) ~= "table" then
		inventory.Equipped = {}
	end
	if type(inventory.JobEquipped) ~= "table" then
		inventory.JobEquipped = {}
	end
end

-- Item ids renamed after Milestone 5 shipped, and what they became. Copied on purpose, like
-- ITEM_RENAMES: a shipped step must never change.
Migrations.ITEM_RENAMES_5 = {
	ProGardenGloves = "ProGardeningKit", -- 2026-12-11: the gloves became the whole gardening kit
} :: { [string]: string }

-- 4 -> 5 (2026-12-11, Milestone 5.3): the Pro Garden Gloves became the Pro Gardening Kit. Whoever
-- owns the gloves owns the kit, with the same purchase record, and wherever the gloves were in
-- use (every job, or one job), the kit is. Nothing else is touched.
Migrations.STEPS[4] = function(data: any)
	local inventory = data.Inventory
	if type(inventory) ~= "table" then
		return
	end
	local renames = Migrations.ITEM_RENAMES_5
	if type(inventory.Items) == "table" then
		for old, new in renames do
			local record = inventory.Items[old]
			if record ~= nil then
				inventory.Items[old] = nil
				if inventory.Items[new] == nil then
					inventory.Items[new] = record
				end
			end
		end
	end
	local function rename(choice: any)
		if type(choice) == "table" then
			for slot, id in choice do
				if type(id) == "string" and renames[id] then
					choice[slot] = renames[id]
				end
			end
		end
	end
	rename(inventory.Equipped)
	if type(inventory.JobEquipped) == "table" then
		for _, choice in inventory.JobEquipped do
			rename(choice)
		end
	end
end

-- Where Level 11 starts in leveling XP when Westbridge opens: Maplewood's 1,345 plus the 1,400 from
-- 10 to 11. Copied on purpose, like SKILL_BACKFILL: a shipped step must never change, so a later
-- change to Config/Levels doesn't change what this step set aside.
Migrations.LEVEL_11_STARTS_AT = 2745

-- 5 -> 6 (Level 11, Westbridge; docs/world/MILESTONE_12_3_PLAN.md section 5, approved
-- 2026-12-15): banked XP. Until now the game kept one XP total, which went on growing at Level 10.
-- That extra XP counts toward Level 11 up to the full 1,400 and never further, so anything past
-- the start of Level 11 is set aside in UnleveledXP. It stays in TotalXP (the lifetime total:
-- profile and achievements), and Config/Levels.levelXp leaves it out of the level. So a player
-- with 600 XP past Level 10 starts Level 11's 1,400 with 600 done, and one with 1,400 or more is
-- at Level 11 with 0 of the 3,000 to Level 12. New players start at version 6 with nothing set
-- aside. Nothing else is touched: no cash, no skill XP, no TotalXP change.
Migrations.STEPS[5] = function(data: any)
	local total = if type(data.TotalXP) == "number" then math.max(0, math.floor(data.TotalXP)) else 0
	data.UnleveledXP = math.max(0, total - Migrations.LEVEL_11_STARTS_AT)
end

-- The level curve before Julie's change of 2026-12-20, and her curve
-- (docs/world/DIRECTIVE_2026-12-20_LEVEL_11_12_EXPANSION.md section 2). XP from level n to n + 1,
-- levels to 12. Copied on purpose, like LEVEL_11_STARTS_AT: a later change to Config/Levels must
-- not change what the curve move credited. (A test checks CURVE_AFTER is today's curve.)
Migrations.CURVE_BEFORE = { 25, 60, 90, 120, 150, 180, 210, 240, 270, 1400, 3000 }
Migrations.CURVE_AFTER = { 25, 60, 90, 120, 150, 180, 250, 500, 750, 1500, 3000 }

-- The leveling XP at which `level` starts on `curve`.
function Migrations.startOn(curve: { number }, level: number): number
	local total = 0
	for n = 1, math.clamp(math.floor(level), 1, #curve + 1) - 1 do
		total += curve[n]
	end
	return total
end

-- The level an amount of leveling XP reaches on `curve` (levels 1 to #curve + 1).
function Migrations.levelOn(curve: { number }, xp: number): number
	local remaining = math.max(0, math.floor(xp))
	local level = 1
	while level <= #curve and remaining >= curve[level] do
		remaining -= curve[level]
		level += 1
	end
	return level
end

-- Whether a save has yet to have the curve move (no CurveCreditXP: saved before it).
function Migrations.needsCurveMove(data: any): boolean
	return type(data) == "table" and type(data.CurveCreditXP) ~= "number"
end

-- The curve move (2026-12-20). Julie: "Preserve existing player levels and earned progression
-- when implementing these changes." Her curve needs more XP for every level from 8 on, so a save
-- made on the curve before would show a lower level (8 at 835 XP is Level 7 on hers). Instead each
-- player keeps the level they had and the XP they had into it: CurveCreditXP is the difference
-- between where that level starts on her curve and where it started before (0 for Levels 1 to 7,
-- 40 for 8, 300 for 9, 780 for 10, 880 for 11 and 12), and Config/Levels.levelXp adds it to the
-- leveling XP. So Level 9 with 150 of 270 becomes Level 9 with 150 of 750; Level 11 with 1,200 of
-- 3,000 stays exactly that. XP earned from then on counts in full on her curve.
-- Leveling XP only: TotalXP, UnleveledXP, cash, skills and everything else are untouched, and
-- nothing is added to the lifetime total. It runs once per save, after the version steps (so a
-- version 5 save gets the Westbridge step's set-aside first), and the credit is saved with the
-- save; a save that has CurveCreditXP is never credited again, and new players start with 0
-- (Data/Template), on Julie's curve from the start. No new DataVersion.
function Migrations.moveCurve(data: any)
	if not Migrations.needsCurveMove(data) then
		return
	end
	local total = if type(data.TotalXP) == "number" then math.max(0, math.floor(data.TotalXP)) else 0
	local aside = if type(data.UnleveledXP) == "number" then math.max(0, math.floor(data.UnleveledXP)) else 0
	local level = Migrations.levelOn(Migrations.CURVE_BEFORE, math.max(0, total - aside))
	data.CurveCreditXP = Migrations.startOn(Migrations.CURVE_AFTER, level)
		- Migrations.startOn(Migrations.CURVE_BEFORE, level)
end

return Migrations
