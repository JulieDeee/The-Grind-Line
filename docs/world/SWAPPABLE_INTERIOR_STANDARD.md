# Swappable interiors: the technical standard

**State:** agreed by Residential Development and Interior Design, 2026-12-19. Julie approved its
seven decisions the same evening (section 7). Residential is building the townhome shell to
section 2. No interior is built yet. Who is seen through a glass-front home is a separate proposal,
[GLASS_FRONT_INTERIORS_PROPOSAL.md](GLASS_FRONT_INTERIORS_PROPOSAL.md), for Julie to decide.
On 2026-12-20 Julie reviewed the townhome and flat prototypes. She asked for blinds or curtains in
the windows, optional outdoor furniture, and wider doors, halls and stairs. Sections 2, 5 and 6
follow her review. The same day she approved the 19 × 32 townhome with its revised clearances and
the detached house at 32 × 26
([APPROVALS_2026-12-20_RESIDENTIAL.md](APPROVALS_2026-12-20_RESIDENTIAL.md)). Her rule for the
interior: "Furniture placement must not compromise the approved circulation routes."
On 2026-12-21 Julie approved four things:
- the room lights and raised blinds for the player inside (section 2);
- four roomy rooms in every home, a master bedroom, living room, kitchen and bathroom;
- "Re-plan them": TH-1 and SH-1 are re-planned for those rooms, and the flats keep their outsides
  (section 5, "Four rooms");
- "floor plans are approved": Residential's re-plans as drawn on its sheets 27, 31 and 32, with
  Interior Design's checked spots (section 5, "The re-plans' spots"). Residential rebuilds the five
  built homes and builds the rest to them.

On 2026-12-23 Julie made the houses' living room and bedroom bigger, with no spare corners, and
approved block B's flats without a dining room (section 5, "Bigger rooms").

