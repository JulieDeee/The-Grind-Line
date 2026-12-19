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

### In a playtest (`VehiclePerf.luau`, 2026-12-18, Studio after version 80)

**How it was measured.**
- Each vehicle was placed in empty sky, with the camera looking up at it. Every reading is the
  difference from the same view empty.
- **Draw calls:** for one copy and for a row of 20 copies. Twenty copies cost far fewer draw calls
  each than one, because Roblox draws identical pieces together. The parked cars show that saving.
- **Frame times:** Roblox's own frame statistics, averaged over 64 frames:
  - the frame;
  - the render thread's CPU time;
  - the render thread's GPU time.
- **Why not the MicroProfiler:** it was tried first. On this laptop it records no GPU times, and it
  holds only about 14 frames per read.
- **Shadows** don't show for a vehicle in the sky, so they're measured in the Motor Row views.

**Each vehicle:**

| Vehicle | Triangles | Draw calls, one copy | Draw calls each, 20 copies | Physics memory each | Graphics (parts) memory each |
|---|---|---|---|---|---|
| Traffic Sedan | 13,746 | **39** | 7.35 | 131 KB | 48 KB |
| Traffic SUV | 13,205 | **47** | 8.00 | 152 KB | 57 KB |
| Traffic Pickup | 15,730 | **40** | 5.85 | 62 KB | 44 KB |
| Traffic Van | 8,390 | **26** | 2.95 | 47 KB | 31 KB |
| AcademyFleetVan | 8,502 | **28** | 4.35 | 98 KB | 34 KB |
| WorkPickup | 10,013 | 8 | 0.45 | 47 KB | 21 KB |
| HeavyDutyPickup | 12,200 | 10 | 0.50 | (noise) | 33 KB |
| UtilityTruck | 11,116 | 11 | 0.55 | 123 KB | 62 KB |
| CourierVan | 7,612 | 6 | 0.25 | (noise) | 13 KB |
| BoxTruck | 10,200 | 10 | 0.45 | 31 KB | 21 KB |
| RefrigeratedBoxTruck | 10,267 | 10 | 0.55 | 18 KB | 21 KB |
| FlatbedTowTruck | 8,106 | 14 | 0.70 | 90 KB | 58 KB |
| SleeperTractor | 11,482 | 6 | 0.25 | (noise) | 15 KB |
| SleeperRig53 (tractor and 53-ft trailer) | 17,589 | 13 | 0.65 | 36 KB | 55 KB |

- **The traffic cars are the costly ones.** They're built from 26 to 47 pieces, so a sedan or SUV
  is 39 to 47 draw calls on its own, and still 7 to 8 each when 20 stand together. The library's
  own vehicles are 6 to 14, and under 1 each in a row. That's why the parked sedan and SUV matter
  most: 31 of Motor Row's 48 vehicles are sedans and SUVs.
- **Frame time for one vehicle is below what this laptop can measure.** Twenty copies added 0.1 to
  0.6 ms a frame between them. But the empty view alone wandered from 20 to 41 ms during the run,
  so those figures are noise; one reading was even below zero. The Motor Row views below are the
  frame-time comparison.
- **Memory:** the mesh and texture memory a copy adds is zero once one copy has loaded them (they
  are shared). The columns above are what each copy adds; "noise" marks readings that came out
  below zero.

**Motor Row's views** (the views are PerfViews.luau's; shadows given apart):

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls | Frame | Render CPU | Render GPU |
|---|---|---|---|---|---|---|---|
| Town line from Maplewood | 6,470,269 | **799** | 20,672,048 | 773 | 98.1 ms | 95.6 ms | 87.4 ms |
| Travel Center store front | 215,276 | 169 | 0 | 0 | 45.4 ms | 43.6 ms | 31.0 ms |
| Travel Center store | 530,990 | 258 | 10,888,474 | 740 | 51.5 ms | 49.6 ms | 35.0 ms |
| Commercial Motors from the Loop | 178,893 | 143 | 4,628,460 | 621 | 37.5 ms | 35.8 ms | 22.3 ms |
| Commercial Motors truck shop | 28,930 | 29 | 0 | 0 | 29.8 ms | 28.4 ms | 16.3 ms |
| Collision & Recovery from Commerce Way | 1,048,130 | 403 | 18,691,187 | 882 | 69.6 ms | 67.7 ms | 57.3 ms |
| Collision & Recovery repair bays | 58,695 | 169 | 17,188,817 | 1,114 | 54.7 ms | 52.9 ms | 38.9 ms |
| Collision & Recovery yard | 838,308 | 317 | 15,165,492 | 1,218 | 57.4 ms | 55.5 ms | 44.3 ms |
| Auto Service from Commerce Way | 4,912,422 | 414 | 19,396,880 | 838 | 95.1 ms | 93.2 ms | 85.5 ms |
| Auto Service repair bays | 107,831 | 209 | 12,247,598 | 750 | 49.5 ms | 47.9 ms | 33.7 ms |
| Auto Service yard | 4,933,236 | 501 | 14,180,062 | 909 | 93.8 ms | 91.8 ms | 81.9 ms |
| Auto Spa from the Loop | 706,228 | 165 | 7,362,390 | 1,077 | 48.6 ms | 46.8 ms | 35.8 ms |
| Auto Spa wash tunnel | 96,737 | 89 | 13,142,769 | 1,174 | 71.1 ms | 68.7 ms | 60.1 ms |
| Auto Spa detailing bays | 270,572 | 204 | 7,324,318 | 807 | 42.6 ms | 41.0 ms | 29.5 ms |
| Economy Motors from Gateway | 3,147,938 | **685** | 17,006,612 | 794 | 84.1 ms | 82.2 ms | 72.8 ms |
| Economy Motors sales floor | 527,962 | 304 | 16,310,699 | 1,263 | 66.8 ms | 63.8 ms | 56.3 ms |
| Economy Motors prep bay | 20,869 | 135 | 11,992,734 | 867 | 44.6 ms | 42.7 ms | 32.2 ms |

- **Frame times:** every view is held back by the graphics chip (the render GPU time is close to
  the frame time).
- **Shadows:** the shadow pass draws far more triangles than the scene itself, 5 to 290 times as
  many. Whatever merging saves in the shadow pass will show here. Tree-line shadows stay on (your
  rule).
- **Two views have no shadow pass:** the Travel Center store front and the truck shop show none.
  They will be read the same way afterwards.

**Memory, all of the client** (taken on the town line, after the views; Studio's totals include
the editor):
- **Total:** 1,612 MB.
- **Graphics:** 300 MB:
  - textures 210;
  - parts 49;
  - meshes 42.
- **Instances:** 175 MB. **Physics:** 356 MB.
- **Instances on the client:** 93,186.

Roblox doesn't give scripts the graphics card's own memory, so "graphics" here is the client's
graphics categories.
