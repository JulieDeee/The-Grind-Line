--!strict
-- The phone kit's tokens (P12.2 section 4): every colour, text size, corner, gap and timing the
-- phone's screens use. Apps take these from the kit instead of setting their own, so one change
-- here restyles every app. Colours are RGB 0-255 triples; the kit turns them into Color3.
--
-- Pure Luau with no requires and no Roblox APIs, so Lune can test it. The text sizes match
-- PhoneLayout.TEXT (tests/run checks that they agree).

export type RGB = { number }

local Tokens = {}

----------------------------------------------------------------------------------------------------
-- Colours
----------------------------------------------------------------------------------------------------

Tokens.COLORS = {
	Shell = { 15, 27, 45 }, -- navy: home screen, call screen, dock
	ShellRaised = { 23, 42, 69 }, -- navy 2: home widgets, rail, notification banner
	Page = { 244, 246, 248 }, -- off-white: every light app screen
	Card = { 255, 255, 255 },
	Ink = { 15, 27, 45 }, -- titles and body text on light screens
	InkMuted = { 81, 98, 122 }, -- captions and secondary lines
	Divider = { 226, 231, 237 },
	Money = { 16, 185, 129 }, -- emerald: Wallet balance, Buy, Equipped, On duty
	Gold = { 245, 184, 61 }, -- level, XP, premium tags
	Danger = { 239, 68, 68 }, -- Decline, errors, Quit
	White = { 255, 255, 255 },
	-- The charcoal pages (Community, Shopping and Phone Studio), from the approved Shopping design (2026-12-18).
	Charcoal = { 27, 28, 33 }, -- #1B1C21
	CharcoalDeep = { 18, 19, 22 }, -- #121316, the bottom of the page
	CardDark = { 31, 33, 38 },
	InkOnDark = { 245, 246, 248 }, -- #F5F6F8
	InkOnDarkMuted = { 155, 161, 173 }, -- #9BA1AD
	DividerDark = { 46, 48, 55 },
	AccentOnDark = { 122, 162, 255 }, -- #7AA2FF, links and selected tabs on charcoal
	NewDot = { 59, 116, 255 }, -- #3B74FF
	-- (Community on charcoal, approved by Julie 2026-12-23)
	RoyalBlue = { 47, 99, 240 }, -- #2F63F0, buttons and switches on charcoal
	RaisedDark = { 51, 54, 62 }, -- #33363E, the selected tab and a bar's empty part
	MoneyOnDark = { 111, 227, 169 }, -- #6FE3A9, "Done" on charcoal
	-- (The home screen and the Wallet, approved by Julie 2026-12-20)
	MoneyInk = { 5, 150, 105 }, -- #059669, money in on a light card
	LockedIcon = { 200, 200, 206 }, -- greys a locked app's picture a little
	-- (Shopping on charcoal, approved by Julie 2026-12-18 and 2026-12-19)
	BannerLight = { 74, 134, 247 }, -- #4A86F7 to #2457D6 to #1A3AA6, the new-products banner
	BannerMid = { 36, 87, 214 },
	BannerDeep = { 26, 58, 166 },
	BannerInk = { 219, 231, 255 }, -- #DBE7FF, its small print
	ShelfLight = { 59, 62, 71 }, -- #3B3E47 to #24262B, behind a product's picture
	ShelfDeep = { 36, 38, 43 },
	WearLight = { 104, 108, 118 }, -- #686C76 to #42454D, behind clothes: most of them are dark
	WearDeep = { 66, 69, 77 },
	PriceOwned = { 111, 117, 130 }, -- #6F7582, the price of something already owned
	OwnedInk = { 155, 184, 255 }, -- #9BB8FF, "Owned" on charcoal
	Shade = { 12, 13, 16 }, -- words over a picture sit on this, see-through
}

-- A page's colours. "Light" is most apps; "Dark" is Community, Shopping and Phone Studio.
export type Surface = {
	page: RGB,
	pageBottom: RGB,
	card: RGB,
	ink: RGB,
	inkMuted: RGB,
	divider: RGB,
}

