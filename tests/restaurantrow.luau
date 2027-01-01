-- (Levels 18 and 19, off; docs/gameplay/BIKE_LANES_AND_RESTAURANT_ROW_JOBS.md, Julie, 2026-12-31: "approve the bike lanes
-- and the jobs", and the callers' lines, 2027-01-01) Restaurant Row's eleven jobs, its two deliveries and its four
-- owners: the approved figures and words, the places against World's own builder and Interior Design's plan, and each of
-- the eleven played to its end on the game's own server code, in the building as World builds it (tests/built-map).
-- Run by tests/run.luau.
return function(given)
	local test, eq = given.test, given.eq
	local fs = require("@lune/fs")
	local luau = require("@lune/luau")
	local roblox = require("@lune/roblox")
	local BuiltMap = require("./built-map")
	local Calls = require("../src/shared/Config/Calls")
	local Deliveries = require("../src/shared/Config/Deliveries")
	local Floors = require("../src/shared/Config/Floors")
	local Grounds = require("../src/shared/Config/Grounds")
	local Groceries = require("../src/shared/Config/Groceries")
	local Items = require("../src/shared/Config/Items")
	local Jobs = require("../src/shared/Config/Jobs")
	local Leaves = require("../src/shared/Config/Leaves")
	local Levels = require("../src/shared/Config/Levels")
	local MessageTexts = require("../src/shared/Config/MessageTexts")
	local NPCs = require("../src/shared/Config/NPCs")
	local Windows = require("../src/shared/Config/Windows")
	local WorkBarriers = require("../src/shared/Config/WorkBarriers")
	local Dialogue = require("../src/shared/Util/Dialogue")
	local V, CF = roblox.Vector3, roblox.CFrame

	-- the approved list (section 2 of the jobs' page): level, name, who calls, seconds, pay, XP; then the steps
	local ELEVEN = {
		RowWindows = { 18, "Row Windows", "Nakamura", 120, 250, 185, "Grime Squeegee", "Windows" },
		CoffeeTerrace = { 18, "Coffee Shop Terrace", "Sterling", 90, 190, 150, "Wipe Trash", "Terrace" },
		BakeryTerrace = { 18, "Bakery Terrace", "Nakamura", 105, 220, 165, "Wipe Trash", "Terrace" },
		PiazzaTerrace = { 18, "Piazza Terrace", "Romano", 105, 220, 165, "Wipe Trash", "Terrace" },
		GrillTerrace = { 18, "Grill Terrace", "Marshall", 105, 220, 165, "Wipe Trash", "Terrace" },
		RowFrontWalk = { 19, "Row Front Walk", "Sterling", 105, 220, 165, "Dust Trash", "Sweeping" },
		RowBackYards = { 19, "Row Back Yards", "Marshall", 120, 250, 185, "Trash Stain", "Outside" },
		CoffeeInside = { 19, "Coffee Shop Cleaning", "Sterling", 90, 190, 150, "Dust Wipe", "Dining" },
		BakeryInside = { 19, "Bakery Cleaning", "Nakamura", 75, 155, 130, "Dust Wipe", "Dining" },
		PiazzaInside = { 19, "Piazza Cleaning", "Romano", 120, 250, 185, "Dust Wipe", "Dining" },
		GrillInside = { 19, "Grill Cleaning", "Marshall", 120, 250, 185, "Dust Wipe", "Dining" },
	} :: { [string]: { any } }
	local OWNERS = {
		Sterling = { "Ms. Sterling", "Fountain Coffee", "130487845825718" },
		Nakamura = { "Ms. Nakamura", "Buttercup Bakery", "113267745946902" },
		Romano = { "Mr. Romano", "Piazza Kitchen", "92908787407937" },
		Marshall = { "Mr. Marshall", "WB Grill", "135083003886629" },
	}
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end
	local function main(job): number
		local sum = 0
		for skill, amount in job.skills do
			sum += if skill == "CustomerService" then 0 else amount
		end
		return sum
	end

	test(
		"Restaurant Row's eleven jobs and two deliveries: the approved figures, by the framework, and switched off",
		function()
			local count = 0
			for id, want in ELEVEN do
				count += 1
				local job = Jobs[id]
				local level, name, npc, s, pay, xp = table.unpack(want)
				eq(
					`{job.unlockLevel} {job.displayName} {job.estimatedSeconds} {job.pay} {job.xp}`,
					`{level} {name} {s} {pay} {xp}`,
					`{id}: as Julie approved it`
				)
				eq(job.pay, r5(125 * s / 60), `{id}: its pay is the framework's`)
				eq(job.xp, r5(70 * (s + 25) / 60 * 1.1), `{id}: its XP too, with two steps`)
				eq(
					main(job) == r5(50 * s / 60) and job.skills.CustomerService == 10,
					true,
					`{id}: its skills for its time`
				)
				eq(job.minSeconds <= 0.45 * s, true, `{id}: its minimum is well under it`)
				eq(job.pending, true, `{id}: switched off`)
				eq(job.led, true, `{id}: the guide leads through it`)
				eq(table.find(NPCs[npc].jobs, id) ~= nil, true, `{id}: {npc} calls`)
				local kinds = {}
				for _, step in job.steps do
					table.insert(kinds, step.kind)
				end
				eq(table.concat(kinds, " "), want[7], `{id}: in the order its owner asks for it`)
				eq((MessageTexts :: any).FAMILY[id], want[8], `{id}: how its owner says thank you`)
			end
			eq(count, 11, "eleven")
			for id, want in
				{
					RestaurantRowRound = { "Ortiz", 75, 155, 140, 65 },
					MealsOut = { "Romano", 90, 190, 160, 75 },
				} :: { [string]: { any } }
			do
				local job, route = Jobs[id], Deliveries.byId[id]
				local size = route.sizes[1]
				eq(job.unlockLevel == 18 and job.pending == true, true, `{id}: Level 18, switched off`)
				eq(route.caller, want[1], `{id}: who calls`)
				eq(table.find(NPCs[want[1]].jobs, id) ~= nil, true, `{id}: and it's among their jobs`)
				eq(
					`{size.estimatedSeconds} {size.pay} {size.xp} {size.skills.Logistics}`,
					`{want[2]} {want[3]} {want[4]} {want[5]}`,
					`{id}`
				)
				eq(size.pay, r5(125 * want[2] / 60), `{id}: its pay is the framework's`)
				eq(size.xp, r5(70 * (want[2] + 25) / 60 * 1.2), `{id}: its XP, as the other rounds`)
				eq(size.packages, #route.drops, `{id}: a package for each door`)
				eq(Groceries.ORDERS[id] ~= nil, true, `{id}: a counter to collect it at`)
			end
			-- nobody hears of any of it: no call, nothing in the lists of a tool's jobs, no owner in Contacts
			eq(Levels.MAX_LEVEL < 18, true, "Level 18 isn't open")
			for _, item in Items.LIST do
				for _, jobId in item.jobs or {} do
					eq(ELEVEN[jobId], nil, `{item.id}: doesn't name {jobId} yet`)
				end
			end
		end
	)

	test(
		"Restaurant Row's owners: who they are, their approved words, one introduction for all four",
		function()
			local page = fs.readFile("docs/gameplay/CALLERS_LINES_FOR_JULIE_2026-12-31.md")
			local function said(line: string): string
				return `"{line:gsub(" {need}", ""):gsub("{work}", "(the job)"):gsub("{last}", "(last time)")}"`
			end
			for id, want in OWNERS do
				local npc = NPCs[id] :: any
				eq(`{npc.displayName}, {npc.address}`, `{want[1]}, {want[2]}`, `{id}`)
				eq(npc.portrait, `rbxassetid://{want[3]}`, `{id}: their portrait`)
				eq(npc.levelRequired, 18, `{id}: from Level 18`)
				-- the greetings' row: every line of ours is in it, and it has no other
				local row = page:match(`| %*%*{want[1]:gsub("%.", "%%.")},%*%*[^\n]*`) or ""
				local lines = 0
				for _, tier in { "first", "returning", "regular" } do
					for _, line in npc.lines[tier] do
						lines += 1
						eq(row:find(said(line), 1, true) ~= nil, true, `{id} {tier}: word for word: {line}`)
					end
				end
				eq(select(2, row:gsub('"', "")) / 2, lines, `{id}: all of them`)
				for _, jobId in npc.jobs do
					if ELEVEN[jobId] then
						local need = npc.needs[jobId]
						eq(#need, 1, `{jobId}: one line`)
						eq(
							page:find(
								`| {ELEVEN[jobId][1]} | {want[1]} | {ELEVEN[jobId][2]} | "{need[1]}" |`,
								1,
								true
							) ~= nil,
							true,
							`{jobId}: word for word`
						)
					end
				end
				-- and they're said whole, with the job and the last one named
				for _, jobId in npc.jobs do
					for _, lastJob in npc.jobs do
						for done = 0, 3 do
							for k = 1, 2 do
								local text = Dialogue.lineFor(
									npc,
									jobId,
									{ jobsDone = done, lastJob = lastJob },
									Jobs :: any,
									function(n)
										return math.min(k, n)
									end
								)
								eq(
									text:find("[{}]") == nil
										and text:find(npc.needs[jobId][1], 1, true) ~= nil,
									true,
									`{id}: {text}`
								)
							end
						end
					end
				end
			end
			-- the three that wait for Julie's yes, as Julie's page has them
			local waiting = fs.readFile("docs/gameplay/RESTAURANT_ROW_FOR_JULIE_2027-01-01.md")
			for _, text in { NPCs.Ortiz.needs.RestaurantRowRound[1], NPCs.Romano.needs.MealsOut[1] } do
				eq(waiting:find(`| "{text}" |`, 1, true) ~= nil, true, `on Julie's page: {text}`)
			end
			for _, entry in MessageTexts.WESTBRIDGE_INTROS do
				if table.find(entry.about, "Sterling") then
					eq(waiting:find(`| "{entry.text}" |`, 1, true) ~= nil, true, "Ms. Moretti's message too")
				end
			end
			-- the thank-yous: two new families, word for word, and older ones for the rest
			for family, jobsOf in { Terrace = "The four terraces", Dining = "The four insides" } do
				local row = page:match(`| {jobsOf} |[^\n]*`) or ""
				for _, tier in { "great", "good" } do
					for _, line in (MessageTexts.THANKS :: any)[family][tier] do
						eq(row:find(`"{line}"`, 1, true) ~= nil, true, `{family} {tier}: {line}`)
					end
				end
			end
			-- Westbridge's customers call once they're introduced: all four in one message, from Ms. Moretti
			local by = {}
			for _, entry in MessageTexts.WESTBRIDGE_INTROS do
				for _, id in entry.about do
					by[id] = entry
				end
			end
			for id in OWNERS do
				eq(by[id] ~= nil and by[id] == by.Sterling, true, `{id} is introduced with the others`)
				eq(by[id].text:find(OWNERS[id][1], 1, true) ~= nil, true, `{id}: by name`)
			end
		end
	)

	-- World's builder, run outside Roblox, and Interior Design's plan: the four places' pieces as boxes, by the names
	-- docs/gameplay/RESTAURANT_ROW_NAMES.md asks for. (Once World's builder has the insides, they take this one's place.)
	local function plan(): { any }
		local source = fs.readFile("tools/westbridge-plan/restaurant-row-interiors.luau")
		local cut = source:find("local function hit(a, b)", 1, true)
		return luau.load(source:sub(1, (cut :: number) - 1) .. "\nreturn PLACES\n", { injectGlobals = true })()
	end
	local PLAN = {}
	for _, place in plan() do
		PLAN[place.key] = place
	end
	local GUESTS = {
		coffee = { F1 = "Table", F2 = "Table", F3 = "Table", F4 = "Counter", F13 = "Chair", F15 = "Chair" },
		bakery = { B1 = "Display", B2 = "Display", B6 = "Counter", B8 = "Counter" },
		trattoria = { P12 = "Counter", bar = "Counter" },
		grill = { G2 = "Table", G4 = "Table", G5 = "Table", G6 = "Bar", G12 = "Counter" },
	}
	local FLOOR = 0.8
	local function furnish(model, place)
		local own, names = PLAN[place.key], GUESTS[place.key]
		local function group(name, parent)
			local m = roblox.Instance.new("Model")
			m.Name, m.Parent = name, parent
			return m
		end
		local inside = group("Inside", model)
		local guests = group("Guests", inside)
		local function box(parent, name, r, y0, y1, solid)
			local part = roblox.Instance.new("Part")
			part.Name = "Body"
			part.Size = V.new(r[3] - r[1], y1 - y0, r[4] - r[2])
			part.CFrame = CF.new((r[1] + r[3]) / 2, (y0 + y1) / 2, (r[2] + r[4]) / 2)
			part.CanCollide = solid
			part.Parent = group(name, parent)
		end
		for _, wall in own.walls do
			box(inside, "Wall", wall, FLOOR, 12, true)
		end
		for _, piece in own.pieces do
			local r, high = piece.r, piece.high or 3
			if piece.kind == "flat" and high < 5 and r[2] < -883 then
				box(inside, "On", r, 4.4, 5.4, false) -- the till, the espresso machine, the pastry case
			elseif piece.kind == "solid" or piece.kind == "table" then
				local name = names[piece.id]
					or (if piece.name:find("pizza bar", 1, true) then names.bar else nil)
				box(if name then guests else inside, name or "Piece", r, FLOOR, FLOOR + high, true)
				if name == "Display" then
					-- the cakes and loaves: all but the 2.5 by the front door (x 90)
					local goods = if r[3] < 90
						then { r[1], r[2], r[3] - 2.5, r[4] }
						else { r[1] + 2.5, r[2], r[3], r[4] }
					box(inside, "On", goods, FLOOR + high, FLOOR + high + 1.5, false)
				end
			elseif
				piece.kind == "chairs" and (piece.seats or piece.set == "h1") and piece.id ~= ""
				or piece.set == "h1" and piece.kind == "chairs"
			then
				-- stools: along the longer side of their place, or four a side at the grill's high tables
				local rows = if piece.set == "h1" then { -903.1, -898.4 } else { (r[2] + r[4]) / 2 }
				local n = if piece.set == "h1" then 4 else piece.seats
				for k = 1, n do
					local along = (k - 0.5) / n
					for _, z in rows do
						local x = r[1] + (r[3] - r[1]) * along
						if r[4] - r[2] > r[3] - r[1] then
							x, z = (r[1] + r[3]) / 2, r[2] + (r[4] - r[2]) * along
						end
						box(guests, "Stool", { x - 0.72, z - 0.72, x + 0.72, z + 0.72 }, FLOOR, 3.9, false)
					end
				end
			elseif piece.kind == "chairs" then
				-- a café table's four; the trattoria's two, on the room's side
				local x, z = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2
				for _, at in
					if place.key == "coffee"
						then { { x, z - 2 }, { x + 2, z }, { x, z + 2 }, { x - 2, z } }
						else { { x - 1, z }, { x + 1, z } }
				do
					box(
						guests,
						"Chair",
						{ at[1] - 0.72, at[2] - 0.8, at[1] + 0.72, at[2] + 0.8 },
						FLOOR,
						2.6,
						false
					)
				end
			end
		end
	end
	local map, builder
	local function row()
		if not map then
			map, builder = BuiltMap.restaurantRow(furnish)
		end
		return map, builder
	end

	test("Restaurant Row's places: where World's builder and Interior Design's plan put them", function()
		local _, RR = row()
		local owners = {}
		for _, npc in OWNERS do
			owners[npc[2]] = true
		end
		local model = {
			coffee = "CoffeeTerrace",
			bakery = "BakeryTerrace",
			trattoria = "PiazzaTerrace",
			grill = "GrillTerrace",
		}
		local insideOf = {
			coffee = "CoffeeInside",
			bakery = "BakeryInside",
			trattoria = "PiazzaInside",
			grill = "GrillInside",
		}
		for _, place in RR.PLACES do
			eq(owners[place.name], true, `{place.name}: an owner's address`)
			-- the terrace: its floor, its tables, its litter between them
			local id = model[place.key]
			local floor, segs = Floors.BY_JOB[id], RR.TERRACES[place.key].segs
			eq(floor.outdoors, true, `{id}: out of doors, so the guide goes straight there`)
			eq(#floor.areas, #segs, `{id}: each side of the door`)
			for i, seg in segs do
				local a = floor.areas[i]
				eq(
					`{a.x0} {a.x1} {a.z0} {a.z1}`,
					`{seg[1]} {seg[2]} -926 -911.5`,
					`{id}: where the tables stand`
				)
			end
			for _, litter in Grounds.BY_JOB[`{id}Litter`] do
				eq(litter.name, floor.ground, `{id}: its litter is on the same ground`)
				for _, a in litter.areas do
					local on = false
					for _, seg in segs do
						on = on or a.x0 >= seg[1] and a.x1 <= seg[2] and a.z0 >= -926 and a.z1 <= -911.5
					end
					eq(on, true, `{id}: litter on the terrace (x {a.x0} to {a.x1})`)
				end
			end
			-- the inside: only the guests' floor, never under a counter or behind one
			local own, swept = PLAN[place.key], Floors.BY_JOB[insideOf[place.key]]
			local area = 0
			for _, a in swept.areas do
				area += (a.x1 - a.x0) * (a.z1 - a.z0)
				eq(
					a.x0 >= own.box[1] and a.x1 <= own.box[3] and a.z0 >= own.box[2] and a.z1 <= own.box[4],
					true,
					`{insideOf[place.key]}: inside its walls`
				)
				for _, room in own.rooms do
					if room[1] ~= "guest" and room[2] ~= "behind the counter" then
						local r = room[3]
						eq(
							a.x0 < r[3] and r[1] < a.x1 and a.z0 < r[4] and r[2] < a.z1,
							false,
							`{insideOf[place.key]}: not in {room[2]}`
						)
					end
				end
				for _, piece in own.pieces do
					local r = piece.r
					if piece.kind == "solid" then
						-- (half a stud of a mark either way is the broom's own)
						local dx = math.min(a.x1, r[3]) - math.max(a.x0, r[1])
						local dz = math.min(a.z1, r[4]) - math.max(a.z0, r[2])
						eq(dx <= 0.6 or dz <= 0.6, true, `{insideOf[place.key]}: clear of {piece.name}`)
					end
				end
			end
			eq(area > 200 and area < 640, true, `{insideOf[place.key]}: about the plan's floor ({area})`)
		end
		-- the windows and the front walk are one piece of ground, and so are the yards' litter and wash
		eq(
			Windows.BY_JOB.RowWindows.ground,
			Floors.BY_JOB.RowFrontWalk.ground,
			"one at a time on the front walk"
		)
		eq(
			Leaves.WASH_BY_JOB.RowBackYardsWash.ground,
			Grounds.BY_JOB.RowBackYards[1].name,
			"one ground behind"
		)
		-- the yards: behind the four, off the lane, and off every bin store
		local yards = {}
		for _, a in Grounds.BY_JOB.RowBackYards[1].areas do
			table.insert(yards, { a.x0, a.z0, a.x1, a.z1 })
		end
		for _, a in Leaves.WASH_BY_JOB.RowBackYardsWash.areas do
			table.insert(yards, { a.x - a.w / 2, a.z - a.d / 2, a.x + a.w / 2, a.z + a.d / 2 })
		end
		local closed = (WorkBarriers.forJob("RowBackYards") :: any).boxes[1]
		eq(closed.z1, RR.LANE.z0 - 1, "the lane stays open, with a stud to spare for the biggest van (T&L)")
		for _, a in yards do
			eq(
				a[1] >= closed.x0 + 0.8
					and a[3] <= closed.x1 - 0.8
					and a[2] >= closed.z0
					and a[4] <= closed.z1 - 0.5,
				true,
				"the work is inside the tape (T&L: 0.8 in at the ends, 0.5 on the lane's side)"
			)
			for _, yard in RR.YARDS do
				local bins = yard.bins
				eq(
					bins == nil or a[1] >= bins[2] or a[3] <= bins[1] or a[2] >= -867.5,
					true,
					"and clear of the bins"
				)
			end
		end
		-- the deliveries' doors: in the clear space behind each back door
		local doors = Deliveries.byId.RestaurantRowRound.drops :: any
		for i, place in RR.PLACES do
			local at, drop = doors[i].at, PLAN[place.key].back.drop
			eq(
				doors[i].name:lower():find(place.name:lower(), 1, true) ~= nil,
				true,
				`door {i}: {place.name}'s`
			)
			eq(
				at[1] > drop[1] and at[1] < drop[3] and at[3] > drop[2] and at[3] < drop[4],
				true,
				`{place.name}: inside the back door`
			)
			eq(place.back[1] < at[1] and at[1] < place.back[2], true, `{place.name}: straight in`)
		end
		-- the closed yards are apart from every other job's
		for other, area in WorkBarriers.BY_JOB do
			for _, b in if other == "RowBackYards" then {} else area.boxes do
				eq(
					closed.x0 < b.x1 and b.x0 < closed.x1 and closed.z0 < b.z1 and b.z0 < closed.z1,
					false,
					`{other} apart`
				)
			end
		end
	end)

	test(
		"Restaurant Row's eleven jobs on the real server, in World's building: each played to the end, and paid",
		function()
			local engine = BuiltMap.engine()
			local world = require("./server-sandbox").new({
				real = { "JobService" },
				engine = engine,
				prepare = function(world)
					BuiltMap.into(world, (row()), engine)
				end,
			})
			local JobService = world.service("JobService")
			local data = world.require("src/Server/Data/Template")
			data.TotalXP, data.Bank = 400000, 0
			local p, other = world.join(data), world.join(data)
			-- how many marks each step has: what a player has to do, so a change to the building or the plan shows here
			local MARKS = {
				RowWindows = { 300, 420 },
				CoffeeTerrace = { 170, 210 },
				BakeryTerrace = { 230, 280 },
				PiazzaTerrace = { 230, 280 },
				GrillTerrace = { 230, 280 },
				RowFrontWalk = { 140, 240 },
				RowBackYards = { 12, 30 },
				CoffeeInside = { 35, 70 },
				BakeryInside = { 18, 40 },
				PiazzaInside = { 45, 90 },
				GrillInside = { 45, 90 },
			}
			for id, want in ELEVEN do
				local npc, def = want[3], Jobs[id]
				local site = JobService.siteFor(npc, id, p)
				eq(site ~= nil and JobService.isFree(site, p), true, `{id}: a place to work`)
				eq(JobService.reserve(p, site), true, `{id}: theirs`)
				eq(
					JobService.isFree(JobService.siteFor(npc, id, other), other),
					false,
					`{id}: nobody else's meanwhile`
				)
				local before = world.data[p].Bank
				JobService.begin(p, { id = id, npcId = npc, jobId = id, siteId = site })
				local job = JobService.getJob(p)
				local sent = world.last("JobUpdate")
				local at = sent.target
				if def.unlockLevel == 19 and want[7] == "Dust Wipe" then
					-- the guide leads to the front door first, and being there is standing on the floor
					local door = sent.entrance
					eq(
						door ~= nil and door.Z < -904 and sent.entranceName == "front door",
						true,
						`{id}: in by the front door`
					)
					world.moveTo(p, door.X, FLOOR + 3, door.Z)
					world.advance(1)
					eq(job.phase, "Travel", `{id}: not there yet`)
					local a = Floors.BY_JOB[id].areas[1]
					at = V.new((a.x0 + a.x1) / 2, FLOOR, (a.z0 + a.z1) / 2)
				else
					eq(sent.entrance, nil, `{id}: out of doors, and no door to go in by`)
				end
				world.moveTo(p, at.X, FLOOR + 3, at.Z)
				world.advance(1)
				eq(job.phase, "Working", `{id}: at work`)
				local first = job.steps[1]
				local marks = first.last - first.first + 1
				eq(
					marks >= MARKS[id][1] and marks <= MARKS[id][2],
					true,
					`{id}: {marks} marks in its first step`
				)
				eq(job.steps[2].last - job.steps[2].first + 1 >= 7, true, `{id}: and its second is work too`)
				for i = job.steps[2].first, if id == "PiazzaInside" then job.steps[2].last else 0 do
					eq(job.spots[i].Z > -899.6, true, "the trattoria's laid tables are left alone")
				end
				for s, step in def.steps do
					local range, turns = job.steps[s], 0
					while JobService.getJob(p) and job.step == s and turns < 900 do
						turns += 1
						local index
						for i = range.first, range.last do
							if not job.cleared[i] then
								index = i
								break
							end
						end
						if not index then
							break
						end
						local spot = job.standAt and job.standAt[index] or job.spots[index]
						world.moveTo(p, spot.X, FLOOR + 3, spot.Z)
						local list = {}
						for i = range.first, range.last do
							local d = V.new(job.spots[i].X - spot.X, 0, job.spots[i].Z - spot.Z).Magnitude
							if not job.cleared[i] and d < step.reach + step.ahead and #list < 20 then
								table.insert(list, i)
							end
						end
						world.advance(#list / step.maxPerSecond + 0.5)
						world.send(p, "JobAction", list)
						world.advance(0.2)
					end
					eq(job.step > s or JobService.getJob(p) == nil, true, `{id} step {s}: done`)
				end
				world.advance(def.estimatedSeconds)
				eq(JobService.getJob(p), nil, `{id}: finished`)
				eq(world.data[p].Bank - before >= def.pay, true, `{id}: paid`)
				eq(JobService.isFree(site, other), true, `{id}: free again`)
			end

			-- and its two deliveries, door by door: the produce, then the linens collected on the way; the four dinners
			for id, want in
				{
					RestaurantRowRound = {
						npc = "Ortiz",
						stops = 5,
						first = "Brightwater Linen",
						last = "door",
					},
					MealsOut = { npc = "Romano", stops = 4, last = "door" },
				} :: { [string]: { [string]: any } }
			do
				eq(Calls.isDelivery(Jobs[id]), true, `{id}: a delivery`)
				local size = Deliveries.byId[id].sizes[1]
				local site = JobService.siteFor(want.npc, id, p)
				eq(site ~= nil, true, `{id}: a counter to collect it at`)
				local before = world.data[p].Bank
				JobService.begin(
					p,
					{ id = id, npcId = want.npc, jobId = id, siteId = site, packages = size.packages }
				)
				local job = JobService.getJob(p)
				local at = world.last("JobUpdate").target
				world.moveTo(p, at.X, at.Y + 3, at.Z)
				world.advance(1)
				eq(job.phase, "Working", `{id}: collected`)
				eq(#job.spots, want.stops, `{id}: its stops`)
				local names = {}
				for k = 1, #job.spots do
					local spot = job.spots[k]
					table.insert(names, job.placeAt[k])
					world.moveTo(p, spot.X, spot.Y + 3, spot.Z)
					world.advance((job.legMin[k] or 0) + 1)
					world.send(p, "JobAction", { k })
					world.advance(0.5)
				end
				if want.first then
					eq(names[1]:find(want.first, 1, true) ~= nil, true, `{id}: {names[1]} first`)
				end
				eq(names[#names]:find(want.last, 1, true) ~= nil, true, `{id}: {names[#names]} last`)
				world.advance(2)
				eq(JobService.getJob(p), nil, `{id}: finished`)
				eq(world.data[p].Bank - before >= size.pay, true, `{id}: paid {world.data[p].Bank - before}`)
			end
		end
	)
end
