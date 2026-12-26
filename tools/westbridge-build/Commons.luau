--!nocheck
-- (Milestone 12.3a) Westbridge Commons: Commons Lake, the lake path, the Commons Loop (cycling and
-- running), the event lawn and bandstand, the club plaza, paths, planting, lighting and crossings.
-- Town Hall is its own module (TownHall). Grind Line Test ONLY; see README.md to run.
-- Build one section at a time (each replaces its own model under Workspace.Westbridge.Commons):
--   Commons.build("Lake" | "Loop" | "EventLawn" | "ClubPlaza" | "Paths" | "Planting" | "Crossings")
-- The greybox pieces each section replaces move to ServerStorage.GreyboxReplaced.Commons.
-- Coordinates in studs, north is -Z, ground top is Y 0. Gateway Drive runs along z -440 (south of
-- the Commons), Westbridge Boulevard along x 0 (sidewalks out to x +/-30).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Pieces = require(script.Parent.Pieces)
local Scene = require(script.Parent.Scene)

local Commons = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local box = Build.box

local WHITE = rgb(246, 244, 238)
local ROOF = rgb(64, 66, 72)
local GREEN = rgb(30, 56, 44) -- sign boards (Maplewood's civic green)
local CREAM = rgb(244, 236, 214)
local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local LOOP_LOOK = { color = rgb(150, 86, 66), finish = { material = Enum.Material.Asphalt } } -- red-brown
local WATER = { color = rgb(64, 96, 86), finish = { material = Enum.Material.SmoothPlastic }, transparency = 0.22, reflectance = 0.08, collide = false, shadow = false } -- (12.3 water pass) a muted blue-green; glass mirrored the sky bright blue
local BASIN = { color = rgb(66, 62, 50), finish = { material = Enum.Material.Mud } }
local GROUND = { color = rgb(96, 138, 66), finish = { material = Enum.Material.Grass } }

-- Layout
local LAKE = { x0 = -175, x1 = -45, z0 = -655, z1 = -540, r = 14 }
local LOOP = { x0 = -190, x1 = 196, z0 = -670, z1 = -515, r = 24, w = 6, top = 0.3 }
local LAWN = { x0 = 42, x1 = 178, z0 = -658, z1 = -526 } -- inside a 4-wide gravel ring
local BAND = V(110, 0, -634) -- the bandstand, steps facing south (+Z), toward the lawn
local PLAZA = { x0 = 30, x1 = 190, z0 = -505, z1 = -456, top = 0.8 }
local PAVILION = V(115, 0, -480)
local ARCH_X = 62
local WALK = 30 -- the boulevard sidewalks' outer edge (|x|)
local PATH_TOP = 0.35

local function commonsRoot()
	local wb = workspace:FindFirstChild("Westbridge")
	if not wb then
		wb = Instance.new("Model")
		wb.Name = "Westbridge"
		wb.Parent = workspace
	end
	return wb:FindFirstChild("Commons") or Build.model(wb, "Commons", { Area = "Westbridge Commons" })
end

local function section(name)
	local c = commonsRoot()
	local old = c:FindFirstChild(name)
	if old then old:Destroy() end
	return Build.model(c, name)
end

local function greybox(path)
	local node = workspace:FindFirstChild("WestbridgeGreybox")
	for part in string.gmatch(path, "[^/]+") do
		node = node and node:FindFirstChild(part)
	end
	return node
end

-- Regular octagon slab (across flats d) on the ground at c, y0 to y1: a square with its corners cut.
local function octagon(parent, name, c, d, y0, y1, props)
	local p = WB.rect(parent, name, c.X - d / 2, c.Z - d / 2, c.X + d / 2, c.Z + d / 2, y0, y1, props)
	local holes = {}
	for k = 0, 3 do
		local a = math.rad(45 + k * 90)
		local u = V(math.cos(a), 0, math.sin(a))
		local at = V(c.X, 0, c.Z) + u * (d / 2)
		table.insert(holes, Build.hole(CFrame.lookAt(at, at + u), V(-d, y0 - 1, -d), V(d, y1 + 1, 0)))
	end
	return Build.cut(p, holes)
end

-- The octagon's corner points (radius to a corner), starting at angle a0 (degrees).
local function octCorners(c, d, y, a0)
	local r = (d / 2) / math.cos(math.rad(22.5))
	local pts = {}
	for k = 0, 7 do
		local a = math.rad((a0 or 22.5) + k * 45)
		table.insert(pts, V(c.X + r * math.cos(a), y, c.Z + r * math.sin(a)))
	end
	return pts
end

-- A frame at `a` whose local X runs toward `b` (both world points), Y up.
local function runFrame(a, b)
	local x = V(b.X - a.X, 0, b.Z - a.Z).Unit
	return CFrame.fromMatrix(a, x, V(0, 1, 0))
end

-- Points spaced `step` apart along a polyline (closed or not): { pos, tangent }.
local function along(pts, step, closed, first)
	local out = {}
	local n = #pts
	local carry = first or step / 2
	for i = 1, (closed and n or n - 1) do
		local a, b = pts[i], pts[i % n + 1]
		local d = V(b.X - a.X, 0, b.Z - a.Z)
		local len = d.Magnitude
		if len > 0 then
			local u = d / len
			local t = carry
			while t <= len do
				table.insert(out, { pos = a + u * t, tan = u })
				t += step
			end
			carry = t - len
		end
	end
	return out
end

-- One side of the Commons Loop (west or east of the boulevard), `off` studs out from its center line.
local function loopLine(side, off, per)
	per = per or 6
	local r = LOOP.r
	local pts = {}
	local function arc(cx, cz, a0, a1)
		for k = 0, per do
			local a = math.rad(a0 + (a1 - a0) * k / per)
			table.insert(pts, V(cx + (r + off) * math.cos(a), 0, cz + (r + off) * math.sin(a)))
		end
	end
	if side == "west" then
		table.insert(pts, V(-WALK - 3, 0, LOOP.z1 + off))
		arc(LOOP.x0 + r, LOOP.z1 - r, 90, 180)
		arc(LOOP.x0 + r, LOOP.z0 + r, 180, 270)
		table.insert(pts, V(-WALK - 3, 0, LOOP.z0 - off))
	else
		table.insert(pts, V(WALK + 3, 0, LOOP.z1 + off))
		arc(LOOP.x1 - r, LOOP.z1 - r, 90, 0)
		arc(LOOP.x1 - r, LOOP.z0 + r, 0, -90)
		table.insert(pts, V(WALK + 3, 0, LOOP.z0 - off))
	end
	return pts
end

-- A small lit bollard (path light), 3 high.
local function bollard(parent, at)
	local m = WB.model(parent, "PathLight")
	Build.part(m, "Post", V(3, 0.7, 0.7), CFrame.new(at.X, at.Y + 1.5, at.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = L.metal.color, finish = L.metal.finish, shape = Enum.PartType.Cylinder })
	local lens = Build.part(m, "Lens", V(0.5, 0.74, 0.74), CFrame.new(at.X, at.Y + 2.55, at.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(255, 236, 200), finish = { material = Enum.Material.Glass }, shape = Enum.PartType.Cylinder, shadow = false })
	Build.part(m, "Cap", V(0.25, 0.9, 0.9), CFrame.new(at.X, at.Y + 2.92, at.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = L.metal.color, finish = L.metal.finish, shape = Enum.PartType.Cylinder })
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 206, 150)
	light.Brightness = 0.7
	light.Range = 9
	light.Shadows = false
	light.Parent = lens
	return m
end

