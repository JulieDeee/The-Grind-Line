# Performance review, 2026-12-14

An answer to the Mobile Performance Report (2026-12-13, Android, nine screenshots). Nothing has been changed yet. This page is the assessment and the plan; each change waits for your approval.

**How it was measured:** a Studio play test of place version 500, using:
- SceneAnalysisService for triangles, draw calls, instances and script memory;
- the MicroProfiler library for main-thread time;
- Developer Console memory tags;
- scripted phone tests;
- a read-through of the code.

**Limits of the Studio numbers:**
- Studio runs the editor, server and client in one program, so its memory totals (about 2.6–3.3 GB) are not phone numbers. Use them only to compare parts.
- Studio slows itself down when its window isn't in front, so its frame times are not phone frame times either.
- The phone screenshots stay the real baseline.

## 1. The recorded numbers

| | Phone report | What it means |
|---|---|---|
| Memory | 1,149–1,493 MB | High for a phone, but common for a detailed, realistic town. Phones with 3–4 GB of RAM can start closing apps around 1.5–2 GB. |
| CPU and GPU frame time | 22–34 ms (about 29–44 FPS) | Playable, not smooth. CPU and GPU times move together, which usually means the CPU is waiting on the GPU (drawing), not running scripts. |
| Ping and data | 43–50 ms, 3–7 KB/s | Normal and low. Nothing to fix. |

The highest memory reading was in the park after the dog walk. That fits Roblox keeping loaded assets cached. A test in Studio found no leak: see section 4.

## 2. What's normal for a Roblox game this size

- **Memory:** about 0.8–1.2 GB on a phone is typical for a large, detailed map. Simple games use 400–700 MB. Roblox itself uses a few hundred MB before the game loads anything.
- **Drawing:** Roblox's guide puts the 60 FPS range at about 800,000 visible triangles and 600 draw calls. Maplewood's draw calls are fine (180–920). Its triangle counts are far above that range (next section).

## 3. The main bottlenecks (measured)

### 3a. Too many triangles in view: the main GPU cost

Visible triangles at each spot (Studio, highest quality):

| Camera | Visible triangles | Draw calls | Shadow-pass triangles |
|---|---:|---:|---:|
| Maplewood, eye level | 7.0 M | 584 | 21.6 M |
| Maplewood, from above | 10.2 M | 921 | 23.7 M |
| Park, eye level | 5.2 M | 373 | 17.2 M |
| Main Street, eye level | 1.4 M | 184 | 19.8 M |
| Community Center, eye level | 3.2 M | 393 | 17.5 M |
| Inside the apartment | 1.3 M | 270 | 13–19 M |

Hiding one group at a time (in my test only) showed where the triangles in the Maplewood view come from:

| Group | Triangles | Notes |
|---|---:|---|
| **Tree line (155 trees)** | **3.6 M of 10.2 M** | Each tree is three parts with an older mesh type (SpecialMesh) that Roblox never simplifies at a distance: about 23,000 triangles per tree at any range. |
| Map houses | 1.2 M | Already on automatic detail. |
| Park flower beds | 1.1 M | Already on automatic detail. |
| Park trees | 0.6 M | Already on automatic detail. |
| Map trees (28) | 0.5 M | The same older mesh type as the tree line. |
| Each house lot | 0.2–0.4 M | |

5,908 of the map's 5,967 MeshParts already use automatic level of detail. The two tree groups are the exception, and they are the largest single cost.

**Why the dog walk looked slowest:** the walk goes through Maplewood and the park, the heaviest views in the game. The dog code itself is light: one raycast, a bone-pose lookup and a leash update each frame, with no pathfinding and nothing created per frame. Most of the extra cost is the location, not the dog. The comparison the report asks for (the same spot before, during and after a walk) will confirm it.

### 3b. The whole town is always loaded

- Streaming is on, but both the target and the **minimum** radius are 3,000 studs. The town is about 2,200 × 1,400 studs, so every phone keeps all of it loaded all the time.
- The minimum radius is a promise Roblox can't break: even a phone short on memory isn't allowed to unload distant streets.
- This is the main reason memory is high and why it never drops.

### 3c. Furniture taking about 15 s

- Furniture isn't stored as ready-made models. The server builds every piece from its mesh id when a server starts.
- Home furniture is built last: after the shop props, the store cars and the apartment's own furniture.
- The code notes say the whole set takes "about 15 s on a new server". On a server that's already running, it's quick.
- In short: the first player on a new server waits for the server to build all the furniture.

### 3d. Scripts aren't the problem

