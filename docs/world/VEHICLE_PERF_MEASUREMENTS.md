# Vehicle library: before-and-after measurements

You asked for these on 2026-12-18 (docs/world/VEHICLE_LIBRARY.md section 14, "Before-and-after
measurements"). They measure each library vehicle and all of Motor Row, before and after the
masks, the merging and the parked sedan and SUV.
- **How:** with `tools/vehicle-perf/`:
  - `counts.luau` counts in Edit;
  - `VehiclePerf.luau` measures in a playtest.
- **Same method both times:** both sets use the same scripts, on the same computer, in the same
  views.
- **A caution:** Studio on this laptop runs at about 7 to 10 frames a second, held back by the
  graphics chip. So the frame times compare before with after; they aren't phone frame rates.
  Your phone test is the real check.

## Before (2026-12-18, before any vehicle changed)

Grind Line Test in Studio after the version 79 save, before Fashion's version 80 changes (which
touch no vehicle).

### Counts (Edit, `counts.luau`)

Each library vehicle as stored (`ServerStorage.GrindLineAssets`; the traffic cars in
`ReplicatedStorage.Vehicles`):
- **textured:** MeshParts with a texture, plus SurfaceAppearances;
- **Paint parts:** the parts that take a vehicle's colour.

| Vehicle | Instances | Parts | MeshParts | Unions | Textured | Lights | Paint parts |
|---|---|---|---|---|---|---|---|
| Traffic Pickup | 108 | 50 | 41 | 0 | 4 | 0 | 10 |
| Traffic SUV | 118 | 55 | 46 | 0 | 4 | 0 | 9 |
| Traffic Sedan | 106 | 49 | 40 | 0 | 4 | 0 | 7 |
| Traffic Van | 76 | 35 | 26 | 0 | 4 | 0 | 4 |
| AcademyFleetVan | 87 | 40 | 26 | 0 | 4 | 0 | 4 |
| BoxTruck | 19 | 17 | 6 | 0 | 6 | 0 | 1 |
| CourierVan | 25 | 11 | 8 | 0 | 4 | 0 | 1 |
| FlatbedTowTruck | 74 | 64 | 5 | 0 | 5 | 0 | 7 |
| HeavyDutyPickup | 49 | 28 | 12 | 2 | 6 | 0 | 4 |
| RefrigeratedBoxTruck | 33 | 30 | 6 | 0 | 6 | 0 | 1 |
| SleeperRig53 | 66 | 60 | 12 | 0 | 12 | 0 | 1 |
| SleeperTractor | 13 | 10 | 7 | 0 | 7 | 0 | 1 |
| UtilityTruck | 96 | 75 | 12 | 0 | 6 | 0 | 16 |
| WorkPickup | 35 | 20 | 8 | 0 | 4 | 0 | 2 |

Motor Row, site by site (`Workspace.Westbridge.MotorRow`). The vehicles are each site's library
vehicles. Each rig counts as two, its tractor and its trailer:

| Site | Instances | Parts | MeshParts | Vehicles | Their instances | Their parts | Which |
|---|---|---|---|---|---|---|---|
| Travel Center | 2,702 | 1,707 | 309 | 7 | 318 | 235 | 3 sleeper rigs (tractor + trailer), 1 traffic pickup |
| Commercial Motors | 1,831 | 1,161 | 293 | 7 | 277 | 191 | BoxTruck, CourierVan, HeavyDutyPickup, RefrigeratedBoxTruck, SleeperTractor, UtilityTruck, WorkPickup |
| Streets | 361 | 325 | 0 | 0 | 0 | 0 | |
| Commerce Crossing | 245 | 237 | 0 | 0 | 0 | 0 | |
| Collision & Recovery | 2,514 | 1,584 | 451 | 8 | 822 | 440 | 2 FlatbedTowTruck, 2 SUV, 4 Sedan |
| Auto Service | 2,130 | 1,373 | 314 | 6 | 600 | 282 | 2 SUV, 3 Sedan, 1 WorkPickup |
| Auto Spa | 2,236 | 1,355 | 443 | 5 | 564 | 262 | 2 SUV, 3 Sedan |
| Economy Motors | 2,871 | 1,560 | 766 | 15 | 1,704 | 792 | 7 SUV, 8 Sedan |
| **All of Motor Row** | **14,890** | **9,302** | **2,576** | **48** | **4,285** | **2,202** | |

So the vehicles are 29% of Motor Row's instances and 24% of its parts. The sedans and SUVs alone
(31 of them) are about 3,500 instances.

### In a playtest (`VehiclePerf.luau`)

*Waiting for a free Studio slot (coordinated with the Motor Row session).*
