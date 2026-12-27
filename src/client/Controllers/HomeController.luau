-- Your home on your own screen (Milestone 7.2; docs/gameplay/MILESTONE_7_PLAN.md).
--
-- The server keeps the layout (HomeService: what stands in each spot and decoration place, saved by
-- home). This builds it here, on this player's screen only, from the props shared in
-- the furniture pieces the server sends this screen on demand (Pieces). Every part is local and has CanCollide, CanTouch and CanQuery off:
-- no one bumps into it (not even you), jobs and raycasts never see it, and the server's movement
-- and collision are untouched. Two players in the studio each see their own furniture.
--
-- A piece that replaces one of the studio's own (the bed, the rug) hides the original on this screen
-- only; "Restore" in the Home app shows it again. A floor marker (TVSlot, SofaSlot) is hidden while
-- something stands on it.
--
-- Previews: the Home app and Shopping can show a piece you don't own in its place for a while
-- (outlined), so you can see it before buying.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Items = require(ReplicatedStorage.Shared.Config.Items)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local Net = require(ReplicatedStorage.Shared.Net)
local Pieces = require(script.Parent.Pieces)

local player = Players.LocalPlayer

local HomeController = {}

local PREVIEW_SECONDS = 60
local PREVIEW_OUTLINE = Color3.fromRGB(245, 184, 61) -- the phone's gold

-- `homes`: (home buying) every home you have, while homes are for sale, as the server sends it
-- (docs/gameplay/HOME_BUYING_SERVER.md, section 4).
export type Snapshot = {
	current: string,
	spots: { [string]: string },
	decor: { [string]: string },
	homes: { [string]: any }?,
}

local snapshot: Snapshot? = nil
local preview: { placeId: string, itemId: string, token: number }? = nil
local previewToken = 0
local listeners: { () -> () } = {}
local folder: Folder? = nil
local hidden: { [Instance]: boolean } = {} -- the studio's own pieces and markers hidden here

local function changed()
	for _, fn in listeners do
		task.spawn(fn)
	end
end

local function homeModel(home: any): Instance?
	local node: Instance? = Workspace
	for _, name in home.path do
		node = node and node:FindFirstChild(name)
	end
	return node
end

local function floorOf(home: any): BasePart?
	local model = homeModel(home)
	local floor = model and model:FindFirstChild(home.floor)
	return if floor and floor:IsA("BasePart") then floor else nil
end

-- Hide (or show again) one of the studio's own pieces on this screen.
local function setHidden(root: Instance, hide: boolean)
	local list = root:GetDescendants()
	table.insert(list, root)
	for _, d in list do
		if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then
			(d :: any).LocalTransparencyModifier = if hide then 1 else 0
		elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
			d.Enabled = not hide
		end
	end
	hidden[root] = if hide then true else nil
end

-- A copy of a piece's prop, local and out of everyone's way.
local function copyOf(item: any): Model?
	local prop = item.model and Pieces.cached(item.model)
	if not prop then
		return nil
	end
	local copy = prop:Clone()
	local model: Model
	if copy:IsA("Model") then
		model = copy
	else
		model = Instance.new("Model")
		copy.Parent = model
	end
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanTouch = false
			d.CanQuery = false
			d.Massless = true
		elseif d:IsA("Script") or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	model.Name = item.id
	return model
end

-- The size of a model's footprint on the floor once turned to face (fx, fz).
local function footprint(size: Vector3, fx: number, fz: number): (number, number)
	local yaw = math.atan2(-fx, -fz) -- the model's front is its -Z
	local c, s = math.abs(math.cos(yaw)), math.abs(math.sin(yaw))
	return c * size.X + s * size.Z, s * size.X + c * size.Z
end

