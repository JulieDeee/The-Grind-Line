# Westbridge's outdoor spaces and the corner shop (proposed)

**Julie, verbatim (2026-12-27, via Executive Development):** "lets build the outdoor spaces and the corner shop".

There are three designs, in this order:
1. the neighbourhood park inside Willow Crescent;
2. the corner shop (site 30);
3. Bridge Square (site 15).

**Status: designs only.** Nothing goes into the map until Julie has said yes to the pictures.
- Each design goes to Executive Development as soon as it's ready.
- The rules: no greybox piece is deleted (each moves to `ServerStorage.GreyboxReplaced`), Lighting is untouched, and there are no uploads or Creator Store models without Julie's yes.

## 1. The park inside Willow Crescent

**Picture:** [westbridge/43-willow-crescent-park.svg](westbridge/43-willow-crescent-park.svg), the plan from above. The 3D preview pictures come at World's next Studio turn (section 1.6).

**The numbers and checks:** `lune run tools/westbridge-plan/willow-park` prints every size below and checks them:
- every tree, lamp and bin is on the park's ground and clear of the sidewalks;
- the lawns' mowing rectangles stay off every walk;
- every bench, bin and lamp stands on a hard surface or on a pad joined to a walk's edge, so nothing stands out on a lawn;
- there are at most 16 lights.

### 1.1 The ground

- **It's the whole inside of the crescent:** inside the inner sidewalk's back edge (13 from the crescent's centre line) and north of Market Street's north sidewalk (z −1,056).
  - That's about 32,500 square studs, 8,126 mowing marks.
  - It's 209 wide at its widest and 186 from Market Street to the north tip. It narrows to 140 along Market Street.
- **The greybox's slab** (152 × 120, the "4,560 marks") is only its middle. It's set aside when the park is built.
- **Nothing goes on the street, the homes' sidewalk or any lot.**

### 1.2 What's there

| | Size | What it is |
|---|---|---|
| **The loop** | 481 a lap, 6 wide | Warm pavers on a rounded rectangle round the middle, so four dogs or two runners pass a bench |
| **Four walks in** | 5 wide | The south gate from Market Street, at the middle of the frontage; west opposite home 1; east opposite home 9's front walk; north between homes 5 and 6 |
| **Three crossings** | 6 wide | Over the crescent's street where the west, north and east walks meet it, with a kerb ramp each side (Gameplay: the dog walks go home that way). They land on the homes' sidewalk at home 1's front (−502, −1,094), between homes 5's and 6's drives (−379, −1,267) and at home 9's front (−248, −1,147). Each is 3 or more along the street from every kerb cut (west 9.2, north 7.7, east 10.6), and the homes' side's ramps leave the sidewalk's back 0.8, where the front walks and drives meet it (Residential). The north crossing sits midway between the two drives, so the north walk meets it 7 along the park's sidewalk |
| **The axis walk** | 5 wide | Crosses the middle from the south gate to the north garden, so the sign, the lawn and the garden line up |
| **The south gate** | 24 × 10 forecourt | Pavers off Market Street's sidewalk, the park sign on sandstone piers, and a dense sandstone-edged bed each side of the walk (8 × 6), its edge the walk's edge so it's reached from the walk |
| **The open lawn** | 32 × 117, plus 21 × 75 | West of the axis: games, picnics on rugs, events |
| **The east lawn** | 73 × 117 less the playground | East of the axis |
| **The playground** | 52 × 42 | In the loop's south-east corner, on a poured rubber surface with a low kerb, its outer corner rounded with the loop and its other two edges the lawns' mowing edges: a wooden tower with a slide, a two-seat swing set and two spring riders, with three benches on the rubber's edge facing in |
| **The dog run** | 20 × 62 | On the west side, opposite homes 1 to 3 (where Pearl, Rusty and Maggie live). A 4-high black railing, a double gate, two maples for shade and a bench. A paved pad from the loop to the gate holds the bag dispenser, a bin and a lamp |
| **The picnic grove** | 3 tables | On the east side under maples and an oak, by the east walk |
| **The north garden** | round bed, 8 across | At the axis's north end, in a paved circle 16 across that the north walk runs into, with two benches on the paving |
| **Benches** | 12 | Beside the loop facing the lawns, at the playground, in the dog run, at the north garden. Each on a paver pad joined to the walk's edge (or on the playground's rubber), so no strip of grass is left behind one (Gameplay) |
| **Lamps** | 11 | Westbridge's street lamp at 0.75 (9.8 high) outside the loop's four corners, where the walks meet the loop, at the gate, the playground and the dog run's gate, each on a small pad joined to a walk. One light each, range 18, no shadows (the rule: at most 16, none casting shadows) |
| **Litter bins** | 6 | Beside benches, on their pads |
| **Trees** | 22 | Section 1.4 |

### 1.3 What players can do there

- **Walk and run:** the loop is a 481-stud lap, and every walk joins a sidewalk.
  - The loop could be a lap for Westbridge's run club; that's Gameplay's call.
- **Walk dogs:** Gameplay's two neighbourhood dog walks (Level 13 and 15) already go round the crescent. Once the park is built, their favourite places move into it, seven by name so the walks can vary (Gameplay, 2026-12-28): the park gate, the dog run's gate, the loop's north side, the loop's east side, the playground's south side (−330, −1,087), the big oak (−436, −1,083) and the bench at (−418, −1,207). The dogs stay on their leads, the dog run is a stop at its gate on the loop's side, and nobody goes in. Gameplay measured the Neighborhood Dog Walk through the park at 1,276 to 1,314 studs (1,309 today), so its pay stays.
- **Sit, picnic and play:** benches, picnic tables, the open lawn and the playground.
- **Work (later, Gameplay's jobs):**
  - **Mowing:** inside the loop, the lawns are five plain rectangles, 2,703 marks, each clear of every walk and of the playground:

    | Lawn | x | z | Marks |
    |---|---|---|---|
    | West lawn | −423 to −390.5 | −1,207 to −1,090 | 928 |
    | West lawn, loop side | −444 to −423 | −1,186 to −1,111 | 370 |
    | East lawn, by the axis | −385.5 to −364 | −1,207 to −1,090 | 580 |
    | East lawn, north of the playground | −364 to −333 | −1,207 to −1,132 | 555 |
    | East lawn, loop side | −333 to −312 | −1,186 to −1,132 | 270 |

    - The loop's inside corners are curved, so each is planted (a maple on mulch) or taken by the playground. No mown edge ends in a curve.
    - The ground outside the loop is a tree lawn. Gameplay decides whether a whole-property job mows it too; World would give it as rectangles.
  - **Gameplay's two park jobs** (docs/gameplay/PARK_SHOP_SQUARE_JOBS.md, a proposal): Park Paths (blow the south half of the loop and the gate's walk, pick up litter, weed and water the gate's beds) and Park Lawns (mow the west lawn, 1,298 marks), both for Mr. Langford.

### 1.4 Trees, and what they cost

Julie's real leaf trees, as she likes them. Near the sidewalks, walks and homes they're street trees, a quarter smaller (Julie, 2026-12-26). Every trunk is at least 4 from a sidewalk and 2.5 from a walk.

| Tree | How many | Triangles each (within 250 studs) | In all |
|---|---|---|---|
| Maple | 15 | 8,558 | 128,370 |
| Oak (full size, for shade) | 3 | 32,079 | 96,237 |
| Pine (the north tip, opposite homes 5 and 6) | 4 | 8,416 | 33,664 |
| **All** | **22** | | **258,271** |

- **Maples are the park's tree:** they're the lightest leaf tree.
- **No birches or dogwoods:** a birch costs four maples, and a dogwood about sixteen (tree-weight readings, 2026-12-26).
- Beyond 250 studs each draws lighter: the kit places these kinds with Performance (tree-weight fix 1).
- **Two moved for the homes' doors (Residential, 2026-12-28):** the maple by home 1 from (−466, −1,094) to (−462, −1,084), about 8 off the line from its front door; the pine by home 6 from (−344, −1,222) to (−352, −1,222), about 12 off. A maple 4.4 off home 7's line stays: it's 92 away across the loop.
- **A lighter version for Julie to compare** (section 1.6): the three oaks as maples in the same places, about 70,500 less.

### 1.5 The beds, the props and the triangles

- **The beds:** Maplewood's bed, the one Julie likes: dense, raised, with a warm sandstone edge. There are three: two at the gate (8 × 6) and the round one at the north garden.
  - They hold 146 square studs of flowers. At Residential's measured rate (about 73,600 for a house's two beds, about 900 a square stud) that's about **132,000 triangles**.
  - The beds are kept small for that reason.
  - The lighter version plants them with half the clumps, each about 1.4 times bigger, so they still look full: about 66,000.
