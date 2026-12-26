-- Realistic props (Config/Props): AI-generated meshes, loaded by asset id when the server starts.
--   * Map props: every map part with a "Prop" attribute is a placeholder. The prop is built in its
--     place, scaled to fit its box and facing the way it faces, and the placeholder is hidden. If a
--     mesh won't load, the placeholder stays as it was.
--   * Other scripts build props with PropService.build (the soap bucket at a car wash, the tools).
--   * Props clients need (the mud and foam on a car) are copied into ReplicatedStorage.PropMeshes,
--     one Model per prop, for the clients to clone.
--   * Parked cars ("Car" placeholders) are real-looking store cars instead (Config/Props StoreCars).

local AssetService = game:GetService("AssetService")
local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local PropConfig = require(ReplicatedStorage.Shared.Config.Props)
local Headroom = require(ReplicatedStorage.Shared.Util.Headroom)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local Props = PropConfig.Props

-- A parked car may be this much longer than its placeholder (the driveways have room for it).
local CAR_LONGER = 1.15

local PropService = {}

local GLOW = Color3.fromRGB(255, 214, 160)

local meshes: { [string]: MeshPart | false } = {} -- "<mesh id>|<fidelity>" -> loaded mesh, or false
local startedAt = os.clock() -- (2026-12-14) for the furniture timing in the log
local meshHits, meshLoads = 0, 0 -- meshes taken from ServerStorage.PropMeshCache, and loaded
local ready = false
local readyEvent = Instance.new("BindableEvent")
local homePieces: Folder? = nil -- ServerStorage.HomePieceMeshes, once built
local piecesEvent = Instance.new("BindableEvent")
-- (2026-12-12) The worn pieces (Threads clothing and the cap) are built first, into the same
-- folder: a player's outfit waits only for them (on at about 8 s on a new server instead of about
-- 15 s, when all 46 pieces are done).
local building: Folder? = nil -- the folder while it fills
local wearReady = false
local wearEvent = Instance.new("BindableEvent")

-- Clothing pieces: on-demand props named for a Lifestyle piece that is worn (Milestone 7.3).
local function isWearPiece(name: string): boolean
	local piece = Lifestyle.get(name)
	return piece ~= nil and (piece :: any).wear ~= nil
end

-- (playtest 2026-12-13) Threads waiting for a mesh or a piece another thread is loading: a
-- player's own furniture is now built as soon as it's asked for, while the background build runs.
local meshWaiters: { [string]: { thread } } = {}
local pieceWaiters: { [string]: { thread } } = {}

local function wake(list: { thread })
	for _, t in list do
		task.spawn(t)
	end
end

local function meshFor(id: string, fidelity: Enum.CollisionFidelity): MeshPart?
	local key = `{id}|{fidelity.Name}`
	while meshes[key] == nil and meshWaiters[key] do
		table.insert(meshWaiters[key], coroutine.running())
		coroutine.yield()
	end
	local cached = meshes[key]
	if cached == nil then
		-- (2026-12-14) Built ahead in Studio: ServerStorage.PropMeshCache holds every prop's mesh,
		-- named by this key, so a new server copies them at once instead of loading each one (the
		-- furniture took about 15 s). A mesh not in it (a prop added since) still loads as before.
		local cache = ServerStorage:FindFirstChild("PropMeshCache")
		local saved = cache and cache:FindFirstChild(key)
		if saved and saved:IsA("MeshPart") then
			meshes[key] = saved
			meshHits += 1
			return saved
		end
		meshLoads += 1
		meshWaiters[key] = {}
		local ok, result = pcall(function()
			return AssetService:CreateMeshPartAsync(Content.fromUri(id), { CollisionFidelity = fidelity })
		end)
		if ok then
			cached = result
		else
			warn(`[PropService] couldn't load mesh {id}: {result}`)
			cached = false
		end
		meshes[key] = cached
		local list = meshWaiters[key]
		meshWaiters[key] = nil
		wake(list)
	end
	return cached or nil
