--!strict
-- Reusable architectural pieces for The Grind Line house kit. Every piece is built from a frame:
--
--   * Openings (windows, doors, vents) take a "face frame": origin on the wall's OUTER face at the
--     bottom center of the opening, +X to the right as seen from outside, +Y up, +Z out of the wall.
--   * Columns and railings take a frame at their bottom center, +X along the railing.
--   * The roof takes a frame at the middle of the wall tops, ridge along +Z.
--
-- Same-colored parts of a piece are merged into one solid (Build.merge), so a window's trim, sash
-- and grid bars are one smooth white piece and each louvered shutter is one navy piece.

local Build = require(script.Parent.Build)
local Shade = require(script.Parent.Shade)

local Pieces = {}

local P = Build.Palette
local F = Build.Finish
local box = Build.box

export type WindowOpts = {
	w: number,
	h: number,
	wall: number, -- wall thickness (jambs line the whole opening)
	cols: number?,
	rows: number?,
	shutters: boolean?,
	trim: Color3?,
	accent: Color3?,
}

-- Louvered shutter, `w` wide and `h` tall, built at the frame's bottom center (back on the wall).
local function shutter(parent: Instance, f: CFrame, w: number, h: number, color: Color3): Instance
	local parts = {}
	local depth = 0.16
	local function add(name, a, b)
		table.insert(parts, box(nil, name, f, a, b, { color = color }))
	end
	local stile = 0.2
	add("StileL", Vector3.new(-w / 2, 0, 0), Vector3.new(-w / 2 + stile, h, depth))
	add("StileR", Vector3.new(w / 2 - stile, 0, 0), Vector3.new(w / 2, h, depth))
	add("RailB", Vector3.new(-w / 2, 0, 0), Vector3.new(w / 2, 0.34, depth))
	add("RailT", Vector3.new(-w / 2, h - 0.3, 0), Vector3.new(w / 2, h, depth))
	local midY = h * 0.42
	add("RailM", Vector3.new(-w / 2, midY, 0), Vector3.new(w / 2, midY + 0.24, depth))
	add("Back", Vector3.new(-w / 2 + stile, 0, 0), Vector3.new(w / 2 - stile, h, 0.03))
	-- louvers: slats tilted 40 degrees, one every 0.26 studs
	local function louvers(y0, y1)
		local y = y0 + 0.16
		while y < y1 - 0.1 do
			local slat = Build.part(
				nil,
				"Louver",
				Vector3.new(w - stile * 2 + 0.02, 0.05, 0.2),
				f * CFrame.new(0, y, depth * 0.55) * CFrame.Angles(math.rad(40), 0, 0),
				{ color = color }
			)
			table.insert(parts, slat)
			y += 0.26
		end
	end
	louvers(0.34, midY)
	louvers(midY + 0.24, h - 0.3)
	return Build.merge(parent, "Shutter", parts)
end

-- Shutters are the same for every window of one size, so each is built once and copied.
local shutterCache: { [string]: Instance } = {}
function Pieces.resetCache()
	shutterCache = {}
end

local function placeShutter(parent: Instance, f: CFrame, w: number, h: number, color: Color3)
	local key = string.format("%.2f:%.2f:%s", w, h, color:ToHex())
	local master = shutterCache[key]
	if master and master.Parent then
		local copy = master:Clone()
		copy.Parent = parent
		local m = master :: any
		local masterFrame = m:GetAttribute("Frame")
		if copy:IsA("BasePart") and typeof(masterFrame) == "CFrame" then
			copy.CFrame = f * masterFrame:Inverse() * (master :: BasePart).CFrame
		end
		return copy
	end
	local made = shutter(parent, f, w, h, color)
	if made:IsA("BasePart") then
		made:SetAttribute("Frame", f)
		shutterCache[key] = made
	end
	return made
end

