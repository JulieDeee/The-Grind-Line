# Level 12's new jobs: the design (Gameplay, 2026-12-24)

**Status (2026-12-24): all eight jobs are switched on,** on the branch gameplay/level12-jobs. Julie: "go ahead and
switch the level 12 jobs on so they can go through with the latest publish ( since im already level 12)".
Nothing is in Studio or on main yet, and no job has been timed or seen in the game. Next comes Gameplay's
Level 12 turn in Studio, after a safety copy is saved. A job that isn't ready by the save goes back to switched
off, and what it replaces keeps ringing. Julie approved the ten new
jobs ("1. yes", 2026-12-24), then added house work: "lets add some gardening to level 12 we could do a
couple houses and we could push some level 12 jobs to 13", and "i think that it should be gardening and
mowing if it is a level 12 job". So this plan has **eight** new jobs for Level 12, and the four outside
cleaning jobs move to Level 13 (section 6).

**Julie settled the list in section 4** (2026-12-24: "stay at 5 and retire the two you mention"). It's on with the
new jobs, in the same save.

**In short**
- Eight new jobs: four inside cleaning jobs, two houses' mowing and gardening, the truck stop and the
  car-trunk orders.
- A Level 12 player then has **64 jobs to choose from**, the same number as today. Two older jobs stop,
  because new ones take their place, and six deliveries move up to Level 13.
- All eight use work the game already has, with two small additions: scrubbing a restroom's toilets and
  sinks, and carrying one order at a time to several parked cars.
- **All eight were played, timed and priced in Studio on 2026-12-24.** They're quicker than the plan's
  estimates, so they pay less, at the same rate a minute.

| New job | Customer | Measured | Counts as | Pay and XP | The estimate was |
|---|---|---|---|---|---|
| Plant Sweep and Windows | Mrs. Chen, Star Laundry | 91.7 s | 90 s | $190, 150 XP | $220, 165 XP |
| Hall Sweep and Windows | Ms. Vasquez, Brightwater Linen | 71.6 s | 75 s | $155, 130 XP | $220, 165 XP |
| Warehouse Sweep and Windows | Ms. Parker, Lakeside Event Rentals | 78.4 s | 75 s | $155, 130 XP | $220, 165 XP |
| Kitchen Sweep and Windows | Ms. Moretti, The Copper Spoon | 80.2 s | 75 s | $155, 130 XP | $250, 185 XP |
| Yard Care, 1 Willow Crescent | Mrs. Chen, at home | 82.8 s | 90 s | $190, 150 XP | $280, 205 XP |
| Yard Care, 2 Willow Crescent | Ms. Vasquez, at home | 72.9 s | 75 s | $155, 130 XP | $220, 165 XP |
| Truck Stop Cleaning | Mr. Dawson, Travel Center | 89.0 s | 90 s | $190, 150 XP | $250, 185 XP |
| Car-Trunk Orders | Mr. Ortiz, Westbridge Produce | 73.0 s | 75 s | $155, 130 XP | $190, 150 XP |

**Four jobs were under the framework's 70 seconds at first,** so they got more work, not less time:
- Brightwater's floor goes on to the van door and along the docks (it was 66 s).
- The two yards' beds are worked by hand, plant by plant (they were 60 and 50 s). Maplewood's gardening
  hasn't changed.
- The trunk orders are eight boxes for the five cars (five boxes took 45 s).

**Two mistakes found and fixed while playing them:**
- The Copper Spoon's top window row could never be cleaned: the server took it for another floor.
- The truck stop also laid grime in the three shower rooms. Now it's only the two restrooms.

## 1. The four inside cleaning jobs

Sweep the floor, then wash the windows. The inside is its own work area, so another player can work
outside at the same business.

| Business | Swept | Windows |
|---|---|---|
| Star Laundry | the clean and soiled sides | 6: south, north and east |
| Brightwater Linen | the rack aisles, the cross aisle to the van door, and the walk along the docks | 5: the east front |
| Lakeside Event Rentals | the main aisle and the staging lanes | 9: north, east and south |
| The Copper Spoon | the main kitchen, storage and dispatch | 9: north and west |

**World already checked these floors and windows.** The estimates came from Level 11's older times, 0.67 s for a
spot of sweeping; a player who never stands still sweeps one in about 0.4 s.

**Kept clear, as World's survey says**
- Machines, tables, carts, forklifts, the boiler room, the cold rooms and the dock doors.
- The places where deliveries put their boxes: The Copper Spoon's receiving room and Star Laundry's
  garment rail. A sweep never puts dust there, so both jobs can run at once.

**The calls, checked 2026-12-24** with the eight on: about 250 sessions of 50 calls. All 64 jobs rang, Westbridge
had 70% of the calls, and no job rang more than about 4 times in a session.

