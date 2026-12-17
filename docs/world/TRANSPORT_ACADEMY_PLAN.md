# Westbridge Transportation & Logistics Academy (site 36)

**State:**
- **Location: APPROVED 2026-12-16** (site 36, part of Commerce Park).
- **The yard for Class A and Class B: PROPOSED 2026-12-16, for your approval** (section 2).
- Planning only. Nothing is built, nothing changes in Grind Line Test, and no game code changes.

**Your decisions (2026-12-16):**
- The planned forklift training and the planned CDL school are combined into one **Westbridge
  Transportation & Logistics Academy**. Both programs share a warehouse, loading docks, training
  trucks and an outdoor maneuvering yard.
- **Approved:**
  - site 36 as the academy's location;
  - its separate entrances (gate 1 for cars and people, gate 2 for trucks);
  - its closeness to Commerce Park;
  - the buffer to the homes;
  - shared forklift and driving training;
  - releasing the training annex beside the Enterprise Center (site 16a);
  - the fence and planting along the world's edge.
- **Asked for:** the academy should eventually support both Class A and Class B commercial
  driving. Before the layout is final:
  - change the fleet to 2 vans, 2 box trucks and 2 tractor-trailers;
  - check tractor-trailer turning, backing and parking;
  - make both docks take straight trucks and tractor-trailers;
  - add a place for vehicle inspections and cargo securement;
  - keep maneuvering widths mobile-friendly;
  - keep the Certified Forklift Operator credential;
  - fit all of it in 104 × 416, or show the changes needed before the site grows.
- **Site 36 is formally part of Commerce Park** (section 1).

**Pictures:**
- [16-transport-academy-yard.svg](westbridge/16-transport-academy-yard.svg): **the yard for
  Class A and Class B, for approval.** It shows the layout with every checked path, the fleet to
  scale and the results. It's drawn by
  [tools/westbridge-plan/academy-yard.luau](../../tools/westbridge-plan/academy-yard.luau)
  (`lune run tools/westbridge-plan/academy-yard`).
- [15-transport-academy-location.svg](westbridge/15-transport-academy-location.svg): the approved
  location, with the alternatives. Its yard zoning (scaled for box trucks only) is replaced by
  picture 16.

The roads, plots and the world's edge were read from Grind Line Test on 2026-12-16, without
changing anything. Coordinates are world studs, north is −Z, as in the other Westbridge plans.

## 1. Site 36 (approved)

| | |
|---|---|
| **Where** | The strip between Westbridge Loop and the world's west edge, from Gateway Drive to the Linear Park: **x −698..−594, z −876..−460** |
| **Size** | **104 × 416** (about 43,000 square studs) |
| **District** | **Commerce Park.** The district now runs from the world's edge (x −700) to x −200, z −420 to −880. The Loop runs through it. |
| **What's there today** | Grass only. No trees, no lamps, nothing built |

**Why it was chosen:**
- Nothing had to move.
- The truck gate sits straight across from Commerce Way.
- It's one street from the real docks.
- The noisy yard sits at the Gateway Drive end, far from the homes.

**Things to know:**
- **The district line.** In Grind Line Test the greybox's boundary kerb still runs at x −600. It
  moves out to the world's edge when the academy is built. Nothing changes in the place before
  then.
- **The world's edge.** A solid fence and a planted screen along the west side hide the
  invisible wall at x −700 (approved).
- **The frontage.** The Loop has no sidewalk on its west side. The academy adds a 4-wide walk
  inside its east fence, and a crosswalk over the Loop at Commerce Way comes with the build.
- **Sawyer isn't affected.** Site 9 is across the Loop. Gate 1 lines up with Sawyer's customer
  entrance, which stays exactly as designed.

## 2. Class A and Class B: the evaluation (for approval)

### The answer

**Yes: Class A and Class B both fit in 104 × 416, with city tractor-trailers.** The site doesn't
need to grow.

