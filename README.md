# The Grind Line

*Grind today. Own the city tomorrow.* A Roblox career and lifestyle sim. Code is in Luau and synced into Roblox Studio with Rojo.

- Design plan: [docs/DESIGN_BRIEF_RESPONSE.md](docs/DESIGN_BRIEF_RESPONSE.md)
- Concept mockups (browser only, not the game): [mockups/index.html](mockups/index.html)
- World building: [roadmap](docs/world/MAPLEWOOD_ROADMAP.md), [asset library](docs/world/ASSET_LIBRARY.md), [techniques](docs/world/TECHNIQUES.md), [graphics upgrade backlog](docs/world/UPGRADE_BACKLOG.md)

## Setup (once)

```powershell
rokit install
```
```powershell
wally install
```

Install the **Rojo** plugin in Roblox Studio (Plugins → Manage Plugins, or `rojo plugin install`).

## Daily workflow

1. Start the sync server:
   ```powershell
   rojo serve
   ```
2. In Studio, open `build/TheGrindLine.rbxl` (never another game), then in the Plugins tab open **Rojo**, set the port to **34880**, and click **Connect**. Check the confirmation shows **TheGrindLine** before accepting.
3. Edit code in `src/`; Studio updates live. Rojo syncs the code, lighting and materials only. The map (`Workspace.Map`) lives in the saved place; see **Map** below.

## Checks

```powershell
lune run tests/run
```
```powershell
selene src
```
```powershell
stylua src tests
```

Build a standalone place file (no Studio connection needed):

```powershell
rojo build -o build/TheGrindLine.rbxl
```

## Map (Maplewood)

The streets, lots and job sites are generated from code so they stay in Git. The houses, garages and yard trees are built in Studio from the kit (`src/kit/Maplewood.luau`) and saved in the place; see [docs/world/ASSET_LIBRARY.md](docs/world/ASSET_LIBRARY.md) for the rebuild line. Regenerate the map first if lots move. Edit `tools/build-map.luau`, then:

```powershell
lune run tools/build-map
```

This rewrites `map/*.rbxmx` and checks that every job site is within 25 seconds' walk of the spawn.

**Rojo doesn't sync the map** (since 2026-12-14). It used to, and on 2026-12-14 a reconnect replaced the Studio-made map with these older files: the MeshPart trees and the 15% tree-line thinning were undone and had to be restored from place version 509. The saved place is now the source of truth for `Workspace.Map`. To bring in a regenerated section, in Studio delete that one folder under `Workspace.Map`, then right-click `Workspace.Map` → **Insert from File…** and pick `map/<Section>.rbxmx`. **Never re-import `TreeLine` or `Trees`**: the place's trees are MeshParts with streaming settings and markers the generator doesn't make (see `docs/gameplay/PERFORMANCE_RESULTS_2026-12-14.md`). To preview the layout from above without Studio:

```powershell
lune run tools/preview-map
```

That writes `build/map-preview.svg`; open it in a browser.

To check a facade or wall up close, render a flat front view (writes `build/elevation-*.svg`):

```powershell
lune run tools/preview-elevation Houses OakLn16 fromNorth
```

### Grass

Lawns and fields get real grass blades. Roblox only grows blades on Terrain, which Rojo can't sync, so the map's `Grass` folder marks where blades go and `GrassService` turns those spots into terrain grass when the game starts. In edit mode you see the plain part ground; press **Play** to see the blades. `lune run tools/build-map` also writes `build/grass-mask.svg` (green = blades, gray = none).

Blades need **Workspace → Terrain → Decoration** ticked. `rojo build` sets it; in a place made before this, tick it once in the Properties window and save.

### Tree meshes

The trees are real 3D meshes grown from code (trunk, branches, thousands of leaves). They have to be uploaded to Roblox once; until then the map uses simpler part-built trees. They are uploaded already, and their IDs are in `assets/trees/mesh-ids.json`. Redo this only if you change `tools/build-trees.luau`.

**With Claude and the Studio MCP:** `lune run tools/trees-to-glb` writes `build/upload/<Tree>.glb`. Claude uploads those as models, reads each piece's mesh ID, size and position, and writes `mesh-ids.json` (Studio needs `build/upload` approved and the asset read/write permissions in Assistant Settings → MCP Permissions). The upload turns each tree half a turn, which is why `mesh-ids.json` stores each piece's `center`.

**By hand:**

1. Make the mesh files (already done if `assets/trees/*.obj` exist):
   ```powershell
   lune run tools/build-trees
   ```
2. In Studio, **Home → Import 3D**, pick `assets/trees/Maple.obj`, leave the settings as they are, and click **Import**. Do the same for `Oak.obj`, `Birch.obj` and `Pine.obj`. Each appears in Workspace as a model.
3. In the Explorer, select those four models, right-click → **Save to File…**, and save as `assets/TreeModels.rbxm` in this project folder.
4. Read the mesh IDs from that file, then regenerate the map:
   ```powershell
   lune run tools/import-tree-ids
   ```
   ```powershell
   lune run tools/build-map
   ```
5. Delete the four imported models from Workspace (the map now has its own copies).

To look at a tree mesh without Studio, `lune run tools/preview-mesh Maple` writes `build/mesh-Maple.bmp`.

### Sounds

The ringtone is a placeholder made from code: `lune run tools/make-ringtone` writes `build/upload/Ringtone.wav`, which is uploaded to Roblox as audio. Its ID is in `src/shared/Config/Sounds.luau`. Redo this only if you change the tune. The job sounds (mower, blower, vacuum, pressure washer, water spray, squeegee and brush) are Creator Store recordings; see the Sounds section of [docs/gameplay/JOB_EXPANSION_REVIEW.md](docs/gameplay/JOB_EXPANSION_REVIEW.md).

Job sites are parts with a `JobType` attribute (`LawnMowing`, `Gardening`, `CarWash`) and an `Address` attribute. The newer jobs find their sites in the kit buildings instead (`Workspace.Maplewood`, `Workspace.MainStreet` and the apartment): windows, fences, rooms, driveways and paving. `JobService` lists them all when the server starts. Don't hand-edit the map in Studio; changes there are overwritten the next time the map is generated.

## Layout

| Folder | Becomes in Studio | Contents |
|---|---|---|
| `src/server` | ServerScriptService.Server | Services (data, economy, XP, stars, job calls), save template and migrations |
| `src/client` | StarterPlayerScripts.Client | Controllers (HUD, phone, Studio dev panel) |
| `src/shared` | ReplicatedStorage.Shared | Config (jobs, NPCs, calls, apps, items, levels, reputation, sounds), Net, Theme, utils |
| `ServerPackages` | ServerStorage.ServerPackages | Wally packages (ProfileStore). Not committed; run `wally install` |
| `tests` | — | Lune unit tests for pure Luau modules |

## Saving in Studio

Without **Game Settings → Security → Enable Studio Access to API Services**, saves use an in-memory mock and reset each play session. To test real saving, publish the place to Roblox and turn that setting on.
