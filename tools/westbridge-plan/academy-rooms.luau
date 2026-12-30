-- (FOR PLANNING, Julie, 2026-12-30: "take both rooms and make it one so the layout is not crammed and you can
-- actually sweep") The T&L Academy's open rooms: the checks, the plans and the pictures' parts, all from the real
-- builder (academy-paper.luau). Nothing in the game reads this.
--   lune run tools/westbridge-plan/academy-rooms                                  the checks
--   lune run tools/westbridge-plan/academy-rooms <builder before>                 and against the one before
--   lune run tools/westbridge-plan/academy-rooms plan <folder> <builder before>   the plan drawings
--   lune run tools/westbridge-plan/academy-rooms pictures <folder> <builder before>   what AcademyRooms.cs draws from:
--     csc -optimize+ -r:System.Drawing.dll -r:System.Web.Extensions.dll AcademyRooms.cs, then AcademyRooms.exe views.txt
local T = require("./academy-paper") :: any
local Grid = require("../../src/shared/Util/Grid") :: any
local fs, serde, process = T.fs, T.serde, T.process
local NEW = "tools/westbridge-build/Academy.luau"
local FLOOR, FF = 0.8, 15.8

type Area = { x0: number, x1: number, z0: number, z1: number }
local function A(x0: number, x1: number, z0: number, z1: number): Area
	return { x0 = x0, x1 = x1, z0 = z0, z1 = z1 }
end
-- Config/Floors, today
local BEFORE = {
	{
		name = "AcademyInside", y = FLOOR,
		areas = { A(-666.4, -648.6, -865.6, -833.2), A(-693.6, -666.4, -852.8, -850.2), A(-693.6, -667.6, -874.6, -853.6), A(-693.6, -678.6, -849.4, -832.9) },
		keepOut = { A(-666.75, -660.8, -865.6, -855.4), A(-660.8, -656, -864.5, -856) },
	},
	{
		name = "AcademyUpstairs", y = FF,
		areas = { A(-665.4, -648.6, -864.6, -833.8), A(-693.6, -666.4, -852.8, -850.2), A(-693.6, -668.6, -873.6, -854.6), A(-693.6, -679.6, -848.9, -834.4) },
		keepOut = {},
	},
}
-- and with the new rooms: the numbers for Gameplay
local function after(chairs: number): any
	local place = {
		{
			name = "AcademyInside", y = FLOOR,
			-- the lobby; the classroom inside its desks' chairs
			areas = { A(-666.4, -648.6, -865.6, -833.2), A(-689.3, -668.8, -870.3, -850.6), A(-689.3, -683, -850.6, -837.3) },
			keepOut = { A(-666.75, -660.8, -867.8, -857.4), A(-660.8, -656, -864.5, -856) },
		},
		{
			name = "AcademyUpstairs", y = FF,
			-- the hall and the lounge; the break room
			areas = { A(-665.4, -648.6, -864.6, -833.8), A(-693.6, -667.6, -868.8, -850.6), A(-691, -678.6, -850.6, -832.9) },
			keepOut = {},
		},
	}
	if chairs == 8 then
		for _, x in { -674.6, -682.6 } do table.insert(place[1].keepOut, A(x - 1.2, x + 1.2, -864.7, -856.3)) end
	end
	return place
end

local function within(list: { Area }, x: number, z: number): boolean
	for _, a in list do
		if x >= a.x0 and x <= a.x1 and z >= a.z0 and z <= a.z1 then return true end
	end
	return false
end

-- Where the game would lay dust (JobService.layoutSpots: cells of 2.4, nothing solid over 0.7 of one up to 4.5)
local function cells(model: any, place: any): { { number } }
	local solids = {}
	for _, p in T.parts(model) do
		if p.CanCollide then table.insert(solids, T.box(p)) end
	end
	local out = {}
	for _, a in place.areas do
		local w, d = a.x1 - a.x0, a.z1 - a.z0
		local cols, rows = Grid.layout(w, d, 2.4)
		for row = 1, rows do
			for col = 1, cols do
				local ox, oz = Grid.cellOffset(col, row, cols, rows, w, d)
				local x, z = (a.x0 + a.x1) / 2 + ox, (a.z0 + a.z1) / 2 + oz
				local hx, hz = w / cols * 0.35, d / rows * 0.35
				local ok = not within(place.keepOut, x, z)
				for _, b in if ok then solids else {} do
					if b.x0 < x + hx and b.x1 > x - hx and b.z0 < z + hz and b.z1 > z - hz and b.y0 < place.y + 4.5 and b.y1 > place.y + 0.06 then
						ok = false
						break
					end
				end
				if ok then table.insert(out, { x, z }) end
			end
		end
	end
	return out
end

-- Everything that stands on a floor (chairs a player can walk through count too), as boxes in plan.
local function standing(model: any, y: number): { any }
	local out = {}
	for _, p in T.parts(model) do
		local b = T.box(p)
		if b.y1 > y + 0.3 and b.y0 < y + 4.5 and p.Transparency < 1 and p.Name ~= "Leaf" then
			b.name = p.Name
			table.insert(out, b)
		end
	end
	return out
end
-- The clear distance from (x, z) to the nearest of them
local function clear(boxes: { any }, x: number, z: number): number
	local best = math.huge
	for _, b in boxes do
		local dx, dz = math.max(b.x0 - x, x - b.x1, 0), math.max(b.z0 - z, z - b.z1, 0)
		best = math.min(best, dx * dx + dz * dz)
	end
	return math.sqrt(best)
end
-- The widest way from a to each of `to`: how wide its narrowest place is (a grid of a quarter stud)
local function widest(boxes: { any }, area: Area, from: { number }, to: { [string]: { number } }): { [string]: number }
	local S = 0.25
	local nx, nz = math.floor((area.x1 - area.x0) / S), math.floor((area.z1 - area.z0) / S)
	local room, best = table.create(nx * nz, 0), table.create(nx * nz, 0)
	for j = 0, nz - 1 do
		for i = 0, nx - 1 do room[j * nx + i + 1] = clear(boxes, area.x0 + (i + 0.5) * S, area.z0 + (j + 0.5) * S) end
	end
	local function at(p: { number }): number
		return math.floor((p[2] - area.z0) / S) * nx + math.floor((p[1] - area.x0) / S) + 1
	end
	local buckets: { { number } } = {}
	local function push(k: number, r: number)
		if r > best[k] then
			best[k] = r
			local b = math.floor(r * 20) + 1
			buckets[b] = buckets[b] or {}
			table.insert(buckets[b], k)
		end
	end
	push(at(from), room[at(from)])
	for b = 400, 1, -1 do
		local list = buckets[b]
		local n = 1
		while list and n <= #list do
			local k = list[n]
			n += 1
			if math.floor(best[k] * 20) + 1 == b then
				local i, j = (k - 1) % nx, (k - 1) // nx
				for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
					local a, c = i + d[1], j + d[2]
					if a >= 0 and a < nx and c >= 0 and c < nz then
						local q = c * nx + a + 1
						push(q, math.min(best[k], room[q]))
					end
				end
			end
		end
	end
	local out = {}
	for name, p in to do out[name] = best[at(p)] * 2 end
	return out
end

local function count(model: any, name: string): number
	local n = 0
	for _, d in model:GetDescendants() do
		if d.Name == name then n += 1 end
	end
	return n
end
local function lights(model: any): number
	local n = 0
	for _, d in model:GetDescendants() do
		if d:IsA("Light") then
			assert(not d.Shadows, "a light casts a shadow")
			n += 1
		end
	end
	return n
end
-- ServicePoints and stations: name, place and attributes, as text
local function gameplay(model: any): { string }
	local out = {}
	for _, d in model:GetDescendants() do
		if d.Name == "ServicePoint" then
			local c = d.CFrame.Position
			table.insert(out, string.format("%s %s at %.2f, %.2f, %.2f", tostring(d:GetAttribute("PlaceId")), tostring(d:GetAttribute("Service")), c.X, c.Y, c.Z))
		elseif d:GetAttribute("Station") then
			table.insert(out, string.format("station %s %s in %s %s", tostring(d:GetAttribute("Station")), tostring(d:GetAttribute("StationNumber")), d.Name, tostring(d:GetAttribute("Room"))))
		end
	end
	table.sort(out)
	return out
end
-- Anything standing across a ground or first floor window of the academy, up to 1.5 inside it
local WEST = { { -872, -863 }, { -858, -849 }, { -846, -837 } }
local NORTH = { { -692, -683 }, { -680, -671 }, { -668, -659 } }
local function across(model: any): { string }
	local out = {}
	for _, p in T.parts(model.Academy) do
		local b = T.box(p)
		for _, y in { { 4.2, 12.2 }, { 18.6, 25.6 } } do
			local tall = if p.Name == "ServicePoint" then 0 else math.min(b.y1, y[2]) - math.max(b.y0, y[1])
			for _, w in WEST do
				if tall > 2 and b.x0 < -692.5 and b.z1 > w[1] and b.z0 < w[2] then table.insert(out, `{p.Name} across a west window`) end
			end
			for _, w in NORTH do
				if tall > 2 and b.z0 < -873.5 and b.x1 > w[1] and b.x0 < w[2] then table.insert(out, `{p.Name} across a north window`) end
			end
		end
	end
	return out
end

local LOBBY, DOWN = { -655, -853 }, A(-694, -648, -875, -832.5)
local function report(title: string, model: any, floors: any, where: any)
	print(`\n== {title}`)
	print(`parts {#T.parts(model.Academy)} in the rooms, {lights(model.Academy)} lights`)
	print(`chairs {count(model.Academy, "CateringConferenceChair")}, monitors {count(model.Academy, "Monitor")}, desks {count(model.Academy, "Desk")}, tables {count(model.Academy, "DiningSet")}, posters {count(model.Academy, "Poster")}, screens {count(model.Academy, "Screen")}`)
	for i, place in floors do
		local list = cells(model, place)
		local ways = widest(standing(model, place.y), DOWN, LOBBY, where[i])
		print(`{place.name}: dust can lie on {#list} spots, so {math.floor(#list * 0.4 + 0.5)} are laid`)
		local names = {}
		for name in ways do table.insert(names, name) end
		table.sort(names)
		for _, name in names do print(string.format("   from the entrance to %s: %.1f wide at its narrowest", name, ways[name])) end
	end
	local a = across(model)
	print(`across the windows: {if #a == 0 then "nothing" else table.concat(a, "; ")}`)
end

local what = process.args[1]
local function scene(file: string, model: any)
	local out = {}
	for _, p in T.parts(model) do
		if p.Transparency >= 1 and not p:FindFirstChildWhichIsA("SurfaceGui") then continue end
		local c = p.CFrame
		local texts = {}
		local gui = p:FindFirstChildWhichIsA("SurfaceGui")
		if gui then
			for _, g in gui:GetDescendants() do
				if g:IsA("TextLabel") or g:IsA("Frame") then
					local x, y = g.Position, g.Size
					local base = { 0, 0 }
					if g.Parent ~= gui then base = { g.Parent.Position.X.Offset, g.Parent.Position.Y.Offset } end
					local isText = g:IsA("TextLabel")
					local col = if isText then g.TextColor3 else g.BackgroundColor3
					table.insert(texts, {
						text = isText and g.Text or "", xs = x.X.Scale, xo = x.X.Offset + base[1], ys = x.Y.Scale, yo = x.Y.Offset + base[2],
						ws = y.X.Scale, wo = y.X.Offset, hs = y.Y.Scale, ho = y.Y.Offset, scaled = isText and g.TextScaled or false,
						size = isText and g.TextSize or 0, left = isText and g.TextXAlignment.Name == "Left" or false,
						r = col.R, g = col.G, b = col.B, round = g:FindFirstChildWhichIsA("UICorner") ~= nil,
					})
				end
			end
		end
		local light = p:FindFirstChildWhichIsA("Light")
		table.insert(out, {
			name = p.Name, wedge = p:IsA("WedgePart"), shape = if p:IsA("Part") then p.Shape.Name else "Block",
			c = { c.X, c.Y, c.Z }, r = { c.RightVector.X, c.RightVector.Y, c.RightVector.Z }, u = { c.UpVector.X, c.UpVector.Y, c.UpVector.Z }, b = { -c.LookVector.X, -c.LookVector.Y, -c.LookVector.Z },
			s = { p.Size.X, p.Size.Y, p.Size.Z }, col = { p.Color.R, p.Color.G, p.Color.B }, material = p.Material.Name, t = p.Transparency,
			face = gui and gui.Face.Name or "", pps = gui and gui.PixelsPerStud or 0, texts = texts, light = if light then { light.Brightness, light.Range } else nil,
		})
	end
	fs.writeFile(file, serde.encode("json", out))
end
if what == "pictures" then
	local dir, before = process.args[2], process.args[3]
	local old, open, eight, vinyl = T.build(before), T.build(NEW, 0, "wood"), T.build(NEW, 8, "wood"), T.build(NEW, 0, "vinyl")
	scene(dir .. "/old.json", old)
	scene(dir .. "/open.json", open)
	scene(dir .. "/eight.json", eight)
	scene(dir .. "/vinyl.json", vinyl)
	math.randomseed(12)
	local random: any = { NextInteger = function(_, a, b) return math.random(a, b) end, NextNumber = function(_, a, b) return a + math.random() * (b - a) end }
	-- the dust a call lays (40 in 100 of the cells, as Config/Jobs has it), and the gold trail to it
	local function dust(model: any, place: any): string
		local list, out = cells(model, place), {}
		for _, k in Grid.pick(#list, 0.4, random) do
			table.insert(out, string.format("%.2f %.2f %.2f", list[k][1], list[k][2], 2.4 * 1.9 / 2 * random:NextNumber(0.9, 1.15)))
		end
		return table.concat(out, " ")
	end
	local function trail(points: { { number } }): string
		local out = {}
		for i = 1, #points - 1 do
			local a, b = points[i], points[i + 1]
			local d = math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2)
			for k = 0, math.floor(d / 3) do
				table.insert(out, string.format("%.2f %.2f 0.45", a[1] + (b[1] - a[1]) * k * 3 / d, a[2] + (b[2] - a[2]) * k * 3 / d))
			end
		end
		return table.concat(out, " ")
	end
	local G = after(0)
	local lines = {}
	local function view(name: string, model: string, eye: string, at: string, fov: number, cut: string, players: string?, y: number?, spots: string?, gold: string?, size: string?)
		table.insert(lines, `{dir}/{model}.json|{dir}/{name}.png|{eye}|{at}|{fov}|{size or "1280 760"}|20|{cut}|{players or ""}|{if y then y + 0.04 else ""}|{spots or ""}|{gold or ""}`)
	end
	local GROUND, UPPER = "14.95 -5", "29.95 14"
	local CUT0, CUT1 = "6.4 -5", "21.4 14"
	-- from above, the walls cut off at 5.6
	view("01-downstairs-today-above", "old", "-677 52 -827", "-675.5 0.8 -853", 46, CUT0, "-680 0.84 -851.5 270")
	view("02-downstairs-classroom-above", "open", "-677 52 -827", "-675.5 0.8 -853", 46, CUT0, "-680 0.84 -859 300")
	view("03-downstairs-with-8-chairs-above", "eight", "-677 52 -827", "-675.5 0.8 -853", 46, CUT0, "-686.4 0.84 -859 300")
	view("04-upstairs-today-above", "old", "-677 67 -827", "-675.5 15.8 -853", 46, CUT1, "-680 15.84 -851.5 270")
	view("05-upstairs-break-room-above", "open", "-677 67 -827", "-675.5 15.8 -853", 46, CUT1, "-680 15.84 -858 300")
	-- at eye level
	view("06-downstairs-today-hallway", "old", "-661 6 -851.4", "-680 4.6 -851.6", 66, GROUND, "-672 0.84 -851.5 270")
	view("07-downstairs-way-in", "open", "-655.5 6.6 -853", "-680 4.4 -855.5", 66, GROUND, "-673.5 0.84 -854 290")
	view("08-downstairs-screens-and-posters", "open", "-688.5 7.2 -856.5", "-667 4.2 -861.5", 80, GROUND, "-678 0.84 -860 90")
	view("09-downstairs-with-8-chairs", "eight", "-688.5 7.2 -856.5", "-667 4.2 -861.5", 80, GROUND, "-679 0.84 -854.4 90")
	view("10-downstairs-desks", "open", "-669 7.2 -852", "-690 3 -866", 74, GROUND, "-679 0.84 -860 290")
	view("11-downstairs-forklift-end", "open", "-676 7.2 -862", "-687.5 3.4 -837", 74, GROUND, "-685.6 0.84 -846 190")
	view("12-upstairs-today-classroom", "old", "-668.6 21.8 -854.6", "-686 18.6 -866", 74, UPPER, "-677 15.84 -855 260")
	view("13-upstairs-way-in", "open", "-661.5 22 -853.6", "-684 18.6 -856.5", 70, UPPER, "-677.5 15.84 -858 290")
	view("14-upstairs-tables", "open", "-672 22.2 -853", "-686 17.6 -870", 74, UPPER, "-682 15.84 -862 320")
	view("15-upstairs-kitchenette", "open", "-676.5 22.2 -863", "-689 17.8 -840", 74, UPPER, "-686.6 15.84 -846 200")
	-- the floors, with a call's dust and the gold trail on them
	local eye, at = "-669.5 7.4 -851.8", "-682.5 1.2 -859"
	local GOLD = trail({ { -664, -853.5 }, { -672, -854 }, { -679, -857 }, { -684, -864 } })
	view("16-floor-today", "old", "-668.4 7.4 -853.9", "-679.5 1.2 -863", 70, GROUND, "", FLOOR, dust(old, BEFORE[1]), trail({ { -668.5, -855 }, { -679, -855.4 }, { -690, -859 } }), "900 640")
	view("17-floor-wood", "open", eye, at, 70, GROUND, "", FLOOR, dust(open, G[1]), GOLD, "900 640")
	view("18-floor-vinyl", "vinyl", eye, at, 70, GROUND, "", FLOOR, dust(vinyl, G[1]), GOLD, "900 640")
	view("19-upstairs-vinyl", "vinyl", "-672 22.2 -853", "-686 17.6 -870", 74, UPPER, "-682 15.84 -862 320")
	fs.writeFile(dir .. "/views.txt", table.concat(lines, "\n"))
	print(#lines, "views")
	return
end

local TO = {
	{ ["the screens"] = { -671, -862 }, ["the middle"] = { -678.6, -860 }, ["the west desks"] = { -686.4, -860 }, ["the forklift end"] = { -686.15, -843 }, ["the stair's foot"] = { -664.4, -873 } },
	{ ["the tables"] = { -683.5, -870 }, ["the west window"] = { -689.5, -860 }, ["the kitchenette"] = { -688, -843 }, ["the vending machine"] = { -688, -837 } },
}
local OLD_TO = {
	{ ["the briefing's front"] = { -690.3, -864.7 }, ["the back row"] = { -670, -864.7 }, ["the kitchenette"] = { -689.5, -843 }, ["the stair's foot"] = { -664.4, -873 }, ["the corridor"] = { -680, -851.5 } },
	{ ["the driving screen"] = { -690.5, -864.7 }, ["the last row"] = { -669, -864.7 }, ["the forklift end"] = { -691, -841 }, ["the corridor"] = { -680, -851.5 } },
}
if what == "plan" then
	require("./academy-rooms-plan" :: any)(T, NEW, process.args[2], process.args[3], after, cells)
	return
end

local open = T.build(NEW, 0, "wood")
report("the new rooms, the middle open", open, after(0), TO)
report("the new rooms, with 8 briefing chairs", T.build(NEW, 8, "wood"), after(8), TO)
if what then
	local old = T.build(what)
	report("as it is today", old, BEFORE, OLD_TO)
	local was, now = gameplay(old), gameplay(open)
	local changed = 0
	for i = 1, math.max(#was, #now) do
		if was[i] ~= now[i] then
			changed += 1
			print("changed:", was[i], "->", now[i])
		end
	end
	print(`\nservice points and stations: {#was} before, {#now} now, {changed} changed`)
end
