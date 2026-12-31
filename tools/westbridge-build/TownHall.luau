--!nocheck
-- (Milestone 12.3a) Westbridge Town Hall: a two-storey red-brick civic hall with limestone trim
-- (base course, belt course, cornice, quoins, lintels with keystones), a four-column limestone
-- portico with a pediment, and a square clock tower with a copper roof. It faces Gateway Drive
-- (south, +Z). Steps AND a ramp at the entrance; inside, step-free: the lobby with the reception
-- counter, the municipal counter (documents now, business permits at Level 15) and the records
-- room (where document jobs are picked up). Upstairs offices are closed for now (blinds drawn).
-- Invisible "ServicePoint" parts (PlaceId = "TownHall", Service = Reception / MunicipalCounter /
-- Records) mark where features will hook in. Grind Line Test ONLY; see README.md to run:
--   TownHall.build()
-- Built from the Maplewood kit's Home builder (walls, openings, roof), turned to brick like the
-- Community Center, with its own portico, tower and trim so the two civic buildings differ.

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local Home = require(script.Parent.Home)
local Pieces = require(script.Parent.Pieces)
local Scene = require(script.Parent.Scene)
local Storefront = require(script.Parent.Storefront)

local TownHall = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local box = Build.box
local P, F = Build.Palette, Build.Finish

-- Layout (world). 85 wide (x), 36 deep (z): the Commons Loop passes 6 studs behind.
local CX, FRONT_Z, HW, HD = -142.5, -470, 42.5, 18
local CZ = FRONT_Z - HD -- -488
local BACK_Z = CZ - HD -- -506
local FLOOR0, CEIL, TOP = 2.6, 18.6, 34
local WALK_Y = 0.8 -- the forecourt, level with the Gateway Drive sidewalk
local LIME = rgb(214, 206, 190)
local STONE = { color = LIME, finish = { material = Enum.Material.Limestone } }
local BRICK = rgb(226, 196, 186) -- tints GL_FoundationBrick a little deeper than the Community Center
local WHITE = rgb(246, 244, 238)
local COPPER = rgb(104, 160, 140)
local COLORS = { siding = WHITE, trim = rgb(236, 230, 216), accent = rgb(26, 34, 44), roof = rgb(58, 62, 70) }
local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
local INSIDE = rgb(240, 234, 222)
local WOOD = { color = rgb(120, 82, 54), finish = F.Hardwood }
local ORIGIN = CFrame.new(CX, 0, CZ) * CFrame.Angles(0, math.pi, 0) -- the Home frame's front (-Z) faces +Z

local LOW_Y, LOW_H, UP_Y, UP_H, WIN_W = 5.4, 9.6, 22.4, 7.6, 4.4
local function win(x, y, h)
	return { kind = "window", x = x, y = y, w = WIN_W, h = h, shutters = false }
end
local FRONT_LOW = { -37, -28, -19, -10, 10, 19, 28, 37 }
local FRONT_UP = { -37, -28, -19, 19, 28, 37 } -- none behind the pediment
local SIDE_X = { -7, 7 }

local function plan()
	local front = { { kind = "door", x = 0, y = FLOOR0, w = 5.6, h = 10 } }
	for _, x in FRONT_LOW do table.insert(front, win(x, LOW_Y, LOW_H)) end
	for _, x in FRONT_UP do table.insert(front, win(x, UP_Y, UP_H)) end
	local back = { { kind = "door", x = 0, y = FLOOR0, w = 5.6, h = 9 } }
	for _, x in FRONT_LOW do
		table.insert(back, win(x, LOW_Y, LOW_H))
		table.insert(back, win(x, UP_Y, UP_H))
	end
	local sides = {}
	for _, x in SIDE_X do
		table.insert(sides, win(x, LOW_Y, LOW_H))
		table.insert(sides, win(x, UP_Y, UP_H))
	end
	return {
		hw = HW,
		hd = HD,
		floor0 = FLOOR0,
		wallTop = TOP,
		roof = { side = true, pitch = 22, eave = 1.4, rake = 1.2 },
		front = front,
		back = back,
		sides = sides,
		inside = INSIDE,
	}
end
TownHall.Plan = plan()

local function toBrick(building)
	for _, d in building:GetDescendants() do
		if d:IsA("BasePart") then
			if d.Name == "Siding" or d.Name == "Gable" then
				d.Color = BRICK
				d.Material = Enum.Material.Brick
				d.MaterialVariant = "GL_FoundationBrick"
			elseif d.Name == "CornerBoard" then
				d:Destroy()
			end
		end
	end
end

-- Each opening's outside face: { world center-bottom x/z, outward unit, along unit, opening }.
local function faces()
	local out = {}
	for _, o in TownHall.Plan.front do
		table.insert(out, { at = V(CX + o.x, 0, FRONT_Z), n = V(0, 0, 1), o = o })
	end
	for _, o in TownHall.Plan.back do
		table.insert(out, { at = V(CX + o.x, 0, BACK_Z), n = V(0, 0, -1), o = o })
	end
	for _, s in { -1, 1 } do
		for _, o in TownHall.Plan.sides do
			table.insert(out, { at = V(CX + s * HW, 0, CZ + o.x), n = V(s, 0, 0), o = o })
		end
	end
	return out
end

-- A limestone band round the outside walls, `out` proud, from y0 to y1.
local function band(m, name, y0, y1, out)
	local x0, x1, z0, z1 = CX - HW, CX + HW, BACK_Z, FRONT_Z
	WB.rect(m, name, x0 - out, z1, x1 + out, z1 + out, y0, y1, STONE)
	WB.rect(m, name, x0 - out, z0 - out, x1 + out, z0, y0, y1, STONE)
	WB.rect(m, name, x0 - out, z0, x0, z1, y0, y1, STONE)
	WB.rect(m, name, x1, z0, x1 + out, z1, y0, y1, STONE)
end

