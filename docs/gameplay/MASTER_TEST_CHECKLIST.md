# Master testing checklist: Milestones 3 to 12

Every verification still open from Milestone 4 (Living Maplewood) and Milestone 5 (Shopping,
inventory and equipment), in one list, so each system is tested once. Milestone 5A (Community
Events) is added as it's built, in Part F; Milestone 6 (the Garage and the bicycle) in Part G;
the level unlocks in Part H; Milestone 7 (lifestyle) in Part I; Milestone 7A (bicycle cargo and
delivery routes) in Part J; Milestone 7B (the phone) in Part K; Milestone 8 (social and community)
in Part L; Milestones 9 to 11 in Parts M, N and O; Milestone 12 (Westbridge) in Part Q.

Phase 5.5 is **paused** (2026-12-12) while Milestone 5A goes ahead. Nothing in Parts A to D is
marked passed unless it was tested.

**Phase 5A.6 (2026-12-12):** every open item here is sorted (launch-critical, development check,
or safe to defer) and grouped into four sessions for you in
[MILESTONE_5A_CLOSEOUT.md](MILESTONE_5A_CLOSEOUT.md), with steps and expected results. 41 items
are open.

Status key:
- ✅ **Passed**: done and seen working. Each says when, where and how.
- ❌ **Failed**: done and wrong (then fixed and retested, or still open).
- ⏳ **Not yet tested**.
- ⏸ **Deferred**: not part of this checkpoint, by your decision.

Nothing is marked passed without being tested. A Studio test is not the published game, and
Studio on this PC is not a phone. Each result says which it was.

Who does each test:
- **Part A, Claude in Studio:** one player in Studio's Play mode, plus the automated tests.
- **Part B, you start Studio with 2 players:** you press Start, and Claude drives both players.
- **Part C, you in the published game:** saving only works there.
- **Part D, you on a phone.**

The checkpoint tag `checkpoint-upgrades` is made once Parts B, C and D are done or you accept
what's left.

## ⏳ The player-data fix: Robux purchases, a full save, jobs and settings (your list, 2026-12-19 late)

Gameplay's fix (8f463f1, in Studio, not published) stops a full Player from cutting a job, a
purchase or a Robux receipt off partway. You approved publishing it, and the driving fix,
separately from Levels 11 and 12. The check is in
[PLAYER_DATA_FIX_CHECK.md](PLAYER_DATA_FIX_CHECK.md).
- **Your seven items, each as rows:**
  - Gameplay runs them in Studio on a save filled to the limit, using its receipt hooks;
  - you run the rows on Grind Line Test: a real purchase, rejoining, and your own save.
- **Only you buy anything with Robux.**
- **To settle first (Executive Development):** the Robux wallpapers are products in The Grind
  Line's universe, so a purchase on Grind Line Test will probably be refused. Your rows stop at
  J1 if it is. Studio's own test prompt probably can't help: Studio's place is in Grind Line
  Test's universe too (Gameplay confirms at its next turn). So the choices are:
  - test products for the test copy. Your purchases on Grind Line Test spend real Robux, and
    Studio could then also test them for free;
  - or the live game, after publishing.
- **Gameplay's Studio hooks are built** (9ae91b4; QA read them): a made-up receipt, a refused
  save, a resend, two at once, and leaving partway. They go into Studio at Gameplay's next turn.
- **Not resolved until the Studio rows pass, then yours.** No publication is authorized by it.

## ❌ OPEN, URGENT: driving regression (found by you, 2026-12-19): fixed in Studio; one older passenger bug (M4) needs your call, then your phone

In your playtest, you couldn't get out of the vehicle, and the gas and brake controls were missing.
It isn't known whether that was on your phone (version 87) or in Studio.
- **Transportation & Logistics leads the fix; QA checks it.**
- **The cause (T&L, 32f3b1f; QA read the change): a full set of player attributes.**
  - A player's attributes share 1,024 bytes, and past that Roblox refuses any new one.
  - Version 87's bike fix (Q-T6) wrote two new ones in the middle of getting in: after you were
    seated, before your screen got its controls.
  - On a well-used save that write is refused, so you sat with no Gas, Brake or Get out and
    couldn't jump out.
  - A blank Studio save hides it. That's why the retest now plays as an existing player, as you
    asked.
  - The fix: getting in writes nothing on the player, as in version 86. 314 tests pass, with the
    handling unchanged.
- **A second, older bug with the same symptoms** (51598f9): Get out pressed while reversing held
  the reverse pedal, so the pickup reversed for good. Fixed too.
- **Both fixes are in Studio, listed for the next save, and not yet published.**
- **QA's first suspect (the bike fix's two lines) was the cause.** The second (the controls
  failing at join) is ruled out.
- **The same limit affects other departments:** on that save, Inventory's `Equip_` writes were
  refused too. It's open with Executive Development, and every playtest now checks L3.
- **Still open: whether Gas and Brake were literally not on screen.** That isn't reproduced. They
  hide when a keyboard or controller is connected to the phone. A screenshot from your next phone
  test settles it.
- **The retest:** [DRIVING_REGRESSION_RETEST.md](DRIVING_REGRESSION_RETEST.md), played as an
  existing player (your direction, 2026-12-19 late).
  - **In Studio,** each play is set up through the game's own paths: Level 10, the bike with its
    basket and panniers, every Professional tool, and cash. Gameplay's version 5 start, once it's
    in Studio, makes it a saved version 5 player. S2 also fills the player's attributes to the
    limit on purpose.
  - **Runs:** a desktop, the phone emulator, and the 2-player local server.
  - **On your phone, on Grind Line Test:** what needs your real save and real touch.
  - **Your own save** is never touched in Studio, and is checked unchanged on the phone.
- **Before any publication,** T&L reports the cause, the fix and the results. All three are now
  reported.
- **Not resolved until the Studio retest passes** (your direction). Every Studio row now passes or
  is explained, as an existing player with the player's attributes full, **except M4** (the
  2-player run, 2026-12-19 late, which you started).
  - **M4: a passenger can get out while the pickup is moving.** It's older than version 87 (there
    since M0/M1, 12-18), and only testers drive today.
  - **Your call:** fix it before the repair is published, or publish with it open. T&L has
    proposed a small server check. QA recommends fixing it first, then running M4 again.
  - **Then, on your phone after you publish:** real touch (H1–H5, and U4, which needs two
    fingers), rejoining on your real save (R3–R5, I2), a job with a Professional tool (O3), and
    the passenger's view and the wheels (M4, M6).

  Then it's resolved.
