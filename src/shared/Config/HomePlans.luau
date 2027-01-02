--!strict
-- The rooms and places inside each home plan (Residential Development; the frame of
-- docs/world/SWAPPABLE_INTERIOR_STANDARD.md, section 2). Interior Design draws the inside on it.
--
-- One file, in two places in Studio, always the same text:
--   * Shared.Config.HomePlans: what the game reads (Gameplay's Config/Homes, Interior Design's drawing);
--   * ServerStorage.WestbridgeKit.HomePlans: beside OfficePark, which draws the floor plan sheet on
--     Mr. Lockwood's desk from it. The kit is for building only; players' screens can't read it.
-- Pure Luau, no requires. Checked by tools/westbridge-build/HomePlansCheck.luau (Lune), which also reads the numbers
-- the flats were built from in Residential.luau.
--
-- First plan: AP1, block A's flat (Linden Court Apartments), as approved by Julie on 2026-12-21
-- (sheet 31), with the chest of drawers moved and the bathroom's places added on 2026-12-23 and 24. Julie
-- approved its inside and twelve places to decorate on 2027-01-01 (docs/world/APPROVALS_2027-01-01.md, 23).
--
-- WRITTEN in the plan drawings' own terms: lx across from the end wall, lz back from the front wall's
-- outer face. GIVEN OUT in the standard's: x and z from the middle of the storey's floor part, +z to
-- the front (the balcony side), y up from the floor's top, so x = lx - W/2 and z = D/2 - lz.
-- `faceX, faceZ`: the way a piece, a wall or a window faces, into the room.
--
-- No home here has a price or a level: those are Gameplay's, in the game's own files.

export type Rect = { x0: number, x1: number, z0: number, z1: number }
export type Face = { a0: number, a1: number, y0: number, y1: number } -- along the wall, and up
export type Surface = {
	id: string,
	group: string, -- Walls, Floor, Ceiling, Tiles, Splashback
	faceX: number,
	faceZ: number,
	at: number?, -- a wall's plane: its x if it faces along x, else its z
	faces: { Face }?, -- a wall's pieces, cut round its doors and windows
	rects: { Rect }?, -- a floor's or a ceiling's pieces
}
export type Place = {
	id: string,
	kind: string,
	x: number,
	z: number,
	w: number, -- along x
	d: number, -- along z
	faceX: number,
	faceZ: number,
	height: number?, -- studs above the floor (decoration places)
	on: string?, -- a decoration place on top of a piece or a set: only while that stands there
	proposed: boolean?, -- not on an approved drawing yet
}
export type Light = { id: string, kind: string, x: number, y: number, z: number, range: number }
export type Window = {
	id: string,
	x: number,
	z: number,
	width: number,
	sill: number,
	head: number,
	faceX: number,
	faceZ: number,
	door: boolean?,
	frosted: boolean?,
	showsInside: boolean,
}
export type Room = {
	id: string,
	name: string,
	storey: number,
	uses: { string },
	paintsWith: string?, -- takes another room's walls and floor, and isn't sold on its own
	rects: { Rect },
	height: number,
	surfaces: { Surface },
	lights: { Light },
	windows: { Window },
	sets: { Place },
	spots: { Place },
	decor: { Place },
	clear: { any }, -- rectangles with a name, always kept free
}
-- Where a player stands, and the way they face, on the home's ground floor: just inside the front door, clear
-- of its swing (starting the game at home), and in front of it outside (the way to a visit). `floorY`: the
-- place's ground, up from the floor part's top.
export type Stand = { x: number, z: number, floorY: number, faceX: number, faceZ: number }
export type Plan = {
	id: string,
	width: number,
	depth: number,
	storeys: number,
	arrive: { inside: Stand, outside: Stand },
	rooms: { Room },
}

local HomePlans = {}

-- Which way: a piece's or a wall's facing, in x and z
local WAY = {
	front = { 0, 1 },
	back = { 0, -1 },
	left = { -1, 0 },
	right = { 1, 0 },
}

