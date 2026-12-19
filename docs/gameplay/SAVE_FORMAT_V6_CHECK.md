# The save-move check: data version 5 to 6

Prepared by Quality Assurance, 2026-12-19, from your list of safeguards (Executive Development's
message, 2026-12-19 evening). **Not run yet.** It runs at the **first Grind Line Test publication
with the new save format**. That publication has no date: it needs Gameplay's verification and your
approval. Your version 87 phone tests ([MOBILE_PLAYTEST_V86.md](MOBILE_PLAYTEST_V86.md) and
[REPEAT_ROUTE_TEST.md](REPEAT_ROUTE_TEST.md)) come before it.

## What changes in the save

Read from the code on main (`src/server/Data/Migrations.luau`, `PlayerDataService.luau`).

- **One new field.** The step from version 5 to 6 sets aside XP past the start of Level 11
  (2,745 in all) in `UnleveledXP`. Nothing else is touched: no cash, no skill XP, and no change to
  `TotalXP`, your lifetime total.
- **What you see:**
  - XP earned past Level 10 (which starts at 1,345) counts toward Level 11, up to its full 1,400.
  - With 2,745 or more in all, you're at Level 11 with 0 of the 3,000 to Level 12. That's the
    roadmap's rule since 2026-12-19 (section 0). The code on main still reads 1,800 (`Config/Levels`
    and the comment in `Migrations`). Gameplay has 3,000 on its branch gameplay/reconcile
    (9354d5a), and it reaches main after Gameplay's next Studio turn. Check that before this
    publication. The move
    itself doesn't depend on that figure.
  - XP beyond that is kept in your lifetime total (profile and achievements), not in the level.
- **New players** start at version 6, with nothing set aside.
- **It's switched off outside Studio until you approve it.** `V6_APPROVED` is false in
  `Migrations` and in `Config/Levels`, and a test checks the two agree. Grind Line Test and the
  live game stay on version 5 with levels to 10. Studio already runs version 6 and never writes the
  real save. With API access off, Studio's save is a new in-memory one each play.
- **No way back.** Version 87, or any version 5 build, refuses a version 6 save. It sends the player
  out with "This server is out of date. Please rejoin to get the latest version."

## The safeguards and where each is checked

| # | Your safeguard | What it means here | Checked in |
|---|---|---|---|
| S1 | Migration | Every version 5 save moves to version 6 correctly, at every XP total | Part A, Part B |
| S2 | Protection on failure | A save that can't be loaded, or can't be moved, is never played on or overwritten | Part A, Part B, Part C |
| S3 | Everything preserved | Only `DataVersion` and `UnleveledXP` change. Everything you own and have earned is still there | Part A, Part B, Part C |
| S4 | No duplicates | Nothing is doubled: cash, items, XP, purchases, rewards. The move runs once | Part A, Part B, Part C |
| S5 | Repeated joins and shutdowns | The same after leaving, rejoining, a reset, a shutdown of every server, and a second device | Part B, Part C |
| S6 | Recovery procedure | One player's save can be put back, written down and rehearsed before publishing | Part D |
| S7 | Rollback | What happens if the publication goes wrong, decided before publishing | Part E |

## Part A: automated tests (Gameplay; QA checks the list)

Gameplay shows these Lune tests passing (`lune run tests/run.luau`) before asking for your approval.
QA ticks each one against the test's name.

| # | Test | Expected | Status |
|---|---|---|---|
| A1 | A version 5 save at each of these XP totals: 0, 1,344, 1,345, 2,744, 2,745, 2,746, 5,745 (the start of Level 12) and 50,000 | Moves to version 6. `UnleveledXP` is the total minus 2,745, never below 0. The level and the XP toward the next one match the rule above | ⏳ |
| A2 | A version 5 save with a missing or broken `TotalXP` (absent, text, negative) | Moves to version 6 with `UnleveledXP` 0, and nothing else changed | ⏳ |
| A3 | A full version 5 save, every field filled (cash, stars, Fitness, skills, the Garage, the Wardrobe and outfit, the home, wallpapers, settings, messages, achievements, weekly goals, stats) | After the move, every field is identical apart from `DataVersion` and `UnleveledXP` | ⏳ |
| A4 | A version 6 save loaded again, three times | Unchanged each time: the step never runs twice | ⏳ |
| A5 | A save from version 1 to 4 | Moves through every step to version 6 in one load | ⏳ |
| A6 | A new player | Starts at version 6 with `UnleveledXP` 0 | ⏳ |
| A7 | A version 6 save on a version 5 server | Refused, with the data untouched | ⏳ |
| A8 | The switch | `V6_APPROVED` agrees in `Migrations` and `Config/Levels` | ⏳ |
| A9 | A step that fails part way | The load stops, the player is sent out with "Your progress is safe", and nothing half-moved is saved | ⏳ (see the note) |
| A10 | A missing step, and A1's eight totals run through the all-or-nothing update | A missing step changes nothing and ends the session like A9. Each total changes only `DataVersion` and `UnleveledXP` | ⏳ (on gameplay/reconcile, 875875d) |

