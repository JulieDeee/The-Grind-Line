--!strict
-- The vehicle library's upload helper (docs/world/VEHICLE_LIBRARY.md section 14). Studio can't
-- save a picture or a mesh it makes, so it sends them here and this writes them as files in
-- assets/vehicles (the folder approved for uploads in Studio's MCP Permissions). From there the
-- MCP's open_cloud_invoke uploads them with the Assets API, or upload_image takes them by URL.
--
--   lune run tools/vehicle-assets/helper        (from the project folder; stop it with Ctrl+C)
--
-- On http://localhost:34999 (the one address on Studio's allow list for agents):
--   POST /png?name=N&w=W&h=H&part=I&of=K   the body is part I (1..K) of the picture's RGBA pixels,
--                                          base64; when all K have come, it writes N.png
--   POST /glb?name=N&part=I&of=K           part I of a JSON text (below); then writes N.glb
--   GET  /N.png or /N.glb                  serves a written file
--   GET  /ping                             answers "ok"
--   GET  /tool/N.luau                      serves tools/vehicle-perf/N.luau (the measuring scripts)
--   GET  /kit/VehicleKit.luau              serves tools/westbridge-build/VehicleKit.luau
-- The JSON for a GLB: { "meshes": [ { "name": "...", "positions": [x, y, z, ...],
--   "normals": [...], "uvs": [u, v, ...], "indices": [a, b, c, ...] }, ... ] }, one node each.
-- Names are kept, so each mesh comes back as a MeshPart of that name. Units don't matter: the
-- library sets each MeshPart's Size to the pieces' own extents, which scales the mesh to fit.
local fs = require("@lune/fs")
local net = require("@lune/net")
local serde = require("@lune/serde")

local PORT = 34999
local OUT = "assets/vehicles"

-- base64 -----------------------------------------------------------------------------------------
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local DEC: { [number]: number } = {}
for i = 1, 64 do
	DEC[string.byte(B64, i)] = i - 1
end
local function unbase64(s: string): string
	s = string.gsub(s, "[^%w%+/]", "")
	local n = #s
	local out = buffer.create(math.floor(n * 3 / 4) + 3)
	local o, i = 0, 1
	while i + 3 <= n do
		local a, b, c, d = DEC[string.byte(s, i)], DEC[string.byte(s, i + 1)], DEC[string.byte(s, i + 2)], DEC[string.byte(s, i + 3)]
		local v = bit32.bor(bit32.lshift(a, 18), bit32.lshift(b, 12), bit32.lshift(c, 6), d)
		buffer.writeu8(out, o, bit32.rshift(v, 16))
		buffer.writeu8(out, o + 1, bit32.band(bit32.rshift(v, 8), 255))
		buffer.writeu8(out, o + 2, bit32.band(v, 255))
		o += 3
		i += 4
	end
	local rest = n - i + 1
	if rest == 2 then
		local v = bit32.bor(bit32.lshift(DEC[string.byte(s, i)], 18), bit32.lshift(DEC[string.byte(s, i + 1)], 12))
		buffer.writeu8(out, o, bit32.rshift(v, 16))
		o += 1
	elseif rest == 3 then
		local v = bit32.bor(bit32.lshift(DEC[string.byte(s, i)], 18), bit32.lshift(DEC[string.byte(s, i + 1)], 12), bit32.lshift(DEC[string.byte(s, i + 2)], 6))
		buffer.writeu8(out, o, bit32.rshift(v, 16))
		buffer.writeu8(out, o + 1, bit32.band(bit32.rshift(v, 8), 255))
		o += 2
	end
	return buffer.readstring(out, 0, o)
end

-- PNG (RGBA, 8 bits) -----------------------------------------------------------------------------
local crcTable: { [number]: number } = {}
for i = 0, 255 do
	local c = i
	for _ = 1, 8 do
		c = if bit32.band(c, 1) == 1 then bit32.bxor(0xEDB88320, bit32.rshift(c, 1)) else bit32.rshift(c, 1)
	end
	crcTable[i] = c
end
local function crc32(s: string): number
	local c = 0xFFFFFFFF
	for i = 1, #s do
		c = bit32.bxor(crcTable[bit32.band(bit32.bxor(c, string.byte(s, i)), 0xFF)], bit32.rshift(c, 8))
	end
	return bit32.bxor(c, 0xFFFFFFFF)
end
local function chunk(kind: string, data: string): string
	return string.pack(">I4", #data) .. kind .. data .. string.pack(">I4", crc32(kind .. data))
end
local function png(w: number, h: number, rgba: string): string
	assert(#rgba == w * h * 4, `expected {w * h * 4} bytes of pixels, got {#rgba}`)
	local stride = 1 + w * 4
	local raw = buffer.create(h * stride)
	local src = buffer.fromstring(rgba)
	for y = 0, h - 1 do
		buffer.writeu8(raw, y * stride, 0) -- no filter
		buffer.copy(raw, y * stride + 1, src, y * w * 4, w * 4)
	end
	return "\137PNG\r\n\26\n"
		.. chunk("IHDR", string.pack(">I4I4BBBBB", w, h, 8, 6, 0, 0, 0))
		.. chunk("IDAT", serde.compress("zlib", buffer.tostring(raw)))
		.. chunk("IEND", "")
end

-- GLB (glTF 2.0, binary) -------------------------------------------------------------------------
local function glb(data: any): string
	local bin = {}
	local binLen = 0
	local views, accessors, meshes, nodes = {}, {}, {}, {}
	local function add(values: { number }, kind: string, comps: number, float: boolean, target: number)
		local b = buffer.create(#values * 4)
		local lo, hi = {}, {}
		for c = 1, comps do
			lo[c], hi[c] = math.huge, -math.huge
		end
		for i, v in values do
			if float then
				buffer.writef32(b, (i - 1) * 4, v)
			else
				buffer.writeu32(b, (i - 1) * 4, v)
			end
			local c = (i - 1) % comps + 1
			lo[c], hi[c] = math.min(lo[c], v), math.max(hi[c], v)
		end
		table.insert(bin, buffer.tostring(b))
		table.insert(views, { buffer = 0, byteOffset = binLen, byteLength = #values * 4, target = target })
		binLen += #values * 4
		local acc: any = { bufferView = #views - 1, componentType = if float then 5126 else 5125, count = #values // comps, type = kind }
		if kind == "VEC3" and float then
			acc.min, acc.max = lo, hi
		end
		table.insert(accessors, acc)
		return #accessors - 1
	end
	for _, m in data.meshes do
		local attrs: any = { POSITION = add(m.positions, "VEC3", 3, true, 34962) }
		if m.normals and #m.normals > 0 then
			attrs.NORMAL = add(m.normals, "VEC3", 3, true, 34962)
		end
		if m.uvs and #m.uvs > 0 then
			attrs.TEXCOORD_0 = add(m.uvs, "VEC2", 2, true, 34962)
		end
		local idx = add(m.indices, "SCALAR", 1, false, 34963)
		table.insert(meshes, { name = m.name, primitives = { { attributes = attrs, indices = idx, mode = 4 } } })
		table.insert(nodes, { name = m.name, mesh = #meshes - 1 })
	end
	local nodeList = {}
	for i = 1, #nodes do
		nodeList[i] = i - 1
	end
	local json = serde.encode("json", {
		asset = { version = "2.0", generator = "The Grind Line vehicle library helper" },
		scene = 0,
		scenes = { { nodes = nodeList } },
		nodes = nodes,
		meshes = meshes,
		accessors = accessors,
		bufferViews = views,
		buffers = { { byteLength = binLen } },
	})
	json ..= string.rep(" ", (4 - #json % 4) % 4)
	local binary = table.concat(bin)
	binary ..= string.rep("\0", (4 - #binary % 4) % 4)
	local total = 12 + 8 + #json + 8 + #binary
	return string.pack("<I4I4I4", 0x46546C67, 2, total)
		.. string.pack("<I4I4", #json, 0x4E4F534A) .. json
		.. string.pack("<I4I4", #binary, 0x004E4942) .. binary
end

-- the server -------------------------------------------------------------------------------------
local parts: { [string]: { [number]: string } } = {}

local function query(path: string): (string, { [string]: string })
	local base, q = string.match(path, "^([^?]*)%??(.*)$")
	local t = {}
	-- selene: allow(manual_table_clone)
	for k, v in string.gmatch(q or "", "([^&=]+)=([^&]*)") do
		t[k] = v
	end
	return base or path, t
end

local function collect(key: string, q: { [string]: string }, body: string): string?
	local i, of = tonumber(q.part) or 1, tonumber(q.of) or 1
	parts[key] = parts[key] or {}
	parts[key][i] = body
	for k = 1, of do
		if not parts[key][k] then
			return nil
		end
	end
	local whole = table.concat(parts[key], "", 1, of)
	parts[key] = nil
	return whole
end

if not fs.isDir(OUT) then
	fs.writeDir(OUT)
end

net.serve(PORT, function(request)
	local path, q = query(request.path)
	for k, v in request.query or {} do
		q[k] = v
	end
	local name = q.name and string.match(q.name, "^[%w_%-]+$")
	if request.method == "GET" then
		if path == "/ping" then
			return { status = 200, body = "ok" }
		end
		-- the measuring scripts, so Studio runs exactly the committed text (tools/vehicle-perf)
		local tool = string.match(path, "^/tool/([%w_%-]+)%.luau$")
		if tool and fs.isFile(`tools/vehicle-perf/{tool}.luau`) then
			return { status = 200, headers = { ["Content-Type"] = "text/plain" }, body = fs.readFile(`tools/vehicle-perf/{tool}.luau`) }
		end
		-- the vehicle kit, so Studio's copy is exactly the file on disk
		if path == "/kit/VehicleKit.luau" then
			return { status = 200, headers = { ["Content-Type"] = "text/plain" }, body = fs.readFile("tools/westbridge-build/VehicleKit.luau") }
		end
		local file = string.match(path, "^/([%w_%-]+%.png)$") or string.match(path, "^/([%w_%-]+%.glb)$")
		if file and fs.isFile(`{OUT}/{file}`) then
			local kind = if string.sub(file, -4) == ".png" then "image/png" else "model/gltf-binary"
			return { status = 200, headers = { ["Content-Type"] = kind }, body = fs.readFile(`{OUT}/{file}`) }
		end
		return { status = 404, body = "not found" }
	elseif request.method == "POST" and name and path == "/png" then
		local whole = collect("png:" .. name, q, request.body)
		if not whole then
			return { status = 200, body = `part {q.part} of {q.of}` }
		end
		local ok, file = pcall(png, tonumber(q.w) :: number, tonumber(q.h) :: number, unbase64(whole))
		if not ok then
			return { status = 400, body = tostring(file) }
		end
		fs.writeFile(`{OUT}/{name}.png`, file)
		print(`wrote {OUT}/{name}.png ({#file // 1024} KB)`)
		return { status = 200, body = `saved {name}.png {#file}` }
	elseif request.method == "POST" and name and path == "/glb" then
		local whole = collect("glb:" .. name, q, request.body)
		if not whole then
			return { status = 200, body = `part {q.part} of {q.of}` }
		end
		local ok, file = pcall(function()
			return glb(serde.decode("json", whole))
		end)
		if not ok then
			return { status = 400, body = tostring(file) }
		end
		fs.writeFile(`{OUT}/{name}.glb`, file)
		print(`wrote {OUT}/{name}.glb ({#file // 1024} KB)`)
		return { status = 200, body = `saved {name}.glb {#file}` }
	end
	return { status = 404, body = "not found" }
end)
print(`vehicle asset helper: writing to {OUT}, on http://localhost:{PORT}`)