-- A paved pad beside a path with a bench on it, facing `facing`.
local function benchPad(parent, at, facing, top)
	local d = V(facing.X - at.X, 0, facing.Z - at.Z).Unit
	local side = V(-d.Z, 0, d.X)
	WB.strip(parent, "BenchPad", at - side * 3.4, at + side * 3.4, 4.2, 0, top or PATH_TOP, L.pavers)
	WB.bench(parent, V(at.X, top or PATH_TOP, at.Z), facing)
end

----------------------------------------------------------------------------------------------------
-- Lake: the ground opened for a basin, a stone coping, part water, the lake path, a timber deck,
-- benches and path lights.
----------------------------------------------------------------------------------------------------
local function splitGround()
	local g = greybox("Ground")
	local northB, west = g and g:FindFirstChild("NorthB"), g and g:FindFirstChild("Westbridge")
	if not (northB and west) then return end -- already split
	local wbm = commonsRoot().Parent
	local ground = wbm:FindFirstChild("Ground") or WB.model(wbm, "Ground")
	local function piece(x0, z0, x1, z1)
		WB.rect(ground, "Ground", x0, z0, x1, z1, -2, 0, GROUND)
	end
	-- NorthB was x -700..700, z -640..-372; Westbridge was x -700..700, z -1440..-640
	piece(-700, -640, LAKE.x0, -372)
	piece(LAKE.x1, -640, 700, -372)
	piece(LAKE.x0, LAKE.z1, LAKE.x1, -372)
	piece(-700, -1440, LAKE.x0, -640)
	piece(LAKE.x1, -1440, 700, -640)
	piece(LAKE.x0, -1440, LAKE.x1, LAKE.z0)
	-- the basin's rounded corners: ground squares with a quarter circle taken out
	local r = LAKE.r
	for _, c in { { LAKE.x0, LAKE.z0, 1, 1 }, { LAKE.x1, LAKE.z0, -1, 1 }, { LAKE.x0, LAKE.z1, 1, -1 }, { LAKE.x1, LAKE.z1, -1, -1 } } do
		local x, z, sx, sz = c[1], c[2], c[3], c[4]
		local sq = WB.rect(ground, "Ground", x, z, x + sx * r, z + sz * r, -2, 0, GROUND)
		local hole = Build.part(nil, "Hole", V(4, r * 2, r * 2), CFrame.new(x + sx * r, -1, z + sz * r) * CFrame.Angles(0, 0, math.pi / 2), { shape = Enum.PartType.Cylinder })
		Build.cut(sq, { hole })
	end
	WB.setAside(northB, "Commons")
	WB.setAside(west, "Commons")
end

-- (12.3 review) The lake's natural shore, in place of the stone coping: overlapping grass shelves
-- just under the ground (hidden outside the basin) reach over the water, each with an earth margin
-- at the waterline. (12.3 water pass) A more organic outline inside the same basin, so none of the
-- ground round it is lost: the shore reaches 1.5 to 17 over the water in two broad swells and a
-- smaller ripple (points and coves), the basin's corners fill in with wide curves, and the deck's
-- stretch stays narrow. Reeds and wispy grasses stand in irregular clusters along about 35% of the
-- waterline, with rocks between.
local SHORE_GRASS = { color = rgb(92, 134, 62), finish = { material = Enum.Material.Grass } }
local SHORE_EARTH = { color = rgb(112, 96, 72), finish = { material = Enum.Material.Ground } }
local ROCK = { color = rgb(128, 124, 116), finish = { material = Enum.Material.Rock } }
local DECK_X = { -128, -92 } -- the deck's stretch of the north shore stays narrow
local CORNER_R = 34 -- the curves the basin's corners fill in with
local LAKE_WILLOWS = { { -170.5, -650.5, 25 }, { -50.6, -611, 26 }, { -104, -545.3, 24 } } -- { x, z, height }
local PERIM = 2 * ((LAKE.x1 - LAKE.x0) + (LAKE.z1 - LAKE.z0))

-- The basin's edge at distance s round it (from the north-west corner, clockwise seen from above):
-- { pos, n (into the water), s }.
local function shoreAt(s)
	local x0, x1, z0, z1 = LAKE.x0, LAKE.x1, LAKE.z0, LAKE.z1
	local w, d = x1 - x0, z1 - z0
	s = s % PERIM
	if s < w then return { pos = V(x0 + s, 0, z0), n = V(0, 0, 1), s = s } end
	if s < w + d then return { pos = V(x1, 0, z0 + s - w), n = V(-1, 0, 0), s = s } end
	if s < 2 * w + d then return { pos = V(x1 - (s - w - d), 0, z1), n = V(0, 0, -1), s = s } end
	return { pos = V(x0, 0, z1 - (s - 2 * w - d)), n = V(1, 0, 0), s = s }
end

-- Points about every 9 round the basin's edge.
local function shoreLine()
	local pts = {}
	local k = math.round(PERIM / 9)
	for i = 0, k - 1 do
		table.insert(pts, shoreAt(PERIM * i / k))
	end
	return pts
end

-- How far the shore's grass reaches over the water at a shore point: two broad swells and a smaller
-- ripple, never under the willows' footing.
local function reach(p)
	if p.n.Z == 1 and p.pos.X > DECK_X[1] and p.pos.X < DECK_X[2] then return 1.5 end
	local t = p.s / PERIM * math.pi * 2
	local r = math.clamp(6.5 + 5.5 * math.sin(2 * t + 0.4) + 3.2 * math.sin(3 * t + 1.9) + 1.4 * math.sin(p.s / 9.5 + 2.1), 1.5, 17)
	for _, w in LAKE_WILLOWS do
		if (V(w[1], 0, w[2]) - p.pos).Magnitude < 12 then r = math.max(r, 9) end
	end
	return r
end

-- How far a corner's curve reaches in from the edge at a shore point (0 away from the corners).
local function cornerReach(p)
	local u
	if p.n.X == 0 then u = math.min(p.pos.X - LAKE.x0, LAKE.x1 - p.pos.X) else u = math.min(p.pos.Z - LAKE.z0, LAKE.z1 - p.pos.Z) end
	if u >= CORNER_R then return 0 end
	return CORNER_R - math.sqrt(CORNER_R ^ 2 - (CORNER_R - u) ^ 2)
end

-- The waterline at a shore point.
local function waterline(p)
	return p.pos + p.n * (math.max(reach(p), cornerReach(p)) + 0.6)
end

