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
| P1 | Westbridge Produce (`Produce.luau`) | Marked walkways: green, step-free, 0.6 from forklift lanes and staging lines, zebra stripes where they cross a forklift route | To do |
| P2 | Westbridge Produce | Door 4's lane is only 5.0 deep before the sorting area. Move the sorting area's loose equipment (tables, carts, pallets) back to give the lane 13. If fixed fit-out is in the way, it becomes a proposal | To do |
| P3 | Westbridge Produce | Mark the staging positions in front of each door (two pallets, off the leveler) and the forklift bay (it already parks 0.95 clear of the lanes) | To do |
| K1 | Keystone Foods (`Keystone.luau`) | The parked forklift's rear corner is 0.65 inside door 1's lane: park it in a marked bay clear of every lane and aisle | To do |
| K2 | Keystone Foods | Marked walkways | To do |
| K3 | Keystone Foods | Marked staging positions in front of each door | To do |
| S1 | Star Laundry (`Laundry.luau`) | A pallet and a linen cart stand on the levelers of doors 2 and 3: move them into marked staging positions off the levelers | To do |
| S2 | Star Laundry | Marked walkways, and marked cart staging for each door | To do |
| W1 | Sawyer Lumber (`Sawyer.luau`) | The forklift is parked 3.05 from rack 1's face, inside its working aisle: give it a marked bay clear of the aisle, the lanes and the walkway | To do |
| W2 | Sawyer Lumber | A staged pallet stands on door 1's leveler, and the pallet jack with a cement pallet on door 2's: move them into marked staging positions off the levelers | To do |
| W3 | Sawyer Lumber | Walkways where the one existing walkway doesn't reach; marked staging positions | To do |
| L1 | Lakeside Event Rentals (`EventRental.luau`) | Staged gear stands right against the levelers (0.0–0.5): set it back to start at least 0.4 in from the leveler, in marked staging positions | To do |
| L2 | Lakeside Event Rentals | Marked walkways | To do |
| L0 | Lakeside Event Rentals | The crate rack stood 2.2 into door 3's lane | Done (version 53) |
| B1 | Brightwater Linen (`Linen.luau`) | Marked walkways, and marked cart staging for each door | To do |

## Approved vehicle swaps (the vehicle library, approved 2026-12-17)

| # | Where | Change | Status |
|---|---|---|---|
| V1 | Sawyer Lumber, dock 2 | The 18.5-long box truck prop replaced with the corrected 26-ft box truck (its box made taller from the floor up: the floor was already at the docks, and the "2.2 below" was a measuring mistake, VEHICLE_LIBRARY.md section 1.1) | **Done** in Grind Line Test (Sawyer Docks rebuilt): floor 0.31 below the dock. Waiting for the next save |
| V2 | Sawyer Lumber | The 12-long pickup replaced with the standard pickup in Sawyer's colours | **Done** (Sawyer Yard rebuilt). Waiting for the next save |
| V3 | Lakeside Event Rentals, dock 3 | The 18.5-long box truck prop replaced with the corrected box truck | **Done** (`EventRental.luau`, Lakeside Docks rebuilt), its approved livery redrawn for the longer box: floor 0.32 below the dock. Waiting for the next save |
| V4 | Junction Freight & Parcel, dock 3 | Its fleet box truck becomes the corrected box truck (the same model, updated in the asset store; Junction's Fleet section rebuilt) | **Done** (no code change): floor 0.57 below the dock. Waiting for the next save. Optional: its rear tyres stand 0.13 into the pad (Junction's own lowering); `CPKit.settleVehicle` would fix it |

## Larger changes (proposed first, then built once you decide)

| # | Building | Finding | Status |
|---|---|---|---|
| P4 | Westbridge Produce | Rack aisles 10.9, too narrow for a forklift to turn into a place (needs about 11.4 with the old pallets, 12.0 with the standard ones, 15.5 for new buildings) | Proposal to come |
| P5 | Westbridge Produce | Room over loads 0.31 (0.6 asked): the beam levels | Proposal to come |
| P6 | Westbridge Produce | The lights over the middle of the aisles hang 3.6 over the top beam (8.5 asked) | Proposal to come |
| K4 | Keystone Foods | The top rack level is 5.4 from the top beam to the joists: a tall load needs about 5.45 to be lifted in, the backrest 5.35 | Proposal to come |
| K5 | Keystone Foods | The cold store: its ceiling is 4.8 over its top beam (the backrest doesn't fit), and its two drip pans hang 1.9 over that beam in front of the north-end bays (refrigeration) | Proposal to come |
| K6 | Keystone Foods | Main aisles 12.9 (workable, under 15.5); room over loads 0.24; the lights 4.4 over the top beam | Proposal to come |
| S3 | Star Laundry | The lanes are 9.8–11.4 deep before the machines (13 asked) | Proposal to come |
| W4 | Sawyer Lumber | Rack 2 (one bay by the yard door) can't be reached by a forklift: 2.0 to the wall, 2.9 to the pickup cage. It is empty today | Proposal to come |
| L3 | Lakeside Event Rentals | The lights over the storage aisle are 6.1 over the top beam (8.5 asked) | Proposal to come |
| B2 | Brightwater Linen | Door 1's lane is 8.7 deep before the soiled-linen room | Proposal to come |
| B3 | Brightwater Linen | Aisles 12.9; room over loads 0.28; the lights 7.0 over the top beam | Proposal to come |
| A1 | All six | The old pallet direction: two 4.0 pallets a bay, about 0.2 apart (the standard asks 0.6, the pallets turned) | Proposal to come |

## Junction Freight & Parcel and the academy

| # | Where | Finding | Status |
|---|---|---|---|
| J1 | Junction Freight & Parcel | Passes the standard. A safety-rail post 3.4 past one end of the rack aisle (just over the 3.2 asked); doors 8.4 wide with 6.6 levelers (enough) | Note only |
| C0 | The academy | The forklift clearance changes 1–3 | Done (version 53) |
| C1 | The academy | The six north-end rack places: move both rack runs about 2 south, or leave them empty (WAREHOUSE_STANDARD.md section 3) | Waiting for your decision |
| C2 | The academy | The ramp shared by forklifts and people (0.2 a side): widen it for a guard-railed walkway, or a "one at a time" sign and a mirror | Waiting for your decision |
| C3 | The academy | The box truck's floor about 2.2 below the dock | Decided: the corrected box truck (V1–V4) |