-- (QA's Level 15 play-through, 2026-12-31: walked at the wall from a hedge bed, a body climbed onto a ground-floor
-- window sill, 5.4 up, and couldn't walk off; from the east bed it climbed the corner's quoins to the belt course,
-- and from the portico deck onto the sills there.) A flat invisible face in front of each front ground-floor sill
-- (the beds' and the deck's) and of the two front corners' quoins, so there's nothing to climb, higher than a jump
-- reaches. The camera, clicks, the window pole and the guide's checks go through them (CanQuery off).
local function climbGuards(t)
	local made = 0
	local function guard(x0, x1, z0, z1, y1)
		local p = WB.rect(t, "ClimbGuard", x0, z0, x1, z1, WALK_Y, y1, { transparency = 1, shadow = false })
		p.CanQuery, p.CanTouch = false, false
		made += 1
	end
	for _, f in faces() do
		local o = f.o
		if o.kind == "window" and f.n.Z > 0.5 and o.y < CEIL then
			-- in front of the sill trim() makes: o.w + 0.8 wide, 0.5 out
			guard(f.at.X - o.w / 2 - 0.4, f.at.X + o.w / 2 + 0.4, FRONT_Z + 0.5, FRONT_Z + 0.6, 11)
		end
	end
	-- the quoins stand 0.25 out, the base course 0.35: just in front of it, up to the belt course
	for _, sx in { -1, 1 } do
		local cx = CX + sx * HW
		guard(math.min(cx - sx * 3.0, cx + sx * 0.25), math.max(cx - sx * 3.0, cx + sx * 0.25), FRONT_Z + 0.35, FRONT_Z + 0.45, CEIL)
	end
	return made
end

local function trim(m)
	local t = WB.model(m, "StoneTrim")
	band(t, "BaseCourse", 0, FLOOR0, 0.35)
	band(t, "BeltCourse", CEIL, CEIL + 1.0, 0.3)
	band(t, "Cornice", TOP - 1.6, TOP - 0.9, 0.55)
	-- lintels with keystones, and stone sills, over every window and door
	for _, f in faces() do
		local o = f.o
		local along = V(-f.n.Z, 0, f.n.X)
		local frame = CFrame.fromMatrix(f.at, along, V(0, 1, 0)) -- local -Z is inward... +Z outward
		if frame.LookVector:Dot(f.n) > 0 then frame = CFrame.fromMatrix(f.at, -along, V(0, 1, 0)) end
		local top = o.y + o.h
		box(t, "Lintel", frame, V(-o.w / 2 - 0.6, top, 0), V(o.w / 2 + 0.6, top + 0.9, 0.3), STONE)
		box(t, "Keystone", frame, V(-0.45, top - 0.2, 0), V(0.45, top + 1.2, 0.45), STONE)
		if o.kind == "window" then
			box(t, "Sill", frame, V(-o.w / 2 - 0.4, o.y - 0.45, 0), V(o.w / 2 + 0.4, o.y - 0.05, 0.5), STONE)
		end
	end
	-- quoins: alternating long and short stones up each corner, one solid per corner
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local cx, cz = CX + sx * HW, CZ + sz * HD
			local parts = {}
			local k = 0
			for y = FLOOR0, TOP - 2.2, 1.6 do
				k += 1
				local a, b = (k % 2 == 1) and 3.0 or 1.8, (k % 2 == 1) and 1.8 or 3.0
				table.insert(parts, WB.rect(nil, "Quoin", cx - sx * a, cz, cx + sx * 0.25, cz + sz * 0.25, y + 0.06, y + 1.5, STONE))
				table.insert(parts, WB.rect(nil, "Quoin", cx, cz - sz * b, cx + sx * 0.25, cz + sz * 0.25, y + 0.06, y + 1.5, STONE))
			end
			Build.merge(t, "Quoins", parts, true)
		end
	end
	climbGuards(t)
	return t
end

-- Round limestone column with a square plinth and capital (frame at its bottom center).
local function column(parent, f, height)
	local parts = {
		box(nil, "Plinth", f, V(-1.4, 0, -1.4), V(1.4, 0.9, 1.4), STONE),
		box(nil, "Torus", f, V(-1.2, 0.9, -1.2), V(1.2, 1.3, 1.2), STONE),
		Build.part(nil, "Shaft", V(height - 2.8, 2.0, 2.0), f * CFrame.new(0, 1.3 + (height - 2.8) / 2, 0) * CFrame.Angles(0, 0, math.pi / 2), { color = LIME, finish = STONE.finish, shape = Enum.PartType.Cylinder }),
		box(nil, "Echinus", f, V(-1.2, height - 1.5, -1.2), V(1.2, height - 0.8, 1.2), STONE),
		box(nil, "Abacus", f, V(-1.5, height - 0.8, -1.5), V(1.5, height, 1.5), STONE),
	}
	Build.merge(parent, "Column", parts, true)
end

