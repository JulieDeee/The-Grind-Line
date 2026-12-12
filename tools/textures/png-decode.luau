-- Minimal PNG decode (8-bit RGB/RGBA, no interlace) to an RGBA buffer, rows 0..maxRows-1.
local serde = require("@lune/serde")
local M = {}
function M.decode(data: string, at: number, maxRows: number?)
	local pos = at + 8
	local w, h, depth, ctype, interlace
	local idat = {}
	while pos < #data do
		local len = string.unpack(">I4", data, pos)
		local kind = data:sub(pos + 4, pos + 7)
		if kind == "IHDR" then
			w, h, depth, ctype = string.unpack(">I4I4BB", data, pos + 8)
			interlace = string.byte(data, pos + 8 + 12)
		elseif kind == "IDAT" then
			table.insert(idat, data:sub(pos + 8, pos + 7 + len))
		elseif kind == "IEND" then
			break
		end
		pos += 12 + len
	end
	if depth ~= 8 or (ctype ~= 2 and ctype ~= 6) or interlace ~= 0 then
		return nil, `unsupported depth {depth} type {ctype} interlace {interlace}`
	end
	local raw = buffer.fromstring(serde.decompress("zlib", table.concat(idat)))
	local bpp = if ctype == 6 then 4 else 3
	local stride = w * bpp
	local rows = math.min(h, maxRows or h)
	local out = buffer.create(w * rows * 4)
	local prev = buffer.create(stride)
	local cur = buffer.create(stride)
	for y = 0, rows - 1 do
		local base = y * (stride + 1)
		local f = buffer.readu8(raw, base)
		for i = 0, stride - 1 do
			local x = buffer.readu8(raw, base + 1 + i)
			local a = if i >= bpp then buffer.readu8(cur, i - bpp) else 0
			local b = buffer.readu8(prev, i)
			local c = if i >= bpp then buffer.readu8(prev, i - bpp) else 0
			local v
			if f == 0 then
				v = x
			elseif f == 1 then
				v = x + a
			elseif f == 2 then
				v = x + b
			elseif f == 3 then
				v = x + (a + b) // 2
			else
				local p = a + b - c
				local pa, pb, pc = math.abs(p - a), math.abs(p - b), math.abs(p - c)
				local pr = if pa <= pb and pa <= pc then a elseif pb <= pc then b else c
				v = x + pr
			end
			buffer.writeu8(cur, i, v % 256)
		end
		for x = 0, w - 1 do
			local o = (y * w + x) * 4
			buffer.writeu8(out, o, buffer.readu8(cur, x * bpp))
			buffer.writeu8(out, o + 1, buffer.readu8(cur, x * bpp + 1))
			buffer.writeu8(out, o + 2, buffer.readu8(cur, x * bpp + 2))
			buffer.writeu8(out, o + 3, if bpp == 4 then buffer.readu8(cur, x * bpp + 3) else 255)
		end
		prev, cur = cur, prev
	end
	return { w = w, h = h, rows = rows, rgba = out }
end
return M
