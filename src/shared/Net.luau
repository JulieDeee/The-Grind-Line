--!strict
-- Single place where every RemoteEvent / RemoteFunction is declared.
-- The server creates them; clients wait for them. Unknown names error immediately.
--
-- Rule: clients send intents ("I pulled weed #12"), never results ("pay me $50").
-- Every server handler must type-check its arguments and be rate-limited.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "Remotes"

local Net = {}

-- name -> class
local DEFINITIONS: { [string]: "RemoteEvent" | "RemoteFunction" } = {
	-- Studio-only test helper: (action: string, arg: any?). The server ignores it outside Studio.
	DevAction = "RemoteEvent",
	-- Server -> client: (text: string) a Studio dev panel report (who can call, reservations...).
	DevReport = "RemoteEvent",
	-- Server -> client: the player's Bank payments (newest first), sent after every change.
	BankHistory = "RemoteEvent",
	-- Client asks once on join for the same list. No arguments.
	GetBankHistory = "RemoteFunction",
	-- Server -> client: the player's calls (ringing, active job, recent), sent after every change.
	CallUpdate = "RemoteEvent",
	-- Client asks once on join for the same state. No arguments.
	GetCalls = "RemoteFunction",
	-- Client -> server: ("Accept" | "Decline" | "CallBack", callId: string).
	CallAction = "RemoteEvent",
	-- Client -> server: ("Vibrate" | "EventReminders" | "RotatePortrait" | "PhoneExpanded" |
	-- "ShowEarnings", on: boolean) or ("InviteFrom", "Everyone" | "Friends" | "NoOne"): a phone
	-- setting. Saved; the player's attribute of the same name shows the saved value.
	SetSetting = "RemoteEvent",
	-- Server -> client: the active job ({ npcId, jobId, address, target, phase, step, clearedCount,
	-- needed, minimum }; the counts are for the current step: needed is all its spots, minimum what
	-- lets the player move on) or nil, plus an optional message to show.
	JobUpdate = "RemoteEvent",
	-- Client -> server: ({ number }) the spots the player just cleared (indices into the spots list
	-- WorkUpdate sent when the work started).
	JobAction = "RemoteEvent",
	-- Server -> client: (step, cleared, total, refused: { number }, minimum) after each JobAction or
	-- JobCommand. The counts are for the step being worked on (it may have just moved on); from
	-- `minimum` on, the player may move on (Next step / Finish job).
	JobProgress = "RemoteEvent",
	-- Client -> server: ("MoveOn" | "Quit"). MoveOn: Next step / Finish job once the current step has
	-- its minimum. Quit: abandon the job (the player confirmed it; −1 star).
	JobCommand = "RemoteEvent",
	-- Server -> client: a finished job's reward ({ npcId, jobId, pay, tip, tipShare, total, quality
	-- (0-100), tier, xp, stars, level, leveledUp }). pay is the base pay; total = pay + tip.
	JobReward = "RemoteEvent",
	-- Server -> every client: (ownerUserId, work | nil, finished?) a job's work started
	-- ({ callId, siteId, jobId, spots, normals, steps, cleared }) or ended (normals: which way each spot
	-- faces). Everyone sees the tall grass, weeds, flowers...
	WorkUpdate = "RemoteEvent",
	-- Server -> every client: (ownerUserId, { number }) spots the server accepted as cleared, and the
	-- leftovers it tidied away when a step was done.
	WorkCleared = "RemoteEvent",
	-- Client asks once on join for the work already going on: { [ownerUserId as string]: work }, and
	-- finished work that still shows (planted beds, a mowed lawn, a clean car): { [siteId]: work }
	-- (every spot cleared).
	GetWork = "RemoteFunction",
	-- Server -> client: the player's Contacts, whenever they change (see ContactService).
	ContactsUpdate = "RemoteEvent",
	-- Client asks once: the same list.
	GetContacts = "RemoteFunction",
	-- Client -> server: (itemId: string) buy an item (InventoryService). Returns { ok, reason?,
	-- message?, placed? }. Price, level and availability come from the server's Config/Items, never the
	-- client. `placed` (furniture): is it out in the player's home, or were its places all taken?
	BuyItem = "RemoteFunction",
	-- Client -> server: (bundleId: string) buy a bundle's missing items in one payment (Milestone 7A,
	-- the Professional Bicycle Delivery Kit). Returns { ok, reason?, message?, total? }.
	BuyBundle = "RemoteFunction",
	-- Client -> server: ("Fit" | "Remove", vehicleId, accessoryId) a cargo accessory on an owned
	-- vehicle (Milestone 7A, CargoService). Returns { ok, reason?, message? }.
	CargoAction = "RemoteFunction",
	-- Client -> server: (itemId: string) use an owned item for its slot, on every job it fits. Returns
	-- { ok, reason?, message? }.
	SelectItem = "RemoteFunction",
	-- Client asks once on join: { owned = { [itemId] = { boughtAt, price } }, equipped = { [slot] =
	-- itemId }, jobEquipped = {} (an old save's by-job choices; empty once the server has settled them) }.
	GetInventory = "RemoteFunction",
	-- Server -> client: the same, after every change.
	InventoryUpdate = "RemoteEvent",
	-- Phone wallpapers (Config/Wallpapers, WallpaperService). Client -> server: ("Use", id) put an
	-- owned or free one on the phone; ("Buy", id) buy a Cash one, or for a Robux one, ask Roblox to
	-- show its purchase prompt (the server grants it when the receipt comes). Returns { ok,
	-- message? }.
	WallpaperAction = "RemoteFunction",
	-- Server -> client: { current = id, owned = { [id] = true } } after every change.
	WallpaperUpdate = "RemoteEvent",
	-- Client asks once on join: the same.
	GetWallpapers = "RemoteFunction",
	-- Phone icon packs (2026-12-20; Config/IconPacks, IconPackService). Client -> server: ("Use",
	-- id) put an owned or free pack on the phone; ("Buy", id) buy a Cash one, or for a Robux one,
	-- ask Roblox to show its purchase prompt (the shared receipt handler grants it). Returns { ok,
	-- message? }.
	IconPackAction = "RemoteFunction",
	-- Server -> client: { current = id, owned = { [id] = true }, message? } after every change.
	IconPackUpdate = "RemoteEvent",
	-- Client asks once on join: the same.
	GetIconPacks = "RemoteFunction",
	-- Server -> client: community events (Milestone 5A, EventService). ({ EventView }) each event's
	-- phase and times plus this player's own part in it; sent on each change. ("Reminder", eventId)
	-- before one starts; ("Reward", { eventId, fitnessXp, playerXp, level, leveledUp }) after a
	-- confirmed completion.
	EventUpdate = "RemoteEvent",
	-- Client asks once on join: { EventView }.
	GetEvents = "RemoteFunction",
	-- Each EventView also carries this player's saved `stats` ({ joined, completed, distance }) and
	-- whether their `reminder` for it is on (the Community app, Milestone 5A.4).
	-- Client -> server: ("Leave", eventId) stop taking part (no penalty); ("Remind", eventId, on)
	-- switch that event's reminder on or off (saved).
	EventAction = "RemoteEvent",
	-- Server -> client: achievements (Milestone 5A.5, AchievementService). ("State", { loaded, owned
	-- = { [id] = { at, backfilled } }, stats = { [statId] = number }, card = { id } }) after every
	-- check (`card`: the medals the player picked for their card, still owned; empty until they pick);
	-- ("Unlocked", { id }) newly earned; ("Backfilled", { id }) credited on joining for earlier
	-- progress (one quiet notice).
	AchievementUpdate = "RemoteEvent",
	-- Client asks once on join: the same state.
	GetAchievements = "RemoteFunction",
	-- (Phone, Julie 2026-12-22: three medals on a player's card) Client -> server: ({ id }) the medals
	-- to show on their card, in their order -> the list the server kept (Util/MedalView.cleanPicks:
	-- known ids they own, each once, three at most; empty: their three best), or nil if not saved.
	SetCardMedals = "RemoteFunction",
	-- Client -> server: vehicles (Milestone 6, VehicleService). (action, vehicleId?): "Ride" (get
	-- on, bringing it over first if it's away), "Bring" (park it beside you), "GetOff" (park it
	-- here), "PutAway". The server checks ownership, level, jobs, events and the spot; the client
	-- never sets a speed or a position.
	VehicleAction = "RemoteEvent",
	-- Server -> client: { owned = { vehicleId }, out = vehicleId?, riding = boolean, parkedAt =
	-- Vector3?, message = string? } after every change (and a refusal's reason).
	VehicleUpdate = "RemoteEvent",
	-- Client asks once on join: the same state.
	GetVehicles = "RemoteFunction",
	-- Client -> server: driving (Vehicle Gameplay M1, DrivingService). (action, ...): "GetOut",
	-- "Reset" (upright on a clear spot), "Lamps" ({ lights, signal, brake, reverse }), "Horn"
	-- (on: boolean), "Answer" (userId, yes: boolean) to a ride request. The driver's device moves the
	-- vehicle; these never carry a position or a speed.
	DriveAction = "RemoteEvent",
	-- Server -> client: ("Seat", { role = "Driver" | "Passenger", model, name, id, seat }) or ("Seat", nil)
	-- after getting out; ("Request", { userId, name }) someone asks the owner for a ride;
	-- ("Notice", text).
	DriveUpdate = "RemoteEvent",
	-- (Level 14) Client -> server: driving a forklift (ForkliftService). (action, ...): "Lift" (the stop
	-- the forks are sent to), "Forks" (the stop they've reached), "PickUp" and "SetDown" ({ x, z,
	-- heading, lift }: the server checks it against where the forklift is), "PutBack", "Reset",
	-- "GetOut", "Horn" (on: boolean), "Bumped".
	ForkliftAction = "RemoteEvent",
	-- Server -> client: ("Begin", { building, model, pallets }) a forklift and its pallets are ready;
	-- ("In") and ("Out") of the seat; ("Work", { pallets, carrying, stop, said }) after every change;
	-- ("Aim", { pallet, to }?) what to show next; ("Accepts", { [pallet] = place }); ("Move", { x, z,
	-- heading }) put it there; ("Notice", text); ("End").
	ForkliftUpdate = "RemoteEvent",
	-- (Level 15) Client -> server: the row boats (BoatService). ("Stop"): stop rowing, back on the deck.
	BoatAction = "RemoteEvent",
	-- Server -> client: ("Begin", { model, name, course }) in a boat by the deck; ("Next", turn) which of the
	-- course's buoys is next; ("Move", { x, z, heading }) put it there; ("End") back on the deck.
	BoatUpdate = "RemoteEvent",
	-- (Level 15, RowingService; docs/gameplay/ROWING_SERVER.md) Rowing on Commons Lake. Client -> server: how it stands
	-- for this player; nil before the save loads.
	GetRowing = "RemoteFunction",
	-- Server -> client: ("State", view) the same after every change; ("Reward", { ... }) a finished row; ("Refused",
	-- text) why the Row button did nothing.
	RowingUpdate = "RemoteEvent",
	-- Client -> server: the private driving test panel (DriveTestService), testers only and only in
	-- Grind Line Test or Studio; refused for anyone else. (action, arg): "Hello", "Spawn" (id),
	-- "Reset", "Remove", "Site" (siteId), "Obstacle" (id), "ClearObstacles", "Forklift" (test), "EndForklift", "Row" (test).
	DriveTest = "RemoteEvent",
	-- Server -> client: (state) the panel's state, sent only to testers: { vehicles, sites, current,
	-- model, obstacles, message }.
	DriveTestUpdate = "RemoteEvent",
	-- (Level 11) Client -> server: the testers' save shortcut (TesterSaveService), testers only and
	-- only in Grind Line Test or Studio; refused for anyone else. (action, arg): "Hello", "New"
	-- (level), "Continue", "Own".
	TesterSave = "RemoteEvent",
	-- Server -> client: (state) the shortcut's state, sent only to testers: { test, level?, levels,
	-- studio, message? }.
	TesterSaveUpdate = "RemoteEvent",
	-- Server -> client: level unlocks (UnlockService, Util/Unlocks). ("State", { badges = { [appId]
	-- = count } }) the phone apps with new things in them; ("Card", { from, to, count, entries =
	-- { Unlocks.Entry }, nextLevel?, nextName? }) a level-up (or "New in Maplewood" when from ==
	-- to), sent when the player isn't on a job or in an event.
	UnlockUpdate = "RemoteEvent",
	-- Client -> server: ("Shown", to, count) the card was seen (it's never sent again); ("Seen",
	-- appId) the app was opened, so its badge goes.
	UnlockAction = "RemoteEvent",
	-- Client asks once its screen is ready: the State above (and any waiting card follows).
	GetUnlocks = "RemoteFunction",
	-- Your home (Milestone 7.2, HomeService). Client -> server: ("Place", placeId, itemId), ("Clear",
	-- placeId) or ("Restore"); returns { ok, message? }. (Home buying, 2026-12-27) A fourth value, homeId:
	-- which of the player's homes (none: the one they live in); `from` comes back if a piece was
	-- taken from another home.
	HomeAction = "RemoteFunction",
	-- Server -> client: { current = homeId, spots = { [spotId] = itemId }, decor = { [placeId] =
	-- itemId } } after every change (and once the save loads). While homes are for sale, `homes` too:
	-- every home the player has (docs/gameplay/HOME_BUYING_SERVER.md, section 4).
	HomeUpdate = "RemoteEvent",
	-- Client asks once on join: the same.
	GetHome = "RemoteFunction",
	-- Buying a home (2026-12-27, HomeBuyingService; docs/gameplay/HOME_BUYING_SERVER.md). The homes for sale,
	-- the player's cash and level, and what they could trade in; { open = false } while the switch is off.
	GetHomeMarket = "RemoteFunction",
	-- Client -> server: (action, request) with "Buy", "Bring", "Live", "Finish", "Look", "Visit" or
	-- "Answer"; returns { ok, reason?, message?, ... }.
	HomeDeal = "RemoteFunction",
	-- Server -> client: Mr. Lockwood's call, { group, from, seconds }; nil when it's over. Answered through
	-- HomeDeal's "Answer".
	HomeCall = "RemoteEvent",
	-- (Level 15, PropertyService; docs/gameplay/WHOLE_PROPERTIES_SERVER.md) Whole properties, in stops.
	-- Client -> server: how they stand for this player, { open, waiting, desk }; nil before the save loads.
	GetProperty = "RemoteFunction",
	-- Server -> client: (why, view, extra): "State" with the same after every change; "Desk" when they use the
	-- button at Mr. Langford's desk (`extra`: his card); "Call" while he calls (`extra`: the call; nil: over).
	PropertyUpdate = "RemoteEvent",
	-- Client -> server: (action, value?) with "CarryOn", "Later", "GiveUp", "Heard", "Come", "NotNow", "Take",
	-- "Regular" (value: "Yes" or "No") or "Close"; returns { ok, message?, ... }.
	PropertyAct = "RemoteFunction",
	-- (Level 17, CompanyService; docs/business/COMPANY_STEP_1.md section 4) A player's own company. How it stands for
	-- this player, { open, level, cash, prices, kinds, ready, places, company }; { open = false } while the switch is
	-- off, and nil before the save loads.
	GetCompany = "RemoteFunction",
	-- Client -> server: (action, request) with "Answer", "CheckName", "Register", "Unit", "Sign", "Start", "Later",
	-- "Skip", "End", "Rename" or "Kind"; returns { ok, reason?, message?, view }.
	CompanyAct = "RemoteFunction",
	-- Server -> client: (why, view, extra): "State", "Stop" or "Books" after a change; "Call" while Mr. Langford calls
	-- (`extra`: { npcId, line, seconds }; nil: over); "Desk" when they use a desk's button (`extra`: { desk, unit?,
	-- says?, at, near }); "Registered"; "Finished" after a contract's last stop (`extra`: { name, npcId, pay }).
	CompanyUpdate = "RemoteEvent",
	-- (Config/Helper, HelperService; off) The helper. Client -> server: what this player is offered, { open, have,
	-- offer ("Robux" | "Cash" | "Have" | nil), robux, cash }; { open = false } while the switch is off. `trial`: only for
	-- a tester, whether their trial helper is on.
	GetHelper = "RemoteFunction",
	-- Server -> client: the same, after a hire and after each job.
	HelperUpdate = "RemoteEvent",
	-- Client -> server: ("Hire") with cash, from Level 17; ("Trial", on) a tester's. Returns { ok, reason?, message? }.
	HelperAct = "RemoteFunction",
	-- Client -> server: { propName, ... } (at most 12) furniture or clothing pictures its screen needs. The server copies
	-- them into PlayerGui.HomePieces (this player only) and returns the names now held.
	RequestPieces = "RemoteFunction",
	-- Client -> server: { propName, ... } pieces the screen no longer needs (removed from HomePieces).
	ReleasePieces = "RemoteEvent",
	-- The Wardrobe (Milestone 7.3, WardrobeService). Client -> server: ("Wear", itemId), ("Remove",
	-- slot), ("Restore"), ("Preview", itemId) or ("EndPreview"); returns { ok, message?, preview? }.
	-- What's worn comes back in InventoryUpdate (`worn`).
	WardrobeAction = "RemoteFunction",
	-- (F07.3, ClothingLoader) Client -> server: ("Assets") -> { [itemId]: { mesh, image } } the 3D
	-- pieces' meshes and textures; ("Mine") -> { worn, owned } item ids, for a catalog too big to load
	-- whole at join (Util/ClothingPlan); ("Ready", { failed itemId }) once this screen has loaded the
	-- first part (a saved outfit waits for it; a piece whose picture failed stays off).
	WardrobeLoad = "RemoteFunction",
	-- The Messages app (Milestone 7.4, MessageService). Client -> server: the inbox,
	-- { list = { message }, unread }. Server -> client: MessagesUpdate with the same, when it changes.
	GetMessages = "RemoteFunction",
	MessagesUpdate = "RemoteEvent",
	-- Client -> server: ("Read", senderId) or ("ReadAll"); returns { ok, unread }.
	MessageAction = "RemoteFunction",
	-- The Skills app (Milestone 7.5, ProfessionalService). Client -> server: the work history,
	-- { level, summary, skills } (Util/WorkHistory). Server -> client: SkillsUpdate with the same,
	-- after every finished job.
	GetSkills = "RemoteFunction",
	SkillsUpdate = "RemoteEvent",
	-- (Milestone 10.4, RetentionService) Weekly goals. Client -> server: () -> { goals = { id, text,
	-- progress, target, done }, completed, weeks, endsIn }. Server -> client: GoalsUpdate with the same.
	GetGoals = "RemoteFunction",
	GoalsUpdate = "RemoteEvent",
	-- (Milestone 8, InviteService and PlayerCardService)
	-- Client -> server: () -> the other players here ({ userId, name, displayName, level, friend }),
	-- leaving out anyone either side has blocked.
	GetPeople = "RemoteFunction",
	-- Client -> server: (userId) -> that player's public profile (Util/PublicProfile Card) or nil.
	GetProfile = "RemoteFunction",
	-- Client -> server: (userId, kind "Event", eventId) -> { ok, message? }.
	SendInvite = "RemoteFunction",
	-- Client -> server: (inviteId, accept: boolean).
	InviteAnswer = "RemoteEvent",
	-- Server -> client: ("Invite", card) an invitation for you; ("Closed", inviteId) it's gone;
	-- ("Go", { name, x, y, z, radius }) you accepted: directions there; ("Note", text) about one you sent.
	SocialUpdate = "RemoteEvent",
	-- Client -> server: ({ userId }) the user ids this player has blocked on Roblox (this session).
	BlockList = "RemoteEvent",
	-- (Milestone 8.3) Server -> client: this week's Community Board (top 10, your own place, when
	-- it resets). Jobs finished only: no money, no rewards.
	LeaderboardUpdate = "RemoteEvent",
	-- (Milestone 9) Server -> client: ("Toast", text) skill level-ups and career news; ("Desk",
	-- view) a Community Center desk's choices; ("Career", view) the player's career after a change.
	CareerUpdate = "RemoteEvent",
	-- (Level 14) Server -> client: (why, view, message?) a taught course as it stands for this player
	-- (Util/TrainingRules.view). `why` is "Open" when they use its counter (its card comes up), and "State"
	-- on joining, at each new level and after every change. `message` is one short line to show. A view with
	-- `certificate` has one to show, once (2026-12-28).
	TrainingUpdate = "RemoteEvent",
	-- (Level 14) Client -> server: ("Start" or "Leave", course id). Passing is the server's. ("Seen", course id):
	-- the certificate has been on the screen, so it isn't sent again.
	TrainingAction = "RemoteEvent",
	-- (Milestone 9) Client -> server: ("Enroll", courseId), ("Drop"), ("Certify", certificationId).
	-- Every check is on the server.
	CareerAction = "RemoteEvent",
}

local function getFolder(): Folder
	if RunService:IsServer() then
		local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if not folder then
			folder = Instance.new("Folder")
			folder.Name = FOLDER_NAME
			folder.Parent = ReplicatedStorage
		end
		return folder :: Folder
	end
	return ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
end

local function get(name: string, expectedClass: string): Instance
	local class = DEFINITIONS[name]
	assert(class ~= nil, `Net: unknown remote "{name}"`)
	assert(class == expectedClass, `Net: "{name}" is a {class}, not a {expectedClass}`)

	local folder = getFolder()
	if RunService:IsServer() then
		local existing = folder:FindFirstChild(name)
		if existing then
			return existing
		end
		local remote = Instance.new(class)
		remote.Name = name
		remote.Parent = folder
		return remote
	end
	return folder:WaitForChild(name)
end

function Net.event(name: string): RemoteEvent
	return get(name, "RemoteEvent") :: RemoteEvent
end

function Net.func(name: string): RemoteFunction
	return get(name, "RemoteFunction") :: RemoteFunction
end

-- Server: create every declared remote up front so clients never wait forever.
function Net.createAll()
	assert(RunService:IsServer(), "Net.createAll is server-only")
	for name, class in DEFINITIONS do
		get(name, class)
	end
end

return Net