local function portico(m)
	local p = WB.model(m, "Portico", { NoGrass = true })
	local hw = 15.4
	local z0, z1 = FRONT_Z, FRONT_Z + 7 -- deck
	WB.rect(p, "Deck", CX - hw, z0, CX + hw, z1, 0, FLOOR0, STONE)
	-- three risers from the forecourt (0.8) to the deck (2.6)
	WB.rect(p, "Step", CX - 9, z1, CX + 9, z1 + 1.2, 0, 2.0, STONE)
	WB.rect(p, "Step", CX - 9, z1 + 1.2, CX + 9, z1 + 2.4, 0, 1.4, STONE)
	local top = 20.6
	for _, x in { -13.2, -4.5, 4.5, 13.2 } do
		column(p, CFrame.new(CX + x, FLOOR0, z1 - 1.6), top - FLOOR0)
	end
	local front = z1 - 0.1
	WB.rect(p, "Architrave", CX - hw, z0, CX + hw, front - 0.2, top, top + 1.0, STONE)
	WB.rect(p, "Frieze", CX - hw, z0, CX + hw, front - 0.5, top + 1.0, top + 3.0, STONE)
	WB.rect(p, "Cornice", CX - hw - 0.5, z0, CX + hw + 0.5, front + 0.4, top + 3.0, top + 3.6, STONE)
	WB.rect(p, "Soffit", CX - hw + 0.4, z0, CX + hw - 0.4, front - 0.5, top - 0.05, top, { color = rgb(236, 238, 236) })
	local name = WB.rect(p, "NameBoard", CX - 12, front - 0.55, CX + 12, front - 0.45, top + 1.15, top + 2.85, { color = LIME, collide = false })
	WB.signText(name, Enum.NormalId.Back, "WESTBRIDGE TOWN HALL", SERIF, rgb(96, 74, 40), 40)
	Pieces.gableRoof(p, CFrame.new(CX, top + 3.6, (z0 + front) / 2), {
		halfW = hw + 0.2,
		length = front - z0 + 0.6,
		pitch = 24,
		eave = 0.5,
		rake = 0.6,
		thick = 0.6,
		roof = COLORS.roof,
		trim = LIME,
		gable = LIME,
		gableDepth = 0.5,
		gutters = false,
	})
	local ocY = top + 3.6 + 3.0
	Build.part(p, "OculusRing", V(0.25, 3.9, 3.9), CFrame.new(CX, ocY, front + 0.25) * CFrame.Angles(0, math.pi / 2, 0), { color = WHITE, shape = Enum.PartType.Cylinder })
	local oc = Build.part(p, "Oculus", V(0.3, 3.2, 3.2), CFrame.new(CX, ocY, front + 0.32) * CFrame.Angles(0, math.pi / 2, 0), { color = P.Glass, finish = F.Glass, shape = Enum.PartType.Cylinder, reflectance = 0.2 })
	oc.CastShadow = false
	-- the fanlight in a stone arch over the doors, and a lantern either side
	local doorTop = FLOOR0 + 10
	local arch = Build.part(p, "FanArch", V(0.15, 7.2, 7.2), CFrame.new(CX, doorTop, FRONT_Z + 0.08) * CFrame.Angles(0, math.pi / 2, 0), { color = LIME, finish = STONE.finish, shape = Enum.PartType.Cylinder })
	Build.cut(arch, { Build.hole(CFrame.new(CX, doorTop, FRONT_Z), V(-5, -5, -1), V(5, 0, 1)) })
	local fan = Build.part(p, "Fanlight", V(0.15, 5.6, 5.6), CFrame.new(CX, doorTop, FRONT_Z + 0.16) * CFrame.Angles(0, math.pi / 2, 0), { color = P.Glass, finish = F.Glass, shape = Enum.PartType.Cylinder, reflectance = 0.2 })
	Build.cut(fan, { Build.hole(CFrame.new(CX, doorTop, FRONT_Z), V(-4, -4, -1), V(4, 0, 1)) })
	for _, x in { -4.6, 4.6 } do
		Scene.place(p, "Lantern", CFrame.new(CX + x, FLOOR0 + 7.0, FRONT_Z + 0.6))
	end
	return p
end

-- A clock face on the tower: frame f's -X is outward.
local function clock(parent, cf)
	local ink = { color = rgb(24, 24, 26), collide = false }
	Build.part(parent, "ClockRim", V(0.25, 5.6, 5.6), cf, { color = rgb(30, 30, 32), finish = F.Metal, shape = Enum.PartType.Cylinder })
	Build.part(parent, "ClockFace", V(0.3, 5.0, 5.0), cf * CFrame.new(-0.03, 0, 0), { color = rgb(250, 246, 232), shape = Enum.PartType.Cylinder })
	for k = 0, 11 do
		local long = k % 3 == 0
		Build.part(parent, "Tick", V(0.1, if long then 0.6 else 0.35, 0.16), cf * CFrame.Angles(k * math.pi / 6, 0, 0) * CFrame.new(-0.19, 2.0, 0), ink)
	end
	Build.part(parent, "HourHand", V(0.1, 1.4, 0.2), cf * CFrame.Angles(math.rad(-60), 0, 0) * CFrame.new(-0.22, 0.65, 0), ink)
	Build.part(parent, "MinuteHand", V(0.1, 2.0, 0.14), cf * CFrame.Angles(math.rad(60), 0, 0) * CFrame.new(-0.24, 0.95, 0), ink)
end

local function tower(m)
	local t = WB.model(m, "ClockTower")
	local tz = FRONT_Z - 12 -- center, behind the portico
	local h = 8
	local brick = { color = BRICK, finish = F.Brick }
	WB.rect(t, "Shaft", CX - h, tz - h, CX + h, tz + h, 30, 46, brick)
	WB.rect(t, "Band", CX - h - 0.4, tz - h - 0.4, CX + h + 0.4, tz + h + 0.4, 45.4, 46.4, STONE)
	WB.rect(t, "ClockStage", CX - h + 0.6, tz - h + 0.6, CX + h - 0.6, tz + h - 0.6, 46.4, 53.6, brick)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local x, z = CX + sx * (h - 0.6), tz + sz * (h - 0.6)
			WB.rect(t, "Pilaster", x - 0.9, z - 0.9, x + 0.9, z + 0.9, 46.4, 53.6, STONE)
		end
	end
	WB.rect(t, "Cornice", CX - h - 0.3, tz - h - 0.3, CX + h + 0.3, tz + h + 0.3, 53.6, 54.4, STONE)
	-- louvers on the shaft above the roof, clock faces on the stage
	for k = 0, 3 do
		local turn = CFrame.new(CX, 0, tz) * CFrame.Angles(0, k * math.pi / 2, 0)
		Pieces.gableVent(t, turn * CFrame.new(0, 37.5, h), 3.4, 5.0, WHITE)
		clock(t, turn * CFrame.new(0, 50, h - 0.6 + 0.12) * CFrame.Angles(0, math.pi / 2, 0))
	end
	-- copper pyramid roof, finial and weathervane
	local apex = V(CX, 60.4, tz)
	local c = { V(CX - h - 0.2, 54.4, tz - h - 0.2), V(CX + h + 0.2, 54.4, tz - h - 0.2), V(CX + h + 0.2, 54.4, tz + h + 0.2), V(CX - h - 0.2, 54.4, tz + h + 0.2) }
	for k = 1, 4 do
		WB.triangle(t, "Roof", c[k], c[k % 4 + 1], apex, 0.4, { color = COPPER, finish = F.Metal })
	end
	Build.part(t, "Finial", V(0.8, 0.8, 0.8), CFrame.new(CX, 60.6, tz), { color = P.Brass, finish = F.Metal, shape = Enum.PartType.Ball })
	local dark = { color = rgb(30, 30, 32), finish = F.Metal }
	WB.rect(t, "Rod", CX - 0.08, tz - 0.08, CX + 0.08, tz + 0.08, 60.8, 64.0, dark)
	WB.rect(t, "Arrow", CX - 1.8, tz - 0.06, CX + 1.8, tz + 0.06, 63.0, 63.2, dark)
	WB.rect(t, "Tail", CX + 1.3, tz - 0.05, CX + 2.0, tz + 0.05, 62.6, 63.6, dark)
	return t
