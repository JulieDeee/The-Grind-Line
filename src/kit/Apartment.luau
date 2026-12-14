--!strict
-- Maplewood Apartments, the player's building: two stories of sage lap siding with white trim, a
-- side-gabled roof with a small front gable over the middle, a band between the floors, a
-- gabled entrance porch three steps up, the building sign, window boxes and flower beds.
--
-- Downstairs it is split down the middle into two studios with their front doors side by side
-- under the porch: 1A, the player's, on the west (left from the street) and 2A, Mr. Davis's, on
-- the east, the same studio mirrored. Their insides (floor, furniture, furniture slots, lights and
-- spawn) come from the map (tools/build-map.luau "Apartment", GREYBOX_APARTMENT = false); this
-- building fits around them: same footprint, the floor at FLOOR, the ceiling at UP, the wall
-- between them here. 2A's house cleaning site is here too (Unit2A).
--
-- Upstairs are apartments 1B (west, over 1A) and 2B (east, over 2A): furnished living rooms
-- reached by a wooden stair up the back wall to a back door. Their doors open into the rooms,
-- not the small hall.
--
-- Rebuild in Studio (Edit mode), then save the place:
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Apartment).build(); kit:Destroy()

local Workspace = game:GetService("Workspace")

local Build = require(script.Parent.Build)
local Home = require(script.Parent.Home)
local Pieces = require(script.Parent.Pieces)
local Scene = require(script.Parent.Scene)
local Storefront = require(script.Parent.Storefront)

local Apartment = {}

local P = Build.Palette
local F = Build.Finish
local box = Build.box
local V = Vector3.new

