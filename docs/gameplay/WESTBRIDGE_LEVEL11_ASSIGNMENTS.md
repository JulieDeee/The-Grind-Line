# Westbridge Level 11: the assignment inventory (Gameplay, 2026-12-19, late)

**For:** Julie, through Executive Development. **Built from:**
- World's audit, [LEVEL_11_WORK_AREAS.md](../world/LEVEL_11_WORK_AREAS.md) (265e219): the areas'
  coordinates and target counts;
- Executive Development's [MOTOR_ROW_LEVEL11_JOB_AUDIT.md](../world/MOTOR_ROW_LEVEL11_JOB_AUDIT.md);
- the method, [WESTBRIDGE_LEVEL11_PROPERTY_AUDIT.md](WESTBRIDGE_LEVEL11_PROPERTY_AUDIT.md).

T&L's academy audit hasn't come in yet, so it isn't counted here. Nothing is built. Customers,
pay and XP are proposals for Julie.

## The headline

| | Count |
|---|---|
| Unique job mechanics | **7**, all existing (plus Town Hall's document delivery, the one exception) |
| New mechanics needed | **none** |
| Today's Level 11 assignments | 8 |
| New assignments that pass the workload rule | **94**: 76 firm, and 18 that wait on a Studio check |
| Level 11 assignments in all | **102** (or 84 if every check fails), plus 5 more if the Enterprise Center is included |
| Properties | 19: Commerce Park's 8, Motor Row's 7, Town Hall, the Commons, the Entrance and trail, Motor Row's walk |
| Customers | **17**: today's 7, the 4 Level 12 customers brought in at 11, and 6 new (18 with the Enterprise Center) |
| The most at once | about **100**, one player at each work area, once each assignment has its own work area (section 4) |

That's above Julie's 60–85 planning estimate. It isn't padded: each one passes a workload rule
(below), and the ones too small to count are listed as a reserve. Following her rule, none is
moved to a later level because there are many; all are Level 11. The firm 76 can be built in two
waves (section 5).

**The workload rule:** a job counts as a Level 11 assignment only if it's at least about
75 seconds of real work, like the shortest approved ones. That means roughly:
- floor sweeping: 100 spots or more;
- windows: 60 panes or more;
- leaves: 100 or more;
- pressure washing: 100 spots or more;
- mowing: 250 cells or more;
- litter cleanup: 20 pieces or more;
- detailing: one vehicle.

Smaller areas are merged with a neighbour or kept in reserve.

## 1. The mechanics, and where each is reused

| Mechanic | Today's Level 11 job | New assignments | Where |
|---|---|---|---|
| Floor sweeping (warehouse and interior) | Mr. Hayes's warehouse | 16 | every business with a usable floor, Town Hall |
| Window cleaning | Mrs. Becker's storefront | 12 (all need the pane test) | Commerce Park's glass fronts, Motor Row |
| Leaf blowing | Mr. Ortiz's frontage | 14 | forecourts, plazas, the lake path, the trail, Motor Row's walk |
| Pressure washing | Mr. Dawson's forecourt | 17 | yards, aprons, docks, lanes, the plaza |
| Lawn mowing | Mrs. Bennett's lawn | 9 | Star Laundry, Lakeside, the Commons (six sections), the Travel Center |
| Grounds and yard cleanup | Mr. Sawyer's lane | 21 | car parks, yards, lanes, the plaza, the trail |
| Vehicle detailing | Mr. Delgado's car | 5 | Sawyer's pickup, Lakeside's box truck, Economy Motors' rows, Premier's display cars |

Town Hall's document delivery stays the one Level 11 delivery.

## 2. Assignments, by property

**How to read the table:**
- **Targets** are World's estimates after clutter.
- **Time** is provisional: the approved job of the same mechanic, scaled by targets, to the
  nearest 15 s.
  - The anchors are Junction's sweep (163 spots, 120 s), the storefront windows (90, 150 s), the
    frontage leaves (168, 150 s), the forecourt wash (131, 180 s), Town Hall's lawn (582 cells,
    210 s), Sawyer's lane (28 pieces, 120 s) and the detail (one car, 150 s).
  - Every time is measured in Studio before any pay goes to Julie.
- **C** = waits on a Studio check (section 6).

Areas and coordinates are in World's audit, section 3.

