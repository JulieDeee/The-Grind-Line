# Site 23's offices: the furnishing (Interior Design, 2026-12-24)

Julie approved the two offices on site 23 on 2026-12-24 ("i approve the office buildings"), from
World Development's sheets 36, 37 and 41. This plan furnishes both floors on paper. Executive
Development asked for it 2026-12-24.

- **The drawing:** [sheet 42](westbridge/42-office-park-furnishing.svg).
- **The script that makes the drawing and checks it:**
  [office-park-furnishing.luau](../../tools/westbridge-plan/office-park-furnishing.luau). Run it with
  `lune run tools/westbridge-plan/office-park-furnishing`.
- **It uses:**
  - the walking room agreed with World (2026-12-24);
  - the floor finishes on sheet 41, which Interior Design adopted as its proposal.
- **Building it:** World Development is writing the builder on disk. It goes into Studio after
  Level 12 is saved.
- **The order:** office A is built and furnished first, and **Julie sees pictures of it before
  office B is built**. Office B is office A's mirror image, so its furniture is the same.

Everything comes from the asset library or the home catalog except **six new pieces: an office
copier and five kinds of shelf stock**.

**Updated 2026-12-25:** Julie looked at pictures of office A, and Executive Development asked for
changes. World's builder has them on disk (main 2570412), and they are folded in here:

- real stock on the shelves;
- the desk clocks moved clear of the screens;
- four framed prints;
- the copy room's door hung at its far side.

Section 8 lists them.

**Approved 2026-12-26:** office B now houses Fernway Property Care. Section 9 lists small touches
that make it that company's office. Julie approved them ("Yes, add them"), and World builds them.
The property map's picture is Julie's own, uploaded 2026-12-27; its pins and name cards are placed in
section 9. Julie saw the hard hat's sample and approved the other three (2026-12-27: "Yes, add
them"). World put all four into Studio on 2026-12-27, with the samples board as Julie kept it ("Yes,
keep it"), so office B's list is finished.

**Approved 2026-12-27:** Julie said "Yes, all three" to the three upstairs offices: Mr. Langford's
in office B (section 9), and Mr. Lockwood's and Ms. Costa's design department in office A (section
10). Mr. Langford's went in with World's office B turn. Julie then approved the home-buying plan
("yes too all", 2026-12-27), with section 10's 12 paints, 9 floors and prices. World put office A's two
rooms and the lobby's directory into Studio on 2026-12-27, after version 142; they were saved in version
144 and are live in version 145. Julie approved them as built ("lakewalks office looks great"). The two
chairs stay empty until she has seen the sitters' looks.

## 1. The walking room, checked

These are the rules agreed with World:

- **Corridors** are 6 wide, and so are **main aisles**.
- **Everywhere else** a player sweeps has 4, and so do the walks **along the window walls**.
- Walks are measured from where the chairs go: **each desk and table keeps 3 for its chairs**.
- **Doors:** entrances are 6 wide and room doors 4. Inside each door, an area 5 deep and as wide as
  the door plus 1 each side stays clear. The cleaning store's clear area is outside it, in the lobby.
- **Glass:** nothing tall stands in front of glass.
- **The stair:** nothing on it, or within 5 of its foot or head.
- **Floors** are hard. Rugs go only under the meeting table or a sofa group.
- **Lights:** at most 16 a building, none casting shadows.

The script checks both floors on a 0.1 grid, as the homes' walks were checked:

| Check | Ground floor | Upper floor |
|---|---|---|
| Pieces overlapping each other, a wall, the stair, a door's clear area or the 4 along the glass | none | none |
| Every bit of free floor reached by a 4-wide walk from the door or stair | yes | yes |
| 6-wide walks | entrance to both ends of the corridor; the open office's back aisle at both openings; the three aisles between the desk groups | both ends of the corridor; the upper hall |
| A 5 × 5 clear square in each restroom (a wheelchair turning) | yes: the door's clear area, in both | — |

**The narrowest walks** (the orange numbers on sheet 42):

- **Open office:**
  - 4 along the Commerce Way glass;
  - 6 between the desk groups;
  - 8.2 in the back aisle.
- **Lobby:** 9.4 from the glass to the reception counter.
- **Restrooms:** 4.5 in front of the stalls.
- **Break room:**
  - 4 in front of the kitchenette;
  - 4.2 from the table to the far end's glass.
- **Cleaning store:** 4 past the mop sink, and 4.4 past the cart.
- **Offices:** 5.9 beside each desk, and 5.6 from the visitors' chairs to the door.
- **Upper hall:** 9.2 from the glass to the chairs.
- **Meeting room:**
  - 4.3 from the table's chairs to the corridor wall;
  - 4.5 to the screen wall;
  - 5.5 to the partition.
- **Copy room:** 4 between the shelving and the cart.

**Tall pieces** are those over 4.5 high. Each stands with its back to a solid wall, and none stands
between a window and the room:

- **The bookshelves (8.6 high)** stand on the offices' partitions.
- **The copy room's shelving (7)** stands on its partition.
- **The restroom stalls (6.4)** run along the side walls and meet the frosted glass side-on.
- **The store's shelving (5.4)** stands against the stair's closed end, across the store from its
  frosted glass. It sits under the landing, which leaves 5.8 clear, so 0.4 is spare.

## 2. Floors, walls and windows

The floors are sheet 41's finishes, made with materials already in Westbridge. Julie approves the
look from the pictures.

