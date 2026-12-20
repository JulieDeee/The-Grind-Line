-- The player's in-game smartphone: home screen (clock, bank widget, app grid, dock) and simple app
-- screens. Apps come from Config/Apps; locked apps show the level that unlocks them.
--
-- Desktop: the phone peeks up at the bottom-right corner. Press P or click it to raise it; P, the
--   home bar, or dragging the top edge down lowers it again. The game keeps running behind it.
-- Touch:   a phone button sits above the jump button. Tapping it slides the phone up to full
--   height; swipe down on the top edge or tap the home bar to put it away.
-- Milestone 7B (docs/gameplay/PHONE_ORIENTATION_PLAN.md): on a touch phone the open phone follows
--   the device upright and then fills the screen (Portrait), and sideways it can be made bigger
--   (Expanded, the "Bigger phone" chip). One phone, one state: PhoneLayout picks the frame and scale.
--
-- Apps (7B): build into the app view (`ui.appBody`) at whatever width it has: Scale widths,
-- automatic heights, the list scrolls. Never assume the phone's height. Then an app works in every
-- layout, and the future ones (Business, the Contract Marketplace) will too.
--
-- Other controllers can use PhoneController.Open(appId?), .Close(), .IsOpen() and
-- .SetBadge(appId, count) (e.g. the Grind Line app for incoming calls, Day 4).

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local TextService = game:GetService("TextService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Ambience = require(ReplicatedStorage.Shared.Config.Ambience)
local Apps = require(ReplicatedStorage.Shared.Config.Apps)
local Calls = require(ReplicatedStorage.Shared.Config.Calls)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)
local Dialogue = require(ReplicatedStorage.Shared.Util.Dialogue)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local Net = require(ReplicatedStorage.Shared.Net)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local PhoneLayout = require(ReplicatedStorage.Shared.Util.PhoneLayout)
local Theme = require(ReplicatedStorage.Shared.Theme)
local ShopApps = require(script.Parent.ShopApps)
local CommunityApp = require(script.Parent.CommunityApp)
local PeopleApp = require(script.Parent.PeopleApp)
local GarageApp = require(script.Parent.GarageApp)
local HomeApp = require(script.Parent.HomeApp)
local MessagesApp = require(script.Parent.MessagesApp)
local SkillsApp = require(script.Parent.SkillsApp)
local WallpaperApp = require(script.Parent.WallpaperApp)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local HomeController = require(script.Parent.HomeController)
local Badges = require(script.Parent.Parent.Phone.Badges)

local player = Players.LocalPlayer
local C = Theme.Colors

local PhoneController = {}

-- The phone is laid out at a design size, then scaled to the screen with a UIScale. Which size and
-- scale (desktop, a tablet, a phone sideways, upright or made bigger) is PhoneLayout's choice (7B).
local W, H = PhoneLayout.W, PhoneLayout.H
local BEZEL = 12
local RAIL = PhoneLayout.RAIL
local RELAYOUT_DELAY = 0.15 -- (7B) a turning screen settles before the phone lays out again

local PEEK = 150 -- how much of the phone shows at the screen edge while it's down (desktop)
local MARGIN = 16
local DISMISS_DRAG = 90 -- dragging the top edge down this far puts the phone away
local SLIDE = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local BODY = Color3.fromRGB(11, 19, 32)
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local WEEKDAYS = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" }

local state = {
	open = false,
	touch = false,
	scale = 1,
	h = H, -- current phone height (design px)
	appId = nil :: string?,
	layout = PhoneLayout.choose(false, 1280, 720, false),
	-- (7B) raised by an incoming call: it never turns the screen upright by itself
	auto = false,
	stale = false, -- (2026-12-14) the open app needs redrawing when the phone comes up
	-- (7B) saved settings: follow the device upright while the phone is open ("Rotate to portrait"),
	-- and the bigger sideways phone
	rotate = true,
	expanded = false,
}
-- (7B) Is the full-screen phone up (upright, or the expanded sideways phone)? Notices that would
-- show behind it (the level-up card, achievements) wait until it goes down.
local fullScreen = false
local fullScreenChanged = Instance.new("BindableEvent")
local ui: { [string]: any } = {}
local clockLabels: { TextLabel } = {}
-- Vibrate mode: calls buzz the phone instead of playing the ringtone. Saved with the player's data
-- (the "Vibrate" attribute); changed from the switch on the side of the phone or the bell at the top.
local vibrate = false
local ringModeIcons: { TextButton } = {}
local toggleVibrate: () -> () -- set below, once the pieces it uses exist
local badges: { [string]: number } = {}
-- New things an app holds since the last level-up (UnlockService): a dot on the app's badge (a
-- number shows only for things waiting; P12.2 decision 5, Phone/Badges), cleared when it's opened.
local unlockBadges: { [string]: number } = {}

-- Bank payments from the server, newest first (see EconomyService).
type Payment = { amount: number, reason: string, time: number }
local payments: { Payment } = {}

-- Job calls from the server (see CallService): the ringing call, the accepted job, recent calls.
type CallInfo = Calls.CallInfo
local calls: Calls.CallState = { recent = {} }
local seenMissed: { [string]: boolean } = {} -- missed calls the player has looked at

-- The player's Contacts from the server (see ContactService): customers they've met.
type ContactRecord = {
	jobsDone: number,
	byJob: { [string]: number },
	lastJob: string?,
	lastJobAt: number?,
	metAt: number?,
	earned: number,
}
local contacts: { [string]: ContactRecord } = {}
local ring = { id = nil :: string?, autoOpened = false } -- the call on screen right now

-- The Grind Line app's badge counts missed calls that still need the player (Phone/Badges): not
-- looked at, not called back, and not followed by an answered call from the same customer.
local function refreshCallBadge()
	local n = Badges.missed(calls.recent, seenMissed)
	if (badges.GrindLine or 0) ~= n then
		PhoneController.SetBadge("GrindLine", n)
	end
end

local function markCallsSeen()
	for _, c in calls.recent do
		if c.status == "Missed" then
			seenMissed[c.id] = true
		end
	end
	refreshCallBadge()
end

----------------------------------------------------------------------------------------------------
-- Small UI helpers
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
	if props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function corner(radius: number): UICorner
	return make("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function text(props: { [string]: any }): TextLabel
	local base: { [string]: any } = {
		BackgroundTransparency = 1,
		TextColor3 = C.White,
		Font = Theme.Fonts.Bold,
		TextSize = 14,
	}
	for k, v in props do
		base[k] = v
	end
	return make("TextLabel", base)
end

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function level(): number
	return player:GetAttribute("Level") or 1
end

local function stars(): number
	return player:GetAttribute("Stars") or 0
end

----------------------------------------------------------------------------------------------------
-- Pieces shared by the home screen and app screens
----------------------------------------------------------------------------------------------------

local statusBars: { Frame } = {}
local notches: { Frame } = {} -- (7B) a full-screen phone draws none (the real phone has its own)

local function statusBar(parent: Instance, color: Color3): Frame
	local bar = make("Frame", {
		Name = "StatusBar",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Parent = parent,
	})
	parent = bar
	local clock = text({
		Name = "Time",
		Position = UDim2.fromOffset(24, 10),
		Size = UDim2.fromOffset(60, 20),
		Text = "",
		TextColor3 = color,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
	table.insert(clockLabels, clock)
	-- Bell / vibrate icon: tap to switch.
	local mode = make("TextButton", {
		Name = "RingMode",
		Position = UDim2.fromOffset(56, 2),
		Size = UDim2.fromOffset(36, 36),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = if vibrate then "📳" else "🔔",
		TextColor3 = color,
		TextSize = 13,
		Font = Theme.Fonts.Medium,
		Parent = parent,
	})
	mode.Activated:Connect(function()
		toggleVibrate()
	end)
	table.insert(ringModeIcons, mode)
	text({
		Name = "Signal",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -22, 0, 10),
		Size = UDim2.fromOffset(80, 20),
		Text = "5G  100%",
		TextColor3 = color,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = parent,
	})
	-- Notch
	table.insert(
		notches,
		make("Frame", {
			Name = "Notch",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 8),
			Size = UDim2.fromOffset(90, 22),
			BackgroundColor3 = BODY,
			Parent = parent,
		}, { corner(11) })
	)
	table.insert(statusBars, bar)
	return bar
end

-- Thin bar at the bottom of the screen. Tap: leave the app, or put the phone away from home.
local function homeBar(parent: Instance, color: Color3, onTap: () -> ()): TextButton
	local hit = make("TextButton", {
		Name = "HomeBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -2),
		Size = UDim2.fromOffset(150, 26),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 5,
		Parent = parent,
	})
	make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(110, 5),
		BackgroundColor3 = color,
		BackgroundTransparency = 0.25,
		ZIndex = 5,
		Parent = hit,
	}, { corner(3) })
	hit.Activated:Connect(onTap)
	return hit
end

-- An app's badge (P12.2 decision 5, Phone/Badges): a number for things waiting ("9+" above nine),
-- a dot for something newly unlocked, nothing otherwise.
local function badgeDot(parent: Instance, waiting: number, unlocks: number)
	local kind, label = Badges.look(waiting, unlocks)
	if kind == "None" then
		return
	end
	local dot = kind == "Dot"
	make("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -4, 0, 4),
		Size = UDim2.fromOffset(if dot then 12 else 20, if dot then 12 else 20),
		BackgroundColor3 = C.Danger,
		ZIndex = 4,
		Parent = parent,
	}, {
		corner(if dot then 6 else 10),
		if dot
			then nil
			else text({
				Size = UDim2.fromScale(1, 1),
				Text = label,
				TextSize = 12,
				ZIndex = 4,
			}),
	})
end

----------------------------------------------------------------------------------------------------
-- App screens (light background, header with a back button)
----------------------------------------------------------------------------------------------------

local function card(parent: Instance, order: number, title: string, subtitle: string?)
	local f = make("Frame", {
		Name = "Card",
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		Parent = parent,
	}, {
		corner(14),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
		}),
		make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	text({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = title,
		TextColor3 = C.Navy,
		TextSize = 15,
		TextWrapped = true, -- (7B) a long title takes two lines rather than being cut off
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = f,
	})
	if subtitle then
		text({
			LayoutOrder = 2,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = subtitle,
			TextColor3 = INK_MUTED,
			Font = Theme.Fonts.Medium,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = f,
		})
	end
	return f
end

local function sectionTitle(parent: Instance, order: number, title: string)
	text({
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 18),
		Text = string.upper(title),
		TextColor3 = INK_MUTED,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = parent,
	})
end

