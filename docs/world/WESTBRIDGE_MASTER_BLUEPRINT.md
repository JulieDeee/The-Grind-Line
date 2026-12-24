# Westbridge Master Blueprint (Milestone 12.1)

**State: APPROVED 2026-12-15.** You approved:
- Westbridge north of Maplewood; 1,200 × 940 studs, subject to block-model (greybox) testing;
- moving the distant skyline behind Westbridge while keeping Maplewood's atmosphere;
- Maple Creek, Westbridge Bridge and the landscaped entrance;
- the six district locations;
- Cedarbrook reserved to the east, and the west kept open for Belmont and Rosewood Hills;
- all the proposed street names.

**Next: the greybox (Milestone 12.2), built in the testing copy:** [WESTBRIDGE_GREYBOX.md](WESTBRIDGE_GREYBOX.md).
It refines a few positions in this layout (its section 7 lists them, for your approval). No game
code reads this blueprint, and permanent construction waits for the greybox and the building
inventory to be approved.

**Pictures** (drawn to scale from the real parts of place version 527, the stable Maplewood baseline; north is up):

| # | Picture | What it shows |
|---|---|---|
| 1 | [1-maplewood-aerial.svg](westbridge/1-maplewood-aerial.svg) | Maplewood from above: the town square, tree line and lots |
| 2 | [2-surroundings-aerial.svg](westbridge/2-surroundings-aerial.svg) | Maplewood and all the land around it, with today's distant skyline |
| 3 | [3-westbridge-master-layout.svg](westbridge/3-westbridge-master-layout.svg) | **The proposed master layout**: Westbridge, the roads, the Cedarbrook reserve and the land kept open |
| 4 | [4-westbridge-layout-detail.svg](westbridge/4-westbridge-layout-detail.svg) | Westbridge close up, with the numbered building sites (section 5) |

- Studio view north from Maplewood's edge, showing the open ground where Westbridge would go: `captures/m12_blueprint/north_open_ground_from_maplewood.jpg` (not committed).
- The pictures are made by `tools/render-aerial.luau` from a place file. The layout data is in `tools/westbridge-layout.luau`, so any change you ask for redraws them exactly.

## 1. Maplewood and its surroundings today (measured from version 527)

| What | Where (studs; north is −Z) |
|---|---|
| Maplewood town square | x −242 to 242, z −242 to 242 (484 × 484), with invisible walls at ±243 |
| Main roads | Main Street east–west (z 0); Maple Ave north–south (x 0); Birch Ct (z 126). Each is 484 long |
| North of Main Street | the Park (west, x −196 to −72), the Community Center (east, x 16 to 94, z −185 to −64), the Main Street shops (x 22 to 226) and the starter apartment (x −99 to −41) |
| South of Main Street | the neighbourhood: Oak Ln and Birch Ct houses (z 12 to 285) |
| Tree line | about 25–70 studs outside the square on all four sides (x ±312, z −285 to 271) |
| Built ground (flat grass at height 0) | x −700 to 700, z −640 to 320. The most open ground is **north**: 355 studs between the tree line and the ground's edge |
| Distant skyline (a backdrop, "the player's future") | x −1,100 to 1,100, z −638 to −1,400, up to 552 high |
| Beyond the built ground | nothing yet; the ground is extended as each district is built |

## 2. Where Westbridge goes, and how big

**Proposed: directly north of Maplewood**, reached by continuing Maple Ave.
- **Maple Ave already runs out that way.** It's the road the Park and the Community Center face, and DISTRICT_ARCHITECTURE.md recommended this direction.
- **Downtown can be the city on the horizon.** The skyline that has always been in view becomes a place you can reach. The old backdrop moves back behind it (your decision, section 10).
- **East stays free for Cedarbrook,** the wealthier district, with room for a lake and estates. West stays open for Belmont and Rosewood Hills after Level 30.

