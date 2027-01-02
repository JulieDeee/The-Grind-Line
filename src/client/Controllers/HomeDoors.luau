--!strict
-- The owner's doors (Residential, home buying, 2026-12-31; docs/world/HOME_BUYING_PLAN.md, section 3, and
-- docs/world/CONDO_BUYING_TO_OPEN.md, section 3 B). The map keeps every home shut. A player who has bought a
-- condo gets an "Open" prompt on this screen at three doors, and nobody else does: the building's glass
-- entrance, the condo's front door, and its balcony door. The same goes for a condo for sale while they're
-- visiting it. A door opens on their own screen only: nothing goes to the server, nothing is saved, and
-- everybody else still sees it shut.
--
--   HomeDoors.setVisit(homeId?)  the home for sale they're looking round now; nil when the visit is over
--
-- While a door is theirs, the gold trail may lead through it shut, as it does through every working door
-- (DoorService marks those for everyone; these only count on this screen).
--
-- When a visit ends while they're still inside, its doors stay theirs until they're out, so nobody is ever
-- shut in, and no door shuts on somebody standing in it.
--
-- Condos only: the balcony door's way of opening is approved for them (Executive Development, 2026-12-31).
-- The townhomes' and houses' doors get their own yes, so a home that isn't in an apartment block has none.
--
-- NOT STARTED YET, and not tried in Studio: the line in init.client.luau comes with the Studio turn that
-- brings the doors in (Turn 3), after HomeController's. Even then nothing runs until homes are for sale.
--
-- The three doors open as HomeTestEntry's do; that file goes before launch, so this one doesn't lean on it.
-- `lune run tools/westbridge-build/BalconyDoorCheck` checks both on copies of the built balconies.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Homes = require(ReplicatedStorage.Shared.Config.Homes)
local BalconyDoor = require(ReplicatedStorage.Shared.Util.BalconyDoor)
local HomeController = require(script.Parent.HomeController)

local HomeDoors = {}

local OPEN_ANGLE = 95 -- degrees, as DoorService's doors
local CHECK = 1 -- seconds: a door streamed back in gets its prompt again
local REACH = 8 -- studs from a door to its prompt
local GLASS = 0.2 -- the homes' window glass, clear as the builder has it (Look.glass)

