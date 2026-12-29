-- "3 of 10 windows" and "6 pieces left" on the job card and the slim bar, in place of a percentage
-- (Department 12; Julie, 2026-12-28; docs/gameplay/WINDOW_AND_SWEEP_ROUTES.md). The server counts them
-- (JobService); here is what the player reads, on the real HudController. Run by tests/run.luau.

local roblox = require("@lune/roblox")

local HudLayout = require("../src/shared/Util/HudLayout")
local Grid = require("../src/shared/Util/Grid")
local JobBar = require("../src/shared/Util/JobBar")
local Jobs = require("../src/shared/Config/Jobs")
local Quality = require("../src/shared/Config/Quality")
local jobHud = require("./jobhud")

local E = roblox.Enum

-- The card's line is Builder Sans Medium: its letter widths, " " to "~", and the dot, in thousandths of the
-- text's size as Studio draws it (BuilderSans-Medium.otf, on the same scale as tests/run.luau's Bold).
-- stylua: ignore
local MEDIUM = string.split("218 202 343 579 467 707 570 196 285 285 344 417 198 277 198 336 509 320 473 475 486 474 488 431 501 488 222 222 417 417 417 433 746 543 523 559 566 456 456 567 586 216 398 508 450 726 587 613 501 613 520 463 439 555 560 738 507 506 456 291 336 291 374 334 206 453 488 437 491 467 315 490 491 196 201 413 196 722 491 480 488 491 325 391 310 483 444 623 413 444 379 363 228 363 482 198", " ")
local function medium(text: string, size: number): number
	local wide = 0
	for _, code in utf8.codes(text) do
		wide += tonumber(MEDIUM[if code == 183 then #MEDIUM else code - 31]) :: number
	end
	return wide / 1000 * size
end

return function(T: { [string]: any })
	local test, eq, measure = T.test, T.eq, T.measure

	-- every step that can be counted, once a name: its job, its number, and the most it can count
	local steps = {}
	do
		local seen = {}
		local ids = {}
		for id, def in Jobs :: any do
			if type(def) == "table" and type(def.steps) == "table" then
				table.insert(ids, id)
			end
		end
		table.sort(ids)
		for _, id in ids do
			for i, step in (Jobs :: any)[id].steps do
				local windows = step.surface == "Window"
				if (windows or step.kind == "Trash" or step.kind == "Dust") and not seen[step.label] then
					seen[step.label] = true
					table.insert(steps, {
						job = id,
						at = i,
						of = #(Jobs :: any)[id].steps,
						step = step,
						count = if windows then { windows = 20, done = 17 } else { left = 10 },
					})
				end
			end
		end
	end

	local function bar(o: { [string]: any }): (any, any)
		local count, brief = JobBar.counted(o.count, o.moveOn ~= nil)
		local words = JobBar.work({
			label = o.step.label,
			kind = o.step.kind,
			cleared = o.cleared or 86,
			needed = o.needed or 100,
			moveOn = o.moveOn,
			at = o.stop,
			count = count,
			brief = brief,
		} :: any)
		return JobBar.lay(words, measure, HudLayout.BAR_WIDEST), words
	end

	test("job counts: what the server counts, in words", function()
		local function says(count: any): string
			local whole, brief = JobBar.counted(count)
			return `{whole} / {brief}`
		end
		eq(says({ windows = 10, done = 3 }), "3 of 10 windows / 3 of 10")
		eq(says({ windows = 10, done = 0 }), "0 of 10 windows / 0 of 10")
		eq(says({ windows = 10, done = 12 }), "10 of 10 windows / 10 of 10")
		eq(says({ windows = 1, done = 0 }), "0 of 1 window / 0 of 1")
		eq(says({ left = 6 }), "6 pieces left / 6 left")
		eq(says({ left = 1 }), "1 piece left / 1 left")
		-- nothing counted, or nothing that makes sense: the percentage
		for _, count in
			{ false, "3", 3, {}, { left = 0 }, { windows = 0, done = 0 }, { windows = 4 }, { left = "6" } } :: { any }
		do
			eq(says(count or nil), "nil / nil")
		end
	end)

	test("job counts: on the slim bar, every step's fits with its name, and nothing touches", function()
		eq(#steps > 40, true, `{#steps} steps`)
		local alone = {}
		for _, o in steps do
			local label = o.step.label
			for _, moveOn in { false, "Next step  ›", "Finish job  ✓" } :: { any } do
				o.moveOn = moveOn or nil
				-- windows say the percentage once the button shows; the last pieces stay counted
				local whole, brief = JobBar.counted(o.count)
				if moveOn and o.count.windows then
					whole, brief = "86%", nil
				end
				local laid = bar(o)
				eq(laid.width <= HudLayout.BAR_WIDEST, true, `{label}: {laid.width} wide`)
				eq(laid.said == whole or laid.said == brief, true, `{label}: {laid.said}`)
				eq(
					laid.count.width >= measure(laid.said, JobBar.TEXT, false),
					true,
					`{label}: the count is whole`
				)
				eq(laid.button ~= nil, moveOn ~= false, `{label}: its button`)
				local x = 0
				for _, part in { laid.name or false, laid.count, laid.button or false } :: { any } do
					if part then
						eq(part.x >= x + 5, true, `{label}: its parts are apart`)
						x = part.x + part.width
					end
				end
				eq(x < laid.width, true, `{label}: inside the bar`)
				if not laid.name then
					eq(laid.said, whole, `{label}: alone, the count says what it counts`)
					alone[label] = moveOn or "working"
				end
			end
			o.moveOn = nil
		end
		for label, when in alone do
			eq(when ~= "working", true, `{label}: named while working`)
		end
		-- the everyday ones, said in full
		local function reads(label: string, count: any, moveOn: string?): string
			local kind = if count.windows then "Grime" else "Dust"
			local laid = bar({ step = { label = label, kind = kind }, count = count, moveOn = moveOn })
			return `{if laid.name then laid.name.text else "-"} | {laid.said}`
		end
		eq(reads("Wash the windows", { windows = 10, done = 3 }), "Wash the windows | 3 of 10 windows")
		eq(reads("Squeegee them dry", { windows = 10, done = 3 }), "Squeegee them dry | 3 of 10 windows")
		eq(reads("Sweep the floor", { left = 6 }), "Sweep the floor | 6 pieces left")
		eq(reads("Sweep the floor", { left = 6 }, "Next step  ›"), "Sweep the floor | 6 pieces left")
		eq(reads("Wash the windows", { windows = 10, done = 9 }, "Next step  ›"), "Wash the windows | 86%")
		eq(
			reads("Squeegee them dry", { windows = 10, done = 4 }, "Finish job  ✓"),
			"Squeegee them dry | 86%"
		)
	end)

	-- (Julie, 2026-12-29: "C, both numbers")
	test("job counts: the windows on the card's second line, on one line for every window step", function()
		eq(JobBar.clean({ windows = 10, done = 4 }), "4 of 10 windows clean")
		eq(JobBar.clean({ windows = 1, done = 0 }), "0 of 1 window clean")
		eq(JobBar.clean({ left = 6 }), nil, "pieces are on the first line")
		eq(JobBar.clean(nil), nil)
		local windows = 0
		for id, def in Jobs :: any do
			if type(def) == "table" and type(def.steps) == "table" then
				for _, each in def.steps do
					if each.surface == "Window" then
						windows += 1
						local line =
							`{JobBar.clean({ windows = 90, done = 88 })}  ·  {each.hint or "100% earns a bigger tip"}`
						eq(medium(line, 12) <= (HudLayout.CARD - 28) * 0.9, true, `{id}: {line}`)
					end
				end
			end
		end
		eq(windows > 50, true, `{windows} window steps`)
	end)

	-- QA, version 158: "Finish job" beside "4 of 10 windows". The button goes by the patches cleaned (85% of
	-- them, rounded up), so what's beside it does too.
	test("job counts: with the button to move on, windows say the percentage it goes by", function()
		for needed = 2, 400 do
			local least = Grid.needed(needed, Quality.MINIMUM)
			for cleared = 0, needed do
				local says = JobBar.percent(cleared, needed)
				local at = tonumber(string.match(says, "^(%d+)%%$")) :: number
				eq(
					at >= 85,
					cleared >= least,
					`{cleared} of {needed}: {says} with the button, never before it`
				)
				eq(
					at == 100,
					cleared == needed,
					`{cleared} of {needed}: {says}, 100% only when it's all done`
				)
			end
		end
		eq(JobBar.percent(0, 0), "0%")
		-- one patch missed on six windows of ten, 48 patches each: the button's there
		local step = { label = "Squeegee them dry", kind = "Squeegee" }
		local o = { step = step, count = { windows = 10, done = 4 }, cleared = 474, needed = 480 } :: any
		eq(bar(o).said, "4 of 10 windows", "without the button it counts windows")
		o.moveOn = "Finish job  ✓"
		eq(bar(o).said, "98%")
		o.cleared = 479
		eq(bar(o).said, "99%", "one patch left")
		-- a sweep's pieces are what its button counts: they can't disagree
		eq(
			bar({
				step = { label = "Sweep the floor", kind = "Dust" },
				count = { left = 6 },
				moveOn = "Next step  ›",
			}).said,
			"6 pieces left"
		)
	end)

	test("job counts: the bar doesn't breathe as they count, and a percentage is as before", function()
		local step = { label = "Wash the windows", kind = "Grime" }
		local wide = bar({ step = step, count = { windows = 10, done = 1 } }).width
		for done = 0, 9 do
			eq(bar({ step = step, count = { windows = 10, done = done } }).width, wide, `{done} of 10`)
		end
		for _, o in steps do
			local laid, words = bar({ step = o.step })
			eq(words.count, "86%", o.step.label)
			eq(words.brief, nil)
			eq(laid.said, "86%", o.step.label)
		end
		-- what's counted another way still is
		local walk = JobBar.work({
			label = "Walk",
			kind = "Stop",
			cleared = 1,
			needed = 5,
			count = "6 pieces left",
			brief = "6 left",
		} :: any)
		eq(`{walk.count} {walk.brief}`, "1/5 nil", "a walk's stops")
		-- (Level 15) a whole property's bar says which stop it is first
		local laid = bar({ step = step, count = { windows = 10, done = 3 }, stop = "Stop 2 of 3" })
		eq(`{(laid.name :: any).text} | {laid.said}`, "Stop 2 of 3: Wash the windows | 3 of 10")
	end)

	for _, touch in { true, false } do
		test(
			`job counts: on the card {if touch then "of a phone" else "of a computer"}, from the server's words to the player's`,
			function()
				local hud = jobHud({
					screen = { width = 750, height = 344 },
					touch = touch,
					measure = function(text: string, size: number, heavy: boolean, font: string): number
						return if font == "BuilderSansMedium"
							then medium(text, size)
							else measure(text, size, heavy)
					end,
					config = function(folder: string, name: string): any
						return require(`../src/shared/{folder}/{name}`)
					end,
				})
				local wash
				for _, o in steps do
					if o.step.label == "Wash the windows" and o.of > 1 then
						wash = o
					end
				end
				local function update(count: any, step: number?)
					hud.fire("JobUpdate", {
						callId = "one",
						npcId = "henderson",
						jobId = wash.job,
						address = "Lakeside Rentals",
						target = roblox.Vector3.new(0, 0, 0),
						phase = "Working",
						step = step or wash.at,
						clearedCount = 40,
						needed = 100,
						minimum = 85,
						count = count,
					})
				end
				local function status(): any
					local card = hud.find("JobTracker") or hud.find("Kind").Parent.Parent
					for _, d in card:GetChildren() do
						if
							d:IsA("TextLabel")
							and d.Name ~= "Title"
							and d.Name ~= "Hint"
							and d.LayoutOrder == 3
						then
							return d
						end
					end
					return nil
				end
				local function onBar(words: string)
					if touch then -- (a computer keeps the whole card: no bar to read)
						eq(hud.find("Count").Text, words, "and the bar")
					end
				end
				local head = `Step {wash.at} of {wash.of}  ·  Wash the windows  ·  `
				update({ windows = 10, done = 3 })
				eq(status().Text, `{head}3 of 10 windows`, "with the job")
				onBar("3 of 10 windows")
				hud.fire("JobProgress", wash.at, 52, 100, {}, 85, { windows = 10, done = 4 })
				eq(status().Text, `{head}4 of 10 windows`, "with each progress")
				onBar("4 of 10 windows")
				eq(
					math.round(hud.find("Done").Size.X.Scale * 100),
					if touch then 52 else 0,
					"the bar under it fills by what's washed, as before"
				)
				hud.fire("JobProgress", wash.at, 84, 100, {}, 85, { windows = 10, done = 8 })
				eq(status().Text, `{head}8 of 10 windows`, "a patch short of moving on")
				eq(hud.find("MoveOn").Visible, false, "no button yet")
				-- the card's second line: on a phone the tip's hint is there from the start
				local TIP = "100% earns a bigger tip"
				eq(hud.find("Hint").Text, if touch then TIP else "", "no windows on it before the button")
				hud.fire("JobProgress", wash.at, 88, 100, {}, 85, { windows = 10, done = 4 })
				eq(hud.find("MoveOn").Visible, true, "ready to move on")
				eq(status().Text, `{head}88%`, "the card says what the button goes by")
				eq(hud.find("Hint").Text, `4 of 10 windows clean  ·  {TIP}`, "and the windows under it")
				onBar("88%")
				-- from the first patch to the last: windows until the button, then the percentage, and the bar
				-- never says another thing than the card
				for cleared = 1, 479 do
					local done = cleared // 60 -- (whole windows come late: a patch missed on most)
					hud.fire("JobProgress", wash.at, cleared, 480, {}, 408, { windows = 10, done = done })
					local ready = hud.find("MoveOn").Visible
					eq(ready, cleared >= 408, `{cleared} of 480: the button`)
					local says = if ready then `{cleared * 100 // 480}%` else `{done} of 10 windows`
					eq(status().Text, `{head}{says}`, `{cleared} of 480`)
					eq(
						hud.find("Hint").Text,
						if ready then `{done} of 10 windows clean  ·  {TIP}` elseif touch then TIP else "",
						`{cleared} of 480: the second line`
					)
					onBar(says)
				end
				-- the last pieces of a sweep stay counted beside it, on both
				hud.fire("JobProgress", wash.at, 94, 100, {}, 85, { left = 6 })
				eq(hud.find("MoveOn").Visible, true, "a sweep's button")
				eq(hud.find("Hint").Text, TIP, "a sweep's second line is as before")
				eq(status().Text, `{head}6 pieces left`)
				if touch then -- (said shorter where the button leaves no room)
					local said = hud.find("Count").Text
					eq(said == "6 pieces left" or said == "6 left", true, said)
				end
				hud.fire("JobProgress", wash.at, 91, 100, {}, 85, { left = 6 })
				eq(status().Text, `{head}6 pieces left`)
				-- a server that doesn't count, or has nothing to: the percentage
				hud.fire("JobProgress", wash.at, 60, 100, {}, 85)
				eq(status().Text, `{head}60%`)
				onBar("60%")
				update(nil)
				eq(status().Text, `{head}40%`)
				-- every other step: its count on one line with its name, said shorter where the whole has no room
				local LINE = (HudLayout.CARD - 28) * 0.9
				for _, o in steps do
					hud.fire("JobUpdate", {
						callId = o.job,
						npcId = "henderson",
						jobId = o.job,
						address = "Lakeside Rentals",
						target = roblox.Vector3.new(0, 0, 0),
						phase = "Working",
						step = o.at,
						clearedCount = 40,
						needed = 100,
						minimum = 85,
						count = o.count,
					})
					local whole, brief = JobBar.counted(o.count)
					local words =
						`{if o.of > 1 then `Step {o.at} of {o.of}  ·  ` else ""}{o.step.label}  ·  `
					local fits = medium(words .. whole, 13) <= LINE
					eq(status().Text, words .. (if fits then whole else brief), o.step.label)
				end
				-- longer words take another line and the card grows: Quit is always the row under them
				local line = status()
				eq(line.TextWrapped and line.AutomaticSize == E.AutomaticSize.Y, true, "it wraps")
				local quit = nil :: any
				for _, d in line.Parent:GetDescendants() do
					if d:IsA("TextButton") and d.Name == "Quit" then
						quit = d
					end
				end
				eq(
					quit.Parent.Parent == line.Parent and quit.Parent.LayoutOrder > line.LayoutOrder,
					true,
					"Quit's row is under it"
				)
				eq(line.Parent:FindFirstChildOfClass("UIListLayout") ~= nil, true, "one under the other")
			end
		)
	end
end
