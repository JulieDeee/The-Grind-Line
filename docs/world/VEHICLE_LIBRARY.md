# The master vehicle library (Transportation & Logistics)

**State: REVISED, FOR YOUR APPROVAL (2026-12-17).** The audit, the corrected measurements, the
standards and the development checklist. **Nothing in the game was changed**:
- no vehicle was resized, made driveable or given a new livery;
- no price, fuel use, purchase, unlock or level rule was added;
- the approved bicycle and its mechanics are untouched.

**Who keeps it:** the vehicle and commercial equipment specialist session (Transportation &
Logistics, appointed 2026-12-17). **Every vehicle in the game comes from this library**, as an
approved base model with reusable company variations (liveries). Other sessions ask for a vehicle
or a livery on an approved model. They don't build their own vehicles.

**How to read it.** Every figure is labelled:
- **measured:** taken in Grind Line Test (2026-12-17) from the model or the place as built;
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

### 1.1 The box truck's cargo floor (measured; a fix proposed in section 4)

| Measured | Value |
|---|---|
| The 26-ft box truck's cargo box | underside 1.64 above the ground, roof 10.65 |
| Its chassis | 0.96–2.80 above the ground. The box sits about 1.2 down inside it |
| Its cab roof | 10.01. The box rises only 0.6 above the cab, which is why it looks squat |
| The academy's docks | 3.86 above where the truck stands |
| **The difference** | **the box's underside is 2.2 below the academy's dock floor** |

**Not adopted as a standard.** The truck is wrong, not the docks: every dock in Commerce Park is
built to one height (section 4).

### 1.2 Loading dock doors (measured; a minimum proposed in section 5)

