# The vehicle safety rule for Level 11 work areas (Gameplay, with T&L, 2026-12-19)

**For:** Julie, through Executive Development; T&L for the driving side.

**Julie (2026-12-19):** "Proceed with developing the vehicle safety rule." "Account for both
today's available vehicles and future commercial vans and trucks. We should not have to redesign
this system when commercial driving becomes available." "Release held assignments once their work
areas have been verified as safe."

**What it's for:** the 35 Level 11 assignments held because their work areas are, or will be,
vehicle ground ([WESTBRIDGE_LEVEL11_ASSIGNMENTS.md](WESTBRIDGE_LEVEL11_ASSIGNMENTS.md), section 4).
These are Commerce Park's truck wells, dock aprons, van lanes and courts, and the academy's court,
yard, car park and fleet. This is the design, for Julie and T&L to check.

**Built so far** (branch `gameplay/vehicle-safety`, c644daf, a1124c7, 80869e2, bfb2ff0 and 54ff894;
not on main or in Studio yet):
- `Config/VehicleZones`: the zones list, the margin, the game's own vehicle kinds, an optional list
  of library models, whether a parked ride counts, and the pure functions: overlap, a turned ride's
  box, the zones an area touches, busy, whether an area's zones are all checked, and what's wrong
  with a list.
- `VehicleSafetyService`: busy zones from `DrivingService.rides()` and ridden bikes, or a booking.
  A zone counts as clear only after 5 s clear. It has `isBusy`, `anyBusy`, `onChange`, `book` and
  `release`. If the list has a problem, every zone counts as busy. Nothing goes on the Player.
  With no zones listed, it does nothing.
- **The zones, checked by T&L** (2026-12-19, against the builders on disk; bfb2ff0 and 54ff894):
  all 27 checked.
  - **The academy's 13:** gate 2 with corner G, the court, the court's paving north-east of the
    building, the two dock doors, the van bay door, the inspection lane (to its painted ends), the
    return lane, the skills pad, the shed's bays, the van bay, the dock floor's staging lanes, the
    car park aisle and gate 1.
  - **Commerce Park's 14:** the seven truck wells, plus Junction's truck court, rear lane and
    courier lane, the Copper Spoon's van court with its way in, Lakeside's van apron, Brightwater's
    van lane carried on over Star Laundry's transfer yard (the linen shuttle's path), and Sawyer's
    lane.
  - **The wall and road rule:** a box beside a wall, the academy's fence or the Service Road stops
    3.5 short of it. Its margin then ends outside the wall, and passing traffic on the road never
    counts. A rig backing into a well reaches the well with its trailer first, so its own box
    covers the swing.
  - **The wells are sunk:** their pads are at −3.0, so their zones start at y −4.
  - **Not zones, on purpose:** the Service Road's length and the Loop. Nothing works on them, and as
    zones they'd pause every well and car park job for each passing bike.
  - **The tests:**
    - every held work area, and each well's floor, has at least one zone;
    - 12 confirmed neighbours are clear of all of them;
    - Junction's 4 east-face panes and Star Laundry's transfer yard are each under exactly one zone.
- **Parked rides (T&L's design point):** a ride counts while someone is seated in it. A parked, empty
  ride counts only in a dock zone, where the cleaning is under a parked truck. The fleet shed is a
  dock, but its parked fleet is what the fleet's jobs wash, so it doesn't count there.
  - **Without this:** one parked car would pause the car park's cleanup, and a tester's pickup left
    in the court would pause the court wash, until they left.
  - **Why it's safe:** DrivingService anchors a ride as its driver gets out, so an empty ride never
    moves.
- **A turned ride's box** is its half-size times the size of each of its directions, so a rig at an
  angle gets a bigger box, never a smaller one. A ridden bike's box is 3 studs each way, whichever
  way it points.
- **Two findings from the draft, decided** (Executive Development, under Julie's vehicle rule,
  2026-12-19; in the inventory, 52e4753):
  - **Today's Sawyer lane cleanup** (Mr. Sawyer's approved job) is in Sawyer's lane. Nothing drives
    there today: Sawyer's pickup is a parked prop. Once the lane's zone is checked, the job pauses
    while any ridden bike or driven vehicle is in the lane, and resumes 5 s after. Nothing else
    about it changes.
  - **Junction's windows:** the 4 panes on the office's east face (x −226) stand in the courier
    lane, so they wait for its release. The job is the other 6 panes for now: about 186 of glass,
    82 spots and 135 s. At the release, the 4 rejoin it or become a small job of their own.
