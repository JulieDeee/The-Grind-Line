-- The helper's share, their marks and their way round them (Config/Helper, Util/HelperWork).
local Helper = require("../src/shared/Config/Helper")
local HelperWork = require("../src/shared/Util/HelperWork")
local Porches = require("../src/shared/Config/Porches")

return function(tools: any)
	local test, eq = tools.test, tools.eq

	local function lawn(place: number, x0: number, z0: number, w: number, d: number, into: { any }): { any }
		for z = z0, z0 + d, 2 do
			for x = x0, x0 + w, 2 do
				table.insert(into, { i = #into + 1, x = x, z = z, place = place })
			end
		end
		return into
	end

	test("helper: switched off, apart from Level 15's own switch, and the prices are Julie's", function()
		eq(Helper.OPEN, false)
		eq(Helper.open(), false)
		eq(Helper.SHARE, 3)
		eq(Helper.offer(14, false), nil)
		eq(Helper.offer(15, false), "Robux")
		eq(Helper.offer(16, false), "Robux")
		-- (Julie, 2027-01-01: "only robux") the same offer at every level from 15, and no cash way at all
		for level = 17, 60 do
			eq(Helper.offer(level, false), "Robux", `Level {level}`)
		end
		eq(Helper.offer(15, true), "Have")
		eq(Helper.offer(17, true), "Have")
		eq(Helper.ROBUX, 199)
		local service = require("@lune/fs").readFile("src/server/Services/HelperService.luau")
		for _, cash in { "trySpend", "getCash", "Helper.CASH", '"Hire"' } do
			eq(service:find(cash, 1, true), nil, `{cash}: cash never hires one`)
		end
	end)

	test(
		"helper: does one mark for every two of the player's, a third of any step, and nothing for a player who stands still",
		function()
			for needed = 0, 200 do
				local mine, helped = 0, 0
				eq(HelperWork.owed(needed, 0, 0), 0)
				while mine + helped < needed do
					mine += 1
					local more = HelperWork.owed(needed, mine, helped)
					helped += more
					assert(helped * 2 <= mine, "ahead of the player")
					eq(HelperWork.owed(needed, mine, helped), 0)
				end
				eq(helped, needed // 3)
				eq(mine, needed - needed // 3)
			end
		end
	)

	test("helper: of three yards they mow one, of four one and a part, away from the player", function()
		local three = {}
		for place = 1, 3 do
			lawn(place, place * 60, 0, 30, 20, three)
		end
		-- both by the first home: theirs is the third; both by the third: the first
		for start, theirs in { [60] = 3, [180] = 1 } do
			local set = HelperWork.mine(three, #three, { start, 0 }, { start + 5, 0 })
			for _, m in three do
				eq(set[m.i] == true, m.place == theirs)
			end
		end
		-- the next step: the helper is still at theirs, and stays there
		local after = HelperWork.mine(three, #three, { 130, 0 }, { 190, 0 })
		for _, m in three do
			eq(after[m.i] == true, m.place == 3)
		end
		-- a third yard that's bigger than a third: only the third of the step that's owed
		local wide = {}
		lawn(1, 60, 0, 20, 20, wide)
		lawn(2, 120, 0, 20, 20, wide)
		lawn(3, 180, 0, 60, 20, wide)
		local some, many = HelperWork.mine(wide, #wide, { 60, 0 }, { 65, 0 }), 0
		for _, m in wide do
			if some[m.i] then
				many += 1
				eq(m.place, 3)
			end
		end
		eq(many, #wide // 3)
		local four = {}
		for place = 1, 4 do
			lawn(place, place * 60, 0, 30, 20, four)
		end
		local set = HelperWork.mine(four, #four, { 60, 0 }, { 65, 0 })
		local each = { 0, 0, 0, 0 }
		for _, m in four do
			if set[m.i] then
				each[m.place] += 1
				assert(m.place == 4 or m.x > 180 + 15, "not the end by their own home")
			end
		end
		local n = #four / 4
		eq(table.concat(each, " "), table.concat({ 0, 0, #four // 3 - n, n }, " "))
		-- one lawn: the end away from the player
		local one = lawn(1, 0, 0, 60, 20, {})
		for _, x in { 0, 60 } do
			local mine, count = HelperWork.mine(one, #one, { x, 5 }, { x, 8 }), 0
			for _, m in one do
				if mine[m.i] then
					count += 1
					assert(math.abs(m.x - x) >= 39, "by the player")
				end
			end
			eq(count, #one // 3)
		end
	end)

	test("helper: whole windows, and every third garden of fourteen", function()
		local panes = {}
		for home = 1, 4 do
			for window = 1, 6 do
				for k = 1, 5 do
					table.insert(panes, {
						i = #panes + 1,
						x = home * 50 + window * 5 + k * 0.2,
						z = 0,
						y = k,
						place = home,
						unit = home * 10 + window,
						stand = { home * 50 + window * 5, 4 },
					})
				end
			end
		end
		local set = HelperWork.mine(panes, #panes, { 50, 4 }, { 55, 4 })
		local count = 0
		for _, m in panes do
			-- of 24 windows 8: the last home's six, and the two next to them
			eq(set[m.i] == true, m.place == 4 or (m.place == 3 and m.unit % 10 >= 5))
			count += if set[m.i] then 1 else 0
		end
		eq(count, #panes // 3)
		local mine = {}
		for _, m in panes do
			if set[m.i] then
				table.insert(mine, m)
			end
		end
		-- each window in one stop, from its top
		local stands = HelperWork.rounds(mine, 2, { 0, 4 })
		eq(#stands, 8)
		eq(panes[stands[1].marks[1]].y, 5)
		eq(#stands[1].marks, 5)
		local gardens = {}
		for g = 1, 14 do
			table.insert(gardens, { i = g, x = g * 12, z = 0, place = g })
		end
		set = HelperWork.mine(gardens, 14, { 0, 0 }, { 0, 0 })
		for g = 1, 14 do
			eq(set[g] == true, g % 3 == 0)
		end
	end)

	test("helper: up and down a lawn in lanes, every mark once, no jumps, at a walk", function()
		for _, size in { { 30, 20 }, { 20, 60 }, { 4, 40 }, { 2, 2 }, { 0, 0 } } do
			local marks = lawn(1, 10, 10, size[1], size[2], {})
			local stands = HelperWork.lanes(marks, 4, 3, { 0, 0 })
			local seen, total = {}, 0
			local x, z = stands[1].x, stands[1].z
			for _, s in stands do
				for _, i in s.marks do
					assert(not seen[i], "twice")
					seen[i] = true
					total += 1
					local m = marks[i]
					assert(math.abs(m.x - s.x) + math.abs(m.z - s.z) <= 3 + 4 + 0.01, "out of reach")
				end
				local d = math.sqrt((s.x - x) ^ 2 + (s.z - z) ^ 2)
				assert(d <= 8, `a jump of {d}`)
				assert(
					s.x >= 10 and s.x <= 10 + size[1] and s.z >= 10 and s.z <= 10 + size[2],
					"off the lawn"
				)
				x, z = s.x, s.z
			end
			eq(total, #marks)
		end
	end)

	test("helper: on a lawn round a porch they keep off the porch", function()
		local marks = {}
		for x = 0, 40, 2 do
			for z = 0, 24, 2 do
				if not (x > 9 and x < 27 and z > 8) then -- the porch and its steps
					table.insert(marks, { i = #marks + 1, x = x, z = z, place = 1 })
				end
			end
		end
		local done = 0
		for _, s in HelperWork.lanes(marks, 4, 3, { 0, 0 }) do
			assert(not (s.x > 10 and s.x < 26 and s.z > 9.6), `on the porch at {s.x}, {s.z}`)
			done += #s.marks
		end
		eq(done, #marks)
	end)

	test("helper: never a stop inside a tree", function()
		local function open(x: number, z: number): boolean
			return math.sqrt((x - 10) ^ 2 + (z - 10) ^ 2) > 1.8
		end
		local marks = {}
		for x = 0, 20, 2 do
			for z = 0, 20, 2 do
				if open(x, z) then
					table.insert(marks, { i = #marks + 1, x = x, z = z, place = 1 })
				end
			end
		end
		-- leaves along a house: indoors there's room too, but a wall in between (Studio, 2026-12-30: the helper went
		-- in through the wall and stood in the living room)
		local along = {}
		for x = 0, 20, 2 do
			table.insert(along, { i = #along + 1, x = x, z = 1, place = 1 })
		end
		for _, s in
			HelperWork.rounds(along, 5, { 10, -30 }, function(_, z: number, m: HelperWork.Mark): boolean
				return z > 0.8 or (z < -0.8 and m.z < 0)
			end)
		do
			assert(s.z > 0, `indoors at {s.x}, {s.z}`)
		end
		for _, stands in
			{
				HelperWork.lanes(marks, 4, 3, { 0, 0 }, open),
				HelperWork.rounds(marks, 3, { 0, 0 }, open),
			}
		do
			local done = 0
			for _, s in stands do
				assert(open(s.x, s.z), `in the tree at {s.x}, {s.z}`)
				done += #s.marks
			end
			eq(done, #marks)
		end
	end)

	test("helper: faster the more they're behind, never faster than the player", function()
		for _, lawnWork in { true, false } do
			local last = 0
			for owed = 0, 40 do
				local pace = HelperWork.pace(owed, lawnWork)
				assert(pace >= last and pace > 0 and pace <= Helper.WORK_SPEED, "the pace")
				last = pace
			end
			eq(last, Helper.WORK_SPEED)
		end
		eq(HelperWork.pace(0, false), Helper.WALK_SPEED)
		assert(Helper.WORK_SPEED < Helper.RUN_SPEED and Helper.RUN_SPEED <= 16, "faster than a player")
	end)

	test("helper: a step aside for someone in the way, and none when nobody is", function()
		for _, yaw in { 0, 1, 2.5, -2 } do
			local fx, fz, rx, rz = -math.sin(yaw), -math.cos(yaw), math.cos(yaw), -math.sin(yaw)
			for along = -4, 4, 0.5 do
				for across = -3, 3, 0.5 do
					local who = { 50 + fx * along + rx * across, 20 + fz * along + rz * across }
					local dx, dz = HelperWork.aside(yaw, 50, 20, { who })
					local d = math.sqrt((who[1] - 50 - dx) ^ 2 + (who[2] - 20 - dz) ^ 2)
					assert(d >= HelperWork.ROOM - 1e-6, `{d} from them`)
					assert(math.abs(dx * fx + dz * fz) < 1e-9, "sideways only")
					if math.sqrt(along * along + across * across) >= HelperWork.ROOM then
						eq(dx, 0)
						eq(dz, 0)
					end
				end
			end
		end
		local dx, dz = HelperWork.aside(0, 0, 0, {})
		eq(dx, 0)
		eq(dz, 0)
	end)

	test("helper: onto a porch and off it by the steps, never through the railing", function()
		-- (Studio, 2026-12-30: seen going through the railing at 3 Willow Crescent; the search leads that way)
		local function straight(a, b)
			return { { x = (a.x + b.x) / 2, y = a.y, z = (a.z + b.z) / 2 }, b }
		end
		for name, porch in Porches.LIST do
			local shape = porch.shape
			local function at(along, out)
				local x, z = Porches.place(porch, along, out)
				return { x = x, y = 2, z = z }
			end
			local function by(way, from)
				local last = from
				for _, point in way do
					local a1, o1 = Porches.on(porch, last.x, last.z)
					local a2, o2 = Porches.on(porch, point.x, point.z)
					if (o1 - shape.deep) * (o2 - shape.deep) < 0 then
						local k = (shape.deep - o1) / (o2 - o1)
						local along = a1 + (a2 - a1) * k
						assert(
							math.abs(along) > shape.half or math.abs(along - porch.steps) <= shape.steps,
							`{name}: through the railing at {along}`
						)
					end
					last = point
				end
			end
			local window, other, grass =
				at(shape.half - 3, porch.lane),
				at(3 - shape.half, porch.lane),
				at(shape.half - 2, shape.foot + 8)
			for _, trip in { { grass, window }, { window, grass }, { window, other }, { grass, other } } do
				local way = HelperWork.way(straight, trip[1], trip[2])
				eq(way[#way].x, trip[2].x)
				eq(way[#way].z, trip[2].z)
				by(way, trip[1])
			end
		end
		-- away from any porch: the search's own way; and straight there when it finds none
		eq(#HelperWork.way(straight, { x = 900, y = 2, z = 0 }, { x = 940, y = 2, z = 0 }), 3)
		eq(#HelperWork.way(function()
			return nil
		end, { x = 900, y = 2, z = 0 }, { x = 940, y = 2, z = 0 }), 1)
	end)
end
