--!strict
-- (Off until Julie opens it; docs/gameplay/LEVEL_15_IDEAS.md section 2, HELPER_ROBUX_EXCEPTION_PROPOSAL.md) The helper:
-- a person in work clothes who works beside the player on a whole property's stops (Config/Properties) and does a
-- third of the work. Never on ordinary jobs. A job's pay, XP and tip are the same with one as without.
--
-- Hired once and kept for good. The rules are Util/HelperWork; HelperService runs it.
--
-- Pure data, no Roblox APIs, so it can be unit-tested with Lune.

local Properties = require("./Properties")

local Helper = {}

-- The helper's own switch, apart from Level 15's: while it's off nobody is offered one, a save is neither read nor
-- changed, and only a tester's trial helper works (HelperService.trial).
Helper.OPEN = false

function Helper.open(): boolean
	return Helper.OPEN and Properties.open()
end

-- One part in three (Julie, 2026-12-26). It's settled before anything is sold, and never made smaller afterwards.
Helper.SHARE = 3

-- What it costs (Julie, 2026-12-26: "199 robux level 15 and 16 $15000 level 17"). Robux at Levels 15 and 16 only,
-- cash from 17 on. There is no product yet: HelperService.bought is where one goes.
Helper.ROBUX = 199
Helper.ROBUX_FROM = 15
Helper.CASH = 15000
Helper.CASH_FROM = 17

export type Offer = "Robux" | "Cash" | "Have"

-- What a player at this level is offered, if anything.
function Helper.offer(level: number, have: boolean): Offer?
	if have then
		return "Have"
	elseif level >= Helper.CASH_FROM then
		return "Cash"
	elseif level >= Helper.ROBUX_FROM then
		return "Robux"
	end
	return nil
end

-- The look: one of the townspeople (Config/Pedestrians TEMPLATES). Not final: Julie sees a picture first.
Helper.LOOK = "ManVest"

-- How they move, in studs a second: a brisk walk; faster the more they're behind with their share; and as fast as the
-- player to a place that's far. (Studio, 2026-12-30: at a walk throughout, the player had to wait for them at the end
-- of every step, and a job took hardly less time than without them.)
Helper.WALK_SPEED = 7
Helper.WORK_SPEED = 12 -- at most, while working
Helper.RUN_SPEED = 16
Helper.RUN_FROM = 25 -- studs to go

return Helper
