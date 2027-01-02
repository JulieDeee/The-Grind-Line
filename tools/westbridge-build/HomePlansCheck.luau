-- Checks HomePlans.luau on disk (SWAPPABLE_INTERIOR_STANDARD.md, section 6), and draws it.
--   lune run tools/westbridge-build/HomePlansCheck.luau [drawing.svg]
-- 1. Every spot, set and place is inside its room, off every other one and off every kept-clear area (a rug
--    lies flat: it may be under furniture and on a way through).
-- 2. Each wall's pieces and its openings add up to the whole wall; each floor covers its room.
-- 3. Windows, lights, the front door and the size are the ones in Residential.luau (what was built).
-- 4. Where a player arrives is clear of the front door's swing and straight before it, on the landing outside.
-- 5. Ids are short, unique and use the standard's names; the mirrored plan is the same, turned.
local fs = require("@lune/fs")
local process = require("@lune/process")
local luau = require("@lune/luau")
local HERE = "tools/westbridge-build/"
local HomePlans = require("../../src/shared/Config/HomePlans")

local bad, checks = {}, 0
local function check(ok, what)
	checks += 1
	if not ok then
		table.insert(bad, what)
	end
end
local function near(a, b)
	return math.abs(a - b) < 0.001
end
local function box(p) -- a place's rectangle
	return { x0 = p.x - p.w / 2, x1 = p.x + p.w / 2, z0 = p.z - p.d / 2, z1 = p.z + p.d / 2 }
end
local function shared(a, b)
	return math.max(0, math.min(a.x1, b.x1) - math.max(a.x0, b.x0))
		* math.max(0, math.min(a.z1, b.z1) - math.max(a.z0, b.z0))
end
local function area(r)
	return (r.x1 - r.x0) * (r.z1 - r.z0)
end
local function inside(r, rects)
	local s = 0
	for _, q in rects do
		s += shared(r, q)
	end
	return near(s, area(r))
end