### Commerce Park

| Property (customer) | New assignments | Targets | Time | Notes |
|---|---|---|---|---|
| **Westbridge Produce** (Mr. Ortiz) | warehouse sweep: one rack aisle and the cross aisle | ~170 | 120 s | keep out the forklift and the sorting tables |
| | windows: south windows and the corner curtain wall **C** | 90 | 150 s | |
| | pressure wash: the forecourt | ~210 | 285 s | the same paving as his leaves: never both at once |
| | cleanup: the west car park and bin pad | ~21 | 90 s | |
| **Harvest Foods** (Mrs. Becker) | warehouse sweep: the three aisles | ~150 | 105 s | keep out the cold store |
| | leaves: the side strip, bike pad and beds | ~150 | 135 s | |
| | pressure wash: the back service strip and refrigeration yard | ~110 | 150 s | separate from the leaves (section 4) |
| | cleanup: the west car park and back walk | ~24 | 105 s | |
| **The Copper Spoon** (Ms. Moretti, see section 3) | sweep: the kitchen, storage and receiving, with the tasting room and lobby (one job, both floors) | ~100 | 75 s | |
| | windows: the front house **C** | ~78 | 135 s | the kitchen's windows are over the 12-stud limit |
| | leaves: the terrace, entry walk and staff path | ~100 | 90 s | |
| | pressure wash: the service yard and the van court floor | ~200 | 270 s | |
| | cleanup: the west car park | ~20 | 90 s | |
| **Sawyer Lumber** (Mr. Sawyer) | sweep: the store's aisles and the warehouse | ~120 | 90 s | |
| | leaves: the forecourt pavers | ~180 | 165 s | |
| | pressure wash: half the car park | ~160 | 225 s | |
| | cleanup: the car park | ~21 | 90 s | |
| | cleanup: the outdoor yard and staff lot | ~21 | 90 s | with today's lane, three players for Mr. Sawyer at once |
| | detailing: the Sawyer pickup | 1 | 150 s | ready: it carries `Vehicle` |
| **Junction Freight & Parcel** (Mr. Hayes) | windows: the office curtain wall and east face **C** | 90 | 150 s | |
| | pressure wash: the dock apron's north half | ~160 | 225 s | |
| | cleanup: the rear lane and courier lane | ~37 | 165 s | |
| | cleanup: the truck court | ~34 | 150 s | |
| **Star Laundry** (Mrs. Chen) | plant sweep: the clean and soiled sides | ~125 | 90 s | |
| | windows: the office, north and east faces **C** | 90 | 150 s | |
| | leaves: the front plaza, its walk, half the lawn | ~140 | 120 s | |
| | pressure wash: the transfer yard and bin pad | ~140 | 195 s | |
| | mowing: the front lawn on Gateway Drive | ~300 | 105 s | |
| | cleanup: the east lot | ~20 | 90 s | not the transfer yard, which is washed |
| **Brightwater Linen** (Ms. Vasquez) | hall sweep: the rack aisles and dispatch lanes | ~120 | 90 s | keep out the soiled room |
| | windows: the east curtain wall and ribbon windows **C** | 90 | 150 s | |
| | pressure wash: half the van lane | ~135 | 180 s | |
| | cleanup: the east lot and back walk | ~20 | 90 s | |
| **Lakeside Event Rentals** (Ms. Parker) | sweep: the warehouse aisles, with the showroom (one job) | ~175 | 120 s | keep out the wash bay and repairs |
| | windows: the storefront **C** | 90 | 150 s | |
| | leaves: the forecourt pavers | ~130 | 120 s | |
| | pressure wash: half the van apron | ~125 | 165 s | |
| | mowing: the tent-yard and side lawns | ~250 | 90 s | |
| | cleanup: the staff yard and the east lot | ~33 | 135 s | |
| | detailing: the box truck at dock 3 **C** | 1 | to measure | ready (`Vehicle`), but bigger than a car |

### The Commons, Town Hall and the trail

