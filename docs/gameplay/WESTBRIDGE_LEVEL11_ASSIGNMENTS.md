# Westbridge Level 11: the consolidated assignment inventory (Gameplay, 2026-12-19, late)

**For:** Julie, through Executive Development. This is the one inventory she asked for on
2026-12-19: Commerce Park, Motor Row, the municipal places and the CDL Academy together.

**Built from:**
- World's audit, [LEVEL_11_WORK_AREAS.md](../world/LEVEL_11_WORK_AREAS.md). This uses its second
  version (5ccddcf), with each area's extent, height, open area, keep-outs and conflicts. The first
  version (265e219) is replaced.
- Executive Development's [MOTOR_ROW_LEVEL11_JOB_AUDIT.md](../world/MOTOR_ROW_LEVEL11_JOB_AUDIT.md).
- T&L's [ACADEMY_LEVEL11_WORK_AREAS.md](../world/ACADEMY_LEVEL11_WORK_AREAS.md) (08e196e), and
  T&L's answer on the boulevard medians (nothing drives on them).
- The method, [WESTBRIDGE_LEVEL11_PROPERTY_AUDIT.md](WESTBRIDGE_LEVEL11_PROPERTY_AUDIT.md).

**No double-counting:** World's audit leaves the academy to T&L, and none of World's or Motor Row's
areas lies on the academy's site (x −698..−594, z −876..−460). Each place is counted once, in the
area it's listed under below.

Nothing is built. Customers, pay and XP are proposals for Julie.

## The headline

**Status words:**
- **Confirmed:** the area is set from the builders' own coordinates and passes the workload rule.
  Like every area, it's walked with a character when its marker is placed (section 6).
- **Studio check (C):** it waits on one named check in Studio (a window's reach, a vehicle's
  attribute, the leaves under trees, a measured time). If the check fails, it goes to the reserve.
- **Vehicle rule (V):** its area is, or will be, vehicle ground: docks, drives, lanes, or the
  academy's training yard. It's released when the vehicle safety rule
  ([VEHICLE_SAFETY_RULE.md](VEHICLE_SAFETY_RULE.md)) covers it and its area is checked as safe.

| | Commerce Park | Motor Row | Municipal | CDL Academy | **In all** |
|---|---|---|---|---|---|
| Properties | 8 | 7 | 5 | 1 | **21** |
| New assignments | 63 | 40 | 31 | 17 | **151** |
| Confirmed | 32 | 24 | 29 | 4 | **89** |
| Studio check (C) | 7 | 16 | 2 | 2 | **27** |
| Vehicle rule (V) | 24 | — | — | 11 (3 also need a check) | **35** |

- **Unique mechanics: 7**, all existing (section 1), plus Town Hall's document delivery. **No new
  mechanic is needed**, the academy included.
- **Today's Level 11 assignments:** 8, so **159** Level 11 assignments in all. If every check
  failed and nothing were released, 97.
- **If the Enterprise Center is included:** 6 more, all confirmed.
- **Municipal** is Town Hall, the Commons, the Entrance and Maple Creek Trail, Motor Row's public
  walk and the boulevard medians.
- **Customers:** **18**: today's 7, the 4 Level 12 customers brought in at 11, and 7 new (19 with
  the Enterprise Center). Section 3.
- **The most at once:** about 150, one player at each work area. Some areas share ground and wait
  for each other.

