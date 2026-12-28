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
| **Three crossings** | 6 wide | Over the crescent's street where the west, north and east walks meet it, with a kerb ramp each side (Gameplay: the dog walks go home that way). They land on the homes' sidewalk at home 1's front (−502, −1,094), between homes 5 and 6 (−387, −1,268) and at home 9's front (−248, −1,147) |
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
- **Walk dogs:** Gameplay's two neighbourhood dog walks (Level 13 and 15) already go round the crescent. Once the park is built, their favourite places move into it: the park gate, the dog run's gate, the loop's north and east sides, the playground and the big oak. The dogs stay on their leads, and the dog run is a stop at its gate.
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

### 1.5 The beds, the props and the triangles

- **The beds:** Maplewood's bed, the one Julie likes: dense, raised, with a warm sandstone edge. There are three: two at the gate (8 × 6) and the round one at the north garden.
  - They hold 146 square studs of flowers. At Residential's measured rate (about 73,600 for a house's two beds, about 900 a square stud) that's about **132,000 triangles**.
  - The beds are kept small for that reason.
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

- **The preview:** the park is built with the real pieces as a temporary model, `Workspace.GP_ParkPreview`, standing 0.05 above the greybox slab.
  - Nothing in the map moves: the slab, the crescent and the homes are untouched.
  - Pictures are taken from the gate, the north tip, home 9's porch and above. Then the model is removed by that name, and nothing is saved.
- **The views, read in a Play (opaque triangles on the client, as Residential reads them), without the preview and then with it:**

  | View | Camera | Look at |
  |---|---|---|
  | Crescent's west side looking north (the existing reading) | (−480, 8, −1,230) | (−495, 8, −1,100) |
  | From the south gate into the park | (−388, 6, −1,052) | (−388, 6, −1,200) |
  | From the north tip looking south | (−388, 6, −1,246) | (−388, 6, −1,080) |
  | From home 9's front walk looking west | (−262, 6, −1,150) | (−420, 6, −1,150) |

### 1.7 Agreed with

- **Gameplay agreed the loop, the walks in, the dogs' places and the five mowing rectangles** (bbb836e, 2026-12-27) and asked for three things, all now in the plan:
  - the crossings;
  - benches, bins and lamps on pads at the walks' edges;
  - the gate beds reachable from the walk.
- **Residential** (the edges: nothing on their lots or sidewalk; where the walks and crossings land against the driveways; trees and lamps near the homes): asked 2026-12-28, answer to follow.

## 2. Maple Market Westbridge, the corner shop (site 30)

**Picture:** [westbridge/44-maple-market-westbridge.svg](westbridge/44-maple-market-westbridge.svg): the site from above, the floor plan and the front from Market Street. The 3D preview comes at World's next Studio turn, as for the park (section 1.6).

**The numbers and checks:** `lune run tools/westbridge-plan/maple-market-westbridge` prints every size below. It checks each line of Gameplay's list (docs/gameplay/PARK_SHOP_SQUARE_JOBS.md, section 5), the widest body and the neighbours.

**Already decided by Julie (2026-12-27, evening):**
- **The look, "perfect":** the first Maple Market's cream and green sign, striped awning and produce out front, on a smaller building shaped like Willow Crescent's homes. It has a porch, a bench or two facing the park, and a small inside: counter, drinks cooler, a few shelves, a bakery rack.
- **Who runs it:** Ms. Pham runs it for Mr. Russo, who owns both shops. She's portrait 55, uploaded as 77925002934929 (docs/gameplay/CUSTOMER_PORTRAIT_REGISTER.md).
- So the name ideas and the portrait suggestion asked of World are already settled.

### 2.1 Where, and how big

- **Where:** at Market Street and the crescent's east mouth, south of home 9, on the greybox site (x −245 to −215, z −1,085 to −1,060).
- **The building:** 30 × 24 (x −246 to −216, z −1,090 to −1,066), its front facing south onto Market Street's north sidewalk.
  - One storey: 14.5 to the eaves and 23.2 to the ridge (the homes are about 28).
  - A front gable as the homes have, with lap siding, corner boards, a gable band and a gable window.
  - The first shop's colours: sage siding, cream trim, maple green.