-- One Bank payment: what it was for and when on the left, the amount on the right.
-- Reasons look like "Job: Lawn Mowing"; the part before the colon goes under the name.
local function paymentRow(parent: Instance, order: number, payment: Payment, now: number)
	local kind, detail = string.match(payment.reason, "^([^:]+):%s*(.+)$")
	local when = Format.ago(now - payment.time)
	local title = detail or payment.reason
	-- Long names (a purchase: "Hartwell Pro Pressure Washer") get two lines instead of being cut.
	local twoLines = #title > 20
	local row = make("Frame", {
		Name = "Payment",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, if twoLines then 68 else 52),
		BackgroundColor3 = C.White,
		Parent = parent,
	}, {
		corner(14),
		make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12) }),
	})
	text({
		Position = UDim2.fromOffset(0, 9),
		Size = UDim2.new(1, -84, 0, if twoLines then 34 else 18),
		Text = title,
		TextColor3 = C.Navy,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = twoLines,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	text({
		Position = UDim2.fromOffset(0, if twoLines then 44 else 28),
		Size = UDim2.new(1, -84, 0, 14),
		Text = if kind then `{kind} · {when}` else when,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = row,
	})
	local deposit = payment.amount > 0
	text({
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromOffset(80, 20),
		Text = (if deposit then "+" else "-") .. Format.cash(math.abs(payment.amount)),
		TextColor3 = if deposit then C.EmeraldDark else C.Navy,
		Font = Theme.Fonts.Heavy,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
end

-- Dark card with a gold title (current job, reputation).
local function darkCard(parent: Instance, order: number, title: string, subtitle: string): Frame
	local c = card(parent, order, title, subtitle)
	c.BackgroundColor3 = C.Navy
	for _, child in c:GetChildren() do
		if child:IsA("TextLabel") then
			child.TextColor3 = if child.LayoutOrder == 1 then C.Gold else C.OffWhite
		end
	end
	return c
end

-- Customer portraits: their picture (Config/NPCs `portrait`) once it's in, until then their
-- initials on a soft color.
local PORTRAIT_COLORS = {
	Color3.fromRGB(253, 226, 200),
	Color3.fromRGB(204, 228, 250),
	Color3.fromRGB(226, 216, 250),
	Color3.fromRGB(214, 240, 222),
}

local function initials(name: string): string
	local out = ""
	for word in string.gmatch(name, "%S+") do
		if not string.find(word, ".", 1, true) then -- skip "Mrs." and "Mr."
			out ..= string.sub(word, 1, 1)
		end
	end
	return string.upper(string.sub(out, 1, 2))
end

local function portraitColor(npcId: string): Color3
	local sum = 0
	for i = 1, #npcId do
		sum += string.byte(npcId, i)
	end
	return PORTRAIT_COLORS[sum % #PORTRAIT_COLORS + 1]
end

-- A round portrait of `npc`, `size` pixels across.
local function portrait(
	parent: Instance,
	npc: NPCs.NPCDef,
	size: number,
	props: { [string]: any }?
): TextLabel
	local face = text({
		Name = "Portrait",
		Size = UDim2.fromOffset(size, size),
		BackgroundTransparency = 0,
		BackgroundColor3 = portraitColor(npc.id),
		Text = initials(npc.displayName),
		TextColor3 = C.Navy,
		TextSize = math.floor(size * 0.36),
		Parent = parent,
	})
	make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = face })
	if npc.portrait and npc.portrait ~= "" then
		face.Text = ""
		make("ImageLabel", {
			Name = "Photo",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = npc.portrait,
			ScaleType = Enum.ScaleType.Crop,
			Parent = face,
		}, { make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
	end
	for key, value in props or {} do
		(face :: any)[key] = value
	end
	return face
end

-- One contact: portrait, name and where they are; the work done for them underneath; what
-- they've paid on the right.
local TIER_LABEL = { first = "New customer", returning = "Returning", regular = "Regular" }
local function contactRow(
	parent: Instance,
	order: number,
	npc: NPCs.NPCDef,
	record: ContactRecord,
	now: number
)
	local row = make("Frame", {
		Name = "Contact",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 68),
		AutomaticSize = Enum.AutomaticSize.Y, -- (7B) taller when a line wraps
		BackgroundColor3 = C.White,
		Parent = parent,
	}, {
		corner(14),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 8),
		}),
	})
	-- (7B) name, place and history stack, wrapping rather than being cut off
	local column = make("Frame", {
		Name = "Text",
		Position = UDim2.fromOffset(56, 8),
		Size = UDim2.new(1, -56 - 70, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = row,
	}, { make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }) })
	portrait(row, npc, 46, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) })
	text({
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 18),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = npc.displayName,
		TextColor3 = C.Navy,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = column,
	})
	text({
		LayoutOrder = 2,
		Size = UDim2.new(1, 0, 0, 15),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = npc.place,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = column,
	})
	local lastJob = record.lastJob and Jobs[record.lastJob]
	local history = if record.jobsDone == 0
		then "No jobs done yet"
		else `{record.jobsDone} job{if record.jobsDone == 1 then "" else "s"}` .. (if lastJob
				and record.lastJobAt
			then `  ·  {lastJob.displayName}, {string.lower(Format.ago(now - record.lastJobAt))}`
			else "")
	text({
		LayoutOrder = 3,
		Size = UDim2.new(1, 0, 0, 15),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = history,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = column,
	})
	local tier = Dialogue.tierFor(record.jobsDone)
	text({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 9),
		Size = UDim2.fromOffset(70, 16),
		Text = TIER_LABEL[tier],
		TextColor3 = if tier == "regular" then C.EmeraldDark else INK_MUTED,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
	if record.earned > 0 then
		text({
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 0, 0, 25),
			Size = UDim2.fromOffset(70, 16),
			Text = Format.cash(record.earned),
			TextColor3 = C.EmeraldDark,
			Font = Theme.Fonts.Heavy,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = row,
		})
	end
end

