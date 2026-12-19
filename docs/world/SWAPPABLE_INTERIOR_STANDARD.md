# Swappable interiors: the technical standard

**State:** agreed by Residential Development and Interior Design, 2026-12-19. Residential is
building the townhome shell to section 2. No interior is built yet. Julie's decisions on it are in
section 7.

**Written for:** Residential Development and Interior Design, who agree it before any interior is
built (Julie's split of 2026-12-19, roadmap section 0). It covers every Westbridge and Brookhaven
home, and the studio when it gets a Design Kit.

**Read with:** [WESTBRIDGE_RESIDENTIAL_PLAN.md](WESTBRIDGE_RESIDENTIAL_PLAN.md) (the homes, floor
plans and section 4's first version of this standard), the roadmap's "Premium Home Design Kits",
[HOME_CATALOG.md](../gameplay/HOME_CATALOG.md) (the 36 furniture pieces) and
`src/shared/Config/Lifestyle.luau` (the studio's spots, which this standard extends).

## The idea

A home has three layers:

| Layer | What it is | Who | Where it exists |
|---|---|---|---|
| **The shell** | Outside walls, roof, floors, partition walls, stairs, doors, windows, the blinds | Residential | The shared world: everyone sees it |
| **The frame** | Where everything inside goes: the rooms, their surfaces, light points, kitchen and bathroom places, window places, furniture spots and decoration places | Residential (the positions) | Data only, in `Config/HomePlans` |
| **The interior** | What fills the frame: wall and floor finishes, kitchens, bathrooms, lights, window treatments, furniture, decorations | Interior Design | **Drawn on the owner's screen only** |

The interior is drawn the way the studio's furniture is drawn today (`HomeController`): on the
owner's own screen, with no collision, never in the shared world. That gives three things at once:
- **Private:** nobody else sees inside. From the street, other players see the shell's blinds.
- **Cheap:** the shared world carries 35 shells, not 35 interiors. Each player's screen draws one
  interior, their own, and only while they're near it.
- **Swappable:** a Design Kit or a package only ever fills the frame. It can't touch the shell, so
  it can't change the outside or the floor plan.

It also works whatever the housing plan decides: two players who live at the same address on one
server each see their own interior, as two players in the studio see their own furniture today.

## 1. Who owns what

| Residential | Interior Design | Others (proposed; Executive Development assigns) |
|---|---|---|
| The shell and its names and tags (section 2) | `Config/Interiors`: finishes, sets, light fittings, window treatments, packages and kits | **Gameplay:** the save fields and their migration (section 3), and the kit receipts (Marketing's F1) |
| `Config/HomePlans`: rooms, surfaces, light points, set places, windows, spots, decoration places, kept-clear areas | Kit and package furniture and decorations (props in `Config/Props`) | **Department 12:** the Home app's screens (rooms, paint and floors, Design Collections with a preview) |
| Addresses and home ids | The code that draws the interior (`InteriorController`, `Util/InteriorRecord`) and its Lune tests | **Fashion & Lifestyle:** the agreed edit that adds `kind`, `room` and `storey` to a spot in `Config/Lifestyle` |
| Keeping the frame inside each home's measured budget | Keeping each interior inside the budget (section 4) | |

## 2. Names and tags

### Positions

Every position is in studs, measured from the storey's floor part, as the studio's are today:
x across the home, z front to back, **+z towards the front wall** (the street side), y up from the
floor's top. Seen from the street, −x is the left wall and +x the right.

Each storey's floor part (`Floor0`, `Floor1`, `Floor2`) is **one invisible reference part**. It
covers the whole footprint and is centred on it, with its top at the floor. It has no collision,
queries or touch. The visible floor is separate shell parts, since the upper floors have the stair
well. So every storey of a home shares one frame, and `HomeController`'s measuring (the part's
CFrame, top = Size.Y / 2) works unchanged. A position in Residential's plan pictures (lx across from
the front-left corner, lz back from the front wall's outer face) converts as
**x = lx − width / 2, z = depth / 2 − lz**. For TH-1 (19 × 30) that's x = lx − 9.5, z = 15 − lz.

**What the interior draws on** (TH-1; the other plans follow when Residential refines them):
- the outside walls' inner faces are a plaster lining, 1.0 in from the outer faces (brick 0.5,
  lining 0.5);
- partitions are 0.4 thick (the WC wall 0.2);
- ceilings are the slabs' undersides, 0.6 below the next floor's top;
- storeys are 11 apart, so rooms are 10.4 clear from floor to ceiling.

**Mirrored homes** (small homes on the other side of their driveway) use the same plan with x
turned to −x, and faceX to −faceX. Boxes mirror exactly. A mesh piece is turned, not mirrored, so
any piece that isn't symmetrical needs a mirrored copy, named with an `M` on the end.

### In the shell (shared world, built by Residential)

| What | Name | Tag | Attributes |
|---|---|---|---|
| The home | its home id, e.g. `LindenCourt01`, `WillowCrescent7`, `LindenApartmentsA3` | `Home` | `HomeId`, `Plan` (`TH1`, `SH1`, `AP1`, `AP2`), `Mirrored`, `Address` (e.g. `1 Linden Court`) |
| Each storey's floor | `Floor0` (ground), `Floor1`, `Floor2`, in a `Floors` model | `HomeFloor` | `Storey` |
| Each window's blind | `Blind.<Room>.Window<n>`, e.g. `Blind.Living.Window1` | `HomeBlind` | `Room`, `Window` |
| The front door | `Door.Front` | `HomeDoor` | |
| A back door (TH-1's, to its terrace) | `Door.Back` | | |

Every townhome has `Mirrored` false: the south row is turned round, not mirrored. Both outside
doors stay shut until buying exists. Room doors are open frames.

- The `Floors` model streams as **PersistentPerPlayer**, and the server keeps it loaded for the
  home's owner, so the owner's screen always has the floors it measures from.
- Partition walls are plain structure and collide. Nothing inside paints them: the interior covers
  them with its own surfaces.
- The owner's screen hides its own home's blinds while it draws the interior, so the owner sees in
  and out. Everyone else always sees the blinds.
- Home ids never change once anyone has lived in the home (they're save keys, like item ids).

### In the frame (`Config/HomePlans`, by Residential)

A slot's full name is `<Room>.<Slot>`, e.g. `Kitchen.CeilingLight1`, `Bedroom2.Bed`.

| What | Room or slot name | Examples |
|---|---|---|
| Plan | `TH1`, `SH1`, `AP1`, `AP2`, `Studio` | |
| Room | its plain use | `Living`, `Kitchen`, `Dining`, `Hall`, `Landing`, `Bedroom1`–`Bedroom3`, `Bathroom`, `EnSuite`, `WC`, `Study`, `Den`, `Dressing`, `Laundry`, `Balcony`. `Bedroom1` is the main bedroom. An open-plan room takes its main use and lists the others (`Living` with uses Living, Kitchen, Dining) |
| Surface | `Wall<Side>[n]`, `Floor`, `Ceiling`, `Tiles<Side>`, `Splashback` | `WallFront`, `WallBack2` (a second face on the back), `TilesLeft` |
| Light point | `CeilingLight<n>`, `Pendant<n>`, `WallLight<n>` | `CeilingLight1` |
| Set place (fixed fittings) | `Kitchen` (the run), `Fridge`, `Toilet`, `Basin`, `Bath`, `Shower`, `Laundry` (with a closet's doors) | `Bathroom.Shower` |
| Window | `Window<n>` | `Living.Window1` |
| Furniture spot | `<Kind>[n]` | `Sofa`, `Bed`, `SideTable2` |
| Decoration place | `Picture<n>` (a wall), `Tabletop<n>` | `Living.Picture1` |

Each entry carries what it needs and nothing more:
- **room:** id, storey, uses, its rectangle, ceiling height;
- **surface:** id, group (`Walls`, `Floor`, `Ceiling`, `Tiles`, `Splashback`), which way it faces,
  and its rectangles, already cut round the doors and windows (a wall with one window is up to four
  rectangles);
- **light point:** id, kind, x, y, z;
- **set place, spot:** id, kind, x, z, w, d, faceX, faceZ (the studio's spot fields), plus height
  for a set;
- **window:** id, x, z, width, sill and head heights, facing;
- **decoration place:** the studio's fields (id, kind, x, z, height, faceX, faceZ);
- **kept clear:** a rectangle inside every door (at least 4 × 4, or the room's whole width where it's
  narrower, as in TH-1's WC: 3.6 × 4) and the walkways (at least 3 wide;
  2 beside a bed). No spot or set overlaps one. Furniture never collides, so nobody can get stuck.
  These are for the look of the room and for the camera.

A spot's **kind** is what furniture matches: any sofa goes in any `Sofa` spot. The studio's spots
keep their ids (`Sofa`, `TV`, `Bed`…, room `Studio`); their kind is their id, so no saved layout
changes.

### In the interior (drawn on the owner's screen, by Interior Design)

A local folder, `Workspace.MyInterior`, never sent to anyone, holds one folder per room. Every part
in it is anchored, with collision, touch and queries off, so jobs, raycasts and movement never see
it.

| What | Name | Tag | Attributes |
|---|---|---|---|
| Surface (a thin part over the structure, 0.02 off it) | the surface id | `InteriorSurface` | `Room`, `Group`, `Finish` |
| Set (kitchen run, shower…) | the set place's id | `InteriorSet` | `Room`, `Kind`, `Choice` |
| Light fitting and its light | the light point's id | `InteriorLight` | `Room`, `Choice` |
| Window treatment | the window's id | `InteriorWindow` | `Room`, `Choice` |
| Furniture | the item id | `InteriorFurniture` | `Room`, `Spot` |
| Decoration | the item id | `InteriorDecor` | `Room`, `Place` |

The interior is drawn when its owner comes within about 60 studs of the home, and cleared beyond
about 90, so it costs nothing while they're elsewhere.

### Attributes: 50 characters at most

Roblox refuses any attribute string over 50 characters, on every instance: SetAttribute throws,
and saved strings over 50 are removed when the place loads (Fashion found this, 2026-12-19). So,
in the shell and in the interior:
- every attribute string is **50 characters or fewer**: ids, names, addresses, finishes, choices;
- ids are kept shorter still, so a full name (`<Room>.<Slot>`) or a save key always fits: a home id
  at most 24, a kit, package, finish or piece id at most 32;
- **no lists or descriptions in attributes:** a room's uses, a kit's contents, the "look" text and
  anything else long stays in `Config/HomePlans`, `Config/Interiors` or the docs, and an attribute
  only names the entry.

The Lune checks (section 6) test every id and every attribute the builder or the interior writes.

## 3. Packages and kits: stored, applied and saved

### Stored

- **Finishes** (`Config/Interiors`): a name, a Roblox material and a colour. Paint is Plaster,
  flooring WoodPlanks, Carpet or CeramicTiles, and so on. Roblox's own materials look real and need
  **no uploads**. A finish with its own texture (a wallpaper pattern, say) is an upload, made in a
  claimed Studio turn once this standard is agreed.
- **Sets, light fittings, window treatments, kit furniture and decorations** are props in
  `Config/Props`, kept on the server and sent to a player's screen only when needed, exactly like
  today's furniture.
- **Kitchens are modular:** 3-wide units (sink, hob, tall fridge, plain, corner) laid along the
  kitchen place, with a filler at the end. One set of modules fits every plan's kitchen, mirrors
  without a mirrored copy, and keeps the number of separate meshes down.
- **A package** is a whole interior for one plan: a finish for each surface group (with any room's
  own changes), a choice for every set place, light point and window, and, for a kit, a piece for
  every spot and decoration place.
  - **The standard package** comes free with every home of its plan: plain walls and floors, a
    kitchen, a bathroom, laundry, lights and blinds. No furniture: the player's own furniture moves
    in with them.
  - **Cash packages:** finish sets (for example warm neutral walls with oak floors), if Julie wants
    them (decision 5).
  - **A Premium Home Design Kit** is the same shape with a Robux price and every spot filled. A kit
    is made for one plan, so a TH-1 kit fits all 16 townhomes, and an SH-1 kit fits every small
    home, mirrored or not.

### Applied

1. The player picks a package or a kit in the Home app. Before buying, they can preview a kit in
   their own home, on their screen only, as Shopping previews furniture today.
2. The server checks it: the player owns it, and it's made for this home's plan.
3. The server writes the home's record (below) and sends it to the player's screen.
4. The screen draws it. The shell is never touched.

Switching between owned kits, or back, is free and as often as the player likes.

### Saved (a proposal for Gameplay, who owns the save)

Kept per player and per home, keyed by home id, so it carries across servers. Only the server reads
and writes it; the client gets its own.

```
Homes = {
  Current = "Studio1A",                                   -- today
  Layouts = { [homeId] = { Spots = {...}, Decor = {...} } }, -- today: what stands in each spot
  Interiors = { [homeId] = {                              -- new
    Look = "TH1Standard",                                 -- the package or kit applied
    Changes = { ["Living.Walls"] = "PaintSage" },         -- the player's own choices since
  } },
  Kits = { [kitId] = { boughtAt, price, currency } },     -- new: owned for good
  KitReceipts = { ... },                                  -- new: never granted twice (as Wallpapers)
  Previous = { [homeId] = { Interior = ..., Layout = ... } }, -- new: "Back to my own design"
}
```

- **Buying a kit** records it once in `Kits`. Its furniture and decorations are owned with it and
  never sold alone; they can stand in any home the player owns.
- **Applying a kit** sets `Look` to the kit, clears `Changes`, and puts the kit's pieces in the
  spots. The design it replaced goes into `Previous`, so one tap brings it back. The pieces it moved
  aside stay owned, in storage.
- **Moving home:** furniture goes to the spot of the same kind in the new home, main rooms first
  (`Living` before `Den`, `Bedroom1` before the others), as `HomeLayout.carry` already does for
  decorations. What doesn't fit stays owned, in storage.
- **Several saved designs per home** (Marketing's Designer Plus) can grow out of `Previous` later.
- **Home visits** (a later feature) need no change: the server sends the host's record to the
  visitor's screen, which draws it the same way.
- These are new save fields, so they need Gameplay's migration step and version bump, and under
  Julie's rule nothing with the new save format is published until it's verified and she approves.
- A home's record is small (a TH-1 with every room changed is about 3 KB).

## 4. The budget

The shared world carries only the shells, which Residential measures. The interior is extra on one
screen only, the owner's, and only near the home. So it doesn't multiply by 35, but it does add to
whatever the owner sees through the windows.

**Per room** (most parts are single meshes, like today's furniture):

| | Bedroom, study, den | Living, or open-plan living and kitchen | Kitchen | Bathroom, en-suite, WC | Hall, landing |
|---|---|---|---|---|---|
| Surfaces | 16 | 24 | 20 | 16 | 12 |
| Furniture and decorations | 12 | 18 | 6 | 4 | 4 |
| Sets | — | 24 (its kitchen) | 24 | 12 | — |
| Window treatments | 2 parts a window | 2 a window | 2 a window | 2 a window | 2 a window |
| Light fittings and lights | 2 | 3 | 2 | 1 | 1 |
| **Parts in all, at most** | **45** | **80** | **60** | **40** | **20** |

**Per home, with the fullest kit:**

| Plan | Parts | Lights | Triangles | Separate meshes |
|---|---|---|---|---|
| Studio (what a kit adds) | 120 | 6 | 80,000 | 25 |
| AP-1, AP-2 | 300 | 12 | 150,000 | 45 |
| SH-1 | 450 | 18 | 220,000 | 60 |
| TH-1 | 500 | 20 | 220,000 | 60 |

- **Lights:** none casts a shadow. A lamp's own light counts. Trees keep their shadows, as always.
- **Each piece:** at most 10,000 triangles for the big ones (bed, sofa, bath), 4,000 for the rest.
  Textures 1024 for the big pieces, 512 for the rest. A repeated piece is the same mesh.
- **These numbers are a starting point, confirmed by measuring.** The first interior built is the
  standard package in one townhome, measured as Residential measures the shells (parts, triangles,
  draw calls, memory, lights, the phone). Then the small home, then the apartment, then the fullest
  kit, before any kit is sold.
- **The rule that decides:** a view inside a home must read no more than the busiest outdoor view
  Residential measures for that home type. If one does, the interior is cut down, never the shell,
  the town or the trees' shadows.

## 5. Which furniture fits which rooms

TH-1, SH-1 and the flats are Residential's refined plans (2026-12-19), not yet built in Studio;
the sizes are measured again once each shell is built. The 36 pieces are at the studio's sizes (HOME_CATALOG.md). "Fits" means at full size,
in a spot, with the door areas and walkways kept clear. A rug may lie under other furniture, as the
studio's does.

✓ fits · ~ fits only tightly, or with the change noted · ✗ doesn't fit · — not that kind of room

| Room (size) | Sofa | TV | Coffee table | Armchair | Side table, floor lamp | Bookshelf | Dining for two | Double bed | Rug |
|---|---|---|---|---|---|---|---|---|---|
| **TH-1** Living (17 × 11) | ✓ | ✓ | ✓ a | ✗ a | ✓ | ✓ | — | — | ~ 0.95 size |
| TH-1 Kitchen, with dining (17 × 8.8) | — | — | — | — | — | — | ✓ b | — | — |
| TH-1 Bedroom1, Bedroom2 (17 × 11) | — | — | — | ✓ c | ✓ | ✓ c | — | ✓ c | ~ |
| TH-1 Bedroom3, with study (17 × 8.8) | — | — | — | ✓ | ✓ | ✓ | — | ✗ d | ~ |
| **SH-1** Living, kitchen and dining (11 × 22) | ✓ | ✓ | ✗ e | ✗ e | ✓ | ✗ e | ✓ | — | ~ 0.95 size |
| SH-1 Bedroom 1 (11 × 13) | — | — | — | ✓ | ✓ | ✓ | — | ✓ f | ~ |
| SH-1 Den, Bedroom 2 (11 × 13) | ~ g | ~ g | ✓ | ~ h | ✓ | ✓ | — | ~ h | ~ |
| SH-1 Study, with a bed (11 × 8.6) | — | — | — | ✓ | ✓ | ✓ | — | ✗ d | ~ |
| **AP-1, AP-2** Living, kitchen, dining (35 × 14.6, 34 × 15.6) | ✓ i | ✓ i | ✓ | ✓ | ✓ | ✓ | ✓ | — | ✓ |
| AP Bedroom1 (13 × 20, 13 × 24) | — | — | — | ✓ | ✓ | ✓ | — | ✓ j | ✓ |
| AP Bedroom2 (13 × 14.2, 12 × 18.2) | — | — | — | ✓ | ✓ | ✓ | — | ✓ j | ✓ |
| **Studio** (26 × 33) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |

- **a.** TH-1's sofa stands under the front window, facing the TV on the stair partition. The sofa,
  coffee table and TV then take 10 of the room's 11 (the pieces are at most 5.0, 3.0 and 2.0
  deep). A side table or floor lamp goes at the sofa's left end, and the bookshelf on the left wall
  beside the walk from the front door to the hall. There's no room for the armchair.
- **b.** TH-1's table for two goes at the kitchen's right end, by the stair partition (lx 12.6–17.6,
  lz 20.7–24.9). That keeps it clear of the back door's area. The way from the hall to the back
  door passes 4.0 clear between the run's end and the table. Along the kitchen run it would leave
  too little room: the catalog's tables are 3.1 to 3.8 deep with their chairs.
- **c.** The bed lies along the room with its headboard on the party wall, leaving 2.5 beside it.
  The corner by the window then takes the armchair or the bookshelf, not both.
- **d.** An 8.6- or 8.8-deep room takes the double bed (8.2 wide) only wall to wall, with no way
  round it. A **single bed** (about 5.5 × 11.5, a new piece) fits.
- **e.** SH-1's open-plan room has one way in, a door from the entrance hall at its front. The sofa
  stands on the left wall, facing the TV on the hall wall beyond that door's area. The way to the
  kitchen and the back door runs between them, 3.3 clear. A coffee table would close it: the sofa,
  table and TV take 10 of the room's 11. So there's no coffee table or armchair spot. The dining
  table stands against the left wall, between the sofa and the kitchen run, 3.0 from the fridge
  (point 16). The TV and the fridge take the hall wall, so the bookshelf goes in the Den or a
  bedroom.
- **f.** SH-1 Bedroom 1's bed has its headboard on the back partition, which is solid now that the
  dressing room has joined the bathroom. It stands against the left wall, with 2.5 to walk at the
  right, where the landing door opens (point 11).
- **g.** The Den as a sitting room: the sofa under the front window faces a TV on the back
  partition.
- **h.** In the Den or Bedroom 2, the double bed lies along the room with its headboard on the back
  partition, 2.5 or more from the door wall. The door opens onto that walk beside the bed
  (point 11). An armchair fits only without the bed.
- **i.** The flats' living room has a front of windows and the balcony door, and a window in the end
  wall. So the TV goes on the back partition, which is solid from the end wall to x 24. The sofa
  stands under Window1, facing it, with the balcony door's area kept clear (point 14). A sofa
  facing the balcony would leave the TV no wall. The dining table stands near the kitchen, with
  the way from the hall to the balcony between them.
- **j.** Bedroom1's headboard is on the back wall, with 4.3 to walk on the window side. Bedroom2's
  is on the hall wall, and its door opens onto the 4.3 walk beside it (3.3 in AP-2). No bed has a
  window behind its headboard.
- **The kitchens:** TH-1's run (lx 1–8.6) and SH-1's (lx 1–7.4), each under its back window, hold
  two 3-wide units and a filler: the sink and the hob. So the tall fridge needs its own set place,
  `Kitchen.Fridge`:
  - TH-1: on the stair partition opposite the run (lx 8–11, lz 20.2–23.2), keeping a 2.6 aisle and
    the way to the back door;
  - SH-1: on the hall wall (lx 9–12, lz 14–17), clear of the TV and the back door's area.
  - The flats' run, along the wall to the core (13 long), holds four units and a filler, the
    fridge among them. It's 3.2 deep (x 32.8–36; 31.8–35 in AP-2).
- **The flats' laundry closet** (4.0 × 4.2 clear, a cased opening 3.0 wide with no door) takes a
  stacked washer and dryer in a `Laundry.Laundry` set place 3.2 deep at its back (z 22.8–26;
  23.8–27 in AP-2). The closet doors come with the laundry set, so a kit can style them.
- **Balconies and A1's terrace** can take a spot or two (a bistro set, planters). They're drawn
  only on the owner's screen, like the rest of the interior, so other players see the balcony
  empty.
- **Bathrooms:** a full bath is 8.5 long. Interior Design makes the baths 3.6 wide.
  - TH-1's bathroom (17 × 8.8, with the laundry) takes one along the back wall, and so does SH-1's
    bath and laundry room (11 × 8.6).
  - The flats' L-shaped bathroom (8.2 × 9.6, or 8.2 × 13.6 in AP-2) takes one along its left wall.
  - SH-1's upstairs bathroom (11 × 8.6, with what was the dressing room, its door on the landing
    side) takes one along the end wall, with room for a shower.
  - TH-1's WC under the stair (5.3 × 3.6, a 3.0 door, 7.2 to 8.6 high) takes a toilet and a small
    basin. TH-1 has no en-suite now (below).
- **Not in the catalog yet** (needed for homes with more rooms): single bed, nightstand, chest of
  drawers, wardrobe, desk and chair (the studio's desk is part of the map), dining table for four,
  bar stools, the kitchen modules, bathroom and laundry sets, window treatments and light fittings.
  They're Interior Design's to make now that this standard is agreed, as uploads in claimed Studio
  turns, each collection approved by Julie.
- **Heights:** the bookshelf is 8.6 high and the floor lamp 7.2, so ceilings need 9.5 clear. TH-1's
  rooms are 10.4 clear; SH-1's are 9.7 downstairs and 10.2 upstairs; the flats' are 11.0.

### Findings, and Residential's answers (agreed 2026-12-19)

Julie approved the floor plans with "rooms that fit the existing furniture". Interior Design
measured the plan's data (`tools/westbridge-plan/residential.luau`) and Residential answered:
- **TH-1, refined:** the approved stair box couldn't hold a real stair. Each storey is 11, which
  takes a U-stair about 13 long. So the stair now runs across the middle of the house: two flights
  each 3.6 wide (3.0 between the handrails). The front rooms are 17 × 11 and the back rooms
  17 × 8.8. TH-1 keeps three bedrooms (Bedroom3 for a single bed), a bathroom with laundry, a WC
  under the stair and a back door to a terrace. **It loses the en-suite.** At 19 × 32 it would get
  the en-suite back; Residential puts that to Julie with the measured townhome.
1. **Beds:** TH-1's front bedrooms take the double bed with 2.5 beside it, and Bedroom3 takes the
   single bed. SH-1's Den and Bedroom 2 are now 11 wide, as asked (below).
2. **TH-1's kitchen run** goes along the back wall from lx 1 to 8.6, the sink under the window,
   well short of the back door (lx 12.1–15.7). The fridge's place is in the TH-1 kitchen note above.
3. **Kitchen runs are 3.2 deep.** TH-1's kitchen window sill is 3.8 above the floor, so the run fits
   under it.
4. **Dining:** in the `Config/HomePlans` data, at the places in note b. The run's aisle is 2.5 or
   more along its whole length.
5. **TH-1's living room:** the TV is on the stair partition, clear of the front door's area, and the
   sofa spot is 10.6 long, under the front window (note a).
6. **Every bed spot starts at a wall.**
7. **The flats' laundry closet** is at least 3.5 × 3.5 clear.
8. **Every spot has a facing, a room and a storey.**

- **SH-1, refined (2026-12-19):** the approved 5-wide hall couldn't hold a real stair, so the hall
  is 8 wide in the middle and every side room is 11 wide. Downstairs, living, kitchen and dining are
  one room (11 × 22), beside the Den (11 × 13) and a bath and laundry room (11 × 8.6). Upstairs are
  Bedroom 1 (11 × 13), a bathroom (11 × 8.6), Bedroom 2 (11 × 13) and a study (11 × 8.6). The
  storey is 10.4. Room doors are 3.0 wide. Mirrored homes are the same plan, flipped left to
  right.
- **The flats, refined (2026-12-19):** the front door opens into a hall that is open to the
  kitchen at one end. Off the hall are Bedroom1 (13 × 20; 13 × 24 in AP-2), a laundry closet
  (4.0 × 4.2), an L-shaped bathroom and Bedroom2 (13 × 14.2; 12 × 18.2). The living room is
  35 × 14.6 (34 × 15.6), and its balcony door is Window2, with its own blind. Ceilings are 11.0
  clear. The east flats are mirrored.

Residential answered these too:

9. **SH-1 Bedroom 1's double bed:** the bed covered the dressing room's door, so the dressing room
   joins the upstairs bathroom (now 11 × 8.6) and the bedroom's back partition takes the headboard
   (note f). Residential puts the lost dressing room to Julie.
10. **SH-1's fridge:** a `Kitchen.Fridge` set place on the hall wall (the kitchens note above).
11. **Door areas beside a bed:** where a door opens onto the walk beside a bed, that walk (at least
    2.5) serves as the door's clear area instead of 4 × 4. Furniture never collides, so this is
    only about looks.
12. **The flats' kitchen run** is 3.2 deep, 3.8 from the dining table.
13. **The flats' laundry closet** has no door of its own; the laundry set brings the closet doors.
    Its set place is 3.2 deep, for a real washer.
14. **The flats' living room:** the sofa under Window1, facing the TV on the back partition
    (note i), with a coffee table between them.

**Open, for Residential (the spots in its plan data):**

15. **Spots smaller than the pieces.** In TH-1, SH-1 and the flats the sofa spot is 3.6 deep, the
    TV spot 5.4 long (SH-1's 7 × 1.6) and the coffee table's 4 × 2.8. The catalog's pieces need the
    studio's spot sizes: sofa 5.2 × 10.6, TV 2.1 × 8, coffee table 3 × 5. For example, in TH-1 the
    sofa at lz 1.2–6.4, the table at lz 6.6–9.6 and the TV at lx 8.7–16.7, lz 9.8–11.9; in the
    flats, the same depths from the front wall, with the TV 8 long on the back partition.
16. **SH-1's living room:** the TV spot (lz 3–10) reaches across the hall door (lz 1.3–4.3), so it
    moves beyond the door's area (lz 4.8–12.8). The coffee-table spot goes (note e). The dining
    table is 1.4 from the fridge, on the way to the back door; against the left wall (lx 1–6,
    lz 13.2–17) it's 3.0 from the fridge and 2.8 from the run, with the sofa at lz 2.2–12.8.
17. **SH-1's bed spots** (the Den, Bedroom 1, Bedroom 2) are 8.7 wide, leaving 2.3 where the door
    opens onto the walk; point 11 needs 2.5. An 8.5-wide spot still holds the 8.2-wide bed.

`Config/HomePlans` is Residential's to write, in a claimed Studio turn (it's a `src/` file). It's
written once each plan's first shell is built and measured, so the data and the shell agree, TH-1
first.

## 6. The checks

**On disk (Lune, before anything goes in Studio):**
- every kit and package names only slots that exist in its plan, and fills every set place;
- every piece fits its spot at full size (rugs may be drawn smaller, down to 0.75; nothing else is
  shrunk);
- no spot or set overlaps another, a kept-clear area or a wall (a rug may lie under furniture);
- each plan's fullest kit is inside section 4's counts;
- `Config/HomePlans` and the shell builder agree (the same rooms, windows and storeys);
- no id is longer than section 2 allows, and no attribute string is over 50 characters.

**In Studio (at the end of a turn, never while another session builds):**
- the interior draws inside the shell, with no surface showing through to the outside;
- other players see the blinds; the owner sees in and out;
- walking every room, door, stair and walkway on a phone-sized screen;
- the measurements in section 4.

## 7. Decisions for Julie

Residential has agreed everything else. Interior Design brings these to Julie as one list, through
Executive Development, each with a recommendation:
1. Interiors drawn on the owner's screen only (others see the blinds).
2. A second bed for a second bedroom: bought again, or one purchase covers every bedroom.
3. Walls and floors from Roblox's own materials, with no uploads.
4. A new single bed, in all three collections, for the townhome's third bedroom and the small
   home's study.
5. Cash paint and flooring, per room.
6. What a new home comes with (the standard package, no furniture).
7. Kits: one plan each, switching free, one earlier design kept.

Residential brings its own: whether the townhome grows to 19 × 32 to get the en-suite back.

## 8. Not in this standard

- Prices, levels, buying, renting and moving (the housing plan).
- Which kits and collections are made, and their prices (Julie approves each).
- Home visits, and several saved designs per home (later features this standard already allows).
- Maplewood's houses: they're customers' homes. The studio keeps today's furniture system; a studio
  kit adds its frame to `Config/HomePlans` without changing the map.