- **Everything is level with the sidewalk:** the forecourt, the porch and the shop floor (0.8), so there is no step anywhere.
- **The neighbours:**
  - the back wall is 31 from home 9's lot, and a low hedge 6 short of the lot screens it;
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
| **The side yard** | 10 × 24 | Pavers from the forecourt to the side door in the east wall: the delivery's flat spot (5 × 6) outside the door, and two wheelie bins and a recycling bin against a cedar screen |
| **The bed** | 10 × 4.5 | One dense, sandstone-edged Maplewood bed on the forecourt's west end |
| **Trees** | 4 maples | Street size (8,558 triangles each, about 34,000 in all): one by the bed, one behind the porch, two behind the shop |
| **Lights** | 6 | Four inside, the porch's and the side door's; none casts shadows (the rule: at most 16) |

### 2.3 Inside

Inside the walls the shop is 28.6 × 22.6 (646 square studs), with a ceiling at 12. Interior Design is asked to agree it (section 2.6).

- **The counter**, near the front on the west side, with the till on it. Ms. Pham's side behind it is 5 wide, and the way in behind it 10.8.
- **Shelves:** two of the first shop's grocery shelves back to back in the middle, and shelves along the east wall.
- **Along the back wall:** two drinks coolers (the Travel Center's) and the first shop's wooden bakery racks.
- **Finishes:** the first shop's pale marble floor and plaster-lined walls, four ceiling lights, and a window onto the porch.
- **For the biggest bodies:** every aisle and way is 5 or wider. The widest body is 3.9 across.

  | Between | Wide |
  |---|---|
  | The counter and the middle shelves | 8.8 |
  | The middle shelves and the east wall's | 6.1 |
  | The middle shelves and the coolers | 6.6 |
  | The windows and the middle shelves | 5.3 |
  | The way to the side door | 5.6 |

- **Open floor:** 521 square studs.

### 2.4 What players can do there

- **Walk in and shop**, look in through the windows, or sit on the porch facing the park.
- **Work (Gameplay's proposal, levels for Julie):** four jobs for Ms. Pham and Mr. Russo. The design gives each what it needs:

  | Gameplay's need | The design |
  |---|---|
  | Sweeping: 450 square studs or more, aisles 5 or wider | 521 square studs, every way 5 or wider |
  | Shelves: nine places for a box, reached within 3 | Nine: four on the east wall's shelves, four on the middle shelves, one on the bakery rack |
  | Boxes: a back or side door, a flat spot outside it, bins beside it | The side door (5 wide), a 5 × 6 spot outside it, three bins |
  | Windows: three or four front panes, top 12 or lower, nothing right in front | Four panes, top 10; the stands 5 clear of the glass |
  | Leaves: the porch and the sidewalk in front, flat, 8 or more deep | The forecourt is 10 deep and the porch 8, both level |
  | The counter: a place in front, a clear top, a way in 5 or wider | 8.8 clear in front; the way in 10.8 |
  | Bikes: a clear place to stop by the door | The rack on the forecourt's east end |

- Gameplay also asked for the address "Maple Market Westbridge", the model name `MapleMarketWestbridge` and the room `Interior`. The first shop keeps its name and place.

### 2.5 Reused, new, and the triangles

- **Reused, no new model:**
  - the first shop's sign, striped awning, produce stands and crates, chalkboard, grocery shelves and bakery racks;
  - the Travel Center's drinks coolers and till;
  - Westbridge's bench, the Commons' bike rack, and the homes' siding, trim and porch.
- **New, only with Julie's yes:** the wheelie bins by the side door (section 4, question 1).
- **Triangles:** measured at World's next Studio turn with the 3D preview (`Workspace.GP_ShopPreview`, removed by that name, nothing saved). Its trees add about 34,000.

### 2.6 Agreed with

- **Gameplay:** every line of their list is met (sent 2026-12-28, answer to follow).
- **Interior Design:** the inside, asked 2026-12-28, answer to follow.
- **Residential:** whether anything near home 9 needs to change, asked 2026-12-28.

## 3. Bridge Square (site 15)

**Picture:** [westbridge/45-bridge-square.svg](westbridge/45-bridge-square.svg), the plan from above. The 3D preview comes at World's next Studio turn, as for the park (section 1.6).

**The numbers and checks:** `lune run tools/westbridge-plan/bridge-square` prints every size below. It checks Gameplay's list (docs/gameplay/PARK_SHOP_SQUARE_JOBS.md, section 5):
- nothing stands on the event space, in the fountain's ring or in the way in from the boulevard;
- every table has 4 clear on at least two sides;
- every planter can be reached from two sides;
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
  - The towers north of Market Street and the shops need nothing from the square but the crossings.
- **No cars:** bollards stand where the crossings meet it.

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
| **Crossings over Market Street** | 6 wide | At the boulevard junction (x 33 to 39) and on the square's axis (x 108 to 114), with kerb ramps and bollards. For T&L to agree (section 3.5) |

### 3.3 What players can do there

- **Sit, meet and walk through:** the sitting area, the benches round the fountain, and the walks along Market Street and the south.
- **Events:** the event space takes the town's market (Gameplay's Market Day Setup: six stall tables and 24 chairs) and other events.
- **Work (Gameplay's proposal, levels for Julie):**
  - **Square Wash** (Ms. Tran): blow the leaves off one part of the paving, and pressure wash it and the ring round the fountain.
  - **Sitting Area Care** (Mrs. Bennett): wipe down the eight tables and four benches, pick up litter, water the planters.
  - **Market Day Setup** (Ms. Parker): set out the market on the event space.
  - **Painting later**, if anything looks worn: the planters' flat sides.

### 3.4 Reused, new, and the triangles

- **Reused:**
  - Maplewood Park's fountain;
  - Westbridge's bench and street lamp;
  - Maplewood's flowers;
  - the Enterprise Center's pavers.
- **New, only with Julie's yes:** an outdoor café set (a metal table with four chairs), made in Studio, for the sitting area (section 4, question 1). The park's new litter bin would be reused here.
- **Triangles:**
  - the trees, about 171,000 (20 maples);
  - the fountain, the planters' flowers and the rest are measured at World's next Studio turn, with the view from the boulevard and from the Enterprise Center's forecourt.

### 3.5 Agreed with

- **T&L:** the two Market Street crossings, whether World paints them now, and when they join the traffic's crosswalks. Asked 2026-12-28.
- **Gameplay:** their list, checked by the tool. Sent 2026-12-28.

## 4. For Julie, in one list

Each has a recommendation in italics.

1. **New models, made in Studio:** a picnic table, a litter bin and a dog bag dispenser for the park, wheelie bins for the shop's side yard, and an outdoor café set (a metal table with four chairs) for Bridge Square's sitting area. The bin is shared by the park and the square. *Recommended: yes to all five*, since the only picnic table we have is built from blocks.
2. **Reuse rather than new:** Maplewood Park's playground pieces in the park, and its two-tier fountain (1.6 times, in a bigger basin) in Bridge Square. *Recommended: reuse both*, so the two towns match.
3. **The park's trees:** 15 maples, 3 oaks and 4 pines (about 258,000 triangles), with no birches or dogwoods, which cost four and sixteen maples each. *Recommended: as drawn.*
4. **The park's name:** Willow Crescent Park or Crescent Green. *Recommended: Willow Crescent Park.*
5. **The shop's sign:** MAPLE MARKET with a small WESTBRIDGE under it, or MAPLE MARKET alone, as the first. *Recommended: with the small line*, so the two shops are told apart on sight, as they are on the phone.
6. **The shop's produce:** the two stands at the forecourt's front, 5 clear of the glass so the windows can be washed, not against the glass as at the first shop. *Recommended: as drawn.*
7. **Bridge Square's name:** as planned. *Recommended: keep it.*