| Property (customer) | New assignments | Targets | Time | Notes |
|---|---|---|---|---|
| **Town Hall** (Mrs. Bennett) | sweep: the lobby and municipal hall (y 2.6) | ~135 | 105 s | |
| | leaves: the brick forecourt and the walk | ~185 | 165 s | |
| | pressure wash: the portico deck, ramp and part of the forecourt | ~210 | 300 s | trimmed to about 5 minutes; the same paving as the leaves |
| | cleanup: the walk and back stoop | ~25 | 105 s | off the lawn, so nobody cleans where someone mows |
| **Westbridge Commons** (a new parks customer) | mowing: six sections of the event lawn | ~560–750 each | 195–270 s | six players at once; the section under Ms. Parker's event layout uses her property |
| | cleanup: the plaza's west half | ~29 | 120 s | |
| | cleanup: the plaza's east half | ~29 | 120 s | |
| | cleanup: the lake path | ~27 | 120 s | |
| | leaves: the lake path under the trees **C** | ~165 | 150 s | |
| | pressure wash: a section of the plaza pavers | ~160 | 225 s | |
| **The Entrance and Maple Creek Trail** (the parks customer) | cleanup: four trail sections | ~20 each | 90 s each | four players at once |
| | leaves: the trail under the willows and the grove **C** | ~160 | 150 s | |

### Motor Row

These are from Executive Development's audit. It gives sizes but no target counts, so the times
come from the Studio count.

| Property (customer) | New assignments | Notes |
|---|---|---|
| **Westbridge Travel Center** (Mr. Dawson) | the diesel lanes' pressure wash (the largest); the store's sweep; the store's front windows **C**; mowing the lot-line and curve lawns; leaves and needles; the truck-parking cleanup | 6. The coolers' glass is inside, so it doesn't count |
| **Westbridge Commercial Motors** (new manager) | the showroom windows **C**; the showroom sweep; the truck shop sweep; the service apron wash; leaves | 5 |
| **Motor Row Collision & Recovery** (new manager) | the reception windows **C**; the body shop sweep (never the paint booth); the apron and lane wash; the recovery yard cleanup; leaves | 5 |
| **Westbridge Auto Service** (new manager) | the service hall sweep; the office windows **C**; the yard and drive wash; the yard cleanup | 4 |
| **Precision Auto Spa** (Mr. Delgado) | the pay lanes and vacuum bays' wash (the pay-lane queue kept clear); the detailing building's sweep; leaves | 3 |
| **Economy Motors** (new manager) | detailing the east row **C** and the west row **C**; the pavilion windows **C**; the sales floor sweep; the lot's pressure wash (the turning area kept clear) | 5 |
| **Premier Automotive** (new manager) | the showroom glass **C** (full height: it may be over the 12-stud limit); the showroom floor sweep; the display plaza wash (round the people's way and the turntable); the display cars' detailing **C**; leaves | 5 |
| **Motor Row's public walk** (the parks customer) | leaf blowing along the walk | 1 |

### If Julie includes it: the Enterprise Center (a building manager)

It opens for Levels 14 to 20, but its grounds are finished. Julie's rule says not to move
maintenance later just because there's a lot of it, so here it is, for her call:
- the atrium and lift lobby sweep (~135, 105 s);
- leaves on half the forecourt (~200, 180 s);
- a pressure wash on a side walk (~220, 300 s);
- cleanup on the forecourt, and on the side walks and the circle's walk.

That's 5. Its glass is one pane from 2 to 21 studs, so it can't be cleaned.

### The reserve (too small, or not with today's mechanics)

**Too small, or a second floor:**
- Produce's and Harvest Foods' front-of-house sweeps;
- Star Laundry's office;
- Sawyer's timber shed, and its lawn (about 50 s);
- Junction's forecourt leaves (~80);
- Brightwater's plaza leaves (~60);
- the Commons' shelters (~60) and bandstand cleanup;
- the bridge sidewalks' wash (~70);
- Economy Motors' prep garage.

**Waits on something else:**
- Harvest Foods' truck, when one is parked there;
- Sawyer's box truck;
- the Copper Spoon's, Lakeside's and Junction's vans (a `Vehicle` attribute first);
- the boulevard medians' mowing (if nothing drives there; T&L's answer);
- more lawn on the Commons' green (after World's survey).

**Not possible with today's mechanics:**
- Commercial Motors' display-row wash (pressure washing doesn't wash vehicles);
- Collision's handover wash and Auto Service's ready line (they need parked cars carrying `Vehicle`);
- the Spa's interior detail (detailing has no interior step);
- the Travel Center's restrooms (only if house cleaning's targets fit a restroom).

