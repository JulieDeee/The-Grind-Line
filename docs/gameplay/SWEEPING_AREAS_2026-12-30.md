# Tight, crowded and dark floors in the sweeping jobs

*Gameplay, 2026-12-30, for Executive Development. Nothing in the game or in Studio has changed. Sections 1 to 2.1 were worked out on paper;
section 2.2 is the count in Studio, and where they differ, 2.2 is right.*

## The short list (2026-12-31, counted again in Studio's version 170, with Level 15's rooms)

**Both are done since: section 2.4 (2026-12-31).** What follows is how they were in the morning.

Two buildings are left to fix. The Community Center's lobby, test room and classroom (Level 15) are light and open: nothing under 3 wide, and four places of 4 to 5 in the
classroom. Star Laundry and Brightwater are done (2.3). Pictures: `captures/tight-floors-2026-12-31/` (not committed).

| Floor | What's wrong | Today | What would open it |
|---|---|---|---|
| **1. T&L Academy** (AcademyInside 13, AcademyCare 14); pictures 3, 4, 5 | the hallway on both floors, 2.6 wide between its walls; the black carpet; the upstairs desks, 3.6 apart | hallway: 8 of 11 places under 3 wide on each floor; upstairs desks: 17 of 43 under 5; carpet lightness 35, where the next darkest floor is 46 | T&L's drawing, already with Julie: classroom downstairs, break room upstairs, a lighter floor. **It takes desks, chairs and screens out, so it waits for Julie's yes** |
| **2. The Copper Spoon's dry store** (CopperSpoonSweep 12, CopperSpoonInside 13); pictures 1, 2 | two ways of 3.6 and 3.8 between tall shelves | 16 of 17 places under 5 wide, 3 of them under 3; 7 of the job's 49 marks lie there | **Either** the middle shelf comes out (one run, 1.4 wide and 11.6 long, with its stock): one way about 8.6 wide, and a shelf stays along each wall. **Or** nothing comes out and the dust stays out of that room |

- **Both of the Copper Spoon's ways are for Julie.** Taking the shelf out is furniture. Leaving the dust out moves 7 marks to the kitchen and the dining room, and both jobs are timed
  again; if a time doesn't fit its pay, both figures go to Executive Development first. My pick is to leave the dust out: nothing changes in how the place looks.
- **Everything else can stay.** The Travel Center's store (picture 6), Junction, Sawyer, Economy Motors, Commercial Motors, the Auto Spa, Threads and Town Hall have a few places
  of 3 to 5 wide each, in light rooms, and nobody has to squeeze.

**Why:** Julie found the T&L Academy's sweeping cramped, and couldn't see the floor "because it is black"
(`docs/world/APPROVALS_2026-12-30.md`, item 5). This is the same check for every other job with a broom or a vacuum. The game has
no mopping job; the nearest is Truck Stop Cleaning's restroom scrubbing.

**How it was worked out:**
- The areas are from `Config/Floors`, the walls and furniture from the builders in `tools/westbridge-build`.
- A script laid the dust out as the game does and measured how wide the way is at each place. It gives 61 marks for the Travel
  Center's store and lounge; I measured 60 in Studio earlier.
- The sizes of sofas, armchairs and dining sets are my estimates.
- Not worked out with furniture, only from their sizes and World's audits: Town Hall, Harvest Foods, Westbridge Produce's aisles,
  the body shop, Auto Service, the Main Street shops, the Community Center and the homes.
- Room light isn't counted.

## 1. Dark floors

**Only the Academy's carpet is too dark.** Lightness runs from 0 (black) to 100 (white). "Stands out" is how much darker the dust is
than the floor.

| Floor | Lightness | Today's dust stands out | Pale dust would |
|---|---|---|---|
| **The Academy's carpet: the briefing room, both classrooms** | **35** | **18** | **26** |
| The Copper Spoon's kitchen tiles, next darkest | 46 | 25 | 19 |
| Junction's green walks; the Travel Center's lounge | 52 | 28 | 15 |
| Warehouses (Produce, Harvest, Junction, Sawyer, Lakeside) | 53 to 56 | 29 to 30 | 14 to 15 |
| Every other swept floor | 57 to 90 | 31 to 50 | 13 or less |
| Homes, vacuumed (HouseCleaning 6, HomeCleaning 9): a softer dust | 65 | 22 | 8 |
| The bandstand, softer dust too (switched off) | 64 | 21 | 9 |

