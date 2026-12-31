--!strict
-- TEMPORARY (2026-12-27, Julie walks through the furnished condo A2 on a phone): sends the inside's
-- models to the testers' screens. The switch between the looks is HomeTestInside, on the client; the
-- drawing is Interior Design's (InteriorController). Nothing is saved, sold or charged, and nothing
-- is put in the shared world.
--
-- What's sent is what Interior Design's drawing asks for, by name: the sets of the condo's plan
-- (InteriorLayout: the bath, the toilet, the tap...) and every look's furniture and decorations
-- (Interiors.TEST_FURNISHING: { [look id] = { ["Living.Sofa"] = model name } }). No player receives
-- the places they're kept: ServerStorage.InteriorProps, the shop's pieces (PropService), and the shared
-- library ServerStorage.GrindLineAssets (the toilet, the basin and the tap are Sawyer Lumber's). While a
-- tester is near A2 this puts a copy of them all in that player's own PlayerGui.HomeTestProps, a
-- store that's never drawn, and takes it away once they've gone. The furniture doesn't come through
-- HomeService.sendPieces: a screen gives those back when its own home doesn't use them (Pieces), so a
-- look could lose its sofa in the middle of a visit.
--
-- Who, as HomeTestEntry, but decided here on the server: on Grind Line Test only, the game's owner
-- (a game owned by a user) or a listed tester (TesterSaveService.isTester; in Studio, everyone).
-- Anywhere else Start returns at once. No user id or name is written here, and none is printed.
--
-- While homes are for sale (Levels.HOMES_FOR_SALE) nothing is sent (2026-12-31): HomeTestInside is off then.
--
-- On the pre-launch removal list with HomeTestEntry: remove this file and its line in init.server.luau.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local HomePlans = require(ReplicatedStorage.Shared.Config.HomePlans)
local Interiors = require(ReplicatedStorage.Shared.Config.Interiors)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local InteriorLayout = require(ReplicatedStorage.Shared.Util.InteriorLayout)
local PropService = require(script.Parent.PropService)
local TesterSaveService = require(script.Parent.TesterSaveService)

local HomeTestService = {}

local TEST_PLACE = 120349618372230 -- Grind Line Test
local HOME = "LindenApartmentsA2"
local STORE = "HomeTestProps"
local CHECK = 1 -- seconds
local NEAR, FAR = 90, 180 -- studs from the condo: sent inside NEAR, taken away past FAR

-- The gate on its own, so it can be tested: the place, then the owner or a listed tester.
function HomeTestService.allowed(
	placeId: number,
	creatorType: Enum.CreatorType,
	creatorId: number,
	userId: number,
	tester: boolean
): boolean
	if placeId ~= TEST_PLACE then
		return false
	end
	return tester or (creatorType == Enum.CreatorType.User and creatorId > 0 and userId == creatorId)
end

-- What to do for a player `distance` from the condo (nil: no character), who has the models or not.
function HomeTestService.step(distance: number?, has: boolean): "give" | "take" | nil
	if not distance then
		return nil
	end
	if not has and distance <= NEAR then
		return "give"
	end
	if has and distance > FAR then
		return "take"
	end
	return nil
end

-- Every model the drawing needs, once each, in a steady order: the plan's own `specs`
-- (InteriorLayout.build) and the looks' `lists`.
function HomeTestService.names(specs: { any }, lists: { [string]: { [string]: string } }?): { string }
	local seen: { [string]: boolean } = {}
	local out = {}
	local function add(name: string?)
		if name and not seen[name] then
			seen[name] = true
			table.insert(out, name)
		end
	end
	for _, spec in specs do
		add(spec.prop)
	end
	for _, places in lists or {} do
		for _, name in places do
			add(name)
		end
	end
	table.sort(out)
	return out
end

-- A copy of the model called `name`, unturned and unscaled, as it's kept; nil if there's none.
local function copyOf(name: string): Model?
	local props = ServerStorage:FindFirstChild("InteriorProps")
	local library = ServerStorage:FindFirstChild("GrindLineAssets")
	local found = (props and props:FindFirstChild(name))
		or PropService.homePiece(name)
		or (library and library:FindFirstChild(name, true))
	if not found then
		return nil
	end
	local copy = found:Clone()
	if copy:IsA("Model") then
		return copy
	elseif copy:IsA("BasePart") then -- a library piece kept as one bare mesh
		local model = Instance.new("Model")
		model.Name = name
		copy.Parent = model
		model.PrimaryPart = copy
		return model
	end
	copy:Destroy()
	return nil
end

local function condo(): Vector3?
	for _, m in CollectionService:GetTagged("Home") do
		if m:IsA("Model") and m:GetAttribute("HomeId") == HOME and m:IsDescendantOf(Workspace) then
			return m:GetPivot().Position
		end
	end
	return nil
end

local giving: { [Player]: boolean } = {}

-- The store goes in whole: filled first, then given. `Count` tells the screen how many to wait for
-- (they can reach it one by one). Yields while the shop's pieces are still being built (a new server).
local function give(player: Player)
	local store = Instance.new("ScreenGui")
	store.Name = STORE
	store.Enabled = false -- only a store: nothing in it is ever drawn
	store.ResetOnSpawn = false
	local count = 0
	PropService.waitForHomePieces()
	local home = HomePlans.HOMES[HOME]
	local specs = InteriorLayout.build(HomePlans.PLANS[home.plan], nil, home.mirrored, function()
		return true
	end)
	for _, name in HomeTestService.names(specs, (Interiors :: any).TEST_FURNISHING) do
		local model = copyOf(name)
		if model then
			model.Parent = store
			count += 1
		else
			warn(`[HomeTestService] no model named {name}`)
		end
	end
	store:SetAttribute("Count", count)
	local gui = player:FindFirstChildOfClass("PlayerGui")
	if gui and player.Parent == Players then
		store.Parent = gui
	else
		store:Destroy()
	end
end

function HomeTestService.Start()
	if game.PlaceId ~= TEST_PLACE or (Levels :: any).HOMES_FOR_SALE == true then
		return
	end
	while true do
		local at = condo()
		if at then
			for _, player in Players:GetPlayers() do
				local gui = player:FindFirstChildOfClass("PlayerGui")
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if gui and root and root:IsA("BasePart") then
					local store = gui:FindFirstChild(STORE)
					local act = HomeTestService.step((root.Position - at).Magnitude, store ~= nil)
					if act == "take" and store then
						store:Destroy()
					elseif
						act == "give"
						and not giving[player]
						and HomeTestService.allowed(
							game.PlaceId,
							game.CreatorType,
							game.CreatorId,
							player.UserId,
							TesterSaveService.isTester(player)
						)
					then
						giving[player] = true
						task.spawn(function()
							local ok, why = pcall(give, player)
							giving[player] = nil
							if not ok then
								warn(`[HomeTestService] {why}`)
							end
						end)
					end
				end
			end
		end
		task.wait(CHECK)
	end
end

return HomeTestService
