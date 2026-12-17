# Westbridge Transportation & Logistics Academy: proposed location

**State: PROPOSED 2026-12-16, for your approval.** This is a land reservation only. Nothing is
built, nothing changes in Grind Line Test, and no game code changes.

**Your decision (2026-12-16):** the planned forklift training and the planned CDL school are
combined into one **Westbridge Transportation & Logistics Academy**. Both programs share a
warehouse, loading docks, training trucks and an outdoor maneuvering yard. Land is to be reserved
within or next to Commerce Park, without new gameplay and without interrupting Sawyer's
construction.

**Picture:** [15-transport-academy-location.svg](westbridge/15-transport-academy-location.svg),
drawn to scale by [tools/westbridge-plan/academy-site.luau](../../tools/westbridge-plan/academy-site.luau)
(`lune run tools/westbridge-plan/academy-site`). The roads, plots and the world's edge were read
from Grind Line Test on 2026-12-16, without changing anything.

Coordinates are world studs, north is −Z, as in the other Westbridge plans.

## 1. Recommendation: site 36, west of Westbridge Loop

| | |
|---|---|
| **Where** | The strip between Westbridge Loop and the world's west edge, from Gateway Drive to the Linear Park: **x −698..−594, z −876..−460** |
| **Size** | **104 × 416** (about 43,000 square studs) |
| **What's there today** | Grass only. No trees, no lamps, nothing built and nothing planned |
| **Site number** | 36 (new; the inventory runs to 35) |

**Why here:**
- **Nothing has to move.** It's the only open land next to Commerce Park: every plot in the park is
  taken, and this strip has been empty since the greybox.
- **Trucks get in without tight turns.** Commerce Way ends at the Loop in a T. The academy's truck
  gate sits straight across from it, so the junction becomes a simple crossroads and a truck drives
  straight in or out.
- **It's one street from the real docks.** Site 10's truck court is about 300 studs along Commerce
  Way; Sawyer's docks about 260; WB Produce's about 460.
- **The noisy part is far from homes.** The maneuvering yard sits at the Gateway Drive end, about
  280 studs from the nearest townhome (site 27). The quiet classroom building is the part nearest
  the Linear Park, about 57 studs from the nearest townhome across the Loop and the park. The docks
  face away from the homes, about 200 away; the parked trucks are about 240 away.
- **It keeps the future open.** Gateway Drive's line, the Maple Creek corridor and the land kept
  for Belmont and Rosewood Hills (x −760 onward) all stay free.

**Things to know:**
- **It's just outside the greybox's district line.** The greybox's boundary kerb runs at x −600,
  along the Loop's west edge. The strip is still inside the built ground and the invisible walls.
  Whether that line moves out to x −700 here is settled when the academy is built.
- **The world ends just past the west fence.** Nothing is beyond the invisible wall at x −700
  today, and the strip looks straight at it. A solid fence and a planted screen along the west side
  (designed with the buildings) would hide the edge. The ground isn't extended.
- **The Loop has no sidewalk on its west side.** The academy adds a 4-wide walk along its own
  frontage, inside its fence. A crosswalk over the Loop at Commerce Way comes with the build.
- **Sawyer isn't affected.** Site 9 is across the Loop. The academy's car gate lines up with
  Sawyer's customer entrance, which stays exactly as designed.
- **Travel:** about 1,400 studs by road from Maplewood's crossroads (about 54 s by bicycle, 88 s on
  foot, at the speeds in WESTBRIDGE_MASTER_BLUEPRINT.md), up the boulevard, along Gateway Drive and
  up the Loop. Commerce Park itself is 1,100.

## 2. The alternatives

