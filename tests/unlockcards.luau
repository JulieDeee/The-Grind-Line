-- The level-up card on the server (UnlockService): a closed card is done with, whatever waits behind it (Gameplay,
-- 2026-12-31; QA's finding 5 on Level 15, docs/gameplay/LEVEL_15_BUILD.md). Run by tests/run.luau.
return function(given)
	local test, eq = given.test, given.eq

	-- a new save on the game's own UnlockService, with a call to ring; `cards()` returns what came since the last look
	local function start(): any
		local on = { ringing = false }
		local world = require("./server-sandbox").new({
			real = { "UnlockService" },
			services = {
				CallService = {
					isBusy = function()
						return on.ringing
					end,
					isPaused = function()
						return false
					end,
				},
				EventService = {
					isTakingPart = function()
						return false
					end,
				},
				ProfessionalService = {
					cardFor = function(_, id)
						return { id = id }
					end,
				},
			},
		})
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
		on.world = world
		on.data = copy(world.require("src/Server/Data/Template"))
		on.at = 0
		function on.join()
			on.player = world.join(on.data)
			world.ask(on.player, "GetUnlocks")
			world.advance(3)
		end
		function on.level(level: number)
			on.data.TotalXP = world.config("Levels").xpToReach(level)
			world.advance(3)
		end
		function on.cards(): { any }
			world.advance(3)
			local new = {}
			for i = on.at + 1, #world.sent do
				local m = world.sent[i]
				if m.name == "UnlockUpdate" and m.args[1] == "Card" then
					table.insert(new, m.args[2])
				end
			end
			on.at = #world.sent
			return new
		end
		function on.close(card: any)
			world.send(on.player, "UnlockAction", "Shown", card.to, card.count)
		end
		on.join()
		return on
	end
	local function one(list: { any }, why: string): any
		eq(#list, 1, `{why}: one card`)
		return list[1]
	end
	local function keys(card: any): { [string]: boolean }
		local out = {}
		for _, e in card.entries do
			out[e.key] = true
		end
		return out
	end
	local function nothingAgain(on: any, why: string)
		eq(#on.cards(), 0, `{why}: nothing comes again`)
		eq(on.data.Unlocks.Pending, nil, `{why}: nothing waits`)
		eq(#on.world.warnings, 0, on.world.warnings[1] or "")
	end

	test(
		"level-up card: closed while a call rings and a newer one waits, it's done; only what's new comes next",
		function()
			local on = start()
			on.level(10)
			local first = one(on.cards(), "Level 10")
			eq(first.milestone ~= nil and #first.entries > 0, true, "the Maplewood Professional card")
			on.ringing = true
			on.level(13)
			eq(#on.cards(), 0, "the newer one waits for the call")
			on.close(first)
			eq(#on.cards(), 0, "still ringing")
			on.ringing = false
			local second = one(on.cards(), "after the call")
			eq(second.from == 10 and second.to == 13, true, "from the level the first one told of")
			eq(second.milestone, nil, "not Maplewood again")
			eq(#second.entries > 0, true, "the new lines are on it")
			local had = keys(first)
			for key in keys(second) do
				eq(had[key], nil, `{key} was on the card they closed`)
			end
			on.close(second)
			nothingAgain(on, "both closed")
		end
	)

	test(
		"level-up card: a card with only a level on it is done too, and the next one starts there",
		function()
			local on = start()
			on.level(14)
			on.close(one(on.cards(), "Level 14"))
			nothingAgain(on, "Level 14")
			-- a level with nothing new on its card, still up when a call rings
			on.data.Unlocks.Pending = { From = 13, To = 14, Keys = {} }
			local plain = one(on.cards(), "only a level")
			eq(#plain.entries, 0)
			on.ringing = true
			on.level(15)
			on.close(plain)
			on.ringing = false
			local after = one(on.cards(), "Level 15")
			eq(after.from == 14 and after.to == 15, true, `from {after.from} to {after.to}`)
			on.close(after)
			nothingAgain(on, "Level 15")
		end
	)

	test(
		"level-up card: with no call, the newer card has everything on it, and closing either way ends it",
		function()
			-- the usual way: the newer card takes the older one's place on the screen
			local on = start()
			on.level(10)
			local first = one(on.cards(), "Level 10")
			on.level(13)
			local both = one(on.cards(), "Level 13, with Level 10's still up")
			eq(
				both.from == first.from and both.to == 13 and both.milestone ~= nil,
				true,
				"everything on one card"
			)
			on.close(both)
			nothingAgain(on, "the newer one closed")
			-- the older one closed just as the newer was on its way: the rest comes, then nothing
			on = start()
			on.level(10)
			first = one(on.cards(), "Level 10")
			on.level(13)
			both = one(on.cards(), "Level 13")
			on.close(first)
			on.close(both)
			nothingAgain(on, "both closed in the same moment")
		end
	)

	test(
		"level-up card: leaving after closing it brings back only what's new; leaving with it open brings it all",
		function()
			local on = start()
			on.level(10)
			local first = one(on.cards(), "Level 10")
			on.ringing = true
			on.level(13)
			on.close(first)
			on.world.leave(on.player)
			on.ringing = false
			on.join()
			local back = one(on.cards(), "joined again")
			eq(back.from == 10 and back.to == 13 and back.milestone == nil, true, "only what's new")
			on.world.leave(on.player)
			on.join()
			local again = one(on.cards(), "left with that one open")
			eq(
				again.from == back.from and again.to == back.to and again.count == back.count,
				true,
				"the same card"
			)
			-- a send that makes no sense ticks nothing off
			for _, bad in
				{ { "13", 1 }, { 13 }, { 99, 99 }, { 10, 0 }, { 0 / 0, 0 / 0 }, { 13, 0 / 0 }, { 13, -1 } }
			do
				on.world.send(on.player, "UnlockAction", "Shown", bad[1], bad[2])
				on.world.advance(5) -- (the server takes two a second)
				eq(
					on.data.Unlocks.Pending ~= nil and #on.data.Unlocks.Pending.Keys,
					back.count,
					"every line still waits"
				)
			end
			on.cards()
			on.close(again)
			nothingAgain(on, "closed")
		end
	)
end