| | Proposed |
|---|---|
| **Westbridge boundary** | x −600 to 600, z −420 to −1,360: **1,200 × 940 studs**, about 4.8 times Maplewood's square. A commercial district needs bigger lots (warehouses, dealerships, offices) |
| **Transition** | a landscaped greenbelt between Maplewood's tree line (z −285) and Westbridge (z −420), with **Maple Creek** crossing it (z −372 to −342) |
| **The entrance** | **Westbridge Bridge** (site 1) carries the boulevard over Maple Creek, with the district sign. The creek gives the district its name and a clear, landscaped crossing |
| **Ground** | flat at height 0, like Maplewood. The creek is sunk below the ground, and the bridge deck stays level with the road, so walking, riding, roads and ground checks stay flat (DISTRICT_ARCHITECTURE.md item 8 stays "not needed") |
| **Maplewood's edge** | opens only where Maple Ave crosses its north edge (DISTRICT_ARCHITECTURE.md item 2). The rest of the tree line and walls stay as they are |

## 3. Roads

| Road | Route | Width | Purpose |
|---|---|---|---|
| **Westbridge Boulevard** | Maple Ave's continuation: from Maplewood's north edge, over the bridge, straight through Westbridge to North Avenue (about 1,120 studs) | 48: four lanes, a planted median, sidewalks and bike lanes | the connecting boulevard and Westbridge's spine |
| **Gateway Drive** | east–west at z −500 | 28 | the first street in: Commerce Park, the Commons, Motor Row |
| **Commerce Way** | east–west at z −770 | 28 | Commerce Park's north side, Downtown's south end, the Business District's south edge |
| **Market Street** | east–west at z −1,040 | 28 | Downtown's main street, through Bridge Square |
| **North Avenue** | east–west at z −1,330 | 28 | the northern edge: towers, hotel, corporate campus |
| **Westbridge Loop** | around the edge (x ±580) | 20 | trucks and vans reach every loading dock without crossing Downtown |
| **Maple Creek Trail** | along the creek (z −325) | 8 | bikes and walkers; the Bicycle Club's route between the districts |
| **Cedarbrook Road** (later) | Main Street's east end, out to x 760 | 28 | Cedarbrook's road from Maplewood. It stays closed (tree line) until Cedarbrook |
| **Eastgate Connector** (later) | Gateway Drive's east end, out to x 760 and down to Cedarbrook Road | 24 | links Westbridge and Cedarbrook without passing through Maplewood |

**Trucks (added 2026-12-16; see [TRANSPORT_ACADEMY_PLAN.md](TRANSPORT_ACADEMY_PLAN.md) sections 3
and 6):**
- **In town:** tractor-trailers with a 28-ft pup trailer (the academy's introductory Class A
  vehicle, approved 2026-12-17; it replaced a 33-ft trailer), box trucks and vans. Commerce Park's
  corners A (15), B (15) and C (20), gate 2's (12) and site 10's (20) are approved for rounding
  (picture 17) and are being built with the academy.
- **Between towns:** the Eastgate Connector and Cedarbrook Road are designed for the 53-ft highway
  tractor-trailer from the start. Every junction and the entrance to a future freight terminal at
  a district's edge are checked for it before they're built.
- **Highway rigs** end at that terminal and don't enter the districts, so no district is rebuilt
  for them. They're kept for a later expansion.

## 4. Districts within Westbridge

