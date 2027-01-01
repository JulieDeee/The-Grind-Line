# Restaurant Row: the four insides, furnished

*Interior Design, 2026-12-31; checked against the generated pieces in Studio on 2027-01-01. A plan only: it builds, generates and uploads nothing.*

Julie approved Restaurant Row as drawn on 2026-12-31: "approve the restaurant row drawings" (APPROVALS_2026-12-31.md, item 6, picture 48). The yes covers "the insides as planned" in DOWNTOWN_SITES_17_18_22.md 1.3. This plan furnishes the four insides so World can build them. It gives every piece's place in world studs, says whether each piece exists, is built from parts or would have to be generated, and checks the walking rules.

On 2027-01-01 Julie asked for Restaurant Row to be finished: "go ahead and finish restaurant row" (APPROVALS_2027-01-01.md, item 3). World builds these insides from this plan and picture 51 without waiting for Julie's look at the fronts. Julie gets pictures of each inside and can change anything.

- **Picture 51:** `westbridge/51-restaurant-row-interiors.svg` (the four places from above, drawn to size, with every piece numbered as in the lists below).
- **The plan and its checks:** `tools/westbridge-plan/restaurant-row-interiors.luau`. Run `lune run tools/westbridge-plan/restaurant-row-interiors` from the repo folder. It checks every rule below, prints the piece lists and redraws picture 51. If World's builder moves a wall or a model needs a bigger place, change the numbers there and run it again.
- **Generated pieces:** three. World made them on 2026-12-31 and they're in Studio, hidden. Julie kept two as made: the espresso machine and the round bar stool, in its own bright red (APPROVALS_2027-01-01 item 10, in place of the deep oxblood of APPROVALS_2026-12-31 item 14). The third, the all-clay pizza oven, waits: its place stays empty until Julie sees its pictures and says yes (item 19). Their names, ids and sizes are in "The generated pieces" below. Nothing else here is generated.

## The four places at a glance