**One change could reach every job at once, but only as a rule:**
- All the floor dust is drawn in one place (`WorkController`, `makeDust`). There, a mark on a dark floor (under about 45) could use
  the game's pale furniture dust instead of today's dark dust. No new picture is needed.
- Today that would change the Academy's carpet and nothing else. It would also cover any dark floor built later.
- **Lighter marks everywhere would be a mistake.** On the pale floors (the dealers, Town Hall, the Auto Spa, the Travel Center's store,
  Maple Market) they would almost vanish.
- For the Academy's new floor: about RGB 145 grey or lighter. Today's dust then stands out by 33 or more, as in most other jobs.

## 2. Tight and crowded floors

Every job here is live. "Leave out" means no dust there. The marks would go to the open floor instead, by raising the step's
`coverage`, so the job keeps its number of marks. Each changed job is timed again.

| Where | Jobs (level) | What's tight | Marks there | What I'd do |
|---|---|---|---|---|
| **T&L Academy**, both floors | AcademyInside (13), AcademyCare (14) | the hallway, 2.6 wide and 27 long; break room ways under 5; desks fill two thirds of the forklift classroom | hallway: 4 of 77 downstairs, 4 of 60 upstairs | the new rooms. If they take a while: pale dust, and leave the hallway out |
| **The Copper Spoon**, dry store | CopperSpoonSweep (12), CopperSpoonInside (13) | two ways of 3.6 and 3.8 between tall shelves; half the floor is open | 7 of 49 | leave the dry store out |
| **Travel Center**, store | TravelCenterShopSweep (11), TruckStopCleaning (12), TravelCenterInside (14) | the way by the west wall's shelves, 3; between the two shelf runs, 4; both 12 long | 5 of 61 | leave both out |
| **Junction Freight**, sort floor | WarehouseSweep (11), JunctionInside (13) | the walk beside the sorter, 3 to 4 wide and 27 long; the walk between the belt and its rail, 2.6 wide and 13 long | 4 of 111 | leave both out |
| **Sawyer Lumber**, showroom | SawyerStoreSweep (11), SawyerInside (13) | the plumbing aisle, 3.8; beside checkout 2 and the rental counter, 2.4 | 5 of 122; 7 of 183 | leave them out; the other aisles (5 and more) stay |
| **Economy Motors**, sales floor | EconomyInside (13), EconomyCare (14) | behind the three sales desks, under 5, with chairs in it | 10 of 34 | leave it out |
| **Commercial Motors**, showroom | CommercialMotorsInside (13), CommercialMotorsCare (14) | under half the floor is open; 3.6 behind the desks | 4 of 13 | leave out behind the desks; the open floor just holds the 13 |
| **Precision Auto Spa**, bay 3 | SpaWindows (11), SpaInside (13) | round the parked sedan, 3 to 3.5 on three sides | 5 or fewer of 35 | leave those sides out |
| **Brightwater Linen** (Julie, 2026-12-30: below) | BrightwaterSweep (12), BrightwaterInside (13) | the way in, round the counter; between the staged lanes, 4.2 wide and 10 long | 3 of 95, all between the lanes | leave the lanes out |
| **Star Laundry** (Julie, 2026-12-30: below) | StarLaundrySweep (12), StarLaundryInside (13) | the folding tables and blue carts; between the dryers and the ironer, 4.1 wide and 27 long; between the sorting bins and the tables, 3.6 | about 20 of 102 today; 12 of 112 once the tables are moved | leave the dryers' aisle and the sorting bins' way out |

### 2.1 The two floors Julie has had opened (`APPROVALS_2026-12-30.md`, item 6)

World takes the furniture out (final places: main 0decf65a, on disk; not in Studio yet). Then both are swept again in Studio, with pay, XP
and time kept. All figures here are on paper.

**Brightwater Linen: the left shelf behind the counter comes out.**
- **The dust doesn't change.** The jobs sweep the hall, not the lobby, so no swept floor is gained or lost: 95 marks before and after.
  Pay, XP and time should hold; one timed run each will show it.
