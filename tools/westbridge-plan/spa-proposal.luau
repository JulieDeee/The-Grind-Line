--!strict
-- (Milestone 12.4) Precision Auto Spa, the design proposal picture (25): the overhead layout from
-- motor-row-plan.luau's SPA (checked by motor-row-spa.luau), and the approved concept's look (picture
-- 23): the studio from Loop East and the tunnel's entrance from the pay lanes. Planning only.
-- Run (from tools/westbridge-plan): lune run spa-proposal  (writes
-- docs/world/westbridge/25-precision-auto-spa-proposal.svg)
local fs = require("@lune/fs")
local P = require("./motor-row-plan")
local SP = P.SPA

local WHITE, TEAL, MIST, CHAR, GLASS, GLOW = "#FFFFFF", "#1AA3A3", "#DDE3E6", "#2F3236", "#9fd3dc", "#4FD3E8"
local ASPHALT, WALK, GRASS, GRAVEL, INK, BLUE = "#7c7f83", "#d9d6cf", "#9BC277", "#EDEDE8", "#1d1d1d", "#3f6fb0"
local out: { string } = {}
local function add(s: string) table.insert(out, s) end
local function f1(n: number): string return string.format("%.1f", n) end

-- the plan: north up, 3.6 px a stud
local X0, Z0, K = 563, -575, 3.6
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
	add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="middle" dominant-baseline="central" fill="%s" font-weight="%s" stroke="%s" stroke-width="2.2" paint-order="stroke"%s>%s</text>', f1(px(x)), f1(py(z)), tostring(size or 9), fill or INK, weight or "600", if fill == WHITE then "#3a3d41" else "#ffffff", t, text))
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
-- a car at (cx, cz) heading h (degrees: 0 east, 90 south), length l, width w
local function car(cx: number, cz: number, h: number, l: number, w: number, fill: string)
	local c, s = math.cos(math.rad(h)), math.sin(math.rad(h))
	local pts = {}
	for _, q in { { l / 2, w / 2 }, { l / 2, -w / 2 }, { -l / 2, -w / 2 }, { -l / 2, w / 2 } } do
		table.insert(pts, { cx + c * q[1] - s * q[2], cz + s * q[1] + c * q[2] })
	end
	poly(pts, fill, ' stroke="#555" stroke-width="0.8"')
end

add('<svg xmlns="http://www.w3.org/2000/svg" width="1240" height="800" viewBox="0 0 1240 800" font-family="Segoe UI, Arial, sans-serif">')
add('<defs><marker id="ah" markerWidth="8" markerHeight="8" refX="6" refY="4" orient="auto"><path d="M0,0 L8,4 L0,8 Z" fill="#1AA3A3"/></marker>')
add('<pattern id="hatch" width="5" height="5" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="5" height="5" fill="#7C7D81"/><path d="M0,0 V5" stroke="#5B8BD6" stroke-width="1.6"/></pattern></defs>')
add('<rect width="1240" height="800" fill="#ffffff"/>')
add('<text x="24" y="30" font-size="20" font-weight="800" fill="#1d1d1d">Precision Auto Spa: the design proposal (for your approval)</text>')
add('<text x="24" y="50" font-size="12" fill="#555">Lot 5, 99 × 104, east of Loop East. The approved concept drawn to size and checked with the library\'s cars. Customers drive one way, forwards all the way. North is up.</text>')

