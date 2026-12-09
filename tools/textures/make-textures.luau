--!strict
-- Makes the stylized house materials for the art benchmark (clean painted lap siding, three-tab
-- shingles, brick with cream mortar) as PNG texture sets: color, normal (OpenGL, +Y up) and
-- roughness. Each texture tiles seamlessly. Colors for siding and shingles are near-white or gray
-- so a part's Color tints them; brick keeps its own colors (use it on a white part).
--
--   lune run tools/textures/make-textures      -> tools/textures/out/*.png
--   lune run tools/textures/serve              -> serves them on http://localhost:34999 for upload
--
-- The textures are drawn from height maps, so the normal maps match the shapes exactly: siding
-- boards tilt back with a shadow step under each board, shingle tabs have slots and a lip, bricks
-- have rounded edges set back from the mortar.

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local OUT = "tools/textures/out"
local S = 1024 -- every texture is S x S (the sky faces are smaller)

-- PNG writing -----------------------------------------------------------------------------------

local crcTable: { number } = {}
for i = 0, 255 do
	local c = i
	for _ = 1, 8 do
		if bit32.band(c, 1) == 1 then
			c = bit32.bxor(0xEDB88320, bit32.rshift(c, 1))
		else
			c = bit32.rshift(c, 1)
		end
	end
	crcTable[i] = c
end

local function crc32(s: string): number
	local c = 0xFFFFFFFF
	for i = 1, #s do
		c = bit32.bxor(crcTable[bit32.band(bit32.bxor(c, string.byte(s, i)), 0xFF)], bit32.rshift(c, 8))
	end
	return bit32.bxor(c, 0xFFFFFFFF)
end

local function chunk(kind: string, data: string): string
	return string.pack(">I4", #data) .. kind .. data .. string.pack(">I4", crc32(kind .. data))
end

-- pixel(x, y) returns r, g, b in 0..1 (sRGB for color maps, linear data for the others).
local function writePng(name: string, pixel: (number, number) -> (number, number, number))
	local stride = 1 + S * 3
	local raw = buffer.create(S * stride)
	for y = 0, S - 1 do
		local row = y * stride
		buffer.writeu8(raw, row, 0)
		for x = 0, S - 1 do
			local r, g, b = pixel(x, y)
			local o = row + 1 + x * 3
			buffer.writeu8(raw, o, math.clamp(math.floor(r * 255 + 0.5), 0, 255))
			buffer.writeu8(raw, o + 1, math.clamp(math.floor(g * 255 + 0.5), 0, 255))
			buffer.writeu8(raw, o + 2, math.clamp(math.floor(b * 255 + 0.5), 0, 255))
		end
	end
	local png = "\137PNG\r\n\26\n"
		.. chunk("IHDR", string.pack(">I4I4BBBBB", S, S, 8, 2, 0, 0, 0))
		.. chunk("IDAT", serde.compress("zlib", buffer.tostring(raw)))
		.. chunk("IEND", "")
	fs.writeFile(`{OUT}/{name}.png`, png)
	print(`wrote {OUT}/{name}.png ({#png // 1024} KB)`)
end

-- Helpers ---------------------------------------------------------------------------------------

-- 32-bit multiply without losing precision in doubles.
local function mul32(a: number, b: number): number
	local hi = bit32.rshift(a, 16)
	local lo = bit32.band(a, 0xFFFF)
	return ((hi * b % 65536) * 65536 + lo * b) % 4294967296
end

-- A well-mixed random number in 0..1 for an integer pair (no visible patterns).
local function hash(a: number, b: number): number
	local h = bit32.bxor(mul32(a % 4294967296, 0x9E3779B1), mul32(b % 4294967296, 0x85EBCA77))
	h = mul32(bit32.bxor(h, bit32.rshift(h, 15)), 0x2C1B3C6D)
	h = mul32(bit32.bxor(h, bit32.rshift(h, 12)), 0x297A2D39)
	h = bit32.bxor(h, bit32.rshift(h, 15))
	return h / 4294967296
end

local function smoothstep(e0: number, e1: number, x: number): number
	local t = math.clamp((x - e0) / (e1 - e0), 0, 1)
	return t * t * (3 - 2 * t)
end

local function wrap(i: number): number
	return i % S
end

-- A material is drawn from per-pixel samples: height (0..1), color (r, g, b), roughness.
type Sample = { h: number, r: number, g: number, b: number, rough: number }

local function render(name: string, strength: number, sample: (number, number) -> Sample)
	local h = buffer.create(S * S * 4)
	local col = buffer.create(S * S * 12)
	local rough = buffer.create(S * S * 4)
	for y = 0, S - 1 do
		for x = 0, S - 1 do
			local s = sample(x, y)
			local i = y * S + x
			buffer.writef32(h, i * 4, s.h)
			buffer.writef32(col, i * 12, s.r)
			buffer.writef32(col, i * 12 + 4, s.g)
			buffer.writef32(col, i * 12 + 8, s.b)
			buffer.writef32(rough, i * 4, s.rough)
		end
	end
	local function H(x: number, y: number): number
		return buffer.readf32(h, (wrap(y) * S + wrap(x)) * 4)
	end
	writePng(`{name}_color`, function(x, y)
		local i = (y * S + x) * 12
		return buffer.readf32(col, i), buffer.readf32(col, i + 4), buffer.readf32(col, i + 8)
	end)
	writePng(`{name}_normal`, function(x, y)
		-- n = (-dh/du, -dh/dv, 1) with v up; image y runs down, so -dh/dv = +dh/dy.
		local nx = -(H(x + 1, y) - H(x - 1, y)) * 0.5 * strength
		local ny = (H(x, y + 1) - H(x, y - 1)) * 0.5 * strength
		local len = math.sqrt(nx * nx + ny * ny + 1)
		return nx / len * 0.5 + 0.5, ny / len * 0.5 + 0.5, 1 / len * 0.5 + 0.5
	end)
	writePng(`{name}_rough`, function(x, y)
		local r = buffer.readf32(rough, (y * S + x) * 4)
		return r, r, r
	end)
end

-- Lap siding: 8 boards per tile, each tilted back with a rounded lip and a shadow step below it.
local BOARD = S // 8
render("siding", 40, function(x, y)
	local board = y // BOARD
	local by = y % BOARD
	local v = by / (BOARD - 1)
	local hgt = 0.1 + 0.9 * v
	-- round over the bottom lip
	local lip = math.max(0, by - (BOARD - 9)) / 8
	hgt -= lip * lip * 0.3
	hgt += (hash(x, y) - 0.5) * 0.004
	-- shade tucked under the board above, faint per-board tone
	local ao = 0.62 + 0.38 * smoothstep(0, 14, by)
	local tone = 0.975 + 0.025 * hash(board, 11)
	local c = 0.97 * ao * tone * (1 + (hash(y, x) - 0.5) * 0.015)
	return { h = hgt, r = c, g = c, b = c, rough = 0.5 + (1 - ao) * 0.6 }
end)

-- Three-tab shingles: 8 rows per tile, 4 tabs per row, slots between tabs, rows staggered.
local ROW = S // 8
local TAB = S // 4
render("shingles", 14, function(x, y)
	local row = y // ROW
	local ry = y % ROW
	local v = ry / (ROW - 1)
	local offset = math.floor(hash(row, 7) * TAB)
	local sx = x + offset
	local tx = sx % TAB
	local tab = (sx // TAB) % 4
	local slot = tx < 6 or tx >= TAB - 2
	local grain = hash(x * 3, y * 5) - 0.5
	local hgt = if slot then 0.05 else 0.25 + 0.7 * v
	local lip = math.max(0, ry - (ROW - 6)) / 5
	if not slot then
		hgt -= lip * lip * 0.2
	end
	hgt += grain * 0.03
	local tone = 0.7 + 0.3 * hash(row * 4 + tab, 3)
	local ao = 0.7 + 0.3 * smoothstep(0, 12, ry)
	local c = if slot then 0.35 else tone * ao * (1 + grain * 0.12)
	return { h = hgt, r = c, g = c, b = c * 1.02, rough = 0.85 }
end)

-- Brick: running bond, 16 courses per tile, cream mortar, rounded brick edges.
local COURSE = S // 16
local BRICK = S // 4
local MORTAR = 10
render("brick", 16, function(x, y)
	local course = y // COURSE
	local ry = y % COURSE
	local offset = (course % 2) * (BRICK // 2)
	local sx = x + offset
	local bx = sx % BRICK
	local brick = (sx // BRICK) % 4
	local noise = hash(x * 7, y * 3) - 0.5
	if ry < MORTAR or bx < MORTAR then
		return { h = 0.1 + noise * 0.05, r = 0.87, g = 0.83, b = 0.76, rough = 0.95 }
	end
	local d = math.min(ry - MORTAR, COURSE - 1 - ry, bx - MORTAR, BRICK - 1 - bx)
	local hgt = 0.35 + 0.65 * smoothstep(0, 9, d) + noise * 0.02
	local k = hash(course * 4 + brick, 5)
	local shade = 0.86 + 0.26 * k
	local brown = hash(course * 4 + brick, 9) * 0.08
	return {
		h = hgt,
		r = 0.72 * shade * (1 + noise * 0.08),
		g = (0.34 + brown) * shade * (1 + noise * 0.08),
		b = (0.24 + brown * 0.5) * shade * (1 + noise * 0.08),
		rough = 0.8,
	}
end)

-- Sky: a clean stylized gradient, deep blue overhead to pale blue at the horizon (the clouds come
-- from Terrain Clouds). Six cube faces; each pixel's color depends only on how high it looks, so
-- the faces meet without seams.
S = 512
local ZENITH = { 0.24, 0.53, 0.88 }
local HORIZON = { 0.70, 0.84, 0.96 }
local BELOW = { 0.80, 0.88, 0.95 }
local function skyColor(elevation: number, x: number, y: number): (number, number, number)
	local dither = (hash(x, y) - 0.5) / 255
	if elevation < 0 then
		return BELOW[1] + dither, BELOW[2] + dither, BELOW[3] + dither
	end
	local t = math.clamp(elevation / (math.pi / 2), 0, 1) ^ 0.55
	return HORIZON[1] + (ZENITH[1] - HORIZON[1]) * t + dither,
		HORIZON[2] + (ZENITH[2] - HORIZON[2]) * t + dither,
		HORIZON[3] + (ZENITH[3] - HORIZON[3]) * t + dither
end
local function uv(p: number): number
	return (p + 0.5) / S * 2 - 1
end
writePng("sky_side", function(x, y)
	local u, v = uv(x), uv(y)
	return skyColor(math.atan2(-v, math.sqrt(u * u + 1)), x, y)
end)
writePng("sky_up", function(x, y)
	local u, v = uv(x), uv(y)
	return skyColor(math.atan2(1, math.sqrt(u * u + v * v)), x, y)
end)
writePng("sky_down", function(x, y)
	return skyColor(-1, x, y)
end)

-- Lawn: bright manicured grass with soft patches, fine blade strokes and faint mowing stripes.
-- Full color (use it on a white part).
S = 1024
local function periodicNoise(x: number, y: number, cells: number, seed: number): number
	local fx, fy = x / S * cells, y / S * cells
	local x0, y0 = math.floor(fx), math.floor(fy)
	local tx, ty = smoothstep(0, 1, fx - x0), smoothstep(0, 1, fy - y0)
	local function v(i: number, j: number): number
		return hash((i % cells) + seed * 1000, (j % cells) + seed * 7919)
	end
	local a = v(x0, y0) + (v(x0 + 1, y0) - v(x0, y0)) * tx
	local b = v(x0, y0 + 1) + (v(x0 + 1, y0 + 1) - v(x0, y0 + 1)) * tx
	return a + (b - a) * ty
end
render("lawn", 6, function(x, y)
	local patches = periodicNoise(x, y, 6, 1) * 0.6 + periodicNoise(x, y, 17, 2) * 0.4
	-- blade strokes: short vertical dashes, each a little lighter or darker
	local col = x // 3
	local offset = math.floor(hash(col, 41) * 24)
	local seg = (y + offset) // 24
	local blade = hash(col, seg) - 0.5
	local along = ((y + offset) % 24) / 23
	local stripe = if (x // (S // 2)) % 2 == 0 then 1.03 else 0.97
	local k = (0.86 + patches * 0.22 + blade * 0.16) * stripe
	return {
		h = 0.5 + blade * 0.5 * (1 - along),
		r = 0.44 * k,
		g = 0.72 * k,
		b = 0.22 * k,
		rough = 0.9,
	}
end)

-- Concrete: clean light broom-finished concrete with soft mottling and tiny pores. Near-white so
-- a part's Color sets the shade.
render("concrete", 3, function(x, y)
	local mottle = periodicNoise(x, y, 5, 3) * 0.5 + periodicNoise(x, y, 23, 4) * 0.5
	local grain = hash(x, y) - 0.5
	local broom = (hash(x // 2, 77) - 0.5) * 0.5 -- faint lines from the broom finish
	local pore = if hash(x * 13, y * 17) > 0.9985 then -0.25 else 0
	local k = 0.93 + mottle * 0.07 + grain * 0.03 + broom * 0.02 + pore
	return { h = 0.5 + grain * 0.3 + broom * 0.3 + pore, r = k, g = k * 0.995, b = k * 0.98, rough = 0.85 }
end)
