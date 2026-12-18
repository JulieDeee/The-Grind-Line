--!strict
-- (Milestone 12.4) Westbridge Auto Service, the design proposal picture (24): the overhead layout
-- from motor-row-plan.luau's AS, and the front elevation (the approved concept, picture 23, at the
-- 10 x 10 bay doors). Planning only.
-- Run (from tools/westbridge-plan): lune run auto-service-proposal  (writes
-- docs/world/westbridge/24-auto-service-proposal.svg)
local fs = require("@lune/fs")
local P = require("./motor-row-plan")
local AS = P.AS

local BRICK, CREAM, GREEN, GLASS = "#9C4A35", "#F1E6CF", "#2F4F3A", "#A9C3D1"
local ASPHALT, WALK, GRASS, HEDGE, INK = "#7c7f83", "#d9d6cf", "#9BC277", "#4f7a3a", "#1d1d1d"
local out: { string } = {}
local function add(s: string) table.insert(out, s) end
local function f1(n: number): string return string.format("%.1f", n) end

-- the plan: north up, 3 px a stud
local X0, Z0, K = 196, -790, 3
local OX, OY = 30, 64
local function px(x: number): number return OX + (x - X0) * K end
local function py(z: number): number return OY + (z - Z0) * K end
local function rect(x0: number, x1: number, z0: number, z1: number, fill: string, extra: string?)
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"%s/>', f1(px(x0)), f1(py(z0)), f1((x1 - x0) * K), f1((z1 - z0) * K), fill, extra or ""))
end
local function line(x0: number, z0: number, x1: number, z1: number, stroke: string, w: number, extra: string?)
	add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="%s"%s/>', f1(px(x0)), f1(py(z0)), f1(px(x1)), f1(py(z1)), stroke, tostring(w), extra or ""))
end
local function label(x: number, z: number, text: string, size: number?, weight: string?, fill: string?, anchor: string?)
	add(string.format('<text x="%s" y="%s" font-size="%s" text-anchor="%s" dominant-baseline="central" fill="%s" font-weight="%s" stroke="%s" stroke-width="2.2" paint-order="stroke">%s</text>', f1(px(x)), f1(py(z)), tostring(size or 9), anchor or "middle", fill or INK, weight or "600", if fill == "#ffffff" then "#3a3d41" else "#ffffff", text))
end

add('<svg xmlns="http://www.w3.org/2000/svg" width="1160" height="760" viewBox="0 0 1160 760" font-family="Segoe UI, Arial, sans-serif">')
add('<rect width="1160" height="760" fill="#ffffff"/>')
add('<text x="30" y="30" font-size="20" font-weight="800" fill="#1d1d1d">Westbridge Auto Service: the design proposal (for your approval)</text>')
add('<text x="30" y="50" font-size="12" fill="#555">Lot 4, 81 × 146, on Commerce Way. The approved concept with the 10 × 10 bay doors: the building grows from 54 to 67 wide. North is up.</text>')