end

-- Builds a prop as a Model with its middle at `cframe`, `scale` times the size it was generated
-- at. Returns nil if a mesh won't load.
function PropService.build(name: string, cframe: CFrame, scale: number, parent: Instance?): Model?
	local prop = Props[name]
	if not prop then
		warn(`[PropService] no prop called {name}`)
		return nil
	end
	local fidelity = if prop.solid == "Precise"
		then Enum.CollisionFidelity.PreciseConvexDecomposition
		else Enum.CollisionFidelity.Box
	local model = Instance.new("Model")
	model.Name = name
	for _, piece in prop.pieces do
		local template = meshFor(piece.mesh, fidelity)
		if not template then
			model:Destroy()
			return nil
		end
		local part = template:Clone()
		part.Name = piece.name
		part.Anchored = true
		part.Size = piece.size * scale
		part.CFrame = cframe * CFrame.new(piece.offset.Position * scale) * piece.offset.Rotation
		part.CanCollide = prop.solid ~= nil
		part.CanTouch = false
		part.CanQuery = prop.solid ~= nil
		-- A lamp's own frame would block its light, so a lit prop's pieces cast no shadow.
		part.CastShadow = prop.light == nil
		if piece.texture then
			part.TextureID = piece.texture
		end
		if piece.color then
			part.TextureID = ""
			part.Color = piece.color
			part.Material = Enum.Material.SmoothPlastic
			part.Reflectance = 0.06
		end
		if piece.surface then
			-- a look saved in the place (ServerStorage.PropLooks): a texture with a tint, which a
			-- script can't set up while the game runs. PropLooksBackup holds a copy of each approved
			-- look, used if one goes missing (recipe: docs/world/CLOTHING_DESIGNS.md).
			local looks = ServerStorage:FindFirstChild("PropLooks")
			local backup = ServerStorage:FindFirstChild("PropLooksBackup")
			local look = (looks and looks:FindFirstChild(piece.surface))
				or (backup and backup:FindFirstChild(piece.surface))
			if look and look:IsA("SurfaceAppearance") then
				look:Clone().Parent = part
			else
				warn(`[PropService] no saved look {piece.surface} for {name}`)
			end
		end
		if piece.look == "Glass" then
			part.Material = Enum.Material.Glass
			part.Transparency = 0.55
			if prop.light then
				part.Color = prop.light.color -- lit glass looks warm
			end
			part.CastShadow = false
		elseif piece.look == "Glow" then
			part.Material = Enum.Material.Neon
			part.Color = GLOW
			part.TextureID = ""
			part.CastShadow = false
		end
		part.Parent = model
	end
	local light = prop.light
	local holder = light and model:FindFirstChild(light.piece)
	if light and holder then
		local glow = Instance.new("PointLight")
		glow.Color = light.color
		glow.Brightness = light.brightness
		glow.Range = light.range * scale
		glow.Shadows = true
		glow.Parent = holder
	end
	model.WorldPivot = cframe
	model:SetAttribute("Prop", name)
	model:SetAttribute("Scale", scale)
	model.Parent = parent
	return model
end

-- A placeholder whose prop is in: hidden, and out of the way.
local function hide(placeholder: BasePart)
	placeholder.Transparency = 1
	placeholder.CanCollide = false
	placeholder.CanQuery = false
	placeholder.CastShadow = false
	for _, child in placeholder:GetChildren() do
		if child:IsA("Light") then
			child.Enabled = false
		end
	end
end

-- A prop fitted into a placeholder part's box, facing the way the placeholder faces.
function PropService.fit(name: string, placeholder: BasePart, parent: Instance?): Model?
	local prop = Props[name]
	if not prop then
		return nil
	end
	local ratio = placeholder.Size / prop.size
	local scale = math.min(ratio.X, ratio.Y, ratio.Z)
	local model = PropService.build(name, placeholder.CFrame, scale, parent)
	if model then
		hide(placeholder)
	end
	return model
end

