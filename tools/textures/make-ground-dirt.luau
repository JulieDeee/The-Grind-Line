--!strict
-- Makes the ground dirt pictures (see-through PNGs, laid flat by WorkController):
--   floor_dust: dust, crumbs and grit on a floor (house cleaning: vacuumed up)
--   surface_dust: a fine grey dust film on furniture tops (house cleaning: wiped off)
--   drive_grime: driveway and sidewalk grime: dark mottled dirt, oil blotches and specks of moss
--     (pressure washing: washed off)
-- Each patch fades out toward a ragged edge, so neighbouring patches blend into one dirty floor
-- (no tiles), and cleaning a patch leaves a clean stroke.
--
--   lune run tools/textures/make-ground-dirt   -> tools/textures/out/*.png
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
	local ragged = (fbm(x, y, 48, seed) - 0.5) * 0.5
	return 1 - smoothstep(0.35, 1.0, d + ragged)
end

-- Specks on a jittered grid: 1 on a speck, 0 elsewhere.
local function specks(x: number, y: number, cell: number, chance: number, size: number, seed: number): number
	local cx, cy = math.floor(x / cell), math.floor(y / cell)
	local best = 0
	for oy = -1, 1 do
		for ox = -1, 1 do
			local gx, gy = cx + ox, cy + oy
			if hash(gx, gy, seed) < chance then
				local px = (gx + hash(gx, gy, seed + 1)) * cell
				local py = (gy + hash(gx, gy, seed + 2)) * cell
				local r = size * (0.5 + hash(gx, gy, seed + 3))
				local d = math.sqrt((x - px) ^ 2 + (y - py) ^ 2)
				best = math.max(best, 1 - smoothstep(r * 0.6, r, d))
			end
		end
	end
	return best
end

-- Floor dust: a soft grey-brown haze, crumbs and bits of grit.
writePng("floor_dust", function(x, y)
	local inside = patch(x, y, 61)
	local haze = 0.64 + 0.3 * (fbm(x, y, 36, 63) - 0.5)
	local crumbs = specks(x, y, 10, 0.45, 2.4, 67)
	local grit = specks(x, y, 5, 0.35, 1.0, 71)
	local alpha = math.clamp(haze + crumbs * 0.6 + grit * 0.5, 0, 0.92) * inside
	local shade = 0.85 + 0.3 * fbm(x, y, 18, 73)
	local r, g, b = 0.3, 0.28, 0.25
	if crumbs > 0.3 then
		r, g, b = 0.55, 0.4, 0.24 -- crumbs are a little warmer
	end
	return r * shade, g * shade, b * shade, alpha
end)

-- Surface dust: a fine, even grey film with a few fluffs.
writePng("surface_dust", function(x, y)
	local inside = patch(x, y, 81)
	local film = 0.58 + 0.2 * (fbm(x, y, 30, 83) - 0.5)
	local fluff = specks(x, y, 18, 0.2, 2.6, 87)
	local alpha = math.clamp(film + fluff * 0.3, 0, 0.85) * inside
	local shade = 0.9 + 0.15 * fbm(x, y, 14, 89)
	return 0.8 * shade, 0.79 * shade, 0.76 * shade, alpha
end)

-- Driveway grime: dark mottled dirt, darker oily blotches, a few green-black specks of moss.
writePng("drive_grime", function(x, y)
	local inside = patch(x, y, 101)
	local dirt = 0.45 + 0.3 * (fbm(x, y, 34, 103) - 0.5)
	local blotch = smoothstep(0.58, 0.8, fbm(x, y, 60, 107))
	local moss = specks(x, y, 9, 0.18, 1.6, 109)
	local alpha = math.clamp(dirt + blotch * 0.3 + moss * 0.3, 0, 0.9) * inside
	local shade = 0.85 + 0.3 * fbm(x, y, 16, 113)
	local r, g, b = 0.27, 0.24, 0.2
	r, g, b = r * (1 - blotch * 0.45), g * (1 - blotch * 0.45), b * (1 - blotch * 0.4)
	if moss > 0.4 then
		r, g, b = 0.17, 0.22, 0.12
	end
	return r * shade, g * shade, b * shade, alpha
end)