- **The way in works, and doesn't lead at the shelf that stays.** From the front doors it goes round the counter's south end, behind the
  counter, then west through the back door. It passes about 4.6 south of the staying shelf. Behind the counter the way opens from 2.7 to 5.2.
- **One narrow place is left:** between the counter's south end and the office wall, 2.65 wide and 2.5 long. A player (2 wide) gets
  through. The guide's usual search needs 3.5, so it falls back to its narrow one there, as it does today.
- **If that still feels tight to Julie,** the counter could move 1.3 north. The way would be 3.95, and the usual search would fit. The north
  end is already closed by the dressed table. That moves furniture, so it needs Julie's yes; nothing is planned.

**Star Laundry: the two middle folding tables and the three blue carts come out, the other four tables go against the walls.**
- **The earlier count of 132 marks was too high:** it left out the folding tables, shelves and carts. With them it's about 102.
- **Open floor, with World's final places:** 255 places today, 281 afterwards. Left as it is, the job would lay about 112 marks, ten more.
- **Keeping the 102 marks:** leave the last tight strips out, and 254 places are left. That's 102 marks at today's `coverage` of 0.40, so
  only `keepOut` changes. If the strips stayed in, `coverage` would go to about 0.36 instead.
- **The strips to leave out** (x, z):
  - between the dryers and the ironer: -331.6 to -302.9, -495.6 to -491.6;
  - between the sorting bins and the tables: -318.8 to -292.8, -526.9 to -524.4;
  - between the two sorting tables: -307.0 to -304.6, -524.4 to -520.0;
  - the corner by the office wall's shelves: -274.4 to -270.8, -482.5 to -479.5.
- **The folding area's middle** (-284.9, -489.75) is on the open floor, with nothing near it.
- **No job, delivery or saved spot uses the tables or carts** that move or come out.

| Job | Pay, XP, time to keep |
|---|---|
| StarLaundrySweep | $190, 150, 90 s |
| StarLaundryInside | $250, 185, 120 s |
| BrightwaterSweep | $155, 130, 75 s |
| BrightwaterInside | $250, 185, 120 s |

If a time can't be kept, both figures go to Executive Development, and Julie decides.

### 2.2 Counted in Studio (2026-12-30, read only)

Every place where the live game would put dust, with the real walls and furniture, and how wide the open way is there.

| Floor | Open places | Under 3 wide | 3 to 5 wide |
|---|---|---|---|
| **The Academy's hallway**, both floors | 11 each | **8** | 3 |
| The Academy's other rooms | 59, 98, 16; upstairs 80, 43, 12 | 1 | 36 |
| **The Copper Spoon's dry store** | 17 | **3** | **13** |
| The Copper Spoon's other floors | 39, 49, 16 | 2 | 10 |
| Star Laundry, today | 74, 30, 69, 87 | 1 | 22 |
| Travel Center, store and lounge; its two restrooms | 99, 49; 6 each | 0 | 18; 4 each |
| Junction Freight | 278 | 0 | 10 |
| Sawyer Lumber, warehouse and showroom | 128, 97 | 1 | 15 |
| Economy Motors; Commercial Motors | 54; 21 | 0 | 5; 5 |
| Auto Spa; Premier; the body shop; Auto Service | 99; 148; 54; 67 | 0; 0; 2; 0 | 9; 4; 5; 1 |
| Brightwater Linen | 222 in all | 0 | 0 |
| Lakeside; Westbridge Produce | 113; 474 | 0 | 2; 20 |
| Harvest Foods; Town Hall | 488; 307 | 0; 2 | 7; 7 |
| Hartwell, Maple Market, Spoke & Pedal, Threads | 92, 112, 112, 116 | 1, 0, 0, 1 | 3, 6, 6, 10 |
| Community Center | 149 | 0 | 0 |

- **Only two floors are really tight: the Academy's hallways and The Copper Spoon's dry store.** The rest of section 2's list is a few places of
  3 to 5 wide each, and nobody has to squeeze there.