- **A third finding, decided** (Executive Development, under Julie's vehicle rule, 2026-12-19; in
  the inventory): Star Laundry's transfer yard wash (Mrs. Chen, ⑥, about 144 spots and 195 s)
  adjoins Brightwater's van lane.
  - **What T&L found:** open paving, with nothing between them. The yard (x −348..−300,
    z −544..−530) carries Brightwater's van lane on to a marked van bay at Star's linen transfer
    door, and the vans shuttle linen between the two.
  - **So:** one zone covers the shuttle's whole path, z −572.5..−533.5, stopping 3.5 short of each
    building's wall. The yard wash, with its bin pad, is held under the rule like the others: it
    pauses while a ridden bike or driven vehicle is in the zone, and resumes 5 s after. It moved
    from confirmed to held in the inventory (89 confirmed, 35 held now).
- Tests: 323 pass. Still to build: the call check, the pause in each job, and the first releases
  (section 5).
- **When it can go into Studio:** after the driving fix is published. `DrivingService.rides()` is
  on disk only, on purpose: Studio keeps the driving fix's DrivingService so the fix publishes with
  nothing from Level 11 (Julie). T&L puts the new DrivingService into Studio then, or says yes to
  Gameplay doing it.

## What moves today, and later (T&L's facts, 2026-12-19)

- **Today:**
  - players ride bicycles (VehicleService);
  - testers drive the work pickup (DrivingService, the Drive test panel);
  - Level 11 deliveries are by bicycle only (`Config/Deliveries`);
  - Commerce Park's vans and box trucks, and the academy's fleet, are parked props;
  - Westbridge has no traffic.
- **Later:** players drive commercial vans and trucks through T&L's driving framework (the same
  DrivingService as the pickup). Truck deliveries dock in the wells, and the academy's courses
  run on its court, lanes, pad and docks.
- **The server already knows every vehicle that can move:** DrivingService has each ride and who's
  seated in it, VehicleService each ridden bike. The vehicle library gives each base model a
  `kind` (`Config/Vehicles.Kind`: Bicycle, Motorcycle, Car, Pickup, Luxury or Commercial) and a
  `class` (Personal or Commercial). The planned vans, box trucks and day cabs are library base
  models of kind Commercial, not kinds of their own (T&L).
