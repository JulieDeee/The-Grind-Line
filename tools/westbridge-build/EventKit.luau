--!nocheck
-- (Milestone 12.3f) The event equipment kit: the stock Lakeside Event Rentals hires out, built once
-- and reused for weddings, corporate events, community gatherings, private parties and galas in
-- every town (approved 2026-12-17: "Save the event equipment as reusable assets"). Grind Line Test
-- ONLY: it lives in ServerStorage.WestbridgeKit beside WB and runs inside the kit clone (README.md).
--
-- Generated pieces (Studio's mesh generation, 2026-12-17), stored once in ServerStorage.GrindLineAssets
-- so every copy shares one mesh; each model's front (-Z of its pivot) is the side shown in the
-- line-up, and EK.prop turns it to face `facing`:
--   EventChiavari        a gold chiavari chair with an ivory cushion (1.3 x 3.1 x 1.5)
--   EventChairStack      stacked banquet chairs, steel frames and plum seats (1.7 x 4.2 x 2.0)
--   EventChairCart       a chair dolly loaded with two stacks of chiavari chairs (2.1 x 6.2 x 2.9)
--   EventTableCart       folded banquet tables on a table cart (6.4 x 3.0 x 2.4)
--   EventCocktailTable   a high cocktail table in a white spandex cover (2.4 x 3.3 x 2.4)
--   EventArch            the white ceremony arch: roses, ivory chiffon, eucalyptus (7.0 x 6.0 x 1.8)
--   EventTentPallet      tent canvas rolls and frame poles strapped on a pallet (4.0 x 2.0 x 3.2)
--   EventDanceFloorCart  portable dance floor panels on a dolly (2.5 x 3.2 x 1.6)
--   EventStageCart       stage decks on a deck cart (4.4 x 3.1 x 3.6)
--   EventRoadCase        a black road case on castors, aluminium edges (3.1 x 3.0 x 2.0)
--   EventGlassRack       a glassware rack crate of upturned glasses (1.7 x 1.05 x 1.7)
-- Built from parts (sized here, any size): dressed round and banquet tables, stages, dance floors,
-- festoon lights, uplights, frame tents (the modular tent structures), the lectern, the projection
-- screen, tableware crates and crate stacks, and the whole dressed setups (EK.weddingTable,
-- EK.conferenceRow, EK.cocktailGroup) for venues to come. The tableware itself is Hospitality's
-- approved place setting. Linen stays Brightwater's: the cloths here are their colours.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local H = require(script.Parent.Hospitality)

local EK = {}
local V, rgb = WB.V, WB.rgb
local CYL, BALL = Enum.PartType.Cylinder, Enum.PartType.Ball

EK.ASSET = {
	chiavari = "EventChiavari",
	chairStack = "EventChairStack",
	chairCart = "EventChairCart",
	tableCart = "EventTableCart",
	cocktail = "EventCocktailTable",
	arch = "EventArch",
	tentPallet = "EventTentPallet",
	danceCart = "EventDanceFloorCart",
	stageCart = "EventStageCart",
	roadCase = "EventRoadCase",
	glassRack = "EventGlassRack",
}

-- the kit's lettering (Lakeside's face: Josefin Sans)
EK.FONT = Font.new(Font.fromEnum(Enum.Font.JosefinSans).Family, Enum.FontWeight.SemiBold)
EK.FONT_BOLD = Font.new(Font.fromEnum(Enum.Font.JosefinSans).Family, Enum.FontWeight.Bold)

local function look(c, mat, extra)
	local t = { color = c, finish = { material = mat or Enum.Material.SmoothPlastic } }
	for k, v in extra or {} do t[k] = v end
	return t
