--!nocheck
-- (Level 15, rowing; agreed with Transportation & Logistics, 2026-12-28; not in Studio yet) World's part of rowing at Commons Lake (docs/world/LAKE_ROWING.md): the nine
-- buoys, the "Rowing" sign at the deck, the Row button's place at the deck's far end and the boat's start, from
-- LakeRowingPlan. Its own model, Workspace.Westbridge.Commons.Rowing, so the lake's own section
-- (Commons.build("Lake")) never takes it away, and nothing already at the lake moves, the deck's railing included.
-- Grind Line Test ONLY; see README.md to run.
--   LakeRowing.build()   -- replaces Workspace.Westbridge.Commons.Rowing; returns the model and its part count
-- Gameplay finds the buoys by their Buoy attribute (1 to 9, the ninth the middle one), its button's place by the
-- RowPoint part and the boat's start by the BoatStart part (both invisible, never colliding).

local WB = require(script.Parent.WB)
local Build = require(script.Parent.Build)
local RWP = require(script.Parent.LakeRowingPlan)

local LakeRowing = {}
local V, rgb, L = WB.V, WB.rgb, WB.Look
local GREEN = rgb(30, 56, 44) -- the Commons' sign boards (Maplewood's civic green)
local CREAM = rgb(244, 236, 214)
local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)

local function c3(t)
	return rgb(t[1], t[2], t[3])
end

-- An invisible marker part: never seen, never colliding, never in a ray's or a touch's way.
local function marker(parent, name, size, cf)
	local p = Build.part(parent, name, size, cf, { transparency = 1, collide = false, shadow = false })
	p.CanQuery = false
	p.CanTouch = false
	return p
end

-- One buoy at (x, z) on the water: the body, its domed top, a dark collar at the waterline and the reflective band.
local function buoy(parent, k, b)
	local B, y = RWP.BUOY, RWP.WATER_Y
	local m = WB.model(parent, "Buoy" .. k, { Buoy = k, Middle = b.middle or nil })
	m.WorldPivot = CFrame.new(b.x, y, b.z)
	local r = B.d / 2
	local at = V(b.x, 0, b.z)
	local body = { color = c3(if b.middle then B.middleColor else B.color), finish = Build.Finish.Paint, reflectance = 0.05, collide = false, shadow = false }
	WB.disc(m, "Body", at, r, y - B.under, y + B.body, body)
	Build.part(m, "Top", V(B.d, B.d, B.d), CFrame.new(b.x, y + B.body, b.z), {
		color = body.color,
		finish = body.finish,
		reflectance = 0.05,
		collide = false,
		shadow = false,
		shape = Enum.PartType.Ball,
	})
	WB.disc(m, "Collar", at, r + 0.05, y - 0.1, y + 0.12, { color = c3(B.collar), finish = Build.Finish.Paint, collide = false, shadow = false })
	WB.disc(m, "Band", at, r + 0.025, y + B.band.y, y + B.band.y + B.band.h, { color = c3(B.band.color), finish = { material = Enum.Material.Neon }, collide = false, shadow = false })
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanQuery = false
			p.CanTouch = false
		end
	end
	return m
end

-- The sign: a timber post on the deck, the board on top, "Rowing" on both faces.
local function sign(parent)
	local S, top = RWP.SIGN, RWP.DECK.top
	local m = WB.model(parent, "Sign")
	local h = S.post / 2
	WB.rect(m, "Post", S.x - h, S.z - h, S.x + h, S.z + h, top, S.y0, L.timber)
	local board = WB.rect(m, "Board", S.x - S.w / 2, S.z - S.thick / 2, S.x + S.w / 2, S.z + S.thick / 2, S.y0, S.y0 + S.h, { color = GREEN })
	WB.rect(m, "Cap", S.x - S.w / 2 - 0.05, S.z - S.thick / 2 - 0.04, S.x + S.w / 2 + 0.05, S.z + S.thick / 2 + 0.04, S.y0 + S.h, S.y0 + S.h + 0.1, L.timber)
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		WB.signText(board, face, S.text, SERIF, CREAM, 48)
	end
	return m
end

function LakeRowing.build()
	assert(game.PlaceId == 120349618372230, "Westbridge builders: Grind Line Test only")
	local commons = workspace:FindFirstChild("Westbridge") and workspace.Westbridge:FindFirstChild("Commons")
	assert(commons and commons:FindFirstChild("Lake"), "LakeRowing: Commons Lake isn't built")
	local old = commons:FindFirstChild("Rowing")
	if old then
		old:Destroy()
	end
	local m = WB.model(nil, "Rowing", { Activity = "Rowing" })
	local bs = WB.model(m, "Buoys")
	for k, b in RWP.BUOYS do
		buoy(bs, k, b)
	end
	sign(m)
	local R = RWP.ROW
	marker(m, "RowPoint", V(1, 1, 1), CFrame.new(R.x, R.y, R.z))
	local S = RWP.START
	local h = math.rad(S.heading)
	local at = V(S.x, RWP.WATER_Y, S.z)
	-- the boat's footprint (12.5 long, 4.4 wide), its front the way it heads
	marker(m, "BoatStart", V(4.4, 0.2, 12.5), CFrame.lookAt(at, at + V(math.sin(h), 0, -math.cos(h))))
	m.Parent = commons
	return m, WB.finish(m)
end

LakeRowing.PLAN = RWP
return LakeRowing