**Note on A9 (a question for Gameplay).** Today `onPlayerAdded` calls `Migrations.run` without a
`pcall`. If a step threw an error, the session would stay open with the player in the game but not
loaded, until the server closes.
- The version 6 step can't throw: it only sets one number from `TotalXP`.
- If it were interrupted, `DataVersion` would still read 5, so the step would simply run again.
- So this isn't a risk for this move. Whether to guard later steps is Gameplay's call.
- **Answered by Gameplay** (on gameplay/reconcile, 875875d, not yet on main). Gameplay found the
  real risk while building it: the update used to change the open save in place, with nothing
  catching a failing step. So an error could leave it half updated, and ProfileStore's autosave
  could then store that. It now runs all or nothing, inside a `pcall`:
  - the steps run on a copy, and the save takes the result only when every step has finished;
  - a failed step leaves the save exactly as it was loaded, and the session ends with it unchanged;
  - the player is sent out with "We couldn't load your Grind Line save. Your progress is safe";
  - a save from a newer server still gets "This server is out of date".

  It reaches published servers at the next publication. On a save already at the current version
  it does nothing. Its tests (A9, A10) are on that branch, and are ticked once they pass on main.

## Part B: the Studio rehearsal (Gameplay or QA, in a booked Studio turn)

Studio runs version 6 already. **What Studio can't do** (corrected 2026-12-19, from Gameplay):
- Studio's API access is off (your setting, which stays off), so Studio can't read your real save.
  "Fresh copy" answers "no real save to copy; a new Studio save".
- Every Studio play starts from a new in-memory save, which is gone when the play stops.
- A new save starts at version 6, so a plain Studio play never runs the 5→6 move.

So the rehearsal needs a version 5 save made inside the play. Saves that last between plays are
tested only on Grind Line Test (Part C).

1. **A version 5 save to rehearse on: Gameplay's version 5 start** (built on its branch
   gameplay/reconcile, 875875d; in Studio after Gameplay's next Studio turn).
   - Before Play, in Edit mode: `game.ServerStorage:SetAttribute("StudioV5Start", "xp=…")`, with
     `cash=…` and `stars=…` if wanted (your written-down figures). A bare number is the total XP.
     The value stays under 50 characters.
   - The play opens on a version 5 save, with `DataVersion` 5 and no `UnleveledXP`. It holds:
     - the XP, cash and stars given;
     - 60 finished jobs and four skills' XP;
     - the Cruiser Bicycle and a Professional leaf blower, owned and equipped;
     - a piece of clothing, owned and worn;
     - Mrs. Henderson as a customer, with 3 jobs.
   - The real load path then runs (the 5→6 move, then the template fill), as on a published
     server.
   - Run it once for each of A1's totals, and once with the XP you write down from your phone (Part
     C, step 1).
   - Clear it afterwards: `SetAttribute("StudioV5Start", nil)`. It never applies to a tester's
     save, and the published game never reads it.
   - **Until it's in Studio, Part B can't run.** Part A's tests stand for S1 and S3, and the result
     says so.
2. **Before and after (S1, S3).** The output compares every field for you.
   - **Good:** `[V5Start] moved to version 6: DataVersion: 5 -> 6; UnleveledXP: nil -> N. Level L, x
     of y`, then "nothing else changed".
   - **A failure:** a warning listing every other field that changed, by its path.
   - The level, the XP toward the next one and the Level 11 unlocks match the rule.
3. **Within one play (part of S5).** Reset the character twice, then wait one autosave.
   - **Good:** still version 6, `UnleveledXP` the same, and cash, items and XP unchanged.
   - Stopping and playing again starts a new save, so it checks nothing here. Repeated joins and
     shutdowns (S4, S5) are tested on Grind Line Test, in Part C.
4. **The tester saves: not in Studio.** They're kept in their own DataStore, and switching rejoins
   you. Neither works in Studio with API access off. They're checked on Grind Line Test, in C9.
5. **A forced load failure (S2).** The version 5 start with `fail` (for example
   `"xp=4000,fail"`) makes the move fail on purpose.
   - **Good:** you're sent out with "We couldn't load your Grind Line save. Your progress is safe",
     and you never play on an empty save. The output says the save is "exactly as it was".
   - Until it's in Studio, A7, A9 and the code review stand for this, and the result says so.
