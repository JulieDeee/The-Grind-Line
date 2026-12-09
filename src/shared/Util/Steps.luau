--!strict
-- Keeping track of a job's steps (Config/Jobs). All the spots of a job are in one list; each
-- step owns a run of it (first..last) and needs `needed` of those cleared.
-- Pure Luau (no Roblox APIs) so it can be tested with Lune. Used by the server and every client.

local Steps = {}

-- `needed`: spots to clear before the step moves on by itself (all of them). `minimum`: spots to
-- clear before the player may move on (Next step / Finish job). The same for mandatory steps.
export type Range = { first: number, last: number, needed: number, minimum: number? }

-- The step being worked on: the first one that still needs spots cleared.
-- One past the last step when every step is done.
function Steps.current(ranges: { Range }, counts: { number }): number
	for s, range in ranges do
		if (counts[s] or 0) < range.needed then
			return s
		end
	end
	return #ranges + 1
end

-- True once enough of a step is done that the player may move on.
function Steps.canMoveOn(range: Range, count: number): boolean
	return count >= (range.minimum or range.needed)
end

-- Which step a spot belongs to (nil if it's not in any).
function Steps.of(ranges: { Range }, index: number): number?
	for s, range in ranges do
		if index >= range.first and index <= range.last then
			return s
		end
	end
	return nil
end

-- The spot in step `to` that sits where spot `index` of step `from` is (for steps that share
-- spots: the flower that was planted at this spot, the spot to water it from).
function Steps.matching(ranges: { Range }, index: number, from: number, to: number): number?
	local a, b = ranges[from], ranges[to]
	if not a or not b then
		return nil
	end
	local other = b.first + (index - a.first)
	return if other >= b.first and other <= b.last then other else nil
end

return Steps