-- (QA, 2026-12-25) Under a low ceiling nobody gets up onto a piece they couldn't stand on without
-- their head going through (Headroom.fits): the room over it is solid, unseen, up to the ceiling, like
-- the truck stop's toilets. A home's piece is solid to its highest point (a bed to its headboard), so
-- that's every sofa, bed, chair, TV stand and table lamp under a 10-stud ceiling, but not the coffee
-- tables, which are the way over to a corner or two. It's exactly over the piece, which is solid
-- itself, so whatever looks for free floor to clean finds what it did before. `cframe`, `size`: the
-- piece; `others`: what isn't a ceiling (the TV over its stand).
local function keepOff(cframe: CFrame, size: Vector3, parent: Instance?, others: { Instance })
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = others
	params.RespectCanCollide = true
	local top = cframe * Vector3.new(0, size.Y / 2, 0)
	local hit = Workspace:Raycast(top + Vector3.new(0, 0.05, 0), Vector3.new(0, Headroom.TALLEST, 0), params)
	local room = if hit then hit.Position.Y - top.Y else nil
	if room == nil or Headroom.fits(room) then
		return
	end
	local over = Instance.new("Part")
	over.Name = "NoRoomAbove"
	over.Anchored = true
	over.CanTouch = false
	over.CastShadow = false
	over.Transparency = 1
	-- the piece's whole outline: a body can land on even a tenth of a stud left bare, and is then shoved up
	-- by this (QA, 2026-12-25, section 22.1); and no more, or the floor beside it would get less dust
	over.Size = Vector3.new(size.X, room, size.Z)
	over.CFrame = cframe * CFrame.new(0, (size.Y + room) / 2, 0)
	over.Parent = parent
end

local HIGH_UP = { Fridge = true, UpperCabinets = true, Hood = true, HoodChimney = true }

-- In every home with a room to clean ("LivingArea", src/kit/Apartment.luau and Colonial.luau): over its
-- solid furniture (`fitted`, every prop just put in on the map) and its kitchen counter. And in the
-- player's own studio and 2A beside it (tools/build-map.luau), 13.2 high: over the fridge, the upper
-- cabinets and the hood, which a player could get up on from the counter (QA, section 22.1). Everything
-- else there leaves room for the tallest.
local function keepOffTall(fitted: { Instance })
	local map = Workspace:FindFirstChild("Map")
	local studios = map and map:FindFirstChild("Apartment")
	for _, d in if studios then studios:GetDescendants() else {} do
		if d:IsA("BasePart") and d.CanCollide and HIGH_UP[d.Name] then
			keepOff(d.CFrame, d.Size, d.Parent, fitted)
		end
	end
	for _, name in { "Apartment", "Maplewood" } do
		local place = Workspace:FindFirstChild(name)
		for _, area in if place then place:GetDescendants() else {} do
			local unit = if area.Name == "LivingArea" then area.Parent else nil
			local home = if unit and unit.Name == "LivingRoom" then unit.Parent else unit
			for _, d in if home then home:GetDescendants() else {} do
				local prop = Props[d.Name]
				local scale = d:GetAttribute("Scale")
				if d:IsA("Model") and prop and prop.solid and type(scale) == "number" then
					keepOff(d.WorldPivot, prop.size * scale, d.Parent, fitted)
				elseif d:IsA("BasePart") and d.Name == "Counter" and d.CanCollide then
					keepOff(d.CFrame, d.Size, d.Parent, fitted)
				end
			end
		end
	end
end

