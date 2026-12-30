# Restaurant Row, the bank branch and pet daycare, and the small business premises (proposed)

**Julie, verbatim (2026-12-30, via Executive Development, `APPROVALS_2026-12-30.md` items 3 and 4):**
- "restaurant row - Coffee shop / 2 restaurants / bakery / bank branch / pet daycare - how many business can you fit in the small business premises ( or is this for the players businesses)"
- "Yes, share units"

There are three designs, in this order:
1. Restaurant Row (site 17): a coffee shop, a bakery and two restaurants;
2. the bank branch and the pet daycare (site 18), the daycare in the pet shop's place;
3. the small business premises (site 22): six units for players' businesses, shared as homes are.

**Status: designs only.** Nothing goes into Studio or the map until Julie has said yes to the pictures.
- The rules: no greybox piece is deleted (each moves to `ServerStorage.GreyboxReplaced`); Lighting is untouched; there are no uploads, Creator Store models or new generated pieces without Julie's yes.
- No portrait or customer is chosen here. Ms. Sterling is kept for the coffee shop, as Julie asked; her part in it is Julie's to give.
- How a business works at Level 17 (kinds, cost, hiring) isn't planned or approved yet, so the units are drawn empty.

**The pictures** (each a plan from above with the neighbours, and the front at street level, drawn to size):
- [westbridge/48-restaurant-row.svg](westbridge/48-restaurant-row.svg)
- [westbridge/49-bank-and-pet-daycare.svg](westbridge/49-bank-and-pet-daycare.svg)
- [westbridge/50-small-business-premises.svg](westbridge/50-small-business-premises.svg)

**The numbers and checks:** `lune run tools/westbridge-plan/downtown-sites` draws all three and checks them:
- the four places fill the row exactly, and each terrace stays in front of its own place;
- every front door keeps a clear way of 6 through the terraces;
- the terraces leave a walk of 6 before the square's tree grates;
- the two moved bins stand clear of every tree grate and lamp;
- the service lane stays clear of site 34;
- the bank, the daycare and the yard fit site 18, and the yard keeps clear of the car park;
- the moved lamps keep clear of the car park's drive and the bank's porch;
- six units of 30, clear of the offices' west walk.

