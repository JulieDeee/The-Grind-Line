--!strict
-- Commercial buildings, built like the Maplewood houses (Home: lap siding, shingle roofs, corner
-- boards, the same trim) with a shop on the ground floor. Requiring this module adds two kinds of
-- opening to Home:
--   * "display": a big shop window. A paneled bulkhead, a sill, glass split by mullions, a band
--     of small transom lights, and a warm display light inside the head.
--   * "shopdoor": a recessed entrance. Glass side lights on bulkheads, a tiled floor, a soffit
--     with a downlight, and a glass door at the back that opens (DoorService).
-- It also gives the pieces a shop front needs: a framed sign, a striped fabric awning or a metal
-- canopy, a gabled portico, a window in a gable, window boxes, sidewalk planters, and a lit
-- sales floor.
--
-- Face frames (Home.faceFrame): x across the face as seen from the street, y up from the ground,
-- +Z out of the wall.

local Build = require(script.Parent.Build)
local Home = require(script.Parent.Home)
local Pieces = require(script.Parent.Pieces)
local Scene = require(script.Parent.Scene)
local Shade = require(script.Parent.Shade)

local Storefront = {}

local P = Build.Palette
local F = Build.Finish
local box = Build.box
local V = Vector3.new

local WALL = 1.0 -- matches Home
local KICK = 1.9 -- bulkhead height under the display glass
local RECESS = 3.4 -- how far an entrance is set back from the wall
local DOOR_H = 8.4
local GLASS = Color3.fromRGB(184, 202, 204)
local WARM = Color3.fromRGB(255, 212, 158)
local GLOW = Color3.fromRGB(255, 240, 214)

local glassProps: Build.Props = {
	color = GLASS,
	finish = F.Glass,
	transparency = 0.6,
	reflectance = 0.1,
	shadow = false,
}
-- Shop window glass: clearer and a touch warm, so the lit display shows from across the street.
local displayGlass: Build.Props = {
	color = Color3.fromRGB(214, 206, 188),
	finish = F.Glass,
	transparency = 0.7,
	reflectance = 0.08,
	shadow = false,
}

-- Casing around an opening on the wall face: a board up each side and a head with a cap.
local function casing(
	parts: { BasePart },
	f: CFrame,
	x0: number,
	x1: number,
	y0: number,
	y1: number,
	color: Color3
)
	local T = 0.6
	local function add(name: string, a: Vector3, b: Vector3)
		table.insert(parts, box(nil, name, f, a, b, { color = color }))
	end
	add("CasingL", V(x0 - T, y0, -0.05), V(x0, y1 + 0.55, 0.25))
	add("CasingR", V(x1, y0, -0.05), V(x1 + T, y1 + 0.55, 0.25))
	add("Head", V(x0 - T, y1, -0.05), V(x1 + T, y1 + 0.55, 0.25))
	add("HeadCap", V(x0 - T - 0.3, y1 + 0.55, -0.05), V(x1 + T + 0.3, y1 + 0.85, 0.5))
	add("JambL", V(x0, y0, -WALL), V(x0 + 0.15, y1, 0))
	add("JambR", V(x1 - 0.15, y0, -WALL), V(x1, y1, 0))
	add("JambT", V(x0, y1 - 0.15, -WALL), V(x1, y1, 0))
end

-- A bulkhead with raised panels between x0 and x1 (wall face frame), its front at z.
local function bulkhead(
	m: Instance,
	f: CFrame,
	x0: number,
	x1: number,
	y0: number,
	z: number,
	panels: number,
	color: Color3
)
	box(m, "Bulkhead", f, V(x0, y0, z - 0.5), V(x1, y0 + KICK, z), { color = color })
	local raised = color:Lerp(Color3.new(1, 1, 1), 0.08)
	for i = 0, panels - 1 do
		local a = x0 + (x1 - x0) * i / panels + 0.35
		local b = x0 + (x1 - x0) * (i + 1) / panels - 0.35
		if b - a > 0.4 then
			box(
				m,
				"BulkheadPanel",
				f,
				V(a, y0 + 0.35, z),
				V(b, y0 + KICK - 0.35, z + 0.1),
				{ color = raised }
			)
		end
	end
end

-- A warm strip light inside the head of a window, shining down on the display.
local function displayLight(m: Instance, f: CFrame, x0: number, x1: number, y: number, z: number)
	local lamp = box(m, "DisplayLight", f, V(x0, y - 0.15, z - 0.5), V(x1, y, z), {
		color = GLOW,
		finish = { material = Enum.Material.Neon },
		collide = false,
		shadow = false,
	})
	local light = Instance.new("SurfaceLight")
	light.Face = Enum.NormalId.Bottom
	light.Color = WARM
	light.Brightness = 0.8
	light.Range = 10
	light.Angle = 110
	light.Shadows = false
	light.Parent = lamp
