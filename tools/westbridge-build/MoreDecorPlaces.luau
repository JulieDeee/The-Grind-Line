-- More decorating places that would fit in flat A2 (plan AP1), for Julie's visit. IDEAS ONLY: nothing
-- here is in HomePlans, and nothing reads this file. docs/world/FLAT_A_MORE_PLACES.md is the list in words.
--   lune run tools/westbridge-build/MoreDecorPlaces.luau [drawing.svg]
-- In the plan drawings' terms: lx across from the end wall, lz back from the front wall's outer face.
-- Checks every idea against HomePlans: on a solid wall, off the doors and their open leaves, the
-- windows, the ways through, the furniture and each other. Then draws them on the flat's own sheet.
local fs = require("@lune/fs")
local process = require("@lune/process")
local HomePlans = require("../../src/shared/Config/HomePlans")
local plan = HomePlans.PLANS.AP1
local W, D = plan.width, plan.depth

-- Pictures: any frame fits (4.5 wide, 4 high). `on` the wall's plane, `at` along it, `up` its middle.
-- `moves`: an existing place that would shift for it, and to where.
local IDEAS = {
	{ n = 1, room = "Living", what = "Rug, under the sofa and TV", flat = true, r = { 1.2, 13.2, 2.2, 13.2 } },
	{ n = 2, room = "Living", what = "Armchair, by the front window", r = { 19, 23, 1.2, 5.2 }, tall = 3.45, low = true },
	{ n = 3, room = "Living", what = "Bookshelf, beside the TV", r = { 11, 15.4, 14.1, 15.6 }, tall = 8.6, moves = "Living.Picture1", to = { 18.2, 15.6 } },
	{ n = 4, room = "Living", what = "Floor lamp, end of the TV wall", r = { 21.4, 23.8, 13.1, 15.5 }, tall = 7.2 },
	{ n = 5, room = "Living", what = "Second picture, dining end, left", way = "right", on = 23.6, at = 30.9, up = 6.5, moves = "Living.Picture2", to = { 23.6, 25.9 } },
	{ n = 6, room = "Living", what = "Second picture, dining end, right", way = "left", on = 36, at = 30.9, up = 6.5, moves = "Living.Picture3", to = { 36, 25.9 } },
	{ n = 7, room = "Living", what = "Centerpiece on the dining table", top = "DiningTable" },
	{ n = 8, room = "Bedroom1", what = "Picture over the chest", way = "right", on = 1, at = 21.3, up = 8.6 },
	{ n = 9, room = "Bedroom1", what = "Picture beside the bed", way = "left", on = 14, at = 28, up = 7.5 },
	{ n = 10, room = "Bedroom1", what = "Picture over the dressing table", way = "back", on = 16, at = 7.9, up = 7 },
	{ n = 11, room = "Bedroom1", what = "Rug, under the bed", flat = true, r = { 1.5, 13.5, 22.4, 33.4 } },
	{ n = 12, room = "Bathroom", what = "Picture facing the basin", way = "left", on = 23.2, at = 29, up = 7 },
	{ n = 13, room = "Living", what = "Floor plant, dining corner (new)", r = { 33.4, 35.8, 33.4, 35.8 }, tall = 6, new = true },
	{ n = 14, room = "Bedroom1", what = "Floor plant, by the bed (new)", r = { 1, 3.1, 33.6, 35.7 }, tall = 5, new = true },
}
-- the room doors' leaves, open (Residential.luau, roomDoor): lx0, lx1, lz0, lz1
local LEAVES = { Bedroom1 = { 10.6, 14, 16.9, 17.3 }, Bathroom = { 22.4, 22.8, 21.8, 25.2 } }
-- how high each piece reaches, the tallest of the three looks (Props) and the samples; a picture hangs above it
local TOPS = { Sofa = 4.2, TV = 6.2, Bed = 6.5, SideTable = 4.6, Wardrobe1 = 8.4, Wardrobe2 = 8.4, DressingTable = 3.6, Chest = 5.6, DiningTable = 3.4, Basin = 7.4, Toilet = 3, Bath = 2 }

local WAY = { front = { 0, 1 }, back = { 0, -1 }, left = { -1, 0 }, right = { 1, 0 } }
local checks, bad = 0, {}
local function check(ok, what)
	checks += 1
	if not ok then table.insert(bad, what) end