local function shore(m)
	local sm = WB.model(m, "Shore")
	local r = Random.new(17)
	for _, p in shoreLine() do
		local rch = reach(p)
		local rad = math.max(r:NextNumber(14, 20), rch * 0.6 + 4)
		local c = p.pos - p.n * (rad - rch)
		WB.disc(sm, "Grass", c, rad, -3.0, -0.05, SHORE_GRASS)
		WB.disc(sm, "Earth", c, rad + r:NextNumber(0.8, 1.7), -3.0, -0.5, SHORE_EARTH)
	end
	-- the corners: grass and earth filling each corner up to a wide curve
	for _, c in { { LAKE.x0, LAKE.z0, 1, 1 }, { LAKE.x1, LAKE.z0, -1, 1 }, { LAKE.x0, LAKE.z1, 1, -1 }, { LAKE.x1, LAKE.z1, -1, -1 } } do
		local x, z, sx, sz = c[1], c[2], c[3], c[4]
		for _, layer in { { "Grass", SHORE_GRASS, -0.05, 0 }, { "Earth", SHORE_EARTH, -0.5, 1.2 } } do
			local sq = WB.rect(sm, layer[1], x, z, x + sx * CORNER_R, z + sz * CORNER_R, -3.0, layer[3], layer[2])
			local hr = CORNER_R - layer[4]
			local hole = Build.part(nil, "Hole", V(4, hr * 2, hr * 2), CFrame.new(x + sx * CORNER_R, -1.5, z + sz * CORNER_R) * CFrame.Angles(0, 0, math.pi / 2), { shape = Enum.PartType.Cylinder })
			Build.cut(sq, { hole })
		end
	end
	local life = WB.model(m, "ShoreLife")
	-- rocks, half in the water, at eight places
	for _, s in { 22, 104, 150, 212, 290, 330, 362, 448 } do
		local p = shoreAt(s)
		local along = V(p.n.Z, 0, -p.n.X)
		local w = waterline(p)
		for _ = 1, r:NextInteger(2, 4) do
			local at = w + along * r:NextNumber(-4, 4) + p.n * r:NextNumber(-0.5, 1.2)
			local sz = r:NextNumber(1.1, 2.4)
			Build.part(life, "Rock", V(sz * 1.3, sz * 0.8, sz), CFrame.new(at.X, -0.8, at.Z) * CFrame.Angles(r:NextNumber(-0.3, 0.3), r:NextNumber(0, 6.28), r:NextNumber(-0.3, 0.3)), ROCK)
		end
	end
	-- reeds and wispy grasses in stands of 3 to 13 (now and then a long one), gaps of 6 to 30, each
	-- plant its own size, turn and spot, from just in the water to a few studs up the shore
	local g = Random.new(23)
	local s = g:NextNumber(0, 12)
	while s < PERIM - 4 do
		local len = g:NextNumber() < 0.15 and g:NextNumber(14, 22) or g:NextNumber(3, 13)
		local step = g:NextNumber(1.3, 2.3)
		local ps = s
		while ps < s + len do
			local p = shoreAt(ps)
			if not (p.n.Z == 1 and p.pos.X > DECK_X[1] - 3 and p.pos.X < DECK_X[2] + 3) then
				local up = g:NextNumber(-1.0, 3.0)
				local at = waterline(p) - p.n * up + V(p.n.Z, 0, -p.n.X) * g:NextNumber(-0.6, 0.6)
				Scene.place(life, "ParkGrass", CFrame.new(at.X, up < 0 and -0.85 or -0.12, at.Z) * CFrame.Angles(0, g:NextNumber(0, 6.28), 0), g:NextNumber(0.7, 1.5))
			end
			ps += step * g:NextNumber(0.6, 1.4)
		end
		s += len + g:NextNumber(6, 30)
	end
end

function Commons.lake()
	splitGround()
	local m = section("Lake")
	WB.setAside(greybox("Sites/Commons Lake"), "Commons")
	-- basin and water (with faint moving ripples), and the natural shore
	WB.rect(m, "Basin", LAKE.x0, LAKE.z0, LAKE.x1, LAKE.z1, -3.6, -3.0, BASIN)
	WB.ripples(WB.rect(m, "Water", LAKE.x0, LAKE.z0, LAKE.x1, LAKE.z1, -3.0, -0.75, WATER))
	shore(m)
	-- the lake path (pavers, 6 wide, all the way round)
	local pathPts = WB.roundRect(LAKE.x0 - 3, LAKE.z0 - 3, LAKE.x1 + 3, LAKE.z1 + 3, LAKE.r + 3, 5)
	local path = WB.path(m, "LakePath", pathPts, 6, 0, PATH_TOP, L.pavers, true)
	WB.noGrass(path, LAKE.x0 - 7, LAKE.z0 - 7, LAKE.x1 + 7, LAKE.z1 + 7)
	-- timber deck out over the water from the north path
	local deck = WB.model(m, "Deck")
	local dx0, dx1, dz0, dz1 = -115, -105, LAKE.z0, LAKE.z0 + 20
	WB.rect(deck, "Boards", dx0, dz0 - 2, dx1, dz1, 0.25, 0.6, L.deck)
	WB.rect(deck, "Joists", dx0 + 0.3, dz0, dx1 - 0.3, dz1 - 0.3, -0.6, 0.25, L.timber)
	for _, x in { dx0 + 0.6, dx1 - 0.6 } do
		for _, z in { dz0 + 6, dz0 + 13, dz1 - 0.6 } do
			Build.part(deck, "Pile", V(3.8, 0.9, 0.9), CFrame.new(x, -1.1, z) * CFrame.Angles(0, 0, math.pi / 2), { color = L.timber.color, finish = L.timber.finish, shape = Enum.PartType.Cylinder })
		end
	end
	for _, rail in { { V(dx0 + 0.25, 0.6, dz0 + 1), V(dx0 + 0.25, 0.6, dz1 - 0.25) }, { V(dx1 - 0.25, 0.6, dz0 + 1), V(dx1 - 0.25, 0.6, dz1 - 0.25) }, { V(dx0 + 0.25, 0.6, dz1 - 0.25), V(dx1 - 0.25, 0.6, dz1 - 0.25) } } do
		local f = runFrame(rail[1], rail[2])
		Pieces.railing(deck, f, (rail[2] - rail[1]).Magnitude, 3.4, rgb(122, 84, 54))
		for _, pt in { rail[1], rail[2] } do
			Build.part(deck, "RailPost", V(0.6, 3.6, 0.6), CFrame.new(pt.X, 0.6 + 1.8, pt.Z), L.timber)
		end
	end
	-- benches facing the water, on pads outside the path
	local mid = V((LAKE.x0 + LAKE.x1) / 2, 0, (LAKE.z0 + LAKE.z1) / 2)
	for _, b in { V(LAKE.x0 - 8.2, 0, -600), V(LAKE.x1 + 8.2, 0, -600), V(-90, 0, LAKE.z1 + 8.2), V(-165, 0, LAKE.z1 + 8.2) } do
		local sideways = math.abs(b.X - LAKE.x0) < 10 or math.abs(b.X - LAKE.x1) < 10
		benchPad(m, b, if sideways then V(mid.X, 0, b.Z) else V(b.X, 0, mid.Z))
	end
	-- low path lights round the lake, on the outside of the path
	local lights = WB.model(m, "PathLights")
	local c = V((LAKE.x0 + LAKE.x1) / 2, 0, (LAKE.z0 + LAKE.z1) / 2)
	for _, s in along(pathPts, 38, true, 10) do
		local n = V(-s.tan.Z, 0, s.tan.X)
		if n:Dot(s.pos - c) < 0 then n = -n end
		bollard(lights, s.pos + n * 3.8)
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- The Commons Loop: red-brown asphalt 6 wide with white edge lines, lamps, quarter-lap markers,
-- ramps up to the boulevard sidewalks, and the start/finish arch.
----------------------------------------------------------------------------------------------------
local function marker(parent, at, facing, text)
	local m = WB.model(parent, "LoopMarker")
	local f = CFrame.lookAt(V(at.X, 0, at.Z), V(facing.X, 0, facing.Z))
	box(m, "Base", f, V(-0.9, 0, -0.5), V(0.9, 0.5, 0.5), L.stone)
	box(m, "Post", f, V(-0.6, 0.5, -0.3), V(0.6, 3.4, 0.3), L.stone)
	local plate = box(m, "Plate", f, V(-0.5, 2.0, -0.36), V(0.5, 3.2, -0.3), { color = GREEN })
	WB.signText(plate, Enum.NormalId.Front, text, SERIF, CREAM, 48)
	return m
end

