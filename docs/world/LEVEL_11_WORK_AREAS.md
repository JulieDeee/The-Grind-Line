# Level 11 work areas: World Development's audit (2026-12-19)

**For:** Gameplay, which leads the Level 11 job audit, and Executive Development. Julie asked for
it: "Eight individual assignments are not sufficient for the size of Westbridge."

**Covered here:**
- the eight Commerce Park businesses;
- Town Hall, Westbridge Commons, and the Entrance with Maple Creek Trail;
- the Enterprise Center.

Executive audits Motor Row. Transportation & Logistics answers for the CDL Academy.

**What this is:** planning only. It lists where the existing job types could find work at each
property, how big each area is, and what each would need. Nothing is built, and nothing here sets
pay, XP or customers: those stay Julie's to approve. Every job here reuses a mechanic that already
exists; none needs a new system.

**How it was measured:** the numbers come from the builders on disk (`tools/westbridge-build/`),
which are what Studio was built from. North is −z. Floors are at 0.8 unless stated.

## 1. How the job types find work (what decides the numbers)

**Work areas are config, not world markers.** Every Westbridge work site is set up from config,
keyed by the customer's address. The server then makes its own invisible markers. The config is
Gameplay's:

| Config | What it holds |
|---|---|
| `Floors.PLACES` | sweeping |
| `Windows.BUILDINGS` | window cleaning |
| `Leaves.PLACES` | leaf blowing and pressure washing |
| `Grounds.PLACES` | litter and yard cleanup |
| `WorkSites` | mowing, detailing and event setup |

So a new assignment needs a config entry, a customer and a job entry, but no new marker parts.
`PlannedJobType` on the buildings does nothing.

**Only two job types read the building itself:**
- **Window cleaning** takes only parts that meet all of these:
  - named `Glass` or `TransomGlass`, with Glass material;
  - upright, with the back face outdoors;
  - a clear standing box 2.5 to 5 studs out;
  - a top no more than **12 studs above where the player stands**.
  - Parts named `DoorLeaf`, `DoorGlass`, `Leaf`, `Transom` or `Fanlight` are skipped.
- **Detailing** needs a Model with a **`Vehicle` attribute** within 12 studs of the configured
  point.

**Targets per area.** These are the most the job lays out, before the cells clutter blocks:

| Job | Cell | Coverage | Targets |
|---|---|---|---|
| Sweeping | 2.4 | 0.4 | area × 0.069 |
| Windows | 1.5 on the glass | 1 | glass area ÷ 2.25, at most 90 |
| Leaf blowing | 2 | 0.55 | area × 0.14, and needs a pile |
| Pressure washing | 1.6 | 0.45 | area × 0.18 |
| Mowing | 2 | 1 | area ÷ 4 |
| Litter and yard cleanup | 4 | the place's own (Sawyer's is 0.18) | area ÷ 16 × coverage |

For scale, today's eight assignments hold about 160 to 600 targets each, apart from cleanup and
event setup.

**Two players at once.** Nothing is claimed target by target: each player's job has its own
spots, and the server locks whole properties.
- **One lock per customer address**, shared by **window cleaning, leaf blowing and pressure
  washing**. A customer has one of those three going at a time. Leaf blowing and washing also
  **share the same `Leaves.PLACES` areas**.
- **One floor lock per address**, for sweeping. It runs alongside the address jobs.
- **One lock per named place** (cleanup) or **per WorkSites property** (mowing, detailing, event
  setup). A customer can have several, and each is a separate slot.

So one property, with one customer, can have these running together:
- one address job;
- one sweep;
- one player in each cleanup place;
- one player at each mowing section or vehicle.

**Two players never share one area.**

## 2. Summary

Each figure is my estimate of the targets once clutter is taken out. ✗ means not suitable as
built. "Now" marks one of today's eight.

