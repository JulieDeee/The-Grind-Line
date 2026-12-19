--!strict
-- (Milestone 12.4) Premier Automotive, the design proposal picture (27): the overhead layout from
-- motor-row-plan.luau's PA (checked by motor-row-premier.luau), the approved concept's look (picture
-- 23) from Gateway Drive, and the showroom's rooms. Planning only.
-- Run (from tools/westbridge-plan): lune run premier-proposal  (writes
-- docs/world/westbridge/27-premier-automotive-proposal.svg)
local fs = require("@lune/fs")
local P = require("./motor-row-plan")
local PA = P.PA

local CHAR, TRAV, STONE, WHITE = "#2B2D31", "#D9CBB0", "#C9CDD2", "#FFFFFF"
local ASPHALT, WALK, GRASS, MULCH, INK, GLASS = "#6f7276", "#d9d6cf", "#9BC277", "#7a6450", "#1d1d1d", "#a9c6d3"
local PLAZA, PLUME, YEW, MAPLE = "#e4ddd0", "#B9AE7A", "#2F4F2F", "#9E2A2B"
local PAINTS = { "#1d1d1f", "#8A8F96", "#F4F4F2", "#2F5D8C", "#B8282E", "#C9B98F" } -- the library cars' paints, darkest first
local out: { string } = {}
local function add(s: string) table.insert(out, s) end
local function f1(n: number): string return string.format("%.1f", n) end

