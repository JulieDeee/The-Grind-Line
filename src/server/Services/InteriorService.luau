--!strict
-- InteriorService (Interior Design, home buying, 2026-12-27): sends the models a bought home's inside is
-- drawn with to its owner's screen, and to no one else's.
--
-- A condo's kitchen, bath, toilet, basin, tap, laundry and light fittings are models kept on the server
-- (ServerStorage.InteriorProps, and the shared library ServerStorage.GrindLineAssets), where players never
-- download them. While a player is within SEND studs of a home they've bought that has a plan
-- (Config/HomePlans), this puts a copy of every model that plan can draw, in any look, in their own
-- PlayerGui.InteriorModels: a store that's never drawn. So trying another look on the phone never waits
-- for one. Past TAKE studs it goes again (unless another of their homes still needs it). The screen draws
-- from it (InteriorController, for the homes HomeController.near gives: within 140 studs), so the models
-- are there before they're needed. `Count` on the store says how many it holds once it's complete.
--
-- These are the home's own fittings, not the shop's furniture: HomeService's pieces and their 32 a player
-- are untouched. Distances are from the floor HomeController uses (the home's Floors part with Storey 0).
-- Nothing while homes aren't for sale (Homes.open). Nothing is saved, and nothing is put on the Player.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local HomePlans = require(ReplicatedStorage.Shared.Config.HomePlans)
local Homes = require(ReplicatedStorage.Shared.Config.Homes)
local InteriorLayout = require(ReplicatedStorage.Shared.Util.InteriorLayout)
local HomeService = require(script.Parent.HomeService)

local InteriorService = {}

InteriorService.STORE = "InteriorModels"
InteriorService.SEND, InteriorService.TAKE = 200, 240 -- studs from a home's floor: sent within SEND, gone past TAKE
local CHECK = 1 -- seconds

export type Near = { plan: string, distance: number }

-- Which plans' models a player's screen should hold now. `homes`: each home of theirs that has a plan, with
-- how far they are from it; `held`: the plans the store holds now. A plan is wanted within SEND of one of
-- its homes, and kept until they're past TAKE of all of them.
function InteriorService.plansFor(homes: { Near }, held: { [string]: boolean }): { [string]: boolean }
	local out: { [string]: boolean } = {}
	for _, h in homes do
		if h.distance <= InteriorService.SEND or (held[h.plan] and h.distance <= InteriorService.TAKE) then
			out[h.plan] = true
		end
	end
	return out
end

-- Every model those plans can draw, once each and sorted (InteriorLayout.models).
local modelsOfPlan: { [string]: { string } } = {}
function InteriorService.namesFor(plans: { [string]: boolean }): { string }
	local seen: { [string]: boolean } = {}
	local out: { string } = {}
	for planId in plans do
		local names = modelsOfPlan[planId]
		if not names then
			local plan = HomePlans.PLANS[planId]
			names = if plan then InteriorLayout.models(plan) else {}
			modelsOfPlan[planId] = names
		end
		for _, name in names do
			if not seen[name] then
				seen[name] = true
				table.insert(out, name)
			end
		end
	end
	table.sort(out)
	return out
end

-- A copy of the model called `name`, unturned and unscaled, as it's kept; nil if there's none.
local function copyOf(name: string): Model?
	local props = ServerStorage:FindFirstChild("InteriorProps")
	local library = ServerStorage:FindFirstChild("GrindLineAssets")
	local found = (props and props:FindFirstChild(name)) or (library and library:FindFirstChild(name, true))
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

-- A bought home's ground floor, as HomeController measures from it.
local function floorOf(homeId: string): BasePart?
	for _, model in CollectionService:GetTagged("Home") do
		if model:GetAttribute("HomeId") == homeId and model:IsDescendantOf(Workspace) then
			local floors = model:FindFirstChild("Floors")
			for _, part in if floors then floors:GetChildren() else {} do
				if part:IsA("BasePart") and (part:GetAttribute("Storey") or 0) == 0 then
					return part
				end
			end
		end
	end
	return nil
end

local held: { [Player]: { [string]: boolean } } = {} -- the plans each player's store holds
local warned: { [string]: boolean } = {} -- a model that isn't kept anywhere is named once a server

-- Puts exactly `names` in the player's store, adding what's missing and taking what's no longer wanted;
-- none: no store. A new store is filled first, then given whole.
local function fill(player: Player, names: { string })
	local gui = player:FindFirstChildOfClass("PlayerGui")
	if not gui then
		return
	end
	local store = gui:FindFirstChild(InteriorService.STORE)
	if #names == 0 then
		if store then
			store:Destroy()
		end
		return
	end
	local fresh = store == nil
	if not store then
		local made = Instance.new("ScreenGui")
		made.Name = InteriorService.STORE
		made.Enabled = false -- only a store: nothing in it is ever drawn
		made.ResetOnSpawn = false
		store = made
	end
	local want: { [string]: boolean } = {}
	for _, name in names do
		want[name] = true
	end
	for _, child in (store :: Instance):GetChildren() do
		if not want[child.Name] then
			child:Destroy()
		end
	end
	local count = 0
	for _, name in names do
		if (store :: Instance):FindFirstChild(name) then
			count += 1
		else
			local model = copyOf(name)
			if model then
				model.Parent = store
				count += 1
			elseif not warned[name] then
				warned[name] = true
				warn(`[InteriorService] no model named {name}`)
			end
		end
	end
	;(store :: Instance):SetAttribute("Count", count)
	if fresh then
		(store :: Instance).Parent = gui
	end
end

-- One player's check (Start makes it every second for everyone).
function InteriorService.step(player: Player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		return -- (no character: what they hold stays until they're back)
	end
	local homes: { Near } = {}
	for _, id in HomeService.homesOf(player) do
		local entry = HomePlans.HOMES[id]
		local floor = entry and floorOf(id)
		if entry and floor then
			table.insert(homes, { plan = entry.plan, distance = (floor.Position - root.Position).Magnitude })
		end
	end
	local plans = InteriorService.plansFor(homes, held[player] or {})
	local same = true
	for planId in plans do
		same = same and (held[player] or {})[planId] == true
	end
	for planId in held[player] or {} do
		same = same and plans[planId] == true
	end
	local gui = player:FindFirstChildOfClass("PlayerGui")
	local store = gui and gui:FindFirstChild(InteriorService.STORE)
	if same and (store ~= nil) == (next(plans) ~= nil) then
		return
	end
	held[player] = plans
	fill(player, InteriorService.namesFor(plans))
end

function InteriorService.Start()
	if not Homes.open() then
		return
	end
	Players.PlayerRemoving:Connect(function(player)
		held[player] = nil
	end)
	while true do
		for _, player in Players:GetPlayers() do
			local ok, why = pcall(InteriorService.step, player)
			if not ok then
				warn(`[InteriorService] {why}`)
			end
		end
		task.wait(CHECK)
	end
end

return InteriorService
