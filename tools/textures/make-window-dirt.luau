--!strict
-- Makes the window cleaning pictures (see-through PNGs, drawn on the glass by WorkController):
--   window_grime: dusty, rain-streaked dirt, a soft patch with ragged edges
--   window_soap: the soapy film the strip washer leaves, swiped side to side, with bubbles
-- Each patch fades out toward its edges, so neighboring patches on a pane blend into one dirty
-- (or soapy) pane, and cleaning a patch leaves a clean stroke.
--
--   lune run tools/textures/make-window-dirt   -> tools/textures/out/window_*.png
--   lune run tools/textures/serve              -> serves them on http://localhost:34999 for upload

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local OUT = "tools/textures/out"
local S = 256

-- PNG writing (RGBA) ----------------------------------------------------------------------------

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

-- pixel(x, y) returns r, g, b, a in 0..1.
local function writePng(name: string, pixel: (number, number) -> (number, number, number, number))
	local stride = 1 + S * 4
	local raw = buffer.create(S * stride)
	for y = 0, S - 1 do
		local row = y * stride
		buffer.writeu8(raw, row, 0)
		for x = 0, S - 1 do
			local r, g, b, a = pixel(x, y)
			local o = row + 1 + x * 4
			buffer.writeu8(raw, o, math.clamp(math.floor(r * 255 + 0.5), 0, 255))
			buffer.writeu8(raw, o + 1, math.clamp(math.floor(g * 255 + 0.5), 0, 255))
			buffer.writeu8(raw, o + 2, math.clamp(math.floor(b * 255 + 0.5), 0, 255))
			buffer.writeu8(raw, o + 3, math.clamp(math.floor(a * 255 + 0.5), 0, 255))
		end
	end
	local png = "\137PNG\r\n\26\n"
		.. chunk("IHDR", string.pack(">I4I4BBBBB", S, S, 8, 6, 0, 0, 0))
		.. chunk("IDAT", serde.compress("zlib", buffer.tostring(raw)))
		.. chunk("IEND", "")
	fs.writeFile(`{OUT}/{name}.png`, png)
	print(`wrote {OUT}/{name}.png ({#png // 1024} KB)`)
end

-- Noise -----------------------------------------------------------------------------------------

local function mul32(a: number, b: number): number
	local hi = bit32.rshift(a, 16)
	local lo = bit32.band(a, 0xFFFF)
	return ((hi * b % 65536) * 65536 + lo * b) % 4294967296
end

local function hash(a: number, b: number, seed: number): number
	local h = bit32.bxor(mul32((a + seed * 7919) % 4294967296, 0x9E3779B1), mul32(b % 4294967296, 0x85EBCA77))
	h = mul32(bit32.bxor(h, bit32.rshift(h, 15)), 0x2C1B3C6D)
	h = mul32(bit32.bxor(h, bit32.rshift(h, 12)), 0x297A2D39)
	h = bit32.bxor(h, bit32.rshift(h, 15))
	return h / 4294967296
end

local function smooth(t: number): number
	return t * t * (3 - 2 * t)
end

local function smoothstep(e0: number, e1: number, x: number): number
	return smooth(math.clamp((x - e0) / (e1 - e0), 0, 1))
end

-- Smooth value noise in 0..1 at (x, y), with lattice cells `cell` pixels wide.
local function value(x: number, y: number, cell: number, seed: number): number
	local fx, fy = x / cell, y / cell
	local ix, iy = math.floor(fx), math.floor(fy)
	local tx, ty = smooth(fx - ix), smooth(fy - iy)
	local a = hash(ix, iy, seed)
	local b = hash(ix + 1, iy, seed)
	local c = hash(ix, iy + 1, seed)
	local d = hash(ix + 1, iy + 1, seed)
	return (a + (b - a) * tx) + ((c + (d - c) * tx) - (a + (b - a) * tx)) * ty
end

local function fbm(x: number, y: number, cell: number, seed: number): number
	local total, amp, norm = 0, 1, 0
	for octave = 0, 4 do
		total += value(x, y, cell / 2 ^ octave, seed + octave) * amp
		norm += amp
		amp *= 0.5
	end
	return total / norm
end

-- How far into the patch (1 in the middle, 0 at and past its ragged edge).
local function patch(x: number, y: number, seed: number): number
	local dx, dy = (x - S / 2) / (S / 2), (y - S / 2) / (S / 2)
	local d = math.sqrt(dx * dx + dy * dy)
	local ragged = (fbm(x, y, 48, seed) - 0.5) * 0.45
	return 1 - smoothstep(0.4, 1.0, d + ragged)
end

-- Grime: a gray-brown haze, thicker in blotches, with rain streaks running down and specks.
writePng("window_grime", function(x, y)
	local inside = patch(x, y, 11)
	local haze = 0.5 + 0.2 * (fbm(x, y, 40, 3) - 0.5)
	local blotch = smoothstep(0.6, 0.85, fbm(x, y, 70, 5)) * 0.14
	-- Streaks: thin columns that run down from dirty blotches, wobbling a little.
	local wobble = (value(y, 0, 30, 9) - 0.5) * 6
	local column = value(x + wobble, 0, 5, 13)
	local streak = smoothstep(0.8, 0.95, column) * smoothstep(0.35, 0.75, value(x, y, 45, 17)) * 0.25
	local speck = if hash(x, y, 23) > 0.9993 then 0.3 else 0
	local alpha = math.clamp(haze + blotch + streak + speck, 0, 0.8) * inside
	local shade = 0.9 + 0.2 * fbm(x, y, 20, 29)
	return 0.44 * shade, 0.41 * shade, 0.35 * shade, alpha
end)

-- Soap: a milky film swiped side to side, wetter in bands, with bubbles caught in it.
writePng("window_soap", function(x, y)
	local inside = patch(x, y, 31)
	local band = value(x * 0.15, y, 14, 37) -- stretched sideways: wiped across
	local film = 0.3 + 0.25 * band + 0.15 * (fbm(x, y, 30, 41) - 0.5)
	-- Bubbles: small rings and dots on a jittered grid.
	local bubble = 0
	local cell = 14
	local cx, cy = math.floor(x / cell), math.floor(y / cell)
	for oy = -1, 1 do
		for ox = -1, 1 do
			local gx, gy = cx + ox, cy + oy
			if hash(gx, gy, 43) > 0.6 then
				local px = (gx + hash(gx, gy, 47)) * cell
				local py = (gy + hash(gx, gy, 53)) * cell
				local r = 1.5 + hash(gx, gy, 59) * 4
				local d = math.sqrt((x - px) ^ 2 + (y - py) ^ 2)
				local ring = 1 - smoothstep(0.6, 1.2, math.abs(d - r))
				bubble = math.max(bubble, ring * 0.35, if d < r * 0.5 then 0.15 else 0)
			end
		end
	end
	local alpha = math.clamp(film + bubble, 0, 0.75) * inside
	return 0.97, 0.98, 1, alpha
end)
