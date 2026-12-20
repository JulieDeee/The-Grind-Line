-- The phone's Messages app (Milestone 7.4; docs/gameplay/MILESTONE_7_PLAN.md). Read-only messages
-- from Maplewood's residents, shop owners and community leaders: conversations by sender, newest
-- first, each with their portrait, a preview, when, and an unread dot; a conversation shows every
-- message from that sender and marks them read. A message may carry one button (open an app, a
-- product in Shopping, directions, the customer in Contacts).
--
-- Nothing is decided here: MessageService sends the inbox (GetMessages, MessagesUpdate) and marks
-- messages read (MessageAction). No replies, no typing, no job offers (those stay on Grind Line).
--
-- (Levels 11–30, L8; docs/gameplay/PHONE_LEVEL_11_30_DATA.md) Senders from any district show like
-- Maplewood's, with their own portrait and place (Config/NPCs). The app's own lines name the
-- districts the player has reached and the sender's district, from config (Util/MessagesView).
-- (D5) A button may open the Wallet (Bank) or Home once Config/Messages lists them, and Directions
-- reach a shop outside Main Street by its sender entry's `path`.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Messages = require(ReplicatedStorage.Shared.Config.Messages)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Inbox = require(ReplicatedStorage.Shared.Util.Inbox)
local MessagesView = require(ReplicatedStorage.Shared.Util.MessagesView)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local NavigationController = require(script.Parent.NavigationController)

local player = Players.LocalPlayer
local C = Theme.Colors

-- Sky blue: the app's own accent (Config/Apps color).
local SKY = Color3.fromRGB(14, 165, 233)
local SKY_DARK = Color3.fromRGB(3, 105, 161)
local SKY_LIGHT = Color3.fromRGB(224, 242, 254)
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local TOUCH = 44 -- smallest touch target, in phone points

local MessagesApp = {}

local ctx: { [string]: any } = {}
local box: Inbox.Box = Inbox.empty()
local loaded = false
local thread: string? = nil -- the conversation on screen (a sender id), or the list

local function make(...)
	return ctx.make(...)
end

local function text(props)
	return ctx.text(props)
end

local function corner(r: number)
	return ctx.corner(r)
end

local function npcOf(id: string): any
	return (NPCs :: any)[id]
end

local function nameOf(id: string): string
	local npc = npcOf(id)
	return if npc then npc.displayName else id
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

----------------------------------------------------------------------------------------------------
-- Talking to the server
----------------------------------------------------------------------------------------------------

local function refreshBadge()
	ctx.setBadge(Inbox.unread(box))
end

-- Takes the server's view; returns how many new unread messages arrived.
local function setView(raw: unknown): number
	if type(raw) ~= "table" or type((raw :: any).list) ~= "table" then
		return 0
	end
	local before = {}
	for _, m in box.List do
		before[m.Id] = true
	end
	box = Inbox.clean({ List = (raw :: any).list, NextId = 1 }, Messages)
	local fresh = 0
	for _, m in box.List do
		if not before[m.Id] and not m.Read then
			fresh += 1
		end
	end
	local first = not loaded
	loaded = true
	refreshBadge()
	return if first then 0 else fresh
end

local function markRead(from: string)
	if Inbox.markRead(box, from) > 0 then
		refreshBadge()
		task.spawn(function()
			Net.func("MessageAction"):InvokeServer("Read", from)
		end)
	end
end

----------------------------------------------------------------------------------------------------
-- Buttons on messages
----------------------------------------------------------------------------------------------------

-- Where an instance is: a part's position, or a model's pivot.
local function positionOf(node: Instance?): Vector3?
	if node and node:IsA("BasePart") then
		return node.Position
	elseif node and node:IsA("Model") then
		return node:GetPivot().Position
	end
	return nil
end

local function placeTarget(id: string): (Vector3?, string?, number?)
	local place = (Messages.PLACES :: any)[id]
	if not place then
		-- (D5) a shop with no PLACES entry: its sender entry's path (default MainStreet[place])
		local path, name = MessagesView.shopPath(Messages.SHOPS :: any, id)
		local node: Instance? = if path then Workspace else nil
		for _, step in path or {} do
			node = node and node:FindFirstChild(step)
		end
		local at = positionOf(node)
		if at then
			return at, name, 10
		end
		return nil
	end
	if place.at then
		return Vector3.new(place.at[1], place.at[2], place.at[3]), place.name, place.radius
	end
	local node: Instance? = Workspace
	for _, name in place.path or {} do
		node = node and node:FindFirstChild(name)
	end
	if node and node:IsA("BasePart") then
		return node.Position, place.name, place.radius
	end
	return nil
