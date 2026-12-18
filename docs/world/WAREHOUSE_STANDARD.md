# Warehouse design standard (provisional minimum)

**Status: provisional, 2026-12-17.** Measured at the Westbridge Transportation & Logistics Academy's
training warehouse in Grind Line Test after changes 1–3 of the forklift clearance proposal (approved
2026-12-17; [TRANSPORT_ACADEMY_PLAN.md](TRANSPORT_ACADEMY_PLAN.md), section 12). New warehouses are
built to it. The older warehouses were audited (section 5). **Their corrections were approved and
made on 2026-12-18** ([WAREHOUSE_CORRECTIONS.md](WAREHOUSE_CORRECTIONS.md)). They will be looked at
again in gameplay testing, once forklift and pallet jack work exists.

**The aim:** warehouses laid out so phone and keyboard players can work them comfortably, without
needing perfect driving. Forklift driving isn't built yet. The forklift and pallet jack are still
static props.

It builds on the Commerce Park warehouse standard in
[MILESTONE_12_3_PLAN.md](MILESTONE_12_3_PLAN.md), section 3. Where the two differ, this one wins
for new buildings: the aisles are wider, the pallets go the other way round, and the beam levels
are higher.

## 1. The equipment it is sized for

| Item | Size | Code |
|---|---|---|
| **Forklift** (sit-down counterbalance) | 3.9 wide, 10.85 long with its forks (body 6.9, forks to 3.95 in front of it), overhead guard 7.1, mast 7.9 lowered | `CPKit.forklift` |
| **Pallet** | 3.4 across the forks, 4.0 along them, 0.5 high (real 48 × 40 pallets go this way round). Loads up to 4.4 high in racks | `CPKit.pallet` with `CPKit.PALLET_STANDARD` |
| **Pallet jack** | Forks 2.3 wide × 4.2 long, the operator walking 3.4 behind | `CPKit.palletJack` |
| **Pallet rack** | 9-stud bays, two separate pallets a bay, 4.0 deep | `CPKit.rackRun` with `o.slot = CPKit.PALLET_STANDARD` |

**How the forklift turns** (as measured): it pivots on a point beside its front (drive) axle,
0.7–1.5 in from its centre line (full lock 80–90°). Its counterweight's outer corner swings 6.2–6.5
from that point.

The forklift's mast is drawn fixed today. When driving is built, the mast will rise with the forks,
so the overhead rule below allows for a mast up to 7.9 above the forks.

## 2. The minimums