end

-- A warm glow behind a shop's display windows: brighter window lights plus a soft fill that
-- spills onto the display, so the shop looks lit and open in daylight.
function Storefront.warmWindows(shop: Instance)
	for _, lamp in shop:GetDescendants() do
		if lamp:IsA("BasePart") and lamp.Name == "DisplayLight" then
			local strip = lamp:FindFirstChildOfClass("SurfaceLight")
			if strip then
				strip.Brightness = 3
				strip.Range = 14
			end
			local glow = Instance.new("PointLight")
			glow.Name = "WindowGlow"
			glow.Color = Color3.fromRGB(255, 196, 130)
			glow.Brightness = 1.6
			glow.Range = 16
			glow.Shadows = false
			glow.Parent = lamp
		end
	end
end

-- "display": a shop window filling the opening.
Home.Openings.display = function(parent: Model, f: CFrame, o: Home.Opening, c: Home.Colors, _plan: Home.Plan)
	local m = Build.model(parent, "DisplayWindow")
	local x0, x1 = o.x - o.w / 2, o.x + o.w / 2
	local y0, y1 = o.y, o.y + o.h
	local parts: { BasePart } = {}
	casing(parts, f, x0, x1, y0, y1, c.trim)
	local function add(name: string, a: Vector3, b: Vector3)
		table.insert(parts, box(nil, name, f, a, b, { color = c.trim }))
	end
	local zf0, zf1 = -0.75, -0.35 -- the frame's depth in the opening
	local gy0 = y0 + KICK + 0.25 -- glass bottom, on the sill
	local tr = y1 - 1.75 -- transom bar
	local gx0, gx1 = x0 + 0.45, x1 - 0.45
	add("StileL", V(x0 + 0.15, gy0, zf0), V(gx0, y1 - 0.15, zf1))
	add("StileR", V(gx1, gy0, zf0), V(x1 - 0.15, y1 - 0.15, zf1))
	add("TransomBar", V(gx0, tr, zf0), V(gx1, tr + 0.3, zf1))
	add("TopRail", V(gx0, y1 - 0.45, zf0), V(gx1, y1 - 0.15, zf1))
	local panes = math.max(1, math.ceil((gx1 - gx0) / 7))
	for i = 1, panes - 1 do
		local x = gx0 + (gx1 - gx0) * i / panes
		add("Mullion", V(x - 0.14, gy0, zf0), V(x + 0.14, tr, zf1))
	end
	local lights = math.max(2, math.floor((gx1 - gx0) / 1.8 + 0.5))
	for i = 1, lights - 1 do
		local x = gx0 + (gx1 - gx0) * i / lights
		add("TransomMuntin", V(x - 0.07, tr + 0.3, -0.62), V(x + 0.07, y1 - 0.45, -0.48))
	end
	Build.merge(m, "Frame", parts)
	bulkhead(m, f, x0 + 0.15, x1 - 0.15, y0, -0.4, panes, c.accent)
	box(m, "Sill", f, V(x0 + 0.1, y0 + KICK, -0.95), V(x1 - 0.1, y0 + KICK + 0.25, 0.2), { color = c.trim })
	box(m, "Glass", f, V(gx0, gy0, -0.58), V(gx1, tr, -0.52), displayGlass)
	box(m, "TransomGlass", f, V(gx0, tr + 0.3, -0.58), V(gx1, y1 - 0.45, -0.52), displayGlass)
	displayLight(m, f, x0 + 0.6, x1 - 0.6, y1 - 0.1, -1.6)
end

