--!strict
-- The Wallet (P12.2 step 5; its design approved by Julie 2026-12-18 and 2026-12-20): the balance
-- first, with the player's level and stars, then their last payments grouped by day. The app's id is
-- still "Bank", with the same payment list from the server (EconomyService); nothing here moves money.
--   WalletView.draw(kit, body, order, model, on)
--
-- Reasons read "Job: Lawn Mowing" or "Equipment Purchase: Hartwell Pro Squeegee": the part after the
-- colon is the payment's name, the part before it its kind.
-- Pure but for the kit, so Lune can build and check it off Studio.

local Tokens = if script then require(script.Parent.Tokens) else (require :: any)("./Tokens")
local Parts = if script then require(script.Parent.Parts) else (require :: any)("./Parts")

local WalletView = {}

export type Payment = { amount: number, reason: string, time: number }
-- A moment on the player's own clock (os.date("*t")).
export type Date = {
	year: number,
	month: number,
	day: number,
	yday: number,
	wday: number,
	hour: number,
	min: number,
}
export type Day = { label: string, rows: { Payment } }

export type Model = {
	balance: string,
	level: number,
	stars: string, -- "1,204"
	payments: { Payment },
	keeps: number, -- how many payments the list holds
	now: number,
	dateOf: (time: number) -> Date,
	cash: (amount: number) -> string,
	jobIcons: { [string]: string }, -- each job's picture, by the job's name
}

local WEEKDAYS = { "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday" }
local MONTHS = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }
local DAY = 86400

-- "Job: Lawn Mowing" -> "Job", "Lawn Mowing"; a reason with no colon is all name.
function WalletView.split(reason: string): (string?, string)
	local kind, name = string.match(reason, "^([^:]+):%s*(.+)$")
	if kind == "Company" then -- (Level 17, off) "Company: the unit" shows as "The unit"
		return kind, string.upper(string.sub(name :: string, 1, 1)) .. string.sub(name :: string, 2)
	elseif kind then
		return kind, name :: string
	end
	return nil, reason
end

function WalletView.timeText(d: Date): string
	local hour = if d.hour % 12 == 0 then 12 else d.hour % 12
	-- (a no-break space: "AM" never goes to the next line alone)
	return string.format("%d:%02d\u{00A0}%s", hour, d.min, if d.hour < 12 then "AM" else "PM")
end

