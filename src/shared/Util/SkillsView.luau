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

-- (D3) A credential (Config/Qualifications, kind "Credential"): recognition only, never a rule.
export type CredentialLike = {
	id: string,
	kind: string?,
	name: string,
	tier: string,
	center: string?,
	vehicle: string?,
}
export type CredentialRow = { id: string, name: string, detail: string?, held: boolean }
export type TierCard = { tier: string, name: string, rows: { CredentialRow } }

-- The credentials, one card per tier in Qualifications.TIERS order, each listed as held or not.
-- `held` holds the ids of the credentials the player holds: the server's `career.credentials`, a list of
-- its own next to `trained` and `certified` (Gameplay, 2026-12-20). Missing means none held.
-- A tier with no credential has no card, so the Advanced tier stays hidden while it's empty.
-- `centerName` names a center id (Config/CareerCenters), or nil when it isn't known.
function SkillsView.credentialCards(
	credentials: { CredentialLike }?,
	tiers: { { id: string, name: string } },
	held: { string }?,
	centerName: (id: string) -> string?
): { TierCard }
	local isHeld: { [string]: boolean } = {}
	for _, id in held or {} do
		if type(id) == "string" then
			isHeld[id] = true
		end
	end
	local out: { TierCard } = {}
	for _, t in tiers do
		local rows: { CredentialRow } = {}
		for _, c in credentials or {} do
			if
				type(c) == "table"
				and c.tier == t.id
				and (c.kind == nil or c.kind == "Credential")
				and type(c.id) == "string"
				and type(c.name) == "string"
			then
				local where = if type(c.center) == "string" then centerName(c.center) else nil
				local bits = {}
				if type(c.vehicle) == "string" and c.vehicle ~= "" then
					table.insert(bits, c.vehicle)
				end
				if where then
					table.insert(bits, where)
				end
				table.insert(rows, {
					id = c.id,
					name = c.name,
					detail = if #bits > 0 then table.concat(bits, "  ·  ") else nil,
					held = isHeld[c.id] == true,
				})
			end
		end
		if #rows > 0 then
			table.insert(out, { tier = t.id, name = t.name, rows = rows })
		end
	end
	return out
end

return SkillsView
