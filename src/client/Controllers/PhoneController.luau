-- The player's in-game smartphone: home screen (Phone/HomeScreen) and simple app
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
local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Jobs = require(ReplicatedStorage.Shared.Config.Jobs)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local DogWalks = require(ReplicatedStorage.Shared.Config.DogWalks)
local Dialogue = require(ReplicatedStorage.Shared.Util.Dialogue)
local Sounds = require(ReplicatedStorage.Shared.Config.Sounds)
local Net = require(ReplicatedStorage.Shared.Net)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local PhoneLayout = require(ReplicatedStorage.Shared.Util.PhoneLayout)
local PropertyPages = require(ReplicatedStorage.Shared.Util.PropertyPages)
local Theme = require(ReplicatedStorage.Shared.Theme)
local ShopApps = require(script.Parent.ShopApps)
local CommunityApp = require(script.Parent.CommunityApp)
local MapsApp = require(script.Parent.MapsApp)
local PeopleApp = require(script.Parent.PeopleApp)
local GarageApp = require(script.Parent.GarageApp)
local HomeApp = require(script.Parent.HomeApp)
local MessagesApp = require(script.Parent.MessagesApp)
local SkillsApp = require(script.Parent.SkillsApp)
local WallpaperApp = require(script.Parent.WallpaperApp)
local IconPackApp = require(script.Parent.IconPackApp)
local GrindLineApp = require(script.Parent.GrindLineApp)
local BusinessApp = require(script.Parent.BusinessApp)
local PropertyApp = require(script.Parent.PropertyApp)
local HomeController = require(script.Parent.HomeController)
local Badges = require(script.Parent.Parent.Phone.Badges)
local Glyphs = require(script.Parent.Parent.Phone.Glyphs)
local HomeScreen = require(script.Parent.Parent.Phone.HomeScreen)
local KitModule = require(script.Parent.Parent.Phone.Kit)
local Notices = require(script.Parent.Parent.Phone.Notices)
local PhoneTokens = require(script.Parent.Parent.Phone.Tokens)
local PropertyView = require(script.Parent.Parent.Phone.PropertyView)
local Places = require(script.Parent.Parent.Phone.Places)
local Shell = require(script.Parent.Parent.Phone.Shell)
local Shelf = require(script.Parent.Parent.Phone.Shelf)
local WalletView = require(script.Parent.Parent.Phone.WalletView)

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
-- Apps with something new of their own to look at (Community: a medal just earned): the same dot,
-- cleared by the app once it's been seen.
local dots: { [string]: boolean? } = {}

-- Bank payments from the server, newest first (see EconomyService).
type Payment = { amount: number, reason: string, time: number }
local payments: { Payment } = {}
local PAYMENTS_KEPT = 25 -- how many the server keeps (EconomyService)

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