-- A store car, cleaned up into a plain parked car: just its visible parts, anchored, in one Model
-- whose pivot is the middle of the car with the nose to -Z. Nil if it won't load.
local function loadStoreCar(info: PropConfig.StoreCar): Model?
	-- A copy saved in the place (ServerStorage.StoreCars.<asset id>) comes first: it's set up in
	-- Studio to draw lighter versions of itself further off (RenderFidelity Automatic, which only
	-- Studio can set; Milestone 4G). Otherwise the store's own copy, which always draws in full.
	local saved = ServerStorage:FindFirstChild("StoreCars")
	local copy = saved and saved:FindFirstChild(tostring(info.asset))
	local ok, container
	if copy then
		ok, container = true, copy:Clone()
	else
		ok, container = pcall(InsertService.LoadAsset, InsertService, info.asset)
	end
	if not ok then
		warn(`[PropService] car {info.asset} won't load: {container}`)
		return nil
	end
	local car = Instance.new("Model")
	local parts: { BasePart } = {}
	for _, d in container:GetDescendants() do
		if d:IsA("BasePart") then
			table.insert(parts, d)
		end
	end
	local rear, rears = Vector3.zero, 0
	for _, part in parts do
		-- Seats and invisible parts (wheel holders, hit boxes) stay behind and are thrown away.
		if part:IsA("Seat") or part:IsA("VehicleSeat") or part.Transparency >= 0.99 then
			continue
		end
		-- Keep only how it looks: no scripts, lights, sounds, effects, welds or signs. The number
		-- plate keeps its picture; other pictures (badges) go.
		for _, child in part:GetChildren() do
			local keep = child:IsA("DataModelMesh")
				or child:IsA("SurfaceAppearance")
				or child:IsA("BasePart")
				or (child:IsA("Decal") and string.find(part.Name, "Plate") ~= nil)
			if not keep then
				child:Destroy()
			end
		end
		part.Anchored = true
		part.CanCollide = true
		part.CanTouch = false
		part.Parent = car
		if part.Name == info.rear then
			rear += part.Position
			rears += 1
		end
	end
	container:Destroy()
	if rears == 0 then
		warn(`[PropService] car {info.asset} has no "{info.rear}" part`)
		car:Destroy()
		return nil
	end
	-- Point the pivot's -Z at the nose: away from the tail lights, along the car's long side.
	car.WorldPivot = CFrame.new()
	local box = car:GetBoundingBox()
	local back = rear / rears - box.Position
	local nose = if math.abs(back.X) > math.abs(back.Z)
		then Vector3.new(-math.sign(back.X), 0, 0)
		else Vector3.new(0, 0, -math.sign(back.Z))
	car.WorldPivot = CFrame.lookAt(box.Position, box.Position + nose)
	car.WorldPivot = car:GetBoundingBox()
	return car
end

local storeCars: { { car: Model, info: PropConfig.StoreCar } } = {}

