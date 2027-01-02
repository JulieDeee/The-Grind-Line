-- (Level 15) Opening it, and closing it again (Gameplay, 2026-12-31; docs/gameplay/LEVEL_15_BUILD.md, "Opening Level 15"):
-- what a player already at Level 14 gets the first time they join, on the game's own server code. Run by tests/run.luau.
return function(given)
	local test, eq = given.test, given.eq
	local Levels = require("../src/shared/Config/Levels")
	local Boats = require("../src/shared/Config/Boats")
	local Helper = require("../src/shared/Config/Helper")
	local MAPLEWOOD = "Milestone:MaplewoodProfessional"

	-- The one line of the tests that changes when Level 15 opens, with the two switches and on Julie's word only.
	local OPEN = true

	test(
		"Level 15: its two switches are where Julie left them, both the same way, and nobody can hire a helper",
		function()
			eq(Levels.LEVEL_15, OPEN, "Config/Levels")
			eq(Boats.OPEN, OPEN, "Config/Boats")
			eq(Levels.MAX_LEVEL, if Levels.LEVEL_16 then 16 elseif OPEN then 15 else 14)
			eq(Helper.OPEN or Helper.open(), false, "Config/Helper has a switch of its own")
		end
	)

	-- a server with both switches on or off, whatever they are in the project, `hours` after the first
	local function server(on: boolean, hours: number?): any
		local world = require("./server-sandbox").new({
			real = {
				"UnlockService",
				"MessageService",
				"AchievementService",
				"PropertyService",
				"RowingService",
			},
			services = {
				ProfessionalService = {
					cardFor = function(_, id)
						return { id = id }
					end,
				},
				ReputationService = {
					getStars = function()
						return 5
					end,
				},
			},
			patch = {
				Levels = function(source: string): string
					return (source:gsub("\nLevels%.LEVEL_15 = %a+\n", `\nLevels.LEVEL_15 = {on}\n`))
				end,
				Boats = function(source: string): string
					return (source:gsub("\nBoats%.OPEN = %a+\n", `\nBoats.OPEN = {on}\n`))
				end,
			},
		})
		world.epoch = 1798700000 + (hours or 0) * 3600
		return world
	end
	-- plays a while: `act` runs in it, every card that comes is closed, and all of them are returned
	local function play(
		on: boolean,
		data: any,
		act: ((world: any, cards: () -> { any }, player: any) -> ())?
	): ({ any }, any)
		local world = server(on, if on then 2 else 0)
		local player = world.join(data)
		world.ask(player, "GetUnlocks")
		local all, at = {}, 0
		local function cards(): { any }
			world.advance(3)
			local new = {}
			for i = at + 1, #world.sent do
				local m = world.sent[i]
				if m.name == "UnlockUpdate" and m.args[1] == "Card" then
					table.insert(new, m.args[2])
					table.insert(all, m.args[2])
					world.send(player, "UnlockAction", "Shown", m.args[2].to, m.args[2].count)
				end
			end
			at = #world.sent
			world.advance(1)
			return new
		end
		cards()
		if act then
			act(world, cards, player)
		end
		cards()
		eq(#world.warnings, 0, world.warnings[1] or "")
		world.leave(player)
		return all, world
	end
	local function hasMaplewood(card: any): boolean
		for _, e in card.entries do
			if e.key == MAPLEWOOD then
				return true
			end
		end
		return card.milestone ~= nil
	end
	-- a save that played today's version from the first level to Level 14, with every card seen
	local function atFourteen(): any
		local function copy(v: any): any
			if type(v) ~= "table" then
				return v
			end
			local out = {}
			for k, each in v do
				out[k] = copy(each)
			end
			return out
		end
		local data = copy(server(false).require("src/Server/Data/Template"))
		local maplewood = 0
		play(false, data, function(world, cards)
			for level = 2, 14 do
				data.TotalXP = world.config("Levels").xpToReach(level)
				for _, card in cards() do
					maplewood += if hasMaplewood(card) then 1 else 0
				end
			end
		end)
		eq(maplewood, 1, "Maplewood Professional, once, at Level 10")
		eq(
			data.Unlocks.Level == 14 and data.Unlocks.Pending == nil and data.Unlocks.Known[MAPLEWOOD],
			true,
			"and it's been seen"
		)
		return data
	end
	local function letters(data: any): number
		local n = 0
		for _, m in data.Messages.List do
			n += if m.Text:find("The row boats are out on Commons Lake", 1, true) then 1 else 0
		end
		return n
	end
	local function onlyRowing(all: { any }, why: string)
		eq(#all, 1, `{why}: one card`)
		eq(all[1].from == 14 and all[1].to == 15, true, `{why}: Level 15's`)
		eq(hasMaplewood(all[1]), false, `{why}: not the Maplewood one again`)
		eq(#all[1].entries == 1 and all[1].entries[1].key, "Event:Rowing", `{why}: rowing's line`)
	end

	test(
		"Level 15 opens: a player at Level 14 with the XP saved up is Level 15 on joining, with its card once",
		function()
			local data = atFourteen()
			data.TotalXP += 9000 -- (6,500 of it is what Level 15 takes)
			eq(#(play(false, data)), 0, "before it opens: nothing")
			eq(data.Unlocks.Level, 14)
			local had = data.TotalXP
			-- (the introductions go before hers, and it's over an hour since the last message of the community's kind)
			for id, npc in server(true).config("NPCs") do
				if type(npc) == "table" and npc.id == id then
					data.MessageState.Intros[id] = 1
				end
			end
			local all = play(true, data, function(world, _, player)
				local info = world.config("Levels").ofData(data)
				eq(
					info.level == 15 and info.xpIntoLevel == 2500 and info.isMax == not Levels.LEVEL_16,
					true,
					"Level 15, the rest of the XP kept"
				)
				eq(world.ask(player, "GetUnlocks").badges.Community ~= nil, true, "a badge on Community")
				world.advance(100)
				eq(letters(data), 0, "two quiet minutes after joining")
				world.advance(600) -- (Westbridge's welcome is due first here, and messages keep four minutes apart)
				eq(letters(data), 1, "Ms. Tran writes about the boats")
			end)
			onlyRowing(all, "on joining")
			eq(data.TotalXP, had, "no XP given or taken")
			eq(#(play(true, data)) == 0 and letters(data) == 1, true, "once")
		end
	)

	test(
		"Level 15 opens: a player who gets there by working sees the same one card, and never the Maplewood one",
		function()
			local data = atFourteen()
			local all = play(true, data, function(world, cards)
				eq(world.config("Levels").ofData(data).xpForNext, 6500)
				data.TotalXP += 6499
				eq(#cards() == 0 and data.Unlocks.Level == 14, true, "a point short: nothing")
				data.TotalXP += 1
				eq(#cards(), 1)
			end)
			onlyRowing(all, "at 6,500")
			eq(#(play(true, data)), 0, "once")
		end
	)

	test(
		"Level 15 switched off again: nothing of a save is lost, and it carries on when it's back",
		function()
			local data = atFourteen()
			data.TotalXP += 9000
			play(true, data, function(world, _, player)
				local rowing, properties =
					world.require("src/Shared/Util/RowingRules"),
					world.require("src/Shared/Util/PropertyRules")
				for _ = 1, 3 do
					rowing.setOff(data)
					rowing.finish(data, rowing.nextCourse(data).id, 1799000000)
				end
				world.service("AchievementService").check(player)
				eq(properties.take(data, "WillowCrescent"), true)
				properties.stopDone(data, world.config("Properties").byId.WillowCrescent.stops[1], 1799000000)
			end)
			local had = data.TotalXP
			local function kept(why: string)
				eq(data.TotalXP, had, `{why}: the XP`)
				eq(
					data.Rowing.Rows == 3 and data.Rowing.Points == 30,
					true,
					`{why}: the rows and their points`
				)
				eq(data.Achievements.RowFirstStrokes ~= nil, true, `{why}: the medal`)
				eq(
					data.Properties.Open == "WillowCrescent" and next(data.Properties.Done) ~= nil,
					true,
					`{why}: the property and its finished stop`
				)
			end
			kept("open")
			local off, world = play(false, data)
			eq(#off, 0, "off: no card")
			eq(
				world.config("Levels").ofData(data).level == 14 and data.Unlocks.Level == 14,
				true,
				"off: Level 14 again"
			)
			kept("off")
			local back = play(true, data)
			eq(
				#back == 1 and back[1].to == 15 and #back[1].entries == 0 and not hasMaplewood(back[1]),
				true,
				"back: a Level 15 card, with nothing new on it"
			)
			kept("back")
		end
	)

	test(
		"Level 15: only the testers' ClearUnlocks brings the Maplewood card back, and then Level 15's follows",
		function()
			local data = atFourteen()
			local all = play(true, data, function(world, cards, player)
				world.service("UnlockService").devReset(player)
				cards()
				data.TotalXP += 6500
				cards()
			end)
			eq(
				#all == 2
					and all[1].to == 14
					and hasMaplewood(all[1])
					and all[2].to == 15
					and not hasMaplewood(all[2]),
				true
			)
		end
	)
end
