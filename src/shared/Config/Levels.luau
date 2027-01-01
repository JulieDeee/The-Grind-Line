--!strict
-- The level curve: Maplewood (levels 1–10), then Westbridge (Level 11 on).
-- XP_TO_NEXT[n] = XP needed to go from level n to level n + 1.
-- Julie's curve (2026-12-20, docs/world/DIRECTIVE_2026-12-20_LEVEL_11_12_EXPANSION.md section 2,
-- "the following table supersedes previous XP progression requirements"): the early levels stay
-- easy (the first job, 25 XP, levels the player up; 1 to 7 unchanged), and from Level 7 the steps
-- grow as players prepare for Westbridge: 250, 500, 750, then 1,500 from 10 to 11 and 3,000 from
-- 11 to 12 (kept, approvals of 2026-12-20). Her words: "Do not increase the XP thresholds without
-- my approval." Before it, 7 to 11 was 210, 240, 270 and 1,400 (Data/Migrations keeps that curve).
--
-- Leveling XP and lifetime XP (Level 11, the banked-XP rule): the save keeps one lifetime total,
-- TotalXP, which only ever grows. A player's leveling XP is that total less `UnleveledXP`, the XP
-- the Westbridge save update set aside (Data/Migrations step 5 -> 6): XP earned past Level 10
-- before Westbridge opened counts toward Level 11 up to the full 1,400, and never further. Plus
-- `CurveCreditXP`, what the curve move credited (Data/Migrations.moveCurve, 2026-12-20): a player
-- who reached a level on the curve before keeps that level and the XP they had into it. Read a
-- player's level with `Levels.ofData(data)`, never `fromTotalXp(data.TotalXP)`.
--
-- This module has no requires and, apart from the version-6 gate's Studio check below, no Roblox
-- APIs, so it can be unit-tested with Lune (which has no `game`, so it runs as version 6).

local Levels = {}

-- (Executive Development, 2026-12-19) Version 6, the save format with levels to 12 and the
-- banked-XP rule, ran only in Studio until Julie approved its publication. (Julie, 2026-12-19
-- late: "publish level 11 and 12".) It's approved, so every server runs it: a version 5 save
-- moves to version 6 when it opens, and a version 5 build then refuses it (Data/Migrations).
-- V6_APPROVED is set here AND in Data/Migrations (a test checks they agree).
Levels.V6_APPROVED = true
Levels.V6 = Levels.V6_APPROVED or typeof(game) ~= "Instance" or game:GetService("RunService"):IsStudio()

-- (Level 13: docs/gameplay/LEVEL_13_PLAN.md) The one switch. On: levels go to 13, and its jobs, customers
-- and kits open. Off, levels stop at 12 and its jobs are `pending` (Config/Jobs), so nothing of it is
-- offered.
Levels.LEVEL_13 = true

-- (Level 14: docs/gameplay/LEVEL_14_PLAN.md, approved by Julie 2026-12-26) The same switch for Level 14: off
-- until Julie opens it. It's never on without Level 13.
Levels.LEVEL_14 = true

-- (Level 15: docs/gameplay/LEVEL_15_IDEAS.md, approved by Julie 2026-12-27) The same switch for Level 15, and
-- with it the 6,500 XP from 14 to 15. Off: levels stop at 14 and its jobs are `pending` (Config/Jobs). It's
-- never on without Level 14.
Levels.LEVEL_15 = true

-- (Level 16: docs/gameplay/LEVEL_16_PLAN.md; its jobs approved by Julie, 2026-12-28) The same switch for Level 16.
-- Off until Julie opens it: levels stop at 15 and its jobs are `pending` (Config/Jobs). It's never on without
-- Level 15. Buying a home opens at this level too, by its own switch (HOMES_FOR_SALE below).
Levels.LEVEL_16 = false

-- (Level 14) Its forklift part has its own switch: the Academy's course, the credential and the three
-- forklift jobs. On since 2026-12-27 (Julie: "can you make it live so i can do it on my phone?"). They open
-- with Level 14; without it, or without the forklifts (ForkliftService), nothing of them shows.
Levels.FORKLIFTS = true

-- (docs/gameplay/DOG_WALKING_PLAN.md; Julie, 2026-12-27) The dog walks of Levels 10, 11 and 13. Their own switch:
-- they're for players from Level 10 on, whatever Level 14 does. Off, they're `pending` (Config/Jobs) and
-- today's two walks stay as they are.
Levels.DOG_WALKS = true

-- (docs/gameplay/HOME_BUYING_SERVER.md; the plan approved by Julie, 2026-12-27) Buying a home in Westbridge. Off
-- until Level 16: the server refuses every step of it, no home but the studio exists (Config/Homes), and
-- the Home app and the save's homes work exactly as they did before it.
Levels.HOMES_FOR_SALE = false

