-- (Level 17, off; Department 12) A player's own company on their screen: the Business app, Mr. Langford's call
-- about it, the cards at the registration and contracts desks and at the unit's door, and the license. Julie
-- approved the pages "so far" on 2026-12-31 and looks again in the game before they open.
--
-- What's on each page is Util/CompanyPages' and how it looks Phone/BusinessView's. The server decides everything
-- (docs/business/COMPANY_STEP_1.md): every price, level and count comes from it, and what it answers is shown as
-- it is. What this file needs from it is listed in docs/business/COMPANY_PAGES_PHONE.md.
--   * One request at a time: "One moment…" until the answer is there.
--   * A typed name is checked once, when the player has finished typing, and only a name the server has said yes to
--     goes on the sign.
--   * (Level 18) An employee has no screen of their own: the jobs board's card, the Team tab, and a line here and there.
--   * A visit's stops are on the job card (HudController) and at the top of the Grind Line app (PropertyApp).
--
-- Nothing here does anything while Levels.COMPANIES is off, or missing.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Achievements = require(ReplicatedStorage.Shared.Config.Achievements)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local NPCs = require(ReplicatedStorage.Shared.Config.NPCs)
local CompanyPages = require(ReplicatedStorage.Shared.Util.CompanyPages)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local PropertyPages = require(ReplicatedStorage.Shared.Util.PropertyPages)
local Net = require(ReplicatedStorage.Shared.Net)
local ActionBar = require(script.Parent.Parent.Phone.ActionBar)
local BusinessView = require(script.Parent.Parent.Phone.BusinessView)
local CallPage = require(script.Parent.Parent.Phone.CallPage)
local KitModule = require(script.Parent.Parent.Phone.Kit)
local PropertyView = require(script.Parent.Parent.Phone.PropertyView)
local HudController = require(script.Parent.HudController)
local Medal = require(script.Parent.Medal)
local NavigationController = require(script.Parent.NavigationController)

local BusinessApp = {}

local player = Players.LocalPlayer
local FAILED = "That didn't work. Please try again"
local MEDAL = "FirstCompany" -- Open for Business, once it's in Config/Achievements
local AFTER_REWARD = 3.6 -- seconds: a finished job's own card has gone by then (HudController)
local AFTER_START = 0.8 -- the job card, which puts a notice away as it comes, is up
local WALKED_OFF = 14 -- studs from where a card opened, when the server says nothing nearer

