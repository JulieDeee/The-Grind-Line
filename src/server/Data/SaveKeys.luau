--!strict
-- Which save a server opens (Level 11, 2026-12-19). No requires and no Roblox APIs (Lune tests).
--
-- Studio plays as the developer's own account, in the same data store as the published game. So
-- that nothing done in Studio (a newer save version, DevService's SetLevel or Reset, test
-- purchases) ever changes a real save, Studio uses its own copy of each save:
--   * the published game opens "Player_<id>", as it always has;
--   * Studio opens "Studio_Player_<id>". The first time, it's filled with a copy of the real save,
--     which Studio only ever reads (ProfileStore:GetAsync, a read-only view). From then on Studio's
--     progress stays in the copy;
--   * the dev panel's "Fresh copy" button sets StudioRecopy, and the next Studio play copies the real
--     save again.
--
-- The testers' shortcut (Level 11, approved by Julie 2026-12-19; TesterSaveService): a listed tester
-- in Grind Line Test may play a test save, "Tester_Player_<id>", that starts at Level 10 or 11
-- (Data/TesterStart). While they do, their own save isn't opened at all, so the shortcut never
-- touches real progress. Studio's test saves are "Studio_Tester_Player_<id>", apart from both.

local SaveKeys = {}

SaveKeys.REAL_PREFIX = "Player_"
SaveKeys.STUDIO_PREFIX = "Studio_Player_"
SaveKeys.TESTER_PREFIX = "Tester_Player_"

-- The published game's key for a player.
function SaveKeys.real(userId: number): string
	return `{SaveKeys.REAL_PREFIX}{userId}`
end

-- The key this server opens: the real one, or Studio's copy. `tester`: a listed tester's test save
-- (Grind Line Test's, or Studio's own).
function SaveKeys.session(userId: number, isStudio: boolean, tester: boolean?): string
	if tester then
		return if isStudio
			then `Studio_{SaveKeys.TESTER_PREFIX}{userId}`
			else `{SaveKeys.TESTER_PREFIX}{userId}`
	end
	return if isStudio then `{SaveKeys.STUDIO_PREFIX}{userId}` else SaveKeys.real(userId)
end

-- Where a tester's choice of save is kept (TesterSaveService's own small store, never the saves'):
-- Studio's under its own key, so a Studio test never changes which save Grind Line Test opens.
function SaveKeys.testerChoice(userId: number, isStudio: boolean): string
	return if isStudio then `Studio_{userId}` else tostring(userId)
end

-- Whether a Studio copy is to be filled from the real save: one never played or copied yet (a
-- fresh template), or one asked for again from the dev panel.
function SaveKeys.needsCopy(data: any): boolean
	if type(data) ~= "table" then
		return false
	end
	if data.StudioRecopy == true then
		return true
	end
	return data.FirstJoinTime == 0 and data.StudioCopiedAt == nil
end

local function deepCopy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for k, v in value do
		out[k] = deepCopy(v)
	end
	return out
end

-- Fills a Studio copy (`target`, the open profile's Data) with the real save: every field deep
-- copied, nothing shared, and anything the copy had before removed. Fields only the template has
-- are filled in afterwards by Reconcile, as for any old save. The real save isn't touched.
function SaveKeys.fill(target: { [any]: any }, real: { [any]: any }, now: number)
	for k in target do
		target[k] = nil
	end
	for k, v in real do
		target[k] = deepCopy(v)
	end
	target.StudioRecopy = nil
	target.StudioCopiedAt = now
end

return SaveKeys
