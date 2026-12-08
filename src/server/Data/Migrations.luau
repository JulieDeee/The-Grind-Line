--!strict
-- Upgrades saved data from older versions, one step at a time.
-- No Roblox APIs and no requires, so it can be unit-tested with Lune.
--
-- To change the shape of saved data:
--   1. Bump CURRENT_VERSION.
--   2. Add STEPS[old] = function(data) ... end that converts version old -> old + 1.
--   3. Never edit or remove an existing step once it has shipped.

local Migrations = {}

Migrations.CURRENT_VERSION = 1

-- STEPS[n] upgrades data from version n to version n + 1.
Migrations.STEPS = {} :: { [number]: (data: any) -> () }

-- Returns ok, message. Not ok means the data must not be used (e.g. it was saved by a newer
-- server version than this one); the caller should end the session and kick the player.
function Migrations.run(
	data: any,
	steps: { [number]: (data: any) -> () }?,
	currentVersion: number?
): (boolean, string?)
	local allSteps = steps or Migrations.STEPS
	local current = currentVersion or Migrations.CURRENT_VERSION

	if type(data) ~= "table" then
		return false, "data is not a table"
	end

	local version = data.DataVersion
	if type(version) ~= "number" then
		-- Profiles created before versioning existed are treated as version 1.
		version = 1
	end

	if version > current then
		return false, `data version {version} is newer than server version {current}`
	end

	while version < current do
		local step = allSteps[version]
		if not step then
			return false, `missing migration step {version} -> {version + 1}`
		end
		step(data)
		version += 1
		data.DataVersion = version
	end

	data.DataVersion = version
	return true, nil
end

return Migrations