end
local function rect(r) return { x0 = r[1] - W / 2, x1 = r[2] - W / 2, z0 = D / 2 - r[4], z1 = D / 2 - r[3] } end
local function box(p) return { x0 = p.x - p.w / 2, x1 = p.x + p.w / 2, z0 = p.z - p.d / 2, z1 = p.z + p.d / 2 } end
local function shared(a, b)
	return math.max(0, math.min(a.x1, b.x1) - math.max(a.x0, b.x0)) * math.max(0, math.min(a.z1, b.z1) - math.max(a.z0, b.z0))
end
local rooms = {}
for _, r in plan.rooms do rooms[r.id] = r end

-- every picture as it would then hang: the approved six where they'd be, and the new ones
local pictures = {}
local function hang(name, room, fx, fz, x, z, up)
	table.insert(pictures, { name = name, room = room, fx = fx, fz = fz, at = if fx ~= 0 then x else z, along = if fx ~= 0 then z else x, up = up })
end
for _, room in plan.rooms do
	for _, d in room.decor do
		if d.kind == "Wall" then
			local x, z = d.x, d.z
			for _, i in IDEAS do
				if i.moves == room.id .. "." .. d.id then x, z = i.to[1] - W / 2, D / 2 - i.to[2] end
			end
			hang(room.id .. "." .. d.id, room, d.faceX, d.faceZ, x, z, d.height)
		end
	end
end
for _, i in IDEAS do
	if i.way then
		local f = WAY[i.way]
		local lx, lz = if f[1] ~= 0 then i.on else i.at, if f[1] ~= 0 then i.at else i.on
		hang("idea " .. i.n, rooms[i.room], f[1], f[2], lx - W / 2, D / 2 - lz, i.up)
	end
end
local function besideWall(p, r, reach) -- a floor rectangle against a picture's stretch of wall
	local a0, a1 = if p.fx ~= 0 then r.z0 else r.x0, if p.fx ~= 0 then r.z1 else r.x1
	local b0, b1 = if p.fx ~= 0 then r.x0 else r.z0, if p.fx ~= 0 then r.x1 else r.z1
	return math.min(a1, p.along + 2.25) - math.max(a0, p.along - 2.25) > 0.01 and b0 < p.at + reach and b1 > p.at - reach
end
for k, p in pictures do
	-- the wall's pieces are cut round its openings: together they must fill the picture's whole 4.5 x 4
	local filled = 0
	for _, s in p.room.surfaces do
		if s.group == "Walls" and s.faceX == p.fx and s.faceZ == p.fz and math.abs(s.at - p.at) < 0.001 then
			for _, f in s.faces do
				filled += math.max(0, math.min(f.a1, p.along + 2.25) - math.max(f.a0, p.along - 2.25))
					* math.max(0, math.min(f.y1, p.up + 2) - math.max(f.y0, p.up - 2))
			end
		end
	end
	check(math.abs(filled - 18) < 0.001, p.name .. ": not on a solid wall")
	for j = k + 1, #pictures do
		local q = pictures[j]
		if q.room == p.room and q.fx == p.fx and q.fz == p.fz and math.abs(q.at - p.at) < 0.001 then
			check(math.abs(q.along - p.along) >= 4.8, `{p.name} and {q.name}: closer than 0.3`)
		end
	end
	for _, list in { p.room.sets, p.room.spots } do
		for _, g in list do
			local b = box(g)
			if g.id == "Bed" and p.fx ~= 0 then b.z1 = b.z0 + 1.5 end -- beside a bed, only the headboard is tall
			if besideWall(p, b, 1) then check((TOPS[g.id] or 99) <= p.up - 2, `{p.name}: behind {g.id}`) end
		end
	end
	for _, i in IDEAS do
		if i.r and not i.flat and i.room == p.room.id and besideWall(p, rect(i.r), 1) then
			check(i.tall <= p.up - 2, `{p.name}: behind idea {i.n}`)
		end
	end
	local leaf = LEAVES[p.room.id]
	if leaf then check(not besideWall(p, rect(leaf), 1.2), p.name .. ": behind the open door") end