end
local SMALL = { collide = false, shadow = false }
EK.Look = {
	-- (the Fabric material greys light colours at this scale: light textiles are smooth)
	linen = look(rgb(250, 248, 242)), -- ivory cloth
	top = look(rgb(252, 251, 248)),
	steel = look(rgb(196, 200, 204), Enum.Material.Metal),
	frame = look(rgb(150, 154, 158), Enum.Material.Metal),
	black = look(rgb(30, 30, 32), Enum.Material.Fabric), -- stage skirting
	carpet = look(rgb(40, 40, 44), Enum.Material.Fabric),
	gloss = look(rgb(246, 246, 244), Enum.Material.SmoothPlastic, { reflectance = 0.12 }), -- dance floor panels
	trim = look(rgb(200, 204, 208), Enum.Material.Metal),
	bulb = look(rgb(255, 222, 160), Enum.Material.Neon, SMALL),
	cable = look(rgb(24, 24, 26), Enum.Material.SmoothPlastic, SMALL),
	canvas = look(rgb(246, 245, 240), Enum.Material.SmoothPlastic), -- tent fabric
	crate = look(rgb(84, 88, 94), Enum.Material.Plastic),
	crateLid = look(rgb(60, 64, 70), Enum.Material.Plastic),
	oak = look(rgb(200, 164, 116), Enum.Material.Wood),
	dark = look(rgb(28, 28, 30), Enum.Material.Metal, SMALL),
	paper = look(rgb(250, 250, 247), Enum.Material.SmoothPlastic, SMALL),
}
local LK = EK.Look

-- A piece from GrindLineAssets, its base centred at `at`, its front facing `facing` (Hospitality.prop:
-- mode "solid", "soft" (walk-through) or "tiny" (walk-through, no shadow); `fit` scales it so its
-- widest side is that many studs).
function EK.prop(parent, kind, at, facing, scale, mode, fit)
	return H.prop(parent, EK.ASSET[kind] or kind, at, facing, scale, mode, fit)
end

-- The face of `part` that looks most nearly along `dir` (for lettering on a generated piece).
function EK.faceToward(part, dir)
	local best, bestDot = Enum.NormalId.Front, -2
	for _, n in Enum.NormalId:GetEnumItems() do
		local d = part.CFrame:VectorToWorldSpace(Vector3.FromNormalId(n)):Dot(dir.Unit)
		if d > bestDot then best, bestDot = n, d end
	end
	return best
end

-- One line of lettering on a part's face (rows: { text, colour, top, bottom } as fractions).
function EK.words(part, face, rows, pps, font)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pps or 40
	gui.LightInfluence = 0.6
	gui.Parent = part
	for _, r in rows do
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		local x0, x1 = r.x0 or 0.06, r.x1 or 0.94
		l.Position = UDim2.fromScale(x0, r[3])
		l.Size = UDim2.fromScale(x1 - x0, r[4] - r[3])
		l.FontFace = r.font or font or EK.FONT
		l.TextScaled = true
		l.TextWrapped = true
		l.Text = r[1]
		l.TextColor3 = r[2]
		l.TextXAlignment = r.align or Enum.TextXAlignment.Center
		l.Parent = gui
	end
	return gui
end

