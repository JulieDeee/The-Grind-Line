# Windows, sweeps and litter: a route to follow

**Approved by Julie on 2026-12-28** (docs/world/APPROVALS_2026-12-28.md, number 2: all of it, with all six
kitchen windows at The Copper Spoon, and the fronts of the Community Center and Maple Market done whole).
**Built, walked and timed in Studio on 2026-12-28, for the save after version 156. All the approved pay fits.**

## What Studio showed (2026-12-28)

**The times**, at 50 to 59 frames a second, from the building's door to the reward, without the test walker's own
pauses. The framework pays by the nearest 15 seconds.

| Job | Measured | Counts as | Pay it has |
|---|---|---|---|
| `LakesideSweep`, Level 12 | 88.7 to 97.0 s | 90 | $190, 150 XP: fits |
| `LakesideInside`, Level 13 | 137.8, 147, 148.4 and 158 s, by where the litter falls; 148 between them | 150 | $315, 225 XP: fits |
| `CopperSpoonSweep`, Level 12 | 101.9 to 108.4 s | 105 | $220, 165 XP: fits |
| `CopperSpoonInside`, Level 13 | 135 to 139.7 s | 135 | $280, 205 XP: fits |
| `CommercialMotorsCare`, Level 14 (steps swapped) | 133.3 s | 135 | $280, 205 XP: fits |
| `CollisionCare`, Level 14 (steps swapped) | 114 and 120.0 s | 120 | $250, 185 XP: fits |
| `AutoServiceCare`, Level 14 (steps swapped) | 125 to 135 s, seven times | 135 | $280, 205 XP: fits |
| `TravelCenterGrounds`, Level 13 (steps swapped) | 151.5 s | 150 | $315, 225 XP: fits |
| `TravelCenterWindows`, Level 11 | about 117 s | 120 | $250, 185 XP: fits |
| `StarLaundrySweep`, Level 12 | about 91 s | 90 | $190, 150 XP: fits |

**Four things walking it showed that no paper did, all put right:**
1. **The guide left windows unfinished.** A squeegee also wipes the edge of the window beside it, and the guide
   took that for the player's choice and moved on. Ten patches stayed behind on the first window. Now it stays on
   a window until that's done, and goes to another only when the player has worked there three seconds.
2. **The wipe began in the middle of the row** when the last window washed wasn't the last in line. It starts
   where the player is.
3. **The pin stood on top of things**: the Travel Center's ice freezer, the shrubs at the Academy and the
   Community Center. The guide has its own places now (`roomFor` in JobService): on the ground, with room for a
   player, checked at all 28 window buildings. Which glass a job has didn't change anywhere.
4. **The gold trail left Star Laundry by the loading dock** to go from its clean side to its soiled side, 200
   studs, for it passed up the 2.9-stud doorway between them. Close to the work, the trail now takes a doorway a
   person fits through when that saves most of the way (`ROUND` in Util/GuideRoute). Dog walks stay outside.

