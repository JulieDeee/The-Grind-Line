--!strict
-- (Level 14) The rules of a taught course (Config/Training): what's passed, who may start, what the save
-- keeps, and what the counter's card and the Skills app are sent.
--
-- Saved:
--   Taught    = { [course id] = stages passed }   (gone once the credential is held)
--   Certified = { [course id] = os.time() }       (never removed; Config/Qualifications' are kept there too,
--               and count only their own ids, so this one changes none of their achievements)
--   CertificatesSeen = { [course id] = true }     (Julie, 2026-12-28: the certificate has been on their screen.
--               Not there: it's still to be shown, also to players who passed before there was one)
--
-- No requires and no Roblox APIs (Lune tests).

local TrainingRules = {}

local function tableOf(v: unknown): { [any]: any }
	return if type(v) == "table" then v :: any else {}
end

function TrainingRules.holds(data: any, id: string): boolean
	return tableOf(tableOf(data).Certified)[id] ~= nil
end

-- May calls offer this job to the player: do they hold the credential it needs, and have they finished one
-- of the jobs that come before it (Config/Jobs `credential`, `after`)? True for every other job.
function TrainingRules.mayWork(data: any, job: any): boolean
	if job.credential and not TrainingRules.holds(data, job.credential) then
		return false
	end
	if job.after then
		local byJob = tableOf(tableOf(tableOf(data).Stats).ByJob)
		for _, id in job.after do
			if (tonumber(byJob[id]) or 0) > 0 then
				return true
			end
		end
		return false
	end
	return true
end

-- Has the player met this customer: in their Contacts, or introduced (MessageService)?
function TrainingRules.knows(data: any, npcId: string): boolean
	local intros = tableOf(tableOf(tableOf(data).MessageState).Intros)
	return tableOf(tableOf(data).Contacts)[npcId] ~= nil or intros[npcId] ~= nil
end

-- How many of the course's stages are passed (all of them, once the credential is held).
function TrainingRules.passed(data: any, course: any): number
	if TrainingRules.holds(data, course.id) then
		return #course.stages
	end
	local n = tableOf(tableOf(data).Taught)[course.id]
	if type(n) ~= "number" or n ~= n then
		return 0
	end
	-- (never all of them without the credential: the last stage is what gives it)
	return math.clamp(math.floor(n), 0, #course.stages - 1)
end

-- The stage a player starts at: the first they haven't passed, or the first of all if they take it again.
function TrainingRules.startAt(data: any, course: any): number
	return if TrainingRules.holds(data, course.id) then 1 else TrainingRules.passed(data, course) + 1
end

-- Stage `stage` is passed, inside PlayerDataService.update. Returns "Held" the first time the last stage is
-- passed (the credential is saved and the XP is due), else "Stage".
function TrainingRules.pass(data: any, course: any, stage: number, now: number): string
	if TrainingRules.holds(data, course.id) then
		return "Stage" -- taking it again: nothing changes
	end
	data.Taught = tableOf(data.Taught)
	if stage < #course.stages then
		data.Taught[course.id] = math.max(TrainingRules.passed(data, course), stage)
		return "Stage"
	elseif TrainingRules.passed(data, course) < #course.stages - 1 then
		return "Stage" -- (never the last without the ones before it)
	end
	data.Certified = tableOf(data.Certified)
	data.Certified[course.id] = now
	data.Taught[course.id] = nil
	return "Held"
end

-- Is the certificate still to be shown? From the moment the credential is held until the player's screen says
-- it has been up.
function TrainingRules.certificateDue(data: any, course: any): boolean
	return course.certificate ~= nil
		and TrainingRules.holds(data, course.id)
		and tableOf(tableOf(data).CertificatesSeen)[course.id] ~= true
end

-- It has been up, inside PlayerDataService.update. False: it wasn't due, and nothing changes.
function TrainingRules.seen(data: any, course: any): boolean
	if not TrainingRules.certificateDue(data, course) then
		return false
	end
	data.CertificatesSeen = tableOf(data.CertificatesSeen)
	data.CertificatesSeen[course.id] = true
	return true
end

export type Now = {
	level: number,
	onJob: boolean, -- an accepted job
	atEvent: boolean, -- a club run or another community event
	room: boolean, -- a forklift free
	ready: boolean, -- the forklifts are in the game
	justPassed: boolean?, -- they passed it on this visit to the game, so its XP is new
	underway: { stage: number, say: string?, done: number, of: number }?, -- this course, now
}

-- Why the course can't start now, in words for the card. Nil: it can.
function TrainingRules.why(course: any, now: Now): string?
	if now.level < course.level then
		return `Opens at Level {course.level}`
	elseif not now.ready then
		return "Opening soon"
	elseif now.onJob then
		return "Finish your job first"
	elseif now.atEvent then
		return "Finish the event first"
	elseif not now.room then
		return "Every forklift is in use. Try again in a minute"
	end
	return nil
end

-- What the counter's card, the Skills app and the job card during the course are sent (TrainingUpdate).
--   state    "Locked" (below its level), "Open", or "Held" (the credential, with `earnedAt`)
--   running  they're on it now, for the first time or again
--   stages   each one's name, one line about it, and whether it's passed (while it runs: this time round)
--   stage    the one they're on, or would start with (nil once it's held)
--   button   what the card's button says: Start, Continue or Take it again, and Leave while it runs. With a
--            `why` it can't be pressed now. Nil below the course's level
--   say, done, of   while it runs: what to do now, and how much of the stage is done
--   certificate   the certificate is to be shown now, once: { xp = 250 } when they've just passed, {} for a
--            player who passed on an earlier visit. The words are the course's (`certificate`, `credential`),
--            the day is `earnedAt`. It stays here until TrainingAction "Seen", but never while they're on the
--            course again: nothing comes up in front of someone who's driving (Transportation & Logistics)
function TrainingRules.view(data: any, course: any, now: Now): { [string]: any }
	local held = TrainingRules.holds(data, course.id)
	local underway = now.underway
	local passed = if underway then underway.stage - 1 else TrainingRules.passed(data, course)
	local stages = {}
	for i, stage in course.stages do
		stages[i] = { name = stage.name, about = stage.about, passed = i <= passed }
	end
	local locked = not held and now.level < course.level
	local why = if underway then nil else TrainingRules.why(course, now)
	local earned = tableOf(tableOf(data).Certified)[course.id]
	return {
		id = course.id,
		name = course.name,
		credential = course.credential,
		center = course.center,
		level = course.level,
		state = if held then "Held" elseif locked then "Locked" else "Open",
		running = underway ~= nil,
		stages = stages,
		earnedAt = if held and type(earned) == "number" then earned else nil,
		button = if underway
			then "Leave"
			elseif locked then nil
			elseif held then "Take it again"
			elseif passed > 0 then "Continue"
			else "Start",
		why = why,
		stage = if underway then underway.stage elseif held then nil else TrainingRules.startAt(data, course),
		say = if underway then underway.say else nil,
		done = if underway then underway.done else nil,
		of = if underway then underway.of else nil,
		certificate = if not underway and TrainingRules.certificateDue(data, course)
			then { xp = if now.justPassed then course.xp else nil }
			else nil,
	}
end

return TrainingRules
