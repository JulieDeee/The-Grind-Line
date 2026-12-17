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
| Trade products (shared) | `TradeFaucet` (kitchen faucet), `TradeSinkDisplay` (sink and vanity display), `TradeDrill` (cordless drill), `TradeCircularSaw`, `TradeToolbox`, `TradeHammer`, `TradeWrench`; `SawyerWireReel` (cable reel), `SawyerCementPallet`, `SawyerLadder` (stepladder), `SawyerWheelbarrow`, `SawyerMixer`, `SawyerCompactor` and `SawyerGenerator` (rental machines), `SawyerToilet`, `SawyerVanity`, `SawyerWaterHeater` | Approved at Sawyer Lumber & Building Supply (2026-12-16) for future construction, electrical, plumbing, landscaping and property-maintenance jobs and businesses. Studio-generated, one mesh each, no scripts. Each carries `Item` (what it is), `Trades` (who uses it) and `FirstUsed`. The displays built from these (faucet stands, fittings, cable, conduit, breaker panels, the switch board, drywall and insulation stacks, power-tool and hand-tool displays) are functions in `TradeProducts.luau` (`tools/westbridge-build/`), so a new business lays them with one line each. |
| Loose materials (shared) | `TradePileSand` (construction and paving), `TradePileGravel` (driveways, pathways and drainage), `TradePileMulch` (residential and commercial landscaping), `TradePileTopsoil` (gardening, planting and lawn installation); the shapes `TradePileCone` (sand, gravel) and `TradePileMound` (mulch, topsoil) | Approved at Sawyer (2026-12-16). Each pile is one MeshPart, 4.9 × 6.6 at its approved height, with its look; `Item`, `Use` and `Trades` say what it's for. In the builders, `TP.Piles` holds each material's look, shape, height and use, and `TP.pile` lays a heap at any size. For landscaping and construction businesses, yards and job sites. |
| Event equipment (shared) | `EventChiavari` (gold chiavari wedding chair), `EventBanquetChair` (padded banquet and conference chair, charcoal on chrome), `EventChairStack` (stacked banquet chairs), `EventChairCart` (chair transport cart), `EventTableCart` (folding banquet-table cart), `EventCocktailTable` (high table in a white spandex cover), `EventArch` (the ceremony arch: ivory chiffon and a garland of roses, hydrangeas and eucalyptus, 5.8 × 5.8), `EventArchGarland` (the first, more open arch), `EventFlowerWall` (rose and hydrangea flower-wall backdrop), `EventCenterpiece` (low dome of blush roses on a gold footed bowl), `EventTentPallet` (modular tent kit), `EventDanceFloorCart`, `EventStageCart`, `EventRoadCase` (equipment transport case), `EventGlassRack` (protective glassware crate) | Approved at Lakeside Event Rentals (2026-12-17) for weddings, corporate conferences, community events, private parties and luxury galas in every town. Studio-generated, one mesh each, no scripts; each carries `Item`, `Events` and `FirstUsed`. The banquet chair, the new arch, the flower wall and the centrepiece came with the finishing pass (2026-12-17). Place them with `EK.prop` (`EventKit.luau`, `tools/westbridge-build/`). |
| Event equipment built from parts (shared, `EventSet…` and `Event…`) | `EventRoundTable` and `EventBanquetTable` (fitted floor-length ivory cloths), `EventRoundTableBlack` and `EventBanquetTableBlack` (the same in black, for corporate events and evening celebrations; 2026-12-17), `EventFoldingTable`, `EventFrameTent` and `EventFrameTentWalled` (20 × 10, two bays), `EventStage` (8 × 4 portable decks with steps), `EventDanceFloor` (12 × 12), `EventLectern` (podium), `EventScreen` (projection screen), `EventUplight`, `EventFestoon` (festoon lights), `EventDishCrates` and `EventGlassRacks` (on crate dollies) | Saved once at the origin by `EK.saveLibrary` (base centred on the pivot, front to −Z) so any builder places them like a generated piece. Every size is also a one-line function in `EventKit.luau` (`EK.roundTable`, `EK.banquetTable`, `EK.frameTent`, `EK.stage`, `EK.danceFloor`, `EK.lectern`, `EK.screen`, `EK.uplight`, `EK.stringLights`, `EK.crateStack`, `EK.roadCase`). The lectern and festoon lights are built from parts (generation was unavailable for them). Festoon bulbs glow without light objects, so they cost nothing from a building's light budget. |
| Complete event setups (shared, `EventSet…`) | `EventSetCeremony` (wedding ceremony: the arch, a white aisle runner, 24 chiavari chairs in four rows; 26 parts), `EventSetWeddingTable` (round table for six in ivory, chiavari chairs, the Copper Spoon place settings, the rose centrepiece; 69), `EventSetGalaTable` (luxury gala: round table for eight in the smooth black, gold chairs, champagne napkins; 91), `EventSetConferenceRow` (dressed 8-stud table, four banquet chairs, notepads and water; 15), `EventSetConferenceStage` (corporate conference: stage with steps, lectern, projection screen, two uplights; 13), `EventSetCommunityLunch` (two banquet tables in ivory with a sage runner, ten banquet chairs, place settings; 116), `EventSetCocktail` (three high tables with champagne; 9), `EventSetPrivateParty` (frame tent with festoon lights, a 6 × 6 dance floor, three cocktail tables; 54) | One for each kind of event the towns will hold, the guests on the −Z side. Larger events combine them: a wedding is the ceremony, then wedding tables round a dance floor under a tent; a gala is gala tables round a stage and dance floor; a conference is the stage with conference rows (classroom) or banquet-chair rows (theatre, `EK.chairRow`). The functions that build them take colours and sizes (`EK.weddingTable` with `r`, `n`, `cloth`, `top`, `napkin`; `EK.conferenceRow` with `cloth`, `runner`, `chair`; `EK.cocktailGroup` at any points), so a venue changes the theme in one line. **Tablecloths (linen options, approved 2026-12-17):** `EK.Cloth.ivory` (rgb 238, 230, 214, smooth: a shade deeper than the porcelain, so plates, glasses and napkins read on it under a bright chandelier; Lakeside's wedding display), `EK.Cloth.black` (rgb 24, 24, 27, smooth with a faint satin sheen, reflectance 0.04; corporate events and evening celebrations) and `EK.Cloth.white`; pass one as both `cloth` and `top`. Never the Fabric material on a tablecloth: it greys light cloths and turns a black one a rough dark brown. |
| Trade vehicles | `BoxTruck` (18.5 long), `PickupTruck` (12 long) | Studio-generated parked props (no driving), first used at Sawyer. The utility trailer is built from parts in `Sawyer.luau`. |
| Academy fleet (site 36) | `AcademyDayCab` (day cab, 16.3 long), `AcademyPup` (28-ft pup trailer, 28.05 long and 13.5 high), `AcademyBoxTruck` (30.8 long), `AcademyCone` (traffic cone) | Made for the Transportation & Logistics Academy (2026-12-17). Parked props: no driving, no seats or scripts. The day cab is generated and scaled up 1.1; `TrailerFrontFromFront` (11.5) says where a pup's front sits behind it. The box truck is the generated box truck cut into its parts, its cargo box lengthened to 26 and its rear wheels moved back. The generator only makes short, boxy shapes, so the pup is that box truck's white cargo box (28 × 10) on its rear wheels, with the rails, suspension, landing gear, underride bar, reflective tape and tail lights built from parts (`KingpinFromFront` 3). The livery is added by `Academy.luau`. |
| Academy library (site 36, saved 2026-12-17 for future towns) | Vehicles: `AcademyFleetVan` (the game's van with STUDENT DRIVER plates), `AcademyFleetBoxTruck` (26-ft, Class B), `AcademyFleetRig` (day cab and 28-ft pup, Class A), all in the academy's livery. Warehouse: `AcademyForklift` (3.9 × 10.85, mast 7.9; body, mast and carriage separate), `AcademyPalletJack`, `AcademyPalletRack` (a loaded 18-long run, two 9-stud bays, three levels), `AcademyPallet` (4.0 × 3.4). Training: `AcademyDrivingSimulator`, `AcademyFlatbedDeck` (the cargo securement trainer), `AcademyGearRack` (straps, chains, binders). Stair: `AcademyHalfLandingStair` (15 between floors, two flights of 12 risers of 0.625 on 0.92 goings, 4 wide, glass guards and handrails; walked by a player without jumping). Posters: `AcademyPosterPreTripInspection`, `AcademyPosterCargoSecurement`, `AcademyPosterTruckBlindSpots`, `AcademyPosterForkliftSafety`, `AcademyPosterLoadCapacity` (3 × 4.2, framed) | Copies of the built pieces made by `Academy.saveLibrary(ServerStorage.GrindLineAssets)`: pivot at the centre of the footprint at floor level, facing as built, the academy's station marks taken off. Each carries `Source`, `LibraryKind` and `About`. No scripts. Parked props: nothing drives or lifts yet. The forklift, pallet jack, rack and pallets are also built in code by `CPKit.luau`; the stair's code is the academy's own (it needs the floor heights and the well), so for another building copy the model or follow its numbers. Lettering keeps the academy's draw distances until a builder's `WB.finish` sets them where it's placed |
| Commercial whiteboard (code) | `TP.whiteboard(parent, name, cframe, width, height, title, entries)` and `TP.writeBoard(model, title, entries)` | Approved at Sawyer's contractor counter (Today's Orders, 2026-12-16): thin charcoal frame, white board, marker tray, markers and eraser, 9 parts. `writeBoard` rewrites the title and up to 5 entries (shrunk together to fit, never wrapped), ready for live supplier orders and delivery assignments. Its words are stored as the board's `Title` and `Entries` attributes. |
| Shops | `CrateApples`, `CrateOranges`, `CrateGreens`, `CrateLemons`, `GroceryShelf`, `Bicycle` (cream cruiser), `BikeSport` (black and orange road bike), `Mannequin`, `ClothingRack`, `Bench`, `StreetLamp` (black cast iron, 13 studs) | AI-generated for Main Street. Bikes are long along Z. |
| Park | `Gazebo` (white octagonal, 17 studs), `ParkFountain` (two-tier stone, 9 studs), `ParkAlyssum`, `ParkCatmint`, `ParkPhlox`, `ParkSalvia`, `ParkGrass` (fountain grass), `ParkHydrangea` (white) | AI-generated for Maplewood Park. The flowers are realistic clumps of about 4,000 triangles in a quiet palette. The gazebo uses invisible collision from `Park.luau`, not its own. |
| Playground | `PlayStructure` (wooden tower, green roof and slide, 12 studs), `SwingSet` (green A-frame, two swings), `SpringRider` (ladybug) | AI-generated for the Maplewood Park playground. |
| Scenery (`ReplicatedStorage.Scenery`) | `Butterfly` (monarch, 0.9 studs across) | AI-generated, with `LeftWing`, `RightWing` and `Body` as separate pieces so the wings can beat. Used by `SceneryController`; kept in ReplicatedStorage because every screen clones it. |
| Not used | `TreeRound`, `TreeOval`, `RefMaple`, `RefBirch`, `RefOak`, `RefPine`, the `TreeCandidates` folder | Kept for reference. Ask before deleting. |

### Trade textures (`MaterialService`)

Printed packaging and stock surfaces, drawn with PowerShell and System.Drawing (`tools/westbridge-build/textures/`, the scripts and the uploaded PNGs). A part's colour tints the image. Each carries a `Use` attribute.

| Material variant | Base | Image | What it is |
|---|---|---|---|
| `GL_SWElectrical` | Plastic | 85297287049252 | Shelf of electrical goods: LED lamps, switches, outlets, breakers, boxes, wire |
| `GL_SWPlumbing` | Plastic | 128889627204674 | Shelf of plumbing goods: faucets, PVC and copper fittings, PEX, valves |
| `GL_SWBuilding` | Cardboard | 105466634276183 | Shelf of building materials: grout, joint compound, concrete mix, insulation |
| `GL_SWFasteners` | Cardboard | 101353328950839 | Shelf of fasteners: nails, screws, bolts, anchors, bulk boxes |
| `GL_SWTools` | Plastic | 134692180488112 | Pegboard tool wall: screwdrivers, levels, saws, hammers, drill kits |
| `GL_SWLumberSide` | Wood | 132243838024013 | Stacked lumber, the side (boards with grain and gaps) |
| `GL_SWLumberEnds` | Wood | 137429818683541 | Stacked lumber, board ends with growth rings |
| `GL_TradeDrywall` | Plaster | 130832888012151 | Stacked drywall sheets with edge labels |
| `GL_TradeInsulation` | Plastic | 122142026626411 | Wrapped insulation batts, "THERMAL & ACOUSTIC", R-19 |
| `GL_TradeMulch` | Ground | 101684766195598 | Reddish-brown hardwood bark chips (tint 128, 120, 136; topsoil stays plain dark Ground) |

Two decals: the breaker panel front (112935645043450) and the switch board, "SWITCHES, OUTLETS & DIMMERS" (88377900792976). Labels are drawn as letter outlines and shrunk to fit, never wrapped, so no gaps open inside words (2026-12-16).

### Event fabrics and photographs (Lakeside's finishing pass, 2026-12-17)

**Fabrics.** Four woven surfaces drawn grey (`tools/textures/make-fabrics.luau`, lune; 256 × 256) and tinted by the decal's colour, so one image serves every colour. `EK.swatch(parent, cframe, width, height, fabric, colour)` lays a sample; `EK.FABRIC` holds the images and `EK.COLOURS` the eight event colours: ivory, champagne, blush, sage, navy, burgundy, plum and black. Lakeside's samples wall shows all 32; the planning studio's fan decks and materials board use them too.

| Fabric | Image | What it shows |
|---|---|---|
| Satin | 75480221358041 | Smooth sheen with soft folds of light |
| Velvet | 71522853264195 | Deep pile with crushed highlights |
| Cotton | 136197610106193 | Fine, even plain weave |
| Linen | 113371350159172 | Coarser slub weave with visible threads |

**Event photographs.** Five framed photographs of events staged with the kit on the Commons (captured in Studio, 768 × 512). Lakeside's showroom hangs them; other event businesses can reuse them.

| Photograph | Image | Caption at Lakeside |
|---|---|---|
| Ceremony | 120895587246292 | The Hughes–Patel wedding · The Commons |
| Reception | 123382876115203 | Wedding reception · The Commons lawn |
| Garden party | 127320189626321 | Garden party · The Commons |
| Business forum | 94515442939292 | Westbridge Business Forum |
| Community lunch | 100569220921258 | Community lunch · The Commons |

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
