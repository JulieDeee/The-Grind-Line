--!strict
-- Studio's made-up Robux receipts and a refused save (2026-12-19, for QA's
-- docs/gameplay/PLAYER_DATA_FIX_CHECK.md, rows G1–G4). No requires and no Roblox APIs (Lune tests).
--
-- Studio can't buy a Robux wallpaper for real, and the command bar gets its own copy of every
-- module, so calling WallpaperService from it never reaches the players in the game. These two
-- ServerStorage attributes can be set from anywhere during Play (the command bar, a plugin), and
-- the running game reacts (DevService):
--   * game.ServerStorage:SetAttribute("StudioReceipt", "send") sends one made-up receipt through
--     the game's own receipt handler (WallpaperService.processReceipt), for the first Robux
--     wallpaper the player doesn't own, with a new purchase id. Words that change it:
--       id=<text>         the purchase id (the same id again resends it, for the same player and
--                         product it was first sent for: G2b, G3a)
--       wallpaper=<id>    a wallpaper by its id
--       pack=<id>         an icon pack by its id (2026-12-20; a Robux pack once its developer
--                         product is listed in Config/IconPacks)
--       product=<number>  a developer product by number (one that's neither a wallpaper nor an
--                         icon pack: G2d)
--       user=<number>     the receipt's PlayerId (someone who isn't in the server: G2c)
--       twice             the same receipt twice at once (G3b)
--       leave             the player leaves 1 s after it's sent (G4; with StudioSaveFail on, that's
--                         before the save is written)
--     The game clears the attribute once it has read it, so the same words can be sent again.
--   * game.ServerStorage:SetAttribute("StudioSaveFail", true) makes every save count as refused
--     until it's set back to nil or false: a receipt waits, retrying every 10 s, the way it would if
--     the DataStore refused (G2a, G4). Only the receipt's wait sees it; the save itself is untouched.
-- Each answer is printed, "[StudioReceipt] a1 (Vinyl Fire): PurchaseGranted after 0.4 s", and put
-- on ServerStorage's StudioReceiptLast. When a player leaves with a receipt still waiting, whether
-- the save released then holds it is printed too.
-- Only in Studio: the published game never connects any of this.

local StudioReceipt = {}

StudioReceipt.ATTRIBUTE = "StudioReceipt"
StudioReceipt.SAVE_FAIL = "StudioSaveFail"
StudioReceipt.LAST = "StudioReceiptLast"
StudioReceipt.LEAVE_AFTER = 1 -- seconds
StudioReceipt.ID_MAX = 40

export type Spec = {
	id: string?,
	wallpaper: string?,
	pack: string?,
	product: number?,
	user: number?,
	twice: boolean,
	leave: boolean,
}

-- The attribute's words as a request, or nil and what it couldn't read.
function StudioReceipt.parse(value: unknown): (Spec?, string?)
	if type(value) ~= "string" then
		return nil, "not text"
	end
	local spec: Spec = { twice = false, leave = false }
	for word in value:gmatch("%S+") do
		local key, rest = word:match("^(%a+)=(.+)$")
		local lower = word:lower()
		if key then
			key = key:lower()
			if key == "id" then
				if #rest > StudioReceipt.ID_MAX or not rest:match("^[%w%-_]+$") then
					return nil, `"{word}": an id is letters, digits, - and _, at most {StudioReceipt.ID_MAX}`
				end
				spec.id = rest
			elseif key == "wallpaper" then
				spec.wallpaper = rest
			elseif key == "pack" then
				spec.pack = rest
			elseif key == "product" or key == "user" then
				local n = tonumber(rest)
				if not n or n ~= math.floor(n) or n <= 0 then
					return nil, `"{word}": a whole number`
				end
				if key == "product" then
					spec.product = n
				else
					spec.user = n
				end
			else
				return nil, `"{word}": unknown`
			end
		elseif lower == "send" then
			continue
		elseif lower == "twice" then
			spec.twice = true
		elseif lower == "leave" then
			spec.leave = true
		else
			return nil, `"{word}": unknown`
		end
	end
	local picked = (if spec.wallpaper then 1 else 0)
		+ (if spec.pack then 1 else 0)
		+ (if spec.product then 1 else 0)
	if picked > 1 then
		return nil, "one of wallpaper=, pack= or product="
	end
	return spec, nil
end

-- What StudioReceiptLast shows: Roblox refuses attribute text over 50 characters.
function StudioReceipt.summary(id: string, decision: string, seconds: number): string
	local s = `{id}: {decision} {string.format("%.1f", seconds)}s`
	return if #s > 50 then s:sub(1, 50) else s
end

return StudioReceipt
