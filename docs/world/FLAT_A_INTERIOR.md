# Block A's flat: the inside (Interior Design, 2026-12-27)

**Status: in Studio, not saved (2026-12-27).** The 13 models are made and kept in Studio's server storage
(`ServerStorage.InteriorProps`), where players never download them; version 144 (a safety save) holds the first 13,
and the retake's new drawer unit and oven wait for the next save. Flat A2 was drawn for pictures in test plays only.
Nothing is drawn for players yet. The retake's pictures went to Julie through Executive Development (section 10),
and a second flat waits for their answer (section 9). After the retake Julie asked for the kitchen to be redone and
the table for four to have all four chairs (section 11). Smooth walls are approved and on main; they go into Studio
at Interior Design's next turn.

**What it's built on:**
- [HOME_BUYING_PLAN.md](HOME_BUYING_PLAN.md) section 5, approved by Julie on 2026-12-27;
- Residential's rooms and places, `src/shared/Config/HomePlans.luau` (flat A, sheet 31);
- the paints, floors and prices Julie approved the same day ("yes too all").

**Which flats:** A2 to A5, the four for sale. A1 is Ms. Young's. A3 and A5 are the mirror image of A2 and A4: the
same inside, turned left to right, so the fridge always stands by the front wall.

## 1. What comes with the flat (the standard package)

Every buyer gets all of this free. Furniture is never part of it, and there's no welcome gift (Julie, 2026-12-27): the
three looks' walls and floors, the bed and the sofa are all bought. Only the owner and their guests see the inside,
and only while they're at the flat.

| Room | What's there |
|---|---|
| **Living room and kitchen** (one room, one floor) | Walls and floor in the look the owner picks. White skirting. The kitchen along the wall to the landing: a tall fridge-freezer in the corner by the front wall, then the sink, a drawer unit, the oven with a black glass hob, and a narrow filler by the hall. One pale stone worktop, a white tile splashback, two wall cupboards and a steel cooker hood. Three flush ceiling lights, and a pendant over the table for four. Raised roller blinds on the three front windows, the balcony door and the end window |
| **Hall and laundry closet** | The living room's walls and floor, as one room. A flush light. In the closet: a stacked washer and dryer, and three oak shelves beside it |
| **Bedroom** | Walls and floor in the look. White skirting. Two flush lights. A raised blind on the window |
| **Bathroom** | Walls in the look; white tiles behind the basin and toilet up to the mirror, and round the bath up to the door heights. The bath along the back wall, its taps and shower at the right end, a glass screen, a tiled ledge at the left end. The basin on its vanity, a mirror over it, the toilet. A flush light. A raised blind on the frosted window |

**Measurements are Residential's.** Every piece on the floor stands inside its place on the floor plan, so the ways kept
clear stay clear. The tests check this for each of them, in both the flat and its mirror image.

**The lights are the same as today's.** Same warm white, same brightness, same reach, no shadows. While the inside is
drawn, the shell's own blinds and lights are hidden on the owner's screen, as the standard says. Nobody else's
screen changes.

## 2. What each piece is made of

| How | Pieces |
|---|---|
| **New models, made with Studio's generator** (Julie's yes first: the list in section 4) | Fridge-freezer unit, sink unit, oven unit, drawer unit, wall cupboard (used twice), cooker hood, stacked washer and dryer, bath, pendant shade |
| **Reused, already in the game** | The toilet and the basin on its vanity (Sawyer Lumber's display pieces), and the kitchen tap (the trade counter's). If one doesn't look right in the flat, it joins the list instead |
| **Plain parts in Roblox's own materials and our colours** (no uploads) | Paint, floors, skirting, tiles, the splashback, the worktop, the hob's glass, the filler, the shelves, the bath's ledge and screen, the taps and shower, the mirror, the ceiling lights, the pendant's cord, the blinds |

**Until a model is made, nothing stands in its place.** The pendant is the exception: a flush light hangs there instead,
so the table is never dark.

**Three materials changed after the first pictures (2026-12-27):**
- **The worktop** is Roblox's marble, pale stone. Granite showed dark brown.
- **The hob** is a plain black top with a faint shine.
- **The mirror** is pale silver glass (196, 202, 206) with no shine. Foil, tried first, looked crumpled in the lit
  pictures (the retake, 2026-12-27).

Any shine shows the blue sky inside a room, so neither the hob nor the mirror has one. Glass with no shine set, in
a pale colour, shows a soft highlight and no sky.

## 3. Light enough for a phone

| | Flat A, as laid out | The budget for a flat |
|---|---|---|
| Parts | **183** (living room and kitchen 88, hall and closet 35, bathroom 34, bedroom 26), with the window linings of section 10; Studio has the 162 measured below. **314** with the built kitchen (section 14) | 320 (300 until 2026-12-27; section 14) |
| Lights | **8**, none with a shadow | 12 |
| Models | **13** placed, **12** different | 45 |
| Triangles | **22,702** as drawn: the new models 15,800 (the wall cupboard twice), the toilet 2,456, the basin on its vanity 1,860, the kitchen tap 2,586 | 150,000 |

**It's drawn only near the owner's own flat.** It's drawn when they come within about 60 studs and cleared beyond about
90. Everywhere else it costs nothing. If a view inside reads heavier than the busiest view outside the apartments,
the inside is cut down. The town, the trees and their shadows are never touched.

**Measured in Studio, 2026-12-27** (a test play, flat A2 drawn with the samples and the five pictures in, highest
quality, shadows left out as in every Westbridge measurement):

| Standing in | Furnished: triangles / draw calls | The same view, empty | What the inside adds |
|---|---|---|---|
| The kitchen | 57,122 / 136 | 40,545 / 121 | 16,577 / 15 |
| The bathroom | 127,839 / 105 | 117,083 / 98 | 10,756 / 7 |
| The living room | 54,186 / 81 | 39,143 / 70 | 15,043 / 11 |
| The dining end | 108,586 / 148 | 96,378 / 141 | 12,208 / 7 |
| The bedroom | 52,491 / 238 | 38,553 / 228 | 13,938 / 10 |
| Looking out of the front windows | 2,022,833 / 614 | 2,021,049 / 612 | 1,784 / 2 |

- **The busiest street view outside the block** (in front, looking at it) reads 1,500,582 / 432. Behind it: 889,333 /
  361; beside it: 856,237 / 290.
- **Every room reads far lighter than the street.** The one heavier view is the town through the front windows, and
  the inside adds 1,784 triangles to it. Nothing is cut.
- **Frame time and memory aren't Studio figures.** Studio read 29 to 65 ms a frame in every view, with or without the
  inside, while several Studio sessions were running. The phone's own Performance Stats give the real numbers once
  owners can see their inside.

**A look only changes colours.** Keep it plain and the three looks draw the same 183 parts.

## 4. The models to make (approved: Julie, 2026-12-27, "Yes, make them")

Each is made once in Studio's generator, in a claimed Studio turn: exactly these 13, nothing else. Nothing is uploaded
from outside, and no portrait is used. Sizes are in studs: width × height × depth. If the generator refuses one or
gives a poor result, it's tried again with new wording. Nothing is swapped for a catalog model without asking. The
generator's wording for each is in section 8.

**Flat A's kitchen, laundry, bath and pendant (9):**

| # | Model | Size | What it looks like |
|---|---|---|---|
| 1 | Fridge-freezer unit | 3 × 7.9 × 3.15 | A stainless steel fridge-freezer, fridge above and freezer below, in a tall white unit with a cupboard over it |
| 2 | Sink unit | 3 × 3.3 × 3.15 | A white shaker base cupboard, two doors, with its own pale stone top and a stainless steel sink set into it |
| 3 | Oven unit | 3 × 3.15 × 3.15 | A white shaker base unit with a built-in steel and black glass oven and a drawer under it |
| 4 | Drawer unit | 3 × 3.15 × 3.15 | A white shaker base unit with three drawers and brushed nickel bar handles |
| 5 | Wall cupboard | 3 × 2.4 × 1.2 | A white shaker wall cupboard with two doors and nickel handles (used twice) |
| 6 | Cooker hood | 3 × 2.4 × 1.2 | A stainless steel canopy hood with a short chimney |
| 7 | Stacked washer and dryer | 2.4 × 6.2 × 2.6 | A white front-loading washer with a matching dryer on top |
| 8 | Bath | 6.6 × 2.0 × 3.0 | A white built-in bath with a plain white front panel |
| 9 | Pendant shade | 1.6 × 1.0 across and high | A matte white metal dome shade |

**The four approved pieces: one sample each, for Julie's pictures before any is used (4).** All four are in Modern
Comfort, the first look on Ms. Costa's desk. They're samples: they're not on sale to players. The other two looks of
each are made only after Julie has seen these.

| # | Piece | Size | Modern Comfort |
|---|---|---|---|
| 10 | Wardrobe, one door | 2.0 × 8.4 × 1.9 | Oak frame, cream panel door, brass knob |
| 11 | Chest of drawers, three wide drawers | 3.4 × 4.0 × 1.9 | Oak, cream drawer fronts, rounded edges |
| 12 | Dressing table and stool | 2.9 × 3.6 × 1.9 | Oak table, cream drawer, oak-framed round mirror at one end, cream bouclé stool tucked under |
| 13 | Table for four | 6.6 × 3.4 × 5.0 | Oak table, four chairs with cream seats, two on each long side, tucked in |

**13 models in all.** Nothing else in the flat needs making.

## 5. The Studio turn, once Executive Development puts Interior Design on the line

**Done, 2026-12-27:** steps 1 to 7. The models are in section 9, the measurements in section 3, and the 16 pictures in
`captures/interiors-2026-12-27/` (not committed).

1. Bring the new modules into Studio and check their sums. Rojo is off, so it's done by hand.
2. Residential moves its rooms and places into the game (`Config/HomePlans`), unless it's already there.
3. Make the 13 models with section 8's wording. Write down each one's triangles. Check the toilet, basin and tap in
   their places.
