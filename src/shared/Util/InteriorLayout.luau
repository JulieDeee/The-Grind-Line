--!strict
-- Util/InteriorLayout (Interior Design; docs/world/SWAPPABLE_INTERIOR_STANDARD.md, "In the interior"):
-- everything a screen draws inside one home, worked out from Residential's plan and the owner's
-- record, as a list of plain specs. The client turns each spec into a part, a model or a light
-- (InteriorController); nothing here touches Roblox, so the whole layout is tested with Lune
-- (tests/interiors.luau), parts counted against the budget included.
--
-- Terms are the plan's (HomePlans): x and z from the middle of the storey's floor part, +z to the
-- front, y up from the floor's top. A part is an axis-aligned box: `pos` its middle, `size` its
-- size along x, y, z. A disc is a flat cylinder: size { across, thickness, across }. A wedge is a
-- 45-degree strip: size { length, height, depth }, its slope facing `face` and `inward` (the kitchen's
-- bevels). A rod is a cylinder along `axis`: size { length, across, across }. A prop is a
-- model fitted into a box: `pos` the box's middle, `size` { w across its front, h, d front to back },
-- `face` the way its front looks { x, z }. A light is a point light at `pos`.
--
-- What's drawn, all of it anchored, with collision, touch and queries off (the client's job):
--   * every wall and floor in its finish (InteriorRecord), a thin layer 0.02 off the structure;
--     the bathroom's tiles over the paint, to Interiors.TILE_TOP; white skirting in the dry rooms;
--     the shell's own ceilings stay (no part: they're never sold);
--   * the standard package's sets: the kitchen run (units, worktop, hob, splashback, wall cabinets,
--     hood, tap), the laundry, the bath, the basin and mirror, the toilet;
--   * a light fitting at every light point, with the shell's own light values;
--   * a raised roller blind at every window, and a lining on both sides and the top of its opening.
-- The shell's blinds and lights are hidden while this is drawn (InteriorController), and its door
-- handles take the rooms' metal (doorMetal, painted by InteriorDraw).
--
-- Mirrored homes: the layout is made on the plan as drawn and turned left to right at the end, so a
-- mirrored flat is the drawn one's mirror image (the fridge stays by the front wall).

local Interiors = if script
	then require(script.Parent.Parent.Config.Interiors)
	else (require :: any)("../Config/Interiors")
local InteriorRecord = if script
	then require(script.Parent.InteriorRecord)
	else (require :: any)("./InteriorRecord")

local InteriorLayout = {}

