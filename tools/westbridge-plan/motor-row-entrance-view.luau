--!nocheck
-- (FOR APPROVAL, Milestone 12.4) Motor Row: how the Travel Center's truck entrance looks from Gateway
-- Drive. A perspective drawing from above Gateway Drive's south side, looking north into the
-- entrance, with the positions from motor-row-plan.luau and the entrance study (motor-row-entrance.luau):
--   - trucks' cabs use x 367..514 of the sidewalk crossing, only trailers x 514..535, and no truck comes
--     near x 521..540 north of z -472: so the east end becomes a textured mountable apron (trailer wheels
--     only) with a raised, planted island behind it, and the black asphalt opening is 146 wide, not 172;
--   - the sidewalk is carried straight across, marked as a crossing;
--   - the lane board over the lane mouths, the monument sign on the island, the price sign on the corner.
-- Below it, a small plan of the entrance with its sizes. Planning only: nothing in the game reads this.
--   lune run tools/westbridge-plan/motor-row-entrance-view
-- Writes docs/world/westbridge/24-travel-center-entrance.svg.
local fs = require("@lune/fs")
local P = require("./motor-row-plan")

local W, H = 1600, 1180
local VIEW_H = 900
local out = {}
local function add(s) table.insert(out, s) end
local function esc(s) return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function text(x, y, s, size, extra)
	add(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" %s>%s</text>', x, y, size, extra or 'fill="#1d1d1d"', esc(s)))
end

-- The camera: 90 up, just south of Gateway Drive, looking north
local CAM = { x = 470, y = 90, z = -340 }
local PITCH = 0 -- eyes level, the picture shifted down (an architect's straight-lens view: verticals stay upright)
local F, CX, CY = 760, 800, 20
local cp, sp = math.cos(PITCH), math.sin(PITCH)
local function proj(x, y, z)
	local dx, dy, dn = x - CAM.x, y - CAM.y, CAM.z - z
	local fwd = dn * cp - dy * sp
	local up = dy * cp + dn * sp
	return CX + F * dx / fwd, CY - F * up / fwd, fwd
end
local function poly3(pts, fill, extra)
	local t = {}
	for _, q in pts do
		local sx, sy = proj(q[1], q[2], q[3])
		table.insert(t, string.format("%.1f,%.1f", sx, sy))
	end
	add(string.format('<polygon points="%s" fill="%s" %s/>', table.concat(t, " "), fill, extra or ""))
end
local function line3(pts, stroke, w, extra)
	local t = {}
	for _, q in pts do
		local sx, sy = proj(q[1], q[2], q[3])
		table.insert(t, string.format("%.1f,%.1f", sx, sy))
	end
	add(string.format('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.2f" %s/>', table.concat(t, " "), stroke, w, extra or ""))
end
-- a flat area on the ground (y = h)
local function ground(x0, x1, z0, z1, fill, h, extra)
	h = h or 0
	poly3({ { x0, h, z0 }, { x1, h, z0 }, { x1, h, z1 }, { x0, h, z1 } }, fill, extra)
end
-- a box: the faces the camera sees (south, the side towards the camera, the top)
local function box(x0, x1, z0, z1, y0, y1, c)
	if CAM.x < x0 then poly3({ { x0, y0, z0 }, { x0, y0, z1 }, { x0, y1, z1 }, { x0, y1, z0 } }, c.side or c.front) end
	if CAM.x > x1 then poly3({ { x1, y0, z0 }, { x1, y0, z1 }, { x1, y1, z1 }, { x1, y1, z0 } }, c.side or c.front) end
	poly3({ { x0, y0, z1 }, { x1, y0, z1 }, { x1, y1, z1 }, { x0, y1, z1 } }, c.front, c.stroke and string.format('stroke="%s" stroke-width="0.8"', c.stroke) or "")
	poly3({ { x0, y1, z0 }, { x1, y1, z0 }, { x1, y1, z1 }, { x0, y1, z1 } }, c.top or c.front)
end
-- text standing at a point, sized by distance
local function label3(x, y, z, s, size, extra)
	local sx, sy, fwd = proj(x, y, z)
	add(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="middle" dominant-baseline="central" %s>%s</text>', sx, sy, size * F / fwd, extra or 'fill="#ffffff" font-weight="800"', esc(s)))
end
-- text painted on the ground (squashed to look flat)
local function paint3(x, z, s, size)
	local sx, sy, fwd = proj(x, 0, z)
	local squash = 0.62
	add(string.format('<text x="%.1f" y="%.1f" font-size="%.1f" text-anchor="middle" dominant-baseline="central" fill="#F4F4F2" font-weight="800" transform="translate(%.1f %.1f) scale(1 %.2f) translate(%.1f %.1f)">%s</text>',
		0, 0, size * F / fwd, sx, sy, squash, 0, 0, esc(s)))
end
local function tree3(x, z, hgt, r, col)
	local bx, by = proj(x, 0, z)
	local tx, ty, fwd = proj(x, hgt - r, z)
	add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#5a4330" stroke-width="%.1f"/>', bx, by, tx, ty, 0.9 * F / fwd))
	local cx, cy = proj(x, hgt - r * 0.9, z)
	local rr = r * F / fwd
	add(string.format('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s" fill-opacity="0.95"/>', cx, cy, rr, rr * 0.92, col or "#3F6B32"))
	add(string.format('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="#ffffff" fill-opacity="0.08"/>', cx + rr * 0.3, cy - rr * 0.3, rr * 0.5, rr * 0.45))
end
local function shrub3(x, z, r, col)
	local cx, cy, fwd = proj(x, r * 0.6, z)
	local rr = r * F / fwd
	add(string.format('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s"/>', cx, cy, rr, rr * 0.6, col or "#4F7A3B"))
end
local function grass3(x, z, hgt)
	local bx, by, fwd = proj(x, 0, z)
	local s = F / fwd
	for k = -3, 3 do
		add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#B3A55E" stroke-width="%.1f"/>', bx, by, bx + k * 0.5 * s, by - (hgt - math.abs(k) * 0.3) * s, 0.25 * s))
	end
end
-- a tall light pole with an LED head reaching out over the paving
local function pole3(x, z, hgt, dir)
	local bx, by, fwd = proj(x, 0, z)
	local tx, ty = proj(x, hgt, z)
	local hx, hy = proj(x + 3 * dir, hgt, z)
	local s = F / fwd
	add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#5d6166" stroke-width="%.1f"/>', bx, by, tx, ty, 0.6 * s))
	add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#5d6166" stroke-width="%.1f"/>', tx, ty, hx, hy, 0.5 * s))
	add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#FFF6C8" stroke="#5d6166" stroke-width="0.8"/>', hx - 1.2 * s, hy - 0.2 * s, 2.4 * s, 0.6 * s))
end
local function person3(x, z, col)
	local bx, by, fwd = proj(x, 0, z)
	local s = F / fwd
	add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" rx="%.1f" fill="%s"/>', bx - 0.6 * s, by - 5.2 * s, 1.2 * s, 2.7 * s, 0.4 * s, col))
	add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#2f3236"/>', bx - 0.5 * s, by - 2.6 * s, 1 * s, 2.6 * s))
	add(string.format('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="#3b3b3b"/>', bx, by - 5.8 * s, 0.5 * s))
end

------------------------------------------------------------------------------------------------
-- The view
------------------------------------------------------------------------------------------------
add('<defs><clipPath id="view"><rect x="0" y="0" width="1600" height="900"/></clipPath>'
	.. '<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#BFD8EA"/><stop offset="1" stop-color="#E8F0F5"/></linearGradient>'
	.. '<pattern id="pavers" width="8" height="5" patternUnits="userSpaceOnUse"><rect width="8" height="5" fill="#9A5B45"/><rect width="3.6" height="2.1" fill="#A8664F"/><rect x="4" y="2.5" width="3.6" height="2.1" fill="#8E523E"/></pattern></defs>')
add('<g clip-path="url(#view)">')
add('<rect x="0" y="0" width="1600" height="900" fill="url(#sky)"/>')

-- the far ground and tree line (Commerce Way's street trees, beyond the exit court)
ground(-4000, 5000, -6000, -400, "#8FB86A")
for x = 300, 640, 14 do tree3(x, -762, 26, 7, "#4F7A3B") end
-- the exit court and the lanes (asphalt), the apron, the flare
ground(366, 567, P.EXIT_COURT.z0, P.LANE_Z0, "#6F6F73")
ground(366, P.LANES_X1, P.LANE_Z0, P.LANE_Z1, "#66676B")
ground(P.LANES_X1, 512, P.LANE_Z0, P.LANE_Z1, "#C3C6CA") -- the drivers' walk
ground(P.APRON.x0, P.APRON.x1, P.APRON.z0, P.APRON.z1, "#6F6F73")
ground(510, 540, -510, -456, "#6F6F73")
-- the car side: aisle, store spaces, canopy area, exit lane
ground(512, 567, -600, -514, "#7C7D81")
ground(512, 567, -514, -510, "#C3C6CA")
-- the hedge on the west lot line and the lot to the west (Premier Automotive's frontage)
ground(250, 364, -760, -456, "#9BC277")
for z = -740, -470, 18 do shrub3(361, z, 3, "#3F6B32") end
-- the Loop beyond the car side
ground(567, 572, -749, -456, "#CDD0D4")
ground(572, 594, -760, -451, "#6F6F73")
ground(594, 599, -749, -456, "#CDD0D4")
for z = -740, -470, 30 do tree3(604, z, 22, 5.5, "#5E8C46") end

-- the lane lines and the lane mouths
for k, l in P.LANES do
	if k < #P.LANES then
		local xe = (l.x + P.LANES[k + 1].x) / 2
		if l.kind == "park" and P.LANES[k + 1].kind == "park" then
			line3({ { xe, 0, P.LANE_Z0 }, { xe, 0, P.LANE_Z1 } }, "#F4F4F2", 1.6)
			line3({ { xe, 0, P.LANE_Z1 }, { xe, 0, P.LANE_Z1 + 16 } }, "#F4F4F2", 1.4, 'stroke-dasharray="6 6"')
		end
	end
	paint3(l.x, P.LANE_Z1 + 7, (if l.kind == "park" then "P" else "D") .. l.n, 3.6)
end
line3({ { 366, 0, P.LANE_Z1 }, { P.LANES_X1, 0, P.LANE_Z1 } }, "#F4F4F2", 1.2)
-- the pump islands (raised, yellow-edged)
for _, i in P.ISLANDS do box(i.x0, i.x1, i.z0, i.z1, 0, 0.8, { front = "#F2C230", top = "#C3C6CA" }) end
-- the drivers' walk kerb
line3({ { P.LANES_X1, 0.3, P.LANE_Z0 }, { P.LANES_X1, 0.3, P.LANE_Z1 } }, "#E2E0DA", 1.4)

-- parked trucks (rear 2 in from the lanes' south end), the farthest from the camera's line first
local parked = {
	{ 1, "rig" }, { 3, "rig" }, { 4, "box" }, { 5, "rig" }, { 7, "pup" }, { 8, "rigPump" },
}
table.sort(parked, function(a, b) return math.abs(P.LANES[a[1]].x - CAM.x) > math.abs(P.LANES[b[1]].x - CAM.x) end)
local LIVERY = { "#F4F4F2", "#C9CDD2", "#2F5D8C", "#F4F4F2", "#B8282E", "#F4F4F2" }
for k, t in parked do
	local x = P.LANES[t[1]].x
	local rear = P.LANE_Z1 - 2
	if t[2] == "rigPump" then rear = P.LANE_Z0 + 20 + 53 end
	if t[2] == "rig" or t[2] == "rigPump" then
		box(x - 4, x + 4, rear - 73, rear - 55, 1, 11, { front = "#8A2A2E", top = "#6d2226" }) -- the tractor
		box(x - 4.25, x + 4.25, rear - 53, rear, 1.3, 13.5, { front = LIVERY[k], side = "#D9DCDF", top = "#E8E9EA", stroke = "#555" })
	elseif t[2] == "pup" then
		box(x - 4, x + 4, rear - 58, rear - 30, 1.3, 12.5, { front = "#2F5D8C", top = "#E8E9EA" })
		box(x - 4.25, x + 4.25, rear - 28, rear, 1.3, 12.5, { front = "#F4F4F2", side = "#D9DCDF", top = "#E8E9EA", stroke = "#555" })
	else
		box(x - 4.75, x + 4.75, rear - 35, rear, 1.3, 12, { front = "#F4F4F2", side = "#D9DCDF", top = "#E8E9EA", stroke = "#555" })
	end
end

-- the diesel canopy on its columns
local dc = P.DIESEL_CANOPY
for _, cx in { dc.x0 + 1, (dc.x0 + dc.x1) / 2, dc.x1 - 1 } do box(cx - 0.6, cx + 0.6, dc.z1 - 2, dc.z1 - 0.8, 0, 17, { front = "#9A968C" }) end
box(dc.x0, dc.x1, dc.z0, dc.z1, 17, 20.5, { front = "#2F5A3C", top = "#3d6b4b" })
label3((dc.x0 + dc.x1) / 2, 18.75, dc.z1, "COMMERCIAL DIESEL", 2.2)
ground(dc.x0, dc.x1, dc.z1 - 0.01, dc.z1, "#F2C230", 17.3)

-- the store: stone base, timber walls, a green roof with its ridge north-south
local b = P.BUILDING
box(b.x0, b.x1, b.z0, b.z1, 0, 16, { front = "#8A6A48", side = "#7a5d3e" })
box(b.x0, b.x1, b.z0, b.z1, 0, 4, { front = "#9A968C" })
local mx = (b.x0 + b.x1) / 2
poly3({ { b.x0 - 1, 16, b.z1 + 1 }, { mx, 25, b.z1 + 1 }, { mx, 25, b.z0 - 1 }, { b.x0 - 1, 16, b.z0 - 1 } }, "#2F5A3C")
poly3({ { b.x0 - 1, 16, b.z1 + 1 }, { mx, 25, b.z1 + 1 }, { b.x1 + 1, 16, b.z1 + 1 } }, "#8A6A48", 'stroke="#2F5A3C" stroke-width="2"')
-- the car canopy and its pumps
local cc = P.CANOPY
for _, i in P.CAR_ISLANDS do
	box(i.x0, i.x1, i.z0, i.z1, 0, 0.6, { front = "#C3C6CA" })
	box(i.x0 + 0.5, i.x1 - 0.5, i.z0 + 3, i.z0 + 5, 0.6, 5.5, { front = "#3E3C40" })
	box(i.x0 + 0.5, i.x1 - 0.5, i.z1 - 5, i.z1 - 3, 0.6, 5.5, { front = "#3E3C40" })
	box(i.x0 + 1, i.x1 - 1, (i.z0 + i.z1) / 2 - 0.5, (i.z0 + i.z1) / 2 + 0.5, 0.6, 14.5, { front = "#9A968C" })
end
box(cc.x0, cc.x1, cc.z0, cc.z1, 14.5, 16.8, { front = "#2F5A3C", top = "#3d6b4b" })
ground(cc.x0, cc.x1, cc.z1 - 0.01, cc.z1, "#F2C230", 14.6)
label3((cc.x0 + cc.x1) / 2, 15.65, cc.z1, "WESTBRIDGE TRAVEL CENTER", 1.7)

-- the lane board: a gantry over the lane mouths, one sign per lane (16 clear)
box(363, 364.2, P.LANE_Z1 + 0.5, P.LANE_Z1 + 1.7, 0, 20, { front = "#5d6166" })
box(P.LANES_X1 + 1, P.LANES_X1 + 2.2, P.LANE_Z1 + 0.5, P.LANE_Z1 + 1.7, 0, 20, { front = "#5d6166" })
box(363, P.LANES_X1 + 2.2, P.LANE_Z1 + 0.6, P.LANE_Z1 + 1.6, 19, 20, { front = "#5d6166" })
for _, l in P.LANES do
	box(l.x - 4.5, l.x + 4.5, P.LANE_Z1 + 1.6, P.LANE_Z1 + 1.9, 16.2, 19.2, { front = if l.kind == "park" then "#1F4F8C" else "#2F5A3C" })
	label3(l.x, 17.7, P.LANE_Z1 + 1.9, (if l.kind == "park" then "P" else "D") .. l.n, 2.2)
end

-- lighting: tall poles on the lot line, the drivers' walk, the kerb and the island (never in a truck's path)
for _, q in { { 364, -520, 1 }, { 364, -600, 1 }, { 364, -660, 1 }, { 507, -610, -1 }, { 507, -650, -1 }, { 511, -560, -1 }, { 533, -500, -1 } } do pole3(q[1], q[2], 30, q[3]) end
-- the apron's markings: TRUCKS ONLY, and the dashed bike lane across the entrance
paint3(430, -488, "TRUCKS ONLY", 4.2)
for _, ax in { 400, 470 } do poly3({ { ax - 1, 0, -500 }, { ax + 1, 0, -500 }, { ax + 1, 0, -512 }, { ax + 3, 0, -512 }, { ax, 0, -519 }, { ax - 3, 0, -512 }, { ax - 1, 0, -512 } }, "#F4F4F2") end
-- the kerb between the truck flare and the car side (x 510..512, from the store spaces to the corner)
box(510, 512, -580, -510, 0, 0.5, { front = "#E2E0DA" })
for z = -575, -515, 10 do shrub3(511, z, 1.4, "#5E8C46") end

-- the corner planting and the new planted island, with the monument and price signs
ground(540, 567, -510, -456, "#8FB86A", 0.4, 'stroke="#E2E0DA" stroke-width="2"')
ground(522, 540, -510, -472, "#8FB86A", 0.4, 'stroke="#E2E0DA" stroke-width="2"')
for _, q in { { 527, -505 }, { 535, -500 }, { 545, -506 }, { 556, -502 }, { 563, -490 } } do shrub3(q[1], q[2], 2.6, "#4F7A3B") end
tree3(548, -497, 24, 6.5, "#3F6B32")
tree3(562, -482, 22, 6, "#4F7A3B")
for _, q in { { 525, -480 }, { 529, -485 }, { 537, -478 }, { 543, -470 }, { 549, -466 }, { 556, -470 } } do grass3(q[1], q[2], 2.6) end
-- monument sign on the island, facing Gateway Drive
box(523.5, 538.5, -476, -474, 0.4, 2, { front = "#9A968C" })
box(524.5, 537.5, -475.6, -474.4, 2, 7.5, { front = "#2F5A3C" })
label3(531, 6.2, -474.4, "TRAVEL CENTER", 1.25)
label3(531, 4.8, -474.4, "TRUCK ENTRANCE", 1.0, 'fill="#F2C230" font-weight="800"')
label3(531, 3.3, -474.4, "P1–P7 · DIESEL D1–D2", 0.85)
-- the price sign on the corner, behind the truck apron (no prices: none are approved)
box(546, 554, -481, -479, 0.4, 5, { front = "#9A968C" })
box(546.5, 553.5, -480.6, -479.4, 5, 25, { front = "#2F5A3C" })
label3(550, 22.8, -479.4, "TRAVEL", 1.5)
label3(550, 20.6, -479.4, "CENTER", 1.5, 'fill="#F2C230" font-weight="800"')
for k, fuel in { "UNLEADED", "PREMIUM", "DIESEL" } do
	local h = 18.2 - k * 3.4
	box(547.2, 552.8, -479.4, -479.3, h - 1.3, h + 1.3, { front = "#1d1d1d" })
	label3(548.8, h, -479.3, fuel, 0.8)
	label3(551.6, h, -479.3, "--.--", 1.0, 'fill="#F2C230" font-weight="800"')
end
-- a warning sign for westbound traffic, in the corner planting
box(552.75, 553.25, -470.5, -470, 0, 9, { front = "#6b6e72" })
poly3({ { 553, 12.6, -470 }, { 555.6, 10, -470 }, { 553, 7.4, -470 }, { 550.4, 10, -470 } }, "#F2C230", 'stroke="#1d1d1d" stroke-width="1"')
label3(553, 10, -470, "TRUCKS", 0.55, 'fill="#1d1d1d" font-weight="800"')

-- the mountable apron at the entrance's east end (textured, low rounded edge)
ground(512, 538, -472, -456, "url(#pavers)", 0.15)
line3({ { 512, 0.2, -472 }, { 522, 0.2, -472 }, { 522, 0.2, -510 } }, "#E2E0DA", 1.6)
-- Gateway Drive's north sidewalk, carried across the entrance as a marked crossing
ground(250, 700, -456, -451, "#CDD0D4")
for x = 367, 536, 4 do ground(x, x + 2, -455.6, -451.4, "#F4F4F2") end
line3({ { 366, 0.05, -456 }, { 538, 0.05, -456 } }, "#F4F4F2", 1.2)
line3({ { 366, 0.05, -451 }, { 538, 0.05, -451 } }, "#F4F4F2", 1.2)
-- the kerb lines either side of the entrance
line3({ { 250, 0.3, -451 }, { 366, 0.3, -451 } }, "#E2E0DA", 2)
line3({ { 538, 0.3, -451 }, { 700, 0.3, -451 } }, "#E2E0DA", 2)

-- Gateway Drive: green bike lanes (dashed across the entrance), the lanes, the double yellow line
ground(250, 700, -451, -419, "#6F6F73")
ground(250, 366, -451, -447, "#5F9E6E")
ground(538, 700, -451, -447, "#5F9E6E")
for x = 366, 534, 8 do ground(x, x + 4, -451, -447, "#5F9E6E") end
ground(250, 700, -423, -419, "#5F9E6E")
line3({ { 250, 0, -447 }, { 700, 0, -447 } }, "#F4F4F2", 1.2)
line3({ { 250, 0, -423 }, { 700, 0, -423 } }, "#F4F4F2", 1.2)
line3({ { 250, 0, -435.4 }, { 700, 0, -435.4 } }, "#F2C230", 1.6)
line3({ { 250, 0, -434.6 }, { 700, 0, -434.6 } }, "#F2C230", 1.6)
-- the junction (with the Travel Center): the corner kerb at radius 20 for cars, a mountable truck apron
-- out to radius 40, the sidewalk carried round behind it; the crossing over the Loop beyond the apron,
-- the keep-clear box on the Loop's northbound lane, and Gateway Drive's eastbound stop line set back
local function wedge(r)
	local cx, cz = 572 - r, -451 - r
	local pts = { { 572, 0.06, -451 } }
	for i = 0, 16 do
		local t = math.rad(90 * i / 16)
		table.insert(pts, { cx + r * math.cos(t), 0.06, cz + r * math.sin(t) })
	end
	return pts
end
do
	local band = {}
	for i = 0, 16 do
		local t = math.rad(90 * i / 16)
		table.insert(band, { 532 + 40 * math.cos(t), 0.05, -491 + 40 * math.sin(t) })
	end
	for i = 16, 0, -1 do
		local t = math.rad(90 * i / 16)
		table.insert(band, { 532 + 35 * math.cos(t), 0.05, -491 + 35 * math.sin(t) })
	end
	poly3(band, "#CDD0D4")
end
poly3(wedge(40), "url(#pavers)")
poly3(wedge(20), "#6F6F73")
for x = 573, 592, 3 do ground(x, x + 1.5, -496.5, -491.5, "#F4F4F2", 0.04) end
ground(572.5, 582.5, -499.6, -498.8, "#F4F4F2", 0.04)
for z = -488, -456, 5 do line3({ { 583.5, 0.04, z }, { 593.5, 0.04, z - 6 } }, "#F2C230", 1.3) end
ground(517.6, 518.4, -434.5, -423.5, "#F4F4F2", 0.04)

-- people and a car for scale
person3(452, -453.5, "#2F5D8C")
person3(486, -452.8, "#B8282E")
box(395, 411, -446, -439, 1, 3.4, { front = "#2F5D8C", top = "#294f78" })
box(398.5, 406.5, -445.4, -439.6, 3.4, 5, { front = "#7F99AA", top = "#294f78" })
add("</g>")

------------------------------------------------------------------------------------------------
-- Callouts on the view
------------------------------------------------------------------------------------------------
local function callout(x, y, z, tx, ty, lines)
	local sx, sy = proj(x, y, z)
	add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#1d1d1d" stroke-width="1.2"/><circle cx="%.1f" cy="%.1f" r="3" fill="#1d1d1d"/>', sx, sy, tx, ty, sx, sy))
	local wdt = 0
	for _, l in lines do wdt = math.max(wdt, #l * 6.6) end
	add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%d" rx="4" fill="#ffffff" fill-opacity="0.93" stroke="#1d1d1d" stroke-width="0.8"/>', tx - 6, ty - 13, wdt + 12, #lines * 15 + 8))
	for k, l in lines do text(tx, ty + (k - 1) * 15, l, 12, if k == 1 then 'fill="#1d1d1d" font-weight="800"' else 'fill="#333"') end
end
callout(452, 0, -453.5, 110, 760, { "The sidewalk carried straight across", "concrete, marked as a crossing; people on foot have the right of way" })
callout(525, 0.2, -464, 900, 790, { "Mountable apron (26 wide)", "textured pavers, low rounded edge: only trailer wheels cross it" })
callout(531, 7, -474, 1190, 690, { "Planted island and monument sign", "raised; no truck comes near it" })
callout(550, 24, -479, 1250, 300, { "Price sign on the corner", "no prices shown: none are approved" })
callout(380, 19, P.LANE_Z1 + 1, 60, 130, { "Lane board over the lane mouths", "P1–P7 parking, D1–D2 diesel; 16 clear" })
callout(430, 0, -488, 60, 540, { "Painted guidance", "TRUCKS ONLY, lane numbers, lane lines" })
callout(361, 3, -600, 60, 330, { "Hedge on the lot line", "Premier Automotive beyond" })
callout(518, 0, -429, 1230, 845, { "Eastbound stop line set back (x 518)", "room for town trucks turning right onto Gateway Drive" })
callout(588.5, 0, -470, 1355, 612, { "Keep-clear box and crossing", "on the Loop, beyond the truck apron" })
callout(511, 1.4, -545, 1110, 230, { "Kerb and planting: trucks and cars kept apart", "the car side has its own driveways on the Loop" })
callout(553, 10, -470, 1360, 420, { "TRUCKS warning sign", "for westbound traffic" })

------------------------------------------------------------------------------------------------
-- Below: the plan of the entrance, and notes
------------------------------------------------------------------------------------------------
add(string.format('<rect x="0" y="%d" width="%d" height="%d" fill="#F7F7F5"/>', VIEW_H, W, H - VIEW_H))
add(string.format('<line x1="0" y1="%d" x2="%d" y2="%d" stroke="#c9ccd0" stroke-width="1.5"/>', VIEW_H, W, VIEW_H))
do
	-- the plan: x 350..590, z -600..-415, 1.3 px per stud
	local S, PX, PY = 1.3, 1255, VIEW_H + 22
	local function X(x) return PX + (x - 350) * S end
	local function Y(z) return PY + (z - -600) * S end
	local function rect(x0, z0, x1, z1, fill, extra)
		add(string.format('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" %s/>', X(x0), Y(z0), (x1 - x0) * S, (z1 - z0) * S, fill, extra or ""))
	end
	rect(350, -600, 590, -415, "#9BC277")
	rect(366, P.LANE_Z1 - 20, P.LANES_X1, P.LANE_Z1, "#66676B")
	rect(P.APRON.x0, P.APRON.z0, P.APRON.x1, P.APRON.z1, "#6F6F73")
	rect(510, -510, 540, -456, "#6F6F73")
	rect(512, -600, 567, -510, "#7C7D81")
	rect(540, -510, 567, -456, "#8FB86A")
	rect(522, -510, 540, -472, "#8FB86A", 'stroke="#ffffff" stroke-width="1"')
	rect(512, -472, 538, -456, "#9A5B45")
	rect(350, -456, 590, -451, "#CDD0D4")
	for x = 367, 536, 4 do rect(x, -456, x + 2, -451, "#ffffff") end
	rect(350, -451, 590, -419, "#6F6F73")
	rect(567, -600, 572, -456, "#CDD0D4")
	rect(572, -600, 590, -451, "#6F6F73")
	add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#F2C230" stroke-width="2"/>', X(350), Y(-435), X(590), Y(-435)))
	for _, l in P.LANES do
		add(string.format('<text x="%.1f" y="%.1f" font-size="9" text-anchor="middle" fill="#ffffff" font-weight="700">%s%d</text>', X(l.x), Y(P.LANE_Z1 - 8), if l.kind == "park" then "P" else "D", l.n))
	end
	-- dimensions
	local function dim(x0, x1, z, s)
		add(string.format('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#1d1d1d" stroke-width="1" marker-start="url(#tick)" marker-end="url(#tick)"/>', X(x0), Y(z), X(x1), Y(z)))
		text((X(x0) + X(x1)) / 2, Y(z) - 4, s, 10.5, 'fill="#1d1d1d" text-anchor="middle" font-weight="700"')
	end
	add('<defs><marker id="tick" markerWidth="2" markerHeight="10" refX="1" refY="5" orient="auto"><rect width="2" height="10" fill="#1d1d1d"/></marker></defs>')
	dim(366, 512, -425, "asphalt opening 146 (cabs)")
	dim(512, 538, -415 + -2, "apron 26")
	dim(366, 538, -440, "the whole entrance 172 (was 178)")
	text(X(531), Y(-491), "island", 9, 'fill="#1d1d1d" text-anchor="middle"')
	text(X(553), Y(-488), "corner", 9, 'fill="#1d1d1d" text-anchor="middle"')
	text(X(438), Y(-520), "the truck apron", 10, 'fill="#ffffff" text-anchor="middle"')
	text(X(540), Y(-555), "car side", 10, 'fill="#ffffff" text-anchor="middle"')
	text(X(581), Y(-525), "Loop", 9, 'fill="#ffffff" text-anchor="middle"')
	text(X(470), Y(-428), "Gateway Drive", 10, 'fill="#ffffff" text-anchor="middle"')
	text(PX, PY + 185 * S + 16, "The entrance from above (north up)", 11, 'fill="#555"')
end
do
	local x, y = 24, VIEW_H + 34
	text(x, y, "Can the entrance be narrowed or divided? (checked in the simulator)", 15, 'fill="#1d1d1d" font-weight="800"')
	local lines = {
		"Every truck's way into every lane was laid onto a 1-stud grid. Cabs and box trucks use the sidewalk crossing from x 367 to 514;",
		"only trailers sweep x 514 to 535; and no truck comes within 2 studs of a strip 18 × 38 behind it. So the east end becomes a",
		"mountable textured apron with a raised, planted island and the monument sign behind it: the black asphalt opening is 146 wide.",
		"A raised island inside the opening isn't possible: cabs cross the whole of it on their way into the 9 lanes.",
		"Narrowing it further would mean rigs weaving an S of 26–35 degrees on the apron into most lanes: too hard to drive, so not proposed.",
		"",
		"Crossings: the sidewalk is carried straight across at sidewalk level and marked; trucks give way to people on foot.",
		"Signs: the monument sign (truck entrance, lanes) on the island, the lane board over the lane mouths, a TRUCKS warning sign for",
		"westbound traffic, the price sign on the corner (no prices: none are approved).",
		"Landscaping: the planted island joins the corner planting (shrubs, grasses, two trees kept back from drivers' view of the crossing).",
		"Lighting: tall LED poles on the lot line, the drivers' walk, the kerb and the island, none in a truck's path; both canopies lit underneath.",
	}
	for k, l in lines do text(x, y + 10 + k * 17, l, 12.5, 'fill="#333"') end
end

text(24, 36, "Motor Row: the Travel Center's truck entrance, seen from Gateway Drive (for your approval)", 22, 'fill="#1d1d1d" font-weight="800"')
local svg = string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Segoe UI, Arial, sans-serif"><rect width="%d" height="%d" fill="#ffffff"/>', W, H, W, H, W, H)
local title = table.remove(out) -- the title goes over the view
local path = "docs/world/westbridge/24-travel-center-entrance.svg"
fs.writeFile(path, svg .. table.concat(out, "\n") .. '<rect x="12" y="12" width="1000" height="36" rx="5" fill="#ffffff" fill-opacity="0.9"/>' .. title .. "</svg>")
print(path, W .. "x" .. H)
