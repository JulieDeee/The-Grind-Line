# Performance results, 2026-12-14

These are the results of the changes you approved after the performance review (`PERFORMANCE_REVIEW_2026-12-14.md`), items 1–4. Item 5 (indoor object shadows) is **on hold**, as you asked: nothing about shadows has changed.

**Place version:** 508 for items 1–4; **509** adds the 15% tree-line thinning you chose (section 2). Both are saved in Studio and go live when you publish.

**What did not change:**
- no landscaping, furniture or decorations were removed. The only trees taken out are the 23 hidden back-row tree-line trees you approved (15%), and they are kept in storage;
- tree-line shadows are on;
- the shop lighting is unchanged;
- no graphics quality setting was changed.

**Studio numbers vs phone numbers:** these are Studio measurements at the highest quality. A phone runs at a lower quality level, where the far trees switch to their simpler versions sooner, so the phone should gain at least as much as Studio shows. Your phone test is the real measure.

## 1. Trees: newer mesh type (item 1)

- **What changed:** all 175 trees changed part type, keeping the same meshes: 155 in the tree line and 20 in town.
  - That is 550 tree parts, changed from the old mesh type (SpecialMesh) to MeshParts with automatic level of detail.
  - Every tree keeps its position, size, rotation, color, material and shadow.
  - The largest change to any tree's outline is 0.002 studs.
  - Each tree also got its base and height saved on it. The tree sway uses these to find the tree again after it streams out and back in.
- **Up close:** a pixel comparison of the close-up screenshot, before and after, differs only by the leaves' wind sway.
  - The sheet is `captures/perf_2026-12-14/1_trees_meshpart_before_after.jpg`.
  - Note: the park "before" shot was taken slightly more zoomed out than the "after" shot; the other rows use identical cameras.

**Triangle counts (millions), current tree count.** "Visible" is what the screen draws; "shadow" is the shadow pass.

| Camera | Visible before | Visible after | Change | Shadow before | Shadow after | Change |
|---|---:|---:|---:|---:|---:|---:|
| Street, north edge | 0.87 | 0.95 | +0.08 | 10.99 | 5.85 | −47% |
| Street, south edge | 0.98 | 0.98 | 0 | 7.42 | 5.62 | −24% |
| Park | 1.77 | 1.92 | +0.15 | 8.47 | 6.08 | −28% |
| Aerial, north | 5.78 | 4.69 | −19% | 15.23 | 10.06 | −34% |
| Aerial, south | 13.75 | 10.53 | −23% | 11.53 | 6.73 | −42% |
| Maplewood, eye level | 5.22 | 5.08 | −3% | 16.62 | 12.67 | −24% |
| Maplewood, from above | 13.91 | 10.35 | −26% | 10.88 | 6.00 | −45% |
| Main Street (new spot, after only) | – | 1.69 | – | – | 9.54 | – |

**How to read it:**
- Views where the trees are close (the two streets, the park) draw the trees in full, as they should: that's what keeps them looking the same up close. The small rises there (+0.08 M, +0.15 M) are within the measurement's spread.
- Views where most trees are far away (from above, Maplewood) draw 19–26% fewer triangles.
- The shadow pass is 24–47% lighter in every view, with tree shadows still on. Shadows are drawn from the simpler tree versions.
- The old Main Street camera turned out to be inside the apartment building, so it has been replaced with a street-level one. It has no "before" number.

## 2. Tree-line thinning: preview only (nothing removed)

- Trees were only hidden on screen for the screenshots and counts. **All 155 tree-line trees are still in the place.**
- **How the trees were chosen:** from 356 street-level spots, each tree was scored by how much of it can be seen. The least-visible trees were picked, and never two well-seen trees close together.
  - 25% = 39 trees, mostly the back row of the north edge, hidden behind the front row.
  - 40% = 62 trees, which reaches trees in the single-row edges.
- **Sheet:** `captures/perf_2026-12-14/2_treeline_thinning_preview.jpg`. It uses the same five cameras: two streets, the park, and two aerial views.

**Triangle counts (millions), visible / shadow, with the new mesh type:**

