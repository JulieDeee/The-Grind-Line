--!strict
-- Grounds Cleanup (2026-12-11, docs/gameplay/STARTER_JOBS_PLAN.md): litter (soda cans, paper,
-- pizza boxes: the house-cleaning trash) over a public place's paths and lawn, picked up into a
-- trash bag. Data only, so it can be tested with Lune. JobService puts an invisible marker over
-- each area and lays the litter on the ground there, not under the benches, the fountain or the
-- play equipment.
--
-- Each place is its own work area (`name` is what gets reserved), so picking up litter doesn't
-- hold the leaf blowing, mowing or washing there: litter on a path someone is blowing is fine.
-- Mrs. Foster has two (the park's paths and the playground), so two players can work for her at once.
--
-- Measured from the place (2026-12-11): the park's paths and plaza are at height 0.35 (the
-- promenade x -154 to -146 from the sidewalk to the plaza at z -93; the plaza round the fountain at
-- -150, -108, 15 across); the playground's safety surface is x -100 to -74, z -114 to -88 at 0.3,
-- with its path from the side path (x -104.5) to the gate; the Community Center's front lawn is
-- at 0 (x 23 to 56, mostly flower beds and the portico; the side lawn past the north wing is
-- open), its forecourt at 0.4. Each place has about a dozen pieces of litter: `coverage` is the
-- share of its open spots (4 studs apart) that get one.
--
-- (2026-12-16) Each place has its own minimum time, `minSeconds`: players cleared the litter well
-- inside the old 25 s and waited at "Finishing up". The playground 10 s, the park's paths 15 s,
-- the Community Center 18 s; the job's own minimum (Config/Jobs) is the smallest of them.

local Grounds = {}

export type Area = { x0: number, x1: number, z0: number, z1: number, y: number }
export type Place = { name: string, areas: { Area }, coverage: number, minSeconds: number }

Grounds.PLACES = {
	["Maplewood Park"] = {
		{
			name = "Maplewood Park paths",
			coverage = 0.22, -- of about 58 open spots
			minSeconds = 15,
			areas = {
				{ x0 = -154, x1 = -146, z0 = -92, z1 = -25, y = 0.35 }, -- the promenade
				{ x0 = -165, x1 = -135, z0 = -123, z1 = -93, y = 0.35 }, -- the plaza and its benches
			},
		},
		{
			name = "Maplewood Park playground",
			coverage = 0.5, -- of about 23 (the equipment fills the rest)
			minSeconds = 10,
			areas = {
				{ x0 = -99.5, x1 = -74.5, z0 = -113.5, z1 = -88.5, y = 0.3 }, -- inside the fence
				{ x0 = -106.5, x1 = -102.5, z0 = -103, z1 = -72, y = 0.35 }, -- the path to the gate
			},
		},
	},
	["Community Center"] = {
		{
			name = "Community Center grounds",
			coverage = 0.13, -- of about 90
			minSeconds = 18,
			areas = {
				{ x0 = 24, x1 = 46, z0 = -156, z1 = -76, y = 0 }, -- the front lawn, round the portico
				{ x0 = 25, x1 = 32, z0 = -131, z1 = -105, y = 0.4 }, -- the forecourt
				{ x0 = 23, x1 = 60, z0 = -184, z1 = -160, y = 0 }, -- the side lawn past the north wing
			},
		},
	},
	-- (Level 11) Sawyer Lumber's yard (Mr. Sawyer): offcuts and scrap along the open yard lane
	-- (paving top y 0.2), not the rack pad behind it, where the lumber racks stand.
	["Sawyer Lumber"] = {
		{
			name = "Sawyer Lumber yard",
			coverage = 0.18, -- of about 155 cells: about 28 pieces
			minSeconds = 30,
			areas = {
				{ x0 = -572, x1 = -417, z0 = -870, z1 = -854, y = 0.2 }, -- the yard lane
			},
		},
	},
} :: { [string]: { Place } }

return Grounds