The site stays as approved:
- gates 1 and 2;
- the planting along the world's edge;
- the frontage walk;
- the buffer to the homes.

The yard needs four changes inside the site:

1. **One building.** The academy building and the training warehouse join into one building at
   the quiet north end. Its two docks face the yard.
2. **A one-way yard.**
   - **In:** through gate 2, then down through a covered inspection bay to the fleet shed.
   - **Out:** from the shed up a return lane, then right through gate 2. A truck can also back
     onto a dock from there.
3. **A skills pad of two long lanes.** Two coned lanes, each 14 × 134, on the west side. The pad's
   north end doubles as the space in front of the docks, so the pad and the docks take turns.
4. **A fleet shed.** Six covered bays at the Gateway Drive end. The tractor-trailers use bays 2
   and 3.

**The tractor-trailer is a city rig:** a day cab towing a 33-ft trailer, 45.5 studs long. It's a
combination vehicle, which is what Class A covers. It's the standard US design vehicle WB-40.

**A highway rig, with a 48- or 53-ft trailer, doesn't fit:**
- it can't leave through gate 2 into the eastbound lane;
- its offset backing doesn't fit the pad (the real test pad for it is about 260 long);
- a U-turn needs 88 of the yard's 97 width.

Training with highway rigs would need a bigger site. That isn't proposed.

### The fleet

