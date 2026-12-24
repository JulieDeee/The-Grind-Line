--!nocheck
-- (Milestone 12.3c) Commerce Park infrastructure, to the approved site plan (picture 8), with the
-- roads sized for vans and box trucks (12.3 review: the game's delivery van is 8.7 studs wide and
-- 19.7 long, Config/Traffic; a box truck at the same scale is about 9.5 wide):
--   Plots       the 12.2 greybox sites 5-10 set aside (kept); new greybox markers, with labels, for
--               the seven businesses still to come (Produce distribution gets its real building);
--               later districts' greybox sites trimmed back from Commerce Way's new width; the Linear
--               Park strip opened for the Westbridge Loop; the boundary line moved off Gateway Drive.
--   Roads       Gateway Drive and Commerce Way 32 wide end to end (two 12-stud lanes, green bike
--               lanes, edge lines, a double yellow centre line); the Service Road 24 wide (two 12s)
--               and both Westbridge Loops 22 wide (two 11s), dashed centre lines and stop lines; a
--               truck turning circle (radius 22) at the Service Road's dead end; crosswalks and curb
--               ramps at the boulevard and across the Service Road.
--   Walks       Gateway Drive and Commerce Way sidewalks, the corner squares at the boulevard, and
--               driveways for the east parking aisle.
--   Aprons      the loading aprons (40+ deep, flush with the Service Road so trucks roll straight on),
--               with expansion joints and planted islands between businesses.
--   Parking     customer and staff parking on the outer sides: west lots off the Westbridge Loop,
--               east lots on a through aisle; walkways along the buildings; an accessible stall each.
--   Streetscape lamps, street trees, the Commerce Park sign and a truck-route sign on the boulevard.
-- Grind Line Test ONLY; see README.md to run: CommercePark.build("Plots") and so on, in that order.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Scene = require(script.Parent.Scene)

local CP = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local Y = 0.2 -- the road surface

