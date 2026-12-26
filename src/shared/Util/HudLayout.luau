--!strict
-- Where the job card and the short message go at the top of the screen (HudController), in the HUD's
-- own units: the screen's pixels over the HUD's UIScale.
-- (QA, 2026-12-24) Upright, or in a narrow window, the card in the middle lay over the cash and level
-- pills. And the message had the card's own place: "Step outside to get your bike" hid its title.
-- Pure Luau, so Lune tests it.

local HudLayout = {}

HudLayout.LEFT = 16 -- the pills' left edge
HudLayout.TOP = 12 -- the top of the pills, and of the card in its usual place
HudLayout.COLUMN = 240 -- the widest pill (the level's)
HudLayout.PILL_GAP = 8 -- between two pills
HudLayout.CARD = 320 -- the job card's width
HudLayout.GAP = 8 -- the least room between the card and what's beside, above or under it
-- (Julie, 2026-12-25) On a touch screen the card folds to a slim bar (Util/JobBar).
HudLayout.BAR = 42 -- its height: 30 pixels on a phone
HudLayout.BAR_WIDEST = 360 -- and the widest it gets: 259 pixels there
HudLayout.TAP = 44 -- the least a finger needs, in the screen's own pixels

-- The bottom edge of the pills, from the heights of the ones showing.
function HudLayout.columnBottom(heights: { number }): number
	local bottom = HudLayout.TOP
	for i, height in heights do
		bottom += height + (if i > 1 then HudLayout.PILL_GAP else 0)
	end
	return bottom
end

-- The job card: how far right of the screen's middle, and its top. In the middle at the top where it
-- clears the pills; on a short screen that's a little too narrow, moved right just enough; else
-- under the pills. `card` is its width: the slim bar goes by its widest, so it never moves as its
-- words change.
function HudLayout.card(width: number, height: number, columnBottom: number, card: number?): (number, number)
	local half = (card or HudLayout.CARD) / 2
	local middle = width / 2
	local clear = HudLayout.LEFT + HudLayout.COLUMN + HudLayout.GAP + half
	if middle >= clear then
		return 0, HudLayout.TOP
	elseif width > height and clear + half + HudLayout.GAP <= width then
		return clear - middle, HudLayout.TOP
	end
	return 0, columnBottom + HudLayout.GAP
end

-- The message's top: under the card while one shows (`cardHeight`), else in the card's place.
function HudLayout.message(cardTop: number, cardHeight: number?): number
	return if cardHeight then cardTop + cardHeight + HudLayout.GAP else cardTop
end

-- Room for a finger around something thinner than one: the top and height of what takes the tap, for
-- something `height` tall at `top`, with the HUD at `scale`. Around its middle, but on the screen.
function HudLayout.reach(top: number, height: number, scale: number): (number, number)
	local tall = math.max(height, math.ceil(HudLayout.TAP / math.max(scale, 0.1)))
	return math.max(0, top - (tall - height) / 2), tall
end

return HudLayout
