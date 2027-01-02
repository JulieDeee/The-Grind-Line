--!strict
-- A home's floor plan, one floor at a time, drawn from the same list of rooms and places its inside
-- is built from (Config/HomePlans), so the phone's plan and the real rooms can't differ (Department
-- 12; the home buying pages, 2026-12-27). The front of the home is at the top, as on the drawings:
-- walls dark, floors warm, the kitchen, bath and laundry grey, windows blue, the front door gold.
--
-- With `places` it shows where furniture goes, numbered: brown when something of the player's stands
-- there. A tap on one opens it.
--
-- Built with the kit's `env`, so Lune draws and checks it off Studio.

local HomeView = if script
	then require((game :: any):GetService("ReplicatedStorage").Shared.Util.HomeView)
	else (require :: any)("../../shared/Util/HomeView")

local FloorPlan = {}

type RGB = { number }
type Box = { u: number, v: number, su: number, sv: number } -- shares of the plan's width and height
export type Frame = { x0: number, x1: number, z0: number, z1: number } -- what the plan covers, in studs

FloorPlan.COLORS = {
	Wall = { 58, 70, 88 },
	Floor = { 237, 224, 205 },
	Outside = { 226, 235, 240 },
	Kept = { 203, 213, 225 },
	Window = { 143, 179, 201 },
	Door = { 245, 184, 61 },
} :: { [string]: RGB }

local LABEL = 12 -- a room name's text size, and about how wide one letter is
local LETTER = 6.4
local STRIP = 1.1 -- studs: how thick a window or the front door is drawn

local function outdoors(room: any): boolean
	local main = room.uses[1]
	return main == "Outdoor" or main == "Balcony" or main == "Terrace"
end

-- What one floor covers: the home itself, and a balcony or terrace that reaches past it.
function FloorPlan.frame(plan: any, storey: number): Frame
	local f = { x0 = -plan.width / 2, x1 = plan.width / 2, z0 = -plan.depth / 2, z1 = plan.depth / 2 }
	for _, room in plan.rooms do
		if room.storey == storey and outdoors(room) then
			for _, r in room.rects do
				f.x0, f.x1 = math.min(f.x0, r.x0), math.max(f.x1, r.x1)
				f.z0, f.z1 = math.min(f.z0, r.z0), math.max(f.z1, r.z1)
			end
		end
	end
	return f
end

local function box(f: Frame, x0: number, x1: number, z0: number, z1: number): Box
	local w, d = f.x1 - f.x0, f.z1 - f.z0
	return { u = (x0 - f.x0) / w, v = (f.z1 - z1) / d, su = (x1 - x0) / w, sv = (z1 - z0) / d }
end
FloorPlan.box = box

-- The home's front door: a doorway in an outside wall that isn't one of its windows (a balcony's
-- glazed door is). As { x0, x1, z0, z1 }, or nil.
function FloorPlan.frontDoor(plan: any): Frame?
	if plan.door then
		return plan.door
	end
	for _, room in plan.rooms do
		if (room.storey or 0) ~= 0 or outdoors(room) then
			continue
		end
		for _, s in room.surfaces do
			if s.group ~= "Walls" or not s.faces then
				continue
			end
			local alongX = s.faceZ ~= 0
			local edge = (if alongX then plan.depth else plan.width) / 2
			if edge - math.abs(s.at) > 1.5 then
				continue
			end
			-- the wall's pieces at the floor, in order; a gap between two is a way through
			local low = {}
			for _, face in s.faces do
				if face.y0 < 0.1 then
					table.insert(low, face)
				end
			end
			table.sort(low, function(a, b)
				return a.a0 < b.a0
			end)
			for i = 1, #low - 1 do
				local from, to = low[i].a1, low[i + 1].a0
				if to - from > 2 then
					local glazed = false
					for _, w in room.windows do
						local at = if alongX then w.x else w.z
						glazed = glazed or (w.door and at > from and at < to)
					end
					if not glazed then
						local out = math.sign(s.at) * edge
						if alongX then
							return { x0 = from, x1 = to, z0 = math.min(s.at, out), z1 = math.max(s.at, out) }
						end
						return { x0 = math.min(s.at, out), x1 = math.max(s.at, out), z0 = from, z1 = to }
					end
				end
			end
		end
	end
	return nil
