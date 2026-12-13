--!strict
-- How the phone is drawn on a screen (Milestone 7B, docs/gameplay/PHONE_ORIENTATION_PLAN.md).
--
-- One phone, one set of apps, one state; only its frame and scale change. Every app draws into the
-- phone's app view at whatever width it gets (Scale widths, automatic heights, vertical scrolling),
-- so an app works in every layout as long as it never assumes the phone's height.
--
--   Desktop    keyboard and mouse: today's phone peeking at the bottom right (unchanged).
--   Tablet     touch, a big screen: today's phone-shaped panel, scaled up (capped).
--   Landscape  touch, a phone held sideways: today's phone, scaled to the screen's height.
--   Expanded   touch, a phone held sideways, after the player taps "Bigger": the phone turned on its
--              side, filling the screen, with a slim rail on the left for back, home and close.
--   Portrait   touch, a phone held upright (the phone is open and rotation is on): no bezel, filling
--              the screen's safe area.
--
-- Sizes are in UI pixels (a ScreenGui's AbsoluteSize: the screen inside the Roblox safe insets).
-- The phone is laid out at `w` x `h` design pixels and shown at `scale`, so design text of size n
-- shows at n * scale UI pixels.
--
-- Pure Luau, no Roblox APIs, so Lune can test it.

local PhoneLayout = {}

export type Kind = "Desktop" | "Tablet" | "Landscape" | "Expanded" | "Portrait"

export type Layout = {
	kind: Kind,
	scale: number, -- the UIScale
	w: number, -- design width
	h: number, -- design height
	full: boolean, -- fills the screen (Portrait, Expanded): no bezel, the world hidden behind it
	compact: boolean, -- the short phone (no big clock on the home screen)
}

PhoneLayout.W = 300 -- the phone's design width (Desktop, Tablet, Landscape; Portrait's widest)
PhoneLayout.H = 620 -- its design height
PhoneLayout.H_COMPACT = 470 -- the short phone, for short screens
PhoneLayout.COMPACT_BELOW = 520 -- touch screens shorter than this get the short phone
PhoneLayout.MARGIN = 16
-- A touch screen whose short side is under this is a phone (phones: 320-440; tablets: 600 and up).
PhoneLayout.PHONE_BELOW = 500
-- The scale that shows the phone's 12 px body text at 16 UI pixels.
PhoneLayout.READABLE = 4 / 3
PhoneLayout.MIN_PORTRAIT_W = 260 -- narrowest portrait design width (small phones scale less)
PhoneLayout.MIN_EXPANDED_H = 200 -- shortest expanded design height (short phones scale less)
PhoneLayout.TABLET_MAX = 1.6 -- a tablet's phone panel never grows past this
PhoneLayout.RAIL = 96 -- the expanded layout's left rail (design px)

-- The phone's text sizes, in design pixels (Theme.PhoneText). The full-screen phone shows them at
-- 4/3, so the smallest is 16 on screen. Nothing in the phone goes below Min (tests/run checks the
-- phone's files); new apps (Business, the Contract Marketplace) use these.
PhoneLayout.TEXT = {
	Min = 12, -- captions, tags, small print
	Body = 13,
	Title = 15, -- a card's title
	Heading = 18,
	Display = 22, -- an app's name in its header
}

-- Is a touch screen of this size a phone (not a tablet)?
function PhoneLayout.isPhone(x: number, y: number): boolean
	return math.min(x, y) < PhoneLayout.PHONE_BELOW
end

-- The layout for a screen. `touch`: the player's preferred input is touch. `expanded`: the player
-- picked the bigger landscape phone. A phone screen taller than wide is Portrait (the game only
-- turns upright while the phone is open with rotation on).
function PhoneLayout.choose(touch: boolean, x: number, y: number, expanded: boolean): Layout
	local W, H = PhoneLayout.W, PhoneLayout.H
	if not touch then
		local scale = math.clamp(y * 0.74 / H, 0.55, 1.05)
		return { kind = "Desktop", scale = scale, w = W, h = H, full = false, compact = false }
	end
	local phone = PhoneLayout.isPhone(x, y)
	if phone and y > x then
		local scale = math.max(x / W, math.min(PhoneLayout.READABLE, x / PhoneLayout.MIN_PORTRAIT_W))
		-- (shorter than the tall phone: the home screen drops the big clock, as the short phone does)
		local h = y / scale
		return { kind = "Portrait", scale = scale, w = x / scale, h = h, full = true, compact = h < 600 }
	end
	if phone and expanded then
		local scale = math.min(PhoneLayout.READABLE, y / PhoneLayout.MIN_EXPANDED_H)
		return { kind = "Expanded", scale = scale, w = x / scale, h = y / scale, full = true, compact = true }
	end
	local compact = y < PhoneLayout.COMPACT_BELOW
	local h = if compact then PhoneLayout.H_COMPACT else H
	local scale = math.min((y - 16) / h, (x - 2 * PhoneLayout.MARGIN) / W)
	if not phone then
		scale = math.min(scale, PhoneLayout.TABLET_MAX)
	end
	return {
		kind = if phone then "Landscape" else "Tablet",
		scale = scale,
		w = W,
		h = h,
		full = false,
		compact = compact,
	}
end

-- Should the game follow the device upright (ScreenOrientation Sensor) right now? Only on a phone
-- with touch, while the player has the phone open, with "Rotate to portrait" on. `auto`: the phone
-- was opened by an incoming call, which never turns the screen by itself.
function PhoneLayout.wantsSensor(
	touch: boolean,
	x: number,
	y: number,
	open: boolean,
	rotate: boolean,
	auto: boolean
): boolean
	return touch and open and rotate and not auto and PhoneLayout.isPhone(x, y)
end

-- How many app icons fit across the home screen grid (each `cell` wide, `pad` apart), at least 4.
function PhoneLayout.columns(width: number, cell: number, pad: number): number
	return math.max(4, math.floor((width + pad) / (cell + pad)))
end

-- The UI pixels design text of `size` shows at.
function PhoneLayout.shown(size: number, layout: Layout): number
	return size * layout.scale
end

return PhoneLayout