-- surroundings
rect(196, 292, -790, -786, "#e9ece6")
rect(196, 292, -786, -754, "#5f6266") -- Commerce Way
line(196, -770, 292, -770, "#ffffff", 1, ' stroke-dasharray="8 6"')
rect(196, 292, -754, -749, WALK) -- its south sidewalk
rect(196, 204, -749, -597, GRASS) -- the Commons
rect(200, 202.3, -749, -597, "#d8cdb6")
rect(204, 285, -749, -603, GRASS) -- the lot
rect(285, 292, -749, -597, "#cfd3d6") -- Collision & Recovery
rect(285, 289, -749, -686, WALK)
rect(289, 292, -700, -650, "#A4AAB1")
rect(204, 285, -603, -597, WALK) -- the walk from the Commons
-- paving
rect(AS.DRIVE.x0, AS.DRIVE.x1, -754, AS.STALL_Z[1], ASPHALT)
rect(AS.DRIVE.x0, AS.WALK.x0, AS.STALL_Z[1], AS.GATE_Z, ASPHALT)
rect(AS.YARD_DRIVE.x0, AS.YARD_DRIVE.x1, AS.YARD_DRIVE.z0, AS.YARD_DRIVE.z1, ASPHALT)
rect(AS.YARD.x0, AS.YARD.x1, AS.YARD.z0, AS.YARD.z1, ASPHALT)
-- the walk carried across the driveway (level), the bike lane dashed
rect(AS.DRIVE.x0, AS.DRIVE.x1, -754, -749, WALK, ' opacity="0.85"')
-- planting
rect(AS.FRONT_STRIP.x0, AS.FRONT_STRIP.x1, AS.FRONT_STRIP.z0, AS.FRONT_STRIP.z1, "#6f9a4f")
for x = 230, 274, 4 do add(string.format('<circle cx="%s" cy="%s" r="3" fill="%s"/>', f1(px(x)), f1(py(-747)), HEDGE)) end
rect(AS.WEST_HEDGE.x0, AS.WEST_HEDGE.x1, AS.WEST_HEDGE.z0, AS.WEST_HEDGE.z1, HEDGE)
rect(AS.EAST_HEDGE.x0, AS.EAST_HEDGE.x1, AS.EAST_HEDGE.z0, AS.EAST_HEDGE.z1, HEDGE)
rect(204, 285, -605, -603, HEDGE)
add(string.format('<circle cx="%s" cy="%s" r="22" fill="#a8452f" fill-opacity="0.75"/>', f1(px(229.5)), f1(py(-747))))
label(229.5, -747, "red maple", 8, "600", "#ffffff")
-- the walk to the office and the customer spaces
rect(AS.WALK.x0, AS.WALK.x1, AS.WALK.z0, AS.WALK.z1, WALK)
for _, x in AS.STALL_X do line(x, AS.STALL_Z[1], x, AS.STALL_Z[2], "#ffffff", 1.2) end
rect(AS.STALL_X[5], AS.STALL_X[6], AS.STALL_Z[1], AS.STALL_Z[2], "#3f6fb0", ' fill-opacity="0.35"')
label((AS.STALL_X[5] + AS.STALL_X[6]) / 2, -736, "♿", 14, "700", "#1f4f90")
for z = -744, -729, 3 do line(AS.HATCH.x0, z + 3, AS.HATCH.x1, z, "#ffffff", 1) end
rect(AS.HATCH.x1 - 1.2, AS.HATCH.x1, -740, -732, "#bcb8ae") -- the kerb ramp, beside the walk
for i = 1, 4 do label((AS.STALL_X[i] + AS.STALL_X[i + 1]) / 2, -736, tostring(i), 9, "700", "#ffffff") end
-- the building
local B = AS.BUILDING
rect(B.x0, B.x1, B.z0, B.z1, BRICK)
rect(B.x0 + 0.8, AS.OFFICE.x0, B.z0 + 0.8, AS.BAY_Z, "#ebe6de") -- the shop floor
rect(B.x0 + 0.8, AS.OFFICE.x0, AS.BAY_Z + 0.4, B.z1 - 0.8, "#e2ddd3") -- the back rooms
rect(AS.OFFICE.x0 + 0.4, B.x1 - 0.8, B.z0 + 0.8, B.z1 - 0.8, "#f3efe6") -- the office
for _, x in { 236, 252, 262 } do line(x, AS.BAY_Z + 0.4, x, B.z1 - 0.8, BRICK, 1.2) end
for _, z in { -677, -670, -662 } do line(AS.OFFICE.x0 + 0.4, z, B.x1 - 0.8, z, BRICK, 1.2) end
for k, bx in AS.BAYS do
	rect(bx - AS.DOOR_W / 2, bx + AS.DOOR_W / 2, B.z0 - 0.5, B.z0 + 0.8, GREEN)
	if k > 1 then line(bx - 5.6, B.z0 + 0.8, bx - 5.6, AS.BAY_Z - 4, "#b9b2a6", 0.8, ' stroke-dasharray="3 3"') end
	label(bx, B.z0 + 4, "BAY " .. k, 9, "800", GREEN)
end
local BAYJOB = { "quick service", "lift", "lift", "alignment", "tyres" }
for k, bx in AS.BAYS do label(bx, -679, BAYJOB[k], 8, "600", "#444") end
label(226, -657.5, "parts store", 8)
label(244, -657.5, "tyre store", 8)
label(257, -657.5, "fluids", 8)
label(267.6, -657.5, "tools, air", 8)
label(278.1, -686, "reception", 7.5)
label(278.1, -682.5, "&amp; waiting", 7.5)
label(278.1, -673.5, "restroom", 7.5)
label(278.1, -666, "manager", 7.5)
label(278.1, -654.5, "staff room", 7.5)
rect(278.8, 282.5, B.z0 - 0.4, B.z0 + 0.8, GLASS) -- the office door
-- the gate and the yard
line(AS.YARD_DRIVE.x0, AS.GATE_Z, AS.YARD_DRIVE.x0 + 0.4, AS.GATE_Z + 5.5, "#333", 1.4)
line(AS.YARD_DRIVE.x1, AS.GATE_Z, AS.YARD_DRIVE.x1 - 0.4, AS.GATE_Z + 5.5, "#333", 1.4)
label((AS.YARD_DRIVE.x0 + AS.YARD_DRIVE.x1) / 2, -671.5, "to the", 7.5, "600", "#ffffff")
label((AS.YARD_DRIVE.x0 + AS.YARD_DRIVE.x1) / 2, -668, "yard", 7.5, "600", "#ffffff")
for i, x in AS.YARD_STALLS do
	line(x, AS.SOUTH_FENCE_Z - 18, x, AS.SOUTH_FENCE_Z, "#ffffff", 1.2)
	if i == #AS.YARD_STALLS then line(x + 9, AS.SOUTH_FENCE_Z - 18, x + 9, AS.SOUTH_FENCE_Z, "#ffffff", 1.2) end