**Over the 12-stud window limit:** Town Hall, Sawyer's south windows, the Copper Spoon's kitchen.
The limit stays at 12 for every building. It also decides Maplewood's house windows, so raising
it would make live Maplewood jobs longer for the same pay. A limit for single Westbridge buildings
would come only after a Studio check that the pole really reaches.

## 3. Customers (for Julie's approval)

| | Customers |
|---|---|
| **Today's Level 11** (7) | Mr. Ortiz, Mrs. Becker, Mr. Sawyer, Mr. Hayes, Mrs. Bennett, Mr. Dawson, Mr. Delgado |
| **Level 12's four, brought in at Level 11** (proposed) | Ms. Moretti (The Copper Spoon), Mrs. Chen (Star Laundry), Ms. Vasquez (Brightwater Linen), Ms. Parker (Lakeside) |
| **New** (6) | a parks customer for the Commons, the trail and Motor Row's walk; managers for Commercial Motors, Collision & Recovery, Auto Service, Economy Motors and Premier |
| **If the Enterprise Center is included** | its building manager |

**Why bring Level 12's four in at 11:** their businesses have the maintenance Julie wants at
Level 11. Her rule keeps it there, and a second customer at the same business would only crowd
Contacts. Their logistics jobs stay at Level 12.
- **The cost:** their four introductions move from Level 12 to Level 11 and need new wording
  (Gameplay drafts it for her).
- Level 12 then brings new work from customers the player already knows, rather than new names.

**The parks customer rather than Mrs. Bennett:** the Commons and trail alone have 17
assignments. Calls skip the last caller when someone else has the same work, so spreading the
work across more customers keeps calls varied.

New customers need a name of the form Mr., Mrs. or Ms. plus a surname, and Julie's portrait.
Contacts show initials until then.

## 4. What Gameplay builds (config, not new mechanics)

1. **Each assignment has its own work area.**
   - Today washing reuses the business's leaf areas, and one address has one leaf place, one
     floor and one lock for windows, leaves and washing.
   - Washing gets its own areas. One address can hold several floors, leaf places and wash places,
     and each assignment holds only its own area.
   - Two that share paving (Mr. Ortiz's forecourt, Town Hall's forecourt) still wait for each other.
2. **Shared chances, by mechanic.**
   - A mechanic's Westbridge assignments together come up about as often as one other job, as
     deliveries do (`Calls.FAMILIES`).
   - Calls rotate between activities first, then between properties. The same assignment doesn't
     ring twice in a row, and Maplewood's work in the window isn't crowded out.
   - The six-level window, its fallback and Preferred Work work as they do now.
3. **Where the job is:** each call carries its own `place` and `district`. Department 12 has the
   field names.
4. **The call lines:** each assignment's call names its area, in the existing style, and new
   customers get their own lines.

## 5. Order

1. **Now (in Studio first):** the approved 17 jobs, the save fixes and the fallback.
2. **Wave A,** no new customers needed:
   - the firm assignments at today's customers' properties: Produce, Harvest Foods, Sawyer,
     Junction, Town Hall, the Travel Center and the Spa;
   - that's 28, plus their **C** items once checked.
3. **Wave B,** after Julie's answers in section 3: Level 12's four properties, the parks customer's
   Commons and trail, Motor Row's five managers, and the Enterprise Center if she wants it.
4. **For each wave:**
   - place the areas;
   - measure each job's time in Studio with a character;
   - bring the pay and XP to Julie at Level 11's approved rate (about $125 and 50 XP per estimated
     minute);
   - nothing is raised to make up for the travel allowance.

## 6. Studio checks before building

**World (read-only, its next turn):**
- the window pane test on each building, with spot counts and paths;
- the vans' `Vehicle` attribute, and whether roofs block their tops;
- the leaf raycast under trees on the lake path and the trail;
- the Commons' clear lawns.

**For Motor Row, Gameplay asks to have the same pane test run on its buildings**, plus whether the
dealers' display cars carry `Vehicle`. Everything is read-only, and nothing touches the buildings.

**T&L:**
- the academy's audit;
- whether anything drives on the boulevard medians.

**Gameplay:** each work area walked with a character, clear of the drive aisles, the Spa's queue,
Premier's people's way and Economy Motors' turning area (Motor Row's section 13).
