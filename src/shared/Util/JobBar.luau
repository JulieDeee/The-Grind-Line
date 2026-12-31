--!strict
-- The slim job bar (HudController): on a touch screen the job card folds to one line at the top.
-- (Julie, 2026-12-25: "we need to do something about the active assignment pop up. it blocks your view
-- on the phone when doing your job, riding your bike its annoying"; the bar: "Yes, build it".)
--   riding            📍 Junction Freight & Parcel
--   working           Sweep the store  64%          with a thin green line along the bottom
--   ready to move on  Sweep the store  87%  [Next step]
--   windows, the last Wash the windows  3 of 10 windows      (Julie, 2026-12-28; the server counts them)
--   few pieces        Sweep the store  6 pieces left  [Next step]
--   windows, ready    Wash the windows  88%  [Next step]     (the button goes by the glass, not whole windows)
--   a delivery        📍 16 Oak Ln  Tip 2:14
-- The whole card shows at a new job or step, and when the bar is tapped. Computers keep the card.
-- Here: what the bar says, what fits, and where each part goes, in the HUD's own units (the screen's
-- pixels over its UIScale). Pure Luau, so Lune tests it.

local JobBar = {}

JobBar.NEW = 3 -- seconds the whole card shows at a new job or a new step
JobBar.LOOK = 5 -- and when the bar is tapped (a second tap closes it sooner)
JobBar.SETTLE = 0.5 -- the bar's button takes no tap this soon after it shows: that finger meant the bar

JobBar.TEXT = 20 -- the text's size (on a phone, where the HUD is at 0.72, about 12-point letters)
JobBar.SIZES = { 20, 17 } -- a name is set a little smaller before it's shortened
JobBar.SMALL = { 15 } -- and this small before it's left out (the whole card's line is 13)
JobBar.BUTTON_TEXT = 18
JobBar.PAD = 16 -- at each end
JobBar.GAP = 10 -- between two parts
JobBar.PIN = 20 -- the pin's width
JobBar.BUTTON_PAD = 12 -- in the button, each side of its words
JobBar.BUTTON_EDGE = 6 -- the bar's end after the button

export type Words = {
	pin: boolean?, -- somewhere to go
	forms: { string }, -- what it says, the best first: the first that fits shows
	count: string?, -- "64%", "3/5", "3 of 10 windows"
	brief: string?, -- the count said shorter, for beside a longer name: "3 of 10"
	tip: string?, -- "Tip 2:14"
	late: boolean?, -- the full tip is gone
	line: number?, -- the progress line, 0 to 1 (nil: none)
	button: string?, -- "Next step", "Finish job"
}

export type Work = {
	label: string, -- the step's name, its {dog} filled in
	kind: string?, -- the step's kind (Config/Jobs)
	place: string?, -- where this trip goes
	stop: string?, -- the next stop's own name
	cleared: number,
	needed: number,
	putAway: boolean?, -- boxes put in their places, counted
	orders: boolean?, -- orders loaded into parked cars
	pickup: boolean?, -- the next stop is a counter where more is picked up
	finishing: boolean?, -- all done: the server is closing the job
	moveOn: string?, -- the card's button, when its minimum is reached ("Next step  ›")
	full: number?, -- seconds left for the full tip
	smaller: number?, -- and for the smaller one after it
	at: string?, -- (Level 15) a stop of a whole property: "Stop 2 of 3"
	count: string?, -- what the server counted in place of the percentage (JobBar.counted)
	brief: string?,
}

export type Laid = {
	width: number,
	pin: number?, -- each part's left edge
	name: { x: number, width: number, text: string, size: number }?,
	count: { x: number, width: number }?,
	said: string?, -- the count's words, as they fit
	tip: { x: number, width: number }?,
	button: { x: number, width: number }?,
}

local JOINTS = { ": ", ", ", " and ", " into ", " in ", " to ", " at ", " for ", " with ", " from ", " on " }

local function capital(text: string): string
	return string.upper(string.sub(text, 1, 1)) .. string.sub(text, 2)
end

