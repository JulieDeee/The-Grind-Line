--!strict
-- Number formatting for the UI. Pure Luau (testable with Lune).

local Format = {}

-- 1275 -> "$1,275", -50 -> "-$50"
function Format.cash(amount: number): string
	local whole = math.floor(math.abs(amount) + 0.5)
	local digits = tostring(whole)
	local withCommas = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if withCommas:sub(1, 1) == "," then
		withCommas = withCommas:sub(2)
	end
	return (if amount < 0 and whole > 0 then "-$" else "$") .. withCommas
end

return Format
