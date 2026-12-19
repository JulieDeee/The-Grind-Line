--!strict
-- (Milestone 12.4) Economy Motors, the design proposal picture (26): the overhead layout from
-- motor-row-plan.luau's EM (checked by motor-row-economy.luau), the approved concept's look (picture
-- 23) from Gateway Drive, and the two buildings' rooms. Planning only.
-- Run (from tools/westbridge-plan): lune run economy-proposal  (writes
-- docs/world/westbridge/26-economy-motors-proposal.svg)
local fs = require("@lune/fs")
local P = require("./motor-row-plan")
local EM = P.EM

local CREAM, ORANGE, NAVY, METAL, RIB = "#F5F1E8", "#E8762B", "#1F3A5F", "#C9CED3", "#b3b9bf"
local ASPHALT, WALK, GRASS, MULCH, INK, GLASS = "#7c7f83", "#d9d6cf", "#9BC277", "#8a6a4a", "#1d1d1d", "#9fc3d6"
local PAINTS = { "#B8282E", "#F4F4F2", "#2F5D8C", "#8A8F96", "#1d1d1f", "#C9B98F", "#2E6B4F" } -- the library cars' paint colours (some of them)
local out: { string } = {}
local function add(s: string) table.insert(out, s) end
local function f1(n: number): string return string.format("%.1f", n) end

-- the plan: north up, 3.3 px a stud
local X0, Z0, K = 268, -607, 3.3
local OX, OY = 24, 70
local function px(x: number): number return OX + (x - X0) * K end
local function py(z: number): number return OY + (z - Z0) * K end
local function rect(x0: number, x1: number, z0: number, z1: number, fill: string, extra: string?)
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"%s/>', f1(px(x0)), f1(py(z0)), f1((x1 - x0) * K), f1((z1 - z0) * K), fill, extra or ""))
end
local function R(r: any, fill: string, extra: string?) rect(r.x0, r.x1, r.z0, r.z1, fill, extra) end
local function line(x0: number, z0: number, x1: number, z1: number, stroke: string, w: number, extra: string?)
	add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>', f1(px(x0)), f1(py(z0)), f1(px(x1)), f1(py(z1)), stroke, tostring(w), extra or ""))
end
local function label(x: number, z: number, text: string, size: number?, weight: string?, fill: string?, rot: number?)
	local t = if rot then string.format(' transform="rotate(%d %s %s)"', rot, f1(px(x)), f1(py(z))) else ""
	add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" fill="%s" font-weight="%s" stroke="%s" stroke-width="2.2" paint-order="stroke"%s>%s</text>', f1(px(x)), f1(py(z)), tostring(size or 9), fill or INK, weight or "600", if fill == "#FFFFFF" then "#3a3d41" else "#ffffff", t, text))
end
local function poly(pts: { { number } }, fill: string, extra: string?)
	local s = {}
	for _, p in pts do table.insert(s, f1(px(p[1])) .. "," .. f1(py(p[2]))) end
	add(string.format('<polygon points="%s" fill="%s"%s/>', table.concat(s, " "), fill, extra or ""))
end
local function arrow(pts: { { number } }, colour: string)
	local s = {}
	for _, p in pts do table.insert(s, f1(px(p[1])) .. "," .. f1(py(p[2]))) end
	add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="2.4" stroke-linejoin="round" marker-end="url(#ah)" opacity="0.9"/>', table.concat(s, " "), colour))
end
-- a car at (cx, cz) heading h (degrees: 0 east, 90 south), length l, width w; a lighter windscreen
-- band shows which way it faces
local function car(cx: number, cz: number, h: number, l: number, w: number, fill: string)
	local c, s = math.cos(math.rad(h)), math.sin(math.rad(h))
	local function at(a: number, b: number): { number } return { cx + c * a - s * b, cz + s * a + c * b } end
	poly({ at(l / 2, w / 2), at(l / 2, -w / 2), at(-l / 2, -w / 2), at(-l / 2, w / 2) }, fill, ' stroke="#555" stroke-width="0.8"')
	poly({ at(l * 0.22, w * 0.42), at(l * 0.22, -w * 0.42), at(l * 0.05, -w * 0.42), at(l * 0.05, w * 0.42) }, "#cfe0ea", ' opacity="0.9"')
end