| Item | Minimum | Measured at the academy |
|---|---|---|
| **Rack aisle** (beam face to beam face) | **15.5** | 15.5 (was 12.9). A loaded forklift turning 90° into a place has 2.4–3.0 to spare beyond 0.5 at the rack face (empty: 3.1–3.6). Driving straight down the aisle it keeps 5.8 from the racks. The least that works when driven perfectly is about 12.0–12.5, too tight for players |
| **Pallets in a rack** | The usual way round; **0.6** between pallets, and between a pallet and an upright (two to a 9-stud bay) | 0.60 at every place |
| **Room over a stored load** (under the beam above) | **0.6**, so about 0.45 is left while a load is lifted in, 0.15 over its beam | 0.74 or more (level 2), 0.82 or more (level 1) |
| **Beam levels** | Every 6.1 for loads up to 4.4: a 0.6 beam, a 0.5 pallet, the load and 0.6 over it | 6.1 and 12.2 above the floor (were 5.6 and 11.2) |
| **Uprights** | At least 0.3 over the tallest top-level load | 17.4 (loads reach 17.1) |
| **A dead-end rack aisle** | **3.2** of clear floor beyond the last place, or the end places stay empty | 1.5 at the north end: the 6 north-end places don't pass (a decision below) |
| **Cross aisle** at the rack ends | 12 (unchanged) | 18 |
| **Staging** in front of each dock door | Off the leveler. Two pallets side by side, 1.4 apart, their centres 2.4 either side of the lane's centre line, starting at least 0.4 in from the leveler. Nothing stands on a leveler or in a doorway | As listed. A loaded forklift sets a pallet down with the other place full keeping 0.95–1.25, and reaches each staged place from the rack aisle keeping 0.76–1.35 |
| **Into a trailer** | **0.5** between a loaded forklift (or a pallet jack) and the walls | The pup, by forklift: 0.50. The box truck, by pallet jack: 0.75 |
| **Trailer floor height** | Within about 1 of the dock floor, so a leveler can bridge it (about 12% slope) | The pup: 0.7 above. The box truck (corrected 2026-12-17): 0.27 above at dock 1. Both fine |
| **Dock doors and levelers** | Doors 9 wide × 10.8 high, levelers 7.2 wide (unchanged). The approved dock standard is below | As listed |
| **Inside a trailer** | 8.4 wide; the lowered mast 0.5 under the roof | The pup: 8.4 wide, 8.75 high (the mast clears by 0.85) |
| **Forklift bay** | Marked, with its charger, out of every lane, aisle and walkway. The parked forklift at least 0.5 inside its lines. Both dock doors usable with it parked | Between the two dock doors: sides 0.55 inside the lines, forks 0.75 behind the bay line, 0.52 from the charger's cable. Nothing on either leveler or doorway |
| **Overhead** over aisles and 1.5 in front of every rack face | **8.5 above the top beam** (forks 0.15 over it, a mast up to 7.9 above the forks, about 0.45 to spare); **23.9** over the aisles in a three-level high bay (unchanged) | 11.6 above the top beam; 23.95 over the rack aisle (a light's lens), 23.8 over the staging lanes (a girder), 17.6 over the cross aisle (an aisle sign, beyond the rack ends) |
| **Walkways** | Green and step-free; **0.6** or more from any forklift lane or staging line; zebra stripes wherever they cross a forklift route. No walkway on a ramp a forklift uses unless a guard rail separates them | The west wall walk 1.7 from lane 1; the east dock-floor walk 0.6 from lane 2 (1.17 along its striped part); the cross-aisle walk striped across; 10 zebra bars where the ramp meets the dock floor. The ramp is shared (a concern, below) |
| **Pallet jack route** (added 2026-12-18) | **0.3** or more along the route. A jack spins about its load rollers, and its handle and operator swing out about 6.8 from them, so it needs open floor to turn where a narrow way meets a lane | Star Laundry: from the stretch wrapper to the staged places, 0.90 (dock 3) and 0.48 (dock 2) |
| **Forklift or pallet jack** (added 2026-12-18) | A forklift where it has racks to work and room to turn. Where the lanes are too short before fixed machines and there are no racks, the docks are worked by pallet jack. A forklift kept there parks off the floor the jack turns on | Star Laundry (lanes 9.8–11.4 before its machines): the jack works the outgoing docks; the forklift parks between docks 2 and 3 and unloads at either door when its lane is clear |

**Which equipment loads what** (at the academy): the pallet jack loads the box truck (dock 1); the
forklift loads the pup (dock 2).

## 3. Decisions open (academy)

1. **The six north-end rack places** (the first place of each rack run, all three levels) don't pass:
   the partition is 1.5 past the rack ends, and a loaded forklift turning into them needs about 3.2.
   Either move both rack runs about 2.0 south (the cross aisle goes from 18 to 16, still over 12), or
   leave those six places empty.
2. **The ramp between the van bay and the dock floor** (6 wide, 1 in 8) carries both forklifts and
   people. Its walkway (1.6) leaves a forklift 4.3, 0.2 a side, with nothing between. Either widen
   the ramp about 1.0 into the van bay for a guard-railed walkway (a layout change), or post a
   "one at a time" rule sign and a mirror. A stair isn't an option: the building is step-free.
3. ~~The box truck's floor~~: **settled 2026-12-17.** The draft's "2.2 below the dock" was a
   measuring mistake (the bottom of the box mesh's bounding box, not its floor). The floor was
   3.93, already level with the docks. The approved correction made the box taller from its floor
   up instead of raising it: the floor is now 4.07, 0.27 above dock 1, and the roof 12.48
   ([VEHICLE_LIBRARY.md](VEHICLE_LIBRARY.md) sections 1.1 and 4).

## 3a. Loading dock standards (approved 2026-12-17)

The same standard is in [VEHICLE_LIBRARY.md](VEHICLE_LIBRARY.md) section 5, with the reasons.

| Standard | Size |
|---|---|
| **New loading dock doors, minimum** | **9 wide × 10 high**, with a 7.2-wide dock plate |
| **Preferred** | **9 × 10.8** (the Commerce Park standard, as at the academy) |
| **Existing doors that work** | **Unchanged**: the older 9 × 10 doors (WB Produce, Keystone Foods, Brightwater Linen, Star Laundry, Sawyer), and Junction's and Lakeside's 8.4 × 10.6 roller doors |
| **Dock height** | One height everywhere: about 3.85 above where trucks stand, as all 25 docks are built. No dock is changed |
| **Dock plates** | Adjustable, tilting ±1 (about 12% over a 6-long plate) to bridge a vehicle's floor and the dock. The box truck stands 0.6 below to 0.3 above a dock, the pup 0.6–0.7 above. Built with loading gameplay; drawn flat until then |
| **Ground-level loading** | Kept for vans, pickups and cargo bicycles: the van bays at WB Produce, Lakeside, Brightwater Linen, The Copper Spoon and the academy. Liftgate box trucks (approved for later) use them too |

## 4. Future forklift gameplay: approved for exploration, not built

Forklift work should need skill but stay enjoyable. Players shouldn't need real forklift experience
to finish their assignments. These are approved for exploration in the gameplay milestone, and
none is built now:
- **tight steering** (a full lock of at least 80°, as measured above);
- **a slow precision-driving mode**;
- **forgiving pallet alignment**: the forks line up with a pallet when within about half a stud;
- **phone-friendly lift and lower controls**;
- **clear markers** showing when a pallet is lined up and set down correctly.

Notes for that milestone, from these checks:
- The dock levelers are drawn flat. The pup's floor is 0.7 above the dock floor, so a leveler
  should tilt up to it (about 12%). Adjustable dock plates are now the approved standard (3a).
- The box truck's rear doors are drawn on its box and don't open yet. Loading needs a door part.
- The pup at dock 2 has its rear doors closed, and its box is a mesh that is one-sided from inside.
  Loading needs the doors open and an inside surface.
- The forklift model carries a propane tank but parks at a battery charger. Pick one.
- The mast is fixed today. It needs to extend with the forks, within the overhead rule above.

## 5. The existing warehouses, audited (2026-12-17, read-only)

Measured in Grind Line Test against the minimums above. **Nothing was changed.** These are concerns
to decide on, building by building.

**Since corrected (2026-12-18):** every finding below was corrected as approved, or accepted
([WAREHOUSE_CORRECTIONS.md](WAREHOUSE_CORRECTIONS.md), with the checks after). Kept for gameplay
testing ([MASTER_TEST_CHECKLIST.md](../gameplay/MASTER_TEST_CHECKLIST.md), Q-F): Keystone's
cold-store aisles (10.3 and 9.5, not the 20.7 below), Sawyer's rack 1 (its south place, the walkway
its turns sweep, and the roof 6.2 over its top beam), Sawyer's drywall floor stack, and Star
Laundry's jack at the stretch wrapper. The older buildings all use the old pallet direction (two 4.0
pallets a bay, about 0.2 apart), so they all miss the 0.6 pallet gap. That isn't repeated below.