-- Places a model in a spot or decoration place of `home`, measured from its floor.
local function put(model: Model, floor: BasePart, place: any, isSpot: boolean)
	local fx, fz = place.faceX, place.faceZ
	local len = math.sqrt(fx * fx + fz * fz)
	fx, fz = fx / len, fz / len
	local yaw = math.atan2(-fx, -fz)
	model:PivotTo(CFrame.Angles(0, yaw, 0))
	local _, size = model:GetBoundingBox()
	if isSpot then
		-- shrink to fit the spot if it must (never grow)
		local ex, ez = footprint(size, fx, fz)
		local scale = math.min(1, place.w / ex, place.d / ez)
		if scale < 0.999 then
			model:ScaleTo(model:GetScale() * scale)
		end
	end
	model:PivotTo(CFrame.Angles(0, yaw, 0))
	local box, boxSize = model:GetBoundingBox()
	local top = floor.Size.Y / 2
	local target: CFrame
	if isSpot then
		target = floor.CFrame * CFrame.new(place.x, top + boxSize.Y / 2, place.z)
	elseif place.kind == "Wall" then
		-- its back against the wall, the middle at the place's height
		local depth = boxSize.Z -- the box turns with the model: its Z is front to back
		target = floor.CFrame
			* CFrame.new(
				place.x + fx * (depth / 2 + 0.05),
				top + place.height,
				place.z + fz * (depth / 2 + 0.05)
			)
	else
		target = floor.CFrame * CFrame.new(place.x, top + place.height + boxSize.Y / 2, place.z)
	end
	-- move the box's middle to the target (floor-aligned, so only its position changes)
	local shift = target.Position - box.Position
	model:PivotTo(CFrame.new(shift) * model:GetPivot())
end

