# Milestone 5A closeout (Phase 5A.6)

Status: **Studio complete, not fully verified** (2026-12-12). Every check Claude can do alone is
done. The tests that need you are grouped into the sessions below. Nothing here is marked passed
unless it was tested. No checkpoint tag has been made.

## Where things stand

| | |
|---|---|
| GitHub | `main`: the 5A.6 commit, on top of `55d52e1` (Phase 5A.5) |
| Place | "[TESTING] The Grind Line", **version 359** (saved 2026-12-12 after the fixes from your two-phone game; 356 was the 5A.6 closeout) |
| Lune tests | `lune run tests/run`: **162 passed, 0 failed** |
| Format | `stylua --check src tests`: clean |
| Lint | `selene src tests`: 0 errors, 1 warning. It's an old one in `src/kit/Apartment.luau:319` (a variable named `name` used twice), not from 5A. Left alone. |
| Rojo | All **108** script files checked character by character against Studio: every one matches. |
| Leftover scripts | None from Claude. Studio has no test scripts outside Rojo's. The only other scripts are inside the store vehicle models in `ServerStorage.VehicleDrafts` and `ServerStorage.StoreCars`. They were inserted for the vehicle work and sit in ServerStorage, so they never run. They're yours, so they've been left alone. |
| Known critical defects | **None.** No known gameplay-breaking, data-loss or security defect. |

So Milestone 6 can go ahead under your rule: published-game and phone checks are still open, and
there's no known critical defect.

## Checks Claude did alone in 5A.6

1. **Security review of every remote** (all 14 that the client can call). Each one:
   - checks its arguments' types and sizes;
   - is rate-limited;
   - decides everything on the server: pay, rewards, unlocks, purchases, speed.

   **Found and fixed:** two read-only remotes had no rate limit, `GetEvents` and `GetAchievements`.
   They now refuse more than 3 quick calls, like `GetInventory`. They only read, so nothing could
   be cheated, but a client spamming them made the server rebuild the answer each time.

   **Checked in Studio Play:**
   - six calls in a row answered the first 3 and refused the rest;
   - the game's own one call on joining still loads the Community app.
2. **Opening every phone app** (Part A3, at Level 10, Studio Play, by clicking).
   - All 9 apps open and go back with no errors.
   - Skills, Garage and Messages show their "Coming soon" screens, as planned.
   - That ticks A3's "opening each phone app".
3. **Console** after a full join, the apps and the remote checks:
   - no script errors;
   - only the known `rbxassetid://203785492` asset warning;
   - Studio's expected "data will not be saved" notice.
4. **Server assignment capacity:** see below. Nothing changed.

Not repeated: the 5A.1 to 5A.5 Studio tests (nothing they test has changed since), and the job
regression bot.

## Server assignment capacity (no change made)

**The figures:**
- The place's Max Players setting is **60** (read in Studio Play).
- From the starter-jobs plan, the jobs built so far let about **22 level-1 players and 24 level-2
  players** work at once.
- The capacity plan's rule: a server holds about 1.5 × the level-2 number before new players wait
  too long for a call. That's **about 36 players**.

**What it means:**
- **At 37 to 60 players,** some newer players would wait for calls. The phone stays quiet, retries
  every 45 s, and doesn't say why. That's not a crash or data risk. It's a first-impression risk
  on a full server.
- **The fix is your setting:** lower Max Players to about **36** (Game Settings → Places → Server
  Fill). It needs no code. Raise it again when the capacity plan's Parts B and C (+6 at level 1)
  or new streets land.
- Part E of that plan, "say why the phone is quiet", would also help, and it changes no rules.

**Status:**
- The figures are from the plans. They weren't measured with a full server, which needs many real
  players.
- MaxPlayers was not changed. That's yours to approve.
- **Update (Milestone 6):** you chose **36** for now. Roblox's own setting for the place is
  **50** (Studio's test server showed 60). It needs your change in the place's settings: the
  Open Cloud permission to change it isn't granted to Studio's assistant.

## What's open: 41 tests

The checklist had 42 open test items:
- A1: 4;
- A3: 6;
- B: 6;
- C: 3;
- D: 5;
- F2: 18.

The "40" figure counted every line with ⏳, including four that aren't tests (the key, a heading
and two notes). One A3 item is now done, so **41 are open**.

### Launch-critical: before the game is public

