--!strict
-- A suburban lot around a house: lawn, flower beds, front walk, driveway, sidewalk, curb, street,
-- wooden privacy fence. Same local frame as the house (origin at the house's center, front door
-- facing -Z).
--
-- Job sites use the neighborhood's markers (see JobService): the lot Model has Address and
-- LotId; "Lawn" has JobType LawnMowing; the two "GardenBed"s have JobType Gardening with
-- SitePart 1 and 2 (10 x 4 beds, like the map's); "Driveway" has JobType CarWash.
--
-- Grass is a manicured stylized lawn surface (GL_Lawn), not terrain: the art reference has a
-- clean lawn, and terrain grass blades read as shaggy and uncut.

local Build = require(script.Parent.Build)

local Lot = {}

local P = Build.Palette
local F = Build.Finish
local box = Build.box
local V = Vector3.new

-- Street lines (z, front of the lot is -Z)
local WALK_TOP = 0.25
local SIDEWALK_Z0, SIDEWALK_Z1 = -49, -44
local CURB_Z0, CURB_Z1 = -53.6, -53.0
local GUTTER_Z0 = -55.0
local ROAD_Z0, ROAD_Z1 = -77.0, -55.0
local ROAD_TOP = -0.3
local CURB_TOP = 0.3
local LOT_X = 34
local STREET_X = 140 -- the street and sidewalks run on past the lot
local BACK_Z = 40
local DRIVE_X0, DRIVE_X1 = -29, -18

Lot.Spots = {
	-- in the lot's local frame
	Car = CFrame.new((DRIVE_X0 + DRIVE_X1) / 2, WALK_TOP, -6), -- nose toward +Z (the back yard)
	Mailbox = CFrame.new(-15.5, 0, -51.4) * CFrame.Angles(0, math.pi, 0), -- door toward the street
	BigTree = CFrame.new(27, 0, -36),
	StreetTree = CFrame.new(10, 0, -51),
	Dogwood = CFrame.new(23, 0, -20), -- small flowering tree by the front corner
	BackTreeA = CFrame.new(-26, 0, 18),
	BackTreeB = CFrame.new(24, 0, 26),
	FarTreeA = CFrame.new(-20, 0, -86),
	FarTreeB = CFrame.new(18, 0, -86),
	-- shrubs along the foundation and in front of the porch (x, z)
	Shrubs = {
		V(5.2, 0.6, -14.3),
		V(8.2, 0.6, -14.3),
		V(11.2, 0.6, -14.3),
		V(13.9, 0.6, -14.3),
		V(-13.6, 0.6, -21.2),
		V(-10.5, 0.6, -21.2),
		V(-7.4, 0.6, -21.2),
		V(-4.6, 0.6, -21.2),
	},
	-- flower clumps along the front of the shrub strips
	Flowers = {
		V(4.3, 0.6, -15.0),
		V(6.7, 0.6, -15.1),
		V(9.7, 0.6, -15.0),
		V(12.6, 0.6, -15.1),
		V(14.4, 0.6, -15.0),
		V(-12.1, 0.6, -22.1),
		V(-9.0, 0.6, -22.2),
		V(-6.0, 0.6, -22.1),
		V(-3.9, 0.6, -22.2),
	},
}

-- The two flower beds, one each side of the porch (lot frame): x0..x1 across, z0 the front edge,
-- back the house or porch it sits against. The front 4 studs are the gardening job site.
Lot.Beds = {
	{ x0 = 3.6, x1 = 14.9, z0 = -19.6, back = -13.1 }, -- beside the porch, under the living room window
	{ x0 = -14.9, x1 = -3.4, z0 = -26.6, back = -20.0 }, -- in front of the porch
}
local BED_TOP = 0.85 -- mulch surface
local EDGE_TOP = 1.1 -- top of the stone border
Lot.BedTop = BED_TOP

-- Concrete paving with real joints: slabs a little apart over a darker bed.
local function paving(
	parent: Instance,
	name: string,
	f: CFrame,
	x0: number,
	x1: number,
	z0: number,
	z1: number,
	slab: number,
	alongZ: boolean
)
	local m = Build.model(parent, name)
	box(
		m,
		"Bed",
		f,
		V(x0, -0.4, z0),
		V(x1, WALK_TOP - 0.06, z1),
		{ color = Color3.fromRGB(150, 146, 140), finish = F.Concrete }
	)
	local len = if alongZ then z1 - z0 else x1 - x0
	local n = math.max(1, math.floor(len / slab + 0.5))
	local step = len / n
	local gap = 0.07
	local parts = {}
	for i = 0, n - 1 do
		local a, b = i * step + gap, (i + 1) * step - gap
		if alongZ then
			table.insert(
				parts,
				box(
					nil,
					"Slab",
					f,
					V(x0 + gap, WALK_TOP - 0.3, z0 + a),
					V(x1 - gap, WALK_TOP, z0 + b),
					{ color = P.Concrete, finish = F.Concrete }
				)
			)
		else
			table.insert(
				parts,
				box(
					nil,
					"Slab",
					f,
					V(x0 + a, WALK_TOP - 0.3, z0 + gap),
					V(x0 + b, WALK_TOP, z1 - gap),
					{ color = P.Concrete, finish = F.Concrete }
				)
			)
		end
	end
	Build.merge(m, "Slabs", parts, true)
	return m
end

-- Wooden privacy fence from the frame's origin along +X: posts with caps, rails, board pickets
-- with dog-ear tops. Built in 8-stud sections, each one solid piece.
function Lot.fence(parent: Instance, f: CFrame, length: number, height: number)
	local m = Build.model(parent, "Fence")
	local sections = math.max(1, math.floor(length / 8 + 0.5))
	local secLen = length / sections
	local wood = P.Fence
	for s = 0, sections - 1 do
		local x0 = s * secLen
		local parts = {}
		table.insert(
			parts,
			box(
				nil,
				"Post",
				f,
				V(x0 - 0.35, -0.5, -0.35),
				V(x0 + 0.35, height + 0.4, 0.35),
				{ color = wood:Lerp(Color3.new(0, 0, 0), 0.06), finish = F.Wood }
			)
		)
		table.insert(
			parts,
			box(
				nil,
				"PostCap",
				f,
				V(x0 - 0.48, height + 0.4, -0.48),
				V(x0 + 0.48, height + 0.62, 0.48),
				{ color = wood, finish = F.Wood }
			)
		)
		for _, y in { 0.9, height - 1.0 } do
			table.insert(
				parts,
				box(
					nil,
					"Rail",
					f,
					V(x0, y, 0.1),
					V(x0 + secLen, y + 0.5, 0.4),
					{ color = wood:Lerp(Color3.new(0, 0, 0), 0.08), finish = F.Wood }
				)
			)
		end
		local boards = math.floor(secLen / 0.62)
		local bw = secLen / boards
		for b = 0, boards - 1 do
			local bx = x0 + b * bw
			local tone = wood:Lerp(Color3.fromRGB(180, 140, 90), ((b * 7 + s * 3) % 5) / 12)
			table.insert(
				parts,
				box(
					nil,
					"Board",
					f,
					V(bx + 0.03, 0.15, -0.12),
					V(bx + bw - 0.03, height - 0.18, 0.08),
					{ color = tone, finish = F.Wood }
				)
			)
			-- dog-ear top: a narrower cap so each board top looks clipped at the corners
			table.insert(
				parts,
				box(
					nil,
					"BoardTop",
					f,
					V(bx + 0.12, height - 0.18, -0.12),
					V(bx + bw - 0.12, height, 0.08),
					{ color = tone, finish = F.Wood }
				)
			)
		end
		Build.merge(m, "Section", parts, true)
	end
	box(
		m,
		"EndPost",
		f,
		V(length - 0.35, -0.5, -0.35),
		V(length + 0.35, height + 0.4, 0.35),
		{ color = wood, finish = F.Wood }
	)
	return m
end

export type LotInfo = { address: string, lotId: string }

-- Builds the lot (not the house) in frame `origin`.
function Lot.build(parent: Instance, origin: CFrame, info: LotInfo): Model
	local lot = Build.model(parent, info.lotId, { Address = info.address, LotId = info.lotId })
	local f = origin

	-- the ground: manicured lawn on both sides of the street (the road sits lower, between them)
	local ground = Build.model(lot, "Ground")
	local grass = { color = Color3.fromRGB(186, 158, 255), finish = F.Lawn } -- tint pulls the texture's green toward a natural lawn
	box(ground, "Grass", f, V(-140, -2, CURB_Z1), V(140, 0, 420), grass)
	box(ground, "Grass", f, V(-140, -2, -420), V(140, 0, ROAD_Z0 - 2.0), grass)
	-- open lawn out to the horizon on both ends of the street
	box(ground, "Grass", f, V(-420, -2, -420), V(-140, 0, 420), grass)
	box(ground, "Grass", f, V(140, -2, -420), V(420, 0, 420), grass)

	-- the lawn job site: an invisible marker over the front lawn
	local lawn = box(
		lot,
		"Lawn",
		f,
		V(-16.5, 0, -43.5),
		V(32, 0.3, -26.5),
		{ transparency = 1, collide = false, shadow = false }
	)
	lawn:SetAttribute("JobType", "LawnMowing")
	lawn:SetAttribute("Address", info.address)
	lawn.CanQuery = false

	-- flower beds: one mulch bed on each side of the porch with a single stone edge. Shrubs grow
	-- along the back (against the house or porch); the open front part is the gardening job site.
	local beds = Lot.Beds
	local mulch = { color = P.Mulch, finish = F.Mulch }
	for i, b in beds do
		local split = b.z0 + 4 -- where the job's planting area ends and the shrub row begins
		local bed = box(lot, "GardenBed", f, V(b.x0, 0, b.z0), V(b.x1, BED_TOP, split), mulch)
		bed:SetAttribute("JobType", "Gardening")
		bed:SetAttribute("Address", info.address)
		bed:SetAttribute("SitePart", i)
		box(lot, "ShrubBed", f, V(b.x0, 0, split), V(b.x1, BED_TOP, b.back), mulch)
		local edge = {}
		local e = 0.55
		for _, r in
			{
				{ V(b.x0 - e, 0, b.z0 - e), V(b.x1 + e, EDGE_TOP, b.z0) },
				{ V(b.x0 - e, 0, b.z0), V(b.x0, EDGE_TOP, b.back) },
				{ V(b.x1, 0, b.z0), V(b.x1 + e, EDGE_TOP, b.back) },
			}
		do
			table.insert(
				edge,
				box(nil, "Edging", f, r[1], r[2], {
					color = Color3.fromRGB(198, 164, 124), -- warm sandstone
					finish = { material = Enum.Material.Cobblestone },
				})
			)
		end
		Build.merge(lot, "BedEdging", edge, true)
	end

	-- front walk from the porch steps to the sidewalk, sidewalk, driveway
	paving(lot, "FrontWalk", f, -3.0, 1.6, -44, -23.3, 4.2, true)
	paving(lot, "Sidewalk", f, -STREET_X, STREET_X, SIDEWALK_Z0, SIDEWALK_Z1, 5, false)
	paving(lot, "DrivewaySlabs", f, DRIVE_X0, DRIVE_X1, SIDEWALK_Z1, 6, 10, true)
	local site = box(
		lot,
		"Driveway",
		f,
		V(DRIVE_X0, 0, SIDEWALK_Z1),
		V(DRIVE_X1, WALK_TOP + 0.01, 6),
		{ transparency = 1, collide = false, shadow = false }
	)
	site:SetAttribute("JobType", "CarWash")
	site:SetAttribute("Address", info.address)
	site.CanQuery = false
	-- driveway apron across the tree lawn
	box(
		lot,
		"Apron",
		f,
		V(DRIVE_X0 - 1.2, -0.4, CURB_Z1),
		V(DRIVE_X1 + 1.2, 0.0, SIDEWALK_Z0),
		{ color = P.Concrete, finish = F.Concrete }
	)

	-- curb, gutter and street; the curb drops at the driveway
	local street = Build.model(lot, "Street")
	local function curbRun(x0: number, x1: number, top: number)
		box(
			street,
			"Curb",
			f,
			V(x0, -1.0, CURB_Z0),
			V(x1, top, CURB_Z1),
			{ color = P.Concrete, finish = F.Concrete }
		)
	end
	curbRun(-STREET_X, DRIVE_X0 - 1.2, CURB_TOP)
	curbRun(DRIVE_X0 - 1.2, DRIVE_X1 + 1.2, ROAD_TOP + 0.12)
	curbRun(DRIVE_X1 + 1.2, STREET_X, CURB_TOP)
	box(
		street,
		"Gutter",
		f,
		V(-STREET_X, -1.0, GUTTER_Z0),
		V(STREET_X, ROAD_TOP + 0.04, CURB_Z0),
		{ color = Color3.fromRGB(176, 172, 166), finish = F.Concrete }
	)
	box(
		street,
		"Road",
		f,
		V(-STREET_X, -3, ROAD_Z0),
		V(STREET_X, ROAD_TOP, ROAD_Z1),
		{ color = P.Asphalt, finish = F.Asphalt }
	)
	local dashes = {}
	local x = -STREET_X + 2
	while x < STREET_X - 8 do
		table.insert(
			dashes,
			box(
				nil,
				"Dash",
				f,
				V(x, ROAD_TOP, -66.25),
				V(x + 6, ROAD_TOP + 0.03, -65.75),
				{ color = Color3.fromRGB(236, 196, 70), collide = false, shadow = false }
			)
		)
		x += 14
	end
	Build.merge(street, "CenterLine", dashes)
	-- far side: gutter, curb, tree lawn and sidewalk
	box(
		street,
		"FarGutter",
		f,
		V(-STREET_X, -1.0, ROAD_Z0 - 1.4),
		V(STREET_X, ROAD_TOP + 0.04, ROAD_Z0),
		{ color = Color3.fromRGB(176, 172, 166), finish = F.Concrete }
	)
	box(
		street,
		"FarCurb",
		f,
		V(-STREET_X, -1.0, ROAD_Z0 - 2.0),
		V(STREET_X, CURB_TOP, ROAD_Z0 - 1.4),
		{ color = P.Concrete, finish = F.Concrete }
	)
	paving(street, "FarSidewalk", f, -STREET_X, STREET_X, ROAD_Z0 - 11.0, ROAD_Z0 - 6.0, 5, false)

	-- wooden privacy fence around the back yard
	local fh = 6.5
	Lot.fence(lot, f * CFrame.new(-LOT_X, 0, BACK_Z), LOT_X * 2, fh)
	local fz0 = 3.0
	for _, sx in { -1, 1 } do
		-- side fence from beside the house to the back corner
		local side = f * CFrame.new(sx * LOT_X, 0, fz0) * CFrame.Angles(0, -math.rad(90), 0)
		Lot.fence(lot, side, BACK_Z - fz0, fh)
	end
	-- returns from the side fences to the house; the driveway side leaves the drive open
	Lot.fence(lot, f * CFrame.new(15.3, 0, fz0), LOT_X - 15.3, fh)
	Lot.fence(lot, f * CFrame.new(-LOT_X, 0, fz0), DRIVE_X0 + LOT_X, fh)
	Lot.fence(lot, f * CFrame.new(DRIVE_X1, 0, fz0), -15.3 - DRIVE_X1, fh)
	return lot
end

return Lot
