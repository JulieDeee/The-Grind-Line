-- (F07.3) Gets Threads clothing ready on this screen before anyone wears it.
--
-- F07.2 found the see-through torso: when a Threads top replaced a player's layered top, Roblox
-- stopped drawing the body under that top until the new shirt picture had loaded (about 10 s on a
-- PC). With the picture already on this screen, the change shows at once. So a screen loads the
-- clothing at join, and the phone waits for a piece to be ready before asking the server to put it
-- on (ShopApps). A piece that can't load is never sent: the player's own clothes stay on.
--
-- What loads at join scales with the catalog (Util/ClothingPlan): all of it while it fits the
-- budget; past it, the player's own outfit first, then what they own, then only what's needed (what
-- other players put on, and any piece opened in Shopping or the Wardrobe: prefetch).
--
-- The server is told once the first part is in (WardrobeLoad "Ready", with any pictures that
-- failed), so a joining player's saved outfit goes on after it has loaded, not before.

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClothingPlan = require(ReplicatedStorage.Shared.Util.ClothingPlan)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local Net = require(ReplicatedStorage.Shared.Net)

local ClothingLoader = {}

ClothingLoader.WAIT_SECONDS = 8 -- how long a tap waits for a piece before saying it's still loading
ClothingLoader.FIRST_SECONDS = 15 -- longest the join's first part is waited for before "Ready"
ClothingLoader.BATCH = 4 -- pieces of content per background download
ClothingLoader.QUIET_QUEUE = 8 -- the game's downloads waiting above which background clothing waits

type State = "loading" | "ready" | "failed"
type Kind = "image" | "mesh"
local states: { [string]: State } = {} -- by content id
local kinds: { [string]: Kind } = {} -- by content id
local content: ClothingPlan.Content = {} -- item id -> the content it needs (pictures and 3D)
local pictures: { [string]: boolean } = {} -- the 2D pieces (a failed picture keeps the piece off)
local assetsLoaded = false
local reported = false
local reportedFailed: { [string]: boolean } = {} -- pieces the server was told had failed

local function report()
	local failed: { string } = {}
	for id in reportedFailed do
		table.insert(failed, id)
	end
	pcall(function()
		Net.func("WardrobeLoad"):InvokeServer("Ready", failed)
	end)
end

-- What PreloadAsync is given for an id: a Decal for a picture, a SpecialMesh for a model. (A bare
-- id string is guessed as the wrong kind of asset and fails: playtest 2026-12-18.)
local function holderOf(id: string): Instance
	if kinds[id] == "mesh" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.FileMesh
		mesh.MeshId = id
		return mesh
	end
	local decal = Instance.new("Decal")
	decal.Texture = id
	return decal
end

-- Loads `ids` (once each; a failed one is tried again). Doesn't wait.
local function load(ids: { string })
	local todo: { string } = {}
	local holders: { Instance } = {}
	for _, id in ids do
		if states[id] == nil or states[id] == "failed" then
			states[id] = "loading"
			table.insert(todo, id)
			table.insert(holders, holderOf(id))
		end
	end
	if #todo == 0 then
		return
	end
	task.spawn(function()
		local ok = pcall(function()
			ContentProvider:PreloadAsync(holders, function(contentId: string, status: Enum.AssetFetchStatus)
				states[contentId] = if status == Enum.AssetFetchStatus.Success then "ready" else "failed"
			end)
		end)
		for _, id in todo do
			if states[id] == "loading" then
				-- PreloadAsync finished (or failed) without reporting this one
				states[id] = if ok then "ready" else "failed"
			end
		end
		for _, holder in holders do
			holder:Destroy()
		end
	end)
end

