--!strict
-- What a customer says when they call (Config/NPCs `lines` and `needs`). Pure Luau, tested
-- with Lune.
--
-- Which kind of line depends on the player's history with that customer:
--   "first"     no finished job for them yet (they're introducing themselves),
--   "returning" 1 or 2 finished jobs,
--   "regular"   REGULAR_AFTER or more.
-- Lines that mention {last} need a last job; without one, only the others are used.

local Dialogue = {}

Dialogue.REGULAR_AFTER = 3 -- finished jobs for a customer before they talk like a regular

export type Tier = "first" | "returning" | "regular"
export type History = { jobsDone: number, lastJob: string? }
type Customer = {
	lines: { first: { string }, returning: { string }, regular: { string } },
	needs: { [string]: { string } },
}
type JobWords = { work: string, done: string, unsaid: boolean? }

function Dialogue.tierFor(jobsDone: number): Tier
	if jobsDone <= 0 then
		return "first"
	elseif jobsDone < Dialogue.REGULAR_AFTER then
		return "returning"
	end
	return "regular"
end

-- Capital letter at the start and after each sentence's end (a filled-in {last} can start one).
local function capitalize(text: string): string
	text = text:gsub("^%l", string.upper)
	text = text:gsub("([%.!%?]%s+)(%l)", function(gap, letter)
		return gap .. letter:upper()
	end)
	return text
end

-- The line a customer says, offering `jobId`. `pick(n)` returns a whole number from 1 to n.
-- `words` gives each job's {work} and {done} words. `instead`: what they need this time, in place of
-- the job's own lines (a detail over two lots). `greeting`: in place of all their own lines (a customer who knows
-- the player's company, Config/Companies).
function Dialogue.lineFor(
	customer: Customer,
	jobId: string,
	history: History,
	words: { [string]: JobWords },
	pick: (n: number) -> number,
	instead: string?,
	greeting: string?
): string
	local tier = Dialogue.tierFor(history.jobsDone)
	local last = history.lastJob and words[history.lastJob]
	if last and last.unsaid then
		last = nil -- (Level 16) they don't bring this one up (Config/Jobs)
	end
	local options = {}
	for _, line in customer.lines[tier] do
		if last or not line:find("{last}", 1, true) then
			table.insert(options, line)
		end
	end
	if #options == 0 then
		options = { "{need}" }
	end
	local template = greeting or options[pick(#options)]

	local needs = customer.needs[jobId]
	local need = instead or if needs and #needs > 0 then needs[pick(#needs)] else "Could you help me out?"
	local job = words[jobId]
	local filled = template
		:gsub("{need}", function()
			return need
		end)
		:gsub("{work}", function()
			return if job then job.work else "work"
		end)
		:gsub("{last}", function()
			return if last then last.done else "it"
		end)
	return capitalize(filled)
end

return Dialogue