local function checkPlan(plan, tag)
	local seen = {}
	for _, room in plan.rooms do
		local name = tag .. room.id
		check(not seen[room.id], name .. ": twice")
		seen[room.id] = true
		if room.paintsWith then
			local found = false
			for _, r in plan.rooms do
				found = found or r.id == room.paintsWith
			end
			check(found, name .. ": paints with a room that isn't there")
		end
		for i, r in room.rects do
			check(r.x1 > r.x0 and r.z1 > r.z0, name .. ": rectangle " .. i)
			for _, other in plan.rooms do
				for j, q in other.rects do
					if other ~= room or i ~= j then
						check(shared(r, q) < 0.001, name .. " overlaps " .. other.id)
					end
				end
			end
		end
		local ids, ground = {}, {}
		for _, list in { room.surfaces, room.lights, room.windows, room.sets, room.spots, room.decor } do
			for _, p in list do
				local full = room.id .. "." .. p.id
				check(not ids[p.id], tag .. full .. ": twice")
				ids[p.id] = true
				check(#full <= 32, tag .. full .. ": over 32 characters")
			end
		end
		for _, list in { room.sets, room.spots, room.decor } do
			for _, p in list do
				if p.w > 0 then
					table.insert(ground, { p = p, r = box(p) })
				else -- a decoration's point: on one of the room's walls, or on a piece that's there
					local ok = false
					if p.on then
						for _, q in room.spots do
							if q.id == p.on then
								local r = box(q)
								ok = p.x > r.x0 and p.x < r.x1 and p.z > r.z0 and p.z < r.z1
							end
						end
					else
						-- any frame (Props FRAMES: up to 4.5 wide, 4 high) on solid wall, across its pieces or not
						local filled = 0
						for _, s in room.surfaces do
							if s.group == "Walls" and s.faceX == p.faceX and s.faceZ == p.faceZ then
								local along, at =
									if s.faceX ~= 0 then p.z else p.x, if s.faceX ~= 0 then p.x else p.z
								for _, f in if near(at, s.at) then s.faces else {} do
									filled += math.max(
										0,
										math.min(f.a1, along + 2.25) - math.max(f.a0, along - 2.25)
									) * math.max(
										0,
										math.min(f.y1, p.height + 2) - math.max(f.y0, p.height - 2)
									)
								end
							end
						end
						ok = near(filled, 18)
					end
					check(ok, `{name}.{p.id}: not on a solid wall or its piece`)
				end
			end
		end
		for i, g in ground do
			check(inside(g.r, room.rects), `{name}.{g.p.id}: outside its room`)
			local flat = g.p.kind == "Rug"
			for j = i + 1, #ground do
				check(
					flat ~= (ground[j].p.kind == "Rug") or shared(g.r, ground[j].r) < 0.001,
					`{name}.{g.p.id} overlaps {ground[j].p.id}`
				)
			end
			for _, c in if flat then {} else room.clear do
				check(
					shared(g.r, c) < 0.001,
					`{name}.{g.p.id} stands in "{c.name}" by {string.format("%.2f", shared(g.r, c))}`
				)
			end
			check(g.p.faceX ^ 2 + g.p.faceZ ^ 2 == 1, `{name}.{g.p.id}: faces nowhere`)
		end
		for _, c in room.clear do
			check(inside(c, room.rects), `{name}: "{c.name}" leaves the room`)
		end
		local parts = 0
		for _, s in room.surfaces do
			if s.faces then
				for i, f in s.faces do
					check(
						f.a1 > f.a0 and f.y1 > f.y0 and f.y0 >= 0 and f.y1 <= room.height + 0.001,
						`{name}.{s.id}: piece {i}`
					)
				end
				if s.group == "Walls" then
					parts += #s.faces
				end
			else
				local a, b = 0, 0
				for _, r in s.rects do
					a += area(r)
				end
				for _, r in room.rects do
					b += area(r)
					check(inside(r, s.rects), `{name}.{s.id}: doesn't cover the room`)
				end
				check(a >= b - 0.001, `{name}.{s.id}: too small`)
				if s.id == "Floor" then
					parts += #s.rects
				end
			end
		end
		for _, win in room.windows do -- each stands on a wall of the room, in a gap of its size
			local ok = false
			for _, s in room.surfaces do
				if s.group == "Walls" and s.faceX == win.faceX and s.faceZ == win.faceZ then
					local along, at =
						if s.faceX ~= 0 then win.z else win.x, if s.faceX ~= 0 then win.x else win.z
					if near(at, s.at) then
						local a0, a1 = along - win.width / 2, along + win.width / 2
						local low, high = math.huge, -math.huge
						local cover = 0
						for _, f in s.faces do
							low, high = math.min(low, f.a0), math.max(high, f.a1)
							cover += math.max(0, math.min(f.a1, a1) - math.max(f.a0, a0)) * math.max(
								0,
								math.min(f.y1, win.head) - math.max(f.y0, win.sill)
							)
						end
						ok = ok or (a0 >= low and a1 <= high and cover < 0.001)
					end
				end
			end
			check(ok, `{name}.{win.id}: no gap for it in a wall`)
		end
		if tag == "" and room.height > 0 then
			print(
				string.format(
					"  %-9s %2d wall and floor parts, %d sets, %d spots, %d decorations, %d lights, %d windows",
					room.id,
					parts,
					#room.sets,
					#room.spots,
					#room.decor,
					#room.lights,
					#room.windows
				)
			)
		end
	end
end

-- What was built: the flats' numbers, run straight from Residential.luau
local src = fs.readFile(HERE .. "Residential.luau")
local from = assert(src:find("local AP = {", 1, true), "AP isn't in Residential.luau")
local to = select(2, assert(src:find("AP%.LIGHTS = %b{}", from)))
local AP = luau.load("local hex, rgb = tostring, tostring\n" .. src:sub(from, to) .. "\nreturn AP")()

local plan = HomePlans.PLANS.AP1
print("AP1")
checkPlan(plan, "")
checkPlan(HomePlans.mirror(plan), "mirrored ")
check(plan.width == AP.FW and plan.depth == AP.D, "AP1: not the built size")
local rooms = {}
for _, r in plan.rooms do
	rooms[r.id] = r
end
local function find(list, id)
	for _, p in list do
		if p.id == id then
			return p
		end
	end
	return nil
end
local built = 0
for _, side in
	{
		{ AP.FRONT, "z", plan.depth / 2 - AP.INNER },
		{ AP.END, "x", AP.INNER - plan.width / 2 },
		{ AP.BACK, "z", AP.INNER - plan.depth / 2 },
	}
do
	for _, o in side[1] do
		built += 1
		local win = find(rooms[o[5]].windows, "Window" .. o[6])
		local what = `{o[5]}.Window{o[6]}: not as built`
		if not win then
			check(false, what)
			continue
		end
		local mid = (o[1] + o[2]) / 2
		local along = if side[2] == "z" then win.x + plan.width / 2 else plan.depth / 2 - win.z
		check(
			near(along, mid)
				and near(win.width, o[2] - o[1])
				and near(win.sill, o[3])
				and near(win.head, o[4]),
			what
		)
		check(
			near(win[side[2]], side[3])
				and (win.door == true) == (o.door == true)
				and (win.frosted == true) == (o.frosted == true),
			what
		)
	end
end
local count = {}
for _, q in AP.LIGHTS do
	count[q[1]] = (count[q[1]] or 0) + 1
	local l = find(rooms[q[1]].lights, "CeilingLight" .. count[q[1]])
	check(
		l and near(l.x + plan.width / 2, q[2]) and near(plan.depth / 2 - l.z, q[3]) and l.range == q[4],
		`{q[1]} light {count[q[1]]}: not as built`
	)
end
do -- the front door is in the wall to the core, its leaf 4.2 long from that wall's inner face into the hall
	local a, mid = plan.arrive, plan.depth / 2 - (AP.ENTRY[1] + AP.ENTRY[2]) / 2
	local wall = plan.width / 2 - AP.INNER
	local body =
		{ x0 = a.inside.x - 1.5, x1 = a.inside.x + 1.5, z0 = a.inside.z - 1.5, z1 = a.inside.z + 1.5 }
	check(near(a.inside.z, mid) and near(a.outside.z, mid), "arriving: not straight before the front door")
	check(inside(body, rooms.Hall.clear), "arriving: not in the hall's way through")
	check(body.x1 <= wall - AP.DOOR.w, "arriving: in the front door's swing")
	local out = a.outside.x + plan.width / 2
	check(out >= AP.FW + 1.5 and out <= AP.CORE[2] - 1.5, "arriving: not on the landing")
	check(
		near(mid, math.clamp(mid, plan.depth / 2 - AP.LAND[2] + 1.5, plan.depth / 2 - AP.LAND[1] - 1.5)),
		"arriving: off the landing"
	)
end
local windows, lights = 0, 0
for _, r in plan.rooms do
	windows += #r.windows
	lights += #r.lights
end
check(windows == built, "AP1: a window that wasn't built")
check(lights == #AP.LIGHTS, "AP1: a light that wasn't built")
for id, home in HomePlans.HOMES do
	check(#id <= 24, id .. ": over 24 characters")
	check(HomePlans.PLANS[home.plan] ~= nil, id .. ": no such plan")
	check(HomePlans.forHome(id) ~= nil, id)
end
for _, id in
	{ "LindenApartmentsA1", "LindenCourt07", "WillowCrescent1", "WillowCrescent2", "WillowCrescent3" }
do
	check(HomePlans.HOMES[id] == nil, id .. ": a customer lives there, never for sale")
end
-- turned twice, it's itself again
local again = HomePlans.mirror(HomePlans.mirror(plan))
local function same(a, b)
	if type(a) == "number" and type(b) == "number" then
		return near(a, b)
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not same(v, b[k]) then
			return false
		end
	end
	return true
end
check(same(plan, again) and same(again, plan), "AP1: mirroring twice changes it")

print(`{checks} checks, {#bad} wrong`)
for _, b in bad do
	print("  WRONG " .. b)
end

-- The drawing, at sheet 31's scale and place, so the two can be laid side by side
local out = process.args[1]
if out then
	local S, OX, OY = 15, 80, 205
	local svg = {}
	local function add(s, ...)
		table.insert(svg, string.format(s, ...))
	end
	local function X(x)
		return OX + (x + plan.width / 2) * S
	end
	local function Y(z)
		return OY + (plan.depth / 2 - z) * S
	end
	local function draw(r, style)
		add(
			'<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" %s/>',
			X(r.x0),
			Y(r.z1),
			(r.x1 - r.x0) * S,
			(r.z1 - r.z0) * S,
			style
		)
	end
	local function text(x, y, size, s, style)
		add(
			'<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="middle" dominant-baseline="central" stroke="#fff" stroke-width="3" paint-order="stroke" %s>%s</text>',
			x,
			y,
			size,
			style or 'fill="#1d1d1d"',
			s
		)
	end
	add(
		'<svg xmlns="http://www.w3.org/2000/svg" width="1060" height="830" font-family="Segoe UI, Arial"><rect width="1060" height="830" fill="#fff"/>'
	)
	add(
		'<text x="24" y="34" font-size="22" font-weight="800">Block A\'s flat: every room and place, from HomePlans</text>'
	)
	add(
		'<text x="24" y="56" font-size="13" fill="#555">The balcony side at the top, studs. Drawn from the list itself, at sheet 31\'s scale.</text>'
	)
	draw({ x0 = -18.5, x1 = 18.5, z0 = -18.5, z1 = 18.5 }, 'fill="#3a3a3a"')
	for _, r in plan.rooms do
		for _, s in r.surfaces do
			if s.id == "Floor" then
				for _, q in s.rects do
					draw(
						q,
						if r.id == "Bathroom"
							then 'fill="#e3edf0"'
							elseif r.id == "Bedroom1" then 'fill="#f0e6d6"'
							else 'fill="#f4efe4"'
					)
				end
			end
		end
		if r.id == "Balcony" then
			draw(r.rects[1], 'fill="#e6edf0" stroke="#777" stroke-dasharray="3 2"')
		end
	end
	for _, r in plan.rooms do
		for _, c in r.clear do
			draw(c, 'fill="#8fc98f" opacity="0.28"')
		end
		for _, s in r.surfaces do
			if s.group == "Walls" then
				for _, f in s.faces do
					if f.y0 <= 3 and f.y1 >= 3 then
						if s.faceX ~= 0 then
							add(
								'<line x1="%.1f" x2="%.1f" y1="%.1f" y2="%.1f" stroke="#c0392b" stroke-width="2.5"/>',
								X(s.at),
								X(s.at),
								Y(f.a0),
								Y(f.a1)
							)
						else
							add(
								'<line x1="%.1f" x2="%.1f" y1="%.1f" y2="%.1f" stroke="#c0392b" stroke-width="2.5"/>',
								X(f.a0),
								X(f.a1),
								Y(s.at),
								Y(s.at)
							)
						end
					end
				end
			end
		end
	end
	for _, r in plan.rooms do
		for _, list in { r.sets, r.spots, r.decor } do
			for _, p in list do
				if p.w > 0 then
					local set = list == r.sets
					draw(
						box(p),
						if set
							then 'fill="#f3dcc0" stroke="#a0622d"'
							elseif p.proposed then 'fill="#efe3f5" stroke="#7a4b9a" stroke-dasharray="3 2"'
							else 'fill="#dce8f5" stroke="#2F6FB0"'
					)
					text(X(p.x), Y(p.z), 8.5, p.id)
					add(
						'<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#333" stroke-width="2"/>',
						X(p.x + p.faceX * p.w / 2),
						Y(p.z + p.faceZ * p.d / 2),
						X(p.x + p.faceX * (p.w / 2 + 0.7)),
						Y(p.z + p.faceZ * (p.d / 2 + 0.7))
					)
				else
					add(
						'<rect x="%.1f" y="%.1f" width="8" height="8" fill="#7a4b9a"/>',
						X(p.x) - 4,
						Y(p.z) - 4
					)
				end
			end
		end
		for _, l in r.lights do
			add('<circle cx="%.1f" cy="%.1f" r="6" fill="#f6dc8c" stroke="#a58425"/>', X(l.x), Y(l.z))
		end
		for _, win in r.windows do
			local dx, dz =
				if win.faceZ ~= 0 then win.width / 2 else 0.3, if win.faceX ~= 0 then win.width / 2 else 0.3
			local cx, cz = win.x - win.faceX * 0.5, win.z - win.faceZ * 0.5
			draw(
				{ x0 = cx - dx, x1 = cx + dx, z0 = cz - dz, z1 = cz + dz },
				if win.door then 'fill="#a0522d"' else 'fill="#8fb3c9"'
			)
		end
	end
	for i, k in
		{
			{ "#dce8f5", "a furniture spot (approved)" },
			{ "#f3dcc0", "a fixed fitting: kitchen, laundry, bathroom" },
			{ "#efe3f5", "a new place, still to be checked and shown (dots: pictures)" },
			{ "#c5e2c5", "always kept clear" },
			{ "#c0392b", "a wall to paint, cut round doors and windows" },
			{ "#f6dc8c", "a light" },
		}
	do
		add(
			'<rect x="690" y="%d" width="16" height="16" fill="%s" stroke="#777"/><text x="716" y="%d" font-size="13" dominant-baseline="central">%s</text>',
			190 + i * 28,
			k[1],
			198 + i * 28,
			k[2]
		)
	end
	add("</svg>")
	fs.writeFile(out, table.concat(svg, "\n"))
	print("drawn: " .. out)
end
if #bad > 0 then
	process.exit(1)
end