| Warehouse | Meets the standard | Concerns |
|---|---|---|
| **Junction Freight & Parcel** | Rack aisle 16.0. Pallets the usual way round. Room over loads 0.65 or more. 8.9 over the top beam to the lights. All four door lanes clear for 13. Marked walkways. Forklift bay well away from the docks | Beyond one end of the aisle, a safety-rail post 3.4 past the racks (just over 3.2). Doors 8.4 wide, levelers 6.6 (narrower than 9 / 7.2, still enough for the forklift and a pallet) |
| **Westbridge Produce** | The forklift parks between docks 2 and 3, 0.95 clear of both lanes. Staged pallets off the levelers. 7.2 from the top beam to the joists over the racks | **Rack aisles 10.9** (beam face to beam face), under the old 11 and too narrow for a forklift to turn into a place at all (it needs about 11.4 with the old pallets, 12.0 with the standard ones). Room over loads 0.31. The lights over the middle of the aisles hang only 3.6 over the top beam (8.5 asked). Door 4's lane is only 5.0 deep before the sorting area. No marked walkways |
| **Keystone Foods** | Cold-store aisle 20.7. The main aisles' dead ends have 3.8 and 4.8 beyond the racks | **The top rack level is too close to the roof:** 5.4 from the top beam (18.6) to the joists (24.0). A tall load (4.8) on its pallet needs about 5.45 to be lifted in, and the forklift's backrest 5.35. The lights over the middle of the aisles are 4.4 over the top beam. **The cold store's** ceiling is 4.8 over its top beam: a load fits under it, the backrest doesn't. Its two drip pans hang only 1.9 over the top beam, in front of the north-end bays. Main aisles 12.9 (workable, under 15.5). Room over loads 0.24. The parked forklift's rear corner is 0.65 inside door 1's lane. No marked walkways |
| **Star Laundry** (no racks) | Doors and levelers to the old standard | **A pallet and a linen cart stand on the levelers of doors 2 and 3**, blocking both doors. The lanes are 9.8–11.4 deep before the machines (13 asked). No marked walkways |
| **Lakeside Event Rentals** | Storage aisle 12.9 (workable). Forklift bay away from the docks | The west storage rack's end reached 2.2 into door 3's lane. **Corrected (approved 2026-12-17, version 53, by Lakeside's session):** its bays shortened (7 → 6.2) and the rack moved 1 north (z −723.2..−704.2). Its end is now 0.70 clear of door 3's opening, with 3.8 of clear floor at its north end (over the 3.2 asked). All 24 items are kept, 0.62 or more from the uprights and 0.65 apart. The aisle is unchanged (12.9). Staged gear right against the levelers (0.0–0.5). The lights over the aisle are 6.1 over the top beam (8.5 asked). Doors 8.4 wide. No marked walkways |
| **Sawyer Lumber** | Room over loads 0.70 | **The forklift bay is in rack 1's working aisle:** the parked forklift is 3.05 from the rack face. **Rack 2** (one bay by the yard door) has 2.0 to the wall on one side and 2.9 to the pickup cage on the other, so no forklift can reach it (it's empty today). **A staged pallet stands on door 1's leveler**, and the pallet jack with a cement pallet on door 2's. One walkway |
| **Brightwater Linen** (also checked) | 13.3 from the top beam to the roof over the racks. Linen carts staged off the levelers | Aisles 12.9 (workable, under 15.5). Room over loads 0.28. The lights over the aisles are 7.0 over the top beam (8.5 asked). Door 1's lane is 8.7 deep before the soiled-linen room. No marked walkways |

