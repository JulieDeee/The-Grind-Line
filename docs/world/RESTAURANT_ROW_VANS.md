# Restaurant Row: the vans' turns, checked on paper (Transportation & Logistics, 2026-12-31)

The lane, bays and drive as drawn in [DOWNTOWN_SITES_17_18_22.md](DOWNTOWN_SITES_17_18_22.md), section 1.1 (picture 48), driven by the
simulator in `tools/westbridge-plan/restaurant-row-turns.luau`. Two vans: the **cargo van** (19.87 × 8.73, the library's biggest van)
and the **courier van** (17 × 7). "Room" is the least distance from a tyre to a kerb, unless it says body. Nothing is built from this yet.

## What fits as drawn

| Move | Cargo van | Courier van |
|---|---|---|
| In from the boulevard, a right turn across the east sidewalk | **does not fit** (0.0) | 0.7 |
| Along the lane and round into the drive | **doesn't fit** (0.0) | 0.9 |
| Coffee and bakery bay, trattoria bay: past it, back in, drive out | 0.9 (body 0.9 from the back wall) | 2.9 |
| Grill bay, the same way | tight (0.4): the planted strip beside the drive | 1.4 |
| Any bay nose first | does not fit (bins, bike stops, the corner) | does not fit either |
| Drive to and from Commerce Way, both turns out and both in | 1.3 or more, using the whole drive | 2.6 or more |

- **Vans back into the bays** and leave forwards. That's how they'd be parked anyway, with the back doors at the building.
- **The drive of 16 is one van at a time.** Two cargo vans side by side need 19, two courier vans 15.5. Two cars (about 14.5) can pass.

## The smallest change that makes everything fit (decided 2026-12-31: it goes in; World's builder has it, fcc084c4)

Three kerbs. The lane (11), the bays (22 × 9), the drive (16) and every building stay as drawn.

1. **The lane's south corner at the boulevard is cut back 16 along the lane and 4 along the boulevard** (x 24 to 40, z −851 to −847). The dropped kerb there is 15 wide instead of 11. It stays clear of site 34, which starts at x 45, z −850.
2. **The lane's inside corner at the drive is cut back 3** (x 193 to 196, z −851 to −848).
3. **The planted strip beside the drive starts 3 further north** (z −865 instead of −862).

With them, the cargo van has 1.0 on the way in (body 2.6 from site 34), 1.1 into the drive and 0.9 at all three bays; the courier van has 1.8 or more everywhere.
A smaller cut at the boulevard, 10 × 4, leaves the cargo van 0.5.

## The two new openings

- **Traffic:** Westbridge has none yet (Config/Traffic is Maplewood's), so nothing is needed now. When it starts, both openings go in as junctions:
  - **the boulevard's mouth: in only**, a right turn from the northbound side, giving way to the bike lane (x 20 to 24) and the sidewalk;
  - **the drive: both ways**, both turns, giving way to Commerce Way's sidewalk before the road.
- **The guide** (it only guides walking): the sidewalk runs straight across both openings, in the sidewalk's own material and at its height, with the kerbs sloped. On asphalt the guide would count it as road and might lead people round. The drawing does this at the boulevard; **at the drive, the asphalt cuts Commerce Way's sidewalk (z −791 to −786)**, so it needs the same there. No zebra crossing at either.
- **Signs and paint:**
  - at the boulevard: "Service lane · Deliveries only", with a one-way arrow;
  - at the lane's east end, facing the drive: "No entry";
  - on the drive, before the sidewalk: a stop line and a stop sign;
  - one-way arrows on the lane.

## The back yards closed for a job (2027-01-01)

Gameplay's Row Back Yards (Level 19, switched off) closes the yards to bikes and vehicles for about two minutes. The box is
**x 40 to 190, z −872 to −863, y 0.8**, one stud short of the lane, since the barrier stands on the box's edge:

| Room beside the barrier | Closed up to z −862 | Closed up to z −863 |
|---|---|---|
| Cargo van, in from the boulevard | 0.5 | **0.9** |
| Cargo van, into the drive | 0.3 | **0.6** |
| Courier van, both turns | 1.3 | **1.8** |

- The tape stands 0.5 in on the lane's side (z −863.5) and 0.8 in at the two ends, clear of the coffee shop's and the grill's bins.
- Signs on the lane's side at x 115 and 165, and at the west end (z −865.5) for vans coming in.
- The call isn't offered while a vehicle or bike is in the yards, and one caught inside drives out. Deliveries by van, when they come, are turned
  away meanwhile ("RowBays").
- Restaurant Row Round by bicycle may run at the same time: its stops are inside the back doors, reached on foot through the tape.

## Not covered

Paper only: no van has driven it in the game. The work-vehicle stalls and loading bays of the business premises (section 3) haven't been checked.
