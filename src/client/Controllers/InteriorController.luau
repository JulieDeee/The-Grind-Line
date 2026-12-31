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
--     model), within the floor's footprint and from 1.5 below the floor's top to 10 above it. The
--     outdoor rooms the home's plan lists on that storey (uses "Outdoor": a balcony, a terrace) count
--     as part of it, as one area with the floor, so stepping out onto the balcony keeps the blinds up
--     and an owner's lights on (HOME_BUYING_PLAN.md section 3, 2026-12-31);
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
--
-- A bought home's inside (home buying, 2026-12-27): the homes HomeController.near gives (bought, within
-- 140 studs, the two nearest: the same homes its furniture is drawn in) are drawn on the owner's screen
-- in their saved look and paint (HomeController.interiorOf), with the models InteriorService sends
-- (PlayerGui.InteriorModels). The shell's blinds and fittings are hidden while one is drawn; its own
-- lights come on while the player is inside it. A look or a colour tried on the phone is `tryInterior`
-- (HomesApp's `paint`): drawn on this screen only until the phone ends it; nothing is saved. Guests
-- don't see an owner's inside yet. While homes aren't for sale, nothing of this runs.

local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HomePlans = require(ReplicatedStorage.Shared.Config.HomePlans)
local InteriorLayout = require(ReplicatedStorage.Shared.Util.InteriorLayout)
local InteriorRecord = require(ReplicatedStorage.Shared.Util.InteriorRecord)
local InteriorDraw = require(script.Parent.InteriorDraw)
local HomeController = require(script.Parent.HomeController)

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
local litHome: string? = nil -- the bought home drawn here that the player is inside: its lights on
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

-- Whether a world point is on a storey: over its floor part or over one of `extra` (rectangles in the
-- floor part's frame: x and z from its middle, +z to the front), all counted as one area, so the edge
-- where a room meets its balcony is never "out". A positive `margin` is in by that much from the whole
-- area's edge, a negative one out by that much; the height is as `overFloor` has it. With no `extra`
-- it's exactly `overFloor`.
function InteriorController.onStorey(floorCf: CFrame, floorSize: Vector3, extra: { HomePlans.Rect }, point: Vector3, margin: number): boolean
	local q = floorCf:PointToObjectSpace(point)
	local dy = q.Y - floorSize.Y / 2
	if dy < -BELOW or dy > ABOVE then
		return false
	end
	local hx, hz = floorSize.X / 2, floorSize.Z / 2
	local function on(x: number, z: number, grow: number): boolean
		if math.abs(x) <= hx + grow and math.abs(z) <= hz + grow then
			return true
		end
		for _, r in extra do
			if x >= r.x0 - grow and x <= r.x1 + grow and z >= r.z0 - grow and z <= r.z1 + grow then
				return true
			end
		end
		return false
	end
	if margin <= 0 then
		return on(q.X, q.Z, -margin)
	end
	-- in by `margin`: the square that far round the point is all on the area (its four corners are, for
	-- a floor with balconies and terraces along its edges)
	local x, z, m = q.X, q.Z, margin
	return on(x - m, z - m, 0) and on(x + m, z - m, 0) and on(x - m, z + m, 0) and on(x + m, z + m, 0)
end

-- The outdoor rooms a home's plan lists on a storey (uses "Outdoor": the condos' balcony; terraces when
-- their plans are written), in the floor part's frame, mirrored with the home. Kept once worked out.
local outdoorRects: { [string]: { HomePlans.Rect } } = {}
local function outdoors(homeId: string, storey: number): { HomePlans.Rect }
	local key = homeId .. "#" .. storey
	local list = outdoorRects[key]
	if list then
		return list
	end
	local found: { HomePlans.Rect } = {}
	local plan = HomePlans.forHome(homeId)
	for _, room in if plan then plan.rooms else {} do
		if room.storey == storey and room.uses and table.find(room.uses, "Outdoor") then
			for _, r in room.rects do
				table.insert(found, r)
			end
		end
	end
	outdoorRects[key] = found
	return found
end

-- The home the root is inside: the one it's in already (the shell's blinds up, or a bought home's
-- lights on) while it stays within OUTSET of that storey, otherwise one whose storey it's INSET inside.
local function homeAt(point: Vector3): Model?
	local found: Model? = nil
	for _, floor in CollectionService:GetTagged("HomeFloor") do
		if floor:IsA("BasePart") then
			local home = homeOf(floor)
			if home then
				local id = (home:GetAttribute("HomeId") :: string?) or home.Name
				local inIt = home == current or id == litHome
				local storey = (floor:GetAttribute("Storey") :: number?) or 0
				local margin = if inIt then -OUTSET else INSET
				if InteriorController.onStorey(floor.CFrame, floor.Size, outdoors(id, storey), point, margin) then
					if inIt then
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

