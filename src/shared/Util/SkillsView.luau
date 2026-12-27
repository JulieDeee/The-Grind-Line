--!strict
-- What the Skills app says, worked out from config (Levels 11–30, L5;
-- docs/gameplay/PHONE_LEVEL_11_30_DATA.md), so no level number or district name is typed into the
-- app and a later milestone, district, skill level or credential needs no phone change:
--   * the recognition card and the Career heading, from Config/Milestones and Config/Districts;
--   * the skill levels' range, from Util/SkillLevels;
--   * the course and certificate lines, from Config/Qualifications;
--   * (D3) the credentials, by tier, held or not held. There are none yet, by design (Department
--     03, 2026-12-18), so the Advanced tier stays hidden.
-- With today's config every line reads exactly as it did before.
--
-- Pure Luau with no requires: the app passes the config in, so Lune tests any levels and districts.

local SkillsView = {}

export type MilestoneLike = { id: string, level: number, name: string }
export type DistrictLike = { name: string, unlockLevel: number, order: number? }

-- Districts in the phone's order: `order`, then unlockLevel, then name (as Maps lists them).
function SkillsView.districtList(districts: { [string]: any }): { DistrictLike }
	local list: { DistrictLike } = {}
	for _, d in districts do
		if type(d) == "table" and type(d.name) == "string" and type(d.unlockLevel) == "number" then
			table.insert(list, d)
		end
	end
	table.sort(list, function(a, b)
		local oa, ob = a.order or math.huge, b.order or math.huge
		if oa ~= ob then
			return oa < ob
		elseif a.unlockLevel ~= b.unlockLevel then
			return a.unlockLevel < b.unlockLevel
		end
		return a.name < b.name
	end)
	return list
end

-- The district a level belongs to: the one opened most recently at or below it (the highest
-- unlockLevel; on a tie, the later in the phone's order). Nil only when none has opened yet.
function SkillsView.districtAt(districts: { [string]: any }, level: number): string?
	local best: DistrictLike? = nil
	for _, d in SkillsView.districtList(districts) do
		if d.unlockLevel <= level and (best == nil or d.unlockLevel >= best.unlockLevel) then
			best = d
		end
	end
	return best and best.name
end

export type Recognition = {
	reached: MilestoneLike?, -- the latest milestone reached
	next: MilestoneLike?, -- the next one, if any
	title: string, -- the recognition card's first line
	line: string, -- and its second
	career: string, -- the Career tab's heading
}

-- The recognition card and the Career heading at this level.
function SkillsView.recognition(
	level: number,
	milestones: { MilestoneLike },
	districts: { [string]: any }
): Recognition
	local reached, nextOne = nil, nil
	for _, m in milestones do
		if m.level <= level then
			if reached == nil or m.level >= reached.level then
				reached = m
			end
		elseif nextOne == nil or m.level < nextOne.level then
			nextOne = m
		end
	end
	local here = SkillsView.districtAt(districts, level)
	local r: Recognition = {
		reached = reached,
		next = nextOne,
		title = "🎓  YOUR PROFESSIONAL EXPERIENCE",
		line = `Level {level}`,
		career = if here then `Level {level} in {here}` else `Level {level}`,
	}
	if reached then
		local by = SkillsView.districtAt(districts, reached.level)
		r.title = `🎓  {string.upper(reached.name)}`
		r.line = if by
			then `Level {level}  ·  Recognized by {by} for your work`
			else `Level {level}  ·  {reached.name}`
		r.career = reached.name
	elseif nextOne then
		r.line = `Level {level}  ·  {nextOne.name} at level {nextOne.level}`
	end
	return r
end

-- The note at the top of My Skills: the levels' range from Util/SkillLevels (`top`, the highest).
function SkillsView.levelsNote(top: number): string
	return `Every skill has its own level, from 1 to {top}, and grows with every job that uses it. The `
		.. "bar shows the way to the next level. Tap a skill for its jobs and record."
end

export type CourseLike = {
	tier: string,
	skillLevel: number,
	jobs: number,
	minPercent: number,
	fee: number,
}
export type CertLike = { tier: string, skillLevel: number, rated: number, average: number, fee: number }

-- The first of a tier's entries (Maplewood's foundation numbers are the same for every skill).
local function firstOf<T>(list: { T }, tier: string): T?
	for _, e in list do
		if (e :: any).tier == tier then
			return e
		end
	end
	return nil
end

-- The Training card's line when no course is in progress, or nil without a course in the tier.
function SkillsView.courseNote(courses: { CourseLike }, tier: string): string?
	local c = firstOf(courses, tier)
	if not c then
		return nil
	end
	return `{if c.fee == 0 then "Free courses" else "Courses"} at the Community Center's Training Center `
		.. `(north wing), once a skill is at level {c.skillLevel}. A course is your next {c.jobs} `
		.. `assignments in that skill at {c.minPercent}% or better.`
end

-- The Certificates card's line before any is held, or nil without a certification in the tier.
function SkillsView.certNote(certs: { CertLike }, tier: string): string?
	local c = firstOf(certs, tier)
	if not c then
		return nil
	end
	local terms = if c.fee == 0 then "Free and permanent." else "Permanent."
	return `Get certified at the Community Center's Certification Office (south wing): a skill at `
		.. `level {c.skillLevel}, its course finished, and {c.average}% or better over your recent work in `
		.. `it (at least {c.rated} rated assignments). {terms}`
end

export type CredentialRow = { id: string, name: string, held: boolean, detail: string }

-- (Level 14) The Career tab's credentials, each from a course taught at a place and tied to no skill (Certified
-- Forklift Operator is the first): held, with the day it was earned, or how far the player is and where it's
-- taught, once their level opens it. `views` are the courses as the server sends them (Util/TrainingRules.view).
function SkillsView.credentials(views: { any }, dateOf: (at: number) -> string): { CredentialRow }
	local out: { CredentialRow } = {}
	for _, view in views do
		local held: boolean = view.state == "Held"
		if not held and view.state ~= "Open" then
			continue
		end
		local passed = 0
		for _, stage in view.stages do
			passed += if stage.passed then 1 else 0
		end
		local detail
		if held then
			local day = if type(view.earnedAt) == "number" then dateOf(view.earnedAt) else ""
			detail = if day ~= "" then `Earned {day}  ·  {view.center}` else view.center
		elseif passed > 0 then
			detail = `{passed} of {#view.stages} stages passed. Carry on any time at the {view.center}.`
		else
			detail = `Not earned yet. The {string.lower(view.name)} is free, any time, at the {view.center}.`
		end
		table.insert(out, { id = view.id, name = view.credential, held = held, detail = detail })
	end
	return out
end

return SkillsView
