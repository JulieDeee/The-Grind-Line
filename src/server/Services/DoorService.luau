--!strict
-- Doors that open. Any Model tagged "Door" with a "Hinge" part (anchored; the rest of the door
-- is welded to it) gets an Open/Close prompt. The door swings OpenAngle degrees (attribute,
-- default 95) around the hinge's Y axis, and closes again by itself after AUTO_CLOSE seconds.
-- Built by the house kit (ServerStorage.GrindLineKit, Pieces.door).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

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

local function setup(door: Instance)
	if not door:IsA("Model") then
		return
	end
	local hinge = door:FindFirstChild("Hinge")
	local slab = door:FindFirstChild("Slab")
	if not (hinge and hinge:IsA("BasePart") and slab and slab:IsA("BasePart")) then
		warn(`[DoorService] {door:GetFullName()} needs a Hinge part and a Slab part`)
		return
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

	local attachment = Instance.new("Attachment")
	attachment.Name = "PromptAttachment"
	attachment.Parent = slab
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Open"
	prompt.ObjectText = "Door"
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = attachment

	local solid = slab.CanCollide
	local reach = math.max(slab.Size.X, slab.Size.Z)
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
			slab.CanCollide = solid
		end
		TweenService:Create(hinge, SWING, { CFrame = if open then opened else closed }):Play()
		if open then
			local mine = generation
			local function closeLater(delay: number)
				task.delay(delay, function()
					if isOpen and generation == mine then
						-- not while someone is still walking through, or stands where it swings
						local left = heldUntil - os.clock()
						if left > 0 then
							closeLater(left)
						elseif inTheWay(closed.Position, reach) then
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
	held[door] = function(seconds: number, quiet: boolean?)
		heldUntil = math.max(heldUntil, os.clock() + seconds)
		if quiet then
			prompt.Enabled = false
			slab.CanCollide = false
		end
		if not isOpen then
			-- opened for someone passing: it closes soon after they're through
			swing(true, seconds)
		end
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
	for _, door in CollectionService:GetTagged("Door") do
		setup(door)
	end
	CollectionService:GetInstanceAddedSignal("Door"):Connect(setup)
end

return DoorService
