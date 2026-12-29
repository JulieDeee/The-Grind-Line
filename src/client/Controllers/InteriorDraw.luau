--!strict
-- InteriorDraw (Interior Design; the swappable-interior standard, "In the interior"): draws one home's
-- inside on this screen from Util/InteriorLayout's specs, in a local folder,
-- Workspace.Interiors.<homeId>, that is never sent to anyone. Every part is anchored, with collision,
-- touch and queries off, so jobs, raycasts and movement never see it; no light casts a shadow.
--
-- NOT IN STUDIO YET (2026-12-27): written on disk for block A's flat, first tried in the claimed
-- Studio turn after the coordinated save. InteriorController calls it (draw near the home, clear
-- further away); until Gameplay sends a home's record, that turn draws Keep it plain and the looks
-- for Julie's pictures.
--
-- A prop (a kitchen unit, the bath, the toilet...) comes from `getProp(name)`: the caller's source
-- of models (the server hands them over from ServerStorage's InteriorProps; the shop's pieces come
-- through Pieces). A prop that isn't there is skipped, and a pendant is laid out
-- as the flush light instead. A model's front is its -Z, as the furniture's; it's turned to face its
-- spec's way and scaled to fit the spec's box (larger or smaller, never stretched), with its back to
-- the wall, its foot on the floor and its middle across.
--
-- While a drawing is up, the home's own door handles on this screen show the rooms' metal
-- (Interiors.DOORS, InteriorLayout.doorMetal); clear puts them back as the building has them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local InteriorLayout = require(ReplicatedStorage.Shared.Util.InteriorLayout)

local InteriorDraw = {}

type Spec = InteriorLayout.Spec

local function rgb(c: { number }?): Color3
	if not c then return Color3.new(1, 1, 1) end
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function quiet(p: BasePart)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Massless = true
end

local function root(): Folder
	local f = Workspace:FindFirstChild("Interiors")
	if not f then
		f = Instance.new("Folder")
		f.Name = "Interiors"
		f.Parent = Workspace
	end
	return f :: Folder
end

local function roomFolder(home: Folder, room: string): Folder
	local f = home:FindFirstChild(room)
	if not f then
		f = Instance.new("Folder")
		f.Name = room
		f.Parent = home
	end
	return f :: Folder
end

local function setAttrs(inst: Instance, s: Spec)
	inst:AddTag(s.tag)
	for k, v in s.attrs do
		inst:SetAttribute(k, v)
	end
end

local function vec(v: { number }): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

local function newPart(s: Spec): BasePart
	if s.kind == "Wedge" then
		return Instance.new("WedgePart")
	end
	local p = Instance.new("Part")
	if s.kind == "Disc" or s.kind == "Rod" then
		p.Shape = Enum.PartType.Cylinder -- a cylinder's axis is its X
	end
	return p
end