**Written for:** Residential Development and Interior Design, who agree it before any interior is
built (Julie's split of 2026-12-19, roadmap section 0). It covers every Westbridge and Cedarbrook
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
| **The interior** | What fills the frame: wall and floor finishes, kitchens, bathrooms, lights, window treatments, furniture, decorations | Interior Design | **Drawn on each screen that may see it**, from its owner's record, never in the shared world |

The interior is drawn the way the studio's furniture is drawn today (`HomeController`): on a
player's own screen, with no collision, never in the shared world. Each screen draws a home's
interior from one owner's record:
- the player's own home, from their own record;
- a home they're visiting as an authorised guest, from the host's record;
- a glass-front home they're near, from the record of the owner shown there (the proposal).

That gives three things at once:
- **Private:** a standard home's inside is seen only by its owner and their guests. From the
  street, everyone else sees the shell's blinds. Homes with floor-to-ceiling windows show their
  owner's real interior to players looking in, never a generic stand-in (Julie, 2026-12-19).
- **Cheap:** the shared world carries 35 shells, not 35 interiors. A screen draws its own interior
  and a host's only while it's near them, plus a lighter version of the nearest glass-front homes.
- **Swappable:** a Design Kit or a package only ever fills the frame. It can't touch the shell, so
  it can't change the outside or the floor plan.

Several players can own the same address, and two of them can be on one server. Each sees their
own interior, as two players in the studio see their own furniture today, and each screen shows
inside a home only the people of the household it draws (the proposal, section 3).

## 1. Who owns what

| Residential | Interior Design | Others (proposed; Executive Development assigns) |
|---|---|---|
| The shell and its names and tags (section 2) | `Config/Interiors`: finishes, sets, light fittings, window treatments, packages and kits | **Gameplay:** the save fields and their migration (section 3), furniture copies, the kit receipts (Marketing's F1), and the server's part of who is shown at a glass front (the proposal) |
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
**x = lx − width / 2, z = depth / 2 − lz**. For TH-1 (19 × 32) that's x = lx − 9.5, z = 16 − lz.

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
| The home | its home id, e.g. `LindenCourt01`, `WillowCrescent7`, `LindenApartmentsA3` | `Home` | `HomeId`, `Plan` (`TH1`, `SH1`, `AP1`, `AP2`), `Mirrored`, `Address` (e.g. `1 Linden Court`), `GlassFront` (true only for a home with floor-to-ceiling windows and no blinds on them) |
| Each storey's floor | `Floor0` (ground), `Floor1`, `Floor2`, in a `Floors` model | `HomeFloor` | `Storey` |
| Each window's blind | `Blind.<Room>.Window<n>`, e.g. `Blind.Living.Window1` | `HomeBlind` | `Room`, `Window` |
| The blind's cassette and bottom bar | `BlindHeadRail.<Room>.Window<n>`, `BlindBottomBar.<Room>.Window<n>` | `HomeBlindRail` | `Room`, `Window` |
| Each room's ceiling light, until the interior (approved 2026-12-21) | `Light.<Room>.CeilingLight<n>`, its light inside, off | `HomeLight` | `Room`, `Point` |
| The front door | `Door.Front` | `HomeDoor` | |
| A back door (TH-1's, to its terrace) | `Door.Back` | | |

Every townhome has `Mirrored` false: the south row is turned round, not mirrored. Both outside
doors stay shut until buying exists. Room doors are open frames.

- The `Floors` model streams as **PersistentPerPlayer**, and the server keeps it loaded for each
  player whose screen draws the home (its owners, their guests, and passers-by near a glass
  front), so those screens always have the floors they measure from.
- Partition walls are plain structure and collide. Nothing inside paints them: the interior covers
  them with its own surfaces.
- A screen that draws a home's interior hides that home's blinds (each `HomeBlind` cloth and its
  `HomeBlindRail` cassette and bar), so its owner and their guests see in and out. Everyone else
  sees the blinds. A glass-front home's windows have no blinds; it has
  curtains for when nobody is shown (the proposal).
- **The shell's blind is one layer per window, never a blind and a curtain** (Julie's review,
  2026-12-20). It reads as a real fabric roller blind: a head rail and a bottom bar, fully drawn,
  so nothing of the room shows. Its cloth is one of four neutrals (cream, linen grey, oatmeal,
  off-white), changing from home to home along each row and from flat to flat. Inside, the window
  treatment is the owner's and part of the interior: the
  standard package's blinds (approved), or curtains once Julie approves them in the catalog review
  (section 5). The interior's blinds are drawn raised and the curtains open, so the owner and their
  guests see out.
- **Until the interior is built: open blinds and room lights for the player inside.** Approved by
  Julie on 2026-12-21. She had walked the homes on version 111 and said "the homes are pretty dark
  inside", then saw Residential's before-and-after pictures.
  - The screen of a player standing inside a home opens that home's blinds and switches on its
    room lights. It's that screen only: nothing goes to the server or the save, and everyone else
    still sees the blinds drawn and the rooms unlit. They close and go off again when the player
    leaves.
  - This keeps decision 1. Today only the game's owner and listed testers can get in (the test
    entry). Once homes can be bought, the owner and their guests can.
  - The switch is the first job of `InteriorController` (Interior Design's, section 1), written in
    Interior Design's own claimed Studio turn now that Julie has approved it (slot 12ae, main
    a0844d0, waiting for the next save). It works on the
    homes as they stand and on the re-planned ones, since it finds the blinds and lights by their
    tags (the naming table), not by plan. Residential's pictures show it by day: the game has no
    night. When the interior is built, the same controller hides the blinds and lights its own
    fittings on the screens that draw the interior.
  - **The open blinds read as raised roller blinds:** the cloth hidden, the bottom bar moved up
    under the cassette, the cassette kept.
  - **A blind is never down on the inside player's screen.** The cloth doesn't collide, so the
    camera slides behind it to the glass. A player standing with their back to a window then sees
    nothing but fabric (12ac pictures 23 and 24). Raising it for the player inside ends that.
  - **The room lights** are plain flush ceiling lights in the shell, one at each light point, their
    light off until the player inside switches them on, as the shell's blind stands in for the
    window treatment:
    - one in each room and each hall or landing; two in a room longer than 15 (with the four
      roomy rooms, the living room, kitchen and master bedroom), but one in any bathroom; three in
      the flats' living room. That's about 9 a home, under every plan's budget;
    - a round off-white diffuser about 1.6 across, flush to the ceiling, that glows softly while
      lit;
    - a warm white point light (about RGB 255, 233, 204), no shadow, brightness about 1.2 and range
      14 to 18 by the room's size. Residential tunes these in its pictures, within the light budget
      (section 4), and the rest of the budget is left for lamps;
    - the WC's is the `WC.CeilingLight1` already marked (section 5).
    When the interior is drawn, the standard package's fitting takes the light point and the
    shell's light is hidden, like the blind.
  - **Furniture doesn't light the rooms.** An empty home has to be lit too, so the ceiling lights
    do it. The catalog's side-table lamp and floor lamp give no light today. They gain a small warm
    one in the catalog work, with no shadow, counted in the room's budget. (A prop's light today
    casts a shadow, set in `PropService`; the home lamps' must not.)
  - No change to the game's Lighting, graphics quality or shadows.
- Home ids never change once anyone has lived in the home (they're save keys, like item ids).

### In the frame (`Config/HomePlans`, by Residential)

A slot's full name is `<Room>.<Slot>`, e.g. `Kitchen.CeilingLight1`, `Bedroom2.Bed`.

| What | Room or slot name | Examples |
|---|---|---|
| Plan | `TH1`, `SH1`, `AP1`, `AP2`, `Studio` | |
| Room | its plain use | `Living`, `Kitchen`, `Bedroom1` (the master bedroom), `Bathroom`, `Hall`, `Landing`, `Balcony`, `Terrace`, and the studio's `Studio`. An open-plan room takes its main use and lists the others (`Living` with uses Living, Kitchen). Retired on 2026-12-21 with the four rooms: `Dining`, `Bedroom2`, `Bedroom3`, `EnSuite`, `WC`, `Study`, `Den`, `Dressing`, `Laundry` |
| Surface | `Wall<Side>[n]`, `Floor`, `Ceiling`, `Tiles<Side>`, `Splashback` | `WallFront`, `WallBack2` (a second face on the back), `TilesLeft` |
| Light point | `CeilingLight<n>`, `Pendant<n>`, `WallLight<n>` | `CeilingLight1` |
| Set place (fixed fittings) | `Kitchen` (the run), `Fridge`, `Toilet`, `Basin`, `Bath`, `Shower`, `Laundry` (with a closet's doors) | `Bathroom.Shower` |
| Window | `Window<n>` | `Living.Window1` |
| Furniture spot | `<Kind>[n]` | `Sofa`, `Bed`, `SideTable2` |
| Decoration place | `Picture<n>` (a wall), `Tabletop<n>`, `Planter<n>` (a floor place outside: a planter or the lantern) | `Living.Picture1`, `Terrace.Planter1` |

Each entry carries what it needs and nothing more:
- **room:** id, storey, uses, its rectangle, ceiling height;
- **surface:** id, group (`Walls`, `Floor`, `Ceiling`, `Tiles`, `Splashback`), which way it faces,
  and its rectangles, already cut round the doors and windows (a wall with one window is up to four
  rectangles);
- **light point:** id, kind, x, y, z;
- **set place, spot:** id, kind, x, z, w, d, faceX, faceZ (the studio's spot fields), plus height
  for a set;
- **window:** id, x, z, width, sill and head heights, facing, and `showsInside` (true for a
  floor-to-ceiling window with no blind, whose room passers-by see);
- **decoration place:** the studio's fields (id, kind, x, z, height, faceX, faceZ);
- **kept clear:** a rectangle inside every door, 4 deep and the door's width plus 0.5 on each side
  (4 × 4 for a 3-wide door, 4.5 × 4 for 3.5, 5 × 4 for a 4-wide front door), or the room's whole
  width where it's narrower. A door that opens out needs only 1.8 clear in front of what faces
  it.
  - **A door that opens onto the walk beside a bed** (point 11), sliding or swinging, has that walk
    as its area instead of the 4-deep rectangle. The area runs from the door's wall to the bed's
    spot, at least 2.5 wide, and along the door's width plus 0.5 on each side. The bed's spot ends
    at the area's edge and never reaches into it.
  - Also the walkways: at least 3 wide, 3.5 on the way from one door of a room to another (as
    wide as Julie's widest inside door), and 2 beside a bed where no door opens onto it.
  No spot or set overlaps one. Furniture never collides, so nobody can get stuck. These are for
  the look of the room and for the camera, and the avatar test in section 6 has the last word.
- **The approved circulation routes** (Julie, 2026-12-20: "Furniture placement must not compromise
  the approved circulation routes") are these kept-clear areas and walkways, together with the
  halls, landings and stairs, which have no spots at all. They're the same everywhere:
  - every spot, set place, decoration place and outdoor place in the frame stays clear of them;
  - a player places furniture only in spots, and a kit only fills the same spots, so no player's
    choice and no kit can block a route;
  - a spot is never enlarged into a route to fit a bigger piece. A piece that doesn't fit its spot
    isn't offered for it.

A spot's **kind** is what furniture matches: any sofa goes in any `Sofa` spot. The studio's spots
keep their ids (`Sofa`, `TV`, `Bed`…, room `Studio`); their kind is their id, so no saved layout
changes.

### In the interior (drawn on each screen, by Interior Design)

A local folder, `Workspace.Interiors`, never sent to anyone, holds one folder for each home the
screen draws, named by its home id, with an `Owner` attribute (whose record it is: a user id).
A screen draws at most one interior for each home. Each home's folder holds one folder per room.
Every part in it is anchored, with collision, touch and queries off, so jobs, raycasts and movement
never see it.

| What | Name | Tag | Attributes |
|---|---|---|---|
| Surface (a thin part over the structure, 0.02 off it) | the surface id | `InteriorSurface` | `Room`, `Group`, `Finish` |
| Set (kitchen run, shower…) | the set place's id | `InteriorSet` | `Room`, `Kind`, `Choice` |
| Light fitting and its light | the light point's id | `InteriorLight` | `Room`, `Choice` |
| Window treatment | the window's id | `InteriorWindow` | `Room`, `Choice` |
| Furniture | the item id | `InteriorFurniture` | `Room`, `Spot` |
| Decoration | the item id | `InteriorDecor` | `Room`, `Place` |

A player's own interior, and a host's while they visit, are drawn when the player comes within
about 60 studs of the home and cleared beyond about 90, so they cost nothing while the player is
elsewhere. A glass-front home seen from outside is drawn lighter: only the rooms behind its glass,
in two steps by distance (the proposal, section 4).

### Attributes: 50 characters each, 1,024 bytes per instance

Roblox sets two limits on attributes, on every instance:
- **A string is 50 characters at most.** SetAttribute throws, and saved strings over 50 are removed
  when the place loads (Fashion found this, 2026-12-19).
- **An instance's attributes share 1,024 bytes in all.** Each costs about its name, plus its value,
  plus 10 bytes. Past the total, SetAttribute throws "Attribute total payload exceeds 1024 bytes".
  A well-used save already fills the Player: version 87's driving broke on it (QA and T&L,
  2026-12-19).

So, in the shell and in the interior:
- every attribute string is **50 characters or fewer**: ids, names, addresses, finishes, choices;
- ids are kept shorter still, so a full name (`<Room>.<Slot>`) or a save key always fits: a home id
  at most 24, a kit, package, finish or piece id at most 32;
- **no instance carries more than 512 bytes of attributes**, half the limit. Today's largest are the
  home (`HomeId`, `Plan`, `Mirrored`, `Address`, `GlassFront`: about 140) and a surface (`Room`,
  `Group`, `Finish`: about 100);
- **no lists or descriptions in attributes:** a room's uses, a kit's contents, the "look" text and
  anything else long stays in `Config/HomePlans`, `Config/Interiors` or the docs, and an attribute
  only names the entry;
- **nothing about homes or interiors goes on the Player's attributes.** Who owns which home, the
  look applied, the shown owner at a glass front and the guests stay in the server's memory and
  the save, and reach screens in messages. Gameplay owns the Player's budget, and only it can make
  room there;
- **no attribute is written in the middle of a step that must finish**, such as applying a kit or
  moving home. The save is written first, and the screen's local tags after.

The Lune checks (section 6) test every id and every attribute the builder or the interior writes.

## 3. Packages and kits: stored, applied and saved

### Stored

- **Finishes** (`Config/Interiors`): a name, a Roblox material and a colour of our own (decision 3).
  Paint is Plaster, flooring WoodPlanks, Carpet or CeramicTiles, and so on, each in a range of
  named colours. Roblox's own materials look real and need **no uploads**. A finish with its own
  texture (a wallpaper pattern, say) is an upload, made in a claimed Studio turn.
- **Sets, light fittings, window treatments, kit furniture and decorations** are props in
  `Config/Props`, kept on the server and sent to a player's screen only when needed, exactly like
  today's furniture.
- **Kitchens are modular:** 3-wide units (sink, hob, tall fridge, plain, corner) laid along the
  kitchen place, with a filler at the end. One set of modules fits every plan's kitchen, mirrors
  without a mirrored copy, and keeps the number of separate meshes down.
- **A package** is a whole interior for one plan: a finish for each surface group (with any room's
  own changes), a choice for every set place, light point and window, and, for a kit, a piece for
  every spot and decoration place.
  - **The standard package** comes free with every home of its plan: standard walls and floors, a
    kitchen, a bathroom, laundry, lights and blinds (decision 6). No furniture: the player's own
    furniture moves in with them.
  - **Paint and flooring** are bought with cash, one room at a time, so each room can differ
    (decision 5). Each purchase is one entry in the home's `Changes`.
  - **A Premium Home Design Kit** is the same shape with a Robux price and every spot filled. A kit
    is made for one plan, so a TH-1 kit fits all 16 townhomes, and an SH-1 kit fits every small
    home, mirrored or not. **Each plan can have any number of kits** (decision 7): a kit is one
    entry in `Config/Interiors` naming its plan, so adding one changes nothing else.

### Applied

1. The player picks a package or a kit in the Home app. Before buying, they can preview a kit in
   their own home, on their screen only, as Shopping previews furniture today. Guests and
   passers-by go on seeing the saved interior during a preview.
2. The server checks it: the player owns it, and it's made for this home's plan.
3. The server writes the home's record (below) and sends it to the player's screen, and the public
   view to any guest's screen, and to passers-by if this owner is the one shown at a glass front.
4. The screen draws it. The shell is never touched.

Switching between owned kits that fit the home is free and as often as the player likes, and so is
going back to their own design (decision 7).

### Saved (a proposal for Gameplay, who owns the save)

Kept per player and per home, keyed by home id, so it carries across servers. Only the server reads
and writes it. A player's screen gets their own record; other screens get only its public view
(below).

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

- **Buying furniture** (decision 2): each piece is bought separately, so a second bed for a second
  bedroom is a second purchase. Bought furniture stays owned and can stand in any home the player
  owns. Today `Inventory.canBuy` refuses a piece already owned and `HomeLayout` stands a piece in
  one place, so the save needs a count of copies per piece, and a piece may stand in as many
  places as copies owned. That's Gameplay's change, with Fashion & Lifestyle's `HomeLayout`.
- **Buying a kit** records it once in `Kits`. Its furniture and decorations are owned with it and
  never sold alone; they can stand in any home the player owns.
- **Applying a kit** sets `Look` to the kit, clears `Changes`, and puts the kit's pieces in the
  spots. The design it replaced goes into `Previous`, so one tap brings it back. The pieces it moved
  aside stay owned, in storage.
- **Moving home:** furniture goes to the spot of the same kind in the new home, main rooms first
  (`Living` before `Den`, `Bedroom1` before the others), as `HomeLayout.carry` already does for
  decorations. What doesn't fit stays owned, in storage.
- **Several saved designs per home** (Marketing's Designer Plus) can grow out of `Previous` later.
- **The public view** is all another screen ever gets: the home id, `Look`, `Changes`, the item in
  each spot and decoration place, and the owner's display name. Never cash, storage, receipts,
  prices or other homes. It's what the property backlog's visit design already sends a guest.
- **Authorised guests** (decision 1, with the visit feature): the server sends the host's public
  view to the guest's screen, which draws it the same way as the host's own. Nothing new is saved.
- These are new save fields, so they need Gameplay's migration step and version bump, and under
  Julie's rule nothing with the new save format is published until it's verified and she approves.
- A home's record is small (a TH-1 with every room changed is about 3 KB).

## 4. The budget

The shared world carries only the shells, which Residential measures. An interior is extra only on
the screens that draw it (the owner's, their guests'), and only near the home. So it doesn't
multiply by 35, but it does add to whatever those players see through the windows. A glass-front
home adds a lighter version to passers-by's screens, with its own limits (the proposal,
section 4).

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
| AP-1, AP-2 | 320 | 12 | 150,000 | 45 |
| SH-1 | 450 | 18 | 220,000 | 60 |
| TH-1 | 500 | 20 | 220,000 | 60 |

- **The flats' parts: 320, raised from 300 on 2026-12-27 (Executive Development).** The built kitchen's
  handles on posts look like real handles, where flat bars didn't; each handle is three parts instead of
  one, 26 more in a flat. With a plain edge on the worktop and a rail over the fridge, flat A is 314. The
  frames stay plain: bevels would add 40 more.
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

**Julie's re-plan of 2026-12-21 supersedes the room-by-room fits below.** Every home now has four
roomy rooms (the last two subsections, "Roomy rooms" and "Four rooms"). The fit table, its notes
and points 1–24 describe the plans before the re-plan. They stay as the record, and their rules
on door areas, bed walks and spots still hold.

The plans are Residential's of the evening of 2026-12-19, with Julie's scale review of 2026-12-20
for TH-1 and AP-1 (wider doors and stairs, measured in Studio next):
- TH-1 at 19 × 32, approved by Julie with its revised clearances (2026-12-20); its front rooms are
  now 17 × 11.8;
- SH-1 at 32 × 26, approved by Julie (2026-12-20). Residential fitted its frame to her scale
  targets the same day (0.7 outside walls, 3.6 room doors, a 4.2 stair, a 3.6 corridor), and
  Interior Design checked its spots against it (points 22–24);
- the flats as refined, AP-1's Bedroom 2 now 12.4 wide.

The sizes are measured again once each shell is built. The 36 pieces are at the studio's sizes
(HOME_CATALOG.md): the double beds are up to 8.2 × 11.5 and the rug 12 × 11. "Fits" means at full
size, in a spot, with the door areas and walkways kept clear. A rug may lie under other furniture,
as the studio's does.

✓ fits · ~ fits only tightly, or with the change noted · ✗ doesn't fit · — not that kind of room

| Room (size) | Sofa | TV | Coffee table | Armchair | Side table, floor lamp | Bookshelf | Dining | Double bed | Rug |
|---|---|---|---|---|---|---|---|---|---|
| **TH-1** Living (17 × 11.8) | ✓ a | ✓ a | ~ a | ✗ a | ✓ a | ~ a | — | — | ~ 0.85 size |
| TH-1 Kitchen, with dining (17 × 8.8) | — | — | — | — | — | — | ✓ b, for two | — | — |
| TH-1 Bedroom2 (17 × 11.8) | — | — | — | ✗ c | ✓ c | ✓ c | — | ✓ c | ✓ |
| TH-1 Bedroom1, with the en-suite (17 × 11.8) | — | — | — | ✗ c | ✗ c | ✗ c | — | ✓ c | ~ 0.9 size |
| TH-1 Bedroom3, with study (17 × 8.8) | — | — | — | ~ d | ~ d | ~ d | — | ✗ d | ~ |
| **SH-1** Living (11 × 12.3) | ✓ e | ✓ e | ✗ e | ✗ e | ✗ e | ✗ e | — | — | ~ 0.75 size |
| SH-1 Kitchen and dining (11 × 11.9) | — | — | — | — | — | — | ✓ e, for four | — | — |
| SH-1 Den (10.8 × 13.3) | ~ g | ~ g | ✓ | ~ h | ✓ | ✓ | — | ✓ h | ~ |
| SH-1 Bedroom 1, Bedroom 2 (11 × 14.9, 10.8 × 14.9) | — | — | — | ✗ f | ✓ f | ✗ f | — | ✓ f | ~ |
| SH-1 Study (10.8 × 9.3) | — | — | — | ✓ | ✓ | ✓ | — | ✗ d | ~ |
| **AP-1, AP-2** Living, kitchen, dining (35 × 14.6, 34 × 15.6) | ✓ i | ✓ i | ✓ | ✓ | ✓ | ✓ | ✓ | — | ✓ |
| AP Bedroom1 (13 × 20, 13 × 24) | — | — | — | ✓ | ✓ | ✓ | — | ✓ j | ✓ |
| AP Bedroom2 (12.4 × 14.2, 12 × 18.2) | — | — | — | ✓ | ✓ | ✓ | — | ✓ j | ✓ |
| **Studio** (26 × 33) | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |

- **a.** TH-1's living room at 11.8 deep (Julie's scale review):
  - Sofa at lx 7.4–18 × lz 1.0–6.2, under the front window, facing the TV.
  - Coffee table at lx 10.2–15.2 × lz 7.2–10.2.
  - TV on the stair partition, at lx 8.7–16.7 × lz 10.7–12.8.
  - Side table or floor lamp at the sofa's left end, beside the walk: lx 5.0–7.6 × lz 6.2–8.8.
  - Bookshelf, if wanted, on the party wall between the sofa and the TV: lx 16.4–18 × lz 6.3–10.7.
  - The way from the front door to the hall runs down the left side, lx 1–5.
  - The rug lies at about 0.85 size under the table, clear of both door areas.
  - There's no room left for the armchair.
  - The row is tight. With the real pieces there's 1.1 to 1.4 between the sofa and the table (the
    studio has 2.9), and 0.5 to 0.9 from the table to the TV. The avatar test (section 6) decides.
    If a seated avatar's feet reach into the table, the table leaves the row: turned along the room
    at lx 5.5–8.5 × lz 6.3–11.3, in place of the side table. That leaves 4.5 between the sofa and
    the TV.
  - **Measured in Studio** (Residential, 2026-12-20, townhome 1 in Grind Line Test):
    - the Modern Comfort sofa stood at lx 7.5–17.9 × lz 1.1–6.1;
    - its coffee table at lz 7.5–9.9, leaving 1.4 to sit;
    - the side table at lx 5.0–7.6 × lz 6.2–8.8.
    All fitted, and the way from the front door to the hall stayed clear. Still to measure, with the
    interior: the TV, the deepest coffee table (Natural Retreat's, 3.0, the tightest at 1.1) and an
    avatar seated on the sofa.
  - The sofa needs the front door's area to end at lx 7.4, so the 4.2-wide front door is at
    lx 2.7–6.9, 0.3 left of its first place. The stoop and the front windows above it moved with
    it.
- **b.** TH-1's table for two goes at the kitchen's right end, by the stair partition (lx 12.6–17.6,
  lz 22.7–26.9). That keeps it clear of the back door's area. The way from the hall to the back
  door passes 4.0 clear between the run's end and the table. Along the kitchen run it would leave
  too little room: the catalog's tables are 3.1 to 3.8 deep with their chairs.
- **c.** In Bedroom2 the bed lies along the front wall with its headboard on the party wall,
  leaving 3.1 to the door wall. The door (lx 1.4–5.0) opens onto that walk (point 11). A side
  table goes beside the headboard at the walk's end (lx 15.4–18). The bookshelf moves from the
  stair wall, where it would leave only 1.5 beside the bed, to the left wall at the bed's foot
  (lx 1–2.6 × lz 2–6.4), leaving 2.7 at the foot. In the main bedroom the en-suite takes the
  front-left corner, so the bed's headboard is on the stair wall, the bed against the party wall,
  with a 2.0 walk beside it (lx 7.8–9.8). Its spot is exactly the longest bed (8.2 × 11.5,
  lz 1.3–12.8). Between the room door's area (to lx 5.5) and that walk only 2.3 is left, so
  neither the side table (2.6) nor the floor lamp (2.4) fits, nor the bookshelf. A nightstand of
  about 2 × 2, in the catalog review, would fit that corner. Neither room takes the armchair.
- **d.** An 8.6- to 9-deep room takes the double bed (8.2 wide) only wall to wall, with no way
  round it. The **single bed** is made as long as the double beds (up to 5.5 × 11.5, spot 6 × 12).
  It fits TH-1's Bedroom3 (point 18), which then has room for little else; the armchair, side
  table and bookshelf fit there only without the bed. SH-1's study is 11 wide, too narrow for it,
  so it stays a study.
- **e.** SH-1's living room (lx 0.7–11.7 × lz 0.7–13.0, Residential's frame of 2026-12-20) is its
  own room, with one open doorway from the front hall in its front-right corner (lz 0.8–4.2). The
  doorway can only be there, beside the front hall, so the sofa can't stand under the front window.
  - The sofa stands on the left wall (lx 0.9–6.1 × lz 2.2–12.8), facing the TV on the hall wall
    (lx 9.6–11.7 × lz 5.0–13.0), beyond the doorway's area (lx 7.7–11.7 × lz 0.7–4.7).
  - **No coffee table.** The row runs across the room's 11. Sofa, table and TV spots take 10.3 of
    it, leaving 0.5 to 0.85 to sit with the real pieces (TH-1 has 1.1 to 1.4). A seated avatar's
    knees would go into the table. Without it there's 3.5 between the sofa and the TV.
  - The sofa takes the room's length, so there's no place at its ends for a side table or floor
    lamp. In front of the sofa one would stand where a seated avatar's knees go. There's also no
    room for the armchair and no wall for the bookshelf.
  - The rug lies at about 0.75 size between the sofa and the TV, clear of the doorway's area.
  - The coffee table and armchair have their place in the Den, when it's a sitting room (note g).

  The kitchen behind it (lx 0.7–11.7 × lz 13.4–25.3) has its run along the back wall
  (lx 0.7–7.7 × lz 22.1–25.3) and the fridge beside it on the left wall. The dining for four
  (lx 0.9–7.7 × lz 13.6–18.8) is in front, 3.3 from the run. The way in from the back hall is a
  3.4 open doorway (lz 21.6–25.0), whose area (lx 7.7–11.7) the run's end touches. The table for
  four waits for the catalog review; until then the spot takes the table for two.
- **f.** SH-1's bedrooms have their headboards on the back partitions (lz 15.6), the bed against the
  outside wall. Each bed spot is exactly the double bed: 8.2 wide and the longest bed's 11.5
  (lz 4.1–15.6). That's lx 0.7–8.9 in Bedroom 1 and lx 23.1–31.3 in Bedroom 2 (point 22). Each
  door opens onto the walk beside the bed (point 11): 2.8 in Bedroom 1, from the dressing room,
  and 2.6 in Bedroom 2, from the gallery.
  - Both doors slide into the wall (point 22). A swinging leaf would stand across Bedroom 2's
    bed. In Bedroom 1 it would stand 0.4 from the bed's foot and shut off the strip by the front
    window.
  - A side table goes at the bed's foot, by the front window, in the 3.4 between the bed and the
    front wall.
  - There's no wall for the bookshelf, and no room for the armchair.
- **g.** The Den as a sitting room: the sofa under the front window (lz 0.7–5.9) faces a TV on the
  back partition, with the coffee table between them. It isn't in the plan, which gives the Den the
  bed's spot, and spots can't overlap. It would also need the Den's door 0.4 further back
  (lz 6.4–10.0), since the sofa reaches lz 5.9 and the door's area starts at 5.5. If Julie wants
  the Den as a sitting room, it's a second set of spots for that room.
- **h.** In the Den, the double bed lies along the room with its headboard on the back partition:
  its spot is lx 23.1–31.3 × lz 2.5–14.0 (point 22), 2.6 from the door wall. The door slides into
  the wall and opens onto that walk beside the bed (point 11). An armchair fits only without the
  bed.
- **i.** The flats' living room has a front of windows and the balcony door, and a window in the end
  wall. So the TV goes on the back partition, which is solid from the end wall to x 24. The sofa
  stands under Window1, facing it, with the balcony door's area kept clear (point 14). A sofa
  facing the balcony would leave the TV no wall. The dining table stands near the kitchen, with
  the way from the hall to the balcony between them.
- **j.** Bedroom1's headboard is on the back wall, with 4.3 to walk on the window side. Bedroom2's
  is on the hall wall, and its door opens onto the walk beside it: 4.2 in AP-1, whose bed spot
  is now exactly the bed's 8.2 width, and 3.3 in AP-2 until block B is refined. No bed has a
  window behind its headboard.
- **The kitchens:** TH-1's run (lx 1–8.6) and SH-1's (lx 0.7–7.7), each along its back wall, hold two
  3-wide units and a filler: the sink and the hob. So the tall fridge needs its own set place,
  `Kitchen.Fridge`:
  - TH-1: on the stair partition opposite the run (lx 8–11, lz 22.2–25.2), keeping a 2.6 aisle and
    the way to the back door;
  - SH-1: on the left wall beside the run's end (lx 0.7–3.7, lz 19.1–22.1).
  - The flats' run, along the wall to the core (13 long), holds four units and a filler, the
    fridge among them. It's 3.2 deep (x 32.8–36; 31.8–35 in AP-2).
- **The flats' laundry closet** (4.0 × 4.2 clear, a cased opening 3.0 wide with no door) takes a
  stacked washer and dryer in a `Laundry.Laundry` set place 3.2 deep at its back (z 22.8–26;
  23.8–27 in AP-2). The closet doors come with the laundry set, so a kit can style them.
- **Terraces and balconies** take optional outdoor pieces, each bought separately like the furniture
  inside (Julie's review, 2026-12-20). Nothing outdoors comes with a home. Like the rest of the
  interior, they're drawn only for the owner and their guests. Other players see the bare terrace
  or balcony: its paving, wall or rail and any planting built into the shell. See "Outdoor pieces"
  below.
- **The sets' sizes** (Interior Design's): a bath 8.5 × 3.6, a shower 4 × 4 (4 × 3.6 in TH-1's
  en-suite), a toilet 2.0 × 3.4, a basin on its vanity 3.0 × 2.1, a cloakroom basin 1.2 × 1.0, the
  stacked washer and dryer 4 × 3.2, kitchen units 3 wide and 3.2 deep, the fridge 3 × 3.
- **Bathrooms:**
  - TH-1's bathroom (17 × 8.8, with the laundry) takes a bath along the back wall, and so does
    SH-1's bath and laundry room (10.8 × 10.9). Its door (lz 16.0–19.6) folds toward the front, so
    the laundry goes along the front partition right of the door's area (from lx 24.5).
  - The flats' L-shaped bathroom (8.8 × 9.6 in AP-1, 8.2 × 13.6 in AP-2) takes one along its left
    wall.
  - SH-1's upstairs bathroom (11 × 9.3) has its 3.4 door from the landing at its back right
    (lz 21.6–25.0). So the bath goes along the left wall or the front partition, clear of the
    door's area (lx 7.7–11.7 × lz 21.1–25.3). The open leaf folds toward the front, standing at
    lz 21.7 out to about lx 8.4, and the sets leave a 3-wide way round its end.
  - TH-1's en-suite (6.4 × 7.6, a frosted front window, its 3.4 door in the back partition at
    lx 1.4–4.8) takes a shower in the front-right corner under the window, the toilet in the
    front-left corner and the basin on the right partition (point 19). The door's area is
    lx 1–5.3 × lz 4.6–8.6, 4 deep, so the shower is a 4 × 3.6 tray (lz 1–4.6) to stay clear of it.
  - TH-1's WC under the stair runs on under flight B to an end wall at lx 12.6, into what was a
    closed space: 7.4 × 4.2 as built (lx 5.2–12.6 × lz 13.2–17.4). At 5.3 long, a door opening in
    left only 1.3 for the toilet, and a door opening out had nowhere to go in the hall. Its 3.4 door
    opens in, with the door's area at lx 5.2–9.2:
    - (The deeper townhome's WC replaces this: it runs to lx 14.1, its toilet against the back
      wall. See section 5, "The re-plans' spots".)
    - `WC.Toilet` at lx 9.2–12.6 × lz 14.6–16.6, facing the door;
    - `WC.Basin`, the cloakroom basin, at lx 11.4–12.6 × lz 13.2–14.4 in the far front corner. It's
      reached along the 1.4 beside the toilet.
    - Measured in Studio (2026-12-20): 7.25 clear under the flight where you stand at the basin
      (lx 10.4), and 6.0 to 6.7 over the basin itself. A 6.9-tall avatar had about 1 to spare.
    - The WC has no window, so it's dark without the interior. The standard package gives it one
      light, the bathroom budget's one: `WC.CeilingLight1`, a small flush light on the flight's
      underside over the door's area (about lx 7.2, lz 15.3). It's a warm white point light, range
      about 10, with no shadow. Residential marks the light point in the frame.
- **SH-1's dressing room** (8.0 × 6.9, over the front door, between Bedroom 1 and the gallery) takes a
  wardrobe on each side of the front window and a dressing table under it, each in its own spot
  (point 20). It's the way through to Bedroom 1: 4.9 stays clear between the pieces and the
  gallery wall, wider than the 3.5 between two doors. The wardrobes are 2.1 wide and 2 deep: a single-door wardrobe, made to that size if
  the catalog expansion is approved.
- **Not in the catalog yet:** Interior Design makes them as uploads in claimed Studio turns.
  - **Approved (2026-12-19):** a single bed in each of the three collections (decision 4). The
    standard package's kitchen modules, bathroom and laundry sets, light fittings and blinds
    (decision 6).
  - **Waiting for Julie's review of the catalog expansion:** nightstand, chest of drawers, wardrobe,
    desk and chair (the studio's desk is part of the map), dining table for four, bar stools,
    curtains and other window treatments. The three collections and their prices stay as they are.
    The approved plans need four of them first: the wardrobe, the chest of drawers, the dressing
    table and the table for four. They're proposed below, under "Catalog additions".
  - **Asked for by Julie (2026-12-20), with the pieces, looks and prices for her to approve:** the
    outdoor pieces below.

### Outdoor pieces (proposed, 2026-12-20)

Seven pieces, each in all three collections at one price, at the catalog's scale (about 5 studs a
metre). Sizes are width along the front × height × depth; spots are width × depth.

| Piece | Size | Spot or place | Proposed price |
|---|---|---|---|
| Bench, two seats | 6.0 × 4.0 × 2.6 | `Bench`, 6.4 × 3.0 | $150 |
| Lounge chair | 3.4 × 3.4 × 3.4 | `LoungeChair`, 3.6 × 3.6 | $120 |
| Side table | 2.0 × 2.2 × 2.0 | `PatioTable`, 2.4 × 2.4, beside a seat | $50 |
| Bistro set: a round table, a chair at each side | 6.0 × 4.0 × 3.0 | `BistroSet`, 6.4 × 3.4, with 3 to walk in front | $180 |
| Trough planter: shrubs and grasses | 4.0 × 3.2 × 1.6 | a `Planter` place 4.4 × 2.4 | $60 |
| Tall planter: a pot with a small olive tree | 2.2 × 6.0 × 2.2 | a `Planter` place 2.3 × 2.3 or larger | $70 |
| Lantern: a candle glow, with no light | 1.2 × 2.6 × 1.2 | a `Planter` place 2.3 × 2.3 or larger | $40 |

- **Looks:** Modern Comfort in white aluminium and light teak, with cream cushions and pale
  concrete planters. Urban Living in black steel and dark teak, with charcoal cushions and black
  planters. Natural Retreat in woven rattan and natural wood, with sage cushions and terracotta
  planters.
- **Prices** follow the nearest indoor piece: the lounge chair is the armchair's price, the bistro
  set the dining table for two's, and the lantern a wall print's. One collection's seven pieces
  come to $670, all three to $2,010. Levels are Gameplay's to set.
- **Limits:** each piece keeps to section 4's per-piece limits. The lantern glows by its material,
  with no light, so it costs nothing from the light budget. A home's outdoor pieces count in its
  budget like any other piece.
- **TH-1's terrace** is paved 18.6 × 3.6 behind the house (x 0.2–18.8, z 32.0–35.6). A parapet
  takes the rest of the 4, and privacy dividers 6 high stand on the party lines. The back door,
  3.8 wide and frosted, is in the middle (x 12.0–15.8, its area x 11.5–16.3). A piece against the
  house wall leaves too little in front to walk past, so every piece is reached straight from the
  door's area. Residential's places (2026-12-20), in the plan's outside coordinates:
  - left of the door's area, touching it: a `Bench` at x 5.1–11.5, z 32.2–35.2. A lounge chair
    would fit only at exactly the paving's 3.6, so the bench is the place there;
  - then a `PatioTable` at x 2.7–5.1 and a `Planter` place at x 0.2–2.7, each at z 32.4–34.8;
  - right of the door's area: a `Planter` place at x 16.3–18.8, z 32.4–34.8.
  The end homes lose 0.2 at their open end, so their end planter place is 2.3 wide. The tall planter
  (2.2) and the lantern still fit it. The bistro set doesn't fit the terrace: its far chair can't
  be reached.
- **A1's terrace** takes the bistro set if it's at least 7 deep (the set's 3.4 against a wall and 3
  in front), plus a bench or lounge chair and planters.
- **The upper flats' balconies** (22 × 6 outside, about 5.6 clear) take a bench or lounge chair with
  a side table, and planters at the ends, either side of the balcony door's area. The bistro set
  fits only tightly, with about 2 in front.

### Catalog additions (approved, 2026-12-21)

**Julie approved the four pieces, their looks and prices** (2026-12-21, to Interior Design
directly: "i like it"). One sample of each still goes to her before the rest are made. In the
same message she asked to be able to change the colour of the sofa's pillows (see "Pillow
colours" below).

Julie's approved floor plans give every master bedroom spots for two wardrobes, a chest of drawers
and a dressing table, and every kitchen or dining end a spot for a table for four. The catalog has
none of these yet, so Residential's pictures show those spots empty or with the table for two.
These four pieces close the gap.

Like today's pieces, each comes in all three collections at one price. Sizes are at the catalog's
scale, about 5 studs a metre: width along the front × height × depth. Each piece fits its spot
with at least 0.1 to spare all round. Prices are in cash, like the rest of the catalog; any Robux
item is Julie's to decide separately. Levels are Gameplay's to set.

| Piece | Size | Spot | Proposed price |
|---|---|---|---|
| Wardrobe, one door | 2.0 × 8.4 × 1.9 | 2.1 × 2.0, two to a bedroom, side by side | $150 each |
| Chest of drawers, three wide drawers | 3.4 × 4.0 × 1.9 | 3.6 × 2.0 | $110 |
| Dressing table and stool, the stool tucked under | 2.9 × 3.6 × 1.9, its round mirror 1.2 high at one end | 3.0 × 2.0 | $130 |
| Dining table for four, two chairs on each long side, tucked in | 6.6 × 3.4 × 5.0 | 6.8 × 5.2, with 4.5 to the kitchen run | $260 |

**Looks**, matching each collection's own pieces:

| Piece | Modern Comfort | Urban Living | Natural Retreat |
|---|---|---|---|
| Wardrobe | oak frame, cream panel door, brass knob | walnut door, black metal handle and legs | light wood, woven cane door panel |
| Chest of drawers | oak, cream drawer fronts, rounded edges | walnut, black metal handles and legs | light wood, woven cane drawer fronts |
| Dressing table and stool | oak table, cream drawer, oak-framed mirror, cream bouclé stool | walnut top on a black metal frame, black-framed mirror, caramel leather stool | light wood, cane drawer, rattan-framed mirror, sage cushion stool |
| Dining table for four | oak table, four cream-seat chairs | walnut table, four caramel leather chairs | wood table, four rattan chairs with sage seats |

**Why these prices:**
- the wardrobe matches the bookshelf ($150), the other tall storage piece;
- the chest sits between the side table ($70) and the armchair ($120);
- the dressing table is a desk with its stool;
- the table for four is the table for two ($180) plus about a coffee table's worth ($80) for the
  bigger top and two more chairs.

**What a home costs with them:**
- One collection's four new pieces come to $650. A master bedroom's full set of two wardrobes, the
  chest and the dressing table is $540, on top of the bed ($250) and its bedside tables.
- The table for two stays in the catalog for anyone who wants the smaller set.

**Notes:**
- **Heights:**
  - The wardrobe, at 8.4, is under the bookshelf's 8.6, so the 9.5 clear ceiling (Julie's scale review, below) still holds.
    All the approved plans have 9.8 to 11.
  - No wardrobe or chest spot stands in front of a window.
  - The dressing table stands under a window in the townhome (sill 2.6), as the house's old
    dressing room had. Its mirror is at one end, so it doesn't stand across the glass.
- **The house's desk spot** (under the bedroom's back window, since 2026-12-23) takes the dressing
  table and stool as a desk. A desk of its own can come later, if Julie wants one.
