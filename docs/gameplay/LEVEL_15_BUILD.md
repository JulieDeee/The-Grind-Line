# Level 15: where the build stands

*(Gameplay Development, 2026-12-28, overnight. The plan Julie approved is `LEVEL_15_IDEAS.md`. The 31 modules went into Studio on 2026-12-28 at 04:41 to 05:55, switched off, on top of version 152.
**Switched on 2026-12-31 in version 170**, with rowing, on Julie's word; Julie published it at 09:10 that day. The helper stays off.)*

## Built

| Job | Who | Pay | XP | Takes the place of |
|---|---|---|---|---|
| Club Plaza Care: leaves and litter | Ms. Tran | $155 | 130 | nothing |
| Town Hall Care: the lawn, the leaves, all 20 ground floor windows | Mrs. Bennett | $470 | 320 | the Town Hall lawn |
| Big Neighborhood Walk: four dogs, with Skip | Mrs. Chen, Ms. Vasquez | $470 | 320 | the Neighborhood Walk |
| Fleet Wash Route: six stops, with an 18-wheeler | Mr. Delgado | $375 | 265 | the five-stop route |
| **Willow Crescent**, nine front yards in three stops | Mr. Langford | $315, $250, $280: **$845** | 615 | a whole property |
| **Maplewood's front yards**, eight in two stops | Mr. Collins | $440, $440: **$880** | 490 | a whole property |
| **Linden Court Apartments**, the grounds in three stops | Mr. Langford | $315, $250, $220: **$785** | 575 | a whole property |
| **Linden Court Townhomes**, the lawn and 14 gardens in two stops | Mr. Langford | $155, $250: **$405** | 315 | a whole property |

**The pay is Julie's of 2026-12-28** ("yes to all", `docs/world/APPROVALS_2026-12-28.md`): the four single jobs by their measured times. The whole
properties keep their pay and get leaves and windows, until each stop's time fits it (`WHOLE_PROPERTIES_SERVER.md` "What a stop is"). **All of it is
on main and in Studio, switched off, and every stop is timed twice and fits (2026-12-29, "All the rest" below).**

**With them:**
- **The window, sweep and litter guide, from the start:** one window after another round the building, single leaves before the piles, and the
  windows counted ("7 of 20"). Town Hall's pole is longer, for that job only.
- **Whole properties:** one call for all of it. The next stop starts by itself. "Carry on later" is free, and level-ups, messages and
  invitations come between stops. They ring about 1 call in 10, or 2 in 10 for a player with Landscaping Level 8 who says yes.
- **Mr. Langford:** his call, his message with the way there, and the button at his desk. His figure can be added later without changing any of it.
- **The six approved lines** about a company, one at a time.
- **6,500 XP from Level 14 to 15,** and 90% Westbridge calls. Both come with the switch.

- **The two big lawns** (branch `gameplay/level15-lawns`, 2026-12-28), as approved:
  - **Bandstand Lawns** (Ms. Tran): both lawns beside the bandstand, 988 marks; its floor swept; the litter all the way round the gravel path. The path is
    the event lawns' too, so while one player works there, no other gets a job on the same path.
  - **Community Center Grounds** (Mr. Collins): the grounds' litter; the front and north lawns, 696 marks; all four flower beds; then the leaves off the
    forecourt and the walk beside it. The flowers an older garden job left
    there go when this one starts, so nobody pulls weeds from between them.

## Opening Level 15

*(Gameplay, 2026-12-31. **Only on Julie's word**, at a turn Executive Development names. Everything Level 15 needs is in version 166 already, and QA played
it there with the switches on: `LEVEL_15_ON_QA.md`. Opening it changes two words in two scripts.)*

*(**Done, 2026-12-31.** Julie: "Yes, open it" (`docs/world/APPROVALS_2026-12-31.md`). Saved at 04:28 as **version 170**, for Julie to publish; the way back is version 168.
One Play before the save, on the simulated iPhone 17 Pro with a new Studio save: "Opens at Level 15" on the deck at Level 14, Level 15 at exactly 6,500 XP, its card with the
rowing line, then the Row button and a boat out on the water, and no game errors.)*

**Best in a save of its own:** the save before it holds everything else that's ready. Going back to that one then takes back Level 15 and nothing more.

### 1. In Studio

| Script | The line | Before | After |
|---|---|---|---|
| `ReplicatedStorage.Shared.Config.Levels` | `Levels.LEVEL_15 = false` to `true` | 6596 / 2143036722 | **6595 / 1262225205** |
| `ReplicatedStorage.Shared.Config.Boats` | `Boats.OPEN = false` to `true` | 8051 / 223592529 | **8050 / 938720006** |
| `ReplicatedStorage.Shared.Config.Helper` | **not touched:** `Helper.OPEN` stays `false` | 2192 / 1669363114 | the same |

- **Change the one line in Studio's own Levels. Never copy main's file in:** Studio's leaves out the home-buying switch on purpose. If home buying's scripts have
  gone in by then, Studio's is main's: 6920 / 357747077 before, 6919 / 1612330691 after.
- If a "before" sum doesn't match, stop and find out why first.

1. In Edit, change both lines with `ScriptEditorService:UpdateSourceAsync`, and read all three sums back.
2. One short Play. On the server and on the player's side: `Levels.MAX_LEVEL` is 15, `Rowing.open()` and `Properties.open()` are true, `Helper.open()` is false.
   Take a new save to Level 14 and add XP to reach 15. The card is Level 15's (a new Studio save shows the Maplewood one first), the deck has its Row button, and the
   console has no errors. Stop, and read the three sums again.
3. The save, by whoever Executive Development names. Julie publishes.

### 2. On main, once the save is made

One commit, three lines. Until the save is made main keeps both switches off, so nobody copies an open Level 15 into Studio by accident.

| File | The line |
|---|---|
| `src/shared/Config/Levels.luau` | `Levels.LEVEL_15 = true` |
| `src/shared/Config/Boats.luau` | `Boats.OPEN = true` |
| `tests/level15open.luau` | `local OPEN = true` |

**That's the only test that changes.** With all three lines changed, all 840 tests pass, as they do today with all three off (both run 2026-12-31). Two others used to
depend on the switches and no longer do: the helper's, and the Community app's, which counted rowing's medals twice. The comments that say "off" can follow in a later
commit: a comment changes a script's sum too, and Studio's would no longer match.

### 3. What a player at Level 14 sees the first time they join

Played on the game's own server code, outside Roblox: a save that went from Level 1 to 14 on today's version, with every card seen (`tests/level15open.luau`).

- **With 6,500 XP or more saved up since Level 14:** they're Level 15 at once. The XP over that is kept, and no XP or money is given or taken.
  - **One card:** "LEVEL UP!", Level 15, with one line, "Rowing on Commons Lake". It comes once, and the Maplewood Professional card doesn't come again.
  - A badge on Community in the phone.
  - **Ms. Tran's message** about the boats: after two quiet minutes at the earliest, after any introductions still due, and at least an hour after the last message of
    that kind.
  - **Mr. Langford calls** in place of one of the first three calls. If the player is driving or riding both times he tries, it comes as a message instead.
  - Six new jobs and four whole properties. Three older jobs stop calling, because a bigger one takes their place: Town Hall Lawn, Neighborhood Dog Walk and
    the five-stop Fleet Wash Route. Nine calls in ten come from Westbridge.
  - The Row button on the deck.
- **With less:** they stay at Level 14. The bar counts what they've saved toward 6,500, where it said MAX. No card. At 6,500 all of the above comes.
- **A card they never closed** joins the new one: one card with everything on it.
- Nobody is offered a helper. A tester can still try one for free ("Test saves", "Trial helper").

### 4. If something goes wrong

- **Before Julie publishes:** put both lines back to `false`, check the "before" sums, and save again. No player has seen any of it.
- **After, the quickest:** Julie publishes the version saved just before it, from the place's version history. That's why the opening is best in a save of its own.
- **After, with newer work to keep:** both lines back to `false` in Studio, save, publish, and the three lines on main.
- **Only rowing is wrong:** `Boats.OPEN` alone back to `false`. Level 15 stays open without the boats, and every other test passes that way. In
  `tests/level15open.luau`, the line that checks Boats has to expect `false`. (`Boats.OPEN` alone on does nothing: rowing needs Level 15.)

**What going back does to a save** (tested too): nothing is lost. The save's format doesn't change, so either version reads it.

- The player is Level 14 again, with every XP point and dollar they earned.
- Their rows, rowing points and medals, and a whole property they'd begun with its finished stops, stay in the save, out of sight. All of it carries on when Level 15 opens
  again.
- Ms. Tran's message stays in Messages. Its directions still lead to the deck, where there's no Row button then.
- When it opens again, the Level 15 card comes once more, without the rowing line.

### The Maplewood Professional card that came twice (QA's finding 5)

**A player who has seen and closed the Level 10 card can't get it again**, at Level 15 or any other. The save remembers it from the moment it's due, and only the
testers' "ClearUnlocks" and "Reset" forget it. Checked in 400 random lives on the real code, from Level 1 through opening day, with calls ringing, leaving and rejoining: it came
back 0 times.

**What QA saw takes ClearUnlocks and one small fault, in `UnlockService` (Gameplay's), not in Department 12's `UnlockController`.** While a call is ringing, the server holds a
newer card back. If the player closes the older card just then, the server doesn't tick it off, because it's waiting for the newer one to be seen. So the closed card comes
again with the next one. Replayed with QA's own steps: with a call ringing, the Maplewood card with only its own part (the phone); without one, the short
Level 15 card (the tablet), 12 times out of 12 each. (Whether a call was ringing on QA's phone just then isn't known: calls were on, and nothing QA kept shows it either way.)

**A real player can meet that fault too, but not through Level 15 opening.** They'd have to gain a level, or something new, while a card is still up and a call is ringing, and
then close the card. They'd see that card once more, with the new lines added. Nothing is lost or paid twice.

**Fixed for the save after version 170 (Gameplay, 2026-12-31).** `shown` in `UnlockService` now ticks off the lines the closed card had and keeps the newer ones for a card of
their own, from the level the closed one told of. The save's format is the same. `tests/unlockcards.luau` has four tests; three of them fail on the old code. In Studio, the Maplewood
card closed while a call rang was done at once, and after the call one card came with only Levels 11 to 13's things.

**And the Certification Office's button (QA, version 166's round; `CareerService`):** its desk's "Get certified" now reaches 5.5, not 8. At 8 it showed in place of the side
door's Open everywhere inside but the doorway itself. Tried on the simulated iPhone 17 Pro: all 81 spots and facings along the desk's front show the desk's; in front of the door,
Open shows from about 6 studs away. Only along the desk's very end, over 5 studs from the door, does the desk's still come first. The Training Center has no side door, so its desk keeps 8.

## Tested on disk

- Every pay and XP figure follows the framework and matches the plan.
- Town Hall's 20 windows, the walk's routes, and both whole properties were played through on the game's own server code, outside Roblox. That
  includes putting a stop aside, coming back after leaving, quitting, four players at once, and somebody already mowing a yard.
- The game's own call picker, thousands of calls at Level 15.
- All 709 tests pass with the switch off and with it on.
- A fresh review of the whole properties found ten faults, none of them about pay. All ten are fixed, and one test plays each of them. The two that
  would have shown with the switch off: Shopping listed Level 15's jobs under the mowers, and bikes couldn't park at 3 to 9 Willow Crescent.

## Timed in Studio (2026-12-28)

A test player played every job along its guide, with the standard tools, and finished and was paid for each one. **Julie chose the
framework's pay for the four single jobs and for Town Hall's lawn (2026-12-28).** "By the framework" is $125 a minute and 70 XP a minute, plus 10%, for the measured time to
the nearest 15 seconds. Maplewood's XP is lower, by its own rule.

| Job | Planned | Measured | The plan's pay, XP | By the framework |
|---|---|---|---|---|
| Club Plaza Care | 120 s | **78 and 80 s** (224 leaves, 107 pieces of litter) | $250, 185 | $155, 130 |
| Town Hall Care | 285 s | **231 s** | $595, 400 | $470, 320 |
| Big Neighborhood Walk | 240 s | **218 and 215 s** (222 and 217 before Skip joined ahead of Duke) | $500, 340 | $470, 320; see below |
| Fleet Wash Route, six stops | 195 s | **182 s** | $405, 280 | $375, 265 |
| Willow Crescent 1 to 3 | 150 s | **88 s** (802 marks) | $315, 225 | $190, 150 |
| Willow Crescent 4 to 6 | 120 s | **71 s** (611) | $250, 185 | $155, 130 |
| Willow Crescent 7 to 9 | 135 s | **78 s** (632) | $280, 205 | $155, 130 |
| *All of Willow Crescent* | *405 s* | *237 s* | *$845, 615* | *$500, 410* |
| Maplewood: Oak Lane | 210 s | **146 s** (1,275) | $440, 245 | $315, 180 |
| Maplewood: Birch Court | 210 s | **151 s** (1,276) | $440, 245 | $315, 180 |
| *All of Maplewood's yards* | *420 s* | *296 s* | *$880, 490* | *$630, 360* |

- **Why the yards are so much quicker:** the marks were counted right, but a mower clears about nine a second and the plan reckoned with five or six.
- **The Big Neighborhood Walk's new order takes 217.7 s (Mrs. Chen's) and 215.0 s (Ms. Vasquez's, twice the same).** 217.5 s is the line between two
  steps, so one caller's is still 225 s and the other's, and the average, is 210 s, for which the framework says $440 and 300 XP. **It stays at Julie's
  $470 and 320** (Executive Development, 2026-12-28: one caller's is still 225 s, and the average misses the line by a second). The few seconds saved
  are the ones it spent caught on the gate pier.
- **The test player wastes no steps,** so a person takes longer. The jobs before these were priced on times measured the same way, though, so the
  last column is the one that keeps these level with them.
- **Both columns pay more than what the job replaces:** Town Hall's lawn is $155 now, and the five-stop route is $345.
- **Town Hall's lawn, live at $440 and 275 XP, takes 73 s.** Julie approved the framework's $155 and 115 (2026-12-28); it goes in with version 155.
  Its skill points are as they were (175 Landscaping). Town Hall Care takes its place at Level 15.
- **Slips of the test player's own:** about 50 s at Town Hall's ramp the first time (314 s; it cut corners, and the times above are the clean
  ones), 12 s there with the tallest character (243 s), and about 15 s waiting on the six-stop route, which is still in its 182 s.

## All the rest, timed in Studio (2026-12-29)

A test player played every remaining Level 15 job from the call to the pay, following the gold trail with the standard tools, at least twice in its
final form. All of them finished and paid what's approved. **Every one fits its approved time, so no pay or XP changes.** Where a job was too short
or too long, its work was changed, not its pay.

**These times replace the ones first written here, which were too kind.** Those took real walks out of the clock as "lost" seconds, and counted the
eight seconds before a stop's work begins. A time now runs from the first mark to the last, and leaves out only the seconds the test player stood
still with nothing done, through its own fault. The jobs were fitted again to that.

| Job | Approved | Its times now | Changed on 2026-12-29 |
|---|---|---|---|
| Willow Crescent 1 to 3 | 150 s | **147 and 151 s** | fewer leaves |
| Willow Crescent 4 to 6 | 120 s | **118 and 113 s** | fewer leaves, a cut 2.05 wide for 1.9 |
| Willow Crescent 7 to 9 | 135 s | **136 and 131 s** | fewer leaves, the same wider cut |
| Maplewood: Oak Lane | 210 s | **207, 206 and 217 s** | fewer leaves |
| Maplewood: Birch Court | 210 s | **204 and 215 s**; 196 to 217 s in three more, with the player caught at number 7 | fewer leaves, the wider cut, fewer patches on the windows |
| Linden Court Apartments: Courtyard | 150 s | **146 and 146 s** | leaves a little closer together |
| Linden Court Apartments: Flower Beds | 120 s | **113 and 125 s** | nothing |
| Linden Court Apartments: Parking | 105 s | **100 and 100 s** | litter closer together |
| Townhomes: Long Lawn | 75 s | **79 and 71 s** | fewer leaves, wider mowing |
| Townhomes: 14 front gardens | 120 s | **124 and 122 s**; 130 s when the player strayed between the rows | a third weed in each garden |
| Bandstand Lawns | 180 s | **177 and 178 s** | the litter closer together, a second row behind the bandstand |
| Community Center Grounds | 225 s | **227 and 231 s** | the beds at a gardener's pace, more leaves and litter |
| Lobby and Front Windows | 180 s | **176 and 170 s** | see "Faults found"; a closer wipe, a fuller sweep |
| Garden Party | 90 s | **90 and 90 s** | 16 chairs, not eight |

**The six gardens of Levels 13 and 14, for the save after this one:**

| Job | Approved | Its times | Changed |
|---|---|---|---|
| Herb Garden Care | 90 s | **90 s** | more weeds |
| Commons Flower Beds | 135 s | **140 s** | more weeds |
| Dealership Gardens | 105 s | **103 s** | more weeds |
| Welcome Sign Garden | 120 s | **121 s** | more to water and to weed |
| Commerce Way Beds | 105 s | **110 and 112 s** | more weeds |
| Creek Trail Leaves | 120 s | **118 s** | leaves and litter along more of the trail, 55 flowers to water |

- **A lawn's time follows its size and the width of the cut.** Marks farther apart made it slower: a pass caught fewer rows. A cut 2.05 wide for 1.9
  takes 10 to 15% off.
- **Litter on a path 4 wide lies in one row down to 2.67 apart, and in two below that.** At 2.45 the bandstand took 255 s.
- **Mrs. Bennett's line** says sixteen chairs now: "We're giving a garden party under the trees on our lawn. Ten high tables, flowers on each, and
  sixteen chairs in the shade, please." It said "and a few chairs in the shade".
- **Event Setup, live, was played too: 240.1 s of its 240.** The 95 s in the list below was worked out for an older version. Its $500 stands, so
  its move to Level 14 (approved 2026-12-29) needs no new price. Dry Goods Run, Shop Parcels and Market Restock were
  timed on 2026-12-30 (`JOB_MOVES_2026-12-29.md`).
- **The restrooms and counters, live, take what they did:** Truck Stop Cleaning 94.4 s, for 94.5 on 2026-12-25, with the new code and the switch off.

**Mr. Langford's first call, played through by hand (2026-12-29).** It came by itself as the next call at Level 15. "Visit him" drew the trail to
Fernway and up the stairs to his desk, 12 s from the street and no hop. His figure sits there. The button opens his card with Willow Crescent's three
stops, $315, $250 and $280, $845 in all. "Take it" starts the nearest stop. "Carry on later" says "The rest waits on your phone", costs nothing, and
calls come again. "Carry on", at the top of the Phone app, starts it again. At his desk during a job he says "You have a job under way. Come back
when it's done".

**Faults found, and mended**
- **A desk's own front hid the far half of its top,** so a player at a desk couldn't wipe it. A desk, a bench or a chair is looked at from over it now.
- **Half of one computer desk in the test room couldn't be reached.** The test desk stands in front of it. The test player could only wipe it from
  outside, through the window. A corner of that desk's chair is inside the test desk too. The game now asks for a wipe only where there's somewhere
  to stand, with nothing solid between.
- **Ten of Birch Court's 14 windows were just out of the pole's reach** from where the guide stands the player.
- **The Community Center's beds:** at walking speed a player ran ahead of what the server takes, and marks came back.
- **The gold trail led straight at a porch's railing.** Roblox's route finder doesn't see a railing that thin, solid or not. The trail knows twelve
  porches now (`Config/Porches`): Willow Crescent's nine and Maplewood's three with a railing, 7 Birch Ct, 12 and 18 Oak Ln. It goes up the steps to
  a porch's windows, along the porch between the wall and the columns, and round a porch it only has to pass. Nothing on the map changed. **This is
  on at every level, not only 15.**

- **And the trail into a house (QA, 2026-12-30).** At 12 Oak Ln the trail to Mr. Alvarez's House Cleaning was led round the porch to the outside of
  the front wall. The rule took the house to be as wide as its porch, and his living room begins 0.35 past the porch's end. Each design has its own
  side walls now. Played from three starts, with the door open and shut, and at 7 Birch Ct from two: in by the front door every time.

**Not mended, and not mine**
- **The doorway between the Community Center's test room and its lobby** (x 67.7 to 72.3, z -100 to -102) is open, and a player walks through it, but
  the route finder takes it for closed and leads 125 studs round outside. `CenterBlock/Building/SideWallB/Siding` is the piece it reads as in the way.
  With that opened the way is 10 studs, and the lobby job about 8 s shorter, which still fits.

**Not looked at:** any of these on a phone, and any of them with two players. The trail's last fix (past one end of a porch it keeps along it, not out to
the lawn and back) came after these runs. Birch Court was played once with it: finished, paid, 222 s from the first mark to the last, with no clock on
the seconds stood still. Willow Crescent and Oak Lane weren't played again with it; the tests cover all twelve porches.

### The live mowing jobs (2026-12-28, by reading only)

**Town Hall's lawn is the only one that pays far more than its time.** Corrected here: it had been timed before, 64 s on 2026-12-20, when it was
still mown in three strips. It kept the 210 s and $440 of the plan.

| Job | Level | Pay, XP today | Priced on | Measured | By the framework |
|---|---|---|---|---|---|
| Town Hall Lawn | 11 | **$440, 275** (to version 154) | 210 s, a guess | **73 s** (2026-12-28) | **$155, 115** |
| Corner Lawn Mowing, Travel Center | 11 | $250, 185 | 120 s | 114 s | the same |
| Event Lawn, West and East | 14 | $250, 185 each | 120 s | 124 and 119 s | the same |
| South Green and Lake Path | 14 | $250, 185 | 120 s | 121 s | the same |
| Star Laundry's yards | 14 | $470, 320 | 225 s | 220 s | the same |
| Lakeside's yards | 14 | $500, 340 (**$470, 320** once its fence moves; Julie, 2026-12-28) | 240 s (225) | 234 s, before the fence | the same |
| Willow Crescent 1 and 2, with the fence | 14 | $315, 225 each | 150 s | 152 and 147 s | the same |
| Lawn Mowing, Maplewood | 2 | $75, 35 | 90 s | 56 s (2026-12-20) | not used in Maplewood; it would be more |
| Grounds Mowing, the park | 7 | $225, 95 | 210 s | 168 s (2026-12-20) | not used in Maplewood; it would be more |

- The smaller versions these replaced at Levels 12 and 13 were timed too, and pay by the framework.
- Grounds Mowing also rings for Mr. Collins at the Community Center, about 696 marks. That one was never timed. It pays the same $225.
- **For Levels 16 and 17:** the planned lawns are reckoned at 4 to 6 marks a second in the park and on house yards. Today's yards went at 8 to 9. Time
  them before Julie sees a price.
- **Other work, not mowing:** eleven more live Westbridge jobs carry a time from 2026-12-20 that is well under what they pay for. Most of those times
  were worked out, not played, and some of the jobs have changed since, so none should be quoted before it's timed again. They are Event Setup, Shop
  Parcels, Market Restock, Dry Goods Run, Hartwell Restock, Catering Drop, Storefront Windows, Yard Cleanup, Warehouse Sweep, Produce Rack Sweep and
  Harvest Aisle Sweep.

### The big lawns, reckoned again (2026-12-28, on paper; the first two were timed on 2026-12-29, above)

The approved prices came from guesses at 4 to 6 marks a second. Today's lawns were timed at 8 to 10. So four of the five look shorter than their
prices, and the park may not be:

| Job | Level | Approved | Marks | Mowing at 8.5 a second | The rest | Reckoned | The framework says |
|---|---|---|---|---|---|---|---|
| Bandstand Lawns | 15 | 180 s, $375, 265 | 988 | 116 s, less on an open lawn | the floor 15 s, the path's litter 15 to 25 s | **about 150 s** | $315, 225 |
| Community Center Grounds | 15 | 225 s, $470, 260 | 696 | 82 s, more round the front beds | the four beds, 79 s when timed | **165 to 180 s** | $345 to $375, 200 to 215 |
| Trail Grounds | 16 | 195 s, $405, 280 | 1,084 | 128 s | the trail's litter, about 30 s | **about 165 s** | $345, 245 |
| The Green | 16 | 255 s, $530, 290 | 1,671 | 197 s | the footpath's litter, about 12 s | **about 210 s** | $440, 245 |
| Park Lawns and Loop | 17 | 225 s, $470, 260 | 826 | 97 s; its other lawn went at 4 a second in 2026-12-20's test | the loop's litter, about 20 s | **120 to 225 s** | time it first |

- **The Community Center's can't pay less than $400:** that's what Full Grounds Gardening pays for the beds alone.
- **Decided (Executive Development, 2026-12-28): the same way as the whole properties. They keep the approved pay and get more work,** until the
  measured time fits it. A figure that still doesn't fit goes back, old and new.
  - **Bandstand Lawns: built.** The litter goes all the way round the gravel path, 552 studs, about 166 pieces at the event lawns' own spacing. At those
    jobs' three a second that's about 55 s, for 21 before: **175 to 190 s** in all.
  - **Community Center Grounds: built.** Mr. Collins's own litter job first, before the mower, and his leaf job last, off the forecourt and the walk
    beside it. **About 210 to 225 s** in all. While it's on, nobody else gets those two jobs there.
  - **Trail Grounds and The Green: built** (branch `gameplay/level16-lawns`, World's edges of 2026-12-27). Each begins with the leaves under its trees,
    then the lawn, then its path's litter:
    - The trail: under its two maples and two oaks, about 35 s; mowing 128 s; the litter all along that stretch, about 30 s. **About 190 s** for 195.
    - The green: under its three trees, about 30 s; mowing 197 s; its footpath, about 15 s. **About 245 s** for 255.
    - They can't ring until Level 16 is built.
  - **Park Lawns and Loop:** timed first.
- **All of them stay switched off, and are timed in Studio before they open.** If the Bandstand's is off, the litter's spacing is what changes
  (`Config/Grounds`, `BandstandPath`).

### The Community Center's four mixes (2026-12-28, on paper; the first was timed on 2026-12-29, above)

On branch `gameplay/center-mixes`, with the approved names, order of work and figures. Each rings at its own level: the first waits for Level 15's
switch, the other three can't ring at all until their levels are built. Played from start to pay on the pretend server, with the builder's desks,
chairs, bench and windows.

| Job | Level | Approved | Wipes | Dust | The rest | Reckoned |
|---|---|---|---|---|---|---|
| Lobby and Front Windows | 15 | 180 s, $375, 215 | 186 | 54 | all 8 front windows, washed and dried, 44 s | **about 145 s** |
| Classroom and Forecourt | 16 | 150 s, $315, 180 | 210 | 40 | the bricks, 82 patches, 32 s | **about 135 s** |
| Test Room and Leaves | 17 | 135 s, $280, 165 | 102 | 28 | leaves about 30 s, 24 pieces of litter 14 s | **about 110 s** |
| Open House | 18 | 255 s, $530, 290 | 294 | 94 | the windows and the bricks | **about 240 s** |

- **The knob is how fine the wiping is, not the pay.** A wipe covers 0.8 of a stud, as at the truck stop. At 0.65 the first job comes to about 175 s.
  That's set after the first timing.
- **Only tops are wiped:** desks, chair seats and the bench, never round a computer.
- **One lock for each room:** the lobby is today's lobby sweep's, so the two are never out at once. The test room and the classroom have their own,
  and the windows, bricks, leaves and litter are the Center's own, as with today's jobs.
- **To look at in Studio:** the chairs and desks still stand where the builder put them; the classroom's two rows can be wiped from both sides (the way
  between them is 2 studs wide, so the cloth reaches 3 studs farther there); and the four times.

## Looked at in Studio

- **Switch off:** twelve older jobs give the same pay, XP and places as version 152. Spa Windows, the five-stop route and Town Hall's lawn were
  played through. No errors. QA then found five harmless `[JobService]` lines in the console at start (the front yards have no place while the
  switch is off, on purpose); my check had missed them. The fix is one line in JobService, for the save after this one.
- **Town Hall's windows:** all 20 done by a short and by the tallest character, without standing in a bed.
- **Mr. Langford:** he calls at the first free moment. From the street to his desk is 13 seconds, with no jumps. "Talk" brings his offer. The three
  stops follow each other, nearest first, and his thanks come about 45 seconds after the last.
- **Maplewood's yards:** Mr. Collins rang after nine ordinary calls. The second stop came by itself; "Later" cost nothing, and "Carry on" picked it up.
- **The 18-wheeler** stands square at Junction's dock, with room all the way round.
- **The forklift course (QA's find):** a run club's banner stays off during the course, Leave works at the first tap, and the banner comes back.
- **Not seen:** the "Talk" button on a phone. Studio's simulated phone draws no such button, for ordinary doors either. A real phone has to show it.

## Found while testing

- **Fixed for version 155: by 7 Linden Court the Big Neighborhood Walk's trail cut along the low garden wall,** and the test player caught on the
  gate pier. Skip is collected before Duke now. Walked three times in Studio (2026-12-28): the trail keeps to the middle of the walk from Duke's to the
  garden, with nothing solid within a stud of it, and nobody caught on anything.
- **Town Hall's records shelf (the map, already in version 152):** its file boxes stick out through the back wall, near x -161 to -184, beside two
  of the windows. For World or Interior Design.

## Waiting for Julie

*(2026-12-31. Department 12's pages, Mr. Langford's look, the four notices and the two big lawns are all approved and in the game.)*

1. **Landscaping Level 8 or 7** for the regular work. Built with 8, Julie's choice; it's one number.
2. **The helper:** the look, and the wording for hiring one. It has its own switch and doesn't hold Level 15.
