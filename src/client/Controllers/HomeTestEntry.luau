--!strict
-- TEMPORARY (2026-12-20, Julie's residential approvals, item 4: walking the homes on a real phone):
-- the test entry. The homes' outside doors stay shut until buying exists (the swappable-interior
-- standard), so nobody can get in. On Grind Line Test this gives the game's owner and the listed
-- testers, and nobody else, an "Open" prompt at six doors: townhome 1's front and back doors, the
-- Linden Court Apartments' glass entrance, flat A2's front door and its balcony door (added
-- 2026-12-27, with clear walls on the balcony's rail so nobody jumps off it), and the detached house's
-- front door (Willow Crescent 1, added 2026-12-21). A door opens on that player's screen only: nothing goes to
-- the server, nothing is saved, everyone else still sees it shut, and the blinds stay drawn.
-- Who (no user id or name is written anywhere):
--   * the owner: the game's creator, a user, read from the game itself. (Executive Development,
--     2026-12-20: if Grind Line Test is ever group-owned, the owner part stays off; no fallback.)
--   * a listed tester (Executive Development, 2026-12-21: Julie's phone account is on the testers'
--     list but isn't the owner). The server's tester list (TesterSaveService, the test saves) is
--     never sent to clients; the server sends a listed tester's client a TesterSaveUpdate as their
--     save opens, and TesterController builds its "TesterSaves" panel from it. This reads that
--     panel rather than listening itself: an update that comes before anything listens is held for
--     the first listener only, so a second listener could miss it, or take it from the panel.
--     In Studio the server counts every player a tester, so there every player gets the prompts.
-- HomeTestEntry.allowed is the gate on its own and HomeTestEntry.resolve its wait, so QA can call
-- them with other details in a Play; nothing else switches the entry on.
-- On a live server the client can start before the game knows its creator (game.CreatorId still 0),
-- and a tester's answer comes only once their save is open, so Start waits for the game to load and
-- asks again every 2 s: a minute, then on Grind Line Test it keeps asking (2026-12-21: on version
-- 109 no prompts came). On Grind Line Test it prints one line to the client log, true/false answers
-- only, saying whether the entry is on and which part of the gate said yes or no (/console shows
-- it), and the line again if it comes on later.
-- While homes are for sale (Levels.HOMES_FOR_SALE) it leaves the apartments alone (2026-12-31): their doors
-- are the owners' then (HomeDoors), for a tester as for anybody.
-- On the pre-launch removal list (MASTER_DEVELOPMENT_ROADMAP.md): remove this file and its line in
-- init.client.luau before launch.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local BalconyDoor = require(ReplicatedStorage.Shared.Util.BalconyDoor)

local HomeTestEntry = {}

local TEST_PLACE = 120349618372230 -- Grind Line Test
local OPEN_ANGLE = 95 -- degrees, as DoorService's doors
local RESCAN = 2 -- seconds: a door streamed back in gets its prompt again
local GLASS = 0.2 -- the homes' window glass, clear as the builder has it (Look.glass)
local GATE_RETRY, GATE_WAIT = 2, 60 -- seconds: how often, and how long, to ask again for the creator

type Change = { part: BasePart, cf: CFrame?, hide: boolean? }
type Saved = { cf: CFrame, collide: boolean, transparency: number }
type Target = {
	kind: string, -- "front", "back", "entrance" or "balcony"
	home: string?, -- a Home's HomeId
	block: string?, -- an ApartmentBlock's name
	anchor: BasePart?, -- the part the prompt hangs on, while it's set up
	prompt: ProximityPrompt?,
	changes: (() -> { Change })?,
	saved: { [BasePart]: Saved }?, -- while open: each changed part as it was
	make: (() -> { Instance })?, -- what an open door adds on this screen (the balcony door's leaves)
	made: { Instance }?, -- while open: those
	guard: { Instance }?, -- the balcony's clear walls, there as long as the prompt is
}

local TARGETS: { Target } = {
	{ kind = "front", home = "LindenCourt01" }, -- townhome 1's front door
	{ kind = "back", home = "LindenCourt01" }, -- its glazed back door, to the terrace
	{ kind = "entrance", block = "LindenCourtApartmentsA" }, -- the apartments' glass entrance
	{ kind = "front", home = "LindenApartmentsA2" }, -- flat A2's front door
	{ kind = "balcony", home = "LindenApartmentsA2" }, -- and its glazed door to the balcony
	{ kind = "front", home = "WillowCrescent1" }, -- the detached house's front door
}

local player = Players.LocalPlayer

-- The gate: Grind Line Test only (so never an unpublished copy, place 0, nor the live game), and
-- there the game's owner (a game owned by a user, not a group, and only that user) or a listed
-- tester (`tester`: the server's answer reached this client). The same in Studio as anywhere.
function HomeTestEntry.allowed(
	placeId: number,
	creatorType: Enum.CreatorType,
	creatorId: number,
	userId: number,
	tester: boolean?
): boolean
	if placeId ~= TEST_PLACE then
		return false
	end
	return tester == true or (creatorType == Enum.CreatorType.User and creatorId > 0 and userId == creatorId)
end

-- A listed tester: TesterController has built its panel, which it does only on the server's
-- TesterSaveUpdate (sent to listed testers, on Grind Line Test or in Studio). Once seen, kept.
-- The one dependency: the panel's name. If TesterController ever renames it, testers lose the entry
-- (the owner keeps it). Both are removed together before launch (roadmap, 12z2).
local testerSeen = false
function HomeTestEntry.tester(): boolean
	if not testerSeen then
		local gui = player:FindFirstChildOfClass("PlayerGui")
		testerSeen = gui ~= nil and gui:FindFirstChild("TesterSaves") ~= nil
	end
	return testerSeen
end

-- The gate while the game settles: `read` gives what allowed takes, read afresh each time. While
-- the answer is no and the place is unknown (0) or Grind Line Test, it asks again every GATE_RETRY
-- seconds (`pause` waits), up to GATE_WAIT; anywhere else it stops at once. Returns allowed's answer
-- and the last values read. (A separate function so QA can run it with a `read` that starts at 0.)
function HomeTestEntry.resolve(
	read: () -> (number, Enum.CreatorType, number, number, boolean),
	pause: (number) -> ()
): (boolean, number, Enum.CreatorType, number, number, boolean)
	local placeId, creatorType, creatorId, userId, tester = read()
	local on = HomeTestEntry.allowed(placeId, creatorType, creatorId, userId, tester)
	local waited = 0
	while not on and (placeId == 0 or placeId == TEST_PLACE) and waited < GATE_WAIT do
		pause(GATE_RETRY)
		waited += GATE_RETRY
		placeId, creatorType, creatorId, userId, tester = read()
		on = HomeTestEntry.allowed(placeId, creatorType, creatorId, userId, tester)
	end
	return on, placeId, creatorType, creatorId, userId, tester
end

local function tagged(tag: string, match: (Instance) -> boolean): Instance?
	for _, m in CollectionService:GetTagged(tag) do
		if m:IsDescendantOf(Workspace) and match(m) then
			return m
		end
	end
	return nil
end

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

-- Each kind of door: the part its prompt hangs on, the prompt's place on it, and what opening it
-- changes (worked out when it opens, from where its pieces stand shut).
-- A balcony's also gives what the open door adds, and the clear walls on its rail.
type Found = (root: Instance) -> (BasePart?, Vector3, (() -> { Change })?, (() -> { Instance })?, (() -> { Instance })?)

-- A box of Util/BalconyDoor's, in the door's face frame `f`, on this screen only.
local function boxPart(f: CFrame, box: BalconyDoor.Box, parent: Instance): Part
	local a, b = Vector3.new(box.a[1], box.a[2], box.a[3]), Vector3.new(box.b[1], box.b[2], box.b[3])
	local cf = CFrame.new((a + b) / 2)
	if box.hinge and box.turn then
		local hinge = CFrame.new(box.hinge, 0, BalconyDoor.HINGE_Z)
		cf = hinge * CFrame.Angles(0, math.rad(box.turn), 0) * hinge:Inverse() * cf
	end
	local p = Instance.new("Part")
	p.Name = "TestEntry" .. box.name
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size = b - a
	p.CFrame = f * cf
	p.CanCollide = box.solid == true
	p.CanQuery, p.CanTouch = false, false
	p.Parent = parent
	return p
end

local FIND: { [string]: Found } = {
	-- the kit's six-panel door, kept shut (Residential's shutDoor): it swings into the hall round
	-- its Hinge part, as DoorService's doors do
	front = function(root)
		local door = root:FindFirstChild("Door.Front", true)
		local hinge = door and door:FindFirstChild("Hinge")
		local slab = door and door:FindFirstChild("Slab")
		if not (door and hinge and hinge:IsA("BasePart") and slab and slab:IsA("BasePart")) then
			return nil, Vector3.zero, nil
		end
		local model, pivot = door :: Instance, hinge :: BasePart
		return slab, Vector3.zero, function()
			local angle = model:GetAttribute("OpenAngle")
			local h = pivot.CFrame
			local turn = h * CFrame.Angles(0, math.rad(if type(angle) == "number" then angle else OPEN_ANGLE), 0) * h:Inverse()
			local out = {}
			for _, p in partsOf({ model }) do
				table.insert(out, { part = p, cf = turn * p.CFrame })
			end
			return out
		end
	end,
	-- the townhome's glazed back door (Residential's backDoor): the leaf, its glass and handle swing
	-- into the kitchen round the leaf's left edge (the handle is on the right). The threshold, a box
	-- in the door's face frame (+Z out of the wall, the wall's face at z 0), says where that is: the
	-- leaf's edge 0.2 in from the opening's side, the middle of the leaf at z -0.48.
	back = function(root)
		local door = root:FindFirstChild("Door.Back", true)
		local threshold = door and door:FindFirstChild("Threshold")
		if not (door and threshold and threshold:IsA("BasePart")) then
			return nil, Vector3.zero, nil
		end
		local moving = {}
		for _, name in { "Leaf", "Glass", "Handle" } do
			local c = door:FindFirstChild(name)
			if c then
				table.insert(moving, c)
			end
		end
		if #moving == 0 then
			return nil, Vector3.zero, nil
		end
		local base = threshold :: BasePart
		return base, Vector3.new(0, 3.5, 0), function()
			local size = base.Size
			-- the threshold runs from the wall's back face (z -wall) to 0.3 out: its middle is at
			-- (0.6 - size.Z) / 2 in the face frame
			local pivot = base.CFrame * CFrame.new(-size.X / 2 + 0.2, 0, -0.48 - (0.6 - size.Z) / 2)
			local turn = pivot * CFrame.Angles(0, math.rad(OPEN_ANGLE), 0) * pivot:Inverse()
			local out = {}
			for _, p in partsOf(moving) do
				table.insert(out, { part = p, cf = turn * p.CFrame })
			end
			return out
		end
	end,
	-- the apartments' entrance: glass doors between sidelights, built as one glass sheet and one
	-- frame. Opened, the glass, the frame and the pull handles go clear and let the owner through
	-- (the walls round them still stand).
	entrance = function(root)
		local glass = root:FindFirstChild("EntranceGlass", true)
		if not (glass and glass:IsA("BasePart")) then
			return nil, Vector3.zero, nil
		end
		local sheet = glass :: BasePart
		return sheet, Vector3.new(0, 3.5 - sheet.Size.Y / 2, 0), function()
			local list: { Instance } = { sheet }
			local core = sheet.Parent
			if core then
				for _, c in core:GetChildren() do
					if c.Name == "EntranceFrame" or c.Name == "PullHandle" then
						table.insert(list, c)
					end
				end
			end
			local out = {}
			for _, p in partsOf(list) do
				table.insert(out, { part = p, hide = true })
			end
			return out
		end
	end,
	-- the apartments' glazed balcony door (Residential's glazedDoor): built as one fixed frame and one
	-- pane, so opened, those go clear and Util/BalconyDoor's frame and two leaves stand in their place,
	-- swung out over the balcony. The threshold says where the door's face frame is (as at `back`), the
	-- pane how high the opening is.
	balcony = function(root)
		local door = nil
		for _, d in root:GetDescendants() do
			if d.Name == "Threshold" and d.Parent and string.match(d.Parent.Name, "^Window%.") then
				door = d.Parent
				break
			end
		end
		local threshold = door and door:FindFirstChild("Threshold")
		local frame = door and door:FindFirstChild("Frame")
		local glass = door and door:FindFirstChild("Glass")
		local balcony = root:FindFirstChild("Balcony")
		local slab = balcony and balcony:FindFirstChild("Slab")
		if
			not (threshold and threshold:IsA("BasePart") and glass and glass:IsA("BasePart"))
			or not (frame and frame:IsA("BasePart") and slab and slab:IsA("BasePart"))
		then
			return nil, Vector3.zero, nil
		end
		local model, bars, pane, floor = door :: Instance, frame :: BasePart, glass :: BasePart, slab :: BasePart
		local t = BalconyDoor.THRESHOLD
		local f = threshold.CFrame * CFrame.new(-t[1], -t[2], -t[3])
		local wide = threshold.Size.X
		local high = f:PointToObjectSpace(pane.CFrame.Position).Y + pane.Size.Y / 2 + BalconyDoor.BAR
		return threshold,
			Vector3.new(0, 3.5, 0),
			function()
				local list: { Instance } = { bars, pane }
				for _, c in model:GetChildren() do
					if c.Name == "Handle" then
						table.insert(list, c)
					end
				end
				local out = {}
				for _, p in partsOf(list) do
					table.insert(out, { part = p, hide = true })
				end
				return out
			end,
			function()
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
			function()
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
			end
	end,
}