| Floor | Rooms | Material (as the builders write it) |
|---|---|---|
| Polished concrete | Open office | Sawyer's polished floor: Concrete, a little reflective (0.05), tinted lighter: 200, 198, 192 |
| Stone tiles | Lobby, both corridors, upper hall | Premier Automotive's hall floor: Marble, 230, 225, 216 |
| Tiles | Restrooms, break room | CeramicTiles, light warm grey: 196, 194, 188 |
| Wood-look vinyl | Offices 1 to 4, meeting room | WoodPlanks, light oak: 196, 160, 116 (the Academy's oak) |
| Sealed concrete | Copy and supply room, cleaning store | Concrete, no shine: 168, 168, 164 |
| Oak treads | The stair | World's (sheet 41) |

- **Walls:** World's warm white paint. Two places are tiled:
  - the restrooms' walls, 4.4 high, in the Travel Center's white tile;
  - the break room's splashback over the counter.
- **The lobby's name board** is in the office's own colour, the colour at its door on sheet 37.
- **No blinds.** The panes stay clear to wash, and the glass shows the furnished offices from the
  lot and Commerce Way, as World's concept draws it.
- **No new lights.** World's 16 stay where sheet 41 puts them, and none casts a shadow:
  - **the fittings** are flat ceiling panels, as in the Travel Center and Collision & Recovery;
  - **lamps** don't light: the side table's lamp is unlit, and screens glow by their material.
- **One suggestion for World:** the meeting room's light could hang over the table at u 43.5,
  v 40.1, as Enterprise Center's pendant. Sheet 41 puts it by the glass at v 47.4.

## 3. Room by room (office A; office B mirrors it)

Rects are in World's terms for each office, as on sheet 41:

- **u** runs along the building from the walk between the offices (u 0) to the far end (u 70).
- **v** runs from the Commerce Way glass (v 0) to the lot side (v 50).
- **Facing** is the way a sitter or user looks: +u is toward the far end, +v toward the lot side.
- **Spot** is a desk or table with its 3 for chairs.

Office B has the same numbers in its own terms, so its facings mirror on their own.

**Heights** are measured from each floor's top. In World's builder (ae98777) the floor tops are
0.8 and 13.2, and the ceilings 12.6 and 24.4. To place a piece in the town:

- office A: x = 480 − u;
- office B: x = 495 + u;
- both: z = −805 − v.

**Under the stair:**

- the landing's underside is at 6.6, so the cleaning store has 5.8 clear below it;
- under the upper flight, the clear height rises from 5.8 at v 42.4 to 11.8 at the corridor wall
  (v 30.8).

### Ground floor

| Room | Piece | Where (u0–u1 × v0–v1) | Faces, high | Library piece |
|---|---|---|---|---|
| Open office | 4 desk groups, each four desks back to back with a low screen between | tops pu–pu+10 × 7.6–12.8, spots pu–pu+10 × 4.6–15.8, for pu = 5, 21, 37, 53 | front row +v, back row −v; 3.0 high, screen 1.2 above | Enterprise Center's desk (oak top on dark panel ends): two 10 × 2.6 tops on three ends |
| | 16 chairs | v 6.4 and 14.0, at pu+2.5 and pu+7.5 | to the desk | CateringConferenceChair |
| | 16 computers | on each desk, facing its sitter | | DeskComputer |
| Lobby | Reception counter, with a lowered end toward the entrance | counter 10–12 × 33–40 (lowered 38.6–40, 2.8 high); spot 10–15 × 33–40 | the receptionist −u, toward the side door and lobby; 3.6 high | Collision & Recovery's counter (walnut body, quartz top), DeskComputer, CateringConferenceChair |
| | Name board | the stair's wall behind the counter, 33–40, 5.0–8.0 high | −u | a board in the office's colour, its name in letters (parts) |
| | Plant | 13–15 × 30.8–33 | | HousePlant |
| Restrooms | Two stalls on the side wall, the accessible one toward the lot side (v 40.1–45.4), the second toward the door (36.8–40.1) | 31–36 × 36.8–45.4 (the second restroom: 45.2–50.2) | toilets against the wall, facing +u (the second restroom −u); 6.4 high | Travel Center's stalls (partitions, fronts, doors, rail), 5 deep here; SawyerToilet ×2, GrabBar, paper holders |
| | Vanity, mirror, hand dryer | 37.5–40.5 × 30.8–32.8 (the second: 40.7–43.7) | the user −v, to the mirror on the corridor wall | SawyerVanity; Travel Center's mirror and dryer |
| Corridor | Print | on the restrooms' wall between their doors, 38.1–42.6, its bottom 4.4 up | −v | UrbanLivingSkylinePrint |
| Break room | Kitchenette | 50.6–53.2 × 33–45.4: the fridge under its 33 end, the sink at 37.6–40, the microwave and brewer toward the 45 end | +u; 3.3 high, wall cabinets above at 6.2–8.6 | the Academy's counter; CateringMiniFridge, TradeFaucet, CateringMicrowave, TCCoffeeBrewer |
| | Table for eight | top 57.2–65.2 × 39.4–42.4; spot 57.2–65.2 × 36.4–45.4 | 2.5 high | BreakroomTable's design, 8 long (three bases) |
| | 8 chairs | v 38.4 and 43.4, at u 58.2, 60.2, 62.2, 64.2 | to the table | EventBanquetChair |
| | Plant | 50.6–53.2 × 30.8–33, at the counter's end | | HousePlant |
| | Notice board | the corridor wall, 61.6–65.4, 4.5–7.5 high | +v | TP.whiteboard |
| | Print | the corridor wall over the plant, 52.1–55.1, its bottom 4.6 up, clear of the plant's 4.5 | +v | NaturalRetreatBotanicalPrint |
| Cleaning store | Shelving, stocked four to a shelf with a few gaps: floor-cleaner jugs low, toilet-roll packs, spray cleaners at hand | 15.4–22.8 × 42.4–43.6, under the landing | +v; 5.4 high | Collision & Recovery's shelving; **NEW** stock (section 4) |
| | Gameplay's cart, its place | 27.6–30.6 × 30.8–34.8, in the corner by the corridor wall: 9.7 to 11.9 clear above it (World's 9 or more) | | Gameplay's |
| | Mop sink and bucket | 27.2–30.6 × 34.8–36.8, beside the cart on the restroom wall | 1.6 high, 8.7 to 9.7 clear above it | Copper Spoon's mop sink and bucket |

### Upper floor

| Room | Piece | Where (u0–u1 × v0–v1) | Faces, high | Library piece |
|---|---|---|---|---|
| Offices 1–4 (c = 9.05, 26.35, 43.65, 60.95) | Desk facing the door | top c−2.5–c+2.5 × 7.6–10.4; spot × 4.6–13.4 | 3.0 high | Enterprise Center's desk, DeskComputer |
| | Desk clock | on the desk's front corner, at c + 1.9, v 8.3, clear of the screen. In office A that's the sitter's left; office B's mirror puts it at the right | turned to the sitter | UrbanLivingTableClock |
| | 3 chairs | the sitter at c, v 6.2; two visitors at c ± 1.5, v 11.8 | +v; −v | CateringConferenceChair |
| | Bookshelf on the partition | 15.9–17.5, 17.9–19.5, 35.2–36.8, 52.5–54.1 × 14.4–18.8 | into the office; 8.6 high | UrbanLivingBookshelf |
| | Armchair in the corner by the door, away from the glass | 12.3–17.5, 29.6–34.8, 46.9–52.1, 52.5–57.7 × 18.8–24 | turned to the room | UrbanLivingArmchair |
| | Print | the corridor wall over the armchair | −v | UrbanLivingSkylinePrint |
| Upper corridor | Print | on the offices' wall between offices 2 and 3, 33.5–36.5, its bottom 3.9 up | +v | NaturalRetreatBotanicalPrint |
| Upper hall | Two armchairs and a side table by the stair's glass | chairs 9.8–15 × 32.2–37.4 and 40–45.2; table 12.4–15 × 37.4–40 | −u, looking out over the walk | UrbanLivingArmchair ×2, UrbanLivingSideTable (its lamp unlit) |
| Meeting room | Table for ten | top 38.5–48.5 × 38.1–42.1; spot 35.5–51.5 × 35.1–45.1 | 3.0 high | Enterprise Center's meeting table (oak top on two dark bases) |
| | 10 chairs | v 37.0 and 43.2, at u 39.5 to 47.5 every 2 | to the table | CateringConferenceChair |
| | Rug under the table | 37.5–49.5 × 34.4–45.4 | | UrbanLivingRug (charcoal wool) |
| | Screen | the stair's wall, 37–43, 3.6–8.6 high | +u | the builders' wall screen (dark glass, lettering) |
| | Whiteboard | the partition, 37–43, 4–8 high | −u | TP.whiteboard |
| | Plant | 31–33 × 30.8–32.8 | | HousePlant |
| | Print | the corridor wall over the table's middle, 41.5–45.5, its bottom 3.6 up | +v | ModernComfortAbstractPrint |
| Copy and supply | Copier in the inside corner | 57.4–60.4 × 30.8–33.8; its user's 3 to v 36.8 | +v; about 4 high | **NEW** (section 4) |
| | Shelving on the partition, stocked four to a shelf with a few gaps: copy paper reams, ring binders, archive boxes on top | 57.4–59.4 × 36.8–44.2 | +u; 7 high | TCStockShelving; **NEW** stock (section 4), with Props' DocumentBox as the archive boxes |
| | The upstairs cart's place | 63.4–65.4 × 38–42 | | Gameplay's |
| | World's roof hatch and its fixed ladder | 66.5–69.4 × 30.8–33.8. The room's door now hangs at u 65.5 and stands open beside the hatch. The hatch's front is still reached: there's 4.0 between the open door and the end wall | | World's |

