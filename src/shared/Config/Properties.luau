--!strict
-- (Level 15, off; docs/gameplay/LEVEL_15_IDEAS.md section 1) Whole properties: one customer wants all of a place
-- done, in stops. A stop is a job like any other (Config/Jobs, `stopOf`: its pay, XP and steps), but it never
-- rings by itself: the property calls, and each stop starts when the one before is finished. They can be done
-- in any order, over as many visits as the player likes.
--
-- What's saved and the rules for it are in Util/PropertyRules; PropertyService runs it.
--
-- Pure data, no Roblox APIs, so it can be unit-tested with Lune.

local Levels = require("./Levels")

export type Property = {
	id: string,
	name: string,
	npcId: string, -- who calls (Config/NPCs; what they say is `needs` of its stops)
	level: number,
	-- (its stops' job card and guide say this on the way, not their customer's address; a street's yards have theirs in
	-- Config/WorkSites `called`)
	called: string?,
	stops: { string }, -- job ids, in the order the phone lists them
	names: { [string]: string }, -- each stop's short name ("Stop 1 of 2: Oak Lane")
}
export type Hint = { id: string, from: string, text: string, after: string? }

local Properties = {}

-- Open with Level 15 (Config/Levels).
function Properties.open(): boolean
	return Levels.LEVEL_14 and Levels.LEVEL_15
end

Properties.LEVEL = 15
Properties.MANAGER = "Langford"

-- They take turns in this order the first time round.
Properties.LIST = {
	{
		id = "WillowCrescent",
		name = "Willow Crescent",
		npcId = "Langford",
		level = 15,
		stops = { "WillowYardsOneToThree", "WillowYardsFourToSix", "WillowYardsSevenToNine" },
		names = {
			WillowYardsOneToThree = "Yards 1 to 3",
			WillowYardsFourToSix = "Yards 4 to 6",
			WillowYardsSevenToNine = "Yards 7 to 9",
		},
	},
	{
		id = "MaplewoodYards",
		name = "Maplewood's front yards",
		npcId = "Collins",
		level = 15,
		stops = { "OakLaneYards", "BirchCourtYards" },
		names = { OakLaneYards = "Oak Lane", BirchCourtYards = "Birch Court" },
	},
	{
		id = "LindenApartments",
		name = "Linden Court Apartments",
		npcId = "Langford",
		level = 15,
		called = "Linden Court Apartments",
		stops = { "LindenCourtyard", "LindenBeds", "LindenParking" },
		names = {
			LindenCourtyard = "Courtyard",
			LindenBeds = "Flower beds",
			LindenParking = "Residents' parking",
		},
	},
	{
		id = "LindenTownhomes",
		name = "Linden Court Townhomes",
		npcId = "Langford",
		level = 15,
		called = "Linden Court Townhomes",
		stops = { "TownhomeLawn", "TownhomeGardens" },
		names = { TownhomeLawn = "Long lawn", TownhomeGardens = "14 front gardens" },
	},
	-- (Level 16, off; docs/gameplay/LEVEL_16_PLAN.md section 2) Not before a player is Level 16, so never while
	-- Levels.LEVEL_16 is off.
	{
		id = "CenterField",
		name = "Community Center field",
		npcId = "Collins",
		level = 16,
		called = "Community Center field",
		stops = { "CenterFieldNorth", "CenterFieldMiddle", "CenterFieldSouth" },
		names = {
			CenterFieldNorth = "North end",
			CenterFieldMiddle = "The middle",
			CenterFieldSouth = "South end",
		},
	},
} :: { Property }

Properties.byId = {} :: { [string]: Property }
local ofStop: { [string]: Property } = {}
for _, property in Properties.LIST do
	Properties.byId[property.id] = property
	for _, jobId in property.stops do
		ofStop[jobId] = property
	end
end

-- The property this job is a stop of, if it's one.
function Properties.ofStop(jobId: string): Property?
	return ofStop[jobId]
end

-- How often (Julie, 2026-12-26: "about one in every ten calls unless you have a high score for landscaping then
-- 2 out of 10 calls"): the ordinary calls between two whole properties, 9 on average, or 4 for a player who takes
-- the work regularly; the first one comes within the first three calls at Level 15.
Properties.GAP = { 7, 11 }
Properties.GAP_REGULAR = { 3, 5 }
Properties.GAP_FIRST = { 0, 2 }
-- "A high score" (Julie, 2026-12-27): Landscaping Level 8. Never for a player whose Preferred Work is another skill.
Properties.REGULAR_SKILL = "Landscaping"
Properties.REGULAR_LEVEL = 8

Properties.NEXT_STOP_SECONDS = 5 -- from a finished stop to the way to the next one
-- "Carry on later" can always be tapped: a stop's work never begins sooner than this after it starts, however near
-- its first lawn is. And one the player doesn't head for is put aside by itself, so its homes aren't kept from others.
Properties.LATER_SECONDS = 8
Properties.ON_THE_WAY_SECONDS = 300

-- Meeting Mr. Langford at his desk (Julie: "i think he should be sitting at hisdesk"): office B, upstairs, the
-- office across from the stair's head (tools/westbridge-build/OfficePark LANGFORD). `button`: over the desk's
-- middle; `stand`: in front of the visitors' chairs. The button is the game's own, so it works without his figure.
Properties.DESK = {
	place = "Fernway", -- Config/Messages PLACES, for a message's Guide button
	name = "Mr. Langford",
	button = { 521.35, 17, -814 },
	stand = { 521.35, 13.2, -819 },
	reach = 9, -- studs from the button
	near = 14, -- his card's answers are taken this close
}
Properties.VISIT_WAIT = 180 -- calls wait this long, at most, for a player on the way there
Properties.CARD_WAIT = 60 -- and this long while his card is open
Properties.UNHEARD_TRIES = 2 -- his call never got to the screen this often: his message goes alone

-- What he says when he asks a player to come by: his first call, and once at Landscaping Level 8. Asked once each.
Properties.VISITS = {
	First = "I've got a property that needs looking after. Come by the office and I'll show you.",
	Regular = "You know your lawns. Do you want this work regularly?",
} :: { [string]: string }

-- After the last stop: the idea of a company, one line at a time, and none again until all have been used (Julie
-- approved all six, 2026-12-27: "yes it starts planting the business seed"). `after`: only after that property,
-- and before the others.
Properties.HINTS = {
	{
		id = "NineYards",
		from = "Langford",
		after = "WillowCrescent",
		text = "Nine yards, and they all look right. People pay companies for that.",
	},
	{
		id = "WholeCrew",
		from = "Langford",
		text = "You do the work of a whole crew. Ever thought of starting your own company?",
	},
	{
		id = "YourNumber",
		from = "Langford",
		text = "The residents asked for your company's number. I told them it's just you!",
	},
	{ id = "OnATruck", from = "Langford", text = "If you ever put your name on a truck, call me first." },
	{
		id = "OneMower",
		from = "Langford",
		text = "I know someone who started with one mower and one street.",
	},
	{
		id = "EightYards",
		from = "Collins",
		after = "MaplewoodYards",
		text = "Eight yards in one go! You're not a kid with a mower any more.",
	},
} :: { Hint }

return Properties
