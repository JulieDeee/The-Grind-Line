--!strict
-- Laying out job spots on a site part, and the server's checks on clearing them.
-- Pure Luau (no Roblox APIs) so it can be tested with Lune.

local Grid = {}

-- How many columns and rows of cellSize fit on a part of sizeX by sizeZ (at least 1 each).
function Grid.layout(sizeX: number, sizeZ: number, cellSize: number): (number, number)
	return math.max(1, math.floor(sizeX / cellSize + 0.5)), math.max(1, math.floor(sizeZ / cellSize + 0.5))
end

-- The middle of cell (col, row), counted from 1, as an offset from the middle of the part.
function Grid.cellOffset(
	col: number,
	row: number,
	cols: number,
	rows: number,
	sizeX: number,
	sizeZ: number
): (number, number)
	return (col - 0.5) / cols * sizeX - sizeX / 2, (row - 0.5) / rows * sizeZ - sizeZ / 2
end

-- (2026-12-27, QA's tall player) How high the bottom of a player's feet is, from their body's own legs.
-- 3 under its middle is only right for an ordinary body: for the tallest it's a stud over the ground, and
-- a window's lowest marks were under it, so they could never be wiped. `legs` is the Humanoid's HipHeight;
-- the old blocky body (R6) has none and stands on its legs, 3 under its middle.
function Grid.feetY(rootY: number, rootHeight: number, legs: number?): number
	return rootY - (if legs and legs > 0 then legs + rootHeight / 2 else 3)
end

-- Picks round(count * fraction) different numbers from 1..count (at least 1 if count > 0), in order.
function Grid.pick(count: number, fraction: number, random: Random): { number }
	if count <= 0 then
		return {}
	end
	local all = table.create(count)
	for i = 1, count do
		all[i] = i
	end
	if fraction >= 1 then
		return all
	end
	local want = math.clamp(math.floor(count * fraction + 0.5), 1, count)
	for i = 1, want do
		local j = random:NextInteger(i, count)
		all[i], all[j] = all[j], all[i]
	end
	local chosen = table.move(all, 1, want, 1, table.create(want))
	table.sort(chosen)
	return chosen
end

-- Places round something, in a ring (the last beside the first), each open or not: which are part of a
-- stretch of at least `least` open ones in a row. A short one between two blocked ones isn't.
function Grid.stretches(open: { boolean }, least: number): { boolean }
	local count, from = #open, nil
	for i, clear in open do
		if not clear then
			from = i
			break
		end
	end
	if not from then
		return table.create(count, count >= least) -- open all the way round
	end
	local out = table.create(count, false)
	local run = {}
	for n = 1, count do
		local i = (from + n - 1) % count + 1 -- (ends at the blocked one it began after)
		if open[i] then
			table.insert(run, i)
		else
			for _, at in run do
				out[at] = #run >= least
			end
			table.clear(run)
		end
	end
	return out
end

-- How many spots must be cleared to finish (0 when there are none).
function Grid.needed(total: number, threshold: number): number
	if total <= 0 then
		return 0
	end
	return math.clamp(math.ceil(total * threshold - 1e-9), 1, total)
end

-- Grace for the speed check: a burst of this many spots is always allowed.
Grid.BURST = 12

-- True if clearing `count` spots in `elapsed` seconds is humanly possible. `burst`: the grace for
-- this tool (a wider pro tool takes in more at once; Util/Gear), else BURST.
function Grid.fastEnough(count: number, elapsed: number, maxPerSecond: number, burst: number?): boolean
	return count <= math.max(0, elapsed) * maxPerSecond + (burst or Grid.BURST)
end

-- How many more spots the server would take now (the same rule), for the player's own screen. It stays
-- a few inside the rule, because its clock runs a moment ahead of the server's.
local SPARE = 3
function Grid.room(count: number, elapsed: number, maxPerSecond: number, burst: number?): number
	local most = math.max(0, elapsed) * maxPerSecond + (burst or Grid.BURST) - SPARE
	return math.max(0, math.floor(most) - count)
end

return Grid