**For World:** Lakeside Event Rentals' laid path between the warehouse and the tent yard's fence (z -729, x -346 to
-290) is about 1.8 studs clear, and a player is 2 wide. The trail to the front windows leads along it. With
the fence 2.4 studs toward the street and the paving as wide, it's walked freely; the times above are with that.
In the Auto Service's left bay, the trail out of the bay passes between the diagnostics cart (239, -686) and the pickup, a gap
of about 1.7 studs. A player goes round the cart's other side, 2.4 studs wide. Small; the test walker got stuck there.
(2026-12-29: the cart moved to x 238, and that gap is 1.98 now. The walker still sticks, a step further on. See "The
Lakeside turn" below.)

**On the phone (iPhone 7, upright):** the job card and its slim bar count windows ("4 of 8 windows"). Litter and dust show a
percentage until ten pieces are left, then "10 left" and down. The testers' DEV tab is off a ringing call.
(2026-12-29: once "Next step" or "Finish job" shows on a window step, there are two numbers. See "Finish job" at 4 of 10 below.)

**Litter goes faster than its record, as before:** walking without a stop clears three pieces a second. `HarvestLotCleanup`
took 36 s that way (79 on record, by hand), `JunctionRearLaneCleanup` 50 (99) and `TruckParkingCleanupA` 62 (119). The records
count a player who picks piece by piece. Nothing in this repair changed that, and no pay changes.

## What QA's turn 7 didn't get to, and what there is from my own turn 2 (Gameplay, 2026-12-28, evening)

QA passed the greetings, saw no Level 15 call or notice, and had no time for the rest (NEXT_SAVE_AFTER_156_QA.md, "Not checked").

| QA's list | From my turn 2, by the test walker | Nobody has checked |
|---|---|---|
| 1. The windows at four buildings | all four finished, every window with a pin, on the computer's screen; the counts on the iPhone 7 upright | the pins on a simulated phone, by QA |
| 2. Sweep and litter pins | Westbridge: four sweeps, three litter jobs | a sweep and a litter job in Maplewood |
| 5. The gold trail | Star Laundry's doorway, and the tests | an ordinary job and a delivery in each district, driving, and a dog walk. **It matters most: the trail's change is in every job but the dog walks** |
| 6. Lakeside's front windows, the fence where it stands | the job always finished. The walker lost 53 s and 145 s on the way to the first window in two sweeps, and none and 20 s in two inside jobs | whether a person gets through the 1.8, or goes round |

The fence isn't new, it has stood there since about version 138. The approved times for Lakeside (94 and 148 s) were walked with it 2.4 aside.

**Junction's times, left out of the table above. Not settled, nothing changed:**

| Job | Measured, less the walker's pauses | Paid for | If timed again it stays there |
|---|---|---|---|
| `JunctionOfficeWindows`, Level 11 | 80, 95 and 87 s | 75 s: $155, 130 XP | 90 s would be $190, 150 XP |
| `JunctionInside`, Level 13 | 190, 202 and 184 s | 180 s: $375, 265 XP | 195 s would be $405, 280 XP |

- The walker backed out several times at the drivers' window (about -223, -805 and -817), so part of that is the walker's own.
- One clean timing of each, in my next Studio turn. If a time gives another pay, the figures go to Julie first.
- **Timed once more on 2026-12-29:** 90 s and 186 s. The walker's stop at -817 is a cargo bike parked against the glass; a
  person walks round it. The middle of all four: 88.5 s and 188 s. Julie, the same day: "approved", $190 and 150 XP for the
  office windows; the inside job stays at $375 and 265.

## The Lakeside turn (Gameplay, 2026-12-29, in Studio, not saved yet)

World moved the tent yard's south fence 2.4 north and widened the path. Then these went in: `WorkSites`, `Jobs`
(LakesideYards $470, 320 XP), `GuideRoute` and `NavigationController`.

**The path behind the warehouse:** 14 of 14 walks go through at full speed, with the usual body and the widest, along the
wall, along the fence, in by the gate and round the pallets. No grass stands on it.

**The trail from a jump, in Play, 12 trails each time at the Travel Center's east wall:**

| The player as the pin moves | The old trail | The new one |
|---|---|---|
| on the ground | 12 go round | 12 go round |
| held at a jump's height (7.0) | **none; all 12 through the partition, the shelves and the shower room** | 12 go round |
| held at a jump's top (9.4) | 6 go round, 6 start in the roof's lining | 12 go round |

The player was held at those heights by the test, not jumping by hand.

**One delivery along its own trail** (Grocery Delivery for Mrs. Henderson, on foot): 134 studs to Maple Market's counter,
114 to the house, nothing solid crossed, no hop, paid $45 and 20 XP.

**The times, less the walker's pauses:**

| Job | Measured | Counts as | Pay it has |
|---|---|---|---|
| `LakesideGrounds`, Level 13 | 164, 173, 182 and 192 s; 178 between them | **180: $375, 265 XP** | $405, 280 XP; **Julie approved the $375 and 265** (2026-12-29) |
| `LakesideYards`, Level 14 | 216, 218 and 220 s | 225 (217.5 to 232.5), just | $470, 320 XP: fits |
| `JunctionOfficeWindows`, Level 11 | 90 s; 88.5 with the three before | **90: $190, 150 XP** | $155, 130 XP; **Julie approved the $190 and 150** (2026-12-29) |
| `JunctionInside`, Level 13 | 186 s; 188 with the three before | on the line between 180 and 195 (187.5) | $375, 265 XP: stays (Julie, 2026-12-29) |

Both new pays are in Studio since turn 7 of the save after version 159 (2026-12-29), and played there: $190 and 150 XP, $375
and 265 XP.

The lawn has 276 patches of grass now, 330 before. (LAKESIDE_YARD_PATH.md says 313 and 368, my sum on paper: it left out the
tent canvas spread on the grass.)

**The Auto Service's bay 3 still pinches.** With the cart at x 238 a player walking out between the cart and the pickup sticks at
(240.2, -690.5), between the pickup's tail and the pier beside the door: 1.87 studs, and a body is 2 wide. Out by the
other side of the pickup is as narrow. 6 of 8 walks stuck with the usual body and 5 of 8 with the widest; walks close along
the cart got through. Nobody is shut in: the way out through bay 4 is open. The gold trail leads through the pinch.
With the pickup 0.6 further in, tried in Play only, all 8 walks got through at once with the widest body (the pickup has 1.4
to the wall in front of it).
The cart and the pickup stood where they were then. **Later the same day Executive Development moved the pickup the 0.6 further in**
(main 5907173, for the save after version 159): in Play, 4 of 4 straight walks stuck at the old place and none of 8 at the new one.

## QA's second part, and the trail from a jump (Gameplay, 2026-12-28, late)

QA has now played items 1, 2, 5 and 6 of the table above, and every job can be finished and pays
(VERSION_158_SECOND_PART_QA.md). Two finds:

**1. The Travel Center's trail through its wall: found and fixed.** (In Studio and on main since 2026-12-29, "The Lakeside
turn" above.)

- **Why:** tight against a wall (the player's middle 0.4 to 0.6 from it), Studio's search finds no route. The guide then
  looks for a place a step away, but only as far down as 6 studs. In a jump the ground was out of its reach, so it
  drew a straight line. It kept that line until the player was 25 studs away.
- **It can happen at any wall:** a player wipes the last patch in a jump, and the pin moves on. Auto-jump makes it
  likelier on a phone.
- **The fix:** the search starts from the ground below the player (on foot only), and a straight line close to the job is
  looked at again after 4 studs, four times at most.
- **Tried on the real wall,** the planning code only, in Edit without changing anything: 60 places along it, from
  standing to the top of a jump. Before: 34 straight lines, 6 part of the way, 20 whole. Now: 60 whole.
- I didn't see QA's walker jump. But the line drawn from that wall in a jump goes through the same wall, safe,
  partition and cartons as QA's.

**2. "Finish job" at 4 of 10: as Julie approved it, nothing changed.** The button comes at 85% of the glass; the card
counts windows with no patch left. QA's tester left a few patches on six windows, so both were right.

**Since 2026-12-29 the card shows both numbers there** (Julie: "C, both numbers"; Department 12, main e6ac4f9, for the save after
version 159). Windows count until the button shows. From then on, the step's line gives the percentage the button goes by ("85%"), and
the line under it says "4 of 10 windows clean · 100% earns a bigger tip". The slim bar on phones has only the percentage beside its
button; a tap opens the card. The 85%, the pay and the tips are as they were, and the last pieces of a sweep or litter still count down
beside the button.

## What's built (2026-12-28)

**Built** (branch `gameplay/window-routes`):
- **The pin** is on every window step, every sweep of a floor and all litter out of doors, from the start of
  the step (`Util/WorkRoute`). It's the guide made for Level 15's jobs, now for all of them, Maplewood's too.
- **The windows:** round the building from the closest one **on foot**, found the way the gold trail is, and
  the wipe comes back the same way. On World's own window positions, at all 14 buildings, the way round is the
  shortest there is from that first window.
- **One window is what a player sees as one.** A shop window and the pane over it count as one, and so do the
  three rows of glass in each of the Spa's bay doors. So the Spa's card says 7 windows; it has 13 panes.
- **The counts** go with the progress: `count = { windows = 10, done = 3 }`, or `{ left = 6 }` for the last ten
  pieces. Department 12 writes the words.
- **Lakeside's window** is in: 10 windows, 182 patches, World's own count.
- **The Copper Spoon's six** are in, with a pole a stud longer at that building only.
- **The Community Center's 8 front windows** and **Maple Market's two** are done whole, every time.
- **The four step swaps.**
- **The approved pay** at Lakeside and The Copper Spoon.

**What was to be checked in Studio** (done, above):
1. Walk Lakeside, the Travel Center, The Copper Spoon and Junction on the simulated phone: the first pin comes
   within two seconds of the step's start, and every window gets one.
2. Time the four jobs with windows added, and the four with steps swapped. The pay is set for 90, 105, 150 and
   135 seconds. Another 15-second step goes back to Julie before anything changes.
3. The Community Center and Maple Market: a whole front in one visit, two visits running.
4. A house in Maplewood: the pin on its windows, and none where a player can't get to.

What follows is the proposal as Julie read it.

Julie, after playing: "some of the sweep, window wash, garbage jobs are a little off. they are sometimes
confusing because you miss windows. especially lakeside rentals or it takes you all the way out of the
building to wash to windows and you could have started at the closest window and worked your way around
properly".

## The short answer

- **Lakeside is the worst, for two reasons.** The big window beside its front doors isn't in the job,
  though the ones round it are. And after the sweep the pin can send the player to a small window at the
  back of the building, past all the others.
- **Most of the time there is no pin on the next window.** On the five Level 11 window jobs, there's none
  until 85% is washed. On the nine Level 11 litter jobs, there's never one at all.
- **The fix:** a pin on the next window from the start, one way round the building, "3 of 10 windows" on
  the card, and a pin that never lets a small piece get left behind.
- **It saves about 6 seconds at most on any job.** So pay stays, except at Lakeside and The Copper Spoon,
  where washing the missing windows adds about 20 seconds. Those would go up with the time.

How this was checked: all 58 jobs with windows, sweeps or litter from Level 11 up. The windows come from
World's builders, walked on a map of each building. At 11 of the 15 buildings the windows and patches match
World's own count exactly. The other four are Junction, The Copper Spoon, the Academy and Town Hall, and
their numbers are less sure. It's worked out, not played: Studio has to confirm it.

## What goes wrong today

1. **The pin is off nearly all the time.** It comes on only when the next dirt is more than 24 studs away
   or on the far side of a wall. At Lakeside that leaves 11 of the 17 moves between windows with no pin.
2. **"Closest" is measured through the walls.** From the staging lanes at Lakeside, the closest window in a
   straight line is a small one at the back. On foot it's the farthest: 153 to 183 studs, with every
   other window on the way. The right first window is 91 to 107 studs away.
3. **Some windows that look the same aren't in the job.** See the list further down.
4. **The card counts patches, not windows.** "85%" doesn't say that one whole window is still dirty round
   the corner. Going back for it can be a walk of 100 studs.
5. **Lone pieces get left behind.** Always taking the nearest dust or litter leaves single pieces all over
   the floor. The last 15% of the pieces then take about a fifth of all the walking.

## The fix, in the five points asked for

**1. A route round the building**
- The windows are put in order round the building, one after the next.
- The first is the closest **on foot**, through the doors, planned the way the gold trail is.
- If the closest is in the middle of the row, the pin takes the short end first, then goes round the rest
  in one direction. That's one turn at most.
- Every window job goes round twice: once to wash, once to wipe dry. The wipe starts at the last window
  washed and comes back the same way, so it ends near the door.

**2. The pin and the card**
- The pin is on the next window from the first moment, named "Next window".
- The card says "3 of 10 windows" in place of the percentage. The bar under it stays. (Since 2026-12-29: until the button to move on
  shows, then the percentage, with the windows on the card's second line.)
- A window skipped is where the pin goes next, before the job moves on by itself.
- The button to move on at 85% stays as it is, and the pin stays until it's pressed.

**3. The order of the steps**
- Sweeping first and windows after is right: the sweep ends at the door, and the windows start there.
- Four jobs have two outside steps the wrong way round. Swapping them saves 3 to 6 seconds each:

| Job | Today | Better | Saves |
|---|---|---|---|
| Collision & Recovery, Level 14 | litter in both lots, then the apron | the apron by the windows, then the lots | 6 s |
| Auto Service, Level 14 | the rear lot, then the front apron | the front apron, then the rear lot | 5 s |
| Commercial Motors, Level 14 | the display row, then the apron | the apron, then the display row | 3 s |
| Truck stop grounds, Level 13 | bays 1 to 4, then 5 to 7 | bays 5 to 7 (closer), then 1 to 4 | 3 s |

**4. Sweeps and litter**
- The pin works outdoors too, on every litter job, and comes on when nothing is within 10 studs (24 today).
- It goes to a lone piece nearby before a pile farther on. On paper that takes 7% off the walking on all
  floors and lots together, and a third off the walking for the last few pieces.
- Sweeping strip by strip from one end was tried too: on a typical floor it's 18% **longer**, so it isn't
  proposed.
- The last 10 pieces: the pin stays on the nearest, and the card says "6 pieces left".

**5. Lakeside's window under the marquee: it can be washed**
- It's the left one of the two big front windows, x −283 to −269, 54 patches. World's own count has it in
  reach (10 windows, 182 patches; the job has 9 and 128).
- The job drops it because it looks for open sky within 7.5 studs of the glass, and every place it looks
  from is under the marquee. The right-hand window passes only because it sticks out 3 studs past the
  marquee's edge.
- The fix is one line telling the job which side of that window is outside. Nothing in the building
  changes. World to confirm that nothing stands in front of it.

**Free choice stays.** Any window, in any order. If a player goes to another window, the pin moves on from
there and comes back for the ones left.

## Windows that look washable and aren't in the job

| Place | Which | Why | Proposed |
|---|---|---|---|
| Lakeside | the big front window left of the doors | the marquee hides the sky | wash it |
| The Copper Spoon | three of the six matching kitchen windows on Commerce Way | they're about a stud over the 12-stud limit; the other three pass, probably from the raised herb strip in front of them | wash all six |
| Town Hall | the east one of three low front windows | it stands in the boxwood bed | leave it; the card says "1 of 2" |
| Commercial Motors, Economy Motors | one small window at the back of each | left out on purpose, a long walk | leave them |
| The Academy | the north and west sides | left out on purpose, front only | leave them |

The Copper Spoon's three are worked out from the patch counts, which add up only one way. Which three they
are has to be looked at in Studio.

## Every job, worst first

**Windows** (the walk is for both rounds, in studs; about 16 studs take a second)

| | Place and jobs | Windows, sides | What's off | Walk today → route |
|---|---|---|---|---|
| 1 | **Lakeside**: `LakesideSweep`, `LakesideInside` | 9 of 10, 3 sides | a front window missing; the first pin can go to the back | 283–387 → 283–311 |
| 2 | **Travel Center**: `TravelCenterWindows`, `TravelCenterInside` | 10, all 4 sides | the longest way round; no pin until 85% in the first | 387 → 385 |
| 3 | **The Copper Spoon**: `CopperSpoonSweep`, `CopperSpoonInside` | 9 of 12, 2 sides | three of six matching windows missing | to be walked in Studio |
| 4 | **Junction**: `JunctionOfficeWindows`, `JunctionInside` | about 14, 2 sides | no pin in the first; goes east, back west, then round the corner; the drivers' window is off by itself | 235 → 201 |
| 5 | **Auto Service**: `AutoServiceInside`, `AutoServiceCare` | 5, 3 sides | two pairs on opposite sides of the building | 343 → 343 |
| 6 | **Produce**: `ProduceWindows`, `ProduceInside` | 8, 2 sides | no pin in the first; the one round the corner is easy to miss | 201 → 181 |
| 7 | **Auto Spa**: `SpaWindows`, `SpaInside` | 13, 2 sides | no pin in the first; the small high one on the north side is easy to miss | 181 → 181 |
| 8 | **Harvest Foods**: `StorefrontWindows`, `HarvestInside` | 5, 2 sides | no pin in the first | 139 → 139 |
| 9 | **Star Laundry**: `StarLaundrySweep`, `StarLaundryInside` | 6, 3 sides | the one on the north side is easy to miss | 168 → 168 |
| 10 | **Commercial Motors**: `CommercialMotorsInside`, `CommercialMotorsCare` | 5, 2 sides | walks past its own windows twice | 164 → 136 |
| 11 | **Town Hall**: `TownHallPorticoWash`, `TownHallInside` | 2, 1 side | the third one looks the same | short |
| 12 | **Collision**, **Economy**, **Brightwater**, **the Academy** (8 jobs) | 5, 4, 5, 3; 1 or 2 sides | only the missing pin and count | 0 to 11 shorter |

**Sweeps and litter** (how far the last 15% of the pieces make a player walk, before parked vehicles)

| | Jobs | Last pieces, today → with the new pin |
|---|---|---|
| 1 | Litter at Level 11, **no pin at all**: `TruckParkingCleanupA` and `B`, `JunctionRearLaneCleanup` (175 studs long), `JunctionTruckCourtCleanup`, `SawyerStaffLotCleanup`, `SawyerCarParkCleanup`, `HarvestLotCleanup`, `ProduceLotCleanup`, `YardCleanup` (155 studs long) | the truck parking 206 → 138; the rear lane 147 → 98 |
| 2 | The big floors: `ProduceRackSweep`, `ProduceInside`, `StarLaundrySweep`, `StarLaundryInside`, `SawyerStoreSweep`, `SawyerInside`, `WarehouseSweep`, `JunctionInside`, `TownHallSweep`, `TownHallInside`, `HarvestAisleSweep` | the racks 189 → 112; Star Laundry 155 → 112; Sawyer's 133 → 71 |
| 3 | Litter as a later step (the pin works, from 24 studs): the inside jobs' and the Level 14 jobs' lots, `TravelCenterGrounds`, the event lawns, `SouthGreen`, `SouthGreenLake` | Lakeside's yard 123 → 90 |
| 4 | All the other sweeps, on smaller floors | under 100 today |

## Time and pay

- **All the others:** 0 to 6 seconds shorter. Pay goes by the nearest 15 seconds, so nothing changes unless
  Studio's timing says otherwise. If it does, old and new times come back for Julie.
- **The two with windows added** take longer, so they'd pay more:

| Job | Today | With every window (to be timed in Studio) |
|---|---|---|
| `LakesideSweep`, Level 12 | 78 s; $155, 130 XP | about 90 s; $190, 150 XP |
| `LakesideInside`, Level 13 | 130 s; $280, 205 XP | about 145 s; $315, 225 XP |
| `CopperSpoonSweep`, Level 12 | 80 s; $155, 130 XP | about 100 s; $220, 165 XP |
| `CopperSpoonInside`, Level 13 | 120 s; $250, 185 XP | about 140 s; $280, 205 XP |

These are the approved framework's prices for those times.

## Building it

1. **The route, the pin and the last pieces** (Gameplay): the order round each building in
   `Config/Windows`, tested outside Studio on every building; the server picks the first window on foot
   and the next one after; litter and sweeps get the lone-piece rule. It leads the way the put-away fix
   does (docs/gameplay/STOCKING_FIX.md).
2. **"3 of 10 windows" and "6 pieces left"** (Dept 12): the job card and the slim bar. The server sends the
   counts with the progress it sends already.
3. **The four step swaps, Lakeside's window and The Copper Spoon's** (Gameplay): settings only.
4. **In Studio:** walk Lakeside, the Travel Center, The Copper Spoon and Junction on the simulated phone,
   then time every job whose steps or windows changed.

Maplewood's window and litter jobs run on the same code. The pin would work there too, with no change to
their pay or places. That's in step 1's tests.

## To decide

1. Build this for the version after the coming save?
2. The Copper Spoon: all six kitchen windows (recommended), or none of them?