end

-- The studio's plan, in the same shape as the others: Config/Lifestyle measures it as one room with
-- its own furniture, and it keeps its plain place names ("Sofa", not "Living.Sofa").
function FloorPlan.ofStudio(home: any): any
	local b = home.bounds
	local cx, cz = (b.minX + b.maxX) / 2, (b.minZ + b.maxZ) / 2
	local wall = 0.6
	local w, d = b.maxX - b.minX, b.maxZ - b.minZ
	local function moved(list: { any }): { any }
		local out = {}
		for _, p in list do
			local q: any = table.clone(p)
			q.x -= cx
			q.z -= cz
			-- a decoration's box is what a finger can find, not the picture's own size
			q.w, q.d = p.w or 3, p.d or 3
			table.insert(out, q)
		end
		return out
	end
	local door
	for _, c in home.clear do
		if c.name == "Front door" then
			door = { x0 = c.x - cx - c.w / 2, x1 = c.x - cx + c.w / 2, z0 = d / 2, z1 = d / 2 + wall }
		end
	end
	return {
		id = home.id,
		width = w + wall * 2,
		depth = d + wall * 2,
		storeys = 1,
		door = door,
		plain = true, -- its place ids have no room in front
		middle = { x = cx, z = cz }, -- where its middle is in Config/Lifestyle's own measure
		rooms = {
			{
				id = home.id,
				name = home.name,
				storey = 0,
				uses = { "Studio" },
				paintsWith = home.id, -- (no paint or floors for sale)
				rects = { { x0 = -w / 2, x1 = w / 2, z0 = -d / 2, z1 = d / 2 } },
				surfaces = {},
				windows = {},
				sets = moved(home.keep),
				spots = moved(home.spots),
				decor = moved(home.decor),
			},
		},
	}
end

export type Label = {
	text: string,
	short: string,
	box: Box,
}

-- The rooms' names: each over its biggest part, and "Dining" over the end of an open room where the
-- table goes. A hall or a closet goes without.
function FloorPlan.labels(plan: any, storey: number, f: Frame): { Label }
	local out = {}
	for _, room in plan.rooms do
		local main = room.uses[1]
		if room.storey ~= storey or outdoors(room) or room.paintsWith then
			continue
		end
		local best, size = nil, 0
		for _, r in room.rects do
			local s = (r.x1 - r.x0) * (r.z1 - r.z0)
			if s > size then
				best, size = r, s
			end
		end
		if not best then
			continue
		end
		local short = (string.gsub(room.name, " and .*$", ""))
		if main == "Bathroom" or main == "EnSuite" then
			short = "Bath"
		end
		table.insert(
			out,
			{ text = room.name, short = short, box = box(f, best.x0, best.x1, best.z0, best.z1) }
		)
		if main ~= "Dining" and table.find(room.uses, "Dining") then
			for _, spot in room.spots do
				if spot.kind == "DiningTable" then
					for _, r in room.rects do
						if
							r ~= best
							and spot.x > r.x0
							and spot.x < r.x1
							and spot.z > r.z0
							and spot.z < r.z1
						then
							table.insert(
								out,
								{ text = "Dining", short = "Dining", box = box(f, r.x0, r.x1, r.z0, r.z1) }
							)
						end
					end
				end
			end
		end
	end
	return out
end

export type Options = {
	plan: any,
	storey: number?,
	width: number, -- the room it has, in design px
	most: number?, -- no taller than this
	order: number?,
	places: { any }?, -- Util/HomeBuying's places on this floor, numbered in order
	first: number?, -- the first one's number (1)
	filled: ((placeId: string) -> boolean)?,
	onTap: ((placeId: string) -> ())?,
}

-- Where a piece's name is written: in the middle of its free part (`at`), if that's as tall as the words. A narrow
-- piece's name is longer than the piece is wide: it stays inside the plan (`wide`), and goes when it would lie over
-- a place or a number.
local function nameLine(at: any, long: number, wide: number, covers: { any }): any
	if at.h < LABEL then
		return nil
	elseif long <= at.w then
		return at
	end
	local x = math.clamp(at.x + (at.w - long) / 2, 0, math.max(wide - long, 0))
	local y = at.y + (at.h - LABEL) / 2
	for _, c in covers do
		if x < c.x + c.w and c.x < x + long and y < c.y + c.h and c.y < y + LABEL then
			return nil
		end
	end
	return { x = x, y = y, w = long, h = LABEL }
