--!nocheck
-- (Agreed with Transportation & Logistics, 2026-12-28; not in Studio yet) Rowing at Commons Lake (Level 15): World's part, its checks and its picture. Planning only;
-- nothing in the game reads this.
--   lune run tools/westbridge-plan/lake-rowing
-- Writes docs/world/westbridge/47-lake-rowing.svg. Coordinates are studs, north is -Z (drawn up).
--
-- The numbers are LakeRowingPlan's (the builder reads the same). The shore is drawn from the lake's own sums
-- (Commons.luau: shoreAt, reach, cornerReach, waterline), the line the shore's grass and earth reach over the water.
-- Studio's 1-stud map of the open water (2026-12-28) matched it, and added the rocks and reeds.
local fs = require("@lune/fs")
local RWP = require("../westbridge-build/LakeRowingPlan")
local LAKE, DECK, LAP = RWP.LAKE, RWP.DECK, RWP.LAP

----------------------------------------------------------------------------------------------------
-- The shore, as Commons.luau builds it
----------------------------------------------------------------------------------------------------
local DECK_X = { -128, -92 }
local CORNER_R = 34
local LAKE_WILLOWS = { { -170.5, -650.5, 25 }, { -50.6, -611, 26 }, { -104, -545.3, 24 } }
local PERIM = 2 * ((LAKE.x1 - LAKE.x0) + (LAKE.z1 - LAKE.z0))
local function shoreAt(s)
	local x0, x1, z0, z1 = LAKE.x0, LAKE.x1, LAKE.z0, LAKE.z1
	local w, d = x1 - x0, z1 - z0
	s = s % PERIM
	if s < w then return { x = x0 + s, z = z0, nx = 0, nz = 1, s = s } end
	if s < w + d then return { x = x1, z = z0 + s - w, nx = -1, nz = 0, s = s } end
	if s < 2 * w + d then return { x = x1 - (s - w - d), z = z1, nx = 0, nz = -1, s = s } end
	return { x = x0, z = z1 - (s - 2 * w - d), nx = 1, nz = 0, s = s }
end
local function reach(p)
	if p.nz == 1 and p.x > DECK_X[1] and p.x < DECK_X[2] then return 1.5 end
	local t = p.s / PERIM * math.pi * 2
	local r = math.clamp(6.5 + 5.5 * math.sin(2 * t + 0.4) + 3.2 * math.sin(3 * t + 1.9) + 1.4 * math.sin(p.s / 9.5 + 2.1), 1.5, 17)
	for _, w in LAKE_WILLOWS do
		if math.sqrt((w[1] - p.x) ^ 2 + (w[2] - p.z) ^ 2) < 12 then r = math.max(r, 9) end
	end
	return r
end
local function cornerReach(p)
	local u
	if p.nx == 0 then u = math.min(p.x - LAKE.x0, LAKE.x1 - p.x) else u = math.min(p.z - LAKE.z0, LAKE.z1 - p.z) end
	if u >= CORNER_R then return 0 end
	return CORNER_R - math.sqrt(CORNER_R ^ 2 - (CORNER_R - u) ^ 2)
end
local function waterline(p)
	local r = math.max(reach(p), cornerReach(p)) + 0.6
	return { p.x + p.nx * r, p.z + p.nz * r }
end
-- the waterline every half stud round the basin (the shore's grass is laid every 9, in overlapping discs, so its edge
-- is a little more ragged than this line: the Studio map's 8.7 at the lap's west end against this line's figure)
-- Each corner's curve is reached from both its edges (the north and south edges trace it from one side, the east and
-- west edges from the other), so the east and west edges' points where the curve reaches farther than the grass are
-- left out: the line follows each curve once, in order.
local shoreLine = {}
for s = 0, PERIM - 0.5, 0.5 do
	local p = shoreAt(s)
	if not (p.nx ~= 0 and cornerReach(p) > reach(p)) then
		table.insert(shoreLine, waterline(p))
	end
end

----------------------------------------------------------------------------------------------------
-- Checks
----------------------------------------------------------------------------------------------------
local fails = 0
local function check(ok, what) if not ok then fails += 1 print("  FAIL: " .. what) end end
local function dist(a, b) return math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2) end
local function toShore(p)
	local best = math.huge
	for _, q in shoreLine do best = math.min(best, dist(p, q)) end
	return best