Tokens.SURFACES = {
	Light = {
		page = Tokens.COLORS.Page,
		pageBottom = Tokens.COLORS.Page,
		card = Tokens.COLORS.Card,
		ink = Tokens.COLORS.Ink,
		inkMuted = Tokens.COLORS.InkMuted,
		divider = Tokens.COLORS.Divider,
	} :: Surface,
	Dark = {
		page = Tokens.COLORS.Charcoal,
		pageBottom = Tokens.COLORS.CharcoalDeep,
		card = Tokens.COLORS.CardDark,
		ink = Tokens.COLORS.InkOnDark,
		inkMuted = Tokens.COLORS.InkOnDarkMuted,
		divider = Tokens.COLORS.DividerDark,
	} :: Surface,
}

export type SurfaceName = "Light" | "Dark"

function Tokens.surface(name: SurfaceName?): Surface
	return Tokens.SURFACES[name or "Light"] or Tokens.SURFACES.Light
end

-- `c` mixed toward `toward` by `t` (0: c, 1: toward), rounded.
function Tokens.mix(c: RGB, toward: RGB, t: number): RGB
	return {
		math.floor(c[1] + (toward[1] - c[1]) * t + 0.5),
		math.floor(c[2] + (toward[2] - c[2]) * t + 0.5),
		math.floor(c[3] + (toward[3] - c[3]) * t + 0.5),
	}
end

-- A soft background in an app's colour (a tinted card, a secondary button, a pill).
function Tokens.tint(c: RGB, surface: Surface?): RGB
	local base = (surface or Tokens.SURFACES.Light).card
	local dark = base[1] + base[2] + base[3] < 384
	return Tokens.mix(c, base, if dark then 0.78 else 0.86)
end

