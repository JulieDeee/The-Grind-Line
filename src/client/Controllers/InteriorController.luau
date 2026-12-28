--!strict
-- InteriorController (Interior Design; the swappable-interior standard, section 1): the code that
-- draws a home's interior on the screens that may see it.
--
-- Its first job (approved by Julie 2026-12-21, the standard's section 2, "Until the interior is
-- built"): the screen of a player standing inside a home raises that home's blinds and switches on
-- its room lights. It's that screen only: nothing goes to the server or the save, everyone else
-- still sees the blinds drawn and the rooms unlit, and everything goes back as it was when the
-- player leaves.
--
-- It finds everything by the standard's names and tags (section 1, "In the shell"), so it works on
-- every plan, today's and the re-planned ones:
--   * which home: the character's root over one of a `Home`'s `HomeFloor` parts (its Floors
--     model), within the floor's footprint and from 1.5 below the floor's top to 10 above it;
--   * blinds: each `HomeBlind` cloth is hidden; each `BlindBottomBar.<Room>.Window<n>` (tag
--     `HomeBlindRail`) moves up until it meets its `BlindHeadRail` (the cassette), which stays;
--   * lights: each `HomeLight` fitting's lights are switched on and its diffuser glows (Neon).
-- Parts that stream in while the player is inside are treated the same way.
--
-- Who gets inside is decided by the doors: today only the game's owner and listed testers can open
-- one (HomeTestEntry), later the owner and their guests. When the interior is built, the same
-- controller hides the shell's blinds and lights its own fittings on the screens that draw it.
--
-- Julie's walk-through of condo A2 (2026-12-27; temporary, removed before launch with Residential's
-- HomeTestInside, which calls these two): `showTest` draws a whole inside on this screen only, in a
-- look with its furniture and decorations, and `endTest` puts the shell back. While a test look is
-- up, the shell's blinds and light fittings stay hidden and the drawing's own lights stay on, even
-- when the player steps out onto the balcony or into the hall, until `endTest`. Nothing is saved.

local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HomePlans = require(ReplicatedStorage.Shared.Config.HomePlans)
local InteriorLayout = require(ReplicatedStorage.Shared.Util.InteriorLayout)
local InteriorDraw = require(script.Parent.InteriorDraw)

local InteriorController = {}

local CHECK = 0.25 -- seconds between checks of where the player is
local BELOW, ABOVE = 1.5, 10 -- studs: the root's height over a floor's top that counts as on it
local INSET, OUTSET = 0.5, 1.0 -- studs: in by this to enter a home, out by this to leave it
local GLOW = Enum.Material.Neon

type Saved = {
	transparency: number?,
	cframe: CFrame?,
	material: Enum.Material?,
	lights: { [Light]: boolean }?,
}

local player = Players.LocalPlayer
local current: Model? = nil -- the home the player is inside, on this screen
local saved: { [BasePart]: Saved } = {}
local connections: { RBXScriptConnection } = {}

-- The Home a part belongs to: its nearest ancestor tagged Home.
local function homeOf(inst: Instance): Model?
	local p = inst.Parent
	while p do
		if p:IsA("Model") and p:HasTag("Home") then
			return p
		end
		p = p.Parent
	end
	return nil
end

