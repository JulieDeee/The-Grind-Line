# Level unlocks: the level-up card and the phone's badges

Built 2026-12-12, before Milestone 6.2, at your request.

**Levels after 10 (2026-12-12):** level 10 is Maplewood's cap for now ("Level 10 · MAX"; regular
XP keeps adding up in `TotalXP`). Westbridge (levels 11–20) and Brookhaven (21–30) are planned,
not built; the public launch is at Level 30. Whether XP earned at the cap carries over (proposed:
to the first level of the next district only) is decided before Westbridge. See
[MASTER_DEVELOPMENT_ROADMAP.md](../world/MASTER_DEVELOPMENT_ROADMAP.md).

## What there was before (reviewed first)

| Where | What it did | What it didn't |
|---|---|---|
| The HUD | A gold "LEVEL UP! Level N" banner, 4 s after a job's reward card. | Nothing for level-ups from the Running Club (only "Level N!" inside the run's reward line). It didn't say what the level opened. |
| The phone's home screen | Locked apps show a 🔒 and "Lv N"; tapping one says "unlocks at Level N". | Nothing when they open. |
| The phone's badges | A red count on an app icon (`PhoneController.SetBadge`). Used only for missed calls on Grind Line. | |
| Shopping | Locked items show "🔒 Reach level N"; "Need $X more" on the buy button. | Nothing when they open. |
| The configs | Apps (`Config/Apps`), equipment and vehicles (`Config/Items`, with "on sale" and price), jobs (`Config/Jobs`, plus group walk sizes), customers (`Config/NPCs`) and events (`Config/Events`) all know their unlock level. | |

Nothing announced unlocks, so nothing was duplicated. The new system reuses the configs, the
phone's badges, the "on sale" flag, the job-reward and event-reward messages, and the
achievement chime. The old banner is replaced by the new card (one level-up notice, not two).

## How it works now

**One list, built from the configs** (`Util/Unlocks`, pure and Lune-tested):
- **Apps** whose screen is built. Apps still "Coming soon" (Messages, Skills) have
  `available = false` in `Config/Apps` and aren't announced until their screen lands. The Garage
  was switched on in Milestone 6.3.
- **Equipment and vehicles** that are on sale, cost something, are gated by level only, and come
  from a tier built in Maplewood. Free Standard tools aren't announced. The Cruiser Bicycle is
  announced from 6.3 (level 5, with its price, benefit and whether you can afford it); its Open
  button goes straight to the bike's page in Shopping.
- **Clubs and events:** the running clubs and the Evening Social.
- **Taught courses** (`Config/Training`, Level 14): the T&L Academy's forklift course, headed "Training".
  Its Open goes to the Career tab in Skills, where the credential is. Only once `Training.OPEN` is on.
