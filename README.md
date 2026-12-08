# The Grind Line

*Grind today. Own the city tomorrow.* A Roblox career and lifestyle sim. Code is in Luau and synced into Roblox Studio with Rojo.

- Design plan: [docs/DESIGN_BRIEF_RESPONSE.md](docs/DESIGN_BRIEF_RESPONSE.md)
- Concept mockups (browser only, not the game): [mockups/index.html](mockups/index.html)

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
3. Edit code in `src/`; Studio updates live. Build the map and models in Studio itself.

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

## Map (Maplewood greybox)

The map is generated from code so it stays in Git. Edit `tools/build-map.luau`, then:

```powershell
lune run tools/build-map
```

This rewrites `map/*.rbxmx` (Rojo syncs them into `Workspace.Map` live) and checks that every job site is within 25 seconds' walk of the spawn. To preview the layout from above without Studio:

```powershell
lune run tools/preview-map
```

That writes `build/map-preview.svg`; open it in a browser.

To check a facade or wall up close, render a flat front view (writes `build/elevation-*.svg`):

```powershell
lune run tools/preview-elevation Houses OakLn16 fromNorth
```

Job sites are parts with a `JobType` attribute (`LawnMowing`, `Gardening`, `CarWash`) and an `Address` attribute. Don't hand-edit the map in Studio; changes there are overwritten the next time the map is generated.

## Layout

| Folder | Becomes in Studio | Contents |
|---|---|---|
| `src/server` | ServerScriptService.Server | Services (data, economy, XP, stars), save template and migrations |
| `src/client` | StarterPlayerScripts.Client | Controllers (HUD, Studio dev panel) |
| `src/shared` | ReplicatedStorage.Shared | Config (jobs, NPCs, items, levels, reputation), Net, Theme, utils |
| `ServerPackages` | ServerStorage.ServerPackages | Wally packages (ProfileStore). Not committed; run `wally install` |
| `tests` | — | Lune unit tests for pure Luau modules |

## Saving in Studio

Without **Game Settings → Security → Enable Studio Access to API Services**, saves use an in-memory mock and reset each play session. To test real saving, publish the place to Roblox and turn that setting on.