| Area | Where | Size | What it's for (levels) |
|---|---|---|---|
| **Westbridge Commons** | the gateway, both sides of the boulevard (x −200 to 200, z −420 to −680) | 400 × 260 | The civic green you arrive into: Town Hall and municipal offices, the green, a bandstand and event lawn, and the club plaza. Community Center errands (municipal documents, event rentals) start here (11–12) |
| **Commerce Park** | west of the Commons (x −700 to −200, z −420 to −880; extended west to the world's edge on 2026-12-16 for site 36) | 500 × 460 | Suppliers and warehouses: the produce distributor, clothing wholesaler, bicycle parts supplier, hardware warehouse, printer and event rentals. The **first Westbridge work** (Level 11 pickups for Maple Market, Threads, Spoke & Pedal, Hartwell Hardware and the Community Center). It's the closest area to Maplewood, so early bicycle trips stay short. West of the Loop: the Transportation & Logistics Academy (site 36, [TRANSPORT_ACADEMY_PLAN.md](TRANSPORT_ACADEMY_PLAN.md)) |
| **Motor Row** | east of the Commons (x 200 to 600, z −420 to −770) | 400 × 350 | A car dealership, a **commercial vehicle dealer** (cargo vans, Level 13), auto service and detailing, a fuel station and car wash. It sits on Gateway Drive, the first street in |
| **Downtown Westbridge** | both sides of the boulevard, north of the Commons (x −200 to 200, z −680 to −1,360) | 400 × 680 | Shops and the bank branch, restaurant row, **Bridge Square** (the central plaza), the **Westbridge Enterprise Center** (career and training, provisional name in `Config/CareerCenters`), office towers (the new skyline), a hotel and event venue |
| **Business District** | east of Downtown (x 200 to 600, z −770 to −1,360) | 400 × 590 | Small business premises (**start a business, Level 15**), office buildings (commercial cleaning contracts), a business park (first employees, 16), business services (registrar, business bank, co-working) and a corporate campus (**recurring contracts, 19**) |
| **Westbridge Residential** | west of Downtown, behind a planted buffer (x −600 to −200, z −910 to −1,360) | 400 × 450 | Townhomes, apartments and small homes: the "business in Westbridge" step on the roadmap's housing ladder, built for interchangeable premium interiors (section 8). There's also a neighbourhood park and corner shop |
| **Linear Park buffer** | between Commerce Park and Residential (z −880 to −910) | 400 × 30 | Keeps warehouses and homes apart |

## 5. Proposed building sites

Numbers match picture 4. The sizes are planning figures; each one is settled when that area is designed.

**Revised 2026-12-15 (Milestone 12.3 approved):** Commerce Park now holds eight businesses (5–10, 31, 32), and the clothing wholesaler, bicycle parts supplier and printing company move to new Downtown sites 33–35. The current inventory, with sizes, is in [WESTBRIDGE_GREYBOX.md](WESTBRIDGE_GREYBOX.md) section 4.

| # | Site | Area | Centre (x, z) | Notes |
|---|---|---|---|---|
| 1 | Westbridge Bridge and district sign | Greenbelt | 0, −357 | Entrance landmark over Maple Creek |
| 2 | Town Hall and municipal offices | Commons | −110, −590 | Mr. Collins's municipal documents; permits later |
| 3 | Commons Green, bandstand and event lawn | Commons | 110, −590 | Events, decorations, tables and chairs |
| 4 | Club plaza | Commons | 110, −460 | Bicycle Club and Running Club start (from the backlog) |
| 5 | Produce distribution | Commerce Park | −490, −503 | Maple Market (Mr. Russo) restocks; first commercial benchmark |
| 6 | Commercial laundry | Commerce Park | −296, −503 | Threads (Miss Harper) garments |
| 7 | Catering company | Commerce Park | −490, −705 | Event catering (Town Hall, bandstand) |
| 8 | Event equipment rental | Commerce Park | −296, −705 | Event setup (Mr. Collins) |
| 9 | Building supplies | Commerce Park | −490, −833 | Hartwell Hardware (Mr. Wilson) restocks |
| 10 | Commercial logistics and warehousing | Commerce Park | −296, −833 | Parcels; Spoke & Pedal (Mr. Cooper) |
| 11 | Car dealership | Motor Row | 300, −580 | Personal vehicles |
| 12 | Commercial vehicle dealer | Motor Row | 500, −580 | Cargo vans (13), more capacity (18) |
| 13 | Auto service and detailing | Motor Row | 300, −700 | Detailing work; luxury detailing grows in Cedarbrook |
| 14 | Fuel station and car wash | Motor Row | 500, −700 | Scenery and small jobs |
| 15 | Bridge Square | Downtown | 70, −1,010 | Central plaza on Market Street |
| 16 | Westbridge Enterprise Center | Downtown | −110, −960 | Career guidance and training (14) |
| 17 | Restaurant row | Downtown | 110, −880 | Restaurants and cafés: deliveries, cleaning |
| 18 | Shops and the bank branch | Downtown | −110, −760 | Retail and Bank |
| 19 | Office towers (west) | Downtown | −110, −1,190 | Part of the new skyline. **Window washing later (Julie, 2026-12-22; T&L's equipment awaits her decision):** a roof rail round the roof's edge for T&L's roof unit and its 8-wide cradle (one bay a drop, so bays about 10 wide), and a roof bay to park it; a landing pad at each drop's foot on flat street paving clear of beds and benches; fins and ledges no deeper than the cradle's 2.5 stand-off; a podium roof clear for the cradle to pass; regular panes on every face. No change to the skyline |
| 20 | Office towers (east) | Downtown | 110, −1,190 | Part of the new skyline. **Window washing later:** as site 19 |
| 21 | Hotel and event venue | Downtown | 110, −1,290 | Event setup work |
| 22 | Small business premises | Business District | 300, −860 | Where a player starts a business (15) |
| 23 | Office buildings | Business District | 500, −900 | Commercial cleaning contracts. **Approved 2026-12-22:** the office cleaning gig's home (sweep, lot litter, windows, pressure-wash the lot, leaves); round a shared lot of 48 spaces entered from Market Street and the Loop; every window washable (the ground storey with the pole, the upper storey from a ladder; room kept for T&L's lift stands). **Redrawn 2026-12-24** at Julie's suggestion (the three 45 × 35 offices aren't approved): two two-storey offices 70 × 50, 26 high, mirror images either side of a 15-wide walk, both floors open to players for cleaning jobs: an inside half-landing stair (flights 7.4 wide, steps 0.62), hard floors on both floors, 93 windows each, at most 16 lights each and none casting shadows; the lot moved 15 north with its 48 spaces, the 17 trees and the green kept. Drawn in [sheets 36, 37 and 41](westbridge/36-office-park-plan.svg); **approved by Julie 2026-12-24** ("i approve the office buildings"). **The builder is on disk** (`tools/westbridge-build/OfficePark.luau`), not yet in Studio: it goes in after Level 12's save, office A first with pictures for Julie, then office B; Interior Design furnishes both floors. Three changes from the sheets: the whole site stands 5 further north (Commerce Way was built 32 wide, so its north sidewalk is at z −791 to −786; the front lawn keeps its 8 and its trees, the green 67 of its 72), the floors stand 0.2 higher (0.8 and 13.2, level with the sidewalks), and the stair climbs in 22 risers of 0.564 instead of 20 of 0.62 (the shared stair builder allows 0.6 at most), on the same plan |
| 24 | Business park | Business District | 300, −1,150 | Growing businesses, first hires (16) |
| 25 | Business services | Business District | 500, −1,150 | Registrar, business bank, co-working |
| 26 | Corporate campus | Business District | 400, −1,290 | Multi-stop and recurring contracts (17, 19). **Window washing later:** 3 to 5 storeys (about 50 high), so T&L's tracked lift: room for its 12 × 12 stands at every face, on firm level paving clear of beds, trees and kerbs |
| 27 | Townhomes | Residential | −500, −990 | Premium-interior ready |
| 28 | Apartments | Residential | −300, −990 | Premium-interior ready |
| 29 | Small homes | Residential | −500, −1,230 | Premium-interior ready |
| 30 | Neighbourhood park and corner shop | Residential | −300, −1,230 | Everyday life and small jobs |
| 31 | Wholesale food distribution | Commerce Park | −490, −603 | Dry goods, kitchen supply |
| 32 | Linen supply | Commerce Park | −296, −603 | Community Center linen |
| 33 | Clothing wholesaler (kept) | Downtown | −118, −950 | Threads (Miss Harper) stock |
| 34 | Bicycle parts supplier (kept) | Downtown | 118, −818 | Spoke & Pedal (Mr. Cooper) parts |
| 35 | Printing company and sign shop (kept) | Downtown | −118, −823 | Community Center print, business signs |
| 36 | Transportation & Logistics Academy (added 2026-12-16) | Commerce Park, west of the Loop | −646, −668 | Forklift and commercial driving training (Class A and B), x −698..−594, z −876..−460 |

