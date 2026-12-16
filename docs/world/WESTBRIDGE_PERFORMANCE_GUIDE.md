# Westbridge performance guide (from 2026-12-16)

How Westbridge's cost is measured at every checkpoint, so each building's report covers
**geometry, memory, draw calls and lighting**, not only part counts (asked 2026-12-16). The same
views and the same script are used every time, so the numbers can be compared from one checkpoint to
the next.

## When

- After each major building or area, before it goes to you for review, and with every checkpoint
  line in MILESTONE_12_3_PLAN.md (section 7).
- On your phone, in the published Grind Line Test, at milestones (the measure that counts for
  players).

## What is measured

| What | How | Where it runs |
|---|---|---|
| **Geometry: parts, meshes and lights** | Counted for Westbridge, the whole map, Commerce Park and each building (inside and outside) | Studio, edit mode |
| **Rendering: triangles and draw calls** | `SceneAnalysisService`, at the fixed views below. Each render pass is listed (solid, glass, terrain, signs). **Shadows are listed apart**: the engine draws them, and the approved shadows (tree line included) stay | Studio playtest, the player's side, with `tools/westbridge-build/PerfViews.luau` |
| **Memory** | The player's memory by category: textures, meshes, parts, physics, instances, terrain, interface, scripts | The same playtest. **Studio's totals include the editor and the server**, so they are for comparison between checkpoints only. Real figures come from the phone (below) |
| **Instances** | What every player downloads, by kind (parts, meshes, models, values, animation data) | The same playtest |
| **Lighting** | Lights by type, and how many **cast shadows**: a shadow-casting light costs a shadow map every frame, a plain one very little | Edit mode and the playtest |
| **On your phone** | Frame rate and memory at the same places, from the Developer Console (F9 on a computer; on a phone, type `/console` in chat), Memory tab | The published Grind Line Test |

**Reference points (context, not pass or fail):** about **800,000 triangles and 600 draw calls**,
not counting shadows, is roughly where most devices hold 60 frames a second. Draw calls matter
more than triangles. For comparison, Maplewood's views in Milestone 4G
([PERFORMANCE_4G.md](PERFORMANCE_4G.md)), shadows included: Oak Ln 28.2M triangles and 3,999
draw calls; Main Street 20.9M and 1,831; the park 22.4M and 1,174.

## The fixed views

Camera height about eye level unless noted. Each new building adds two views: its entrance and
inside its warehouse.

| View | Camera | Looking at |
|---|---|---|
| Service Road, the docks | −400, 8, −665 | −400, 6, −540 (south down the road between the two rows) |
| Commerce Park from above | −250, 80, −520 | −400, 0, −640 |
| Keystone warehouse | −462, 7, −600 | −530, 6, −606 |
| Brightwater entrance | −224, 7, −603 | −290, 6, −603 |
| Brightwater warehouse | −279, 7, −600 | −330, 6, −606 |

## How to run it

1. **Counts (edit mode):** parts, meshes and lights, with how many cast shadows, for Westbridge,
   the whole map, `Westbridge.CommercePark` and each building. Interiors are their `Interior`
   section.
2. **Rendering, memory and instances:** start a playtest, then run `PerfViews.luau` on the player's
   side. It waits for the world to load, moves the camera through the views (1.5 seconds each),
   reads each one, then puts the camera back. It changes nothing in the place.
3. **Stop the playtest** (only one started for the measurement; never one you are playing).
4. Add a checkpoint line to MILESTONE_12_3_PLAN.md (section 7) and the results table below. Report
   them with the building's review.

**Never, to improve a number, without your approval:** removing or thinning trees, landscaping or
furniture; turning off tree-line or other approved shadows; changing the lighting; lowering the
graphics quality. The quality level is never set by a script.

## Results

### Version 29 (2026-12-16): WB Produce, Keystone Foods and Brightwater Linen built

**Geometry:**

| Area | Parts | Meshes | Lights | Casting shadows |
|---|---|---|---|---|
| The whole map | 24,961 | — | 322 | 43 (all in Maplewood) |
| Westbridge | 11,132 | — | 193 | **0** |
| Commerce Park | 5,088 | — | 113 | 0 |
| WB Produce | 1,476 | 73 | 22 | 0 |
| Keystone Foods | 1,595 (727 outside, 868 inside) | 54 | 26 | 0 |
| Brightwater Linen | 1,284 (626 outside, 658 inside) | 86 | 28 | 0 |

**Rendering** (Studio playtest; triangles and draw calls without shadows, then the shadow pass):

| View | Triangles | Draw calls | Shadow triangles | Shadow draw calls |
|---|---|---|---|---|
| Service Road, the docks | 950,023 | 204 | 12.2M | 397 |
| Commerce Park from above | 640,486 | 323 | — (none drawn from that height) | — |
| Keystone warehouse | 127,289 | 59 | 2.5M | 316 |
| Brightwater entrance | 253,461 | 160 | 7.5M | 394 |
| Brightwater warehouse | 189,818 | 155 | 5.4M | 373 |

- **Draw calls are low everywhere** (59–323 without shadows, against about 600 as the reference
  point, and 1,174–3,999 in Maplewood's views with shadows). With shadows the worst Westbridge view
  is about 600, still below Maplewood's lightest.
- **Triangles:** the Service Road view is about 950,000 without shadows, a little over the
  reference point. It is a long sightline down the road, almost all solid geometry (934,000). If
  phone frame rate there is low, the next step is a view audit: which models in that view cost
  the most.
- **Shadows** are the biggest cost, as in Maplewood (Milestone 4G). They stay, as approved.

**Memory** (Studio, the player's side, so the totals include the editor and the server; for
comparing checkpoints only): textures 75 MB, meshes 48 MB, parts 28 MB, physics 215 MB,
instances 150 MB, terrain 46 MB, interface 37 MB; total 3,168 MB.

**Instances on the player's side:** 58,795.
- Parts 15,198, meshes 9,873, unions 1,296, models 6,988.
- Values 4,685.
- Surface appearances 1,053.
- **9,550 animation keyframes (poses):** the three dogs' animations, kept as editable keyframe
  sequences in ReplicatedStorage, so every player downloads them. An opportunity for later, not
  acted on: as uploaded animations they would be a few small references instead. Needs your
  approval, since it touches Maplewood's dogs.

**Lighting:** none of Westbridge's 193 lights casts a shadow (every building uses plain point and
spot lights), so lighting adds very little. All 43 shadow-casting lights in the place are outside
Westbridge, in Maplewood, and stay as approved.

**On your phone:** not measured yet for these buildings; due at the next phone check.