- **How they're made:** as today's 36 pieces were, with Studio's AI generator.
  - One sample of each piece goes to Julie first.
  - Then the rest are generated in the three looks and measured to their spots, in Interior
    Design's claimed Studio turns.
  - Nothing is on sale until Julie approves the samples. The prices are approved.
- **Who changes what:** the catalog's values live in `Config/Lifestyle` and `Config/Props`, which
  Gameplay keeps. Interior Design gives Gameplay the models, sizes and spots.

### Pillow colours (decided by Julie: sold separately, cash only)

**Julie's decision** (2026-12-24, through Executive Development): throw pillows are cash only,
$30 a pair, with no Robux price. This replaces her first answer (2026-12-22, to Interior Design
directly: "sold separately for cash and robux").
- **Throw pillows** are their own piece: a pair, bought in the colour the player picks, $30 in cash.
  They have no Robux price.
- **Each colour is its own pair.** A player can own several pairs and swap them on their sofa,
  armchair or bed for free, as switching between owned kits is free. Changing to a new colour means
  buying that pair.
- **The palette** is the same set of colours as paint, once that palette is set.
- **The three sofas are remade without throw pillows.** Julie sees samples first.
- **The plain pillow pair** is one model that takes any colour, in a fabric finish. It sits on the
  sofa's seat back, an armchair's seat or the bed's pillows, one pair to a piece.