end
label(225, -614, "WAITING", 9, "800", "#ffffff")
label(261, -614, "READY", 9, "800", "#ffffff")
line(AS.YARD.x0, AS.SOUTH_FENCE_Z, AS.YARD.x1, AS.SOUTH_FENCE_Z, "#333", 1.4, ' stroke-dasharray="4 2"')
-- names
label(244, -778, "Commerce Way", 11, "700", "#ffffff")
label(213, -731, "in &amp; out", 8.5, "700", "#ffffff")
label(241, -712, "apron: cars drive straight into the bays (35 deep)", 8.5, "600", "#ffffff")
label(200, -700, "the Commons", 8.5, "600", INK)
label(288.5, -720, "C&amp;R", 8.5, "600", INK)
label(244, -600, "walk from the Commons", 8, "600", INK)
-- scale bar and north
line(204, -594, 224, -594, INK, 2)
label(214, -592, "20 studs", 8, "600", INK)
add(string.format('<text x="%s" y="%s" font-size="12" font-weight="800" fill="%s">N ↑</text>', f1(px(270)), f1(py(-593)), INK))

-- the front elevation, from Commerce Way (so east, the office, is on the left); 5.5 px a stud
local EX, EY, E = 370, 300, 5.5
local function ex(x: number): number return EX + (B.x1 - x) * E end
local function ey(h: number): number return EY - h * E end
local function erect(x0: number, x1: number, h0: number, h1: number, fill: string, extra: string?)
	add(string.format('<rect x="%s" y="%s" width="%s" height="%s" fill="%s"%s/>', f1(ex(x1)), f1(ey(h1)), f1((x1 - x0) * E), f1((h1 - h0) * E), fill, extra or ""))
end
add(string.format('<text x="%d" y="%d" font-size="13" font-weight="800" fill="%s">The front, from Commerce Way (67 wide; the concept was 54)</text>', EX, 84, INK))
erect(B.x0 - 14, B.x1 + 3, -0.6, 0, "#b9bcc0")
erect(B.x0, B.x1, 0, 16, BRICK)
erect(B.x0 - 0.2, B.x1 + 0.2, 16, 16.7, CREAM)
erect(B.x0, B.x1, 16.7, 17.8, BRICK)
erect(B.x0 - 0.2, B.x1 + 0.2, 17.8, 18.2, CREAM)
erect(229, 260, 18.2, 20, BRICK)
erect(228.8, 260.2, 20, 20.3, CREAM)
erect(236, 253, 20.3, 22, BRICK)
erect(235.8, 253.2, 22, 22.3, CREAM)
add(string.format('<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="%s" stroke-width="2"/>', f1(ex(244.6)), f1(ey(19.9)), f1(1.5 * E), CREAM, GREEN))
add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1.5"/>', f1(ex(244.6)), f1(ey(19.9)), f1(ex(244.6)), f1(ey(20.9)), GREEN))
add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="%s" stroke-width="1.5"/>', f1(ex(244.6)), f1(ey(19.9)), f1(ex(244.0)), f1(ey(19.9)), GREEN))
erect(222, 268, 12.0, 14.6, GREEN, string.format(' stroke="%s" stroke-width="1.5"', CREAM))
add(string.format('<text x="%s" y="%s" font-size="15" text-anchor="middle" dominant-baseline="central" fill="%s" font-family="Georgia, serif" font-weight="700">WESTBRIDGE AUTO SERVICE</text>', f1(ex(245)), f1(ey(13.3)), CREAM))
for _, bx in AS.BAYS do
	local d0, d1 = bx - AS.DOOR_W / 2, bx + AS.DOOR_W / 2
	erect(d0, d1, 0, 10, GREEN, ' stroke="#3a3d41" stroke-width="1"')
	for j = 0, 3 do erect(d0 + 0.4 + j * 2.35, d0 + 0.4 + j * 2.35 + 2.0, 7.4, 9.2, GLASS) end
	for h = 2.0, 6.0, 2.0 do add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#253f2e" stroke-width="0.8"/>', f1(ex(d1)), f1(ey(h)), f1(ex(d0)), f1(ey(h)))) end
	add(string.format('<path d="M %s %s Q %s %s %s %s" fill="none" stroke="%s" stroke-width="6"/>', f1(ex(d1 + 0.5)), f1(ey(10.3)), f1(ex(bx)), f1(ey(12.4)), f1(ex(d0 - 0.5)), f1(ey(10.3)), CREAM))
