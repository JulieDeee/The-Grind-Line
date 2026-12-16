# Asset library

Everything we can reuse when building a new area. Update this list whenever something new proves itself.

There are two places things live:

- **The kit** (`src/kit`, in Git). Rojo syncs it to `ServerStorage.GrindLineKit`. It is code that builds houses, yards and placements.
- **The asset store** (`ServerStorage.GrindLineAssets`, in the place file only, not in Git). It holds meshes from the Creator Store and from Studio's AI generator. It is backed up by place versions. Before anything risky, also save a local `.rbxl` copy in `backups/`.

Rebuild the benchmark scene in Studio (Edit mode, command bar or MCP):

```lua
local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Scene).build(); kit:Destroy()
```

Cloning the kit gets around Roblox's module cache, so edits show up straight away.

## The kit (`src/kit`)

| Module | What it gives you |
|---|---|
| `Build` | The shared palette (cream siding, white trim, navy shutters, glass, warm gray concrete, mulch, asphalt) and finishes (siding, brick, shingles, plaster, hardwood). `Build.part` makes an anchored part with a color and finish in one call. |
| `Pieces` | Windows (recessed, with casing, sill, muntins, louvered shutters and a soft shade strip in the recess), paneled doors and railings. |
| `Colonial` | The two-story colonial house: walls with openings, a porch with columns, railing, rake trim and lights, a roof, and a furnished interior. Working doors use `DoorService` (tag `Door` plus a `Hinge` part). `Colonial.build(parent, origin, style?)`. |
| `Home` | One builder for plan-based designs: `Home.Ranch` (one story, picture window, covered porch, chimney), `Home.CapeCod` (steep roof, two dormers, small porch, chimney) and `Home.Garage` (one car, paneled overhead door). Eight color schemes in `Home.Colors` (Cream, Sage, Sky, Gray, White, Butter, Tan, Rose). `Home.build(parent, origin, plan, colors, number?)`. Also `Home.number` (brass house number plaque) and `Home.faceFrame`. |
| `Maplewood` | Builds `Workspace.Maplewood` on the map's lots: house, garage, walk to the steps, shading and 2 to 5 trees per lot. Design and colors per lot are in `Maplewood.Houses`. Rebuild: `local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Maplewood).build(); kit:Destroy()`, then save the place. |
| `MaplewoodLots` | Plain data shared by the kit and the map generator: each lot's design and colors, each design's front wall, flower beds (set against the house) and where the lawn ends. |
| `Storefront` | Shop fronts on the `Home` builder. Adds two opening kinds: `display` (big shop window: paneled bulkhead, sill, mullions, transom lights, warm display light) and `shopdoor` (recessed entrance: glass side lights, tiled floor, soffit downlight, glass door that opens). Also `sign`, `stripedAwning`, `canopy`, `portico`, `crossGable`, `gableWindow`, `windowBox`, `planter`, `interior` (lit sales floor), `counter` (with an invisible `PurchasePoint`) `solidWall` and `solidFront` (plain invisible collision around a cut-out wall's openings, any number of floors). |
| `Park` | Builds `Workspace.Park`, Maplewood Park on the map's lawn: a brick-edged paver promenade from the sidewalk, a round fountain plaza (stone basin, generated fountain, water spray), a loop path, a path to the gazebo and a side path past the apartment, natural flower beds, shade trees and birches, benches, black lamps and a framed sign on stone piers. Rebuild: `local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Park).build(); kit:Destroy()`, then save the place. |
| `Skyline` | Builds `Workspace.Skyline`, the distant city: three rows of glass, round, slab, stone setback and brick buildings 700 to 1150 studs north, hazed by distance, each merged into a few solids, and the signature tower (attribute `Landmark = "SignatureTower"`). `Skyline.build({ 3 })` rebuilds one row. |
| `Apartment` | Builds `Workspace.Apartment`, the player's building: two stories of sage siding, a floor band, a front gable over the middle, a gabled porch three steps up, the sign, window boxes and flower beds. It is the shell around the map's studio (floor, furniture, furniture slots, light, spawn), which stays in `tools/build-map.luau`. Rebuild: `local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.Apartment).build(); kit:Destroy()`, then save the place. |
| `MainStreet` | Builds `Workspace.MainStreet`: Maple Market, Spoke & Pedal and Threads on the map's shop sites, dressed inside and out. Each shop is a model with `ShopId`; its counter has a `PurchasePoint` part (`ShopId`, `Purpose`) for the Shopping app. Also builds the street in front (`MainStreet.street`): expansion joints in the plaza and sidewalk, streetlights, sidewalk planters, and planted strips in the gaps between shops. Rebuild: `local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.MainStreet).build(); kit:Destroy()`, then save the place. |
| `CommunityCenter` | Builds `Workspace.CommunityCenter` facing Maple Ave: a two-story brick center block with a white columned portico, pediment, gilded name board, cupola with clock, and two one-story brick wings (Training Center north, Certification Office south) joined by cased passages. Lobby desk, job board, classroom, testing carrels. Grounds: brick forecourt, benches, flagpole, monument sign, lamps, foundation beds, a walk from the Main Street path to the south door. Invisible `ServicePoint`-style parts carry `PlaceId = "CommunityCenter"` and a `Service` attribute for the future features. Rebuild: `local kit = game.ServerStorage.GrindLineKit:Clone(); require(kit.CommunityCenter).build(); kit:Destroy()`, then save the place. |
| `Lot` | A yard around a house: lawn, walk, driveway, raised flower beds with a sandstone border, and named spots for trees, the mailbox and lanterns. Job sites carry `JobType`, `Address` and `SitePart` attributes, so `JobService` picks them up. |
| `Shade` | Soft shading that adds depth (Roblox has no ambient occlusion): `Shade.strip`, `Shade.house` (foundation, ground and eaves) and `Shade.porch`. |
| `Scene` | Places store assets. `Scene.place(parent, name, cframe, scale?)` sizes a model by height, sets it on the ground, sinks it (to hide roots) and adds collision. Each asset's settings are in its `ASSETS` table. |
| `Trees` | Older part-built round trees. These are not used any more; keep them for low-graphics fallbacks. |

## Asset store (`ServerStorage.GrindLineAssets`)

| Group | Assets | Notes |
|---|---|---|
| Trees | `StoreBirch`, `StoreMaple`, `StoreOak` (a spreading tree), `StorePine`, `StorePine2`, `StoreDogwood`, `StoreBlossom` | Creator Store leaf trees, normalized: pivot at the base center, no scripts. Dogwood and Blossom are the maple and spreading tree with generated flowers added. `MapMaple` and `MapBirch` are the older code-grown trees. `StoreWillow` (Westbridge, 12.3) is a weeping willow from the Creator Store (model 357507083, 41 parts), for water's edges only. **Part counts matter:** `StoreMaple`, `StorePine` 2, `StoreOak` 3, `StoreBirch` 39, `StoreWillow` 41, but `StoreDogwood` 211, so the dogwood is for a few feature spots, never rows. |
| Flowers | `Foxglove`, `Cosmos`, `Daisies`, `Geraniums`, `Asters`, `Petunias`, `Alyssum`; `BlossomWhite`, `BlossomPink`, `BlossomCluster` | AI-generated clumps for beds; the blossoms are for trees. `Salvia` is in `TreeCandidates` because it renders badly. |
| Shrubs | `Boxwood`, `Hydrangea` | |
| Yard | `Mailbox`, `Lantern` | |
| Furniture | `Sofa`, `Armchair`, `DiningSet`, `HousePlant` | |
| Tableware (shared, the `Tableware` folder) | `TablewareGoblet` (water goblet), `TablewareFlute` (champagne flute), `TablewareFork`, `TablewareKnife`, `TablewareSpoon` | AI-generated and approved at The Copper Spoon (2026-12-16) for every Westbridge restaurant, hospitality business and event venue. Each is one MeshPart: the glasses one piece each (bowl, stem and foot), clear glass at 25% transparency with no image; the cutlery lies flat, its head toward -Z. Lay a table with `Hospitality.placeSetting` (`tools/westbridge-build/Hospitality.luau`), never copies. |
| Shops | `CrateApples`, `CrateOranges`, `CrateGreens`, `CrateLemons`, `GroceryShelf`, `Bicycle` (cream cruiser), `BikeSport` (black and orange road bike), `Mannequin`, `ClothingRack`, `Bench`, `StreetLamp` (black cast iron, 13 studs) | AI-generated for Main Street. Bikes are long along Z. |
| Park | `Gazebo` (white octagonal, 17 studs), `ParkFountain` (two-tier stone, 9 studs), `ParkAlyssum`, `ParkCatmint`, `ParkPhlox`, `ParkSalvia`, `ParkGrass` (fountain grass), `ParkHydrangea` (white) | AI-generated for Maplewood Park. The flowers are realistic clumps of about 4,000 triangles in a quiet palette. The gazebo uses invisible collision from `Park.luau`, not its own. |
| Playground | `PlayStructure` (wooden tower, green roof and slide, 12 studs), `SwingSet` (green A-frame, two swings), `SpringRider` (ladybug) | AI-generated for the Maplewood Park playground. |
| Scenery (`ReplicatedStorage.Scenery`) | `Butterfly` (monarch, 0.9 studs across) | AI-generated, with `LeftWing`, `RightWing` and `Body` as separate pieces so the wings can beat. Used by `SceneryController`; kept in ReplicatedStorage because every screen clones it. |
| Not used | `TreeRound`, `TreeOval`, `RefMaple`, `RefBirch`, `RefOak`, `RefPine`, the `TreeCandidates` folder | Kept for reference. Ask before deleting. |

## Game props (`src/shared/Config/Props.luau`)

Job and street props loaded by asset ID when the game starts (`PropService`): mowers, garden tools, car-wash gear, parked cars (the store sedan in six colors), lanterns and more. Map parts with a `Prop` attribute are placeholders that become these props.

**Home furniture (Milestone 7.2, 2026-12-12):** 36 AI-generated pieces, one prop each, named as the catalog id (`ModernComfortSofa`, `UrbanLivingTV`, …). The list, looks and sizes are in [HOME_CATALOG.md](../gameplay/HOME_CATALOG.md); the mesh and texture ids are in `Props.luau`.
- Made with `furniture(...)` (one mesh) or `tvSet(...)` (a collection's console plus the shared flat-screen, `TV`).
- They are `onDemand`: built once on the server into `ServerStorage.HomePieceMeshes` (after the world is ready) and sent to one player's screen only when needed. They are not in `ReplicatedStorage.PropMeshes`.
- Rugs (Urban Living, Natural Retreat) were generated standing up and are laid face up (`FACE_UP`).

**Clothing (Threads, Milestone 7.3, 2026-12-12):** all 15 pieces and the level 10 cap. Every asset id is in [CLOTHING_DESIGNS.md](../gameplay/CLOTHING_DESIGNS.md) (Assets); the samples are listed here.
- `ThreadsBaseballCap`: navy cap, AI-generated (mesh 130623540901047, texture 127768033413020). Brim toward −Z.
- `ThreadsEverydayRunners`: one white runner with navy accents, AI-generated (mesh 130502869989647, texture 72612805723497), worn on both feet. Toe toward −Z.
- Both are `furniture(...)` props in `Props.luau`, loaded on demand into `ServerStorage.HomePieceMeshes` like the home pieces; the server's `Dresser` clones them onto characters.
- Denim Jacket: a classic shirt template (585×559) drawn with C#, image `rbxassetid://99946595352237`, in `Lifestyle.ART`. The tee, work shirt, hoodie and leather jacket (shirt templates) and the jeans (pants template) are drawn the same way.
- The other 3D pieces (`ThreadsSunglasses`, `ThreadsHiVisVest`, `ThreadsCanvasBackpack`, `ThreadsBeanie`, `ThreadsPerformanceRunners`, `ThreadsWristwatch`, `ThreadsEliteRunners`, `MaplewoodProfessionalCap`) are `furniture(...)` props the same way. Front toward −Z.
- **Saved looks (`ServerStorage.PropLooks`, in the place, not in git):** a `SurfaceAppearance` per look, copied onto a prop's part when its Props entry names it (`withLook`). `ThreadsBeanie`: colour map 110914001934765 tinted charcoal (Color 160, 166, 178). Back it up before deleting anything in `ServerStorage`.
- Rejected generations (not used): a royal-blue cap with a red leaf (mesh 132007927846573), a runner with three side stripes (mesh 122542414276776).

## Screenshots

`docs/visual-benchmark/` holds the benchmark house from each angle. They are the reference for what "current quality" means when we upgrade older areas.
`docs/mainstreet/` holds Main Street, the standard for commercial buildings.
`docs/apartment/` holds the apartment building.
`docs/park/` holds Maplewood Park and the skyline.
`docs/communitycenter/` holds the Community Center, the standard for civic buildings.