- Gameplay adds it to the catalog (`Config/Lifestyle`) with its cash price, like every other piece.

Her question, as she asked it: "i would like to be able to change the color of the pillows on
the couch. Is this considered a skin or will these be sold separately?" The options she was given
follow.

Julie: "i would like to be able to change the color of the pillows on the couch. Is this considered
a skin or will these be sold separately?"

**What it takes either way:**
- Today's three sofas are each one generated model, with their throw pillows part of it. The
  pillows can't change colour on their own, and a script can't recolour part of a generated model.
- So the three sofas are remade without throw pillows. Julie sees samples first, and their looks
  otherwise stay as approved.
- The pillows become one plain pair that takes any colour, the way walls take Roblox materials in
  custom colours (decision 3). They sit on the sofa's seat back.

**Two ways to sell it:**
- **A, a colour choice that comes with the sofa** (Interior Design's recommendation). Every sofa
  comes with its pair of pillows in the collection's colour. The owner picks another colour from a
  palette, free and as often as they like, the way switching between owned kits is free. Nothing
  more to buy, and nothing to keep track of.
- **B, sold separately.** "Throw pillows", a pair, is a small decoration like the wall print and the
  desk piece (about $30), bought in the colour you pick. It goes on the sofa, the armchair or the
  bed, and the sofas come without pillows.

Either way, special patterned sets could later be sold as extras, in cash or Robux, if Julie
wants. That's a separate decision. (Julie chose B, for cash only.)

### Julie's scale review (2026-12-20)

Julie found the doors and halls too narrow for avatars. Her targets for the shells (Residential's):
inside doors 3 to 3.5 clear, front doors about 4 × 7–8, halls about 4, stairs 4 to 5. Residential
measures the new shells in Studio with the catalog's furniture. Interior Design checks the spots
before they go into `Config/HomePlans`.

Residential's new TH-1 and AP-1 (2026-12-20, in its plan data and builder, to be measured in
Studio):
- **TH-1:**
  - stair flights 4.2; partitions at lz 12.8–13.2 and 21.8–22.2, so the front rooms are 17 × 11.8
    and the back rooms stay 17 × 8.8; halls 4.0;
  - the front door 4.2 wide; room doors 3.6, at lx 1.4–5.0 in both partitions upstairs; the WC's and
    en-suite's 3.4; the back door 3.8, glazed and frosted.
- **AP-1:**
  - the front door 4.2 × 7.8, room doors 3.6, the laundry's cased opening 3.2;
  - the bathroom's way in 4.4 wide and its main part 8.8 × 9.6;
  - Bedroom 2 12.4 × 14.2;
  - core stairs 4.4.
- AP-2 follows when block B is built.

Interior Design checked them against this standard:
- **TH-1's living room** (11.8 deep): a new arrangement, note **a**. The front door moved 0.3 left,
  to lx 2.7–6.9, so its area clears the sofa.
- **TH-1's main bedroom:** the bed passes at exactly 11.5, with its 2.0 walk. Its side table, floor
  lamp and bookshelf no longer fit (note **c**).
- **TH-1's Bedroom 2:** the bed leaves 3.1 to the door wall. The bookshelf moves to the bed's foot
  (note **c**).
- **TH-1's en-suite** (6.4 × 7.6): point 19 holds, with the shower a 4 × 3.6 tray.
- **TH-1's WC:** it runs on under the stair, so the toilet fits with its door opening in (the
  bathrooms, above).