-- A label on the front of a generated piece (a road case's contents, say).
function EK.label(model, dir, text, colour)
	local p = model and model:FindFirstChildWhichIsA("BasePart", true)
	if not p then return nil end
	return EK.words(p, EK.faceToward(p, dir), { { text, colour or rgb(240, 240, 236), 0.38, 0.62 } }, 30)
end

----------------------------------------------------------------------------------------------------
-- Tables and seating
----------------------------------------------------------------------------------------------------
-- A round banquet table dressed to the floor (the cloth and the top) at `at` on a floor at y.
-- Returns the model and the table top's height.
function EK.roundTable(parent, at, y, r, cloth, top)
	local m = WB.model(parent, "RoundTable")
	WB.disc(m, "Cloth", at, r - 0.05, y, y + 2.4, cloth or LK.linen)
	WB.disc(m, "Top", at, r, y + 2.4, y + 2.5, top or LK.top)
	return m, y + 2.5
end

-- A rectangular banquet table, its length along the frame's X; cf is the floor point under its
-- middle. opts.cloth dresses it to the floor (with opts.runner down the middle); without, a bare
-- white top on folding leg frames.
function EK.banquetTable(parent, cf, len, wid, opts)
	opts = opts or {}
	local m = WB.model(parent, "BanquetTable")
	local hl, hw = len / 2, wid / 2
	if opts.cloth then
		Build.box(m, "Cloth", cf, V(-hl + 0.05, 0, -hw + 0.05), V(hl - 0.05, 2.4, hw - 0.05), opts.cloth)
		Build.box(m, "Top", cf, V(-hl, 2.4, -hw), V(hl, 2.5, hw), opts.top or LK.top)
		if opts.runner then Build.box(m, "Runner", cf, V(-hl - 0.02, 2.5, -0.45), V(hl + 0.02, 2.53, 0.45), opts.runner) end
	else
		Build.box(m, "Top", cf, V(-hl, 2.35, -hw), V(hl, 2.5, hw), LK.top)
		for _, s in { -1, 1 } do
			Build.box(m, "Legs", cf, V(s * (hl - 0.6) - 0.08, 0, -hw + 0.3), V(s * (hl - 0.6) + 0.08, 2.35, hw - 0.3), LK.frame)
		end
	end
	return m, cf.Position.Y + 2.5
end

-- n chairs (an asset) round a centre at radius r, facing in; the first at angle a0 (radians).
function EK.chairRing(parent, kind, at, y, r, n, a0, mode)
	local out = {}
	for k = 0, n - 1 do
		local a = (a0 or 0) + k * 2 * math.pi / n
		local d = V(math.cos(a), 0, math.sin(a))
		table.insert(out, EK.prop(parent, kind, V(at.X, y, at.Z) + d * r, -d, nil, mode or "soft"))
	end
	return out
end

-- The dressed wedding table (the showroom's, for every venue): a round table for `n` (6 by default)
-- in ivory, gold chiavari chairs, Hospitality's place setting at every seat, a low floral
-- centrepiece. opts: r (3.0), n, cloth, napkin (a colour), dish (a plated course).
function EK.weddingTable(parent, at, y, opts)
	opts = opts or {}
	local r, n = opts.r or 3.0, opts.n or 6
	local m = WB.model(parent, "WeddingTable")
	local _, top = EK.roundTable(m, at, y, r, opts.cloth, opts.top)
	EK.chairRing(m, "chiavari", at, y, r + 0.95, n, opts.a0 or 0)
	for k = 0, n - 1 do
		local a = (opts.a0 or 0) + k * 2 * math.pi / n
		local d = V(math.cos(a), 0, math.sin(a))
		H.placeSetting(m, V(at.X, 0, at.Z) + d * (r - 0.75), top, -d, { napkin = opts.napkin, dish = opts.dish })
	end
	H.prop(m, "CateringCenterpiece", V(at.X, top, at.Z), V(0, 0, 1), 0.5, "tiny")
	return m, top
end

-- A row of n chairs (an asset) from a to b (y from a), all facing `facing`.
function EK.chairRow(parent, kind, a, b, n, facing, mode)
	local out = {}
	for k = 0, n - 1 do
		local t = if n == 1 then 0.5 else k / (n - 1)
		table.insert(out, EK.prop(parent, kind, a:Lerp(b, t), facing, nil, mode or "soft"))
	end
	return out
end

-- A conference table for a classroom layout: a dressed banquet table (opts.cloth) along a..b (its
-- length), n conference chairs behind it facing `facing`, and a notepad and a water glass at
-- each seat.
function EK.conferenceRow(parent, a, b, y, n, facing, opts)
	opts = opts or {}
	local m = WB.model(parent, "ConferenceRow")
	local mid = (a + b) / 2
	local along = V(b.X - a.X, 0, b.Z - a.Z)
	local len = along.Magnitude
	local u = along.Unit
	local cf = CFrame.fromMatrix(V(mid.X, y, mid.Z), u, V(0, 1, 0), u:Cross(V(0, 1, 0)))
	local _, top = EK.banquetTable(m, cf, len, opts.width or 2.4, { cloth = opts.cloth or LK.linen, runner = opts.runner })
	local back = -facing.Unit
	for k = 0, n - 1 do
		local t = (k + 0.5) / n
		local p = a:Lerp(b, t)
		EK.prop(m, opts.chair or "CateringConferenceChair", V(p.X, y, p.Z) + back * ((opts.width or 2.4) / 2 + 0.9), facing, nil, "soft")
		local seat = V(p.X, top, p.Z) + back * ((opts.width or 2.4) / 2 - 0.55)
		Build.part(m, "Notepad", V(0.62, 0.04, 0.82), CFrame.lookAt(seat + V(0, 0.02, 0), seat + V(0, 0.02, 0) + facing), LK.paper)
		H.prop(m, "TablewareGoblet", seat + u * 0.7 + facing.Unit * 0.25, facing, nil, "tiny")
	end
	return m
end

-- A group of high cocktail tables (spandex-covered), each with two champagne flutes.
function EK.cocktailGroup(parent, points, y)
	local m = WB.model(parent, "CocktailTables")
	for i, p in points do
		local t = EK.prop(m, "cocktail", V(p.X, y, p.Z), V(0, 0, 1), nil, "solid")
		if t then
			local _, size = t:GetBoundingBox()
			local top = y + size.Y
			for _, d in { V(0.35, 0, 0.2), V(-0.3, 0, -0.25) } do
				H.prop(m, "TablewareFlute", V(p.X, top, p.Z) + d * (i % 2 == 0 and -1 or 1), V(0, 0, 1), nil, "tiny")
			end
		end
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Stages, floors and lighting
----------------------------------------------------------------------------------------------------
-- A stage of portable decks: x0..x1, z0..z1, from y up h, a carpeted top on a black skirt;
-- opts.steps = "N", "S", "E" or "W" puts a step unit on that side, centred.
function EK.stage(parent, x0, z0, x1, z1, y, h, opts)
	opts = opts or {}
	local m = WB.model(parent, "Stage")
	WB.rect(m, "Skirt", x0, z0, x1, z1, y, y + h - 0.15, LK.black)
	WB.rect(m, "Deck", x0 - 0.05, z0 - 0.05, x1 + 0.05, z1 + 0.05, y + h - 0.15, y + h, LK.carpet)
	local s = opts.steps
	if s then
		local cx, cz, hh = (x0 + x1) / 2, (z0 + z1) / 2, h / 2
		if s == "W" then
			WB.rect(m, "Step", x0 - 1.2, cz - 1.5, x0, cz + 1.5, y, y + hh, LK.carpet)
		elseif s == "E" then
			WB.rect(m, "Step", x1, cz - 1.5, x1 + 1.2, cz + 1.5, y, y + hh, LK.carpet)
		elseif s == "N" then
			WB.rect(m, "Step", cx - 1.5, z0 - 1.2, cx + 1.5, z0, y, y + hh, LK.carpet)
		else
			WB.rect(m, "Step", cx - 1.5, z1, cx + 1.5, z1 + 1.2, y, y + hh, LK.carpet)
		end
	end
	return m
end

-- A portable dance floor: square panels (opts.panel, 3 studs) in white gloss (opts.look: another
-- finish, parquet say) inside bevelled aluminium edges, the panel seams marked.
function EK.danceFloor(parent, x0, z0, x1, z1, y, opts)
	opts = opts or {}
	local m = WB.model(parent, "DanceFloor")
	WB.rect(m, "Panels", x0 + 0.3, z0 + 0.3, x1 - 0.3, z1 - 0.3, y, y + 0.15, opts.look or LK.gloss)
	WB.rect(m, "Edge", x0, z0, x1, z0 + 0.3, y, y + 0.1, LK.trim)
	WB.rect(m, "Edge", x0, z1 - 0.3, x1, z1, y, y + 0.1, LK.trim)
	WB.rect(m, "Edge", x0, z0 + 0.3, x0 + 0.3, z1 - 0.3, y, y + 0.1, LK.trim)
	WB.rect(m, "Edge", x1 - 0.3, z0 + 0.3, x1, z1 - 0.3, y, y + 0.1, LK.trim)
	local seam = look(rgb(214, 214, 212), Enum.Material.SmoothPlastic, SMALL)
	local p = opts.panel or 3
	for x = x0 + 0.3 + p, x1 - 0.8, p do WB.rect(m, "Seam", x - 0.03, z0 + 0.3, x + 0.03, z1 - 0.3, y + 0.15, y + 0.16, seam) end
	for z = z0 + 0.3 + p, z1 - 0.8, p do WB.rect(m, "Seam", x0 + 0.3, z - 0.03, x1 - 0.3, z + 0.03, y + 0.15, y + 0.16, seam) end
	return m
end

-- Festoon lights: warm globe bulbs on a black cable from a to b, sagging `sag` in the middle. The
-- bulbs glow (Neon): no light objects, so they cost nothing from a building's light budget.
function EK.stringLights(parent, a, b, n, sag)
	local m = WB.model(parent, "StringLights")
	local function at(t) return a:Lerp(b, t) - V(0, sag * 4 * t * (1 - t), 0) end
	for k = 0, 3 do
		local p, q = at(k / 4), at((k + 1) / 4)
		Build.part(m, "Cable", V(0.06, 0.06, (q - p).Magnitude), CFrame.lookAt((p + q) / 2, q), LK.cable)
	end
	for k = 1, n do
		local p = at((k - 0.5) / n)
		Build.part(m, "Bulb", V(0.34, 0.34, 0.34), CFrame.new(p - V(0, 0.26, 0)), { color = LK.bulb.color, finish = LK.bulb.finish, collide = false, shadow = false, shape = BALL })
	end
	return m
end

-- An LED uplight on the floor: a dark can with a glowing lens in `colour`.
function EK.uplight(parent, at, colour)
	local m = WB.model(parent, "Uplight")
	local up = CFrame.Angles(0, 0, math.pi / 2)
	Build.part(m, "Can", V(0.5, 0.7, 0.7), CFrame.new(at + V(0, 0.25, 0)) * up, { color = rgb(26, 26, 28), finish = { material = Enum.Material.Metal }, shape = CYL, collide = false })
	Build.part(m, "Lens", V(0.04, 0.56, 0.56), CFrame.new(at + V(0, 0.52, 0)) * up, { color = colour, finish = { material = Enum.Material.Neon }, shape = CYL, collide = false, shadow = false })
	return m
end

----------------------------------------------------------------------------------------------------
-- Tents
----------------------------------------------------------------------------------------------------
-- A modular frame tent (the stock comes in bays, opts.bay = 10): aluminium legs at the corners and
-- every bay along the sides, eave rails, a white pitched roof along the longer side with gable ends,
-- a valance round the eaves; opts.walls = sides ("N", "S", "E", "W") with white sidewalls. y = the
-- ground under it.
function EK.frameTent(parent, x0, z0, x1, z1, y, eave, peak, opts)
	opts = opts or {}
	local m = WB.model(parent, "FrameTent")
	local bay = opts.bay or 10
	local up = CFrame.Angles(0, 0, math.pi / 2)
	local function leg(x, z)
		Build.part(m, "Leg", V(eave, 0.35, 0.35), CFrame.new(x, y + eave / 2, z) * up, { color = LK.trim.color, finish = LK.trim.finish, shape = CYL })
	end
	local nx = math.max(1, math.floor((x1 - x0) / bay + 0.5))
	local nz = math.max(1, math.floor((z1 - z0) / bay + 0.5))
	for i = 0, nx do
		local x = x0 + (x1 - x0) * i / nx
		leg(x, z0)
		leg(x, z1)
	end
	for j = 1, nz - 1 do
		local z = z0 + (z1 - z0) * j / nz
		leg(x0, z)
		leg(x1, z)
	end
	local ey = y + eave
	WB.rect(m, "Rail", x0, z0 - 0.15, x1, z0 + 0.15, ey - 0.3, ey, LK.trim)
	WB.rect(m, "Rail", x0, z1 - 0.15, x1, z1 + 0.15, ey - 0.3, ey, LK.trim)
	WB.rect(m, "Rail", x0 - 0.15, z0, x0 + 0.15, z1, ey - 0.3, ey, LK.trim)
	WB.rect(m, "Rail", x1 - 0.15, z0, x1 + 0.15, z1, ey - 0.3, ey, LK.trim)
	-- the roof: two slopes from the eaves (0.3 out) to the ridge, and the gable triangles
	local th = 0.15
	local function slope(p0, p1, w)
		local c = (p0 + p1) / 2
		return Build.part(m, "Roof", V(w, th, (p1 - p0).Magnitude), CFrame.lookAt(c, p1) * CFrame.new(0, -th / 2, 0), LK.canvas)
	end
	local py = y + peak
	if (x1 - x0) >= (z1 - z0) then
		local xm, zm = (x0 + x1) / 2, (z0 + z1) / 2
		slope(V(xm, ey, z0 - 0.3), V(xm, py, zm), x1 - x0 + 0.6)
		slope(V(xm, ey, z1 + 0.3), V(xm, py, zm), x1 - x0 + 0.6)
		WB.triangle(m, "Gable", V(x0 - 0.3, ey, z0 - 0.3), V(x0 - 0.3, ey, z1 + 0.3), V(x0 - 0.3, py, zm), 0.1, LK.canvas)
		WB.triangle(m, "Gable", V(x1 + 0.3, ey, z0 - 0.3), V(x1 + 0.3, ey, z1 + 0.3), V(x1 + 0.3, py, zm), 0.1, LK.canvas)
	else
		local xm, zm = (x0 + x1) / 2, (z0 + z1) / 2
		slope(V(x0 - 0.3, ey, zm), V(xm, py, zm), z1 - z0 + 0.6)
		slope(V(x1 + 0.3, ey, zm), V(xm, py, zm), z1 - z0 + 0.6)
		WB.triangle(m, "Gable", V(x0 - 0.3, ey, z0 - 0.3), V(x1 + 0.3, ey, z0 - 0.3), V(xm, py, z0 - 0.3), 0.1, LK.canvas)
		WB.triangle(m, "Gable", V(x0 - 0.3, ey, z1 + 0.3), V(x1 + 0.3, ey, z1 + 0.3), V(xm, py, z1 + 0.3), 0.1, LK.canvas)
	end
	-- the valance round the eaves
	local VAL = look(LK.canvas.color, LK.canvas.finish.material, { collide = false })
	WB.rect(m, "Valance", x0 - 0.35, z0 - 0.35, x1 + 0.35, z0 - 0.25, ey - 0.9, ey, VAL)
	WB.rect(m, "Valance", x0 - 0.35, z1 + 0.25, x1 + 0.35, z1 + 0.35, ey - 0.9, ey, VAL)
	WB.rect(m, "Valance", x0 - 0.35, z0 - 0.25, x0 - 0.25, z1 + 0.25, ey - 0.9, ey, VAL)
	WB.rect(m, "Valance", x1 + 0.25, z0 - 0.25, x1 + 0.35, z1 + 0.25, ey - 0.9, ey, VAL)
	for _, s in opts.walls or {} do
		if s == "N" then WB.rect(m, "Sidewall", x0, z0 - 0.2, x1, z0 - 0.1, y, ey - 0.9, LK.canvas)
		elseif s == "S" then WB.rect(m, "Sidewall", x0, z1 + 0.1, x1, z1 + 0.2, y, ey - 0.9, LK.canvas)
		elseif s == "W" then WB.rect(m, "Sidewall", x0 - 0.2, z0, x0 - 0.1, z1, y, ey - 0.9, LK.canvas)
		else WB.rect(m, "Sidewall", x1 + 0.1, z0, x1 + 0.2, z1, y, ey - 0.9, LK.canvas) end
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Speaking and presenting
----------------------------------------------------------------------------------------------------
-- A conference lectern in light oak: a sloped reading top, a front panel (returned, for a logo) and
-- a gooseneck microphone; `facing` is where the speaker looks.
function EK.lectern(parent, at, facing, opts)
	opts = opts or {}
	local m = WB.model(parent, "Lectern")
	local cf = CFrame.lookAt(at, at + facing)
	local wood = opts.look or LK.oak
	Build.box(m, "Body", cf, V(-1.0, 0, -0.65), V(1.0, 3.55, 0.65), wood)
	Build.part(m, "Top", V(2.2, 0.14, 1.75), cf * CFrame.new(0, 3.68, 0.05) * CFrame.Angles(math.rad(14), 0, 0), wood)
	local front = Build.box(m, "Front", cf, V(-0.75, 1.6, -0.72), V(0.75, 3.1, -0.65), opts.panel or look(rgb(94, 43, 92)))
	local p0, p1 = (cf * CFrame.new(0.55, 3.8, -0.55)).Position, (cf * CFrame.new(0.55, 4.55, 0.05)).Position
	Build.part(m, "Mic", V(0.06, 0.06, (p1 - p0).Magnitude), CFrame.lookAt((p0 + p1) / 2, p1), LK.dark)
	return m, front
end

-- A projection screen on a black frame, w by h, its bottom at y0, facing `facing`; returns the model
-- and the screen surface (its Front face shows: put a slide on it with EK.words).
function EK.screen(parent, at, facing, w, h, y0)
	local m = WB.model(parent, "Screen")
	local cf = CFrame.lookAt(at, at + facing)
	Build.box(m, "Frame", cf, V(-w / 2 - 0.2, y0 - 0.2, 0), V(w / 2 + 0.2, y0 + h + 0.2, 0.15), LK.black)
	local s = Build.box(m, "Surface", cf, V(-w / 2, y0, -0.03), V(w / 2, y0 + h, 0.01), look(rgb(248, 248, 246), Enum.Material.SmoothPlastic, { collide = false }))
	return m, s
end

----------------------------------------------------------------------------------------------------
-- Tableware and glassware crates, cases
----------------------------------------------------------------------------------------------------
-- A protective tableware crate: a closed grey crate with its lid, cf at its base centre.
function EK.dishCrate(parent, cf)
	local b = Build.box(parent, "DishCrate", cf, V(-0.85, 0, -0.85), V(0.85, 1.1, 0.85), LK.crate)
	Build.box(parent, "Lid", cf, V(-0.9, 1.1, -0.9), V(0.9, 1.25, 0.9), LK.crateLid)
	return b
end

-- A stack of n crates on a crate dolly (dolly = false: on the floor or a shelf): kind "glass"
-- (glassware racks, the generated piece) or "dish" (tableware crates). Returns the model and the
-- stack's top.
function EK.crateStack(parent, at, facing, n, kind, dolly)
	local m = WB.model(parent, kind == "glass" and "GlassRacks" or "DishCrates")
	local y = at.Y
	local cf = CFrame.lookAt(at, at + facing)
	if dolly ~= false then
		Build.box(m, "Dolly", cf, V(-0.95, 0.15, -0.95), V(0.95, 0.4, 0.95), LK.frame)
		Build.box(m, "Castors", cf, V(-0.8, 0, -0.8), V(0.8, 0.15, 0.8), look(rgb(30, 30, 32), Enum.Material.Rubber, { collide = false }))
		y += 0.4
	end
	for _ = 1, n do
		if kind == "glass" then
			EK.prop(m, "glassRack", V(at.X, y, at.Z), facing, nil, "solid")
			y += 1.05
		else
			EK.dishCrate(m, CFrame.lookAt(V(at.X, y, at.Z), V(at.X, y, at.Z) + facing))
			y += 1.25
		end
	end
	return m, y
end

-- A road case (transport case on castors) with a contents label on its front.
function EK.roadCase(parent, at, facing, text, mode)
	local c = EK.prop(parent, "roadCase", at, facing, nil, mode or "solid")
	if c and text then EK.label(c, facing, text) end
	return c
end

return EK
