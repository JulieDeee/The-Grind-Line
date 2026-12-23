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