| | Size | Truck access | Homes | Link to Commerce Park | What would have to move | Verdict |
|---|---|---|---|---|---|---|
| **A. West of Westbridge Loop (site 36)** | 104 × 416 | Its own gate, straight across from Commerce Way | Yard about 280 away; classrooms nearest | One street from every dock | Nothing | **Recommended** |
| **B. Site 8's plot** (event equipment rental), x −392..−200, z −754..−656 | 192 × 98 | The Service Road, shared with live deliveries | About 160 | In the middle of the park | Event equipment rental (planned, not built) would need a new site | Too small: the yard alone needs 100 × 176, so the academy would be split in two |
| **C. The east edge beside Motor Row**, x 594..698, z −760..−460 | 104 × 300 | Westbridge Loop (east), Gateway Drive | Far | About 1,200 by road, across the boulevard | Nothing, but it's where the road to Brookhaven (the Eastgate Connector) will leave | Not near Commerce Park's warehouses |
| **The training annex as planned (site 16a)**, beside the Enterprise Center | 75 × 74 | North Avenue, through Downtown | Near Residential | About 1,000 by road | Nothing | No room for trucks or a yard; released if you approve A |

B is the only option inside Commerce Park itself. It would mean moving a planned business, which
the rules for this work avoid unless there is no other way, and it still couldn't hold the yard.

## 3. What the academy contains

| Zone | Size | What's in it | Shared by |
|---|---|---|---|
| **Academy building** (two storeys) | 48 × 34 | The enrolment counter where a course starts, a forklift classroom, a driving classroom, a briefing room, instructors' offices, a break room and restrooms; offices upstairs | Both programs |
| **Training warehouse** | 64 × 48 | Racks with 13-wide aisles, a cross aisle at least 12 wide, a 9 × 13 staging lane at each dock, a marked forklift bay and a coned forklift practice lane. Ceiling at least 20; lights at least 23.9 over the aisles. Copies of the shared Commerce Park forklift and pallet jack. Built to the Commerce Park warehouse standard (MILESTONE_12_3_PLAN.md section 3) | Both |
| **Loading docks** | 2 docks, doors 9 × 10.8, 14 apart, plus a ground-level door | Forklift students load a training truck parked at a dock (the forklift course's final stage). Driving students back trucks onto the same docks (alley docking). A truck well as at WB Produce, or a dock-high floor, settled in the design | Both |
| **Dock apron** | 100 wide, 64 deep in front of the docks | Room to swing a box truck back onto a dock, as at WB Produce | Both |
| **Training fleet** | 6 bays, 14 × 40 | 4 box trucks and 2 vans. Bay 1 sits under a canopy for practising the pre-trip inspection | Both |
| **Maneuvering yard: skills pad** | 46 × 140 | Forward stop, straight-line backing, forward offset tracking and offset backing (left and right) | Driving |
| **Maneuvering yard: parallel parking** | 50 × 140 | Two boxes, 14 × 47 each, either side of a 22-wide lane: driver side and conventional | Driving |
| **Access lane** | 24 wide | Joins the yard to the truck court | Both |
| **Parking** | 40 × 76 | 14 spaces, 2 of them accessible with a shared hatched aisle | Visitors, students, staff |
| **Walkways and bike racks** | | Bike racks, a covered walkway from the academy building to the warehouse, and the frontage walk | Everyone |

**Performance:** the yard is mostly flat paving and painted lines, which costs very little. The two
buildings get a part budget when they're designed, as Sawyer did (about 2,000 parts).

## 4. The yard, scaled from the real CDL skills test

**The real layout.** Pennsylvania's CDL manual (section 12, "Basic Control Skills Dimensions")
gives the current test pad: a 12-ft alley 100 ft long, 40 ft wide overall with a 28-ft offset lane
beside the alley, and at least 80 ft clear at each end. That's at least 260 × 40 ft. One layout
serves every class of vehicle, so it's sized for the longest, a tractor-trailer of about 70 ft. The
current test is forward stop, straight-line backing, forward offset tracking and reverse offset
backing. Parallel parking and alley docking were part of the older version of the test, and
schools still teach them.

**Scaled to the game's trucks.** The academy trains in the box truck (9.5 wide × up to 35 long,
the longest checked at the docks) and the van (8.7 × 19.7). Widths scale by the truck's width
(9.5 studs = 8.5 ft, about 1.12 studs to the foot). Lengths scale by its length (35 studs against
a 70-ft rig, about 0.5 studs to the foot).