-- Trim around an opening: side casings, a thick head with a cap, and (windows) a sill and apron.
local function casing(parts: { BasePart }, f: CFrame, w: number, h: number, isDoor: boolean, color: Color3)
	local T = if isDoor then 0.55 else 0.45
	local proud = 0.22
	local function add(name, a, b)
		table.insert(parts, box(nil, name, f, a, b, { color = color }))
	end
	local bottom = if isDoor then 0 else -0.05
	add("CasingL", Vector3.new(-w / 2 - T, bottom, 0), Vector3.new(-w / 2, h, proud))
	add("CasingR", Vector3.new(w / 2, bottom, 0), Vector3.new(w / 2 + T, h, proud))
	add("Head", Vector3.new(-w / 2 - T - 0.1, h, 0), Vector3.new(w / 2 + T + 0.1, h + 0.75, proud + 0.05))
	add(
		"HeadCap",
		Vector3.new(-w / 2 - T - 0.3, h + 0.75, 0),
		Vector3.new(w / 2 + T + 0.3, h + 0.97, proud + 0.32)
	)
	if isDoor then
		add("PlinthL", Vector3.new(-w / 2 - T - 0.06, 0, 0), Vector3.new(-w / 2, 0.9, proud + 0.08))
		add("PlinthR", Vector3.new(w / 2, 0, 0), Vector3.new(w / 2 + T + 0.06, 0.9, proud + 0.08))
	else
		add("Sill", Vector3.new(-w / 2 - T - 0.25, -0.3, 0), Vector3.new(w / 2 + T + 0.25, 0, proud + 0.45))
		add("Apron", Vector3.new(-w / 2 - T + 0.1, -0.75, 0), Vector3.new(w / 2 + T - 0.1, -0.3, proud * 0.6))
	end
end

-- Jamb boards lining the opening through the wall, plus the inside casing.
local function jambs(
	parts: { BasePart },
	f: CFrame,
	w: number,
	h: number,
	wall: number,
	isDoor: boolean,
	color: Color3
)
	local function add(name, a, b)
		table.insert(parts, box(nil, name, f, a, b, { color = color }))
	end
	local j = 0.12
	add("JambL", Vector3.new(-w / 2, 0, -wall), Vector3.new(-w / 2 + j, h, 0))
	add("JambR", Vector3.new(w / 2 - j, 0, -wall), Vector3.new(w / 2, h, 0))
	add("JambT", Vector3.new(-w / 2, h - j, -wall), Vector3.new(w / 2, h, 0))
	if not isDoor then
		add("Stool", Vector3.new(-w / 2 - 0.2, 0, -wall - 0.35), Vector3.new(w / 2 + 0.2, 0.14, 0))
	end
	-- inside casing
	local T = 0.4
	local z0, z1 = -wall - 0.12, -wall
	add("InCasingL", Vector3.new(-w / 2 - T, if isDoor then 0 else -0.5, z0), Vector3.new(-w / 2, h, z1))
	add("InCasingR", Vector3.new(w / 2, if isDoor then 0 else -0.5, z0), Vector3.new(w / 2 + T, h, z1))
	add("InHead", Vector3.new(-w / 2 - T - 0.08, h, z0), Vector3.new(w / 2 + T + 0.08, h + 0.5, z1))
	if not isDoor then
		add("InApron", Vector3.new(-w / 2 - T + 0.1, -0.5, z0), Vector3.new(w / 2 + T - 0.1, 0, z1))
	end
end

