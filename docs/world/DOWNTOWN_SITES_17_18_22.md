# Restaurant Row, the bank branch and pet daycare, and the small business premises (proposed)

**Julie, verbatim (2026-12-30, via Executive Development, `APPROVALS_2026-12-30.md` items 3 and 4):**
- "restaurant row - Coffee shop / 2 restaurants / bakery / bank branch / pet daycare - how many business can you fit in the small business premises ( or is this for the players businesses)"
- "Yes, share units"

There are three designs, in this order:
1. Restaurant Row (site 17): a coffee shop, a bakery and two restaurants;
2. the bank branch and the pet daycare (site 18), the daycare in the pet shop's place;
3. the small business premises (site 22): six units for players' businesses, shared as homes are.

**Status: all three approved as drawn.** Restaurant Row (picture 48, `APPROVALS_2026-12-31.md` item 6), the bank and the daycare (picture 49, item 8, with the dogs' path, item 9) and the small business premises (picture 50, item 13, decision 8). They're built in that order. Anything new (a 3D piece, a job, a price) still needs its own yes.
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
- six units of 30, clear of the offices' west walk;
- (Gameplay's list) each back yard's van bay, door, bins and bike stop sit side by side, so no van stands in front of a door; the bays take the van with 2 to spare; the clear 6 × 3 inside each back door lies in one room;
- the terrace rows are 8.8 apart and the café sets stay on the terrace; each terrace is one job of 6 to 8 tables;
- site 18's delivery bay fits a van or a pickup at the car park's end, about 10 from the daycare's staff door, and the bank's courier door opens off the car park's end;
- the dogs' gate and path are 6 wide, their 6 × 6 waiting place is in the yard, the paved pad goes round the splash pool and each bowl has 3 clear;
- the units' maples keep their leaves 2 above a van in row B.

The neighbours come from their own plans and builders (`BridgeSquarePlan.luau`, the greybox's `Build.luau`, Commerce Way as `CommercePark.luau` built it, `Commons.luau`, `office-park.luau`), not from Studio.

## 1. Restaurant Row (site 17)

### 1.1 Where, and how big

- **The site is 150 × 43** (x 40 to 190, z −905 to −862), on Bridge Square's south side, between the boulevard and the event space.
- **The four places face the square (north)**, each 33 deep:

| Place | Width | Where | Height |
|---|---|---|---|
| The coffee shop | 30 | x 40 to 70, on the boulevard corner | 24, two storeys |
| The bakery | 40 | x 70 to 110 | 20, a Dutch gable to 28 |
| The trattoria (Italian) | 40 | x 110 to 150 | 22, a tile roof to 27 |
| The grill | 40 | x 150 to 190, by the event space | 26 |

- **The order**, for Julie's choice: the morning places (coffee, bread) where people arrive from the boulevard, the evening ones by the event space.
- **In front:** a frontage walk of 5 in the square's pavers (z −910 to −905), then the terraces on the square's south walk.
- **Behind:** a back yard of 10, plain concrete, then the **service lane**. The yards, the lane and the drive are all at the sidewalks' height (0.8), level with the back doors and the corner strip: a van climbs once, over a sloped kerb at each street.
  - **Three van bays of 22 × 9** (the van is 19.65 × 8.73). The coffee shop and the bakery share one: in the coffee shop's 30, a 22-long bay, its door and its bins don't all fit. **Vans back into the bays** and leave forwards. Nose first doesn't fit.
  - For each place, side by side so no parked van covers a door: the back door (4 wide, 5 clear in front), a bike stop of 2 × 5 beside it, and a bin store.
  - The lane is 11 wide (z −862 to −851) and runs one way, east.
  - **In from the boulevard:** a right turn across its bike lane and east sidewalk. The lane's south corner there is cut back 16 along the lane and 4 along the boulevard: a taper from (40, −851) to the sidewalk, inside x 24 to 40, z −851 to −847. The sloped kerb is 15 wide (z −862 to −847). It all stays clear of site 34, which starts at x 45, z −850.
  - **Out by a new drive** (16 wide, x 196 to 212, two way) to Commerce Way. The lane's inside corner at the drive is cut back 3 (a taper, x 193 to 196, z −851 to −848). The planted strip beside the drive stops 3 short of the lane (at z −865), so a van backing into the grill's bay clears it. The drive takes one van at a time (two cargo vans side by side need 19).
  - **Both sidewalks run straight across the openings**, the boulevard's and Commerce Way's, in their own material and at their own height, with the street edge sloped. On asphalt the guide would count them as road. There's no zebra at either.
  - **Signs and paint:** at the boulevard, "Service lane · Deliveries only" with a one-way arrow; at the lane's east end, facing the drive, "No entry"; on the drive, before Commerce Way's sidewalk, a stop line and a stop sign; four one-way arrows on the lane.
  - **Checked by Transportation & Logistics** on paper ([RESTAURANT_ROW_VANS.md](RESTAURANT_ROW_VANS.md)). As first drawn, the cargo van couldn't turn into the lane or into the drive. The three cuts above are Executive Development's ruling of 2026-12-31, as small fits to the approved drawing. With them, the cargo van has 1.0 on the way in, 1.1 into the drive and 0.9 at all three bays, and the courier van 1.8 or more. Buildings, terraces and bays don't move.
  - When Westbridge has traffic, both openings become junctions: the boulevard's mouth in only, the drive both ways.
  - The same drive is the small business premises' way in (section 3).
- **Beside it:** at the west end, a paved strip of 10 on the corner (bike hoops, a bench, the corner kept open): the way on foot from the square to the back yards. At the east end, a planted strip of 6 (to z −865) and a walk.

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
  - three tall arched doors onto the terrace, dark green frames, lanterns. Each door has fixed side lights and a fixed fanlight (top at 11.3): door leaves aren't washed, the fixed panes are;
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
- **A clear 6 × 3 just inside each back door**, for deliveries in and out.
- **The way from the front door to the tables never goes behind a counter** (what blocked Julie at Brightwater Linen).
- **Built in Studio, in Edit, not saved (World, 2027-01-01, evening):** `RestaurantRow.build("Inside")` (tools/westbridge-build/RestaurantRowInside.luau) builds Interior Design's plan as drawn ([RESTAURANT_ROW_INTERIORS.md](RESTAURANT_ROW_INTERIORS.md), picture 51), with Gameplay's names for the wiping jobs ([RESTAURANT_ROW_NAMES.md](../gameplay/RESTAURANT_ROW_NAMES.md)). tests/restaurantrow-inside.luau checks it against the plan: every piece in its place, the clear areas at every door, front, back and inside, nothing solid within 5 over a seat or a table, the lights (8, 10, 11 and 12 inside; none in the shells; none casting shadows), each whole place at most 961 parts with the library's pieces as boxes. Where it reads the plan its own way:
  - the café tables are Bridge Square's, as on the terraces: 2.6 high, so 3.01 across (the plan's now, Interior Design's 3401a7c1);
  - the counter flaps are shut half doors (nobody's work is behind the counters), the staff doorways open under a header at the back doors' 8.4;
  - WB Grill's long high table is two `Table` models, one for each table for four;
  - Piazza Kitchen's two prints hang on its east wall over the way to the washroom, in the plan's places P24 and P25, 5.9 to 9 up;
  - the kitchens' own pieces (the rack oven, proofer, blast chiller, cold rooms, grill line, dish stations) are built from parts, as The Copper Spoon's are;
  - each washroom has one SawyerVanity, as in the Travel Center's restrooms, with a mirror and a hand dryer from parts; every toilet and vanity stands at its library size (SawyerVanity 2.9 × 2.1, SawyerToilet 1.6 × 2.9, as the Academy's plan records them), and the coffee's and the bakery's toilets face west in their south-east corners with a grab bar on the south wall (Interior Design's 93e49a10);
  - the highest top a player can reach is 4.4 up (the pastry cases, the grill's booth backs), 6.8 under the ceiling; everything taller stands in an unseen guard;
  - the herbs on Piazza Kitchen's pass are the library's HousePlant, 0.65 tall (balls stood for them, and didn't look real).
- **What Studio showed (2027-01-01, evening):**
  - the whole places are 445, 673, 956 and 739 parts, with 8, 10, 11 and 12 lights, none casting shadows; nothing is missing from the library;
  - on the real meshes no top a player can reach is over 4.5, in any of the four;
  - PropService fits the nook's two armchairs and side table and the three prints inside their places;
  - the espresso machine's group head and the till's screen face the barista;
  - 27 of the library's pieces were scaled down to fit their places (to 0.24 to 0.93 of the library's size): most are the cakes and pastries in the cases and windows, and also the two tills, the two combis, the deck oven and the dish and glass racks; the real sizes went to Interior Design, who kept them all but the racks (below);
  - the route finder's usual search (radius 1.75) doesn't fit six of the 4-wide doorways, as at the Community Center; the tight one (radius 1) walks all 16, front, back and inside, which is the one the trail takes for its last stretch; the two sidewalks the lane crosses keep the trail straight on the walk past their openings, both ways.
- **After the pictures (Interior Design's 4d174fa0), on disk, not yet in Studio:**
  - no grinder beside the espresso machine: from parts it read as a plain black block;
  - the dish stations' racks (P20, G17) are built from parts, as the library's stacks would have stood at a third of their size, like toys. Each is a grey plastic basket about 1.45 square and 0.4 deep, open-sided and walk-through, clear of the sinks: seven plates on edge at Piazza Kitchen, nine tumblers upside down at WB Grill. So 25 pieces are scaled down now.
- **What read as blocks in the pictures (Executive Development, 2027-01-01: props look real), now:**
  - the store shelves' goods: sacks with a gathered top and a printed band round them (coffee beans, flour, sugar), taped cartons with a label, round tubs with coloured lids, sleeves of cups, bottles with necks, and in Piazza Kitchen's dry store the library's rows of tins and jars (GroceryTinRow, GroceryJarRow, 0.55 high);
  - the bakery's cake boxes: each a body, a paler lid a little wider and a white ribbon both ways with a bow, on the wrapping counter and the dispatch table;
  - the wrapping counter's paper bags: a pile of six flat ones and one standing open, its top folded, printed in butter yellow; the scale has a display;
  - the hoods (WB Grill's black one, Piazza Kitchen's steel one): an open canopy with a skirt, a roof sloping to the room and a steel edge, the grease filters in panels under it slanting to the wall, a duct with a collar.
- **WB Grill's black paint is a warm charcoal now (Executive Development, 2027-01-01: "the dark blue wall pieces behind the line"):**
  - What read navy: in play, not only in Edit, the near-black rgb(32, 32, 34) SmoothPlastic read navy under the room's lights. That's the hood, the bar's front and flaps, the back bar's cabinet, the controls and the table bases. The washroom door (34, 34, 36) and the back door's leaf (the front's black steel, 42, 43, 47) read the same: those two were the tall dark pieces behind the line.
  - All are now rgb(56, 50, 46) Plastic, matte, with no reflectance (`L.blackPaint`, `L.doorBlack`, and `L.charcoal` for the grill's back door leaf). In play it reads a dark brown-grey beside the brick.
  - The back door's frame, push bar and canopy, and the whole front, keep the front's steel.
  - Still nearly navy in play by the door (Executive Development, 2027-01-01, picture 08b), and not from the paint (2027-01-02): the bar's side toward the door and the north faces of its end and half door face away from all 12 of the grill's lights (the bar's four pendants hang over its top at x 182.6, behind those faces), so only the outdoor light through the front glass reaches them, and that light is blue. A white test paint there reads blue-grey; (68, 54, 44), (84, 60, 44) and a dark oak Wood read the same navy black as (56, 50, 46), and so does a neutral tint on the front glass. So the charcoal stays. A small warm light by the door (the pendants' colour, 1.2, range 9, 8.5 up, at x 185, z -901.2, no shadows) makes those faces read warm charcoal. That would be the grill's 13th light, one more than the plan's 12, so it waits for Julie and isn't built. Pictures in Executive Development's notes (restaurant-row-turn-2027-01-02).
- **Piazza Kitchen's pizza oven (Julie, 2027-01-01: "too bumpy … keep it terracotta … remove the lumps"):** two smooth candidates, kept hidden in `ServerStorage.GrindLineAssets`. **Julie picked A, the one from parts ("i like oven a", APPROVALS_2027-01-01 item 12).** It stands in P16 now (in Studio, in Edit, 2027-01-02), from the builder (`pizzaOven` in `RestaurantRowInside.luau`), so a rebuild keeps it:
  - centred in its place (126.5, -876.0), its mouth to the dining room, at its own size, solid, its back against the back wall, the combi (P19) beside it and the back door's way clear;
  - an unseen guard over it from the hearth (3.35 up) to the ceiling, so nobody climbs the dome or stands on the arch;
  - its flue painted black, rgb(36, 33, 31) matte: the grill's charcoal read brown on it in play, and Metal reads brass on phones;
  - a warm light in its mouth (the plan's twelfth in Piazza Kitchen, 1.4, range 8, no shadows);
  - the kitchen's ways round it checked with Roblox's route finder (wide and narrow walkers): from the back door to the oven's mouth, the range, the pass, the cold room and Meals Out, all reached; about 4.4 of floor between the oven's front and the pass;
  - 87 parts with the guard and the light; Piazza Kitchen's inside 671 parts, 12 lights. `PizzaOvenSmoothCandidate` (B) stays hidden and unused.
  - `PizzaOvenSmoothPartsCandidate`: 85 parts, nothing uploaded, 6.00 × 7.50 × 6.15.
    - The base: brick, rgb(146, 94, 70), with a log store.
    - The hearth: pale limestone.
    - The drum and dome: one matte clay shell, rgb(172, 88, 60) Plaster.
    - The arched mouth: 44 segments of the same clay, with a soot lining.
    - A black flue.
  - `PizzaOvenSmoothCandidate`: one Studio mesh generation (not refused), one MeshPart with the generation's own mesh and texture, 5.45 × 7.50 × 5.42. Its dome is smooth, but its arch and base read lumpy and its clay a bright orange: a little toy-like.
  - Pictures from the front, three-quarter and close up, and each in its place in play, are in Executive Development's notes (oven-smooth-2027-01-01).
- **The bar stools stay in their own bright red: Julie likes it (Executive Development, 2027-01-01; APPROVALS_2027-01-01.md item 10).** No oxblood and no upload. The library's stool has no SurfaceAppearance: its colour is its TextureID, which a part's Color can't change. (A repainted copy of its picture, the seat in oxblood, was made offline and stays in Executive Development's notes, unused. The Output's "TexturePack … failed to upload" lines weren't from the tint tried earlier: Department 12 saw them before it was tried, and they come in Studio's plays since at least 2026-12-30.)
- **The bakery's beadboard and panelling are painted boards now (Executive Development, 2027-01-01: "counter planks that look rough"):** they were Roblox's WoodPlanks, which read rough grey weathered planks with nails, not the plan's "white beadboard front" and "powder-blue panelling". Now smooth paint, (246, 244, 238) and (178, 201, 218), with thin beads about every 0.5, a shade darker (216, 213, 204 and 150, 174, 194), 0.03 proud: on the fronts of the two displays and the two counters, the two pastry cases' bases and the side walls' panelling. The yellow panel beside the bread shelf is as planned: B9, the counter flap, Interior Design's "butter-yellow half door, 3 wide". Buttercup Bakery's inside is 581 parts, 10 lights.
- **The bakery's window boxes (Executive Development, 2027-01-01: real flowers, light on triangles):** the balls are gone. Each box holds Julie's window-box clumps, as the townhomes' do: the light phlox (pink-red and white, 1,466 triangles) between two light catmints (lavender, 1,493), at 0.6 of their bed heights, walk-through and tagged `FarPlant`. That's 12 clumps, about 17,800 triangles. In Studio since 2027-01-01, evening.
- **The bakery's walls are the warmer cream now, rgb(250, 222, 168) Plaster in place of (239, 227, 198): Julie's pick, "i like the khaki look" (APPROVALS_2027-01-01 item 13).** In Studio, in Edit, since 2027-01-02: `L.cream` in `RestaurantRow.luau`, and the bakery shell's 76 cream pieces repainted in place (the front wall, the gables, the back wall and the two party walls); nothing else in the Row used it. Picture from the street in Executive Development's notes (restaurant-row-turn-2027-01-02). How it was chosen: Set as swatches beside today's on the shaded front in a playtest (2027-01-01), today's reads a cool grey; (244, 224, 176) leaned khaki, the paler (250, 228, 192) and (252, 234, 206) still read grey, and (250, 222, 168) read the warmest and least green. One line in `RestaurantRow.luau` (`L.cream`).
  - Tried on the whole front in play (2027-01-01, evening), one picture each from the street:
    - today's (239, 227, 198) reads a pale grey;
    - (250, 222, 168) reads a warm sand;
    - a lighter, peachier (252, 224, 200) reads nearly as grey as today's.

### 1.4 The terraces

- **On the square's south walk** (z −926 to −911.5), the room Bridge Square kept "until the terraces come".
- **30 tables, 120 seats:**

| Place | Tables | Shade |
|---|---|---|
| The coffee shop | 6 | green parasols |
| The bakery | 8 | blue parasols |
| The trattoria | 8 | cream parasols |
| The grill | 8 | a black steel frame with festoon lights (glowing by their material) |

- **Two rows of tables 8.8 apart** on every terrace, so each table is reached from both sides: the café sets (5.7 across) leave 3.1 between the rows. Chairs walk-through, as inside.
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
- **No climbing (found in Studio, 2027-01-01):** the awnings and canopies, front and back, the trattoria's balconies and the blade signs are walk-through, so nobody stands on one. From a terrace table a player could jump onto an awning, from the bins onto a back door's canopy, and from a door's jamb or the festoon frame onto a balcony, then climb by the sills and ledges above to a roof. Checked by every top a player fits on, with the game's jump (6.4 up, 8 across): no roof can be reached; the highest is a grill window's sill (13.8, from the festoon frame's rails), a dead end. No door has a sill: the trattoria's base course stops at its arched doors, the grill's plinth at its door.
- **For the jobs (Gameplay):**
  - each place its own model, its fixed panes named "Glass", so a job counts only its own windows;
  - panes are washed where their tops are 12 or lower (the game has no ladder; a taller pane is left out whole);
  - awnings and canopies over windows no more than 6 deep;
  - nothing in the first 4 of the frontage walk from the glass (planters, boards, benches);
  - swept floors no darker than about RGB 145, ways of 5 or more;
  - a WorkEntrance at the front door the player should use;
  - every door a job goes through 4 wide (the guide's usual search needs 3.5), the back doors too.

### 1.7 Agreed with

- **Transportation & Logistics:** the vans' turns, with three kerbs moved (1.1; [RESTAURANT_ROW_VANS.md](RESTAURANT_ROW_VANS.md)).
- **Interior Design:** the insides ([RESTAURANT_ROW_INTERIORS.md](RESTAURANT_ROW_INTERIORS.md)).
- **Gameplay:** the job list came on 2026-12-30 and is drawn in (section 6).

## 2. The bank branch and the pet daycare (site 18)

### 2.1 Where, and how big

- **The site is 145 × 53** (x −190 to −45, z −748 to −695): Commerce Way's south side, between Commerce Park's east lot and the boulevard, the Commons behind.
- **From east to west:**
  - the **bank branch**, 49 × 40, on the boulevard corner;
  - a **shared car park**, 43 wide;
  - the **pet daycare**, 46 × 24, with its **play yard** of 50 × 22 behind it, toward the Commons.
- **In front:** a strip of 6: paved before the daycare and the bank, beds before the car park. The daycare's long windows are washed from the paving (2.5 to 5 out), never from a bed.
  - Commerce Way's two south-walk lamps step back into it, as agreed on 2026-12-24 (`STREET_LAMPS_PLAN.md`).
  - The bank's lamp also moves 2 west, so it stands before a pier, not a window.

### 2.2 The bank branch

- **The look** (Downtown's civic face, as Town Hall and the Enterprise Center):
  - limestone over a charcoal granite base, 30 high;
  - four tall arched windows with bronze frames, a bronze bar across each at 11.6: the panes below are washed from the walk, the arch above is its own piece and stays clean;
  - a columned porch with a clock in its pediment, bronze doors;
  - the name cut in the frieze (Merriweather, as Town Hall's);
  - a cornice and a balustrade.
- **A cash machine** on the boulevard face, near the corner.
- **Inside:**
  - the banking hall, with a lobby inside the doors and a waiting bench;
  - three teller windows behind glass screens;
  - two advisers' glass offices;
  - the strongroom door (closed, to look at), the back office, a staff room and a washroom;
  - the courier's door on the west side, by the strongroom, off the car park's end. It stays 3 wide (the wall ends there); the parcel is handed over on a clear spot just outside;
  - the queue posts walk-through (the banking hall is swept).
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
  - the staff room and washroom, its door (4 wide) on the east side, about 10 from the car park's delivery bay.
- **The yard:**
  - fenced 5 high (the dog run's black railing);
  - two gates in a row from the building, so no dog slips out;
  - artificial grass, a tunnel, a ramp, jumps;
  - a splash pool on a paved pad of 11 × 8 (the yard washer works on paving, not on artificial grass);
  - a shade sail, a tap and a dog-waste bin, and water bowls with 3 clear before each.

### 2.4 The dogs' way in and out (Julie's choice)

- **Dogs arrive at the front door:** owners use the drop-off space along the daycare's walk.
- **The walk to the Commons:**
  - **A (recommended):** a walk-out gate at the yard's south-east corner, then a path across the grass to the Commons Loop and the lake path. The gate and the path are 6 wide, the path 23 long. It's new on the Commons, so it needs Julie's yes.
  - **B:** out of the front door, along Commerce Way's and the boulevard's sidewalks to the Loop (about 200). Nothing new.
- **Where two dogs wait:** a clear 6 × 6 by the walk-out gate (A), or beside the front door, not in its way (B). If the dogs are collected in the yard, no job uses the two gates in a row.

### 2.5 The car park, shared

Julie, verbatim (2026-12-31, `APPROVALS_2026-12-31.md` item 15): **"Yes, five spaces"**. It's plan A of Transportation & Logistics' check ([BANK_AND_DAYCARE_VANS.md](BANK_AND_DAYCARE_VANS.md)). As first drawn, parked cars stood in the drive of 12 and the cargo van couldn't reach the bay.

- **5 spaces and a delivery bay of 11 × 22:**
  - **one drop-off space** for the daycare, parallel to the drive along the daycare's walk (x −137 to −129, z −742 to −725);
  - **the east row's four**, 15 deep, the first accessible, by the bank, as before;
  - **the delivery bay at the car park's end** (x −132 to −121, z −718 to −696): a van (19.65) or a pickup (21.1) with the daycare's food and bedding, about 10 from its staff door (9.4 from the bay's corner), or the bank's courier, across the end to its side door.
- **Deliveries back in from Commerce Way and drive out forwards**, in one go each way. The car park's end is too short to turn a van round. A drop-off car gets in and out while a van stands in the bay.
- **One two-way drive of 16** (x −125 to −109) from Commerce Way, its two corners at the road cut back 4. Commerce Way's south sidewalk runs straight across it in its own material and at its height, its kerb sloped. Both lamps stay clear: the one at x −132 is 2.4 from the cut corner where it stands now, and further once it moves into the strip.
- **A bin store** at the car park's end.
- **The front strip's bed west of the drive** is 12 long (x −137 to −125). It was 16 before the drive widened; nothing built is touched.
- When Commerce Way has traffic, the drive becomes a junction, both ways, giving way to the sidewalk and the bike lane.

### 2.6 Agreed with

- **Transportation & Logistics:** the deliveries, plan A (2.5; [BANK_AND_DAYCARE_VANS.md](BANK_AND_DAYCARE_VANS.md)).
- **Interior Design:** the insides ([BANK_AND_DAYCARE_INTERIORS.md](BANK_AND_DAYCARE_INTERIORS.md)).
- **Before building:** Gameplay, for the dogs and the walk (`DOG_WALKING_PLAN.md`: the dogs are Gameplay's).

### 2.7 Built on main, not in Studio yet (World Development, 2027-01-02)

The outside, from the approved drawing (picture 49), plan A and the nine pieces. The builder is `tools/westbridge-build/BankAndDaycare.luau`; its test is `tests/bankanddaycare.luau` (15 checks, part of `lune run tests/run`). Nothing has gone into Studio, nothing was uploaded or generated, and no tree comes out. The insides come next, in a module of their own from Interior Design's plan, as Restaurant Row's did.

- **Four sections, each built on its own:**
  - **Shell:** the two buildings, their doors and the cash machine.
  - **Site:** the front strip, the corner, the two lamps, the lawns and the bank's garden.
  - **CarPark:** plan A.
  - **Yard:** the daycare's yard and the path to the Loop.
- **Nothing is moved out of the way.** If anything stands where a section goes, that section isn't built, and the report names the thing and where it stands. There are two smaller cases:
  - Something in the path's place stops only the path.
  - Something other than a tree in the corner leaves only the corner unpaved.
- **What it sets aside, never deletes:** the greybox's site 18, Commerce Way's two lamps at x −132 and −52, and the piece of the south walk where the drive crosses. `remove()` puts them all back.
- **Part counts in the test (the library's pieces are single boxes there):**

  | Built | Parts |
  |---|---|
  | The bank | 448 |
  | The daycare, yard included | 413 |
  | The strip and lawns | 96 |
  | The car park | 53 |

  Neither building has a light of its own. The two lamps are the site's only lights, with no shadows.
- **How the drawing was read:**
  - **The heights are the drawing's, from the ground.** The walk's top is at 0.8. Gameplay's bar at 11.6 leaves the lower panes' tops at 11.45, so they're washed. The arch pane above starts at 11.85 and is left out, like the doors' fanlight. That makes 8 washed panes of 13 in the bank, and all 4 of the daycare's.
  - **The bank's floor is at the porch's 1.6,** a step of 0.4 from the walk and 0.4 more to the landing. The daycare's floor is at the walk's height.
  - **The front strip runs from the walk's back edge (z −749),** so no 1-stud gap is left between the walk and the site.
  - **"Two gates in a row":** the yard door first, then a gate 3 out between two short railings. That's Interior Design's Y2, 6 × 3.
  - **The gates are closed and solid:** the pen's gate and the walk-out gate both stay like the dog run's until the dogs' jobs are approved. The dogs' 6 × 6 stays clear.
  - **The corner:** paved to the boulevard's sidewalk. The street tree at (−37, −735) keeps its place in a 4 × 4 pit.
  - **The lamps:** they stand at the drawing's spots. One is at (−132, −745.5) in the bed, on a small pad; the bank's is at (−54.25, −745.5), before the pier.
  - **The lettering:**
    - FIRST WESTBRIDGE BANK on the front frieze, in Merriweather.
    - DOGGIE DAYCARE on the timber sign, in Fredoka One.
    - Plates for the cash machine, the courier's door ("DELIVERIES"), the accessible space and the drop-off.
    - No words painted on the ground.
  - **The clock** reads 3 o'clock, as drawn.
  - **The library's pieces:**
    - The cash machine stands 0.35 out from the boulevard wall, its back in Interior Design's cupboard (B11).
    - The tunnel lies straight in Y5.
    - The tap is on the back wall by the bowls.
    - The bag station, which has its own bin, is by the walk-out gate.
    - The bowls are marked places, pictures first, as Restaurant Row's are.
  - **No Metal and no Fabric anywhere.** The bronze and the black steel are painted.
  - **Awnings and canopies are walk-through,** 3.5 and 2.2 deep.
  - **No WorkEntrance yet:** every way in must name a customer's address (Gameplay's Level 11 test), and these places have no customers yet. `BD.ENTRANCES` keeps the two front doors' spots for Gameplay to tag once they do, as Restaurant Row's came with Level 18.
- **The test checks:**
  - every door is open at Interior Design's span, and walk-through;
  - no wall stands inside Interior Design's inside faces;
  - the car park and the drive are clear from 1.05 up (the bin store aside);
  - the kerb is sloped, in the walk's own material;
  - the path runs from 0.8 at the gate to 0.3 at the Loop;
  - attributes are 50 characters at most;
  - a second build gives the same result;
  - `remove()` leaves the world as it was;
  - something in the way stops its section and is named.
- **For Julie (through Executive Development):** the drawing shows only the bank's front. As built, its boulevard face (40 long, 27 high) and its back toward the Commons are plain limestone over the granite, the boulevard face with just the cash machine. *Recommended:* blind arches like the front's on those two faces (the same surrounds and keystones, the stone set back, no glass). Nothing inside or in the window jobs would change, and they'd add about 100 parts. Nothing is built for it until she says.

## 3. The small business premises (site 22)

Drawn to Julie's decision (item 4, "Yes, share units"), with Executive Development's four points of 2026-12-30: the sign, the glass, identical units, and room at the doors and for work vehicles.

**Status: approved as drawn on picture 50** (Julie, `APPROVALS_2026-12-31.md` item 13, decision 8). The turning head at the east end stays as drawn. It's built after Restaurant Row and the bank and daycare. Transportation & Logistics checks the vans' turns here before it's built. Any new 3D piece, such as the roller door, goes to Executive Development first, for Julie.

### 3.1 Where, and how big

- **One building of six units** on Commerce Way's north side (x 215 to 395, z −797 to −830), between Restaurant Row's drive and the offices (site 23).
- **Each unit is 30 wide, 33 deep and 14 high**, with a front walk of 6 to the sidewalk and a back walk of 6.
- **Behind: the car park**, 26 stalls (14 of them for work vehicles) and 6 loading bays:
  - **row A, next to the building:** for each unit, a stall, a loading bay of 12 × 22 at its roller door and a stall. That's 12 stalls, 2 of them accessible, all 22 deep, so the work pickup (21.1 long) and the van (19.65) fit.
  - **a two-way aisle of 16**, so a van can back into a bay;
  - **row B: 14 stalls for work vehicles**, 11 × 22 (the van is 8.73 wide, so its doors still open), then a turning head of 26 at the east end;
  - **a strip of 4** along the south edge, with maples in grates and three lot lamps: nothing to mow, only leaves. The maples keep their leaves above 10, clear of the vans in row B (7.26 high); at Star Laundry, leaves down to 4.63 cost a stall.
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

- **Julie:** approved as drawn (see the status above).
- **Gameplay:** the names the game looks for, at the doors and on the sign, given 2026-12-31 (section 3.6).
- **Before building:**
  - Department 12, for the sign as the phone shows it;
  - Interior Design, if it wants clear glass with several owners;
  - T&L: done on paper 2026-12-31 ([BUSINESS_UNITS_VANS.md](BUSINESS_UNITS_VANS.md)). Row A's stalls are for cars, and work vehicles back in.

### 3.6 What the game looks for: the doors, the sign and the floor (Gameplay, 2026-12-31)

The company server (`docs/business/COMPANY_STEP_1.md` section 8; `Config/Companies`: `UNIT_PLACE`, `REACH` 8, `NEAR` 14) needs these from the first build, so nothing has to be rebuilt later. They're names only: how the units look, and any new piece such as the roller door, still go through Executive Development for Julie.

The units are numbered from the west: **Unit 1 is x 215 to 245 and Unit 6 is x 365 to 395.** Below, "+15" means 15 east of that unit's west wall. The front faces +z, onto Commerce Way.

| What | Name, tag and attributes | Where and how |
|---|---|---|
| **Each unit** | A Model named `Unit1` to `Unit6`, **tagged `BusinessUnit`**, with `Unit` = "Unit3" | It holds everything of that unit below. |
| **Its floor** | A part **named and tagged `UnitFloor`**, with `Unit` = "Unit3" | One part for the whole inside, its top at the floor. The code uses it to tell whether somebody is inside, so a door never shuts an owner in. The owner's own inside is set on it. |
| **The door point** | A part named `ServicePoint`, with `PlaceId` = "BusinessUnits" and `Service` = "Unit1" to "Unit6" | **One per unit, at the front only.** The code takes the first point it finds for each unit, so a second one could win by chance. 4 × 4 and 6 high, centred at +15, z −794, on the landing (z −796 to −792, y 0.8 to 6.8). Anchored, invisible; CanCollide, CanTouch and CanQuery off; no shadow. Units are 30 apart, so neither the button (8) nor the card (14) ever reaches another unit's point. |
| **The front double door** | Two leaf Models, `Door` › `Front` › `West` and `Door` › `Front` › `East`, each **tagged `UnitDoor`**, with `Unit` = "Unit3" and `Door` = "Front" | The opening is +12.5 to +17.5. West leaf +12.5 to +14.95, east leaf +15.05 to +17.5, each 2.45 long: **the free edges are 0.1 apart.** The game's double-door rule (Util/DoorPairs) pairs leaves up to 0.3 apart, but exactly 0.3 rounds to 0.30005 at Units 2 to 6 and they'd get two buttons; 0.1 pairs all six and reads as a shut door (the town's others are 0.06 and 0.12). Each leaf is a Model with an upright `Hinge` part and a `Slab` part directly in it, and its glass and handles welded in, as the town's working doors have. **The middle of each Hinge sits on the leaf's outer edge, +12.5 and +17.5**: the rule measures from there, so a Hinge set inward widens the gap it sees. Only the leaf Models carry `UnitDoor`, not `Door` or `Front` above them. **Both swing into the unit:** `OpenAngle` = 90 on the west leaf, −90 on the east. |
| **The staff door** | One leaf Model, `Door` › `Staff`, **tagged `UnitDoor`**, with `Unit` = "Unit3" and `Door` = "Staff" | The opening is +23 to +27 in the back wall. It's built like the front leaves and hinged at its east side (+27), so it swings in against the east wall: `OpenAngle` = 90. The code opens the front first, but this leaf works from the first build. |
| **The sign** | A part **named and tagged `UnitSign`**, with `Unit` = "Unit3". On it, a SurfaceGui `Sign` with one TextLabel `Name` reading "UNIT 3" | This is the bronze panel over the front (26 × 2.4), with the SurfaceGui on the face toward Commerce Way. The label fills the panel apart from a margin of 0.2 all round (`UDim2.fromScale(0.985, 0.83)`, centred). Nothing else in that SurfaceGui shows the number. The owner's code puts in their company's name, which is up to 20 letters, and fits it to the label. The tag lets the phone find the panel again when that part of town streams back in. |
| **The roller door** | No tag | It stays shut. |
| **The number at the back** | No tag | It's the same for everyone, so it isn't in the sign's SurfaceGui. |

- **No `Door` and no `HomeDoor` tag on these doors.** DoorService opens every `Door` for everybody. InteriorDraw looks for `HomeDoor` when it does the homes' metal.
- **Built shut and solid.** The owner's own screen opens the doors, as with the homes.
- **How the angles turn:** DoorService's rule, about the hinge's own Y axis. Every `Hinge` is built square, not rotated, so a positive angle turns +x toward −z. So the front leaves open inward (−z) and the staff door opens inward (+z).
- **Room inside:**
  - 3 kept clear inside the front door (z −797 to −800, +12.5 to +17.5); each leaf is 2.45 long.
  - The staff door's swing and 3 beyond it kept clear (+23 to +27, z −830 to −823).
  - Both are clear of the washroom and tea point in the back west corner.
- **Attributes stay short:** each string is at most 13 letters, well inside Roblox's 50.

## 4. Names: two each, checked against real companies

### 4.1 Julie's names (2026-12-30, `APPROVALS_2026-12-30.md` item 8; 2026-12-31, `APPROVALS_2026-12-31.md` items 3 to 5)

**Julie, verbatim, 2026-12-30:** "Piazza Kitchen, Westbridge Grill, Doggie Daycare, First Bank, Fountain coffee"

**Julie, verbatim, 2026-12-31:** "Buttercup Bakery" (item 3); "yes use First Westbridge Bank" (item 4); "lets change westbridge grill to WB Grill" (item 5). All six places now have names.

| Place | Name | Where it stands |
|---|---|---|
| The coffee shop | **Fountain Coffee** | named |
| The bakery | **Buttercup Bakery** | named 2026-12-31. A few small real bakeries use the name or one like it (Buttercup Bakery in DeLand, Florida; Buttercup Bake Shop in New York), so the sign gets a look of its own and copies none of theirs. |
| The trattoria (Italian) | **Piazza Kitchen** | named |
| The grill | **WB Grill** | named; Julie changed it from Westbridge Grill on 2026-12-31 |
| The bank | **First Westbridge Bank** | named 2026-12-31, in place of "First Bank", which several real US banks use (some hold trademarks on it or on FirstBank). On the phone, the app stays "Wallet". |
| The pet daycare | **Doggie Daycare** | named |

- **Checked (Executive Development, on the web, 2026-12-30):** "Doggie Daycare" is a plain description that many kennels use; Mattel's registered "Doggy Daycare" is for dolls and toy figures, not games. No coffee company called just "Fountain Coffee" was found, and an old "Fountain Coffee Co." trademark is cancelled.
- **Naming the places isn't a yes to the drawings:** site 17's drawing (picture 48, section 1) was approved separately on 2026-12-31 (`APPROVALS_2026-12-31.md` item 6). Sites 18 and 22 are still designs, and nothing is built yet.
- **The pictures (48 to 50) aren't redrawn for the names.** They still show only the kind of place ("COFFEE", "BAKERY", "BANK"). The names go onto the signs when the places are built.

### 4.2 The ideas offered, two each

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

Julie took Piazza Kitchen, Westbridge Grill (renamed WB Grill on 2026-12-31) and First Westbridge Bank from these. She gave her own names for the coffee shop, the bakery and the daycare (section 4.1).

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
| **Queue posts** with a rope or belt | the bank | walk-through, since the banking hall is swept (Gameplay) |
| **A strongroom door** | the bank | closed, to look at |
| **Kennels**, **dog beds** and **toys** | the daycare | — |
| **Agility pieces** (tunnel, ramp, jumps) and **a splash pool** | the daycare's yard | — |
| **Dog bowls** | the daycare | `DogFoodBowl` and `DogWaterBowl` exist only as hidden "Candidate" pieces, still waiting for Julie to see pictures |
| **A shade sail** | the daycare's yard | — |
| **A roller door** | the units | only parts inside Commercial Motors' builder; one saved piece would serve all six |
| **Festoon lights** | the grill's terrace | glowing by their material |

## 6. Room for jobs

Room is left for these in the plans (the orange markers on each sheet). They come from Gameplay's list (2026-12-30): ideas to leave room for, none approved. Nothing here sets pay, XP or customers.

### 6.1 What Gameplay's list changed in the plans

| # | Gameplay asked | Drawn |
|---|---|---|
| 1 | Restaurant Row's van bays (18 × 7) are too small for the van (19.65 × 8.73): about 22 × 9 | Bays of 22 × 9. The back yards are 10 deep (they were 8), so the places are 33 deep (they were 35) and their back rooms 2 shorter. |
| 2 | The coffee shop's van covered half its back door; a 22-long bay, the door and the bins don't fit in 30 | The coffee shop and the bakery share one bay; every back door, bike stop and bin store sits beside the bays, never behind one. |
| 3 | The terrace rows 7 apart: a table can't be reached from both sides | The rows 8.8 apart (they still fit the 14.5); chairs walk-through. |
| 4 | The bank's windows: glass to 17, and the game has no ladder | A bronze bar at 11.6 in each: the panes below are washed, the arch above is its own piece and stays clean. |
| 5 | The daycare's long windows: the strip in front was a bed | The strip before the daycare paved, 6 deep; the panes' middles are at 4.2 and 8.2. |
| 6 | Site 18's stalls are 15 deep: no van or work pickup fits | A delivery bay of 11 × 22, now at the car park's end, with 5 spaces (Julie, item 15; 2.5). |

### 6.2 The jobs, site by site

| Site | Job | The room left |
|---|---|---|
| **Restaurant Row** | **Deliveries in** (Level 18's "Restaurant Row Round", clean linens) | the three van bays of 22 × 9; a clear 6 × 3 just inside each back door |
| | **Deliveries out** ("Meals Out", the bakery's cakes) | the same back doors, a bike stop of 2 × 5 beside each; the corner strip (10 wide) is the way on foot from the square to the back yards |
| | **Windows** | the shopfronts from the frontage walk of 5, nothing in its first 4; panes with tops at 12 or lower, among them the trattoria's fixed side lights and fanlights (door leaves aren't washed) |
| | **Terraces to wipe** | each place's terrace its own job (6 to 8 tables), the rows 8.8 apart |
| | **Sweeping** | the frontage walk and the corner strip, not between the terrace tables |
| | **Back yards to wash** (new) | plain concrete, clear when no van is there |
| | **Inside** (new: sweep, wipe the tables, as at The Copper Spoon and the Travel Center) | aisles of 6, doors of 4, in by the front door (a WorkEntrance), never behind a counter |
| **The bank** | **Windows** | the lower panes, to 11.6 under the bronze bar, from the walk |
| | **Sweeping** | the forecourt and the corner; inside, the banking hall (its queue posts walk-through) |
| | **A courier** | the car park's delivery bay, then its side door off the car park's end |
| **The daycare** | **Dogs** (Gameplay's "Pet Shop Dogs", now the daycare's) | two dogs wait on a clear 6 × 6, by the walk-out gate (A) or beside the front door (B); for A, the gate and the path 6 wide |
| | **Bowls** | 3 clear before each, in the yard and inside |
| | **The yard** | the washer on the paved pad round the splash pool (it doesn't work on artificial grass); leaves in the yard |
| | **Deliveries** | the delivery bay, about 10 from its staff door |
| | **Windows** | the long low windows, from the paved front |
| | **Sweeping** | the front strip |
| **The units** | **Windows** | six shopfronts from the front walk of 6 |
| | **Sweeping** | the front and back walks |
| | **Deliveries** | the roller doors, a loading bay of 12 × 22 each (a van or a pickup backs in) |
| | **Car care** | in the 11-wide work stalls (a car needs 2 clear all round; a van an empty stall beside it): the units' cars and work vehicles can join the car care contract (section 8 of Gameplay's doc) |
| | **Grounds** | the strip's trees in grates: leaves only, nothing to mow |
| | **Inside** | none until Level 17's businesses are planned |
| **All three** | **Bins** | the bin stores are there to look at; the game has no bins job today, so one would be new work |

## 7. For Julie, in one list

1. **Restaurant Row:**
   - **the order along the row:** the coffee shop on the boulevard corner, then the bakery, the trattoria and the grill by the event space;
   - **the four looks:** red brick and green; cream and blue under a Dutch gable; ochre with arches and a tile roof; dark brick and black steel.
2. **The terraces on the square's south walk** (30 tables). The four movable benches go and two bins move 8 south, into the tree line.
3. **The service lane behind the row**, in from the boulevard and out by a new drive to Commerce Way, which the units share. The back yards with three van bays of 22 × 9 (the coffee shop and the bakery share one).
4. **Site 18:** the bank on the boulevard corner, the shared car park (6 stalls and a delivery bay), and the daycare with its yard toward the Commons.
5. **The dogs' walk:** A, a gate and a path, both 6 wide, the path 23 long, to the Commons Loop (recommended, new on the Commons), or B, the sidewalks (nothing new).
6. **The units:**
   - six of them on Commerce Way, the car park behind with a loading bay for each and 14 stalls for work vehicles;
   - shared as homes: the same outside for everyone except the sign, frosted glass, one empty room serving all six;
   - the car park's east end: a turning head (drawn), or a short link through to the offices' drive and Market Street (it touches the approved office park).
7. **The two names still open** (section 4.1): the bakery's (Morning Loaf Bakery, Bridge Square Bakery, or her own) and the bank's (asked back; First Westbridge Bank suggested). Fountain Coffee, Piazza Kitchen, Westbridge Grill and Doggie Daycare are named.
8. **The missing pieces in section 5.2:** made when she says yes to the sites. Each one new and generated needs her yes.