**What changed since the first version (8f88dd8):**
- **The academy** is in: 17 assignments from T&L's 21 areas (section 2).
- **Big properties are split into manageable jobs**, as Julie asked (section 2, "How big properties
  are split"). Economy Motors' 13 cars are 7 detailing jobs of two cars, not two rows. Premier's 6
  display cars are 3 jobs.
- **The boulevard medians are released:** T&L confirmed nothing drives on them. They're one
  confirmed mowing job, kept 3 studs back from each median's ends.

That's well above Julie's first 60–85 planning estimate. It isn't padded:
- each one passes the workload rule below;
- rooms too small on their own are merged with their neighbour, or held in a reserve list.

Following her rule, none is moved to a later level: all of them are Level 11, built in waves
(section 5).

**The workload rule:** an assignment needs at least about 70 seconds of real work, like the
shortest approved jobs.
- **How targets are worked out:** from World's open areas, by each job's own layout rules: per
  square stud, 0.069 dust spots, 0.14 leaves, 0.18 wash spots, a quarter of a mowing cell, and
  about 0.011 pieces of litter.
- **How times are worked out:** from the approved job of the same mechanic, scaled by targets:
  - Junction's sweep: 163 spots, 120 s;
  - the storefront windows: 90 spots, 150 s;
  - the frontage leaves: 168, 150 s;
  - the forecourt wash: 131, 180 s;
  - Town Hall's lawn: 582 cells, 210 s;
  - Sawyer's lane: 28 pieces, 120 s;
  - the detail: one car, 150 s.
- **The ceiling:** nothing over about 5 minutes. Bigger areas are split into sections.

## 1. The mechanics, and where each is reused

The counts are the 116 confirmed and Studio-check assignments. The 35 held for the vehicle rule are
in section 4.

| Mechanic | Today's Level 11 job | New assignments | Where |
|---|---|---|---|
| Floor sweeping | Mr. Hayes's warehouse | 20 | Commerce Park's warehouses and plants, Town Hall, Motor Row's showrooms, shops and halls, the academy's two floors |
| Window cleaning | Mrs. Becker's storefront | 13 (all need the pane test) | Commerce Park's glass fronts, Motor Row, the academy's front |
| Leaf blowing | Mr. Ortiz's frontage | 19 | forecourts, plazas, gardens, the lake path, the trail, Motor Row |
| Pressure washing | Mr. Dawson's forecourt | 20 | service yards, car parks, the plaza, the bridge, Motor Row's aprons and lanes, the academy's covered walk and securement station |
| Lawn mowing | Mrs. Bennett's lawn | 13 | Star Laundry, Lakeside, the Commons, the Travel Center, the boulevard medians |
| Grounds and yard cleanup | Mr. Sawyer's lane | 20 | car parks, yards, the plaza, the lake path, the trail, Motor Row's yards, the academy's frontage walk |
| Vehicle detailing | Mr. Delgado's car | 11 | Lakeside's box truck, Economy Motors' cars (7), Premier's display cars (3) |

## 2. Assignments, by property

**How to read the tables:**
- **Targets** are worked out from World's open areas, by the job's own rules.
- **Time** is provisional, to the nearest 15 s. Every one is measured in Studio before any pay goes
  to Julie.
- **C** = waits on a Studio check (section 6).

Coordinates, keep-outs and conflicts are in World's audit, by its row numbers (①, ② and so on).

### Commerce Park

| Property (customer) | New assignments | Targets | Time | Notes |
|---|---|---|---|---|
| **Westbridge Produce** (Mr. Ortiz) | ① warehouse sweep A: the racked half | ~136 | 105 s | |
| | ② warehouse sweep B | ~104 | 75 s | |
| | ④ windows **C** | 90 | 150 s | |
| | ⑤ forecourt wash | ~216 | 300 s | the same paving as his FrontageLeaves: never both at once |
| | ⑦ west lot cleanup (the stalls, never the Loop) | ~21 | 90 s | |
| **Harvest Foods** (Mrs. Becker) | ① warehouse sweep A: the pick aisles | ~97 | 75 s | |
| | ② warehouse sweep B | ~117 | 90 s | |
| | ④ south strip leaves | ~140 | 120 s | |
| | ⑤ back service strip wash | ~124 | 165 s | |
| | ⑦ west lot cleanup | ~18 | 75 s | |
| **The Copper Spoon** (Ms. Moretti, section 3) | ①+② kitchen and back of house sweep (one job) | ~122 | 90 s | |
| | ④ windows **C** | ~78 | 135 s | |
| | ⑤ terrace and walks leaves | ~125 | 105 s | |
| | ⑥ service yard wash | ~77 | 105 s | |
| | ⑧ west lot cleanup | ~18 | 75 s | |
| **Sawyer Lumber** (Mr. Sawyer) | ①+② warehouse and store sweep (one job) | ~118 | 90 s | |
| | ④ forecourt leaves | ~202 | 180 s | |
| | ⑤ car park wash, in two halves | ~167 each | 225 s each | two assignments |
| | ⑧ car park cleanup | ~21 | 90 s | shares the car park with the washes |
| | ⑨ yard and staff lot cleanup | ~21 | 90 s | with today's lane, three players for Mr. Sawyer at once |
| **Junction Freight & Parcel** (Mr. Hayes) | ② windows **C**: 6 panes, the office's south curtain wall and the drivers' window | ~82 | 135 s | proposal for Julie: about $280 and 115 XP, measured first. The 4 panes on the office's east face (x −226) stand in the courier lane and wait for its release (Executive Development, under Julie's vehicle rule, 2026-12-19). At the release, they rejoin this job or become a small one of their own, with pay and XP for Julie either way |
| | ③ forecourt leaves | ~83 | 75 s | the rest of Junction is on its lanes and docks (section 4) |
| **Star Laundry** (Mrs. Chen) | ①+② plant sweep, clean and soiled sides (one job) | ~131 | 90 s | |
| | ④ windows **C** | 90 | 150 s | |
| | ⑤ front garden leaves, in two halves | ~157 each | 135 s each | two assignments; they share the lawn with the mowing |
| | ⑧ front lawn mowing | ~318 | 120 s | |
| | ⑨ east lot cleanup | ~17 | 75 s | |
| **Brightwater Linen** (Ms. Vasquez) | ①+② hall sweep (one job) | ~110 | 75 s | |
| | ③ windows **C** | 90 | 150 s | |
| | ④ plaza leaves | ~91 | 75 s | |
| | ⑦ east lot and rear cleanup | ~23 | 90 s | |
| **Lakeside Event Rentals** (Ms. Parker) | ①+② warehouse sweep (one job) | ~113 | 90 s | |
| | ④ windows **C** | 90 | 150 s | |
| | ⑤ forecourt leaves | ~136 | 120 s | |
| | ⑧ tent-yard and side lawn mowing | ~408 | 150 s | |
| | ⑨+⑩ staff yard and east lot cleanup (one job) | ~33 | 135 s | a 6.2-high screen stands between them. If World's Studio walk finds a player can't pass its end gaps, this becomes the east lot alone (~17, 75 s) and the staff yard goes to reserve; the count is the same |
| | ⑪ box truck detailing, at dock 3 **C** | 1 | to measure | bigger than a car: the check is whether a player reaches its top |

