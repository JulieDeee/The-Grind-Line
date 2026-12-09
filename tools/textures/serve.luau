--!strict
-- Serves tools/textures/out on http://localhost:34999 so Studio can upload the textures.
local fs = require("@lune/fs")
local net = require("@lune/net")

local PORT = 34999

net.serve(PORT, function(request)
	local name = request.path:match("^/([%w_%-]+%.png)$")
	local path = name and `tools/textures/out/{name}`
	if path and fs.isFile(path) then
		return { status = 200, headers = { ["Content-Type"] = "image/png" }, body = fs.readFile(path) }
	end
	return { status = 404, body = "not found" }
end)
print(`serving tools/textures/out on http://localhost:{PORT}`)