| Where | Door (wide × high) | Leveler width |
|---|---|---|
| The Commerce Park standard, built at the academy | 9 × 10.8 | 7.2 |
| The older buildings: WB Produce, Keystone Foods, Brightwater Linen, Star Laundry, Sawyer | 9 × 10 | 7.2 |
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
| Parked sedan (`GrindLineAssets.Sedan`) | Passenger | Existing, **not placed anywhere** | 14.0 × 6.17 × 4.16 | — | 95 / 93 / 79 | paintable | — | **Retire:** twice the phone budget. Use the traffic sedan for parked cars |
| **Standard pickup** (`ReplicatedStorage.Vehicles.Pickup`) | Light commercial | Existing, ambient traffic | 20.15 × 7.64 × 7.23 (7.94 wide with mirrors) | wheelbase 12.27, overhangs 3.8 / 4.1, wheel radius 1.69; wheels on joints | 50 / 41 / 0 | 7 paint colours | truck-sim `van` covers it | The approved pickup base. It stands about 0.8 taller than a real full-size pickup (about 6.4): check it before using it on show |
| Pickup prop, 12 long (`GrindLineAssets.PickupTruck`) | Light commercial | Existing, parked prop (Sawyer's timber yard) | 11.96 × 7.0 × 6.21 | one mesh | 1 / 1 / 1 | — | — | **Retire and replace** (section 6) |
| **Cargo van** (`GrindLineAssets.AcademyFleetVan`; traffic `Van`) | Light commercial | **Approved model.** Ambient traffic, and parked props (5) | 19.65 × 8.73 × 7.26 | wheelbase 12.12, **overhangs 3.48 front / 4.27 rear** (measured from the axles), wheel radius 1.35; wheels on joints, doors separate | 40 / 26 / 1 | **4 liveries:** the academy (2), Junction, Lakeside Event Rentals, The Copper Spoon | truck-sim `van` as built (turn 20.3), the academy's yard, Motor Row's bays | Set its `FrontOverhang` and `RearOverhang` attributes to 3.48 and 4.27 (they say 9.83, half the length; the traffic models have the same mistake). 8.73 is wide for a van (a real one is about 7, 8.3 with mirrors): check before building the courier van from it |
| **26-ft box truck** (`GrindLineAssets.AcademyFleetBoxTruck`; plain: `AcademyBoxTruck`) | Medium commercial | **Approved model (Class B).** Parked props (3: the academy 2, Junction 1) | 30.81 × 8.80 box (9.50 at the cab, with mirrors) × 10.65 | wheelbase 19.94, overhangs 2.87 front / 8.00 rear, wheels 2.94 and 3.12 across; turn 36.0 | 18 / 5 / 12 | the academy, Junction | truck-sim `box` as built, the academy's yard, Junction's docks, Motor Row's bays (at 35 long) | **The cargo floor (section 4).** Separate wheels, one collision box, a rear door part |
| Box truck prop, 18.5 long (`GrindLineAssets.BoxTruck`) | Medium commercial | Existing, parked props (Sawyer's dock 2, Lakeside's dock) | 18.49 × 8.87 × 11.5 | one mesh | 1 / 1 / 1 | Lakeside (attribute only) | — | **Retire and replace** (section 6) |
| **Day cab tractor** (`GrindLineAssets.AcademyDayCab`) | Heavy commercial | Approved model, as part of the rig | 16.29 × 10.45 (with mirrors) × 13.43, generated and scaled 1.1 | wheelbase 10.6 as built | 1 / 1 / 1 | — | in the rig | Short for a real day cab (about 19–20). Kept: the academy's yard and every check use it as built |
| **28-ft pup trailer** (`GrindLineAssets.AcademyPup`) | Heavy commercial | Approved model, as part of the rig | 28.05 × 8.80 × 13.50; **floor 4.5 above the ground** | kingpin 3 from the front, kingpin to axle 21.45 | 39 / 2 / 38 | — | the pup at the academy's dock 2: forklift 0.50 off the walls, mast 0.85 under the roof | Rear doors that open, an inside surface (the mesh is one-sided from inside) |
| **Day cab + 28-ft pup** (`GrindLineAssets.AcademyFleetRig`) | Heavy commercial | **Approved (Class A).** Parked props (3: the academy 2, Junction 1) | 39.55 long | turn 30.5 as built | 46 / 3 / 40 | the academy, Junction | truck-sim `pup` as built, the academy's yard, corners A/B/C/G, the Travel Center at 40.5 | One collision box per unit |
| Flatbed deck (`GrindLineAssets.AcademyFlatbedDeck`) | Heavy commercial | Existing, static training prop (cargo securement) | 33.06 × 9.6 × 9.6 on landing legs | no wheels | 86 / 0 / 65 | — | — | The start of the flatbed trailer: 48 long, wheels, and under the 80-part budget |
| **Forklift** (`GrindLineAssets.AcademyForklift`, built by `CPKit.forklift`) | Equipment | **Approved model.** Parked props (11 in 8 buildings) | 10.85 × 3.9 × 7.9 (mast lowered); overhead guard 7.1 | **wheelbase 4.35**, wheels 1.9 and 1.5 across; pivots beside the drive axle, swing 6.2–6.5 | 60 / 0 / 60 | per business (recoloured) | WAREHOUSE_STANDARD.md (aisles, racks, staging, the pup) | The mast must extend; one collision box; propane tank or battery (it parks at a charger) |
| **Pallet jack** (`GrindLineAssets.AcademyPalletJack`, `CPKit.palletJack`) | Equipment | Approved model. Parked props (9) | 6.12 × 2.40 × 4.76; forks 4.2 long | — | 12 / 0 / 12 | per business | the box truck at the academy's dock 1: 0.75 off its walls | — |
| Utility trailer (Sawyer's yard) | Equipment | Existing, parked prop | 15.7 × 7.4 × 5.8 | — | built from parts | Sawyer | — | Reuse as the light trailer behind pickups |

### 2.2 Still to build (proposed targets)

Targets are real proportions, rounded to the stud. The base model is the approved body each one
starts from, so the family keeps one look.

| Vehicle | Category | Priority | Target size | Wheelbase, turn | Base model | Gameplay use |
|---|---|---|---|---|---|---|
| Compact car | Passenger | **1** (Economy Motors), **2** (compact delivery car) | 14.5 × 5.9 × 4.8 | 8.9, 17 | the traffic sedan, shortened | affordable personal car; small deliveries |
| Sedan (dealer copy) | Passenger | **1** | 15.65 × 6.44 × 4.66 (as the traffic sedan) | 9.28, 18 | the traffic sedan | Economy Motors |
| Premium sedan | Passenger | **1** (Premier Automotive) | 16.5 × 6.3 × 4.8 | 9.9, 19 | the traffic sedan, lengthened, premium wheels, lights and trim | premium personal car |
| Premium SUV | Passenger | **1** | 16.8 × 6.7 × 5.9 | 9.8, 19 | the traffic SUV, premium details | premium personal car |
| Sports car | Passenger | 4 (or 1, if Premier Automotive should show one) | 14.8 × 6.3 × 4.1 | 8.8, 18 | a new body in the same detail level | later |
| Luxury and performance cars | Passenger | 4 | — | — | — | later |
| Standard pickup (dealer and work copy) | Light commercial | **1** and **2** | 20.15 × 7.64 × about 6.5 (if its height is corrected) | 12.27, 22 | the traffic pickup | Commercial Motors; Level 13 |
| Heavy-duty pickup | Light commercial | **1** | 21.5 × 8.0 (dual rear wheels) × 6.8 | 14.0, 24 | the traffic pickup: longer bed, dual rear wheels | Commercial Motors |
| Utility (service-body) truck | Light commercial | **1** | 21 × 8.0 × 7.5 | 13.5, 24 | the pickup's cab with a service body | Commercial Motors, Auto Service |
| Compact courier van | Light commercial | **1** and **2** | 17 × 7.0 × 7.0 | 11.0, 20 | the cargo van, shortened (and narrowed, if 8.73 proves too wide) | Commercial Motors; Junction; Level 13 |
| Refrigerated box truck | Medium commercial | **1** | 31.5 × 8.8 × as the corrected box truck | 19.94, 36 | the box truck with a fridge unit on the box's front | Commercial Motors; Keystone Foods |
| Liftgate box truck | Medium commercial | **1** (Commercial Motors may show it) and **3** | the box truck + a fold-under liftgate (about 1 longer) | 19.94, 36 | the box truck | deliveries where there is no dock (section 4) |
| Flatbed (rollback) tow truck | Medium commercial | **1** (Collision & Recovery, 2 trucks) | 30 × 8.5 × 9.5, deck 21 long | 19, 36 | the box truck's chassis and cab with a tilting deck | towing and recovery |
| Sleeper tractor | Heavy commercial | **1** | 26 × 8.5 (9.5 with mirrors) × 13.5 | 19.5, 41 | the day cab, with a sleeper and a longer frame | Commercial Motors; parked rigs at the Travel Center |
| 48-ft dry van trailer | Heavy commercial | 4 | 48 × 8.5 × 13.5, floor 4.3–4.6 | kingpin to axles 41 | the pup's box, lengthened, tandem axles | later routes |
| 53-ft dry van trailer | Heavy commercial | **1** (the Travel Center's parked rigs, with the sleeper tractor) | 53 × 8.5 × 13.5, floor 4.3–4.6 | 45.5 | the same | the Travel Center; later routes |
| Refrigerated trailer | Heavy commercial | 4 | 53 × 8.5 × 13.5 + a fridge unit | 45.5 | the 53-ft van | later |
| Flatbed trailer | Heavy commercial | 4 | 48 × 8.5, deck about 5 | 41 | the academy's flatbed deck | later |
| Agricultural tractor | Equipment | 4 | 12.5 × 6.5 × 9.0 (with its cab) | 7.5 | a new body | later farm work |
| Agricultural utility trailer | Equipment | 4 | 14 × 7 × 4 | — | the utility trailer | later |
| Harvesting and specialty equipment | Equipment | 4 | — | — | — | later |
| Future bicycle variations | Bicycle | 4 | about 5.5 long | — | the Cruiser's frame and rider fit | later (needs your approval: the bicycle is approved) |

## 3. Master vehicle development standards (proposed)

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
    - truck service-bay doors 14 wide and at least 14 high (the corrected box truck is about 12.9
      high, a sleeper tractor 13.5). Commercial Motors' truck shop has 14 × 16;
    - car service-bay doors at least 10 wide × 10 high (proposed: the premium SUV is 6.7 wide, 7.6
      with mirrors);
    - turning checked at every junction and driveway a vehicle uses.
    A pickup (20.15) is longer than a car space (18). Display spaces are at least 10 × 22 (agreed
    with Motor Row), and any pickup parking is sized for it.
12. **Future driving, deliveries and equipment.** Driving is planned as the `Seated` mount already
    described in `Config/Vehicles` (a server-run body moved by the driver's inputs). Not built.
    - Forklift work follows WAREHOUSE_STANDARD.md section 4 (tight steering, a precision mode,
      alignment help, phone lift controls, placement markers), also approved for exploration only.
    - Purchase, prices, fuel, upkeep and unlock levels are not set. Each needs your approval.

## 4. The box truck and the docks: recommended standard (for approval)

**What was measured:**
- **Every dock in Commerce Park is the same height.** All 25 dock doors in 8 buildings stand
  3.79–3.86 above where trucks stand. That's about 46 in; real docks are 48–52 in.
- **The pup's floor** is 4.5 above the ground: 0.6–0.7 above the docks, which a leveler bridges.
- **The box truck's box** is 2.2 below the docks.

| Option | Verdict |
|---|---|
| **Correct the box truck** | **Recommended.** Its box sits inside its own chassis. Raised about 2.2 onto a dark subframe (the sills and cross-members real box trucks have), its floor meets the docks within about 0.2, and its roof rises to about 12.9 (a real 26-ft box truck is 12.5–13). Its proportions get closer to the real truck: the box stands well above the cab, as it should. Every place a box truck stands today has room: the lowest thing above one is the fleet shed's rafter, 17.0 over the wheels |
| Different dock heights by vehicle | Not recommended. All 25 docks already share one height. A lower box-truck dock would need its own doors, a deeper truck well or a lower floor in every building, and real docks don't do it |
| Adjustable dock levelers | **Yes, as well**, but they can't fix this. A leveler bridges about ±1 (the pup's 0.6–0.7 included). 2.2 over a 6-long leveler would be a 37% slope, impossible for a pallet jack or a forklift. Recommended: levelers that tilt up and down when loading gameplay is built |
| Liftgate box trucks | **Yes, as a variant** of the corrected box truck, for deliveries where there is no dock: The Copper Spoon, Motor Row, Maplewood's shops. Not a dock fix |
| Ground-level loading areas | **Yes, already the rule** for vans, pickups and cargo bikes, whose floors are far below a dock: the van bays at WB Produce, Lakeside, Brightwater Linen, The Copper Spoon and the academy. Liftgate trucks use them too |

**The recommended standard:**
1. One dock height: 3.85 above the truck's wheels, as all 25 docks are built.
2. Every dock-loaded vehicle has its cargo floor within 1 of it: box trucks 3.8–4.1, trailers
   4.3–4.6.
3. Levelers that tilt ±1.
4. Ground-level van bays for vans, pickups, cargo bikes and liftgate trucks.

**What the box truck change would touch (only after your approval):**
- the `AcademyBoxTruck` / `AcademyFleetBoxTruck` models;
- the academy's two fleet copies;
- Junction's copy (its own session rebuilds it);
- the library;
- the planned refrigerated, liftgate and tow versions, which inherit the corrected base.

The checks are 2D, so the turning checks stay valid. The new height goes into Motor Row's service
bays (14 high or more).

## 5. Dock doors: future minimum (for approval)

**What passes through a dock door:**
- the forklift: 3.9 wide, mast 7.9 lowered;
- a loaded forklift: its load tops out at about 5.2 with the forks low;
- a pallet jack with a 3.4-wide pallet.

**What it opens onto:**
- a trailer: 8.8 wide outside, 8.4 inside, its roof inside about 9.4 above the dock floor (the
  pup);
- the corrected box truck: about 8.4 inside, about 8.5 high inside.

**Proposed minimum for new docks: 9 wide × 10 high, with a 7.2-wide leveler.**
- The 9 lets a forklift reach the trailer's whole inside width when the truck stops up to 0.3 off
  centre. Phone players won't back in perfectly.
- The 10 clears loads stacked to the trailer's roof (9.4).
- The Commerce Park standard, **9 × 10.8**, stays the preferred size: it adds room for the forklift
  lifting at the doorway.

**Existing doors:**
- the older 9 × 10 doors meet the minimum;
- Junction's and Lakeside's 8.4 × 10.6 doors work: 8.4 equals the trailers' inside width, so
  trucks must stop centred, which wheel guides do. **No door is resized.**

## 6. The out-of-scale props (recommendations; nothing changed)

| Prop | What's wrong | Recommendation |
|---|---|---|
| **Pickup, 12 long** (`PickupTruck`, Sawyer's timber yard) | A lifted pickup about 40% too short (a real full-size pickup is 19.5–20.5), with oversized wheels. It reads as a toy. One solid mesh, no separate wheels or doors | **Retire** it from the library. **Replace** it with the standard pickup (20.15 long) in Sawyer's colours, with your approval (Sawyer is an approved site). There's room: 15.8 clear one way and over 40 the other along its length. Its marked space is shorter than the pickup, so it is re-marked or the pickup stands in the yard lane |
| **Box truck, 18.5 long** (`BoxTruck`, Sawyer's dock 2 and Lakeside's dock) | A small cab-over box truck that is short for its width and height. A real one with a 12-ft box is about 20–21 × 8 × 10.5; this is 18.5 × 8.9 × 11.5. One solid mesh, so it can't be lengthened without stretching its cab | **Retire** it for new use. **Replace** both with the corrected 26-ft box truck in each company's livery when those sites are next revised, with your approval. Both truck wells have room: 32.4 of free length for a 30.8 truck. If those businesses should run smaller trucks, a 16-ft version of the box truck (about 24.5 long) can be added to the library. Until then they stay as they are |
| Parked sedan (`GrindLineAssets.Sedan`, not placed) | 95 parts (93 colliding), twice the phone budget | **Retire.** The traffic sedan serves parked cars |

## 7. Prioritized development checklist (for approval)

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

1. **The box truck's cargo floor** (section 4), once approved, before it goes on show.
2. **The Travel Center** (next):
   - until the new models exist: the approved day cab and 28-ft pup in one truck lane, and the
     approved pickup at a car pump;
   - new: **the sleeper tractor and the 53-ft dry van**, for parked rigs.
3. **Westbridge Commercial Motors** (after the Travel Center's review):
   - dealer copies: the standard pickup, the cargo van, the box truck, the day cab and pup;
   - new: **the heavy-duty pickup, the utility truck, the courier van and the refrigerated box
     truck** (the sleeper tractor comes from step 2);
   - its truck shop doors are 14 × 16 and its display spaces at least 10 × 22.
4. **Motor Row Collision & Recovery:** **the 2 flatbed tow trucks**, parked in the fenced yard.
5. **Auto Service and the Spa:** customer cars in the bays and the wash tunnel:
   - **the compact car**, the sedan, **the premium SUV**;
   - the approved Auto Service concept draws its 5 bay doors 7.2 wide, under 0.3 a side for the
     premium SUV. The Motor Row session will put wider doors (10 or more, item 11 of section 3) to
     you when Auto Service comes up.
6. **Economy Motors and Premier Automotive:** the compact car, the sedan, **the premium sedan** and
   the premium SUV (and a sports car, if Premier should show one).

**Priority 2: Levels 11–13:**
7. The commercial cargo bicycle: the Junction cargo bike with the Cruiser's rider fit and cargo
   slots (a playable entry needs your approval).
8. The compact delivery car, the pickup, the courier van and the cargo van as Level 11–13 vehicles:
   their cargo units in `Config/Cargo` and their cargo spaces on the model. Proposed for your
   approval, nothing set.

**Priority 3: commercial equipment:**
9. Finalize the forklift and pallet jack standards (WAREHOUSE_STANDARD.md):
   - the extending mast;
   - one collision box;
   - battery or propane;
   - the three academy decisions (WAREHOUSE_STANDARD.md section 3) and the warehouse audit's
     concerns, as you decide them.
10. Dock compatibility: tilting levelers (with loading gameplay), the liftgate box truck variant,
   and the van bays as the ground-level standard.
11. Reusable equipment assets in the library, each with its measurements.

**Priority 4: later:**
12. Full-size highway tractors, the 48-ft dry van, the refrigerated and flatbed trailers (the 53-ft
    van comes in Priority 1).
13. Freight terminal equipment and specialty vehicles; sports, luxury and performance cars.
14. The agricultural tractor and utility trailer, then harvesting equipment.

**Housekeeping (small, with your approval):**
- correct the overhang attributes on the van and the traffic bodies;
- store the library's `Bicycle` at full size;
- retire the three props in section 6.

## 8. Vehicle storage (proposed, for later)

With 36 players a server can't spawn every owned vehicle:
- vehicles stay **in storage** (saved records);
- only the one a player takes out appears in the world;
- when the player leaves, or after a while unused, it goes back to storage;
- fleets work the same way: an inactive fleet is a list, not parked trucks.

The commercial fleet yard (MOTOR_ROW_PLAN.md) shows a few parked trucks as scenery and a list of
what each player keeps there. The design and limits need your approval.

## 9. How it was measured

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
- **Pictures:** saved in `captures/vehicle-library/` (not committed).
