--!strict
-- TEMPORARY (2026-12-27, Julie walks through the furnished condo A2 on a phone): sends the inside's
-- models to the testers' screens. The switch between the looks is HomeTestInside, on the client; the
-- drawing is Interior Design's (InteriorController). Nothing is saved, sold or charged, and nothing
-- is put in the shared world.
--
-- The models (the kitchen's units, the bath, the samples...) wait in ServerStorage.InteriorProps,
-- which no player receives. The looks' furniture is the shop's (PropService), as named in Interior
-- Design's list, Interiors.TEST_FURNISHING: { [look id] = { ["Living.Sofa"] = model name } }. While a
-- tester is near A2 this puts a copy of them all in that player's own PlayerGui.HomeTestProps, a
-- store that's never drawn, and takes it away once they've gone. The furniture doesn't come through
-- HomeService.sendPieces: a screen gives those back when its own home doesn't use them (Pieces), so a
-- look could lose its sofa in the middle of a visit.
--
-- Who, as HomeTestEntry, but decided here on the server: on Grind Line Test only, the game's owner
-- (a game owned by a user) or a listed tester (TesterSaveService.isTester; in Studio, everyone).
-- Anywhere else Start returns at once. No user id or name is written here, and none is printed.
--
-- On the pre-launch removal list with HomeTestEntry: remove this file and its line in init.server.luau.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Interiors = require(ReplicatedStorage.Shared.Config.Interiors)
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

-- Every model the looks' lists name, once each, in a steady order. `lists` nil: none.
function HomeTestService.names(lists: { [string]: { [string]: string } }?): { string }
	local seen: { [string]: boolean } = {}
	local out = {}
	for _, places in lists or {} do
		for _, name in places do
			if not seen[name] then
				seen[name] = true
				table.insert(out, name)
			end
		end
	end
	table.sort(out)
	return out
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
	local source = ServerStorage:FindFirstChild("InteriorProps")
	if source then
		for _, prop in source:GetChildren() do
			if prop:IsA("Model") and not store:FindFirstChild(prop.Name) then
				prop:Clone().Parent = store
				count += 1
			end
		end
	end
	local names = HomeTestService.names((Interiors :: any).TEST_FURNISHING)
	if #names > 0 then
		PropService.waitForHomePieces()
	end
	for _, name in names do
		if not store:FindFirstChild(name) then
			local piece = PropService.homePiece(name)
			if piece then
				piece:Clone().Parent = store
				count += 1
			else
				warn(`[HomeTestService] no model named {name}`)
			end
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
	if game.PlaceId ~= TEST_PLACE then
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
