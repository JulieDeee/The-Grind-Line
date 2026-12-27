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

-- A whole number: 1204 -> "1,204".
function Format.count(n: number): string
	return Format.cash(math.abs(n)):sub(2)
end

-- Roblox's own Robux icon. It is a character (U+E002) that Roblox's fonts draw, Builder Sans
-- included. Julie chose it over "R$" for every Robux price on 2026-12-18.
Format.ROBUX_ICON = utf8.char(0xE002)

-- A Robux price: 5 -> "<icon> 5", 1500 -> "<icon> 1,500".
function Format.robux(amount: number): string
	local digits = Format.cash(math.abs(amount)):sub(2)
	return `{Format.ROBUX_ICON} {digits}`
end

-- Phone clock from minutes after midnight, 12-hour without AM/PM: 581 -> "9:41", 870 -> "2:30",
-- 0 -> "12:00".
function Format.clock(minutesAfterMidnight: number): string
	local total = math.floor(minutesAfterMidnight) % (24 * 60)
	local hours, minutes = total // 60, total % 60
	local h12 = if hours % 12 == 0 then 12 else hours % 12
	return string.format("%d:%02d", h12, minutes)
end

-- How long ago something happened, for lists like Bank payments: 30 -> "Just now",
-- 300 -> "5 min ago", 7200 -> "2 hr ago", 100000 -> "Yesterday", 300000 -> "3 days ago".
function Format.ago(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	if s < 60 then
		return "Just now"
	elseif s < 3600 then
		return `{s // 60} min ago`
	elseif s < 86400 then
		return `{s // 3600} hr ago`
	elseif s < 2 * 86400 then
		return "Yesterday"
	end
	return `{s // 86400} days ago`
end

-- A day in the player's own time zone, from os.time(): "Dec 26", or "December 26, 2026" when `long`. Empty
-- when there's none to show (and in Lune, which has no DateTime).
function Format.date(at: number, long: boolean?): string
	if at <= 0 then
		return ""
	end
	local ok, text = pcall(function()
		return DateTime.fromUnixTimestamp(at):FormatLocalTime(if long then "LL" else "MMM D", "en-us")
	end)
	return if ok then text else ""
end

-- Studs to a short distance for the job marker, using Roblox's usual 1 stud = 0.28 m:
-- 150 -> "42 m". Very close reads "Here".
function Format.distance(studs: number): string
	local metres = math.floor(math.max(0, studs) * 0.28 + 0.5)
	return if metres < 1 then "Here" else `{metres} m`
end

return Format
