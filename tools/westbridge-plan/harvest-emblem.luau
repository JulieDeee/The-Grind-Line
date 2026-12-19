--!nocheck
-- (World Development, 2026-12-19) Harvest Foods' brand mark: picture 33, for Julie's choice. The gold
-- keystone came with the old name (Keystone Foods); two wheat marks are proposed in its place, drawn
-- to scale on the navy band where the keystone is now (the north face, to the Maple Creek Trail), and
-- close up with their blocks. Planning only: nothing changes in Studio until Julie picks one.
-- Run (from the repository root): lune run tools/westbridge-plan/harvest-emblem

local fs = require("@lune/fs")
local E = require("../westbridge-build/HarvestEmblem")

local NAVY, GOLD, BRICK, CAP, WHITE = "#2a4278", "#d6a83c", "#be7460", "#d6d0c4", "#f8f6ee"
local INK, GREY = "#1d1d1d", "#555"

local out = {}
local function add(s) table.insert(out, s) end
local function f(n) return string.format("%.2f", n) end

local W, H = 1180, 1010
add(string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif">', W, H, W, H))
add(string.format('<rect width="%d" height="%d" fill="#ffffff"/>', W, H))
add('<text x="30" y="40" font-size="22" font-weight="700" fill="' .. INK .. '">33. Harvest Foods: a brand mark in place of the keystone</text>')
add('<text x="30" y="66" font-size="13" fill="' .. GREY .. '">The gold keystone came with the old name, Keystone Foods. Two wheat marks in the same gold, at the same height, in the same six places.</text>')
add('<text x="30" y="86" font-size="13" fill="' .. GREY .. '">Nothing changes in Studio until Julie picks one. The letters, the navy and the gold stay as they are.</text>')

-- a design's blocks as SVG polygons, the slot's centre at (cx, cy) in pixels, s pixels a stud
local function blocks(list, cx, cy, s, fill, stroke)
	for _, b in list do
		local r = math.rad(b.a)
		local c, sn = math.cos(r), math.sin(r)
		local pts = {}
		for _, k in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
			local x, y = k[1] * b.w / 2, k[2] * b.h / 2
			local u, v = b.u + x * c - y * sn, b.v + x * sn + y * c
			table.insert(pts, f(cx + u * s) .. "," .. f(cy - v * s))
		end
		add(string.format('<polygon points="%s" fill="%s"%s/>', table.concat(pts, " "), fill, stroke and (' stroke="' .. stroke .. '" stroke-width="1"') or ""))
	end
end
local function keystone(cx, cy, s, fill)
	local k = E.KEYSTONE
	local t, b, h = k.top / 2 * s, k.bottom / 2 * s, k.h / 2 * s
	add(string.format('<polygon points="%s,%s %s,%s %s,%s %s,%s" fill="%s"/>', f(cx - t), f(cy - h), f(cx + t), f(cy - h), f(cx + b), f(cy + h), f(cx - b), f(cy + h), fill))
end

-- 1. The band to scale (north face): the mark, then HARVEST FOODS across 31 studs
local S = 22 -- pixels a stud
local rows = {
	{ "Now: the keystone (3 blocks a mark, 18 in all)", nil },
	{ E.DESIGNS[1].name .. string.format(" (%d blocks a mark, %d in all)", #E.DESIGNS[1].blocks, 6 * #E.DESIGNS[1].blocks), E.DESIGNS[1] },
	{ E.DESIGNS[2].name .. string.format(" (%d blocks a mark, %d in all)", #E.DESIGNS[2].blocks, 6 * #E.DESIGNS[2].blocks), E.DESIGNS[2] },
}
local y = 120
for _, row in rows do
	add(string.format('<text x="30" y="%d" font-size="14" font-weight="600" fill="%s">%s</text>', y, INK, row[1]))
	local x0, top = 30, y + 12
	local bandH, capH, brickH = 3.6, 0.3, 1.2
	add(string.format('<rect x="%d" y="%s" width="%s" height="%s" fill="%s"/>', x0, f(top), f(40 * S), f(capH * S), CAP))
	add(string.format('<rect x="%d" y="%s" width="%s" height="%s" fill="%s"/>', x0, f(top + capH * S), f(40 * S), f(bandH * S), NAVY))
	add(string.format('<rect x="%d" y="%s" width="%s" height="%s" fill="%s"/>', x0, f(top + (capH + bandH) * S), f(40 * S), f(brickH * S), BRICK))
	-- the mark's centre 1.8 above the band's foot, 4 from the letters (as built: x -482.5, letters to -486.5)
	local markX, markY = x0 + 3 * S, top + (capH + bandH - 1.8) * S
	if row[2] then blocks(row[2].blocks, markX, markY, S, GOLD) else keystone(markX, markY, S, GOLD) end
	add(string.format('<text x="%s" y="%s" font-size="%s" font-family="Merriweather, Georgia, serif" font-weight="700" fill="%s" textLength="%s" lengthAdjust="spacingAndGlyphs">HARVEST FOODS</text>',
		f(x0 + 7 * S), f(top + (capH + 0.5 + 2.3) * S), f(2.3 * S), WHITE, f(31 * S)))
	y += math.floor((capH + bandH + brickH) * S) + 52
end
add(string.format('<text x="30" y="%d" font-size="12" fill="%s">To scale, %d pixels a stud: the north face toward the Maple Creek Trail, 40 studs of the band (3.6 high) with its limestone cap and the brick below. The east and west faces are the same.</text>', y - 26, GREY, S))

-- 2. Close up, with their blocks outlined
local Z = 92
local cy = y + 10 + 1.6 * Z
local cols = {
	{ "Now: the keystone", nil, "2.6 wide, 2.9 tall; a core and two sloping sides" },
	{ E.DESIGNS[1].name, E.DESIGNS[1], E.DESIGNS[1].note },
	{ E.DESIGNS[2].name, E.DESIGNS[2], E.DESIGNS[2].note },
}
for i, col in cols do
	local cx = 30 + (i - 0.5) * 373
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s" rx="6"/>', f(cx - 170), f(cy - 1.75 * Z), "340", f(3.5 * Z), NAVY))
	if col[2] then blocks(col[2].blocks, cx, cy, Z, GOLD, "#a87e22") else keystone(cx, cy, Z, GOLD) end
	-- the keystone's 2.6 x 2.9 slot, dashed
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="none" stroke="#ffffff" stroke-opacity="0.45" stroke-dasharray="5 4"/>', f(cx - E.SLOT_W / 2 * Z), f(cy - E.HEIGHT / 2 * Z), f(E.SLOT_W * Z), f(E.HEIGHT * Z)))
	local size = "2.6 by 2.9"
	if col[2] then
		local u0, u1, v0, v1 = E.bounds(col[2].blocks)
		size = string.format("%.1f by %.1f", u1 - u0, v1 - v0)
	end
	add(string.format('<text x="%s" y="%s" font-size="14" font-weight="600" fill="%s" text-anchor="middle">%s</text>', f(cx), f(cy + 1.75 * Z + 24), INK, col[1]))
	add(string.format('<text x="%s" y="%s" font-size="12" fill="%s" text-anchor="middle">%s studs; %s</text>', f(cx), f(cy + 1.75 * Z + 44), GREY, size, col[3]))
end
local ny = cy + 1.75 * Z + 82
local notes = {
	"Close up, " .. Z .. " pixels a stud. The dashed box is the keystone's 2.6 by 2.9 slot. The blocks are outlined here only; built, they're plain gold like the keystone (no outline).",
	"Six marks: the band's east, west and north faces (2.9 tall), the office tower (3.0), the fascia over the entrance (2.0) and the reception wall (1.6). The smaller ones scale down.",
	string.format("The same gold, rgb(214, 168, 60) with a little reflectance; no light, and no shadow change. The building gains %d small parts with the ear, %d with the sheaf.",
		6 * #E.DESIGNS[1].blocks - 18, 6 * #E.DESIGNS[2].blocks - 18),
	"The architectural keystones over the office windows are stonework, not the brand, and stay.",
}
for k, n in notes do
	add(string.format('<text x="30" y="%s" font-size="12" fill="%s">%s</text>', f(ny + (k - 1) * 19), GREY, n))
end
add("</svg>")
fs.writeFile("docs/world/westbridge/33-harvest-foods-emblem.svg", table.concat(out, "\n"))
for _, d in E.DESIGNS do
	local u0, u1, v0, v1 = E.bounds(d.blocks)
	print(string.format("%s: %d blocks, %.2f x %.2f (u %.2f..%.2f, v %.2f..%.2f)", d.key, #d.blocks, u1 - u0, v1 - v0, u0, u1, v0, v1))
end
print("written docs/world/westbridge/33-harvest-foods-emblem.svg")