end
local function toDeck(p)
	local dx = math.max(DECK.x0 - p[1], 0, p[1] - DECK.x1)
	local dz = math.max(DECK.z0 - p[2], 0, p[2] - DECK.z1)
	return math.sqrt(dx * dx + dz * dz)
end
-- the lap, densely
local lapPts, lapS = {}, { [0] = 0 }
local N = 3600
for i = 0, N do
	local t = -math.pi / 2 + i / N * 2 * math.pi
	lapPts[i] = { LAP.x + LAP.ax * math.cos(t), LAP.z + LAP.az * math.sin(t) }
	if i > 0 then lapS[i] = lapS[i - 1] + dist(lapPts[i], lapPts[i - 1]) end
end
local function toLap(p)
	local best, at = math.huge, 0
	for i = 0, N - 1 do
		local d = dist(p, lapPts[i])
		if d < best then best, at = d, i end
	end
	return best, lapS[at]
end

print("Rowing at Commons Lake (agreed with Transportation & Logistics)")
print(string.format("1. The lap: an oval %.0f x %.0f round (%.1f, %.1f), %.1f round", LAP.ax * 2, LAP.az * 2, LAP.x, LAP.z, lapS[N]))
check(math.abs(lapS[N] - LAP.length) < 0.5, "the lap isn't " .. LAP.length .. " round")
local lapShore, lapDeck = math.huge, math.huge
for i = 0, N - 1 do
	lapShore = math.min(lapShore, toShore(lapPts[i]))
	lapDeck = math.min(lapDeck, toDeck(lapPts[i]))
end
print(string.format("   its closest point to the shore %.1f, to the deck %.1f (Transportation & Logistics: 9 for the boat's middle)", lapShore, lapDeck))
check(lapDeck >= 9, "the lap comes within 9 of the deck")
check(lapShore >= 8.5, "the lap comes within 8.5 of the shore's line")

print("2. The buoys")
local along = {}
for k, b in RWP.BUOYS do
	local p = { b.x, b.z }
	local dl, s = toLap(p)
	local ds = toShore(p)
	if b.middle then
		print(string.format("   %d (the middle): (%.2f, %.2f), %.1f from the shore", k, b.x, b.z, ds))
		check(dist(p, { LAP.x, LAP.z }) < 0.1, "the middle buoy isn't at the lap's middle")
	else
		table.insert(along, s)
		print(string.format("   %d: (%.2f, %.2f), %.2f inside the lap, %.1f along it from its north end, %.1f from the shore", k, b.x, b.z, dl, s, ds))
		check(math.abs(dl - RWP.INSET) < 0.1, "buoy " .. k .. " isn't " .. RWP.INSET .. " inside the lap")
		local inside = ((b.x - LAP.x) / LAP.ax) ^ 2 + ((b.z - LAP.z) / LAP.az) ^ 2 < 1
		check(inside, "buoy " .. k .. " is outside the lap")
	end
	check(ds >= 15, "buoy " .. k .. " is within 15 of the shore")
	check(toDeck(p) >= 15, "buoy " .. k .. " is within 15 of the deck")
