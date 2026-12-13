--!strict
-- The career centers (Milestone 9; docs/gameplay/MILESTONE_9_PLAN.md, section 6): the places that
-- offer training, certifications and career services. Courses and certifications name their
-- center (Config/Qualifications), so a later district's center adds its own without copying
-- Maplewood's systems.
--
--   * Maplewood Community Center: open. Foundation training, basic certifications, career guidance.
--     Its desks are the Community Center's ServicePoints (src/kit/CommunityCenter.luau).
--   * Westbridge Enterprise Center (provisional name): planned only, nothing built. A combined
--     business and career center: advanced training, specialized certifications, business
--     registration, licensing, employee recruitment and commercial contracts.
--
-- Pure data with no requires, for Lune.

local CareerCenters = {}

export type Center = {
	id: string,
	name: string,
	district: string,
	tier: string, -- Config/Qualifications TIERS
	status: "Open" | "Planned",
	offers: { string },
	-- desk -> the ServicePoint's Service attribute in the world (open centers only)
	desks: { [string]: string },
	place: string?, -- the ServicePoints' PlaceId attribute
}

CareerCenters.LIST = {
	{
		id = "MaplewoodCommunityCenter",
		name = "Maplewood Community Center",
		district = "Maplewood",
		tier = "Foundation",
		status = "Open",
		offers = { "Training", "Certification", "Guidance" },
		desks = { Training = "CareerTraining", Certification = "Certifications" },
		place = "CommunityCenter",
	},
	{
		id = "WestbridgeEnterpriseCenter",
		name = "Westbridge Enterprise Center", -- provisional
		district = "Westbridge",
		tier = "Advanced",
		status = "Planned",
		offers = {
			"AdvancedTraining",
			"SpecializedCertification",
			"BusinessRegistration",
			"Licensing",
			"EmployeeRecruitment",
			"CommercialContracts",
		},
		desks = {},
	},
} :: { Center }

CareerCenters.byId = {} :: { [string]: Center }
for _, c in CareerCenters.LIST do
	CareerCenters.byId[c.id] = c
end

-- The open centers only.
function CareerCenters.open(): { Center }
	local out = {}
	for _, c in CareerCenters.LIST do
		if c.status == "Open" then
			table.insert(out, c)
		end
	end
	return out
end

return CareerCenters