## 6. Estimated travel times

Distances are by road: up Maple Ave and Westbridge Boulevard, then across. Speeds are the game's own: walking 16 (21 at the top Fitness level) and the Cruiser bicycle 26. **A van at 40 is only an assumption.** Vehicle speeds need your approval.

| From → to | Road distance | Walking | Bicycle | Van at 40 (assumed) |
|---|---|---|---|---|
| Maplewood crossroads → Westbridge Bridge | 357 | 22 s | 14 s | 9 s |
| Maplewood crossroads → Commons (Town Hall) | 700 | 44 s | 27 s | 18 s |
| Maplewood crossroads → Commerce Park | 1,100 | 69 s | 42 s | 28 s |
| Maplewood crossroads → Motor Row | 1,040 | 65 s | 40 s | 26 s |
| Maplewood crossroads → Downtown (Bridge Square) | 1,080 | 68 s | 42 s | 27 s |
| Maplewood crossroads → Business District | 1,450 | 91 s | 56 s | 36 s |
| Maplewood crossroads → Westbridge Residential | 1,510 | 94 s | 58 s | 38 s |
| Main Street shops → Commerce Park (a Level 11 pickup) | 1,184 | 74 s | 46 s | 30 s |
| Community Center → Commons (Town Hall) | 630 | 39 s | 24 s | 16 s |
| Starter apartment → Downtown | 1,106 | 69 s | 43 s | 28 s |
| Commerce Park → Downtown | 780 | 49 s | 30 s | 20 s |
| Motor Row → Business District | 410 | 26 s | 16 s | 10 s |
| Residential → Downtown | 570 | 36 s | 22 s | 14 s |
| Westbridge corner to corner | 2,050 | 128 s | 79 s | 51 s |
| Maplewood crossroads → Cedarbrook entrance (later) | 1,200 | 75 s | 46 s | 30 s |

