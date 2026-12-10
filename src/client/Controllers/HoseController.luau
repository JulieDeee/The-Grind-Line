--!strict
-- The pressure washer's hose, from the machine to the spray gun, on every screen. JobService sets
-- the machine down ("PressureWasherMachine", with its player's UserId in "Owner") and
-- EquipmentService puts the gun in that player's hands (the "JobEquipment" model, Tool
-- "PressureWasher"). The hose is three curved Beams with a black rubber texture (Config/Props
-- Images.Hose): it drops from the machine's outlet to the ground, lies along the ground with a
-- little slack, and rises behind the player to the gun's grip, hanging down from it. Redrawn every
-- frame, so it follows the player and the gun's sweep; gone when the machine is taken away.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Images = require(ReplicatedStorage.Shared.Config.Props).Images

local HoseController = {}

local MACHINE = "PressureWasherMachine"
local WIDTH = 0.2
local RADIUS = WIDTH / 2
local SLACK = math.rad(14) -- how far the hose on the ground bows to one side

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

-- The ground's height under (x, z), with the hose lying on it.
local function groundAt(p: Vector3, fallback: number): number
	local hit = Workspace:Raycast(Vector3.new(p.X, p.Y + 1, p.Z), Vector3.new(0, -12, 0), rayParams)
	return if hit then hit.Position.Y + RADIUS else fallback
end

local function flat(v: Vector3): Vector3
	local f = Vector3.new(v.X, 0, v.Z)
	return if f.Magnitude > 1e-3 then f.Unit else Vector3.new(0, 0, -1)
end

-- An attachment whose axis (the way the hose runs through it) is `axis`.
local function aim(a: Attachment, at: Vector3, axis: Vector3)
	local up = if math.abs(axis.Y) > 0.95 then Vector3.new(1, 0, 0) else Vector3.yAxis
	a.WorldCFrame = CFrame.fromMatrix(at, axis, up:Cross(axis).Unit:Cross(axis) * -1)
end

local function beam(name: string, a0: Attachment, a1: Attachment, folder: Instance): Beam
	local b = Instance.new("Beam")
	b.Name = name
	b.Attachment0 = a0
	b.Attachment1 = a1
	b.Texture = Images.Hose
	b.TextureMode = Enum.TextureMode.Wrap
	b.TextureLength = 1.5
	b.TextureSpeed = 0
	b.Width0 = WIDTH
	b.Width1 = WIDTH
	b.FaceCamera = true
	b.LightInfluence = 1
	b.LightEmission = 0
	b.Transparency = NumberSequence.new(0)
	b.Color = ColorSequence.new(Color3.new(1, 1, 1))
	b.Segments = 24
	b.Parent = folder
	return b
end

-- The gun's holder part in this player's hands, if they are holding the pressure washer.
local function gunOf(owner: Player?): BasePart?
	local character = owner and owner.Character
	local gear = character and character:FindFirstChild("JobEquipment")
	if not gear or gear:GetAttribute("Tool") ~= "PressureWasher" then
		return nil
	end
	return gear:FindFirstChild("Holder") :: BasePart?
end

