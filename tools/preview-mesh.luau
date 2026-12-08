-- Renders an OBJ from assets/trees to an image, to check a mesh without Studio.
--
--   lune run tools/preview-mesh Maple            -- side view
--   lune run tools/preview-mesh Maple 35         -- camera yaw in degrees
--
-- Writes build/mesh-<Name>.bmp (open in any image viewer). Colors approximate the in-game ones.

local fs = require("@lune/fs")
local process = require("@lune/process")

local name = process.args[1] or "Maple"
local yaw = math.rad(tonumber(process.args[2]) or 30)
local pitch = math.rad(8)
local SCALE = 20 -- pixels per stud

local COLORS = {
	Bark = { 92, 74, 60 },
	BarkMarks = { 40, 38, 36 },
	LeavesSun = { 104, 136, 62 },
	LeavesShade = { 62, 94, 44 },
}
if name == "Birch" then
	COLORS.Bark = { 226, 222, 212 }
	COLORS.LeavesSun = { 128, 156, 70 }
	COLORS.LeavesShade = { 84, 116, 52 }
elseif name == "Pine" then
	COLORS.Bark = { 86, 64, 50 }
	COLORS.LeavesSun = { 58, 92, 58 }
	COLORS.LeavesShade = { 36, 64, 42 }
end

local pos, nrm = {}, {}
local tris = {}
local group = "Bark"
for line in string.gmatch(fs.readFile(`assets/trees/{name}.obj`), "[^\n]+") do
	local kind, rest = string.match(line, "^(%S+)%s+(.*)$")
	if kind == "v" or kind == "vn" then
		local x, y, z = string.match(rest, "(%S+)%s+(%S+)%s+(%S+)")
		table.insert(if kind == "v" then pos else nrm, { tonumber(x), tonumber(y), tonumber(z) })
	elseif kind == "o" then
		group = rest
	elseif kind == "f" then
		local idx = {}
		for i in string.gmatch(rest, "(%d+)/%d+/%d+") do
			table.insert(idx, tonumber(i))
		end
		table.insert(tris, { idx[1], idx[2], idx[3], group })
	end
end

-- Orthographic camera at +Z looking toward -Z after the yaw/pitch rotation. Light from upper left.
local cosY, sinY, cosP, sinP = math.cos(yaw), math.sin(yaw), math.cos(pitch), math.sin(pitch)
local function view(p)
	local x = p[1] * cosY - p[3] * sinY
	local z = p[1] * sinY + p[3] * cosY
	local y = p[2] * cosP - z * sinP
	z = p[2] * sinP + z * cosP
	return x, y, z
end
local light = { -0.45, 0.75, 0.48 }
local ll = math.sqrt(light[1] ^ 2 + light[2] ^ 2 + light[3] ^ 2)
light = { light[1] / ll, light[2] / ll, light[3] / ll }

local items = {}
local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
for _, t in tris do
	local ax, ay, az = view(pos[t[1]])
	local bx, by, bz = view(pos[t[2]])
	local cx, cy, cz = view(pos[t[3]])
	-- Counter-clockwise on screen faces the viewer; skip back faces.
	if (bx - ax) * (cy - ay) - (by - ay) * (cx - ax) > 0 then
		local n1, n2, n3 = nrm[t[1]], nrm[t[2]], nrm[t[3]]
		local n = { n1[1] + n2[1] + n3[1], n1[2] + n2[2] + n3[2], n1[3] + n2[3] + n3[3] }
		local nl = math.sqrt(n[1] ^ 2 + n[2] ^ 2 + n[3] ^ 2)
		local lit = math.max(0, (n[1] * light[1] + n[2] * light[2] + n[3] * light[3]) / nl)
		local k = 0.5 + 0.6 * lit
		local col = COLORS[t[4]] or { 128, 128, 128 }
		table.insert(items, {
			depth = (az + bz + cz) / 3,
			pts = { ax, ay, bx, by, cx, cy },
			rgb = { math.min(255, col[1] * k), math.min(255, col[2] * k), math.min(255, col[3] * k) },
		})
		minX, maxX = math.min(minX, ax, bx, cx), math.max(maxX, ax, bx, cx)
		minY, maxY = math.min(minY, ay, by, cy), math.max(maxY, ay, by, cy)
	end
end
-- Painter's algorithm: far first.
table.sort(items, function(p, q)
	return p.depth < q.depth
end)

local pad = 1.5
local W = math.ceil((maxX - minX + pad * 2) * SCALE)
local H = math.ceil((maxY - minY + pad * 2) * SCALE)
local px = table.create(W * H * 3, 0)
for i = 0, W * H - 1 do
	px[i * 3 + 1], px[i * 3 + 2], px[i * 3 + 3] = 206, 222, 236
end

local function fillTri(x1, y1, x2, y2, x3, y3, rgb)
	local x0 = math.max(0, math.floor(math.min(x1, x2, x3)))
	local xN = math.min(W - 1, math.ceil(math.max(x1, x2, x3)))
	local y0 = math.max(0, math.floor(math.min(y1, y2, y3)))
	local yN = math.min(H - 1, math.ceil(math.max(y1, y2, y3)))
	local area = (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1)
	if math.abs(area) < 1e-9 then
		return
	end
	for y = y0, yN do
		local sy = y + 0.5
		for x = x0, xN do
			local sx = x + 0.5
			local w1 = ((x2 - sx) * (y3 - sy) - (y2 - sy) * (x3 - sx)) / area
			local w2 = ((x3 - sx) * (y1 - sy) - (y3 - sy) * (x1 - sx)) / area
			if w1 >= 0 and w2 >= 0 and w1 + w2 <= 1 then
				local i = (y * W + x) * 3
				px[i + 1], px[i + 2], px[i + 3] = rgb[1], rgb[2], rgb[3]
			end
		end
	end
end

for _, it in items do
	local p = it.pts
	-- Screen Y grows downward
	fillTri(
		(p[1] - minX + pad) * SCALE,
		(maxY - p[2] + pad) * SCALE,
		(p[3] - minX + pad) * SCALE,
		(maxY - p[4] + pad) * SCALE,
		(p[5] - minX + pad) * SCALE,
		(maxY - p[6] + pad) * SCALE,
		it.rgb
	)
end

-- 24-bit BMP: rows bottom-up, BGR, each row padded to 4 bytes.
local rowSize = math.ceil(W * 3 / 4) * 4
local size = 54 + rowSize * H
local b = buffer.create(size)
buffer.writestring(b, 0, "BM")
buffer.writeu32(b, 2, size)
buffer.writeu32(b, 10, 54)
buffer.writeu32(b, 14, 40)
buffer.writei32(b, 18, W)
buffer.writei32(b, 22, H)
buffer.writeu16(b, 26, 1)
buffer.writeu16(b, 28, 24)
buffer.writeu32(b, 34, rowSize * H)
for y = 0, H - 1 do
	local row = 54 + (H - 1 - y) * rowSize
	for x = 0, W - 1 do
		local i = (y * W + x) * 3
		buffer.writeu8(b, row + x * 3, math.floor(px[i + 3]))
		buffer.writeu8(b, row + x * 3 + 1, math.floor(px[i + 2]))
		buffer.writeu8(b, row + x * 3 + 2, math.floor(px[i + 1]))
	end
end
if not fs.isDir("build") then
	fs.writeDir("build")
end
fs.writeFile(`build/mesh-{name}.bmp`, b)
print(`wrote build/mesh-{name}.bmp ({W}x{H}, {#items} visible triangles)`)
