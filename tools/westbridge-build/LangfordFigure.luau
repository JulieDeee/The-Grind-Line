--!nocheck
-- (Level 15; Julie's yes of 2026-12-29: "pose a i think", and "Yes, upload them" to his seven maps) Mr. Langford,
-- Fernway Property Care's property manager, sitting still at his desk in office B's upstairs office 2
-- (docs/world/characters/LANGFORD.md). A still figure, as Julie chose: no animation and no script.
-- - Cloned from his seated draft in ServerStorage.ResidentDrafts, which stays as it is.
-- - His seven recoloured maps go on, and his hands are lowered onto the desk: touching it, not sunk in.
-- - Every part is anchored and there is no Humanoid; his joints stay as drafted, as they join his skin across the
--   parts. Nothing collides, can be touched or is in a ray's way, so he never blocks the desk's button, the visitors
--   or the camera. He casts shadows as his chair does.
-- - His own model, Workspace.Westbridge.Business.OfficePark.LangfordFigure, so the office's own sections never
--   take him away. If his chair has moved since his pose was made, he moves with it.
-- Grind Line Test ONLY; see README.md to run.
--   LangfordFigure.build()       -- replaces the model; returns it and its part count
--   LangfordFigure.build(hands)  -- the same with other hand angles ({ Left = { elbow, wrist }, Right = ... }), to try them
--   LangfordFigure.measure()     -- read only: his hands' and forearms' gaps to what lies under them, from their meshes

local AssetService = game:GetService("AssetService")
local ServerStorage = game:GetService("ServerStorage")
local WB = require(script.Parent.WB)

local LangfordFigure = {}

LangfordFigure.DRAFT = "Langford try 2c seated (still pose)"
LangfordFigure.NAME = "LangfordFigure"

-- His seven recoloured maps (uploaded 2026-12-29, all Approved), by part. The hands, legs and feet keep the draft's.
LangfordFigure.MAPS = {
	Head = 139254514647054,
	UpperTorso = 98605301598413,
	LowerTorso = 102091188764491,
	RightUpperArm = 107187981647692,
	LeftUpperArm = 134554198028260,
	LeftLowerArm = 71890531295037,
	RightLowerArm = 106299916965064,
}

-- His chair, in the office park, and its pivot when his pose was made (read in Studio's Edit, 2026-12-29: unturned,
-- the seat's foot on the floor at 13.2). If the chair stands more than a hundredth of a stud or a tenth of a degree
-- elsewhere now, he moves with it.
local CHAIR = { "FurnitureB", "Upper", "Office2", "CateringConferenceChair" }
local CHAIR_AT = CFrame.new(521.75, 13.199977, -811.200012)

-- His hands onto the desk (Executive Development, 2026-12-29): each forearm turned down about its elbow, then each
-- hand about its wrist, in degrees; a positive angle lowers it. Measured with measure() in Studio (World, 2026-12-29):
-- as drafted, the forearms lay 0.019 and 0.013 above the desk's edge, the left hand 0.026 above the mouse pad and the
-- right 0.060 above the desk. These bring each to within 0.005: the left hand rests on the mouse pad, the right
-- hand's fingers on the desk.
local HANDS = {
	Left = { elbow = 1.26, wrist = 0 },
	Right = { elbow = 0.67, wrist = 6.04 },
}
LangfordFigure.HANDS = HANDS

local function officePark()
	local wb = workspace:FindFirstChild("Westbridge")
	local business = wb and wb:FindFirstChild("Business")
	return business and business:FindFirstChild("OfficePark")
end

local function chairIn(op)
	local x = op
	for _, name in CHAIR do
		x = x and x:FindFirstChild(name)
	end
	return x
end

local function partOf(m, name)
	local p = m:FindFirstChild(name, true)
	return p and p:IsA("BasePart") and p or nil
end

local function jointsOf(m)
	local t = {}
	for _, j in m:GetDescendants() do
		if j:IsA("AnimationConstraint") then
			t[j.Name] = j
		end
	end
	return t
end

-- the axis about which a positive angle turns a limb pointing along dir downward
local function downAxis(dir)
	local a = Vector3.yAxis:Cross(dir)
	return if a.Magnitude > 1e-4 then a.Unit else Vector3.xAxis
end

local function turn(parts, about, axis, degrees)
	if degrees == 0 then
		return
	end
	local r = CFrame.new(about) * CFrame.fromAxisAngle(axis, math.rad(degrees)) * CFrame.new(-about)
	for _, p in parts do
		p.CFrame = r * p.CFrame
	end
end

-- Each forearm (with its hand) about its elbow, then each hand about its wrist. The draft's animation joints are off
-- and every part is anchored, so each part is placed by hand, as the pose was made.
local function lowerHands(m, hands)
	local joints = jointsOf(m)
	for _, side in { "Left", "Right" } do
		local h = hands[side] or {}
		local forearm, hand = partOf(m, side .. "LowerArm"), partOf(m, side .. "Hand")
		local elbow, wrist = joints[side .. "Elbow"], joints[side .. "Wrist"]
		assert(forearm and hand and elbow and wrist, "LangfordFigure: the draft has no " .. side .. " forearm, hand or their joints")
		local e = elbow.Attachment1.WorldPosition
		local w = wrist.Attachment0.WorldPosition
		turn({ forearm, hand }, e, downAxis((w - e).Unit), h.elbow or 0)
		local w2 = wrist.Attachment0.WorldPosition
		turn({ hand }, w2, downAxis((hand.Position - w2).Unit), h.wrist or 0)
	end
end

local function castsShadow(model)
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 and p.CastShadow then
			return true
		end
	end
	return false
end

function LangfordFigure.build(hands)
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local op = officePark()
	assert(op, "LangfordFigure: the office park isn't built")
	local chair = chairIn(op)
	assert(chair, "LangfordFigure: his chair isn't in office B's office 2")
	local drafts = ServerStorage:FindFirstChild("ResidentDrafts")
	local source = drafts and drafts:FindFirstChild(LangfordFigure.DRAFT)
	assert(source, "LangfordFigure: ServerStorage.ResidentDrafts has no " .. LangfordFigure.DRAFT)
	local old = op:FindFirstChild(LangfordFigure.NAME)
	if old then
		old:Destroy()
	end

	local m = source:Clone()
	m.Name = LangfordFigure.NAME
	-- still: no scripts, no animator and no Humanoid (a Humanoid turns its torso's collisions back on in the world, and
	-- a still body needs none), every part anchored. His joints stay as drafted: his body's ball sockets are what join
	-- his skin across the parts (switched off, his shoulders and collar open up, tested 2026-12-29), and with every
	-- part anchored they hold nothing.
	local out = {}
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Animator") or d:IsA("Humanoid") then
			table.insert(out, d)
		end
	end
	for _, d in out do
		d:Destroy()
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
		end
	end

	-- his seven recoloured maps
	for name, id in LangfordFigure.MAPS do
		local p = partOf(m, name)
		local look = p and p:FindFirstChildOfClass("SurfaceAppearance")
		assert(look, "LangfordFigure: no SurfaceAppearance on the draft's " .. name)
		look.ColorMapContent = Content.fromUri("rbxassetid://" .. id)
	end

	lowerHands(m, hands or HANDS)
	local moved = chair:GetPivot() * CHAIR_AT:Inverse()
	local _, turned = moved:ToAxisAngle()
	if moved.Position.Magnitude > 0.01 or math.abs(turned) > math.rad(0.1) then
		m:PivotTo(moved * m:GetPivot())
	end

	local shadow = castsShadow(chair)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide = false
			p.CanTouch = false
			p.CanQuery = false
			p.Massless = true
			p.CastShadow = shadow and p.Transparency < 1
		end
	end
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m:SetAttribute("Note", nil) -- the draft's own note, about its pictures
	m:SetAttribute("Figure", "Langford")
	m.Parent = op
	return m, WB.finish(m)
end

-- A mesh's vertices in the world, scaled to its part as Roblox draws it.
local function worldVertices(p)
	local mesh = AssetService:CreateEditableMeshAsync(Content.fromUri(p.MeshId))
	local ids = mesh:GetVertices()
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	local at = table.create(#ids)
	for i, id in ids do
		local v = mesh:GetPosition(id)
		at[i] = v
		lo, hi = lo:Min(v), hi:Max(v)
	end
	mesh:Destroy()
	local middle, size = (lo + hi) / 2, hi - lo
	local scale = p.Size / Vector3.new(math.max(size.X, 1e-6), math.max(size.Y, 1e-6), math.max(size.Z, 1e-6))
	for i, v in at do
		at[i] = p.CFrame:PointToWorldSpace((v - middle) * scale)
	end
	return at
end

-- A box's top under a point: the box's own axis nearest the vertical is its up; the point must lie within the
-- other two. Returns the top's height there, or nil.
local function topUnder(s, v)
	local cf, half = s.CFrame, s.Size / 2
	local axes = { cf.RightVector, cf.UpVector, cf.LookVector }
	local h = { half.X, half.Y, half.Z }
	local up, best = 1, 0
	for i, a in axes do
		if math.abs(a.Y) > best then
			up, best = i, math.abs(a.Y)
		end
	end
	local d = v - cf.Position
	for i, a in axes do
		if i ~= up and math.abs(d:Dot(a)) > h[i] then
			return nil
		end
	end
	return cf.Position.Y + h[up] * best
end

-- Read only. For his forearms and hands, from their visible meshes: the lowest point, and the smallest gap down to
-- each box of the office under them (the desk's top, the mouse pad, the site plan; a mesh counts by its box, so a
-- screen's stand reads higher than it is). Negative is sunk in. The three nearest for each.
function LangfordFigure.measure()
	local op = officePark()
	local m = op and op:FindFirstChild(LangfordFigure.NAME)
	assert(m, "LangfordFigure: he isn't built")
	local chair = chairIn(op)
	local near = chair:GetPivot().Position
	local under = {}
	for _, d in op:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 and not d:IsDescendantOf(m) and not d:IsDescendantOf(chair) then
			if (d.Position - near).Magnitude < 8 then
				table.insert(under, d)
			end
		end
	end
	local lines = {}
	for _, name in { "LeftLowerArm", "LeftHand", "RightLowerArm", "RightHand" } do
		local p = partOf(m, name)
		local gaps, lowest = {}, math.huge
		for _, v in worldVertices(p) do
			lowest = math.min(lowest, v.Y)
			for _, s in under do
				local top = topUnder(s, v)
				if top then
					local gap = v.Y - top
					if gap > -1.5 and gap < (gaps[s] or math.huge) then
						gaps[s] = gap
					end
				end
			end
		end
		local list = {}
		for s, gap in gaps do
			table.insert(list, { s = s, gap = gap })
		end
		table.sort(list, function(a, b)
			return a.gap < b.gap
		end)
		local words = {}
		for i = 1, math.min(3, #list) do
			table.insert(words, string.format("%+.3f %s.%s", list[i].gap, list[i].s.Parent.Name, list[i].s.Name))
		end
		table.insert(lines, string.format("%s: lowest %.3f; %s", name, lowest, if #words > 0 then table.concat(words, ", ") else "nothing under it"))
	end
	return table.concat(lines, "\n")
end

LangfordFigure.officePark = officePark
return LangfordFigure
