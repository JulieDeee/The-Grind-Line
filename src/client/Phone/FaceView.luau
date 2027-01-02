--!strict
-- (Level 18, off; Department 12) An employee's round picture on the business pages: the head of one of the townspeople
-- (Config/Pedestrians, ReplicatedStorage.Pedestrians), drawn live from the figure that walks about in town. There's no
-- picture of them to upload, and theirs is always the face the player meets.
--
--   FaceView.put(holder, look)     on a kit's avatar: their initials stay under it, and show if the figure isn't there
--
-- It stands still, so the phone draws it once. The sums are plain, so Lune tests them.

local FaceView = {}

type Vec = { number } -- x, y, z

FaceView.FOV = 20 -- narrow, as a portrait is taken: a near nose isn't bigger than the ears
FaceView.ROOM = 1.5 -- the picture's height over the head's: some hair above, the shoulders below
FaceView.DOWN = 0.1 -- how far under the head's middle it looks (of the head's height)
FaceView.TURN = 14 -- degrees from straight on
-- what's in the picture of a standard body; whatever else they wear comes along
local LIMBS = {
	"LeftLowerArm",
	"LeftHand",
	"RightLowerArm",
	"RightHand",
	"LowerTorso",
	"LeftUpperLeg",
	"LeftLowerLeg",
	"LeftFoot",
	"RightUpperLeg",
	"RightLowerLeg",
	"RightFoot",
}

-- How far from the head's middle the camera stands for a head this tall.
function FaceView.distance(tall: number): number
	return tall * FaceView.ROOM / 2 / math.tan(math.rad(FaceView.FOV / 2))
end

-- Where the camera is and what it looks at, for a head at `at` that looks along `front` (level, one long).
function FaceView.camera(at: Vec, front: Vec, tall: number): (Vec, Vec)
	local turn = math.rad(FaceView.TURN)
	local x = front[1] * math.cos(turn) - front[3] * math.sin(turn)
	local z = front[1] * math.sin(turn) + front[3] * math.cos(turn)
	local far = FaceView.distance(tall)
	local middle = { at[1], at[2] - tall * FaceView.DOWN, at[3] }
	return { middle[1] + x * far, middle[2], middle[3] + z * far }, middle
end

function FaceView.put(holder: any, look: string)
	holder:SetAttribute("Look", look)
	if not script then
		return -- (off Studio there are no figures)
	end
	local library = game:GetService("ReplicatedStorage"):FindFirstChild("Pedestrians")
	local template = library and library:FindFirstChild(look)
	local head = template and template:FindFirstChild("Head")
	if not (template and template:IsA("Model") and head and head:IsA("BasePart")) then
		return
	end
	local figure = template:Clone()
	for _, name in LIMBS do
		local limb = figure:FindFirstChild(name)
		if limb then
			limb:Destroy()
		end
	end
	local front = head.CFrame.LookVector
	local eye, middle = FaceView.camera(
		{ head.Position.X, head.Position.Y, head.Position.Z },
		{ front.X, front.Y, front.Z },
		head.Size.Y
	)
	local view = Instance.new("ViewportFrame")
	view.Name = "Face"
	view.Size = UDim2.fromScale(1, 1)
	view.BackgroundColor3 = holder.BackgroundColor3
	view.BorderSizePixel = 0
	view.Ambient = Color3.fromRGB(165, 168, 175)
	view.LightColor = Color3.fromRGB(255, 252, 245)
	view.LightDirection = Vector3.new(middle[1] - eye[1], -FaceView.distance(head.Size.Y), middle[3] - eye[3])
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = view
	figure.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = FaceView.FOV
	camera.CFrame = CFrame.lookAt(Vector3.new(unpack(eye)), Vector3.new(unpack(middle)))
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = holder
end

return FaceView