function Commons.loop()
	local m = section("Loop")
	local site3 = greybox("Sites/03 Bandstand and event lawn")
	if site3 then
		for _, p in site3:GetChildren() do
			if p.Name == "Commons Loop" or p.Name == "LoopName" then WB.setAside(p, "Commons") end
		end
	end
	for _, side in { "west", "east" } do
		local s = WB.model(m, side == "west" and "West" or "East")
		local pts = loopLine(side, 0)
		WB.path(s, "Surface", pts, LOOP.w, 0, LOOP.top, LOOP_LOOK)
		for _, off in { -2.65, 2.65 } do
			WB.path(s, "EdgeLine", loopLine(side, off), 0.25, LOOP.top, LOOP.top + 0.03, L.paint)
		end
		-- ramps up onto the boulevard sidewalk (0.8) and down onto the road (0.2) at both ends
		-- (a wedge is high on its +Z side)
		local sx = side == "west" and -1 or 1
		local toWalk = CFrame.Angles(0, sx == -1 and math.pi / 2 or -math.pi / 2, 0)
		local toRoad = CFrame.Angles(0, sx == -1 and -math.pi / 2 or math.pi / 2, 0)
		for _, z in { LOOP.z1, LOOP.z0 } do
			Build.part(s, "Ramp", V(LOOP.w, 0.5, 3), CFrame.new(sx * (WALK + 1.5), LOOP.top + 0.25, z) * toWalk, { class = "WedgePart", color = LOOP_LOOK.color, finish = LOOP_LOOK.finish })
			Build.part(s, "CurbRamp", V(LOOP.w, 0.6, 3), CFrame.new(sx * (WALK - 6 - 1.5), 0.2 + 0.3, z) * toRoad, { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
		end
		local x0 = side == "west" and LOOP.x0 - 4 or WALK
		local x1 = side == "west" and -WALK or LOOP.x1 + 4
		WB.noGrass(s, x0, LOOP.z0 - 4, x1, LOOP.z0 + 4)
		WB.noGrass(s, x0, LOOP.z1 - 4, x1, LOOP.z1 + 4)
		local ex = side == "west" and LOOP.x0 or LOOP.x1
		WB.noGrass(s, ex - 4, LOOP.z0, ex + 4, LOOP.z1)
	end
	-- lamps along the outside, about every 63 studs (none on the boulevard)
	local lamps = WB.model(m, "Lamps")
	local full = WB.roundRect(LOOP.x0, LOOP.z0, LOOP.x1, LOOP.z1, LOOP.r, 6)
	local c = V((LOOP.x0 + LOOP.x1) / 2, 0, (LOOP.z0 + LOOP.z1) / 2)
	for _, s in along(full, 63, true, 20) do
		if math.abs(s.pos.X) > WALK + 12 then
			local n = V(-s.tan.Z, 0, s.tan.X)
			if n:Dot(s.pos - c) < 0 then n = -n end
			local at = s.pos + n * 5
			-- keep lamps off the club plaza and Town Hall's front: the outside of the south side is inside the loop instead
			if s.pos.Z > LOOP.z1 - 1 then at = s.pos - n * 5 end
			WB.lamp(lamps, at)
		end
	end
	-- quarter-lap markers, measured round the loop from the start/finish arch
	local markers = WB.model(m, "Markers")
	local seg, total, archS = {}, 0, 0
	for i = 1, #full do
		local a, b = full[i], full[i % #full + 1]
		local len = (b - a).Magnitude
		if math.abs(a.Z - LOOP.z1) < 0.5 and math.abs(b.Z - LOOP.z1) < 0.5 and (a.X - ARCH_X) * (b.X - ARCH_X) <= 0 then
			archS = total + math.abs(ARCH_X - a.X)
		end
		table.insert(seg, { a = a, b = b, s0 = total, len = len })
		total += len
	end
	local function pointAt(s)
		s %= total
		for _, g in seg do
			if s <= g.s0 + g.len then
				local u = (g.b - g.a).Unit
				return g.a + u * (s - g.s0), u
			end
		end
		return seg[1].a, (seg[1].b - seg[1].a).Unit
	end
	local labels = { "1/4 LAP", "1/2 LAP", "3/4 LAP" }
	for q = 1, 3 do
		local s = archS + total * q / 4
		local p, u = pointAt(s)
		if math.abs(p.X) < WALK + 8 then p, u = pointAt(s + 45) end -- not on the boulevard
		local n = V(-u.Z, 0, u.X)
		if n:Dot(p - c) < 0 then n = -n end
		marker(markers, p + n * 4.6, p, labels[q])
	end
	-- start/finish arch across the loop's south side
	local arch = WB.model(m, "StartFinishArch")
	for _, z in { LOOP.z1 - 5.5, LOOP.z1 + 5.5 } do
		WB.rect(arch, "Footing", ARCH_X - 1.1, z - 1.1, ARCH_X + 1.1, z + 1.1, 0, 0.8, L.stone)
		WB.rect(arch, "Post", ARCH_X - 0.6, z - 0.6, ARCH_X + 0.6, z + 0.6, 0.8, 12.6, { color = rgb(32, 36, 34), finish = Build.Finish.Metal })
		WB.rect(arch, "PostCap", ARCH_X - 0.8, z - 0.8, ARCH_X + 0.8, z + 0.8, 12.6, 13.0, { color = rgb(32, 36, 34), finish = Build.Finish.Metal })
	end
	-- (2026-12-20, Julie's playtest section 5) the banner between the posts' inner faces (z ±4.9): the
	-- posts covered its ends and cut the first and last letters
	local board = WB.rect(arch, "Banner", ARCH_X - 0.3, LOOP.z1 - 4.9, ARCH_X + 0.3, LOOP.z1 + 4.9, 9.4, 12.2, { color = rgb(168, 44, 38) })
	WB.rect(arch, "BannerFrame", ARCH_X - 0.4, LOOP.z1 - 5.3, ARCH_X + 0.4, LOOP.z1 + 5.3, 12.2, 12.5, { color = rgb(214, 182, 110) })
	WB.rect(arch, "BannerFrame", ARCH_X - 0.4, LOOP.z1 - 5.3, ARCH_X + 0.4, LOOP.z1 + 5.3, 9.1, 9.4, { color = rgb(214, 182, 110) })
	WB.signText(board, Enum.NormalId.Left, "START  ·  FINISH", SERIF, CREAM, 40)
	WB.signText(board, Enum.NormalId.Right, "START  ·  FINISH", SERIF, CREAM, 40)
	return m
end

----------------------------------------------------------------------------------------------------
-- Event lawn and bandstand
----------------------------------------------------------------------------------------------------
local function bandstand(parent)
	local m = WB.model(parent, "Bandstand", { Feature = "Bandstand" })
	local D = 25
	local FLOOR = 2.6
	octagon(m, "Plinth", BAND, D, 0, 2.2, { color = rgb(232, 214, 206), finish = Build.Finish.Brick })
	octagon(m, "PlinthCap", BAND, D + 0.6, 2.2, 2.5, L.stone)
	octagon(m, "Floor", BAND, D - 0.6, 2.5, FLOOR, { color = rgb(150, 156, 162), finish = Build.Finish.PaintedDeck })
	-- three steps up on the south side
	local s = (D / 2) * math.tan(math.rad(22.5)) -- half a side
	for i = 1, 3 do
		local top = FLOOR * i / 3
		local z0 = BAND.Z + D / 2 + (3 - i) * 1.2
		WB.rect(m, "Step", BAND.X - s + 0.6, z0, BAND.X + s - 0.6, z0 + 1.25, 0, top, L.stone)
	end
	-- posts at the corners, railing on seven sides, a frieze, a white ceiling and the roof
	local postR = D / 2 - 0.8
	local corners = octCorners(BAND, (postR) * 2, FLOOR, 22.5)
	for i, p in corners do
		WB.rect(m, "PostBase", p.X - 0.75, p.Z - 0.75, p.X + 0.75, p.Z + 0.75, FLOOR, FLOOR + 1.0, { color = WHITE })
		WB.rect(m, "Post", p.X - 0.5, p.Z - 0.5, p.X + 0.5, p.Z + 0.5, FLOOR + 1.0, 12.4, { color = WHITE })
		WB.rect(m, "Capital", p.X - 0.75, p.Z - 0.75, p.X + 0.75, p.Z + 0.75, 12.0, 12.6, { color = WHITE })
		local q = corners[i % 8 + 1]
		local mid = (p + q) / 2
		local isFront = mid.Z > BAND.Z + 5 and math.abs(mid.X - BAND.X) < 3
		local f = runFrame(V(p.X, 0, p.Z), V(q.X, 0, q.Z)) -- at the ground
		local len = V(q.X - p.X, 0, q.Z - p.Z).Magnitude
		if not isFront then
			Pieces.railing(m, f * CFrame.new(0.5, FLOOR, 0), len - 1.0, 3.2, WHITE)
		end
		-- frieze beam, and a valance with a row of drops below it
		box(m, "Frieze", f, V(0, 11.0, -0.35), V(len, 12.4, 0.35), { color = WHITE })
		box(m, "Valance", f, V(0.5, 10.4, -0.12), V(len - 0.5, 11.0, 0.12), { color = WHITE })
		for x = 1.2, len - 1.0, 1.1 do
			box(m, "Drop", f, V(x - 0.12, 10.0, -0.1), V(x + 0.12, 10.4, 0.1), { color = WHITE, collide = false })
		end
	end
	octagon(m, "Ceiling", BAND, D + 0.4, 12.4, 12.6, { color = WHITE })
	-- the roof: eight shingled faces up to the cupola, with hip caps
	local eave = octCorners(BAND, D + 2.4, 12.6, 22.5)
	local apex = V(BAND.X, 18.2, BAND.Z)
	local roofLook = { color = ROOF, finish = Build.Finish.Shingles }
	for i, p in eave do
		local q = eave[i % 8 + 1]
		WB.triangle(m, "RoofFace", p, q, apex, 0.45, roofLook)
		local h = (apex - p)
		Build.part(m, "HipCap", V(0.6, 0.35, h.Magnitude), CFrame.lookAt((p + apex) / 2 + V(0, 0.25, 0), apex + V(0, 0.25, 0)), { color = rgb(52, 54, 58), finish = Build.Finish.Shingles })
		-- fascia board along the eave
		local f = runFrame(p, q)
		box(m, "Fascia", f, V(0, -0.5, -0.12), V((q - p).Magnitude, 0.1, 0.12), { color = WHITE })
	end
	-- cupola: a white louvered lantern, a small pyramid roof and a finial
	local cup = WB.model(m, "Cupola")
	local at = CFrame.new(BAND.X, 17.0, BAND.Z)
	local h = 1.8
	box(cup, "Base", at, V(-h, 0, -h), V(h, 2.6, h), { color = WHITE })
	for k = 0, 3 do
		Pieces.gableVent(cup, at * CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(0, 0.6, h), 2.2, 1.6, WHITE)
	end
	box(cup, "Cornice", at, V(-h - 0.3, 2.6, -h - 0.3), V(h + 0.3, 3.0, h + 0.3), { color = WHITE })
	local top = V(BAND.X, 22.0 - 0.5, BAND.Z)
	local c4 = { V(-h - 0.3, 3.0, -h - 0.3), V(h + 0.3, 3.0, -h - 0.3), V(h + 0.3, 3.0, h + 0.3), V(-h - 0.3, 3.0, h + 0.3) }
	for k = 1, 4 do
		WB.triangle(cup, "CupolaRoof", at * c4[k], at * c4[k % 4 + 1], top, 0.3, roofLook)
	end
	Build.part(cup, "Finial", V(0.5, 0.5, 0.5), CFrame.new(BAND.X, 21.8, BAND.Z), { color = Build.Palette.Brass, finish = Build.Finish.Metal, shape = Enum.PartType.Ball })
	-- a warm lantern under the ceiling
	local lantern = Build.part(m, "Lantern", V(0.8, 0.8, 0.8), CFrame.new(BAND.X, 11.6, BAND.Z), { color = rgb(255, 236, 200), finish = { material = Enum.Material.Glass }, shape = Enum.PartType.Ball, shadow = false, collide = false })
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 206, 150)
	light.Brightness = 0.8
	light.Range = 16
	light.Shadows = false
	light.Parent = lantern
	-- an invisible marker where events will hook in (performances, markets)
	local pt = WB.rect(m, "ServicePoint", BAND.X - 3, BAND.Z - 3, BAND.X + 3, BAND.Z + 3, FLOOR, FLOOR + 6, { transparency = 1, collide = false, shadow = false })
	pt.CanQuery = false
	pt:SetAttribute("PlaceId", "Bandstand")
	pt:SetAttribute("Service", "Events")
	WB.noGrass(m, BAND.X - D / 2 - 1, BAND.Z - D / 2 - 1, BAND.X + D / 2 + 1, BAND.Z + D / 2 + 5)
	return m
end

local function powerPost(parent, at, facing)
	local m = WB.model(parent, "PowerPost")
	local f = CFrame.lookAt(V(at.X, 0, at.Z), V(facing.X, 0, facing.Z))
	box(m, "Pad", f, V(-0.9, 0, -0.9), V(0.9, 0.3, 0.9), L.walk)
	box(m, "Body", f, V(-0.55, 0.3, -0.45), V(0.55, 3.2, 0.45), { color = rgb(44, 74, 58), finish = Build.Finish.Metal })
	box(m, "Cap", f, V(-0.65, 3.2, -0.55), V(0.65, 3.4, 0.55), { color = rgb(44, 74, 58), finish = Build.Finish.Metal })
	box(m, "Outlets", f, V(-0.35, 1.6, -0.5), V(0.35, 2.6, -0.45), { color = rgb(220, 220, 214) })
	return m
end

function Commons.eventLawn()
	local m = section("EventLawn")
	WB.setAside(greybox("Sites/03 Bandstand and event lawn"), "Commons")
	local lawn = WB.rect(m, "EventLawn", LAWN.x0, LAWN.z0, LAWN.x1, LAWN.z1, 0, 0.12, L.lawn)
	-- Commons lawn care (Level 11) will use this part. Not "JobType" yet: JobService turns any part
	-- with JobType into a live job site.
	lawn:SetAttribute("PlannedJobType", "LawnMowing")
	lawn:SetAttribute("PlannedAddress", "Westbridge Commons event lawn")
	-- gravel service path round the lawn
	local g = 4
	WB.rect(m, "Gravel", LAWN.x0 - g, LAWN.z0 - g, LAWN.x1 + g, LAWN.z0, 0, 0.2, L.gravel)
	WB.rect(m, "Gravel", LAWN.x0 - g, LAWN.z1, LAWN.x1 + g, LAWN.z1 + g, 0, 0.2, L.gravel)
	WB.rect(m, "Gravel", LAWN.x0 - g, LAWN.z0, LAWN.x0, LAWN.z1, 0, 0.2, L.gravel)
	WB.rect(m, "Gravel", LAWN.x1, LAWN.z0, LAWN.x1 + g, LAWN.z1, 0, 0.2, L.gravel)
	WB.noGrass(m, LAWN.x0 - g, LAWN.z0 - g, LAWN.x1 + g, LAWN.z1 + g)
	-- power posts for event stalls, on the gravel
	local posts = WB.model(m, "PowerPosts")
	local cx, cz = (LAWN.x0 + LAWN.x1) / 2, (LAWN.z0 + LAWN.z1) / 2
	for _, z in { -560, -610 } do
		powerPost(posts, V(LAWN.x0 - 2, 0, z), V(cx, 0, z))
		powerPost(posts, V(LAWN.x1 + 2, 0, z), V(cx, 0, z))
	end
	for _, x in { 75, 145 } do
		powerPost(posts, V(x, 0, LAWN.z1 + 2), V(x, 0, cz))
		powerPost(posts, V(x, 0, LAWN.z0 - 2), V(x, 0, cz))
	end
	bandstand(m)
	return m
end

----------------------------------------------------------------------------------------------------
-- Club plaza: pavers level with the Gateway Drive sidewalk, the club pavilion, bike racks, a
-- drinking fountain, a notice board, planters, benches and lamps.
----------------------------------------------------------------------------------------------------
local function bikeRack(parent, at)
	local m = WB.model(parent, "BikeRack")
	local c = { color = rgb(150, 152, 156), finish = Build.Finish.Metal }
	for _, dz in { -1.1, 1.1 } do
		WB.rect(m, "Leg", at.X - 0.13, at.Z + dz - 0.13, at.X + 0.13, at.Z + dz + 0.13, at.Y, at.Y + 2.7, c)
	end
	WB.rect(m, "Top", at.X - 0.13, at.Z - 1.24, at.X + 0.13, at.Z + 1.24, at.Y + 2.7, at.Y + 2.96, c)
	return m
end

local function picnicTable(parent, at)
	local m = WB.model(parent, "PicnicTable")
	local w = { color = rgb(150, 112, 78), finish = Build.Finish.Hardwood }
	WB.rect(m, "Top", at.X - 3.2, at.Z - 1.4, at.X + 3.2, at.Z + 1.4, at.Y + 2.5, at.Y + 2.8, w)
	for _, dz in { -2.6, 2.6 } do
		WB.rect(m, "Seat", at.X - 3.2, at.Z + dz - 0.6, at.X + 3.2, at.Z + dz + 0.6, at.Y + 1.5, at.Y + 1.75, w)
	end
	for _, dx in { -2.4, 2.4 } do
		WB.rect(m, "Frame", at.X + dx - 0.2, at.Z - 3.1, at.X + dx + 0.2, at.Z + 3.1, at.Y + 1.25, at.Y + 1.5, L.metal)
		WB.rect(m, "Leg", at.X + dx - 0.2, at.Z - 0.3, at.X + dx + 0.2, at.Z + 0.3, at.Y, at.Y + 2.5, L.metal)
	end
	return m
end

local function pavilion(parent)
	local m = WB.model(parent, "ClubPavilion", { Feature = "ClubPavilion" })
	local y0 = PLAZA.top
	local x0, x1, z0, z1 = PAVILION.X - 15, PAVILION.X + 15, PAVILION.Z - 8, PAVILION.Z + 8
	local top = y0 + 8.6
	for _, x in { x0 + 0.6, x0 + 10.2, x1 - 10.2, x1 - 0.6 } do
		for _, z in { z0 + 0.6, z1 - 0.6 } do
			WB.rect(m, "Footing", x - 0.9, z - 0.9, x + 0.9, z + 0.9, y0, y0 + 1.0, L.stone)
			WB.rect(m, "Post", x - 0.55, z - 0.55, x + 0.55, z + 0.55, y0 + 1.0, top, L.timber)
			-- knee braces along the beam
			for _, dx in { -1, 1 } do
				if (dx == -1 and x > x0 + 1) or (dx == 1 and x < x1 - 1) then
					Build.part(m, "Brace", V(0.4, 0.4, 2.6), CFrame.new(x + dx * 0.9, top - 0.9, z) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(math.rad(-dx * 45), 0, 0), L.timber)
				end
			end
		end
	end
	for _, z in { z0 + 0.6, z1 - 0.6 } do
		WB.rect(m, "Beam", x0, z - 0.6, x1, z + 0.6, top, top + 1.2, L.timber)
	end
	for _, x in { x0 + 0.6, x0 + 10.2, x1 - 10.2, x1 - 0.6 } do
		WB.rect(m, "TieBeam", x - 0.4, z0, x + 0.4, z1, top + 0.4, top + 1.2, L.timber)
	end
	Pieces.gableRoof(m, CFrame.new(PAVILION.X, top + 1.2, PAVILION.Z) * CFrame.Angles(0, math.pi / 2, 0), {
		halfW = 8,
		length = 30,
		pitch = 26,
		eave = 1.4,
		rake = 1.2,
		thick = 0.5,
		roof = rgb(58, 70, 62),
		trim = WHITE,
		gable = rgb(150, 112, 78),
		gableDepth = 0.4,
		gutters = false,
	})
	-- tables inside, and the sign on the west gable
	picnicTable(m, V(PAVILION.X - 6, y0, PAVILION.Z))
	picnicTable(m, V(PAVILION.X + 6, y0, PAVILION.Z))
	local sign = WB.rect(m, "Sign", x0 - 1.0, PAVILION.Z - 4.5, x0 - 0.7, PAVILION.Z + 4.5, top + 1.6, top + 3.4, { color = GREEN })
	WB.rect(m, "SignFrame", x0 - 0.95, PAVILION.Z - 4.7, x0 - 0.6, PAVILION.Z + 4.7, top + 1.45, top + 3.55, { color = rgb(214, 182, 110) })
	WB.signText(sign, Enum.NormalId.Left, "CLUB PAVILION", SERIF, CREAM, 36)
	-- a hanging light
	local lamp = WB.rect(m, "Light", PAVILION.X - 0.6, PAVILION.Z - 0.6, PAVILION.X + 0.6, PAVILION.Z + 0.6, top + 0.4, top + 0.8, { color = rgb(255, 236, 200), finish = { material = Enum.Material.Glass }, shadow = false })
	local light = Instance.new("PointLight")
	light.Color = rgb(255, 206, 150)
	light.Brightness = 0.7
	light.Range = 16
	light.Shadows = false
	light.Parent = lamp
	local pt = WB.rect(m, "ServicePoint", PAVILION.X - 4, PAVILION.Z - 4, PAVILION.X + 4, PAVILION.Z + 4, y0, y0 + 6, { transparency = 1, collide = false, shadow = false })
	pt.CanQuery = false
	pt:SetAttribute("PlaceId", "ClubPavilion")
	pt:SetAttribute("Service", "Clubs") -- the Bicycle Club and the Running Club sign up here (later milestone)
	return m
end

local function noticeBoard(parent, at)
	local m = WB.model(parent, "NoticeBoard")
	local f = CFrame.lookAt(at, at + V(0, 0, 1)) -- faces south, toward Gateway Drive
	for _, x in { -2.9, 2.9 } do
		box(m, "Post", f, V(x - 0.3, 0, -0.3), V(x + 0.3, 7.2, 0.3), L.timber)
	end
	box(m, "Board", f, V(-2.7, 3.0, -0.2), V(2.7, 6.6, 0.2), { color = GREEN })
	box(m, "Roof", f, V(-3.4, 7.2, -0.9), V(3.4, 7.5, 0.9), { color = ROOF, finish = Build.Finish.Shingles })
	local face = box(m, "Notices", f, V(-2.5, 3.2, -0.26), V(2.5, 6.4, -0.2), { color = rgb(236, 226, 200) })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.8
	gui.Parent = face
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.FontFace = SERIF
	t.TextColor3 = rgb(40, 36, 30)
	t.TextScaled = true
	t.TextWrapped = true
	t.Text = "CLUB NOTICES\nBicycle Club: Saturday ride, 9:00 at the arch\nRunning Club: Thursday 5K, 6:30\nCommons events: ask at Town Hall"
	t.Parent = gui
	return m
end

local function drinkingFountain(parent, at)
	local m = WB.model(parent, "DrinkingFountain")
	WB.rect(m, "Pedestal", at.X - 0.7, at.Z - 0.7, at.X + 0.7, at.Z + 0.7, at.Y, at.Y + 3.0, L.stone)
	Build.part(m, "Bowl", V(0.5, 1.9, 1.9), CFrame.new(at.X, at.Y + 3.2, at.Z) * CFrame.Angles(0, 0, math.pi / 2), { color = rgb(170, 172, 176), finish = Build.Finish.Metal, shape = Enum.PartType.Cylinder })
	Build.part(m, "Spout", V(0.6, 0.2, 0.2), CFrame.new(at.X, at.Y + 3.6, at.Z), { color = rgb(170, 172, 176), finish = Build.Finish.Metal })
	return m
end

local function planter(parent, at, tree, seed)
	local m = WB.model(parent, "TreePlanter")
	local y = PLAZA.top
	WB.rect(m, "Curb", at.X - 3.4, at.Z - 3.4, at.X + 3.4, at.Z + 3.4, y, y + 1.4, L.stone)
	WB.rect(m, "Soil", at.X - 2.8, at.Z - 2.8, at.X + 2.8, at.Z + 2.8, y + 1.4, y + 1.45, L.mulch)
	local r = Random.new(seed)
	for k = 1, 8 do
		local a = k / 8 * math.pi * 2
		Scene.place(m, k % 2 == 0 and "ParkAlyssum" or "ParkCatmint", CFrame.new(at.X + math.cos(a) * 2.1, y + 1.45, at.Z + math.sin(a) * 2.1) * CFrame.Angles(0, r:NextNumber(0, 6), 0), 1.2)
	end
	WB.tree(m, tree, at.X, at.Z, 0.85, seed, y + 1.45)
	return m
end

-- (12.3 review) The plaza's sign at its Gateway Drive edge, in line with the pavilion: stone piers
-- and a framed green board, lettered on both faces, so the clubs' home reads from the street.
local function clubSign(parent, at)
	local m = WB.model(parent, "ClubSign")
	local x, y, z = at.X, at.Y, at.Z
	local ghost = { transparency = 1, collide = false, shadow = false }
	for _, s in { -1, 1 } do
		WB.rect(m, "Pier", x + s * 6.2 - 0.7, z - 0.7, x + s * 6.2 + 0.7, z + 0.7, y, y + 5.6, L.stone)
		WB.rect(m, "PierCap", x + s * 6.2 - 0.9, z - 0.9, x + s * 6.2 + 0.9, z + 0.9, y + 5.6, y + 6.0, L.stone)
	end
	WB.rect(m, "Frame", x - 5.5, z - 0.25, x + 5.5, z + 0.25, y + 1.9, y + 5.1, { color = rgb(214, 182, 110) })
	WB.rect(m, "Board", x - 5.4, z - 0.3, x + 5.4, z + 0.3, y + 2.0, y + 5.0, { color = GREEN })
	for _, s in { -1, 1 } do
		local face = s == 1 and Enum.NormalId.Back or Enum.NormalId.Front
		local z0, z1 = math.min(z + s * 0.31, z + s * 0.33), math.max(z + s * 0.31, z + s * 0.33)
		WB.signText(WB.rect(m, "Title", x - 5, z0, x + 5, z1, y + 3.3, y + 4.7, ghost), face, "CLUB PLAZA", SERIF, CREAM, 40)
		WB.signText(WB.rect(m, "Clubs", x - 5, z0, x + 5, z1, y + 2.3, y + 3.0, ghost), face, "Westbridge Cycling Club  ·  Running Club", Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Regular), rgb(214, 182, 110), 60)
	end
	return m
end

function Commons.clubPlaza()
	local m = section("ClubPlaza")
	WB.setAside(greybox("Sites/04 Club plaza"), "Commons")
	local y = PLAZA.top
	WB.rect(m, "Pavers", PLAZA.x0, PLAZA.z0, PLAZA.x1, PLAZA.z1, 0, y, L.pavers)
	-- brick bands every 20 studs and a brick border
	for x = PLAZA.x0 + 20, PLAZA.x1 - 1, 20 do
		WB.rect(m, "Band", x - 0.6, PLAZA.z0, x + 0.6, PLAZA.z1, y, y + 0.02, L.brick)
	end
	WB.rect(m, "Border", PLAZA.x0, PLAZA.z0, PLAZA.x1, PLAZA.z0 + 1.2, y, y + 0.02, L.brick)
	WB.rect(m, "Border", PLAZA.x1 - 1.2, PLAZA.z0, PLAZA.x1, PLAZA.z1, y, y + 0.02, L.brick)
	-- a gentle ramp down to the lawn along the north edge and the east edge (no step anywhere)
	local nr = Build.part(m, "EdgeRamp", V(PLAZA.x1 - PLAZA.x0, y, 3), CFrame.new((PLAZA.x0 + PLAZA.x1) / 2, y / 2, PLAZA.z0 - 1.5), { class = "WedgePart", color = L.pavers.color, finish = L.pavers.finish })
	nr.Name = "EdgeRamp"
	local er = Build.part(m, "EdgeRamp", V(PLAZA.z1 - PLAZA.z0, y, 3), CFrame.new(PLAZA.x1 + 1.5, y / 2, (PLAZA.z0 + PLAZA.z1) / 2) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = L.pavers.color, finish = L.pavers.finish })
	er.Name = "EdgeRamp"
	WB.noGrass(m, PLAZA.x0, PLAZA.z0 - 3, PLAZA.x1 + 3, PLAZA.z1)
	pavilion(m)
	-- the west square: four tree planters round a flower bed, benches facing in
	local sq = V(62, 0, -480)
	for i, d in { { -15, -11 }, { 15, -11 }, { -15, 11 }, { 15, 11 } } do
		planter(m, sq + V(d[1], 0, d[2]), i % 2 == 0 and "StoreMaple" or "StoreOak", 60 + i)
	end
	WB.bed(m, sq, { { 0, 0, 4.2 }, { 3, 2, 2.6 }, { -3, -2, 2.6 } }, 71, false, nil, y)
	for _, d in { V(0, 0, -9), V(0, 0, 9), V(-10, 0, 0), V(10, 0, 0) } do
		WB.bench(m, V(sq.X + d.X, y, sq.Z + d.Z), sq)
	end
	-- the east end: twelve bike racks in two rows, some bicycles, a fountain and the notice board
	local racks = WB.model(m, "BikeRacks")
	for i = 0, 5 do
		bikeRack(racks, V(150 + i * 5, y, -463))
		bikeRack(racks, V(150 + i * 5, y, -498))
	end
	for i, b in { { "Bicycle", 150, -463 }, { "BikeSport", 160, -463 }, { "Bicycle", 165, -498 } } do
		Scene.place(racks, b[1], CFrame.new(b[2] + 1.0, y, b[3]) * CFrame.Angles(0, i == 2 and math.pi or 0, 0))
	end
	drinkingFountain(m, V(139, y, -463))
	noticeBoard(m, V(139, y, -497))
	clubSign(m, V(PAVILION.X, y, -459.5))
	-- lamps and benches round the edge. (2026-12-24, Julie: "in the westbridge running meeting spot
	-- there are way too many lights and they need to be thinned out") The meeting spot's ten lamps,
	-- taken as one group, became five evenly spread: the plaza keeps its south-east corner's; Gateway
	-- Drive's two (CommercePark's streetscape) and the Commons loop's two light the rest. The five
	-- taken out are in ServerStorage.GreyboxReplaced.StreetLamps. docs/world/STREET_LAMPS_PLAN.md.
	local lamps = WB.model(m, "Lamps")
	for _, p in { V(186, 0, -459) } do
		WB.lamp(lamps, V(p.X, y, p.Z))
	end
	for _, b in { V(145, 0, -480), V(186, 0, -480) } do
		WB.bench(m, V(b.X, y, b.Z), V(165, 0, -480))
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Paths: Town Hall to the lake path, the boulevard to the lake and to the bandstand
----------------------------------------------------------------------------------------------------
function Commons.paths()
	local m = section("Paths")
	local function walk(name, a, b, w)
		WB.strip(m, name, a, b, w or 5, 0, PATH_TOP, L.pavers)
		WB.noGrass(m, math.min(a.X, b.X) - 3, math.min(a.Z, b.Z) - 3, math.max(a.X, b.X) + 3, math.max(a.Z, b.Z) + 3)
	end
	-- Town Hall's back door to the lake path, either side of the loop
	walk("TownHallWalk", V(-142.5, 0, -506), V(-142.5, 0, LOOP.z1 + 3))
	walk("TownHallWalk", V(-142.5, 0, LOOP.z1 - 3), V(-142.5, 0, LAKE.z1 + 3))
	-- boulevard sidewalk to the lake path, twice (with low ramps down from the sidewalk)
	for _, z in { -572, -628 } do
		walk("LakeWalk", V(-WALK - 2.2, 0, z), V(LAKE.x1 + 4, 0, z))
		local r = Build.part(m, "Ramp", V(5, 0.45, 2.2), CFrame.new(-WALK - 1.1, PATH_TOP + 0.225, z) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = L.pavers.color, finish = L.pavers.finish })
		r.Name = "Ramp"
	end
	-- boulevard sidewalk to the event lawn's gravel, on the bandstand's line
	walk("LawnWalk", V(WALK + 2.2, 0, BAND.Z + 20), V(LAWN.x0 - 4, 0, BAND.Z + 20))
	local r = Build.part(m, "Ramp", V(5, 0.45, 2.2), CFrame.new(WALK + 1.1, PATH_TOP + 0.225, BAND.Z + 20) * CFrame.Angles(0, math.pi / 2, 0), { class = "WedgePart", color = L.pavers.color, finish = L.pavers.finish })
	r.Name = "Ramp"
	-- the plaza's ramp to the loop and the lawn (at the arch)
	walk("PlazaWalk", V(ARCH_X, 0, PLAZA.z0 - 3), V(ARCH_X, 0, LOOP.z1 + 3), 8)
	walk("PlazaWalk", V(ARCH_X, 0, LOOP.z1 - 3), V(ARCH_X, 0, LAWN.z1 + 4), 8)
	return m
