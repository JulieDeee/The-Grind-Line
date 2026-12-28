# The master vehicle library (Transportation & Logistics)

**State: APPROVED (2026-12-17), with the development sequence, the dock standards, the three
retirements and Motor Row's vehicle standards. Commercial Motors' collection approved 2026-12-18,
with corrections (section 14).** Latest (2026-12-18, in Grind Line Test, waiting for the next
coordinated save, which the Motor Row session makes):
- Commercial Motors' collection approved: the box trucks, the courier van, the heavy-duty pickup,
  the utility truck and the **standard work pickup** (new, section 14). The rounded cargo van is
  **out of the active collection**. The lifted traffic pickup is kept as a **future premium
  lifestyle vehicle**, not the work truck;
- the heavy-duty pickup's rear fenders reshaped to blend into the bed (section 14);
- **paint that keeps lights, glass, plates and trim** (section 3, standard 13): **uploaded and in
  the library, 2026-12-18** (section 14, "Paint masks"). Every library vehicle now takes any of
  the seven colours, and the world's copies take them when the Motor Row session reruns its
  Vehicles sections;
- checklist item 4 (section 8): **the flatbed tow truck built**, and your corrections made: the deck is dark steel with painted edges, and its moving parts are ready for towing. The cab without its roof fairing, with the light bar on its roof, is **uploaded and in the library, 2026-12-18** (section 15).

Earlier work (saved in versions 56 and 57):
- the 26-ft box truck corrected (section 4), and every copy replaced: the academy's two, Junction's
  and, from the library, Sawyer's and Lakeside's in place of the 18.5-long prop;
- Sawyer's undersized pickup replaced with the traffic pickup in Sawyer's colours; the 12-long
  pickup, the 18.5-long box truck and the 95-part sedan archived (section 6);
- Motor Row's spaces and doors checked for every vehicle meant to use them (section 7);
- the box truck's front closed: a front wall in the box above the cab (section 4);
- the development direction you approved (variety, order of work, playable-ready models, what each
  new family records) in section 11;
