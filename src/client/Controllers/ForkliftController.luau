--!strict
-- (Level 14) Driving a forklift, on the driver's own screen (docs/world/FORKLIFT_DRIVING_PROPOSAL.md):
--   * the controls: keys, a controller, and on a phone the pickup's steering slider with Forward and Back to
--     hold, and one tap for the forks' next stop;
--   * the driving (Util/ForkliftDrive), the pallets and what stands where (Util/ForkliftWork), checked by the
--     server's ForkliftService;
--   * the camera, higher than the pickup's: it stays put when backing up and moves in to the forks at a pallet;
--   * the pallets, the outline of the next place, the learner's cones; and, set aside on this screen only, the
--     parked forklift and what's standing in those places. Nothing on the map changes.
-- And for everyone: every forklift near this screen, its forks, mast and wheels moving, and what it carries.
--
-- The pickup (DrivingController) and the bikes (VehicleController) are separate and unchanged.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Forklifts = require(ReplicatedStorage.Shared.Config.Forklifts)
local Vehicles = require(ReplicatedStorage.Shared.Config.Vehicles)
local Net = require(ReplicatedStorage.Shared.Net)
local ForkliftDrive = require(ReplicatedStorage.Shared.Util.ForkliftDrive)
local ForkliftWork = require(ReplicatedStorage.Shared.Util.ForkliftWork)
local ForkliftLoads = require(script.Parent.ForkliftLoads)

local ForkliftController = {}

local player = Players.LocalPlayer
local HANDLING: ForkliftDrive.Handling = Forklifts.HANDLING
local LOAD: ForkliftDrive.Load = Forklifts.LOAD
local SIZE = ForkliftDrive.SIZE
local FRONT_WHEEL, REAR_WHEEL = 0.95, 0.75 -- their radii
local PEOPLE_SECONDS = 3 -- how long it waits for someone in the way, then it carries on through them
local ANSWER_SECONDS = 1 -- how long it stands still for the server's answer about a pallet
local EFFECTS_RANGE = 200
-- how a pallet hangs on the forks: its deck rests on them
local ON_FORKS = CFrame.new(0, SIZE.forkY1 - 0.38, -(SIZE.mast + ForkliftDrive.GAP + LOAD.depth / 2))

local AMBER = Color3.fromRGB(255, 190, 60)
local GREEN = Color3.fromRGB(70, 220, 110)

-- What this player is working on: from the server's "Begin" to its "End".
type Job = {
	building: Forklifts.Building,
	model: Model?,
	name: string, -- the model's, until it reaches this screen
	stops: { ForkliftDrive.Stop },
	work: ForkliftWork.Work,
	world: ForkliftDrive.World,
	state: ForkliftDrive.State,
	driving: boolean,
	aim: { pallet: string?, to: string }?,
	props: Folder, -- everything made here for it
	pallets: { [string]: Model },
	outline: Model?, -- the next place or box
	outlineFor: string,
	light: Highlight,
	arrow: BillboardGui,
	aside: { [BasePart]: { hidden: number, collide: boolean } },
	signs: { SurfaceGui }, -- the closed trailer's lettering, off meanwhile
	faded: { [BasePart]: number },
	waiting: number, -- until when it stands still for the server's answer
	reached: number?, -- the last stop told to the server
	blocked: { [Player]: number }, -- since when someone has been in the way
	bumped: boolean,
}
local job: Job? = nil

-- input
local context: InputContext
local actions: { [string]: InputAction } = {}
local touch = { forward = 0, back = 0, steer = 0 }
local slowOn = false
local lookYaw, lookPitch, lookIdle = 0, 0, 0
local camera = { yaw = nil :: number?, near = 0, height = 0, inside = 0 }

-- interface
local gui: ScreenGui
local touchPanel: Frame
local forwardButton: TextButton
local backButton: TextButton
local upButton: TextButton
local downButton: TextButton
local slowButton: TextButton
local buttonRow: Frame
local keysHint: TextLabel
local noticeLabel: TextLabel
local savedTouchControls = true

local function send(action: string, data: any?)
	Net.event("ForkliftAction"):FireServer(action, data)
end

----------------------------------------------------------------------------------------------------
-- Where things are
----------------------------------------------------------------------------------------------------
-- A pose on the building's floor as the forklift's frame, tilted on a dock plate.
local function frame(j: Job, pose: ForkliftDrive.Pose): CFrame
	local b = j.building
	local ux, uz = math.cos(pose.heading), math.sin(pose.heading)
	local y = ForkliftDrive.floorAt(j.world, pose.x, pose.z)
	local rear = ForkliftDrive.floorAt(j.world, pose.x - ux * HANDLING.wheelbase, pose.z - uz * HANDLING.wheelbase)
	local at = Vector3.new(pose.x, b.floor + y, pose.z)
	return CFrame.lookAt(at, at + Vector3.new(ux, 0, uz)) * CFrame.Angles(math.atan2(y - rear, HANDLING.wheelbase), 0, 0)
end

-- Where a pallet stands at a place.
local function standing(b: Forklifts.Building, place: Forklifts.Place): CFrame
	local at = Vector3.new(place.x, b.floor + place.y, place.z)
	return CFrame.lookAt(at, at + Vector3.new(math.cos(place.heading), 0, math.sin(place.heading)))
end

local function hasPallets(j: Job): boolean
	return next(j.work.pallets) ~= nil
end

-- Everything solid just now: the building, the standing pallets, the cones while there are no pallets.
local function rebuild(j: Job)
	local solids = table.clone(j.building.solids) :: { ForkliftDrive.Solid }
	for _, s in ForkliftWork.solids(j.work) do
		table.insert(solids, s)
	end
	if j.building.cones and not hasPallets(j) then
		for _, c in j.building.cones do
			table.insert(solids, { x = c.x, z = c.z, hx = 0.5, hz = 0.5, y0 = 0, y1 = 2 })
		end
	end
	j.world.solids = solids
end

----------------------------------------------------------------------------------------------------
-- What's on the floor: pallets, outlines, cones, and what's set aside
----------------------------------------------------------------------------------------------------
local function anchor(model: Model, on: boolean)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored = on
		end
	end
end

local function forksOf(model: Model?): BasePart?
	local base = model and model:FindFirstChild("Forks")
	return if base and base:IsA("BasePart") then base else nil
end

-- Hangs a pallet on a forklift's forks: it rides with them from then on.
local function hang(pallet: Model, base: BasePart)
	pallet:PivotTo(base.CFrame * ON_FORKS)
	for _, p in pallet:GetDescendants() do
		if p:IsA("BasePart") then
			local weld = Instance.new("Weld")
			weld.Name = "OnForks"
			weld.Part0 = base
			weld.Part1 = p
			weld.C0 = base.CFrame:ToObjectSpace(p.CFrame)
			weld.Parent = p
		end
	end
	anchor(pallet, false)
end

local function unhang(pallet: Model)
	anchor(pallet, true)
	for _, d in pallet:GetDescendants() do
		if d.Name == "OnForks" then
			d:Destroy()
		end
	end
end

-- Puts every pallet where it is now. `said`, the one just set down, settles there from the forks.
local function placePallets(j: Job, said: string?)
	for id, p in j.work.pallets do
		local model = j.pallets[id] or ForkliftLoads.new(id)
		if not j.pallets[id] then
			anchor(model, true)
			model.Parent = j.props
			j.pallets[id] = model
		end
		local place = if p.at then j.building.places[p.at] else nil
		if place then
			local from = model:GetPivot()
			local to = standing(j.building, place)
			-- (a pallet can be taken from either end: it keeps the way round it has)
			if from.LookVector:Dot(to.LookVector) < 0 then
				to *= CFrame.Angles(0, math.pi, 0)
			end
			unhang(model)
			if id == said and (from.Position - to.Position).Magnitude < 3 then
				task.spawn(function()
					for t = 1, 12 do
						RunService.Heartbeat:Wait()
						local still = j.work.pallets[id]
						if job ~= j or not still or still.at ~= p.at or not model.Parent then
							return
						end
						model:PivotTo(from:Lerp(to, t / 12))
					end
				end)
			else
				model:PivotTo(to)
			end
		elseif j.work.carrying == id then
			local base = forksOf(j.model)
			if base and not model:FindFirstChild("OnForks", true) then
				hang(model, base)
			end
		end
	end
