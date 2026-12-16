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
| `CPKit.luau` | Commerce Park's shared warehouse equipment: the forklift (body, mast and forks as separate pieces, so they can move once forklift work arrives), the pallet jack, the slatted pallet and pallet stacks. Every warehouse uses these, recoloured per business (the warehouse standard is in MILESTONE_12_3_PLAN.md, section 3). WB Produce's printed cartons use five MaterialVariants in MaterialService (`GL_CartonApples`, `GL_CartonOranges`, `GL_CartonLemons`, `GL_CartonLettuce`, `GL_CartonTomatoes`) |
| `Produce.luau` | WB Produce, the Commerce Park benchmark (plot 5), run in this order: Site (truck well, forecourt, planting; **after CommercePark Aprons**, since it cuts the apron), Shell (walls, roofs, bands and signs, glazing, canopy, awning), Docks (four docks: shelters, bumpers, levelers, doors, numbers, signals, lights, the van door), Interior (racking, sorting, the courier bay and pickup cage, reception, offices, pickup hall, service points) |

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
end)
if rec then CHS:FinishRecording(rec, Enum.FinishRecordingOperation.Commit) end
kit:Destroy()
print(ok, err)
```

The builders reuse the Maplewood kit (`ServerStorage.GrindLineKit`: Build, Scene, Home, Pieces,
Storefront), so Westbridge uses the same finishes, lamps, benches, trees and window details.
Each section replaces its own old copy when run again, so a section can be rebuilt on its own.

## Safety rules for these builders

- Never set the `JobType` attribute on a Westbridge part: the job system turns any part with
  `JobType` into a live job site. Use `PlannedJobType` and `PlannedAddress` instead.
- Feature hooks are invisible `ServicePoint` parts with `PlaceId` and `Service` attributes
  (for example `TownHall` / `Reception`). New PlaceIds are inert until game code uses them.
- Greybox volumes that a finished building replaces are moved, not deleted, to
  `ServerStorage.GreyboxReplaced/<area>`.
- Water is a glass "part water" slab: GrassService clears terrain at server start, so terrain
  water would vanish in play (see UPGRADE_BACKLOG.md). Its ripples (`WB.ripples`) are two drifting
  texture layers, animated on the client by Workspace.WestbridgeWaterRipples.
- Each Commerce Park business has its own company name, colours and architecture (12.3 review):
  WB Produce is the quality benchmark, not a template. No business is named after Westbridge.
- Road widths are sized for the game's vehicles (Config/Traffic: the delivery van is 8.7 studs
  wide, 7.8 high, 19.9 long; a box truck at the same scale is about 9.5 wide and 11.5 high):
  truck routes have 12-stud lanes, and trees beside or between lanes are oaks or set back, so
  their crowns stay out of a van's or box truck's path. Check new planting with an upward
  raycast scan of each lane before adding trees near a road.
