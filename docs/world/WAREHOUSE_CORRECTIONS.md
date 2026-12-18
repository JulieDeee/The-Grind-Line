# Warehouse corrections: the consolidated checklist

**Started 2026-12-17.** One list for every correction to the warehouses built before the
warehouse standard ([WAREHOUSE_STANDARD.md](WAREHOUSE_STANDARD.md)): Westbridge Produce, Keystone
Foods, Star Laundry, Sawyer Lumber, Lakeside Event Rentals and Brightwater Linen, with Junction
Freight & Parcel and the academy for completeness. The findings are the standard's audit (section 5).

**What you approved (2026-12-17):**
- **Minor functional corrections go ahead without a separate approval for each:**
  - clear obstructed dock plates;
  - relocate wrongly parked equipment;
  - move staged pallets, carts and equipment out of the loading lanes;
  - add pedestrian markings;
  - set designated equipment parking and staging positions.
- **Larger changes are proposed first:** rack layouts, aisle widths, building dimensions, roof
  structures and refrigeration. (Moving lights over the racks changes the approved shop lighting,
  so it is proposed first too.)
- The corrections are coordinated with the Transportation & Logistics session and must not hold
  up Motor Row.

**What you approved (2026-12-18):** every larger change, as recommended, with these conditions:
- Keystone Foods: the approved exterior is kept when the cold store's walls and ceiling go up, and
  the moved refrigeration units and lights keep enough clearance.
- Star Laundry: forklifts stay where they are practical; pallet jacks work the outgoing docks.
- Sawyer Lumber: all the existing stock is kept when the racks are consolidated.
- Brightwater Linen: dock 1 stays the cart dock.
- Produce's and Brightwater's forklift bays stay as they are.
- Two separate pallets a bay in every rebuild.
- No other cosmetic changes or redesigns unless a real functional problem turns up. The
  warehouses are looked at again in gameplay testing, once the job mechanics exist.

**Closed 2026-12-18:** all done and checked (the last two sections below). Saved in Grind Line Test
version 58, the Motor Row session's coordinated save (tag `checkpoint-12-4-commercial-motors`), with
every builder the same in Studio as on disk. The minor corrections and the vehicle swaps went in
with version 56. Star Laundry's forklift, kept as the approval asked and parked in a new bay after
that save, waits for the next one.