| Property | Warehouse sweep | Interior sweep | Windows | Leaves | Wash | Mowing | Cleanup | Detailing |
|---|---|---|---|---|---|---|---|---|
| WB Produce | ~170 | ~50 (alt.) | 90 | now | ~210 | ✗ | ~21 | ✗ |
| Harvest Foods | ~150 | ~45 (alt.) | now | ~150 | ~110 | ✗ | ~24 | ✗ (later) |
| The Copper Spoon | ✗ | kitchen ~65, front ~35 (alt.) | ~78 | ~100 | ~200 | ✗ | ~20 | van* |
| Sawyer Lumber | store and warehouse ~120 | (in that) | ✗ | ~180 | ~160 | ~130 | now + 2 places | pickup |
| Junction Freight | now | ✗ | 90 | ~80 | ~160 | ✗ | 2–3 places, 15–37 each | van* |
| Star Laundry | plant ~125 | office ~30 (alt.) | 90 | ~140 | ~140 | ~300 | ~25 | ✗ |
| Brightwater Linen | ~120 | ✗ (small) | 90 | ~60 | ~135 | ✗ | ~20 | ✗ |
| Lakeside Event Rentals | ~100 | showroom ~75 (alt.) | 90 | ~130 | ~125 | ~250 | 2 places, ~16 each | box truck, van* |
| Town Hall | | ~135 | ✗ (12-stud limit) | ~185 | ~250 | now | ~14–29 | ✗ |
| Westbridge Commons | | shelters ~60 | ✗ | ~165 | ~160 | 6–8 sections of ~560–750 | 5 places, 25–34 each | ✗ |
| Entrance and trail | | ✗ | ✗ | ~160 | ~70 | medians ~400 (traffic?) | 4 places, ~20 each | ✗ |
| Enterprise Center | | ~135 | ✗ (glass too tall) | ~200 | ~220 | ✗ | 2–3 places | ✗ |

\* The van needs a `Vehicle` attribute first (see section 4).

"(alt.)" marks a second floor at the same address. A customer has one floor, so it's either that
area or this one, or one entry holding both.