end
table.sort(along)
for i = 1, #along do
	local gap = ((along[i % #along + 1] - along[i]) % lapS[N])
	check(math.abs(gap - lapS[N] / 8) < 1.0, string.format("the gap after buoy %d is %.1f, not %.1f", i, gap, lapS[N] / 8))
end
print(string.format("   eight round the lap, %.1f apart along it; the ninth at its middle", lapS[N] / 8))

print("3. The boat's start and the Row button")
local S, R = RWP.START, RWP.ROW
local sl = toLap({ S.x, S.z })
print(string.format("   start (%.1f, %.1f), %.2f off the lap, %.1f from the deck, heading %d", S.x, S.z, sl, toDeck({ S.x, S.z }), S.heading))
check(sl < 0.2, "the start isn't on the lap")
check(toDeck({ S.x, S.z }) >= 9, "the start is within 9 of the deck")
print(string.format("   the Row button (%.1f, %.1f): on the deck %.2f in from its end railing, %.1f from the run club's route", R.x, R.z, DECK.railZ - R.z, math.abs(R.z - RWP.RUN_Z)))
check(R.x > DECK.railX[1] + 1 and R.x < DECK.railX[2] - 1 and R.z < DECK.railZ - 1 and R.z > DECK.entryZ, "the Row button isn't well on the deck")
check(math.abs(R.z - RWP.RUN_Z) >= 15, "the Row button is within 15 of the run club's route")

print("4. The sign")
local G = RWP.SIGN
local bx0, bx1 = G.x - G.w / 2, G.x + G.w / 2
local cx0, cx1 = bx0 - 0.05, bx1 + 0.05 -- the cap
print(string.format("   \"%s\" on a post at (%.2f, %.2f), its board x %.2f..%.2f; the cap %.2f clear of the west railing, %.1f of the deck left to walk, %.1f from the run club's route", G.text, G.x, G.z, bx0, bx1, cx0 - DECK.railIn[1], DECK.railIn[2] - cx1, math.abs(G.z - RWP.RUN_Z)))
check(cx0 - DECK.railIn[1] >= 0.2, "the sign's cap is within 0.2 of the west railing")
check(G.z < DECK.entryZ + 1 and G.z > DECK.entryZ, "the sign isn't just inside the deck's entrance")
check(DECK.railIn[2] - cx1 >= 6, "the sign leaves under 6 of the deck's width to walk")

if fails == 0 then print("All checks pass.") else print(fails .. " check(s) failed.") end

----------------------------------------------------------------------------------------------------
-- The picture
----------------------------------------------------------------------------------------------------
local X0, X1, Z0, Z1 = LAKE.x0 - 16, LAKE.x1 + 16, LAKE.z0 - 16, LAKE.z1 + 12
local SC = 6
local W, H = (X1 - X0) * SC, (Z1 - Z0) * SC + 150
local function px(x) return string.format("%.1f", (x - X0) * SC) end
local function pz(z) return string.format("%.1f", (z - Z0) * SC) end
local o = {}
local function add(s) table.insert(o, s) end
add(string.format('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Georgia, serif">', W, H, W, H))
add('<rect width="100%" height="100%" fill="#f4efe2"/>')
-- the ground and the lake path
add(string.format('<rect x="0" y="0" width="%d" height="%s" fill="#a9c48c"/>', W, pz(Z1)))
add(string.format('<rect x="%s" y="%s" width="%s" height="%s" rx="%d" fill="none" stroke="#d8cfbd" stroke-width="%d"/>', px(LAKE.x0 - 3), pz(LAKE.z0 - 3), (LAKE.x1 - LAKE.x0 + 6) * SC, (LAKE.z1 - LAKE.z0 + 6) * SC, (LAKE.r + 3) * SC, 6 * SC))
-- the water inside the waterline
local pts = {}
for i = 1, #shoreLine, 4 do table.insert(pts, px(shoreLine[i][1]) .. "," .. pz(shoreLine[i][2])) end
add('<polygon points="' .. table.concat(pts, " ") .. '" fill="#6f9a92" stroke="#5b7f50" stroke-width="3"/>')
-- 9 in from the shore, where the boat's middle may go (drawn as the shore line moved in; for the eye only)
-- the deck and its railing
add(string.format('<rect x="%s" y="%s" width="%d" height="%d" fill="#b48a5e" stroke="#7a5436" stroke-width="2"/>', px(DECK.x0), pz(DECK.z0), (DECK.x1 - DECK.x0) * SC, (DECK.z1 - DECK.z0) * SC))
add(string.format('<polyline points="%s,%s %s,%s %s,%s %s,%s" fill="none" stroke="#5a3a22" stroke-width="3"/>', px(DECK.railX[1]), pz(DECK.entryZ), px(DECK.railX[1]), pz(DECK.railZ), px(DECK.railX[2]), pz(DECK.railZ), px(DECK.railX[2]), pz(DECK.entryZ)))
-- the run club's route along the path
add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#c0392b" stroke-width="3" stroke-dasharray="10 6"/>', px(LAKE.x0 - 3), pz(RWP.RUN_Z), px(LAKE.x1 + 3), pz(RWP.RUN_Z)))
add(string.format('<text x="%s" y="%s" font-size="15" fill="#c0392b">the run club\'s lake route (on the path)</text>', px(LAKE.x1 - 60), pz(RWP.RUN_Z) - 8))
-- the lap
add(string.format('<ellipse cx="%s" cy="%s" rx="%.1f" ry="%.1f" fill="none" stroke="#ffffff" stroke-width="2.5" stroke-dasharray="8 6"/>', px(LAP.x), pz(LAP.z), LAP.ax * SC, LAP.az * SC))
add(string.format('<text x="%s" y="%s" font-size="15" fill="#ffffff" text-anchor="middle">the lap, %.0f round, 9 clear of the shore and the deck</text>', px(LAP.x), pz(LAP.z + LAP.az) + 22, lapS[N]))
-- the buoys
for k, b in RWP.BUOYS do
	local fill = if b.middle then "#f2c428" else "#ff7020"
	add(string.format('<circle cx="%s" cy="%s" r="7" fill="%s" stroke="#ffffff" stroke-width="2"/>', px(b.x), pz(b.z), fill))
	add(string.format('<text x="%s" y="%s" font-size="15" font-weight="bold" fill="#1d2b26" text-anchor="middle">%d</text>', px(b.x), pz(b.z) - 11, k))
end
-- the start, the Row button and the sign
local h = math.rad(S.heading)
add(string.format('<line x1="%s" y1="%s" x2="%s" y2="%s" stroke="#1d2b26" stroke-width="4" marker-end="url(#a)"/>', px(S.x - 6 * math.sin(h)), pz(S.z + 6 * math.cos(h)), px(S.x + 6 * math.sin(h)), pz(S.z - 6 * math.cos(h))))
add('<defs><marker id="a" markerWidth="8" markerHeight="8" refX="4" refY="4" orient="auto"><path d="M0,0 L8,4 L0,8 z" fill="#1d2b26"/></marker></defs>')
add(string.format('<text x="%s" y="%s" font-size="14" fill="#1d2b26">the boat starts here</text>', px(S.x + 8), pz(S.z) + 5))
add(string.format('<rect x="%s" y="%s" width="12" height="12" fill="#1d2b26"/>', tonumber(px(R.x)) - 6, tonumber(pz(R.z)) - 6))
add(string.format('<text x="%s" y="%s" font-size="14" fill="#1d2b26">Row</text>', px(R.x + 2), pz(R.z) + 5))
add(string.format('<rect x="%s" y="%s" width="%.1f" height="5" fill="#1e382c"/>', px(G.x - G.w / 2), tonumber(pz(G.z)) - 2.5, G.w * SC))
add(string.format('<text x="%s" y="%s" font-size="14" fill="#1d2b26" text-anchor="end">"Rowing" sign</text>', px(G.x - G.w / 2 - 1), pz(G.z) + 5))
-- the key
local ky = (Z1 - Z0) * SC + 30
add(string.format('<text x="20" y="%d" font-size="20" font-weight="bold" fill="#1d2b26">Rowing at Commons Lake: the buoys, the sign and the Row button (agreed with Transportation & Logistics, 2026-12-28)</text>', ky))
add(string.format('<text x="20" y="%d" font-size="15" fill="#1d2b26">Eight orange buoys %d inside the lap, %.1f apart, numbered clockwise from the deck; the yellow ninth at the middle, for the figure eight.</text>', ky + 26, RWP.INSET, lapS[N] / 8))
add(string.format('<text x="20" y="%d" font-size="15" fill="#1d2b26">Each buoy 1.5 across, 2.45 out of the water, a reflective band that glows at night; nothing collides. The Row button at the deck\'s far end, 21 from the run route.</text>', ky + 48))
add(string.format('<text x="20" y="%d" font-size="15" fill="#1d2b26">Nothing at the lake moves, the deck\'s railing included. Transportation &amp; Logistics checks the four courses against the shore and may move a buoy.</text>', ky + 70))
add("</svg>")
fs.writeFile("docs/world/westbridge/47-lake-rowing.svg", table.concat(o, "\n"))
print("Wrote docs/world/westbridge/47-lake-rowing.svg")
