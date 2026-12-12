--!strict
-- Sound asset ids. An empty id means "no sound yet" (the game works without it).
-- The ringtone and cash sound are original placeholders made in code (tools/make-ringtone.luau,
-- tools/make-sounds.luau). The mower is a recorded engine loop from the Creator Store
-- ("LawnMowerEngineRunningLoop"); the old made-in-code one was rbxassetid://123849829517597.

local Sounds = {
	-- A short two-tone ring, loops while a call rings.
	Ringtone = "rbxassetid://99147671762922",
	-- Push mower engine, loops while mowing (everyone nearby hears it).
	Mower = "rbxassetid://14004711586",
	-- Cash register "cha-ching" when a job pays.
	Cash = "rbxassetid://121112282882768",
	-- Birdsong (51 s). It came with the Creator Store maple tree as a non-stop loop. The background
	-- sounds (birds, town, wind, fountain, rooms, footsteps) now live in Config/Ambience.
	Birds = "rbxassetid://4915214793",
	-- Leaf blower motor, loops while the blower is out (Creator Store, Pro Sound Effects "Leaf
	-- Blower 4", 58 s).
	Blower = "rbxassetid://9116247758",
	-- Vacuum cleaner motor, loops (its running part) while vacuuming (Creator Store, Pro Sound
	-- Effects "Vacuum Cleaner 1", 16 s: on, running, off).
	Vacuum = "rbxassetid://9120360676",
	-- Pressure washer spraying, looped while washing (Creator Store "Pressure Washer Sound", 2.6 s).
	PressureWasher = "rbxassetid://119728299806064",
	-- Water spraying and splattering, looped at the car wash hose and under the pressure washer
	-- (Creator Store, Pro Sound Effects "Rain Very Hard Splattery Rain Fall 1", a sprinkler, 41 s).
	Spray = "rbxassetid://9112858837",
	-- Short stretches of rubber squeaking, as the squeegee wipes the glass (Pro Sound Effects "Rubber
	-- Scrapes Squeaks Rubs 2", 10 s).
	Squeegee = "rbxassetid://9118738608",
	-- A soft rasp as each picket is painted (Pro Sound Effects "Sand Paper Rubbing Course Sheet On
	-- Wood 1", 1.2 s, played quietly).
	Brush = "rbxassetid://9118768776",
	-- A short bright chime when an achievement unlocks, played quietly (Creator Store
	-- "W18_Quest_Complete_Chime", 1.15 s, an original sound effect by its uploader).
	Achievement = "rbxassetid://79679432766240",
}

return Sounds
