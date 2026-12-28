--!nocheck
-- (Milestone 12.3f) Lakeside Event Rentals: the event equipment rental business on site 8 (Commerce
-- Way and the Service Road). Approved concept 2026-12-17: docs/world/westbridge/18 and 19
-- (tools/westbridge-plan/event-rental.luau), with the approval's additions:
--   the warehouse (x -348..-284, z -728..-664): dove grey ribbed cladding on a graphite base, a plum
--   ribbed parapet with champagne coping, clerestory windows; the white name panel on its north face;
--   three docks in a truck well off the Service Road (dock 1 RETURNS IN, docks 2-3 LOAD-OUT) under a
--   plum canopy; the ground-level van and will-call door at the north end.
--   the front block (x -284..-246, z -728..-676), two storeys (the upper floor at 11): the showroom's
--   full glazing on Commerce Way under a plum band, a warm white render, the plum parapet; the
--   signature entrance canopy (three marquee peaks, the scalloped valance) over the entrance.
--   the tent yard (drying and inspection, a low plum fence), the staff yard behind a plum ribbed
--   screen, the forecourt with the monument sign, two maples, the sandstone bed, the hedge.
--   the second accessible stall (approved: with a clear accessible route): Parking.East opposite the
--   side door, a hatched access aisle with a curb ramp to the walkway, the walkway level to the side
--   door and the forecourt.
-- Inside, the event cycle: plan (the showroom and the planning studio) -> pick (storage) -> stage
-- (a lane behind each dock) -> load out (docks 2-3, the van door) -> the event -> return (dock 1)
-- -> care (wash bay, tent care, repairs; soiled linen bagged for Brightwater) -> restock.
--   Showroom  three event displays (an elegant wedding reception, a corporate conference, a private
--             celebration with cocktails), the samples wall, reception, consultation desks, the
--             will-call counter, the stair and lift, WCs, the office.
--   Studio    the upper floor: the event planning studio (the planning table, material samples,
--             furniture catalogs, mood boards), dispatch with TODAY'S EVENTS, the manager's office,
--             the staff room, the archive.
--   Warehouse staging lanes, the van bay, returns and the wash bay, tent care and the drying loft,
--             repairs, the forklift bay, the racks, chair stacks, table carts, staging and dance
--             floors, arches, cocktail tables.
-- The finishing pass (2026-12-17, the review): the warehouse's four high-bays widened to reach the
-- floor; wall moulding, framed photographs of events Lakeside dressed, panelled reception and
-- will-call counters; the softer arch, flower wall and centrepieces; real fabric samples (satin,
-- velvet, cotton, linen in eight colours); banquet seating in the corporate display; working
-- restroom doors; portfolios, sample books and planners' things upstairs; the truck and van in the
-- approved livery; the front maple moved so the warehouse's name shows better from Commerce Way.
-- The equipment is the shared event kit (EventKit.luau, reused in every town). Linen is Brightwater's
-- (washed by Star Laundry); Lakeside rents equipment, furniture and tableware.
-- Palette: plum, warm white, dove grey, graphite, champagne; gold chairs. Font: Josefin Sans.
-- Game safety: no JobType anywhere; the ServicePoints use the new, inert PlaceId
-- "LakesideEventRentals"; workstations carry Station, StationNumber and Area (attributes only: no
-- mechanics, pay or XP). Grind Line Test ONLY; see README.md: EventRental.build("Site"), then Shell,
-- Docks, Showroom, Studio, Warehouse. Site must run after CommercePark Aprons (it sets the plot's
-- apron aside and cuts the ground for the truck well).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)
local K = require(script.Parent.CPKit)
local H = require(script.Parent.Hospitality)
local EK = require(script.Parent.EventKit)
local Stairs = require(script.Parent.Stairs)

local ER = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local box = Build.box
local wall, runs, onFace, light = K.wall, K.runs, K.onFace, K.light
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball

-- plan (world studs; north is -Z)
local PLOT = { x0 = -348, x1 = -238, z0 = -749, z1 = -656 }
local WH = { x0 = -348, x1 = -284, z0 = -728, z1 = -664, eave = 26, top = 28 }
local FB = { x0 = -284, x1 = -246, z0 = -728, z1 = -676, eave = 20, top = 22 }
local CANOPY = { x0 = -282, x1 = -250, z0 = -744, z1 = -730, eave = 9, peaks = { 15, 16, 15 } }
-- (Julie's yes, 2026-12-28) The path along the warehouse's north wall to the yard door is only 1.8 clear
-- between the wall's base and the tent yard's fence (Gameplay's find). YARD_SHIFT moves the yard's south fence that far
-- north, toward Commerce Way, and the path's paving widens with it (2 to 4.4; 4.1 clear at the posts):
--   the lawn ends at the fence; the side fences end there too, their middle posts staying where they are;
--   the two tent pallets step 1.8 further into the yard, clear of the fence (PALLET_Z); the gate's pad stays as it is.
-- 0 builds the yard as before. ER.yardPath() makes the same change in the place, without rebuilding the site.
local YARD_SHIFT = 2.4 -- Julie's yes, 2026-12-28 (0 builds the yard as it was)
local YARD = { x0 = -346, x1 = -290, z0 = -747, z1 = -730 - YARD_SHIFT } -- the tent yard
local PALLET_Z = YARD_SHIFT > 0 and -735.0 or -733.2 -- the tent pallets' middles (3.2 deep)
local STAFF = { x0 = -284, x1 = -240, z0 = -676, z1 = -656 }
-- the truck well: side walls 1 thick, their inner faces at z -708 (as drawn) and -664 (the vehicle
-- checks, event-rental-checks "built"); the pad at the docks, the ramp up to the Service Road
local WELL = { x0 = -388, x1 = -348, z0 = -709, z1 = -663, pad = -3.0, base = -3.4, rampAt = -368 }
local DOCKS = { { z = -671, n = 1, use = "RETURNS IN" }, { z = -685, n = 2, use = "LOAD-OUT" }, { z = -699, n = 3, use = "LOAD-OUT" } }
local VANDOOR = { z0 = -724, z1 = -712 }
local ENTRY = { x0 = -269, x1 = -263 }
local SIDEDOOR = { z0 = -723, z1 = -719 }
local YARDDOOR = { x0 = -328, x1 = -320 }
local INNERDOOR = { z0 = -698, z1 = -694 }
local STAIR = { x0 = -284, x1 = -276, z0 = -690, z1 = -677 } -- the dog-leg stair's well
local FLOOR, Y = 0.8, 0.2 -- the floors (sidewalk level), the paving
local UP = 11 -- the upper floor
local CEIL = 19.4 -- the upper rooms' ceiling (the ground floor's: UP - 0.7)
local DOORTOP, DOCKTOP = 8.8, 11.6
local LIGHTS = 0 -- lights added (the budget is 16)

local BRAND = EK.FONT_BOLD -- Josefin Sans Bold for the name, Semi Bold for signs
local SIGNF = EK.FONT
local PLUM_C = rgb(94, 43, 92) -- #5E2B5C
local PLUMD_C = rgb(67, 32, 63)
local WARM_C = rgb(245, 241, 234)
local DOVE_C = rgb(184, 180, 174)
local GRAPH_C = rgb(62, 60, 64)
local CHAMP_C = rgb(217, 192, 140)
local WHITE_T = rgb(250, 250, 246)
local CHAMP_T = rgb(230, 208, 160)

-- looks
local PLUM = { color = PLUM_C }
local PLUMM = { color = PLUM_C, finish = Build.Finish.Metal }
local PLUMRIB = { color = PLUM_C, finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local CLAD = { color = DOVE_C, finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local RENDER = { color = WARM_C, finish = Build.Finish.Plaster }
local GRAPHITE = { color = GRAPH_C }
local GRAPHM = { color = GRAPH_C, finish = Build.Finish.Metal }
local CHAMP = { color = CHAMP_C, finish = Build.Finish.Metal }
local WHITEP = { color = rgb(250, 250, 248) } -- the name panels
local GLASS = { color = rgb(157, 183, 198), finish = Build.Finish.Glass, transparency = 0.5, reflectance = 0.12 }
local LEAF = { color = rgb(157, 183, 198), finish = Build.Finish.Glass, transparency = 0.55, reflectance = 0.1, collide = false }
local SKY = { color = rgb(214, 228, 236), finish = Build.Finish.Glass, transparency = 0.45, reflectance = 0.08, shadow = false }
local BALGLASS = { color = rgb(200, 220, 228), finish = Build.Finish.Glass, transparency = 0.55 }
local CONCRETE = { color = rgb(144, 148, 154), finish = { material = Enum.Material.Concrete } }
local YARDC = { color = rgb(150, 152, 156), finish = { material = Enum.Material.Concrete } }
local FLOORW = { color = rgb(128, 134, 142), finish = { material = Enum.Material.Concrete }, reflectance = 0.03 }
local EPOXY = { color = rgb(112, 122, 128), finish = { material = Enum.Material.SmoothPlastic }, reflectance = 0.06 } -- the wash bay
local OAKFLOOR = { color = rgb(206, 178, 140), finish = Build.Finish.Hardwood }
local OAK = { color = rgb(200, 164, 116), finish = Build.Finish.Wood }
local PAVERS = { color = rgb(201, 191, 168), finish = { material = Enum.Material.Pavement } }
local PAVERD = { color = rgb(160, 148, 128), finish = { material = Enum.Material.Pavement } }
local LINING = { color = rgb(244, 242, 236), finish = Build.Finish.Plaster }
local ROOFM = { color = rgb(120, 124, 128), finish = { material = Enum.Material.Slate } } -- the roof membrane
local METAL = { color = rgb(150, 154, 158), finish = Build.Finish.Metal }
local STEEL = { color = rgb(196, 200, 204), finish = Build.Finish.Metal }
local DARK = { color = rgb(44, 46, 50), finish = Build.Finish.Metal }
local RUBBER = { color = rgb(28, 28, 30), finish = { material = Enum.Material.Rubber } }
local SAFETY = { color = rgb(234, 188, 34) }
local GALV = { color = rgb(176, 182, 186), finish = { material = Enum.Material.Metal, variant = "GL_RibbedCladding" } }
local GHOST = { transparency = 1, collide = false, shadow = false }
local NEON = { color = rgb(255, 246, 228), finish = { material = Enum.Material.Neon }, collide = false, shadow = false }
local FABRIC = { color = rgb(250, 249, 245), finish = { material = Enum.Material.SmoothPlastic } } -- the canopy
local SAND = { color = rgb(206, 186, 152), finish = { material = Enum.Material.Sandstone } }
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local PAINT = L.paint
local YPAINT = L.yellow
-- small decor: no collision, no shadow
local function deco(c, mat) return { color = c, finish = { material = mat or Enum.Material.SmoothPlastic }, collide = false, shadow = false } end
local DARKS = deco(rgb(34, 34, 38))
local CHAMPL = { color = CHAMP_C, finish = Build.Finish.Metal, collide = false, shadow = false }
local WHITEL = deco(rgb(252, 252, 250))
-- the event linens (Brightwater's colours) for swatches and napkins
local LINENS = { rgb(244, 196, 200), rgb(184, 226, 206), rgb(204, 188, 230), rgb(250, 236, 160), rgb(250, 204, 170), rgb(176, 210, 240), rgb(170, 190, 150), rgb(214, 180, 100), rgb(122, 36, 58), rgb(40, 52, 92), rgb(250, 248, 242), rgb(94, 43, 92) }

local function root()
	local wb = workspace:FindFirstChild("Westbridge") or Build.model(workspace, "Westbridge")
	local cp = wb:FindFirstChild("CommercePark") or Build.model(wb, "CommercePark", { Area = "Commerce Park" })
	return cp:FindFirstChild("LakesideEventRentals") or Build.model(cp, "LakesideEventRentals", {
		Business = "Lakeside Event Rentals",
		Site = 8,
		SiteName = "Event equipment rental",
		Suppliers = "Brightwater Linen; with The Copper Spoon", -- (attribute text: 50 at most; the linen is washed at Star Laundry)
		PlannedJobType = "EventRentals", -- inert until a later milestone (never JobType)
		PlannedAddress = "Commerce Way and the Service Road",
		Ownable = true, -- business ownership comes later
	})
end

local function section(name)
	local r = root()
	local old = r:FindFirstChild(name)
	if old then old:Destroy() end
	return Build.model(r, name)
end

local function greybox(path)
	local node = workspace:FindFirstChild("WestbridgeGreybox")
	for part in string.gmatch(path, "[^/]+") do
		node = node and node:FindFirstChild(part)
	end
	return node
end

-- A world box between two corners (in either order).
local function R(parent, name, x0, z0, x1, z1, y0, y1, look)
	return WB.rect(parent, name, math.min(x0, x1), math.min(z0, z1), math.max(x0, x1), math.max(z0, z1), y0, y1, look)
end

local prop = EK.prop
local function words(part, face, rows, pps) return EK.words(part, face, rows, pps, SIGNF) end
local FACE = { S = Enum.NormalId.Back, N = Enum.NormalId.Front, E = Enum.NormalId.Right, W = Enum.NormalId.Left }
local OUT = { S = V(0, 0, 1), N = V(0, 0, -1), E = V(1, 0, 0), W = V(-1, 0, 0) }

-- A board with one line of lettering on the given faces ("S", "N", "E", "W").
local function board(parent, name, x0, z0, x1, z1, y0, y1, look, faces, text, colour, pps)
	local b = R(parent, name, x0, z0, x1, z1, y0, y1, look)
	for _, f in faces do words(b, FACE[f], { { text, colour, 0.12, 0.88 } }, pps) end
	return b
end

-- The logo: three white marquee peaks (the middle one taller, with a pennant) over a champagne
-- scalloped valance, on a plum square with a champagne edge; mounted on a face looking along `n`
-- (horizontal), centred at `at`, `s` studs across.
local function logo(parent, at, n, s, up)
	local m = WB.model(parent, "Logo")
	up = up or V(0, 1, 0) -- (a van's side leans in: its own up)
	local cf = CFrame.fromMatrix(at, up:Cross(n), up, n)
	local function P(u, v, d) return (cf * CFrame.new(u * s, v * s, d)).Position end
	box(m, "Edge", cf, V(-0.5 * s, -0.5 * s, 0), V(0.5 * s, 0.5 * s, 0.1), CHAMPL)
	box(m, "Badge", cf, V(-0.47 * s, -0.47 * s, 0.1), V(0.47 * s, 0.47 * s, 0.16), deco(PLUM_C))
	for _, p in { { -0.24, 0.12, 0.17 }, { 0, 0.14, 0.3 }, { 0.24, 0.12, 0.17 } } do
		WB.triangle(m, "Peak", P(p[1] - p[2], -0.06, 0.19), P(p[1] + p[2], -0.06, 0.19), P(p[1], -0.06 + p[3], 0.19), 0.04, WHITEL)
	end
	WB.triangle(m, "Pennant", P(0, 0.235, 0.19), P(0, 0.34, 0.19), P(0.11, 0.29, 0.19), 0.04, CHAMPL)
	box(m, "Valance", cf, V(-0.38 * s, -0.16 * s, 0.16), V(0.38 * s, -0.07 * s, 0.21), CHAMPL)
	for k = 0, 3 do
		Build.part(m, "Scallop", V(0.05, 0.19 * s, 0.19 * s), cf * CFrame.new((-0.285 + k * 0.19) * s, -0.16 * s, 0.185) * CFrame.Angles(0, math.pi / 2, 0), { color = CHAMP_C, finish = Build.Finish.Metal, shape = CYL, collide = false, shadow = false })
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- The finishing pass (2026-12-17)
----------------------------------------------------------------------------------------------------
-- The photographs of events Lakeside has dressed (staged with the event kit on the Commons, taken in
-- Studio; tools/textures/out, uploaded 2026-12-17).
local PHOTOS = {
	ceremony = "rbxassetid://120895587246292", -- a ceremony before the bandstand
	reception = "rbxassetid://123382876115203", -- a wedding reception under a frame tent
	garden = "rbxassetid://127320189626321", -- a garden party: flower wall, cocktails, festoons
	forum = "rbxassetid://94515442939292", -- the business forum in a walled tent
	community = "rbxassetid://100569220921258", -- a community lunch under a frame tent
}

-- A framed photograph on a wall: a champagne frame, a white mat, the print, and a small champagne
-- plaque under it with the caption; `at` = the middle of the frame on the wall's face, `n` = out of
-- the wall, w = the frame's width (the prints are 3:2).
local function photo(parent, at, n, w, img, caption)
	local m = WB.model(parent, "Photo")
	local up = V(0, 1, 0)
	local cf = CFrame.fromMatrix(at, up:Cross(n), up, n)
	local h = w * 0.7
	box(m, "Frame", cf, V(-w / 2, -h / 2, 0), V(w / 2, h / 2, 0.12), CHAMPL)
	box(m, "Mat", cf, V(-w / 2 + 0.18, -h / 2 + 0.18, 0.12), V(w / 2 - 0.18, h / 2 - 0.18, 0.14), WHITEL)
	local pw = w - 0.9
	local ph = pw * 2 / 3
	local print = box(m, "Print", cf, V(-pw / 2, -ph / 2, 0.14), V(pw / 2, ph / 2, 0.15), WHITEL)
	local d = Instance.new("Decal")
	d.Texture = PHOTOS[img]
	d.Face = Enum.NormalId.Back -- (the frame's +Z is out of the wall)
	d.Parent = print
	print:SetAttribute("Photo", caption)
	if caption then
		local pl = box(m, "Plaque", cf, V(-1.2, -h / 2 - 0.62, 0), V(1.2, -h / 2 - 0.22, 0.05), CHAMPL)
		words(pl, Enum.NormalId.Back, { { caption, PLUM_C, 0.14, 0.86 } }, 60)
	end
	return m
end

-- Subtle wall moulding, after the Copper Spoon's: a skirting, a chair rail, a cornice under the
-- ceiling and box panels under the rail, on a wall face along X (at z) or along Z (at x), the room
-- on its `side` (+1/-1), from a0 to a1, the floor y0, the ceiling ceil; `panels` (0: none).
local MOULD = { color = rgb(251, 248, 242), finish = Build.Finish.Plaster, collide = false }
local function moulding(parent, alongX, at, side, a0, a1, y0, ceil, panels)
	local m = WB.model(parent, "Moulding")
	local function strip(name, u0, u1, v0, v1, d)
		if alongX then return R(m, name, u0, at, u1, at + side * d, v0, v1, MOULD) end
		return R(m, name, at, u0, at + side * d, u1, v0, v1, MOULD)
	end
	strip("Skirting", a0, a1, y0, y0 + 0.5, 0.1)
	strip("ChairRail", a0, a1, y0 + 2.85, y0 + 3.0, 0.12)
	strip("Cornice", a0, a1, ceil - 0.3, ceil, 0.14)
	local n = panels or math.max(1, math.floor((a1 - a0) / 3.4 + 0.5))
	if n > 0 then
		local gap = 0.45
		local pw = ((a1 - a0) - gap * (n + 1)) / n
		for k = 0, n - 1 do
			local u0 = a0 + gap + k * (pw + gap)
			local u1 = u0 + pw
			local v0, v1 = y0 + 0.85, y0 + 2.5
			strip("Panel", u0, u1, v1 - 0.1, v1, 0.06)
			strip("Panel", u0, u1, v0, v0 + 0.1, 0.06)
			strip("Panel", u0, u0 + 0.1, v0 + 0.1, v1 - 0.1, 0.06)
			strip("Panel", u1 - 0.1, u1, v0 + 0.1, v1 - 0.1, 0.06)
		end
	end
	return m
end

-- Simple raised panelling on a counter's public face (the brand's plum and champagne): a champagne
-- kick strip, a champagne line under the top, and plum fields on champagne borders; the face along X
-- (at z) or along Z (at x), out to `side`, from y0 to the top y1; `fields` = { { a0, a1 }, ... }.
local PLUMF = { color = PLUM_C, collide = false }
local function counterPanels(parent, alongX, at, side, a0, a1, y0, y1, fields)
	local m = WB.model(parent, "Panelling")
	local function slab(name, u0, u1, v0, v1, d, look)
		if alongX then return R(m, name, u0, at, u1, at + side * d, v0, v1, look) end
		return R(m, name, at, u0, at + side * d, u1, v0, v1, look)
	end
	slab("Kick", a0, a1, y0, y0 + 0.3, 0.05, CHAMPL)
	slab("TopLine", a0, a1, y1 - 0.42, y1 - 0.32, 0.04, CHAMPL)
	for _, f in fields do
		slab("PanelBorder", f[1], f[2], y0 + 0.6, y1 - 0.75, 0.04, CHAMPL)
		slab("Panel", f[1] + 0.09, f[2] - 0.09, y0 + 0.69, y1 - 0.84, 0.08, PLUMF)
	end
	return m
end

-- A restroom door that works (the game's DoorService: a model tagged "Door", an anchored Hinge, the
-- Slab and its fittings welded to it; Open/Close, it closes itself): a flush oak door with a steel
-- lever and back plate each side and a kick plate on the push side, in the opening x0..x1 (y0..y1)
-- of a wall along X centred on z, hinged at x0, opening into the room on `side` (+1/-1 in z); a
-- white casing round the opening on the corridor's face.
local FITTING = { color = rgb(196, 200, 204), finish = Build.Finish.Metal, collide = false, shadow = false }
local function wcDoor(parent, x0, x1, y0, y1, z, side, wallHalf)
	local d = Build.model(parent, "RestroomDoor", { OpenAngle = side > 0 and -95 or 95 })
	d:AddTag("Door")
	local hx = x0 + 0.08
	local hinge = R(d, "Hinge", hx - 0.05, z - 0.05, hx + 0.05, z + 0.05, y0 + 0.05, y1 - 0.1, GHOST)
	local slab = R(d, "Slab", hx, z - 0.08, x1 - 0.06, z + 0.08, y0 + 0.05, y1 - 0.08, OAK)
	local parts = { slab }
	for _, s in { -1, 1 } do
		local f = z + s * 0.08
		table.insert(parts, R(d, "BackPlate", x1 - 0.5, f, x1 - 0.32, f + s * 0.03, y0 + 3.05, y0 + 3.75, FITTING))
		table.insert(parts, R(d, "Lever", x1 - 0.95, f + s * 0.03, x1 - 0.32, f + s * 0.13, y0 + 3.36, y0 + 3.46, FITTING))
	end
	table.insert(parts, R(d, "KickPlate", hx + 0.12, z - side * 0.08, x1 - 0.18, z - side * 0.1, y0 + 0.1, y0 + 0.85, FITTING))
	d.PrimaryPart = hinge
	Build.weldTo(hinge, parts)
	-- the casing (not part of the door: it stays), its sides 0.1 over the opening so the gaps at the
	-- door's edges don't show light
	local cz = z - side * wallHalf
	R(parent, "Casing", x0 - 0.25, cz, x0 + 0.1, cz - side * 0.06, y0, y1 + 0.25, WHITEL)
	R(parent, "Casing", x1 - 0.1, cz, x1 + 0.25, cz - side * 0.06, y0, y1 + 0.25, WHITEL)
	R(parent, "Casing", x0, cz, x1, cz - side * 0.06, y1, y1 + 0.25, WHITEL)
	return d
end

-- A fabric fan deck lying on a table: a cover, and sample cards of the real weaves fanned out over it;
-- `at` = its middle on the table top; samples = { { fabric, colour index (EK.COLOURS) }, ... }.
local function fanDeck(parent, at, cover, samples)
	local m = WB.model(parent, "FabricSampleBook")
	Build.part(m, "Cover", V(1.15, 0.08, 0.72), CFrame.new(at + V(0, 0.04, 0)), deco(cover))
	for k, s in samples do
		local a = math.rad(-20 + (k - 1) * 13)
		local cf = CFrame.new(at + V(0, 0.08 + k * 0.012, 0)) * CFrame.Angles(0, a, 0) * CFrame.new(0.12, 0, 0) * CFrame.Angles(math.pi / 2, 0, 0)
		EK.swatch(m, cf, 0.95, 0.5, s[1], EK.COLOURS[s[2]][2])
	end
	return m
end

-- The approved livery (docs/world/westbridge/18-event-rental-concept.svg) on a vehicle standing square
-- to the axes, its sides along X either side of z = zc: each plate { x0, x1, y0, y1, rows } is drawn
-- (a SurfaceGui: rows of { fill = colour } or { text, colour }, with y0/y1, x0/x1 fractions) on a
-- clear card just off the body, measured from the body itself (its outermost point under the card;
-- the parts' queries switched on just for this) so it never sinks into it. The same on both sides.
local function livery(parent, veh, zc, plates)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { veh }
	local blind = {}
	for _, d in veh:GetDescendants() do
		if d:IsA("BasePart") and not d.CanQuery then
			d.CanQuery = true
			table.insert(blind, d)
		end
	end
	for _, s in { -1, 1 } do
		for _, p in plates do
			local outZ
			for k = 0, 6 do
				for j = 0, 3 do
					local x, y = p.x0 + (p.x1 - p.x0) * (k + 0.5) / 7, p.y0 + (p.y1 - p.y0) * (j + 0.5) / 4
					local hit = workspace:Raycast(V(x, y, zc + s * 10), V(0, 0, -s * 10), params)
					if hit then
						local hz = hit.Position.Z
						outZ = outZ and (s > 0 and math.max(outZ, hz) or math.min(outZ, hz)) or hz
					end
				end
			end
			if outZ then
				local at = V((p.x0 + p.x1) / 2, (p.y0 + p.y1) / 2, outZ + s * 0.03)
				local card = Build.part(parent, p.name or "Livery", V(p.x1 - p.x0, p.y1 - p.y0, 0.02), CFrame.lookAt(at, at + V(0, 0, s)), GHOST)
				card.CanQuery = false
				card.CanTouch = false
				local gui = Instance.new("SurfaceGui")
				gui.Face = Enum.NormalId.Front
				gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
				gui.PixelsPerStud = p.pps or 30
				gui.LightInfluence = 0.8
				gui.Parent = card
				for _, r in p.rows do
					local f = Instance.new(r.fill and "Frame" or "TextLabel")
					f.BorderSizePixel = 0
					f.Position = UDim2.fromScale(r.x0 or 0, r.y0)
					f.Size = UDim2.fromScale((r.x1 or 1) - (r.x0 or 0), r.y1 - r.y0)
					if r.fill then
						f.BackgroundColor3 = r.fill
					else
						f.BackgroundTransparency = 1
						f.Text = r[1]
						f.TextColor3 = r[2]
						f.FontFace = r.font or SIGNF
						f.TextScaled = true
					end
					f.Parent = gui
				end
			end
		end
	end
	for _, d in blind do d.CanQuery = false end
end

-- A rod from a to b (not vertical), square section s.
local function rod(parent, name, a, b, s, look)
	return Build.part(parent, name, V(s, s, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), look)
end

-- A vertical cylinder (a mast, a pole) at (x, z) from y0 to y1.
local function post(parent, name, x, z, y0, y1, d, look)
	local p = table.clone(look)
	p.shape = CYL
	return Build.part(parent, name, V(y1 - y0, d, d), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, 0, math.pi / 2), p)
end

-- Glazing in a wall opening: the pane set back, a graphite frame, mullions; door = frame only.
local function glazing(parent, f, a0, a1, y0, y1, bars, door)
	if not door then onFace(parent, f, "Glass", a0, a1, y0, y1, -0.6, -0.5, GLASS) end
	onFace(parent, f, "Frame", a0, a0 + 0.3, y0, y1, -0.7, -0.3, GRAPHM)
	onFace(parent, f, "Frame", a1 - 0.3, a1, y0, y1, -0.7, -0.3, GRAPHM)
	onFace(parent, f, "Frame", a0, a1, y1 - 0.3, y1, -0.7, -0.3, GRAPHM)
	if not door then
		onFace(parent, f, "Frame", a0, a1, y0, y0 + 0.3, -0.7, -0.3, GRAPHM)
		onFace(parent, f, "Sill", a0 - 0.2, a1 + 0.2, y0 - 0.3, y0, -0.7, 0.3, GRAPHM)
		for k = 1, bars or 0 do
			local a = a0 + k * (a1 - a0) / (bars + 1)
			onFace(parent, f, "Mullion", a - 0.12, a + 0.12, y0, y1, -0.7, -0.3, GRAPHM)
		end
	end
end

-- A light (the budget is 16, none casting shadows).
local function lamp(part, face, brightness, range, colour)
	LIGHTS += 1
	return light(part, face, brightness, range, colour or rgb(255, 238, 214))
end

-- A glowing ceiling panel (no light object) at its underside y.
local function panel(parent, x, z, y, w, d)
	return R(parent, "LightPanel", x - w / 2, z - d / 2, x + w / 2, z + d / 2, y - 0.08, y, NEON)
end

-- (gameplay-ready) a workstation names itself for the jobs to come
local function station(inst, kind, n, area, extra)
	if not inst then return nil end
	inst:SetAttribute("Station", kind)
	if n then inst:SetAttribute("StationNumber", n) end
	inst:SetAttribute("Area", area)
	for k, v in extra or {} do inst:SetAttribute(k, v) end
	return inst
end

local function servicePoint(parent, x0, z0, x1, z1, service, y)
	local p = R(parent, "ServicePoint", x0, z0, x1, z1, y or FLOOR, (y or FLOOR) + 6, GHOST)
	p.CanQuery = false
	p:SetAttribute("PlaceId", "LakesideEventRentals")
	p:SetAttribute("Service", service)
	return p
end

-- A painted strip on the floor or paving from a to b (y ignored).
local function paint(parent, a, b, width, look, y)
	return WB.strip(parent, "Paint", a, b, width, (y or Y), (y or Y) + 0.03, look or PAINT)
end

-- A wedge ramp from height y0 up to y1 over (x0..x1, z0..z1), rising towards `dir` ("E","W","N","S").
local function ramp(parent, name, x0, z0, x1, z1, y0, y1, dir, look)
	local w, d = x1 - x0, z1 - z0
	local c = V((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	local turn = ({ S = 0, N = math.pi, E = math.pi / 2, W = -math.pi / 2 })[dir]
	local size = (dir == "N" or dir == "S") and V(w, y1 - y0, d) or V(d, y1 - y0, w)
	return Build.part(parent, name, size, CFrame.new(c) * CFrame.Angles(0, turn, 0), { class = "WedgePart", color = look.color, finish = look.finish })
end

-- A sign on a slim stand (a display's name), read from both sides of the board; the board's plane
-- runs along Z (alongZ) or X.
local function standSign(parent, x, z, y, alongZ, text, sub)
	local s = WB.model(parent, "DisplaySign")
	WB.disc(s, "Base", V(x, 0, z), 0.5, y, y + 0.08, GRAPHM)
	R(s, "Pole", x - 0.05, z - 0.05, x + 0.05, z + 0.05, y + 0.08, y + 3.4, CHAMP)
	local b = alongZ and R(s, "Board", x - 0.06, z - 1.3, x + 0.06, z + 1.3, y + 3.4, y + 4.9, PLUM) or R(s, "Board", x - 1.3, z - 0.06, x + 1.3, z + 0.06, y + 3.4, y + 4.9, PLUM)
	for _, f in alongZ and { "E", "W" } or { "N", "S" } do
		words(b, FACE[f], { { text, WHITE_T, 0.14, 0.56, font = BRAND }, { sub, CHAMP_T, 0.62, 0.86 } }, 50)
	end
	return s
end

----------------------------------------------------------------------------------------------------
-- Site
----------------------------------------------------------------------------------------------------
function ER.site()
	local m = section("Site")
	WB.setAside(greybox("Sites/08 Event equipment rental"), "CommercePark")
	local wb = workspace:FindFirstChild("Westbridge")
	local cp = wb and wb:FindFirstChild("CommercePark")
	-- the plain apron poured for the greybox: the truck well and the vans' apron replace it
	local aprons = cp and cp:FindFirstChild("Aprons")
	if aprons then
		for _, a in aprons:GetChildren() do
			local s = a:FindFirstChild("Slab")
			if s and math.abs(s.Position.X + 368) < 1 and math.abs(s.Position.Z + 702.5) < 1 then
				a.Name = "Apron08"
				WB.setAside(a, "CommercePark")
			end
		end
	end
	m:SetAttribute("PartsCut", K.cutOut(wb and wb:FindFirstChild("Ground"), WELL.x0, WELL.z0, WELL.x1, WELL.z1, "Lakeside truck well"))

	-- the truck well (WB Produce's standard): a level pad at the docks (3.8 below the floor), a ramp
	-- up to the Service Road, retaining walls with rails
	local w = WB.model(m, "TruckWell")
	local zN, zS = WELL.z0 + 1, WELL.z1 - 1
	WB.rect(w, "Pad", WELL.rampAt, zN, WELL.x1, zS, WELL.base, WELL.pad, CONCRETE)
	WB.rect(w, "Base", WELL.x0, zN, WELL.rampAt, zS, WELL.base, WELL.pad, CONCRETE)
	ramp(w, "Ramp", WELL.x0, zN, WELL.rampAt, zS, WELL.pad, Y, "W", CONCRETE)
	WB.rect(w, "DockFace", WELL.x1 - 0.04, zN, WELL.x1 + 1, zS, WELL.base, FLOOR, CONCRETE)
	WB.rect(w, "Drain", WELL.x1 - 2.8, zN + 3, WELL.x1 - 2, zS - 3, WELL.pad, WELL.pad + 0.03, DARK)
	for i = 1, #DOCKS - 1 do
		local mid = (DOCKS[i].z + DOCKS[i + 1].z) / 2
		WB.rect(w, "LaneLine", WELL.rampAt, mid - 0.15, WELL.x1 - 1, mid + 0.15, WELL.pad, WELL.pad + 0.02, YPAINT)
	end
	for _, z in { WELL.z0, WELL.z1 - 1 } do
		WB.rect(w, "Wall", WELL.x0, z, WELL.x1, z + 1, WELL.base, Y + 0.6, CONCRETE)
		WB.rect(w, "WallEdge", WELL.x0, z, WELL.x1, z + 1, Y + 0.6, Y + 0.64, YPAINT)
		for x = WELL.x0 + 2, WELL.x1 - 2, 9 do
			WB.rect(w, "RailPost", x - 0.15, z + 0.35, x + 0.15, z + 0.65, Y + 0.6, Y + 4.0, SAFETY)
		end
		for _, y in { 2.4, 4.0 } do
			WB.rect(w, "Rail", WELL.x0 + 2, z + 0.35, WELL.x1 - 2, z + 0.65, Y + y - 0.15, Y + y + 0.15, SAFETY)
		end
	end
	WB.noGrass(w, WELL.x0, WELL.z0, WELL.x1, WELL.z1)

	-- paving: the vans' apron (north of the well, to the van door) and the strip south of it, the
	-- rear service strip, the staff yard, the path along the warehouse's north wall to the yard door
	local pv = WB.model(m, "Paving")
	WB.rect(pv, "Apron", WELL.x0, PLOT.z0, WELL.x1, WELL.z0, 0, Y, L.asphalt)
	WB.rect(pv, "Apron", WELL.x0, WELL.z1, WELL.x1, PLOT.z1, 0, Y, L.asphalt)
	WB.rect(pv, "RearStrip", WH.x0, WH.z1, STAFF.x0, PLOT.z1, 0, Y, L.asphalt)
	WB.rect(pv, "StaffYard", STAFF.x0, STAFF.z0, STAFF.x1, STAFF.z1, 0, Y, YARDC)
	WB.rect(pv, "YardPath", WH.x0, YARD.z1, WH.x1, WH.z0, 0, Y, YARDC)
	WB.rect(pv, "YardPad", YARDDOOR.x0 - 1, -736, YARDDOOR.x1 + 1, -730, 0, 0.32, YARDC) -- (stays put with YARD_SHIFT)
	-- the warehouse's ground-level doors: short ramps up to the floor (the yard, rear and staff doors)
	ramp(pv, "DoorRamp", YARDDOOR.x0, -731, YARDDOOR.x1, WH.z0, Y, FLOOR, "S", YARDC)
	ramp(pv, "DoorRamp", -300.5, WH.z1, -295.5, WH.z1 + 2.5, Y, FLOOR, "N", YARDC)
	ramp(pv, "DoorRamp", WH.x1, -673.5, WH.x1 + 2.5, -668.5, Y, FLOOR, "W", YARDC)
	-- the vans' marked bay at the van door
	for _, z in { VANDOOR.z0, VANDOOR.z1 } do paint(pv, V(WH.x0 - 22, 0, z), V(WH.x0 - 0.2, 0, z), 0.3) end
	-- (turned to read for a van arriving from the Service Road, heading east)
	local vm = Build.part(pv, "VanMark", V(4, 0.02, 8), CFrame.new(WH.x0 - 11, Y + 0.01, -718) * CFrame.Angles(0, math.pi, 0), GHOST)
	words(vm, Enum.NormalId.Top, { { "VANS", rgb(236, 236, 230), 0.1, 0.9 } }, 30)
	WB.noGrass(pv, WELL.x0, PLOT.z0, WELL.x1, PLOT.z1)
	WB.noGrass(pv, WH.x0, WH.z1, STAFF.x1, PLOT.z1)

	-- lawns: round the tent yard, beside the front block's east side and the staff yard
	local lw = WB.model(m, "Lawns")
	WB.rect(lw, "Lawn", WH.x0, PLOT.z0, FB.x0, YARD.z1, 0, 0.3, L.lawn)
	WB.rect(lw, "Lawn", FB.x1, FB.z0, -238, FB.z1, 0, 0.3, L.lawn)
	WB.rect(lw, "Lawn", STAFF.x1, STAFF.z0, -238, PLOT.z1, 0, 0.3, L.lawn)

	-- the forecourt (Commerce Way to the entrance, at the floor's level), the side door's path from
	-- the parking walkway
	local fc = WB.model(m, "Forecourt")
	WB.rect(fc, "Pavers", FB.x0, PLOT.z0, -238, FB.z0, 0, FLOOR, PAVERS)
	WB.rect(fc, "CanopyBand", CANOPY.x0, CANOPY.z0, CANOPY.x1, CANOPY.z1, FLOOR, FLOOR + 0.02, PAVERD)
	WB.rect(fc, "EntryMat", ENTRY.x0, FB.z0 - 2, ENTRY.x1, FB.z0, FLOOR, FLOOR + 0.03, { color = rgb(52, 48, 52), finish = { material = Enum.Material.Fabric }, collide = false })
	WB.rect(fc, "SidePath", FB.x1, -724, -238, -714.5, 0, FLOOR, PAVERS)
	WB.noGrass(fc, FB.x0, PLOT.z0, -238, FB.z0)

	-- the second accessible stall (approved 2026-12-17, with a clear accessible route): Parking.East's
	-- stall opposite the side door, marked like the stall by Brightwater (cloned from it); its hatched
	-- access aisle (the next stall); a curb ramp in the aisle up to the walkway; the walkway and the
	-- side path level (at the floor) to the side door and on to the forecourt and the entrance
	local pk = WB.model(m, "AccessibleParking")
	local east = cp and cp:FindFirstChild("Parking") and cp.Parking:FindFirstChild("East")
	if east then
		for _, c in east:GetChildren() do
			if c.Name == "AccessibleStall" or c.Name == "WheelchairSymbol" or c.Name == "SignPost" or c.Name == "AccessibleSign" then
				local at = c:GetPivot().Position
				if math.abs(at.Z + 660.5) < 6 then
					local k = c:Clone()
					k:PivotTo(k:GetPivot() + V(0, 0, -63))
					k.Parent = pk
				end
			end
		end
	end
	for k = 0, 3 do paint(pk, V(-229.4 + k * 2.6, 0, -710.4), V(-226.8 + k * 2.6, 0, -718.6), 0.35) end
	ramp(pk, "CurbRamp", -234, -718.5, -230.5, -714.5, Y, FLOOR, "W", CONCRETE)
	R(pk, "WarningStrip", -230.5, -718.5, -229.7, -714.5, Y, Y + 0.04, deco(rgb(214, 176, 62)))

	-- the monument sign on the forecourt corner
	local mo = WB.model(m, "Monument")
	R(mo, "Plinth", -248, -746.2, -238.4, -743.8, FLOOR, FLOOR + 1.2, GRAPHITE)
	local mp = R(mo, "Panel", -247.6, -745.3, -238.8, -744.7, FLOOR + 1.2, FLOOR + 6.8, PLUM)
	R(mo, "Cap", -247.8, -745.45, -238.6, -744.55, FLOOR + 6.8, FLOOR + 7.0, CHAMP)
	for _, f in { "N", "S" } do
		logo(mo, V(-243.2, FLOOR + 5.55, f == "N" and -745.3 or -744.7), OUT[f], 2.0)
		words(mp, FACE[f], {
			{ "LAKESIDE", WHITE_T, 0.44, 0.62, font = BRAND },
			{ "EVENT RENTALS", CHAMP_T, 0.63, 0.74 },
			{ "Tents · Tables · Chairs · Staging", WHITE_T, 0.8, 0.9 },
		}, 50)
	end

	-- the low plum fence round the tent yard (a gap for the yard door's path)
	local ty = WB.model(m, "TentYard")
	local FH = 3.4
	-- (`at`: the posts' places along the run, instead of evenly spaced)
	local function fence(x0, z0, x1, z1, skip0, at)
		local alongX = math.abs(x1 - x0) > math.abs(z1 - z0)
		local len = alongX and (x1 - x0) or (z1 - z0)
		local n = math.max(1, math.ceil(len / 9))
		if alongX then
			WB.rect(ty, "FencePanel", x0, z0 - 0.08, x1, z0 + 0.08, 0.5, FH - 0.2, PLUMRIB)
		else
			WB.rect(ty, "FencePanel", x0 - 0.08, z0, x0 + 0.08, z1, 0.5, FH - 0.2, PLUMRIB)
		end
		local places = at or {}
		if not at then
			for k = skip0 and 1 or 0, n do table.insert(places, (alongX and x0 or z0) + len * k / n) end
		end
		for _, a in places do
			local x, z = alongX and a or x0, alongX and z0 or a
			WB.rect(ty, "FencePost", x - 0.2, z - 0.2, x + 0.2, z + 0.2, 0.3, FH, GRAPHITE)
		end
	end
	fence(YARD.x0, YARD.z0, YARD.x1, YARD.z0)
	-- the side fences' middle posts at -738.5, where they stood before YARD_SHIFT
	fence(YARD.x0, YARD.z0, YARD.x0, YARD.z1, true, { -738.5, YARD.z1 })
	fence(YARD.x1, YARD.z0, YARD.x1, YARD.z1, true, { -738.5, YARD.z1 })
	fence(YARD.x0, YARD.z1, YARDDOOR.x0 - 1, YARD.z1, true)
	fence(YARDDOOR.x1 + 1, YARD.z1, YARD.x1, YARD.z1)
	R(ty, "FencePost", YARD.x1 - 0.2, YARD.z1 - 0.2, YARD.x1 + 0.2, YARD.z1 + 0.2, 0.3, FH, GRAPHITE)
	-- in the yard: a frame tent module up for inspection, a canvas laid out on the lawn to check,
	-- tent kits by the gate (the yard is where tents dry and are checked after an event)
	station(EK.frameTent(ty, -344, -745, -326, -735, 0.3, 7, 10, { bay = 9 }), "TentInspection", 1, "TentYard")
	local cv = R(ty, "Canvas", -318, -745, -300, -737.5, 0.3, 0.36, EK.Look.canvas)
	station(cv, "TentInspection", 2, "TentYard")
	for _, p in { { -318, -745 }, { -300, -745 }, { -318, -737.5 }, { -300, -737.5 } } do
		R(ty, "Stake", p[1] - 0.12, p[2] - 0.12, p[1] + 0.12, p[2] + 0.12, 0.3, 0.6, DARKS)
	end
	for _, x in { -316.5, -311.5 } do prop(ty, "tentPallet", V(x, 0.3, PALLET_Z), V(0, 0, -1), nil, "solid") end

	-- trees: a maple on the lawn by the forecourt (clear of the yard fence), one in the staff yard;
	-- the sandstone-edged bed on the forecourt between the canopy and the monument. (The finishing
	-- pass, approved: the maple moved 0.6 east and 2 south, from (-287, -741), so the warehouse's name
	-- shows better from Commerce Way: its ring now meets the lawn's east edge, and its crown, which
	-- spreads about 10 each way, stays 1.5 clear of the warehouse wall.) (Final corrections,
	-- approved 2026-12-17: at full size it still hid "EVENT RENTALS" from the east wherever it stood,
	-- so it is 70% of that size, 0.9 further east and 2 nearer the building, its ring 1.5 to meet the
	-- lawn's east edge (the forecourt paving starts at x -284); the whole sign shows from both ways.)
	local tr = WB.model(m, "Trees")
	WB.disc(tr, "TreeRing", V(-285.5, 0, -737), 1.5, 0.3, 0.38, L.mulch)
	WB.tree(tr, "StoreMaple", -285.5, -737, 0.49, 801, 0.3)
	WB.disc(tr, "TreeRing", V(-242.6, 0, -670), 2.0, Y, Y + 0.08, L.mulch)
	WB.tree(tr, "StoreMaple", -242.6, -670, 0.6, 802, Y)
	local bed = WB.model(m, "Bed")
	local B = { x0 = -248.5, z0 = -739, x1 = -240.5, z1 = -731 }
	R(bed, "Edge", B.x0, B.z0, B.x1, B.z0 + 0.4, FLOOR, FLOOR + 0.6, SAND)
	R(bed, "Edge", B.x0, B.z1 - 0.4, B.x1, B.z1, FLOOR, FLOOR + 0.6, SAND)
	R(bed, "Edge", B.x0, B.z0 + 0.4, B.x0 + 0.4, B.z1 - 0.4, FLOOR, FLOOR + 0.6, SAND)
	R(bed, "Edge", B.x1 - 0.4, B.z0 + 0.4, B.x1, B.z1 - 0.4, FLOOR, FLOOR + 0.6, SAND)
	R(bed, "Soil", B.x0 + 0.4, B.z0 + 0.4, B.x1 - 0.4, B.z1 - 0.4, FLOOR, FLOOR + 0.5, L.mulch)
	local br = Random.new(808)
	local KINDS = { "ParkHydrangea", "ParkCatmint", "ParkSalvia", "Geraniums", "ParkCatmint", "ParkPhlox" }
	for i = 0, 3 do
		for j = 0, 2 do
			local kind = KINDS[(i * 3 + j) % #KINDS + 1]
			Scene.place(bed, kind, CFrame.new(B.x0 + 1.3 + i * 1.8 + br:NextNumber(-0.2, 0.2), FLOOR + 0.5, B.z0 + 1.5 + j * 2.5) * CFrame.Angles(0, br:NextNumber(0, 6.28), 0), br:NextNumber(0.95, 1.15))
		end
	end
	WB.hedge(m, V(-346, 0, -657.4), V(-300, 0, -657.4), 811, Y)
	WB.hedge(m, V(-282, 0, -657.4), V(-245, 0, -657.4), 812, Y)

	-- the staff yard: the plum ribbed screen on the east, a picnic table, bins, the bike hoop
	local sy = WB.model(m, "StaffYard")
	R(sy, "Screen", -240.6, -674, -240.3, -658, Y + 0.2, 6.2, PLUMRIB)
	for _, z in { -674, -666, -658 } do R(sy, "ScreenPost", -240.75, z - 0.2, -240.15, z + 0.2, Y, 6.4, GRAPHITE) end
	R(sy, "PicnicTop", -262, -667.5, -256, -665.5, Y + 2.3, Y + 2.5, OAK)
	R(sy, "PicnicBench", -262, -669.2, -256, -668.4, Y + 1.4, Y + 1.6, OAK)
	R(sy, "PicnicBench", -262, -664.6, -256, -663.8, Y + 1.4, Y + 1.6, OAK)
	R(sy, "PicnicFrame", -261.4, -669, -260.9, -664, Y, Y + 2.3, DARK)
	R(sy, "PicnicFrame", -257.1, -669, -256.6, -664, Y, Y + 2.3, DARK)
	for i, x in { -281.5, -279.2 } do
		R(sy, "Bin", x - 1, -662, x + 1, -660, Y, Y + 3.2, { color = i == 1 and rgb(52, 92, 64) or rgb(40, 52, 92), finish = { material = Enum.Material.Plastic } })
		R(sy, "BinLid", x - 1.05, -662.1, x + 1.05, -659.9, Y + 3.2, Y + 3.4, deco(rgb(30, 30, 32)))
	end
	R(sy, "Dumpster", -276.5, -663, -270.5, -659, Y, Y + 4, { color = rgb(56, 72, 60), finish = Build.Finish.Metal })
	R(sy, "DumpsterLid", -276.6, -663.1, -270.4, -658.9, Y + 4, Y + 4.2, RUBBER)
	K.bikeHoop(sy, V(-250, Y, -664.5))
	K.bike(sy, "Bicycle", V(-250.8, Y, -664.5), true)
	return m
end

----------------------------------------------------------------------------------------------------
-- Shell
----------------------------------------------------------------------------------------------------
local UPWIN = { { -281.6, -275.1 }, { -272.7, -266.2 }, { -263.8, -257.3 }, { -254.9, -248.4 } } -- the front's upper windows
local HATCH = { -710, -702, FLOOR + 3.6, FLOOR + 6.8 } -- the will-call hatch in the shared wall
local DISPATCHWIN = { -709, -697, 14, 18.2 } -- dispatch's window over the warehouse

function ER.shell()
	local m = section("Shell")
	-- the warehouse: ribbed cladding to the eaves, the plum parapet, champagne coping
	local wh = WB.model(m, "Warehouse")
	local whN = { { YARDDOOR.x0, YARDDOOR.x1, FLOOR, 12.8 }, { WH.x0 + 2, WH.x1 - 2, 20.6, 23.4 } }
	local whS = { { -300, -296, FLOOR, DOORTOP }, { WH.x0 + 2, WH.x1 - 2, 20.6, 23.4 } }
	local whW = { { VANDOOR.z0, VANDOOR.z1, Y, DOCKTOP }, { WH.z0 + 3, WH.z1 - 3, 20.6, 23.4 } }
	for _, d in DOCKS do table.insert(whW, { d.z - 4.5, d.z + 4.5, FLOOR, DOCKTOP }) end
	local whE = { { INNERDOOR.z0, INNERDOOR.z1, FLOOR, DOORTOP }, HATCH, DISPATCHWIN, { -673, -669, FLOOR, DOORTOP } }
	wall(wh, "Wall", true, WH.x0, WH.x1, WH.z0, WH.z0 + 1, 0, WH.eave, whN, CLAD)
	wall(wh, "Wall", true, WH.x0, WH.x1, WH.z1 - 1, WH.z1, 0, WH.eave, whS, CLAD)
	wall(wh, "Wall", false, WH.z0 + 1, WH.z1 - 1, WH.x0, WH.x0 + 1, 0, WH.eave, whW, CLAD)
	wall(wh, "Wall", false, WH.z0 + 1, WH.z1 - 1, WH.x1 - 1, WH.x1, 0, WH.eave, whE, CLAD)
	wall(wh, "Parapet", true, WH.x0, WH.x1, WH.z0, WH.z0 + 1, WH.eave, WH.top, nil, PLUMRIB)
	wall(wh, "Parapet", true, WH.x0, WH.x1, WH.z1 - 1, WH.z1, WH.eave, WH.top, nil, PLUMRIB)
	wall(wh, "Parapet", false, WH.z0 + 1, WH.z1 - 1, WH.x0, WH.x0 + 1, WH.eave, WH.top, nil, PLUMRIB)
	wall(wh, "Parapet", false, WH.z0 + 1, WH.z1 - 1, WH.x1 - 1, WH.x1, WH.eave, WH.top, nil, PLUMRIB)
	R(wh, "Coping", WH.x0 - 0.15, WH.z0 - 0.15, WH.x1 + 0.15, WH.z0 + 1.15, WH.top, WH.top + 0.3, CHAMP)
	R(wh, "Coping", WH.x0 - 0.15, WH.z1 - 1.15, WH.x1 + 0.15, WH.z1 + 0.15, WH.top, WH.top + 0.3, CHAMP)
	R(wh, "Coping", WH.x0 - 0.15, WH.z0 + 1.15, WH.x0 + 1.15, WH.z1 - 1.15, WH.top, WH.top + 0.3, CHAMP)
	R(wh, "Coping", WH.x1 - 1.15, WH.z0 + 1.15, WH.x1 + 0.15, WH.z1 - 1.15, WH.top, WH.top + 0.3, CHAMP)
	local fN = { runsX = true, t = WH.z0, out = -1 }
	local fS = { runsX = true, t = WH.z1, out = 1 }
	local fW = { runsX = false, t = WH.x0, out = -1 }
	local fE = { runsX = false, t = WH.x1, out = 1 }
	-- the graphite base
	for _, r in runs(WH.x0, WH.x1, whN, 0.6) do onFace(wh, fN, "Base", r[1], r[2], 0, 1.2, 0, 0.12, GRAPHITE) end
	for _, r in runs(WH.x0, WH.x1, whS, 0.6) do onFace(wh, fS, "Base", r[1], r[2], 0, 1.2, 0, 0.12, GRAPHITE) end
	for _, r in runs(WH.z0, WH.z1, whW, 0.6) do onFace(wh, fW, "Base", r[1], r[2], 0, 1.2, 0, 0.12, GRAPHITE) end
	for _, r in runs(FB.z1, WH.z1, whE, 0.6) do onFace(wh, fE, "Base", r[1], r[2], 0, 1.2, 0, 0.12, GRAPHITE) end
	-- the clerestories, the yard door, the rear and staff doors
	glazing(wh, fN, WH.x0 + 2, WH.x1 - 2, 20.6, 23.4, 9)
	glazing(wh, fS, WH.x0 + 2, WH.x1 - 2, 20.6, 23.4, 9)
	glazing(wh, fW, WH.z0 + 3, WH.z1 - 3, 20.6, 23.4, 9)
	glazing(wh, fN, YARDDOOR.x0, YARDDOOR.x1, FLOOR, 12.8, 0, true)
	-- rolled up under its head like the dock doors (corrections, 2026-12-17: it hung to 8.4, 7.6 clear,
	-- and the forklift's mast stands 7.9; now 10.2 clear for wet tents out to the tent yard)
	onFace(wh, fN, "RollerDoor", YARDDOOR.x0 + 0.3, YARDDOOR.x1 - 0.3, 11.0, 12.5, -0.55, -0.4, GALV)
	onFace(wh, fN, "DoorHead", YARDDOOR.x0, YARDDOOR.x1, 12.8, 13.8, 0, 0.9, GRAPHM)
	glazing(wh, fS, -300, -296, FLOOR, DOORTOP, 0, true)
	onFace(wh, fS, "Door", -299.7, -296.3, FLOOR, DOORTOP - 0.3, -0.55, -0.45, GRAPHM)
	glazing(wh, fE, -673, -669, FLOOR, DOORTOP, 0, true)
	-- inside: the door through to the showroom (propped open), dispatch's window over the floor
	glazing(wh, fE, INNERDOOR.z0, INNERDOOR.z1, FLOOR, DOORTOP, 0, true)
	R(wh, "DoorLeaf", -288.2, INNERDOOR.z0 - 0.1, -284.9, INNERDOOR.z0, FLOOR, DOORTOP - 0.3, { color = GRAPH_C, finish = Build.Finish.Metal, collide = false })
	glazing(wh, fE, DISPATCHWIN[1], DISPATCHWIN[2], DISPATCHWIN[3], DISPATCHWIN[4], 2)
	onFace(wh, fE, "Door", -672.7, -669.3, FLOOR, DOORTOP - 0.3, -0.55, -0.45, GRAPHM)
	-- the name panel on Commerce Way (the reader's left is east): the logo, LAKESIDE, EVENT RENTALS
	local np = onFace(wh, fN, "NamePanel", -318, -290, 12.4, 19.4, 0, 0.3, WHITEP)
	logo(wh, V(-293.6, 15.9, WH.z0 - 0.3), OUT.N, 5.6)
	words(np, FACE.N, {
		{ "LAKESIDE", PLUM_C, 0.1, 0.6, x0 = 0.25, x1 = 0.98, font = BRAND },
		{ "EVENT RENTALS", GRAPH_C, 0.62, 0.88, x0 = 0.25, x1 = 0.98 },
	}, 40)
	-- the roof, two roof lights
	local rf = WB.model(m, "Roof")
	local RX0, RX1 = WH.x0 + 1, WH.x1 - 1
	for _, b in { { WH.z0 + 1, -712 }, { -708, -684 }, { -680, WH.z1 - 1 } } do R(rf, "Roof", RX0, b[1], RX1, b[2], WH.eave - 0.6, WH.eave, ROOFM) end
	for _, b in { { -712, -708 }, { -684, -680 } } do
		R(rf, "Roof", RX0, b[1], -340, b[2], WH.eave - 0.6, WH.eave, ROOFM)
		R(rf, "Roof", -292, b[1], RX1, b[2], WH.eave - 0.6, WH.eave, ROOFM)
		R(rf, "RoofLight", -340, b[1], -292, b[2], WH.eave - 0.3, WH.eave + 0.4, SKY)
	end

	-- the front block: warm white render, the showroom's glazing under the plum band, the upper
	-- windows, the plum ribbed parapet with champagne coping
	local fb = WB.model(m, "FrontBlock")
	local fbN = { { -283, -269.3, FLOOR, 10 }, { ENTRY.x0, ENTRY.x1, FLOOR, DOORTOP }, { ENTRY.x0, ENTRY.x1, 9.1, 10 }, { -262.7, -247, FLOOR, 10 } }
	for _, u in UPWIN do table.insert(fbN, { u[1], u[2], 12.6, 18.4 }) end
	local fbE = { { -727, -724, FLOOR, 10 }, { SIDEDOOR.z0, SIDEDOOR.z1, FLOOR, DOORTOP }, { SIDEDOOR.z0, SIDEDOOR.z1, 9.1, 10 }, { -718, -712, FLOOR, 10 }, { -684, -679, 3.5, 8 },
		{ -726, -714, 12.6, 18.4 }, { -710, -702, 12.6, 18.4 }, { -683, -679, 13.6, 17.6 } }
	local fbS = { { -256, -250, 3.5, 8 }, { -270.5, -268, 6.5, 8.5 }, { -265.5, -263, 6.5, 8.5 }, { -260, -252, 13.6, 17.6 } }
	wall(fb, "Wall", true, FB.x0, FB.x1, FB.z0, FB.z0 + 1, 0, FB.eave, fbN, RENDER)
	wall(fb, "Wall", false, FB.z0 + 1, FB.z1 - 1, FB.x1 - 1, FB.x1, 0, FB.eave, fbE, RENDER)
	wall(fb, "Wall", true, FB.x0, FB.x1, FB.z1 - 1, FB.z1, 0, FB.eave, fbS, RENDER)
	wall(fb, "Parapet", true, FB.x0, FB.x1, FB.z0, FB.z0 + 1, FB.eave, FB.top, nil, PLUMRIB)
	wall(fb, "Parapet", false, FB.z0 + 1, FB.z1 - 1, FB.x1 - 1, FB.x1, FB.eave, FB.top, nil, PLUMRIB)
	wall(fb, "Parapet", true, FB.x0, FB.x1, FB.z1 - 1, FB.z1, FB.eave, FB.top, nil, PLUMRIB)
	R(fb, "Coping", FB.x0, FB.z0 - 0.15, FB.x1 + 0.15, FB.z0 + 1.15, FB.top, FB.top + 0.3, CHAMP)
	R(fb, "Coping", FB.x1 - 1.15, FB.z0 + 1.15, FB.x1 + 0.15, FB.z1 - 1.15, FB.top, FB.top + 0.3, CHAMP)
	R(fb, "Coping", FB.x0, FB.z1 - 1.15, FB.x1 + 0.15, FB.z1 + 0.15, FB.top, FB.top + 0.3, CHAMP)
	-- the shared wall's lining on the front block's side
	wall(fb, "Lining", false, FB.z0 + 1, FB.z1 - 1, FB.x0, FB.x0 + 0.1, FLOOR, CEIL, { { INNERDOOR.z0, INNERDOOR.z1, FLOOR, DOORTOP }, HATCH, DISPATCHWIN }, LINING)
	local gN = { runsX = true, t = FB.z0, out = -1 }
	local gE = { runsX = false, t = FB.x1, out = 1 }
	local gS = { runsX = true, t = FB.z1, out = 1 }
	onFace(fb, gN, "Band", FB.x0, FB.x1 + 0.2, 10, 11.5, 0, 0.2, PLUM)
	onFace(fb, gE, "Band", FB.z0 - 0.2, FB.z1 + 0.2, 10, 11.5, 0, 0.2, PLUM)
	onFace(fb, gS, "Band", FB.x0, FB.x1 + 0.2, 10, 11.5, 0, 0.2, PLUM)
	onFace(fb, gE, "Plinth", FB.z0 - 0.12, FB.z1 + 0.12, 0, FLOOR, 0, 0.12, GRAPHITE)
	onFace(fb, gS, "Plinth", FB.x0, FB.x1 + 0.12, 0, FLOOR, 0, 0.12, GRAPHITE)
	-- the showroom's glazing and the entrance (its sliding doors open behind the fixed glass)
	glazing(fb, gN, -283, -269.3, FLOOR, 10, 2)
	glazing(fb, gN, -262.7, -247, FLOOR, 10, 2)
	glazing(fb, gN, ENTRY.x0, ENTRY.x1, FLOOR, DOORTOP, 0, true)
	glazing(fb, gN, ENTRY.x0, ENTRY.x1, 9.1, 10, 0)
	R(fb, "DoorLeaf", -272.2, -727.3, -269.2, -727.2, FLOOR, DOORTOP - 0.3, LEAF)
	R(fb, "DoorLeaf", -262.8, -727.3, -259.8, -727.2, FLOOR, DOORTOP - 0.3, LEAF)
	-- (Level 12, 2026-12-24) the inside cleaning job's way in, agreed with Gameplay: the showroom's doors,
	-- facing out north onto the forecourt (the WorkEntrance tag the route guide leads to; nothing visible)
	WB.workEntrance(fb, V((ENTRY.x0 + ENTRY.x1) / 2, FLOOR, FB.z0 + 0.5), V(0, 0, -1), "Lakeside Event Rentals", "front doors")
	for _, u in UPWIN do glazing(fb, gN, u[1], u[2], 12.6, 18.4, 1) end
	glazing(fb, gE, -727, -724, FLOOR, 10, 0)
	glazing(fb, gE, SIDEDOOR.z0, SIDEDOOR.z1, FLOOR, DOORTOP, 0, true)
	glazing(fb, gE, SIDEDOOR.z0, SIDEDOOR.z1, 9.1, 10, 0)
	R(fb, "DoorLeaf", -246.8, -726.8, -246.7, -723.2, FLOOR, DOORTOP - 0.3, LEAF)
	glazing(fb, gE, -718, -712, FLOOR, 10, 1)
	glazing(fb, gE, -684, -679, 3.5, 8, 1)
	glazing(fb, gE, -726, -714, 12.6, 18.4, 2)
	glazing(fb, gE, -710, -702, 12.6, 18.4, 1)
	glazing(fb, gE, -683, -679, 13.6, 17.6, 0)
	glazing(fb, gS, -256, -250, 3.5, 8, 1)
	glazing(fb, gS, -270.5, -268, 6.5, 8.5, 0)
	glazing(fb, gS, -265.5, -263, 6.5, 8.5, 0)
	glazing(fb, gS, -260, -252, 13.6, 17.6, 1)
	-- the upper name panel on the east face (towards the parking; the reader's left is south)
	local ep = onFace(fb, gE, "NamePanel", -700, -684, 12.6, 19.2, 0, 0.3, WHITEP)
	logo(fb, V(FB.x1 + 0.3, 15.9, -687.0), OUT.E, 5.0)
	words(ep, FACE.E, {
		{ "LAKESIDE", PLUM_C, 0.12, 0.6, x0 = 0.38, x1 = 0.97, font = BRAND },
		{ "EVENT RENTALS", GRAPH_C, 0.62, 0.86, x0 = 0.38, x1 = 0.97 },
	}, 40)
	-- the roof and the plant on it
	R(fb, "Roof", FB.x0, FB.z0 + 1, FB.x1 - 1, FB.z1 - 1, FB.eave - 0.1, FB.eave, ROOFM)
	R(fb, "RoofSlab", FB.x0, FB.z0 + 1, FB.x1 - 1, FB.z1 - 1, CEIL, FB.eave - 0.1, LINING)
	for _, x in { -278, -270 } do
		R(fb, "RooftopUnit", x - 2.5, -690, x + 2.5, -684, FB.eave, FB.eave + 2.6, { color = rgb(196, 198, 200), finish = Build.Finish.Metal })
		WB.disc(fb, "Fan", V(x, 0, -687), 1.6, FB.eave + 2.6, FB.eave + 2.75, DARK)
	end

	-- floors: the warehouse's (a notch for the van door's ramp), the showroom's light oak, the upper
	-- floor round the stair's well and the ceiling under it
	local fl = WB.model(m, "Floors")
	WB.rect(fl, "Floor", -343, WH.z0 + 1, WH.x1 - 1, WH.z1 - 1, 0, FLOOR, FLOORW)
	WB.rect(fl, "Floor", WH.x0 + 1, WH.z0 + 1, -343, VANDOOR.z0, 0, FLOOR, FLOORW)
	WB.rect(fl, "Floor", WH.x0 + 1, VANDOOR.z1, -343, WH.z1 - 1, 0, FLOOR, FLOORW)
	WB.rect(fl, "RampBase", WH.x0 + 1, VANDOOR.z0, -343, VANDOOR.z1, 0, Y, FLOORW)
	ramp(fl, "VanRamp", WH.x0 + 1, VANDOOR.z0, -343, VANDOOR.z1, Y, FLOOR, "E", FLOORW)
	WB.rect(fl, "Showroom", FB.x0, FB.z0 + 1, FB.x1 - 1, FB.z1 - 1, 0, FLOOR, OAKFLOOR)
	WB.rect(fl, "UpperFloor", FB.x0, FB.z0 + 1, FB.x1 - 1, STAIR.z0, UP - 0.6, UP, OAKFLOOR)
	WB.rect(fl, "UpperFloor", STAIR.x1, STAIR.z0, FB.x1 - 1, FB.z1 - 1, UP - 0.6, UP, OAKFLOOR)
	WB.rect(fl, "Ceiling", FB.x0, FB.z0 + 1, FB.x1 - 1, STAIR.z0, UP - 0.7, UP - 0.6, LINING)
	WB.rect(fl, "Ceiling", STAIR.x1, STAIR.z0, FB.x1 - 1, FB.z1 - 1, UP - 0.7, UP - 0.6, LINING)

	-- the signature entrance canopy: plum masts, three white marquee peaks (15, 16, 15) with
	-- champagne pennants, the plum scalloped valance reading SHOWROOM · EVENT PLANNING
	local cn = WB.model(m, "Canopy")
	local cx = { CANOPY.x0, CANOPY.x0 + 32 / 3, CANOPY.x0 + 64 / 3, CANOPY.x1 }
	for _, x in cx do
		for _, z in { CANOPY.z0, CANOPY.z1 } do post(cn, "Mast", x, z, FLOOR, CANOPY.eave + 0.3, 0.5, PLUMM) end
	end
	R(cn, "EaveRail", CANOPY.x0, CANOPY.z0 - 0.2, CANOPY.x1, CANOPY.z0 + 0.2, CANOPY.eave - 0.3, CANOPY.eave, PLUMM)
	R(cn, "EaveRail", CANOPY.x0, CANOPY.z1 - 0.2, CANOPY.x1, CANOPY.z1 + 0.2, CANOPY.eave - 0.3, CANOPY.eave, PLUMM)
	R(cn, "EaveRail", CANOPY.x0 - 0.2, CANOPY.z0, CANOPY.x0 + 0.2, CANOPY.z1, CANOPY.eave - 0.3, CANOPY.eave, PLUMM)
	R(cn, "EaveRail", CANOPY.x1 - 0.2, CANOPY.z0, CANOPY.x1 + 0.2, CANOPY.z1, CANOPY.eave - 0.3, CANOPY.eave, PLUMM)
	local zm = (CANOPY.z0 + CANOPY.z1) / 2
	local glow
	for i = 1, 3 do
		local x0, x1 = cx[i], cx[i + 1]
		local xm, ey, py = (x0 + x1) / 2, CANOPY.eave, CANOPY.peaks[i]
		local apex = V(xm, py, zm)
		local c = { V(x0, ey, CANOPY.z0), V(x1, ey, CANOPY.z0), V(x1, ey, CANOPY.z1), V(x0, ey, CANOPY.z1) }
		for k = 1, 4 do WB.triangle(cn, "Fabric", c[k], c[k % 4 + 1], apex, 0.12, FABRIC) end
		post(cn, "Finial", xm, zm, py - 0.2, py + 1.7, 0.14, CHAMPL)
		WB.triangle(cn, "Pennant", V(xm, py + 1.65, zm), V(xm, py + 1.0, zm), V(xm + 1.1, py + 1.32, zm), 0.05, deco(CHAMP_C))
		if i == 2 then glow = R(cn, "Glow", xm - 0.3, zm - 0.3, xm + 0.3, zm + 0.3, py - 3, py - 2.6, GHOST) end
	end
	lamp(glow, nil, 1.1, 20)
	local val = R(cn, "Valance", CANOPY.x0 - 0.3, CANOPY.z0 - 0.35, CANOPY.x1 + 0.3, CANOPY.z0 - 0.2, 7.6, CANOPY.eave, PLUM)
	words(val, FACE.N, { { "SHOWROOM  ·  EVENT PLANNING", WHITE_T, 0.14, 0.86 } }, 40)
	for k = 0, 15 do
		Build.part(cn, "Scallop", V(0.15, 2.04, 2.04), CFrame.new(CANOPY.x0 - 0.3 + 1.02 + k * (32.6 / 16) - 0.0, 7.6, CANOPY.z0 - 0.275) * CFrame.Angles(0, math.pi / 2, 0), { color = PLUM_C, shape = CYL, collide = false })
	end
	R(cn, "Valance", CANOPY.x0 - 0.35, CANOPY.z0 - 0.2, CANOPY.x0 - 0.2, CANOPY.z1, 7.9, CANOPY.eave, PLUM)
	R(cn, "Valance", CANOPY.x1 + 0.2, CANOPY.z0 - 0.2, CANOPY.x1 + 0.35, CANOPY.z1, 7.9, CANOPY.eave, PLUM)
	R(cn, "Valance", CANOPY.x0 - 0.3, CANOPY.z1 + 0.2, CANOPY.x1 + 0.3, CANOPY.z1 + 0.35, 7.9, CANOPY.eave, PLUM)
	return m
end

----------------------------------------------------------------------------------------------------
-- Docks
----------------------------------------------------------------------------------------------------
function ER.docks()
	local m = section("Docks")
	local x = WH.x0 -- the dock face
	-- docks 2 and 3 open (the morning's load-outs, the truck at dock 3), dock 1 closed (the returns
	-- are in)
	for _, d in DOCKS do
		local dk = station(WB.model(m, "Dock" .. d.n), "Dock", d.n, "Docks", { Use = d.use })
		local z0, z1 = d.z - 4.5, d.z + 4.5
		-- the shelter round the door, bumpers on the dock face, the leveler, the roller door
		R(dk, "ShelterPad", x - 2.4, z0 - 1, x, z0, FLOOR, DOCKTOP + 1.2, RUBBER)
		R(dk, "ShelterPad", x - 2.4, z1, x, z1 + 1, FLOOR, DOCKTOP + 1.2, RUBBER)
		R(dk, "ShelterHead", x - 2.4, z0, x, z1, DOCKTOP, DOCKTOP + 1.2, RUBBER)
		for _, s in { -1, 1 } do R(dk, "Bumper", x - 0.8, d.z + s * 3.6 - 0.4, x - 0.04, d.z + s * 3.6 + 0.4, FLOOR - 1.6, FLOOR - 0.2, RUBBER) end
		R(dk, "Leveler", x + 1, z0 + 0.5, x + 7, z1 - 0.5, FLOOR, FLOOR + 0.03, STEEL)
		R(dk, "LevelerLip", x + 0.9, z0 + 0.5, x + 1.2, z1 - 0.5, FLOOR, FLOOR + 0.05, SAFETY)
		if d.n == 1 then
			R(dk, "RollerDoor", x + 0.4, z0 + 0.3, x + 0.55, z1 - 0.3, FLOOR, DOCKTOP - 0.2, GALV) -- closed
		else
			R(dk, "RollerDoor", x + 0.4, z0 + 0.3, x + 0.55, z1 - 0.3, DOCKTOP - 1.6, DOCKTOP - 0.2, GALV) -- rolled up
		end
		R(dk, "DoorHead", x + 1, z0, x + 2.2, z1, DOCKTOP, DOCKTOP + 1.2, GRAPHM)
		-- the number board and the signal lights
		local nb = R(dk, "NumberBoard", x - 0.3, d.z - 3, x, d.z + 3, DOCKTOP + 1.6, DOCKTOP + 4.0, PLUM)
		words(nb, FACE.W, { { "DOCK " .. d.n, WHITE_T, 0.08, 0.56, font = BRAND }, { d.use, CHAMP_T, 0.6, 0.92 } }, 40)
		R(dk, "Signal", x - 0.25, z1 + 1.4, x - 0.05, z1 + 2.0, 6.2, 6.8, { color = rgb(220, 40, 40), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
		R(dk, "Signal", x - 0.25, z1 + 1.4, x - 0.05, z1 + 2.0, 5.4, 6.0, { color = rgb(40, 200, 80), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
		servicePoint(dk, x + 1, z0, x + 13, z1, d.n == 1 and "Returns" or "LoadOut")
	end
	-- the plum canopy over the docks, on tie rods; a light under it
	local cy = DOCKTOP + 4.6
	local cnp = R(m, "DockCanopy", x - 6, WELL.z0 + 2, x, WELL.z1 - 2, cy, cy + 0.5, PLUMM)
	R(m, "CanopyFascia", x - 6.2, WELL.z0 + 2, x - 6, WELL.z1 - 2, cy - 0.3, cy + 0.6, CHAMP)
	for _, z in { -703, -685, -667 } do rod(m, "TieRod", V(x - 5.6, cy + 0.5, z), V(x, cy + 5, z), 0.15, GRAPHM) end
	local fx = R(m, "CanopyLight", x - 3.4, -686, x - 2.6, -684, cy - 0.12, cy, NEON)
	lamp(fx, Enum.NormalId.Bottom, 1.2, 24)

	-- the van and will-call door: the roller door rolled up, its frame, the sign, bollards
	local vd = station(WB.model(m, "VanDoor"), "VanDoor", 1, "VanBay")
	R(vd, "Frame", x - 0.3, VANDOOR.z0 - 0.4, x, VANDOOR.z0, Y, DOCKTOP + 0.4, GRAPHM)
	R(vd, "Frame", x - 0.3, VANDOOR.z1, x, VANDOOR.z1 + 0.4, Y, DOCKTOP + 0.4, GRAPHM)
	R(vd, "Frame", x - 0.3, VANDOOR.z0 - 0.4, x, VANDOOR.z1 + 0.4, DOCKTOP, DOCKTOP + 0.4, GRAPHM)
	R(vd, "RollerDoor", x + 0.4, VANDOOR.z0 + 0.3, x + 0.55, VANDOOR.z1 - 0.3, DOCKTOP - 1.6, DOCKTOP - 0.2, GALV)
	R(vd, "DoorHead", x + 1, VANDOOR.z0, x + 2.2, VANDOOR.z1, DOCKTOP, DOCKTOP + 1.2, GRAPHM)
	local vs = R(vd, "Sign", x - 0.3, VANDOOR.z0, x, VANDOOR.z1, DOCKTOP + 1.0, DOCKTOP + 3.2, PLUM)
	words(vs, FACE.W, { { "VANS  ·  WILL-CALL", WHITE_T, 0.18, 0.82, font = BRAND } }, 40)
	for _, z in { VANDOOR.z0 - 1.4, VANDOOR.z1 + 1.4 } do K.bollard(vd, x - 0.9, z, Y) end
	servicePoint(vd, x + 1, VANDOOR.z0, x + 13, VANDOOR.z1, "VanDoor")

	-- Lakeside's box truck backed onto dock 3 (its rear on the bumpers), in the approved livery: on the
	-- white box LAKESIDE (bold, plum, letter-spaced) over EVENT RENTALS, a plum band along the bottom
	-- with the range in warm white and a champagne pinstripe over it; the cab's doors plum. The truck
	-- is the library's 26-ft box truck (VEHICLE_LIBRARY.md: the 18.5-long prop it replaces is
	-- retired, 2026-12-17). The livery is drawn on it standing level, then it is settled on the well
	-- (rear wheels on the pad, front wheels up the ramp) with the livery on it.
	local bt = "AcademyBoxTruck"
	local src = game:GetService("ServerStorage"):FindFirstChild("GrindLineAssets")
	src = src and src:FindFirstChild(bt)
	local truck = src and prop(m, bt, V(x - 1.6 - src:GetExtentsSize().Z / 2, WELL.pad, DOCKS[3].z), V(-1, 0, 0), nil, "solid")
	if truck then
		truck.Name = "BoxTruck"
		truck:SetAttribute("Asset", bt)
		truck:SetAttribute("Vehicle", "26-ft box truck")
		truck:SetAttribute("Livery", "Lakeside Event Rentals")
		truck:SetAttribute("Operational", false)
		local box = truck:FindFirstChild("CargoBox", true)
		local _, ts = truck:GetBoundingBox()
		local rear, ty = x - 1.6, WELL.pad -- (the cab to the west; the pad under it)
		local bx0, bx1 = rear - (box and box.Size.Z or 26), rear -- the box, along x
		local bm = (bx0 + bx1) / 2
		local front = rear - ts.Z
		livery(truck, truck, DOCKS[3].z, {
			{ name = "LiveryBand", x0 = bx0 + 0.5, x1 = bx1 - 0.4, y0 = ty + 3.65, y1 = ty + 5.1, pps = 30, rows = {
				{ fill = PLUM_C, y0 = 0, y1 = 1 },
				{ "TENTS  ·  TABLES  ·  CHAIRS  ·  STAGING", WARM_C, y0 = 0.28, y1 = 0.74, x0 = 0.25, x1 = 0.75 },
			} },
			{ name = "LiveryPinstripe", x0 = bx0 + 0.5, x1 = bx1 - 0.4, y0 = ty + 5.25, y1 = ty + 5.39, pps = 30, rows = {
				{ fill = CHAMP_C, y0 = 0, y1 = 1 },
			} },
			{ name = "LiveryName", x0 = bm - 8, x1 = bm + 8, y0 = ty + 6.55, y1 = ty + 11.12, pps = 40, rows = {
				{ "L A K E S I D E", PLUM_C, y0 = 0.04, y1 = 0.6, font = BRAND },
				{ "E V E N T   R E N T A L S", PLUM_C, y0 = 0.68, y1 = 0.94, x0 = 0.18, x1 = 0.82 },
			} },
			{ name = "LiveryCab", x0 = front + 1.1, x1 = front + 3.9, y0 = ty + 3.3, y1 = ty + 6.0, pps = 20, rows = {
				{ fill = PLUM_C, y0 = 0, y1 = 1 },
			} },
		})
		K.settleVehicle(truck, V(-1, 0, 0))
	else
		warn("[EventRental] missing the box truck")
	end

	-- Lakeside's van in the VANS bay, backed up to the van door (the game's van, anchored, its seats
	-- and scripts taken out; it doesn't drive): white, the plum band along the lower body above the
	-- wheels, the brand mark at the rear of each side and LAKESIDE / EVENT RENTALS in plum ahead of it,
	-- on the cargo panel (as the Copper Spoon's van: the band and the panel are planes through the
	-- side's outermost points, so nothing floats or sinks)
	local src = game:GetService("ReplicatedStorage"):FindFirstChild("Vehicles")
	src = src and src:FindFirstChild("Van")
	if src then
		local van = src:Clone()
		for _, d in van:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanTouch = false
			elseif d:IsA("LuaSourceContainer") or d:IsA("VehicleSeat") or d:IsA("Seat") then
				d:Destroy()
			end
		end
		local VZ = (VANDOOR.z0 + VANDOOR.z1) / 2
		-- (2026-12-25, T&L) the game's van has its pivot where the wheels meet the ground: set down on the
		-- yard, not 0.5 over it (it floated); the band's, the panel's and the collider's heights with it
		local c = V(x - 11.5, Y, VZ)
		van:PivotTo(CFrame.lookAt(c, c + V(-1, 0, 0))) -- the cab west, its back to the door
		local vcf, vs = van:GetBoundingBox()
		van:PivotTo(van:GetPivot() + V(x - 1.6 - (vcf.Position.X + vs.Z / 2), 0, 0)) -- its rear 1.6 off the wall
		van.Name = "LakesideVan"
		van:SetAttribute("Livery", "Lakeside Event Rentals")
		van:SetAttribute("Operational", false)
		van.Parent = m
		vcf, vs = van:GetBoundingBox()
		local cx = vcf.Position.X
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { van }
		local blind = {}
		for _, d in van:GetDescendants() do
			if d:IsA("BasePart") and not d.CanQuery then
				d.CanQuery = true
				table.insert(blind, d)
			end
		end
		local function side(s, px, py) -- the side's z at (px, py), nil off the body
			local hit = workspace:Raycast(V(px, py, VZ + s * 8), V(0, 0, -s * 8), params)
			return hit and hit.Position.Z
		end
		local function outer(s, a, b) return (a and b) and (s > 0 and math.max(a, b) or math.min(a, b)) or a or b end
		-- a plane on the side from height y0 to y1 between u0 and u1 (along X): through the outermost
		-- points at its two edges, pushed out by the most the side stands proud of it in between
		local function plane(s, u0, u1, y0, y1)
			local zb, zt
			for px = u0 + 0.25, u1 - 0.25, 0.5 do
				zb, zt = outer(s, zb, side(s, px, y0)), outer(s, zt, side(s, px, y1))
			end
			if not (zb and zt) then return nil end
			local up = (V(0, y1, zt) - V(0, y0, zb)).Unit
			local out = V(0, -up.Z, up.Y) * s
			local bulge = 0
			for px = u0 + 0.25, u1 - 0.25, 0.5 do
				for py = y0 + 0.1, y1 - 0.1, 0.15 do
					local pz = side(s, px, py)
					if pz then bulge = math.max(bulge, (pz - (zb + (zt - zb) * (py - y0) / (y1 - y0))) * s) end
				end
			end
			return function(px, py, d) -- a point on the plane, d out from it
				return V(px, py, zb + (zt - zb) * (py - y0) / (y1 - y0)) + out * (bulge + d)
			end, up, out
		end
		local BAND = { u0 = cx - 7.6, u1 = cx + 8.9, y0 = Y + 3.6, y1 = Y + 4.25 }
		local CP = { u0 = cx + 2.0, u1 = cx + 8.7, y0 = Y + 4.45, y1 = Y + 6.8 } -- the cargo panel (the roof: Y + 7.2)
		for _, s in { -1, 1 } do
			local on, up = plane(s, BAND.u0, BAND.u1, BAND.y0, BAND.y1)
			if on then
				local mid = on((BAND.u0 + BAND.u1) / 2, (BAND.y0 + BAND.y1) / 2, 0.02)
				local b = Build.part(m, "VanBand", V(BAND.u1 - BAND.u0, (BAND.y1 - BAND.y0) / up.Y, 0.04), CFrame.fromMatrix(mid, V(1, 0, 0), up), deco(PLUM_C))
				b.CanQuery = false
			end
			local onP, upP, outP = plane(s, CP.u0, CP.u1, CP.y0, CP.y1)
			if onP then
				local S = 2.0 -- the mark, at the rear
				local yMid = (CP.y0 + CP.y1) / 2
				local lm = logo(m, onP(CP.u1 - 0.15 - S / 2, yMid, 0.01), outP, S, upP)
				for _, d in lm:GetDescendants() do if d:IsA("BasePart") then d.CanQuery = false end end
				local TW = (CP.u1 - CP.u0) - 0.45 - S - 0.3
				local nx = CP.u0 + 0.15 + TW / 2
				local function line(name, y0, y1, rows)
					local lp = Build.part(m, name, V(TW, (y1 - y0) / upP.Y, 0.02), CFrame.fromMatrix(onP(nx, (y0 + y1) / 2, 0.03), V(1, 0, 0), upP), GHOST)
					lp.CanQuery = false
					words(lp, s > 0 and Enum.NormalId.Back or Enum.NormalId.Front, rows, 50)
				end
				line("VanName", yMid - 0.05, yMid + 0.95, { { "L A K E S I D E", PLUM_C, 0, 1, font = BRAND, x0 = 0, x1 = 1 } })
				line("VanNameSub", yMid - 0.65, yMid - 0.2, { { "E V E N T   R E N T A L S", PLUM_C, 0, 1, x0 = 0, x1 = 1 } })
			end
		end
		for _, d in blind do d.CanQuery = false end
		-- players walk round the parked van, not through it (an invisible box round its body)
		WB.rect(m, "VanCollider", cx - vs.Z / 2 + 0.3, VZ - vs.X / 2 + 0.65, cx + vs.Z / 2 - 0.3, VZ + vs.X / 2 - 0.65, Y + 0.2, Y + vs.Y - 0.8, { transparency = 1, collide = true, shadow = false })
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Showroom (the ground floor of the front block)
----------------------------------------------------------------------------------------------------
function ER.showroom()
	local m = section("Showroom")
	local F = FLOOR
	local CL = UP - 0.7 -- the ceiling

	-- 1. an elegant wedding reception (west of the entrance): the ceremony arch on a white dance floor,
	-- the dressed round table for six with gold chiavari chairs and the full place settings, a
	-- crystal chandelier, blush uplights at the arch
	local wd = station(WB.model(m, "WeddingDisplay"), "Display", 1, "Showroom", { Theme = "Elegant wedding reception" })
	EK.danceFloor(wd, -281.4, -724.6, -270.6, -720.2, F)
	prop(wd, "arch", V(-276, F, -725.8), V(0, 0, 1), 1.25, "soft") -- (the softer arch, 2026-12-17)
	EK.uplight(wd, V(-281.7, F, -726.2), rgb(255, 196, 206))
	EK.uplight(wd, V(-270.3, F, -726.2), rgb(255, 196, 206))
	-- (corrections, 2026-12-17) the cloth a deeper ivory than the porcelain, so the plates, the
	-- glasses and the napkins read against it (smooth: the Fabric material greys light colours)
	-- (approved 2026-12-17: "ivory is good"; the kit's shared ivory option, EK.Cloth)
	local IVORYCLOTH = EK.Cloth.ivory
	EK.weddingTable(wd, V(-275.5, 0, -715), F, { napkin = LINENS[1], a0 = math.rad(30), cloth = IVORYCLOTH, top = IVORYCLOTH })
	H.prop(wd, "CateringChandelier", V(-275.5, CL - 3.1, -715), V(0, 0, 1), 1, "tiny")
	R(wd, "ChandelierRod", -275.55, -715.05, -275.45, -714.95, CL - 0.6, CL, DARKS)
	local cl = R(wd, "ChandelierLight", -275.7, -715.2, -275.3, -714.8, CL - 2.2, CL - 1.8, GHOST)
	lamp(cl, nil, 0.55, 14, rgb(255, 232, 200)) -- (corrections, 2026-12-17) 0.9 over-lit the whites
	standSign(wd, -270.9, -709.2, F, true, "WEDDINGS", "Ceremonies · receptions")
	-- (the finishing pass) the wall beside it moulded, with two photographs of weddings Lakeside dressed
	moulding(wd, false, -283.9, 1, -727, -712.2, F, CL)
	photo(wd, V(-283.9, F + 5.5, -723.1), OUT.E, 4.6, "ceremony", "The Hughes–Patel wedding · The Commons")
	photo(wd, V(-283.9, F + 5.5, -716.6), OUT.E, 4.6, "reception", "Wedding reception · The Commons lawn")

	-- 2. a private celebration / cocktail reception (east of the entrance, by the glazing): high
	-- cocktail tables with champagne, a lounge (sofa, armchairs, a coffee table), the rose flower wall
	-- as the photo backdrop, festoon lights overhead
	local cc = station(WB.model(m, "CelebrationDisplay"), "Display", 2, "Showroom", { Theme = "Private celebration / cocktail reception" })
	EK.cocktailGroup(cc, { V(-259, 0, -725.6), V(-251.5, 0, -725.6), V(-259.5, 0, -716) }, F)
	prop(cc, "Sofa", V(-248.9, F, -715), V(-1, 0, 0), nil, "soft")
	prop(cc, "CateringArmchair", V(-254.8, F, -717.3), V(1, 0, 0), 0.94, "soft")
	prop(cc, "CateringArmchair", V(-254.8, F, -713.1), V(1, 0, 0), 0.94, "soft")
	WB.disc(cc, "CoffeeTable", V(-251.7, 0, -715.2), 0.25, F, F + 1.2, CHAMP)
	WB.disc(cc, "CoffeeTop", V(-251.7, 0, -715.2), 0.95, F + 1.2, F + 1.3, deco(rgb(236, 232, 226), Enum.Material.Marble))
	H.prop(cc, "TablewareFlute", V(-251.4, F + 1.3, -715), V(0, 0, 1), nil, "tiny")
	H.prop(cc, "TablewareFlute", V(-252, F + 1.3, -715.5), V(0, 0, 1), nil, "tiny")
	prop(cc, "flowerWall", V(-259.2, F, -711.4), V(0, 0, -1), 1.6, "soft") -- (roses and hydrangeas, 2026-12-17)
	EK.stringLights(cc, V(-261.6, CL - 0.6, -726.6), V(-247.6, CL - 0.6, -726.6), 9, 0.9)
	EK.stringLights(cc, V(-261.6, CL - 0.6, -714.2), V(-247.6, CL - 0.6, -714.2), 9, 0.9)
	local cg = R(cc, "Glow", -255, -721, -254.6, -720.6, CL - 1.2, CL - 0.8, GHOST)
	lamp(cg, nil, 0.8, 16, rgb(255, 220, 170))
	standSign(cc, -261.7, -718.4, F, true, "CELEBRATIONS", "Parties · cocktail receptions")

	-- 3. a corporate event / conference: a stage riser with the lectern before the projection screen
	-- (the welcome slide), a dressed conference table with notepads and water, theatre seating behind
	local co = station(WB.model(m, "CorporateDisplay"), "Display", 3, "Showroom", { Theme = "Corporate event / conference" })
	EK.stage(co, -250.6, -710.4, -247.1, -699.6, F, 0.8, { steps = "W" })
	local _, scr = EK.screen(co, V(-247.25, F, -705), V(-1, 0, 0), 8, 4.4, 3.4)
	words(scr, Enum.NormalId.Front, {
		{ "WESTBRIDGE BUSINESS FORUM", PLUM_C, 0.18, 0.4, font = BRAND },
		{ "Welcome", GRAPH_C, 0.46, 0.66 },
		{ "Staging, AV and seating by Lakeside Event Rentals", GRAPH_C, 0.76, 0.86 },
	}, 40)
	local _, lf = EK.lectern(co, V(-249, F + 0.8, -702.4), V(-1, 0, 0))
	words(lf, Enum.NormalId.Front, { { "LAKESIDE", WHITE_T, 0.3, 0.7, font = BRAND } }, 40)
	EK.uplight(co, V(-247.7, F + 0.8, -709.8), rgb(120, 160, 255))
	EK.uplight(co, V(-247.7, F + 0.8, -700.2), rgb(120, 160, 255))
	-- (the finishing pass) professional banquet and conference seating, not office chairs
	EK.conferenceRow(co, V(-255.3, 0, -709), V(-255.3, 0, -701), F, 4, V(1, 0, 0), { cloth = { color = PLUM_C }, runner = CHAMPL, chair = "banquetChair" })
	EK.chairRow(co, "banquetChair", V(-260.6, F, -708), V(-260.6, F, -702), 4, V(1, 0, 0))
	local spot = R(co, "TrackLight", -253, -705.4, -251.4, -704.6, CL - 0.25, CL, DARK)
	lamp(spot, Enum.NormalId.Bottom, 1.4, 14)
	standSign(co, -262.4, -704, F, true, "CORPORATE", "Conferences · meetings · galas")

	-- the samples wall facing the entrance: chair styles on a plinth, fabric swatches, lighting
	-- samples hanging in front; "Plan your event" on its back, towards reception
	local sw = station(WB.model(m, "SamplesWall"), "Samples", 1, "Showroom")
	local swall = R(sw, "Wall", -271, -708, -262, -706.4, F, F + 8, WHITEP)
	R(sw, "Plinth", -270.6, -709.8, -262.4, -708, F, F + 0.6, OAK)
	prop(sw, "chiavari", V(-269.2, F + 0.6, -708.9), V(0, 0, -1), nil, "soft")
	prop(sw, "CateringChair", V(-266.5, F + 0.6, -708.9), V(0, 0, -1), nil, "soft")
	prop(sw, "banquetChair", V(-263.8, F + 0.6, -708.9), V(0, 0, -1), nil, "soft") -- (2026-12-17: the rental banquet chair)
	-- (the finishing pass) the fabric samples: satin, velvet, cotton and linen (their real weaves),
	-- each in the eight event colours, ivory to black, the fabric named at the start of its row and
	-- the colours under the last (the wall faces north: its rows run east to west, as they're read)
	local X0 = -262.15 -- the wall's east end, less a margin: the names, then the samples
	local SW, SG = 0.84, 0.07 -- a sample's width, the gap
	local SX = X0 - 1.35 -- the first sample's east edge
	for j, fab in EK.FABRICS do
		local yt = F + 6.12 - (j - 1) * 0.6
		for i, c in EK.COLOURS do
			local cx = SX - (i - 1) * (SW + SG) - SW / 2
			EK.swatch(sw, CFrame.lookAt(V(cx, yt - 0.26, -708.05), V(cx, yt - 0.26, -709)), SW, 0.52, fab, c[2])
		end
	end
	local fl = R(sw, "FabricNames", SX + 0.08, -708.03, X0, -708, F + 3.72, F + 6.12, WHITEL)
	local rows = {}
	for j, fab in EK.FABRICS do
		local t = ((j - 1) * 0.6 + 0.1) / 2.4
		table.insert(rows, { string.upper(fab), PLUM_C, t, t + 0.3 / 2.4, x0 = 0, x1 = 1 })
	end
	words(fl, FACE.N, rows, 60)
	local cl = R(sw, "ColourNames", SX - 8 * (SW + SG) + SG, -708.03, SX, -708, F + 3.42, F + 3.66, WHITEL)
	local names = {}
	for i, c in EK.COLOURS do
		table.insert(names, { string.upper(c[1]), GRAPH_C, 0.1, 0.9, x0 = (i - 1) / 8 + 0.004, x1 = i / 8 - 0.004 })
	end
	for _, l in words(cl, FACE.N, names, 80):GetChildren() do -- one letter size for all eight
		local tc = Instance.new("UITextSizeConstraint")
		tc.MaxTextSize = 12
		tc.Parent = l
	end
	words(swall, FACE.N, { { "CHAIRS  ·  FABRICS  ·  LIGHTING", PLUM_C, 0.13, 0.21 } }, 40)
	words(swall, FACE.S, {
		{ "Plan your event", PLUM_C, 0.2, 0.36, font = BRAND },
		{ "Tents · tables · chairs · staging", GRAPH_C, 0.42, 0.52 },
		{ "lighting · tableware · dance floors", GRAPH_C, 0.54, 0.64 },
	}, 40)
	for _, x in { -269.4, -266.5, -263.6 } do
		R(sw, "Cord", x - 0.03, -709.03, x + 0.03, -708.97, CL - 1.1, CL, DARKS)
		Build.part(sw, "Globe", V(0.6, 0.6, 0.6), CFrame.new(x, CL - 1.35, -709), { color = rgb(255, 232, 196), finish = { material = Enum.Material.Neon }, shape = BALL, collide = false, shadow = false })
	end
	local ss = R(sw, "TrackLight", -268.8, -703, -267.2, -702.2, CL - 0.25, CL, DARK)
	lamp(ss, Enum.NormalId.Bottom, 1.2, 16)

	-- reception, facing the entrance
	local rc = station(WB.model(m, "Reception"), "Reception", 1, "Showroom")
	R(rc, "Desk", -275, -696.2, -267, -694, F, F + 3.4, PLUM)
	R(rc, "Top", -275.2, -696.4, -266.8, -693.8, F + 3.4, F + 3.6, CHAMP)
	logo(rc, V(-271, F + 1.9, -696.2), OUT.N, 1.9)
	counterPanels(rc, true, -696.2, -1, -275, -267, F, F + 3.4, { { -274.7, -272.4 }, { -269.6, -267.3 } }) -- (2026-12-17)
	R(rc, "Monitor", -272.6, -694.7, -270.4, -694.55, F + 3.9, F + 5.3, DARKS)
	R(rc, "MonitorStand", -271.6, -694.7, -271.4, -694.5, F + 3.6, F + 3.9, DARKS)
	prop(rc, "CateringConferenceChair", V(-271, F, -692.6), V(0, 0, -1), nil, "soft")
	servicePoint(rc, -275, -699, -267, -696.4, "Reception")

	-- consultation desks: a laptop and the catalog on each, a planner's chair, two client chairs
	for i, x in { -259, -253 } do
		local cd = station(WB.model(m, "ConsultationDesk"), "Consultation", i, "Showroom")
		R(cd, "Top", x - 2, -696.8, x + 2, -694.6, F + 2.4, F + 2.55, OAK)
		R(cd, "End", x - 2, -696.8, x - 1.8, -694.6, F, F + 2.4, WHITEP)
		R(cd, "End", x + 1.8, -696.8, x + 2, -694.6, F, F + 2.4, WHITEP)
		R(cd, "Laptop", x - 0.7, -695.9, x + 0.5, -695.1, F + 2.55, F + 2.6, DARKS)
		Build.part(cd, "LaptopScreen", V(1.2, 0.85, 0.05), CFrame.new(x - 0.1, F + 3.0, -694.95) * CFrame.Angles(math.rad(-12), 0, 0), DARKS)
		R(cd, "Catalog", x + 0.8, -696.4, x + 1.7, -695.2, F + 2.55, F + 2.7, deco(PLUM_C))
		prop(cd, "CateringConferenceChair", V(x, F, -693.1), V(0, 0, -1), nil, "soft")
		prop(cd, "CateringChair", V(x - 1.05, F, -698.4), V(0, 0, 1), nil, "soft")
		prop(cd, "CateringChair", V(x + 1.05, F, -698.4), V(0, 0, 1), nil, "soft")
	end

	-- the will-call counter on the shared wall, its hatch through to the warehouse
	local wc = station(WB.model(m, "WillCall"), "WillCall", 1, "Showroom")
	R(wc, "Counter", -283.9, -712, -281, -700, F, F + 3.4, PLUM)
	R(wc, "Top", -283.9, -712.2, -280.8, -699.8, F + 3.4, F + 3.6, CHAMP)
	counterPanels(wc, false, -281, 1, -712, -700, F, F + 3.4, { { -711.6, -708.2 }, { -707.7, -704.3 }, { -703.8, -700.4 } }) -- (2026-12-17)
	for _, z in { HATCH[1] - 0.3, HATCH[2] } do R(wc, "HatchFrame", -284, z, -283.75, z + 0.3, HATCH[3], HATCH[4], GRAPHM) end
	R(wc, "HatchFrame", -284, HATCH[1] - 0.3, -283.75, HATCH[2] + 0.3, HATCH[4], HATCH[4] + 0.3, GRAPHM)
	local wsn = R(wc, "Sign", -283.9, -711, -283.75, -701, HATCH[4] + 0.8, HATCH[4] + 2.6, PLUM)
	words(wsn, FACE.E, { { "WILL-CALL", WHITE_T, 0.1, 0.58, font = BRAND }, { "Order pickup", CHAMP_T, 0.62, 0.9 } }, 40)
	WB.disc(wc, "Bell", V(-281.6, 0, -701.2), 0.22, F + 3.6, F + 3.8, CHAMPL)
	servicePoint(wc, -281, -712, -277.5, -700, "WillCall")

	-- the back of house: the lift, two WCs, the office (the stair: below)
	local bb = WB.model(m, "BackOfHouse")
	R(bb, "LiftShaft", -275.5, -681.5, -271.2, -677, F, CEIL, LINING)
	for _, y in { F, UP } do
		R(bb, "LiftDoors", -274.6, -681.6, -272.1, -681.5, y, y + 7.4, STEEL)
		R(bb, "LiftButton", -271.9, -681.58, -271.6, -681.5, y + 3.6, y + 4.2, DARKS)
	end
	-- (the finishing pass) the WC doorways 2.8 wide: at 2 a player (2 across) couldn't get through
	wall(bb, "Partition", true, -271.2, -261, -683.2, -682.8, F, CL, { { -270.8, -268.0, F, DOORTOP }, { -264.9, -262.1, F, DOORTOP } }, LINING)
	R(bb, "Partition", -266.2, -682.8, -265.8, -677, F, CL, LINING)
	R(bb, "Partition", -261.2, -686.2, -260.8, -677, F, CL, LINING)
	wall(bb, "Partition", true, -260.8, FB.x1 - 1, -686.2, -685.8, F, CL, { { -258.6, -255.6, F, DOORTOP } }, LINING)
	for _, x in { -269.6, -264.6 } do
		prop(bb, "SawyerToilet", V(x, F, -678.6), V(0, 0, -1), nil, "solid")
		prop(bb, "SawyerVanity", V(x + 2.6, F, -678.1), V(0, 0, -1), nil, "solid")
	end
	board(bb, "WCSign", -270.2, -683.35, -266.4, -683.2, DOORTOP + 0.2, DOORTOP + 1.0, GRAPHITE, { "N" }, "Restrooms", WHITE_T, 40)
	-- (the finishing pass) the restrooms' doors: they open and close (the game's door prompt) and
	-- swing into the restroom
	for _, d in { { -270.8, -268.0 }, { -264.9, -262.1 } } do wcDoor(bb, d[1], d[2], F, DOORTOP, -683, 1, 0.2) end
	-- the showroom's east wall and the office wall moulded, with photographs of a business forum, a
	-- community lunch and a garden party
	moulding(m, false, -247, -1, -699.4, -686.2, F, CL)
	moulding(m, true, -686.2, -1, -255.6, -247, F, CL, 2)
	moulding(m, true, -686.2, -1, -260.8, -258.6, F, CL, 0)
	photo(m, V(-247, F + 5.5, -696.0), OUT.W, 4.6, "forum", "Westbridge Business Forum")
	photo(m, V(-247, F + 5.5, -689.6), OUT.W, 4.6, "community", "Community lunch · The Commons")
	photo(m, V(-251.3, F + 5.5, -686.2), OUT.N, 4.6, "garden", "Garden party · The Commons")
	local of = station(WB.model(bb, "Office"), "Office", 1, "Office")
	R(of, "Desk", -256.5, -679.6, -250.5, -677.3, F + 2.4, F + 2.55, OAK)
	R(of, "DeskEnd", -256.5, -679.6, -256.3, -677.3, F, F + 2.4, WHITEP)
	R(of, "DeskEnd", -250.7, -679.6, -250.5, -677.3, F, F + 2.4, WHITEP)
	R(of, "Monitor", -254.6, -678.1, -252.4, -677.95, F + 2.8, F + 4.1, DARKS)
	prop(of, "CateringConferenceChair", V(-253.5, F, -681), V(0, 0, 1), nil, "soft")
	R(of, "FilingCabinet", -260.4, -685.4, -258.8, -683.6, F, F + 4.2, { color = rgb(120, 124, 128), finish = Build.Finish.Metal })
	R(of, "Shelf", -248.2, -685.4, -247, -680, F, F + 6.4, WHITEP)
	for k = 0, 2 do R(of, "Binders", -248.15, -685.2, -247.1, -680.2, F + 1.4 + k * 1.8, F + 2.6 + k * 1.8, deco(({ PLUM_C, rgb(40, 52, 92), rgb(170, 190, 150) })[k + 1])) end
	prop(of, "HousePlant", V(-249.5, F, -684.4), V(0, 0, 1), nil, "soft")

	-- the dog-leg stair (rebuilt 2026-12-17 with the shared Stairs builder; it had been solid oak step
	-- blocks from the floor, one wooden mass with a single handrail). Flight A climbs south along the
	-- west wall from z -690 to the half landing (against the south wall and the lift shaft); flight B
	-- climbs north from the landing to the upper floor at z -690. A plastered spine wall between them
	-- carries flight B's inner side and closes flight A's; oak treads, white risers and stringers,
	-- handrails on both sides of both flights (on the walls along A, on glass guards along B, whose
	-- sides are open). Under flight B the high end stays open (a plant); its low end, where the soffit
	-- is under 7 above the floor (Stairs.STD.headroom), is closed off as a stair cupboard so nobody
	-- walks into it.
	local st = WB.model(m, "Stair")
	local r = (UP - FLOOR) / 18
	local SL = { tread = OAK, riser = LINING, stringer = LINING, soffit = LINING, rail = CHAMP, post = CHAMP, glass = BALGLASS }
	local SPINE = { -280.15, -279.85 }
	Stairs.flight(st, "FlightA", { axis = "Z", dir = 1, at = -690, from = STAIR.x0 + 0.1, to = SPINE[1], y = F, risers = 9, rise = r, going = 1.1, sides = { "wall", "wall" }, under = "closed", look = SL })
	Stairs.landing(st, "Landing", STAIR.x0 + 0.1, -681.3, -275.5, STAIR.z1, F + 9 * r, SL)
	-- flight B's outer guard stands 0.35 in from its edge, clear of the upstairs balustrade above it
	local _, fb = Stairs.flight(st, "FlightB", { axis = "Z", dir = -1, at = -681.2, from = SPINE[1], to = STAIR.x1, y = F + 9 * r, risers = 9, rise = r, going = 1.1, sides = { "guard", "guard" }, under = "open", posts = { foot = true, head = false }, guardInset = { 0.1, 0.35 }, look = SL })
	Stairs.spandrel(st, "Spine", "Z", -690, fb.underside(-690), -681.3, fb.underside(-681.3), SPINE[1], SPINE[2], F, LINING)
	-- the stair cupboard: its front where the soffit is 7 above the floor, its side under flight
	-- B's outer stringer, and the strip under the landing beside the lift shaft
	local zc = -681.2 - ((F + Stairs.STD.headroom) - fb.underside(-681.2)) / (r / 1.1)
	local cb = WB.model(st, "StairCupboard")
	R(cb, "Front", SPINE[2], zc - 0.1, STAIR.x1 - 0.2, zc + 0.1, F, fb.underside(zc - 0.1), LINING)
	Stairs.spandrel(cb, "Side", "Z", zc - 0.1, fb.underside(zc - 0.1), -681.2, fb.underside(-681.2), STAIR.x1 - 0.2, STAIR.x1, F, LINING)
	R(cb, "Side", STAIR.x1 - 0.2, -681.3, -275.5, STAIR.z1, F, F + 9 * r - 0.6, LINING)
	R(cb, "Door", -279.1, zc - 0.16, -276.9, zc - 0.1, F + 0.05, F + 5.6, OAK)
	R(cb, "Pull", -277.35, zc - 0.22, -277.25, zc - 0.16, F + 2.4, F + 3.4, FITTING)
	prop(st, "HousePlant", V(-278, F, -688.2), V(0, 0, 1), nil, "soft")

	-- the ceiling's light panels
	for _, p in { { -276, -724 }, { -266, -724 }, { -255, -724 }, { -276, -704 }, { -266, -700 }, { -255, -704 }, { -266, -690 } } do
		panel(m, p[1], p[2], CL, 3, 1)
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Studio (the upper floor)
----------------------------------------------------------------------------------------------------
function ER.studio()
	local m = section("Studio")
	local U = UP
	local H8 = U + 7.6 -- the upstairs door heads
	local pt = WB.model(m, "Partitions")
	wall(pt, "Partition", true, FB.x0, FB.x1 - 1, -711.6, -711.2, U, CEIL, { { -279, -275, U, H8 }, { -259, -255, U, H8 } }, LINING)
	wall(pt, "Partition", false, -711.2, FB.z1 - 1, -267.7, -267.3, U, CEIL, { { -707, -703, U, H8 }, { -692, -688, U, H8 } }, LINING)
	wall(pt, "Partition", true, FB.x0, -267.7, -693.7, -693.3, U, CEIL, { { -276, -272, U, H8 } }, LINING)
	R(pt, "Partition", -267.3, -699.7, FB.x1 - 1, -699.3, U, CEIL, LINING)
	wall(pt, "Partition", true, -267.3, FB.x1 - 1, -685.7, -685.3, U, CEIL, { { -252, -249, U, H8 } }, LINING)
	wall(pt, "Partition", true, -271.2, -267.7, -683.2, -682.8, U, CEIL, { { -270.9, -268.1, U, H8 } }, LINING) -- 2.8 wide (the finishing pass)
	-- the stair's balustrades
	R(pt, "Balustrade", STAIR.x0, -690.1, -280, -689.9, U, U + 3.4, BALGLASS)
	R(pt, "Handrail", STAIR.x0, -690.15, -280, -689.85, U + 3.4, U + 3.6, CHAMP)
	R(pt, "Balustrade", -276.1, STAIR.z0, -275.9, -681.5, U, U + 3.4, BALGLASS)
	R(pt, "Handrail", -276.15, STAIR.z0, -275.85, -681.5, U + 3.4, U + 3.6, CHAMP)
	-- the upstairs WC (its door: the finishing pass)
	prop(pt, "SawyerToilet", V(-269.4, U, -678.6), V(0, 0, -1), nil, "solid")
	wcDoor(pt, -270.9, -268.1, U, H8, -683, 1, 0.2)

	-- the event planning studio: the planning table (a venue's floor plan, swatch books, a tablet, a
	-- sample place setting), the materials board, the furniture catalogs, mood boards on easels, the
	-- design workstation, pendants
	local ps = station(WB.model(m, "PlanningStudio"), "PlanningTable", 1, "PlanningStudio")
	R(ps, "Top", -273, -722.2, -261, -718.2, U + 2.35, U + 2.5, OAK)
	R(ps, "Leg", -272.4, -721.6, -272, -718.8, U, U + 2.35, DARK)
	R(ps, "Leg", -262, -721.6, -261.6, -718.8, U, U + 2.35, DARK)
	local sheet = R(ps, "FloorPlan", -270.4, -721.6, -264.4, -718.8, U + 2.5, U + 2.52, deco(rgb(242, 238, 228))) -- (corrections) a warm paper white
	words(sheet, Enum.NormalId.Top, { { "COMMONS LAKE LAWN  ·  120 GUESTS", PLUM_C, 0.04, 0.16 } }, 50)
	for i = 0, 2 do
		for j = 0, 1 do WB.disc(ps, "PlanTable", V(-269.4 + i * 1.5, 0, -720.7 + j * 1.0), 0.32, U + 2.52, U + 2.53, deco(PLUM_C)) end
	end
	R(ps, "PlanDanceFloor", -265.2, -721.2, -264.7, -719.4, U + 2.52, U + 2.53, deco(GRAPH_C))
	-- (the finishing pass) a fabric sample book open in a fan, the planner's diary, a tape measure
	fanDeck(ps, V(-271.9, U + 2.5, -721.15), PLUM_C, { { "satin", 1 }, { "satin", 3 }, { "velvet", 6 }, { "linen", 4 } })
	R(ps, "Tablet", -272.5, -719.6, -271.3, -718.8, U + 2.5, U + 2.55, DARKS)
	R(ps, "Diary", -263.9, -721.9, -263.0, -721.25, U + 2.5, U + 2.62, deco(PLUM_C))
	R(ps, "DiaryBand", -263.55, -721.92, -263.45, -721.23, U + 2.5, U + 2.63, CHAMPL)
	WB.disc(ps, "TapeMeasure", V(-263.7, 0, -719.1), 0.24, U + 2.5, U + 2.62, deco(rgb(232, 196, 64)))
	WB.disc(ps, "TapeHub", V(-263.7, 0, -719.1), 0.1, U + 2.62, U + 2.64, DARKS)
	H.placeSetting(ps, V(-262.4, 0, -720.2), U + 2.5, V(-1, 0, 0), { napkin = LINENS[1] })
	for _, x in { -270, -267, -264 } do
		prop(ps, "CateringChair", V(x, U, -723.5), V(0, 0, 1), nil, "soft")
		prop(ps, "CateringChair", V(x, U, -716.9), V(0, 0, -1), nil, "soft")
	end
	for _, x in { -270.5, -267, -263.5 } do
		R(ps, "Cord", x - 0.03, -720.23, x + 0.03, -720.17, U + 6.4, CEIL, DARKS)
		post(ps, "Shade", x, -720.2, U + 5.7, U + 6.4, 1.1, { color = PLUM_C, finish = Build.Finish.Metal, collide = false })
	end
	local pl = R(ps, "PendantGlow", -267.3, -720.5, -266.7, -719.9, U + 5.55, U + 5.7, NEON)
	lamp(pl, Enum.NormalId.Bottom, 0.75, 12) -- (corrections, 2026-12-17) 1.1 over-lit the table
	local mb = station(WB.model(m, "MaterialsBoard"), "Samples", 2, "PlanningStudio")
	local pin = R(mb, "Board", -283.95, -727, -283.8, -718, U + 1.6, U + 6.8, { color = rgb(196, 160, 116), finish = { material = Enum.Material.Cardboard } })
	words(pin, FACE.E, { { "MATERIALS  ·  FABRICS  ·  FINISHES", PLUM_C, 0.03, 0.13 } }, 40)
	-- (the finishing pass) the real fabrics top and bottom (satin and velvet; linen and cotton), the
	-- furniture finishes between (oak, walnut, whitewash, gold)
	local BOARD = {
		[0] = { { "linen", 4 }, { "linen", 1 }, { "cotton", 3 }, { "cotton", 8 } },
		[2] = { { "satin", 1 }, { "satin", 2 }, { "velvet", 6 }, { "velvet", 5 } },
	}
	local FINISHES = { { rgb(196, 160, 116), Enum.Material.Wood }, { rgb(110, 78, 54), Enum.Material.Wood }, { rgb(232, 228, 220), Enum.Material.Wood }, { rgb(212, 172, 92), Enum.Material.Metal } }
	for i = 0, 3 do
		for j = 0, 2 do
			local z, y = -726.4 + i * 2.1, U + 2.0 + j * 1.45
			if BOARD[j] then
				local f = BOARD[j][i + 1]
				local mid = V(-283.74, y + 0.6, z + 0.85)
				EK.swatch(mb, CFrame.lookAt(mid, mid + V(1, 0, 0)), 1.7, 1.2, f[1], EK.COLOURS[f[2]][2])
			else
				R(mb, "Sample", -283.8, z, -283.7, z + 1.7, y, y + 1.2, deco(FINISHES[i + 1][1], FINISHES[i + 1][2]))
			end
		end
	end
	prop(mb, "chiavari", V(-281.6, U, -725.8), V(1, 0, 0), nil, "soft")
	-- the furniture catalogs
	local cat = station(WB.model(m, "Catalogs"), "Catalogs", 1, "PlanningStudio")
	R(cat, "Back", -254, -712.3, -247.2, -711.6, U, U + 6.6, WHITEP)
	for _, x in { -254, -247.4 } do R(cat, "Side", x, -713.1, x + 0.2, -711.6, U, U + 6.6, WHITEP) end
	for k = 0, 3 do
		local y = U + 0.1 + k * 1.6
		R(cat, "Shelf", -253.8, -713.1, -247.4, -712.3, y, y + 0.12, WHITEP)
		R(cat, "Catalogs", -253.6, -713, -247.6, -712.35, y + 0.12, y + 1.3, deco(({ PLUM_C, rgb(40, 52, 92), CHAMP_C, rgb(120, 96, 72) })[k + 1]))
	end
	local ct = R(cat, "Label", -253.8, -713.15, -247.4, -713.1, U + 6.62, U + 7.2, deco(PLUM_C))
	words(ct, FACE.N, { { "FURNITURE & TABLEWARE CATALOGS", WHITE_T, 0.1, 0.9 } }, 40)
	-- (the finishing pass) the portfolio console by the partition: a portfolio of past events open on a
	-- reading stand (its pages two of the photographs), the bound portfolios between champagne
	-- bookends, a fabric sample book, ribbon spools, place cards and a pen cup
	local pc = WB.model(m, "PortfolioConsole")
	R(pc, "Top", -273.4, -713.1, -266.6, -711.65, U + 2.55, U + 2.7, OAK)
	R(pc, "End", -273.4, -713.1, -273.2, -711.65, U, U + 2.55, WHITEP)
	R(pc, "End", -266.8, -713.1, -266.6, -711.65, U, U + 2.55, WHITEP)
	local T = U + 2.7
	do
		local n = V(0, 0.5, -0.866) -- the open portfolio leans back 30 degrees, facing the room
		local c = V(-271.6, T + 0.05 + 0.365, -712.9 + 0.21)
		local cf = CFrame.lookAt(c, c + n)
		R(pc, "ReadingStand", -272.2, -712.6, -271.0, -712.25, T, T + 0.5, OAK)
		Build.box(pc, "PortfolioCover", cf, V(-1.12, -0.44, 0), V(1.12, 0.44, 0.06), deco(PLUM_C))
		for k, img in { "ceremony", "reception" } do
			local u = (k == 1) and -0.55 or 0.55
			local pg = Build.box(pc, "Page", cf, V(u - 0.52, -0.347, -0.02), V(u + 0.52, 0.347, 0), WHITEL)
			local d = Instance.new("Decal")
			d.Texture = PHOTOS[img]
			d.Face = Enum.NormalId.Front
			d.Parent = pg
		end
	end
	local BOOKS = { PLUM_C, CHAMP_C, rgb(250, 248, 242), rgb(44, 44, 48) }
	R(pc, "Bookend", -270.55, -712.85, -270.45, -711.9, T, T + 1.0, CHAMPL)
	for k, col in BOOKS do
		local bx = -270.45 + (k - 1) * 0.27
		R(pc, "Portfolio", bx + 0.02, -712.8, bx + 0.25, -711.95, T, T + 1.25, deco(col))
	end
	R(pc, "Bookend", -269.35, -712.85, -269.25, -711.9, T, T + 1.0, CHAMPL)
	fanDeck(pc, V(-268.3, T, -712.4), rgb(250, 246, 236), { { "linen", 1 }, { "cotton", 2 }, { "velvet", 5 }, { "velvet", 7 } })
	for k, col in { rgb(236, 190, 190), rgb(168, 184, 152), rgb(230, 212, 170) } do
		WB.disc(pc, "RibbonSpool", V(-267.35, 0, -712.9 + k * 0.35), 0.17, T, T + 0.22, deco(col))
	end
	for k = 0, 1 do R(pc, "PlaceCard", -273.3, -712.95 + k * 0.45, -272.95, -712.9 + k * 0.45, T, T + 0.26, WHITEL) end
	WB.disc(pc, "PenCup", V(-272.85, 0, -712.0), 0.17, T, T + 0.45, CHAMPL)
	for k, col in { PLUM_C, GRAPH_C, CHAMP_C } do
		local p0 = V(-272.85 + (k - 2) * 0.06, T + 0.3, -712.0 + (k - 2) * 0.05)
		Build.part(pc, "Pen", V(0.05, 0.62, 0.05), CFrame.new(p0 + V(0, 0.31, 0)) * CFrame.Angles(math.rad((k - 2) * 8), 0, math.rad((k - 2) * 10)), deco(col))
	end

	-- mood boards on easels by the east windows
	for i, e in { { -722, "BLUSH & GOLD WEDDING", { LINENS[1], LINENS[8], LINENS[11], rgb(170, 190, 150) } }, { -716.5, "NAVY & CHAMPAGNE GALA", { LINENS[10], CHAMP_C, rgb(250, 250, 246), GRAPH_C } } } do
		local ez = e[1]
		local es = station(WB.model(m, "MoodBoard"), "MoodBoard", i, "PlanningStudio")
		rod(es, "EaselLeg", V(-249.6, U, ez - 1), V(-249.9, U + 5.6, ez), 0.12, OAK)
		rod(es, "EaselLeg", V(-249.6, U, ez + 1), V(-249.9, U + 5.6, ez), 0.12, OAK)
		local bd = R(es, "Board", -250.05, ez - 1.4, -249.9, ez + 1.4, U + 2.6, U + 5.4, WHITEP)
		words(bd, FACE.W, { { e[2], PLUM_C, 0.04, 0.16 } }, 50)
		for k = 0, 3 do
			local zz, yy = ez - 1.2 + (k % 2) * 1.25, U + 2.8 + math.floor(k / 2) * 1.05
			R(es, "Image", -250.1, zz, -250.05, zz + 1.1, yy, yy + 0.9, deco(e[3][k + 1]))
		end
	end
	-- the design workstation
	local ws = station(WB.model(m, "Workstation"), "Design", 1, "PlanningStudio")
	R(ws, "Desk", -283.9, -717, -281.4, -712.6, U + 2.35, U + 2.5, OAK)
	R(ws, "DeskEnd", -283.9, -712.8, -281.4, -712.6, U, U + 2.35, WHITEP)
	for _, z in { -715.8, -713.8 } do R(ws, "Monitor", -283.6, z - 0.95, -283.45, z + 0.95, U + 2.9, U + 4.1, DARKS) end
	prop(ws, "CateringConferenceChair", V(-280.2, U, -714.8), V(-1, 0, 0), nil, "soft")
	local sg = R(m, "StudioGlow", -268, -715, -267.4, -714.4, CEIL - 0.3, CEIL - 0.1, GHOST)
	lamp(sg, nil, 0.6, 22) -- (corrections, 2026-12-17) 0.9, just under the white ceiling, washed the room out
	servicePoint(ps, -276, -717, -258, -713.5, "Planning", U)

	-- dispatch: the desk under the window over the warehouse, TODAY'S EVENTS
	local dp = station(WB.model(m, "Dispatch"), "Dispatch", 1, "Dispatch")
	R(dp, "Desk", -283.9, -709.5, -281.3, -698, U + 2.35, U + 2.5, OAK)
	R(dp, "DeskEnd", -283.9, -709.5, -281.3, -709.3, U, U + 2.35, WHITEP)
	R(dp, "DeskEnd", -283.9, -698.2, -281.3, -698, U, U + 2.35, WHITEP)
	for _, z in { -706.6, -701.4 } do
		R(dp, "Monitor", -283.4, z - 1.1, -283.25, z + 1.1, U + 2.7, U + 4.0, DARKS)
		prop(dp, "CateringConferenceChair", V(-280.1, U, z), V(-1, 0, 0), nil, "soft")
	end
	R(dp, "Phone", -282.6, -704.4, -282, -703.6, U + 2.5, U + 2.7, DARKS)
	R(dp, "BoardFrame", -267.95, -702.6, -267.7, -694.4, U + 1.8, U + 6.8, STEEL)
	local wbd = R(dp, "Whiteboard", -268.0, -702.4, -267.95, -694.6, U + 2.0, U + 6.6, deco(rgb(252, 252, 250)))
	local INK, RED = rgb(30, 50, 110), rgb(184, 60, 50)
	local LEFT = Enum.TextXAlignment.Left
	local tg = words(wbd, FACE.W, {
		{ "TODAY'S EVENTS", PLUM_C, 0.04, 0.16, font = BRAND },
		{ "time · event · venue · kit · out", GRAPH_C, 0.18, 0.25, align = LEFT },
		{ "08:00  Hughes–Patel wedding · Commons Lake lawn · 120 · Dock 2", INK, 0.3, 0.38, align = LEFT },
		{ "09:30  Business Forum · Town Hall · 80, stage, AV · Dock 3", INK, 0.4, 0.48, align = LEFT },
		{ "11:00  Community picnic · The Commons · tents, tables · Dock 3", INK, 0.5, 0.58, align = LEFT },
		{ "15:00  Ruby's 40th · Maplewood · cocktail set · Van", INK, 0.6, 0.68, align = LEFT },
		{ "18:00  Charity gala · The Copper Spoon · 60, lighting · Dock 2", INK, 0.7, 0.78, align = LEFT },
		{ "RETURNS (Dock 1): Fun Run tents · Spring Fair chairs", RED, 0.84, 0.93, align = LEFT },
	}, 50)
	-- one letter size for every event line (the longest line sets it)
	for _, l in tg:GetChildren() do
		if l:IsA("TextLabel") and l.Position.Y.Scale >= 0.3 then
			local c = Instance.new("UITextSizeConstraint")
			c.MaxTextSize = 10
			c.Parent = l
		end
	end
	local dl = R(dp, "Glow", -276, -703, -275.4, -702.4, CEIL - 0.3, CEIL - 0.1, GHOST)
	lamp(dl, nil, 0.8, 14)
	servicePoint(dp, -281, -710, -275, -697, "Dispatch", U)

	-- the manager's office
	local mg = station(WB.model(m, "ManagerOffice"), "Office", 2, "Manager")
	R(mg, "Desk", -259, -707, -252.5, -704.6, U + 2.4, U + 2.55, OAK)
	R(mg, "DeskFront", -259, -707, -252.5, -706.8, U, U + 2.4, deco(PLUM_C))
	R(mg, "Monitor", -256.9, -705.2, -254.7, -705.05, U + 2.9, U + 4.2, DARKS)
	prop(mg, "CateringConferenceChair", V(-255.8, U, -703.1), V(0, 0, -1), nil, "soft")
	prop(mg, "CateringChair", V(-257.4, U, -708.7), V(0, 0, 1), nil, "soft")
	prop(mg, "CateringChair", V(-254.2, U, -708.7), V(0, 0, 1), nil, "soft")
	R(mg, "Bookcase", -264, -701, -258, -699.7, U, U + 6, WHITEP)
	for k = 0, 2 do R(mg, "Books", -263.8, -701.05, -258.2, -700.9, U + 0.8 + k * 1.8, U + 2.0 + k * 1.8, deco(({ rgb(40, 52, 92), PLUM_C, CHAMP_C })[k + 1])) end
	prop(mg, "HousePlant", V(-248.6, U, -700.9), V(0, 0, 1), nil, "soft")

	-- the staff room: lockers, the kitchenette, a table
	local sr = station(WB.model(m, "StaffRoom"), "StaffRoom", 1, "StaffRoom")
	R(sr, "Lockers", -265.5, -687.1, -254.5, -685.7, U, U + 6.4, { color = PLUM_C, finish = Build.Finish.Metal })
	for k = 1, 4 do
		local x = -265.5 + k * 2.2
		R(sr, "LockerSeam", x - 0.04, -687.15, x + 0.04, -687.1, U, U + 6.4, DARKS)
	end
	R(sr, "Counter", -249.6, -698.8, -247, -692.2, U, U + 3.0, WHITEP)
	R(sr, "CounterTop", -249.8, -698.9, -247, -692.1, U + 3.0, U + 3.15, deco(rgb(70, 70, 74), Enum.Material.Granite))
	R(sr, "Sink", -249.2, -696.6, -247.6, -695.0, U + 3.15, U + 3.18, STEEL)
	prop(sr, "CateringMicrowave", V(-248.3, U + 3.15, -693.6), V(-1, 0, 0), nil, "tiny")
	prop(sr, "CateringMiniFridge", V(-248.3, U, -690.6), V(-1, 0, 0), nil, "solid")
	WB.disc(sr, "TableTop", V(-258, 0, -692.5), 1.5, U + 2.4, U + 2.55, OAK)
	WB.disc(sr, "TableStem", V(-258, 0, -692.5), 0.2, U, U + 2.4, DARK)
	for k = 0, 3 do
		local a = k * math.pi / 2 + math.pi / 4
		local d = V(math.cos(a), 0, math.sin(a))
		prop(sr, "CateringChair", V(-258, U, -692.5) + d * 2.3, -d, nil, "soft")
	end
	local sl = R(sr, "Glow", -258.3, -692.8, -257.7, -692.2, CEIL - 0.3, CEIL - 0.1, GHOST)
	lamp(sl, nil, 0.8, 16)

	-- the archive: shelving with archive boxes (past event plans, contracts)
	local ar = station(WB.model(m, "Archive"), "Archive", 1, "Archive")
	for _, s in { { -267.3, -265.8 }, { -264.6, -263.1 } } do
		R(ar, "Shelving", s[1], -684.5, s[2], -678, U, U + 6.6, { color = rgb(120, 124, 128), finish = Build.Finish.Metal })
		for k = 0, 2 do R(ar, "Boxes", s[1] + 0.1, -684.3, s[2] - 0.1, -678.2, U + 0.6 + k * 2.0, U + 1.8 + k * 2.0, deco(rgb(214, 196, 160), Enum.Material.Cardboard)) end
	end

	-- light panels in every room
	for _, p in { { -276, -722 }, { -256, -722 }, { -276, -702 }, { -257, -705 }, { -257, -692 }, { -272, -687 }, { -257, -681 } } do
		panel(m, p[1], p[2], CEIL, 3, 1)
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Warehouse
----------------------------------------------------------------------------------------------------
-- A storage rack run along Z (x0..x1 deep, bays of `bay` from z0): uprights, beams and deck levels;
-- returns the model and the level heights (the floor first).
local function rackFrame(parent, x0, x1, z0, nb, bay, levels, top)
	local m = WB.model(parent, "Rack")
	for i = 0, nb do
		local z = z0 + i * bay
		for _, x in { x0 + 0.2, x1 - 0.2 } do R(m, "Upright", x - 0.2, z - 0.2, x + 0.2, z + 0.2, FLOOR, top, { color = rgb(40, 70, 140), finish = Build.Finish.Metal }) end
	end
	for k = 2, #levels do
		for _, x in { x0 + 0.2, x1 - 0.2 } do R(m, "Beam", x - 0.25, z0, x + 0.25, z0 + nb * bay, levels[k] - 0.6, levels[k] - 0.1, { color = rgb(232, 120, 40), finish = Build.Finish.Metal }) end
		R(m, "Deck", x0 + 0.2, z0, x1 - 0.2, z0 + nb * bay, levels[k] - 0.1, levels[k], { color = rgb(150, 154, 158), finish = { material = Enum.Material.DiamondPlate } })
	end
	return m
end

function ER.warehouse()
	local m = section("Warehouse")
	local F = FLOOR
	local CY = WH.eave - 0.6 -- under the roof

	-- the staging lanes behind each dock (each event's kit in its own marked lane) and the van bay
	local sl = WB.model(m, "Staging")
	for _, d in DOCKS do
		local lane = station(WB.model(sl, "Lane" .. d.n), "StagingLane", d.n, "Staging", { Dock = d.n, Use = d.use })
		for _, z in { d.z - 4.5, d.z + 4.5 } do paint(lane, V(WH.x0 + 1, 0, z), V(-335, 0, z), 0.3, YPAINT, F) end
		paint(lane, V(-335, 0, d.z - 4.5), V(-335, 0, d.z + 4.5), 0.3, YPAINT, F)
		local hs = R(lane, "LaneSign", -341.5 - 2.2, d.z - 0.06, -341.5 + 2.2, d.z + 0.06, 13.4, 14.8, PLUM)
		for _, f in { "N", "S" } do words(hs, FACE[f], { { "DOCK " .. d.n .. "  ·  " .. d.use, WHITE_T, 0.14, 0.86 } }, 40) end
		for _, s in { -1.8, 1.8 } do R(lane, "Hanger", -341.5 + s - 0.03, d.z - 0.03, -341.5 + s + 0.03, d.z + 0.03, 14.8, CY, DARKS) end
		-- (2026-12-17, correction L1) the kit line (white), 0.25-0.4 in from the leveller: the staged
		-- kit stands behind it
		R(lane, "KitLine", -340.75, d.z - 4.35, -340.6, d.z + 4.35, F, F + 0.03, PAINT)
	end
	-- (corrections, 2026-12-17) the staged kit stands behind each dock's leveller (x -347..-341, the
	-- plate that bridges to the truck), which stays clear for loading. Since correction L1 it starts
	-- behind the kit line, at least 0.45 in from the leveller, and keeps inside its lane's paint
	-- (x -340.55..-335.15; laid out from the pieces' measured footprints, each at least 0.1 apart).
	-- Dock 1, returns in: chair stacks, glass racks and a road case back from an event, a tent kit
	-- (the walk past the returns washer keeps 4.4 to the washer)
	prop(sl, "tentPallet", V(-338.89, F, -673.25), V(1, 0, 0), nil, "solid")
	for _, p in { { -339.63, -670.1 }, { -339.63, -668.0 }, { -337.79, -670.1 } } do prop(sl, "chairStack", V(p[1], F, p[2]), V(0, 0, 1), nil, "solid") end
	EK.crateStack(sl, V(-336.2, F, -674.3), V(1, 0, 0), 4, "glass")
	EK.crateStack(sl, V(-336.2, F, -672.25), V(1, 0, 0), 3, "glass")
	EK.roadCase(sl, V(-337.12, F, -667.98), V(0, 0, 1), "UPLIGHTS")
	-- dock 2, load-out: the morning's wedding (chairs, tables, glassware, crates; its arch and festoon
	-- lighting go by van, so they wait in the van bay)
	prop(sl, "tableCart", V(-339.35, F, -686.1), V(1, 0, 0), nil, "solid")
	EK.crateStack(sl, V(-339.5, F, -681.7), V(1, 0, 0), 4, "glass")
	prop(sl, "chairCart", V(-336.6, F, -688.2), V(1, 0, 0), nil, "solid")
	prop(sl, "chairCart", V(-336.6, F, -685.9), V(1, 0, 0), nil, "solid")
	EK.crateStack(sl, V(-336.4, F, -683.6), V(1, 0, 0), 4, "dish")
	-- dock 3, load-out: the business forum (stage decks, a dance floor, the sound and screen cases)
	prop(sl, "stageCart", V(-338.73, F, -701.08), V(1, 0, 0), nil, "solid")
	prop(sl, "danceCart", V(-336.0, F, -702.0), V(1, 0, 0), nil, "solid")
	EK.roadCase(sl, V(-339.52, F, -697.16), V(1, 0, 0), "AUDIO")
	EK.roadCase(sl, V(-336.22, F, -696.46), V(1, 0, 0), "SCREEN")
	-- the van bay: will-call orders ready by the van door (the 40th's cocktail set)
	local vb = station(WB.model(m, "VanBay"), "VanBay", 1, "VanBay")
	paint(vb, V(WH.x0 + 1, 0, -726.8), V(-335, 0, -726.8), 0.3, YPAINT, F)
	paint(vb, V(-335, 0, -726.8), V(-335, 0, -708.6), 0.3, YPAINT, F)
	paint(vb, V(WH.x0 + 1, 0, -708.6), V(-335, 0, -708.6), 0.3, YPAINT, F)
	for _, z in { -725.4, -722.8 } do prop(vb, "cocktail", V(-337.2, F, z), V(1, 0, 0), nil, "solid") end
	-- (corrections) the wedding's arch and festoon case (dock 2's lane is full behind its leveller),
	-- either side of the van door's opening (z -724..-712), clear of the van's loading path
	prop(vb, "arch", V(-343.6, F, -710.2), V(0, 0, 1), 1.1, "soft")
	EK.roadCase(vb, V(-345.0, F, -725.6), V(0, 0, 1), "FESTOON")
	prop(vb, "chairCart", V(-337.4, F, -712.4), V(1, 0, 0), nil, "solid")
	EK.crateStack(vb, V(-338.0, F, -715.2), V(1, 0, 0), 3, "glass")
	-- the will-call order shelf: posts, three decks of boxed orders, its sign
	local BLUE_R = { color = rgb(40, 70, 140), finish = Build.Finish.Metal }
	for _, p in { { -336.8, -721.2 }, { -335.6, -721.2 }, { -336.8, -717.4 }, { -335.6, -717.4 } } do R(vb, "ShelfPost", p[1], p[2], p[1] + 0.2, p[2] + 0.2, F, F + 5.4, BLUE_R) end
	for k = 0, 2 do
		local y = F + 0.3 + k * 1.7
		R(vb, "ShelfDeck", -336.8, -721.2, -335.4, -717.2, y, y + 0.1, BLUE_R)
		R(vb, "Orders", -336.6, -720.8, -335.6, -717.6, y + 0.1, y + 1.2, deco(rgb(196, 160, 116), Enum.Material.Cardboard))
	end
	board(vb, "ShelfSign", -337, -721.2, -336.9, -717.2, F + 5.4, F + 6.4, PLUM, { "W" }, "WILL-CALL ORDERS", WHITE_T, 40)

	-- returns and the wash bay: sorting tables, two rack washers, soiled linen bagged for Brightwater
	local rw = WB.model(m, "ReturnsWashBay")
	R(rw, "Epoxy", -334, -686, -314, -665, F, F + 0.02, EPOXY)
	R(rw, "Drain", -333, -673.6, -315, -673.2, F + 0.02, F + 0.04, DARKS)
	for i, x in { -330, -324, -318 } do
		local t = station(WB.model(rw, "SortingTable"), "ReturnsSort", i, "WashBay")
		R(t, "Top", x - 2, -679, x + 2, -676, F + 2.8, F + 2.95, STEEL)
		R(t, "Frame", x - 1.8, -678.8, x + 1.8, -676.2, F + 0.4, F + 0.5, STEEL)
		for _, lx in { x - 1.8, x + 1.6 } do R(t, "Legs", lx, -678.8, lx + 0.2, -676.2, F, F + 2.8, STEEL) end
		if i == 2 then EK.crateStack(t, V(x - 0.9, F + 2.95, -677.5), V(0, 0, 1), 1, "glass", false) end
		if i ~= 2 then EK.dishCrate(t, CFrame.new(x + 0.9, F + 2.95, -677.5)) end
	end
	for i, x in { -330, -323 } do
		local wsh = station(WB.model(rw, "RackWasher"), "RackWasher", i, "WashBay")
		R(wsh, "Body", x - 2, -671, x + 2, -667, F, F + 5.2, STEEL)
		R(wsh, "Hood", x - 1.6, -670.6, x + 1.6, -667.4, F + 5.2, F + 6.0, STEEL)
		R(wsh, "Panel", x - 1.2, -671.05, x + 0.4, -671, F + 3.4, F + 4.4, DARKS)
		R(wsh, "InTable", x - 3.6, -670.4, x - 2, -667.6, F + 2.8, F + 2.95, STEEL)
		local lb = R(wsh, "Label", x - 1.8, -671.06, x + 1.8, -671.03, F + 4.6, F + 5.1, deco(PLUM_C))
		words(lb, FACE.N, { { "RACK WASHER " .. i, WHITE_T, 0.1, 0.9 } }, 40)
	end
	local ln = station(WB.model(rw, "SoiledLinen"), "LinenBags", 1, "WashBay", { Collector = "Brightwater Linen" })
	R(ln, "CartBase", -319, -671, -315, -666.5, F + 0.3, F + 0.5, STEEL)
	for _, p in { { -319, -671 }, { -315.2, -671 }, { -319, -666.7 }, { -315.2, -666.7 } } do R(ln, "CartPost", p[1], p[2], p[1] + 0.2, p[2] + 0.2, F, F + 4.2, STEEL) end
	for k, p in { { -318, -669.8 }, { -316.3, -669.6 }, { -317.2, -667.8 } } do
		Build.part(ln, "LinenBag", V(1.9, 1.7, 1.9), CFrame.new(p[1], F + 1.4 + (k == 3 and 0.9 or 0), p[2]), { color = rgb(236, 234, 228), finish = { material = Enum.Material.Fabric }, shape = BALL })
	end
	board(ln, "Sign", -319.1, -671.4, -315, -671.2, F + 4.6, F + 5.8, { color = rgb(18, 116, 120) }, { "N" }, "SOILED LINEN · BRIGHTWATER PICKUP", WHITE_T, 40) -- Brightwater's teal

	-- tent care: the inspection table, tent kits, the drying loft overhead (canvases hung on rails)
	local tc = WB.model(m, "TentCare")
	local it = station(WB.model(tc, "InspectionTable"), "TentInspection", 3, "TentCare")
	R(it, "Top", -311, -680, -299, -676, F + 2.8, F + 2.95, WHITEP)
	for _, x in { -310.6, -299.6 } do R(it, "Legs", x, -679.8, x + 0.2, -676.2, F, F + 2.8, STEEL) end
	R(it, "Canvas", -311.4, -680.4, -298.6, -675.6, F + 2.95, F + 3.0, EK.Look.canvas)
	prop(tc, "tentPallet", V(-305, F, -683.6), V(0, 0, -1), nil, "solid")
	local lf = station(WB.model(tc, "DryingLoft"), "DryingLoft", 1, "TentCare")
	-- (clear of the rear door, x -300..-296)
	for _, p in { { -312, -674.5 }, { -301.6, -674.5 }, { -312, -666 }, { -301.6, -666 } } do R(lf, "Post", p[1] - 0.2, p[2] - 0.2, p[1] + 0.2, p[2] + 0.2, F, 16.4, METAL) end
	R(lf, "Beam", -312.2, -674.7, -301.4, -674.3, 16.0, 16.4, METAL)
	R(lf, "Beam", -312.2, -666.2, -301.4, -665.8, 16.0, 16.4, METAL)
	for k = 0, 4 do
		local z = -673.4 + k * 1.8
		R(lf, "Rail", -312, z - 0.08, -301.6, z + 0.08, 16.4, 16.56, STEEL)
		if k % 2 == 0 then R(lf, "HangingCanvas", -311, z - 0.05, -302.6, z + 0.05, 9.4, 16.4, EK.Look.canvas) end
	end

	-- repairs: the bench, tools, a chair being mended
	local rp = station(WB.model(m, "Repairs"), "RepairBench", 1, "Repairs")
	R(rp, "Bench", -295, -680, -286, -677.5, F + 2.8, F + 3.0, OAK)
	R(rp, "BenchFrame", -294.8, -679.8, -286.2, -677.7, F, F + 2.8, DARK)
	R(rp, "Pegboard", -295, -677.4, -286, -677.2, F + 3.6, F + 7.2, { color = rgb(196, 170, 130), finish = { material = Enum.Material.Wood } })
	prop(rp, "TradeToolbox", V(-293.4, F + 3.0, -678.6), V(0, 0, -1), nil, "tiny")
	prop(rp, "TradeDrill", V(-291.2, F + 3.0, -678.8), V(0, 0, -1), nil, "tiny")
	prop(rp, "TradeHammer", V(-289.6, F + 5.0, -677.5), V(0, 0, -1), nil, "tiny")
	prop(rp, "chiavari", V(-287.6, F + 3.0, -678.6), V(-1, 0, 0), nil, "tiny")

	-- the forklift bay by the east wall (dashed bay lines; south of the showroom door's path) and the
	-- forklift parked on charge across the bay, its back by the charger and its forks to the west
	-- (corrections, 2026-12-17: parked lengthwise, forks to the south, its forks stopped 0.4 short of
	-- the repair bench, so nobody could work at the bench's middle; now 4.8 clear in front of it)
	local fk = station(WB.model(m, "ForkliftBay"), "ForkliftBay", 1, "Warehouse")
	for k = 0, 3 do
		paint(fk, V(-297 + k * 2.8, 0, -692), V(-295.6 + k * 2.8, 0, -692), 0.25, YPAINT, F)
		paint(fk, V(-297 + k * 2.8, 0, -681), V(-295.6 + k * 2.8, 0, -681), 0.25, YPAINT, F)
		paint(fk, V(-297, 0, -692 + k * 2.8), V(-297, 0, -690.6 + k * 2.8), 0.25, YPAINT, F)
	end
	K.forklift(fk, CFrame.lookAt(V(-290.2, F, -686.8), V(-300, F, -686.8)), { colour = PLUM_C })
	R(fk, "Charger", -286.4, -690.6, -285.2, -689, F, F + 3.6, { color = rgb(60, 64, 70), finish = Build.Finish.Metal })

	-- (2026-12-17, correction L2) marked walkways, green, with white zebra bars where forklifts cross:
	-- from the showroom door along the main aisle's north side to the docks (bars across the approach
	-- to dock 3's lane and the storage aisle's mouth); from the staff door west to the wash bay, with
	-- a branch to the rear door; and a crossing of the main aisle between the two, by the wash bay
	local GREEN_WALK = { color = rgb(40, 158, 88), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
	local wk = WB.model(m, "Walkway")
	for _, s in { { -334.25, -700.2, -285.0, -698.6 }, { -286.6, -698.6, -285.0, -694.0 }, { -312.4, -672.4, -285.0, -670.8 },
		{ -298.8, -670.8, -297.2, -665.0 }, { -314.0, -698.6, -312.4, -670.8 } } do
		R(wk, "Walk", s[1], s[2], s[3], s[4], F, F + 0.02, GREEN_WALK)
	end
	for x = -333.75, -316.75, 1.0 do R(wk, "Zebra", x - 0.25, -700.0, x + 0.25, -698.8, F + 0.02, F + 0.03, PAINT) end
	for z = -698.1, -686.1, 1.0 do R(wk, "Zebra", -313.8, z - 0.25, -312.6, z + 0.25, F + 0.02, F + 0.03, PAINT) end

	-- storage: the crate rack and the tent-kit rack (aisle 13 between), chair stacks, table carts,
	-- staging and dance floors, the arches, cocktail tables
	local sto = WB.model(m, "Storage")
	-- (2026-12-17, correction L3, approved 2026-12-18) the shelf levels every 5.0 (they were every 6.0):
	-- the tallest items keep 0.6 under the beam above, the top beam is 9.0 under the lights (it was
	-- 6.1), and every item moved down with its level; the uprights 0.3 over the top items
	local LV = { F, 5.8, 10.8, 15.8 }
	-- (clearance correction, 2026-12-17, approved) the crate rack's south end stood 2.4 into dock 3's
	-- lane (WAREHOUSE_STANDARD.md, section 5). Its bays went from 7 to 6.2 (the two items in each bay
	-- 1.3 either side of its centre: 0.6 or more between them and to the uprights) and it moved 1
	-- north: every item kept, its south end 0.7 clear of door 3's opening, 3.8 clear floor at its
	-- north end for a forklift turning into the last places (3.2 asked)
	local CR_Z0, CR_BAY, CR_ITEM = -723, 6.2, 1.3
	local cr = station(rackFrame(sto, -334, -330, CR_Z0, 3, CR_BAY, LV, 19.9), "CrateRack", 1, "Storage")
	local CASES = { "FESTOON", "UPLIGHTS", "CHANDELIERS", "PIN SPOTS", "AUDIO", "DRAPES", "CABLES", "CANDELABRA" }
	local ci = 0
	for b = 0, 2 do
		local zc = CR_Z0 + b * CR_BAY + CR_BAY / 2
		for li, y in LV do
			local kind = (b + li) % 3
			if kind == 0 then
				ci += 1
				EK.roadCase(cr, V(-332, y, zc - CR_ITEM), V(1, 0, 0), CASES[(ci - 1) % #CASES + 1])
				EK.roadCase(cr, V(-332, y, zc + CR_ITEM), V(1, 0, 0), CASES[ci % #CASES + 1])
			elseif kind == 1 then
				EK.crateStack(cr, V(-332, y, zc - CR_ITEM), V(1, 0, 0), 3, "glass", false)
				EK.crateStack(cr, V(-332, y, zc + CR_ITEM), V(1, 0, 0), 3, "glass", false)
			else
				EK.crateStack(cr, V(-332, y, zc - CR_ITEM), V(1, 0, 0), 3, "dish", false)
				if li == 1 then
					H.prop(cr, "CateringChandelier", V(-332, y, zc + CR_ITEM), V(1, 0, 0), 0.9, "tiny")
				else
					EK.crateStack(cr, V(-332, y, zc + CR_ITEM), V(1, 0, 0), 3, "dish", false)
				end
			end
		end
	end
	local tk = station(rackFrame(sto, -317, -313, -722, 3, 7, LV, 19.9), "TentKitRack", 1, "Storage")
	for b = 0, 2 do
		local zc = -722 + b * 7 + 3.5
		for _, y in LV do
			for _, dz in { -1.68, 1.68 } do prop(tk, "tentPallet", V(-315, y, zc + dz), V(1, 0, 0), 0.8, "solid") end
		end
	end
	local cs = station(WB.model(sto, "ChairStacks"), "ChairStorage", 1, "Storage")
	for i = 0, 4 do
		for j = 0, 2 do prop(cs, "chairStack", V(-309.2 + i * 2.6, F, -719.2 + j * 3.2), V(0, 0, 1), nil, "solid") end
	end
	prop(cs, "chairCart", V(-309.4, F, -709.6), V(0, 0, 1), nil, "solid")
	prop(cs, "chairCart", V(-306.2, F, -709.6), V(0, 0, 1), nil, "solid")
	local tcs = station(WB.model(sto, "TableCarts"), "TableStorage", 1, "Storage")
	for _, x in { -294, -291, -288 } do prop(tcs, "tableCart", V(x, F, -716.5), V(1, 0, 0), nil, "solid") end
	-- a round-table cart: four 6-foot tops on edge
	R(tcs, "RoundCart", -294.2, -724, -287.8, -722, F + 0.3, F + 0.6, STEEL)
	for k = 0, 3 do
		Build.part(tcs, "RoundTop", V(0.18, 6, 6), CFrame.new(-293.4 + k * 1.6, F + 3.6, -723), { color = rgb(196, 170, 130), finish = { material = Enum.Material.Wood }, shape = CYL })
	end
	local dfs = station(WB.model(sto, "StagingDanceFloor"), "DanceFloorStorage", 1, "Storage")
	prop(dfs, "danceCart", V(-294.4, F, -704), V(0, 0, 1), nil, "solid")
	prop(dfs, "danceCart", V(-291.4, F, -704), V(0, 0, 1), nil, "solid")
	prop(dfs, "stageCart", V(-287.8, F, -704), V(-1, 0, 0), 0.85, "solid")
	local arc = station(WB.model(sto, "Arches"), "ArchStorage", 1, "Storage")
	prop(arc, "arch", V(-307, F, -725.8), V(0, 0, 1), 1.0, "solid")
	prop(arc, "arch", V(-299, F, -725.8), V(0, 0, 1), 1.0, "solid")
	local ctb = station(WB.model(sto, "CocktailTables"), "CocktailStorage", 1, "Storage")
	for k = 0, 3 do prop(ctb, "cocktail", V(-309.6 + k * 2.6, F, -706.2), V(0, 0, 1), nil, "solid") end

	-- high-bay lights
	for _, p in { { -330, -715 }, { -300, -715 }, { -330, -680 }, { -300, -680 } } do
		local fx = R(m, "HighBay", p[1] - 1.2, p[2] - 0.5, p[1] + 1.2, p[2] + 0.5, CY - 0.5, CY, { color = rgb(214, 216, 220), finish = Build.Finish.Metal })
		R(m, "HighBayLens", p[1] - 1.1, p[2] - 0.4, p[1] + 1.1, p[2] + 0.4, CY - 0.58, CY - 0.5, NEON)
		-- (the finishing pass: brighter where the crews work, the same four lights) a wide beam that
		-- reaches the floor 24 below: the racks, returns, washing and staging all lit
		local hb = lamp(fx, Enum.NormalId.Bottom, 2.2, 60)
		if hb and hb:IsA("SpotLight") then hb.Angle = 120 end
	end
	return m
end

local SECTIONS = {
	Site = ER.site,
	Shell = ER.shell,
	Docks = ER.docks,
	Showroom = ER.showroom,
	Studio = ER.studio,
	Warehouse = ER.warehouse,
}

-- YARD_SHIFT in the place, without rebuilding the site: the tent yard's south fence (its two runs, their posts and
-- the corner posts) moves `shift` north; the side fences' panels end at it; the path's paving widens to meet it; the
-- lawn ends at it; the two tent pallets move to PALLET_Z. Nothing else moves or comes out. A second run does nothing.
function ER.yardPath(shift)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	shift = shift or YARD_SHIFT
	if shift <= 0 then return "[EventRental] YARD_SHIFT is 0: nothing to do" end
	local OLD, NEW = -730, -730 - shift
	local PZ = -735.0 -- PALLET_Z once YARD_SHIFT is set
	local site = root():FindFirstChild("Site")
	local ty = site and site:FindFirstChild("TentYard")
	local pv = site and site:FindFirstChild("Paving")
	local lw = site and site:FindFirstChild("Lawns")
	assert(ty and pv and lw, "Lakeside's Site has no TentYard, Paving or Lawns")
	local function zs(p) return p.Position.Z - p.Size.Z / 2, p.Position.Z + p.Size.Z / 2 end
	local function setZ(p, z0, z1)
		p.Size = Vector3.new(p.Size.X, p.Size.Y, z1 - z0)
		p.CFrame = CFrame.new(p.Position.X, p.Position.Y, (z0 + z1) / 2)
	end
	local near = function(a, b) return math.abs(a - b) < 0.05 end
	for _, p in ty:GetChildren() do
		if p:IsA("BasePart") and p.Name == "FencePost" and near(p.Position.Z, NEW) then
			return "[EventRental] the tent yard's fence is already at z " .. NEW .. ": nothing done"
		end
	end
	local moved, ends, path, lawn, pallets = 0, 0, 0, 0, 0
	for _, p in ty:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "FencePanel" or p.Name == "FencePost") then
			local z0, z1 = zs(p)
			if near(p.Position.Z, OLD) and p.Size.Z < 0.5 then
				p.CFrame = p.CFrame + Vector3.new(0, 0, -shift)
				moved += 1
			elseif p.Name == "FencePanel" and near(z1, OLD) and p.Size.Z > 1 then
				setZ(p, z0, NEW)
				ends += 1
			end
		elseif p:IsA("Model") and p.Name == "EventTentPallet" then
			local cf = p:GetBoundingBox()
			p:PivotTo(p:GetPivot() + Vector3.new(0, 0, PZ - cf.Position.Z))
			pallets += 1
		end
	end
	for _, p in pv:GetChildren() do
		if p:IsA("BasePart") and p.Name == "YardPath" then
			local z0, z1 = zs(p)
			if near(z0, OLD) then setZ(p, NEW, z1) path += 1 end
		end
	end
	for _, p in lw:GetChildren() do
		if p:IsA("BasePart") and p.Name == "Lawn" then
			local z0, z1 = zs(p)
			if near(z1, OLD) and near(p.Position.X - p.Size.X / 2, WH.x0) then setZ(p, z0, NEW) lawn += 1 end
		end
	end
	return string.format("[EventRental] the tent yard's south fence: %d parts moved %.1f north; %d side panels end at z %.1f; the path's paving %d widened to %.1f; the lawn %d ends at the fence; %d tent pallets at z %.1f",
		moved, shift, ends, NEW, path, WH.z0 - NEW, lawn, pallets, PZ)
end

function ER.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local f = SECTIONS[name]
	assert(f, "unknown section " .. tostring(name))
	LIGHTS = 0
	local m = f()
	m:SetAttribute("Lights", LIGHTS)
	return m, WB.finish(m)
end

ER.PLOT, ER.WH, ER.FB, ER.WELL, ER.DOCKS, ER.CANOPY = PLOT, WH, FB, WELL, DOCKS, CANOPY
return ER