end

----------------------------------------------------------------------------------------------------
-- Planting: trees round the lake and lawn, flowering beds at the path ends and by the deck
----------------------------------------------------------------------------------------------------
function Commons.planting()
	local m = section("Planting")
	local trees = WB.model(m, "Trees")
	-- (the boulevard's street trees, x +/-36, come with the boulevard in 12.3b)
	for i, t in {
		-- between Town Hall and the lake (clear of the loop, the lake path and the benches)
		{ "StoreMaple", -180, -526, 0.95 }, { "StoreOak", -122, -527, 0.9 }, { "StoreBirch", -110, -524.5, 0.8 },
		{ "StoreBirch", -105, -528, 0.7 }, { "StoreMaple", -62, -526, 0.85 },
		-- the lake's north-east corner
		{ "StoreBirch", -42, -663, 0.75 },
		-- east of the event lawn (between the gravel and the loop)
		{ "StoreMaple", 188, -575, 0.85 }, { "StoreBirch", 188, -615, 0.8 }, { "StoreOak", 188, -548, 0.9 },
	} do
		WB.tree(trees, t[1], t[2], t[3], t[4], 100 + i, nil, true) -- as given: the park's own trees keep their size (Julie, 2026-12-26)
	end
	-- (12.3 review) three weeping willows at the lake's edge, standing on its widest grass shelves
	-- (north-west, east and south), clear of the rock and reed clusters, leaning over the water
	for i, w in LAKE_WILLOWS do
		WB.willow(trees, w[1], w[2], w[3], 120 + i, -0.05)
	end
	local beds = WB.model(m, "Beds")
	-- two flowering dogwoods either side of Town Hall's walk to the lake
	WB.bed(beds, V(-151, 0, -523.5), { { 0, 0, 3.0 }, { -3, 0.4, 2.2 } }, 81, false, "StoreDogwood")
	WB.bed(beds, V(-134, 0, -523.5), { { 0, 0, 3.0 }, { 3, 0.4, 2.2 } }, 82, false, "StoreDogwood")
	-- where the walks from the boulevard reach the lake path
	for i, z in { -572, -628 } do
		WB.bed(beds, V(-34.5, 0, z - 6.5), { { 0, 0, 2.4 }, { 0.3, -2.2, 1.9 } }, 90 + i, true)
		WB.bed(beds, V(-34.5, 0, z + 6.5), { { 0, 0, 2.4 }, { 0.3, 2.2, 1.9 } }, 95 + i, true)
	end
	-- either side of the bandstand steps (on the lawn)
	local front = BAND.Z + 12.5 + 3.6
	WB.bed(beds, V(BAND.X - 11, 0, front), { { 0, 0, 2.4 }, { -2.2, -1.5, 1.9 } }, 101)
	WB.bed(beds, V(BAND.X + 11, 0, front), { { 0, 0, 2.4 }, { 2.2, -1.5, 1.9 } }, 102)
	return m
end

----------------------------------------------------------------------------------------------------
-- Crossings: zebra crosswalks on all four legs of Gateway Drive and the boulevard, stop lines, and
-- the painted Commons Loop crossings over the boulevard.
----------------------------------------------------------------------------------------------------
function Commons.crossings()
	local m = section("Crossings")
	local Y = 0.2 -- road surface
	-- Gateway Drive (asphalt z -451..-419: 32 wide since the 12.3 review, for trucks) at the
	-- boulevard (asphalt x -24..24)
	WB.crosswalk(m, V(-27, 0, -451), V(-27, 0, -419), 6, Y)
	WB.crosswalk(m, V(27, 0, -451), V(27, 0, -419), 6, Y)
	WB.crosswalk(m, V(-24, 0, -459), V(24, 0, -459), 6, Y)
	WB.crosswalk(m, V(-24, 0, -411), V(24, 0, -411), 6, Y)
	WB.line(m, V(3, 0, -406.6), V(24, 0, -406.6), 0.8, L.paint, Y) -- northbound
	WB.line(m, V(-24, 0, -463.4), V(-3, 0, -463.4), 0.8, L.paint, Y) -- southbound
	WB.line(m, V(-31.4, 0, -435), V(-31.4, 0, -423.4), 0.8, L.paint, Y) -- eastbound
	WB.line(m, V(31.4, 0, -446.6), V(31.4, 0, -435), 0.8, L.paint, Y) -- westbound
	-- the loop crossings: zebra stripes plus green bike-crossing edges and stop lines
	for _, z in { LOOP.z1, LOOP.z0 } do
		WB.crosswalk(m, V(-24, 0, z), V(24, 0, z), LOOP.w + 2, Y)
		for _, dz in { -(LOOP.w / 2 + 1.4), LOOP.w / 2 + 1.4 } do
			WB.line(m, V(-24, 0, z + dz), V(24, 0, z + dz), 0.8, { color = rgb(70, 140, 92), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }, Y)
		end
		WB.line(m, V(3, 0, z + 7.5), V(24, 0, z + 7.5), 0.8, L.paint, Y)
		WB.line(m, V(-24, 0, z - 7.5), V(-3, 0, z - 7.5), 0.8, L.paint, Y)
	end
	return m
end

local SECTIONS = {
	Lake = Commons.lake,
	Loop = Commons.loop,
	EventLawn = Commons.eventLawn,
	ClubPlaza = Commons.clubPlaza,
	Paths = Commons.paths,
	Planting = Commons.planting,
	Crossings = Commons.crossings,
}

function Commons.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local fn = SECTIONS[name]
	assert(fn, "unknown section " .. tostring(name))
	local m = fn()
	return m, WB.finish(m)
end

Commons.LAKE, Commons.LOOP, Commons.LAWN, Commons.PLAZA, Commons.BAND = LAKE, LOOP, LAWN, PLAZA, BAND
return Commons
