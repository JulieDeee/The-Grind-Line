# Restaurant Row: the names its jobs look for

*(Gameplay Development, 2027-01-01, for World and Interior Design. The eleven jobs and two deliveries are written and switched off, [BIKE_LANES_AND_RESTAURANT_ROW_JOBS.md](BIKE_LANES_AND_RESTAURANT_ROW_JOBS.md). The jobs find what's cleaned by its name and place, so a piece with another name, or in another model, is never cleaned.)*

## Outside: nothing to change

World's builder has every name already, and all seven outside jobs were played to the end against it, outside Roblox, on the game's own server code (`tests/restaurantrow.luau`).

| Job | What it finds |
|---|---|
| Row Windows | every fixed pane named `Glass` or `TransomGlass` in `Westbridge.RestaurantRow`, its top 12 or lower. Door leaves (`DoorGlass`) are left alone |
| The four terraces | `<Place>.Terrace.Table1`, `Table2` … each holding its `Table` and `Chair1` to `Chair4` |
| Row Front Walk, Row Back Yards | the ground itself: no names |
| The guide, for the insides | the `WorkEntrance` at each front door, its `Site` the place's name |

## Inside: one model called `Guests`

**World's insides have every name (main 13d59d4b), checked 2027-01-01:** the four inside jobs are played to the end in World's own build, outside Roblox, and every piece below is wiped (`tests/restaurantrow.luau`). Only the coffee shop's three chairs between a table and the front window are left alone: there's nowhere to stand beside them.

Each place's `Inside` holds one Model named **`Guests`**, and everything to be wiped is **directly in it**. Several pieces may share a name.

| Name in `Guests` | What it is | Coffee | Bakery | Piazza | Grill |
|---|---|---|---|---|---|
| `Table` | a table with a clear top | F1, F2, F3 | – | – | G2, G4, G5 |
| `Chair` | a chair | the 12 café chairs, and the soft chairs F13 and F15 | – | the 12 loose chairs | – |
| `Stool` | a stool | – | – | the 8 at the pizza bar | 18: G5's 8, G9's 5, G13's 5 |
| `Counter` | a counter wiped from the **north** side | F4 | B6, B8 | the pizza bar and P12 | G12 |
| `Bar` | a counter wiped from the **west** side | – | – | – | G6 |
| `Display` | a window display wiped from the **south** side | – | B1, B2 | – | – |

- **Each is a Model or one part, with nothing else in it.** The till, the espresso machine, the pastry case, the cakes, the pots and the taps stand **outside** it (in `Inside`, or a model of their own). The cloth then goes round them.
- **Leave part of every counter free, along its front:** about a third. Where something stands on the top, or between there and the front, it isn't wiped.
- **The bakery's two window displays keep their end by the front door free instead,** the full depth (Interior Design, 2027-01-01): B1's east 2.5 (x 83.5 to 86) and B2's west 2.5 (x 94 to 96.5). The cakes and loaves stand on the other 13.
- **The more of B6 and B8 stays free, the better:** Bakery Cleaning has the least to wipe of the four.
- **Piazza Kitchen's six laid tables stay out of `Guests`:** Mr. Romano says "My tables are already set, so leave those to me!" The banquettes stay out too.
- **No inside glass is named `Glass` or `TransomGlass`** (the bakehouse's glass wall, the grill's guard, the pastry cases). Row Windows would try to wash it from the street. `CaseGlass` or `GuardGlass` is fine.
- **Nothing stands on a `Table`.** Its top is wiped whole, so a menu or a sauce bottle on it would have marks under it.
- **Chairs and stools walk-through,** as on the terraces.
- **Nothing solid over a seat or a table under 5 studs up,** lamps included.

## The back yards

Closed for the job as Transportation & Logistics worked it out (`docs/world/RESTAURANT_ROW_VANS.md`): x 40 to 190, z −872 to −863, the tape at z −863.5 and 0.8 in at the two ends. If the bins or the bays move, tell Transportation & Logistics and Gameplay.

## Deliveries

- **Back doors:** each delivery is handed over at 1.5 inside the back door (x 53, 83, 135 and 175, z −874.5). Interior Design's clear 6 by 3 is all it needs.
- **Meals Out** is collected at x 114, z −887.6, in front of the counter P12. Two or three white boxes appear on its top at x 113.75, z −884.75, 3.8 above the floor. Please keep that end of P12 clear.

## The swept floors

From Interior Design's plan, the guests' side only. If a wall or a counter moves, tell Gameplay: these are in `src/shared/Config/Floors.luau`.

| Place | Swept (x; z) |
|---|---|
| Fountain Coffee | 41.4 to 69.1; −903.6 to −892, and both ways past the counter |
| Buttercup Bakery | 70.9 to 109.1; −902.3 to −896.7, and in at the door |
| Piazza Kitchen | 111.6 to 149.1; −899.4 to −886.3, in at the door, and to the washrooms |
| WB Grill | 150.9 to 188.6; −898.2 to −886.3, in at the door, and to the washrooms |
