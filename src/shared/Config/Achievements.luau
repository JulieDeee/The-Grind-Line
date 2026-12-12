--!strict
-- Community achievements (Milestone 5A.5, not built yet). The phone's Community app already has
-- the place they show (CommunityApp's Achievements tab): a tile per entry here, earned or not.
-- The list stays empty until Phase 5A.5 decides what they are and how they're awarded; until then
-- the tab says they're on their way and nothing can be earned.
-- No requires and no Roblox APIs (Lune tests).

export type Achievement = {
	id: string, -- saved key; never rename
	name: string,
	icon: string, -- emoji on the tile
	description: string, -- how to earn it
}

local Achievements = {}

Achievements.LIST = {} :: { Achievement }

return Achievements