- **Star Laundry's aisle between the dryers and the ironer is over 5 wide,** not 4.1. It doesn't have to be left out. What to leave out there
  is decided from a new count, once World has moved the tables.
- **Brightwater's staged lanes are over 5 wide too,** so nothing has to be left out. But its walk along the docks has only 2 open places of 18: the
  dust there always lands on the same two spots. The job doesn't need that walk.
- **Only the Academy's carpet is a dark floor.** The next darkest swept floor is the Travel Center's restrooms, well above it.

**Tight, but I'd leave as they are:**
- **Lakeside's staging lanes** (LakesideSweep 12, LakesideInside 13): event kits fill over half of them, but each lane is open on its
  long side. They hold 13 of 47 marks, too many to move without a new area. I'd look at them in Studio first.
- **Premier Automotive** (PremierInside 13, PremierCare 14): 4 wide between the two display cars, open at both ends.
- **The Copper Spoon's prep tables:** ways of 3.4 to 3.5, but the tables are waist-high and you see over them.
- **Westbridge Produce's pickup hall** (ProduceStagingSweep): 3 deep in front of the counter. The job is only offered at Level 11.
- **The Travel Center's restrooms** (TruckStopCleaning 12, TravelCenterInside 14): 8 by 10 each, already opened up for Julie on
  2026-12-25.