end

-- (Q-T5, 2026-12-19, Julie's phone playtest) Daytime light inside: a ceiling pendant with a dark
-- bronze body and a warm diffuser on two hangers, and one PointLight that casts no shadows. No
-- Lighting changes. 12 of them and the two forecourt lamps: 14 lights, within a business's 16.
local BRONZE = { color = rgb(62, 50, 36), finish = F.Metal }
local function pendant(parent, x, z)
	local m = WB.model(parent, "Pendant")
	local y = CEIL - 3.2
	WB.rect(m, "Body", x - 1.6, z - 1.6, x + 1.6, z + 1.6, y, y + 0.4, BRONZE)
	local d = WB.rect(m, "Diffuser", x - 1.45, z - 1.45, x + 1.45, z + 1.45, y - 0.08, y, { color = rgb(250, 234, 204), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	for _, s in { -1, 1 } do
		WB.rect(m, "Hanger", x + s * 1.2 - 0.04, z - 0.04, x + s * 1.2 + 0.04, z + 0.04, y + 0.4, CEIL, BRONZE)
	end
	local l = Instance.new("PointLight")
	l.Color = rgb(255, 236, 210)
	l.Brightness = 0.85
	l.Range = 22
	l.Shadows = false
	l.Parent = d
	return m
end

local function servicePoint(parent, x0, z0, x1, z1, service)
	local p = WB.rect(parent, "ServicePoint", x0, z0, x1, z1, FLOOR0, FLOOR0 + 6, { transparency = 1, collide = false, shadow = false })
	p.CanQuery = false
	p.CanTouch = false
	p:SetAttribute("PlaceId", "TownHall")
	p:SetAttribute("Service", service)
	return p
end

local function signBoard(parent, x0, z0, x1, z1, y0, y1, face, text, ink)
	local b = WB.rect(parent, "Sign", x0, z0, x1, z1, y0, y1, { color = rgb(30, 56, 44) })
	WB.signText(b, face, text, SERIF, ink or rgb(244, 236, 214), 32)
	return b
end

local function counter(parent, x0, x1, z, depth, facing)
	-- facing = +1: customers stand on the +Z side
	local c = WB.model(parent, "Counter")
	local zf = z + facing * depth / 2
	local zb = z - facing * depth / 2
	WB.rect(c, "Base", x0, math.min(zf, zb), x1, math.max(zf, zb), FLOOR0, FLOOR0 + 3.4, WOOD)
	WB.rect(c, "Top", x0 - 0.3, math.min(zf, zb) - 0.3, x1 + 0.3, math.max(zf, zb) + 0.3, FLOOR0 + 3.4, FLOOR0 + 3.7, { color = rgb(222, 216, 206), finish = { material = Enum.Material.Marble } })
	for x = x0 + 1.2, x1 - 1.0, 2.4 do
		WB.rect(c, "Panel", x - 0.9, zf - (facing > 0 and 0 or 0.06), x + 0.9, zf + (facing > 0 and 0.06 or 0), FLOOR0 + 0.5, FLOOR0 + 2.9, { color = rgb(104, 70, 46), finish = F.Hardwood })
	end
	return c
end

-- A records shelf's frame, so no box stands on air (QA, version 155: rows 2 to 4 had nothing under them, and the
-- first stood 0.35 over the floor): a plinth from the floor to the first row, a 0.1 board under each row above it,
-- a top board level with the back panel's top, and an end board 0.06 thick at each end, 0.02 in from the shelf's
-- end (the west wall's plaster is flush with it), as deep as the boxes (a window's inside trim stands behind the
-- panel at the east end), from the floor's top to the top. `along`: the shelf runs along x. a0..a1 along it (the
-- back panel's ends); t0..t1 across it, the boxes' side; rows: the rows' bottoms, lowest first. All in the shelf's
-- wood and walk-through, as the boxes are, so the floor's sweep and its stops don't change. Returns how many parts.
local FLOOR_TOP = FLOOR0 + 0.05 -- the hall's floor top (2.65, read in Studio 2026-12-28)
local function shelfFrame(s, along, a0, a1, t0, t1, rows, wood)
	local look = { color = wood.color, finish = wood.finish, collide = false }
	local n = 0
	local function R(name, aa0, aa1, tt0, tt1, y0, y1)
		if along then
			WB.rect(s, name, aa0, tt0, aa1, tt1, y0, y1, look)
		else
			WB.rect(s, name, tt0, aa0, tt1, aa1, y0, y1, look)
		end
		n += 1
	end
	local top = FLOOR0 + 9
	R("Plinth", a0, a1, t0, t1, FLOOR_TOP, rows[1])
	for i = 2, #rows do
		R("Board", a0, a1, t0, t1, rows[i] - 0.1, rows[i])
	end
	R("Board", a0, a1, t0, t1, top - 0.1, top)
	R("EndBoard", a0 + 0.02, a0 + 0.08, t0, t1, FLOOR_TOP, top)
	R("EndBoard", a1 - 0.08, a1 - 0.02, t0, t1, FLOOR_TOP, top)
	return n
end

local function shelves(parent, x0, z0, x1, z1, seed, out)
	-- a tall records shelf with rows of archive boxes. `out`: the side the boxes stand on, the room's,
	-- -1 or +1 along the shelf's thin axis (2026-12-28, Gameplay's find: the back wall's shelf put its
	-- boxes on the wall's side, inside the wall and out through it beside two windows)
	local s = WB.model(parent, "RecordsShelf")
	local r = Random.new(seed)
	local wood = { color = rgb(96, 66, 44), finish = F.Hardwood }
	WB.rect(s, "Back", x0, z0, x1, z1, FLOOR0, FLOOR0 + 9, wood)
	local along = (x1 - x0) > (z1 - z0)
	local rows = {}
	for y = FLOOR0 + 0.4, FLOOR0 + 8.0, 1.9 do
		table.insert(rows, y)
		local n = math.floor((along and (x1 - x0) or (z1 - z0)) / 1.3)
		for i = 0, n - 1 do
			if r:NextNumber() < 0.85 then
				local c = ({ rgb(196, 176, 140), rgb(176, 156, 120), rgb(210, 196, 166), rgb(120, 140, 160) })[r:NextInteger(1, 4)]
				if along then
					local x = x0 + 0.65 + i * 1.3
					local b0 = if out > 0 then z1 else z0 - 1.0
					WB.rect(s, "Box", x - 0.55, b0, x + 0.55, b0 + 1.0, y, y + 1.3, { color = c, collide = false })
				else
					local z = z0 + 0.65 + i * 1.3
					local b0 = if out > 0 then x1 else x0 - 1.0
					WB.rect(s, "Box", b0, z - 0.55, b0 + 1.0, z + 0.55, y, y + 1.3, { color = c, collide = false })
				end
			end
		end
	end
	-- the frame round the boxes (QA, version 155)
	if along then
		local b0 = if out > 0 then z1 else z0 - 1.0
		shelfFrame(s, true, x0, x1, b0, b0 + 1.0, rows, wood)
	else
		local b0 = if out > 0 then x1 else x0 - 1.0
		shelfFrame(s, false, z0, z1, b0, b0 + 1.0, rows, wood)
	end
	return s
end

local function partition(parent, x)
	-- an inner wall across the hall at world x, with a cased opening 10 wide at the middle (z CZ)
	local w = WB.model(parent, "Partition")
	local plaster = { color = INSIDE, finish = F.Plaster }
	local zf, zb = FRONT_Z - 1, BACK_Z + 1
	local o0, o1 = CZ - 5, CZ + 5
	WB.rect(w, "Wall", x - 0.5, o1, x + 0.5, zf, FLOOR0, CEIL, plaster)
	WB.rect(w, "Wall", x - 0.5, zb, x + 0.5, o0, FLOOR0, CEIL, plaster)
	WB.rect(w, "Wall", x - 0.5, o0, x + 0.5, o1, FLOOR0 + 11, CEIL, plaster)
	local trimC = { color = WHITE }
	for _, s in { -1, 1 } do
		WB.rect(w, "Casing", x + s * 0.5, o0 - 0.5, x + s * 0.65, o0 + 0.1, FLOOR0, FLOOR0 + 11.5, trimC)
		WB.rect(w, "Casing", x + s * 0.5, o1 - 0.1, x + s * 0.65, o1 + 0.5, FLOOR0, FLOOR0 + 11.5, trimC)
		WB.rect(w, "Casing", x + s * 0.5, o0 - 0.5, x + s * 0.65, o1 + 0.5, FLOOR0 + 10.9, FLOOR0 + 11.5, trimC)
	end
	return w
end

local function interior(m)
	local inside = WB.model(m, "Inside")
	Storefront.interior(inside, ORIGIN, TownHall.Plan, { floor = rgb(206, 200, 188), finish = { material = Enum.Material.Marble }, ceiling = CEIL })
	-- (Q-T5) the pendants below replace the kit's six ceiling panels, whose lights were too dim for
	-- the hall (0.3 bright, reaching 16 from 16 up): 12 pendants and the 2 forecourt lamps, 14 lights
	for _, d in inside:GetDescendants() do
		if d.Name == "CeilingLight" then d:Destroy() end
	end
	local west, east = CX - 17.5, CX + 17.5
	partition(inside, west)
	partition(inside, east)
	-- lobby: the reception counter facing the entrance, benches, a directory
	local lobby = WB.model(inside, "Lobby")
	counter(lobby, CX - 6, CX + 6, FRONT_Z - 11, 2.4, 1)
	-- (Q-T5) the RECEPTION sign hangs from the ceiling on two bronze rods with a rail along its top
	-- (it used to float behind the counter with nothing holding it)
	signBoard(lobby, CX - 4, FRONT_Z - 12.6, CX + 4, FRONT_Z - 12.4, FLOOR0 + 6.5, FLOOR0 + 8.3, Enum.NormalId.Back, "RECEPTION")
	WB.rect(lobby, "SignRail", CX - 4.1, FRONT_Z - 12.65, CX + 4.1, FRONT_Z - 12.35, FLOOR0 + 8.3, FLOOR0 + 8.45, BRONZE)
	for _, x in { CX - 3, CX + 3 } do
		WB.rect(lobby, "SignHanger", x - 0.05, FRONT_Z - 12.55, x + 0.05, FRONT_Z - 12.45, FLOOR0 + 8.45, CEIL, BRONZE)
	end
	servicePoint(lobby, CX - 5, FRONT_Z - 9.8, CX + 5, FRONT_Z - 6.5, "Reception")
	for _, x in { west + 3, east - 3 } do
		Scene.place(lobby, "Bench", CFrame.lookAt(V(x, FLOOR0, FRONT_Z - 6), V(CX, FLOOR0, FRONT_Z - 6)))
	end
	-- (Q-T5) the directory goes up over the back door: it hung across the door's top, where the door
	-- swings, so it blocked the way out to the lake
	signBoard(lobby, CX - 5, BACK_Z + 1.0, CX + 5, BACK_Z + 1.2, FLOOR0 + 9.9, FLOOR0 + 13.1, Enum.NormalId.Back, "WESTBRIDGE TOWN HALL\nReception · Municipal Services →\n← Records")
	-- (Q-T5) lights: the lobby 4, beside each way through to the halls 2, municipal services 3, records 3
	local lights = WB.model(inside, "Lights")
	for _, p in { { CX - 9, FRONT_Z - 7 }, { CX + 9, FRONT_Z - 7 }, { CX - 9, BACK_Z + 9 }, { CX + 9, BACK_Z + 9 }, { west + 3.5, CZ }, { east - 3.5, CZ } } do
		pendant(lights, p[1], p[2])
	end
	for _, x in { (CX + HW + east) / 2, (CX - HW + west) / 2 } do
		for _, z in { FRONT_Z - 7, CZ, BACK_Z + 7 } do
			pendant(lights, x, z)
		end
	end
	-- municipal hall (east): a long counter with glass screens, waiting seats
	local muni = WB.model(inside, "MunicipalHall")
	local mx0, mx1 = east + 2, CX + HW - 3
	counter(muni, mx0, mx1, CZ - 4, 2.4, 1)
	for x = mx0, mx1 + 0.01, (mx1 - mx0) / 3 do
		WB.rect(muni, "Screen", x - 0.05, CZ - 5.2, x + 0.05, CZ - 2.8, FLOOR0 + 3.7, FLOOR0 + 7.0, { color = rgb(200, 220, 230), finish = F.Glass, transparency = 0.6 })
	end
	WB.rect(muni, "ScreenTop", mx0, CZ - 5.2, mx1, CZ - 2.8, FLOOR0 + 7.0, FLOOR0 + 7.3, WOOD)
	signBoard(muni, mx0 + 2, CZ - 5.6, mx1 - 2, CZ - 5.4, FLOOR0 + 8.2, FLOOR0 + 10.4, Enum.NormalId.Back, "MUNICIPAL SERVICES\nDocuments · Business permits")
	servicePoint(muni, mx0, CZ - 1.6, mx1, CZ + 2, "MunicipalCounter")
	for x = mx0 + 2, mx1 - 2, 4 do
		Scene.place(muni, "Bench", CFrame.lookAt(V(x, FLOOR0, FRONT_Z - 5), V(x, FLOOR0, CZ)))
	end
	-- records room (west): shelving round the walls, a records desk
	local rec = WB.model(inside, "RecordsRoom")
	local rx0 = CX - HW + 1
	shelves(rec, rx0, BACK_Z + 1, west - 1.5, BACK_Z + 1.5, 31, 1) -- the back wall's: boxes toward the room (+Z)
	shelves(rec, rx0, FRONT_Z - 1.5, west - 1.5, FRONT_Z - 1, 32, -1) -- the front wall's: boxes toward the room (-Z)
	counter(rec, rx0 + 8, rx0 + 16, CZ, 2.4, 1)
	signBoard(rec, west + 0.55, CZ - 4, west + 0.65, CZ + 4, FLOOR0 + 11.8, FLOOR0 + 13.4, Enum.NormalId.Right, "RECORDS")
	servicePoint(rec, rx0 + 8, CZ + 1.4, rx0 + 16, CZ + 4.5, "Records")
	-- upstairs is closed: drawn blinds behind every upper window
	for _, f in faces() do
		local o = f.o
		if o.kind == "window" and o.y > 20 then
			local along = V(-f.n.Z, 0, f.n.X)
			local c = f.at - f.n * 1.15
			local a, b = c - along * (o.w / 2), c + along * (o.w / 2)
			local blind = WB.rect(inside, "Blind", math.min(a.X, b.X) - 0.05, math.min(a.Z, b.Z) - 0.05, math.max(a.X, b.X) + 0.05, math.max(a.Z, b.Z) + 0.05, o.y, o.y + o.h, { color = rgb(232, 222, 198), collide = false, shadow = false })
			blind.Name = "Blind"
		end
	end
	return inside
end

local function grounds(m)
	local g = WB.model(m, "Grounds", { NoGrass = true })
	local x0, x1 = CX - HW - 1.5, CX + HW + 1.5
	-- brick forecourt level with the sidewalk, limestone edges
	WB.rect(g, "Forecourt", x0, FRONT_Z, x1, -456, 0, WALK_Y, L.brick)
	WB.rect(g, "Edge", x0 - 0.6, FRONT_Z, x0, -456, 0, WALK_Y + 0.05, STONE)
	WB.rect(g, "Edge", x1, FRONT_Z, x1 + 0.6, -456, 0, WALK_Y + 0.05, STONE)
	WB.noGrass(g, x0 - 1, BACK_Z - 6, x1 + 1, -456)
	-- raised beds along the front, a boxwood hedge with hydrangeas
	-- (Q-T5) the east bed starts past the ramp's landing, which now reaches the wall
	for _, b in { { x0 + 1, CX - 16.5 }, { CX + 23.8, x1 - 1 } } do
		WB.rect(g, "BedCurb", b[1], FRONT_Z + 0.2, b[2], FRONT_Z + 4.4, WALK_Y, WALK_Y + 0.7, STONE)
		WB.rect(g, "BedSoil", b[1] + 0.4, FRONT_Z + 0.2, b[2] - 0.4, FRONT_Z + 4.0, WALK_Y + 0.7, WALK_Y + 0.75, L.mulch)
		WB.hedge(g, V(b[1] + 1.2, 0, FRONT_Z + 2.9), V(b[2] - 1.2, 0, FRONT_Z + 2.9), math.floor(b[1]), WALK_Y + 0.45)
		local r = Random.new(math.floor(-b[1]))
		for x = b[1] + 3, b[2] - 2, 5.5 do
			Scene.place(g, "Hydrangea", CFrame.new(x, WALK_Y + 0.75, FRONT_Z + 1.2) * CFrame.Angles(0, r:NextNumber(0, 6), 0), 1.1)
		end
	end
	-- the ramp (east of the steps): along the front, 1 in 10, with a landing onto the portico deck
	local rz0, rz1 = FRONT_Z + 4.6, FRONT_Z + 10
	-- (Q-T5) the landing reaches the front wall, so ramp users pass behind the east column onto the
	-- portico deck (it met the deck only where that column's plinth stands, leaving 0.8 to squeeze
	-- through); a rail guards its open east side north of the ramp
	WB.rect(g, "Landing", CX + 15.4, FRONT_Z, CX + 23.4, rz1, 0, FLOOR0, STONE)
	local rampLen = 18
	Build.part(g, "Ramp", V(rz1 - rz0, FLOOR0 - WALK_Y, rampLen), CFrame.new(CX + 23.4 + rampLen / 2, WALK_Y + (FLOOR0 - WALK_Y) / 2, (rz0 + rz1) / 2) * CFrame.Angles(0, -math.pi / 2, 0), { class = "WedgePart", color = LIME, finish = STONE.finish })
	local rail = { color = rgb(32, 36, 34), finish = F.Metal }
	local function post(x, z, y)
		WB.rect(g, "RailPost", x - 0.15, z - 0.15, x + 0.15, z + 0.15, y, y + 3.4, rail)
	end
	local zr = rz1 - 0.3
	for i = 0, 3 do
		local x = CX + 23.4 + i * rampLen / 3
		post(x, zr, FLOOR0 - (FLOOR0 - WALK_Y) * (i / 3))
	end
	post(CX + 15.4 + 0.3, zr, FLOOR0)
	local a, b = V(CX + 15.4, FLOOR0 + 3.4, zr), V(CX + 23.4, FLOOR0 + 3.4, zr)
	Build.part(g, "HandRail", V(0.25, 0.25, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), rail)
	a, b = V(CX + 23.4, FLOOR0 + 3.4, zr), V(CX + 23.4 + rampLen, WALK_Y + 3.4, zr)
	Build.part(g, "HandRail", V(0.25, 0.25, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), rail)
	local xe = CX + 23.4 - 0.3
	post(xe, FRONT_Z + 0.4, FLOOR0)
	post(xe, rz0, FLOOR0)
	a, b = V(xe, FLOOR0 + 3.4, FRONT_Z + 0.4), V(xe, FLOOR0 + 3.4, rz0)
	Build.part(g, "HandRail", V(0.25, 0.25, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), rail)
	local sign = WB.rect(g, "RampSign", CX + 23.4 + rampLen + 1.5, rz1 + 0.6, CX + 23.4 + rampLen + 4.5, rz1 + 0.7, WALK_Y + 2.6, WALK_Y + 4.2, { color = rgb(30, 56, 44) })
	WB.signText(sign, Enum.NormalId.Back, "STEP-FREE ENTRANCE ←", SERIF, rgb(244, 236, 214), 40)
	WB.rect(g, "RampSignPost", CX + 23.4 + rampLen + 2.9, rz1 + 0.7, CX + 23.4 + rampLen + 3.1, rz1 + 0.9, WALK_Y, WALK_Y + 2.6, rail)
	-- back stoop and steps down to the walk to the lake
	WB.rect(g, "BackStoop", CX - 4, BACK_Z - 1.4, CX + 4, BACK_Z, 0, FLOOR0, STONE)
	for i = 1, 3 do
		WB.rect(g, "BackStep", CX - 3.5, BACK_Z - 1.4 - i * 0.95, CX + 3.5, BACK_Z - 1.4 - (i - 1) * 0.95, 0, FLOOR0 - i * 0.65, STONE)
	end
	-- the flagpole (town flag: green with a cream W), street lamps at the forecourt corners
	local fx, fz = CX - 26, -460.5
	WB.rect(g, "FlagBase", fx - 1.2, fz - 1.2, fx + 1.2, fz + 1.2, WALK_Y, WALK_Y + 0.6, STONE)
	Build.part(g, "FlagPole", V(32, 0.5, 0.5), CFrame.new(fx, WALK_Y + 0.6 + 16, fz) * CFrame.Angles(0, 0, math.pi / 2), { color = WHITE, finish = F.Metal, shape = Enum.PartType.Cylinder })
	Build.part(g, "FlagBall", V(0.9, 0.9, 0.9), CFrame.new(fx, WALK_Y + 33.0, fz), { color = P.Brass, finish = F.Metal, shape = Enum.PartType.Ball })
	local flag = WB.rect(g, "Flag", fx + 0.3, fz - 0.05, fx + 6.3, fz + 0.05, WALK_Y + 28.2, WALK_Y + 32.2, { color = rgb(46, 120, 80), collide = false })
	WB.signText(flag, Enum.NormalId.Back, "W", SERIF, rgb(244, 236, 214), 30)
	WB.signText(flag, Enum.NormalId.Front, "W", SERIF, rgb(244, 236, 214), 30)
	-- (2026-12-24, Julie's lamps: the ones on paving with grass beside them go into the grass) The
	-- west one stands in the grass 1.25 past the forecourt's limestone edge; the east one stays on the
	-- forecourt, as the grass there is the Town Hall lawn (Mrs. Bennett's mowing) and the ramp's sign
	-- stands beside it. docs/world/STREET_LAMPS_PLAN.md.
	WB.lamp(g, V(x0 - 1.85, 0, -458))
	WB.lamp(g, V(x1 - 1.2, WALK_Y, -458))
	-- the east lawn (Town Hall's lawn for Commons lawn care), with two shade trees
	local lawn = WB.rect(g, "TownHallLawn", x1 + 1, BACK_Z, -38, -457, 0, 0.12, L.lawn)
	lawn:SetAttribute("PlannedJobType", "LawnMowing")
	lawn:SetAttribute("PlannedAddress", "Westbridge Town Hall lawn")
	WB.tree(g, "StoreOak", -76, -490, 0.95, 201)
	WB.tree(g, "StoreBlossom", -54, -470, 0.8, 202)
	return g
end

function TownHall.build()
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local wb = workspace:FindFirstChild("Westbridge")
	if not wb then
		wb = Instance.new("Model")
		wb.Name = "Westbridge"
		wb.Parent = workspace
	end
	local commons = wb:FindFirstChild("Commons") or Build.model(wb, "Commons", { Area = "Westbridge Commons" })
	local old = commons:FindFirstChild("TownHall")
	if old then old:Destroy() end
	local gb = workspace:FindFirstChild("WestbridgeGreybox")
	local site = gb and gb:FindFirstChild("Sites") and gb.Sites:FindFirstChild("02 Town Hall")
	WB.setAside(site, "Commons")
	local m = Build.model(commons, "TownHall", { PlaceId = "TownHall", NoGrass = true })
	local house = Home.build(m, ORIGIN, TownHall.Plan, COLORS)
	house.Name = "Building"
	-- (Wave A, 2026-12-20) the lobby sweep's way in for the route guide: the front door (the game's
	-- door prompt opens it)
	WB.workEntrance(house:FindFirstChild("FrontWall") or house, V(CX, FLOOR0, FRONT_Z - 0.5), V(0, 0, 1), "Westbridge Town Hall", "front door")
	toBrick(house)
	task.wait()
	trim(m)
	task.wait()
	portico(m)
	tower(m)
	task.wait()
	interior(m)
	grounds(m)
	return m, WB.finish(m)
end

-- (2026-12-28, Gameplay's find in docs/gameplay/LEVEL_15_BUILD.md) The place as it stands, without rebuilding
-- the hall: the back wall's records shelf has its boxes behind its back panel, inside the wall (z -506 to
-- -505) and out through it beside two windows. Each goes to the room's side of the panel, where shelves()
-- now puts it: moved +Z by the panel's depth and its own (1.5), keeping its x, height, size and colour, so
-- the shelf is as a rebuild would make it. Nothing is added or taken out; the front shelf is right already.
-- A second run moves nothing. Returns a report.
function TownHall.recordsBoxesIn()
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local th = workspace.Westbridge.Commons.TownHall
	local rec = th:FindFirstChild("RecordsRoom", true)
	assert(rec, "TownHall.recordsBoxesIn: no RecordsRoom")
	local moved, kept = 0, 0
	for _, s in rec:GetChildren() do
		local back = s.Name == "RecordsShelf" and s:FindFirstChild("Back")
		-- the back wall's shelf only: its panel is at BACK_Z + 1 to + 1.5
		if back and math.abs(back.Position.Z - (BACK_Z + 1.25)) < 0.1 then
			local pz0 = back.Position.Z - back.Size.Z / 2
			local pz1 = back.Position.Z + back.Size.Z / 2
			for _, b in s:GetChildren() do
				if b.Name == "Box" and b:IsA("BasePart") then
					if b.Position.Z + b.Size.Z / 2 <= pz0 + 0.01 then
						b.CFrame += V(0, 0, (pz1 - pz0) + b.Size.Z)
						moved += 1
					else
						kept += 1
					end
				end
			end
		end
	end
	return string.format("Town Hall's back records shelf: %d boxes moved to the room's side, %d already there", moved, kept)
end

-- (QA, version 155: the records shelves' boxes stand on air) The place as it stands: each records shelf gets the
-- frame shelves() now builds (a plinth, a board under each row above it, a top board, two end boards), read from
-- its own back panel and boxes. Nothing moves and nothing comes out; a shelf that has its boards already is left.
-- Returns a report.
function TownHall.recordsBoards()
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local th = workspace.Westbridge.Commons.TownHall
	local rec = th:FindFirstChild("RecordsRoom", true)
	assert(rec, "TownHall.recordsBoards: no RecordsRoom")
	local wood = { color = rgb(96, 66, 44), finish = F.Hardwood }
	local done, added, already = 0, 0, 0
	for _, s in rec:GetChildren() do
		local back = s.Name == "RecordsShelf" and s:FindFirstChild("Back")
		if back and (s:FindFirstChild("Board") or s:FindFirstChild("Plinth")) then
			already += 1
		elseif back then
			local along = back.Size.X > back.Size.Z
			local bp, bs = back.Position, back.Size
			local a0 = if along then bp.X - bs.X / 2 else bp.Z - bs.Z / 2
			local a1 = if along then bp.X + bs.X / 2 else bp.Z + bs.Z / 2
			local t0, t1, seen, rows = math.huge, -math.huge, {}, {}
			for _, b in s:GetChildren() do
				if b.Name == "Box" and b:IsA("BasePart") then
					local c = if along then b.Position.Z else b.Position.X
					local h = (if along then b.Size.Z else b.Size.X) / 2
					t0, t1 = math.min(t0, c - h), math.max(t1, c + h)
					local y = math.floor((b.Position.Y - b.Size.Y / 2) * 100 + 0.5) / 100
					if not seen[y] then
						seen[y] = true
						table.insert(rows, y)
					end
				end
			end
			if #rows > 0 then
				table.sort(rows)
				added += shelfFrame(s, along, a0, a1, t0, t1, rows, wood)
				done += 1
			end
		end
	end
	return string.format("Town Hall's records shelves: %d given their boards (%d parts), %d had them already", done, added, already)
end

-- (QA's Level 15 play-through, 2026-12-31) The place as it stands: the climb guards trim() now makes, added to the
-- hall's StoneTrim. Nothing moves and nothing comes out; a hall that has them already is left. Returns a report.
function TownHall.climbGuards()
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local t = workspace.Westbridge.Commons.TownHall:FindFirstChild("StoneTrim")
	assert(t, "TownHall.climbGuards: no StoneTrim")
	if t:FindFirstChild("ClimbGuard") then
		return "Town Hall's climb guards: there already, nothing added"
	end
	return string.format("Town Hall's climb guards: %d added", climbGuards(t))
end

return TownHall