**The ways in** (World's marks, main 5340e47): the front doors at Star Laundry, Brightwater Linen and Lakeside,
and The Copper Spoon's staff entrance. At Brightwater the linen counter's shelving stood across the only door
to the hall. Julie, 2026-12-24: "front doors. remove what you need to make it work". So one waiting chair and a
section of that shelving come out, and World keeps them in storage (main e32dc5b). World walks it in Studio.

## 2. The two houses: mowing and gardening

**One job a house, with both tasks:** mow the front lawn, then in the two front beds pull the weeds, rake
the leaves, plant the flowers and water them. The steps are the ones Maplewood's jobs use.

| Measured | Front lawn (Residential's figures) | Mowing | Gardening | Whole job |
|---|---|---|---|---|
| 1 Willow Crescent | 1,285 square studs | 30 s | 52 s | 83 s |
| 2 Willow Crescent | 884 square studs | 21 s | 52 s | 73 s |

- **The front lawn only,** though the whole lot would fit in 5 minutes. The back garden has only about 250
  square studs of grass, in pieces as narrow as 1.9, and the later steps in section 5 need the time. For
  comparison, Maplewood's lawn marker is 824.
- **Where the times come from:** a player who never stands still mows about 42 square studs a second, and the
  two beds, worked by hand, take 52 s at either house. Both timed in Studio.
- **The mower keeps off** the beds, porch, walk, driveway, trees and sidewalk by itself: the game never puts
  a mowing mark where something solid stands. To check in Studio: how low house 2's pine hangs.
- **One marker from Residential:** an invisible part named `FrontLawn` in each house's lot, from the front
  wall to the sidewalk, so every house works the same way at any angle. It's in the houses' builder (main
  f315441), not in Studio yet. Their count of mowing marks: 293 at house 1 and 197 at house 2.
- **A guard, built:** the marker runs over the street, and only the asphalt's solid top keeps marks off the
  road, by 0.05 studs. So a mark is only placed where the player would stand on that house's own lawn, and
  never within 4 studs of a pine's trunk.
- **The two tools:** each step brings its own tool, as the Travel Center's leaves-and-mowing job does today.
  Both are in the free kit, so the call says "No gear". The Wide-Deck Mower and the Pro Gardening Kit each
  speed up their own step.
- **Between jobs the beds are in flower.** Gameplay has already written that code; it isn't in Studio yet.
- **They open** once the new front beds are built and Julie has approved house 1's pictures.
- **Houses 3 to 9:** the job finds a house by its `FrontLawn`, beds and address, so each one only needs a
  customer.

**Who calls** (approved by Julie, 2026-12-24: "Yes, use them"): Mrs. Chen lives at number 1 and Ms. Vasquez
at number 2. There are no new customers or portraits. The call and the job card show the house's address, not
the customer's business.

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
- **Built without the humour, which waits for Julie's yes:** a cartoon stink cloud over the worst stall that clears when it's scrubbed,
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

The four paper holders are built. The toilet paper and the wet-floor sign are simple shapes made in code for
now, because the game has no models of them. Two checks for Studio: a player at the
largest body size fits in the narrower stalls, and no door shuts a player in.

### Mr. Ortiz's Car-Trunk Orders (way B)

The player needs no car.

**How it plays:** the player takes an order at the order pickup counter, walks out to the customer's
parked car and loads it into the trunk. Then back for the next: five customers and eight boxes, because
three of the orders are two boxes. The job card says what's next: "Box 2 of 8 · Load it into the blue sedan".
The wrong car doesn't take the box (QA found that the next one did; fixed 2026-12-24).

- **The one new piece of work:** the counter and the cars take turns as stops, and the box shows in the
  player's hands only on the way out. Routes with several pickups already do most of this.
- **It isn't counted as a delivery** in the 30% delivery limit, because nobody leaves the site (agreed with
  Executive Development).
- The trunk lids don't open: the cars' bodies are one piece. The box goes to the back of the car and
  fades as it's loaded. An opening trunk would be a new model from Transportation & Logistics.

**The five parked cars are in Studio,** not saved yet (Transportation & Logistics, main 8a27bf5):
- a green SUV, a white sedan, a black SUV, a red sedan and a blue sedan (the card names the color, and the
  order of the cars changes from job to job);
- in the five stalls north of the accessible one, which stays empty (z -469.5): centers at x -564 and z -478.5,
  -487.5, -496.5, -505.5 and -514.5. The blue sedan is the farthest from the counter, about 99 studs;
- **backed in**, trunk toward the walkway (east), so nobody loads a car while standing in the Westbridge
  Loop;
- **a tight fit:** a sedan is 15.65 long, the painted stalls are 15.8, and the lot is 16 from the Loop to
  the walkway.

**One effect on Level 11:** Mr. Ortiz's West Lot Cleanup uses the same stalls. With five cars parked
there it lays out about 78 pieces, picked up by hand. Its guide now leads to the walkway, because its old
point was under the red sedan. Timed again on 2026-12-24: 75.7 s, so its $155 and 115 XP stay.

## 4. What happens to the older jobs (settled by Julie)

Today a Level 12 player can get **64 jobs**. Eight more makes 72. Two stop and six move up, which leaves
**64**. Julie, 2026-12-24: "stay at 5 and retire the two you mention". So phones keep today's rule, the
player's level and the five below it, and nothing else stops.

**Two stop at Level 12,** because a new job takes their place. Both still ring at Level 11.

| Job | Customer | What takes its place |
|---|---|---|
| Store and Lounge Sweep | Mr. Dawson | his Truck Stop Cleaning, which includes it |
| West Lot Cleanup | Mr. Ortiz | his Car-Trunk Orders: the customers' cars stand in that lot |

**Six deliveries move up to Level 13.** They first open at Level 12 today. A player already at Level 12 stops
getting them until Level 13.

| Job | Customer | What stays at Level 12 |
|---|---|---|
| Kitchen Supply Run | Mrs. Becker | her Dry Goods Run |
| Fresh Linen Delivery | Ms. Vasquez | her Linen Round, which goes to Town Hall too |
| Garment Collection | Mrs. Chen | her Laundry Collection, which stops at Threads too |
| Parcel Round | Mr. Hayes | his Shop Parcels and two longer parcel rounds |
| Produce Round | Mr. Ortiz | his Market Restock |
| Hartwell Restock | Mr. Sawyer | his other six jobs; it's his only delivery |

**Four short jobs keep ringing at Level 12:** Mr. Hayes's Office Windows and Forecourt Leaf Clearing, Mr.
Ortiz's Warehouse Front Windows, and Mrs. Bennett's Forecourt Leaf Clearing.

**It all switches on in the same save as the eight new jobs.** If a new job isn't ready, the job it replaces
stays. In the code it's one switch, `Calls.LEVEL_12_SETTLED`, off today. The two that stop need no switch: each
stops by itself once the job that replaces it can ring.

**What this keeps, checked by a script:**
- Every customer who can call at Level 12 today still can, and every Westbridge customer has at least
  three jobs. (The five car dealers keep their one detail each.)
- Deliveries go from 16 to 10.
- No mowing or gardening job stops. Mowing goes from three jobs to five, and gardening from one to three.
- Every Pro tool that has work at Level 12 today still has some.

| Jobs at Level 12 | Today | With this plan |
|---|---|---|
| Mrs. Becker | 8 | 7 |
| Mrs. Bennett | 5 | 5 |
| Mrs. Chen | 2 | 3 |
| Mr. Dawson | 5 | 5 |
| Mr. Delgado | 4 | 4 |
| Mr. Hayes | 9 | 8 |
| Ms. Moretti | 2 | 3 |
| Mr. Ortiz | 7 | 6 |
| Ms. Parker | 2 | 3 |
| Mr. Sawyer | 7 | 6 |
| Ms. Vasquez | 2 | 3 |
| The five car dealers | 5 | 5 |
| Maplewood | 6 | 6 |
| **Total** | **64** | **64** |

**What the call simulator says** (QA's own, with stand-ins for the eight new jobs):
- Run on 2026-12-24: 1,000 calls for each of 13 kinds of player and 200 sessions of 50 calls. This list
  passes 16 of 18 checks, as many as today's 64 jobs do (call-sim/RESULTS_100A938_L12.md).
- It rings more evenly than today's: in 50 calls the rarest job rings in 37 to 38% of sessions, against
  about 31% today.
- No customer rings too much: nobody calls twice in a row, and nobody more than 3 times in any 10 calls.
- Every customer with a job of their own, the four with a new third job included, calls in at least 93% of
  sessions.
- The two checks that fail are both near misses about ringing too rarely:
  - Motor Row's parcel round rang 8 times in 1,000 calls for one kind of player; the check asks for 10.
    For nearly everyone else it rang 10 or 11 times.
  - The five car dealers share one kind of job, so each calls less often. Ms. Jensen and Mr. Turner called in
    31% of sessions; the check asks for one in three.
- I'd change nothing for either.

**Run again on 2026-12-24 with the eight real jobs on** (the same size of run):
- **All 64 jobs ring,** and Westbridge has 68 to 71% of the calls for every kind of player who isn't on a course or
  Preferred Work.
- **In 50 calls,** the rarest job with its own customer rings in 36% of sessions; the check asks for one in three.
  Every customer with a job of their own calls in at least 95%.
- **16 of 18 checks pass,** in QA's own run too (call-sim/RESULTS_AD83D63_L12_SETTLED.md). QA's simulator now knows
  that the Store and Lounge Sweep and the West Lot Cleanup stop once the truck stop and the trunk orders ring.
- **The other two are near misses, the same two as before:** for some kinds of player a few jobs rang 7 to 9 times in
  1,000 calls instead of 10, and Mr. Ellis called in 27 to 29% of sessions instead of one in three (with today's
  jobs, about 35%). Gameplay and QA would both change nothing. QA reports them to Julie as near misses.

## 5. Home jobs: how they find the homes

Except for the two houses in section 2, nothing goes live yet. Still open: which houses, customers and pay
for Levels 13 to 15, and when those jobs open against the rest of the homes. The jobs find a home by its
parts, never by a list of house numbers, so houses 4 to 9 can get their jobs as they're built.

**One more task a level (approved by Julie, 2026-12-24).** Rough times with the free tools, to see what fits
in 5 minutes (300 s). Designed properly after Level 12.

| Level | Adds | 1 Willow Crescent | 2 Willow Crescent |
|---|---|---|---|
| 12 | mowing and gardening (measured) | 83 s | 73 s |
| 13 | washing the driveway and front walk, about 50 s | 133 s | 123 s |
| 14 | painting the back fence, about 45 s | 178 s | 168 s |
| 15 | cleaning inside, about 90 s, in a furnished home | 268 s | 258 s |

- **Level 15's full set now fits at both houses,** because the yards measured quicker than the estimate. House
  4's lawn is a third bigger than house 1's, so it would be close to the 300 s there.
- **Every house gets its own time, and so its own pay.** The mowing marks run from 98 at house 6 to 406 at
  house 4, and the washing follows each house's own driveway and walk.
- **Some lots overlap a little in front** (3 and 4, 4 and 5, 6 and 7, 7 and 8), so those neighbors need one
  shared lock, or that strip left out. Houses 1 and 2 don't overlap.
- **The Paint Sprayer** (approved by Julie, 2026-12-24: "Yes, $900"; **$1,000 since 2026-12-27:** "Paint sprayer for $1000"): Level 14, in the Pro Paintbrush's slot,
  for every fence job, Maplewood's included. The aim is about 40% less time on a house's back fence; pay and
  XP don't change. Two things to settle then:
  - Maplewood's Fence Painting can't finish in under 30 s, and nonstop painting there already takes about
    28 s. So that limit has to come down, or the sprayer saves nothing there.
  - It stays out of Shopping until Julie approves its picture and Level 14's fence jobs are ready. (Both done, 2026-12-27.)

| Job | The parts it looks for | Ready? |
|---|---|---|
| any | a home's model under Westbridge with `HomeId` and `Address` | yes, on every home |
| Mowing and gardening | `FrontLawn`, and `GardenBed` with its `Address` | yes in the houses' builder |
| Driveway wash | `Driveway` and `FrontWalk`, the level part of both; the time follows each house's own size | yes in the houses' builder |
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

**The Level 13 count.** Today's game gives a Level 13 player 62 jobs. With this plan it's 68, the six
deliveries included. The four outside jobs and the 15 dock and van-area jobs at these businesses make it
**87**. The two house jobs don't change that: at Level 13 they grow into the version with the washing, one for
one. Each further house that opens adds one job.

**Level 13's own list, later, follows Julie's rule:** move jobs up or replace them, and don't stop one early
unless something takes its place. Any exception goes to Julie. **Not built:** the 5 single bicycle deliveries.

## 7. What it needs, and from whom

| Who | What |
|---|---|
| Julie | the parked cars' look, for the trunk orders; the truck stop's humour, which can come later |
| World | the four ways in (`WorkEntrance`) put into Studio, with Brightwater's opening behind the counter |
| Transportation & Logistics | the five parked cars put into Studio, once Julie approves them |
| Residential | houses 1 and 2 with their new front beds and `FrontLawn` markers, and house 1's pictures for Julie |
| Department 12 | the job pictures and the look of the new steps on the job card |
| QA | the end-to-end run of each job, and the call rules at Level 12 |

**All done in Studio on 2026-12-24.** The order of work was:
1. the four inside jobs, which need only the ways in;
2. the two houses;
3. the truck stop;
4. the trunk orders, after the cars are in;
5. all eight timed and priced by the framework, before the save.

**Looked at in Studio, besides the times, and all right:**
- the marks: grime the right size on the toilets and sinks, and mowing marks off the street and clear of the
  pine;
- the beds: flowers before the yard job, bare soil during it, flowers after;
- the guide: through each way in, then out again to the windows;
- the truck stop: the wet-floor sign and the toilet paper up close;
- the trunk orders: the boxes on the counter, one in the player's hands, and the box going into the trunk.