-- A double-hung window with a grid in each sash, white trim, louvered shutters and glass.
-- `f` is the face frame at the bottom center of the opening (the sill line).
function Pieces.window(parent: Instance, f: CFrame, o: WindowOpts): Model
	local w, h, wall = o.w, o.h, o.wall
	local trim = o.trim or P.Trim
	local m = Build.model(parent, "Window")
	local parts: { BasePart } = {}
	casing(parts, f, w, h, false, trim)
	jambs(parts, f, w, h, wall, false, trim)

	-- sashes, set back into the wall
	local z0, z1 = -0.62, -0.36
	local function add(name, a, b)
		table.insert(parts, box(nil, name, f, a, b, { color = trim }))
	end
	local s = 0.22
	add("SashL", Vector3.new(-w / 2 + 0.1, 0.1, z0), Vector3.new(-w / 2 + 0.1 + s, h - 0.1, z1))
	add("SashR", Vector3.new(w / 2 - 0.1 - s, 0.1, z0), Vector3.new(w / 2 - 0.1, h - 0.1, z1))
	add("SashB", Vector3.new(-w / 2 + 0.1, 0.1, z0), Vector3.new(w / 2 - 0.1, 0.42, z1))
	add("SashT", Vector3.new(-w / 2 + 0.1, h - 0.1 - s, z0), Vector3.new(w / 2 - 0.1, h - 0.1, z1))
	local mid = h / 2
	add(
		"MeetingRail",
		Vector3.new(-w / 2 + 0.1, mid - 0.12, z0 - 0.04),
		Vector3.new(w / 2 - 0.1, mid + 0.12, z1 + 0.04)
	)

	-- grid bars over the glass in each sash
	local cols, rows = o.cols or 3, o.rows or 2
	local gx0, gx1 = -w / 2 + 0.1 + s, w / 2 - 0.1 - s
	local bar = 0.09
	for _, sash in { { 0.42, mid - 0.12 }, { mid + 0.12, h - 0.1 - s } } do
		local y0, y1 = sash[1], sash[2]
		for c = 1, cols - 1 do
			local x = gx0 + (gx1 - gx0) * c / cols
			add("GridV", Vector3.new(x - bar / 2, y0, -0.5), Vector3.new(x + bar / 2, y1, -0.4))
		end
		for r = 1, rows - 1 do
			local y = y0 + (y1 - y0) * r / rows
			add("GridH", Vector3.new(gx0, y - bar / 2, -0.5), Vector3.new(gx1, y + bar / 2, -0.4))
		end
	end
	Build.merge(m, "Trim", parts)

	box(m, "Glass", f, Vector3.new(-w / 2 + 0.2, 0.3, -0.54), Vector3.new(w / 2 - 0.2, h - 0.2, -0.5), {
		color = P.Glass,
		finish = F.Glass,
		transparency = 0.18,
		reflectance = 0.25,
		shadow = false,
	})
	-- soft shade at the top of the recess, under the head trim
	Shade.strip(
		m,
		f * Vector3.new(0, h - 0.75, -0.47),
		f:VectorToWorldSpace(Vector3.new(0, 0, 1)),
		f:VectorToWorldSpace(Vector3.new(0, 1, 0)),
		w - 0.4,
		1.1,
		0.45
	)

	if o.shutters ~= false then
		local sw = w * 0.5
		local T = 0.45
		local accent = o.accent or P.Navy
		placeShutter(m, f * CFrame.new(-w / 2 - T - 0.08 - sw / 2, -0.02, 0), sw, h + 0.05, accent)
		placeShutter(m, f * CFrame.new(w / 2 + T + 0.08 + sw / 2, -0.02, 0), sw, h + 0.05, accent)
	end
	return m
end

export type DoorOpts = {
	w: number,
	h: number,
	wall: number,
	trim: Color3?,
	accent: Color3?,
	openAngle: number?,
}