-- Half a part's height along the world's up, whatever its rotation.
local function halfHeight(p: BasePart): number
	local cf, s = p.CFrame, p.Size
	return (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
end

-- Whether a world point is over a floor part: within its footprint, shrunk by `margin` (a negative
-- margin grows it), and from BELOW under its top to ABOVE over it.
function InteriorController.overFloor(floorCf: CFrame, floorSize: Vector3, point: Vector3, margin: number): boolean
	local q = floorCf:PointToObjectSpace(point)
	if math.abs(q.X) > floorSize.X / 2 - margin or math.abs(q.Z) > floorSize.Z / 2 - margin then
		return false
	end
	local dy = q.Y - floorSize.Y / 2
	return dy >= -BELOW and dy <= ABOVE
end

-- How far a bottom bar moves up to sit just under its cassette (world studs; never down).
function InteriorController.barRise(barY: number, barHalf: number, headY: number, headHalf: number): number
	return math.max(0, (headY - headHalf) - (barY + barHalf))
end

-- The home the root is inside: the one it's in already while it stays within OUTSET of a floor,
-- otherwise one whose floor it's INSET inside.
local function homeAt(point: Vector3): Model?
	local found: Model? = nil
	for _, floor in CollectionService:GetTagged("HomeFloor") do
		if floor:IsA("BasePart") then
			local home = homeOf(floor)
			if home then
				local margin = if home == current then -OUTSET else INSET
				if InteriorController.overFloor(floor.CFrame, floor.Size, point, margin) then
					if home == current then
						return home
					end
					found = found or home
				end
			end
		end
	end
	return found
end

local function save(p: BasePart): Saved
	local s = saved[p]
	if not s then
		s = {}
		saved[p] = s
	end
	return s
end

local function raiseBlind(cloth: Instance)
	if cloth:IsA("BasePart") and not saved[cloth] then
		save(cloth).transparency = cloth.Transparency
		cloth.Transparency = 1
	end
end

local function raiseBar(rail: Instance)
	if not rail:IsA("BasePart") or saved[rail] then
		return
	end
	local parent = rail.Parent
	local headOf = string.match(rail.Name, "^BlindHeadRail%.(.+)$")
	if headOf and parent then
		-- the cassette stays where it is; a bar that streamed in before it is raised now
		local bar = parent:FindFirstChild("BlindBottomBar." .. headOf)
		if bar and bar:HasTag("HomeBlindRail") then
			raiseBar(bar)
		end
		return
	end
	local suffix = string.match(rail.Name, "^BlindBottomBar%.(.+)$")
	if not suffix or not parent then
		return
	end
	local head = parent:FindFirstChild("BlindHeadRail." .. suffix)
	if not head or not head:IsA("BasePart") then
		return
	end
	local rise = InteriorController.barRise(rail.Position.Y, halfHeight(rail), head.Position.Y, halfHeight(head))
	save(rail).cframe = rail.CFrame
	rail.CFrame = rail.CFrame + Vector3.new(0, rise, 0)
end

local function lightUp(fitting: Instance)
	if not fitting:IsA("BasePart") or saved[fitting] then
		return
	end
	local s = save(fitting)
	s.material = fitting.Material
	local lights: { [Light]: boolean } = {}
	for _, d in fitting:GetDescendants() do
		if d:IsA("Light") then
			lights[d] = d.Enabled
			d.Enabled = true
		end
	end
	s.lights = lights
	fitting.Material = GLOW
end

local HANDLERS: { [string]: (Instance) -> () } = {
	HomeBlind = raiseBlind,
	HomeBlindRail = raiseBar,
	HomeLight = lightUp,
}

local function restore()
	for p, s in saved do
		if p.Parent then -- a part streamed out comes back as the server has it
			if s.transparency then
				p.Transparency = s.transparency
			end
			if s.cframe then
				p.CFrame = s.cframe
			end
			if s.material then
				p.Material = s.material
			end
			if s.lights then
				for l, on in s.lights do
					if l.Parent then
						l.Enabled = on
					end
				end
			end
		end
	end
	table.clear(saved)
end

local function leave()
	for _, c in connections do
		c:Disconnect()
	end
	table.clear(connections)
	restore()
	current = nil
end

local function enter(home: Model)
	leave()
	current = home
	for tag, handle in HANDLERS do
		for _, inst in CollectionService:GetTagged(tag) do
			if inst:IsDescendantOf(home) then
				handle(inst)
			end
		end
		table.insert(
			connections,
			CollectionService:GetInstanceAddedSignal(tag):Connect(function(inst)
				if current == home and inst:IsDescendantOf(home) then
					handle(inst)
				end
			end)
		)
		table.insert(
			connections,
			CollectionService:GetInstanceRemovedSignal(tag):Connect(function(inst)
				if inst:IsA("BasePart") then
					saved[inst] = nil -- streamed out: it comes back as the server has it
				end
			end)
		)
	end
end

-- The home the player's character is inside on this screen, or nil (for checks in a Play).
function InteriorController.current(): Model?
	return current
end

----------------------------------------------------------------------------------------------------
-- The test look (Julie's walk-through; temporary)
----------------------------------------------------------------------------------------------------
local LOAD_LIMIT = 15 -- seconds to wait for a look's meshes and pictures before drawing what's there
local SHELL_TAGS = { "HomeBlind", "HomeBlindRail", "HomeLight" } -- hidden while the drawing is up

type Test = {
	home: Model,
	hidden: { [BasePart]: Saved },
	connections: { RBXScriptConnection },
	token: {}, -- the latest showTest's; an older one still loading draws nothing
}
local tests: { [string]: Test } = {}

local function findHome(homeId: string): Model?
	for _, m in CollectionService:GetTagged("Home") do
		if m:IsA("Model") and (m:GetAttribute("HomeId") == homeId or m.Name == homeId) then
			return m
		end
	end
	return nil
end

-- The home's ground floor part (HomePlans' frame), waiting for it if it hasn't arrived
local function groundFloor(home: Model): BasePart?
	local t0 = os.clock()
	repeat
		for _, f in CollectionService:GetTagged("HomeFloor") do
			if f:IsA("BasePart") and f:IsDescendantOf(home) and (f:GetAttribute("Storey") or 0) == 0 then
				return f
			end
		end
		task.wait(0.2)
	until os.clock() - t0 > LOAD_LIMIT
	return nil
end

local function hideShellPart(t: Test, inst: Instance)
	if not inst:IsA("BasePart") or t.hidden[inst] or not inst:IsDescendantOf(t.home) then
		return
	end
	local lights: { [Light]: boolean } = {}
	for _, d in inst:GetDescendants() do
		if d:IsA("Light") then
			lights[d] = d.Enabled
			d.Enabled = false
		end
	end
	t.hidden[inst] = { transparency = inst.Transparency, lights = lights }
	inst.Transparency = 1
end

local function showShell(t: Test)
	for _, c in t.connections do
		c:Disconnect()
	end
	table.clear(t.connections)
	for p, s in t.hidden do
		if p.Parent then
			p.Transparency = s.transparency :: number
			for l, on in s.lights or {} do
				if l.Parent then
					l.Enabled = on
				end
			end
		end
	end
	table.clear(t.hidden)
end

-- Waits up to LOAD_LIMIT for the models' meshes and pictures to reach this screen.
local function preload(models: { Instance })
	if #models == 0 then
		return
	end
	local done = false
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync(models)
		end)
		done = true
	end)
	local t0 = os.clock()
	while not done and os.clock() - t0 < LOAD_LIMIT do
		task.wait(0.1)
	end