-- A step's name, then shorter ways to say it: "Pick up the paper in both restrooms", "Pick up the
-- paper". Never fewer than three words ("Fold and stack the chairs" stays whole: "Fold" says nothing),
-- but before a colon ("Restrooms first: pick up all the paper").
function JobBar.shorter(label: string): { string }
	local cuts: { [number]: boolean } = {}
	for _, joint in JOINTS do
		local from = 1
		while true do
			local at, last = string.find(label, joint, from, true)
			if not at then
				break
			end
			cuts[at - 1] = true
			from = last :: number
		end
	end
	local forms = { label }
	for cut = #label - 1, 1, -1 do
		if cuts[cut] then
			local short = string.sub(label, 1, cut)
			local _, spaces = string.gsub(short, " ", "")
			if spaces >= 2 or string.sub(label, cut + 1, cut + 1) == ":" then
				table.insert(forms, short)
			end
		end
	end
	return forms
end

-- "2:14", rounded up like the card's.
local function clock(seconds: number): string
	local s = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

-- The tip's time, and whether the full one is gone. The bar always says which tip it's counting.
function JobBar.tip(full: number, smaller: number): (string, boolean)
	if full > 0 then
		return `Tip {clock(full)}`, false
	elseif smaller > 0 then
		return `Small tip {clock(smaller)}`, true
	end
	return "No tip", true
end

-- (Julie, 2026-12-28) What the server counts in place of the percentage (JobService, with the job and with
-- each progress): { windows = 10, done = 3 } is "3 of 10 windows", { left = 6 } is "6 pieces left". Then the
-- same said shorter. nil: the percentage (JobBar.percent). The bar and the whole card both ask here.
-- (Level 16) { dogs = 5, done = 2 } is "2 of 5 dogs".
-- `ready`: the button to move on shows. It goes by how much of the glass is clean, and a window counts only
-- when all of it is, so "4 of 10 windows" could stand beside "Finish job" (QA, version 158): with the button
-- it's the percentage, and the card says the windows on its second line (JobBar.clean). A sweep's and
-- litter's last pieces are what their button counts too, so "6 pieces left" stays.
function JobBar.counted(count: unknown, ready: boolean?): (string?, string?)
	if type(count) ~= "table" then
		return nil, nil
	end
	local windows, done, left = (count :: any).windows, (count :: any).done, (count :: any).left
	local dogs = (count :: any).dogs
	if type(dogs) == "number" and type(done) == "number" and dogs > 0 then
		local of = `{math.clamp(done, 0, dogs)} of {dogs}`
		return `{of} {if dogs == 1 then "dog" else "dogs"}`, of
	end
	if type(windows) == "number" and type(done) == "number" and windows > 0 then
		if ready then
			return nil, nil
		end
		local of = `{math.clamp(done, 0, windows)} of {windows}`
		return `{of} {if windows == 1 then "window" else "windows"}`, of
	elseif type(left) == "number" and left > 0 then
		return `{left} {if left == 1 then "piece" else "pieces"} left`, `{left} left`
	end
	return nil, nil
end

-- (Julie, 2026-12-29: "C, both numbers") With the button, the card's second line begins with the windows:
-- "4 of 10 windows clean  ·  100% earns a bigger tip", so a whole one missed still shows. nil: not windows.
function JobBar.clean(count: unknown): string?
	local whole = JobBar.counted(count)
	return if whole and type((count :: any).windows) == "number" then `{whole} clean` else nil
end

-- The percentage, rounded down: 100% only when it's all done, and the button's 85% only with the button.
function JobBar.percent(cleared: number, needed: number): string
	return `{if needed > 0 then math.clamp(cleared * 100 // needed, 0, 100) else 0}%`
end

-- The card's button without its arrow or tick: "Next step  ›" is "Next step".
function JobBar.plain(label: string): string
	return string.match(label, "^(.-)%s%s") or label
end

-- On the way to a job. (Level 15) `at`: to a stop of a whole property, "Stop 2 of 3: Yards 4 to 6".
function JobBar.travel(place: string, at: string?): Words
	return { pin = true, forms = if at then { `{at}: {capital(place)}`, at } else { capital(place) } }
end