-- A six-panel entry door that swings open (see DoorService), with casing, jambs and threshold.
-- The door model is tagged "Door"; its "Hinge" part is the pivot and everything else is welded
-- to it.
function Pieces.door(parent: Instance, f: CFrame, o: DoorOpts): Model
	local w, h, wall = o.w, o.h, o.wall
	local trim = o.trim or P.Trim
	local accent = o.accent or P.Navy
	local frame = Build.model(parent, "DoorFrame")
	local parts: { BasePart } = {}
	casing(parts, f, w, h, true, trim)
	jambs(parts, f, w, h, wall, true, trim)
	Build.merge(frame, "Trim", parts)
	box(
		frame,
		"Threshold",
		f,
		Vector3.new(-w / 2, 0, -wall),
		Vector3.new(w / 2, 0.1, 0.3),
		{ color = P.Brass, finish = F.Metal }
	)

	local door = Build.model(parent, "Door", { OpenAngle = o.openAngle or 95 })
	door:AddTag("Door")
	local gap = 0.08
	local x0, x1 = -w / 2 + 0.12 + gap, w / 2 - 0.12 - gap
	local zf, zb = -0.3, -0.66 -- slab front and back faces
	local hinge =
		box(door, "Hinge", f, Vector3.new(x0 - 0.05, 0.1, zb), Vector3.new(x0 + 0.05, h - 0.12, zf), {
			transparency = 1,
			collide = false,
			shadow = false,
		})
	local slabParts: { BasePart } = {}
	table.insert(
		slabParts,
		box(nil, "Slab", f, Vector3.new(x0, 0.1, zb), Vector3.new(x1, h - 0.12 - gap, zf), { color = accent })
	)
	-- raised panels on both faces: 2 columns x 3 rows, each a two-step raised field
	local dw = x1 - x0
	local stile = 0.42
	local pw = (dw - stile * 3) / 2
	local rowsY = { { 0.55, 2.35 }, { 2.85, 5.15 }, { 5.55, h - 0.6 } }
	for _, ry in rowsY do
		for c = 0, 1 do
			local px0 = x0 + stile + c * (pw + stile)
			for _, side in { 1, -1 } do
				local face = if side == 1 then zf else zb
				table.insert(
					slabParts,
					box(
						nil,
						"Panel",
						f,
						Vector3.new(px0, ry[1], face),
						Vector3.new(px0 + pw, ry[2], face + side * 0.06),
						{ color = accent }
					)
				)
				table.insert(
					slabParts,
					box(
						nil,
						"PanelField",
						f,
						Vector3.new(px0 + 0.16, ry[1] + 0.16, face),
						Vector3.new(px0 + pw - 0.16, ry[2] - 0.16, face + side * 0.11),
						{ color = accent }
					)
				)
			end
		end
	end
	local slab = Build.merge(door, "Slab", slabParts, true) :: BasePart
	local hardware: { BasePart } = { slab }
	for _, side in { 1, -1 } do
		local face = if side == 1 then zf else zb
		local kx = x1 - 0.42
		table.insert(
			hardware,
			Build.part(
				door,
				"Rose",
				Vector3.new(0.34, 0.34, 0.08),
				f * CFrame.new(kx, 3.4, face + side * 0.04),
				{ color = P.Brass, finish = F.Metal, shape = Enum.PartType.Cylinder, collide = false }
			)
		)
		hardware[#hardware].CFrame = f
			* CFrame.new(kx, 3.4, face + side * 0.04)
			* CFrame.Angles(0, math.rad(90), 0)
		table.insert(
			hardware,
			Build.part(
				door,
				"Knob",
				Vector3.new(0.3, 0.3, 0.3),
				f * CFrame.new(kx, 3.4, face + side * 0.2),
				{ color = P.Brass, finish = F.Metal, shape = Enum.PartType.Ball, collide = false }
			)
		)
		table.insert(
			hardware,
			Build.part(
				door,
				"Deadbolt",
				Vector3.new(0.24, 0.24, 0.08),
				f * CFrame.new(kx, 4.2, face + side * 0.04) * CFrame.Angles(0, math.rad(90), 0),
				{ color = P.Brass, finish = F.Metal, shape = Enum.PartType.Cylinder, collide = false }
			)
		)
	end
	door.PrimaryPart = hinge
	Build.weldTo(hinge, hardware)
	return door
end

-- Square porch column: plinth, shaft, neck ring and capital.
function Pieces.column(parent: Instance, f: CFrame, height: number, color: Color3?): Instance
	local c = color or P.Trim
	local parts = {
		box(nil, "Plinth", f, Vector3.new(-0.7, 0, -0.7), Vector3.new(0.7, 0.85, 0.7), { color = c }),
		box(nil, "PlinthCap", f, Vector3.new(-0.6, 0.85, -0.6), Vector3.new(0.6, 1.05, 0.6), { color = c }),
		box(
			nil,
			"Shaft",
			f,
			Vector3.new(-0.48, 1.05, -0.48),
			Vector3.new(0.48, height - 0.7, 0.48),
			{ color = c }
		),
		box(
			nil,
			"Neck",
			f,
			Vector3.new(-0.58, height - 0.7, -0.58),
			Vector3.new(0.58, height - 0.45, 0.58),
			{ color = c }
		),
		box(
			nil,
			"Capital",
			f,
			Vector3.new(-0.74, height - 0.45, -0.74),
			Vector3.new(0.74, height, 0.74),
			{ color = c }
		),
	}
	return Build.merge(parent, "Column", parts, true)
end

-- Porch railing from the frame's origin along +X for `length`, with balusters.
function Pieces.railing(parent: Instance, f: CFrame, length: number, height: number, color: Color3?): Instance
	local c = color or P.Trim
	local parts = {
		box(
			nil,
			"TopRail",
			f,
			Vector3.new(0, height - 0.28, -0.24),
			Vector3.new(length, height, 0.24),
			{ color = c }
		),
		box(
			nil,
			"TopRailBase",
			f,
			Vector3.new(0, height - 0.42, -0.16),
			Vector3.new(length, height - 0.28, 0.16),
			{ color = c }
		),
		box(
			nil,
			"BottomRail",
			f,
			Vector3.new(0, 0.32, -0.17),
			Vector3.new(length, 0.58, 0.17),
			{ color = c }
		),
	}
	local n = math.max(1, math.floor(length / 0.62))
	local step = length / n
	for i = 0, n - 1 do
		local x = step * (i + 0.5)
		table.insert(
			parts,
			box(
				nil,
				"Baluster",
				f,
				Vector3.new(x - 0.11, 0.58, -0.11),
				Vector3.new(x + 0.11, height - 0.42, 0.11),
				{ color = c }
			)
		)
	end
	return Build.merge(parent, "Railing", parts, true)
end

-- Louvered gable vent, centered on the face frame's origin.
function Pieces.gableVent(parent: Instance, f: CFrame, w: number, h: number, color: Color3?)
	local c = color or P.Trim
	local parts = {
		box(
			nil,
			"FrameL",
			f,
			Vector3.new(-w / 2 - 0.4, -h / 2 - 0.4, 0),
			Vector3.new(-w / 2, h / 2 + 0.4, 0.3),
			{ color = c }
		),
		box(
			nil,
			"FrameR",
			f,
			Vector3.new(w / 2, -h / 2 - 0.4, 0),
			Vector3.new(w / 2 + 0.4, h / 2 + 0.4, 0.3),
			{ color = c }
		),
		box(
			nil,
			"FrameT",
			f,
			Vector3.new(-w / 2, h / 2, 0),
			Vector3.new(w / 2, h / 2 + 0.4, 0.3),
			{ color = c }
		),
		box(
			nil,
			"FrameB",
			f,
			Vector3.new(-w / 2 - 0.55, -h / 2 - 0.55, 0),
			Vector3.new(w / 2 + 0.55, -h / 2, 0.42),
			{ color = c }
		),
		box(
			nil,
			"Cap",
			f,
			Vector3.new(-w / 2 - 0.6, h / 2 + 0.4, 0),
			Vector3.new(w / 2 + 0.6, h / 2 + 0.6, 0.45),
			{ color = c }
		),
	}
	local y = -h / 2 + 0.2
	while y < h / 2 - 0.1 do
		table.insert(
			parts,
			Build.part(
				nil,
				"Louver",
				Vector3.new(w, 0.06, 0.32),
				f * CFrame.new(0, y, 0.08) * CFrame.Angles(math.rad(45), 0, 0),
				{ color = c }
			)
		)
		y += 0.3
	end
	local m = Build.model(parent, "GableVent")
	Build.merge(m, "Trim", parts)
	box(
		m,
		"Back",
		f,
		Vector3.new(-w / 2, -h / 2, -0.1),
		Vector3.new(w / 2, h / 2, -0.02),
		{ color = Color3.fromRGB(40, 40, 44), collide = false }
	)
end

export type RoofOpts = {
	halfW: number, -- half the span across the ridge (wall outer face to center)
	length: number, -- wall length along the ridge
	pitch: number, -- degrees
	eave: number, -- overhang past the side walls
	rake: number, -- overhang past the gable walls
	thick: number,
	roof: Color3?,
	trim: Color3?,
	gable: Color3?, -- siding color for the gable triangles (nil = no gable walls)
	gableDepth: number?,
	gutters: boolean?,
	downspoutTo: number?, -- ground height for downspouts
}

-- A gable roof: two shingled planes, ridge cap, fascia, rake boards, soffits, gutters and
-- downspouts, and (optionally) the sided gable triangles. Returns the ridge top height.
function Pieces.gableRoof(parent: Instance, f: CFrame, o: RoofOpts): number
	local m = Build.model(parent, "Roof")
	local th = math.rad(o.pitch)
	local cos, sin, tan = math.cos(th), math.sin(th), math.tan(th)
	local roofColor = o.roof or P.Roof
	local trim = o.trim or P.Trim
	local t = o.thick
	local ridgeY = o.halfW * tan + t / cos
	local run = o.halfW + o.eave
	local L = run / cos + 0.05
	local len = o.length + o.rake * 2
	local eaveTop = ridgeY - run * tan

	for _, s in { 1, -1 } do
		local d = Vector3.new(s * cos, -sin, 0) -- down the slope
		local n = Vector3.new(s * sin, cos, 0) -- up out of the roof
		local x = Vector3.new(0, 0, 1)
		local mid = Vector3.new(0, ridgeY, 0) + d * (L / 2)
		local plane = Build.part(
			m,
			"RoofPlane",
			Vector3.new(len, t, L),
			f * CFrame.fromMatrix(mid - n * (t / 2), x, n),
			{
				color = roofColor,
				finish = F.Shingles,
			}
		)
		plane:SetAttribute("Side", s)

		-- rake boards and rake soffits at both gable ends
		for _, e in { 1, -1 } do
			local z = e * (len / 2 + 0.12)
			local c = Vector3.new(mid.X, mid.Y, z) - n * 0.42
			Build.part(
				m,
				"RakeBoard",
				Vector3.new(L + 0.2, 1.0, 0.36),
				f * CFrame.fromMatrix(c, d, n),
				{ color = trim }
			)
			local zs = e * (o.length / 2 + o.rake / 2)
			local cs = Vector3.new(mid.X, mid.Y, zs) - n * (t + 0.09)
			Build.part(
				m,
				"RakeSoffit",
				Vector3.new(L, 0.14, o.rake),
				f * CFrame.fromMatrix(cs, d, n),
				{ color = trim, collide = false }
			)
		end

		-- fascia, soffit, gutter and downspouts along the eave
		local fx = s * run
		box(
			m,
			"Fascia",
			f,
			Vector3.new(fx, eaveTop - 1.0, -len / 2),
			Vector3.new(fx + s * 0.3, eaveTop + 0.05, len / 2),
			{ color = trim }
		)
		box(
			m,
			"Soffit",
			f,
			Vector3.new(s * o.halfW, eaveTop - 1.0, -len / 2),
			Vector3.new(fx, eaveTop - 0.86, len / 2),
			{ color = trim, collide = false }
		)
		if o.gutters ~= false then
			local gx0 = fx + s * 0.3
			local gutter = {
				box(
					nil,
					"GutterBack",
					f,
					Vector3.new(gx0, eaveTop - 0.75, -len / 2),
					Vector3.new(gx0 + s * 0.08, eaveTop - 0.1, len / 2),
					{ color = trim }
				),
				box(
					nil,
					"GutterBottom",
					f,
					Vector3.new(gx0, eaveTop - 0.75, -len / 2),
					Vector3.new(gx0 + s * 0.62, eaveTop - 0.62, len / 2),
					{ color = trim }
				),
				box(
					nil,
					"GutterFront",
					f,
					Vector3.new(gx0 + s * 0.5, eaveTop - 0.75, -len / 2),
					Vector3.new(gx0 + s * 0.66, eaveTop - 0.05, len / 2),
					{ color = trim }
				),
				box(
					nil,
					"GutterLip",
					f,
					Vector3.new(gx0 + s * 0.42, eaveTop - 0.12, -len / 2),
					Vector3.new(gx0 + s * 0.72, eaveTop - 0.02, len / 2),
					{ color = trim }
				),
				box(
					nil,
					"GutterEndA",
					f,
					Vector3.new(gx0, eaveTop - 0.75, len / 2 - 0.08),
					Vector3.new(gx0 + s * 0.66, eaveTop - 0.1, len / 2),
					{ color = trim }
				),
				box(
					nil,
					"GutterEndB",
					f,
					Vector3.new(gx0, eaveTop - 0.75, -len / 2),
					Vector3.new(gx0 + s * 0.66, eaveTop - 0.1, -len / 2 + 0.08),
					{ color = trim }
				),
			}
			Build.merge(m, "Gutter", gutter)
			if o.downspoutTo then
				local ground = o.downspoutTo
				for _, e in { 1, -1 } do
					local z = e * (o.length / 2 - 0.9)
					local dx = s * o.halfW
					local spout = {
						-- from the gutter back to the wall, down the wall, out at the bottom
						box(
							nil,
							"Elbow",
							f,
							Vector3.new(gx0 + s * 0.35, eaveTop - 1.6, z - 0.22),
							Vector3.new(dx + s * 0.2, eaveTop - 1.15, z + 0.22),
							{ color = trim }
						),
						box(
							nil,
							"Drop",
							f,
							Vector3.new(gx0 + s * 0.12, eaveTop - 1.6, z - 0.22),
							Vector3.new(gx0 + s * 0.56, eaveTop - 0.7, z + 0.22),
							{ color = trim }
						),
						box(
							nil,
							"Pipe",
							f,
							Vector3.new(dx + s * 0.18, ground + 1.2, z - 0.22),
							Vector3.new(dx + s * 0.62, eaveTop - 1.15, z + 0.22),
							{ color = trim }
						),
						box(
							nil,
							"Shoe",
							f,
							Vector3.new(dx + s * 0.18, ground + 0.15, z - 0.22),
							Vector3.new(dx + s * 1.5, ground + 1.2, z + 0.22),
							{ color = trim }
						),
					}
					Build.merge(m, "Downspout", spout)
				end
			end
		end

		-- sided gable triangle (half), from the wall top up to the roof's underside
		if o.gable then
			local depth = o.gableDepth or 0.6
			local rise = o.halfW * tan
			for _, e in { 1, -1 } do
				local zc = e * (o.length / 2 - depth / 2)
				local center = Vector3.new(s * o.halfW / 2, rise / 2, zc)
				-- wedge: tall face toward the ridge, triangle faces outward
				Build.part(
					m,
					"Gable",
					Vector3.new(depth, rise, o.halfW),
					f * CFrame.fromMatrix(center, Vector3.new(0, 0, s), Vector3.new(0, 1, 0)),
					{
						class = "WedgePart",
						color = o.gable,
						finish = F.Siding,
					}
				)
			end
		end
	end
	box(
		m,
		"RidgeCap",
		f,
		Vector3.new(-0.65, ridgeY - 0.08, -len / 2 - 0.05),
		Vector3.new(0.65, ridgeY + 0.3, len / 2 + 0.05),
		{
			color = roofColor,
			finish = F.Shingles,
		}
	)
	return ridgeY
end

-- A straight stair of `count` steps from the frame (bottom of the first riser, center), rising
-- toward +Z. The treads are visual; an invisible ramp underfoot makes walking up smooth.
function Pieces.stairs(
	parent: Instance,
	f: CFrame,
	width: number,
	count: number,
	rise: number,
	run: number,
	opts: { tread: Color3?, riser: Color3? }?
)
	local o = opts or {}
	local m = Build.model(parent, "Stairs")
	local treads, risers = {}, {}
	for i = 0, count - 1 do
		table.insert(
			treads,
			box(
				nil,
				"Tread",
				f,
				Vector3.new(-width / 2, (i + 1) * rise - 0.14, i * run - 0.08),
				Vector3.new(width / 2, (i + 1) * rise, (i + 1) * run),
				{ color = o.tread or P.Floor, finish = F.Hardwood }
			)
		)
		table.insert(
			risers,
			box(
				nil,
				"Riser",
				f,
				Vector3.new(-width / 2, i * rise, i * run),
				Vector3.new(width / 2, (i + 1) * rise - 0.14, (i + 1) * run),
				{ color = o.riser or P.Trim }
			)
		)
	end
	Build.merge(m, "Treads", treads)
	Build.merge(m, "Risers", risers)
	local ramp = Build.part(
		m,
		"Ramp",
		Vector3.new(width, count * rise, count * run),
		f * CFrame.new(0, count * rise / 2, count * run / 2),
		{
			class = "WedgePart",
			transparency = 1,
			shadow = false,
		}
	)
	ramp:SetAttribute("Collision", true)
	return m
end

return Pieces