end

local function press(b: Inbox.Button)
	if b.Kind == "OpenApp" and Messages.BUTTON_APPS[b.Target] then
		ctx.openApp(b.Target)
	elseif b.Kind == "Contact" then
		ctx.openApp("Contacts")
	elseif b.Kind == "Product" then
		local item = Items.get(b.Target)
		if item then
			ctx.openShop(item.category, item.id)
		else
			ctx.openShop()
		end
	elseif b.Kind == "Directions" then
		local at, name, radius = placeTarget(b.Target)
		if not at then
			ctx.showToast("Couldn't find that place")
			return
		end
		NavigationController.setDirections(at, name, radius)
		if NavigationController.guiding() then
			-- the job's (or the run's) way comes first; these show once it's done
			ctx.showToast("Directions saved for after your job")
		else
			ctx.showToast(`Follow the gold trail to {name}`)
			task.delay(0.6, ctx.close)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Screens
----------------------------------------------------------------------------------------------------

local function emptyState(body: Instance)
	local f = make("Frame", {
		Name = "Empty",
		LayoutOrder = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		Parent = body,
	}, {
		corner(14),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			PaddingTop = UDim.new(0, 18),
			PaddingBottom = UDim.new(0, 18),
		}),
		make("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
	})
	text({ LayoutOrder = 1, Size = UDim2.fromOffset(60, 44), Text = "💬", TextSize = 36, Parent = f })
	text({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 20),
		Text = if loaded then "No messages yet" else "Loading…",
		TextColor3 = C.Navy,
		TextSize = 16,
		Parent = f,
	})
	text({
		LayoutOrder = 3,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = MessagesView.emptyText(MessagesView.reached(Districts, player:GetAttribute("Level") or 1)),
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		TextWrapped = true,
		Parent = f,
	})
end

-- One conversation in the list: portrait, name, the latest message, when, and unread.
local function threadRow(body: Instance, order: number, from: string, latest: Inbox.Message, unread: number)
	local row = make("TextButton", {
		Name = from,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 68),
		BackgroundColor3 = C.White,
		AutoButtonColor = true,
		Text = "",
		Parent = body,
	}, {
		corner(14),
		make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12) }),
	})
	local npc = npcOf(from)
	if npc then
		ctx.portrait(row, npc, 46, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) })
	end
	local left = 56
	local bold = unread > 0
	text({
		Name = "Name",
		Position = UDim2.fromOffset(left, 9),
		Size = UDim2.new(1, -left - 64, 0, 18),
		Text = nameOf(from),
		TextColor3 = C.Navy,
		Font = if bold then Theme.Fonts.Heavy else Theme.Fonts.Bold,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	text({
		Name = "When",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 10),
		Size = UDim2.fromOffset(62, 16),
		Text = Format.ago(now() - latest.At),
		TextColor3 = if bold then SKY_DARK else INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
	text({
		Name = "Preview",
		Position = UDim2.fromOffset(left, 28),
		Size = UDim2.new(1, -left - (if bold then 30 else 4), 0, 32),
		Text = latest.Text,
		TextColor3 = if bold then C.Navy else INK_MUTED,
		Font = if bold then Theme.Fonts.Bold else Theme.Fonts.Medium,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if bold then
		local dot = text({
			Name = "Unread",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0, 44),
			Size = UDim2.fromOffset(22, 22),
			BackgroundTransparency = 0,
			BackgroundColor3 = SKY,
			Text = tostring(unread),
			TextColor3 = C.White,
			TextSize = 12,
			Parent = row,
		})
		make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = dot })
	end
	row.Activated:Connect(function()
		thread = from
		markRead(from)
		ctx.renderApp()
		ctx.scrollTop()
	end)
end

local function listScreen(body: Instance)
	if #box.List == 0 then
		emptyState(body)
		return
	end
	local unreadBy = Inbox.unreadBy(box)
	local total = Inbox.unread(box)
	-- the header: how many unread, and Mark all as read
	local head = make("Frame", {
		Name = "Head",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundTransparency = 1,
		Parent = body,
	})
	text({
		Size = UDim2.new(1, -140, 1, 0),
		Text = if total > 0 then `{total} UNREAD` else "ALL READ",
		TextColor3 = INK_MUTED,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = head,
	})
	if total > 0 then
		local all = make("TextButton", {
			Name = "MarkAllRead",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(136, 36),
			BackgroundColor3 = SKY_LIGHT,
			Text = "Mark all as read",
			TextColor3 = SKY_DARK,
			Font = Theme.Fonts.Bold,
			TextSize = 13,
			Parent = head,
		}, { corner(18) })
		all.Activated:Connect(function()
			if Inbox.markAllRead(box) > 0 then
				refreshBadge()
				ctx.renderApp()
				task.spawn(function()
					Net.func("MessageAction"):InvokeServer("ReadAll")
				end)
			end
		end)
	end
	local latestBy: { [string]: Inbox.Message } = {}
	for _, m in box.List do
		if not latestBy[m.From] then
			latestBy[m.From] = m
		end
	end
	for i, from in Inbox.threads(box) do
		threadRow(body, i + 1, from, latestBy[from], unreadBy[from] or 0)
	end
end

-- One message in a conversation: what kind, when, the words, and its button.
local function bubble(body: Instance, order: number, m: Inbox.Message)
	local f = make("Frame", {
		Name = `Message{m.Id}`,
		LayoutOrder = order,
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		Parent = body,
	}, {
		corner(14),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 9),
			PaddingBottom = UDim.new(0, 10),
		}),
		make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local kind = (Messages.KINDS :: any)[m.Kind]
	text({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 14),
		Text = string.upper(if kind then kind.name else m.Kind) .. "  ·  " .. Format.ago(now() - m.At),
		TextColor3 = SKY_DARK,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = f,
	})
	text({
		LayoutOrder = 2,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = m.Text,
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Medium,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = f,
	})
	local b = m.Button
	if b then
		local button = make("TextButton", {
			Name = "Action",
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, TOUCH),
			BackgroundColor3 = C.White,
			Text = (if b.Kind == "Directions" then "📍  " else "") .. b.Label,
			TextColor3 = SKY_DARK,
			Font = Theme.Fonts.Bold,
			TextSize = 14,
			Parent = f,
		}, { corner(12) })
		make("UIStroke", {
			Color = SKY,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = button,
		})
		button.Activated:Connect(function()
			press(b)
		end)
	end
