--!strict
-- Util/InteriorLayout (Interior Design; docs/world/SWAPPABLE_INTERIOR_STANDARD.md, "In the interior"):
-- everything a screen draws inside one home, worked out from Residential's plan and the owner's
-- record, as a list of plain specs. The client turns each spec into a part, a model or a light
-- (InteriorController); nothing here touches Roblox, so the whole layout is tested with Lune
-- (tests/interiors.luau), parts counted against the budget included.
--
-- Terms are the plan's (HomePlans): x and z from the middle of the storey's floor part, +z to the
-- front, y up from the floor's top. A part is an axis-aligned box: `pos` its middle, `size` its
-- size along x, y, z. A disc is a flat cylinder: size { across, thickness, across }. A prop is a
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
-- The shell's blinds and lights are hidden while this is drawn (InteriorController).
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
	kind: string, -- "Part", "Disc", "Prop", "Light"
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

local function kitchen(room: any, p: any, units: { string }, out: { Spec })
	local K = Interiors.KITCHEN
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
				part(out, room, name("HobTop"), "InteriorSet", { Room = room.id, Kind = "KitchenHob", Choice = "Standard", Place = "Kitchen" },
					f.at(sl.mid, back + f.D / 2 + 0.05, K.WORKTOP + 0.015), f.box(K.HOB.w, 0.03, K.HOB.d),
					{ material = "SmoothPlastic", color = { 22, 22, 24 }, reflectance = 0.08 }) -- black glass; Glass shows the sky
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

local function laundry(room: any, p: any, choice: string, set: any, out: { Spec })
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

local function bath(room: any, p: any, choice: string, set: any, out: { Spec })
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
	-- on the end wall's tiles (0.1 past the place's end): the bar mixer, the shower's riser and its head
	local wallA = endA - inward * 0.1
	local function endBox(along: number, up: number, out_: number): { number }
		-- a box on the end wall: `along` the wall (in depth), `up`, `out_` from the wall (across)
		return f.box(out_, up, along)
	end
	part(out, room, room.id .. ".Bath.Mixer", "InteriorSet", attrs, f.at(wallA + inward * 0.125, dMid, set.h + 1.2), endBox(0.8, 0.22, 0.25), Interiors.METAL)
	part(out, room, room.id .. ".Bath.Riser", "InteriorSet", attrs, f.at(wallA + inward * 0.1, dMid, set.h + 3.0), endBox(0.08, 3.0, 0.08), Interiors.METAL)
	part(out, room, room.id .. ".Bath.ShowerHead", "InteriorSet", attrs, f.at(wallA + inward * 0.3, dMid, set.h + 4.55), endBox(0.5, 0.1, 0.5), Interiors.METAL)
end

local function basin(room: any, p: any, choice: string, set: any, out: { Spec })
	local f = frame(p)
	prop(out, room, room.id .. ".Basin", p.id, "Basin", choice, set.prop, f.at(0, -f.D / 2 + set.d / 2, set.h / 2), set.w, set.h, set.d, { f.fx, f.fz }, true)
	if set.mirror then
		local m = set.mirror
		part(out, room, room.id .. ".Basin.Mirror", "InteriorSet", { Room = room.id, Kind = "Mirror", Choice = choice, Place = p.id },
			f.at(0, -f.D / 2 + TILE_OFF + 0.03, m.bottom + m.h / 2), f.box(m.w, m.h, 0.06), Interiors.MIRROR)
	end
end

local function toilet(room: any, p: any, choice: string, set: any, out: { Spec })
	local f = frame(p)
	prop(out, room, room.id .. ".Toilet", p.id, "Toilet", choice, set.prop, f.at(0, -f.D / 2 + set.d / 2, set.h / 2), set.w, set.h, set.d, { f.fx, f.fz }, true)
end

local SET_DRAW = { Laundry = laundry, Bath = bath, Basin = basin, Toilet = toilet }

local function sets(room: any, pkg: any, out: { Spec })
	for _, p in room.sets do
		if p.kind == "Kitchen" then
			kitchen(room, p, pkg.kitchen, out)
		else
			local choice = pkg.sets[room.id .. "." .. p.id]
			local set = choice and (Interiors.SETS :: any)[choice]
			local draw = set and SET_DRAW[set.kind]
			if draw then draw(room, p, choice, set, out) end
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
			sets(room, pkg, out)
			lights(room, pkg, out, has)
			blinds(room, pkg, out)
			linings(room, out)
		end
	end
	if mirrored then mirror(out) end
	return out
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