### The Commons, Town Hall and the trail

| Property (customer) | New assignments | Targets | Time | Notes |
|---|---|---|---|---|
| **Town Hall** (Mrs. Bennett) | ①+② lobby and municipal hall sweep (one job, at y 2.6) | ~139 | 105 s | |
| | ④ forecourt leaves | ~189 | 165 s | |
| | ⑤ portico deck and ramp wash | ~68 | 90 s | apart from the forecourt's leaves |
| **Westbridge Commons** (Ms. Tran) | event lawn mowing: 8 sections | ~560 each | 195 s each | 8 assignments. The 2 under Ms. Parker's event layout use her EventSetup property, so they're never mowed during an event |
| | ⑧ gravel ring cleanup | ~26 | 105 s | also held during an event |
| | ⑨ club plaza leaves, east half, in two sections | ~274 each | 240 s each | 2 assignments |
| | ⑩ club plaza wash, west half, in 30 × 30 sections | ~176 each | 240 s each | 4 assignments |
| | ⑫ ⑬ plaza cleanup, west and east halves | ~44 each | 195 s each | 2 assignments; each half shares its ground with the leaves or the washes |
| | ⑭+⑮ south green mowing, both sides of the Town Hall walk (one job) | ~438 | 165 s | |
| | ⑯ lake path cleanup | ~33 | 135 s | |
| | ⑰ lake path leaves **C** | ~168 | 150 s | the leaves' raycast under the trees |
| **The Entrance and Maple Creek Trail** (Ms. Tran) | ①–④ trail cleanup, four sections | ~25 each | 105 s each | 4 assignments |
| | ⑤ trail leaves **C** | ~165 | 150 s | as the lake path |
| | ⑥ bridge sidewalks wash | ~74 | 105 s | |
| **The boulevard medians** (Ms. Tran) | World's ⑦: mowing the 5 planted medians (one job), each kept 3 studs back from its ends | ~388 | 135 s | released: T&L confirmed nothing drives on them. The ends stay clear because people cross and vehicles turn at the gaps. If Westbridge gets traffic later, T&L checks again |

### Motor Row

From Executive Development's audit. It gives sizes, not target counts, so the times come from the
Studio count. Every Motor Row vehicle carries `Vehicle` (Executive Development), which is all
detailing needs.