- **Five small findings from the retest** (details in the retest):
  - ✅ getting into the pickup from the bike now tells you when the bike goes back to the Garage
    (you approved it; T&L, c575e8d, in Studio, rechecked);
  - ✅ testers only: on an iPhone in landscape, "Test saves" covered the drive Reset button. Gameplay
    has fixed it (hidden while you're in a vehicle), in Studio, and it passed in a real seat in the
    2-player run;
  - ✅ QA's own finding: the screen set `DrivingRole` before turning on the controls, unguarded.
    T&L now sets it last, in a pcall (78b515c, in Studio, rechecked);
  - ❌ a passenger can get out while moving (M4, above);
  - the bike button stays "Get off" after getting into the pickup from the bike, until tapped.
    New with version 87's bike change, testers only; T&L has proposed a fix (your call). New row
    E8 checks it.
- **Not in the game:** an owned pickup (only the bike can be owned), a driver's licence, and a
  driving test to complete.

| Item | Desktop | Emulator | 2 players | Your phone |
|---|---|---|---|---|
| Existing ownership and equipment (S1–S2, O1–O4) | ✅ (O3 partly: a job is for the phone) | – (desktop stands) | – (desktop stands) | ⏳ |
| The bicycle: ride, bring, store, retrieve (B1–B6) | ✅ | – (rode and got off) | – (desktop stands) | ⏳ |
| The pickup: spawn, reset, remove, sites (P1–P6) | ✅ (P6 corrected: an obstacle is your own pickup) | ✅ P1–P5 | – (desktop stands) | ⏳ |
| Getting in and out, with the causes (E1–E8) | ✅ E1–E7; E8 ⏳ (new) | ✅ E1–E6 (E2: finding 1) | – (desktop stands) | ⏳ |
| Steering, gas, brake, reversing (C1–C6) | ✅ C2–C6 | ✅ C1, C3–C5 | – (desktop stands) | ⏳ |
| Unexpected steering, sudden direction changes (U1–U7) | ✅ U1–U3, U6, U7 | ✅ U5 | – (desktop stands) | ⏳ (with U4) |
| Driving while using the phone (F1–F5) | ✅ | – (desktop stands) | – (desktop stands) | ⏳ |
| Reset (R1–R2) and rejoin (R3–R5, phone only) | ✅ R1–R2 | – (desktop stands) | – (desktop stands) | ⏳ |
| Multiplayer driving (M1–M8) | – | – | ✅ M1–M3, M5–M8; ❌ M4 | ⏳ |
| Real touch on your phone (H1–H5) | – | – | – | ⏳ |
| Your save kept safe (I1–I3) | ✅ I1; I3: no driving errors (L3's `Equip_` refusals are tracked in L3) | ✅ I1 | ✅ I1 (both players) | ⏳ |

## Every playtest, in Studio or published: the three log checks (from 2026-12-19)

Roblox now refuses any attribute string over 50 characters, on every instance (found by Fashion,
2026-12-19; it's what broke clothing in Part R). Setting a longer one throws an error, and a longer
one saved in the place is removed when the game loads.

All of an instance's attributes together may also hold only 1,024 bytes, about each name plus its
value plus 10. Past that, Roblox refuses any new one (found by T&L, 2026-12-19; it's what broke
getting into the pickup). A player with a well-used save is already near it. A refused write in
the middle of a step stops that step there. Only the server applies it: a screen's own copy of the
Player took 200 attributes in T&L's test (2026-12-19 late), so L3 shows in the Server log.

Every playtest from now on checks all three:

| # | Check | Where to look | Expected |
|---|---|---|---|
| L1 | No "exceeds 50 character limit" errors | Studio: the Output window, for the whole playtest. Published or on a phone: the Developer Console (`/console` in chat) → Log, both Server and Client | None |
| L2 | No "Removed invalid attribute" warnings | Studio: the Output window as Play starts. Published or on a phone: the Developer Console → Log → Server | None |
| L3 | No "Attribute total payload exceeds 1024 bytes" errors | The same places as L1, for the whole playtest. Studio checks need an existing player's setup: a blank Studio save is far below the limit and hides it | None. **Known, 2026-12-19:** on T&L's existing-player save, Inventory's `Equip_` writes were refused. **In Studio since late 2026-12-19:** Gameplay's fix (8f463f1) stops `Equip_` and `SkillXP_` (nothing read them). A well-used save (`"xp=4000 full"`) now has 19 Player attributes, about 430 of the 1,024 bytes by Roblox's own count, and no L3 line (Gameplay's measure). Not published yet, and every department still keeps to the budget ([PLAYER_ATTRIBUTE_BUDGET.md](PLAYER_ATTRIBUTE_BUDGET.md)) |

- Each result says which build it was, and whether it was Studio or published.
- A line that does appear is copied whole into the notes: it names the attribute.
- **Known in version 87 (Grind Line Test, 2026-12-19):** L1 should be clean. L2 still shows
  "Removed invalid attribute" for Motor Row's CM…, TC… and FloodPole pieces, the academy's cones
  and trucks, the dogs, and MaterialService's GL_SW… and GL_TradeMulch. Their owners shorten them
  at their next turns. Any other name is a new finding.

**L2 stays open until every group below is cleared and checked** (your direction, 2026-12-19: fixing
clothing didn't resolve the attribute issue). Each group is ticked only when two things are true:
- Executive Development's scan shows the group empty after its owner's turn.
- L2 shows none of its lines, in Studio's Output at Play start and then on the phone, on the next
  Grind Line Test build.

Owners as in the scan (`attribute-scan-2026-12-19.md` in the shared notes):

| Group still showing in version 87 | Owner | Cleared in version | Scan empty | L2 clean in Studio | L2 clean on the phone |
|---|---|---|---|---|---|
| Motor Row's CM… and TC… pieces (ServerStorage.GrindLineAssets) and FloodPole | Executive Development | | ⏳ | ⏳ | ⏳ |
| The academy's cones and trucks | Transportation & Logistics | | ⏳ | ⏳ | ⏳ |
| The dogs (ReplicatedStorage.Dogs) | Gameplay Development | | ⏳ | ⏳ | ⏳ |
| MaterialService's GL_SW… and GL_TradeMulch | Not named in the scan (MaterialService wasn't scanned): Executive Development to name the owner | | ⏳ | ⏳ | ⏳ |
- Executive Development scans the place for strings over 50 characters at its next Studio turn and
  sends each owner its list.

## Consolidated status (Phase 7.6, 2026-12-12): Milestones 3 to 7

**Milestone 7 approved as development complete (2026-12-12).** Baseline: commit 7ec9eec, place
version 419. The items below stay open; none blocks Milestone 7A planning.

Every open check across Parts A to I, once each. Duplicates are merged, so each row says which
earlier rows it covers. The detailed history stays in the Parts below, unchanged.

How the steps are done, for you and your son:
[PLAYER_TESTING_GUIDE.md](PLAYER_TESTING_GUIDE.md) (sessions 1–4). The "Guide" column gives the
step.

**Who:**
- **Claude:** Studio on this PC.
- **You:** the published game, real phones, two real players.

**Blocks:**
- **Checkpoint:** the verified Milestone 7 checkpoint (`checkpoint-lifestyle`).
- **Readiness:** Milestone 11, Maplewood Internal Readiness.
- **Launch:** the Level 30 public launch.
- **Nothing:** blocks nothing.

**Nothing open blocks development:** Milestone 7A can be planned and built once the Phase 7.6
report is reviewed.

### 1. Critical defects

| # | What | Status |
|---|---|---|
| 1.1 | None open. The last two were fixed: House Cleaning trash out of reach in the big homes (Part A, fixed in Studio; retest on a phone is row 5.6), and the hi-vis vest sinking into blocky torsos (Phase 7.6, fixed and seen in Studio). | ✅ none open |

### 2. Functional checks

| # | What to test | Why | Who | Expected | Status | Blocks |
|---|---|---|---|---|---|---|
| 2.1 | Apartment Cleaning, Hardware Delivery, Grounds Mowing and Center Gardening done by a real player (Part A rows). | The test bot got stuck indoors, so these were never finished for real. | You (guide 4) | Each finishes and pays normally. | ⏳ | Readiness |
| 2.2 | Real pacing on a fresh save: first call, each level's time, jobs, cash, purchases, time to Level 10 (Part I "30 minutes", Phase 7.1 model). | Only the model (81:27 to Level 10) and short Studio timings exist. A full session can't be done by the bot (see 2.1). | You (guide 4) | Level 10 in roughly 60–100 minutes of active play. Something new about every 10 minutes. | ⏳ | Checkpoint |
| 2.3 | A real hour at level 5+: how many messages come, and whether that feels right (Part I). | Message frequency was set by defaults, not play. | You (guide 4) | A few per hour, never a flood. | ⏳ | Nothing |
| 2.4 | A whole job done dressed, with the dog leash and the mower looked at (Part I). | The rewards dressed were checked (row 7.6 below); the look of tools on a dressed avatar wasn't. | Claude, or you while playing | Tools held normally, nothing clipping badly. | ⏳ | Nothing |
| 2.5 | Your own avatar on the bike saddle (Part G). | Body shapes differ. | You | Seated on the saddle. | ⏳ | Nothing |
| 2.6 | Server size is 36 (Part G). | A place setting only you can see. | You (Creator Dashboard) | 36. | ✅ 2026-12-13: you set it (it was 50); Open Cloud reads 36 | Launch |

### 3. Multiplayer (two real players; single-player checks never stand in)

| # | What to test | Why | Who | Expected | Status | Blocks |
|---|---|---|---|---|---|---|
| 3.1 | **Lifestyle isolation:** furniture, clothing, Try on, Wardrobe, Bank, Messages, Skills, Achievements and the Level 10 grant are each player's own; each sees the other's clothing and hair setting (Part I ×9, Part F ×1). | Every lifestyle system is per player and has only been run with one. | You + son (guide 1.1–1.5) | Each sees only their own; clothing is seen by both. | ⏳ | Checkpoint |
| 3.2 | **Transport:** bikes owned, ridden, parked and protected per player; a leaving rider's bike disappears; walking through each other (Part G ×6). | Bikes have only been tried alone. | You + son (guide 1.6–1.7) | As described in the guide. | ⏳ | Checkpoint |
| 3.3 | **Jobs:** both working at once, one job per house, shared shop counters, a player leaving mid-job frees the place, each job paid once to the right player, equipment tiers seen per player (Part B ×6, Part G ×1). | Job reservations are server-wide and were only tested with one player. | You + son (guide 1.8–1.10) | Both work; nothing is double-booked or double-paid. | ⏳ | Checkpoint |
| 3.4 | **Community:** a run together where one leaves or disconnects; different Fitness levels; the joggers block nobody; both Community apps agree; achievements are each player's own (Part F ×7; the run together already ✅ on two phones). | Leaving and disconnects were never tried with two. | You + son (guide 1.11) | The other finishes normally; rewards only for finishing. | ⏳ in part | Checkpoint |

### 4. Published persistence (saving only works in the published game)

| # | What to test | Why | Who | Expected | Status | Blocks |
|---|---|---|---|---|---|---|
| 4.1 | Cash, level, XP, stars, purchases, selected equipment, bike, Fitness, achievements and the reminder switch after rejoining (Part C ×2, Part F ×4, Part G ×1). | Studio doesn't save. | You (guide 2.1) | Identical; nothing missing or doubled. | ⏳ | Checkpoint |
| 4.2 | Home layout, outfit, hair setting; a Try on not kept (Part I ×3). | The same. | You (guide 2.1–2.2) | Layout and outfit back; try-on gone. | ⏳ | Checkpoint |
| 4.3 | Messages list and read state; introductions and shop news never sent twice (Part I). | The same. | You (guide 2.3) | The same list and state. | ⏳ | Checkpoint |
| 4.4 | The Level 10 grant (cap, achievement, Collins message) once, kept, never twice; a level-up card left open shows once on rejoining, then never (Part H, Part I). | The grant and card logic was tested in Studio, which doesn't save. | You (guide 2.4–2.6) | Each once only. | ⏳ | Checkpoint |
| 4.5 | One-time news for older saves: no flood of old unlocks; "New in Maplewood" for the Garage once; past runs credited once (Part F, G, H). | Only existing published saves can show this. | You (first visit after publishing) | One quiet card each, then nothing. | ⏳ | Checkpoint |
| 4.6 | Two servers start the Running Club at the same :00, with the joggers on the real hourly run (Part F ×2). | Needs real servers and the real clock. | You | Same moment; joggers return to their routines. | ⏳ | Readiness |
| 4.7 | Leaving mid-job in the published game (Part C). | Server cleanup on a real shutdown. | You | No error; the job ends cleanly. | ⏳ | Readiness |

### 5. A real phone (the Device Simulator never stands in)

| # | What to test | Why | Who | Expected | Status | Blocks |
|---|---|---|---|---|---|---|
| 5.1 | FPS and memory on the route Apartments → Oak Ln → Birch Ct → Main St → Park → Community Center, plus loading time (Part D, D1–D2). | No phone figures have ever been recorded. | You (guide 3A–3B) | Steady and playable, ideally 30 FPS or better. Shadows stay on. | ⏳ | Checkpoint |
| 5.2 | Touch in every phone app: Bank, Maps, Contacts, Shopping (all tabs and product pages), Inventory, Garage, Community, Home, Wardrobe and hair switch, Messages, Skills (Part D, F, G, I ×9). | Taps can't be sent in the simulator. | You (guide 3C) | Readable, easy to tap, lists scroll, pictures load. | ⏳ | Checkpoint |
| 5.3 | The level-up card and the Level 10 card on a phone (Part H, I). | The same. | You (guide 3C) | Fits, scrolls, buttons easy to tap. | ⏳ | Checkpoint |
| 5.4 | Jobs with touch, Pro equipment on a big lawn (Part D, D3–D4). | The same. | You (guide 3C) | Works; FPS normal. | ⏳ | Checkpoint |
| 5.5 | The bike, the Running Club (banner, circle, HUD, card, the 2-minute route at walking speed) and the achievement notice (Part F ×5, G ×3). | The same. The run's checkpoints and rewards passed in Studio, but the timed route by normal movement is **not verified**: Studio on this PC (7 FPS while testing) was too slow to walk it, so the test moved between checkpoints. On a normal phone it should take about 66 s. | You (guide 3C) | Finished well inside 2:00; prompts easy to tap. | ⏳ | Checkpoint |
| 5.6 | House Cleaning at 12 Oak Ln: every piece of trash reachable (Part A). | Fixed after your phone test; not retested there. | You | All trash collectable. | ⏳ | Readiness |
| 5.7 | Furniture and clothing textures appear (Phase 7.6 console: "Asset content representation is being generated" for 11 newer textures). | Roblox prepares new uploads for some time; a phone may show them late. | You (guide 3A) | Textures appear within a few seconds. | ⏳ | Nothing |
| 5.8 | **Milestone 7B rotation (test first):** with the phone's own rotation lock **off**, opening the in-game phone turns the game upright; closing turns it back. Then with rotation lock **on**. On both an Android phone and an iPhone (Part K). | The simulator turns the screen itself; a real phone's sensor and lock may behave differently. | You (guide 3R) | Unlocked: turns upright and back. Locked: stays sideways; "Bigger phone" gives a readable sideways phone. Report anything odd before the default is final. | ⏳ | 7B default |
| 5.9 | The thumbstick and jump button don't move the character while the full-screen phone is up, on the bike too; both come back on close (Part K). | Read in ControlModule's source and seen in Studio; never on a real touch screen. | You (guide 3R) | Character and bike stand still; no stray movement; the camera doesn't spin. | ⏳ | Checkpoint |
| 5.10 | Reading every app upright and with "Bigger phone": comfortable at arm's length, nothing cut off, buttons easy to hit (Part K). | Text sizes were measured in Studio, not read on glass. | You (guide 3R) | Readable without squinting; scroll rather than shrink. | ⏳ | Checkpoint |
| 5.11 | A call while holding the phone sideways, then while upright; answer and decline both ways (Part K). | The call never turns the screen; the feel needs a real hand. | You (guide 3R) | Answer and Decline easy to reach; no forced rotation. | ⏳ | Checkpoint |
| 5.12 | The two phone settings (Rotate, Bigger phone) still set after leaving and rejoining the published game (Part K). | Studio doesn't save. | You (guide 3R) | Same as you left them. | ⏳ | Nothing |

### 6. Performance and assets

| # | What | Status |
|---|---|---|
| 6.1 | Catalog assets not needed aren't replicated or rendered. Furniture and clothing meshes are built on the server only when bought (46 templates after buying all 51 pieces, in ServerStorage, never replicated); the player's own home is drawn only on their screen; ReplicatedStorage holds only the 61 job tools and props. | ✅ Claude, Studio, 2026-12-12 |
| 6.2 | Studio figures (this PC, Play, all 51 pieces bought, 4 test bodies): about 1.5 GB in all (Studio can't separate client from server), textures 314 MB, Lua heap about 1 GB, 24,098 workspace instances; 7 FPS while the four test bodies and the run were going. **Studio's figures don't stand in for a phone** (row 5.1). | Recorded, not a pass |
| 6.3 | Lighting, shadows, the pedestrians, traffic, NPCs and jobs were not touched in Milestone 7. | ✅ unchanged |
| 6.4 | Streaming, district loading, memory and multiplayer scale evaluated **before Westbridge** (Part E). | ⏳ Blocks Westbridge development, not 7A |

### 7. Accepted limitations

| # | What |
|---|---|
| 7.1 | The outfit appears about 8 s after loading (accepted 2026-12-12; the beanie look is backed up). |
| 7.2 | Body-type checks used Roblox's default blocky bodies at Rthro, slim and classic proportions, not real Rthro mesh bodies. |
| 7.3 | The Bank keeps the last 25 transactions. |
| 7.4 | Studio's Device Simulator shows screens but can't take taps. |
| 7.5 | The Studio test bot can't finish indoor jobs, so long real sessions need a player. |
| 7.6 | Dressed rewards (Phase 7.6): Fitness +100, XP +25, the same Car Wash pay, tip, XP and skill XP dressed and undressed. Clothing has no mass and no effect on walking speed (same speed and mass with and without 8 pieces). The dressed run was finished by moving between checkpoints, because Studio ran at 7 FPS. |

### 8. Future enhancements and deferred

- ⏸ StreamingEnabled stays off (Part E); it's evaluated before Westbridge (row 6.4).
- ⏸ Robux items (not built).
- ⏸ Sounds (Part D, D5, optional).
- Upgrades go in [UPGRADE_BACKLOG.md](../world/UPGRADE_BACKLOG.md).

## Part A: Claude in Studio

**Run of 2026-12-11.** A test bot did each job for real, with one player in Studio Play. It rang
the customer, walked to the site, did the work and was paid. It recorded the pay, XP, skill XP,
stars, the Bank entry and the reserved properties after each job.

You stopped the run at job 16 of 30 because the bot kept getting stuck indoors (in Threads, and
in Miss Reed's apartment). Everything after job 15 is not tested: Grounds Mowing and Center
Gardening Standard vs Pro, the kit's final numbers, and the Pro runs.

### A1. Every job with Standard tools (regression)

| Job (customer) | Result |
|---|---|
| Garden Cleanup (Mrs. Henderson) | ✅ $50, 25 XP, Landscaping +25, +1 ★, quality 88% |
| Lawn Mowing (Mr. Alvarez) | ✅ $75, 35 XP, Landscaping +35, +1 ★ (104 s) |
| Grounds Gardening (Mrs. Foster) | ✅ $175, 75 XP, Landscaping +75, +1 ★ (97 s) |
| Car Wash (Priya Shah) | ✅ $100, 45 XP, Automotive Care +45, +1 ★ |
| Group Dog Walk (Mr. Davis) | ✅ $175, 75 XP, Animal Care +75, +1 ★ |
| Dog Walking (Mrs. Morgan) | ✅ $100, 45 XP, Animal Care +45, +1 ★ (earlier trial run) |
| Window Cleaning (Mr. Russo) | ✅ $125, 55 XP, Cleaning +33, Property Maintenance +28, +1 ★, quality 93% |
| Grocery Delivery (Miss Reed; Mr. Brooks) | ✅ $45, 20 XP, Logistics +20, +1 ★; $50 with the on-time tip for Mr. Brooks |
| Leaf Blowing (Ms. Kim) | ✅ $150, 65 XP, Landscaping +65, +1 ★ |
| Fence Painting (Mr. Brooks) | ✅ $200, 85 XP, Property Maintenance +85, +1 ★ |
| Pressure Washing (Mr. Nguyen) | ✅ $250, 100 XP, Property Maintenance +70, Cleaning +30, +1 ★ |
| Floor Sweeping (Mr. Cooper) | ✅ $45, 20 XP, Cleaning +20, +1 ★ (26 s) |
| Threads Delivery (Miss Harper) | ✅ $45, 20 XP, Logistics +20, +1 ★. Took 113 s, so no tip (the bot was slow inside the shop). |
| Grounds Cleanup (Mrs. Foster) | ✅ $50, 25 XP, Cleaning +28, +1 ★, quality 92% |
| Apartment Cleaning (Miss Reed) | ⏳ The bot couldn't finish it in 15 minutes. Cancelled with no penalty. |
| Hardware Delivery (Mr. Wilson) | ⏳ The bot got stuck. The job was quit after 10 minutes (−1 ★, as Quit should do). |
| House Cleaning (big homes) | ❌ then fixed, ⏳ to retest on a phone. You (2026-12-12, phone, published) couldn't find one piece of trash at Mr. Alvarez's (12 Oak Ln) and had to quit. Cause: in both big homes, trash could land under the staircase or on its hidden ramp. Fixed (only open floor with 5 studs clear above); in Studio, 8 jobs gave 52 pieces, none under anything. |
| Grounds Mowing, Center Gardening | ⏳ Not reached. |

**For every finished job:**
- **Bank:** one entry with the right amount ("Job: …").
- **Reservations:** nothing reserved afterwards.
- **Output:** no script errors from the game.
- **Pay and XP:** match the approved job table, which a Lune test also checks.

**Open question:** is the bot getting stuck only the bot, or can a real player get stuck there
too? That's untested. The bot walks by pathfinding and pushes into walls in tight rooms. Earlier
hand tests delivered a Hartwell box and a Threads bag normally.

### A2. Automated tests

✅ `lune run tests/run`: 132 passed, 0 failed (2026-12-11). These cover the job table, pay and XP
not depending on gear, purchases charged once, per-job choices, the gloves-to-kit save change,
two inventories never mixing, the shop tabs, and the reservation rules.

### A3. Not yet done in Studio

⏳ unless marked:
- Grounds Mowing and Center Gardening, Standard vs Pro;
- the Pro Gardening Kit's final measurements. The Phase 5.3 numbers stand: 19–23% faster at
  houses, 17% on the grounds;
- Pro runs of each tool;
- ✅ opening each phone app (2026-12-12, Phase 5A.6, Studio Play at Level 10, by clicking): all 9
  open and go back with no errors; Skills, Garage and Messages show "Coming soon", as planned;
- Cancel, Quit and Disconnect;
- memory with the 29 product pictures (Studio figure only).

## Part B: two players in Studio (you press Start, Claude does the rest)

Studio's Play button gives Claude only one player. With your two-player test running, Claude can
drive both players, as in the Milestone 4 multiplayer test.

**Your steps:**
1. In Studio, open the **Test** tab.
2. Under **Clients and Servers**, set the number of players to **2**.
3. Press **Start**. A server window and two player windows open.
4. Tell Claude they're open. Leave the windows alone until Claude says it's done (about 30
   minutes). Then press **Stop** in the server window.

**What Claude checks with the two players:**

| # | Test | Status |
|---|---|---|
| B1 | **Purchase isolation:** Player 1 buys the Wide-Deck Mower, Player 2 the Pro Gardening Kit. Each one's Inventory and Bank show only their own; each one's cash only drops by their own price. | ⏳ |
| B2 | **Equipment appearance:** Player 1 mows with the Pro mower while Player 2 mows with the Standard one. Each player's screen shows the other's tier (orange or gray, plate text). Player 2's orange kit gloves and a Pro leash's orange cord show on Player 1's screen. | ⏳ |
| B3 | **Equipment works per player:** both on jobs at once with different tiers. Each job uses its own player's tool values, neither is refused work, and both are paid the normal amounts. | ⏳ |
| B4 | **Starter jobs and work areas:** Player 1 sweeps the Threads floor while Player 2 is offered and does a Threads window, sidewalk or order job. Two Threads orders are out at once. Mrs. Foster offers the park paths to one player and the playground to the other. Grounds Cleanup and the park's leaf blowing at the same time. | ⏳ |
| B5 | **One job per house still holds** (Milestone 4 regression): while Player 1 has a job at a house, Player 2 is never offered that house. | ⏳ |
| B6 | **Leaving mid-job** (Milestone 4 regression): Player 1 leaves halfway through. Player 2's screen clears Player 1's work and tools, and the place comes free for Player 2. | ⏳ |

Three players taking orders from one shop at once needs a third player. Two at once tests the
same code (each order holds only its own slot).

**Also in this session:** the tests marked "Part B" in F2 (the Running Club and Fitness) and G1
(vehicles).

## Part C: the published game (you)

Saving only works in the published game. Studio can't save for this place, and that's left as it
is.

**Before you start:** publish the current version (File > Publish to Roblox). Use an account that
has at least $250 and is level 2 or higher.

| # | Test | Status |
|---|---|---|
| C1 | **Purchases are kept** | ⏳ |
| C2 | **Each job's equipment choice is kept** | ⏳ |
| C3 | **Leaving mid-job** (Milestone 4 regression in the published game) | ⏳ |

**C1: purchases are kept**
1. Join the game. Note your cash.
2. Open the phone, then **Shopping**. Buy the **Pro Gardening Kit** ($150).
3. Check:
   - cash dropped by exactly $150;
   - **Inventory** shows the kit as owned and in use;
   - **Bank** shows "Hartwell Pro Gardening Kit", -$150.
4. Take a Garden Cleanup call. You should be wearing orange gloves and holding orange tools.
5. Leave the game, then join again.
6. Check that all of these are unchanged: your cash, the kit in Inventory, the Bank entry, and the
   orange tools on your next Garden Cleanup.

**C2: each job's equipment choice is kept**
1. Open **Inventory** and tap the kit.
2. Switch **Garden Cleanup** to **Standard**. Leave the other gardening jobs on Pro.
3. Leave the game, then join again.
4. Open Inventory. Garden Cleanup should still say Standard and the others Pro.
5. Take a Garden Cleanup call. Tools should be gray, with no gloves.
6. Take a Grounds Gardening call if you get one. Tools should be orange, with gloves.

**C3: leaving mid-job**
1. Start any job and leave the game halfway through.
2. Join again. You keep your stars and cash, the job is gone, and that customer can call again.

**Tell Claude:** for each step, whether it matched, and anything that didn't.

**Also in this session:** the tests marked "Part C" in F2 (the Running Club and Fitness), G1
(vehicles) and H (level unlocks).

## Part D: a real phone (you)

Studio on this PC can only shrink its screen to a phone's size. Frame rate, memory and touch
need a real phone. Use a typical phone (not the newest) with the published game.

| # | Test | Status |
|---|---|---|
| D1 | **Frame rate and memory** around Maplewood (Milestone 4 left these unrecorded) | ⏳ |
| D2 | **Memory with all 29 product pictures** loaded | ⏳ |
| D3 | **Touch controls** in the phone apps and on jobs | ⏳ |
| D4 | **Pro equipment on a phone** (looks, plates, frame rate on a big lawn) | ⏳ |
| D5 | **Sounds** (optional, from the Milestone 4 backlog) | ⏳ |

**Turn on the readout first:** Roblox menu (≡) > Settings > **Performance Stats** on. It shows
the frame rate (FPS) and memory (Mem) at the top of the screen.

**D1: frame rate and memory.** Write down the FPS and Mem in each place:
1. right after spawning;
2. on Oak Ln;
3. on Main Street outside the shops;
4. in the park by the fountain;
5. during a mowing job;
6. during a dog walk.

**D2: memory with all the product pictures**
1. Stand in your apartment. Write down Mem.
2. Open **Shopping**. Scroll slowly to the bottom of Equipment.
3. Open each product, then go back.
4. Open **Inventory** and scroll it all.
5. Wait 10 seconds and write down Mem again.
6. Close the phone. After 30 seconds, write down Mem once more.

**D3: touch controls.** Check each is easy to tap and read, and note anything too small or hard to
hit:
- **Phone:** the Phone button, answering and declining a call, the app icons, the back arrow.
- **Shopping:** the tabs, product cards, Buy and Confirm, Cancel, scrolling.
- **Inventory:** the Standard/Pro switches for each job.
- **Jobs:** the job card's Quit, using a tool, the on-screen joystick, following the arrow.

**D4: Pro equipment on a phone**
1. With a Pro item, take its job.
2. Check the tool shows orange and black.
3. Read the "HARTWELL PRO" plate from close up (mower bag, vacuum, blower, washer machine).
4. On a Grounds Mowing job with the Wide-Deck Mower, write down the FPS.

**D5: sounds (optional).** Listen to the background sounds (birds, traffic, the park), footsteps and
the job tools. Note anything too loud, too quiet or missing.

**Tell Claude:** the numbers, and anything that felt slow, small or wrong.

**Also in this session:** the tests marked "Part D" in F2 (the Running Club and Fitness) and G1
(vehicles), and the level-up card on a phone (H).


## Part F: Milestone 5A, Community Events and Fitness (Phases 5A.1 to 5A.5)

Added 2026-12-12 with Phase 5A.1; F3 added with Phase 5A.2, F4 with Phase 5A.3, F5 with Phase 5A.4, F6 with Phase 5A.5. Phase 5.5 above is **paused, not finished**: its ⏳ tests stay
open, and `checkpoint-upgrades` still waits for them.

### F1. Claude in Studio (one player, Studio Play, 2026-12-12)

| Test | Result |
|---|---|
| Lune: schedule maths, the phases, a Studio test run, the Running Club's settings, rewards limited to Fitness XP and XP, the route check (order, speed, height, repeats), the new save fields | ✅ 138 passed, 0 failed |
| The real hourly schedule: the gathering opened on the hour, by itself | ✅ at :00:00, the run started at :01:00 |
| Level lock: a level 1 player standing at the fountain isn't signed in | ✅ |
| Gathering at level 3: the banner, the circle at the fountain and the Leave button show; calls pause | ✅ (screenshot) |
| A call ringing when the player steps into the circle | ✅ declined, no star lost |
| Ringing a job while gathered | ✅ refused |
| A player with an accepted job stands in the circle | ✅ not signed in, no banner, the job untouched; signed in once the job ended |
| Leave during the gathering | ✅ calls back at once; stays out until stepping out of the circle and back in |
| Studio buttons "Run Club now" and "Start run" | ✅ |
| A full run: 56 checkpoints followed by the server | ✅ |
| Respawning mid-run | ✅ kept 18/56 and carried on; calls stayed paused |
| Skipping ahead to a later checkpoint | ✅ not counted |
| Teleporting between checkpoints faster than 24 studs/s | ✅ not counted until the real-pace time had passed |
| Standing 30 studs above a checkpoint | ✅ not counted; counted once on the path |
| Completion reward | ✅ exactly +100 Fitness XP and +25 XP (85 → 110). Cash, stars and skills unchanged. One reward message. |
| Calls after the run | ✅ resumed; duty status unchanged (On stayed On) |
| A player who was Off duty, through gathering and leaving | ✅ still Off afterwards |
| Wandering 230 studs away mid-run | ✅ out after 21 s ("Left the route · No penalty"); nothing lost; calls back |
| Script errors | ✅ none from the new code |

Notes:
- Studio ran this PC at about 9 to 20 FPS during the run, which slows a character below 16 studs
  per real second. The test character's walk speed was raised so it kept about 12 to 18 studs per
  real second. That's still under the server's 24 limit, which stayed on.
- After the respawn, the test character was put back on the path. A real player walks out of the
  apartment; the test bot can't.

Fixed during this testing:
- A tree over the path was taken for the ground at one checkpoint, so it couldn't be reached. Now
  only solid ground counts.
- Leave during the gathering signed the player straight back in. Now it holds.

### F2. Still to test (⏳)

| Test | Who | How |
|---|---|---|
| ✅ The reminder 5 minutes before | Claude in Studio | Done in F3 with the "In 5 min" button. On the real hourly schedule it comes at :55. |
| ✅ The reward message saying "Level N!" when the 25 XP levels you up | Claude in Studio | Done in F3. |
| ✅ The phone's duty card saying calls are paused | Claude in Studio | Done in F3. |
| ✅ in part (2026-12-12, published game, you and your son on two phones): you finished the same run together and each got the reward. ⏳ Still open: one leaving doesn't affect the other. | Part B (2 players) | You press Start with 2 players; Claude drives both. |
| ⏳ Disconnecting mid-run | Part B | One player leaves the game during a run: no error, the other carries on. |
| ⏳ Stats and Fitness XP kept after rejoining; the same run never rewarded twice, even on another server | Part C (published) | Finish a run, rejoin: Fitness XP is still there. |
| ⏳ Two servers start the run at the same moment | Part C (published) | Two players on different servers watch the same :00. |
| ⏳ The banner, circle, checkpoint ring and Leave button on a phone | Part D (phone) | Join a run on the phone: easy to read and tap, FPS normal. |
| ⏳ 5A.2 on a phone: the start and finish banner, the HUD with percent and the progress bar, the trail, the completion card and its button | Part D (phone) | Run the whole route on the phone; the card fits and "Nice run!" is easy to tap; FPS normal while the joggers run. |
| ⏳ Two players following the joggers: nobody is blocked or pushed, and a slower player still finishes | Part B (2 players) | One player keeps up with the leader, the other walks behind the back jogger. |
| ⏳ The joggers on the real hourly run, and back to normal afterwards | Part C (published) | Watch a :00 run: both joggers come to the fountain, run, and go back to their routines. |
| ⏳ Fitness XP, Fitness level and walking speed kept after rejoining | Part C (published) | Finish a run (Fitness 2, speed 16.5), leave, rejoin: still Fitness 2 and 16.5; run stats kept. |
| ⏳ Two players at different Fitness levels in one run, and a dog walker at high Fitness | Part B (2 players) | Each keeps their own speed; the dog walker stays at 8 (9 to 10 with the Pro leash). |
| ⏳ The 2-minute route on a real phone at walking speed | Part D (phone) | Run it at Fitness 1: done in about 66 s, well inside the 2:00. Fitness speed feels right on touch controls. |
| ⏳ The Community app's reminder switch kept after rejoining | Part C (published) | Switch the Running Club reminder off, leave, rejoin: still off, and no reminder at :55. Switch it on again: the reminder comes. |
| ⏳ The Community app on a real phone | Part D (phone) | Open it at Level 3+: the tabs, the switch and Get Directions are easy to tap, Events and My Fitness scroll, the picture loads, FPS normal. |
| ⏳ Two players' Community apps | Part B (2 players) | Both see the same countdown and status; each sees their own Fitness, runs and reminder. |
| ⏳ Achievements kept after rejoining, with their first dates | Part C (published) | Finish your first run (First Steps), leave, rejoin: still unlocked, same date, and no notice again. |
| ⏳ Past runs credited once in the published game | Part C (published) | Join with a save that finished runs before 5A.5: one quiet card ("N achievements unlocked for your past progress"). Rejoin: nothing new. |
| ⏳ Each player's achievements are their own | Part B (2 players) | Player 1 finishes a run and Player 2 leaves it: only Player 1 unlocks First Steps and sees the notice; each Achievements tab shows only its own player's medals, counts and dates. |
| ⏳ The achievement notice and the Achievements tab on a real phone | Part D (phone) | The notice is readable and clear of the thumbstick and jump button; the medals look crisp; the tab scrolls; FPS normal. |

### F3. Phase 5A.2, Claude in Studio (one player, Studio Play, 2026-12-12)

| Test | Result |
|---|---|
| Lune: the route's length and time, its landmarks in order, roads crossed only on crosswalks, pacer speeds below walking speed, still 6 pedestrians, the progress figure, a Studio run that's upcoming | ✅ 143 passed, 0 failed |
| "In 5 min": the reminder 5 minutes before (an F2 test) | ✅ "Maplewood Running Club starts in 5:00 at the Maplewood Park fountain" |
| The start and finish banner from the reminder time | ✅ "Next run in 4:59 · Level 3+", then "Gather here · starts in 0:39", "Run in progress · Finish here" (screenshots) |
| The two joggers during the gathering | ✅ the jogger and one borrowed pedestrian, dressed as the two runners, came to the fountain and waited there; nobody added |
| The joggers during the run | ✅ the leader went first, the other 3 s later at the back |
| A full run of the new route | ✅ all 50 checkpoints followed by the server |
| The HUD while running | ✅ "🏃 44% · next: Oak Ln · 2:22 left", Leave, the progress bar, the trail to the next checkpoint (screenshot) |
| The percentage | ✅ rose steadily from 0% to 97%, then the finish |
| Completion | ✅ confetti, and the card "Run complete! 🎉 · +100 Fitness XP +25 XP · Your first group run · 504 m" (screenshot) |
| "Level N!" when the 25 XP levels you up (an F2 test) | ✅ 85/90 → "Level 4!" in the message and on the card, "Group runs: 2", Level 4 · 20/120 XP |
| The phone's duty card during a run (an F2 test) | ✅ "Calls paused while you're at the Maplewood Running Club…" |
| Calls after the run | ✅ resumed, still On duty |
| The joggers after the run | ✅ both went back to their routines. The borrowed one (a shopper) came back as the shopper in their own clothes. |
| A gathering nobody joins | ✅ both joggers let go when the run would start |
| Walking into a standing resident | ✅ walks straight through (it was blocked before the fix below) |
| Script errors | ✅ none |

Notes:
- As in F1, the test character's walk speed was raised (22) because Studio ran at a low FPS here. It
  stayed under the server's 24 studs/s limit.
- The test character walks in straight lines, so it was sent round the fountain basin at the start.
  A real player just walks round it.

Fixed during this testing:
- Residents and pedestrians could block a player who walked into them. Roblox turns a humanoid's
  torso collision back on, and this was there before 5A.2. Every drawn body is now in a "Residents"
  collision group that touches nothing.

### F4. Phase 5A.3, Claude in Studio (one player, 2026-12-12)

Also covers the 2-minute route that replaced the 5A.2 route.

| Test | Result |
|---|---|
| Lune: the 10 thresholds and speeds (and 1 XP below each), Fitness XP past level 10 with speed capped at 21, Fitness never going down, the speed order (job, vehicle, Fitness, 16), dog-walk speeds at any Fitness, the anti-cheat limits above 21, a full route at 21 counted, saved Fitness XP and run stats kept | ✅ 149 passed, 0 failed |
| All 10 Fitness levels in game ("Fit +") | ✅ 16, 16.5, 17, 17.5, 18, 18.5, 19, 19.5, 20, 21, each applied at once |
| 99,999 Fitness XP | ✅ level 10, speed 21 (capped); back to 99 XP gave 16 |
| Real ground speed at Fitness 10 | ✅ measured 21.0 studs/s |
| Standard dog walk at Fitness 10 | ✅ 8 (from the job), dog on the leash |
| Respawning mid dog walk | ✅ still 8, dog back on the leash |
| Cancelling the dog walk | ✅ back to 21 (Fitness) |
| Pro leash group walk at Fitness 10 | ✅ 9 with one dog |
| Quitting the group walk | ✅ back to 21 |
| Finishing a dog walk | ✅ 9 during it (Pro leash owned), back to 21 after, paid |
| A job with no pace of its own (Grounds Cleanup) | ✅ kept the Fitness speed, 21 |
| Respawning outside a job at Fitness 6 | ✅ 18.5 before and after |
| A high-Fitness run (Fitness 9, 20 studs/s, the longer 5A.2 route) | ✅ all checkpoints counted, no refusals. The reward took it to Fitness 10: "Fitness 10! · walk speed 21" on the card, and 21 at once |
| The 2-minute route at exactly walking speed (16) | ✅ 66 s, every checkpoint counted; finished with 16 s to spare after starting 34 s late. The first run gave "Fitness 2! · walk speed 16.5" |
| Time running out mid-run | ✅ "Time's up · … No penalty", calls back, speed unchanged |
| The joggers on the 2-minute route | ✅ both ran it; the leader went back to jogging; the back jogger was let go and left to come back as himself |
| Script errors | ✅ none |

Notes:
- Studio ran physics at about 20 FPS here, so a walking character covers only about 5 studs a real
  second. The walking-speed test therefore moved the character smoothly along the route at exactly
  16 studs per second of server time, instead of walking it. The server's checks were the same as
  for a real player.
- After this test the back jogger's pace went from 11 to 12 (about 91 s round), so it finishes
  inside the 2 minutes. The Lune timing test covers it.
- Saves can't be tested in Studio (no API access). Keeping Fitness XP after rejoining is a
  published-game test in F2.

### F5. Phase 5A.4, Claude in Studio (one player, 2026-12-12)

The Community phone app. Clicks were real mouse clicks on the phone in Studio Play.

| Test | Result |
|---|---|
| Lune: the Level 3 unlock, the countdown and the three statuses (and Upcoming again once a run is over), My Fitness at all 10 levels (speed, percent over 16, next speed, an empty bar at each threshold, a half bar halfway, 1 XP short), the top level with XP past 15,000, runs and distance from Route events only, every event's listing, reminders saved per event, still one reward per run, no achievements yet | ✅ 155 passed, 0 failed |
| Level 2: tapping Community | ✅ locked, the icon shakes, "Community unlocks at Level 3" |
| Level 3: tapping Community | ✅ opens on Events: the fountain picture, "Upcoming", the countdown, meeting point, level, how long, rewards, the reminder switch and Get Directions (screenshots) |
| The countdown | ✅ matched the server clock to the second and ticked down in place |
| Live status | ✅ "Upcoming" → "● Gathering" ("Run starts in 0:59", "You're at the meeting point") → "● In Progress" ("1:59 left", "You're running: 1 of 36", then 6, 12 … as the run went on) → "Upcoming" again after the run, counting to the next hour exactly, with "You finished this run" |
| Get Directions | ✅ the phone went down and the gold trail led out of the apartment to the fountain; the pin read "Maplewood Running Club · The Maplewood Park fountain · 25 m" |
| Directions in the app | ✅ the button became "Stop directions"; pressing it cleared the trail ("Directions off") |
| Arriving at the fountain | ✅ directions stopped by themselves; the button went back to "Get Directions" |
| Get Directions during a job | ✅ "Directions show once your job is done"; the job's trail stayed through two job updates (the dog collected). After the job ended the fountain directions took over |
| Accepting a job while directions are on | ✅ the job's trail replaced them; after the job ended, no directions came back |
| Get Directions during a run | ✅ not shown (the run's own guide leads) |
| Reminder switch off | ✅ saved by the server (the event's view came back off); "In 5 min" then sent **no** reminder |
| Reminder switch on | ✅ saved; "In 5 min" sent the reminder |
| Completing a run with My Fitness open (Fitness 4, 1,950 XP, gliding at 17.5) | ✅ updated the moment the run finished: Level 5, 2,050 Fitness XP, "50 / 1,500 XP to Level 6", bar 3%, speed 18 (+12.5% over 16), next 18.5 at Level 6, 1 run, 294 m (screenshot) |
| All 10 Fitness levels on My Fitness ("Fit +") | ✅ 16 0%, 16.5 +3.1%, 17 +6.3%, 17.5 +9.4%, 18 +12.5%, 18.5 +15.6%, 19 +18.8%, 19.5 +21.9%, 20 +25%, 21 +31.3%; each level's threshold and next speed right; the level marked in the table |
| The progress bar | ✅ empty at each threshold, 25% at 1,250 XP (250 of 1,000 to Level 5) |
| The top level (15,000 and 99,999 XP) | ✅ "Level 10 · MAX", the full XP shown (99,999), a full gold bar, "Top speed reached", and the "Maximum Fitness level" card (screenshot) |
| No second reward | ✅ after the run ended: still 1 run, no more Fitness XP or XP, no second reward message |
| A dog walk at Fitness 10 | ✅ walking at 8; My Fitness says "On this job you walk at 8 · That's the job's own pace"; the Events card says the job comes first. Cancelling: back to 21 |
| Achievements | ✅ "Achievements are on their way"; nothing to press, nothing earned |
| The other apps | ✅ Bank and Shopping opened and worked after Community; going back and opening Community again starts on Events |
| Respawning with the app open | ✅ speed 21 kept, the app still live |
| Script errors | ✅ none (one existing place asset, 203785492, warns about its type; not from this phase) |

Notes:
- The run was done by moving the character smoothly at exactly 17.5 studs per second of server
  time (Fitness 4), as in F4. The server's checks were the same as for a real player.
- Studio can't save, so the reminder switch staying set after rejoining is in F2 (published game).
- The phone was at Studio's window size here, not a phone screen. The phone test is in F2.

Fixed during this testing:
- Directions asked for during a job were dropped by the job's next update (collecting the dog),
  although the app said they'd show once the job was done. Now only a job starting replaces them.

### F6. Phase 5A.5, Claude in Studio (one player, 2026-12-12)

Achievements. Studio Play with Studio's in-memory save. Clicks were real mouse clicks on the phone.

| Test | Result |
|---|---|
| Lune: the seven achievements' names, counts, rarities and categories (all seven categories ready), every threshold unlocking exactly at its count and once, original unlock times kept, never lost even if the count went down, past runs credited once and marked, only finished Running Club runs counting (not Fitness XP, the Fitness level, player XP, runs joined or another event), bad save values, progress text, the completion percent, the client's copy, checked after each confirmed run, no rewards touched | ✅ 162 passed, 0 failed |
| A brand-new save | ✅ 0 runs, nothing owned; the tab shows "0 of 7 unlocked", every medal grey with a lock, each with its progress ("0 / 1 run · 1 to go"), "Next: First Steps · 1 more run" (screenshot) |
| Fitness alone | ✅ Fitness 10 with 99,999 Fitness XP: nothing unlocked, and the join check credited nothing |
| Past runs (a save with 37 finished runs and no achievements) | ✅ the join check credited First Steps, Neighborhood Runner, Dedicated Runner and Maplewood Athlete, all marked as past progress; **one** quiet card, "4 achievements unlocked for your past progress", with the best medal (30, silver) and no sound (screenshot) |
| A real run (Fitness 1, moved at 17 studs per second of server time) | ✅ the event's reward unchanged: +100 Fitness XP, +25 XP, 294 m, Fitness 2, walk speed 16.5. First Steps unlocked straight after; the open Achievements tab changed at once to "1 of 7 unlocked", the bronze medal and "Earned Dec 12, 2026"; the notice showed with the chime (screenshot) |
| Every threshold (Studio "AddRun": one more finished run, then the same check a run gets) | ✅ nothing at 4, 14, 29, 49, 99 and 149 runs; Neighborhood Runner at exactly 5, Dedicated Runner at 15, Maplewood Athlete at 30, Running Club Champion at 50, Maplewood Legend at 100, Elite Athlete at 150 |
| No duplicates | ✅ run 151 and a second join check unlocked nothing; each achievement kept its first unlock time |
| Several at once | ✅ the notices queued and showed one at a time |
| The notice | ✅ medal, "ACHIEVEMENT UNLOCKED", the name, "Bronze · Running Club"; the elite one purple and platinum (screenshot); the chime played (1.15 s, quiet) |
| The medals | ✅ bronze for 1 and 5, silver for 15 and 30, gold for 50 and 100, purple and platinum with a star for 150; drawn from frames, no images |
| The Achievements tab with all seven | ✅ "7 of 7 unlocked", "100% complete", every medal in colour, each with its rarity, requirement, description and earned date |
| Locked progress | ✅ at 22 runs: "22 / 30 runs · 8 to go", "22 / 50 runs · 28 to go" and so on, with bars (screenshot) |
| During a job (Hardware Delivery) | ✅ an unlock's notice showed under the cash, level and stars, clear of the job card and the trail; the job carried on and paid as normal ($45 + tip, 20 XP); achievements unchanged by the job |
| Respawning | ✅ the achievements and their dates kept; the next unlock's notice still showed; walk speed kept |
| Script errors | ✅ none (the existing 203785492 asset warning only) |

Notes:
- Studio can't save, so keeping achievements after rejoining is a published-game test in F2.
- The Studio actions `SetRuns`, `AddRun`, `JoinCheck` and `ClearAchievements` (no buttons) only
  work in Studio, like the other dev actions.

Fixed during this testing:
- The notice first sat at the top of the screen, where it covered the top of the run's "Run
  complete!" card and the finish banner. It now sits under the HUD's top-left column.
- The medal row in the collection was too wide for the phone, and the lines between achievements
  were dark and off-centre. Both fixed.

## Part G: Milestone 6, vehicles

Phase 6.1 (the vehicle foundation) was tested in Studio Play with one player on 2026-12-12. The
results are in [MILESTONE_6_PLAN.md](MILESTONE_6_PLAN.md) (Phase 6.1 report): ✅ player
pass-through, refusals (no bike, level, indoors), Bring, one bike only, riding speed 26 at top
Fitness, getting off back to Fitness speed, Put away, deliveries, getting off when work starts, the
Running Club, dying while riding, rate limit and junk input.

Phase 6.2 (riding, animations and sounds) was tested the same way on 2026-12-12 (Phase 6.2 report):
✅ seated on the saddle with the wheels on the ground, the stopped pose, pedaling with its pace
following the speed, the rolling sound louder and higher with speed, the freewheel tick on
stopping, leaning into turns and back upright, getting off giving the normal height, speed and
jump back, the Ride prompt (only while parked, only on your own bike).

Phase 6.3 (the Garage app and buying) was tested the same way on 2026-12-12 (Phase 6.3 report):
✅ the level-5 card (Garage, bike with price and affordability), the empty Garage, Browse
vehicles, refusals for cash and level, buying at the Spoke & Pedal counter, one Bank entry, no
second purchase, no bike spawned, the Garage's statuses and buttons (Retrieve, Ride, Dismount,
Store), the reasons (indoors, a delivery, the run), distance and directions to a parked bike, the
🚲 HUD button and vehicle toasts.

Phase 6.4 (final checks) was tested the same way on 2026-12-12 (Phase 6.4 report): ✅ getting off
by itself when a job's work starts, with Fitness speed, height and jump back (re-tested after
6.2's weld); the Running Club sign-in while riding; dying while riding (parked where there's
room, back in the Garage where there isn't); leaving the game while riding (the bike removed); the
**success measure**: 9 Birch Ct, 291 studs from the apartment door, 18.0 s walking at 16, 13.7 s
at top Fitness, **11.2 s by bike** (38% and 18% quicker, in game time). In Studio's device
simulator (Galaxy A06, not a real phone): the Garage fits; the 🚲 button was 32 points tall and
now keeps 44 on touch screens.

### G1. Still to test (⏳): your part

Each test belongs to one of your sessions above, so it's done with the others in that session.

| Test | Who | How |
|---|---|---|
| ⏳ Each player sees the other's parked bike, and can't ride, move or put it away | Part B (2 players) | Claude parks Player 1's bike; Player 2 walks up to it: no Ride prompt; Player 2's Ride/Bring only ever brings out their own. |
| ⏳ Another player riding past: seated and pedaling, their bike's sound fading with distance, no lean on your screen | Part B (2 players) | Player 1 rides past Player 2, stops, rides on. |
| ⏳ Two players buy bikes: each owns only their own | Part B (2 players) | Both buy the Cruiser Bicycle: each pays $300 once, has one Bank entry and a Garage with one bike. |
| ⏳ One player leaves while riding | Part B (2 players) | Player 1 leaves on the bike: their bike disappears on Player 2's screen too, and Player 2 can carry on riding. |
| ⏳ Two players can still both work: nothing about a job feels different now that players don't collide | Part B (2 players) | Both on jobs at once, walking through each other near the work. |
| ⏳ The bike is kept: buy it, leave, rejoin | Part C (published) | Still yours, In the Garage, the same Bank entry, nothing charged again; Ride works. |
| ⏳ An existing save at level 5 or more is told once | Part C (published) | First visit after this update: "New in Maplewood" with the Garage and the Cruiser Bicycle. Rejoin: not again. |
| ⏳ Two players leave the apartment together and pass through each other | Part C (published) | Two phones, out of the front door at the same time. |
| ⏳ Riding and parking on a phone | Part D (phone) | Ride with the thumbstick: steering, the lean, getting on and off, FPS normal while riding. |
| ⏳ The riding look and sound on a phone, and the Ride prompt's tap target | Part D (phone) | Tap Ride on your parked bike: easy to hit; the pose and sound as on PC. |
| ⏳ The Garage, the 🚲 HUD button and the counter prompt on a phone | Part D (phone) | The 🚲 button is easy to tap; the Garage reads well and its buttons (24 points tall on a small phone in Studio's simulator, like every phone app's) are easy to hit; the Spoke & Pedal counter prompt is tappable. |
| ⏳ Your own avatar on the saddle | You (any session) | Ride with your usual avatar: seated on the saddle, not floating or sunk in (body shapes differ). |
| ⏳ Server size is 36 | You (the place's settings) | Creator Dashboard → the game → Places → the place → Server size. Roblox's own setting is 50. |

## Part H: level unlocks (the level-up card and badges)

Built and tested in Studio Play with one player on 2026-12-12: see
[LEVEL_UNLOCKS.md](LEVEL_UNLOCKS.md). ✅ the card's contents at levels 2, 3 to 5 and 10, Open
buttons, badges cleared by opening an app, held during a job and a run, once only after
respawning, no old news for a new save.

| Test | Who |
|---|---|
| ⏳ Level up, leave before closing the card, rejoin: it shows once, then never again (published game) | You |
| ⏳ The card on a phone: readable, scrolls, Open and Continue easy to tap | You |
| ⏳ An existing save (already levelled) gets no flood of old unlocks on its first visit after this update | You |

## Part I: Milestone 7, lifestyle

Plan: [MILESTONE_7_PLAN.md](MILESTONE_7_PLAN.md). Milestone 6's open checks (Part G1) stay open
and unchanged.

**Phase 7.1 (2026-12-12), foundation and pacing tests.** Nothing is visible to players yet.

| Test | Who | State |
|---|---|---|
| Lune: lifestyle optional, cosmetic, not shown; collections and prices; clothing proposals; studio spots; home layouts; messages; pacing (something new within 10 min, career unchanged); save fields | Claude | ✅ 191 passed |
| Studio: every furniture spot clear of walls, trim, windows, the door and the kept furniture (overlap query from the floor to 6 studs up) | Claude | ✅ |
| Studio: the new modules load; play starts, the save loads, no script errors, no lifestyle unlocks | Claude | ✅ |
| Rojo: Studio matches disk (123 scripts) | Claude | ✅ |

**Phase 7.2 (2026-12-12), Home and the Home app.** Only the three sample sofas are made; the other
33 pieces wait for your approval of the samples.

| Test | Who | State |
|---|---|---|
| Lune: furniture bought like any item, kept, never a tool; equal collection prices; place, switch, put away; level-up entries name the piece and open Home; drawn locally with no collision; HomeService after InventoryService; every made piece has its prop | Claude | ✅ 195 passed |
| Studio (play): buying a sofa charges $200 (Bank), puts it in the Sofa spot against the wall, facing the room; no collision, touch or query; the floor marker hides | Claude | ✅ |
| Studio (play): switch to another owned sofa, put it away (marker back), restore the original; refused when not owned, in the wrong spot or an unknown action; both sofas still owned | Claude | ✅ |
| Studio (play): Preview shows an unowned sofa outlined in gold for a minute, then the real layout returns; the server's layout never changes | Claude | ✅ |
| Studio (play): the server has no furniture parts (only each player's own screen does) | Claude | ✅ |
| Studio (play): Home app at level 2: My home (residence, floor plan, spots), a spot's page (Equipped / Owned / price / Locked / Coming soon), Decorations, Properties; Shopping's Home tab and product page; the level-up card's "For your home" section | Claude | ✅ |
| Rojo: Studio matches disk (126 scripts) | Claude | ✅ |

**Phase 7.2 completion (2026-12-12): all 36 pieces made and on sale.** Catalog:
[HOME_CATALOG.md](HOME_CATALOG.md).

| Test | Who | State |
|---|---|---|
| Lune: all 36 made, on sale, none Coming soon; furniture loaded on demand (kept on the server, built after the world, per-player cap, only furniture sent, older pieces given back, busy retried, late pieces redraw, pictures load when scrolled to) | Claude | ✅ 197 passed |
| Studio (play): bought all 36 through `BuyItem`: $4,785 charged, a Bank line each; a second purchase refused | Claude | ✅ |
| Studio (play): each collection placed in full and photographed: every piece at full size in its spot, prints on the walls, desk pieces on the desk; no clipping through walls, windows or furniture; no collision, touch or query | Claude | ✅ |
| Studio: the armchair spot (5.2 square) stays 2.2 studs clear of the open front door; the side table, floor lamp, bed and dining spots measured clear | Claude | ✅ |
| Studio (play): Restore empties the home, shows the original bed and rug, keeps ownership | Claude | ✅ |
| Studio (play): preview of an unowned piece not yet on the screen: fetched, outlined, layout and cash unchanged | Claude | ✅ |
| Studio (play): level 2 card lists the six decorations; at level 4, 18 available and 18 locked with their levels | Claude | ✅ |
| Studio (play): the server's world has no furniture; a screen held at most 22 pieces with a full home, and at most 10 while scrolling all 36 pictures | Claude | ✅ |
| Rojo: Studio matches disk (127 scripts) | Claude | ✅ |

**Phase 7.3 (2026-12-12): Threads and the Wardrobe, with three samples** (Navy Baseball Cap, Denim
Jacket, Everyday Runners). Catalog and limits: [CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md).

| Test | Who | State |
|---|---|---|
| Lune: the approved catalog (15 pieces, $1,125, plus the cap); one piece per slot, replace, take off, restore, a preview never saved, cleaning a saved outfit; the cap given once at 10 and only once made, never sold; clothing bought like any item and worn at once; no collision/touch/query; XP, reputation, Fitness and cash untouched; save field; pacing | Claude | ✅ 200 passed |
| Studio (play): bought the three samples: $160, a Bank line each; a duplicate refused; unmade pieces and the cap refused | Claude | ✅ |
| Studio (play): five bodies (the player's own R15, R15 classic, R15 Rthro-shaped, R15 slim, R6): the cap on the head, shoes on the feet, the jacket on the torso; front, side and back screenshots | Claude | ✅ |
| Studio (play): running (the run cycle) and riding the bike: the pieces follow, nothing floats or clips the bike; on and off the bike while dressed | Claude | ✅ |
| Studio (play): Take off, "My own avatar" (the original shirt and shoes come back), wear all three again; bad or unmade pieces refused | Claude | ✅ |
| Studio (play): Try on for a minute shows the piece; Stop trying on ends it; the saved outfit unchanged | Claude | ✅ |
| Studio (play): respawn dresses again (0.25 s) | Claude | ✅ |
| Studio (play): walk speed unchanged (16); every worn part has no collision, touch, query or weight | Claude | ✅ |
| Studio (play): Inventory's Wardrobe tab and Shopping's Clothing tab, with ✓ Wearing | Claude | ✅ |
| Studio (play): at level 10 the unmade cap isn't given, can't be bought or worn | Claude | ✅ |
| Rojo: Studio matches disk (130 scripts) | Claude | ✅ |

**Phase 7.3 completion (2026-12-12): all 15 pieces, the Professional Cap (given from Phase 7.5) and
"Hide my hair under hats".** Screenshots: notes folder, `phase73-catalog/`.

| Test | Who | State |
|---|---|---|
| Lune: all 16 made (flat with art, 3D with a model); 15 on sale for $1,125; the cap never on sale, refused as not for sale, not given while `GRANTS_ON` is off; the hair switch off by default, saved, the player's choice | Claude | ✅ 201 passed |
| Studio (play): bought all 15 at level 10: $1,125, 15 Bank lines (10 Clothing, 5 Accessory); a level 10 piece refused at level 1; a duplicate refused; the cap refused ("Given free at level 10, never sold") | Claude | ✅ |
| Studio (play): the level-up card lists the new Threads pieces; the cap isn't listed | Claude | ✅ |
| Studio (play): eight pieces at once (beanie, sunglasses, leather jacket, vest, jeans, Elite Runners, backpack, watch) on the player's own R15: front and back screenshots, each piece in place; own shades and shoes hidden, chain kept | Claude | ✅ |
| Studio (play): conflicting slots: cap replaces beanie; hoodie, work shirt, tee and denim jacket each replace the shirt; one runner replaces another; take off, and take off again refused | Claude | ✅ |
| Studio (play): hair switch on with the beanie and the Professional Cap (hair hidden); hair back when the hat comes off; Turn off / Turn on from the Wardrobe screen; a bad value refused | Claude | ✅ |
| Studio (play): respawn with the switch on: all pieces and the hidden hair back | Claude | ✅ |
| Studio (play): "My own avatar": no Threads part left; hair, glasses, shoes, own shirt and pants back; the switch kept | Claude | ✅ |
| Studio (play): Try on: one at a time, ends by itself at 60 s | Claude | ✅ |
| Studio (play): all 20 job tools handed out while dressed; the leaf blower, grocery bags and window pole photographed: nothing clips | Claude | ✅ |
| Studio (play): bike bought, ridden at 26, got off at 16, while dressed; the backpack clears the seat | Claude | ✅ |
| Studio (play): jumping (7.2 studs) and swimming (a temporary pool in the playtest) while dressed: pieces stay on | Claude | ✅ |
| Studio (play): Running Club while dressed: joined, signed in, checkpoints counted at normal speed (the run's timer ended it before the finish) | Claude | ✅ (partial) |
| Studio (play): Shopping's Clothing (10) and Accessories (5) tabs: every card has its picture, price, level and ✓ Owned; the product page | Claude | ✅ |
| Studio (play): console has no script errors | Claude | ✅ |
| Rojo: Studio matches disk (130 scripts) | Claude | ✅ |

**Phase 7.4 (2026-12-12): the Messages app.** Screenshots: notes folder, `phase74-messages/`.

| Test | Who | State |
|---|---|---|
| Lune: every job has thank-yous and every customer an introduction; the words promise nothing and sell nothing; thank-yous by quality, relationship, chance and cooldowns; introductions once and only when ready; shop news only real, open, unowned products, each once; community only real events; one message at a time, quiet after joining, first inbox at most 3; retention keeps introductions; old saves safe; the service never pays | Claude | ✅ 209 passed |
| Studio (play): nothing at levels 1 and 4; at level 5 the card announces Messages and the first inbox comes (2 introductions, the Running Club invitation); the app's badge | Claude | ✅ |
| Studio (play): portraits, names, previews, "Just now", unread counts; newest conversation first; one conversation per sender | Claude | ✅ |
| Studio (play): a thank-you 35 to 37 s after a finished job (Mr. Davis's own line, then Priya Shah's); cash, XP and stars unchanged when it comes | Claude | ✅ |
| Studio (play): no thank-you after two cancelled jobs and one quit | Claude | ✅ |
| Studio (play): introductions once each, only from customers ready and not met | Claude | ✅ |
| Studio (play): shop news with the bike owned: never the bike; running shoes, the Professional range, then single products, all on sale at the player's level | Claude | ✅ |
| Studio (play): community: the Running Club invitation, Mrs. Foster's park message | Claude | ✅ |
| Studio (play): opening a conversation marks only that sender read (server); Mark all as read leaves 0 and clears the badge | Claude | ✅ |
| Studio (play): respawn keeps every message and sends nothing again | Claude | ✅ |
| Studio (play): buttons: directions (gold trail, phone closes), View in Shopping (the product page), Open Community, View in Contacts | Claude | ✅ |
| Studio (play): during a job, a Directions button leaves the job's card and trail alone; the directions show after the job ends | Claude | ✅ |
| Studio (play): a call rings over the Messages app as usual; nothing arrives during a job | Claude | ✅ |
| Studio (play): the empty inbox screen | Claude | ✅ |
| Studio (play): a fresh server puts the outfit on at 8.2 s (was about 15 s); all 46 pieces done at 14.8 s; the beanie keeps its approved look | Claude | ✅ |
| Studio (play): console has no script errors | Claude | ✅ |
| Rojo: Studio matches disk (134 scripts) | Claude | ✅ |

**Phase 7.5 (2026-12-12): level 10, Maplewood Professional.** Screenshots: notes folder, `phase75-level10/`.

| Test | Who | State |
|---|---|---|
| Lune: the milestone and its card entries; the achievement (level 10, no rewards, no toast); Mr. Collins's message (once, kept, never trimmed, no reserved kinds switched on); the work history (every figure, missing data, ties, unknown jobs); the cap (never sold, no bonuses); XP at the cap; older tests updated for Skills, `GRANTS_ON` and the Milestone kind | Claude | ✅ 214 passed |
| Studio (play): level 9 to 10 through real jobs; the milestone card only after the last job's reward; the work figures right (3 jobs, $300, tips $25, 96%, 1 perfect, 3 customers, ★3, 179 XP) | Claude | ✅ |
| Studio (play): the card waits during a job (came 0.5 s after the reward), during a ringing call (came 1.5 s after declining) and while gathered for the Running Club (came 2.4 s after leaving) | Claude | ✅ |
| Studio (play): not dismissed, the card comes back when the server is asked again (the next visit); dismissed, it never comes again, also after respawning | Claude | ✅ |
| Studio (play): an existing level 10 save (dev `Professional Reset`): one "New in Maplewood" card, the cap, the achievement and one message given once; cash unchanged | Claude | ✅ |
| Studio (play): respawn gives no second cap, message or achievement; cash unchanged | Claude | ✅ |
| Studio (play): the cap in the Wardrobe, free, not worn; Wear and Remove; the card's Open goes to the Wardrobe | Claude | ✅ |
| Studio (play): the achievement owned with its time; no separate toast | Claude | ✅ |
| Studio (play): Mr. Collins's message: exact text, unread and badged, Open Skills opens the app | Claude | ✅ |
| Studio (play): the Skills app: Overview, My Skills (zero-XP skills shown, a skill opened), Career; updates live after a job at level 10 | Claude | ✅ |
| Studio (play): regular XP at level 10: TotalXP 1,375 → 1,420 after a job, still level 10 · MAX; skill XP as usual | Claude | ✅ |
| Studio (play): the card on an iPhone 17 Pro screen (Device Simulator, sideways): fits, text clear of the buttons, list scrolls (taps can't be sent in the simulator) | Claude | ✅ looked at |
| Studio (play): regression during these tests: jobs, calls, Messages, the Wardrobe and the Running Club gathering worked as before | Claude | ✅ |
| Studio (play): console has no script errors | Claude | ✅ |
| Rojo: Studio matches disk (138 scripts) | Claude | ✅ |

**Phase 7.6 (2026-12-12): testing and closeout.** Screenshots: notes folder, `phase76-closeout/`.

| Test | Who | State |
|---|---|---|
| Lune: the catalog. Equipment $2,900 (9 items), bicycle $300, three collections $1,595 each (12 pieces each, levels 2 to 10), Threads $1,125 (15 pieces), the cap free and never sold; **$9,110** across 61 purchasable items | Claude | ✅ |
| Studio (play): a fresh save at level 10 bought all 51 lifestyle pieces (each charged exactly its price, $5,910) and the bike; the cap refused ("Given free at level 10, never sold"); a second hoodie refused ("You already own this") | Claude | ✅ |
| Studio (play): before and after buying and wearing everything: level, total XP, stars, Fitness, walking speed (attribute, source and Humanoid), every skill's XP, achievements and the job offers identical; the same Car Wash at 100% paid the same ($100, tip $20, 45 XP, Automotive Care +68, Customer Service +8) | Claude | ✅ |
| Studio (play): Home placed 10 spots and 3 decorations from the purchases; the Skills app's career earnings counted job income only | Claude | ✅ |
| Studio (play): all 11 apps opened and closed through the phone (Bank, Community, Contacts, Garage, Grind Line, Home, Inventory, Maps, Messages, Shopping, Skills) | Claude | ✅ |
| Studio (play): four outfits covering all 15 pieces and the cap on R15 classic, Rthro-proportioned, slim and R6 bodies (Roblox's default blocky bodies) | Claude | ❌ then fixed: the hi-vis vest sank into blocky torsos at the shoulders and sides. Blocky torsos now get a roomier fit (rounded avatars unchanged). ✅ after the fix on all four. The rest sat correctly. |
| Studio (play): a complete Running Club run wearing 8 pieces: all 35 checkpoints, completed, Fitness +100 (level 2), XP +25 (1,345 to 1,370 at level 10), cash unchanged, walking speed 16 to 16.5 from Fitness, clothing still worn afterwards. Clothing has no mass and no effect on speed. | Claude | ✅ (moved between checkpoints: Studio ran at 7 FPS, too slow to walk the route in 2:00) |
| Studio (play): furniture and clothing meshes only on the server until bought (46 built after buying everything), never replicated | Claude | ✅ |
| Studio (play): console has no script errors (texture "being generated" warnings noted, row 5.7) | Claude | ✅ |

**Still to test (⏳):**

| Test | Who |
|---|---|
| ⏳ Two players in the studio: each sees only their own furniture and walks through the other's; jobs and movement unaffected | Part B (two players) |
| ⏳ A saved layout comes back after rejoining (published game; Studio doesn't save) | You (Part C) |
| ⏳ Clothing seen by the other player; "My own avatar" restores the original look | Part B |
| ⏳ Two players: each sees the other's cap, jacket and runners; each one's Wardrobe, purchases and Bank are their own; one's Try on isn't seen as bought | Part B |
| ⏳ An outfit comes back after rejoining; a Try on is not kept after rejoining (published game; Studio doesn't save) | You (Part C) |
| ⏳ The level 10 milestone in the published game: the cap, achievement and Collins message kept after rejoining and never given twice; a player already at 10 gets the card on their next visit (tested in Studio, which doesn't save) | You (Part C) |
| ⏳ Two players: each gets only their own milestone card, cap, achievement and message | Part B |
| ⏳ On a phone: the milestone card (scroll, Open buttons, Continue), the Skills app's tabs and skill cards, the cap in the Wardrobe | You (Part D) |
| ⏳ Dressed while working: the dog leash and the mower looked at on a dressed avatar (the rewards dressed ✅ Phase 7.6) | Claude, or you |
| ⏳ The hair switch seen by the other player, and kept after rejoining (published game) | Part B, then you (Part C) |
| ⏳ The Wardrobe tab, the hair switch, Shopping's Clothing and Accessories tabs and the product page on a phone: touch targets, scrolling, pictures load as scrolled to | You (Part D) |
| ⏳ The Home app, Wardrobe and Messages on a phone: readable, easy to tap | You (Part D) |
| ⏳ On a phone, a fully furnished home and scrolling Shopping's Home tab: smooth, memory steady (Studio's memory figures can't stand in for a phone) | You (Part D) |
| ⏳ Two players buying furniture at once on a fresh server: each gets their own pieces (the server builds the furniture about 15 s after it starts) | Part B |
| ⏳ A fresh save played for real to level 10: something new about every 10 minutes (the bot can't; moved to you, guide session 4) | You |
| ⏳ Messages kept after rejoining: the list, read state, introductions and products never sent twice (published game; Studio doesn't save) | You (Part C) |
| ⏳ Two players: each sees only their own messages; one's thank-you never reaches the other | Part B |
| ⏳ Messages on a phone: the inbox, a conversation, Mark all as read and the buttons easy to tap; the list scrolls | You (Part D) |
| ⏳ A real hour of play at level 5 or more: how many messages come, and whether that feels right (the defaults in MILESTONE_7_PLAN.md, Phase 7.4) | You (guide session 4) |

**Carried to Phase 7.6 (from the Phase 7.3 approval, 2026-12-12).** All six are rows above; Phase
7.6 closes them:
1. Two players see each other's clothing (Part B).
2. The outfit kept in the published game (Part C).
3. A real phone check (Part D).
4. The 12 newer pieces on R15 classic, Rthro-shaped, slim and R6 bodies.
5. A complete Running Club run while dressed.
6. The actual level 10 cap award (switched on and tested in Studio in Phase 7.5; the published
   game is still to do).

**Carried to Phase 7.6 (from the Phase 7.4 and 7.5 approvals).** Rows above: messages kept in the
published game, two players each seeing only their own messages, a real phone, and the level 10
milestone in the published game, with two players and on a phone.

The 7.3 loading delay is fixed (Phase 7.4 above) and the beanie look is backed up
([CLOTHING_DESIGNS.md](CLOTHING_DESIGNS.md)).


## Part J: Milestone 7A, bicycle cargo and delivery routes

Built in five phases, 2026-12-12 to 2026-12-13 ([MILESTONE_7A_PLAN.md](MILESTONE_7A_PLAN.md),
"Progress"). Screenshots: notes folder, `phase7a2/` to `phase7a4/`. Studio doesn't save, so every
Studio test below started from a fresh save.

| Test | Who | State |
|---|---|---|
| Lune (228 tests): cargo capacity and fitting, the kit never charged twice, route sizes by level, stop order (each package after its counter), target and minimum times, one-way package states, shares summing exactly to the route pay, settlement once, eligibility, call share, the catalog, level cards, Packages delivered, Mr. Cooper's news only with what it goes on | Claude | ✅ |
| Studio (play): basket, rack and panniers, and the kit bought in Shopping; fitted and removed in the Garage; seen on the bike (7A.2) | Claude | ✅ |
| Studio (play): every route at its largest size, ridden end to end: Threads $135, Grocery $135, Hardware $150, Main Street $225, with the approved XP; tips within 20% | Claude | ✅ |
| Studio (play): Main Street collects at Threads and Hartwell on the way; each package only after its own counter; nothing left on a counter; 4 packages on the bike; "Stop 3 of 6" | Claude | ✅ |
| Studio (play): nothing handed over while riding; getting off alone delivers nothing; a package in hand after getting off | Claude | ✅ |
| Studio (play): partial endings. A quit paid the delivered share and cost 1★. A cancel and a disconnect paid the share with no penalty. Nothing delivered paid nothing. Bank line "Job: … (n of m)". Main Street cancel after 1 of 4 paid $61. | Claude | ✅ |
| Studio (play): no reservations left after any ending | Claude | ✅ |
| Studio (play): accepting with too little room declined ("Needs room for 3 packages"); cargo can't be removed and the bike can't be put away mid-route | Claude | ✅ |
| Studio (play): single Grocery, Threads and Hardware deliveries unchanged ($45, 20 XP, 20% tip at full quality) | Claude | ✅ |
| Studio (play): a loaded bike adds 1 part per package; cargo massless, not colliding, shadows kept; Studio's FPS 13.2 empty and 12.9 with 3 packages (Studio on this PC, not a phone) | Claude | ✅ |
| Studio (play): console has no script errors | Claude | ✅ |

**Still to test (⏳):**

| Test | Who |
|---|---|
| ⏳ Two players: two routes from one shop at once; neither can hand over the other's package; routes never block the other's jobs; leaving mid-route frees the slot (guide 1.12 to 1.16) | Part B, or you (guide session 1) |
| ⏳ Cargo kept after rejoining; partial pay after leaving credited once; Packages delivered kept (guide 2.7 to 2.9) | You (Part C) |
| ⏳ A route on a phone: prompts, the job card, the Garage's cargo section, FPS riding loaded (guide session 3) | You (Part D) |
| ⏳ Real route times and earnings per minute (guide session 4) | You |
| ⏳ A server shutdown mid-route (best effort: see MILESTONE_7A_PLAN.md, 7A.5) | Published game, when convenient |
| ⏳ Mr. Cooper's cargo news arriving in play (tested in Lune; its timing is 30 minutes) | You (guide session 4) |

## Part K: Milestone 7B, the phone upright and sideways

Built in four phases on 2026-12-13 ([PHONE_ORIENTATION_PLAN.md](PHONE_ORIENTATION_PLAN.md),
section 8). Screenshots of the three layouts on the Galaxy A06 and iPhone 17 Pro: notes folder,
`phone-orientation/7b-final/`. Studio doesn't save, so every Studio test started from a fresh save.

| Test | Who | State |
|---|---|---|
| Lune (236 tests): every device's layout (desktop unchanged, tablets, compact, bigger, upright); 16 px or more upright and bigger; when the screen may turn upright; grid columns; no phone text size under 12 design px (about 280 checked) | Claude | ✅ |
| Studio, device simulator: iPhone 7, Galaxy A06, iPhone 17 Pro, iPhone 16 Pro Max. Sideways: today's phone with the "Bigger phone" and "Rotate" chips. Bigger: full screen, 16.0 px. Upright: full screen, 16.0–17.6 px. The phone is on screen in every case. | Claude | ✅ |
| Studio, device simulator: iPad 10th generation and Galaxy Tab A9 keep the sideways panel (14.0–14.4 px, never turned upright, no chips) | Claude | ✅ |
| Studio, desktop: same size, scale (0.815) and icon positions as before; text that was 9–11 px is now 12 | Claude | ✅ |
| Studio: all 11 apps opened by tapping, upright and bigger (A06), bigger (17 Pro); smallest text 16.0 px in every app; nothing cut off except the inbox previews (by design) | Claude | ✅ |
| Studio: opening on a phone with Rotate on turns the screen upright; closing turns it back; an incoming call never turns it | Claude | ✅ |
| Studio: the full-screen phone stops the character (touch controls off; ControlModule source checked) and brings them back on close and after a respawn; the job stayed active and its timer ran | Claude | ✅ |
| Studio: the open app, its tab and scroll position kept through rotation (0.50 → 0.50 both ways) | Claude | ✅ |
| Studio: Rotate off from upright turns the phone sideways and bigger; both settings saved in the session | Claude | ✅ |
| Studio: calls upright, compact, bigger (wide), and rotated mid-ring; a long job name wraps upright and fits on one line in the wide card; answering starts the job | Claude | ✅ |
| Studio: a message toast during a call waits until the call ends; the level-up card and achievements wait for the full-screen phone | Claude | ✅ |
| Studio: console has no script errors | Claude | ✅ |

**Still to test (⏳):** see section 5, rows 5.8 to 5.12, and guide session 3, part R.

## Part L: Milestone 8, social and community

Built in three phases on 2026-12-13 ([MILESTONE_8_PLAN.md](MILESTONE_8_PLAN.md)). Studio has no
API access, so every Studio test starts from a fresh save and the leaderboards show a Studio
preview of one server.

**Done (Claude, Studio, one player):**

| Test | Who | State |
|---|---|---|
| Lune (246 tests): invitation rules (cooldowns, three settings, auto-decline, expiry, rate limit); the public profile leaves out cash, Bank and earnings unless the player opts in; the Evening Social's schedule never overlaps the Running Club; the community statistics and achievements; weeks start Monday 00:00 UTC; the weekly count restarts and lifetime statistics stay; the weekly store's value and range; ranks with ties; only finished jobs count and a place pays nothing | Claude | ✅ |
| Studio 8.1: People tab and own profile drawn; profile data has only the allowed fields; inviting yourself refused; "Who can invite me" and "Show career earnings" saved as attributes; the invitation card, hidden while a call rings and back after; "Not now"; "On my way" gives directions | Claude | ✅ |
| Studio 8.2: a whole Evening Social (banner, circle, progress bar, three residents arrive and leave, count saved as 1); the Community card's wording and Invite players here opening People | Claude | ✅ |
| Studio 8.4: the Social's finish card on screen: "Thanks for coming! 🎉", "Community achievements", "Your first Evening Social", "See you!" | Claude | ✅ |
| Studio 8.3: Level in the player list; a real finished job adds 1 to the week, a quit job adds nothing; the Community Board drawn in the lobby (forest green, gold, cream); the Community app's card with "You: #1", the count, the highlighted row and the reset time; no errors | Claude | ✅ |

**L-B: two players in Studio (you press Start with 2 players, Claude drives both).** Done
2026-12-13: you started Studio with 2 players (Player1 and Player2) and Claude drove both. Every
check passed. No script errors (only Roblox's "Studio access to APIs" notices, expected with no
API access).

| # | Test | State |
|---|---|---|
| L-B1 | People lists the other player; their profile shows level, title and career, never cash or Bank; earnings only after they switch "Show career earnings" on | ✅ Studio 2026-12-13: Player1 saw Player2 in People. Player2's profile (every field checked) had no cash, Bank, balance or earnings. Earnings (300) appeared only after Player2 switched "Show career earnings" on; Player1's own stayed hidden. |
| L-B2 | An event invitation from Player 1 reaches Player 2 as a card; "Not now" shows Player 1 only "Not this time"; a second invitation within 5 minutes is refused; "On my way" gives directions | ✅ Studio 2026-12-13: the card "🏃 Player1 invites you" appeared on Player2's screen. After Player2 declined, Player1 got only "Not this time", and a second invitation was refused ("Not this time"). Later Player2 invited Player1, Player1 accepted and got directions to the fountain. |
| L-B3 | "Who can invite me": No one refuses every invitation; Friends only refuses a non-friend (two Studio test players aren't friends) | ✅ Studio 2026-12-13: with No one and then Friends only, Player2's invitations were refused ("Not this time") and nothing reached Player1. Back on Everyone, the next one arrived. |
| L-B4 | No invitation reaches a player on a job or with a call ringing | ✅ Studio 2026-12-13: refused while Player1's phone was ringing and while on the job ("They're busy right now", since changed to "Not this time" by your decision). |
| L-B5 | Running Club together: the banner and card list the other runner; the finish card says "Finished with …"; both get Running Mates; Community Regular after a run and a Social | ✅ Studio 2026-12-13: both ran the full route. Player2's result named Player1 as finishing first. When the run closed, both unlocked Running Mates; after the Social, both unlocked Community Regular. |
| L-B6 | Evening Social together: "👋 2 here"; both finish; each count is saved once | ✅ Studio 2026-12-13: the view counted 2 and the banner read "with Player1". Player2 stepped 30 studs away for 10 s mid-Social and came back. Each player was counted exactly once; stepping out and back in after finishing added nothing. |
| L-B7 | Leaving mid-invitation or mid-event clears that player's invitations and updates the other's list | ✅ Studio 2026-12-13: Player2 left with an invitation open to Player1. Player1 got "Closed", the card left the screen, and People was empty. |
| L-B8 | Community Board and app (Studio preview): both players listed in order; each player's own row highlighted only on their own phone | ✅ Studio 2026-12-13: each player's own count was right (Player1 3, then 4 after another real job; Player2 5). Both phones and the wall showed the same order (Player2 5, Player1 3), each highlighting only its own row. The other player's phone updated to Player1's 4. |

Blocking needs real Roblox accounts (Studio test players can't block each other), so it's in the
published-game session.

**L-C: the published game (you):** guide session 5.

| # | Test | State |
|---|---|---|
| L-C1 | Blocking: after A blocks B in Roblox, neither sees the other in People and neither can invite the other | ⏳ |
| L-C2 | Friends only, with real friends: a friend's invitation arrives, a non-friend's doesn't | ⏳ |
| L-C3 | Invite friends to play opens Roblox's invite screen | ⏳ |
| L-C4 | Settings ("Who can invite me", "Show career earnings") and the community counts are still there after leaving and rejoining | ⏳ |
| L-C5 | Friends and Global tabs show Professional XP (after your Creator Hub steps) | ⏳ |
| L-C6 | The Community Board is experience-wide: two servers show the same top 10 within 5 minutes; a player who has left stays on it; your weekly count is the same after rejoining | ⏳ |
| L-C7 | The Monday 00:00 UTC reset: the board empties, your count starts again, last week's top 3 appear at the foot; lifetime figures unchanged | ⏳ |

## Part M: Milestone 9, professional development

Built in five phases on 2026-12-13 ([MILESTONE_9_PLAN.md](MILESTONE_9_PLAN.md),
[MILESTONE_9_CLOSEOUT.md](MILESTONE_9_CLOSEOUT.md)). Studio has no API access, so every Studio test
starts from a fresh save; the dev panel's skill XP setting stands in for weeks of play.

**M-A: done (Claude, Studio, one player):**

| # | Test | State |
|---|---|---|
| M-A1 | Lune (257 tests): thresholds and levels, extension past 10, recognition only (no pay, XP or job changes); courses (only the skill's jobs at 85%+ count, one course at a time, Drop, done once); certification checks in order, permanent, no fee; the wall's order; next steps from the record, never restricting, nothing lost on a change of direction; the two centers | ✅ |
| M-A2 | Levels from saved XP; a real 95% Gardening job raised Landscaping 4→5 and Customer Service 1→2 with toasts; the Skilled achievement | ✅ Studio 9.1 |
| M-A3 | Training Center: E at the desk opens the sheet; Start course; a 95% Cleaning job and an 80% Gardening job don't count; three 95% Gardening jobs count 1, 2, then "Course complete"; a second course while one is active is refused; Drop from the Skills app | ✅ Studio 9.2 and 9.5 |
| M-A4 | Certification Office: all four checks shown and met; "Get certified" issues Certified Landscaper with the toast and the Certified achievement; the desk then shows ✓ CERTIFIED; the wall's top-left frame names the player | ✅ Studio 9.3 and 9.5 |
| M-A5 | Skills app: level pills and bars on My Skills; the skill card's "📜 Certified Landscaper"; the Career tab's next steps, Training ("Trained: Landscaping"), Certificates and "Later in your career" cards | ✅ Studio 9.4 and 9.5 |
| M-A6 | Guidance after real jobs and after certification: interests from the jobs done; the next course, XP to the next level, an untried skill; a certified skill says so | ✅ Studio 9.4 and 9.5 |
| M-A7 | Profile (Contacts → People → See my profile): top skills with levels (each level on its own line since 9.5), Certified and Trained rows, the Certified achievement | ✅ Studio 9.5 |
| M-A8 | iPhone 17 Pro (Device Simulator): the desk sheet fits inside the screen (fixed in 9.5: it ran 2 px past the top and bottom) | ✅ Studio 9.5 |
| M-A9 | No new script errors (only the known 203785492 asset warning and the "Studio access to APIs" notices) | ✅ |

**M-B: two players in Studio (you press Start with 2 players, Claude drives both).** Done
2026-12-13: you started Studio with 2 players (Player1 and Player2) and Claude drove both. Every
check passed. No script errors (only Roblox's "Studio access to APIs" notices).

| # | Test | State |
|---|---|---|
| M-B1 | Both take a course at once; each one's jobs count only for themselves | ✅ Studio 2026-12-13: Player1 on Landscaping Fundamentals and Player2 on Professional Cleaning Fundamentals, doing jobs at the same time. Each got only their own "1 of 3", "2 of 3" and "Course complete" toasts. |
| M-B2 | Both get certified; the wall shows both, newest first, each on the other's screen too | ✅ Studio 2026-12-13: Player1 became a Certified Landscaper, then Player2 a Certified Cleaning Professional. The wall showed Player2 top-left and Player1 next to it, on the server and on Player1's screen. |
| M-B3 | Each sees the other's certificate and course on their profile | ✅ Studio 2026-12-13: each player's view of the other's profile had the certificate, the course and the top skills with levels (level 5), and no earnings. |
| M-B4 | One leaves: their frame leaves the wall about a second later; the other's stays | ✅ Studio 2026-12-13: Player2 left; within 2.5 s the wall showed only Player1, now top-left. |

**M-C: the published game (you):** guide session 6.

| # | Test | State |
|---|---|---|
| M-C1 | Skill levels, a course in progress (with its count), finished courses and certificates are all still there after leaving and rejoining | ⏳ |
| M-C2 | A course and a certificate earned through real play (no dev panel) | ⏳ |
| M-C3 | On your phone: the Training Center and Certification Office prompts, the desk sheet, the Skills app's Career tab, and the wall are readable | ⏳ |
| M-C4 | Two players, the second player's own screen: the certificate wall shows both certified players, newest first (the Studio two-player test checked the wall on the server and on Player1's screen only; this limitation was accepted on 2026-12-13) | ⏳ |

## Part N: Milestone 10, economy, retention and frameworks

Plan: [MILESTONE_10_PLAN.md](MILESTONE_10_PLAN.md). No payout, price, XP reward or level threshold
changes in this milestone (the Car Wash's minimum time, 35 → 10 s, was your decision on 2026-12-13).

### N-A. Claude in Studio (one player)

| # | Test | Result |
|---|---|---|
| N-A1 | Car Wash: paid within a second of the work being done (work 27.7 s, paid 0.4 s later) | ✅ 2026-12-13 |
| N-A2 | Analytics (with `MetricsDebug` on): onboarding steps 1–5, the level funnel and time per level, call answers, a quit, a purchase (cash out), job pay (cash in) and the job's three times all logged | ✅ 2026-12-13 |
| N-A3 | Analytics in Studio send nothing unless `MetricsDebug` is on | ✅ by code and test |
| N-A4 | Course focus: during the Automotive Care course, 3 of 9 calls were car washes (about 0.4 expected without); with no car wash customer available, calls carried on with other work | ✅ 2026-12-13 |
| N-A5 | Featured skill: a job building today's skill (Logistics) gave +25% of its skill XP (38 = 20 × 1.5 + 8); pay and XP unchanged; the My Skills card shows the skill and the hours left | ✅ 2026-12-13 |
| N-A6 | Weekly goals: this week's three goals counted from real server events (8 jobs, 3 at Excellent, an Evening Social); 90% jobs didn't count as Excellent; all three gave the Sunglasses once and 1 week on the profile; the Community card showed it | ✅ 2026-12-13 |
| N-A7 | Economic framework (10.5): prices in hours-of-play bands, no compounding from employees, operating costs and offline income off, business balances private, and nothing in the game reads it yet | ✅ Lune |
| N-A8 | 10.6 regression, everything together (version 469): all 22 changed files matched Studio; natural on-duty calls with no course: 0 of 7 car washes; during the course: 3 of 7; the course refused below skill level 3; a perfect car wash paid as before with analytics (pay, tip, times, onboarding); a purchase; weekly goal progress; no errors in the console | ✅ 2026-12-13 |
| N-A10 | Your review requests (version 470): the cha-ching at volume 0.4; a Hardware Delivery ridden to Hartwell's counter, then "Deliveries are on foot" once the box was picked up | ✅ 2026-12-13 |
| N-A11 | Preferred Work (version 473): Animal Care preferred, 9 of 14 calls were dog walks; with a course on, 8 of 12 were car washes and no dog walks (the course first); no eligible car wash customer, other work rang; an unknown value ignored; the Grind Line card's buttons change the setting; a new player starts on "Any work"; no errors | ✅ 2026-12-13 |
| N-A9 | Two players in Studio (Milestone 10 code, version 470): the same goals and featured skill (Animal Care) for both; Player1's jobs counted only for Player1 and Player2's only for Player2; Player2's featured dog walk gave 63 Animal Care XP (45 × 1.10 × 1.25); Player1 finished the week and got the Sunglasses once while Player2 stayed unfinished; Player2 saw Player1's "1 week completed" on the profile; no errors. This week has no event goal, so the event part was covered by the one-player test (N-A6) | ✅ 2026-12-13 |

### N-C. Still to test (⏳): your part

| # | Test | Result |
|---|---|---|
| N-C1 | Published game: Creator Hub → Analytics shows the economy events, the `Levels` funnel and the custom events after a day or two of play | ⏳ |
| N-C2 | Published game, on a course: calls lean to the course's skill (about half) without feeling forced | ⏳ |
| N-C3 | On your phone: the featured skill card on the Skills app's My Skills tab is readable, and after midnight UTC the next skill shows | ⏳ |
| N-C4 | Published game: weekly goal progress and the weeks completed are kept after leaving and rejoining, and on Monday (00:00 UTC) new goals start while the weeks and gifts stay | ⏳ |
| N-C5 | On your phone: the Weekly goals card in the Community app and the emblem on a profile are readable | ⏳ |
| N-C6 | Two accounts in the published game: the same weekly goals and featured skill, each with their own progress; an event counts for each player who finished it (guide 7.6) | ⏳ |
| N-C7 | **Accepted limitation (2026-12-13):** two players finishing the same community event in a week whose goals include "Take part in a community event": it counts once for each finisher and not for anyone who left. The Studio two-player test ran in a week with no event goal; the one-player test passed (N-A6). Check in Studio or the published game in a week with the event goal (Event1 is in rotation) | ⏳ |
| N-C8 | Preferred Work (approved 2026-12-13): in the Grind Line app, pick a skill; about half of calls lean to it when that work is free, other work still rings; during a course the course's skill comes first; "Any work" removes it; the choice is kept after rejoining the published game | ⏳ |

## Part O: Milestone 11, Westbridge readiness

Added 2026-12-13. Results in [MILESTONE_11_PLAN.md](MILESTONE_11_PLAN.md) section 8; the sorted list
of what blocks Westbridge is in [MILESTONE_11_CLOSEOUT.md](MILESTONE_11_CLOSEOUT.md).

### O-A. Claude in Studio (one player)

| # | What | Result |
|---|---|---|
| O-A1 | Performance baseline (11.1) | ✅ Recorded 2026-12-13, Studio, version 473 (figures, not a pass) |
| O-A2 | The game with streaming on at a 160-stud radius: trees sway as they arrive (52 at spawn, 78 after walking out and back), the bike counter prompt, a mowing job at 12 Oak Ln, no errors (11.2) | ✅ 2026-12-13, Studio |
| O-A3 | Server stability fixes (11.6): calls ring, a job starts, leaving ends cleanly, 265 Lune tests | ✅ 2026-12-13, Studio; the shutdown save itself is O8 |
| O-A4 | Calls by district (11.7): a level-1 player still gets starter calls; Lune tests for a second district | ✅ 2026-12-13, Studio and Lune |
| O-A5 | Server Authority trial (11.3–11.4): speed and teleport cheats undone; walking, bike, mowing, tool strokes, dog walk, phone, calls; NPCs and traffic after the route fix; no errors | ✅ 2026-12-13, Studio, one player |
| O-A6 | Server Authority with everything kept loaded (radius 3,000): 14,901 parts loaded, cheats still undone, no errors; the route fix also works with it off | ✅ 2026-12-13, Studio, version 484 |

### O-C. Still to test (⏳): your part

**Updated 2026-12-14 for version 509** (the stable Maplewood baseline, published). Your steps are
in [MILESTONE_11_FINAL_TESTING.md](MILESTONE_11_FINAL_TESTING.md) (two sessions), which replaces
guide session 8. "Blocks" is either **Westbridge** (a genuine blocker for building it; see
MILESTONE_11_CLOSEOUT.md section 5) or **Launch** (needed before the public launch).

| # | What | Expected | Status | Blocks |
|---|---|---|---|---|
| O1 | Publish the Server Authority build to the private experience | Published | ✅ Version 513 is the published version (2026-12-14): the version 509 build, restored as 512 after the Rojo incident and published again; checked against 509 and the committed code | — |
| O2 | Phone: loading time, FPS and memory on the route (final guide, Session 1 steps 1–2) | Steady, ideally 30 FPS or better | ⏳ | Westbridge |
| O3 | Phone: walking, running, jumping, stopping, the bike: immediate and smooth (Session 1 step 3) | No rubber-banding or stutter | ✅ **Passed: resolution approved 2026-12-15** after live run 8 (version 525). Two-player smoothness is still open in O6/O15. Earlier: **Fixed in version 525 (2026-12-15), one clean live run so far.** Cause: connection slow-downs that Server Authority turned into pull-backs (not the streaming minimum). Server Authority off (your approval). Live run 8, 12 min on mobile data with the Park and the bike: 0 pull-backs, 0 taps. The bike faces forward and Ride brings it to you. Passes once ordinary play stays clean. [BUG_2026-12-14_MOVEMENT_PULLBACK.md](BUG_2026-12-14_MOVEMENT_PULLBACK.md) |
| O4 | Phone: the full-screen phone hides the thumbstick and jump button and nothing moves; both come back (Session 1 step 4; also row 5.9) | As described | ⏳ | Westbridge |
| O5 | Jobs with tools, a dog walk, walkers, residents and traffic (Session 1 step 5) | As before | ⏳ | Westbridge |
| O6 | Two players see each other walking, riding and working smoothly (Session 2 steps 1–3) | Smooth on both screens | ⏳ | Westbridge |
| O7 | Streaming comparison: target radius 3,000 against 1,024 on the same phone route (final guide, section C) | Compared | ⏸ Deferred until Westbridge's greybox exists: today almost everything is within about 1,100 studs, so the builds would measure about the same (closeout section 5) | — |
| O8 | A server shutdown mid-route pays the packages delivered, once, with no "save opened on another server" message (Session 1 step 7) | As described | ⏳ | Launch |
| O9 | Preferred Work and the rest of the save kept after rejoining (Session 1 step 8; also N-C8) | Same skill | ⏳ | Launch |

### O-D. Mobile playtest fixes (2026-12-13, docs/gameplay/PLAYTEST_2026-12-13_REVIEW.md)

| # | What | Expected | Status |
|---|---|---|---|
| O10 | Ride a bike to a mowing job and a dog walk | Riding on the way; off the bike at the lawn or the dog | ✅ Studio · ⏳ phone |
| O11 | Furniture on a fresh server | Your own pieces in a second or two | ✅ Studio · ⏳ phone |
| O12 | Miss Reed's apartment job | "2B · upstairs, back stairs"; trail to 2B's door | ✅ Studio · ⏳ phone |
| O13 | Try on and buy the Leather Jacket (and other Threads tops) over your own avatar | The whole top shows, arms included; your own clothes come back after | ✅ Studio · ⏳ phone |
| O14 | New in Maplewood card, turning the phone | Text clear of the Open buttons; the card fits after turning | ✅ Studio · ⏳ phone |
| O15 | Riding the bike: you and a second player watching | Seated on the saddle, hands on the grips, feet on the pedals; right foot down when stopped | ✅ Studio (one player) · ⏳ two players |
| O16 | A basket or rack fitted to the (now smaller) bike | Sits right on the bike | ✅ Studio (2026-12-14: at rider fit 0.72 the basket and rack sit at their full-size spots × 0.72, welded to the frame; 0.000 studs of movement over 35 frames of riding; pictures in captures/m11_closeout) · ⏳ phone |
| O17 | Trees between the shops; shop lights and Floor Sweeping dust | No leaves inside the shops; shops lit; dust easy to see | ✅ Studio (trees, lights) · ⏳ phone (dust) |
| O18 | (2026-12-14, your call) A single Grocery, Threads or Hardware delivery on the bike | Ride to the counter and on to the door. With a basket the bag rides in it (Put away refused: "Deliver your packages first"); without one it stays in hand. Not handed over from the bike: get off at the door. Pay and tip unchanged | ✅ Studio (grocery: refused while riding at the door, delivered after getting off, $54 with the tip) · ⏳ phone |
| O19 | (2026-12-14, closeout) Furniture on a new server | Your own furniture is there when you arrive, not 15–30 s later; nobody sees pieces they don't own | ✅ Studio (ready 0.2 s after a new server starts, was 26.4 s; a given lamp was the only piece sent and shown) · ⏳ joining a server already running (two devices) · ⏳ phone |
| O20 | (2026-12-14, closeout) Yellow trail from inside the apartment, a shop and outside | The trail appears each time; no leftovers on your character after many jobs | ✅ Studio (5 jobs in a row: apartment ×3, grocery, outside; one guide attachment at a time, removed each time) · ⏳ phone |
| O21 | (2026-12-14, closeout) Rojo no longer manages `Workspace.Map`; the restored version 509 map and the committed code match Studio | Trees as in 509; every script identical to the files on disk | ✅ Studio (152 tree models, 482 MeshParts, 0 SpecialMesh, 23 in storage; all 171 scripts identical; a unit test keeps the map out of the Rojo project) |

## Part P: performance pass (2026-12-14, before Milestone 12)

Details: `docs/gameplay/PERFORMANCE_RESULTS_2026-12-14.md`.

| # | Check | Expected | Result |
|---|---|---|---|
| P1 | Trees up close (tree line and town trees) | Look exactly as before; shadows on | ✅ Studio (same outlines to 0.002 studs; same screenshots) · ⏳ phone |
| P2 | Heavy views: Maplewood, park, dog walk, from the air | Higher FPS than before on the same phone | ⏳ phone (Studio: up to 26% fewer visible and 48% fewer shadow triangles in the far views) |
| P3 | Riding the bike all around town | No buildings or trees popping in; city skyline always there | ✅ Studio (worst case forced: nothing in town unloaded along 1,500 studs) · ⏳ phone |
| P4 | Trail, job pin and deliveries while riding far | Trail redrawn as you go; pin stays | ✅ Studio (worst case) · ⏳ phone |
| P5 | Another player's dog seen from far away, then up close | Dog walks with them again when they come back into view | ⏳ two devices |
| P6 | Cash or stars change while the phone is lowered | The open app shows the new number when you raise the phone | ✅ Studio (2026-12-14: Bank open at $1,234, phone lowered, cash set to $5,678, phone raised: $5,678 shown, the old amount nowhere) · ⏳ phone |
| P7 | Memory over a long session on a low-memory phone | Can now fall when the phone runs short | ⏳ phone |
| P8 | (your call, 15%) The north tree line from the street, the park and the air | Still a full, natural wooded row; no gaps | ✅ Studio (23 hidden back-row trees moved to storage; same five cameras) · ⏳ phone |

## Part Q: Milestone 12, Westbridge

Added 2026-12-17. Each Commerce Park building's own checks (concept, build, corrections, approval,
performance, checkpoint) are in the building completion checklist in
[MILESTONE_12_3_PLAN.md](../world/MILESTONE_12_3_PLAN.md) (section 8); its performance figures are
in [WESTBRIDGE_PERFORMANCE_GUIDE.md](../world/WESTBRIDGE_PERFORMANCE_GUIDE.md). This part keeps the
tests only a physical phone can do, the rules the future commercial delivery gameplay must
follow, and the commercial driving tests (Q-E).

### Q-A. Claude in Studio (one player)

| # | What | Result |
|---|---|---|
| Q-A1 | Lettering draw distances (approved 2026-12-16): every sign's lettering stops at about 2 pixels tall; business names, the monument, the dock and truck-route boards and STOP keep no limit | ✅ 2026-12-17, Studio, version 42: 309 panels set (52 no limit, 140 outside, 117 inside); 2,767 → 2,627 draw calls across the 14 fixed views, frame preparation and memory unchanged; from 348 random camera spots, every sign stopped by size and still in plain sight was under 2 pixels |
| Q-A2 | Westbridge corrections (version 49): a real character walked from Maplewood into Westbridge on both sidewalks, both road lanes and the bike lane, and round the road end; through Junction to every counter station, the staff side, the stair, every upstairs room, both dispatch desks, the induction stations, the four docks, the four courier bays, the reject bin, the drivers' check-in, receiving's desk and both rear exits; terrain checked in play | ✅ 2026-12-17, Studio: every route reached, no step or seam at the town line; in play no terrain anywhere in Westbridge; found and fixed on the way: Junction's office kick strips across both doorways, the trench and a small dark block of ground at the town line |

### Q-B. Your phone playtests (results)

| # | What | Result | Status |
|---|---|---|---|
| Q-B1 | 2026-12-17, phone, on the bicycle round Westbridge: Town Hall, the Copper Spoon, Brightwater, WB Produce, Star Laundry (Developer Console readings) | Memory 1,169–1,211 MB, falling during the session; CPU 15.4–17.3 ms and GPU 13.2–15.5 ms a frame, about 58–60 FPS; ping 33–34 ms, little network traffic. Per-building figures in WESTBRIDGE_PERFORMANCE_GUIDE.md ("Phone playtest, 2026-12-17") | ✅ Smooth |
| Q-B2 | **Bug: the bicycle sometimes turns hard left on its own.** Same ride: holding the mobile joystick straight forward, the bicycle now and then turned sharply left without any left input. Intermittent; seen in Westbridge | **How the bike steers:** the game has no steering of its own. The joystick's direction is turned by the camera's direction (Roblox's camera-relative movement) and the rider faces it at once, so the bike turns whenever the camera turns. On a phone Roblox's camera is "Follow" by default, which turns by itself (on a computer it's "Classic", which doesn't). **Tested in Studio (2026-12-17):** with the joystick held straight, a 70° camera swing turned the bike 49–61° within half a second. **Ruled out:** the game moving the camera (it never does; the shop's preview has its own), the heading maths, server corrections (Server Authority is off), hidden walls (the grey site blocks are visible). **Not yet known:** what swings the camera on your phone: the Follow camera itself, a finger resting on the camera side of the screen, the joystick re-centring, or a knock from a lamp post or other street furniture. **Temporary diagnostic** (BikeTurnDiagnostic, Grind Line Test and Studio only, while riding): when the bike turns more than 40° in 0.6 s with the joystick straight, a "Bike turn recorded" notice appears and the Developer Console (Log, Client) shows `[BikeTurn]` lines saying what moved first, the joystick, the fingers, what the rider touched and the frame times. Nothing about the bike's handling, speed, look or controls has changed | 🔍 Diagnostic ready: publish to Grind Line Test, ride until it happens, send the [BikeTurn] lines |
| Q-B3 | 2026-12-17: **Running Club reminders didn't arrive** with the reminder switch on | **Cause:** the server tried each player once an hour, at the moment the :55 reminder window opened. Anyone on a job, with a call ringing or still loading then, or joining after :55, missed it for that hour; and on a phone the open phone covered the banner. The switch itself saved correctly, and each player was handled separately. **Fixed:** every player is checked each second until the run starts and reminded once, as soon as they're free; on an open phone it shows as a phone notice and the banner waits until the phone goes down. **Studio:** reminded 1.1 s after a ringing call ended (none during the call); a player who became eligible during the window was reminded at once. Lune: 279 passed. The schedule, rewards and fitness are unchanged | ✅ Fixed (recheck on your phone: on a job at :55, the reminder comes when it ends) |

### Q-C. Still to test (⏳): your part, on a physical phone

The Device Simulator and Studio never stand in for these.

| # | What | Expected | Status |
|---|---|---|---|
| Q1 | Each finished Commerce Park building on the phone, in the published Grind Line Test: WB Produce, Keystone Foods, Brightwater Linen, Star Laundry, The Copper Spoon, Sawyer Lumber & Building Supply, Lakeside Event Rentals (and up its stair to the planning studio), Junction Freight & Parcel (added 2026-12-17, built in version 48: the parcel counter, the sort floor and racks, up its stair to the control room, and from the truck court down into the well and up the drivers' steps to the check-in room; the courier lane on foot and by bicycle). Walk round the outside, through the front and the warehouse; Developer Console (`/console` in chat), Memory tab | Steady frame rate, no stutter coming into each building, memory noted against the Maplewood route (O2) | ⏳ |
| Q2 | Westbridge on the phone: streaming setting A, the route from Maplewood into Westbridge and round Commerce Park (WESTBRIDGE_STREAMING_TEST.md; re-measured at each major construction checkpoint) | Loads as you go, no buildings popping in close by, frame rate and memory noted | ⏳ |
| Q3 | Sign lettering on the phone (version 42's draw distances): walk and ride along Commerce Way and the Service Road, and look across Commerce Park from the Westbridge Loop | Small lettering fades in and out unnoticed: no visible pop or flicker. Business names, the monument, street, parking and truck-route signs are there whenever they're readable | ⏳ |
| Q-W1 | **The town line (version 49):** walk and ride from Maplewood into Westbridge on both sidewalks, in both road lanes and in the bike lanes, both ways | One continuous street: no step, gap or bump; nothing to catch on; the lamp by the east sidewalk is clear of the walking line; the lawn beside the walk runs level to the line with no dark trench or block | ⏳ |
| Q-W2 | **Street-name signs (version 49):** Westbridge Blvd at Gateway Dr and Commerce Way (both sides), Service Rd at Gateway Dr and Commerce Way, Westbridge Loop at Commerce Way, and the road end | Readable as you approach each corner, on foot and by bicycle; nothing in the sidewalk, bike lane or a driver's view of the corner | ⏳ |
| Q-W3 | **The road end at Gateway Drive's west end (version 49)** | Looks finished: the sidewalk round the end, the sign and the planted trees; no bare road edge | ⏳ |
| Q-W4 | **Loading docks in play (version 49):** WB Produce, Keystone, Brightwater, Star Laundry, Sawyer, Lakeside and Junction | Concrete in front of every dock and in every truck well; no lawn | ⏳ |
| Q-W5 | **The floating labels (version 49)** | No Maple Creek, Maple Creek Trail, Commerce Park or Commerce Park Service Road labels; the labels over the unfinished districts still show | ⏳ |
| Q-H1 | **The three home prototypes, before any copies** (townhome 1, small home 1, apartment block A): the phone baseline, then each prototype at the same spots ([HOME_PROTOTYPES_MEASURING.md](HOME_PROTOTYPES_MEASURING.md)) | Memory and frame time read at H1 to H6, F1 and F2, with draw calls from Studio. 30 FPS or better, and no clear drop from the baseline. You decide on copying from these | ⏳ Not built yet |
| Q-W6 | **Across the lawns and the bike lanes (version 51):** walk from Maplewood's back lawns north into Westbridge's greenbelt at a few places; ride a bicycle from Maple Ave into the boulevard's east bike lane and back out of the west one | No invisible wall on the lawns; Maplewood's side walls and the world's edges still hold. The dashed green lane leads out along the curb into the solid lane, with a bicycle and arrow in each lane; the trees by the entrance sway gently in place | ⏳ |

### Q-D. Rules for the commercial delivery gameplay (respect these when it's built)

Found in the clearance checks (MILESTONE_12_3_PLAN.md, "Sawyer built", clearance). Delivery
routes, pickups and dock assignments must follow them; each is tested when the gameplay exists.

| # | Rule | Why | Status |
|---|---|---|---|
| Q-D1 | **Sawyer: the 40-long pickup and trailer comes in northbound only.** It enters the timber shed lane from Westbridge Loop northbound (a right turn in), runs through the lane and leaves by the Service Road. It is never routed in southbound | Southbound, the left turn in isn't clear for a rig that long. Northbound it clears with less than 0.25 to spare; through the lane 0.25; out, less than 0.25 | ⏳ Not built (a routing rule for when trailer pickups exist) |
| Q-D2 | **Sawyer: the largest box trucks (30 and 35 long) use dock 2 only.** Sawyer's 18.5-long truck and 24-long box trucks may use either dock. Every truck comes north on the Service Road, backs on from the road's southbound half and leaves south; none backs on in one sweep from the northbound half or U-turns round the island | Backing onto dock 1, the 30- and 35-long trucks don't clear; onto dock 2 they clear with less than 0.25 to spare | ⏳ Not built (a dock assignment rule for when deliveries to Sawyer exist) |
| Q-D3 | **Cyclists at the Service Road's docks (your requirement, 2026-12-17).** A 28-ft pup parked at a Service Road dock (except Brightwater's) stands about 2 into the bike lane on its side, and a pup backing in crosses it. The delivery gameplay keeps cyclists safe as well as traffic: a pup is booked to these docks only while loading; cyclists are warned and see a clear way round it; it never backs in with a cyclist or player in its path; NPC cyclists, if added, go round it | TRANSPORT_ACADEMY_PLAN.md section 4: parked, a pup reaches 42.1 from the dock face against a 40-deep apron | ⏳ when the gameplay is designed |
| Q-D4 | **Junction: which side each truck backs in from (added 2026-12-17, version 48).** With trucks at the other three docks: the box truck backs onto docks 1–2 from the driver's side and onto docks 3–4 from the mirror side; the day cab and pup backs onto docks 1–2 from the driver's side, dock 3 from either, dock 4 from the mirror side only. Trucks enter from the Service Road's north arm, never from Commerce Way or the courier lane | `tools/westbridge-plan/junction-checks.luau` with the real vehicles: every dock reachable with its neighbours occupied, but not from both sides | ⏳ Not built (a dock assignment rule) |
| Q-D5 | **Junction and Sawyer share the court's west strip, one truck at a time.** A Junction truck setting up to back in swings out to x −384, over the strip Sawyer's trucks swing over (x −388 to −360) when backing into Sawyer's well. Docked trucks never reach it (the pup reaches x −333). The gameplay lets one truck manoeuvre there at a time; the other waits on the arm or in its dock | The same checks: setting up takes a few seconds; parked, neither business blocks the other | ⏳ Not built |
| Q-D6 | **Junction: the courier lane stays clear, and forklifts give way at the crossing.** Vans, cars and cargo bikes only in the courier lane (one way north, out by the rear lane); no truck stands at COURIER LANE · KEEP CLEAR across the court's north end. Inside, forklifts stop at the crossing's lines (the dock office and dock 2 to the induction line), the only place a forklift path meets a walkway | The forklift checks: 23 of 23 movements at least 0.5 clear and never where people work | ⏳ Not built |

### Q-E. Commercial driving (when the academy's trucks can be driven)

Added 2026-12-17 (your decision). The academy's geometry was checked with a truck turning simulator
(TRANSPORT_ACADEMY_PLAN.md sections 2 to 5); these need real driving. No more geometric changes
unless one of them, or construction, shows a problem.

| # | What | Expected | Status |
|---|---|---|---|
| Q4 | **Gate 2's right turn out, stop line:** the simulator's check of the Loop's northbound stop line at Commerce Way, with a pup turning right out of gate 2 and getting back into its lane, never finished (nor for the 33-ft trailer). A box truck already needs 36 there, so paint can't help; trucks turn out only when the mouth is clear | Drive it: the pup turns out and straightens without touching a car waiting at the stop line when the mouth is clear | ⏳ |
| Q5 | **Real vehicle handling:** the van, box truck and day cab with 28-ft pup driven through gate 2, the inspection bay, both docks (sight side and blind side), the straight-line and offset backing lanes, the fleet shed, and the round on Commerce Park's streets (corners A, B, C and G, site 10's corner, the Service Road's docks, Sawyer's well) | Each move works as the simulator says, with the clearances in TRANSPORT_ACADEMY_PLAN.md; nothing climbs a kerb or catches a lamp, sign or fence | ⏳ |
| Q6 | **Several players manoeuvring together:** two or more players driving the academy's trucks at once, with the sharing rules (TRANSPORT_ACADEMY_PLAN.md section 5): stations booked one player each, the court, gate 2 and the shed's aisle taking turns, the two holding points | No one blocks another; whoever waits at a holding point is clear of the other's path; nothing jams | ⏳ |
| Q7 | **Driving on a phone:** the same moves as Q5 with touch controls, on a typical phone in the published Grind Line Test; corners A and B were kept at 15 for this | Steering and backing are controllable on touch; the corners feel roomy; frame rate steady in the yard and on the streets | ⏳ |

### Q-F. Warehouse work (when forklift and pallet jack work is built)

Added 2026-12-18, when the warehouse corrections closed (your decision: the warehouses are revisited
in gameplay testing, not refined before the job mechanics). Measured in Grind Line Test
([WAREHOUSE_CORRECTIONS.md](../world/WAREHOUSE_CORRECTIONS.md), the checks after the changes). Each
is tried with real driving. Nothing changes before then unless it gets in the way of play.

| # | What | Measured | Status |
|---|---|---|---|
| Q-F1 | **Keystone's cold store:** the freezer's and cooler's rack places | Aisles 10.3 and 9.5 (a dividing wall splits the room): a forklift's quarter turn into a place doesn't fit (−0.50). Try a forklift there; if it can't work them, pallet jack picking or fewer places | ⏳ |
| Q-F2 | **Sawyer's rack 1:** the south place on each level, and the walkway beside the aisle | The south places can't be turned into (−0.49; the run ends at the wall). The turns into the other nine sweep 0.8 over the walkway east of the aisle | ⏳ |
| Q-F3 | **Sawyer's drywall floor stack** by the yard door | Reachable but tight: 0.20 under the stack, 0.30 out through the yard door loaded (about 0.4 a side in the door). The alternative is drywall in rack 1, pushing out four bag pallets | ⏳ |
| Q-F4 | **Sawyer's rack 1, the top level** | 6.2 from the top beam to the roof deck (8.5 asked; the roof is the building's own). The high bays hang over the aisle, not the rack | ⏳ |
| Q-F5 | **Star Laundry's pallet jack and forklift** | Routes from the stretch wrapper to both staged places keep 0.30–0.90 with the forklift in its bay between docks 2 and 3. The forklift reaches either door only when that lane has nothing staged. The wrapper's turntable is 0.6 high (a hand jack lifts about 0.5), and at the jack's parked spot the handle is 0.3 from the barrier wall | ⏳ |
| Q-F6 | **Every rebuilt warehouse on a phone** (Produce, Keystone, Star Laundry, Sawyer, Lakeside, Brightwater) | Turning into rack places, the walkways and the moved hand-wash door, with touch controls | ⏳ |

### Q-G. QA backlog: town-wide corrections (not blocking the district work)

Added 2026-12-18 at your direction: recorded here, fixed later as one pass across the town, and
not allowed to delay Motor Row.

| # | What | Measured | Status |
|---|---|---|---|
| Q-G1 | **Curb ramps, town-wide:** make the town's usual curb ramp gentler, so every crossing meets the accessible-route limit new sites are held to | The usual ramp (0.6 up over 4) rises 0.12 between half-stud spots; new accessible routes are held to 0.08 (Commercial Motors' and Collision & Recovery's ramps meet it). Found at the Commerce Way crossing (MOTOR_ROW_PLAN.md, the corner). The fix: longer ramps (about 0.6 over 6) wherever the walks allow, checked with the wheelchair route check at each crossing | ⏳ |

### Q-I. Harvest Foods: one name everywhere (your direction, 2026-12-19 late)

After Gameplay's integration, the name is Harvest Foods on the signs, Maps, Contacts, Messages, job
cards and the gameplay config, with no "Keystone" visible to players anywhere. Keystone Foods was
the old name, changed on 2026-12-19.

**QA's baseline, from the code only (2026-12-19).** The place itself (its signs) needs a Studio
turn.

| Where | Still says Keystone Foods to players | Status |
|---|---|---|
| main | Mrs. Becker's contact (address, place, her two call lines); Mr. Ortiz's message and its directions button; Messages' place name; both job cards' pickup ("Keystone Foods' counter") | ❌ until the integration lands |
| Gameplay's branch gameplay/reconcile (9354d5a) | Nothing. Only internal names are left: the place id `KeystoneFoods` (Messages, the directions target, Windows' model path) and code comments | ✅ in the code; checked again on main after the merge |

**The checks, once the integration is on main and in Studio:**

| # | Where | Check | Expected | Status |
|---|---|---|---|---|
| HF1 | Code | `git grep -niE "keystone" -- src` | Only internal ids and comments. No string a player can see | ⏳ |
| HF2 | Studio (whoever has the turn) | Search the place for "keystone" in any text a player can see: Text on labels, buttons and signs (SurfaceGui, BillboardGui), prompts' ObjectText and ActionText, and any model whose name is shown | None. The building's internal model name `KeystoneFoods` is fine while nothing shows it | ⏳ |
| HF3 | Studio, then phone | The building's sign and brand mark | "Harvest Foods" with the wheat ear you chose (emblem A), and no gold keystone | ⏳ |
| HF4 | Studio at Level 11 (DEV panel), then your phone once Level 11 is published | Contacts: Mrs. Becker. Messages: Mr. Ortiz's introduction and its directions button. Her calls. Both job cards. Maps, if it lists the business | "Harvest Foods" every time; the button says "Directions to Harvest Foods" | ⏳ |
| HF5 | Config | `Config/NPCs`, `Messages`, `MessageTexts`, `Jobs`, `Windows`, `Groceries` | Every player-facing name reads Harvest Foods | ⏳ |

## Part R: F07.3 clothing repairs (2026-12-18)

**❌ Failed on your phone in version 86 (2026-12-19; roadmap, top priority).** Tops and pants said
"Not for your avatar". Shoes, sunglasses, the Canvas Backpack and the Watch showed as worn in the
Wardrobe but weren't on your character. Fashion leads the fix, and Gameplay supports. Fashion found
the cause: Roblox now refuses attribute strings over 50 characters (the log checks L1 and L2 at the
top). R1 to R9, R11 and R12 are retested on the Grind Line Test build with the fix. **The fix
(87ef918, checked in Studio: R-C below) is in version 87, which you published to Grind Line Test on
2026-12-19. Retest now:** section 8 of [MOBILE_PLAYTEST_V86.md](MOBILE_PLAYTEST_V86.md), which now
covers version 87.

**Ready to test (2026-12-19):** Julie published Grind Line Test version 86, which has everything below.
- The clothing repairs (saved in version 76).
- The scalable loading (version 78): everything loads at join while the catalog fits 60 pieces of
  content. Past that, the player's own outfit loads first, and owned pieces follow in the background.
- **The ten optimized 3D meshes (version 80).** Every 3D piece now uses its optimized mesh, with the
  same texture. The original mesh ids are kept in `Config/Props` for rollback.

**After Part R passes:** the one-day layered blazer trial. The six pilot items in the 22-item scope
depend on how the trial goes.

### R-A. Claude in Studio (one player)

| Check | Result |
|---|---|
| The Threads pictures and 3D models load at join (two sessions) | ✅ Pictures 3.9–4.4 s, models 4.4–4.9 s, 0 failed. The first outfit waited 3.8–4.4 s for them |
| Leather Jacket over your own layered red tank top, never shown before that session | ✅ The whole jacket showed in the first frame, with no see-through torso. Restore brought the tank top back |
| Eight Wear/Remove calls fired at once | ✅ All answered in 1.6 s, ending in one complete outfit |
| A piece the screen reports as failed | ✅ Wear refused ("That piece hasn't loaded on your screen"), own clothes kept. After respawn it stayed off; once the screen reported it loaded, the server put it on |
| Modern bodies (Harper, Riley, Andi) | ✅ Classic top and pants left off; own layered clothes kept; cap and runners on. Classic and blocky bodies wore all four |
| Cap and beanie fit | ✅ Sit above the eyes on classic, blocky and modern heads (before: over the eyes, and modern head crowns poked through) |
| Hair under hats | ✅ Hide (default) hides it. Keep shows it, with a warning when it covers the hat. Hat off: the hair is back exactly, nothing left marked |
| Seated with vest, backpack, cap, glasses, watch and runners | ✅ Seated normally. Every piece is massless, with no collision, touch or queries |
| Shadows off on small pieces (20 dressed bodies) | ✅ Sunglasses and watch (40 pieces): 1–6 ms either way, within the swing between runs, so shadows stay on. All 140 pieces: off was faster in both runs, but the readings swung 46 ms; a phone measurement would settle it |
| The ten 3D meshes reduced to budget | ✅ 69,440 → 23,118 triangles. Comparisons are in `captures/f07_3/meshes` |
| The ten optimized meshes uploaded and in the game (version 80) | ✅ All passed moderation. Each is within 0.5% of the original's size and faces the same way, with the same texture. In Play, on three bodies: caps and beanie facing forward, glasses, vest and watch in place, backpack flap out, shoes pointing forward. Captures are in `captures/f07_3/perf` |
| The 140-piece benchmark, before and after the swap (one session) | ✅ Scene triangles 1,061,678 → 423,602. Shadow triangles about 70% fewer. Draw calls 189 both. Frame time 52.8 → 39.6 ms, FPS 19.0 → 25.4 (Studio) |
| Background loading after join | ✅ It waits while the game's own download queue is busy, and loads four pieces at a time (tested by its code checks; the catalog fits the join budget today, so it doesn't run yet) |
| Lune | ✅ 294 passed |
| Not reproduced | The F07.2 see-through could not be forced on demand this session: an unloaded picture swapped in by hand kept the old shirt showing until it arrived |

### R-C. The v86 failure: cause, fix and Claude's checks in Studio (2026-12-19)

**Cause (one, shared by every symptom).** The server wrote your outfit onto your character as a
list ("ThreadsHoodie,ThreadsDenimJeans,…"). With three or more pieces it went over Roblox's new
50-character limit, the write failed, and putting the outfit on stopped before any piece went on.
The outfit was still saved, so the Wardrobe said "Wearing", and the same failure came back after
every rejoin and reset. Your avatar's body wasn't the cause: tops and pants fit it (it has no PBR
skin), and "Not for your avatar" came from the same failed step.

**Fix.** The outfit is written in a short code: 2 characters a piece, 16 for a whole outfit, about
3% of the limit even with a 1,000-piece catalog. A piece counts as worn only once it's held to the
body. The server reports which pieces are actually on, and the Wardrobe and Shopping say
"✓ Wearing" only for those. A saved piece that isn't on says so, with **Put on again**. A classic
top or pants saved from another avatar but blocked on a modern body says "Saved, can't show here",
with **Take off** only. Scripts: `ClothingPlan`, `Dresser`, `WardrobeService`, `ShopApps`,
`ClothingLoader` (`ClassicFit` gets a comment only). Not yet saved: listed for Executive Development's
next save.

**Tried and dropped: classic tops and pants on modern bodies.** Setting the PBR skin aside while a
classic piece is worn makes the picture draw, but scrambled: on Base Body Harper the T-shirt was a
band across the chest and the jeans were patches; on the Marketplace's Anime Girl the jeans
stopped at the knee. Those bodies' surfaces aren't laid out for the classic clothing template, so
the honest "Can't show on your avatar" (before anyone pays) stays. Tops and pants for those bodies
would have to be 3D (layered) pieces: your decision, the blazer trial's technology.

| Check (Studio, the real player character each time) | Result |
|---|---|
| Studio's signed-in account (not your phone avatar; corrected 2026-12-19 with Fashion), all 8 slots (cap, sunglasses, hoodie, vest, jeans, runners, backpack, watch) | ✅ All on and visible, front and back. Its layered skate shoes set aside under the runners and back after; dreads under the cap; its chain kept. Captures `partR_julie_full_outfit_front/back` (despite the name, they show Studio's account). Your phone avatar is A0 in R-D |
| The same, reset | ✅ Back on in 5.6–7.2 s, all 8. Every 3D piece held to the body, fully visible on your screen |
| Wardrobe and Shopping | ✅ "✓ Wearing" for all 8. With the backpack taken off the body behind the game's back: "⚠ 1 saved piece isn't showing", the backpack row says so, **Put on again** put it back |
| Blocky body (all-zero R15) | ✅ All 8, classic hoodie and jeans drawn properly |
| Rthro (Dennis bundle, full Rthro scale) | ✅ All on, classic pieces drawn properly. The bundle's own pants took the jeans picture and get theirs back on undress |
| Slim proportions (full slender, narrow width) | ✅ All on |
| Modern PBR bodies: Parker, Harper (with layered hoodie and sweats), Anime Girl | ✅ The 3D pieces all on. The saved hoodie and jeans left off and named by the server; the Wardrobe: "Classic tops and pants can't show on this avatar's body; your own clothes stay on", and those two rows offer only Take off. Shopping: "Saved, can't show here" |
| Rejoin | ⚠️ **Not testable in this Studio:** its data store access is off, so every playtest starts with fresh data. Joining goes through the same dressing step as the reset above. R7 checks it in the published game |
| Two players | ⚠️ Not run (Studio's two-player test needs you to press Start). R7 covers it |
| Lune | ✅ 296 passed, including a Part R test that every outfit code fits the limit |

### R-B. Still to test (⏳): your part

| # | Where | Do | Expect | Status |
|---|---|---|---|---|
| R1 | Phone | Buy a Threads top | The purchase card offers **Wear it now**. Tapping it puts the top on; Done leaves your clothes as they are | ⏳ |
| R2 | Phone | Wear a top over your own avatar's clothes, then My own avatar | The whole top shows at once, with no see-through torso. Your own clothes come back | ⏳ |
| R3 | Phone | Tap Wear on several pieces quickly | "One moment: still changing your outfit", then one complete outfit | ⏳ |
| R4 | Phone, a realistic (modern) avatar | Open a classic top or pants | "Can't show on your avatar": no try-on, buy or wear. Owned ones stay in the Wardrobe as "Can't show here". 3D pieces still work | ⏳ |
| R5 | Phone | Cap, Professional Cap and beanie; Hide my hair / Keep my hair; take the hat off | Brim above the eyes. Both hair choices work. Your hair comes back exactly | ⏳ |
| R6 | Phone on mobile data | Join and wear something straight away | "Loading…", then it goes on, or "still loading, try again". Never half-dressed | ⏳ |
| R7 | Published Grind Line Test, two players | Change outfits and the hair choice; rejoin | Each sees the other's change cleanly. Outfit and hair choice are kept after rejoining | ⏳ |
| R8 | Published | Reset your character | The outfit comes back | ⏳ |
| R9 | Phone | Ride the bike and drive the pickup wearing backpack and vest; do a job with tools | Nothing in the way, nothing pokes through the seat | ⏳ |
| R10 | Your decision | Look at `captures/f07_3/meshes/all_ten_compare.png` | Approve the optimized meshes for upload, or not | ✅ Approved 2026-12-18 (F07.3 review), in the game since version 80 |
| R11 | Phone | Wear each 3D piece: the three caps, sunglasses, vest, backpack, watch and the three runners | They look as before: badges at the front, the backpack flap facing out, the shoes pointing forward. Only the watch, beanie and Elite Runners are slightly softer up close | ⏳ |
| R12 | Phone, once the Part R fix is published | Wear a whole outfit: a cap, sunglasses, a top, the vest, jeans, runners, the backpack and the watch. Then open the Wardrobe | Every piece is on your character and the Wardrobe says "✓ Wearing" for each. In the Developer Console: no "exceeds 50 character limit" (L1) | ⏳ |

A two-player Studio run (Part B, where you press Start) can come before R7 if you want it.

### R-D. The avatar compatibility matrix (your direction, 2026-12-19 late; Fashion leads)

**Why.** Your real avatar differs from the character in Studio's tests. Studio plays as its own
signed-in account, a blocky ROBLOX Boy body in classic shirt and pants with layered hair and
layered shoes, and no layered top or pants. Your phone avatar is very different (A0). That may be
why clothing passed in Studio but failed on your phone. So every avatar type below is tested as a
real player would join with it.

**Your rule.** Players never have to give up their own Roblox look to use the Wardrobe. For every
avatar:
- nothing of their own is removed for good;
- the 3D pieces fit, **visible from outside**;
- anything that can't fit their body is said before they pay;
- no avatar needs changing on Roblox first.

A row that breaks one of these is a defect, not an accepted limitation.

**"On" means visible from outside** (agreed with Fashion). A Threads piece that's attached but
hidden by the avatar's own clothes counts as **not on**, in K3, K4 and the Wardrobe's "✓ Wearing".
Today the Wardrobe checks attachment, not sight. Your direction (2026-12-19, late): "Verify actual
visible clothing and accessories, not just the Wearing indicator." So every K row and avatar row
passes on what can be seen from outside; "✓ Wearing" alone never passes one.

**How each avatar is put on in Studio** (the method Part R used):
- The server loads the character as that avatar with
  `player:LoadCharacterWithHumanoidDescription(description)`.
- That runs the respawn dressing, not the join dressing. Both use the same `Dresser.dress()`, but
  K1 at a real join is only proven on your phone.
- **A0 (your own)** comes from `Players:GetHumanoidDescriptionFromUserId` at play time. The account
  you play on your phone is used in the play only, and its id is never written down.
- Roblox may not apply the game's Avatar Settings to a loaded description exactly as at a real
  join. So A0 in Studio is close but not exact, and **your phone run is the authority**.

**Game Settings → Avatar** (checked by Fashion, 2026-12-19):
- **One set for the experience.** Studio playtests of this place and Grind Line Test use the same
  settings, so they can't explain a Studio-versus-phone difference.
- **What they could change:** they can only treat avatars differently from Roblox's defaults:
  - clamping slim or short scales (Body → Build: Custom Build);
  - removing clothing or accessories (Clothing or Accessories → Custom Limit);
  - replacing parts or clothing (Appearance, Custom Clothing, Custom Accessories).
- **Read-only check:** in a playtest, Studio's account matched its published avatar exactly (the
  same body parts, head and scales), and there's no StarterCharacter.
- **For you to look at once** (scripts can't read these), in File → Avatar Settings:
  - the Preset in the top bar ("Player Choice" means avatars aren't changed);
  - the ⋯ menu: R15 Only, or R15 and R6;
  - Body: Scale, Appearance, Build;
  - Clothing: Clothing Scale, Custom Clothing;
  - Accessories: Accessory Scale, Custom Accessories.
- Your avatar sits at the bottom of Roblox's default ranges (width 0.70, height 0.90), so a
  narrower Custom Build would change it.

**The avatars** (named by Fashion):

| # | Avatar | Which |
|---|---|---|
| A0 | Your own, exactly as on your phone | A slim Marketplace body (a "syaa cleo girl" bundle, custom skin tone) with a large dynamic head; height 0.90, width 0.70, depth 0.85. A layered full outfit filed as pants, with a crop top and sneakers built in. Over it, a layered cropped sweater and layered long hair; under it, classic shirt and pants |
| A1 | Standard R15 | Studio's account (the ROBLOX Boy package), and the all-zero blocky body |
| A2 | Realistic human-style (PBR skin) | Base Body Parker, Base Body Harper, and the Marketplace's Anime Girl |
| A3 | Realistic proportions without a PBR skin | Two Rthro bodies without a PBR skin. (Outfits 605 and 607, first named here as Rthro Dennis and Lindsey, load classic blocky bodies, so they're replaced: Fashion's choice) |
| A4 | Slender | Your body (A0's), and a standard body at width 0.70 and height 0.90 |
| A5 | Blockier | The widest and shortest scales; a blocky Marketplace body |
| A6 | Already wearing layered clothing | Each case on its own: **(i)** one layered item covering several slots, like your outfit; **(ii)** long layered sleeves over the wrist; **(iii)** layered shoes; **(iv)** layered hair under a hat |
| A7 | Unusually large dynamic heads | For the caps, the beanie and the sunglasses |

**The checks, for each avatar:**

| # | Do | Expected |
|---|---|---|
| K1 | Join, before wearing anything | Your own look is complete: nothing missing, nothing hidden |
| K2 | Open a classic top and classic pants | Either they show properly when worn, or "Can't show on your avatar" before you can try on, buy or wear. Your own clothes stay on |
| K3 | Wear each 3D piece: the three caps, the beanie, sunglasses, vest, backpack, watch, the three runners | Each is **visible from outside**, sized to this body, front and back. Brims sit above the eyes, and nothing pokes through. A piece hidden by the avatar's own clothes counts as not on |
| K4 | Wear a whole outfit, then open the Wardrobe | Every piece is visible from outside, and "✓ Wearing" shows only for those. A piece hidden by the avatar's own clothes counts as not on |
| K5 | My own avatar, then take each piece off | Your own look is back exactly: clothes, layered pieces, shoes, hair, accessories, face, skin and body |
| K6 | A cap with Hide my hair, then Keep my hair, then hat off | Both choices work, and your hair comes back exactly |
| K7 | Reset, then rejoin (rejoin on Grind Line Test only) | The outfit comes back after each |
| K8 | A second player looks at you (2 players) | They see the same outfit, with nothing missing |
| K9 | Walk, ride the bike and sit in the pickup, dressed | Nothing in the way, nothing pokes through the seat |

**A likely failure from Fashion's code reading (2026-12-19), now resolved in Studio.** Three pieces
didn't set aside the avatar's own 3D clothing that covers them: the vest, the watch, and the
runners (they set aside only pieces filed as shoes, not shoes built into an outfit). On your
avatar they would have sat under your own outfit, sweater and sneakers while the Wardrobe said
"✓ Wearing".
- **With Fashion's new code (7518f07, in Studio, not published):** on A0 the vest and watch show
  over your own layered outfit. But your black crop top shows through the vest's chest (question
  (d) below; `captures/f07_5/q4_julie_croptop_through_vest.jpg`).
- The runners are left off, and the phone says why before you pay: your outfit's built-in
  sneakers cover the feet.
- The Wardrobe now says "✓ Wearing" only for what shows.

**For your decisions once the matrix runs:**
1. **Classic tops and pants on PBR bodies** (A2, and A6 on A2). They can't show: that was found in
   Part R-C, and setting the skin aside scrambles them. Those players keep their own look, but
   can't wear a Threads top or pants. 3D (layered) tops and pants would give them some, using the
   blazer trial's technology. Your rule may call for that; your choice.
   - F07.5 has the options and costs: https://claude.ai/artifact/CxU1cy8Whwbjb5tYWoviZH. It's a
     private draft; Executive Development puts it to you once Part R passes.
2. **When a Threads piece needs to set aside one of your own items that covers more than its
   slot** (from A0 and A6 (i)). For example, the runners against an outfit with sneakers, pants
   and a top built in. Either the whole outfit is set aside while they're worn, or the runners say
   they can't show over that outfit.
   - **Fashion's new code does the second:** the runners are refused, with the reason, before you
     pay, and your own sneakers stay. It's in Executive Development's approval request as F0, for
     you to confirm. Executive Development notes it's the option your rule already requires:
     nothing of a player's own is removed without a wardrobe design you approve.
3. **Four fit questions from Fashion's Studio run** (2026-12-19 late). They're marked "your
   decision" below, not fails to fix now. Executive Development puts them to you in one approval
   request. By your rule each would be a defect unless you decide otherwise. Fashion's pictures
   are in `captures/f07_5/`.
   - **(a) Classic clothing on bodies with their own texture layout** (A2's Anime Girl). It has no
     PBR skin, so classic goes on, but it doesn't show properly: bare legs and odd patches on the
     arms. The Wardrobe still says "✓ Wearing" there, so by the agreed rule it counts as not on.
   - **(b) The runners on blocky bodies** (A1's all-zero body: only a thin strip shows; A5: mostly
     inside the lower legs).
   - **(c) The runners on tall feet** (A4, your body without your clothes): bulky, and the toes
     poke out at the front.
   - **(d) The vest's fit** (F4 in the request):
     - **over layered tops:** on your own avatar (A0), your black crop top shows through the
       vest's chest. On A2's Parker and Harper, the bundle's red layered tank top shows through,
       on Harper's chest and at Parker's neckline;
     - **its size on a wide chest:** on A5's blocky body it's a small bib.

**Results** (Fashion's Studio run, by sight in Play, on 7518f07, 2026-12-19 late; K1–K5 only).
- **Not run in Studio yet:** K6–K9 (hair choice, reset and rejoin, a second player, and driving)
  on the new bodies, and the phone screens' new words by sight.
- **Your phone run is the authority.**
- Write the failing K numbers in Notes.

| # | Studio K1–K9 | Phone K1–K9 | Notes |
|---|---|---|---|
| A0 | ✅ K1, K2, K5; K3 and K4: the vest is your decision (d), the rest show; K6–K9 ⏳ (close, not exact) | ⏳ (the authority) | The cap, glasses, vest, watch and backpack show over your own layered outfit, but your black crop top shows through the vest's chest (corrected by Fashion after its first report). The runners are refused with the reason before paying (decision 2). The classic hoodie and jeans are refused (PBR body). Nothing of yours is removed |
| A1 | ✅ K1–K5 on Studio's account, plus a slim and a wide, short version; all-zero body: your decision (b); K6–K9 ⏳ | ⏳ (a second account, if you have one) | All 8 pieces show. The account's own layered shoes and dreads are set aside under the runners and cap, and come back after. On the all-zero body all show except the runners, a thin strip |
| A2 | Parker and Harper: your decision (d); Anime Girl: your decision (a); K6–K9 ⏳ | ⏳ (a second account, if you have one) | Parker and Harper: the 3D pieces show, and classic is refused (PBR); the tank top shows through the vest. Anime Girl (Marketplace bundle 337240): see (a) |
| A3 | ⏳ (needs the right bodies) | – | Outfits 605 and 607 loaded classic blocky bodies, not Rthro, so they didn't test this row. Everything showed on them. Fashion reruns it with two real Rthro bodies without a PBR skin in its next Studio turn |
| A4 | Your body: your decision (c); the standard body at width 0.70 and height 0.90 ⏳; K6–K9 ⏳ | ⏳ (your own, in A0) | The runners show on your body, but bulky, with the toes poking out |
| A5 | Your decisions (b) and (d); K6–K9 ⏳ | – | A blocky Marketplace body (bundle 65611690738797): classic shows. The runners are mostly inside the lower legs, and the vest is a small bib. The widest, shortest scales are A1's wide, short version: all showed |
| A6 (i)–(iv) | ✅ K1–K5 for (i)–(iv); K6–K9 ⏳ | ⏳ ((i) and (iv) on your own, in A0) | (i): the runners are refused over an outfit with built-in sneakers, and its sneakers stay visible. (ii): the watch shows over long layered sleeves. (iii) and (iv): all 8 pieces show, and the layered shoes and hair come back after |
| A7 | ✅ K3 for the caps and sunglasses; the beanie not reported; K6–K9 ⏳ | ⏳ (your own, in A0) | The caps and glasses sit right on large heads |

**Agreed with Fashion:** ✅ 2026-12-19, with Fashion's changes (the method, the Studio account,
Avatar Settings, the named avatars, A6's four cases, A7, and "visible from outside").

## Part E: deferred

| Test | Why |
|---|---|
| ⏸ **StreamingEnabled in a copy of the place** (Milestone 4 test 4) | Skipped by your decision (2026-12-11). The game runs well on your phone with streaming off. Revisit if phones lag, or when Maplewood grows. |
| ⏸ **Robux purchases** | Not built yet: no Robux item is for sale. Tested when you choose what to sell. |