**What this means for play:**
- **Maplewood to the Westbridge Commons** takes under half a minute by bicycle, and the first Westbridge work (Commerce Park) takes under a minute.
- **Calls:** as DISTRICT_ARCHITECTURE.md item 6 says, Westbridge jobs are offered to players working in or near Westbridge, so nobody is rung across both districts.
- **Delivery targets** already follow the route length.
- **Vans:** a full run across Westbridge is under a minute, which is what makes them worth buying (13).

## 7. Cedarbrook and beyond

- **Reserved for Cedarbrook (Levels 21–30):** east of Maplewood and Westbridge, x 760 to 2,000, z −1,360 to 300. That's about **1,240 × 1,660 studs**, room for upscale homes with pools, a lake and walking trails, golf and a country club, and premium shops.
  - It's reached by **Cedarbrook Road** (from Maplewood's Main Street) and the **Eastgate Connector** (from Westbridge's Gateway Drive), both later.
  - Nothing is built or opened now: Maplewood's east tree line stays.
- **Kept open for later (beyond Level 30):** the land west of Maplewood (x −1,300 to −760) for Belmont and Rosewood Hills. Nothing is planned there yet.
- **The distant skyline** moves back to about z −1,500 or further, so it stays "the city beyond" behind Westbridge's own towers (your decision).

### Julie's directive, 2026-12-19 (evening)

- **Renamed.**
  - **Brookhaven is now Cedarbrook** (Levels 21–30) everywhere in World's plans and pictures. That includes Cedarbrook Road and the reserve.
  - **Keystone Foods is now Harvest Foods** (site 31); World's plans use "Harvest" for short.
  - **Internal ids keep the old names**, because renaming them is risky. They are the `KeystoneFoods` model and `PlaceId`, the builder `Keystone.luau` (`kit.Keystone`), the `GL_KF*` carton materials and the trucks' livery key. The architectural keystones on other buildings are keystones, not the brand, and are unchanged.
- **Farmland kept free.** The possible farming land near Hartwell Hardware and at the end of Westbridge has nothing else built on it, and nothing may block future farming there.
  - **World's reading, for Julie to confirm with Q-T7's overhead map:**
    - The land east of Maplewood: from its east tree line (x about 312, which is Hartwell's side of town) to Cedarbrook's edge (x 760), between the greenbelt's line (z −285) and z 300.
    - The strip at Westbridge's east end, between the Loop (x 600) and Cedarbrook (x 760), z −1,360 to −420. This is the "Maple Creek Valley" between Westbridge and Cedarbrook.
  - Cedarbrook Road (z 0) and the Eastgate Connector (x 760) still cross or edge that land, later. They are roads farms can use, not buildings.
  - Q-T7's edge buffer stays light there: open ground, with no woodland or banks that would have to come out for fields.
- **Commitments that stay:**
  - the three Maple Creek Trail bridges;
  - the trail's connections and its link to the Commons;
  - safe, natural district edge buffers;
  - Downtown's businesses, shops, restaurants and public spaces;
  - the Business District;
  - Cedarbrook's blueprint and roads;
  - the trail's extension into Cedarbrook.
- **Standards:** today's visual quality, environmental shadows and landscaping standards stay. A performance problem is investigated before any visual reduction is proposed.

## 8. Residential properties and premium interiors (Confirmed requirement)

Westbridge Residential is the first district built after the Premium Home Design Kits decision (MASTER_DEVELOPMENT_ROADMAP.md, section 8). Every home there is planned so a complete interior can be swapped in:

- **A few standard floor plans per home type** (townhome, apartment, small home), repeated with different exteriors, as in Maplewood. Each design collection is made for one floor plan, so every piece sits exactly in place.
- **Named rooms and named spots** in every floor plan (living room, kitchen, bathroom, bedrooms), extending the cash furniture spot system in HOME_CATALOG.md. Both cash furniture and premium collections use the same spots.
- **Surfaces kept separate and swappable:**
  - wall faces, floors, kitchen units and counters;
  - bathroom fixtures, light fittings, window treatments and picture hooks.

  A collection replaces them as a set and can switch back, with nothing permanent changed.
- **The same rules carry on to Cedarbrook homes.**
- **Building them now isn't in scope.** This is a constraint on how Westbridge homes are built in 12.2 onward.

## 9. Technical and performance notes

- **One place, one server,** as decided in Milestone 11 (DISTRICT_ARCHITECTURE.md). Streaming stays as it is (on, minimum and target 3,000), and so do Maplewood's map, trees, shadows and lighting.
- **A part budget for Westbridge is set from the phone baseline (B1), which is still open.** That figure decides how dense Downtown can be. B1 doesn't block this blueprint, but it does block construction.
- **The eight district-readiness steps** in DISTRICT_ARCHITECTURE.md come first in 12.2:
  1. the edge opening;
  2. site discovery per district;
  3. grass by area;
  4. walkers and traffic per district;
  5. travel-aware calls;
  6. the phone naming the district;
  7. and 8. are covered by this layout: the location, and level ground.
- **Movement validation:** the pre-launch server-side checks (SECURITY_REVIEW.md section 4) must be in place before higher-value commercial contracts (Business District, Level 19).

## 10. Decisions for you

1. **Where:** north of Maplewood, on Maple Ave's line (recommended), or west or east instead.
2. **Size:** 1,200 × 940 studs (recommended), or smaller (for example 1,000 × 800, which brings everything about 10–15 s closer by bicycle but means smaller lots).
3. **The distant skyline:** move it back behind Westbridge (recommended), or remove it.
4. **Maple Creek and Westbridge Bridge** as the entrance (recommended), or a plain landscaped greenbelt with no water.
5. **Where each area sits** (section 4), especially Commerce Park closest to Maplewood, so the first Level 11 trips are short.
6. **Cedarbrook to the east** (recommended), keeping the west open for Belmont and Rosewood Hills.
7. **Names:** Westbridge Boulevard, Gateway Drive, Commerce Way, Market Street, North Avenue, Maple Creek, Bridge Square. Change any you like.

## 11. After approval

1. **12.2:** the district-readiness steps (section 9) and a **greybox** of Westbridge in a copy of the place. Simple blocks for the roads, zones and building sites let you ride the distances and approve the feel before any real buildings go in. The streaming comparison (O7) runs then, as planned.
2. Then each area is built in turn, starting with the Commons and Commerce Park, which Level 11 needs. Each area gets its own plan and your approval, in the same level-by-level way as Maplewood.
