# Level 11 work areas: the Transportation & Logistics Academy (site 36)

*Transportation & Logistics, for Gameplay, 2026-12-19, late.*

**What this is:**
- **The academy's part of the Level 11 audit.** Gameplay leads the Westbridge Level 11 property
  audit, and the academy is T&L's to audit.
- **The method:** it follows Gameplay's method
  ([WESTBRIDGE_LEVEL11_PROPERTY_AUDIT.md](../gameplay/WESTBRIDGE_LEVEL11_PROPERTY_AUDIT.md),
  section 1). It's laid out like World's [LEVEL_11_WORK_AREAS.md](LEVEL_11_WORK_AREAS.md) and
  Executive's [MOTOR_ROW_LEVEL11_JOB_AUDIT.md](MOTOR_ROW_LEVEL11_JOB_AUDIT.md).
- **The sources:**
  - every area comes from the academy's builder, `tools/westbridge-build/Academy.luau`, which
    Studio was built from;
  - the training routes come from [TRANSPORT_ACADEMY_PLAN.md](TRANSPORT_ACADEMY_PLAN.md).
- **Nothing in Studio:** no Studio time was used and nothing is added to the academy. Gameplay
  places the markers and measures the times.
- **Julie's decisions:** pay, XP and the new customer stay hers.

**How to read the rows:**
- **Areas:** each area is x0..x1, z0..z1 at the height of its floor or ground. North is −z.
- **Workload:** the open area (floor or paving), glass for windows, and the trees for needles.
- **Keep out:** what to leave out of the area.
- **Conflicts:** drives, docks and training lanes that must stay clear. Either the area keeps off
  them, or the job pauses while a vehicle moves (Motor Row's rule).
- **★:** marks the ones I'd pick first, a good size and clear of drives and training lanes.
- **Markers:** every area needs one. The academy has no work areas today.

## Heights

| Place | Height |
|---|---|
| The academy's ground floor, the lobby, the van bay | 0.8 (step-free from the car park) |
| The academy's first floor | 15.8 |
| The training warehouse's dock floor (racks, staging lanes, forklift bay) | 4.0 (dock-high) |
| The covered walk and the frontage walk | 0.8 |
| The yard, the court, the car park, the skills pad, the shed floor | 0.2 |

## The training yard and vehicles: what drives where

**Today, nothing drives at the academy except testers:**
- **The fleet is parked.** The two vans, two box trucks and two day cabs with pups are static props:
  anchored, `Operational = false`, with no seats.
- **No traffic.** Westbridge has none: the traffic runs only on Maplewood's streets.
- **No jobs.** No delivery or other job comes here.
- **Testers only.** The Drive test panel has two sites here, where testers drive the work pickup:
  - "the yard" at x −635, z −700;
  - "the skills pad" at x −678, z −648.

**Later, the academy's courses use these** (the forklift, cargo van, Class B and Class A courses,
not built yet). Work areas stay off them; the rows that touch them say so.
- **Gate 2** (z −784..−756 in the east fence) and its south corner G, where trucks turn in and out
  of Commerce Way.
- **The court** in front of the docks (x −695..−598, z −780..−734): trucks turn here and back onto
  the docks.
- **The inspection lane** (x −645..−625, z −668..−608): a drive-through lane under the canopy.
- **The return lane** (x −661..−646, z −734..−512): one way, north, from the shed to gate 2 and
  the docks.
- **The skills pad** (x −695..−661, z −734..−562): two coned lanes, the alley (x −691..−677) and
  the offset lane (x −677..−663), z −700..−566.
- **The fleet shed's six back-in bays** (x −695..−599, z −512..−460).
- **Inside the warehouse:**
  - the two docks (doors at x −686 and −672, on the south face at z −781);
  - their staging lanes;
  - the forklift bay;
  - the coned forklift practice lane at the van bay's north end.

**The car park is ordinary:**
- the cars use its aisle (x −626..−613) and gate 1 (z −832..−818);
- cleanup works the stalls and walks, never the aisle or the gate.

**The academy's service points don't get in the way.** They have PlaceId `TransportAcademy`, and
nothing reads them today. They're invisible boxes over the rooms and bays where the courses will
run: the briefing room, the break room, both classrooms, the forklift training and practice areas,
and the inspection and securement bays.
- **No keep-out needed today.** A cleaning job's area doesn't need to avoid them.
- **Once the courses are built**, a job in those rooms or bays should pause while a class runs
  there.

## Summary

| Customer today | Possible assignments | ★ first | Two players at once? |
|---|---|---|---|
| None: the academy isn't a business (`Ownable = false`). It needs a new customer: the academy's director, or its facilities manager. | 21 (1 if fleet) | 9 | Yes: the ground floor, the first floor, the warehouse, the car park rows and the walks are all apart |

