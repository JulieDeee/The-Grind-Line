--!strict
-- The testers' shortcut (Level 11, approved by Julie 2026-12-19): a test save that starts at Level 10,
-- 11 or 12, so a playtest of Westbridge doesn't need the climb from Level 1 (about 2 hours 20 minutes),
-- or Level 12's work the 3,000 XP from Level 11 (Executive Development, 2026-12-19 late).
-- TesterSaveService decides who may use it and keeps each tester's choice; PlayerDataService opens
-- the test save (Data/SaveKeys "Tester_Player_<id>") in place of the tester's own, which isn't opened
-- at all meanwhile. No requires and no Roblox APIs (Lune tests).
--
-- A new test save is a new player's save (the template) with what a player at that level would
-- typically have, so the game around it behaves as it would for them:
--   * the level's XP, exactly (no banked XP);
--   * every Maplewood customer open by then already met, with a finished job each, so Maplewood's
--     introductions aren't sent again (the first inbox remembers met customers as introduced);
--   * a typical count of finished jobs (also the stars) and some cash;
--   * the Cruiser Bicycle, to reach Westbridge.
-- Westbridge's customers aren't met: they come through Mr. Collins's welcome and the introductions,
-- as for any player. Unlocks, achievements and the Level 10 milestone are credited by their own
-- services on joining, as for any save already that far.

local TesterStart = {}

-- The levels a test save can start at.
TesterStart.LEVELS = { 10, 11, 12 }

-- A typical player arriving at the level, from the Maplewood pacing (Config/Levels: about 1,345 XP
-- by Level 10, 2,745 by 11, at 25 to 60 XP a job). Level 12 (5,745 XP): Level 11's work is about
-- 125 XP and $315 a job (docs/gameplay/LEVEL_11_JOB_INVENTORY.md, provisional), so about 24 jobs
-- more, and the cash kept as at Level 11. Test saves only; nothing in the game pays these.
TesterStart.START = {
	[10] = { jobs = 35, cash = 1500 },
	[11] = { jobs = 65, cash = 3000 },
	[12] = { jobs = 90, cash = 8000 },
} :: { [number]: { jobs: number, cash: number } }

-- Owned from the start (Config/Items ids).
TesterStart.ITEMS = { "CruiserBicycle" }

-- A tester's choice (TesterSaveService's store): which save their next join opens ("Test" or
-- "Own"), the level of their test save, and when it was started. A new startId makes the next join
-- start the test save afresh; the same one continues it.
export type Choice = { mode: string, level: number, startId: number }

-- The tester list's attributes on ServerStorage: "LevelTesters", then "LevelTesters2" up to
-- "LevelTesters9". Roblox refuses attribute text over 50 characters (about four ids), so a longer list
-- is split across them.
TesterStart.LIST_PARTS = 9

function TesterStart.listName(i: number): string
	return if i == 1 then "LevelTesters" else `LevelTesters{i}`
end

-- Whether a user id is in a list of ids (the attributes above, joined: user ids separated by commas
-- or spaces).
function TesterStart.isListed(list: unknown, userId: number): boolean
	if type(list) ~= "string" then
		return false
	end
	for id in list:gmatch("%d+") do
		if tonumber(id) == userId then
			return true
		end
	end
	return false
end

local function isLevel(level: unknown): boolean
	return type(level) == "number" and table.find(TesterStart.LEVELS, level) ~= nil
end

TesterStart.isLevel = isLevel

-- The test levels a server can open: those up to its highest level (Config/Levels.MAX_LEVEL).
function TesterStart.levelsUpTo(maxLevel: number): { number }
	local out = {}
	for _, level in TesterStart.LEVELS do
		if level <= maxLevel then
			table.insert(out, level)
		end
	end
	return out
end

-- A stored choice, checked; nil for anything else (nothing stored, or not one of ours).
function TesterStart.choice(value: unknown): Choice?
	if type(value) ~= "table" then
		return nil
	end
	local v = value :: any
	if (v.mode ~= "Test" and v.mode ~= "Own") or not isLevel(v.level) or type(v.startId) ~= "number" then
		return nil
	end
	return { mode = v.mode, level = v.level, startId = v.startId }
end

-- Whether an open test save is to be started afresh for this choice: never started, or a new one
-- asked for since.
function TesterStart.needsStart(data: any, choice: Choice): boolean
	local stamp = type(data) == "table" and data.TesterStart or nil
	return type(stamp) ~= "table" or stamp.StartId ~= choice.startId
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

-- Total XP at the start of a level.
function TesterStart.xpFor(xpToNext: { number }, level: number): number
	local total = 0
	for n = 1, level - 1 do
		total += xpToNext[n]
	end
	return total
end

export type Context = {
	template: { [any]: any }, -- Data/Template
	xpToNext: { number }, -- Config/Levels XP_TO_NEXT
	npcs: { [string]: any }, -- Config/NPCs
	slots: { [string]: string }, -- item id -> its slot (Config/Items), for ITEMS
}

-- Fills an open test save (`target`, the profile's Data) as a new save at `choice.level`: everything
-- it had before is removed, the template copied in (nothing shared), then the start above. The
-- tester's own save isn't involved.
function TesterStart.fill(target: { [any]: any }, choice: Choice, ctx: Context, now: number)
	for k in target do
		target[k] = nil
	end
	for k, v in ctx.template do
		target[k] = deepCopy(v)
	end
	local level = choice.level
	local start = TesterStart.START[level]
	local data = target :: any
	data.TotalXP = TesterStart.xpFor(ctx.xpToNext, level)
	data.UnleveledXP = 0
	data.Cash = start.cash
	local ids = {}
	for id, npc in ctx.npcs do
		if npc.district == nil and npc.levelRequired <= level and npc.jobs[1] ~= nil then
			table.insert(ids, id)
		end
	end
	table.sort(ids)
	for _, id in ids do
		local job = ctx.npcs[id].jobs[1]
		data.Contacts[id] = {
			unlocked = true,
			jobsDone = 1,
			byJob = { [job] = 1 },
			metAt = now,
			lastJob = job,
			lastJobAt = now,
		}
		data.Stats.ByJob[job] = (data.Stats.ByJob[job] or 0) + 1
	end
	local jobs = math.max(start.jobs, #ids)
	data.Stats.JobsCompleted = jobs
	data.Stars = jobs
	for _, itemId in TesterStart.ITEMS do
		data.Inventory.Items[itemId] = { boughtAt = now, price = 0 }
		local slot = ctx.slots[itemId]
		if slot then
			data.Inventory.Equipped[slot] = itemId
		end
	end
	-- marks the save as a test save, and which start it is
	data.TesterStart = { Level = level, StartId = choice.startId, At = now }
end

return TesterStart
