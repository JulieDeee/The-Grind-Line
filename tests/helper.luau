-- The helper's share, their marks and their way round them (Config/Helper, Util/HelperWork).
local Helper = require("../src/shared/Config/Helper")
local HelperWork = require("../src/shared/Util/HelperWork")
local Levels = require("../src/shared/Config/Levels")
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
		eq(Levels.LEVEL_15, false)
		eq(Helper.SHARE, 3)
		eq(Helper.offer(14, false), nil)
		eq(Helper.offer(15, false), "Robux")
		eq(Helper.offer(16, false), "Robux")
		eq(Helper.offer(17, false), "Cash")
		eq(Helper.offer(15, true), "Have")
		eq(Helper.offer(17, true), "Have")
		eq(Helper.ROBUX, 199)
		eq(Helper.CASH, 15000)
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

	test("helper: of three yards they mow the third, and a third of each of four", function()
		local three = {}
		for place = 1, 3 do
			lawn(place, place * 60, 0, 30, 20, three)
		end
		local set = HelperWork.mine(three)
		for _, m in three do
			eq(set[m.i] == true, m.place == 3)
		end
		local four = {}
		for place = 1, 4 do
			lawn(place, place * 60, 0, 30, 20, four)
		end
		set = HelperWork.mine(four)
		local each = { 0, 0, 0, 0 }
		for _, m in four do
			if set[m.i] then
				each[m.place] += 1
				assert(m.x > m.place * 60 + 15, "not one end of the lawn")
			end
		end
		local n = #four / 4 // 3
		eq(table.concat(each, " "), table.concat({ n, n, n, n }, " "))
	end)

	test("helper: whole windows, a third of each home's, and every third garden of fourteen", function()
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
		local set = HelperWork.mine(panes)
		local count = 0
		for _, m in panes do
			eq(set[m.i] == true, m.unit % 10 == 3 or m.unit % 10 == 6)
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
		set = HelperWork.mine(gardens)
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
			local window, other, lawn =
				at(shape.half - 3, porch.lane),
				at(3 - shape.half, porch.lane),
				at(shape.half - 2, shape.foot + 8)
			for _, trip in { { lawn, window }, { window, lawn }, { window, other }, { lawn, other } } do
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
