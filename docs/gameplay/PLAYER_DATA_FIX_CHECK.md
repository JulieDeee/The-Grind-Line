# The player-data fix: Robux purchases, a full save, jobs and settings (QA, 2026-12-19)

**Status: ⏳ not run.** This checks Gameplay's player-data fix (8f463f1, in Studio, not
published) before it's published. Your direction (2026-12-19, late):
- the driving and player-data fixes are published separately from Levels 11 and 12;
- "Because Robux purchases are affected, QA must verify:"

| Your item | Studio rows (Gameplay runs them) | Your rows on Grind Line Test |
|---|---|---|
| Successful purchase acknowledgement | G1 | J2 |
| Receipt retry handling | G2 | (Roblox's own resend: J5) |
| No duplicate rewards | G3 | J3, J4 |
| No lost purchases | G4 | J5 |
| Ownership persistence after rejoining | (not in Studio: a Studio save is gone when the play stops) | J4 |
| Recovery if a player disconnects during a transaction | G4, G5 | J5 |
| Full-save job completion and settings changes | G6, G7, G8 | J6 |

**Robux and purchases are yours.** Only you buy anything with Robux. Nobody else taps Buy or
confirms a Roblox purchase prompt, in Studio or on a phone.

## Why purchases are affected (QA read the code)

- **How a Robux wallpaper is granted** (WallpaperService, the game's only receipt handler):
  1. Roblox sends a receipt. The game finds the wallpaper and waits for your save to load.
  2. Inside one save change, it's granted once for that receipt's purchase id. The id is kept in
     your save (the last 100), so a receipt sent again is never granted twice.
  3. You're told "<name> is yours. It's on your phone now."
  4. The game waits until that save is written to Roblox's DataStore, saving again every 10 s.
  5. Only then does it tell Roblox the purchase is granted. Until then, Roblox keeps the receipt
     and sends it again, at the latest when you next join.
- **What a full Player did, before the fix.** Every save change then rewrote the Player's
  attributes. On a full Player that rewrite threw, after the grant had already landed in your save.
  - Step 2's grant was kept, but steps 3 to 5 never ran.
  - So you got the wallpaper with no message, and Roblox wasn't told. The receipt would then be
    sent again, and found already granted. QA reads that as nothing lost or doubled, but it's the
    exact case these rows test.
  - Job completions and cash purchases stopped at the same point, after the change had landed.
- **The fix (8f463f1; QA read it):**
  - `Equip_` and `SkillXP_` are no longer written. That frees about 730 bytes, and nothing read
    them.
  - Every Gameplay write goes through `PlayerAttributes.set`. That can't throw: a refused write
    warns once ("[PlayerAttributes] <name>: <attribute> wasn't set …") and keeps the old value.
  - The refresh after a save change is in a pcall too, so a refusal can't stop the caller.
- **What a refusal can still do:** a value the phone or HUD reads from the Player stays at its old
  value until there's room. The save itself has the change. G6–G8 check for that.

## Two things to settle first (for Executive Development)

1. **A real purchase on Grind Line Test probably can't happen yet.**
   - All 27 Robux wallpapers are developer products in **The Grind Line's universe**, not Grind
     Line Test's ([WALLPAPER_PROMPTS.md](WALLPAPER_PROMPTS.md)).
   - Roblox will probably refuse a purchase in the test copy. That's why the version 86 playtest
     only asked you to look at the prompt and Cancel (W7).
   - **Choices, for Julie:**
     - **(a) Studio's own purchase prompt: probably not possible.** Roblox's Studio prompt is a
       test purchase that charges nothing, but only for products of the place's own universe.
       - By our docs, Studio's place (120349618372230) is Grind Line Test, universe 10787583601,
         not The Grind Line's.
       - Gameplay reads `game.GameId` and the prompt's exact words at its next Studio turn,
         without tapping Buy.
       - **Read in Studio (Gameplay, slot 2a, 2026-12-19): the prompt does open.** `game.GameId`
         is 10787583601 (Grind Line Test), yet Buy on Amp Stack (product 3745422566, The Grind
         Line's) opened Studio's own sheet: "Buy item", "Wallpaper: Amp Stack", 5 Robux, "This is a
         test purchase. Your account will not be charged.", and a Buy button. From that place, Roblox's
         product info for Vinyl Fire (3745422413) also reads "Wallpaper: Vinyl Fire", 5 Robux, for
         sale. Buy wasn't tapped and the sheet was closed, so whether the test purchase completes is
         still unknown.
     - **(b) Test products in Grind Line Test's universe,** used only by the test copy. That's
       Gameplay's work.
       - On Grind Line Test, each purchase spends 5 of your real Robux.
       - Because Studio's place is in that universe too, Studio's own prompt would then also work,
         as a test purchase that charges nothing. That gives a full Roblox-to-game run in Studio
         as well, with your OK.
     - **(c) Your phone on the live game, after publication.** That makes J1–J5 a check after
       publishing, not before.
   - Until it's settled, J1 checks what Roblox shows and stops there if the purchase is refused.
2. **The repair publication on its own.** The rows run on the build that will be published:
   the driving and player-data fixes, without Levels 11 and 12.
   - Executive Development lists which commits that build has. X1 checks it on your phone.

## Studio: setting up a full save

1. **Start as an existing player:** the driving retest's setup, step 5
   ([DRIVING_REGRESSION_RETEST.md](DRIVING_REGRESSION_RETEST.md), "Before the retest"): Level 10,
   the bike with its basket and panniers, every Professional tool, and $5,000.
   - Where Gameplay's version 5 start is in Studio, `"xp=4000 full"` gives a saved version 5 player
     with a pro item in every tool slot and XP in every skill.
2. **Fill the Player to the limit**, on the server, as the driving retest's step 9 does:
   ```lua
   local p = game.Players:GetPlayers()[1]
   local n = 0
   while n < 60 and pcall(p.SetAttribute, p, "QAFill" .. n, "xxxxxxxxxx") do n += 1 end
   print(if n < 60 then `QA fill (server): refused after {n} more` else "QA fill (server): no refusal by 60")
   ```
   - With the fix, a well-used save (`"xp=4000 full"`) has 17 Player attributes: about 375 bytes by
     Roblox's own count (427 by the budget's estimate), so about 650 bytes are free (Gameplay, in
     Studio, slot 2a). Fashion's Wearing moved to the character (7518f07), which has 2.
   - The fill takes the rest, so every new attribute is refused: the worst case. A real save has
     room, so an old value on the phone (G6, G8) shows only on a Player filled on purpose like this.
   - The filler isn't saved, and the play's save is gone when it stops.
3. **Keep the Output open** for the log checks (master checklist L1–L3).
   - "[PlayerAttributes] … wasn't set" is expected at most once per attribute, and is fine.
   - "[PlayerDataService] … attributes not refreshed" is fine too, but note it.
   - Any other error, or anything that stops partway, is a fail: copy it into Notes.
4. **The receipt hooks (Gameplay, gameplay/receipt-hooks, 9ae91b4; QA read them).** They go into
   Studio at Gameplay's next turn. They're Studio only: DevService connects nothing outside Studio.
   Set them from the command bar during Play; the running game reacts. Server code run from the
   command bar gets its own copy of the modules, which is why they're needed.
   - `game.ServerStorage:SetAttribute("StudioReceipt", "send")` sends one made-up receipt through
     the game's own handler, for the first Robux wallpaper the player doesn't own, with a new
     purchase id. The game clears the attribute once read, so the same words can be sent again.
     Extra words:
     - `id=g1`: the purchase id. The same id again resends it, for the same player and product
       (fixed in slot 2a: before, a resend naming only the id picked the next unowned wallpaper);
     - `wallpaper=<id>`, or `product=<number>` for a product that isn't a wallpaper;
     - `user=<number>`: the receipt's PlayerId, for someone not in the server;
     - `twice`: the same receipt twice at once;
     - `leave`: the player is removed 1 s after it's sent.
   - `game.ServerStorage:SetAttribute("StudioSaveFail", true)` makes every save count as refused
     for a receipt's wait, until it's set back to nil.
     - Only the receipt's wait sees it. ProfileStore's own autosave still writes to Studio's
       in-memory store, so don't read the store during G2a: the receipt's answer is the check.
   - **What it prints:** `[StudioReceipt] g1 (<wallpaper>): PurchaseGranted after 0.4 s`, also kept
     on ServerStorage's `StudioReceiptLast`.
     - When a player leaves with a receipt waiting, it also prints
       `[StudioReceipt] g4: still waiting when <name> left; the save released now holds the grant`,
       or "doesn't hold it".

## Studio checks (Gameplay runs them on the full save; QA has no Studio turn)

Each receipt is for a Robux wallpaper the player doesn't own, with a new made-up purchase id,
unless the row says otherwise.

| # | Your item | Do | Expected |
|---|---|---|---|
| G1 | Successful purchase acknowledgement | `"send id=g1"` | The answer is PurchaseGranted, and only after the save is written (the save as last written holds the purchase id). The phone shows "<name> is yours. It's on your phone now." once. The wallpaper is owned, in use, and in the Owned chip |
| G2 | Receipt retry handling | (a) `StudioSaveFail` on, then `"send id=g2"`. Wait 30 s, then set `StudioSaveFail` to nil. (b) `"send id=g2"` again. (c) `"send user=1"` (nobody in the server has that id). (d) `"send product=1"` (not a wallpaper) | (a) No answer while the save fails: the game keeps trying, every 10 s. The message may already show, since the grant is in the save the game holds. Once the failure clears, PurchaseGranted within about 10 s, with the wallpaper owned once and one message. (b) PurchaseGranted at once, with no second message. (c) NotProcessedYet, and nothing changes. (d) NotProcessedYet, with "[WallpaperService] a receipt for an unknown product …" |
| G3 | No duplicate rewards | (a) `"send id=g1"` again, then a third time. (b) `"send id=g3 twice"`. (c) On a Robux wallpaper already owned, tap Buy | (a) PurchaseGranted each time, with no second message. The purchase id is in the save once, and the wallpaper's bought-at time doesn't change. (b) Two answers, both PurchaseGranted, but one grant and one message. (c) "You already own this wallpaper", and no Roblox prompt opens |
| G4 | No lost purchases; disconnecting mid-receipt | `StudioSaveFail` on, then `"send id=g4 leave"`. The save is still refused when the player leaves 1 s later | The answer is NotProcessedYet, so Roblox would send it again on the next visit. "still waiting when <name> left; the save released now holds the grant". Joining again as the same player can't happen in Studio: Play Solo ends with the leave, and a local server gives each new client a new id. So the rejoin is your J5. Set `StudioSaveFail` back to nil for the next play |
| G5 | Disconnecting during a cash purchase | Buy a cash wallpaper ($300) and leave at once | Either the money, the wallpaper and the Bank entry are all there, or none is. Never one without the others |
| G6 | Full-save purchase with cash | On the full save, buy a cash wallpaper and one Shopping item | Money is taken once, the item is owned, one Bank entry each, and the "Buy" step finishes (the screen updates). Note whether the HUD's cash updates at once (that's the Player's `Cash`) |
| G7 | Full-save job completion | On the full save, finish one job of each kind you can reach quickly, at least one that levels you up | Pay and XP land once, the completion card shows, and the next job is offered. Level and XP show the new values. Nothing stops partway |
| G8 | Full-save settings changes | On the full save, switch each phone setting, then back: Vibrate, Event reminders, Rotate to portrait, the expanded phone, Show earnings, and Who can invite me (each choice) | Each switch shows its new value at once and is in the save (Gameplay reads it back). Note any that snaps back: the save would have it, but the phone reads the Player's copy |
| G9 | The logs | For the whole run | L1 and L2 none. L3: only the "[PlayerAttributes] … wasn't set" warnings from the fill. No error from WallpaperService, PlayerDataService or a job service |

## Your steps on Grind Line Test (you only)

**Before you start:**
- Your phone, on the published repair build.
- In the Roblox app, note your Robux balance.
- In the game, note:
  - your cash and level;
  - which wallpaper is in use;
  - which Robux wallpapers you own: the Owned chip, then the Robux section.
- If option (b) is chosen, Executive Development tells you which designs are the test ones.

| # | Your item | Do | Expected |
|---|---|---|---|
| X1 | The repair publication on its own | Open the game and check the version Executive Development named. Look at the level shown, and at the job board's top jobs | It's the repair build. Nothing from Levels 11 and 12 shows, and your level and jobs are as in version 87 |
| J1 | (first) | Wallpapers → the Robux section → a design you don't own → "Buy for (icon) 5". Read the Roblox prompt | If Roblox says it isn't available or isn't for sale: write the exact words, tap Cancel, and **stop**. J2–J5 wait on Executive Development's choice. If it's a normal prompt showing 5 Robux, go on |
| J2 | Successful purchase acknowledgement | Confirm the purchase. **It spends 5 of your Robux** | Within a few seconds: "<name> is yours. It's on your phone now." It's on your home screen, and shows in the Owned chip. Your Robux balance is down by exactly 5 |
| J3 | No duplicate rewards | Open the same design again and tap its button | It shows as owned or "In use". If you tap Buy, it says "You already own this wallpaper", and no Roblox prompt opens |
| J4 | Ownership after rejoining | Leave the game fully, then join again. Open Wallpapers | The design is still owned and in use. Your Robux balance hasn't changed since J2. No second "is yours" message (if one shows, note it: it means Roblox sent the receipt again) |
| J5 | Disconnecting during a purchase (optional: it spends another 5 Robux) | Buy a second design. As soon as you've confirmed, close Roblox completely (swipe it away). Join again | Within a minute of joining, it's yours (the message may show then). Your balance is down by 5 for it, once. If it isn't yours after two minutes, take a screenshot and note the time. Roblox keeps the receipt and sends it again at later joins, so check again at your next join before calling it lost |
| J6 | Full-save job completion and settings | On your own save: finish one job, then switch each phone setting (step G8's list) and switch it back. Leave, join again, and open Settings | The job's pay and XP land once, with its card. Each setting shows its new value at once. After joining again, every setting is as you left it |
| J7 | The logs | The Developer Console (`/console` in chat) → Log, Server and Client: search `1024 bytes`, then `WallpaperService`, then `PlayerDataService` | L1–L3 as in the master checklist. No WallpaperService error |

## Results

| Row | Studio (Gameplay, full save) | Grind Line Test (you) | Notes |
|---|---|---|---|
| X1 The repair build alone | – | ⏳ | |
| G1, J2 Acknowledgement | ✅ | ⏳ | G1: PurchaseGranted once the save held it; Vinyl Fire owned and in use; one "Vinyl Fire is yours. It's on your phone now." |
| G2 Retry | ✅ | – (J5) | (a) No answer during 30 s of refused saves; PurchaseGranted 0.4 s after clearing, owned once, one message. (b) PurchaseGranted at once, no second message. (c) NotProcessedYet, nothing changed. (d) NotProcessedYet, with "a receipt for an unknown product 1" |
| G3, J3, J4 No duplicates | ✅ | ⏳ | (a) PurchaseGranted each time; each id in the save once; Vinyl Fire's bought-at time unchanged. (b) Two PurchaseGranted answers, one grant, one message. (c) "You already own this wallpaper", no prompt. Three messages in all, one per grant |
| G4, J5 No lost purchases, disconnecting | ✅ | ⏳ | NotProcessedYet after 10.1 s; "g4: still waiting when tragic_alec left; the save released now holds the grant" |
| J4 Ownership after rejoining | – | ⏳ | |
| G5, G6 Cash purchases | ✅ | – | G5: leaving at once (twice) gave none of it ($2,500, not owned, no Bank entry); leaving straight after the server's buy gave all of it ($2,200, owned, one entry). G6: Paint Splash ($300) and the Urban Living Industrial Table Clock ($25): each taken once ($2,500 → $2,200 → $2,175), owned, one Bank entry each, answered in 0.4 s and 0.2 s; the HUD's cash counts down at once |
| G7, G8, J6 Jobs and settings on a full save | ✅ | ⏳ | G7, at 100%: Mr. Collins's windows +$150 +55 XP, Mrs. Becker's storefront windows +$378 +125 XP, Mr. Dawson's forecourt wash +$450 +150 XP, Mr. Ortiz's frontage leaves +$378 +125 XP, which reached Level 12 (the XP before it was set by script to 10 short). Each landed once with its card; the HUD shows "Level 12 · MAX"; the next call rang. G8: all six settings and each invite choice switched and back within 0.2 s on the filled Player; none snapped back; the save matches |
| G9, J7 Logs | ⚠️ | ⏳ | L1 none. L3 none (no new attribute was needed, so the fill caused no warning). No error from WallpaperService, PlayerDataService or a job service. **L2 fails, from the map, not this fix:** at Play start, "Removed invalid attribute" for FirstUsed, About, Trades, Events and Source on SawyerToilet, SawyerVanity, TradeWrench, TradeToolbox, CMToolChest, CMAirCompressor, CMTruckTyre, EventBanquetChair, FloodPole1–4 and TCSignAccessibleParking. The cause is length, on copies that weren't shortened (World, from Executive Development's attribute scan): Motor Row's copies of the kit pieces keep the old texts (FirstUsed 60, Events 72, Trades 56, Source 58), FloodPole's About is 115, and the Sawyer pieces are the copies inside GrindLineAssets' TCRestroomTwoStall and TCShowerRoom. The 48-character FirstUsed Gameplay read was World's own shortened copy: its check printed only the first copy of each name. The fix is the same shortening on those copies. Also, before this fix: "rbxassetid://203785492 … Asset type does not match requested type", 3 times |

**Not resolved until every Studio row passes, then your rows.** No publication is authorized by
this check: you decide when to publish.

Write the failing row's number and what happened in Notes.
