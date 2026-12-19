# Motor Row: completion report and final district audit (2026-12-18)

All seven planned businesses are built. This is the final district audit you asked for, made
after Premier Automotive was finished. The audit was read-only: no construction or decoration was
added during it. The one change was planned: the district's red planning film was hidden, the
last of the completed planning markers. Noncritical improvements are listed for the QA backlog
(section 10), not done.

**Motor Row construction is complete** (Julie, 2026-12-18): Premier Automotive is visually
approved, its four minor items are done (MOTOR_ROW_PLAN.md, "Visually approved"), and the vehicle
updates are approved, with the white day cab accepted for now. The vehicle replacements, the
landscaping optimization and the noncritical corrections are tracked separately, in
[UPGRADE_BACKLOG.md](UPGRADE_BACKLOG.md), "Motor Row follow-ups". The vehicles' "after"
measurements are in [VEHICLE_PERF_MEASUREMENTS.md](VEHICLE_PERF_MEASUREMENTS.md) (Transportation &
Logistics, version 85): part counts unchanged, draw calls the same within a few in all 17 views,
about 15,000 fewer triangles in the tow yard.

- **Studio:** Grind Line Test, **version 83** (Premier Automotive built in version 82; the
  planning film hidden in version 83). Not published. Since then: version 84, Transportation &
  Logistics' paint masks; **version 85**, every site's vehicles rerun with them (section 9, item 4);
  **version 86**, Premier's sign lettering after your visual approval (SemiBold PREMIER, charcoal on
  the travertine). Version 86 passed the regression and smoke tests (294 tests; every game script
  and all 30 Westbridge builders in Studio match the repository; a playtest with no script errors).
- **Git checkpoint:** tag `checkpoint-12-4-motor-row-complete` on main (the audit); the version 85
  vehicles follow it on main.
- **Pictures:** `captures/motor-row-complete/`: the district from above, both ways (1, 2), and the
  vehicles' colours in version 85 (3 to 6). Each business's own folder is listed in section 1.
- **The details** of each business are in [MOTOR_ROW_PLAN.md](MOTOR_ROW_PLAN.md), section 12
  (Steps 1 to 7), and its gameplay rules in section 13.

## 1. The seven businesses

| Lot | Business | Built | Status | Parts | Lights (casting shadows) | Workstations | Pictures |
|---|---|---|---|---|---|---|---|
| 7 | Westbridge Travel Center | v56 | Approved | 1,707 | 15 (0) | 32 | `travel-center/` (13) |
| 3 | Westbridge Commercial Motors | v58, v59 | Approved: architecturally complete | 1,161 | 14 (0) | 36 | `commercial-motors/` (14) |
| 6 | Motor Row Collision & Recovery | v61 | Approved architecturally; six corrections made | 1,584 | 16 (0) | 42 | `collision-recovery/` (25) |
| 4 | Westbridge Auto Service | v67 to v72 | Approved, pending your final look | 1,373 | 16 (0) | 55 | `auto-service/` (5) |
| 5 | Precision Auto Spa | v74, v75 | Approved | 1,355 | 16 (0) | 32 | `auto-spa/` (14) |
| 1 | Economy Motors | v76, v77 | **Built, for your review** | 1,560 | 16 (0) | 39 | `economy-motors/` (11) |
| 2 | Premier Automotive | v82 | **Built, for your review** | 1,052 | 16 (0) | 35 | `premier-automotive/` (9) |
| | The streets and the Commerce Way crossing | | | 562 | 0 | | |
| | **Motor Row in all** | | | **10,354** | **109 (0)** | **271** | |

Every business is within the budget of 16 lights with none casting shadows, and well under
about 2,000 parts. None carries a `JobType`; each carries `PlannedJobType`.

**Economy Motors (built, for your review).** It's the affordable dealership: a bright pavilion
with a canopy over its doors, 13 cars on show in two rows, 4 customer spaces (one accessible),
a turning area kept clear, two prep bays with a lift, and the pennant lines.
- **Checked:** staff reach every one of its 32 workstations and furniture pieces. Wheelchair
  routes reach all 7 places from the accessible space and from both sides of the driveway, with
  no step (the largest rise 0.05).
