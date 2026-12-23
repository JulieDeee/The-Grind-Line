--!strict
-- The Contacts app's People tab (Milestone 8; docs/gameplay/MILESTONE_8_PLAN.md, sections 4 and 7):
--   * Customers: the customers you've met (PhoneController draws them, as before);
--   * People: the other players in this server, friends first, leaving out anyone either side has
--     blocked. Tap one for their public profile (PlayerCardService), with Invite to an event while
--     one is gathering, Block, and "Invite friends" (Roblox's own game invite).
-- Under the list: "See my profile" (what others see), "Who can invite me" and "Show career
-- earnings". The server decides everything; nothing a player writes is shown, only Roblox names.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")

local Achievements = require(ReplicatedStorage.Shared.Config.Achievements)
local Districts = require(ReplicatedStorage.Shared.Config.Districts)
local Events = require(ReplicatedStorage.Shared.Config.Events)
local Qualifications = require(ReplicatedStorage.Shared.Config.Qualifications)
local Skills = require(ReplicatedStorage.Shared.Config.Skills)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local Invites = require(ReplicatedStorage.Shared.Util.Invites)
local MedalView = require(ReplicatedStorage.Shared.Util.MedalView)
local Net = require(ReplicatedStorage.Shared.Net)
local Theme = require(ReplicatedStorage.Shared.Theme)
local EventController = require(script.Parent.EventController)
local Medal = require(script.Parent.Medal)
local SocialController = require(script.Parent.SocialController)
local AchievementsView = require(script.Parent.Parent.Phone.AchievementsView)
local KitModule = require(script.Parent.Parent.Phone.Kit)

local player = Players.LocalPlayer
local C = Theme.Colors

local VIOLET_RGB = { 109, 40, 217 } -- the Contacts app's own colour
local VIOLET = Color3.fromRGB(VIOLET_RGB[1], VIOLET_RGB[2], VIOLET_RGB[3])
local VIOLET_LIGHT = Color3.fromRGB(237, 233, 254)
local INK_MUTED = Color3.fromRGB(81, 98, 122)
local TOUCH = 44

local PeopleApp = {}

