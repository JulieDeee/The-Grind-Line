-- Converts the generated tree meshes (assets/trees/<Species>.obj) to .glb files (build/upload/<Species>.glb)
-- so they can be uploaded to Roblox as models. Each piece (Bark, LeavesSun, ...) stays a separate
-- mesh with the same name, so the upload makes one MeshPart per piece.
--
--   lune run tools/trees-to-glb

local fs = require("@lune/fs")
local serde = require("@lune/serde")

local SPECIES = { "Maple", "Oak", "Birch", "Pine" }

local function parseObj(text: string)
	local v, vt, vn = {}, {}, {}
	local groups, order = {}, {}
	local current
	for line in string.gmatch(text, "[^\r\n]+") do
		local tag, rest = string.match(line, "^(%S+)%s+(.*)$")
		if tag == "v" then
			local x, y, z = string.match(rest, "(%S+)%s+(%S+)%s+(%S+)")
			table.insert(v, { tonumber(x), tonumber(y), tonumber(z) })
		elseif tag == "vt" then
			local a, b = string.match(rest, "(%S+)%s+(%S+)")
			table.insert(vt, { tonumber(a), tonumber(b) })
		elseif tag == "vn" then
			local x, y, z = string.match(rest, "(%S+)%s+(%S+)%s+(%S+)")
			table.insert(vn, { tonumber(x), tonumber(y), tonumber(z) })
		elseif tag == "o" then
			current = { name = rest, keys = {}, verts = {}, tris = {} }
			groups[rest] = current
			table.insert(order, rest)
		elseif tag == "f" then
			local corners = {}
			for corner in string.gmatch(rest, "%S+") do
				local index = current.keys[corner]
				if not index then
					local a, b, c = string.match(corner, "^(%d*)/?(%d*)/?(%d*)$")
					table.insert(current.verts, {
						v[tonumber(a)],
						if b ~= "" then vt[tonumber(b)] else nil,
						if c ~= "" then vn[tonumber(c)] else nil,
					})
					index = #current.verts - 1
					current.keys[corner] = index
				end
				table.insert(corners, index)
			end
			for i = 2, #corners - 1 do
				table.insert(current.tris, corners[1])
				table.insert(current.tris, corners[i])
				table.insert(current.tris, corners[i + 1])
			end
		end
	end
	return groups, order
end

local function toGlb(species: string, groups, order): buffer
	-- Lay out the binary data: per piece, positions, normals, UVs, then triangle indices.
	local views, accessors, meshes, nodes, materials = {}, {}, {}, {}, {}
	local binSize = 0
	local writes = {}
	local function addView(byteLength: number, writer: (buffer, number) -> ())
		table.insert(views, { buffer = 0, byteOffset = binSize, byteLength = byteLength })
		table.insert(writes, { offset = binSize, writer = writer })
		binSize += byteLength -- every element is 4 bytes, so views stay 4-byte aligned
		return #views - 1
	end
	for _, name in order do
		local g = groups[name]
		local n = #g.verts
		local min, max = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
		for _, vert in g.verts do
			for i = 1, 3 do
				min[i] = math.min(min[i], vert[1][i])
				max[i] = math.max(max[i], vert[1][i])
			end
		end
		local pos = addView(n * 12, function(b, o)
			for i, vert in g.verts do
				local p = vert[1]
				buffer.writef32(b, o + (i - 1) * 12, p[1])
				buffer.writef32(b, o + (i - 1) * 12 + 4, p[2])
				buffer.writef32(b, o + (i - 1) * 12 + 8, p[3])
			end
		end)
		local nrm = addView(n * 12, function(b, o)
			for i, vert in g.verts do
				local p = vert[3] or { 0, 1, 0 }
				buffer.writef32(b, o + (i - 1) * 12, p[1])
				buffer.writef32(b, o + (i - 1) * 12 + 4, p[2])
				buffer.writef32(b, o + (i - 1) * 12 + 8, p[3])
			end
		end)
		local uv = addView(n * 8, function(b, o)
			for i, vert in g.verts do
				local t = vert[2] or { 0, 0 }
				buffer.writef32(b, o + (i - 1) * 8, t[1])
				buffer.writef32(b, o + (i - 1) * 8 + 4, 1 - t[2]) -- glTF UVs start at the top
			end
		end)
		local idx = addView(#g.tris * 4, function(b, o)
			for i, t in g.tris do
				buffer.writeu32(b, o + (i - 1) * 4, t)
			end
		end)
		local base = #accessors
		table.insert(
			accessors,
			{ bufferView = pos, componentType = 5126, count = n, type = "VEC3", min = min, max = max }
		)
		table.insert(accessors, { bufferView = nrm, componentType = 5126, count = n, type = "VEC3" })
		table.insert(accessors, { bufferView = uv, componentType = 5126, count = n, type = "VEC2" })
		table.insert(accessors, { bufferView = idx, componentType = 5125, count = #g.tris, type = "SCALAR" })
		table.insert(
			materials,
			{ name = name, pbrMetallicRoughness = { metallicFactor = 0, roughnessFactor = 1 } }
		)
		table.insert(meshes, {
			name = name,
			primitives = {
				{
					attributes = { POSITION = base, NORMAL = base + 1, TEXCOORD_0 = base + 2 },
					indices = base + 3,
					material = #materials - 1,
				},
			},
		})
		table.insert(nodes, { name = name, mesh = #meshes - 1 })
	end
	local children = {}
	for i = 0, #nodes - 1 do
		table.insert(children, i)
	end
	table.insert(nodes, { name = species, children = children })

	local json = serde.encode("json", {
		asset = { version = "2.0", generator = "tools/trees-to-glb.luau" },
		scene = 0,
		scenes = { { name = species, nodes = { #nodes - 1 } } },
		nodes = nodes,
		meshes = meshes,
		materials = materials,
		accessors = accessors,
		bufferViews = views,
		buffers = { { byteLength = binSize } },
	})
	json ..= string.rep(" ", (4 - #json % 4) % 4)

	local total = 12 + 8 + #json + 8 + binSize
	local b = buffer.create(total)
	buffer.writeu32(b, 0, 0x46546C67) -- "glTF"
	buffer.writeu32(b, 4, 2)
	buffer.writeu32(b, 8, total)
	buffer.writeu32(b, 12, #json)
	buffer.writeu32(b, 16, 0x4E4F534A) -- "JSON"
	buffer.writestring(b, 20, json)
	local binStart = 20 + #json
	buffer.writeu32(b, binStart, binSize)
	buffer.writeu32(b, binStart + 4, 0x004E4942) -- "BIN"
	for _, w in writes do
		w.writer(b, binStart + 8 + w.offset)
	end
	return b
end

if not fs.isDir("build/upload") then
	fs.writeDir("build/upload")
end
for _, species in SPECIES do
	local groups, order = parseObj(fs.readFile(`assets/trees/{species}.obj`))
	fs.writeFile(`build/upload/{species}.glb`, toGlb(species, groups, order))
	local parts = {}
	for _, name in order do
		table.insert(parts, `{name} {#groups[name].tris // 3} tris`)
	end
	print(`build/upload/{species}.glb: {table.concat(parts, ", ")}`)
end
