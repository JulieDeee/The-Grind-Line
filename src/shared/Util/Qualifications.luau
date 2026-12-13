--!strict
-- The rules for training courses and certifications (Milestone 9; docs/gameplay/
-- MILESTONE_9_PLAN.md, sections 3 to 6). The definitions are Config/Qualifications; levels come in
-- as numbers (Util/SkillLevels on the caller's side), so this has no requires, for Lune.
--
-- Saved:
--   Training   = { Course = course id or "", Jobs = qualifying assignments so far }
--   Trained    = { [course id] = os.time() when finished }  (never removed)
--   Certified  = { [certification id] = os.time() when issued }  (never removed)
--
-- The functions that change the save (enroll, drop, recordJob, certify) are called inside
-- PlayerDataService.update. None of them touches cash, XP, skill XP, stars or jobs.

local Qualifications = {}

local function tableOf(v: unknown): { [any]: any }
	return if type(v) == "table" then v :: any else {}
end

local function count(n: unknown): number
	if type(n) ~= "number" or n ~= n or n == math.huge then
		return 0
	end
	return math.max(0, math.floor(n))
end

-- Has the player finished this course / been issued this certification?
function Qualifications.isTrained(data: any, courseId: string): boolean
	return tableOf(tableOf(data).Trained)[courseId] ~= nil
end

function Qualifications.isCertified(data: any, certId: string): boolean
	return tableOf(tableOf(data).Certified)[certId] ~= nil
end

-- The course in progress (its id and qualifying jobs so far), or nil. A saved id that isn't a
-- course any more counts as none.
function Qualifications.active(data: any, courses: { [string]: any }): (string?, number)
	local t = tableOf(tableOf(data).Training)
	local id = t.Course
	if type(id) == "string" and id ~= "" and courses[id] then
		return id, count(t.Jobs)
	end
	return nil, 0
end

-- Can the player start this course? (ok, reason): "Trained", "Active" (this one is on),
-- "Level" (the skill isn't at the course's level yet), "Busy" (another course is on). Level comes
-- before Busy: it's the more useful thing to know.
function Qualifications.canEnroll(
	data: any,
	course: any,
	level: number,
	courses: { [string]: any }
): (boolean, string?)
	if Qualifications.isTrained(data, course.id) then
		return false, "Trained"
	end
	local active = Qualifications.active(data, courses)
	if active == course.id then
		return false, "Active"
	end
	if level < course.skillLevel then
		return false, "Level"
	end
	if active then
		return false, "Busy"
	end
	return true, nil
end

function Qualifications.enroll(data: any, course: any)
	data.Training = { Course = course.id, Jobs = 0 }
end

function Qualifications.drop(data: any)
	data.Training = { Course = "", Jobs = 0 }
end

-- Does this finished assignment count toward the course? It must give the course's skill and be at
-- the course's quality or better. `info` is JobService.onCompleted's: skills (the award) and
-- percent (whole-percent quality).
function Qualifications.counts(course: any, info: any): boolean
	local skills = tableOf(tableOf(info).skills)
	local gained = skills[course.skill]
	local percent = tableOf(info).percent
	return type(gained) == "number"
		and gained > 0
		and type(percent) == "number"
		and percent >= course.minPercent
end

-- A finished assignment: counts it toward the course in progress. Returns "Counted" (with the new
-- count), "Finished" (the course is done and Trained), or nil (no course, or it didn't count).
function Qualifications.recordJob(
	data: any,
	info: any,
	now: number,
	courses: { [string]: any }
): (string?, number)
	local id, jobs = Qualifications.active(data, courses)
	if not id then
		return nil, 0
	end
	local course = courses[id]
	if not Qualifications.counts(course, info) then
		return nil, jobs
	end
	jobs += 1
	if jobs >= course.jobs then
		data.Trained = tableOf(data.Trained)
		if data.Trained[id] == nil then
			data.Trained[id] = now
		end
		Qualifications.drop(data)
		return "Finished", jobs
	end
	data.Training = { Course = id, Jobs = jobs }
	return "Counted", jobs
end

-- The recent average quality in a skill (whole percents, up to the last 20) and how many it's
-- from, from the save's SkillStats.
function Qualifications.recent(data: any, skill: string): (number?, number)
	local rec = tableOf(tableOf(tableOf(data).SkillStats)[skill])
	local recent = tableOf(rec.recent)
	local n, sum = 0, 0
	for _, p in recent do
		if type(p) == "number" then
			n += 1
			sum += p
		end
	end
	if n == 0 then
		return nil, 0
	end
	return sum / n, n
end

export type Check = { id: string, met: boolean, text: string }

-- Every requirement for a certification, met or not, in order: Level, Course, Rated, Average.
-- `courses` names the course (Config/Qualifications courseById).
function Qualifications.certChecks(data: any, cert: any, level: number, courses: { [string]: any }): { Check }
	local average, rated = Qualifications.recent(data, cert.skill)
	local course = courses[cert.course]
	local shown = if average then math.floor(average) else nil
	return {
		{
			id = "Level",
			met = level >= cert.skillLevel,
			text = `Skill level {cert.skillLevel} (you're level {level})`,
		},
		{
			id = "Course",
			met = Qualifications.isTrained(data, cert.course),
			text = `{if course then course.name else "The course"} finished`,
		},
		{
			id = "Rated",
			met = rated >= cert.rated,
			text = `At least {cert.rated} rated assignments in the skill (you have {rated})`,
		},
		{
			id = "Average",
			met = average ~= nil and average >= cert.average,
			text = if shown
				then `Average quality {cert.average}% or more (yours: {shown}%)`
				else `Average quality {cert.average}% or more (none recorded yet)`,
		},
	}
end

-- Can the player be certified now? (ok, reason): "Certified" (already), or the first unmet check's
-- id.
function Qualifications.canCertify(
	data: any,
	cert: any,
	level: number,
	courses: { [string]: any }
): (boolean, string?)
	if Qualifications.isCertified(data, cert.id) then
		return false, "Certified"
	end
	for _, check in Qualifications.certChecks(data, cert, level, courses) do
		if not check.met then
			return false, check.id
		end
	end
	return true, nil
end

function Qualifications.certify(data: any, cert: any, now: number)
	data.Certified = tableOf(data.Certified)
	if data.Certified[cert.id] == nil then
		data.Certified[cert.id] = now
	end
end

-- The ids the player holds, sorted (for profiles and the Skills app).
function Qualifications.held(data: any, field: "Trained" | "Certified", known: { [string]: any }): { string }
	local out = {}
	for id, when in tableOf(tableOf(data)[field]) do
		if type(id) == "string" and known[id] and when ~= nil then
			table.insert(out, id)
		end
	end
	table.sort(out)
	return out
end

-- (9.3) The Certification Office's wall: one frame per certified player in the server, newest
-- certificate first, up to `max`. `people` = { { name, certified = save's Certified } }. Each
-- entry: { name, id (their newest certificate), at, more (how many others they hold) }.
function Qualifications.wall(people: { any }, known: { [string]: any }, max: number): { any }
	local out = {}
	for _, person in people do
		local newest, at, held = nil, -1, 0
		for id, when in tableOf(tableOf(person).certified) do
			if type(id) == "string" and known[id] and type(when) == "number" then
				held += 1
				if when > at or (when == at and newest and id < newest) then
					newest, at = id, when
				end
			end
		end
		if newest and type(person.name) == "string" then
			table.insert(out, { name = person.name, id = newest, at = at, more = held - 1 })
		end
	end
	table.sort(out, function(a, b)
		if a.at ~= b.at then
			return a.at > b.at
		end
		return a.name < b.name
	end)
	while #out > max do
		table.remove(out)
	end
	return out
end

-- One check that later content names as a requirement (a Westbridge job, a contract, a business
-- category): { skill?, skillLevel?, trained? (course id), certified? (certification id) }. Every
-- field given must be met. `levelOf(skillId)` gives a skill's level.
function Qualifications.meets(data: any, requirement: any, levelOf: (skill: string) -> number): boolean
	local r = tableOf(requirement)
	if type(r.skill) == "string" and type(r.skillLevel) == "number" and levelOf(r.skill) < r.skillLevel then
		return false
	end
	if type(r.trained) == "string" and not Qualifications.isTrained(data, r.trained) then
		return false
	end
	if type(r.certified) == "string" and not Qualifications.isCertified(data, r.certified) then
		return false
	end
	return true
end

return Qualifications
