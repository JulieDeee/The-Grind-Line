--!strict
-- Doors that open. Any Model tagged "Door" with a "Hinge" part (anchored; the rest of the door
-- is welded to it) gets an Open/Close prompt. The door swings OpenAngle degrees (attribute,
-- default 95) around the hinge's Y axis, and closes again by itself after AUTO_CLOSE seconds.
-- Built by the house kit (ServerStorage.GrindLineKit, Pieces.door).
--
-- (2026-12-28) A double door, two such models whose free edges meet (Util/DoorPairs), is one door: one
-- prompt in its middle, and both leaves open and close together, each the way it's built to swing. With a
-- prompt on each leaf, Roblox shows one of the two and changes it as the player or the camera moves.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local DoorPairs = require(ReplicatedStorage.Shared.Util.DoorPairs)

local DoorService = {}

local SWING = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local AUTO_CLOSE = 12 -- seconds
local BESIDE = 1.5 -- studs past the door's edge that still count as in its way (half a player, and a little)

-- (QA, 2026-12-25) Is a player where the door swings? It pushed them, 3.7 studs through the doorway at
-- the truck stop's restrooms, when it closed by itself. `reach`: from the hinge to the door's edge.
local function inTheWay(hinge: Vector3, reach: number): boolean
	for _, player in Players:GetPlayers() do
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local off = root.Position - hinge
			if math.abs(off.Y) < 6 and Vector3.new(off.X, 0, off.Z).Magnitude < reach + BESIDE then
				return true
			end
		end
	end
	return false
end

-- each working door's hold-open; `quiet`: with no Open/Close prompt meanwhile
local held: { [Instance]: (seconds: number, quiet: boolean?) -> () } = {}

type Leaf = {
	door: Model,
	hinge: BasePart,
	slab: BasePart,
	closed: CFrame,
	opened: CFrame,
	reach: number, -- from the hinge to the leaf's free edge
	solid: boolean, -- whether its slab stops people when it's shut
	stands: DoorPairs.Leaf,
}

