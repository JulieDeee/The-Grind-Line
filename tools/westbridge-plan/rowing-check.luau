-- (Level 15) Rows the four courses on Commons Lake with the game's own boat, the way a thumb would (tests/rower.luau):
-- `lune run tools/westbridge-plan/rowing-check` from the project root. For each course and rower: the time, the
-- distance, the nearest the boat's middle came to the shore or the deck (once clear of the start), how long the shore
-- had to turn it, and how often it had to go back for a buoy. With a file name after it, it also draws them (SVG).
local fs = require("@lune/fs")
local process = require("@lune/process")
local Boats = require("../../src/shared/Config/Boats")
local BoatDrive = require("../../src/shared/Util/BoatDrive")
local Rower = require("../../tests/rower")

local LAKE = Boats.LAKE
local function clear(x, z)
	return (BoatDrive.clearance(LAKE.shore, x, z))
end

local function row(course, style, seed)
	local r = Rower.new(course, style, seed)
	r.near, r.where, r.trail = math.huge, "", {}
	while not r.done and r.time < 600 do
		Rower.step(r, 1 / 60)
		local s = r.state
		if r.time > 4 and clear(s.x, s.z) < r.near then
			r.near, r.where = clear(s.x, s.z), string.format("%.0f, %.0f", s.x, s.z)
		end
		if #r.seen % 6 == 0 then
			table.insert(r.trail, { s.x, s.z })
		end
	end
	return r
end

for _, course in Boats.COURSES do
	local path = Rower.line(course)
	local near, long = math.huge, 0
	for i, p in path do
		if i > 20 and i < #path - 20 then
			near = math.min(near, clear(p[1], p[2]))
		end
		if i > 1 then
			long += math.sqrt((p[1] - path[i - 1][1]) ^ 2 + (p[2] - path[i - 1][2]) ^ 2)
		end
	end
	print(string.format("%-13s %d buoys, the line %4.0f studs, %4.1f clear of the shore", course.name, #course.turns, long, near))
	for _, style in Rower.STYLES do
		local n, sum, lo, hi, best, guided, missed, all = 20, 0, 1e9, 0, nil, 0, 0, true
		for seed = 1, n do
			local r = row(course, style, seed * 7919)
			sum += r.time
			lo, hi = math.min(lo, r.time), math.max(hi, r.time)
			best = if best == nil or r.near < best.near then r else best
			guided += r.guided
			missed += r.missed
			all = all and r.done
		end
		print(string.format("   %-9s %5.1f s (%5.1f to %5.1f), nearest %4.1f at %s, turned by the shore %4.1f s, went back %.2f times%s", style.name, sum / n, lo, hi, best.near, best.where, guided / n, missed / n, if all then "" else "  NOT ALL FINISHED"))
	end
end

local file = process.args[1]
if file then
	local out = {}
	local W, HH = 660, 520
	local function at(x, z)
		return string.format("%.1f,%.1f", (x + 176) * 5, (z + 646) * 5)
	end
	table.insert(out, string.format('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" font-family="Segoe UI, sans-serif"><rect width="%d" height="%d" fill="#eef0ec"/>', W * 2, HH * 2, W * 2, HH * 2))
	for i, course in Boats.COURSES do
		table.insert(out, string.format('<g transform="translate(%d,%d)"><rect x="6" y="6" width="%d" height="%d" fill="#a9c48f" rx="10"/>', ((i - 1) % 2) * W, math.floor((i - 1) / 2) * HH, W - 12, HH - 12))
		local function points(list)
			local p = {}
			for _, c in list do
				table.insert(p, at(c[1], c[2]))
			end
			return table.concat(p, " ")
		end
		table.insert(out, `<polygon points="{points(LAKE.shore)}" fill="#5f8c80"/><polygon points="{points({ { -115, -645 }, { -105, -645 }, { -105, -635 }, { -115, -635 } })}" fill="#a87c52"/>`)
		local r = row(course, Rower.STYLES[1], 1)
		table.insert(out, `<polyline points="{points(r.trail)}" fill="none" stroke="#fff" stroke-opacity=".8" stroke-width="2.5"/>`)
		for k, b in Boats.BUOYS do
			table.insert(out, string.format('<g transform="translate(%s)"><circle r="6" fill="#f0a020" stroke="#7a4a00"/><text x="9" y="5" font-size="13" fill="#fff">%d</text></g>', at(b.x, b.z), k))
		end
		table.insert(out, string.format('<text x="24" y="%d" font-size="22" font-weight="600" fill="#1f2d26">%s, %.0f s</text></g>', HH - 24, course.name, r.time))
	end
	table.insert(out, "</svg>")
	fs.writeFile(file, table.concat(out, "\n"))
end
