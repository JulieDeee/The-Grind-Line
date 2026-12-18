# Landscaping standard: performance-conscious planting

*Set 2026-12-18 at the user's request (the Commercial Motors review). It applies to every new
business and residential development from now on. It changes nothing already built: the approved
planting stays exactly as it is, and replacing or thinning any of it needs the user's approval
first (see the performance guide's rule).*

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

## Lighter look-alikes (2026-12-18, investigated only; nothing replaced)

Kept in `ServerStorage.LandscapingCandidates`, none in use. Pictures are in
`captures/landscaping/` (not committed).

| Candidate | Triangles | Against today's | Looks |
|---|---|---|---|
| `ParkGrassLow1500` | 1,494 | 62% fewer than 3,921 | **A close match**: the same tan plumes and green blades and the same size; a little looser |
| `ParkGrassLow800` | 795 | 80% fewer | Too thin (1.4 wide instead of 2.5): reads as thinned |
| `BoxwoodLow600`, `BoxwoodLow1200` | 1,406 and 4,062 | the second is heavier | Darker and spikier; not the same look |
| `BoxwoodLowHint`, `BoxwoodLowHint2` (made from a picture of today's) | 1,068 and 1,200 | 64% and 60% fewer than 2,996 | The right shape and size, but a darker green; not the same look |

**What each would save** (triangles; draw calls stay the same):

| View | Lighter grass only | Grass and a matched boxwood at about 1,200 |
|---|---|---|
| Commercial Motors from the Loop | 58,000 (23%), shadows 0.50M | the same on screen; shadows 1.35M |
| Commercial Motors showroom corner | 41,000 (26%) | 41,000 (26%) |
| Travel Center store front | 22,000 (8%) | 63,000 (23%), shadows 2.1M |
| Town line from Maplewood | 0.48M (7%) | 0.85M (13%), shadows 2.3M |
| Academy yard | 68,000 (10%) | 158,000 (24%), shadows 1.3M |

**For the boxwood**, the generator doesn't reproduce today's light yellow-green. The way to keep
exactly the same look is a reduced copy of today's mesh that wears its own texture. That means
uploading a new mesh to the user's account, so it's asked first and not done.
