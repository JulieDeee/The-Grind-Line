# The business units' car park, checked on paper (Transportation & Logistics, 2026-12-31)

Site 22's drive, loading bays, work stalls and turning head as drawn in [DOWNTOWN_SITES_17_18_22.md](DOWNTOWN_SITES_17_18_22.md), section 3.1 (picture 50), driven by the
simulator in `tools/westbridge-plan/business-units-turns.luau`. Two vehicles: the **cargo van** (19.87 × 8.73) and the **work pickup** (21 × 6.8, 8 across its mirrors), with a
vehicle standing in every other stall and bay. Nothing is built from this yet.

## It works as drawn, with two rules

Nothing in the drawing moves.

1. **Row A's 12 stalls (beside the bays) are for cars.** With pickups there, 5 more of the way in front of them is taken, and a pickup can't get into the two row A stalls tried toward the west end and the middle at all. Pickups and vans use the bays and the 14 work stalls. `DOWNTOWN_SITES_17_18_22.md` 3.1 says a pickup fits row A: it's long enough, but there's no way in past the others.
2. **Parked vans and pickups in the work stalls stand nose out,** backed in. Nosed in, as picture 50 draws them, they fit too, but it takes up to 5 changes of gear.

## With those rules

"Changes" are changes of gear with everything else full. All of these keep at least 1.0 from vehicles and walls, but for a car in some of row A's stalls (0.5).

| Move | Cargo van | Work pickup |
|---|---|---|
| Into and out of the drive at Commerce Way, both directions | one go | one go |
| Between the drive and the car park's aisle | one go | one go |
| A loading bay: back in | 1 | 1 |
| A loading bay: drive out | 1 to 2 | 0 to 1 |
| A work stall: back in | 1 to 3 | 1 to 3 |
| A work stall: drive out | 2 to 4 | 2 to 4 |
| Round in the turning head | 2 | 4 |

A car takes 2 to 4 changes to park in row A and 1 to 3 to leave.

## If it should be easier to drive (an option, not needed)

**12 work stalls of 12.8 instead of 14 of 11,** in the same place. Then a van or pickup backs in with 1 change and leaves with 0 to 2. It's two stalls fewer than the drawing, so it's Julie's choice.

## Not covered

- **Paper only:** no vehicle has driven it in the game. Bays 1, 3 and 6, work stalls 1, 7 and 14 and row A's stalls 1, 6 and 12 were tried, for both ends and the middle.
- **Box trucks** (30.81 long) weren't tried: they're longer than a bay.
- **The drive of 16 is one van at a time** (`RESTAURANT_ROW_VANS.md`): it's shared with Restaurant Row's vans.