| Vehicle | Number | Size (W × L) | Licence class it trains for |
|---|---|---|---|
| Cargo van | 2 | 8.7 × 19.7 (the game's van) | The first step; no CDL needed for a real van |
| Box truck | 2 | 9.5 × 35 (the game's box truck) | **Class B** (a single heavy truck) |
| City tractor-trailer | 2 | 9.5 × 45.5: a day cab about 18 long and a 33-long trailer | **Class A** (a combination) |

There's no tractor-trailer in the game yet. It would be a new vehicle model, built with the
driving course and approved separately.

### The layout

| Zone | Where (x, z) | Size | What's in it |
|---|---|---|---|
| **Academy building** (two storeys) | −695..−647, −876..−832 | 48 × 44 | Enrolment counter, forklift and driving classrooms, briefing room, instructors' offices, break room, restrooms |
| **Training warehouse** (joined to it) | −695..−647, −832..−780 | 48 × 52 | Racks with 13-wide aisles, a cross aisle at least 12, a 9 × 13 staging lane at each dock, a forklift bay and a coned practice lane; ceiling at least 20, lights at least 23.9 over the aisles; to the Commerce Park warehouse standard |
| **Two docks** | x −686 and −672 on the south face | doors 9 × 10.8, 14 apart, dock height 3.8 | Plus a ground-level door at x −656 for vans |
| **Car park** (gate 1) | −641..−598, −876..−790 | 43 × 86 | 16 spaces, 2 accessible, two rows either side of a one-way aisle; bike racks; the covered walk to the entrance |
| **Truck court** (gate 2) | −647..−598, −790..−734 | | Gate 2's turns and the space in front of the docks |
| **Inspection and securement bay** (covered) | −645..−599, −668..−608 | 46 × 60 | A drive-through inspection lane 20 wide; a securement station with a flatbed deck (9.5 × 33) and a gear rack |
| **Return lane** (one way, north) | −661..−646, −734..−512 | 15 wide | From the shed to gate 2 and the docks |
| **Skills pad** | −695..−661, −734..−562 | 34 × 172 | Two coned lanes 14 × 134: the alley and the offset lane |
| **Fleet shed** (covered) | −695..−599, −512..−460 | 96 × 52 | Six back-in bays, 16 wide: van, tractor-trailer, tractor-trailer, box truck, box truck, van |
| **Planting and fence** | west edge, x −698..−695 | 3 wide | A solid fence on x −698, a hedge and tall trees (approved) |

The yard is flat paving and painted lines, which costs very little. The building gets a part
budget when it's designed, as Sawyer did.

### Every move, checked

**The method:**
- A truck turning simulator, [tools/westbridge-plan/truck-sim.luau](../../tools/westbridge-plan/truck-sim.luau),
  drives each vehicle through each move.
- [academy-check.luau](../../tools/westbridge-plan/academy-check.luau) measures the smallest gap
  to anything solid: buildings, canopy columns, fences, kerbs, and parked or docked trucks.
  Painted lines aren't obstacles.
- A gap of **1.5 or more counts as clear.**
- Turning follows the standard US design vehicles (AASHTO). They turn wider than the game's trucks
  will, so the results are on the safe side.
- Backing is checked by driving the same path forwards: a truck backing in passes through exactly
  the same positions.
- Anyone can run the checks again with `lune run tools/westbridge-plan/academy-check`.

**The results** (the smallest gap in studs; "no" means it doesn't fit):

| Move | Van | Box truck | Tractor-trailer | Highway rig, 48 trailer (comparison) |
|---|---|---|---|---|
| Gate 2 in, from Commerce Way straight into the inspection bay | 6.6 | 5.3 | 4.6 | 3.5 |
| Through the inspection bay (20 wide), each side | 4.7 | 4.2 | 4.2 | — |
| Gate 2 out, from the return lane into Commerce Way's eastbound lane | 5.5 | 4.9 | 3.4 | **no** |
| Backing onto dock 1, a tractor-trailer at dock 2 | — | 1.6 | 1.6 | 1.6 |
| Backing onto dock 2, a tractor-trailer at dock 1 | — | 1.6 | 1.6 | 1.6 |
| Straight-line backing in the 14-wide alley, each side | 2.7 | 2.2 | 2.2 | — |
| Offset backing into the next lane: length used of the 168 available | 47 | 84 | 136 | **no** |
| Backing into its own fleet bay, every other bay full | 2.0 | 1.8 | 1.6 | — |
| U-turn on the open yard: width needed (97 available) | 47.9 | 81.9 | 80.1 | 88.0 |

**Notes:**
- **The docks.** A truck uses up to 89 of the yard in front of the docks: the tractor-trailer at
  dock 1, which sets up at an angle as drivers do. The rule of thumb for real docks is twice the
  longest truck plus 5–15. The open yard in front of the docks is far longer than that, but the
  space a truck uses reaches into the pad's north end.
- **The alley dock** is practised from the sight side (the driver's side) at both docks. The
  blind side doesn't fit next to the west fence, so it's practised on the pad instead.
- **The fleet bays.**
  - Bays 1 and 2, next to the west fence, are backed into from the blind side. The others are
    from the sight side.
  - Tractor-trailers need about 51 in front of the shed, and the yard keeps that clear.
  - Bays 3 and 4 set up at an angle.

### The two docks take both

- **Height.** Dock height 3.8 is about 46 in. That's the standard height for dry trailers and for
  city delivery trucks (46–48 in), so box trucks and tractor-trailers back onto the same docks.
- **Doors.** 9 × 10.8. The industry recommends a 9–10 ft door for both kinds of truck.
- **Spacing.** 14 apart, about the common 12-ft spacing at the game's scale. A truck backs onto
  either dock with a tractor-trailer on the other (checked above).
- **Shelters.** Soft dock shelters, as in the Commerce Park standard, so a truck backs onto the
  bumpers.

### Inspection and cargo securement

**The inspection bay** sits just inside gate 2. It's a covered drive-through lane, 20 × 60, under
lights on a level floor, with walk room round the vehicle. It's where the walk-round (pre-trip)
inspection is taught.
- Every truck coming in passes straight into it (checked above).
- The inspection can also be done in a fleet bay: each is 16 wide, with room to walk round.

**The securement station** sits beside the inspection lane, under the same roof:
- a static flatbed deck (9.5 × 33) for straps, chains and binders;
- a gear rack.

Box trucks and trailers practise load bars and straps at the docks, where the forklift course
loads them.

### Mobile-friendly widths

| | Width | Room each side for a 9.5 truck |
|---|---|---|
| Pad lanes | 14 | 2.25 (the real test: a 12-ft lane for an 8.5-ft truck, 1.75 ft) |
| Inspection lane | 20 | 4.2 to the columns |
| Fleet bays | 16 | 3.25 |
| Return lane | 15 | 2.75 |

Every move in the yard leaves at least 1.5. The gates and the inspection bay leave 3.4 or more.

### The Certified Forklift Operator credential (unchanged)

- The same course: three stages, free, repeatable, mobile-friendly, about 3–5 minutes, no
  financial penalty for failing.
- The same single credential for every Commerce Park warehouse.
- The forklift course uses the training warehouse and the docks, as approved.

### On the road (outside the site; nothing changes)

Commerce Park's junctions have square corners, without rounded kerbs. The road-practice round is
Commerce Way, the Service Road, Gateway Drive and the Loop, back into gate 2. It was checked on the
measured roads:

| Turn | Van | Box truck | Tractor-trailer |
|---|---|---|---|
| Commerce Way east, right onto the Service Road | 4.5 | 2.2 | **no** |
| The Service Road south, right onto Gateway Drive | 6.8 | 3.2 | **no** |
| Gateway Drive west, right onto the Loop | 6.5 | 1.7 | **no** |
| The Loop north, left into gate 2 | 13.0 | 7.7 | **no** |

- **Vans and box trucks** can drive the round, so Class B road practice works on today's streets.
- **A tractor-trailer** runs over a kerb at every turn of the round. Class A practice therefore
  stays in the yard. A tractor-trailer can still drive in from Commerce Way and out to it,
  straight across the Loop (checked above).
- **Only if you want Class A on the road:** rounded kerb corners at three built junctions, and a
  wider gate 2 for the left turn in. They'd be sized and checked first. That changes approved
  roads, so it's an option, not part of this plan.

### How the courses would use it (a later design; no mechanics now)

- **Forklift (unchanged):** the training warehouse, then loading a truck at a dock.
- **Driving,** in the order of the real skills test, for Class B (box truck) and Class A
  (tractor-trailer). Vans are the first step.
  1. The walk-round inspection, in the inspection bay.
  2. Straight-line and offset backing on the pad, in both directions. One direction is the sight
     side, the other the blind side. The current test folds parallel parking into offset backing,
     and parallel parking can still be practised in the offset lane.
  3. Alley docking at the two real docks.
  4. Cargo securement at the deck or at a dock.
  5. Road practice round Commerce Park: vans and box trucks only.

### What changed from picture 15

- **The building.** The academy building and the training warehouse are joined; they were two
  buildings. The car park moves to the east side, still off gate 1.
- **The docks** still face the yard, now beside the way out.
- **The pad** is two long lanes, replacing the wide pad and the separate parallel-parking boxes.
- **New:**
  - the inspection and securement bay;
  - the return lane;
  - the fleet shed, with 16-wide bays (they were 14).
- **Unchanged:** gates 1 and 2, the planting, the frontage walk and the site's size.

## 3. How vehicles enter and leave

| Gate | Where | Who | How |
|---|---|---|---|
| **1** | Off the Loop at z −832..−818, opposite Sawyer's customer entrance | Cars, people on foot, bicycles | Into the car park and out the same way. Walkers and riders come along Commerce Way's sidewalk, cross the Loop at Commerce Way and follow the frontage walk |
| **2** | Off the Loop at z −784..−756, straight across from Commerce Way | Training trucks and vans; deliveries to the training warehouse | In straight from Commerce Way's westbound lane; out straight into its eastbound lane. Inside, the yard is one way (section 2) |

- **Training trucks never use the Loop north of Commerce Way,** the stretch that passes the
  townhomes.
- **Real docks:**
  - Site 10's truck court is about 300 straight along Commerce Way.
  - Sawyer's and the other docks are off the Service Road; tractor-trailers can't take its corners
    today.
  - Using another business's docks is for a later, separately approved design.
- **Forklifts stay inside the academy:** in the warehouse and on the dock levelers, never on a road.

## 4. What it replaces in the earlier plans (approved 2026-12-16)

1. **The training annex at the Enterprise Center (site 16a): released.**
   - The academy is the forklift course's home.
   - 16a goes back to an unassigned Downtown infill block.
   - Its greybox blocks in Grind Line Test stay until that area is built. Nothing is changed in
     the place now.
2. **MILESTONE_12_3_PLAN.md section 3:** the forklift course line now points to the academy, and
   site 36 is in the plots table and the building completion checklist.
3. **The CDL school:** commercial driving gets its home here, for Class A and Class B.
4. **Unchanged:**
   - one forklift course and one **Certified Forklift Operator** credential for every warehouse;
   - the course framework, built once for every trade;
   - the Enterprise Center's career guidance, which can point players to the academy;
   - Maplewood's Training Center courses.

## 5. Not built, no new gameplay

- Nothing is built, moved or removed in Grind Line Test or the live game, and no place was saved.
- No new gameplay, controls or mechanics.
- Pay, XP, levels, Maplewood and Server Authority are unchanged. `Config/CareerCenters` and all
  other game code are unchanged.
- Sawyer Lumber's construction carries on as planned.

## 6. Decisions for you

1. **The yard for Class A and Class B** (section 2, picture 16):
   - the one building;
   - the one-way yard;
   - the pad of two long lanes;
   - the inspection and securement bay;
   - the fleet shed.
2. **The fleet:** 2 vans, 2 box trucks and 2 **city** tractor-trailers (day cab, 33-ft trailer).
   Or keep the site as it is and leave highway rigs out.
3. **Class A road practice:**
   - keep it in the yard (recommended, no changes outside the site);
   - or have the rounded kerb corners sized and checked as an option.

**Later, each for its own approval:**
- the academy's architecture, signage and colours;
- the tractor-trailer model;
- the commercial driving course: its stages, pass checks and credentials;
- which levels open each program;
- any pay or XP for passing;
- whether a player may drive a training truck outside the academy.

## 7. Alternatives considered for the location (for the record)

| | Size | Verdict |
|---|---|---|
| **A. West of Westbridge Loop (site 36)** | 104 × 416 | **Approved 2026-12-16** |
| B. Site 8's plot (event equipment rental) | 192 × 98 | Too small, and a planned business would have to move |
| C. The east edge beside Motor Row | 104 × 300 | About 1,200 by road from Commerce Park, where the road to Brookhaven will leave |
| The training annex (site 16a) | 75 × 74 | No room for trucks; released |

## Sources

- AASHTO design vehicles (WB-40, WB-62, WB-67, SU-30), their turning radii:
  [Chester County Planning Commission](https://chescoplanning.org/MuniCorner/MultiModal/28-Vehicle.cfm),
  [Iowa DOT Design Manual 6A-2](https://iowadot.gov/design-manual/chapter-6-geometric-design/6a-2-intersection-design-vehicle).
- Dock heights, door widths and apron depth:
  [Rite-Hite, citing the American Trucking Associations](https://ritehite.com/en/am/news/2012/blog/loading-dock-design-pt2),
  [Link Logistics](https://www.linklogistics.com/news-insights/industrial-real-estate-101/what-is-a-loading-dock-a-guide-to-types-configurations-and-key-features/).
- The CDL skills test:
  [Pennsylvania CDL manual, basic control skills](https://pa.gov/content/dam/copapwp-pagov/en/dmv/documents/driver-services/commercial-drivers/basic%20vehicle%20control%20skills%20test.pdf),
  [Georgia DDS CDL manual](https://dds.georgia.gov/node/34716),
  [Massachusetts RMV, the modernized skills test](https://www.mass.gov/guides/modernized-cdl-skills-exam-standard).