end

local function strip(model: Model, size: Vector3, at: CFrame, color: Color3, transparency: number)
	local p = Instance.new("Part")
	p.Size = size
	p.CFrame = at
	p.Color = color
	p.Material = Enum.Material.Neon
	p.Transparency = transparency
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = model
end

-- An outline on the floor or a shelf: its middle, and its half width and half length.
local function outline(parent: Instance, at: CFrame, hx: number, hz: number): Model
	local m = Instance.new("Model")
	m.Name = "Outline"
	local w = 0.18
	for _, side in { -1, 1 } do
		strip(m, Vector3.new(w, 0.05, hz * 2), at * CFrame.new(side * (hx - w / 2), 0.06, 0), AMBER, 0.1)
		strip(m, Vector3.new(hx * 2, 0.05, w), at * CFrame.new(0, 0.06, side * (hz - w / 2)), AMBER, 0.1)
	end
	strip(m, Vector3.new(hx * 2, 0.03, hz * 2), at * CFrame.new(0, 0.05, 0), AMBER, 0.8)
	m.Parent = parent
	return m
end

local function cone(parent: Instance, at: Vector3)
	local m = Instance.new("Model")
	m.Name = "Cone"
	local function piece(size: Vector3, y: number, color: Color3, shape: Enum.PartType)
		local p = Instance.new("Part")
		p.Shape = shape
		p.Size = size
		p.CFrame = CFrame.new(at + Vector3.new(0, y, 0)) * (if shape == Enum.PartType.Cylinder then CFrame.Angles(0, 0, math.pi / 2) else CFrame.identity)
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.Parent = m
	end
	local ORANGE, WHITE = Color3.fromRGB(232, 96, 28), Color3.fromRGB(240, 240, 240)
	piece(Vector3.new(1.1, 0.12, 1.1), 0.06, ORANGE, Enum.PartType.Block)
	for i = 0, 5 do
		local d = 0.8 - i * 0.12
		piece(Vector3.new(0.3, d, d), 0.27 + i * 0.3, if i == 2 or i == 4 then WHITE else ORANGE, Enum.PartType.Cylinder)
	end
	m.Parent = parent
end

-- The map's own things standing where this player works: out of sight and out of the way, here only.
local function setAside(j: Job)
	local b = j.building
	local at: Instance? = Workspace
	for _, name in b.map do
		at = at and at:FindFirstChild(name)
	end
	-- each named place as a rectangle and its height; the rest are any height
	local spots: { { x0: number, x1: number, z0: number, z1: number, y0: number, y1: number } } = {}
	for _, r in b.aside do
		table.insert(spots, { x0 = r.x0, x1 = r.x1, z0 = r.z0, z1 = r.z1, y0 = 0, y1 = 12 })
	end
	for _, p in b.places do
		local alongX = math.abs(math.cos(p.heading)) > 0.5
		local hx, hz = if alongX then 2.3 else 1.95, if alongX then 1.95 else 2.3
		table.insert(spots, { x0 = p.x - hx, x1 = p.x + hx, z0 = p.z - hz, z1 = p.z + hz, y0 = p.y - 0.1, y1 = p.y + 5.3 })
	end
	for _, path in b.props do
		local from = at
		for _, name in path do
			from = from and from:FindFirstChild(name)
		end
		if from then
			for _, p in from:GetDescendants() do
				if not p:IsA("BasePart") or p.Transparency >= 1 then
					continue
				end
				local cf, s = p.CFrame, p.Size / 2
				local ex = math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z
				local ey = math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z
				local ez = math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z
				local y0, y1 = cf.Y - ey - b.floor, cf.Y + ey - b.floor
				if y1 < 0.1 then
					continue -- (the paint on the floor stays)
				end
				for _, r in spots do
					if cf.X - ex > r.x0 and cf.X + ex < r.x1 and cf.Z - ez > r.z0 and cf.Z + ez < r.z1 and y0 > r.y0 - 0.05 and y1 < r.y1 then
						j.aside[p] = { hidden = p.LocalTransparencyModifier, collide = p.CanCollide }
						p.LocalTransparencyModifier = 1
						p.CanCollide = false
						break
					end
				end
			end
		end
	end
end