-- The next parked car: the driveways take turns between the cars and between the paint colors.
-- Nil if no store car loaded.
local carsParked = 0
local function parkStoreCar(placeholder: BasePart): Model?
	if #storeCars == 0 then
		return nil
	end
	carsParked += 1
	local pick = storeCars[(carsParked - 1) % #storeCars + 1]
	local color = PropConfig.CarColors[(carsParked - 1) % #PropConfig.CarColors + 1]
	local car = pick.car:Clone()
	local _, size = car:GetBoundingBox()
	local scale = math.min(placeholder.Size.X * 1.05 / size.X, placeholder.Size.Z * CAR_LONGER / size.Z)
	car:ScaleTo(scale)
	-- Wheels on the ground where the placeholder's bottom is.
	car:PivotTo(placeholder.CFrame * CFrame.new(0, (size.Y * scale - placeholder.Size.Y) / 2, 0))
	for _, part in car:GetChildren() do
		if part:IsA("BasePart") and part.Name == pick.info.paint then
			part.Color = color
		end
	end
	car.Name = "Car"
	car:SetAttribute("Prop", "Car")
	car.Parent = placeholder.Parent
	hide(placeholder)
	return car
end

-- A home furniture piece's template (Props onDemand), once built; nil if there's no such piece.
function PropService.homePiece(name: string): Model?
	local folder = homePieces or building
	local found = folder and folder:FindFirstChild(name)
	return if found and found:IsA("Model") then found else nil
end

-- (playtest 2026-12-13) A home piece's template, built now if it isn't yet: a player's own
-- furniture no longer waits for the whole catalogue (about 15 s on a new server). Nil if there's no
-- such on-demand piece or its mesh won't load.
function PropService.ensureHomePiece(name: string): Model?
	local found = PropService.homePiece(name)
	local prop = Props[name]
	if found or not (prop and prop.onDemand) or not building then
		return found
	end
	if pieceWaiters[name] then
		table.insert(pieceWaiters[name], coroutine.running())
		coroutine.yield()
		return PropService.homePiece(name)
	end
	pieceWaiters[name] = {}
	PropService.build(name, CFrame.new(), 1, building)
	local list = pieceWaiters[name]
	pieceWaiters[name] = nil
	wake(list)
	return PropService.homePiece(name)
end

-- Waits until the home furniture templates are built (shortly after the world is ready).
function PropService.waitForHomePieces()
	if not homePieces then
		piecesEvent.Event:Wait()
	end
end

-- Waits until the clothing pieces' templates are built (the first on-demand pieces made).
function PropService.waitForWearPieces()
	if not wearReady then
		wearEvent.Event:Wait()
	end
end

-- Waits until the map props are in and the client props are published.
function PropService.waitUntilReady()
	if not ready then
		readyEvent.Event:Wait()
	end
end

function PropService.Start()
	-- the on-demand pieces' folder exists from the start, so a player's own pieces can be built
	-- the moment they're asked for (PropService.ensureHomePiece)
	local pieces = Instance.new("Folder")
	pieces.Name = "HomePieceMeshes"
	building = pieces
	task.spawn(function()
		-- Clients clone these (ReplicatedStorage.PropMeshes.<name>), built at the origin, full size.
		local shared = Instance.new("Folder")
		shared.Name = "PropMeshes"
		for name, prop in Props do
			if prop.forClients then
				PropService.build(name, CFrame.new(), 1, shared)
			end
		end
		shared.Parent = ReplicatedStorage

		for _, info in PropConfig.StoreCars do
			local car = loadStoreCar(info)
			if car then
				table.insert(storeCars, { car = car, info = info })
			end
		end

		-- Placeholders on the map, and in buildings made by the kit (the upstairs apartments' furniture).
		Workspace:WaitForChild("Map", 30)
		local fitted: { Instance } = {}
		for _, placeholder in Workspace:GetDescendants() do
			local name = placeholder:GetAttribute("Prop")
			if placeholder:IsA("BasePart") and type(name) == "string" then
				if not (name == "Car" and parkStoreCar(placeholder)) then
					local model = PropService.fit(name, placeholder, placeholder.Parent)
					if model then
						table.insert(fitted, model)
					end
				end
			end
		end
		keepOffTall(fitted)
		ready = true
		readyEvent:Fire()

		-- Home furniture, after the world is ready (36 meshes to load: they mustn't hold up the
		-- map). It stays here, on the server: HomeService sends a copy to a player only when their
		-- screen needs it (Props onDemand). Pieces a player asked for are already built.
		-- clothing first (a joining player's outfit waits for it), then the furniture
		local names = {}
		for name, prop in Props do
			if prop.onDemand then
				table.insert(names, name)
			end
		end
		table.sort(names, function(a, b)
			local wa, wb = isWearPiece(a), isWearPiece(b)
			if wa ~= wb then
				return wa
			end
			return a < b
		end)
		for _, name in names do
			if not wearReady and not isWearPiece(name) then
				wearReady = true
				wearEvent:Fire()
			end
			PropService.ensureHomePiece(name)
		end
		if not wearReady then
			wearReady = true
			wearEvent:Fire()
		end
		pieces.Parent = ServerStorage
		homePieces = pieces
		piecesEvent:Fire()
		print(
			string.format(
				"[PropService] furniture ready %.1f s after start (meshes: %d from the saved cache, %d loaded)",
				os.clock() - startedAt,
				meshHits,
				meshLoads
			)
		)
	end)
end

return PropService
