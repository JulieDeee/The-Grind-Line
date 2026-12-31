-- (FOR PLANNING, Julie, 2026-12-30) The plan drawing of the T&L Academy's open rooms: today and proposed, both
-- floors, every piece where the builder puts it (academy-rooms.luau runs this). Nothing in the game reads it.
return function(T: any, NEW: string, folder: string, before: string)
	local S, W, D, X0, Z0 = 11.5, 48, 44, -695, -876
	local PW, PH, GAP, TOP = W * S, D * S, 34, 118 -- (the third column holds the key)
	local out: { string } = {}
	local function add(s: string) table.insert(out, s) end
	local function esc(s: string): string return (s:gsub("&", "&amp;"):gsub("<", "&lt;")) end
	local function text(x: number, y: number, s: string, size: number, extra: string?)
		add(string.format('<text x="%.1f" y="%.1f" font-size="%g" %s>%s</text>', x, y, size, extra or "", esc(s)))
	end
	local WALL = { Wall = true, Panels = true, Partition = true, Core = true, Lining = true, DockWall = true }
	local function hex(c: any, mix: number): string
		local function v(k: number) return math.floor((k + (1 - k) * mix) * 255 + 0.5) end
		return string.format("#%02x%02x%02x", v(c.R), v(c.G), v(c.B))
	end
	local function panel(col: number, row: number, model: any, y: number, title: string, sub: string, labels: { any }, sizes: { any }, tags: { any }?)
		local ox, oy = 20 + col * (PW + GAP), TOP + row * (PH + 78)
		local function px(x: number) return ox + (x - X0) * S end
		local function pz(z: number) return oy + (z - Z0) * S end
		text(ox, oy - 26, title, 17, 'font-weight="700"')
		text(ox, oy - 8, sub, 13, 'fill="#555"')
		add(string.format('<clipPath id="c%d%d"><rect x="%.1f" y="%.1f" width="%.1f" height="%.1f"/></clipPath><g clip-path="url(#c%d%d)">', col, row, ox, oy, PW, PH, col, row))
		add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#dcdcd8"/>', ox, oy, PW, PH))
		local list = {}
		for _, p in T.parts(model) do
			local b = T.box(p)
			local floor = b.y1 <= y + 0.12 and b.y1 > y - 0.02 and b.x1 - b.x0 > 0.4
			local cut = b.y0 < y + 4.4 and b.y1 > y + 0.25
			if p.Transparency < 1 and (floor or cut) and b.z0 < Z0 + D then table.insert(list, { p = p, b = b, floor = floor, wall = WALL[p.Name] ~= nil or p.Material.Name == "Glass" and p.Name == "Glass", glass = p.Name == "Glass" }) end
		end
		table.sort(list, function(a, b)
			if a.floor ~= b.floor then return a.floor end
			if a.wall ~= b.wall then return b.wall end
			if a.glass ~= b.glass then return b.glass end
			return a.b.y1 < b.b.y1
		end)
		for _, e in list do
			local p, b = e.p, e.b
			local fill, more = hex(p.Color, 0.12), 'stroke="#00000055" stroke-width="0.6"'
			if e.floor then more = "" end
			if e.wall and not e.glass then fill, more = "#2f3338", "" end
			if p.Material.Name == "Glass" then fill, more = "#7fb2d8", 'fill-opacity="0.75"' end
			if p.Name == "Screen" then fill = "#1b6e52" end
			local c = p.CFrame
			if math.abs(c.UpVector.Y) > 0.99 and p:IsA("Part") and p.Shape.Name == "Block" then
				local pts = {}
				for _, q in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
					local v = c * T.rbx.Vector3.new(q[1] * p.Size.X / 2, 0, q[2] * p.Size.Z / 2)
					table.insert(pts, string.format("%.1f,%.1f", px(v.X), pz(v.Z)))
				end
				add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(pts, " "), fill, more))
			elseif p:IsA("Part") and p.Shape.Name ~= "Block" then
				add(string.format('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s" %s/>', px((b.x0 + b.x1) / 2), pz((b.z0 + b.z1) / 2), (b.x1 - b.x0) / 2 * S, (b.z1 - b.z0) / 2 * S, fill, more))
			else
				add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', px(b.x0), pz(b.z0), (b.x1 - b.x0) * S, (b.z1 - b.z0) * S, fill, more))
			end
		end
		add("</g>")
		for _, l in labels do
			text(px(l[1]), pz(l[2]), l[3], l[4] or 14, 'text-anchor="middle" font-weight="600" stroke="#fff" stroke-width="3.5" paint-order="stroke"')
		end
		-- a measured clear way: { x0, z0, x1, z1, words }
		for _, m in sizes do
			local ax, ay, bx, by = px(m[1]), pz(m[2]), px(m[3]), pz(m[4])
			add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#c2185b" stroke-width="2.2" marker-start="url(#a)" marker-end="url(#a)"/>', ax, ay, bx, by))
			local across = math.abs(m[4] - m[2]) < 0.01
			text((ax + bx) / 2 + (if across then 0 else 9), (ay + by) / 2 + (if across then -7 else 5), m[5], 14, `text-anchor="{if across then "middle" else "start"}" font-weight="700" fill="#c2185b" stroke="#fff" stroke-width="3.5" paint-order="stroke"`)
		end
		-- { x, z, "S" stays, "M" moves, "N" new, "O" comes out }
		for _, t in tags or {} do
			local colour = ({ S = "#3d6fb5", M = "#1f8a5b", N = "#8a4fbf", O = "#d1342f" })[t[3] ]
			add(string.format('<circle cx="%.1f" cy="%.1f" r="%d" fill="%s" stroke="#fff" stroke-width="1.5"/>', px(t[1]), pz(t[2]), if t[4] then 11 else 6, colour))
			if t[4] then text(px(t[1]), pz(t[2]) + 4.5, tostring(t[4]), 13, 'text-anchor="middle" font-weight="700" fill="#fff"') end
		end
		add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="none" stroke="#222"/>', ox, oy, PW, PH))
	end
	local old, open = T.build(before), T.build(NEW, "wood")
	local lobby = { -657, -851, "Lobby" }
	local rest = { { -672.5, -845.5, "Restroom", 12 }, { -672.5, -837, "Restroom", 12 } }
	local office = { { -672.5, -843.4, "Office", 12 }, { -672.5, -835, "Office", 12 } }
	local hall = { -656, -851, "Hall and lounge" }
	local function with(...: any): { any }
		local all = {}
		for _, list in { ... } do
			for _, l in list do table.insert(all, l) end
		end
		return all
	end
	-- today, each piece marked with what becomes of it (12 of the briefing's 20 chairs and 10 of the 18 upstairs go)
	local tagsDown, tagsUp = {}, {}
	for c, x in { -686.5, -682, -677.5, -673 } do
		for r = 0, 4 do table.insert(tagsDown, { x, -871.5 + r * 3.5, "O" }) end
		local _ = c
	end
	for _, t in {
		{ -692.8, -864, "M", 1 }, { -690.9, -856.3, "M", 2 }, { -692.7, -843, "M", 3 }, { -692.7, -836.6, "M", 4 }, { -684.5, -845, "M", 5 }, { -684.5, -837.4, "M", 5 }, { -679.6, -834.6, "O", 6 },
	} do table.insert(tagsDown, t) end
	for _, t in {
		{ -686, -871, "M", 7 }, { -680, -871, "M", 8 }, { -674, -871, "O", 9 }, { -671.4, -874.2, "M", 10 }, { -687, -838, "M", 11 }, { -682, -838, "M", 11 },
		{ -692.8, -864, "M", 12 }, { -692.8, -845, "M", 13 },
	} do table.insert(tagsUp, t) end
	panel(0, 0, old, 0.8, "DOWNSTAIRS TODAY", "Red comes out, only with Julie's yes; green moves", with({ lobby }, rest), { { -684.5, -852.75, -684.5, -850.25, "2.5" } }, tagsDown)
	panel(1, 0, open, 0.8, "DOWNSTAIRS: THE CLASSROOM, ALSO THE BRIEFING ROOM", "Two rows of four facing one screen; four computers and the simulator in the south end", with({ lobby, { -681, -852.4, "Classroom" } }, rest), { { -667, -858.25, -667, -850.25, "8" }, { -667.5, -863, -673.7, -863, "6.2" }, { -677.8, -861.6, -683.7, -861.6, "6" }, { -687.8, -863, -693.9, -863, "6.1" }, { -681, -874.9, -681, -868.9, "6" }, { -678.4, -844, -689.6, -844, "11" } }, {
		{ -668.1, -870.6, "M", 2 }, { -674.8, -868, "M", 11 }, { -684.8, -868, "M", 11 }, { -668.4, -860, "M", 1 }, { -692.7, -848, "M", 7 }, { -682.1, -833.3, "M", 10 }, { -687, -833.3, "M", 12 }, { -678.9, -840, "M", 13 },
	})
	panel(0, 1, old, 15.8, "UPSTAIRS TODAY", "", with({ hall }, office), { { -684.5, -852.75, -684.5, -850.25, "2.5" } }, tagsUp)
	panel(1, 1, open, 15.8, "UPSTAIRS: THE STAFF BREAK ROOM", "Purple is new here", with({ hall, { -681, -857, "Break room" } }, office), { { -667, -858.25, -667, -850.25, "8" }, { -673.8, -866, -688, -866, "14" }, { -678.4, -844.6, -688.6, -844.6, "10" }, { -691, -870.6, -691, -857.5, "13" } }, {
		{ -692.8, -873.7, "M", 8 }, { -691.2, -854.9, "M", 5 }, { -691.2, -843.6, "M", 5 }, { -692.9, -834, "M", 4 }, { -688.7, -834, "N", 14 }, { -683.4, -834, "M", 3 }, { -680, -834, "N", 15 }, { -670.6, -873.6, "N", 16 }, { -676.4, -873.7, "N", 17 }, { -668.6, -861.9, "N", 17 }, { -673, -850.9, "N", 18 },
	})
	-- the key
	local kx, ky = 20 + 2 * (PW + GAP), TOP
	local y = ky + 4
	local function line(s: string, bold: boolean?, colour: string?, n: any?)
		if colour then
			add(string.format('<circle cx="%.1f" cy="%.1f" r="11" fill="%s"/>', kx + 11, y - 5, colour))
			if n then text(kx + 11, y - 0.5, tostring(n), 13, 'text-anchor="middle" font-weight="700" fill="#fff"') end
		end
		text(if colour then kx + 32 else kx, y, s, if bold then 17 else 15, if bold then 'font-weight="700"' else nil)
		y += if bold then 30 else 27
	end
	local G, R, P = "#1f8a5b", "#d1342f", "#8a4fbf"
	line("What moves", true)
	line("Screen, Today's briefing: to the lobby's wall", false, G, 1)
	line("Lectern: beside it", false, G, 2)
	line("Microwave: up, on the new kitchenette", false, G, 3)
	line("Fridge: up, under its counter", false, G, 4)
	line("Two tables with their chairs: up, by the windows", false, G, 5)
	line("Driving desk, 4 computers, 4 chairs: down", false, G, 7)
	line("Driving desk with 4 chairs: the counter at the windows", false, G, 8)
	line("Driving simulator: down, in the south end's corner", false, G, 10)
	line("Two forklift desks: down, the class's two rows, 8 chairs", false, G, 11)
	line("Screen, Class A city route: down, over the simulator", false, G, 12)
	line("Screen, Forklift safety: down, between its posters", false, G, 13)
	line("The five posters come down too")
	y += 14
	line("What would come out, only with Julie's yes", true)
	line("22 chairs: the 20 briefing chairs and 2 from upstairs", false, R)
	line("One driving desk and 8 computers", false, R, 9)
	line("Red vending machine: a real one takes its place (15)", false, R, 6)
	line("The old kitchenette counter: the new one takes its place")
	y += 14
	line("What is new upstairs", true)
	line("Kitchenette: sink, coffee brewer, cabinets, tiles", false, P, 14)
	line("Vending machine, from the game's library", false, P, 15)
	line("Sofa, two armchairs, low table, rug", false, P, 16)
	line("Two plants", false, P, 17)
	line("Staff notice board, on the offices' wall", false, P, 18)
	y += 14
	line("What stays", true)
	line("Restrooms, offices, lounge, lift, stair, windows")
	line("The front counter, moved 2 north so the way past is 8 wide")
	y += 14
	line("Both rooms", true)
	line("No hallway: the way in from the lobby is 8 wide")
	line("One floor you can see dirt on: oak or grey vinyl")
	line("Two steel beams under the ceiling, no columns")
	y += 8
	text(kx, y, "Pink: clear width in studs (a player is about 2 wide). North is up.", 13, 'fill="#c2185b"')
	local TW, TH = 40 + 3 * PW + 2 * GAP, TOP + 2 * PH + 78 + 24
	local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><defs><marker id="a" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="#c2185b"/></marker></defs><rect width="%d" height="%d" fill="#fff"/><text x="20" y="34" font-size="24" font-weight="700">T&amp;L Academy: the classroom downstairs, the break room upstairs (proposed)</text><text x="20" y="58" font-size="14" fill="#555">Drawn from the builder itself, 2026-12-30. Nothing in the map has changed yet.</text>', TW, TH, TW, TH, TW, TH)
	T.fs.writeFile(folder .. "/48-academy-open-rooms.svg", head .. table.concat(out, "\n") .. "</svg>")
	print("48-academy-open-rooms.svg", TW, TH)
end
