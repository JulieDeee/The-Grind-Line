# QA's checklists: Level 11's three checkpoints, Level 12's added work and the new phone (2026-12-23)

QA's checks for each piece as it arrives in Studio, in the order Executive Development set
(2026-12-23):
1. Gameplay's Level 11 jobs in three batches, the first with Level 12's added work.
2. Department 12's phone on both phone sizes.
3. The homes' tests afterwards: R-QA2, R-QA4 and the two-client test, in
   RESIDENTIAL_MOBILE_AND_ACCESSIBILITY_TESTS.md.

No check is shortened to make the day. If something fails or time runs out, the report names
which jobs passed and which didn't. Results go into PRE_SAVE_PASS_NEXT.md, one section a
checkpoint.

## 0. For every checkpoint

**In code** (the checkpoint's commit):
- `lune run tests/run.luau`: everything passes.
- `selene src`: 0 errors.
- **The framework tool:** every new price is $125 a minute of the time, with XP by the framework,
  rounded to 5. A job off the framework is listed as Julie's exception, with her answer.
- **QA's call simulator on the commit** (CALL_SELECTION_SIMULATION.md):
  - W1: a pending job is never offered.
  - R1, R3, R9 and R12 on QA's proposed figures for the larger inventory.
  - Deliveries stay under Julie's 30% of Level 11 calls.
  - No customer or job repeats more than before.

**In Studio:**
- **Before:** Studio = the commit, every module by bytes and sum against the disk. Record the
  digest.
- **The Play:** one Play on a new Studio save (API access is off). Nothing saved. Edit has the same
  digest afterwards, and no QA probe, lawn piece or stand-in is left.
- **Realistic conditions:** the level set by the dev panel, the customers introduced, the bike with
  its basket and panniers, the tools the job needs bought with test cash. Never Robux.
- **Each job:**
  - It rings from the server's call and its call names the work.
  - It's accepted on the phone and arrives.
  - It works end to end to the reward and pays the framework's price, plus the 20% tip at 100%.
  - Its property or area is held while it runs: JobService.isFree is false for anyone else.
- **Times:** Gameplay's measured times are the ones priced. QA's driver gives a fast player's time,
  and stalls at doors, so it isn't used for prices.
- **Reach:** a window pane, rack or mark counts as reached when its stand point is reachable on
  foot (2.5–5 out from the glass, Config/Windows STAND).

## 1. Checkpoint 1: the ready ten, the tools, the run notices, the banner, and Level 12's added work

**The ten jobs** (on main 81a31c7, built and pending until Gameplay measures them; pay and XP are
the framework's at the estimates, so they change with the measured times):

| # | Job | Estimate | Pay, XP now | Result |
|---|---|---|---|---|
| 1 | `TravelCenterShopSweep`, #21 store sweep | 75 s | $155, 115 | |
| 2 | `TravelCenterWindows`, MR④ store windows | 90 s | $190, 150 | |
| 3 | `TravelCenterLawn`, #22 corner lawn | 90 s | $190, 135 | |
| 4 | `TravelCenterCornerLeaves`, #23 A | 180 s | $375, 240 | |
| 5 | `TravelCenterWalkLeaves`, #23 B | 120 s | $250, 170 | |
| 6 | `SpaBaySweep`, #26 bay sweep | 75 s | $155, 115 | |
| 7 | `SpaBirchLeaves`, #27 birch bed | 60 s | $125, 100 | |
| 8 | `SpaWindows`, decision 8 | 60 s | $125, 110 | |
| 9 | `SawyerStoreSweep`, #10 store and warehouse | 90 s | $190, 135 | |
| 10 | `TownHallWindows`, decision 8 | 30 s | $65, 70 | |

Besides section 0, for each:
- **Lawns and sweeps:** the keep-out areas stay clean: the pickup cage, rack 1 and the drywall
  stack at Sawyer; the pines, boulders and sign footings at the Travel Center.
- **Windows:** only panes with their top at most 12 above the ground. Never from inside, never a
  cooler's glass.
- **Shared ground:** where two jobs share a place (the pines' corner leaves and #22's lawn, the
  forecourt and its leaves and wash), never both at once.

**The two tools** (Pro Push Broom and Pro Litter Picker, $700, Level 11):
- Not on sale until their models and pictures are in. Phone is making the Litter Picker's meshes.
- Then: shown in Shopping from Level 11 only, at $700 in cash, bought with test cash.
- Each equips and works on its job.
- Its model and picture match, and it looks real, not like a block.

**The run notices** (main 53a40aa; Julie: "a small notice for 10 sec or so and then maybe another
notice 1 min before the run starts"):
- Shown 5 minutes and 1 minute before both Running Clubs and the Evening Social, during a job too.
- About 10 s each, under the HUD's left column.
- Waits while a call is ringing or the reward is showing.
- Readable at iPhone 7 size and on the iPhone 17 Pro.

**The Westbridge banner** (Config/Events, World's spot (62, −502.5)):
- On its spot, facing the walk.
- Nothing stands in front of its face.

**Level 12's added work for the nine live jobs** (gameplay-level12-add-work-2026-12-22.md):

| Job | Added work | Pay and XP | Result |
|---|---|---|---|
| Market Restock | stock the produce stand, the empties back, a second load | $315 (Julie's approved pay), 205 (the framework at 135 s) | |
| Dry Goods Run | the same at Maple Market (5 + 4 boxes) | $315, 225 (Gameplay's next commit) | |
| Shop Parcels | shelve at Spoke & Pedal, the returns back, a second load | $315, 225 (Gameplay's next commit) | |
| Event Setup | 100 chairs (ten rows), a cloth on each table | $500, 340 (240 s) | |
| Hartwell Restock | shelve at Hartwell, the pallets' wrap back | $250, 185 (c7f8841) | |
| Event Catering Drop | trays on the buffet, a second load, the empties back | $250, 185 (c7f8841) | |
| Garment Collection | hang on Star Laundry's rail, the clean ones back to Threads | $155, 130 (c7f8841) | |
| Fresh Linen Delivery | lay the tablecloths, the soiled linen back | $125, 110 (c7f8841) | |
| Kitchen Supply Run | put away in the store room, the empties back, a second load | $125, 110 (c7f8841) | |

For each:
- **Put away:** each box goes on its mark inside the receiving business, at its pace, and stays put.
- **Bring back:** it goes to where the order came from. The guide leads there.
- **Second load:** only where the order is bigger than the bike carries (4 places).
- **Pay and XP** (Executive Development, 2026-12-23):
  - all nine by the framework at their measured times;
  - the +10% XP for steps applies to added work;
  - the five short ones have their final figures on main (c7f8841);
  - Market Restock keeps Julie's $315 with the framework's 205 XP at 135 s; Dry Goods Run and Shop
    Parcels keep $315 and go to 225 XP (Gameplay, 2026-12-23).
- **Shared routes:** both jobs of each pair stay. A player offered Market Restock isn't offered
  Produce Order, and one offered Kitchen Supply isn't offered Kitchen Ingredients (Executive
  Development, 2026-12-23).

**Event Setup's 100 chairs: the frame rate at iPhone 7 size** (Executive Development, 2026-12-23):
- **How:** the device emulator at iPhone 7 (375 × 667), the Play camera behind the player at the
  lawn, facing the rows.
  - Each reading averages 30 s of RenderStepped frame times.
  - Timed while Studio is in front at 60 fps (studio-background-timing).
  - Never by changing the quality setting by script.
- **Readings:**
  1. the empty lawn (the baseline);
  2. during the job with all 100 chairs and the tables out;
  3. after the clean-up (the tear-down) with the lawn empty again.
- **Also recorded:** the part and instance count under the set-out folder at each reading, and
  client memory.
- **The pass:** during the job, no worse than the performance baseline (performance-baseline).
  After the clean-up, back to within 1 fps of the baseline, with no pieces left.

## 2. Checkpoint 2: the ten bicycle deliveries

The ten on main 81a31c7 (e65fda9), built and pending until measured: `ProduceOrder`,
`KitchenIngredients`, `HardwareAutoService`, `AcademySupplies`, `ParcelEconomy`, `ParcelPremier`,
`OfficeParcel`, `EventSupplies`, `AcademyDocuments` and `CommunityNotices`. The other five (Ms.
Moretti's, Mrs. Chen's and Ms. Vasquez's) aren't built on main. The table keeps all 15 from the
inventory's section 9.

| # | Job | Customer | Pickup → destination | Carried as | Result |
|---|---|---|---|---|---|
| 1 | `ProduceOrder` | Mr. Ortiz | Westbridge Produce → Maple Market | Box | |
| 2 | `KitchenIngredients` | Mrs. Becker | Harvest Foods → The Copper Spoon's lobby desk | Box | |
| 3 | `LunchAutoService` | Ms. Moretti | The Copper Spoon → Westbridge Auto Service | Lunch bag | |
| 4 | `LunchTownHall` | Ms. Moretti | The Copper Spoon → Town Hall | Lunch bag | |
| 5 | `UniformsPremier` | Mrs. Chen | Star Laundry → Premier Automotive | Bag | |
| 6 | `ApronsCopperSpoon` | Mrs. Chen | Star Laundry → The Copper Spoon | Bag | |
| 7 | `TowelOrder` | Ms. Vasquez | Brightwater Linen → the Travel Center | Bag | |
| 8 | `HardwareAutoService` | Mr. Sawyer | Sawyer Lumber → Westbridge Auto Service | Box | |
| 9 | `AcademySupplies` | Mr. Sawyer | Sawyer Lumber → the T&L Academy | Box | |
| 10 | `ParcelEconomy` | Mr. Hayes | Junction Freight → Economy Motors | Box | |
| 11 | `ParcelPremier` | Mr. Hayes | Junction Freight → Premier Automotive | Box | |
| 12 | `OfficeParcel` | Mr. Hayes | Junction Freight → Town Hall | Box | |
| 13 | `EventSupplies` | Mr. Hayes | Junction Freight → Lakeside Event Rentals | Box | |
| 14 | `AcademyDocuments` | Mrs. Bennett | Town Hall → the T&L Academy | Document box | |
| 15 | `CommunityNotices` | Mrs. Bennett | Town Hall → the Community Center | Document box | |

Besides section 0, for each:
- **The ride:** ridden on the Cruiser bicycle, the package in the basket while riding and in hands
  on foot.
- **The hand-over:** only on foot. Riding up is refused, as for every delivery.
- **Inside:** the package goes to the destination's counter inside, through its door. A shop door
  is opened by its prompt.
- **The pickups:** Junction's parcels are collected at the parcel counter's COLLECT station, not
  the old pickup window (in the courier lane's vehicle zone).
- **The price:** Gameplay's measured time by the framework.
- **Under 70 s:** Gameplay adds real work. One still short stays pending, and Executive
  Development takes it to Julie, so a pending one is reported, not failed (2026-12-23).
- **The customers:** Ms. Moretti, Mrs. Chen and Ms. Vasquez, at Level 11 once approved, have work
  that rings after their introduction.
- **T&L's limit:** one Standard package a stop, at most 4 units on the bike.
- **The shared routes, once Gameplay has built the rule:**
  - in Play and in the simulator, `ProduceOrder` is never offered alongside `MarketRestock`, and
    `KitchenIngredients` never alongside `KitchenSupply`;
  - both jobs of each pair still ring.
- **The simulator with the ten switched on:** deliveries stay under Julie's 30% of Level 11 calls,
  Westbridge keeps about 70%, and no job or customer repeats more than before.
- **The three estimated at 45 s** (`KitchenIngredients`, `AcademySupplies`, `EventSupplies`): by
  the rule above.

## 3. Checkpoint 3: the 14 jobs behind the work-area barrier

The areas from T&L's tl-level11-area-boxes-2026-12-23.md:
- the Produce and Harvest apron halves, Sawyer's apron, Junction's apron;
- the Travel Center's D1 and D2, the truck parking P1–P4 and P5–P7;
- Junction's rear lane and truck court;
- the Spa's pay lanes and vacuum bays.

**One client** (QA's Play), besides section 0:
- The barrier's dots and sign stand 3 inside each box, and nothing of it reaches a road or a public
  walk.
- Never closed together: D1 with D2, the two truck-parking halves, any two of Junction's three.
- While Junction's rear lane is closed, the courier lane takes no bookings. While the Spa's pay
  lanes are closed, the Spa takes no cars.
- **Ground behind** (the turn into the Spa's tunnel, Junction's truck well, the court's south
  strip, the courier lane):
  - a call isn't offered while a vehicle is there;
  - one there as the area closes may drive out through it.
- The worker's guide trail goes into the closed area.
- The area opens again when the worker finishes, quits, runs out of time or leaves the game
  (leaving: the Play's player leaves, then the area is read on the server).

**Two clients** (T&L's checks through Executive Development, 2026-12-23), once Gameplay's half is
in:
1. A wash isn't offered while another player's running or ringing job needs that place.
2. A job that has to drive in isn't offered while the area is closed.
3. If two still cross, the player on the delivery keeps the job, and the closed time is added to
   its target time, so no pay is lost.
4. The worker's guide trail goes into the closed area; everyone else's goes round it.
5. The area opens again for the second player when the worker finishes, quits, runs out of time or
   leaves.

Checks 1 to 3 need a test job set up in the Play, because no delivery needs any of the 14 areas
today (T&L). It's set up only in the Play, and nothing is left in Edit.

**Can Studio run two clients through QA's tools? Not tried yet.** Studio's Test › Clients and
Servers starts one server and two player windows.
- The tools' Client target may reach only one of them, so the first two-client item starts with a
  short trial: can each player be moved and read on its own?
- If they can't, the report names which of the five stay unchecked. A single-client check is never
  reported in place of a two-client one (Executive Development).

## 4. The new phone (Department 12, main 372503a, 29 modules)

**Sizes:** the iPhone 7 (375 × 667, no tap offset) and the iPhone 17 Pro (tap offset +62, +20),
in the device emulator, upright and turned where the phone allows it.

**What changed (Julie approved all of it):**
- **The home screen:** one grid and the dock, with picture icons. No folders. A locked app shows
  its icon with its level.
- **The Wallet** (the Bank's screen, still Bank inside): the balance and lines read right. Robux
  shows with the Robux icon, never "R$".
- **Maps and Contacts** by district.
- **Shopping:**
  - on charcoal from Level 1, royal blue, no pink;
  - lists only what the level has reached;
  - Phone Studio is inside it;
  - the categories are drawn while ShopArt is empty.
- **The Grind Line:** its empty screen reads right.
- **The call card:** shows the caller's district.
- **Community** (the dark app):
  - a page for each medal, drawn while MedalArt is empty;
  - "Show on my card";
  - three medals on a player's card;
  - the medal notice opens its medal.

**Unchanged, checked against version 119:**
- prices, product levels and prerequisites;
- call rules;
- saved data (an existing save loads and keeps its icon pack, wallpaper and medals);
- the driving call strip.

**At each size:**
- Every screen fits: no text cut off or overlapping, and every button can be reached and tapped.
- Opening and closing each app keeps the frame rate within the baseline.
- Blue Hour is the default wallpaper.
- Text is legible on charcoal.
- The phone's first open on a new save, and on an existing save at Level 11.

**Department 12's own Play (main e9c3613, 475 tests; 2026-12-23), so QA's time goes where it
didn't look:**
- **Checked by Department 12, re-checked by QA with the fit check:** every app held sideways; upright
  the home screen, Shopping, product pages, Phone Studio, Community's three tabs, a medal's page and
  incoming calls; five cash purchases, each charged once; calls while driving, on the bicycle,
  declined and answered.
- **Not checked yet, QA's first:**
  - Skills, Maps, Contacts, Garage and Messages, upright, at both sizes;
  - a medal's page on the iPhone 7;
  - speed: the frame rate opening and closing each app, timed with Studio in front at 60 fps
    (Department 12's Play ran at about 5 fps in the background).
- **New behaviour:**
  - the medal notice moves beside Ride while driving;
  - it waits while the full-screen phone, or a small phone's side buttons, are in its place, and
    shows when the phone goes down;
  - Shopping redraws when Bigger phone or Smaller is tapped with it open.
- **Fixed after Department 12's iPhone 7 pass, so QA looks at them again:**
  - On both sizes (each seen only on the iPhone 17 Pro, or only in part):
    1. Shopping's Clothing and Accessories cards: the lighter shelf has no join line.
    2. A product's page and its confirm sheet: the stripe under the picture stays inside the
       round corners.
    3. With Shopping's card list open, Bigger phone and then Smaller: the cards re-arrange at once,
       both ways.
    4. With the small phone up and a bike owned, the medal notice waits, then shows when the phone
       goes down.
  - On the iPhone 7: the Wallet's rows (the time and AM/PM on one line) and "Next step ›" on the
    job card.
  - Already seen on the iPhone 7 after their fixes, so they're covered by the fit check only:
    clothing outlines, wallpaper names on two lines, Fitness rows, the "Show: All" and Skills
    arrows, and the medal notice beside Ride.
- **Julie's pictures and the new items (Executive Development, 2026-12-23), on both sizes, as each
  reaches Studio:**
  - **The 16 medals, in colour and in grey** (Config/MedalArt):
    - each earned medal in colour and each locked one in grey with the lock on top, in the tab,
      on its page, in the notice and on a player's card;
    - none cut to a circle;
    - none with a white or dark box around it;
    - a medal without a picture still shows the drawn one.
  - **Julie's six Shopping pictures** (Shop/ShopArt: Equipment, Vehicle, Clothing, Accessory,
    Furniture, Phone Studio):
    - all six in together, with no category left on its emoji;
    - each tile shows its products in view, wide or narrow, upright and sideways;
    - the tile's colours fill it while the picture loads.
  - **The event cards and their pages** (Config/Events: Maplewood Running Club, Westbridge Running
    Club, Evening Social):
    - the card's picture or icon, the name, the time, and the countdown;
    - the page's text fits, and its buttons are at least 44 px;
    - the Westbridge run's banner at the Commons arch.
  - **The Pro Push Broom and the Pro Litter Picker** ($700 each; Config/Items):
    - Shopping's picture, the price with the cash icon, and "Coming soon" while not on sale;
    - when on sale, a cash test buy is charged once;
    - the held look in the hand on foot, and none while riding or driving;
    - the reach in a job: the broom 2.3 on Dust, the picker 3.2 on Trash.
- **Expected, not faults:** medals and category pictures are drawn; events have no photo; the two
  Level 11 pro tools say "Coming soon". The pictures wait on two shared folders.
- **Studio can't cover, so they're Julie's check on Grind Line Test:**
  - an existing player's save: every Studio Play starts a new one;
  - a real phone.
- **A second player's view of the medals on a player card:** a two-client item, with the trial in
  section 3. If the tools can't drive two clients, it's reported as unchecked.

**Needs first or together:** Gameplay's a11333a set with Util/MedalView, and Config/Items at main's
version. If they aren't in Studio when the phone is, the phone's check waits for them.

## 5. The homes' tests, after Level 11 and the phone

- **R-QA2 and R-QA4** (RESIDENTIAL_MOBILE_AND_ACCESSIBILITY_TESTS.md, sections 2 and 3):
  - furnished with Residential's residential-furnish-for-tests-2026-12-23.luau, on the server, in
    the Play only (34 pieces in townhome 1 and flat A2);
  - its list of missing or oversized pieces is recorded;
  - flat A2's bath, toilet and basin have no spots on sheet 31. Interior Design gives them, or that
    bathroom's walk is recorded as not covered.
- **The two-client test** (Executive Development, 2026-12-23):
  - townhome 1 and flat A2, both players in through the test entry;
  - passing on the stairs and in the hall, then both in the bathroom;
  - each player's camera;
  - what each sees when only the other one has tapped Open.

  Residential reads TesterSaveService and HomeTestEntry as letting every Studio player in. Nobody
  has tried it. If the tools can't drive two clients, or the prompts don't show, the report says so
  plainly. The single-client check doesn't stand in for it.

## 6. QA's next Play: Level 11's 21 newly offered jobs, the two pro tools on sale, the brooms, the Home plan and the worn clothes

This comes after Department 12's current turn and a one-file change by Gameplay, when the IN STUDIO NOW line names QA (Executive Development, after main 667d0b0: Level 11 fully measured, all 55 jobs offered). One Play: nothing saved, no Edit change. Section 0 applies, and so do the realistic conditions: Level 11 and Level 12 saves, the Cruiser with basket and panniers, the customers met, and small, standard and tall bodies.

**Before the Play**
- Claim the IN STUDIO NOW line.
- Check every script group in Edit against the disk list under "Next save", by length and sum.
- Note the Edit digest and the emulator's start state.
- Read the quality levels, never write them.

**How to time.** Use game time and real time together: time() and os.clock() must agree, or the reading doesn't count. Gameplay's way gives true job lengths with Studio in the background: the Play camera about 400 studs up, looking straight up, with GetRealPhysicsFPS near 60. That method hides the world's drawing cost, so it is not a frame-rate reading. Check each reward against the job's minSeconds: a reward that lands exactly on the minimum isn't a measurement.

### 6.1 Level 11's 21 newly offered jobs (main 667d0b0: all 55 offered, none pending)

Gameplay's figures were measured at 60 fps, from arrival to the reward, and priced by the framework (gameplay-level11-measured-2026-12-23.md). Every job below gets the call, accept, its marks, finish, the reward and the Wallet row.

**End to end, at least one of each kind.** Time each with time() and os.clock() together, and record it beside Gameplay's figure.

| Kind | Job to play end to end | Gameplay | Pay, XP | Result |
|---|---|---|---|---|
| Combined | `TravelCenterShopSweep`, Store and Lounge Sweep (the drivers' walk's leaves as step 2) | 77.1 s | $155, 130 | |
| Combined | `TravelCenterLawn`, Corner Lawn Mowing (with the corner's leaves) | 113.6 s | $250, 185 | |
| Combined | `SpaWindows` (with the detailing bays) | 111.7 s | $220, 165 | |
| Combined | `TownHallPorticoWash` (with Town Hall's windows): **time it once** | 128.9 s, and 149.8 s once; priced for 135 s | $280, 205 | |
| Combined | `SpaVacuumBayWash` (with the birch bed). The way in is outside, through the staff room's side door and the supplies door, not the reception's bay door | 114.0 s | $250, 185 | |
| Bicycle round | `MotorRowParcelRound` (Mr. Hayes; Sawyer's boxes on the way) | 87.4 s | $190, 160 | |
| Bicycle round | `WestParcelRound` (includes Lakeside's 49-stud walk to the bike) | 84.8 s | $190, 160 | |
| Bicycle round | `TownHallDocuments` (the Community Center's drop and pickup count as one visit) | 91.6 s | $190, 160 | |
| Closed work area at a dock | `ProduceApronWashNorth` | 102.4 s | $220, 150 | |
| Closed work area at the Travel Center | `DieselLaneWashD1` | 107.8 s | $220, 150 | |
| Truck well, washed down its ramp | `JunctionApronWash`: the floor at -3 from the drain to the ramp, then the ramp's upper 12 studs; the ramp's 5-stud foot isn't washed (e3946b8) | 135.9 s | $280, 185 | |
| Lot cleanup in a closed area | `JunctionTruckCourtCleanup` | 115.5 s | $250, 170 | |

For a closed area, section 3's one-client checks apply. The barrier stands inside the box, and pairs that must never close together don't. The guide trail goes into the area, and the area opens again on finish, quit, time-out and leaving.

**The rest: each starts, marks and can be finished** (no timing):
- ProduceApronWashSouth, HarvestApronWashNorth, HarvestApronWashSouth, SawyerApronWash;
- JunctionRearLaneCleanup;
- DieselLaneWashD2, TruckParkingCleanupA, TruckParkingCleanupB;
- SpaPayLaneWash.

For each: the call, its marks in the right place (on the ground, not in the air), finish, and the reward at its price.

**For every step worked at a neighbouring place** (the step-place engine, Step `from`):
- its spots are laid out at that place;
- its leaves are blown to that place's piles, and the bags are left there;
- the job holds only its own lock, so another job can still be offered at the neighbouring place. Check by ringing that job right after, and in the two-client check if the tools can drive two clients.

**The gap between tractor and trailer** at the Travel Center, by SleeperRig6 (440, -633) and SleeperRig2. Walk and jump into each gap: can a player get in and then not get out by walking or jumping? If one gets stuck, record where and tell Executive Development (the builder is theirs).

**Retired and pending**
- Fresh Produce Order and Kitchen Ingredients never ring.
- A realistic save that still holds those ids loads cleanly: work history, the skills backfill, the phone's last job, contacts and call weights skip ids they don't know, with no warning in the log.
- Nothing is pending at Level 11 now. Check that the job board and offersFor list all 55 Level 11 jobs.

**The call simulator on main, once Gameplay's Items change is in**, with Executive Development's figures. With 66 jobs open at Level 11 (the six-level window already stops Levels 1–5; Gameplay), R3 and R12 will probably miss their bars. Report the figures; it doesn't block the save, because the 60-jobs ladder is the fix and Julie decides it.
- R1: at least 10 of each job type in each 1,000-call profile but P8 and P9.
- R3: each job type in at least 60% of fifty-call sessions; on 4a22c02 the lowest was 64.2%. Gameplay's own count on 667d0b0: 52–62%.
- R12: every customer with a job of their own in 9 of 10 sessions, and each customer whose jobs are all of a shared type in at least 1 of 3. The 1-in-3 figure is not lowered. On 4a22c02 the five (Jensen, Turner, Young, Quinn, Ellis) called in 30.4–33.5%; Gameplay counts 16–24% on 667d0b0. Name them and the call weight that would fix it for Gameplay and Executive Development.
- Deliveries stay under Julie's 30% of calls.

### 6.2 The brooms and the two pro tools (f9e3569 grip; both on sale at $700, Level 11)

**The grip.** For the standard broom and the Pro Push Broom, on bodies at 0.8, 1.0 and 1.25:
- standing, walking and sweeping: both fists close round the handle, the handle runs through the palm with the thumb up it, and no hand is left in the air;
- the head rests on the floor in front;
- the model's "Reach" attribute shows both shares, about 0.7–0.94 and at most 1.04 at the ends of a stroke;
- the broom is built for the body when the job starts, so take the job again at each scale;
- Gameplay's largest gap from hand to handle was 0.34 studs, the tall body's left hand on the Pro. Check it doesn't show from the normal camera.

**The sale.** These are in-game cash purchases on the Studio test save; nobody taps Buy on a Robux item.
- **Refusals:**
  - with less than $700, Buy is refused and no money moves;
  - below Level 11, the sale is refused (set the level below 11 with enough cash).
- **Buying:** at Level 11 with enough cash, buy the Pro Push Broom and then the Pro Litter Picker. For each:
  - exactly one $700 charge, even on a double tap;
  - its Wallet row;
  - "Coming soon" is gone;
  - it shows as owned;
  - Shopping's picture is the uploaded one.
- **Equipping and using:** equip each, then play one job with it:
  - the broom on Floor Sweeping (Mr. Collins) or Harvest Aisle Sweep;
  - the picker on Grounds Cleanup (Mr. Collins) or Harvest Lot Cleanup.
  The pro tool is in the hand, with its texture, and its reach is the Pro's: the broom's 2.3 against 1.7, the picker's 3.2 against 2.4.
- **The savings**, if time allows: time one job with the standard tool and one with the Pro. Gameplay's figures:

  | Job | Standard | Pro | Saved |
  |---|---|---|---|
  | Floor Sweeping | 39.2 s | 21.4 s | 45% |
  | Harvest Aisle Sweep | 62.7 s | 47.4 s | 24% |
  | Grounds Cleanup | 17.8 s | 13.2 s | 26% |
  | Harvest Lot Cleanup | 75.2 s | 44.2 s | 41% |

  The pay is the same with either tool.

### 6.3 The Home app's floor plan (Department 12)

- **The list rows:** "Furniture" on My home and "Decoration places" on Decorations have one full-width row per place, about 38 px on the iPhone 7 sideways and 77 px upright. Tap "Floor lamp" in each orientation: it opens the same page as tapping the plan.
- **If Department 12's plan-height fix is in** (HomeApp.luau, line ~397: the plan's height left out the phone's zoom, so the room was drawn a third too flat on the small sideways phone and a third too tall upright):
  - the room's proportions are right on both phones and both orientations;
  - re-measure the plan's buttons and labels against section 16 (Bookshelf 18 × 4, TV 34 × 5, Floor lamp 10 × 6; "Bed"/"Bed" and "Rug"/"Coffee table" overlapping).
- The grey pieces on the plan are labels, not buttons.

### 6.4 The worn clothes (Fashion, 7518f07, when it's on main and in Studio)

- The Wardrobe and Shopping say "Wearing" only for a piece that shows over the player's own clothes. A saved piece that isn't showing says "Put on again".
- A whole outfit of three or more pieces goes on, and comes back after a reset.
- Bodies: an avatar like Julie's, blocky, Rthro, slim and modern PBR bodies. On a PBR body only 3D layered tops and pants are offered, so a player never buys something they can't wear.
- No attribute string over 50 characters, and the Player's attributes stay within 1,024 bytes.
- No new warning in the log.

### 6.5 Carried over

- The litter picker as another player sees it (needs two clients).
- A true frame rate for Event Setup and the heaviest phone apps, if Studio may come to the front (Executive Development's or Julie's call).

### 6.6 Department 12's phone changes (in Studio, not on main; a result counts only for the versions under "Next save")

On the iPhone 7 and the iPhone 17 Pro, upright and sideways:
1. **Community › Achievements:** the six work medals are grey, then in colour once earned, on the card and on the medal's page. Earn one the way a player does (AddRun or a finished job, not SetRuns). Department 12 saw them in colour and upright only on the iPhone 7.
2. **Home, My home and Decorations (the numbered floor plan):** every number, name and list row opens the place with the same number, and a filled spot turns brown. On the bigger sideways phone the names stand beside the plan. This replaces section 6.3's plan measurements for these versions; tap "Floor lamp" from its row too.
3. **Shopping › Clothing (clothes shown worn):** on all six, the flat picture first, then the garment worn. Scroll up and down quickly: no picture lands on the wrong card and nothing is left blank.
4. **The purchase sheet on the bigger sideways phone:** the whole sheet shows and no button is covered, at Confirm and at Purchase complete. In-game cash only.

**After the Play**
- Stop Play.
- Put the emulator back: orientation LandscapeRight on a phone, then StopSimulationAsync.
- Re-read the quality levels, without writing them.
- Check the Edit digest is unchanged and no probe is left.
- Free the line, naming who's next.

## 7. Level 12's sign-off (on paper, 2026-12-24)

Executive Development asked for this so Level 12 can be finished. **Levels 11 and 12 go out in one
publish** (Julie, 2026-12-24: "you can upload level 12 jobs with level 11 finishing touches"). The
order in force is at the top of "Next save":
- QA's Level 11 sign-off (section 8) comes first;
- then Executive Development's unpublished safety copy;
- then Gameplay's step 9: the eight jobs, timed and priced, with the settled 64;
- **then this sign-off (step 10);**
- then the final save, and Julie publishes once. The jobs and the settled list are in LEVEL_12_COMBINED_JOBS_PLAN.md.
Section 0 applies in full: the code checks, the Studio check before the Play, one Play with nothing
saved, realistic conditions and the reward rule.

**Ready when:**
- all eight jobs are on main and in Studio, each with Gameplay's measured time and the framework's
  price;
- the settled list (plan section 4) switches on in the same commit;
- the parts the jobs need are in Studio:
  - World's four `WorkEntrance` ways in;
  - Transportation & Logistics' five parked cars, backed in;
  - Executive Development's four toilet paper holders and the plunger;
  - Residential's beds and `FrontLawn` at houses 1 and 2;
  - Department 12's job pictures and job-card steps.
- **The rule in force:** a Level 12 job rings only once it passes. A job that isn't ready, or
  fails, stays switched off, and the job it replaces isn't retired: Store and Lounge Sweep for the
  truck stop, West Lot Cleanup for the trunk orders. The six deliveries move to Level 13 only with
  the settled list. QA checks the switched-off job never rings and its older job still does, and the
  report names it "not reached" or "failed".

### 7.1 In code, on the commit

- `lune run tests/run.luau` passes, and `selene src` has 0 errors.
- **The framework tool:** each of the eight is priced at $125 a minute of Gameplay's measured time,
  with XP by the framework, rounded to 5. Any job off the framework is listed with Julie's answer.
  The plan's estimates are only for comparison:

  | Job | Estimate | At the estimate |
  |---|---|---|
  | Plant, Hall and Warehouse Sweep and Windows | 105 s each | $220, 165 XP |
  | Kitchen Sweep and Windows | 120 s | $250, 185 XP |
  | Yard Care, 1 Willow Crescent | 135 s | $280, 205 XP |
  | Yard Care, 2 Willow Crescent | 105 s | $220, 165 XP |
  | Truck Stop Cleaning | 120 s | $250, 185 XP |
  | Car-Trunk Orders | 90 s | $190, 150 XP |

- **The settled list, read from the code:**
  - `Calls.retired` stops Store and Lounge Sweep and West Lot Cleanup (both of its entries in
    Config/Jobs) at Level 12, and both still ring at Level 11.
  - The six deliveries open at Level 13: Kitchen Supply Run, Fresh Linen Delivery, Garment
    Collection, Parcel Round, Produce Round and Hartwell Restock.
  - Nothing else stops. Phones keep the player's level and the five below it.
- **The call simulator** (CALL_SELECTION_SIMULATION.md), run at `--level 11`, `--level 12` and
  `--level 13`:
  - **Level 12:** exactly 64 jobs can ring. offersFor and QA's reasons agree.
  - The rules on their approved bars: R3 at 1 in 3; R12 judged one customer at a time, at 9 in 10.
    R1's and R3's known misses (Mr. Hayes's two parcel rounds) are reported again, not called new.
  - **Deliveries:** under Julie's 30%, going from 16 jobs to 10. Read with the trunk orders left
    out (the plan) and counted in (if Executive Development overrules).
  - **The plan's script checks:**
    - every customer who calls at Level 12 today still calls;
    - every Westbridge customer has at least three jobs, the car dealers one each;
    - mowing goes from 3 jobs to 5 and gardening from 1 to 3;
    - every Pro tool with Level 12 work today still has some;
    - the customer table in plan section 4 matches, job for job.
  - **The eight new jobs ring.** Each gets its share, Mrs. Chen, Ms. Vasquez, Ms. Parker and Ms.
    Moretti included, and no job or customer repeats more than before.
  - **Level 11:** unchanged from the last report (18 of 18). The two retired jobs still ring.
  - **Level 13:** the six deliveries ring again. If the simulator can't judge Level 13 yet, QA
    teaches it that level first, and says so in the report.
  - The report goes in call-sim/ as RESULTS_<commit>_L12.md, with the L11 and L13 runs beside it.

### 7.2 In Studio: one full run of each of the eight

Each job, start to finish:
- the call rings from the server and names the work;
- it's accepted on the phone, and the guide leads there in dots, never a solid line;
- every step is worked to the reward;
- the reward is the framework's price, plus the 20% tip at 100%, and the reward isn't landing
  exactly on minSeconds;
- the Wallet rows show the job pay and the tip, each on one line;
- the job's area is held while it runs: JobService.isFree is false for it.

Play on the realistic conditions: a Level 12 save, the customers met, the bike with its basket and
panniers, and the Pro tools bought with test cash. Never Robux. The body is a standard one, and the
largest body wherever the plan asks for it.

**The four inside cleaning jobs** (Star Laundry, Brightwater Linen, Lakeside Event Rentals, The
Copper Spoon):
- The guide leads through each business's `WorkEntrance` door.
- Sweep first, then the windows: 6, 5, 9 and 9 panes. Every pane's stand point can be reached.
- No sweep mark lands on the machines, tables, carts, forklifts, the boiler room, the cold rooms or
  the dock doors. None lands where deliveries drop boxes (The Copper Spoon's receiving room, Star
  Laundry's garment rail).
- **The inside is its own work area:** while it runs, the same business's outside jobs show
  isFree true. Two players working at once is not covered (see the end).
- Once with the free broom, and once with the Pro Push Broom, to see it save time.

**Yard Care, 1 and 2 Willow Crescent:**
- Mow the front lawn, then in both front beds pull the weeds, rake the leaves, plant the flowers and
  water them.
- The call says "No gear", and each step brings its own tool.
- **Mowing marks:** about 293 at house 1 and 197 at house 2. None lands on the beds, the porch, the
  walk, the driveway, the trees or the sidewalk. None lands past the sidewalk's edge or on the
  street (the plan's guard).
- How low house 2's pine hangs over the mower.
- Once more with the Wide-Deck Mower and the Pro Gardening Kit, to see each speed up its own step.
- After the job, and between jobs, the beds are in flower.
- The caller is whoever Julie chose (proposed: Mrs. Chen at number 1, Ms. Vasquez at number 2).

**Truck Stop Cleaning (Mr. Dawson):**
- Pick up the toilet paper in both restrooms: once with the trash bag and once with the Pro Litter
  Picker.
- Scrub the four toilets and two sinks with the sponge.
- Sweep the store and the drivers' lounge: once with the broom and once with the Pro Push Broom.
- No poop is shown: only grime and toilet paper.
- **The signs:** the "Out of order" and "Wet floor" signs show only during the job and are gone
  afterwards. So are the stink cloud and the plunger, if Julie says yes to them.
- **The largest body** fits in the narrower stalls, and no door shuts a player in.
- The four toilet paper holders stand where the plan puts them (Executive Development's turn), and
  nothing new blocks a stall door or the sink.

**Car-Trunk Orders (Mr. Ortiz):**
- Eight boxes for five cars (three of the orders are two boxes): counter, car, counter, and so on.
  The box is in the player's hands only on the way out.
- **The card** names the box and the car's colour ("Box 2 of 8 · Load it into the blue sedan"),
  and every colour can be told apart on both phones.
- Each car can be reached from the walkway without standing in the Westbridge Loop.
- **The cars** (Transportation & Logistics, main 0dfa031): today's sedan and SUV, not the new
  library ones (Julie's choice). The card's colours must match the cars.
  - green SUV at z -478.5;
  - white sedan at -487.5;
  - black SUV at -496.5;
  - red sedan at -505.5;
  - blue sedan at -514.5 (Gameplay, gameplay/level12-jobs 9749061).
  - The stall at -469.5 is the accessible one and stays empty.
  - Each car has its nose to the Loop and its trunk to the walkway.
- **The fit:** the sedan is 15.65 long and the SUV 15.87, in a lot 16 deep (x -572 to -556). So the
  SUVs clear the Loop's edge and the walkway's kerb by only about 0.07 at each end.
  - Every wheel is on the ground.
  - Nothing sits over the Loop or the kerb.
  - The 4-wide walkway stays clear.
  - World's lines are 15.8 (856ab0e).
  - Transportation & Logistics checks these first, in its own turn.
- Each car's `LoadAt` and `TrunkAt` are at its trunk, and the guide leads along the walkway.
- The box fades at the back of the car. A wrong car doesn't take it.
- Not counted as a delivery: Gameplay's flag reads the way Executive Development settled it.

**On the phones** (iPhone 7 and iPhone 17 Pro, upright and sideways):
- Department 12's job pictures for the eight.
- Each job card's steps are readable, with nothing covered.
- The Car-Trunk Orders card in full.

### 7.3 In Studio: the settled list in play

- **At Level 12,** over at least 60 rung calls:
  - Store and Lounge Sweep, West Lot Cleanup and the six deliveries never ring;
  - Mr. Hayes's Office Windows and Forecourt Leaf Clearing, Mr. Ortiz's Warehouse Front Windows and
    Mrs. Bennett's Forecourt Leaf Clearing still do;
  - Maplewood's Levels 7 to 10 work still rings.
- **At Level 11:** the two retired jobs ring.
- **West Lot Cleanup with the five cars parked:**
  - it still has pieces to pick up;
  - its guide leads to the walkway at (-554, 0.8, -503). The old point was under the red sedan
    (9749061);
  - its new time is Gameplay's, and it pays the price for that time.

### 7.4 An old save at Level 12 keeps working

Studio gives every Play a new save (API access is off). So the old save is made in the Play: a
server probe writes a Level 12 profile from before this change, then the game's own load path reads
it. The report says plainly that this is how it was done. Julie's real save is checked in her phone
check on Grind Line Test.

The old save has:
- XP partway to Level 13, and the Wallet;
- every Level 11 and Level 12 customer met;
- the Pro tools owned, with the by-job tool choices of the old format;
- a run in progress on one job that is now retired (Store and Lounge Sweep) and on one that moved
  up (Parcel Round), one save each.

On load:
- **The level, XP and Wallet are exactly as written.** Never a demotion, and no XP is taken or
  added.
- The tools are still owned, with one setting per tool.
- **The retired or moved job is handled cleanly:** it either finishes and pays, or is cleared with
  no penalty and no stuck card. Which one is Gameplay's design, and QA checks it does what Gameplay
  says.
- The call history shows the old jobs without errors.
- The new eight ring for this player, and the stopped ones don't.
- The log has no new warnings.
- The Player's attributes stay within 1,024 bytes, and no attribute string is over 50 characters.

### 7.5 Not covered by this sign-off

- **Two players at once:** a player outside while another works inside, two players at the
  restrooms, and the litter picker as another player sees it. That stays a separate check with two
  clients.
- **Julie's real old save:** it's read only on Grind Line Test, after she publishes.

**The report** goes in PRE_SAVE_PASS_NEXT.md, one row per item: pass, fail or not reached. It ends
with one line: Level 12 passes, or what stops it.

## 8. Level 11's sign-off (step 8 of the order in force, 2026-12-24)

**Changed (Executive Development, 2026-12-24): one QA round for both levels.** Julie said "go ahead
and switch the level 12 jobs on so they can go through with the latest publish".
- The round comes after Gameplay's Level 12 turn. Executive Development saves a safety copy before
  that turn.
- **Level 11's part (this section) is done first, in the same Play,** then section 7. So if Level 12
  slips, what Julie would publish has already passed.
- **The call check (7.1) runs before the Studio round,** on Gameplay's switch-on commit on
  gameplay/level12-jobs.
- **Six Level 11 jobs get lower pay** (Julie: "cut the pay"):

  | Job | New pay |
  |---|---|
  | Mr. Sawyer's leaves | $65 |
  | Produce Forecourt Wash | $125 |
  | The travel center's Forecourt Wash | $95 |
  | Westbridge Produce's leaves | $65 |
  | Harvest Foods' leaves | $65 |
  | Town Hall's leaves | $30 |

  For each, the call card shows the new pay. The reward pays it, plus the 20% tip at 100%, and the
  Wallet receives exactly that. These six are Julie's exceptions to the framework.
- **The Dry Goods Run's tip doesn't change.**
- **The garden beds' flowers, at the start of every Play in the round:**
  - Look at a planted bed in Maplewood and at Willow Crescent houses 1 to 3.
  - Each must show the realistic flowers, never the old block ones.
  - From gameplay/level12-jobs 9749061, the beds wait up to 15 seconds for the realistic flowers,
    and a flower drawn as blocks changes by itself when its plant arrives.
    - On a slow start, blocks that turn realistic are expected: give them the 15 seconds and
      record that they did.
    - Blocks that are still there after that are a fail.
  - Residential saw block flowers in every planted bed, Maplewood's included, in 2 of 3 Plays
    (captures/residential-12ac/82-BUG-block-flowers-house-2.jpg). Gameplay fixes it in its Level 12
    turn.
  - The report counts the Plays that were right, out of all the Plays run. Restarting a Play to get a
    good one doesn't count.

One Play, after steps 1 to 7 are in Studio:
- Gameplay's washer and four fixes;
- Department 12's turn;
- Transportation & Logistics' guide;
- Residential's beds;
- World's lamps, ways in and lines;
- the five cars, if Julie has said yes to them;
- Executive Development's corner and paper holders.

Section 0 applies. Executive Development then saves the unpublished safety copy. Each item below is
reported as pass, fail or not reached.

1. **The three jobs not finished in section 18,** each from start to finish, with the reward and the
   Wallet rows:
   - Spa Windows;
   - the portico wash: two panes, $155, about 75 s;
   - Town Hall Documents: all four hand-overs.
2. **Gameplay's four fixes (main 1db44e6):**
   - **the Pro Litter Picker** on the two warehouse sweeps, House Cleaning and Home Cleaning;
   - **Produce Forecourt Wash** with no wait at "Finishing up…", and a sample of the other lowered
     minimum times. Each reward is read against its minSeconds;
   - **the Dry Goods Run's delivery card:** the step first, then the full-tip line and the
     smaller-tip line;
   - **one setting per tool:**
     - an old save with by-job choices, made in the Play as in 7.4, keeps its tools with one
       setting each;
     - a lesser tool bought after a better one doesn't take its place.
3. **The guide's dots (main a4bd829):**
   - no solid line on any Level 11 delivery, pickup or job site;
   - T&L's list, plus QA's own sample, always including Hartwell Hardware, Motor Row Parcel Round
     and Exterior Detail.
4. **The Commercial Pressure Washer.** Julie approved its picture on 2026-12-24 ("Yes, approve it"),
   so it's on sale for this turn. It's released only if QA passes it; otherwise Executive Development
   hides it again before the save. Test it as a player would, with test cash:
   - **At Level 10** it can't be bought.
   - **At Level 11 with $1,200** it can, and the Wallet drops by exactly $1,200, with one Wallet
     row.
   - **The Standard / Pro / Commercial switch** works, and the choice holds after a reset.
   - **One wash with it:** the time it saves against the Pro, and the same pay and XP as with the
     Pro.
   - **Its picture:** Department 12 saw it grey for a few seconds the first time it was shown, on
     the iPhone 7 sideways. Look for that on both phones, upright and sideways, on first showing and
     after a scroll.
5. **The moved furniture spots (main bb985c5):**
   - Residential's furnish script, with its new stand-in boxes:
     - the townhome WC toilet at 10.7, 20.1, 14.1, 22.1;
     - flat A2's chest at 1, 20.4, 3, 24.0.
   - The widest body with its kit and the rake reaches townhome 1's WC basin and A2's wardrobe 1.
   - It also gets through the 2.8 between the chest's end and the bed's foot corner.
6. **The landing camera:**
   - on a phone emulator at default zoom, as near 60 fps as Studio allows;
   - block A's half-landing and house 1's stair.
   - The report gives the frame rate it was read at.

**Not covered:** two players at once.

The report ends with one line: Level 11 passes, or what stops it.

## 9. Level 13's sign-off (Executive Development's order, step i, 2026-12-25)

What QA checks before `Levels.LEVEL_13` goes on (LEVEL_13_PLAN section 9: "every new job end to end, the
call rules at Level 13, and an old save at Level 12 moving on"). The switch goes on only after QA's pass
and Julie's yes.

**How the Play is set up.** `Levels.LEVEL_13` is switched on in Studio for each Play only and set back
right after the Play starts, as Department 12 and Gameplay did, so nothing that could be saved has it on.
Levels' length and sum are read before and checked after. Nothing is saved. The Road Bike stays hidden.

### 9.1 In code

- `lune run tests/run.luau`: everything passes; `selene src`: 0 errors.
- **The call check** (`tools/call-sim/run -- --level 13 --level13`): Westbridge's share within 5 points of
  85%; all 67 jobs ring; none of the 35 older jobs listed in Config/Jobs J9 rings at Level 13; deliveries
  under 30%. Levels 11 and 12 are unchanged with the switch off.
- **The ladder:** 4,000 XP from 12 to 13, and Level 13 the top level with the switch on.

### 9.2 In Studio: the 34 jobs, each once to the reward

For each: it rings from the server naming the work, the card's steps match the plan, every step finishes,
and it pays the config's price plus the 20% tip, with a job row and a tip row in the Wallet.
- **Ten inside jobs** (Harvest, Produce, Junction, Sawyer, Travel Center, Auto Spa, Star Laundry,
  Brightwater, Lakeside, The Copper Spoon): through the building's `WorkEntrance`; sweep marks on floors
  only; window marks on glass and reachable from the ground; litter marks on the lot, none under a parked
  car. While one runs, its older jobs' areas are held (`isFree` false).
- **Ten outside jobs:** leaves, wash and mowing marks on their surfaces; the dock aprons and the Copper
  Spoon's van court close with the work-area barrier while worked and open after.
- **Town Hall's sweep** reaches the records room; **the two yards** add the driveway and front walk;
  **the six dealers' and Academy's jobs** enter by World's six new ways in; **Ms. Tran's three lawns** stay
  off the middle of the event lawn.
- **The two painting jobs:** the worn grey shows at the start; each coat's marks are on the paint; the
  spaces close while worked. The roller's look is Julie's to approve, so QA only notes how it looks.

### 9.3 In Studio: what else opens at Level 13

- **The two $800 kits:** not on sale at Level 12; on sale at Level 13; one Wallet row each; in use on a
  window job and a detail; their small squares in Inventory not cut off.
- **The level-up card** at 12 to 13 lists the two kits, and no jobs.
- **Mrs. Ingram and Ms. Tran:** their introductions and portraits; the phone's customer count includes
  them from Level 13.
- **The six deliveries moved up** ring at Level 13.
- **The Road Bike** isn't shown anywhere.

### 9.4 An old save at Level 12 moving on

As in 7.4 (Studio can't re-run the load without a rejoin, so a probe writes the old save and runs the
load's own steps):
- 2,500 XP past Level 12: still Level 12, 2,500 of 4,000 done.
- 5,000 XP past Level 12: Level 13 at once, 1,000 toward the next; the level-up card once.
- Its tools, Wallet and history unchanged.

### 9.5 Not covered

Two players at once; a real phone (after it reaches Test).

The report ends with one line: Level 13 passes, or what stops it.