- **TH-1's kitchen, Bedroom 3 and terrace:** unchanged, and clear of the new doors' areas.
- **AP-1:**
  - Every door's area and walkway is clear.
  - The bath still fits along the bathroom's left wall.
  - Bedroom 2's door opens onto the 4.2 walk beside the bed (point 11).
  - The way from the hall to the balcony stays wider than 3.5.
- **AP-2:** its Bedroom 2 walk is 3.3 and must stay at least 2.5 (point 11), so it can give up at
  most 0.8 when block B is refined.
- **Players pass through each other** (Julie, 2026-12-12), so a second person never blocks a door or
  stair. It's only how it looks.
- **Door heights:** the catalog's tallest pieces are the bookshelf (8.6) and the floor lamp (7.2).
  With door heads at 7 to 8, a bookshelf stands taller than the doors. A head of about 9 reads
  right where the ceiling allows: TH-1 has 10.4 clear and the flats 11.0, but SH-1's 9.7
  downstairs is tight. This is a look for Residential and Julie, not a fit rule.
- **Halls** have no spots. Their width is tested with the avatars and the camera (section 6).
- **Heights:** the bookshelf is 8.6 high and the floor lamp 7.2, so ceilings need 9.5 clear. TH-1's
  rooms are 10.4 clear; SH-1's are 9.7 downstairs and 10.2 upstairs; the flats' are 11.0.

### Findings, and Residential's answers (agreed 2026-12-19)

Julie approved the floor plans with "rooms that fit the existing furniture". Interior Design
measured the plan's data (`tools/westbridge-plan/residential.luau`) and Residential answered:
- **TH-1, refined:** the approved stair box couldn't hold a real stair. Each storey is 11, which
  takes a U-stair about 13 long. So the stair now runs across the middle of the house: two flights
  each 3.6 wide (3.0 between the handrails). The front rooms are 17 × 11 and the back rooms
  17 × 8.8. TH-1 keeps three bedrooms (Bedroom3 for a single bed), a bathroom with laundry, a WC
  under the stair and a back door to a terrace. **It loses the en-suite.** At 19 × 32 it gets the
  en-suite back, which Julie approved that evening (below).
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

Interior Design then checked the spots in the plan data, and Residential changed them (commit
5e07fbd):

15. **Every spot is at least the catalog's size:** sofa 5.2 × 10.6, TV 2.1 × 8, coffee table 3 × 5.
    In TH-1 the sofa is at lz 1.2–6.4, the table at lz 6.6–9.6 and the TV at lx 8.7–16.7,
    lz 9.8–11.9. The flats have the same depths from the front wall, with the TV 8 long on the
    back partition.
16. **SH-1's living room:** the TV is beyond the hall door's area (lz 4.8–12.8). There's no
    coffee-table spot (note e). The sofa is at lz 2.2–12.8, and the dining table is against the
    left wall (lx 1–6, lz 13.2–17), 3.0 from the fridge and 2.8 from the run.
17. **SH-1's bed spots** (the Den, Bedroom 1, Bedroom 2) were 8.5 wide, leaving 2.5 where the door
    opens onto the walk (point 11). In the frame of 2026-12-20 they're 8.2 (point 22).

**The evening plans (2026-12-19).** After Julie's evening decisions, Residential sent two new
plans. The table and notes above are measured against them.
- **TH-1 at 19 × 32**, approved by Julie subject to the measured prototype:
  - the front rooms are 17 × 13, and the back rooms stay 17 × 8.8;
  - the main bedroom gets an en-suite shower room (6.4 × 8.4) in its front-left corner, behind a
    frosted window with the blind `Blind.EnSuite.Window1`;
  - the bedroom's other front blind is `Blind.Bedroom1.Window1`.
- **SH-1 at 32 × 26**, proposed and waiting for Julie:
  - downstairs, a living room (11 × 12) and a kitchen with dining for four (11 × 11.6), with the
    back door in the back hall;
  - upstairs, a dressing room over the front door (7.2 × 7), two bedrooms (11 × 14.6), a bathroom
    (11 × 9) and a study (11 × 9).

Interior Design measured them, and Residential changed its plan data (commit 60b9e70):

18. **TH-1 Bedroom3's single-bed spot** was 11 × 5.4, smaller than the single bed (up to
    5.5 × 11.5). It's now 6 × 12, at lx 6–18 × lz 25–31. It clears the door's area and the desk,
    and leaves 2.8 beside the bed.
19. **TH-1's en-suite set places:**
    - `EnSuite.Shower` at lx 3.4–7.4 × lz 1–4.6, a 4 × 3.6 tray under the frosted window (lz 1–5
      before the en-suite became 7.6 deep in Julie's scale review);
    - `EnSuite.Toilet` at lx 1–3 × lz 1–4.4;
    - `EnSuite.Basin` at lx 5.3–7.4 × lz 5.6–8.6, on the right partition;
    - the door's area kept clear: lx 1–5.3 × lz 4.6–8.6, for the 3.4 door at lx 1.4–4.8, opening
      in.
20. **SH-1's dressing room** has one spot per piece, each at lz 0.7–2.7: `Dressing.Wardrobe1` at
    lx 12.3–14.4, `Dressing.DressingTable` at lx 14.5–17.5 under the window, and
    `Dressing.Wardrobe2` at lx 17.6–19.7.
21. **TH-1's living room has room for an armchair** (lx 5–10.2 × lz 6.6–11.8, beside the walk to
    the hall), and for a bookshelf or a side table on the party wall (lx 16.4–18 × lz 7–11.4).
    Residential adds them to `Config/HomePlans` as spots. They're all in today's catalog, so they
    don't wait for the catalog review.

TH-1's main-bed spot runs lz 1.3–14 in `Config/HomePlans`, leaving room for a longer bed later.
SH-1's bed spots are exactly the longest bed's length, and they pass.

**SH-1 fitted to Julie's scale targets (2026-12-20).** Residential thickened the outside walls to
0.7, so every room starts at 0.7 and the right-hand rooms are 10.8 wide. The room doors became 3.6
(3.4 by a corner), and the Den's and Bedroom 2's doors slide into the wall (commit b6cc79d,
picture 32). Interior Design checked the moved spots, and Residential made these changes in its plan
data and builder the same day (commit a61db4c; Bedroom 1's sliding door is built in its next
Studio turn):