## 6. How it was measured

- **In Studio, by script:** obstacles are the boxes of every part between 0.06 and 8 above the
  floor, without floor paint. The equipment's outline (forklift body, carriage, forks and pallet, or
  the pallet jack with its operator) is sampled every 0.15–0.25 along its edges, and the least
  distance to any obstacle is reported. A negative distance means overlap.
- **Turning into a rack place:** the forklift pivots 90° about its turning point (0.7 and 1.5 in from
  the centre line), from the aisle into the place, carrying a 4.4 load, then empty.
- **Routes:** straight runs, and smooth S-curves from the rack aisle to each staged place. The
  tightest bend is checked against the forklift's turning circle.
- **Trailers:** walls 4.2 either side of the trailer's centre line, from the leveler to the front.
- **Overhead:** the lowest part above 8 over each aisle, and over each rack plus 1.5 in front of it.
- **Every rack place at once** (added 2026-12-18): `tools/westbridge-plan/warehouse-corrections-studio.luau`,
  run in Studio (`_G.WarehouseChecks`). It finds every `PalletRack` run and every face with an aisle
  of 6 or more, and for each place it runs a loaded forklift's quarter turn in and the push. It
  reports the aisle, the least clearance for the turn and the push, and the tightest place.
- **A pallet jack's route** (added 2026-12-18): a search over the jack's positions (steps of 0.4
  and 10°). It spins about its load rollers and runs straight, carrying a 4.0 × 3.4 wrapped pallet,
  with its operator 2.0 wide behind the handle. It keeps the route with the most room.
- **People:** Studio's pathfinding (radius 1, no jumping) between the walkways, doors and
  workstations. Doors drawn closed are walked to from each side.
- All in Grind Line Test. Nothing was measured in the live game.
