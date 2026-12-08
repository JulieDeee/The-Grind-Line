-- Renders a flat front view (elevation) of part of the map, to check facades and trim without Studio.
--
--   lune run tools/preview-elevation <Section> <ModelName> <view> [zMin zMax]
--     view = "fromNorth": standing at -Z looking +Z (house fronts face this way)
--            "fromSouth": standing at +Z looking -Z (the apartment front faces this way)
--     zMin/zMax optionally keep only parts in that Z range (e.g. one wall of a room)
--
-- Example: lune run tools/preview-elevation Houses OakLn16 fromNorth
-- Writes build/elevation-<ModelName>-<view>.svg

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local sectionName, modelName, view = process.args[1], process.args[2], process.args[3] or "fromNorth"
local zMin, zMax = tonumber(process.args[4]), tonumber(process.args[5])
assert(
	sectionName and modelName,
	"usage: lune run tools/preview-elevation <Section> <ModelName> <fromNorth|fromSouth> [zMin zMax]"
)

local root = roblox.deserializeModel(fs.readFile(`map/{sectionName}.rbxmx`))[1]
local target = if root.Name == modelName then root else root:FindFirstChild(modelName, true)
assert(target, `model {modelName} not found in {sectionName}`)

local SCALE = 12
local items = {}
local minX, maxX, minY, maxY = math.huge, -math.huge, math.huge, -math.huge
local function consider(p)
	if not p:IsA("BasePart") or p.Transparency >= 0.95 then
		return
	end
	local cf, s = p.CFrame, p.Size
	local xs, ys, zs = {}, {}, {}
	for _, sx in { -1, 1 } do
		for _, sy in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local w = cf:PointToWorldSpace(roblox.Vector3.new(sx * s.X / 2, sy * s.Y / 2, sz * s.Z / 2))
				table.insert(xs, w.X)
				table.insert(ys, w.Y)
				table.insert(zs, w.Z)
			end
		end
	end
	local x0, x1 = math.min(table.unpack(xs)), math.max(table.unpack(xs))
	local y0, y1 = math.min(table.unpack(ys)), math.max(table.unpack(ys))
	local z0, z1 = math.min(table.unpack(zs)), math.max(table.unpack(zs))
	if zMin and (z1 < zMin or z0 > zMax) then
		return
	end
	-- fromNorth: viewer at -Z looking +Z (nearer = smaller Z; X is mirrored). fromSouth: viewer at +Z looking -Z.
	local depth = if view == "fromNorth" then z0 else -z1
	if view == "fromNorth" then
		x0, x1 = -x1, -x0
	end
	table.insert(
		items,
		{ x0 = x0, x1 = x1, y0 = y0, y1 = y1, depth = depth, color = p.Color, glass = p.Transparency > 0.1 }
	)
	minX, maxX = math.min(minX, x0), math.max(maxX, x1)
	minY, maxY = math.min(minY, y0), math.max(maxY, y1)
end
if target:IsA("BasePart") then
	consider(target)
end
for _, d in target:GetDescendants() do
	consider(d)
end

-- Far first, near last.
table.sort(items, function(a, b)
	return a.depth > b.depth
end)

local pad = 2
local w = (maxX - minX + pad * 2) * SCALE
local h = (maxY - minY + pad * 2) * SCALE
local out = {
	string.format(
		'<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">',
		w,
		h,
		w,
		h
	),
	string.format('<rect width="%d" height="%d" fill="rgb(205,232,248)"/>', w, h),
}
for _, it in items do
	local c = it.color
	table.insert(
		out,
		string.format(
			'<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="rgb(%d,%d,%d)" fill-opacity="%s" stroke="rgba(0,0,0,0.15)" stroke-width="0.5"/>',
			(it.x0 - minX + pad) * SCALE,
			(maxY - it.y1 + pad) * SCALE,
			(it.x1 - it.x0) * SCALE,
			(it.y1 - it.y0) * SCALE,
			c.R * 255,
			c.G * 255,
			c.B * 255,
			if it.glass then "0.75" else "1"
		)
	)
end
table.insert(out, "</svg>")
if not fs.isDir("build") then
	fs.writeDir("build")
end
local path = `build/elevation-{modelName}-{view}.svg`
fs.writeFile(path, table.concat(out, "\n"))
print(`wrote {path} ({#items} parts)`)