local function track(machine: Model)
	local owner = Players:GetPlayerByUserId(machine:GetAttribute("Owner") :: number? or 0)
	local terrain = Workspace.Terrain
	local folder = Instance.new("Folder")
	folder.Name = "Hose"
	local points: { Attachment } = {}
	for i = 1, 4 do
		local a = Instance.new("Attachment")
		a.Name = `Hose{i}`
		a.Parent = terrain
		points[i] = a
	end
	local beams = {
		beam("Drop", points[1], points[2], folder),
		beam("Ground", points[2], points[3], folder),
		beam("Rise", points[3], points[4], folder),
	}
	beams[2].Segments = 40
	folder.Parent = Workspace

	-- The outlet: low on the side facing where the player stood, a little off center; and where the
	-- hose meets the ground beside the machine. Worked out once the machine's parts have all
	-- arrived (the model can come before its parts).
	local outlet, out, landing = Vector3.zero, Vector3.zAxis, Vector3.zero
	local function place(): boolean
		if not machine:FindFirstChildWhichIsA("BasePart", true) then
			return false
		end
		local box, size = machine:GetBoundingBox()
		outlet = (box * CFrame.new(size.X * 0.22, -size.Y * 0.18, -size.Z / 2)).Position
		out = flat(box.LookVector)
		local down = outlet + out * 1.1
		rayParams.FilterDescendantsInstances = { machine, folder }
		landing = Vector3.new(down.X, groundAt(down, box.Position.Y - size.Y / 2 + RADIUS), down.Z)
		return true
	end
	local placedAt = 0 -- frames measured so far

	local connection: RBXScriptConnection
	local function stop()
		connection:Disconnect()
		folder:Destroy()
		for _, a in points do
			a:Destroy()
		end
	end
	connection = RunService.RenderStepped:Connect(function()
		if not machine.Parent then
			stop()
			return
		end
		local holder = gunOf(owner)
		local character = owner and owner.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		-- measure again for the first second, while the machine's parts arrive
		if placedAt < 30 and place() then
			placedAt += 1
		end
		if not holder or not root or placedAt == 0 then
			for _, b in beams do
				b.Enabled = false
			end
			return
		end
		rayParams.FilterDescendantsInstances = { machine, folder, character :: Model }
		-- the bottom of the gun's handle, just under the right hand that holds it (the gun is swung
		-- about by ToolMotion, the hand stays on its grip)
		local hand = (character :: Model):FindFirstChild("RightHand") :: BasePart?
		local grip = if hand
			then hand.Position - Vector3.new(0, 0.45, 0)
			else (holder.CFrame * CFrame.new(0, -0.7, 0.35)).Position
		-- where the hose leaves the ground: beside the player on the gun's side, a little behind, so
		-- it rises in view rather than behind the legs
		local behind = (root.CFrame * CFrame.new(1.2, 0, 0.6)).Position
		local lift = Vector3.new(behind.X, groundAt(behind, landing.Y), behind.Z)
		local run = lift - landing
		local along = flat(run)
		local length = Vector3.new(run.X, 0, run.Z).Magnitude

		-- down from the outlet, curving onto the ground
		aim(points[1], outlet, out)
		-- along the ground, bowed a little to one side
		aim(points[2], landing, CFrame.fromAxisAngle(Vector3.yAxis, SLACK) * along)
		aim(points[3], lift, CFrame.fromAxisAngle(Vector3.yAxis, -SLACK) * along)
		-- up to the gun, hanging down from its grip
		aim(points[4], grip, Vector3.yAxis)

		local drop = math.max(0.4, outlet.Y - landing.Y)
		beams[1].CurveSize0 = drop * 0.6
		beams[1].CurveSize1 = drop * 0.6
		local bow = math.min(length * 0.3, 6)
		beams[2].CurveSize0 = bow
		beams[2].CurveSize1 = bow
		local rise = math.max(0.4, grip.Y - lift.Y)
		beams[3].CurveSize0 = rise * 0.5
		beams[3].CurveSize1 = rise * 0.8
		for _, b in beams do
			b.Enabled = true
		end
	end)
end

function HoseController.Start()
	if Images.Hose == "" then
		return
	end
	local function check(child: Instance)
		if child.Name == MACHINE and child:IsA("Model") then
			-- the Owner attribute may come a moment after the model
			if child:GetAttribute("Owner") == nil then
				child:GetAttributeChangedSignal("Owner"):Wait()
			end
			track(child)
		end
	end
	Workspace.ChildAdded:Connect(function(child)
		task.spawn(check, child)
	end)
	for _, child in Workspace:GetChildren() do
		task.spawn(check, child)
	end
end

return HoseController