- **Performance:** from Gateway Drive, 3.13M triangles and 616 to 650 draw calls when it was
  built.
- **Planting:** 130% of the budget until the lighter boxwood is imported; 92% after.
- **Full report:** MOTOR_ROW_PLAN.md, Step 6.

**Premier Automotive (built, for your review).** It's the approved design: the full-height glass
showroom, the travertine end wall, the floating white roof, the granite monument sign and the red
maple. Outside are 4 cars on show along Gateway Drive and the turntable podium on the plaza.
Inside are the 2 lit plinths and the handover bay inside the glazed vehicle door. There are 6
customer spaces (one accessible). The warm light inside uses 16 lights, none casting shadows. The
walnut lounge with its coffee bar is quite unlike Economy Motors' waiting area, and the hall stays
open and uncluttered. All ten of your instructions are covered in MOTOR_ROW_PLAN.md, Step 7
"Built". In short:
- **Displays:** reserved for the premium sedan and SUV; the library's sedan and SUV stand in for
  now.
- **The turntable:** ready to turn, and not turning.
- **Cars and people:** cars reach the podium, the plinths and the handover bay without crossing
  the people's way or the customer spaces.
- **The red maple:** clear of the sign, the walk, the aisle and drivers' view.
- **The library:** the podium and the plinth are in it.
- **Transportation & Logistics:** told what the cars cost and given its Studio slot.
- **Brookhaven:** Premier Automotive is recorded as the reference for its luxury commercial
  buildings.

## 2. Roads and intersections

- **The streets:** Gateway Drive along the north, the Westbridge Loop's east side through the
  district, and Commerce Way to the south.
- **Two junctions, both built and marked:**
  - **Gateway Drive × the Loop** at the Travel Center's corner. The kerb is at radius 20 with a
    mountable truck apron out to radius 40. Stop lines: the Loop southbound, and Gateway Drive
    eastbound (set back for trucks). A crosswalk.
  - **Commerce Way × the Loop.** The kerb is at radius 20. Stop lines: the Loop northbound and
    Commerce Way eastbound (both set back for turns). A crosswalk.
- **Crossings and signs:** 13 crossings are marked for people to cross. The street-name signs
  stand at the corners in Maplewood's style. As you asked, the overhead Gateway Drive sign and the
  floating Commerce Way, Motor Row and Westbridge Boulevard labels are gone.
- **Checked in the simulator** (MOTOR_ROW_PLAN.md, sections 5 and 12):
  - every truck lane at the Travel Center keeps at least 1.5 from parked trucks, islands and the
    building;
  - the as-built box truck keeps 5.3 from the sidewalk at the Gateway Drive corner.
  - **Open:** the box truck at its planning size (35 long) just reaches that sidewalk's edge
    (0.0). It stays as built unless the driving tests show a problem (section 9).

## 3. Sidewalks and accessibility

**Continuity** (`audit-walks`: a ray down every 0.5 along each walk's centre line, 2,689 places,
cars and people ignored):

| Walk | Length | Walk level | Breaks |
|---|---|---|---|
| Gateway Drive, north side | x 200 to 532 | 0.80 to 0.84 | none |
| The Loop, west side | z −491 to −734 | 0.80 to 0.84 | none |
| The Loop, east side | z −456 to −754 | 0.80 to 0.84 | none |
| Commerce Way, south side | x 204 to 532 | 0.80 to 0.84 | none |
| Premier Automotive's west walk | z −456 to −597 | 0.80 | none |

- **Driveways:** every driveway crossing is level with the walk and striped. There are 9: Premier
  Automotive's, Economy Motors' and the Travel Center's truck entrance on Gateway Drive; the
  Travel Center's on the Loop's west side; the Auto Spa's two and Commercial Motors' on its east
  side; Auto Service's and Collision & Recovery's on Commerce Way.
- **Overhead:** the only thing found above a walk is a street sign's blade, 11.4 up.
- **Wheelchair routes:** each business was checked when built, from its accessible space and from
  the street to its doors, counter, restroom and offices. No step on any route (largest rises:
  Premier 0.042, Economy Motors 0.05, Auto Service 0.064).
- **Accessible parking:** every business with customer parking has an accessible space with a
  hatched aisle and a kerb ramp.

## 4. Vehicle access and turning clearances