| Property (customer) | New assignments | Count |
|---|---|---|
| **Westbridge Travel Center** (Mr. Dawson) | the diesel lanes' wash (the largest); the store's sweep; the store's front windows **C** (the coolers' glass is inside, so it doesn't count); mowing the lot-line and curve lawns; leaves and needles; the truck-parking cleanup | 6 |
| **Westbridge Commercial Motors** (Mr. Turner) | the showroom windows **C**; the showroom sweep; the truck shop sweep; the service apron wash; leaves | 5 |
| **Motor Row Collision & Recovery** (Ms. Jensen) | the reception windows **C**; the body shop sweep (never the paint booth); the apron and lane wash; the recovery yard cleanup; leaves | 5 |
| **Westbridge Auto Service** (Mr. Ellis) | the service hall sweep; the office windows **C**; the yard and drive wash; the yard cleanup | 4 |
| **Precision Auto Spa** (Mr. Delgado) | the pay lanes and vacuum bays' wash (the pay-lane queue kept clear); the detailing building's sweep; leaves | 3 |
| **Economy Motors** (Ms. Young) | detailing the 13 cars on show in pairs of neighbours, 7 jobs **C** (six of two cars and one of one); the pavilion windows **C**; the sales floor sweep; the lot's wash (the turning area kept clear) | 10 |
| **Premier Automotive** (Mr. Quinn) | the showroom glass **C** (full height: it may be over the 12-stud limit); the floor sweep; the display plaza wash (round the people's way and the turntable); detailing the 6 display cars in 3 pairs **C** (the 4 on show as two pairs, the 2 plinth cars as one, with a reach check on the plinths); leaves | 7 |
| **Motor Row's public walk** (Ms. Tran) | leaf blowing along the walk | 1 |

Each detailing job has one point per car, set in Studio nearer its own car than any other.
Detailing takes the nearest vehicle to its point.

### How big properties are split (Julie, 2026-12-19)

Julie asked for manageable jobs on big properties, "for example, washing Economy Motors' 13
display vehicles could be divided into smaller assignments". The rules:
- **No job is over about 5 minutes.** A bigger area is split into sections of neighbouring ground,
  each its own job.
- **Detailing is one or two vehicles a job.** Mr. Delgado's approved detail is one car in 150 s, so
  two neighbours make about 5 minutes. If the Studio measure puts a pair over 5 minutes, it becomes
  two single-car jobs. Economy Motors: 7 jobs; Premier: 3; the academy's fleet: 3.
- **Washing, mowing and leaves are split into sections:**
  - Sawyer's car park wash, in halves;
  - the Commons' plaza wash in 4 sections and its event lawn in 8;
  - the academy's truck court wash in 5.
- **Motor Row is sized by the Studio count.** Its audit gives sizes, not targets. Any of its washes
  over 5 minutes is split the same way when it's measured, so Motor Row's count may grow. The
  Travel Center's diesel lanes are the most likely.
- **Why it helps:** several players can work one property at once, calls rotate between more
  jobs, and no call asks for a quarter of an hour on one task.

### The Transportation & Logistics Academy (site 36)

From T&L's audit (its row numbers ①–㉑). There's no customer today: the academy isn't a business.
Its customer is Mrs. Ingram, the academy's facilities manager (approved, section 3). T&L's 21 areas make 17
jobs: rooms too small alone are merged, and three go to the reserve.

| Assignment | Targets | Time | Status and notes |
|---|---|---|---|
| ①+②+③ ground floor sweep: the lobby, the briefing room, the break room and corridor (one job) | ~106 | 75 s | **confirmed**. Each room alone is under 30 s |
| ⑤+⑥+⑦ first floor sweep: both classrooms, the offices, the corridor and the lounge (one job) | ~117 | 90 s | **confirmed** |
| ⑬ covered walk wash | ~90 | 120 s | **confirmed** |
| ⑲ securement station wash | ~198 | 270 s | **confirmed**, kept to x −623 and east, clear of the inspection lane |
| ⑧ front glass, either side of the entrance, its transom and one window | ~84 | 135 s | **C**: the pane test (about 190 of glass) |
| ⑯ frontage walk cleanup, the south part | ~13 | about 55 s by targets | **C**: a 280-stud strip, so walking adds time the targets don't show. Measure it; under 70 s, it goes to the reserve |
| ⑩+⑪+⑫ warehouse sweep: the racks, the staging lanes and the van bay (one job) | ~104 | 75 s | **V**: the staging lanes are by the docks, and vans will drive in at the van bay's door once the courses run |
| ⑭+⑮+⑰ car park cleanup: both rows and the north walk (one job) | ~29 | 120 s | **V**: it crosses the car park's aisle and gate 1's mouth. Each row alone is about 55 s |
| ⑱ pine needles under the 24 pines | ~179 | 165 s | **V**: the skills pad's west edge, where testers drive today |
| ⑳ truck court wash, in 5 sections | ~178 each | 240 s each | **V**: gate 2's turns and the docks' approach. 5 jobs |
| ㉑ fleet detailing, in 3 pairs: the vans, the box trucks, the day cabs with pups | 2 vehicles each | to measure | **V and C**: the fleet will move once the courses run. The check: each vehicle carries `Vehicle` (detailing takes any vehicle that does), and a player reaches the box trucks' and cabs' tops. 3 jobs |

**Two players at once:** the ground floor against the first floor, the warehouse against the car
park, and the walks against the securement station (T&L's pairs).

**Markers:** the academy's builder is T&L's. Gameplay's markers go in its own marker folder, or
through T&L, and never touch the academy. The academy keeps `PlannedJobType` only.

### If Julie includes it: the Enterprise Center (a building manager)

It opens for Levels 14 to 20, but its grounds are finished. Julie's rule says not to move
maintenance later just because there's a lot of it, so it's here for her call. 6 assignments:
- ① the atrium sweep (~166, 120 s);
- ②+③ the two wing sweeps (one job, ~166, 120 s);
- ④ leaves on the forecourt's west half (~202, 180 s);
- ⑤ a side walk's wash (trimmed to about 300 s);
- ⑥ the forecourt cleanup (~34, 150 s);
- ⑦ the walks cleanup (~34, 150 s).

Its glass is one pane from 2 to 21 studs, so there are no window jobs.

### The reserve

**Too small on their own** (under about 70 s, with no neighbour to merge with):
- Produce's front hall; Harvest Foods' front of house; the Copper Spoon's front of house;
- Sawyer's timber shed, and its lawn (about 55 s);
- Junction's south hub and courier lane;
- Star Laundry's office; Lakeside's showroom;
- Town Hall's records room, and its forecourt cleanup (just under, at about 69 s);
- the bandstand and pavilion sweeps, which are about 50 s even together;
- the Enterprise Center's circle walk;
- the academy's frontage walk, south part, if its measure is under 70 s.

**The academy's others:**
- the restrooms (only if house cleaning's targets fit, as at the Travel Center);
- the north windows, worked from the Linear Park, until the park is built;
- the glazed corner (0.8 to 26.6) and the warehouse's high windows (22.6 to 25.6), over the 12-stud
  limit.

**Not with today's vehicles:**
- Harvest Foods' truck, once one is parked there;
- Commercial Motors' display-row wash (pressure washing doesn't wash vehicles);
- Collision's handover wash and Auto Service's ready line (they need parked cars);
- the Spa's interior detail (detailing has no interior step);
- the Travel Center's restrooms (only if house cleaning's targets fit).

**Over the 12-stud window limit:** Town Hall, Sawyer's south windows and the Copper Spoon's kitchen.
- The limit stays at 12 for every building, because it also decides Maplewood's house windows.
  Raising it would make live Maplewood jobs longer for the same pay.
- A limit for single Westbridge buildings would come only after a Studio check that the pole really
  reaches.

## 3. Customers (for Julie's approval)

| | Customers |
|---|---|
| **Today's Level 11** (7) | Mr. Ortiz, Mrs. Becker, Mr. Sawyer, Mr. Hayes, Mrs. Bennett, Mr. Dawson, Mr. Delgado |
| **Level 12's four, brought in at Level 11** (proposed) | Ms. Moretti (The Copper Spoon), Mrs. Chen (Star Laundry), Ms. Vasquez (Brightwater Linen), Ms. Parker (Lakeside) |
| **New** (7, approved by Julie on 2026-12-19) | Ms. Tran, Westbridge's parks supervisor (the Commons, the trail, Motor Row's walk and the boulevard medians); Mr. Turner (Commercial Motors); Ms. Jensen (Collision & Recovery); Mr. Ellis (Auto Service); Ms. Young (Economy Motors); Mr. Quinn (Premier); Mrs. Ingram, the academy's facilities manager |
| **If the Enterprise Center is included** | its building manager |

