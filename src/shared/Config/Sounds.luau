--!strict
-- Sound asset ids. An empty id means "no sound yet" (the game works without it).
-- All three are original placeholders made in code: tools/make-ringtone.luau and
-- tools/make-sounds.luau.

local Sounds = {
	-- A short two-tone ring, loops while a call rings.
	Ringtone = "rbxassetid://99147671762922",
	-- Push mower engine, loops while mowing (everyone nearby hears it).
	Mower = "rbxassetid://123849829517597",
	-- Cash register "cha-ching" when a job pays.
	Cash = "rbxassetid://121112282882768",
}

return Sounds