Every planned move was checked in the simulator before building, and again as built where the
plan changed. The usual clearance is 0.8. Each move fits, apart from these, which are known and
accepted until vehicles can be driven:

| Where | What | Clear |
|---|---|---|
| Gateway Drive × the Loop | The box truck at its planning size (35 long) | 0.0 to the sidewalk's edge (the as-built box truck: 5.3) |
| Economy Motors | A sedan backing into the west row's first space | 0.7 to the frontage bed |
| Premier Automotive | The premium SUV pulling into the accessible space | 0.7 to the kerb ramp's edge |
| Auto Service, bays 2 and 3 | A pickup between the lift's posts | 0.35 a side at the mirrors |

As built at Premier Automotive, the routes to the turntable, the vehicle door, the handover bay
and the plinths are clear of everything solid but their own surfaces. The bollards keep cars off
the people's way to the doors.

## 5. Landscaping and planning markers

**Planting against the budget** (200,000 triangles a business; trees not counted):

| Business | Planting | Budget used | With the lighter boxwood | Trees |
|---|---|---|---|---|
| Travel Center | 468,718 | 234% (planted before the budget was set) | 263,766 (132%) | 2 pines |
| Commercial Motors | 196,066 | 98% | 130,242 (65%) | 3 birches |
| Collision & Recovery | 136,242 | 68% | 82,386 (41%) | 3 birches |
| Auto Service | 190,186 | 95% | 106,410 (53%) | none |
| Precision Auto Spa | 47,808 | 24% | 47,808 (24%) | 5 birches |
| Economy Motors | 259,132 | 130% | 184,332 (92%) | none (they'd hide the cars) |
| Premier Automotive | 98,756 | 49% | 70,332 (35%) | the red maple |

Nothing was changed in the planting during the audit. The tree-line shadows stay on.

**Planning markers:**
- **Removed** (set aside in `ServerStorage.GreyboxReplaced.MotorRow`, not deleted):
  - the four greybox sites (11 to 14);
  - the two old stop lines;
  - the district's north boundary line, cleared from x 200 to 600.
- **Hidden** (version 83): the red planning film over the district. The part stays, its old look
  kept on it, as for the Commons and Commerce Park.
- **Left on purpose:** two pieces of the east boundary line (x 600). One is beside the Business
  District (z −1360 to −754); the other is north of Gateway Drive at the corner (z −456 to −420).
  They come off when their neighbours are finished.
- **Not Motor Row's:** the floating planning labels seen from the district ("Business District",
  "23 Office buildings", "22 Small business premises", "Downtown Westbridge", "Westbridge Commons")
  belong to the other districts' greybox. Motor Row's own label is gone.

## 6. Workstation inventories

There are 271 named workstations and zones, each a part or model carrying `Station` (for the jobs
to come; none works yet):