**Saving:**
- C1, C2, C3;
- Fitness XP and level kept;
- run stats kept and never rewarded twice;
- achievements kept;
- the reminder switch kept.

**Two players:**
- B1, B3, B5, B6;
- two players in one run;
- disconnecting mid-run;
- each player's achievements their own.

**Phone:** D1 (frame rate and memory) and D3 (touch controls).

**Jobs a real player could get stuck in** (A1): Apartment Cleaning, Hardware Delivery, House
Cleaning. Only the bot got stuck, and earlier hand tests delivered normally, but a real player
should check once.

### Development verification: should be checked, low risk

**Two players:**
- B2 (seeing the other player's tier);
- B4 (starter jobs and work areas);
- two players following the joggers;
- different Fitness levels and the dog walker's pace;
- two players' Community apps.

**Phone:**
- D2 (memory with the product pictures);
- D4 (Pro equipment on a phone);
- the run's banner and HUD on a phone;
- the 2-minute route at walking speed;
- the Community app on a phone;
- the achievement notice on a phone.

**Published game:**
- the joggers on the real hourly run;
- past runs credited once. Studio already tested the backfill with 37 runs. It needs a save with
  runs from before 5A.5.

**Jobs:**
- Grounds Mowing and Center Gardening (A1 and A3);
- Pro runs of each tool;
- Cancel, Quit and Disconnect. These are covered by B6, C3 and the two-player session.

### Can safely be deferred

| Test | Why |
|---|---|
| Two servers starting the same :00 run | Every server reads the same clock (`os.time`), and the Lune tests check the schedule. It's also hard to arrange: Roblox puts two friends in one server unless it's full. Test it when there are enough players for two servers. |
| D5 sounds | Optional, from the Milestone 4 backlog. The chime check is in Session 1. |
| A3: Studio memory with the 29 product pictures | D2 measures it on a real phone, which is what counts. |
| A3: the Pro Gardening Kit's final measurements | The Phase 5.3 numbers stand (19–23% faster at houses, 17% on the grounds). Nothing has changed since. |

## Your testing checklist

Four sessions. Sessions 1 and 2 cover everything launch-critical. Session 3 is the phone. Session 4
is optional.

### Session 1: two players in Studio, with the chime (about 40 minutes; you're busy about 5)

**Covers 13 items:**
- B1 to B6;
- A3's Cancel, Quit and Disconnect;
- F2's six Part B rows:
  - two players in the same run;
  - disconnecting mid-run;
  - two following the joggers;
  - different Fitness levels and the dog walker;
  - two Community apps;
  - each player's achievements their own.

Plus the achievement chime, which isn't a checklist item.

**Open:** Roblox Studio with the testing place. Turn your PC's sound on.

**Your steps:**
1. In Studio, open the **Test** tab.
2. Under **Clients and Servers**, set players to **2**.
3. Press **Start**. One server window and two player windows open.
4. Tell Claude they're open, then leave the windows alone. Claude drives both players. Claude
   uses the Studio test buttons to start the Running Club at once, so you don't wait for :00.
5. **The chime:** Claude will say "listen now" just before Player 1 finishes a first run. Within
   about 2 seconds of the finish:
   - a navy card with a bronze medal appears under the top-left of the screen, reading
     "ACHIEVEMENT UNLOCKED · First Steps";
   - a short chime plays at the same moment.

   **Tell Claude:**
   - Did you hear it?
   - Is it pleasant and not too loud?
   - Does it fit the game?

   The sound is a Creator Store chime that Claude couldn't listen to. If you don't like it, say so
   and Claude will offer others.
6. When Claude says it's done, press **Stop** in the server window.

**Claude checks and reports:**
- **Shopping and equipment:**
  - each player's purchases, cash, Bank and Inventory are their own;
  - each sees the other's tool tier;
  - jobs at the same time use each player's own tools and pay the normal amounts.
- **Work areas:**
  - two players never get the same house;
  - shop and park work areas split between them;
  - one leaving mid-job frees the place, and the other's screen clears.
- **The run:**
  - both sign in and are rewarded separately;
  - one leaving mid-run doesn't stop the other;
  - neither is blocked by the joggers;
  - each keeps their own speed: Fitness for one, the dog walk's 8 for a dog walker.
- **The Community app:** both see the same countdown, and each sees only their own Fitness, runs,
  reminder and medals.

### Session 2: the published game, saving (about 60 minutes, including the wait for :00)

**Covers 9 items:**
- C1, C2, C3;
- F2's Part C rows except "two servers":
  - stats kept and never rewarded twice;
  - the joggers on the real run;
  - Fitness kept;
  - the reminder switch kept;
  - achievements kept;
  - past runs credited once, if your save has old runs.

You can play this session on your phone to fold in Session 3.

**Before you start:**
- Publish the current version (File → Publish to Roblox). Publishing is yours to do.
- Use an account with at least $250, Level 3 or higher.
- Join at about **:35 past the hour**.

**Steps and expected results:**
1. **Join.**
   - If this account finished runs before today's update: within a few seconds, one quiet card
     says "N achievements unlocked for your past progress", with no sound.
   - If it has no past runs: nothing.

   Write down your cash.
2. **C1, buy:**
   - Open Phone → **Shopping**, buy the **Pro Gardening Kit** ($150).
   - Cash drops by exactly $150.
   - **Inventory** shows it owned and in use.
   - **Bank** shows "Hartwell Pro Gardening Kit −$150".
3. **C2, choose:**
   - In **Inventory**, tap the kit and switch **Garden Cleanup** to **Standard**. Leave the others
     on Pro.
4. **Reminder off:**
   - Open **Community** → Events, and switch the Running Club reminder **off**.
5. **C3, leave mid-job:**
   - Take any job, walk to it, start working.
   - Halfway through, **leave the game**.
6. **Rejoin and check:**
   - Cash is what it was after the purchase.
   - The kit is still owned.
   - The Bank entry is still there.
   - Garden Cleanup still says Standard; the others say Pro.
   - Your stars are unchanged.
   - The job is gone, and that customer can call you again.
7. **At :55:** no reminder appears, because it's switched off.
8. **At :00, the run:**
   - Both joggers come to the fountain and lead it.
   - Join it and finish it.
   - Expected: +100 Fitness XP and +25 XP.
   - On a first-ever run, **First Steps** unlocks with the card and the chime.
   - Afterwards the joggers go back to their routines.
   - Write down your Fitness level and walking speed from Community → My Fitness (a first run gives
     Fitness 2 and 16.5).
9. **Leave and rejoin. Everything stays the same:**
   - Fitness level and speed;
   - runs completed;
   - achievements and their dates;
   - no unlock card shown again;
   - the reminder still off.
10. **Reminder on:** switch it back on. At the next :55 the reminder appears. This one is optional:
    it means waiting another hour.
11. **Take a Garden Cleanup call:** gray tools, no gloves, because it's Standard.

**Tell Claude:** for each step, whether it matched, and anything that didn't.

### Session 3: a real phone (about 30 minutes; can be the same visit as Session 2)

**Covers 9 items:**
- D1 to D4;
- F2's five Part D rows:
  - the run's banner, circle, ring and Leave button on a phone;
  - 5A.2's banner, HUD and completion card on a phone;
  - the route at walking speed;
  - the Community app on a phone;
  - the achievement notice on a phone.

**Open:**
- The published game on a typical phone, not the newest.
- Roblox menu (≡) → Settings → **Performance Stats** on, for FPS and Mem.

**Steps:**
1. **D1:** write down FPS and Mem:
   - right after spawning;
   - on Oak Ln;
   - on Main Street;
   - by the fountain;
   - during a mowing job;
   - during a dog walk.

   **Expected:** a steady frame rate (30+), and no Mem climb from place to place.
2. **D2, the product pictures:**
   - Write down Mem in your apartment.
   - Open Shopping, scroll all of Equipment, open each product, then scroll Inventory.
   - Write down Mem after 10 s, then again 30 s after closing the phone.
   - **Expected:** it rises a little, then settles.
3. **D3, touch:**
   - the Phone button;
   - answering and declining a call;
   - app icons and the back arrow;
   - Shopping tabs, Buy, Confirm, Cancel;
   - Inventory switches;
   - the job card's Quit;
   - the joystick.

   **Expected:** everything is easy to hit and read.
4. **D4, Pro equipment:**
   - Take a job with a Pro tool. It shows orange and black, and the "HARTWELL PRO" plate is
     readable up close.
   - On Grounds Mowing with the Wide-Deck Mower, write down FPS.
5. **The run on the phone:**
   - Join a :00 run at your normal walking speed.
   - **Expected:**
     - the banner, circle, checkpoint ring, percent bar and Leave button are readable and tappable;
     - you finish in about 66 s at Fitness 1, well inside 2:00;
     - the completion card fits, and "Nice run!" is easy to tap;
     - the achievement notice, if one unlocks, is readable and clear of the joystick and jump
       button.
6. **The Community app:**
   - Open it.
   - **Expected:**
     - the three tabs, the reminder switch and Get Directions are easy to tap;
     - Events, My Fitness and Achievements scroll;
     - the fountain picture loads;
     - the medals look crisp;
     - FPS is normal.

**Tell Claude:** the numbers, and anything slow, small or wrong.

### Session 4 (optional): four jobs by hand (about 25 minutes)

**Covers 6 items:**
- A1's Apartment Cleaning, Hardware Delivery and House Cleaning: can a real player get stuck where
  the bot did?
- A1's Grounds Mowing and Center Gardening;
- A3's Grounds Mowing and Center Gardening, Standard vs Pro;
- A3's Pro runs of each tool.

Sessions 1 to 4 cover 37 items. The other 4 are in "Can safely be deferred" above.

**Open:** Studio, press **Play**, one player. Ask Claude to ring each job for you from the Studio
panel; Claude sets your level.

**Steps:**
1. Do each job to the end.
2. Note anywhere you got stuck in a doorway, couldn't reach a spot, or couldn't finish.
3. For mowing and gardening, Claude rings each once with Standard and once with Pro, and times
   them. Then one job with each other Pro tool.

**Expected:**
- each job finishes;
- one Bank entry per job;
- the approved pay;
- Pro is faster, and pays the same.

## Your two-phone game (2026-12-12): what it found

You and your son played the published game together, each on a phone. Five things came out of
it. Four are fixed and checked in Studio, and still need a retest on a phone. One waits for your
decision.

| Report | Cause | Fix | Checked in Studio |
|---|---|---|---|
| A piece of trash at Mr. Alvarez's couldn't be found, so you had to quit. | In both big homes (12 Oak Ln, 7 Birch Ct), two spots on the living-room floor are under the staircase. The stair risers don't block, so trash could land there, or on the stairs' hidden ramp. Trash must all be picked up, so the job couldn't finish. | Room trash only goes on open floor, with 5 studs clear above and nothing under it. Apartments weren't affected. | 8 House Cleaning jobs, 52 pieces, none under anything. |
| Hartwell and Threads deliveries showed a straight yellow line, not the yellow dots. | The line is the guide's fallback when it can't find a walking route. At Threads, the rack nearest the till stood 2 studs from the pickup spot and overlapped it. Not reproduced in Studio: every route there found the dots. | The guide now retries from a few studs out (start and end) before falling back to the line. Plus the racks below. | 4 deliveries (2 each): dots on both legs every time. From a squeezed spot behind the Threads counter, where a plain route search fails, the guide still showed dots. |
| The clothes racks in front of the Threads counter should be out of the walkway. | The six floor racks were in three pairs, one pair right between the door and the till. | All three pairs moved east (to the right as you walk in). There's a clear aisle from the door to the till, and nothing overlaps them. Moved in the saved place and in the kit. | Checked by measuring: nothing overlaps them. |
| The run should flow better: some rings make you turn round to find the next one. | The route went up the playground's dead-end path and straight back down it (a 178° turn). The other corners are ordinary turns where paths meet (at most 115°, at the gazebo). | The playground stretch is gone. The route is now about 990 studs, 35 checkpoints, about 62 s at walking speed, still well inside 2 minutes. A new Lune test stops the route ever doubling back (no turn over 120°). | A full run at 17 studs/s: all 35 checkpoints in 62 s, rewarded, no errors. |
| Two players bump into each other leaving the apartment. | Everyone starts at the one spawn point, inside the same apartment, and leaves by the same door. | Your decision (Milestone 6): players now pass through each other. Everything else still collides. | One player walked straight through a second character; an ordinary block still stopped the walk. ⏳ Two players at the apartment door. |

**Passed in that game:** you both finished the same run and each got the reward. That covers part of "two players in the same run" (published game, two phones).

**Still to hear from you:** the rest of that session (purchases, the achievement card and chime,
frame rate, saving after rejoin). The questions are in the chat.

## Tags

None made:
- `checkpoint-upgrades` waits for Parts B, C and D, or your acceptance of what's left.
- `checkpoint-living-maplewood` and `checkpoint-running-club` wait for their tests.
- A fully verified Milestone 5A checkpoint waits for Sessions 1 to 3.