end

local function threadScreen(body: Instance, from: string)
	local npc = npcOf(from)
	-- who it is
	local head = make("Frame", {
		Name = "Sender",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 62),
		BackgroundColor3 = SKY_LIGHT,
		Parent = body,
	}, {
		corner(14),
		make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 12) }),
	})
	if npc then
		ctx.portrait(head, npc, 44, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) })
	end
	text({
		Position = UDim2.fromOffset(54, 11),
		Size = UDim2.new(1, -54, 0, 20),
		Text = nameOf(from),
		TextColor3 = C.Navy,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = head,
	})
	text({
		Position = UDim2.fromOffset(54, 32),
		Size = UDim2.new(1, -54, 0, 16),
		Text = if npc then npc.place else "",
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = head,
	})
	-- their messages, newest first (like the list)
	local order = 2
	for _, m in box.List do
		if m.From == from then
			bubble(body, order, m)
			order += 1
		end
	end
	text({
		LayoutOrder = order + 1,
		Size = UDim2.new(1, 0, 0, 30),
		Text = MessagesView.footer(Districts.districtOf(npc and npc.district)),
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = body,
	})
end

MessagesApp.screens = {
	Messages = function(body: Instance)
		if thread then
			-- a message that came in while the conversation is open is read at once
			markRead(thread)
			threadScreen(body, thread)
		else
			listScreen(body)
		end
	end,
}

-- The phone's Back: from a conversation to the list.
function MessagesApp.back(appId: string?): boolean
	if appId == "Messages" and thread then
		thread = nil
		return true
	end
	return false
end

-- Opening the app starts on the list.
function MessagesApp.reset()
	thread = nil
end

function MessagesApp.init(context: { [string]: any })
	ctx = context
	Net.event("MessagesUpdate").OnClientEvent:Connect(function(raw: unknown)
		local fresh = setView(raw)
		if ctx.appId() == "Messages" then
			ctx.renderApp()
		elseif fresh > 0 and Messages.NOTIFY.phoneToast and ctx.isOpen() then
			-- a quiet note on the phone only (no sound, no pop-up over the game)
			local latest = box.List[1]
			ctx.showToast(`💬  New message from {if latest then nameOf(latest.From) else Districts.HOME}`)
		end
	end)
	task.spawn(function()
		local ok, view = pcall(function()
			return Net.func("GetMessages"):InvokeServer()
		end)
		if ok and view and not loaded then
			setView(view)
			if ctx.appId() == "Messages" then
				ctx.renderApp()
			end
		end
	end)
end

return MessagesApp
