--!strict
-- (Level 15) The helper's hire card and its line in the Grind Line app: DRAWINGS ONLY (Department 12, 2026-12-29).
-- Nothing in the game uses this file yet. There is no product and no price prompt, and no button here does anything:
-- the look and the words need Julie's yes first, and creating the product (199 Robux) needs another.
--
-- The words are docs/gameplay/HELPER_ROBUX_EXCEPTION_PROPOSAL.md's, section 5. They promise company and speed, never
-- more money, and never say that the Robux offer ends. The prices come in from whoever shows it.

local Tokens = if script then require(script.Parent.Tokens) else (require :: any)("./Tokens")
local Parts = if script then require(script.Parent.Parts) else (require :: any)("./Parts")
local Glyphs = if script then require(script.Parent.Glyphs) else (require :: any)("./Glyphs")

export type Offer = "Robux" | "Cash" | "Have"

export type Words = {
	title: string,
	text: { string },
	hire: string?, -- (nil: nothing to hire)
	no: string?,
}

local HelperView = {}

-- `robux` and `cash`: the prices as written (Util/Format), "Cash" opening at `cashLevel`.
function HelperView.words(offer: Offer, robux: string, cash: string, cashLevel: number): Words
	if offer == "Have" then
		return { title = "Your helper is already with you.", text = {} }
	elseif offer == "Cash" then
		return {
			title = "Hire a helper",
			text = {
				`You can now hire a helper for {cash}. They work beside you on jobs for a whole street or building, and do a third of the work. Your pay and XP for each job stay the same.`,
			},
			hire = `Hire for {cash}`,
			no = "Not now",
		}
	end
	return {
		title = "Hire a helper",
		text = {
			"A helper works beside you on jobs for a whole street or building, and does a third of the work. Your pay and XP for each job stay the same.",
			`Hire one now for {robux}. Or wait until Level {cashLevel} and hire the same helper for {cash}. Either way, they're yours for good.`,
		},
		hire = `Hire for {robux}`,
		no = "Not now",
	}
end

-- The card over the game, in the level-up card's colours. Both buttons are the same size.
function HelperView.card(kit: any, parent: any, words: Words, width: number): any
	local E, C = kit.env, Tokens.COLORS
	local card = kit.make("Frame", {
		Name = "HireHelper",
		BackgroundColor3 = kit.color(C.Shell),
		Size = E.UDim2.fromOffset(width, 0),
		AutomaticSize = E.Enum.AutomaticSize.Y,
		Parent = parent,
	}, {
		kit.corner(Tokens.CORNER.Card),
		kit.padding(16, 18, 16),
		kit.list(10),
		kit.make("UIStroke", { Color = kit.color(C.Gold), Thickness = 2 }),
	})
	local head = Parts.box(kit, card, "Head", 1)
	local tile = kit.make("Frame", {
		Name = "Picture",
		BackgroundColor3 = kit.color(Tokens.mix(C.Gold, C.Shell, 0.78)),
		Size = E.UDim2.fromOffset(44, 44),
		Parent = head,
	}, { kit.corner(nil) })
	local icon = Glyphs.draw(kit, tile, "People", 24, C.Gold)
	icon.AnchorPoint = E.Vector2.new(0.5, 0.5)
	icon.Position = E.UDim2.fromScale(0.5, 0.5)
	kit.text("Display", {
		Name = "Title",
		Text = words.title,
		TextColor3 = kit.color(C.White),
		AnchorPoint = E.Vector2.new(0, 0.5),
		Position = E.UDim2.new(0, 56, 0.5, 0),
		Size = E.UDim2.new(1, -56, 0, 0),
		Parent = head,
	})
	for i, line in words.text do
		kit.text("Body", {
			Name = `Text{i}`,
			Font = E.Enum.Font[Tokens.TEXT.Min.font],
			TextSize = 15,
			Text = line,
			TextColor3 = kit.color(C.Page),
			LayoutOrder = 1 + i,
			Parent = card,
		})
	end
	if words.hire then
		local row =
			Parts.box(kit, card, "Buttons", 9, { kit.padding(4, 0, 0), kit.list(Tokens.TOUCH_GAP, true) })
		local half = E.UDim.new(0.5, -Tokens.TOUCH_GAP / 2)
		kit.button(row, { name = "Hire", text = words.hire, accent = C.MoneyInk, width = half, order = 1 })
		kit.button(row, { name = "NotNow", text = words.no, accent = C.ShellRaised, width = half, order = 2 })
	end
	return card
end

-- Its line in the Grind Line app, on the light page: the hire card opens from it.
function HelperView.row(kit: any, parent: any, order: number, words: Words): any
	local E = kit.env
	local row = Parts.panel(kit, parent, "Helper", order)
	kit.padding(10, Tokens.SPACE.M).Parent = row
	Parts.chip(kit, row, "People", true)
	local text = Parts.box(kit, row, "Words", 1, { kit.list(1) })
	text.Position = E.UDim2.fromOffset(41, 0)
	text.Size = E.UDim2.new(1, if words.hire then -59 else -41, 0, 0)
	kit.text("Title", { Name = "Title", Text = words.title, LayoutOrder = 1, Parent = text })
	if words.hire then
		kit.text("Min", {
			Name = "What",
			Text = "Works beside you on jobs for a whole street or building",
			TextColor3 = kit.color(kit.surface.inkMuted),
			LayoutOrder = 2,
			Parent = text,
		})
		Parts.chevron(kit, row)
	end
	return row
end

return HelperView