- **A parked bike isn't counted,** only a ridden one. The bike's parking already refuses work areas
  (2 studs' clearance from any `WorkArea`, T&L).

## The rule in one line

A work area on vehicle ground is **busy** while a vehicle is in it or has booked it. A busy area
is never offered as a call, and a job already under way there **pauses**, never fails, until the
area is clear. A delivery or course never waits for a cleaning job.

## The parts

### 1. Vehicle zones (config, `Config/VehicleZones`)

Every piece of vehicle ground is a named box: x0..x1, z0..z1 and a height range. The boxes come
from the builders' coordinates in World's, Executive Development's and T&L's audits. **A box covers
the vehicles' swept path, not just the paving** (T&L): where a rig swings across a whole street at
a gate or corner (the academy's gate 2 and corner G), and the docks' backing approach. Each zone
has:
- **`uses`:** what it's for: a dock, a drive, a lane, a car park aisle, a court, a course;
- **`kinds`:** the vehicle kinds that use it, now and later, from `Config/Vehicles.Kind`. A truck
  well: Bicycle and Commercial. The academy's skills pad: Pickup and Commercial. **This is for
  checking only. Presence ignores kind:** any ride or ridden bike in the box makes it busy, since a
  pickup in a truck well is as much in a worker's way as a truck;
- **`ids`** (optional): if a zone ever needs some models of a kind but not others, say vans but not
  rigs, it lists library model names instead of a new kind;
- **`margin`:** how far around the box still counts, 3 studs unless T&L sets another. 3 is enough
  where the box already covers the approach.

T&L checks each zone's box, kinds and margin against the builders and against how the vehicles
actually move. That's the "verified as safe" step for the zone (section 4).

### 2. Each held assignment names its zones

Each of the 35 assignments' work areas lists the zones it overlaps. **The tests work the overlap
out from the boxes.** An assignment whose area touches a zone can't leave its zones unlisted, so a
zone can't be forgotten.

### 3. Busy: presence and bookings (server, `VehicleSafety`)

A zone is busy when either:
- **Presence:** a vehicle stands or moves inside its box plus margin. The server checks each
  second:
  - every ride DrivingService holds while someone is seated in it, and a parked, empty one only in
    a dock zone (a parked truck in a well blocks it; the fleet shed is the exception);
  - every bike VehicleService has someone riding, at its rider's position.

  This covers today's bikes and pickups, and any van or truck later, with no change: they're all
  DrivingService rides.
- **Booking:** a job that will bring a vehicle in books the zone first, from when it's accepted
  until the vehicle has left. `VehicleSafetyService.book(zone, player)` and `release(zone, player)`, the
  way JobService reserves properties today. Nothing books today. When truck deliveries and the
  academy's courses are built, their jobs call `book` for their dock or course zones: that's the
  one line they add, and nothing in this rule changes.

Nothing goes on the Player. The busy state stays on the server, and the worker hears about a pause
through the job's own messages (no new replicated player data, per the attribute budget's rule).

### 4. What a busy zone does

- **Calls:** CallService doesn't offer a held assignment while any of its zones is busy, the same
  check as a property already in use (`available`). The six-level window's fallback just finds
  other work.
- **A job under way:**
  - **It pauses.** The job's targets in that area stop counting, the area's marker shows a pause,
    and the worker is told, for example: "A van is coming into the court. The wash waits until
    it's clear."
  - **It resumes** by itself when the zone has been clear for 5 seconds.
  - Paused time doesn't count against the job's timing measures.
  - **Never a failure or a penalty:** a pause never cancels, fails or costs a star.
  - **A long pause** (proposal for Julie): after 2 minutes paused, the worker may hand the job back
    with no star lost, for the work done so far or none (her call). Nothing else changes about pay.
- **The vehicle side** (T&L's, later): T&L leans towards a notice on the driver's screen when
  entering a zone where someone is working ("Someone's working here: take it slowly"), and no hard
  speed limit yet. T&L decides when vans and trucks are designed. The worker's job pausing comes
  first, and doesn't depend on it.

### 5. Releasing a held assignment

Julie: "Release held assignments once their work areas have been verified as safe." Each one is
released, one at a time, when:
1. its zones are listed, and T&L has checked them (boxes and kinds);
2. in Studio, its work area is walked with a character: the targets keep the zone's margin around
   any drop point, dock door, gate or lane the vehicles need;
3. in Studio, a bike, and the pickup where it can reach, drives in while the job runs: the job
   pauses and the call stops being offered. It drives out: the job resumes;
4. its time is measured with the pauses left out, and its pay and XP go to Julie with the rest of
   its wave.

Released is a field on the assignment, so the tests can hold that nothing unreleased is offered.

## Today's and tomorrow's vehicles, side by side

| | Today | When commercial driving comes |
|---|---|---|
| What makes a zone busy | a ridden bike, a driven pickup, a parked ride in a dock | the same, plus every van and truck, which are DrivingService rides |
| Bookings | none | truck deliveries book their dock; the academy's courses book their lanes and pad |
| What changes in this rule | — | nothing: new zones go in the config, new models are kind Commercial, and new jobs call `book` |

## Can some held jobs go earlier? (Executive Development's question)

Yes. Presence alone, a pause while a bike or pickup is in the area, is the whole rule for today's
vehicles, and it's the same code later. So no held job has to wait for commercial driving. Each
waits only for its zones and its Studio check (section 5).

**Proposed order:**
1. Build the zones, presence, the pause and the call check, with the bookings' functions in place
   but unused.
2. Release first the held jobs where only bikes ever come today:
   - Commerce Park's dock aprons, van lanes and courts, and Junction's rear lane and truck court,
     since bike deliveries dock there;
   - the academy's warehouse and car park.
3. Release next the ones where testers drive today: the academy's court sections and the pine
   needles (the Drive test panel's "yard" and "skills pad" sites).
4. Release last the detailing ones: the academy's fleet, the three vans and Sawyer's pickup. Those
   also need their `Vehicle` attribute and a reach check.

## What T&L is asked for

1. **Check the zones:** done (2026-12-19). T&L checked each box against the builders on disk;
   its notes are `tl-vehicle-zones-check.md` in Executive Development's shared notes. Gameplay made
   the changes (bfb2ff0).
2. **A read-only list of rides:** done. T&L added `DrivingService.rides()` (e201ae7): every
   vehicle out, seated or parked, with its kind, class and whole box. A bike's place comes from
   `VehicleService.isRiding` and the rider's character.
3. **Later, when vans and trucks drive:** their jobs call `VehicleSafetyService.book` for their
   dock or course zone. The driver's notice or speed limit in an active work zone is T&L's call
   then (its lean: a notice, no hard limit).

## For Julie

- **Approve the long-pause rule** (section 4): after 2 minutes paused, the job can be handed back
  without losing a star. Also say whether the work done so far is paid.
- Nothing else here changes pay, XP, prices, customers or unlocks.
