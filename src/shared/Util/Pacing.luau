--!strict
-- The pacing model (Milestone 7.1, docs/gameplay/MILESTONE_7_PLAN.md): a fresh player's first
-- minutes, job by job, from the real job pay, XP and times, to check the milestone's success
-- measure: something new to own or unlocked about every 10 minutes. It also shows that lifestyle
-- purchases never change career progress.
--
-- The model, kept simple and stated so it can be argued with:
--   * a job's customer is picked evenly from the job types open at the player's level, so each job
--     earns the average pay and XP of those types and takes their average `estimatedSeconds`, plus
--     `overheadSeconds` (the next call, answering, getting there, the reward card);
--   * no tips, no Running Club and no faster work from Pro tools (pay and XP never depend on tools);
--   * purchases follow a policy:
--       None:           tools only, each as soon as it's affordable;
--       Balanced:       tools as soon as affordable; then at most one lifestyle piece a job, if what's
--                       left still covers half the next tool open (how a player who wants both buys);
--       LifestyleFirst: every affordable lifestyle piece before any tool.
--     Lifestyle pieces are bought one per group (a furniture spot, wall decoration places, ...).
--
-- Pure Luau with no requires: the configs come in as arguments, so Lune can test it.

export type Job = { id: string, pay: number, xp: number, unlockLevel: number, estimatedSeconds: number }
export type Unlock = { key: string, level: number, name: string }
export type Buy = {
	id: string,
	name: string,
	price: number,
	level: number,
	kind: "Tool" | "Lifestyle",
	group: string?, -- lifestyle: bought up to `limits[group]` (default 1) of a group
	grant: number?, -- given at this level instead of bought
}
export type Policy = "None" | "Balanced" | "LifestyleFirst"
export type Options = {
	xpToNext: { number },
	jobs: { Job },
	overheadSeconds: number,
	unlocks: { Unlock },
	buys: { Buy },
	limits: { [string]: number }?,
	policy: Policy,
	seconds: number,
}
export type EventKind = "Level" | "Unlock" | "Bought" | "Given"
export type Event = { t: number, kind: EventKind, what: string, level: number }
export type Result = {
	events: { Event },
	levelAt: { [number]: number }, -- level -> seconds when reached
	cash: number,
	jobs: number,
	owned: { [string]: boolean },
}

local Pacing = {}

local function sortedBuys(buys: { Buy }, kind: string): { Buy }
	local list = {}
	for _, b in buys do
		if b.kind == kind and not b.grant then
			table.insert(list, b)
		end
	end
	table.sort(list, function(a, c)
		if a.level ~= c.level then
			return a.level < c.level
		elseif a.price ~= c.price then
			return a.price < c.price
		end
		return a.id < c.id
	end)
	return list
end

function Pacing.run(o: Options): Result
	local maxLevel = #o.xpToNext + 1
	local need = {} -- total XP to reach level n
	local total = 0
	need[1] = 0
	for i, step in o.xpToNext do
		total += step
		need[i + 1] = total
	end
	local tools = sortedBuys(o.buys, "Tool")
	local lifestyle = sortedBuys(o.buys, "Lifestyle")
	local limits = o.limits or {}

	local t, level, xp, cash, jobs = 0, 1, 0, 0, 0
	local events: { Event } = {}
	local levelAt: { [number]: number } = { [1] = 0 }
	local owned: { [string]: boolean } = {}
	local groupCount: { [string]: number } = {}

	local function emit(kind: EventKind, what: string)
		table.insert(events, { t = t, kind = kind, what = what, level = level })
	end

	local function opened(lv: number)
		for _, u in o.unlocks do
			if u.level == lv then
				emit("Unlock", u.name)
			end
		end
		for _, b in o.buys do
			if b.grant == lv and not owned[b.id] then
				owned[b.id] = true
				emit("Given", b.name)
			end
		end
	end
	opened(1)

	local function nextTool(): Buy?
		for _, b in tools do
			if not owned[b.id] and b.level <= level then
				return b
			end
		end
		return nil
	end

	local function buyTools()
		while true do
			local b = nextTool()
			if not b or cash < b.price then
				return
			end
			cash -= b.price
			owned[b.id] = true
			emit("Bought", b.name)
		end
	end

	local function lifestyleCandidate(): Buy?
		for _, b in lifestyle do
			local g = b.group or b.id
			if not owned[b.id] and b.level <= level and (groupCount[g] or 0) < (limits[g] or 1) then
				return b
			end
		end
		return nil
	end

	local function buyLifestyle(maxCount: number, reserve: () -> number)
		local n = 0
		while n < maxCount do
			local b = lifestyleCandidate()
			if not b or cash - b.price < reserve() then
				return
			end
			cash -= b.price
			owned[b.id] = true
			local g = b.group or b.id
			groupCount[g] = (groupCount[g] or 0) + 1
			emit("Bought", b.name)
			n += 1
		end
	end

	while t < o.seconds do
		local open = {}
		for _, j in o.jobs do
			if j.unlockLevel <= level then
				table.insert(open, j)
			end
		end
		if #open == 0 then
			break
		end
		local pay, gain, secs = 0, 0, 0
		for _, j in open do
			pay += j.pay
			gain += j.xp
			secs += j.estimatedSeconds
		end
		t += secs / #open + o.overheadSeconds
		if t > o.seconds then
			break
		end
		cash += pay / #open
		xp += gain / #open
		jobs += 1
		while level < maxLevel and xp >= need[level + 1] do
			level += 1
			levelAt[level] = t
			emit("Level", `Level {level}`)
			opened(level)
		end
		if o.policy == "None" then
			buyTools()
		elseif o.policy == "Balanced" then
			buyTools()
			buyLifestyle(1, function()
				local tool = nextTool()
				return if tool then tool.price / 2 else 0
			end)
		else
			buyLifestyle(math.huge, function()
				return 0
			end)
			buyTools()
		end
	end
	return { events = events, levelAt = levelAt, cash = cash, jobs = jobs, owned = owned }
end

-- The longest stretch with nothing new (an unlock, a purchase or a gift), from the start to `untilT`.
-- Returns its length in seconds and when it started.
function Pacing.longestGap(events: { Event }, untilT: number): (number, number)
	local last, longest, from = 0, 0, 0
	for _, e in events do
		if e.kind ~= "Level" and e.t <= untilT then
			if e.t - last > longest then
				longest, from = e.t - last, last
			end
			last = e.t
		end
	end
	if untilT - last > longest then
		longest, from = untilT - last, last
	end
	return longest, from
end

-- "12:30"
function Pacing.clock(seconds: number): string
	local s = math.floor(seconds + 0.5)
	return string.format("%d:%02d", s // 60, s % 60)
end

return Pacing