- **Standing places at counters** (3.3 at the Travel Center; 4.5 at the Community Center's desk, switched off): they're for wiping.

**Switched off (Levels 15 to 18):** the bandstand's strips are 3 deep but join into one open floor. The Community Center classroom's
narrow way between the desks is already left out.

**Nothing found by size:** Town Hall, Harvest Foods, Produce's rack aisles, the body shop, Auto Service, Lakeside's main aisle.

### 2.3 The two opened floors, counted and timed in Studio (2026-12-30, evening)

**All four jobs keep their pay, XP and time.** Played by the same test driver, Level 15 off, pay and full tip as approved:

| Job | Pay, XP | Counts as | Runs | Average |
|---|---|---|---|---|
| StarLaundrySweep | $190, 150 | 90 s (82.5 to 97.5) | 85.2, 90.1, 92.9, 88.3 s | 89 s |
| StarLaundryInside | $250, 185 | 120 s (112.5 to 127.5) | 132.4, 130.0, 118.2, 114.9, 123.9 s; and 141.4 s | 124 s; 127 s with the last |
| BrightwaterSweep | $155, 130 | 75 s (67.5 to 82.5) | 73.1, 80.2 s | 77 s |
| BrightwaterInside | $250, 185 | 120 s | 127.3, 124.7 s | 126 s |

- In the 141.4 s run the driver wedged itself on a table's corner for about 20 s and had to be lifted out. A walking player slides round it.
- **StarLaundryInside and BrightwaterInside are near the top of their range.** They were 124.6 and 121.6 s before the furniture moved.

**Star Laundry: what changed is where the dust lies, not how much.**
- With the tables and carts gone, the same 104 marks took 97.6 s on average (7 runs), just over what $190 pays for.
- Fewer marks didn't help: 85 marks averaged 93.6 s (5 runs), 74 marks 116 s (2 runs). The time goes into walking to the last few marks in dead ends.
- So three dead ends have no dust any more: the strip beside the dock lanes (the trail to it went out by the dock and round the building), the
  pocket behind the dryers, and the corner past the dock lanes. 242 open places are left of 286, and a share of 0.43 lays the same 104 marks.
- **Then QA's finding (evening):** between the three clean carts by the washers the gaps are 3.6 wide, and walking into one at a slant lifted
  QA's walker onto a washer's front. No dust lies there any more (two places, one of them with a mark). The carts stay. 240 open places, counted
  in Studio, and a share of 0.4335: still 104 marks.
  - Timed on the final files: StarLaundrySweep 86.9 and 93.5 s (90 s), StarLaundryInside 115.8, 119.3 and 118.7 s (118 s). Pay, XP and full tip
    as approved, every run at 100%, feet never above 1.22 on the floor, none of the sweeping between the carts.
  - Five more runs with one mark fewer (103): 94.4 and 84.7 s, and 123.9, 122.6 and 135.4 s.

**Brightwater Linen: nothing changed in the jobs.** 222 open places and 89 marks, as before.

**The guide's trail at Brightwater:**
- From the front door it goes round the counter's south end, over the spot where the left shelf stood, and through to the hall. It passes 2.6
  from the shelf that stays, and never leads at it.
- Tried from 52 places in the lobby and behind the counter: right from 46. The other six are past the staying shelf, in the
  small space behind the partition (the way in is 2.7 wide, between shelf and counter). From five of them the dots are a straight line until the
  player has walked 4 studs; from one the trail goes round the building. The trail itself never leads anyone there; only a player who looks round
  would find it.

### 2.4 The Academy's new rooms and the dry store, counted and timed in Studio (2026-12-31)

**The dust lies in the open everywhere.** Julie approved both the same day: the Academy's new rooms, and the dry store without its middle shelf.

| Floor | Marks | Under something | Under 3 wide | Narrowest place with a mark |
|---|---|---|---|---|
| Academy, downstairs (AcademyInside, AcademyCare) | 64 | 0 | 0 | 4.1 |
| Academy, upstairs (AcademyCare) | 72 | 0 | 0 | 3.9, beside the kitchen end's wall |
| The Copper Spoon (CopperSpoonSweep, CopperSpoonInside) | 51 | 0 | 0 | 3.0, in the kitchen, as before |
| of these, in the dry store | 7 to 9 | 0 | 0 | 7.2 |

- **The dry store's area is the floor between its two shelves,** x -496 to -488. Its old area reached into the two pockets between a shelf's end and the wall, 2.3 wide. No dust lies there now.
- **The Academy's floors are light now:** oak (212, 176, 132) and tile (190, 188, 182). The black carpet is gone.

**The times,** with the free tools, less any time the test's walker lost, as before:

| Job | Pay, XP | Counts as | Before | Now | Fits |
|---|---|---|---|---|---|
| AcademyInside | $155, 130 | 75 s (67.5 to 82.5) | 77.3 s | 79.4, 77.3 s | yes |
| CopperSpoonSweep | $220, 165 | 105 s (97.5 to 112.5) | 104 s | 102.2, 104.7, 103.4 s | yes |
| CopperSpoonInside | $280, 205 | 135 s (127.5 to 142.5) | 137.5 s | 136.6, 138.2, 138.8 s | yes |
| **AcademyCare** | $315, 225 | 150 s (142.5 to 157.5) | 146 s | 141.6, 143.0, 143.6, 133.2 s: **140 s** | inside the measuring error |

- **How sure AcademyCare's figure is:** two of the four runs are inside its range and two under it. In the third, the test's walker got stuck outside by the entrance and lost 61 s, which are taken off;
  without that run the average is 139 s. QA's own walk of the old rooms took 163 s.
- **AcademyCare is 2 to 3 seconds under what its pay stands for.** It has as many marks as before (136; it was 137). The open rooms are quicker to walk. **Settled (Executive Development, 2026-12-31): that's inside the measuring error, so it stays at $315 and 225 XP.**
  By the framework 140 s is $280 and 205 XP. The other way is a few more marks upstairs, so the pay stays.
- The Copper Spoon was timed with the dry store's old area, two places larger. One mark fewer is well under a second.
- **Found on the way: the gold trail led over the Academy's stair railing,** up and down, in the live game too. The fix is on the branch `gameplay/guide-stairs`, not in Studio. AcademyCare's four
  runs here walked the stair by its steps. Two more, along today's trail, lost 32 and 69 s on the stair and aren't counted (134 and 132 s without).

## 3. Order I'd do it in

1. Brightwater Linen and Star Laundry: **done (2.3).**
2. The Academy: **done (2.4).**
3. The Copper Spoon's dry store: **done (2.4).** Julie took the middle shelf out, so the dust stays.
4. The others (the Travel Center, Junction, Sawyer, Economy, Commercial Motors, the Auto Spa) only if Julie finds one of them cramped. By the
   count in Studio, none of them is.

No furniture moves, and no pay changes unless a new time says so. Any that does goes to Executive Development first.

The scripts are `probe/tight.luau` (paper) and `probe/sweep-read.luau` (the count in Studio), in Gameplay's worktree, not committed.
