# Level 12's new jobs: the design (Gameplay, 2026-12-24)

**Status: on paper only.** Nothing here is built, and Level 11 comes first. Julie approved the ten new
jobs ("1. yes", 2026-12-24), then added gardening: "lets add some gardening to level 12 we could do a
couple houses and we could push some level 12 jobs to 13". So this plan has **eight** new jobs for Level
12, and the four outside cleaning jobs move to Level 13 (section 6).

**The list in section 4 waits for Julie's yes.** No job already in the game moves before that.

**In short**
- Eight new jobs: four inside cleaning jobs, two house gardens, the truck stop and the car-trunk orders.
- With 12 older jobs stepping aside, a Level 12 player has **60 jobs to choose from**.
- All eight use work the game already has. One needs a small addition: carrying one order at a time to
  several parked cars.
- Every time and price below is an estimate. Each job is timed in Studio before it gets its price.

| New job | Customer | Estimate | Pay and XP at the estimate |
|---|---|---|---|
| Plant Sweep and Windows | Mrs. Chen, Star Laundry | 105 s | $220, 165 XP |
| Hall Sweep and Windows | Ms. Vasquez, Brightwater Linen | 105 s | $220, 165 XP |
| Warehouse Sweep and Windows | Ms. Parker, Lakeside Event Rentals | 105 s | $220, 165 XP |
| Kitchen Sweep and Windows | Ms. Moretti, The Copper Spoon | 120 s | $250, 185 XP |
| House Garden, 1 Willow Crescent | proposed: Mrs. Chen | 75 s | $155, 130 XP |
| House Garden, 2 Willow Crescent | proposed: Ms. Vasquez | 75 s | $155, 130 XP |
| Truck Stop Cleaning | Mr. Dawson, Travel Center | 120 s | $250, 185 XP |
| Car-Trunk Orders | Mr. Ortiz, Westbridge Produce | 90 s | $190, 150 XP |

## 1. The four inside cleaning jobs

Sweep the floor, then wash the windows. The inside is its own work area, so another player can work
outside at the same business.

| Business | Swept | Windows |
|---|---|---|
| Star Laundry | the clean and soiled sides | 6: south, north and east |
| Brightwater Linen | the rack aisles and the cross aisle | 5: the east front |
| Lakeside Event Rentals | the main aisle and the staging lanes | 9: north, east and south |
| The Copper Spoon | the main kitchen, storage and dispatch | 9: north and west |

**Where the estimates come from.** Level 11's measured jobs: sweeping 0.67 s a spot, windows about 0.4 s
a spot for both steps. World already checked these floors and windows.

**Kept clear, as World's survey says**
- Machines, tables, carts, forklifts, the boiler room, the cold rooms and the dock doors.
- The places where deliveries put their boxes: The Copper Spoon's receiving room and Star Laundry's
  garment rail. A sweep never puts dust there, so both jobs can run at once.

## 2. The two house gardens

**The same four steps as Maplewood's gardens:** pull the weeds, rake the leaves, plant the flowers, water
them. The Pro Gardening Kit works here too.

- **Where:** the two front beds at 1 and 2 Willow Crescent. Together a house's beds have 20 spots, about
  one Maplewood garden.
- **Between jobs the beds are in flower.** Gameplay has already written that code; it isn't in Studio yet.
- **They open** once the new front beds are built and Julie has approved house 1's pictures.
- **If one measures under 70 s,** the framework's shortest job, Julie chooses: a yes to a short job, or
  one job that does both houses.
- **Houses 3 to 9:** the job finds a house by its garden beds and address, so each one only needs a
  customer.

**Who calls (for Julie).** Nobody lives at these houses in the game yet. The proposal: Mrs. Chen lives at
number 1 and Ms. Vasquez at number 2. That needs no new customers or portraits, and those two have the
fewest jobs. The other way is two new homeowners, with new portraits.

**For later:** the houses are meant to go on sale to players. Before 1 and 2 do, Julie decides whether
they stay customers' homes.

## 3. The truck stop and the trunk orders

### Mr. Dawson's Truck Stop Cleaning

| Step | What the player does | Tool |
|---|---|---|
| 1 | Pick up the toilet paper: loose sheets and rolls across both restroom floors | trash bag, or the Pro Litter Picker |
| 2 | Scrub the grimy toilets and sinks: four toilets and two sinks | sponge |
| 3 | Sweep the store and the drivers' lounge, as in today's sweep | broom, or the Pro Push Broom |

