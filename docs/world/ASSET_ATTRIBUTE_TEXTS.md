# Asset attribute texts: the full versions

Roblox refuses an attribute string over 50 characters (since 2026-12-19; Studio drops a longer
one when Play starts). These are the texts World Development's groups carried before they were
shortened in the place on 2026-12-19 (Executive Development's scan, `attribute-scan-2026-12-19.md`).
No game code reads any of them: they are notes for builders. The descriptions in
[ASSET_LIBRARY.md](ASSET_LIBRARY.md) are the long ones too; this page keeps the exact old wording.

The builders on disk now write the short texts themselves (80bd72e); the rest were set by hand
in Studio on the library pieces, and copies carried them into the buildings. Sawyer's order board
kept its lines in one `Entries` text; it now keeps `Entry1`, `Entry2` ... and `EntryCount`
(TradeProducts.writeBoard): "Hartwell Hardware — Restock", "Birch Court — 2 Pallets",
"Customer Pickup — Bay 3".

| Attribute | Short text (in the place) | Full text (before) | Where |
|---|---|---|---|
| Events | Weddings, corporate, community, parties, galas | Weddings, corporate events, community gatherings, private parties, galas | every Event piece and set in the library, and their copies at Lakeside (244) |
| FirstUsed | Lakeside Event Rentals (Milestone 12.3) | Lakeside Event Rentals, Westbridge (Milestone 12.3) | every Event piece and set, and their copies (244) |
| Source | Studio AI, 2026-12-17 (Lakeside Event Rentals kit) | Studio AI generation, 2026-12-17 (Lakeside Event Rentals kit) | the generated Event pieces and their copies (187) |
| Source | Studio AI, 2026-12-17 (Lakeside finishing pass) | Studio AI generation, 2026-12-17 (Lakeside finishing pass) | EventArch, EventBanquetChair, EventCenterpiece, EventFlowerWall and 9 more (36) |
| Source | EventKit.luau (2026-12-17) | EventKit.luau, built from parts and the Event pieces (2026-12-17) | the EventKit pieces and sets and their copies (23) |
| FirstUsed | Sawyer Lumber & Building Supply (Milestone 12.3) | Sawyer Lumber & Building Supply, Westbridge (Milestone 12.3) | every Sawyer and Trade piece and their copies (36) |
| Item | Low floral centrepiece, roses on a gold bowl | Low floral centrepiece, roses on a gold footed bowl | EventCenterpiece and its copies (4) |
| Item | Wedding table for six, ivory, chiavari chairs | Wedding table for six: fitted ivory cloth, chiavari chairs, place settings, centrepiece | EventSetWeddingTable |
| Item | Conference row: 8-stud table, four chairs | Conference row: dressed 8-stud table, four banquet chairs, notepads and water | EventSetConferenceRow |
| Item | Cocktail set: three high tables, champagne | Cocktail set: three high tables in spandex covers with champagne | EventSetCocktail |
| Item | Round banquet table for six, ivory cloth | Round banquet table for six, fitted floor-length ivory cloth | EventRoundTable |
| Item | Round banquet table for six, black cloth | Round banquet table for six, fitted floor-length black cloth (corporate events, evening celebrations) | EventRoundTableBlack |
| Item | Banquet table 6 x 2.5, ivory cloth | Banquet table 6 x 2.5, fitted floor-length ivory cloth | EventBanquetTable |
| Item | Banquet table 6 x 2.5, black cloth | Banquet table 6 x 2.5, fitted floor-length black cloth (corporate events, evening celebrations) | EventBanquetTableBlack |
| Item | Folding banquet table 6 x 2.5, bare white top | Folding banquet table 6 x 2.5, bare white top on leg frames | EventFoldingTable |
| Item | Frame tent 20 x 10, eave 7, peak 10, open sides | Frame tent 20 x 10 (two 10-stud bays), eave 7, peak 10, open sides | EventFrameTent |
| Item | Stage 8 x 4, 0.8 high, skirted, with steps | Stage 8 x 4 of portable decks, 0.8 high, carpeted, skirted, with steps | EventStage |
| Item | Portable dance floor 12 x 12, white gloss | Portable dance floor 12 x 12, white gloss panels, aluminium edges | EventDanceFloor |
| Item | Lectern in light oak with a microphone | Lectern (podium) in light oak with a plum front panel and microphone | EventLectern |
| Item | LED uplight (set the Lens colour to theme) | LED uplight (warm white lens; set the Lens colour to theme) | EventUplight |
| Item | Tableware crates, three on a dolly | Protective tableware crates, three on a crate dolly | EventDishCrates |
| Item | Wedding ceremony: arch, aisle, 24 chairs | Wedding ceremony: floral arch, white aisle runner, 24 chiavari chairs in four rows | EventSetCeremony |
| Item | Gala table for eight: black cloth, gold chairs | Luxury gala table for eight: black floor-length cloth, gold chiavari chairs, champagne napkins, rose centrepiece | EventSetGalaTable |
| Item | Conference stage, lectern, screen, uplights | Corporate conference stage: 8 x 4 stage with steps, lectern, projection screen, two uplights | EventSetConferenceStage |
| Item | Community lunch: two tables, ten chairs | Community lunch: two banquet tables end to end in ivory with a sage runner, ten banquet chairs, place settings | EventSetCommunityLunch |
| Item | Private party: tent, festoon lights, dance floor | Private party: 20 x 10 frame tent, festoon lights, 6 x 6 dance floor, three cocktail tables | EventSetPrivateParty |
| Suppliers | Brightwater Linen; with The Copper Spoon | Brightwater Linen (linen rental; Star Laundry washes it); works with The Copper Spoon (catering) | Lakeside Event Rentals |
| Suppliers | Brightwater Linen (uniforms); sells to Hartwell | Brightwater Linen (staff uniforms); Hartwell Hardware buys from Sawyer | Sawyer Lumber |
| Trades | Construction, electrical, plumbing, maintenance | Construction, electrical, plumbing, property maintenance | TradeToolbox and its copy at Lakeside |
| Trades | Construction, contractors, electrical, maintenance | Construction, contractor supplies, electrical, property maintenance | TradeDrill and its copy at Lakeside |
| Trades | Construction, electrical, painting, maintenance | Construction, electrical, painting, property maintenance | SawyerLadder |
| Trades | Construction, equipment rental, maintenance | Construction, equipment rental, property maintenance | SawyerGenerator |
| Trades | Construction, contractor supplies, maintenance | Construction, contractor supplies, property maintenance | TradeCircularSaw |
| Source | Studio AI mesh, 2026-12-16; game materials | Studio AI generation (generate_mesh), 2026-12-16; texture removed, game materials applied | TradePileCone, TradePileMound, Sawyer's heaps (6) |
| Item | Heap that slumps to a cone (sand, gravel); TP.pile | Loose heap shape that slumps into a smooth cone (sand, gravel); use TP.pile | TradePileCone and Sawyer's heaps |
| Item | Lumpy heap (mulch, topsoil); use TP.pile | Loose lumpy heap shape (mulch, topsoil); use TP.pile | TradePileMound and Sawyer's heaps |
| Note | Clone and size, or TP.pile with TP.Piles.sand | Clone, size and set on the ground (pivot at the centre), or build with TradeProducts TP.pile and TP.Piles.sand | TradePileSand |
| Note | Clone and size, or TP.pile with TP.Piles.gravel | Clone, size and set on the ground (pivot at the centre), or build with TradeProducts TP.pile and TP.Piles.gravel | TradePileGravel |
| Note | Clone and size, or TP.pile with TP.Piles.mulch | Clone, size and set on the ground (pivot at the centre), or build with TradeProducts TP.pile and TP.Piles.mulch | TradePileMulch |
| Note | Clone and size, or TP.pile with TP.Piles.topsoil | Clone, size and set on the ground (pivot at the centre), or build with TradeProducts TP.pile and TP.Piles.topsoil | TradePileTopsoil |
| About | Parcel locker bank, 13 doors, 6.2 x 7.2 | Parcel locker bank, 6.2 wide x 7.2 high: 13 doors round a screen, a red header reading PARCEL LOCKERS, graphite plinth | ParcelLockerBank |
| About | Wheel chock with a steel handle, for any dock | Wheel chock: a yellow rubber wedge (0.9 x 0.8 x 1.4) with a steel handle, for any dock | WheelChock |
| About | Belt conveyor section, 9 x 2, top 2.6 high | Belt conveyor section, 9 long x 2 wide, its top 2.6 above the floor: black belt (tagged JunctionConveyor), steel side rails, graphite legs; Conveyor and Direction attributes, Operational false | ParcelConveyorSection |
| About | Parcel roll cage, 2.4 x 2.4 x 5.4, on castors | Parcel roll cage, 2.4 x 2.4 x 5.4: a galvanised base on four castors, mesh back and sides, the front open; parcels inside | JunctionRollCage |
| About | Junction's cargo bike, 7.5 long. Not rideable | Junction's cargo bike, 7.5 long: a red parcel box over the front wheel, graphite frame, JUNCTION PARCEL on both sides (one card). Not rideable | JunctionCargoBike |
| Made | Studio mesh 2026-12-17; box 26 long, 1.25x tall | 2026-12-17: Studio mesh generation, segmented; cargo box lengthened to 26. 2026-12-17 (vehicle library, approved): the cargo box 1.25 times as tall with its floor's underside kept at 3.35 (floor 4.07, roof 12.48); the rear frame rails inboard of the dual tyres, up under the box | the box trucks parked at Junction, Lakeside and Sawyer (copies of T&L's library truck) |
| Made | 2026-12-17: box truck's cargo box and dual wheels | 2026-12-17: built from the generated box truck's cargo box (its white box only) and dual wheels | Junction's AcademyPup trailer |
| Generated | 2026-12-17 Studio mesh (T&L Academy) | 2026-12-17 Studio mesh generation (Transportation & Logistics Academy) | Junction's AcademyDayCab |
| Source | Creator Store 357507083 (HD Willow), no scripts | Creator Store 357507083 (HD Willow Tree), no scripts | StoreWillow and the willows at the creek and the Commons (15) |
| Use | Restaurants, hospitality and event venues | Restaurants, hospitality businesses and event venues in Westbridge (Hospitality.luau) | the Tableware folder |
| Use | Electrical shelf: lamps, switches, outlets, wire | Shelf of electrical goods: LED lamps, switches, outlets, breakers, boxes, wire | MaterialService.GL_SWElectrical (2026-12-19, evening) |
| Use | Plumbing shelf: faucets, fittings, PEX, valves | Shelf of plumbing goods: faucets, PVC and copper fittings, PEX, valves | MaterialService.GL_SWPlumbing (2026-12-19, evening) |
| Use | Building shelf: grout, joint compound, concrete | Shelf of building materials: grout, joint compound, concrete mix, insulation | MaterialService.GL_SWBuilding (2026-12-19, evening) |
| Use | Fasteners shelf: nails, screws, bolts, anchors | Shelf of fasteners: nails, screws, bolts, anchors, bulk boxes | MaterialService.GL_SWFasteners (2026-12-19, evening) |
| Use | Pegboard tool wall: screwdrivers, saws, hammers | Pegboard tool wall: screwdrivers, levels, saws, hammers, drill kits | MaterialService.GL_SWTools (2026-12-19, evening) |
| Use | Reddish-brown hardwood bark chips (mulch) | Landscaping mulch: reddish-brown hardwood bark chips (tint 128, 120, 136) | MaterialService.GL_TradeMulch (2026-12-19, evening) |
| SetAsideFor | Q-T4 walking room: the soiled walkway | Q-T4 walking room: the soiled walkway: it stood at a washer's loading door, 3.5 from the sort tables | Star Laundry's set-aside linen carts (2) |
| SetAsideFor | Q-T4 walking room: the ironer's feed aisle | Q-T4 walking room: the ironer's feed aisle: it stood 3.6 behind the feed table | Star Laundry's set-aside linen carts (2) |
| SetAsideFor | Q-T4 walking room: behind the counter | Q-T4 walking room: behind the counter: the first garment rail stood 3.2 behind it (the second rail stays) | Star Laundry's first garment rail, its posts and garments (13) |
| Note | Copies of PropLooks; PropService's fallback | Copies of ServerStorage.PropLooks (approved looks). PropService uses these if one is missing. Recipe: docs/world/CLOTHING_DESIGNS.md | ServerStorage.PropLooksBackup |
| Note | Art benchmark scene; rebuild with Scene.build | Art benchmark scene, kept apart from the neighborhood (Workspace.Map). Rebuild with GrindLineKit.Scene. | ArchivedDevAssets.EnvironmentTest (src/kit/Scene.luau writes the short one now) |
| Note | Moved from Workspace 2026-12-11 (M4G); unused | Moved out of Workspace on 2026-12-11 (Milestone 4G cleanup, approved). Nothing in the game uses these; drag back into Workspace to restore. | ServerStorage.ArchivedDevAssets |