| Business | Count | Workstations |
|---|---|---|
| Travel Center | 32 | FuelPump 10, Checkout 2, CoffeeBar, Cooler, Shelf 3, Stock 2, Vending, Safe, Office, DriversBoard, Shower 3, Washer 2, Dryer 2, Restroom 2 |
| Commercial Motors | 36 | SalesDesk 2, VehicleOnShow 9, Pylon, Office, ServiceCounter 2, ServiceBay 6, ColumnLift 4, VehicleLift, ToolChest 2, Workbench 2, Parts 2, ForemanDesk, CoffeeStation, StaffRoom, Restroom |
| Collision & Recovery | 42 | Entrance, WaitingArea, EstimatingDesk, VehicleCheckIn, VehicleInspection, WorkOrders, RepairBay 3, BayDoor 3, FrameBench, BodyMeasuring, VehicleLift, Diagnostics, PaintPrep, PaintMixing, PaintBooth, BoothControls, Parts 3, PartsDesk, ToolChest, Workbench, TowDispatch, TowTruckSpace 2, RecoveryEquipment, RecoveryKit, YardGate, YardSpace 5, AccessibleParking, MonumentSign, Office, StaffRoom, Restroom |
| Auto Service | 55 | ServiceAdvisor, ServiceManager, Cashier, KeyDrop, WaitingArea, Entrance, VehicleCheckIn, VehicleInspection, WorkOrders, RepairBay 5, BayDoor 5, VehicleLift 2, OilChange, Fluids, FluidDispensing, Diagnostics, WheelAlignment, AlignmentConsole, TyreFitting, WheelBalancing, TyreStore, AirCompressor, ToolChest 2, Workbench, Parts 3, PartsCounter, YardGate, YardSpace 7, CustomerParking 5, AccessibleParking, CurbRamp, StaffRoom, Restroom |
| Precision Auto Spa | 32 | PayLane 2, PayStation 2, AttendantPad, TunnelLoading, WashTunnel, WashPlant, HoseBoom 3, VacuumSpace 3, VacuumStation 3, DetailingCheckIn, DetailingBay 3, DetailingCart 3, DetailingSupplies, ServiceAdvisor, Cashier, WaitingArea, Crossing, Ramp, StaffRoom, Restroom |
| Economy Motors | 39 | WelcomeDesk, SalesDesk 3, WaitingArea, TestDriveStart, DisplaySpace 13, CustomerSpace 4, TurningArea, FinanceOffice, SalesManager, Keys, PrepBay 2, BayDoor 2, VehicleLift, Workbench, HoseReel, Crossing, Walk, Ramp, StaffRoom, Restroom |
| Premier Automotive | 35 | ReceptionDesk, SalesDesk 3, Lounge, CoffeeBar, TestDriveStart, DisplaySpace 4, DisplayPlinth 2, TurntablePodium, HandoverBay, VehicleDoor, FinanceOffice 2, SalesManager, Keys, PartsStore, CustomerSpace 6, PeoplesWay, Crossing, Walk, Ramp, PlazaRamp, StaffRoom, Restroom 2 |

Where vehicles go, `Fits` says which can (Car, SUV, Pickup, and the trucks at the Travel Center
and Commercial Motors), so the gameplay never sends a vehicle where it can't go. Staff can reach
every workstation; each business's walk-through is in its Step.

## 6a. Vehicles on show

All 64 vehicles in the district are from the vehicle library; the builders make none:
- Travel Center 4, Commercial Motors 18, Collision & Recovery 8, Auto Service 6, the Spa 5,
  Economy Motors 15, Premier Automotive 8.
- Premier's 7 display cars are stand-ins (`StandIn`) for the premium models to come.

## 7. Shared asset inventories

There are 61 pieces in the master library (`ServerStorage.GrindLineAssets`) that were first made
for Motor Row, all listed in [ASSET_LIBRARY.md](ASSET_LIBRARY.md):

| First made for | Pieces |
|---|---|
| Travel Center (31) | The fuel canopies and dispensers (car, diesel, DEF), the price sign, the lane board, the flood pole, the monument sign, the store's checkout, gondolas, end caps, coolers and cooler wall, coffee bar and brewer, soda fountain, hot-dog roller, ice merchandiser, vending machine, stock shelving, folding counter, office desk, card terminal, the restroom and shower rooms, and six traffic and parking signs |
| Commercial Motors (4) | Air compressor, oil drum, tool chest, truck tyre |
| Collision & Recovery (7) | Break-room table, desk computer (single and dual), grab bar, paint can, paint pail, toner rack |
| Auto Service (5) | Alignment rack, tyre changer, wheel balancer, tyre rack, oil drain cart |
| Precision Auto Spa (10) | Pay station, vacuum station, detailing cart, and the tunnel's seven pieces (conveyor, spray arch, wheel, wrap and top brushes, side and overhead dryers) |
| Economy Motors (2) | Two-post lift, pennant line |
| Premier Automotive (2) | Turntable podium, display plinth |

None of them has a light or a script. The pieces made to move later (the tunnel and the
turntable) are ready to animate and don't move. The district also reuses the library's furniture,
plants and trees throughout, and its vehicles come only from the vehicle library.

## 8. District-wide performance

