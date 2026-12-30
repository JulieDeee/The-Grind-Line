-- (FOR PLANNING, Julie, 2026-12-30) The plan drawing of the T&L Academy's open rooms: today and proposed, both
-- floors, every piece where the builder puts it (academy-rooms.luau runs this). Nothing in the game reads it.
return function(T: any, NEW: string, folder: string, before: string)
	local S, W, D, X0, Z0 = 11.5, 48, 44, -695, -876
	local PW, PH, GAP, TOP = W * S, D * S, 34, 118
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
	local function panel(col: number, row: number, model: any, y: number, title: string, sub: string, labels: { any }, sizes: { any })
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
			local floor = b.y1 <= y + 0.06 and b.y1 > y - 0.02 and b.x1 - b.x0 > 0.4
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
		add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="none" stroke="#222"/>', ox, oy, PW, PH))
	end
	local old, open, eight = T.build(before), T.build(NEW, 0, "wood"), T.build(NEW, 8, "wood")
	local lobby = { -657, -851, "Lobby" }
	local rest = { { -672.5, -845.5, "Restroom", 12 }, { -672.5, -837, "Restroom", 12 } }
	local office = { { -672.5, -843.4, "Office", 12 }, { -672.5, -835, "Office", 12 } }
	local function with(...: any): { any }
		local all = {}
		for _, list in { ... } do
			for _, l in list do table.insert(all, l) end
		end
		return all
	end
	panel(0, 0, old, 0.8, "DOWNSTAIRS TODAY", "Briefing room, hallway and break room", with({ lobby, { -680, -872.6, "Briefing room" }, { -686, -841.3, "Break room" } }, rest), { { -684.5, -852.75, -684.5, -850.25, "2.5" }, { -668.6, -858, -672.1, -858, "3.5" } })
	panel(1, 0, open, 0.8, "DOWNSTAIRS: THE CLASSROOM (recommended)", "Desks along the walls, the middle open. The 20 loose briefing chairs come out", with({ lobby, { -683, -855, "Classroom" }, { -686.2, -841, "Forklift end", 12 } }, rest), { { -667, -858.25, -667, -850.25, "8" }, { -667.6, -863, -689.6, -863, "22" }, { -673.5, -870.6, -673.5, -850.35, "20" }, { -682.7, -845, -689.6, -845, "6.9" } })
	panel(2, 0, eight, 0.8, "THE SAME WITH 8 BRIEFING CHAIRS", "12 of the 20 come out", with({ lobby, { -686.2, -841, "Forklift end", 12 } }, rest), { { -667, -858.25, -667, -850.25, "8" }, { -675.5, -860.5, -681.7, -860.5, "6.2" }, { -683.5, -858.4, -689.6, -858.4, "6.1" }, { -682.7, -845, -689.6, -845, "6.9" } })
	local hall = { -656, -851, "Hall and lounge" }
	panel(0, 1, old, 15.8, "UPSTAIRS TODAY", "Two classrooms and a hallway", with({ hall, { -680, -872.8, "Driving classroom" }, { -686, -833.6, "Forklift classroom", 12 } }, office), { { -684.5, -852.75, -684.5, -850.25, "2.5" }, { -678.8, -866.2, -682.7, -866.2, "3" } })
	panel(1, 1, open, 15.8, "UPSTAIRS: THE BREAK ROOM", "The kitchenette, fridge, vending machine and both tables come up", with({ hall, { -680, -860.5, "Break room" } }, office), { { -667, -858.25, -667, -850.25, "8" }, { -678.6, -871.8, -688.4, -871.8, "9.8" }, { -678.3, -843.5, -691.3, -843.5, "13" } })
	-- the key
	local kx, ky = 20 + 2 * (PW + GAP), TOP + PH + 78
	text(kx, ky + 6, "What changes", 17, 'font-weight="700"')
	for i, s in {
		"• Both hallways go. The way in from the lobby is 8 wide.",
		"• The driving and forklift desks, the simulator, the screens",
		"   and the posters come down; the break room goes up.",
		"• One floor you can see dirt on: oak or grey vinyl.",
		"• Two steel beams under each ceiling carry the floor above.",
		"   No columns to sweep round.",
		"• The west windows are clear of walls and screens.",
		"• The front counter and its sign move 2 north, so the way",
		"   past it is 8 wide too.",
		"",
		"What stays",
		"• Restrooms, offices, lounge, lift, stair and windows.",
		"• All 18 desk chairs, 8 desks, 16 monitors, the simulator,",
		"   3 screens, 5 posters, the lectern, the kitchenette,",
		"   2 tables with chairs, the fridge, the vending machine.",
		"",
		"What would come out, only with Julie's yes",
		"• The 20 loose briefing chairs (or 12 of them).",
	} do
		text(kx, ky + 34 + (i - 1) * 24, s, 15, if s:sub(1, 4) == "What" then 'font-weight="700"' else nil)
	end
	text(kx, ky + 34 + 18 * 24 + 8, "Pink: clear width in studs (a player is about 2 wide). North is up.", 13, 'fill="#c2185b"')
	local TW, TH = 40 + 3 * PW + 2 * GAP, TOP + 2 * PH + 78 + 24
	local head = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><defs><marker id="a" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="5" markerHeight="5" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="#c2185b"/></marker></defs><rect width="%d" height="%d" fill="#fff"/><text x="20" y="34" font-size="24" font-weight="700">T&amp;L Academy: the classroom downstairs, the break room upstairs (proposed)</text><text x="20" y="58" font-size="14" fill="#555">Drawn from the builder itself, 2026-12-30. Nothing in the map has changed yet.</text>', TW, TH, TW, TH, TW, TH)
	T.fs.writeFile(folder .. "/48-academy-open-rooms.svg", head .. table.concat(out, "\n") .. "</svg>")
	print("48-academy-open-rooms.svg", TW, TH)
end
