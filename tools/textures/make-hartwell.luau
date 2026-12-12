-- Hartwell colorways (Phase 5.4): recolors each tool's own texture into the Standard (gray and
-- black) and Pro (orange and black) looks, at 512 x 512 for phones. Painted areas take the tier
-- color at their own brightness; black, rubber, metal and shading keep their look.
--
-- The source textures are the tools' original PNGs, taken from Studio's download cache
-- (%LOCALAPPDATA%/Roblox/rbx-storage; each file starts with a short header, then the PNG).
-- List them in a text file, one per line: `<Name> <path> <byte offset of the PNG>`, then run
--   lune run tools/textures/make-hartwell <list file> [Name]
-- The PNGs land in tools/textures/out/hw_<Name><Std|Pro>.png; upload them and put the ids in
-- src/shared/Config/Hartwell.luau.
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
local png = require("./png-decode")
local OUT = "tools/textures/out/"

local crcTable = {}
for i = 0, 255 do
	local c = i
	for _ = 1, 8 do
		c = if bit32.band(c, 1) == 1 then bit32.bxor(0xEDB88320, bit32.rshift(c, 1)) else bit32.rshift(c, 1)
	end
	crcTable[i] = c
end
local function crc32(s)
	local c = 0xFFFFFFFF
	for i = 1, #s do
		c = bit32.bxor(crcTable[bit32.band(bit32.bxor(c, string.byte(s, i)), 0xFF)], bit32.rshift(c, 8))
	end
	return bit32.bxor(c, 0xFFFFFFFF)
end
local function chunk(kind, data)
	return string.pack(">I4", #data) .. kind .. data .. string.pack(">I4", crc32(kind .. data))
end
local function encode(rgb, w, h)
	local stride = 1 + w * 3
	local raw = buffer.create(h * stride)
	for y = 0, h - 1 do
		buffer.writeu8(raw, y * stride, 0)
		buffer.copy(raw, y * stride + 1, rgb, y * w * 3, w * 3)
	end
	return "\137PNG\r\n\26\n"
		.. chunk("IHDR", string.pack(">I4I4BBBBB", w, h, 8, 2, 0, 0, 0))
		.. chunk("IDAT", serde.compress("zlib", buffer.tostring(raw)))
		.. chunk("IEND", "")
end

local hue -- defined below

local function smooth(a, b, x)
	local t = math.clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end

-- Painted (colored) areas take the tier color at their own brightness; black, rubber, metal and
-- shading keep their look. `keep` (a hue range, degrees) leaves a color alone (wood, say).
local SAT = { Sponge = { 0.05, 0.14 } }
local LIGHT = { Squeegee = true, Washer = true } -- light plastic handles take the color too
local function recolor(r, g, b, tier, keep, sat, light)
	local mx, mn = math.max(r, g, b), math.min(r, g, b)
	local v = mx / 255
	local s = if mx > 0 then (mx - mn) / mx else 0
	local w = smooth(sat and sat[1] or 0.18, sat and sat[2] or 0.4, s) * smooth(0.08, 0.2, v)
	if light then
		w = math.max(w, smooth(0.5, 0.65, v) * (1 - smooth(0.2, 0.3, s)))
	end
	if w <= 0 then
		return r, g, b
	end
	if keep then
		local h = hue(r, g, b)
		if h >= keep[1] and h <= keep[2] then
			return r, g, b
		end
	end
	local nr, ng, nb
	if tier == "Pro" then
		local k = math.min(1.15, v / 0.78)
		nr, ng, nb = math.min(255, 240 * k), math.min(255, 118 * k), 22 * k
	else
		local k = math.min(1.25, v / 0.85)
		nr, ng, nb = 128 * k, 132 * k, 138 * k
	end
	return r + (nr - r) * w, g + (ng - g) * w, b + (nb - b) * w
end
hue = function(r, g, b)
	local mx, mn = math.max(r, g, b), math.min(r, g, b)
	if mx == mn then
		return 0
	end
	local d = mx - mn
	local h
	if mx == r then
		h = ((g - b) / d) % 6
	elseif mx == g then
		h = (b - r) / d + 2
	else
		h = (r - g) / d + 4
	end
	return h * 60
end

local KEEP = {} -- per tool hue ranges to leave alone
local list, only = process.args[1], process.args[2]
assert(list, "usage: lune run tools/textures/make-hartwell <list file> [Name]")
fs.writeDir(OUT)
for line in fs.readFile(list):gmatch("[^\n]+") do
	local name, path, at = line:match("^(%S+) (.-) (%d+)$")
	if only and only ~= name then
		continue
	end
	local img = png.decode(fs.readFile(path), tonumber(at))
	local W, H = img.w // 2, img.h // 2
	for _, tier in { "Std", "Pro" } do
		local rgb = buffer.create(W * H * 3)
		for y = 0, H - 1 do
			for x = 0, W - 1 do
				local sr, sg, sb = 0, 0, 0
				for dy = 0, 1 do
					for dx = 0, 1 do
						local o = ((y * 2 + dy) * img.w + x * 2 + dx) * 4
						local r, g, b = recolor(
							buffer.readu8(img.rgba, o),
							buffer.readu8(img.rgba, o + 1),
							buffer.readu8(img.rgba, o + 2),
							tier,
							KEEP[name],
							SAT[name],
							LIGHT[name]
						)
						sr += r
						sg += g
						sb += b
					end
				end
				local o = (y * W + x) * 3
				buffer.writeu8(rgb, o, math.clamp(math.floor(sr / 4 + 0.5), 0, 255))
				buffer.writeu8(rgb, o + 1, math.clamp(math.floor(sg / 4 + 0.5), 0, 255))
				buffer.writeu8(rgb, o + 2, math.clamp(math.floor(sb / 4 + 0.5), 0, 255))
			end
		end
		fs.writeFile(OUT .. "hw_" .. name .. tier .. ".png", encode(rgb, W, H))
	end
	print("done", name)
end
