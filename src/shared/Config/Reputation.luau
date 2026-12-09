--!strict
-- Reputation stars. See docs/DESIGN_BRIEF_RESPONSE.md section 2.7.

local Reputation = {}

Reputation.FINISHED = 1 -- job completed
Reputation.NOT_FINISHED = -1 -- accepted, then the player chose to quit (confirmed). Once per job.
Reputation.DECLINED = 0 -- declined or missed call
Reputation.DISCONNECTED = 0 -- left the game, crash, server shutdown mid-job (owner decision: keep it free)
Reputation.CANCELLED = 0 -- the game cancelled the job (a site went missing, a dev reset)
Reputation.MIN_STARS = 0

-- Not used yet: a job time limit (its estimated duration times this), a later milestone.
Reputation.TIME_LIMIT_MULTIPLIER = 3
-- The tracker only shows the countdown in the last N seconds.
Reputation.SHOW_TIMER_LAST_SECONDS = 60

-- Returns the new star count after a change, never below MIN_STARS.
function Reputation.apply(stars: number, delta: number): number
	return math.max(Reputation.MIN_STARS, math.floor(stars + delta))
end

return Reputation