local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local GREEN = rgb(30, 56, 44)
local CREAM = rgb(244, 236, 214)
local BIKE_GREEN = { color = rgb(70, 140, 92), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local APRON = { color = rgb(150, 154, 160), finish = { material = Enum.Material.Concrete } } -- a neutral grey (12.3 review: the warm clean-concrete variant read yellow in the sun)
local JOINT = { color = rgb(124, 122, 118), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local BLUE = { color = rgb(40, 92, 168), finish = { material = Enum.Material.Concrete }, collide = false, shadow = false }
local BRICK = { color = rgb(226, 196, 186), finish = Build.Finish.Brick }
local GREYBOX = { color = rgb(206, 206, 210), finish = { material = Enum.Material.SmoothPlastic } }

-- Roads: { z0, z1 } for the east-west streets, { x0, x1 } for the north-south ones (north is -Z)
local GATEWAY = { -451, -419 }
local COMMERCE = { -786, -754 }
local CROSS_Z = { { -1341, -1319 }, { -1051, -1029 }, COMMERCE, GATEWAY } -- where north-south roads stop
local LOOP_W, LOOP_E = { -594, -572 }, { 572, 594 }
local SERVICE = { x0 = -412, x1 = -388, zEnd = -856, r = 22 }
local X_CUTS = { LOOP_W, { SERVICE.x0 - 2, SERVICE.x1 + 2 }, { -32, 32 }, LOOP_E } -- paint gaps along a cross street
local WEST, EAST = { -452, SERVICE.x0 }, { SERVICE.x1, -348 } -- the apron columns either side of the Service Road
local PLOTS = { { -550, -456 }, { -650, -556 }, { -749, -656 } } -- { north, south } of each plot row
local GAPS = { { -556, -550 }, { -656, -650 } } -- between the plot rows
-- (12.3, approved with The Copper Spoon) the west lot's accessible stall by plot row, where it isn't the
-- south end: row 3's is opposite The Copper Spoon's entrance (the stall from z -710 to -701)
local ACCESSIBLE_W = { [3] = -701 }
-- The Service Road meets Gateway Drive from the north only, so Gateway's south side runs straight on
-- past it (2026-12-19, Julie's playtest: the walk and bike lane in front of the Commerce Park sign
-- were cut as if the road crossed). Its gap is filled with a piece of its own, which leaves the
-- pieces either side as they were.
local SERVICE_GAP = { SERVICE.x0, SERVICE.x1 }
local WALK_BANDS = { -- { z0, z1, on the Commerce Park side, carried past the Service Road }
	{ GATEWAY[1] - 5, GATEWAY[1], true }, { GATEWAY[2], GATEWAY[2] + 5, false, true },
	{ COMMERCE[2], COMMERCE[2] + 5, true }, { COMMERCE[1] - 5, COMMERCE[1] },
}
local WALK_X = { { LOOP_W[2], SERVICE.x0 }, { SERVICE.x1, -30 }, { 30, LOOP_E[1] } }
local AISLE = { -218, -205 } -- the east parking aisle, Gateway Drive to Commerce Way

-- (12.3f) Each business gets its own name and brand when it is built (12.3 review), so the
-- greybox labels say what it is, not a name. Built: site 31, Harvest Foods (Keystone.luau); site 32,
-- Brightwater Linen (Linen.luau); site 6, Star Laundry (Laundry.luau); site 7, The Copper Spoon Catering
-- Co. (CopperSpoon.luau).
local MARKERS = {
	{ n = 8, name = "Event equipment rental", sub = "showroom · own name to come", x0 = -348, x1 = -238, z0 = -735, z1 = -675, h = 28, accent = rgb(142, 68, 173) },
	{ n = 9, name = "Building supplies", sub = "own name to come", x0 = -560, x1 = -480, z0 = -880, z1 = -835, h = 24, accent = rgb(230, 126, 34) },
	{ n = 9, name = "Lumber yard", sub = "covered drive-through yard", x0 = -472, x1 = -424, z0 = -875, z1 = -835, h = 18, accent = rgb(230, 126, 34), open = true },
	{ n = 10, name = "Commercial logistics and warehousing", sub = "cross-dock · own name to come", x0 = -376, x1 = -230, z0 = -880, z1 = -831, h = 32, accent = rgb(192, 57, 43) },
}
-- later districts' greybox sites that reach into Commerce Way's new width
local TRIMS = { "13 Auto service and detailing", "14 Fuel station and car wash", "18 Shops and the bank branch", "22 Small business premises", "23 Office buildings", "Infill (unassigned)" }

local function root()
	local wb = workspace:FindFirstChild("Westbridge")
	if not wb then
		wb = Instance.new("Model")
		wb.Name = "Westbridge"
		wb.Parent = workspace
	end
	return wb:FindFirstChild("CommercePark") or Build.model(wb, "CommercePark", { Area = "Commerce Park" })
end

local function section(name)
	local e = root()
	local old = e:FindFirstChild(name)
	if old then old:Destroy() end
	return Build.model(e, name)
end

local function greybox(path)
	local node = workspace:FindFirstChild("WestbridgeGreybox")
	for part in string.gmatch(path, "[^/]+") do
		node = node and node:FindFirstChild(part)
	end
	return node
end

local function keptFolder(group)
	local keep = game:GetService("ServerStorage"):FindFirstChild("GreyboxReplaced")
	return keep and keep:FindFirstChild(group)
end

local function gaps(a0, a1, cuts)
	local pieces = { { a0, a1 } }
	for _, c in cuts do
		local nextp = {}
		for _, p in pieces do
			if c[2] <= p[1] or c[1] >= p[2] then
				table.insert(nextp, p)
			else
				if c[1] > p[1] then table.insert(nextp, { p[1], c[1] }) end
				if c[2] < p[2] then table.insert(nextp, { c[2], p[2] }) end
			end
		end
		pieces = nextp
	end
	return pieces
end

local function free(x, z, r, y0, y1)
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(x, (y0 + y1) / 2, z), V(r * 2, y1 - y0, r * 2)) do
		if p.Transparency < 0.99 then
			return false
		end
	end
	return true
end

-- A greybox part cut back to z0..z1 (its first size and place kept in attributes).
local function clipZ(p, z0, z1)
	if p:GetAttribute("GreyboxSize") == nil then
		p:SetAttribute("GreyboxSize", p.Size)
		p:SetAttribute("GreyboxPosition", p.Position)
	end
	p.Size = V(p.Size.X, p.Size.Y, z1 - z0)
	p.Position = V(p.Position.X, p.Position.Y, (z0 + z1) / 2)
end

-- A curb ramp on the road: from the road (0.2) up to the sidewalk (0.8), high toward `high`.
local function ramp(parent, cx, cz, width, len, high)
	local pos = V(cx, Y + 0.3, cz)
	return Build.part(parent, "CurbRamp", V(width, 0.6, len), CFrame.lookAt(pos, pos - high), { class = "WedgePart", color = L.walk.color, finish = L.walk.finish })
end

local function paintRect(parent, name, x0, z0, x1, z1, look)
	return WB.rect(parent, name, x0, z0, x1, z1, Y, Y + 0.03, look or L.paint)
end

----------------------------------------------------------------------------------------------------
-- Plots
----------------------------------------------------------------------------------------------------
function CP.plots()
	local sites = greybox("Sites")
	if not sites then return nil end
	for _, n in { "05 Produce distributor", "06 Clothing wholesaler", "07 Bicycle parts supplier", "08 Hardware warehouse", "09 Printer and sign shop", "10 Sporting goods and event rentals" } do
		WB.setAside(sites:FindFirstChild(n), "CommercePark")
	end
	local kept = keptFolder("CommercePark")
	local old = kept and kept:FindFirstChild("05 Produce distributor")
	local template = old and old:FindFirstChild("Volume") and old.Volume:FindFirstChild("Label")
	for _, mk in MARKERS do
		local id = string.format("%02d %s", mk.n, mk.name)
		local prev = sites:FindFirstChild(id)
		if prev then prev:Destroy() end
		local model = Instance.new("Model")
		model.Name = id
		local look = table.clone(GREYBOX)
		if mk.open then
			look.transparency = 0.7
			look.collide = false
		end
		local vol = WB.rect(model, "Volume", mk.x0, mk.z0, mk.x1, mk.z1, 0, mk.h, look)
		WB.rect(model, "Roof", mk.x0, mk.z0, mk.x1, mk.z1, mk.h, mk.h + 0.6, { color = mk.accent, finish = GREYBOX.finish })
		if template then
			local lab = template:Clone()
			for _, t in lab:GetDescendants() do
				if t:IsA("TextLabel") then
					t.Text = if string.match(t.Text, "^%d") then string.format("%d  %s", mk.n, mk.name) else mk.sub
				end
			end
			lab.Parent = vol
		end
		model.Parent = sites
	end
	-- later districts' sites trimmed back to 1 short of Commerce Way's sidewalks
	local mid, south, north = (COMMERCE[1] + COMMERCE[2]) / 2, COMMERCE[2] + 6, COMMERCE[1] - 6
	for _, n in TRIMS do
		local s = sites:FindFirstChild(n)
		for _, p in (s and s:GetDescendants() or {}) do
			if p:IsA("BasePart") then
				local z0, z1 = p.Position.Z - p.Size.Z / 2, p.Position.Z + p.Size.Z / 2
				if p.Position.Z > mid and z0 < south and z1 > south then
					clipZ(p, south, z1)
				elseif p.Position.Z < mid and z1 > north and z0 < north then
					clipZ(p, z0, north)
				end
			end
		end
	end
	local d = greybox("Districts")
	if d then
		-- the Linear Park strip (a raised greybox film) opened where the Westbridge Loop crosses it
		local lp = d:FindFirstChild("Linear Park buffer")
		if lp and lp.Size.X > 399 then
			for i, r in { { -600, LOOP_W[1] }, { LOOP_W[2], -200 } } do
				local piece = lp:Clone()
				if i == 1 then piece:ClearAllChildren() end
				piece.Size = V(r[2] - r[1], lp.Size.Y, lp.Size.Z)
				piece.Position = V((r[1] + r[2]) / 2, lp.Position.Y, lp.Position.Z)
				piece.Parent = d
			end
			WB.setAside(lp, "CommercePark")
		end
		-- the greenbelt boundary line moved off Gateway Drive's new width, beside its south sidewalk
		for _, b in d:GetChildren() do
			if b.Name == "Boundary" and math.abs(b.Position.Z + 419.5) < 0.6 then
				b:SetAttribute("GreyboxPosition", b.Position)
				b.Position = V(b.Position.X, b.Position.Y, GATEWAY[2] + 5.5)
			end
		end
	end
	return nil
end

----------------------------------------------------------------------------------------------------
-- Roads
----------------------------------------------------------------------------------------------------
local function major(parent, name, z, southThrough)
	local z0, z1 = z[1], z[2]
	local m = WB.model(parent, name)
	WB.rect(m, "Asphalt", LOOP_W[1], z0, LOOP_E[2], z1, 0, Y, L.asphalt)
	local zc = (z0 + z1) / 2
	for _, p in gaps(LOOP_W[1], LOOP_E[2], X_CUTS) do
		local a, b = p[1], p[2]
		WB.rect(m, "BikeLane", a, z0, b, z0 + 4, Y, Y + 0.02, BIKE_GREEN)
		WB.rect(m, "BikeLane", a, z1 - 4, b, z1, Y, Y + 0.02, BIKE_GREEN)
		paintRect(m, "EdgeLine", a, z0 + 4.02, b, z0 + 4.38)
		paintRect(m, "EdgeLine", a, z1 - 4.38, b, z1 - 4.02)
		paintRect(m, "CenterLine", a, zc - 0.55, b, zc - 0.25, L.yellow)
		paintRect(m, "CenterLine", a, zc + 0.25, b, zc + 0.55, L.yellow)
	end
	if southThrough then
		-- the south (eastbound) bike lane and edge line carried past the Service Road's end, solid:
		-- nothing turns across them there
		local a, b = X_CUTS[2][1], X_CUTS[2][2]
		WB.rect(m, "BikeLane", a, z1 - 4, b, z1, Y, Y + 0.02, BIKE_GREEN)
		paintRect(m, "EdgeLine", a, z1 - 4.38, b, z1 - 4.02)
	end
	return m
end

local function minor(parent, name, x0, x1, pieces, step, clearTo)
	local m = WB.model(parent, name)
	local xc = (x0 + x1) / 2
	for _, p in pieces do
		WB.rect(m, "Asphalt", x0, p[1], x1, p[2], 0, Y, L.asphalt)
		for z = math.max(p[1], clearTo or -math.huge) + 9, p[2] - 15, step do
			paintRect(m, "CenterDash", xc - 0.15, z, xc + 0.15, z + 6, L.yellow)
		end
	end
	return m
end

function CP.roads()
	local m = section("Roads")
	for _, path in { "Roads/Gateway Drive", "Roads/Commerce Way", "Roads/Commerce Park Service Road", "Roads/Westbridge Loop (west)", "Roads/Westbridge Loop (east)" } do
		local g = greybox(path)
		if g then
			for _, p in g:GetChildren() do
				if p:IsA("BasePart") and (p.Name == "Asphalt" or p.Name == "BikeLane") then
					WB.setAside(p, "CommercePark")
				end
			end
		end
	end
	major(m, "GatewayDrive", GATEWAY, true)
	major(m, "CommerceWay", COMMERCE)
	local circle = V((SERVICE.x0 + SERVICE.x1) / 2, 0, SERVICE.zEnd)
	local service = minor(m, "ServiceRoad", SERVICE.x0, SERVICE.x1, gaps(SERVICE.zEnd, GATEWAY[1], CROSS_Z), 12, SERVICE.zEnd + SERVICE.r)
	for _, side in { { "LoopWest", LOOP_W, LOOP_W[1], -588 }, { "LoopEast", LOOP_E, 588, LOOP_E[2] } } do
		local lp = minor(m, side[1], side[2][1], side[2][2], gaps(-1341, GATEWAY[1], CROSS_Z), 20)
		-- the widening's outer strip through the greybox Market Street and North Avenue crossings
		for _, z in { CROSS_Z[1], CROSS_Z[2] } do
			WB.rect(lp, "Asphalt", side[3], z[1], side[4], z[2], 0, Y, L.asphalt)
		end
	end
	-- the truck turning circle at the dead end, round a planted island
	WB.disc(service, "TurningCircle", circle, SERVICE.r, 0, Y + 0.02, L.asphalt)
	WB.disc(service, "IslandCurb", circle, 6, 0, 0.7, L.walk)
	WB.disc(service, "IslandLawn", circle, 5.5, 0.7, 0.76, L.lawn)
	WB.tree(service, "StoreMaple", circle.X, circle.Z, 0.45, 777, 0.76)
	-- stop lines: the Service Road 1.4 short of its crosswalks, the loops 1.4 short of the cross street
	local stops = WB.model(m, "StopLines")
	for _, s in {
		{ SERVICE.x0, circle.X, GATEWAY[1] - 6.4 }, { circle.X, SERVICE.x1, COMMERCE[2] + 6.4 }, { SERVICE.x0, circle.X, COMMERCE[1] - 6.4 },
		{ LOOP_W[1], -583, GATEWAY[1] - 1.4 }, { -583, LOOP_W[2], COMMERCE[2] + 1.4 }, { LOOP_W[1], -583, COMMERCE[1] - 1.4 },
		{ LOOP_E[1], 583, GATEWAY[1] - 1.4 }, { 583, LOOP_E[2], COMMERCE[2] + 1.4 }, { LOOP_E[1], 583, COMMERCE[1] - 1.4 },
	} do
		paintRect(stops, "StopLine", s[1], s[3] - 0.4, s[2], s[3] + 0.4)
	end
	-- crosswalks: over the Service Road on the sidewalk lines; Commerce Way at the boulevard
	local cw = WB.model(m, "Crossings")
	for _, z in { GATEWAY[1] - 2.5, COMMERCE[2] + 2.5, COMMERCE[1] - 2.5 } do
		WB.crosswalk(cw, V(SERVICE.x0 + 2.5, 0, z), V(SERVICE.x1 - 2.5, 0, z), 5, Y)
		ramp(cw, SERVICE.x0 + 1.25, z, 5, 2.5, V(-1, 0, 0))
		ramp(cw, SERVICE.x1 - 1.25, z, 5, 2.5, V(1, 0, 0))
	end
	local c0, c1 = COMMERCE[1], COMMERCE[2]
	local cm = (c0 + c1) / 2
	for _, s in { -1, 1 } do
		WB.crosswalk(cw, V(s * 27, 0, c0), V(s * 27, 0, c1), 6, Y)
	end
	WB.crosswalk(cw, V(-24, 0, c0 - 8), V(24, 0, c0 - 8), 6, Y)
	WB.crosswalk(cw, V(-24, 0, c1 + 8), V(24, 0, c1 + 8), 6, Y)
	WB.line(cw, V(3, 0, c1 + 12.4), V(24, 0, c1 + 12.4), 0.8, L.paint, Y) -- northbound
	WB.line(cw, V(-24, 0, c0 - 12.4), V(-3, 0, c0 - 12.4), 0.8, L.paint, Y) -- southbound
	WB.line(cw, V(-31.4, 0, cm), V(-31.4, 0, c1 - 4.4), 0.8, L.paint, Y) -- eastbound
	WB.line(cw, V(31.4, 0, c0 + 4.4), V(31.4, 0, cm), 0.8, L.paint, Y) -- westbound
	-- curb ramps at both ends of every boulevard crosswalk (Gateway Drive's and Commerce Way's)
	for _, z in { GATEWAY, COMMERCE } do
		for _, s in { -1, 1 } do
			ramp(cw, s * 27, z[1] + 1.25, 6, 2.5, V(0, 0, -1))
			ramp(cw, s * 27, z[2] - 1.25, 6, 2.5, V(0, 0, 1))
			ramp(cw, s * 22.75, z[1] - 8, 6, 2.5, V(s, 0, 0))
			ramp(cw, s * 22.75, z[2] + 8, 6, 2.5, V(s, 0, 0))
		end
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Walks
----------------------------------------------------------------------------------------------------
function CP.walks()
	local m = section("Walks")
	for _, path in { "Roads/Gateway Drive", "Roads/Commerce Way" } do
		local g = greybox(path)
		if g then
			for _, p in g:GetChildren() do
				if p:IsA("BasePart") and p.Name == "Sidewalk" then WB.setAside(p, "CommercePark") end
			end
		end
	end
	for _, band in WALK_BANDS do
		local z0, z1, driveway = band[1], band[2], band[3]
		for _, xr in WALK_X do
			local pieces = { xr }
			if driveway and xr[1] < AISLE[1] and xr[2] > AISLE[2] then
				pieces = { { xr[1], AISLE[1] - 2 }, { AISLE[2] + 2, xr[2] } }
			end
			for _, p in pieces do
				WB.rect(m, "Sidewalk", p[1], z0, p[2], z1, 0, 0.8, L.walk)
			end
		end
		if band[4] then WB.rect(m, "Sidewalk", SERVICE_GAP[1], z0, SERVICE_GAP[2], z1, 0, 0.8, L.walk) end
		if driveway then
			WB.rect(m, "Driveway", AISLE[1] - 2, z0, AISLE[2] + 2, z1, 0, Y, L.walk)
			ramp(m, AISLE[1] - 1, (z0 + z1) / 2, z1 - z0, 2, V(-1, 0, 0))
			ramp(m, AISLE[2] + 1, (z0 + z1) / 2, z1 - z0, 2, V(1, 0, 0))
		end
		-- the corner squares at the boulevard
		for _, s in { -1, 1 } do
			WB.rect(m, "Corner", math.min(s * 24, s * 30), z0, math.max(s * 24, s * 30), z1, 0, 0.8, L.walk)
		end
	end
	return m
end

----------------------------------------------------------------------------------------------------
-- Aprons
----------------------------------------------------------------------------------------------------
local function apron(parent, x0, z0, x1, z1)
	local a = WB.model(parent, "Apron")
	WB.rect(a, "Slab", x0, z0, x1, z1, 0, Y, APRON)
	for x = x0 + 20, x1 - 4, 20 do WB.rect(a, "Joint", x - 0.08, z0, x + 0.08, z1, Y, Y + 0.012, JOINT) end
	for z = z0 + 20, z1 - 4, 20 do WB.rect(a, "Joint", x0, z - 0.08, x1, z + 0.08, Y, Y + 0.012, JOINT) end
	return a
end

local function island(parent, x0, z0, x1, z1, seed, tree)
	local i = WB.model(parent, "Island")
	WB.rect(i, "Curb", x0, z0, x1, z1, 0, 0.65, L.walk)
	WB.rect(i, "Lawn", x0 + 0.5, z0 + 0.5, x1 - 0.5, z1 - 0.5, 0.65, 0.72, L.lawn)
	local r = Random.new(seed)
	local cx = (x0 + x1) / 2
	if tree then WB.tree(i, "StoreMaple", cx, (z0 + z1) / 2, 0.45, seed, 0.72) end -- small: parked cars stay clear
	for x = x0 + 3, x1 - 2.5, 6 do
		if not tree or math.abs(x - cx) > 3.5 then
			Scene.place(i, "Boxwood", CFrame.new(x, 0.72, (z0 + z1) / 2) * CFrame.Angles(0, r:NextNumber(0, 6.28), 0), r:NextNumber(0.9, 1.1))
		end
	end
	return i
end

function CP.aprons()
	local m = section("Aprons")
	for _, col in { WEST, EAST } do
		for _, p in PLOTS do apron(m, col[1], p[1], col[2], p[2]) end
		for k, g in GAPS do island(m, col[1], g[1], col[2], g[2], 20 + k + (col == EAST and 10 or 0), false) end
	end
	apron(m, LOOP_W[2], -835, SERVICE.x0, COMMERCE[1] - 5) -- 9 Building supplies and its lumber yard
	apron(m, SERVICE.x1, -831, -205, COMMERCE[1] - 5) -- 10 Logistics: its docks face Commerce Way
	return m
end

----------------------------------------------------------------------------------------------------
-- Parking
----------------------------------------------------------------------------------------------------
-- (12.3 review) The white wheelchair symbol painted in an accessible stall, centred at (x, z), its top
-- towards `up` (a unit vector along the ground, away from the driver pulling in): the wheel (a white
-- ring), then the head, back, seat, leg and arm painted over it.
local function wheelchairSymbol(parent, x, z, up)
	local m = WB.model(parent, "WheelchairSymbol")
	local s = 1.2
	local right = V(-up.Z, 0, up.X)
	local function at(u, v) return V(x, 0, z) + up * (u * s) + right * (v * s) end
	WB.disc(m, "Wheel", at(-0.9, -0.1), 1.75 * s, Y, Y + 0.04, L.paint)
	WB.disc(m, "WheelHole", at(-0.9, -0.1), 1.3 * s, Y, Y + 0.06, BLUE)
	WB.disc(m, "Head", at(2.6, -0.5), 0.5 * s, Y, Y + 0.08, L.paint)
	WB.strip(m, "Back", at(1.8, -0.75), at(-0.5, -0.45), 0.55 * s, Y, Y + 0.08, L.paint)
	WB.strip(m, "Seat", at(-0.5, -0.7), at(-0.5, 1.2), 0.55 * s, Y, Y + 0.08, L.paint)
	WB.strip(m, "Leg", at(-0.5, 1.0), at(-2.2, 1.7), 0.5 * s, Y, Y + 0.08, L.paint)
	WB.strip(m, "Arm", at(1.1, -0.6), at(1.1, 0.8), 0.45 * s, Y, Y + 0.08, L.paint)
	return m
end

local function stalls(parent, x0, x1, zn, zs, upX, acc)
	-- perpendicular stalls 9 wide from the south end; the first is the accessible stall (or the one
	-- whose south line is `acc`), with the symbol facing drivers pulling in (upX: +1 when they drive
	-- in towards +X)
	local k = 1
	while zs - 9 * k > zn + 3 do
		paintRect(parent, "StallLine", x0, zs - 9 * k - 0.15, x1, zs - 9 * k + 0.15)
		k += 1
	end
	local a = acc or zs
	WB.rect(parent, "AccessibleStall", x0, a - 8.85, x1, a - 0.15, Y, Y + 0.02, BLUE)
	wheelchairSymbol(parent, (x0 + x1) / 2, a - 4.5, V(upX, 0, 0))
end

local function accessibleSign(parent, x, z)
	-- (2026-12-20, Julie's playtest section 5) the sign 0.3 thick, so the 0.24 post sits inside it,
	-- and the post ends under its top: it shows only below the sign, never on either face
	WB.rect(parent, "SignPost", x - 0.12, z - 0.12, x + 0.12, z + 0.12, 0.8, 5.9, L.metal)
	local b = WB.rect(parent, "AccessibleSign", x - 0.15, z - 0.9, x + 0.15, z + 0.9, 4.0, 6.0, { color = rgb(40, 92, 168) })
	for _, f in { Enum.NormalId.Left, Enum.NormalId.Right } do
		WB.signText(b, f, "ACCESSIBLE\nPARKING", SERIF, rgb(255, 255, 255), 40)
	end
end

function CP.parking()
	local m = section("Parking")
	-- west lots: head-in stalls straight off the Westbridge Loop, a walkway along the buildings
	local west = WB.model(m, "West")
	for k, p in PLOTS do
		WB.rect(west, "Lot", LOOP_W[2], p[1], -556, p[2], 0, Y, L.asphalt)
		-- (Level 12, 2026-12-24, agreed with Transportation & Logistics) the lines 15.8 long (they were
		-- 14), the library cars' length, from just off the Loop's edge to just short of the kerb; the
		-- symbol stays at the stall's middle (x -564)
		stalls(west, LOOP_W[2] + 0.1, -556.1, p[1], p[2], 1, ACCESSIBLE_W[k])
		accessibleSign(west, -555.7, (ACCESSIBLE_W[k] or p[2]) - 4.5)
	end
	WB.rect(west, "Walkway", -556, PLOTS[3][1], -552, PLOTS[1][2], 0, 0.8, L.walk)
	for k, g in GAPS do island(west, LOOP_W[2], g[1], -556, g[2], 40 + k, true) end
	-- east lots: stalls on a through aisle from Gateway Drive to Commerce Way
	local east = WB.model(m, "East")
	WB.rect(east, "Aisle", AISLE[1], PLOTS[3][1], AISLE[2], PLOTS[1][2], 0, Y, L.asphalt)
	for _, p in PLOTS do
		WB.rect(east, "Lot", -234, p[1], AISLE[1], p[2], 0, Y, L.asphalt)
		stalls(east, -233, AISLE[1] - 1, p[1], p[2], -1)
		accessibleSign(east, -234.3, p[2] - 4.5)
	end
	WB.rect(east, "Walkway", -238, PLOTS[3][1], -234, PLOTS[1][2], 0, 0.8, L.walk)
	for k, g in GAPS do island(east, -234, g[1], AISLE[1], g[2], 50 + k, true) end
	return m
end

----------------------------------------------------------------------------------------------------
-- Streetscape
----------------------------------------------------------------------------------------------------
function CP.streetscape()
	local m = section("Streetscape")
	-- the Commerce Park sign, across Gateway Drive from the Service Road, read from both directions
	local sign = WB.model(m, "CommerceParkSign")
	local sx, sz = (SERVICE.x0 + SERVICE.x1) / 2, GATEWAY[2] + 15
	WB.rect(sign, "Base", sx - 1.2, sz - 7, sx + 1.2, sz + 7, 0, 1.6, BRICK)
	WB.rect(sign, "BaseCap", sx - 1.5, sz - 7.3, sx + 1.5, sz + 7.3, 1.6, 2.0, L.stone)
	local title = WB.rect(sign, "Title", sx - 0.3, sz - 6.5, sx + 0.3, sz + 6.5, 5.6, 7.8, { color = GREEN })
	local list = WB.rect(sign, "Directory", sx - 0.3, sz - 6.5, sx + 0.3, sz + 6.5, 2.0, 5.6, { color = GREEN })
	WB.rect(sign, "Cap", sx - 0.5, sz - 6.8, sx + 0.5, sz + 6.8, 7.8, 8.2, L.stone)
	for _, f in { Enum.NormalId.Left, Enum.NormalId.Right } do
		WB.signText(title, f, "COMMERCE PARK", SERIF, CREAM, 40)
		WB.signText(list, f, "Deliveries: Service Road\nProduce · Foods · Catering · Building Supply\nLaundry · Linen · Event Rentals · Logistics", SERIF, CREAM, 40)
	end
	-- the truck route, for traffic arriving over the bridge (on the boulevard's west sidewalk)
	local tr = WB.model(m, "TruckRouteSign")
	local tx, tz = -29.9, GATEWAY[2] + 25
	WB.rect(tr, "Post", tx - 0.12, tz - 0.12, tx + 0.12, tz + 0.12, 0.8, 8.4, L.metal)
	local board = WB.rect(tr, "Board", tx - 2, tz + 0.12, tx + 2, tz + 0.24, 5.8, 8.2, { color = GREEN })
	WB.rect(tr, "Frame", tx - 2.08, tz + 0.1, tx + 2.08, tz + 0.2, 5.72, 8.28, { color = CREAM })
	WB.signText(board, Enum.NormalId.Back, "TRUCK ROUTE\nCommerce Park\nnext left", SERIF, CREAM, 40)
	-- lamps along the sidewalks (curb side), about every 80. (2026-12-24, Julie: "can we move the
	-- ones that are on the sidewalk but have grass near them into the grass?") The walk's spot still
	-- decides which lamps there are; where the walk has grass behind it, the lamp stands 1.25 into
	-- that grass instead (`gz`, the row in one line). `grass` lists those lamps by x: the shift along
	-- the walk that clears a street tree's low crown, and the grass's height where it isn't 0 (Lakeside
	-- Event Rentals' front lawn). The rest stay on the walk: paving behind them, a street maple's crown
	-- over every spot within 8 either way (Gateway -172 and 372, Commerce Way north -532), the Town
	-- Hall lawn (Mrs. Bennett's mowing, Gateway north -52) or a greybox block still to be built
	-- (Commerce Way -132 and -52, both sides). docs/world/STREET_LAMPS_PLAN.md.
	local lamps = WB.model(m, "Lamps")
	local BACK = 5 + 1.25 -- the walks are 5 deep (WALK_BANDS)
	local function lampRow(z, x0, x1, gz, grass)
		for x = x0, x1, 80 do
			if math.abs(x - sx) > 14 and math.abs(x - (AISLE[1] + AISLE[2]) / 2) > 10 and free(x, z, 1.2, 1.0, 6) then
				local g = grass and grass[x]
				if g then
					WB.lamp(lamps, V(x + g[1], g[2] or 0, gz))
				else
					WB.lamp(lamps, V(x, 0.8, z))
				end
			end
		end
	end
	lampRow(GATEWAY[1] - 0.7, -532, -52, GATEWAY[1] - BACK, { [-292] = { 0 } })
	lampRow(GATEWAY[1] - 0.7, 52, 172) -- the Commons club plaza behind them
	lampRow(GATEWAY[2] + 0.7, -572, -52, GATEWAY[2] + BACK, { [-572] = { 0 }, [-492] = { -2 }, [-332] = { -4 }, [-252] = { 0 }, [-92] = { 0 } })
	lampRow(GATEWAY[2] + 0.7, 52, 572, GATEWAY[2] + BACK, { [52] = { 0 }, [132] = { 0 }, [212] = { 0 }, [292] = { -8 }, [452] = { 0 }, [532] = { 0 } })
	lampRow(COMMERCE[2] + 0.7, -532, -52, COMMERCE[2] + BACK, { [-532] = { -6 }, [-452] = { -4 }, [-292] = { 6, 0.3 } })
	lampRow(COMMERCE[1] - 0.7, -532, -52, COMMERCE[1] - BACK, { [-372] = { 0 } })
	for _, g in GAPS do
		local z = (g[1] + g[2]) / 2
		WB.lamp(lamps, V(SERVICE.x0 - 2, 0.65, z))
		WB.lamp(lamps, V(SERVICE.x1 + 2, 0.65, z))
	end
	-- street trees: along Gateway Drive's greenbelt side, and between the east lots and the Commons
	local trees = WB.model(m, "StreetTrees")
	local k = 0
	local function plant(x, z, s)
		if free(x, z, 2.5, 0.35, 5) then
			k += 1
			local maple = k % 2 == 0
			WB.tree(trees, maple and "StoreMaple" or "StoreOak", x, z, (maple and 0.95 or 0.85) * (s or 1), 600 + k)
		end
	end
	for _, r in { { -556, -44 }, { 108, 556 } } do
		for x = r[1], r[2], 32 do plant(x, GATEWAY[2] + 15) end -- set back so the canopies clear the bike lane
	end
	for z = -472, -740, -36 do -- oaks: their upright crowns clear cars in the aisle
		if free(-199, z, 2.5, 0.35, 5) then WB.tree(trees, "StoreOak", -199, z, 0.8, 700 - z) end
	end
	return m
end

local SECTIONS = {
	Plots = CP.plots,
	Roads = CP.roads,
	Walks = CP.walks,
	Aprons = CP.aprons,
	Parking = CP.parking,
	Streetscape = CP.streetscape,
}

function CP.build(name)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local fn = SECTIONS[name]
	assert(fn, "unknown section " .. tostring(name))
	local m = fn()
	return m, m and WB.finish(m) or 0
end

return CP