22. **Bed spots 8.2 wide, the bed's own width**, as in AP-1. At 8.5 they left only 2.3 to walk
    beside the beds in the 10.8-wide Den and Bedroom 2, under point 11's 2.5:
    - `Bedroom1.Bed` at lx 0.7–8.9 × lz 4.1–15.6, leaving 2.8;
    - `Bedroom2.Bed` at lx 23.1–31.3 × lz 4.1–15.6, leaving 2.6;
    - `Den.Bed` at lx 23.1–31.3 × lz 2.5–14.0, leaving 2.6. Its spot was 12.7 long and stopped 0.4
      short of the back partition, so the headboard would have stood off the wall. Now it's 11.5,
      against the partition, like the bedrooms'.
    - **Bedroom 1's door slides into the wall too**, back into the partition (lz 7.0–10.6). Open
      and folded toward the front, its leaf stood at lz 3.5, 0.4 from the bed's foot. The shell's
      parts are solid, so the strip at the bed's foot, with its side table and the front window,
      had no way in.
    - Each of the three doors opens onto its bed's walk, so its kept-clear area in
      `Config/HomePlans` is that walk (section 2), not 4 deep:
      - Bedroom 1: lx 8.9–11.7 × lz 2.9–7.5;
      - Bedroom 2: lx 20.5–23.1 × lz 8.1–12.7;
      - the Den: lx 20.5–23.1 × lz 5.5–10.1.
      The bed spots end at these areas' edges.
23. **The living room loses its coffee table** (note e). `Living.Table` comes out of the plan, and
    the sofa and the TV keep their spots.
24. **The study's desk** is centred under the back window, at lx 22.0–29.0 × lz 21.9–25.3, which
    also keeps its chair beyond the door's area. The other spots stand as Residential moved them:
    the TV, the kitchen run, the fridge, the dining, and the dressing room's three.

Nothing else is open between Interior Design and Residential.

`Config/HomePlans` is Residential's to write, in a claimed Studio turn (it's a `src/` file). It's
written once each plan's first shell is built and measured, so the data and the shell agree, TH-1
first.

### Roomy rooms (approved 2026-12-21)

Julie, comparing the homes with a popular Roblox game: "the rooms you enter are big so you have
room to manuever". She chose to re-plan the homes for it ("Re-plan them"). So the roomy
clearances below are what every room is planned to. Section 2's are still the least a room may
ever have, where a flat's fixed outside leaves less. In studs, with the catalog's pieces at full
size:

| | Today's least (section 2) | Roomy |
|---|---|---|
| A door's clear area | 4 deep | 5 × 5 |
| The way between a room's doors | 3.5 | 5 |
| Any other walk | 3 | 4 |
| Beside a double bed | 2.5 on the side the door opens onto, 2 on the other | 4 and 3 |
| At the bed's foot | none set | 4 |
| Sofa to coffee table | none set (the studio has 2.9) | 2.9 |
| Coffee table to TV | none set | 3, to walk between |

The rooms that gives, inside the walls:

| Room and its furniture | Roomy size |
|---|---|
| Living, full: sofa, coffee table, TV, side table, armchair | 18.5 × 16.5 |
| Living, lighter: sofa, TV and side table, 5 between sofa and TV | 18.5 × 12.5 |
| Bedroom, a double bed with a way in on both sides and a bedside table each side | 15.5 × 15.5, plus 2 for a chest or wardrobe on the foot wall |
| Bedroom, a double bed against a wall | 12.5 × 15.5 |
| Bedroom, a single bed against a wall | 9.5 × 15.5 |
| Kitchen with dining for four (a 3.2 run, 4.5 to work in, the table, 3 behind its chairs) | 12 × 16 |
| Bathroom (its fittings on the walls, 5 × 5 clear in front of them) | 10 × 10 |
| Hall, landing, corridor (Residential's) | 5 wide, for the camera |

Today's rooms against these:
- **TH-1:**
  - its front rooms (17 × 11.8) are 0.7 short of the lighter living room's depth and of a double
    bed against a wall, and 1.5 short of the living room's width;
  - its back rooms (17 × 8.8) are 0.7 short of a single bedroom, and too shallow for dining for
    four (dining for two fits beside the run).
- **SH-1:**
  - its side rooms (10.8 to 11 wide) are 1.5 to 7.5 short: the living room needs 18.5, the
    bedrooms and Den 12.5, the kitchen 12;
  - its bath and laundry room (10.8 × 10.9) is roomy already.
- **The flats:**
  - the living rooms take the lighter living set roomily, and are 1.9 (AP-1) and 0.9 (AP-2) short
    of the full one;
  - Bedroom1 takes a double against a wall;
  - Bedroom2 is 0.1 to 0.5 short in width and 1.3 short in length (AP-1).

What it means for each way:
- **A, inside today's footprints.** Furniture is laid out across a room's short side, so that side
  is what has to grow: about 12.5 for the lighter sets, 15.5 to 16.5 for the full ones. Opening
  up helps where it widens that side. Joining two rooms end to end doesn't. Where a room stays
  under those sizes, its furniture goes down to the lighter sets:
  - the living room with sofa, TV and side table, no coffee table or armchair;
  - the bed against a wall with one bedside table;
  - dining for two.
  Section 2's least walks then stand.
- **B, bigger homes.** Each room at least the roomy size for the furniture it's meant to hold:
  the full living set and a double bed with a way in on both sides in the main rooms, a double
  against a wall in the second bedrooms. Interior Design moves the spots to the new rooms and
  checks them, as for the plans so far.
- **Residential's pictures for Julie:** each option furnished with the deepest pieces:
  - the Modern Comfort sofa and bed;
  - Natural Retreat's coffee table;
  - Urban Living's TV.
  They show the walks clear, with the largest avatar walking them and the camera following.

### Four rooms (approved 2026-12-21)

Julie narrowed the brief: "they do not need so many rooms. maybe a master bedroom, living room,
bathroom kitchen". Then she chose "Re-plan them":
- **TH-1 and SH-1 are re-planned** to the needs under "If the homes are re-planned" below, with
  the four rooms at the roomy sizes;
- **the flats keep their outsides**, with the four rooms laid out by the "today's outsides" rules
  below.
Interior Design places and checks the furniture in Residential's new plans before the pictures
Julie sees.

Each room below is laid out with its full furniture, measured across the room (x, from its left
as you come in) and into it (z, from the door's wall). Each may be turned or mirrored to fit a
plan.

**Living room, 18.5 × 16.5.** One door at the near left, with its area x 0–5 × z 0–5. A 5-wide
walk runs down the left side the room's whole depth, so other doors go on that side.

| Spot | x | z |
|---|---|---|
| Sofa, back to the far wall, facing the TV | 5.0–15.6 | 11.3–16.5 |
| Side table or floor lamp, at the sofa's right end | 15.6–18.2 | 13.9–16.5 |
| Coffee table, 2.9 from the sofa | 7.8–12.8 | 5.4–8.4 |
| TV, on the door's wall, 3 from the table | 6.3–14.3 | 0–2.1 |
| Armchair, turned to the sofa and table | 13.3–18.5 | 2.4–7.6 |
| Bookshelf, on the right wall | 16.9–18.5 | 8.4–12.8 |
| Rug, full size, under the table | 5.5–17.5 | 2.4–13.4 |

A wall print hangs over the sofa.

**Kitchen, with dining for four, 12 × 16.** One door at the near left, with its area x 0–5 ×
z 0–5. A 5-wide walk runs down the left side to the run.

| Spot | x | z |
|---|---|---|
| The run along the far wall: fridge, sink (under the window), hob, a unit | 0–12 | 12.8–16 |
| Dining for four, 4.6 from the run, 3 from the door's wall | 5.0–11.8 | 3.0–8.2 |

Until the catalog review, the dining spot takes the table for two (x 6.0–11.0 × z 3.1–8.1). The
kitchen may open off the living room, its doorway joining the living room's walk.

**Master bedroom, 16.5 × 17.5.** It takes the dressing room's and the study's pieces. One door at
the near right, with its area x 11.5–16.5 × z 0–5.

| Spot | x | z |
|---|---|---|
| Double bed, headboard on the far wall (4.15 to walk each side, 4 at its foot) | 4.15–12.35 | 6.0–17.5 |
| Bedside table or floor lamp, left | 1.55–4.15 | 14.9–17.5 |
| Bedside table or floor lamp, right | 12.35–14.95 | 14.9–17.5 |
| Wardrobe 1 and Wardrobe 2, on the door's wall | 0.2–2.3, 2.4–4.5 | 0–2 |
| Chest of drawers | 4.7–8.3 | 0–2 |
| Dressing table or desk, its stool or chair tucked in | 8.4–11.4 | 0–2 |
| Rug, full size, under the bed | 2.25–14.25 | 5.0–16.0 |

- A wall print hangs over the bed, and no window goes behind the headboard.
- The single bed fits the same Bed spot, as a choice.
- The wardrobes, chest of drawers, dressing table and desk wait for Julie's catalog review. Until
  then, their spots stand empty.

**Bathroom, 12 × 10.** It's the home's one bathroom, with the laundry. One door at the near
left, with its area x 0–5 × z 0–5.

| Set place | x | z |
|---|---|---|
| Bath, with its shower, along the far wall | 0.2–8.7 | 6.4–10 |
| Stacked washer and dryer, the far right corner | 8.8–12 | 6.0–10 |
| Toilet, on the right wall, facing the room | 8.6–12 | 3.4–5.4 |
| Basin on its vanity, the near right corner | 9.9–12 | 0.2–3.2 |

The floor in front of them (x 0–8.6 × z 0–6.4, with the door's area) stays clear.

**The room types retired** (2026-12-21; no interior has been saved yet, so dropping them costs
nothing):
- the Den and `Study`: the desk goes in the master bedroom;
- `Bedroom2` and `Bedroom3`;
- `Dressing`: its wardrobes and dressing table go in the master bedroom;
- `WC` and `EnSuite`: the one bathroom;
- `Laundry` as a room or closet: the washer and dryer go in the bathroom;
- `Dining` as a room of its own: it's part of the kitchen.
`Bedroom1` stays the master bedroom's name, and `Living`, `Kitchen`, `Bathroom`, `Hall`,
`Landing`, `Balcony` and `Terrace` stay. The studio keeps its own room, `Studio`.

**What the catalog loses:** the shop has no room filters. It's grouped by piece and collection, so
nothing there changes. Every one of today's 36 pieces has a spot in the four rooms. What changes:
- the single bed (decision 4) has no second bedroom, but stays as a choice for the master bedroom;
- the WC's cloakroom basin isn't needed;
- the desk and chair and the dressing room's pieces (in the catalog review) go in the master
  bedroom;
- when the Home app lists rooms (Department 12), it lists the four, the halls and any balcony or
  terrace. Paint and flooring are bought for those rooms (decision 5), and a Design Kit furnishes
  those four.

**Lights:**
- two ceiling lights in the living room, two in the kitchen (one over the dining), one in the
  bedroom with its bedside lamps, one in the bathroom, and one in each hall or landing;
- about 9 in a home, well under every plan's budget.

**Inside today's outsides, the four rooms don't fit at those sizes** (Residential, 12ac picture 26):
- TH-1 is 17 wide inside, and its stair leaves 11.8 in front and 8.8 behind on each floor;
- SH-1's windows are spaced for rooms about 11 wide;
- the flat's front door is halfway along its side wall.

The layouts above are one way round each room. These rules carry over to whatever plan Julie
chooses.

*Where a home keeps today's outsides (the flats, Julie's choice of 2026-12-21):* each room takes its plan's shape, roughly today's rooms joined
up. These rules decide it:
- **The clearances come first:** the roomy ones where a room allows, never under section 2's least.
  They're what gives room to move. The room's size then decides the furniture: the full set where
  it's roomy, the lighter set otherwise (the roomy rooms above).
- **Any solid wall can take the headboard**, a neighbour's wall included, but never a wall with a
  window. The bed's side or foot may face a window.
- **The door may be beside the bed**, opening onto its walk (point 11: 2.5 at least, 4 roomy),
  rather than opposite it.
- **The TV and the kitchen run go on any solid wall.** A window over the sink is fine where its
  sill clears the run (3.8).
- **A zone left over joins the room beside it**, as a dressing area or a dining end, or it stays
  without spots. No new room types come back.

For each plan:
- **TH-1:**
  - The living room stays at the front of the ground floor: today's sofa under the front window
    facing the TV on the stair wall, with no coffee table. That leaves 4.5 between them, with the
    side table, armchair and bookshelf at today's spots.
  - The kitchen stays at the back, with today's run and dining for two. Dining for four needs more
    than its 8.8.
  - The master bedroom takes a front room upstairs: the headboard on the neighbour's wall, the bed
    along the front wall, and the door beside it onto a 3.6 walk.
  - The bathroom and laundry take a back room (8.8 deep, 17 long).
  - The plan has six zones for four rooms, so which two are spare is Residential's and Julie's
    choice. Either way works for the furniture.
- **SH-1:**
  - The living room keeps today's sofa and TV, 3.5 apart, with no coffee table.
  - The kitchen keeps its dining for four, and the bath and laundry room is roomy already.
  - The master bedroom is today's Bedroom 1, with the dressing room's pieces.
  - The other zones join a neighbour or stay spare.
- **The flat:**
  - The living room, kitchen and dining stay one open room, with the lighter living set.
  - The master bedroom is today's Bedroom1, which is roomy for a double against a wall.
  - The bathroom keeps the laundry closet beside it.
  - Bedroom2 joins the bedroom or the living room.

*Where a home is re-planned (TH-1 and SH-1, Julie's choice of 2026-12-21)*, the four room sizes stay.
What the plans need for them first:
- **Master bedroom:** a solid wall at least 13.4 long for the headboard and a bedside table each
  side, with its windows in the side or foot walls.
- **Living room:**
  - a solid TV wall at least 8 long, facing a sofa wall at least 13.2 long (sofa and side table);
  - the two 16.2 apart for the full set, 12.3 for the lighter;
  - the doors along one side, so the walk is a strip at the room's edge.
- **Kitchen:** a solid wall at least 12 long for the run (a window over the sink with its sill at
  3.8 or higher), and dining for four in front with 4.5 between.
- **Bathroom:** a solid wall at least 8.7 for the bath, its window frosted and high.
- **Every room:** doors in its corners, not mid-wall, so the walk runs along one wall.
- **Halls and landings:** 5 wide.
- **Ceilings:** at least 9.5 clear.

**TH-1 is re-planned deeper** (Julie, 2026-12-21: "Make them deeper"). It's about 21.7 wide and
38 deep, 7 a row and 14 townhomes. The stair takes about 9 of the depth on every floor. The turned
bedroom would allow 37.5, but Residential keeps 38 because the back room needs 10.1. Julie
approved the plan at 38 with the floor plans. Interior Design takes the **turned master bedroom**:
- the headboard goes on the neighbour's wall, solid and without a window, the best wall for it;
- its door goes in a corner at the bed's foot.

The room is the master bedroom above, turned round, at the same 16.5 × 17.5. In the table above,
x runs along the neighbour's wall, from the landing wall (0) to the front or back wall (16.5), and
z runs in from the foot wall (0) to the neighbour's wall (17.5). The bed, the bedside tables and
the rug keep their spots. Two things change:
- **The door** is in the landing wall at the foot-wall corner, with its area x 0–5 × z 0–5. It
  opens onto the 4.15 walk beside the bed, and the bed starts at z 6, past the door's area. A
  swinging leaf is hinged on the corner side, so that open it lies flat against the foot wall
  inside its own area. Otherwise it slides, as SH-1's Bedroom 1 does.
- **Wardrobe 1 and Wardrobe 2, the chest of drawers and the dressing table** stay on the foot wall,
  moved along it clear of the door: x 5.1–7.2 and 7.3–9.4, 9.6–13.2, and 13.3–16.3, all at z 0–2.
  That leaves 4 between their fronts and the bed's foot.

Two more things the plan needs:
- **The windows** go in the front or back wall beside the bed (x 16.5), never in the neighbour's
  wall.
- **At a row's open end,** the end home's bed still goes on a neighbour's wall, with that home's
  plan flipped if needed. If not, the end wall stays windowless behind the bed.

### The re-plans' spots (approved, 2026-12-21)

**Julie approved the floor plans** (2026-12-21, through Executive Development: "floor plans are
approved"). The plans approved are Residential's sheets as drawn, with the spots below; the
townhome is 38 deep. Residential's furnished pictures 35–53 were taken on these spots. The
spots stand empty where the catalog has no piece yet: the wardrobes, the chest of drawers, the
dressing table and the table for four (section 5, "Catalog additions"). Until then, the dining
spots take the table for two.

Residential's three re-plans of 2026-12-21 are its sheets 27 (the house), 31 (the flats) and 32
(the townhome). Its write-up is `residential-12ac-replans-2026-12-21.md` in the shared notes.
Interior Design checked every spot against section 2 and the roomy clearances. A script found
no spot overlapping another spot, a door's area, a walk or a hall, and every spot inside its room.
Residential's pictures 33–43 were checked too.

Coordinates are the plans' own: lx across from the left as the sheets draw it, lz back from the
front. A spot is given as lx × lz. These are the changes from the sheets; every other spot stands
as Residential drew it.

**The detached house (sheet 27)**
- **The sofa's end spot is 2.4 wide,** lx 28.9–31.3 × lz 0.7–3.1. It takes the floor lamp (2.4)
  but not the side table, whose pieces are 2.6. The sofa can't move left: the front door's area
  and the 5-wide walk end at 18.3. So the house's living room has a floor lamp there in place of
  the side table.
- **The dining table moves off the side wall** to lx 3.0–9.8 × lz 3.7–8.9, so the chairs on the
  wall side can pull out. Its light moves with it, to (6.4, 6.3).
- **The rug** goes at lx 18.8–30.8 × lz 4.8–15.8, clear of the walk.
- **Upstairs bathroom:**
  - **The toilet was drawn turned.** Its 3.4 depth comes out from the wall and 2.0 runs along it.
    It moves to lx 0.7–4.1 × lz 10.2–12.2.
  - **The washer and dryer move** to the back-left corner, lx 0.7–3.9 × lz 12.7–16.7. At the
    front-left they stood in front of both windows' edges, and they're about 6.6 tall.
  - The basin and the bath stand as drawn.
- **Master bedroom:**
  - The bed, bedside tables, wardrobes and chest stand as drawn.
  - The dressing table or desk doesn't fit on the foot wall. The small front window (over the
    front door) takes its corner, and the window stays where it is so the front keeps its look.
    So it goes in the spare corner off the landing as a desk, lx 20.0–23.0 × lz 17.6–19.6,
    against the bedroom's back wall.
  - The room is 17.5 long, so it takes **two lights**, at (17.5, 8.95) over the wardrobes' side
    and (25.5, 8.95) over the bed, in place of the one at (24.0, 8.95).
- **The spare corners** (downstairs behind the living room, upstairs apart from the desk) have no
  spots. They stay open floor.

**The flats (sheet 31)**
- **The living room takes the sofa and the TV only.**
  - The side table drawn at the sofa's right end, lx 12.2–14.8, stands in front of the balcony
    door (lx 12.9–16.3). That door's area is kept clear.
  - The sofa can't move left: the 11.3 of wall left of the door's area holds the 10.6 sofa and
    nothing else.
  - There's no coffee table either. The 7.1 between the sofa and the TV can't take the table with
    room to sit and 3 in front of the TV.
  - Picture 42's side table and coffee table come out.
- **Master bedroom:**
  - The bed spot is 8.2 × 11.5, as in the other homes: lx 5.8–14.0 × lz 24.5–36.0, its head on
    the back wall and its side against the hall's wall. That leaves 4.8 to walk on the window side
    and 6.5 at its foot.
  - One bedside table, lx 3.2–5.8 × lz 33.4–36.0, clear of the side window.
  - Wardrobe 1 and Wardrobe 2 at lx 1.2–3.3 and 3.4–5.5, and the dressing table at lx 5.7–8.7,
    all on the front wall, lz 16–18, clear of the door's area (from lx 9).
  - The chest of drawers on the side wall, lx 1–3 × lz 20.4–24.0, before the window. That leaves
    2.4 in front of Wardrobe 1, and 2.8 between the chest's end and the bed's foot, the way into
    the walk beside the bed. (Moved 2026-12-24: at lz 18.4–22.0, QA's furnished walk found it 0.4
    in front of Wardrobe 1, which could only be reached from its corner.)
- The kitchen run, the table for four in the dining end, and the lights stand as drawn.
- **Bathroom** (added 2026-12-23, for QA's furnished walk; sheet 31 drew none). The room is lx
  14.4–23.2 × lz 26.4–36, reached by its way in, lx 18.8–23.2 × lz 21.8–26.4:
  - the bath across the back wall, lx 14.5–23.0 × lz 32.4–36.0, under the high frosted window;
  - the basin, lx 14.4–16.5 × lz 26.4–29.4, and the toilet, lx 14.4–17.8 × lz 29.9–31.9, on the
    bedroom's wall, each facing the room, 0.5 apart and 0.5 from the bath;
  - the way in leads straight into 5.4 × 6.0 of clear floor, lx 17.8–23.2 × lz 26.4–32.4, under
    the bathroom's light, and the door's area is clear.
  - The washer and dryer stay in the laundry closet.

**The townhome (sheet 32)**
- **Living room:**
  - The side table drawn at lx 6.2–8.8 stood in the front door's area (to lx 6.9).
  - So the sofa moves right to lx 7.0–17.6 × lz 1.0–6.2, with the side table at its other end,
    lx 17.6–20.2 × lz 1.0–3.6.
  - The coffee table moves to lx 9.8–14.8 × lz 9.1–12.1: 2.9 from the sofa (it was drawn 2.6) and
    3.3 from the TV.
  - The TV moves to lx 8.1–16.1 × lz 15.4–17.5.
  - The armchair is a 5.2 square (it was drawn 4.2), at lx 15.5–20.7 × lz 8.0–13.2.
  - The bookshelf goes on the TV's wall, lx 16.3–20.7 × lz 15.9–17.5.
  - The rug goes at lx 7.0–19.0 × lz 5.1–16.1.
  - The lights stand.
- **WC** (lz 17.9–22.1, to its end wall at lx 14.1): the toilet takes its full 3.4, against the
  back wall, lx 10.7–14.1 × lz 20.1–22.1. The cloakroom basin is on the front wall, lx 11.8–13.0 ×
  lz 17.9–18.9, the same size and way round. That leaves 2.2 to walk to the basin, and both stay
  clear of the door's area, which runs to lx 10.6 (the basin by 1.2).
  - **Moved 2026-12-24:** QA's furnished walk found the toilet at lz 19.3–21.3 left 1.4 to the front
    wall, too narrow for the widest body (1.9 across) to reach the basin.
  - **Moved 2026-12-25 (Residential's proposal, from QA section 19.1):** the basin came 1.1 toward
    the door from lx 12.9–14.1. Flight B's underside comes down toward the end wall, so the largest
    body stops with its front at lx 11.4–11.7, 1.2 to 1.5 short of the old basin. It now stands 0.1
    to 0.4 from the basin, where the headroom is greater.
  - **The cost:** the corner behind the basin, lx 13.0–14.1, is empty floor nobody reaches.
  - **Still to do:** QA walks the stand-in box (11.8, 17.9, 13.0, 18.9) on its next Studio turn.
- **Kitchen:** stands as drawn, with 4.5 between the run and the table.
- **Master bedroom:**
  - The bed, bedside tables, wardrobes and chest stand as drawn.
  - The dressing table moves from the foot wall's front corner to under the front window
    (Bedroom1 window 1, lx 2.0–6.6), at lx 2.8–5.8 × lz 1.0–3.0. In the corner it stood against
    the window's edge. The detached house's old dressing room had its dressing table under a
    window too.
- **Bathroom:** the toilet was drawn turned. It moves to lx 1.0–4.4 × lz 33.1–35.1, past the
  door's area. The bath, the washer and dryer, and the basin stand as drawn. (This takes the
  bathroom door to be at lx 1.4–5.0, as on the first floor.)
- **The garden room and the second bedroom or study** have no spots. They stay open floor.

### Bigger rooms: the houses and block B's flats (Julie, 2026-12-23)

Julie, 2026-12-23: "detached homes: remove the wall highlighted in yellow. we do not need spare
corners we need more space in the rooms. The flats: remove the dining room. we can put a
kitchenette near the kitchen. make the bedroom and bathroom bigger to take up that whole side".
She approved block B's plans the same day ("Approve the plans", to Residential). Residential's
drawings are 59 (the houses) and 60 (block B), and the house walls are on main (0e0c9ac).
Interior Design checked every spot with a script: no overlaps, nothing in a door's area or a walk,
nothing tall at a window, and the widest walk from the front door to each place.

**The detached houses (all nine; drawing 59).** The living room's TV wall and the bedroom's back
wall are gone, and so are the spare corners. The Den's and Study's windows and lights are now the
living room's and the bedroom's (Living 3 and 4, Bedroom1 3 and 4; lights Living 3, Bedroom1 3).
These spots replace the house's living room spots above (the floor lamp at the sofa's end and the
rug), its desk in the spare corner and the note on the spare corners.
- **Living room**, lx 12.8–31.3 × lz 0.7–25.3 (18.5 × 24.6), the walk lx 13.3–18.3 kept clear:
  - **The TV** goes on the right wall, lx 29.2–31.3 × lz 1.5–9.5. It's the only stretch of wall
    long enough without a window.
  - **The sofa** faces it, lx 18.3–23.5 × lz 0.8–11.4, its back to the walk. The 5.7 between them
    meets the roomy lighter set's 5. A coffee table can't go between them: it needs 8.9.
  - **The side table** stands at the sofa's end, lx 18.3–20.9 × lz 11.5–14.1.
  - **A reading corner at the back:** the armchair in the back-right corner, lx 26.1–31.3 ×
    lz 20.1–25.3, facing the front of the room, and the coffee table 2.9 in front of it, lx
    26.2–31.2 × lz 14.2–17.2. The armchair is low, so it can stand in front of the back and side
    windows.
  - **The bookshelf** goes on the back wall, left of its window, lx 18.5–22.9 × lz 23.7–25.3.
  - **Walks:** 4 or more to the bookshelf and the armchair. The narrowest point is 3.8, corner to
    corner between the sofa's end and the coffee table, on the way into the sofa and TV's gap.
  - **No floor lamp or rug spot for now.** The TV stands where the floor lamp was. A rug would fit
    under the TV group, lx 19.0–31.0 × lz 0.8–11.8, if Julie wants one there.
- **Master bedroom**, lx 13.8–31.3 × lz 0.7–17.2, plus its back half, lx 18.7–31.3 × lz 17.2–25.3:
  - The bed, bedside tables, wardrobes and chest stand as before.
  - The desk (the dressing table and stool) goes under the back window (Bedroom1 3), lx 24–27 ×
    lz 23.3–25.3. Its mirror is at one end, as in the townhome.
  - The rest of the back half stays open floor.
- The kitchen and dining, the bathroom and the landing are unchanged.

**Block B's flats (AP-2, 36 × 42; drawing 60; approved).** The dining room is gone. The table for
four stands by the kitchen, and the bedroom and the bathroom take the whole back.
Residential's earlier block B plan (sheet 56, with a dining room) was never approved, and this one
replaces it.
- **Rooms:**
  - The living room and kitchen, lx 1–35 × lz 1–17.6, open to the old hall, lx 14.4–35 × lz
    17.6–23.4.
  - The master bedroom, lx 1–21.4 × lz 23.8–41, with a dressing end, lx 1–14 × lz 18–23.8. Its
    door is in the dressing end's wall to the hall.
  - The bathroom and laundry, lx 21.8–35 × lz 23.8–41 (13.2 × 17.2), with its door at lx 25–28.6.
- **Living room:**
  - sofa lx 1.6–12.2 × lz 1.2–6.4; coffee table 4.4–9.4 × 9.3–12.3; TV 2.9–10.9 × 15.5–17.6;
    armchair 10.1–15.3 × 10.1–15.3.
  - No side table, because of the balcony door, as in block A.
  - The kitchen run, lx 31.8–35 × lz 2–15.
  - The table for four, turned, lx 21.4–26.6 × lz 6–12.8: 5.2 from the run, and 3 clear behind
    the chairs on the sofa side.
  - The bookshelf in the old hall, lx 19.6–24 × lz 21.8–23.4.
- **Master bedroom:**
  - The bed, lx 5.2–13.4 × lz 29.5–41, with a bedside table each side, lx 2.6–5.2 and 13.4–16 ×
    lz 38.4–41.
  - Wardrobes lx 1.2–3.3 and 3.4–5.5 and the dressing table 5.7–8.7, all at lz 18–20, in the
    dressing end, and the chest on the side wall, lx 1–3 × lz 22.4–26.0. That leaves 2.4 in front of
    Wardrobe 1, and the walk beside the bed stays 4. (Moved 2026-12-24 with block A's chest: at
    lz 20.4–24 it stood 0.4 in front of Wardrobe 1.)
- **Bathroom and laundry:** the bath lx 31.4–35 × lz 32.3–40.8, the washer-dryer 31–35 × 23.8–27,
  the basin 21.8–23.9 × 29–32 and the toilet 21.8–25.2 × 34–36.
- **Checks:**
  - Walks of 4 or more from the front door to every door, the kitchen, the bookshelf and both
    sides of the table.
  - 4.2 and 8.0 beside the bed.
  - Well over 5 × 5 clear in front of the bathroom's fittings.
  - The space in front of the TV is reached through the 2.9 between the sofa and the coffee table,
    as in block A.
- **Windows (Residential's):** the back window at lx 16.5–20.4, once the bathroom's, is now the
  bedroom's and has clear glass. The old dining room's, at lx 25–33, is now the bathroom's and is
  frosted.

## 6. The checks

**On disk (Lune, before anything goes in Studio):**
- every kit and package names only slots that exist in its plan, and fills every set place;
- every piece fits its spot at full size (rugs may be drawn smaller, down to 0.75; nothing else is
  shrunk);
- no spot or set overlaps another, a kept-clear area or a wall (a rug may lie under furniture);
- each plan's fullest kit is inside section 4's counts;
- `Config/HomePlans` and the shell builder agree (the same rooms, windows and storeys);
- no id is longer than section 2 allows, no attribute string is over 50 characters, and no instance's
  attributes add up to more than 512 bytes (name + value + 10 each), so none comes near Roblox's
  1,024.

**In Studio (at the end of a turn, never while another session builds), as an existing player:**
a save with furniture, a kit and more than one home, not a blank profile:
- the interior draws inside the shell, with no surface showing through to the outside;
- other players see the blinds; the owner and their guests see in and out; at a glass front,
  passers-by see the shown owner's rooms behind the glass and nobody else's (the proposal);
- walking every room, door, stair and walkway on a phone-sized screen;
- **with several avatar sizes** (Julie, 2026-12-20): the smallest body the avatar settings allow
  (height 0.9, width 0.7), a default body, the largest (height 1.05, width 1, body type 1), and a
  wide bundle body wearing layered clothing. Each goes through every door, hall and stair without
  snagging. Each walks every way between the furniture without passing through a piece, and stands
  beside each bed and at the sofa, the basin and the hob. The camera keeps the avatar in view in
  every room and hall. With the avatar's back to each window and each curtain, the camera never
  gets behind fabric. The interior draws no lowered blind or closed curtain for the player
  inside, and its open curtains hang beside the window;
- **in the furnished rooms, with QA and Residential** (Julie's approval of 2026-12-20): the largest
  avatar wearing a backpack and other accessories, on a real phone as well as Studio's. Also the
  camera on the stairs and in the small rooms (the WC, the en-suite), and two players, an owner
  and a guest, moving through the rooms together. Players pass through each other, so this is
  about how it looks. Every circulation route stays clear with the fullest furniture;
- applying a kit, moving home and visiting write no attribute to the Player, and none past
  512 bytes on any instance;
- the measurements in section 4.

## 7. Julie's decisions (approved 2026-12-19)

1. **Private interiors:** a standard home is seen inside only by its owners and their authorised
   guests; everyone else sees the blinds. A home with floor-to-ceiling windows shows players
   looking in its owner's actual furniture, decorations, finishes and kit, never a generic
   stand-in. Who is shown when several owners of that address are on one server is the proposal's
   question.
2. **Furniture:** each piece is bought separately. Bought furniture stays owned and reusable.
3. **Walls and floors:** Roblox's own materials, in our own colours.
4. **Single beds:** one added to each of the three collections.
5. **Paint and flooring:** bought with cash, each room on its own.
6. **The standard package:** standard walls and floors, a kitchen, a bathroom, laundry, lights and
   blinds. The player's furniture moves with them.
7. **Design Kits:** preview before buying, switch between owned kits that fit the home without
   paying again, and go back to your own interior. Each plan can have several kits.

Still under Julie's review: more furniture collections, the catalog expansion, single premium
designs and their prices.

## 8. Not in this standard

- Prices, levels, buying, renting and moving (the housing plan).
- Which kits and collections are made, and their prices (Julie approves each).
- The visit feature itself (invitations, doors, limits: the property backlog's design), and several
  saved designs per home. This standard already allows both.
- Maplewood's houses: they're customers' homes. The studio keeps today's furniture system; a studio
  kit adds its frame to `Config/HomePlans` without changing the map.