**Mechanics used:**
- sweeping;
- window cleaning;
- pressure washing;
- grounds cleanup;
- leaf blowing (pine needles).

Two more are only possible:
- the restroom clean, if the cleaning mechanic fits;
- the fleet wash, if the vehicle mechanic takes the fleet.

**Not suitable here:**
- **Mowing:** there's no lawn, only mulch beds, hedges and paving.
- **The skills pad, the return lane, the inspection lane and the shed's bays:** these are training
  lanes and drives.
- **The west windows:** they're behind the hedge on the world's edge, with no room to stand.
- **The glazed corner:** it's two storeys of glass, 0.8 to 26.6. That's past the window job's
  12-stud reach (`Windows.MAX_TOP`).
- **The warehouse's high windows:** they're at 22.6 to 25.6, also past the window job's reach.

## The academy building: `Westbridge/CommercePark/TransportAcademy`

The building is x −695..−647, z −876..−780. The academy is the north part (z −876..−832), two
storeys; the training warehouse is the south part (z −832..−780). The entrance is on the east face,
from the car park's covered walk.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①★ | Lobby sweep | the lobby, x −666.75..−648, z −866..−833, at 0.8 | about 600 | the enrollment counter (x −664.2..−660.8, z −864.7..−855.8) and its staff side to the west wall; the stair's lower flight and the lift (z −875..−866) | the entrance doors (east face, z −858..−852); the door into the van bay (x −658..−652, z −832.5) |
| ②★ | Briefing room sweep | x −694..−667.25, z −875..−853.25, at 0.8 (carpet) | about 580 | the rows of chairs, the lectern (x −691.5..−690.3, z −857..−855.6), the screen on the west wall | — |
| ③ | Break room and corridor sweep | the break room, x −694..−678.25, z −849.75..−832.5 (vinyl), and the corridor, x −694..−667, z −853..−850, at 0.8 | about 350 | the kitchenette counter (x −694..−691.4, z −849.2..−837.8), the mini-fridge, the 2 dining sets (about x −684.5, z −845 and −837.5), the vending machine (x −680.8..−678.4, z −836..−833) | — |
| ④ | Restrooms clean (if the cleaning mechanic fits) | the two restrooms, x −677.75..−667.25, z −849.75..−841.6 and −841.4..−832.5, at 0.8 (tile) | about 85 each | the toilets, vanities and grab bars | — |
| ⑤★ | Driving classroom sweep | first floor, x −694..−667.25, z −875..−853.25, at 15.8 (carpet) | about 580 | the desks with monitors, the simulator, the screen and route map on the west wall | — |
| ⑥ | Forklift classroom, offices and corridor sweep | first floor: the classroom, x −694..−678.25, z −849.75..−832.5; the 2 instructors' offices, x −677.75..−667.25 (split at z −841.5); the corridor, z −853..−850; all at 15.8 | about 520 | the classroom's desks; each office's desk, chair, cabinet and plant | — |
| ⑦ | Lounge sweep | first floor, the lounge round the stair well, x −666.75..−648, z −866..−833, at 15.8 | about 600 | the stair well (x −666..−648, z −875..−866) and its guard, the 2 armchairs, the plant, the day board | the stair's top and the lift |
| ⑧★ | Front glass | the east face, from the covered walk at 0.8: the entrance screen either side of the doors (z −862..−858 and −852..−848, 0.8 to 12.2) with the transom over the doors (z −858..−852, 9.6 to 12.2), and 1 window (z −845..−835, 4.2 to 12.2) | about 190 of glass | the door leaves; the accessible curb ramp on the walk (z −866..−861) | the entrance: people come and go |
| ⑨ | North windows (later) | the north face, z −876: 3 windows (x −692..−683, −680..−671, −668..−659; 4.2 to 12.2) | about 220 of glass | — | they're worked from the Linear Park, outside the academy and still greybox, so leave them until it's built |

## The training warehouse

The dock floor is dock-high (4.0) and runs from x −694 to −667 (the ramp down to the van bay is x
−667..−661). The van bay is at ground level (0.8), x −661..−648. Both run from z −831.5 to −781.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ⑩★ | Warehouse sweep: the racks | the rack aisle and cross aisle, x −690..−667, z −831.5..−795, at 4.0 | about 770 | the two rack runs (x −694..−690 and −674.4..−670.4, z −830..−812) and the loads on the floor; the ramp's guardrail at x −667 | — (the forklifts stand in their bay) |
| ⑪ | Warehouse sweep: the staging lanes | x −694..−667, z −795..−781, at 4.0 | about 380 | the forklifts in their bay (x −681.5..−676.5, z −794..−781), the dock levelers | **the two docks** (x −690.5..−681.5 and −676.5..−667.5): loading practice later |
| ⑫ | Van bay sweep | x −661..−648, z −809..−781, at 0.8 | about 360 | the coned forklift practice lane at the north end (z −830..−809) | the ground-level door (x −660.5..−651.5), where vans drive in later; the staff door (z −801..−797.5) |

