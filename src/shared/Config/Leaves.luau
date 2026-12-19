--!strict
-- Leaf blowing (Milestone 3): where the fallen leaves lie and where they get blown to. Data and
-- pure helpers only, so it can be tested with Lune. JobService lays the leaves out.
--
-- At a house the leaves cover the front lawn (the lawn mowing site), and they are blown into two
-- piles near the street edge of the lawn, one each side of the front walk. Shops, the Community
-- Center and the Park have their own areas below: the sidewalk in front of the shop, the
-- forecourt and side walk, the park's main path. Each area lists its piles too.
--
-- Leaves always go to the pile nearest to where they were. When the job is finished each pile is
-- bagged: paper lawn bags are left there for a while.

local Leaves = {}

-- Middle, width (x), depth (z). (Level 11) `y`: the ground's top there, where the ground under
-- the middle isn't it (a tree, a planter or a dining set stands there, or a gap): without it the
-- marker goes on whatever is under the middle (World's Studio check, 2026-12-19).
export type Area = { x: number, z: number, w: number, d: number, y: number? }
export type Place = { areas: { Area }, piles: { { number } }, minSeconds: number } -- piles: { x, z }

-- The shortest a job can take (s), by place: a house lawn has about 200 leaves and takes 30 to 40 s;
-- a shop sidewalk has about 40 to 70 and takes about 20 s (play-tested 2026-12-11). Each place
-- below has its own minimum, about three quarters of a quick job there.
Leaves.HOUSE_MIN_SECONDS = 30

-- How far in from the lawn's street edge the piles go (studs).
Leaves.PILE_INSET = 3

-- Places that aren't houses, by the customer's address (measured from the place).
Leaves.PLACES = {
	-- The sidewalk in front of each shop, from the shop front to just short of the planters.
	["Maple Market"] = {
		areas = { { x = 49, z = -22.5, w = 44, d = 11 } },
		piles = { { 29, -19 }, { 69, -19 } },
		minSeconds = 15,
	},
	["Spoke & Pedal"] = {
		areas = { { x = 100, z = -21, w = 36, d = 8 } },
		piles = { { 84, -19 }, { 116, -19 } },
		minSeconds = 10, -- the shortest sidewalk (36 by 8): players finished well inside 15 s (2026-12-16)
	},
	["Threads"] = {
		areas = { { x = 148, z = -22.5, w = 38, d = 11 } },
		piles = { { 131, -19 }, { 165, -19 } },
		minSeconds = 15,
	},
	["Hartwell Hardware"] = {
		areas = { { x = 198, z = -22.5, w = 38, d = 11 } },
		piles = { { 181, -19 }, { 215, -19 } },
		minSeconds = 15,
	},
	-- The brick forecourt at the front door and the walk down the south side.
	["Community Center"] = {
		areas = { { x = 28, z = -118, w = 10, d = 30 }, { x = 28, z = -86, w = 5, d = 36 } },
		piles = { { 28, -132 }, { 28, -70 } },
		minSeconds = 18,
	},
	-- The main path in from Maple Ave, with a strip of lawn either side.
	["Maplewood Park"] = {
		areas = { { x = -150, z = -62, w = 12, d = 60 } },
		piles = { { -141, -84 }, { -141, -48 } },
		minSeconds = 20,
	},
	-- (Level 11) Westbridge Produce's frontage (Mr. Ortiz): the paved forecourt along the front,
	-- 100 by 12, the piles at its two ends.
	["Westbridge Produce"] = {
		areas = { { x = -502, z = -462, w = 100, d = 12 } },
		piles = { { -549, -459 }, { -455, -459 } },
		minSeconds = 40,
	},
	-- (Level 11) The Westbridge Travel Center's car fuel forecourt (Mr. Dawson's pressure washing):
	-- the west lane and the middle lane between the pump islands, clear of the islands (x 527-530,
	-- 549-552) and of the pickup parked in the east lane.
	["Westbridge Travel Center"] = {
		areas = { { x = 521.5, z = -543, w = 10, d = 26 }, { x = 539.5, z = -543, w = 18, d = 26 } },
		piles = {},
		minSeconds = 60,
	},
} :: { [string]: Place }

-- The two piles on a house's lawn: on its street edge (the side away from the house), a quarter
-- of the way in from each end, so they sit either side of the front walk. The lawn is the box
-- centred at cx, cz, sx wide and sz deep (not turned); the house is at hx, hz.
function Leaves.lawnPiles(
	cx: number,
	cz: number,
	sx: number,
	sz: number,
	hx: number,
	hz: number
): { { number } }
	local inset = Leaves.PILE_INSET
	if math.abs(hz - cz) / sz >= math.abs(hx - cx) / sx then
		local edge = cz - (if hz > cz then 1 else -1) * (sz / 2 - inset)
		return { { cx - sx / 4, edge }, { cx + sx / 4, edge } }
	end
	local edge = cx - (if hx > cx then 1 else -1) * (sx / 2 - inset)
	return { { edge, cz - sz / 4 }, { edge, cz + sz / 4 } }
end

-- Which pile (index) is nearest to x, z.
function Leaves.nearestPile(piles: { { number } }, x: number, z: number): number
	local best, bestDistance = 1, math.huge
	for i, pile in piles do
		local dx, dz = pile[1] - x, pile[2] - z
		local distance = dx * dx + dz * dz
		if distance < bestDistance then
			best, bestDistance = i, distance
		end
	end
	return best
end

return Leaves