end
for k, i in IDEAS do
	local room = rooms[i.room]
	if i.top then
		local found = false
		for _, s in room.spots do found = found or s.id == i.top end
		check(found, `idea {i.n}: nothing to stand on`)
	elseif i.r then
		local r = rect(i.r)
		local s = 0
		for _, q in room.rects do s += shared(r, q) end
		check(math.abs(s - (r.x1 - r.x0) * (r.z1 - r.z0)) < 0.001, `idea {i.n}: outside its room`)
		if not i.flat then -- a rug lies flat: it may be under furniture and on a way through
			for _, list in { room.sets, room.spots, room.clear } do
				for _, g in list do
					local other = if g.w then box(g) else g
					check(shared(r, other) < 0.001, `idea {i.n}: on {g.id or g.name}`)
				end
			end
			for j = k + 1, #IDEAS do
				local o = IDEAS[j]
				if o.r and not o.flat then check(shared(r, rect(o.r)) < 0.001, `ideas {i.n} and {o.n} overlap`) end
			end
			for _, win in room.windows do
				local p = { fx = win.faceX, at = if win.faceX ~= 0 then win.x else win.z }
				local a = if win.faceX ~= 0 then win.z else win.x
				local a0, a1 = if win.faceX ~= 0 then r.z0 else r.x0, if win.faceX ~= 0 then r.z1 else r.x1
				local b0, b1 = if win.faceX ~= 0 then r.x0 else r.z0, if win.faceX ~= 0 then r.x1 else r.z1
				local front = math.min(a1, a + win.width / 2) - math.max(a0, a - win.width / 2) > 0.01 and b0 < p.at + 3 and b1 > p.at - 3
				-- a low piece may stand before a window, no higher than the sofa does (4.2)
				if front then check(i.tall <= win.sill or (i.low and i.tall <= 4.2), `idea {i.n}: in front of {win.id}`) end
			end
		end
	end
end
print(`{#IDEAS} ideas, {checks} checks, {#bad} wrong`)
for _, b in bad do print("  WRONG " .. b) end

local out = process.args[1]
if out then
	local made = process.exec("lune", { "run", "tools/westbridge-build/HomePlansCheck.luau", out })
	assert(made.ok, made.stderr)
	local svg = fs.readFile(out)
	local function swap(a, b)
		local s, e = svg:find(a, 1, true)
		assert(s, a)
		svg = svg:sub(1, s - 1) .. b .. svg:sub(e + 1)
	end
	swap('width="1060" height="830"', 'width="1160" height="830"')
	swap('<rect width="1060"', '<rect width="1160"')
	swap("Block A's flat: every room and place, from HomePlans", "Condo A2: where more decorating places would fit")
	swap("The balcony side at the top, studs. Drawn from the list itself, at sheet 31's scale.", "The balcony side is at the top. Purple squares are the six places it has now. Orange numbers are ideas; nothing is decided or built.")
	swap("a new place, still to be checked and shown (dots: pictures)", "a place it has now (squares: pictures and the chest top)")
	local add = {}
	local function px(lx) return 80 + lx * 15 end
	local function py(lz) return 205 + lz * 15 end
	local function badge(x, y, n)
		table.insert(add, `<circle cx="{x}" cy="{y}" r="11" fill="#d9541e" stroke="#fff" stroke-width="2"/><text x="{x}" y="{y}" fill="#fff" font-size="12" font-weight="800" text-anchor="middle" dominant-baseline="central">{n}</text>`)
	end
	for i, idea in IDEAS do
		local x, y
		if idea.r then
			local r = idea.r
			table.insert(add, `<rect x="{px(r[1])}" y="{py(r[3])}" width="{(r[2] - r[1]) * 15}" height="{(r[4] - r[3]) * 15}" fill="#d9541e" fill-opacity="{if idea.flat then 0.07 else 0.3}" stroke="#d9541e" stroke-width="2" {if idea.flat then 'stroke-dasharray="7 4"' else ""}/>`)
			x, y = px((r[1] + r[2]) / 2), py((r[3] + r[4]) / 2)
			if idea.n == 1 then x, y = px(9.5), py(8.4) elseif idea.n == 11 then x, y = px(4.4), py(29) end
		elseif idea.top then
			x, y = px(29.8), py(28) - 9
		else
			local f = WAY[idea.way]
			local cx, cy = if f[1] ~= 0 then idea.on else idea.at, if f[1] ~= 0 then idea.at else idea.on
			local w, h = if f[1] ~= 0 then 0.4 else 4.5, if f[1] ~= 0 then 4.5 else 0.4
			table.insert(add, `<rect x="{px(cx - w / 2)}" y="{py(cy - h / 2)}" width="{w * 15}" height="{h * 15}" fill="#d9541e"/>`)
			x, y = px(cx + f[1] * 1), py(cy - f[2] * 1)
		end
		badge(x, y, idea.n)
		local ly = 392 + i * 27
		badge(700, ly, idea.n)
		table.insert(add, `<text x="720" y="{ly}" font-size="13.5" dominant-baseline="central">{idea.what}{if idea.moves then "; the picture there slides over" else ""}</text>`)
	end
	swap("</svg>", table.concat(add, "\n") .. "\n</svg>")
	fs.writeFile(out, svg)
	print("drawn: " .. out)
end
if #bad > 0 then process.exit(1) end