**In each building:**

- 47 chairs: 39 CateringConferenceChair and 8 EventBanquetChair;
- 21 DeskComputer;
- 3 HousePlant, 4 SawyerToilet and 2 SawyerVanity;
- 24 home catalog pieces:
  - 21 Urban Living (bookshelves, armchairs, a side table, a rug, five prints and desk clocks);
  - two Natural Retreat botanical prints;
  - a Modern Comfort abstract print;
- 32 pieces of shelf stock:
  - 18 in the copy room: 6 reams, 5 binders and 7 archive boxes (Props' DocumentBox);
  - 14 in the store: 3 jug sets, 7 roll packs and 4 spray sets;
- the copier.

## 4. What's new: an office copier and five kinds of shelf stock

| Piece | Size | Triangles | Texture | Copies |
|---|---|---|---|---|
| Office copier: a floor-standing copier in light grey with a dark grey control panel and touch screen, a stack of paper drawers and an output tray | 3.0 wide × 4.0 high × 2.6 deep | at most 2,500 (the standard's limit for a small piece is 4,000) | 512 | 2, one in each office's copy room, the same mesh |
| Copy paper reams (`OfficeReamStack`): a stack of wrapped reams | about 1.2 wide, under 1 high, for 1.3-high shelves | at most 1,000 | 512 at most | 6 a building |
| Ring binders (`OfficeBinderRow`): a row of binders standing on end | the same | at most 1,000 | 512 at most | 5 a building |
| Spray cleaners (`CleaningSprayBottles`): a few trigger spray bottles | the same | at most 1,000 | 512 at most | 4 a building |
| Toilet-roll packs (`CleaningRollPack`): a wrapped pack of rolls | the same | at most 1,000 | 512 at most | 7 a building |
| Floor-cleaner jugs (`CleaningJugs`): jugs with handles | the same | at most 1,000 | 512 at most | 3 a building |

- **How they're made:** with Studio's AI generator, as every home piece is, in a claimed Studio
  turn.
  - **The copier:** after Level 12 is saved.
  - **The stock:** World generates the five kinds in its next Studio turn, to these limits.
  - **Pictures first:** Julie sees a sample picture of the copier and one of the stock first, with
    the first office's pictures.
- **How the stock stands:** World's builder places it (2570412).
  - Each kind is one mesh, which every copy shares.
  - Each piece is scaled down, never up, to fit its slot, with its front 0.15 behind the shelf's
    edge.
  - Stock doesn't collide.
  - A kind that isn't generated yet stands as a plain carton, so a shelf never shows a gap that
    isn't meant.
- **The archive boxes aren't new.** They are Props' `DocumentBox`, the box players carry for Town
  Hall.
- **Why they're new:**
  - nothing in the library is a copier: Sawyer's printer is a small desk printer built from parts;
  - shelves stocked with plain coloured boxes read as blocks. Every prop must look real.

## 5. Triangles and parts

- **Shared meshes:** every reused piece is a mesh already in the place. A repeated piece is the same
  mesh: the 39 chairs are one mesh, drawn in batches, as the performance guide found for planting.
- **Home catalog pieces:** each is 4,000 triangles or fewer, by the interior standard's limit. The
  24 in a building come to at most 96,000; the prints and clocks have far fewer.
- **Shelf stock:** the five new kinds have at most 1,000 triangles each. The 25 of them in a
  building come to at most 25,000, and the copy room's 11, seen together, to at most 11,000. The
  7 archive boxes add DocumentBox's own count.
- **The library's chairs, plants and fittings:** their counts aren't written anywhere. The builder's
  first Studio turn reads each of the 24 different meshes once:
  - the library's 10 (with Props' DocumentBox);
  - the home catalog's 8;
  - the copier and the five kinds of stock.

  Then it measures the furnished
  office A from fixed views, as the performance guide measures every Westbridge building, before
  Julie's pictures.
- **Built from parts:** about 250 parts a building. A block is 12 triangles, so about 3,000
  triangles:
  - desks and screens, counters and boards;
  - the stalls, the shelving and the computers.
- **Collisions:**
  - chairs are walk-through ("soft");
  - computers, clocks, prints, shelf stock and other small pieces don't collide;
  - desks, counters, tables, stalls, shelving and the bigger pieces do.
- **The rule that decides** is the interior standard's: a view inside the office must read no more
  than the busiest outdoor view World measures beside it. If it reads more, the furniture is cut
  down, never the shell, the town or the trees' shadows. The first cuts would be:
  - the visitors' chairs;
  - the desk clocks and prints;
  - half the open office's computers;
  - fewer pieces of stock on each shelf.

## 6. For World's builder

- **Where to build:** office A's rects are in its own (u, v) terms, as sheet 41 and office-park.luau.
  Office B uses the same numbers in its own terms.
- **The data:** the script's `GF` and `UF` lists hold every piece, and `CHAIRS` holds every chair
  with its facing.
- **The home catalog pieces** (Urban Living, and the Natural Retreat and Modern Comfort prints):
  - they are home catalog meshes (`Props.luau`'s `furniture(...)` entries);
  - players' homes load them on demand;
  - in the offices they stand as ordinary map pieces made from the same mesh and texture ids;
  - nothing in `Props.luau` changes.
- **Gameplay's two carts:** the plan keeps their places clear. The carts and every task spot
  (sweep areas, the panes, the bins) are Gameplay's.
- **Attributes:** any text on a piece stays 50 characters or fewer, and nothing goes on Player.

## 7. What changed from sheet 41's stand-ins

World drew its furniture only to show the walking room. Where this plan moves a piece:

| Piece | Sheet 41 | Here | Why |
|---|---|---|---|
| Reception | counter u 9–11 | 10–12, its chair space reaching the stair's wall | no 1-wide strip behind the chair |
| Break room table | 8 × 3.6 at 57.4–65.4 | 8 × 3 at 57.2–65.2 | the kitchen walk exactly 4, and 4.2 to the glass |
| Cleaning store | the cart in the middle of the store's narrow end; shelves along the restroom wall; the mop sink in the far corner | the cart and mop sink along the restroom wall; the shelving under the landing | the store's narrow end is 7.4 wide: with the cart in the middle, only 1.4 and 1.8 were left beside it |
| Offices' cabinet | a cabinet 6 long on the partition | an Urban Living bookshelf 4.4 long, touching the armchair's place | a real piece, and no narrow strip between them |
| Upper hall's seats | low seats by the stair's glass | two armchairs and a side table | as drawn, with real pieces |
| Copy room shelving | 38–45.4 | 36.8–44.2, from the copier's user space | no 1.2 gap behind the copier |

## 8. After Julie's look at office A (2026-12-25)

Executive Development asked for these after Julie saw office A's pictures. World's builder has them
on disk (main 2570412), and office B gets the same. Nothing else moved, and every check still passes
on both floors.

| Change | Where | Interior Design's note |
|---|---|---|
| Real stock on the shelves | the copy room's and the store's shelving | four to a shelf with a few gaps; the five new kinds to section 4's limits; Julie sees a sample first |
| The desk clocks | each upper office's desk: from the back corner to the front corner, at c + 1.9, v 8.3 | at the back corner it stood against the screen's side |
| Four framed prints | the ground corridor, the break room, the meeting room and the upper corridor | all from the home catalog, flat on solid walls, none on glass. The break room's sits with its bottom at 4.6, not World's 3.9, to clear the plant's top (4.5 in this plan). If the plant reads lower in Studio, 3.9 is fine. |
| The copy room's door | hung at u 65.5 (World's shell), so it stands open away from the copier | the door's kept-clear area is unchanged, and the hatch's front is still reached: 4.0 between the open door and the end wall |

World also gave the lobby's name board and the meeting room's screen a margin round their lettering.

## 9. Office B as Fernway Property Care (approved, 2026-12-26)

Office B now has its business: **Fernway Property Care**, a company that looks after homes and
apartment grounds. Julie said "yes i like this idea" (2026-12-26) to its property manager, who calls
players from Level 15 about whole properties: Willow Crescent, the apartments and the townhomes.
Executive Development asked for small touches that make office B this company's office, not a copy
of Lakewalk Realty's.

**Approved:** Julie said "Yes, add them" (2026-12-26, relayed by Executive Development). World builds
them from this section. Two points are settled:

- **The property map** was to be World's own picture from above (2026-12-26). In the end it's
  **Julie's own picture**, `assets/wall prints/FernwayPropertyMap.png`, uploaded 2026-12-27 ("Yes,
  upload all three"). Its pins and name cards are placed below.
- **The hard hat:** Julie saw the one sample (World's pictures 16 and 17, 2026-12-27) and said "Yes,
  add them" to the other three. All four use the sample's model.

**What stays:**

- every approved piece, in its place;
- the walks: every touch hangs on a wall or stands on a desk, counter or table, so no walk gets
  narrower and every check in section 1 still passes;
- the lights, floors and framed pictures (office B's own art from section 3 of the wall-print
  hand-over).

Nothing comes out.

**Where things are:** places are in office B's own (u, v) terms, as in section 3. Heights are from
the floor's top.

### Ground floor

| Touch | What it is | Where | High | Made from |
|---|---|---|---|---|
| The name | The lobby's name board reads **Fernway Property Care**, in office B's colour | the board behind reception, as today | as today | World's name board: only its words change. World also puts the name over the entrance. |
| A key cabinet | A wall cabinet with a glass front and two rows of key tags in fern green, for the properties the company looks after. A small plate on top reads "PROPERTY KEYS". | the stair's wall in the lobby, beside the reception counter's lowered end: v 40.3–42.7, 0.4 deep, facing the lobby (−u) | 3.6 to 6.4 | the dealerships' key cabinet design, built from parts (cabinet, glass, tags) |
| A fern on the counter | A potted fern at the counter's high end, between the computer and the lowered end | on the reception counter: u 10.15–11.85 × v 36.8–38.5 | on the 3.6 top | the home catalog's Potted Fern (already in the game) |
| The property map | A pinboard in an oak frame holding a printed map of the three properties. Each property has a pin and a white name card: WILLOW CRESCENT, APARTMENTS, TOWNHOMES. | the ground corridor's back wall, between the stair's foot and the first restroom door: u 23.4–30.4, facing the open office (−v) | 3.6 to 7.4 | built from parts (frame, cork, pins, name cards), with one new picture: the map (below) |
| The crew schedule | A whiteboard headed CREW SCHEDULE: "Crew 1: Willow Crescent lawns", "Crew 2: Apartment grounds", "Crew 3: Townhome beds and leaves" | the ground corridor's back wall, between the second restroom door and the break room door: u 49.9–55.9, facing the open office (−v) | 3.85 to 7.35 | the library's whiteboard, through World's board helper, the same as the notice board's |
| Hard hats | A white hard hat with a fern-green band on one desk in each of the four groups | each group's back row, at its far end: centred at (pu + 9.3, 11.9), for pu = 5, 21, 37, 53 | on the 3.0 desktop | **new**: one small piece, 4 copies (below) |
| The break room's notices | The notice board keeps its place. Only its notes change: "Van keys: sign out at reception", "Mower service: Tuesday", "Boots and vests on every site". | as today | as today | World's notice board: only its words change |
| A fern on the table | The same potted fern, in the middle of the table for eight | u 60.35–62.05 × v 40.05–41.75 | on the 2.5 top | the home catalog's Potted Fern. If Gameplay adds a table-wiping task here, Gameplay can move or drop it. |

### Upper floor

| Touch | What it is | Where | High | Made from |
|---|---|---|---|---|
| A samples board | An oak board with six real samples a grounds company shows its clients, two rows of three, each 1.1 square with a small name card: turf, bark mulch, river pebbles, paving slab, stone setts, brick edging | the meeting room's corridor wall, beside the framed picture over the table: u 46.4–50.4, facing into the room (+v) | 3.6 to 6.6 | built from parts: 13 parts, no upload. Turf and bark mulch were changed (Julie, 2026-12-27: "yes update the colors and lets see how that looks"). They had been LeafyGrass, which read as leaf litter, and Ground in a bark brown, which read nearly black. They were picked side by side in Studio. Turf is Roblox's own Grass, as the town's lawns are, in a lighter green, 128, 168, 80, for the room's light; the town's GL_Lawn showed flat at this size. Bark mulch is the town's GL_Mulch2, untinted: brown wood chips. The other four are in Roblox's own materials (Pebble, Pavement, Cobblestone, Brick). Julie sees the pictures before it counts as finished. |
| The screen | Its title reads PROPERTY CARE PLAN | as today | as today | World's screen: only its words change |
| The whiteboard | Headed THIS SEASON: "Spring clean-up: all sites", "Hedges: the apartments", "New beds: Willow Crescent" | as today | as today | World's whiteboard: only its words change |

The four upstairs offices keep what they have. Their framed pictures are already office B's own
(Birch Trees in Gold, Copper Leaves) or differ from office A's.

### What has to be made

- **The map picture is done:** Julie's own drawing, `assets/wall prints/FernwayPropertyMap.png`,
  1536 × 768 (2:1), uploaded as `rbxassetid://128610120510198` (2026-12-27). Willow Crescent is
  on the left, the apartments in the middle and the townhomes on the right, on cream paper.
  - **The board:** the oak frame is 7 × 3.8 (u 23.4–30.4, 3.6 to 7.4 high), with a cork border
    inside it. The map sits in the middle at 6.2 × 3.1: the whole picture, uncropped, since it is
    already 2:1.
  - **The pins:** one red pin on each property, on open ground (a road, a path), not on a roof.
  - **The name cards:** in the cream strip under the drawings, one under each property. That strip
    runs under all three: the drawings stop 79 px (about a tenth of the height) above the bottom
    edge. The cards need no pins of their own; the three on the properties are the map's pins.

  The places, as fractions of the picture: x from its left edge, y from its top, seen from the
  front. In studs, from the map's middle: right and up are positive.

  | | Pin's middle | Card's middle | |
  |---|---|---|---|
  | **WILLOW CRESCENT** | (0.2181, 0.4948): −1.75 right, +0.02 up. On the road at the bend's middle. | (0.2266, 0.9479): −1.70 right, −1.39 up | under the crescent's middle |
  | **APARTMENTS** | (0.5013, 0.4844): +0.01 right, +0.05 up. On the courtyard's path, between the four blocks. | (0.5156, 0.9479): +0.10 right, −1.39 up | under the apartments' middle |
  | **TOWNHOMES** | (0.7799, 0.4948): +1.74 right, +0.02 up. Where the cream walkways cross, between the two rows. | (0.7799, 0.9479): +1.74 right, −1.39 up | under the townhomes' middle |

  - **Each pin:** a red ball head, 0.14 across (0.0226 of the picture's width), standing 0.06 off
    the map. Red 192, 57, 43, smooth plastic, no collision.
  - **Each card:** 1.3 × 0.24 (0.2097 × 0.0774 of the picture), 0.02 thick, lying on the map 0.01
    off it. White 252, 252, 250. The name is in capitals, centred, 0.12 tall (half the card), in a
    clean semibold type in dark ink, 40, 44, 38. Each card ends 0.04 above the map's bottom edge
    and 0.04 below the drawings, and the three are 0.49 and 0.34 apart. "WILLOW CRESCENT", the
    longest name, fills about nine tenths of its card.
  - **Checked:** the cards and pins were drawn on a copy of Julie's picture, full size and at about
    the size a player sees from the corridor. Every name reads, and no card touches a drawing. The
    copy is `captures/fernway-2026-12-27/map-with-cards.png` (not committed). Julie's original is
    unchanged.

- **The hard hat**, the only new piece. It's made with Studio's AI generator, as the copier was:
  - at most 800 triangles, a 512 texture;
  - about 1.3 wide × 0.7 high × 1.5 long. As made (2026-12-27) it's `GrindLineAssets.FernwayHardHat`:
    at most 800 triangles, mesh 115055734859117, texture 81162578811779, scaled to 1.3 wide × 0.92
    high × 1.2 long. Its band is a brighter green than the fern green;
  - one mesh, which all four copies share;
  - **approved:** Julie saw the one sample and said "Yes, add them" to the other three
    (2026-12-27). Nothing new is made for them.
  - One goes on each group's back-row desk at its far end, centred at (pu + 9.3, 11.9), turned to
    face +u. It stays on the desk (pu + 8.7 to pu + 9.9 × 11.25 to 12.55) and clear of the second
    computer, which reaches pu + 8.66. Nothing on the desks moves. Like the sample, it doesn't
    collide, touch or cast a shadow.

- **Everything else** is already in the game or built from a few parts: the key cabinet, the map's
  frame and the samples board come to about 40 parts, about 500 triangles.

### Checks

- **Walks:** nothing new stands on the floor, so section 1's checks are unchanged.
- **Corridors:** the key cabinet, the map and the schedule hang flat (0.4 deep at most), as the
  notice board and prints do. The key cabinet's bottom is at 3.6.
- **Kept clear:** nothing is in a door's kept-clear area. The key cabinet ends at v 42.7, short of
  the store door's area (v 43); the map starts at u 23.4, past the stair's foot (u 22.8).
- **Glass:** nothing stands in front of glass.
- **Lights:** none new.
- **Collisions:** none of these collide, like the prints and the shelf stock.
- **Lettering:** every card, board and plate stays 50 characters or fewer.
- **Triangles:** two ferns (the home catalog's limit is 4,000 each), four hard hats (800 each) and
  about 500 in parts.
- **Gameplay's places:** both carts' places and every task spot are untouched.

### For World's builder

- These are office B's only. Like `WALL_ART`, office A keeps what it has.
- Interior Design answers questions on places.
- The ferns are home catalog pieces in the `URBAN` table: `NaturalRetreatPottedFern`, mesh
  128304327444681, picture 78172090424863, 1.7 × 1.6 × 1.7.
- The key cabinet has no job station. The dealerships' cabinets have one, for their key jobs. If
  Gameplay wants the property manager's jobs to use it, Gameplay adds one.
- The map board takes Julie's picture, `rbxassetid://128610120510198`, whole, at 6.2 × 3.1. Its
  three pins and three name cards go where the table under "What has to be made" puts them.
- The hard hats: `HARD_HATS` is on (Julie's yes, 2026-12-27). In Studio, `OP.fernway()` builds all
  four in `FurnitureB.Ground.Fernway`, in place of the one sample placed by hand.

### Mr. Langford's office (approved, 2026-12-27)

Mr. Langford, Fernway's property manager, gets his own office upstairs. Players meet him there for
Level 15's work. Julie: "i love that idea but i think he should be sitting at hisdesk"
(2026-12-27). **Approved:** Julie said "Yes, all three" (2026-12-27, relayed by Executive
Development) to this office and section 10's two. It goes in with World's office B turn.

**Which office: office 2,** the one nearest the stairs.

- Its door (u 24.35–28.35) is straight across the corridor from the stair's head (u 23.2–30.6), so
  a player stepping off the stair is looking into it. The other three doors are 11 or more along
  the corridor.
- It keeps everything it has: the desk facing the door, the three chairs, the bookshelf, the
  armchair and Maple Street in Autumn over it, and the desk clock.

**Where he sits:** in the desk's own chair, facing the door, so players coming in meet him face to
face across the desk. Gameplay seats him; the chair stays a walk-through piece.

**Room checked:**

- **For him:** 7.0 from the desk's front edge (v 7.6) back to the Commerce Way glass (v 0.6). The
  chair has its 3 (v 4.6–7.6), and the 4 along the glass stays free behind him. His knees go under
  the desk: its top's underside is 2.8 high, with 4.2 clear between the panel ends (u 24.25–28.45).
- **For three players:** two can sit in the visitors' chairs (v 11.8), and there's 5.6 × 15.3 of
  open floor behind those chairs, from v 13.4 to the door's kept-clear area at v 19, and from the
  bookshelf (u 19.5) to the far partition (u 34.8). Three players can stand side by side across the
  desk's width with room to spare, and the way in and out stays clear.

**Two small moves, so his face isn't hidden:** today the desk computer's screen stands just left of
the chair's middle (at u c − 0.6). It's 1.85 wide and its top is 4.55 above the floor, about where
a seated person's face is, so from the visitors' side it would hide most of his face.

| Piece | Today | Proposed |
|---|---|---|
| The desk computer | at (c − 0.6, 8.7) | slid 0.9 toward the desk's end, to (c − 1.5, 8.7) = (24.85, 8.7). Still on the desk, its screen still toward him. |
| His chair | at (c, 6.2) | slid 0.4 the other way, to (c + 0.4, 6.2) = (26.75, 6.2). Still in its 3, at the desk. |

- Then the screen ends at u 25.78 and his head starts at about u 26.15. Players straight in front
  of the desk, or on the side away from the screen, see him in full. From the screen's side, its
  corner may still cross his shoulder.
- Nothing comes out and no walk changes. Both pieces move along the desk.
- This is office B's office 2 only. Office A's is unchanged.

**The touches that make it his:** on the desk and one wall, in office B's own terms (c = 26.35).
The desk top is u 23.85–28.85 × v 7.6–10.4, 3.0 high.

| Touch | What it is | Where | Made from |
|---|---|---|---|
| His name by the door | A fern-green plate with white letters: MR. LANGFORD over PROPERTY MANAGER, 1.4 × 0.8 | beside the door on the corridor side, at u 28.75–30.15, 4.8 to 5.6 high, facing the corridor and the stair's head (+v). Beside the door, not on it, because the door stands open into the office. | parts, with its lettering, like the lobby's name board |
| The site plan, open | Julie's property map printed small on a sheet, 1.6 × 0.8, lying flat in front of him and turned to read from the visitors' side, as if he's showing it to them | centred at (26.75, 9.9), on the desk's visitor half | a thin part carrying the map's picture (`rbxassetid://128610120510198`, already uploaded): nothing new |
| Two rolled plans | Two rolls of plan paper, 1.4 long and 0.18 across, cream, lying side by side | the clock's end of the desk, past the clock: u 28.35–28.75 × v 8.95–10.35 | two cylinders: parts |
| A small fern | The Potted Fern at 0.6 of its size, 1.0 × 1.0 × 1.0 | the screen's end of the desk, on the visitors' side, centred at (24.5, 9.85), in front of the moved screen | the home catalog's Potted Fern, scaled down: nothing new |

- **Checked on the desk:** the plan, the rolls and the fern sit on the visitor half (v 9.3–10.4),
  clear of the screen's foot (v 8.4–9.0) and the clock (about v 7.8–8.9 at u 27.7–28.8). None
  stands taller than 1.0, so none hides him.
- **The plate** is in the corridor's wall, flat (0.05), like the prints. It's 3.3 from the
  Botanical print between offices 2 and 3. The corridor stays 6 wide.
- **No collisions, no new lights, no uploads.** Lettering stays 50 characters or fewer.

## 10. Office A: Mr. Lockwood's desk and the interior design department (approved, 2026-12-27)

Julie: "lakewalk realty can also walk them through the process of designing there new home they
should have an interior design dept inside" (2026-12-27). Residential's home-buying plan
([HOME_BUYING_PLAN.md](HOME_BUYING_PLAN.md)) has the steps:

- Mr. Lockwood sells the home at his desk and hands over the key.
- Then Ms. Costa, the designer (Julie's choice, 2026-12-27), takes the player through it.

**Approved:** Julie said "Yes, all three" (2026-12-27, relayed by Executive Development) to Mr.
Lockwood's office, Ms. Costa's design department and Mr. Langford's office in section 9.

- **When:** Julie approved the home-buying plan on 2026-12-27 ("yes too all"), so office A's two rooms
  are built (World: on disk, and in Studio on 2026-12-27; "Built on disk" below).
- **Approved with the plan:** the 12 paint colours, the 9 floors and the $50 and $100 prices (below),
  from the colour sheet (the plan's question 9: "Yes").

The rules are section 9's:

- nothing comes out;
- every touch hangs on a wall or lies on a desk, so no walk gets narrower;
- Julie's framed pictures stay;
- no new lights, and nothing new collides.

Places are in office A's own (u, v) terms, as in section 3. Heights are from the floor's top.

### Where they are

| Who | Room | Why |
|---|---|---|
| **Mr. Lockwood** | upstairs office 2 (c = 26.35) | Its door is straight across from the stair's head, as Mr. Langford's is in office B. The plan has him "at his desk upstairs". |
| **The design department** | upstairs office 3, next door (c = 43.65) | Its door is the next one along, 11 from the stair's head. A player who has just bought walks across in a few steps, as the plan asks. It has a solid partition on each side for the paint and floor boards. |

**Why not elsewhere:**
- The open office and the upper hall have only glass for walls, so no sample board could hang there. The open office's desks are also the realty's staff's.
- Office 1 has glass on two sides.
- The meeting room is the office's shared room, 25 along the corridor.

**Finding them:**
- a directory in the lobby, where players come in;
- a name plate beside each door.

### Mr. Lockwood's office (office 2)

It's set up as Mr. Langford's is (section 9):

- **What stays:** everything in it, including Townhome Row over the armchair.
- **Where he sits:** in the desk's own chair, facing the door.
- **The room:** the same as office B's office 2, checked there. There's 7.0 behind the desk for him and 5.6 × 15.3 in front for three players.
- **The same two moves, so the screen doesn't hide his face:**
  - the desk computer slides 0.9 toward the desk's end, to (24.85, 8.7);
  - his chair slides 0.4 the other way, to (26.75, 6.2).

  Both are on the desk's own line; no walk changes.

**His touches:** keys, home photos and a floor plan, all on the desk's visitor half, plus his name.
The desk top is u 23.85–28.85 × v 7.6–10.4, 3.0 high.

| Touch | What it is | Where | Made from |
|---|---|---|---|
| His name by the door | A plate in Lakewalk blue, the name board's 63, 111, 143 metal, with white letters: MR. LOCKWOOD over REALTOR, 1.4 × 0.8 | beside the door on the corridor side, u 28.75–30.15, 4.8 to 5.6 high, facing the corridor and the stair's head (+v). It's 3.3 from Cream Bicycle. | parts, with lettering |
| The floor plan, open | A printed plan of block A's flat, the first home he offers, on a 1.6 × 0.9 sheet in front of him, turned to read from the visitors' side. The walls are in dark ink (40, 44, 38) on white, and the rooms are tinted the Home app's floor colour (237, 224, 205) and named in capitals. So it matches the floor plan the player sees on the phone. | centred at (26.75, 9.9): u 25.95–27.55 × v 9.45–10.35 | a thin part with the plan drawn on it by a SurfaceGui (frames and lettering), from Residential's plan of the flat: no picture, no upload |
| The keys | A set of house keys ready to hand over: two brass keys, 0.3 long (181, 151, 90, metal), on a ring with a Lakewalk-blue fob shaped like a little house (0.2 × 0.22), in a small walnut tray, 0.7 × 0.45 | the clock's end of the desk, on the visitors' side: u 27.75–28.45 × v 9.65–10.1 | parts: tray, keys, ring, fob (a square and a roof) |
| Two home photos | Two small standing frames facing the visitors, each leaning back a little on a strut: **Homes by the Lake** (0.9 × 0.55) and **Neighborhood** (0.8 × 0.8). They're Julie's own Lakewalk pictures at a fifth of their wall size. | the screen's end, in front of the moved screen: u 23.95–24.85 and 24.95–25.75, v 9.55–9.95 | World's wide and square frame meshes with the pictures already uploaded (113301735373811, 90613342202909): no upload. Townhome Row already hangs over his armchair, so the desk has the other two. |

- **Checked on the desk:**
  - the plan and the keys lie flat;
  - the photos stand at the screen's end, beside the screen, not in front of him: they end at u 25.75, and his head starts at about 26.15;
  - all four touches are clear of the screen's foot (v 8.4–9.0) and the clock (about u 27.7–28.8 × v 7.8–8.9).
- **The key:** the plan's step 5 has him hand it over at this desk. Gameplay does the handing over; the tray is where the key lies.
- **Which flat the plan shows:** block A's, the one the plan builds first. If Julie's answers put another home first, the sheet shows that one.

### The interior design department (office 3)

The plan's design visit decides what's in the room:

- **Stop 1:** the player picks one of three sample boards at the designer's desk: Modern Comfort, Urban Living or Natural Retreat. So the three boards lie on her desk.
- **Stop 3:** "a few colors, a few floors", room by room. So the full paint colours hang on one side wall and the floors on the other.

**Everything shown is on sale:** the same 12 paints and 9 floors the Home app sells (below), and the collections' own fabrics. The builder takes the colours from this section's tables, and from `Config/Interiors` once it exists. So a board can't drift from the shop.

**Ms. Costa** is set up as Mr. Lockwood is:

- **Where she sits:** in the desk's own chair, facing the door.
- **The same two moves:**
  - the computer to (42.15, 8.7);
  - her chair to (44.05, 6.2).
- **The room check:** the same as office 2's, since the offices are the same.
- **What stays:** the desk, the three chairs, the bookshelf, the armchair with Julie's Front Door picture over it, and the desk clock.

| Touch | What it is | Where | Made from |
|---|---|---|---|
| The name by the door | A Lakewalk-blue plate: INTERIOR DESIGN over MS. COSTA, 1.6 × 0.8 | beside the door on the stair's side, u 39.85–41.45, 4.8 to 5.6 high, facing the corridor (+v). It's 3.3 from Cream Bicycle (u 33.48–36.52). | parts, with lettering |
| Three look boards | White sample boards, 1.4 × 1.0, lying on the desk turned to the visitors. Each has its look's name and four samples, 0.6 × 0.34: the living room's and the bedroom's walls on top, the living room's floor and the sofa's fabric below. | side by side across the desk's visitor half, v 9.35–10.35: Modern Comfort at u 41.35–42.75, Urban Living at 42.95–44.35, Natural Retreat at 44.55–45.95 | parts in Roblox's own materials (SmoothPlastic, WoodPlanks, Carpet, Fabric, Leather), the names by SurfaceGui: 15 parts |
| Paint colours | A white board headed PAINT COLORS, with the 12 chips, 0.9 × 0.7 each, in 3 rows of 4, each named beneath | the partition toward office 4 (u 52.1), facing into the room: v 10.2–15.2, 3.0 to 7.2 high, beside the visitors' chairs | a board and 12 smooth (SmoothPlastic) chips: 13 parts |
| Floors | A white board headed FLOORS, with the 9 samples, 1.2 × 0.8 each, in 3 rows of 3, each named beneath | the partition toward Mr. Lockwood's office (u 35.2), facing into the room: v 8.8–13.5, 3.0 to 7.4 high, 0.9 short of the bookshelf | a board and 9 samples in their materials: 10 parts |
| The directory, downstairs | A Lakewalk-blue board: UPSTAIRS, over MR. LOCKWOOD, REALTOR and MS. COSTA, INTERIOR DESIGN | the lobby's wall beside the reception's lowered end: u 15, v 40.3–42.7, 4.2 to 5.8 high, facing the lobby (−u), where players come in. (In office B this place has Fernway's key cabinet.) | parts, with lettering |

- **Checked on the desk:**
  - the look boards lie flat (0.06), clear of the moved screen's foot (v 8.4–9.0) and the clock (about u 45.0–46.1 × v 7.8–8.9);
  - none hides her.
- **Checked on the walls:**
  - the two boards are flat (0.1 deep) and don't collide, so the 5.9 beside the desk stays;
  - neither is in a door's kept-clear area or the 4 along the glass: they start at v 8.8 and 10.2.
- **The directory:**
  - it ends at v 42.7, short of the store door's kept-clear area (v 43);
  - it starts past the reception's spot (v 40).
- **No question about the floor for Julie:** the department needs nothing moved or added on the floor.

### The paint colours and floors on offer (approved with the plan, 2026-12-27)

Nothing sets them yet; the home-buying plan asks Interior Design for them.

- **The sheet for Julie:** `captures/lakewalk-design-2026-12-27/palette-and-looks.png` (not committed). It shows flat colours on paper; in the game each is a Roblox material.
- **The throw pillows** come in the same 12 colours, as the standard decided.

**Paint** (SmoothPlastic), 12:

| | | | |
|---|---|---|---|
| Warm White 242, 238, 230 | Cream 236, 226, 204 | Greige 205, 196, 182 | Stone Gray 176, 176, 172 |
| Charcoal 72, 74, 78 | Sage 163, 177, 148 | Eucalyptus 122, 142, 124 | Dusty Blue 138, 162, 182 |
| Navy 46, 62, 92 | Terracotta 190, 114, 84 | Caramel 192, 146, 100 | Blush 222, 188, 178 |

**Floors**, 9:

| Wood (WoodPlanks) | Carpet (Carpet) | Tile and stone |
|---|---|---|
| Light Oak 196, 160, 116 (the offices' own oak) | Oatmeal Carpet 204, 192, 172 | White Tile 230, 228, 222 (CeramicTiles) |
| Honey Oak 176, 132, 86 | Charcoal Carpet 86, 86, 90 | Warm Gray Tile 196, 194, 188 (CeramicTiles; the offices' own tile) |
| Walnut 108, 76, 54 | | Terracotta Tile 184, 126, 94 (CeramicTiles) |
| | | Cream Marble 230, 225, 216 (Marble; the offices' own stone) |

**Which floors go in which room:**

| Room | Floors on offer |
|---|---|
| Living room | wood or carpet |
| Living room with its kitchen, one open room (both flats) | wood or tile, one floor for the whole room |
| Kitchen and dining room | wood or tile |
| Bedroom and study | wood or carpet |
| Bathroom, WC and laundry | tile or marble |

Every paint goes in every room. Each room shows its look's colour and floor first, then the rest. That's
stop 3's "a few colors, a few floors".

### The three looks, room by room (approved with the plan, 2026-12-27)

| Room | Keep it plain (comes with the home) | Modern Comfort | Urban Living | Natural Retreat |
|---|---|---|---|---|
| Living room walls | Warm White | Cream | Greige | Sage |
| Living room floor | Light Oak | Light Oak | Walnut | Honey Oak |
| Kitchen floor, where the kitchen is a room of its own | White Tile | White Tile | Warm Gray Tile | Terracotta Tile |
| Bedroom walls | Warm White | Blush | Navy | Eucalyptus |
| Bedroom floor | Light Oak | Oatmeal Carpet | Charcoal Carpet | Honey Oak |
| Bathroom walls | Warm White | Warm White | Stone Gray | Cream |
| Bathroom floor | White Tile | White Tile | Warm Gray Tile | Terracotta Tile |
| On the desk board, the fabric | — | the sofa's cream bouclé (Fabric 236, 228, 212) | the sofa's caramel leather (Leather 166, 104, 58) | the sofa's sage linen (Fabric 160, 172, 146) |

- **Keep it plain** is the standard package's walls and floors, which come with every home (decision 6).
- **Other rooms follow these:**
  - halls and stairs follow the living room;
  - **an open living room with its kitchen** (both flats, block A's and block B's) is one room
    with one floor, the living room's, all the way through. The looks give it wood: Light Oak,
    Light Oak, Walnut and Honey Oak. It's one $100 floor, with no seam where the kitchen starts,
    and the owner can pick a tile for the whole room instead;
  - a kitchen or dining room of its own has the living room's walls and the kitchen floor;
  - more bedrooms and a study follow the bedroom;
  - a WC and a laundry follow the bathroom.

  So one look fits every flat, townhome and house, with no copy for each plan.
- **How a look is kept:** like a package (the standard's section 3): a finish for each kind of room, and no furniture.
- **A look is bought** (no welcome gift, Julie, 2026-12-27: "the paint, floors, bed and sofa should cost money"):
  - picking one buys only the walls and floors that change, at the room prices. In the smaller flat, from Keep it
    plain: Modern Comfort $200, Urban Living $450, Natural Retreat $450 (`InteriorRecord.lookCost`);
  - beds, sofas and the rest come from the catalog, as always.

### Prices (approved with the plan, 2026-12-27)

- **Paint:** $50 a room, any colour.
- **A floor:** $100 a room, any floor.
- **The same everywhere:** in every room and every home.
- **The smaller flat, every room done:** $450 (three rooms).
- **Trying is free,** and the price is paid on **Keep**.
- **Next:** Gameplay checks these against the pay framework, and Julie approves them.

### Answers to the home-buying plan

| The plan asks | Interior Design's answer |
|---|---|
| The room in office A | Office 3, next door to Mr. Lockwood's office 2 (above) |
| The paints and floors on offer | The 12 paints and 9 floors above |
| Which go with each of the three looks | The looks table above |
| A price for paint and a floor | $50 and $100 a room, for Gameplay to check and Julie to approve |
| Stop 1's three pictures on the phone | They can be pictures of these three desk boards, taken in the game, so the phone shows what's on the desk. Each is an upload, after Julie's yes. |
| Stop 3, away from home "it shows as a picture" | Paint and floors need no pictures: the Home app shows the chip or the sample from the same colours. Furniture uses the catalog's own pictures. |
| Trying in the real room | It's drawn on that player's screen only, as every interior is (the standard). Nothing is saved until **Keep**, so closing the game while trying leaves the room as it was (the plan's test 10). |

### For World's builder

- **Where:** these are office A's only. Office B keeps section 9's.
- **Colours and names:** from this section's tables, and from `Config/Interiors` once Interior Design writes it.
- **The floor plan sheet:** Residential's list of rooms for the flat exists now (`src/shared/Config/HomePlans.luau`, and a copy beside the builder in the kit, `HomePlans.PLANS.AP1`, 2026-12-27). The sheet is drawn straight from it, so it always matches the flat and the phone's plan:
  - **Which way up:** as seen from the courtyard, from above. The block's west end is on the left, the back of the flat at the top, the balcony along the bottom. In the list's terms, a point (x, z) is at lx = x + 18.5 and lz = 18.5 − z.
  - **Where on the sheet** (as fractions of its 1.6 × 0.9, from its top left): s = 0.80 / 42.68 of the sheet's height per stud. A point is at across (0.05 + lx × s) / 1.6 and down (0.05 + (37 − lz) × s) / 0.9. The flat and its balcony fill the left half; the right half is for the lettering.
  - **The walls draw themselves:**
    - the flat's outline (lx 0–37, lz 0–37) is one frame in the dark ink (40, 44, 38);
    - each room's floor rectangles go over it in the floor colour (237, 224, 205), from each room's `Floor` surface `rects`, the hall's doorways included.
    - What's left showing is exactly the walls, 1.0 outside and 0.4 inside, with the doorways open.
  - **Over that:**
    - each window as a pale blue strip (190, 214, 230) through the outside wall, from the rooms' `windows`;
    - the kitchen run and the bath as blocks in the worktop colour (214, 210, 202), from the `Kitchen` and `Bath` set places;
    - the balcony (its room's `rects`) in pale gray (226, 226, 222) with a thin ink edge.
  - **Room names in capitals, ink:** LIVING (lx 1–23, lz 1–15.6), KITCHEN (lx 26–32, lz 4–14), DINING (lx 23.6–36, lz 21.4–36), BEDROOM, BATH, HALL, BALCONY. Each is centred in its rectangle and about 0.035 high.
  - **On the right half, centred, ink:** "LINDEN COURT APARTMENTS" (0.05 high), "1-BEDROOM CONDO" (0.04), "LAKEWALK REALTY" (0.03, Lakewalk blue 63, 111, 143). Julie's word on the phone is "condo".
  - **What it costs:** about 25 frames and 10 labels in one SurfaceGui, the ninth.
- **The two sitters:** Gameplay seats Mr. Lockwood and Ms. Costa. The chairs stay walk-through, and the key's handing over is Gameplay's.
- **How much is added:** about 55 parts (about 700 triangles), two small frames (60 triangles each), and nine SurfaceGuis: the two plates, the directory, the three look boards' names, the two wall boards' names and the floor plan.
- **Lettering:** every line stays 50 characters or fewer. Nothing collides, and nothing new lights.
- **Questions:** Interior Design answers questions on places.

### Built on disk (World, 2026-12-27)

`tools/westbridge-build/OfficePark.luau` builds them in office A only (`LAKEWALK = { A = true }`).
Office B keeps section 9's.

- **Where they go:**
  - `Ground.Lakewalk` holds the directory;
  - `Upper.Lakewalk` holds `Lockwood` and `Costa`;
  - both are in `FurnitureA`. A full build of office A's furniture makes them too.
- **Into the built office:** `OP.lakewalk()` puts them in with no rebuild, as `OP.fernway()` does for
  office B.
  - It replaces an earlier run's Lakewalk models.
  - It leaves alone one that carries a tag, and says so.
  - It slides the two sitters' chairs and computers, each only from its old place.
  - Nothing else is touched or taken out.
- **How much:**
  - 56 parts: 1 downstairs and 55 upstairs;
  - eleven SurfaceGuis (each name plate's two lines are two), the floor plan's with 23 frames and 10
    names;
  - no lights. Nothing collides or casts a shadow.
- **Made from:** parts in Roblox's own materials, and the two frames with Julie's pictures already
  in the place. Nothing is new and nothing is uploaded.
- **The colours:** from this section's tables (`PAINTS`, `FLOOR_SAMPLES` and `LOOKS` in the builder).
  They match `Config/Interiors` exactly. The builder keeps its own copy, because `Config/Interiors`
  isn't in Studio yet.
  - A test builds the rooms outside Studio.
  - It reads the tables here and `Config/Interiors`. It checks every swatch on the three kinds of board
    against both, under its own name and in the board's reading order, as a player sees it.
- **The floor plan** (2026-12-27, from Interior Design's lines above): drawn when the builder runs from
  `HomePlans.PLANS.AP1`, beside the builder, so it changes with the flat.
  - Every frame's edges are on whole pixels of the sheet (400 a stud), so two floors that meet share an
    edge and no seam shows.
  - The test checks it has the outline, every room's floor, every window, the kitchen run, the bath,
    the balcony and the ten names, all on the sheet's left half, with the floors inside the walls.
  - At the Studio turn, `HomePlans` has to be beside the builder in the kit. Without it, the sheet is
    left out with a warning and nothing else changes.
  - A preview drawn from the same frames: `captures/lakewalk-office-a-2026-12-27/floor-plan-preview.svg`
    (not committed).
- **Small choices made in building:**
  - the moved screen's foot reaches v 9.46 in Studio (u c − 1.96 to c − 1.26 × v 8.91 to 9.46, 0.08
    high), not v 9.0 as drawn above. So:
    - the look boards are 1.4 × 0.9, not 1.0, at v 9.48 to 10.38: the room between the foot and the
      desk's edge (10.4). Their samples are 0.6 × 0.3, and everything on them keeps its proportions.
      At 1.0 deep, the foot stood on Modern Comfort's name (found in Studio, 2026-12-27);
    - the photos stand at v 9.67 to 9.88, and their struts reach back to v 9.47, just clear of it;
    - a test checks that nothing on either desk touches the foot;
  - the fob is a 0.2 × 0.12 square with a square turned on its corner for the roof, beside a steel
    ring 0.12 across;
  - each look board is 0.05 thick with its samples 0.01 on it, 0.06 in all;
  - the names under the swatches are all one size, and so are the three look boards' names (26 pixels
    at most).
- **Smooth paint (Julie's yes, 2026-12-27):** the paint board's 12 chips and the look boards' walls are
  SmoothPlastic, as `Config/Interiors`' `PAINT_MATERIAL`, in the same colours. Plaster read as blotchy
  concrete. Version 145 still has Plaster boards. Since 2026-12-27 night they are smooth in Studio's
  Edit (World's turn after Interior Design brought `Interiors` in), not saved yet.
- **Warm White:** its chip (242, 238, 230) on the white board (248, 247, 243) reads in Studio, with its
  own edge and its name beneath. Nothing changed.
- **The fabric samples:** Roblox's Fabric weave makes them look darker than their colour from a few
  studs away. A sofa in Fabric looks the same, so the board is honest.
- **In Studio (2026-12-27; saved in version 144, live in 145):** in version 142's Edit after `OP.lakewalk()`.
  - What it built: 1 and 55 parts, the four slides, nothing else moved or removed.
  - Both chairs are empty.
  - `HomePlans` is beside the builder in `ServerStorage.WestbridgeKit`.
  - Pictures: `captures/lakewalk-office-a-2026-12-27/` (not committed).