-- A door model's leaf, or nil if it isn't a working door.
local function leafOf(door: Instance): Leaf?
	if not door:IsA("Model") then
		return nil
	end
	local hinge = door:FindFirstChild("Hinge")
	local slab = door:FindFirstChild("Slab")
	if not (hinge and hinge:IsA("BasePart") and slab and slab:IsA("BasePart")) then
		warn(`[DoorService] {door:GetFullName()} needs a Hinge part and a Slab part`)
		return nil
	end
	local closed = hinge.CFrame
	local angle = door:GetAttribute("OpenAngle")
	local opened = closed * CFrame.Angles(0, math.rad(if type(angle) == "number" then angle else 95), 0)

	-- The guide's route may go through a closed door (the player opens it on the way). The modifier
	-- only counts inside each part (on the door model itself it's ignored and the door blocks it).
	for _, part in door:GetDescendants() do
		if part:IsA("BasePart") then
			local through = Instance.new("PathfindingModifier")
			through.PassThrough = true
			through.Label = "Door" -- (a dog walk's trail stays out of buildings: NavigationController)
			through.Parent = part
		end
	end

	return {
		door = door,
		hinge = hinge,
		slab = slab,
		closed = closed,
		opened = opened,
		reach = math.max(slab.Size.X, slab.Size.Z),
		solid = slab.CanCollide,
		stands = { hinge = hinge.Position, slab = slab.Position },
	}
end

-- Where the prompt sits: on the door, so it goes with it; a double door's stays in the middle.
local function promptPlace(leaves: { Leaf }): BasePart
	if #leaves == 1 then
		return leaves[1].slab
	end
	local at = Instance.new("Part")
	at.Name = "DoubleDoorPrompt"
	at.Size = Vector3.new(0.2, 0.2, 0.2)
	at.Transparency = 1
	at.Anchored = true
	at.CanCollide = false
	at.CanQuery = false
	at.CanTouch = false
	at.CastShadow = false
	at.Position = DoorPairs.middle(leaves[1].stands, leaves[2].stands)
	at.Parent = leaves[1].door.Parent
	return at
end

-- One door's prompt and swing: its one leaf, or the two of a double door.
local function setup(leaves: { Leaf })
	local attachment = Instance.new("Attachment")
	attachment.Name = "PromptAttachment"
	attachment.Parent = promptPlace(leaves)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Open"
	prompt.ObjectText = "Door"
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = attachment

	local function anyoneInTheWay(): boolean
		for _, leaf in leaves do
			if inTheWay(leaf.closed.Position, leaf.reach) then
				return true
			end
		end
		return false
	end
	local isOpen = false
	local generation = 0
	local heldUntil = 0 -- someone walking through keeps it open until then (DoorService.hold)
	local swing: (open: boolean, after: number?) -> ()
	swing = function(open: boolean, after: number?)
		isOpen = open
		generation += 1
		prompt.ActionText = if open then "Close" else "Open"
		if not open then
			prompt.Enabled = true -- (hidden while someone works in the room, keepOpen)
		end
		for _, leaf in leaves do
			if not open then
				leaf.slab.CanCollide = leaf.solid
			end
			TweenService:Create(leaf.hinge, SWING, { CFrame = if open then leaf.opened else leaf.closed })
				:Play()
		end
		if open then
			local mine = generation
			local function closeLater(delay: number)
				task.delay(delay, function()
					if isOpen and generation == mine then
						-- not while someone is still walking through, or stands where it swings
						local left = heldUntil - os.clock()
						if left > 0 then
							closeLater(left)
						elseif anyoneInTheWay() then
							closeLater(1)
						else
							swing(false)
						end
					end
				end)
			end
			closeLater(after or AUTO_CLOSE)
		end
	end
	prompt.Triggered:Connect(function()
		swing(not isOpen)
	end)
	local function hold(seconds: number, quiet: boolean?)
		heldUntil = math.max(heldUntil, os.clock() + seconds)
		if quiet then
			prompt.Enabled = false
			for _, leaf in leaves do
				leaf.slab.CanCollide = false
			end
		end
		if not isOpen then
			-- opened for someone passing: it closes soon after they're through
			swing(true, seconds)
		end
	end
	for _, leaf in leaves do
		held[leaf.door] = hold
	end
end

-- The working doors among these, each double door's two leaves together.
local function setupAll(doors: { Instance })
	local leaves: { Leaf }, stands: { DoorPairs.Leaf } = {}, {}
	for _, door in doors do
		local leaf = if held[door] then nil else leafOf(door)
		if leaf then
			table.insert(leaves, leaf)
			table.insert(stands, leaf.stands)
		end
	end
	for _, group in DoorPairs.groups(stands) do
		local of = {}
		for _, i in group do
			table.insert(of, leaves[i])
		end
		setup(of)
	end
end

-- Doors that come later: those that come together are looked at together, so a pair is still a pair.
local later: { Instance } = {}
local function addLater(door: Instance)
	table.insert(later, door)
	if #later == 1 then
		task.defer(function()
			local doors = later
			later = {}
			setupAll(doors)
		end)
	end
end

-- Opens a door (a "Door" model) for someone walking through it, and keeps it open for `seconds`
-- more (Milestone 4D: residents and pedestrians, DoorwayService). A door a player opened stays on
-- its own timer, but doesn't close on anyone. Returns false if it isn't a working door.
function DoorService.hold(door: Instance, seconds: number): boolean
	local f = held[door]
	if f then
		f(seconds)
	end
	return f ~= nil
end

-- (2026-12-25) The same for the doors of a room someone's working in (JobService: the truck stop's
-- restrooms), asked again and again until they've left. No prompt shows meanwhile: in a small room it
-- would sit in front of the work. And nobody's stopped by the open door: the truck stop's swing out
-- into the store, right across the way from one restroom to the other.
function DoorService.keepOpen(door: Instance, seconds: number): boolean
	local f = held[door]
	if f then
		f(seconds, true)
	end
	return f ~= nil
end

function DoorService.Start()
	setupAll(CollectionService:GetTagged("Door"))
	CollectionService:GetInstanceAddedSignal("Door"):Connect(addLater)
end

return DoorService