-- the plan: north up, 3.3 px a stud
local X0, Z0, K = 190, -607, 3.3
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
local function circle(x: number, z: number, r: number, fill: string, extra: string?)
	add(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s"%s/>', f1(px(x)), f1(py(z)), f1(r * K), fill, extra or ""))
end
-- a car at (cx, cz) heading h (degrees: 0 east, 90 south), length l, width w; a lighter windscreen
-- band shows which way it faces
local function car(cx: number, cz: number, h: number, l: number, w: number, fill: string)
	local c, s = math.cos(math.rad(h)), math.sin(math.rad(h))
	local function at(a: number, b: number): { number } return { cx + c * a - s * b, cz + s * a + c * b } end
	poly({ at(l / 2, w / 2), at(l / 2, -w / 2), at(-l / 2, -w / 2), at(-l / 2, w / 2) }, fill, ' stroke="#555" stroke-width="0.8"')
	poly({ at(l * 0.22, w * 0.42), at(l * 0.22, -w * 0.42), at(l * 0.05, -w * 0.42), at(l * 0.05, w * 0.42) }, "#cfe0ea", ' opacity="0.9"')
end

add('<svg xmlns="http://www.w3.org/2000/svg" width="1240" height="900" viewBox="0 0 1240 900" font-family="Segoe UI, Arial, sans-serif">')
add('<defs><marker id="ah" markerWidth="8" markerHeight="8" refX="6" refY="4" orient="auto"><path d="M0,0 L8,4 L0,8 Z" fill="#8a6d3b"/></marker>')
add('<marker id="ahn" markerWidth="8" markerHeight="8" refX="6" refY="4" orient="auto"><path d="M0,0 L8,4 L0,8 Z" fill="#1f4f90"/></marker>')
add('<pattern id="hatch" width="5" height="5" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="5" height="5" fill="#77797d"/><path d="M0,0 V5" stroke="#5B8BD6" stroke-width="1.6"/></pattern>')
add('<pattern id="setts" width="6" height="6" patternUnits="userSpaceOnUse"><rect width="6" height="6" fill="#e4ddd0"/><path d="M0,6 H6 M6,0 V6" stroke="#d2c9b8" stroke-width="0.8"/></pattern>')
add('<pattern id="trav" width="10" height="6" patternUnits="userSpaceOnUse"><rect width="10" height="6" fill="#D9CBB0"/><path d="M0,5.5 H10" stroke="#c9b99b" stroke-width="1"/></pattern></defs>')
add('<rect width="1240" height="900" fill="#ffffff"/>')
add('<text x="24" y="30" font-size="20" font-weight="800" fill="#1d1d1d">Premier Automotive: the design proposal (for your approval)</text>')
add('<text x="24" y="50" font-size="12" fill="#555">Lot 2, 81 × 141, on Gateway Drive. The approved concept drawn to size with the approved 10 × 22 display spaces, and checked with the library\'s cars. North is up.</text>')

-- surroundings
rect(190, 297, -607, -400, "#eef0ea")
rect(190, 297, -451, -419, "#5f6266") -- Gateway Drive
rect(190, 297, -451, -447, "#6c7a63") -- its bike lanes
rect(190, 297, -423, -419, "#6c7a63")
line(190, -435, 297, -435, "#ffffff", 1, ' stroke-dasharray="8 6"')
rect(190, 297, -456, -451, WALK)
rect(190, 297, -419, -414, WALK)
label(240, -441, "Gateway Drive", 11, "700", "#FFFFFF")
label(240, -449, "bike lane", 6.5, "600", "#FFFFFF")
rect(190, 204, -597, -456, "#dfe8d4")
label(197, -530, "the Commons", 8, "600", "#666", -90)
rect(285, 297, -597, -456, "#e3e6de")
rect(285, 287, -597, -456, "#5E8C46")
label(292, -530, "Economy Motors (built)", 8, "600", "#666", -90)
rect(190, 297, -603, -597, "#ffffff", ' stroke="#999" stroke-width="1" stroke-dasharray="5 4"')
label(244, -600, "the walk from the Commons (later)", 7.5, "600", "#777")

-- the lot
R(PA.LOT, GRASS)
for _, r in { PA.LANE_IN, PA.SHOW, PA.AISLE, PA.PLAZA_LANE } do R(r, ASPHALT) end
rect(PA.CUST_X[1], PA.HATCH.x1, PA.CUST_Z[1], PA.CUST_Z[2], ASPHALT)
R(PA.HATCH, "url(#hatch)")
R(PA.DRIVE, ASPHALT)
rect(PA.DRIVE.x0, PA.DRIVE.x1, PA.DRIVE.z0, PA.DRIVE.z1, WALK, ' opacity="0.55"') -- the walk carried across, level
rect(PA.DRIVE.x0, PA.DRIVE.x1, -451, -447, ASPHALT, ' opacity="0.35"') -- the bike lane dashed across the mouth
R(PA.PLAZA_RAMP, "#8d9094")
R(PA.HATCH_RAMP, "#9aa3ad")
R(PA.WALK, WALK)
R(PA.SIDE_W, WALK)
R(PA.PLAZA, "url(#setts)")
R(PA.SIDE_E, "#bfcfae")
-- beds: the sign bed (granite sign, maple, grasses), the frontage bed (clipped hedging, grasses)
R(PA.SIGN_BED, MULCH)
R(PA.FRONT_BED, MULCH)
R(PA.LANE_BED, MULCH)
for x = 223, 261.5, 2 do circle(x, -458.6, 0.95, YEW) end
for x = 224, 261, 3 do circle(x, -457.0, 0.8, PLUME) end
for _, q in { { 210, -463 }, { 213, -464 }, { 217, -464 }, { 220, -463 }, { 210, -479 }, { 220, -479 }, { 214, -480 } } do circle(q[1], q[2], 0.9, PLUME) end
for z = -522, -508, 3 do circle(283, z, 0.8, PLUME) end
R(PA.SIGN, CHAR)
label(215, -455.3, "monument sign", 6.5, "700", CHAR)
circle(PA.MAPLE[1], PA.MAPLE[2], 6, MAPLE, ' opacity="0.55"')
label(PA.MAPLE[1], PA.MAPLE[2], "maple", 7, "700", "#FFFFFF")
-- space lines
for _, x in { 222, 232, 242, 252, 262 } do line(x, PA.SHOW.z0, x, PA.SHOW.z1, "#ffffff", 0.8) end
for _, x in { 222, 231, 240, 249, 258, 267, 276 } do line(x, PA.CUST_Z[1], x, PA.CUST_Z[2], "#ffffff", 0.8) end
-- the cars on show (nose first, facing the street) and the customers' cars
for k, x in PA.SHOW_X do car(x, PA.SHOW.z1 - PA.SHOW_FRONT - 8, 90, 16, 7.2, PAINTS[(k - 1) % #PAINTS + 1]) end
car(244.5, -514.6, 270, 15.6, 6.6, "#e8e8e4")
car(271.5, -514.6, 270, 15.6, 6.6, "#e8e8e4")
label(278.5, -512, "♿", 11, "700", "#1f4f90")
-- the plaza: the turntable podium (a car on it), the planters
local TT = PA.TURNTABLE
circle(TT[1], TT[2], TT[3], "#f3f1ec", ' stroke="#9aa0a6" stroke-width="1.6"')
circle(TT[1], TT[2], TT[3] - 0.6, "none", ' stroke="#E9D9A8" stroke-width="1.2"')
car(TT[1], TT[2], 200, 16.4, 7.0, PAINTS[1])
label(273.5, TT[2], "turntable podium", 7, "700", CHAR)
label(PA.AISLE.x0 + 38, (PA.AISLE.z0 + PA.AISLE.z1) / 2, "aisle (two-way) ↔", 8.5, "700", "#FFFFFF")
label(242, -480.2, "4 on show, facing the street", 7, "700", "#FFFFFF")
label(249, -526.8, "customer spaces", 7, "700", INK)
label(215, -512, "ramp", 7.5, "700", "#FFFFFF")
label(215, -508.5, "(staff)", 6.5, "600", "#FFFFFF")
label(206, -515, "walk", 7.5, "700", INK, -90)
label(225, -545, "display plaza", 8, "800", "#6b5a3e")
label(273.5, -470, "lane", 8, "700", "#FFFFFF", -90)
-- the light poles
for _, q in { { 221.2, -481.2 }, { 283, -509 } } do circle(q[1], q[2], 0.7, "#5c6166") end
-- the showroom: the travertine end, the glass, the roof blade's overhang (dashed)
R(PA.SHOWROOM, "#f7f6f3", ' stroke="#8f9297" stroke-width="1.2"')
rect(PA.TRAVERTINE[1], PA.TRAVERTINE[2], PA.SHOWROOM.z0, PA.SHOWROOM.z1, "url(#trav)")
rect(PA.TRAVERTINE[2], PA.SHOWROOM.x1, -553.6, -552.6, GLASS, string.format(' stroke="%s" stroke-width="0.8"', CHAR))
rect(PA.CAR_DOOR[1], PA.CAR_DOOR[2], -553.8, -552.4, "#e6f2f7", string.format(' stroke="%s" stroke-width="1.2"', CHAR))
rect(PA.DOORS[1], PA.DOORS[2], -553.8, -552.4, "#e6f2f7", string.format(' stroke="%s" stroke-width="1.2"', CHAR))
rect(211.4, 212.6, PA.SIDE_DOOR[1], PA.SIDE_DOOR[2], "#e6f2f7", string.format(' stroke="%s" stroke-width="1"', CHAR))
rect(209, 282, -598, -549, "none", ' stroke="#9aa0a6" stroke-width="1" stroke-dasharray="4 3"')
label(252, -585, "SHOWROOM", 9, "800", CHAR)
label(220, -572, "lounge", 7.5, "700", "#6b5a3e")
label(234, -556, "vehicle door", 6.5, "700", CHAR)
label(273, -556, "doors", 6.5, "700", CHAR)
-- the flow
arrow({ { 278, -440 }, { 278, -490 }, { 228, -490 }, { 215, -500 }, { 215, -530 } }, "#8a6d3b")
arrow({ { 267, -500 }, { 267, -470 }, { 267, -442 } }, "#8a6d3b")
label(254, -497, "in · out", 7.5, "700", "#FFFFFF")
-- the people's walks
add(string.format('<polyline points="%s,%s %s,%s %s,%s" fill="none" stroke="#1f4f90" stroke-width="2.2" marker-end="url(#ahn)"/>', f1(px(206)), f1(py(-453.5)), f1(px(206)), f1(py(-560)), f1(px(210.6)), f1(py(-564))))
add(string.format('<polyline points="%s,%s %s,%s" fill="none" stroke="#1f4f90" stroke-width="2.2" marker-end="url(#ahn)"/>', f1(px(278.5)), f1(py(-520)), f1(px(275)), f1(py(-552))))
-- scale bar and north
line(212, -403, 232, -403, INK, 2)
label(222, -406.5, "20 studs", 8, "600", INK)
add(string.format('<text x="%s" y="%s" font-size="12" font-weight="800" fill="%s">N ↑</text>', f1(px(258)), f1(py(-401)), INK))

-- from Gateway Drive (looking north: west on the left), 7.6 px a stud
local EX, EY, E = 420, 318, 7.6
local function ex(x: number): number return EX + (x - 204) * E end
local function ey(h: number): number return EY - h * E end
local function erect(x0: number, x1: number, h0: number, h1: number, fill: string, extra: string?)
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"%s/>', f1(ex(x0)), f1(ey(h1)), f1((x1 - x0) * E), f1((h1 - h0) * E), fill, extra or ""))
end
local function etext(x: number, h: number, text: string, size: number, fill: string, weight: string?, extra: string?)
	add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" fill="%s" font-weight="%s"%s>%s</text>', f1(ex(x)), f1(ey(h)), tostring(size), fill, weight or "800", extra or "", text))
end
add(string.format('<text x="%d" y="%d" font-size="13" font-weight="800" fill="%s">From Gateway Drive: the granite sign, the cars on show, the glass showroom under its floating roof</text>', EX, 88, INK))
erect(204, 285, -0.8, 0, "#b9bcc0")
-- the showroom, about 100 behind the street: travertine end, full-height glass, the white roof blade
erect(212, 228, 0, 21, "url(#trav)")
etext(220, 15.5, "PREMIER", 15, "#7d8086", "300", ' letter-spacing="1"')
erect(228, 279, 0.8, 21, GLASS, string.format(' stroke="%s" stroke-width="2"', CHAR))
for x = 228 + 51 / 6, 278, 51 / 6 do add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1.6"/>', f1(ex(x)), f1(ey(0.8)), f1(ex(x)), f1(ey(21)), CHAR)) end
erect(PA.CAR_DOOR[1], PA.CAR_DOOR[2], 0.8, 10.8, "#cfe3ec", string.format(' stroke="%s" stroke-width="2"', CHAR))
erect(PA.DOORS[1], PA.DOORS[2], 0.8, 8.8, "#cfe3ec", string.format(' stroke="%s" stroke-width="2"', CHAR))
erect(209, 282, 21, 23, WHITE, ' stroke="#b5b8bc" stroke-width="1"')
erect(228, 279, 21, 21.6, CHAR)
-- the cars inside (on their lit plinths) and on the turntable, seen through the glass
local function sideCar(x0: number, len: number, fill: string, tall: number, base: number?)
	local b = base or 0
	local x1 = x0 + len
	add(string.format('<path d="M %s %s L %s %s Q %s %s %s %s L %s %s Q %s %s %s %s L %s %s Z" fill="%s" stroke="#444" stroke-width="1"/>',
		f1(ex(x0)), f1(ey(b + 0.9)), f1(ex(x0)), f1(ey(b + tall * 0.55)), f1(ex(x0 + len * 0.28)), f1(ey(b + tall * 0.62)), f1(ex(x0 + len * 0.36)), f1(ey(b + tall)),
		f1(ex(x1 - len * 0.3)), f1(ey(b + tall)), f1(ex(x1 - len * 0.12)), f1(ey(b + tall * 0.62)), f1(ex(x1)), f1(ey(b + tall * 0.52)), f1(ex(x1)), f1(ey(b + 0.9)), fill))
	for _, w in { x0 + len * 0.2, x1 - len * 0.2 } do add(string.format('<circle cx="%s" cy="%s" r="%s" fill="#2a2a2a"/>', f1(ex(w)), f1(ey(b + 1.15)), f1(1.15 * E))) end
end
erect(243, 253, 0.8, 1.4, "#f3f1ec") erect(257, 267, 0.8, 1.4, "#f3f1ec")
add(string.format('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="#E9E6E1" stroke="#9aa0a6" stroke-width="1"/>', f1(ex(PA.TURNTABLE[1])), f1(ey(1.2)), f1(10 * E), f1(0.9 * E)))
sideCar(244.6, 16.4, PAINTS[1], 4.7, 1.2)
-- the cars on show along Gateway Drive face the street: seen nose on, so drawn as fronts
for k, x in PA.SHOW_X do
	local fill = PAINTS[(k - 1) % #PAINTS + 1]
	erect(x - 3.4, x + 3.4, 0.9, 3.6, fill, ' rx="5" stroke="#444" stroke-width="1"')
	erect(x - 2.6, x + 2.6, 3.4, 4.9, fill, ' rx="6" stroke="#444" stroke-width="1"')
	erect(x - 2.2, x + 2.2, 3.6, 4.6, "#cfe0ea")
	erect(x - 3.1, x - 2.0, 2.4, 2.9, "#f5f1d8") erect(x + 2.0, x + 3.1, 2.4, 2.9, "#f5f1d8")
	for _, w in { x - 2.9, x + 2.9 } do erect(w - 0.45, w + 0.45, 0, 1.4, "#2a2a2a") end
end
-- the granite monument sign, the maple behind it, the grasses and clipped hedging
erect(PA.MAPLE[1] - 0.35, PA.MAPLE[1] + 0.35, 0, 3, "#4a3a2e")
add(string.format('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s"/>', f1(ex(PA.MAPLE[1])), f1(ey(6.4)), f1(6 * E), f1(4.2 * E), MAPLE))
erect(PA.SIGN.x0, PA.SIGN.x1, 0, 4.4, CHAR)
etext(215, 2.9, "PREMIER", 15, "#ffffff", "300", ' letter-spacing="2"')
etext(215, 1.4, "AUTOMOTIVE", 9.5, STONE, "400", ' letter-spacing="1.5"')
for x = 222.5, 262, 2 do add(string.format('<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s"/>', f1(ex(x)), f1(ey(0.7)), f1(1.1 * E), f1(0.75 * E), YEW)) end
for x = 223.5, 262, 3 do add(string.format('<path d="M %s %s Q %s %s %s %s Q %s %s %s %s Z" fill="%s" opacity="0.9"/>', f1(ex(x - 0.9)), f1(ey(0.3)), f1(ex(x - 0.6)), f1(ey(2.6)), f1(ex(x)), f1(ey(3.0)), f1(ex(x + 0.6)), f1(ey(2.6)), f1(ex(x + 0.9)), f1(ey(0.3)), PLUME)) end
-- colours
local sw = { { CHAR, "charcoal frame, granite sign" }, { TRAV, "travertine end wall" }, { STONE, "stone grey" }, { WHITE, "the white roof blade" } }
for i, s in sw do
	add(string.format('<rect x="%d" y="334" width="22" height="14" rx="2" fill="%s" stroke="#888" stroke-width="0.6"/>', EX + (i - 1) * 170, s[1]))
	add(string.format('<text x="%d" y="345" font-size="11" fill="#333">%s</text>', EX + (i - 1) * 170 + 28, s[2]))
end

-- the showroom's rooms, 6.2 px a stud
local BX, BY, B = 420, 392, 6.2
local function bx(x: number): number return BX + (x - 212) * B end
local function by(z: number): number return BY + (z - (-597)) * B end
local function brect(x0: number, x1: number, z0: number, z1: number, fill: string, extra: string?)
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"%s/>', f1(bx(x0)), f1(by(z0)), f1((x1 - x0) * B), f1((z1 - z0) * B), fill, extra or ""))
end
local function btext(x: number, z: number, text: string, size: number?, weight: string?, fill: string?)
	add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" fill="%s" font-weight="%s">%s</text>', f1(bx(x)), f1(by(z)), tostring(size or 9), fill or "#333", weight or "600", text))
end
add(string.format('<text x="%d" y="%d" font-size="13" font-weight="800" fill="%s">Inside the showroom (67 × 44): polished stone floor, lit displays, the lounge, the sales and finance areas</text>', BX, BY - 14, INK))
brect(212, 279, -597, -553, "#f4f3f0", ' stroke="#8f9297" stroke-width="2"')
brect(212, 228, -585, -553, "#efe6d6")
for _, r in { { 212, 224, "staff" }, { 224, 231, "WC ♿" }, { 231, 238, "WC ♿" }, { 238, 248, "finance" }, { 248, 258, "finance" }, { 258, 268, "manager" }, { 268, 279, "keys, parts" } } do
	brect(r[1], r[2], -597, -585, "#e9e7e2", ' stroke="#b9bcc0" stroke-width="1"')
	btext((r[1] + r[2]) / 2, -591, r[3], 8.5)
end
-- the lounge (travertine end): sofas, armchairs, the coffee bar; its side door off the walk
brect(213, 227, -584.5, -582.5, "#b88a5a") btext(220, -581.2, "coffee bar", 7.5)
brect(214, 222, -574, -571.5, "#8c8f94") brect(214, 216.5, -571.5, -566, "#8c8f94")
brect(219, 225, -567, -564, "#d9cbb0", ' stroke="#b5a688" stroke-width="0.8"')
btext(220, -560, "the lounge", 9, "800", "#6b5a3e")
brect(211.6, 212.4, PA.SIDE_DOOR[1], PA.SIDE_DOOR[2], "#d8eef8", string.format(' stroke="%s" stroke-width="1.2"', CHAR))
btext(209.6, -564, "side door", 7, "700", CHAR)
-- the handover bay inside the vehicle door, the two lit plinths, the sales desks, reception
brect(PA.CAR_DOOR[1], PA.CAR_DOOR[2], -575, -553.6, "#e5eef3", ' stroke="#7aa0b4" stroke-dasharray="3 2"')
btext(234, -579, "handover bay", 7.5, "700", "#3c6b80")
for _, x in { 248, 262 } do
	brect(x - 5, x + 5, -576, -556, "#fbfaf7", ' stroke="#E9C46A" stroke-width="1.6"')
	btext(x, -566, "lit plinth", 7.5, "700", "#8a6d3b")
end
for i, x in { 245, 256, 267 } do
	brect(x - 2.5, x + 2.5, -583.5, -581.5, "#c5d3da", ' stroke="#8fa3ad" stroke-width="0.8"')
	btext(x, -580.2, "desk " .. i, 7)
end
brect(272.5, 277.5, -569, -567, CHAR) btext(275, -571, "reception", 7.5, "700", CHAR)
brect(PA.CAR_DOOR[1], PA.CAR_DOOR[2], -553.6, -552.4, "#d8eef8", string.format(' stroke="%s" stroke-width="1.2"', CHAR))
brect(PA.DOORS[1], PA.DOORS[2], -553.6, -552.4, "#d8eef8", string.format(' stroke="%s" stroke-width="1.2"', CHAR))
btext(234, -550.8, "vehicle door", 7.5, "700", CHAR)
btext(274.5, -550.8, "doors", 7.5, "700", CHAR)

-- the notes
local notes = {
	{ "The lot (checked with the sedan and the premium SUV, every other space full)", true },
	{ "• One two-way driveway (20) at the lot's east end, a 23-wide lane behind it; the sidewalk carried across level.", false },
	{ "• 4 cars on show along Gateway Drive in 10 × 22 spaces, driven in nose first so they face the street; out with one reverse.", false },
	{ "• 6 customer spaces (one accessible, nearest the main doors), nose in to the plaza's kerb; one reverse out.", false },
	{ "• The display plaza: stone setts, level with the walk; the turntable podium; staff cars up the ramp at the aisle's west end only.", false },
	{ "• People on foot: the walk (4 wide) up the west edge to the lounge's side door and the plaza; no lane to cross.", false },
	{ "CHECKS_LINE", false },
	{ "The showroom (as the concept: 67 × 44, travertine end, full-height glass, the floating white roof blade)", true },
	{ "• Lounge, coffee bar; the handover bay; two cars on lit plinths; 3 sales desks; reception; 2 finance offices, the manager,", false },
	{ "   keys and parts, 2 accessible restrooms and the staff room. Cars and SUVs only, as at Economy Motors.", false },
	{ "Reused: desks, chairs, computers, the coffee bar and lounge seats, restroom pieces, lockers, flood poles; cars from the library.", true },
	{ "New for the library (from parts): the turntable podium and the lit display plinth. 16 lights, none casting shadows.", false },
}
local y = 702
for _, n2 in notes do
	add(string.format('<text x="%d" y="%d" font-size="%s" fill="%s" font-weight="%s">%s</text>', BX, y, if n2[2] then "12" else "11", if n2[2] then INK else "#333", if n2[2] then "800" else "400", n2[1]))
	y += if n2[2] then 17 else 14.5
end
add("</svg>")
local CHECKS = require("@lune/process").args[1] or "• Checked: in and out forwards either way; every space, the turntable and the vehicle door."
local svg = table.concat(out, "\n") .. "\n"
svg = svg:gsub("CHECKS_LINE", (CHECKS:gsub("%%", "%%%%")))
local path = "../../docs/world/westbridge/27-premier-automotive-proposal.svg"
fs.writeFile(path, svg)
print("[premier-proposal] wrote " .. path)
