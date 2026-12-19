--!strict
-- Serves wallpapers/upload (the 576x1024 pictures) and wallpapers/upload/thumbs (the 216x384
-- thumbnails) on http://localhost:34999, so Studio can upload them (Studio MCP upload_image), e.g.
--   http://localhost:34999/F11_BlueHour.jpg
--   http://localhost:34999/thumbs/F11_BlueHour.jpg
-- Run from the project folder: lune run tools/wallpapers/serve   (tools/wallpapers/prepare.ps1 makes them)
-- If another program already uses 34999, give another port: lune run tools/wallpapers/serve 35099
local fs = require("@lune/fs")
local net = require("@lune/net")
local process = require("@lune/process")

local PORT = tonumber(process.args[1]) or 34999

net.serve(PORT, function(request)
	local folder, name = request.path:match("^/(thumbs/)([%w_%-]+%.jpg)$")
	if not name then
		folder, name = "", request.path:match("^/([%w_%-]+%.jpg)$")
	end
	local path = name and `wallpapers/upload/{folder}{name}`
	if path and fs.isFile(path) then
		return { status = 200, headers = { ["Content-Type"] = "image/jpeg" }, body = fs.readFile(path) }
	end
	return { status = 404, body = "not found" }
end)
print(`serving wallpapers/upload on http://localhost:{PORT}`)
