-- The trail's way onto Willow Crescent's nine porches and Maplewood's three railed ones (Config/Porches,
-- Util/GuideRoute). Julie, 2026-12-29, about a window at number 7: "why cant it get to the window? what is in the way".
return function(t)
	local test, eq = t.test, t.eq
	local GuideRoute = require("../src/shared/Util/GuideRoute")
	local Porches = require("../src/shared/Config/Porches")

	local BODY = 0.95 -- half a player
	-- the windows' middles from the porch's, how far out a player stands to wash them, and the front railing
	local function design(p)
		return if p.lane == 2.8
			then { windows = { 2.2 }, stand = 1.6, rail = { 6.1, 6.6 }, other = -5.6 } -- (`other`: the door)
			else { windows = { -9.38, 9.38 }, stand = 2.5, rail = { 4.2, 4.7 }, other = 10.38 }
	end

	-- What's solid on each design's porch, as measured in Studio: along from the steps' middle (either side), and out.
	local SOLID = {
		[1.9] = { { 2.6, 5.05, 3.3, 5.6 } }, -- the stone feet's caps
		[2.1] = { { 2.8, 4.65, 3.7, 5.2 } },
		[2.7] = { { 3.2, 5.15, 4.1, 4.7 }, { 4.85, 13.9, 0.5, 1.5 } }, -- posts, window boxes
		[2.8] = { { 2.2, 3.6, 5.6, 7.1 } }, -- (Maplewood) the columns either side of the steps
	}

	local names = {}
	for name in Porches.LIST do
		table.insert(names, name)
	end
	table.sort(names)

	local function spot(p, along, out, y)
		local x, z = Porches.place(p, along, out)
		return { x = x, y = y or 5, z = z }
	end
	-- a world whose search goes straight, whatever is in the way (as Roblox's does through a thin railing)
	local function world()
		return {
			path = function(a, b)
				return GuideRoute.line(a, b)
			end,
			stand = function(p)
				return p
			end,
			clear = function()
				return true
			end,
			wanted = function()
				return true
			end,
			porch = Porches.way,
			round = Porches.round,
		}
	end
	-- the first place on a trail that a player couldn't walk, or nil: every quarter of a stud
	local function stuck(p, from, points)
		local last, rail = from, design(p).rail
		for _, point in points do
			local dx, dz = point.x - last.x, point.z - last.z
			local steps = math.max(1, math.ceil(math.sqrt(dx * dx + dz * dz) / 0.25))
			for s = 0, steps do
				local along, out = Porches.on(p, last.x + dx * s / steps, last.z + dz * s / steps)
				local side = math.abs(along - p.steps)
				-- the front railing, but for the gap at the steps; and the wall
				local by = math.abs(along) - p.shape.half
				if out > rail[1] - BODY and out < rail[2] + BODY and side > p.shape.steps and by < 0.1 then
					return `the railing at {along}, {out}`
				elseif by < -0.2 and out < 0.5 + BODY then
					return `the wall at {along}, {out}`
				end
				for _, box in SOLID[p.lane] do
					local a = math.max(box[1] - side, 0, side - box[2])
					local o = math.max(box[3] - out, 0, out - box[4])
					if a * a + o * o < BODY * BODY then
						return `something at {along}, {out}`
					end
				end
			end
			last = point
		end
		return nil
	end

	test(
		"porches: Willow Crescent's nine and Maplewood's three, each looking out onto its own walk",
		function()
			eq(#names, 12)
			for _, name in names do
				local p = Porches.LIST[name]
				eq(math.abs(math.sqrt(p.ox ^ 2 + p.oz ^ 2) - 1) < 0.001, true, name)
				local along, out = Porches.on(p, Porches.place(p, 3, 2))
				eq(math.abs(along - 3) + math.abs(out - 2) < 0.001, true, `{name}: there and back`)
				eq(Porches.at(p.x + p.ox * 2, 5, p.z + p.oz * 2) == p, true, `{name}: on it`)
				eq(Porches.at(p.x + p.ox * 14, 3.2, p.z + p.oz * 14), nil, `{name}: the walk isn't it`)
			end
		end
	)

	test("porches: the trail reaches both windows of every home by the steps, past nothing solid", function()
		for _, name in names do
			local p = Porches.LIST[name]
			for _, window in design(p).windows do
				for _, a in { -1.4, 0, 1.4 } do
					local target = spot(p, window + a, design(p).stand, 2)
					for _, from in { spot(p, 0, 16, 3.2), spot(p, -25, 20, 3.2), spot(p, 25, 9, 3.2) } do
						local plan = GuideRoute.plan(world(), from, target)
						eq(plan.whole and not plan.straight, true, name)
						eq(stuck(p, from, plan.points), nil, `{name}, window {window}`)
						local last = plan.points[#plan.points]
						eq(
							math.abs(last.x - target.x) + math.abs(last.z - target.z) < 0.01,
							true,
							`{name}: at the window`
						)
					end
				end
			end
		end
	end)

	test("porches: from one window to the other along the porch, and off again by the steps", function()
		for _, name in names do
			local p = Porches.LIST[name]
			local d = design(p)
			local window, STAND = d.windows[1], d.stand
			local here, there = spot(p, window - 1, STAND), spot(p, d.other, STAND, 2)
			local plan = GuideRoute.plan(world(), here, there)
			eq(stuck(p, here, plan.points), nil, `{name}: across`)
			eq(GuideRoute.length(here, plan.points) < 23, true, `{name}: the short way`)
			-- in the same bay, straight there
			eq(
				GuideRoute.length(here, GuideRoute.plan(world(), here, spot(p, window + 1, STAND, 2)).points)
					< 2.1,
				true
			)
			-- off it, to the lawn before the other window
			local lawn = spot(p, 9, 14, 0.2)
			plan = GuideRoute.plan(world(), here, lawn)
			eq(stuck(p, here, plan.points), nil, `{name}: off`)
			-- from halfway up the steps, never down first
			local steps = spot(p, p.steps + 1, 6.5, 4.5)
			plan = GuideRoute.plan(world(), steps, there)
			eq(stuck(p, steps, plan.points), nil, `{name}: from the steps`)
			for _, point in plan.points do
				local _, out = Porches.on(p, point.x, point.z)
				eq(out < 6.5, true, `{name}: not back down`)
			end
		end
	end)

	test("porches: a trail over the lawns goes round a porch, never over its railing", function()
		for _, name in names do
			local p = Porches.LIST[name]
			for _, way in
				{
					{ { 17, 1 }, { -17, 2 } }, -- from one side of the house to the other
					{ { 0, 14 }, { 17, 3 } }, -- as at number 2, from the walk to the leaves beside the house
					{ { -9, 11 }, { 16, 0 } },
					{ { 5, 12 }, { -17, 2 } },
				}
			do
				local from, target = spot(p, way[1][1], way[1][2], 3.2), spot(p, way[2][1], way[2][2], 0.2)
				local plan = GuideRoute.plan(world(), from, target)
				local last, long = from, 0
				for _, point in plan.points do
					local along, out = Porches.on(p, point.x, point.z)
					eq(
						math.abs(along) <= p.shape.half + 0.8 and out > 0 and out < p.shape.edge,
						false,
						`{name}: over the porch at {along}, {out}`
					)
					local gap = math.sqrt((point.x - last.x) ^ 2 + (point.z - last.z) ^ 2)
					eq(gap <= 4.6, true, `{name}: no gap in the dots`)
					long += gap
					last = point
				end
				eq(
					math.abs(last.x - target.x) + math.abs(last.z - target.z) < 0.01,
					true,
					`{name}: all the way`
				)
				eq(long < 62, true, `{name}: not far round, {long}`)
			end
			-- past the front of it, nothing changes: the same list
			local from = spot(p, -20, 13, 3.2)
			local points = GuideRoute.line(from, spot(p, 20, 12, 0.2))
			eq(Porches.round(from, points) == points, true, name)
			-- and out of the house by its own front door, or in: over the porch, as it should
			local door, walk = spot(p, p.steps, -4, 5), spot(p, 2, 18, 0.2)
			points = GuideRoute.line(door, walk)
			eq(Porches.round(door, points) == points, true, `{name}: out of the door`)
			points = GuideRoute.line(walk, door)
			eq(Porches.round(walk, points) == points, true, `{name}: in by it`)
		end
	end)

	-- (12 Oak Ln, QA in Studio, 2026-12-30: Mr. Alvarez's living room begins 0.35 past the porch's end, so the trail to
	-- his cleaning went round the porch, to the outside of the wall)
	test(
		"porches: a trail in by the front door, or out by it, stays as it is, wherever it ends inside",
		function()
			for _, name in names do
				local p = Porches.LIST[name]
				local shape = p.shape
				eq(
					shape.left < -shape.half and shape.right > shape.half,
					true,
					`{name}: wider than its porch`
				)
				for _, along in
					{ shape.left + 1.1, -shape.half - 0.4, p.steps, shape.half - 1, shape.right - 1.1 }
				do
					for _, deep in { -1.3, -8, -24 } do
						for _, walk in
							{ spot(p, p.steps, 20, 3.2), spot(p, 25, 21, 3.2), spot(p, -30, 21, 3.2) }
						do
							local points, at = {}, walk
							for _, corner in
								{
									{ p.steps, shape.foot, 0.5 },
									{ p.steps, 1.5, 2 },
									{ p.steps, -1.2, 2 },
									{ along, deep, 2 },
								}
							do
								local to = spot(p, corner[1], corner[2], corner[3])
								table.move(GuideRoute.line(at, to), 1, 99, #points + 1, points)
								at = to
							end
							eq(Porches.round(walk, points) == points, true, `{name}: in to {along}, {deep}`)
							local back = {}
							for i = #points - 1, 1, -1 do
								table.insert(back, points[i])
							end
							table.insert(back, walk)
							eq(
								Porches.round(points[#points], back) == back,
								true,
								`{name}: out from {along}, {deep}`
							)
						end
					end
				end
				-- beside the house is still outdoors: to there it's led round
				for _, along in { shape.left - 2, shape.right + 2 } do
					local walk, points = spot(p, p.steps, 20, 3.2), {}
					local at = walk
					for _, corner in { { p.steps, 3 }, { along, 2 }, { along, -10 } } do
						local to = spot(p, corner[1], corner[2], 2)
						table.move(GuideRoute.line(at, to), 1, 99, #points + 1, points)
						at = to
					end
					eq(Porches.round(walk, points) ~= points, true, `{name}: to beside the house, at {along}`)
				end
			end
		end
	)

	test(
		"porches: and so when its last step goes from the porch to a place inside, with none in the doorway",
		function()
			for _, name in names do
				local p = Porches.LIST[name]
				local shape = p.shape
				for _, along in
					{ shape.left + 1.1, -shape.half - 0.4, p.steps, shape.half + 0.05, shape.right - 1.1 }
				do
					if along > shape.right then
						continue
					end
					local walk, points = spot(p, p.steps, 20, 3.2), {}
					table.move(GuideRoute.line(walk, spot(p, p.steps, 1.5, 2)), 1, 99, 1, points)
					local inside = spot(p, along, -1.3, 2)
					table.insert(points, inside)
					eq(Porches.round(walk, points) == points, true, `{name}: in to {along}`)
					local back = {}
					for i = #points - 1, 1, -1 do
						table.insert(back, points[i])
					end
					table.insert(back, walk)
					eq(Porches.round(inside, back) == back, true, `{name}: out from {along}`)
				end
			end
			-- as QA rang it at 12 Oak Ln, from the west: the trail's end, 0.35 past the porch's
			local p = Porches.LIST.OakLn12
			local from = { x = -138, y = 3, z = 48 }
			local points = {
				{ x = -136.3, y = 0.5, z = 56.1 },
				{ x = -136.3, y = 0.5, z = 59 },
				{ x = -136.2, y = 1.5, z = 62 },
				{ x = -136.2, y = 2.1, z = 65.4 },
				{ x = -136.2, y = 2.1, z = 68.8 },
				{ x = -131.8, y = 2.1, z = 70.8 },
			}
			local along, out = Porches.on(p, -131.8, 70.8)
			eq(math.abs(along + 8.95) + math.abs(out + 1.3) < 0.01, true, "inside, past the porch's end")
			eq(Porches.round(from, points) == points, true, "Mr. Alvarez's cleaning, from the west")
		end
	)

	-- (7 Birch Ct, in Studio, 2026-12-29: up the walk to the first step, back to the walk, then round to the window
	-- beside the porch)
	test("porches: a trail that goes round a porch never climbs its steps first", function()
		for _, name in names do
			local p = Porches.LIST[name]
			local away = if p.steps < 0 then 1 else -1 -- the end farther from the steps
			local corners = { { p.steps, 6 }, { p.steps + away * 6, 3 }, { away * (p.shape.half + 3), 5 } }
			for _, backwards in { false, true } do
				local from, points = spot(p, p.steps, 20, 3.2), {}
				local at = from
				for _, corner in corners do
					local to = spot(p, corner[1], corner[2], 2)
					table.move(GuideRoute.line(at, to), 1, 99, #points + 1, points)
					at = to
				end
				if backwards then
					local turned = {}
					for i = #points - 1, 1, -1 do
						table.insert(turned, points[i])
					end
					table.insert(turned, from)
					from, points = points[#points], turned
				end
				local round = Porches.round(from, points)
				eq(round ~= points, true, `{name}: led round`)
				local last, long = from, 0
				for _, point in round do
					local along, out = Porches.on(p, point.x, point.z)
					if math.abs(along) <= p.shape.half + 1 then
						eq(out >= p.shape.around - 0.11, true, `{name}: up to the porch at {along}, {out}`)
					end
					long += math.sqrt((point.x - last.x) ^ 2 + (point.z - last.z) ^ 2)
					last = point
				end
				eq(long < 50, true, `{name}: not far round, {long}`)
			end
		end
	end)

	-- (7 Birch Ct again: off the porch by its steps, to the window just past its end)
	test("porches: past one end of a porch the trail keeps along it, not out to the lawn and back", function()
		for _, name in names do
			local p = Porches.LIST[name]
			local over = p.shape.half
			for _, s in { -1, 1 } do
				local from, points = spot(p, s * (over + 4), 9, 3.2), {}
				local at = from
				for _, corner in { { over + 1.8, 8 }, { over + 0.4, 5 }, { over + 6, 4.5 } } do
					local to = spot(p, s * corner[1], corner[2], 0.2)
					table.move(GuideRoute.line(at, to), 1, 99, #points + 1, points)
					at = to
				end
				local round = Porches.round(from, points)
				eq(round ~= points, true, `{name}: led round`)
				for _, point in round do
					local along, out = Porches.on(p, point.x, point.z)
					eq(out < 9.1, true, `{name}: not out before the porch, {out}`)
					eq(
						math.abs(along) <= over + 1 and out <= p.shape.edge,
						false,
						`{name}: over its end at {along}, {out}`
					)
				end
			end
		end
	end)

	test("porches: from one home's porch to the next one's, and nothing changes anywhere else", function()
		local w = world()
		local one, two = Porches.LIST.WillowCrescent7, Porches.LIST.WillowCrescent8
		local from, target = spot(one, 9.38, 2.5), spot(two, -9.38, 2.5, 2)
		local plan = GuideRoute.plan(w, from, target)
		eq(stuck(one, from, plan.points), nil)
		eq(stuck(two, from, plan.points), nil)
		-- elsewhere: the same trail with porches and without
		local a, b = { x = 0, y = 3, z = 0 }, { x = 90, y = 1, z = 40 }
		eq(Porches.way(a, b), nil)
		local with = GuideRoute.plan(w, a, b)
		w.porch, w.round = nil, nil
		local without = GuideRoute.plan(w, a, b)
		eq(#with.points, #without.points)
		-- no way found to the steps: the dots point there, never through the house
		w.porch, w.path, w.stand = Porches.way, function() end, function() end
		plan = GuideRoute.plan(w, { x = -400, y = 3, z = -1200 }, target)
		eq(plan.straight, true)
		-- the guide has moved on
		w.wanted = function()
			return false
		end
		eq(GuideRoute.plan(w, { x = -400, y = 3, z = -1200 }, target), nil)
	end)
end