-- surroundings
rect(563, 700, -575, -445, "#eef0ea")
rect(599, 698, -575, -566, "#cfd3d6") -- Commercial Motors
label(648, -570.5, "Westbridge Commercial Motors", 8.5, "600", INK)
rect(599, 698, -566.5, -565.5, "#4f7a3a")
rect(572, 594, -575, -451, "#5f6266") -- Loop East
line(583, -575, 583, -451, "#ffffff", 1, ' stroke-dasharray="8 6"')
rect(567, 572, -575, -451, WALK)
rect(594, 599, -575, -451, WALK)
rect(563, 594, -451, -445, "#5f6266") -- Gateway Drive's end
rect(599, 698, -456, -451, "#ffffff", ' stroke="#999" stroke-width="1" stroke-dasharray="5 4"')
label(648, -453.5, "the Eastgate Connector's walk (later)", 8, "600", "#777")
label(577.5, -505, "Loop East", 11, "700", WHITE, -90)
-- the lot: planting, then the paving
R(SP.LOT, GRASS)
for _, r in { SP.PAY, SP.TURN, SP.TUNNEL_IN, SP.EXIT, SP.AISLE, SP.OUTLANE, SP.VAC_AREA } do R(r, ASPHALT) end
R(SP.IN, ASPHALT)
R(SP.OUT, ASPHALT)
rect(SP.IN.x0, SP.IN.x1, SP.IN.z0, SP.IN.z1, WALK, ' opacity="0.55"') -- the walk carried across, level
rect(SP.OUT.x0, SP.OUT.x1, SP.OUT.z0, SP.OUT.z1, WALK, ' opacity="0.55"')
R(SP.WALK_IN, WALK)
R(SP.FRONT_WALK, WALK)
R(SP.BED, GRAVEL)
R(SP.SOUTH_BED, GRAVEL)
R(SP.SIDE, GRAVEL)
rect(SP.TUNNEL.x1, 698, SP.TUNNEL.z0, SP.TUNNEL.z1, GRAVEL)
rect(599, 698, -456.3, -456, "#4f7a3a")
-- the corner: white gravel, grasses and the birch grove
R(SP.CORNER, GRAVEL)
for _, t in { { 605, -466 }, { 612.5, -461 }, { 606, -459 }, { 614.5, -467.5 }, { 601.5, -462.5 } } do
	add(string.format('<circle cx="%s" cy="%s" r="%s" fill="#8DB36A" fill-opacity="0.85" stroke="#ffffff" stroke-width="1.2"/>', f1(px(t[1])), f1(py(t[2])), f1(3.3 * K)))
end
label(609.5, -463.5, "birch grove", 8, "700", WHITE)
-- the pay lanes: the islands, the pay stations, the canopy, the lane line
R(SP.KIOSK1, "#c9c5bb")
R(SP.ISLAND2, "#c9c5bb")
line(599.5, (SP.LANE1_Z + SP.LANE2_Z) / 2, SP.ISLAND2.x0, (SP.LANE1_Z + SP.LANE2_Z) / 2, "#ffffff", 1, ' stroke-dasharray="4 3"')
for i, x in SP.KIOSK_X do
	local z = if i == 1 then -559.3 else -547.5
	rect(x - 1, x + 1, z - 0.7, z + 0.7, TEAL)