- the development checklist (section 8) under way: items 1 and 2 done. The **sleeper tractor, the
  53-ft dry van, the Harvest Foods livery and the seven paint colours are approved** (2026-12-17,
  section 12), with the box truck's corrections. Three display rigs are parked at the Travel Center
  (P1, P2 and P6, the Motor Row session's Vehicles section). Item 3, Commercial Motors: all ten
  vehicles built (section 14), approved 2026-12-18 as above;
- the future gameplay requirements you set for these vehicles (section 13). None is built.

Still true: no vehicle is driveable, and no price, fuel use, purchase, unlock or level rule exists.
The approved bicycle and its mechanics are untouched.

**Who keeps it:** the vehicle and commercial equipment specialist session (Transportation &
Logistics, appointed 2026-12-17). **Every vehicle in the game comes from this library**, as an
approved base model with reusable company variations (liveries). Other sessions ask for a vehicle
or a livery on an approved model. They don't build their own vehicles.

**How to read it.** Every figure is labelled:
- **measured:** taken in Grind Line Test (2026-12-17) from the model or the place as built;
- **approved:** a standard you approved (2026-12-17);
- **proposed:** a target or a standard for future work, waiting for your approval.

All sizes are in studs (1 stud is about 1 ft), length × width × height. A width is the body
without mirrors unless it says otherwise.

**Related:**
- [ASSET_LIBRARY.md](ASSET_LIBRARY.md): where each saved model lives and how it was made.
- [WAREHOUSE_STANDARD.md](WAREHOUSE_STANDARD.md): docks, aisles and the forklift's clearances.
- [TRAFFIC.md](TRAFFIC.md): the ambient traffic in Maplewood.
- [TRANSPORT_ACADEMY_PLAN.md](TRANSPORT_ACADEMY_PLAN.md): the academy, its fleet and the three
  qualifications.
- [MOTOR_ROW_PLAN.md](MOTOR_ROW_PLAN.md): the buildings designed around these vehicles.

## 1. The three corrections

### 1.1 The box truck's cargo floor (measured again: the first figure was wrong)

**Correction (2026-12-17, after the approval).** The draft said the box's floor was 2.2 below the
docks. That was a measuring mistake: 1.64 was the bottom of the cargo box mesh's bounding box,
which takes in the brackets and hangers under the box, not its floor. Measured properly, with a
level camera and marks at known heights:

| Measured (the truck as first approved) | Value |
|---|---|
| The cargo floor, at the rear doors' sill | **3.93** above the ground |
| The underside of the floor | 3.35 |
| The roof | 10.65; the cab roof 10.01, so the box rose only 0.6 above the cab |
| The docks (all 25 in Commerce Park) | 3.79–3.86 above where trucks stand |
| **The difference** | **the floor was already level with the docks: 0.07–0.14 above them** |

So the box never needed lifting to meet the docks. What was wrong was its height: 10.65 overall,
where a real 26-ft box truck is 12.5–13. Section 4 has what was done instead: the box made taller
from its floor up, which gives the approved result (the floor at the docks, the box well above the
cab, a realistic height) without lifting the floor out of line.

### 1.2 Loading dock doors (measured; the approved standard is in section 5)

| Where | Door (wide × high) | Leveler width |
|---|---|---|
| The Commerce Park standard, built at the academy | 9 × 10.8 | 7.2 |
| The older buildings: WB Produce, Harvest Foods, Brightwater Linen, Star Laundry, Sawyer | 9 × 10 | 7.2 |
| Junction Freight & Parcel | 8.4 × 10.6 (roller doors) | 6.6 |
| Lakeside Event Rentals | 8.4 × 10.6 (roller doors) | 8.0 |

All 25 dock doors work for the approved forklift, pallet jack and trailers. **None is to be
resized.**

### 1.3 The forklift (measured, corrected)

| | Was in the draft | Measured |
|---|---|---|
| Wheelbase | 4.5 | **4.35** between the drive (front) axle and the steer (rear) axle, as built in `CPKit.forklift` |
| Turning | "turn radius 8" | It pivots beside its drive axle (full lock 80–90°). Its counterweight's outer corner swings **6.2–6.5** from the pivot, and a loaded forklift turning 90° into a rack needs an aisle of 12.0–12.5 driven perfectly (15.5 comfortable) |

## 2. The master inventory

### 2.1 What exists today (measured)

**How each vehicle is used**, kept apart in every table:
- **Playable:** a player owns and uses it.
- **Ambient traffic:** driven by the game in Maplewood, never by players.
- **Static display:** on show at a dealer. There are none yet; Motor Row will have the first.
- **Parked prop:** standing scenery at a business.

Wherever practical, all four share the same approved base model.

Parts: all parts / meshes / parts that collide. The turn figure is the front axle's centre-line
radius at full lock, as the truck simulator uses it (`tools/westbridge-plan/truck-sim.luau`).

| Vehicle (asset ID) | Category | Status and use | Size | Wheels and turning | Parts | Variations | Tested | Still to do |
|---|---|---|---|---|---|---|---|---|
| **Cruiser Bicycle** (`CruiserBicycle` in Config/Vehicles and Config/Items; body: the `Bicycle` scene prop) | Bicycle | **Approved, playable.** The player's own | 5.5 × 2.1 × 3.4, parking footprint 2.4 × 6 | rider fit, pedalling, speed 26 | 1 mesh | one colour | rider fit, cargo slots (4 Standard packages with both accessories), anti-cheat limit | Nothing: its mechanics are frozen |
| Display bicycles (`GrindLineAssets.Bicycle`, `BikeSport`) | Bicycle | Existing, parked props at bike racks (7 businesses) | 5.5 and 5.2 long as placed | not separate | 1 mesh each | none | — | The library's `Bicycle` copy is stored at its generated size (2.1 long), and each builder scales it up. Store it at 5.5 |
| **Junction cargo bike** (`GrindLineAssets.JunctionCargoBike`) | Bicycle | Existing, parked prop (2 at Junction) | 7.55 × 2.6 × 5.75 | wheels not separate | 16 / 0 / 15 | Junction | — | Priority 2: rider fit and cargo slots like the Cruiser's, separate wheels |
| **Sedan** (`ReplicatedStorage.Vehicles.Sedan`) | Passenger | Existing, **ambient traffic** (Maplewood) | 15.65 × 6.44 × 4.66 | wheelbase 9.28, overhangs 3.2 / 3.2, wheel radius 1.13; separate wheels on joints | 49 / 40 / 0 | 7 paint colours | Maplewood's streets | The base for the compact car, the sedan and the premium sedan |
| **SUV** (`ReplicatedStorage.Vehicles.SUV`) | Passenger | Existing, ambient traffic | 15.87 × 7.18 × 6.08 (7.38 wide with mirrors) | wheelbase 9.61, overhangs 3.2 / 3.1, wheel radius 1.35; wheels on joints | 55 / 46 / 0 | 7 paint colours | Maplewood's streets | The base for the premium SUV |
| Vehicle pack originals (`ServerStorage.VehicleDrafts`: Sedan, SUV, Pickup, Van) | Passenger and light commercial | Existing drafts, several variants each | — | seats and physics joints | 163–360 per set | — | — | The starting point when a vehicle becomes driveable |
| ~~Parked sedan~~ (`ServerStorage.RetiredAssets.Sedan`) | Passenger | **Retired** (approved 2026-12-17), never placed | 14.0 × 6.17 × 4.16 | — | 95 / 93 / 79 | — | — | Archived. The traffic sedan serves parked cars |
| **Lifted off-road pickup** (`ReplicatedStorage.Vehicles.Pickup`; called the standard pickup until 2026-12-18) | Light commercial | **Approved model; the future premium lifestyle pickup** (2026-12-18), not the commercial work truck. Ambient traffic; parked props (Sawyer's yard; a Travel Center pump) | 20.15 × 7.64 × 7.23 (7.94 wide with mirrors) | wheelbase 12.27, overhangs 3.8 / 4.1, wheel radius 1.69; wheels on joints | 50 / 41 / 0 (Sawyer's copy: one invisible box collides) | 7 paint colours; **Sawyer** (slate, SAWYER in ochre on the front doors) | truck-sim `van` covers it; Motor Row's spaces and doors (section 7) | It's a lifted model with big tyres, about 0.8 taller than a work pickup. The work pickup (section 14) is now the standard: Sawyer's yard could switch to it when Sawyer is next rebuilt (proposed) |
| ~~Pickup prop, 12 long~~ (`ServerStorage.RetiredAssets.PickupTruck`) | Light commercial | **Retired** (approved 2026-12-17) | 11.96 × 7.0 × 6.21 | one mesh | 1 / 1 / 1 | — | — | Archived. Replaced at Sawyer by the standard pickup |
| **Working forklift, yellow** (`GrindLineAssets.WorkingForklift`, `tools/westbridge-build/WorkingForklift.luau`) | Equipment | **Look chosen by Julie 2026-12-27** ("yellow"). The one players drive, live with the next version (Level 14: the course, then the three jobs); the parked ones above stay as they are. The white one waits as `WorkingForkliftCandidateB` | 10.85 × 3.9 × 7.9 (mast lowered) | wheelbase, turning and lifting as the parked one's: the driving's own sizes (`Util/ForkliftDrive`) | 8 meshes | one color | FORKLIFT_DRIVING_PROPOSAL.md | Seen on a real phone; driven outdoors |
| **Cargo van** (`GrindLineAssets.AcademyFleetVan`; traffic `Van`) | Light commercial | **Approved model; not in the active collection** (2026-12-18: the rounded van is left off Commercial Motors' lot, and no new vehicle is based on it). Still ambient traffic and parked props (5) | 19.65 × 8.73 × 7.26 | wheelbase 12.12, **overhangs 3.48 front / 4.27 rear** (measured from the axles), wheel radius 1.35; wheels on joints, doors separate | 40 / 26 / 1 | **4 liveries:** the academy (2), Junction, Lakeside Event Rentals, The Copper Spoon | truck-sim `van` as built (turn 20.3), the academy's yard, Motor Row's bays | Set its `FrontOverhang` and `RearOverhang` attributes to 3.48 and 4.27 (they say 9.83, half the length; the traffic models have the same mistake). 8.73 is wide for a van (a real one is about 7, 8.3 with mirrors): check before building the courier van from it |
| **26-ft box truck** (`GrindLineAssets.AcademyBoxTruck`; the academy's: `AcademyFleetBoxTruck`) | Medium commercial | **Approved model (Class B), corrected 2026-12-17.** Parked props (5): the academy 2, Junction 1, Lakeside 1, Sawyer 1 (white, a supplier's) | 30.81 × 8.80 box (9.50 at the cab, with mirrors) × **12.48**; **cargo floor 4.07** | wheelbase 19.94, overhangs 2.87 front / 8.00 rear, wheels 2.94 and 3.12 across; turn 36.0 (all unchanged) | 13 / 5 / 12 (with the front wall; a livery adds 6–8 cards) | the academy, Junction, **Lakeside** (plum band, pinstripe, LAKESIDE / EVENT RENTALS, plum cab doors); plain white | section 4's seven checks; truck-sim `box` as built, the academy's yard, Junction's docks, Motor Row's bays (at 35 long) | Separate wheels, one collision box, rear doors that open (a roll-up door part) |
| ~~Box truck prop, 18.5 long~~ (`ServerStorage.RetiredAssets.BoxTruck`) | Medium commercial | **Retired** (approved 2026-12-17) | 18.49 × 8.87 × 11.5 | one mesh | 1 / 1 / 1 | — | — | Archived. Replaced at Sawyer and Lakeside by the corrected 26-ft box truck |
| **Day cab tractor** (`GrindLineAssets.AcademyDayCab`) | Heavy commercial | Approved model, as part of the rig | 16.29 × 10.45 (with mirrors) × 13.43, generated and scaled 1.1 | wheelbase 10.6 as built | 1 / 1 / 1 | — | in the rig | Short for a real day cab (about 19–20). Kept: the academy's yard and every check use it as built |
| **28-ft pup trailer** (`GrindLineAssets.AcademyPup`) | Heavy commercial | Approved model, as part of the rig | 28.05 × 8.80 × 13.50; **floor 4.5 above the ground** | kingpin 3 from the front, kingpin to axle 21.45 | 39 / 2 / 38 | — | the pup at the academy's dock 2: forklift 0.50 off the walls, mast 0.85 under the roof | Rear doors that open, an inside surface (the mesh is one-sided from inside) |
| **Day cab + 28-ft pup** (`GrindLineAssets.AcademyFleetRig`) | Heavy commercial | **Approved (Class A).** Parked props (3: the academy 2, Junction 1) | 39.55 long | turn 30.5 as built | 46 / 3 / 40 | the academy, Junction | truck-sim `pup` as built, the academy's yard, corners A/B/C/G, the Travel Center at 40.5 | One collision box per unit |
| **Sleeper tractor** (`GrindLineAssets.SleeperTractor`, built by `VehicleKit.luau`) | Heavy commercial | **Approved 2026-12-17** (section 12). Display rigs at the Travel Center; Commercial Motors | 26.0 × 8.1 (8.84 with mirrors) × 13.5 | wheelbase 17.29 to the tandem's centre, overhangs 4.39 front / 2.16 rear, wheels 3.44 across, separate per side; turn 36.4 | 10 / 8 / 2 | 7 paint colours | truck-sim `sleeper53` at the Travel Center | — |
| **53-ft dry van** (`GrindLineAssets.DryVan53`) | Heavy commercial | **Approved 2026-12-17** (section 12), with the Harvest Foods livery | 53.0 × 8.5 × 13.5; **floor 4.5** | kingpin 3 from the front, kingpin to the tandem's centre 45.5, axles 4.1 apart | 50 / 5 / 1 | plain white; Harvest Foods | with the tractor | Rear doors that open (as the pup's) |
| **Sleeper rig** (`GrindLineAssets.SleeperRig53`) | Heavy commercial | **Approved 2026-12-17** (section 12). Display rigs at the Travel Center (P1, P2, P6) | 73.5 long, as the WB-67 | turn 36.4 | 60 / 13 / 3 | any tractor paint with any trailer | truck-sim `sleeper53` at the Travel Center | — |
| **Commercial Motors' vehicles** (`GrindLineAssets.BoxTruck`, `RefrigeratedBoxTruck`, `CourierVan`, `HeavyDutyPickup`, `WorkPickup`, `UtilityTruck`; `VehicleKit.luau`) | Light and medium commercial | **Approved 2026-12-18** (section 14). Static display at Commercial Motors (placed in version 58, unpainted until the masks) | section 14 | section 14 | 11–75 | 7 paint colours | Motor Row's spaces and doors | Paint masks saved (section 14) |
| **Flatbed tow truck** (`GrindLineAssets.FlatbedTowTruck`, `VK.towTruck`) | Medium commercial | **Built 2026-12-18; your corrections made** (section 15), the cab without its fairing and the paint masks included (uploaded 2026-12-18). For Collision & Recovery's yard | 29.85 × 8.5 (9.5 with mirrors) × 8.25; deck 21 long, 4.05 up | as the box truck: wheelbase 19.94, turn 36.0 | 64 / 6 / 4 | 7 paint colours | section 15 | — |
| Flatbed deck (`GrindLineAssets.AcademyFlatbedDeck`) | Heavy commercial | Existing, static training prop (cargo securement) | 33.06 × 9.6 × 9.6 on landing legs | no wheels | 86 / 0 / 65 | — | — | The start of the flatbed trailer: 48 long, wheels, and under the 80-part budget |
| **Forklift** (`GrindLineAssets.AcademyForklift`, built by `CPKit.forklift`) | Equipment | **Approved model.** Parked props (11 in 8 buildings) | 10.85 × 3.9 × 7.9 (mast lowered); overhead guard 7.1 | **wheelbase 4.35**, wheels 1.9 and 1.5 across; pivots beside the drive axle, swing 6.2–6.5 | 60 / 0 / 60 | per business (recoloured) | WAREHOUSE_STANDARD.md (aisles, racks, staging, the pup) | The mast must extend; one collision box; propane tank or battery (it parks at a charger) |
| **Pallet jack** (`GrindLineAssets.AcademyPalletJack`, `CPKit.palletJack`) | Equipment | Approved model. Parked props (9) | 6.12 × 2.40 × 4.76; forks 4.2 long | — | 12 / 0 / 12 | per business | the box truck at the academy's dock 1: 0.75 off its walls | — |
| Utility trailer (Sawyer's yard) | Equipment | Existing, parked prop | 15.7 × 7.4 × 5.8 | — | built from parts | Sawyer | — | Reuse as the light trailer behind pickups |

### 2.2 Still to build (proposed targets)

Targets are real proportions, rounded to the stud. The base model is the approved body each one
starts from, so the family keeps one look.

| Vehicle | Category | Priority | Target size | Wheelbase, turn | Base model | Gameplay use |
|---|---|---|---|---|---|---|
| Parked sedan and parked SUV (`ParkedSedan`, `ParkedSUV`) | Passenger | **1** (approved 2026-12-18; after your pickup approval) | as the traffic sedan and SUV | as the traffic cars | the traffic sedan and SUV, static pieces merged (section 14, "Merging static body pieces") | every parked passenger car, in any neighbourhood or commercial site; moving traffic keeps the traffic cars |
| Compact car | Passenger | **1** (Economy Motors), **2** (compact delivery car) | 14.5 × 5.9 × 4.8 | 8.9, 17 | the traffic sedan, shortened | affordable personal car; small deliveries |
| Sedan (dealer copy) | Passenger | **1** | 15.65 × 6.44 × 4.66 (as the traffic sedan) | 9.28, 18 | the traffic sedan | Economy Motors |
| Premium sedan | Passenger | **1** (Premier Automotive) | 16.5 × 6.3 × 4.8 | 9.9, 19 | the traffic sedan, lengthened, premium wheels, lights and trim | premium personal car |
| Premium SUV | Passenger | **1** | 16.8 × 6.7 × 5.9 | 9.8, 19 | the traffic SUV, premium details | premium personal car |
| Sports car | Passenger | 4 (or 1, if Premier Automotive should show one) | 14.8 × 6.3 × 4.1 | 8.8, 18 | a new body in the same detail level | later |
| Luxury and performance cars | Passenger | 4 | — | — | — | later |
| Standard work pickup (dealer and work copy) | Light commercial | **1** and **2** | 20.15 × 7.64 × about 6.5 (if its height is corrected) | 12.27, 22 | **built and approved 2026-12-18** (section 14): the heavy-duty pickup's body on single rear wheels, 21.1 × 6.8 × 6.8, as the traffic pickup is a lifted lifestyle model | Commercial Motors; Level 13 |
| Heavy-duty pickup | Light commercial | **1** | 21.5 × 8.0 (dual rear wheels) × 6.8 | 14.0, 24 | **built 2026-12-17** (section 14): a new crew-cab body shared with the utility truck, as the traffic pickup is a lifted off-road model | Commercial Motors |
| Utility (service-body) truck | Light commercial | **1** | 21 × 8.0 × 7.5 | 13.5, 24 | **built 2026-12-17** (section 14): the heavy-duty pickup's cab with a service body | Commercial Motors, Auto Service |
| Compact courier van | Light commercial | **1** and **2** | 17 × 7.0 × 7.0 | 11.0, 20 | **built 2026-12-17** (section 14): a new compact body, as the cargo van is too wide to shorten | Commercial Motors; Junction; Level 13 |
| Refrigerated box truck | Medium commercial | **1** | 31.5 × 8.8 × as the corrected box truck | 19.94, 36 | **built 2026-12-17** (section 14): the box truck with a refrigeration unit above the cab, so its length stays 30.81 | Commercial Motors; Harvest Foods |
| Liftgate box truck | Medium commercial | **1** (Commercial Motors may show it) and **3** | the box truck + a fold-under liftgate (about 1 longer) | 19.94, 36 | the box truck | deliveries where there is no dock (section 4) |
| Flatbed (rollback) tow truck | Medium commercial | **1** (Collision & Recovery, 2 trucks) | 30 × 8.5 × 9.5, deck 21 long | 19, 36 | **built 2026-12-18; your corrections 2026-12-18** (section 15): the box truck's chassis, its cab without the roof fairing and a 21-long dark steel deck, 29.85 × 8.5 × 8.25 | towing and recovery |
| Premium lifestyle pickup | Light commercial | 4 | 20.15 × 7.64 × 7.23 (as built) | 12.27, 22 | the lifted traffic pickup (kept for this, 2026-12-18) | later: a premium personal pickup (not set) |
| Sleeper tractor | Heavy commercial | **1** | 26 × 8.5 (9.5 with mirrors) × 13.5 | 19.5, 41 | **built 2026-12-17** (section 12): a new generated body, as the day cab was too short to stretch | Commercial Motors; parked rigs at the Travel Center |
| 48-ft dry van trailer | Heavy commercial | 4 | 48 × 8.5 × 13.5, floor 4.3–4.6 | kingpin to axles 41 | the pup's box, lengthened, tandem axles | later routes |
| 53-ft dry van trailer | Heavy commercial | **1** (the Travel Center's parked rigs, with the sleeper tractor) | 53 × 8.5 × 13.5, floor 4.3–4.6 | 45.5 | **built 2026-12-17** (section 12): the pup, lengthened | the Travel Center; later routes |
| Refrigerated trailer | Heavy commercial | 4 | 53 × 8.5 × 13.5 + a fridge unit | 45.5 | the 53-ft van | later |
| Flatbed trailer | Heavy commercial | 4 | 48 × 8.5, deck about 5 | 41 | the academy's flatbed deck | later |
| Agricultural tractor | Equipment | 4 | 12.5 × 6.5 × 9.0 (with its cab) | 7.5 | a new body | later farm work |
| Agricultural utility trailer | Equipment | 4 | 14 × 7 × 4 | — | the utility trailer | later |
| Harvesting and specialty equipment | Equipment | 4 | — | — | — | later |
| Future bicycle variations | Bicycle | 4 | about 5.5 long | — | the Cruiser's frame and rider fit | later (needs your approval: the bicycle is approved) |

## 3. Master vehicle development standards (approved 2026-12-17)

1. **Realistic proportions and visual quality.** Real dimensions at 1 stud to 1 ft, real wheel
   positions and sizes, glass, lights, mirrors, bumpers and trim, in the premium stylized-realistic
   look of the approved props. Never blocky or toy-like. Before approval, each new model is
   checked against its real class's size range and shown in a picture beside an approved vehicle.
2. **Dimensions recorded on every model** (attributes, names under 50 characters): `Length`,
   `Width` (body, without mirrors), `Height`, `Wheelbase`, `FrontOverhang` and `RearOverhang`
   (measured from the axles), `WheelRadius`, `TurnRadius`, `CargoFloor` (height of the load floor
   above the ground), `Class` (none, B or A), `LibraryKind`, `Livery`, `Operational`.
3. **Wheelbases and turning.** Every new kind gets a turning check in the truck simulator before
   any building is designed around it. Planning sizes may be bigger than the model, for a margin
   (the box truck is planned at 35, built 30.8). Turning radii by kind are in section 2.
4. **Wheels.** Separate wheel parts, each on its own joint, so they can spin and the front ones
   steer (as the traffic bodies already do). Dual rear wheels where real trucks have them.
5. **Collision.** One simple box per body (cab, box, trailer) that collides. The detailed meshes
   don't collide, touch or take queries. The props built so far collide part by part: fix that when
   each becomes playable.
6. **Driver seating and posture.** A marked driver's seat point and posture on each kind (the
   rider's saddle and grips on bicycles, as the Cruiser has), used when it becomes driveable.
7. **Doors and cargo access.** Doors that will open are separate parts: cab doors, side doors, rear
   doors, roll-up doors, liftgates, tow decks.
8. **Cargo floors and loading** (section 4):
   - dock-loaded vehicles (box trucks, trailers) have their floor within 1 of the dock height;
   - vans, pickups, cargo bikes and liftgate trucks load at ground level;
   - cargo capacity uses the existing `Config/Cargo` system (`BUILT_IN` units by vehicle id; a
     pallet is 16 units), so deliveries work for any vehicle.
9. **Phones.** Part budgets:
   - bicycles: 20 or fewer;
   - cars and vans: 50 parts (40 meshes) or fewer, like the traffic bodies;
   - trucks and equipment: 60 or fewer;
   - tractor-trailers: 80 or fewer.
   No shadows from vehicle lights. One livery card per side. Triangle counts are measured in a
   playtest before a model is approved.
10. **Colours and company liveries.** One base model per kind. A livery is lettering cards plus
    parts tagged `Paint`; it never changes the shape. The van proves this: one model, four
    companies today. Next on the van: Brightwater Linen and future player-owned businesses.
11. **Fits the world:**
    - car spaces 9 × 18;
    - travel lanes 11 or more;
    - truck parking lanes 14 × 84;
    - dock doors (section 5);
    - **approved:** commercial service-bay doors 14 × 16 (the corrected box truck is 12.48 high, a
      sleeper tractor 13.5);
    - **approved:** passenger service-bay doors 10 × 10;
    - **approved:** display spaces at least 10 × 22 for passenger cars and pickups, filled only
      from this library;
    - turning checked at every junction and driveway a vehicle uses.
    A pickup (20.15) is longer than a car space (18), so pickup parking is sized for it. Section 7
    has every vehicle's clearances in these spaces and doors.
12. **Future driving, deliveries and equipment.** Driving is planned as the `Seated` mount already
    described in `Config/Vehicles` (a server-run body moved by the driver's inputs). Not built.
    - Forklift work follows WAREHOUSE_STANDARD.md section 4 (tight steering, a precision mode,
      alignment help, phone lift controls, placement markers), also approved for exploration only.
    - Purchase, prices, fuel, upkeep and unlock levels are not set. Each needs your approval. The
      direction for fuel, doors, coupling and ownership is recorded in section 13 (not built).
13. **Paint keeps what isn't paint** (set 2026-12-18). Paint variations keep the headlights,
    windows, grilles, tyres, trim and other unpainted materials as they are, in every vehicle
    family. How: a body made by the generator gets a paint mask (section 14, "Paint masks"). Parts
    built in Studio take the paint only where they are tagged `Paint`.

## 4. The box truck and the docks (approved 2026-12-17; the truck corrected)

**The approved standard:**
1. **One dock height:** about 3.85 above where trucks stand, as all 25 docks are built. No dock is
   changed.
2. **Every dock-loaded vehicle has its cargo floor within 1 of it:** box trucks 3.8–4.1, trailers
   4.3–4.6.
3. **Adjustable dock plates** (levelers) that tilt ±1, built when loading gameplay is.
4. **A liftgate version of the box truck** (approved for later), for deliveries where there is no
   dock: The Copper Spoon, Motor Row, Maplewood's shops.
5. **Ground-level loading stays** for vans, pickups and cargo bicycles: the van bays at WB Produce,
   Lakeside, Brightwater Linen, The Copper Spoon and the academy. Nothing there changed.

**What was done.** The floor was already level with the docks (section 1.1), so lifting the box
2.2, as first proposed, would have put the floor 2.3 above them. The approved result (the floor
at the docks, the box well above the cab, a realistic height) came from making the box taller from
its floor up instead:
- `GrindLineAssets.AcademyBoxTruck`: the cargo box mesh is 1.25 times as tall, with the underside
  of its floor kept at 3.35.
  - The floor went from 3.93 to 4.07 and the roof from 10.65 to 12.48, 2.5 above the cab roof.
  - The inside is about 8.1 high, where it was about 6.5.
  - Its length (30.81), wheelbase (19.94), overhangs and wheels are unchanged.
- Its rear frame rails were moved inboard of the dual tyres, which they passed 0.1–0.2 into, and up
  under the box (2.25–3.0). The rear bumper's posts were lengthened to meet them.
- Its measurements are attributes on the model: `Length`, `Width`, `Height`, `Wheelbase`,
  `FrontOverhang`, `RearOverhang`, `CargoFloor`, `Class`, `LibraryKind`.
- The original is kept as `ServerStorage.RetiredAssets.AcademyBoxTruck_Original`.
- The academy's Fleet was rebuilt (both box trucks), and `AcademyFleetBoxTruck` refreshed with
  `Academy.saveLibrary`. Liveries follow the box: the academy's and Junction's builders place them
  from the box's centre.
- Junction's Fleet was rebuilt from the library with no code change; its livery follows the box.
- Sawyer's dock 2 and Lakeside's dock 3 now have the corrected truck (section 6).
- `CPKit.settleVehicle` (new, shared) stands a truck in a sloping truck well: its rear wheels on
  the pad, its front wheels on the ramp.
- **The front wall (2026-12-17, after your picture of Sawyer's dock 2).** The box's mesh has no
  front face. Once the box was 1.25 times as tall, it stood open above the cab, and from beside
  the cab you could see into it. A `FrontWall` part closes it, as on the pup:
  - 0.9 behind the box's front, in the box's colour;
  - it doesn't collide, touch or take queries;
  - it is in the library's two trucks and the five placed copies (13 parts each now). The builders
    copy the library's truck, so a rebuild keeps it.

**The seven checks, made before the copies were replaced** (pictures 4–11 in
`captures/vehicle-library/`):

| Check | Result |
|---|---|
| Chassis and cargo box | The box's floor sits on its own cross-members over the chassis: the floor's underside is at 3.35, the chassis top at 2.35–2.8 and the rear frame rails' top at 3.0. Nothing floats, and no gap shows from the side |
| Appearance and proportions | 30.81 × 9.50 × 12.48. The box stands 2.5 above the cab roof, as on a real 26-ft box truck (12.5–13 high). Pictures 6–8 show it beside the original |
| Wheels and suspension | The tyres' tops are at 3.11 and the floor's underside at 3.35 (0.24 clear). The frame rails now clear the inner dual tyres. The front wheels are unchanged |
| Cargo floor and the docks | The floor is at 4.07 (pictures 5 and 9: level camera, marks every 0.25). Measured at each dock after the copies were replaced:<br>- The academy's dock 1: 0.27 above the dock (4% over a 6-long dock plate).<br>- Sawyer's dock 2: 0.31 below, pitched 4° (its front wheels stand up the well's ramp).<br>- Lakeside's dock 3: 0.32 below, pitched 4.3°.<br>- Junction's dock 3: 0.57 below, pitched 4.8°.<br>All within the ±1 standard |
| Rear doors and cargo access | The doors are drawn on the one-piece box, so **they don't open yet**. When they become a part, the opening will be about 8.0 wide × 7.6 high, with the inside 8.1 high and about 8.3 wide. A roll-up door part is on the list (section 8) |
| Loading areas, roads and service bays | The length and wheelbase are unchanged, so every turning check stands. At 12.48 high:<br>- under the academy's fleet shed rafter: 4.5 clear;<br>- under its dock canopy: 6.9;<br>- under Sawyer's dock canopy: 3.8;<br>- under Lakeside's dock canopy: 7.0;<br>- under Junction's dock seal head: 2.5;<br>- through Sawyer's exit gantry (signed 15 ft): 3.1;<br>- through Motor Row's 16-high truck doors: 3.5.<br>At the sloping wells (Sawyer, Lakeside, Junction) the box's top leans back toward the building. At Junction it presses 0.4 into the dock seal, as a real seal is meant to take. Ground-level van bays are unaffected |
| Pallet jack loading | The jack with a 3.4-wide pallet passes the 8-wide opening with 2.3 each side. Inside, it stays 0.75 off the walls, as before. A pallet's load up to 5.2 high fits under the 8.1 inside height. The step at the dock plate is 0.27 at the academy and 0.31 at Sawyer |

**Still to do:**
- **Junction (optional tidying, its builder's session):** its rear tyres stand 0.13 into the pad,
  because Junction lowers the truck its own way. `CPKit.settleVehicle` would stand them on it.
- **Later, when the truck becomes playable-ready:** a roll-up rear door part, one collision box,
  separate wheels.

## 5. Loading dock standards (approved 2026-12-17)

| Standard | Size |
|---|---|
| **Minimum for new loading dock doors** | **9 wide × 10 high**, with a 7.2-wide dock plate |
| **Preferred** | **9 × 10.8** (the Commerce Park standard, built at the academy) |
| **Existing doors that work** | **unchanged**: the older 9 × 10 doors; Junction's and Lakeside's 8.4 × 10.6 |
| **Dock plates** | adjustable, tilting ±1 to bridge a vehicle's floor and the dock. They cover every floor in the library: the box truck from 0.6 below to 0.3 above, the pup 0.6–0.7 above |

**Why these sizes:**
- **What passes through a dock door:**
  - the forklift: 3.9 wide, mast 7.9 lowered;
  - a loaded forklift: its load tops out at about 5.2 with the forks low;
  - a pallet jack with a 3.4-wide pallet.
- **What it opens onto:**
  - a trailer: 8.8 wide outside, 8.4 inside, its roof inside about 9.4 above the dock floor (the
    pup);
  - the corrected box truck: about 8.3 inside, about 8.1 high inside.
- **The 9 width** lets a forklift reach the trailer's whole inside width when the truck stops up to
  0.3 off centre. Phone players won't back in perfectly.
- **The 10 height** clears loads stacked to the trailer's roof (9.4).
- **The preferred 10.8** adds room for the forklift lifting at the doorway.
- **Junction's and Lakeside's 8.4 doors** equal the trailers' inside width, so trucks must stop
  centred, which wheel guides do.

The same standard is in [WAREHOUSE_STANDARD.md](WAREHOUSE_STANDARD.md).

## 6. The out-of-scale props (retirements approved 2026-12-17)

Retired models move to `ServerStorage.RetiredAssets`, outside the active library, with attributes
saying when and why, what replaced them and which references were checked. They can be deleted
once nothing needs them. No obsolete copy stays in the world.

| Prop | What was wrong | Done |
|---|---|---|
| **Pickup, 12 long** (`PickupTruck`) | A lifted pickup about 40% too short, with oversized wheels | **Replaced and archived.** Sawyer's yard now has the standard pickup (20.15 long) in Sawyer's slate, with SAWYER and LUMBER & BUILDING SUPPLY on its front doors in ochre and white (picture 12). It is hitched to the utility trailer as before (its rear bumper 0.4 ahead of the coupler), clear of everything around it and with more than 60 clear ahead. Sawyer.luau no longer names the old prop |
| **Box truck, 18.5 long** (`BoxTruck`) | Short for its width and height (18.5 × 8.9 × 11.5) | **Replaced at both and archived.**<br>- **Sawyer:** the corrected 26-ft box truck, plain white (a supplier's), backed onto dock 2 with its rear at the bumpers and its front wheels up the well's ramp (picture 11). It is 3.8 under the dock canopy, and its floor 0.31 below the dock.<br>- **Lakeside:** the corrected truck in Lakeside's approved livery, redrawn for the longer, taller box: the plum band with the range and the champagne pinstripe along the whole box, LAKESIDE / EVENT RENTALS centred and larger, the cab's doors plum (pictures 13 and 14). It stands where the old one did on dock 3, 7.0 under the canopy, its floor 0.32 below the dock, tyres on the pad and the ramp (0.01–0.02).<br>No copy is left in the world, and no builder names the old model |
| **Parked sedan, 95 parts** (`Sedan`) | Twice the phone budget; never placed | **Archived.** The one reference left is the benchmark house's driveway car in `src/kit/Scene.luau`, which is run only by hand and skips the car when the model is missing. That file is Maplewood's and was not changed |

### The archive's notes in full (shortened in Studio 2026-12-19)

Roblox refuses attribute texts over 50 characters (since 2026-12-19), so the archive's notes were
shortened in Studio. Here they are in full, with the short text each now has.

| Where in `ServerStorage.RetiredAssets` | Attribute | In full | Now |
|---|---|---|---|
| (the folder) | About | Retired and superseded library models (docs/world/VEHICLE_LIBRARY.md section 6). No builder uses them; kept until every reference is checked, then they can be deleted. | Retired models; see VEHICLE_LIBRARY.md section 6 |
| AcademyBoxTruck_Original | Superseded | 2026-12-17: GrindLineAssets.AcademyBoxTruck's cargo box made 1.25 times as tall (approved: realistic proportions). Kept to restore it if needed. | 2026-12-17: box made 1.25x taller; kept to restore |
| AcademyBoxTruck_Original | Made | 2026-12-17: Studio mesh generation, segmented; cargo box lengthened to 26 | Generated 2026-12-17, segmented, box 26 long |
| Sedan | Retired | 2026-12-17 (approved): 95 parts (93 meshes, 79 colliding), twice the phone budget; never placed | 2026-12-17: 95 parts, twice the phone budget |
| Sedan | ReplacedBy | the game's sedan (ReplicatedStorage.Vehicles.Sedan) | ReplicatedStorage.Vehicles.Sedan |
| Sedan | ReferencesChecked | src/kit/Scene.luau (the benchmark house's driveway car, run only by hand): it skips the car when the model is missing | src/kit/Scene.luau skips it when it's missing |
| PickupTruck | Retired | 2026-12-17 (approved): 12 long, about 40% short, oversized wheels | 2026-12-17: 12 long, 40% short, oversized wheels |
| PickupTruck | ReplacedBy | the game's pickup (ReplicatedStorage.Vehicles.Pickup), placed by Sawyer.luau in Sawyer's colours | ReplicatedStorage.Vehicles.Pickup (Sawyer.luau) |
| PickupTruck (and a piece in it) | FirstUsed | Sawyer Lumber & Building Supply, Westbridge (Milestone 12.3) | Sawyer Lumber & Building Supply (Milestone 12.3) |
| BoxTruck | Retired | 2026-12-17: the 18.5-long box truck prop, short for its width and height (approved retirement) | 2026-12-17: 18.5 long, short for width and height |
| BoxTruck | ReplacedBy | GrindLineAssets.AcademyBoxTruck (the corrected 26-ft box truck) | GrindLineAssets.AcademyBoxTruck (26 ft) |
| BoxTruck | ReferencesChecked | 2026-12-17: Sawyer and Lakeside rebuilt with AcademyBoxTruck; no copy left in Workspace; no builder names it | 2026-12-17: Sawyer, Lakeside rebuilt; none left |

## 7. Motor Row's approved spaces and doors, checked (2026-12-17)

**Approved:**
- display spaces filled only from this library;
- display spaces at least 10 × 22 for passenger cars and pickups;
- commercial service-bay doors 14 × 16;
- passenger service-bay doors 10 × 10.

Every vehicle meant to use them was checked with `tools/westbridge-plan/vehicle-clearances.luau`
(planning only). It uses the measured vehicles and the targets for those still to build, their
widths with mirrors and their front doors' length. The turning checks use the truck simulator's
kinematic model, keeping 0.5 clear.

**A 10 × 22 space**, with the same vehicle parked in the next space:

| Vehicle | Width with mirrors | Mirror to mirror | Front door opens | Room at each end |
|---|---|---|---|---|
| Compact car (target) | 6.6 | 3.4 | 3.2 (fully) | 3.8 |
| Sedan | 6.5 | 3.5 | 3.2 (fully) | 3.2 |
| Premium sedan (target) | 7.0 | 3.0 | 3.4 (fully) | 2.8 |
| SUV | 7.4 | 2.6 | 2.8 | 3.1 |
| Premium SUV (target) | 7.6 | 2.4 | 3.3 | 2.6 |
| Standard pickup | 7.9 | 2.1 | 2.4 | 0.9 |
| Heavy-duty pickup (target) | 8.6 | 1.4 | **2.0** (a driver needs about 2.2) | **0.2** |

- **Every car, SUV and the standard pickup fits**, with room to open a door and walk between them.
- **The heavy-duty pickup is too big for 10 × 22.** Proposed for it: **11 × 24**, which gives 3.0
  for its door and 1.25 at each end. **Approved 2026-12-18:** it takes the larger display space.

**Commercial vehicles on show** (proposed sizes: 2.2 for a door beside each, 1.5 at each end):

| Vehicle | Space |
|---|---|
| Utility truck | 13 × 24 (approved 2026-12-18 with 0.85 at each end, provided it blocks no walkway or drive) |
| Courier van | 12 × 20 |
| Cargo van | 14 × 23 |
| Box truck | 14 × 34 |
| Refrigerated box truck | 14 × 35 |
| Flatbed tow truck | 13 × 33 |
| Day cab tractor | 13 × 20 |
| Sleeper tractor | 13 × 29 |

**The service doors** (vehicle centred; room each side with mirrors, and overhead):

| Door | Vehicles | Each side | Overhead |
|---|---|---|---|
| 10 × 10 | cars and SUVs | 1.2–1.8 | 3.9–5.3 |
| 10 × 10 | standard pickup | 1.0 | 2.8 |
| 10 × 10 | heavy-duty pickup | **0.7** (tight: better through the 14 × 16 shop) | 3.2 |
| 14 × 16 | vans, utility truck | 2.6–3.1 | 8.5–9.0 |
| 14 × 16 | box trucks, tow truck | 2.2 | 3.5 (6.5 the tow truck) |
| 14 × 16 | day cab, sleeper | 1.8–2.2 | 2.5–2.6 |

**Turning: the depth needed in front.** These are for driving straight in with one move at full
lock, measured from the space's or door's line:

| Vehicle | Aisle to a 10-wide space: forward / backing in | Apron to its service door: forward / backing in |
|---|---|---|
| Compact car | 21.0 / 13.3 | 28.3 / 17.1 |
| Sedan | 24.3 / 14.2 | 29.8 / 17.7 |
| Premium sedan | 26.8 / 15.6 | 32.3 / 19.6 |
| SUV, premium SUV | 28.4–28.6 / 16.4–16.5 | 32.4–33.1 / 20.0–20.6 |
| Standard pickup | 35.8 / 20.3 | 38.6 / 24.3 |
| Heavy-duty pickup | 39.6 / 23.5 | 42.1 / 32.5 |
| Courier van, cargo van | — | 30.6–34.1 / 17.9–19.8 |
| Utility truck | — | 38.6 / 22.5 |
| Box truck, refrigerated box truck, tow truck | — | 55.9–56.3 / 32.9–33.0 |
| Day cab | — | 44.3 / 29.6 |
| Sleeper tractor | — | 61.8 / 37.6 |

**What this means for Motor Row** (sent to the Motor Row session):
- A 24-wide customer aisle suits cars pulling in forward, and every car and pickup backing in. SUVs
  and pickups pulling in forward need 28–36, or a second move.
- The truck shop needs about **56–62 of apron** in front of its doors for trucks driving straight
  in, or about **33–38** for trucks backing in.
- The car shop needs about **30–33** in front of its doors (cars and SUVs, forward), or 18–21
  backing in.

## 8. Prioritized development checklist (approved 2026-12-17)

**Rule for every item:**
- built in Grind Line Test only;
- checked against section 3;
- turning-checked;
- shown to you in pictures;
- no driving, prices, fuel or unlocks;
- Studio changes and saves coordinated with the other sessions (one shared save).

**Priority 1: Motor Row**, in its build order (agreed with the Motor Row session, 2026-12-17). Each
business waits for your review of the one before, and nothing holds up construction:
- Motor Row's builders make no vehicles. An empty place carries an attribute naming the vehicle
  meant for it, and the library's copies are dropped in later.
- **Dealer copies** of approved bodies are static display copies with the playable-ready parts
  (separate wheels, one collision box, a seat point).
- **Each new body** comes to you for approval as a picture beside an approved vehicle, with its
  measurements and turning check.

1. **The box truck corrected** (section 4): **done** 2026-12-17. Left for when it becomes
   playable-ready: a roll-up rear door part, one collision box, separate wheels.
2. **The Travel Center:**
   - until the new models exist: the approved day cab and 28-ft pup in one truck lane, and the
     approved pickup at a car pump;
   - new: **the sleeper tractor and the 53-ft dry van**, for parked rigs: **approved 2026-12-17**
     (section 12). Three display rigs (white, blue, and red with the Harvest Foods van) replace
     the day cab stand-in, in lanes P1, P2 and P6 (the Motor Row session's Vehicles section). P3,
     P4, P5, P7 and both diesel lanes stay free for players: the lanes rigs can enter from both
     directions.
3. **Westbridge Commercial Motors** (after the Travel Center's review): **done, approved
   2026-12-18** (section 14):
   - dealer copies: the box truck, the day cab and pup;
   - new: the heavy-duty pickup, the utility truck, the courier van, the refrigerated box truck and
     the standard work pickup (the sleeper tractor comes from step 2), with the box truck made
     playable-ready. The cargo van is left out of the collection;
   - its truck shop doors are 14 × 16 and its display spaces at least 10 × 22 (approved). The
     heavy-duty pickup takes the larger 11 × 24 space (section 7);
   - **placed on the lot** by the Motor Row session, saved in version 58 (2026-12-18), now with you
     for review;
   - left: colours on the lot. The paint masks are in the library (2026-12-18); the lot takes
     them when the Motor Row session reruns its Vehicles section.
4. **Motor Row Collision & Recovery:** **the 2 flatbed tow trucks**, parked in the fenced yard:
   **built 2026-12-18, corrected 2026-12-18** (section 15); the cab without its fairing and the paint masks are in the library (2026-12-18),
   and reach the yard when the Motor Row session reruns its Vehicles section.
5. **Auto Service and the Spa:** customer cars in the bays and the wash tunnel:
   - **the compact car**, the sedan, **the premium SUV**;
   - its bay doors are 10 × 10 (approved 2026-12-17, replacing the concept's 7.2-wide doors, which
     left the premium SUV under 0.3 a side). The Motor Row session has it.
6. **Economy Motors and Premier Automotive:** the compact car, the sedan, **the premium sedan** and
   the premium SUV (and a sports car, if Premier should show one).

**Priority 2: Levels 11–13:**
7. The commercial cargo bicycle: the Junction cargo bike with the Cruiser's rider fit and cargo
   slots (a playable entry needs your approval).
8. The compact delivery car, the work pickup and the courier van as Level 11–13 vehicles (the
   cargo van is out of the active collection, 2026-12-18):
   their cargo units in `Config/Cargo` and their cargo spaces on the model. Proposed for your
   approval, nothing set.

**Priority 3: commercial equipment:**
9. Finalize the forklift and pallet jack standards (WAREHOUSE_STANDARD.md):
   - the extending mast;
   - one collision box;
   - battery or propane;
   - the three academy decisions (WAREHOUSE_STANDARD.md section 3) and the warehouse audit's
     concerns, as you decide them.
10. Dock compatibility (approved, section 5): adjustable dock plates (with loading gameplay), the
   liftgate box truck variant, and the van bays as the ground-level standard.
11. Reusable equipment assets in the library, each with its measurements.

**Priority 4: later:**
12. Full-size highway tractors, the 48-ft dry van, the refrigerated and flatbed trailers (the 53-ft
    van comes in Priority 1).
13. Freight terminal equipment and specialty vehicles; sports, luxury and performance cars.
14. The agricultural tractor and utility trailer, then harvesting equipment.

**Housekeeping (small, with your approval):**
- correct the overhang attributes on the van and the traffic bodies;
- store the library's `Bicycle` at full size;
- ~~retire the three props in section 6~~: approved and done.

## 9. Vehicle storage (proposed, for later)

With 36 players a server can't spawn every owned vehicle:
- vehicles stay **in storage** (saved records);
- only the one a player takes out appears in the world;
- when the player leaves, or after a while unused, it goes back to storage;
- fleets work the same way: an inactive fleet is a list, not parked trucks.

The commercial fleet yard (MOTOR_ROW_PLAN.md) shows a few parked trucks as scenery and a list of
what each player keeps there. The design and limits need your approval.

## 10. How it was measured

- **The models:** every vehicle in `ServerStorage.GrindLineAssets`, `ReplicatedStorage.Vehicles` and
  `ServerStorage.VehicleDrafts`, and every placed copy in Westbridge, measured by script in Grind
  Line Test:
  - sizes from the parts' corners;
  - wheelbases from the wheel parts' centres;
  - widths without parts named as mirrors;
  - parts, meshes and colliding parts counted.
- **The docks:** from each leveler's top, straight down to the ground 3, 10, 25 and 40 out from the
  building (the truck wells slope up from about 10 out).
- **Headroom:** the lowest thing above each placed box truck.
- **Room along each prop:** rays along its length from its ends.
- **Turning:** `tools/westbridge-plan/truck-sim.luau`, with the as-built sizes.
- **Motor Row's spaces and doors:** `tools/westbridge-plan/vehicle-clearances.luau` (run with
  `lune run tools/westbridge-plan/vehicle-clearances`), from the measured traffic bodies (widths
  with mirrors, front doors' length) and the targets in section 2.2.
- **Cargo floors:** a level camera at the rear doors with marks every 0.25 above the ground,
  checked against rays to the floor. (The draft's 2.2 came from a bounding box: section 1.1.)
- **Triangles:** each mesh's faces counted with `AssetService:CreateEditableMeshAsync` in Edit mode;
  a plain part counted as 12.
- **Pictures:** saved in `captures/vehicle-library/` (not committed).

## 11. Variety, order of work and what each family records (approved 2026-12-17)

**Variety.** The dealerships carry enough vehicles to feel real and busy. Each pair keeps a look of
its own:
- economy and premium passenger vehicles;
- standard and heavy-duty pickups;
- utility trucks;
- compact courier vans and full-size cargo vans;
- standard and refrigerated box trucks;
- day cab and sleeper tractors.

**How they're built:**
- reusable base models, varied by paint colours, trim, wheels and company liveries;
- no needless copies, and no more geometry or parts than a model needs;
- real proportions at the game's quality, never blocky or toy-like.

**Order of work:**
1. the box truck (done, section 4);
2. the Travel Center's sleeper tractor and 53-ft trailer (built, section 12);
3. Commercial Motors' inventory;
4. Collision & Recovery's flatbed tow trucks;
5. Auto Service's and Precision Auto Spa's vehicles;
6. Economy Motors' and Premier Automotive's inventory;
7. the cargo bicycle and the other Level 11–13 delivery vehicles;
8. the remaining commercial equipment.

**Playable-ready.** Display and parked vehicles don't drive yet. Each base model is still built so
that a playable version needs no new model: separate wheels (one part per side of each axle),
simple collision boxes, a driver's seat point, coupling points and the measurements as attributes.

**Each new family records:**
- dimensions;
- part and mesh counts, and triangles where they can be counted;
- collision;
- wheelbase and turning;
- colours and liveries;
- what it's for in the game;
- whether it's a display, ambient or playable vehicle;
- how it fits the roads, spaces, doors and docks it will use.

Each comes with exterior pictures for your approval. When the dealer lots are filled, their total
cost to the game is measured.

**Not now:** buying vehicles, fuel use, driving, prices, unlock levels, payouts and progression
changes. The approved bicycle and its mechanics stay as they are. Vehicle work runs alongside Motor
Row's construction. **This library is the source of every vehicle in The Grind Line.**

## 12. The sleeper tractor and the 53-ft dry van (approved 2026-12-17)

**Approved:** the sleeper tractor, the 53-ft dry van, the Harvest Foods livery and the seven paint
colours, as built and shown below. The black panels behind the sleeper and the fifth wheel's place
are accepted as they are; no more cosmetic work is wanted on them now.

**Pictures 16–20** in `captures/vehicle-library/`:
- 16: the tractor's side (in green);
- 17: both rigs beside the approved day cab rig and box truck;
- 18: the Harvest Foods rig's side;
- 19: three of the paint colours;
- 20: the rear.

**How they were made:**
- The day cab (16.3 long, wheelbase 10.6) was too short to stretch into a sleeper.
- Studio's generator was asked for a sleeper tractor several times. It makes short, wide shapes, so
  the best result (a white long-nose sleeper with a high roof) was rescaled to real proportions:
  1.28 times as wide, 1.69 times as tall and 1.93 times as long.
- Its wheels were replaced by the box truck's approved wheels, cut per side.
- The 53-ft van is the approved 28-ft pup lengthened, so the trailers stay one family.
- `tools/westbridge-build/VehicleKit.luau` builds all three from the pieces in
  `GrindLineAssets.VehicleParts`. `VK.saveLibrary(GrindLineAssets)` saves them.

| | Sleeper tractor | 53-ft dry van | The rig |
|---|---|---|---|
| Model | `GrindLineAssets.SleeperTractor` | `DryVan53` | `SleeperRig53` (the two, coupled) |
| Size (measured) | 26.0 × 8.1 (8.84 with mirrors) × 13.5 | 53.0 × 8.5 × 13.5 | 73.5 × 8.84 × 13.5 |
| A real one | sleepers: 25–27 long, 8.0–8.5 wide, 13.5 high | 53 × 8.5 × 13.5 | the WB-67: 73.5 long |
| Load height | fifth wheel 4.25 | **floor 4.5**: 0.65 above the docks (approved: trailers 4.3–4.6) | — |
| Parts / meshes / colliding | 10 / 8 / 2 | 50 / 5 / 1 (a livery adds 4) | 60 / 13 / 3 (budget 80) |
| Triangles | 11,482: body 4,426, chassis 3,114, wheels 3,942 | about 5,700: meshes 5,159 and 44 plain parts | about 17,200 |
| Collision | two invisible boxes: the cab (8.1 × 12.85 × 15.3) and the frame (8.2 × 2.8 × 10.6, kept under the trailer's nose). The meshes don't collide, touch or take queries | one box, the body (8.4 × 9.85 × 52.9) | three boxes, none overlapping |
| Wheelbase | 17.29 to the tandem's centre, axles 4.3 apart; overhangs 4.39 front, 2.16 behind the rear axle | kingpin to the tandem's centre 45.5 (as the WB-67), axles 4.1 apart; 3 ahead of the kingpin, 2.45 behind the rear axle | — |
| Turning | 36.4: the front axle at full lock, at the WB-67's angle (28.4°) | follows the tractor | truck-sim `sleeper53`: every Travel Center lane, as the WB-67 (below) |
| Wheels | 6 parts: steer left and right, two drive axles (duals) left and right; 3.44 across | 4 parts (duals) | — |
| Seat and coupling | `DriverSeat` attachment (left side, 6.4 up); `FifthWheel` (4.25 up) | `KingpinPoint` (4.25 up, 3 from the front) | coupled by them |
| Colours and liveries | 7 paints: White, Silver, Charcoal, Red, Burgundy, Blue, Green (`VK.paint`) | plain white; a company livery is one lettering card and one painted band a side (`VK.livery`). The first is Harvest Foods | any tractor with any trailer |
| Use in the game | parked rigs at the Travel Center; Commercial Motors' display (a 13 × 29 space); later Class A work (not set) | the Travel Center; later freight routes (not set) | — |
| Status | static display and parked prop; playable-ready; `Operational` false | the same | the same |

**How it fits:**
- **The Travel Center's truck lanes (14 × 84):** 2.6 to spare each side with mirrors, 10.5 in
  length.
- **Turning at the Travel Center** (`tools/westbridge-plan/sleeper-check.luau`, with WB-67 rigs
  parked in the lanes beside; truck-sim `sleeper53`). The built rig does as well as the WB-67 the
  Travel Center was drawn for (MOTOR_ROW_PLAN.md), or better:
  - in from the connector: all 9 lanes, at least 2.1 clear (the WB-67: 1.9);
  - in from town: lanes P3 to D2, as the WB-67 (rigs come in from the connector);
  - out to Loop East: all 9 lanes, at least 2.5 clear (the WB-67: 2.2);
  - at the junction, left onto the connector: radius 30, swinging across Loop East's other lane
    for 60 before it, as planned for rigs.
  - Turning right onto Gateway Drive it would need radius 44, but that turn is for town trucks;
    rigs aren't routed that way.
- **Its diesel lanes:** the lowest part of the canopy is 16.7 up, 3.2 over the rig.
- **The docks:** the van's floor is 0.65 above them, inside the ±1 standard.
- **The truck shop's 14 × 16 doors:** 2.6 a side with mirrors, 2.5 overhead.
- Section 7 checked the target (9.5 wide with mirrors, wheelbase 19.5, turn 41). The built rig is
  narrower and turns tighter, so section 7's spaces, doors and aprons stand with room to spare.

**Worth knowing:**
- The paint tints the whole cab. The glass, tyres and dark trim stay dark; the bumper and lamps
  take a little of the colour. The cab is a Part with a SpecialMesh, because a MeshPart with a
  texture ignores its colour.
- The black panels behind the sleeper are the generated cab's side extenders. They don't take the
  paint, as on many real trucks.
- The fifth wheel sits where the generator put it, 1.81 behind the drive axles' centre (a real one
  sits at or just ahead of it). Under the trailer it doesn't show, and the turning check allows for
  it. The gap between the cab and the trailer is 5.2 (a real one is about 3–5).
- The van's rear doors are drawn on the box and don't open yet, as on the pup. Its box texture has a
  slightly uneven dark band along the bottom edge, from the pup's mesh.

## 13. Future gameplay requirements (set 2026-12-17, fuel confirmed 2026-12-18; not built)

You set these for the vehicles to come. **None is implemented yet:** they are the requirements
each model is built ready for. MASTER_DEVELOPMENT_ROADMAP.md section 6 ("Fuel") records the same
fuel decisions.

| Requirement | What it means | How the models are ready for it |
|---|---|---|
| **Trailer rear doors that work** | Loading and unloading assignments open a trailer's rear doors. | The van and the pup have their doors drawn on the box. Each needs a door part (two swing doors, or a roll-up door), like the box truck's roll-up door already on the list (section 4). |
| **Coupling and uncoupling** | A tractor hooks up to a trailer and drops it again. | Every tractor has a `FifthWheel` attachment and every trailer a `KingpinPoint` (4.25 up). The van's landing gear is in separate parts, so it can be lowered for a dropped trailer. |
| **Ownership and registration** | Vehicles fit the future systems for owning and registering them. | Every model names its kind (`LibraryKind`), its class (`Class`: none, B or A) and its company (`Livery`). One base model per kind, so a record only needs the kind, the paint and the livery. Storage stays as proposed in section 9. |
| **Fuel for player-owned motor vehicles only** | Vehicles a player owns use fuel. Vehicles an employer provides for NPC work never need refuelling. Bicycles use none. | Nothing is set on the models. Fuel use, tank sizes and prices wait for your approval. |
| **Fuel used only while driving** (2026-12-18) | A vehicle uses fuel only while it is being driven, never while parked, stored or on show. | Nothing to build on the models: display and parked copies are `Operational` false. |
| **Fuel paid automatically** | Fuel bought is taken automatically from the right account: the player's own, or their business's. | Nothing to build on the models. It belongs to the bank and business systems. |

**Not yet (your words, 2026-12-18):** "No fuel mechanics, pricing or payment interfaces should be
implemented yet." And: "Do not implement laundry, shower, vending machine, fatigue or other
lifestyle mechanics at this stage." The Travel Center's showers and vending machines stay
scenery.

## 14. Westbridge Commercial Motors' collection (approved 2026-12-18, with corrections)

**Your decision (2026-12-18):**
- **approved:** the standard and refrigerated box trucks, the compact courier van, the heavy-duty
  pickup, the utility service truck and the standard work pickup;
- **corrections:** the courier van's paint must leave its headlights, grille and other unpainted
  parts alone, and the same goes for every vehicle family (section 3, standard 13). The
  heavy-duty pickup's rear dually fenders should blend into the body where practical;
- **rejected:** the older rounded delivery van (the traffic cargo van), from the active
  collection;
- **kept for later:** the lifted off-road pickup, as a future premium lifestyle vehicle rather than
  the standard commercial work truck;
- **display spaces:** the heavy-duty pickup takes the larger space; the utility truck's clearance
  is fine provided it blocks no walkway or drive;
- no regenerating approved vehicles, and no long cosmetic work.

**What goes on show** (MOTOR_ROW_PLAN.md; `CM.SHOW` in `motor-row-plan.luau` and
`CommercialMotors.luau`): one of each, in three rows facing the Loop. Every one comes from this
library.

**Placed** by the Motor Row session, saved in version 58 (2026-12-18, tag
`checkpoint-12-4-commercial-motors`), with you for review:
- row 1: `BoxTruck`, `RefrigeratedBoxTruck`, `AcademyDayCab`;
- row 2: `SleeperTractor`, `AcademyPup`, `UtilityTruck` (a 25.3 × 13 space);
- row 3: `CourierVan`, `WorkPickup`, `HeavyDutyPickup` (24.1 × 13, larger than the 11 × 24 asked
  for);
- each space is the vehicle's length plus 3, and 13 wide. The pad lies wholly south of every truck
  move, so nothing stands in a walkway or a drive. The traffic van and pickup aren't used;
- **unpainted (factory white) for now:** without the paint masks a colour would tint the lights and
  glass too. The masks are in the library since 2026-12-18; the Motor Row session rebuilds the
  lot's Vehicles section and adds colours.

The approvals (the rows as first planned):

| Row (as planned) | On show | Library model | State |
|---|---|---|---|
| 1 | Box truck | `BoxTruck` (the approved truck, made playable-ready) | **approved** 2026-12-18 |
| 1 | Refrigerated box truck | `RefrigeratedBoxTruck` | **approved** 2026-12-18 |
| 1 | Day cab tractor | `AcademyDayCab` | approved (one mesh: its wheels aren't separate yet) |
| 2 | Sleeper tractor | `SleeperTractor` | approved (section 12) |
| 2 | Heavy-duty pickup | `HeavyDutyPickup` | **approved** 2026-12-18; fenders reshaped (below); the larger 11 × 24 space |
| 2 | Utility truck | `UtilityTruck` | **approved** 2026-12-18 |
| 2 | Courier van | `CourierVan` | **approved** 2026-12-18; paint mask waiting (below) |
| 3 | Standard work pickup | `WorkPickup` (**new**, below) | **approved** 2026-12-18 |
| 3 | ~~Cargo van~~ | ~~the traffic `Van`~~ | **rejected** from the collection 2026-12-18 |
| 3 | 28-ft pup trailer | `AcademyPup` | approved |

The lifted traffic `Pickup` no longer stands for the work pickup. It is kept for a later premium
lifestyle pickup (section 2.2). Your words (2026-12-18): "The oversized pickup is acceptable as an
off-road variant, but our standard commercial pickup should have conventional wheels and
suspension." So the Travel Center's pump and Sawyer's yard keep it as the off-road variant, and
`WorkPickup`, on conventional wheels, is the standard commercial pickup.

**How the lot gets its variety:** the same base models in different paint and trim, not new models.
The box trucks, pickups, vans and tractors take the same seven paints (`VK.PAINT`). A display copy
carries no company livery unless you ask for one.

### The standard work pickup (built and approved 2026-12-18)

`VK.workPickup` builds it: the heavy-duty pickup's crew cab and bed on single rear wheels, with no
fenders. It is the standard commercial pickup; the heavy-duty pickup is its dually version.
Pictures 34 and 35 in `captures/vehicle-library/`: two work pickups in white and silver beside the
heavy-duty pickups, and both from behind.

| | Standard work pickup |
|---|---|
| Model | `GrindLineAssets.WorkPickup` (`VK.workPickup`) |
| Size (measured) | 21.09 × 6.8 (8.0 with mirrors) × 6.77 |
| Cargo floor | about 3.25 |
| Parts / meshes / colliding | 20 / 10 / 2 |
| Triangles | 5,934 |
| Collision | two invisible boxes: the cab and the bed |
| Wheelbase and turning | 13.44, as the heavy-duty pickup; turn about 25.3 |
| Wheels | four: steering and driving, one per side of each axle (2.9 across) |
| Seat | `DriverSeat` (left side, 3.4 up) |
| Colours and liveries | the seven paints; display copies have no livery |
| Use in the game | Commercial Motors' display; later a Level 13 work vehicle (section 8, item 8: not set) |
| Status | static display; playable-ready; `Operational` false |
| How it fits | a 10 × 22 space: 1.0 a side but only 0.45 at each end, so on show it suits an 11 × 24 space (1.5 a side, 1.45 at each end); the 10 × 10 car doors: 1.0 a side, 3.2 overhead; the 14 × 16 shop doors: 3.0 a side |

### The heavy-duty pickup's rear fenders (reshaped 2026-12-18)

The first fenders bulged out of the bed's side like add-on flares. They are now one smooth shape
with the bed: their top runs level with the bed's top (4.26 up), they taper back into the bed's
side at both ends, and their colour is matched to the bed's paint. Still 8.4 wide over the
fenders. Picture 33: the pickup from the side.

### Paint masks (built 2026-12-18; uploaded and in the library 2026-12-18)

**Done, 2026-12-18.** The six masks and the tow truck's new cab are uploaded (as images, and the cab
as a model, owned by the game's owner), and the bodies in `GrindLineAssets.VehicleParts` are
MeshParts with their masks. The library models were rebuilt with them: the same parts, names,
attachments, sizes and pivots as before, checked one by one, except the tow truck, which is 2
lower without its roof fairing, as you asked. At white they look exactly as before. The world's
copies change when the Motor Row session reruns its Vehicles sections.

| Body | Mask (image) |
|---|---|
| `CourierBody` | rbxassetid://138735241336628 |
| `WorkCab` | rbxassetid://133054478254868 |
| `WorkBed` | rbxassetid://124035606040644 |
| `SleeperBody` | rbxassetid://79187903251001 |
| `BoxCab` | rbxassetid://100713912836200 |
| `TowCab` | rbxassetid://89308493420870, on its own mesh rbxassetid://113590559917313 |

- **Checked in Studio:** a red courier van, work pickup, box truck and tow truck, and a blue
  heavy-duty pickup and sleeper tractor. Glass, lamps, plates, grilles and trim keep their colours.
- **One correction on the way:** Roblox turns every GLB mesh half round when it imports it (a GLB
  faces +Z, Roblox -Z). The tow cab's first upload came back facing backwards. `VK.saveMeshes`
  now writes meshes turned half round, so they come back as they were; checked point by point.
  The first cab upload and its mask (rbxassetid://131272952671464, rbxassetid://91356666426399)
  aren't used.
- **The files** are in `assets/vehicles` (PNG pictures and the cab's GLB), so they can be uploaded
  again or reused.

*The rest of this section is the history, kept for the record.*

**The problem.** A generated body is one mesh with one picture (its texture). The paint tinted the
whole picture, so on a blue van the headlights, the number plate and the white windscreen
reflections turned blue too.

**The fix, built and previewed (pictures 29 to 32):**
- each body becomes a MeshPart with a `SurfaceAppearance` set to `TintMask`, and the paint becomes
  its `Color`;
- a mask says which pixels take the paint. `VK.paintMask` makes it from the texture:
  - **by colour:** light, grey pixels (the white bodywork) take the paint; coloured, dark and
    mid-grey ones (lenses, glass, tyres, trim, grilles) don't (`VK.MASK_RULE`);
  - **by place:** boxes in the vehicle's frame (`VK.MASK`) take out what the generator drew in the
    body's own white: the courier van's headlights and number plate; the work cab's plate. Glass
    boxes darken the white reflections drawn on the windscreens (courier van, work cab, box truck
    cab);
- the five bodies: `CourierBody`, `WorkCab`, `WorkBed`, `SleeperBody` and the box truck's cab
  (`BoxCab`). `VK.maskPieces` makes them, and every builder uses them as soon as they exist.

**Why it isn't saved yet.** A mask made in Studio lives only until Studio closes; it has to be
uploaded as an image to be kept. From this session, Studio refuses both ways to upload it:
- Roblox's upload functions (`AssetService:CreatePlatformContentAsync` and `CreateAssetAsync`)
  answer "not available yet": they need a Studio beta feature;
- sending the pixels to a local helper that saves them as PNG files, which the upload tool then
  sends, is blocked: the helper's address isn't on Studio's list of allowed sites for agents.

**What it needs from you** (corrected 2026-12-18 from Roblox's documentation). Earlier this section
offered a Studio beta feature as a first choice. That route doesn't work for an agent: Roblox's
documentation says Studio's own upload function refuses agent code like mine ("UnsupportedContext",
the error Studio gave), whatever the beta setting. The one route is three permissions on the test
copy. They are saved per game, so set them with **Grind Line Test** open in Studio:
- **Where:** click **MCP** in the bottom-right corner of Studio, then the **MCP Permissions** tab.
  The other way in is **Assistant**, then **…**, **Settings**, **MCP Permissions**. Corrected
  2026-12-18: the "Start Page, Background agents" path given earlier was wrong.
- **What to set:**
  1. **Connect to the internet**: on. Then, in its **HTTP domain allow list**, add
     `localhost:34999`, keeping what is already listed. Only this computer's helper answers there.
  2. **Publish & manage assets**: `asset:read` and `asset:write` on.
  3. **Upload folders**: add the project's `assets\vehicles` folder.
- **Good to know:** uploads become permanent assets owned by the game's owner. Only the Creator
  Dashboard can remove them.

Then the helper saves the masks as PNG pictures, and the merged pieces as 3D model files, in
`assets\vehicles`. The upload tool sends them to Roblox from there. The files stay in the project,
so any later vehicle or neighbourhood can reuse them.

Then `VK.maskPieces` uploads the five masks, and the tow truck's new cab (section 15) with its
mask, and the library is rebuilt. The Motor Row session then rebuilds its Vehicles sections:
Commercial Motors' (adding colours), the Travel Center's (its three rigs, built by `VehicleKit`,
pick up the masked sleeper body) and Collision & Recovery's (the corrected tow trucks). They
aren't swapped in place; the Travel Center's layout and lanes stay as approved.

Checked again later on 2026-12-18: the upload functions still answer "not available yet", and
Studio's own segmenting tool now fails too ("Asset upload failed"), so nothing new can be saved
as a mesh or a picture from this session until one of the two settings above is on.

**No paint tints glass (2026-12-18, your rule, for every vehicle).** `VK.paint` checks the
bodies first. If any painted body has no mask yet, the whole vehicle stays factory
white (cab, deck and trim together, so the parts match), and the colour asked for is kept in the
model's `PaintWanted` attribute. Once the masks exist, rebuilding the vehicle gives it that
colour. So a coloured vehicle can't be made with tinted windows or lamps, wherever it is built.

### Merging static body pieces, and the parked cars (approved 2026-12-18; started 2026-12-18)

**Your decisions.**
- Relayed by the Motor Row session: "Coordinate with Transportation & Logistics to consolidate
  static vehicle body meshes during the paint-mask rebuild. Preserve independent wheels, glass,
  lights, paintable surfaces, collision geometry and any components required for future
  gameplay." And: "Do not remove parked vehicles solely to reduce draw calls at this stage."
- Your own, the same day: you approved `ParkedSedan` and `ParkedSUV` for stationary parked
  vehicles. Maplewood's moving traffic stays unchanged. You approved these merging standards, and
  asked for:
  - before-and-after measurements for each vehicle and for all of Motor Row;
  - parked models that future neighbourhoods and commercial developments can reuse;
  - no change to the vehicle library until you have tested the work pickup on your phone and
    approved it.

**Why.** From Maplewood's town line (the town's heaviest view), Collision & Recovery's 8 parked
vehicles add 66 to 68 draw calls, 560 studs away, and Commercial Motors' 9 add about 25. With all
of Motor Row in place that view reads 616 to 742 draw calls, against the ~600 guide
(WESTBRIDGE_PERFORMANCE_GUIDE.md, measured by the Motor Row session).

**The standards.**
- **Stays a separate piece:**
  - the wheels, each side on its own;
  - glass;
  - every lamp (they light up when driven);
  - each paintable body, with its paint mask, so every paint colour still works;
  - the collision boxes;
  - seats, coupling points and their attachments;
  - moving parts (the tow truck's tilt frame, deck and wheel lift);
  - anything else a driveable version needs.
- **Merges:** the remaining static pieces of each vehicle (frame rails, bumpers, steps, tanks,
  trim, unpainted body pieces), joined into as few pieces as their materials allow.
- **Kept the same:** each library vehicle's name, size, pivot, attachments and attributes, so the
  builders need no changes. The Motor Row session reruns its Vehicles sections afterwards.
- **No parked vehicle is removed** for performance.

**The parked sedan and SUV (approved).**
- `GrindLineAssets.ParkedSedan` and `GrindLineAssets.ParkedSUV` are new library models. They are
  merged copies of Maplewood's traffic cars (`ReplicatedStorage.Vehicles.Sedan` and `SUV`: 49 and
  55 parts, 40 and 46 of them MeshParts).
- Each keeps its traffic car's size, pivot, wheels, glass, lamps and 7 paint colours.
- They are for parked spots only, never for moving traffic. The traffic cars stay exactly as they
  are.
- **Reusable anywhere:** every parked passenger car in a future neighbourhood, lot or commercial
  site uses these two, through `VehicleKit`, with a colour picked per spot. Collision & Recovery
  is the first to switch: its 4 sedans and 2 SUVs move to the new names when the Motor Row
  session reruns its yard.
- **Blocked, 2026-12-18: the traffic cars' meshes can't be read.** Merging means reading each
  piece's mesh in Studio (`AssetService:CreateEditableMeshAsync`), and Roblox only lets scripts
  read meshes the game's owner has rights to. The traffic cars came from another creator:
  - **the Sedan:** 13 of its 40 meshes can't be read, among them all 7 paint panels and the tyres;
  - **the SUV:** none of its 46 meshes can be read.
  No Studio setting changes this, and copying another creator's meshes into new uploads isn't an
  option. `VK.parkedCar` is written and ready (it merges by look: one `Paint` part, one `Glass`
  part and so on), and works for any car whose meshes the game's owner has rights to. Nothing was
  built or uploaded. (Our own cars, section 16, come in a handful of parts already, so they don't
  need it.)
- **Decided 2026-12-18: our own sedan and SUV** (option 1, section 16). The choices were:
  1. **Our own sedan and SUV** for the library, made like the other library vehicles (Studio's
     generator, with paint masks), then merged. The best saving, but a new look: pictures for your
     approval first. Traffic could later use them too, with your approval.
  2. **Lighter copies of the traffic cars:** the same pieces with their 48 to 54 welds removed
     (parked cars are anchored), and the Sedan's readable pieces merged (glass, mirrors, interior).
     About half the instances; draw calls drop only on the Sedan (about 39 to 32), not on the SUV.
  3. **Leave the traffic copies** on the lots as they are.

**Before-and-after measurements (asked for 2026-12-18).**
- **When:**
  - the "before" set is taken just before the first change, after your pickup approval, so it
    includes all of Motor Row's work up to then;
  - the "after" set is taken once Motor Row has rerun its Vehicles sections;
  - both are taken on the same computer, at the same quality setting (read, never set), in the
    same views.
- **Each vehicle**, one copy at a time in an empty spot, its old and new versions side by side:
  - instances, parts and MeshParts;
  - triangles and draw calls, with the shadow pass apart (Studio's scene analysis, with the
    camera on that vehicle alone);
  - mesh and texture memory;
  - CPU and GPU frame time, for a row of 20 copies against none, divided by 20. One vehicle's own
    cost is too small to read alone.
- **All of Motor Row**, using the fixed views in `tools/westbridge-build/PerfViews.luau`:
  - Maplewood's town line, the Travel Center, Commercial Motors and Collision & Recovery;
  - per view: instances, triangles, draw calls (shadows apart), memory (total, graphics and GPU),
    the frame time and the render thread's CPU and GPU times, averaged over 64 frames from
    Roblox's frame statistics. The MicroProfiler records no GPU times on this laptop.
- **Where they go:** [VEHICLE_PERF_MEASUREMENTS.md](VEHICLE_PERF_MEASUREMENTS.md), made with
  `tools/vehicle-perf/` (the same scripts for both sets), and the Motor Row views in
  WESTBRIDGE_PERFORMANCE_GUIDE.md through the Motor Row session.
- **Started 2026-12-18** after your approval of the pickup and of this work. **The before set is
  taken:** the counts, and the playtest measurements (14 vehicles and 17 Motor Row views, Studio
  after version 80). **The after set is taken too** (version 85): the masks and the tow truck's
  new cab cost nothing measurable; the parked sedan and SUV, the main saving, wait for your choice.
- **A caution:** on this laptop Studio's playtest is held back by the graphics chip, at about 100 ms
  a frame. The numbers compare before with after; they aren't phone frame rates. Your phone test
  is the real check.

**How and when.**
- The generated bodies, the traffic cars' pieces and the masks can only be kept once uploads work.
  The three settings are listed under "Paint masks" above.
- Plain parts (most of the tow truck's 64) can be joined with Studio's solid modelling, which needs
  no upload.
- **Nothing changes yet.** The order, after your pickup approval:
  1. the "before" measurements;
  2. the paint masks and the merging, vehicle by vehicle;
  3. the parked sedan and SUV;
  4. the Motor Row session reruns its three Vehicles sections;
  5. the "after" measurements, then your review.
- **Found 2026-12-18, fixed with step 2:** `VK.paint` does nothing to the Sedan's and the SUV's
  panels, yet still sets the model's Paint attribute to the colour asked for.
  - **Why:** the panels are plain untextured MeshParts (no SurfaceAppearance, SpecialMesh or
    PaintBase), and VK.paint handles only those three kinds.
  - **Today:** Maplewood's traffic sets those parts' colour directly. Economy Motors does the same
    in its own builder after VK.paint (found by the Motor Row session).
  - **The fix:** a fourth case in VK.paint, colouring untextured Paint parts directly. Glass, lamps
    and tyres aren't Paint parts, so they keep their colours.
  - **What it changes:** nothing anyone can see. Only Economy Motors paints sedans and SUVs, and it
    already gives them the same colours; its workaround can then come out.
  - **Done 2026-12-18** after your approval (`VK.paint`'s fourth case), and in Studio the same
    day with the paint masks. It reaches the world when the builders rerun.
- **The upload route, built 2026-12-18:** `tools/vehicle-assets/helper.luau` takes what Studio
  makes and writes it in `assets/vehicles`: masks as PNG files (`VK.saveImage`) and merged meshes
  as GLB files (`VK.saveMeshes`). `open_cloud_invoke` uploads them from there with the Assets API.
  `VK.maskPieces` now works in two steps: send the masks, then remake the bodies with the uploads'
  ids. Used for the paint masks on 2026-12-18.

**Not an option here:** Roblox's SLIM stand-ins only replace models that have streamed out, and
the 3,000-stud streaming minimum keeps Motor Row loaded from Maplewood.

### The box truck family (built 2026-12-17, approved 2026-12-18)

Pictures 21 and 22 in `captures/vehicle-library/`: the approved truck, the new box truck, the
refrigerated one, and both again with blue and red cabs.

`VK.boxTruck` builds the approved 26-ft box truck from its own meshes, ready to be made driveable
later. `VK.boxTruck({ reefer = true })` adds a refrigeration unit. The unit is built from parts
because the generator made a whole small truck instead of the unit.

| | Box truck | Refrigerated box truck |
|---|---|---|
| Model | `GrindLineAssets.BoxTruck` | `RefrigeratedBoxTruck` |
| Size (measured) | 30.81 × 8.8 (9.5 with mirrors) × 12.48, as the approved truck | the same. The unit (5.4 wide, 2.1 high, 1.55 deep) sits on the box's front above the cab, its top at 12.25 |
| Cargo floor | 4.07 (the docks: within ±1) | 4.07 |
| Parts / meshes / colliding | 17 / 7 / 2 (the approved prop: 13 / 5 / 12) | 30 / 7 / 2 |
| Triangles | about 10,200 (meshes 10,104) | about 10,360 |
| Collision | two invisible boxes: the cab and the cargo box. The meshes don't collide | the same |
| Wheelbase and turning | 19.94; overhangs 2.87 / 8.00; turn 36.0 (truck-sim `box`, unchanged) | the same |
| Wheels | 4 parts: steer left and right (2.94 across), duals left and right (3.12) | the same |
| Seat | `DriverSeat` (left side, 4.6 up) | the same |
| Colours and liveries | the seven cab paints; the approved liveries' cards fit it as before | the same; the unit white with a blue badge |
| Use in the game | Commercial Motors' display; deliveries later (not set) | Commercial Motors; refrigerated food deliveries later, such as Harvest Foods' fleet (not set) |
| Status | static display; playable-ready; `Operational` false | the same |
| How it fits | as the approved truck: docks, the 14 × 16 shop doors (3.5 overhead), the 14 × 35 display space | the same |

**Proposed (for later, small):** the businesses' builders place `AcademyBoxTruck`, the parked-prop
version, at Sawyer, Lakeside, Junction and the academy. When each is next rebuilt it could place
`BoxTruck` instead. That's the same look, but 2 colliding boxes instead of 12 colliding parts, and
ready to be made driveable later.

### The courier van (built 2026-12-17, approved 2026-12-18; paint mask waiting)

Pictures 23 and 24 in `captures/vehicle-library/`: courier vans in white, blue and red beside the
traffic cargo van, and the white one from the side.

The plan was the cargo van shortened. Its body is one mesh 8.73 wide (section 2.1), so shortening
it would have made a short, wide box. The courier van has its own generated body instead: a compact,
high-roofed city van, scaled to the size in section 2.2. It runs on the traffic van's wheels. The
generator put a made-up emblem on the grille; a plain black badge covers it, so it carries no make.

| | Courier van |
|---|---|
| Model | `GrindLineAssets.CourierVan` (`VK.courierVan`) |
| Size (measured) | 16.98 × 6.6 (7.0 with mirrors) × 7.0; the plan was 17 × 7.0 × 7.0 |
| Cargo floor | about 1.9 |
| Parts / meshes / colliding | 11 / 9 / 1 |
| Triangles | the body 3,688, plus the traffic van's four wheels |
| Collision | one invisible box around the body; the meshes don't collide |
| Wheelbase and turning | 10.75; overhangs 3.11 / 3.11; turn about 20.4 (the plan: 11.0, 20) |
| Wheels | four wheels (tyre and rim each), 2.18 across, named for steering and driving |
| Seat | `DriverSeat` (left side, 2.9 up) |
| Colours and liveries | the seven paints, as the tractors; display copies have no livery. Later: Junction, and Level 13 |
| Use in the game | Commercial Motors' display; later a Level 12–13 vehicle (section 8, item 8: not set) |
| Status | static display; playable-ready; `Operational` false |
| How it fits | a 10 × 22 parking space with 3.0 to spare; Commercial Motors' 12 × 20 display space; the 14 × 16 shop doors with 3.5 each side |

### The heavy-duty pickup and the utility truck (built 2026-12-17, approved 2026-12-18)

Pictures 25 to 28 in `captures/vehicle-library/`: both in white, the pickup in charcoal and the
utility truck in red, the pickup from the side, and the utility trucks from behind and the side.

The plan was the traffic pickup with a longer bed and dual rear wheels. The traffic pickup turned
out to be a lifted off-road model with big tyres, and its body is one mesh, so its bed can't be
lengthened. The two trucks instead share one new base: a generated crew-cab pickup, its cab and bed
in separate pieces, stretched to 21 long. The pickup uses the bed. The utility truck swaps the bed
for a service body. Both run on the traffic van's wheels, made larger, with dual rear wheels.

- **The dual-wheel fenders** are shaped in Studio (solid modelling): an arch over the outer tyres,
  level with the bed's top and tapering back into its side at both ends (reshaped 2026-12-18,
  above). They take the paint like the body. The generator couldn't make them on their own: it
  made a whole truck each time.
- **The service body** is built from parts, as real ones are steel boxes: three tool compartments a
  side with door seams, latches and handles; wheel wells over the duals; a diamond-plate floor; a
  low tailgate; a headache rack behind the cab; tail, reverse and marker lights; and a step bumper.
- **No make on show:** the generator put a made-up emblem on the grille and tailgate and blurred
  lettering on the doors and tailgate. A plain grille badge, black door mouldings and a black
  tailgate strip cover them.

| | Heavy-duty pickup | Utility truck |
|---|---|---|
| Model | `GrindLineAssets.HeavyDutyPickup` (`VK.heavyDutyPickup`) | `UtilityTruck` (`VK.utilityTruck`) |
| Size (measured) | 21.1 × 8.4 (over the rear fenders; 8.0 with mirrors at the cab) × 6.8 | 22.3 × 8.5 (over the door handles) × 7.1 (the rack's top) |
| Cargo floor | about 3.25 | 3.15 |
| Parts / meshes / colliding | 28 / 16 / 4 | 75 / 13 / 4 |
| Triangles | the cab 4,630, the bed 1,208, the fenders and covers a few hundred, plus six wheels | the cab 4,630, the service body's parts about 700, plus six wheels |
| Collision | invisible boxes: the cab, the bed and the two fenders | the cab, both sides' compartments and the floor |
| Wheelbase and turning | 13.44; overhangs 3.68 / 3.88; turn about 25.3 (the plan: 14.0, 24) | 13.44; overhangs 3.68 / 5.08; turn about 25.3 |
| Wheels | steering 2.9 across; dual rear wheels, inner and outer, named for steering and driving | the same |
| Seat | `DriverSeat` (left side, 3.4 up) | the same |
| Colours and liveries | the seven paints, fenders included; display copies have no livery | the seven paints, the service body included |
| Use in the game | Commercial Motors' display; later a business vehicle (not set) | Commercial Motors' display; later Auto Service and trades (not set) |
| Status | static display; playable-ready; `Operational` false | the same |
| How it fits | the larger 11 × 24 space (approved 2026-12-18): 1.3 a side, 1.45 each end. The 10 × 22 space is too tight (section 7). The 14 × 16 shop doors: 2.8 a side, 9.2 overhead | the 13 × 24 display space: 2.25 a side, 0.85 each end (accepted 2026-12-18, provided it blocks no walkway or drive). The 14 × 16 shop doors: 2.75 a side, 8.9 overhead |

**Commercial Motors' collection is complete and approved** (2026-12-18): nine vehicles for its
three rows, the cargo van left out. Placing them on the lot belongs to the Motor Row session's
builder (`CM.SHOW`); it has the list, the sizes and the spaces (2026-12-18). The paint masks are in
the library since 2026-12-18; left: the lot's rerun with colours.

## 15. Collision & Recovery's flatbed tow truck (built 2026-12-18; your corrections 2026-12-18)

Checklist item 4 (section 8): two flatbed (rollback) tow trucks for Collision & Recovery's fenced
yard on Motor Row. The first pictures, 36 to 38 in `captures/vehicle-library/`, showed a red and
a white one. Your corrections are in pictures 39 to 41.

**Your corrections (2026-12-18), and where each stands:**

| You asked | Done |
|---|---|
| The red paint tinted the windscreen, side windows and headlights; they must keep their colours, on every vehicle | **Done 2026-12-18:** the masks are uploaded and in the library (section 14, Paint masks) |
| Remove the roof fairing inherited from the box truck | **Done 2026-12-18** (uploaded and in the library). Made and previewed in pictures 39 and 40. `VK.towCabMesh` takes the fairing off the box truck's cab: everything above the roof line comes down onto it, so the cab has a flat roof. Picture 41 showed the library copy before the upload |
| The amber light directly above the cab | **With the new cab:** on the roof, over the cab's middle (picture 39). Until then it stays on the fairing's top edge |
| The deck surface dark charcoal or textured steel, with painted outer edges | **Done.** The deck and its sloped tail are dark charcoal diamond-plate steel; the side rails and the headboard take the paint |
| Keep the winch, the cab screen, the toolboxes and the wheel lift | **Kept**, unchanged |
| Ready for the flatbed and wheel lift to move on their own when towing comes | **Done.** Three models, each with its pivot at the point it moves about (picture 40 shows them moved): `TiltFrame` tilts at `TiltPivot` over the rear axle; `Deck` slides back along it and tilts with it; `WheelLift` swings down at `WheelLiftPivot` and holds a vehicle at `LiftPoint`. Each one's collision box is inside it, so it moves too. Nothing moves yet |
| White tow trucks at Collision & Recovery meanwhile | The library copy is white; the Motor Row session places it |
| No change to the chassis or turning | None: the same chassis, wheelbase, length and turning circle |

**How it's made.** It's the approved box truck's chassis, frame and wheels with a deck in place of
the box, so it shares the box truck's look, measurements and turning. The cab is the box truck's
with its roof fairing taken off (`VP.TowCab`, uploaded 2026-12-18). The deck and its equipment are
parts, as real ones are steel. `VK.towTruck` builds it:
- **the deck:** 21 long (19.3 flat and a 1.7 sloped tail with its roller), 8.5 wide, 4.05 up (the
  box truck's floor is 4.07). Dark diamond-plate steel with painted side rails and stake pockets,
  red tail and marker lights on a crossmember under the tail;
- **the tilt frame:** the subframe under the deck, on the truck's frame;
- **the headboard,** a little behind the cab: posts, a top bar, a solid lower plate and a
  see-through window guard of upright bars, with two amber work lights;
- **the winch** at the deck's front, its cable and hook along the deck;
- **under the deck:** the two tilt cylinders, a diamond-plate toolbox each side between the wheels,
  and the wheel lift folded under the tail;
- **an amber light bar** on the cab's roof;
- the frame is cut back to end under the tail.

| | Flatbed tow truck |
|---|---|
| Model | `GrindLineAssets.FlatbedTowTruck` (`VK.towTruck`) |
| Size (measured) | 29.85 × 8.5 (9.5 with mirrors) × 8.25 with the new cab (the light bar; the roof 7.96, the headboard 8.05). The library copy, still on the box truck's cab, is 10.3 high |
| A real one | medium-duty rollbacks: 28–32 long, decks 19–22, 8.5 wide, 9.5–10.5 high with the light bar |
| Deck | 21.0 long, 4.05 up; `DeckLoad` attachment where a towed car's centre goes |
| Parts / meshes / colliding | 64 / 6 / 4 (60 visible parts, as the truck budget; the 4 are invisible boxes), with either cab |
| Triangles | 7,736 with the box truck's cab; the new cab has 74 fewer |
| Collision | four invisible boxes: the cab, the deck (players can stand on it), the headboard and the wheel lift. The meshes and the detail parts don't collide, touch or take queries |
| Wheelbase and turning | 19.94, overhangs 2.87 front / 7.05 rear; turn 36.0, as the box truck (truck-sim `box`) |
| Wheels | 4 parts, as the box truck: steer left and right (2.94 across), duals left and right (3.12) |
| Seat and attachments | `DriverSeat` (left side, 4.6 up); `TiltPivot`, `DeckLoad`, `HookPoint` (the winch hook at rest), `WheelLiftPivot`, `LiftPoint` |
| Moving parts | `TiltFrame` (2 parts), `Deck` (39 parts with its 2 boxes), `WheelLift` (5 parts with its box); each model's pivot is its pivot point, and its `Moves` attribute says how it moves |
| Colours and liveries | the seven paints (cab, rails and headboard together; the deck stays dark steel), once the masks exist; until then white. A Collision & Recovery livery can be added later as cards on the doors (not made) |
| Use in the game | parked in Collision & Recovery's yard; towing and recovery later (not set) |
| Status | parked prop; playable-ready; `Operational` false |
| How it fits | Collision & Recovery's 13 × 33 spaces (section 7): 1.75 a side with mirrors, 1.6 at each end. The 14 × 16 shop doors: 2.25 a side, 5.7 overhead (7.75 with the new cab). Apron and turning as the box truck (section 7) |

**Worth knowing:**
- The new cab was checked another way first. Studio's solid modelling can cut the fairing off, but
  its result isn't saved with the place (the mesh isn't stored), and it refuses the cab as it
  comes (its mesh has open edges). Studio's segmenting tool would also need an upload. So the
  flattened cab waits for the same permission as the paint masks.
- The flattened roof keeps the fairing's own white, with a thin dark line at its front edge where
  the fairing met the roof (picture 39).
- Placing the trucks belongs to the Motor Row session, which reruns Collision & Recovery's
  Vehicles section whenever the library copy changes.

## 16. Our own sedan and SUV, and the red day cab (decided 2026-12-18)

### Your decisions (2026-12-18, through the Motor Row session)

- **The Motor Row vehicle updates are approved** (the masks, the tow trucks' new cab, the colours,
  and the paint workaround taken out).
- **The white day cab is acceptable for now.** The red paintable day cab is recorded as a future
  asset replacement (below).
- **The sedan and SUV:** you chose **our own optimized models**, "so we have full control over
  performance, paint, customization and future gameplay". The traffic sedan and SUV stay in place
  until their replacements are developed and approved. This mustn't delay Westbridge gameplay
  development.

### What the new sedan and SUV must do (your six requirements)

1. **Original models:** made for the game (Studio's generator, as every library vehicle), with
   no piece taken from another creator's car. Wheels included.
2. **Lightweight:** few pieces and no unneeded mesh pieces.
3. **Independent wheels, glass, lights and paintable body.** Each is its own part, so paint
   never reaches the glass or the lamps, and the lamps can light up.
4. **Consistent dimensions and collision:** fixed sizes (below), recorded as attributes, with
   invisible collision boxes, as every library vehicle has.
5. **They fit everywhere the stand-ins go:** parking spaces, the dealers' displays, the repair
   bays and the car wash.
6. **One shared model, two variants:** a driveable-ready base model, and an optimized static copy
   for parked and display spots.

### The plan (for your approval with the pictures)

**Sizes: within the stand-ins'**, so every site fits as built (the Motor Row session checks
every site again before any swap if a size changes):

| | Sedan | SUV |
|---|---|---|
| The stand-in today (measured, with mirrors) | 15.65 × 6.46 × 5.16 | 15.87 × 7.38 × 6.58 |
| Target | 15.6 × 6.4 × 5.1 at most | 15.8 × 7.3 × 6.5 at most |
| Wheelbase and wheel radius (as the stand-in) | 9.27, 1.13 | 9.61, 1.35 |
| Must fit | 9-wide customer stalls; the Auto Service bays; the Auto Spa's express tunnel and vacuum spaces | the same, and Premier's plinths and turntable |

**Your further requirements (2026-12-19):**
- They're the foundation of the game's permanent passenger-car library, not stand-ins for Motor
  Row only.
- **Looks:** realistic, as the approved work pickup is; nothing blocky or cartoonish.
- **Efficient:** few triangles as well as few parts and draw calls. About 10 parts and 10 draw
  calls a parked car is the target, as long as the looks don't suffer.
- **Ready for customizing later:** other wheels and premium paint finishes. The structure allows
  for them; neither is built now.
- **The parked and the driveable-ready versions look the same** from outside.
- **The original editable files are kept** for later changes.
- **You choose the designs:** at least three visually distinct candidates of each car, shown to
  you before any is chosen.
- **Your pictures:**
  - front, side, rear and three-quarter views;
  - several paints;
  - side by side with the cars they replace;
  - the parked and the future driveable versions' specifications;
  - the measured instances, parts, triangles and draw calls.
- **Once you approve:** the Motor Row session swaps them in, and the measurements are taken again.
- **Unchanged:** Maplewood's traffic, the approved pickup handling, no more driveable vehicles, and
  the red day cab's mask on the backlog.

**How each is made:**
1. **Candidates:** Studio's generator makes the car already in its parts (its own segmentation):
   - the body;
   - the windows;
   - the headlights and the taillights;
   - the four wheels.

   Each candidate is limited to about 12,000 triangles (the stand-ins have 13,200 to 13,700). At
   least three visually distinct sedans and three SUVs go to you, as pictures from the same views,
   beside the stand-ins. **You choose.** They're labelled **Sedan A, B and C** and **SUV A, B and C**.
2. **Scaled to size, rescaled to real proportions** (changed 2026-12-19, below). The generator
   makes cars short for their width, so each is lengthened to the size above, as the sleeper
   tractor and the work pickup were. It's made taller by 40% of the lengthening and stays within
   the width. The wheels stay round.
3. **The pieces, in `GrindLineAssets.VehicleParts`:**
   - `<Kind>Body`, `<Kind>Glass`, `<Kind>HeadLamps`, `<Kind>TailLamps`;
   - `<Kind>Wheel`: one wheel, placed four times, the right side turned half round. The four are
     one mesh, so they draw as one.

   They're the owner's own meshes, so they can be read, merged and changed later.
4. **Paint:** the body gets a paint mask, as the library's other bodies, so trim, grille and plates
   keep their colours. The glass and lamps are their own parts, so paint can't reach them.
5. **Collision and attachments:**
   - invisible collision boxes (the body and the cabin);
   - the seat point (base model only);
   - the measurements as attributes (`Length`, `Width`, `WidthMirrors`, `Height`, `Wheelbase`,
     overhangs, `WheelRadius`, `TurnRadius`), as the work pickup has.
6. **The two versions, built from the same pieces** (so they look the same):
   - `GrindLineAssets.Sedan` and `GrindLineAssets.SUV`: the base models, ready for driving later
     (driving them needs your approval of that phase);
   - `GrindLineAssets.ParkedSedan` and `GrindLineAssets.ParkedSUV`: the same parts, with no seat
     point. The Motor Row sites change one word in their MODELS tables to use them.
7. **Room for customizing later** (not built):
   - **Wheels:** each wheel is its own part at a fixed hub point (`Axle`, `Side`, `WheelRadius`,
     `WheelWidth`, and `WheelStyle` "Standard"), so another wheel of the same size can take its
     place.
   - **Paint finishes:** the body's paint is a SurfaceAppearance with its mask kept apart
     (`PaintMask`, and `Finish` "Standard"). A premium finish (metallic, pearl, matte) can later
     add its own surface maps without touching the mesh or the mask.
8. **The original files kept:**
   - the chosen cars' parts as one GLB and their texture as a PNG (`assets/vehicles/<Kind>Source.glb`
     and `<Kind>Texture.png`), in the repository;
   - the generated model itself, in `GrindLineAssets.VehicleSources`.
9. **Pictures for your approval:** each chosen car's front, side, rear and three-quarter views in
   several paints, beside the stand-in it replaces, with both versions' specifications and the
   measured counts. **Nothing is replaced before you approve.**

**Expected saving** (to be measured): a sedan or SUV of about 10 parts and 6 to 10 draw calls,
against 39 to 47 for the stand-ins. Motor Row has 31 of them, and Premier 8 more.

**Approved 2026-12-19:** this plan, with no further requirements. Once these two cars are
finished and optimized, the same process becomes the standard for future vehicles.

**When:** after the Grind Line Test publication (Studio is held until it's done; this slot is
first in the queue after it). This is the vehicle library's own work, apart from the Westbridge
gameplay.

**The upload hold, 2026-12-19:**
- **What happened:** the first attempt to generate the candidates failed with Roblox's "User is
  moderated" (HTTP 403). Nothing was added to the place.
- **Lifted:** the account was cleared the same day.
- **No interim cars:** none from plain parts, and no reuse of the traffic cars' meshes.

### The candidates (made 2026-12-19)

**Chosen 2026-12-19: Sedan A** (the modern family sedan) **and SUV B** (the three-row family SUV).
They become `Sedan`, `SUV`, `ParkedSedan` and `ParkedSUV` through the build above (steps 3 to 9).
**Nothing is replaced before you approve the finished pair.**

**Pictures:** `captures/vehicle-library/car-candidates/`.
- **Two sheets:** `Sedan-candidates.jpg` and `SUV-candidates.jpg`.
- **Each sheet:**
  - front, rear and both three-quarter views of the row;
  - the line nose to tail, then each car's side and a close-up;
  - today's car and the work pickup alongside.
- **Paint:** all white, as generated. Paint comes with the paint mask, after your choice.

**What the generator does:**
- **Short cars:** every car came out about 1.65 times as long as it is wide; a real car is about
  2.4. Asking for real proportions in the prompt changed nothing (one more sedan was tried).
- **The fix:** each is rescaled as the sleeper tractor was. It's lengthened to the library's
  length, made taller by 40% of that, and keeps its width. The wheels keep their round shape.
- **Lamps named backwards:** Sedan B's rear lamps came out named "headlights", so it was placed
  backwards. It now carries `LightsSwapped`, and the kit turns it round.

**At the library's size** (length × width with mirrors × height, in studs):

| | Generated | Stretched (long, tall) | At the library's size | Wheelbase | Wheel | Triangles |
|---|---|---|---|---|---|---|
| **Sedan A**: modern family sedan | 10.72 × 6.40 × 3.95 | 1.46, 1.18 | 15.60 × 6.40 × 4.67 | 10.03 | 2.12 | 11,442 |
| **Sedan B**: classic three-box sedan | 11.65 × 6.40 × 4.26 | 1.34, 1.14 | 15.60 × 6.40 × 4.84 | 9.42 | 2.31 | 10,768 |
| **Sedan C**: sporty fastback sedan | 10.34 × 6.40 × 4.17 | 1.51, 1.20 | 15.60 × 6.40 × 5.01 | 10.10 | 2.44 | 11,370 |
| Today's sedan (stand-in) | | | 15.65 × 6.46 × 5.16 | | | 13,200 to 13,700 |
| **SUV A**: modern crossover | 13.10 × 7.30 × 6.26 | 1.21, 1.04 | 15.80 × 7.30 × 6.50 | 10.26 | 2.79 | 11,512 |
| **SUV B**: three-row family SUV | 12.58 × 7.30 × 5.85 | 1.26, 1.10 | 15.80 × 7.30 × 6.45 | 10.10 | 2.58 | 11,392 |
| **SUV C**: premium SUV | 11.45 × 7.30 × 5.49 | 1.38, 1.15 | 15.80 × 7.30 × 6.32 | 10.39 | 2.80 | 11,634 |
| Today's SUV (stand-in) | | | 15.87 × 7.38 × 6.58 | | | 13,200 to 13,700 |

- **Each candidate as generated:** 8 mesh parts (body, windows, two lamp parts, four wheels), each
  with its own texture.
- **Once built:** the four wheels become one mesh placed four times. The expected count is about 10
  parts and 6 to 10 draw calls, measured after the build.

**Two spares, not shown:**
- **A fastback sedan:** too like Sedan C, and taller.
- **A boxy off-roader:** it would have needed stretching 1.83 times, and one window drew blank.

**Kept in Studio:** the eight generated models, in `ServerStorage.TL_CarCandidates`. The two
chosen ones are copied into `GrindLineAssets.VehicleSources` (done at the build); the rest are
deleted once you approve the finished pair.

**The localhost refusals (cause found 2026-12-19):** your setting for `localhost:34999` was in
place all along, and nothing needs changing. From the session's own record of every helper call:
- **In Edit on 2026-12-19,** the helper answered all day before and after. Only two calls were
  refused ("not in the Assistant HTTP allowlist"), one minute apart. They came about half an hour
  after Roblox began refusing uploads ("User is moderated"), and four minutes after the account was
  cleared. Nothing was changed before the next calls worked again. So the refusal came from Studio
  while the account came back, most likely, and it cleared by itself.
- **By design, not a fault:**
  - other ports (34996 to 34998, tried on 2026-12-17 and 18) aren't on the list;
  - Play's server view never has the assistant's internet access ("Assistant HTTP permissions are
    not configured"), so helper calls run in Edit only.
- **If it's refused again:** wait a few minutes and try once more in Edit. If it's still refused,
  `VK.carPieces(VP, kind, gen, false)` builds a car without its mask. It stays white, with the
  colour asked for kept in `PaintWanted`, until the mask is added. You aren't asked to set it again.

### The build (2026-12-19, waiting for your approval)

Sedan A and SUV B were built into the library in one Edit-only Studio turn. **Nothing in the place
uses them yet:** Motor Row and Maplewood still have today's cars until you approve this pair.

**What's in the library** (`ServerStorage.GrindLineAssets`):
- **The models:** `Sedan` and `SUV` (ready for driving later: invisible collision boxes, wheels
  split per side, measurements as attributes, `Operational` false), and `ParkedSedan` and
  `ParkedSUV`. Each Parked model is built from the same pieces, so parked and drivable look the
  same.
- **The pieces** (`VehicleParts`): `SedanBody`, `SedanGlass`, `SedanHeadLamps`, `SedanTailLamps`,
  `SedanWheel`, and the same five for the SUV. The four wheels are one mesh, placed four times
  (each wheel keeps its hub point, for a wheel swap later).
- **Paint:** each body has its paint mask, so only the bodywork takes the colour. The glass,
  lamps, wheels, grille, trim and plates keep their own look. Masks: `MaskSedanBody`
  (rbxassetid://121171968508029) and `MaskSUVBody` (rbxassetid://77970829843285), both approved by
  moderation.
- **The originals:** the two generated models, unchanged, in `GrindLineAssets.VehicleSources`
  (`SedanGenerated`, `SUVGenerated`). Their files are in `assets/vehicles`: `SedanSource.glb` and
  `SUVSource.glb` (every part as built, the wheels before they were merged), the eight textures of
  each (`SedanTexture*.png`, `SUVTexture*.png`), and the two masks.
- **Later finishes:** each body carries `Finish` "Standard" and each wheel `WheelStyle` "Standard",
  ready for premium paint and other wheels. Neither is built.

**Measured** (one copy each; today's from `VEHICLE_PERF_MEASUREMENTS.md`):

| | Size (L × W with mirrors × H) | Wheelbase | Instances | Parts | Meshes | Triangles | Draw calls |
|---|---|---|---|---|---|---|---|
| **New sedan** (`Sedan`) | 15.60 × 6.40 × 4.66 | 10.03 | 12 | 10 | 8 | 11,192 | about 5 (estimated) |
| `ParkedSedan` | the same | 10.03 | 11 | 10 | 8 | 11,192 | about 5 (estimated) |
| Today's sedan | 15.65 × 6.44 × 4.66 | 9.28 | 106 | 49 | 40 | 13,746 | 39 (measured) |
| **New SUV** (`SUV`) | 15.80 × 7.30 × 6.45 | 10.10 | 12 | 10 | 8 | 11,414 | about 5 (estimated) |
| `ParkedSUV` | the same | 10.10 | 11 | 10 | 8 | 11,414 | about 5 (estimated) |
| Today's SUV | 15.87 × 7.38 × 6.58 | | 118 | 55 | 46 | 13,205 | 47 (measured) |

- **Parts:** the 10 are the 8 visible meshes (body, glass, two lamp parts, four wheels) and two
  invisible collision boxes. The drivable model has one more instance than the parked one.
- **Draw calls:** an estimate from the five different mesh-and-texture pairs (the four wheels
  share one). They'll be measured with Studio's frame stats in Motor Row's after-measurements.
- **Fit:** both are within today's cars' sizes, so they fit every space today's cars use (parking
  spaces, service bays, car washes, dealer displays).

**Not approved yet (Julie, 2026-12-24):** "we do need to fix the bumpers especially the red one. why
not use the same cars we already ahve?" The new sedan and SUV stay out of the game; every placement
uses today's cars (`ReplicatedStorage.Vehicles`). After Levels 11 and 12, and after the Road Bike
proposal: their front bumpers and grilles are cleaned up, the red SUV first, and new close-ups go to
Julie.

**The clean fronts (2026-12-25, made on disk; Julie sees close-ups from Studio before any use):**
- **What was wrong:** the generator put the whole bumper, grille and lamps in a few blurred pixels of the
  body's picture. The paint mask goes by colour, so it painted the grille's bars and the badge, and left a
  ragged grey line along every black edge. The separate headlight pieces had jagged edges of their own.
- **The fix:** the front is cut out of the body as one piece, `<Kind>Front`, with a sharp picture of its own:
  grille bars, a plain badge (nobody's logo), headlights, side vents, lower intake and trim. Its lumps are
  smoothed. It takes the old lamps' place, so each car keeps 10 parts and about 5 draw calls.
- **The rest of the body:** the paint now reaches every dark edge, with no grey line. The white strip over the
  SUV's windscreen, which never took the paint, is dark glass.
- **Not changed:** the shape, size, wheels, windows, collision boxes and measurements; the rear lamps, which are
  still a little rough close up.
- **Triangles:** the SUV 11,234 and the sedan 10,862 (11,414 and 11,192 before).
- **The headlights are now drawn on the front,** not separate pieces. Lights that switch on, if these cars are
  ever driven, need small pieces added over them.
- **How:** `tools/vehicle-assets/car-fronts/make.ps1` (no Studio needed) writes `<Kind>Meshes.glb`,
  `Mask<Kind>Front.png`, `Mask<Kind>Body2.png` and `SUVGlass2.png` in `assets/vehicles`, and draws both cars to
  look at. All are uploaded (2026-12-25; the ids are in `VK.CAR_FRONTS`). Next, in a Studio turn:
  `VK.carFronts` for each car, the close-ups, and `VK.saveCars`.

**Placing today's cars: by their pivot, never by `GetBoundingBox`.** The pivot is on the ground between
the wheels, but the invisible `Root` reaches 0.5 below it, so a car put down by its box floats by 0.5.
(Found 2026-12-24: the cars parked at Motor Row's businesses and four of Commerce Park's vans stand
that way in the place today.)

**Pictures:** `captures/vehicle-library/car-build/`, and all fourteen on one sheet,
`Sedan-and-SUV-for-approval.jpg`:
- each car in the seven paints (White, Silver, Charcoal, Red, Blue, Green, Burgundy), from the
  front and three-quarter;
- both beside today's sedan and SUV and the work pickup: front, rear, both three-quarter views and
  the sides;
- close-ups of each, front and rear.

**Seen in the pictures:**
- **Close up:** the generated textures are rough in places, mostly round the front bumpers. From
  normal play distance they read well.
- **The SUV:** it has a small antenna on its rear roof.
- **Silver:** the kit's Silver is very light, close to White.

**After your approval:**
1. **Motor Row:** today's sedans and SUVs swapped for `ParkedSedan` and `ParkedSUV`, then measured
   again. This goes through the Motor Row session.
2. **Clean-up:** the six unchosen candidates are deleted from `ServerStorage.TL_CarCandidates`.
3. **Unchanged:** Maplewood's moving traffic stays as it is, and no other vehicle becomes drivable.

### The red paintable day cab (a future asset replacement)

- **Now:** Commercial Motors' `AcademyDayCab` is one textured body with no paint mask. It stays
  **white**, and the builder records the approved red in `PaintWanted`. You accepted this for now.
- **Later:** a paint mask for the day cab's body, made like the other masks. Then Commercial
  Motors' Vehicles section is rerun with the red. The academy's day cab rigs keep the same model,
  so they gain the paint too.