-- The trailer at the dock, open: its lining, floor and roof, the tilted dock plate and a dock light, on this
-- screen only. The one on the map is a closed box, and it's hidden for as long as this stands.
local function openTrailer(j: Job)
	local t = j.building.trailer
	if not t then
		return
	end
	local at: Instance? = Workspace
	for _, name in j.building.map do
		at = at and at:FindFirstChild(name)
	end
	for _, path in (j.building.hide or {}) :: { { string } } do
		local from = at
		for i = 1, #path - 1 do
			from = from and from:FindFirstChild(path[i])
		end
		for _, found in (if from then from:GetChildren() else {}) :: { Instance } do
			if found.Name == path[#path] then
				local parts = found:GetDescendants()
				table.insert(parts, found)
				for _, p in parts do
					-- (unseen pieces too: a solid one would stop the driver at the open end)
					if p:IsA("BasePart") and (p.Transparency < 1 or p.CanCollide) and not j.aside[p] then
						j.aside[p] = { hidden = p.LocalTransparencyModifier, collide = p.CanCollide }
						p.LocalTransparencyModifier = 1
						p.CanCollide = false
					elseif p:IsA("SurfaceGui") and p.Enabled then
						-- (lettering shows whether or not what it's on does)
						p.Enabled = false
						table.insert(j.signs, p)
					end
				end
			end
		end
	end
	local m = Instance.new("Model")
	m.Name = "Trailer"
	local base = j.building.floor
	local function piece(name: string, x0: number, x1: number, z0: number, z1: number, y0: number, y1: number, color: Color3, material: Enum.Material): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
		p.CFrame = CFrame.new((x0 + x1) / 2, base + (y0 + y1) / 2, (z0 + z1) / 2)
		p.Color = color
		p.Material = material
		p.Anchored = true
		p.CanTouch = false
		p.CanQuery = false
		p.Parent = m
		return p
	end
	local WHITE, PLY = Color3.fromRGB(222, 224, 222), Color3.fromRGB(176, 146, 104)
	local STEEL, OAK = Color3.fromRGB(150, 153, 156), Color3.fromRGB(122, 90, 58)
	local M = Enum.Material
	-- the floor: oak boards running in, a steel threshold at the tail
	local boards = 10
	local wide = (t.x1 - t.x0) / boards
	for i = 0, boards - 1 do
		local shade = OAK:Lerp(Color3.new(0, 0, 0), (i * 3 % 4) * 0.04)
		piece("Floor", t.x0 + i * wide, t.x0 + (i + 1) * wide - 0.03, t.z0 + 0.4, t.z1, t.floor - 0.3, t.floor, shade, M.Wood)
	end
	piece("UnderFloor", t.x0, t.x1, t.z0, t.z1, t.floor - 0.5, t.floor - 0.06, Color3.fromRGB(52, 42, 32), M.Wood)
	piece("Threshold", t.x0 - 0.3, t.x1 + 0.3, t.z0 - 0.1, t.z0 + 0.4, t.floor - 0.5, t.floor + 0.01, STEEL, M.DiamondPlate)
	-- the walls: plywood below, white panels above, two steel tracks for the load straps
	for _, side in { { t.x0 - 0.3, t.x0, 1 }, { t.x1, t.x1 + 0.3, -1 } } do
		local a, b, into = side[1], side[2], side[3]
		piece("Wall", a, b, t.z0, t.z1, t.floor + 4, t.ceiling, WHITE, M.SmoothPlastic)
		piece("Lining", a, b, t.z0, t.z1, t.floor - 0.5, t.floor + 4, PLY, M.Wood)
		local face = if into > 0 then b else a
		for _, y in { t.floor + 0.35, t.floor + 3.9, t.floor + 6.6 } do
			piece("Track", math.min(face, face + into * 0.05), math.max(face, face + into * 0.05), t.z0 + 0.4, t.z1, y, y + 0.35, STEEL, M.Metal)
		end
		for z = t.z0 + 4, t.z1 - 1, 4 do
			piece("Post", math.min(face, face + into * 0.04), math.max(face, face + into * 0.04), z - 0.12, z + 0.12, t.floor + 4.25, t.ceiling, Color3.fromRGB(204, 206, 205), M.SmoothPlastic)
		end
		-- the frame round the doorway
		piece("Frame", a - 0.1, b, t.z0 - 0.1, t.z0 + 0.25, t.floor - 0.5, t.ceiling + 0.4, STEEL, M.Metal)
	end
	piece("Nose", t.x0, t.x1, t.z1, t.z1 + 0.3, t.floor - 0.5, t.ceiling, WHITE, M.SmoothPlastic)
	piece("Roof", t.x0 - 0.3, t.x1 + 0.3, t.z0, t.z1 + 0.3, t.ceiling, t.ceiling + 0.2, Color3.fromRGB(236, 238, 236), M.SmoothPlastic)
	piece("Frame", t.x0 - 0.4, t.x1 + 0.4, t.z0 - 0.1, t.z0 + 0.25, t.ceiling, t.ceiling + 0.4, STEEL, M.Metal)
	for z = t.z0 + 2, t.z1 - 1, 2 do
		piece("Bow", t.x0, t.x1, z - 0.08, z + 0.08, t.ceiling - 0.12, t.ceiling, STEEL, M.Metal)
	end
	-- the dock plate up to it, and its lip over the gap
	local top = t.z0 - 2 -- (level with the trailer's floor from here in)
	local rise, run = t.floor, top - t.plate
	local plate = piece("DockPlate", t.x0 + 0.6, t.x1 - 0.6, t.plate, top, 0, 0.1, Color3.fromRGB(128, 130, 132), M.DiamondPlate)
	plate.Size = Vector3.new(plate.Size.X, 0.1, math.sqrt(rise * rise + run * run))
	plate.CFrame = CFrame.lookAt(Vector3.new((t.x0 + t.x1) / 2, base + rise / 2 - 0.04, (t.plate + top) / 2), Vector3.new((t.x0 + t.x1) / 2, base + rise - 0.04, top))
	piece("Lip", t.x0 + 0.6, t.x1 - 0.6, top - 0.02, t.z0 + 0.3, t.floor - 0.1, t.floor + 0.02, Color3.fromRGB(128, 130, 132), M.DiamondPlate)
	for _, x in { t.x0 + 0.6, t.x1 - 0.75 } do
		local edge = piece("PlateEdge", x, x + 0.15, t.plate, top, 0, 0.1, Color3.fromRGB(236, 190, 40), M.SmoothPlastic)
		edge.Size = Vector3.new(0.15, 0.12, plate.Size.Z)
		edge.CFrame = plate.CFrame.Rotation + Vector3.new(x + 0.075, plate.Position.Y + 0.01, plate.Position.Z)
	end
	-- the dock light shining in
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Back
	light.Angle = 100
	light.Range = 36
	light.Brightness = 1.6
	light.Color = Color3.fromRGB(255, 244, 224)
	local head = piece("DockLight", t.x1 - 1, t.x1 - 0.6, t.z0 - 0.4, t.z0, t.ceiling - 0.5, t.ceiling - 0.1, Color3.fromRGB(250, 244, 226), M.Neon)
	light.Parent = head
	m.Parent = j.props
end

local function clearFades(j: Job)
	for p, was in j.faded do
		p.LocalTransparencyModifier = was
	end
	table.clear(j.faded)
end

local function dropJob()
	local j = job
	if not j then
		return
	end
	job = nil
	clearFades(j)
	for p, was in j.aside do
		p.LocalTransparencyModifier = was.hidden
		p.CanCollide = was.collide
	end
	for _, sign in j.signs do
		sign.Enabled = true
	end
	j.props:Destroy()
end

----------------------------------------------------------------------------------------------------
-- The next thing to do: its marker
----------------------------------------------------------------------------------------------------
-- What the forks are for now: the pallet to fetch, or the place for the one they carry.
local function target(j: Job): (Forklifts.Place?, Forklifts.Box?, boolean)
	local b = j.building
	local carrying = j.work.carrying
	if carrying then
		local accepts = j.work.accepts
		local to = accepts and accepts[carrying]
		if not to and j.aim and j.aim.pallet == carrying then
			to = j.aim.to
		end
		return if to then b.places[to] else nil, nil, false
	end
	local aim = j.aim
	if aim and aim.pallet then
		local p = j.work.pallets[aim.pallet]
		return if p and p.at then b.places[p.at] else nil, nil, true
	elseif aim then
		return nil, b.boxes[aim.to], false
	end
	return nil, nil, false
end

local function paint(model: Model, color: Color3)
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p.Color ~= color then
			p.Color = color
		end
	end
end

local function markers(j: Job)
	local place, box, fetch = target(j)
	-- the outline: the place for the pallet on the forks, or the box to stop in
	local key = if place and not fetch then place.id elseif box and j.aim then `box {j.aim.to}` else ""
	if key ~= j.outlineFor then
		j.outlineFor = key
		if j.outline then
			j.outline:Destroy()
			j.outline = nil
		end
		if place and not fetch then
			j.outline = outline(j.props, standing(j.building, place), LOAD.width / 2 + 0.1, LOAD.depth / 2 + 0.1)
		elseif box then
			j.outline = outline(j.props, CFrame.new(box.x, j.building.floor, box.z), box.hx, box.hz)
		end
	end
	local ready = false
	if place then
		local lift = j.state.lift + ForkliftDrive.floorAt(j.world, j.state.x, j.state.z)
		local found, _, why = ForkliftWork.nearest(j.work, j.state, lift, fetch)
		ready = j.driving and found == place and why == nil
	elseif box then
		ready = j.driving and ForkliftDrive.within(j.state, box)
	end
	local color = if ready then GREEN else AMBER
	if j.outline then
		paint(j.outline, color)
	end
	local pallet = if fetch and place then j.pallets[ForkliftWork.palletAt(j.work, place.id) or ""] else nil
	j.light.Adornee = pallet
	j.light.Enabled = pallet ~= nil
	j.light.OutlineColor = color
	-- the arrow over it, seen through racks
	local at: Vector3? = nil
	if place then
		at = Vector3.new(place.x, j.building.floor + place.y + (if fetch then LOAD.height + 1.4 else 2), place.z)
	elseif box then
		at = Vector3.new(box.x, j.building.floor + 3, box.z)
	end
	-- on foot (just started, or got out): over the forklift, until they're in the seat (Gameplay, 2026-12-27)
	local root = j.model and j.model.PrimaryPart
	if at and not j.driving and root then
		at = root.Position + Vector3.new(0, 9.5, 0)
	end
	j.arrow.Enabled = at ~= nil
	if at then
		(j.arrow.Adornee :: Attachment).WorldPosition = at + Vector3.new(0, math.sin(os.clock() * 4) * 0.25, 0)
		local label = j.arrow:FindFirstChildOfClass("TextLabel")
		if label then
			label.TextColor3 = color
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Interface
----------------------------------------------------------------------------------------------------
local function notice(text: string)
	noticeLabel.Text = text
	noticeLabel.Visible = true
	task.delay(2.5, function()
		if noticeLabel.Text == text then
			noticeLabel.Visible = false
		end
	end)
end

-- Up: the pallet in front onto the forks, or the forks to their next stop.
local function goUp()
	local j = job
	if not j or not j.driving or os.clock() < j.waiting then
		return
	end
	local s = j.state
	local loaded = j.work.carrying ~= nil
	if not loaded then
		local height = s.lift + ForkliftDrive.floorAt(j.world, s.x, s.z)
		local place, aim, why = ForkliftWork.nearest(j.work, s, height, true)
		if place and aim and math.abs(height - place.y) < 0.7 and aim.along < 3.2 and math.abs(aim.side) < 1.7 and math.abs(aim.turn) < math.rad(35) then
			if why then
				notice(why)
			else
				s.speed = 0
				j.waiting = os.clock() + ANSWER_SECONDS
				send("PickUp", { x = s.x, z = s.z, heading = s.heading, lift = s.lift })
			end
			return
		end
	end
	local stop = ForkliftDrive.nextStop(j.stops, s.stop, 1, loaded)
	if stop then
		s.stop = stop
		send("Lift", stop)
	end
end

-- Down: the pallet into the place in front, or the forks to the stop below.
local function goDown()
	local j = job
	if not j or not j.driving or os.clock() < j.waiting then
		return
	end
	local s = j.state
	local carrying = j.work.carrying
	if carrying then
		local height = s.lift + ForkliftDrive.floorAt(j.world, s.x, s.z)
		local place, aim, why = ForkliftWork.nearest(j.work, s, height, false)
		local close = place ~= nil and aim ~= nil and math.abs(aim.along) < 4 and math.abs(aim.side) < 1.7 and math.abs(aim.turn) < math.rad(35)
		if place and not why then
			local accepts = j.work.accepts
			if accepts and accepts[carrying] ~= place.id then
				notice("This one goes somewhere else")
			else
				s.speed = 0
				j.waiting = os.clock() + ANSWER_SECONDS
				send("SetDown", { x = s.x, z = s.z, heading = s.heading, lift = s.lift })
			end
			return
		elseif close and why and (place :: any).y > 1 and s.lift > 1 then
			notice(why) -- (half into the shelf: not down onto the beam)
			return
		end
		local stop = ForkliftDrive.nextStop(j.stops, s.stop, -1, true)
		if stop then
			s.stop = stop
			send("Lift", stop)
		else
			notice(if close and why then why else "There's no place for it here")
		end
		return
	end
	local stop = ForkliftDrive.nextStop(j.stops, s.stop, -1, false)
	if stop then
		s.stop = stop
		send("Lift", stop)
	end
end

local function setSlow(on: boolean)
	slowOn = on
	slowButton.BackgroundColor3 = if on then Color3.fromRGB(196, 140, 40) else Color3.fromRGB(28, 30, 34)
end

local function corner(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function button(parent: Instance, text: string, size: UDim2, pos: UDim2, anchorPoint: Vector2?): TextButton
	local b = Instance.new("TextButton")
	b.Name = text
	b.Size = size
	b.Position = pos
	b.AnchorPoint = anchorPoint or Vector2.zero
	b.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
	b.BackgroundTransparency = 0.25
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.Text = text
	b.AutoButtonColor = true
	b.Parent = parent
	corner(b, 10)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.2, 0)
	pad.PaddingBottom = UDim.new(0.2, 0)
	pad.PaddingLeft = UDim.new(0.1, 0)
	pad.PaddingRight = UDim.new(0.1, 0)
	pad.Parent = b
	return b
end

local function pressed(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end

-- Something held by a finger: `set(true)` while it's down.
local function held(b: GuiButton, set: (on: boolean) -> ())
	b.InputBegan:Connect(function(input)
		if pressed(input) then
			set(true)
		end
	end)
	b.InputEnded:Connect(function(input)
		if pressed(input) then
			set(false)
		end
	end)
end

local function setupGui()
	gui = Instance.new("ScreenGui")
	gui.Name = "ForkliftControls"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 6
	gui.Enabled = false
	gui.Parent = player:WaitForChild("PlayerGui")

	touchPanel = Instance.new("Frame")
	touchPanel.Name = "Touch"
	touchPanel.BackgroundTransparency = 1
	touchPanel.Size = UDim2.fromScale(1, 1)
	touchPanel.Parent = gui

	-- the steering slider, where and as big as the pickup's
	local slider = Instance.new("Frame")
	slider.Name = "Steer"
	slider.AnchorPoint = Vector2.new(0, 1)
	slider.Position = UDim2.new(0, 28, 1, -36)
	slider.Size = UDim2.fromOffset(250, 84)
	slider.BackgroundColor3 = Color3.fromRGB(28, 30, 34)
	slider.BackgroundTransparency = 0.45
	slider.Active = true
	slider.Parent = touchPanel
	corner(slider, 42)
	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.fromScale(0.5, 0.5)
	knob.Size = UDim2.fromOffset(72, 72)
	knob.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
	knob.BackgroundTransparency = 0.1
	knob.Parent = slider
	corner(knob, 36)
	local finger: InputObject? = nil
	local function same(input: InputObject): boolean
		local f = finger
		return f ~= nil
			and (input == f :: any or (f.UserInputType == Enum.UserInputType.MouseButton1 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.MouseButton1)))
	end
	local function follow(input: InputObject)
		local half = slider.AbsoluteSize.X / 2 - 36
		touch.steer = math.clamp((input.Position.X - (slider.AbsolutePosition.X + slider.AbsoluteSize.X / 2)) / math.max(half, 1), -1, 1)
		knob.Position = UDim2.new(0.5, touch.steer * half, 0.5, 0)
	end
	slider.InputBegan:Connect(function(input)
		if pressed(input) then
			finger = input
			follow(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if same(input) then
			follow(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if same(input) then
			finger = nil
			touch.steer = 0
			knob.Position = UDim2.fromScale(0.5, 0.5)
		end
	end)

	-- the right thumb: Forward and Back to hold, Up and Down beside them for one tap
	forwardButton = button(touchPanel, "Forward", UDim2.fromOffset(96, 132), UDim2.new(1, -28, 1, -36), Vector2.new(1, 1))
	forwardButton.BackgroundColor3 = Color3.fromRGB(40, 120, 60)
	held(forwardButton, function(on)
		touch.forward = if on then 1 else 0
	end)
	backButton = button(touchPanel, "Back", UDim2.fromOffset(96, 104), UDim2.new(1, -136, 1, -36), Vector2.new(1, 1))
	backButton.BackgroundColor3 = Color3.fromRGB(60, 84, 128)
	held(backButton, function(on)
		touch.back = if on then 1 else 0
	end)
	upButton = button(touchPanel, "Up", UDim2.fromOffset(72, 62), UDim2.new(1, -244, 1, -106), Vector2.new(1, 1))
	upButton.Activated:Connect(goUp)
	downButton = button(touchPanel, "Down", UDim2.fromOffset(72, 62), UDim2.new(1, -244, 1, -36), Vector2.new(1, 1))
	downButton.Activated:Connect(goDown)

	buttonRow = Instance.new("Frame")
	buttonRow.Name = "Buttons"
	buttonRow.AnchorPoint = Vector2.new(1, 1)
	buttonRow.Position = UDim2.new(1, -28, 1, -174) -- (clear of the open job card on a phone's short screen)
	buttonRow.Size = UDim2.fromOffset(300, 44)
	buttonRow.BackgroundTransparency = 1
	buttonRow.Parent = touchPanel
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.HorizontalAlignment = Enum.HorizontalAlignment.Right
	row.Padding = UDim.new(0, 6)
	row.Parent = buttonRow
	local back = button(buttonRow, "Put it back", UDim2.fromOffset(92, 44), UDim2.new())
	back.Activated:Connect(function()
		send("PutBack")
	end)
	local reset = button(buttonRow, "Reset", UDim2.fromOffset(58, 44), UDim2.new())
	reset.Activated:Connect(function()
		send("Reset")
	end)
	local horn = button(buttonRow, "Horn", UDim2.fromOffset(56, 44), UDim2.new())
	held(horn, function(on)
		send("Horn", on)
	end)
	slowButton = button(buttonRow, "Slow", UDim2.fromOffset(56, 44), UDim2.new())
	slowButton.Activated:Connect(function()
		setSlow(not slowOn)
	end)

	local getOut = button(gui, "Get out", UDim2.fromOffset(110, 44), UDim2.new(1, -28, 0, 8), Vector2.new(1, 0))
	getOut.Activated:Connect(function()
		send("GetOut")
	end)
	keysHint = Instance.new("TextLabel")
	keysHint.Name = "Keys"
	keysHint.AnchorPoint = Vector2.new(0.5, 1)
	keysHint.Position = UDim2.new(0.5, 0, 1, -10)
	keysHint.Size = UDim2.fromOffset(760, 24)
	keysHint.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
	keysHint.BackgroundTransparency = 0.4
	keysHint.TextColor3 = Color3.new(1, 1, 1)
	keysHint.Font = Enum.Font.Gotham
	keysHint.TextSize = 14
	keysHint.Parent = gui
	corner(keysHint, 8)

	noticeLabel = Instance.new("TextLabel")
	noticeLabel.Name = "Notice"
	noticeLabel.AnchorPoint = Vector2.new(0.5, 0)
	noticeLabel.Position = UDim2.new(0.5, 0, 0, 96)
	noticeLabel.Size = UDim2.fromOffset(360, 34)
	noticeLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
	noticeLabel.BackgroundTransparency = 0.25
	noticeLabel.TextColor3 = Color3.new(1, 1, 1)
	noticeLabel.Font = Enum.Font.GothamMedium
	noticeLabel.TextSize = 16
	noticeLabel.TextWrapped = true
	noticeLabel.Visible = false
	noticeLabel.Parent = gui
	corner(noticeLabel, 8)
end

-- The phone's button is drawn above these controls, at the right edge. On a short screen it lands on Forward, so
-- the right thumb's buttons move left until they're clear of it (as the pickup's pedals do).
local function clearOfPhone()
	local shift = 0
	local phone = player.PlayerGui:FindFirstChild("PhoneButton")
	local holder = phone and phone:FindFirstChild("Holder")
	if phone and phone:IsA("ScreenGui") and phone.Enabled and holder and holder:IsA("GuiObject") and holder.Visible then
		local y = holder.AbsolutePosition.Y
		local size = touchPanel.AbsoluteSize
		local right = size.X - 28
		if y < size.Y - 36 and y + holder.AbsoluteSize.Y > size.Y - 168 and holder.AbsolutePosition.X < right then
			shift = right - holder.AbsolutePosition.X + 8
		end
	end
	forwardButton.Position = UDim2.new(1, -28 - shift, 1, -36)
	backButton.Position = UDim2.new(1, -136 - shift, 1, -36)
	upButton.Position = UDim2.new(1, -244 - shift, 1, -106)
	downButton.Position = UDim2.new(1, -244 - shift, 1, -36)
end

local function layout()
	local touchScreen = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	touchPanel.Visible = touchScreen
	keysHint.Visible = not touchScreen
	if touchScreen then
		clearOfPhone()
		-- under the pills and the open job card (Department 12), left of the small buttons, above the slider and Up
		local right = buttonRow.AbsolutePosition.X - 8
		noticeLabel.AnchorPoint = Vector2.new(1, 0)
		noticeLabel.Position = UDim2.fromOffset(right, 110)
		noticeLabel.Size = UDim2.fromOffset(math.clamp(right - 48, 200, 360), 40)
	else
		noticeLabel.AnchorPoint = Vector2.new(0.5, 0)
		noticeLabel.Position = UDim2.new(0.5, 0, 0, 96)
		noticeLabel.Size = UDim2.fromOffset(360, 34)
	end
	keysHint.Text = if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
		then "RT forward · LT back · stick steer · RB up · LB down · B slow · Y put it back · X horn · A get out"
		else "W forward · S back · A D steer · E up · Q down · Shift slow · B put it back · R reset · H horn · F get out"
end

----------------------------------------------------------------------------------------------------
-- Input
----------------------------------------------------------------------------------------------------
local function newAction(name: string, kind: Enum.InputActionType, bindings: { { [string]: any } })
	local a = Instance.new("InputAction")
	a.Name = name
	a.Type = kind
	for _, props in bindings do
		local b = Instance.new("InputBinding")
		for k, v in props do
			(b :: any)[k] = v
		end
		b.Parent = a
	end
	a.Parent = context
	actions[name] = a
end

local function axis(name: string): number
	local s = actions[name]:GetState()
	if typeof(s) == "number" then
		return s
	elseif typeof(s) == "Vector2" then
		return s.X
	end
	return 0
end

local function setupInput()
	local folder = Instance.new("Folder")
	folder.Name = "ForkliftInputs"
	context = Instance.new("InputContext")
	context.Name = "Forklift"
	context.Priority = 2000
	context.Sink = true
	context.Enabled = false
	context.Parent = folder
	local K, T = Enum.KeyCode, Enum.InputActionType
	newAction("Forward", T.Direction1D, { { KeyCode = K.W }, { KeyCode = K.Up }, { KeyCode = K.ButtonR2 } })
	newAction("Back", T.Direction1D, { { KeyCode = K.S }, { KeyCode = K.Down }, { KeyCode = K.ButtonL2 } })
	newAction("Steer", T.Direction2D, { { Left = K.A, Right = K.D }, { Left = K.Left, Right = K.Right }, { KeyCode = K.Thumbstick1 } })
	newAction("Look", T.Direction2D, { { KeyCode = K.Thumbstick2 } })
	newAction("LiftUp", T.Bool, { { KeyCode = K.E }, { KeyCode = K.ButtonR1 } })
	newAction("LiftDown", T.Bool, { { KeyCode = K.Q }, { KeyCode = K.ButtonL1 } })
	newAction("Slow", T.Bool, { { KeyCode = K.LeftShift }, { KeyCode = K.ButtonB } })
	newAction("PutBack", T.Bool, { { KeyCode = K.B }, { KeyCode = K.ButtonY } })
	newAction("Horn", T.Bool, { { KeyCode = K.H }, { KeyCode = K.ButtonX } })
	newAction("Reset", T.Bool, { { KeyCode = K.R }, { KeyCode = K.ButtonSelect } })
	newAction("GetOut", T.Bool, { { KeyCode = K.F }, { KeyCode = K.ButtonA } })
	newAction("Sink", T.Bool, { { KeyCode = K.Space } }) -- (so jumping doesn't throw the driver out)
	folder.Parent = ReplicatedStorage

	local function on(name: string, run: () -> ())
		actions[name].Pressed:Connect(function()
			if job and job.driving then
				run()
			end
		end)
	end
	on("LiftUp", goUp)
	on("LiftDown", goDown)
	on("Slow", function()
		setSlow(not slowOn)
	end)
	on("PutBack", function()
		send("PutBack")
	end)
	on("Reset", function()
		send("Reset")
	end)
	on("GetOut", function()
		send("GetOut")
	end)
	on("Horn", function()
		send("Horn", true)
	end)
	actions.Horn.Released:Connect(function()
		send("Horn", false)
	end)
end

----------------------------------------------------------------------------------------------------
-- In and out of the seat
----------------------------------------------------------------------------------------------------
local function humanoid(): Humanoid?
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function getIn()
	local j = job
	if not j or j.driving then
		return
	end
	j.driving = true
	local s = j.state
	s.speed, s.steer, s.lift, s.stop = 0, 0, 0, 1
	j.reached = 1
	j.waiting = 0
	table.clear(j.blocked)
	setSlow(false)
	touch.forward, touch.back, touch.steer = 0, 0, 0
	camera.yaw = nil
	lookYaw, lookPitch = 0, 0
	context.Enabled = true
	savedTouchControls = GuiService.TouchControlsEnabled
	GuiService.TouchControlsEnabled = false
	local h = humanoid()
	if h then
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	end
	Workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	gui.Enabled = true
	layout()
	-- (as in the pickup: a ringing call shows as a strip clear of the controls. The attribute can be
	-- refused when the player's are full; the controls work without it)
	pcall(player.SetAttribute, player, "DrivingRole", "Driver")
end

local function getOut()
	local j = job
	if not j or not j.driving then
		return
	end
	j.driving = false
	clearFades(j)
	j.state.stop, j.state.speed = 1, 0
	pcall(player.SetAttribute, player, "DrivingRole", nil)
	context.Enabled = false
	touch.forward, touch.back, touch.steer = 0, 0, 0
	local phone = player.PlayerGui:FindFirstChild("Phone")
	GuiService.TouchControlsEnabled = savedTouchControls and not (phone ~= nil and phone:GetAttribute("FullScreen") == true)
	local h = humanoid()
	if h then
		h:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	end
	local cam = Workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	if h then
		cam.CameraSubject = h
	end
	gui.Enabled = false
	noticeLabel.Visible = false
end

----------------------------------------------------------------------------------------------------
-- Driving, every physics step
----------------------------------------------------------------------------------------------------
-- Someone standing where it's about to go: it waits for them, about three seconds, then carries on.
local function someoneAhead(j: Job, direction: number): boolean
	local s = j.state
	local ux, uz = math.cos(s.heading), math.sin(s.heading)
	local front = if j.work.carrying then SIZE.mast + LOAD.depth else SIZE.fork
	local now = os.clock()
	local waiting = false
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		local inWay = false
		if p ~= player and hrp and hrp:IsA("BasePart") and math.abs(hrp.Position.Y - j.building.floor) < 6 then
			local h = c and c:FindFirstChildOfClass("Humanoid")
			local dx, dz = hrp.Position.X - s.x, hrp.Position.Z - s.z
			local along, side = dx * ux + dz * uz, -dx * uz + dz * ux
			-- (someone in a forklift of their own is passed through, as the forklifts are)
			if not (h and h.SeatPart) and math.abs(side) < SIZE.half + 1 then
				inWay = if direction > 0 then along > 0 and along < front + 3 else along < 0 and along > -SIZE.rear - 3
			end
		end
		if inWay then
			local since = j.blocked[p] or now
			j.blocked[p] = since
			waiting = waiting or now - since < PEOPLE_SECONDS
		else
			j.blocked[p] = nil
		end
	end
	return waiting
end

local function drive(j: Job, root: BasePart, dt: number)
	local s = j.state
	if root.Anchored then
		return -- (the server is putting it somewhere)
	end
	local now = os.clock()
	local load = if j.work.carrying then LOAD else nil
	local wantDrive = math.clamp(math.max(axis("Forward"), touch.forward) - math.max(math.abs(axis("Back")), touch.back), -1, 1)
	local wantSteer = math.clamp(axis("Steer") + touch.steer, -1, 1)
	if now < j.waiting then
		wantDrive = 0
	end
	if wantDrive ~= 0 and someoneAhead(j, math.sign(wantDrive)) then
		wantDrive = 0
	end
	-- near a pallet, a place for one, or in the trailer: slow, and the last bit of error taken out
	local rise = ForkliftDrive.floorAt(j.world, s.x, s.z)
	local place, aim = ForkliftWork.nearest(j.work, s, s.lift + rise, load == nil)
	local near = rise > 0
	local help = false
	if place and aim then
		near = near or (math.abs(aim.along) < 5 and math.abs(aim.side) < 2)
		local accepts = j.work.accepts
		local ours = load == nil or not accepts or accepts[j.work.carrying :: string] == place.id
		help = ours and wantDrive > 0 and math.abs(wantSteer) < 0.05
	end
	local before = math.abs(s.speed)
	local hit = ForkliftDrive.step(HANDLING, s, {
		drive = wantDrive,
		steer = wantSteer,
		slow = slowOn or near,
		touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch,
	}, j.world, load, dt)
	if help and aim then
		ForkliftDrive.help(s, aim, wantDrive * HANDLING.slowSpeed, j.world, load, dt)
	end
	if hit and not j.bumped then
		if hit == "Edge" then
			notice("The work area ends here")
		elseif before > 1 then
			send("Bumped")
		end
	end
	j.bumped = hit ~= nil
	-- the forks
	if ForkliftDrive.liftStep(HANDLING, s, j.stops, j.world, load, dt) and j.reached ~= s.stop then
		j.reached = s.stop
		send("Forks", s.stop)
	end
	-- there it is. The server and the other screens get it from here
	local at = frame(j, s)
	root.CFrame = at
	-- (up just enough that a frame of falling, in physics' steps of 1/240 s, ends level: any more and it
	-- floats at low frame rates)
	local up = Workspace.Gravity * (dt + 1 / 240) / 2
	root.AssemblyLinearVelocity = at.LookVector * s.speed + Vector3.new(0, up, 0)
	root.AssemblyAngularVelocity = Vector3.new(0, -s.speed * ForkliftDrive.curve(HANDLING, s.steer), 0)
end

----------------------------------------------------------------------------------------------------
-- The camera
----------------------------------------------------------------------------------------------------
local function look(j: Job, dt: number)
	local cam = Workspace.CurrentCamera
	if cam.CameraType ~= Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	local s = j.state
	local at = frame(j, s)
	-- behind it, whichever way it's going
	local behind = math.atan2(-math.cos(s.heading), -math.sin(s.heading))
	local yaw = camera.yaw or behind
	yaw += ((behind - yaw + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 3)
	camera.yaw = yaw
	local stick = actions.Look:GetState()
	if typeof(stick) == "Vector2" and stick.Magnitude > 0.1 then
		lookYaw -= stick.X * 2.5 * dt
		lookPitch = math.clamp(lookPitch + stick.Y * 1.5 * dt, -0.5, 0.6)
		lookIdle = 0
	end
	lookIdle += dt
	if lookIdle > 1.2 then
		lookYaw *= math.max(0, 1 - dt * 2)
		lookPitch *= math.max(0, 1 - dt * 2)
	end
	-- in to the forks when a pallet or a place is close ahead
	local loaded = j.work.carrying ~= nil
	local _, aim = ForkliftWork.nearest(j.work, s, s.lift + ForkliftDrive.floorAt(j.world, s.x, s.z), not loaded)
	local close = if aim and aim.along < 5 and math.abs(aim.side) < 2.5 then 1 else 0
	camera.near += (close - camera.near) * math.min(1, dt * 2.5)
	camera.height += (s.lift - camera.height) * math.min(1, dt * 4)
	-- in the trailer: down through the door and under its roof, close behind, looking through the forklift
	local t = j.building.trailer
	local within = t ~= nil and ForkliftDrive.floorAt(j.world, s.x, s.z) > 0
	camera.inside += ((if within then 1 else 0) - camera.inside) * math.min(1, dt * 3)
	local inside = camera.inside
	local near, lift = camera.near * (1 - inside), camera.height
	local focus = (at * CFrame.new(0, 0, -1 - 3 * near)).Position + Vector3.new(0, 3 - 1.5 * near + lift * 0.8, 0)
	local distance = 15 - 4 * near - 5.5 * inside
	local height = 9.5 + lift * 0.35 + lookPitch * 12
	local turned = yaw + lookYaw
	local want = focus + Vector3.new(math.sin(turned) * distance, height, math.cos(turned) * distance)
	-- inside the walls: what it can't have behind, it takes in height
	local r = j.building.room
	local x, z = math.clamp(want.X, r.x0, r.x1), math.clamp(want.Z, r.z0, r.z1)
	local short = math.sqrt((want.X - x) ^ 2 + (want.Z - z) ^ 2)
	local y = math.min(want.Y + short * 0.5, j.building.floor + 20)
	if t and inside > 0.01 then
		local tx, tz = math.clamp(want.X, t.x0 + 0.6, t.x1 - 0.6), math.min(want.Z, t.z1 - 1)
		x, z = x + (tx - x) * inside, z + (tz - z) * inside
		y += (math.min(want.Y, j.building.floor + t.ceiling - 0.45) - y) * inside
		focus += at:VectorToWorldSpace(Vector3.new(0, -2, -3)) * inside
	end
	local from = Vector3.new(x, y, z)
	if (Vector3.new(from.X - focus.X, 0, from.Z - focus.Z)).Magnitude < 1 then
		from += at.LookVector * -1
	end
	cam.CFrame = CFrame.lookAt(from, focus)
end

-- Whatever stands between the camera and the forklift fades: racks, a wall. Looked for along lines to the
-- seat, the forks and the forklift's sides (+x its right, -z its front): with the first two alone a rack
-- post or a pallet could stand between them and hide most of it (Gameplay, at Produce, 2026-12-27).
local SEEN = {
	Vector3.new(0, 4, 2),
	Vector3.new(-2, 1, 2),
	Vector3.new(2, 1, 2),
	Vector3.new(-2, 6.5, 0),
	Vector3.new(2, 6.5, 0),
}
local SEEN_FORKS = { Vector3.new(0, 1.5, -4), Vector3.new(-1.8, 1.5, -4), Vector3.new(1.8, 1.5, -4) } -- they lift
local fadeAt = 0
local function fade(j: Job)
	local now = os.clock()
	if now - fadeAt < 0.1 then
		return
	end
	fadeAt = now
	local at = frame(j, j.state)
	local points: { Vector3 } = {}
	for _, v in SEEN do
		table.insert(points, at * v)
	end
	for _, v in SEEN_FORKS do
		table.insert(points, at * (v + Vector3.new(0, j.state.lift, 0)))
	end
	local skip: { Instance } = { j.props }
	if j.model then
		table.insert(skip, j.model)
	end
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(skip, p.Character)
		end
	end
	local between: { [BasePart]: boolean } = {}
	for _, p in Workspace.CurrentCamera:GetPartsObscuringTarget(points, skip) do
		if p:IsA("BasePart") and not j.aside[p] and p.Transparency < 1 then
			between[p] = true
			if j.faded[p] == nil then
				j.faded[p] = p.LocalTransparencyModifier
				p.LocalTransparencyModifier = 0.75
			end
		end
	end
	for p, was in j.faded do
		if not between[p] then
			p.LocalTransparencyModifier = was
			j.faded[p] = nil
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Every forklift near this screen
----------------------------------------------------------------------------------------------------
type Looks = { lift: number, spin: number, load: Model?, loadName: string, shown: boolean, horn: AudioPlayer?, by: number, clear: boolean }
local seen: { [Model]: Looks } = {}

local function hornOf(root: BasePart): AudioPlayer?
	-- (the pickup's horn, a little higher, until the forklift has its own)
	local _, pickup = next(Vehicles.DRIVEN)
	if not pickup then
		return nil
	end
	local sound = Instance.new("AudioPlayer")
	sound.Asset = pickup.sounds.horn
	sound.Looping = true
	sound.Volume = 0.5
	sound.PlaybackSpeed = 1.25
	sound.Parent = root
	local emitter = Instance.new("AudioEmitter")
	emitter:SetDistanceAttenuation({ [0] = 1, [30] = 0.45, [90] = 0 })
	emitter.Parent = root
	local wire = Instance.new("Wire")
	wire.SourceInstance = sound
	wire.TargetInstance = emitter
	wire.Parent = sound
	return sound
end

local function turn(root: BasePart, name: string, to: CFrame)
	local m = root:FindFirstChild(name)
	if m and m:IsA("Motor6D") then
		m.Transform = to
	end
end

-- All of it but the forks (and what's on them).
local function seeThrough(model: Model?, on: boolean)
	for _, p in (if model then model:GetDescendants() else {}) :: { Instance } do
		if p:IsA("BasePart") and not p:FindFirstAncestor("Carriage") then
			p.LocalTransparencyModifier = if on then 0.7 else 0
		end
	end
end

local function dress(model: Model, dt: number)
	local root = model.PrimaryPart
	if not root then
		return
	end
	local l = seen[model]
	if not l then
		l = { lift = 0, spin = 0, load = nil, loadName = "", shown = true, horn = nil, by = 0, clear = false }
		seen[model] = l
	end
	local j = job
	local mine = model:GetAttribute("OwnerId") == player.UserId
	-- someone else's shows once they've driven it: in the bay they'd stand one inside another
	local show = mine or model:GetAttribute("Driven") == true
	if show ~= l.shown then
		l.shown = show
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = if show then 0 else 1
			end
		end
	end
	-- in the trailer the driver sees the forks through it (and through themselves)
	local clear = mine and j ~= nil and j.driving and camera.inside > 0.5
	if clear ~= l.clear then
		l.clear = clear
		seeThrough(model, clear)
		seeThrough(player.Character, clear)
	end
	local prompt = root:FindFirstChild("Enter", true)
	if prompt and prompt:IsA("ProximityPrompt") then
		-- Off until they've been near it a moment: one that's already on when they (or it) first appear within
		-- its reach stays hidden until they walk away and back (Studio, 2026-12-27).
		local character = player.Character
		local near = character ~= nil and (character:GetPivot().Position - root.Position).Magnitude < 14
		l.by = if near then l.by + dt else 0
		prompt.Enabled = mine and l.by > 0.3 and not (j ~= nil and j.driving)
	end
	if not show or (root.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude > EFFECTS_RANGE then
		return
	end
	local speed, steer
	if mine and j and j.driving then
		l.lift = j.state.lift
		speed, steer = j.state.speed, j.state.steer
	else
		local want = (model:GetAttribute("Lift") :: number?) or 0
		local step = HANDLING.liftSpeed * dt
		l.lift = if want > l.lift then math.min(want, l.lift + step) else math.max(want, l.lift - step)
		speed = root.AssemblyLinearVelocity:Dot(root.CFrame.LookVector)
		local yaw = -root.AssemblyAngularVelocity.Y
		steer = if math.abs(speed) > 0.3 then math.clamp(math.atan(yaw / speed * HANDLING.wheelbase) / ForkliftDrive.maxAngle(HANDLING), -1, 1) else 0
	end
	l.spin = (l.spin + speed * dt) % (math.pi * 2 * FRONT_WHEEL * REAR_WHEEL * 400)
	turn(root, "Forks", CFrame.new(0, l.lift, 0))
	turn(root, "Channels", CFrame.new(0, l.lift / 2, 0)) -- (the carriage climbs them as they rise)
	local front = CFrame.Angles(-l.spin / FRONT_WHEEL, 0, 0)
	local rear = CFrame.Angles(0, steer * ForkliftDrive.maxAngle(HANDLING), 0) * CFrame.Angles(-l.spin / REAR_WHEEL, 0, 0)
	for _, side in { "L", "R" } do
		turn(root, `Front{side}`, front)
		turn(root, `Rear{side}`, rear)
	end
	-- what someone else is carrying (your own pallets are yours: placePallets)
	local carrying = (model:GetAttribute("Carrying") :: string?) or ""
	if not mine and carrying ~= l.loadName then
		l.loadName = carrying
		if l.load then
			l.load:Destroy()
			l.load = nil
		end
		local base = forksOf(model)
		if carrying ~= "" and base then
			local load = ForkliftLoads.new(carrying)
			hang(load, base)
			load.Parent = model
			l.load = load
		end
	end
	local horn = model:GetAttribute("Horn") == true
	if horn and not l.horn then
		l.horn = hornOf(root)
	end
	if l.horn then
		if horn and not l.horn.IsPlaying then
			l.horn:Play()
		elseif not horn and l.horn.IsPlaying then
			l.horn:Stop()
		end
	end
end

----------------------------------------------------------------------------------------------------
-- What the server says
----------------------------------------------------------------------------------------------------
local function begin(data: any)
	local b = Forklifts.BUILDINGS[data.building]
	if not b then
		return
	end
	local wasDriving = job ~= nil and job.driving
	if job then
		-- (the next stage: the same forklift, new pallets. The seat and the controls stay)
		dropJob()
	end
	local list = {}
	for id, at in data.pallets do
		table.insert(list, { id = id, at = at })
	end
	local work = ForkliftWork.new(b.places, list, LOAD)
	if not work then
		return
	end
	local props = Instance.new("Folder")
	props.Name = "ForkliftWork"
	props.Parent = Workspace
	local light = Instance.new("Highlight")
	light.FillTransparency = 1
	light.OutlineTransparency = 0
	light.Enabled = false
	light.Parent = props
	local spot = Instance.new("Part")
	spot.Name = "Marker"
	spot.Size = Vector3.new(0.2, 0.2, 0.2)
	spot.Transparency = 1
	spot.Anchored = true
	spot.CanCollide = false
	spot.CanTouch = false
	spot.CanQuery = false
	spot.CFrame = CFrame.new(b.bay.x, b.floor, b.bay.z)
	spot.Parent = props
	local over = Instance.new("Attachment")
	over.Parent = spot
	local arrow = Instance.new("BillboardGui")
	arrow.Name = "Arrow"
	arrow.Size = UDim2.fromOffset(40, 40)
	arrow.AlwaysOnTop = true
	arrow.Adornee = over
	arrow.Enabled = false
	arrow.Parent = props
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "▼"
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextStrokeTransparency = 0.4
	label.Parent = arrow
	local j: Job = {
		building = b,
		model = if typeof(data.model) == "Instance" and data.model:IsA("Model") then data.model else nil,
		name = data.name,
		stops = Forklifts.stops(b.shelf),
		work = work,
		world = { area = b.area, solids = {}, rises = b.rises },
		state = ForkliftDrive.new(b.bay),
		driving = wasDriving,
		aim = nil,
		props = props,
		pallets = {},
		outline = nil,
		outlineFor = "",
		light = light,
		arrow = arrow,
		aside = {},
		signs = {},
		faded = {},
		waiting = 0,
		reached = 1,
		blocked = {},
		bumped = false,
	}
	job = j
	camera.yaw = nil
	setAside(j)
	openTrailer(j)
	rebuild(j)
	placePallets(j)
	if b.cones and not hasPallets(j) then
		for _, c in b.cones do
			cone(props, Vector3.new(c.x, b.floor, c.z))
		end
	end
	if b.stowed and hasPallets(j) then
		for _, p in b.stowed do
			local pallet = ForkliftLoads.new("Boxes")
			anchor(pallet, true)
			pallet:PivotTo(CFrame.new(p.x, b.floor + p.y, p.z))
			pallet.Parent = props
		end
	end
end

local function work(data: any)
	local j = job
	if not j then
		return
	end
	for id, p in j.work.pallets do
		p.at = data.pallets[id]
	end
	j.work.carrying = data.carrying
	j.state.stop = data.stop
	j.reached = nil
	j.waiting = 0
	rebuild(j)
	placePallets(j, data.said)
end

local HEARS: { [string]: (data: any) -> () } = {
	Begin = begin,
	In = getIn,
	Out = getOut,
	Work = work,
	Aim = function(data)
		if job then
			job.aim = data
		end
	end,
	Accepts = function(data)
		if job then
			job.work.accepts = data
		end
	end,
	Move = function(data)
		if job then
			local s = job.state
			s.x, s.z, s.heading, s.speed, s.steer = data.x, data.z, data.heading, 0, 0
			camera.yaw = nil
		end
	end,
	Notice = function(data)
		if type(data) == "string" then
			notice(data)
		end
	end,
	End = function()
		getOut()
		dropJob()
	end,
}

function ForkliftController.Start()
	-- (nothing at all runs here until the server has put a first forklift out: no controls, no per-frame work.
	-- What it sent meanwhile is kept by the engine and heard once this is listening)
	local folder = Workspace:WaitForChild("Forklifts", math.huge)
	setupInput()
	setupGui()
	Net.event("ForkliftUpdate").OnClientEvent:Connect(function(kind: string, data: any)
		local hear = HEARS[kind]
		if hear then
			hear(data)
		end
	end)
	-- (the phone turns the thumbstick back on when it lays itself out: as in the pickup)
	GuiService:GetPropertyChangedSignal("TouchControlsEnabled"):Connect(function()
		if job and job.driving and GuiService.TouchControlsEnabled then
			savedTouchControls = true
			GuiService.TouchControlsEnabled = false
		end
	end)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
		if job and job.driving then
			layout()
		end
	end)
	player.CharacterAdded:Connect(getOut)

	-- the mouse (right button held) and a finger on the open screen look around
	UserInputService.InputChanged:Connect(function(input, processed)
		if processed or not (job and job.driving) then
			return
		end
		local byMouse = input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		if byMouse or input.UserInputType == Enum.UserInputType.Touch then
			lookYaw -= input.Delta.X * 0.005
			lookPitch = math.clamp(lookPitch + input.Delta.Y * 0.003, -0.5, 0.6)
			lookIdle = 0
		end
	end)

	RunService.PreSimulation:Connect(function(dt)
		local j = job
		local root = j and j.model and j.model.PrimaryPart
		if j and j.driving and root then
			drive(j, root, math.min(dt, 0.1))
		end
	end)

	local laidOut = 0
	RunService.RenderStepped:Connect(function(dt)
		if folder then
			for _, model in folder:GetChildren() do
				if model:IsA("Model") then
					dress(model, dt)
				end
			end
		end
		for model, l in seen do
			if not model.Parent then
				if l.clear then
					seeThrough(player.Character, false)
				end
				seen[model] = nil
			end
		end
		local j = job
		if not j then
			return
		end
		if not j.model and folder then
			-- (it was still on its way to this screen when the work began)
			local model = folder:FindFirstChild(j.name)
			j.model = if model and model:IsA("Model") then model else nil
		end
		markers(j)
		if j.driving then
			look(j, dt)
			fade(j)
			laidOut += dt
			if laidOut > 0.5 then
				laidOut = 0
				layout()
			end
		end
	end)
end

return ForkliftController
