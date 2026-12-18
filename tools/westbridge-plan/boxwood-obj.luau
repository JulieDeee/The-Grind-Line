--!strict
-- (Landscaping standard, 2026-12-18, approved) Writes the simplified boxwood (1,500 triangles) as an
-- OBJ file for the 3D importer: lune run boxwood-obj <encoded file> <obj file>. The encoded file is
-- what boxwood-reduce-studio.luau's reduction leaves in Studio (_G.BoxwoodLow): four lines, P (points),
-- U (texture positions), N (normals), F (faces: point, texture and normal for each corner), every
-- number three base-36 characters. They are written already turned for the importer (it turns an
-- OBJ half a turn about Y; OBJ counts texture rows from the bottom), so the imported mesh stands as
-- today's boxwood does. Units: studs, Y up. No materials: the texture is today's (applied in Studio).
local fs = require("@lune/fs")
local process = require("@lune/process")

local src, dst = process.args[1], process.args[2]
assert(src and dst, "usage: lune run boxwood-obj <encoded file> <obj file>")
local text = fs.readFile(src)
-- the data may sit inside a longer saved result, between the markers Studio writes round it, with
-- its line breaks written as \n
local a, b = string.find(text, "BOXWOOD-LOW-BEGIN", 1, true)
local c = string.find(text, "BOXWOOD-LOW-END", 1, true)
if a and b and c then text = string.sub(text, b + 1, c - 1) end
text = string.gsub(string.gsub(text, "\\n", "\n"), "\r", "")
local lines = {}
for l in string.gmatch(text, "[^\n]+") do
	l = string.gsub(l, "^%s+", "")
	local k = string.sub(l, 1, 1)
	if k == "P" or k == "U" or k == "N" or k == "F" then lines[k] = string.match(string.sub(l, 2), "^[0-9a-z]+") end
end
assert(lines.P and lines.U and lines.N and lines.F, "the encoded file needs its P, U, N and F lines")

local function nums(s: string): { number }
	local out = {}
	assert(#s % 3 == 0, "a number is three characters")
	for i = 1, #s, 3 do table.insert(out, tonumber(string.sub(s, i, i + 2), 36) :: number) end
	return out
end
local P, U, N, F = nums(lines.P), nums(lines.U), nums(lines.N), nums(lines.F)
assert(#P % 3 == 0 and #U % 2 == 0 and #N % 3 == 0 and #F % 9 == 0, "the encoded lines have the wrong lengths")

local out = {
	"# Westbridge boxwood, simplified (1,500 triangles; today's is 2,996). Approved 2026-12-18.",
	"# Made by tools/westbridge-plan/boxwood-obj.luau from the reduction in boxwood-reduce-studio.luau.",
	"# Units: studs, Y up. Import with Studio's 3D Importer; the texture is today's boxwood texture.",
	"o BoxwoodLow",
}
local lo, hi = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
for i = 1, #P, 3 do
	local x, y, z = P[i] / 1e4 - 2, P[i + 1] / 1e4 - 2, P[i + 2] / 1e4 - 2
	for k, c in { x, y, z } do
		lo[k], hi[k] = math.min(lo[k], c), math.max(hi[k], c)
	end
	table.insert(out, string.format("v %.4f %.4f %.4f", x, y, z))
end
for i = 1, #U, 2 do table.insert(out, string.format("vt %.4f %.4f", U[i] / 1e4 - 1, U[i + 1] / 1e4 - 1)) end
for i = 1, #N, 3 do table.insert(out, string.format("vn %.4f %.4f %.4f", N[i] / 1e4 - 1, N[i + 1] / 1e4 - 1, N[i + 2] / 1e4 - 1)) end
local np, nu, nn = #P // 3, #U // 2, #N // 3
for i = 1, #F, 9 do
	local c = {}
	for k = 0, 2 do
		local p, t, n = F[i + k * 3], F[i + k * 3 + 1], F[i + k * 3 + 2]
		assert(p >= 1 and p <= np and t >= 1 and t <= nu and n >= 1 and n <= nn, "a corner points past the tables")
		c[k + 1] = string.format("%d/%d/%d", p, t, n)
	end
	table.insert(out, "f " .. table.concat(c, " "))
end
fs.writeFile(dst, table.concat(out, "\n") .. "\n")
print(string.format("[boxwood-obj] %s: %d points, %d texture positions, %d normals, %d triangles; size %.3f x %.3f x %.3f", dst, np, nu, nn, #F // 9, hi[1] - lo[1], hi[2] - lo[2], hi[3] - lo[3]))