-- At work, or out on a delivery.
function JobBar.work(w: Work): Words
	if w.finishing then
		return { forms = { "Finishing up…" }, line = 1 }
	end
	local fraction = if w.needed > 0 then math.clamp(w.cleared / w.needed, 0, 1) else 0
	local words: Words = { forms = {}, line = fraction }
	if w.full and w.smaller then
		words.tip, words.late = JobBar.tip(w.full, w.smaller)
	end
	if w.orders then
		local loading = w.cleared % 2 == 1
		local at = w.stop or (if loading then "the car" else "the counter")
		words.forms = { if loading then `Load it into {at}` else `Pick it up at {at}`, capital(at) }
	elseif w.kind == "Drop" and not w.putAway then
		-- a trip: where to, as on the way to a job
		local to = w.place or w.stop
		words.pin = to ~= nil
		words.forms = if to
			then (if w.pickup then { `Pick up at {to}`, capital(to) } else { capital(to) })
			else JobBar.shorter(w.label)
		words.line = if w.needed > 1 then fraction else nil
	else
		words.forms = JobBar.shorter(w.label)
		words.count = if w.putAway
				or w.kind == "Stop"
				or w.kind == "Forklift"
			then `{math.min(w.cleared, w.needed)}/{w.needed}`
			else w.count or JobBar.percent(w.cleared, w.needed)
		words.brief = if words.count == w.count then w.brief else nil
	end
	if w.at then
		-- which stop it is, before each way to say the step; without it where there's no room
		local forms = {}
		for _, form in words.forms do
			table.insert(forms, `{w.at}: {form}`)
		end
		words.forms = table.move(words.forms, 1, #words.forms, #forms + 1, forms)
		words.count, words.brief = words.brief or words.count, nil -- (the stop before the count's last word)
	end
	words.button = if w.moveOn then JobBar.plain(w.moveOn) else nil
	return words
end

-- Digits as wide as a 0, so the bar doesn't breathe as a clock or a percent counts.
local function steady(text: string): string
	return (string.gsub(text, "%d", "0"))
end

-- Where each part goes. `measure` is the width of a text at a size (the button's words are heavier).
-- What's counted and the button always show; the name takes the room that's left, whole if it can be.
-- A place that's still too long loses its last words; a step's name with no room at all is left out.
-- A count that can be said shorter is, where the name only fits beside that.
function JobBar.lay(
	words: Words,
	measure: (text: string, size: number, heavy: boolean) -> number,
	widest: number
): Laid
	local x = JobBar.PAD
	local laid: Laid = { width = 0 }
	if words.pin then
		laid.pin = x
		x += JobBar.PIN + JobBar.GAP / 2
	end
	local counts = { words.count or "" } -- (the best first; "": nothing counted)
	if words.brief then
		table.insert(counts, words.brief)
	end
	local count: number? = nil
	local tip = if words.tip then measure(steady(words.tip), JobBar.TEXT, false) else nil
	local button = if words.button
		then measure(words.button, JobBar.BUTTON_TEXT, true) + 2 * JobBar.BUTTON_PAD
		else nil
	local ending = if button then JobBar.BUTTON_EDGE else JobBar.PAD
	local free = widest - x - ending
	for _, part in { tip or false, button or false } do
		if part then
			free -= JobBar.GAP + (part :: number)
		end
	end
	local room = free
	local function saying(text: string)
		laid.said = if text ~= "" then text else nil
		count = if text ~= "" then measure(steady(text), JobBar.TEXT, false) else nil
		room = free - (if count then JobBar.GAP + count else 0)
	end
	saying(counts[1])

	local name: string?, wide, size = nil, 0, JobBar.TEXT
	local function try(text: string, sizes: { number }): boolean
		for _, at in sizes do
			local width = measure(text, at, false)
			if width <= room then
				name, wide, size = text, width, at
				return true
			end
		end
		return false
	end
	for _, sizes in { JobBar.SIZES, JobBar.SMALL } do
		for _, said in counts do
			for _, text in words.forms do
				if not name then
					saying(said)
					try(text, sizes)
				end
			end
		end
	end
	if not name then
		-- the count alone, whole if it can be
		saying(counts[1])
		if room < 0 then
			saying(counts[#counts])
		end
	end
	if not name and words.pin then
		local text = words.forms[#words.forms]
		while true do
			local shorter = string.match(text, "^(.*)%s+%S+$")
			if not shorter or try(`{shorter}…`, JobBar.SMALL) then
				break
			end
			text = shorter
		end
	end
	if name then
		laid.name = { x = x, width = wide, text = name, size = size }
		x += wide + JobBar.GAP
	end
	local function part(width: number?): { x: number, width: number }?
		if not width then
			return nil
		end
		local at = { x = x, width = width }
		x += width + JobBar.GAP
		return at
	end
	laid.count = part(count)
	laid.tip = part(tip)
	laid.button = part(button)
	laid.width = x - JobBar.GAP + ending
	return laid
end

return JobBar
