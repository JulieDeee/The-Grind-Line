# Tight, crowded and dark floors in the sweeping jobs

*Gameplay, 2026-12-30, for Executive Development. On paper only: nothing in the game or in Studio has changed.*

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
| **Brightwater Linen** | BrightwaterSweep (12), BrightwaterInside (13) | between the staged lanes, 4.2 wide and 10 long | 3 of 95 | leave it out |
| **Star Laundry**, soiled side | StarLaundrySweep (12), StarLaundryInside (13) | between the sorting bins and the tables, 3.5 | 4 of 132 | leave it out |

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

## 3. Order I'd do it in

1. The Academy, once Julie has said yes to the drawing.
2. The Copper Spoon, the Travel Center, Junction and Sawyer: long narrow ways between shelves or belts, the closest to what Julie
   described.
3. The other five, in the same turn if there's time.

No furniture moves, and no pay changes unless a new time says so. Any that does goes to Executive Development first.

The script is `probe/tight.luau` in Gameplay's worktree (not committed). A read-only count in Studio would settle the estimates; Department
12 has been asked for a moment that suits, and otherwise it's done on Gameplay's next turn.