6. **Results** go in the table at the end, marked "Studio, a version 5 save made in the play".

## Part C: publication day (Grind Line Test only)

**Before publishing:**
1. **You write down** your level, XP, cash, stars and Fitness, your skill levels, and what you own:
   the Garage, the Wardrobe and the outfit you're wearing, your home's furniture, the wallpapers
   (with any bought with Robux), and your two phone settings. Screenshot the Wallet and the Skills
   app.
2. **Executive Development notes** which version is live, as the last version 5 build.
3. **Gameplay confirms:**
   - `V6_APPROVED` is on in both places;
   - `Config/Levels` has 3,000 XP from Level 11 to 12;
   - Lune passes, and A1 to A10 are ticked;
   - Part B passed;
   - the recovery procedure (Part D) is written, and the rollback decision (Part E) is made.
4. **You approve** the publication, having seen 1 to 3.

**At publishing:** shut down the old servers (Creator Hub → the game → ⋯ → Shut Down All Servers),
so nobody joins a version 5 server with a moved save.

**On your phone, in this order** (a failure here is fixed forward, so it comes before any other
test on this build):

| # | Do | Expected | Safeguard |
|---|---|---|---|
| C1 | Join | You're not sent out. Everything you wrote down is the same, and the level follows the rule | S1, S3 |
| C2 | Look through the Wallet, Garage, Wardrobe, Home, Wallpapers and Skills | Nothing missing, nothing doubled. A Robux wallpaper you bought is still owned and wasn't bought again | S3, S4 |
| C3 | Do one job, then leave and rejoin three times | The job's pay and XP were added once, and everything else is the same each time | S4, S5 |
| C4 | Reset your character | The same, and the outfit comes back | S5 |
| C5 | While you're in the game, Executive Development shuts down all servers. Finish a job just before | You're sent out. On rejoining, everything is there, including that last job's pay | S5 |
| C6 | Join on a second device (a computer) while you're in on the phone | The phone says "Your save was opened on another server". Nothing is doubled on either device | S2, S4, S5 |
| C7 | A fresh save: a second account joining for the first time (your son's, or a new one) | It starts at version 6 at Level 1, with nothing set aside | S1 |
| C8 | The log checks (master checklist L1, L2 and L3), and the server log for "Refusing to use data" or "DataStore error" | None of those lines | S2 |
| C9 | Open the testers' shortcut: a test save at Level 10, then one at Level 11. Then go back to your own save | Each test save opens at its level. Your own save is just as you wrote it down, and the test saves are untouched by it | S3, S4 |

## Part D: the recovery procedure (written before publishing)

Gameplay writes it, and QA checks that it covers each of these points:
1. **What's kept.** Roblox keeps earlier versions of each save for a limited time. Gameplay
   confirms how long, and how to read one (ProfileStore's version query, or Open Cloud).
2. **Who can do it.** Which account or session does it, and that it's never done from a playtest.
3. **The steps** to put one player's save back to its last version 5 copy. When they next join a
   version 6 server, it moves again.
4. **Proving it worked.** How to check the save is back before telling the player to rejoin.
5. **Rehearsed once,** never on a player's own save, and QA records the result. Studio's in-memory
   saves keep no earlier versions, so Studio can't rehearse it.
   - **Where (confirmed by Gameplay):** a tester's test save, `Tester_Player_<id>`, on Grind Line
     Test. It's a real data store entry there, so it has version history.
   - The tester's real save isn't opened while they use it.
   - The tester must be on ServerStorage's LevelTesters list for Grind Line Test.
   - Gameplay writes steps 1 to 4 after its Studio turn, checking how long Roblox keeps versions
     against the current Roblox docs.

## Part E: rollback (decided before publishing)

Once a save has moved, a version 5 build refuses it. So republishing the old build on its own would
lock out everyone who has joined since. The options, for you and Executive Development to choose
between before publishing:

1. **Fix forward (QA's recommendation for Grind Line Test).** Keep version 6 and publish a fixed
   build. Nobody is locked out.
2. **Go back.** Put each moved save back (Part D), then republish the last version 5 build. On Grind
   Line Test that's only you and the testers, so it can be done by hand.

**The live game needs its own check later.** There, Part E's second option would mean restoring
every player who joined, which can't be done by hand. The live move gets its own version of this
check before it's approved.

## Results

| # | Where (Lune, Studio, or phone and build) | Result | Notes |
|---|---|---|---|
| A1–A10 | Lune | | |
| B1–B3, B5 | Studio, a version 5 save made in the play (B4 is C9) | | |
| C1–C9 | Phone, Grind Line Test version … | | |
| D | Recovery rehearsed on a save that's no player's own (Grind Line Test) | | |
| E | Rollback decision | | |