-- Matches the map's APT, DOOR and DOOR_2A: x -98 to -42, z -62 to -26, the wall between the
-- studios at x -70, their doors at x -74 (1A) and -66 (2A) facing the street. Each doorway spans a
-- whole 4-stud cell of the walking-route grid (PathfindingService), or the job guide finds no way
-- out of the studio: keep DOOR_X a multiple of 4 from a grid line.
local CENTER = V(-70, 0, -44)
local DOOR_X = 4 -- each front door's distance from the middle (1A west, 2A east)
local PORCH_W = 16.8 -- its columns clear both door frames
local FRONT_NEAR, FRONT_FAR = 14, 21 -- the front windows either side (clear of the unit numbers)
local PLAZA = 0.8 -- the paving in front (the map's plaza, from the wall out 4 studs)
local FLOOR = 2.4 -- the studio floor (APT.floor)
local UP = 15.6 -- the studio ceiling and the upstairs floor (APT.height)
local UPPER_Y = 18.4 -- upstairs window sills
local GROUND_Y = 5.4 -- ground floor window sills
local TOP = UP + 0.5 -- the upstairs floor (hardwood laid on the studio ceiling)
local CEIL = TOP + 10 -- the upstairs ceiling
local IZ_UP = 18 - 1 -- the upstairs room reaches this far front and back (inside the walls)

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function win(x: number, y: number, w: number, h: number): Home.Opening
	return { kind = "window", x = x, y = y, w = w, h = h, shutters = false }
end

local function upper(x: number): Home.Opening
	return win(x, UPPER_Y, 4.4, 6.0)
end

Apartment.Plan = {
	hw = 28,
	hd = 18,
	floor0 = FLOOR,
	wallTop = 29,
	roof = { side = true, pitch = 38, eave = 1.2, rake = 1.0 },
	front = {
		{ kind = "door", x = -DOOR_X, y = FLOOR, w = 4.2, h = 8.4 }, -- 1A
		{ kind = "door", x = DOOR_X, y = FLOOR, w = 4.2, h = 8.4 }, -- 2A
		win(-FRONT_FAR, GROUND_Y, 4.4, 6.6),
		win(-FRONT_NEAR, GROUND_Y, 4.4, 6.6),
		win(FRONT_NEAR, GROUND_Y, 4.4, 6.6),
		win(FRONT_FAR, GROUND_Y, 4.4, 6.6),
		upper(-FRONT_FAR),
		upper(-FRONT_NEAR),
		win(-2.35, UPPER_Y, 4.3, 6.0), -- the pair over the porch
		win(2.35, UPPER_Y, 4.3, 6.0),
		upper(FRONT_NEAR),
		upper(FRONT_FAR),
	},
	back = {
		win(-6.6, FLOOR + 4, 4.4, 6), -- one each for 1A and 2A, between the desk and kitchenette
		win(6.6, FLOOR + 4, 4.4, 6),
		upper(-19.5),
		upper(-9),
		upper(9),
		upper(19.5),
		{ kind = "door", x = 0, y = TOP, w = 4.2, h = 7.6 }, -- upstairs, from the outside stair (wide
		-- enough to cover a whole cell of the walking-route grid, or no route climbs the stair)
	},
	-- one upstairs window on each end wall, toward the front: the back half of each end wall holds
	-- the kitchenette (1B's on the west, SideWallA; 2B's on the east, SideWallB)
	sides = { upper(8) },
	sidesB = { upper(-8) },
	inside = rgb(214, 204, 188), -- the studio's wall color
} :: Home.Plan

Apartment.Colors = Home.Colors.Sage

-- The gabled entrance porch over both front doors: a stoop three steps up, two columns, a little
-- pediment roof and a light, with each unit's number beside its door. Front face frame (z out
-- from the wall).
local function porch(m: Instance, f: CFrame, c: Home.Colors)
	local p = Build.model(m, "Porch")
	local w, depth = PORCH_W, 2.3
	local x0, x1 = -w / 2, w / 2
	local brick = { color = Color3.new(1, 1, 1), finish = F.Brick }
	box(p, "StoopBase", f, V(x0, PLAZA - 0.3, 0), V(x1, FLOOR - 0.25, depth), brick)
	box(p, "StoopDeck", f, V(x0 - 0.1, FLOOR - 0.25, 0), V(x1 + 0.1, FLOOR, depth + 0.1), {
		color = P.Concrete,
		finish = F.Concrete,
	})
	local steps = 3
	local rise = (FLOOR - PLAZA) / steps
	for i = 1, steps - 1 do -- the last rise ends on the plaza
		box(p, "Step", f, V(x0 + 1, PLAZA - 0.3, depth), V(x1 - 1, FLOOR - i * rise, depth + i * 0.55), brick)
	end
	-- columns, beam and ceiling
	local colH = 8.9
	local beamY = FLOOR + colH
	for _, x in { x0 + 0.6, x1 - 0.6 } do
		Pieces.column(p, f * CFrame.new(x, FLOOR, depth - 0.6), colH, c.trim)
	end
	box(p, "Beam", f, V(x0 - 0.1, beamY, depth - 1.2), V(x1 + 0.1, beamY + 0.9, depth), { color = c.trim })
	for _, x in { x0 - 0.1, x1 - 0.5 } do
		box(p, "SideBeam", f, V(x, beamY, 0), V(x + 0.6, beamY + 0.9, depth), { color = c.trim })
	end
	box(p, "Ceiling", f, V(x0, beamY + 0.8, 0), V(x1, beamY + 0.9, depth), {
		color = P.PorchCeiling,
		collide = false,
	})
	Pieces.gableRoof(p, f * CFrame.new(0, beamY + 0.9, (depth + 0.6) / 2), {
		halfW = w / 2 + 0.3,
		length = depth + 0.6,
		pitch = 36,
		eave = 0.35,
		rake = 0.35,
		thick = 0.45,
		roof = c.roof,
		trim = c.trim,
		gable = c.trim,
		gableDepth = 0.3,
	})
	local lamp = Build.part(
		p,
		"PorchLight",
		V(0.2, 1.1, 1.1),
		f * CFrame.new(0, beamY + 0.7, depth / 2) * CFrame.Angles(0, 0, math.rad(90)),
		{
			color = rgb(255, 244, 220),
			finish = { material = Enum.Material.Neon },
			shape = Enum.PartType.Cylinder,
			collide = false,
			shadow = false,
		}
	)
	local glow = Instance.new("PointLight")
	glow.Color = rgb(255, 214, 160)
	glow.Brightness = 0.8
	glow.Range = 14
	glow.Shadows = false
	glow.Parent = lamp
	-- unit numbers: a small black plaque each side of the porch, by its door
	for _, u in { { x0 - 1.2, "1A" }, { x1 + 1.2, "2A" } } do
		Storefront.sign(m, f, u[1], FLOOR + 4.6, 1.8, 1.6, {
			text = u[2],
			board = rgb(30, 32, 34),
			frame = rgb(30, 32, 34),
			ink = rgb(250, 250, 248),
			font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
		})
	end