-- A wall's pieces round its openings { from, to, sill, head }: one strip over the highest opening, the
-- full length, then upright pieces. As few as a plain cut allows (each one is a part on the screen).
local function cut(a0: number, a1: number, height: number, openings: { { number } }): { Face }
	if #openings == 0 then
		return { { a0 = a0, a1 = a1, y0 = 0, y1 = height } }
	end
	local list = table.clone(openings)
	table.sort(list, function(p, q)
		return p[1] < q[1]
	end)
	local top = 0
	for _, o in list do
		top = math.max(top, o[4])
	end
	local out: { Face } = {}
	local function add(p: number, q: number, y0: number, y1: number)
		if q - p > 0.01 and y1 - y0 > 0.01 then
			table.insert(out, { a0 = p, a1 = q, y0 = y0, y1 = y1 })
		end
	end
	add(a0, a1, top, height)
	local at = a0
	for _, o in list do
		add(at, o[1], 0, top)
		add(o[1], o[2], 0, o[3])
		add(o[1], o[2], o[4], top)
		at = o[2]
	end
	add(at, a1, 0, top)
	return out
end

-- The writer: everything below is given in lx, lz and turned into the standard's terms here.
local function writer(W: number, D: number, height: number)
	local function X(lx: number): number
		return lx - W / 2
	end
	local function Z(lz: number): number
		return D / 2 - lz
	end
	local w = {}

	function w.rect(lx0: number, lx1: number, lz0: number, lz1: number): Rect
		return { x0 = X(lx0), x1 = X(lx1), z0 = Z(lz1), z1 = Z(lz0) }
	end
	function w.clear(name: string, lx0: number, lx1: number, lz0: number, lz1: number): any
		local r: any = w.rect(lx0, lx1, lz0, lz1)
		r.name = name
		return r
	end
	-- A wall: the plane it stands on (lz for one facing front or back, lx for left or right), its two
	-- ends along the other one, and its openings { from, to, sill, head } in the same terms.
	function w.wall(
		id: string,
		way: string,
		plane: number,
		from: number,
		to: number,
		openings: { { number } }?,
		group: string?
	): Surface
		local f = WAY[way]
		local along = f[2] ~= 0 -- it runs along x
		local ops: { { number } } = {}
		for _, o in openings or {} do
			table.insert(
				ops,
				if along then { X(o[1]), X(o[2]), o[3], o[4] } else { Z(o[2]), Z(o[1]), o[3], o[4] }
			)
		end
		return {
			id = id,
			group = group or "Walls",
			faceX = f[1],
			faceZ = f[2],
			at = if along then Z(plane) else X(plane),
			faces = if along then cut(X(from), X(to), height, ops) else cut(Z(to), Z(from), height, ops),
		}
	end
	function w.flat(id: string, rects: { Rect }): Surface
		return { id = id, group = id, faceX = 0, faceZ = 0, rects = rects }
	end
	function w.light(n: number, lx: number, lz: number, range: number): Light
		return {
			id = "CeilingLight" .. n,
			kind = "CeilingLight",
			x = X(lx),
			y = height,
			z = Z(lz),
			range = range,
		}
	end
	-- A window in the outside wall at `plane`, from..to along it; it faces into the room
	function w.window(
		n: number,
		way: string,
		plane: number,
		from: number,
		to: number,
		sill: number,
		head: number,
		extra: any?
	): Window
		local f = WAY[way]
		local mid = (from + to) / 2
		local e = extra or {}
		return {
			id = "Window" .. n,
			x = if f[2] ~= 0 then X(mid) else X(plane),
			z = if f[2] ~= 0 then Z(plane) else Z(mid),
			width = to - from,
			sill = sill,
			head = head,
			faceX = f[1],
			faceZ = f[2],
			door = e.door,
			frosted = e.frosted,
			showsInside = false, -- every window of the 33 homes has a blind
		}
	end
	-- A set, a spot or a place outside: the ground it may use
	function w.place(
		id: string,
		kind: string,
		lx0: number,
		lx1: number,
		lz0: number,
		lz1: number,
		way: string,
		extra: any?
	): Place
		local f = WAY[way]
		local p: any = {
			id = id,
			kind = kind,
			x = X((lx0 + lx1) / 2),
			z = Z((lz0 + lz1) / 2),
			w = lx1 - lx0,
			d = lz1 - lz0,
			faceX = f[1],
			faceZ = f[2],
		}
		for k, v in extra or {} do
			p[k] = v
		end
		return p
	end
	function w.stand(lx: number, lz: number, floorY: number, way: string): Stand
		return { x = X(lx), z = Z(lz), floorY = floorY, faceX = WAY[way][1], faceZ = WAY[way][2] }
	end
	-- A decoration: a point on a wall or on top of something
	function w.decor(
		id: string,
		kind: string,
		lx: number,
		lz: number,
		up: number,
		way: string,
		extra: any?
	): Place
		local p: any = w.place(id, kind, lx, lx, lz, lz, way, extra)
		p.height = up
		return p
	end
	return w