- **No poop is shown**, as Julie decided: brown-grey grime on the toilets, and toilet paper.
- **Humour for Julie's yes:** a cartoon stink cloud over the worst stall that clears when it's scrubbed,
  a plunger beside the toilet, and an "Out of order" sign on that stall's door until the job is done.
- It replaces today's Store and Lounge Sweep at Level 12. That job stays at Level 11.
- The three shower rooms aren't in it. If the job measures short, their toilets and sinks join step 2.

**What the building already has** (TravelCenter.luau): both restrooms with two stalls each, a toilet in
every stall, a sink, a mirror, a hand dryer and working doors. So no toilets or sinks need adding.

**Prop spots for Executive Development.** The floor is at y 0.8.

| Prop | Spot | When it shows |
|---|---|---|
| Toilet paper holder, 4 | the men's: (536.13, 3.0, -636.9) and (541.55, 3.0, -636.9), facing +X; the women's: (553.87, 3.0, -636.9) and (548.45, 3.0, -636.9), facing -X | always: please build these into the restrooms |
| Plunger | the men's second stall, on the floor at (544.3, 0.8, -639.3) | always, or only during the job, as you prefer |
| "Out of order" sign | the outside of the men's second stall door, about (543.0, 5.0, -634.1) | only during the job: Gameplay shows it |
| "Wet floor" sign | the store side, on the floor at (542.2, 0.8, -627.3), between the men's door and the shelf | only during the job: Gameplay shows it |

Gameplay makes the toilet paper, the grime and the stink cloud. Two checks for Studio: a player at the
largest body size fits in the narrower stalls, and no door shuts a player in.

### Mr. Ortiz's Car-Trunk Orders (way B)

The player needs no car.

**How it plays:** the player takes an order at the order pickup counter, walks out to the customer's
parked car and loads it into the trunk. Then back for the next: five customers, five orders. The job
card says what's next: "Order 2 of 5 · Load it into the blue sedan".

- **The one new piece of work:** the counter and the cars take turns as stops, and the box shows in the
  player's hands only on the way out. Routes with several pickups already do most of this.
- **It isn't counted as a delivery** in the 30% delivery limit, because nobody leaves the site.
  Executive Development can overrule this.
- The trunk lids don't open: the cars' bodies are one piece. The box goes to the back of the car and
  fades as it's loaded. An opening trunk would be a new model from Transportation & Logistics.

**It needs five parked cars.** The west lot has none today. For Transportation & Logistics:
- three `ParkedSedan` and two `ParkedSUV` from the vehicle library, in five colors a player can tell
  apart (the card names the color);
- in the five stalls north of the accessible one: centers at x -564 and z -469.5, -478.5, -487.5, -496.5
  and -505.5;
- **backed in**, trunk toward the walkway (east), so nobody loads a car while standing in the Westbridge
  Loop;
- **a tight fit:** a sedan is 15.65 long, the painted stalls are 14, and the lot is 16 from the Loop to
  the walkway. The bumpers reach both edges. If that looks wrong, World can move the lines.

**One effect on Level 11:** Mr. Ortiz's West Lot Cleanup uses the same stalls. With five cars parked
there it has fewer pieces to pick up, so it's timed again when the cars go in.

## 4. Which older jobs step aside at Level 12 (for Julie)

Today a Level 12 player can get **64 jobs**. Eight more makes 72. These **12** would step aside, which
leaves **60**.

**Four move up to Level 13.** They first open at Level 12 today, so nothing is lost.

| Job | Customer | Why, and what stays at Level 12 |
|---|---|---|
| Kitchen Supply Run | Mrs. Becker | a 60 s trip next door; her Dry Goods Run stays |
| Fresh Linen Delivery | Ms. Vasquez | a 60 s trip; her Linen Round stays, and it goes to Town Hall too |
| Garment Collection | Mrs. Chen | her Laundry Collection stays, and it stops at Threads too |
| Parcel Round | Mr. Hayes | his Shop Parcels and two longer parcel rounds stay |

**Eight stay Level 11 jobs** and stop ringing at Level 12.

| Job | Customer | Why, and what stays at Level 12 |
|---|---|---|
| Store and Lounge Sweep | Mr. Dawson | it's part of his new Truck Stop Cleaning |
| Office Windows | Mr. Hayes | 30 s, the shortest job in Westbridge; four longer window jobs stay and four new ones come |
| Warehouse Front Windows | Mr. Ortiz | 60 s; as above |
| Forecourt Leaf Clearing | Mr. Hayes | listed at 75 s, but clearing it took 9 s in Studio; five jobs with leaf blowing stay |
| Forecourt Leaf Clearing | Mrs. Bennett | as above: 12 s in Studio |
| West Lot Cleanup | Mr. Ortiz | the customers' cars for the trunk orders stand in that lot |
| Car Park Wash: North Half | Mr. Sawyer | his Dock Apron Wash is the same length and stays |
| Car Park Wash: South Half | Mr. Sawyer | as above |

