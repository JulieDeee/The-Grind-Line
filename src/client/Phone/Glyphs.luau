--!strict
-- The phone's small line icons (Julie approved the Community pictures with drawn icons,
-- 2026-12-23), drawn from plain frames: no emoji, which look different on every device, and no
-- pictures to upload or load. Each is lines, circles and filled boxes on a 24 x 24 grid.
--   Glyphs.draw(kit, parent, name, size, ink) -> Frame (size x size)
-- Built with the kit's `env`, so Lune can build and check them off Studio.

type RGB = { number }
type Line = { number } -- x1, y1, x2, y2, x3, y3, ...
type Circle = { number } -- x, y, radius, filled (1) or not
type Box = { number } -- x, y (top left), width, height, corner radius

local Glyphs = {}

local WEIGHT = 2 -- a line's width on the grid

Glyphs.SHAPES = {
	Pin = {
		lines = { { 12, 21.5, 6.6, 14.5, 5, 10, 6.8, 5.6, 12, 3, 17.2, 5.6, 19, 10, 17.4, 14.5, 12, 21.5 } },
		circles = { { 12, 10, 2.4 } },
	},
	Route = {
		lines = { { 8.6, 19, 15, 19, 18, 16, 15, 12.5, 9, 12.5, 6, 9, 9, 5, 15.4, 5 } },
		circles = { { 6, 19, 2.6 }, { 18, 5, 2.6 } },
	},
	Award = { lines = { { 8.8, 14, 7.5, 21.5, 12, 18.8, 16.5, 21.5, 15.2, 14 } }, circles = { { 12, 9, 6 } } },
	Clock = { lines = { { 12, 6.8, 12, 12.3, 15.6, 14.4 } }, circles = { { 12, 12, 9 } } },
	Bell = {
		lines = {
			{ 4, 17.5, 20, 17.5, 18, 14.5, 18, 10, 16, 5.8, 12, 4.2, 8, 5.8, 6, 10, 6, 14.5, 4, 17.5 },
			{ 10.4, 21, 13.6, 21 },
		},
	},
	BellOff = {
		lines = {
			{ 4, 17.5, 20, 17.5, 18, 14.5, 18, 10, 16, 5.8, 12, 4.2, 8, 5.8, 6, 10, 6, 14.5, 4, 17.5 },
			{ 10.4, 21, 13.6, 21 },
			{ 3.5, 3, 20.5, 21 },
		},
	},
	-- (calls buzz: a phone with a line each side)
	Vibrate = {
		lines = {
			{
				8.6,
				3.5,
				15.4,
				3.5,
				16.5,
				4.6,
				16.5,
				19.4,
				15.4,
				20.5,
				8.6,
				20.5,
				7.5,
				19.4,
				7.5,
				4.6,
				8.6,
				3.5,
			},
			{ 11, 17.4, 13, 17.4 },
			{ 3.8, 9, 3.8, 15 },
			{ 20.2, 9, 20.2, 15 },
		},
	},
	People = {
		lines = {
			{ 2.5, 20, 3.4, 16.4, 6, 14.6, 12, 14.6, 14.6, 16.4, 15.5, 20 },
			{ 16.6, 4.9, 18.6, 8, 16.6, 11.1 },
			{ 18.6, 14.9, 20.7, 16.8, 21.5, 20 },
		},
		circles = { { 9, 8, 3.6 } },
	},
	Arrow = {
		lines = {
			{ 20.5, 3.5, 13.6, 20.5, 10.6, 13.4, 3.5, 10.4, 20.5, 3.5 },
			{ 18.5, 5.5, 12.6, 17 },
			{ 18.5, 5.5, 7, 11.2 },
			{ 18.5, 5.5, 11.6, 12.4 },
		},
	},
	Plus = { lines = { { 12, 5, 12, 19 }, { 5, 12, 19, 12 } } },
	Lock = {
		lines = {
			{ 5.5, 11, 18.5, 11, 18.5, 20.5, 5.5, 20.5, 5.5, 11 },
			{ 8, 11, 8, 7.5, 9.4, 4.6, 12, 3.5, 14.6, 4.6, 16, 7.5, 16, 11 },
		},
	},
	Wallet = {
		lines = {
			{ 4.5, 6.5, 19.5, 6.5, 21, 8, 21, 18, 19.5, 19.5, 4.5, 19.5, 3, 18, 3, 8, 4.5, 6.5 },
			{ 21, 11, 15.6, 11, 14.2, 13, 15.6, 15, 21, 15 },
		},
	},
	-- (filled, so it reads at 12 px on a locked app)
	Padlock = {
		lines = { { 7.8, 11, 7.8, 7.5, 9.2, 4.6, 12, 3.5, 14.8, 4.6, 16.2, 7.5, 16.2, 11 } },
		boxes = { { 4.5, 10, 15, 11.5, 2.6 } },
	},
	Rotate = {
		lines = {
			{
				19.2,
				8.2,
				16.6,
				5.4,
				13,
				4,
				9,
				4.6,
				5.6,
				7.2,
				4,
				11.2,
				4.6,
				15.2,
				7.2,
				18.6,
				11,
				20,
				15,
				19.4,
				18.4,
				16.8,
				19.8,
				13.6,
			},
			{ 19.8, 3, 19.8, 8.6, 14.2, 8.6 },
		},
	},
	Check = { lines = { { 4.5, 12.5, 9.8, 17.8, 19.5, 6.8 } } },
	-- (a menu opens or closes: the game's font has no ▾ or ▴)
	Down = { lines = { { 5, 8.5, 12, 15.5, 19, 8.5 } } },
	Up = { lines = { { 5, 15.5, 12, 8.5, 19, 15.5 } } },
	-- (something new)
	Spark = {
		lines = {
			{ 12, 3, 13.9, 10.1, 21, 12, 13.9, 13.9, 12, 21, 10.1, 13.9, 3, 12, 10.1, 10.1, 12, 3 },
			{ 12, 5, 12, 19 },
			{ 5, 12, 19, 12 },
		},
	},
	Steps = { lines = { { 5, 20, 5, 15 }, { 12, 20, 12, 10 }, { 19, 20, 19, 4 } } },
	Runner = {
		lines = {
			{ 8, 9.5, 12, 7.5, 15, 10.5, 18.5, 11 },
			{ 12, 7.5, 10.5, 14, 14.5, 16.5, 14, 21.5 },
			{ 10.5, 14, 8.5, 18, 4, 18.5 },
		},
		circles = { { 15, 4, 1.8, 1 } },
	},
	-- (Level 15) someone rowing a boat
	Rowing = {
		lines = {
			{ 2, 12.5, 22, 12.5, 18.6, 17, 5.4, 17, 2, 12.5 },
			{ 12, 12, 12.6, 8.2, 8, 9.6 },
			{ 3.4, 21, 6.2, 20, 9.1, 21, 12, 20, 14.9, 21, 17.8, 20, 20.6, 21 },
		},
		circles = { { 13.6, 4.4, 2.2, 1 } },
	},
	Note = {
		lines = { { 9, 18, 9, 5, 19, 3.4, 19, 16 } },
		circles = { { 6.6, 18, 2.4, 1 }, { 16.6, 16, 2.4, 1 } },
	},
} :: { [string]: { lines: { Line }?, circles: { Circle }?, boxes: { Box }? } }

-- One straight stroke with round ends, as a turned frame placed on its middle.
local function stroke(kit: any, parent: any, x1: number, y1: number, x2: number, y2: number, ink: RGB)
	local E = kit.env
	local dx, dy = x2 - x1, y2 - y1
	kit.make("Frame", {
		Name = "Line",
		AnchorPoint = E.Vector2.new(0.5, 0.5),
		BackgroundColor3 = kit.color(ink),
		BorderSizePixel = 0,
		Position = E.UDim2.fromScale((x1 + x2) / 48, (y1 + y2) / 48),
		Rotation = math.deg(math.atan2(dy, dx)),
		Size = E.UDim2.fromScale((math.sqrt(dx * dx + dy * dy) + WEIGHT) / 24, WEIGHT / 24),
		Parent = parent,
	}, { kit.corner(nil) })
end

function Glyphs.draw(kit: any, parent: any, name: string, size: number, ink: RGB): any
	local E = kit.env
	local shape = Glyphs.SHAPES[name]
	assert(shape, `no icon named {name}`)
	local root = kit.make("Frame", {
		Name = "Icon",
		BackgroundTransparency = 1,
		Size = E.UDim2.fromOffset(size, size),
		Parent = parent,
	})
	root:SetAttribute("Glyph", name)
	local lines: { Line }, circles: { Circle } = shape.lines or {}, shape.circles or {}
	local boxes: { Box } = shape.boxes or {}
	for _, b in boxes do
		kit.make("Frame", {
			Name = "Box",
			BackgroundColor3 = kit.color(ink),
			BorderSizePixel = 0,
			AnchorPoint = E.Vector2.new(0.5, 0.5),
			Position = E.UDim2.fromScale((b[1] + b[3] / 2) / 24, (b[2] + b[4] / 2) / 24),
			Size = E.UDim2.fromScale(b[3] / 24, b[4] / 24),
			Parent = root,
		}, { kit.corner(math.max(1, math.floor(b[5] * size / 24 + 0.5))) })
	end
	for _, line in lines do
		for i = 1, #line - 3, 2 do
			stroke(kit, root, line[i], line[i + 1], line[i + 2], line[i + 3], ink)
		end
	end
	for _, c in circles do
		local filled = c[4] == 1
		-- (a stroke is drawn outside the frame's edge)
		local across = if filled then c[3] * 2 else c[3] * 2 - WEIGHT
		local ring = kit.make("Frame", {
			Name = "Circle",
			AnchorPoint = E.Vector2.new(0.5, 0.5),
			BackgroundColor3 = kit.color(ink),
			BackgroundTransparency = if filled then 0 else 1,
			BorderSizePixel = 0,
			Position = E.UDim2.fromScale(c[1] / 24, c[2] / 24),
			Size = E.UDim2.fromScale(across / 24, across / 24),
			Parent = root,
		}, { kit.corner(nil) })
		if not filled then
			kit.make("UIStroke", {
				Color = kit.color(ink),
				Thickness = WEIGHT * size / 24,
				Parent = ring,
			})
		end
	end
	return root
end

return Glyphs
