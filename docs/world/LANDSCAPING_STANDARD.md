# Landscaping standard: performance-conscious planting

*Set 2026-12-18 at the user's request (the Commercial Motors review), and confirmed the same day
for every future commercial, residential and public-space development. It changes nothing already
built without approval: replacing or thinning approved planting needs the user's approval first
(see the performance guide's rule), and planting density is never reduced. The approved changes
so far: the lighter ornamental grass at Motor Row, and the lighter boxwood everywhere (below).*

## What planting costs (measured 2026-12-18, place version 58)

**The two plants used most:**

| Plant | Triangles each | Copies in Westbridge | Where most are |
|---|---|---|---|
| `Boxwood` (clipped shrub) | 2,996 | 798 | Travel Center 137, Transport Academy 136, Junction 114, Sawyer 75, Commercial Motors 44 |
| `ParkGrass` (ornamental grass) | 3,921 | 824 | the creek at the entrance 589, the lake 95, Commercial Motors 43, Travel Center 34 |

**What they add to a view** (Studio playtest, the player's side; each plant type hidden in turn on
the player's side only, then put back):

| View | Triangles | of which grass | of which boxwood | Shadow triangles | of which planting |
|---|---|---|---|---|---|
| Commercial Motors from the Loop | 252,000 | 94,000 | 0 (out of frame) | 4.41M | 2.22M |
| Commercial Motors showroom corner | 159,000 | 67,000 | 0 | 1.29M | 0.58M |
| Travel Center store front | 274,000 | 35,000 | 69,000 | 9.60M | 3.40M |
| Town line from Maplewood | 6.59M | 0.77M | 0.62M | 20.6M | 4.50M |
| Academy yard | 663,000 | 110,000 | 150,000 | 5.62M | 2.08M |

**Three things these numbers show:**
- **Draw calls aren't the problem.** Each plant type is one shared mesh, so 800 copies are drawn in a
  few batches. Hiding every boxwood and every grass clump changed the draw calls by 0 to 2 in every
  view. A lighter mesh saves triangles, not draw calls.
- **Triangles and the shadow pass are the cost.** In these views the two plants are a fifth to two
  fifths of what's drawn, and a fifth to a half of the shadow pass: each plant is drawn a second time into
  the sun's shadow.
- **Plants show at full detail within 250 studs.** Meshes are set to Automatic detail, which only
  simplifies them past 250 studs, so a whole business's planting is drawn at full detail while
  you're at it.

## The standard for new work

1. **Reuse the library's plants.** Use one shared mesh per plant type (`ServerStorage.GrindLineAssets`).
   Never make a one-off copy with its own mesh or texture for one site: each new mesh adds draw
   calls and memory, while copies of the same mesh are almost free to draw.
2. **Triangle budget for each new plant asset.** Shrubs, grasses and flower clumps get at most
   1,500 triangles. A feature plant used once or twice on a site gets at most 4,000. Generated
   plants are made with a triangle limit, and the count is checked before use. The count is
   `#AssetService:CreateEditableMeshAsync(meshPart.MeshContent):GetFaces()` in Studio's command
   bar.
3. **Planting budget for each site, at full detail** (copies × triangles each, trees not counted).
   - A business: at most 200,000. For comparison, Commercial Motors is 300,000 and the Travel
     Center 544,000, both with today's heavier plants.
   - A house lot: at most 30,000.
   - A park or water's edge: planned with the user, view by view.
4. **Trees, by part count** (ASSET_LIBRARY.md):
   - for rows and avenues: `StoreMaple` (2 parts), `StorePine` (2) and `StoreOak` (3);
   - for groups of a few: `StoreBirch` (39) and `StoreWillow` (41, water's edges only);
   - for one or two feature spots, never rows: `StoreDogwood` (211).
5. **Spacing that reads as full without overlap:**
   - a clipped hedge at 2 studs between centres (as Commercial Motors' lot-line hedge);
   - grass clumps 2.5 to 3 apart in a bed's row.
   - Fill a long bed with river rock or mulch between clumps rather than more plants.
6. **Put the density where people look.** Plant fullest at the entrances, the street frontage and
   the customer walks. Along back-of-house sides, use lawn, trees and the odd shrub group rather
   than unbroken shrub rows. This guides new layouts only; built sites stay as approved.
7. **Plant settings** (none of them change the look):
   - Anchored; CanCollide, CanTouch and CanQuery off, so walking, physics and raycasts pass
     through.
   - Collision box only (`CollisionFidelity` Box), as nothing collides with them.
   - Detail on Automatic, never Precise.
   - Shadows stay as approved: trees always cast them. Taking shadows off small ground plants
     would cut the shadow pass by a fifth to a half in the views above. That is a visual change, so it's only
     a proposal and waits for the user's decision.
8. **Every new site reports its planting** with its review:
   - its plant counts by type and its planting triangles against the budget;
   - its planting's share in its performance view (`tools/westbridge-build/PerfViews.luau`).
9. **A lighter version of an existing plant** is only used when it has the same look. It's shown
   side by side with the current one at a normal viewing distance, approved by the user, and then
   swapped everywhere at once, so the town keeps one shared mesh per plant.

## Lighter look-alikes (investigated 2026-12-18)

The candidates are kept in `ServerStorage.LandscapingCandidates`. Pictures are in
`captures/landscaping/` (not committed).

| Candidate | Triangles | Against today's | Looks |
|---|---|---|---|
| `ParkGrassLow1500` | 1,494 | 62% fewer than 3,921 | **A close match**: the same tan plumes and green blades and the same size; a little looser. **Approved and in use** as `ParkGrassLow` (below) |
| `ParkGrassLow800` | 795 | 80% fewer | Too thin (1.4 wide instead of 2.5): reads as thinned |
| `BoxwoodLow600`, `BoxwoodLow1200` | 1,406 and 4,062 | the second is heavier | Darker and spikier; not the same look |
| `BoxwoodLowHint`, `BoxwoodLowHint2` (made from a picture of today's) | 1,068 and 1,200 | 64% and 60% fewer than 2,996 | The right shape and size, but a darker green; not the same look |

**What each would save**, estimated before the swap (triangles; draw calls stay the same):

| View | Lighter grass only | Grass and a matched boxwood at about 1,200 |
|---|---|---|
| Commercial Motors from the Loop | 58,000 (23%), shadows 0.50M | the same on screen; shadows 1.35M |
| Commercial Motors showroom corner | 41,000 (26%) | 41,000 (26%) |
| Travel Center store front | 22,000 (8%) | 63,000 (23%), shadows 2.1M |
| Town line from Maplewood | 0.48M (7%) | 0.85M (13%), shadows 2.3M |
| Academy yard | 68,000 (10%) | 158,000 (24%), shadows 1.3M |

## The lighter ornamental grass: approved and swapped (2026-12-18, version 61)

**Approved** by the user on the condition that its look, size and density match the approved
landscaping. It's `GrindLineAssets.ParkGrassLow` (1,494 triangles, from `ParkGrassLow1500`;
`Scene.luau` places it at the same height, 2.6, as `ParkGrass`).

- **Swapped** at the Travel Center (34 clumps) and Commercial Motors (43), clump for clump: the
  same places, turns and sizes (the builders' grass helper now places `ParkGrassLow`). Nothing was
  removed or thinned. The Travel Center's new planted corner at Commerce Way (5 clumps) and
  Collision & Recovery (19) use it from the start.
- **Not swapped:** the rest of the town (the creek at the entrance, the lake, the warehouses)
  keeps `ParkGrass` until the user asks for it there.

**Before and after** (Studio playtest, the player's side, read twice; the same views just before
and just after the swap, with only the swap and Commercial Motors' ramp changed in between):

| View | Before | After | Saved | Shadow triangles | Draw calls |
|---|---|---|---|---|---|
| Commercial Motors from the Loop | 252,499 | 194,214 | 58,285 (23%) | 4.35M → 3.90M | 151 → 150 |
| Commercial Motors from the Commerce Way corner | 505,600 | 430,326 | 75,274 (15%) | 6.59M → 6.12M | 92 → 92 |
| Travel Center store front | 274,110 | 252,267 | 21,843 (8%) | 9.57M → 9.22M | 164 → 164 |
| Motor Row from above (from the north-west, 120 up) | 1,119,190 | 963,814 | 155,376 (14%) | 17.09M → 16.72M | 360 → 360 |
| Town line from Maplewood | 6,566,235 | 6,529,794 | 36,441 (0.6%) | 21.25M → 21.14M | 643 → 644 |

- The savings are what the estimate said (Commercial Motors from the Loop: 58,000 estimated,
  58,285 measured). The town line hardly moves, as most of its grass is the creek's, not swapped.
- **The grass's own share, read again with Collision & Recovery built** (each plant hidden in turn,
  as in version 59): Commercial Motors from the Loop 94,103 → 43,271; its showroom corner 66,656 →
  25,398, and that grass's shadow 0.45M → 0.20M.

## The lighter boxwood: approved, the town's standard boxwood (2026-12-18)

**Approved** by the user (2026-12-18): "The visual difference is minimal." It becomes **the
standard boxwood for all future development, Cedarbrook included**, and replaces all 834 copies
in the place, each keeping its place, turn, size, colour, texture and the beds' density.

**The import file:** `assets/landscaping/BoxwoodLow.obj` (1,500 triangles), made by
`tools/westbridge-plan/boxwood-obj.luau` from the reduction below, run in Studio. It's already
turned the way Studio's importer expects, so the imported mesh stands as today's does. It carries
no texture: today's texture is put on it in Studio.

**How the user imports it** (Studio, Grind Line Test, edit mode):
1. **File > Import 3D**, choose `assets/landscaping/BoxwoodLow.obj`.
2. Keep the importer's defaults (one mesh, no rig; the file's units are studs). Press **Import**.
3. It lands in the Workspace as a `BoxwoodLow` model (or a MeshPart) at the camera. Leave it there;
   tell Claude it's in. The import uploads the mesh to the user's account.
4. Claude then: puts today's texture and colour on it, compares it with today's side by side,
   saves it as `GrindLineAssets.Boxwood`'s mesh, and swaps every copy at once (the same mesh for
   all, so the town keeps one boxwood). Today's mesh is kept in `ServerStorage.GreyboxReplaced`.

**The comparison** (`captures/landscaping/boxwood-reduced-comparison.png`, today's and the
reduced one side by side; `boxwood-reduced-in-the-hedge.png`, the reduced one in a hedge row
between today's): at a normal viewing distance they read the same.

**What it is:** today's boxwood mesh, simplified (`tools/westbridge-plan/boxwood-reduce-studio.luau`,
quadric edge collapse): **1,500 triangles instead of 2,996**, the same size and outline, wearing
today's own texture (asset 78975834484674), so the same colour and leaf pattern. At 1,200 the
texture starts to smear, so 1,500 is the floor.

**What it saves** (estimated; read again after the swap): about half of each view's boxwood share, for example the Travel Center
store front 54,000 of its 108,000 (with Collision & Recovery's beyond it), the Academy yard 75,000
of 150,000 and the town line 0.31M of 0.62M, with the boxwoods' shadows halved too.

## The lighter phlox and catmint: approved for the homes' window boxes and the houses' back beds (2026-12-22, 2026-12-24)

**The candidates** were made on 2026-12-20 for Julie's lighter window boxes (via Residential), the
way `ParkGrassLow1500` was: generated with a 1,500-triangle limit at today's size, some from a
picture of today's plant. They're kept in `ServerStorage.LandscapingCandidates`. Pictures are in
`captures/landscaping/flowers-phlox.jpg`, `flowers-catmint.jpg` and `flowers-alyssum.jpg` (not
committed).

| Candidate | Triangles | Against today's | Looks |
|---|---|---|---|
| `ParkPhloxLowHint` | 1,466 | 63% fewer than `ParkPhlox`'s 4,000 | **A close match**; 1.79 × 1.66 × 1.76 against 1.79 × 1.80 × 1.83 |
| `ParkCatmintLowHint2` | 1,493 | 62% fewer than `ParkCatmint`'s 3,944 | **The closest**: the same habit, a little warmer and pinker; 2.07 × 1.60 × 2.06 against 2.26 × 1.60 × 2.26 |
| `ParkPhloxLow1500`, `ParkCatmintLow1500`, `ParkCatmintLowHint` | 1,336, 1,450, 1,500 | | Not a match: too short (0.94), a solid cartoon mound, browner |
| `ParkAlyssumLow1500`, `ParkAlyssumLowHint`, `…Hint2`, `…Hint3` | 1,500 each | against 3,998 | Not a match: flatter or smaller, the flowers round the rim and a green top. Today's `ParkAlyssum` stays |

**Approved** by Julie (2026-12-22, to Residential: "go with the lighter boxes") **for the
townhomes' window boxes only**. In the library they're `GrindLineAssets.ParkPhloxLow` (from
`ParkPhloxLowHint`) and `GrindLineAssets.ParkCatmintLow` (from `ParkCatmintLowHint2`). `Scene.luau`
places them at the same heights as today's, 1.8 and 1.5. Residential's builder puts them in the
window boxes with today's `ParkAlyssum`.

They went into Studio's library on 2026-12-23 as copies, so the candidates stay where they were.
Each copy keeps `Triangles` and `Match`. `Candidate` is dropped and two attributes are added:
`LookAlikeOf` (`ParkPhlox` or `ParkCatmint`, as on `ParkGrassLow`) and
`UseOnly` = "townhomes' window boxes (2026-12-22)". `Scene.place` gives them heights of 1.80 and
1.50, the same as today's.

**Also approved for the detached houses** by Julie (2026-12-24, via Residential, with the lighter
window boxes on houses 3, 6 and 9 and evenly spaced back beds on all nine houses): `ParkPhloxLow` and
`ParkCatmintLow` in the window boxes of houses 3, 6 and 9, and `ParkCatmintLow` in all nine houses'
back beds. Residential's builder places them. `UseOnly` changes in the next World Studio turn (at
most 50 characters):
- `ParkPhloxLow`: "window boxes: townhomes, houses 3, 6, 9 (12-24)";
- `ParkCatmintLow`: "boxes: townhomes, houses 3, 6, 9; house back beds".

**Not swapped:** every other bed in the town keeps `ParkPhlox` and `ParkCatmint`. Nothing else
changes over to them until Julie asks.

## Backlog: other repeated plants worth lightening (recorded 2026-12-18)

The user's direction (2026-12-18): apply the same approach to other frequently repeated
landscaping where a large cut keeps the look, **without delaying Motor Row**. Nothing here is
changed until it's shown side by side and approved, one plant at a time, as the boxwood was.
Counted in the place (copies of each shared mesh in the Workspace, and triangles read in Studio,
2026-12-18), largest total first. Totals are for the whole place; each view draws only its share.

| Plant | Copies | Triangles each | In all | Next step |
|---|---|---|---|---|
| The blossom clusters on `StoreBlossom` and `StoreDogwood` (Maplewood's flowering trees) | 1,920 + 1,920 + 1,424 | 1,500 (`BlossomCluster`), 600 (`BlossomPink`, `BlossomWhite`) | 4.88M | **The largest.** `BlossomCluster` to about 600 like the others would save 1.7M. Trees' shadows stay on |
| `ParkGrass` (ornamental grass, where it isn't swapped yet) | 747 | 3,921 | 2.93M | `ParkGrassLow` (1,494) is already approved at Motor Row; using it at the creek, the lake, the warehouses and the park saves 1.81M, with the user's go-ahead |
| `Boxwood` | 834 | 2,996 | 2.50M | **Approved:** the lighter boxwood (1,500) saves 1.25M (above) |
| `ParkAlyssum` (flower clump) | 317 | 3,998 | 1.27M | to about 1,500 like the boxwood: saves 0.79M |
| `ParkCatmint` | 211 | 3,944 | 0.83M | the same: saves 0.52M |
| `ParkPhlox` | 119 | 4,000 | 0.48M | the same: saves 0.30M |
| `ParkSalvia` | 99 | 4,000 | 0.40M | the same: saves 0.25M |
| `StoreMaple` | 95 | 3,592 leaves, 4,966 trunk | 0.81M | trees: only if the look holds |
| `StoreBirch`'s leaf balls, `StoreOak` | 900 and 94 | can't be read | | marketplace meshes not on the user's account: they can't be read or simplified, only replaced, so they stay |

The four flower clumps are 4,000 triangles each, at the top of a feature plant's budget (rule 2),
and used in beds by the hundred: after the blossoms and the grass, they're the best next step.
Maplewood's tree line isn't on this list: those trees are never moved or changed.

## Collision & Recovery's planting (2026-12-18, version 61)

The first site planted to this standard from the start.

| Plant | Copies | Triangles each | In all |
|---|---|---|---|
| `Boxwood` | 36 | 2,996 | 107,856 |
| `ParkGrassLow` | 19 | 1,494 | 28,386 |
| **Planting** | | | **136,242 of the 200,000 budget (68%)** |
| `StoreBirch` (trees, not counted) | 3 | | along the yard's south strip |

- **Where:** full at the street frontage, round the accessible space and along the reception's
  west walk. Lawn and three birches along the back. Inside the reception, one house plant.
- **Changed before submitting** (its own planting, not yet approved): two street maples came out
  of the frontage bed, as they hid the whole building from Commerce Way (Commercial Motors has
  none there either); the maples planned for the south strip became birches, as the maples'
  crowns hung over the yard; and two birches by the reception came out, as their leaves grew
  through the wall into the staff room. Shrub and grass beds fill those spots.
- **Its share in its views** (hidden on the player's side only, read twice): from Commerce Way
  83,000 of 6.22M triangles (1.3%; the view is mostly the town beyond the building); over the yard
  99,000 of 0.92M (11%); along the west side 60,000 of 3.09M (2%). Shadows 0.65M to 0.80M. Draw
  calls: 1.

## Westbridge Auto Service's planting (2026-12-18, version 67)

Planted to this standard from the start, with the lighter grass. The boxwood is today's until the
lighter boxwood is imported; then these 56 change with all the others (the town now has 890).

| Plant | Copies | Triangles each | In all |
|---|---|---|---|
| `Boxwood` | 56 | 2,996 | 167,776 |
| `ParkGrassLow` | 15 | 1,494 | 22,410 |
| **Planting** | | | **190,186 of the 200,000 budget (95%)** |
| **With the lighter boxwood** (56 × 1,500) | | | **106,410 (53%)** |

- **Where:** the street frontage bed (clipped boxwood and grass clumps), round the accessible
  space and along the office walk, and a tidy hedge on the side lot lines. No trees.
- **The red maple the concept showed is left out** (the user asked for it to be checked): the
  smallest maple's crown is about 12 wide from under 2 high. By the driveway it would hang over the
  sidewalk and customer space 1, block a driver's view of the walk while turning in, and hide the
  SERVICE blade sign. The frontage bed is planted instead.
- **Its share in its views** (hidden on the player's side only): from Commerce Way 168,000 of
  4.87M triangles and 2 draw calls; over the yard, none (it's all at the front).

## Economy Motors' planting (2026-12-18, versions 76 and 77)

Planted to the approved design, with the salvia, phlox and alyssum the user chose to keep (no new
flower assets). The boxwood is today's until the lighter boxwood is imported; then these 50 change
with all the others.

| Plant | Copies | Triangles each | In all |
|---|---|---|---|
| `Boxwood` | 50 | 2,996 | 149,800 |
| `ParkGrassLow` | 25 | 1,494 | 37,350 |
| `ParkSalvia` | 4 | 4,000 | 16,000 |
| `ParkPhlox` | 5 | 4,000 | 20,000 |
| `ParkAlyssum` | 9 | 3,998 | 35,982 |
| **Planting** | | | **259,132: 130% of the 200,000 budget** |
| **With the lighter boxwood** (50 × 1,500) | | | **184,332 (92%)** |

- **Where:** the frontage beds either side of the driveway (salvia at the back, phlox, alyssum along
  the kerb, grass at the ends); the planted strip between the east display row and the walk (the
  lighter grass, mulch between); and the clipped hedge along Premier Automotive's side, the whole
  lot line. No trees on the frontage: they'd hide the cars.
- **Over the budget until the lighter boxwood is imported.** The hedge alone is 149,800, and the
  flowers are the library's heaviest plants (4,000 a clump). The approved design keeps both, so the
  rest was spaced instead.
- **Changed before submitting** (its own planting, not yet approved): as first planted, the beds
  and the strip came to 394,672 triangles (197%). The flowers are now spaced with mulch between them
  (18 clumps), and the strip holds the lighter grass only. The plants were also set back and the
  salvia made a little smaller (0.82), so they stay inside their kerbs: as first planted they spilled
  0.8 into the first display spaces and 0.6 onto the walk.
- **Its share in its views** (hidden on the player's side only): from Gateway Drive, as first
  planted, 393,000 of 3.28M triangles; spaced, the view fell by about 140,000 (3.13M to 3.14M).

## Premier Automotive's planting (2026-12-18, version 82)

Planted to the approved design: quiet, premium and mostly low, so every car on show can be seen. No
new assets. The boxwood is today's until the lighter boxwood is imported.

| Plant | Copies | Triangles each | In all |
|---|---|---|---|
| `Boxwood` | 19 | 2,996 | 56,924 |
| `ParkGrassLow` | 28 | 1,494 | 41,832 |
| **Planting** | | | **98,756: 49% of the 200,000 budget** |
| **With the lighter boxwood** (19 × 1,500) | | | **70,332 (35%)** |
| `StoreMaple` (not counted: a tree) | 1 | | |

- **The sign bed** (granite-edged, at the west end of the frontage): the red maple behind the
  granite monument sign and 7 low grasses. The maple is the library's `StoreMaple` at 0.43 (about 9
  high, its crown about 13 across), its outer leaves tinted deep red (196, 70, 58) on this copy
  only. It stands inside its bed. No leaf or branch is over the walk, the first display space, the
  aisle or the sign. Its crown starts 6.0 behind the sign, which is 5.1 high. Only its trunk is
  solid.
- **The frontage:** 19 clipped boxwood, one every 2, kept low (0.78 to 0.84) so the cars on show
  stand clear above them, with grasses in front along the sidewalk.
- **The bed by the lane and the strip east of the showroom:** grasses only; the strip is lawn with
  4 grasses.
- **Its share in the views:** not read on its own. Hiding Premier's Site, Lot and Signs together
  (the planting with them; on the player's side only) made a negligible difference to the
  showroom's view.
