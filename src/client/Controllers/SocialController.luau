--!strict
-- Invitations on this player's screen (Milestone 8; docs/gameplay/MILESTONE_8_PLAN.md, section 7):
--   * tells the server who this player has blocked on Roblox (only this screen can read it), at
--     the start and whenever it changes, so blocked players never see each other in People, can't
--     open each other's profile and can't invite each other;
--   * shows an invitation as a card at the top of the screen: who it's from, the event and where,
--     with "Not now" and "On my way" (directions to the meeting point). One card at a time; others
--     wait. While a call rings, the card waits too, so it never covers Answer and Decline;
--   * shows the server's notes about invitations this player sent ("Not this time").
-- The words on the card are the game's own; the only player text is a Roblox display name.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")

local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local NavigationController = require(script.Parent.NavigationController)

local player = Players.LocalPlayer
local C = Theme.Colors

local VIOLET = Color3.fromRGB(109, 40, 217)
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local WIDTH = 340

local SocialController = {}

local blockedListeners: { () -> () } = {}
local queue: { { [string]: any } } = {}
local showing: { [string]: any }? = nil
local ui: { [string]: any } = {}

function SocialController.onBlockedChanged(listener: () -> ())
	table.insert(blockedListeners, listener)
end

local function phone(): any
	-- required late: PhoneController requires PeopleApp, which requires this
	return require(script.Parent.PhoneController) :: any
end

local function toast(message: string)
	local ok = pcall(function()
		phone().Toast(message)
	end)
	if not ok then
		warn(`[Social] {message}`)
	end
end

----------------------------------------------------------------------------------------------------
-- Block list
----------------------------------------------------------------------------------------------------

local function sendBlocked(): boolean
	local ok, ids = pcall(function()
		return StarterGui:GetCore("GetBlockedUserIds")
	end)
	if not ok or type(ids) ~= "table" then
		return false
	end
	Net.event("BlockList"):FireServer(ids)
	for _, listener in blockedListeners do
		task.spawn(listener)
	end
	return true
end

local function watchBlocks()
	-- the core APIs register a little after the game starts
	for _ = 1, 20 do
		if sendBlocked() then
			break
		end
		task.wait(1)
	end
	for _, name in { "PlayerBlockedEvent", "PlayerUnblockedEvent" } do
		task.spawn(function()
			for _ = 1, 20 do
				local ok, event = pcall(function()
					return StarterGui:GetCore(name)
				end)
				if ok and typeof(event) == "Instance" and event:IsA("BindableEvent") then
					event.Event:Connect(function()
						task.wait(0.2)
						sendBlocked()
					end)
					return
				end
				task.wait(1)
			end
		end)
	end
end

----------------------------------------------------------------------------------------------------
-- The invitation card
----------------------------------------------------------------------------------------------------

local function make(className: string, props: { [string]: any }, children: { Instance }?): any
	local inst = Instance.new(className)
	for k, v in props do
		if k ~= "Parent" then
			(inst :: any)[k] = v
		end
	end
	for _, child in children or {} do
		child.Parent = inst
	end
	inst.Parent = props.Parent
	return inst
end

local function corner(r: number): UICorner
	return make("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function buildCard()
	local gui = make("ScreenGui", {
		Name = "Invitations",
		ResetOnSpawn = false,
		DisplayOrder = 40,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		Enabled = false,
		Parent = player:WaitForChild("PlayerGui"),
	})
	local frame = make("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		Parent = gui,
	}, {
		corner(18),
		make("UIStroke", { Color = VIOLET, Thickness = 2 }),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 12),
		}),
		make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local scale = make("UIScale", { Parent = frame })
	local function line(order: number, size: number, color: Color3, font: Enum.Font): TextLabel
		return make("TextLabel", {
			LayoutOrder = order,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Font = font,
			TextSize = size,
			TextColor3 = color,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = frame,
		})
	end
	ui.gui = gui
	ui.frame = frame
	ui.scale = scale
	ui.title = line(1, 18, C.Navy, Theme.Fonts.Bold)
	ui.detail = line(2, 16, INK_MUTED, Theme.Fonts.Medium)
	ui.time = line(3, 16, VIOLET, Theme.Fonts.Bold)
	local buttons = make("Frame", {
		LayoutOrder = 4,
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
		Parent = frame,
	})
	local function button(x: number, caption: string, primary: boolean): TextButton
		local b = make("TextButton", {
			Position = UDim2.new(x, if x > 0 then 4 else 0, 0, 0),
			Size = UDim2.new(0.5, -4, 1, 0),
			BackgroundColor3 = if primary then VIOLET else C.White,
			Text = caption,
			TextColor3 = if primary then C.White else VIOLET,
			Font = Theme.Fonts.Bold,
			TextSize = 16,
			Parent = buttons,
		}, { corner(12) })
		if not primary then
			make(
				"UIStroke",
				{ Color = VIOLET, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b }
			)
		end
		return b
	end
	ui.no = button(0, "Not now", false)
	ui.yes = button(0.5, "On my way", true)