add('<svg xmlns="http://www.w3.org/2000/svg" width="1240" height="820" viewBox="0 0 1240 820" font-family="Segoe UI, Arial, sans-serif">')
add('<defs><marker id="ah" markerWidth="8" markerHeight="8" refX="6" refY="4" orient="auto"><path d="M0,0 L8,4 L0,8 Z" fill="#E8762B"/></marker>')
add('<pattern id="hatch" width="5" height="5" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="5" height="5" fill="#7C7D81"/><path d="M0,0 V5" stroke="#5B8BD6" stroke-width="1.6"/></pattern>')
add('<pattern id="hatchY" width="5" height="5" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="5" height="5" fill="#7C7D81"/><path d="M0,0 V5" stroke="#E8C547" stroke-width="1.6"/></pattern><pattern id="ribs" width="6" height="6" patternUnits="userSpaceOnUse"><rect width="6" height="6" fill="#C9CED3"/><path d="M3,0 V6" stroke="#b3b9bf" stroke-width="1.4"/></pattern></defs>')
add('<rect width="1240" height="820" fill="#ffffff"/>')
add('<text x="24" y="30" font-size="20" font-weight="800" fill="#1d1d1d">Economy Motors: the design proposal (for your approval)</text>')
add('<text x="24" y="50" font-size="12" fill="#555">Lot 1, 76 × 141, on Gateway Drive. The approved concept drawn to size with the approved 10 × 22 display spaces, and checked with the library\'s cars. North is up.</text>')

-- surroundings
rect(268, 375, -607, -400, "#eef0ea")
rect(268, 375, -451, -419, "#5f6266") -- Gateway Drive
rect(268, 375, -451, -447, "#6c7a63") -- its bike lanes
rect(268, 375, -423, -419, "#6c7a63")
line(268, -435, 375, -435, "#ffffff", 1, ' stroke-dasharray="8 6"')
rect(268, 375, -456, -451, WALK)
rect(268, 375, -419, -414, WALK)
label(300, -441, "Gateway Drive", 11, "700", "#FFFFFF")
label(300, -449, "bike lane", 6.5, "600", "#FFFFFF")
rect(268, 285, -597, -456, "#e3e6de")
label(276.5, -530, "Premier Automotive (lot 2, later)", 8, "600", "#666", -90)
rect(361, 375, -607, -456, "#e3e6de")
rect(361, 366, -597, -456, GRASS)
line(363.5, -594, 363.5, -459, "#4f7a3a", 3)
label(369.5, -530, "Westbridge Travel Center", 8, "600", "#666", -90)
rect(268, 375, -603, -597, "#ffffff", ' stroke="#999" stroke-width="1" stroke-dasharray="5 4"')
label(322, -600, "the walk from the Commons (later)", 7.5, "600", "#777")