**How each correction is made** (as Lakeside's crate rack was):
- The smallest change that fixes it; nothing else in the building moves. No trees, landscaping,
  furniture, decoration or lighting change.
- Only the section concerned is rebuilt, and it is compared part for part with the copy before.
  Only the intended parts may differ.
- The clearance is measured again against the standard. Pictures are taken.
- The builder's line in `tools/westbridge-build/README.md` is updated, and the change goes into the
  next coordinated save (`next-coordinated-save.md` in the sessions' shared notes, with the
  builder's checksum).
- The row below gets its result.

**Who does them:** the minor corrections, and the approved vehicle swaps in the same buildings, by
the Transportation & Logistics session (asked 2026-12-17). While it works on a building, no other
session edits that building's builder. The Motor Row session keeps this list.

**Status key:** To do · Done (version) · Proposal (waiting for your decision) · Decided · Note only

## Minor corrections (approved)

| # | Building (builder) | Correction | Status |
|---|---|---|---|
| P1 | Westbridge Produce (`Produce.luau`) | Marked walkways: green, step-free, 0.6 from forklift lanes and staging lines, zebra stripes where they cross a forklift route | **Done** in Grind Line Test (Interior rebuilt): walkways from the west staff door along the front block's wall to the sorting line and from the north staff door along the north wall, 0.6 or more off the lanes, with zebra bars where forklifts cross. The front walk runs along the end of the south rack aisle (tied to P4). Saved in version 56 |
| P2 | Westbridge Produce | Door 4's lane is only 5.0 deep before the sorting area. Move the sorting area's loose equipment (tables, carts, pallets) back to give the lane 13. If fixed fit-out is in the way, it becomes a proposal | **Done** (Interior rebuilt): the floor scale was all that stood in door 4's lane; it now stands beside the sorting table and the lane is clear for its full 13. Saved in version 56 |
| P3 | Westbridge Produce | Mark the staging positions in front of each door (two pallets, off the leveler) and the forklift bay (it already parks 0.95 clear of the lanes) | **Done** (Interior rebuilt): two marked places in each lane, 1.0 off the levelers, the loads in them; the pallet jack in a marked spot between docks 1 and 2, 0.65 from both lanes' lines (it stood in the cross aisle). **Finding:** the forklift bay between docks 2 and 3 is only 4.0 between the lane lines, and the parked forklift overlaps both by 0.1 (the 0.95 was measured to the levelers). **Accepted as it is (2026-12-17):** it doesn't get in the way of play (0.95 from the levelers, 1.05 from the doors). Saved in version 56 |
| K1 | Keystone Foods (`Keystone.luau`) | The parked forklift's rear corner is 0.65 inside door 1's lane: park it in a marked bay clear of every lane and aisle | **Done** (Interior rebuilt): a marked bay between dock 4's lane and the fleet bay, the forklift 1.15 inside its lines and 0.85 from the wall, both doors clear, its sign on the east wall; the old bay's floor is clear. Saved in version 56 |
| K2 | Keystone Foods | Marked walkways | **Done** (Interior rebuilt): green walkways from the north staff door down the passage by the cold store and the office block to the south walkway (zebra bars across the three aisles' ends and the way into the cold store), a branch to the office's warehouse door, and a crossing of the cross aisle to the fleet bay. Saved in version 56 |
| K3 | Keystone Foods | Marked staging positions in front of each door | **Done** (Interior rebuilt): two marked places in each lane, 1.0 off the levelers; the loads of docks 2 and 3 in them. Saved in version 56 |
| S1 | Star Laundry (`Laundry.luau`) | A pallet and a linen cart stand on the levelers of doors 2 and 3: move them into marked staging positions off the levelers | **Done** (Interior rebuilt): the pallet and the cart at docks 2 and 3 in marked places, 0.6 and 0.9 off the levelers and inside the lane lines; both doors clear. Saved in version 56 |
| S2 | Star Laundry | Marked walkways, and marked cart staging for each door | **Done** where it fits (Interior rebuilt): marked places in all three lanes; green walkways from the office door through folding and between the dryers and the ironer, and on the soiled side between the sorting tables and the washers; the forklift 0.1 east, 0.5 inside its bay's line. **Finding:** the two staff doors by the docks (the hand-wash door in the barrier and the south staff door) open beside the dock lanes, and the only way to them is the forklift's 4-wide way east of the lanes, so no walkway can reach them 0.6 off the lanes: a layout change, proposed with S3. Saved in version 56 |
| W1 | Sawyer Lumber (`Sawyer.luau`) | The forklift is parked 3.05 from rack 1's face, inside its working aisle: give it a marked bay clear of the aisle, the lanes and the walkway | **Done** (Warehouse rebuilt): a marked bay between the two dock doors, the forklift 0.55 inside both lanes' lines and 0.6 from the wall, its sign on the east wall; rack 1's aisle holds only its stock. Saved in version 56 |
| W2 | Sawyer Lumber | A staged pallet stands on door 1's leveler, and the pallet jack with a cement pallet on door 2's: move them into marked staging positions off the levelers | **Done** (Warehouse rebuilt): two marked places in each lane, the staged pallet and the cement 0.4 off the levelers; the pallet jack in its own marked spot south of dock 1's lane. Saved in version 56 |
| W3 | Sawyer Lumber | Walkways where the one existing walkway doesn't reach; marked staging positions | **Done** (Warehouse rebuilt): the walkway from the staff door kept 0.6 off the lanes, with zebra bars where forklifts cross; new walkways along the pickup cage and the parcel shelf; the staging marked (W2). Saved in version 56 |
| L1 | Lakeside Event Rentals (`EventRental.luau`) | Staged gear stands right against the levelers (0.0–0.5): set it back to start at least 0.4 in from the leveler, in marked staging positions | **Done** (Warehouse rebuilt): a kit line in each lane; every piece 0.45 or more off the leveler, inside its lane's paint and 0.1 or more apart (three pieces had stood 1.0–1.6 outside their lanes). Saved in version 56 |
| L2 | Lakeside Event Rentals | Marked walkways | **Done** (Warehouse rebuilt): green walkways from the showroom door to the docks, from the staff door to the wash bay with a branch to the rear door, and a crossing of the main aisle, with zebra bars where forklifts cross; the walk past the returns washer keeps 4.4 to it. Saved in version 56 |
| L0 | Lakeside Event Rentals | The crate rack stood 2.2 into door 3's lane | Done (version 53) |
| B1 | Brightwater Linen (`Linen.luau`) | Marked walkways, and marked cart staging for each door | **Done** (Interior rebuilt): marked cart staging at each door, the carts 0.9 or more off the levelers and inside the lines; green walkways along the front block between the staff doors, to the back door, and along the packing area to the fleet bay, with zebra bars across the cross aisle's south end; the parked forklift moved 0.25 out of the soiled room's wall. **Finding:** the forklift stands only 0.2 inside its bay line (0.5 asked); **Accepted as it is (2026-12-17):** it stays inside its own bay and doesn't get in the way of play. Saved in version 56 |

## Approved vehicle swaps (the vehicle library, approved 2026-12-17)

| # | Where | Change | Status |
|---|---|---|---|
| V1 | Sawyer Lumber, dock 2 | The 18.5-long box truck prop replaced with the corrected 26-ft box truck (its box made taller from the floor up: the floor was already at the docks, and the "2.2 below" was a measuring mistake, VEHICLE_LIBRARY.md section 1.1) | **Done** in Grind Line Test (Sawyer Docks rebuilt): floor 0.31 below the dock. Saved in version 56 |
| V2 | Sawyer Lumber | The 12-long pickup replaced with the standard pickup in Sawyer's colours | **Done** (Sawyer Yard rebuilt). Saved in version 56 |
| V3 | Lakeside Event Rentals, dock 3 | The 18.5-long box truck prop replaced with the corrected box truck | **Done** (`EventRental.luau`, Lakeside Docks rebuilt), its approved livery redrawn for the longer box: floor 0.32 below the dock. Saved in version 56 |
| V4 | Junction Freight & Parcel, dock 3 | Its fleet box truck becomes the corrected box truck (the same model, updated in the asset store; Junction's Fleet section rebuilt) | **Done** (no code change): floor 0.57 below the dock. Saved in version 56. Optional: its rear tyres stand 0.13 into the pad (Junction's own lowering); `CPKit.settleVehicle` would fix it |

## Larger changes (approved 2026-12-18, built and checked)

All twelve were proposed on 2026-12-17 in
[WAREHOUSE_CORRECTION_PROPOSALS.md](WAREHOUSE_CORRECTION_PROPOSALS.md) and approved on 2026-12-18
as recommended, with the conditions above. Each was a rebuild of one section, in Grind Line Test,
saved in version 58.

| # | Building | Finding | Status |
|---|---|---|---|
| P4 | Westbridge Produce | Rack aisles 10.9, too narrow for a forklift to turn into a place (needs about 11.4 with the old pallets, 12.0 with the standard ones, 15.5 for new buildings) | **Done** (Interior rebuilt): the racks re-laid, run 3 made single, two aisles of **15.5**; 168 places (56 a level, was 280) |
| P5 | Westbridge Produce | Room over loads 0.31 (0.6 asked): the beam levels | **Done**: beams at 6.9 and 13.0, uprights 18.2, loads up to 4.4; 0.60–0.71 over every load |
| P6 | Westbridge Produce | The lights over the middle of the aisles hang 3.6 over the top beam (8.5 asked) | **Done** (with P4): the lights unchanged, their lenses at 23.7, **10.7** over the new top beam |
| K4 | Keystone Foods | The top rack level is 5.4 from the top beam to the joists: a tall load needs about 5.45 to be lifted in, the backrest 5.35 | **Done** (Interior rebuilt): the top load level taken off; beams at 7.0 and 13.2, uprights 18.5, loads up to 4.5; 144 places (48 a level, was 192); 0.60–0.97 over every load |
| K5 | Keystone Foods | The cold store: its ceiling is 4.8 over its top beam (the backrest doesn't fit), and its two drip pans hang 1.9 over that beam in front of the north-end bays (refrigeration) | **Done**: the cold store's walls and ceiling raised to 23.4 (ceiling underside 22.8) inside the building; the building's walls, cladding and window band unchanged (the west band's glass now shows the white cold-store lining). Evaporators 20.2–22.7, drip pans from 19.9: **8.7** over the cold racks' top beam (11.2), 4.7 over the highest stored load. The cold lights at 22.7. Cold racks: beams 6.0 and 11.2, uprights 15.5, loads up to 3.5, 0.64–0.82 over every load. **Finding** (pre-existing, for gameplay testing, Q-F1): the cold store's aisles are 10.3 (freezer) and 9.5 (cooler), not the 20.7 audited: a dividing wall splits the room, and a forklift can't turn into those places |
| K6 | Keystone Foods | Main aisles 12.9 (workable, under 15.5); room over loads 0.24; the lights 4.4 over the top beam | **Done** (settled by K4): the lights 10.7 over the new top beam (8.7 for the three lenses at the front); the 12.9 aisles kept |
| S3 | Star Laundry | The lanes are 9.8–11.4 deep before the machines (13 asked) | **Done** (Interior rebuilt): the outgoing docks worked by **pallet jack**, in a marked spot at the north end of the way east of the lanes, 0.7 from the lane line. **The forklift is kept** (your condition), in a new marked bay between docks 2 and 3, with its forks to the pier between the doors (the lane lines are its sides, 3.9 in 4.0, as at Produce) and its sign on the pier. Its old bay by the south wall is now the floor the jack turns on at the stretch wrapper: parked there, the forklift stood where the jack's operator stands. With docks 2 and 3 clear of staged loads, it can line up at either door to unload supplies. With loads staged there, it waits. **The hand-wash door** moved to x −301.5..−298.5, just east of the last washer (the proposal said x −333..−330), because the jack needs the whole way east of the lanes to turn. Walkways on both sides reach the new spot 0.6 or more from any lane. The sink and sign moved with it. **The south staff door** is an emergency exit, signed |
| W4 | Sawyer Lumber | Rack 2 (one bay by the yard door) can't be reached by a forklift: 2.0 to the wall, 2.9 to the pickup cage. It is empty today | **Done** (Warehouse rebuilt): rack 2 removed and **all the stock kept**. Rack 1 has standard pallets, every place filled: its eleven bag pallets (cement, plaster, mortar) and rack 2's insulation, loads up to 4.2. Rack 2's two drywall lifts are too long for a standard place, so they're block-stacked two high on the floor by the yard door (marked `FloorStack`), and a forklift takes them out through that door. Signs updated. **Finding** (for gameplay testing, Q-F3): the stack is reachable but tight. The alternative, drywall in rack 1, would push out four bag pallets |
| L3 | Lakeside Event Rentals | The lights over the storage aisle are 6.1 over the top beam (8.5 asked) | **Done** (Warehouse rebuilt): shelf decks at 5.8, 10.8 and 15.8, uprights 19.9 (were 22); the lights **9.1** over the top deck; every item kept (the highest at 19.55) |
| B2 | Brightwater Linen | Door 1's lane is 8.7 deep before the soiled-linen room | **Decided**: accepted as built; dock 1 stays the cart dock into the soiled-linen room, and no forklift goes in. Unchanged |
| B3 | Brightwater Linen | Aisles 12.9; room over loads 0.28; the lights 7.0 over the top beam | **Done** (Interior rebuilt): loads capped at 3.9, the six aisle lights raised 1.6 (lenses at 20.7, **8.7** over the top beam 12.0); 0.62–0.91 over every load; the 12.9 aisles kept |
| A1 | All six | The old pallet direction: two 4.0 pallets a bay, about 0.2 apart (the standard asks 0.6, the pallets turned) | **Done**: two separate standard pallets in every bay, 0.6 apart, at Produce, Keystone (main racks and cold store), Brightwater and Sawyer's rack 1. Lakeside's decks and Star Laundry (no racks) as they are |

## Checks after the changes (2026-12-18)

Measured in Grind Line Test. Rack places with `tools/westbridge-plan/warehouse-corrections-studio.luau`
(every place on every rack face: a loaded forklift's quarter turn in, then the push). The pallet
jack with a route search (it spins about its load rollers and runs straight, and the route with the
most room is kept). People with Studio's pathfinding (radius 1, no jumping). The barrier's doors are
drawn closed, so each side was walked separately.

**1. Forklifts and pallet jacks**

| Where | Result |
|---|---|
| Produce | 168 places, aisles 15.5: turning in **1.49** clear, the push 0.35. Passes |
| Keystone, main racks | 144 places, aisles 12.9: 0.44 and 0.35. Workable (as approved) |
| Brightwater | 72 places, aisles 12.9: 0.44 and 0.35. Workable (as approved) |
| Keystone, cold store | Aisles 10.3 and 9.5: no turn in (−0.50). Pre-existing, Q-F1 |
| Sawyer, rack 1 | Aisle 14.1. Nine of the twelve places are reached (0.35), but the turns sweep 0.8 over the walkway east of the aisle. The south place on each level can't be turned into (−0.49): the run ends at the wall with no 3.2 beyond it. Pre-existing, Q-F2 |
| Sawyer, drywall stack | Up the lane by the yard door, a reversing quarter turn (0.81), under the stack (0.20), out loaded through the 9-wide yard door (0.30, about 0.4 a side in the door). Tight, Q-F3 |
| Star Laundry, pallet jack | A wrapped pallet from the stretch wrapper to dock 3's place keeps **0.90** all the way, and to dock 2's **0.48**, both turning on the old forklift bay's floor. With the forklift parked in its new bay between docks 2 and 3: **0.30** or more to dock 3, 0.45 to dock 2. From the places it runs straight onto the trucks. With the forklift in its old bay, the jack's operator couldn't stand behind the wrapper at all |
| Star Laundry, forklift | From its bay between docks 2 and 3, with nothing staged in those lanes: lined up at dock 3's door with 0.5 or more, at dock 2's with 0.3 or more. With loads staged in both lanes, it can't leave its bay |
| Lakeside | Layout unchanged (aisle 12.9, as checked when its rack was corrected) |

**2. Storage places and workstations:** as above for the racks. At Star Laundry the sink is 5.3 from
the hand-wash door, and the wrapper and both staged places are on the jack's routes. Star Laundry's
service points: `ForkliftBay` (now between docks 2 and 3) and `PalletJack` (at the jack's spot).

**3. People, and the loading routes**
- Star Laundry: the soiled-side walkway to the hand-wash door (17.0); the door to the sink (5.3);
  the dryers' walkway, the folding walkway and the office door to the door's clean side (22.9, 25.8,
  34.9); the clean walkway to the emergency exit (51.2); the dryers' aisle to dock 2's staged cart
  (29.1).
- Sawyer: the walkway to the pickup cage gate (10.7, straight); the gate to the yard door past the
  drywall stack (17.1).
- Produce: the front walk end to end (67.0, straight) and into both aisles. Keystone: into the
  freezer and the cooler.
- Every dock lane is clear of the new parts: the racks stand on their old footprints, the jack's
  spot is 0.7 off the lane line, and no staged place moved.

**4. Part counts** (Edit mode, nothing casting shadows):

| Building | Section rebuilt | Parts before → after | Building now | Lights |
|---|---|---|---|---|
| Westbridge Produce | Interior | 857 → 783 (−74) | 1,435 | 22 |
| Keystone Foods | Interior | 944 → 969 (+25) | 1,696 | 26 |
| Star Laundry | Interior | 600 → 619 (+19) | 1,639 | 24 |
| Sawyer Lumber | Warehouse | 245 → 242 (−3) | 1,957 | 15 |
| Lakeside Event Rentals | Warehouse | 432 → 432 | 2,015 | 14 |
| Brightwater Linen | Interior | 679 → 720 (+41) | 1,346 | 28 |

- +8 parts in all. No light added or taken away (Keystone's and Brightwater's moved).
- Commerce Park: 18,093 parts (2,475 meshes) and 240 lights. Westbridge, with Motor Row's Commercial
  Motors: 27,500 (5,390) and 349. The whole map: 41,297 and 478 (the 43 casting shadows are all in
  Maplewood).
- **Rendering** (one playtest with `PerfViews.luau`, 2026-12-18, after version 58 with Star Laundry's
  forklift back; shadows apart). Every warehouse view is lower than its last reading:

  | View | Triangles | Draw calls | Last reading |
  |---|---|---|---|
  | Keystone warehouse | 150,846 | 109 | 140 (version 43) |
  | Brightwater warehouse | 198,689 | 241 | 277 (version 43) |
  | Star Laundry wash floor | 65,805 | 162 | 191 (version 43) |
  | Star Laundry entrance | 1,181,915 | 297 | 307 (version 43) |
  | Sawyer warehouse | 27,204 | 128 | 139 (version 43) |
  | Lakeside warehouse | 448,928 | 256 | 296 (version 45) |
  | Service Road, the docks | 981,666 | 225 | 228 (version 49) |

  The Star Laundry wash floor was the view to watch: an opening in the barrier once let the
  renderer draw the Service Road behind (+570k triangles). At 65.8k triangles it doesn't. Produce
  has no inside view (its interior lost 74 parts). The full run is in the performance guide.

**5. Overhead now** (the lowest light or ceiling above the top beam; 8.5 asked): Produce 10.7;
Keystone 10.7 (8.7 under the three front lenses); the cold store 8.7 (drip pans); Brightwater 8.7;
Lakeside 9.1. Sawyer's rack 1 has 6.2 to the roof deck, its high bays hanging over the aisle rather
than the rack. Pre-existing, Q-F4.

## Junction Freight & Parcel and the academy

| # | Where | Finding | Status |
|---|---|---|---|
| J1 | Junction Freight & Parcel | Passes the standard. A safety-rail post 3.4 past one end of the rack aisle (just over the 3.2 asked); doors 8.4 wide with 6.6 levelers (enough) | Note only |
| C0 | The academy | The forklift clearance changes 1–3 | Done (version 53) |
| C1 | The academy | The six north-end rack places: move both rack runs about 2 south, or leave them empty (WAREHOUSE_STANDARD.md section 3) | Waiting for your decision |
| C2 | The academy | The ramp shared by forklifts and people (0.2 a side): widen it for a guard-railed walkway, or a "one at a time" sign and a mirror | Waiting for your decision |
| C3 | The academy | The box truck's floor about 2.2 below the dock | Decided: the corrected box truck (V1–V4) |
