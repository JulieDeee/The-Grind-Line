-- (Milestone 12.1) Renders top-down SVG aerial views of a saved place file, to scale, from its real
-- parts: north (−Z) is up. Optionally draws the proposed Westbridge layout on top.
--   lune run tools/render-aerial <place.rbxl> <out.svg> <x0> <z0> <x1> <z1> <px-per-stud> [layout [labels module]]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local args = process.args
local placePath, outPath = args[1], args[2]
local X0, Z0, X1, Z1 = tonumber(args[3]), tonumber(args[4]), tonumber(args[5]), tonumber(args[6])
local S = tonumber(args[7])
local withLayout = args[8] == "layout"
local layoutModule = args[9] or "./westbridge-layout" -- (12.2) the greybox passes ./westbridge-greybox/layout
local W, H = math.floor((X1 - X0) * S), math.floor((Z1 - Z0) * S)

local dm = roblox.deserializePlace(fs.readFile(placePath))
local ws = dm:GetService("Workspace")

local parts = {}
for _, inst in ws:GetDescendants() do
	local okT, tr = pcall(function() return inst:IsA("BasePart") and inst.ClassName ~= "Terrain" and inst.Transparency end)
	local skyline = withLayout and inst:FindFirstAncestor("Skyline") ~= nil
	if okT and tr and tr < 0.9 and not skyline then
		local s = inst.Size
		local p = inst.CFrame.Position
		local r = math.max(s.X, s.Z) / 2
		if p.X + r >= X0 and p.X - r <= X1 and p.Z + r >= Z0 and p.Z - r <= Z1 and s.X * s.Z * S * S >= 0.5 then
			table.insert(parts, inst)
		end
	end
end
local function topY(p)
	local cf, s = p.CFrame, p.Size
	return cf.Position.Y + (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) / 2
end
table.sort(parts, function(a, b) return topY(a) < topY(b) end)

local function px(x) return string.format("%.1f", (x - X0) * S) end
local function pz(z) return string.format("%.1f", (z - Z0) * S) end
local function hex(c) return string.format("#%02x%02x%02x", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255)) end

local out = { string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif">', W, H, W, H) }
table.insert(out, string.format('<rect width="%d" height="%d" fill="#c9d6b8"/>', W, H)) -- open land outside the built ground
for _, p in parts do
	local cf, s = p.CFrame, p.Size
	-- footprint: the two horizontal axes of the part with the most horizontal extent
	local axes = { { cf.RightVector, s.X }, { cf.UpVector, s.Y }, { cf.LookVector, s.Z } }
	table.sort(axes, function(a, b)
		return a[1].Y * a[1].Y > b[1].Y * b[1].Y
	end)
	local a, b = axes[2], axes[3]
	local c = cf.Position
	local ha, hb = a[1] * (a[2] / 2), b[1] * (b[2] / 2)
	local pts = {}
	for _, k in { { 1, 1 }, { 1, -1 }, { -1, -1 }, { -1, 1 } } do
		local v = c + ha * k[1] + hb * k[2]
		table.insert(pts, px(v.X) .. "," .. pz(v.Z))
	end
	local okC, col = pcall(function() return p.Color end)
	local color = if okC then hex(col) else "#888888"
	if p:IsA("MeshPart") and (p.Name:find("Tree") or p.Parent and p.Parent.Name:find("Tree")) then
		table.insert(out, string.format('<circle cx="%s" cy="%s" r="%.1f" fill="%s"/>', px(c.X), pz(c.Z), math.max(a[2], b[2]) * S / 2.4, color))
	else
		local okT, tr = pcall(function() return p.Transparency end) -- (12.2) see-through parts stay see-through
		local op = if okT and tr > 0 then string.format(' fill-opacity="%.2f"', 1 - tr) else ""
		table.insert(out, string.format('<polygon points="%s" fill="%s"%s/>', table.concat(pts, " "), color, op))
	end
end

if withLayout then
	local L = require(layoutModule)
	local function rect(r, fill, op, stroke)
		return string.format('<rect x="%s" y="%s" width="%.1f" height="%.1f" fill="%s" fill-opacity="%s" stroke="%s" stroke-width="3" stroke-dasharray="%s"/>',
			px(r.x0), pz(r.z0), (r.x1 - r.x0) * S, (r.z1 - r.z0) * S, fill, op, stroke or fill, r.dash or "none")
	end
	for _, z in L.areas do table.insert(out, rect(z, z.color, z.opacity or 0.35, z.stroke)) end
	for _, w in L.water do table.insert(out, rect(w, "#5b9bd5", 0.9)) end
	for _, rd in L.roads do
		table.insert(out, string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linejoin="round" stroke-dasharray="%s" stroke-opacity="0.95"/>',
			(function() local t = {} for _, q in rd.path do table.insert(t, px(q[1]) .. "," .. pz(q[2])) end return table.concat(t, " ") end)(),
			rd.color or "#3a3a3a", math.max(2, rd.width * S), rd.dash or "none"))
	end
	for _, b in L.buildings do
		table.insert(out, string.format('<circle cx="%s" cy="%s" r="7" fill="#ffffff" stroke="#222" stroke-width="2"/><text x="%s" y="%s" font-size="9" font-weight="700" text-anchor="middle" dominant-baseline="central" fill="#222">%s</text>', px(b.x), pz(b.z), px(b.x), pz(b.z), b.n))
	end
	for _, z in L.areas do
		if z.label then
			local ly = if z.top then (z.z0 - Z0) * S - 26 else ((z.z0 + z.z1) / 2 - Z0) * S - 8
			table.insert(out, string.format('<text x="%s" y="%s" font-size="%d" font-weight="700" text-anchor="middle" fill="#1d1d1d" stroke="#ffffff" stroke-width="4" paint-order="stroke">%s</text>',
				px((z.x0 + z.x1) / 2), string.format("%.1f", ly), z.size or 18, z.label))
			if z.sub then
				table.insert(out, string.format('<text x="%s" y="%s" font-size="13" text-anchor="middle" fill="#1d1d1d" stroke="#ffffff" stroke-width="3" paint-order="stroke">%s</text>',
					px((z.x0 + z.x1) / 2), string.format("%.1f", ly + 17), z.sub))
			end
		end
	end
	for _, rd in L.roads do
		if rd.label then
			table.insert(out, string.format('<text x="%s" y="%s" font-size="12" font-style="italic" text-anchor="middle" fill="#111" stroke="#fff" stroke-width="3" paint-order="stroke" transform="rotate(%d %s %s)">%s</text>',
				px(rd.lx), pz(rd.lz), rd.rot or 0, px(rd.lx), pz(rd.lz), rd.label))
		end
	end
	-- scale bar and north arrow
	local bar = 500 * S
	table.insert(out, string.format('<g transform="translate(20,%d)"><rect width="%.0f" height="8" fill="#222"/><rect width="%.0f" height="8" fill="#fff" stroke="#222"/><text y="-6" font-size="13" fill="#111">0</text><text x="%.0f" y="-6" font-size="13" text-anchor="end" fill="#111">500 studs (bike about 19 s, walking about 31 s)</text></g>', H - 24, bar, bar / 2, bar))
	table.insert(out, string.format('<g transform="translate(%d,40)"><polygon points="0,-24 10,6 0,0 -10,6" fill="#222"/><text y="22" font-size="14" font-weight="700" text-anchor="middle">N</text></g>', W - 30))
end
table.insert(out, "</svg>")
fs.writeFile(outPath, table.concat(out, "\n"))
print(string.format("%s: %d parts, %dx%d px, %d KB", outPath, #parts, W, H, #table.concat(out, "\n") // 1024))