local fetching: { [string]: boolean } = {} -- pieces on their way (or that didn't come)
local wantedNow: { [string]: boolean } = {} -- the pieces the home shows (or is waiting for)
local missing = false -- some wanted piece wasn't here at the last drawing
local redrawQueued = false
local waitingForFloor = false -- (11.2) the home's floor hasn't streamed in yet

local function render()
	if folder then
		folder:Destroy()
		folder = nil
	end
	for root in hidden do
		setHidden(root, false)
	end
	local snap = snapshot
	if not snap then
		return
	end
	local home = Lifestyle.home(snap.current)
	local floor = home and floorOf(home)
	if not (home and floor) then
		-- (11.2, streaming) the home model is kept loaded (Persistent), but it can arrive after the
		-- home's data: draw it again when its floor arrives
		local model = home and homeModel(home)
		if model and not waitingForFloor then
			waitingForFloor = true
			model.ChildAdded:Once(function()
				waitingForFloor = false
				render()
			end)
		end
		return
	end
	local model = homeModel(home) :: Instance
	-- the pieces this home shows: kept on this screen; any not here yet are asked for, and the home
	-- is drawn again when they arrive
	local wanted: { [string]: boolean } = {}
	for _, itemId in snap.spots do
		local item = Items.get(itemId)
		if item and item.model then
			wanted[item.model] = true
		end
	end
	for _, itemId in snap.decor do
		local item = Items.get(itemId)
		if item and item.model then
			wanted[item.model] = true
		end
	end
	local previewItem = preview and Items.get(preview.itemId)
	if previewItem and previewItem.model then
		wanted[previewItem.model] = true
	end
	Pieces.pin(wanted)
	wantedNow = wanted
	missing = false
	for name in wanted do
		if not Pieces.cached(name) then
			missing = true
		end
	end
	for name in wanted do
		if not Pieces.cached(name) and not fetching[name] then
			fetching[name] = true
			task.spawn(function()
				local got = Pieces.get(name)
				fetching[name] = nil -- (if it didn't come, the next change asks again)
				if got then
					render()
				end
			end)
		end
	end
	local f = Instance.new("Folder")
	f.Name = "MyHome" -- local to this screen: never replicated
	local function show(placeId: string, isSpot: boolean, place: any)
		local itemId = (if isSpot then snap.spots[placeId] else snap.decor[placeId])
		local previewing = preview ~= nil and preview.placeId == placeId
		if previewing then
			itemId = (preview :: any).itemId
		end
		local item = itemId and Items.get(itemId)
		local copy = item and copyOf(item)
		if not copy then
			return
		end
		put(copy, floor, place, isSpot)
		if previewing then
			local outline = Instance.new("Highlight")
			outline.FillTransparency = 1
			outline.OutlineColor = PREVIEW_OUTLINE
			outline.DepthMode = Enum.HighlightDepthMode.Occluded
			outline.Parent = copy
		end
		copy.Parent = f
		if isSpot and place.replaces then
			local own = model:FindFirstChild("Furniture")
			own = own and own:FindFirstChild(place.replaces)
			if own then
				setHidden(own, true)
			end
		end
		if isSpot and place.marker then
			local slots = model:FindFirstChild("FurnitureSlots")
			local marker = slots and slots:FindFirstChild(place.marker)
			if marker then
				setHidden(marker, true)
			end
		end
	end
	for _, spot in home.spots do
		show(spot.id, true, spot)
	end
	for _, place in home.decor do
		show(place.id, false, place)
	end
	f.Parent = Workspace
	folder = f
end

local function setSnapshot(raw: unknown)
	if type(raw) ~= "table" then
		return
	end
	local r = raw :: any
	if type(r.current) ~= "string" then
		return
	end
	local clean: Snapshot = { current = r.current, spots = {}, decor = {} }
	for _, part in { "spots", "decor" } do
		if type(r[part]) == "table" then
			for placeId, itemId in r[part] do
				if type(placeId) == "string" and type(itemId) == "string" then
					(clean :: any)[part][placeId] = itemId
				end
			end
		end
	end
	clean.homes = if type(r.homes) == "table" then r.homes else nil
	snapshot = clean
	render()
	changed()
end

----------------------------------------------------------------------------------------------------
-- For the Home app and Shopping
----------------------------------------------------------------------------------------------------

function HomeController.snapshot(): Snapshot?
	return snapshot
end

function HomeController.onChanged(fn: () -> ())
	table.insert(listeners, fn)
end

-- The place a piece would go in your home now: its spot, or the decoration place it would take
-- (the one it's in, else the first free one of its kind, else the first of its kind).
function HomeController.placeFor(itemId: string): string?
	local item = Lifestyle.get(itemId)
	local home = snapshot and Lifestyle.home(snapshot.current)
	if not (item and home) then
		return nil
	end
	if item.spot then
		return item.spot
	end
	local snap = snapshot :: Snapshot
	local first, free = nil, nil
	for _, place in home.decor do
		if place.kind == item.decor then
			if snap.decor[place.id] == itemId then
				return place.id
			end
			first = first or place.id
			if not snap.decor[place.id] then
				free = free or place.id
			end
		end
	end
	return free or first
end

-- Shows a piece in its place on your screen for a while (outlined). Returns the place, or nil.
function HomeController.preview(itemId: string, placeId: string?): string?
	local item = Items.get(itemId)
	local place = placeId or HomeController.placeFor(itemId)
	if not (item and item.model and place) then
		return nil
	end
	previewToken += 1
	local token = previewToken
	preview = { placeId = place, itemId = itemId, token = token }
	render()
	changed()
	task.delay(PREVIEW_SECONDS, function()
		if preview and preview.token == token then
			HomeController.endPreview()
		end
	end)
	return place
end

function HomeController.endPreview()
	if preview then
		preview = nil
		render()
		changed()
	end
end

function HomeController.previewing(): string?
	return preview and preview.itemId
end

-- Where to walk to get home (the middle of the floor), for directions.
function HomeController.homePosition(): Vector3?
	local home = snapshot and Lifestyle.home(snapshot.current) or Lifestyle.home(Lifestyle.FIRST_HOME)
	local floor = home and floorOf(home)
	return floor and (floor.CFrame * CFrame.new(-13, floor.Size.Y / 2 + 3, 0)).Position
end

-- Whether you're standing in your home now.
function HomeController.isHome(): boolean
	local home = snapshot and Lifestyle.home(snapshot.current) or Lifestyle.home(Lifestyle.FIRST_HOME)
	local floor = home and floorOf(home)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not (home and floor and root) then
		return false
	end
	local p = floor.CFrame:PointToObjectSpace(root.Position)
	local b = home.bounds
	return p.X >= b.minX - 1 and p.X <= b.maxX + 1 and p.Z >= b.minZ - 1 and p.Z <= b.maxZ + 1 and p.Y < 14
end

function HomeController.Start()
	Net.event("HomeUpdate").OnClientEvent:Connect(setSnapshot)
	-- a piece the home is waiting for has arrived: draw again (once, however many arrive together)
	task.spawn(function()
		local store = player:WaitForChild("PlayerGui"):WaitForChild("HomePieces", math.huge)
		store.ChildAdded:Connect(function(piece)
			if missing and wantedNow[piece.Name] and not redrawQueued then
				redrawQueued = true
				task.defer(function()
					redrawQueued = false
					render()
				end)
			end
		end)
	end)
	task.spawn(function()
		while player:GetAttribute("DataLoaded") ~= true do
			player:GetAttributeChangedSignal("DataLoaded"):Wait()
		end
		local ok, snap = pcall(function()
			return Net.func("GetHome"):InvokeServer()
		end)
		if ok then
			setSnapshot(snap)
		end
	end)
end

return HomeController
