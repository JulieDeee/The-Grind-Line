--!strict
-- (Level 14: docs/gameplay/LEVEL_14_PLAN.md, sections 5 and 6) What someone driving a forklift has to do:
-- stop in a marked box, raise or lower the forks, set each pallet down in its place. The training course's
-- stages (Config/Training) and the forklift jobs (Config/Jobs `pallets`) are lists of these.
--
-- The forklift itself, its driving and its pallets are Transportation & Logistics' (ForkliftService). It says
-- what happened (`Event`); this only works out what that finishes, on the server.
--   * Pallets may go down in any order, and one picked up again or put back counts as not placed.
--   * A stop or a move of the forks counts only once everything before it is done.
-- Nothing here fails anyone, and nothing is timed.
--
-- No requires and no Roblox APIs (Lune tests).

local ForkliftTasks = {}

export type Task = {
	say: string, -- what to do: "Put the drums up on the first shelf"
	pallet: string?, -- a pallet, and the place it goes to
	to: string?,
	stop: string?, -- come to rest in this marked box (with `forks`: with the forks at that height)
	forks: string?, -- "Down" or "Shelf1"
}

-- What ForkliftService reports (the fields depend on `kind`): GotIn (`first`), GotOut (the forks come down by
-- themselves, and nothing else says so), Stopped (`box`), Left (`box`), Forks (`height`), PickedUp (`pallet`,
-- `from`), SetDown (`pallet`, `place`, `square`), WentBack (`pallet`), Bumped, Gone.
export type Event = {
	kind: string,
	first: boolean?,
	box: string?,
	height: string?,
	pallet: string?,
	from: string?,
	place: string?,
	square: number?,
}

export type Run = {
	tasks: { Task },
	done: { boolean },
	neat: { [string]: number }, -- how squarely each placed pallet went down, 0 to 1
	height: string, -- where the forks are
	at: string?, -- the marked box it's standing in
}

function ForkliftTasks.new(tasks: { Task }): Run
	return { tasks = tasks, done = table.create(#tasks, false), neat = {}, height = "Down", at = nil }
end

-- The first task that isn't done, or nil.
function ForkliftTasks.next(run: Run): number?
	for i in run.tasks do
		if not run.done[i] then
			return i
		end
	end
	return nil
end

function ForkliftTasks.finished(run: Run): boolean
	return ForkliftTasks.next(run) == nil
end

function ForkliftTasks.count(run: Run): number
	local n = 0
	for i in run.tasks do
		n += if run.done[i] then 1 else 0
	end
	return n
end

-- Stops and forks, one after another from the first that isn't done.
local function settle(run: Run): boolean
	local changed = false
	while true do
		local i = ForkliftTasks.next(run)
		local task = if i then run.tasks[i] else nil
		if not i or not task or task.pallet then
			return changed
		end
		local there = task.stop == nil or run.at == task.stop
		local height = task.forks == nil or run.height == task.forks
		if not (there and height) then
			return changed
		end
		run.done[i] = true
		run.at = nil -- (the next marked box is another stop, never this one again)
		changed = true
	end
end

-- What just happened. True if a task was done, or undone.
function ForkliftTasks.hear(run: Run, event: Event): boolean
	local kind = event.kind
	local changed = false
	if kind == "Stopped" then
		run.at = event.box
	elseif kind == "Left" then
		run.at = nil
	elseif kind == "Forks" and event.height then
		run.height = event.height
	elseif kind == "GotOut" then
		run.height = "Down"
	elseif event.pallet and (kind == "PickedUp" or kind == "WentBack" or kind == "SetDown") then
		run.at = nil -- (it has moved since it last stopped in a box)
		for i, task in run.tasks do
			if task.pallet == event.pallet then
				local placed = kind == "SetDown" and event.place == task.to
				changed = changed or run.done[i] ~= placed
				run.done[i] = placed
				local square = event.square
				run.neat[task.pallet :: string] = if placed
					then (if type(square) == "number" and square == square
						then math.clamp(square, 0, 1)
						else 1)
					else nil
			end
		end
	end
	return settle(run) or changed
end

-- What the markers show next: a pallet and its place, or a marked box. Nil: none (only the forks to move,
-- or all done).
function ForkliftTasks.aim(run: Run): { pallet: string?, to: string }?
	local i = ForkliftTasks.next(run)
	local task = if i then run.tasks[i] else nil
	if task and task.pallet and task.to then
		return { pallet = task.pallet, to = task.to }
	elseif task and task.stop then
		return { to = task.stop }
	end
	return nil
end

-- Where each pallet may be set down.
function ForkliftTasks.accepts(run: Run): { [string]: string }
	local out = {}
	for _, task in run.tasks do
		if task.pallet and task.to then
			out[task.pallet] = task.to
		end
	end
	return out
end

-- How well a job's pallets went down, for its rating and tip: 0.9 at worst, so it's never below a good job;
-- a tip from about halfway square, and full marks at NEAT or better.
ForkliftTasks.LOWEST = 0.9
ForkliftTasks.NEAT = 0.9
function ForkliftTasks.quality(neat: { [string]: number }): number
	local n, sum = 0, 0
	for _, square in neat do
		n += 1
		sum += square
	end
	if n == 0 then
		return 1
	end
	return ForkliftTasks.LOWEST + (1 - ForkliftTasks.LOWEST) * math.min(1, sum / n / ForkliftTasks.NEAT)
end

return ForkliftTasks
