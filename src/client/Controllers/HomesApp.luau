--!strict
-- Buying and decorating homes in the phone's Home app (Department 12; the pages Julie approved on
-- 2026-12-27, docs/gameplay/HOME_BUYING_PAGES.md). HomeApp hands its screen to this module while
-- homes are for sale (Levels.HOMES_FOR_SALE); with the switch off nothing here runs.
--
-- The tabs: Rooms, Decorations and My Homes. My Homes leads to Find a Home, one home's page, buying,
-- moving in, and the design visit with Ms. Costa.
--
-- Nothing is decided here. The server (HomeBuyingService, HomeService and InventoryService;
-- docs/gameplay/HOME_BUYING_SERVER.md) checks every request and works out every price. The phone
-- sends ids and the numbers it showed, so a player can never pay something they didn't see.
--
-- On the game's screen (Phone/HomeBars): the bar while looking round a home, a look tried on, and the
-- panel for one room or one place. What needs the home itself (standing in it, trying a colour on its
-- walls, visiting, Mr. Lockwood's desk) comes through `HomesApp.setWorld`; a button for something
-- that isn't there yet isn't shown.
--
-- What the pages say is Util/HomeBuying's, how they look Phone/HomesView's.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Achievements = require(ReplicatedStorage.Shared.Config.Achievements)
local Interiors = require(ReplicatedStorage.Shared.Config.Interiors)
local Items = require(ReplicatedStorage.Shared.Config.Items)
local Levels = require(ReplicatedStorage.Shared.Config.Levels)
local Lifestyle = require(ReplicatedStorage.Shared.Config.Lifestyle)
local Realty = require(ReplicatedStorage.Shared.Config.Realty)
local Format = require(ReplicatedStorage.Shared.Util.Format)
local HomeBuying = require(ReplicatedStorage.Shared.Util.HomeBuying)
local HomeLayout = require(ReplicatedStorage.Shared.Util.HomeLayout)
local HomeView = require(ReplicatedStorage.Shared.Util.HomeView)
local InteriorRecord = require(ReplicatedStorage.Shared.Util.InteriorRecord)
local Net = require(ReplicatedStorage.Shared.Net)
local ActionBar = require(script.Parent.Parent.Phone.ActionBar)
local FloorPlan = require(script.Parent.Parent.Phone.FloorPlan)
local HomeBars = require(script.Parent.Parent.Phone.HomeBars)
local HomesView = require(script.Parent.Parent.Phone.HomesView)
local KitModule = require(script.Parent.Parent.Phone.Kit)
local HomeController = require(script.Parent.HomeController)
local Medal = require(script.Parent.Medal)
local NavigationController = require(script.Parent.NavigationController)
local ShopApps = require(script.Parent.ShopApps)

local HomesApp = {}

local player = Players.LocalPlayer
local TABS = { "Rooms", "Decorations", "My Homes" }
local STUDIO = Lifestyle.FIRST_HOME
local NEAR, AWAY = 40, 100 -- studs: at a home's door, and well away from it

-- Gameplay's list of homes and Residential's rooms, each in the game from its own Studio turn on.
local function config(name: string): any
	local module = (ReplicatedStorage :: any).Shared.Config:FindFirstChild(name)
	return module and (require :: any)(module)
end

type Page = { page: string, home: string?, look: string?, place: string?, group: string? }
type Try = { room: string, group: string, finish: string }
type Walk = {
	is: "View" | "Look" | "Room" | "Piece",
	home: string,
	look: string?, -- the look being tried, also while its rooms are gone through one by one
	room: number,
	group: string, -- "Walls", "Floor" or, in a kitchen or a bathroom, "Metal" (HomeBuying.groups)
	finish: string?, -- a colour being tried
	kept: { [string]: boolean }?, -- what's been kept in this room just now
	place: number,
	item: string?, -- a piece being tried
}

-- What the home itself does for the pages; each is optional (see setWorld).
export type World = {
	-- They may go and look round a home for sale: its doors open for them from now on. Also where the gold
	-- trail leads (its front door; without it, the home itself). False: not now.
	visit: ((homeId: string) -> (boolean, Vector3?))?,
	leave: (() -> ())?, -- that's over, or they turned back on the way, or bought it (and may be standing in it)
	desk: (() -> Vector3?)?, -- where Mr. Lockwood sits
	at: ((homeId: string) -> Vector3?)?, -- where to walk to get to a home
	inside: ((homeId: string) -> boolean)?, -- is the player standing in it?
	paint: ((homeId: string, record: InteriorRecord.Record?) -> ())?, -- shows paint and floors; nil: its own
	piece: ((homeId: string, placeId: string, itemId: string?) -> ())?, -- shows a piece; nil: ends it
}

local ctx: { [string]: any } = {}
local world: World = {}
local kit: any = nil
local gui: ScreenGui? = nil -- the bars on the game's screen

local state = {
	tab = 1,
	stack = {} :: { Page }, -- the pages over the tabs, the last one showing
	home = nil :: string?, -- the home the tabs are about; nil: where they live
	room = 1,
	try = nil :: Try?,
	trade = nil :: string?, -- the home to trade in; "": keep them all
	market = nil :: HomeBuying.Market?,
	asking = false, -- the market is on its way
	waiting = false, -- a request is on its way
	bought = nil :: any, -- the last purchase, for the welcome and moving-in pages
	designing = nil :: string?, -- the home a design visit is on in
	spent = {} :: { { label: string, price: number } }, -- on this design visit
	sheet = nil :: any,
	walk = nil :: Walk?,
	going = nil :: { home: string, at: Vector3, there: boolean }?, -- on the way to look round a home for sale
}

local drawWalk: () -> ()
local callHim: (group: string, from: number, mine: boolean?) -> boolean

function HomesApp.on(): boolean
	return (Levels :: any).HOMES_FOR_SALE == true
end

----------------------------------------------------------------------------------------------------
-- What the player has
----------------------------------------------------------------------------------------------------

local function cash(): number
	return player:GetAttribute("Cash") or 0
end

local function snapshot(): any
	return HomeController.snapshot() :: any
end

local function current(): string
	local snap = snapshot()
	return snap and snap.current or STUDIO
end

local function owned(): { [string]: HomeBuying.Own }
	local snap = snapshot()
	local homes = HomeBuying.homes(snap and snap.homes)
	if not homes[STUDIO] then
		homes[STUDIO] = HomeBuying.homes({
			[STUDIO] = {
				spots = if snap and snap.current == STUDIO then snap.spots else {},
				decor = if snap and snap.current == STUDIO then snap.decor else {},
			},
		})[STUDIO]
	end
	return homes
end

-- A home as the config has it: the studio, or one of Config/Homes'.
local function homeOf(homeId: string): any
	local Homes = config("Homes")
	return Lifestyle.home(homeId) or (Homes and Homes.get(homeId))
end

local plans: { [string]: any } = {}
local function planOf(homeId: string): any
	if plans[homeId] == nil then
		if homeId == STUDIO then
			plans[homeId] = FloorPlan.ofStudio(Lifestyle.home(STUDIO))
		else
			local HomePlans = config("HomePlans")
			plans[homeId] = HomePlans and HomePlans.forHome(homeId) or false
		end
	end
	return plans[homeId] or nil
end

-- What the drawings go by: the studio's own, or the home's group.
local function lookOf(homeId: string): any
	local h = homeOf(homeId)
	return {
		id = homeId,
		name = if h then h.name else "Your home",
		kind = if homeId == STUDIO then "Studio" else h and h.homeType,
		picture = h and h.picture,
	}
end

-- The home the tabs are about.
local function subject(): string
	local id = state.home or current()
	return if owned()[id] and homeOf(id) then id else STUDIO
end

local function pieces(place: { id: string, kind: string }, group: string): { any }
	local list = HomeView.pieces(
		Lifestyle.ITEMS,
		Lifestyle.COLLECTIONS :: any,
		if group == "spots" then { id = place.kind } else { id = place.id, kind = place.kind },
		group == "spots"
	)
	return list
end

local function placesOf(homeId: string, group: string): { HomeBuying.Place }
	local home, plan = homeOf(homeId), planOf(homeId)
	if not (home and plan) then
		return {}
	end
	return HomeBuying.places(home, plan, group, function(kind)
		for _, item in pieces({ id = kind, kind = kind }, group) do
			if item.listed then
				return true
			end
		end
		return false
	end)
end

local function placeName(homeId: string, placeId: string): string
	for _, group in { "spots", "decor" } do
		for _, p in placesOf(homeId, group) do
			if p.id == placeId then
				return p.name
			end
		end
	end
	return "another place"
end

local function roomsOf(homeId: string): { HomeBuying.RoomTab }
	local plan = planOf(homeId)
	return if plan and homeId ~= STUDIO then HomeBuying.rooms(plan) else {}
end

local function inside(homeId: string): boolean
	return world.inside ~= nil and world.inside(homeId)
end

-- Can a colour be shown on the home's own walls now?
local function canPaint(homeId: string): boolean
	return world.paint ~= nil and inside(homeId)
end

----------------------------------------------------------------------------------------------------
-- Pages
----------------------------------------------------------------------------------------------------

local function top(): Page?
	return state.stack[#state.stack]
end

local function showing(): boolean
	return ctx.appId ~= nil and ctx.appId() == "Home"
end

local function render()
	if showing() then
		ctx.renderApp()
	end
	drawWalk()
end

local function go(page: Page)
	state.sheet = nil
	table.insert(state.stack, page)
	render()
	ctx.scrollTop()
end

-- In place of the page showing: there's no way back into a step that's done.
local function instead(page: Page)
	table.remove(state.stack)
	go(page)
end

local function toTab(tab: number, homeId: string?)
	state.sheet, state.stack, state.try = nil, {}, nil
	state.tab = tab
	state.home = homeId or state.home
	render()
	ctx.scrollTop()
end

----------------------------------------------------------------------------------------------------
-- Talking to the server
----------------------------------------------------------------------------------------------------

local function askMarket()
	if state.asking then
		return
	end
	state.asking = true
	task.spawn(function()
		local ok, raw = pcall(function()
			return Net.func("GetHomeMarket"):InvokeServer()
		end)
		state.asking = false
		if ok and type(raw) == "table" then
			state.market = HomeBuying.market(raw)
			render()
		end
	end)
end

-- One request at a time; the buttons say so while it's on its way.
local function ask(remote: string, args: any, yes: (result: any) -> ())
	if state.waiting then
		return
	end
	state.waiting = true
	state.sheet = nil
	render()
	task.spawn(function()
		local ok, result = pcall(function()
			return Net.func(remote):InvokeServer(table.unpack(args, 1, args.n))
		end)
		state.waiting = false
		if ok and type(result) == "table" and result.ok == true then
			yes(result)
		else
			local why = ok and type(result) == "table" and result.message
			ctx.showToast(if type(why) == "string" then why else "Couldn't do that, try again")
			askMarket() -- (a price or a home may have changed)
		end
		render()
	end)
end

local function deal(action: string, request: { [string]: any }, yes: (result: any) -> ())
	ask("HomeDeal", table.pack(action, request), yes)
end

local function spend(label: string, price: number)
	if state.designing and price > 0 then
		table.insert(state.spent, { label = label, price = price })
	end
end

local function groupWord(group: string): string
	return if group == "Floor" then "floor" elseif group == "Metal" then "metal" else "walls"
end

local function finishName(id: string?): string
	local f = id and Interiors.get(id)
	local metal = id and (Interiors.METAL_FINISHES :: any)[id]
	return if f then f.name elseif metal then id :: string else "Plain"
end

-- "Living room walls", "Kitchen metal"
local function partName(room: HomeBuying.RoomTab, group: string): string
	return `{if group == "Metal" then HomeBuying.metalPlace(room.room) else room.name} {groupWord(group)}`
end

-- Keeps the colour that's being tried, or the metal: `price` is what the page showed for it.
local function keepFinish(
	homeId: string,
	room: HomeBuying.RoomTab,
	group: string,
	finish: string,
	price: number
)
	local metal = group == "Metal"
	deal(
		if metal then "Metal" else "Finish",
		{
			home = homeId,
			room = room.id,
			group = if metal then nil else group,
			finish = finish,
			price = price,
		} :: any,
		function(result)
			local paid = if type(result.paid) == "number" then result.paid else price
			spend(`{partName(room, group)}: {finishName(finish)}`, paid)
			state.try = nil
			local walk = state.walk
			if walk then
				walk.finish = nil
				local kept: { [string]: boolean } = walk.kept or {}
				kept[group] = true
				walk.kept = kept
			end
			ctx.showToast(
				if paid > 0
					then `{finishName(finish)} is yours to keep`
					else `{partName(room, group)}: {finishName(finish)}`
			)
		end
	)
end

local function keepLook(homeId: string, look: HomeBuying.Look, after: () -> ())
	deal("Look", { home = homeId, look = look.id, price = look.price }, function(result)
		local paid = if type(result.paid) == "number" then result.paid else look.price
		spend(`{look.name} look, every room`, paid)
		ctx.showToast(`{look.name} is yours to keep`)
		after()
	end)
end

local function put(homeId: string, place: HomeBuying.Place, item: any)
	ask("HomeAction", table.pack("Place", place.id, item.id, homeId), function(result)
		local from = if type(result.from) == "string" then homeOf(result.from) else nil
		local name = HomeView.pieceName(item)
		ctx.showToast(if from then `{name} moved here from {from.name}` else `{name} is in its place`)
	end)
end

local function putAway(homeId: string, place: HomeBuying.Place)
	ask("HomeAction", table.pack("Clear", place.id, nil, homeId), function()
		ctx.showToast("Put away, and kept safe for you")
	end)
end

local function buyPiece(homeId: string, place: HomeBuying.Place, item: any)
	local want = { have = ShopApps.count(item.id), home = homeId, place = place.id }
	ask("BuyItem", table.pack(item.id, want), function(result)
		local name = HomeView.pieceName(item)
		spend(name, item.price)
		if type(result.inventory) == "table" then
			ShopApps.setInventory(result.inventory)
		end
		ctx.showToast(
			if result.placed == false then `The {name} is yours, in storage` else `The {name} is yours`
		)
	end)
end

----------------------------------------------------------------------------------------------------
-- On the game's screen
----------------------------------------------------------------------------------------------------

-- What a home is showing besides its own paint and furniture. The home tells everyone when it changes
-- (HomeController.onChanged, which draws the bars again), so it's only asked for something new.
local painted: { home: string, key: string }? = nil
local function showPaint(homeId: string, record: InteriorRecord.Record?)
	local paint = world.paint
	if not paint then
		return
	end
	local key: string? = nil
	if record then
		local parts = {}
		for where, finish in (record.Changes or {}) :: { [string]: string } do
			table.insert(parts, `{where}={finish}`)
		end
		table.sort(parts)
		key = `{record.Look} {table.concat(parts, " ")}`
	end
	local before = painted
	if before and (before.home ~= homeId or key == nil) then
		painted = nil
		paint(before.home, nil)
	end
	if key and not (painted and painted.key == key) then
		painted = { home = homeId, key = key }
		paint(homeId, record)
	end
end

-- What isn't the home's own goes: a colour, a floor or a piece that was being tried there.
local function stopTrying(homeId: string)
	showPaint(homeId, nil)
	if world.piece then
		world.piece(homeId, "", nil)
	end
end

local function endWalk()
	local walk = state.walk
	state.walk = nil
	if walk then
		if walk.is == "View" then
			if world.leave then
				world.leave()
			end
		else
			stopTrying(walk.home)
		end
	end
	drawWalk()
end

-- How far the player is from a place; 0 when that can't be told.
local function awayFrom(at: Vector3?): number
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if at and root then (root.Position - at).Magnitude else 0
end

-- `keepUp`: the phone stays as it is (they walked in; the bar shows once it's down).
local function startWalk(walk: Walk, keepUp: boolean?)
	local before = state.walk
	state.walk = walk
	if before and before.is == "View" then
		if world.leave then
			world.leave() -- (from a home for sale to their own next door)
		end
	elseif before and before.home ~= walk.home then
		stopTrying(before.home) -- (something was being tried at another home of theirs)
	end
	if not keepUp then
		ctx.close()
	end
	drawWalk()
	task.spawn(function()
		-- Walking out of the home ends it: nothing was paid, and the walls are as they were. A home for sale
		-- may be left for its balcony or its stairs: only walking well away ends that.
		while state.walk == walk do
			task.wait(1)
			if state.walk ~= walk or inside(walk.home) then
				continue
			end
			if walk.is ~= "View" or awayFrom(world.at and world.at(walk.home)) > AWAY then
				endWalk()
			end
		end
	end)
end

-- They won't look round that home after all, or they've bought it on the way.
local function stopGoing()
	local going = state.going
	if not going then
		return
	end
	state.going = nil
	if NavigationController.directionsTo() == lookOf(going.home).name then
		NavigationController.setDirections(nil)
	end
	if world.leave then
		world.leave()
	end
end

-- "Visit": the gold trail leads to a home for sale, and the bar waits until they're inside.
local function goVisit(homeId: string)
	local walk = state.walk
	if walk and walk.is == "View" and walk.home == homeId then
		ctx.close() -- (they're looking round it already)
		return
	end
	endWalk()
	stopGoing()
	local visit = world.visit
	if not visit then
		return
	end
	local ok, door = visit(homeId)
	local at = door or (world.at and world.at(homeId))
	if not (ok and at) then
		if ok and world.leave then
			world.leave()
		end
		ctx.showToast("You can't visit just now")
		render()
		return
	end
	local view: Walk = { is = "View", home = homeId, room = 1, group = "Walls", place = 1 }
	if inside(homeId) then
		startWalk(view)
		return
	end
	local name = lookOf(homeId).name
	local going = { home = homeId, at = at :: Vector3, there = false }
	state.going = going
	NavigationController.setDirections(at, name, 8)
	ctx.showToast(`Follow the gold trail to {name}`)
	task.delay(0.6, ctx.close)
	render()
	task.spawn(function()
		while state.going == going do
			task.wait(0.5)
			if state.going ~= going then
				return
			elseif inside(homeId) then
				state.going = nil
				if NavigationController.directionsTo() == name then
					NavigationController.setDirections(nil)
				end
				startWalk(view, true)
				render()
				return
			end
			-- The trail stops at the door by itself. Stopped anywhere else, they turned back: they said so, or
			-- a job took its place. So does walking away again from the door.
			if NavigationController.directionsTo() ~= name then
				local away = awayFrom(going.at)
				going.there = going.there or away <= NEAR
				if not going.there or away > AWAY then
					stopGoing()
					render()
				end
			end
		end
	end)
end

local function finishVisit(homeId: string)
	endWalk()
	state.stack = { { page = "done", home = homeId } }
	state.home = homeId
	ctx.openPhone("Home")
end

-- The look a player is going through room by room suggests its own colours, until they keep one.
local function suggestion(walk: Walk, room: HomeBuying.RoomTab, own: HomeBuying.Own): string?
	if walk.group == "Metal" or (walk.kept and walk.kept[walk.group]) then
		return nil -- (a look has no metal of its own)
	end
	local id = walk.look and Interiors.lookFinish(walk.look, room.room.uses, walk.group)
	return if id and id ~= InteriorRecord.finishFor(room.room, walk.group, own.record) then id else nil
end

local function person(who: Realty.Person): any
	return who
end

local function lookNamed(homeId: string, lookId: string?): HomeBuying.Look?
	local plan, own = planOf(homeId), owned()[homeId]
	for _, l in (if plan and own then HomeBuying.looks(plan, own.record) else {}) :: { HomeBuying.Look } do
		if l.id == lookId then
			return l
		end
	end
	return nil
end

-- "Keep · $50", or why not.
local function payButton(label: string, price: number, onTap: () -> ()): HomesView.FootButton
	if state.waiting then
		return { text = "One moment…", kind = "Wait" }
	elseif cash() < price then
		return { text = HomeBuying.need(cash(), price), kind = "Need" }
	end
	return {
		text = if price > 0 then `{label} · {Format.cash(price)}` else label,
		kind = "Main",
		onTap = onTap,
	}
end

local function pieceState(homeId: string, place: HomeBuying.Place, item: any): HomeBuying.PieceState
	return HomeBuying.piece(
		item,
		owned(),
		{ home = homeId, place = place.id },
		ShopApps.count(item.id),
		ctx.level(),
		cash()
	)
end

-- Where a piece the player has stands, in a few words.
local function standsAt(homeId: string, at: HomeBuying.Stand): string
	local name = placeName(at.home, at.place)
	if at.home == homeId then
		return `Now: {name}`
	end
	local h = homeOf(at.home)
	return `In {if h then h.name else "another home"}`
end

local function openLook(homeId: string, lookId: string)
	if canPaint(homeId) then
		startWalk({ is = "Look", home = homeId, look = lookId, room = 1, group = "Walls", place = 1 })
	else
		go({ page = "look", home = homeId, look = lookId })
	end
end

local function openRoom(homeId: string, room: number, group: string, finish: string?, lookId: string?)
	startWalk({
		is = "Room",
		home = homeId,
		look = lookId,
		room = room,
		group = group,
		finish = finish,
		place = 1,
	})
end

local function viewBar(walk: Walk): any
	local sale = HomeBuying.find(state.market, walk.home)
	if not sale then
		return nil
	end
	local best = HomeBuying.trades(state.market :: any, sale.price)[1]
	local sum = HomeBuying.sum(sale.price, cash(), best)
	local fit = HomeBuying.fit(sale.fits, sale.pieces)
	return {
		name = "ViewingBar",
		title = sale.name,
		line = Format.cash(sale.price),
		tip = `Look around as long as you like.{if fit then ` {fit}.` else ""}`,
		buttons = {
			{ text = "Leave", onTap = endWalk },
			{
				text = "See another",
				short = "Others",
				onTap = function()
					endWalk()
					state.stack = { { page = "find" } }
					ctx.openPhone("Home")
				end,
			},
			if sum.enough
				then {
					text = "Buy",
					main = true,
					onTap = function()
						state.stack = {
							{ page = "find" },
							{ page = "home", home = sale.id },
							{ page = "buy", home = sale.id },
						}
						state.trade = nil
						ctx.openPhone("Home")
					end,
				}
				else {
					name = "Need",
					text = HomeBuying.need(cash(), sum.pay),
					short = `{Format.cash(sum.pay - cash())} more`,
					need = true,
				},
		} :: { any },
	}
end

local function lookBar(walk: Walk): any
	local look = lookNamed(walk.home, walk.look)
	if not look then
		return nil
	end
	local keep = payButton("Keep this look", look.price, function()
		keepLook(walk.home, look, function()
			finishVisit(walk.home)
		end)
	end)
	return {
		name = "LookBar",
		title = look.name,
		line = if look.price > 0 then `{Format.cash(look.price)} for the whole home` else "Yours already",
		short = if look.price > 0 then "The whole home" else "Yours already", -- (its button has the price)
		tip = string.format(Realty.DESIGNER.says.look, look.name),
		face = person(Realty.DESIGNER),
		buttons = {
			{
				text = "Other looks",
				short = "Looks",
				onTap = function()
					endWalk()
					state.stack = { { page = "looks", home = walk.home } }
					ctx.openPhone("Home")
				end,
			},
			{
				text = "Change a room",
				short = "Rooms",
				onTap = function()
					local own = owned()[walk.home]
					openRoom(walk.home, HomeBuying.nextRoom(own, roomsOf(walk.home)), "Walls", nil, walk.look)
				end,
			},
			{
				name = "Keep",
				text = keep.text,
				short = if keep.kind == "Main"
					then (if look.price > 0 then `Keep · {Format.cash(look.price)}` else "Keep")
					elseif keep.kind == "Need" then `{Format.cash(look.price - cash())} more`
					else "…",
				main = true,
				need = keep.kind ~= "Main",
				onTap = keep.onTap,
			},
		} :: { any },
	}
end

local function leaveWalk(walk: Walk)
	if state.designing == walk.home then
		finishVisit(walk.home)
	else
		endWalk()
	end
end

-- After the last room, the furniture, one place after the other; after those, the design visit is done.
local function nextPlace(walk: Walk, from: number)
	local places = placesOf(walk.home, "spots")
	if from > #places then
		leaveWalk(walk)
		return
	end
	startWalk({ is = "Piece", home = walk.home, room = walk.room, group = "Walls", place = from })
end

local function roomPanel(walk: Walk): any
	local rooms, own = roomsOf(walk.home), owned()[walk.home]
	local room = rooms[walk.room]
	if not (room and own) then
		return nil
	end
	local now = HomeBuying.shown(own.record, room.room, walk.group)
	local try = walk.finish or suggestion(walk, room, own)
	if try == now then
		try = nil
	end
	local finishes = HomeBuying.finishes(own.record, room.room, walk.group)
	for _, f in finishes do
		f.on = f.id == (try or now)
	end
	local groups, metal = HomeBuying.groups(room.room), walk.group == "Metal"
	local price = if try then HomeBuying.price(own.record, room.room, walk.group, try) else 0
	local theirs = metal and price == 0 -- (a metal finish they have already: nothing to pay)
	local after: HomesView.FootButton = {
		text = if walk.room < #rooms then "Next room" else "Furniture",
		kind = "Other",
		onTap = function()
			if state.designing == walk.home then
				-- (she remembers the rooms that are done; nothing to wait for)
				task.spawn(function()
					pcall(function()
						Net.func("HomeDeal"):InvokeServer("Visit", { home = walk.home, room = room.id })
					end)
				end)
			end
			if walk.room < #rooms then
				openRoom(walk.home, walk.room + 1, "Walls", nil, walk.look)
			else
				nextPlace(walk, 1)
			end
		end,
	}
	return {
		title = if metal then HomeBuying.metalPlace(room.room) else room.name,
		line = if try and theirs
			then `{finishName(try)} · yours already`
			elseif try then `{finishName(try)} · free to try`
			else `{finishName(now)} · yours`,
		tabs = {
			items = groups,
			on = table.find(groups, walk.group) or 1,
			onTap = function(i: number)
				walk.group, walk.finish = groups[i], nil
				drawWalk()
			end,
		},
		about = if metal then HomeBuying.metalAbout(room.room) else nil,
		finishes = finishes,
		onPick = function(id: string)
			walk.finish = id
			drawWalk()
		end,
		buttons = {
			after,
			if try
				then payButton(if theirs then "Use it" else "Keep", price, function()
					keepFinish(walk.home, room, walk.group, try, price)
				end)
				else { text = "✓ Kept", kind = "Wait" },
		} :: { any },
		onDone = function()
			leaveWalk(walk)
		end,
		try = try,
		room = room,
	}
end

-- What the button for a piece at a place says and does.
local function pieceButton(homeId: string, place: HomeBuying.Place, item: any): HomesView.FootButton
	local s = pieceState(homeId, place, item)
	if state.waiting then
		return { text = "One moment…", kind = "Wait" }
	elseif s.is == "Here" then
		return {
			text = "Put away",
			kind = "Other",
			onTap = function()
				putAway(homeId, place)
			end,
		}
	elseif s.is == "Stored" or s.is == "Elsewhere" then
		return {
			text = if s.is == "Stored" then "Put it here" else "Move it here",
			kind = "Main",
			onTap = function()
				put(homeId, place, item)
			end,
		}
	elseif s.is == "Buy" then
		return {
			text = `Buy · {Format.cash(item.price)}`,
			kind = "Main",
			onTap = function()
				buyPiece(homeId, place, item)
			end,
		}
	elseif s.is == "Short" then
		return { text = `{Format.cash(item.price - cash())} more`, kind = "Need" }
	elseif s.is == "Locked" then
		return { text = `Level {item.requires.level or 1}`, kind = "Wait" }
	end
	return { text = "Coming soon", kind = "Wait" }
end

local function drawPicture(item: any, size: UDim2): ((any) -> ())?
	local listed = Items.get(item.id)
	if not (listed and item.model) then
		return nil
	end
	return function(place: any)
		ShopApps.picture(place, listed, size, { order = 1 })
	end
end

local function piecePanel(walk: Walk): any
	local places = placesOf(walk.home, "spots")
	local place = places[walk.place]
	if not place then
		return nil
	end
	local own = owned()[walk.home]
	local here = own and own.spots[place.id]
	local list, chosen = {}, nil
	for _, item in pieces(place, "spots") do
		local s = pieceState(walk.home, place, item)
		if s.is ~= "Locked" and s.is ~= "Soon" then
			local on = item.id == (walk.item or here)
			if on then
				chosen = item
			end
			table.insert(list, {
				id = item.id,
				-- (the place says what it is; its collection tells one from another)
				name = if item.collection then item.brand else item.name,
				line = if s.is == "Here"
					then "Here now"
					elseif s.is == "Stored" then "Yours"
					elseif s.is == "Elsewhere" then `Yours · {standsAt(walk.home, s.at :: any)}`
					else Format.cash(item.price),
				mine = s.is == "Here" or s.is == "Stored" or s.is == "Elsewhere",
				on = on,
				picture = drawPicture(item, UDim2.fromScale(1, 1)),
			})
		end
	end
	return {
		title = place.name,
		line = `Place {walk.place} of {#places}`,
		pieces = list,
		onPick = function(id: string)
			walk.item = id
			drawWalk()
		end,
		buttons = {
			{
				text = if walk.place < #places then "Next place" else "Finish",
				kind = "Other",
				onTap = function()
					nextPlace(walk, walk.place + 1)
				end,
			},
			if chosen
				then pieceButton(walk.home, place, chosen)
				else { text = if #list > 0 then "Pick one" else "None yet", kind = "Wait" },
		} :: { any },
		onDone = function()
			leaveWalk(walk)
		end,
		place = place,
	}
end

drawWalk = function()
	if not gui then
		return
	end
	for _, child in gui:GetChildren() do
		child:Destroy()
	end
	local walk = state.walk
	gui.Enabled = walk ~= nil and not ctx.isOpen()
	if not walk then
		return
	end
	local size = gui.AbsoluteSize
	local screen: HomeBars.Screen = { width = size.X, height = size.Y, touch = ctx.touch() }
	if walk.is == "View" or walk.is == "Look" then
		local model = if walk.is == "View" then viewBar(walk) else lookBar(walk)
		if model then
			if walk.is == "Look" then
				-- (their kitchen's and bathroom's metal stays as it is under every look)
				local own = owned()[walk.home]
				showPaint(walk.home, InteriorRecord.withLook(own and own.record, walk.look or ""))
			end
			HomeBars.draw(kit, gui, screen, model)
		end
		return
	end
	local model = if walk.is == "Room" then roomPanel(walk) else piecePanel(walk)
	if not model then
		endWalk()
		return
	end
	if walk.is == "Room" then
		local own = owned()[walk.home]
		showPaint(
			walk.home,
			if model.try then HomeBuying.tried(own.record, model.room.room, walk.group, model.try) else nil
		)
	else
		showPaint(walk.home, nil)
		if world.piece then
			world.piece(walk.home, model.place.id, walk.item)
		end
	end
	HomeBars.drawPanel(kit, gui, screen, model)
end

----------------------------------------------------------------------------------------------------
-- What each page shows. Returns its title, its small note (the cash, or the home's name), the model
-- for HomesView, what its taps do, and the buttons at its foot.
----------------------------------------------------------------------------------------------------

type Built = { title: string, note: string?, money: boolean?, model: any, on: any, foot: { any }? }
local BUILD: { [string]: (page: Page) -> Built? } = {}

-- What Mr. Lockwood can be rung about, and the cheapest home of that kind; nil: nothing.
local function callBack(market: HomeBuying.Market): (Realty.Kind?, number?)
	local kind = if market.canCall then Realty.kind(market.callGroup) else nil
	return kind, if kind then HomeBuying.from(market, kind.id) else nil
end

BUILD.find = function()
	local market = state.market
	if not market then
		return nil
	end
	local about, from = callBack(market)
	local sections, later = HomeBuying.forSale(Realty.KINDS, market, ctx.level())
	local shown = {}
	for _, s in sections do
		local homes = {}
		for _, h in s.homes do
			local best = HomeBuying.trades(market, h.price)[1]
			local enough, money = HomeBuying.afford(cash() + (if best then best.value else 0), h.price)
			table.insert(homes, {
				id = h.id,
				name = h.name,
				kind = h.group,
				picture = lookOf(h.id).picture,
				short = HomeBuying.short(h, planOf(h.id)),
				price = Format.cash(h.price),
				money = money,
				enough = enough,
			})
		end
		table.insert(shown, { title = s.title, homes = homes })
	end
	return {
		title = "Find a Home",
		money = true,
		model = {
			agent = person(Realty.AGENT),
			company = Realty.COMPANY,
			call = if about and from and world.desk then `Call {Realty.AGENT.name}` else nil,
			sections = shown,
			none = if #later > 0
				then { title = "Nothing for sale yet", line = "See what's coming below." }
				else { title = "Nothing left to buy", line = "Every home for sale here is yours." },
			later = later,
		},
		on = {
			openHome = function(id: string)
				go({ page = "home", home = id })
			end,
			callAgent = function()
				if about and from and not callHim(about.id, from, true) then
					ctx.showToast("You can't call just now")
				end
			end,
		},
	}
end

BUILD.home = function(page)
	local market = state.market
	local sale = HomeBuying.find(market, page.home)
	if not (market and sale) then
		return nil
	end
	local plan = planOf(sale.id)
	local best = HomeBuying.trades(market, sale.price)[1]
	local sum = HomeBuying.sum(sale.price, cash(), best)
	local foot: { any } = {}
	if sale.owned then
		table.insert(foot, { text = "This home is yours", kind = "Wait" })
	elseif sum.enough then
		table.insert(foot, {
			text = "Buy",
			kind = if world.visit then "Other" else "Main",
			onTap = function()
				state.trade = nil
				go({ page = "buy", home = sale.id })
			end,
		})
	else
		table.insert(foot, { text = HomeBuying.need(cash(), sum.pay), kind = "Need" })
	end
	if world.visit and not sale.owned then
		table.insert(foot, {
			text = if state.going and state.going.home == sale.id then "Stop directions" else "Visit",
			kind = "Main",
			onTap = function()
				if state.going and state.going.home == sale.id then
					stopGoing()
					ctx.showToast("Directions off")
					render()
				else
					goVisit(sale.id)
				end
			end,
		})
	end
	return {
		title = sale.name,
		money = true,
		model = {
			home = { name = sale.name, kind = sale.group, picture = lookOf(sale.id).picture },
			where = HomeBuying.where(sale),
			price = Format.cash(sale.price),
			about = HomeBuying.about(plan),
			plan = plan,
			comes = Realty.COMES,
			furniture = HomeBuying.furniture(market),
			fit = HomeBuying.fit(sale.fits, sale.pieces),
			rest = sale.fits > 0 and sale.fits < sale.pieces,
		},
		on = {},
		foot = foot,
	}
end

BUILD.buy = function(page)
	local market = state.market
	local sale = HomeBuying.find(market, page.home)
	if not (market and sale) then
		return nil
	end
	local trades = HomeBuying.trades(market, sale.price)
	local trade: HomeBuying.Trade? = nil
	for _, t in trades do
		if t.id == state.trade or (state.trade == nil and trade == nil) then
			trade = t
		end
	end
	local sum = HomeBuying.sum(sale.price, cash(), trade)
	local choices = nil
	if #trades > 0 then
		choices = {}
		local function choice(id: string, title: string, line: string, t: HomeBuying.Trade?)
			local s = HomeBuying.sum(sale.price, cash(), t)
			local _, short = HomeBuying.afford(s.have, s.pay)
			table.insert(choices, {
				id = id,
				name = if id == "" then "Keep" else `Trade{id}`,
				title = title,
				line = line,
				pay = `You pay {Format.cash(s.pay)}`,
				money = if s.enough then `{Format.cash(s.left)} left` else short,
				enough = s.enough,
				on = (if trade then trade.id else "") == id,
			})
		end
		for _, t in trades do
			choice(
				t.id,
				`Trade in {t.name}`,
				`You get back {Format.cash(t.value)}. Its paint and floors stay.`,
				t
			)
		end
		choice(
			"",
			if #trades > 1 then "Keep all your homes" else "Keep both homes",
			if #trades > 1
				then "They all stay yours, just as they are."
				else `{trades[1].name} stays yours, just as it is.`
		)
	end
	local what = if trade
		then `Trade in {trade.name} and buy {sale.name}?`
		else `Buy {sale.name} for {Format.cash(sale.price)}?`
	local note = if trade
		then `You pay {Format.cash(sum.pay)} and have {Format.cash(sum.left)} left. Your furniture is kept safe for the new home.`
		else `You'll have {Format.cash(sum.left)} left. {Realty.AGENT.name} gives you the key right away.`
	return {
		title = "Buy a home",
		model = {
			home = { name = sale.name, kind = sale.group, picture = lookOf(sale.id).picture },
			where = HomeBuying.where(sale),
			price = Format.cash(sale.price),
			cash = Format.cash(cash()),
			left = Format.cash(math.abs(sum.left)),
			enough = sum.enough,
			have = `You have {Format.cash(cash())}`,
			choices = choices,
			furniture = HomeBuying.furniture(market),
		},
		on = {
			choose = function(id: string)
				state.trade = id
				render()
			end,
		},
		foot = {
			{
				text = "Go back",
				kind = "Other",
				onTap = function()
					table.remove(state.stack)
					render()
				end,
			},
			if state.waiting
				then { text = "One moment…", kind = "Wait" }
				elseif not sum.enough then { text = HomeBuying.need(cash(), sum.pay), kind = "Need" }
				else {
					text = "Buy this home",
					kind = "Main",
					onTap = function()
						state.sheet = {
							title = what,
							body = note,
							yes = "Yes, buy it",
							onYes = function()
								local request: { [string]: any } = { home = sale.id, price = sale.price }
								if trade then
									request.trade, request.value = trade.id, trade.value
								end
								deal("Buy", request, function(result)
									endWalk()
									stopGoing()
									state.bought = {
										home = sale.id,
										from = if type(result.from) == "string" then result.from else nil,
										fits = if type(result.fits) == "number" then result.fits else 0,
										pieces = if type(result.pieces) == "number" then result.pieces else 0,
										medal = result.medal == true,
									}
									state.trade, state.market = nil, nil
									askMarket()
									state.stack = {}
									go({ page = "welcome", home = sale.id })
								end)
							end,
						}
						render()
					end,
				},
		} :: { any },
	}
end

local function addressOf(homeId: string): string
	local h = homeOf(homeId)
	return if h then HomeBuying.address(h.address, h.name, h.district) else ""
end

-- The design visit starts: what's spent from here on is on its last page.
local function design(homeId: string, page: string)
	state.designing, state.spent = homeId, {}
	state.home = homeId
	state.stack = {}
	go({ page = page, home = homeId })
end

BUILD.welcome = function(page)
	local b = state.bought
	local homeId = page.home :: string
	return {
		title = "Home",
		model = {
			home = lookOf(homeId),
			address = addressOf(homeId),
			medal = if b and b.medal
				then {
					line = `You earned the {Achievements.FIRST_HOME.name} medal`,
					draw = function(place: any, size: number)
						Medal.new(place, Achievements.FIRST_HOME, size, false)
					end,
				}
				else nil,
			agent = person(Realty.AGENT),
		},
		on = {},
		foot = {
			{
				text = "Move in",
				kind = "Main",
				onTap = function()
					instead({ page = "moving", home = homeId })
				end,
			},
		} :: { any },
	}
end

BUILD.moving = function(page)
	local b = state.bought
	local homeId = page.home :: string
	if not b or b.home ~= homeId then
		return nil
	end
	local questions = {}
	if b.from and b.fits > 0 then
		local all = b.fits >= b.pieces
		table.insert(questions, {
			name = "Bring",
			title = "Bring my furniture?",
			line = if all
				then (if b.fits == 1
					then "Your piece has a place here."
					elseif b.fits == 2 then "Both your pieces have a place here."
					else `All {b.fits} of your pieces have a place here.`)
				else `{b.fits} of your {b.pieces} pieces {if b.fits == 1 then "has" else "have"} a place here. The rest stay where they are.`,
			yes = "Bring it",
			done = b.Bring,
		})
	end
	table.insert(questions, {
		name = "Live",
		title = "Live here from now on?",
		line = "You'll start the game here, and the guide's Home leads here.",
		yes = "Live here",
		done = b.Live,
	})
	local left = 0
	for _, q in questions do
		left += if q.done then 0 else 1
	end
	return {
		title = "Moving in",
		model = { questions = questions },
		on = {
			answer = function(name: string, yes: boolean)
				if not yes then
					b[name] = "Not now"
					render()
				elseif name == "Bring" then
					deal("Bring", { home = homeId, from = b.from }, function(result)
						local n = if type(result.moved) == "number" then result.moved else b.fits
						b.Bring = if n == 1 then "✓ 1 piece moved in" else `✓ {n} pieces moved in`
					end)
				else
					deal("Live", { home = homeId }, function()
						b.Live = "✓ You live here"
					end)
				end
			end,
		},
		foot = if left == 0
			then {
				{
					text = `Meet {Realty.DESIGNER.name}`,
					kind = "Main",
					onTap = function()
						design(homeId, "designer")
					end,
				},
			}
			else nil,
	}
end

BUILD.designer = function(page)
	local homeId = page.home :: string
	local walls, floor = Interiors.price("Walls") or 0, Interiors.price("Floor") or 0
	return {
		title = "Design",
		model = {
			designer = person(Realty.DESIGNER),
			department = `{Realty.DEPARTMENT} · {Realty.COMPANY}`,
			prices = `Paint is {Format.cash(walls)} a room, and a new floor {Format.cash(floor)} a room.`,
		},
		on = {},
		foot = {
			{
				text = "Later",
				kind = "Other",
				onTap = function()
					state.designing = nil
					toTab(1, homeId)
				end,
			},
			{
				text = "Meet the designer",
				kind = "Main",
				onTap = function()
					task.spawn(function()
						pcall(function()
							Net.func("HomeDeal"):InvokeServer("Visit", { home = homeId })
						end)
					end)
					instead({ page = "looks", home = homeId })
				end,
			},
		} :: { any },
	}
end

local function hasLook(record: InteriorRecord.Record): boolean
	return record.Look ~= nil and record.Look ~= ""
end

BUILD.looks = function(page)
	local homeId = page.home :: string
	local plan, own = planOf(homeId), owned()[homeId]
	if not (plan and own) then
		return nil
	end
	local looks = {}
	for _, l in HomeBuying.looks(plan, own.record) do
		table.insert(looks, {
			id = l.id,
			name = l.name,
			price = if l.price > 0 then Format.cash(l.price) else "Yours already",
			wall = l.wall,
			floor = l.floor,
			sofa = l.sofa,
		})
	end
	local after: { any } = {
		{
			text = "Later",
			kind = "Other",
			onTap = function()
				state.designing = nil
				toTab(1, homeId)
			end,
		},
		{
			-- (a home that has a look, a room of its own or a metal of its own, keeps that)
			text = if hasLook(own.record)
					or HomeBuying.changedRooms(own.record)
					or HomeBuying.changedMetal(own.record)
				then "Keep it as it is"
				else "Keep it plain",
			kind = "Other",
			onTap = function()
				if canPaint(homeId) then
					-- the walls stay plain; the furniture is still to choose
					nextPlace({ is = "Piece", home = homeId, room = 1, group = "Walls", place = 1 }, 1)
				else
					state.stack = {}
					go({ page = "done", home = homeId })
				end
			end,
		},
	}
	-- at the foot of the bigger phone; under the looks, one below the other, on the usual one
	local footed = ctx.width() >= HomesView.WIDE
	return {
		title = "Design",
		money = true,
		foot = if footed then after else nil,
		model = {
			after = if footed then nil else after,
			designer = person(Realty.DESIGNER),
			line = (
				if HomeBuying.changedRooms(own.record)
					then "The price is for the whole home. It replaces the rooms you've changed."
					else "The price is for the whole home. Trying one on is free."
			) .. (if HomeBuying.changedMetal(own.record) then " Your metal finish stays." else ""),
			looks = looks,
		},
		on = {
			pickLook = function(id: string)
				openLook(homeId, id)
			end,
		},
	}
end

BUILD.look = function(page)
	local homeId = page.home :: string
	local look = lookNamed(homeId, page.look)
	if not look then
		return nil
	end
	local rooms = {}
	for _, r in roomsOf(homeId) do
		local wall = Interiors.get(Interiors.lookFinish(look.id, r.room.uses, "Walls") or "")
		local floor = Interiors.get(Interiors.lookFinish(look.id, r.room.uses, "Floor") or "")
		if wall and floor then
			table.insert(
				rooms,
				{ name = r.name, wall = wall, floor = floor, sofa = r.room.uses[1] == "Living" }
			)
		end
	end
	return {
		title = "Design",
		money = true,
		model = {
			designer = person(Realty.DESIGNER),
			look = look,
			line = "Here's every room in it. Go to your home to see it on your own walls.",
			rooms = rooms,
		},
		on = {},
		foot = {
			{
				text = "Other looks",
				kind = "Other",
				onTap = function()
					table.remove(state.stack)
					render()
				end,
			},
			payButton("Keep this look", look.price, function()
				keepLook(homeId, look, function()
					state.stack = {}
					go({ page = "done", home = homeId })
				end)
			end),
		} :: { any },
	}
end

BUILD.done = function(page)
	local lines, total = {}, 0
	for _, l in state.spent do
		table.insert(lines, { label = l.label, amount = Format.cash(l.price) })
		total += l.price
	end
	return {
		title = "Design",
		money = true,
		model = { designer = person(Realty.DESIGNER), lines = lines, total = Format.cash(total) },
		on = {},
		foot = {
			{
				text = "See my home",
				kind = "Main",
				onTap = function()
					state.designing = nil
					toTab(1, page.home)
				end,
			},
		} :: { any },
	}
end

-- The numbered places of a home, for the plan and its names. Nil: nothing on sale has a place there.
local function placesModel(homeId: string, group: string, title: string): any
	local storeys, by = {}, {}
	for _, p in placesOf(homeId, group) do
		if not by[p.storey] then
			by[p.storey] = { storey = p.storey, places = {} }
			table.insert(storeys, by[p.storey])
		end
		table.insert(by[p.storey].places, p)
	end
	if #storeys == 0 then
		return nil
	end
	table.sort(storeys, function(a, b)
		return a.storey < b.storey
	end)
	local own = owned()[homeId]
	local standing: { [string]: string } = if own then (own :: any)[group] else {}
	return {
		title = title,
		plan = planOf(homeId),
		storeys = storeys,
		filled = function(id: string): boolean
			return standing[id] ~= nil
		end,
	}
end

local function restore(homeId: string): any
	if homeId == STUDIO then
		return {
			title = "Restore the original furniture",
			line = HomeView.restoreText(Lifestyle.home(STUDIO) :: any),
			button = "Restore original",
		} :: { any }
	end
	return {
		title = "Put everything away",
		line = "Your furniture and decorations go to storage. Paint and floors stay.",
		button = "Put it all away",
	}
end

BUILD.rooms = function()
	local homeId = subject()
	local rooms, own = roomsOf(homeId), owned()[homeId]
	local model: any = {
		rooms = rooms,
		room = math.min(state.room, math.max(#rooms, 1)),
		places = placesModel(homeId, "spots", "Furniture places"),
		restore = restore(homeId),
		costa = if #rooms > 0 then person(Realty.DESIGNER) else nil,
	}
	local foot = nil
	local room = rooms[model.room]
	if room then
		local try = state.try
		if try and try.room ~= room.id then
			try = nil
		end
		local function group(name: string, title: string): any
			local now = HomeBuying.shown(own.record, room.room, name)
			local trying = if try and try.group == name then try.finish else nil
			local finishes = HomeBuying.finishes(own.record, room.room, name)
			for _, f in finishes do
				f.on = f.id == (trying or now)
			end
			return {
				group = name,
				title = title,
				now = finishName(trying or now),
				id = trying or now,
				finishes = finishes,
				price = if name == "Metal"
					then `{HomeBuying.metalAbout(room.room)} You pay once for each finish.`
					else `{Format.cash(Interiors.price(name) or 0)} for any {if name == "Walls"
						then "color"
						else "floor"}`,
			}
		end
		model.walls, model.floor = group("Walls", "Walls"), group("Floor", "Floor")
		if table.find(HomeBuying.groups(room.room), "Metal") then
			model.metal = group("Metal", `{HomeBuying.metalPlace(room.room)} metal`)
		end
		if try then
			local tried = try :: Try
			local price = HomeBuying.price(own.record, room.room, tried.group, tried.finish)
			local metal = tried.group == "Metal"
			local where = if metal then HomeBuying.metalPlace(room.room) else room.name
			local kitchen = metal and Interiors.metalRow(room.room.uses) == "Kitchen"
			model.trying = {
				wall = Interiors.get(model.walls.id),
				floor = Interiors.get(model.floor.id),
				-- (the kitchen or the bathroom, with its metal)
				metal = if metal then (Interiors.METAL_FINISHES :: any)[tried.finish] else nil,
				kitchen = kitchen,
				tiles = (if kitchen then Interiors.FIXED.Splashback else Interiors.FIXED.Tiles).color,
				extras = Interiors.BATH_EXTRAS,
				line = `{finishName(tried.finish)} in your {string.lower(where)}. {if metal
						and price == 0
					then "It's yours already"
					else "Free to try"}.`,
			}
			foot = {
				{
					text = "Never mind",
					kind = "Other",
					onTap = function()
						state.try = nil
						render()
					end,
				},
				payButton(
					if metal and price == 0 then "Use it" else `Keep the {groupWord(tried.group)}`,
					price,
					function()
						keepFinish(homeId, room, tried.group, tried.finish, price)
					end
				),
			} :: { any }
		end
	end
	return {
		title = "Home",
		note = lookOf(homeId).name,
		model = model,
		foot = foot,
		on = {
			pickRoom = function(i: number)
				state.room, state.try = i, nil
				render()
			end,
			try = function(name: string, id: string)
				local now = HomeBuying.shown(own.record, room.room, name)
				if canPaint(homeId) then
					openRoom(homeId, model.room, name, if id ~= now then id else nil)
					return
				end
				state.try = if id == now then nil else { room = room.id, group = name, finish = id }
				render()
				if state.try then
					ctx.scrollTop()
				end
			end,
			openPlace = function(id: string)
				go({ page = "place", home = homeId, place = id, group = "spots" })
			end,
			pickALook = function()
				design(homeId, "looks")
			end,
			restore = function()
				local r = model.restore
				state.sheet = {
					title = `{r.title}?`,
					body = r.line,
					yes = "Yes",
					onYes = function()
						ask("HomeAction", table.pack("Restore", nil, nil, homeId), function()
							ctx.showToast("Done. Everything is kept safe for you")
						end)
					end,
				}
				render()
			end,
		},
	}
end

BUILD.decorations = function()
	local homeId = subject()
	return {
		title = "Home",
		note = lookOf(homeId).name,
		model = {
			line = "Prints for the walls and small pieces for the tables, from any collection.",
			places = placesModel(homeId, "decor", "Where decorations go"),
			none = `{lookOf(homeId).name} has no places for decorations yet.`,
		},
		on = {
			openPlace = function(id: string)
				go({ page = "place", home = homeId, place = id, group = "decor" })
			end,
		},
	}
end

local TAGGED: { [string]: string } = {
	Here = "Mine",
	Stored = "Mine",
	Elsewhere = "Mine",
	Buy = "Good",
	Short = "Short",
	Locked = "Plain",
	Soon = "Plain",
}

BUILD.place = function(page)
	local homeId, group = page.home :: string, page.group or "spots"
	local own = owned()[homeId]
	local place: HomeBuying.Place? = nil
	for _, p in placesOf(homeId, group) do
		if p.id == page.place then
			place = p
		end
	end
	if not (place and own) then
		return nil
	end
	local at = place :: HomeBuying.Place
	local here: string? = (own :: any)[group][at.id]
	local standing = here and Lifestyle.get(here)
	local original: string? = nil -- the studio's own piece in this place
	if homeId == STUDIO and group == "spots" then
		for _, s in (Lifestyle.home(STUDIO) :: any).spots do
			if s.id == at.id and s.replaces then
				original = Lifestyle.starterName(s)
			end
		end
	end
	local list = {}
	local all = pieces(at, group)
	if group == "decor" then
		all = HomeView.ownFirst(all, ShopApps.ownsItem) -- (a wall has a dozen to choose from)
	end
	for _, item in all do
		local s = pieceState(homeId, at, item)
		local buttons: { any } = {}
		if s.is == "Buy" then
			if world.piece and inside(homeId) then
				table.insert(buttons, {
					text = "Preview",
					kind = "Other",
					onTap = function()
						(world.piece :: any)(homeId, at.id, item.id)
						ctx.showToast(`Previewing the {HomeView.pieceName(item)} for a minute`)
						task.delay(0.6, ctx.close)
					end,
				})
			end
			table.insert(buttons, {
				text = `Buy · {Format.cash(item.price)}`,
				kind = "Main",
				onTap = function()
					state.sheet = {
						title = `Buy the {HomeView.pieceName(item)} for {Format.cash(item.price)}?`,
						body = `You'll have {Format.cash(cash() - item.price)} left. It goes in its place right away.`,
						yes = "Yes, buy it",
						onYes = function()
							buyPiece(homeId, at, item)
						end,
					}
					render()
				end,
			})
		elseif s.is ~= "Here" and s.is ~= "Soon" then
			-- ("Put away" is at the top of the page, beside what stands here)
			table.insert(buttons, pieceButton(homeId, at, item))
		end
		if s.is == "Elsewhere" and s.more then
			-- one for each home: the other stays where it is
			table.insert(buttons, {
				text = `Another · {Format.cash(item.price)}`,
				kind = "Other",
				onTap = function()
					state.sheet = {
						title = `Buy another {HomeView.pieceName(item)} for {Format.cash(item.price)}?`,
						body = `You have {ShopApps.count(item.id)}. You'll have {Format.cash(
							cash() - item.price
						)} left.`,
						yes = "Yes, buy it",
						onYes = function()
							buyPiece(homeId, at, item)
						end,
					}
					render()
				end,
			})
		end
		table.insert(list, {
			id = item.id,
			name = HomeView.pieceName(item),
			tag = if s.is == "Here"
				then "✓ Here now"
				elseif s.is == "Stored" then "Yours, in storage"
				elseif s.is == "Elsewhere" then standsAt(homeId, s.at :: any)
				elseif s.is == "Locked" then `🔒 Level {item.requires.level or 1}`
				elseif s.is == "Soon" then "Coming soon"
				else Format.cash(item.price),
			look = TAGGED[s.is],
			picture = drawPicture(item, UDim2.fromScale(1, 1)),
			buttons = buttons,
		})
	end
	local h = homeOf(homeId)
	return {
		title = "Home",
		note = h.name,
		model = {
			name = at.name,
			where = `In {h.name}`,
			now = if standing then HomeView.pieceName(standing) else original or "Empty",
			away = if standing then (if original then "Use the original" else "Put away") else nil,
			pieces = list,
		},
		on = {
			putAway = function()
				putAway(homeId, at)
			end,
		},
	}
end

-- "Directions", once the way there is known.
local function goThere(homeId: string)
	local at = world.at and world.at(homeId)
	if at then
		NavigationController.setDirections(at, lookOf(homeId).name, 8)
		ctx.showToast(`Follow the gold trail to {lookOf(homeId).name}`)
		task.delay(0.6, ctx.close)
	end
	render()
end

BUILD.mine = function()
	local homes, mine = owned(), {}
	for id, own in homes do
		if homeOf(id) then
			table.insert(mine, { id = id, at = own.boughtAt or 0 })
		end
	end
	local living = current()
	table.sort(mine, function(a, b)
		-- where they live, then the newest, and the studio last
		if (a.id == living) ~= (b.id == living) then
			return a.id == living
		end
		return if a.at ~= b.at then a.at > b.at else a.id < b.id
	end)
	local shown = {}
	for _, m in mine do
		local look = lookOf(m.id)
		local here = m.id == living
		local canGo = world.at ~= nil and world.at(m.id) ~= nil
		table.insert(shown, {
			id = m.id,
			name = look.name,
			kind = look.kind,
			picture = look.picture,
			where = addressOf(m.id),
			here = here,
			tag = if here then "You live here" elseif m.id == STUDIO then "Free forever" else "Yours for good",
			go = if not canGo
				then nil
				elseif NavigationController.directionsTo() == look.name then "Stop directions"
				else "Go there",
		})
	end
	local first: number? = nil
	for _, s in (if state.market then state.market.homes else {}) :: { HomeBuying.Sale } do
		first = math.min(first or s.level, s.level)
	end
	local district = state.market and state.market.homes[1] and state.market.homes[1].district
	return {
		title = "Home",
		model = {
			homes = shown,
			find = {
				agent = person(Realty.AGENT),
				line = if first and ctx.level() < first
					then `{Realty.KINDS[1].plural} open at Level {first}`
					else `See what's for sale{if district then ` in {district}` else ""}`,
			} :: { any },
		},
		on = {
			goThere = function(id: string)
				if NavigationController.directionsTo() == lookOf(id).name then
					NavigationController.setDirections(nil)
					ctx.showToast("Directions off")
					render()
				else
					goThere(id)
				end
			end,
			liveHere = function(id: string)
				deal("Live", { home = id }, function()
					ctx.showToast(`You live in {lookOf(id).name} now`)
				end)
			end,
			decorate = function(id: string)
				state.room = 1
				toTab(1, id)
			end,
			find = function()
				askMarket()
				go({ page = "find" })
			end,
		},
	}
end

----------------------------------------------------------------------------------------------------
-- Mr. Lockwood's call
----------------------------------------------------------------------------------------------------

local ringing: { close: (keepUp: boolean?) -> (), mine: boolean }? = nil
-- the server's call for as long as it rings, also while the phone can't show it
local offered: { group: string, from: number, heard: boolean }? = nil

local function hangUp(keepUp: boolean?)
	local call = ringing
	ringing = nil
	if call then
		call.close(keepUp)
	end
end

local function toDesk()
	local at = world.desk and world.desk()
	if at then
		NavigationController.setDirections(at, Realty.COMPANY, 8)
		ctx.showToast(`Follow the gold trail to {Realty.COMPANY}`)
		task.delay(0.6, ctx.close)
	else
		ctx.showToast(`{Realty.AGENT.name} is at {Realty.COMPANY}, {Realty.STREET}`)
	end
end

-- Shows his call over the phone's screen, about a kind of home and what they start at. `mine`: the
-- player rang him. Returns false if the phone is busy (a customer is on the line, or the player is
-- driving or riding): he's shown if they stop in time, else it doesn't count and he tries another time.
callHim = function(group: string, from: number, mine: boolean?): boolean
	local kind = Realty.kind(group)
	if ringing or not kind or not HomesApp.on() then
		return false
	end
	local function answer(what: string)
		hangUp(what == "Visit")
		if not mine then
			offered = nil
		end
		if mine and what == "NotNow" then
			return -- (they only changed their mind: his number stays)
		end
		task.spawn(function()
			pcall(function()
				Net.func("HomeDeal"):InvokeServer("Answer", { group = kind.id, answer = what })
			end)
			askMarket()
		end)
		if what == "Visit" then
			toDesk()
		end
	end
	local close = ctx.overCall(
		function(screen: any, size: any)
			return HomesView.call(kit, screen, size, {
				title = if mine then "ON THE LINE" else "INCOMING CALL",
				agent = person(Realty.AGENT),
				place = `{Realty.COMPANY}, {Realty.STREET}`,
				line = kind.call,
				from = `{kind.plural} from {Format.cash(from)}`,
				have = `You have {Format.cash(cash())}`,
				yes = "Visit him",
			}, {
				notNow = function()
					answer("NotNow")
				end,
				visit = function()
					answer("Visit")
				end,
			})
		end,
		mine == true,
		function()
			ringing = nil -- (the phone needed the screen)
		end
	)
	if not close then
		return false
	end
	ringing = { close = close, mine = mine == true }
	return true
end

-- The server's call on the phone, if the phone can show it now: at once, and again when the player gets off
-- the bike or out of the vehicle while he's still ringing. The server counts a call only once it hears that
-- it's on the screen, so that's said once.
local function showOffered()
	local call = offered
	if call and not ringing and callHim(call.group, call.from) and not call.heard then
		call.heard = true
		task.spawn(pcall, function()
			Net.func("HomeDeal"):InvokeServer("Answer", { group = call.group, answer = "Heard" })
		end)
	end
end

-- The server rings (HomeCall: { group, from, seconds }), and takes the call off again when it's over,
-- answered or missed (nil).
local function heardCall(raw: unknown)
	local call: any = if type(raw) == "table" then raw else {}
	if type(call.group) == "string" and type(call.from) == "number" then
		offered = { group = call.group, from = call.from, heard = false }
		showOffered()
	else
		local missed = offered ~= nil
		offered = nil
		if ringing and not ringing.mine then
			hangUp()
			missed = true
		end
		if missed then
			askMarket() -- (his number waits on Find a Home now)
		end
	end
end

----------------------------------------------------------------------------------------------------
-- Drawing, and HomeApp's connections
----------------------------------------------------------------------------------------------------

local closeBar: (() -> ())? = nil
local sheetNow: any = nil
local watched: any = nil
local drawnWidth, drawnHeight = 0, 0

local function clear()
	if closeBar then
		closeBar()
		closeBar = nil
	end
	if sheetNow then
		sheetNow.root:Destroy()
		sheetNow = nil
	end
end

-- The phone turned or grew with a page open: its columns and its buttons are laid out again.
function HomesApp.refit()
	if
		showing()
		and watched
		and (ctx.width() ~= drawnWidth or math.abs(ActionBar.pageHeight(watched) - drawnHeight) > 2)
	then
		ctx.renderApp()
	end
end

local TAB_PAGES = { "rooms", "decorations", "mine" }

function HomesApp.draw(body: any)
	clear()
	if watched ~= body then
		watched = body
		body:GetPropertyChangedSignal("AbsoluteSize"):Connect(HomesApp.refit)
	end
	drawnWidth, drawnHeight = ctx.width(), ActionBar.pageHeight(body)
	if not snapshot() then
		ctx.header("Home", nil, false)
		ctx.card(body, 1, "Loading your home…", nil)
		return
	end
	-- a finger's height on this screen, whatever the phone's zoom
	local tap = math.clamp(math.ceil(44 / ActionBar.zoom(body)), 36, 58)
	local size = { width = drawnWidth, tap = tap, height = drawnHeight }
	local page = top()
	local name = if page then page.page else TAB_PAGES[state.tab]
	local built = BUILD[name](page or { page = name })
	if not built then
		if page and state.market == nil then
			ctx.header("Home", nil, false)
			ctx.card(body, 1, "One moment…", nil)
			askMarket()
			return
		end
		-- (a home that's gone, or a step with nothing left to show: back a page)
		table.remove(state.stack)
		HomesApp.draw(body)
		return
	end
	ctx.header(built.title, if built.money then Format.cash(cash()) else built.note, built.money == true)
	-- (while a colour is being tried on the bigger phone or the smallest, its picture takes the tabs' place)
	if not page and not (built.model.trying and HomesView.pictureFirst(size)) then
		HomesView.segments(kit, body, 0, tap - 6, TABS, state.tab, function(i)
			toTab(i)
		end)
	end
	HomesView.draw(kit, body, size, name, built.model, built.on)
	if built.foot and #built.foot > 0 then
		local place, close = ActionBar.open(kit, body, { light = true, button = tap })
		closeBar = close
		HomesView.foot(kit, place, size, built.foot)
	end
	local s = state.sheet
	if s then
		sheetNow = kit.sheet(ctx.appView, {
			title = s.title,
			body = s.body,
			confirm = { text = s.yes, onTap = s.onYes },
			cancelText = "Not yet",
			cancelVariant = "Outline",
			left = body.Position.X.Offset, -- (beside the bigger phone's own buttons)
			onCancel = function()
				state.sheet = nil
				render()
			end,
		})
	end
end

-- The app was opened: at Rooms, or at Decorations from a painting in Shopping; a page that's waiting
-- for the player (the last page of a design visit, buying from the viewing bar) stays.
local keep = false
function HomesApp.reset()
	if keep then
		keep = false
		return
	end
	state.tab = if ShopApps.isArranging() then 2 else 1
	state.stack, state.home, state.try, state.sheet, state.room = {}, nil, nil, nil, 1
	askMarket()
end

function HomesApp.hide()
	state.sheet = nil
	clear()
end

function HomesApp.back(): boolean
	if state.sheet then
		state.sheet = nil
		return true
	elseif state.stack[1] then
		local page = table.remove(state.stack) :: Page
		if page.page == "looks" or page.page == "designer" or page.page == "done" then
			state.designing = nil
		end
		return true
	end
	return false
end

-- The phone went up or down: the bars on the screen show only while it's down.
function HomesApp.phoneMoved()
	if state.walk then
		drawWalk()
	end
end

-- The home Ms. Costa's desk is about when nobody says which: the bought one they live in, else the newest.
-- Nil: they haven't bought one.
local function toDesign(): string?
	local living, newest, at = current(), nil :: string?, -1
	for id, own in owned() do
		if id ~= STUDIO and homeOf(id) then
			if id == living then
				return id
			elseif (own.boughtAt or 0) > at then
				newest, at = id, own.boughtAt or 0
			end
		end
	end
	return newest
end

-- Opens the phone at one of the pages, for the talks at Lakewalk Realty's desks: "find", "home",
-- "designer" or "looks" (`homeId`, or the home they'd mean; without one, Find a Home), "mine", "rooms".
function HomesApp.open(page: string, homeId: string?)
	if not HomesApp.on() then
		return
	end
	state.stack, state.try, state.sheet = {}, nil, nil
	if not homeId and (page == "designer" or page == "looks") then
		homeId = toDesign()
	end
	if page == "mine" or page == "rooms" then
		state.tab, state.home = if page == "mine" then 3 else 1, homeId
	elseif homeId and (page == "designer" or page == "looks") then
		state.designing, state.spent, state.home = homeId, {}, homeId
		state.stack = { { page = page, home = homeId } }
	else
		askMarket()
		state.stack = { { page = "find" } }
		if page == "home" and homeId then
			table.insert(state.stack, { page = "home", home = homeId })
		end
	end
	ctx.openPhone("Home")
end

-- What the home itself can do for the pages (see World). Called by whoever builds each part; what's
-- given is added to what's there.
function HomesApp.setWorld(parts: World)
	for name, fn in parts :: any do
		(world :: any)[name] = fn
	end
	if ctx.appId then
		render()
	end
end

-- There from the start, for the studio and every home of the player's: the way there, whether they're
-- in it, and a piece shown in its place. (Paint needs the rooms drawn: Interior Design's Studio turn
-- calls HomesApp.setWorld({ paint = InteriorController.tryInterior }).)
local function homeWorld(): World
	return {
		at = HomeController.homePosition,
		inside = HomeController.isHome,
		piece = function(homeId, placeId, itemId)
			if not itemId then
				HomeController.endPreview()
			elseif HomeController.previewing() ~= itemId then
				-- (a preview ends by itself after a minute: while the panel is open it comes back)
				HomeController.preview(itemId, placeId, homeId)
			end
		end,
	}
end

-- For Shopping: the home they live in, if it has no place for a piece, and a preview there. (The studio has
-- a place for every piece on sale; a condo doesn't.)
local function atHome(): ShopApps.AtHome
	return {
		without = function(item)
			local id = current()
			local home, listed = homeOf(id), Lifestyle.get(item.id)
			if not (snapshot() and home and listed) or #HomeLayout.placesFor(home, listed) > 0 then
				return nil
			end
			return home.name
		end,
		preview = function(itemId)
			if not HomeController.preview(itemId) then
				return
			end
			local id = current()
			if inside(id) then
				ctx.showToast("Previewing it in your home for a minute")
				task.delay(0.6, ctx.close)
			else
				local where = if id == STUDIO then "your studio" else lookOf(id).name
				ctx.showToast(`Previewing in {where} for a minute: head home to see it`)
			end
		end,
	}
end

function HomesApp.init(context: { [string]: any })
	ctx = context
	if not HomesApp.on() then
		return
	end
	kit = KitModule.new(nil, { surface = "Light", accent = HomesView.ACCENT })
	local open = ctx.openPhone
	ctx = table.clone(context)
	ctx.openPhone = function(appId: string)
		keep = true
		open(appId)
		keep = false
	end
	for name, fn in homeWorld() :: any do
		(world :: any)[name] = (world :: any)[name] or fn
	end
	ShopApps.setHome(atHome())
	gui = Instance.new("ScreenGui")
	local g = gui :: ScreenGui
	g.Name = "HomeBars"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = false
	g.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	g.DisplayOrder = 7 -- over the HUD, under the phone
	g.Enabled = false
	g.Parent = player:WaitForChild("PlayerGui")
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		drawWalk()
	end)
	HomeController.onChanged(function()
		task.defer(drawWalk) -- (drawing the bars can itself change what the home shows)
	end)
	player:GetAttributeChangedSignal("Cash"):Connect(function()
		drawWalk()
	end)
	Net.event("HomeCall").OnClientEvent:Connect(heardCall)
	for _, name in { "DrivingRole", "Riding" } do
		player:GetAttributeChangedSignal(name):Connect(showOffered)
	end
end

return HomesApp