local ctx: { [string]: any } = {}
local kit: any = nil
local view: any = nil -- how things stand (GetCompany's)
local stop: PropertyPages.At? = nil -- the visit's stop that's under way
local asking: string? = nil -- the step that's with the server
local ringing = false -- a customer's call has the phone
local working = false -- a job is under way

-- The app: the open tab, the pages over it, and the question over those.
type Page = { page: string, id: string? }
type Pages = { tab: number, span: number, stack: { Page }, question: any }
local pages: Pages = { tab = 1, span = 1, stack = {}, question = nil }
local sheetNow: any = nil
local finished: any = nil -- { npcId, pay }: a contract just finished, still to be said

local naming: CompanyPages.Naming = { typed = "" }
local typing: any = nil -- the name's box while the player is in it: the page isn't drawn under their fingers

local desk: { [string]: any }? = nil -- the card that's up (openDesk)
local license = false
local deskGui: ScreenGui? = nil
local licenseGui: ScreenGui? = nil

local drawDesk: () -> ()
local drawLicense: () -> ()

-- (Config/Levels gets its switch with the server's part; without it, it's off)
function BusinessApp.on(): boolean
	return (Levels :: any).COMPANIES == true
end

local function face(npcId: string): CompanyPages.Face
	local npc = NPCs[npcId]
	return {
		id = npcId,
		name = if npc then npc.displayName else "A customer",
		portrait = npc and npc.portrait or nil,
	}
end

local tools: CompanyPages.Tools = {
	cash = Format.cash,
	face = face,
	day = function(at)
		return Format.date(at)
	end,
	date = function(at)
		return Format.date(at, true)
	end,
}

local function nothing() end

-- A short notice where the player is looking: on the phone, or under the job card.
local function say(message: string)
	if ctx.isOpen() then
		ctx.showToast(message)
	else
		HudController.Say(message)
	end
end

----------------------------------------------------------------------------------------------------
-- The server
----------------------------------------------------------------------------------------------------

local function redraw()
	if ctx.appId() == "Business" and not typing then
		ctx.renderApp()
	end
	if desk and not typing then
		drawDesk()
	end
end

local function setView(now: any)
	if type(now) == "table" then
		view = now
		redraw()
		if license and licenseGui and not licenseGui.Enabled then
			drawLicense() -- (it's theirs, and now it's known what's on it)
		end
	end
end

local function tell(action: string, request: { [string]: any }?): any
	local ok, result = pcall(function()
		return Net.func("CompanyAct"):InvokeServer(action, request)
	end)
	if ok and type(result) == "table" then
		setView(result.view)
		return result
	end
	return { ok = false, message = FAILED }
end

-- A step the player asked for, one at a time. `done` when it went through; else `no` with why not (or a notice).
local function ask(
	action: string,
	request: { [string]: any }?,
	done: (result: any) -> (),
	no: ((message: string, reason: string?) -> ())?
)
	if asking then
		return
	end
	asking = action
	redraw()
	task.spawn(function()
		local result = tell(action, request)
		asking = nil
		if result.ok == true then
			done(result)
		else
			local message: string = if type(result.message) == "string" then result.message else FAILED
			if no then
				no(message, result.reason)
			else
				say(message)
			end
		end
		redraw()
	end)
end

----------------------------------------------------------------------------------------------------
-- The way there
----------------------------------------------------------------------------------------------------

type Place = { name: string, at: { number }, radius: number? }

-- `which`: view.places' "desk" (registration), "unit" (theirs, or one that's free), "contracts", "board" (the jobs
-- board). nil: it isn't there.
local function placeOf(which: string): Place?
	return view and view.places and view.places[which]
end

local function goTo(which: string)
	local place: Place? = placeOf(which)
	if not place then
		say(FAILED)
		return
	end
	NavigationController.setDirections(
		Vector3.new(place.at[1], place.at[2], place.at[3]),
		place.name,
		place.radius or 8
	)
	say(`Follow the gold trail to {place.name}`)
	if ctx.isOpen() then
		task.delay(0.6, ctx.close)
	end
end

----------------------------------------------------------------------------------------------------
-- Naming it: at the desk, and later on the phone
----------------------------------------------------------------------------------------------------

local function startNaming(company: CompanyPages.Company?)
	naming = { typed = "" }
	typing = nil
	if company then
		naming = { typed = company.name, sign = company.name }
		for _, r in view.ready do
			if r.name == company.name and r.kind == company.kind then
				naming.ready = r.id
			end
		end
	end
end

local function pickReady(id: string, name: string)
	if not naming.checking then
		typing = nil
		naming = { typed = name, ready = id, sign = name }
		redraw()
	end
end

-- They've finished typing (Enter, or a tap beside the box): is it a name the sign may show?
local function checkName(typed: string)
	typed = string.gsub(typed, "^%s*(.-)%s*$", "%1")
	if naming.sign and naming.typed == typed then
		redraw()
		return
	end
	local mine: CompanyPages.Naming = { typed = typed }
	naming = mine
	if typed == "" or asking then
		redraw()
		return
	end
	mine.checking = true
	ask("CheckName", { name = typed }, function()
		mine.checking, mine.sign = nil, typed
	end, function(message, reason)
		mine.checking, mine.wrong = nil, message
		-- (nothing's wrong with the name itself: too soon after the last one, or the answer never came)
		mine.again = reason == nil or reason == "Soon" or reason == "Busy" or reason == "Unknown"
	end)
end

-- On a phone the letters come up over the lower half of the screen: a card with the box under them moves up.
local function overKeyboard()
	local card = deskGui and deskGui:FindFirstChild("Card") :: any
	if not card then
		return
	end
	local up = 0
	if typing and typing:IsDescendantOf(card) and UserInputService.OnScreenKeyboardVisible then
		local at = card.Position.Y.Offset
		local under = typing.AbsolutePosition.Y - at + typing.AbsoluteSize.Y + 12
		-- (the letters' place counts from the glass's top, the card's from under Roblox's own buttons)
		local letters = UserInputService.OnScreenKeyboardPosition.Y - GuiService:GetGuiInset().Y
		up = math.min(0, letters - under)
	end
	card.Position = UDim2.new(0.5, 0, 0.5, up)
end

local boxNow: any = nil -- the one that's on the screen

local function listen(box: any, count: any, width: number)
	boxNow = box
	box.Focused:Connect(function()
		typing = box
		overKeyboard()
	end)
	box:GetPropertyChangedSignal("Text"):Connect(function()
		local short = CompanyPages.trimmed(box.Text)
		if short ~= box.Text then
			box.Text = short -- (and this comes round again)
			return
		end
		count.Text = CompanyPages.counted(short)
		box.TextSize = BusinessView.nameSize(short, width)
		if short ~= naming.typed then
			naming = { typed = short } -- (kept, if the page is drawn again meanwhile)
		end
	end)
	box.FocusLost:Connect(function()
		if typing ~= box or boxNow ~= box or not box:IsDescendantOf(player.PlayerGui) then
			return -- (a ready name was tapped, or the page is gone or was drawn again)
		end
		typing = nil
		overKeyboard()
		checkName(box.Text)
	end)
end

local function nameModel(kind: string, on: { use: () -> (), back: () -> (), close: (() -> ())? }): any
	return CompanyPages.name(view, kind, naming, asking ~= nil and not naming.checking, {
		use = function()
			if naming.sign then
				on.use()
			else
				checkName(naming.typed) -- (the check never got an answer the first time)
			end
		end,
		back = on.back,
		close = on.close,
		ready = pickReady,
		box = listen,
	})
end

-- What the server takes: a ready name's id, or the words it has checked.
local function theName(): { name: string?, ready: string? }
	return if naming.ready then { ready = naming.ready } else { name = naming.sign }
end

----------------------------------------------------------------------------------------------------
-- The Business app
----------------------------------------------------------------------------------------------------

local function closeSheet()
	if sheetNow then
		sheetNow.close()
		sheetNow = nil
	end
end

local function render()
	ctx.renderApp()
	ctx.scrollTop()
end

local function toTab(i: number)
	pages.tab, pages.stack = i, {}
	render()
end

local function open(page: string, id: string?)
	table.insert(pages.stack, { page = page, id = id })
	render()
end

local function back()
	table.remove(pages.stack)
	render()
end

-- "Leave the rest?": the question first, then the step.
local function question(q: CompanyPages.Question, yes: () -> ())
	pages.question = { q = q, yes = yes }
	ctx.renderApp()
end

local function answerQuestion(yes: boolean)
	local asked = pages.question
	pages.question = nil
	if asked and yes then
		asked.yes()
	end
	ctx.renderApp()
end

local function start(contract: string)
	ask("Start", { contract = contract }, function()
		ctx.close() -- (the trail to the stop is in view)
	end)
end

local function later()
	ask("Later", nil, nothing)
end

local function offerOf(id: string?): CompanyPages.Offer?
	local company: CompanyPages.Company? = view and view.company
	local offers: { CompanyPages.Offer } = if company then company.offers else {}
	for _, offer in offers do
		if offer.id == id then
			return offer
		end
	end
	return nil
end

local function stopWords(at: PropertyPages.At): string
	return `{PropertyPages.at(at)}  ·  {at.stop}`
end

local function now(): CompanyPages.Now
	return {
		busy = asking,
		onJob = ctx.calls().active ~= nil,
		at = if stop then { id = stop.id, says = stopWords(stop), free = stop.free } else nil,
	}
end

type Built = { page: string, model: any, title: string? }

local BUILD: { [string]: (page: Page) -> Built? } = {}

-- (Level 18) The way to the jobs board, once it's there.
local function toBoard(): (() -> ())?
	return if placeOf("board")
		then function()
			goTo("board")
		end
		else nil
end

BUILD.company = function()
	return {
		page = "company",
		model = CompanyPages.company(view, tools, now(), {
			tab = toTab,
			start = start,
			later = later,
			offers = function()
				toTab(2)
			end,
			desk = function()
				goTo("desk")
			end,
			unit = if placeOf("unit")
				then function()
					goTo("unit")
				end
				else nil,
			board = toBoard(),
			customers = function()
				open("customers")
			end,
			rename = function()
				startNaming(view.company)
				open("rename")
			end,
		}),
	}
end

BUILD.contracts = function()
	return {
		page = "contracts",
		model = CompanyPages.contracts(view, tools, now(), {
			tab = toTab,
			open = function(id)
				open("sign", id)
			end,
			start = start,
			later = later,
			leave = function(c)
				question(CompanyPages.leaving(c), function()
					ask("Skip", { contract = c.id }, nothing)
				end)
			end,
			stop = function(c)
				question(CompanyPages.ending(c, face(c.npcId).name), function()
					ask("End", { contract = c.id }, nothing)
				end)
			end,
		}),
	}
end

BUILD.team = function()
	return {
		page = "team",
		model = CompanyPages.team(view, tools, {
			tab = toTab,
			person = function(id)
				open("employee", id)
			end,
			board = toBoard(),
		}),
	}
end

BUILD.employee = function(page)
	local id = page.id or ""
	local model = CompanyPages.person(view, id, tools, function(name)
		question(CompanyPages.lettingGo(name), function()
			ask("LetGo", { person = id }, function()
				pages.stack = {}
			end)
		end)
	end)
	return if model then { page = "employee", model = model } else nil -- (they don't work here any more)
end

BUILD.books = function()
	return {
		page = "books",
		model = CompanyPages.books(view, pages.span, tools, {
			tab = toTab,
			span = function(i)
				pages.span = i
				ctx.renderApp()
			end,
		}),
	}
end

BUILD.sign = function(page)
	local offer = offerOf(page.id)
	if not offer then
		return nil -- (it isn't offered any more)
	end
	return {
		page = "sign",
		model = CompanyPages.sign(offer, tools, now(), {
			back = back,
			sign = function()
				local before = view.company
				ask("Sign", { contract = offer.id }, function()
					pages.tab, pages.stack = 2, {}
					say(CompanyPages.signed(before))
				end)
			end,
		}),
	}
end

BUILD.customers = function()
	return {
		page = "customers",
		title = "Customers",
		model = CompanyPages.customers(view.company, tools),
	}
end

BUILD.rename = function()
	local company = view.company
	return {
		page = "rename",
		model = nameModel(company.kind, {
			back = back,
			use = function()
				if naming.sign == company.name then
					back() -- (that's its name already)
					return
				end
				ask("Rename", theName(), function()
					pages.stack = {}
				end, function(message)
					naming.wrong = message
				end)
			end,
		}),
	}
end

-- Each tab's page, by the name on it.
local function tabPage(): string
	local names = CompanyPages.tabs(view)
	return string.lower(names[math.min(pages.tab, #names)])
end

local function drawSheet(body: any)
	closeSheet()
	local done = finished
	if done and not pages.question then
		finished = nil
		pages.question = {
			q = CompanyPages.done(face(done.npcId).name, done.pay, tools),
			yes = function()
				pages.tab, pages.stack = 2, {}
			end,
		}
	end
	local asked = pages.question
	if not asked then
		return
	end
	sheetNow = kit.sheet(ctx.appView, {
		title = asked.q.title,
		body = asked.q.body,
		cancelText = asked.q.keep,
		confirm = {
			text = asked.q.go,
			variant = asked.q.variant,
			onTap = function()
				answerQuestion(true)
			end,
		},
		left = body.Position.X.Offset, -- (beside the bigger phone's own buttons)
		onCancel = function()
			answerQuestion(false)
		end,
	})
end

local watched: any = nil
local drawnWidth, drawnHeight = 0, 0

-- The phone turned or grew with a page open: it's laid out again.
local function refit()
	if
		ctx.appId() == "Business"
		and watched
		and not typing
		and (ctx.width() ~= drawnWidth or math.abs(ActionBar.pageHeight(watched) - drawnHeight) > 2)
	then
		ctx.renderApp()
	end
end

function BusinessApp.draw(body: any)
	-- (money came in while they were typing: the box is a new one, so the letters go on in that)
	local wasTyping = typing ~= nil
	typing, boxNow = nil, nil
	if watched ~= body then
		watched = body
		body:GetPropertyChangedSignal("AbsoluteSize"):Connect(refit)
	end
	drawnWidth, drawnHeight = ctx.width(), ActionBar.pageHeight(body)
	local company: CompanyPages.Company? = view and view.company
	local built: Built? = nil
	if view and company and not company.unknown then
		local page = pages.stack[#pages.stack]
		built = BUILD[if page then page.page else tabPage()](page or { page = "" })
		if not built then
			table.remove(pages.stack)
			BusinessApp.draw(body)
			return
		end
	elseif view and not company then
		built = {
			page = "start",
			model = CompanyPages.start(view, tools, function()
				task.spawn(tell, "Answer", { answer = "Show" })
				goTo("desk")
			end),
		}
	end
	ctx.header(built and built.title or "Business", nil, false)
	if not built then
		closeSheet()
		ctx.card(
			body,
			1,
			if view then CompanyPages.SAFE[1] else CompanyPages.MOMENT,
			if view then CompanyPages.SAFE[2] else nil
		)
		return
	end
	-- (a finger's height on this screen, whatever the phone's zoom)
	local tap = math.clamp(math.ceil(44 / ActionBar.zoom(body)), 36, 58)
	BusinessView.draw(
		kit,
		body,
		{ width = drawnWidth, tap = tap, height = drawnHeight },
		built.page,
		built.model
	)
	drawSheet(body)
	if wasTyping and boxNow then
		boxNow:CaptureFocus()
	end
end

local function askView()
	task.spawn(function()
		local ok, latest = pcall(function()
			return Net.func("GetCompany"):InvokeServer()
		end)
		if ok then
			setView(latest)
		end
	end)
end

-- The app was opened: at the company, or at a page that's been asked for (`openAt`).
local keep = false
function BusinessApp.reset()
	ctx.setDot(false)
	if keep then
		keep = false
		return
	end
	pages.tab, pages.span, pages.stack, pages.question = 1, 1, {}, nil
	askView()
end

function BusinessApp.hide()
	pages.question = nil
	typing = nil
	closeSheet()
end

function BusinessApp.back(): boolean
	if pages.question then
		pages.question = nil
		return true
	elseif pages.stack[1] then
		table.remove(pages.stack)
		return true
	end
	return false
end

local function openAt(tab: number, page: Page?)
	pages.tab, pages.stack, pages.question = tab, if page then { page } else {}, nil
	keep = true
	ctx.openPhone("Business")
	keep = false
end

----------------------------------------------------------------------------------------------------
-- A visit's stop, at the top of the Grind Line app (PropertyApp puts it there, as a whole property's)
----------------------------------------------------------------------------------------------------

function BusinessApp.stopCard(body: Instance, order: number, npcId: string)
	local at = stop
	if not at then
		return
	end
	local rows = nil
	for _, c in if view and view.company then view.company.contracts else {} do
		if c.id == at.id then
			rows = CompanyPages.stops(c, tools)
		end
	end
	PropertyView.card(kit, body, order, {
		face = face(npcId),
		title = at.name,
		line = stopWords(at),
		rows = rows,
		buttons = if at.free then { { name = "Later", text = PropertyPages.LATER, onTap = later } } else {},
	})
end

----------------------------------------------------------------------------------------------------
-- Mr. Langford calls
----------------------------------------------------------------------------------------------------

type Call = { npcId: string, line: string, heard: boolean }
local offered: Call? = nil -- for as long as it rings, also while the phone can't show it
local onLine: ((keepUp: boolean?) -> ())? = nil -- takes his call off the screen

local function hangUp(keepUp: boolean?)
	local close = onLine
	onLine = nil
	if close then
		close(keepUp)
	end
end

-- Shows his call, if the phone can: at once, and again when the player gets off the bike or out of the vehicle
-- while he's still ringing. He has asked only once it's on the screen, so the server is told that, once.
local function showOffered()
	local call = offered
	if not call or onLine then
		return
	end
	local npc = NPCs[call.npcId]
	local where: Place? = view and view.places and view.places.desk
	local words = CompanyPages.call(if where then where.name else npc.place)
	local function answer(coming: boolean)
		offered = nil
		hangUp(coming)
		task.spawn(tell, "Answer", { answer = if coming then "Show" else "NotNow" })
		if coming then
			goTo("desk")
		else
			ctx.setDot(true) -- (on the app, until it's opened)
			HudController.Say(CompanyPages.LATER)
		end
	end
	onLine = ctx.overCall(
		function(screen: any, size: any)
			return CallPage.draw(kit, screen, size, {
				title = "INCOMING CALL",
				agent = face(call.npcId),
				place = npc.place,
				line = call.line,
				big = words.big,
				small = words.small,
				yes = words.yes,
				long = words.long,
			}, {
				notNow = function()
					answer(false)
				end,
				visit = function()
					answer(true)
				end,
			})
		end,
		false,
		function()
			onLine = nil -- (the phone needed the screen)
		end
	)
	if onLine and not call.heard then
		call.heard = true
		task.spawn(tell, "Answer", { answer = "Heard" })
	end
end

local function heardCall(raw: any)
	if type(raw) == "table" and type(raw.line) == "string" and NPCs[raw.npcId] then
		offered = { npcId = raw.npcId, line = raw.line, heard = false }
		showOffered()
	else
		if offered then
			ctx.setDot(true)
		end
		offered = nil
		hangUp()
	end
end

----------------------------------------------------------------------------------------------------
-- The license
----------------------------------------------------------------------------------------------------

local function closeLicense(first: boolean)
	license = false
	drawLicense()
	if first then
		local company: CompanyPages.Company? = view and view.company
		local offer = company and company.offers[1]
		openAt(2, if offer then { page = "sign", id = offer.id } else nil)
	end
end

-- The medal, where the certificate has its seal: Julie's picture once it's uploaded, a drawn one before.
local function medal(paper: any, props: { [string]: any })
	local achievement = nil
	for _, a in Achievements.LIST do
		if a.id == MEDAL then
			achievement = a
		end
	end
	if achievement then
		local size = props.Size.X.Offset
		local one = Medal.new(nil, achievement, math.floor(size / 1.25), false)
		one.AnchorPoint, one.Position, one.ZIndex = props.AnchorPoint, props.Position, props.ZIndex
		one.Parent = paper
	end
end

function drawLicense()
	local g = licenseGui :: ScreenGui
	local old = g:FindFirstChild("Card")
	if old then
		old:Destroy()
	end
	local company = view and view.company
	-- (a customer's call needs the screen: it's back after that)
	g.Enabled = license and company ~= nil and not ringing
	if g.Enabled then
		local size = g.AbsoluteSize
		local model = CompanyPages.license(view, player.DisplayName, ctx.districtName(), tools, {
			later = function()
				closeLicense(false)
			end,
			first = function()
				closeLicense(true)
			end,
		})
		model.medal = medal
		BusinessView.license(kit, g, { width = size.X, height = size.Y }, model)
	end
end

----------------------------------------------------------------------------------------------------
-- The cards at the desks, and at the unit's door
----------------------------------------------------------------------------------------------------

local function closeDesk()
	if desk then
		desk = nil
		typing = nil
		drawDesk()
	end
end

local DESKS: { [string]: (card: { [string]: any }, company: CompanyPages.Company?) -> (string, any) } = {}

-- Something there has to be said, with the way to the registration desk where that's what's missing.
local function note(card: { [string]: any }, title: string, says: string, show: boolean?): (string, any)
	return "note",
		CompanyPages.nothing(card.place, title, says, {
			close = closeDesk,
			show = if show
				then function()
					closeDesk()
					goTo("desk")
				end
				else nil,
		})
end

local function changeKind(kind: string)
	ask("Kind", { kind = kind }, function()
		closeDesk()
		for _, k in view.kinds do
			if k.id == kind then
				say(`Your company's kind is {k.name} now`)
			end
		end
	end, function(message)
		if desk then
			desk.message = message
		end
	end)
end

DESKS.Registration = function(card, company)
	if card.step == "name" and not company then
		return "name",
			nameModel(card.kind, {
				close = closeDesk,
				back = function()
					card.step = nil
					drawDesk()
				end,
				use = function()
					card.step = "pay"
					drawDesk()
				end,
			})
	elseif card.step == "pay" and not company then
		return "pay",
			CompanyPages.register(view, card.kind, naming.sign or "", tools, {
				sure = card.sure,
				busy = asking == "Register",
				message = card.message,
			}, {
				close = closeDesk,
				back = function()
					if card.sure then
						card.sure = nil
					else
						card.step = "name"
					end
					card.message = nil
					drawDesk()
				end,
				sure = function()
					card.sure, card.message = true, nil
					drawDesk()
				end,
				pay = function()
					local request: { [string]: any } = theName()
					request.kind, request.price = card.kind, view.prices.register
					ask("Register", request, function()
						closeDesk()
						license = true
						drawLicense()
					end, function(message)
						card.sure, card.message = nil, message
					end)
				end,
			})
	end
	return "kinds",
		CompanyPages.kinds(view, tools, {
			close = closeDesk,
			pick = function(kind)
				if company then
					changeKind(kind)
					return
				end
				if card.kind ~= kind and naming.ready then
					startNaming() -- (the ready names are each kind's own; a typed one stays)
				end
				card.kind, card.step = kind, "name"
				drawDesk()
			end,
		})
end

DESKS.Contracts = function(card, company)
	if not company then
		return note(card, "Contracts", "Register your company first, at the registration desk", true)
	end
	local low = (deskGui :: ScreenGui).AbsoluteSize.Y < BusinessView.LOW
	local contract, offer = CompanyPages.underWay(company) or company.contracts[1], card.offer
	if offer and (card.signed or offerOf(offer.id)) then
		return "sign",
			CompanyPages.offered(
				offer,
				tools,
				low,
				{ signed = card.signed, ready = card.ready, busy = asking ~= nil },
				{
					close = closeDesk,
					start = function()
						ask("Start", { contract = offer.id }, closeDesk, function(message)
							card.signed, card.ready = message, nil
						end)
					end,
					sign = function()
						local before = company
						ask("Sign", { contract = offer.id }, function()
							card.signed = CompanyPages.signed(before)
							card.ready = before.wait == 0 and not CompanyPages.underWay(before)
						end, function(message)
							card.signed, card.ready = message, nil
						end)
					end,
				}
			)
	elseif contract then
		return "sign",
			CompanyPages.atDesk(company, contract, tools, now(), {
				close = closeDesk,
				start = function()
					ask("Start", { contract = contract.id }, closeDesk)
				end,
			})
	elseif company.offers[2] then
		return "kinds",
			CompanyPages.which(company, tools, {
				close = closeDesk,
				pick = function(id)
					card.offer = offerOf(id)
					drawDesk()
				end,
			})
	elseif company.offers[1] then
		card.offer = company.offers[1]
		return DESKS.Contracts(card, company)
	end
	return note(card, "Contracts", CompanyPages.noContract(company))
end

DESKS.Unit = function(card, company)
	local unit = card.unit
	if not company then
		return note(card, unit.name, "Register your company first, at the Enterprise Center", true)
	elseif company.unit then
		return note(card, unit.name, "You already have a unit")
	end
	return "pay",
		CompanyPages.unit(view, unit, tools, {
			sure = card.sure,
			busy = asking == "Unit",
			message = card.message,
		}, {
			close = closeDesk,
			back = function()
				if card.sure then
					card.sure = nil
					drawDesk()
				else
					closeDesk()
				end
			end,
			sure = function()
				card.sure, card.message = true, nil
				drawDesk()
			end,
			pay = function()
				ask("Unit", { unit = unit.id, price = view.prices.unit }, function()
					closeDesk()
					say(CompanyPages.welcome(company.name))
				end, function(message)
					card.sure, card.message = nil, message
				end)
			end,
		})
end

-- (Level 18) The jobs board: who's there, and what they'd do.
DESKS.Jobs = function(card, company)
	if not company then
		return note(card, "The jobs board", "Register your company first, at the registration desk", true)
	elseif not view.team then
		return note(card, "The jobs board", FAILED)
	end
	local model
	model = CompanyPages.hire(view, card.picked, tools, {
		sure = card.sure,
		busy = asking == "Hire",
		message = card.message,
	}, {
		close = closeDesk,
		pick = function(id)
			if asking ~= "Hire" then
				card.picked, card.sure, card.message = id, nil, nil
				drawDesk()
			end
		end,
		back = function()
			if card.sure then
				card.sure = nil
				drawDesk()
			else
				closeDesk()
			end
		end,
		sure = function()
			card.sure, card.message = true, nil
			drawDesk()
		end,
		pay = function()
			local who = model.people[model.picked]
			card.picked = who.id
			ask("Hire", { person = who.id, price = model.price }, function()
				closeDesk()
				say(CompanyPages.starts(who.name))
			end, function(message)
				card.sure, card.message = nil, message
			end)
		end,
	})
	return "hire", model
end

function drawDesk()
	local g = deskGui :: ScreenGui
	for _, child in g:GetChildren() do
		child:Destroy()
	end
	g.Enabled = desk ~= nil
	local card = desk
	if not card then
		return
	end
	local company: CompanyPages.Company? = view.company
	local page, model
	if card.message and card.desk == "Registration" and not card.step then
		page, model = note(card, "Registration", card.message)
	elseif card.says then
		page, model = note(card, card.title or "", card.says) -- (the server's own: "Opens at Level 17")
	elseif company and company.unknown then
		page, model = note(card, CompanyPages.SAFE[1], CompanyPages.SAFE[2])
	else
		page, model = DESKS[card.desk](card, company)
	end
	local size = g.AbsoluteSize
	local screen = { width = size.X, height = size.Y }
	if page == "sign" then
		PropertyView.desk(kit, g, screen, model)
	else
		BusinessView.desk(kit, g, screen, page, model)
	end
end

local function position(): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if root then root.Position else nil
end

local PLACES = {
	Registration = "REGISTRATION DESK",
	Contracts = "CONTRACTS DESK",
	Jobs = "RECRUITMENT DESK",
}

-- raw: { desk = "Registration" | "Contracts" | "Jobs" | "Unit", unit = { id, name, street }?, says?, at?, near? }
local function openDesk(raw: any)
	if type(raw) ~= "table" or not DESKS[raw.desk] or (raw.desk == "Unit" and type(raw.unit) ~= "table") then
		return
	end
	local card: { [string]: any } = {
		desk = raw.desk,
		unit = raw.unit,
		says = raw.says,
		title = if raw.unit then raw.unit.name else nil,
		place = PLACES[raw.desk] or string.upper(raw.unit.street or ""),
	}
	desk, typing = card, nil
	if raw.desk == "Registration" and not (naming.sign and naming.typed ~= "") then
		startNaming() -- (a name that was ready when they walked off is still there)
	end
	ctx.close()
	drawDesk()
	-- walking off closes it
	local at = if type(raw.at) == "table" then Vector3.new(raw.at[1], raw.at[2], raw.at[3]) else position()
	local near = tonumber(raw.near) or WALKED_OFF
	task.spawn(function()
		while desk == card do
			task.wait(0.5)
			local here = position()
			if desk == card and not (here and at and (here - at).Magnitude <= near) then
				closeDesk()
			end
		end
	end)
end

----------------------------------------------------------------------------------------------------

local function makeGui(name: string): ScreenGui
	local g = Instance.new("ScreenGui")
	g.Name = name
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = false
	g.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	g.ClipToDeviceSafeArea = false -- (the license's shade reaches the screen's edges)
	g.DisplayOrder = 45 -- (with the Academy's counter and the Community Center's desks)
	g.Enabled = false
	g.Parent = player:WaitForChild("PlayerGui")
	return g
end

-- (Level 18) What the company's people do on a visit, as it starts and when it's over: one short notice each.
local function helped(raw: any, over: boolean)
	local list: { CompanyPages.Helping } = if type(raw) == "table" and type(raw.team) == "table"
		then raw.team
		else {}
	for i, h in list do
		if NPCs[h.npcId] then
			-- (one after another, and not over the last job's own card)
			task.delay((if over then AFTER_REWARD else AFTER_START) + (i - 1) * 4, function()
				if not over then
					say(CompanyPages.sets(h, tools))
					return
				end
				local what, got = CompanyPages.finishes(h, tools)
				if ctx.isOpen() then
					ctx.showToast(`{what}  ·  {got}`) -- (the phone's own notice wraps)
				else
					HudController.Say(`{what}\n{got}`)
				end
			end)
		end
	end
end

-- ctx: renderApp, scrollTop, appId, appView, header, card, showToast, isOpen, close (puts the phone down),
-- openPhone (at an app), width (the page's), calls (the CallState), districtName (where the player is), setDot
-- (on the app's icon), overCall (PhoneController's).
function BusinessApp.init(context: { [string]: any })
	ctx = context
	if not BusinessApp.on() then
		return
	end
	kit = KitModule.new(nil, { accent = BusinessView.ACCENT })
	local cards = makeGui("BusinessDesk")
	deskGui = cards
	local paper = makeGui("BusinessLicense")
	licenseGui = paper
	local shade = Instance.new("Frame")
	shade.Name = "Dim"
	shade.Position = UDim2.fromOffset(-200, -200)
	shade.Size = UDim2.new(1, 400, 1, 400)
	shade.BackgroundColor3 = Color3.new()
	shade.BackgroundTransparency = 0.45
	shade.BorderSizePixel = 0
	shade.Parent = paper
	cards:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if desk and not typing then
			drawDesk()
		end
	end)
	paper:GetPropertyChangedSignal("AbsoluteSize"):Connect(drawLicense)
	for _, name in { "OnScreenKeyboardVisible", "OnScreenKeyboardPosition" } do
		UserInputService:GetPropertyChangedSignal(name):Connect(overKeyboard)
	end

	Net.event("CompanyUpdate").OnClientEvent:Connect(function(why: unknown, latest: unknown, extra: unknown)
		setView(latest)
		if not view then
			return
		elseif why == "Call" then
			heardCall(extra)
		elseif why == "Desk" then
			openDesk(extra)
		elseif why == "TeamBegan" or why == "TeamDone" then
			helped(extra, why == "TeamDone")
		elseif why == "Finished" and type(extra) == "table" and NPCs[(extra :: any).npcId] then
			finished = extra
			ctx.setDot(true)
			redraw()
		end
	end)
	Net.event("JobUpdate").OnClientEvent:Connect(function(info: any)
		local was = stop and `{stop.id} {stop.at} {stop.free}`
		stop = if type(info) == "table"
				and info.company ~= nil
				and type(info.stop) == "table"
			then info.stop
			else nil
		if was ~= (stop and `{stop.id} {stop.at} {stop.free}`) then
			redraw() -- (it comes with every bit of the work)
		end
	end)
	-- a customer rings: the cards make room for the phone
	Net.event("CallUpdate").OnClientEvent:Connect(function(state: any)
		local rings = type(state) == "table" and state.ringing ~= nil
		local works = type(state) == "table" and state.active ~= nil
		if works ~= working then
			working = works
			task.defer(redraw) -- (once the phone has the new state too)
		end
		if rings then
			closeDesk()
		end
		if rings ~= ringing then
			ringing = rings
			drawLicense()
		end
	end)
	for _, name in { "DrivingRole", "Riding" } do
		player:GetAttributeChangedSignal(name):Connect(showOffered)
	end
	askView()
end

return BusinessApp
