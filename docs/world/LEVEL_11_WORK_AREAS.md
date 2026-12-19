# Level 11 work areas: Commerce Park, the Commons and Westbridge's other finished properties

*World Development, for Gameplay, 2026-12-19, late.*

**What this is:**
- Gameplay leads the Westbridge Level 11 property audit. Julie: "Eight individual assignments are
  not sufficient for the size of Westbridge."
- This is World's part of it. It follows Gameplay's method
  ([WESTBRIDGE_LEVEL11_PROPERTY_AUDIT.md](../gameplay/WESTBRIDGE_LEVEL11_PROPERTY_AUDIT.md),
  section 1) and is laid out like Executive's
  [MOTOR_ROW_LEVEL11_JOB_AUDIT.md](MOTOR_ROW_LEVEL11_JOB_AUDIT.md).
- Every area is taken from the builders in `tools/westbridge-build/`, which Studio was built from.
- No Studio time was used, and nothing is added to the buildings: Gameplay places the markers and
  measures the times.
- Pay, XP and new customers stay Julie's.

**Covered here:**
- the eight Commerce Park businesses;
- the Commons: Town Hall, the bandstand and event lawn, the club plaza, the green and its walks;
- two other finished places: the Entrance with Maple Creek Trail, and the Enterprise Center.

**Not covered:** Bridge Square, the neighbourhood park and the corner shop are still greybox. The
Academy is T&L's.

**How to read the rows:**
- **Areas:** each area is x0..x1, z0..z1 at the height of its floor or ground. North is −z.
- **Workload:** the open area (floor, lawn or paving), panes for windows, and the trees and beds
  for leaves.