end

----------------------------------------------------------------------------------------------------
-- AP1: block A's flat, 37 x 37 outside, one storey, 11.0 from floor to ceiling
----------------------------------------------------------------------------------------------------
-- Inside faces: the outside walls' at 1 and 36, partitions 0.4 thick. The living room, the kitchen and
-- the dining end are one open room round the hall, with one floor all the way through (Interior
-- Design, 2026-12-27). The hall and the laundry closet take the living room's walls and floor, so the
-- flat has three rooms to paint: the living room, the bedroom and the bathroom.
local function ap1(): Plan
	local H = 11
	local w = writer(37, 37, H)
	local DOOR = 7.6 -- the room doors' height; the front door's is 7.8

	local living = { w.rect(1, 36, 1, 15.6), w.rect(24, 36, 15.6, 16), w.rect(23.6, 36, 21.4, 36) }
	local hall = {
		w.rect(14.4, 36, 16, 21.4), -- the hall
		w.rect(14.4, 18.4, 21.8, 26), -- the laundry closet
	}
	local hallFloor = {
		hall[1],
		hall[2],
		w.rect(14, 14.4, 16.9, 20.5), -- in the doorways, which go with the hall: the bedroom's,
		w.rect(14.8, 18, 21.4, 21.8), -- the closet's
		w.rect(19.2, 22.8, 21.4, 21.8), -- and the bathroom's
	}
	local bedroom = { w.rect(1, 14, 16, 36) }
	local bathroom = { w.rect(18.8, 23.2, 21.8, 26.4), w.rect(14.4, 23.2, 26.4, 36) }

	return {
		id = "AP1",
		width = 37,
		depth = 37,
		storeys = 1,
		arrive = {
			inside = w.stand(28, 18.7, 0, "front"), -- in the hall, looking at the living room
			outside = w.stand(39.5, 18.7, 0, "left"), -- on the landing, looking at the door
		},
		rooms = {
			{
				id = "Living",
				name = "Living room and kitchen",
				storey = 0,
				uses = { "Living", "Kitchen", "Dining" },
				rects = living,
				height = H,
				surfaces = {
					w.wall(
						"WallFront",
						"back",
						1,
						1,
						36,
						{ { 2, 11.4, 2.6, 9.4 }, { 12.8, 16.4, 0, 8 }, { 17.8, 30, 2.6, 9.4 } }
					),
					w.wall("WallLeft", "right", 1, 1, 15.6, { { 4, 12, 2.6, 9.4 } }),
					w.wall("WallBack", "front", 15.6, 1, 24), -- the TV's
					w.wall("WallEnd", "right", 24, 15.6, 16), -- that wall's end, where the hall opens
					w.wall("WallRight", "left", 36, 1, 16), -- the kitchen's
					w.wall("WallLeft2", "right", 23.6, 21.4, 36), -- the dining end's three
					w.wall("WallBack2", "front", 36, 23.6, 36, { { 25, 33, 2.6, 8.6 } }),
					w.wall("WallRight2", "left", 36, 21.4, 36),
					w.wall("Splashback", "left", 36, 2, 15, nil, "Splashback"), -- the length it may use; its height is Interior Design's
					w.flat("Floor", living),
					w.flat("Ceiling", living),
				},
				lights = {
					w.light(1, 6.8, 8.3, 16),
					w.light(2, 18.5, 8.3, 16),
					w.light(3, 30.2, 8.3, 16),
					w.light(4, 29.8, 28.9, 16), -- over the table
				},
				windows = {
					w.window(1, "back", 1, 2, 11.4, 2.6, 9.4),
					w.window(2, "back", 1, 12.8, 16.4, 0, 8, { door = true }), -- the balcony's glazed door
					w.window(3, "back", 1, 17.8, 30, 2.6, 9.4),
					w.window(4, "right", 1, 4, 12, 2.6, 9.4),
					w.window(5, "front", 36, 25, 33, 2.6, 8.6),
				},
				sets = {
					-- four units of 3 and a filler, the fridge one of them; 3.2 deep
					w.place("Kitchen", "Kitchen", 32.8, 36, 2, 15, "left"),
				},
				spots = {
					w.place("Sofa", "Sofa", 1.6, 12.2, 1.2, 6.4, "back"),
					w.place("TV", "TV", 2.9, 10.9, 13.5, 15.6, "front"),
					w.place("DiningTable", "DiningTable", 26.4, 33.2, 26.3, 31.5, "front"), -- the table for four, or for two
					w.place("Armchair", "Armchair", 19, 23, 1.2, 5.2, "back"), -- low, before the front window
					w.place("Bookshelf", "Bookshelf", 11, 15.4, 14.1, 15.6, "front"), -- beside the TV
					w.place("FloorLamp", "FloorLamp", 21.4, 23.8, 13.1, 15.5, "front"), -- the end of the TV's wall
					-- flat on the floor, under the sofa and the TV: a rug may lie on a way through
					w.place("Rug", "Rug", 1.2, 13.2, 2.2, 13.2, "front"),
				},
				decor = {
					w.decor("Picture1", "Wall", 18.2, 15.6, 6.5, "front"), -- right of the TV, past the bookshelf
					w.decor("Picture2", "Wall", 23.6, 28.9, 6.5, "right"), -- the dining end, each side
					w.decor("Picture3", "Wall", 36, 28.9, 6.5, "left"),
				},
				clear = {
					w.clear("Balcony door", 12.3, 16.9, 1, 5),
					w.clear("Balcony door to the hall", 12.3, 32.8, 6.4, 9.9),
					w.clear("Kitchen and hall opening", 28.3, 32.8, 2, 16),
					w.clear("In front of the TV", 2.9, 10.9, 10.5, 13.5),
					w.clear("Way in to the table", 23.6, 36, 21.4, 25.4),
				},
			},
			{
				id = "Hall",
				name = "Hall and laundry closet",
				storey = 0,
				uses = { "Hall", "Laundry" },
				paintsWith = "Living",
				rects = hall,
				height = H,
				surfaces = {
					w.wall("WallFront", "back", 16, 14.4, 24),
					w.wall("WallLeft", "right", 14.4, 16, 21.4, { { 16.9, 20.5, 0, DOOR } }),
					w.wall(
						"WallBack",
						"front",
						21.4,
						14.4,
						23.6,
						{ { 14.8, 18, 0, DOOR }, { 19.2, 22.8, 0, DOOR } }
					),
					w.wall("WallRight", "left", 36, 16, 21.4, { { 16.6, 20.8, 0, 7.8 } }), -- the front door's
					-- inside the closet: mostly behind the washer and dryer
					w.wall("WallLeft2", "right", 14.4, 21.8, 26),
					w.wall("WallBack2", "front", 26, 14.4, 18.4),
					w.wall("WallRight2", "left", 18.4, 21.8, 26),
					w.flat("Floor", hallFloor),
					w.flat("Ceiling", hall),
				},
				lights = { w.light(1, 19.2, 18.7, 14) },
				windows = {},
				sets = { w.place("Laundry", "Laundry", 14.4, 18.4, 22.8, 26, "front") }, -- brings the closet's doors
				spots = {}, -- a hall has none: it's the way through
				decor = {
					w.decor("Picture1", "Wall", 19.2, 16, 6.5, "back"),
				},
				clear = { w.clear("The hall", 14.4, 36, 16, 21.4) },
			},
			{
				id = "Bedroom1",
				name = "Bedroom",
				storey = 0,
				uses = { "Bedroom" },
				rects = bedroom,
				height = H,
				surfaces = {
					w.wall("WallFront", "back", 16, 1, 14),
					w.wall("WallLeft", "right", 1, 16, 36, { { 24, 32, 2.6, 8.6 } }),
					w.wall("WallBack", "front", 36, 1, 14), -- the headboard's
					w.wall("WallRight", "left", 14, 16, 36, { { 16.9, 20.5, 0, DOOR } }),
					w.flat("Floor", bedroom),
					w.flat("Ceiling", bedroom),
				},
				lights = { w.light(1, 7.5, 21, 14), w.light(2, 7.5, 31, 14) },
				windows = { w.window(1, "right", 1, 24, 32, 2.6, 8.6) },
				sets = {},
				spots = {
					w.place("Bed", "Bed", 5.8, 14, 24.5, 36, "front"), -- the head on the back wall
					w.place("SideTable", "SideTable", 3.2, 5.8, 33.4, 36, "front"),
					w.place("Wardrobe1", "Wardrobe", 1.2, 3.3, 16, 18, "back"),
					w.place("Wardrobe2", "Wardrobe", 3.4, 5.5, 16, 18, "back"),
					w.place("DressingTable", "DressingTable", 5.7, 8.7, 16, 18, "back"),
					w.place("Chest", "Chest", 1, 3, 20.4, 24, "right"),
				},
				decor = {
					w.decor("Picture1", "Wall", 9.9, 36, 8.6, "front"), -- over the bed
					w.decor("Picture2", "Wall", 1, 21.3, 8.6, "right"), -- over the chest, clear of what stands on it
					w.decor("Tabletop1", "Tabletop", 2, 22.2, 4, "right", { on = "Chest" }),
				},
				clear = {
					w.clear("Bedroom door", 9, 14, 16.4, 21),
					w.clear("In front of the wardrobes", 1.2, 9, 18, 20.4),
					w.clear("The foot of the bed", 3, 14, 20.4, 24.5),
					w.clear("Beside the bed", 1, 5.8, 24.5, 33.4),
				},
			},
			{
				id = "Bathroom",
				name = "Bathroom",
				storey = 0,
				uses = { "Bathroom" },
				rects = bathroom,
				height = H,
				surfaces = {
					w.wall("WallFront", "back", 21.8, 18.8, 23.2, { { 19.2, 22.8, 0, DOOR } }),
					w.wall("WallLeft2", "right", 18.8, 21.8, 26.4), -- the closet's side and back
					w.wall("WallFront2", "back", 26.4, 14.4, 18.8),
					w.wall("WallLeft", "right", 14.4, 26.4, 36),
					w.wall("WallBack", "front", 36, 14.4, 23.2, { { 16.5, 20.5, 4, 8.6 } }),
					w.wall("WallRight", "left", 23.2, 21.8, 36),
					-- where tiles may go, behind the bath, the basin and the toilet; how high is Interior Design's
					w.wall("TilesLeft", "right", 14.4, 26.4, 36, nil, "Tiles"),
					w.wall("TilesBack", "front", 36, 14.4, 23.2, { { 16.5, 20.5, 4, 8.6 } }, "Tiles"),
					w.wall("TilesRight", "left", 23.2, 32.4, 36, nil, "Tiles"),
					w.flat("Floor", bathroom),
					w.flat("Ceiling", bathroom),
				},
				lights = { w.light(1, 18.8, 31.2, 14) },
				windows = { w.window(1, "front", 36, 16.5, 20.5, 4, 8.6, { frosted = true }) },
				sets = {
					w.place("Bath", "Bath", 14.5, 23, 32.4, 36, "front"),
					w.place("Basin", "Basin", 14.4, 16.5, 26.4, 29.4, "right"),
					w.place("Toilet", "Toilet", 14.4, 17.8, 29.9, 31.9, "right"),
				},
				spots = {},
				decor = {
					w.decor("Picture1", "Wall", 23.2, 29, 7, "left"), -- facing the basin
				},
				clear = {
					w.clear("Bathroom door", 18.8, 23.2, 21.8, 26.4),
					w.clear("The bathroom's floor", 17.8, 23.2, 26.4, 32.4),
				},
			},
			{
				-- The upper flats' balcony, inside its glass guard; its floor is 0.1 below the room's.
				-- (A1 has a walled terrace instead, and isn't for sale: Ms. Young lives there.)
				id = "Balcony",
				name = "Balcony",
				storey = 0,
				uses = { "Outdoor" },
				rects = { w.rect(8.32, 29.68, -5.68, 0) },
				height = 0,
				surfaces = {}, -- the shell's own
				lights = {},
				windows = {},
				sets = {},
				-- For the outdoor pieces, which aren't on sale. Between the door's way and each end
				spots = {
					w.place("Bench", "Bench", 18, 24.4, -3.2, -0.2, "front", { proposed = true }),
					w.place("PatioTable", "PatioTable", 24.4, 26.8, -2.6, -0.2, "front", { proposed = true }),
				},
				decor = {
					w.place("Planter1", "Planter", 8.5, 10.9, -2.6, -0.2, "front", { proposed = true }),
					w.place("Planter2", "Planter", 27.1, 29.5, -2.6, -0.2, "front", { proposed = true }),
				},
				clear = { w.clear("Balcony door", 12.3, 16.9, -5.68, 0) },
			},
		},
	} :: any
end

HomePlans.PLANS = { AP1 = ap1() } :: { [string]: Plan }

-- The homes on each plan that a player can own one day. (A1 is Ms. Young's.) An id never changes once
-- anyone has owned the home: it's the save's key. The east flats are the west ones mirrored.
-- EVERY ENTRY HERE IS FOR SALE once homes open (Gameplay's Config/Homes reads this list). So a home is added
-- only when Julie has approved its finished inside; until then its plan can stand in PLANS on its own. Never
-- the five homes where customers live: A1, 7 Linden Court, and 1, 2 and 3 Willow Crescent.
HomePlans.HOMES = {
	LindenApartmentsA2 = { plan = "AP1", mirrored = false },
	LindenApartmentsA3 = { plan = "AP1", mirrored = true },
	LindenApartmentsA4 = { plan = "AP1", mirrored = false },
	LindenApartmentsA5 = { plan = "AP1", mirrored = true },
} :: { [string]: { plan: string, mirrored: boolean } }

-- A plan turned left to right: x becomes -x, and so does the way a thing faces along x. Every id stays,
-- so a layout or a color saved for A2 reads the same in A3.
function HomePlans.mirror(plan: Plan): Plan
	local function turn(v: any): any
		if type(v) ~= "table" then
			return v
		end
		local out: any = {}
		for k, x in v do
			out[k] = turn(x)
		end
		if type(v.x) == "number" then
			out.x = -v.x
		end
		if type(v.faceX) == "number" then
			out.faceX = if v.faceX == 0 then 0 else -v.faceX
		end
		if type(v.x0) == "number" then
			out.x0, out.x1 = -v.x1, -v.x0
		end
		if v.faces then
			if v.faceX ~= 0 then
				out.at = -v.at
			else
				for _, f in out.faces do
					f.a0, f.a1 = -f.a1, -f.a0
				end
			end
		end
		return out
	end
	return turn(plan)
end

-- The plan of one home, already mirrored if the home is.
function HomePlans.forHome(homeId: string): Plan?
	local home = HomePlans.HOMES[homeId]
	local plan = home and HomePlans.PLANS[home.plan]
	if not plan then
		return nil
	end
	return if home.mirrored then HomePlans.mirror(plan) else plan
end

return HomePlans