type Change = { part: BasePart, cf: CFrame?, hide: boolean? }
type Saved = { cf: CFrame, collide: boolean, transparency: number }
type Found = {
	anchor: BasePart, -- the part the prompt hangs on
	offset: Vector3, -- and where on it
	changes: () -> { Change }, -- what opening it changes, from where its pieces stand shut
	make: (() -> { Instance })?, -- what an open door adds on this screen (the balcony door's leaves)
	guard: (() -> { Instance })?, -- the clear walls on a balcony's rail, there as long as the prompt is
	way: { BasePart }?, -- what the trail to the home goes through while the door is shut
}
type Door = {
	homeId: string,
	found: Found?,
	prompt: ProximityPrompt?,
	saved: { [BasePart]: Saved }?, -- while open: each changed part as it was
	made: { Instance }?,
	guard: { Instance }?,
	way: { Instance }?, -- the trail's marks
}

local player = Players.LocalPlayer
local doors: { [string]: Door } = {} -- by kind and home, or by building for its entrance
local visiting: string? = nil

----------------------------------------------------------------------------------------------------
-- Still inside? (numbers only, so tests/homedoors checks them)
----------------------------------------------------------------------------------------------------

-- `x`, `y`, `z`: the player from the middle of the condo's floor part, in its own frame; `halfX`, `halfZ`:
-- half the floor. True in the condo, on its balcony (6 deep), and until they're 3 clear of its front door.
function HomeDoors.inHome(x: number, y: number, z: number, halfX: number, halfZ: number): boolean
	return math.abs(x) <= halfX + 3 and math.abs(z) <= halfZ + 8 and y > -2 and y < 11
end

-- `x`, `y`, `z`: the player in the entrance glass's own frame, +z out to the street. True in the building
-- (both are 88 wide or less, 42 deep or less and three storeys), on a balcony upstairs (6 out from the wall:
-- whoever is there still has to come down and out), and until they're 3 clear of the glass.
function HomeDoors.inBuilding(x: number, y: number, z: number): boolean
	local out = if y > 6 then 9 else 3
	return math.abs(x) <= 46 and z <= out and z >= -44 and math.abs(y) <= 40
end

----------------------------------------------------------------------------------------------------
-- The doors, as Residential.luau builds them
----------------------------------------------------------------------------------------------------

-- every BasePart in the list and under it
local function partsOf(list: { Instance }): { BasePart }
	local out = {}
	for _, i in list do
		if i:IsA("BasePart") then
			table.insert(out, i)
		end
		for _, d in i:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(out, d)
			end
		end
	end
	return out
end

local function cleared(list: { Instance }): { Change }
	local out = {}
	for _, p in partsOf(list) do
		table.insert(out, { part = p, hide = true })
	end
	return out
end

-- A box of Util/BalconyDoor's, in the door's face frame `f`, on this screen only.
local function boxPart(f: CFrame, box: BalconyDoor.Box, parent: Instance): Part
	local a, b = Vector3.new(box.a[1], box.a[2], box.a[3]), Vector3.new(box.b[1], box.b[2], box.b[3])
	local cf = CFrame.new((a + b) / 2)
	if box.hinge and box.turn then
		local hinge = CFrame.new(box.hinge, 0, BalconyDoor.HINGE_Z)
		cf = hinge * CFrame.Angles(0, math.rad(box.turn), 0) * hinge:Inverse() * cf
	end
	local p = Instance.new("Part")
	p.Name = "HomeDoor" .. box.name
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size = b - a
	p.CFrame = f * cf
	p.CanCollide = box.solid == true
	p.CanQuery, p.CanTouch = false, false
	p.Parent = parent
	return p
end

local FIND: { [string]: (Instance) -> Found? } = {
	-- the condo's six-panel front door: it swings into the hall round its Hinge part
	front = function(home)
		local door = home:FindFirstChild("Door.Front", true)
		local hinge = door and door:FindFirstChild("Hinge")
		local slab = door and door:FindFirstChild("Slab")
		if not (door and hinge and hinge:IsA("BasePart") and slab and slab:IsA("BasePart")) then
			return nil
		end
		local model, pivot = door :: Instance, hinge :: BasePart
		return {
			anchor = slab,
			offset = Vector3.zero,
			way = partsOf({ model }),
			changes = function()
				local angle = model:GetAttribute("OpenAngle")
				local h = pivot.CFrame
				local turn = h
					* CFrame.Angles(0, math.rad(if type(angle) == "number" then angle else OPEN_ANGLE), 0)
					* h:Inverse()
				local out = {}
				for _, p in partsOf({ model }) do
					table.insert(out, { part = p, cf = turn * p.CFrame })
				end
				return out
			end,
		}
	end,
	-- the building's glass entrance, one sheet and one frame: opened, they and the pull handles go clear
	entrance = function(block)
		local glass = block:FindFirstChild("EntranceGlass", true)
		if not (glass and glass:IsA("BasePart")) then
			return nil
		end
		local sheet = glass :: BasePart
		local function pieces(): { Instance }
			local list: { Instance } = { sheet }
			local core = sheet.Parent
			for _, c in if core then core:GetChildren() else {} do
				if c.Name == "EntranceFrame" or c.Name == "PullHandle" then
					table.insert(list, c)
				end
			end
			return list
		end
		return {
			anchor = sheet,
			offset = Vector3.new(0, 3.5 - sheet.Size.Y / 2, 0),
			way = partsOf(pieces()),
			changes = function()
				return cleared(pieces())
			end,
		}
	end,
	-- the glazed balcony door, one fixed frame and one pane: opened, those go clear and Util/BalconyDoor's
	-- frame and two leaves stand in their place, swung out over the balcony
	balcony = function(home)
		local door: Instance? = nil
		for _, d in home:GetDescendants() do
			if d.Name == "Threshold" and d.Parent and string.match(d.Parent.Name, "^Window%.") then
				door = d.Parent
				break
			end
		end
		local threshold = door and door:FindFirstChild("Threshold")
		local frame = door and door:FindFirstChild("Frame")
		local glass = door and door:FindFirstChild("Glass")
		local balcony = home:FindFirstChild("Balcony")
		local slab = balcony and balcony:FindFirstChild("Slab")
		if
			not (threshold and threshold:IsA("BasePart") and glass and glass:IsA("BasePart"))
			or not (frame and frame:IsA("BasePart") and slab and slab:IsA("BasePart"))
		then
			return nil
		end
		local model, bars, pane, floor =
			door :: Instance, frame :: BasePart, glass :: BasePart, slab :: BasePart
		-- the threshold says where the door's face frame is, the pane how high the opening is
		local t = BalconyDoor.THRESHOLD
		local f = threshold.CFrame * CFrame.new(-t[1], -t[2], -t[3])
		local wide = threshold.Size.X
		local high = f:PointToObjectSpace(pane.CFrame.Position).Y + pane.Size.Y / 2 + BalconyDoor.BAR
		return {
			anchor = threshold,
			offset = Vector3.new(0, 3.5, 0),
			changes = function()
				local list: { Instance } = { bars, pane }
				for _, c in model:GetChildren() do
					if c.Name == "Handle" then
						table.insert(list, c)
					end
				end
				return cleared(list)
			end,
			make = function()
				local out: { Instance } = {}
				local handle = model:FindFirstChild("Handle")
				for _, box in BalconyDoor.open(wide, high) do
					local p = boxPart(f, box, model)
					local like = if box.glass
						then pane
						elseif box.brass and handle and handle:IsA("BasePart") then handle
						else bars
					p.Color, p.Material, p.MaterialVariant = like.Color, like.Material, like.MaterialVariant
					p.Reflectance, p.CastShadow = like.Reflectance, like.CastShadow
					p.Transparency = if box.glass then GLASS else 0
					table.insert(out, p)
				end
				return out
			end,
			guard = function()
				-- the slab in the door's frame: along the wall, and how far out it reaches
				local c = f:PointToObjectSpace(floor.CFrame.Position)
				local s = f:VectorToObjectSpace(floor.CFrame:VectorToWorldSpace(floor.Size))
				local hx, hy, hz = math.abs(s.X) / 2, math.abs(s.Y) / 2, math.abs(s.Z) / 2
				local out: { Instance } = {}
				for _, box in BalconyDoor.guard(c.X - hx, c.X + hx, c.Z + hz, c.Y + hy) do
					local p = boxPart(f, box, floor.Parent :: Instance)
					p.Transparency, p.CastShadow = 1, false
					table.insert(out, p)
				end
				return out
			end,
		}
	end,
}

----------------------------------------------------------------------------------------------------
-- Opening and shutting, on this screen
----------------------------------------------------------------------------------------------------

local function clear(list: { Instance }?)
	for _, i in list or {} do
		i:Destroy()
	end
end

local function setOpen(door: Door, open: boolean)
	local found = door.found
	if open and found and not door.saved then
		local changes = found.changes()
		local saved: { [BasePart]: Saved } = {}
		-- every part's place first: moving one welded part can move another
		for _, c in changes do
			local p = c.part
			saved[p] = { cf = p.CFrame, collide = p.CanCollide, transparency = p.Transparency }
		end
		for _, c in changes do
			local p = c.part
			if c.cf then
				p.CFrame = c.cf
			end
			p.CanCollide = false
			if c.hide then
				p.Transparency = 1
			end
		end
		door.saved = saved
		door.made = if found.make then found.make() else nil
	elseif not open and door.saved then
		clear(door.made)
		door.made = nil
		-- (streamed out too: the same part can come back, and it should come back shut)
		for p, s in door.saved do
			p.CFrame = s.cf
			p.CanCollide = s.collide
			p.Transparency = s.transparency
		end
		door.saved = nil
	end
end

-- The door as the map has it, with no prompt.
local function takeDown(door: Door)
	setOpen(door, false)
	clear(door.guard)
	clear(door.way)
	if door.prompt then
		local attachment = door.prompt.Parent
		door.prompt:Destroy()
		if attachment then
			attachment:Destroy()
		end
	end
	door.found, door.prompt, door.guard, door.way = nil, nil, nil, nil
end

local function setUp(door: Door, found: Found, words: string)
	local attachment = Instance.new("Attachment")
	attachment.Name = "HomeDoor"
	attachment.Position = found.offset
	attachment.Parent = found.anchor
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Open"
	prompt.ObjectText = words
	prompt.MaxActivationDistance = REACH
	prompt.RequiresLineOfSight = false
	prompt.Parent = attachment
	door.found, door.prompt = found, prompt
	door.guard = if found.guard then found.guard() else nil
	local way: { Instance } = {}
	for _, p in found.way or {} do -- (it only counts inside each part: DoorService)
		local through = Instance.new("PathfindingModifier")
		through.PassThrough = true
		through.Label = "Door"
		through.Parent = p
		table.insert(way, through)
	end
	door.way = way
	prompt.Triggered:Connect(function()
		if door.prompt == prompt then
			setOpen(door, door.saved == nil)
			prompt.ActionText = if door.saved then "Close" else "Open"
		end
	end)
end

-- still in place: its prompt and the part it hangs on haven't streamed out
local function alive(door: Door): boolean
	local found, prompt = door.found, door.prompt
	return found ~= nil
		and prompt ~= nil
		and found.anchor:IsDescendantOf(Workspace)
		and prompt:IsDescendantOf(found.anchor)
end

----------------------------------------------------------------------------------------------------
-- Whose doors
----------------------------------------------------------------------------------------------------

-- A condo in the map, and its building; nil for a home that isn't in one, or isn't here now.
local function condo(homeId: string): (Instance?, Instance?)
	for _, home in CollectionService:GetTagged("Home") do
		if home:GetAttribute("HomeId") == homeId and home:IsDescendantOf(Workspace) then
			local block = home.Parent
			while block and not block:HasTag("ApartmentBlock") do
				block = block.Parent
			end
			if block then
				return home, block
			end
			return nil, nil
		end
	end
	return nil, nil
end

local function rootPosition(): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.CFrame.Position else nil
end

-- The player is still behind this door (or in it), so it can't be taken from them yet.
local function behind(key: string, door: Door): boolean
	local at = rootPosition()
	if not at then
		return true -- (no character for the moment: nothing changes)
	end
	if string.match(key, "^entrance:") then
		local found = door.found
		if not found then
			return false
		end
		local q = found.anchor.CFrame:PointToObjectSpace(at)
		return HomeDoors.inBuilding(q.X, q.Y, q.Z)
	end
	local home = condo(door.homeId)
	local floors = home and home:FindFirstChild("Floors")
	local floor = floors and floors:FindFirstChild("Floor0")
	if not (floor and floor:IsA("BasePart")) then
		return false
	end
	local q = floor.CFrame:PointToObjectSpace(at)
	return HomeDoors.inHome(q.X, q.Y, q.Z, floor.Size.X / 2, floor.Size.Z / 2)
end

-- The homes whose doors are theirs now: the ones they've bought, and the one they're visiting.
local function mine(): { string }
	local out = {}
	local snapshot = HomeController.snapshot()
	for id in if snapshot and snapshot.homes then snapshot.homes else {} do
		table.insert(out, id)
	end
	table.sort(out)
	if visiting and not table.find(out, visiting) then
		table.insert(out, visiting)
	end
	return out
end

local function update()
	local wanted: { [string]: { homeId: string, kind: string, root: Instance, words: string } } = {}
	for _, id in mine() do
		local known = Homes.get(id)
		local home, block = condo(id)
		if known and home and block then
			wanted["front:" .. id] = { homeId = id, kind = "front", root = home, words = known.name }
			wanted["balcony:" .. id] = { homeId = id, kind = "balcony", root = home, words = known.name }
			-- (one entrance, however many condos of theirs are behind it)
			wanted["entrance:" .. block.Name] =
				{ homeId = id, kind = "entrance", root = block, words = known.address }
		end
	end
	for key, door in doors do
		if not wanted[key] and not (alive(door) and behind(key, door)) then
			takeDown(door)
			doors[key] = nil
		end
	end
	for key, w in wanted do
		local door: Door = doors[key] or { homeId = w.homeId }
		door.homeId = w.homeId
		doors[key] = door
		if not alive(door) then
			takeDown(door) -- streamed out: what's left of an open door goes back first
			local found = FIND[w.kind](w.root)
			if found then
				setUp(door, found, w.words)
			end
		end
	end
end

-- (Gameplay's visit) The home for sale this player is looking round now; nil once it's over.
function HomeDoors.setVisit(homeId: string?)
	visiting = homeId
	if Homes.open() then
		update()
	end
end

function HomeDoors.Start()
	if not Homes.open() then
		return
	end
	HomeController.onChanged(update) -- the condo they've just bought
	while true do
		update()
		task.wait(CHECK)
	end
end

return HomeDoors