local function clear(list: { Instance }?)
	for _, i in list or {} do
		i:Destroy()
	end
end

local function setOpen(t: Target, open: boolean)
	if open and t.changes and not t.saved then
		local changes = t.changes()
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
		t.saved = saved
		t.made = if t.make then t.make() else nil
	elseif not open and t.saved then
		clear(t.made)
		t.made = nil
		for p, s in t.saved do
			if p:IsDescendantOf(Workspace) then
				p.CFrame = s.cf
				p.CanCollide = s.collide
				p.Transparency = s.transparency
			end
		end
		t.saved = nil
	end
end

local function setUp(t: Target)
	local root = if t.home
		then tagged("Home", function(m)
			return m:GetAttribute("HomeId") == t.home
		end)
		elseif t.block then tagged("ApartmentBlock", function(m)
			return m.Name == t.block
		end)
		else nil
	if not root then
		return
	end
	local anchor, offset, changes, make, guard = FIND[t.kind](root)
	if not (anchor and changes) then
		return
	end
	local attachment = Instance.new("Attachment")
	attachment.Name = "TestEntry"
	attachment.Position = offset
	attachment.Parent = anchor
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Open"
	prompt.ObjectText = "Test entry"
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = attachment
	t.anchor, t.prompt, t.changes, t.saved = anchor, prompt, changes, nil
	t.make = make
	t.guard = if guard then guard() else nil
	prompt.Triggered:Connect(function()
		if t.prompt ~= prompt then
			return
		end
		setOpen(t, t.saved == nil)
		prompt.ActionText = if t.saved then "Close" else "Open"
	end)
