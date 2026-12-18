# The master vehicle library (Transportation & Logistics)

**State: FOR YOUR APPROVAL (2026-12-17).** This is the audit you asked for and the proposed
standards. Nothing in the game was changed. No vehicle was made driveable, and no price, fuel use,
purchase or unlock rule was added. The approved bicycle and its mechanics are untouched.

**Who keeps it:** the Transportation & Logistics department. Every vehicle in the game comes from
this library, as an approved base model with a livery (company colours and lettering). Other
sessions ask for a livery on an approved model; they don't make their own vehicles.

**Related:**
- [ASSET_LIBRARY.md](ASSET_LIBRARY.md): where each saved model lives and how it was made.
- [TRAFFIC.md](TRAFFIC.md): the ambient traffic in Maplewood.
- [TRANSPORT_ACADEMY_PLAN.md](TRANSPORT_ACADEMY_PLAN.md): the academy, its fleet and the three
  qualifications.
- [MOTOR_ROW_PLAN.md](MOTOR_ROW_PLAN.md): the buildings designed around these vehicles.

## 1. What exists today (audit of Grind Line Test version 51, 2026-12-17, read only)

All sizes are in studs (1 stud is about 1 ft): length × width × height.

| Vehicle | Where it is | Size | Made from | Livery today | Verdict |
|---|---|---|---|---|---|
| **Cruiser Bicycle** (the player's) | Garage and Shopping; `Config/Vehicles` `CruiserBicycle` | about 5.5 × 2.1 × 3.4 | a Studio-generated mesh; rider fit, pedalling animations, sounds, front and rear cargo slots | none | **Reuse as is.** The approved standard bicycle. Its mechanics are not touched |
| Display bicycles (`Bicycle`, `BikeSport`) | bike racks at 6 Commerce Park businesses | 5.5 and 5.2 long | generated meshes, parked | none | **Reuse** (scenery) |
| **Junction cargo bike** (2) | Junction Freight's fleet; `GrindLineAssets.JunctionCargoBike` | 7.5 × 2.6 × 5.8 | built from parts (16), parked | Junction | **Improve:** the base for the commercial cargo bicycle. Needs the rider fit and cargo slots of the Cruiser before anyone rides it |
| **Ambient traffic** sedan, SUV, pickup, van | Maplewood's streets; `ReplicatedStorage.Vehicles` | 15.6, 15.9, 20.1 and 19.9 long | Roblox's own vehicle packs at 0.75 scale, 35–55 parts, wheels on joints (they spin and steer), 7 paint colours | none | **Reuse:** the bodies for the compact and sedan, the SUV, the standard pickup and the cargo van. Already light enough for phones |
| Vehicle pack originals | `ServerStorage.VehicleDrafts` | several variants each | Roblox's packs with seats and physics joints | none | **Keep:** the starting point when a car becomes driveable (it already has seats and joints) |
| **The game's van** (6 copies) | academy (2), Junction, Lakeside, The Copper Spoon; `AcademyFleetVan` | 19.65 × 8.73 × 7.26, wheelbase 12.12 | the traffic van at full size, 26 meshes | Academy, Junction, Lakeside Event Rentals, The Copper Spoon | **Standardize:** the approved cargo van base, already proving one model with many liveries. Its `FrontOverhang` and `RearOverhang` attributes say 9.83, which is half the length; they should be measured from the axles (about 3.5 and 4.0) |
| **26-ft box truck** (3) | academy (2), Junction; `AcademyFleetBoxTruck` | 30.8 × 9.5 × 10.7 | a generated box truck cut into parts, its box lengthened to 26 | Academy, Junction | **Standardize:** the approved box truck. The refrigerated box truck is the same truck with a fridge unit on the box |
| Box truck prop, 18.5 long (2) | Sawyer's and Lakeside's docks; `GrindLineAssets.BoxTruck` | 18.5 × 8.9 × 11.5 | one generated mesh | Lakeside (attribute only) | **Replace later:** too short for a real box truck (a 16-ft box truck is about 24 long). Swap for the 26-ft standard, or a 16-ft version of it, when those sites are next revised (needs your approval: they are approved sites) |
| Pickup prop, 12 long | Sawyer's yard; `GrindLineAssets.PickupTruck` | 12.0 × 7.0 × 6.2 | one generated mesh | none | **Replace later:** much too small (a real pickup is about 19.5 long). Swap for the traffic pickup at full size in Sawyer's colours, with your approval |
| Parked sedan | `GrindLineAssets.Sedan` | 14.0 × 6.2 × 4.2 | 93 meshes, paintable | none | **Standardize on the traffic sedan** for new parked cars (40 meshes instead of 93) |
| **Day cab + 28-ft pup** (3) | academy (2), Junction; `AcademyFleetRig` | 39.5 long (cab 16.3, pup 28) | generated day cab scaled 1.1; the pup built from the box truck's cargo box | Academy, Junction | **Standardize:** the approved Class A vehicle. The day cab is short for a real one (about 19–20); keep it, since the academy's yard and every check use it as built |
| Flatbed deck | academy (cargo securement trainer); `AcademyFlatbedDeck` | 33.1 × 9.6 | built from parts, on landing legs | none | **Improve:** the start of the flatbed trailer (needs wheels and the standard 48-ft length) |
| Forklift (8 places) | Commerce Park warehouses, academy; `AcademyForklift` (CPKit) | 10.85 × 3.9, mast 7.9 | built from parts (60); body, mast and carriage separate | none | **Standardize:** the approved sit-down forklift |
| Pallet jack (9 places) | Commerce Park, academy; `AcademyPalletJack` | 6.1 × 2.4 | built from parts (12) | none | **Standardize** |
| Utility trailer | Sawyer's yard | 15.7 × 7.4 | built from parts | none | **Reuse** (light trailer for pickups) |

Linen carts, event carts and roll cages are equipment, kept in the asset library, not here.

**What the audit shows:**
- The academy session already started this library: its saved vehicles carry `LibraryKind`,
  `Vehicle`, `Length`, `Class`, `Livery` and `Operational = false`.
- One van and one box truck already serve four companies each. That is the model for the whole
  library.
- **Two props are out of scale** (the 18.5 box truck and the 12-long pickup). They should be
  replaced when their sites are next revised, with your approval.
- **Nothing is driveable** except the bicycle. Every truck, van and forklift is a parked prop.

## 2. Still to build, for Motor Row and Levels 11–13

| Vehicle | Size (target) | Needed by | Built from |
|---|---|---|---|
| Heavy-duty pickup | 21.5 × 8.2 | Commercial Motors | the traffic pickup, longer bed and dual rear wheels |
| Utility (service-body) truck | 21 × 8.2 | Commercial Motors, Auto Service | the traffic pickup's cab with a service body |
| Courier van (compact cargo van) | 17 × 7 | Commercial Motors, Junction | the game's van, shortened |
| Refrigerated box truck | 31.5 × 9.5 | Commercial Motors, Keystone Foods | the 26-ft box truck with a fridge unit |
| Sleeper tractor | 26 × 9.5 with mirrors | Commercial Motors, Travel Center (parked rigs) | the day cab lengthened with a sleeper |
| 53-ft dry van trailer | 53 × 8.5 | Travel Center (parked rigs), later routes | the pup's box, lengthened, tandem axles |
| Rollback tow truck (2) | 30 × 8.5 | Collision & Recovery | the box truck's chassis with a tilting deck |
| Compact car | 14.5 × 6.0 | Economy Motors | the traffic sedan, shortened |
| Premium sedan and SUV | 16.5 × 6.5 and 16.5 × 7.4 | Premier Automotive | the traffic sedan and SUV with premium details |

Later (not now): luxury and performance cars, 48-ft and refrigerated trailers, flatbed trailers,
agricultural vehicles and specialty equipment.

## 3. Proposed standards

**Size.** Real dimensions at 1 stud to 1 ft. Each vehicle records:
- `Length`, `Width` (body, without mirrors), `Height`;
- `Wheelbase`, `FrontOverhang` and `RearOverhang` (measured from the axles), `WheelRadius`;
- `TurnRadius` (the front axle's centreline radius at full lock);
- `Class` (none, B or A), `LibraryKind`, `Livery`, `Operational`.

Attribute names stay under 50 characters.

| Kind | Length × width | Wheelbase | Turn radius | In the turning simulator |
|---|---|---|---|---|
| Bicycle | 5.5 × 2.1 | 3.6 | — | — |
| Cargo bicycle | 7.5 × 2.6 | 5.2 | — | — |
| Compact car / sedan | 14.5–15.6 × 6.0–6.4 | 9.0–9.5 | 18 | — |
| SUV | 15.9 × 7.4 | 9.6 | 19 | — |
| Pickup | 20.1 × 7.9 | 12.0 | 22 | `van` covers it |
| Heavy-duty pickup, utility truck | 21–21.5 × 8.2 | 14 | 24 | `van` (as a check) |
| Courier van | 17 × 7 | 11 | 20 | `van` covers it |
| Cargo van | 19.65 × 8.73 | 12.12 | 21 | `van` |
| Box truck (26-ft), refrigerated | 30.8–31.5 × 9.5 | 19.9 | 36 | `box` (checks use 35 long, the AASHTO SU-30, to be safe) |
| Rollback tow truck | 30 × 8.5 | 19 | 36 | `box` |
| Day cab (no trailer) | 16.3–18 × 9.5 | 10.6–12.5 | 30–36 | `daycab` (motor-row-commercial.luau) |
| Sleeper tractor (no trailer) | 26 × 9.5 | 19.5 | 41 | `sleeper` (motor-row-commercial.luau) |
| Day cab + 28-ft pup | 39.5 | 10.6 + 21.45 | 31 | `pup` |
| Tractor + 48-ft trailer | 70 | 19.5 + 41 | 41 | `wb62` |
| Tractor + 53-ft trailer | 74 | 19.5 + 45.5 | 41 | `wb67` |
| Forklift | 10.85 × 3.9 | 4.5 | 8 | `forklift-sim.luau` |
| Pallet jack | 6.1 × 2.4 | — | — | — |

**Every new kind gets a turning check before any building is designed around it** (as Motor Row
was: `tools/westbridge-plan/truck-sim.luau` and the Motor Row checks).

**Look and quality.** The premium stylized-realistic look of the approved props: real proportions,
real wheel positions and wheel sizes, glass, lights, mirrors and bumpers.

**Collision.** One simple box per body for collisions. The detailed meshes don't collide, touch or
take queries.

**Wheels.** Separate wheel parts on joints, like the traffic bodies, so they can spin and the front
ones can steer.

**Seat and driver.** A marked seat point and posture for each kind (the driver's seat, and the
rider's saddle for bicycles), used when it becomes driveable.

**Doors and cargo.** Rear doors, side doors and roll-up doors as separate parts that can open later.
Each vehicle records its cargo floor height (a box truck's is about 4, dock height). Cargo capacity
uses the existing `Config/Cargo` system (`BUILT_IN` units by vehicle id), so deliveries work for any
vehicle.

**Phones.** Part budgets:
- cars and vans: 50 parts (40 meshes) or fewer, like traffic;
- trucks: 60 or fewer;
- tractor-trailers: 80 or fewer;
- one livery card per side; no shadows from vehicle lights.

**Branding and colour.** One base model per kind. A livery is lettering cards and parts tagged
`Paint`. The van already shows this works: one model, four companies.

**Fits the world.**
- Car spaces are 9 × 18; travel lanes are 11 or more.
- Truck parking lanes are 14 × 84.
- Dock doors are 10–12 wide at 4 high; service-bay doors are 14 wide.
- Turning radii are checked at every junction and driveway a vehicle uses.

**Later: driving and deliveries.** Driving is planned as the `Seated` mount already described in
`Config/Vehicles` (a server-run body with the driver's inputs). It is not built. Purchase, prices,
fuel, upkeep and unlocks are not set. Each needs your approval.

## 4. Priorities

1. **Levels 11–13** (Westbridge's first commercial work):
   - Level 11 uses the bicycle, walking and Maplewood's equipment.
   - The cargo van exists (and is the Level 13 cargo-van opportunity).
   - The standard pickup should replace the 12-long prop before pickups appear in work.
2. **Motor Row construction:** the vehicles on show and on the lots (section 2): Commercial Motors'
   10 on show (one of each: 5 exist, 5 still to build; its display spaces and 3 service bays are
   sized from this library and checked with a 35-long box truck, longer than the library's 30.8,
   to leave a margin), Collision & Recovery's 2 tow trucks, parked rigs at the Travel Center,
   and cars at Economy Motors, Premier Automotive, Auto Service and the Spa.
3. **Later:** the trailers, flatbeds and long-distance rigs come with the transportation careers.

## 5. Vehicle storage (Proposed, for later)

With 36 players a server can't spawn every owned vehicle. Vehicles stay **in storage** (saved
records) and only the one a player takes out appears in the world. When the player leaves, or after
a while unused, it goes back to storage. Fleets work the same way: an inactive fleet is a list, not
parked trucks. The commercial fleet yard (MOTOR_ROW_PLAN.md) shows a few parked trucks as scenery and
a list of what each player keeps there. Design and limits need your approval.
