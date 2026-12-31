# What goes into the next version: QA's play in Studio (QA, 2026-12-30)

Gameplay handed over at 18:02: version 165, which is a safety save, plus turn 6. Studio was in Edit with nothing saved. QA only played.

- Nothing was saved, reverted or reloaded.
- Nothing was written in Edit except the simulator's device: the iPad for the tablet run, then back to "default".
- Every number below comes from what the probes printed. Anything without such a number is marked "not checked".

## The place, before and after

| | Before Play | After both Plays |
|---|---|---|
| Sums of the six turns' scripts (31-hash; Laundry, Linen and WB by FNV-1a) | 49 of 49 | 49 of 49, plus WorkController, Porches, GuideRoute and NavigationController unchanged: 53 of 53 |
| Scripts in the place | 547 | 547 |
| Parts in Workspace | 72,510 | 72,510 |
| Test objects (QA_ or GP_) | 0 | 0 |
| LEVEL_15, Boats.OPEN, Helper.OPEN | false, false, false | false, false, false |
| Simulator | default | default |

There were two Plays, each a new Studio save starting at Level 1 with $0:
1. The computer, at 1411 × 701.
2. The simulator's iPad 10th generation, at 1179 × 819 with touch.

## 1. The job moves and the six gardens: all eight pass

How I ran them:
- I rang each job with the testers' ring and answered on the phone.
- I put the player about 30 studs from each site's ring, then walked in along the guide's way.
- The work itself was all done on foot.

| Job | Level | Finished | Paid | Pay + 20% tip |
|---|---|---|---|---|
| Garden Party (Mrs. Bennett) | 13 | 100%, quality 1 | $228 | $190 + $38 |
| Club Plaza Care (Ms. Tran) | 13 | 100%, quality 1 | $186 | $155 + $31 |
| Herb Garden Care (Ms. Moretti) | 13 | 100%, quality 1 | $228 | $190 + $38 |
| Commons Flower Beds (Ms. Tran) | 13 | 100%, quality 1 | $336 | $280 + $56 |
| Dealership Gardens (Ms. Young) | 13 | 100%, quality 1 | $264 | $220 + $44 |
| Commerce Way Beds (Ms. Jensen) | 14 | 100%, quality 1 | $264 | $220 + $44 |
| Welcome Sign Garden (Mrs. Bennett) | 14 | 100%, quality 1 | $300 | $250 + $50 |
| Creek Trail Leaves (Ms. Tran) | 14 | 100%, quality 1 | $300 | $250 + $50 |

- **Level gates** come from the game's own call list (`CallService.callableJobs`), with every caller already met:
  - Level 12: none of the eight.
  - Level 13: the five Level 13 jobs, and not the three Level 14 ones.
  - Level 14: all eight.
  - The jobs' settings agree: five unlock at 13, three at 14, and none is waiting.
- **The Garden Party, checked by eye in a screenshot:** the high tables with flowers and the chairs stand round the trees.
- **Spots that needed a second pass:**
  - Club Plaza Care: 3 of 224 leaves came clean only when I walked straight at them.
  - Commons Flower Beds: 6 weeds by the Lake Walk ramp, at about (−35, −565 to −578), came clean on the second pass.
- **Height of the feet:**
  - Herb Garden Care kept them at 1.26 or lower.
  - At the Club Plaza my walker stepped onto a bench, as a player could.
- **Shopping**, with nothing bought (cash stayed $2,106):
  - The Pro Gardening Kit's "Used on" list has all six gardens.
  - The Pro Leaf Blower's has Club Plaza Care, Commerce Way Beds and Creek Trail Leaves.
  - The Pro Litter Picker's has Club Plaza Care and Creek Trail Leaves.
- **Times:** not checked. My walker goes from spot to spot and is much slower than a player, so Gameplay's times stand.

## 2. Star Laundry and Brightwater Linen: pay right; one tight pocket at Star Laundry

| Job | Finished | Paid | Pay + 20% tip |
|---|---|---|---|
| StarLaundrySweep (Plant Sweep and Windows, Mrs. Chen) | 100%, quality 1 | $228 | $190 + $38 |
| StarLaundryInside (Sweep, Windows and East Lot) | 100%, quality 1 | $300 | $250 + $50 |
| BrightwaterSweep (Hall Sweep and Windows, Ms. Vasquez) | 100%, quality 1 | $186 | $155 + $31 |
| BrightwaterInside (Ms. Vasquez) | 100%, quality 1 | $300 | $250 + $50 |

### Star Laundry's floor: comfortable, except one pocket

**The pocket by the washers.**
- Three clean carts stand in front of the washers, at x −324.5, −317.5 and −310.5, z −507.4. These are the builder's own dryer carts (Laundry.luau), not the ones that came out. Between them are gaps 3.6 wide.
- Dust mark 42, at (−313.7, −506.0), lies in one of those gaps.
- Walking into that gap at a slight angle lifted the body onto the washer's front. The feet were at 3.3 over a floor at 0.8, touching the washer's body.
- Walking straight in, or along the carts, didn't lift it.
- My walker twice ended up standing on top of the washers (feet at 7 to 8.4). I didn't try whether a player walking by hand can get up there.

**Elsewhere at Star Laundry:**
- StarLaundryInside's 104 dust marks were swept with the feet at 0.79 to 0.81 the whole time, and the walker never climbed.
- Outside that run, the walker stepped up twice:
  - onto the folding area's shelving at about (−271.4, −509), feet 3.5;
  - onto the front-office chair, at feet 2.8 to 4.5.