**Count:** about **75 new assignments** are possible on World's properties. Six of today's eight are
on these properties too, making about 81 in all. That is before Motor Row (Executive's) and the
Academy (T&L's), so the planning estimate of 60 to 85 is well within reach. Gameplay picks which.

## 3. Property by property

Coordinates are x0..x1, z0..z1.

**Where each item comes from:**
- areas come from the builders;
- "targets" are the rules above, less my estimate for clutter;
- "config" is the entry Gameplay would add;
- "two at once" says what can run alongside.

### WB Produce (site 5, Produce.luau)

Mr. Ortiz's FrontageLeaves is there now, on the forecourt.

- **Warehouse sweep:**
  - Two rack aisles, 15.6 × 63 each, plus the cross aisle and staging, x −481..−453, z −544..−490.
    That's about 3,480 open, up to about 240 spots.
  - One aisle plus the cross aisle gives about 170, Junction's size.
  - Keep out the forklift (−460, −516.5) and the sorting tables (x −479..−467, z −498..−490).
  - Config: `Floors`, y 0.8.
- **Front of house** (the alternative floor): the order-pickup hall, about 36 × 21, around the
  counter at x −525..−497. About 50.
- **Windows:**
  - The glass that qualifies:
    - three south windows, 8, 10 and 10 wide, from 2.8 to 9.4;
    - the corner curtain wall, 12 wide on the south and 11.4 on the west, from 0.8 to 10.4;
    - a west window 4 wide.
  - That's about 430 of glass, so the 90 cap applies.
  - Config: `Windows.BUILDINGS`.
  - It shares Mr. Ortiz's address lock with his leaves.
- **Pressure washing:** the forecourt, x −552..−452, z −468..−456, about 210.
  - It's the same `Leaves` area as FrontageLeaves, so this is a second assignment on the same
    paving, at a different time.
- **Cleanup:**
  - The west car park, x −572..−556, z −550..−456, plus the service walk and bin pad along
    z −550..−544.
  - About 1,850 at 0.18, about 21 pieces. A named place of its own.
- **Not suitable:** mowing (no lawn) and detailing (only a forklift and a pallet jack).

### Harvest Foods (site 31, Keystone.luau; id KeystoneFoods)

Mrs. Becker's StorefrontWindows is there now.

- **Warehouse sweep:**
  - Three aisles of 13 × 36, plus the cross aisle at x −480..−453, z −642..−566, less the
    forklift and fleet bays. About 3,150 open, about 150 after clutter.
  - Keep the cold store out (x −551..−521, z −641..−611).
  - Config: `Floors`, y 0.8.
- **Front of house** (the alternative floor): about 30 × 29, with the will-call counter and the
  reception desk. About 45.
- **Leaf blowing:**
  - The side strip it shares with WB Produce's back, x −552..−452, z −566..−555: the bike pad,
    the staff walk and the front beds. Produce's three maples stand beside it.
  - About 1,100, about 150 leaves. Pile at the walkway end, x −552.
- **Pressure washing:**
  - The back service strip: the walk at z −646..−642, the bin pad and the refrigeration yard.
    About 640, about 110.
  - If both leaves and washing are given to Mrs. Becker, both use both strips (the shared
    `Leaves` entry).
- **Cleanup:** the west car park, x −572..−556, z −656..−556, plus the back walk. About 24.
- **Detailing:** not suitable yet. The fleet bay is empty. A Harvest Foods truck could be
  parked there later (T&L has the livery).

### The Copper Spoon (site 7, CopperSpoon.luau)

Gameplay knows which customer, if any, it has at Level 11.

- **Kitchen sweep:**
  - The main kitchen, x −507.6..−464.2, z −715.9..−696.2 (about 43 × 20).
  - Storage, x −497.9..−468.2, z −695.9..−679.1.
  - Receiving, x −467.9..−453.1 over the same z.
  - About 1,620 in all, about 65 after the ranges, tables and shelving.
- **Front of house** (the alternative floor): the tasting room, about 22.5 × 18.9, and the lobby,
  about 18.5 × 15.7. About 35.
- **Windows:**
  - The glass that qualifies:
    - the front house's four west windows, 3.4 wide, from 2 to 11;
    - its two north windows, 3 wide, from 2 to 11.
  - About 176 of glass, about 78 spots.
  - The kitchen's six north windows have their heads at 13.2, about 0.4 over the 12-stud limit,
    so they don't count.
- **Leaf blowing:**
  - The terrace, x −536..−500, z −747.5..−732 (the pergola and dining sets block cells).
  - The entry walk, x −552..−536, z −707..−701.
  - The staff path, x −552..−502, z −668..−664.
  - About 100, with a pile by each area.
- **Pressure washing:**
  - The service yard, x −476..−452, z −678..−660, round the walled bin enclosure.
  - The covered van court's floor, x −452..−430, z −740..−696.
  - About 200 in all.
- **Cleanup:** the west car park, x −572..−556, z −749..−656. About 20.
- **Detailing:**
  - CateringVan at (−441, −733.2) in van stall 1.
  - It needs a `Vehicle` attribute: the builder sets only Livery and Operational.
  - It stands under the van court's roof (12 high), which may block the raycasts onto its top.
    Check in Studio, or set the work point on the open apron.
- **Not suitable:** mowing (herb beds, no lawn).

### Sawyer Lumber & Building Supply (site 9, Sawyer.luau)

Mr. Sawyer's YardCleanup is there now, in the lane: x −572..−417, z −870..−854, about 28 pieces.

- **Store and warehouse sweep** (one entry, two areas):
  - The warehouse, x −481.5..−453, z −853..−811, round rack 1, the pickup cage, the drywall stack
    and the forklift bay.
  - The showroom's aisles, x −515..−482.5, z −848..−811, round the three gondolas and the counters.
  - About 120.
- **Timber shed** (the alternative floor): x −564..−520, z −880..−844, between the lumber racks.
  About 45.
- **Windows:** not suitable as built.
  - The south windows' heads are at 15, 14.2 above the forecourt.
  - The entrance glass is named `Leaf` and `Transom`.
  - Only the gatehouse booth's small panes qualify.
- **Leaf blowing:**
  - The forecourt pavers, x −528..−452, z −810..−791. About 180, with a pile at the east end.
  - It runs alongside YardCleanup, because cleanup is locked by its place name.
- **Pressure washing:**
  - The same forecourt, or half the car park (x −572..−528, z −844..−823). About 160.
  - It shares the `Leaves` entry with the leaf job.
- **Mowing:** about 135 cells: a short job, a quarter of Town Hall's.
  - The frontage lawn, x −572..−528, z −801.4..−791, round its boxwoods.
  - The verge, x −432..−417, z −880..−870.
  - Config: a `WorkSites` area, with its own property.
- **More cleanup places**, each a separate slot, so up to three players for Mr. Sawyer at once:
  - the car park, x −572..−528, z −844..−802, about 21;
  - the outdoor yard (x −520..−432, z −880..−870) and the staff lot (x −452..−412, z −816..−791),
    about 21.
- **Detailing:**
  - **Ready.** The Sawyer pickup already carries `Vehicle` = "Standard pickup". It stands in the
    lane with its utility trailer, its rear at x −536.5.
  - There's also a box truck at dock 2 (`Vehicle` "26-ft box truck").

### Junction Freight & Parcel (site 10, Junction.luau)

Mr. Hayes's WarehouseSweep is there now: x −291..−227, z −859..−822.

- **Windows:** about 310 of glass, so the 90 cap applies.
  - The office's south curtain wall, from 1.0 to 10.2: clear panels at x −253..−248 and four
    between x −242 and −226.
  - The east face's clear panels.
  - The drivers' window.
  - It runs alongside the sweep: different locks.
- **Leaf blowing:** the forecourt pavers, x −292..−226, z −800..−791, round the tree pit. About 80.
- **Pressure washing:**
  - The dock apron (the truck well), x −332..−292. The north half, z −860..−828, gives about 160,
    less the day cab and pup at dock 1.
  - If this is in the same `Leaves` entry as the forecourt, the leaf job covers the apron too.
- **Cleanup**, each a separate slot:
  - the rear lane, x −388..−207, z −878..−860, about 24 to 37 depending on coverage;
  - the courier lane, x −226..−207, z −860..−791, about 15;
  - the truck court, x −388..−332, z −860..−806, about 34.
- **Detailing:**
  - The van at stand A (x about −221) is the right vehicle. It needs a `Vehicle` attribute: the
    builder sets Livery, Fleet and Operational.
  - It stands under the courier canopy (x −226..−215.5), which may block the raycasts onto its
    top: check in Studio.
- **Not suitable:**
  - interior sweeping, because the lobby is only about 21 × 5;
  - mowing.

### Star Laundry (site 6, Laundry.luau)

- **Plant sweep:**
  - The clean side, x −347..−268, z −510..−479, round 4 washers, 5 dryers, the ironer and the
    tables: about 80.
  - The soiled side, x −347..−290, z −530..−510: about 45.
  - The builder's walking-room survey (Laundry.luau, lines 959 to 1038) gives measured aisles.
  - Config: `Floors`, y 0.8.
- **Office** (the alternative floor): x −268..−249, z −510..−479, round the drop-off counter.
  About 30.
- **Windows:**
  - The glass that qualifies, all from 3.2 to 8.8 and about 230 of glass in all, so the 90 cap
    applies:
    - the office's south window, x −266.3..−259.7;
    - the north window;
    - the east face's four windows.
  - The hall's seven south windows (head 17.2) and the entrance (`DoorGlass`) don't count.
- **Leaf blowing:**
  - The front plaza (x −268..−246, z −478..−470), its walk, and the east half of the front lawn.
  - About 140, with a pile by the plaza.
- **Pressure washing:**
  - The transfer yard, x −348..−300, z −544..−530, and the bin pad.
  - About 140, sharing the `Leaves` entry.
- **Mowing:**
  - The front lawn on Gateway Drive, x −342..−270, z −473.6..−456, round three birches and the
    bench. About 300 cells.
  - It's the default ground grass, with no lawn part. `WorkSites` uses coordinates, so that's
    fine.
- **Cleanup:** the east lot, x −234..−218, z −550..−456, and the transfer yard. About 25.
- **Not suitable:** detailing.

### Brightwater Linen (site 32, Linen.luau)

- **Hall sweep:**
  - The hall, x −337..−272, z −630..−576. That's two rack aisles of 13 × 27, the cross aisle
    (x −321..−309) and the dispatch lanes.
  - Keep the soiled room out.
  - About 120.
- **Windows:**
  - The glass that qualifies, about 255 of glass in all, so the 90 cap applies:
    - the east curtain wall, z −612..−594, from 0.8 to 10.2, less the door;
    - the two ribbon windows, from 3.0 to 8.6.
  - The tall slot windows (up to 15.0) don't count.
- **Leaf blowing:** the plaza, x −256..−238, z −612..−594, with its beds and the south walk.
  About 60.
- **Pressure washing:** half the van lane (x −348..−300, z −576..−544), or the plaza. About 135.
- **Cleanup:** the east lot, x −234..−218, z −656..−556, and the back walk. About 20.
- **Not suitable:**
  - the lobby sweep, because the lobby is only about 15 × 18;
  - mowing;
  - detailing.

### Lakeside Event Rentals (site 8, EventRental.luau)

Ms. Parker's EventSetup is there now, on the Commons event lawn.

- **Warehouse sweep:**
  - The warehouse, x −347..−285, z −727..−665. That's the 13-wide aisle between the crate and tent
    racks, the staging lanes at x −347..−335, and the main aisle.
  - Keep out the wash bay, tent care, repairs and the forklift bay.
  - About 100.
- **Showroom** (the alternative floor): the oak floor, x −284..−247, z −727..−677, round the
  displays and desks. About 75.
- **Windows:** about 400 of glass, so the 90 cap applies. It's a real storefront, like Harvest
  Foods'.
  - The north face, x −283..−269.3 and −262.7..−247, from 0.8 to 10.
  - The east face's three windows.
  - The south window.
- **Leaf blowing:** the forecourt pavers, x −284..−238, z −749..−728. About 130.
- **Pressure washing:** half the van apron (x −388..−348, z −749..−729) or the forecourt. About 125.
- **Mowing:** about 250 cells.
  - The tent-yard lawn, x −348..−284, z −749..−730, less where tents stand.
  - The side lawn, x −246..−238, z −728..−676.
- **Cleanup**, each a separate slot:
  - the staff yard (x −284..−240, z −676..−656) with the rear strip, about 16;
  - the east lot, x −234..−218, z −749..−656, about 17.
- **Detailing:**
  - **Ready:** the box truck at dock 3 (`Vehicle` "26-ft box truck", Lakeside livery).
  - The LakesideVan, at about (−360, −718) on the open apron, needs a `Vehicle` attribute.

### Town Hall (TownHall.luau)

Mrs. Bennett's TownHallLawn is there now.

- **Interior sweep:**
  - The marble floor, x −185..−100, z −506..−470, at **y 2.6**. That's the lobby (about 34 × 34)
    and the municipal hall (about 23.5 × 34), round the counters and 7 benches. About 135.
  - The records room (shelves) is optional.
  - The pendants are 12.8 above the floor, so there's headroom.
  - It runs alongside the lawn: different locks.
- **Windows:** not suitable as built.
  - The 20 ground-floor windows have their heads at 15.0: 14.2 above the forecourt and 12.4 above
    the portico deck.
  - Five front ones stand behind raised beds, with no room to stand.
- **Leaf blowing:** the brick forecourt (x −186.5..−98.5, z −470..−456) and the walk to the lake
  path. About 185.
- **Pressure washing:**
  - The same forecourt, the portico deck (30.8 × 7 at 2.6) and the ramp. About 250.
  - It shares the `Leaves` entry.
- **Cleanup:** the forecourt, the walk and the back stoop. About 14 to 29.
  - Keep it off the lawn, or a cleaner and a mower share the grass. The code allows it, but it
    looks odd.
- **Not suitable:** detailing.

### Westbridge Commons (Commons.luau)

There's no business here. Its customer, perhaps Town Hall's as the municipal client, is Gameplay's
and Julie's to choose. The Commons' size suits the per-place locks: mowing sections and cleanup
places, each a separate slot.

- **Mowing:** the EventLawn is 136 × 132, about 4,490 cells, far too big for one job.
  - Split it into 6 to 8 sections of about 68 × 33 to 68 × 44: about 560 to 750 cells each, near
    Town Hall's 600.
  - Each section gets its own property, so 6 to 8 players can mow at once.
  - Ms. Parker's EventSetup lays out 40 chairs and 5 tables on part of this lawn (property
    "Westbridge Commons event lawn"). The section under that layout could use the same
    property, so nobody mows round the chairs.
  - The green between Town Hall and the lake, and the grass round the lake, need a Studio survey
    to pick clear rectangles (World can do it).
- **Cleanup**, each a separate slot:
  - the plaza's west half, x 30..110, z −505..−456, about 29;
  - the plaza's east half, x 110..190, about 29;
  - the lake path, about 6 × 485, as several rectangles, about 27;
  - round the bandstand and the club pavilion;
  - the event lawn at a low coverage, about 34.
- **Leaf blowing:**
  - A stretch of the lake path near the 9 trees and 3 willows, about 6 × 200. About 165, with
    piles at the bench pads.
  - The raycast for leaves starts at y 8. Check in Studio that low branches don't catch it.
- **Pressure washing:** a section of the plaza pavers, about 30 × 30, about 160.
  - The 12.3 plan already lists plaza and path cleaning as Level 11 work (MILESTONE_12_3_PLAN.md,
    line 1739).
  - If one customer has both leaves and washing, the `Leaves` areas are shared, so give them to
    different customers or accept the combined area.
- **Shelter sweep:** about 60 in all (small).
  - The bandstand's floor: an octagon 25 across, at 2.6.
  - The club pavilion: 30 × 16, round 2 picnic tables.
- **Not suitable:** windows (none) and detailing.

### The Entrance and Maple Creek Trail (Entrance.luau)

Like the Commons, a municipal customer.

- **Cleanup:** the trail is 8 wide and runs from x 32 to 580 on each side.
  - Make four sections of about 274 × 8 (west outer, west inner, east inner, east outer).
  - About 20 each. Each section has 1 or 2 of the 8 benches. Four slots.
- **Leaf blowing:** a trail stretch under the creek willows and the grove, about 148 × 8, about 160.
  Raycast check as above.
- **Pressure washing:** the bridge's two sidewalks, 6 × 34 each. About 70.
- **Mowing:**
  - The boulevard's 5 planted medians, 5 wide and about 340 long in all. About 400 cells, round 13
    oaks and their beds.
  - They're in the middle of the boulevard, so only if nothing drives there. That's T&L's to
    confirm.
- **Not suitable:** sweeping, windows and detailing.

### The Enterprise Center (EnterpriseCenter.luau)

It opens for Levels 14 to 20, so whether Level 11 players work its grounds first is Gameplay's and
Julie's call.

- **Interior sweep:** the marble atrium, 48 × 42, round the welcome desk, two lounges and four
  plants, and the lift lobby, 28 × 13.6. About 135.
- **Windows:** not suitable. Every bay is one pane from 2.0 to 21.0.
- **Leaf blowing:** half the forecourt (120 × 25), round the 8 maples in grates, the planters and
  the benches. About 200.
- **Pressure washing:** a side walk (17 × 74), or the forecourt. About 220.
- **Cleanup**, two or three places, each a separate slot:
  - the forecourt;
  - the two side walks;
  - the walk round the turning circle.
- **Not suitable:** mowing (no lawn) and detailing.

## 4. To check or decide before these are built

**Studio checks (World can do these in its next Studio turn, read-only):**
1. **The window panes.**
   - Run Windows' own pane test on each building listed. It checks names, facing, standing room
     and the 12-stud limit.
   - Send Gameplay the exact spot counts and the `Windows.BUILDINGS` paths.
   - Each path needs a `Door`, `Entrance`, `Portico` or `FrontDoor` under it, or "front" falls
     back to the model's pivot.
2. **The vans' `Vehicle` attribute.**
   - The Copper Spoon, Lakeside and Junction vans are clones of the game's van, and their builders
     don't set one.
   - If the source model has none, World adds it at a Studio turn (one attribute each), so the
     detailing job finds them.
3. **The covered vehicles.** Check whether the van court's roof (12) at the Copper Spoon and
   Junction's courier canopy block the raycasts onto the vans' tops.
4. **The leaf raycast under trees** (it starts at y 8), on the lake path and the trail.
5. **A survey of the Commons' clear lawns** for more mowing sections.

**Gameplay's calls:**
- Which business has a Level 11 customer. New customers need Julie's approval.
- Whether to raise `Windows.MAX_TOP` from 12 to about 14.5. That's a tuning change, not a new
  system. It would let these windows in:
  - Town Hall's;
  - Sawyer's south windows;
  - the Copper Spoon's kitchen windows.
- The leaves and washing pairing at each address, since they share areas and a lock.
- The Enterprise Center's level.

**T&L:** whether anything drives on the boulevard, before the medians are mowed.
