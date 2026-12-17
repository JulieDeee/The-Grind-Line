# Westbridge Greybox (Milestone 12.2)

**State: APPROVED 2026-12-15** (layout and design). You approved:
- the overall layout and district locations;
- Gateway Drive's move to Westbridge's south edge;
- the Enterprise Center at the head of the boulevard;
- Bridge Square beside Restaurant row;
- Commons Lake and the cycling loop (the Commons Loop);
- the six relocated tree-line trees;
- all the proposed street and place names;
- the size: 1,200 × 940 studs.

**The 35-site inventory (section 4) is approved (2026-12-15):** each building is reviewed again in
its own construction phase.
- **Revised 2026-12-15 for Milestone 12.3 (approved):** Commerce Park's eight businesses (sites 5–10,
  31 and 32; see [MILESTONE_12_3_PLAN.md](MILESTONE_12_3_PLAN.md)).
- **Kept as future businesses** on new Downtown sites 33–35: the clothing wholesaler, bicycle parts
  supplier and printing company, which keep their Maplewood connections. Their exact positions are
  proposed and settled in their construction phases.
- **36 sites in all.** The greybox labels in Grind Line Test still show the old Commerce Park names
  until that area is built.
- **Added 2026-12-16: site 36,** the Transportation & Logistics Academy, on the strip between
  Westbridge Loop and the world's edge ([TRANSPORT_ACADEMY_PLAN.md](TRANSPORT_ACADEMY_PLAN.md)).
  Commerce Park now runs west to the world's edge. The greybox has no block for it, and its
  boundary kerb at x −600 moves when the academy is built. **Site 16a**, the training annex
  reserved beside the Enterprise Center, is released.

**Still open:**
- **Phone performance:** stays open until real phone measurements are recorded (section 9).
- **Streaming test** (authorized 2026-12-15, Grind Line Test only):
  [WESTBRIDGE_STREAMING_TEST.md](WESTBRIDGE_STREAMING_TEST.md).

**Rules followed:**
- built only in Grind Line Test; the stable Maplewood baseline (production version 527, tag
  `maplewood-baseline-2026-12-15`) and the live game are untouched, and nothing was published;