Read in Studio in one playtest (stopped), every Motor Row view
([WESTBRIDGE_PERFORMANCE_GUIDE.md](WESTBRIDGE_PERFORMANCE_GUIDE.md), "Motor Row complete"):
- **Lights:** 109 in the district, none casting shadows; 558 streamed in, 43 casting shadows (none
  of them Motor Row's).
- **Indoor views:** light. 29,000 to 531,000 triangles and 29 to 303 draw calls, apart from
  Premier's showroom (3.69M, 458), which looks out through full-height glass at the Commons and
  the town; Premier's own interior is about 80,000 of that.
- **Street views:** 0.18M to 4.91M triangles and 141 to 710 draw calls. The heaviest are Auto
  Service from Commerce Way (4.91M: the town and the Commons beyond) and Economy Motors from
  Gateway Drive (3.26M, 710: the most draw calls, with Premier now in the frame).
- **Memory:** 3,043 MB on the client in Studio, with the editor.
- **Not yet read:** these are Studio readings on this PC; a phone reading of Motor Row is still to
  do.

## 9. Outstanding gameplay dependencies

Nothing in Motor Row works as a job yet. Before it can:
1. **The job mechanics** for each business: the 271 workstations only name themselves. No pay, XP,
   prices or customers are set.
2. **Driving and the driving tests,** to check the four close clearances (section 4).
3. **The premium sedan and the premium SUV** (Transportation & Logistics; VEHICLE_LIBRARY.md's
   next passenger models). Premier's 7 stand-ins change with a one-word edit to the builder. **The
   lighter parked sedan and SUV are blocked** (2026-12-18): the traffic sedan's and SUV's meshes
   came from another creator and can't be read to merge. Julie chooses between our own sedan and
   SUV, lighter copies of the traffic cars, or leaving them as they are (VEHICLE_LIBRARY.md,
   section 14).
4. **The paint masks: done** (version 84; the vehicles rerun in version 85). The Travel Center's
   and Commercial Motors' vehicles have their approved colours, the tow trucks their cab without
   the fairing, and the paint workaround at Economy Motors and Premier is gone. **Still waiting:**
   Commercial Motors' day cab is the academy's one-mesh model with no paint panels, so it stays
   white and its red waits for a masked day cab (Transportation & Logistics).
5. **Section 13's rules for the gameplay** (MOTOR_ROW_PLAN.md):
   - the Spa's queue (2 a lane) and its detailing aisle;
   - Economy Motors' turning area;
   - Premier's people's way, its staff-only plaza (staff cars give way to people) and the
     turntable;
   - cars and SUVs only at the Spa and both dealerships.
6. **The animations:** the turntable (ready: `RotationReady`) and the wash tunnel (ready:
   `Animated` = false).
7. **No car carrier** in the vehicle library: cars for sale arrive driven, for now.
8. **The connector** at the Spa's corner, and its street sign (later).
9. **The lighter boxwood import** (it needs you: File > Import 3D, LANDSCAPING_STANDARD.md). Then
   every boxwood swaps at once, and the Travel Center and Economy Motors come down to 132% and 92%.

## 10. QA backlog (noncritical; documented, not done)

1. **Premier's monument sign: done** (2026-12-18, at your request). PREMIER was in thin Montserrat
   Light and broke up in wide views from up Gateway Drive; it's SemiBold now, whole in every view
   tried. The travertine wall's PREMIER is charcoal now, for contrast.
2. **The Travel Center's planting** is 234% of the budget: it was planted before the budget was
   set. It would be 132% with the lighter boxwood. Spacing it out further would be a visual
   change, for your approval.
3. **Economy Motors' planting** stays at 130% until the lighter boxwood (then 92%).
4. **Two readings to repeat** at the next coordinated performance audit:
   - the Auto Spa's detailing view, which read 0 shadow triangles (every other indoor view reads
     1.7M to 17.6M);
   - Collision & Recovery's views (already listed).
5. **Auto Service's frontage plants** lean up to 1.3 over the back edge of Commerce Way's
   sidewalk. They're leaves with no collision, and the walk's centre is clear. Set them back if
   they ever read as crowding.
6. **The other districts' floating planning labels** show over Motor Row's views, including
   "Westbridge Commons" over the finished Commons. They're for whoever finishes those districts
   (World Development has no session yet).
7. **The old note about Auto Service's yard line reaching Premier's lot** is closed. Measured as
   built, nothing of Auto Service's reaches north of its own lot.

**Motor Row's construction is complete** (your decision, 2026-12-18). What's left of this list,
with the vehicle replacements and the boxwood, is now tracked in UPGRADE_BACKLOG.md, "Motor Row
follow-ups".
