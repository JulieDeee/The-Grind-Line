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

-- (9.4) Career guidance: next steps from the player's own record. Suggestions only; nothing is
-- locked or chosen. `ctx`:
--   skills     Config/Skills LIST (id, name, icon)
--   courses    Config/Qualifications COURSES; certs: CERTIFICATIONS (the first for a skill is used)
--   xpOf(id)   the skill's XP; levelOf(xp); xpFor(level) (Util/SkillLevels)
--   jobsFor    skill id -> job names that give it (for "try something new")
--   shared     the skill every job gives (Customer Service): it grows with any work, so it isn't
--              counted as an interest unless it's the only one
-- Returns { interests = { skill ids, most worked first, up to 2 }, steps = { { skill, label, kind,
-- text } } (up to `max`) }. Kinds: Certified, Course, Certify, Improve, Train, Grow, Try.
function Qualifications.nextSteps(data: any, ctx: any, max: number): { [string]: any }
	local stats = tableOf(tableOf(data).SkillStats)
	local activeId, activeJobs = nil, 0
	local courseFor, certFor = {}, {}
	for _, c in ctx.courses do
		courseFor[c.skill] = courseFor[c.skill] or c
	end
	for _, c in ctx.certs do
		certFor[c.skill] = certFor[c.skill] or c
	end
	local byId = {}
	for _, c in ctx.courses do
		byId[c.id] = c
	end
	activeId, activeJobs = Qualifications.active(data, byId)

	-- the skills the player has actually worked in, most worked first
	local worked = {}
	for i, skill in ctx.skills do
		local jobs = count(tableOf(stats[skill.id]).jobs)
		local xp = count(ctx.xpOf(skill.id))
		if jobs > 0 or xp > 0 then
			table.insert(worked, { skill = skill, jobs = jobs, xp = xp, order = i })
		end
	end
	table.sort(worked, function(a, b)
		local sa, sb = a.skill.id == ctx.shared, b.skill.id == ctx.shared
		if sa ~= sb then
			return sb -- the shared skill after the rest
		end
		if a.jobs ~= b.jobs then
			return a.jobs > b.jobs
		end
		if a.xp ~= b.xp then
			return a.xp > b.xp
		end
		return a.order < b.order
	end)
	local interests = {}
	for _, w in worked do
		if #interests < 2 and (w.skill.id ~= ctx.shared or #worked == 1) then
			table.insert(interests, w.skill.id)
		end
	end

	-- one skill not tried yet keeps the last place: every profession stays open
	local untried = nil
	for _, skill in ctx.skills do
		local names = tableOf(ctx.jobsFor)[skill.id]
		if count(ctx.xpOf(skill.id)) == 0 and type(names) == "table" and #names > 0 then
			untried = { skill = skill, job = names[1] }
			break
		end
	end
	local steps = {}
	local limit = if untried then max - 1 else max
	local function add(skill: any, kind: string, text: string)
		if #steps < limit then
			table.insert(
				steps,
				{ skill = skill.id, label = `{skill.icon} {skill.name}`, kind = kind, text = text }
			)
		end
	end
	for _, w in worked do
		local skill = w.skill
		local level = ctx.levelOf(w.xp)
		local course, cert = courseFor[skill.id], certFor[skill.id]
		if cert and Qualifications.isCertified(data, cert.id) then
			add(skill, "Certified", `{cert.name}. Keep growing: every level still counts.`)
		elseif course and activeId == course.id then
			add(
				skill,
				"Course",
				`{course.name}: {activeJobs} of {course.jobs} done. Your next jobs in it at {course.minPercent}% or better count.`
			)
		elseif course and Qualifications.isTrained(data, course.id) and cert then
			local ok, why = Qualifications.canCertify(data, cert, level, byId)
			if ok then
				add(skill, "Certify", `Ready to be certified at the Certification Office.`)
			elseif why == "Level" then
				local need = (ctx.xpFor(cert.skillLevel) or 0) - w.xp
				add(skill, "Grow", `{need} XP to level {cert.skillLevel}, then you can be certified.`)
			elseif why == "Rated" then
				local _, n = Qualifications.recent(data, skill.id)
				add(skill, "Improve", `{cert.rated - n} more rated jobs in it, then you can be certified.`)
			else
				local avg = Qualifications.recent(data, skill.id)
				add(
					skill,
					"Improve",
					`Your recent average is {if avg then math.floor(avg) else 0}%; {cert.average}% needed to be certified.`
				)
			end
		elseif course and level >= course.skillLevel then
			add(
				skill,
				"Train",
				if activeId
					then `{course.name} is open to you after your current course.`
					else `You can start {course.name} at the Training Center.`
			)
		elseif course then
			local need = (ctx.xpFor(course.skillLevel) or 0) - w.xp
			add(skill, "Grow", `{need} XP to level {course.skillLevel}, then its course opens.`)
		end
	end
	if untried then
		limit = max
		add(untried.skill, "Try", `Not tried yet. Jobs like {untried.job} build it.`)
	end
	return { interests = interests, steps = steps }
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
