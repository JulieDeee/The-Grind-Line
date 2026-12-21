--!strict
-- TEMPORARY (2026-12-20, Julie's residential approvals, item 4: walking the homes on a real phone):
-- the owner-only test entry. The homes' outside doors stay shut until buying exists (the
-- swappable-interior standard), so nobody can get in. On Grind Line Test this gives the game's
-- owner, and nobody else, an "Open" prompt at five doors: townhome 1's front and back doors, the
-- Linden Court Apartments' glass entrance, flat A2's front door and the detached house's front door
-- (Willow Crescent 1, added 2026-12-21). A door opens on the owner's screen only: nothing goes to
-- the server, nothing is saved, everyone else still sees it shut, and the blinds stay drawn. Nobody
-- else gets the prompts, in Studio either.
-- The owner is the game's creator, a user, read from the game itself: no user id or name is written
-- anywhere. (Executive Development, 2026-12-20: if Grind Line Test is ever group-owned, this stays
-- off; there's no fallback.) HomeTestEntry.allowed is the gate on its own, so QA can call it with a
-- non-owner's details in a Play; nothing else switches the entry on.
-- On a live server the client can start before the game knows its creator (game.CreatorId still 0),
-- so Start waits for the game to load and asks again every 2 s for up to a minute (2026-12-21: on
-- version 109 the owner got no prompts). On Grind Line Test it then prints one line to the client
-- log, true/false answers only, saying whether the entry is on and, if not, which part of the gate
-- said no: the owner can read it with /console.
-- On the pre-launch removal list (MASTER_DEVELOPMENT_ROADMAP.md): remove this file and its line in
-- init.client.luau before launch.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local HomeTestEntry = {}

local TEST_PLACE = 120349618372230 -- Grind Line Test
local OPEN_ANGLE = 95 -- degrees, as DoorService's doors
local RESCAN = 2 -- seconds: a door streamed back in gets its prompt again
local GATE_RETRY, GATE_WAIT = 2, 60 -- seconds: how often, and how long, to ask again for the creator

type Change = { part: BasePart, cf: CFrame?, hide: boolean? }
type Saved = { cf: CFrame, collide: boolean, transparency: number }
type Target = {
	kind: string, -- "front", "back" or "entrance"
	home: string?, -- a Home's HomeId
	block: string?, -- an ApartmentBlock's name
	anchor: BasePart?, -- the part the prompt hangs on, while it's set up
	prompt: ProximityPrompt?,
	changes: (() -> { Change })?,
	saved: { [BasePart]: Saved }?, -- while open: each changed part as it was
}

local TARGETS: { Target } = {
	{ kind = "front", home = "LindenCourt01" }, -- townhome 1's front door
	{ kind = "back", home = "LindenCourt01" }, -- its glazed back door, to the terrace
	{ kind = "entrance", block = "LindenCourtApartmentsA" }, -- the apartments' glass entrance
	{ kind = "front", home = "LindenApartmentsA2" }, -- flat A2's front door
	{ kind = "front", home = "WillowCrescent1" }, -- the detached house's front door
}

local player = Players.LocalPlayer

-- The gate: Grind Line Test only (so never an unpublished copy, place 0, nor the live game), a game
-- owned by a user (not a group), and only that user. The same in Studio as anywhere.
function HomeTestEntry.allowed(placeId: number, creatorType: Enum.CreatorType, creatorId: number, userId: number): boolean
	return placeId == TEST_PLACE and creatorType == Enum.CreatorType.User and creatorId > 0 and userId == creatorId
end

-- The gate once the game knows its place and creator: `read` gives what allowed takes, read afresh
-- each time; while the place or the creator is still 0 it asks again every GATE_RETRY seconds
-- (`pause` waits), up to GATE_WAIT. Returns allowed's answer and the last values read. (A separate
-- function so QA can run it with a `read` that starts at 0.)
function HomeTestEntry.resolve(
	read: () -> (number, Enum.CreatorType, number, number),
	pause: (number) -> ()
): (boolean, number, Enum.CreatorType, number, number)
	local placeId, creatorType, creatorId, userId = read()
	local waited = 0
	while (placeId == 0 or creatorId == 0) and waited < GATE_WAIT do
		pause(GATE_RETRY)
		waited += GATE_RETRY
		placeId, creatorType, creatorId, userId = read()
	end
	return HomeTestEntry.allowed(placeId, creatorType, creatorId, userId),
		placeId,
		creatorType,
		creatorId,
		userId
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
type Found = (root: Instance) -> (BasePart?, Vector3, (() -> { Change })?)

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
}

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
	elseif not open and t.saved then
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
	local anchor, offset, changes = FIND[t.kind](root)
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
	prompt.Triggered:Connect(function()
		if t.prompt ~= prompt then
			return
		end
		setOpen(t, t.saved == nil)
		prompt.ActionText = if t.saved then "Close" else "Open"
	end)
end

-- still in place: its prompt and the part it hangs on haven't streamed out
local function alive(t: Target): boolean
	local anchor, prompt = t.anchor, t.prompt
	return anchor ~= nil and prompt ~= nil and anchor:IsDescendantOf(Workspace) and prompt:IsDescendantOf(anchor)
end

function HomeTestEntry.Start()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	local on, placeId, creatorType, creatorId, userId = HomeTestEntry.resolve(function()
		return game.PlaceId, game.CreatorType, game.CreatorId, player.UserId
	end, function(seconds)
		task.wait(seconds)
	end)
	if placeId == TEST_PLACE then
		-- true/false only: never an id or a name
		print(
			string.format(
				"[HomeTestEntry] %s (user-owned game %s, creator known %s, you are the creator %s)",
				if on then "on" else "off",
				tostring(creatorType == Enum.CreatorType.User),
				tostring(creatorId > 0),
				tostring(creatorId > 0 and userId == creatorId)
			)
		)
	end
	if not on then
		return
	end
	-- the prompts, kept in place while the doors stream in and out
	while true do
		for _, t in TARGETS do
			if not alive(t) then
				-- streamed out (or not set up yet): what's left of an open door goes back first
				setOpen(t, false)
				t.anchor, t.prompt, t.changes = nil, nil, nil
				setUp(t)
			end
		end
		task.wait(RESCAN)
	end
end

return HomeTestEntry