- All game scripts together use about 6.6 MB of memory. The largest is the tree sway at 0.6 MB.
- In the MicroProfiler, scripts never reached the main thread's top list. Scene and lighting updates lead at about 8 ms.
- Every per-frame loop except four is throttled or distance-limited. The four that aren't are small:
  - the route-guide dots;
  - the dogs (all players' dogs, at any distance);
  - the tool-motion raycasts;
  - the phone rebuilding an app while it's lowered.

## 4. Leak and cleanup checks

- **Phone:**
  - All 12 apps were opened 180 times in all.
  - After the first round, the phone's interface stayed at 749 objects, with connections flat at 37.9 MB and interface memory flat.
  - Each screen is built once and reused. No leak.
- **Wallpaper shop:** opening it and scrolling to the bottom didn't measurably change texture memory in Studio (137.9 MB before and after). The list uses the 576×1024 uploads, not the 2–5 MB originals. A check on your phone would confirm it.
- **Jobs and dogs:** the code review found that:
  - dogs, the leash, gear and job props are removed on finish, cancel, quit and leaving;
  - every per-player table is cleared when a player leaves.
- **One small leak:** the route guide moves an attachment onto the player and never removes it. One builds up per new route until the player respawns. It's tiny, but it should be fixed.

## 5. Optimizations already in place

- Streaming is on. Store-car bodies stream as single units.
- Automatic level of detail is on for almost every mesh.
- Residents and traffic update less often when far away (rate tiers).
- Tree sway runs at 15 Hz with bulk moves. Butterflies are hidden beyond 160 studs.
- The HUD, ambience and career checks are throttled (0.1–0.5 s).
- The phone keeps at most 8 recent furniture models cached, besides your own.
- Clothing pieces are built first, so outfits appear at about 8 s.
- Per-player data is cleaned up when a player leaves. Rate limiters don't hold players in memory.

## 6. Proposed plan, by priority

| # | Change | Visible? | Expected effect | Effort |
|---|---|---|---|---|
| 1 | **Tree line and map trees: same meshes, newer part type (MeshPart, automatic detail).** Same trees, same places, same shadows. | Not up close; far trees use simpler versions. Needs your OK (trees). | The largest single GPU saving. The 3.6 M triangles mostly drop for trees in the distance. | Small (about 1 hour plus before/after screenshots) |
| 2 | **Let phones shed far-away town when short on memory:** minimum streaming radius 3,000 → about 512; the target stays 3,000. | Capable phones: no change. Low-memory phones: the farthest streets may unload. Needs your OK (world setting). | Lets Roblox keep memory under control on phones that need it. It can't promise under 1,000 MB. | Small |
| 3 | **Furniture ready at spawn:** build the furniture once in Studio and store it as ready-made models (or, at least, build the joining player's own pieces first). | No. | Furniture at spawn instead of about 15 s on a new server. Player data and purchases are untouched. | Medium (2–3 hours plus tests) |
| 4 | **Small code fixes:** the route-guide leak; skip the route dots when there's no route; reuse raycast settings in the dog and tool code; pause dog animation for far-away dogs; don't rebuild a phone app while the phone is lowered. | No. | Small CPU savings and no slow build-up. | Small–medium (about 2 hours) |
| 5 | **Shadows:** turn off shadows only on small objects inside buildings that sunlight never reaches; tree-line shadows stay on. I'd show before/after screenshots first. | Possibly, slightly. Needs your OK. | Smaller shadow pass (13–24 M triangles today). | Medium |
| 6 | **Later, optional:** SLIM distant models (a Roblox beta that shows cheap stand-ins for far streets). Also the dog animations (about 10,000 small objects every player loads) could become uploaded animations. | Beta. | Further memory savings. | Medium |

**Not proposed:**
- removing trees, landscaping, furniture or decorations;
- turning off tree-line shadows;
- changing the shop lighting;
- lowering the graphics quality setting from code.

**Expected result:** my estimate, to be confirmed on your phone, is that items 1, 2 and 4 bring the heavy views (Maplewood, park, dog walk) from about 29–35 FPS to about 40–50 FPS on the test phone. Item 2 lets memory fall on phones that need it. Item 3 fixes the furniture wait.

## 7. Milestone 11 or separate?

**Recommendation:** item 3 (furniture) and the leak in item 4 are bug fixes and can go into the Milestone 11 closeout. Items 1, 2, 4 (the rest) and 5 would be a short **performance pass of their own**, after the closeout and before Milestone 12, measured before and after on your phone.

## 8. Testing (yours, on the phone)

Studio can't measure a phone. For each change, the before and after need:
- the same phone;
- the same graphics setting (Automatic);
- the place version written down;
- the same spots: the apartment, Maplewood street, the park, and during a dog walk.

The extended sessions (15–120 minutes) and multiplayer counts from the report are still to do and need real devices and players.

**Also seen in the logs:** one asset (`rbxassetid://203785492`) fails to load with "Asset type does not match" on every start. It's harmless, but worth fixing.
