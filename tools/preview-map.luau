-- Renders a top-down SVG of map/*.rbxmx so the layout can be checked without Studio.
--   lune run tools/preview-map      -> build/map-preview.svg

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local MIN, MAX = -260, 260
local SCALE = 2
local size = (MAX - MIN) * SCALE

local parts = {}
local MAP_DIR = process.env.MAP_DIR or "map"
for _, file in fs.readDir(MAP_DIR) do
	if file:match("%.rbxmx$") then
		for _, root in roblox.deserializeModel(fs.readFile(MAP_DIR .. "/" .. file)) do
			for _, inst in root:GetDescendants() do
				if inst:IsA("BasePart") and inst.Transparency < 0.95 then
					table.insert(parts, inst)
				end
			end
		end
	end
end

-- Draw low parts first so taller things sit on top.
local function topY(p)
	local cf, s = p.CFrame, p.Size
	local up = math.abs(cf.RightVector.Y) * s.X
		+ math.abs(cf.UpVector.Y) * s.Y
		+ math.abs(cf.LookVector.Y) * s.Z
	return cf.Position.Y + up / 2
end
table.sort(parts, function(a, b)
	return topY(a) < topY(b)
end)

local out = {
	string.format(
		'<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">',
		size,
		size,
		size,
		size
	),
}
for _, p in parts do
	local pos = p.CFrame.Position
	local c = p.Color
	local fill = string.format("rgb(%d,%d,%d)", c.R * 255, c.G * 255, c.B * 255)
	-- Footprint of the (possibly rotated) box projected onto XZ, using its rotation's X/Z axes.
	local rx, rz = p.CFrame.RightVector, p.CFrame.LookVector
	local hx, hz = p.Size.X / 2, p.Size.Z / 2
	local isBall = p:IsA("Part") and p.Shape == roblox.Enum.PartType.Ball
	local isCyl = p:IsA("Part") and p.Shape == roblox.Enum.PartType.Cylinder
	local cx, cz = (pos.X - MIN) * SCALE, (pos.Z - MIN) * SCALE
	if isBall or isCyl then
		local r = (if isCyl then p.Size.Y else p.Size.X) / 2 * SCALE
		table.insert(out, string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="%s"/>', cx, cz, r, fill))
	else
		local pts = {}
		for _, s in { { 1, 1 }, { 1, -1 }, { -1, -1 }, { -1, 1 } } do
			local wx = pos.X + rx.X * hx * s[1] - rz.X * hz * s[2]
			local wz = pos.Z + rx.Z * hx * s[1] - rz.Z * hz * s[2]
			table.insert(pts, string.format("%.1f,%.1f", (wx - MIN) * SCALE, (wz - MIN) * SCALE))
		end
		table.insert(out, string.format('<polygon points="%s" fill="%s"/>', table.concat(pts, " "), fill))
	end
end
table.insert(out, "</svg>")

if not fs.isDir("build") then
	fs.writeDir("build")
end
fs.writeFile("build/map-preview.svg", table.concat(out, "\n"))
print(`wrote build/map-preview.svg ({#parts} parts)`)