- **Trees and beds together:** about 390,000 as drawn; about 254,000 in the lighter version (about 136,500 less). The tool prints both.
- **Reused, no new model:**
  - Westbridge's bench and street lamp.
  - Maplewood Park's playground pieces: the tower with its slide, the swing set and the ladybug spring rider.
  - Maplewood's park sign style (sandstone piers, a framed board) and the flowers already in the library.
  - The dog run's railing, built from thin black parts as at Maplewood's park.
- **New models, only with Julie's yes** (section 4, question 1): a wooden picnic table, a litter bin and a dog bag dispenser with its bin. One each, made with Studio's realistic generator; the bin is reused at Bridge Square. The Commons' picnic table is built from blocks, so it isn't reused here.
- **Triangles, what's known:**
  - trees about 258,000;
  - beds about 132,000;
  - the playground pieces, benches, lamps and new props measured in Studio.
- **Willow Crescent's views already read about 870,000 to 1,600,000**, and Roblox's guide is 800,000.
  - The park sits inside those views, so they will rise.
  - Section 1.6 measures them before and after, and Julie's phone check decides, as for the homes.

### 1.6 The 3D preview, and the views measured (World's next Studio turn)

- **The preview, built two ways for Julie to compare** (Executive Development, 2026-12-28): as drawn, and lighter (the oaks as maples, the beds at half the clumps, still full). Each is a temporary model with the real pieces, `Workspace.GP_ParkPreview`, standing 0.05 above the greybox slab, one at a time.
  - Nothing in the map moves: the slab, the crescent and the homes are untouched. Nothing standing is thinned to make room.
  - The same pictures from the same cameras for each: the five views below (four across the park and a player on home 1's front porch), and one from above. Then the model is removed by that name, and nothing is saved.
  - Small pieces that can draw less at a distance should: at the turn, each small mesh (flowers, bins, the bag dispenser, the play pieces) is checked for the engine's distance settings against Roblox's current guidance, and measured before and after.
- **The views, read in a Play (opaque triangles on the client, as Residential reads them), without the preview and then with it:**

  | View | Camera | Look at |
  |---|---|---|
  | Crescent's west side looking north (the existing reading) | (−480, 8, −1,230) | (−495, 8, −1,100) |
  | From the south gate into the park | (−388, 6, −1,052) | (−388, 6, −1,200) |
  | From the north tip looking south | (−388, 6, −1,246) | (−388, 6, −1,080) |
  | From home 9's front walk looking west | (−262, 6, −1,150) | (−420, 6, −1,150) |
  | A player on home 1's front porch, looking into the park (the spot found in Studio) | about (−530, 7.5, −1,092) | (−400, 6, −1,120) |

  - Residential's last readings there (2026-12-26, some trees changed since): the crescent's east side from the south 876,370, its west side looking south 869,961, its west side looking north 1,599,554. All three are read again before the preview, and Executive Development gets the totals with the park, both versions, and with the shop, which stands in the east side's view from the south (876,370).

### 1.7 Agreed with

- **Gameplay agreed the loop, the walks in, the dogs' places and the five mowing rectangles** (bbb836e, 2026-12-27) and asked for three things, all now in the plan:
  - the crossings;
  - benches, bins and lamps on pads at the walks' edges;
  - the gate beds reachable from the walk.
- **Residential agreed the edges, lamps, dog run and playground** (2026-12-28):
  - nothing of theirs is inside the crescent (no mailboxes, bus stop or kept sight line);
  - the three walks land well: west and east 2 along from homes 1's and 9's front walks and 18 from their drives;
  - the north crossing was snug by home 5's kerb cut, so it moves to the middle between homes 5's and 6's drives;
  - two trees stood in line with front doors and are moved (section 1.4);
  - the nearest lamp is 73 from any front door, and its range doesn't reach a home;
  - their nine front-lawn markers stop at the street, so they put no marks on the park's lawns.
- **Gameplay agreed the paths, the dogs' places and the five mowing rectangles again** (2026-12-28): the west lawn and its loop side make one mowing job (1,298 marks), the east three a possible second later, and the tree lawn outside the loop is left out. No run club lap for now, and no water bowl in the run.

## 2. Maple Market Westbridge, the corner shop (site 30)

**Picture:** [westbridge/44-maple-market-westbridge.svg](westbridge/44-maple-market-westbridge.svg): the site from above, the floor plan and the front from Market Street. The 3D preview comes at World's next Studio turn, as for the park (section 1.6).

**The numbers and checks:** `lune run tools/westbridge-plan/maple-market-westbridge` prints every size below. It checks each line of Gameplay's list (docs/gameplay/PARK_SHOP_SQUARE_JOBS.md, section 5), the widest body and the neighbours.

**Already decided by Julie (2026-12-27, evening):**
- **The look, "perfect":** the first Maple Market's cream and green sign, striped awning and produce out front, on a smaller building shaped like Willow Crescent's homes. It has a porch, a bench or two facing the park, and a small inside: counter, drinks cooler, a few shelves, a bakery rack.
- **The name (2026-12-28):** "can it be maple market?" Yes: it's Maple Market's second store, the small Westbridge branch of Mr. Russo's grocery on Main Street. The sign says MAPLE MARKET in the first shop's lettering and colours; on the phone, on the map and in the code it's "Maple Market Westbridge" (section 2.4).
- **Who runs it (2026-12-28):** Julie picked Ms. Pham to run it; Mr. Russo owns both stores. She's portrait 55, uploaded as 77925002934929 (docs/gameplay/CUSTOMER_PORTRAIT_REGISTER.md). Gameplay adds the character with the shop's first jobs.

### 2.1 Where, and how big

- **Where:** at Market Street and the crescent's east mouth, south of home 9, on the greybox site (x −245 to −215, z −1,085 to −1,060).
- **The building:** 30 × 24 (x −246 to −216, z −1,090 to −1,066), its front facing south onto Market Street's north sidewalk.
  - One storey: 14.5 to the eaves and 23.2 to the ridge (the homes are about 28).
  - A front gable as the homes have, with lap siding, corner boards, a gable band and a gable window.
  - The first shop's colours: sage siding, cream trim, maple green.
- **Everything is level with the sidewalk:** the forecourt, the porch and the shop floor (0.8), so there is no step anywhere.
- **The neighbours:**
  - the back wall is 31 from home 9's lot, and a low hedge 6 short of the lot softens it, kept low so cars leaving home 9's drive see clearly; the shop's lawn runs right up to the lot line (z −1,121), so no old ground shows between the two lawns;
  - a cedar screen 5.6 high runs across the side yard's north end (z −1,089.5), 2 behind the delivery spot. Residential traced the view from home 9's kitchen, hall and landing windows: over the low hedge they see 92 to 100% of the boxes, and with the screen none;
  - the bins, the side door's light and the sign are on the Market Street side, away from home 9's kitchen, hall, bathroom and landing windows (Residential); the deliveries come up the side yard from Market Street, about 46 from home 9's south wall and behind the hedge; nothing uses home 9's drive or kerb cut;
  - nothing goes on the crescent's sidewalk;
  - the shop's ground ends at x −206.

### 2.2 What's there

| | Size | What it is |
|---|---|---|
| **The front** | 30 wide | A 6-wide glass double door between two windows of two panes each (sill 2, top 10). The striped green and cream awning runs across the whole front at 10.6 |
| **The sign** | 20 × 2.6 | The first shop's: a cream board in a green frame, green serif letters, MAPLE MARKET with a small WESTBRIDGE under it (section 4, question 5). It glows as the first shop's does, without a light |
| **The forecourt** | 48 × 10 | Warm pavers from the sidewalk to the front. The two produce stands (8.5 long, two tiers of crates) stand at its front, 5 clear of the glass. The chalkboard is at its west end, the bike rack at its east end |
| **The porch** | 8 × 20 | On the west side, facing the park: the homes' porch (columns, a beam, a shed roof, a railing) on a deck level with the forecourt, with two benches against the shop's west wall |
| **The path** | 20 × 5 | From the crescent's sidewalk into the porch, so people from the crescent and the park walk straight in |
| **The side yard** | 10 × 24 | Pavers from the forecourt to the side door in the east wall: the delivery's flat spot (5 × 6) outside the door; two wheelie bins and a recycling bin against a cedar screen at the yard's Market Street end, with 7.4 clear past them; a cedar screen across its north end, so it's a dead end open to Market Street |
| **The bed** | 10 × 4.5 | One dense, sandstone-edged Maplewood bed on the forecourt's west end |
| **Trees** | 4 maples | Street size (8,558 triangles each, about 34,000 in all): one by the bed, one behind the porch, two behind the shop |
| **Lights** | 6 | Four inside, the porch's and the side door's (on its Market Street side); none casts shadows (the rule: at most 16) |

### 2.3 Inside

Inside the walls the shop is 28.6 × 22.6 (646 square studs), with a ceiling at 12. Interior Design is asked to agree it (section 2.6).

- **The counter**, near the front on the west side, with the till on it. Ms. Pham's side behind it is 5 wide and the way in behind it 8.6. It stands 5.0 from the front wall, so nobody can wedge at its front end (Interior Design moved it 2.2 further in), and off the front pane. Orders are picked up at a marked spot in front of it.
- **Shelves:** two of the first shop's grocery shelves back to back in the middle, and shelves along the east wall.
- **Along the back wall:** two drinks coolers (the Travel Center's) and the first shop's wooden bakery racks.
- **Finishes (Interior Design):** smooth painted walls in a plain warm white (SmoothPlastic, as Julie said yes to at the office park), the first shop's pale marble floor, and a window onto the porch.
- **Light:** four ceiling lights in the homes' warm white (255, 233, 204), brightness 1.2, range 16, no shadows. The farthest point of the floor is 15.9 from a light, so none of it is left dim.
- **Small touches, no new piece:** a "Today's specials" board behind the counter (the whiteboard approved at Sawyer's), a house plant by the west window, and one of the office park's framed prints over the bakery racks. A magazine rack is left out: its small print can't be read on a phone.
- **Two new pieces, for Julie with the 3D pictures:** a community notice board by the door (cork, a few pinned cards, the run club's banner art could be one), and a flower bucket stand by the counter (three buckets, smooth grey, not Metal).
- **None of the homes' tags** (HomeFloor, HomeBlind, HomeBlindRail, HomeLight, InteriorLight), so the homes' code never treats the shop as a home.
- **For the biggest bodies:** every aisle and way is 5 or wider. The widest body is 3.9 across.

  | Between | Wide |
  |---|---|
  | The counter and the middle shelves | 8.8 |
  | The middle shelves and the east wall's | 6.1 |
  | The middle shelves and the coolers | 6.6 |
  | The windows and the middle shelves | 5.3 |
  | The way to the side door | 5.6 |
  | Behind the counter, to the bakery racks | 8.6 |
  | The counter's front end and the front wall | 5.0 |

- **Open floor:** 521 square studs.

### 2.4 What players can do there

- **Walk in and shop**, look in through the windows, or sit on the porch facing the park.
- **Work (Gameplay's proposal, levels for Julie):** four jobs for Ms. Pham and Mr. Russo. The design gives each what it needs:

  | Gameplay's need | The design |
  |---|---|
  | Sweeping: 450 square studs or more, aisles 5 or wider | 521 square studs, every way 5 or wider |
  | Shelves: nine places for a box, reached within 3 | Nine: four on the east wall's shelves, four on the middle shelves, one on the bakery rack |
  | Boxes: a back or side door, a flat spot outside it, bins beside it | The side door (5 wide), a 5 × 6 spot outside it, three bins in the same yard, on its Market Street side |
  | Windows: three or four front panes, top 12 or lower, nothing right in front | Four panes, top 10; the stands 5 clear of the glass |
  | Leaves: the porch and the sidewalk in front, flat, 8 or more deep | The forecourt is 10 deep and the porch 8, both level |
  | The counter: a place in front, a clear top, a way in 5 or wider | A marked pickup spot in front, 8.8 clear to the shelves; the way in 8.6 |
  | Bikes: a clear place to stop by the door | The rack on the forecourt's east end |

- **Its names (Gameplay, 2026-12-28):** the first shop is found by its address "Maple Market", letter for letter (windows, floor, sidewalk, Mr. Russo's jobs), and by its place `MainStreet > Grocery` (orders, routes, directions, townspeople). So the first shop keeps its name and place, and this one gets:
  - the address "Maple Market Westbridge";
  - the model `Workspace.Westbridge.MapleMarketWestbridge` (not `Grocery`);
  - its room named `Interior`, which the shop's sounds look for.
  - World checked the code too: every lookup is by that exact address or a fixed path from `MainStreet`, so nothing would find the new shop by mistake. The tool checks the names stay apart.

### 2.5 Reused, new, and the triangles

- **Reused, no new model:**
  - the first shop's sign, striped awning, produce stands and crates, chalkboard, grocery shelves and bakery racks;
  - the Travel Center's drinks coolers and till;
  - Westbridge's bench, the Commons' bike rack, and the homes' siding, trim and porch.
- **New, only with Julie's yes:** the wheelie bins by the side door (section 4, question 1).
- **Triangles:** measured at World's next Studio turn with the 3D preview (`Workspace.GP_ShopPreview`, removed by that name, nothing saved). Its trees add about 34,000.
- **Metal on phones:** the first shop's pieces use Roblox's Metal, which reads charcoal or brass on a phone. One preview picture is taken on the simulated iPhone 17 Pro so Julie can see it; changing shared pieces is a decision of its own.

### 2.6 Agreed with

- **Gameplay:** every line of their list is met, and the names are theirs (2026-12-28).
- **Interior Design agreed the inside** with one change, made: the counter moved 2.2 further in (2026-12-28). World builds it from these pieces, as at the office park, and Interior Design reviews the builder's pictures on a computer and on the simulated phone before Julie sees them.
- **Residential agreed the shop for home 9** (2026-12-28): the bins, deliveries, lights and sign on the Market Street side, nothing on home 9's drive, and the cedar screen across the side yard's north end, which they asked for. Nothing on home 9's side changes.

### 2.7 As built (World, 2026-12-28, in Studio's Edit, not saved)

- **Built by** `tools/westbridge-build/MapleMarketWestbridge.luau` (`build("All")`) from `MapleMarketWestbridgePlan.luau`, as section 2 stands, into `Workspace.Westbridge.MapleMarketWestbridge`, one model, removable by name.
  - 753 parts: Grounds 86, Building 276, Porch 67, Interior 257, Outside 67.
  - 59 meshes, no unions, 6 lights, none casting shadows. None of the homes' tags.
  - The greybox site's Volume and Roof are moved (not deleted) to `ServerStorage.GreyboxReplaced.MapleMarketWestbridge`, each with `MMW_From`.
- **The bed:** 9 clumps, each about 1.4 bigger (Executive Development's half bed). In the street picture it reads as a full bed. Each clump's mesh is tagged `FarPlantOpen`, so it fades past 90 studs and is gone from 140.
- **New pieces, made with Studio's generator** (realistic, no Creator Store, no upload; tags removed, attribute `Made`), in `ServerStorage.GrindLineAssets`. Triangles are measured alone:

  | Piece | Size | Triangles |
  |---|---|---|
  | ShopWheelieBin | 2.00 × 3.20 × 2.36 | 1,488 |
  | ShopRecyclingBin | 2.00 × 3.31 × 2.25 | 1,414 |
  | CafeTable (Bridge Square) | 2.40 × 2.07 × 2.40 | 1,472 |
  | CafeChair (Bridge Square) | 1.44 × 3.10 × 1.64 | 1,034 |
  | ParkLitterBin, the lighter one (also the park's six) | 1.75 × 2.94 × 1.75 | 1,441 |

  Measured alone, the park's first pieces read: the litter bin 2,333 (now replaced by the lighter one), the picnic table 2,740 and the dog bag station 1,688. The picnic tables and the dog bag station stay the first ones, as neither is far over 5,000. The pieces not in use are in `ServerStorage.GreyboxReplaced.GeneratedSpares`.

- **The views** (client, in a Play; lowest of three readings, opaque triangles; "the shop's" = with it minus without it):

  | View | With the shop | Without | The shop's |
  |---|---|---|---|
  | Market Street in front of the site | 469,693 | 896,086 | −426,393 (the building hides what was behind) |
  | The crescent's east mouth looking east | 400,886 | 201,097 | +199,789 |
  | The crescent's east side from Market Street | 935,430 | 842,105 | +93,325 |
  | Home 1's porch into the park | 1,350,850 | 1,192,341 | +158,509 |
  | The park's north tip looking south | 1,372,811 | 1,230,548 | +142,263 |
  | The park from above | 1,013,920 | 884,270 | +129,650 |
  | The park's other three views | | | within ±12,000 |

  - What it's made of, taken away one at a time:
    - the bed about 72,000 (from the street views; it fades from the park);
    - the low hedge toward home 9 about 63,000 (Westbridge's hedge: 21 boxwoods). The plan didn't count it;
    - the four maples 24,000 to 34,000;
    - the bins, sign and stands (Outside) about 20,000;
    - the inside up to 35,000, seen through the windows from home 1's porch;
    - the building and porch at most about 29,000.
  - Frame rate (simulated iPhone 17 Pro, Studio in the background) didn't change, within 3 or 4 frames a second.
- **Walked** on the simulated iPhone 17 Pro sideways with the widest body (height 1.05, width, depth, body type and proportion 1), by MoveTo, with no stall:
  - from Market Street's sidewalk over the forecourt, through the front door;
  - the 5.0 way past the counter's front end, behind the counter and past its back end;
  - across the back, out through the side door, down the side yard past the bins and the bike rack, to the sidewalk;
  - from the crescent's sidewalk along the path, through the porch railing's opening, along the porch, between the shop front and the stands, past the door to the sidewalk.
  - Both doors are double doors, one prompt a leaf. The widest body passes with either leaf open alone.
  - A player is shown one prompt at a time (Roblox's one prompt per button), and that leaf opens.
- **Pictures:** `captures/maple-market-westbridge-2026-12-28/` (not committed):
  - S1 from the street; S2 to S4 and S6, S7 inside; S5 from above;
  - P1, P2 on the simulated iPhone 17 Pro sideways, for Interior Design.

### 2.8 The inside round (World, 2026-12-28, later in the night; in Studio's Edit, not saved)

Interior Design's props list (shared notes, `interior-design-maple-market-props-list-2026-12-28.md`), for Executive Development's five points. Rebuilt with `build("Interior")` alone; nothing else in the shop changed.

- **The shelves:** plain white shelving in place of GroceryShelf (its jars are built in at twice real size), on the same footprints, so the 6.1 aisle stays.
  - The east wall: 6.4 high, 5 levels. The gondola: 5.0 high, 4 levels a side round its spine at lx 4.1.
  - The gondola's two GroceryShelf are kept in `ServerStorage.GreyboxReplaced.GeneratedSpares` (`MMWGondolaGroceryShelf1`, `2`), in case Julie prefers them.
- **The stock:** generated pieces at their true size, one row a level at the front, no collision, no shadow.
  - They came out shorter than the list's 2.0 rows (the tins 0.56 wide, the cereal 1.18), so each 2.0 slot holds as many copies side by side as fit (`S.GOODS_GAP` 0.04 apart).
  - 26 slots on the wall and 10 on each side of the gondola: 101 pieces (tins 45, packs 26, jars 18, cereal 12).
  - The bottles' generation was refused by the generator's moderation. Packs and tins stand on the bottom shelf instead (`MM.STOCK`), until Executive Development decides.
- **The bread:** the first shop's racks with generated loaves on levels 2 and 4 (two to a level), a wooden tray of rolls on the west rack's level 3, baguettes in the basket.
  - The first loaves and rolls read wrong (a small pile; pink rolls with no tray), so they were made again. The first tries are in GeneratedSpares.
- **The walls:** TODAY'S SPECIALS (three plain lines, no prices) and the offices' botanical print behind the counter, flat; BAKERY and DRINKS on the back wall in the first shop's style, no light.
- **The produce stand:** two steps between the racks and the coolers, with the first shop's four crates (5,994 together, under the list's 8,000).
- **Box places:** each keeps a 1.2 gap on its level (`MM.BOXES`' 5th value). The east wall at lz 4 and 10 on level 3 (top 2.7 above the floor), at lz 7 and 13 on level 2 (1.6). The gondola at lz 8.5 on level 3 (2.6), at lz 11.5 on level 2 (1.5), both sides. Box 9 on the east bakery rack's level 3 (3.2), which holds no bread.
- **New pieces, made with Studio's generator** (no Creator Store, no upload), measured alone:

  | Piece | Size | Triangles |
  |---|---|---|
  | GroceryTinRow | 0.56 × 0.33 × 0.45 | 500 |
  | GroceryJarRow | 0.62 × 0.44 × 0.45 | 500 |
  | GroceryCerealRow | 1.18 × 0.73 × 0.40 | 500 |
  | GroceryPackRow | 0.83 × 0.70 × 0.21 | 500 |
  | BakeryLoafRow | 0.92 × 0.55 × 0.35 | 700 |
  | BakeryRollTray | 1.72 × 0.34 × 1.40 | 700 |
  | BakeryBaguettes | 1.03 × 1.19 × 1.00 | 700 |

  Made again at 250 triangles, the four stock kinds read clearly worse (the packs a single thin item, the jars tiny), so the 500s stay. The 250s are in GeneratedSpares.
- **The views:** with the full shelves, the new pieces draw at most 44,694 triangles in one view (from Market Street, through the windows). With GroceryShelf and the parts-built goods out, the whole inside adds about 21,000 to what it drew before (from the street 38,388 to 58,536; from home 1's porch 35,164 to 56,284). Figures in `views.md`.
- **Walked** with the widest body, no stall: in by the front door's left leaf, the 6.1 aisle, box 9's spot, Ms. Pham's way behind the counter and back, to the side door.
- **The side door's first tap (QA):** both leaves of a double door carry a prompt, and Roblox shows one. Which one depends on distance and on where the camera looks, so it can change as the player turns at the door (seen at the front door on the way in). A tap as it changes is lost. That's DoorService's (one prompt a leaf), not the shop's, so nothing in the shop is changed.
- **The model's `Plan` attribute** now starts at `world/` (47 characters; it was 52, over the 50 limit).
- **Pictures:** P1 (iPhone 17 Pro sideways, the doorway), S3, S4, S7 after the round; S8 the east wall; S9 the bread; S10 the gondola.

### 2.9 The touch-ups (World, 2026-12-28, from 04:08; in Studio's Edit, not saved)

Executive Development's yes for Interior Design's three points, and the board. Rebuilt with `build("Interior")` alone (207 parts, 4 lights as before); nothing else in the shop changed.

- **The four shelf ends dressed as the counter:**
  - the counter's green over the whole end, an inset panel a shade lighter, and a cap of the counter top's wood;
  - the cap is flush with the sides, so the 6.1 aisle stays 6.10 (measured);
  - the gondola's end toward the door carries **MAPLE MARKET** (`MM.END_SIGN`: 3.0 × 1.0, its middle 4.0 above the floor, 0.06 thick), in the first shop's style;
  - the gondola's front end now stands 5.07 from the front wall's lining (about 5.2 before).
- **Wood backs:** the shelving's back panels are the counter top's wood (`TOP_WOOD`, 122, 84, 54); the shelves and sides stay white.
- **Even spacing:** a stretch's copies are spread with even gaps between them and half a gap at each end. The rows and the counts are as before: 101 stock pieces (tins 45, packs 26, jars 18, cereal 12) and 10 bread.
- **The box places:** each 1.02 box keeps at least 0.17 clear to the nearest goods on its own level (the gondola 0.18 to 0.21, the east wall 0.17 to 0.22). The bakery rack's place has nothing beside it.
- **The views** (client, lowest of three):
  - the room's share from the crescent's east mouth is 8,910, and from home 1's porch 55,496 (56,284 before);
  - inside toward the east wall, 148,662 (151,888 before);
  - from Market Street, 475,161 (475,459).
- **Walked** with the widest body, from a step inside, every leg reached and nobody rose:
  - the front way past the gondola's green end;
  - the 6.1 aisle to the back, across the back, and up the gondola's west side;
  - across the front again, and to box places 1 to 4.
  - The front doors stay shut until a player opens them with their prompt, so the walk from the street stops at the glass, as built.
- **The walls** are the colours they were. The wood backs make the room read warmer, but the west and front walls still read a cool light grey in Edit's light (S3). Executive Development (2026-12-28): the walls stay as they are; the cool grey is the light, and lighting is Julie's.
- **Pictures** (`captures/maple-market-westbridge-2026-12-28/`, "after the touch-ups"): S2 from the door, S3 the counter, S4 toward the back, S7 the front east corner, S8 the east wall straight on, S10 the gondola's west side, and P2 a step inside on the iPhone 17 Pro sideways.

### 2.10 For version 156: the warmer walls, the notice board and the flower stand (World, 2026-12-28; in Studio, not saved)

Julie, 2026-12-28 ("yes to all", [APPROVALS_2026-12-28.md](APPROVALS_2026-12-28.md) number 6): a warmer white on the walls, the notice board by the door and the flower bucket stand by the counter. **Interior Design agreed all three as planned here (2026-12-28):** the walls, the board's place, size and generated look with the run club's card, and the stand's place, size and generated look. Its own note had put the stand on the counter's shoppers' side; it withdrew that, as it reached into Gameplay's orders spot.

- **The walls:** the lining in the ceiling's warmer white, **250, 238, 218**, one value (it was 246, 240, 226). Still SmoothPlastic; no light changes.
- **The notice board** (`MM.NOTICE`):
  - flat on the west wall's front stretch, lz 1.0 to 3.8, left of the door as you come in, facing it;
  - its bottom 3.6 above the floor and 2.1 high, so it's read at eye height, as the specials board is;
  - the front wall is glass and the door, so this is the nearest wall at reading height. It stands on no floor, so no way is narrower;
  - a natural cork board in a light oak frame with a few pinned notices, cards and a photo, and no readable words: on a phone they'd be smudges;
  - **the run club's card** pinned on it: the Westbridge run club's own banner art (the event's picture, `rbxassetid://98036991062078`, already in the game: nothing is uploaded), 0.75 × 0.95 on white card, with a red pin.
- **The flower bucket stand** (`MM.FLOWERS`):
  - just past the counter's back end, in the counter's line, facing the aisle: lx -8.85 to -7.25, lz 13.1 to 16.0, about 3.2 high with the flowers;
  - it isn't in front of the counter, because Gameplay's orders spot is there (lz 7.7 to 10.7, drawn on the plan) and the till is at the counter's front end;
  - a two-step stand of light wood with three smooth matte grey buckets of cut flowers (tulips, sunflowers, bouquets in brown paper). The grey is in the generated texture, not Roblox's Metal, which reads brass on phones;
  - solid, so nobody walks through it. **QA (turn 7 of the save after 156, 2026-12-28) found it isn't:** the widest body
    walked through it at four places along it, because the generated mesh's own collision shape (`Default`) is
    only a small piece of it. **The fix, on disk for the next save:** its meshes' collision becomes their whole box
    (`CollisionFidelity` `Box`), in `interior()` and, for the place as it stands, `S.standSolid()`. The box is the
    stand's own size, which the plan already used, so every way stays as measured. In Studio it gets the same walk
    again: the widest body straight into it along its length. **In Studio since version 158 (not saved; main
    2f6267d), and QA passed it** (its second part on 158, `docs/gameplay/VERSION_158_SECOND_PART_QA.md`): the
    widest body stops at lx −7.03 to −7.06 on all four lanes, against the face at −7.63, and every walk around it
    is clear. With auto-jump on (a player's default), walking straight into it hops over it, as with anything
    3.2 high; QA notes it, not a fault.
- **The ways after it** (`lune run tools/westbridge-plan/maple-market-westbridge`, all checks pass):
  - the way behind the counter, past the stand, **5.3** (8.6 before);
  - the stand to the middle shelves 9.2;
  - every other way as before: the aisle by the counter 8.8, the door 6.0, the side door 5.0;
  - the open floor 516 square studs (Gameplay: at least 450);
  - the nine box places, the orders spot and the till untouched.
- **Made with Studio's generator** in World's version 156 turn (Executive Development's yes: about 5,000 triangles each at most), into `ServerStorage.GrindLineAssets`: `ShopNoticeBoard` and `ShopFlowerStand` (their words are in `NEW_ASSETS`). A moderation refusal stops the turn, and Executive Development is told.
- **Into the place as it stands:** `touches156()` repaints the lining and puts in the three pieces (the board, the card and its pin, the stand). Nothing else in the shop is built again. A full `build("Interior")` builds them too.
- **In Studio (World's turn 3 of the save after 156, 2026-12-28, not saved):** `touches156()` reported 17 lining parts in the warmer white, the notice board 2.4 × 2.1 × 0.17 and the flower stand 1.9 × 1.2 × 3.2. Nothing they add touches anything.
  - **The board took seven tries.** The generator kept making something else:
    - try 1: notices floating past the cork's edge, no frame;
    - try 2: broken pieces;
    - try 3: loose notes laid flat in a ring;
    - try 5: no cork and no frame;
    - try 6: a pale pink-beige "cork";
    - try 7: a tiny fragment.
  - **Try 4 is the one used:** a proper light oak frame round natural cork, with nine plain cards and coloured pins, 2,758 triangles. It came upright, 1.45 × 2.1, so in the library it's widened to 2.4 × 2.1, and the cards become wide index cards. At 1.45 the run club's card, pinned 0.7 off the middle, would have hung off its edge. So the board is 2.4 wide, not 2.8, centred on the same stretch.
  - **Two small dark marks** sit beside two of its pins. They're not letters.
  - **Its words, as used:** "a realistic wall-mounted cork pinboard, a rectangle of brown cork in a light oak picture frame, upright, a few white paper notes and index cards pinned on with coloured push pins, no readable words" (NEW_ASSETS keeps the first words; the module wasn't changed again in the turn).
  - **The stand:** first try, 4,984 triangles: a two-step light wood stand, a bucket of tulips on top and two of bouquets in brown paper below.
  - **Ownership:** the meshes and textures are owned by the experience's owner (`GetProductInfo` against `game.CreatorId`): the board's mesh 113515725396402 and texture 111335893816246, the stand's 128980682668465 and 110466958045275.
  - **Interior Design's checks:**
    - **The buckets** read a plain grey on the simulated iPhone 17 Pro and in Edit: not blue, brass or white.
    - **The board's notices:** blank cards, no logos and no lettering. The run club's card is the only picture.
    - **The ways, measured in Edit** (`WB.walkSurvey`, 0.5 squares, a body's height):
      - Ms. Pham's side to box place 9 past the stand, 4.2 at its narrowest, beside the stand;
      - the aisle to box place 9, 6.8;
      - the stand to the middle shelves, 4.8;
      - the aisle round the counter's back end to Ms. Pham's side, 4.2, by the west window's stool and the counter, as before.

      The widest-body walk itself is QA's, after the turn.
    - **The views:** the two pieces add 7,742 triangles, against the 40,000.
  - **Pictures:** `captures/world-turn3-2026-12-28/` (01, 02, 06 and 07 for the shop, and the tries).
- **Interior Design's checks for the turn, before Julie sees anything:**
  - **The buckets** read a plain mid grey on the simulated phone as well as on a computer: not blue, brass or white. If they don't, the pictures go to Interior Design first, to pick a fix together.
  - **The board's notices:** no logos, no lettering that looks like a brand, no fake words, only faint marks. The run club's card stays the only readable thing.
  - **The 5.3 behind the counter:** the widest body walks from the aisle, behind the counter past the stand, to the bakery's box place 9 and into Ms. Pham's side, then back. If it catches anywhere, the stand is made smaller along lz (to about 15.6), never larger.
  - **The views:** the two pieces' triangles from S3's spot and from a step inside, with the room's total still under the 40,000 added.

## 3. Bridge Square (site 15)

**Picture:** [westbridge/45-bridge-square.svg](westbridge/45-bridge-square.svg), the plan from above. The 3D preview comes at World's next Studio turn, as for the park (section 1.6).

**The numbers and checks:** `lune run tools/westbridge-plan/bridge-square` prints every size below. It checks Gameplay's list (docs/gameplay/PARK_SHOP_SQUARE_JOBS.md, section 5):
- nothing stands on the event space, in the fountain's ring or in the way in from the boulevard;
- every table has 4 clear on at least two sides;
- every planter can be reached from two sides;
- a player passes between the bollards and the narrowest car doesn't;
- nothing stands in the café's space, and 5 or more is left to walk past it;
- there are at most 16 lights.

### 3.1 Where, and how big

- **Where:** the greybox's site, east of Westbridge Boulevard and south of Market Street, x 30 to 190, z −1,024 to −910 (160 × 114).
  - The pavers run on to the backs of the boulevard's and Market Street's sidewalks, so no strip of grass is left between.
  - Restaurant row (site 17) is south of it, not built.
- **Warm pavers, as at the Enterprise Center** (216, 205, 180), in a laid pattern, with a sandstone band round the edge.
- **It stands finished on its own:**
  - tree rows along Market Street and the south walk, and two trees on the east edge;
  - planters at the corners;
  - the sandstone band, so it ends cleanly at the lawn.
- **Buildings come later without lifting it:**
  - Restaurant row's terraces go on the south walk (z −930 to −910), between the tree row and the restaurants' fronts. Until then it holds only four movable benches.
  - **Room for a café's tables** (Julie, 2026-12-28: Ms. Sterling "could be a cafe if were going to have one in downtown"): 32 × 14.5 on the south walk, on the fountain's axis in front of the middle of Restaurant row, with 6 left to walk past it. Nothing stands there. It's space only: no café is planned or approved.
  - Restaurant row's deliveries come from behind it. T&L's note for that site: the greybox leaves only 12 between its back and the next block, so a van comes in from Commerce Way, east of x 190, not over the boulevard's sidewalk.
  - The towers north of Market Street and the shops need nothing from the square but the crossings.
- **No cars:** bollards at its two openings, the mid-block crossing's landing and the way in from the boulevard (T&L's spacing, section 3.2). A pickup could still climb the 0.6 kerb between the trees, so the square isn't sealed; T&L and World do the openings only, unless Gameplay needs it closed.

### 3.2 What's there

| | Size | What it is |
|---|---|---|
| **The fountain** | 22 across | In the middle (111, −966): a round sandstone basin, with Maplewood Park's generated two-tier fountain at 1.6 times its size at the centre. A clear ring of 6 pavers round it (Gameplay), edged with a darker band |
| **The event space** | 40 × 60 | East of the fountain, open and level: the town's market, events, and the part that's washed. No walk crosses it |
| **The sitting area** | 40 × 24 | North-west, under the Market Street trees and two of its own: 8 tables with four chairs each and 4 benches, square to the square's edges, each 4 or more clear on two sides (Gameplay) |
| **The way in from the boulevard** | 24 wide | From the boulevard's sidewalk straight to the fountain, between two planters, kept clear |
| **The south garden** | 2 planters | South-west: two long raised planters with a bench in front of each, facing the fountain |
| **Planters** | 6 | Raised, with flat sides painted cream and a sandstone coping, packed with Maplewood's flowers (Julie's bed style raised to sitting height). Each is reached from two sides or more, so their sides can be painted later (Gameplay) |
| **Trees** | 20 maples | In flush tree grates: 8 along Market Street, 8 along the south walk, 2 in the sitting area, 2 on the east edge |
| **Benches** | 14 | 4 at the sitting area; 4 round the fountain outside its ring; 2 in the south garden; 4 on the south walk, movable |
| **Lamps** | 12 | Westbridge's cast-iron street lamp at full size (13), between the trees and round the fountain. One light each, range 18, no shadows (the rule: at most 16) |
| **Litter bins** | 6 | By the sitting area, the fountain and the south walk |
| **Three crossings** | 6 wide | Agreed with T&L, painted as Maplewood's, with stop lines and kerb ramps let into the sidewalk (as at Linden Court). Named now as they'll be in the traffic's crosswalks: **MarketEast** over Market Street's east arm on the boulevard sidewalk's own line (x 24 to 30, westbound stop line at x 31.4); **MarketSquare** on the square's axis (x 108 to 114, stop lines at x 106 and 116); **BoulevardMarketSouth** over the boulevard on the junction's south side (z −1,024 to −1,018, northbound stop line at z −1,016.6), so people from the homes in the west don't cross 48 of road unmarked. The junction's four missing sidewalk corner pieces are filled: three where the crossings land, and the north-west one so the junction looks finished (checked in Studio first, T&L) |
| **Bollards** | 8 | Premier Automotive's (0.64 thick, 4.9 apart, 4.26 clear: a player walks through, the narrowest car, 6.4, can't): four at the mid-block landing with the gap on the axis, four across the way in from the boulevard between its planters |

### 3.3 What players can do there

- **Sit, meet and walk through:** the sitting area, the benches round the fountain, and the walks along Market Street and the south.
- **Events:** the event space takes the town's market (Gameplay's Market Day Setup: six stall tables and 24 chairs) and other events.
- **Work (Gameplay's proposal, levels for Julie):**
  - **Square Wash** (Ms. Tran): blow the leaves off one part of the paving, and pressure wash it and the ring round the fountain.
  - **Sitting Area Care** (Mrs. Bennett): wipe down the eight tables and four benches, pick up litter, water the planters.
  - **Market Day Setup** (Ms. Parker): set out the market on the event space.
  - **Painting later**, if anything looks worn: the planters' flat sides.
- **The work areas are on the picture:** Square Wash's four parts (blue dots, numbered: the promenade, the event space, the sitting area with the way in, the south garden and walk), with the ring round the fountain each time. The two tree rows drop their leaves on parts 1 and 4, and the sitting area's two trees on part 3. The eight tables and four benches each have 4 clear on two sides or more, for the cloth. Market Day Setup's six stalls and 24 chairs are drawn faintly on the event space, with a walk round each.

### 3.4 Reused, new, and the triangles

- **Reused:**
  - Maplewood Park's fountain;
  - Westbridge's bench and street lamp;
  - Maplewood's flowers;
  - the Enterprise Center's pavers.
- **New, only with Julie's yes:** an outdoor café set (a table with four chairs in painted metal, made in Studio) for the sitting area (section 4, question 1). It's painted in smooth grey or green, not Roblox's Metal, which reads brass or charcoal on a phone. The park's new litter bin would be reused here. The bollards are Premier Automotive's.
- **Triangles:**
  - the trees, about 171,000 (20 maples);
  - the fountain, the planters' flowers and the rest are measured at World's next Studio turn (`Workspace.GP_SquarePreview`, removed by that name, nothing saved). The views are read as for the park, without the preview and then with it, the same pictures from the same cameras: from the boulevard at the junction, from the Enterprise Center's forecourt, and from the fountain looking along Market Street.

### 3.5 Agreed with

- **T&L agreed the crossings** (2026-12-28), with changes, all made: the junction crossing moved to the boulevard sidewalk's line, one added over the boulevard, and the bollards opened up so a player can walk between them. They then agreed the redrawn plan (f6e23eb), so it can go to Julie from their side.
  - At the build: check in Studio that the corner pieces really are missing before adding them, and that each ramp meets the road and the sidewalk with no step. Then tell T&L, who walk the guide over the crossings and between the bollards.
  - World paints them with the square; T&L adds them to Traffic.CROSSWALKS under their names when Westbridge's traffic starts. Nothing goes into Config now.
  - Market Street stays 22 wide (a 7 lane and a 4 bike lane each way), so the square gives up no land. No bus or taxi stop (none is planned, and its lay-by would cut into the promenade) and no delivery bay.
- **Gameplay:** their list, checked by the tool (2026-12-28).

### 3.6 As built (World, 2026-12-28, 03:26 to 03:46; in Studio's Edit, not saved)

- **Built by** `tools/westbridge-build/BridgeSquare.luau` (`build("All")`) from `BridgeSquarePlan.luau`, both as committed (32096 and 7887 bytes), into `Workspace.Westbridge.BridgeSquare`, one model, removable by name (`remove()` puts back what it moved).
  - 553 parts (161 meshes): Paving 6, Fountain 133, Seating 44, Planters 102, Trees 160, Furniture 56, Crossings 52.
  - 12 lamps, none casting shadows. No attribute over 42 characters. No JobType. The jobs' names are all there (Table1 to Table8, Bench1 to Bench4, Planter1 to Planter6).
- **Moved aside, not deleted,** to `ServerStorage.GreyboxReplaced.BridgeSquare`, each with `BSQ_From`:
  - the greybox site's 21 pieces;
  - the 4 sidewalk pieces where the kerb ramps are let in: Market Street's two, and the boulevard's two at the junction. They are built again either side of each landing, 6 pieces in the sidewalk's own colour and material.
  - The survey first found the junction's four corner pieces missing, as T&L said. The two MarketEast landings are built as ramps, and the other two corners filled level.
- **The planters,** as Executive Development decided: the town's boxwood as a low hedge along the middle (24 shrubs) and flowers in pairs at each end, 24 clumps, all tagged `FarPlantOpen`. No empty planter.
  - The full planting first drawn (about 212 clumps) would have drawn about 1.7 million triangles. The 24 draw about 190,000 to 200,000 from the boulevard.
- **The café sets** are 5.7 across, not the plan's 4.4. Raised to table height (2.6), the generated table is 3.0 across, so the chairs stand farther out. The sets keep 4.3 clear between them east to west and 6.3 between the rows, so each still has 4 or more clear on two sides.
- **The views** (client, in a Play; lowest of three readings, opaque triangles; the square's = with minus without):

  | View | Without | With | The square's |
  |---|---|---|---|
  | The boulevard at the junction (the plan's) | 2,160,777 | 2,684,273 | +523,496 |
  | The boulevard's sidewalk at the way in | 317,070 | 839,165 | +522,095 |
  | The Enterprise Center's forecourt (the plan's) | 4,612,005 | 4,824,953 | +212,948 |
  | From the fountain along Market Street, west (the plan's) | 91,348 | 371,290 | +279,942 |
  | The middle, looking west | 28,797 | 429,135 | +400,338 |
  | The middle, looking east | 238,645 | 557,017 | +318,372 |
  | From above | 969,017 | 1,370,513 | +401,496 |

  - The square's own share is under 600,000 in every view, so the clumps stay at 24.
  - The whole views from the middle and from the boulevard's way in are under 1,000,000.
  - The junction and the forecourt read over it before the square was built. The junction's is spread through what stands: Workspace.Map 449,031, Westbridge's Commons 313,493 and Business 305,896, Maplewood 171,494, the Entrance 110,943, Motor Row 55,900. The forecourt's view barely shows the square; it is the circle's island planting and a tree by the camera.
  - From the boulevard, the square's share is the planters about 192,000 to 200,000, the 20 maples 172,000, the lamps, benches, bins and bollards 86,000 to 93,000, the café sets 52,000 and the fountain 13,000.
- **Walked** with the widest body (3.53 × 7.88 × 2.18), by MoveTo, every leg reached with no stall:
  - in from the boulevard between the bollards, and round the fountain's ring at eight points;
  - through the sitting area, between the sets and along the benches;
  - out between the mid-block bollards, over Market Street on MarketSquare and back;
  - over the boulevard and back, and over Market Street on MarketEast and back;
  - past the planters, along the south walk, over the event space and along the promenade.
- **Found:** the maples' leaves hang to head height over the promenade, the south walk and the sitting area.
  - The town's StoreMaple has a low, spreading crown. A quarter smaller, its leaves come down to about 2.5 above the pavers 3 from the trunk, and to head height at 6 (`T3`).
  - At its given size the crown is 40 wide and droops to eye level 18 from the trunk (`T4`), so that is no better.
  - QA found the same on the boulevard (PRE_SAVE_PASS_NEXT 27.6), and the backlog has "raise the canopy" for the Community Center and the park loop. The leaves have no collision, so nothing is blocked.
  - A fix is a tree with a clear trunk, or fewer trees over the walks: either one is a decision for Executive Development and Julie. As built, the trees are the plan's.
- **The zebras** over the boulevard's bike lanes stand 0.01 above the lane paint (0.20 to 0.23 over 0.20 to 0.22), and read on top in the pictures.
- **Pictures:** `captures/bridge-square-2026-12-28/` (not committed):
  - S1 to S3 from the street, S4 and S5 inside, S6 from above, S7 and S8 the planters;
  - T1 to T4 the maples at eye height;
  - B1 and B2 before.

### 3.7 The maples on clear trunks (World, 2026-12-28, from 04:08; in Studio's Edit, not saved)

Executive Development's answer to the leaves at head height (section 3.6, "Found"), and to QA's walk (docs/gameplay/BRIDGE_SQUARE_WALK_QA.md, Finding 2). Rebuilt with `build("Trees")` alone (160 parts, as before).

- **The crowns:** `SQ.MAPLE_CROWN = { share = 1, clear = 8 }`.
  - Each maple keeps its crown at full size, lifted so its lowest leaf is 8.0 above the paving (7.91 to 8.00 measured); the tops are at 20.2.
  - Its trunk is stretched from the grate up to meet the crown.
  - `nil` builds the first version again; `share = 0.8` makes the crowns a fifth smaller. That isn't needed, since the pictures don't read stilted.
- **The colliders:**
  - The town's StoreMaple has an upright post round its trunk, 2.28 across and 8 high from the ground (y 0.8 to 8.8). All 144 in Workspace stand upright and none lies across.
  - Its middle sits up to about 1.1 off the trunk's. Players in the sitting area stepped onto its top, 8 above the paving, and stood in the leaves.
  - Each of the square's 20 now gets its own collider, fitted to the trunk:
    - its width found by rays at 1, 1.75 and 2.5 above the paving: 1.80 to 2.40 across;
    - centred on the trunk;
    - from the ground to 12 above the paving, past a jump's reach.
  - The town's other maples are unchanged.
- **Walked** with the widest body:
  - straight into each sitting-area maple from the west and from the south, jumping whenever it stopped (as a phone's auto-jump does): nobody rose;
  - round both maples, along the promenade and along the south walk: every leg reached, and nobody rose.
- **The camera at the usual distance** (12.5, the default 15° down), widest body:
  - It sits 7.94 above the paving, just under the crowns.
  - In the sitting area's aisle and along the south walk, no leaf comes within 2 of it.
  - Along the promenade it passes 0.72 under the lowest leaves. Passing 4 from a trunk, it goes through that maple's lower branches, which spread from the stretched trunk at that height (W1). Executive Development: leave them.
  - A camera raised above the default goes into the leaves, as it would under any tree.
- **Not changed:**
  - the fountain's guard (`SQ.FOUNTAIN_GUARD` stays false; Executive Development: it stays off, and Julie decides if it ever matters);
  - the far flowers' fade (90 to 140, shared with the park).
- **The junction after the trunks** (one reading, client, lowest of three): 2,669,901 triangles, 737 draw calls (2,684,273 before).
- **Pictures** (`captures/bridge-square-2026-12-28/`, "raised"):
  - T1 and T2 at eye height, from the same cameras, in Edit;
  - S1 and S5 in Play with the screens hidden;
  - W1 the promenade from the usual camera behind the widest body.

### 3.8 The planters' flowers kept inside their sides (World, 2026-12-28; in Studio, not saved)

Executive Development: in S7, some flower leaves come out through the planters' cream sides, under the coping. The fix goes into Studio with whatever Julie decides about the planters (Executive Development has recommended stone planters and black posts; nothing of that is built or drawn here).

- **What's wrong:** the end flowers stand 0.95 from the end walls and 0.85 to 0.95 either side of the middle, at 1.3 times their size. Just under the coping, their lowest leaves reach up to 1.5 past the planters' inner faces, so up to 1.1 past the sides' outer faces. The hedge stays inside.
- **The fix:** `SQ.CLUMPS_INSIDE = { margin = 0.05, shrink = true }` (`nil` builds the planting as first placed).
  - Each flower, as placed, is measured by rays against its own shape, in two bands: under the coping, and in the coping.
  - It is then moved in just enough that nothing under the coping passes the side's outer face, and nothing in the coping passes its edge, less 0.05. Its turn, size and kind stay.
  - It reads the planter's own wall and coping sizes, so it still fits if the planters change.
  - **No clump comes out.** A clump wider than its planter even in the middle is made only as much smaller as it needs (`shrink`); `false` leaves it in the middle.
- **What it does to today's planters** (worked out read-only in Studio, the clumps moved and scaled on paper, nothing written):
  - 19 of the 24 flowers move in, by up to 1.49; the other five are inside already;
  - three Daisies are made a little smaller: the south garden's west planter's to 0.96 of its size, and the two corner planters' (3.2 inside) to 0.85 and 0.82. Turned any way they are 0.3 to 0.4 too wide for those two;
  - after it, nothing passes a side or the coping's edge.
- **In Studio** (World's turn 3 of the save after 156, 2026-12-28, not saved): `build("Planters")` reported `inside: 19 moved, 3 smaller`, as worked out above: Planter3's Daisies to 0.96, Planter5's to 0.85 and Planter6's to 0.82, and nothing passes a side (0.00 out at most). No clump came out. Pictures: `captures/world-turn3-2026-12-28/` 04, 08 and 09.

### 3.9 Stone planters and black posts, for version 156 (World, 2026-12-28; in Studio, not saved)

Julie, 2026-12-28 ("yes to all", [APPROVALS_2026-12-28.md](APPROVALS_2026-12-28.md) number 5).

- **The planters' sides** (`SQ.PLANTER_SIDES = "stone"`; `"cream"` puts back the painted sides):
  - the coping's sandstone (Roblox's Sandstone, 198, 175, 137), a shade deeper than the coping and the band (206, 182, 142), so the cap still reads as a cap;
  - the same sizes, the same 24 parts; the flower fix (3.8) goes in with it, the three Daisies a little smaller (Executive Development: "fine"). No clump comes out.
- **The eight posts** (`SQ.POSTS = "black"`; `"steel"` puts back the smooth grey):
  - a painted near-black, **46, 43, 40**, SmoothPlastic, reflectance 0.03, the caps the same;
  - leaned a touch warm, because a cool dark grey reads navy in the shade, and not Metal, which reads brass on phones;
  - `paintPosts()` repaints them where they stand, so the benches, lamps and bins aren't built again.
- **In Studio** (World's version 156 turn): `build("Planters")` (the sides and the flowers together), then `paintPosts()`.
- **Triangles:** no new meshes, so the square stays where it was, under its 600,000. They are read again in the turn.
- **In Studio** (World's turn 3 of the save after 156, 2026-12-28, not saved): 6 planters, their 24 sides in Sandstone (198, 175, 137), the 48 plants inside them; `paintPosts()` reported 16 post parts painted black (8 bollards, 8 caps, 46, 43, 40).
  - **On a computer and on the simulated iPhone 17 Pro:** the posts read a plain near-black, not navy or brass. The planters' sunny sides read a warm sandstone; their shaded sides read a grey stone, darker than the coping, which still reads as a cap.
  - **Triangles:** no new meshes, so the square is where it was.
  - **Pictures:** `captures/world-turn3-2026-12-28/` 03 and 04 (computer), 08, 09 and 10 (phone).

## 4. For Julie, in one list

Each has a recommendation in italics.

1. **New models, made in Studio:** a picnic table, a litter bin and a dog bag dispenser for the park, wheelie bins for the shop's side yard, and an outdoor café set (a table with four chairs in painted metal) for Bridge Square's sitting area. The bin is shared by the park and the square. *Recommended: yes to all five*, since the only picnic table we have is built from blocks.
2. **Reuse rather than new:** Maplewood Park's playground pieces in the park, and its two-tier fountain (1.6 times, in a bigger basin) in Bridge Square. *Recommended: reuse both*, so the two towns match.
3. **The park's trees and beds, as drawn or lighter:** 15 maples, 3 oaks and 4 pines with the beds as drawn (about 390,000 triangles), or the oaks as maples and the beds with half the clumps (about 254,000). No birches or dogwoods either way. Both are built in the preview and pictured from the same five views. *Recommended: choose on the pictures side by side; if they look alike, the lighter one.*
4. **The park's name:** Willow Crescent Park or Crescent Green. *Recommended: Willow Crescent Park.*
5. **The shop's sign:** MAPLE MARKET with a small WESTBRIDGE under it, or MAPLE MARKET alone, as the first. *Recommended: with the small line*, so the two shops are told apart on sight, as they are on the phone.
6. **The shop's produce:** the two stands at the forecourt's front, 5 clear of the glass so the windows can be washed, not against the glass as at the first shop. *Recommended: as drawn.*
7. **Bridge Square's name:** as planned. *Recommended: keep it.*
8. **With the 3D pictures, two new pieces for the shop:** a community notice board by the door and a flower bucket stand by the counter (Interior Design's ideas). *Recommended: yes to both*, they make it the neighbourhood's shop.