end

local function fitScale()
	local camera = Workspace.CurrentCamera
	local width = if camera then camera.ViewportSize.X else 800
	ui.scale.Scale = math.clamp((width - 16) / WIDTH, 0.7, 1)
end

local function hide()
	showing = nil
	ui.gui.Enabled = false
end

local showNext: () -> ()

local function answer(accept: boolean)
	local card = showing
	if not card then
		return
	end
	Net.event("InviteAnswer"):FireServer(card.id, accept)
	hide()
	if not accept then
		toast("Invitation declined")
	end
	showNext()
end

local function countdown(card: { [string]: any }): string
	local t = Workspace:GetServerTimeNow()
	local starts = (card.startsAt or 0) - t
	if starts > 0 then
		local m, s = math.floor(starts / 60), math.floor(starts % 60)
		return string.format("Starts in %d:%02d", m, s)
	end
	return "Starting now"
end

showNext = function()
	if showing or #queue == 0 then
		return
	end
	local ringing = false
	pcall(function()
		ringing = phone().IsRinging()
	end)
	if ringing then
		return -- the card waits for the call (checked again every second)
	end
	local card = table.remove(queue, 1) :: { [string]: any }
	if Workspace:GetServerTimeNow() >= (card.expiresAt or 0) then
		showNext()
		return
	end
	showing = card
	ui.title.Text = `{card.icon or "✉️"}  {card.fromName} invites you`
	ui.detail.Text = `to the {card.eventName} at {card.place}`
	ui.time.Text = countdown(card)
	fitScale()
	ui.gui.Enabled = true
end

local function onUpdate(kind: unknown, info: any)
	if kind == "Invite" and type(info) == "table" and type(info.id) == "number" then
		table.insert(queue, info)
		showNext()
	elseif kind == "Closed" and type(info) == "number" then
		for i, card in queue do
			if card.id == info then
				table.remove(queue, i)
				break
			end
		end
		if showing and showing.id == info then
			hide()
			showNext()
		end
	elseif kind == "Go" and type(info) == "table" then
		local x, y, z = tonumber(info.x), tonumber(info.y), tonumber(info.z)
		if x and y and z then
			NavigationController.setDirections(Vector3.new(x, y, z), info.name, tonumber(info.radius))
			toast(`📍  Directions to {info.name}`)
		end
	elseif kind == "Note" and type(info) == "string" then
		toast(info)
	end
end

function SocialController.Start()
	buildCard()
	ui.no.Activated:Connect(function()
		answer(false)
	end)
	ui.yes.Activated:Connect(function()
		answer(true)
	end)
	Net.event("SocialUpdate").OnClientEvent:Connect(onUpdate)
	task.spawn(watchBlocks)
	-- every second: the countdown, an expired card, a card held for a ringing call
	while true do
		task.wait(1)
		local card = showing
		local ringing = false
		pcall(function()
			ringing = phone().IsRinging()
		end)
		if card and ringing then
			-- a call started ringing: the card steps aside and comes back after
			table.insert(queue, 1, card)
			hide()
		elseif card then
			if Workspace:GetServerTimeNow() >= (card.expiresAt or 0) then
				hide()
				showNext()
			else
				ui.time.Text = countdown(card)
			end
		else
			showNext()
		end
	end
end

return SocialController