local function makePart(s: Spec, floorCf: CFrame, top: number): BasePart
	local p = newPart(s)
	p.Name = s.name
	local size = s.size :: { number }
	local at = floorCf * CFrame.new(s.pos[1], top + s.pos[2], s.pos[3])
	if s.kind == "Disc" then
		-- stood on end to lie flat
		p.Size = Vector3.new(size[2], size[1], size[3])
		p.CFrame = at * CFrame.Angles(0, 0, math.pi / 2)
	elseif s.kind == "Rod" then
		-- its X along the spec's axis
		p.Size = Vector3.new(size[1], size[2], size[3])
		local x = vec(s.axis :: { number }).Unit
		local helper = if math.abs(x.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
		local y = (helper - x * x:Dot(helper)).Unit
		p.CFrame = at * CFrame.fromMatrix(Vector3.zero, x, y)
	elseif s.kind == "Wedge" then
		-- a wedge's slope faces its +Y and -Z: +Y out of the front, -Z the way the slope leans
		p.Size = Vector3.new(size[1], size[2], size[3])
		local face = s.face :: { number }
		local y = Vector3.new(face[1], 0, face[2])
		local z = -vec(s.inward :: { number })
		p.CFrame = at * CFrame.fromMatrix(Vector3.zero, y:Cross(z), y, z)
	else
		p.Size = Vector3.new(size[1], size[2], size[3])
		p.CFrame = at
	end
	local ok, material = pcall(function()
		return (Enum.Material :: any)[s.material or "SmoothPlastic"]
	end)
	p.Material = if ok and material then material else Enum.Material.SmoothPlastic
	p.Color = rgb(s.color)
	p.Transparency = s.transparency or 0
	p.Reflectance = s.reflectance or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	quiet(p)
	if s.glow then p:SetAttribute("Glows", true) end
	setAttrs(p, s)
	return p
end

-- A copy of the prop fitted into the spec's box. nil if the prop isn't here.
local function makeProp(s: Spec, floorCf: CFrame, top: number, getProp: (string) -> Model?): Model?
	local source = s.prop and getProp(s.prop :: string)
	if not source then return nil end
	local model = source:Clone()
	model.Name = s.name
	local plain = s.plain
	local plainMaterial = plain and (Enum.Material :: any)[plain.material]
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			quiet(d)
			if plain then
				-- its own painted texture replaced by one plain material and colour
				if d:IsA("MeshPart") then d.TextureID = "" end
				d.Material = plainMaterial or Enum.Material.SmoothPlastic
				d.Color = rgb(plain.color)
				d.Reflectance = plain.reflectance or 0
			end
		elseif d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Light")
			or (plain and (d:IsA("SurfaceAppearance") or d:IsA("Decal") or d:IsA("Texture")))
		then
			d:Destroy() -- a set's light is a fitting's, never its own; a plain prop loses its painted look
		end
	end
	local face = s.face :: { number }
	local yaw = math.atan2(-face[1], -face[2])
	model:PivotTo(CFrame.Angles(0, yaw, 0))
	-- the box, in the model's own axes once turned: w across its front, h, d front to back
	local size = s.size :: { number }
	local _, own = model:GetBoundingBox()
	local scale = math.min(size[1] / own.X, size[2] / own.Y, size[3] / own.Z)
	if math.abs(scale - 1) > 0.001 then
		model:ScaleTo(model:GetScale() * scale)
	end
	local box, fitted = model:GetBoundingBox()
	-- back to the wall (the box's back), foot on the floor (the box's foot), middle across
	local f = Vector3.new(face[1], 0, face[2])
	local mid = Vector3.new(s.pos[1], s.pos[2], s.pos[3])
	local goal = mid - f * ((size[3] - fitted.Z) / 2) - Vector3.new(0, (size[2] - fitted.Y) / 2, 0)
	local target = floorCf * CFrame.new(goal.X, top + goal.Y, goal.Z) * CFrame.Angles(0, yaw, 0)
	model:PivotTo(target * box:ToObjectSpace(model:GetPivot()))
	setAttrs(model, s)
	return model
end

local PAINT = 0.06 -- the paint's face off a wall's structure (InteriorLayout's OFF + T)

-- A piece of furniture or a decoration as it was made (InteriorLayout.furnish): its own size, turned
-- to face the spec's way, never scaled. Its extent is measured in the frame it was made in (front -Z,
-- unturned, as the shop's pieces and the generated models are kept), so its pivot doesn't matter.
local function placeAsMade(s: Spec, floorCf: CFrame, top: number, getProp: (string) -> Model?): Model?
	local source = s.prop and getProp(s.prop :: string)
	if not source then return nil end
	local model = source:Clone()
	model.Name = s.name
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			quiet(d)
			local cf, half = d.CFrame, d.Size / 2
			for _, sx in { -1, 1 } do
				for _, sy in { -1, 1 } do
					for _, sz in { -1, 1 } do
						local p = cf:PointToWorldSpace(Vector3.new(sx * half.X, sy * half.Y, sz * half.Z))
						lo, hi = lo:Min(p), hi:Max(p)
					end
				end
			end
		elseif d:IsA("Script") or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	if lo.X == math.huge then
		model:Destroy()
		return nil
	end
	local middle, size = (lo + hi) / 2, hi - lo
	local face = s.face :: { number }
	local yaw = math.atan2(-face[1], -face[2])
	local out = Vector3.new(face[1], 0, face[2])
	local at = Vector3.new(s.pos[1], s.pos[2], s.pos[3])
	local goal = if s.fit == "wall" then at + out * (size.Z / 2 + PAINT) -- its back on the paint
		elseif s.fit == "on" then at + Vector3.new(0, size.Y / 2, 0) -- standing on the piece under it
		else Vector3.new(at.X, size.Y / 2, at.Z) -- its foot on the floor
	local move = floorCf * CFrame.new(goal.X, top + goal.Y, goal.Z) * CFrame.Angles(0, yaw, 0) * CFrame.new(-middle)
	model:PivotTo(move * model:GetPivot())
	setAttrs(model, s)
	return model
end

local function makeLight(s: Spec, parent: BasePart, floorCf: CFrame, top: number)
	local a = Instance.new("Attachment")
	a.Name = s.name
	a.Parent = parent
	a.WorldPosition = (floorCf * CFrame.new(s.pos[1], top + s.pos[2], s.pos[3])).Position
	local l = Instance.new("PointLight")
	l.Name = "Light"
	l.Color = rgb(s.color)
	l.Brightness = s.brightness or 1.2
	l.Range = s.range or 14
	l.Shadows = false
	l.Enabled = false -- InteriorController switches it on for the player inside
	l.Parent = a
	a:AddTag(s.tag)
	for k, v in s.attrs do
		a:SetAttribute(k, v)
	end
end

-- The home's own door handles in the rooms' metal while the drawing is up (Interiors.DOORS; Julie's yes,
-- 2026-12-28). They're the building's parts: each one's colour, material and shine are kept here, and clear
-- puts them back. A part that streams out comes back as the server has it.
type Was = { color: Color3, material: Enum.Material, reflectance: number }
local doorsWere: { [string]: { [BasePart]: Was } } = {}

local function paint(p: BasePart, finish: any, was: { [BasePart]: Was })
	if not was[p] then
		was[p] = { color = p.Color, material = p.Material, reflectance = p.Reflectance }
	end
	local ok, material = pcall(function()
		return (Enum.Material :: any)[finish.material]
	end)
	p.Material = if ok and material then material else Enum.Material.SmoothPlastic
	p.Color = rgb(finish.color)
	p.Reflectance = finish.reflectance or 0
end

local function homeOf(inst: Instance): Model?
	local p = inst.Parent
	while p do
		if p:IsA("Model") and p:HasTag("Home") then return p end
		p = p.Parent
	end
	return nil
end

local function paintDoors(homeId: string, floor: BasePart, plan: any, record: any?, mirrored: boolean)
	local home = homeOf(floor)
	if not home then return end
	local was: { [BasePart]: Was } = {}
	doorsWere[homeId] = was
	local D = InteriorLayout.DOORS
	local floorCf = floor.CFrame
	for _, d in home:GetDescendants() do
		if d:IsA("Model") and d.Name == "RoomDoor" then
			-- a room door: where its doorway is in the plan says which metal (its head, over the opening's middle)
			local handles: { BasePart } = {}
			for _, c in d:GetChildren() do
				if c:IsA("BasePart") and table.find(D.room, c.Name) then table.insert(handles, c) end
			end
			if #handles > 0 then
				local head = d:FindFirstChild("Head")
				local at = if head and head:IsA("BasePart") then head.Position else handles[1].Position
				local q = floorCf:PointToObjectSpace(at)
				local finish = InteriorLayout.doorMetal(plan, record, if mirrored then -q.X else q.X, q.Z)
				for _, h in handles do paint(h, finish, was) end
			end
		elseif d:IsA("Model") and d:HasTag("HomeDoor") then
			-- the front door: of each pair, the inside one. The kit's door (Pieces.door) is built in a frame whose
			-- +Z is out of the wall, and its Hinge part has that frame and turns with the leaf when the testers'
			-- entry swings it open (HomeTestEntry), so in the hinge's own frame the inside one is always the lower
			-- Z, open or shut. (Nearest the home's middle only for a door with no hinge: with the door open, the
			-- outside one can be the nearer.) A pair that isn't two leaves the whole door as it is.
			local hinge = d:FindFirstChild("Hinge")
			local function off(p: BasePart): number
				if hinge and hinge:IsA("BasePart") then
					return hinge.CFrame:PointToObjectSpace(p.Position).Z
				end
				local v = floorCf:PointToObjectSpace(p.Position)
				return v.X * v.X + v.Z * v.Z
			end
			local byName: { [string]: { BasePart } } = {}
			for _, c in d:GetDescendants() do
				if c:IsA("BasePart") and table.find(D.front, c.Name) then
					byName[c.Name] = byName[c.Name] or {}
					table.insert(byName[c.Name], c)
				end
			end
			local inside: { BasePart } = {}
			for _, name in D.front do
				local two = byName[name]
				if not two or #two ~= 2 then
					table.clear(inside)
					break
				end
				table.insert(inside, if off(two[1]) < off(two[2]) then two[1] else two[2])
			end
			local finish = InteriorLayout.doorMetal(plan, record)
			for _, p in inside do paint(p, finish, was) end
		end
	end
end

local function unpaintDoors(homeId: string)
	local was = doorsWere[homeId]
	doorsWere[homeId] = nil
	for p, w in was or {} do
		if p.Parent then
			p.Color, p.Material, p.Reflectance = w.color, w.material, w.reflectance
		end
	end
end

-- Draws `homeId`'s inside, replacing any drawing of it on this screen. `floor` is the home's
-- HomeFloor part for the storey (HomePlans' frame: its middle, its top); `pieces` the furniture and
-- decorations in their places, if any ({ ["<room>.<place>"] = model name }). Nothing here waits, so
-- the old drawing goes and the new one comes in the same frame. Returns the folder.
function InteriorDraw.draw(homeId: string, owner: number, floor: BasePart, plan: any, record: any?,
	mirrored: boolean, getProp: (string) -> Model?, pieces: { [string]: string }?): Folder
	InteriorDraw.clear(homeId)
	local home = Instance.new("Folder")
	home.Name = homeId
	home:SetAttribute("Owner", owner)
	local floorCf, top = floor.CFrame, floor.Size.Y / 2
	-- a fitting whose model isn't here is laid out as the flush light (InteriorLayout.build)
	local specs = InteriorLayout.build(plan, record, mirrored, function(name: string): boolean
		return getProp(name) ~= nil
	end)
	if pieces then
		for _, s in (InteriorLayout.furnish(plan, pieces, mirrored)) do
			table.insert(specs, s)
		end
	end
	local holder: { [string]: BasePart } = {} -- the last part of each light point: its light's home
	local function point(s: Spec): string
		return s.room .. "." .. tostring(s.attrs.Point)
	end
	for _, s in specs do
		local parent = roomFolder(home, s.room)
		if s.kind == "Part" or s.kind == "Disc" or s.kind == "Wedge" or s.kind == "Rod" then
			local p = makePart(s, floorCf, top)
			p.Parent = parent
			if s.attrs.Point then holder[point(s)] = p end
		elseif s.kind == "Prop" then
			local m = if s.fit then placeAsMade(s, floorCf, top, getProp) else makeProp(s, floorCf, top, getProp)
			if m then
				m.Parent = parent
				local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
				if s.attrs.Point and part then holder[point(s)] = part :: BasePart end
			end
		elseif s.kind == "Light" then
			local p = holder[point(s)]
			if p then makeLight(s, p, floorCf, top) end
		end
	end
	home.Parent = root()
	paintDoors(homeId, floor, plan, record, mirrored)
	return home
end

-- Takes `homeId`'s drawing off this screen, and puts its door handles back as the building has them.
function InteriorDraw.clear(homeId: string)
	local f = Workspace:FindFirstChild("Interiors")
	local home = f and f:FindFirstChild(homeId)
	if home then home:Destroy() end
	unpaintDoors(homeId)
end

return InteriorDraw