- **Keep out:** what to leave out of the area.
- **Conflicts:** drives, docks and turns that must stay clear. Either the area keeps off them, or
  the job pauses while a vehicle moves (Motor Row's rule).
- **★** marks the ones I'd pick first: a good size and clear of drives. The rest are extra,
  smaller, or have a drive conflict.
- **Markers:** every area here needs one, apart from the six existing jobs.

## Heights

| Place | Floors | Walks, forecourts, plazas | Roads, truck wells, aprons, lots, yards | Lawns |
|---|---|---|---|---|
| Commerce Park | 0.8 | 0.8 | 0.2 | about 0.1 (the ground is 0) |
| Town Hall | 2.6 | forecourt 0.8 | | 0.12 |
| The Commons | bandstand 2.6 | plaza 0.8; lake path 0.35; cycling loop 0.3; gravel ring 0.2 | | event lawn 0.12 |
| The trail | | trail 0.3; bridge sidewalks 0.8 | | |
| Enterprise Center | 0.8 (one level, step-free: floor, forecourt and walks) | 0.8 | | |

## Rules for the whole of Commerce Park

1. **Docks and the Service Road.**
   - Each warehouse has a truck well along its dock face. The west column is x −452..−412 and the
     east column x −388..−348, either side of the Service Road (x −412..−388, with its turning
     circle at the north end, z −856).
   - Delivery trucks back onto the docks there, including today's Level 11 deliveries.
   - A wash there pauses while a truck moves. Inside, every area keeps clear of the dock lanes: the
     13 or so inside each dock door.
2. **The car parks.**
   - The west lots (x −572..−556) are head-in stalls straight off the Loop (x −594..−572), the
     trucks' road. The east lots (x −234..−218) open onto their aisle (x −218..−205).
   - Cleanup works the stalls and walkways, never the Loop or the aisle.
3. **Staff stations.**
   - Keep out every counter's staff side and every `Station`: racking, machines, desks.
   - The `ServicePoint` boxes are invisible and don't block the dust layout, so they need a
     keep-out of their own.
4. **Van courts and lanes are drives:**
   - the Copper Spoon's van court;
   - Junction's courier lane, rear lane and truck court;
   - Lakeside's van apron;
   - Brightwater's van lane;
   - Sawyer's drive-through lane.

**Windows:** only ground-floor panes the job can reach are counted. Today it takes parts named
`Glass` or `TransomGlass` whose top is no more than 12 above where the player stands
(`Windows.MAX_TOP`). Doors (`DoorLeaf`, `DoorGlass`, `Leaf`) and `Transom` and `Fanlight` aren't
counted. The building path is the model under `Workspace.Westbridge`.

**Vehicles:** none of these properties has a Sedan or SUV standing. What stands there is fleet:
- a pickup and two box trucks, which carry `Vehicle`;
- three vans, which don't.

So vehicle washing here depends on Gameplay's check that the mechanic takes them. Those rows are
marked "if fleet".

## Summary

| Property | Customer today (their jobs) | Possible assignments | ★ first | Two players at once? |
|---|---|---|---|---|
| WB Produce (5) | Mr. Ortiz (MarketRestock, FrontageLeaves) | 7 + 1 existing | 3 | Yes: warehouse, front hall, glass and lot are apart |
| Harvest Foods (31) | Mrs. Becker (DryGoodsRun, KitchenSupply, StorefrontWindows; her address still reads "Keystone Foods") | 7 + 1 existing | 3 | Yes |
| The Copper Spoon (7) | Ms. Moretti (CateringDrop) | 9 (1 if fleet) | 5 | Yes: kitchen, front house and yard are apart |
| Sawyer Lumber (9) | Mr. Sawyer (HartwellRestock, YardCleanup) | 10 (1 if fleet) + 1 existing | 4 | Yes: store, warehouse, forecourt and yard |
| Junction Freight & Parcel (10) | Mr. Hayes (ShopParcels, WarehouseSweep) | 8 (1 if fleet) + 1 existing | 3 | Yes: hub, office glass, lanes |
| Star Laundry (6) | Mrs. Chen (GarmentCollection) | 9 | 5 | Yes: clean side against soiled side |
| Brightwater Linen (32) | Ms. Vasquez (LinenDelivery) | 7 | 3 | Yes |
| Lakeside Event Rentals (8) | Ms. Parker (EventSetup, on the Commons) | 11 (1 if fleet) | 6 | Yes: warehouse against showroom |
| Town Hall (2) | Mrs. Bennett (TownHallDocuments, TownHallLawn) | 6 + 1 existing | 4 | Yes: lobby against the hall and the lawn |
| The Commons (3, 4, the green) | none: Mrs. Bennett, as the town's, or a new customer | 17 | 14 | Yes: every section and place is apart |
| The Entrance and trail (1) | none: as the Commons | 7 (1 if nothing drives the boulevard) | 6 | Yes: four trail sections |
| The Enterprise Center (16) | none: a new manager, or Mrs. Bennett; and the level is to decide (it opens at 14–20) | 8 | 4 | Yes |

**Customers:**
- Every Commerce Park business already has its Level 11 customer, so it needs no new one.
- The Commons, the trail and the Center need a customer each, or Mrs. Bennett for all three.

**In all:** about 106 possible assignments, plus the 6 existing jobs on these properties. My ★ first
set is about 60. With Motor Row's 41, that's well past the 60 to 85 estimate. Gameplay picks.

## Commerce Park

### WB Produce: `Westbridge/CommercePark/Produce`

Mr. Ortiz. The building is x −552..−452, z −544..−468, with the front on Gateway Drive (south).

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①★ | Warehouse sweep A | the racked half, x −544..−481, z −544..−490, at 0.8 | 2 aisles of 15.6 × 63 (about 1,970) | the 3 rack runs | — |
| ② | Warehouse sweep B | the cross aisle and staging, x −481..−453, z −544..−490, at 0.8 | about 1,510 | forklift (−460, −516.5), pallet jack, the sorting tables, conveyor and scale (x −479..−467, z −498..−490), floor loads | the dock lanes x −466..−453, at the 4 docks z −536 / −523 / −510 / −497 |
| ③ | Front hall sweep | the order-pickup hall, x −528..−491, z −490..−469, at 0.8 | about 760 | the counter (x −525..−497) and its staff side; the offices west of x −528 | — |
| ④★ | Windows | south: 3 windows (x −538..−530, −526..−516, −503..−493; 2.8 to 9.4) and the corner curtain wall (x −552..−540, 0.8 to 10.4); west: the curtain wall's return (z −480..−468.6) and 1 window (z −489..−485) | about 430 of glass, so the 90-spot cap applies | the door leaves | the walkway on the west |
| ⑤★ | Pressure wash | the forecourt pavers, x −552..−452, z −468..−456, at 0.8 | 1,200 | the planters (x −539..−529, −526..−516) and the bed (x −482..−456) | Gateway Drive's sidewalk beyond. **The same area as FrontageLeaves** |
| ⑥ | Dock apron wash | the truck well, x −452..−412, z −544..−489, at 0.2 | about 2,200 | — | **trucks at the 4 docks** |
| ⑦ | Lot cleanup | the west lot's stalls, x −572..−556, z −550..−456, and the walkway (x −556..−552) | about 1,880 | the accessible stall's sign | **the Loop** |

- Existing: FrontageLeaves, on the forecourt (⑤'s area).
- Not suitable: mowing (mulch beds only) and vehicles (only the forklift and pallet jack).

### Harvest Foods: `Westbridge/CommercePark/KeystoneFoods`

Mrs. Becker. The building is x −552..−452, z −642..−566, with the entrance on the west (car park)
face.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①★ | Warehouse sweep A | the pick aisles, x −516..−480, z −637..−582, at 0.8 | 3 aisles of 13 × 36 (about 1,400) | the rack runs at z −624..−616 and −603..−595, and the outer two | — |
| ② | Warehouse sweep B | the cross aisle, x −480..−453, z −642..−566 | about 1,700 after the bays | the forklift bay, the fleet bay (z −583..−571), order assembly (x −516..−480, z −577..−572); the cold store (x −551..−521, z −641..−611) is not in this audit | the dock lanes x −466..−453, at the 4 docks z −634 / −621 / −608 / −595 |
| ③ | Front of house sweep | the tile floor, x −551..−521, z −596..−567 | about 870 | the will-call counter (x −549..−533 at z −591), the reception desk and chairs | — |
| ④★ | Leaf blowing | the south strip, x −552..−452, z −566..−556: the bike pad, the staff walk and the front beds | about 1,000; 2 maples (−505 and −470, at z −559.5); the beds at x −537..−521 and −517..−493; WB Produce's 3 maples just south | the bike racks | the walkway at x −552 (pile there and at x −455) |
| ⑤★ | Pressure wash | the back service strip: the walk (x −552..−452, z −646..−642), the bin pad (x −470..−452, z −650..−646) and the refrigeration yard (x −550..−526, z −653..−646) | about 690 | the two condensers, the dumpster | — |
| ⑥ | Dock apron wash | the truck well, x −452..−412, z −642..−587, at 0.2 | about 2,200 | — | **trucks at the 4 docks** |
| ⑦ | Lot cleanup | the west lot's stalls, x −572..−556, z −656..−556 | about 1,600 | — | **the Loop** |

- Existing: StorefrontWindows, on `.../KeystoneFoods/Shell/OfficeBlock`.
- Not suitable: mowing.
- Vehicles: not yet. The fleet bay inside is empty; a Harvest Foods truck could stand there later.

### The Copper Spoon: `Westbridge/CommercePark/CopperSpoon`

Ms. Moretti. The building is x −532..−452, z −732..−678: the front house in the west 24, the
kitchen hall east of it.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①★ | Kitchen sweep | the main kitchen, x −507.6..−464.2, z −715.9..−696.2, at 0.8 | about 860 | the ranges, prep tables, hoods' footprints and every `Station` | — |
| ② | Back of house sweep | storage (x −497.9..−468.2, z −695.9..−679.1), receiving (x −467.9..−453.1, the same z) and dispatch (x −463.9..−453.1, z −730.9..−716.2) | about 910 | the shelving, the pallet jack; the walk-in cooler and freezer | the four east service doors and their ramps |
| ③★ | Front of house sweep | the tasting room (x −531..−508.5, z −731..−712.2) and the lobby | about 710 | the tasting tables, the reception desk | — |
| ④★ | Windows | west (the car park side): 4 windows, 3.4 wide, from 2 to 11, at z −728, −720, −689 and −682; north (Commerce Way): 2 windows, 3 wide, at x −528.5 and −511.5 | 6 panes, about 176 of glass (about 78 spots) | the entrance and terrace doors | the walkway on the west |
| ⑤★ | Leaf blowing | the terrace (x −536..−500, z −747.5..−732), the entry walk (x −552..−536, z −707..−701) and the staff path (x −552..−502, z −668..−664) | about 890; 2 dogwoods (−540.5, −742) and (−497.5, −742.5); the herb garden's six raised beds; the herb strip | the pergola's posts, 3 dining sets, the pots | — |
| ⑥★ | Pressure wash | the service yard, x −476..−452, z −678..−660, at 0.2 | about 430 | the walled bin enclosure (x −470..−455, z −674..−662), dumpster, recycling, food-waste bin, oil drum | the service doors |
| ⑦ | Van court wash | the covered van court, x −452..−430, z −740..−696, at 0.2 (roof at 12) | about 970 | the van in stall 1 | **the vans' three stalls** |
| ⑧ | Lot cleanup | the west lot's stalls, x −572..−556, z −749..−656, and the bike pad (x −521..−511, z −675..−668) | about 1,560 | — | **the Loop** |
| ⑨ | Van wash (if fleet) | CateringVan, at (−441, −733.2) in stall 1 | one van | — | under the van court's roof: the top may not be reachable |

- Not suitable: mowing (no lawn).
- The kitchen's six north windows have their heads at 13.2, just over the limit.

### Sawyer Lumber & Building Supply: `Westbridge/CommercePark/SawyerLumber`

Mr. Sawyer. The store is x −516..−452, z −854..−810: the showroom west of x −482, the warehouse
east of it. The timber shed and the yard are north.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①★ | Warehouse sweep | x −481.5..−453, z −853..−811, at 0.8 | about 850 after clutter | rack 1 (x −481.5..−477.5, z −829..−811), the pickup cage (z −846..−834), the drywall stack (x −476.9..−473.6, z −850.6..−842.4), the forklift bay, the parcel shelf | the staging lanes at docks z −823 and −837 (x −465.4..−453) |
| ②★ | Store sweep | the showroom, x −515..−482.5, z −848..−811 | about 850 after clutter | 3 gondolas (x −507.4, −500 and −492.6, z −844..−825), the plumbing wall bays, the contractor counter (z −846..−830), the rental counter (z −821.6..−813), 2 checkouts (x −499.4, −495.2) | — |
| ③ | Timber shed sweep | the open shed, x −564..−520, z −880..−844, at 0.2, between its lumber racks | about 640 | the racks | the yard forklift |
| ④★ | Leaf blowing | the forecourt pavers, x −528..−452, z −810..−791, at 0.8 | about 1,440; 2 maples (−522, −797) and (−540, −796), 2 porch planters | the planters | — |
| ⑤ | Pressure wash | the car park, x −572..−528, z −844..−802, at 0.2 (8 stalls) | about 1,850 | the accessible signs | where cars turn into the stalls |
| ⑥ | Dock apron wash | the truck well, x −452..−412, z −844..−816, at 0.2 | about 1,120 | the box truck at dock 2 | **trucks at docks z −823 and −837** |
| ⑦ | Mowing | the frontage lawn, x −572..−528, z −801.4..−791, and the verge, x −432..−417, z −880..−870 | about 610 | the boxwoods | — |
| ⑧★ | Car park cleanup | the car park, as ⑤ | about 1,850 | — | as ⑤ |
| ⑨ | Yard cleanup | the outdoor yard (x −520..−432, z −880..−870) and the staff lot (x −452..−412, z −816..−791) | about 1,880 | the yard stock, the bin pad's cedar screen | the yard forklift |
| ⑩ | Pickup wash (if fleet) | the Sawyer pickup (`Vehicle` "Standard pickup") in the lane, its rear at x −536.5, with its utility trailer | one pickup | — | **the lane** |

- Existing: YardCleanup ("Sawyer Lumber yard"), the lane at x −572..−417, z −870..−854.
- Windows: not suitable. The south windows' heads are at 15 (14.2 above the forecourt), and the
  entrance glass is named `Leaf` and `Transom`.

### Junction Freight & Parcel: `Westbridge/CommercePark/JunctionFreight`

Mr. Hayes. The hub is x −292..−226, z −860..−800. The office is in its south-east corner, x −258..−226,
z −822..−800.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ① | Hub sweep, south | x −291..−258, z −822..−801, at 0.8 (south of WarehouseSweep's area) | about 690 | the forklift bay (x −273..−260.5, z −811..−804.1), the staging and receiving bays | **the dock aisle**, x −285..−271, the full depth |
| ②★ | Windows | the office's south curtain wall (1.0 to 10.2): 1 panel at x −253..−248 and 4 between x −242 and −226; its east face: 1 panel at z −815..−813 and 3 between z −809.4 and −800; the drivers' window (x −286.2..−283.4) | 10 panes, about 310 of glass, so the 90-spot cap applies | the entrance's sliding leaves; the frosted and spandrel panels | the courier lane on the east |
| ③ | Leaf blowing | the forecourt pavers, x −292..−226, z −800..−791, at 0.8 | about 590; the maple in its tree pit (−259.5, −794.6); the hedge's 4 trees along z −793.1, x −366..−293 | the parcel lockers, the bike hoops | — |
| ④★ | Dock apron wash | the truck well, x −332..−292, z −860..−795, at 0.2 | about 2,600 (half: z −860..−828) | the day cab and pup at dock 1, the box truck at dock 3 | **trucks at the 4 docks** |
| ⑤★ | Rear lane cleanup | x −388..−207, z −878..−860, at 0.2 | about 3,260 | the hedge (z −879) and its 6 trees | **the rear lane** (vans and trucks) |
| ⑥ | Courier lane cleanup | x −226..−207, z −860..−791 | about 1,310 | stands A, B and C | **the courier vans** |
| ⑦ | Truck court cleanup | x −388..−332, z −860..−806 | about 3,020 | — | **trucks turning** |
| ⑧ | Van wash (if fleet) | the van at stand A (x about −221, tail at z −840.1); also the box truck at dock 3 | one van | — | under the courier canopy (13 high, x −226..−215.5): the top may not be reachable |

- Existing: WarehouseSweep, x −291..−227, z −859..−822.
- Not suitable: interior sweeping (the lobby is about 21 × 5) and mowing.

### Star Laundry: `Westbridge/CommercePark/StarLaundry`

Mrs. Chen. The plant is x −348..−248, z −530..−478. The office is in the east 20, and the front is
on Gateway Drive.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①★ | Plant sweep, clean side | x −347..−268, z −510..−479, at 0.8 | about 1,200 after the machines | 4 washers, 5 dryers, the ironer (x −330..−306), the fold and pack tables, the wrapper, the carts, the forklift (−340.55, −497.5); the builder's walking-room survey (Laundry.luau, lines 959 to 1038) gives the aisles | — |
| ② | Plant sweep, soiled side | x −347..−290, z −530..−510 | about 700 | the soiled carts and sorting; the boiler room (x −290..−268) is staff-only | the transfer doors |
| ③ | Office sweep | x −268..−249, z −510..−479 | about 590 | the drop-off counter | — |
| ④★ | Windows | south: the office window (x −266.3..−259.7); north: 1 (x −256.3..−249.9); east: 4 (z −527.6..−521.4 and three 7.4 wide), all from 3.2 to 8.8 | 6 windows, about 230 of glass, so the 90-spot cap applies | the entrance (`DoorGlass`); the hall's 7 tall south windows (head 17.2) don't count | — |
| ⑤★ | Leaf blowing | the front garden, x −348..−246, z −478..−456: the lawn, the plaza (x −268..−246, z −478..−470) and the walks | about 2,240; 4 birches (−332, −310 and −288 at z −466; −263, −464); the front bed (x −340..−270, 4.4 deep) | the bench, the bike hoops, the monument (x −248..−238, z −463..−460) | Gateway Drive's sidewalk |
| ⑥★ | Pressure wash | the transfer yard, x −348..−300, z −544..−530, and the bin pad (x −298..−286, z −541..−530), at 0.2 | about 800 | the dumpster | the carts' route to the docks |
| ⑦ | Dock apron wash | the truck well, x −387..−348, z −527..−481 | about 1,790 | — | **trucks at the 3 docks** |
| ⑧★ | Mowing | the front lawn, x −342..−270, z −473.6..−456 (ground grass, no lawn part) | about 1,270 | the 3 birches, the bed's edge, the staff walk (x −347..−342) | — |
| ⑨ | Lot cleanup | the east lot's stalls, x −234..−218, z −550..−456 | about 1,500 | — | **the east aisle** |

- Not suitable: vehicles.

### Brightwater Linen: `Westbridge/CommercePark/BrightwaterLinen`

Ms. Vasquez. The hall is x −348..−256, z −630..−576. The front block is in the east 16, with the
loading court under the arch on the west.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①★ | Hall sweep A | the rack aisles, x −309..−282, z −630..−576, at 0.8 | 2 aisles of 13 × 27 (about 700) | the rack runs | — |
| ② | Hall sweep B | the cross aisle (x −321..−309) and the dispatch lanes | about 900 | the soiled room (x −336..−321, z −629..−609), the pack tables, the forklift (−314.75, −627) | the loading court (x −348..−337) |
| ③★ | Windows | east: the curtain wall (z −612..−594, from 0.8 to 10.2), less the door (z −605..−601), and 2 ribbon windows (z −627..−616 and −590..−579, from 3.0 to 8.6) | about 6 panes, about 255 of glass, so the 90-spot cap applies | the door leaves; the tall slot windows don't count | the plaza |
| ④ | Leaf blowing | the plaza (x −256..−238, z −612..−594), its beds, and the south mulch strip (x −296..−262, z −570..−560) | about 650; 2 maples on the plaza (−246, −621) and (−246, −585), 2 on the south strip | the beds | — |
| ⑤★ | Pressure wash | the van lane, x −348..−300, z −576..−544, at 0.2 | about 1,540 | — | **the fleet vans** (wash one half at a time) |
| ⑥ | Dock apron wash | the truck well, x −376..−337, at docks z −616, −603 and −590 | about 1,800 | — | **trucks** |
| ⑦ | Lot and rear cleanup | the east lot's stalls (x −234..−218, z −656..−556), the rear walk (z −634..−630) and the bin pad (x −330..−316, z −640..−634) | about 2,000 | — | **the east aisle** |

- Not suitable: the lobby sweep (about 15 × 18), mowing and vehicles.

### Lakeside Event Rentals: `Westbridge/CommercePark/LakesideEventRentals`

Ms. Parker. The plot is x −348..−238, z −749..−656: the warehouse x −348..−284, the showroom block
x −284..−246. The front is north, on the forecourt.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①★ | Warehouse sweep A | the main aisle between the crate and tent racks, x −330..−317, z −727..−665, with the main walkway (z −700..−698.6), at 0.8 | about 900 | the chair stacks, the carts | — |
| ② | Warehouse sweep B | the staging lanes and van bay, x −347..−335, z −727..−665 | about 740 | the wash bay (x −334..−314, z −686..−665), tent care, repairs, the forklift bay (x −297..−286, z −692..−681) | the van door and the staging lanes |
| ③★ | Showroom sweep | the oak floor, x −284..−247, z −727..−677 | about 1,100 after the displays | the displays, the reception desk, the consultation desks, the will-call counter | — |
| ④★ | Windows | north (the storefront): x −283..−269.3 and −262.7..−247, from 0.8 to 10; east: z −727..−724 and −718..−712 (from 0.8 to 10) and z −684..−679 (3.5 to 8); south: x −256..−250 (3.5 to 8) | about 400 of glass, so the 90-spot cap applies; a real storefront, like Harvest Foods' | the entrance leaves | the forecourt |
| ⑤★ | Leaf blowing | the forecourt pavers, x −284..−238, z −749..−728, at 0.8 | about 970; 2 maples (−285.5, −737) and (−242.6, −670); the bed (x −248.5..−240.5, z −739..−731) | the bed | — |
| ⑥★ | Pressure wash | the van apron, x −388..−348, z −749..−709, at 0.2 | about 1,600 | LakesideVan at about (−360, −718) | **the van to and from its door** |
| ⑦ | Dock apron wash | the truck well, x −388..−348, z −709..−663 | about 1,840 | the box truck at dock 3 | **trucks at the 3 docks** |
| ⑧★ | Mowing | the tent-yard lawn, x −348..−284, z −749..−730, and the side lawn, x −246..−238, z −728..−676 | about 1,630 | the tents on show (the yard x −346..−290, z −747..−730), the hedge (z −657.4) | — |
| ⑨ | Staff yard cleanup | the staff yard (x −284..−240, z −676..−656) and the rear strip (x −348..−284, z −664..−656) | about 1,390 | the dumpster (x −276.5..−270.5, z −663..−659) | — |
| ⑩ | Lot cleanup | the east lot's stalls, x −234..−218, z −749..−656 | about 1,490 | — | **the east aisle** |
| ⑪ | Truck or van wash (if fleet) | the box truck at dock 3 (`Vehicle` "26-ft box truck", Lakeside livery), or LakesideVan (no `Vehicle` yet) | one vehicle | — | the van door |

- Existing: Ms. Parker's EventSetup is on the Commons event lawn.

## The Commons

### Town Hall: `Westbridge/Commons/TownHall`

Mrs. Bennett. The hall is x −185..−100, z −506..−470, floor at 2.6. Partitions at x −160 and −125
make three rooms.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①★ | Lobby sweep | x −160..−125, z −505..−471, at 2.6 | about 1,190 | the reception counter (12 × 2.4), 2 benches, the directory | the doors |
| ②★ | Municipal hall sweep | x −125..−101, z −505..−471 | about 820 | the 20-long counter with its glass screens, 5 benches | — |
| ③ | Records room sweep | x −184..−160, z −505..−471 | about 500 between the shelves | the two 22.5-long shelves, the 8-long counter | TownHallDocuments' counter |
| ④★ | Leaf blowing | the brick forecourt (x −186.5..−98.5, z −470..−456, at 0.8) and the walk | about 1,350; the lawn's oak (−76, −490) and blossom (−54, −470); 2 front beds of boxwood and hydrangea, 2 dogwood beds by the walk | the flagpole base (−168.5, −460.5), 2 corner lamps | Gateway Drive's sidewalk |
| ⑤ | Pressure wash | the portico deck (30.8 × 7, at 2.6), the ramp (18 × 5.4) and its landing (8 × 10) | about 380 | the columns, the ramp's rails | the doors |
| ⑥★ | Grounds cleanup | the forecourt, the walk to the lake path, the back stoop | about 1,450 | the flagpole, the lamps | keep it off the lawn while it's mowed |

- Existing: TownHallLawn (x −97.5..−38, z −506..−457) and TownHallDocuments.
- Windows: not suitable as built.
  - The 20 ground-floor windows (8 front, 8 back, 2 at each end) have their heads at 15.0: 14.2
    above the forecourt, over the 12 limit.
  - Five front ones stand behind raised beds 4.2 deep.

### The bandstand and event lawn (site 3)

The event lawn is x 42..178, z −658..−526, top 0.12, inside a 4-wide gravel ring at 0.2. The
bandstand is at (110, −634): an octagon 25 across, with its steps to z −615.5. Ms. Parker's event
layout lays chairs over x 97..123, z −612..−599 and tables at z −594.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①–⑥★ | Mowing, 6 sections | the lawn in 2 columns (x 42..110, 110..178) by 4 rows (z −658..−625, −625..−592, −592..−559, −559..−526); the 6 sections outside the row z −625..−592 | about 2,240 each (about 560 cells, near Town Hall's lawn) | the bandstand and its steps and beds (x 97.5..122.5, z −646.5..−615.5), in the two north sections | — |
| (with EventSetup) | Mowing, the 2 sections at z −625..−592 | the same | about 2,240 each | as above | **the event layout.** Give these EventSetup's property ("Westbridge Commons event lawn") so they're never mowed during an event |
| ⑦ | Bandstand sweep | the octagon's floor, at 2.6 | about 490 | the railings | — |
| ⑧ | Lawn and gravel cleanup | the gravel ring (4 wide, about 570 long), and the lawn at a low coverage | about 2,280 of gravel | the bandstand | not during an event |

### The club plaza (site 4)

The Pavers plaza is x 30..190, z −505..−456, at 0.8.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ⑨★ | Leaf blowing | the plaza's east half, x 110..190 | about 3,920; 4 trees in raised planters (2 oak, 2 maple), 2 dogwoods, the centre bed | the planters, 6 benches, the drinking fountain (139, −463), the notice board (139, −497), 12 bike racks, 8 power posts | — |
| ⑩★ | Pressure wash | the plaza's west half, x 30..110 (about 30 × 30 at a time) | about 3,920 | the club pavilion (30 × 16), the start and finish arch at x 62 | the PlazaWalk to the loop |
| ⑪ | Pavilion sweep | the club pavilion, 30 × 16, at 0.8 | about 480 | 2 picnic tables | — |
| ⑫★, ⑬★ | Plaza cleanup, west and east halves | x 30..110 and 110..190 | about 3,920 each | as ⑨ and ⑩ | — |

### The green and its walks

The lake is x −175..−45, z −655..−540. The lake path runs 6 wide round it at 0.35. The cycling loop
(6 wide, at 0.3) runs round the whole Commons, its south side at z −518..−512.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ⑭★, ⑮★ | Mowing, the south green, in 2 sections either side of the Town Hall walk (x −142.5) | x −175..−145 and −140..−45, z −533..−519 | about 420 and 1,330 | 5 trees (x −180 to −62, at z −524 to −528), the benches | the cycling loop just south |
| ⑯★ | Lake path cleanup | the path's ring, 6 out from the lake's edge, as 4 rectangles | about 2,900 | 4 benches, the timber deck (10 × 22), the bollards | — |
| ⑰★ | Lake path leaves | the path's south and east sides | about 1,200; the 5 trees by Town Hall, the birch at the north-east corner, 3 willows on the shore | the benches, the deck | — |

- The cycling loop itself is left out, because cyclists use it.

## Other finished properties

### The Entrance and Maple Creek Trail (site 1, Entrance.luau)

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①–④★ | Trail cleanup, 4 sections | the trail (z −335..−327, at 0.3): x −580..−306, −306..−32, 32..306 and 306..580 | about 2,190 each | the 8 benches (x ±70, ±190, ±330, ±470) and their flowers, the bollards | cyclists (the trail is shared) |
| ⑤★ | Trail leaves | a stretch under the creek willows and the grove, for example x 32..180 | about 1,180; 11 willows and 43 grove trees along the creek | the benches | cyclists |
| ⑥★ | Bridge wash | the bridge's two sidewalks, x ±24..±30, z −374..−340, at 0.8 | about 410 | the 6 bronze lamps, the 4 plaques | the boulevard's traffic lane beside them |
| ⑦ | Median mowing (if nothing drives) | the boulevard's 5 planted medians, 5 wide, about 340 long in all | about 1,700 | 13 oaks with boxwood and salvia | **the boulevard**: only if T&L confirms nothing drives there |

### The Enterprise Center (site 16): `Westbridge/Downtown/EnterpriseCenter`

The podium is x −55..55, z −1305..−1240. Everything is at 0.8.

| # | Work | Area | Workload | Keep out | Conflicts |
|---|---|---|---|---|---|
| ①★ | Atrium sweep | the marble atrium (x −24..24, z −1290..−1248), the vestibule (x −14..14, to z −1241) and the lift lobby (x −14..14, z −1304..−1290.4) | about 2,400 | the welcome desk (16 × 3), 2 lounges (4 sofas, rugs), 4 plants; the vestibule's 2 mats | the entrance doors |
| ②, ③ | Wing sweeps, west and east | the carpeted wings, x −54..−24 and 24..54 (three rooms each, through 10-wide openings) | about 1,200 each | the classroom's 12 desks and chairs, the counters, the meeting table and 8 chairs, the 2 glass booths, 3 desks with 9 chairs | staff stations |
| ④★ | Leaf blowing | the forecourt's west half, x −60..−2.5, z −1240..−1215 | about 1,440; 4 of the 8 maples in grates; the west planter (16 × 4, boxwood and grass) | the benches, the bike hoops, the lamp | the kerb ramp, the drop-off bays |
| ⑤★ | Pressure wash | a side walk, x −72..−55 or 55..72, z −1314..−1240 | about 1,260 | 2 tree pits each | North Avenue's sidewalk at the end |
| ⑥★ | Forecourt cleanup | the forecourt, x −60..60, z −1240..−1215 | about 3,000 | as ④ | the drop-off bays |
| ⑦ | Walks cleanup | both side walks and the back walks (90 × 4, 20 × 9) | about 3,040 | the tree pits | the back doors |
| ⑧ | Circle walk cleanup | the walk round the turning circle (6 wide, outside the kerb at radius 28) | about 1,170 | the island (its monument and beds) | **the circle and the lay-by** |

- Windows: not suitable. Every bay is one pane from 2.0 to 21.0.
- Not suitable: mowing (no lawn) and vehicles.

## For Gameplay's report

1. **Mechanics:** all seven existing ones. No new mechanic is needed.
   - Vehicle washing here is fleet only: a pickup, two box trucks and three vans. Its rows depend
     on whether the mechanic takes them.
2. **Customers:**
   - Commerce Park's 8 and Town Hall already have theirs: Mr. Ortiz, Mrs. Becker, Ms. Moretti,
     Mr. Sawyer, Mr. Hayes, Mrs. Chen, Ms. Vasquez, Ms. Parker and Mrs. Bennett.
   - The Commons, the trail and the Enterprise Center need a customer each, or Mrs. Bennett for
     all three.
3. **Markers:** every row above apart from the 6 existing jobs.
4. **Biggest jobs:**
   - the Commons' 6 to 8 mowing sections;
   - the 4 trail sections;
   - Sawyer's store and warehouse;
   - Harvest Foods' and WB Produce's warehouses;
   - Star Laundry's front lawn;
   - Lakeside's lawns.
5. **Separate at once:** nearly every property has three or more areas far enough apart. The
   Commons has 14 ★ areas on its own.
6. **Window rule:**
   - Town Hall's 20 windows, Sawyer's south windows and the Copper Spoon's kitchen windows are
     just over the 12-stud limit.
   - If Gameplay raised `Windows.MAX_TOP` to about 14.5, they would count. That's a tuning call,
     not a new mechanic.
   - The Enterprise Center's single-pane bays (to 21) wouldn't count either way.
7. **Studio check before building:** walk each area with a character, keeping clear of:
   - the docks and the Service Road;
   - the Loop and the east aisle;
   - the van courts and lanes;
   - the event layout;
   - the cycling loop;
   - the boulevard.
8. **The builders are World's.** If an area needs a marker part on a building, it goes through
   World, or into Gameplay's own marker folder without touching the building.
