--!strict
-- (Level 11) The jobs whose work area closes while it's worked (Julie, 2026-12-21: "if the player
-- is driving a bike or vehicle the yellow dots should stop them right before the sign gets put up.
-- they cant go any farther"): the work that's on ground vehicles also use, such as the dock aprons,
-- Junction's rear lane and truck court, the Travel Center's diesel lanes and truck parking, and the
-- Spa's pay lanes and vacuum bays.
--
-- While the job is worked, a ridden bike or a driven vehicle stops at the area's edge and people on
-- foot walk through (WorkBarrierService, T&L's). Traffic cones, caution tape and a sign stand
-- WorkArea.MARKERS_IN (3 studs) inside it (WorkZoneService). The area opens again whenever the job
-- ends: finished, quit, timed out or cancelled, or the worker leaving the game.
--
-- Each box is the job's own work area grown 3 studs (`grow`), so the tape lies along the work's
-- edge. A side that would reach a road, a public walk, a gate zone or a bike drop point stays at the
-- work's edge instead (T&L checks every box against them). Boxes are square to the world, at least 2
-- studs each way; `y` is the ground there.
--   behind: ground whose only way out is through the area (a truck well behind its court). It stays
--     open, and whoever is on it as the area closes may drive out through.
--   sign: the side the sign stands on, where vehicles come from (N: -Z, S: +Z, E: +X, W: -X;
--     the south side if not given).
--
-- No requires and no Roblox APIs (Lune tests).

local WorkBarriers = {}

export type Box = { x0: number, x1: number, z0: number, z1: number, y: number }
export type Area = { boxes: { Box }, behind: { Box }?, sign: ("N" | "S" | "E" | "W")? }

-- How far a work area grows into its barrier box: WorkArea.MARKERS_IN, so the tape (that far in)
-- is on the work's edge (a Lune test keeps the two the same).
WorkBarriers.GROW = 3

-- A work area's barrier box: the area { x0, x1, z0, z1, y } grown GROW studs on the sides named in
-- `sides` ("NSEW" for all four; a side left out stays at the work's edge).
function WorkBarriers.grow(a: Box, sides: string): Box
	local g = WorkBarriers.GROW
	local function on(side: string): number
		return if string.find(sides, side, 1, true) then g else 0
	end
	return { x0 = a.x0 - on("W"), x1 = a.x1 + on("E"), z0 = a.z0 - on("N"), z1 = a.z1 + on("S"), y = a.y }
end

-- The 14 jobs (the last of Level 11) join this list as they're built, once T&L has checked their
-- boxes against the roads, walks, gates and bike drop points.
WorkBarriers.BY_JOB = {} :: { [string]: Area }

function WorkBarriers.forJob(jobId: string): Area?
	return WorkBarriers.BY_JOB[jobId]
end

return WorkBarriers