-- (P12.2 step 1) The apps, all in one shape (Phone/Shell): opening one, drawing it, Back and home
-- go through the shell rather than through each app by name.
local shell = Shell.new()
-- (P12.2 defect 1) Every notice goes through one queue (Phone/Notices). While the call screen is
-- up, notices wait (a notice already showing is put away), so none covers Answer and Decline; the
-- player's own taps still answer at once.
local notices = Notices.new()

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
	-- Bell / vibrate icon (drawn by refreshRingMode in the button's text colour): tap to switch.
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
	district: string,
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
		Text = Places.line(npc.place, district),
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

-- Defined further down (the apps use them).
local showToast: (message: string, now: boolean?) -> ()
local renderApp: () -> ()
local customersScreen: (body: Instance) -> ()
local openApp: (id: string) -> ()

-- The district the player is in (Config/Districts), by where they stand. Between districts, or
-- inside a home far below the map, it stays the last one.
local district: string? = nil
local function here(): string
	local character = player.Character
	if character then
		local at = character:GetPivot().Position
		district = Places.at(Districts, at.X, at.Z, district)
	end
	return district or Districts.HOME
end

-- Each job's small picture in the Wallet: its main skill's (Config/Skills).
local function jobIcons(): { [string]: string }
	local icons = {}
	for _, skill in Skills.LIST do
		icons[skill.id] = skill.icon
	end
	local out = {}
	for _, job in Jobs do
		local best: string?, most: number = nil, 0
		for id, amount in job.skills or {} do
			if amount > most or amount == most and best and id < best then
				best, most = id, amount
			end
		end
		out[job.displayName] = best and icons[best]
	end
	return out
end

local walletKit = KitModule.new(nil, { surface = "Light" })
local callKit = KitModule.new(nil, {})
local walletIcons: { [string]: string }? = nil
local APP_SCREENS: { [string]: (body: Instance) -> () } = {
	-- The Wallet (P12.2 step 5; its id is still Bank): Phone/WalletView draws it.
	Bank = function(body)
		walletIcons = walletIcons or jobIcons()
		WalletView.draw(walletKit, body, 1, {
			balance = Format.cash(player:GetAttribute("Cash") or 0),
			level = level(),
			stars = Format.count(stars()),
			payments = payments,
			keeps = PAYMENTS_KEPT,
			now = Workspace:GetServerTimeNow(),
			dateOf = function(time: number)
				return os.date("*t", math.floor(time)) :: any
			end,
			cash = Format.cash,
			jobIcons = walletIcons :: { [string]: string },
		}, {
			grindLine = function()
				openApp("GrindLine")
			end,
		})
	end,

	-- (Milestone 8) Customers and People tabs (PeopleApp draws the tabs and People)
	Contacts = function(body)
		PeopleApp.draw(body, customersScreen)
	end,
}

-- The Contacts app's Customers tab: the customers met so far, by district (Phone/Places).
function customersScreen(body: Instance)
	-- (Level 13) Up to the game's last level (Config/Levels): someone who can't call yet isn't counted.
	local lastLevel = require(ReplicatedStorage.Shared.Config.Levels).MAX_LEVEL
	local customers: { [string]: NPCs.NPCDef } = {}
	local met, total = 0, 0
	for npcId, npc in NPCs do
		if npc.levelRequired > lastLevel and not contacts[npcId] then
			continue
		end
		customers[npcId] = npc
		total += 1
		if contacts[npcId] then
			met += 1
		end
	end
	sectionTitle(body, 1, `Customers  ·  {met} of {total} met`)
	if met == 0 then
		card(body, 2, "No contacts yet", "Customers are added here after their first call.")
		return
	end
	local now = Workspace:GetServerTimeNow()
	local groups = Places.contacts(Districts, customers, level(), function(npcId)
		return contacts[npcId] ~= nil
	end)
	local order = 2
	for _, group in groups do
		sectionTitle(body, order, `{group.name}  ·  {#group.met} of {group.total}`)
		order += 1
		for _, npc in group.met do
			contactRow(body, order, npc, contacts[npc.id], group.name, now)
			order += 1
		end
	end
	if met < total then
		card(body, order, "More customers", "New customers start calling as you level up and earn stars.")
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

-- (2026-12-28) A notice longer than the phone is wide wraps, so both its ends can be read. True when it does.
-- And whether it takes longer to read: one the usual phone wraps does, also on a wider phone with room for
-- it on one line (QA's turn 5, 2026-12-28).
local function fitToast(): (boolean, boolean)
	local label, layout = ui.toastText, state.layout
	local usual = 276 -- the usual phone's screen
	local screen = if layout then layout.w - (if layout.full then 0 else BEZEL * 2) else usual
	local function size(room: number): Vector2
		return TextService:GetTextSize(label.Text, label.TextSize, label.Font, Vector2.new(room, 1000))
	end
	local room = screen - 48 -- (10 on each side of the box, and 14 inside it)
	local across = size(10000).X
	local wraps = across > room
	ui.toast.AutomaticSize = if wraps then Enum.AutomaticSize.None else Enum.AutomaticSize.X
	ui.toast.Size = if wraps
		then UDim2.fromOffset(room + 28, math.max(32, size(room).Y + 16))
		else UDim2.fromOffset(0, 32)
	label.AutomaticSize = ui.toast.AutomaticSize
	label.Size = UDim2.fromScale(if wraps then 1 else 0, 1)
	label.TextWrapped = wraps
	return wraps, wraps or across > usual - 48
end

-- Shows the next notice from the queue, if one may show now. A notice stays 2 s (4 s when it's long); one
-- that comes while another shows replaces it, as before. Notices held through a call come out one after
-- another when it ends.
local function nextToast()
	local notice = notices:take()
	if not notice then
		return
	end
	ui.toastText.Text = notice.text
	local _, long = fitToast()
	ui.toast.Visible = true
	local token = {}
	ui.toastToken = token
	ui.toastNow = notice.now == true
	task.delay(if long then 4 else 2, function()
		if ui.toastToken == token then
			ui.toast.Visible = false
			ui.toastToken = nil
			nextToast()
		end
	end)
end

function showToast(message: string, now: boolean?)
	notices:push({ text = message, now = now })
	nextToast()
end

-- (P12.2 defect 1) The call screen came up (true) or went (false). A notice showing as a call
-- starts is put away, so nothing covers Decline and Answer, and comes back after the call. The
-- player's own (an answer to their tap, already seen) is only put away, so it never shows twice
-- (T&L's review, 2026-12-20).
local function holdToasts(held: boolean)
	notices:hold(held)
	if held then
		if ui.toast and ui.toast.Visible and ui.toastToken then
			ui.toast.Visible = false
			ui.toastToken = nil
			if not ui.toastNow then
				notices:push({ text = ui.toastText.Text })
			end
		end
	elseif not ui.toastToken then
		nextToast()
	end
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
		local old = icon:FindFirstChild("Icon")
		if old then
			old:Destroy()
		end
		local c = icon.TextColor3
		local ink = { c.R * 255, c.G * 255, c.B * 255 }
		local glyph = Glyphs.draw(walletKit, icon, if vibrate then "Vibrate" else "Bell", 15, ink)
		glyph.AnchorPoint = Vector2.new(0.5, 0.5)
		glyph.Position = UDim2.fromScale(0.5, 0.5)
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
	-- A call ringing right now switches too (home buying: Mr. Lockwood's as well, unless the player rang him).
	if ui.otherCall and not ring.id then
		if vibrate then
			ui.ringtone:Stop()
		elseif not ui.otherCall.mine and ui.ringtone.SoundId ~= "" then
			ui.ringtone:Play()
		end
	elseif ring.id and ui.ringtone then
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
local pageLook: () -> ()
local drawOtherCall: () -> ()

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
	-- (Home buying) a call the player made ends as they put the phone down: nothing else would end it
	local called = ui.otherCall
	if not open and called and called.mine then
		called.close(true)
		called.gone()
	end
	HomeApp.phoneMoved() -- (home buying: its bars on the screen show while the phone is down)
end

local function goHome()
	state.appId = nil
	shell:home() -- (Shopping starts at its catalog next time)
	local view = ui.appView
	placeControls()
	ui.paintControls(false)
	TweenService:Create(view, SLIDE, { Position = UDim2.fromScale(1, 0) }):Play()
	task.delay(SLIDE.Time, function()
		if state.appId == nil then
			view.Visible = false
		end
	end)
end

-- (Approved by Julie, 2026-12-23) The apps on the charcoal page. Their screens draw their own icon
-- and name, so an upright header is only "‹ Home" (or the tab a page was opened from); the sideways
-- rail keeps the icon and name. Every other app keeps the light page.
-- (P12.2 step 3) Shopping's first screen keeps the icon and name beside "‹", and every page of it
-- has the cash to spend on the right.
local DARK_PAGES: { [string]: "Own" | "Shop" } = { Community = "Own", Shopping = "Shop" }

local function onDarkPage(): boolean
	return state.appId ~= nil and DARK_PAGES[state.appId] ~= nil
end

local function inShop(): boolean
	return state.appId ~= nil and DARK_PAGES[state.appId] == "Shop"
end

-- What "‹" goes back to on a charcoal page. The rail is narrow: "Home" or "Back" there.
local function setBack(label: string)
	ui.backTo = label
	local rail = state.layout ~= nil and state.layout.kind == "Expanded"
	ui.backLabel.Text = if rail and label ~= "Home" then "Back" else label
	local named = inShop() and label == "Home" and not rail
	ui.backLabel.Visible = not named
	-- (T&L's review) under 226 px tall the rail has no room for Shopping's icon, name and cash
	ui.appIcon.Visible = named or (rail and not (inShop() and state.h < 226))
	ui.appTitle.Visible = rail or named
end

-- (Home buying, 2026-12-27; only while homes are for sale) The Home app's pages name themselves in the
-- header, with a small light pill beside the name (under it on the rail): the cash, or which home it is.
-- (Level 17, off) The Business app's pages too. `app`: whose page it is, so one app never shows another's.
type Header = { app: string, title: string, note: string?, money: boolean }
local function homeHeader()
	local h: Header? = if ui.header and ui.header.app == state.appId then ui.header else nil
	local pill = ui.headerPill
	if not h then
		if pill.Visible or ui.headerOn then
			-- back to fit()'s name
			pill.Visible, ui.headerOn = false, false
			ui.appTitle.TextWrapped = false
			ui.appTitle.TextYAlignment = Enum.TextYAlignment.Center
			if state.layout.kind == "Expanded" then
				ui.appTitle.Size = UDim2.fromOffset(RAIL - 14, 24)
				ui.appTitle.TextSize = 16
			else
				ui.appTitle.Size = UDim2.new(1, -96, 0, 34)
				ui.appTitle.TextSize = 22
			end
		end
		return
	end
	ui.headerOn = true
	local rail = state.layout.kind == "Expanded"
	ui.appTitle.Text = h.title
	pill.Text = h.note or ""
	pill.BackgroundColor3 = if h.money then Color3.fromRGB(209, 250, 229) else Color3.fromRGB(226, 231, 237)
	pill.TextColor3 = if h.money then Color3.fromRGB(6, 95, 70) else INK_MUTED
	-- (On a small phone the letters come out a little wider than they measure, and the name's last word went:
	-- "Find a"; Gameplay, 2026-12-31. So a twentieth to spare, and a name on one line is never wrapped.)
	local function wide(says: string, size: number, font: Enum.Font): number
		return TextService:GetTextSize(says, size, font, Vector2.new(1000, 100)).X * 1.05
	end
	if rail then
		-- the name in one line or two, then the pill, above "Smaller" at the rail's foot
		local lines = if wide(h.title, 16, ui.appTitle.Font) > RAIL - 14 then 2 else 1
		local y = if state.h - 90 < 78 + lines * 18 then 44 else 50 -- (closer up on the shortest phone)
		ui.appTitle.TextWrapped = lines == 2
		ui.appTitle.TextSize = 16
		ui.appTitle.TextYAlignment = Enum.TextYAlignment.Top
		ui.appTitle.Position = UDim2.fromOffset(10, y)
		ui.appTitle.Size = UDim2.fromOffset(RAIL - 14, lines * 18 + 4) -- (room for the last line's tails)
		pill.AnchorPoint = Vector2.zero
		pill.Position = UDim2.fromOffset(6, y + lines * 18 + 6)
		pill.Visible = h.note ~= nil and state.h - 90 >= y + lines * 18 + 6 + 22
	else
		local taken = if h.note then wide(h.note, pill.TextSize, pill.Font) + 18 + 8 else 0
		local room =
			math.floor(state.layout.w - (if state.layout.full then 0 else BEZEL * 2) - 82 - 14 - taken)
		local size = 22
		while size > 15 and wide(h.title, size, ui.appTitle.Font) > room do
			size -= 1
		end
		-- (a longer one, "4 Willow Crescent", goes on two lines)
		local two = wide(h.title, size, ui.appTitle.Font) > room
		ui.appTitle.TextWrapped = two
		ui.appTitle.TextSize = if two then 14 else size
		ui.appTitle.TextYAlignment = Enum.TextYAlignment.Center
		ui.appTitle.Size = UDim2.fromOffset(room, if two then 38 else 34)
		pill.AnchorPoint = Vector2.new(1, 0)
		pill.Position = UDim2.new(1, -14, 0, 48)
		pill.Visible = h.note ~= nil
	end
end

local function headerOf(app: string): (title: string, note: string?, money: boolean?) -> ()
	return function(title, note, money)
		ui.header = { app = app, title = title, note = note, money = money == true }
		homeHeader()
	end
end

-- The app view's colours and header for the open app's page. Nothing here changes a light page.
pageLook = function()
	local dark = onDarkPage()
	local rail = state.layout ~= nil and state.layout.kind == "Expanded"
	local T = PhoneTokens.COLORS
	local ink = if dark then C.White else C.Navy
	ui.appView.BackgroundColor3 = if dark then C.White else C.OffWhite -- (the gradient's base)
	ui.pageGradient.Enabled = dark
	ui.rail.BackgroundColor3 = if dark then rgb(T.Charcoal) else C.White
	ui.rail.Edge.BackgroundColor3 = if dark then rgb(T.DividerDark) else Color3.fromRGB(226, 231, 238)
	for _, name in { "Time", "RingMode", "Signal" } do
		ui.appStatus[name].TextColor3 = ink
	end
	refreshRingMode() -- (the bell in the page's ink)
	ui.homeBarApp:FindFirstChildOfClass("Frame").BackgroundColor3 = ink
	ui.back.TextColor3 = if dark then rgb(T.AccentOnDark) else C.Navy
	ui.backLabel.Visible = dark
	ui.appTitle.TextColor3 = ink
	ui.appTitle.Visible = true
	ui.appIcon.Visible = true
	ui.cashPill.Visible = inShop()
	if dark then
		if rail then
			-- (the cash goes under Shopping's name, above the phone's buttons on the shortest phone)
			local up = if inShop() then 5 else 0
			ui.backLabel.Position = UDim2.fromOffset(40, 4)
			ui.appIcon.Position = UDim2.fromOffset(10, 54 - up)
			ui.appTitle.Position = UDim2.fromOffset(10, 88 - up)
			ui.cashPill.AnchorPoint = Vector2.zero
			ui.cashPill.Position = UDim2.fromOffset(10, 109)
			-- (T&L's review) under 226 px tall there's no room above "Smaller" for all three: setBack
			-- leaves the icon out
			if inShop() and state.h < 226 then
				ui.appTitle.Position = UDim2.fromOffset(10, 44)
				ui.cashPill.Position = UDim2.fromOffset(10, 72)
			end
		else
			ui.backLabel.Position = UDim2.fromOffset(40, 37)
			ui.cashPill.AnchorPoint = Vector2.new(1, 0)
			ui.cashPill.Position = UDim2.new(1, -12, 0, 46)
		end
		setBack(ui.backTo or "Home")
	elseif rail then
		-- (T&L's review) a light app opened after a charcoal one: back to fit()'s places
		ui.appIcon.Position = UDim2.fromOffset(54, 11)
		ui.appTitle.Position = UDim2.fromOffset(10, 52)
	end
	homeHeader()
	ui.paintControls(dark)
end

-- (Re)draw the open app's content, e.g. after cash or stars change while it's on screen.
function renderApp()
	ui.cashPill.Amount.Text = Shelf.shortCash(player:GetAttribute("Cash") or 0, Format.cash)
	for _, child in ui.appBody:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	if state.appId and not shell:draw(ui.appBody) then
		-- An app whose screen comes in a later milestone (Messages, the Garage: Milestone 6).
		card(ui.appBody, 1, "Coming soon", "This app is being built. Check back after the next update.")
	end
end

-- (Icon packs, Julie 2026-12-20) The icon pack in use draws an app's icon: its picture fills the
-- icon (the built-in emoji and colour are hidden under it). An app
-- with no picture keeps its built-in icon (IconPackApp.image is nil).
local function packPicture(icon: GuiObject, image: string?, radius: number)
	local pic = icon:FindFirstChild("Pack") :: ImageLabel?
	if image and not pic then
		pic = make("ImageLabel", {
			Name = "Pack",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ScaleType = Enum.ScaleType.Crop, -- fills the icon (no see-through bars)
			Parent = icon,
		}, { corner(radius) }) :: ImageLabel
	end
	if pic then
		pic.Image = image or ""
		pic.Visible = image ~= nil
	end
	icon.BackgroundTransparency = if image then 1 else 0
	if icon:IsA("TextLabel") or icon:IsA("TextButton") then
		icon.TextTransparency = if image then 1 else 0
	end
end

-- The open app's icon in its header.
local function headerIcon(app: Apps.AppDef)
	ui.appIcon.Text = app.icon
	ui.appIcon.BackgroundColor3 = rgb(app.color)
	packPicture(ui.appIcon, IconPackApp.image(app.id), 9)
end

-- The home screen (Phone/HomeScreen), made in build().
local homeScreen: any = nil

function openApp(id: string)
	local app = Apps.get(id)
	if not app then
		return
	end
	if not Apps.isUnlocked(app, level()) then
		showToast(`{app.name} unlocks at Level {app.unlockLevel}`)
		local icon = homeScreen and homeScreen.iconOf(app.id)
		if icon then
			task.spawn(shake, icon)
		end
		return
	end
	-- (P12.2; Julie, 2026-12-21) a screen that lives inside another app opens there: the Wallpapers
	-- id (the level-up card, old links) opens Shopping › Phone Studio's Wallpapers tab
	if app.host then
		openApp(app.host)
		if state.appId == "Shopping" and app.host == "Shopping" then
			ShopApps.showStudio(app.id)
		end
		return
	end
	state.appId = id
	-- Each app starts where it should (the resets are registered with the shell in Start).
	shell:show(id)
	if unlockBadges[id] then
		-- its new things have been seen
		unlockBadges[id] = nil
		Net.event("UnlockAction"):FireServer("Seen", id)
		PhoneController.SetBadge(id, badges[id] or 0) -- (redraws the home screen)
	end
	ui.appTitle.Text = app.name
	ui.header = nil
	headerIcon(app)
	pageLook()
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

-- What's new by app, for the dots: level unlocks, and an app's own dot once the app is open to them.
local function newThings(): { [string]: number }
	local new = table.clone(unlockBadges)
	for id in dots do
		local app = Apps.get(id)
		if app and Apps.isUnlocked(app, level()) then
			new[id] = (new[id] or 0) + 1
		end
	end
	return new
end

-- Draws the home screen's apps as they are now: open or locked, their pictures (the icon pack in
-- use), what's waiting and what's new.
local function refreshHome()
	if not homeScreen then
		return
	end
	local lv, new = level(), newThings()
	local apps = {}
	for _, app in Apps.LIST do
		if app.notBefore and not Apps.isUnlocked(app, lv) then
			continue -- (Level 17) the Business app isn't there before its level
		end
		table.insert(apps, {
			id = app.id,
			name = app.name,
			emoji = app.icon,
			color = app.color,
			image = IconPackApp.image(app.id),
			level = app.unlockLevel,
			unlocked = Apps.isUnlocked(app, lv),
			dock = app.dock == true,
			waiting = badges[app.id] or 0,
			new = new[app.id] or 0,
		})
	end
	homeScreen.draw(apps)
	-- The touch-screen phone button: everything waiting across the apps as one number ("9+" above
	-- nine), or a dot when only something new is unlocked (P12.2 decision 5, Phone/Badges).
	if ui.buttonBadge then
		local kind, label = Badges.total(badges, newThings())
		local dot = kind == "Dot"
		ui.buttonBadge.Visible = kind ~= "None"
		ui.buttonBadge.Size = UDim2.fromOffset(if dot then 12 else 22, if dot then 12 else 22)
		ui.buttonBadgeText.Text = label
	end
end

local function refreshWidget()
	if homeScreen then
		local cash = player:GetAttribute("Cash") or 0
		homeScreen.setWallet(
			Format.cash(cash),
			`Level {level()} · {Format.count(stars())} ★`,
			Shelf.shortCash(cash, Format.cash)
		)
	end
end

local function refreshClock()
	-- The player's own local time, as a real phone shows it (Julie, 2026-12-19, L9). The game world's
	-- time of day never moves, so the clock used to read 3:36 all day.
	local now = os.date("*t")
	local t = Format.clock(now.hour * 60 + now.min)
	for _, l in clockLabels do
		l.Text = t
	end
	if homeScreen then
		local day = `{WEEKDAYS[now.wday]} · {Places.nameOf(Districts, here())}`
		homeScreen.setClock(t, `{day} · 72°`, day)
	end
end

----------------------------------------------------------------------------------------------------
-- Incoming calls (mockups/index.html section 7)
----------------------------------------------------------------------------------------------------

local function jobTime(seconds: number): string
	return if seconds < 120 then `{seconds} s` else `{math.round(seconds / 60)} min`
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
		holdToasts(false)
	end
	if ui.driveCall then
		ui.driveCall.Visible = false
	end
end

-- After a missed or declined call: the phone goes away again if the call raised it, whatever app it
-- was left on. One the player raised themselves (before the call or while it rang) stays up.
local function lowerAfterCall()
	if state.open and state.auto then
		setOpen(false)
	end
end

-- (Home buying) Mr. Lockwood's call goes without an answer: a customer rings, or the player gets into a
-- driver's seat. The phone goes down if his call raised it, unless it's `kept` for the customer's. Returns
-- whether his call had raised it. (HomesApp shows him again if there's time left.)
local function putOtherCallAway(kept: boolean?): boolean
	local call = ui.otherCall
	if not call then
		return false
	end
	local raised = state.open and state.auto == true
	call.close(kept)
	call.gone()
	return raised
end

-- The player tapped Answer/Accept or Decline.
local function respond(action: "Accept" | "Decline")
	local call = calls.ringing
	if not call or ring.id ~= call.id then
		return
	end
	Net.event("CallAction"):FireServer(action, call.id)
	hideCall()
	if action == "Accept" then
		-- Put the phone away so the trail and pin to the job are in view. Opening it again shows
		-- the Grind Line app with the current job at the top.
		openApp("GrindLine")
		setOpen(false)
	else
		lowerAfterCall()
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

-- The strip's width (0.46 of the screen, 280 to 400; 64 high) and the room its photo and buttons
-- leave the caller and job lines (176).
local DRIVE_SCALE, DRIVE_MIN_W, DRIVE_MAX_W, DRIVE_SIDES = 0.46, 280, 400, 176

local function buildDriveCall()
	local strip = make("Frame", {
		Name = "DriveCall",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 6),
		Size = UDim2.new(DRIVE_SCALE, 0, 0, 64),
		BackgroundColor3 = BODY,
		Visible = false,
		Parent = ui.gui,
	}, {
		corner(18),
		make("UIStroke", { Color = C.Emerald, Thickness = 2, Transparency = 0.3 }),
		make("UISizeConstraint", {
			MinSize = Vector2.new(DRIVE_MIN_W, 64),
			MaxSize = Vector2.new(DRIVE_MAX_W, 64),
		}),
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
		Size = UDim2.new(1, -DRIVE_SIDES, 0, 22),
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
		Size = UDim2.new(1, -DRIVE_SIDES, 0, 20),
		Text = "",
		Font = Theme.Fonts.Medium,
		TextSize = 14,
		TextColor3 = C.Gold,
		TextWrapped = true, -- (section 7) a long job takes a second line (layoutDriveCall)
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = strip,
	})
	local function stripButton(
		name: string,
		x: number,
		color: Color3,
		icon: string,
		onTap: () -> ()
	): TextButton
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

-- (Julie's playtest 2026-12-20, section 7) The job line ("$999 · Warehouse Sweep: Racked Aisles",
-- later "· 3 cars" and the like) was cut off on phones: on the iPhone 7 it has 130 px. The strip
-- keeps its size and place (it sits over the road while driving). A job that fits on one line shows
-- as before; a longer one takes two lines, the caller's line moving up to make room, at 14 if two
-- lines hold it, else 13, else 12. Only a job too long for two lines at 12 still ends in "…".
local function layoutDriveCall()
	local screen = if ui.gui then ui.gui.AbsoluteSize.X else 0
	local width = math.clamp(DRIVE_SCALE * screen, DRIVE_MIN_W, DRIVE_MAX_W) - DRIVE_SIDES
	local label = ui.driveJob
	local function lines(textSize: number): number
		local bounds = Vector2.new(width, 1000)
		local line = TextService:GetTextSize("Ag", textSize, label.Font, bounds).Y
		return math.round(TextService:GetTextSize(label.Text, textSize, label.Font, bounds).Y / line)
	end
	if lines(14) <= 1 then
		ui.driveName.Position = UDim2.fromOffset(62, 9)
		label.Position = UDim2.fromOffset(62, 33)
		label.Size = UDim2.new(1, -DRIVE_SIDES, 0, 20)
		label.TextSize = 14
		label.TextYAlignment = Enum.TextYAlignment.Center
		return
	end
	local textSize = 12
	for _, s in { 14, 13 } do
		if lines(s) <= 2 then
			textSize = s
			break
		end
	end
	ui.driveName.Position = UDim2.fromOffset(62, 4)
	label.Position = UDim2.fromOffset(62, 27)
	label.Size = UDim2.new(1, -DRIVE_SIDES, 0, 33)
	label.TextSize = textSize
	label.TextYAlignment = Enum.TextYAlignment.Top
end

-- (Level 15) Do the strip's words fit as layoutDriveCall has laid them? On a phone held upright the longest
-- property's name doesn't, beside its two amounts.
local function stripFits(): boolean
	local label = ui.driveJob
	local screen = if ui.gui then ui.gui.AbsoluteSize.X else 0
	local width = math.clamp(DRIVE_SCALE * screen, DRIVE_MIN_W, DRIVE_MAX_W) - DRIVE_SIDES
	local function tall(words: string): number
		return TextService:GetTextSize(words, label.TextSize, label.Font, Vector2.new(width, 1000)).Y
	end
	return math.round(tall(label.Text) / tall("Ag")) <= 2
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
	local home = Places.nameOf(Districts, Districts.districtOf(npc.district))
	ui.callPlace.Text = `📍 {Places.line(job.place or npc.place, home, Districts)}` -- (Level 12) or a customer's home
	ui.callQuote.Text = `“{if type(call.line) == "string" then call.line else ""}”`
	-- (A group dog walk: how many dogs, and the pay, XP and time for that many.)
	local dogs = if call.pack then #call.pack else nil
	-- (Milestone 7A) a delivery route: how many packages (its pay goes by them too)
	local packages = if type(call.packages) == "number" then call.packages else nil
	-- (2026-12-20) a detail: how many cars (its pay goes by them too)
	local cars = if type(call.cars) == "number" then call.cars else nil
	local pay, xp, seconds = DogWalks.terms(job, dogs or packages or cars)
	ui.callJob.Text = if dogs
		then `{job.displayName} · {dogs} dogs`
		elseif packages then `{job.displayName} · {packages} packages`
		elseif cars then `{job.displayName} · {cars} cars`
		else job.displayName
	ui.callPay.Text = Format.cash(pay)
	ui.callStats.Text = `⚡ {xp} XP     ⏱ {jobTime(seconds)}     🧤 {gearText(job)}`
	-- (Level 15) a whole property: the first stop's pay, and every stop's and the total in the small print's
	-- place (layoutCall draws them)
	local property = call.property :: any
	local whole = if property then PropertyPages.call(property, call.jobId, Format.cash) else nil
	ui.callWhole = whole
	if whole then
		ui.callJob.Text, ui.callPay.Text = whole.name, whole.first
	end
	ui.callStats.Visible = whole == nil
	ui.callTagText.Text = if whole then whole.tag else "STANDARD"
	ui.answerButton.Text = if call.isCallBack then "✓" else "📞"
	ui.answerLabel.Text = if call.isCallBack then "Accept" else "Answer"
	if not ui.callView.Visible then
		holdToasts(true)
	end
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
			stripPhoto = callPhoto:Clone();
			(stripPhoto :: ImageLabel).Parent = ui.driveFace
		end
		local image = stripPhoto :: ImageLabel
		image.Image = callPhoto.Image
		image.Visible = true
	elseif stripPhoto then
		stripPhoto.Visible = false
	end
	ui.driveName.Text = npc.displayName
	ui.driveJob.Text = if property
		then PropertyPages.strip(property, call.jobId, Format.cash) -- (Level 15)
		else `{ui.callPay.Text} · {ui.callJob.Text}`
	layoutDriveCall()
	if property and not stripFits() then
		ui.driveJob.Text = PropertyPages.strip(property, call.jobId, Format.cash, true)
		layoutDriveCall()
	end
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

-- (QA, 2026-12-31) A call can come up just as a finger comes down on something else: its answers stand where the
-- level-up card's Continue does. For its first moment the phone's screen takes no taps. (It rings as before, and
-- the strip over the road isn't part of it.)
local CALL_FIRST_TAP = 0.5 -- seconds; the phone takes 0.28 of them to come up
local function callComesUp()
	local since = os.clock()
	ui.callHeldAt = since
	ui.callHold.Visible = true
	task.delay(CALL_FIRST_TAP, function()
		if ui.callHeldAt == since then
			ui.callHold.Visible = false
		end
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
		-- (Home buying) Mr. Lockwood's call gives way; the phone it raised counts as raised by this one
		local raised = putOtherCallAway(true)
		showCall(ringing)
		callComesUp()
		if raised then
			ring.autoOpened = true
		end
	elseif not ringing and ring.id ~= nil then
		-- Rang out before the player answered: a missed call.
		hideCall()
		lowerAfterCall()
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
		Active = true, -- (a tap beside a button doesn't press what's behind)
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
		TextTruncate = Enum.TextTruncate.AtEnd, -- (2026-12-28) one too long even so ends in "…"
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
	})
	ui.callTagText = text({
		Size = UDim2.fromScale(1, 1),
		Text = "STANDARD",
		TextColor3 = C.Emerald,
		TextSize = 12,
		Parent = ui.callTag,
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
	-- over every call's screen for its first moment (callComesUp): it can't be seen, and it takes the taps
	ui.callHold = make("TextButton", {
		Name = "FirstMoment",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		ZIndex = 6,
		Visible = false,
		Parent = screen,
	})
end

-- Places the call screen's pieces for the phone's height: tall (the full phone), short (a smaller
-- portrait; the quote goes when there's no room for it) or wide (7B: the expanded sideways phone, in
-- three columns: the caller, the job, Decline and Answer).
layoutCall = function(wide: boolean)
	local QUOTE = 54 -- three lines of what the customer says
	-- (2026-12-28) A call is inside the phone's edge. Measured with the edge, a line too few was counted,
	-- and long names ran onto the pay.
	local edge = if state.layout.full then 0 else BEZEL * 2
	local width, height = state.layout.w - edge, state.h - edge
	-- Decline and Answer: how round, and where their middles stand (shares of the width). On the bigger
	-- phone 12 px stay clear between them, so nobody declines by mistake (Executive Development,
	-- 2026-12-28); the job card gives them the room.
	local round, declineAt, answerAt, cardWidth = 64, 0.27, 0.73, width - 32
	if wide then
		round = if width < 480 then 52 else 64 -- (only the smallest phone's are smaller)
		local answer = width - math.max(0.08 * width, round / 2 + 12)
		local decline = answer - math.max(0.13 * width, round + 12)
		declineAt, answerAt = decline / width, answer / width
		cardWidth = math.min(0.37 * width, decline - round / 2 - 8 - 0.34 * width)
	end
	-- (the XP, time and gear stay inside the card: closer together on a narrow one, then the gear on a line of
	-- its own)
	local stats, below = ui.callStats, 0
	for _, gaps in { { "     ", "     " }, { "   ", "   " }, { "   ", "\n" } } do
		local line = string.gsub(stats.Text, "%s+⏱", gaps[1] .. "⏱")
		stats.Text = string.gsub(line, "%s+🧤", gaps[2] .. "🧤")
		below = if gaps[2] == "\n" then 16 else 0
		local needs =
			TextService:GetTextSize(stats.Text, stats.TextSize, stats.Font, Vector2.new(10000, 1000)).X
		if needs <= cardWidth - 18 then -- (14 at its left, 4 at its right)
			break
		end
	end
	stats.Size = UDim2.new(1, -28, 0, 18 + below)
	-- (7B) the job's name wraps to a second line when it must; the card grows to fit it
	local function nameHeight(room: number): number
		return TextService:GetTextSize(
			ui.callJob.Text,
			ui.callJob.TextSize,
			ui.callJob.Font,
			Vector2.new(math.max(room, 40), 1000)
		).Y
	end
	local whole = ui.callWhole
	local tall = nameHeight(cardWidth - (if wide then 28 else 112))
	-- (the tier tag goes when the name would need a third line beside it, as on the bigger phone; and (Level
	-- 15) for a whole property on the smallest phone held upright)
	local tagged = not wide and tall <= 40 and (whole == nil or width >= 270)
	if not wide and not tagged then
		tall = nameHeight(cardWidth - 28)
	end
	local extra = if tall > 40 then 34 elseif tall > 22 then 16 else 0
	ui.callPay.Position = UDim2.fromOffset(14, 32 + extra)
	stats.Position = UDim2.fromOffset(14, 74 + extra)
	-- (Level 15) a whole property's stops, and room for all its customer says about it
	local cardHeight, quoteHeight, paySize = 104 + extra + below, QUOTE, 32
	local drawWhole: ((size: number) -> number)? = nil -- the card with the pay at that size; its height
	-- (2026-12-28, QA's turn 5) what the customer says can need seven lines, not only three
	local saying = TextService:GetTextSize(
		ui.callQuote.Text,
		ui.callQuote.TextSize,
		ui.callQuote.Font,
		Vector2.new(width - 48, 1000)
	).Y + 4
	if whole then
		local function across(words: string, size: number, font: Enum.Font): number
			return TextService:GetTextSize(words, size, font, Vector2.new(1000, 1000)).X
		end
		local inside = cardWidth - 28
		for _, smaller in { 26, 22 } do
			if across(ui.callPay.Text, paySize, ui.callPay.Font) > inside then
				paySize = smaller
			end
		end
		local function draw(size: number): number
			paySize = size
			local both = across(ui.callPay.Text, size, ui.callPay.Font)
				+ across(whole.all, 13, Theme.Fonts.Bold)
			return PropertyView.callCard(callKit, ui.callCard, both + 14 <= inside, 70 + extra, whole)
		end
		drawWhole = draw
		cardHeight = draw(paySize)
		quoteHeight = math.max(quoteHeight, saying)
	else
		PropertyView.callCard(callKit, ui.callCard, false, 0, nil)
	end
	-- (Level 11 fix 2) The caller's place wraps to a second line when it must (the longest,
	-- "Sawyer Lumber & Building Supply, Commerce Park", needs about 320 px on one line); the quote and
	-- the job card move down by that line.
	-- (Level 15: a whole property's card reaches down beside the place, so that ends before it)
	local placeShare = if ui.callWhole then 0.34 else 0.36
	local placeWidth = if wide then placeShare * width - 16 else width - 32
	local placeHeight = TextService:GetTextSize(
		ui.callPlace.Text,
		ui.callPlace.TextSize,
		ui.callPlace.Font,
		Vector2.new(math.max(placeWidth, 40), 1000)
	).Y
	-- (T&L, 2026-12-23) with the district, the bigger sideways phone can need a third line
	local placeExtra = if placeHeight > 20 then math.max(16, math.ceil(placeHeight) - 16) else 0
	local bottom = if wide then -30 elseif state.h < 560 then -26 else -40
	if wide then
		ui.callLabel.Position = UDim2.fromOffset(0, 44)
		ui.callLabel.Size = UDim2.new(0.36, 0, 0, 16)
		-- (on the lowest screens the picture gives way, so a three-line address ends on the phone)
		local faceSize = math.clamp(height - 4 - (64 + 6 + 30 + 18 + placeExtra), 30, 64)
		ui.callPortrait.Position = UDim2.new(0.18, 0, 0, 64)
		ui.callPortrait.Size = UDim2.fromOffset(faceSize, faceSize)
		ui.callFace.TextSize = 24
		ui.callName.Position = UDim2.fromOffset(0, 70 + faceSize)
		ui.callName.Size = UDim2.new(0.36, 0, 0, 30)
		ui.callPlace.Position = UDim2.fromOffset(8, 100 + faceSize)
		ui.callPlace.Size = UDim2.new(placeShare, -16, 0, 18 + placeExtra)
		ui.callQuote.Visible = false
		ui.callCard.Position = UDim2.new(0.34, 0, 0, math.min(46, height - 6 - cardHeight))
		ui.callCard.Size = UDim2.new(cardWidth / width, 0, 0, cardHeight)
	else
		local compact = state.h < 560
		local top = if compact then 40 else 46
		-- The job card must end above Decline and Answer (92 tall, standing on `bottom`): the picture
		-- gives way for it.
		local buttonsTop = height + bottom - 92
		local biggest, cardGap = if compact then 64 else 96, 56
		local room = buttonsTop - (top + 24 + 10 + placeExtra + cardGap + cardHeight)
		if not whole then
			room -= 4
		elseif room < biggest then
			cardGap, room = 50, room + 6 -- (Level 15: three stops on the smallest phone held upright)
			-- (Level 16) a total of $1,000 and more has a row of its own there, and the card would end past its
			-- room: the pay is written smaller, so the total stands beside it as on the other cards
			for _, smaller in { 26, 22 } do
				if drawWhole and room < 30 and smaller < paySize then
					local before = cardHeight
					cardHeight = drawWhole(smaller)
					room += before - cardHeight
				end
			end
		end
		local faceSize = math.clamp(room, 30, biggest)
		-- What an ordinary call's customer says takes the lines it needs: first the room there is, then the
		-- picture gives way (never under 64), which also keeps the card 16 px off the buttons while it can.
		-- Three lines or fewer: laid out as always.
		if not whole and saying > QUOTE then
			local spare = buttonsTop - 6 - (top + 34 + faceSize + placeExtra + 66 + QUOTE + cardHeight)
			if spare >= 0 then
				local less = math.clamp(saying - QUOTE - spare + 10, 0, math.max(faceSize - 64, 0))
				faceSize -= less
				quoteHeight = math.min(saying, QUOTE + spare + less)
			end
		end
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
		-- The quote goes when there's no room for it.
		local afterQuote = y + 66 + quoteHeight
		local quote = (not compact or state.h >= 495) and afterQuote + cardHeight <= buttonsTop - 6
		ui.callQuote.Visible = quote
		ui.callQuote.Position = UDim2.fromOffset(24, y + 58)
		ui.callQuote.Size = UDim2.new(1, -48, 0, quoteHeight)
		ui.callCard.Position = UDim2.fromOffset(16, if quote then afterQuote else y + cardGap)
		ui.callCard.Size = UDim2.new(1, -32, 0, cardHeight)
	end
	ui.callPay.TextSize = paySize
	ui.callName.TextSize = if width < 480 and wide then 20 else 24 -- (the smallest phone's column is narrow)
	-- (without the tier tag, the job's name has the card's width)
	ui.callTag.Visible = tagged
	ui.callJob.Size = UDim2.new(1, if tagged then -112 else -28, 0, math.max(38, 22 + extra))
	for button, at in { [ui.declineButton] = declineAt, [ui.answerButton] = answerAt } do
		button.Size = UDim2.fromOffset(round, round)
		button.Position = UDim2.new(0.5, 0, 0, (64 - round) / 2)
		button.Parent.Position = UDim2.new(at, 0, 1, bottom)
	end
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
	-- (2026-12-13) the wallpaper in use (Phone Studio), over the green gradient, which shows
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
	-- The clock, the Wallet card, the apps and the dock.
	homeScreen = HomeScreen.new(KitModule.new(nil, {}), home, {
		open = openApp,
		track = IconPackApp.watch,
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
	ui.pageGradient = make("UIGradient", {
		Name = "CharcoalPage",
		Rotation = 90,
		Color = ColorSequence.new(rgb(PhoneTokens.COLORS.Charcoal), rgb(PhoneTokens.COLORS.CharcoalDeep)),
		Enabled = false,
		Parent = appView,
	})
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
	-- (a charcoal page names where "‹" goes, and the name is a button too)
	ui.backLabel = make("TextButton", {
		Name = "BackLabel",
		Position = UDim2.fromOffset(40, 37),
		Size = UDim2.fromOffset(0, 44),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = "Home",
		TextColor3 = rgb(PhoneTokens.COLORS.AccentOnDark),
		Font = Theme.Fonts.Bold,
		TextSize = 15,
		Visible = false,
		Parent = appView,
	})
	for _, button in { back, ui.backLabel } do
		button.Activated:Connect(function()
			-- The open app goes back a screen if it can (Shopping's product to its catalog, a Grind
			-- Line customer to the list); at its first screen the phone goes home.
			if shell:back() then
				renderApp()
			else
				goHome()
			end
		end)
	end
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
	ui.cashPill = make("Frame", {
		Name = "Cash",
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = rgb(PhoneTokens.COLORS.CardDark),
		Visible = false,
		Parent = appView,
	}, {
		corner(13),
		make("UIStroke", { Color = rgb(PhoneTokens.COLORS.DividerDark) }),
		make("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 10) }),
		make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	Glyphs.draw(walletKit, ui.cashPill, "Wallet", 14, PhoneTokens.COLORS.AccentOnDark)
	text({
		Name = "Amount",
		LayoutOrder = 2,
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		TextColor3 = rgb(PhoneTokens.COLORS.InkOnDark),
		TextSize = 13,
		Parent = ui.cashPill,
	})
	ui.headerPill = text({ -- (home buying: homeHeader)
		Name = "HeaderPill",
		Size = UDim2.fromOffset(0, 22),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0,
		TextSize = 13,
		Visible = false,
		Parent = appView,
	})
	corner(11).Parent = ui.headerPill
	make("UIPadding", {
		PaddingLeft = UDim.new(0, 9),
		PaddingRight = UDim.new(0, 9),
		Parent = ui.headerPill,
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
	ui.rotateButton = controlButton("Rotate", 40, "", function()
		setRotate(not state.rotate, true)
	end)
	local turn = Glyphs.draw(KitModule.new(nil, {}), ui.rotateButton, "Rotate", 18, PhoneTokens.COLORS.White)
	turn.AnchorPoint = Vector2.new(0.5, 0.5)
	turn.Position = UDim2.fromScale(0.5, 0.5)
	turn.ZIndex = 3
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

	-- (on a charcoal page the navy ones would be lost: a lighter grey, as in the approved picture)
	ui.paintControls = function(dark: boolean)
		for _, button in { ui.closeButton, ui.rotateButton, ui.sizeButton, ui.homeButton } do
			button.BackgroundColor3 = if dark then rgb(PhoneTokens.COLORS.RaisedDark) else C.Navy
		end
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
	local function pull(input: InputObject)
		if
			state.open
			and (
				input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1
			)
		then
			dragStart = input.Position
		end
	end
	handle.InputBegan:Connect(pull)
	-- (2026-12-28) That strip lies over most of the bell, so only the bell's lower edge answered. The bell has
	-- a button of its own above the strip: a tap switches it, and a pull that starts on it is still a pull.
	local bell = make("TextButton", {
		Name = "BellTap",
		Position = UDim2.fromOffset(BEZEL + 56, BEZEL + 2), -- (where statusBar draws the bell)
		Size = UDim2.fromOffset(36, 36),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 21,
		Parent = holder,
	})
	ui.bellTap = bell
	local pressedAt: Vector3? = nil
	bell.InputBegan:Connect(function(input)
		pressedAt = input.Position
		pull(input)
	end)
	bell.Activated:Connect(function(input)
		local from = pressedAt
		pressedAt = nil
		if not from or (input.Position - from).Magnitude < 12 then
			toggleVibrate()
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
			-- (too short a pull changes nothing; if the call ended during the pull, the phone stays away)
			setOpen(state.open and dy < DISMISS_DRAG * state.scale, state.auto)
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
-- an app is open (the expanded phone's rail, or under its Wallet card).
placeControls = function()
	if not ui.closeButton then
		return
	end
	local L = state.layout
	local w, h = L.w, L.h
	local function put(button: GuiObject, x: number?, y: number?, width: number?)
		button.Visible = x ~= nil
		if x and y then
			button.Position = UDim2.fromOffset(x, y)
			button.Size = UDim2.fromOffset(width or 40, 40)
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
		put(ui.sizeButton, 6, h - 90, 84)
		put(ui.homeButton, 6, h - 46)
		put(ui.closeButton, 50, h - 46)
		put(ui.rotateButton)
	elseif L.kind == "Expanded" then
		-- under the Wallet card, as wide as it is
		local left = HomeScreen.INSET
		local across = HomeScreen.RAIL - left * 2
		local half = (across - 8) // 2
		put(ui.sizeButton, left, h - 90, across)
		put(ui.rotateButton, left, h - 46, half)
		put(ui.closeButton, left + half + 8, h - 46, half)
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

	-- Home screen (Phone/HomeScreen). The short phones (sideways, or a short upright one) drop the big
	-- clock and date; the time stays in the status bar. The expanded phone has a rail with the clock and
	-- the Wallet card on the left, all the apps beside it and no dock.
	homeScreen.place({ expanded = expanded, compact = L.compact, width = sw, height = sh })
	ui.homeStatus.Time.Visible = not expanded -- (the rail has the clock)
	ui.homeStatus.RingMode.Position = if expanded
		then UDim2.fromOffset(HomeScreen.RAIL, -1)
		else UDim2.fromOffset(56, 2)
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
	pageLook()
	layoutCall(expanded)
	drawOtherCall()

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
	ui.bellTap.Visible = not expanded and not L.full -- (there the strip isn't over the bell)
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
-- (Home buying, 2026-12-27) Mr. Lockwood's call: over the phone's screen, under the customers' call
-- screen. HomesApp draws it and answers it; this is the phone around it. Only while homes are for sale.
----------------------------------------------------------------------------------------------------

type CallPage = (screen: any, size: { width: number, height: number }) -> (any, (number) -> ())

-- Draws the call that's on the screen, again when the phone turns.
drawOtherCall = function()
	local call = ui.otherCall
	if not call then
		return
	end
	if call.page then
		call.page:Destroy()
	end
	local L = state.layout
	local bezel = if L.full then 0 else BEZEL * 2
	call.page, call.tick = call.draw(ui.otherView, { width = L.w - bezel, height = L.h - bezel })
end

-- Shows the call. Returns what takes it off (`keepUp`: the phone stays up), or nil if the phone is busy: a
-- customer is on the line, or the player is driving (the strip over the road is for job calls) or on a
-- bike (the server doesn't ring them there; one that's up already stays, as a customer's does). `mine`: the
-- player rang him, with the phone up already. `gone`: the phone took it off itself.
local function overCall(draw: CallPage, mine: boolean, gone: () -> ()): ((keepUp: boolean?) -> ())?
	local riding = player:GetAttribute("Riding") == true and not mine
	if calls.ringing or ring.id or ui.otherCall or driving() or riding then
		return nil
	end
	if not ui.otherView then
		ui.otherView = make("Frame", {
			Name = "OtherCall",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = C.White,
			Active = true, -- (a tap beside a button doesn't press what's behind)
			ZIndex = 3,
			Visible = false,
			Parent = ui.screen,
		}, {
			make("UIGradient", {
				Rotation = 90,
				Color = ColorSequence.new(C.Navy, Color3.fromRGB(24, 44, 78)),
			}),
		})
		statusBar(ui.otherView, C.White)
		refreshRingMode()
	end
	local call: any = { draw = draw, gone = gone, mine = mine }
	ui.otherCall = call
	ui.otherView.Visible = true
	holdToasts(true)
	fit() -- (draws it, and sizes its status bar)
	callComesUp()
	if not state.open then
		setOpen(true, true)
	end
	if not mine and not vibrate and ui.ringtone.SoundId ~= "" then
		ui.ringtone.TimePosition = 0
		ui.ringtone:Play()
	end
	task.spawn(function()
		local start = os.clock()
		while ui.otherCall == call do
			local t = os.clock() - start
			call.tick(t)
			if not ring.id then
				local buzz = not mine and (if vibrate then t % 1.4 < 0.6 else t % 2 < 0.35)
				local strength = if vibrate then 4 else 3
				ui.body.Position = if buzz
					then UDim2.fromOffset(math.sin(t * 70) * strength, 0)
					else UDim2.new()
			end
			task.wait()
		end
		if not ring.id then
			ui.body.Position = UDim2.new()
		end
	end)
	call.close = function(keepUp: boolean?)
		if ui.otherCall ~= call then
			return
		end
		ui.otherCall = nil
		ui.otherView.Visible = false
		call.page:Destroy()
		if not ring.id then
			ui.ringtone:Stop()
			holdToasts(false)
			if not keepUp then
				lowerAfterCall()
			end
		end
	end
	return call.close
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

-- (Home buying) Opens the Home app at one of its home buying pages, for the talks at Lakewalk Realty's
-- desks: "find", "home", "designer", "looks", "mine" or "rooms", with a home's id where the page is about
-- one. Nothing happens while homes aren't for sale, or at the wheel (T&L's review).
function PhoneController.OpenHome(page: string, homeId: string?)
	if not driving() then
		HomeApp.open(page, homeId)
	end
end

-- (Milestone 8) A notice on the phone's toast (SocialController's invitation notes).
function PhoneController.Toast(message: string)
	showToast(message)
end

-- Is a call ringing right now? (The level-up card waits for it.)
function PhoneController.IsRinging(): boolean
	return calls.ringing ~= nil or ui.otherCall ~= nil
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
	ShopApps.setUnseen(unlockBadges.Shopping or 0, unlockBadges.Home or 0)
	refreshHome()
end

function PhoneController.Start()
	build()
	-- (P12.2 step 1) The apps PhoneController still draws itself: the Wallet and Contacts.
	for appId, screen in APP_SCREENS do
		shell:add({ id = appId, draw = screen })
	end
	-- Maps (its own module since rowing's Directions, 2026-12-29).
	MapsApp.init({
		card = card,
		sectionTitle = sectionTitle,
		showToast = showToast,
		renderApp = renderApp,
		level = level,
		here = here,
		appId = function()
			return state.appId
		end,
		close = function()
			setOpen(false)
		end,
	})
	for appId in MapsApp.screens do
		shell:add(Shell.legacy(appId, MapsApp :: any))
	end
	-- The Grind Line app (its own module since P12.2 step 1, with the call history of fix 4).
	GrindLineApp.init({
		make = make,
		text = text,
		corner = corner,
		card = card,
		sectionTitle = sectionTitle,
		darkCard = darkCard,
		showToast = showToast,
		renderApp = renderApp,
		stars = stars,
		level = level,
		districtName = function(): string
			return Places.nameOf(Districts, here())
		end,
		markCallsSeen = markCallsSeen,
		calls = function()
			return calls
		end,
		payments = function()
			return payments
		end,
		scrollTop = function()
			ui.appBody.CanvasPosition = Vector2.zero
		end,
	})
	shell:add(GrindLineApp.app)
	-- (Level 15) Whole properties: their cards in the Grind Line app, Mr. Langford's call and his desk.
	PropertyApp.init({
		renderApp = renderApp,
		showToast = showToast,
		calls = function()
			return calls
		end,
		close = function()
			setOpen(false)
		end,
		appId = function()
			return state.appId
		end,
		appView = ui.appView,
		rail = function(): number
			return if state.layout.kind == "Expanded" then RAIL else 0
		end,
		overCall = overCall,
	})
	-- The open app's width in design px.
	local function appWidth(): number
		local L = state.layout
		return L.w - (if L.full then 0 else BEZEL * 2) - (if L.kind == "Expanded" then RAIL else 0) - 28
	end
	-- (Level 17, off) The player's own company: the Business app, Mr. Langford's call about it, and its desks.
	BusinessApp.init({
		renderApp = renderApp,
		scrollTop = function()
			ui.appBody.CanvasPosition = Vector2.zero
		end,
		appId = function()
			return state.appId
		end,
		appView = ui.appView,
		header = headerOf("Business"),
		card = card,
		showToast = showToast,
		isOpen = function(): boolean
			return state.open
		end,
		close = function()
			setOpen(false)
		end,
		openPhone = function(appId: string)
			setOpen(true)
			openApp(appId)
		end,
		width = appWidth,
		calls = function()
			return calls
		end,
		districtName = function(): string
			return Places.nameOf(Districts, here())
		end,
		setDot = function(on: boolean)
			dots.Business = if on then true else nil
			refreshHome()
		end,
		overCall = overCall,
	})
	if BusinessApp.on() then
		shell:add({
			id = "Business",
			show = BusinessApp.reset,
			draw = BusinessApp.draw,
			back = BusinessApp.back,
			hide = BusinessApp.hide,
		})
	end
	-- Shopping and Inventory (Milestone 5.2) live in their own module and draw with these helpers.
	ShopApps.init({
		width = appWidth,
		setBack = setBack,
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
	-- Shopping and Inventory: Shopping starts at its catalog each time it opens or the phone goes home.
	for appId in ShopApps.screens do
		shell:add(Shell.legacy(appId, ShopApps, { resetOnHide = true }))
	end
	shell:everyOpen(function()
		ShopApps.reset()
	end)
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
		-- (Medals, approved by Julie 2026-12-22) the open app's width in design px; is the phone up,
		-- and a redraw that waits until it is; the dot on the app's icon; and the medal notice's
		-- "See it", which isn't offered while the player drives, rides or gets a call
		width = appWidth,
		-- (the charcoal page, 2026-12-23) the app's icon for the page's own header, as the home screen
		-- draws it; what "‹" goes back to; and is this the sideways rail, which has the icon and name
		drawIcon = function(parent: Instance, size: number): GuiObject
			local app = Apps.get("Community") :: Apps.AppDef
			local radius = math.floor(size * 0.29)
			local icon = text({
				Name = "AppIcon",
				Size = UDim2.fromOffset(size, size),
				BackgroundTransparency = 0,
				BackgroundColor3 = rgb(app.color),
				Text = app.icon,
				TextSize = math.floor(size * 0.48),
				Parent = parent,
			})
			corner(radius).Parent = icon
			packPicture(icon, IconPackApp.image(app.id), radius)
			return icon
		end,
		setBack = setBack,
		hasRail = function(): boolean
			return state.layout.kind == "Expanded"
		end,
		isUp = function(): boolean
			return state.open
		end,
		renderWhenUp = function()
			if state.open then
				renderApp()
			else
				state.stale = true
			end
		end,
		setDot = function(on: boolean)
			dots.Community = if on then true else nil
			refreshHome()
		end,
		openMedal = function(id: string?)
			setOpen(true)
			openApp("Community")
			if state.appId == "Community" then
				CommunityApp.showMedal(id)
				renderApp()
			end
		end,
		canOpenMedal = function(): boolean
			local app = Apps.get("Community")
			return app ~= nil
				and Apps.isUnlocked(app, level())
				and not driving()
				and player:GetAttribute("Riding") ~= true -- (on a bike; driving() is vehicles)
				and ring.id == nil
				and calls.ringing == nil
		end,
	})
	for appId in CommunityApp.screens do
		shell:add(Shell.legacy(appId, CommunityApp))
	end
	shell:everyOpen(function()
		CommunityApp.reset()
	end)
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
	shell:everyOpen(function()
		PeopleApp.reset()
	end)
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
	for appId in GarageApp.screens do
		shell:add(Shell.legacy(appId, GarageApp, { resetOnShow = true })) -- asks where the vehicles are now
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
		-- (Home buying) the open app's width in design px and its view (for the bar at a page's foot and
		-- "Are you sure?"), the header, the phone itself, and Mr. Lockwood's call
		width = appWidth,
		appView = ui.appView,
		header = headerOf("Home"),
		openPhone = function(appId: string)
			setOpen(true)
			openApp(appId)
		end,
		isOpen = function(): boolean
			return state.open
		end,
		touch = function(): boolean
			return state.touch
		end,
		overCall = overCall,
	})
	for appId in HomeApp.screens do
		local app = Shell.legacy(appId, HomeApp, { resetOnShow = true })
		app.hide = HomeApp.hide -- (the bar at a page's foot goes with the app)
		shell:add(app)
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
	for appId in MessagesApp.screens do
		shell:add(Shell.legacy(appId, MessagesApp))
	end
	shell:everyOpen(function()
		MessagesApp.reset()
	end)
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
	for appId in SkillsApp.screens do
		shell:add(Shell.legacy(appId, SkillsApp))
	end
	shell:everyOpen(function(appId: string)
		SkillsApp.reset(appId) -- (7.5) the Overview, with the latest history
	end)
	-- The wallpapers (2026-12-13): in Shopping › Phone Studio since 2026-12-21 (ShopApps draws them
	-- there), and the home screen's picture (setWallpaper).
	WallpaperApp.init({
		make = make,
		text = text,
		corner = corner,
		card = ShopApps.studioCard,
		sectionTitle = ShopApps.studioTitle,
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
		isShowing = ShopApps.showingWallpapers,
	})
	Net.event("VehicleUpdate").OnClientEvent:Connect(function(raw: unknown)
		if GarageApp.setView(raw) and state.appId == "Garage" then
			renderApp()
		end
	end)
	-- (Icon packs) the pack in use changed: the home screen, the dock and the open app's header redraw
	IconPackApp.onChange(function()
		refreshHome()
		local open = if state.appId then Apps.get(state.appId) else nil
		if open then
			headerIcon(open)
			if onDarkPage() then
				renderApp() -- (its page draws the icon itself)
			end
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
		if driving() then
			putOtherCallAway()
		end
		if ring.id == nil or not ring.autoOpened then
			return
		end
		if driving() and state.open and state.auto then
			setOpen(false)
		elseif not driving() and not state.open then
			setOpen(true, true)
			callComesUp()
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
		-- (the Grind Line's history shows what each job paid)
		if state.appId == "Bank" or state.appId == "GrindLine" then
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
			-- Keep "5 min ago" on recent calls current while the app is on screen.
			if ticks % 30 == 0 and state.open and state.appId == "GrindLine" and #calls.recent > 0 then
				renderApp()
			end
			task.wait(1)
		end
	end)
end

return PhoneController