-- What a piece needs on screen: its picture (2D) or its model's mesh and textures (3D). nil: not
-- known yet (the 3D list hasn't come from the server).
local function needs(item: any): { string }?
	if type(item) ~= "table" then
		return {}
	end
	if type(item.art) == "string" then
		return { item.art }
	end
	if not assetsLoaded then
		return nil
	end
	return content[item.id] or {}
end

-- Where a piece stands now: "ready", "failed" or "loading".
local function stateOf(ids: { string }): State
	local loading = false
	for _, id in ids do
		local s = states[id]
		if s == "failed" then
			return "failed"
		elseif s ~= "ready" then
			loading = true
		end
	end
	return if loading then "loading" else "ready"
end

-- Loads `ids` in the background: a few at a time, and only while the game's own downloads (the world
-- streaming in, a vehicle, a job's props) aren't waiting, so clothing a player might wear later never
-- holds up what they're doing now. Doesn't wait.
local function loadQuietly(ids: { string })
	task.spawn(function()
		local i = 1
		while i <= #ids do
			while ContentProvider.RequestQueueSize > ClothingLoader.QUIET_QUEUE do
				task.wait(0.5)
			end
			local batch = table.move(ids, i, math.min(i + ClothingLoader.BATCH - 1, #ids), 1, {})
			load(batch)
			local waited = 0
			while stateOf(batch) == "loading" and waited < 10 do
				waited += task.wait(0.2)
			end
			i += ClothingLoader.BATCH
		end
	end)
end

-- Waits (up to WAIT_SECONDS) for a piece to be ready on this screen. Returns "ready", "failed" (it
-- can't load: don't put it on) or "slow" (still loading: try again in a moment).
function ClothingLoader.ensure(item: any): "ready" | "failed" | "slow"
	if type(item) == "table" and type(item.art) ~= "string" and not assetsLoaded then
		-- the 3D list comes from the server at join; give it a moment
		local waited = 0
		while not assetsLoaded and waited < 3 do
			waited += task.wait(0.1)
		end
	end
	local ids = needs(item) or {} -- (no 3D list after 3 s: the server dresses it as before)
	load(ids)
	local waited = 0
	while true do
		local s = stateOf(ids)
		if s == "ready" then
			if type(item) == "table" and reportedFailed[item.id] then
				reportedFailed[item.id] = nil -- it loaded after all: the server may put it on again
				task.spawn(report)
			end
			return "ready"
		elseif s == "failed" then
			return "failed"
		end
		if waited >= ClothingLoader.WAIT_SECONDS then
			return "slow"
		end
		waited += task.wait(0.1)
	end
end

-- Starts loading a piece the player is looking at (its Shopping page, their Wardrobe), so it's ready
-- by the time they tap. Doesn't wait.
function ClothingLoader.prefetch(item: any)
	local ids = needs(item)
	if ids then
		load(ids)
	end
end

-- True when a piece is already loaded here (no wait).
function ClothingLoader.isReady(item: any): boolean
	local ids = needs(item)
	return ids ~= nil and stateOf(ids) == "ready"
end

-- Where a piece stands on this screen now: "ready", "failed" or "loading".
function ClothingLoader.state(item: any): State
	local ids = needs(item)
	return if ids then stateOf(ids) else "loading"
end

-- (F07.3) How the join went, on the local player for testing (any script on this screen can read
-- it): ThreadsJoinMode ("all" or "some"), ThreadsJoinPieces (content loaded first),
-- ThreadsJoinSeconds, ThreadsJoinRetried and ThreadsJoinFailed.
local function note(name: string, value: number | string)
	pcall(function()
		Players.LocalPlayer:SetAttribute(name, value)
	end)
end

-- Item ids from a server list, unknown ones left out.
local function knownIds(list: unknown): { string }
	local out: { string } = {}
	if type(list) == "table" then
		for i, id in list :: { any } do
			if type(i) == "number" and i <= 200 and type(id) == "string" and content[id] then
				table.insert(out, id)
			end
		end
	end
	return out
end

-- What other players put on (their character's ThreadsWearing, set by the server) loads here too.
local ORDER = ClothingPlan.order(Lifestyle.ITEMS) -- (Part R) the short lists' numbering
local function followWearing()
	local function follow(character: Model)
		local function update()
			local ids = ClothingPlan.wearing(character:GetAttribute("ThreadsWearing"), content, ORDER)
			load(ClothingPlan.contentOf(ids, content))
		end
		character:GetAttributeChangedSignal("ThreadsWearing"):Connect(update)
		update()
	end
	local function watch(player: Player)
		if player.Character then
			follow(player.Character)
		end
		player.CharacterAdded:Connect(follow)
	end
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
end

function ClothingLoader.Start()
	task.spawn(function()
		local started = os.clock()
		-- the pictures (2D pieces) come with the catalog; while they fit the budget they start at once
		-- (they're what the see-through torso waited for), without waiting for the server's 3D list
		local art: { string } = {}
		for _, piece in Lifestyle.ITEMS do
			local p = piece :: any
			if type(p.art) == "string" and p.art ~= "" then
				content[p.id] = { p.art }
				kinds[p.art] = "image"
				pictures[p.id] = true
				table.insert(art, p.art)
			end
		end
		if #art <= ClothingPlan.JOIN_BUDGET then
			load(art)
		end
		-- the 3D pieces' meshes and textures come from the server
		local ok, list = pcall(function()
			return Net.func("WardrobeLoad"):InvokeServer("Assets")
		end)
		if ok and type(list) == "table" then
			for itemId, pieceContent in list do
				if type(itemId) == "string" and type(pieceContent) == "table" then
					local clean: { string } = {}
					for _, kind in { "mesh", "image" } do
						local ids = pieceContent[kind]
						if type(ids) == "table" then
							for _, id in ids do
								if type(id) == "string" and id ~= "" then
									kinds[id] = kind :: Kind
									table.insert(clean, id)
								end
							end
						end
					end
					content[itemId] = clean
				end
			end
		end
		assetsLoaded = true

		-- what to load first: all of it while the catalog is small, else this player's own outfit
		local plan = ClothingPlan.atJoin(content)
		if plan.mode == "some" then
			local okMine, mine = pcall(function()
				return Net.func("WardrobeLoad"):InvokeServer("Mine")
			end)
			local worn = if okMine and type(mine) == "table" then knownIds(mine.worn) else {}
			local owned = if okMine and type(mine) == "table" then knownIds(mine.owned) else {}
			plan = ClothingPlan.atJoin(content, worn, owned)
		end
		note("ThreadsJoinMode", plan.mode)
		note("ThreadsJoinPieces", #plan.first)
		load(plan.first)

		-- Tell the server once the first part is in (or after FIRST_SECONDS), with any pictures that
		-- failed. A failure is tried again (the first try at join can fail: playtest 2026-12-18).
		local retries, retried = 0, 0
		while os.clock() - started < ClothingLoader.FIRST_SECONDS do
			local loading, failed = false, {}
			for _, id in plan.first do
				if states[id] == "failed" then
					table.insert(failed, id)
				elseif states[id] ~= "ready" then
					loading = true
				end
			end
			if not loading and (#failed == 0 or retries >= 4) then
				break -- all in, or tried enough: the rest stays off rather than holding everyone up
			end
			if not loading and retries < 4 then
				retries += 1
				retried += #failed
				task.wait(0.5 * retries)
				load(failed)
			end
			task.wait(0.1)
		end
		local stillFailed = 0
		for _, id in plan.first do
			if states[id] ~= "ready" then
				stillFailed += 1
			end
		end
		note("ThreadsJoinSeconds", math.round((os.clock() - started) * 100) / 100)
		note("ThreadsJoinRetried", retried)
		note("ThreadsJoinFailed", stillFailed)
		for itemId in pictures do
			local picture = content[itemId]
			if picture and states[picture[1]] == "failed" then
				reportedFailed[itemId] = true
			end
		end
		if not reported then
			reported = true
			report()
		end

		-- then what they own (past the budget: in the background), and whatever anyone in the server
		-- puts on (needed on screen now, so it's loaded at once, like any outfit the engine shows)
		loadQuietly(plan.soon)
		followWearing()
	end)
end

return ClothingLoader
