# Westbridge builders (Milestone 12.3)

These scripts build the finished Westbridge areas over the greybox, in **Grind Line Test only**.
Each builder checks the place id and refuses to run anywhere else. They live in `tools/`, not
`src/`, so Rojo never syncs them into the live game. Workspace.Map stays out of Rojo.

| File | What it builds |
|---|---|
| `WB.luau` | Shared helpers: looks (finishes), strips, paths, rounded rectangles, lamps (dark iron; `bronze` for the bridge only), benches, trees, weeping willows, flower beds, hedges, crosswalks, signs, the recreational trail sign (`WB.trailSign`, the standard for every trail), water ripples, `setAside` for greybox pieces |
| `Commons.luau` | Westbridge Commons: lake, cycling loop, event lawn with bandstand, club plaza with pavilion, walking paths, planting, crosswalks |
| `TownHall.luau` | Westbridge Town Hall: brick and limestone hall, portico, clock tower, step-free ramp, lobby, municipal counter, records room |
| `Entrance.luau` | Bridge and entrance, run in this order: Creek (deepened, banks, rocks, reeds), Bridge (stone arch, parapets, lamps), Monument ("Welcome to Westbridge"), Trail (Maple Creek Trail and its crossing), Markers (finished areas' greybox floor films hidden, labels kept), Boulevard (road, paint, medians, sidewalks, lamps, street trees) |
| `CommercePark.luau` | Commerce Park infrastructure, run in this order: Plots (old sites set aside, new greybox markers, nearby greybox trimmed back from the wider roads), Roads (Gateway Drive and Commerce Way 32 wide, Service Road 24, Westbridge Loops 22, truck turning circle, paint, crosswalks, curb ramps), Walks, Aprons (loading aprons flush with the Service Road), Parking (with an accessible stall and its painted symbol per lot), Streetscape (lamps, street trees, Commerce Park and truck-route signs) |
| `CPKit.luau` | Commerce Park's shared warehouse equipment: the forklift (body, mast and forks as separate pieces, so they can move once forklift work arrives), the pallet jack, the slatted pallet and pallet stacks. Since 12.3f also the shared building pieces every later business uses: walls with openings (`wall`, `runs`, `onFace`), `cutOut` (the ground and apron round a truck well), `light`, `bollard`, `chair`, `bikeHoop`, `bike` and `rackRun` (a pallet-rack run to the warehouse standard). Every warehouse uses these, recoloured per business (the warehouse standard is in MILESTONE_12_3_PLAN.md, section 3). WB Produce's printed cartons use five MaterialVariants in MaterialService (`GL_CartonApples`, `GL_CartonOranges`, `GL_CartonLemons`, `GL_CartonLettuce`, `GL_CartonTomatoes`) |
| `Produce.luau` | WB Produce, the Commerce Park benchmark (plot 5), run in this order: Site (truck well, forecourt, planting; **after CommercePark Aprons**, since it cuts the apron), Shell (walls, roofs, bands and signs, glazing, canopy, awning), Docks (four docks: shelters, bumpers, levelers, doors, numbers, signals, lights, the van door), Interior (racking, sorting, the courier bay and pickup cage, reception, offices, pickup hall, service points) |
| `Keystone.luau` | Keystone Foods, wholesale food distribution (plot 31, version 28), run in this order: Site (truck well, rear service walk, bin pad and refrigeration yard, front walks, bike rack and planting, direction signs; **after CommercePark Aprons**, since it cuts the apron), Shell (brick and ribbed-metal walls, navy band and lettering, sawtooth roof, daylight strips, the brick office block and entrance), Docks (four docks, dock canopy, the fleet door), Interior (racking, freezer and cooler, staging and order assembly, forklift and fleet bays, lobby with will call and reception, offices, service points). Its printed cartons and wrapped loads use MaterialVariants `GL_KFTomatoes`, `GL_KFFlour`, `GL_KFRice`, `GL_KFPasta`, `GL_KFOil` and `GL_KFWrapped`; its cladding `GL_RibbedCladding` |
| `PerfViews.luau` | Not a builder: the performance measurement for each checkpoint (docs/world/WESTBRIDGE_PERFORMANCE_GUIDE.md). Run it in a playtest on the player's side; it reads triangles and draw calls at the fixed views, memory, instances and lights, and changes nothing |
| `Linen.luau` | Brightwater Linen, linen supply (plot 32, version 29), run in this order: Site (truck well, van lane, rear service walk and bin pad, entrance plaza, layered beds, trees, monument and road sign; **after CommercePark Aprons**, since it cuts the apron), Shell (precast walls, barrel roof and skylights, teal arches, slot and ribbon windows, the curtain wall and canopy, staff doors, signs), Docks (the loading court, three docks, the van door), Interior (racking, soiled-linen room, dispatch lanes and carts, packing, the forklift and fleet bays, the front block's lobby, linen counter and offices, service points). Its wrapped bales and folded linen use MaterialVariants `GL_BWTowels`, `GL_BWSheets`, `GL_BWTable` and `GL_BWFolded`; its roof `GL_RibbedCladding` |
| `Laundry.luau` | Star Laundry, the commercial laundry and Brightwater's partner (plot 6, version 30), run in this order: Site (truck well, transfer yard toward Brightwater, bin pad, the front garden on Gateway Drive with the entrance plaza, planting and birches, monument and truck sign; **after CommercePark Aprons**, since it cuts the apron), Shell (buff-brick walls, pilasters and cobalt steel windows, roof deck, parapet and clerestory monitor, steam stacks with a faint steam plume, the entrance and canopy, staff doors, sign boards, the LAUNDRY blade sign), Docks (three docks, soiled in and clean out, their canopies, the linen transfer door), Interior (the soiled side, the barrier wall with four pass-through washers, the clean side with dryers, the flatwork ironer, folding, packing and the forklift bay, the boiler and staff rooms, the front office, service points). Its washers, dryers, boiler and garment press are Studio-generated models in `ServerStorage.GrindLineAssets` (`LaundryWasher`, `LaundryDryer`, `LaundryBoiler`, `LaundryPress`); its wrapped and folded linen reuses Brightwater's `GL_BW…` images |
| `Hospitality.luau` | Shared hospitality pieces for every restaurant, caterer, hospitality business and event venue: the approved tableware (`GrindLineAssets.Tableware`: water goblet, champagne flute, fork, knife, dessert spoon) and the approved place setting, `Hospitality.placeSetting(parent, at, y, dir, opts)` (charger, porcelain plate, folded napkin, cutlery, the glasses above and to the right of the plate; `opts` for the charger, china, napkin colour and a plated dish). The Copper Spoon is the visual benchmark |
| `CopperSpoon.luau` | The Copper Spoon Catering Co., the upscale catering company (plot 7, version 32), run in this order: Site (the terrace and pergola, two dogwoods, the kitchen herb garden, the entry and front walks, bay trees at the door, the staff path, bikes, the service yard; the curb ramp at the accessible stall, so **after CommercePark Parking**, since it cuts the walkway; CommercePark's `ACCESSIBLE_W` moves that stall opposite the entrance), Shell (the ivory limestone front house under a copper mansard with dormers, the charcoal-brick kitchen hall with steel windows and a copper-capped roof light, fans and condensers, the entrance, terrace doors, staff door and signs in AccanthisADFStd), Service (the east doors, the receiving canopy and delivery bay, the covered van court with three stalls and a parked catering van in livery), FrontHouse (the tasting room, the lobby and stair, the event design studio, guest WCs, cleaning), Kitchen (pastry, plating, dispatch, the main kitchen, dish room, equipment store, staff room, dry store, walk-in cooler and freezer, receiving, the service points), Upstairs (offices, meeting room, landing, archive, kitchenette). Every workstation carries `Station`, `StationNumber` and `Area`; machines that run on their own also carry `Timer` and `Unattended`. Its props are Studio-generated models in `ServerStorage.GrindLineAssets` (`Catering…`); its folded linen reuses Brightwater's `GL_BWFolded` and its mansard Brightwater's `GL_RibbedCladding` |
| `TradeProducts.luau` | Shared trade goods for every construction, electrical, plumbing, landscaping and property-maintenance business (Sawyer is the first): faucets on stands, a sink display, fittings, the pipe bin, cable spools and conduit, breaker panels and the switch board, power tools, toolboxes and hand tools, drywall and insulation stacks (`TP.drywall`, `TP.insulation`), the four loose materials (`TP.Piles`: sand, gravel, mulch and topsoil, each with its look, shape, height and use; `TP.pile` lays one), and the framed commercial whiteboard (`TP.whiteboard(parent, name, cframe, width, height, title, entries)`; `TP.writeBoard(model, title, entries)` rewrites it later, e.g. for live supplier orders and delivery assignments). Its models are in `ServerStorage.GrindLineAssets` (`Trade…`) and its printed packaging in `MaterialService` (`GL_SW…`, `GL_Trade…`); the images are drawn by the scripts in `textures/` |
| `Sawyer.luau` | Sawyer Lumber & Building Supply, the builders' merchant (plot 9, version 40), run in this order: Site (the truck well, lot, walkway, forecourt, lawn and pylon, the lane and yard surfaces, staff area, fence and hedge, trees and planting; **after CommercePark Aprons**, since it sets the plot's apron aside and cuts the truck well), Yard (the timber shed and its racks, the saw, gatehouse and gate, the outdoor yard with fencing, pavers, the landscaping bays and bricks, lane markings, the exit gantry, the yard forklift, a customer's pickup and trailer), Shell (cedar walls on a block base, the slate roof and roof lights, the porch, windows, doors, signs and logo in Roboto Condensed Bold), Docks (two docks, the canopy, a parked box truck), Showroom (plumbing, electrical, building materials and contractor supplies, the contractor counter with the orders whiteboard, the equipment rental counter, checkouts, office, staff room, WCs), Warehouse (pallet racking, the pickup cage, the drywall rack, staging lanes, the forklift bay). `SW.cutCircle()` reshapes the turning circle's lip over the well ramp. Its products come from `TradeProducts`. Its vehicle and forklift clearance checks are `tools/westbridge-plan/sawyer-checks.luau` (read-only, returns a text report; run it after any change to the yard, docks or turning circle) |
| `SignDistance.luau` | Lettering draw distances (approved 2026-12-16, version 42): `SignDistance.apply(root)` gives every sign's lettering (SurfaceGui) a `MaxDistance` at which it is already too small to read, about 2 pixels tall on a phone or PC screen, so it stops drawing without a visible pop. Outside: 480 × its line height, at least 200 studs; a sign that would reach 1,000 keeps no limit (business names, the monument, dock and truck-route boards, STOP). Inside: 400 × its line height, at least 60. Size on screen is the only rule, wherever the camera is. Every builder's `build()` ends with `WB.finish(m)`, which applies it to the new section and counts its parts; `TP.writeBoard` keeps a board's distance when it rewrites it. Nothing runs in play (it is an engine property). After a hand edit, run it on its own (below) |
| `textures/` | The hand-drawn printed packaging and label images (PowerShell and System.Drawing; no other tools): `draw-sawyer-products.ps1` (the box fronts for electrical, plumbing, building, fasteners and tools, the lumber faces and the breaker panel), `draw-trade-labels.ps1` (the insulation and drywall packaging and the switch board), `draw-trade-mulch.ps1` (the wood-chip mulch tile). Run `powershell -File <script> <folder>`; the PNGs here are the uploaded versions. Labels are drawn as outlines and shrunk to fit, never wrapped, so no gaps open inside words |

## How to run

1. In Studio (Grind Line Test, Edit mode), the modules sit in `ServerStorage.WestbridgeKit`.
   If a module is missing, create a ModuleScript there with the file's name and paste the file in.
2. Run in the command bar (or through the Studio MCP):

```lua
local kit = game.ServerStorage.GrindLineKit:Clone()
for _, m in game.ServerStorage.WestbridgeKit:GetChildren() do m:Clone().Parent = kit end
local CHS = game:GetService("ChangeHistoryService")
local rec = CHS:TryBeginRecording("Westbridge build")
local ok, err = pcall(function()
	-- pick one:
	require(kit.Commons).build("Lake") -- or Loop, EventLawn, ClubPlaza, Paths, Planting, Crossings
	-- require(kit.Entrance).build("Creek") -- then Bridge, Monument, Trail, Markers, Boulevard
	-- require(kit.TownHall).build()
	-- require(kit.CommercePark).build("Plots") -- then Roads, Walks, Aprons, Parking, Streetscape
	-- require(kit.Produce).build("Site") -- then Shell, Docks, Interior (Site after CommercePark Aprons)
	-- require(kit.CopperSpoon).build("Site") -- then Shell, Service, FrontHouse, Kitchen, Upstairs (Site after CommercePark Parking)
	-- require(kit.Sawyer).build("Site") -- then Yard, Shell, Docks, Showroom, Warehouse (Site after CommercePark Aprons)
	-- require(kit.SignDistance).apply(workspace.Westbridge) -- lettering draw distances after a hand edit (builders do it themselves)
end)
if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
kit:Destroy()
print(ok, err)
```

The builders reuse the Maplewood kit (`ServerStorage.GrindLineKit`: Build, Scene, Home, Pieces,
Storefront), so Westbridge uses the same finishes, lamps, benches, trees and window details.
Each section replaces its own old copy when run again, so a section can be rebuilt on its own.
Every `build()` ends with `WB.finish(m)`: the section's lettering draw distances (`SignDistance`),
then its part count, so a rebuilt section keeps them. A new builder ends the same way.

## Safety rules for these builders

- Never set the `JobType` attribute on a Westbridge part: the job system turns any part with
  `JobType` into a live job site. Use `PlannedJobType` and `PlannedAddress` instead.
- Feature hooks are invisible `ServicePoint` parts with `PlaceId` and `Service` attributes
  (for example `TownHall` / `Reception`). New PlaceIds are inert until game code uses them.
- Greybox volumes that a finished building replaces are moved, not deleted, to
  `ServerStorage.GreyboxReplaced/<area>`.
- Water is a "part water" slab (a muted blue-green, not glass, since version 25: glass mirrored
  the sky): GrassService clears terrain at server start, so terrain
  water would vanish in play (see UPGRADE_BACKLOG.md). Its ripples (`WB.ripples`) are two drifting
  texture layers, animated on the client by Workspace.WestbridgeWaterRipples.
- Each Commerce Park business has its own company name, colours and architecture (12.3 review):
  WB Produce is the quality benchmark, not a template. No business is named after Westbridge.
- Road widths are sized for the game's vehicles (Config/Traffic: the delivery van is 8.7 studs
  wide, 7.8 high, 19.9 long; a box truck at the same scale is about 9.5 wide and 11.5 high):
  truck routes have 12-stud lanes, and trees beside or between lanes are oaks or set back, so
  their crowns stay out of a van's or box truck's path. Check new planting with an upward
  raycast scan of each lane before adding trees near a road.