- **Jobs are never on the card** (Julie, 2026-12-25: "on the level card we do not need to list the
  new jobs"). New job types, bigger delivery routes and bigger dog walks stay in the list with
  `card = false`, so a save still records them and no one hears of an old job later.
- **Wallpapers, icon packs and ringtones** belong on the card too, once one has an unlock level.
  None has today. The first one that gets a level needs three things together: its source in
  `Util/Unlocks.build`, Shopping holding it back, and the purchase check on the server.
- A future config (careers, businesses, properties, districts) adds one small source to
  `Util/Unlocks.build`. Its entries then get the card, the badges and the saving with no other
  change. Vehicles already work: any item in the Vehicle category is listed as a vehicle.

**The card** (`UnlockController`):
- "LEVEL UP! Level N", then sections: New apps, Vehicles, Equipment, For your home, At Threads,
  Clubs and events. Content that comes later is headed "NEW FOR YOU".
- Equipment and vehicles show the price, a short benefit, and **"You can afford it"** (green) or
  **"$X more to go"** (gold). It updates if your cash changes while it's up.
- Each line has an **Open** button that goes straight to its phone app (Shopping, Inventory,
  Community).
- It ends with the next thing a card would list ("Next: Level 6 opens Pro Leaf Blower."), or "Keep
  working to grow your name."
- A level with nothing to list (Level 12 today) gets a short card: "Well done!" and that line.
- Skipping levels gives one card for all of them.
- It stays until you tap Continue or Open.

**When it shows** (`UnlockService` decides):
- Never during a job, a taught course or a community event (gathered or running): it waits, then shows when
  you're free.
- After a job's or a run's own reward card has gone.
- **Once:** the save records what you've been told and whether you've seen the card. Respawning
  doesn't bring it back. Leaving before closing it means it shows once on your next visit, on
  any server.
- Players who were already levelled before this was built get no flood of old news: their
  first check credits what's already open, quietly.
- Content that reaches the game later (the Garage screen, the bike going on sale) is announced
  the same way to players already past its level, as "New for you". New jobs alone give no card.
  Since 6.3, a player
  already at level 5 or higher gets the Garage and the Cruiser Bicycle once that way (Lune test
  "unlocks: the Garage and the bike open at level 5, and come once to players already past it").

**The badges:** each app with new things gets a red count. It goes when you open the app, from
the card or the home screen. Saved, so it's still there after rejoining. **Grind Line's badge is
kept for missed calls:** new job types add no badge
(your correction, 2026-12-12).

## Tested

**Lune:** 175 passed (6 new: every config feeds the list and every entry opens a real app; only
what's in the game is announced; level 2's and 3's contents; badges, affordability and "next";
a future vehicle and app plugging in; the service's guards and the old banner gone).

**Studio Play, one player (2026-12-12):**

| Test | Result |
|---|---|
| A new save at level 1 | No card. |
| Level 2 | Card: Inventory, Shopping, Pro Gardening Kit ($150 · $150 more to go), Car Wash, Lawn Mowing; "Next: Level 3 opens Community". Badges: Shopping 2, Inventory 1, Grind Line 2. |
| Open on Shopping | The card closed, Shopping opened, its badge went. |
| Asking again, as a rejoin does | No card again; the other badges kept. |
| Level 3 during a Car Wash job | Only the badges updated; the card came when the job ended. |
| Respawning with the card up | Still up, not sent twice. After Continue and another respawn, no card. |
| Level 3 to 5 at once | One "Level 5" card with levels 4 and 5. |
| Level 6 while signed in to the Running Club | No card while signed in; it came on leaving. |
| A job's reward taking the player to level 10 while in a run | Held while the run's status was Running, then "Level 10: nothing new opens at this level". |
| Opening Inventory from the home screen | Its badge went (on the server too). |
| Console | No errors. |

**Not tested yet (⏳ in the master checklist):** a real rejoin in the published game (Studio
can't save), and how the card looks on a phone.

## Corrections (2026-12-12, after your review)

1. **Grind Line's badge is for missed calls only.** New job types have no badge (`badge = false` in
   `Util/Unlocks`); badges an earlier test save got for them are cleared on the next check. Tested:
   level 2 badges Shopping 2 and Inventory 1, none on Grind Line; the card still lists Car Wash and
   Lawn Mowing.
2. **The Running Club no longer signs you back in after you leave** until you walk out of the
   gathering area and back in. The cause: the "you left" mark was cleared whenever you couldn't
   join, so taking a job at the fountain cleared it and ending the job signed you back in. Now only
   being outside the area clears it. Tested: left at the fountain, stayed 2.5 s, took and ended a
   Car Wash there, still not signed in; walked 42 studs out and back in, signed in.

177 Lune tests pass (2 new).

## Career milestones (2026-12-12, Milestone 7.5)

Level 10's **Maplewood Professional** uses this same card and save, so there's no second
system. Details are in [MILESTONE_7_PLAN.md](MILESTONE_7_PLAN.md) (Phase 7.5 report).

- `Config/Milestones` lists career milestones. There is one: level 10.
- `Util/Unlocks` adds a `Milestone:<id>` entry. It has no badge and is `always` announced, even on
  a save's first check, so players already at level 10 get it once as "New in Maplewood".
- Before the card is sent, `UnlockService` calls `ProfessionalService.award`. That gives the cap,
  the achievement and Mr. Collins's message, each only once. The card lists only what the player
  really has.
- The card waits while a job is on, while a call is ringing or accepted, and during the Running
  Club. It stays saved until seen.
- A card identical to one already seen and dismissed (same level, same number of entries) is still
  sent.
- `UnlockController` draws a milestone card with its own look:
  - green and gold, with the emblem and the shine;
  - the work tiles;
  - NOW YOURS with Open buttons.
  
  On short screens it uses a compact header.