| Camera | Current, 155 trees | 25% thinner, 116 trees | 40% thinner, 93 trees |
|---|---|---|---|
| Street, north edge | 0.95 / 5.85 | 0.58 / 5.12 | 0.51 / 4.89 |
| Street, south edge | 0.98 / 5.62 | 0.95 / 5.55 | 0.90 / 5.41 |
| Park | 1.92 / 6.08 | 1.41 / 5.43 | 1.34 / 5.34 |
| Aerial, north | 4.69 / 10.06 | 4.11 / 10.58 | 3.91 / 9.78 |
| Aerial, south | 10.53 / 6.73 | 10.15 / 6.08 | 9.87 / 6.00 |
| Maplewood, eye level | 5.08 / 12.67 | 5.05 / 12.85 | 4.94 / 12.66 |
| Maplewood, from above | 10.35 / 6.00 | 10.01 / 6.96 | 9.76 / 5.90 |
| Main Street | 1.69 / 9.54 | 1.65 / 9.12 | not measured |

The same three options with the old mesh type (before the conversion) are in section 6.

**My read:**
- **25%** looks almost the same. The north edge stays a full row, with a little more sky between treetops. On top of the conversion it saves another 0.03–0.5 M visible triangles, depending on the view.
- **40%** shows real gaps: open water at the end of the south street, and holes in the south and north-east rows. It saves only a little more than 25%.
- **Recommendation:** the conversion gives most of the gain on its own. I'd keep all the trees. If you want the extra saving, 25% is the most I'd take. Your call; nothing is removed until you approve.

### Your choice: 15% (applied, place version 509)

- **Which trees:** the 23 least-visible tree-line trees, all in the back row of the north edge, behind the front row.
  - Their highest visibility score is 13.6; trees people actually see score 100–380.
  - No tree in town, in the park, in the yards or on Main Street was touched.
- **Kept, not deleted:** the 23 trees are in `ServerStorage.TreeLineThinned`. Each is marked with where it came from, so any of them can be put back exactly where it stood.
- **Kept in the town generator too:** `tools/build-map.luau` (the TreeLine section) leaves the same 23 north back-row spots empty, so a rebuilt map keeps the thinning.
  - Each generator spot was checked against the place: every one lands nearest to the tree that was removed, with at least 3.3 studs to spare to any other tree.
  - Every other tree keeps its exact position and look.
  - A unit test checks the list stays at 23 spots, in the north back row only.
- **Sheet:** `captures/perf_2026-12-14/3_treeline_thinned_15.jpg`. It shows before and after from the same five cameras. The north edge is still a full row.

**Triangle counts (millions), visible / shadow, new mesh type:**

| Camera | 155 trees | 132 trees (15% thinner) |
|---|---|---|
| Street, north edge | 0.95 / 5.85 | 0.75 / 5.37 |
| Street, south edge | 0.98 / 5.62 | 0.98 / 5.62 |
| Park | 1.92 / 6.08 | 1.58 / 5.54 |
| Aerial, north | 4.69 / 10.06 | 4.33 / 9.50 |
| Aerial, south | 10.53 / 6.73 | 10.35 / 6.73 |
| Maplewood, eye level | 5.08 / 12.67 | 5.28 / 13.60 |
| Maplewood, from above | 10.35 / 6.00 | 10.17 / 6.00 |
| Main Street | 1.69 / 9.54 | 1.68 / 9.45 |

- The views that look at the north edge (the north street, the park, the north aerial) gain the most: 0.2–0.35 M fewer visible triangles.
- The south views don't change, since no south trees were removed.
- The Maplewood eye-level reading came out slightly higher. That view doesn't face the north edge, so the difference is the measurement's normal spread.

**From the original old-mesh tree line (section 6) to now:** the far views went from 13.9 M to 10.2 M visible (Maplewood from above), and the north street's shadow pass from 11.0 M to 5.4 M.

## 3. Streaming (item 2)

| Setting | Before | Now |
|---|---|---|
| Minimum streaming radius | 3,000 | **512** (≥ 420, the traffic draw distance) |

> **Reversed 2026-12-14 (bug B2):** the minimum is back to 3,000 (your approval). **Correction (2026-12-15):** the 512 minimum did not cause the freezes or the pull-backs; the freezes happened at 3,000 too, and the pull-backs were connection slow-downs that Server Authority turned into corrections. See [BUG_2026-12-14_MOVEMENT_PULLBACK.md](BUG_2026-12-14_MOVEMENT_PULLBACK.md).
| Target streaming radius | 3,000 | 3,000 (unchanged) |
| Unloading | Default: only when the phone is short on memory | unchanged |
| City skyline backdrop | streamed like the rest | **always kept loaded**, as it effectively was before |