end

-- Draws it, and returns the frame with its size in design px.
function FloorPlan.draw(kit: any, parent: any, o: Options): (any, number, number)
	local E = kit.env
	local plan, storey = o.plan, o.storey or 0
	local f = FloorPlan.frame(plan, storey)
	local across, deep = f.x1 - f.x0, f.z1 - f.z0
	local wide = o.width
	local tall = wide * deep / across
	if o.most and tall > o.most then
		wide, tall = o.most * across / deep, o.most
	end
	wide, tall = math.floor(wide), math.floor(tall)
	local root = kit.make("Frame", {
		Name = "FloorPlan",
		Size = E.UDim2.fromOffset(wide, tall),
		BackgroundTransparency = 1,
		LayoutOrder = o.order or 0,
		Parent = parent,
	})
	local function part(name: string, b: Box, c: RGB, z: number): any
		return kit.make("Frame", {
			Name = name,
			Position = E.UDim2.fromScale(b.u, b.v),
			Size = E.UDim2.fromScale(b.su, b.sv),
			BackgroundColor3 = kit.color(c),
			ZIndex = z,
			Parent = root,
		})
	end
	local C = FloorPlan.COLORS
	for _, room in plan.rooms do
		if room.storey == storey and outdoors(room) then
			for _, r in room.rects do
				part("Outside", box(f, r.x0, r.x1, r.z0, r.z1), C.Outside, 1)
			end
		end
	end
	local W, D = plan.width / 2, plan.depth / 2
	part("Walls", box(f, -W, W, -D, D), C.Wall, 1)
	for _, room in plan.rooms do
		if room.storey ~= storey or outdoors(room) then
			continue
		end
		local rects = room.rects
		for _, s in room.surfaces do
			if s.group == "Floor" and s.rects then
				rects = s.rects -- (the doorways too)
			end
		end
		for _, r in rects do
			part("Room", box(f, r.x0, r.x1, r.z0, r.z1), C.Floor, 2)
		end
		for _, set in room.sets do
			part(
				"Kept",
				box(f, set.x - set.w / 2, set.x + set.w / 2, set.z - set.d / 2, set.z + set.d / 2),
				C.Kept,
				3
			)
		end
		for _, w in room.windows do
			local x, z = w.x - w.faceX * STRIP / 2, w.z - w.faceZ * STRIP / 2
			local hw = if w.faceZ ~= 0 then w.width / 2 else STRIP / 2
			local hd = if w.faceZ ~= 0 then STRIP / 2 else w.width / 2
			part("Window", box(f, x - hw, x + hw, z - hd, z + hd), C.Window, 3)
		end
	end
	local door = if storey == 0 then FloorPlan.frontDoor(plan) else nil
	if door then
		part("FrontDoor", box(f, door.x0, door.x1, door.z0, door.z1), C.Door, 3)
	end
	if not o.places then
		for _, l in FloorPlan.labels(plan, storey, f) do
			local room = l.box.su * wide - 4
			local words = if #l.text * LETTER <= room then l.text else l.short
			if #words * LETTER <= room and l.box.sv * tall >= LABEL + 2 then
				kit.text("Min", {
					Name = "RoomName",
					Position = E.UDim2.fromScale(l.box.u, l.box.v),
					Size = E.UDim2.fromScale(l.box.su, l.box.sv),
					AutomaticSize = E.Enum.AutomaticSize.None,
					TextXAlignment = E.Enum.TextXAlignment.Center,
					TextWrapped = false,
					TextColor3 = kit.color(kit.surface.inkMuted),
					Text = words,
					ZIndex = 4,
					Parent = root,
				})
			end
		end
		return root, wide, tall
	end
	-- the places, the biggest underneath, and their numbers
	local places = o.places :: { any }
	local boxes: { Box } = {}
	for i, p in places do
		-- (a picture on a wall: as far as the wall)
		boxes[i] = box(
			f,
			math.max(p.x - p.w / 2, f.x0),
			math.min(p.x + p.w / 2, f.x1),
			math.max(p.z - p.d / 2, f.z0),
			math.min(p.z + p.d / 2, f.z1)
		)
	end
	local order = {}
	for i in places do
		table.insert(order, i)
	end
	table.sort(order, function(a, b)
		return boxes[a].su * boxes[a].sv > boxes[b].su * boxes[b].sv
	end)
	local accent = kit.accent
	local spots = HomeView.planNumbers(boxes, wide, tall)
	-- the home's own pieces by name, where nothing else lies over them
	local covers: { { x: number, y: number, w: number, h: number } } = {}
	for i, b in boxes do
		table.insert(covers, { x = b.u * wide, y = b.v * tall, w = b.su * wide, h = b.sv * tall })
		local r = HomeView.NUMBER / 2
		table.insert(covers, { x = spots[i].x - r, y = spots[i].y - r, w = r * 2, h = r * 2 })
	end
	for _, room in plan.rooms do
		for _, set in if room.storey == storey then room.sets else {} do
			if set.name then
				local b = box(f, set.x - set.w / 2, set.x + set.w / 2, set.z - set.d / 2, set.z + set.d / 2)
				local at = HomeView.planLabel(
					{ x = b.u * wide, y = b.v * tall, w = b.su * wide, h = b.sv * tall },
					#set.name,
					covers
				)
				local line = if at then nameLine(at, #set.name * LETTER, wide, covers) else nil
				if line then
					kit.text("Min", {
						Name = "Own",
						Position = E.UDim2.fromOffset(line.x, line.y),
						Size = E.UDim2.fromOffset(line.w, line.h),
						AutomaticSize = E.Enum.AutomaticSize.None,
						TextXAlignment = E.Enum.TextXAlignment.Center,
						TextWrapped = false,
						TextColor3 = kit.color(kit.surface.inkMuted),
						Text = set.name,
						ZIndex = 4,
						Parent = root,
					})
				end
			end
		end
	end
	for z, i in order do
		local p = places[i]
		local mine = o.filled ~= nil and o.filled(p.id)
		local function tap(inst: any)
			if o.onTap then
				E.connect(inst, "Activated", function()
					(o.onTap :: any)(p.id)
				end)
			end
		end
		local b = boxes[i]
		tap(kit.make("TextButton", {
			Name = `Spot{p.id}`,
			Position = E.UDim2.fromScale(b.u, b.v),
			Size = E.UDim2.fromScale(b.su, b.sv),
			BackgroundColor3 = kit.color(if mine then accent else kit.surface.card),
			AutoButtonColor = o.onTap ~= nil,
			Text = "",
			ZIndex = 4 + z,
			Parent = root,
		}, {
			kit.corner(3),
			kit.make("UIStroke", {
				ApplyStrokeMode = E.Enum.ApplyStrokeMode.Border,
				Color = kit.color(accent),
				Thickness = 1,
			}),
		}))
		local number = FloorPlan.number(kit, root, (o.first or 1) + i - 1, mine, HomeView.NUMBER, {
			class = "TextButton",
			Position = E.UDim2.fromOffset(spots[i].x, spots[i].y),
			ZIndex = 5 + #places,
		})
		tap(number)
	end
	return root, wide, tall
end

-- A place's number, on the plan and beside its name.
function FloorPlan.number(
	kit: any,
	parent: any,
	n: number,
	mine: boolean,
	size: number,
	props: { [string]: any }
): any
	local E = kit.env
	local accent = kit.accent
	local given: { [string]: any } = {
		Name = "Number",
		AnchorPoint = E.Vector2.new(0.5, 0.5),
		Size = E.UDim2.fromOffset(size, size),
		BackgroundColor3 = kit.color(if mine then accent else kit.surface.card),
		Text = tostring(n),
		TextColor3 = kit.color(if mine then kit.tokens.COLORS.White else accent),
		Font = E.Enum.Font[kit.tokens.TEXT.Title.font],
		TextSize = kit.tokens.TEXT.Min.size,
		Parent = parent,
	}
	for k, v in props do
		if k ~= "class" then
			given[k] = v
		end
	end
	return kit.make(props.class or "TextLabel", given, {
		kit.corner(nil),
		kit.make("UIStroke", {
			ApplyStrokeMode = E.Enum.ApplyStrokeMode.Border,
			Color = kit.color(if mine then kit.tokens.COLORS.White else accent),
			Thickness = 1.5,
		}),
	})
end

return FloorPlan