-- A payment's small picture: a job's own (`jobIcons`, by the job's name), or its kind's.
function WalletView.iconOf(kind: string?, name: string, into: boolean, jobIcons: { [string]: string }): string
	if kind == "Job" or (kind and string.sub(kind, 1, 5) == "Job, ") then
		-- (a delivery cut short reads "Package Delivery (2 of 3)")
		return jobIcons[name] or jobIcons[(string.gsub(name, "%s*%(%d+ of %d+%)$", ""))] or "💼"
	elseif kind == "Wallpaper Purchase" then
		return "🖼️"
	elseif kind == "Company" then
		return "📈" -- (Level 17, off) registering it, and its unit
	elseif into then
		return "💵"
	end
	return "🛒"
end

-- "Equipment Purchase" reads "Equipment purchase" under the payment's name. (Level 17, off) A job done for the
-- player's own company says so, "Job, Long Lawn Company", with the company's name as they wrote it.
function WalletView.kindText(kind: string): string
	if string.sub(kind, 1, 5) == "Job, " then
		return kind
	end
	return string.sub(kind, 1, 1) .. string.lower(string.sub(kind, 2))
end

-- Room for an amount in Title size ("−$12,500"): about 9 px a figure.
function WalletView.amountWidth(amount: string): number
	return (utf8.len(amount) or #amount) * 9 + 2
end

local function sameDay(a: Date, b: Date): boolean
	return a.year == b.year and a.yday == b.yday
end

-- "Today", "Yesterday", a weekday in the last week, then "Dec 12" (with its year if it's not this
-- one). Days turn at the player's own midnight.
function WalletView.dayLabel(time: number, now: number, dateOf: (number) -> Date): string
	local d, today = dateOf(time), dateOf(now)
	if time >= now or sameDay(d, today) then
		return "Today"
	end
	for back = 1, 6 do
		if sameDay(d, dateOf(now - back * DAY)) then
			return if back == 1 then "Yesterday" else WEEKDAYS[d.wday]
		end
	end
	return `{MONTHS[d.month]} {d.day}` .. (if d.year ~= today.year then `, {d.year}` else "")
end

-- The payments by day, newest first, in the server's order.
function WalletView.days(payments: { Payment }, now: number, dateOf: (number) -> Date): { Day }
	local out: { Day } = {}
	for _, p in payments do
		local label = WalletView.dayLabel(p.time, now, dateOf)
		local last = out[#out]
		if last and last.label == label then
			table.insert(last.rows, p)
		else
			table.insert(out, { label = label, rows = { p } })
		end
	end
	return out
end

local function pill(kit: any, parent: any, order: number, name: string, words: string)
	local E = kit.env
	local root = kit.make("Frame", {
		Name = name,
		BackgroundColor3 = kit.color(Tokens.COLORS.White),
		BackgroundTransparency = 0.88,
		Size = E.UDim2.fromOffset(0, 26),
		AutomaticSize = E.Enum.AutomaticSize.X,
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(nil), kit.padding(0, 11) })
	kit.text("Min", {
		Name = "Label",
		Size = E.UDim2.fromOffset(0, 26),
		AutomaticSize = E.Enum.AutomaticSize.X,
		TextYAlignment = E.Enum.TextYAlignment.Center,
		TextWrapped = false,
		TextColor3 = kit.color(Tokens.COLORS.White),
		Text = words,
		Parent = root,
	})
end

local function balance(kit: any, parent: any, order: number, m: Model)
	local E = kit.env
	local root = kit.make("Frame", {
		Name = "Balance",
		BackgroundColor3 = kit.color(Tokens.COLORS.White), -- (the gradient's base)
		Size = E.UDim2.new(1, 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		LayoutOrder = order,
		Parent = parent,
	}, { kit.corner(Tokens.CORNER.Card) })
	-- navy, with a soft gold light toward the top right
	local C = Tokens.COLORS
	kit.make("UIGradient", {
		Name = "Glow",
		Rotation = -28,
		Color = E.ColorSequence.new({
			E.ColorSequenceKeypoint.new(0, kit.color(C.Shell)),
			E.ColorSequenceKeypoint.new(0.55, kit.color(C.ShellRaised)),
			E.ColorSequenceKeypoint.new(1, kit.color(Tokens.mix(C.Gold, C.ShellRaised, 0.66))),
		}),
		Parent = root,
	})
	local inside = kit.make("Frame", {
		Name = "Inside",
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		Parent = root,
	}, { kit.padding(Tokens.SPACE.L, Tokens.SPACE.L), kit.list(Tokens.SPACE.XS) })
	kit.text("Min", {
		Name = "Label",
		Text = "BALANCE",
		TextColor3 = kit.color(C.InkOnDarkMuted),
		LayoutOrder = 1,
		Parent = inside,
	})
	local amount = kit.text("Balance", {
		Name = "Amount",
		Text = m.balance,
		Size = E.UDim2.new(1, 0, 0, 46),
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextScaled = true, -- (a big balance shrinks to fit its line)
		TextColor3 = kit.color(C.White),
		LayoutOrder = 2,
		Parent = inside,
	})
	kit.make("UITextSizeConstraint", {
		MinTextSize = Tokens.TEXT.Heading.size,
		MaxTextSize = Tokens.TEXT.Balance.size,
		Parent = amount,
	})
	local pills = kit.make("Frame", {
		Name = "Pills",
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, 34),
		LayoutOrder = 3,
		Parent = inside,
	}, { kit.padding(Tokens.SPACE.S, 0, 0, 0), kit.list(Tokens.SPACE.S, true) })
	pill(kit, pills, 1, "Level", `Level {m.level}`)
	pill(kit, pills, 2, "Stars", `{m.stars} ★ reputation`)
end

-- Money in is green, with a plus; money out has a minus. A purchase, a tip and a job's pay each have
-- their own tile.
local function tileInk(kind: string?): { number }
	if kind == "Tip" then
		return Tokens.COLORS.Gold
	elseif kind == "Job" then
		return Tokens.COLORS.Money
	end
	return Tokens.COLORS.RoyalBlue
end

local function row(kit: any, parent: any, order: number, p: Payment, m: Model)
	local E = kit.env
	local kind, name = WalletView.split(p.reason)
	local when = WalletView.timeText(m.dateOf(p.time))
	local root = kit.make("Frame", {
		Name = "Payment",
		BackgroundTransparency = 1,
		Size = E.UDim2.new(1, 0, 0, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		LayoutOrder = order,
		Parent = parent,
	}, { kit.padding(Tokens.SPACE.S + 2, Tokens.SPACE.M) })
	local tile = kit.make("Frame", {
		Name = "Tile",
		AnchorPoint = E.Vector2.new(0, 0.5),
		Position = E.UDim2.fromScale(0, 0.5),
		Size = E.UDim2.fromOffset(40, 40),
		BackgroundColor3 = kit.color(Tokens.tint(tileInk(kind), kit.surface)),
		Parent = root,
	}, { kit.corner(Tokens.CORNER.Tile) })
	local icon = kit.glyph(tile, WalletView.iconOf(kind, name, p.amount > 0, m.jobIcons), 34)
	icon.AnchorPoint = E.Vector2.new(0.5, 0.5)
	icon.Position = E.UDim2.fromScale(0.5, 0.5)
	local into = p.amount > 0
	local amount = (if into then "+" else "−") .. m.cash(math.abs(p.amount))
	-- the name gets all the room the amount leaves
	local room = WalletView.amountWidth(amount)
	local words = kit.make("Frame", {
		Name = "Words",
		BackgroundTransparency = 1,
		Position = E.UDim2.fromOffset(52, 0),
		Size = E.UDim2.new(1, -52 - room - Tokens.SPACE.S, 0, 40),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		Parent = root,
	}, { kit.list(1) })
	words:FindFirstChildOfClass("UIListLayout").VerticalAlignment = E.Enum.VerticalAlignment.Center
	kit.text("Title", { Name = "Name", Text = name, LayoutOrder = 1, Parent = words })
	kit.text("Min", {
		Name = "Kind",
		Text = if kind then `{WalletView.kindText(kind)} · {when}` else when,
		TextColor3 = kit.color(kit.surface.inkMuted),
		LayoutOrder = 2,
		Parent = words,
	})
	kit.text("Title", {
		Name = "Amount",
		AnchorPoint = E.Vector2.new(1, 0.5),
		Position = E.UDim2.fromScale(1, 0.5),
		Size = E.UDim2.fromOffset(room, 20),
		AutomaticSize = E.Enum.AutomaticSize.None,
		TextWrapped = false,
		TextXAlignment = E.Enum.TextXAlignment.Right,
		TextYAlignment = E.Enum.TextYAlignment.Center,
		TextColor3 = kit.color(if into then Tokens.COLORS.MoneyInk else kit.surface.ink),
		Text = amount,
		Parent = root,
	})
end

-- A first day: what fills the list, and the way to it.
local function empty(kit: any, parent: any, order: number, on: { grindLine: () -> () })
	local E = kit.env
	local root = Parts.panel(kit, parent, "Empty", order)
	kit.padding(Tokens.SPACE.XL, Tokens.SPACE.L).Parent = root
	kit.list(Tokens.SPACE.S, false, true).Parent = root
	kit.glyph(root, "🧾", 56).LayoutOrder = 1
	kit.text("Title", {
		Name = "Title",
		Text = "No payments yet",
		TextXAlignment = E.Enum.TextXAlignment.Center,
		LayoutOrder = 2,
		Parent = root,
	})
	kit.text("Body", {
		Name = "Line",
		Text = "Take a job from the Grind Line. Your pay and tips will show up here.",
		TextColor3 = kit.color(kit.surface.inkMuted),
		TextXAlignment = E.Enum.TextXAlignment.Center,
		LayoutOrder = 3,
		Parent = root,
	})
	kit.button(root, {
		name = "GrindLine",
		text = "Open the Grind Line",
		variant = "Primary",
		onTap = on.grindLine,
		order = 4,
	})
end

-- Draws the app into `body` from `order`. on: grindLine(). Returns the next order.
function WalletView.draw(kit: any, body: any, order: number, m: Model, on: { grindLine: () -> () }): number
	balance(kit, body, order, m)
	local at = order + 1
	if #m.payments == 0 then
		Parts.caption(kit, body, at, "RECENT ACTIVITY")
		empty(kit, body, at + 1, on)
		return at + 2
	end
	Parts.caption(kit, body, at, "RECENT ACTIVITY", `your last {m.keeps} payments`)
	at += 1
	for _, day in WalletView.days(m.payments, m.now, m.dateOf) do
		local heading = Parts.caption(kit, body, at, string.upper(day.label))
		heading.Name = "Day"
		local card = Parts.panel(kit, body, "Payments", at + 1)
		kit.list(0).Parent = card
		for i, p in day.rows do
			if i > 1 then
				Parts.divider(kit, card, i * 2 - 1)
			end
			row(kit, card, i * 2, p, m)
		end
		at += 2
	end
	return at
end

return WalletView