-- (Level 17: docs/business/COMPANY_STEP_1.md; the plan approved by Julie, 2026-12-31) A player's own company. Off
-- until Julie opens it, and never on while levels stop before 17 (a test checks): every step is refused, no
-- customer calls about one, and nothing reads or writes a save's `Companies`.
Levels.COMPANIES = false

-- The highest level in the game. Each step up needs its own XP_TO_NEXT entry.
Levels.MAX_LEVEL = if not Levels.V6
	then 10
	elseif Levels.LEVEL_14 and Levels.LEVEL_15 and Levels.LEVEL_16 then 16
	elseif Levels.LEVEL_14 and Levels.LEVEL_15 then 15
	elseif Levels.LEVEL_14 then 14
	elseif Levels.LEVEL_13 then 13
	else 12

-- Maplewood's last level. The Maplewood pacing models stop here.
Levels.MAPLEWOOD_MAX_LEVEL = 10

Levels.XP_TO_NEXT = {
	25, -- 1 -> 2
	60, -- 2 -> 3
	90, -- 3 -> 4
	120, -- 4 -> 5
	150, -- 5 -> 6
	180, -- 6 -> 7
	250, -- 7 -> 8 (Julie, 2026-12-20; was 210)
	500, -- 8 -> 9 (was 240)
	750, -- 9 -> 10 (was 270)
	1500, -- 10 -> 11, Westbridge (was 1,400)
	3000, -- 11 -> 12
}
if Levels.LEVEL_13 then
	Levels.XP_TO_NEXT[12] = 4000 -- 12 -> 13 (Julie, 2026-12-24)
end
if Levels.LEVEL_14 then
	Levels.XP_TO_NEXT[13] = 5000 -- 13 -> 14 (Julie, 2026-12-26)
end
if Levels.LEVEL_14 and Levels.LEVEL_15 then
	Levels.XP_TO_NEXT[14] = 6500 -- 14 -> 15 (Julie, 2026-12-27: "6500 xp")
end
if Levels.LEVEL_14 and Levels.LEVEL_15 and Levels.LEVEL_16 then
	Levels.XP_TO_NEXT[15] = 8000 -- 15 -> 16 (proposed 2026-12-31: Julie's yes is still to come)
end

export type LevelInfo = {
	level: number,
	xpIntoLevel: number, -- XP earned since reaching this level
	xpForNext: number, -- XP needed for the next level (0 at max level)
	isMax: boolean,
}

-- The level for an amount of leveling XP.
function Levels.fromTotalXp(totalXp: number): LevelInfo
	local remaining = math.max(0, math.floor(totalXp))
	local level = 1
	while level < Levels.MAX_LEVEL do
		local need = Levels.XP_TO_NEXT[level]
		if remaining < need then
			return { level = level, xpIntoLevel = remaining, xpForNext = need, isMax = false }
		end
		remaining -= need
		level += 1
	end
	return { level = Levels.MAX_LEVEL, xpIntoLevel = remaining, xpForNext = 0, isMax = true }
end

-- The leveling XP at which `level` starts (1 -> 0, 2 -> 25, 10 -> 2,125, 11 -> 3,625, 12 -> 6,625).
function Levels.xpToReach(level: number): number
	local total = 0
	for n = 1, math.clamp(math.floor(level), 1, Levels.MAX_LEVEL) - 1 do
		total += Levels.XP_TO_NEXT[n]
	end
	return total
end

-- The curve up to `maxLevel`, for models that stop there (Maplewood's pacing: MAPLEWOOD_MAX_LEVEL).
function Levels.curveTo(maxLevel: number): { number }
	local out = {}
	for n = 1, math.clamp(math.floor(maxLevel), 1, Levels.MAX_LEVEL) - 1 do
		out[n] = Levels.XP_TO_NEXT[n]
	end
	return out
end

-- A player's leveling XP: their lifetime TotalXP less the XP set aside by the Westbridge update,
-- plus what the curve move credited. The credit is leveling XP only: TotalXP (the lifetime total)
-- never includes it.
function Levels.levelXp(data: any): number
	local total = if type(data) == "table" and type(data.TotalXP) == "number" then data.TotalXP else 0
	local aside = if type(data) == "table" and type(data.UnleveledXP) == "number" then data.UnleveledXP else 0
	local credit = if type(data) == "table" and type(data.CurveCreditXP) == "number"
		then data.CurveCreditXP
		else 0
	return math.max(0, math.floor(total) - math.max(0, math.floor(aside))) + math.max(0, math.floor(credit))
end

-- A player's level, from their save.
function Levels.ofData(data: any): LevelInfo
	return Levels.fromTotalXp(Levels.levelXp(data))
end

return Levels