4. Draw flat A2 and its mirror, A3, on the testers' screen. Draw each in Keep it plain and in the three looks.
5. Measure the furnished condo on the phone before anything else is made: parts, triangles, draw calls, memory, and
   the frame rate standing in each room.
6. The pictures for Julie, to Executive Development, in this order:
   - the four samples (10 to 13), close up;
   - then the finished condo in Keep it plain: the kitchen, the bathroom and the living room. The bedroom and the hall
     with the laundry closet follow, and one living room picture in each look.
   - **In the Keep it plain set, the five wall places each get a picture, and the chest gets something on top.** So Julie
     sees those places in the finished condo (Residential, 2026-12-27). They use wall art and tabletop pieces already
     in the game's catalog: nothing new. The samples stand in their own spots for those pictures only.
7. Take every test object out by its exact name, and clear the line.

**Then, once Gameplay saves a home's look:** the flat is drawn from the owner's own save, for the owner and their
guests.

**Trying a look or a colour from the phone** (Department 12's design pages, branch phone/home-buying 77e11d9):
- **The call:** the pages call `paint(homeId, record)` for each look or colour being tried, and `paint(homeId, nil)`
  when the try ends: kept, put back, or the player walked out.
- **Who answers:** `InteriorController.tryInterior`, Interior Design's, beside the drawing (`HomeController` is the
  furniture's).
  - It draws the tried record on that player's screen only;
  - `nil` draws the saved one again;
  - nothing is saved until **Keep**.
- **When:** one line in the phone (`HomesApp.setWorld({ paint = InteriorController.tryInterior })`), once the rooms draw
  in Studio. Until then the phone shows looks and colours as small pictures.
- **Words:** no "gift" or "free" on a look, only "free to try" (Julie's change).

## 6. Residential's new picture and tabletop places: checked

All five work with the inside as laid out:
- the picture right of the TV;
- the two at the dining end, either side of the table;
- the one in the hall;
- the one over the bed;
- the place on top of the chest of drawers.

Each is clear of the kitchen, the blinds, the lights and the ways through. The chest's top is 4.0 high, where the place
is. Julie sees them filled in the Studio turn's pictures (step 6). Residential takes them off "proposed" after her yes;
no separate drawing is needed.

## 7. What's on disk

| File | What it is |
|---|---|
| `src/shared/Config/Interiors.luau` | The 12 paints and 9 floors, the floors each room may have, the four looks, the prices, and the standard package: kitchen, sets, lights, blinds, tile heights |
| `src/shared/Util/InteriorRecord.luau` | How a home's saved look and changes become each room's walls and floor; whether a change may be bought, and its price; what a new look costs |
| `src/shared/Util/InteriorLayout.luau` | Every part, model and light inside one home, worked out from Residential's plan and the owner's save |
| `src/client/Controllers/InteriorDraw.luau` | Draws that on the owner's screen, in its own folder |
| `tests/interiors.luau` | 3,789 checks, run with `lune run tests/interiors` |

**Checked on disk:** every check passes. Changing a look costs $450 in this flat from Keep it plain to Urban Living,
the plan's own figure. The hall and laundry closet can't be bought on their own: they go with the living room.

## 8. The generator's wording (ready for the Studio turn)

**For all 13:**
- **The tool:** Studio's mesh generator, one call each. Each model is one piece (segmentation "none"): nothing on it
  moves, and one piece draws fastest on a phone.
- **Size:** the box below, in studs, across × up × deep. The generator fits the model inside it. The flat's layout then
  fits it into its own place: back to the wall, foot on the floor.
- **Triangles:** each call has the cap below, inside the standard's limits: 10,000 for the big pieces, 4,000 for the
  rest. Each model's real count is written down when it's made.
- **After each one:**
  - turn it so its front looks along −Z, as the furniture's does;
  - name it as in the "Name" column;
  - keep it with the interior's models (`ServerStorage.InteriorProps`, kept on the server: no player downloads them
    until the inside is drawn on their screen).
- **A poor result** (a block-like look, a second object, a missing part, the wrong colour): try again with the
  wording sharpened. It's never swapped for a catalog model without asking.

| # | Name | Size | Cap | Wording |
|---|---|---|---|---|
| 1 | KitchenFridge | 3 × 7.9 × 3.15 | 4,000 | A single tall built-in kitchen unit, photorealistic. A stainless steel fridge-freezer with two doors, the fridge door above and the freezer door below, long brushed steel bar handles. It is set into a tall matte white shaker-style cabinet with one cupboard door above it and a recessed plinth at the bottom. Flat back for standing against a wall. No other objects. |
| 2 | KitchenSinkUnit | 3 × 3.3 × 3.15 | 3,000 | A single kitchen sink base cabinet, photorealistic. Matte white shaker-style cabinet with two doors, brushed nickel bar handles and a recessed plinth. On top, a pale grey-white quartz worktop with a rectangular stainless steel sink bowl set into it. No tap, no dishes. Flat back for a wall. No other objects. |
| 3 | KitchenOvenUnit | 3 × 3.15 × 3.15 | 3,000 | A single kitchen base cabinet with a built-in oven, photorealistic. Matte white shaker-style cabinet with a stainless steel and black glass electric oven in its front, one shallow drawer below the oven, brushed nickel handles and a recessed plinth. Flat bare top with no worktop and no hob. Flat back for a wall. No other objects. |
| 4 | KitchenDrawerUnit | 3 × 3.15 × 3.15 | 3,000 | A single kitchen base cabinet with three drawers, photorealistic. Matte white shaker-style drawer fronts of equal height, brushed nickel bar handles, a recessed plinth. Flat bare top with no worktop. Flat back for a wall. No other objects. |
| 5 | KitchenWallCabinet | 3 × 2.4 × 1.2 | 2,000 | A single wall-mounted kitchen cupboard, photorealistic. Matte white shaker-style, two closed doors with small brushed nickel bar handles. Flat back for hanging on a wall. No other objects. |
| 6 | KitchenHood | 3 × 2.4 × 1.2 | 2,500 | A single stainless steel cooker hood, photorealistic. A brushed steel canopy hood with a short rectangular chimney above it and a slim control strip along its front edge. Flat back for a wall. No other objects. |
| 7 | LaundryStack | 2.4 × 6.2 × 2.6 | 4,000 | A white front-loading washing machine with a matching white front-loading tumble dryer stacked on top of it, photorealistic. Round glass doors with chrome rims, a control panel with a dial along the top of each. Standing on the floor, flat back for a wall. No other objects. |
| 8 | BathTub | 6.6 × 2.0 × 3.0 | 8,000 | A single white built-in rectangular bathtub, photorealistic. Glossy white acrylic with a flat rim, a plain white front panel down to the floor, a chrome drain at the right end. No taps, no shower, no tiles. Flat back and ends for an alcove. No other objects. |
| 9 | PendantShade | 1.6 × 1.0 × 1.6 | 1,500 | A single modern pendant lamp shade, photorealistic. A matte white metal dome shade, open at the bottom with a warm white bulb inside, and a small brushed nickel fitting at the top centre. No cord and no ceiling canopy. |
| 10 | SampleWardrobe | 2.0 × 8.4 × 1.9 | 4,000 | A single one-door wardrobe, photorealistic. A solid light oak frame and top, one tall cream-painted panel door with a small round brass knob, short light oak legs. Closed. Flat back for a wall. No other objects. |
| 11 | SampleChest | 3.4 × 4.0 × 1.9 | 3,000 | A single chest of drawers, photorealistic. A light oak body with softly rounded edges, three wide cream-painted drawers with small round brass knobs, short light oak legs. Flat bare top. Flat back for a wall. No other objects. |
| 12 | SampleDressingTable | 2.9 × 3.6 × 1.9 | 4,000 | A dressing table with its stool, photorealistic. A light oak table on slim legs with one cream-painted drawer, and a round mirror in a light oak frame standing on the tabletop at its right end. A small round stool with a cream bouclé cushion is tucked under the table. Flat back for a wall. No other objects. |
| 13 | SampleTableForFour | 6.6 × 3.4 × 5.0 | 8,000 | A dining set for four, photorealistic. A rectangular light oak dining table with four light oak chairs with cream upholstered seats, two chairs on each long side, pushed in under the table. The table's long sides run across the box. No other objects. |

**Triangles if every cap is used:**
- the flat's 9 come to 31,000, or 33,000 drawn, as the wall cupboard is used twice;
- the 4 samples come to 19,000.

The flat's limit is 150,000, and the toilet, basin and tap are measured in the turn.

## 9. What the generator made (2026-12-27)

All 13 were made in Studio's generator, one at a time. Making several at once failed every time ("Rate limit
exceeded"). Each was turned to face −Z and named, then kept in `ServerStorage.InteriorProps`. Each carries its
triangles. The samples are marked "Modern Comfort, not for sale".

| # | Name | Kept at (studs) | Triangles | Tries | Unlike the wording |
|---|---|---|---|---|---|
| 1 | KitchenFridge | 3 × 7.9 × 3.1 | 1,442 | 1 | Side-by-side doors with a water dispenser, not fridge above and freezer below |
| 2 | KitchenSinkUnit | 3 × 3.3 × 3.1 | 1,306 | 1 | |
| 3 | KitchenOvenUnit | 3 × 3.15 × 3.1 | 1,268 | 4 | The first oven's door showed the room behind it; the second and third had a see-through window with racks inside. The fourth (the retake) has a closed black front |
| 4 | KitchenDrawerUnit | 3 × 3.15 × 3.1 | 2,164 | 4 | The first had brass handles and an oak top; the second a broken splashback; the third was cream-yellow. The fourth (the retake) is the same white as the other units |
| 5 | KitchenWallCabinet | 3 × 2.4 × 1.2 | 948 | 2 | The first had black handles |
| 6 | KitchenHood | 2.6 × 2.4 × 1.2 | 602 | 1 | |
| 7 | LaundryStack | 2.4 × 6.2 × 2.6 | 3,002 | 1 | |
| 8 | BathTub | 6.6 × 2.0 × 3.0 | 3,082 | 2 | The first was a freestanding oval. The kept one's sides taper slightly |
| 9 | PendantShade | 1.6 × 1.0 × 1.6 | 1,498 | 2 | The first was a grey bell. The kept one has a small cap on a stem at its top |
| 10 | SampleWardrobe | 2.0 × 8.4 × 1.9 | 1,174 | 2 | The first was squat, like a toy |
| 11 | SampleChest | 3.4 × 4.0 × 1.9 | 1,698 | 2 | The first had oversized knobs. The kept one's corners are less rounded |
| 12 | SampleDressingTable | 2.9 × 3.6 × 1.9 | 2,428 | 1 | The mirror stands in the middle, not at one end |
| 13 | SampleTableForFour | 6.6 × 2.94 × 3.79 | 3,830 | 3 | One chair on each side, not two along each long side. The first was square and chunky; the second had six chairs |

**Sizes:** the generator keeps a model's own proportions inside the box. Models 1 to 12 were then fitted to their
boxes; the fridge was checked at full height and looks natural. The table keeps its own size, because fitting it
would stretch the chairs. It stands in its 6.8 × 5.2 place with room to spare.

**In all:** 24,442 triangles for the 13 since the retake (23,982 before). As drawn, the flat's own models come to 15,800 and the four samples to 10,304
(the wardrobe twice, as in the pictures).

**Wording added on second and third tries, inside the same 13:**
- the oven: "an opaque dark black glass door and a silver bar handle, a slim steel control panel with two knobs";
- handles: "silver", never brass or black;
- the drawer unit and the wall cupboard: "a simple box", "catalogue photo";
- the bath: "rectangular, not oval";
- the pendant: "a dome, not a bell";
- the table: "exactly four chairs", "nothing at the two short ends". It still put one at each end.

**The places checked with the real models (Residential's):** every piece stands in its place:
- the kitchen run, the laundry closet, the bath alcove;
- the two wardrobes, the dressing table and the chest on the bedroom's front and side walls;
- the table at the dining end.

The five wall places and the top of the chest work at their heights. The pictures show them filled with Julie's framed
paintings: Lake at Sunrise, Wildflowers in a Jar, Olive Branch, Morning Coffee and Maple Street in Autumn. The chest
holds the Modern Comfort vase set.

**Before owners see their inside:**
- the drawing joins the owner's screen (`InteriorController`);
- the models reach that screen only when needed, as the furniture's do.

That comes with the home's saved look (Gameplay), and with the phone's try-a-look call (section 5).

## 10. Retaking the room pictures (Residential's review, 2026-12-27)

Residential checked 13 of the 16 pictures. The places, the kitchen, the bathroom and the four samples are right. Three
things need a new Studio turn, which Executive Development schedules. **Julie shouldn't judge the colours from the
first set.**

**1. Lit as a player sees it.** The first set was taken in Studio's edit view. There, the room's lamps don't light it:
- the warm white walls read grey on one wall, blue on another and cream on a third;
- the oak floor reads very orange;
- the thin white lines near the top are Studio's own overlay.

Residential's picture of the same plan in a test play (`captures/residential-12ac/42-flat-living-room.jpg`) shows even
warm white walls. The retake is taken in the player's view during a test play, with the condo's ceiling lights on.

**2. Finished with the furniture the shop already sells.** Each look gets its own collection's sofa, TV, bed and side
table. They're pictures only: nothing new is made or uploaded. Every piece fits its place on sheet 31:

| Place | Its size | Modern Comfort | Urban Living | Natural Retreat |
|---|---|---|---|---|
| Sofa | 10.6 × 5.2 | 10.42 × 5.02 | 10.39 × 4.87 | 10.50 × 3.88 |
| TV | 8.0 × 2.1 | 6.8 × 1.85 | 7.3 × 2.0 | 7.2 × 1.85 |
| Bed | 8.2 × 11.5 | 8.2 × 11.5 | 8.2 × 11.0 | 8.2 × 11.2 |
| Side table | 2.6 × 2.6 | 2.6 × 2.6 | 2.6 × 2.6 | 2.6 × 2.6 |

- **One plain set stays without furniture,** because that's what a buyer gets.
- **The picture over the bed goes up from 7.5 to 8.6 (Residential's yes, 2026-12-27).** At 7.5, every frame's bottom
  edge sat below the Modern Comfort headboard (6.5). At 8.6 the square frame runs from 6.6 to 10.6, under the 11.0
  ceiling, so all three shapes fit. The place stays "proposed".
  - **Interior Design makes the change at the start of the retake turn, not before,** so the file on disk matches
    Studio for the coming save.
  - It's one number in Bedroom1's `w.decor("Picture1", "Wall", 9.9, 36, 7.5, "front"`, made in three places:
    `src/shared/Config/HomePlans.luau`, Studio's `Shared.Config.HomePlans` and `ServerStorage.WestbridgeKit.HomePlans`.
  - Each then reads 18488 / 259776531, sha1 3a04aa312385, checked on a scratch copy.
  - **To check in the pictures:** whether a wide frame looks lost at 8.6 over a low headboard (Natural Retreat's is 5.2).
    If it does, Residential chooses between a lower place and wide frames only.

**3. No brick beside the window frames: fixed on disk.** The shell's brick is 0.5 thick and its frame stops 0.45 in
from the outside, so a thin strip of brick showed between the frame and the paint.
- The drawing now lines both sides and the top of each opening, in the skirting's colour. Each lining runs from just
  in front of the paint and tiles back to the frame. The shell's own sill covers the bottom.
- That's three parts an opening, 21 in the flat. Flat A is now 183 parts (the limit is 300).
- Only the owner sees it, with the blinds up, so the shells of the brick homes aren't touched.

**Executive Development's additions (2026-12-27, after seeing the 16 pictures):**
- **Smooth painted walls.** The walls read as bare concrete, blotchy and grey, because the paint was Roblox's plaster
  material. The retake's pictures show the walls in Roblox's smooth material, in the same 12 colours, drawn in the test
  play only. The colour list (`Interiors.PAINT_MATERIAL`) stays plaster until Julie says yes, because office A's
  paint board must show the same finish as the list (tests/run checks it); the list and World's board change together.
  **Julie said yes (2026-12-27):** the list is smooth on main (2e8c816, with World's boards); ceilings stay plaster.
- **A white drawer unit.** The drawer unit came out cream-yellow beside the white units. It's made again within the
  13, with this wording: "A single kitchen base cabinet with three drawers, photorealistic catalogue photo. Pure
  bright white matte shaker-style drawer fronts and body, the same cool white as a white kitchen, not cream, not
  ivory, not yellow. Three equal drawers, each with one long silver bar handle. Recessed plinth. Flat plain top with
  no worktop. Flat back for a wall. A simple box. No other objects." (3 × 3.15 × 3.15, cap 3,000.) It's checked
  beside the sink unit in the lit kitchen.
- **The oven door** is checked again in good light. If it still looks see-through, it's made again too.
- **The wardrobe and the chest** should read as cream, not grey-green. If they still look grey-green with the lights
  on, Executive Development is told.

**How the retake turn runs:**
1. Claim the Studio line. Bring Interiors, InteriorLayout and the three HomePlans copies (the picture over the bed at
   8.6) into Studio and check their sums.
2. In Edit: make the drawer unit again, and the oven if needed; swap them into `ServerStorage.InteriorProps`.
3. One test play. Everything for the pictures is drawn on the play's own server: the condo, the samples, the shop's
   furniture, the five pictures. The shell's blinds and light fittings are hidden there too. All of it vanishes when
   the play stops, so nothing in the saved place changes but the models and modules above.
4. The pictures from the player's view, with the condo's ceiling lights on. No Studio grid lines show in that view.
5. Stop the play, check nothing is left, commit, and put QA on the line.

**The pictures for Julie (about eight):**
1. to 4. the four samples (10 to 13), close up;
5. the kitchen;
6. the bathroom;
7. the bedroom;
8. to 10. the living room in each look, with its own collection's furniture.

The five wall places and the chest top are filled in those pictures. With the pictures, Julie hears where a model
differs from the approved list (section 9).

**The retake, done (Interior Design's Studio turn, 2026-12-27; nothing saved):**
- **In Studio (Edit):** Interiors (the mirror below), InteriorLayout (the linings) and the three HomePlans copies (the
  picture over the bed at 8.6) match main. The new drawer unit and oven are in `ServerStorage.InteriorProps`.
- **Walls:** compared in the lit kitchen. Plaster is the blotchy grey; the smooth material reads as clean paint in its
  true colour. The pictures show it smooth. It waits for Julie's yes, with office A's board (above).
- **Drawer unit:** the fourth try is the same cool white as the sink unit.
- **Oven:** the old door still looked open in good light (a pale inside with a rack). The third try had a window
  with racks; the fourth has a closed black front.
- **Wardrobe and chest:** with the lights on they read cream, beside natural oak; a little khaki in shadow, not
  grey-green.
- **Mirror:** the foil looked crumpled in the lit bathroom. It's now pale silver glass with no shine (section 2).
- **The picture over the bed at 8.6:** fine over Modern Comfort's headboard (6.5). Over Natural Retreat's low one (5.2)
  it sits a little high, but it doesn't look lost.
- **Linings:** white reveals at every window; no brick shows beside the frames.
- **Pictures** (`captures/interiors-2026-12-27-retake/`, not committed): 01 to 04 the samples, 05 the kitchen (05b
  close), 06 the bathroom, 07 the bedroom (Modern Comfort), 08 to 10 the living room in each look with its own
  sofa, TV set and print, 11 the Natural Retreat bedroom (the picture at 8.6), 12 and 13 the walls before and now.

## 11. The kitchen redone, and the table for four (Julie, 2026-12-27)

Julie's words on the retake pictures: "the table for four ismissing 2 chairs and the oven looks weird. it think it
should be bigger and centered under the stove", then "we could definitely do better on the kitchen it looks like water
color". Executive Development asked for the whole kitchen to be redone, two ways, compared in the same view and light.

**What went wrong:** the generator paints soft, smudged shading into large plain fronts, so clean white shows as
grey blotches. It also made the oven as an oven plus a narrow cupboard, which put the oven off the hob's line.

### Option A: built to size (drawn first, `Interiors.KITCHEN.style = "Built"`)

Every unit is made of plain parts in Roblox's own materials: one even white, sharp edges, nothing painted on.
- **Fronts:** shaker doors and drawers (a flat panel inside a raised frame), 0.03 gaps between them that show darker,
  like a real shadow line, and a dark plinth set back underneath.
- **Handles:** brushed steel bars: upright at the doors' inner corners, across the drawers' middles.
- **Fridge-freezer:** stainless steel, the freezer below, upright handles on the sink's side (in the mirrored flats
  too). It stands in a white housing with a cabinet over it, up to the wall cupboards' top.
- **Oven:** full width (3 studs), black glass door with a lighter window, a steel bar handle, and a steel control strip
  above with four knobs and a small black display. The hob, the hood's canopy and its chimney sit on the oven's centre
  line; the tests check it.
- **Hob:** black glass with four cooking rings a shade lighter (both options).
- **Hood:** a steel box canopy with its chimney up to the ceiling.
- **Worktop:** one pale stone top over all four base units, the sink's included. A steel bowl is set into it, with its
  drain and a flat rim. The stone's pieces meet only under that rim.
- **Tap:** the one model left, its own texture replaced by plain steel.
- **Cost:** 115 parts, the flat 286 of its 300.

Two switches, both off, for Julie to judge from a close picture:
- **Bevelled frames:** a 45-degree edge inside each frame. 40 more parts.
- **Bars on posts:** instead of flat bars. 26 more parts.

With both the flat is 352 parts, so they'd need the flat's limit raised to about 360.

### Option B: the best generated version (`style = "Models"`, the same layout as before)

Six models made again, each asked for flat, even colour with no shading painted in. Names stay; the current ones are
replaced only in the turn's copy until Julie picks. Wording (cap 3,000 triangles each):

| Model | Box (w × h × d) | Wording |
|---|---|---|
| KitchenFridge | 3 × 7.9 × 3.15 | "A tall stainless steel fridge-freezer in a white kitchen housing, photorealistic catalogue photo. The fridge door on top and the freezer door below, both flat brushed stainless steel, with long upright steel bar handles on the left. Above the fridge, one white shaker cabinet door. White side panels the full height. Every surface one flat even colour, clean white and clean brushed steel, evenly lit, no shadows, no smudges, no dirt, no gradients. Flat back for a wall. A simple tall box. No other objects." |
| KitchenSinkUnit | 3 × 3.3 × 3.2 | "A white kitchen sink base cabinet with its own pale marble worktop, photorealistic catalogue photo. Two white shaker cabinet doors with sharp square edges and short upright brushed steel bar handles. A rectangular stainless steel sink set into the marble top, with a plain flat rim. Every surface one flat even colour, clean white, clean pale marble, clean brushed steel, evenly lit, no shadows, no smudges, no gradients. Flat back for a wall. A simple box. No tap. No other objects." |
| KitchenOvenUnit | 3 × 3.15 × 3.1 | "One full-width built-in oven unit, photorealistic catalogue photo. The oven fills the whole width of the white kitchen base cabinet, with no cupboard or drawer beside it. A black glass oven door with one long brushed steel bar handle across its top, a brushed stainless steel control strip above it with four round steel knobs. A dark recessed plinth. Flat plain top with no worktop, flat back for a wall. Every surface one flat even colour, evenly lit, no shadows, no smudges, no gradients. A simple box. No other objects." |
| KitchenDrawerUnit | 3 × 3.15 × 3.15 | "A white kitchen base cabinet with three equal drawers, photorealistic catalogue photo. Crisp white shaker drawer fronts with sharp square frame edges, each drawer with one long brushed steel bar handle across its middle. A dark recessed plinth. Flat plain top with no worktop, flat back for a wall. Every surface one flat even colour, clean pure white and clean brushed steel, evenly lit, no shadows, no smudges, no grey patches, no gradients. A simple box. No other objects." |
| KitchenWallCabinet | 3 × 2.4 × 1.2 | "A white kitchen wall cabinet with two doors, photorealistic catalogue photo. Two crisp white shaker doors with sharp square frame edges, each with a short upright brushed steel bar handle near its bottom inner corner. Flat back for a wall. Every surface one flat even colour, clean pure white and clean brushed steel, evenly lit, no shadows, no smudges, no grey patches, no gradients. A simple box. No other objects." |
| KitchenHood | 3 × 2.4 × 1.2 | "A stainless steel box cooker hood, photorealistic catalogue photo: a flat rectangular canopy with a straight rectangular chimney rising from its middle. Clean brushed stainless steel in one flat even colour, evenly lit, no shadows, no reflections, no smudges, no blue tint, no gradients. Flat back for a wall. No other objects." |

B keeps the sink unit's own top, because a generated cabinet is solid: a bowl set into one long worktop would look
0.15 deep. So B can't have one unbroken top. A generated fridge also keeps its handles on one side, so in the mirrored
flats they'd face the wall.

### Kitchen models in the Creator Store (links and pictures for Julie only; nothing inserted)

Pictures: `captures/interiors-2026-12-27-kitchen-store/`.
1. [Realistic Kitchen Pack - Fridge, Stove, Cabinets](https://create.roblox.com/store/asset/113590851474088) (AD
   Supply, $5.99). Eight models: a French-door fridge, a freestanding range, sink and drawer cabinets, wall cabinets, a
   dishwasher, a microwave and an island. 16,162 triangles, 53 mesh parts, no scripts, no ratings yet. Dark
   countertops and a freestanding range, not a built-in oven.
2. [Kitchen Cabinet Build Kit](https://create.roblox.com/store/asset/16492582688) (free, 98% of 40+ votes). Light oak
   shaker cabinets, not white. 20,730 triangles, with 28 scripts and 28 sounds that would have to come out and be
   checked first.

Neither beats A for a clean white kitchen; both are only for Julie to look at.

### The table for four

**The fourth chair doesn't exist.** In picture 01 the left end, both long sides and the right end are all in view,
and only three chairs are there. Generating one model with four chairs failed three times.

**Remade as two models:** one table and one chair, the chair placed four times, two along each long side, and put
together in Studio as one model (`SampleTableForFour`, the same name), so it's bought and moved as one piece. The
chair's mesh downloads once and is drawn four times. The sizes and places are in `Interiors.TABLE_FOR_FOUR`, and the
tests check them:
- table 4.6 long × 2.75 high × 2.9 deep;
- chairs 1.65 wide × 3.05 high × 1.8 deep, at 1.1 either side of the middle and 1.65 in front of and behind it,
  each facing the table with its seat tucked under the top;
- the set takes 4.6 × 5.1 of its 6.8 × 5.2 place, leaving 1.1 at each end.

Wording (cap 1,500 triangles each; the same honey oak and beige as the first sample):
- **Table** (4.6 × 2.75 × 2.9): "A modern dining table for four, photorealistic catalogue photo. A rectangular solid
  honey oak top with softly rounded corners, one even warm oak colour, four slim tapered dark walnut legs at the
  very corners. Plain flat top with no objects. Evenly lit, no shadows painted on, no dirt. A table only, with no
  chairs. No other objects."
- **Chair** (1.65 × 3.05 × 1.8): "A modern dining chair, photorealistic catalogue photo. A slim dark walnut wooden
  frame with four straight legs, a padded seat and a padded back in plain beige fabric, one even colour each. Seen
  from the front, facing forward. Evenly lit, no shadows painted on. One chair only, no table. No other objects."

### The wardrobe, the chest and the dressing table

They show the same smudging (pictures 02 to 04). The wardrobe doors are khaki with dark shading painted round
their edges and light streaks on the frames. The chest is khaki with a jagged drawer line. The dressing table's top
has light streaks painted on, though its cream drawer is fine. Only a remake fixes painted shading.

**What I'd do:** whichever way Julie picks for the kitchen. If A, build all three from parts the same way: shaker
fronts in an even cream, and Roblox's own wood material on the frames, legs and tops. The legs would be cylinders,
and the dressing table's round mirror a framed disc. That's about 25 to 35 parts each. If B, make them again with
the same "one flat even colour" wording. Their Urban Living and Natural Retreat versions wait until that's settled.

### Interior Design's next Studio turn (item 9, after Julie publishes version 145)

The full steps and their scripts are in Executive Development's notes folder, `interior-design-item9-2026-12-27/`
(`STEPS.md`). In short:
1. Claim the line. Bring in the four Interior Design scripts and Residential's walk-through scripts, each checked by
   its sum.
   - The walk-through's two init scripts get only Residential's one line each. Main also holds home buying's line,
     which waits for its own turn.
2. In Edit:
   - check that every saved model faces the right way, and what kind of ids its meshes and pictures carry;
   - generate B's six into `ServerStorage.InteriorDesignCandidates`, so the saved models change only once Julie
     picks;
   - generate the table and the chair, and put the set together as `SampleTableForFour`.
3. A first play on desktop, drawn on the play's own server as in the retake. Same view, same light:
   - A straight on, and close enough to judge the edges, with and without the two switches;
   - B straight on and close;
   - the table from above, all four chairs in view;
   - the Natural Retreat bedroom, with Studio asked whether the bed's picture loads;
   - the blinds' smooth bottom bar.
4. A second play on a simulated phone: Julie's walk-through as testers get it. Each look switch is timed, the
   finished kitchen is pictured straight on, and the condo is checked after the tester leaves.
5. Clean up by exact names, commit, put World on the line, and send the pictures to Executive Development.

**The blind's bottom bar** is smooth now (`WINDOW_TREATMENTS.RollerBlind.fabric`, same cream). Roblox's fabric on a
strip that thin read dark and speckled in the retake.

## 12. Julie's walk-through of condo A2 (on disk, 2026-12-27)

Julie walks through the furnished condo on their phone, on Grind Line Test, in the version after Interior Design's
next turn. It's temporary and comes out before launch.
- **Who sees it:** the owner and listed testers only. They open A2's door as today, and a small switch offers Keep it
  plain and the three looks. The visit opens on Modern Comfort.
- **Everyone else:** they keep seeing a shut door and an empty shell. The models reach only that tester's screen.
- **Nothing is saved or bought.**

**Who changes which file:**

| Who | File | What |
|---|---|---|
| Residential | `src/client/Controllers/HomeTestInside.luau` (new; branch `residential/home-visit`) | The switch. Locked while a look loads; calls `showTest` one look at a time, and `endTest` once the tester is 60 studs from where they were last inside |
| Residential | `src/server/Services/HomeTestService.luau` | Gives one store per tester (`PlayerGui.HomeTestProps`, with a `Count`). It holds InteriorProps' models and every look's shop pieces from the list below. Grind Line Test only, owner or listed tester, checked on the server. Handed over within 90 studs of A2, taken away past 180 |
| Interior Design | `src/client/Controllers/InteriorController.luau` | `showTest(homeId, record, pieces, getProp)` loads the look's meshes and pictures (up to 15 seconds), then swaps the drawing in one frame. The shell's blinds and fittings stay hidden and the drawing's lights on until `endTest(homeId)`, balcony and hall included |
| Interior Design | `src/client/Controllers/InteriorDraw.luau` | Draws the pieces as they were made: never scaled, turned to face their place |
| Interior Design | `src/shared/Util/InteriorLayout.luau` | `furnish(plan, pieces, mirrored)`: each piece in its HomePlans place. Floor pieces stand in the middle of their place, pictures with their backs on the paint at the place's height, the vase set on the chest's top. Any number of places |
| Interior Design | `src/shared/Config/Interiors.luau` | `TEST_FURNISHING`, what stands where in each look: its own sofa, TV, bed, side table and living-room print. Every look also gets the four samples (Modern Comfort's, until their other looks are made), the table for four, the four other pictures and the vase set |

Gameplay checked the route: the models stay in ServerStorage and the server hands them over.

**Checked in Studio (item 9, section 13):** every generated model carries ordinary ids; both parts played together;
the look switch timed on a simulated phone.

## 13. Item 9 in Studio: what came out (2026-12-27 night)

In Studio's Edit, **not saved** (Executive Development saves). Pictures: `captures/interiors-2026-12-27-item9/`, 23
of them, not committed. The full record, with every script's length and sum, is item 9's entry in the coordinated
save note.

**In Studio now:** the four Interior Design scripts and Residential's two walk-through scripts, each equal to main
0604d08. The two init scripts are version 145's with only Residential's line added, not home buying's.

**Kept in the place:**
- `ServerStorage.InteriorDesignCandidates`: B's six kitchen models, the generated table and chair, and the old table
  set (`Replaced`). Nothing the game draws comes from here except option B in a test.
- `ServerStorage.InteriorProps.SampleTableForFour` is the new set: the generated table with one generated chair
  placed four times, 4.60 × 3.05 × 5.10, 5,892 triangles. It fits its 6.8 × 5.2 place.

**The kitchens (pictures 01 to 10, the same spots for A and B):**
- **A, built from parts (in the visit):** one even white, sharp edges, a full-width black glass oven with the hob and
  hood on its line, one marble top with the sink set in, no joints showing. Still wrong: on a computer the steel
  (handles, fridge, hood, sink) reads blue-grey, because Roblox's metal picks up the sky. On the simulated phone the
  same steel reads dark charcoal (picture 22). A couple of dark veins on the marble's front edge look like marks.
- **A's two switches** (pictures 05 to 07, at the oven): the bars on posts look much more like real handles; the
  bevels are subtle. Without furniture: 286 parts plain, 326 with bevels, 312 with posts, 352 with both. The flat's
  limit is 300, so posts need the limit raised to about 315. Both stay off until Julie decides.
- **B, generated (three tries each, the best kept):** warmer steel, but every model fell short. The fridge is
  stretched and blurred with a dark band and no white housing; the drawer handles came pale brass all three times;
  the oven is a freestanding cooker with a grille window; the sink unit has its own white top, a step up from the
  marble; the cabinet doors are streaky.
- **Recommended: A, with the bars on posts if Julie likes them.** B can't simply be offered on the testers' switch:
  its models sit in InteriorDesignCandidates, which the walk-through doesn't send, and the switch is Residential's.

**The rest:**
- **Table (picture 11):** all four chairs show, beige seats on walnut frames. The table's legs came oak, not walnut.
- **Natural Retreat bed (picture 12):** its picture loads and it draws properly. Finding (a) is closed.
- **Blinds' bottom bar (pictures 13, 14):** smooth cream now, no speckle. Finding (b) is closed.
- **Smooth walls:** in the living room and bedroom pictures (12, 15).

**The checks:**
- **Check 2 (outside Grind Line Test):** both gates answer as they should, on the server and on the screen.
- **Check 3 (the studio as before):** the studio's own furniture shows as in version 145. A $40 print, bought with
  in-game cash, went up on the first free wall, moved once to over the bed, and stayed there (pictures 16 to 18). No
  errors from HomeController, InteriorController or HomeTestInside.
- **The visit on a simulated iPhone 17 Pro (pictures 19 to 23):** it opened on Modern Comfort by itself. Each choice,
  tapped for real, drew its look: about 2.8 to 2.9 seconds the first time a look's pictures load, then 0.16 to 0.5
  seconds. 306 parts furnished, 286 plain, lights on, no blind cloths; 30 models sent, none missing. Upright with the
  phone open the switch stays under the phone, clear of its Rotate and Close buttons. On the balcony the look stays.
  78 studs away the visit ends and the blinds come back.
- **Check 1 (a non-tester, simulated):** the door's gate said off and never on. No door prompt, no switch, nothing
  drawn, no models sent. Standing inside, the blinds rise and the lights come on as in version 145.
- **Noticed:** a ringing call brings the phone up over the left end of the switch's "Look" button until it's answered
  or declined (picture 19). Calls come often in Studio. That's for Residential to weigh.
- **Not checkable in Studio:** a real phone, and a real second account that isn't a tester.

## 14. Kitchen A's fixes (Executive Development, 2026-12-27 night)

Executive Development looked at section 13's pictures and agreed: A, with the bars on posts. Julie then chose A
(below). Before the visit's pictures, A was to lose its blue steel, navy oven and marks on the marble.

**Julie's decision (2026-12-27 night, through Executive Development): "kitchen a". Kitchen A is approved, and
kitchen B is out.**
- **She approved it from pictures 30 to 32:** the warm Metal steel (try 4), the handles on posts, the plain edge on
  the worktop and the white rail over the fridge.
- **The steel's finish changed after that.** On the simulated phone the warm Metal read brass (picture 33), so the
  steel is now try 6, a smooth grey (pictures 43, 44). Executive Development is showing Julie 43, 33 and 44 and
  telling her it changed. **Her word on the new finish is open until her visit.** Until then the place and main
  hold try 6.
- **Not approved yet:** the table, the bed and the condo as a whole. Those come after Julie's visit.
- **Kitchen B's models are gone** from `ServerStorage.InteriorDesignCandidates`: KitchenB, and the generated Table
  and Chair, which SampleTableForFour already copies. They were removed by exact path in Studio's Edit at 22:07,
  2026-12-27, after QA's turn and before the save, and nothing pointed at them. **Kept:**
  `InteriorDesignCandidates.Replaced` (the old SampleTableForFour) until Julie approves the table. It stays in
  ServerStorage, where no player can reach it.
- **No longer drawn by kitchen A, kept, not deleted:** the six first kitchen models in `ServerStorage.InteriorProps`
  (KitchenFridge, KitchenSinkUnit, KitchenOvenUnit, KitchenDrawerUnit, KitchenWallCabinet, KitchenHood). Only the
  "Models" style draws them. The visit doesn't send them: HomeTestService sends only the models the drawing names.
  With kitchen A the plan names 6 (BathTub, LaundryStack, PendantShade, SawyerToilet, SawyerVanity, TradeFaucet), and
  the looks' pieces make up the rest of the 30.
Everything here is in Studio's Edit, NOT SAVED, and on main (newest bef2071, pushed). The pictures are 24 to 45 in
`captures/interiors-2026-12-27-item9/`, not committed.

**What changed:**
- **The handles stand on posts** (two posts and a round bar each), and the frames stay plain. **The flats' part limit
  is 320, raised from 300** for this, in the standard (SWAPPABLE_INTERIOR_STANDARD.md section 4) and the tests. Flat A
  is now **314 parts** (334 with Modern Comfort's furniture). Bevels as well would make it 354, still over.
- **The oven's door, its display and the hob are a plain black with no shine.** Any shine showed the blue sky.
- **The marble's front edge is a plain strip** in the marble's own grey, one along the run. Roblox's marble showed
  dark blotches on that narrow face.
- **A white rail closes the gap above the fridge.** The tan strip under the top cabinet was the wall showing through
  a gap of 0.12 between the fridge's top and the cabinet.
- **The very dark greys lean a touch warm.** The oven's window and the plinth picked up the shade's cool light and
  read navy; at 46, 43, 40 and 74, 69, 64 they read a neutral dark grey.

**The steel: six tries, from 01's and 03's spots (the whole kitchen, and the sink with the fridge):**

| Try | What | On a computer | On the simulated iPhone 17 Pro | Pictures |
|---|---|---|---|---|
| 1 | Smooth grey 206, 203, 197, a little shine | Neutral grey, but flat; the sink beige | Warm grey | 24, 25; 34, 35 |
| 2 | Roblox's Metal, warm tint 226, 216, 200 | Real brushed steel, no blue, but dark | — | 26, 27 |
| 3 | The same, brighter, 255, 244, 226 | Brushed steel, a hint of cool grey | — | 28, 29 |
| 4 | Metal, brighter and warmer, 255, 238, 210 | The best brushed steel, neutral | **Brass and tan** | 30, 31; 33 |
| 5 | Smooth grey 196, 198, 200, more shine | **A faint blue** from the sky | Neutral grey, soft reflections | 38, 39; 36, 37 |
| 6 | **Smooth grey 202, 201, 199, a touch of shine (0.05): chosen** | Neutral light steel | Grey steel, a little warm, like the white cabinets there | 40, 41, 43; 44, 45 |

- **Why not Metal:** phones draw Roblox's Metal with weak reflections, so its tint shows. Item 9's cool grey read
  slate blue on a computer and charcoal on the phone; try 4 read brushed steel on a computer and brass on the phone.
  A smooth grey looks the same on both.
- **Fridge, hood, handles, oven controls, sink and tap** are all the one steel.

**Pictures for Julie's word on the new finish:** 43 (the kitchen, computer), 33 (the approved warm Metal on the
phone, reading brass), 44 (the new finish in the visit on the simulated phone). Also 42 (the oven close), 41 (the
sink and fridge) and 45.

**The plays:**
- A desktop play for tries 1 to 4, drawn on the play's server. Then a phone play, where the visit drew try 4 and
  tries 1 and 5 were recoloured in place on that drawing. Then a desktop play for try 5, with try 6 and the darks
  recoloured in place. Last, a phone play with the chosen values in the place itself (pictures 44, 45).
- **The visit on the phone, with the final values:** it opened on Modern Comfort by itself in 0.47 seconds. 334
  parts, 8 lights on, none of the 7 blind cloths showing, Residential's 30 models sent. About 110 studs away the visit
  ended and all 7 blinds came back. No errors from the interior scripts.

**Still not right, or not checked:**
- On the phone everything is warmer than on a computer (the white cabinets read beige there too), so the steel reads
  a warm grey. Nothing in the kitchen can change that; Lighting isn't touched.
- The sink's bowl reads a little beige on a computer, under the warm lights and in the wall cabinet's shade.
- A2's front door stood open in two pictures (38 and 44) and shut in the others, in the same plays, with no one
  near it. It's the shell's door, not the interior's; noted for Residential.
- A real phone.
- **From QA's check of the visit (item 12, all passed; docs/gameplay/CONDO_VISIT_QA.md, main 02f5b7f):**
  - The first Natural Retreat drawing on the simulated iPhone 17 Pro printed a warning three times. It was about
    the Natural Retreat bed's picture (rbxassetid://105541074659193): "No asset content representation found". The
    picture still loaded and the bed drew with it. It didn't print on the iPhone 7. It's to watch on a real phone,
    with nothing to fix yet.
  - A2's balcony door is fixed glass that blocks the way and has no prompt, so nobody can step onto the balcony.
    It's the shell, not the interior; for Residential.

## 15. Kitchen A's three metal finishes (Julie, 2026-12-27 evening; put in during turn 3, saved as version 156, 2026-12-28)

**Version numbers:** the turns were planned as version 155's, but publishing 154 used the number 155, so that save is
version 156 (Executive Development, 2026-12-28). Below, "version 155's turn 3" is the turn saved as version 156,
and "version 156" means the next save after it.

**Julie, on pictures 33, 44 and 43:** "i like the gold and chrome kitchen look", then "and silver". So kitchen A gets
three metal finishes a player can choose from. Gold is all gold, the fridge too ("no i likethe gold fridge",
Executive Development's roadmap). So there's no version with gold handles on silver appliances.

**How it's made (main b91cce6, pushed):**
- The kitchen's data has one field, `Interiors.KITCHEN.finish`, set to `Silver`, `Chrome` or `Gold`. It's one
  kitchen, not three.
- The finish covers all the kitchen's metal: the handles, the tap, the fridge, the hood, the oven's panel and knobs,
  and the sink.
- Each finish draws the same 314 parts, and none adds a model. The flat stays under its 320.
- A name the game doesn't know draws silver.
- tests/interiors checks every finish, mirrored too: the same 314 parts, and the finish on each handle, the tap and
  every metal piece. Interiors passes 10,768 checks; the whole suite passes 692.

**Julie's swap (2026-12-28, on the pictures below):** "the silver kitchen looks chrome and the chrome kitchen looks
silver can you swap the colors so they are correct". On main since then:
- Silver is the pale one, 238, 236, 231, shine 0.2.
- Chrome is the mid grey, 202, 201, 199, shine 0.05.
- Gold is unchanged, and so are the names.
- The condo still comes with Silver, so its kitchen becomes the pale one.
- With section 16's metal finishes, the next save takes three modules: `Shared.Config.Interiors` 26455 / 769023069
  (sha1 65a56a3158cd), `Shared.Util.InteriorLayout` 47614 / 725389232 (9922fd48a548) and `Shared.Util.InteriorRecord`
  11871 / 1939307600 (40a4afc04ef3). The swap alone was Interiors 24261 / 889937538.
- It goes into Studio with the next save. Version 156, as saved, keeps the turn-3 values below.
- Nothing else shares the value. The bath's mixer, riser and shower head and the ceiling fittings use
  `Interiors.METAL`, and the vanity's tap and the laundry are models with their own pictures.
- The pictures with the names swapped are numbers 13, 14 and 15.

**The three, as first tried** (before Julie's swap; silver and chrome have since traded values):

| Finish | Colour (red, green, blue) | Shine | Aim |
|---|---|---|---|
| **Silver** (what the condo comes with) | 202, 201, 199 | 0.05 | Today's smooth neutral grey, pictures 43 and 44. Unchanged. |
| Chrome (to try) | 238, 236, 231 | 0.2 | Brighter and shinier, clearly different from silver, not blue on a computer. |
| Gold (to try) | 196, 156, 86 | 0.05 | A warm brushed brass like picture 33, reading gold on a computer and a phone. |

None of them uses Roblox's Metal. Phones draw Metal with weak reflections, so its tint shows: the warm Metal in
picture 33 read brass on the phone and grey on a computer (section 14). The finishes are smooth colours, which look
the same on both. Chrome's extra shine is the risk, because shine shows the sky's blue (section 14, try 5). If it
reads blue, the next tries are less shine or a warmer white.

**The pictures (version 155's turn 3, 2026-12-28, 08:45 to 08:49; Edit, not saved):**
- **In Studio:** main's `Interiors` (24109 / 1398360209) and `InteriorLayout` (45733 / 1777955993), each written
  by a checked patch over version 154's text and read back.
- **Players see nothing new.** The place's finish is Silver, the same metal as version 154. Chrome and gold were
  drawn only during the plays, for the pictures.
- **The pictures:** `captures/kitchen-finishes-2026-12-28/`. Numbers 10, 11 and 12 are side by side: the kitchen
  on a computer (picture 43's spot), the sink and fridge close up, and the simulated iPhone 17 Pro sideways. 01 to
  09 are the single pictures.
- **What they show,** the same on the computer and the phone:
  - **Silver** is exactly picture 43 and 44.
  - **Gold** reads as a warm brushed gold on both, the fridge too.
  - **Chrome** reads only a little brighter than silver: a pale, slightly blue-white, close to the cabinets' white.
    It doesn't read as polished chrome, because Roblox can't draw a mirror on these parts. If Julie wants chrome to
    stand apart more, the next try is a darker grey with more shine.

**The turn's steps, as planned** (all done in version 155's turn 3, except step 5: Residential's door was already
in Studio, item 21, so it was left out):
1. Put main's `Shared.Config.Interiors` and `Shared.Util.InteriorLayout` into Studio. With `finish = "Silver"` they
   draw exactly what Studio draws now.
2. Take each finish from picture 43's spot on a computer, and from picture 44's spot on the simulated iPhone 17 Pro
   sideways in the testers' visit.
3. Put the pictures side by side for Julie: silver, chrome and gold, computer and phone.
4. Upload nothing.
5. In the same turn, Residential's balcony door for A2 (main 3a2b89e; Executive Development: with this turn).
   - Bring in the new `Shared.Util.BalconyDoor` first: 5074 / 312861500, sha1 5789f2e14ffa.
   - Then all of `Client.Controllers.HomeTestEntry`: 18518 / 584414679, sha1 123f02201b54. Before replacing it,
     check that Studio's copy is main's earlier version (6cee86d: 13746 / 2018300801).
   - The door only makes its own frame, glass and handles clear and adds parts named `TestEntry…`. The interior
     only changes the blinds and lights, so the two never touch the same part.
   - Residential's checks in the play, all on the simulated iPhone 17 Pro:
     - open it by tap, walk out and back with the tallest and widest bodies, then close it;
     - the open leaves from inside and from the balcony, clear of the furniture places, the raised blind and the
       linings;
     - jump and walk into the rail on all three sides and at both corners: nobody gets over;
     - the camera on the balcony isn't pushed in;
     - close it from the balcony: "Open" still shows there;
     - a non-tester sees no prompt, the door shut, and nothing named TestEntry.

**For the owners' homes, later (Residential's question, 2026-12-27; Interior Design's call):** the balcony and the
terraces count as inside the home. Today `InteriorController`'s homeAt lets go of a home 1 stud outside its floor,
so an owner stepping onto the balcony would see the blinds come down and the lights go off. It will also count the
plan's "Outdoor" rooms (HomePlans' rects, such as the Balcony's 8.32 to 29.68 by 5.68 deep), at the same heights. It
comes with the home-buying work, which isn't in Studio. The testers' visit isn't affected: it ends about 110 studs
away.

**Decided since (Julie, 2026-12-28):** "yes the finishes should cost money and yes they should be able to add it to
the bathroom for an upgrade". The plan is section 16. On main since then, the kitchen's finish comes from the home's
record, not from `Interiors.KITCHEN.finish`, which is gone. With no record the kitchen is silver, as before.

## 16. The metal finishes, bought: the kitchen's and the bathroom's (plan, 2026-12-28)

**Julie:** "yes the finishes should cost money and yes they should be able to add it to the bathroom for an upgrade".
So the bathroom doesn't follow the kitchen by itself. It's an upgrade of its own, bought separately. Silver is
included in both rooms. This is part of home buying: switched off, and nobody can buy anything yet.

**What counts as each room's metal**

| Room | In the room's finish | Stays as it is |
|---|---|---|
| **Kitchen** | The handles (bars and posts), the tap, the fridge and freezer, the hood, the oven's panel and knobs, and the sink's bowl and rim. Since Julie's yes (below), also every door handle inside the flat but the bathroom's, and the front door's inside knob | The hob's black glass and the oven's door |
| **Bathroom** | The bath's mixer, the shower's riser and the shower head. Since Julie's yes (below), also the towel rail, the mirror's edge and the bathroom door's handle | The basin's tap and the bath's plug, which are part of their models (below). The mirror and the bath screen are glass |
| **Every room** | Nothing | The ceiling lights' rims and the pendants' canopies stay brushed nickel. They're checked on the phone in version 156's turn and left alone if they read fine |

- **There's no towel rail and no mirror frame in the flat today.**
- **The basin's tap is part of the vanity model,** Sawyer Lumber's display piece. In version 156's turn I'll look
  at whether the tap is its own part of that model:
  - if it is, it takes the bathroom's finish, as the kitchen's tap does;
  - if it's one piece with the basin, it stays as it was made, and the pictures say so.
- **Two proposals, prepared but switched off for players** (Executive Development, 2026-12-28). They would give the
  bathroom's upgrade more to show, and they only go on if Julie approves them from version 156's pictures:
  - **A towel rail** on the wall over the bath's ledge, at the end away from the taps. It's a bar 2.2 long, 1.6 over
    the bath's top, on two posts 0.3 from the tiles. It's over the ledge, so it's out of every walk.
  - **A thin edge round the mirror,** a plate behind the glass that shows 0.1 round it.
  - **Both are in the bathroom's finish.** `Interiors.BATH_EXTRAS`'s `rail` and `mirrorEdge` switch each one on alone.
  - **Parts:** the rail adds 3, the edge 1. With both, the flat is at 318 of its 320.

**How each finish looks.** These are the same three in both rooms:
- Silver is the pale one, 238, 236, 231, with shine 0.2.
- Chrome is the mid grey, 202, 201, 199, with shine 0.05.
- Gold is 196, 156, 86, with shine 0.05.
- None of them is Roblox's Metal, so the bath's three parts change from the brushed nickel to silver for everyone.
  That's Executive Development's call, because phones draw Roblox's Metal as brass or charcoal.
- **One thing to watch:** the pale silver is close to the bathroom's white tiles (230, 228, 222). On the tiled wall
  the mixer and riser may hardly show. Version 156's pictures will show whether they do. If they don't show:
  - the approved silver stays as it is, and the pictures show it that way;
  - there's one more picture with a suggestion, the tiles behind the bath a shade darker. The silver doesn't change.

**What it costs**, game cash only. Julie approved these amounts (2026-12-28, "Yes, use them"). They're all in
`Interiors.METAL_PRICES`, so a change is one number.

| | Silver | Chrome | Gold |
|---|---|---|---|
| Kitchen | Included | $100 | $250 |
| Bathroom | Included | $50 | $100 |

**How a finish belongs to a home**, the way its paint and floors do:
- It's kept in the home's interior record, next to the look and the paint:
  - `Changes["Living.Metal"] = "Gold"` is what the kitchen shows (the kitchen is in the open room, `Living`);
  - `Changes["Bathroom.Metal"]` is what the bathroom shows;
  - no entry means silver.
- Every finish bought stays the home's, in a new part of the record: `Bought = { ["Living.Metal.Gold"] = true }`.
  - Going back to one is free.
  - Silver is always free.
  - Choosing what already shows is refused, so nobody pays for nothing.
- **The kitchen's and the bathroom's are separate.** Gold bought for the kitchen isn't the bathroom's. A home with
  two bathrooms buys each one's apart (the townhomes and houses, later).
- **A look never changes the metal.** Buying a look puts the walls and floors back to it and keeps the metal and
  everything bought. A paint or a floor keeps them too.
- **A traded-in home's record goes with it, `Bought` too** (Gameplay's change 6). Bought again, it's silver.
- Whether finishes count in what a trade-in gives back is part of Julie's open trade-in question, with paint and
  floors.
- A finish the game doesn't know, or an entry in a room with no metal finish, draws silver and is never sold.
- Nothing goes on the Player's attributes.

**The rules, on main** (`Shared.Util.InteriorRecord`, tested in tests/interiors.luau):

| Rule | What it does |
|---|---|
| `metalFor(room, record)` | What a room's metal shows |
| `checkMetal(plan, record, room, finish)` | Whether a finish may be chosen and its price: 0 when the home has it already |
| `withMetal(record, room, finish)` | The record after choosing it: it shows, and it's the home's |
| `withLook(record, look)` | The record after buying a look: the walls and floors go back to it, and the metal stays |
| `boughtOf(record)` | A clean copy of what was bought. A bad save never counts |

**For Gameplay (the server and the save):**
- A new buying step, "Metal finish". The server checks four things:
  - the player owns the home;
  - the room has a metal finish and the finish is sold there;
  - it isn't what shows;
  - the price the page showed is still the price, which is 0 if the home has it already, and the player has the cash.
- Then, in one save update: the cash (if any) and the record from `withMetal`.
- The look's step should save `withLook`'s record, so the metal stays.
- `Homes.Interiors[homeId].Bought` is new and optional. When it's missing, nothing was bought.

**For Department 12 (the page):** a "Metal finish" choice on the kitchen's and the bathroom's room pages:
- Three swatches: Silver "Included", and Chrome and Gold with their prices, or "Yours" once bought.
- Trying one is on the player's own screen, as with paint, drawn from the record with the entry.
- Julie sees the page's pictures before it's used.

**In version 156's turn (Studio), on the line Executive Development gives** (the next save's turn; see the note on
version numbers in section 15):
- The bath's three parts become the bathroom's finish. That's silver for everyone, since nobody can buy yet.
- The kitchen becomes the pale silver (Julie's swap).
- Pictures of the bathroom in the three finishes, each with and without the rail and the edge, next to the swapped
  kitchen, on a computer and on the phone.
- The ceiling lights' rims looked at on the phone.
- The basin's tap looked at in its model.
- One picture of a room door's gold-coloured handle next to the silver kitchen or bathroom. QA found A2's door
  hardware is the building's own, gold-coloured (190, 170, 120; the front door's knob 214, 170, 72). Executive
  Development will ask Julie whether door handles should follow the finish. Nothing about them changes before her yes.

**What the turn found (turn 5 of the save after 156, 2026-12-28, in Studio's Edit, not saved):**
- **In Studio:** the three modules equal main 16bb4f3. Players see the pale silver in the kitchen, and on the bath's mixer,
  riser and shower head. The rail and the edge stay off.
- **Pictures:** `captures/metal-finishes-v156/` (not in git). 01 to 28 are single pictures; 30 to 36 are Silver, Chrome
  and Gold side by side (the kitchen; the bath from the tap end and across to the basin, each with and without the rail
  and the edge; the phone's bath and kitchen).
- **The pale silver on the white tiles:** faint. The approved colour isn't changed. One suggestion picture (16) shows the
  bathroom's tiles a little warmer and darker (214, 210, 202), where the silver shows clearly. Nothing is built for it.
- **On the phone:** silver and chrome stay light grey, and gold reads gold. Nothing reads as brass or charcoal.
- **The ceiling lights' rims and canopies:** plain grey on the phone. Left as they are.
- **The basin's tap:** not a part of its own. The vanity (`GrindLineAssets.SawyerVanity`) is one painted model, cabinet,
  basin and tap together. The tap stays as it is in every finish unless the vanity is replaced. Nothing changed.
- **The door handles:** picture 17 shows the bathroom door's gold-coloured handle beside the silver shower. Nothing
  changed.

**Chrome told apart from silver (Executive Development's look at the turn-5 pictures, 2026-12-28; a proposal for
Julie, nothing changed):**
- **The problem, measured from the pictures:** silver and chrome show nearly the same light grey. On the fridge door
  they show as 189, 190, 192 and 173, 173, 174; on the bath's riser 230, 223, 211 and 220, 212, 198. On the colour
  difference scale (2 is just visible side by side, 10 is easy to see, about 25 reads as another colour at a glance)
  they are 6 apart in the kitchen and 4 in the bathroom. The phone shows the same as the computer to within 2 or 3,
  since both finishes are smooth plastic, not Roblox's Metal.
- **Estimates for other chromes,** from a simple light model fitted to the measured silver and chrome at each spot
  (gold, measured too, checks to within about 5). All smooth plastic, shine 0.05 unless noted:

| Chrome | Shows on the fridge (phone) | Apart from silver: kitchen / bath | Apart from the white tiles |
|---|---|---|---|
| Now: 202, 201, 199 | 175, 175, 175 | 6 / 4 | 7 |
| A: 184, 188, 196 | 160, 164, 173 | 11 / 10 | 3 (lost on the tiles) |
| B: 166, 171, 180 | 145, 150, 159 | 16 / 16 | 7 |
| B with shine 0.1 | 143, 149, 158 | 17 / 18 | 9 |
| **D: 150, 156, 166** | **132, 137, 147** | **21 / 22** | **13** |

- **What that shows:**
  - A small step deeper is worse in the bathroom: it matches the tiles.
  - More shine adds only 1 or 2, and on a computer a shine of 0.1 already shows the sky's blue (section 14).
  - Only a clearly deeper, cool grey stands apart from both the silver and the tiles.
- **The proposal:** chrome as D, smooth plastic 150, 156, 166, shine 0.05, with B as the milder choice.
  - D is cool but not blue: its blue is 16 above its red.
  - D is a mid grey, far from the very dark greys (36 to 64) that read navy in shade. Its smooth plastic doesn't take
    on the brass or charcoal that Roblox's Metal shows on phones.
  - Silver, gold and the prices stay as approved.
- **Before Julie decides:** pictures of D and B from the turn-5 spots, on a computer and the simulated phone, in a
  Studio turn Executive Development gives. The picture tool takes `chrome = { r, g, b, shine }`, drawn on the play
  server only.
  - If she picks one, two lines change: `Interiors.METAL_FINISHES.Chrome` and the test that pins chrome's colour.
- **The flat swatches:** `captures/metal-finishes-v156/40-ESTIMATE-chrome-options.png` (estimates, not game
  pictures).

**Chrome's pictures (Interior Design's picture turn, 2026-12-28, 17:51 to 17:57; Play only, nothing in Edit, the config
unchanged):** `captures/metal-finishes-v156/chrome-options/` (not in git): 40 to 45 are "Silver | Chrome now | B | D"
(kitchen, bath from the tap end, bath close up; on the computer, then on the phone), and 46 and 47 compare D with E.
- **Measured on screen** (distance from silver):

| Chrome | Fridge, computer | Fridge, phone | Bath riser | Blue over red, fridge |
|---|---|---|---|---|
| Now: 202, 201, 199 | 6 | 6 | 4 | +1 |
| B: 166, 171, 180 | 17 | 17 | 21 | +21 |
| D: 150, 156, 166 | 23 | 23 | 26 | +27 |
| E: 154, 155, 156 (an extra) | 22 | 22 | about 25 | +14 |

- **What the pictures show:**
  - The estimates were close on distance: B, D and E all stand apart from silver.
  - In the bathroom, all three show as a clear darker line on the tiles, where silver shows lighter.
  - B and D lean blue more than estimated, on the phone too. They read blue-grey rather than steel.
  - E, a deeper neutral grey, is almost as far from silver as D, with half the blue. It reads as grey steel.
- **For Julie:** E for a grey steel chrome, or D for a cooler, bluer one. Silver, gold and the prices stay as approved.
  Chrome changes only on her yes.

**Julie's yes to three more (through Executive Development, 2026-12-28, evening; on the branch
`interior/bath-handles-tiles`, for the save after the one QA is checking):**
- **Chrome is E,** 154, 155, 156 with shine 0.05, in both rooms (Julie's choice, through Executive Development,
  2026-12-28). It was 202, 201, 199. The prices don't change. On the computer and the phone it reads as plain
  grey steel, 22 from silver on the fridge (it was 6).
- **The towel rail and the mirror's edge are on,** in the bathroom's metal (`Interiors.BATH_EXTRAS`). The flat
  is at 318 of its 320 parts. Each can still be switched off alone.
- **The bathroom's tiles are a shade warmer and darker:** 214, 210, 202, was 230, 228, 222 (picture 16). That's
  the wall tiles and the bath's ledge. The kitchen's splashback stays white.
- **The door handles follow the metal** (Executive Development's ruling on which follows which):
  - the bathroom's door follows the bathroom's metal;
  - every other door inside the flat (Bedroom 1's) follows the kitchen's;
  - the front door's inside knob, rose and deadbolt follow the kitchen's;
  - the front door's outside, seen from the landing, stays as the building has it.
- **How the doors are built, and what that means** (Residential's build, `tools/westbridge-build/Residential.luau`):
  - **A room door's handle is one bar through the door.** Both its sides show the one finish, so the
    bathroom door's handle shows the bathroom's metal on its hall side too.
  - **The front door has its own knob, rose and deadbolt on each side.** So the inside's can change alone.
    Of each pair, the inside one is told by the door's own hinge, which turns with the door, so it holds while
    the testers' entry swings the door open. (Interior Design's turn 3 of the save after 159, 2026-12-29: the
    first rule, "the one nearer the flat's middle", picked the outside knob, rose and deadbolt with the door
    swung open, on the player's own screen, where the drawing runs; only testers' front doors swing.) If a
    pair isn't two, the whole door stays as it is.
  - **The balcony door's handles are on its balcony side.** Residential's opening door draws its own copies of
    them, so the balcony door stays as it is. So do the thresholds.
- **How it's drawn** (`InteriorLayout.doorMetal`, `InteriorDraw`):
  - The handles are the building's own parts, painted only on the screens that draw the inside.
  - They're put back as they were when the drawing goes.
  - Which metal a room door takes comes from where its doorway is in the plan. A doorway within 0.5 of a
    bathroom's floor is that bathroom's door. In AP1 that's the doorway at 21, 21.6. Bedroom 1's is at 14.2,
    and the closet's opening has no door.
  - A home with two bathrooms gets each bathroom's own door right too.
- **The metal page's words** (Department 12's, approved by Executive Development, 2026-12-28; `Util/HomeBuying`'s
  METAL_ABOUT, on Department 12's branch `phone/bath-page`, which merges after this one):
  - Bathroom: "The bath tap, shower, towel rail, mirror edge and door handle."
  - Kitchen: "The handles, tap, sink, fridge, hood and oven panel, and most door handles." "Most" because the
    bathroom's door follows the bathroom, and the front door's outside stays as it is.
  - The page's bathroom picture takes its tiles from `Interiors.FIXED.Tiles`, and shows the rail and the edge
    only while `BATH_EXTRAS` has them on.
- **Not checked yet:** the map in Studio. QA had Studio, so the doors' parts were read from the build script,
  not from the place. The next turn reads them first, with `_G.ID9.doors()`.

## 17. A bought home's inside (branch `interior/home-buying`, 2026-12-27; main merged in 2026-12-31; on main with home buying's Studio turn)

When homes are for sale, an owner's condo is drawn on their own screen in the look and paint they've saved. A look or
a colour can be tried from the phone before it's paid for. Gameplay (`HomeController`, `HomeService`) and
Department 12 (`HomesApp`) agreed these calls. **Not tried in Studio yet.** It goes in with home buying's Studio turn,
or after it, because it needs those modules there first.

- **Which homes:** the ones `HomeController.near()` gives: bought, within 140 studs, the two nearest. Those are the
  same homes the furniture is drawn in. The studio is never one of them. Nothing runs while homes aren't for sale.
- **Its look:** `HomeController.interiorOf(homeId)`. It's drawn again only when the look or the paint really changed,
  so buying a sofa doesn't redraw the walls.
- **The models:** a condo needs 7 today (the bath, toilet, basin, tap, laundry and two light fittings), or 13 if the
  kitchen is made of models. They stay on the server until they're needed. Once the owner is within 200 studs, the
  new `InteriorService` copies every model the plan can draw, in any look, into the owner's own
  `PlayerGui.InteriorModels`. That's a store no one else receives, with a `Count`. Past 240 studs it's taken away
  again. So trying another look never waits for a model. The shop's furniture and its 32 a player aren't touched.
  If a model comes late, the home is drawn again once it's there.
- **While it's drawn:** the shell's blinds and fittings are hidden. The drawing's own lights come on while the owner
  is inside, and go off when they step out.
- **Trying a look:** `InteriorController.tryInterior(homeId, record or nil)`, the phone's `paint`. The line
  `HomesApp.setWorld({ paint = InteriorController.tryInterior })` is in InteriorController's Start.
  - It returns at once and never fails.
  - A try lasts until the phone sends another or nil, through the home's own news. It's drawn again if the owner
    steps out and back.
  - nil always ends that home's try, even after they've walked away.
  - Each home has its own try.
  - Nothing is saved: once a look is kept, the saved one is drawn, and it's the same.
- **Julie's test look** takes a home over while it's up, and gives it back after `endTest`.
- **Not yet:**
  - guests don't see an owner's inside (Julie's rule: private to the owner and their guests);
  - a second plan (Gameplay): when one is drawn, the store's new `Count` should be set before its new models
    arrive, or the screen may draw once without some of them and again a second later. With one plan (AP1) it
    can't happen.

| Who | File | What |
|---|---|---|
| Interior Design | `src/server/Services/InteriorService.luau` (new) | The store, per owner. Measured from the floor HomeController uses. Nothing on the Player. Its line in `init.server.luau` follows HomeService |
| Interior Design | `src/client/Controllers/InteriorController.luau` | The owner's drawing, `tryInterior`, the phone's line |
| Interior Design | `src/shared/Util/InteriorLayout.luau` | `models(plan)`: every model a plan can draw, in any look |
| Interior Design | `src/shared/Util/InteriorRecord.luau` | `signature(record)` (a look and its paint in one line) and `copy(record)` |
| Gameplay | `HomeController.near()`, `onNear`, `interiorOf`; `HomeService.homesOf(player)` | On main, 9cb33ee |

**Checked on disk:** `tests/interiors.luau` runs InteriorService and InteriorController from their own source on
stand-ins (10,322 checks), including homes closed and a game without `Config/Homes`: then nothing of it runs.
Breaking a rule on purpose is caught: nil ignored after walking away, one try shared by two homes, or the store kept
only to 200. Gameplay read it and Department 12 ran their real pages against it, both with their yes.
**Still to check in Studio:**
- an owner walking up to their condo;
- a look tried and kept on the phone;
- the store arriving on a phone with all 7 models, each the whole piece (the library is searched by name);
- walking in and out over a few minutes: the lights and the glow go off each time.