-- How bright a colour looks, 0 to 1, and how clearly one stands out on another (the web's measure:
-- 4.5 or more for small words).
local function luminance(c: RGB): number
	local function part(v: number): number
		local x = v / 255
		return if x <= 0.04045 then x / 12.92 else ((x + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * part(c[1]) + 0.7152 * part(c[2]) + 0.0722 * part(c[3])
end

function Tokens.contrast(a: RGB, b: RGB): number
	local x, y = luminance(a), luminance(b)
	return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
end

-- `c` as words on the dark colour `on`: itself if it can be read there, else just lighter enough.
function Tokens.legible(c: RGB, on: RGB): RGB
	local t = 0
	while t < 1 and Tokens.contrast(Tokens.mix(c, { 255, 255, 255 }, t), on) < 4.5 do
		t += 0.05
	end
	return Tokens.mix(c, { 255, 255, 255 }, math.min(t, 1))
end

-- The pressed look: a little darker.
function Tokens.pressed(c: RGB): RGB
	return Tokens.mix(c, { 0, 0, 0 }, 0.12)
end

----------------------------------------------------------------------------------------------------
-- Type, spacing, corners, touch, motion
----------------------------------------------------------------------------------------------------

-- Font names are Enum.Font items; the kit looks them up.
export type TextStyle = { size: number, font: string }

Tokens.TEXT = {
	Clock = { size = 44, font = "BuilderSansBold" } :: TextStyle, -- the home screen's clock
	Balance = { size = 40, font = "BuilderSansExtraBold" } :: TextStyle, -- the Wallet's balance
	Hero = { size = 34, font = "BuilderSansExtraBold" } :: TextStyle, -- the biggest number on a card
	Cash = { size = 28, font = "BuilderSansBold" } :: TextStyle, -- the home screen's Wallet card
	Page = { size = 26, font = "BuilderSansBold" } :: TextStyle, -- a Shopping category's name
	Display = { size = 22, font = "BuilderSansBold" } :: TextStyle, -- an app's name in its header
	Heading = { size = 18, font = "BuilderSansBold" } :: TextStyle, -- section titles
	Title = { size = 15, font = "BuilderSansBold" } :: TextStyle, -- card and row titles
	Body = { size = 13, font = "BuilderSans" } :: TextStyle, -- descriptions, messages
	Min = { size = 12, font = "BuilderSansMedium" } :: TextStyle, -- captions, tags, small print
}

export type TextName =
	"Clock"
	| "Balance"
	| "Hero"
	| "Cash"
	| "Page"
	| "Display"
	| "Heading"
	| "Title"
	| "Body"
	| "Min"

-- Gaps in design px.
Tokens.SPACE = { XS = 4, S = 8, M = 12, L = 16, XL = 24 }
Tokens.SCREEN_SIDE = 16
Tokens.BETWEEN_CARDS = 12
Tokens.INSIDE_CARD = 14

-- Corner radii in design px (a pill is fully round).
Tokens.CORNER = { Button = 12, Tile = 12, Card = 16, Sheet = 16, Dock = 26 }

-- Touch: every tap target is at least this big, with this much between targets; an icon button
-- keeps the full target around a smaller icon.
Tokens.TOUCH = 44
Tokens.TOUCH_GAP = 8
Tokens.ICON = 24

function Tokens.target(size: number): number
	return math.max(size, Tokens.TOUCH)
end

-- Timing in seconds. The phone's slide and the ring effects are approved as they are.
Tokens.MOTION = { Slide = 0.28, Press = 0.1, Banner = 2.5 }

----------------------------------------------------------------------------------------------------
-- Buttons
----------------------------------------------------------------------------------------------------

export type ButtonVariant = "Primary" | "Secondary" | "Outline" | "Quiet" | "Danger"
export type ButtonState = "Normal" | "Pressed" | "Disabled" | "Busy"

export type ButtonLook = {
	fill: RGB?, -- nil: no background
	ink: RGB,
	stroke: RGB?, -- an outline
	transparency: number, -- 0 solid; disabled buttons fade
	active: boolean, -- takes taps
	label: string?, -- replaces the label (busy)
}

-- How a button looks. `accent`: the app's colour (Money for Buy).
function Tokens.button(
	variant: ButtonVariant,
	state: ButtonState?,
	accent: RGB?,
	surface: Surface?
): ButtonLook
	local s = state or "Normal"
	local color = accent or Tokens.COLORS.Money
	local look: ButtonLook
	if variant == "Primary" then
		look = { fill = color, ink = Tokens.COLORS.White, transparency = 0, active = true }
	elseif variant == "Danger" then
		look = { fill = Tokens.COLORS.Danger, ink = Tokens.COLORS.White, transparency = 0, active = true }
	elseif variant == "Secondary" then
		look = { fill = Tokens.tint(color, surface), ink = color, transparency = 0, active = true }
	elseif variant == "Outline" then
		look = { fill = nil, ink = color, stroke = color, transparency = 0, active = true }
	else -- Quiet
		look = { fill = nil, ink = color, transparency = 0, active = true }
	end
	if s == "Pressed" and look.fill then
		look.fill = Tokens.pressed(look.fill :: RGB)
	elseif s == "Disabled" then
		look.transparency = 0.5
		look.active = false
	elseif s == "Busy" then
		look.active = false
		look.label = "…"
	end
	return look
end

----------------------------------------------------------------------------------------------------
-- Status pills and badges
----------------------------------------------------------------------------------------------------

-- The last five are a call's result in the Grind Line app's history (Level 11 playtest fix 4).
export type PillKind =
	"Free"
	| "Owned"
	| "Equipped"
	| "Locked"
	| "Cash"
	| "Robux"
	| "New"
	| "Done"
	| "Unfinished"
	| "Missed"
	| "Declined"
	| "Active"

export type PillLook = { text: string, fill: RGB, ink: RGB, icon: string? }

-- A status pill. Each carries a word, never only a colour. `value`: the level for Locked, the price
-- for Cash and Robux. `money` and `robux` format prices (Format.cash and Format.robux in the game).
function Tokens.pill(
	kind: PillKind,
	value: number?,
	money: ((number) -> string)?,
	robux: ((number) -> string)?
): PillLook
	local C = Tokens.COLORS
	if kind == "Free" then
		return { text = "Free", fill = Tokens.tint(C.Money), ink = Tokens.mix(C.Money, { 0, 0, 0 }, 0.3) }
	elseif kind == "Owned" then
		return { text = "Owned", fill = Tokens.mix(C.InkMuted, C.White, 0.85), ink = C.InkMuted, icon = "✓" }
	elseif kind == "Equipped" then
		return { text = "Equipped", fill = C.Money, ink = C.White, icon = "✓" }
	elseif kind == "Locked" then
		return {
			text = `Level {value or 1}`,
			fill = Tokens.mix(C.InkMuted, C.White, 0.85),
			ink = C.InkMuted,
			icon = "🔒",
		}
	elseif kind == "Cash" then
		local n = value or 0
		return { text = if money then money(n) else `${n}`, fill = C.Money, ink = C.White }
	elseif kind == "Robux" then
		local n = value or 0
		return { text = if robux then robux(n) else tostring(n), fill = C.Ink, ink = C.White }
	elseif kind == "Done" then
		return {
			text = "Done",
			fill = Tokens.tint(C.Money),
			ink = Tokens.mix(C.Money, { 0, 0, 0 }, 0.3),
			icon = "✓",
		}
	elseif kind == "Unfinished" then
		return { text = "Part done", fill = Tokens.tint(C.Gold), ink = Tokens.mix(C.Gold, { 0, 0, 0 }, 0.45) }
	elseif kind == "Missed" then
		return { text = "Missed", fill = C.Danger, ink = C.White }
	elseif kind == "Declined" then
		return { text = "Declined", fill = Tokens.mix(C.InkMuted, C.White, 0.85), ink = C.InkMuted }
	elseif kind == "Active" then
		return { text = "In progress", fill = C.Ink, ink = C.White }
	end
	return { text = "New", fill = C.NewDot, ink = C.White }
end

Tokens.BADGE_CAP = 9

-- A badge's text: nil hides it; numbers over the cap show "9+".
function Tokens.badgeText(count: number): string?
	if count <= 0 then
		return nil
	end
	return if count > Tokens.BADGE_CAP then `{Tokens.BADGE_CAP}+` else tostring(math.floor(count))
end

----------------------------------------------------------------------------------------------------
-- Portraits
----------------------------------------------------------------------------------------------------

-- A customer without a picture (Config/NPCs `portrait`) shows their initials on one of these soft
-- colours, picked from their id, as Contacts and calls have since Milestone 4.
Tokens.PORTRAIT = {
	{ 253, 226, 200 },
	{ 204, 228, 250 },
	{ 226, 216, 250 },
	{ 214, 240, 222 },
}

-- Up to two initials, skipping titles such as "Mrs." and "Mr.".
function Tokens.initials(name: string): string
	local out = ""
	for word in string.gmatch(name, "%S+") do
		if not string.find(word, ".", 1, true) then
			out ..= string.sub(word, 1, 1)
		end
	end
	return string.upper(string.sub(out, 1, 2))
end

function Tokens.portraitColor(id: string): RGB
	local sum = 0
	for i = 1, #id do
		sum += string.byte(id, i)
	end
	return Tokens.PORTRAIT[sum % #Tokens.PORTRAIT + 1]
end

----------------------------------------------------------------------------------------------------
-- Grids
----------------------------------------------------------------------------------------------------

-- Columns for category blocks, product tiles and image grids: three in the wide Expanded layout,
-- two elsewhere.
function Tokens.columns(layoutKind: string?): number
	return if layoutKind == "Expanded" then 3 else 2
end

-- One cell's width (design px) in a grid `width` wide with `columns` columns.
function Tokens.cellWidth(width: number, columns: number): number
	local gap = Tokens.BETWEEN_CARDS
	return math.floor((width - gap * (columns - 1)) / columns)
end

return Tokens