## The yard and grounds

The site is x −698..−594, z −876..−460. The car park and covered walk are north of gate 1's line
(z −790); the court, yard, pad and shed are to the south.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ⑬★ | Covered walk pressure wash | the walk along the building's east face, x −647..−641, z −876..−790, at 0.8 | about 500 | the canopy posts; the accessible curb ramp (z −866..−861) and the accessible signs' posts | — (the walk is raised; people at the entrance) |
| ⑭★ | Car park cleanup: the west row | the stalls, x −641..−626, z −876..−790, at 0.2 | about 1,290 | the two accessible stalls' signs (on the walk's edge, z −875..−852) | **the aisle** (x −626..−613) |
| ⑮ | Car park cleanup: the east row | the stalls, x −613..−598, z −876..−832 and −818..−790, at 0.2 | about 1,080 | the bike hoops and bikes (x −611..−601, z −836) | **the aisle** and **gate 1** (z −832..−818) |
| ⑯★ | Frontage walk cleanup: the south part | the public walk inside the east fence, x −598..−594, z −741.5..−460, at 0.8 | about 1,140 | the lamps (at z −724, −648, −572, −496) | — (it runs beside the yard's fence; the yard is behind it) |
| ⑰ | Frontage walk cleanup: the north part | x −598..−594, z −876..−834.5 and −815.5..−786, at 0.8 | about 280 | the lamps (z −856, −800), the gate pillars | **gate 1's mouth** (z −832..−818) and the crossing over the Loop (z −791..−786) |
| ⑱ | Pine needles | the yard's west edge under the 24 pines, x −695..−690, z −775..−520, at 0.2; piles into the mulch strip | about 1,280; 24 pines | the mulch strip and hedge (x −697.7..−695), the solid fence | **the skills pad's west margin** (outside the coned alley lane, x −691..−677, but on the pad) and the court's west end: testers drive here today and the courses later, so the job pauses while a vehicle moves |
| ⑲★ | Securement station wash | the securement station under the canopy, x −623..−599, z −668..−608, at 0.2 | about 1,100 | the flatbed deck (x −616..−606.5, z −661..−628) and the gear rack | the inspection lane beside it (x −645..−625) is a drive-through: keep to x −623 and east |
| ⑳ | Truck court wash | the court in front of the docks, x −695..−598, z −780..−734, and by gate 2, x −647..−598, z −790..−780, at 0.2 | about 4,950 (two areas of about 2,500 if split at x −647) | — | **gate 2's turns and the docks' approach**: only while nothing moves (testers' "yard" site is just south of it) |
| ㉑ | Fleet wash (if fleet) | the six vehicles in the fleet shed: 2 vans, 2 box trucks, 2 day cabs with 28-ft pups (bays from west: van, rig, rig, box truck, box truck, van) | 6 vehicles | — | the shed's back-in bays: the fleet doesn't move today. Depends on Gameplay's check that the mechanic takes the library's van, box truck and day cab; today it takes the Sedan and SUV only |

## For Gameplay's inventory

1. **In all: 21 possible assignments, and my ★ first set is 9.** Gameplay picks. No new mechanic
   is needed.
2. **Customer:**
   - The academy needs one new customer: its director, or its facilities manager (Mr., Mrs. or Ms.
     plus a surname). Julie names them and makes the portrait.
   - Contacts show initials until then.
3. **Biggest jobs:**
   - the truck court wash (only while nothing moves);
   - the car park rows;
   - the pine needles;
   - the frontage walk.
4. **Two players at once:**
   - the ground floor (①–④) against the first floor (⑤–⑦);
   - the warehouse (⑩–⑫) against the car park (⑭, ⑮);
   - the walks (⑬, ⑯) against the securement station (⑲).
5. **Studio check before building:** walk each area with a character. Keep it off:
   - gate 2 and the court;
   - the inspection lane;
   - the return lane and the skills pad's coned lanes;
   - the docks and staging lanes.

   The pine-needle row (⑱) is the only one on the pad's edge.
6. **Markers:** the academy's builder is T&L's. Marker parts go in Gameplay's own marker folder or
   through T&L, without touching the academy. The academy carries `PlannedJobType` only, which is
   inert, never `JobType`, and that stays as it is.