Office Windows and Warehouse Front Windows are two of the short jobs Julie approved "for now".

**What this keeps, checked by a script:**
- Every customer who can call at Level 12 today still can, and every Westbridge customer has at least
  three jobs. (The five car dealers keep their one detail each.)
- No mowing or gardening job steps aside: three mowing jobs stay, and gardening goes from one job to three.
- Every Pro tool that has work at Level 12 today still has some.
- Deliveries go from 16 to 12.
- Every Westbridge job at Level 12 is then listed at 70 s or longer.

**What the call simulator says** (QA's own, with stand-ins for the eight new jobs):
- The full run on this 60-job list isn't finished yet. Its figures go here before anything is built.
- For comparison, today's 64 jobs pass 16 of 18 checks (call-sim/RESULTS_100A938_L12.md). The two that fail
  say single jobs ring too rarely, because so many share the calls.

## 5. Home jobs: how they find the homes

Except for the two gardens, nothing goes live until Julie decides whether home jobs open at the houses
first or when every home is built. The jobs find a home by its parts, never by a list of house numbers,
so houses 4 to 9 can get their jobs as they're built.

| Job | The parts it looks for | Ready? |
|---|---|---|
| any | a home's model under Westbridge with `HomeId` and `Address` | yes, on every home |
| Garden care | `GardenBed` with its `Address` | yes |
| Driveway wash | `Driveway` and `FrontWalk` | yes in the houses' builder |
| Fence painting | `Fence`, its 12 `Boards` panels as built | yes in the houses' builder. Julie, 2026-12-24: "do not rebuild the fence"; a paint sprayer upgrades the brush when this job opens |
| House cleaning | `LivingArea`, and `Dusty` on each surface to dust | the living room's floor is marked in the houses' builder; the rest waits for furnished homes |

A home without a part isn't offered that job. A player's own home is never a job site for inside work.
Residential's plan (docs/world/WESTBRIDGE_RESIDENTIAL_PLAN.md) records the same part names.

**No pausing a job for a community run** (Julie: "i dont want this"). Gameplay had nothing planned, and
no code does it. Joining a run still pauses new calls, as today.

## 6. Moved to Level 13: the four outside jobs, designed already

| Job | Customer | Steps | Where | Estimate |
|---|---|---|---|---|
| Lawn and Lot Cleanup | Mrs. Chen | mow; pick up litter | the front lawn; the east lot's stalls | 165 s |
| Plaza and Lot Cleanup | Ms. Vasquez | blow leaves; pick up litter | the plaza and the south strip; the east lot's stalls and the rear walk | 120 s |
| Grounds and Lot Cleanup | Ms. Parker | mow; pick up litter | the tent-yard and side lawns; the staff yard and the east lot's stalls | 240 s |
| Terrace and Lot Cleanup | Ms. Moretti | blow leaves; pick up litter | the terrace, the entry walk and the staff path; the west lot's stalls | 120 s |

- Two mow and two blow leaves, because leaf blowing alone is over in seconds. Mowing goes where there's a
  real lawn.
- Never the east aisle, and never the Westbridge Loop: only the stalls.
- If Ms. Parker's measures over 5 minutes, the staff yard comes out of it.

**Also at Level 13:** the 15 dock and van-area jobs at these four businesses, and section 4's four. Level
13 will need its own list of jobs that step aside. **Not built:** the 5 single bicycle deliveries.

## 7. What it needs, and from whom

| Who | What |
|---|---|
| Julie | the list in section 4; who lives at 1 and 2 Willow Crescent; the truck stop's humour |
| Executive Development | the four toilet paper holders and the plunger; whether the trunk orders count as deliveries |
| World | a marked way in (`WorkEntrance`) at Star Laundry, Brightwater Linen, Lakeside and The Copper Spoon, so the guide leads through the door |
| Transportation & Logistics | the five parked cars, backed in |
| Residential | houses 1 and 2 with their new front beds |
| Department 12 | the job pictures and the look of the new steps on the job card |
| QA | the end-to-end run of each job, and the call rules at Level 12 |

**Order of work, once Level 11 is saved:**
1. the four inside jobs, which need no new parts except the ways in;
2. the house gardens, once the beds are approved;
3. the truck stop;
4. the trunk orders, after the cars are in;
5. all eight timed in Studio and priced by the framework, and only then the list in section 4 switched on
   in the same save.