end

-- Draws `homeId`'s inside on this screen in `record`'s look (nil: Keep it plain), with `pieces` in
-- their places ({ ["<room>.<place>"] = model name }, Interiors.TEST_FURNISHING's), the models from
-- `getProp`. Returns once it's on screen: the models' meshes and pictures are loaded first (up to
-- LOAD_LIMIT; a piece that never loads is left out), then the old look goes and the new one comes in
-- the same frame. Call it again for another look; `endTest` puts the shell back.
function InteriorController.showTest(homeId: string, record: any?, pieces: { [string]: string }, getProp: (string) -> Model?)
	local entry = HomePlans.HOMES[homeId]
	local plan = entry and HomePlans.PLANS[entry.plan]
	assert(entry and plan, "no plan for " .. homeId)
	local home = findHome(homeId)
	assert(home, "no home called " .. homeId .. " on this screen")
	local t = tests[homeId]
	if not t then
		if current == home then
			leave() -- the shell as it was, before the test hides it
		end
		t = { home = home, hidden = {}, connections = {}, token = {} }
		tests[homeId] = t
		for _, tag in SHELL_TAGS do
			for _, inst in CollectionService:GetTagged(tag) do
				hideShellPart(t, inst)
			end
			table.insert(t.connections, CollectionService:GetInstanceAddedSignal(tag):Connect(function(inst)
				hideShellPart(t, inst)
			end))
			table.insert(t.connections, CollectionService:GetInstanceRemovedSignal(tag):Connect(function(inst)
				if inst:IsA("BasePart") then
					t.hidden[inst] = nil -- streamed out: it comes back as the server has it
				end
			end))
		end
	end
	local token = {}
	t.token = token
	-- every model this look draws, loaded before anything changes on screen
	local names: { [string]: boolean } = {}
	for _, s in InteriorLayout.build(plan, record, entry.mirrored) do
		if s.prop then names[s.prop] = true end
		if s.fallback then names[s.fallback] = true end
	end
	for _, name in pieces do
		names[name] = true
	end
	local models: { Instance } = {}
	for name in names do
		local m = getProp(name)
		if m then table.insert(models, m) end
	end
	preload(models)
	local floor = groundFloor(home)
	if tests[homeId] ~= t or t.token ~= token then
		return -- ended, or another look asked for, while this one loaded
	end
	assert(floor, "no floor part for " .. homeId)
	local folder = InteriorDraw.draw(homeId, player.UserId, floor, plan, record, entry.mirrored, getProp, pieces)
	for _, d in folder:GetDescendants() do
		if d:IsA("Light") then
			d.Enabled = true
		elseif d:IsA("BasePart") and d:GetAttribute("Glows") then
			d.Material = GLOW
		end
	end
end

-- Takes the test look off this screen and puts the shell's blinds and fittings back as the server has
-- them. If the player is still inside, the usual blinds up and lights on follow within CHECK.
function InteriorController.endTest(homeId: string)
	local t = tests[homeId]
	tests[homeId] = nil
	InteriorDraw.clear(homeId)
	if t then
		showShell(t)
	end
end

function InteriorController.Start()
	while true do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local home = if root and root:IsA("BasePart") then homeAt(root.Position) else nil
		if home then
			local id = (home:GetAttribute("HomeId") :: string?) or home.Name
			if tests[id] then
				home = nil -- a test look keeps the shell hidden itself, until endTest
			end
		end
		if home ~= current then
			if home then
				enter(home)
			else
				leave()
			end
		end
		task.wait(CHECK)
	end
end

return InteriorController
