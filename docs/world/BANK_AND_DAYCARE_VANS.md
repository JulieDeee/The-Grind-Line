# The bank and the pet daycare: the delivery bay, checked on paper (Transportation & Logistics, 2026-12-31)

The shared car park as drawn in [DOWNTOWN_SITES_17_18_22.md](DOWNTOWN_SITES_17_18_22.md), section 2.5 (picture 49), with cars in every stall, driven by the
simulator in `tools/westbridge-plan/bank-daycare-turns.luau` (about 8 minutes). Two vehicles: the **cargo van** (19.87 × 8.73) and the **work pickup** (21 × 6.8, 8 across its
mirrors). Nothing is built from this yet.

## As drawn, it doesn't work

- **The cargo van can't get to the bay or away from it.** The pickup can only from one side, with 5 changes of gear and 0.2 to spare.
- **Parked cars stand in the drive.** The library's SUV is 15.87 long and 7.38 wide. Nosed in, 1 from the bank's wall, it ends 1.9 inside the drive; a drop-off car ends 0.9 inside. Of the 12, 9.2 stay open. The van is 8.73.
- **The turning space of 10 can't turn either vehicle round,** with the drawn drive or with a wider one. In plan A below the van can, with 5 changes of gear and 0.2 to spare; the pickup can't.

So in both plans a delivery **backs in from Commerce Way and drives out forwards**, in one go each way. It backs over the sidewalk once.

## The smallest change that works (decided 2026-12-31: plan A, Julie's yes, APPROVALS_2026-12-31.md item 15)

### A (approved): five stalls

1. **The drive is 16 wide instead of 12:** 4 more on its west side (x −125 to −109). Its two corners at Commerce Way are cut back 4. The moved lamp at x −132 stays clear.
2. **One drop-off stall instead of two,** along the daycare's walk (x −137 to −129, z −742 to −725), parked parallel to the drive. The east row's four stalls stay.
3. **The delivery bay moves 6 further south** (x −132 to −121, z −718 to −696), to the car park's end. The daycare's staff door is then about 10 away instead of 8.

- **Van and pickup:** in and out in one go, to and from both directions of Commerce Way, with at least 0.5 kept from cars and walls and 0.3 from the tyres to a kerb.
- **The drop-off car** gets in and out while a van stands in the bay, but it takes 4 changes of gear to park.
- The bin store at the car park's east end and the bank's courier door aren't in anyone's way.

### B: all six stalls (not chosen)

1. The same wider drive and cut corners.
2. **The bay is the end of the drive itself** (x −121 to −111, z −718 to −696). A van there stands in front of two of the east row's stalls while it unloads.
3. **The two drop-off stalls move 2.5 toward the daycare,** which takes the walk between them and its wall.

- **Van and pickup:** back in and drive out in one go, with the same room.

## Not covered

- **Paper only:** no vehicle has driven it in the game.
- **"Doesn't fit" means the search found no way;** it tries five wheel angles, 1.2 studs at a time, and up to 6 changes of gear.
- **Traffic:** Commerce Way has none yet. When it starts, the drive goes in as a junction, both ways, giving way to the sidewalk and the bike lane.
- **The sidewalk** should run straight across the drive in its own material, as at Restaurant Row (`RESTAURANT_ROW_VANS.md`), so the walking guide doesn't count it as road.