end

-- A raised bed on the plaza against the front wall: stone border, mulch, boxwood and flowers.
local function bed(m: Instance, f: CFrame, x0: number, x1: number, seed: number)
	local b = Build.model(m, "FlowerBed")
	local depth = 3.2
	local top = PLAZA + 0.5
	box(b, "Mulch", f, V(x0, PLAZA, 0), V(x1, top, depth), { color = P.Mulch, finish = F.Mulch })
	local stone = { color = rgb(198, 164, 124), finish = { material = Enum.Material.Cobblestone } }
	local e = 0.4
	Build.merge(b, "Border", {
		box(nil, "Edging", f, V(x0 - e, PLAZA, depth), V(x1 + e, top + 0.25, depth + e), stone),
		box(nil, "Edging", f, V(x0 - e, PLAZA, 0), V(x0, top + 0.25, depth), stone),
		box(nil, "Edging", f, V(x1, PLAZA, 0), V(x1 + e, top + 0.25, depth), stone),
	}, true)
	local rng = Random.new(seed)
	-- boxwood at the ends and between the windows, flowers in two rows in front
	local inner = if x0 < 0 then x1 else x0
	local outer = if x0 < 0 then x0 else x1
	local dir = if x0 < 0 then -1 else 1
	for _, d in { 1.8, 11.5, math.abs(outer - inner) - 1.6 } do
		Scene.place(
			b,
			"Boxwood",
			f * CFrame.new(inner + dir * d, top, 1.4) * CFrame.Angles(0, rng:NextNumber(0, 6), 0),
			1.0
		)
	end
	Scene.place(b, "Hydrangea", f * CFrame.new(inner + dir * 6.6, top, 1.3), 0.9)
	local kinds = { "Petunias", "Alyssum", "Cosmos", "Daisies", "Petunias", "Geraniums" }
	local n = 0
	for x = math.min(x0, x1) + 0.9, math.max(x0, x1) - 0.9, 1.5 do
		n += 1
		Scene.place(
			b,
			kinds[(n + seed) % #kinds + 1],
			f * CFrame.new(x, top, 2.5) * CFrame.Angles(0, rng:NextNumber(0, 6), 0),
			rng:NextNumber(0.75, 0.95)
		)
	end
	return b
end

-- Upstairs: apartments 1B (west) and 2B (east), reached by a wooden stair up the back wall to a
-- landing at the back door. A short hall runs in from the back door between the two units' doors;
-- each unit is one open room with a living room by the front windows. The living room furniture
-- goes in placeholders (PropService fits the realistic meshes when the server starts), and the
-- unit's "LivingArea" part marks the floor house cleaning works on (JobService).
local WOOD = rgb(132, 96, 64)
local WOOD_DARK = rgb(96, 68, 46)

local BIG = 1.5 -- upstairs furniture, times the size it was generated at

-- A placeholder for a prop (Config/Props, at the size it was generated), standing on the upstairs
-- floor at (x, z), its front facing `face`. `dusty`: the height of its top, which house cleaning
-- dusts.
local function furniture(
	parent: Instance,
	origin: CFrame,
	name: string,
	size: Vector3,
	x: number,
	z: number,
	face: Vector3,
	dusty: number?
)
	local at = origin * Vector3.new(x, TOP + size.Y / 2, z)
	local look = origin:VectorToWorldSpace(face)
	local p = Build.part(parent, name, size, CFrame.lookAt(at, at + look), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	p.CanQuery = false
	p:SetAttribute("Prop", name)
	if dusty then
		p:SetAttribute("Dusty", dusty)
	end
	return p
end

-- The same kitchenette as the studios downstairs (tools/build-map builds 1A's), copied into an
-- upstairs unit: its back against the end wall, from the back wall toward the front, the sink at
-- the back and the fridge at the front end. 2B's (s = -1, the east wall) faces west like 1A's; 1B's
-- is its mirror image on the west wall.
local function mirrorX(cf: CFrame, c: number): CFrame
	local function m(v: Vector3): Vector3
		return Vector3.new(-v.X, v.Y, v.Z)
	end
	local p = cf.Position
	return CFrame.fromMatrix(Vector3.new(2 * c - p.X, p.Y, p.Z), -m(cf.XVector), m(cf.YVector), m(cf.ZVector))
end

local function kitchenette(parent: Instance, s: number)
	local map = Workspace:FindFirstChild("Map")
	local studio = map and map:FindFirstChild("Apartment")
	local source = studio and studio:FindFirstChild("Kitchenette", true)
	if not source then
		warn("[Apartment] no downstairs kitchenette to copy (Workspace.Map.Apartment)")
		return
	end
	local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in source:GetDescendants() do
		if p:IsA("BasePart") then
			local half = (p.CFrame.XVector * p.Size.X / 2):Abs()
				+ (p.CFrame.YVector * p.Size.Y / 2):Abs()
				+ (p.CFrame.ZVector * p.Size.Z / 2):Abs()
			low = low:Min(p.Position - half)
			high = high:Max(p.Position + half)
		end
	end
	local copy = source:Clone()
	local eastWall = CENTER.X + 27 -- 2B's end wall, inside
	local shift = Vector3.new(eastWall - 0.02 - high.X, TOP - low.Y, 0)
	for _, p in copy:GetDescendants() do
		if p:IsA("BasePart") then
			local moved = p.CFrame + shift
			p.CFrame = if s == 1 then mirrorX(moved, CENTER.X) else moved
		end
	end
	copy.Parent = parent
end

local function unit(m: Instance, origin: CFrame, s: number, name: string, address: string)
	local u = Build.model(m, "Unit" .. name, { Address = address, Unit = name })
	-- the hall wall with the unit's door, and the brass unit number beside it in the hall
	local wall = box(u, "HallWall", origin, V(s * 3, TOP, 3.5), V(s * 3.5, CEIL, IZ_UP), {
		color = P.Plaster,
		finish = F.Plaster,
	})
	local door = Home.faceFrame(origin, V(s * 3.5, 0, 10), V(s, 0, 0))
	Build.cut(wall, { Build.hole(door, V(-2.1, TOP, -2), V(2.1, TOP + 7.6, 1)) })
	-- it opens into the room, not the narrow hall; 4.2 wide so the job guide's route fits through
	Pieces.door(u, door * CFrame.new(0, TOP, 0), { w = 4.2, h = 7.6, wall = 0.5, openAngle = -95 })
	Home.number(u, Home.faceFrame(origin, V(s * 3, 0, 10), V(-s, 0, 0)), -3.8, TOP + 5.4, name)
	Home.lightFixture(u, origin * CFrame.new(s * 14, CEIL - 0.15, -9), 22)
	Home.lightFixture(u, origin * CFrame.new(s * 14, CEIL - 0.15, 9), 20)

	-- The furniture is 1.5 times the size it was generated at, to match the downstairs kitchenette
	-- (built about that much bigger than life next to a player) and to fill the big room.
	-- (x, z) is the middle of each piece in the unit's frame; sizes and dusty heights scale.
	local f = Build.model(u, "Furniture")
	local X, Z = V(s, 0, 0), V(0, 0, 1)
	local function piece(name: string, size: Vector3, x: number, z: number, face: Vector3, dusty: number?)
		return furniture(f, origin, name, size * BIG, s * x, z, face, if dusty then dusty * BIG else nil)
	end
	-- the living room, by the front windows: the TV on its stand against the wall between the
	-- units, a coffee table, the sofa facing the TV with a side table and lamp at its front end and
	-- the lounge chair at its back end turned toward the TV, an armchair by the front window, and
	-- the bookshelf on the wall beside the TV
	piece("TVStand", V(5, 1.792, 1.511), 1.4, -8, X, 1.79)
	local tv = piece("Television", V(3.595, 2.6, 0.775), 1.4, -8, X)
	tv.CFrame += Vector3.new(0, 1.792 * BIG, 0)
	piece("CoffeeTable", V(3.602, 1.182, 2.2), 7.4, -8, X, 1.16)
	piece("Sofa", V(7, 2.462, 2.613), 12.6, -8, -X)
	piece("SideTable", V(1.6, 2.414, 1.596), 12.6, -14.8, -X, 1.3)
	piece("LoungeChair", V(2.644, 3.2, 3.983), 11, 1.2, V(-s * 9.6, 0, -9.2))
	piece("Armchair", V(2.571, 2.771, 3), 5.6, -14.4, Z)
	piece("Bookshelf", V(3.444, 4.885, 1.3), 1.2, -14.4, X)

	-- the rest of the home, out of the living room (house cleaning doesn't reach it): the
	-- downstairs kitchenette along the back half of the end wall, the round dining table in front
	-- of it, and the bed with its headboard against the front wall under the outer front window
	kitchenette(f, s)
	piece("DiningSet", V(5.224, 3.2, 4.949), 17.5, 9.6, -X)
	piece("Bed", V(5.2, 3.386, 7), FRONT_FAR, -IZ_UP + 7 * BIG / 2 + 0.05, Z)

	-- the floor house cleaning vacuums: the living room and the open floor beside it, up to the
	-- bed (the bigger furniture covers more of the living room's floor)
	local area = box(u, "LivingArea", origin, V(s * 0.8, TOP, -IZ_UP + 1.6), V(s * 18, TOP + 0.2, 3.2), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	area.CanQuery = false
	area.CanTouch = false
end

local function upstairs(house: Instance, origin: CFrame, back: CFrame)
	local m = Build.model(house, "Upstairs")
	box(m, "Floor", origin, V(-28 + 1, UP + 0.3, -IZ_UP), V(28 - 1, TOP, IZ_UP), {
		color = P.Floor,
		finish = F.Hardwood,
	})
	box(m, "Ceiling", origin, V(-28 + 1, CEIL, -IZ_UP), V(28 - 1, CEIL + 0.2, IZ_UP), {
		color = P.Plaster,
		finish = F.Plaster,
	})
	-- the hall's end wall, and the wall between the two units (in the gap between the two windows
	-- over the porch)
	box(m, "HallEnd", origin, V(-3.5, TOP, 3.5), V(3.5, CEIL, 4), { color = P.Plaster, finish = F.Plaster })
	box(
		m,
		"UnitWall",
		origin,
		V(-0.2, TOP, -IZ_UP),
		V(0.2, CEIL, 3.5),
		{ color = P.Plaster, finish = F.Plaster }
	)
	Home.lightFixture(m, origin * CFrame.new(0, CEIL - 0.15, 11), 14)
	unit(m, origin, 1, "1B", "Maplewood Apts 1B")
	unit(m, origin, -1, "2B", "Maplewood Apts 2B")

	-- the outside stair: a landing at the back door on posts, and a straight run down along the
	-- wall. Players walk up an invisible ramp; the treads are for looks.
	local s = Build.model(m, "BackStair")
	local deck = { color = WOOD, finish = F.Wood }
	local dark = { color = WOOD_DARK, finish = F.Wood }
	local L0, L1, D = -2.8, 3.2, 4.4 -- the landing, along the wall and out from it
	box(s, "Landing", back, V(L0, TOP - 0.4, 0.05), V(L1, TOP, D), deck)
	box(s, "Joist", back, V(L0, TOP - 1.2, D - 0.4), V(L1, TOP - 0.4, D), dark)
	for _, x in { L0 + 0.3, L1 - 0.3 } do
		box(s, "Post", back, V(x - 0.3, 0, D - 0.65), V(x + 0.3, TOP - 0.4, D - 0.05), dark)
	end
	local steps, run = 20, 1.0
	local rise = TOP / steps
	local W0, W1 = 0.3, 4.0 -- the stair's width, out from the wall
	for i = 1, steps - 1 do
		local x = L1 + (i - 1) * run
		local y = TOP - i * rise
		box(s, "Tread", back, V(x, y - 0.2, W0), V(x + run + 0.05, y, W1), {
			color = WOOD,
			finish = F.Wood,
			collide = false,
		})
	end
	local length = steps * run
	local angle = math.atan2(TOP, length)
	local slope = math.sqrt(length * length + TOP * TOP)
	local mid = back * CFrame.new(L1 + length / 2, TOP / 2, 0) * CFrame.Angles(0, 0, -angle)
	local ramp = Build.part(
		s,
		"Ramp",
		V(slope, 1, W1 - W0),
		mid * CFrame.new(0, -0.5 - rise * 0.5 * math.cos(angle), (W0 + W1) / 2),
		{
			transparency = 1,
			shadow = false,
		}
	)
	ramp.CanQuery = true
	for _, z in { W0 + 0.1, W1 - 0.1 } do
		Build.part(s, "Stringer", V(slope, 1.1, 0.2), mid * CFrame.new(0, -0.6, z), dark)
	end
	-- railings: on the open side of the stair, and round the landing
	local railH = 3
	local over = back * CFrame.new(L1 + length / 2, TOP / 2 + railH, W1 - 0.1) * CFrame.Angles(0, 0, -angle)
	Build.part(s, "Handrail", V(slope, 0.25, 0.25), over, dark)
	for i = 0, 4 do
		local x = L1 + i * length / 4
		local y = TOP - (x - L1) / length * TOP
		box(s, "RailPost", back, V(x - 0.12, y, W1 - 0.22), V(x + 0.12, y + railH, W1 + 0.02), dark)
	end
	box(s, "LandingRail", back, V(L0, TOP + railH - 0.25, D - 0.25), V(L1, TOP + railH, D), dark)
	box(s, "LandingRail", back, V(L0, TOP + railH - 0.25, 0.05), V(L0 + 0.25, TOP + railH, D), dark)
	box(s, "LandingRailLow", back, V(L0, TOP, D - 0.25), V(L0 + 0.25, TOP + railH, D), dark)
	for x = L0 + 0.6, L1 - 0.3, 0.55 do
		box(s, "Baluster", back, V(x - 0.06, TOP, D - 0.18), V(x + 0.06, TOP + railH, D - 0.06), dark)
	end
	for z = 0.5, D - 0.4, 0.55 do
		box(s, "Baluster", back, V(L0 + 0.06, TOP, z - 0.06), V(L0 + 0.18, TOP + railH, z + 0.06), dark)
	end
	-- an invisible wall along the open edges so nobody walks off the landing
	for _, r in
		{ { V(L0, TOP, D - 0.25), V(L1, TOP + 4, D) }, { V(L0, TOP, 0.05), V(L0 + 0.25, TOP + 4, D) } }
	do
		box(s, "Guard", back, r[1], r[2], { transparency = 1, shadow = false })
	end
end

-- (playtest 2026-12-13) Number plates for the upstairs units outside, so a first visit finds them:
-- "1B · 2B" over the back door, and "1B · 2B ↑" at the foot of the back stair. Its own model, so
-- it can be added to the saved place without rebuilding the building:
--   local kit = game.ServerStorage.GrindLineKit:Clone()
--   require(kit.Apartment).upstairsSigns(workspace.Apartment); kit:Destroy()
function Apartment.upstairsSigns(m: Instance)
	local old = m:FindFirstChild("UpstairsSigns")
	if old then
		old:Destroy()
	end
	local s = Build.model(m, "UpstairsSigns")
	local origin = CFrame.new(CENTER) * CFrame.Angles(0, math.pi, 0)
	local back = Home.faceFrame(origin, V(0, 0, Apartment.Plan.hd), V(0, 0, 1))
	local function plate(x: number, y: number, w: number, text: string)
		Storefront.sign(s, back, x, y, w, 1.5, {
			text = text,
			board = rgb(30, 32, 34),
			frame = rgb(30, 32, 34),
			ink = rgb(250, 250, 248),
			font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
		})
	end
	plate(0, TOP + 8.5, 3.4, "1B · 2B") -- over the back door (4.2 wide, 7.6 high)
	plate(25, 4.2, 3.4, "1B · 2B ↑") -- the stair's foot is 23.2 along the wall
end

-- Downstairs 2A (Mr. Davis's): its house cleaning site. The studio itself (the same furniture as
-- 1A, mirrored) comes from the map (tools/build-map.luau furnishAt); this marks, in world
-- coordinates, the floor house cleaning vacuums (the living area) and the dusty tops: the desk and
-- the dresser (heights above the floor, as the map builds them).
local function studio2A(house: Instance)
	local u = Build.model(house, "Unit2A", { Address = "Maplewood Apts 2A", Unit = "2A" })
	local function mark(name: string, x0: number, z0: number, x1: number, z1: number, height: number)
		local p = Build.part(
			u,
			name,
			V(x1 - x0, height, z1 - z0),
			CFrame.new((x0 + x1) / 2, FLOOR + height / 2, (z0 + z1) / 2),
			{ transparency = 1, collide = false, shadow = false }
		)
		p.CanQuery = false
		p.CanTouch = false
		return p
	end
	mark("DeskTop", -60.5, -60.6, -53.5, -57.6, 3.6):SetAttribute("Dusty", 3.6)
	mark("DresserTop", -45.9, -42.2, -43.3, -33.8, 4.6):SetAttribute("Dusty", 4.6)
	mark("LivingArea", -66, -46, -47, -28.5, 0.2)
end

-- Rebuilds a wall's windows and doors (as Home builds them) from plain parts instead of CSG
-- solids, so they show the moment a player joins in the studio (see Build.plain). Works on a wall
-- already built: its old Window, DoorFrame and Door models are replaced, in the same order.
function Apartment.plainOpenings(wall: Instance, f: CFrame, openings: { Home.Opening }, c: Home.Colors)
	for _, child in wall:GetChildren() do
		if child.Name == "Window" or child.Name == "DoorFrame" or child.Name == "Door" then
			child:Destroy()
		end
	end
	local was = Build.plain
	Build.plain = true
	for _, o in openings do
		local of = f * CFrame.new(o.x, o.y, 0)
		if o.kind == "window" then
			Pieces.window(wall, of, {
				w = o.w,
				h = o.h,
				wall = 1.0, -- Home's wall thickness
				shutters = o.shutters,
				trim = c.trim,
				accent = c.accent,
			})
		elseif o.kind == "door" then
			Pieces.door(wall, of, { w = o.w, h = o.h, wall = 1.0, trim = c.trim, accent = c.accent })
		end
	end
	Build.plain = was
end

function Apartment.build(): Model
	local old = Workspace:FindFirstChild("Apartment")
	if old then
		old:Destroy()
	end
	local plan, c = Apartment.Plan, Apartment.Colors
	local m = Build.model(Workspace, "Apartment", { NoGrass = true })
	-- Home frame: front (-Z) faces the street (+Z world), face x = world x
	local origin = CFrame.new(CENTER) * CFrame.Angles(0, math.pi, 0)
	local house = Home.build(m, origin, plan, c)
	house.Name = "Building"
	local hw, hd = plan.hw, plan.hd
	local faces = {
		FrontWall = { Home.faceFrame(origin, V(0, 0, -hd), V(0, 0, -1)), hw, plan.front },
		BackWall = { Home.faceFrame(origin, V(0, 0, hd), V(0, 0, 1)), hw, plan.back },
		SideWallA = { Home.faceFrame(origin, V(hw, 0, 0), V(1, 0, 0)), hd, plan.sides },
		SideWallB = { Home.faceFrame(origin, V(-hw, 0, 0), V(-1, 0, 0)), hd, plan.sidesB or plan.sides },
	}
	local f = faces.FrontWall[1]

	-- plain collision around the many openings, the band between the floors, and blinds half
	-- drawn in the upstairs windows (the upstairs is other residents' homes)
	for name, face in faces do
		local wall = house:FindFirstChild(name)
		if wall then
			Storefront.solidWall(wall, face[1], face[2], plan.wallTop, face[3])
			-- players start inside, so the walls must show at once: plain parts, not unions
			Storefront.plainWall(wall, face[1], face[3])
			Apartment.plainOpenings(wall, face[1], face[3], c)
		end
		local half = face[2] + (if name:find("Side") then 0 else 0.25)
		-- the band stops either side of a door it would cross (the upstairs back door)
		local cuts = { -half }
		for _, o in face[3] do
			if o.kind == "door" and o.y < UP + 0.9 and o.y + o.h > UP then
				table.insert(cuts, o.x - o.w / 2 - 0.3)
				table.insert(cuts, o.x + o.w / 2 + 0.3)
			end
		end
		table.insert(cuts, half)
		for i = 1, #cuts, 2 do
			box(
				house,
				"FloorBand",
				face[1],
				V(cuts[i], UP, 0),
				V(cuts[i + 1], UP + 0.9, 0.25),
				{ color = c.trim }
			)
		end
		for _, o in face[3] do
			if o.y > UP and o.kind ~= "door" then -- windows only, not the back door
				box(
					house,
					"Blind",
					face[1],
					V(o.x - o.w / 2 + 0.3, o.y + o.h * 0.5, -1.4),
					V(o.x + o.w / 2 - 0.3, o.y + o.h - 0.3, -1.3),
					{
						color = rgb(244, 238, 226),
						collide = false,
						shadow = false,
					}
				)
			end
		end
	end

	-- the studios' ceiling (the upstairs floor)
	box(house, "StudioCeiling", origin, V(-hw + 1, UP, -hd + 1), V(hw - 1, UP + 0.3, hd - 1), {
		color = plan.inside or P.Plaster,
		finish = F.Plaster,
	})
	-- the wall between the two studios (between their front doors)
	box(house, "PartyWall", origin, V(-0.25, FLOOR, -hd + 0.5), V(0.25, UP, hd - 0.5), {
		color = plan.inside or P.Plaster,
		finish = F.Plaster,
	})
	studio2A(house)

	upstairs(house, origin, faces.BackWall[1])
	Apartment.upstairsSigns(m)

	-- the small front gable over the middle, and the building sign under it
	Storefront.crossGable(m, origin, plan, c, 12, 18, 42)
	Storefront.sign(m, f, 0, 25.3, 23, 2.3, {
		text = "MAPLEWOOD APARTMENTS",
		board = rgb(30, 32, 34),
		frame = rgb(30, 32, 34),
		ink = rgb(250, 250, 248),
		font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
	})

	porch(m, f, c)

	-- wooden window boxes under the two ground floor windows east of the door
	local wood = { siding = c.siding, trim = rgb(150, 96, 60), accent = c.accent, roof = c.roof }
	for _, x in { FRONT_NEAR, FRONT_FAR } do
		Storefront.windowBox(m, f, x, GROUND_Y - 0.25, 5.0, wood)
	end

	-- flower beds either side of the porch
	bed(m, f, -27.4, -PORCH_W / 2 - 0.6, 1)
	bed(m, f, PORCH_W / 2 + 0.6, 27.4, 2)
	return m
end

return Apartment
