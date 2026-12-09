--!strict
-- Completion quality and customer tips (Milestone 3).
--
--   * A measured step (one whose threshold is under 100%: mowing, weeds, leaves, mud...) can be
--     left once the player has cleared its minimum (the job's completionThreshold, 85%): the job
--     card shows Next step / Finish job. Clearing every spot moves on by itself.
--   * Steps that must be 100% done (planting, watering) are mandatory and don't count toward the
--     quality: they can't vary, so they would only pad the average.
--   * Quality = the average of the measured steps' cleared share. Jobs with no measured steps
--     (dog walking, deliveries) work out their quality their own way and use the same tiers.
--   * Tips are a share of the base pay, by tier. Everything here is server-side; the client only
--     shows it.
-- Pure Luau (no Roblox APIs) so it can be tested with Lune.

local Quality = {}

export type Tier = { at: number, tip: number, label: string }

-- Highest first. Below the last tier (but at or over the minimum) the job pays the base only.
Quality.TIERS = {
	{ at = 1, tip = 0.20, label = "Perfect" },
	{ at = 0.95, tip = 0.10, label = "Excellent" },
}

-- Default share of a measured step that must be cleared before the player may move on.
Quality.MINIMUM = 0.85

-- Rounding slack, so 19 of 20 spots (0.95) counts as 95%.
local EPSILON = 1e-9

-- The tip share and tier label for a quality from 0 to 1 (0 and nil below every tier).
function Quality.tierFor(quality: number, tiers: { Tier }?): (number, string?)
	local list: { Tier } = tiers or Quality.TIERS
	for _, tier in list do
		if quality + EPSILON >= tier.at then
			return tier.tip, tier.label
		end
	end
	return 0, nil
end

-- The tip in whole dollars for a job paying `pay` done at `quality`.
function Quality.tip(pay: number, quality: number, tiers: { Tier }?): number
	local share = Quality.tierFor(quality, tiers)
	return math.floor(pay * share + 0.5)
end

-- True if a step counts toward quality: its threshold is under 100%.
function Quality.isMeasured(stepThreshold: number?, jobThreshold: number): boolean
	return (stepThreshold or jobThreshold) < 1 - EPSILON
end

-- The average cleared share of the measured steps. `earned[s]` is what the player cleared
-- themselves (not leftovers tidied away when they moved on); `totals[s]` is the step's spot count.
-- 1 if nothing is measured.
function Quality.average(measured: { boolean }, earned: { number }, totals: { number }): number
	local sum, count = 0, 0
	for s, isMeasured in measured do
		local total = totals[s] or 0
		if isMeasured and total > 0 then
			sum += math.clamp((earned[s] or 0) / total, 0, 1)
			count += 1
		end
	end
	return if count == 0 then 1 else sum / count
end

-- Shown on the reward card: "100%", "96%"... (rounded down, so 99.6% never shows as 100%).
function Quality.percent(quality: number): number
	return math.clamp(math.floor(quality * 100 + EPSILON), 0, 100)
end

return Quality