end

-- An apartment door while homes are for sale: the owner's (HomeDoors), not this entry's.
local function ownersDoor(t: Target): boolean
	return (Levels :: any).HOMES_FOR_SALE == true
		and (t.block ~= nil or string.match(t.home or "", "^LindenApartments") ~= nil)
end

-- still in place: its prompt and the part it hangs on haven't streamed out
local function alive(t: Target): boolean
	local anchor, prompt = t.anchor, t.prompt
	return anchor ~= nil and prompt ~= nil and anchor:IsDescendantOf(Workspace) and prompt:IsDescendantOf(anchor)
end

-- The player stands over one of this home's floors (the standard's HomeFloor parts).
local function indoors(homeId: string): boolean
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local home = tagged("Home", function(m)
		return m:GetAttribute("HomeId") == homeId
	end)
	if not (root and root:IsA("BasePart") and home) then
		return false
	end
	for _, floor in CollectionService:GetTagged("HomeFloor") do
		if floor:IsA("BasePart") and floor:IsDescendantOf(home) then
			local at, half = floor.CFrame:PointToObjectSpace(root.Position), floor.Size / 2
			if math.abs(at.X) <= half.X and math.abs(at.Z) <= half.Z and at.Y > 0 and at.Y < half.Y + 10 then
				return true
			end
		end
	end
	return false