| Part | Real test | Game | Why |
|---|---|---|---|
| Alley width | 12 ft | 14 | 13.4, rounded up a little for phone controls |
| Offset lane | 28 ft | 32 | 31.4, rounded up |
| Pad width | 40 ft | 46 | 14 + 32 |
| Alley length | 100 ft | 50 | 1.4 truck lengths, as in the real test |
| Clear at each end | 80 ft (minimum) | 45 | 40 by length, plus 5 so a 35 truck starts fully clear |
| Pad length | 260 ft (minimum) | 140 | 45 + 50 + 45 |
| Parallel parking box | (older test) | 14 × 47 | A box truck plus 4.5 across and 12 along: a game choice |
| Alley docking | (older test) | The two real docks, 64 of apron | WB Produce's dock standard |

A tractor-trailer isn't in the game. If one ever is, the yard would need the full real length
(about 290 studs), and this plan doesn't reserve for that.

## 5. How vehicles enter and leave

| Gate | Where | Who | How |
|---|---|---|---|
| **1** | Off the Loop at z −832..−818, opposite Sawyer's customer entrance | Cars, people on foot, bicycles | Cars turn into a short lane to the parking and leave the same way. Walkers and riders come from Commerce Way's sidewalk, cross the Loop at Commerce Way and follow the frontage walk to the academy building |
| **2** | Off the Loop at z −784..−756, straight across from Commerce Way | Training trucks and vans; deliveries to the training warehouse | In and out the same way, keeping right. Inside, a lane runs down the warehouse's east side into the truck court, then on to the fleet bays, the docks and the yard |

- **Road practice** (for the later driving course): out of gate 2, along Commerce Way, down the
  Service Road, back along Gateway Drive and up the Loop to gate 2. That's about 1,050 studs round
  Commerce Park, with right and left turns, a crossroads and stop lines. It never passes homes and never
  enters the Commons or Downtown.
- **Real docks:** straight across from gate 2 along Commerce Way to site 10's truck court (about
  300), or to Sawyer's and the other docks off the Service Road. Any use of another business's docks
  is for a later, separately approved design.
- **Training trucks never use the Loop north of Commerce Way,** the stretch that passes the
  townhomes.
- **Forklifts stay inside the academy:** in the warehouse and on the dock levelers, never on a road.

## 6. What it replaces in the earlier plans

1. **The training annex at the Enterprise Center (site 16a).**
   - **Today:** MASTER_DEVELOPMENT_ROADMAP.md section 8 ("Vocational training and certification")
     and the greybox reserve site 16a as the forklift course's home.
   - **Once you approve:** the academy takes that role, and 16a is free for another use, or stays
     empty.
   - **In Grind Line Test:** 16a's greybox blocks stay until then.
2. **MILESTONE_12_3_PLAN.md section 3**, "Training: one forklift course ... (the Enterprise
   Center's training annex)": this will point to the academy after approval. That plan is linked to
   this document then.
3. **The CDL school.** It was never given a site. "Commercial driving" appears only as a future
   course in the training framework. The academy becomes its home.
4. **Unchanged:**
   - one forklift course and one **Certified Forklift Operator** credential for every warehouse;
   - the forklift course's three stages and its rules: free, repeatable, mobile-friendly, about 3–5
     minutes, no financial penalty for failing;
   - the one course framework built once for every trade;
   - the Enterprise Center's career guidance, which can point players to the academy;
   - Maplewood's Training Center courses.

## 7. Not built, no new gameplay

- Nothing is built, moved or removed in Grind Line Test or the live game, and no place was saved.
- No new gameplay, controls or mechanics. Pay, XP, levels, Maplewood and Server Authority are
  unchanged. `Config/CareerCenters` and all other game code are unchanged.
- Sawyer Lumber's construction carries on as planned.

## 8. Decisions for you

1. **Approve site 36 (A)** for the Westbridge Transportation & Logistics Academy, or choose B, C or
   another place.
2. **Site 16a:** release it back to an unassigned Downtown block (recommended once A is approved),
   or keep it for something else.

**Later, each for its own approval:**
- the academy's architecture, signage and colours;
- the commercial driving course: its stages, pass checks and credential;
- which levels open each program;
- any pay or XP for passing;
- the training fleet;
- whether a player may drive a training truck outside the academy.