The neighbours come from their own plans and builders (`BridgeSquarePlan.luau`, the greybox's `Build.luau`, Commerce Way as `CommercePark.luau` built it, `Commons.luau`, `office-park.luau`), not from Studio.

## 1. Restaurant Row (site 17)

### 1.1 Where, and how big

- **The site is 150 × 43** (x 40 to 190, z −905 to −862), on Bridge Square's south side, between the boulevard and the event space.
- **The four places face the square (north)**, each 35 deep:

| Place | Width | Where | Height |
|---|---|---|---|
| The coffee shop | 30 | x 40 to 70, on the boulevard corner | 24, two storeys |
| The bakery | 40 | x 70 to 110 | 20, a Dutch gable to 28 |
| The trattoria (Italian) | 40 | x 110 to 150 | 22, a tile roof to 27 |
| The grill | 40 | x 150 to 190, by the event space | 26 |

- **The order**, for Julie's choice: the morning places (coffee, bread) where people arrive from the boulevard, the evening ones by the event space.
- **In front:** a frontage walk of 5 in the square's pavers (z −910 to −905), then the terraces on the square's south walk.
- **Behind:** a back yard of 8 (a van bay of 18 × 7 for each place, a bin store and the back door), then the **service lane**.
  - The lane is 11 wide (z −862 to −851) and runs one way, east.
  - Vans come in from the boulevard (a right turn across its east sidewalk, with a dropped kerb) and leave by a **new drive** (16 wide, x 196 to 212) to Commerce Way.
  - The same drive is the small business premises' way in (section 3).
- **Beside it:** at the west end, a paved strip of 10 on the corner (bike hoops, a bench, the corner kept open). At the east end, a planted strip of 6 and a walk.

### 1.2 The four places, each its own look

All four match Downtown's warm stone, brick and dark metal, and none copies The Copper Spoon (ivory limestone, a copper mansard).

- **The coffee shop:**
  - red brick, two storeys, a stone cornice;
  - a deep green shopfront with gold letters, display windows with transom lights;
  - a green-and-cream striped awning;
  - three sash windows above with stone lintels and sills;
  - its door on the corner and windows on the boulevard side.
- **The bakery:**
  - cream render under a curved Dutch gable with a round window;
  - a powder-blue shopfront with a navy name band;
  - blue-and-white scalloped awnings;
  - four windows above with blue shutters and window boxes.
- **The trattoria:**
  - warm ochre plaster, a terracotta tile roof on brackets;
  - three tall arched doors onto the terrace, dark green frames, lanterns;
  - green louvred shutters and small balconies above.
- **The grill:**
  - dark brick with a stone cornice;
  - black steel grid windows below, three tall steel windows in brick arches above;
  - a black steel canopy with the name in warm letters, lit by their material (no light).

### 1.3 Inside

| Place | Front of house | Behind |
|---|---|---|
| The coffee shop | seats by the windows, two soft chairs; the counter with the coffee machine, the cake case and the till | a small kitchen, the store, a washroom |
| The bakery | the shop: bread racks, the cake case, the till | the bakehouse behind glass (oven, mixer, proofer, bench); the store, a cold room, a washroom; cake dispatch by the back door |
| The trattoria | the dining room, about 32 seats, round a wood-fired pizza oven at the pass | the kitchen, a cold room, the store, two washrooms |
| The grill | a bar along one wall, booths along the other, tables between; the open grill at the back | the kitchen, a cold room, two washrooms |

- **The upper floors are closed** (blinds and a lamp in the windows), as at Town Hall.

### 1.4 The terraces

- **On the square's south walk** (z −926 to −911.5), the room Bridge Square kept "until the terraces come".
- **30 tables, 120 seats:**

| Place | Tables | Shade |
|---|---|---|
| The coffee shop | 6 | green parasols |
| The bakery | 8 | blue parasols |
| The trattoria | 8 | cream parasols |
| The grill | 8 | a black steel frame with festoon lights (glowing by their material) |

- **A clear way of 6** at every front door, and a walk of 6 left before the tree grates.
- **The café room on the fountain's axis** (x 95 to 127), which Bridge Square kept as space only, becomes part of the bakery's and the trattoria's terraces.

### 1.5 What changes on Bridge Square (Julie's yes)

- **The four movable benches** on the south walk go, as planned when the square was built ("until the terraces come").
- **Two bins move 8 south**, into the tree line between the grates: (72, −926) to (71, −934), and (151, −926) to (151, −934).
- **The greybox's row and its twelve terrace tables** are set aside, not deleted.

### 1.6 Built as Westbridge builds

- **Parts and lights:** each place stays under 2,000 parts and 16 lights, none casting shadows.
- **Materials:** signs, awning stripes and festoon lights glow by their material. No Metal on anything seen (it reads brass on phones), and no Fabric on cloths or awnings.
- **Walking room:** aisles of 6 (4 behind counters), doors 4 wide with a clear area of 5, chairs walk-through.

### 1.7 Agreed with

- **Nobody yet:** designs only.
- **Before building:**
  - T&L checks the vans' turns into the lane and out by the drive;
  - Interior Design plans the insides from section 5;
  - Gameplay gives its job list (section 6).

## 2. The bank branch and the pet daycare (site 18)

### 2.1 Where, and how big

- **The site is 145 × 53** (x −190 to −45, z −748 to −695): Commerce Way's south side, between Commerce Park's east lot and the boulevard, the Commons behind.
- **From east to west:**
  - the **bank branch**, 49 × 40, on the boulevard corner;
  - a **shared car park**, 43 wide;
  - the **pet daycare**, 46 × 24, with its **play yard** of 50 × 22 behind it, toward the Commons.
- **In front:** a strip of 6 (beds and paving).
  - Commerce Way's two south-walk lamps step back into it, as agreed on 2026-12-24 (`STREET_LAMPS_PLAN.md`).
  - The bank's lamp also moves 2 west, so it stands before a pier, not a window.

### 2.2 The bank branch

- **The look** (Downtown's civic face, as Town Hall and the Enterprise Center):
  - limestone over a charcoal granite base, 30 high;
  - four tall arched windows with bronze frames;
  - a columned porch with a clock in its pediment, bronze doors;
  - the name cut in the frieze (Merriweather, as Town Hall's);
  - a cornice and a balustrade.
- **A cash machine** on the boulevard face, near the corner.
- **Inside:**
  - the banking hall, with a lobby inside the doors and a waiting bench;
  - three teller windows behind glass screens;
  - two advisers' glass offices;
  - the strongroom door (closed, to look at), the back office, a staff room and a washroom.
- **Money stays in the phone's Wallet:** the bank is a place to walk into, not a new system.
- **Behind:** a garden strip of 7.

### 2.3 The pet daycare

- **The look:**
  - white painted brick, 16 high, with a gabled porch to 21 and a paw in the gable;
  - long black steel windows low enough to see the dogs play inside;
  - a sage awning and a timber sign.
- **Inside:**
  - reception, with a shelf of treats and leads;
  - the big play room on the street side;
  - a room for small dogs;
  - the nap room with low kennels;
  - grooming and a bath;
  - the staff room and washroom.
- **The yard:**
  - fenced 5 high (the dog run's black railing);
  - two gates in a row from the building, so no dog slips out;
  - artificial grass, a tunnel, a ramp, jumps, a splash pool;
  - a shade sail, water bowls, a tap and a dog-waste bin.

### 2.4 The dogs' way in and out (Julie's choice)

- **Dogs arrive at the front door:** owners use the two drop-off stalls by the door.
- **The walk to the Commons:**
  - **A (recommended):** a walk-out gate at the yard's south-east corner, then a path 4 wide and 23 long across the grass to the Commons Loop and the lake path. It's new on the Commons, so it needs Julie's yes.
  - **B:** out of the front door, along Commerce Way's and the boulevard's sidewalks to the Loop (about 200). Nothing new.

### 2.5 The car park, shared

- **8 stalls**, 15 deep:
  - two for the daycare's drop-off, by its door;
  - one accessible, by the bank;
  - a turning space at the end.
- **One two-way drive of 12** from Commerce Way (a dropped kerb on the south sidewalk), clear of both lamps.
- **A bin store** at the car park's end.

### 2.6 Agreed with

- **Nobody yet:** designs only.
- **Before building:**
  - Gameplay, for the dogs and the walk (`DOG_WALKING_PLAN.md`: the dogs are Gameplay's);
  - T&L, for the drive;
  - Interior Design, for the insides.

## 3. The small business premises (site 22)

Drawn to Julie's decision (item 4, "Yes, share units"), with Executive Development's four points of 2026-12-30: the sign, the glass, identical units, and room at the doors and for work vehicles.

### 3.1 Where, and how big

- **One building of six units** on Commerce Way's south side (x 215 to 395, z −797 to −830), between Restaurant Row's drive and the offices (site 23).
- **Each unit is 30 wide, 33 deep and 14 high**, with a front walk of 6 to the sidewalk and a back walk of 6.
- **Behind: the car park**, 26 stalls (14 of them for work vehicles) and 6 loading bays:
  - **row A, next to the building:** for each unit, a stall, a loading bay of 12 × 22 at its roller door and a stall. That's 12 stalls, 2 of them accessible, all 22 deep, so the work pickup (21.1 long) and the van (19.65) fit.
  - **a two-way aisle of 16**, so a van can back into a bay;
  - **row B: 14 stalls for work vehicles**, 11 × 22 (the van is 8.73 wide, so its doors still open), then a turning head of 26 at the east end;
  - **a planted strip of 4** along the south edge, with maples in grates and three lot lamps.
- **Box trucks** (31 long) are longer than a bay. If a business needs one, T&L checks where it stands.
- **The way in:** the new drive at the west end (16, two way), shared with Restaurant Row's vans. It reaches both the lane and the car park's aisle.

### 3.2 The look

- **The front, on Commerce Way:**
  - pale stone piers and coping, a glazed shopfront with a double door (5 wide) in the middle of each unit;
  - one long dark bronze canopy;
  - a bronze **sign panel** over each unit (26 × 2.4), readable from the street;
  - **frosted glass** in every pane, the same for everyone;
  - the offices' colours, one tall storey.
- **The back, on the car park:**
  - light grey ribbed cladding over a charcoal brick base;
  - for each unit, a roller door of 10 × 10 and a staff door under a small canopy (its light glows by its material);
  - a high frosted window over the washroom and the unit's number.

### 3.3 Shared, as homes (Julie: "Yes, share units")

- **Several players have the same unit.** Each sees their own inside; only the owner and their guests go in.
- **Outside, everything is the same for everyone except the sign panel:**
  - each owner sees their own business's name on it;
  - everyone else sees the unit's number ("UNIT 3").
- **Frosted glass, front and back**, so nobody sees an inside that isn't theirs. The homes' glass fronts (which show the owner's real inside) aren't used here unless Interior Design finds a way that works with several owners.
- **Room at the doors for a few players at once:**
  - a landing of 12 × 6 at every front door, on the front walk, kept clear of the planters;
  - 8 × 6 of the back walk at every staff door.
- **The capacity:** six units are enough this way (Gameplay's count, `LANDSCAPING_AND_CAR_CARE_JOBS.md` section 8): 36 players a server, up to 72 businesses with a second each.
- **The home-buying code can be used again.**

### 3.4 One empty unit's shell, the same in all six

- **All six units are the same size and shape inside** (30 × 33, 14 high), not mirrored. Their doors, windows and services are in the same places, so one empty room serves them all, and each owner's own inside is set into it.
- **Fabric of the unit:**
  - a concrete floor, white painted block walls, steel roof beams;
  - four roof lights and four ceiling lights.
- **Doors and windows:**
  - the roller door and the staff door at the back;
  - the shopfront and its double door at the front;
  - frosted glass in every pane.
- **A washroom and a tea point** (sink, worktop, room for a fridge) in a 9 × 9 block, always in the back west corner; sockets along the walls.
- **About 30 × 24 of clear floor, 14 high inside:** room for shelving, a mezzanine later, or a van.
- **Nothing inside belongs to a kind of business** until Level 17's businesses are planned.

### 3.5 Agreed with

- **Nobody yet:** designs only.
- **Before building:**
  - Gameplay and Department 12, for the shared units (the sign and the door);
  - Interior Design, if it wants clear glass with several owners;
  - T&L, for the drive, the loading bays and the work-vehicle stalls.

## 4. Names: two each, checked against real companies

Each was searched on the web on 2026-12-30. "Near" means a different name close to it that a player might think of.

| Place | First idea | Second idea | What the search found |
|---|---|---|---|
| The coffee shop | **Bridge Square Coffee** | **Fountain Coffee House** | No business under the first. For the second, near names only: Fountains Coffee House (Bradford, UK) and the Fountain Coffee Room (a hotel's counter in Beverly Hills). |
| The bakery | **Morning Loaf Bakery** | **Bridge Square Bakery** | None found for either. Near: "The Bridge Bakery" is a US trademark, and there are bakeries called Bridge Bread (St. Louis) and Bridge Bakery (UK). |
| The trattoria | **Trattoria Fontana** | **Piazza Kitchen** | No exact match. Near: Trattoria alla Fontana (Venice), La Fontana (Maranello), Casa Fontana (Milan); Piazza (Kauai), Piazza Caffè (Santa Fe). |
| The grill | **Westbridge Grill** | **The Square Grill** | No business under the first (Westridge Grill is a pub in Rocky Mount). Near the second: Square Grill Brasserie, one restaurant in Bath, UK. |
| The bank | **First Westbridge Bank** | **Maplewood Savings Bank** | None found. Near: Westbridge Bank and Trust (Chesterfield, Missouri, taken over in 2010), and banks in towns called Maplewood. |
| The daycare | **Commons Dog Daycare** | **Lakeside Dog Daycare** | None found; only dog sitters' areas on Rover. |

**Rejected, because real businesses use them:**
- "The Corner Cup" (several coffee shops);
- "Sterling's" (Sterling Coffee Roasters, Portland);
- "Commons Grill" (Common Grill, Chelsea, Michigan);
- "Market Street Grill" (a Salt Lake City chain);
- "Maple Creek Savings" (a credit union's old name);
- "Paws on the Commons" (Paw Commons, a pet resort chain);
- "Muddy Paws" (a dog wash franchise).

The fronts in the pictures show only the kind of place ("COFFEE", "BAKERY", "BANK") until Julie picks.

## 5. The shared-library pieces each site needs

Interior Design plans the insides from this list.
- **Have:** already in the shared library or built in Westbridge.
- **Missing:** to be made once Julie has said yes. None has been made or generated.

Budgets: big pieces up to 10,000 triangles and the rest up to 4,000, textures 1024 or 512 (`SWAPPABLE_INTERIOR_STANDARD.md` section 4); each place under 2,000 parts.

### 5.1 Have

| Where | Pieces |
|---|---|
| **The coffee shop** | the Travel Center's coffee brewer, soda fountain, coffee bar, till (`TCPosTerminal`), checkout and coolers; the cake case (`CateringDisplay`); the bakery trays (`BakeryRollTray`, `BakeryLoafRow`, `BakeryBaguettes`); the café table and chair; a sofa, armchairs, house plants, the potted fern; the Morning Coffee print; a notice board |
| **The bakery** | Copper Spoon's deck oven, mixer and decorating bench; the cakes, cupcakes and macarons (`CateringCake…`); the cake case; the bakery trays; Maple Market's wooden bread racks (code, not a saved model yet); the shop counter (`Storefront.counter`) |
| **The trattoria and the grill** | the place settings with the Tableware glasses and cutlery; the catering chairs, chandelier, centerpieces, chafers and plates; the dining set and the round and long tables with cloths; the Olive Branch and Lemons prints; the kitchen's range, combi oven, fridges, microwave, taps, sinks, shelving, dish crates and glass racks |
| **The bank** | desks with one or two screens, the office desk, conference chairs, bookshelves, the table clock, the copier, paper and binders, document boxes, a bench, grab bars; designs to copy: Town Hall's counter with glass screens, the Enterprise Center's desks and registration counter |
| **The daycare** | the dog run's black railing and double gate; the dog-bag station, litter bin, picnic table, bench, lamp; the cleaning props; the shop counter and till |
| **The units** | the storefront pieces (display window, shop door, walls, sign); Commerce Park's wall kit and lights; washrooms (the Travel Center's, Sawyer's toilet and vanity), grab bars |
| **Outside, all three** | the café table sets (5.7 across), benches, lamps, bins, wheelie and recycling bins, bike hoops, planters and window boxes, striped awnings and canopies, beds, hedges and trees, Bridge Square's stone planters and black posts |

### 5.2 Missing

| Piece | For | Note |
|---|---|---|
| **A coffee machine** (espresso) | the coffee shop | the brewer is a filter machine |
| **A pastry case** | the coffee shop, the bakery | the cake case is a catering display |
| **Parasols** | the terraces | three colours |
| **Booths** and **bar stools** | the grill, the coffee shop's window bar | — |
| **A pizza oven** | the trattoria | wood-fired, round, tiled |
| **A grill station** | the grill | Copper Spoon's griddle, grill, fryers and hood are only parts inside its builder; saving them as pieces would cover it |
| **The proofer, rack oven and blast chiller** | the bakery | also only parts inside Copper Spoon's builder |
| **A menu board** and **a blade sign** | every place | one shared builder each |
| **A teller counter** with glass screens | the bank | copied from Town Hall's counter |
| **A cash machine** | the bank | — |
| **Queue posts** with a rope or belt | the bank | — |
| **A strongroom door** | the bank | closed, to look at |
| **Kennels**, **dog beds** and **toys** | the daycare | — |
| **Agility pieces** (tunnel, ramp, jumps) and **a splash pool** | the daycare's yard | — |
| **Dog bowls** | the daycare | `DogFoodBowl` and `DogWaterBowl` exist only as hidden "Candidate" pieces, still waiting for Julie to see pictures |
| **A shade sail** | the daycare's yard | — |
| **A roller door** | the units | only parts inside Commercial Motors' builder; one saved piece would serve all six |
| **Festoon lights** | the grill's terrace | glowing by their material |

## 6. Room for jobs

Room is left for these in the plans (the orange markers on each sheet). Gameplay's own list is asked for (below); nothing here sets pay, XP or customers.

| Site | Job | The room left |
|---|---|---|
| **Restaurant Row** | **Deliveries** (Level 18's "Restaurant Row Round" and "Meals Out", `LANDSCAPING_AND_CAR_CARE_JOBS.md`) | a van bay of 18 × 7 at every back door, a drop spot inside each door; the bakery's cake dispatch at its back door (the Cake job's cakes come from The Copper Spoon until the bakery is built) |
| | **Clean linens** | the same back doors, from the lane |
| | **Windows** | every shopfront, glass 1 to 10 high, from the frontage walk of 5 |
| | **Sweeping** | the frontage walk, the corner strip, the terraces |
| | **Terraces to wipe** | 30 tables, each reached from two sides (Sitting Area Care's cloth, `PARK_SHOP_SQUARE_JOBS.md`) |
| | **Bins** | a bin store in each back yard, to the lane |
| **The bank** | **Windows** | the arched windows (glass to 17: the pole below, a ladder above) |
| | **Sweeping** | the forecourt and the corner |
| | **A courier** | the staff door, from the car park |
| **The daycare** | **Dogs** | walking two dogs to the Commons and back (Gameplay's "Pet Shop Dogs", now the daycare's); filling the bowls, hosing the yard |
| | **Deliveries** | food and bedding at the door, from the drop-off stalls |
| | **Windows** | the long low windows |
| | **Sweeping** | the front strip, leaves in the yard |
| **The units** | **Windows** | six shopfronts from the front walk of 6 |
| | **Sweeping** | the front and back walks |
| | **Deliveries** | the roller doors, a loading bay of 12 × 22 each (a van or a pickup backs in) |
| | **Car care** | the units' cars and work vehicles (14 work stalls) can join the car care contract (section 8 of Gameplay's doc) |
| | **Grounds** | the planted strip: mowing and leaves |

**Gameplay's list:** asked for once Gameplay is out of Studio (World, 2026-12-30). Anything it needs that isn't in the plans is added before Julie's yes is acted on.

## 7. For Julie, in one list

1. **Restaurant Row:**
   - **the order along the row:** the coffee shop on the boulevard corner, then the bakery, the trattoria and the grill by the event space;
   - **the four looks:** red brick and green; cream and blue under a Dutch gable; ochre with arches and a tile roof; dark brick and black steel.
2. **The terraces on the square's south walk** (30 tables). The four movable benches go and two bins move 8 south, into the tree line.
3. **The service lane behind the row**, in from the boulevard and out by a new drive to Commerce Way, which the units share.
4. **Site 18:** the bank on the boulevard corner, the shared car park, and the daycare with its yard toward the Commons.
5. **The dogs' walk:** A, a gate and a 23-long path to the Commons Loop (recommended, new on the Commons), or B, the sidewalks (nothing new).
6. **The units:**
   - six of them on Commerce Way, the car park behind with a loading bay for each and 14 stalls for work vehicles;
   - shared as homes: the same outside for everyone except the sign, frosted glass, one empty room serving all six;
   - the car park's east end: a turning head (drawn), or a short link through to the offices' drive and Market Street (it touches the approved office park).
7. **A name for each place:** two each in section 4, or her own.
8. **The missing pieces in section 5.2:** made when she says yes to the sites. Each one new and generated needs her yes.