-- A bought home being drawn (or loading) on this screen. `cover`: the shell it hides, once drawn.
type Owned = {
	want: string?, -- what it's drawing or has drawn (InteriorRecord.signature); nil: draw again
	token: {}, -- the latest draw's; an older one still loading draws nothing
	cover: Test?,
	lacking: { string }, -- models it was drawn without: drawn again once one of them is here
	-- each glowing diffuser's material as it was drawn, to go back to when the lights go off. An ordinary
	-- table: a weak one can lose an entry while the part is still there (Gameplay, 2026-12-27)
	unlit: { [BasePart]: Enum.Material },
}
local owned: { [string]: Owned } = {}
local tried: { [string]: InteriorRecord.Record } = {} -- the look being tried on the phone, by home
local ownersOn = false -- homes are for sale and home buying is on this copy (startOwned)

local dropOwned: (homeId: string) -> ()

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

-- Hides the shell's blinds, rails and light fittings in `home` (and any that stream in) while a drawing
-- is up there, the shell as it was first.
local function cover(home: Model): Test
	if current == home then
		leave()
	end
	local t: Test = { home = home, hidden = {}, connections = {}, token = {} }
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
	return t
end

-- Takes a bought home's drawing off this screen (or stops it loading) and puts its shell back.
dropOwned = function(homeId: string)
	local o = owned[homeId]
	if not o then
		return
	end
	owned[homeId] = nil
	if litHome == homeId then
		litHome = nil
	end
	if o.cover then
		InteriorDraw.clear(homeId)
		showShell(o.cover)
	end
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
		dropOwned(homeId) -- (a home of theirs: the test look has it until endTest)
		t = cover(home)
		tests[homeId] = t
	end
	local token = {}
	t.token = token
	-- every model this look draws, loaded before anything changes on screen
	local names: { [string]: boolean } = {}
	for _, s in InteriorLayout.build(plan, record, entry.mirrored) do
		if s.prop then names[s.prop] = true end -- (a pendant's fallback is drawn from parts: no model)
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

----------------------------------------------------------------------------------------------------
-- A bought home's inside (home buying)
----------------------------------------------------------------------------------------------------
local STORE = "InteriorModels" -- InteriorService's: the models for the homes of theirs nearby

local function store(): Instance?
	local gui = player:FindFirstChildOfClass("PlayerGui")
	return gui and gui:FindFirstChild(STORE)
end

local function fromStore(name: string): Model?
	local s = store()
	local m = s and s:FindFirstChild(name)
	return if m and m:IsA("Model") then m else nil
end

-- Switches a drawing's lights on (the player is inside) or off, and its diffusers' glow with them.
local function setLit(homeId: string, on: boolean)
	local o = owned[homeId]
	if not o then
		return
	end
	local unlit = o.unlit
	local f = workspace:FindFirstChild("Interiors")
	local folder = f and f:FindFirstChild(homeId)
	for _, d in if folder then folder:GetDescendants() else {} do
		if d:IsA("Light") then
			d.Enabled = on
		elseif d:IsA("BasePart") and d:GetAttribute("Glows") then
			if on and d.Material ~= GLOW then
				unlit[d] = d.Material
				d.Material = GLOW
			elseif not on and unlit[d] then
				d.Material = unlit[d]
			end
		end
	end
end

-- The look a bought home shows here now: the one being tried on the phone, else its saved one.
local function recordFor(homeId: string): InteriorRecord.Record?
	return tried[homeId] or InteriorRecord.copy(HomeController.interiorOf(homeId))
end

-- Draws a bought home's inside if what it should show isn't what's drawn (or loading). Returns at once:
-- the drawing waits for its models (InteriorService's store, up to LOAD_LIMIT) and their meshes first,
-- then the old look goes and the new one comes in the same frame.
local function drawOwned(homeId: string)
	local entry = HomePlans.HOMES[homeId]
	local plan = entry and HomePlans.PLANS[entry.plan]
	local home = findHome(homeId)
	if not (entry and plan and home) or tests[homeId] then
		return
	end
	local record = recordFor(homeId)
	local key = InteriorRecord.signature(record)
	local o = owned[homeId]
	if o and o.want == key then
		local arrived = false
		for _, name in o.lacking do
			arrived = arrived or fromStore(name) ~= nil
		end
		if not arrived then
			return -- drawn, or on its way
		end
	end
	if not o then
		o = { token = {}, lacking = {}, unlit = {} }
		owned[homeId] = o
	end
	local me = o :: Owned
	local token = {}
	me.want, me.token, me.lacking = key, token, {}
	task.spawn(function()
		local names: { string } = {}
		for _, s in InteriorLayout.build(plan, record, entry.mirrored) do
			for _, name in { s.prop } do -- (a pendant's fallback is drawn from parts: no model to wait for)
				if name and not table.find(names, name) then
					table.insert(names, name)
				end
			end
		end
		-- the models: until each is here, or the store is complete without it
		local t0 = os.clock()
		while os.clock() - t0 < LOAD_LIMIT do
			local s = store()
			local missing = false
			for _, name in names do
				missing = missing or fromStore(name) == nil
			end
			if not missing or (s and #s:GetChildren() >= ((s:GetAttribute("Count") :: number?) or math.huge)) then
				break
			end
			task.wait(0.2)
		end
		local models: { Instance } = {}
		local lacking: { string } = {}
		for _, name in names do
			local m = fromStore(name)
			if m then
				table.insert(models, m)
			else
				table.insert(lacking, name)
			end
		end
		preload(models)
		local floor = if owned[homeId] == me and me.token == token then groundFloor(home) else nil
		if owned[homeId] ~= me or me.token ~= token or tests[homeId] then
			return -- taken away, or another look asked for, while this one loaded
		end
		if not floor or not home:IsDescendantOf(workspace) then
			me.want = nil -- not on this screen now: drawn when it's back
			return
		end
		local c = me.cover
		if c and c.home ~= home then
			showShell(c)
			c = nil
		end
		me.cover = c or cover(home)
		me.unlit = {} -- (the old drawing's parts go with it)
		me.lacking = lacking -- (only the draw that's shown says what it's without: Department 12)
		local ok, why = pcall(InteriorDraw.draw, homeId, player.UserId, floor, plan, record, entry.mirrored, fromStore)
		if not ok then
			warn(`[InteriorController] {homeId}: {why}`)
		end
		setLit(homeId, litHome == homeId)
	end)
end

-- Draws the bought homes HomeController has near (each in the look it should show) and takes away any
-- other. Called when those homes change, when a home's look or paint is saved, when a look is tried, and
-- once a second (a model that arrived late, a home streamed back in).
local function refreshOwned()
	if not ownersOn then
		return
	end
	local near: { string } = HomeController.near()
	local keep: { [string]: boolean } = {}
	for _, id in near do
		if HomePlans.HOMES[id] then
			keep[id] = true
			drawOwned(id)
		end
	end
	for id in owned do
		if not keep[id] then
			dropOwned(id)
		end
	end
end

local queued = false
local function soon()
	if not queued then
		queued = true
		task.defer(function()
			queued = false
			refreshOwned()
		end)
	end
end

-- (HomesApp's `paint`) Shows `record`, a look or a colour being tried, on `homeId`'s own walls on this
-- screen only, until the phone tries another or ends it; `nil` ends it, and the home shows its saved look
-- again (if it's drawn). Only a home of theirs that's near is drawn; the try is kept meanwhile. Returns at
-- once and never fails: the drawing follows when its models are here. Nothing is saved.
function InteriorController.tryInterior(homeId: string, record: InteriorRecord.Record?)
	if type(homeId) ~= "string" then
		return
	end
	tried[homeId] = InteriorRecord.copy(record)
	soon()
end

-- (For checks in a Play) what a bought home has drawn here: its look's signature, or nil.
function InteriorController.drawnOwned(homeId: string): string?
	local o = owned[homeId]
	return if o and o.cover then o.want else nil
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

-- A bought home's inside, while homes are for sale (HomeController has near only then).
local function startOwned()
	if type((HomeController :: any).near) ~= "function" or type((HomeController :: any).interiorOf) ~= "function" then
		return -- (home buying isn't on this server's copy yet)
	end
	local config = ReplicatedStorage.Shared.Config:FindFirstChild("Homes")
	local loaded, Homes = pcall(require, config)
	if not (config and loaded and type(Homes) == "table" and type(Homes.open) == "function" and Homes.open()) then
		return -- homes aren't for sale: nothing of this runs
	end
	ownersOn = true
	HomeController.onNear(soon)
	HomeController.onChanged(soon)
	local found = script.Parent:FindFirstChild("HomesApp")
	if found then
		local ok, HomesApp = pcall(require, found)
		if ok and type(HomesApp) == "table" and type(HomesApp.setWorld) == "function" then
			HomesApp.setWorld({ paint = InteriorController.tryInterior })
		end
	end
	task.spawn(function()
		while true do
			task.wait(1)
			refreshOwned()
		end
	end)
end

function InteriorController.Start()
	local started, why = pcall(startOwned) -- (whatever happens there, the blinds and lights below still work)
	if not started then
		warn(`[InteriorController] bought homes: {why}`)
	end
	while true do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local home = if root and root:IsA("BasePart") then homeAt(root.Position) else nil
		local lit: string? = nil
		if home then
			local id = (home:GetAttribute("HomeId") :: string?) or home.Name
			if owned[id] and (owned[id] :: Owned).cover then
				lit = id
			end
			if tests[id] or lit then
				home = nil -- a drawing keeps the shell hidden itself (a test look until endTest)
			end
		end
		if lit ~= litHome then
			if litHome then
				setLit(litHome, false)
			end
			litHome = lit
			if lit then
				setLit(lit, true)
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