end
R(SP.CANOPY, TEAL, ' fill-opacity="0.18" stroke="#1AA3A3" stroke-width="1.5"')
label(636, -556.2, "pay 1", 8, "700", WHITE)
label(636, -544.2, "pay 2", 8, "700", WHITE)
label(613, -553.5, "lane 1", 8, "600", WHITE)
label(613, -541.5, "lane 2", 8, "600", WHITE)
-- the tunnel
R(SP.TUNNEL, WHITE, ' stroke="#9aa6ab" stroke-width="1"')
R(SP.TUNNEL_IN, MIST)
rect(SP.TUNNEL_IN.x0, SP.TUNNEL_IN.x1, SP.TUNNEL.z0, SP.CONVEYOR[1] - 9, "#e8f6f8") -- the loading area
line(SP.TUNNEL_X - 2.6, SP.CONVEYOR[1] - 1, SP.TUNNEL_X - 2.6, SP.CONVEYOR[2] + 1, CHAR, 1.6)
for z = SP.CONVEYOR[1] + 4, SP.CONVEYOR[2] - 2, 7 do rect(SP.TUNNEL_IN.x0 + 0.6, SP.TUNNEL_IN.x1 - 0.6, z, z + 0.9, TEAL, ' fill-opacity="0.55"') end
label(SP.TUNNEL_X + 2.5, -500, "EXPRESS WASH TUNNEL · 17 × 60", 8.5, "800", TEAL, 90)
label(SP.TUNNEL_X - 4, -524, "loading", 7.5, "600", "#3c6b73", 90)
label(SP.TUNNEL_X, -479.5, "dryers", 7.5, "600", "#3c6b73")
-- the studio
local ST = SP.STUDIO
R(ST, WHITE, ' stroke="#9aa6ab" stroke-width="1"')
rect(ST.x0 + 0.6, ST.x1 - 0.6, SP.OFFICE_Z[1] + 0.6, SP.OFFICE_Z[2], "#f1f5f6")
rect(ST.x0 + 0.6, 666, SP.OFFICE_Z[2] + 0.4, ST.z1 - 0.6, "#eef0f0")
rect(666.4, ST.x1 - 0.6, SP.OFFICE_Z[2] + 0.4, ST.z1 - 0.6, "#e3e7e8")
for _, z in { -508.5, -493.5 } do line(ST.x0 + 0.6, z, 666, z, "#c8d0d4", 0.8, ' stroke-dasharray="3 3"') end
line(666.2, SP.OFFICE_Z[2], 666.2, ST.z1, "#9aa6ab", 1)
for _, x in { 656, 662 } do line(x, SP.OFFICE_Z[1], x, SP.OFFICE_Z[2], "#9aa6ab", 1) end
line(ST.x0, SP.OFFICE_Z[2], ST.x1, SP.OFFICE_Z[2], "#9aa6ab", 1)
label(647, -530.5, "reception", 7.5)
label(647, -527, "&amp; lounge", 7.5)
label(659, -529, "WC", 7.5)
label(668, -529, "staff", 7.5)
local DW = SP.DETAIL_DOOR_W / 2
for k, zc in SP.DETAIL_DOORS do
	rect(ST.x0 - 0.5, ST.x0 + 0.6, zc - DW, zc + DW, TEAL)
	label(652, zc, "DETAIL BAY " .. k, 8.5, "800", TEAL)
