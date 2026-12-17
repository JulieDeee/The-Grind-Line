--!strict
-- Makes the event fabric swatches for Lakeside Event Rentals' samples wall and the planning studio
-- (2026-12-17, the finishing pass: "recognizable event fabrics: satin, velvet, cotton and linen"):
-- four 256 x 256 grey images, one per fabric, each drawn as a whole swatch (not a tile). A decal's
-- Color3 tints them, so one image serves every colour (ivory, champagne, blush, sage, navy,
-- burgundy, plum, black).
--   fabric_satin   smooth with soft diagonal folds catching a high sheen
--   fabric_velvet  a deep soft pile, crushed in places, darker at the edges where the pile turns
--   fabric_cotton  a fine, even plain weave
--   fabric_linen   a looser weave with slubs (thicker, lighter runs in the threads)
--
--   lune run tools/textures/make-fabrics   -> tools/textures/out/fabric_*.png
--   lune run tools/textures/serve          -> serves them on http://localhost:34999 for upload

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local OUT = "tools/textures/out"
local S = 256

local crcTable: { number } = {}
for i = 0, 255 do
	local c = i
	for _ = 1, 8 do
		c = if bit32.band(c, 1) == 1 then bit32.bxor(0xEDB88320, bit32.rshift(c, 1)) else bit32.rshift(c, 1)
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

-- value(x, y) returns the grey level in 0..1
local function writePng(name: string, value: (number, number) -> number)
	local stride = 1 + S * 3
	local raw = buffer.create(S * stride)
	for y = 0, S - 1 do
		local row = y * stride
		buffer.writeu8(raw, row, 0)
		for x = 0, S - 1 do
			local v = math.clamp(math.floor(value(x, y) * 255 + 0.5), 0, 255)
			local o = row + 1 + x * 3
			buffer.writeu8(raw, o, v)
			buffer.writeu8(raw, o + 1, v)
			buffer.writeu8(raw, o + 2, v)
		end
	end
	local png = "\137PNG\r\n\26\n"
		.. chunk("IHDR", string.pack(">I4I4BBBBB", S, S, 8, 2, 0, 0, 0))
		.. chunk("IDAT", serde.compress("zlib", buffer.tostring(raw)))
		.. chunk("IEND", "")
	fs.writeFile(`{OUT}/{name}.png`, png)
	print(`wrote {OUT}/{name}.png ({#png // 1024} KB)`)
end

local function mul32(a: number, b: number): number
	local hi = bit32.rshift(a, 16)
	local lo = bit32.band(a, 0xFFFF)
	return ((hi * b % 65536) * 65536 + lo * b) % 4294967296
end
local function hash(a: number, b: number): number
	local h = bit32.bxor(mul32(a % 4294967296, 0x9E3779B1), mul32(b % 4294967296, 0x85EBCA77))
	h = mul32(bit32.bxor(h, bit32.rshift(h, 15)), 0x2C1B3C6D)
	h = mul32(bit32.bxor(h, bit32.rshift(h, 12)), 0x297A2D39)
	h = bit32.bxor(h, bit32.rshift(h, 15))
	return h / 4294967296
end
local function smooth(t: number): number
	return t * t * (3 - 2 * t)
end
-- smooth value noise, `cells` across the image, in 0..1
local function noise(x: number, y: number, cells: number, seed: number): number
	local fx, fy = x / S * cells, y / S * cells
	local ix, iy = math.floor(fx), math.floor(fy)
	local tx, ty = smooth(fx - ix), smooth(fy - iy)
	local function at(i: number, j: number): number
		return hash(i + seed * 7919, j + seed * 104729)
	end
	local a = at(ix, iy) + (at(ix + 1, iy) - at(ix, iy)) * tx
	local b = at(ix, iy + 1) + (at(ix + 1, iy + 1) - at(ix, iy + 1)) * tx
	return a + (b - a) * ty
end
-- 0 in the middle of the swatch, 1 at its edge
local function edge(x: number, y: number): number
	local dx = math.abs(x - (S - 1) / 2) / ((S - 1) / 2)
	local dy = math.abs(y - (S - 1) / 2) / ((S - 1) / 2)
	return math.max(dx, dy)
end

-- satin: two soft diagonal folds, the sheen running along their crests
writePng("fabric_satin", function(x, y)
	local u = (x * 0.8 + y * 0.6) / S
	local warp = 0.06 * math.sin(y / S * math.pi * 2 + 0.7) + 0.04 * (noise(x, y, 3, 1) - 0.5)
	local s = math.sin((u + warp) * math.pi * 2 * 1.6 + 0.4)
	local sheen = (0.5 + 0.5 * s) ^ 3
	local v = 0.7 + 0.12 * (0.5 + 0.5 * s) + 0.2 * sheen
	v += 0.008 * (hash(x, y) - 0.5) + 0.006 * math.sin(y * 2.4) -- the fine weave catching the light
	return v * (1 - 0.06 * edge(x, y) ^ 6)
end)

-- velvet: a deep pile, crushed in soft patches; the light falls off where the pile turns at the edge
writePng("fabric_velvet", function(x, y)
	local crush = noise(x, y, 4, 2) * 0.65 + noise(x, y, 9, 3) * 0.35
	local v = 0.6 + 0.26 * crush
	v += 0.1 * (1 - y / S) -- the nap catches more light at the top
	v += 0.05 * (hash(x, y) - 0.5) -- the pile's fine grain
	local e = edge(x, y)
	return v * (1 - 0.32 * smooth(math.clamp((e - 0.72) / 0.28, 0, 1)))
end)

-- cotton: a fine plain weave, every thread over one and under one
writePng("fabric_cotton", function(x, y)
	local P = 4
	local cx, cy = x % P, y % P
	local over = (math.floor(x / P) + math.floor(y / P)) % 2 == 0
	-- across a thread its middle is lit and its sides fall away
	local across = over and cy or cx
	local profile = math.sin((across + 0.5) / P * math.pi)
	local v = 0.74 + 0.16 * profile + (over and 0.03 or -0.01)
	v += 0.04 * (noise(x, y, 12, 4) - 0.5) + 0.02 * (hash(x, y) - 0.5)
	return v * (1 - 0.05 * edge(x, y) ^ 6)
end)

-- linen: a looser weave with uneven threads and slubs
writePng("fabric_linen", function(x, y)
	local P = 6
	local ti, tj = math.floor(x / P), math.floor(y / P)
	local cx, cy = x % P, y % P
	local over = (ti + tj) % 2 == 0
	-- each thread its own thickness and shade; slubs run along it
	local warpT = 0.55 + 0.45 * hash(ti, 11)
	local weftT = 0.55 + 0.45 * hash(tj, 13)
	local slubW = noise(y, ti * 37, 5, 5) -- along a vertical thread
	local slubH = noise(x, tj * 41, 5, 6) -- along a horizontal thread
	local across, thick, slub, shade
	if over then
		across, thick, slub, shade = cy, weftT, slubH, hash(tj, 17)
	else
		across, thick, slub, shade = cx, warpT, slubW, hash(ti, 19)
	end
	local d = math.abs((across + 0.5) / P - 0.5) * 2 -- 0 at the thread's middle, 1 at its side
	local body = math.clamp(1 - (d / (0.6 + 0.4 * thick)) ^ 2, 0, 1)
	local v = 0.62 + 0.22 * body + 0.1 * slub + 0.06 * (shade - 0.5)
	v += 0.03 * (hash(x, y) - 0.5)
	return v * (1 - 0.06 * edge(x, y) ^ 6)
end)
