--!strict
-- Julie's own medal pictures (2026-12-22; prompts in docs/gameplay/MEDAL_PROMPTS.md). Each is a
-- square picture with a see-through background, made from the prompt: her originals are in
-- assets/Medals, and the ones the game uses in assets/Medals/ready/<achievement id>.png (that
-- folder stays out of git).
--
--   [achievement id] = {
--     image = the full-colour picture's asset,
--     locked = its grey copy's asset (tools/medals/Make-MedalPictures.ps1 makes both from the original),
--   }
--
-- A medal with a picture shows it everywhere (the tab, its page, the notice, a player's card). A
-- medal without one keeps today's drawn medal, so the pictures can come in a few at a time. A
-- picture is never cut to a circle: the medals have different outlines (round, six-sided,
-- sunburst, scalloped). A locked medal shows its grey copy with the lock on top; without a grey
-- copy it shows the drawn locked medal.
--
-- Nothing goes in here until Julie has chosen the final pictures and they are uploaded.
-- No requires and no Roblox APIs (Lune tests check every id is a real achievement).

export type Art = { image: string, locked: string? }

local MedalArt: { [string]: Art } = {}

return MedalArt