end
label(670.2, -511, "supplies", 7, "600", "#555", 90)
label(670.2, -489, "wash plant", 7, "600", "#555", 90)
rect(ST.x0 - 0.5, ST.x0 + 0.6, -531.5, -528.5, GLASS) -- the customers' door
-- the vacuum stalls (angled 60), the first accessible with its hatched aisle
for i, z in SP.VAC do
	car(SP.VAC_X, z, 210, 16.2, 7.2, if i == 1 then "#c9d8ef" else "#f2f2ee")
	add(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s"/>', f1(px(601.8)), f1(py(z - 5.6)), f1(1.1 * K), TEAL))
end
label(SP.VAC_X, SP.VAC[1], "♿", 13, "700", "#1f4f90")
do -- the accessible stall's aisle, beside it on the south
	local z = SP.VAC[1] + 7.6
	local c, s = math.cos(math.rad(210)), math.sin(math.rad(210))
	local pts = {}
	for _, q in { { 8.1, 2.5 }, { 8.1, -2.5 }, { -8.1, -2.5 }, { -8.1, 2.5 } } do table.insert(pts, { SP.VAC_X + c * q[1] - s * q[2], z + s * q[1] + c * q[2] }) end
	poly(pts, "url(#hatch)")
end
label(609.5, -476.5, "vacuums", 8.5, "700", WHITE)
-- the flow
arrow({ { 586, -470 }, { 588.5, -540 }, { 600, -548 }, { 625, -548 } }, TEAL)
arrow({ { 652, -553.5 }, { 672, -549 }, { 684, -541 }, { 685.5, -530 } }, TEAL)
arrow({ { 685.5, -486 }, { 680, -469 }, { 660, -466 }, { 638, -466 } }, TEAL)
arrow({ { 634, -467 }, { 627, -480 }, { 627, -515 }, { 620, -526 }, { 601, -526 } }, TEAL)
arrow({ { 597, -526 }, { 586, -528 }, { 586, -560 } }, TEAL)
label(663, -462, "exit lane →", 8.5, "700", WHITE)
label(627, -500, "aisle ↑", 8.5, "700", WHITE, -90)
label(615, -526, "out", 8.5, "700", WHITE)
label(603, -548, "in", 8.5, "700", WHITE)
-- scale bar and north
line(640, -449, 660, -449, INK, 2)
label(650, -447, "20 studs", 8, "600", INK)
add(string.format('<text x="%s" y="%s" font-size="12" font-weight="800" fill="%s">N ↑</text>', f1(px(684)), f1(py(-447)), INK))

-- the studio and tunnel from Loop East (looking east: north on the left), 5 px a stud
local EX, EY, E = 540, 250, 5.0
local function ex(z: number): number return EX + (z - (-562)) * E end
local function ey(h: number): number return EY - h * E end
local function erect(z0: number, z1: number, h0: number, h1: number, fill: string, extra: string?)
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"%s/>', f1(ex(z0)), f1(ey(h1)), f1((z1 - z0) * E), f1((h1 - h0) * E), fill, extra or ""))
end
add(string.format('<text x="%d" y="%d" font-size="13" font-weight="800" fill="%s">From Loop East: the pay canopy, the detailing studio, the tunnel behind</text>', EX, 90, INK))
erect(-562, -454, -0.6, 0, "#b9bcc0")
-- the tunnel beyond (60 long, 15 high, a shallow curved roof)
erect(SP.TUNNEL.z0, SP.TUNNEL.z1, 0, 17, "#eef3f5", ' stroke="#c8d0d4" stroke-width="1"')
add(string.format('<path d="M %s %s Q %s %s %s %s Z" fill="#eef3f5" stroke="#c8d0d4" stroke-width="1"/>', f1(ex(SP.TUNNEL.z0)), f1(ey(17)), f1(ex((SP.TUNNEL.z0 + SP.TUNNEL.z1) / 2)), f1(ey(23)), f1(ex(SP.TUNNEL.z1)), f1(ey(17))))
for z = SP.TUNNEL.z0 + 3, SP.TUNNEL.z1 - 6, 7 do erect(z, z + 4.5, 15, 16.4, GLOW, ' opacity="0.8"') end
-- the studio: white walls, a teal glass band, a curved roof; three glazed bay doors and the
-- glazed reception at the north end
erect(ST.z0, ST.z1, 0, 14, WHITE, ' stroke="#c8d0d4" stroke-width="1"')
add(string.format('<path d="M %s %s Q %s %s %s %s Z" fill="#FFFFFF" stroke="#c8d0d4" stroke-width="1"/>', f1(ex(ST.z0 - 1.5)), f1(ey(14)), f1(ex((ST.z0 + ST.z1) / 2)), f1(ey(21)), f1(ex(ST.z1 + 1.5)), f1(ey(14))))
erect(ST.z0, ST.z1, 10.8, 12.6, TEAL)
for _, zc in SP.DETAIL_DOORS do
	erect(zc - DW, zc + DW, 0, 10, GLASS, string.format(' stroke="%s" stroke-width="2"', CHAR))
	for h = 2.5, 7.5, 2.5 do add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="0.8"/>', f1(ex(zc - DW)), f1(ey(h)), f1(ex(zc + DW)), f1(ey(h)), CHAR)) end
end
erect(SP.OFFICE_Z[1] + 1, SP.OFFICE_Z[2] - 1, 0.8, 10, GLASS, string.format(' stroke="%s" stroke-width="2"', CHAR))
erect(-531.5, -528.5, 0, 8.4, "#bfe3ea", string.format(' stroke="%s" stroke-width="2"', CHAR))
add(string.format('<text x="%s" y="%s" font-size="17" text-anchor="middle" dominant-baseline="central" fill="%s" font-weight="800" letter-spacing="1.5">PRECISION AUTO SPA</text>', f1(ex(-504)), f1(ey(16.2)), TEAL))
add(string.format('<path d="M %s %s Q %s %s %s %s Q %s %s %s %s Z" fill="%s"/>', f1(ex(-526.5)), f1(ey(17.9)), f1(ex(-525.3)), f1(ey(15.5)), f1(ex(-526.5)), f1(ey(14.9)), f1(ex(-527.7)), f1(ey(15.5)), f1(ex(-526.5)), f1(ey(17.9)), TEAL))
-- the pay canopy at the north end, in front (its teal fascia), the pay stations under it
erect(-560, -536.5, 11.5, 13, TEAL)
erect(-559.6, -558.9, 0, 11.5, CHAR)
erect(-537.2, -536.6, 0, 11.5, CHAR)
for _, z in { -559.3, -547.5 } do erect(z - 0.7, z + 0.7, 0, 5, CHAR) erect(z - 0.6, z + 0.6, 3.2, 4.6, GLOW) end
add(string.format('<text x="%s" y="%s" font-size="8" text-anchor="middle" fill="%s" font-weight="800">PAY HERE</text>', f1(ex(-548.2)), f1(ey(13.9)), TEAL))
-- the birches on the corner
for _, z in { -466, -461, -459 } do
	erect(z - 0.3, z + 0.3, 0, 9, "#f4f4f0", ' stroke="#888" stroke-width="0.6"')
	add(string.format('<circle cx="%s" cy="%s" r="%s" fill="#8DB36A" fill-opacity="0.8"/>', f1(ex(z)), f1(ey(13)), f1(4.2 * E)))
end
-- colours
local sw = { { WHITE, "white walls, curved roofs" }, { TEAL, "teal glass, signs, canopy" }, { MIST, "pale grey" }, { CHAR, "charcoal" } }
for i, s in sw do
	add(string.format('<rect x="%d" y="272" width="22" height="14" rx="2" fill="%s" stroke="#888" stroke-width="0.6"/>', EX + (i - 1) * 165, s[1]))
	add(string.format('<text x="%d" y="283" font-size="11" fill="#333">%s</text>', EX + (i - 1) * 165 + 28, s[2]))
end

-- the tunnel's entrance, from the pay lanes (looking south), 5 px a stud
local TX, TY, TK = 560, 520, 9
local function tx(x: number): number return TX + (x - SP.TUNNEL.x0) * TK end
local function ty(h: number): number return TY - h * TK end
add(string.format('<text x="%d" y="%d" font-size="13" font-weight="800" fill="%s">The tunnel\'s entrance, from the pay lanes</text>', EX, 318, INK))
add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="#eef3f5" stroke="#c8d0d4"/>', f1(tx(SP.TUNNEL.x0)), f1(ty(17)), f1((SP.TUNNEL.x1 - SP.TUNNEL.x0) * TK), f1(17 * TK)))
add(string.format('<path d="M %s %s Q %s %s %s %s Z" fill="#eef3f5" stroke="#c8d0d4"/>', f1(tx(SP.TUNNEL.x0)), f1(ty(17)), f1(tx((SP.TUNNEL.x0 + SP.TUNNEL.x1) / 2)), f1(ty(21)), f1(tx(SP.TUNNEL.x1)), f1(ty(17))))
add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"/>', f1(tx(SP.TUNNEL.x0)), f1(ty(17)), f1((SP.TUNNEL.x1 - SP.TUNNEL.x0) * TK), f1(1.2 * TK), TEAL))
local a0, a1 = SP.TUNNEL_X - 7, SP.TUNNEL_X + 7
local arch = string.format("M %s %s L %s %s Q %s %s %s %s L %s %s", f1(tx(a0)), f1(ty(0)), f1(tx(a0)), f1(ty(9)), f1(tx(SP.TUNNEL_X)), f1(ty(13.5)), f1(tx(a1)), f1(ty(9)), f1(tx(a1)), f1(ty(0)))
add(string.format('<path d="%s Z" fill="#164a5c"/>', arch))
add(string.format('<path d="%s" fill="none" stroke="%s" stroke-width="5"/>', arch, GLOW))
add(string.format('<text x="%s" y="%s" font-size="15" text-anchor="middle" fill="%s" font-weight="800">EXPRESS WASH</text>', f1(tx(SP.TUNNEL_X)), f1(ty(14.4)), TEAL))
add(string.format('<text x="%s" y="%s" font-size="10" text-anchor="middle" fill="#555">the arch lit blue; opening 14 wide, 10 high at the sides; inside 17 wide</text>', f1(tx(SP.TUNNEL_X) + 140), f1(TY + 16)))
-- beside it: the pay station and a vacuum station, as they'll look
local function prop(x0: number, w: number, h: number, fill: string, top: number?)
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"/>', f1(x0), f1(TY - (top or h) * TK), f1(w * TK), f1(h * TK), fill))
end
local PX = tx(SP.TUNNEL.x1) + 60
prop(PX, 1.4, 5.2, CHAR) prop(PX + 0.15 * TK, 1.1, 1.6, GLOW, 4.4)
add(string.format('<text x="%s" y="%s" font-size="10" text-anchor="middle" fill="#555">pay station</text>', f1(PX + 0.7 * TK), f1(TY - 6 * TK)))
local VX = PX + 90
add(string.format('<path d="M %s %s L %s %s Q %s %s %s %s L %s %s" fill="none" stroke="%s" stroke-width="5"/>', f1(VX), f1(TY), f1(VX), f1(TY - 8 * TK), f1(VX + 3 * TK), f1(TY - 10.5 * TK), f1(VX + 6 * TK), f1(TY - 8 * TK), f1(VX + 6 * TK), f1(TY - 6.5 * TK), TEAL))
prop(VX - 0.9 * TK, 1.8, 3.2, CHAR)
add(string.format('<path d="M %s %s Q %s %s %s %s" fill="none" stroke="%s" stroke-width="2"/>', f1(VX + 6 * TK), f1(TY - 6.5 * TK), f1(VX + 7 * TK), f1(TY - 3 * TK), f1(VX + 5 * TK), f1(TY - 1.5 * TK), CHAR))
add(string.format('<text x="%s" y="%s" font-size="10" text-anchor="middle" fill="#555">vacuum station</text>', f1(VX + 3 * TK), f1(TY - 11.3 * TK)))

-- the notes
local notes = {
	{ "The flow (one way, forwards; checked with the sedan and the premium SUV)", true },
	{ "• In off Loop East (16 wide) to two pay lanes (10 and 10.5 wide), each pay station on the driver's side;", false },
	{ "   round the corner into the tunnel (60 long: the concept's 66 left no room to turn out);", false },
	{ "   out west along the south side, north up the aisle past 3 vacuum stalls (one accessible)", false },
	{ "   and the detailing bays, and out onto the Loop beside the way in.", false },
	{ "• Cars and SUVs only. A pickup can't turn into or out of the tunnel on a lot this size, and", false },
	{ "   the detailing bays are reached through it, so gameplay never sends a pickup here.", false },
	{ "The detailing studio (36 × 56, as approved)", true },
	{ "• Reception and lounge, an accessible restroom, the staff room at the north end; 3 bays", false },
	{ "   (15 × 28), glazed doors 12 × 10 on the aisle: staff back cars in, so they leave forwards;", false },
	{ "   supplies and the wash plant along the back.", false },
	{ "Ready for gameplay later (identified, not working)", true },
	{ "• Pay stations, tunnel loading, the wash, vacuums, detailing bays, reception, cashier.", false },
	{ "Reused: the library's workshop, office and restroom pieces; birches and the lighter grass.", true },
	{ "New for the library: the pay station, vacuum station and tunnel equipment. 16 lights, ~2,000 parts.", false },
}
local y = 568
for _, n in notes do
	add(string.format('<text x="%d" y="%d" font-size="%s" fill="%s" font-weight="%s">%s</text>', EX, y, if n[2] then "12" else "11", if n[2] then INK else "#333", if n[2] then "800" else "400", n[1]))
	y += if n[2] then 17 else 14.5
end
add("</svg>")
local path = "../../docs/world/westbridge/25-precision-auto-spa-proposal.svg"
fs.writeFile(path, table.concat(out, "\n") .. "\n")
print("[spa-proposal] wrote " .. path)