- simple volumes and labels only: no architecture, textures, furniture or decoration;
- every Maplewood building, lot, tree, flower bed, shadow and light is unchanged (see "What changed
  at Maplewood's edge" for the only edits outside Westbridge).

**Builder:** [tools/westbridge-greybox/Build.luau](../../tools/westbridge-greybox/Build.luau). It
runs only in Grind Line Test (it checks the place first), puts everything in
`Workspace.WestbridgeGreybox`, keeps anything it replaces in `ServerStorage.GreyboxReplaced`, and can
be re-run to rebuild.

## 1. Pictures

| # | Picture | What it shows |
|---|---|---|
| 5 | [5-greybox-aerial.svg](westbridge/5-greybox-aerial.svg) | The whole greybox from above, rendered from the saved test place, with site numbers and street names |
| 6 | [6-greybox-aerial-plain.svg](westbridge/6-greybox-aerial-plain.svg) | The same view with no labels: exactly what's built |
| — | `captures/m12_greybox/` (on your PC, not in git) | Street-level screenshots from Studio |

## 2. What's built

| Part | In the greybox |
|---|---|
| **Ground** | Flat grass at height 0, extended north to z −1,440 (x −700 to 700) |
| **Maple Creek** | 30 wide (z −372 to −342), sunk 3 studs, x −700 to 700 |
| **Westbridge Bridge** (site 1) | Level with the road, 60 × 46, with railings. Walking and riding stay flat |
| **The entrance** | The boulevard leaves Maplewood where Maple Ave meets the north edge. Six tree-line trees that stood in the road were moved to flank the entrance (see section 6) |
| **Westbridge Boulevard** | 48 of asphalt: two 4-stud bike lanes, a 6-stud planted median, 6-stud sidewalks. From Maplewood's edge to the Enterprise Center forecourt (about 975 studs) |
| **Cross streets** | Gateway Drive (z −440), Commerce Way (z −770), Market Street (z −1,040), North Avenue (z −1,330). Each 22 of asphalt with two 4-stud bike lanes and 5-stud sidewalks; x −588 to 588 |
| **Westbridge Loop** | 16-stud service road on the west and east edges (x ±580), for trucks and vans |
| **Commerce Park Service Road** | 16-stud road between the warehouses (x −400), lined with loading aprons |
| **Maple Creek Trail** | 8-stud bike and walking path beside the creek (z −325) |
| **Residential streets** | Willow Crescent (a curving loop off Market Street) and Linden Court (a short lane between the courtyards) |
| **District boundaries** | Each district has a tinted ground plate and a large floating name; Westbridge's edge has a purple kerb line |
| **Sites** | All 30 numbered, each with a floating label (number, name, purpose). Colours: Commons green, Commerce Park orange, Motor Row red, Downtown blue, Business District teal, Residential yellow |
| **Edges** | Invisible walls around the new land (x ±700, z −1,440) so nobody falls off |
| **Distant skyline** | Moved 900 studs north (behind Westbridge), as approved |

**Size:** 304 parts and 53 floating labels, all in one folder.

## 3. The requested features

| Request | How the greybox does it |
|---|---|
| **Bridge Square** with pedestrian space and outdoor dining | Site 15: a 158 × 112 paved square, east of the boulevard just south of Market Street, with a central fountain, a spot for a monument, and two dining terraces (18 tables) in front of **Restaurant row** (site 17), which faces the square. No cars cross it |
| **Westbridge Commons**: room for cycling, recreation and events, and a lake | The Commons is now one uninterrupted 400 × 240 green: Gateway Drive moved to its south edge. **Commons Lake** (130 × 115) is west of the boulevard, below Town Hall. East of the boulevard: a 145 × 145 **event lawn** with a bandstand, and the **club plaza** (Bicycle Club and Running Club start). The **Commons Loop**, a 6-stud cycling and running path about 1,070 studs round, circles the whole green |
| **Organic residential streets**, courtyards, distinct property types | **Willow Crescent** curves round a neighbourhood park. Three property types: **townhomes** (two rows facing a shared courtyard), **apartments** (two blocks around a courtyard, with residents' parking) and **small detached homes** (nine, around the outside of the crescent) |
| **Commerce Park**: loading areas, service roads, parking | Warehouses face a central **service road**; each has a concrete **loading apron** with marked dock doors on the service road side, and a **car park** on the outer side. Trucks reach the docks from Gateway Drive, Commerce Way or the Westbridge Loop without entering Downtown |
| **Enterprise Center** as a landmark | Moved to the head of the boulevard (site 16): the boulevard ends at its forecourt, so you see it straight ahead from the moment you cross the bridge. The tallest building (150, spire to 190) |
| Homes ready for **premium Home Design Kits** | Each property type uses **one fixed floor plan**: townhome **TH-1** (20 × 22), apartments **AP-1** and **AP-2**, small home **SH-1** (26 × 22, mirrored where needed). A kit is designed once per plan and fits every home of that type (section 5) |

## 4. Building inventory

Sizes are the greybox volumes in studs (width × depth × height). Levels follow the proposed
roadmap (levels 11–20); pay, XP, prices and job details still need your approval separately.

| # | Building | District | Business type | Gameplay function | Levels | Size (W × D × H) | Outdoor space |
|---|---|---|---|---|---|---|---|
| 1 | Westbridge Bridge and district sign | Greenbelt | Landmark | The entrance; Maple Creek Trail passes beside it | 11 (access) | deck 60 × 46 | creek, greenbelt |
| 2 | Town Hall and municipal offices | Commons | Civic | Mr. Collins's municipal documents; business permits later | 11, 15 | 85 × 45 × 34 | front steps, lake |
| 3 | Bandstand and event lawn | Commons | Civic / events | Community events, decorations, tables and chairs, markets | 11–12 | bandstand 25 × 25 × 10 | lawn 145 × 145 |
| 4 | Club plaza | Commons | Recreation | Bicycle Club (backlog) and Running Club start; Commons Loop | any | pavilion 70 × 40 × 3 | plaza 150 × 49 |
| 5 | Produce distribution | Commerce Park (west) | Wholesale | Maple Market (Mr. Russo) restocks, cold-room work; **first commercial benchmark** | 11+ | 100 × 70 × 28, 4 docks | dock apron, pickup area, car park |
| 31 | Wholesale food distribution | Commerce Park (west) | Wholesale | Dry goods for Maple Market, kitchen supply for Catering | 11+ | 100 × 70 × 28, 4 docks | dock apron, car park |
| 7 | Catering company | Commerce Park (west) | Food service | Event catering drops (Town Hall, bandstand) | 11+ | 70 × 50 × 22, 2 docks + van bay | van bay, car park |
| 9 | Building supplies | Commerce Park (west) | Trade supplier | Hartwell Hardware (Mr. Wilson) restocks, yard work | 11+ | store 80 × 45 × 24 + yard 60 × 40, 2 docks | covered lumber yard |
| 6 | Commercial laundry | Commerce Park (east) | Service | Threads (Miss Harper) garment collection, fold and sort | 11+ | 110 × 60 × 26, 3 docks | dock apron, car park |
| 32 | Linen supply | Commerce Park (east) | Service | Fresh linen for the Community Center, later the hotel | 11+ | 100 × 60 × 26, 3 docks | dock apron, car park |
| 8 | Event equipment rental | Commerce Park (east) | Rental | Event setup on the lawn and at Town Hall (Mr. Collins) | 11+ | 110 × 60 × 28, 3 docks | dock apron, showroom front |
| 10 | Commercial logistics and warehousing | Commerce Park (east) | Logistics | Parcel sorting, Spoke & Pedal (Mr. Cooper) parcels | 11+ | 150 × 54 × 32, 6 + 2 docks | truck court, car park |
| 11 | Car dealership | Motor Row | Retail (vehicles) | Personal vehicles (prices need approval) | 11+ | 85 × 50 × 18 | display lot 90 × 140 |
| 12 | Commercial vehicle dealer | Motor Row | Retail (vehicles) | Cargo vans; more capacity | 13, 18 | 90 × 55 × 20 | van lot 65 × 140 |
| 13 | Auto service and detailing | Motor Row | Service | Detailing gigs (luxury detailing grows in Brookhaven) | 12 | 105 × 65 × 16 | service yard 175 × 72 |
| 14 | Fuel station and car wash | Motor Row | Service | Scenery and small jobs | 12 | kiosk 50 × 30 × 8, canopy 80 × 40 | forecourt 155 × 137 |
| 15 | Bridge Square | Downtown | Public square | Social hub, outdoor dining, events | any | 158 × 112 | fountain, 18 tables |
| 16 | Westbridge Enterprise Center | Downtown | Career and training | Career guidance and training; business milestone | 14, 20 | 110 × 65 × 150 (spire 190) | forecourt 120 × 25 |
| 17 | Restaurant row | Downtown | Food and drink | Restaurant deliveries and cleaning | 12 | 150 × 43 × 24 | dining terraces on the square |
| 18 | Shops and the bank branch | Downtown | Retail / Bank | Retail, the Bank in Westbridge | 11+ | 145 × 57 × 22 | street frontage |
| 19 | Office towers (west) | Downtown | Offices | Cleaning, multi-stop and recurring contracts; the new skyline | 12, 17, 19 | 125 × 80 × 120 | — |
| 20 | Office towers (east) | Downtown | Offices | As 19 | 12, 17, 19 | 125 × 80 × 130 | — |
| 21 | Hotel and event venue | Downtown | Hospitality | Event setup, deliveries | 12, 17 | 125 × 70 × 70 | — |
| 22 | Small business premises | Business District | Business units | Where a player starts a business; six 30-stud units | 15, 16 | 180 × 40 × 14 | car park 180 × 65 |
| 23 | Office buildings | Business District | Offices | Commercial cleaning contracts | 12, 19 | 155 × 90 × 60 | — |
| 24 | Business park | Business District | Business units | Growing businesses, first hire | 16, 18 | 180 × 60 × 22 | parking court 180 × 100 |
| 25 | Business services | Business District | Services | Registrar, business bank, co-working | 15 | 155 × 70 × 40 | — |
| 26 | Corporate campus | Business District | Offices | Multi-stop and recurring contracts; milestone client | 17, 19, 20 | 260 × 65 × 50 | campus lawn |
| 27 | Townhomes | Residential | Homes (TH-1) | Homes to buy or rent; premium-kit ready | to be decided | 2 rows of 8, each home 20 × 22 × 24 | shared courtyard 160 × 56 |
| 28 | Apartments | Residential | Homes (AP-1, AP-2) | Homes to rent; premium-kit ready | to be decided | 88 × 37 × 48 and 85 × 42 × 48 | courtyard, residents' parking |
| 29 | Small homes | Residential | Homes (SH-1) | Detached homes; premium-kit ready | to be decided | 9 homes, each 26 × 22 × 18 | own garden around each |
| 30 | Neighbourhood park and corner shop | Residential | Park / shop | Everyday life, small jobs, lawn care | 11+ | shop 30 × 25 × 14 | park 170 × 130 |
| 33 | Clothing wholesaler (relocated, kept) | Downtown, west of Market Street (infill block at −118, −950) | Wholesale | Threads (Miss Harper) stock; a future business | 12+ (proposed) | block 145 × 149 | loading bay off the side street |
| 34 | Bicycle parts supplier (relocated, kept) | Downtown, east of Market Street (infill block at 118, −818) | Wholesale | Spoke & Pedal (Mr. Cooper) parts; near the Commons cycling loop | 12+ (proposed) | block 145 × 64 | loading bay, bike racks |
| 35 | Printing company and sign shop (relocated, kept) | Downtown, west of Market Street (infill block at −118, −823) | Supplier | Community Center flyers and print; signs for new businesses | 12+ (proposed) | block 145 × 74 | loading bay |
| 36 | Transportation & Logistics Academy (added 2026-12-16) | Commerce Park, west of the Loop (x −698..−594, z −876..−460) | Training | Forklift course and commercial driving (Class A and B); no new gameplay yet | later (proposed) | academy and training warehouse 48 × 96 | yard 97 × 330: docks, skills pad, inspection bay, fleet shed |

Unnumbered **infill** blocks (light grey) line Downtown's streets so they read as streets. Nothing is
planned in them yet; they're spare sites for later.

## 5. Homes and premium Home Design Kits

- Each property type has **one floor plan**, so one kit fits every home of that type:
  - **TH-1** townhome: 20 × 22, two floors (16 homes);
  - **AP-1** and **AP-2** apartments: one plan for each block's flats;
  - **SH-1** small home: 26 × 22 (9 homes, some mirrored; a kit mirrors with the home).
- The greybox fixes each home's **outer size**. The floor plans (rooms, windows, doors, where the
  kitchen and bathroom go) are drawn when the homes are designed, after this approval.
- Interiors are built as replaceable sets (walls, floors, furniture, kitchen, bath, lighting,
  window treatments, decor), so a kit swaps a set without touching the building.

## 6. What changed at Maplewood's edge (test copy only; needs your approval)

| Change | Why | Can be undone |
|---|---|---|
| **Six trees of the north tree line moved** (not removed) about 50 studs north, to flank the entrance in pairs | They stood where the boulevard leaves Maplewood | Yes: each tree records where it came from |
| The north invisible wall opened 62 studs wide at Maple Ave | The way into Westbridge | Yes: the original is kept in ServerStorage |
| The north ground piece replaced by three pieces with the creek between them | Maple Creek crosses it | Yes: the original is kept in ServerStorage |
| The distant skyline moved 900 studs north | Approved in 12.1 | Yes |

Nothing inside Maplewood's square was touched: no building, lot, flower bed, light, shadow setting
or graphics setting.

## 7. Changes from the 12.1 blueprint (for your approval)

1. **Gateway Drive moved** from z −500 to z −440 (Westbridge's south edge), so the Commons is one
   uninterrupted green.
2. **The Enterprise Center moved** from beside the boulevard (−110, −960) to the head of the
   boulevard (0, −1,272). The boulevard now ends at its forecourt instead of running to North
   Avenue.
3. **Bridge Square moved** to the boulevard's east side, just south of Market Street, facing
   Restaurant row.
4. **Street sizes:** cross streets are 22 of asphalt with bike lanes and 5-stud sidewalks (32
   overall); the blueprint said 28. The Loop is 16 (blueprint: 20).
5. **New streets and names (proposed):** Commerce Park Service Road, Willow Crescent, Linden Court,
   and the Commons Loop path.
6. **Commons Lake** added (130 × 115).

## 8. Travel times (measured)

**How:** a Studio playtest of Grind Line Test (2026-12-15). The character walked (speed 16) and
then rode the Cruiser Bicycle (speed 26) along the streets, the way a player would, from start to
finish. Times are **game time**: Studio ran this PC at 60–100% of real speed, and game time is what
a phone running at full speed shows. Script:
[tools/westbridge-greybox/TimeRoutes.server.luau](../../tools/westbridge-greybox/TimeRoutes.server.luau).

| From → to | Distance walked | Walking | Bicycle | 12.1 estimate (walk / bike) |
|---|---|---|---|---|
| Maplewood crossroads → Westbridge Bridge | 356 | **22.5 s** | **13.8 s** | 22 s / 14 s |
| Maplewood crossroads → Town Hall (Commons) | 578 | **36.4 s** | **22.8 s** | 44 s / 27 s |
| Maplewood crossroads → Commerce Park (service road) | 1,057 | **66.5 s** | **41.2 s** | 69 s / 42 s |
| Maplewood crossroads → Motor Row | 838 | **52.9 s** | **32.5 s** | 65 s / 40 s |
| Maplewood crossroads → Bridge Square | 1,072 | **69 s** | **41.1 s** | 68 s / 42 s |
| Maplewood crossroads → Enterprise Center | 1,221 | **76.6 s** | **47.0 s** | (new position) |
| Maplewood crossroads → Business District | 1,438 | **90.4 s** | **55.9 s** | 91 s / 56 s |
| Maplewood crossroads → Residential (the park) | 1,476 | **92.7 s** | **57.4 s** | 94 s / 58 s |
| **Maple Market → Commerce Park** (a Level 11 pickup) | 1,081 | **68.3 s** | **42.3 s** | 74 s / 46 s |
| Westbridge corner to corner | 2,048 | **128.3 s** | **79.0 s** | 128 s / 79 s |

- Every route was clear: no kerb, median, bridge joint or crossing stopped or slowed the character.
  Walking held 15.9 studs a second and the bicycle 25.7.
- The walk to Bridge Square ended against the fountain (the route aimed at its centre); the 69 s
  leaves out the 2 s spent there.
- The Commons and Motor Row are closer than the estimate because Gateway Drive moved to the
  district's south edge.
- A one-way Level 11 pickup from Main Street is about 42 s by bicycle: in line with Maplewood's
  longer trips today.

## 9. Streaming and performance

**Measured in the Studio playtest:**

| Where | Frame rate with the greybox | Without it (hidden for the test) |
|---|---|---|
| Maplewood crossroads, facing Westbridge | 4.9 | 4.7 |
| Bridge Square | 13.4 | 11.7 |
| Commerce Park, facing Maplewood | 6.5 | 7.1 |

- **The greybox costs nothing measurable.** The differences are Studio's normal spread. It adds
  304 simple parts to the 15,108 a player loads (2%), and Studio's memory stayed between 2,007 and
  2,052 MB.
- Studio's frame rate here isn't a phone's: Studio runs the server, the player and the editor
  together on this PC. The phone numbers to compare with are your version 508 readings: about
  1,118 MB and 22–34 ms a frame.

**Streaming (an assessment; nothing changed):**
- The minimum streaming radius is 3,000 studs. The farthest point of Westbridge is about 1,810 studs
  from Maplewood's far corner, so **every player loads all of Maplewood and all of Westbridge, all
  the time**. Streaming doesn't save anything yet.
- That's fine for the greybox. With real buildings, Westbridge will be several times Maplewood's
  size in parts, and every phone would carry all of it, even in Maplewood.
- **Recommended before permanent construction (needs your approval):** a streaming test in Grind
  Line Test only. Maplewood and the skyline stay loaded as today; Westbridge's buildings load by
  distance, with simple far-away versions so the skyline view never has gaps. It would be measured
  on your phone, and Maplewood's look stays exactly as it is.

**Still to measure on your phone** (needs Grind Line Test published, which you do):
1. walk or ride from Maplewood over the bridge to Bridge Square and the Enterprise Center;
2. note the performance numbers at the crossroads and at Bridge Square;
3. compare with your usual Maplewood numbers.

## 10. Decisions for you

1. **The greybox layout and the building inventory** (sections 3 and 4): approve, or tell me what
   to move.
2. **The changes from the blueprint** (section 7): Gateway Drive on the south edge, the Enterprise
   Center at the head of the boulevard, Bridge Square's position, the street sizes and Commons Lake.
3. **The six tree-line trees** moved to flank the entrance (section 6): approve for the real build,
   or choose another treatment for the opening.
4. **New names (proposed):** Willow Crescent, Linden Court, Commerce Park Service Road, the Commons
   Loop and Commons Lake.
5. **Size:** keep 1,200 × 940 (recommended): the longest ride is 79 s corner to corner, and the first
   Level 11 trip is 42 s by bicycle.
6. **The streaming test** before construction (section 9).
7. **Homes (sites 27–29):** which levels unlock them, and whether they're bought or rented, is for
   the housing plan; the greybox only fixes their sizes and floor-plan types.