end
-- the office front: a window and the glazed door at the walk, a cream lintel
erect(274.2, 278.2, 2.5, 9.0, GLASS, string.format(' stroke="%s" stroke-width="2"', GREEN))
erect(278.8, 282.5, 0.8, 8.6, GLASS, string.format(' stroke="%s" stroke-width="2"', GREEN))
erect(273.8, 282.8, 9.3, 10.0, CREAM)
add(string.format('<text x="%s" y="%s" font-size="8" text-anchor="middle" fill="%s" font-weight="700">OFFICE</text>', f1(ex(278.5)), f1(ey(10.9)), CREAM))
-- the projecting SERVICE blade sign at the west corner
erect(B.x0 - 3.2, B.x0 - 0.2, 9.5, 17.5, GREEN, string.format(' stroke="%s" stroke-width="1.5"', CREAM))
add(string.format('<text x="%s" y="%s" font-size="8.5" text-anchor="middle" dominant-baseline="central" fill="%s" font-weight="800" letter-spacing="1" transform="rotate(90 %s %s)">SERVICE</text>', f1(ex(B.x0 - 1.7)), f1(ey(13.5)), CREAM, f1(ex(B.x0 - 1.7)), f1(ey(13.5))))
-- the red maple (in front, by the driveway)
erect(229.2, 229.9, 0, 6.5, "#6B4F35", ' opacity="0.6"')
add(string.format('<circle cx="%s" cy="%s" r="%s" fill="none" stroke="#a8452f" stroke-width="2" stroke-dasharray="5 4"/>', f1(ex(229.5)), f1(ey(13)), f1(6.5 * E)))
add(string.format('<text x="%s" y="%s" font-size="9" text-anchor="start" fill="#a8452f" font-weight="700">red maple, in front</text>', f1(ex(232)), f1(ey(21.6))))
-- colours
local sw = { { BRICK, "red brick" }, { CREAM, "cream trim" }, { GREEN, "green doors, band" }, { "#3a3d41", "charcoal" } }
for i, s in sw do
	add(string.format('<rect x="%d" y="326" width="22" height="14" rx="2" fill="%s" stroke="#888" stroke-width="0.6"/>', EX + (i - 1) * 120, s[1]))
	add(string.format('<text x="%d" y="337" font-size="11" fill="#333">%s</text>', EX + (i - 1) * 120 + 28, s[2]))
end

-- the notes
local notes = {
	{ "What is on the lot", true },
	{ "• One driveway, 20 wide, at the west end; Commerce Way's walk carried across it level.", false },
	{ "• 5 customer spaces (one accessible, its hatched aisle and kerb ramp beside a flat walk", false },
	{ "   from Commerce Way's sidewalk to the office door, with a level landing).", false },
	{ "• The apron, 35 deep: cars drive straight into every bay. Customers' cars wait in the", false },
	{ "   fenced yard behind (8 spaces, WAITING and READY), by a one-lane drive along the west wall.", false },
	{ "The building (67 × 45): red brick, cream trim, green doors, as approved", true },
	{ "• 5 bays, 10 × 10 doors, 24 deep: quick service (oil), two lifts, alignment, tyres.", false },
	{ "• Behind the bays: the parts store with its counter, tyre store, fluids, tools and air.", false },
	{ "• The office (east end): service counter with a low section, waiting area with coffee,", false },
	{ "   an accessible restroom; the service manager's office; the staff room and lockers.", false },
	{ "Ready for gameplay later (identified, not working)", true },
	{ "• Check-in and key drop, the service advisor, diagnostics, oil change, the lifts, wheel", false },
	{ "   alignment, tyre fitting and balancing, parts counter, cashier, waiting and ready spaces.", false },
	{ "Reused from the library: lifts, tool chests, compressor, drums, the new desk computers,", true },
	{ "break-room table, grab bars; cars only from the vehicle library. Within 16 lights, ~2,000 parts.", false },
}
local y = 380
for _, n in notes do
	add(string.format('<text x="%d" y="%d" font-size="%s" fill="%s" font-weight="%s">%s</text>', EX, y, if n[2] then "12.5" else "11.5", if n[2] then INK else "#333", if n[2] then "800" else "400", n[1]))
	y += if n[2] then 19 else 16
end
add("</svg>")
local path = "../../docs/world/westbridge/24-auto-service-proposal.svg"
fs.writeFile(path, table.concat(out, "\n") .. "\n")
print("[auto-service-proposal] wrote " .. path)
