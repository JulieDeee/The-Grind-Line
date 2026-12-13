--!strict
-- Training courses and certifications (Milestone 9; docs/gameplay/MILESTONE_9_PLAN.md, sections 3,
-- 4 and 6). One list for every district: Maplewood's foundation courses and certifications are
-- here, and Westbridge's advanced ones will be added to the same lists (with their own `tier` and
-- `center`), so the rules in Util/Qualifications and CareerService serve both without copies.
--
--   course         Supervised practice: the next `jobs` finished assignments that give `skill` at
--                  `minPercent` quality or better. Needs the skill at `skillLevel`. Free (`fee` 0)
--                  until the Milestone 10 review. Saved as Trained[id] = os.time().
--   certification  Needs the skill at `skillLevel`, the `course` finished, at least `rated` rated
--                  assignments in the skill and an `average` of at least that over the most recent
--                  (up to Config/Skills RECENT_COUNT, 20). Permanent: no fee, never expires. Saved
--                  as Certified[id] = os.time().
--
-- Recognition only: nothing here pays, gives XP or opens or closes a job. Every number is
-- provisional until the Milestone 10 review. Pure data with no requires, for Lune.

local Qualifications = {}

export type Course = {
	id: string,
	kind: "Course",
	skill: string,
	name: string,
	tier: string,
	center: string,
	skillLevel: number,
	jobs: number,
	minPercent: number,
	fee: number,
}

export type Certification = {
	id: string,
	kind: "Certification",
	skill: string,
	name: string,
	tier: string,
	center: string,
	skillLevel: number,
	course: string,
	rated: number,
	average: number,
	fee: number,
}

-- The tiers, lowest first. Maplewood teaches the foundation; Westbridge (Milestone 11 and later)
-- the advanced tier.
Qualifications.TIERS = {
	{ id = "Foundation", name = "Foundation" },
	{ id = "Advanced", name = "Advanced" },
}

-- Maplewood's foundation numbers (approved 2026-12-13, provisional).
local FOUNDATION = {
	center = "MaplewoodCommunityCenter",
	courseLevel = 3,
	courseJobs = 3,
	coursePercent = 85,
	certLevel = 5,
	certRated = 5,
	certAverage = 90,
}

-- Per skill: the course's name and the certificate's title.
local MAPLEWOOD = {
	{ skill = "Landscaping", course = "Landscaping Fundamentals", title = "Certified Landscaper" },
	{
		skill = "PropertyMaintenance",
		course = "Property Maintenance Fundamentals",
		title = "Certified Maintenance Technician",
	},
	{
		skill = "Cleaning",
		course = "Professional Cleaning Fundamentals",
		title = "Certified Cleaning Professional",
	},
	{
		skill = "AutomotiveCare",
		course = "Automotive Care Fundamentals",
		title = "Certified Auto Care Technician",
	},
	{ skill = "AnimalCare", course = "Animal Care Fundamentals", title = "Certified Animal Care Specialist" },
	{ skill = "Logistics", course = "Logistics Fundamentals", title = "Certified Delivery Specialist" },
	{
		skill = "CustomerService",
		course = "Customer Service Fundamentals",
		title = "Certified Customer Service Professional",
	},
}

Qualifications.COURSES = {} :: { Course }
Qualifications.CERTIFICATIONS = {} :: { Certification }

for _, row in MAPLEWOOD do
	local courseId = `{row.skill}Course`
	table.insert(Qualifications.COURSES, {
		id = courseId,
		kind = "Course",
		skill = row.skill,
		name = row.course,
		tier = "Foundation",
		center = FOUNDATION.center,
		skillLevel = FOUNDATION.courseLevel,
		jobs = FOUNDATION.courseJobs,
		minPercent = FOUNDATION.coursePercent,
		fee = 0,
	})
	table.insert(Qualifications.CERTIFICATIONS, {
		id = `{row.skill}Certified`,
		kind = "Certification",
		skill = row.skill,
		name = row.title,
		tier = "Foundation",
		center = FOUNDATION.center,
		skillLevel = FOUNDATION.certLevel,
		course = courseId,
		rated = FOUNDATION.certRated,
		average = FOUNDATION.certAverage,
		fee = 0,
	})
end

Qualifications.courseById = {} :: { [string]: Course }
for _, c in Qualifications.COURSES do
	Qualifications.courseById[c.id] = c
end

Qualifications.certificationById = {} :: { [string]: Certification }
for _, c in Qualifications.CERTIFICATIONS do
	Qualifications.certificationById[c.id] = c
end

-- The courses and certifications a center offers, in list order.
function Qualifications.coursesAt(centerId: string): { Course }
	local out = {}
	for _, c in Qualifications.COURSES do
		if c.center == centerId then
			table.insert(out, c)
		end
	end
	return out
end

function Qualifications.certificationsAt(centerId: string): { Certification }
	local out = {}
	for _, c in Qualifications.CERTIFICATIONS do
		if c.center == centerId then
			table.insert(out, c)
		end
	end
	return out
end

return Qualifications
