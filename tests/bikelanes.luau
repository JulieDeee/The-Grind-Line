-- (Levels 16, 18 and 19; docs/gameplay/BIKE_LANES_AND_RESTAURANT_ROW_JOBS.md, Julie, 2026-12-31: "approve the bike
-- lanes and the jobs") Three more bike lanes to paint, two of them washed first. The approved figures, the lanes on the
-- map and nothing past them, what the callers say, and each one played on the game's own server code. Run by
-- tests/run.luau.
return function(given)
	local test, eq = given.test, given.eq
	local fs = require("@lune/fs")
	local Items = require("../src/shared/Config/Items")
	local Jobs = require("../src/shared/Config/Jobs")
	local Levels = require("../src/shared/Config/Levels")
	local MessageTexts = require("../src/shared/Config/MessageTexts")
	local NPCs = require("../src/shared/Config/NPCs")
	local PaintedGround = require("../src/shared/Config/PaintedGround")
	local WorkBarriers = require("../src/shared/Config/WorkBarriers")
	local WorkArea = require("../src/shared/Util/WorkArea")
	local WorkZone = require("../src/shared/Util/WorkZone")
	local Dialogue = require("../src/shared/Util/Dialogue")

	-- `road`: the road's side of the lane, and where the lane ends there (the kerb is on the other side)
	local LANES = {
		MarketBikeLanePainting = {
			level = 16,
			npc = "Bennett",
			street = "Market Street",
			s = 105,
			pay = 220,
			xp = 165,
			kinds = "Stain Paint",
			tools = "PressureWasher GreenRoller",
			long = 140,
			signs = 2,
		},
		NorthAvenueBikeLanePainting = {
			level = 18,
			npc = "Bennett",
			street = "North Avenue",
			s = 120,
			pay = 250,
			xp = 170,
			kinds = "Paint",
			tools = "GreenRoller",
			long = 250,
			signs = 3,
		},
		BoulevardBikeLanePainting = {
			level = 19,
			npc = "Tran",
			street = "Westbridge Boulevard",
			s = 195,
			pay = 405,
			xp = 280,
			kinds = "Stain Paint Paint",
			tools = "PressureWasher GreenRoller WhiteRoller",
			long = 214,
			signs = 3,
		},
	}
	local function r5(x: number): number
		return math.floor(x / 5 + 0.5) * 5
	end

	test(
		"Three more bike lanes: the approved figures, washed before they're painted, and who calls",
		function()
			local green = Jobs.GatewayBikeLanePainting.steps
			for id, want in LANES do
				local job, npc = Jobs[id], NPCs[want.npc]
				eq(job.unlockLevel, want.level, `{id}: its level`)
				local on = if want.level == 16 then Levels.LEVEL_16 else false
				eq(job.pending, if on then nil else true, `{id}: waits for its level's switch`)
				eq(job.pay == want.pay and job.xp == want.xp, true, `{id}: ${job.pay} and {job.xp} XP`)
				eq(job.estimatedSeconds, want.s, `{id}: its time`)
				eq(job.pay, r5(125 * want.s / 60), `{id}: the framework's pay`)
				eq(job.skills.PropertyMaintenance, r5(50 * want.s / 60), `{id}: and its skill`)
				eq(job.skills.CustomerService, 10, `{id}: Customer Service`)
				eq(job.minSeconds <= 0.45 * want.s, true, `{id}: the shortest time`)
				eq(
					job.like == "FencePainting" and job.lasting == false,
					true,
					`{id}: painting, nothing left behind`
				)
				eq(job.place, `{want.street}, Westbridge`, `{id}: where it is`)
				local kinds, tools = {}, {}
				for s, step in job.steps do
					table.insert(kinds, step.kind)
					table.insert(tools, step.tool)
					eq(
						step.surface == "Painted" and step.from == nil,
						true,
						`{id} step {s}: on the lane itself`
					)
					if step.kind == "Stain" then
						local wash = Jobs.PressureWashing.steps[1]
						eq(
							step.reach == wash.reach and step.pace == wash.pace,
							true,
							`{id}: the washer's own rate`
						)
					else
						local like = if step.tool == "GreenRoller" then green[1] else green[2]
						eq(
							step.reach == like.reach
								and step.pace == like.pace
								and step.cellSize == like.cellSize,
							true,
							`{id} step {s}: rolled as Level 14's`
						)
					end
				end
				eq(table.concat(kinds, " "), want.kinds, `{id}: its steps`)
				eq(table.concat(tools, " "), want.tools, `{id}: and what they're done with`)
				-- Shopping names a job under its tools once it can ring, not before
				local slots = {}
				for slot in Items.forJob(id) do
					table.insert(slots, slot)
				end
				table.sort(slots)
				local both = if want.kinds:find("Stain") then "Paintbrush,PressureWasher" else "Paintbrush"
				eq(table.concat(slots, ","), if on then both else "", `{id}: in Shopping`)
				eq(MessageTexts.FAMILY[id], "BikeLane", `{id}: Level 14's thank-yous`)
				eq(
					table.find(npc.jobs, id) ~= nil and #npc.needs[id] >= 1,
					true,
					`{id}: {npc.displayName} calls`
				)
				for done = 0, 12, 3 do
					for pick = 1, 3 do
						local said = Dialogue.lineFor(
							npc,
							id,
							{ jobsDone = done, lastJob = id },
							Jobs,
							function(n)
								return math.min(pick, n)
							end
						)
						eq(#said <= 230, true, `{id}: {#said} letters`)
					end
				end
				for other, others in NPCs do
					if type(others) == "table" and others.jobs and other ~= want.npc then
						eq(table.find(others.jobs, id), nil, `{id}: nobody else's`)
					end
				end
			end
			-- a lane with a line is said to have one, and a lane that's washed is said to be
			for id, want in LANES do
				local line = NPCs[want.npc].needs[id][1]:lower()
				eq(
					line:find("wash", 1, true) ~= nil,
					want.kinds:find("Stain") ~= nil,
					`{id}: "wash" only if it is`
				)
				eq(
					line:find("white line", 1, true) ~= nil,
					want.tools:find("White") ~= nil,
					`{id}: "white line" only if there is one`
				)
				eq(line:find("green", 1, true) ~= nil, true, `{id}: green`)
			end
		end
	)

	test(
		"Three more bike lanes: only the lane closes, its marks and cones are in it, and it's clear of the crossings",
		function()
			-- (tools/westbridge-build) the roads these lanes are the edge of
			local square = fs.readFile("tools/westbridge-build/BridgeSquarePlan.luau")
			eq(square:find("asphalt = { -1051, -1029 }", 1, true) ~= nil, true, "Market Street's asphalt")
			local crossX = tonumber(square:match('{ "MarketSquare", %d+, (%d+),')) :: number
			eq(
				WorkBarriers.BY_JOB.MarketBikeLanePainting.boxes[1].x0 >= crossX,
				true,
				"east of the MarketSquare crossing"
			)
			local grounds = {}
			for id, want in LANES do
				local place, area = PaintedGround.BY_JOB[id], WorkBarriers.forJob(id) :: any
				local b = area.boxes[1]
				eq(grounds[place.ground], nil, `{id}: a work area of its own`)
				grounds[place.ground] = true
				eq(#area.boxes == 1 and WorkArea.boxOk(b), true, `{id}: one sound box`)
				local w, d = b.x1 - b.x0, b.z1 - b.z0
				eq(math.min(w, d), 4, `{id}: the lane's own width, and none of the road`)
				eq(math.max(w, d), want.long, `{id}: {want.long} long`)
				eq(area.title, "WET PAINT", `{id}: its signs`)
				eq(
					1 + #(area.moreSigns or {}),
					want.signs,
					`{id}: a sign at each end, and in the middle of a long one`
				)
				eq(#place.coats, #Jobs[id].steps, `{id}: a coat a step`)
				-- the marks: 3 in from the ends, in the lane
				local along = if w > d then "x" else "z"
				for s, coat in place.coats do
					local spots = PaintedGround.spots(coat, Jobs[id].steps[s].cellSize)
					eq(#spots > 0, true, `{id} coat {s}: marks`)
					for k, at in spots do
						local x, z = at[1], at[2]
						local inside = x > b.x0 and x < b.x1 and z > b.z0 and z < b.z1
						local ends = if along == "x"
							then x > b.x0 + 3 and x < b.x1 - 3
							else z > b.z0 + 3 and z < b.z1 - 3
						eq(inside and ends, true, `{id} coat {s}, mark {k}: in the lane, 3 in from its ends`)
					end
				end
				-- the grime lies over the worn paint, on the same ground
				if want.kinds:find("Stain") then
					local grime, paint = place.coats[1], place.coats[2]
					eq(grime.top > paint.top, true, `{id}: the grime is on top`)
					local g, p = (grime.areas :: any)[1], (paint.areas :: any)[1]
					eq(`{g.x0} {g.x1} {g.z0} {g.z1}`, `{p.x0} {p.x1} {p.z0} {p.z1}`, `{id}: over all of it`)
				end
				-- the cones, 1.2 across, and the signs' posts stay in the box
				local cones = WorkZone.layout(area.boxes, WorkArea.MARKERS_IN, nil, area.edges)
				eq(#cones > 0, true, `{id}: cones`)
				for _, c in cones do
					eq(WorkArea.contains(area.boxes, c.x, b.y, c.z, 0), true, `{id}: a cone in the lane`)
					local road = if along == "x"
						then (if area.edges.wall == "S" then c.z - b.z0 else b.z1 - c.z)
						else (if area.edges.wall == "W" then b.x1 - c.x else c.x - b.x0)
					eq(road >= 0.6 - 1e-6, true, `{id}: {road} from the road`)
				end
				local signs = { { side = area.sign } }
				for _, more in area.moreSigns or {} do
					table.insert(signs, more)
				end
				for _, one in signs do
					local sign =
						WorkZone.sign(area.boxes, WorkArea.MARKERS_IN, one.side, one.along, area.edges) :: any
					eq(
						WorkArea.contains(area.boxes, sign.at.x, b.y, sign.at.z, 0),
						true,
						`{id}: its {one.side} sign in the lane`
					)
				end
			end
			-- and never over another job's closed ground
			for id in LANES do
				local a = WorkBarriers.BY_JOB[id].boxes[1]
				for other, area in WorkBarriers.BY_JOB do
					for _, b in if other == id then {} else area.boxes do
						eq(
							a.x0 < b.x1 and b.x0 < a.x1 and a.z0 < b.z1 and b.z0 < a.z1,
							false,
							`{id} and {other} apart`
						)
					end
				end
			end
		end
	)

	test("Three more bike lanes on the real server: washed, painted, and paid", function()
		for id, want in LANES do
			local world = require("./server-sandbox").new({ real = { "JobService" } })
			local JobService = world.service("JobService")
			local data = world.require("src/Server/Data/Template")
			data.TotalXP, data.Bank = 200000, 0
			local p, other = world.join(data), world.join(data)
			local site = JobService.siteFor(want.npc, id, p)
			eq(site ~= nil and JobService.isFree(site, p), true, `{id}: a place to work`)
			eq(JobService.reserve(p, site), true, `{id}: theirs`)
			eq(JobService.isFree(site, other), false, `{id}: nobody else's meanwhile`)
			JobService.begin(p, { id = "b", npcId = want.npc, jobId = id, siteId = site })
			local job, def = JobService.getJob(p), Jobs[id]
			local at = world.last("JobUpdate").target
			world.moveTo(p, at.X, 3.2, at.Z)
			world.advance(1)
			eq(job.phase, "Working", `{id}: at work`)
			eq(#job.steps, #def.steps, `{id}: every step laid out`)
			local order = {}
			for s, step in def.steps do
				local range = job.steps[s]
				local spots = PaintedGround.spots(PaintedGround.BY_JOB[id].coats[s], step.cellSize)
				eq(range.last - range.first + 1, #spots, `{id} step {s}: all its marks`)
				if s > 1 then
					-- not before the step before it is done
					local early = job.spots[range.first]
					world.moveTo(p, early.X, 3.2, early.Z)
					world.advance(0.5)
					eq(job.cleared[range.first], nil, `{id} step {s}: not yet`)
				end
				local turns = 0
				while job.step == s and turns < 600 do
					turns += 1
					local first
					for i = range.first, range.last do
						if not job.cleared[i] then
							first = i
							break
						end
					end
					if not first then
						break
					end
					local spot = job.spots[first]
					world.moveTo(p, spot.X, 3.2, spot.Z)
					local list = {}
					for i = range.first, range.last do
						if not job.cleared[i] and (job.spots[i] - spot).Magnitude < 3 then
							table.insert(list, i)
						end
					end
					world.advance(#list / step.maxPerSecond + 0.5)
					world.send(p, "JobAction", list)
					world.advance(0.2)
				end
				table.insert(order, step.kind)
				eq(job.step > s or JobService.getJob(p) == nil, true, `{id} step {s}: done`)
			end
			eq(table.concat(order, " "), want.kinds, `{id}: in order`)
			world.advance(def.estimatedSeconds)
			eq(JobService.getJob(p), nil, `{id}: finished`)
			eq(world.data[p].Bank >= want.pay, true, `{id}: paid`)
			eq(JobService.isFree(site, other), true, `{id}: free again`)
		end
	end)
end