type Tab = "Customers" | "People"
local ctx: { [string]: any } = {}
local tab: Tab = "Customers"
local viewing: number? = nil -- the user id whose profile is open
-- On that profile: the medal looked at, and whether all their medals are listed.
local medal: string? = nil
local allMedals = false
local people: { { [string]: any } }? = nil -- the server's list (nil: not asked yet)
local loadingPeople = false
local profiles: { [number]: any } = {} -- user id -> card (false: couldn't be shown)
local loadingProfile: { [number]: boolean } = {}
local pendingSetting: { [string]: any } = {}

local function headshot(userId: number): string
	return `rbxthumb://type=AvatarHeadShot&id={userId}&w=150&h=150`
end

local function label(props: { [string]: any }): TextLabel
	local base: { [string]: any } = {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextColor3 = C.Navy,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
	for k, v in props do
		base[k] = v
	end
	return ctx.text(base)
end

local function column(parent: Instance, order: number, padding: number, color: Color3?): Frame
	local f = ctx.make("Frame", {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = color or C.White,
		Parent = parent,
	}, {
		ctx.corner(14),
		ctx.make("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
		}),
		ctx.make("UIListLayout", { Padding = UDim.new(0, padding), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	return f
end

local function button(
	parent: Instance,
	order: number,
	caption: string,
	style: "primary" | "quiet" | "danger",
	onPress: () -> ()
): TextButton
	local primary = style == "primary"
	local ink = if style == "danger" then Color3.fromRGB(185, 28, 28) else VIOLET
	local b = ctx.make("TextButton", {
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, TOUCH),
		BackgroundColor3 = if primary then VIOLET else C.White,
		Text = caption,
		TextColor3 = if primary then C.White else ink,
		Font = Theme.Fonts.Bold,
		TextSize = 15,
		TextWrapped = true,
		Parent = parent,
	}, { ctx.corner(12) })
	if not primary then
		ctx.make("UIStroke", {
			Color = ink,
			Thickness = 1.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = b,
		})
	end
	b.Activated:Connect(onPress)
	return b
end

local function tabBar(body: Instance)
	local bar = ctx.make("Frame", {
		Name = "Tabs",
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, TOUCH + 6),
		BackgroundColor3 = C.White,
		Parent = body,
	}, {
		ctx.corner(14),
		ctx.make("UIPadding", {
			PaddingLeft = UDim.new(0, 3),
			PaddingRight = UDim.new(0, 3),
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
		}),
		ctx.make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	for i, id in { "Customers", "People" } :: { Tab } do
		local selected = id == tab
		local b = ctx.make("TextButton", {
			Name = id,
			LayoutOrder = i,
			Size = UDim2.fromScale(0.5, 1),
			BackgroundColor3 = VIOLET,
			BackgroundTransparency = if selected then 0 else 1,
			AutoButtonColor = not selected,
			Text = id,
			TextColor3 = if selected then C.White else INK_MUTED,
			Font = Theme.Fonts.Bold,
			TextSize = 13,
			Parent = bar,
		}, { ctx.corner(11) })
		b.Activated:Connect(function()
			if tab ~= id or viewing then
				tab = id
				viewing = nil
				if id == "People" then
					PeopleApp.refresh()
				end
				ctx.renderApp()
				ctx.scrollTop()
			end
		end)
	end
end

----------------------------------------------------------------------------------------------------
-- Data from the server
----------------------------------------------------------------------------------------------------

local function isShowing(): boolean
	return ctx.appId and ctx.appId() == "Contacts" and tab == "People"
end

function PeopleApp.refresh()
	if loadingPeople then
		return
	end
	loadingPeople = true
	task.spawn(function()
		local ok, list = pcall(function()
			return Net.func("GetPeople"):InvokeServer()
		end)
		loadingPeople = false
		if ok and type(list) == "table" then
			people = list
		elseif people == nil then
			people = {}
		end
		if isShowing() and not viewing then
			ctx.renderApp()
		end
	end)
end

local function loadProfile(userId: number)
	if loadingProfile[userId] then
		return
	end
	loadingProfile[userId] = true
	task.spawn(function()
		local ok, card = pcall(function()
			return Net.func("GetProfile"):InvokeServer(userId)
		end)
		loadingProfile[userId] = nil
		profiles[userId] = if ok and type(card) == "table" then card else false
		if isShowing() and viewing == userId then
			ctx.renderApp()
		end
	end)
end

local function openProfile(userId: number)
	viewing = userId
	medal, allMedals = nil, false
	profiles[userId] = nil -- always fresh
	loadProfile(userId)
	ctx.renderApp()
	ctx.scrollTop()
end

-- The events players can be invited to now (gathering, or starting within their reminder time).
local function invitable(): { { id: string, name: string, icon: string } }
	local t = Workspace:GetServerTimeNow()
	local list = {}
	for _, view in EventController.getViews() do
		local event = Events.byId[view.id]
		if event then
			local soon = view.phase == "Upcoming"
				and type(view.start) == "number"
				and view.start - t <= (event.notifyBefore or 0)
			if view.phase == "Gathering" or soon then
				table.insert(list, { id = event.id, name = event.displayName, icon = event.icon })
			end
		end
	end
	return list
end

----------------------------------------------------------------------------------------------------
-- People list
----------------------------------------------------------------------------------------------------

local function personRow(parent: Instance, order: number, p: { [string]: any })
	local row = ctx.make("TextButton", {
		Name = "Person",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, 64),
		BackgroundColor3 = C.White,
		AutoButtonColor = true,
		Text = "",
		Parent = parent,
	}, { ctx.corner(14) })
	ctx.make("ImageLabel", {
		Position = UDim2.fromOffset(10, 8),
		Size = UDim2.fromOffset(48, 48),
		BackgroundColor3 = VIOLET_LIGHT,
		Image = headshot(p.userId),
		Parent = row,
	}, { ctx.corner(24) })
	label({
		Position = UDim2.fromOffset(68, 10),
		Size = UDim2.new(1, -78, 0, 20),
		AutomaticSize = Enum.AutomaticSize.None,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextWrapped = false,
		Text = if p.friend then `{p.displayName}  · Friend` else p.displayName,
		TextSize = 15,
		Parent = row,
	})
	label({
		Position = UDim2.fromOffset(68, 32),
		Size = UDim2.new(1, -78, 0, 18),
		AutomaticSize = Enum.AutomaticSize.None,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextWrapped = false,
		Text = `@{p.name}  ·  Level {p.level}`,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = row,
	})
	row.Activated:Connect(function()
		openProfile(p.userId)
	end)
end

local function inviteFriends()
	task.spawn(function()
		local ok, can = pcall(function()
			return SocialService:CanSendGameInviteAsync(player)
		end)
		if ok and can then
			pcall(function()
				SocialService:PromptGameInvite(player)
			end)
		else
			ctx.showToast("Invitations aren't available on this device")
		end
	end)
end

-- "Who can invite me": three choices, the selected one filled.
local function inviteSetting(parent: Instance, order: number)
	local box = column(parent, order, 6)
	label({ LayoutOrder = 1, Text = "✉️  Who can invite me", TextSize = 14, Parent = box })
	label({
		LayoutOrder = 2,
		Text = "Invitations to community events. The sender is never told you said no.",
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = box,
	})
	local current = pendingSetting.InviteFrom or Invites.setting(player:GetAttribute("InviteFrom"))
	for i, id in Invites.SETTINGS do
		local selected = id == current
		local b = ctx.make("TextButton", {
			Name = id,
			LayoutOrder = 2 + i,
			Size = UDim2.new(1, 0, 0, TOUCH),
			BackgroundColor3 = if selected then VIOLET else C.OffWhite,
			AutoButtonColor = not selected,
			Text = (if selected then "●  " else "○  ") .. Invites.SETTING_LABEL[id],
			TextColor3 = if selected then C.White else C.Navy,
			Font = Theme.Fonts.Bold,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = box,
		}, {
			ctx.corner(12),
			ctx.make("UIPadding", { PaddingLeft = UDim.new(0, 12) }),
		})
		b.Activated:Connect(function()
			if id ~= current then
				pendingSetting.InviteFrom = id
				Net.event("SetSetting"):FireServer("InviteFrom", id)
				ctx.showToast(`Invitations: {Invites.SETTING_LABEL[id]}`)
				ctx.renderApp()
			end
		end)
	end
end

local function earningsSwitch(parent: Instance, order: number)
	local on = if pendingSetting.ShowEarnings ~= nil
		then pendingSetting.ShowEarnings
		else player:GetAttribute("ShowEarnings") == true
	local row = ctx.make("TextButton", {
		Name = "ShowEarnings",
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = C.White,
		AutoButtonColor = true,
		Text = "",
		Parent = parent,
	}, {
		ctx.corner(14),
		ctx.make("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 74),
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
		}),
		ctx.make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	label({ LayoutOrder = 1, Text = "💵  Show career earnings", TextSize = 14, Parent = row })
	label({
		LayoutOrder = 2,
		Text = "On your profile. Your Wallet is never shown.",
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = row,
	})
	local track = ctx.make("Frame", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 62, 0.5, 0),
		Size = UDim2.fromOffset(50, 30),
		BackgroundColor3 = if on then VIOLET else Color3.fromRGB(203, 213, 225),
		Parent = row,
	}, { ctx.corner(15) })
	ctx.make("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = if on then UDim2.new(1, -27, 0.5, 0) else UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = C.White,
		Parent = track,
	}, { ctx.corner(12) })
	row.Activated:Connect(function()
		pendingSetting.ShowEarnings = not on
		Net.event("SetSetting"):FireServer("ShowEarnings", not on)
		ctx.showToast(if on then "Career earnings hidden" else "Career earnings shown on your profile")
		ctx.renderApp()
	end)
end

local function peopleTab(body: Instance)
	local list = people
	if list == nil then
		PeopleApp.refresh()
		ctx.card(body, 1, "Looking around…", "Finding the other players in this server.")
		return
	end
	ctx.sectionTitle(body, 1, `Here now  ·  {#list}`)
	if #list == 0 then
		ctx.card(body, 2, "No one else is here yet", "Other players in this server show up here.")
	end
	for i, p in list do
		personRow(body, 1 + i, p)
	end
	local n = #list + 3
	button(body, n, "👋  Invite friends to play", "quiet", inviteFriends)
	ctx.sectionTitle(body, n + 1, "You")
	button(body, n + 2, "See my profile", "quiet", function()
		openProfile(player.UserId)
	end)
	inviteSetting(body, n + 3)
	earningsSwitch(body, n + 4)
end

----------------------------------------------------------------------------------------------------
-- A profile
----------------------------------------------------------------------------------------------------

local function stat(parent: Instance, order: number, title: string, value: string)
	local row = ctx.make("Frame", {
		LayoutOrder = order,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = parent,
	})
	label({
		Size = UDim2.fromScale(0.55, 0),
		Text = title,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 13,
		Parent = row,
	})
	label({
		Position = UDim2.fromScale(0.55, 0),
		Size = UDim2.fromScale(0.45, 0),
		Text = value,
		Font = Theme.Fonts.Bold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = row,
	})
end

local function sinceText(since: number): string
	if since <= 0 then
		return "—"
	end
	local d = os.date("*t", since) :: any
	local months = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }
	return `{months[d.month]} {d.year}`
end

-- Their medals: the three on the card, "See all" and a medal's own page (Julie, 2026-12-22). Only
-- what the server puts on the card is here: which medals, never their dates or progress.
local medalDeps: AchievementsView.Deps? = nil
local function depsOf(): AchievementsView.Deps
	if not medalDeps then
		medalDeps = {
			kit = KitModule.new(nil, { accent = VIOLET_RGB }),
			achievements = Achievements,
			districts = MedalView.districtNames(Districts :: any),
			medal = Medal.new,
			date = function()
				return ""
			end,
		}
	end
	return medalDeps :: AchievementsView.Deps
end

local function look(id: string?, all: boolean)
	medal, allMedals = id, all
	ctx.renderApp()
	ctx.scrollTop()
end

-- The three medals they picked, or their three rarest (an older server's card has no picks).
local function shownMedals(achievements: { [string]: any }): { string }
	if type(achievements.shown) == "table" then
		return achievements.shown
	end
	local owned = {}
	for _, id in achievements.earned do
		owned[id] = { at = 0 }
	end
	return MedalView.best(Achievements.LIST :: any, owned, MedalView.CARD_MAX)
end

local function medalCase(body: Instance, order: number, achievements: { [string]: any })
	AchievementsView.case(body, order, depsOf(), {
		shown = shownMedals(achievements),
		earned = #achievements.earned,
		total = achievements.total,
	}, {
		open = function(id: string)
			look(id, false)
		end,
		seeAll = function()
			look(nil, true)
		end,
	})
end

-- A medal's page, or the list of all of them, in place of the profile.
local function medalPages(body: Instance, card: { [string]: any }, mine: boolean)
	local id, all = medal, allMedals
	if id then
		button(body, 1, if all then "‹  All medals" else `‹  {card.displayName}`, "quiet", function()
			look(nil, all)
		end)
		AchievementsView.publicPage(
			body,
			2,
			depsOf(),
			id,
			if mine
				then "Other players don't see your dates or progress."
				else "Their dates and progress are private."
		)
		return
	end
	button(body, 1, `‹  {card.displayName}`, "quiet", function()
		look(nil, false)
	end)
	ctx.sectionTitle(body, 2, `Medals  ·  {#card.achievements.earned} of {card.achievements.total}`)
	AchievementsView.earnedList(body, 3, depsOf(), card.achievements.earned, nil, function(pick: string)
		look(pick, true)
	end)
end

local function profilePage(body: Instance, userId: number)
	local mine = userId == player.UserId
	local open = profiles[userId]
	if open and (medal or allMedals) then
		medalPages(body, open, mine)
		return
	end
	button(body, 1, if mine then "‹  Back" else "‹  People", "quiet", function()
		viewing = nil
		PeopleApp.refresh()
		ctx.renderApp()
		ctx.scrollTop()
	end)
	local card = profiles[userId]
	if card == nil then
		ctx.card(body, 2, "Loading profile…")
		return
	elseif card == false then
		ctx.card(body, 2, "Profile not available", "They may have left the server.")
		return
	end

	-- the header: picture, names, level and title
	local head = column(body, 2, 4)
	ctx.make("ImageLabel", {
		LayoutOrder = 1,
		Size = UDim2.fromOffset(72, 72),
		BackgroundColor3 = VIOLET_LIGHT,
		Image = headshot(userId),
		Parent = head,
	}, { ctx.corner(36) })
	label({ LayoutOrder = 2, Text = card.displayName, TextSize = 18, Parent = head })
	label({
		LayoutOrder = 3,
		Text = `@{card.name}`,
		TextColor3 = INK_MUTED,
		Font = Theme.Fonts.Medium,
		TextSize = 12,
		Parent = head,
	})
	label({
		LayoutOrder = 4,
		Text = `Level {card.level}  ·  {card.stars} ★`
			.. (if card.title then `\n🏅  {card.title}` else ""),
		TextColor3 = VIOLET,
		TextSize = 14,
		Parent = head,
	})

	-- what they can do
	if not mine then
		local order = 3
		for _, event in invitable() do
			button(body, order, `{event.icon}  Invite to the {event.name}`, "primary", function()
				task.spawn(function()
					local ok, result = pcall(function()
						return Net.func("SendInvite"):InvokeServer(userId, "Event", event.id)
					end)
					local message = if ok
							and type(result) == "table"
							and type(result.message) == "string"
						then result.message
						else "That didn't go through"
					ctx.showToast(message)
				end)
			end)
			order += 1
		end
	end

	medalCase(body, 9, card.achievements)

	-- the career
	ctx.sectionTitle(body, 10, "Career")
	local career = column(body, 11, 6)
	stat(career, 1, "Jobs finished", tostring(card.career.jobs))
	stat(career, 2, "Perfect jobs", tostring(card.career.perfect))
	stat(career, 3, "Professional XP", tostring(card.career.professionalXp))
	stat(career, 4, "Packages delivered", tostring(card.career.packages))
	if card.career.earnings then
		stat(career, 5, "Career earnings", Format.cash(card.career.earnings))
	end
	for i, skill in card.career.topSkills do
		stat(
			career,
			5 + i,
			if i == 1 then "Top skills" else "",
			if skill.level
				then `{skill.icon} {skill.name}\nLevel {skill.level}` -- own line: a phone-width row can't split it
				else `{skill.icon} {skill.name}`
		)
	end
	-- (Milestone 9) certificates and courses held, by skill
	local function skillsOf(ids: { string }?, byId: { [string]: any }): string?
		local names = {}
		for _, id in ids or {} do
			local q = byId[id]
			local s = nil
			for _, skill in Skills.LIST do
				if q and skill.id == q.skill then
					s = skill
				end
			end
			if s then
				table.insert(names, `{s.icon} {s.name}`)
			end
		end
		return if #names > 0 then table.concat(names, ", ") else nil
	end
	local certified = skillsOf(card.career.certified, Qualifications.certificationById)
	if certified then
		stat(career, 9, "Certified", certified)
	end
	local trained = skillsOf(card.career.trained, Qualifications.courseById)
	if trained then
		stat(career, 10, "Trained", trained)
	end
	stat(career, 11, "Working since", sinceText(card.since))

	ctx.sectionTitle(body, 20, "Community")
	local community = column(body, 21, 6)
	stat(community, 1, "Fitness level", tostring(card.fitness.level))
	stat(community, 2, "Running Club runs", tostring(card.fitness.runs))
	local weeks = tonumber(card.career.weeklyGoals) or 0
	if weeks > 0 then
		stat(community, 5, "Weekly goals", `🎯 {weeks} {if weeks == 1 then "week" else "weeks"} completed`)
	end

	ctx.sectionTitle(body, 30, "Lifestyle")
	local life = column(body, 31, 6)
	stat(life, 1, "Home", card.lifestyle.home)
	stat(life, 2, "Furniture and decor", tostring(card.lifestyle.pieces))
	stat(life, 3, "Vehicle", card.lifestyle.vehicle or "On foot")

	if mine then
		ctx.card(
			body,
			40,
			"This is what other players see",
			"Your Wallet, belongings and home layout are never shown."
				.. (if card.career.earnings then "" else " Career earnings are hidden.")
		)
	else
		local target = Players:GetPlayerByUserId(userId)
		if target then
			button(body, 40, "Block", "danger", function()
				pcall(function()
					StarterGui:SetCore("PromptBlockPlayer", target)
				end)
			end)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- The screen
----------------------------------------------------------------------------------------------------

-- Draws the Contacts app: the tabs, then the customers (`customers`) or the People tab.
function PeopleApp.draw(body: Instance, customers: (body: Instance) -> ())
	tabBar(body)
	if tab == "Customers" then
		customers(body)
	elseif viewing then
		profilePage(body, viewing)
	else
		peopleTab(body)
	end
end

-- (8.2) Straight to the People list (the Community app's "Invite players here").
function PeopleApp.showPeople()
	tab = "People"
	viewing = nil
	PeopleApp.refresh()
end

-- The app was opened: it starts on Customers.
function PeopleApp.reset()
	tab = "Customers"
	viewing = nil
end

function PeopleApp.init(context: { [string]: any })
	ctx = context
	local function changed()
		if isShowing() then
			if viewing and not Players:GetPlayerByUserId(viewing) then
				profiles[viewing] = false
			end
			PeopleApp.refresh()
		end
	end
	Players.PlayerAdded:Connect(changed)
	Players.PlayerRemoving:Connect(function(p)
		profiles[p.UserId] = nil
		task.defer(changed)
	end)
	SocialController.onBlockedChanged(function()
		if viewing and viewing ~= player.UserId then
			viewing = nil
		end
		changed()
	end)
	for _, name in { "InviteFrom", "ShowEarnings" } do
		player:GetAttributeChangedSignal(name):Connect(function()
			pendingSetting[name] = nil
			if isShowing() then
				ctx.renderApp()
			end
		end)
	end
	-- the invite buttons come and go with the events' windows (checked every few seconds, redrawn
	-- only when the list changes)
	local shown = ""
	task.spawn(function()
		while true do
			task.wait(2)
			local ids = {}
			for _, e in invitable() do
				table.insert(ids, e.id)
			end
			local now = table.concat(ids, ",")
			if now ~= shown then
				shown = now
				if isShowing() and viewing and viewing ~= player.UserId then
					ctx.renderApp()
				end
			end
		end
	end)
end

return PeopleApp