end

function HomeTestEntry.Start()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	local function read()
		return game.PlaceId, game.CreatorType, game.CreatorId, player.UserId, HomeTestEntry.tester()
	end
	local on, placeId, creatorType, creatorId, userId, tester = HomeTestEntry.resolve(read, function(seconds)
		task.wait(seconds)
	end)
	if placeId ~= TEST_PLACE then
		return
	end
	-- true/false only: never an id or a name
	local function report()
		print(
			string.format(
				"[HomeTestEntry] %s (user-owned game %s, creator known %s, you are the creator %s, tester %s)",
				if on then "on" else "off",
				tostring(creatorType == Enum.CreatorType.User),
				tostring(creatorId > 0),
				tostring(creatorId > 0 and userId == creatorId),
				tostring(tester)
			)
		)
	end
	report()
	-- still off after the first minute: a tester's answer can come later (a slow save), so it keeps
	-- asking, here only
	while not on do
		task.wait(RESCAN)
		placeId, creatorType, creatorId, userId, tester = read()
		on = HomeTestEntry.allowed(placeId, creatorType, creatorId, userId, tester)
		if on then
			report()
		end
	end
	-- the prompts, kept in place while the doors stream in and out
	while true do
		for _, t in TARGETS do
			if not ownersDoor(t) and not alive(t) then
				-- streamed out (or not set up yet): what's left of an open door goes back first
				setOpen(t, false)
				clear(t.guard)
				t.anchor, t.prompt, t.changes, t.make, t.guard = nil, nil, nil, nil, nil
				setUp(t)
			end
			-- (Level 16) During the player's Dog Visits (DogVisitController's folder) Pearl waits at this door: its
			-- button would take the place of hers. Indoors it stays, or nobody could get out (Residential).
			if t.prompt and t.home == "WillowCrescent1" then
				t.prompt.Enabled = Workspace:FindFirstChild("DogVisits") == nil or indoors("WillowCrescent1")
			end
		end
		task.wait(RESCAN)
	end
end

return HomeTestEntry
