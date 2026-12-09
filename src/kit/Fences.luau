--!strict
-- Picket fences along the front of some Maplewood lots (MaplewoodLots.Fences): the fence painting
-- job's sites. Each runs along the sidewalk from the lot's west edge to the front walk, and from
-- the walk to the driveway (the walk and the drive stay open). Pickets with pointed tops face the
-- street; the rails and posts are behind them. Built weathered (grey, unpainted wood); the job
-- paints it white picket by picket, on every screen (WorkController), and the server keeps it
-- painted until the next fence job there.
--
-- Each fence is a Model "PicketFence" in the lot (Workspace.Maplewood.<lot>) with the lot's
-- Address. Its "Picket" and "Post" models are what gets painted; each run has an invisible
-- "Line" part along it (where the job is, for arriving and the guide's pin).
--
-- Adds to the lots as they are (the houses and the trees placed in Studio stay). Rebuild in Studio
-- (Edit mode), then save the place:
--   local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Fences).build(); kit:Destroy()

local Workspace = game:GetService("Workspace")

local Build = require(script.Parent.Build)
local MaplewoodLots = require(script.Parent.MaplewoodLots)

local Fences = {}

local V = Vector3.new
local F = Build.Finish

-- Lot-local (as in Maplewood.luau): x across from the lot's west edge, z back from the sidewalk.
local FENCE_Z = 0.55 -- the pickets' street face
local RUNS = { { 0.6, 19.4 }, { 25.6, 47.4 } } -- west of the front walk (x 20-25), and to the drive
local HEIGHT = 3.3 -- picket tops (the points go a little higher)
local PICKET_W, PICKET_T, SPACING = 0.45, 0.12, 0.75
local POST, POST_EVERY = 0.45, 6
local Colors = require(game:GetService("ReplicatedStorage").Shared.Config.Fences)

local function wood(): Build.Props
	return { color = Colors.WEATHERED, finish = F.Wood }
end

local function picket(parent: Instance, at: CFrame, ground: number)
	local m = Build.model(parent, "Picket")
	local h = HEIGHT - ground
	Build.part(m, "Board", V(PICKET_W, h, PICKET_T), at * CFrame.new(0, ground + h / 2, 0), wood())
	-- the pointed top: a square turned on its corner, half of it showing above the board
	local s = PICKET_W / math.sqrt(2)
	Build.part(
		m,
		"Tip",
		V(s, s, PICKET_T),
		at * CFrame.new(0, HEIGHT, 0) * CFrame.Angles(0, 0, math.rad(45)),
		wood()
	)
end

local function post(parent: Instance, at: CFrame): Model
	local m = Build.model(parent, "Post")
	Build.part(m, "Shaft", V(POST, HEIGHT + 0.3, POST), at * CFrame.new(0, (HEIGHT + 0.3) / 2, 0), wood())
	Build.part(m, "Cap", V(POST + 0.15, 0.12, POST + 0.15), at * CFrame.new(0, HEIGHT + 0.36, 0), wood())
	return m
end

-- One straight run from lot x x0 to x1 (`at(x, z)` is the lot frame).
local function run(parent: Instance, at: (number, number) -> CFrame, x0: number, x1: number)
	local m = Build.model(parent, "Run")
	local postZ = FENCE_Z + PICKET_T + POST / 2 -- the posts and rails stand behind the pickets
	local bays = math.max(1, math.ceil((x1 - x0) / POST_EVERY))
	local bay = (x1 - x0) / bays
	for i = 0, bays do
		local p = post(m, at(x0 + i * bay, postZ))
		-- the two rails to the next post belong to this post: they are painted with it
		if i < bays then
			for _, y in { 0.7, HEIGHT - 0.8 } do
				local mid = at(x0 + (i + 0.5) * bay, postZ) * CFrame.new(0, y, 0)
				Build.part(p, "Rail", V(bay - POST, 0.3, 0.2), mid, wood())
			end
		end
	end
	-- pickets between the posts
	for i = 0, bays - 1 do
		local a, b = x0 + i * bay + POST / 2 + 0.2, x0 + (i + 1) * bay - POST / 2 - 0.2
		local n = math.max(1, math.floor((b - a) / SPACING) + 1)
		local step = if n > 1 then (b - a) / (n - 1) else 0
		for k = 0, n - 1 do
			picket(m, at(a + k * step, FENCE_Z + PICKET_T / 2), 0.08)
		end
	end
	-- where the job is (for arriving, and the pin), just in front on the sidewalk side
	local line = Build.part(m, "Line", V(x1 - x0, 0.2, 1), at((x0 + x1) / 2, FENCE_Z - 0.5), {
		transparency = 1,
		collide = false,
		shadow = false,
	})
	line.CanQuery = false
	line.CanTouch = false
end

function Fences.build()
	local maplewood = Workspace:WaitForChild("Maplewood")
	local houses = Workspace:WaitForChild("Map"):WaitForChild("Houses")
	for _, lot in houses:GetDescendants() do
		local lotId = lot:GetAttribute("LotId")
		if not (lot:IsA("Model") and type(lotId) == "string" and table.find(MaplewoodLots.Fences, lotId)) then
			continue
		end
		local built = maplewood:FindFirstChild(lotId)
		if not built then
			continue
		end
		local old = built:FindFirstChild("PicketFence")
		if old then
			old:Destroy()
		end
		local lawn = lot:FindFirstChild("Lawn") :: BasePart
		local x0 = lawn.Position.X - lawn.Size.X / 2 - 2
		local z0 = lawn.Position.Z - lawn.Size.Z / 2 - 1
		local function at(lx: number, lz: number): CFrame
			return CFrame.new(x0 + lx, 0, z0 + lz)
		end
		local fence = Build.model(built, "PicketFence", { Address = lot:GetAttribute("Address") })
		for _, r in RUNS do
			run(fence, at, r[1], r[2])
		end
	end
end

return Fences