-- One recent call: who and when on the left; "Call back" (missed or declined) or the pay on the right.
local function callRow(parent: Instance, order: number, call: CallInfo, now: number, busy: boolean)
	local npc, job = NPCs[call.npcId], Jobs[call.jobId]
	if not npc or not job then
		return
	end
	local row = make("Frame", {
		Name = "Call",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundColor3 = C.White,
		Parent = parent,
	}, {
		corner(14),
		make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 10) }),
	})
	text({
		Position = UDim2.fromOffset(0, 9),
		Size = UDim2.new(1, -96, 0, 18),
		Text = npc.displayName,
		TextColor3 = if call.status == "Missed" then C.Danger else C.Navy,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	text({
		Position = UDim2.fromOffset(0, 28),
		Size = UDim2.new(1, -96, 0, 14),
		Text = `{Calls.statusLabel(call.status)} · {Format.ago(now - call.time)}`,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if Calls.canCallBack(call) and not busy then
		local button = make("TextButton", {
			Name = "CallBack",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(98, 34),
			BackgroundColor3 = C.Emerald,
			Text = "📞 Call back",
			TextColor3 = C.White,
			Font = Theme.Fonts.Bold,
			TextSize = 12,
			Parent = row,
		}, { corner(17) })
		button.Activated:Connect(function()
			button.Active = false
			button.Text = "Calling…"
			Net.event("CallAction"):FireServer("CallBack", call.id)
		end)
	else
		text({
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.fromScale(1, 0.5),
			Size = UDim2.fromOffset(80, 20),
			Text = Format.cash((DogWalks.terms(job, if call.pack then #call.pack else call.packages))),
			TextColor3 = if call.status == "Finished" then C.EmeraldDark else INK_MUTED,
			Font = Theme.Fonts.Heavy,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Right,
			Parent = row,
		})
	end
end

-- Defined further down (the duty switch uses them).
local showToast: (message: string, now: boolean?) -> ()
local renderApp: () -> ()

-- On duty / off duty: a card with a switch at the top of the Grind Line app. Off duty, no calls
-- ring (CallService); a job already taken carries on.
local function dutyCard(parent: Instance, order: number)
	local off = calls.offDuty == true
	local c = card(
		parent,
		order,
		if off then "Off duty" else "On duty",
		if calls.paused
			then `Calls paused while you're at the {calls.paused}. They come back when it ends or you leave.`
			elseif off then "No new calls until you switch back on. A job you have taken carries on."
			else "Customers can call you with jobs. Switch off to take a break."
	)
	for _, child in c:GetChildren() do
		if child:IsA("TextLabel") then
			child.Size = UDim2.new(1, -58, child.Size.Y.Scale, child.Size.Y.Offset)
		end
		if child:IsA("TextLabel") and child.LayoutOrder == 1 then
			child.TextColor3 = if off then INK_MUTED else C.EmeraldDark
		end
	end
	-- The card stacks its text in a list; the switch rides on a zero-height row at the top, so it
	-- sits on the right beside the text.
	local row = make("Frame", {
		Name = "SwitchRow",
		LayoutOrder = 0,
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		Parent = c,
	})
	local switch = make("TextButton", {
		Name = "DutySwitch",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 6),
		Size = UDim2.fromOffset(56, 32),
		BackgroundColor3 = if off then Color3.fromRGB(196, 204, 216) else C.Emerald,
		AutoButtonColor = false,
		Text = "",
		Parent = row,
	}, { corner(16) })
	make("Frame", {
		Name = "Knob",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(if off then 0 else 1, if off then 16 else -16, 0.5, 0),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = C.White,
		Parent = switch,
	}, { corner(13) })
	switch.Activated:Connect(function()
		local goingOff = not (calls.offDuty == true)
		calls.offDuty = goingOff
		Net.event("CallAction"):FireServer("Duty", if goingOff then "Off" else "On")
		showToast(if goingOff then "Off duty: no new calls" else "On duty: customers can call you")
		renderApp()
	end)
end

-- (Preferred Work, approved 2026-12-13) an optional card under the duty switch: any available
-- work (the default) or one of the seven skills. About half of calls then lean to that skill
-- (CallService, Calls.focusFor); a training course comes first. Free to change at any time; saved.
local function preferredCard(parent: Instance, order: number)
	local chosen: any = nil
	for _, skill in Skills.LIST do
		if skill.id == calls.preferred then
			chosen = skill
		end
	end
	local c = card(
		parent,
		order,
		if chosen then `Preferred work: {chosen.icon} {chosen.name}` else "Preferred work: any",
		if chosen and chosen.id == "CustomerService"
			then "Every job builds Customer Service, so calls stay as they are. A training course comes first."
			elseif
				chosen
			then "About half of your calls lean to this work when it's available. A training course comes first. Change it any time."
			else "Optional. Pick a skill and about half of your calls lean to it. Pay and XP don't change."
	)
	local grid = make("Frame", {
		Name = "PreferredChoices",
		LayoutOrder = 3,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = c,
	}, {
		make("UIPadding", { PaddingTop = UDim.new(0, 6) }),
		make("UIGridLayout", {
			CellSize = UDim2.new(0.5, -3, 0, 30),
			CellPadding = UDim2.fromOffset(6, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local choices = { { id = "Any", label = "Any work" } }
	for _, skill in Skills.LIST do
		-- ("Property Maintenance" doesn't fit a half-width button)
		local name = if skill.id == "PropertyMaintenance" then "Maintenance" else skill.name
		table.insert(choices, { id = skill.id, label = `{skill.icon} {name}` })
	end
	for i, choice in choices do
		local on = (calls.preferred or "Any") == choice.id
		local button = make("TextButton", {
			Name = choice.id,
			LayoutOrder = i,
			BackgroundColor3 = if on then C.Emerald else Color3.fromRGB(232, 237, 244),
			AutoButtonColor = not on,
			Text = choice.label,
			TextColor3 = if on then C.White else C.Navy,
			Font = Theme.Fonts.Bold,
			TextSize = 12,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = grid,
		}, { corner(15) })
		button.Activated:Connect(function()
			if on then
				return
			end
			calls.preferred = if choice.id == "Any" then nil else choice.id
			Net.event("CallAction"):FireServer("Prefer", choice.id)
			showToast(if choice.id == "Any" then "Preferred work: any" else `Preferred work: {choice.label}`)
			renderApp()
		end)
	end
end

local customersScreen: (body: Instance) -> ()
local APP_SCREENS: { [string]: (body: Instance) -> () } = {
	GrindLine = function(body)
		local order = 0
		local function nextOrder(): number
			order += 1
			return order
		end
		dutyCard(body, nextOrder())
		preferredCard(body, nextOrder())
		local active = calls.active
		local activeNpc, activeJob = active and NPCs[active.npcId], active and Jobs[active.jobId]
		if activeNpc and activeJob then
			sectionTitle(body, nextOrder(), "Current job")
			darkCard(
				body,
				nextOrder(),
				`{activeJob.displayName}  ·  {Format.cash(
					(DogWalks.terms(activeJob, if active.pack then #active.pack else active.packages))
				)}`,
				`{activeNpc.displayName} is expecting you at {activeNpc.place}.`
			)
		end
		sectionTitle(body, nextOrder(), "Recent calls")
		if #calls.recent == 0 then
			card(
				body,
				nextOrder(),
				"No calls yet",
				"Customers in Maplewood will call you here when they need a hand. Keep your phone handy."
			)
		else
			local now = Workspace:GetServerTimeNow()
			local busy = calls.ringing ~= nil or calls.active ~= nil
			for _, call in calls.recent do
				callRow(body, nextOrder(), call, now, busy)
			end
		end
		darkCard(
			body,
			nextOrder(),
			`Reputation  {stars()} ★`,
			"Finish jobs to earn stars. Quitting a job costs one."
		)
	end,

	Bank = function(body)
		local balance = card(body, 1, "Balance")
		text({
			LayoutOrder = 3,
			Size = UDim2.new(1, 0, 0, 40),
			Text = Format.cash(player:GetAttribute("Cash") or 0),
			TextColor3 = C.EmeraldDark,
			Font = Theme.Fonts.Heavy,
			TextSize = 34,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = balance,
		})
		sectionTitle(body, 2, "Recent activity")
		if #payments == 0 then
			card(body, 3, "No payments yet", "Money you earn from jobs will show up here.")
			return
		end
		local now = Workspace:GetServerTimeNow()
		for i, payment in payments do
			paymentRow(body, i + 2, payment, now)
		end
	end,

	Maps = function(body)
		sectionTitle(body, 1, "Maplewood")
		local places = {
			{ "Maplewood Apartments", "Your studio, unit 1A" },
			{ "Oak Ln", "Houses 12 to 18" },
			{ "Birch Ct", "Houses 3 to 9" },
			{ "Main St", "Shops" },
			{ "Maplewood Park", "Across from the apartments" },
		}
		for i, place in places do
			card(body, i + 1, place[1], place[2])
		end
		card(
			body,
			#places + 2,
			"Directions",
			"When you take a job, the way there shows up here and on your screen."
		)
	end,

	-- (Milestone 8) Customers and People tabs (PeopleApp draws the tabs and People)
	Contacts = function(body)
		PeopleApp.draw(body, customersScreen)
	end,
}

-- The Contacts app's Customers tab: the customers met so far.
function customersScreen(body: Instance)
	local list = {}
	for npcId, record in contacts do
		local npc = NPCs[npcId]
		if npc then
			table.insert(list, { npc = npc, record = record })
		end
	end
	table.sort(list, function(a, b)
		return a.npc.displayName < b.npc.displayName
	end)
	local total = 0
	for _ in NPCs do
		total += 1
	end
	sectionTitle(body, 1, `Customers  ·  {#list} of {total} met`)
	if #list == 0 then
		card(body, 2, "No contacts yet", "Customers are added here after their first call.")
		return
	end
	local now = Workspace:GetServerTimeNow()
	for i, entry in list do
		contactRow(body, i + 1, entry.npc, entry.record, now)
	end
	if #list < total then
		card(body, #list + 2, "More customers", "New customers start calling as you level up and earn stars.")
	end
end

----------------------------------------------------------------------------------------------------
-- Positioning, opening and closing
----------------------------------------------------------------------------------------------------

-- Phone position when it's up, and when it's down (peeking on desktop, off screen on touch).
local function positions(): (UDim2, UDim2)
	local s = state.scale
	if state.layout.full then
		-- (7B) the full-screen phone covers the screen's safe area
		return UDim2.fromScale(0.5, 0), UDim2.new(0.5, 0, 1, 8)
	end
	if state.touch then
		return UDim2.new(0.5, 0, 1, -(state.h * s + 8)), UDim2.new(0.5, 0, 1, 8)
	end
	return UDim2.new(1, -MARGIN, 1, -(state.h * s + MARGIN)), UDim2.new(1, -MARGIN, 1, -PEEK * s)
end

function showToast(message: string, now: boolean?)
	-- (7B) While a call rings, a notice (a new message, say) waits until the call is over rather
	-- than covering Decline and Answer; the player's own taps (the bell) still answer at once.
	if not now and ui.callView and ui.callView.Visible then
		ui.heldToast = message
		if not ui.toastWaiting then
			ui.toastWaiting = true
			task.spawn(function()
				while ui.callView.Visible do
					task.wait(0.25)
				end
				ui.toastWaiting = false
				local held = ui.heldToast
				ui.heldToast = nil
				if held then
					showToast(held)
				end
			end)
		end
		return
	end
	ui.toastText.Text = message
	ui.toast.Visible = true
	local token = {}
	ui.toastToken = token
	task.delay(2, function()
		if ui.toastToken == token then
			ui.toast.Visible = false
		end
	end)
end

local function shake(target: GuiObject)
	local home = target.Position
	for _, dx in { -5, 5, -3, 3, 0 } do
		target.Position = home + UDim2.fromOffset(dx, 0)
		task.wait(0.04)
	end
	target.Position = home
end

-- Shows the ring mode on the bell icons and the side switch.
local function refreshRingMode()
	for _, icon in ringModeIcons do
		icon.Text = if vibrate then "📳" else "🔔"
	end
	if ui.switchStripe then
		ui.switchStripe.Visible = vibrate
	end
end

toggleVibrate = function()
	vibrate = not vibrate
	refreshRingMode()
	Net.event("SetSetting"):FireServer("Vibrate", vibrate)
	showToast(if vibrate then "📳  Vibrate on: calls buzz instead of ringing" else "🔔  Ringer on", true)
	-- A call ringing right now switches too.
	if ring.id and ui.ringtone then
		local ringing = calls.ringing
		if vibrate then
			ui.ringtone:Stop()
		elseif ringing and not ringing.isCallBack and ui.ringtone.SoundId ~= "" then
			ui.ringtone:Play()
		end
	end
end

-- (7B) set below, with the layout: the screen around the phone, and the full-screen phone's buttons
local applyScreen: () -> ()
local placeControls: () -> ()
local setRotate: (on: boolean, upright: boolean) -> ()
local setExpanded: (on: boolean) -> ()
local layoutCall: (wide: boolean) -> ()

-- Raise or lower the phone. `auto`: raised by an incoming call rather than the player.
local function setOpen(open: boolean, auto: boolean?)
	if not ui.gui then
		return
	end
	if open and not state.open then
		state.auto = auto == true
	elseif open and not auto then
		state.auto = false -- the player raised it themselves
	end
	state.open = open
	applyScreen()
	-- (2026-12-14) money or stars changed while the phone was down: the open app is redrawn now
	if open and state.stale and state.appId then
		state.stale = false
		renderApp()
	end
	local openPos, closedPos = positions()
	ui.holder.Visible = true
	if ui.slide then
		ui.slide:Cancel()
	end
	local tween = TweenService:Create(ui.holder, SLIDE, { Position = if open then openPos else closedPos })
	ui.slide = tween
	tween:Play()
	if not open and state.touch then
		tween.Completed:Once(function()
			if not state.open then
				ui.holder.Visible = false
			end
		end)
	end
	ui.peekButton.Visible = not open and not state.touch
	ui.keyHint.Visible = not open and not state.touch
end

local function goHome()
	state.appId = nil
	ShopApps.reset()
	local view = ui.appView
	placeControls()
	TweenService:Create(view, SLIDE, { Position = UDim2.fromScale(1, 0) }):Play()
	task.delay(SLIDE.Time, function()
		if state.appId == nil then
			view.Visible = false
		end
	end)
end

-- (Re)draw the open app's content, e.g. after cash or stars change while it's on screen.
function renderApp()
	for _, child in ui.appBody:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local build = state.appId and APP_SCREENS[state.appId]
	if build then
		build(ui.appBody)
	elseif state.appId then
		-- An app whose screen comes in a later milestone (Messages, the Garage: Milestone 6).
		card(ui.appBody, 1, "Coming soon", "This app is being built. Check back after the next update.")
	end
end

local function openApp(id: string)
	local app = Apps.get(id)
	if not app then
		return
	end
	if not Apps.isUnlocked(app, level()) then
		showToast(`{app.name} unlocks at Level {app.unlockLevel}`)
		local tile = ui.grid:FindFirstChild(app.id)
		local icon = tile and tile:FindFirstChild("Icon")
		if icon then
			task.spawn(shake, icon)
		end
		return
	end
	state.appId = id
	ShopApps.reset()
	CommunityApp.reset()
	PeopleApp.reset()
	if id == "Garage" then
		GarageApp.reset() -- asks where the vehicles are now
	end
	if id == "Home" then
		HomeApp.reset()
	end
	MessagesApp.reset()
	SkillsApp.reset(id) -- (7.5) the Overview, with the latest history
	if id == "Wallpapers" then
		WallpaperApp.reset() -- the list, not the last picture looked at
	end
	if id == "GrindLine" then
		markCallsSeen()
	end
	if unlockBadges[id] then
		-- its new things have been seen
		unlockBadges[id] = nil
		Net.event("UnlockAction"):FireServer("Seen", id)
		PhoneController.SetBadge(id, badges[id] or 0) -- (redraws the home screen)
	end
	ui.appTitle.Text = app.name
	ui.appIcon.Text = app.icon
	ui.appIcon.BackgroundColor3 = rgb(app.color)
	renderApp()
	ui.appBody.CanvasPosition = Vector2.zero
	local view = ui.appView
	view.Position = UDim2.fromScale(1, 0)
	view.Visible = true
	placeControls()
	TweenService:Create(view, SLIDE, { Position = UDim2.fromScale(0, 0) }):Play()
end

----------------------------------------------------------------------------------------------------
-- Home screen
----------------------------------------------------------------------------------------------------

-- An app icon. Interactive icons (the dock) are buttons; grid icons are plain labels inside a
-- tile button that also covers the name, so the whole tile is easy to tap.
local function appIcon(app: Apps.AppDef, size: number, parent: Instance, interactive: boolean): GuiObject
	local unlocked = Apps.isUnlocked(app, level())
	local icon = make(if interactive then "TextButton" else "TextLabel", {
		Name = "Icon",
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = if unlocked then rgb(app.color) else C.White,
		BackgroundTransparency = if unlocked then 0 else 0.88,
		Text = if unlocked then app.icon else "🔒",
		TextSize = math.floor(size * (if unlocked then 0.48 else 0.36)),
		TextTransparency = if unlocked then 0 else 0.35,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.White,
		Parent = parent,
	}, { corner(math.floor(size * 0.29)) })
	badgeDot(icon, badges[app.id] or 0, unlockBadges[app.id] or 0)
	if interactive then
		(icon :: TextButton).Activated:Connect(function()
			openApp(app.id)
		end)
	end
	return icon
end

local function refreshHome()
	if not ui.grid then
		return
	end
	for _, child in ui.grid:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	for _, child in ui.dock:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local lv = level()
	for i, app in Apps.LIST do
		local cell = make("TextButton", {
			Name = app.id,
			LayoutOrder = i,
			BackgroundTransparency = 1,
			Text = "",
			Parent = ui.grid,
		})
		cell.Activated:Connect(function()
			openApp(app.id)
		end)
		local icon = appIcon(app, 52, cell, false)
		icon.AnchorPoint = Vector2.new(0.5, 0)
		icon.Position = UDim2.fromScale(0.5, 0)
		text({
			Position = UDim2.fromOffset(-4, 56),
			Size = UDim2.new(1, 8, 0, 28),
			Text = Apps.label(app, lv),
			TextSize = 12,
			Font = Theme.Fonts.Medium,
			TextTransparency = if Apps.isUnlocked(app, lv) then 0 else 0.45,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = cell,
		})
		if app.dock then
			local d = appIcon(app, 46, ui.dock, true)
			d.LayoutOrder = i
		end
	end
	-- The touch-screen phone button: everything waiting across the apps as one number ("9+" above
	-- nine), or a dot when only something new is unlocked (P12.2 decision 5, Phone/Badges).
	if ui.buttonBadge then
		local kind, label = Badges.total(badges, unlockBadges)
		local dot = kind == "Dot"
		ui.buttonBadge.Visible = kind ~= "None"
		ui.buttonBadge.Size = UDim2.fromOffset(if dot then 12 else 22, if dot then 12 else 22)
		ui.buttonBadgeText.Text = label
	end
end

local function refreshWidget()
	if not ui.widgetCash then
		return
	end
	ui.widgetCash.Text = Format.cash(player:GetAttribute("Cash") or 0)
	ui.widgetInfo.Text = `Level {level()}  ·  {stars()} ★`
end

local function refreshClock()
	-- The player's own local time, as a real phone shows it (Julie, 2026-12-19, L9). The game world's
	-- time of day never moves, so the clock used to read 3:36 all day.
	local now = os.date("*t")
	local t = Format.clock(now.hour * 60 + now.min)
	for _, l in clockLabels do
		l.Text = t
	end
	if ui.bigClock then
		ui.bigClock.Text = t
		ui.date.Text = `{WEEKDAYS[now.wday]}  ·  Maplewood  ·  ☀ 72°`
	end
end

----------------------------------------------------------------------------------------------------
-- Incoming calls (mockups/index.html section 7)
----------------------------------------------------------------------------------------------------

local function jobTime(seconds: number): string
	return if seconds < 120 then `{seconds} s` else `{seconds // 60} min`
end

local function gearText(job: Jobs.JobDef): string
	local item = job.requiredItem and Items.get(job.requiredItem)
	return if item then item.name else "No gear"
end

local function hideCall()
	ring.id = nil
	if ui.callView then
		ui.callView.Visible = false
		ui.ringtone:Stop()
	end
	if ui.driveCall then
		ui.driveCall.Visible = false
	end
end

-- The player tapped Answer/Accept or Decline.
local function respond(action: "Accept" | "Decline")
	local call = calls.ringing
	if not call or ring.id ~= call.id then
		return
	end
	Net.event("CallAction"):FireServer(action, call.id)
	local autoOpened = ring.autoOpened
	hideCall()
	if action == "Accept" then
		-- Put the phone away so the trail and pin to the job are in view. Opening it again shows
		-- the Grind Line app with the current job at the top.
		openApp("GrindLine")
		setOpen(false)
	elseif autoOpened and state.appId == nil then
		setOpen(false)
	end
end

-- (Vehicle Gameplay, 2026-12-18) While the player drives, a call doesn't raise the phone: the phone
-- and its chips would cover the steering and pedals, and a full-screen phone takes every touch. It
-- rings as a strip across the top of the screen instead, with Decline and Answer, and the driving
-- controls stay free. Answering works as on the phone (the pin and trail to the job come up), and
-- opening the phone shows the call as usual. DrivingController sets the player's "DrivingRole"
-- attribute on this device.
local function driving(): boolean
	return player:GetAttribute("DrivingRole") == "Driver"
end

local function buildDriveCall()
	local strip = make("Frame", {
		Name = "DriveCall",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.new(0.46, 0, 0, 64),
		BackgroundColor3 = BODY,
		Visible = false,
		Parent = ui.gui,
	}, {
		corner(18),
		make("UIStroke", { Color = C.Emerald, Thickness = 2, Transparency = 0.3 }),
		make("UISizeConstraint", { MinSize = Vector2.new(280, 64), MaxSize = Vector2.new(400, 64) }),
	})
	ui.driveCall = strip
	ui.driveFace = text({
		Name = "Face",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 10, 0.5, 0),
		Size = UDim2.fromOffset(44, 44),
		BackgroundTransparency = 0,
		Text = "",
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Heavy,
		TextSize = 18,
		Parent = strip,
	})
	make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = ui.driveFace })
	ui.driveName = text({
		Name = "Caller",
		Position = UDim2.fromOffset(62, 9),
		Size = UDim2.new(1, -176, 0, 22),
		Text = "",
		Font = Theme.Fonts.Heavy,
		TextSize = 16,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = strip,
	})
	ui.driveJob = text({
		Name = "Job",
		Position = UDim2.fromOffset(62, 33),
		Size = UDim2.new(1, -176, 0, 20),
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 14,
		TextColor3 = C.Gold,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = strip,
	})
	local function stripButton(name: string, x: number, color: Color3, icon: string, onTap: () -> ()): TextButton
		local button = make("TextButton", {
			Name = name,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, x, 0.5, 0),
			Size = UDim2.fromOffset(48, 48),
			BackgroundColor3 = color,
			Text = icon,
			TextColor3 = C.White,
			Font = Theme.Fonts.Bold,
			TextSize = 22,
			Parent = strip,
		}, { make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
		if icon == "" then
			for _, angle in { 45, -45 } do
				make("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(20, 4),
					Rotation = angle,
					BackgroundColor3 = C.White,
					Parent = button,
				}, { corner(2) })
			end
		end
		button.Activated:Connect(onTap)
		return button
	end
	stripButton("Decline", -62, C.Danger, "", function()
		respond("Decline")
	end)
	ui.driveAnswer = stripButton("Answer", -8, C.Emerald, "📞", function()
		respond("Accept")
	end)
end

local function showCall(call: CallInfo)
	local npc, job = NPCs[call.npcId], Jobs[call.jobId]
	if not npc or not job or not ui.callView then
		return
	end
	ring.id = call.id
	ui.callLabel.Text = if call.isCallBack then "ON THE LINE" else "INCOMING CALL"
	ui.callFace.Text = initials(npc.displayName)
	ui.callFace.BackgroundColor3 = portraitColor(npc.id)
	local photo = ui.callFace:FindFirstChild("Photo") :: ImageLabel?
	if npc.portrait and npc.portrait ~= "" then
		ui.callFace.Text = ""
		if not photo then
			photo = make("ImageLabel", {
				Name = "Photo",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Crop,
				Parent = ui.callFace,
			}, { make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
		end
		local image = photo :: ImageLabel
		image.Image = npc.portrait
		image.Visible = true
	elseif photo then
		photo.Visible = false
	end
	ui.callName.Text = npc.displayName
	ui.callPlace.Text = `📍 {npc.place}`
	ui.callQuote.Text = `“{if type(call.line) == "string" then call.line else ""}”`
	-- (A group dog walk: how many dogs, and the pay, XP and time for that many.)
	local dogs = if call.pack then #call.pack else nil
	-- (Milestone 7A) a delivery route: how many packages (its pay goes by them too)
	local packages = if type(call.packages) == "number" then call.packages else nil
	local pay, xp, seconds = DogWalks.terms(job, dogs or packages)
	ui.callJob.Text = if dogs
		then `{job.displayName} · {dogs} dogs`
		elseif packages then `{job.displayName} · {packages} packages`
		else job.displayName
	ui.callPay.Text = Format.cash(pay)
	ui.callStats.Text = `⚡ {xp} XP     ⏱ {jobTime(seconds)}     🧤 {gearText(job)}`
	ui.answerButton.Text = if call.isCallBack then "✓" else "📞"
	ui.answerLabel.Text = if call.isCallBack then "Accept" else "Answer"
	ui.callView.Visible = true
	layoutCall(state.layout ~= nil and state.layout.kind == "Expanded") -- (7B) room for a long job name
	if not ui.driveCall then
		buildDriveCall()
	end
	ui.driveFace.Text = ui.callFace.Text
	ui.driveFace.BackgroundColor3 = ui.callFace.BackgroundColor3
	-- (the caller's photo too, when they have one)
	local callPhoto = ui.callFace:FindFirstChild("Photo") :: ImageLabel?
	local stripPhoto = ui.driveFace:FindFirstChild("Photo") :: ImageLabel?
	if callPhoto and callPhoto.Visible then
		if not stripPhoto then
			stripPhoto = callPhoto:Clone()
			;(stripPhoto :: ImageLabel).Parent = ui.driveFace
		end
		local image = stripPhoto :: ImageLabel
		image.Image = callPhoto.Image
		image.Visible = true
	elseif stripPhoto then
		stripPhoto.Visible = false
	end
	ui.driveName.Text = npc.displayName
	ui.driveJob.Text = `{ui.callPay.Text}  ·  {ui.callJob.Text}`
	ui.driveAnswer.Text = ui.answerButton.Text
	ring.autoOpened = not state.open
	if not state.open and not driving() then
		setOpen(true, true) -- (7B) never turns the screen: answered the way the device is held
	end
	if not call.isCallBack and not vibrate and ui.ringtone.SoundId ~= "" then
		ui.ringtone.TimePosition = 0
		ui.ringtone:Play()
	end

	-- While it rings: pulsing rings round the portrait, a wiggling Answer button, and a little
	-- buzz of the whole phone every two seconds.
	local id = call.id
	task.spawn(function()
		local start = os.clock()
		while ring.id == id do
			local t = os.clock() - start
			for i, stroke in ui.callRingStrokes do
				local p = (t / 1.6 + (i - 1) * 0.5) % 1
				local s = 1 + 0.45 * p
				stroke.Parent.Size = UDim2.fromScale(s, s)
				stroke.Transparency = 0.3 + 0.7 * p
			end
			ui.answerButton.Rotation = if t % 1.2 < 0.5 then math.sin(t * 20) * 10 else 0
			ui.driveCall.Visible = driving() and not state.open
			ui.driveAnswer.Rotation = ui.answerButton.Rotation
			-- On vibrate the buzz is longer and stronger, like a real phone on silent.
			local buzz = not call.isCallBack and (if vibrate then t % 1.4 < 0.6 else t % 2 < 0.35)
			local strength = if vibrate then 4 else 3
			ui.body.Position = if buzz then UDim2.fromOffset(math.sin(t * 70) * strength, 0) else UDim2.new()
			task.wait()
		end
		for _, stroke in ui.callRingStrokes do
			stroke.Transparency = 1
		end
		ui.answerButton.Rotation = 0
		ui.driveAnswer.Rotation = 0
		ui.body.Position = UDim2.new()
	end)
end

-- New call state from the server.
local function setCalls(newState: unknown)
	if type(newState) ~= "table" then
		return
	end
	local st = newState :: any
	calls = {
		ringing = st.ringing,
		active = st.active,
		recent = if type(st.recent) == "table" then st.recent else {},
		offDuty = st.offDuty == true,
		paused = if type(st.paused) == "string" then st.paused else nil,
		preferred = if type(st.preferred) == "string" then st.preferred else nil,
	}
	local ringing = calls.ringing
	if ringing and ring.id ~= ringing.id then
		showCall(ringing)
	elseif not ringing and ring.id ~= nil then
		-- Rang out before the player answered: a missed call.
		local autoOpened = ring.autoOpened
		hideCall()
		if autoOpened and state.appId == nil then
			setOpen(false)
		end
	end
	if state.open and state.appId == "GrindLine" then
		markCallsSeen()
	else
		refreshCallBadge()
	end
	if state.appId == "GrindLine" then
		renderApp()
	end
end

local function buildCallView(screen: Instance)
	local view = make("Frame", {
		Name = "CallView",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.White,
		Visible = false,
		ZIndex = 4,
		Parent = screen,
	}, {
		make("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, C.Navy),
				ColorSequenceKeypoint.new(0.6, Color3.fromRGB(18, 58, 55)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 122, 91)),
			}),
		}),
	})
	ui.callView = view
	statusBar(view, C.White)
	ui.callLabel = text({
		Name = "Label",
		Size = UDim2.new(1, 0, 0, 16),
		Text = "INCOMING CALL",
		TextColor3 = C.Emerald,
		TextSize = 12,
		Parent = view,
	})

	-- Portrait with two rings that pulse outwards
	ui.callPortrait = make("Frame", {
		Name = "Portrait",
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Parent = view,
	})
	ui.callRingStrokes = {}
	for _ = 1, 2 do
		local ringFrame = make("Frame", {
			Name = "Ring",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Parent = ui.callPortrait,
		}, { make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
		table.insert(
			ui.callRingStrokes,
			make("UIStroke", { Color = C.Emerald, Thickness = 2, Transparency = 1, Parent = ringFrame })
		)
	end
	ui.callFace = text({
		Name = "Face",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0,
		Text = "",
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Heavy,
		Parent = ui.callPortrait,
	})
	make("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = ui.callFace })

	ui.callName = text({
		Name = "Caller",
		Size = UDim2.new(1, 0, 0, 30),
		Text = "",
		Font = Theme.Fonts.Heavy,
		TextSize = 24,
		Parent = view,
	})
	ui.callPlace = text({
		Name = "Place",
		Size = UDim2.new(1, -32, 0, 18),
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		TextWrapped = true, -- (Level 11 fix 2) a long business name takes a second line
		TextTransparency = 0.25,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = view,
	})
	ui.callQuote = text({
		Name = "Quote",
		Size = UDim2.new(1, -48, 0, 54),
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		TextWrapped = true,
		TextTransparency = 0.1,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = view,
	})

	-- Job card: name and tier tag, the pay (biggest number on screen), XP / time / gear
	ui.callCard = make("Frame", {
		Name = "JobCard",
		Size = UDim2.new(1, -32, 0, 104),
		BackgroundColor3 = C.White,
		BackgroundTransparency = 0.9,
		Parent = view,
	}, {
		corner(16),
		make("UIStroke", { Color = C.White, Transparency = 0.8, Thickness = 1 }),
	})
	ui.callJob = text({
		Position = UDim2.fromOffset(14, 10),
		Size = UDim2.new(1, -112, 0, 38),
		Text = "",
		TextSize = 15,
		TextWrapped = true, -- (7B) two lines, never cut off
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = ui.callCard,
	})
	ui.callTag = make("Frame", {
		Name = "Tag",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 10),
		Size = UDim2.fromOffset(84, 20),
		BackgroundColor3 = C.Emerald,
		BackgroundTransparency = 0.75,
		Parent = ui.callCard,
	}, {
		corner(10),
		text({ Size = UDim2.fromScale(1, 1), Text = "STANDARD", TextColor3 = C.Emerald, TextSize = 12 }),
	})
	ui.callPay = text({
		Position = UDim2.fromOffset(14, 32),
		Size = UDim2.new(1, -28, 0, 36),
		Text = "",
		TextColor3 = C.Gold,
		Font = Theme.Fonts.Heavy,
		TextSize = 32,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ui.callCard,
	})
	ui.callStats = text({
		Position = UDim2.fromOffset(14, 74),
		Size = UDim2.new(1, -28, 0, 18),
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextTransparency = 0.15,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = ui.callCard,
	})

	-- Decline and Answer
	local function callButton(
		name: string,
		x: number,
		color: Color3,
		icon: string,
		label: string,
		onTap: () -> ()
	)
		local holder = make("Frame", {
			Name = name,
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(x, 0, 1, -40),
			Size = UDim2.fromOffset(80, 92),
			BackgroundTransparency = 1,
			Parent = view,
		})
		local button = make("TextButton", {
			Name = "Button",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(64, 64),
			BackgroundColor3 = color,
			Text = icon,
			TextColor3 = C.White,
			Font = Theme.Fonts.Bold,
			TextSize = 26,
			Parent = holder,
		}, { make("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
		local caption = text({
			Position = UDim2.fromOffset(0, 70),
			Size = UDim2.new(1, 0, 0, 18),
			Text = label,
			TextSize = 13,
			Parent = holder,
		})
		if icon == "" then
			-- An X drawn from two bars (the UI font has no ✕ glyph)
			for _, angle in { 45, -45 } do
				make("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(26, 4),
					Rotation = angle,
					BackgroundColor3 = C.White,
					Parent = button,
				}, { corner(2) })
			end
		end
		button.Activated:Connect(onTap)
		return button, caption
	end
	ui.declineButton = callButton("Decline", 0.27, C.Danger, "", "Decline", function()
		respond("Decline")
	end)
	ui.answerButton, ui.answerLabel = callButton("Answer", 0.73, C.Emerald, "📞", "Answer", function()
		respond("Accept")
	end)
end

-- Places the call screen's pieces for the phone's height: tall (the full phone), short (a smaller
-- portrait; the quote goes when there's no room for it) or wide (7B: the expanded sideways phone, in
-- three columns: the caller, the job, Decline and Answer).
layoutCall = function(wide: boolean)
	-- (7B) the job's name wraps to a second line when it must; the card grows to fit it
	local width = state.layout.w
	local nameWidth = if wide then 0.37 * width - 28 else width - 32 - 112
	local nameHeight = TextService:GetTextSize(
		ui.callJob.Text,
		ui.callJob.TextSize,
		ui.callJob.Font,
		Vector2.new(math.max(nameWidth, 40), 1000)
	).Y
	local extra = if nameHeight > 22 then 16 else 0
	ui.callPay.Position = UDim2.fromOffset(14, 32 + extra)
	ui.callStats.Position = UDim2.fromOffset(14, 74 + extra)
	-- (Level 11 fix 2) The caller's place wraps to a second line when it must (the longest,
	-- "Sawyer Lumber & Building Supply, Commerce Park", needs about 320 px on one line); the quote and
	-- the job card move down by that line.
	local placeWidth = if wide then 0.36 * width - 16 else width - 32
	local placeHeight = TextService:GetTextSize(
		ui.callPlace.Text,
		ui.callPlace.TextSize,
		ui.callPlace.Font,
		Vector2.new(math.max(placeWidth, 40), 1000)
	).Y
	local placeExtra = if placeHeight > 20 then 16 else 0
	local bottom = if wide then -30 elseif state.h < 560 then -26 else -40
	if wide then
		ui.callLabel.Position = UDim2.fromOffset(0, 44)
		ui.callLabel.Size = UDim2.new(0.36, 0, 0, 16)
		ui.callPortrait.Position = UDim2.new(0.18, 0, 0, 64)
		ui.callPortrait.Size = UDim2.fromOffset(64, 64)
		ui.callFace.TextSize = 24
		ui.callName.Position = UDim2.fromOffset(0, 134)
		ui.callName.Size = UDim2.new(0.36, 0, 0, 30)
		ui.callPlace.Position = UDim2.fromOffset(8, 164)
		ui.callPlace.Size = UDim2.new(0.36, -16, 0, 18 + placeExtra)
		ui.callQuote.Visible = false
		ui.callCard.Position = UDim2.new(0.34, 0, 0, 46)
		ui.callCard.Size = UDim2.new(0.37, 0, 0, 104 + extra)
		-- (the tier tag goes, so the job's name has the card's width)
		ui.callTag.Visible = false
		ui.callJob.Size = UDim2.new(1, -28, 0, 38)
	else
		local compact = state.h < 560
		local faceSize = if compact then 64 else 96
		local top = if compact then 40 else 46
		ui.callLabel.Position = UDim2.fromOffset(0, top)
		ui.callLabel.Size = UDim2.new(1, 0, 0, 16)
		ui.callPortrait.Position = UDim2.new(0.5, 0, 0, top + 24)
		ui.callPortrait.Size = UDim2.fromOffset(faceSize, faceSize)
		ui.callFace.TextSize = if compact then 24 else 34
		local y = top + 24 + faceSize + 10
		ui.callName.Position = UDim2.fromOffset(0, y)
		ui.callName.Size = UDim2.new(1, 0, 0, 30)
		ui.callPlace.Position = UDim2.fromOffset(16, y + 30)
		ui.callPlace.Size = UDim2.new(1, -32, 0, 18 + placeExtra)
		y += placeExtra
		-- The quote goes when there's no room for it: the job card must end above Decline and
		-- Answer (92 tall, standing on `bottom`).
		local buttonsTop = state.h + bottom - 92
		local quote = (not compact or state.h >= 495) and y + 120 + 104 + extra <= buttonsTop - 6
		ui.callQuote.Visible = quote
		ui.callQuote.Position = UDim2.fromOffset(24, y + 58)
		ui.callCard.Position = UDim2.fromOffset(16, if quote then y + 120 else y + 56)
		ui.callCard.Size = UDim2.new(1, -32, 0, 104 + extra)
		ui.callTag.Visible = true
		ui.callJob.Size = UDim2.new(1, -112, 0, 38)
	end
	ui.declineButton.Parent.Position = UDim2.new(if wide then 0.79 else 0.27, 0, 1, bottom)
	ui.answerButton.Parent.Position = UDim2.new(if wide then 0.92 else 0.73, 0, 1, bottom)
end

----------------------------------------------------------------------------------------------------
-- Build
----------------------------------------------------------------------------------------------------

local function build()
	local gui = make("ScreenGui", {
		Name = "Phone",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 10,
		Enabled = false, -- shown once data has loaded
	})
	ui.gui = gui

	local holder = make("Frame", {
		Name = "Phone",
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(W, H),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	ui.holder = holder
	ui.scale = make("UIScale", { Parent = holder })

	local body = make("Frame", {
		Name = "Body",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = BODY,
		Parent = holder,
	}, {
		corner(44),
		make("UIStroke", { Color = Color3.fromRGB(43, 58, 82), Thickness = 2 }),
	})
	ui.body = body
	-- Ring/vibrate switch on the side of the phone (orange when on vibrate). Click it to switch.
	local switch = make("TextButton", {
		Name = "RingSwitch",
		Position = UDim2.fromOffset(-5, 96),
		Size = UDim2.fromOffset(8, 30),
		BackgroundColor3 = Color3.fromRGB(43, 58, 82),
		AutoButtonColor = false,
		Text = "",
		ZIndex = 0,
		Parent = body,
	}, { corner(3) })
	ui.switchStripe = make("Frame", {
		Name = "Stripe",
		Position = UDim2.fromOffset(1, 9),
		Size = UDim2.fromOffset(4, 12),
		BackgroundColor3 = Color3.fromRGB(249, 115, 22),
		Visible = vibrate,
		Parent = switch,
	}, { corner(2) })
	ui.ringSwitch = switch
	switch.Activated:Connect(function()
		toggleVibrate()
		shake(ui.body)
	end)
	ui.ringtone = make("Sound", {
		Name = "Ringtone",
		SoundId = Sounds.Ringtone,
		Looped = true,
		Volume = 0.5,
		Parent = gui,
	})
	ui.ringtone:AddTag(Ambience.KEEP_AUDIBLE_TAG) -- the background sounds dip while it rings

	-- The screen clips to its rounded corners (CanvasGroup), so sliding app screens stay inside.
	local screen = make("CanvasGroup", {
		Name = "Screen",
		Position = UDim2.fromOffset(BEZEL, BEZEL),
		Size = UDim2.new(1, -BEZEL * 2, 1, -BEZEL * 2),
		BackgroundColor3 = C.White,
		Parent = body,
	}, { corner(34) })
	ui.screen = screen

	-- Home: wallpaper
	local home = make("Frame", {
		Name = "Home",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.White,
		Parent = screen,
	}, {
		make("UIGradient", {
			Rotation = 70,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(31, 209, 155)),
				ColorSequenceKeypoint.new(0.35, Color3.fromRGB(14, 122, 91)),
				ColorSequenceKeypoint.new(0.8, C.Navy),
				ColorSequenceKeypoint.new(1, C.Navy),
			}),
		}),
	})
	-- (2026-12-13) the wallpaper in use (the Wallpapers app), over the green gradient, which shows
	-- while the picture loads. A soft dark shade at the top and bottom keeps the clock and the app
	-- names readable on bright pictures.
	ui.wallpaper = make("ImageLabel", {
		Name = "Wallpaper",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = WallpaperApp.currentImage(),
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 0,
		Parent = home,
	}, {
		make("Frame", {
			Name = "Shade",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			ZIndex = 0,
		}, {
			make("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.3),
					NumberSequenceKeypoint.new(0.35, 0.5),
					NumberSequenceKeypoint.new(0.75, 0.5),
					NumberSequenceKeypoint.new(1, 0.3),
				}),
			}),
		}),
	})
	ui.homeStatus = statusBar(home, C.White)
	ui.bigClock = text({
		Name = "Clock",
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 0, 62),
		Text = "",
		Font = Theme.Fonts.Regular,
		TextSize = 56,
		Parent = home,
	})
	ui.date = text({
		Name = "Date",
		Position = UDim2.fromOffset(0, 106),
		Size = UDim2.new(1, 0, 0, 18),
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		TextTransparency = 0.15,
		Parent = home,
	})

	-- Bank widget
	local widget = make("TextButton", {
		Name = "BankWidget",
		Position = UDim2.fromOffset(18, 140),
		Size = UDim2.new(1, -36, 0, 76),
		BackgroundColor3 = C.White,
		BackgroundTransparency = 0.88,
		AutoButtonColor = false,
		Text = "",
		Parent = home,
	}, { corner(18) })
	text({
		Position = UDim2.fromOffset(14, 9),
		Size = UDim2.new(1, -28, 0, 14),
		Text = "WALLET",
		TextSize = 12,
		TextTransparency = 0.25,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = widget,
	})
	ui.widgetCash = text({
		Position = UDim2.fromOffset(14, 24),
		Size = UDim2.new(1, -28, 0, 30),
		Text = "$0",
		TextColor3 = C.Gold,
		Font = Theme.Fonts.Heavy,
		TextSize = 26,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = widget,
	})
	ui.widgetInfo = text({
		Position = UDim2.fromOffset(14, 54),
		Size = UDim2.new(1, -28, 0, 14),
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		TextTransparency = 0.2,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = widget,
	})
	ui.widget = widget
	widget.Activated:Connect(function()
		openApp("Bank")
	end)

	-- App grid: 4 columns (7B: as many as fit across the expanded phone, which scrolls it). Placed
	-- by fit(); padded so the badges on the edge icons aren't clipped.
	ui.grid = make("ScrollingFrame", {
		Name = "Apps",
		Position = UDim2.fromOffset(8, 226),
		Size = UDim2.new(1, -16, 0, 288),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.White,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = home,
	}, {
		make("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 4),
			PaddingRight = UDim.new(0, 4),
		}),
		make("UIGridLayout", {
			CellSize = UDim2.fromOffset(60, 86),
			CellPadding = UDim2.fromOffset(4, 6),
			FillDirectionMaxCells = 4,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	-- Dock
	ui.dock = make("Frame", {
		Name = "Dock",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -26),
		Size = UDim2.new(1, -28, 0, 64),
		BackgroundColor3 = C.White,
		BackgroundTransparency = 0.86,
		Parent = home,
	}, {
		corner(24),
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 14),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	ui.homeBarHome = homeBar(home, C.White, function()
		setOpen(false)
	end)

	-- App view: slides in from the right over the home screen
	local appView = make("Frame", {
		Name = "AppView",
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = C.OffWhite,
		Visible = false,
		ZIndex = 2,
		Parent = screen,
	})
	ui.appView = appView
	-- (7B) the expanded sideways phone's rail: back, the app, and Smaller, home and close at its foot
	ui.rail = make("Frame", {
		Name = "Rail",
		Size = UDim2.new(0, RAIL, 1, 0),
		BackgroundColor3 = C.White,
		BorderSizePixel = 0,
		ZIndex = 0,
		Visible = false,
		Parent = appView,
	}, {
		make("Frame", {
			Name = "Edge",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0, 1, 1, 0),
			BackgroundColor3 = Color3.fromRGB(226, 231, 238),
			BorderSizePixel = 0,
			ZIndex = 0,
		}),
	})
	ui.appStatus = statusBar(appView, C.Navy)
	local back = make("TextButton", {
		Name = "Back",
		Position = UDim2.fromOffset(3, 37),
		Size = UDim2.fromOffset(44, 44),
		BackgroundTransparency = 1,
		Text = "‹",
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Bold,
		TextSize = 36,
		Parent = appView,
	})
	ui.back = back
	back.Activated:Connect(function()
		-- Shopping goes back from a product to the catalog; everything else goes home.
		if ShopApps.back(state.appId) or HomeApp.back(state.appId) or MessagesApp.back(state.appId) then
			renderApp()
		else
			goHome()
		end
	end)
	ui.appIcon = text({
		Name = "AppIcon",
		Position = UDim2.fromOffset(44, 44),
		Size = UDim2.fromOffset(30, 30),
		BackgroundTransparency = 0,
		Text = "",
		TextSize = 16,
		Parent = appView,
	})
	corner(9).Parent = ui.appIcon
	ui.appTitle = text({
		Name = "Title",
		Position = UDim2.fromOffset(82, 42),
		Size = UDim2.new(1, -96, 0, 34),
		Text = "",
		TextColor3 = C.Navy,
		Font = Theme.Fonts.Heavy,
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = appView,
	})
	ui.appBody = make("ScrollingFrame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, 86),
		Size = UDim2.new(1, 0, 1, -112),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.Muted,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Parent = appView,
	}, {
		make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
		make("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14),
			PaddingTop = UDim.new(0, 4),
			PaddingBottom = UDim.new(0, 10),
		}),
	})
	ui.homeBarApp = homeBar(appView, C.Navy, goHome)

	-- Incoming call screen, over everything else on the phone
	buildCallView(screen)

	-- (7B) The full-screen phone's own buttons, placed by placeControls(): close, "Rotate to
	-- portrait" on or off, Smaller (back to the sideways phone) and, on the expanded phone's rail,
	-- home. Over the home screen and apps, under the call screen.
	local function controlButton(name: string, width: number, label: string, onTap: () -> ()): TextButton
		local button = make("TextButton", {
			Name = name,
			Size = UDim2.fromOffset(width, 40),
			BackgroundColor3 = C.Navy,
			BackgroundTransparency = 0.1,
			Text = label,
			TextColor3 = C.White,
			Font = Theme.Fonts.Bold,
			TextSize = 14,
			Visible = false,
			ZIndex = 3,
			Parent = screen,
		}, { corner(12) })
		button.Activated:Connect(onTap)
		return button
	end
	ui.closeButton = controlButton("Close", 40, "", function()
		setOpen(false)
	end)
	for _, angle in { 45, -45 } do -- an X drawn from two bars (the UI font has no ✕ glyph)
		make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(18, 3),
			Rotation = angle,
			BackgroundColor3 = C.White,
			ZIndex = 3,
			Parent = ui.closeButton,
		}, { corner(2) })
	end
	ui.rotateButton = controlButton("Rotate", 40, "🔄", function()
		setRotate(not state.rotate, true)
	end)
	ui.rotateSlash = make("Frame", { -- crossed out while rotation is off
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(30, 3),
		Rotation = -45,
		BackgroundColor3 = C.Danger,
		ZIndex = 3,
		Parent = ui.rotateButton,
	}, { corner(2) })
	ui.sizeButton = controlButton("Smaller", 84, "Smaller", function()
		setExpanded(false)
	end)
	ui.homeButton = controlButton("Home", 40, "", goHome)
	for i = 0, 3 do -- an app grid: four small squares
		make("Frame", {
			Position = UDim2.fromOffset(11 + (i % 2) * 10, 11 + (i // 2) * 10),
			Size = UDim2.fromOffset(8, 8),
			BackgroundColor3 = C.White,
			ZIndex = 3,
			Parent = ui.homeButton,
		}, { corner(2) })
	end

	-- Toast for messages like "Messages unlocks at Level 5"
	ui.toast = make("Frame", {
		Name = "Toast",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -102),
		Size = UDim2.fromOffset(0, 32),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.Navy,
		BackgroundTransparency = 0.05,
		Visible = false,
		ZIndex = 10,
		Parent = screen,
	}, {
		corner(16),
		make("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
	})
	ui.toastText = text({
		Size = UDim2.fromScale(0, 1),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "",
		TextSize = 13,
		ZIndex = 10,
		Parent = ui.toast,
	})

	-- Drag the top edge down to put the phone away.
	local handle = make("TextButton", {
		Name = "DragHandle",
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 20,
		Parent = holder,
	})
	ui.handle = handle
	local dragStart: Vector3? = nil
	handle.InputBegan:Connect(function(input)
		if
			state.open
			and (
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			dragStart = input.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if
			dragStart
			and (
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseMovement
			)
		then
			local dy = math.max(0, input.Position.Y - dragStart.Y)
			holder.Position = (positions()) + UDim2.fromOffset(0, dy)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if
			dragStart
			and (
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			local dy = input.Position.Y - dragStart.Y
			dragStart = nil
			setOpen(dy < DISMISS_DRAG * state.scale)
		end
	end)

	-- Desktop: click the peeking phone to raise it (it lifts a little on hover).
	local peek = make("TextButton", {
		Name = "PeekButton",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 30,
		Parent = holder,
	})
	ui.peekButton = peek
	peek.Activated:Connect(function()
		setOpen(true)
	end)
	peek.MouseEnter:Connect(function()
		if not state.open then
			local _, closedPos = positions()
			TweenService
				:Create(holder, SLIDE, { Position = closedPos - UDim2.fromOffset(0, 18 * state.scale) })
				:Play()
		end
	end)
	peek.MouseLeave:Connect(function()
		if not state.open then
			local _, closedPos = positions()
			TweenService:Create(holder, SLIDE, { Position = closedPos }):Play()
		end
	end)

	-- Desktop key hint beside the peeking phone
	local hint = make("Frame", {
		Name = "KeyHint",
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(0, 30),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = C.Navy,
		BackgroundTransparency = 0.2,
		Parent = gui,
	}, {
		corner(8),
		make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 10) }),
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 7),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	ui.keyHint = hint
	make("Frame", {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(20, 20),
		BackgroundColor3 = C.White,
		Parent = hint,
	}, {
		corner(4),
		text({ Size = UDim2.fromScale(1, 1), Text = "P", TextColor3 = C.Navy, TextSize = 13 }),
	})
	text({
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 20),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = "Phone",
		TextSize = 13,
		Parent = hint,
	})

	-- Touch: phone button above the jump button (own ScreenGui so it can use full-screen
	-- coordinates, like Roblox's touch controls)
	local buttonGui = make("ScreenGui", {
		Name = "PhoneButton",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 5,
		Enabled = false,
	})
	ui.buttonGui = buttonGui
	local holderButton = make("Frame", {
		Name = "Holder",
		AnchorPoint = Vector2.new(0.5, 1),
		Size = UDim2.fromOffset(54, 58),
		BackgroundTransparency = 1,
		Parent = buttonGui,
	})
	ui.buttonHolder = holderButton
	make("Frame", {
		Name = "Lip",
		Position = UDim2.fromOffset(0, 4),
		Size = UDim2.fromOffset(54, 54),
		BackgroundColor3 = C.EmeraldDark,
		Parent = holderButton,
	}, { corner(16) })
	local phoneButton = make("TextButton", {
		Name = "Button",
		Size = UDim2.fromOffset(54, 54),
		BackgroundColor3 = C.Emerald,
		Text = "📱",
		TextSize = 26,
		Font = Theme.Fonts.Bold,
		TextColor3 = C.White,
		Parent = holderButton,
	}, { corner(16) })
	phoneButton.Activated:Connect(function()
		setOpen(not state.open)
	end)
	ui.buttonBadge = make("Frame", {
		Name = "Badge",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -2, 0, 2),
		Size = UDim2.fromOffset(22, 22),
		BackgroundColor3 = C.Danger,
		Visible = false,
		ZIndex = 2,
		Parent = phoneButton,
	}, { corner(11) })
	ui.buttonBadgeText = text({
		Size = UDim2.fromScale(1, 1),
		Text = "0",
		TextSize = 12,
		ZIndex = 2,
		Parent = ui.buttonBadge,
	})

	-- (7B) Beside the sideways phone on a touch screen: make it bigger, and rotation on or off.
	-- Screen pixels, not the phone's scale, so they're always a comfortable size to tap.
	ui.chips = make("Frame", {
		Name = "PhoneChips",
		-- (beside the bottom of the phone: clear of the HUD's cash and level pills at the top left)
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(220, 100),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = gui,
	}, {
		make("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	local function chip(order: number, label: string, onTap: () -> ()): TextButton
		local button = make("TextButton", {
			LayoutOrder = order,
			Size = UDim2.fromOffset(0, 44),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = C.Navy,
			BackgroundTransparency = 0.08,
			Text = label,
			TextColor3 = C.White,
			Font = Theme.Fonts.Bold,
			TextSize = 16,
			Parent = ui.chips,
		}, {
			corner(22),
			make("UIPadding", { PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }),
			make("UIStroke", {
				Color = C.Emerald,
				Thickness = 1.5,
				Transparency = 0.3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
		})
		button.Activated:Connect(onTap)
		return button
	end
	ui.biggerChip = chip(1, "🔍  Bigger phone", function()
		setExpanded(true)
	end)
	ui.rotateChip = chip(2, "🔄  Rotate: On", function()
		setRotate(not state.rotate, false)
	end)

	-- (7B) Behind the full-screen phone: covers the world, the HUD and the touch controls edge to
	-- edge (past the safe insets), and takes the touches that miss the phone so the camera stays put.
	local backdrop = make("ScreenGui", {
		Name = "PhoneBackdrop",
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.None,
		DisplayOrder = 9, -- over the HUD and the level-up card, under the phone
		Enabled = false,
	})
	make("Frame", {
		Name = "Cover",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = BODY,
		BorderSizePixel = 0,
		Active = true,
		Parent = backdrop,
	})
	ui.backdrop = backdrop

	local playerGui = player:WaitForChild("PlayerGui")
	gui.Parent = playerGui
	buttonGui.Parent = playerGui
	backdrop.Parent = playerGui
end

-- (7B) Which layout the player's input asks for: Roblox's PreferredInput, which follows the input the
-- player is using on devices with both (touch laptops, Studio's device simulator).
local function isTouch(): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch
end

-- (7B) The full-screen phone's buttons (close, rotation, Smaller, home) and, beside the sideways
-- phone, its "Bigger phone" and rotation chips. Where they go depends on the layout and on whether
-- an app is open (the expanded phone's rail, or under its Bank widget).
placeControls = function()
	if not ui.closeButton then
		return
	end
	local L = state.layout
	local w, h = L.w, L.h
	local function put(button: GuiObject, x: number?, y: number?)
		button.Visible = x ~= nil
		if x and y then
			button.Position = UDim2.fromOffset(x, y)
		end
	end
	if L.kind == "Portrait" then
		-- top right, in the status bar
		put(ui.rotateButton, w - 92, 2)
		put(ui.closeButton, w - 48, 2)
		put(ui.sizeButton)
		put(ui.homeButton)
	elseif L.kind == "Expanded" and state.appId then
		-- the foot of the rail
		put(ui.sizeButton, 6, h - 90)
		put(ui.homeButton, 6, h - 46)
		put(ui.closeButton, 50, h - 46)
		put(ui.rotateButton)
	elseif L.kind == "Expanded" then
		-- under the Bank widget
		put(ui.sizeButton, 12, h - 90)
		put(ui.rotateButton, 12, h - 46)
		put(ui.closeButton, 56, h - 46)
		put(ui.homeButton)
	else
		put(ui.rotateButton)
		put(ui.closeButton)
		put(ui.sizeButton)
		put(ui.homeButton)
	end
	ui.rotateSlash.Visible = not state.rotate
	-- The sideways phone: the chips sit to its left, level with its top.
	local chips = L.kind == "Landscape" and state.open
	ui.chips.Visible = chips
	if chips then
		ui.chips.Position = UDim2.new(0.5, -(W * L.scale / 2) - 12, 1, -8)
	end
	ui.rotateChip.Text = if state.rotate then "🔄  Rotate: On" else "🔄  Rotate: Off"
end

-- (7B) The screen around the phone: which way the screen turns, and while the full-screen phone is
-- up, the cover over the world and HUD and no touch controls.
applyScreen = function()
	if not ui.gui then
		return
	end
	local size = ui.gui.AbsoluteSize
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		local sensor =
			PhoneLayout.wantsSensor(state.touch, size.X, size.Y, state.open, state.rotate, state.auto)
		local orientation = if sensor
			then Enum.ScreenOrientation.Sensor
			else Enum.ScreenOrientation.LandscapeSensor
		if playerGui.ScreenOrientation ~= orientation then
			playerGui.ScreenOrientation = orientation
		end
	end
	local full = state.open and state.layout.full
	ui.backdrop.Enabled = full
	-- The thumbstick and jump button go while the full-screen phone is up, which stops the character
	-- (a bike rolls to a stop and stays ridden). They come back when it goes down, and after a respawn.
	if GuiService.TouchControlsEnabled == full then
		GuiService.TouchControlsEnabled = not full
	end
	if full ~= fullScreen then
		fullScreen = full
		ui.gui:SetAttribute("FullScreen", full) -- other screens' notices wait for it (no require loop)
		fullScreenChanged:Fire(full)
	end
	placeControls()
end

-- Size the phone to the screen and pick its layout (PhoneLayout). The phone keeps one set of
-- instances: only sizes, positions and what's shown change, so the open app, its tab, its scroll
-- position and a ringing call all stay as they were.
local function fit()
	local size = ui.gui.AbsoluteSize
	if size.Y <= 0 then
		return
	end
	state.touch = isTouch()
	local before = state.layout
	local L = PhoneLayout.choose(state.touch, size.X, size.Y, state.expanded)
	state.layout = L
	state.h = L.h
	state.scale = L.scale
	local expanded = L.kind == "Expanded"
	-- the open app's place in its list, kept through a change of width (its content re-flows)
	local body = ui.appBody :: ScrollingFrame
	local range = body.AbsoluteCanvasSize.Y - body.AbsoluteWindowSize.Y
	local scrolled = if range > 0 then body.CanvasPosition.Y / range else 0

	-- The frame: a full-screen phone has no bezel, rounded corners, side switch or notch.
	ui.holder.Size = UDim2.fromOffset(L.w, L.h)
	local bezel = if L.full then 0 else BEZEL
	ui.body:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, if L.full then 0 else 44)
	ui.body:FindFirstChildOfClass("UIStroke").Enabled = not L.full
	ui.ringSwitch.Visible = not L.full
	ui.screen.Position = UDim2.fromOffset(bezel, bezel)
	ui.screen.Size = UDim2.new(1, -bezel * 2, 1, -bezel * 2)
	ui.screen:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, if L.full then 0 else 34)
	for _, notch in notches do
		notch.Visible = not L.full
	end
	for _, bar in statusBars do
		local signal = bar:FindFirstChild("Signal")
		if signal then
			signal.Visible = L.kind ~= "Portrait" -- its corner holds the close button
		end
	end
	local sw, sh = L.w - bezel * 2, L.h - bezel * 2

	-- Home screen. The short phones (sideways, or a short upright one) drop the big clock and date
	-- (the time stays in the status bar) and move up. The expanded phone puts the Bank widget on
	-- the left and the apps beside it, as many across as fit, scrolling.
	ui.bigClock.Visible = not L.compact
	ui.date.Visible = not L.compact
	local gridLayout = ui.grid:FindFirstChildOfClass("UIGridLayout") :: UIGridLayout
	if expanded then
		ui.widget.Position = UDim2.fromOffset(12, 44)
		ui.widget.Size = UDim2.fromOffset(130, 66)
		ui.widgetCash.TextSize = 22
		ui.grid.Position = UDim2.fromOffset(146, 32)
		ui.grid.Size = UDim2.new(1, -154, 1, -38)
		gridLayout.FillDirectionMaxCells = PhoneLayout.columns(sw - 162, 58, 2)
		gridLayout.CellSize = UDim2.fromOffset(58, 80)
		gridLayout.CellPadding = UDim2.fromOffset(2, 4)
	else
		local top = if L.compact then 128 else 234
		ui.widget.Position = UDim2.fromOffset(18, if L.compact then 44 else 140)
		ui.widget.Size = UDim2.new(1, -36, 0, 76)
		ui.widgetCash.TextSize = 26
		-- (an upright phone's grid fills down to the dock; the others keep today's 280)
		local height = if L.kind == "Portrait" then sh - top - 92 else 280
		ui.grid.Position = UDim2.fromOffset(8, top - 8)
		ui.grid.Size = UDim2.new(1, -16, 0, height + 8)
		gridLayout.FillDirectionMaxCells = 4
		gridLayout.CellSize =
			UDim2.fromOffset(math.min(60, math.floor((sw - 36) / 4)), if L.compact then 80 else 86)
		gridLayout.CellPadding = UDim2.fromOffset(4, if L.compact then 2 else 6)
	end
	ui.dock.Visible = not expanded
	ui.homeBarHome.Visible = not expanded

	-- App screens: a header on top, or the expanded phone's rail down the left.
	ui.rail.Visible = expanded
	ui.appStatus.Visible = not expanded
	ui.homeBarApp.Visible = not expanded
	if expanded then
		ui.back.Position = UDim2.fromOffset(4, 4)
		ui.appIcon.Position = UDim2.fromOffset(54, 11)
		ui.appTitle.Position = UDim2.fromOffset(10, 52)
		ui.appTitle.Size = UDim2.fromOffset(RAIL - 14, 24)
		ui.appTitle.TextSize = 16
		ui.appBody.Position = UDim2.fromOffset(RAIL, 6)
		ui.appBody.Size = UDim2.new(1, -RAIL, 1, -6)
	else
		ui.back.Position = UDim2.fromOffset(3, 37)
		ui.appIcon.Position = UDim2.fromOffset(44, 44)
		ui.appTitle.Position = UDim2.fromOffset(82, 42)
		ui.appTitle.Size = UDim2.new(1, -96, 0, 34)
		ui.appTitle.TextSize = 22
		ui.appBody.Position = UDim2.fromOffset(0, 86)
		ui.appBody.Size = UDim2.new(1, 0, 1, -112)
	end
	layoutCall(expanded)

	-- Where the phone sits, and its scale.
	ui.holder.AnchorPoint = if state.touch then Vector2.new(0.5, 0) else Vector2.new(1, 0)
	ui.scale.Scale = state.scale
	if ui.slide then
		ui.slide:Cancel()
	end
	local openPos, closedPos = positions()
	ui.holder.Position = if state.open then openPos else closedPos
	ui.holder.Visible = state.open or not state.touch
	ui.peekButton.Visible = not state.open and not state.touch
	ui.keyHint.Visible = not state.open and not state.touch
	ui.keyHint.Position = UDim2.new(1, -(W * state.scale + MARGIN + 10), 1, -MARGIN)
	ui.buttonGui.Enabled = ui.gui.Enabled and state.touch
	-- Drag the top edge down to put it away: the whole edge, or on a full-screen phone the middle
	-- (its corners hold the time and the close button); the expanded phone closes from its rail.
	ui.handle.Visible = not expanded
	ui.handle.AnchorPoint = Vector2.new(0.5, 0)
	ui.handle.Position = UDim2.fromScale(0.5, 0)
	ui.handle.Size = if L.full then UDim2.fromOffset(80, 40) else UDim2.new(1, 0, 0, 40)
	applyScreen()
	if scrolled > 0 and (before.w ~= L.w or before.scale ~= L.scale) then
		task.defer(function()
			task.wait() -- the list's new height
			local newRange = body.AbsoluteCanvasSize.Y - body.AbsoluteWindowSize.Y
			if newRange > 0 then
				body.CanvasPosition = Vector2.new(0, scrolled * newRange)
			end
		end)
	end

	-- Roblox's default jump button (bottom-right): 70 px on small screens, 120 px otherwise.
	local camera = Workspace.CurrentCamera
	if camera then
		local vp = camera.ViewportSize
		local small = math.min(vp.X, vp.Y) <= 500
		local jumpSize = if small then 70 else 120
		local jumpX = vp.X - (if small then 95 else 170) + jumpSize / 2
		local jumpTop = vp.Y - (if small then 90 else 210)
		ui.buttonHolder.Position = UDim2.fromOffset(jumpX, jumpTop - 12)
	end
end

-- (7B) Re-lay out once a turning or resizing screen has settled.
local fitToken = 0
local function requestFit()
	fitToken += 1
	local token = fitToken
	task.delay(RELAYOUT_DELAY, function()
		if token == fitToken then
			fit()
		end
	end)
end

-- (7B) The phone's two saved settings (the server keeps them with the player's data; the player's
-- "RotatePortrait" and "PhoneExpanded" attributes show them).
setExpanded = function(on: boolean)
	state.expanded = on
	Net.event("SetSetting"):FireServer("PhoneExpanded", on)
	fit()
end

-- `upright`: switched off from the upright phone, which then turns sideways as the bigger phone, so
-- it stays readable without rotation.
setRotate = function(on: boolean, upright: boolean)
	state.rotate = on
	Net.event("SetSetting"):FireServer("RotatePortrait", on)
	if not on and upright and state.layout.kind == "Portrait" and not state.expanded then
		state.expanded = true
		Net.event("SetSetting"):FireServer("PhoneExpanded", true)
	end
	showToast(
		if on
			then "🔄  Rotate on: hold your phone upright"
			else "🔄  Rotate off: the phone stays sideways"
	)
	applyScreen()
	fit()
end

----------------------------------------------------------------------------------------------------
-- Public API
----------------------------------------------------------------------------------------------------

-- (7B) Is the full-screen phone up? And a signal when that changes.
function PhoneController.IsFullScreen(): boolean
	return fullScreen
end
PhoneController.FullScreenChanged = fullScreenChanged.Event

function PhoneController.Open(appId: string?)
	setOpen(true)
	if appId then
		openApp(appId)
	end
end

-- Opens Shopping at a category, or at one product (with its Buy sheet up if `buy` and it can be
-- bought now). Used by the Garage, the Spoke & Pedal counter and the level-up card (Milestone 6.3).
local function openShop(category: string?, itemId: string?, buy: boolean?)
	openApp("Shopping")
	if state.appId == "Shopping" then
		ShopApps.show(category, itemId, buy)
	end
end

function PhoneController.OpenShop(category: string?, itemId: string?, buy: boolean?)
	setOpen(true)
	openShop(category, itemId, buy)
end

-- (Milestone 7.5) Opens Inventory on its Wardrobe tab (the level 10 card's cap line).
function PhoneController.OpenWardrobe()
	ShopApps.showWardrobe()
	PhoneController.Open("Inventory")
end

-- (Milestone 8) A notice on the phone's toast (SocialController's invitation notes).
function PhoneController.Toast(message: string)
	showToast(message)
end

-- Is a call ringing right now? (The level-up card waits for it.)
function PhoneController.IsRinging(): boolean
	return calls.ringing ~= nil
end

function PhoneController.Close()
	setOpen(false)
end

function PhoneController.IsOpen(): boolean
	return state.open
end

function PhoneController.SetBadge(appId: string, count: number)
	badges[appId] = if count > 0 then count else nil
	refreshHome()
end

-- The level-unlock badges, by app (UnlockController, from the server).
function PhoneController.SetUnlockBadges(counts: { [string]: number })
	table.clear(unlockBadges)
	for appId, n in counts do
		if type(appId) == "string" and type(n) == "number" and n > 0 then
			unlockBadges[appId] = n
		end
	end
	refreshHome()
end

function PhoneController.Start()
	build()
	-- Shopping and Inventory (Milestone 5.2) live in their own module and draw with these helpers.
	ShopApps.init({
		make = make,
		text = text,
		corner = corner,
		card = card,
		sectionTitle = sectionTitle,
		showToast = showToast,
		renderApp = renderApp,
		openApp = openApp,
		level = level,
		player = player,
		appView = ui.appView,
		appId = function()
			return state.appId
		end,
		scrollTop = function()
			ui.appBody.CanvasPosition = Vector2.zero
		end,
		-- (Milestone 7.3) "Try on": the phone goes down so you can see yourself
		closePhone = function()
			setOpen(false)
		end,
		-- (Milestone 7.2) a furniture product's "Preview in your home"
		previewHome = function(itemId: string)
			if HomeController.preview(itemId) then
				if HomeController.isHome() then
					showToast("Previewing it in your home for a minute")
					task.delay(0.6, function()
						setOpen(false)
					end)
				else
					showToast("Previewing in your studio for a minute: head home to see it")
				end
			end
		end,
	})
	for appId, screen in ShopApps.screens do
		APP_SCREENS[appId] = screen
	end
	-- The Community app (Milestone 5A.4) lives in its own module too.
	CommunityApp.init({
		make = make,
		text = text,
		corner = corner,
		card = card,
		sectionTitle = sectionTitle,
		showToast = showToast,
		renderApp = renderApp,
		level = level,
		close = function()
			setOpen(false)
		end,
		appId = function()
			return state.appId
		end,
		scrollTop = function()
			ui.appBody.CanvasPosition = Vector2.zero
		end,
		-- (8.2) "Invite players here": Contacts, on the People tab
		openPeople = function()
			openApp("Contacts")
			PeopleApp.showPeople()
			renderApp()
		end,
	})
	for appId, screen in CommunityApp.screens do
		APP_SCREENS[appId] = screen
	end
	-- Contacts' People tab (Milestone 8).
	PeopleApp.init({
		make = make,
		text = text,
		corner = corner,
		card = card,
		sectionTitle = sectionTitle,
		showToast = showToast,
		renderApp = renderApp,
		appId = function()
			return state.appId
		end,
		scrollTop = function()
			ui.appBody.CanvasPosition = Vector2.zero
		end,
	})
	-- The Garage (Milestone 6.3) too.
	GarageApp.init({
		make = make,
		text = text,
		corner = corner,
		card = card,
		showToast = showToast,
		renderApp = renderApp,
		openApp = openApp,
		openShop = openShop,
		level = level,
		close = function()
			setOpen(false)
		end,
		isOpen = function()
			return state.open
		end,
		appId = function()
			return state.appId
		end,
	})
	for appId, screen in GarageApp.screens do
		APP_SCREENS[appId] = screen
	end
	-- The Home app (Milestone 7.2).
	HomeApp.init({
		make = make,
		text = text,
		corner = corner,
		card = card,
		sectionTitle = sectionTitle,
		showToast = showToast,
		renderApp = renderApp,
		openShop = openShop,
		level = level,
		close = function()
			setOpen(false)
		end,
		appId = function()
			return state.appId
		end,
		scrollTop = function()
			ui.appBody.CanvasPosition = Vector2.zero
		end,
	})
	for appId, screen in HomeApp.screens do
		APP_SCREENS[appId] = screen
	end
	-- The Messages app (Milestone 7.4).
	MessagesApp.init({
		make = make,
		text = text,
		corner = corner,
		portrait = portrait,
		showToast = showToast,
		renderApp = renderApp,
		openApp = openApp,
		openShop = openShop,
		setBadge = function(count: number)
			PhoneController.SetBadge("Messages", count)
		end,
		close = function()
			setOpen(false)
		end,
		isOpen = function()
			return state.open
		end,
		appId = function()
			return state.appId
		end,
		scrollTop = function()
			ui.appBody.CanvasPosition = Vector2.zero
		end,
	})
	for appId, screen in MessagesApp.screens do
		APP_SCREENS[appId] = screen
	end
	-- The Skills app (Milestone 7.5).
	SkillsApp.init({
		make = make,
		text = text,
		corner = corner,
		renderApp = renderApp,
		appId = function()
			return state.appId
		end,
		scrollTop = function()
			ui.appBody.CanvasPosition = Vector2.zero
		end,
	})
	for appId, screen in SkillsApp.screens do
		APP_SCREENS[appId] = screen
	end
	-- The Wallpapers app (2026-12-13).
	WallpaperApp.init({
		make = make,
		text = text,
		corner = corner,
		card = card,
		sectionTitle = sectionTitle,
		showToast = showToast,
		renderApp = renderApp,
		appId = function()
			return state.appId
		end,
		scrollTop = function()
			ui.appBody.CanvasPosition = Vector2.zero
		end,
		setWallpaper = function(image: string)
			if ui.wallpaper then
				ui.wallpaper.Image = image
			end
		end,
	})
	for appId, screen in WallpaperApp.screens do
		APP_SCREENS[appId] = screen
	end
	Net.event("VehicleUpdate").OnClientEvent:Connect(function(raw: unknown)
		if GarageApp.setView(raw) and state.appId == "Garage" then
			renderApp()
		end
	end)
	refreshHome()
	refreshWidget()
	refreshClock()

	ui.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(requestFit)
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(fit)
	-- (7B) the phone's saved settings
	local function readPhoneSettings()
		state.rotate = player:GetAttribute("RotatePortrait") ~= false
		state.expanded = player:GetAttribute("PhoneExpanded") == true
		fit()
	end
	-- (Vehicle Gameplay) getting in or out of a driver's seat while a call rings: the phone the call
	-- raised goes down for the strip, or comes back up for the call when the player gets out
	player:GetAttributeChangedSignal("DrivingRole"):Connect(function()
		if ring.id == nil or not ring.autoOpened then
			return
		end
		if driving() and state.open and state.auto then
			setOpen(false)
		elseif not driving() and not state.open then
			setOpen(true, true)
		end
	end)
	player:GetAttributeChangedSignal("RotatePortrait"):Connect(readPhoneSettings)
	player:GetAttributeChangedSignal("PhoneExpanded"):Connect(readPhoneSettings)
	readPhoneSettings()
	-- (7B) after a respawn: the touch controls as the phone needs them (back on unless it's up)
	player.CharacterAdded:Connect(function()
		task.defer(applyScreen)
	end)

	ContextActionService:BindAction("TogglePhone", function(_, inputState)
		if inputState == Enum.UserInputState.Begin and ui.gui.Enabled then
			setOpen(not state.open)
			return Enum.ContextActionResult.Sink
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.P, Enum.KeyCode.ButtonY)

	-- Bank payments: the server sends the list after every change; we ask once on join.
	local function setPayments(list: unknown)
		if type(list) ~= "table" then
			return
		end
		local clean = {}
		for _, p in list :: { any } do
			if type(p) == "table" and type(p.amount) == "number" and type(p.time) == "number" then
				table.insert(clean, { amount = p.amount, reason = tostring(p.reason or ""), time = p.time })
			end
		end
		payments = clean
		if state.appId == "Bank" then
			renderApp()
		end
	end
	local function setContacts(list: unknown)
		if type(list) ~= "table" then
			return
		end
		local clean = {}
		for npcId, r in list :: { [any]: any } do
			if
				type(npcId) == "string"
				and NPCs[npcId]
				and type(r) == "table"
				and type(r.jobsDone) == "number"
			then
				clean[npcId] = {
					jobsDone = r.jobsDone,
					byJob = if type(r.byJob) == "table" then r.byJob else {},
					lastJob = if type(r.lastJob) == "string" then r.lastJob else nil,
					lastJobAt = if type(r.lastJobAt) == "number" then r.lastJobAt else nil,
					metAt = if type(r.metAt) == "number" then r.metAt else nil,
					earned = if type(r.earned) == "number" then r.earned else 0,
				}
			end
		end
		contacts = clean
		if state.appId == "Contacts" then
			renderApp()
		end
	end
	Net.event("BankHistory").OnClientEvent:Connect(setPayments)
	Net.event("ContactsUpdate").OnClientEvent:Connect(setContacts)
	Net.event("CallUpdate").OnClientEvent:Connect(setCalls)
	local function setInventory(snapshot: unknown)
		if ShopApps.setInventory(snapshot) then
			if
				state.appId == "Shopping"
				or state.appId == "Inventory"
				or state.appId == "Garage"
				or state.appId == "Home"
			then
				renderApp()
			end
			if state.appId == "Garage" then
				GarageApp.refresh() -- a vehicle bought: where it is
			end
		end
	end
	Net.event("InventoryUpdate").OnClientEvent:Connect(setInventory)
	local askedForPayments = false

	local function showWhenLoaded()
		if player:GetAttribute("DataLoaded") ~= true then
			return
		end
		refreshHome()
		refreshWidget()
		ui.gui.Enabled = true
		fit()
		if not askedForPayments then
			askedForPayments = true
			task.spawn(function()
				local ok, snapshot = pcall(function()
					return Net.func("GetInventory"):InvokeServer()
				end)
				if ok then
					setInventory(snapshot)
				end
			end)
			task.spawn(function()
				local ok, list = pcall(function()
					return Net.func("GetBankHistory"):InvokeServer()
				end)
				if ok then
					setPayments(list)
				end
			end)
			task.spawn(function()
				local ok, list = pcall(function()
					return Net.func("GetContacts"):InvokeServer()
				end)
				if ok then
					setContacts(list)
				end
			end)
			task.spawn(function()
				local ok, callState = pcall(function()
					return Net.func("GetCalls"):InvokeServer()
				end)
				if ok and callState then
					setCalls(callState)
				end
			end)
		end
	end
	player:GetAttributeChangedSignal("DataLoaded"):Connect(showWhenLoaded)
	local function readRingMode()
		vibrate = player:GetAttribute("Vibrate") == true
		refreshRingMode()
	end
	player:GetAttributeChangedSignal("Vibrate"):Connect(readRingMode)
	readRingMode()
	local function refreshData()
		refreshWidget()
		if state.appId then
			-- (2026-12-14) not while the phone is down (every payday redrew a hidden app): it's
			-- redrawn when the phone comes up
			if state.open then
				renderApp()
			else
				state.stale = true
			end
		end
	end
	player:GetAttributeChangedSignal("Cash"):Connect(refreshData)
	player:GetAttributeChangedSignal("Stars"):Connect(refreshData)
	player:GetAttributeChangedSignal("Level"):Connect(function()
		refreshWidget()
		refreshHome() -- new apps may have unlocked
		if state.appId then
			renderApp() -- Shopping's locked items open up
		end
	end)
	showWhenLoaded()

	task.spawn(function()
		local ticks = 0
		while true do
			refreshClock()
			ticks += 1
			-- Keep "5 min ago" on Bank payments and recent calls current while the app is on screen.
			if
				ticks % 30 == 0
				and state.open
				and (
					state.appId == "Bank" and #payments > 0
					or state.appId == "GrindLine" and #calls.recent > 0
				)
			then
				renderApp()
			end
			task.wait(1)
		end
	end)
end

return PhoneController