**What it means:**
- A phone with enough memory keeps the whole town, exactly as before.
- A phone short on memory may now let go of areas more than 512 studs away. Before, it wasn't allowed to.
- The skyline is 664+ studs from the town centre, so it would have been the first thing to go. It is now kept, so the view past the tree line never changes. It is 354 parts, the same as it costs today.
- Every room's box is saved on the room, so the ambience (indoor sounds) doesn't need the room's parts loaded. Checked: all 18 rooms.

**Worst-case test in Studio:** Studio can't imitate a phone that's short on memory. For one test only, I forced unloading of everything beyond 512 studs, then put the settings back.
- **Bike ride:** about 1,500 studs at bike speed (30 studs/s), with a grocery delivery running: apartment → Maplewood → east edge → Main Street → Community Center → park → west side.
  - No town building and no tree was ever missing along the way. All 155 tree-line trees stayed loaded.
  - The yellow trail was redrawn as the player rode. It blanked for one second during one redraw, and its pin stayed up.
  - The only thing that unloaded was the skyline, which is now kept.
- **Not covered by this test:**
  - the NPC conversations;
  - the hand-over at the door;
  - the purchased furniture.

  These run on persistent parts or on the server, and they passed the normal tests in section 5.

## 4. Furniture ready at once (item 3, Milestone 11 closeout)

- **Before:** a new server loaded every prop mesh from Roblox one by one: 97 meshes, furniture ready **26.4 s** after start in today's Studio test (the code notes said about 15 s).
- **Now:** the 104 prop meshes are saved in the place (`ServerStorage.PropMeshCache`), and a new server copies them instead. Furniture is ready **0.2 s** after start, with all 97 from the saved copy and 0 loaded.
  - A prop added later that isn't saved yet still loads the old way.
  - The log line `[PropService] furniture ready …` shows the timing on every start.
- **Ownership is unchanged:**
  - The templates stay on the server.
  - A player is sent only the pieces their own home uses.
  - Placing a piece still checks that they own it.
- **Tested:** the test player was given one lamp. It was the only piece sent to them and the only piece drawn in their home.
- **Not tested in Studio:** joining a server that's already running needs two devices. That path is the same one that already worked (the templates are simply there sooner).

## 5. Code fixes (item 4)

| Fix | Where | Result |
|---|---|---|
| **Route guide leak:** the attachment the trail puts on your character is now removed with the trail | NavigationController | Tested: 5 jobs in a row (apartment ×3, inside the grocery, outside). One attachment while a trail shows; none after each job ends. The trail showed every time. |
| The trail is planned again after riding 150 studs (needed with streaming, since a route can only go through loaded ground) | NavigationController | Tested in the worst-case ride |
| Trail dots that haven't moved aren't repositioned every frame | NavigationController | Tested (trail looks the same) |
| Dogs more than 300 studs from your camera aren't animated | DogController | Code + unit check |
| Another player's dog comes back when that player streams back into view | DogController | ⏳ needs two devices |
| Ground and wall raycast settings are reused instead of made every frame | DogController, ToolMotionController | Code + unit check |
| The phone doesn't rebuild the open app while it's lowered; it redraws when raised | PhoneController | ⏳ phone |
| Trees without saved attributes come back after streaming | Trees | Code + unit check |

## 6. Old mesh type, for reference (before the conversion)

Visible / shadow triangles (millions):

| Camera | Current | 25% thinner | 40% thinner |
|---|---|---|---|
| Street, north edge | 0.87 / 10.99 | 0.56 / 8.34 | 0.56 / 7.84 |
| Street, south edge | 0.98 / 7.42 | 0.95 / 7.33 | 0.90 / 3.45 |
| Park | 1.77 / 8.47 | 1.41 / 7.30 | 1.34 / 7.03 |
| Aerial, north | 5.78 / 15.23 | 4.90 / 14.23 | 4.48 / 13.09 |
| Aerial, south | 13.75 / 11.53 | 12.58 / 9.39 | 11.90 / 10.11 |
| Maplewood, eye level | 5.22 / 16.62 | 5.22 / 16.52 | 5.16 / 16.42 |
| Maplewood, from above | 13.91 / 10.88 | 12.72 / 9.30 | 12.04 / 8.74 |

