--!strict
-- (FOR PLANNING, 2026-12-16) The academy's Class A vehicle changed from a day cab with a 33-ft
-- trailer to a day cab with a 28-ft pup trailer (truck-sim "pup"). This reruns Commerce Park's
-- junctions for it:
--   lune run tools/westbridge-plan/pup-check junctions <vehicle> [radii] [out.json]
--     every turn in junctions-check.luau on the streets as built and with corners rounded
--     (radii like A=15,B=15,C=20,G=12; the approved ones when left out)
--   lune run tools/westbridge-plan/pup-check size <A|B|C|G|1|2|3|4> <vehicle> [out.json]
--     the smallest radius at one corner that the vehicle's turns there need (A, B, C and G as
--     approved; 1-4 are the corners not needed now, picture 17's grey tags)
-- The corner's curve is centred inside the plot it cuts; at C the rest of the old accessible stall
-- is a grass island 1 back from the road edge, as approved. Planning only: nothing is changed.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")
local sim = require("./truck-sim")
local J = require("./junctions-check")
local V = sim.vehicles

-- The corners not needed now (the grey tags 1-4 in picture 17), and the turns that need them
local EXTRA = {
	["1"] = { f = { cx = -388, cz = -451, sx = 1, sz = -1, name = "corner 1 (Star Laundry's corner)" }, moves = { "B_right_in" } },
	["2"] = { f = { cx = -388, cz = -754, sx = 1, sz = 1, name = "corner 2 (site 8's corner, not built)" }, moves = { "A_right_east" } },
	["3"] = { f = { cx = -388, cz = -786, sx = 1, sz = -1, name = "corner 3 (site 10's corner, not built)" }, moves = { "A_right_in" } },
	["4"] = { f = { cx = -412, cz = -786, sx = -1, sz = -1, name = "corner 4 (Sawyer's corner)" }, moves = { "A_right_out" } },
}

local function parseRadii(s: string?): { [string]: number }
	local out = {}
	if s and s ~= "-" then
		for k, r in string.gmatch(s, "(%a)=(%d+%.?%d*)") do out[k] = tonumber(r) :: number end
	end
	return out
end

local function moveByKey(key: string): any
	for _, m in J.MOVES do if m.key == key then return m end end
	error("no move " .. key)
end

local mode = process.args[1]
local t0 = os.clock()
local result: any = {}

if mode == "junctions" then
	local vk = process.args[2]
	local radii = parseRadii(process.args[3])
	local outPath = process.args[4]
	local v = V[vk]
	local d = J.withRadii(radii)
	result = { vehicle = vk, radii = radii, moves = {} }
	for _, mv in J.MOVES do
		local t = J.move(v, mv, J.TODAY)
		local p = J.move(v, mv, d)
		result.moves[mv.key] = { name = mv.name, today = { c = t.c, ok = t.ok, what = t.what }, rounded = { c = p.c, ok = p.ok, what = p.what } }
		print(string.format("%-13s %-5s today %5.2f %-3s  rounded %5.2f %-3s  %-34s %.0fs", mv.key, vk, t.c, if t.ok then "ok" else "NO", p.c, if p.ok then "ok" else "NO", t.what or "", os.clock() - t0))
	end
	if outPath then fs.writeFile(outPath, serde.encode("json", result)) end
elseif mode == "size" then
	local corner = process.args[2]
	local vk = process.args[3]
	local outPath = process.args[4]
	local v = V[vk]
	local extra = EXTRA[corner]
	local moves = if extra then extra.moves else ({ A = { "A_right" }, B = { "B_right" }, C = { "C_right" }, G = { "D_left", "D_right_out" } })[corner]
	assert(moves, "corner must be A, B, C, G or 1-4")
	result = { corner = corner, vehicle = vk, tries = {} }
	local firstFit, after = nil, 0
	for _, r in { 0, 6, 8, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 24 } do
		local d
		if extra then
			d = J.withRadii({})
			if r > 0 then
				local f = table.clone(extra.f)
				f.r = r
				table.insert(d.fillets, f)
			end
		else
			d = J.withRadii({ [corner] = r })
		end
		local all, worst, why = true, math.huge, ""
		for _, key in moves do
			local res = J.move(v, moveByKey(key), d)
			if res.c < worst then worst, why = res.c, key .. ": " .. tostring(res.what) end
			if not res.ok then all = false end
		end
		table.insert(result.tries, { r = r, ok = all, c = worst, what = why })
		print(string.format("corner %s %-5s r %2d  %-3s %5.2f  %s  %.0fs", corner, vk, r, if all then "ok" else "NO", worst, why, os.clock() - t0))
		if all and not firstFit then firstFit = r end
		if firstFit then
			after += 1
			if after >= 3 then break end
		end
	end
	result.smallest = firstFit
	print(string.format("corner %s %-5s smallest radius that clears: %s", corner, vk, if firstFit then tostring(firstFit) else "none up to 24"))
	if outPath then fs.writeFile(outPath, serde.encode("json", result)) end
else
	print("usage: pup-check junctions <vehicle> [radii] [out.json] | size <A|B|C|G|1|2|3|4> <vehicle> [out.json]")
end

return result