| | Fountain Coffee | Buttercup Bakery | Piazza Kitchen | WB Grill |
|---|---|---|---|---|
| Its feel | the neighbourhood coffee house | the country bakery | the family trattoria round its oven | the grill bar |
| Seats inside | 14 (12 at three café tables, 2 soft chairs) | none (its 8 terrace tables seat the shop) | 32 (24 at six tables, 8 at the pizza bar) | 26 (8 in two booths, 8 at the window tables, 5 at the chef's counter, 5 at the bar) |
| Lights | 8 | 10 | 12 | 12 |
| Swept floor (studs², 5-wide ways) | 359 | 246 | 494 | 472 |
| Guests' floor colour | honey oak boards, RGB 200,170,128 (lightness 71) | cream and powder-blue checks, RGB 238,231,214 and 178,201,218 (92 and 80) | pale cotto tiles, RGB 220,164,126 (72) | light polished concrete, RGB 186,183,177 (74) |
| Generated pieces it uses | the espresso machine | none | 8 round bar stools; the all-clay oven once Julie says yes | 18 round bar stools |

All four floors are well above the lightness of RGB 145 grey (60), so the sweeping job can see the dirt.

## What was checked (all pass)

| Rule (DOWNTOWN 1.3 and 1.6) | How the script checks it | Result |
|---|---|---|
| Aisles of 6 for guests | A 6 × 6 square slides from inside the front door, kept clear of every table, chair zone, counter, counter flap and staff area. It must come within 2 of every table with its chairs, every soft chair, the till and the washroom door. Chair zones keep 0.5 for pulling a chair out. | Every table, seat, till and washroom door is reached in all four |
| 4 behind counters and in kitchens | A 4 × 4 square slides from the back door with the counter flaps shut, as World builds them. It must reach all the floor behind the counters and in the kitchens and back rooms. | All reached in all four |
| Doors 4 wide, 5 clear | Every door a job or a guest uses is 4 wide or more. Each has a clear area 5 deep and the door's width plus 1 each side, on both sides of inside doors. No piece stands in any of them. | No piece in any clear area |
| A clear 6 × 3 inside each back door | The 6 × 3 lies inside the back door's 6 × 5 clear area, all in one room | Yes in all four (coffee: the kitchen; bakery: cake dispatch; trattoria and grill: the kitchen) |
| No way to the tables behind a counter | The shortest way from the front door to every table, seat and counter, for a walker narrower than the counter flaps, with the flaps open. None may pass behind a counter. (A test with a block put across the coffee nook's way shows the check catching a way through the flap.) | None does |
| Swept floors no darker than about RGB 145, ways of 5 | Lightness of each swept floor's darkest tile; a 5 × 5 square (chairs walk-through) sweeps the guests' floor and reports any floor it can't reach | All floors 71 or lighter; no floor left out in any place |
| Washrooms | A 5 × 5 clear square in each | Yes in all four |
| Under 16 lights | Counted per place, none casting shadows | 8, 10, 12, 12 |

## Each place's own look

None of the four uses anything from The Copper Spoon's dining room. That rules out its walnut table for ten, gold chairs and gold chargers, the wine runner, the rose centrepieces, the chandelier, the buffet and chafers, the sofa lounge and ivory armchair, the house plant, the slate chalkboard and the black steel pastry window. The kitchens do reuse its kitchen equipment (ovens, proofer, chiller, grill line, cold room, shelving). Customers never sit among those.

### Fountain Coffee: the neighbourhood coffee house

- **Walls and floor:** red brick inside, honey oak boards.
- **The counter:** a deep green tiled front with a pale marble-look top. The glass pastry case is set into its west end, the till and the espresso machine are on top, and the pick-up end is at the east.
- **Seats:** three of Bridge Square's café tables in the front windows (marble tops, green painted chairs with rattan seats). Two caramel leather soft chairs with a lamp table between them in the nook by the side window, facing into the café. The Morning Coffee print hangs over the lamp table.
- **Lights:** green glass pendants over the tables and the counter, and the nook's table lamp.
- **Menu board:** wood-framed, cream letters on deep green to match the counter (not slate).
- **Behind:** a small kitchen and store with a dish station and shelving; one washroom, reached from the café.

### Buttercup Bakery: the country bakery

- **Walls and floor:** whitewashed walls, powder-blue panelling, a cream and powder-blue check floor.
- **The shop:** tiered cakes and loaves on low displays in both front windows. A long counter across the shop, west to east: a bread rack, the cake case, a pastry case, the till counter (white beadboard front, butcher-block top), a second pastry case, the wrapping counter, a butter-yellow counter flap and a second bread rack.
- **The bakehouse behind glass:** a glass wall right behind the counter, so customers watch the bakers at the shaping bench, the decorating bench and the mixer. The rack oven, deck oven, proofer and blast chiller stand along the back.
- **Back rooms:** cake dispatch by the back door (a table of buttercup-yellow cake boxes and the flour store), a cold room, a staff washroom.
- **Lights:** white enamel dome pendants.

### Piazza Kitchen: the family trattoria round its oven

- **Walls and floor:** warm plaster walls, a pale cotto (terracotta) tile floor.
- **Seats:** olive-green leather banquettes along both halves of the front, under the arched doors' glass. Three tables for four on each, with cream cloths, Bridge Square's green bistro chairs with rattan seats, and place settings on cream ceramic chargers with green napkins.
- **The heart of the room:** a white marble-look pass across the back of the dining room, with eight pizza-bar stools in front. Behind it the kitchen is open, with the wood-fired oven in the middle (an all-clay dome and arch on a brick base), so the room is gathered round the fire. The oven's place stays empty until Julie says yes to its pictures. Basil in small terracotta pots and olive oil stand on the pass.
- **On the walls:** a tall wine rack on the west wall. The Lemons in a Bowl and Olive Branch prints hang on the east wall over the way to the washroom (x 149.5, z about −893.5 and −888.8, 5.9 to 9 up), where World placed them.
- **Lights:** terracotta pendants over the tables and the bar, and a warm light in the oven's mouth once the oven is in.
- **Behind:** a cold room in the kitchen's corner, the dry store by the back door, and a washroom with one wide open stall and no stall door.

### WB Grill: the grill bar

- **Walls and floor:** dark brick walls, light polished concrete.
- **Seats:** two oxblood leather booths back to back along the west wall. Two butcher-block high tables for four end to end in the big steel-grid window, with eight stools. Five stools at the chef's counter, facing the fire. All eighteen of the grill's stools are the round bar stool, in its own bright red beside the oxblood booths.
- **The bar:** dark oak on the east wall, inside the door, with five round bar stools, beer taps and a back bar of oak shelves, bottles and a mirror.
- **The open grill:** at the back, behind a dark brick counter with a thick oak ledge and a glass guard. The charcoal grill, griddle and fryers stand under one black hood.
- **Lights:** black cage pendants.
- **Behind:** the kitchen and cold room; a washroom beside the booths, with one wide open stall and no stall door.

## Changes from World's drawn rooms

Each change keeps the rooms World listed in 1.3. Each is there so the 6-wide aisles fit, or so a guest never passes behind a counter.

1. **Fountain Coffee:** the counter's back wall moves from z −882 to −881 (one stud more for the café, enough for the nook and a 6-wide way to the washroom door). The kitchen and washroom split at x 58, as drawn.
2. **Piazza Kitchen:** the kitchen is open behind the pass, so the oven is seen from the room ("round a wood-fired pizza oven at the pass"). The pass runs at z −886 to −883.5 and the kitchen behind it to the back wall. The cold room is a walk-in in the kitchen's west corner. "The store" is the dry store shelving by the back door. The washroom takes x 140 to 149.5 from z −882 (drawn from −880), so its door opens off the dining room.
3. **WB Grill:** the back is mirrored. The washroom goes to the west (x 150.5 to 161, beside the booths) and the kitchen to the east (x 161.3 to 189). That way the bar on the east wall leads staff straight into the kitchen, and guests reach the washroom door down the booth aisle without passing the bar. In place of loose tables between the booths and the bar, the window has two high tables end to end, and the grill counter has a chef's counter of five stools. Loose tables left no 6-wide way through the room.
4. **For World, Piazza Kitchen's front door:** the elevation in picture 48 draws the arched doors' leaves 3.3 wide (between mullions at the door's middle ± 1.65). The middle door at x 130 is the one that opens, and its leaf must be 4 wide (1.6: every door a job goes through is 4 wide). The doors at 117 and 143 stay shut, with the banquettes in front.
5. **Piazza Kitchen's and WB Grill's washrooms:** one wide open stall each, not two, with no stall door (Julie at the Travel Center, 2026-12-25; see "Doors" below).
   - **Where:** the stall stands in the back corner away from the door, open to the north. It's 4.0 × 5.9 at Piazza Kitchen (x 145.5 to 149.5) and 4.5 × 5.9 at WB Grill (x 150.5 to 155).
   - **Its size:** narrower than the Travel Center's 5.4, because the door's clear area takes the rest of the width. It's deeper than either of the two stalls drawn before (4.4), with about 2.8 clear in front of the toilet.
   - **The grill's vanity** moves east by 0.75 (x 155.25 to 161), so it clears the stall.

## The piece lists

Positions are world studs (x east, z north as −). "Centre" is the middle of each piece's place, and "size" is the place along x by along z. Library models are centred in their place. "Faces" is where the piece's front looks. "Have" is in the shared library, the home catalog or a builder already. "Parts" is built from parts in a builder. **Kept** is a generated piece Julie kept on 2026-12-31 (item 14), in Studio, hidden, under the name in "From". **Waits** is the all-clay oven, whose place stays empty until Julie says yes (item 19). A "-" size is a piece on a counter, wall or table.

### Fountain Coffee

| # | Piece | Centre (x, z) | Size | Faces | From | Status |
|---|---|---|---|---|---|---|
| F1 | café table for four | 52, -901 | 3.01 × 3.01 | - | CafeTable (3.01 across), 4 CafeChair (Bridge Square), set out from the table's real size | have |
| F2 | café table for four | 59, -901 | 3.01 × 3.01 | - | CafeTable (3.01 across), 4 CafeChair (Bridge Square), set out from the table's real size | have |
| F3 | café table for four | 66, -901 | 3.01 × 3.01 | - | CafeTable (3.01 across), 4 CafeChair (Bridge Square), set out from the table's real size | have |
| F4 | the counter (green tiled front, pale marble-look top) | 56.45, -890.25 | 11.1 × 2.5 | the square (north) | parts | parts |
| F5 | pastry case, in the counter (glass front, chilled; the bakery trays and cakes inside) | 53.45, -890.25 | - | the square (north) | parts: the pastry case (see the note); BakeryRollTray, CateringCupcakes in it | parts |
| F6 | till | 56.85, -889.9 | - | the back (south) | TCPosTerminal | have |
| F7 | espresso machine, on the counter | 59.2, -890.25 | - | the back (south) | EspressoMachineCandidate (1.55 wide, 2.24 deep), centred on the counter's depth; no grinder (from parts it read as a black block) | **kept** |
| F8 | the counter's west end panel | 50.75, -886.33 | 0.3 × 10.35 | - | parts | parts |
| F9 | the counter's east end | 62.15, -889.1 | 0.3 × 4.8 | - | parts | parts |
| F10 | the counter flap (a half door, 3 wide) | 62.15, -885.2 | 0.3 × 3 | - | parts | parts |
| F11 | back counter (batch brewer, sink, cups; the milk fridge under it) | 59, -882.17 | 6 × 2.05 | the square (north) | parts; TCCoffeeBrewer, CateringMiniFridge | parts |
| F12 | the menu board, on the wall over the back counter (8 to 11 up) | 57, -881.22 | - | the square (north) | the shared menu board builder | parts |
| F13 | soft chair (caramel leather) | 42.7, -883.1 | 3.4 × 3.9 | the square (north) | UrbanLivingArmchair (home catalog) | have |
| F14 | side table and lamp (its place runs out to the chairs' fronts) | 45.8, -883.1 | 2.8 × 3.9 | the square (north) | UrbanLivingSideTable (home catalog) | have |
| F15 | soft chair (caramel leather) | 48.9, -883.1 | 3.4 × 3.9 | the square (north) | UrbanLivingArmchair (home catalog) | have |
| F16 | the Morning Coffee print, over the side table | 45.8, -881.22 | - | the square (north) | MorningCoffeePrint (the home wall prints) | have |
| F17 | combi oven on a stand, worktable, hand-wash basin | 45.4, -879.7 | 8.8 × 2.3 | the back (south) | CateringCombi; the worktable and basin from parts | have |
| F18 | store shelving (beans, cups, syrups, milk crates) | 45.4, -873.65 | 8.8 × 1.3 | the square (north) | Copper Spoon's shelving (code) | parts |
| F19 | dish station (two-bowl sink, glass washer, rack shelf) | 56.92, -876.92 | 1.85 × 7.85 | west | parts | parts |
| F20 | toilet, grab bars (in the corner, its back to the east wall) | 68.05, -874.4 | 2.9 × 2.8 | west | SawyerToilet (1.6 wide, 2.9 deep), GrabBar on the back wall beside it | have |
| F21 | vanity and mirror | 59.22, -878.1 | 2.15 × 3 | east | SawyerVanity (2.9 along the wall, 2.1 deep) | have |

### Buttercup Bakery

| # | Piece | Centre (x, z) | Size | Faces | From | Status |
|---|---|---|---|---|---|---|
| B1 | window display: tiered cake stands, loaves | 78.25, -903.25 | 15.5 × 1.5 | the square (north) | a low shelf from parts; CateringCake, CateringCupcakes, BakeryLoafRow on its west 13; its east 2.5 (x 83.5 to 86) left bare for wiping | parts |
| B2 | window display: tiered cake stands, loaves | 101.75, -903.25 | 15.5 × 1.5 | the square (north) | a low shelf from parts; CateringCakeSmall, CateringMacarons, BakeryRollTray on its east 13; its west 2.5 (x 94 to 96.5) left bare for wiping | parts |
| B3 | bread rack, open-backed (loaves, rolls, baguettes) | 73, -895.25 | 5 × 2.5 | the square (north) | Maple Market's wooden racks (code) with BakeryLoafRow, BakeryRollTray, BakeryBaguettes | have |
| B4 | cake case | 77.75, -895.25 | 4.5 × 2.5 | the square (north) | CateringDisplay | have |
| B5 | pastry case | 82.5, -895.25 | 5 × 2.5 | the square (north) | parts: the pastry case (see the note); CateringMacarons, CateringCupcakes in it | parts |
| B6 | the counter with the till (white beadboard front, butcher-block top) | 87.25, -895.25 | 4.5 × 2.5 | the square (north) | parts; TCPosTerminal on it | parts |
| B7 | pastry case | 92, -895.25 | 5 × 2.5 | the square (north) | parts: the pastry case; BakeryRollTray, CateringCakeSmall in it | parts |
| B8 | wrapping counter (cake boxes, scale, paper bags) | 97.75, -895.25 | 6.5 × 2.5 | the square (north) | parts | parts |
| B9 | the counter flap (butter-yellow half door, 3 wide) | 102.5, -895.25 | 3 × 2.5 | - | parts | parts |
| B10 | bread rack, open-backed | 106.75, -895.25 | 5.5 × 2.5 | the square (north) | Maple Market's wooden racks (code), as B3 | have |
| B11 | rack oven | 72.75, -881.4 | 4.5 × 4.5 | east | Copper Spoon's RackOven (parts in its builder: save it as a piece) | parts |
| B12 | deck oven | 78, -880.65 | 6 × 3 | the square (north) | CateringDeckOven | have |
| B13 | proofer | 82.8, -880.65 | 3.6 × 3 | the square (north) | Copper Spoon's Proofer (parts: save it as a piece) | parts |
| B14 | hand-wash basin | 92.25, -879.88 | 1.3 × 1.45 | the square (north) | Copper Spoon's handWash (code) | parts |
| B15 | blast chiller | 108.05, -880.65 | 2.9 × 3 | the square (north) | Copper Spoon's BlastChiller (parts: save it as a piece) | parts |
| B16 | dough mixer | 100.3, -887.45 | 2.6 × 2.5 | the back (south) | CateringMixer | have |
| B17 | shaping bench (oak top, flour bins under), the bakers facing the glass | 85.25, -887.45 | 11.5 × 2.5 | the back (south) | parts (Copper Spoon's worktable, an oak top) | parts |
| B18 | decorating bench (white top; the turntable and piping station on it) | 95, -887.45 | 8 × 2.5 | the back (south) | a bench from parts; CateringDecorating on it | parts |
| B19 | cooling rack on wheels | 102.4, -887.58 | 1.6 × 2.25 | the back (south) | Copper Spoon's SpeedRack (parts) | parts |
| B20 | store shelving (flour, sugar, boxes) | 71.25, -875.92 | 1.5 × 5.85 | east | Copper Spoon's shelving and sacks (code) | parts |
| B21 | cake dispatch table (buttercup-yellow cake boxes) | 75.85, -877.95 | 7.7 × 1.8 | the back (south) | parts; CateringCake, CateringCupcakes | parts |
| B22 | cold room racks | 100.1, -875.92 | 1.5 × 5.85 | west | Copper Spoon's shelving (code) | parts |
| B23 | toilet, grab bars (in the corner, its back to the east wall) | 108.05, -874.3 | 2.9 × 2.6 | west | SawyerToilet (1.6 wide, 2.9 deep), GrabBar on the back wall beside it | have |
| B24 | vanity and mirror, on the east wall | 108.45, -877.35 | 2.1 × 2.9 | west | SawyerVanity (2.9 along the wall, 2.1 deep) | have |

### Piazza Kitchen

| # | Piece | Centre (x, z) | Size | Faces | From | Status |
|---|---|---|---|---|---|---|
| P1 | banquette (olive-green leather, high back) | 118.4, -903 | 15.8 × 2 | the back (south) | parts | parts |
| P2 | banquette (olive-green leather, high back) | 141.6, -903 | 15.8 × 2 | the back (south) | parts | parts |
| P3 | table for four (cream cloth to the top's edge; the banquette seats two) | 112.75, -900.75 | 4.5 × 2.5 | - | parts; 2 CafeChair (Bridge Square) | parts |
| P4 | table for four | 117.25, -900.75 | 4.5 × 2.5 | - | parts; 2 CafeChair (Bridge Square) | parts |
| P5 | table for four | 121.75, -900.75 | 4.5 × 2.5 | - | parts; 2 CafeChair (Bridge Square) | parts |
| P6 | table for four | 138.25, -900.75 | 4.5 × 2.5 | - | parts; 2 CafeChair (Bridge Square) | parts |
| P7 | table for four | 142.75, -900.75 | 4.5 × 2.5 | - | parts; 2 CafeChair (Bridge Square) | parts |
| P8 | table for four | 147.25, -900.75 | 4.5 × 2.5 | - | parts; 2 CafeChair (Bridge Square) | parts |
| P9 | chairs, 12 (green bistro chairs with rattan seats) | - | - | - | CafeChair (Bridge Square) | have |
| P10 | place settings, 24 (a cream ceramic charger, green napkins) | - | - | - | Hospitality.placeSetting, its charger not Metal | have |
| P11 | wine rack on the west wall | 111, -891.5 | 1 × 11 | east | parts | parts |
| P12 | the pass counter (white marble-look top, cream tiles with a terracotta band) | 113.75, -884.75 | 6.5 × 2.5 | the square (north) | parts | parts |
| P13 | the pass flap (3 wide) | 118.5, -884.75 | 3 × 2.5 | - | parts | parts |
| P14 | pizza bar stools, 8 | 130, -887 | 18 × 2 | - | 8 BarStoolCandidate, in its own bright red | **kept** |
| P15 | basil in small terracotta pots, olive oil, a stack of plates on the pass | 130, -884.75 | - | - | parts | parts |
| P16 | wood-fired pizza oven (its mouth to the room) | 126.5, -876 | 6 × 6 | the square (north) | PizzaOvenTerracottaCandidate with its top repainted: an all-clay dome and arch on a brick base. The place stays empty until Julie says yes | **waits** |
| P17 | cold room (white panels, a door on its north face) | 113.5, -875.75 | 6 × 5.5 | the square (north) | Copper Spoon's WalkIns (parts) | parts |
| P18 | range under a hood | 118.5, -874.5 | 4 × 3 | the square (north) | CateringRange; the hood from parts | have |
| P19 | combi oven | 122, -874.5 | 3 × 3 | the square (north) | CateringCombi | have |
| P20 | dish station (sink, dishwasher, racks) | 137.72, -882.35 | 4.25 × 2.3 | the back (south) | parts (its racks too: EventDishCrates, 4.15 tall, would sit on it at 0.29) | parts |
| P21 | dry store shelf (flour, tins, wine) | 139.07, -877.1 | 1.55 × 8.2 | west | Copper Spoon's shelving (code) | parts |
| P22 | one wide open stall, no stall door (its toilet on the back wall) | 147.5, -875.95 | 4 × 5.9 | the square (north) | parts: the Travel Center's one open stall (restroom()), its unseen guards and CameraZone; SawyerToilet, GrabBar | parts |
| P23 | vanity, mirror and hand dryer | 142.78, -874.05 | 5.25 × 2.1 | the square (north) | SawyerVanity (2.9 × 2.1), as in the Travel Center's restrooms; the mirror and hand dryer from parts | have |
| P24 | the Lemons in a Bowl print, over the way to the washroom | - | - | west | LemonsPrint (the home wall prints), 5.9 to 9 up | have |
| P25 | the Olive Branch print, over the way to the washroom | - | - | west | OliveBranchPrint (the home wall prints), 5.9 to 9 up | have |

### WB Grill

| # | Piece | Centre (x, z) | Size | Faces | From | Status |
|---|---|---|---|---|---|---|
| G1 | booth bench (oxblood leather, high back) | 152.75, -903 | 4.5 × 2 | the back (south) | parts | parts |
| G2 | booth table for four (butcher-block oak, black base) | 152.75, -900.75 | 4.5 × 2.5 | - | parts | parts |
| G3 | booth bench (back to back with the first booth's) | 152.75, -896.5 | 4.5 × 2 | the back (south) | parts | parts |
| G4 | booth table for four | 152.75, -894.25 | 4.5 × 2.5 | - | parts | parts |
| G5 | two high tables for four, end to end in the window (butcher-block tops, black bases) | 167.25, -900.75 | 10.5 × 2.5 | - | parts; 8 BarStoolCandidate round them, in its own bright red | parts |
| G6 | the bar (dark oak top, black panelled front, a dark foot rail) | 182.55, -891.8 | 2.5 × 11.6 | west | parts | parts |
| G7 | the bar's north end | 182.65, -897.75 | 2.7 × 0.3 | - | parts | parts |
| G8 | the bar flap (3 wide) | 185.5, -897.75 | 3 × 0.3 | - | parts | parts |
| G9 | bar stools, 5 | 180.3, -891.8 | 2 × 10.6 | - | 5 BarStoolCandidate, in its own bright red | **kept** |
| G10 | back bar (oak shelves, bottles, a mirror, beer coolers under) | 188.4, -890.55 | 1.2 × 14.1 | west | parts | parts |
| G11 | beer taps on the bar (black and oak) | 182.5, -892 | - | - | parts | parts |
| G12 | the grill counter (dark brick front, thick oak ledge, a glass guard) | 172.4, -884.75 | 22.8 × 2.5 | the square (north) | parts | parts |
| G13 | chef's counter stools, 5, facing the fire | 167, -887 | 11 × 2 | - | 5 BarStoolCandidate, in its own bright red | **kept** |
| G14 | the grill line: charcoal grill, griddle, two fryers, under one black hood | 166.4, -874.5 | 10.2 × 3 | the square (north) | Copper Spoon's Charbroiler, Griddle, Fryers, Hood (parts: save them as a piece) | parts |
| G15 | range and combi oven, side by side on the west wall | 162.8, -879.75 | 3 × 7.5 | east | CateringRange, CateringCombi | have |
| G16 | cold room (white panels, a door on its north face) | 185.9, -875.75 | 6.2 × 5.5 | the square (north) | Copper Spoon's WalkIns (parts) | parts |
| G17 | dish station (sink, dishwasher, glass racks) | 180.55, -874.15 | 4.5 × 2.3 | the square (north) | parts (its racks too: EventGlassRacks, 3.55 tall, would sit on it at 0.34) | parts |
| G18 | one wide open stall, no stall door (its toilet on the back wall) | 152.75, -875.95 | 4.5 × 5.9 | the square (north) | parts: the Travel Center's one open stall (restroom()), its unseen guards and CameraZone; SawyerToilet, GrabBar | parts |
| G19 | vanity, mirror and hand dryer | 158.12, -874.05 | 5.75 × 2.1 | the square (north) | SawyerVanity (2.9 × 2.1), as in the Travel Center's restrooms; the mirror and hand dryer from parts | have |

### Walls this plan assumes

The shell is World's. The plan takes the outer walls as 1 thick, so the inside faces are at z −904 (front) and −873 (back), with party walls at x 69.5 to 70.5, 109.5 to 110.5 and 149.5 to 150.5. Inside walls are 0.3 thick:

- **Fountain Coffee:** the counter's back wall at z −881.15 to −880.85, with the staff door at x 51 to 55 and the washroom door at 64.5 to 68.5. The kitchen and washroom wall at x 57.85 to 58.15.
- **Buttercup Bakery:** the glass wall at z −889 to −888.7, with a glazed door at x 104.5 to 108.5. The back rooms' wall at z −879.15 to −878.85, with doors at x 86.5 to 90.5 (dispatch), 94 to 98 (cold room) and 101.5 to 105.5 (washroom). Walls at x 91.85 to 92.15 and 100.85 to 101.15 behind it.
- **Piazza Kitchen:** the washroom's west wall at x 139.85 to 140.15 from z −883.5 back. Its north wall at z −882.15 to −881.85 from x 144.5 to 149.5, with the door at 140.15 to 144.5.
- **WB Grill:** the washroom's east wall at x 161 to 161.3 from z −883.5 back. Its north wall at z −882.15 to −881.85, with the door at x 156 to 160.

### Doors and their clear areas

| Place | Front door (clear inside) | Back door (its 6 × 3 inside) | Inside doors' clear areas |
|---|---|---|---|
| Fountain Coffee | x 41 to 46 (x 41 to 47, z −904 to −899) | x 51 to 55 (x 50 to 56, z −876 to −873) | staff door x 50.9 to 56 counter side, 50 to 56 kitchen side; washroom door x 63.5 to 69.5 both sides; each 5 deep |
| Buttercup Bakery | x 87.5 to 92.5 (x 86.5 to 93.5, z −904 to −899) | x 81 to 85 (x 80 to 86, z −876 to −873) | glazed door x 103.5 to 109.5 both sides; dispatch, cold room and washroom doors 6 wide both sides; each 5 deep |
| Piazza Kitchen | x 127.5 to 132.5, the middle arch (x 126.5 to 133.5, z −904 to −899) | x 133 to 137 (x 132 to 138, z −876 to −873) | washroom door x 140.15 to 145.5 both sides; the cold room's door x 110.5 to 116.5; the pass flap x 116 to 121 both sides |
| WB Grill | x 182.5 to 187.5 (x 181.5 to 188.5, z −904 to −899) | x 173 to 177 (x 172 to 178, z −876 to −873) | washroom door x 155 to 161 both sides; the cold room's door x 182.9 to 188.9; the bar flap x 183.8 to 187.8 behind the bar |

The counter flaps are 3 wide. That is narrower than the guide's 3.5 walker, so the guide's way never goes behind a counter. World builds them as shut half doors, so no door prompt gets in the way of the wiping jobs. Staff reach behind every counter from the back door instead: the 4-wide walk above is checked with every flap shut.

**Washroom doors swing out, and no stall has a door.** Julie asked for both at the Travel Center on 2026-12-25, after cleaning its restrooms: "can we remove the doors on the stalls and the doors going into the bathrom should swing out", then "lets make it just one stall each". So all four places' washroom doors swing out, into the room they open from, and each door's 5-deep clear area on that side holds its swing. Piazza Kitchen's and WB Grill's washrooms have one wide open stall each (P22, G18), built from parts like the Travel Center's (TravelCenter.luau, `restroom()`): a SawyerToilet on the back wall with its grab bars and paper holder, no stall door, unseen guards over the stall's walls and round the toilet, a lower unseen ceiling, and the CameraZone (MaxZoom 5, NoClimbing).

## The generated pieces (in Studio, hidden)

Julie said yes to nine new pieces for Restaurant Row, the bank and the daycare: "Yes, make all nine" (APPROVALS_2026-12-31 item 10). World generated them with Studio's own generator on 2026-12-31. They're in `ServerStorage.GrindLineAssets` under the names below, hidden, and nothing in the map uses them yet. They were saved in version 172 and are in version 174 (World's table in the save notes). Julie kept eight as made (item 14). The red pizza oven was made again in terracotta, and its top is being repainted all clay (item 19).

| Model in GrindLineAssets | Generated asset id | Size, x × y × z (studs) | Triangles | Julie | Where it goes |
|---|---|---|---|---|---|
| EspressoMachineCandidate | 118859709755765 | 1.55 × 1.80 × 2.24 | 3,274 | kept | Fountain Coffee's counter, F7 |
| BarStoolCandidate | 92793159569493 | 1.31 × 2.50 × 1.32 | 3,172 | kept as made, bright red | 26 stools: Piazza Kitchen's pizza bar, P14 (8); WB Grill's window tables, G5 (8), bar, G9 (5) and chef's counter, G13 (5) |
| PizzaOvenTerracottaCandidate | 127655468693531 | 6.00 × 7.46 × 5.98 | 9,586 | waits for the all-clay top's pictures | Piazza Kitchen, P16, left empty until Julie says yes |
| PizzaOvenCandidate (the red one) | 139839438274333 | 6.00 × 6.61 × 5.93 | 6,434 | not used, as Julie asked | nowhere |
| ParasolCandidate (Canopy, Pole, Base) | 86838592581740 | 6.4 × 8.9 × 6.4 | 3,736 | kept, tinted green, blue or cream | the terraces outside, built with the fronts (picture 48), not these insides |
| CashMachineCandidate | 121606937850983 | 2.60 × 3.63 × 2.25 | 2,242 | kept | site 18: First Westbridge Bank's boulevard wall |
| StrongroomDoorCandidate | 130919176867884 | 8.14 × 8.36 × 3.08 | 8,234 | kept | site 18: the bank, shut |
| KennelCandidate (Frame, DoorLeft, DoorRight, Cushion) | 81746548241973, split in Studio | 2.95 × 2.20 × 3.28, the doors open | 4,340 | kept | site 18: the daycare's nap room |
| DogBedCandidate | 125859990177311 | 2.57 × 0.80 × 2.57; the small bed is the same at 0.75 (1.93 across) | 3,968 | kept | site 18: the daycare |
| AgilityTunnelCandidate | 87947994449746 | 3.26 × 2.40 × 7.42, straight | 3,838 | kept | site 18: the daycare's yard |

The last five are for `BANK_AND_DAYCARE_INTERIORS.md`, not Restaurant Row. The three used here:

1. **The espresso machine** (Fountain Coffee, F7).
   - **As made:** a pale grey body with one group head, two steam wands and two gauges, and no name.
   - **Its place:** it's 1.55 wide and 2.24 deep, deeper than it is wide. Its front (the group head) faces the barista, so its depth runs across the counter. The counter is 2.5 deep (z −891.5 to −889), and the machine sits centred on it, 0.13 from each edge. F7's place is 2.8 × 2.3, with the machine at x 57.9 to 59.45.
   - **No grinder.** Built from parts, it read as a plain black block beside the machine (World's picture, 2027-01-01), so it's left out. No tenth piece.
2. **The round bar stool** (26 in all).
   - **As made:** a round seat with a low back, on one black post with a foot ring and a round black base. The seat came out bright red.
   - **Its colour:** it stays in its own bright red. Julie first kept it with the red darkened (APPROVALS_2026-12-31 item 14). Darkening it in Studio needed an upload, which Roblox refused, and on 2027-01-01 Julie said "i like the brighter red bar stools" (APPROVALS_2027-01-01 item 10). So there's no tint and no upload. The post, ring and base stay black.
   - **Its size:** 1.31 × 1.32 and 2.5 tall, for the pass, the bar and the high tables (3.6 to 3.8 high). It's walk-through like the chairs. Each stool zone is 2 deep (the stool plus 0.5 to pull it out), with 2.1 or more per stool along the counter.
3. **The pizza oven** (Piazza Kitchen, P16): it **waits**.
   - **The oven:** the terracotta oven as generated, `PizzaOvenTerracottaCandidate`, 6.00 × 7.46 × 5.98 with its black flue.
   - **Julie's change:** she liked it, but the whole top must be terracotta, with no white (item 19). The dome and the arch round the mouth become all clay. The brick base, the pale stone shelf and the black flue stay.
   - **World's part:** World repaints its picture (Executive Development's notes, `terracotta-oven-2-2026-12-31`). Julie sees it in the game before it's placed, and the new picture is uploaded only after her yes.
   - **Until then:** the place, 6 × 6 against the back wall with its mouth to the room, is kept clear. Nothing else goes there, and the checks treat it as taken. The light in its mouth waits with it. The red `PizzaOvenCandidate` is not used.

No other generated piece is used inside. Piazza Kitchen's chairs are Bridge Square's green bistro chairs (CafeChair), which we already have. The coffee house's café tables use the same chair, so if Julie later wants the trattoria to have a chair of its own (a dark bentwood chair with a rush seat), that would be a tenth new piece and a new ask.

Pieces built from parts, new to these four, with one builder each: the pastry case (a glass case on a wood or tile base with two lit shelves), the booth and the banquette, the restaurant tables, the counters and flaps, the wine rack, the back bar and the menu board (DOWNTOWN 5.2's shared builder). Pieces to save as library copies from The Copper Spoon's builder: the rack oven, proofer, blast chiller, the grill line (Charbroiler, Griddle, the Fryer units and the Hood), the cold room, the speed rack and the shelving. Maple Market's wooden bread racks are in its code and get saved the same way.

## For World's builder

- **Positions:** each piece's place is in the lists. Centre each library model in its place, facing where the list says. If a model turns out bigger than its place, change the place in the script and run it again: it says at once whether every rule still holds.
- **Lights:** the counts above are the most each place uses. None casts shadows. The trattoria has 11 until its oven is in, since the light in the oven's mouth comes with the oven.
- **Materials:**
  - No Metal on anything seen, because it reads brass on phones. The grill's table bases, cage pendants and beer taps are a dark painted finish. The till, the espresso machine and the stools keep their own looks.
  - No Fabric on the trattoria's cloths: a plain cream finish.
  - Hospitality.placeSetting's own charger is gold Metal, so pass `opts.charger` with a cream ceramic look. It always lays a goblet and a champagne flute, so the trattoria needs it to take an option to leave the flute out.
- **For the jobs:**
  - a WorkEntrance just inside each front door, in its clear area;
  - the bakery's glass wall is inside glass, so name it something other than "Glass" (only the street windows count for window washing) unless Gameplay asks for it;
  - the swept floors are the guests' floors above: every bit of them is reached by a 5-wide way;
  - the wiping jobs find what they clean by name, in one `Guests` model in each place's `Inside`: see Gameplay's `docs/gameplay/RESTAURANT_ROW_NAMES.md`;
  - part of every top stays bare along its front. The bakery's two window displays keep their ends by the front door bare instead, full depth: B1's east 2.5 (x 83.5 to 86) and B2's west 2.5 (x 94 to 96.5). Their goods stand on the other 13, none made smaller. A front strip won't do there, because the goods need the displays' whole 1.5 depth. (Gameplay's yes, 2027-01-01.)
  - the bakery has the least to wipe of the four, so keep as much of the till counter (B6) and the wrapping counter (B8) bare along their fronts as their things allow. That's Gameplay's wish, not a rule.
- **Parts:** each place is well under 2,000. The largest is the trattoria, at about 900 with its 24 place settings (about 8 parts each), the banquettes, the wine rack and its bottles, and the kitchen. The others are about 500 to 700.
- **Upper floors:** closed, with blinds and a lamp in the windows, as drawn.
- **Nothing is taken from The Copper Spoon's rooms:** its kitchen pieces are saved as library copies and laid fresh here.