## 7. Automated tests

- Lune: **275 passed, 0 failed**. That includes 3 new checks:
  - the route guide removes its attachment;
  - prop meshes come from the saved copy first, and placing furniture still checks ownership;
  - trees and far dogs come back after streaming.
- Formatting check (StyLua): clean.

## 8. Phone calls (investigated 2026-12-14; nothing changed)

**Your observation (version 508, on the phone):** during a call, the performance graphs showed a lot of orange.
- Memory 1,118 MB, CPU 34.0 ms, GPU 31.3 ms, about 29 FPS, ping 34 ms.
- The call was a **real call to your phone**, not a call in the game.

### A real call on the device

During a real call, the phone puts the call first: the call screen, the dialer and the switch of the audio over to the call. Roblox gets less time, and it may be paused for a moment if the call screen covers it. Its graph shows those frames as slow (orange). That comes from the phone itself, not from the game.
- The readings fit this: 34 ms CPU and 31 ms GPU are at the slow end of your normal version 508 range (22–34 ms).
- Memory and ping were normal.
- **To confirm on your phone:** about 30 seconds after a call ends, the graph should be back to your usual numbers at the same spot.

### The in-game ringing call (measured anyway)

**How it was measured:**
- One spot on a Maplewood street, camera held still.
- Roblox's frame profiler, counting only the interface's own work: layout, text and drawing the phone screen.
- Studio's own idle time was left out, because Studio slows itself down when its window isn't in front.

**Measured in Studio** (a desktop computer):

| Step | Interface work per frame |
|---|---:|
| Phone down | ~0.12 ms |
| Phone open on the home screen, nothing moving | ~0.12 ms |
| **Phone ringing** | **~0.40 ms** |
| After the call (phone down) | ~0.12 ms |
| Phone open, only the "buzz" shake running | ~0.22 ms |

- While it rings, the pulsing rings, the wiggling Answer button and the buzz shake move every frame, so the phone screen is redrawn each frame. That costs about **0.3 ms per frame extra**; the buzz is about a third of it.
- The ringtone's cost was too small to measure.
- The first 1.6 s of a call (call screen built, phone sliding up, ringtone starting) showed no one-off spike beyond Studio's normal ups and downs.

**Estimated for a phone (not measured):**
- A phone's processor is a few times slower than the Studio computer, so expect roughly **1–1.5 ms per frame**.
- That's on a 30–35 ms frame, and only during the 12 seconds a call rings: about 3–5% of a frame, briefly.
- Your phone's own graphs are the real measure.

**Decision (yours):** the ringing animation, vibration, ringtone and Answer button stay exactly as they are. The cost doesn't justify reducing them, and they give the phone its personality.

## 9. The new performance baseline

**Place version 509** is the baseline from now on:
- trees on MeshParts with automatic detail;
- the tree line thinned by 15% (132 trees);
- streaming at minimum 512 / target 3,000, with the skyline always kept;
- furniture from the saved meshes;
- the code fixes in section 5;
- tree-line and indoor shadows on;
- the shop lighting and phone effects unchanged.

You'll keep watching performance during normal play on your phone and report any slowdown that recurs or lasts.

**Not planned** unless you ask: further tree thinning, shadow reductions or other visual compromises.

## 10. Still to check, and remaining concerns

- **Your phone test:** the same phone, Automatic graphics, place version 508, at the same spots (apartment, Maplewood street, park, during a dog walk).
- **Two devices:**
  - joining a server that's already running (furniture);
  - seeing another player's dog from far away and then up close.
- **Indoor object shadows (item 5):** on hold. If the phone numbers still need it, I'll bring before/after screenshots and the expected saving first.
- **Shadow pass:** it's still large in some views (5–13 M triangles). Most of it now comes from houses, the park and indoor objects, not trees.
- **Old warning:** the asset warning `rbxassetid://203785492` ("Asset type does not match") still appears on each start. It's harmless, and not part of this pass.