Julie approved the seven names and profiles on 2026-12-19. They're in
[CUSTOMER_PORTRAIT_REGISTER.md](CUSTOMER_PORTRAIT_REGISTER.md), Part 1, "Approved: the seven new
customers". Julie: "Continue using initials until the portraits are uploaded and verified."
- **Their portraits are uploaded and verified** (Executive Development, 2026-12-19; the register's
  Part 1, 48b61fd).
- **None of the seven is in `Config/NPCs` yet.** Each one's record goes in with their first jobs, in
  the expansion build (section 5), and carries its verified portrait from the start. So no initials
  are ever shown for them.

**Why bring Level 12's four in at 11:**
- Their businesses have the maintenance Julie wants at Level 11, and her rule keeps it there.
- World's audit reads them as these properties' customers too.
- Their logistics jobs stay at Level 12.
- **The cost:** their four introductions move from Level 12 to Level 11 and need new wording.
  Gameplay drafts it for her.
- **The effect:** Level 12 then brings new work from customers the player already knows, rather
  than new names.
- **The alternative:** a second manager at each business, which means four more new customers.

**Ms. Tran rather than Mrs. Bennett** (approved: Julie, 2026-12-19, "a dedicated parks supervisor
makes sense given the number of public spaces and landscaping opportunities throughout
Westbridge"):
- The Commons, the trail, the walk and the medians have 28 assignments. Calls skip the last caller when someone
  else has the same work, so spreading the work across more customers keeps calls varied.

New customers need a name (Mr., Mrs. or Ms. plus a surname) and Julie's portrait. Contacts show
initials until then.

## 4. What Gameplay builds (config and rules, not new mechanics)

1. **Each assignment has its own work area.**
   - **Today:** washing reuses a business's leaf areas, and an address has one leaf place, one
     floor, and one lock for windows, leaves and washing.
   - **The change:**
     - washing gets its own areas;
     - an address can hold several floors, leaf places and wash places;
     - each assignment holds only its own area.
   - Assignments on the same ground still wait for each other: Mr. Ortiz's forecourt, Sawyer's
     car park, Star Laundry's front garden, and the Commons' plaza halves and event lawn.
2. **Shared chances, by mechanic.** *(2026-12-19, late: to be replaced. Julie's Level 11 playtest
   asks for more Westbridge, and this rule would hold it down. The proposed district share and
   rotation are in [LEVEL_11_CALL_VARIETY.md](LEVEL_11_CALL_VARIETY.md), section 4.)*
   - A mechanic's Westbridge assignments together come up about as often as one other job, as
     deliveries do (`Calls.FAMILIES`).
   - Calls rotate between activities first, then between properties.
   - The same assignment doesn't ring twice in a row, and Maplewood's work in the window isn't
     crowded out.
   - The six-level window, its fallback and Preferred Work work as they do now.
3. **The vehicle rule** (for the 35 held back). Julie approved developing it on 2026-12-19; the
   design is [VEHICLE_SAFETY_RULE.md](VEHICLE_SAFETY_RULE.md), with T&L.
   - Commerce Park's truck wells are where today's Level 11 deliveries dock. Its van lanes, van
     courts and aprons are drives too.
   - A job there needs a rule that it never runs while a vehicle uses the area, and never blocks a
     delivery.
   - Until then, these wait. **Commerce Park (24):**
     - the seven dock aprons' washes (12 assignments, in halves);
     - the Copper Spoon's van court;
     - Brightwater's van lane and Lakeside's van apron (2 each, in halves);
     - Star Laundry's transfer yard wash (Mrs. Chen, ⑥, about 144 spots and 195 s). It was confirmed,
       but T&L found it's the vans' ground too: open paving carrying Brightwater's van lane on to a
       marked van bay at Star's linen transfer door. It goes with its bin pad;
     - Junction's rear lane and truck court;
     - Sawyer's pickup in its lane;
     - the three delivery vans' detailing, at the Copper Spoon's van court, Junction's courier
       stand and Lakeside's apron. They stand where the vans drive. **They need `Vehicle` first:**
       World took it back out of their builders (35826da), so they carry none on disk or in Studio.
       When the rule lands, World puts it back (one line in each of the three builders, and a set
       in Studio at a World turn). Roofs don't block detailing, which casts only onto the
       vehicle's own parts. The box truck and the pickup already carry `Vehicle`.
   - **The academy (11):** the warehouse sweep, the car park cleanup, the pine needles, the truck
     court's 5 washes and the fleet's 3 detailing jobs (section 2).
   - **Released:** the boulevard medians. T&L confirmed nothing drives on them (section 2).
   - **Also under the rule** (Executive Development, under Julie's vehicle rule, 2026-12-19):
     - **today's Sawyer lane cleanup** (Mr. Sawyer's approved job) lies in Sawyer's drive-through
       lane. Once T&L checks the lane's zone, it pauses while any ridden bike or driven vehicle is
       in the lane, and resumes 5 s after. Nothing else about it changes;
     - **Junction's 4 east-face window panes** wait for the courier lane's release (section 2);
     - **Star Laundry's transfer yard wash** (Mrs. Chen, ⑥) adjoins Brightwater's van lane, and
       T&L found open paving between them. So it comes under one zone with the lane, the linen
       shuttle's whole path. It pauses while a ridden bike or driven vehicle is in it, and resumes
       5 s after. Nothing else about it changes. It's released with the others once its Studio walk
       is done.
   - **Parked rides** (T&L's design point, Executive Development, under Julie's vehicle rule,
     2026-12-19): a ride counts while someone is seated in it. A parked, empty one counts only in a
     dock zone, except the academy's fleet shed, where the parked fleet is what's washed. So a
     parked car or a tester's pickup never pauses a car park, court or lane job.
   - **The zones:** 27 in `Config/VehicleZones` (branch `gameplay/vehicle-safety`), all checked by
     T&L against the builders on disk.
   - Gameplay designs this rule with T&L, who own driving.
4. **Where the job is:** each call carries its own `place` and `district`. Department 12 has the
   field names.
5. **The call lines:** each assignment's call names its area, in the existing style, and new
   customers get their own lines.

## 5. Order

1. **Now, in Studio first:** the approved 17 jobs, the save fixes and the fallback.
2. **Wave A,** with no new customers:
   - the firm assignments at today's customers' properties: Produce, Harvest Foods, Sawyer,
     Junction, Town Hall, the Travel Center and the Spa;
   - that's 27, plus their **C** items once checked.
3. **Wave B,** the new customers' work:
   - approved on 2026-12-19: Ms. Tran's Commons, trail, walk and medians; Motor Row's five
     managers; Mrs. Ingram's 6 confirmed and checked academy jobs;
   - still waiting on Julie: Level 12's four properties at Level 11 (her A1), and the Enterprise
     Center (A4);
   - each job's pay and XP go to Julie before it's offered, as always.
4. **Wave C:** the 35 on drives, docks and the academy's yard, once the vehicle rule is in. Each is
   released when its area is checked as safe under the rule.
5. **For each wave:**
   - place the areas;
   - measure each job's time in Studio with a character;
   - bring the pay and XP to Julie at Level 11's approved rate (about $125 and 50 XP per estimated
     minute);
   - there's no travel allowance and no new-customer bonus (Julie, 2026-12-19): a job pays its
     own pay and the quality tip, and nothing else.

## 6. Studio checks before building (read-only)

- **The window pane test** on each building, with spot counts and paths. World's buildings'
  paths are in its audit. Executive Development agreed to Motor Row's being tested too.
- **The `Vehicle` attribute** on Lakeside's box truck, the three vans (none expected now) and
  Motor Row's cars, as they stand in Studio, with each one's size (for reach on a tall vehicle). World's scripts are ready
  (`world-l11-checks/` in the shared notes). Detailing takes any value, so only its presence matters. The Travel Center's module in
  Studio differs from disk.
- **The leaf raycast under trees**, on the lake path and the trail.
- **Every work area walked with a character**, clear of:
  - the docks and the Service Road;
  - the Loop and the east aisle;
  - the event layout;
  - the cycling loop;
  - the drive aisles, the Spa's queue, Premier's people's way and Economy Motors' turning area
    (Motor Row's section 13).

- **The academy:** each area walked clear of gate 2 and the court, the inspection lane, the return
  lane, the skills pad's coned lanes, and the docks and staging lanes (T&L's list).

**From T&L (answered 2026-12-19):** the academy's audit (08e196e), and nothing drives on the
boulevard medians.
