--!strict
-- Makes "soft-shade.png": a soft dark fade (strong at the top edge, clear at the bottom) used for
-- the gentle shading where walls meet the ground and under porch roofs and eaves, which Roblox's
-- lighting doesn't add by itself. RGBA PNG, 32 x 256.
--
--   lune run tools/textures/make-shade   -> tools/textures/out/soft-shade.png

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local W, H = 32, 256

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

local stride = 1 + W * 4
local raw = buffer.create(H * stride)
for y = 0, H - 1 do
	local t = y / (H - 1)
	local alpha = (1 - t) ^ 2.2
	buffer.writeu8(raw, y * stride, 0)
	for x = 0, W - 1 do
		local o = y * stride + 1 + x * 4
		buffer.writeu8(raw, o, 26)
		buffer.writeu8(raw, o + 1, 22)
		buffer.writeu8(raw, o + 2, 20)
		buffer.writeu8(raw, o + 3, math.floor(alpha * 255 + 0.5))
	end
end
local png = "\137PNG\r\n\26\n"
	.. chunk("IHDR", string.pack(">I4I4BBBBB", W, H, 8, 6, 0, 0, 0))
	.. chunk("IDAT", serde.compress("zlib", buffer.tostring(raw)))
	.. chunk("IEND", "")
fs.writeFile("tools/textures/out/soft-shade.png", png)
print("wrote tools/textures/out/soft-shade.png")
