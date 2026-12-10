--!strict
-- Makes "hose.png": a black rubber hose seen from the side, for the pressure washer's hose (a
-- Beam). A Beam runs an image's height along its length and its width across it, so across the
-- image (x) the hose is round: dark at both edges, a soft shine a third of the way over, and
-- see-through just outside the edge so it has a clean round outline. Down the image (y) it repeats
-- seamlessly (plain rubber). RGBA PNG, 64 x 32.
--
--   lune run tools/textures/make-hose   -> tools/textures/out/hose.png

local fs = require("@lune/fs")
local serde = require("@lune/serde")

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

local W, H = 64, 32
local stride = 1 + W * 4
local raw = buffer.create(H * stride)
for y = 0, H - 1 do
	buffer.writeu8(raw, y * stride, 0)
	for x = 0, W - 1 do
		-- -1 at one edge, 1 at the other
		local v = (x + 0.5) / W * 2 - 1
		local inside = 1 - math.abs(v)
		-- round: the light falls off toward the edges, with a shine off the middle
		local shade = math.sqrt(math.max(0, 1 - v * v))
		local shine = math.exp(-((v + 0.35) / 0.16) ^ 2)
		local alpha = math.clamp(inside / 0.08, 0, 1)
		local light = 16 + 32 * shade + 55 * shine
		local o = y * stride + 1 + x * 4
		buffer.writeu8(raw, o, math.floor(math.clamp(light, 0, 255)))
		buffer.writeu8(raw, o + 1, math.floor(math.clamp(light, 0, 255)))
		buffer.writeu8(raw, o + 2, math.floor(math.clamp(light * 1.05, 0, 255)))
		buffer.writeu8(raw, o + 3, math.floor(alpha * 255 + 0.5))
	end
end
local png = "\137PNG\r\n\26\n"
	.. chunk("IHDR", string.pack(">I4I4BBBBB", W, H, 8, 6, 0, 0, 0))
	.. chunk("IDAT", serde.compress("zlib", buffer.tostring(raw)))
	.. chunk("IEND", "")
fs.writeFile("tools/textures/out/hose.png", png)
print("wrote tools/textures/out/hose.png")