export type Spec = {
	kind: string, -- "Part", "Disc", "Wedge", "Rod", "Prop", "Light"
	name: string,
	room: string,
	tag: string, -- InteriorSurface, InteriorSet, InteriorLight, InteriorWindow
	attrs: { [string]: any },
	pos: { number },
	size: { number }?,
	material: string?,
	color: { number }?,
	transparency: number?,
	reflectance: number?,
	glow: boolean?, -- a light's diffuser: glows while the light is on
	prop: string?,
	face: { number }?,
	fallback: string?, -- a prop's stand-in fitting if the model isn't there (a pendant's flush light)
	range: number?,
	brightness: number?,
	floor: boolean?, -- stands on the floor (sets): it must stay inside its place
	inward: { number }?, -- a wedge's: the way its slope leans, { x, y, z } (its slope faces `face` and this)
	axis: { number }?, -- a rod's: the way it runs, { x, y, z }
	plain: { material: string, color: { number } }?, -- a prop's own painted texture replaced by this
	fit: string?, -- furniture (furnish): "floor", "wall" or "on", drawn as made, never scaled
}

local OFF, T = 0.02, 0.04 -- a wall's paint: this far off the structure, this thick
local TILE_OFF = OFF + T -- tiles and splashbacks over the paint
local FLOOR_Y0, FLOOR_T = 0.01, 0.03
local SKIRT_H, SKIRT_T = 0.4, 0.06
local MIN = 0.05 -- pieces thinner than this aren't drawn

local DRY_SKIRTING = { Living = true, Hall = true, Laundry = true, Dining = true, Kitchen = true, Den = true, Study = true, Landing = true }
local function hasSkirting(uses: { string }): boolean
	local main = uses[1]
	return main ~= nil and (DRY_SKIRTING[main] or string.sub(main, 1, 7) == "Bedroom")
end

-- A box on a wall: along it from a0 to a1, up from y0 to y1, its back `off` from the wall's plane and
-- `t` thick.
local function wallBox(s: any, a0: number, a1: number, y0: number, y1: number, off: number, t: number): ({ number }, { number })
	local mid = off + t / 2
	if s.faceZ ~= 0 then
		return { (a0 + a1) / 2, (y0 + y1) / 2, s.at + s.faceZ * mid }, { a1 - a0, y1 - y0, t }
	end
	return { s.at + s.faceX * mid, (y0 + y1) / 2, (a0 + a1) / 2 }, { t, y1 - y0, a1 - a0 }
end

local function finishOf(drawn: any): (string, { number })
	return drawn.material, drawn.color
end

-- The ranges along a wall that sets stand against (their backs within 0.3 of the wall's plane), to
-- keep skirting out from behind them.
local function coveredAlong(room: any, s: any): { { number } }
	local out = {}
	for _, p in room.sets do
		if s.faceZ ~= 0 and p.faceZ ~= 0 then
			local back = p.z - p.faceZ * p.d / 2
			if math.abs(back - s.at) < 0.3 then table.insert(out, { p.x - p.w / 2, p.x + p.w / 2 }) end
		elseif s.faceX ~= 0 and p.faceX ~= 0 then
			local back = p.x - p.faceX * p.w / 2
			if math.abs(back - s.at) < 0.3 then table.insert(out, { p.z - p.d / 2, p.z + p.d / 2 }) end
		end
	end
	return out
end

-- [a0, a1] less the covered ranges.
local function subtract(a0: number, a1: number, covered: { { number } }): { { number } }
	local pieces = { { a0, a1 } }
	for _, c in covered do
		local nextPieces = {}
		for _, q in pieces do
			if c[2] <= q[1] or c[1] >= q[2] then
				table.insert(nextPieces, q)
			else
				if c[1] > q[1] then table.insert(nextPieces, { q[1], c[1] }) end
				if c[2] < q[2] then table.insert(nextPieces, { c[2], q[2] }) end
			end
		end
		pieces = nextPieces
	end
	return pieces
end

----------------------------------------------------------------------------------------------------
-- Surfaces
----------------------------------------------------------------------------------------------------
local function surfaces(plan: any, room: any, record: any, out: { Spec })
	local walls = InteriorRecord.drawnFor(plan, room, "Walls", record)
	local floor = InteriorRecord.drawnFor(plan, room, "Floor", record)
	local tiles = InteriorRecord.drawnFor(plan, room, "Tiles", record)
	local skirting = hasSkirting(room.uses)
	for _, s in room.surfaces do
		local base = room.id .. "." .. s.id
		local attrs = function(drawn: any): { [string]: any }
			return { Room = room.id, Group = s.group, Finish = drawn.finish or s.group }
		end
		if s.group == "Walls" and walls then
			local m, c = finishOf(walls)
			local covered = if skirting then coveredAlong(room, s) else {}
			for i, f in s.faces do
				local pos, size = wallBox(s, f.a0, f.a1, f.y0, f.y1, OFF, T)
				table.insert(out, { kind = "Part", name = base .. "." .. i, room = room.id, tag = "InteriorSurface",
					attrs = attrs(walls), pos = pos, size = size, material = m, color = c })
				if skirting and f.y0 < 0.01 then
					for j, piece in subtract(f.a0, f.a1, covered) do
						if piece[2] - piece[1] >= 0.3 then
							local sp, ss = wallBox(s, piece[1], piece[2], 0, SKIRT_H, TILE_OFF, SKIRT_T)
							table.insert(out, { kind = "Part", name = base .. ".Skirting" .. i .. "_" .. j, room = room.id,
								tag = "InteriorSurface", attrs = { Room = room.id, Group = "Skirting", Finish = "Trim" },
								pos = sp, size = ss, material = Interiors.TRIM.material, color = Interiors.TRIM.color })
						end
					end
				end
			end
		elseif s.group == "Tiles" and tiles then
			local top = (Interiors.TILE_TOP :: any)[s.id] or 4.4
			for i, f in s.faces do
				local y1 = math.min(f.y1, top)
				if y1 - f.y0 >= MIN then
					local pos, size = wallBox(s, f.a0, f.a1, f.y0, y1, TILE_OFF, T)
					table.insert(out, { kind = "Part", name = base .. "." .. i, room = room.id, tag = "InteriorSurface",
						attrs = attrs(tiles), pos = pos, size = size, material = tiles.material, color = tiles.color })
				end
			end
		elseif s.group == "Floor" and floor then
			local m, c = finishOf(floor)
			for i, r in s.rects do
				table.insert(out, { kind = "Part", name = base .. "." .. i, room = room.id, tag = "InteriorSurface",
					attrs = attrs(floor), pos = { (r.x0 + r.x1) / 2, FLOOR_Y0 + FLOOR_T / 2, (r.z0 + r.z1) / 2 },
					size = { r.x1 - r.x0, FLOOR_T, r.z1 - r.z0 }, material = m, color = c })
			end
		end
		-- Ceiling: the shell's own. Splashback: drawn with the kitchen run (it knows where the worktop is).
	end
end

----------------------------------------------------------------------------------------------------
-- Sets
----------------------------------------------------------------------------------------------------
-- A set place's frame: its front F, the viewer's right R (as they face the set), its width across and
-- depth, and a point `at(across, depth)` measured from the place's middle (+across to R, +depth to F).
local function frame(p: any)
	local fx, fz = p.faceX, p.faceZ
	local W = if fz ~= 0 then p.w else p.d
	local D = if fz ~= 0 then p.d else p.w
	local rx, rz = fz, -fx
	local function at(a: number, b: number, y: number): { number }
		return { p.x + rx * a + fx * b, y, p.z + rz * a + fz * b }
	end
	-- a world-aligned box from its size across, up and in depth
	local function box(w: number, h: number, d: number): { number }
		if fz ~= 0 then return { w, h, d } end
		return { d, h, w }
	end
	return { W = W, D = D, fx = fx, fz = fz, at = at, box = box }
end

local function prop(out: { Spec }, room: any, name: string, place: string, kind: string, choice: string,
	propName: string, pos: { number }, w: number, h: number, d: number, face: { number }, onFloor: boolean)
	table.insert(out, { kind = "Prop", name = name, room = room.id, tag = "InteriorSet",
		attrs = { Room = room.id, Kind = kind, Choice = choice, Place = place },
		pos = pos, size = { w, h, d }, prop = propName, face = face, floor = onFloor })
end

local function part(out: { Spec }, room: any, name: string, tag: string, attrs: { [string]: any },
	pos: { number }, size: { number }, look: any)
	table.insert(out, { kind = "Part", name = name, room = room.id, tag = tag, attrs = attrs, pos = pos, size = size,
		material = look.material, color = look.color, transparency = look.transparency, reflectance = look.reflectance })
end

-- The kitchen run along its place: units from the front end, then the filler. Returns the slots
-- (each { unit, from, to, mid }: from and to along the run from its front end, mid as `across`), the
-- filler's length, and `across(s)`, the place's across coordinate of a point s along the run.
function InteriorLayout.kitchenSlots(p: any, units: { string }): ({ any }, number, (number) -> number)
	local K = Interiors.KITCHEN
	local f = frame(p)
	-- The run starts at its front end (high z) for a run along z, at its low x for a run along x.
	-- `across` runs along R = (fz, -fx): R is +z facing -x and +x facing +z, so the start is at
	-- +W/2 then and at -W/2 facing +z; the other two facings are the other way round.
	local sign
	if f.fz == 0 then
		sign = if f.fx < 0 then 1 else -1
	else
		sign = if f.fz > 0 then -1 else 1
	end
	local slots = {}
	local used = 0
	for i, u in units do
		local a0 = used
		used += K.UNIT
		table.insert(slots, { unit = u, i = i, from = a0, to = used })
	end
	local filler = f.W - used
	-- `across` of a point `s` along the run (0 at the front end)
	local function across(s: number): number
		return sign * (f.W / 2 - s)
	end
	for _, sl in slots do
		sl.mid = across((sl.from + sl.to) / 2)
	end
	return slots, filler, across
end

-- The ceramic hob set into the worktop over the oven, on the oven's centre line: black glass and its
-- four cooking rings, a shade lighter.
local function hob(out: { Spec }, room: any, f: any, mid: number, choice: string)
	local K = Interiors.KITCHEN
	local H = K.HOB
	local b = 0.05 -- the worktop's middle, a little forward
	local attrs = { Room = room.id, Kind = "KitchenHob", Choice = choice, Place = "Kitchen" }
	part(out, room, room.id .. ".Kitchen.HobTop", "InteriorSet", attrs,
		f.at(mid, b, K.WORKTOP + 0.015), f.box(H.w, 0.03, H.d), H.glass)
	for i, z in H.zones do
		table.insert(out, { kind = "Disc", name = room.id .. ".Kitchen.HobRing" .. i, room = room.id, tag = "InteriorSet",
			attrs = attrs, pos = f.at(mid + z[1], b + z[2], K.WORKTOP + 0.032), size = { z[3], 0.004, z[3] },
			material = H.ring.material, color = H.ring.color })
	end
end

local function wedge(out: { Spec }, room: any, name: string, attrs: { [string]: any }, pos: { number },
	size: { number }, face: { number }, inward: { number }, look: any)
	table.insert(out, { kind = "Wedge", name = name, room = room.id, tag = "InteriorSet", attrs = attrs, pos = pos,
		size = size, face = face, inward = inward, material = look.material, color = look.color, reflectance = look.reflectance })
end

local function rod(out: { Spec }, room: any, name: string, attrs: { [string]: any }, pos: { number },
	axis: { number }, length: number, across: number, look: any)
	table.insert(out, { kind = "Rod", name = name, room = room.id, tag = "InteriorSet", attrs = attrs, pos = pos,
		size = { length, across, across }, axis = axis, material = look.material, color = look.color, reflectance = look.reflectance })
end

-- The built kitchen (KITCHEN.style "Built", option A for Julie, 2026-12-27, after "it looks like
-- water color"): every unit made of parts to its exact size in Roblox's own materials, so the fronts
-- are one even white with sharp edges and nothing is painted on. Shaker fronts (a slab and a frame of
-- four rails, bevelled inside if BUILT.BEVEL), metal bar handles (on posts if BUILT.POSTS), a metal
-- fridge-freezer in a white housing with a cabinet over it, a full-width oven under the
-- hob with the hood on the same centre line, a box hood with its chimney to the ceiling, and one
-- stone worktop over every base unit with a steel bowl set into it (its pieces meet under the sink's
-- rim). Only the tap is a model, its texture replaced by plain metal. All the metal (handles, tap,
-- fridge, the oven's panel and knobs, hood, sink) is the room's metal finish (`metal`, its record's).
local function builtKitchen(room: any, p: any, units: { string }, out: { Spec }, metal: any)
	local K = Interiors.KITCHEN
	local B = K.BUILT
	local METAL = metal
	local f = frame(p)
	local slots, filler, across = InteriorLayout.kitchenSlots(p, units)
	assert(filler >= -0.001, "the kitchen's units don't fit its place")
	local face = { f.fx, f.fz }
	local F3 = { f.fx, 0, f.fz } -- out of the fronts
	local R3 = { f.fz, 0, -f.fx } -- across, to the viewer's right
	local UP = { 0, 1, 0 }
	local back = -f.D / 2 -- the wall
	local unitD = f.D - K.OVERHANG
	local baseH = K.WORKTOP - K.WORKTOP_T
	local faceB = back + unitD -- the base fronts' face
	local G, PL = B.GAP, B.PLINTH
	local ceiling = 0 -- the room's walls' top
	for _, s in room.surfaces do
		if s.group == "Walls" and s.faces then
			for _, fc in s.faces do ceiling = math.max(ceiling, fc.y1) end
		end
	end
	local all = table.clone(slots)
	if filler > 0.01 then
		local used = #units * K.UNIT
		table.insert(all, { unit = "Filler", from = used, to = used + filler, mid = across(used + filler / 2) })
	end
	local runEnd = all[#all].to
	local function name(s: string): string return room.id .. ".Kitchen." .. s end
	local function attrs(kind: string): { [string]: any }
		return { Room = room.id, Kind = kind, Choice = "Built", Place = "Kitchen" }
	end
	-- along the run (s0 to s1) as across the place, low to high
	local function span(s0: number, s1: number): (number, number)
		local a, b = across(s0), across(s1)
		return math.min(a, b), math.max(a, b)
	end
	-- a box from a0 to a1 across, b0 to b1 from the wall out, y0 to y1 up
	local function box(n: string, kind: string, a0: number, a1: number, b0: number, b1: number, y0: number, y1: number,
		look: any, onFloor: boolean?)
		if a1 - a0 < 0.001 or b1 - b0 < 0.001 or y1 - y0 < 0.001 then return end
		part(out, room, name(n), "InteriorSet", attrs(kind), f.at((a0 + a1) / 2, (b0 + b1) / 2, (y0 + y1) / 2),
			f.box(a1 - a0, y1 - y0, b1 - b0), look)
		if onFloor then out[#out].floor = true end
	end
	-- a bar handle at (a, y), `len` long, along R3 or UP, on the surface at depth `from`
	local function bar(n: string, a: number, y: number, along: { number }, len: number, from: number)
		local Hd = B.HANDLE
		local upright = along == UP
		if not B.POSTS then
			-- a flat metal bar, its back on the front
			local w, h = if upright then Hd.d else len, if upright then len else Hd.d
			box(n, "KitchenHandle", a - w / 2, a + w / 2, from, from + Hd.flat, y - h / 2, y + h / 2, METAL)
			return
		end
		rod(out, room, name(n .. ".Bar"), attrs("KitchenHandle"), f.at(a, from + Hd.out + Hd.d / 2, y), along, len, Hd.d, METAL)
		for k, e in { -1, 1 } do
			local inset = len / 2 - Hd.post * 1.5
			local pa = if upright then a else a + e * inset
			local py = if upright then y + e * inset else y
			rod(out, room, name(n .. ".Post" .. k), attrs("KitchenHandle"), f.at(pa, from + Hd.out / 2, py), F3, Hd.out, Hd.post, METAL)
		end
	end
	-- a shaker front, a0 to a1 across and y0 to y1 up, its frame's face at depth `fb`; returns the stiles' width
	local function shaker(n: string, a0: number, a1: number, y0: number, y1: number, fb: number): number
		local w, h = a1 - a0, y1 - y0
		local st = math.min(B.STILE, w * 0.2, h * 0.2)
		local pb = fb - B.RAIL -- the panel's face
		box(n .. ".Panel", "KitchenFront", a0, a1, pb - B.SLAB, pb, y0, y1, B.front)
		box(n .. ".StileL", "KitchenFront", a0, a0 + st, pb, fb, y0, y1, B.front)
		box(n .. ".StileR", "KitchenFront", a1 - st, a1, pb, fb, y0, y1, B.front)
		box(n .. ".RailTop", "KitchenFront", a0 + st, a1 - st, pb, fb, y1 - st, y1, B.front)
		box(n .. ".RailBottom", "KitchenFront", a0 + st, a1 - st, pb, fb, y0, y0 + st, B.front)
		if B.BEVEL then
			-- a 45-degree bevel along the frame's inner edges, from the panel up to the frame's face
			local c = B.RAIL
			local bm = pb + c / 2
			local am, ym = (a0 + a1) / 2, (y0 + y1) / 2
			local size = function(len: number): { number } return { len, c, c } end
			local k = attrs("KitchenFront")
			wedge(out, room, name(n .. ".BevelL"), k, f.at(a0 + st + c / 2, bm, ym), size(h - 2 * st), face, R3, B.front)
			wedge(out, room, name(n .. ".BevelR"), k, f.at(a1 - st - c / 2, bm, ym), size(h - 2 * st), face,
				{ -R3[1], 0, -R3[3] }, B.front)
			wedge(out, room, name(n .. ".BevelTop"), k, f.at(am, bm, y1 - st - c / 2), size(w - 2 * st), face, { 0, -1, 0 }, B.front)
			wedge(out, room, name(n .. ".BevelBottom"), k, f.at(am, bm, y0 + st + c / 2), size(w - 2 * st), face, UP, B.front)
		end
		return st
	end
	local slabBack = faceB - B.RAIL - B.SLAB -- behind the base fronts
	-- a base unit's plinth and body; the body is the gaps' colour (all that shows of it), with a white end
	-- panel where the run ends beside it
	local function base(n: string, sl: any, a0: number, a1: number, top: number)
		box(n .. ".Plinth", "KitchenPlinth", a0, a1, back, faceB - B.PLINTH_IN, 0, PL, B.plinth, true)
		box(n .. ".Body", "KitchenCarcass", a0, a1, back, slabBack, PL, top, B.gap, true)
		for _, endS in { 0, runEnd } do
			if math.abs(sl.from - endS) < 0.001 or math.abs(sl.to - endS) < 0.001 then
				local e = across(endS)
				local p0 = if math.abs(e - a0) < math.abs(e - a1) then a0 else a1 - B.END
				box(n .. ".End" .. (if endS == 0 then "Start" else "End"), "KitchenCarcass", p0, p0 + B.END, back, faceB, PL, baseH,
					B.front, true)
			end
		end
	end
	local hole: { [any]: { number } } = {} -- each sink slot's bowl: { s0, s1, b0, b1 }
	for i, sl in all do
		local a0, a1 = span(sl.from, sl.to)
		local am = (a0 + a1) / 2
		local n = sl.unit .. i
		local fa0, fa1 = a0 + G / 2, a1 - G / 2 -- the fronts
		local fy0, fy1 = PL + G / 2, baseH - G
		local spec = (K.units :: any)[sl.unit]
		if sl.unit == "Filler" then
			box("Filler.Plinth", "KitchenPlinth", a0, a1, back, faceB - B.PLINTH_IN, 0, PL, B.plinth, true)
			box("Filler", "KitchenFiller", a0, a1, back, faceB, PL, baseH, B.front, true)
		elseif sl.unit == "Fridge" then
			local Fr = B.FRIDGE
			-- the housing: a white panel each side, the floor to the wall cabinets' top, a cabinet over it
			box(n .. ".PanelL", "KitchenFridge", a0, a0 + Fr.panel, back, faceB, 0, K.WALL_TOP, B.front, true)
			box(n .. ".PanelR", "KitchenFridge", a1 - Fr.panel, a1, back, faceB, 0, K.WALL_TOP, B.front, true)
			local ia0, ia1 = a0 + Fr.panel, a1 - Fr.panel
			local cy0 = Fr.h + Fr.top
			box(n .. ".TopBody", "KitchenFridge", ia0, ia1, back, slabBack, cy0, K.WALL_TOP, B.gap)
			-- a white rail closes the housing between the fridge's top and the cabinet (the wall's paint
			-- showed through as a tan strip, Executive Development 2026-12-27)
			box(n .. ".TopRail", "KitchenFridge", ia0, ia1, back, faceB - 0.01, Fr.h, cy0, B.front)
			local st = shaker(n .. ".TopDoor", ia0 + G / 2, ia1 - G / 2, cy0 + G / 2, K.WALL_TOP - G / 2, faceB)
			bar(n .. ".TopDoor.Handle", (ia0 + ia1) / 2, cy0 + G / 2 + st / 2, R3, B.HANDLE.drawer, faceB)
			-- the fridge-freezer: stainless, the freezer below, the handles on the side away from the wall
			local da0, da1 = ia0 + Fr.side, ia1 - Fr.side
			local db = faceB - Fr.door -- the doors' back
			box(n .. ".Feet", "KitchenFridge", da0 + 0.1, da1 - 0.1, back + 0.1, db - 0.2, 0, Fr.foot, B.plinth, true)
			box(n .. ".Body", "KitchenFridge", da0, da1, back + 0.1, db - 0.01, Fr.foot, Fr.h, METAL, true)
			box(n .. ".Seam", "KitchenFridge", da0 + 0.02, da1 - 0.02, db - 0.01, db, Fr.split - 0.06, Fr.split + 0.06, B.gap)
			box(n .. ".Freezer", "KitchenFridge", da0, da1, db, faceB, Fr.foot + 0.02, Fr.split - G / 2, METAL)
			box(n .. ".Door", "KitchenFridge", da0, da1, db, faceB, Fr.split + G / 2, Fr.h, METAL)
			local free = across(sl.to) -- the next unit's side
			local ha = if math.abs(free - a1) < math.abs(free - a0) then da1 - Fr.inset else da0 + Fr.inset
			bar(n .. ".Door.Handle", ha, Fr.split + G / 2 + 0.4 + Fr.handle / 2, UP, Fr.handle, faceB)
			bar(n .. ".Freezer.Handle", ha, Fr.split - G / 2 - 0.25 - Fr.freezerHandle / 2, UP, Fr.freezerHandle, faceB)
		elseif sl.unit == "Hob" then
			-- the full-width oven: a steel control strip with four knobs and a display, the black glass door
			-- with its window a shade lighter, a bar handle across its top
			local O = B.OVEN
			base(n, sl, a0, a1, baseH)
			local sy0 = fy1 - O.strip
			local sm = (sy0 + fy1) / 2
			box(n .. ".Controls", "KitchenOven", fa0, fa1, faceB - 0.08, faceB, sy0, fy1, METAL)
			for k, off in O.knobs do
				rod(out, room, name(n .. ".Knob" .. k), attrs("KitchenOven"), f.at(am + off, faceB + O.knob[2] / 2, sm), F3,
					O.knob[2], O.knob[1], METAL)
			end
			box(n .. ".Display", "KitchenOven", am - 0.3, am + 0.3, faceB, faceB + 0.01, sm - 0.09, sm + 0.09, B.glass)
			local dy1 = sy0 - G
			box(n .. ".Door", "KitchenOven", fa0, fa1, faceB - 0.1, faceB, fy0, dy1, B.glass)
			local ww, wh, wm = fa1 - fa0 - 0.9, (dy1 - fy0) * 0.42, (fy0 + dy1) / 2 - 0.12
			box(n .. ".Window", "KitchenOven", am - ww / 2, am + ww / 2, faceB, faceB + 0.006, wm - wh / 2, wm + wh / 2, B.window)
			bar(n .. ".Handle", am, dy1 - 0.22, R3, fa1 - fa0 - 0.7, faceB)
			hob(out, room, f, sl.mid, "Built")
		elseif sl.unit == "Plain" then
			-- three equal drawers, a bar across the middle of each
			base(n, sl, a0, a1, baseH)
			local dh = (fy1 - fy0 - 2 * G) / 3
			for k = 1, 3 do
				local y1 = fy1 - (k - 1) * (dh + G)
				shaker(n .. ".Drawer" .. k, fa0, fa1, y1 - dh, y1, faceB)
				bar(n .. ".Drawer" .. k .. ".Handle", am, y1 - dh / 2, R3, B.HANDLE.drawer, faceB - B.RAIL)
			end
		else
			-- the sink's unit (and any other): two doors, an upright bar at each one's top inner corner
			local top = baseH
			if sl.unit == "Sink" then
				local S = B.SINK
				local inset = (sl.to - sl.from - S.w) / 2
				hole[sl] = { sl.from + inset, sl.to - inset, back + S.back, back + S.back + S.d }
				top = K.WORKTOP - S.depth - 0.05 -- under the bowl
			end
			base(n, sl, a0, a1, top)
			local L = B.HANDLE.door
			local st = shaker(n .. ".DoorL", fa0, am - G / 2, fy0, fy1, faceB)
			shaker(n .. ".DoorR", am + G / 2, fa1, fy0, fy1, faceB)
			bar(n .. ".DoorL.Handle", am - G / 2 - st / 2, fy1 - 0.15 - L / 2, UP, L, faceB)
			bar(n .. ".DoorR.Handle", am + G / 2 + st / 2, fy1 - 0.15 - L / 2, UP, L, faceB)
		end
		-- over it: a wall cabinet with two doors, or the hood
		if spec and spec.above == "KitchenWallCabinet" then
			local y0, y1 = K.WALL_BOTTOM, K.WALL_TOP
			local fb = back + K.WALL_D
			local sb = fb - B.RAIL - B.SLAB
			box(n .. "Above.Body", "KitchenWallCabinet", a0, a1, back, sb - 0.01, y0, y1, B.front)
			local dy0, dy1 = y0 + G / 2, y1 - G / 2
			box(n .. "Above.Reveal", "KitchenWallCabinet", a0, a1, sb - 0.01, sb, dy0, dy1, B.gap)
			local st = shaker(n .. "Above.DoorL", fa0, am - G / 2, dy0, dy1, fb)
			shaker(n .. "Above.DoorR", am + G / 2, fa1, dy0, dy1, fb)
			local L = B.HANDLE.wall
			bar(n .. "Above.DoorL.Handle", am - G / 2 - st / 2, dy0 + 0.15 + L / 2, UP, L, fb)
			bar(n .. "Above.DoorR.Handle", am + G / 2 + st / 2, dy0 + 0.15 + L / 2, UP, L, fb)
		elseif spec and spec.above == "KitchenHood" then
			local Hd = B.HOOD
			local cy1 = Hd.bottom + Hd.h
			box(n .. "Above.Canopy", "KitchenHood", a0 + 0.05, a1 - 0.05, back, back + Hd.d, Hd.bottom, cy1, METAL)
			box(n .. "Above.Filter", "KitchenHood", a0 + 0.2, a1 - 0.2, back + 0.1, back + Hd.d - 0.1, Hd.bottom - 0.012,
				Hd.bottom - 0.002, B.filter)
			box(n .. "Above.Chimney", "KitchenHood", am - Hd.chimney / 2, am + Hd.chimney / 2, back, back + Hd.chimneyD, cy1,
				ceiling - 0.02, METAL)
		end
		if spec and spec.tap then
			prop(out, room, name("Tap"), "Kitchen", "KitchenTap", "Built", spec.tap,
				f.at(sl.mid, back + 0.75, K.WORKTOP + 0.6), 0.5, 1.2, 0.9, face, false)
			out[#out].plain = METAL
		end
	end
	-- the worktop: one stone top over each stretch of base units, its pieces meeting under the sink's rim
	local tiles = Interiors.FIXED.Splashback
	local wy0, wy1 = K.WORKTOP - K.WORKTOP_T, K.WORKTOP
	local stretches: { any } = {}
	local stretch: any = nil
	for _, sl in all do
		local spec = (K.units :: any)[sl.unit]
		if spec and spec.tall then
			stretch = nil
		else
			if not stretch then
				stretch = { from = sl.from, to = sl.to, holes = {} }
				table.insert(stretches, stretch)
			end
			stretch.to = sl.to
			if hole[sl] then table.insert(stretch.holes, hole[sl]) end
		end
	end
	for i, st in stretches do
		local w = "Worktop" .. i
		local s = st.from
		for j, h in st.holes do
			local a0, a1 = span(s, h[1])
			box(w .. ".Full" .. j, "KitchenWorktop", a0, a1, back, back + f.D, wy0, wy1, K.worktop)
			local ha0, ha1 = span(h[1], h[2])
			box(w .. ".Back" .. j, "KitchenWorktop", ha0, ha1, back, h[3], wy0, wy1, K.worktop)
			box(w .. ".Front" .. j, "KitchenWorktop", ha0, ha1, h[4], back + f.D, wy0, wy1, K.worktop)
			-- the bowl, its drain, and the rim over the bowl's walls and the stone's cut edges
			local S = B.SINK
			local t, bot, top = 0.03, K.WORKTOP - S.depth, K.WORKTOP - 0.01
			local b0, b1 = h[3], h[4]
			local k = "Sink.Bowl" .. j
			box(k .. ".Bottom", "KitchenSink", ha0, ha1, b0, b1, bot - t, bot, METAL)
			box(k .. ".Back", "KitchenSink", ha0, ha1, b0, b0 + t, bot, top, METAL)
			box(k .. ".Front", "KitchenSink", ha0, ha1, b1 - t, b1, bot, top, METAL)
			box(k .. ".Left", "KitchenSink", ha0, ha0 + t, b0 + t, b1 - t, bot, top, METAL)
			box(k .. ".Right", "KitchenSink", ha1 - t, ha1, b0 + t, b1 - t, bot, top, METAL)
			table.insert(out, { kind = "Disc", name = name(k .. ".Drain"), room = room.id, tag = "InteriorSet",
				attrs = attrs("KitchenSink"), pos = f.at((ha0 + ha1) / 2, (b0 + b1) / 2, bot + 0.005),
				size = { 0.28, 0.01, 0.28 }, material = B.plinth.material, color = B.plinth.color })
			local r, ry0, ry1 = S.rim, K.WORKTOP, K.WORKTOP + 0.02
			box(k .. ".RimBack", "KitchenSink", ha0 - r, ha1 + r, b0 - r, b0 + t, ry0, ry1, METAL)
			box(k .. ".RimFront", "KitchenSink", ha0 - r, ha1 + r, b1 - t, b1 + r, ry0, ry1, METAL)
			box(k .. ".RimLeft", "KitchenSink", ha0 - r, ha0 + t, b0 + t, b1 - t, ry0, ry1, METAL)
			box(k .. ".RimRight", "KitchenSink", ha1 - t, ha1 + r, b0 + t, b1 - t, ry0, ry1, METAL)
			s = h[2]
		end
		local a0, a1 = span(s, st.to)
		box(w .. ".Full" .. (#st.holes + 1), "KitchenWorktop", a0, a1, back, back + f.D, wy0, wy1, K.worktop)
		local sa0, sa1 = span(st.from, st.to)
		-- the stone's front edge: one plain strip in the marble's grey, just proud of the stone
		box(w .. ".Edge", "KitchenWorktop", sa0, sa1, back + f.D, back + f.D + B.EDGE, wy0, wy1, B.edge)
		local sh = K.WALL_BOTTOM - K.WORKTOP
		part(out, room, name("Splashback" .. i), "InteriorSurface",
			{ Room = room.id, Group = "Splashback", Finish = "Splashback" },
			f.at((sa0 + sa1) / 2, back + TILE_OFF + T / 2, K.WORKTOP + sh / 2), f.box(sa1 - sa0, sh, T), tiles)
	end
end

local function kitchen(room: any, p: any, units: { string }, out: { Spec }, metal: any)
	local K = Interiors.KITCHEN
	if K.style == "Built" then
		builtKitchen(room, p, units, out, metal)
		return
	end
	local f = frame(p)
	local slots, filler, across = InteriorLayout.kitchenSlots(p, units)
	assert(filler >= -0.001, "the kitchen's units don't fit its place")
	local face = { f.fx, f.fz }
	local back = -f.D / 2 -- depth of the wall
	local unitD = f.D - K.OVERHANG
	local baseH = K.WORKTOP - K.WORKTOP_T
	-- the filler as a slot of its own, after the units
	local all = table.clone(slots)
	if filler > 0.01 then
		local used = #units * K.UNIT
		table.insert(all, { unit = "Filler", from = used, to = used + filler, mid = across(used + filler / 2) })
	end
	local function name(s: string): string return room.id .. ".Kitchen." .. s end
	-- worktop and splashback over each stretch of slots that aren't tall; the sink's unit has its own top
	local stretch: any = nil
	local stretches: { any } = {}
	for _, sl in all do
		local spec = (K.units :: any)[sl.unit]
		if spec and spec.tall then
			stretch = nil
		else
			if not stretch then
				stretch = { from = sl.from, to = sl.to, tops = {} }
				table.insert(stretches, stretch)
			end
			stretch.to = sl.to
			if sl.unit ~= "Sink" then
				-- one worktop over neighbouring slots
				local last = stretch.tops[#stretch.tops]
				if last and math.abs(last[2] - sl.from) < 0.001 then
					last[2] = sl.to
				else
					table.insert(stretch.tops, { sl.from, sl.to })
				end
			end
		end
	end
	for i, sl in all do
		local spec = (K.units :: any)[sl.unit]
		local w = sl.to - sl.from
		if sl.unit == "Filler" then
			part(out, room, name("Filler"), "InteriorSet", { Room = room.id, Kind = "KitchenFiller", Choice = "Standard", Place = "Kitchen" },
				f.at(sl.mid, back + unitD / 2, baseH / 2), f.box(w, baseH, unitD), Interiors.TRIM)
			out[#out].floor = true
		elseif spec then
			local h = if spec.tall then K.WALL_TOP elseif sl.unit == "Sink" then K.WORKTOP else baseH
			prop(out, room, name(sl.unit .. i), "Kitchen", "Kitchen" .. sl.unit, "Standard", spec.prop,
				f.at(sl.mid, back + unitD / 2, h / 2), w, h, unitD, face, true)
			if spec.above then
				local ah = K.WALL_TOP - K.WALL_BOTTOM
				prop(out, room, name(sl.unit .. i .. "Above"), "Kitchen", spec.above, "Standard", spec.above,
					f.at(sl.mid, back + K.WALL_D / 2, K.WALL_BOTTOM + ah / 2), w, ah, K.WALL_D, face, false)
			end
			if spec.tap then
				prop(out, room, name("Tap"), "Kitchen", "KitchenTap", "Standard", spec.tap,
					f.at(sl.mid, back + 0.75, K.WORKTOP + 0.6), 0.5, 1.2, 0.9, face, false)
			end
			if sl.unit == "Hob" then
				hob(out, room, f, sl.mid, "Standard")
			end
		end
	end
	local tiles = Interiors.FIXED.Splashback
	for i, st in stretches do
		for j, t in st.tops do
			local w = t[2] - t[1]
			part(out, room, name("Worktop" .. i .. "_" .. j), "InteriorSet",
				{ Room = room.id, Kind = "KitchenWorktop", Choice = "Standard", Place = "Kitchen" },
				f.at(across((t[1] + t[2]) / 2), back + f.D / 2, K.WORKTOP - K.WORKTOP_T / 2), f.box(w, K.WORKTOP_T, f.D), K.worktop)
		end
		local w = st.to - st.from
		local sh = K.WALL_BOTTOM - K.WORKTOP
		part(out, room, name("Splashback" .. i), "InteriorSurface",
			{ Room = room.id, Group = "Splashback", Finish = "Splashback" },
			f.at(across((st.from + st.to) / 2), back + TILE_OFF + T / 2, K.WORKTOP + sh / 2), f.box(w, sh, T), tiles)
	end
end

local function laundry(room: any, p: any, choice: string, set: any, out: { Spec }, _metal: any)
	local f = frame(p)
	local face = { f.fx, f.fz }
	local a = if set.align == "left" then -(f.W / 2 - set.w / 2) else (f.W / 2 - set.w / 2)
	prop(out, room, room.id .. ".Laundry.Stack", p.id, "Laundry", choice, set.prop,
		f.at(a, -f.D / 2 + set.d / 2, set.h / 2), set.w, set.h, set.d, face, true)
	local rest = f.W - set.w - 0.1
	if set.shelves and rest > 0.6 then
		local ra = if set.align == "left" then f.W / 2 - rest / 2 else -(f.W / 2 - rest / 2)
		local wood = Interiors.get("FloorLightOak") :: any
		for i = 1, set.shelves do
			part(out, room, room.id .. ".Laundry.Shelf" .. i, "InteriorSet",
				{ Room = room.id, Kind = "LaundryShelf", Choice = choice, Place = p.id },
				f.at(ra, -f.D / 2 + 0.7, 1.6 + (i - 1) * 1.8), f.box(rest, 0.08, 1.4), { material = "WoodPlanks", color = wood.color })
		end
	end
end

local function bath(room: any, p: any, choice: string, set: any, out: { Spec }, metal: any)
	local f = frame(p)
	local face = { f.fx, f.fz }
	local right = set.align ~= "left"
	local a = if right then f.W / 2 - set.w / 2 else -(f.W / 2 - set.w / 2)
	local dMid = -f.D / 2 + set.d / 2
	prop(out, room, room.id .. ".Bath.Tub", p.id, "Bath", choice, set.prop, f.at(a, dMid, set.h / 2), set.w, set.h, set.d, face, true)
	local attrs = { Room = room.id, Kind = "BathFittings", Choice = choice, Place = p.id }
	local ledge = f.W - set.w
	if set.ledge and ledge > 0.3 then
		local la = if right then -(f.W / 2 - ledge / 2) else f.W / 2 - ledge / 2
		part(out, room, room.id .. ".Bath.Ledge", "InteriorSet", attrs, f.at(la, dMid, set.h / 2), f.box(ledge, set.h, set.d),
			Interiors.FIXED.Tiles)
		out[#out].floor = true
	end
	local endA = if right then f.W / 2 else -f.W / 2 -- the tap end
	local inward = if right then -1 else 1
	if set.screen then
		part(out, room, room.id .. ".Bath.Screen", "InteriorSet", attrs,
			f.at(endA + inward * set.screen / 2, dMid + set.d / 2 - 0.15, set.h + 2.3), f.box(set.screen, 4.6, 0.06), Interiors.GLASS)
	end
	-- on the end wall's tiles (0.1 past the place's end): the bar mixer, the shower's riser and its head,
	-- in the room's metal finish (Executive Development, 2026-12-28: Roblox's Metal reads brass or
	-- charcoal on phones, so the kitchen's smooth silver, and chrome and gold as upgrades)
	local wallA = endA - inward * 0.1
	local function endBox(along: number, up: number, out_: number): { number }
		-- a box on the end wall: `along` the wall (in depth), `up`, `out_` from the wall (across)
		return f.box(out_, up, along)
	end
	part(out, room, room.id .. ".Bath.Mixer", "InteriorSet", attrs, f.at(wallA + inward * 0.125, dMid, set.h + 1.2), endBox(0.8, 0.22, 0.25), metal)
	part(out, room, room.id .. ".Bath.Riser", "InteriorSet", attrs, f.at(wallA + inward * 0.1, dMid, set.h + 3.0), endBox(0.08, 3.0, 0.08), metal)
	part(out, room, room.id .. ".Bath.ShowerHead", "InteriorSet", attrs, f.at(wallA + inward * 0.3, dMid, set.h + 4.55), endBox(0.5, 0.1, 0.5), metal)
	-- (Julie's yes, 2026-12-28: Interiors.BATH_EXTRAS.rail) a towel rail on the wall at the ledge's end, over the ledge,
	-- so it's out of every walk: a bar along the wall on two posts
	local X = Interiors.BATH_EXTRAS
	if X.rail and set.ledge and ledge >= 1 then
		local R = X.RAIL
		local wallB = -endA -- the ledge end: the face of that wall's tiles
		local outB = -inward -- out of that wall, into the room
		local y = set.h + R.up
		local ALONG = { f.fx, 0, f.fz }
		local OUT = { f.fz, 0, -f.fx }
		local rattrs = { Room = room.id, Kind = "TowelRail", Choice = choice, Place = p.id }
		rod(out, room, room.id .. ".Bath.TowelRail.Bar", rattrs, f.at(wallB + outB * R.out, dMid, y), ALONG, R.length, R.across, metal)
		for k, sign in { -1, 1 } do
			rod(out, room, room.id .. ".Bath.TowelRail.Post" .. k, rattrs,
				f.at(wallB + outB * R.out / 2, dMid + sign * (R.length / 2 - R.across), y), OUT, R.out, R.across, metal)
		end
	end
end

local function basin(room: any, p: any, choice: string, set: any, out: { Spec }, metal: any)
	local f = frame(p)
	prop(out, room, room.id .. ".Basin", p.id, "Basin", choice, set.prop, f.at(0, -f.D / 2 + set.d / 2, set.h / 2), set.w, set.h, set.d, { f.fx, f.fz }, true)
	if set.mirror then
		local m = set.mirror
		part(out, room, room.id .. ".Basin.Mirror", "InteriorSet", { Room = room.id, Kind = "Mirror", Choice = choice, Place = p.id },
			f.at(0, -f.D / 2 + TILE_OFF + 0.03, m.bottom + m.h / 2), f.box(m.w, m.h, 0.06), Interiors.MIRROR)
		-- (Julie's yes, 2026-12-28: Interiors.BATH_EXTRAS.mirrorEdge) a plate in the room's finish behind the glass, showing
		-- round it: 0.01 proud of the tiles under it and 0.01 behind the glass's face
		local e = Interiors.BATH_EXTRAS.EDGE
		if Interiors.BATH_EXTRAS.mirrorEdge then
			part(out, room, room.id .. ".Basin.MirrorEdge", "InteriorSet", { Room = room.id, Kind = "MirrorEdge", Choice = choice, Place = p.id },
				f.at(0, -f.D / 2 + TILE_OFF + 0.025, m.bottom + m.h / 2), f.box(m.w + 2 * e, m.h + 2 * e, 0.05), metal)
		end
	end
end

local function toilet(room: any, p: any, choice: string, set: any, out: { Spec }, _metal: any)
	local f = frame(p)
	prop(out, room, room.id .. ".Toilet", p.id, "Toilet", choice, set.prop, f.at(0, -f.D / 2 + set.d / 2, set.h / 2), set.w, set.h, set.d, { f.fx, f.fz }, true)
end

local SET_DRAW = { Laundry = laundry, Bath = bath, Basin = basin, Toilet = toilet }

-- The room's sets; `record` gives its metal finish (silver for none or an unknown one).
local function sets(room: any, pkg: any, out: { Spec }, record: any?)
	local metal = Interiors.METAL_FINISHES[InteriorRecord.metalFor(room, record) or Interiors.METAL_INCLUDED]
	for _, p in room.sets do
		if p.kind == "Kitchen" then
			kitchen(room, p, pkg.kitchen, out, metal)
		else
			local choice = pkg.sets[room.id .. "." .. p.id]
			local set = choice and (Interiors.SETS :: any)[choice]
			local draw = set and SET_DRAW[set.kind]
			if draw then draw(room, p, choice, set, out, metal) end
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Light fittings and blinds
----------------------------------------------------------------------------------------------------
-- The specs for one fitting at a light point (also the client's fallback for a missing pendant).
function InteriorLayout.fitting(roomId: string, point: any, choice: string): { Spec }
	local out: { Spec } = {}
	local fit = (Interiors.FITTINGS :: any)[choice] or Interiors.FITTINGS.FlushLight
	local L = Interiors.LIGHT
	local H = point.y
	local base = roomId .. "." .. point.id
	local attrs = { Room = roomId, Choice = choice, Point = point.id }
	local lightY
	if fit.kind == "Pendant" then
		table.insert(out, { kind = "Disc", name = base .. ".Canopy", room = roomId, tag = "InteriorLight", attrs = attrs,
			pos = { point.x, H - 0.03, point.z }, size = { 0.5, 0.06, 0.5 }, material = Interiors.METAL.material, color = Interiors.METAL.color })
		local top = fit.bottom + fit.h
		table.insert(out, { kind = "Part", name = base .. ".Cord", room = roomId, tag = "InteriorLight", attrs = attrs,
			pos = { point.x, (top + H) / 2, point.z }, size = { 0.04, H - top, 0.04 }, material = "SmoothPlastic", color = { 30, 30, 30 } })
		table.insert(out, { kind = "Prop", name = base .. ".Shade", room = roomId, tag = "InteriorLight", attrs = attrs,
			pos = { point.x, fit.bottom + fit.h / 2, point.z }, size = { fit.d, fit.h, fit.d }, prop = fit.prop, face = { 0, 1 },
			fallback = "FlushLight" })
		lightY = fit.bottom + 0.3
	else
		table.insert(out, { kind = "Disc", name = base .. ".Rim", room = roomId, tag = "InteriorLight", attrs = attrs,
			pos = { point.x, H - 0.025, point.z }, size = { fit.d, 0.05, fit.d }, material = Interiors.METAL.material, color = Interiors.METAL.color })
		table.insert(out, { kind = "Disc", name = base .. ".Diffuser", room = roomId, tag = "InteriorLight", attrs = attrs,
			pos = { point.x, H - 0.05 - 0.07, point.z }, size = { fit.d - 0.2, 0.14, fit.d - 0.2 },
			material = "SmoothPlastic", color = L.glow, glow = true })
		lightY = H - 1.0
	end
	table.insert(out, { kind = "Light", name = base .. ".Light", room = roomId, tag = "InteriorLight", attrs = attrs,
		pos = { point.x, lightY, point.z }, range = point.range, color = L.color, brightness = L.brightness })
	return out
end

local function lights(room: any, pkg: any, out: { Spec }, has: ((string) -> boolean)?)
	for _, point in room.lights do
		local choice = pkg.lights[room.id .. "." .. point.id] or pkg.lights.default
		local fit = (Interiors.FITTINGS :: any)[choice]
		if has and fit and fit.prop and not has(fit.prop) then
			choice = "FlushLight" -- its model isn't made yet: the flush light stands in
		end
		for _, s in InteriorLayout.fitting(room.id, point, choice) do table.insert(out, s) end
	end
end

local function blinds(room: any, pkg: any, out: { Spec })
	local b = (Interiors.WINDOW_TREATMENTS :: any)[pkg.windows]
	if not b then return end
	for _, w in room.windows do
		local s = { faceX = w.faceX, faceZ = w.faceZ, at = if w.faceZ ~= 0 then w.z else w.x }
		local mid = if w.faceZ ~= 0 then w.x else w.z
		local half = w.width / 2
		local attrs = { Room = room.id, Choice = pkg.windows, Window = w.id }
		local y0 = w.head + 0.08
		local cp, cs = wallBox(s, mid - half - 0.15, mid + half + 0.15, y0, y0 + b.cassette, TILE_OFF, b.cassette)
		table.insert(out, { kind = "Part", name = room.id .. "." .. w.id .. ".Cassette", room = room.id, tag = "InteriorWindow",
			attrs = attrs, pos = cp, size = cs, material = Interiors.TRIM.material, color = Interiors.TRIM.color })
		local bp, bs = wallBox(s, mid - half, mid + half, y0 - b.bar, y0, TILE_OFF + 0.1, b.bar)
		table.insert(out, { kind = "Part", name = room.id .. "." .. w.id .. ".Bar", room = room.id, tag = "InteriorWindow",
			attrs = attrs, pos = bp, size = bs, material = b.fabric.material, color = b.fabric.color })
	end
end

-- The window openings' linings (Residential, 2026-12-27): the shell's brick is 0.5 thick and its
-- frame stops 0.45 in from the outer face, so a strip of brick showed between the frame and the
-- room's paint. A thin trim-coloured lining covers both sides and the top of each opening, from just
-- in front of the paint and tiles back to the frame. The bottom has the shell's own sill.
local LINING_T = 0.05 -- how thick
local LINING_BACK = 0.55 -- the room's face to the frame (1.0 and 0.45 in from the outer face)
local LINING_FRONT = TILE_OFF + 0.04 -- in front of the paint and the tiles
local function linings(room: any, out: { Spec })
	for _, w in room.windows do
		local s = { faceX = w.faceX, faceZ = w.faceZ, at = if w.faceZ ~= 0 then w.z else w.x }
		local mid = if w.faceZ ~= 0 then w.x else w.z
		local a0, a1 = mid - w.width / 2, mid + w.width / 2
		local attrs = { Room = room.id, Window = w.id }
		local depth = LINING_BACK + LINING_FRONT
		for _, piece in {
			{ "LiningLeft", a0, a0 + LINING_T, w.sill, w.head },
			{ "LiningRight", a1 - LINING_T, a1, w.sill, w.head },
			{ "LiningTop", a0, a1, w.head - LINING_T, w.head },
		} do
			local p, sz = wallBox(s, piece[2], piece[3], piece[4], piece[5], -LINING_BACK, depth)
			table.insert(out, { kind = "Part", name = room.id .. "." .. w.id .. "." .. piece[1], room = room.id,
				tag = "InteriorWindow", attrs = attrs, pos = p, size = sz,
				material = Interiors.TRIM.material, color = Interiors.TRIM.color })
		end
	end
end

----------------------------------------------------------------------------------------------------
-- The whole home
----------------------------------------------------------------------------------------------------
local function mirror(specs: { Spec })
	for _, s in specs do
		s.pos = { -s.pos[1], s.pos[2], s.pos[3] }
		if s.face then s.face = { -s.face[1], s.face[2] } end
		if s.inward then s.inward = { -s.inward[1], s.inward[2], s.inward[3] } end
		if s.axis then s.axis = { -s.axis[1], s.axis[2], s.axis[3] } end
	end
end

-- Every spec for one home: `plan` as drawn (HomePlans.PLANS[...], never the mirrored copy), the
-- owner's record, whether the home is mirrored, and optionally `has(prop)`, whether a model is on
-- this screen (a fitting whose model isn't falls back to the flush light).
function InteriorLayout.build(plan: any, record: any?, mirrored: boolean?, has: ((string) -> boolean)?): { Spec }
	local pkg = (Interiors.PACKAGES :: any)[plan.id]
	assert(pkg, "no standard package for plan " .. tostring(plan.id))
	local out: { Spec } = {}
	for _, room in plan.rooms do
		if Interiors.lookRow(room.uses) ~= nil then
			surfaces(plan, room, record, out)
			sets(room, pkg, out, record)
			lights(room, pkg, out, has)
			blinds(room, pkg, out)
			linings(room, out)
		end
	end
	if mirrored then mirror(out) end
	return out
end

-- The owner's furniture and decorations in Residential's places (each room's spots and decor):
-- `pieces` is { ["<room>.<place>"] = model name }, any number of them. Each stands as it was made,
-- never stretched or enlarged (`fit`, for the client):
--   * "floor": a spot's piece in the middle of its place, its foot on the floor, facing the place's way;
--   * "wall": a wall decoration's back on the paint, its middle at the place's height;
--   * "on": a tabletop decoration standing at the place's height (the top of the piece it's on).
-- Returns the specs, and the keys that name no place. `plan` as drawn, as for build.
function InteriorLayout.furnish(plan: any, pieces: { [string]: string }, mirrored: boolean?): ({ Spec }, { string })
	local out: { Spec } = {}
	local missing: { string } = {}
	local keys: { string } = {}
	for k in pieces do
		table.insert(keys, k)
	end
	table.sort(keys) -- the same order every time
	for _, key in keys do
		local roomId, placeId = string.match(key, "^([^%.]+)%.(.+)$")
		local found: any, decor = nil, false
		for _, r in plan.rooms do
			if r.id == roomId then
				for _, p in r.spots or {} do
					if p.id == placeId then found = p end
				end
				for _, p in r.decor or {} do
					if p.id == placeId then found, decor = p, true end
				end
			end
		end
		if not found or not roomId then
			table.insert(missing, key)
		else
			local fit = if not decor then "floor" elseif found.kind == "Wall" then "wall" else "on"
			table.insert(out, { kind = "Prop", name = key .. ".Piece", room = roomId :: string, tag = "InteriorFurniture",
				attrs = { Room = roomId, Place = placeId, Piece = pieces[key] },
				pos = { found.x, if decor then found.height else 0, found.z },
				size = if decor then nil else { found.w, 0, found.d }, prop = pieces[key],
				face = { found.faceX, found.faceZ }, fit = fit })
		end
	end
	if mirrored then mirror(out) end
	return out, missing
end

-- (Home buying) Every model a home of this plan can draw in any look, once each and sorted: what the
-- server sends an owner's screen (InteriorService), so trying another look on the phone never waits for one.
-- Only the props: a pendant's `fallback` is the flush light, drawn from parts, never a model (Gameplay's
-- Turn 1 Play, 2026-12-31: the server warned it had no model named FlushLight).
function InteriorLayout.models(plan: any, mirrored: boolean?): { string }
	local seen: { [string]: boolean } = {}
	local out: { string } = {}
	local records: { any } = { false }
	for _, look in Interiors.LOOKS do
		if look.id ~= Interiors.PLAIN then
			table.insert(records, { Look = look.id, Changes = {} })
		end
	end
	for _, record in records do
		for _, s in InteriorLayout.build(plan, record or nil, mirrored, function() return true end) do
			for _, name in { s.prop } do
				if name and not seen[name] then
					seen[name] = true
					table.insert(out, name)
				end
			end
		end
	end
	table.sort(out)
	return out
end

-- The home's door handles (Interiors.DOORS; Julie's yes, 2026-12-28): the metal finish a door's handles show
-- under this record, and the room it follows. `x, z` is the doorway's middle in the plan as drawn (before any
-- mirroring); nil for the front door. A doorway within DOORS.touch of a bathroom's floor follows that
-- bathroom's metal; every other door, and the front door's inside, the kitchen's. A plan with no kitchen
-- shows silver (the room nil).
InteriorLayout.DOORS = Interiors.DOORS

local function near(rects: { any }, x: number, z: number, by: number): boolean
	for _, r in rects do
		local x0, x1 = math.min(r.x0, r.x1), math.max(r.x0, r.x1)
		local z0, z1 = math.min(r.z0, r.z1), math.max(r.z0, r.z1)
		if x >= x0 - by and x <= x1 + by and z >= z0 - by and z <= z1 + by then return true end
	end
	return false
end

function InteriorLayout.doorMetal(plan: any, record: any?, x: number?, z: number?): (any, string?)
	local kitchenRoom: any = nil
	for _, room in plan.rooms do
		local row = Interiors.metalRow(room.uses)
		if row == "Kitchen" and not kitchenRoom then
			kitchenRoom = room
		elseif row == "Bathroom" and x and z and near(room.rects, x, z, Interiors.DOORS.touch) then
			return Interiors.METAL_FINISHES[InteriorRecord.metalFor(room, record) or Interiors.METAL_INCLUDED], room.id
		end
	end
	local id = kitchenRoom and InteriorRecord.metalFor(kitchenRoom, record)
	return Interiors.METAL_FINISHES[id or Interiors.METAL_INCLUDED], kitchenRoom and kitchenRoom.id
end

-- What a home costs a screen: parts (every Part and Disc, and one each for a prop's own parts, counted
-- by the prop's `parts` when the client knows them), lights, and props by name.
function InteriorLayout.count(specs: { Spec }): { parts: number, lights: number, props: { [string]: number }, byRoom: { [string]: number } }
	local c = { parts = 0, lights = 0, props = {}, byRoom = {} }
	for _, s in specs do
		if s.kind == "Light" then
			c.lights += 1
		else
			c.parts += 1
			c.byRoom[s.room] = (c.byRoom[s.room] or 0) + 1
			if s.kind == "Prop" then c.props[s.prop :: string] = (c.props[s.prop :: string] or 0) + 1 end
		end
	end
	return c
end

return InteriorLayout
