--!strict
-- Doors that open. Any Model tagged "Door" with a "Hinge" part (anchored; the rest of the door
-- is welded to it) gets an Open/Close prompt. The door swings OpenAngle degrees (attribute,
-- default 95) around the hinge's Y axis, and closes again by itself after AUTO_CLOSE seconds.
-- Built by the house kit (ServerStorage.GrindLineKit, Pieces.door).

local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

local DoorService = {}

local SWING = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local AUTO_CLOSE = 12 -- seconds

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

	local isOpen = false
	local generation = 0
	local function swing(open: boolean)
		isOpen = open
		generation += 1
		prompt.ActionText = if open then "Close" else "Open"
		TweenService:Create(hinge, SWING, { CFrame = if open then opened else closed }):Play()
		if open then
			local mine = generation
			task.delay(AUTO_CLOSE, function()
				if isOpen and generation == mine then
					swing(false)
				end
			end)
		end
	end
	prompt.Triggered:Connect(function()
		swing(not isOpen)
	end)
end

function DoorService.Start()
	for _, door in CollectionService:GetTagged("Door") do
		setup(door)
	end
	CollectionService:GetInstanceAddedSignal("Door"):Connect(setup)
end

return DoorService