-- the lot
R(EM.LOT, GRASS)
for _, r in { EM.AISLE, EM.COL_W, EM.COL_E, EM.APRON, EM.PREP_APRON } do R(r, ASPHALT) end
rect(EM.CUST_X[1], EM.HATCH.x1, EM.CUST_Z[1], EM.CUST_Z[2], ASPHALT)
R(EM.HATCH, "url(#hatch)")
R(EM.DRIVE, ASPHALT)
rect(EM.DRIVE.x0, EM.DRIVE.x1, EM.DRIVE.z0, EM.DRIVE.z1, WALK, ' opacity="0.55"') -- the walk carried across, level
rect(EM.DRIVE.x0, EM.DRIVE.x1, -451, -447, ASPHALT, ' opacity="0.35"') -- the bike lane dashed across the mouth
R(EM.WEST_HEDGE, "#5E8C46")
R(EM.FRONT_BED_W, MULCH)
R(EM.FRONT_BED_E, MULCH)
for x = 288.5, 308, 2.2 do add(string.format('<circle cx="%s" cy="%s" r="2.6" fill="%s"/>', f1(px(x)), f1(py(-457.5)), if math.floor(x) % 2 == 0 then "#F2A33A" else "#F2C230")) end
for x = 334.5, 354, 2.2 do add(string.format('<circle cx="%s" cy="%s" r="2.6" fill="%s"/>', f1(px(x)), f1(py(-457.5)), if math.floor(x) % 2 == 0 then "#F2A33A" else "#E8762B")) end
R(EM.EAST_STRIP, "#5E8C46")
R(EM.EAST_WALK, WALK)
R(EM.PORCH, WALK)
R(EM.GAP, GRASS)
rect(EM.CUST_X[1], EM.PORCH.x0, -573, EM.CUST_Z[1], GRASS)
-- space lines
for _, z in { -459, -469, -479, -489, -499, -509, -519, -529 } do line(EM.COL_W.x0, z, EM.COL_W.x1, z, "#ffffff", 0.8) end
for _, z in { -459, -469, -479, -489, -499, -509, -519, -529 } do line(EM.COL_E.x0, z, EM.COL_E.x1, z, "#ffffff", 0.8) end
for _, x in { 316, 325, 334, 343, 352 } do line(x, EM.CUST_Z[1], x, EM.CUST_Z[2], "#ffffff", 0.8) end
-- the cars on show (backed in, facing the aisle) and the customers' cars
local n = 0
for _, z in EM.SHOW_W do n += 1 car(EM.COL_W.x1 - EM.SHOW_FRONT - 8, z, 0, 16, 7.2, PAINTS[(n - 1) % #PAINTS + 1]) end
for _, z in EM.SHOW_E do n += 1 car(EM.COL_E.x0 + EM.SHOW_FRONT + 8, z, 180, 16, 7.2, PAINTS[(n + 2) % #PAINTS + 1]) end
R(EM.TURN_AREA, "url(#hatchY)")
label((EM.TURN_AREA.x0 + EM.TURN_AREA.x1) / 2, (EM.TURN_AREA.z0 + EM.TURN_AREA.z1) / 2, "keep clear: turning", 7, "700", "#FFFFFF")
car(320.5, -560, 270, 15.6, 6.6, "#e8e8e4")
car(338.5, -560, 270, 15.6, 6.6, "#e8e8e4")
label(347.5, -560, "♿", 13, "700", "#1f4f90")
label(321, -490, "aisle (two-way) ↕", 8.5, "700", "#FFFFFF", -90)
label(298, -533.5, "west row: 7 on show", 7.5, "700", "#FFFFFF")
label(344, -533.5, "east row: 6 on show", 7.5, "700", "#FFFFFF")
label(302, -545, "apron", 8.5, "700", "#FFFFFF")
label(334, -547.5, "customer spaces", 7.5, "700", "#FFFFFF")
label(359, -515, "walk", 7.5, "700", INK, -90)
-- the pylon and the pennant line
rect(EM.PYLON[1] - 0.7, EM.PYLON[1] + 0.7, EM.PYLON[2] - 0.7, EM.PYLON[2] + 0.7, NAVY)
label(EM.PYLON[1] - 6, -453.5, "pylon", 7, "700", NAVY)
for _, z in { -482, -512 } do
	line(286, z, 356, z, ORANGE, 1.1, ' stroke-dasharray="2.5 2"')
	for _, x in { 286, 356 } do add(string.format('<circle cx="%s" cy="%s" r="2.6" fill="#5c6166"/>', f1(px(x)), f1(py(z)))) end
end
-- the buildings
R(EM.PREP, "url(#ribs)", ' stroke="#8e959c" stroke-width="1"')
R(EM.SALES, CREAM, ' stroke="#c8c0ae" stroke-width="1"')
rect(EM.SALES.x0, EM.SALES.x1, -573.6, -572.4, ORANGE)
rect(EM.SALES.x0 + 1.5, EM.SALES.x1 - 1.5, -573.4, -572.6, GLASS)
rect(EM.SALES_DOOR[1], EM.SALES_DOOR[2], -573.6, -572.4, "#d8eef8", string.format(' stroke="%s" stroke-width="1"', NAVY))
for k, dc in EM.PREP_DOORS do
	rect(dc - EM.PREP_DOOR_W / 2, dc + EM.PREP_DOOR_W / 2, -573.6, -572.6, "#E7E9EB", ' stroke="#555" stroke-width="0.8"')
end
-- inside: the rooms (the detail panel shows them larger)
line(EM.SALES.x0, -588, EM.SALES.x1, -588, "#c8c0ae", 0.8)
line(303, EM.PREP.z0, 303, EM.PREP.z1, "#8e959c", 0.8)
label(341, -582, "SALES", 8.5, "800", NAVY)
label(303, -585, "PREP &amp; DETAIL", 8, "800", NAVY)
-- the flow
arrow({ { 316, -440 }, { 316, -470 }, { 316, -540 } }, ORANGE)
arrow({ { 326, -540 }, { 326, -470 }, { 326, -440 } }, ORANGE)
label(321, -467, "in · out", 8, "700", "#FFFFFF")
-- the people's walk
arrow({ { 359, -453.5 }, { 359, -566 }, { 350, -571 } }, NAVY)
-- scale bar and north
line(290, -403, 310, -403, INK, 2)
label(300, -406.5, "20 studs", 8, "600", INK)
add(string.format('<text x="%s" y="%s" font-size="12" font-weight="800" fill="%s">N ↑</text>', f1(px(336)), f1(py(-401)), INK))

-- from Gateway Drive (looking north: west on the left), 8 px a stud
local EX, EY, E = 430, 318, 8.0
local function ex(x: number): number return EX + (x - 281) * E end
local function ey(h: number): number return EY - h * E end
local function erect(x0: number, x1: number, h0: number, h1: number, fill: string, extra: string?)
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"%s/>', f1(ex(x0)), f1(ey(h1)), f1((x1 - x0) * E), f1((h1 - h0) * E), fill, extra or ""))
end
local function etext(x: number, h: number, text: string, size: number, fill: string, weight: string?, extra: string?)
	add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" fill="%s" font-weight="%s"%s>%s</text>', f1(ex(x)), f1(ey(h)), tostring(size), fill, weight or "800", extra or "", text))
end
add(string.format('<text x="%d" y="%d" font-size="13" font-weight="800" fill="%s">From Gateway Drive: the pylon, the cars on show, the pavilion and the prep garage behind</text>', EX, 88, INK))
erect(281, 365, -0.8, 0, "#b9bcc0")
-- the buildings at the back of the lot (about 120 behind the street)
erect(287, 319, 0, 16, "url(#ribs)", ' stroke="#8e959c" stroke-width="1"')
erect(286.6, 319.4, 15.2, 16.6, NAVY)
for _, dc in EM.PREP_DOORS do
	erect(dc - 5, dc + 5, 0, 10, "#E7E9EB", ' stroke="#8e959c" stroke-width="1"')
	for h = 2, 8, 2 do add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#c7cbcf" stroke-width="1"/>', f1(ex(dc - 5)), f1(ey(h)), f1(ex(dc + 5)), f1(ey(h)))) end
end
erect(288, 301, 11.4, 13.8, NAVY) -- (over bay 1: the pylon stands in front of bay 2 from the street)
etext(294.5, 12.6, "PREP &amp; DETAIL", 11, "#FFFFFF")
erect(325, 357, 0, 14, CREAM, ' stroke="#c8c0ae" stroke-width="1"')
erect(324, 358, 11, 15.5, ORANGE)
etext(341, 13.25, "ECONOMY MOTORS", 19, NAVY, "900")
erect(326.5, 355.5, 0.8, 10, GLASS, string.format(' stroke="%s" stroke-width="2"', NAVY))
for x = 330.5, 352, 4.2 do add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1.4"/>', f1(ex(x)), f1(ey(0.8)), f1(ex(x)), f1(ey(10)), NAVY)) end
add(string.format('<polygon points="%s,%s %s,%s %s,%s %s,%s" fill="%s"/>', f1(ex(343.5)), f1(ey(10.4)), f1(ex(352.5)), f1(ey(10.4)), f1(ex(354)), f1(ey(9.2)), f1(ex(342)), f1(ey(9.2)), ORANGE))
-- the cars on show nearest the street (the rows run back from them), side on
local function sideCar(x0: number, len: number, fill: string, tall: number)
	local x1 = x0 + len
	add(string.format('<path d="M %s %s L %s %s Q %s %s %s %s L %s %s Q %s %s %s %s L %s %s Z" fill="%s" stroke="#444" stroke-width="1"/>',
		f1(ex(x0)), f1(ey(0.9)), f1(ex(x0)), f1(ey(tall * 0.55)), f1(ex(x0 + len * 0.28)), f1(ey(tall * 0.62)), f1(ex(x0 + len * 0.36)), f1(ey(tall)),
		f1(ex(x1 - len * 0.3)), f1(ey(tall)), f1(ex(x1 - len * 0.12)), f1(ey(tall * 0.62)), f1(ex(x1)), f1(ey(tall * 0.52)), f1(ex(x1)), f1(ey(0.9)), fill))
	for _, w in { x0 + len * 0.2, x1 - len * 0.2 } do add(string.format('<circle cx="%s" cy="%s" r="%s" fill="#2a2a2a"/>', f1(ex(w)), f1(ey(1.15)), f1(1.15 * E))) end
end
sideCar(291, 15.6, PAINTS[1], 4.7)
sideCar(335.5, 15.9, PAINTS[3], 6.1)
-- the pylon
erect(EM.PYLON[1] - 0.7, EM.PYLON[1] + 0.7, 0, 14, NAVY)
erect(EM.PYLON[1] - 6, EM.PYLON[1] + 6, 14, 27, NAVY, ' rx="6"')
erect(EM.PYLON[1] - 5.3, EM.PYLON[1] + 5.3, 19.8, 26.3, ORANGE)
etext(EM.PYLON[1], 24.4, "ECONOMY", 17, "#FFFFFF", "900")
etext(EM.PYLON[1], 21.6, "MOTORS", 17, "#FFFFFF", "900")
etext(EM.PYLON[1], 17, "new &amp; used", 13, "#FFFFFF", "600")
-- the light poles and pennants across the lot
for _, x in { 286, 356 } do erect(x - 0.25, x + 0.25, 0, 20, "#5c6166") erect(x - 1.2, x + 1.2, 19.6, 20.3, "#5c6166") end
for k = 0, 23 do
	local u = 286.6 + k * 2.9
	local sag = 18.6 - math.abs(k - 11.5) * 0.06
	add(string.format('<polygon points="%s,%s %s,%s %s,%s" fill="%s"/>', f1(ex(u)), f1(ey(sag)), f1(ex(u + 2)), f1(ey(sag)), f1(ex(u + 1)), f1(ey(sag - 1.7)), if k % 2 == 0 then ORANGE else NAVY))
end
-- the frontage beds
for x = 287.5, 308.5, 1.4 do add(string.format('<circle cx="%s" cy="%s" r="5" fill="%s"/>', f1(ex(x)), f1(ey(0.6)), if math.floor(x * 2) % 3 == 0 then "#F2C230" else "#F2A33A")) end
for x = 333.5, 354.5, 1.4 do add(string.format('<circle cx="%s" cy="%s" r="5" fill="%s"/>', f1(ex(x)), f1(ey(0.6)), if math.floor(x * 2) % 3 == 0 then "#E8762B" else "#F2A33A")) end
-- colours
local sw = { { CREAM, "cream stucco" }, { ORANGE, "orange fascia, canopy" }, { NAVY, "navy pylon, trim" }, { METAL, "light ribbed metal" } }
for i, s in sw do
	add(string.format('<rect x="%d" y="334" width="22" height="14" rx="2" fill="%s" stroke="#888" stroke-width="0.6"/>', EX + (i - 1) * 170, s[1]))
	add(string.format('<text x="%d" y="345" font-size="11" fill="#333">%s</text>', EX + (i - 1) * 170 + 28, s[2]))
end

-- the two buildings' rooms, 6 px a stud
local BX, BY, B = 430, 392, 6.2
local function bx(x: number): number return BX + (x - 285) * B end
local function by(z: number): number return BY + (z - (-599)) * B end
local function brect(x0: number, x1: number, z0: number, z1: number, fill: string, extra: string?)
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"%s/>', f1(bx(x0)), f1(by(z0)), f1((x1 - x0) * B), f1((z1 - z0) * B), fill, extra or ""))
end
local function btext(x: number, z: number, text: string, size: number?, weight: string?, fill: string?)
	add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" fill="%s" font-weight="%s">%s</text>', f1(bx(x)), f1(by(z)), tostring(size or 9), fill or "#333", weight or "600", text))
end
add(string.format('<text x="%d" y="%d" font-size="13" font-weight="800" fill="%s">Inside: the prep garage and the sales pavilion</text>', BX, BY - 14, INK))
brect(287, 319, -597, -573, "#eef0f2", ' stroke="#8e959c" stroke-width="2"')
brect(302.5, 303.5, -597, -573, "#aeb4ba")
for _, dc in EM.PREP_DOORS do brect(dc - 5, dc + 5, -573.4, -572.6, "#ffffff", ' stroke="#555" stroke-width="1"') end
-- bay 1: the two-post lift (a car on it), the tool chest, the oil drain cart; bay 2: wash and detail
add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="#bfc5ca" stroke="#555"/>', f1(bx(289.4)), f1(by(-588)), f1(1.2 * B), f1(1.5 * B)))
add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="#bfc5ca" stroke="#555"/>', f1(bx(299.4)), f1(by(-588)), f1(1.2 * B), f1(1.5 * B)))
brect(291.4, 298.6, -593.5, -577.5, PAINTS[4], ' stroke="#555" stroke-width="0.8" opacity="0.85"')
btext(295, -581, "lift", 9, "700", "#ffffff")
btext(295, -575.3, "BAY 1 · inspect, service", 8.5, "800", NAVY)
brect(305, 317, -591, -579, "#d7eef3", ' stroke="#7aa9b4" stroke-dasharray="3 2"')
btext(311, -585, "wash &amp; detail", 9, "700", "#3c6b73")
btext(311, -575.3, "BAY 2 · wash, detail", 8.5, "800", NAVY)
brect(288, 302, -596.5, -594.5, "#c9b9a6") btext(295, -595.5, "workbench · tyre rack", 7.5)
brect(304, 318, -596.5, -594.5, "#c9b9a6") btext(311, -595.5, "compressor · supplies", 7.5)
-- the pavilion
brect(325, 357, -597, -573, "#fbf8f1", ' stroke="#c8c0ae" stroke-width="2"')
brect(325, 357, -573.5, -572.5, ORANGE)
for _, r in { { 325, 334, "staff" }, { 334, 341, "WC ♿" }, { 341, 349, "finance" }, { 349, 357, "manager" } } do
	brect(r[1], r[2], -597, -588, "#f1ede3", ' stroke="#c8c0ae" stroke-width="1"')
	btext((r[1] + r[2]) / 2, -592.5, r[3], 8.5)
end
for i, x in { 329, 335, 341 } do
	brect(x - 2, x + 2, -584, -582, "#b88a5a")
	btext(x, -580, "desk " .. i, 7.5)
end
brect(346, 352, -578, -576, NAVY) btext(349, -579.3, "welcome", 7.5, "700", NAVY)
brect(351.5, 356, -587, -581, "#dfe7ee") btext(353.75, -584, "waiting", 7.5)
btext(341, -575, "sales floor", 8.5, "800", NAVY)
brect(EM.SALES_DOOR[1], EM.SALES_DOOR[2], -573.5, -572.5, "#d8eef8", string.format(' stroke="%s" stroke-width="1.2"', NAVY))
btext(348, -570.8, "doors", 7.5, "700", NAVY)
brect(325, 357, -572.5, -569, WALK) btext(334, -570.8, "porch (orange canopy)", 7.5)

-- the notes
local notes = {
	{ "The lot (checked with the sedan and the premium SUV, every other space full)", true },
	{ "• One two-way driveway (20) off Gateway Drive, straight up a 24-wide aisle to the apron. The sidewalk carried across level.", false },
	{ "• 13 cars on show (the west row 7, the east row 6) in 10 × 22 spaces, backed in to face the aisle: out forwards for a test drive.", false },
	{ "• 4 customer spaces, one accessible beside the walk. The concept's 8 don't fit with 10 × 22 display spaces, an accessible aisle and room to turn.", false },
	{ "• People on foot: a walk (4 wide) up the east edge from Gateway Drive's sidewalk to the pavilion's door; no lane to cross.", false },
	{ "• Checked: in and out forwards, either way; customers nose in, one reverse out; staff back cars in with one reverse (up to 3 at the front).", false },
	{ "• Cars and SUVs only: a pickup can't turn out of the prep bays. The lift's posts 10.4 apart for the SUV; the accessible ramp 4 wide.", false },
	{ "The buildings (as the concept: 32 × 24 each)", true },
	{ "• Sales pavilion: cream stucco, orange fascia, a wide storefront; sales floor, 3 desks, welcome desk, waiting area,", false },
	{ "   finance and manager's offices, an accessible restroom and the staff room. Prep garage: ribbed metal, 2 bays, 10 × 10 doors.", false },
	{ "Ready for gameplay later (named, not working): the 13 display spaces, test drives, sales desks, finance, keys, the prep bays.", true },
	{ "Reused: the library's tool chest, compressor, tyre rack, oil drain cart, detailing cart, desks, chairs, restroom pieces.", false },
	{ "New for the library: the pennant line and the two-post lift. 16 lights, none casting shadows; about 2,000 parts.", false },
}
local y = 602
for _, n2 in notes do
	add(string.format('<text x="%d" y="%d" font-size="%s" fill="%s" font-weight="%s">%s</text>', BX, y, if n2[2] then "12" else "11", if n2[2] then INK else "#333", if n2[2] then "800" else "400", n2[1]))
	y += if n2[2] then 17 else 14.5
end
add("</svg>")
local path = "../../docs/world/westbridge/26-economy-motors-proposal.svg"
fs.writeFile(path, table.concat(out, "\n") .. "\n")
print("[economy-proposal] wrote " .. path)