- **The windows:** every pane is on an outside wall (72 east, 16 north, 16 south), and every one came clean from outside.

### Brightwater's floor: comfortable

- BrightwaterSweep's 89 dust marks were swept with the feet at 0.74 to 0.91.
- BrightwaterInside finished at 100%. I didn't record its feet.
- On the windows step my walker, reaching from inside, stood on a lobby chair and on top of the pack-area shelving (feet 9.5 at (−274.1, −581.4)).
- Walking into that shelving from the floor three times, at z −583.5, −581 and −586, didn't climb it (feet 0.84).
- All 119 panes came clean from outside.

### The trail round Brightwater's counter: round the south end in the run I recorded

- **BrightwaterInside, with the dots recorded from the front door:**
  - The trail runs from (−257.4, −603) through (−263.4, −595.8) and (−267, −596), then to (−270.3, −603.5) and on to the hall ring at (−295.5, −618.5).
  - It crosses the counter's line at z −595.8, which is round the south end (the counter ends at −596.8).
  - I walked it dot by dot in 20 s: never stuck, feet at 0.85 or lower, 2.37 at the closest to the staying shelf.
- **BrightwaterSweep, earlier, with no dots recorded:**
  - My follower went round the north end, crossing at z −610.3 between the counter and the dressed table.
  - It aims three dots ahead and can cut corners, so I can't say whether the trail or my follower made that route.

## 3. Level-up cards, Levels 2 to 14: pass on a computer and a tablet

- On both devices, at every level, Continue was in view and closed the card when tapped.
- Level 2 scrolled to its end with the wheel on both devices, and Continue sits below the list.

Card height on each device:

| Level | Computer (1411 × 701) | Scrolls | Tablet, iPad 10th gen (1179 × 819) | Scrolls |
|---|---|---|---|---|
| 2 | 514, y 64 to 579 | yes (1119 in 374) | 608, y 76 to 684 | yes (1119 in 468) |
| 3 | 514 | yes (942 in 374) | 608 | yes (942 in 468) |
| 4 | 514 | yes (768 in 374) | 608 | yes (768 in 468) |
| 5 | 514 | yes (903 in 374) | 608 | yes (903 in 468) |
| 6 | 514 | yes (516 in 374) | 656 | no, all shown |
| 7 | 600, y 22 to 622 | no | 600 | no |
| 8 | 619, y 12 to 631 | no | 619 | no |
| 9 | 507 | no | 507 | no |
| 10 (Maplewood Professional) | 552, 400 wide | yes (981 in 310) | 654, 400 wide | yes (981 in 412) |
| 11 | 514 | yes (522 in 374) | 662 | no, all shown |
| 12 ("Well done!") | 206 | no | 206 | no |
| 13 | 464 | no | 464 | no |
| 14 | 353 | no | 353 | no |

- On the tablet I once tapped Level 11's card at the wrong height. That was my mistake: nothing opened, and Continue at the right height closed the card.

## 4. The helper, switched off: pass

- **"Test saves"** shows "Test saves (testers only)", "You're on your own save." and the two "New test save at Level 10 / 11" buttons.
  - There's no "Trial helper".
  - No text with "helper" in it appears anywhere on screen.
- **`Workspace.Helpers` was empty** each time I looked: before the leaf, window and garden jobs, and after the last one.

| Ordinary job | Finished | Paid | Pay + 20% tip |
|---|---|---|---|
| Lawn Mowing (Nguyen, 5 Birch Ct) | 100%, quality 1 | $90 | $75 + $15 |
| Leaf Blowing (Mr. Cooper, Spoke & Pedal) | 100%, quality 1 | $180 | $150 + $30 |
| Window Cleaning (Ms. Rivera, 3 Birch Ct) | 100%, quality 1 | $150 | $125 + $25 |
| Garden Cleanup, with its watering step (Priya, 14 Oak Ln) | 100%, quality 1 | $60 | $50 + $10 |

## 5. Rowing: nothing on the phone

- **Community → Fitness:** the fitness level, walking speed, runs, the two running clubs and the Running Club medals. No rowing anywhere.
- **Maps:** Maplewood's and Westbridge's places and the T&L Academy. No Cedarbrook and no deck.
- **Workspace:** no "Row" prompt anywhere.
- **The one place rowing shows** is the testers' Drive test panel ("Rowing practice (Level 15)" with the boat buttons). That's the testers' tool, not the phone.

## 6. The testers' Drive test button: clear

| | Drive test | Test saves (under it) | Gap | Other buttons over Drive test |
|---|---|---|---|---|
| Computer | x 1289 to 1399, y 58 to 88 | y 92 to 118 | 4 | none |
| Tablet | x 1057 to 1167, y 58 to 88 | y 92 to 118 | 4 | none |

## The console

There were no errors from the game's own scripts. What did show:
- Studio's usual lines about DataStore access, texture packs and assets not found.
- My own probe's "JobGuide is not a valid member", once.
- One traffic line.
- The engine's warning, twice, that several joints in the player's avatar move a part named "Head".

## What I got wrong

- **Missed calls.** Several calls rang out before my tap reached Answer. My tools take about 10 s and a call rings for about 12. I rang again each time, and the phone was not at fault.
- **One stray remote call.** Once I fired the testers' DevAction remote at the clients from the server with no arguments. Nothing came of it that I saw.
- **Probes.** Every probe was a Play-only object named QA_. They went with each Play, and the count afterwards is 0.

## Not checked

- A real phone.
- The way from Maplewood to Westbridge on foot.
- Each job's time.
- Whether a player walking by hand can get onto Star Laundry's washer tops.
- Anything with Level 15 on.
