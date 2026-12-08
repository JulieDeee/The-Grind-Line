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

-- Phone clock from minutes after midnight, 12-hour without AM/PM: 581 -> "9:41", 870 -> "2:30",
-- 0 -> "12:00".
function Format.clock(minutesAfterMidnight: number): string
	local total = math.floor(minutesAfterMidnight) % (24 * 60)
	local hours, minutes = total // 60, total % 60
	local h12 = if hours % 12 == 0 then 12 else hours % 12
	return string.format("%d:%02d", h12, minutes)
end

return Format
