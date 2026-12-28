--!strict
-- Where everything goes on the certificate for passing a course (docs/gameplay/CERTIFICATE_PROMPT.md): the card
-- as big as the screen allows, the paper (3:2) inside it, and the words on the paper, clear of its border and
-- its seal. In points; the paper's places are shares of its width and height, as in that document.
-- Pure numbers, so Lune tests it on every phone (tests/certificate.luau).

local CertificateLayout = {}

CertificateLayout.RATIO = 1.5 -- the paper's width over its height
CertificateLayout.EDGE = 4 -- kept free round the card
CertificateLayout.PAD = 6 -- the card's own rim round the paper
CertificateLayout.GAP = 6 -- between the paper and the row under it
CertificateLayout.FOOT = 44 -- that row: the XP and the button, as tall as a finger needs
CertificateLayout.FOOT_WIDEST = 420
CertificateLayout.WIDEST = 720 -- the paper's, on a computer
CertificateLayout.LEAST = 12 -- no words smaller than this (PhoneLayout.TEXT.Min)

-- One line of words, `size` being its text size on a paper 360 wide (a phone's).
export type Line = { x: number, y: number, w: number, size: number }
CertificateLayout.LINES = {
	Title = { x = 0.1, y = 0.115, w = 0.8, size = 24 },
	School = { x = 0.1, y = 0.225, w = 0.8, size = 13 },
	Name = { x = 0.1, y = 0.325, w = 0.8, size = 36 },
	Credential = { x = 0.1, y = 0.525, w = 0.8, size = 17 },
	-- beside the seal
	Day = { x = 0.085, y = 0.735, w = 0.32, size = 13 },
	Signature = { x = 0.595, y = 0.7, w = 0.32, size = 20 },
	Office = { x = 0.595, y = 0.815, w = 0.32, size = 12 },
} :: { [string]: Line }

-- The thin lines: under the name, and the two that are written on.
CertificateLayout.RULES = {
	UnderName = { x = 0.24, y = 0.495, w = 0.52 },
	UnderDay = { x = 0.09, y = 0.8, w = 0.31 },
	UnderSignature = { x = 0.6, y = 0.8, w = 0.31 },
}

export type Fit = {
	card: { w: number, h: number },
	paper: { w: number, h: number },
	foot: number, -- the row's width
	scale: number, -- the words', against a paper 360 wide
}

-- The card for a screen this big (inside Roblox's top bar and the safe area).
function CertificateLayout.fit(width: number, height: number): Fit
	local L = CertificateLayout
	local round = 2 * (L.EDGE + L.PAD)
	local tallest = height - round - L.GAP - L.FOOT
	local w = math.max(60, math.floor(math.min(width - round, tallest * L.RATIO, L.WIDEST)))
	local h = math.floor(w / L.RATIO)
	return {
		card = { w = w + 2 * L.PAD, h = h + 2 * L.PAD + L.GAP + L.FOOT },
		paper = { w = w, h = h },
		foot = math.min(w, L.FOOT_WIDEST),
		scale = w / 360,
	}
end

export type Placed = { x: number, y: number, w: number, h: number, size: number }

-- A line's place on the paper. `width(size)` measures its words: they get smaller until they fit, down to LEAST.
function CertificateLayout.place(fit: Fit, name: string, width: (size: number) -> number): Placed
	local line = CertificateLayout.LINES[name]
	local w = math.floor(line.w * fit.paper.w)
	local size = math.max(CertificateLayout.LEAST, math.floor(line.size * fit.scale))
	local usual = size
	while size > CertificateLayout.LEAST and width(size) > w do
		size -= 1
	end
	-- its box is a little taller than the words, so no letter's tail is cut off
	local room = math.ceil(size * 0.15)
	return {
		x = math.floor(line.x * fit.paper.w),
		-- (a smaller name stays in the middle of its line)
		y = math.floor(line.y * fit.paper.h + (usual - size) / 2) - room,
		w = w,
		h = size + 2 * room,
		size = size,
	}
end

-- The day beside the seal: "December 26, 2026", or "Dec 26, 2026" where that has no room (the smallest phones).
function CertificateLayout.day(
	fit: Fit,
	words: string,
	width: (words: string, size: number) -> number
): string
	if width(words, CertificateLayout.LEAST) <= math.floor(CertificateLayout.LINES.Day.w * fit.paper.w) then
		return words
	end
	return (words:gsub("^(%a%a%a)%a*", "%1"))
end

-- "Mrs. Ingram, T&L Academy": who signs, and what's printed under the line.
function CertificateLayout.signed(words: string): (string, string)
	local who, office = words:match("^(.-),%s*(.+)$")
	return who or words, office or ""
end

return CertificateLayout