-- "shopdoor": a recessed entrance with a glass door that opens out into the recess, to the street.
Home.Openings.shopdoor = function(parent: Model, f: CFrame, o: Home.Opening, c: Home.Colors, _plan: Home.Plan)
	local m = Build.model(parent, "Entrance")
	local x0, x1 = o.x - o.w / 2, o.x + o.w / 2
	local y0, y1 = o.y, o.y + o.h
	local zb = -WALL - RECESS -- the door's plane
	local parts: { BasePart } = {}
	casing(parts, f, x0, x1, y0, y1, c.trim)
	local function add(name: string, a: Vector3, b: Vector3)
		table.insert(parts, box(nil, name, f, a, b, { color = c.trim }))
	end
	local headY = y0 + DOOR_H

	-- side lights: glass on a bulkhead down each side of the alcove
	for _, s in { -1, 1 } do
		local xe = if s < 0 then x0 else x1 -- outer edge
		local xa, xb = math.min(xe, xe - s * 0.45), math.max(xe, xe - s * 0.45)
		box(m, "SideBulkhead", f, V(xa, y0, zb), V(xb, y0 + KICK, -0.15), { color = c.accent })
		add("SideFrameFront", V(xa, y0 + KICK, -0.45), V(xb, headY + 0.3, -0.15))
		add("SideFrameBack", V(xa, y0 + KICK, zb), V(xb, headY + 0.3, zb + 0.3))
		add("SideRail", V(xa, headY, zb), V(xb, headY + 0.3, -0.15))
		box(
			m,
			"SideLight",
			f,
			V((xa + xb) / 2 - 0.05, y0 + KICK, zb + 0.3),
			V((xa + xb) / 2 + 0.05, headY, -0.45),
			glassProps
		)
		box(m, "SideHeader", f, V(xa, headY + 0.3, zb), V(xb, y1, -0.15), { color = c.trim })
	end
	-- soffit and downlight
	box(m, "Soffit", f, V(x0, y1 - 0.3, zb), V(x1, y1, -0.15), { color = c.trim })
	local can = Build.part(
		m,
		"Downlight",
		V(0.12, 0.9, 0.9),
		f * CFrame.new(o.x, y1 - 0.36, zb / 2) * CFrame.Angles(0, 0, math.rad(90)),
		{
			color = GLOW,
			finish = { material = Enum.Material.Neon },
			shape = Enum.PartType.Cylinder,
			collide = false,
			shadow = false,
		}
	)
	local glow = Instance.new("PointLight")
	glow.Color = WARM
	glow.Brightness = 0.8
	glow.Range = 12
	glow.Shadows = false
	glow.Parent = can
	-- tiled floor with a border
	box(m, "Tile", f, V(x0, y0, zb), V(x1, y0 + 0.04, 0.15), {
		color = Color3.fromRGB(70, 66, 64),
		finish = { material = Enum.Material.Slate },
		collide = false,
	})
	box(m, "TileInset", f, V(x0 + 0.7, y0, zb + 0.5), V(x1 - 0.7, y0 + 0.06, -0.4), {
		color = Color3.fromRGB(226, 218, 204),
		finish = { material = Enum.Material.Marble },
		collide = false,
	})

	-- back: the door, a transom over it and the frame
	local inner0, inner1 = x0 + 0.45, x1 - 0.45
	local dw = math.min(4.2, inner1 - inner0 - 0.6)
	local xd0, xd1 = o.x - dw / 2, o.x + dw / 2
	add("PostL", V(xd0 - 0.3, y0, zb - 0.3), V(xd0, headY + 0.3, zb))
	add("PostR", V(xd1, y0, zb - 0.3), V(xd1 + 0.3, headY + 0.3, zb))
	add("DoorHead", V(inner0, headY, zb - 0.3), V(inner1, headY + 0.3, zb))
	for _, span in { { inner0, xd0 - 0.3 }, { xd1 + 0.3, inner1 } } do
		if span[2] - span[1] > 0.3 then
			box(
				m,
				"BackBulkhead",
				f,
				V(span[1], y0, zb - 0.3),
				V(span[2], y0 + KICK, zb),
				{ color = c.accent }
			)
			box(m, "BackLight", f, V(span[1], y0 + KICK, zb - 0.2), V(span[2], headY, zb - 0.1), glassProps)
		end
	end
	box(m, "Transom", f, V(inner0, headY + 0.3, zb - 0.2), V(inner1, y1 - 0.3, zb - 0.1), glassProps)
	Build.merge(m, "Frame", parts)

	-- the door: a glass leaf in a painted frame with a brass push bar, hinged on the left
	-- -95 swings it out into the recess (+95 would be into the shop), where it stands clear of the
	-- side light (the hinge is 2 studs in from it)
	local door = Build.model(m, "Door", { OpenAngle = -95 })
	door:AddTag("Door")
	local lx0, lx1 = xd0 + 0.06, xd1 - 0.06
	local ly0, ly1 = y0 + 0.06, y0 + DOOR_H - 0.06
	local lz0, lz1 = zb - 0.25, zb - 0.05
	local hinge = box(door, "Hinge", f, V(lx0 - 0.05, ly0, lz0), V(lx0 + 0.05, ly1, lz1), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	local leaf: { BasePart } = {}
	local function piece(name: string, a: Vector3, b: Vector3, props: Build.Props)
		table.insert(leaf, box(door, name, f, a, b, props))
	end
	local paint = { color = c.accent }
	piece("StileL", V(lx0, ly0, lz0), V(lx0 + 0.38, ly1, lz1), paint)
	piece("StileR", V(lx1 - 0.38, ly0, lz0), V(lx1, ly1, lz1), paint)
	piece("BottomRail", V(lx0 + 0.38, ly0, lz0), V(lx1 - 0.38, ly0 + 1.0, lz1), paint)
	piece("TopRail", V(lx0 + 0.38, ly1 - 0.45, lz0), V(lx1 - 0.38, ly1, lz1), paint)
	piece("Slab", V(lx0 + 0.38, ly0 + 1.0, lz0 + 0.07), V(lx1 - 0.38, ly1 - 0.45, lz1 - 0.07), glassProps)
	piece(
		"PushBar",
		V(lx0 + 0.5, ly0 + 3.4, lz1),
		V(lx1 - 0.5, ly0 + 3.6, lz1 + 0.2),
		{ color = P.Brass, finish = F.Metal }
	)
	piece(
		"PullBar",
		V(lx0 + 0.5, ly0 + 3.4, lz0 - 0.2),
		V(lx1 - 0.5, ly0 + 3.6, lz0),
		{ color = P.Brass, finish = F.Metal }
	)
	Build.weldTo(hinge, leaf)
end

-- A cut-out wall's collision shape is simplified, and with several big openings it can fill a
-- doorway. So the cut wall is made visual only, and plain invisible blocks fill the solid parts
-- around its openings instead (below, between and above them, any number of floors).
--   wall: the wall model (Home names them FrontWall, BackWall, SideWallA, SideWallB)
--   f: its face frame; half: half its width; top: the wall top
function Storefront.solidWall(
	wall: Instance,
	f: CFrame,
	half: number,
	top: number,
	openings: { Home.Opening }
)
	for _, p in wall:GetChildren() do
		if p:IsA("BasePart") then
			p.CanCollide = false
		end
	end
	-- split the wall into columns at every opening edge, then fill each column around the
	-- openings in it
	local edges = { -half, half }
	for _, o in openings do
		table.insert(edges, math.clamp(o.x - o.w / 2, -half, half))
		table.insert(edges, math.clamp(o.x + o.w / 2, -half, half))
	end
	table.sort(edges)
	local m = Build.model(wall, "Collision")
	local hidden = { transparency = 1, shadow = false }
	for i = 1, #edges - 1 do
		local x0, x1 = edges[i], edges[i + 1]
		if x1 - x0 > 0.01 then
			local gaps = {}
			for _, o in openings do
				if o.x - o.w / 2 < x1 - 0.01 and o.x + o.w / 2 > x0 + 0.01 then
					table.insert(gaps, { o.y, o.y + o.h })
				end
			end
			table.sort(gaps, function(a, b)
				return a[1] < b[1]
			end)
			local y = 0
			for _, g in gaps do
				if g[1] > y + 0.01 then
					box(m, "Block", f, V(x0, y, -WALL), V(x1, g[1], 0), hidden)
				end
				y = math.max(y, g[2])
			end
			if top > y + 0.01 then
				box(m, "Block", f, V(x0, y, -WALL), V(x1, top, 0), hidden)
			end
		end
	end
end

-- Fills the rectangle x0..x1, y0..y1 (in face frame f, depth z0..z1) with plain parts around the
-- openings: split into columns at every opening edge, then each column filled below, between and
-- above the openings in it. Returns the parts.
local function panels(
	parent: Instance,
	name: string,
	f: CFrame,
	x0: number,
	x1: number,
	y0: number,
	y1: number,
	z0: number,
	z1: number,
	openings: { Home.Opening },
	props: Build.Props
): { BasePart }
	local made = {}
	local edges = { x0, x1 }
	for _, o in openings do
		table.insert(edges, math.clamp(o.x - o.w / 2, x0, x1))
		table.insert(edges, math.clamp(o.x + o.w / 2, x0, x1))
	end
	table.sort(edges)
	for i = 1, #edges - 1 do
		local a, b = edges[i], edges[i + 1]
		if b - a > 0.01 then
			local gaps = {}
			for _, o in openings do
				if o.x - o.w / 2 < b - 0.01 and o.x + o.w / 2 > a + 0.01 then
					table.insert(gaps, { o.y, o.y + o.h })
				end
			end
			table.sort(gaps, function(p, q)
				return p[1] < q[1]
			end)
			local y = y0
			for _, g in gaps do
				if g[1] > y + 0.01 then
					table.insert(made, box(parent, name, f, V(a, y, z0), V(b, math.min(g[1], y1), z1), props))
				end
				y = math.max(y, g[2])
				if y >= y1 then
					break
				end
			end
			if y1 > y + 0.01 then
				table.insert(made, box(parent, name, f, V(a, y, z0), V(b, y1, z1), props))
			end
		end
	end
	return made
end

-- Swaps a cut wall's Siding and Plaster (CSG unions) for plain parts of the same size, color and
-- finish, tiled around the openings. A union's shape loads on each player's device in the
-- background after joining, which can take minutes, so a wall the player starts beside showed as
-- a hole; plain parts show at once. The wall's extent is read from each union, so it works on a
-- wall already built. The parts are solid, so the camera stays inside the room (the camera passes
-- through parts that don't collide, and through the invisible Collision blocks).
--   wall: the wall model; f: its face frame; openings: its doors and windows
function Storefront.plainWall(wall: Instance, f: CFrame, openings: { Home.Opening })
	for _, layer in { "Siding", "Plaster" } do
		local union = wall:FindFirstChild(layer)
		if union and union:IsA("UnionOperation") then
			local lo, hi = V(math.huge, math.huge, math.huge), V(-math.huge, -math.huge, -math.huge)
			local h = union.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local p = f:PointToObjectSpace(
							union.CFrame:PointToWorldSpace(V(sx * h.X, sy * h.Y, sz * h.Z))
						)
						lo, hi = lo:Min(p), hi:Max(p)
					end
				end
			end
			local made = panels(wall, layer, f, lo.X, hi.X, lo.Y, hi.Y, lo.Z, hi.Z, openings, {
				color = union.Color,
				finish = { material = union.Material, variant = union.MaterialVariant },
				collide = true,
				shadow = union.CastShadow,
			})
			if #made > 0 then
				union:Destroy()
			end
		end
	end
end

-- The same for a shop's front wall. f: the front face frame.
function Storefront.solidFront(house: Model, f: CFrame, plan: Home.Plan)
	local wall = house:FindFirstChild("FrontWall")
	if wall then
		Storefront.solidWall(wall, f, plan.hw, plan.wallTop, plan.front)
	end
end

export type SignStyle = { text: string, board: Color3, frame: Color3, ink: Color3, font: Font }

-- A framed sign board on a wall face, centered at x, from y to y + h.
function Storefront.sign(
	parent: Instance,
	f: CFrame,
	x: number,
	y: number,
	w: number,
	h: number,
	s: SignStyle
): Model
	local m = Build.model(parent, "Sign")
	local board = box(m, "Board", f, V(x - w / 2, y, 0), V(x + w / 2, y + h, 0.3), { color = s.board })
	local t = 0.34
	local parts = {}
	for _, r in
		{
			{ V(x - w / 2 - t, y - t, 0), V(x + w / 2 + t, y, 0.55) },
			{ V(x - w / 2 - t, y + h, 0), V(x + w / 2 + t, y + h + t, 0.55) },
			{ V(x - w / 2 - t, y, 0), V(x - w / 2, y + h, 0.55) },
			{ V(x + w / 2, y, 0), V(x + w / 2 + t, y + h, 0.55) },
		}
	do
		table.insert(parts, box(nil, "SignFrame", f, r[1], r[2], { color = s.frame }))
	end
	Build.merge(m, "Frame", parts)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- the face frame's +Z
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 32 -- scaled text tops out at 100 px, so fewer pixels per stud lets letters grow past 2 studs
	gui.LightInfluence = 0.7
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.FontFace = s.font
	label.TextScaled = true
	label.Text = s.text
	label.TextColor3 = s.ink
	label.Parent = gui
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.1, 0)
	pad.PaddingBottom = UDim.new(0.07, 0)
	pad.PaddingLeft = UDim.new(0.035, 0)
	pad.PaddingRight = UDim.new(0.035, 0)
	pad.Parent = label
	return m
end

-- A fabric awning in stripes, from the wall at height y sloping down `drop` over `depth`, with a
-- scalloped valance along the front and closed ends.
function Storefront.stripedAwning(
	parent: Instance,
	f: CFrame,
	x0: number,
	x1: number,
	y: number,
	depth: number,
	drop: number,
	colors: { Color3 }
): Model
	local m = Build.model(parent, "Awning")
	local n = math.max(2, math.floor((x1 - x0) / 1.5 + 0.5))
	local sw = (x1 - x0) / n
	local slope = math.atan2(drop, depth)
	local L = math.sqrt(depth * depth + drop * drop)
	local d = V(0, -math.sin(slope), math.cos(slope))
	local nrm = V(0, math.cos(slope), math.sin(slope))
	local frontY = y - drop
	local valance = 0.9
	local fabric = { material = Enum.Material.SmoothPlastic } -- (the Fabric texture turns light stripes gray)
	for i = 1, n do
		local cx = x0 + sw * (i - 0.5)
		local color = colors[(i - 1) % #colors + 1]
		local mid = V(cx, y, 0) + d * (L / 2)
		Build.part(m, "Stripe", V(sw + 0.01, 0.12, L), f * CFrame.fromMatrix(mid, V(1, 0, 0), nrm), {
			color = color,
			finish = fabric,
		})
		box(
			m,
			"Valance",
			f,
			V(cx - sw / 2, frontY - valance, depth - 0.04),
			V(cx + sw / 2, frontY, depth + 0.04),
			{
				color = color,
				finish = fabric,
			}
		)
		Build.part(
			m,
			"Scallop",
			V(0.06, sw * 0.98, sw * 0.98),
			f * CFrame.new(cx, frontY - valance, depth) * CFrame.Angles(0, math.pi / 2, 0),
			{ color = color, finish = fabric, shape = Enum.PartType.Cylinder, collide = false }
		)
	end
	for _, ex in { x0, x1 } do
		Build.part(
			m,
			"EndCheek",
			V(0.1, drop, depth),
			f * CFrame.new(ex, frontY + drop / 2, depth / 2) * CFrame.Angles(0, math.pi, 0),
			{ class = "WedgePart", color = colors[1], finish = fabric }
		)
	end
	box(
		m,
		"Mount",
		f,
		V(x0, y - 0.1, 0),
		V(x1, y + 0.3, 0.25),
		{ color = Color3.fromRGB(40, 40, 44), finish = F.Metal }
	)
	return m
end

-- A flat metal canopy on tie rods, with a colored fascia and lights underneath.
function Storefront.canopy(
	parent: Instance,
	f: CFrame,
	x0: number,
	x1: number,
	y: number,
	depth: number,
	color: Color3,
	edge: Color3
): Model
	local m = Build.model(parent, "Canopy")
	local metal = { color = color, finish = F.Metal }
	box(m, "Deck", f, V(x0, y, 0), V(x1, y + 0.45, depth), metal)
	box(m, "Fascia", f, V(x0 - 0.05, y - 0.2, depth), V(x1 + 0.05, y + 0.65, depth + 0.22), { color = edge })
	for _, x in { x0 + 1.2, x1 - 1.2 } do
		local a = f * V(x, y + 3.6, 0.1)
		local b = f * V(x, y + 0.45, depth - 0.4)
		Build.part(m, "TieRod", V(0.12, 0.12, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), {
			color = Color3.fromRGB(36, 36, 40),
			finish = F.Metal,
		})
	end
	for _, x in { x0 + (x1 - x0) * 0.25, x0 + (x1 - x0) * 0.75 } do
		local lamp = box(
			m,
			"CanopyLight",
			f,
			V(x - 0.6, y - 0.06, depth * 0.45 - 0.6),
			V(x + 0.6, y, depth * 0.45 + 0.6),
			{
				color = GLOW,
				finish = { material = Enum.Material.Neon },
				collide = false,
				shadow = false,
			}
		)
		local light = Instance.new("SurfaceLight")
		light.Face = Enum.NormalId.Bottom
		light.Color = WARM
		light.Brightness = 0.9
		light.Range = 10
		light.Angle = 120
		light.Shadows = false
		light.Parent = lamp
	end
	return m
end

-- A little gabled roof over an entrance on two brackets, its front gable filled in trim color.
function Storefront.portico(
	parent: Instance,
	f: CFrame,
	x: number,
	w: number,
	y: number,
	depth: number,
	c: Home.Colors
): Model
	local m = Build.model(parent, "Portico")
	Pieces.gableRoof(m, f * CFrame.new(x, y, depth / 2), {
		halfW = w / 2,
		length = depth,
		pitch = 36,
		eave = 0.4,
		rake = 0.3,
		thick = 0.45,
		roof = c.roof,
		trim = c.trim,
		gable = c.trim,
		gableDepth = 0.3,
	})
	box(m, "Beam", f, V(x - w / 2, y - 0.6, 0), V(x + w / 2, y, depth), { color = c.trim })
	for _, s in { -1, 1 } do
		Build.part(
			m,
			"Bracket",
			V(0.4, 2.2, depth - 0.3),
			f
				* CFrame.new(x + s * (w / 2 - 0.2), y - 0.6 - 1.1, (depth - 0.3) / 2)
				* CFrame.Angles(0, math.pi, 0)
				* CFrame.Angles(0, 0, math.pi),
			{ class = "WedgePart", color = c.trim }
		)
	end
	return m
end

-- A planter box under a window (centered at x, its top at y), full of flowers.
function Storefront.windowBox(
	parent: Instance,
	f: CFrame,
	x: number,
	y: number,
	w: number,
	c: Home.Colors
): Model
	local m = Build.model(parent, "WindowBox")
	box(
		m,
		"Box",
		f,
		V(x - w / 2, y - 1.0, 0.05),
		V(x + w / 2, y - 0.1, 1.15),
		{ color = c.trim, finish = F.Wood }
	)
	box(m, "Soil", f, V(x - w / 2 + 0.15, y - 0.25, 0.2), V(x + w / 2 - 0.15, y - 0.12, 1.0), {
		color = P.Mulch,
		finish = F.Mulch,
	})
	local kinds = { "Geraniums", "Petunias", "Geraniums", "Alyssum", "Petunias" }
	local n = math.max(2, math.floor(w / 1.1))
	for i = 0, n - 1 do
		local px = x - w / 2 + 0.55 + (w - 1.1) * i / math.max(1, n - 1)
		Scene.place(
			m,
			kinds[i % #kinds + 1],
			f * CFrame.new(px, y - 0.2, 0.6) * CFrame.Angles(0, i * 1.7, 0),
			0.75
		)
	end
	for _, s in { -1, 1 } do
		box(
			m,
			"BoxBracket",
			f,
			V(x + s * (w / 2 - 0.6) - 0.12, y - 1.6, 0.05),
			V(x + s * (w / 2 - 0.6) + 0.12, y - 1.0, 0.9),
			{
				color = c.trim,
			}
		)
	end
	return m
end

-- A square sidewalk planter (pot, soil, a shrub and flowers spilling over) standing at cf.
function Storefront.planter(parent: Instance, cf: CFrame, size: number, pot: Color3, shrub: string?): Model
	local m = Build.model(parent, "Planter")
	local h = size * 0.8
	box(m, "Pot", cf, V(-size / 2, 0, -size / 2), V(size / 2, h, size / 2), {
		color = pot,
		finish = { material = Enum.Material.Concrete },
	})
	box(m, "Rim", cf, V(-size / 2 - 0.1, h - 0.2, -size / 2 - 0.1), V(size / 2 + 0.1, h, size / 2 + 0.1), {
		color = pot:Lerp(Color3.new(1, 1, 1), 0.1),
		finish = { material = Enum.Material.Concrete },
	})
	box(
		m,
		"Soil",
		cf,
		V(-size / 2 + 0.15, h - 0.25, -size / 2 + 0.15),
		V(size / 2 - 0.15, h - 0.12, size / 2 - 0.15),
		{
			color = P.Mulch,
			finish = F.Mulch,
			collide = false,
		}
	)
	Scene.place(m, shrub or "Boxwood", cf * CFrame.new(0, h - 0.2, 0), size / 2.4)
	for i, k in { "Petunias", "Alyssum", "Petunias", "Geraniums" } do
		local a = i * math.pi / 2 + 0.5
		Scene.place(m, k, cf * CFrame.new(math.cos(a) * size * 0.32, h - 0.2, math.sin(a) * size * 0.32), 0.7)
	end
	return m
end

-- Cuts a window into the gable triangles of `roof` on the face frame `f` (which sits on the gable's
-- outer face) and sets the window in, with a window box under it.
function Storefront.gableWindow(
	parent: Instance,
	roof: Instance,
	f: CFrame,
	y: number,
	w: number,
	h: number,
	c: Home.Colors
)
	for _, g in roof:GetDescendants() do
		if g:IsA("BasePart") and g.Name == "Gable" and math.abs(f:PointToObjectSpace(g.Position).Z) < 1.5 then
			Build.cut(g, { Build.hole(f, V(-w / 2, y, -2), V(w / 2, y + h, 1)) })
		end
	end
	Pieces.window(parent, f * CFrame.new(0, y, 0), {
		w = w,
		h = h,
		wall = 0.6,
		shutters = false,
		trim = c.trim,
		accent = c.accent,
	})
	Storefront.windowBox(parent, f, 0, y - 0.05, w + 1.0, c)
end

-- A small front gable rising from the main roof over the middle of the front wall (Home frame:
-- front at -hd). Returns the gable roof model.
function Storefront.crossGable(
	parent: Instance,
	origin: CFrame,
	plan: Home.Plan,
	c: Home.Colors,
	halfW: number,
	length: number,
	pitch: number
): Instance
	local m = Build.model(parent, "CrossGable")
	Pieces.gableRoof(m, origin * CFrame.new(0, plan.wallTop, -plan.hd + length / 2), {
		halfW = halfW,
		length = length,
		pitch = pitch,
		eave = 0.5,
		rake = 0.6,
		thick = 0.6,
		roof = c.roof,
		trim = c.trim,
		gable = c.siding,
		gableDepth = 0.6,
	})
	return m
end

-- bright (playtest 2026-12-13, the Main Street shops): brighter ceiling lights that reach the
-- floor, so the shop and the dust on its floor are easy to see on a phone.
export type Interior = { floor: Color3, finish: Build.Finish, ceiling: number, bright: boolean? }

-- The sales floor: finished floor, ceiling, and warm ceiling lights (shadows off to stay light on
-- phones). Home frame (origin at the middle of the building at the ground).
function Storefront.interior(parent: Instance, origin: CFrame, plan: Home.Plan, o: Interior): Model
	local m = Build.model(parent, "Interior")
	local IX, IZ = plan.hw - WALL, plan.hd - WALL
	box(m, "Floor", origin, V(-IX, plan.floor0, -IZ), V(IX, plan.floor0 + 0.05, IZ), {
		color = o.floor,
		finish = o.finish,
	})
	box(m, "Ceiling", origin, V(-IX, o.ceiling, -IZ), V(IX, o.ceiling + 0.2, IZ), {
		color = plan.inside or P.Plaster,
		finish = F.Plaster,
	})
	local cols = if plan.hw > 20 then 3 else 2
	for i = 1, cols do
		for _, z in { -IZ * 0.45, IZ * 0.4 } do
			local x = -IX + 2 * IX * (i - 0.5) / cols
			local lamp = box(
				m,
				"CeilingLight",
				origin,
				V(x - 2.2, o.ceiling - 0.12, z - 0.6),
				V(x + 2.2, o.ceiling, z + 0.6),
				{
					color = GLOW,
					finish = { material = Enum.Material.Neon },
					collide = false,
					shadow = false,
				}
			)
			local light = Instance.new("PointLight")
			light.Color = WARM
			light.Brightness = 0.3
			light.Range = 16
			light.Shadows = false
			light.Parent = lamp
			if o.bright then
				-- shining from a little below the fitting, so it lights the floor and not the ceiling
				local source = Instance.new("Attachment")
				source.Name = "LightSource"
				source.Position = V(0, -2.2, 0)
				source.Parent = lamp
				light.Brightness = 1
				light.Range = 20
				light.Parent = source
			end
		end
	end
	Shade.strip(
		m,
		origin * V(0, o.ceiling - 0.6, IZ - 0.05),
		origin:VectorToWorldSpace(V(0, 0, -1)),
		origin:VectorToWorldSpace(V(0, 1, 0)),
		IX * 2,
		1.2,
		0.3
	)
	return m
end

-- A shop counter (Home frame position, facing `turn`): a paneled base, a wood top, a register and
-- an invisible "PurchasePoint" in front where the shop's buying will hook in (Shopping app
-- milestone). The point carries ShopId and Purpose attributes.
function Storefront.counter(
	parent: Instance,
	cf: CFrame,
	w: number,
	color: Color3,
	shopId: string,
	purpose: string
): Model
	local m = Build.model(parent, "Counter")
	box(m, "Base", cf, V(-w / 2, 0, -1.2), V(w / 2, 3.4, 1.2), { color = color })
	for i = 0, 2 do
		local a = -w / 2 + 0.4 + (w - 0.8) * i / 3
		box(m, "Panel", cf, V(a + 0.2, 0.5, -1.3), V(a + (w - 0.8) / 3 - 0.2, 2.9, -1.2), {
			color = color:Lerp(Color3.new(1, 1, 1), 0.1),
		})
	end
	box(m, "Top", cf, V(-w / 2 - 0.2, 3.4, -1.4), V(w / 2 + 0.2, 3.7, 1.4), {
		color = Color3.fromRGB(122, 84, 54),
		finish = F.Wood,
	})
	box(m, "Register", cf, V(w / 2 - 2.0, 3.7, -0.3), V(w / 2 - 0.6, 4.4, 0.7), {
		color = Color3.fromRGB(40, 40, 44),
		finish = F.Metal,
	})
	local screen = box(m, "Screen", cf, V(w / 2 - 1.9, 4.4, -0.1), V(w / 2 - 0.7, 5.3, 0.0), {
		color = Color3.fromRGB(90, 170, 200),
		finish = { material = Enum.Material.Neon },
		collide = false,
	})
	screen.Transparency = 0.2
	local point = box(m, "PurchasePoint", cf, V(-w / 2, 0, -4.2), V(w / 2, 6, -1.4), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	point.CanQuery = false
	point.CanTouch = false
	point:SetAttribute("ShopId", shopId)
	point:SetAttribute("Purpose", purpose)
	return m
end

return Storefront
