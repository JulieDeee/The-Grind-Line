# Milestone 4G: final testing and optimization (2026-12-10)

Day and night (4F) is deferred as a future enhancement ([UPGRADE_BACKLOG.md](UPGRADE_BACKLOG.md),
"Day and night"). The fixed afternoon daylight stays as it is.

## Summary

- **Biggest cost: shadows.** The shadow pass draws about 70% of all triangles (about 21M of 29M from
  the overview). Turning shadows off for testing roughly doubled frame rate in Studio. That would change the
  look, so it was not done. The lighting is unchanged.
- **Biggest shadow casters:** the tree line (about 5M shadow triangles), the park (about 4M), the
  street trees (about 3M) and the houses (about 2M). These shadows fall where players walk, so they
  stay. A trial that turned off shadows on the far woods was reverted at your request: the tree line
  keeps its shadows.
- **Changed (same look):**
  - **Parked cars.** The 8 parked sedans (744 pieces) and the traffic vehicles (153 pieces) were set to
    always draw at full detail. They now use Roblox's automatic detail: identical up close, lighter far
    off.
  - **Porch lights.** The 9 porch lights no longer cast shadows. In daylight a porch light has no
    visible effect, but each shadowed light costs a shadow map every frame.
- **Every job works.** All 14 job types were rung, accepted and finished. Pay, tips, XP, skill XP and
  stars all matched the rules. Cancel, Quit and disconnect behave as designed and free the property.
- **Needs you:** a real phone, a multiplayer session, saving and reconnecting with live data, and
  the StreamingEnabled copy. Steps are below.

## Before and after

Measured from the same fixed camera views in a Studio playtest. Triangles and draw calls come from
`SceneAnalysisService`, and are what the graphics card is asked to draw each frame.

| View | Triangles before | Triangles after | Draw calls before | Draw calls after |
|---|---|---|---|---|
| Oak Ln houses | 28.9M | 28.2M | 4,140 | 3,999 |
| Main Street | 22.4M | 20.9M | 3,135 | 1,831 |
| Park | 22.4M | 22.4M | 1,777 | 1,174 |
| Overview (high above) | 29.6M | 28.5M | 4,212 | 3,694 |

Frame rate in Studio isn't a fair measure here. Studio runs the server, the player and the editor in
one program, and slows down whenever its window isn't in front. The same view read anywhere from
6 to 25 fps between runs. The best Studio readings, before: Oak Ln 25 fps, Main Street 22, Park 9,
Overview 7. A real phone test (below) is the measure that counts.

Other findings:

- **Graphics card:** in a steady moment at Oak Ln, the graphics card took about 17 ms a frame and the
  CPU's drawing work about 15 ms. With no shadows at all: 6 ms and 12 ms.
- **Frame pattern:** a long frame (about 170 ms), then three quick ones, repeating. The CPU runs ahead
  and waits for the graphics card, which matches the shadow cost.
- **Memory:** about 2.7–3.3 GB in Studio, but that includes the server and Studio itself. Game
  scripts use only about 5 MB on the player's side and 2 MB on the server. Textures are 178 MB and
  meshes 51 MB.
- **Not a cost:** physics (about 1 ms), scripts (heartbeat about 1.3 ms), the 6 pedestrians, 3 vehicles
  and 16 customers.
- **Far-away test area:** `EnvironmentTest` (your benchmark area at x 3000) holds 4,063 parts. In
  testing it still added about 1.7M shadow triangles, though it's far out of view. Also in the place:
  the loose generated models at the top of Workspace (the paint brush, pressure washer, spray gun,
  paint can, `GunLook` and `Folder/WomanCardigan`), which also cast shadows. None were touched.

Things tried on my test screen only, not kept:

- **Tree line shadows off:** removed about 5M triangles, but changed the look. Reverted.
- **Tree line rebuilt as automatic-detail meshes:** overview about 30M to 22M triangles. The
  rebuilt woods didn't look identical in a side-by-side, and it needs the map generator changed. On
  the backlog.
- **Shadows off for the 44 interior ceiling lights:** no clear gain, so left on.

## Cleanup of test assets (2026-12-11, approved)

Moved out of Workspace into `ServerStorage.ArchivedDevAssets`. Things in ServerStorage stay in the
place but are never drawn or sent to players. To restore, drag them back into Workspace. Place
version 275 also has them in Workspace, as a second backup. What moved:

- `EnvironmentTest` (the benchmark lot at x 3000, 4,063 parts);
- `Folder/WomanCardigan` (a loose copy; the pedestrian's own copy stays in
  `ReplicatedStorage.Pedestrians`);
- `GunLook`;
- the four generated models: paint brush, pressure washer spray gun, paint can and pressure washer
  machine.

Checked before moving:

- **No script finds them by name.** The kit's benchmark builder makes `EnvironmentTest` only when
  run by hand, and the ambience skip list just finds nothing.
- **The game's own tools don't use these copies.** They load the same meshes by asset id from
  `Config/Props.luau`. After the move, the brush, can, spray gun and washer machine all built
  normally, and a Pressure Washing and a Fence Painting job ran and paid.
- **Shared meshes are unaffected.** The car, the trees and the lanterns use separate copies.

| View | Triangles before | Triangles after | Draw calls before | Draw calls after |
|---|---|---|---|---|
| Oak Ln houses | 27.7M | 24.7M | 3,841 | 3,049 |
| Main Street | 21.1M | 21.2M | 1,876 | 1,906 |
| Park | 22.3M | 22.1M | 1,146 | 1,089 |
| Overview | 27.7M | 27.7M | 2,486 | 2,902 |

On the player's side:

- **Instances:** 49,231 → 44,004.
- **Texture memory:** 170 MB → 151 MB.
- **Mesh memory:** 66 MB → 50 MB.
- **Part memory:** 144 MB → 135 MB.

The biggest gain is at Oak Ln, about 11% fewer triangles. Studio's total memory reading includes
the server and Studio itself, so it isn't comparable. Lighting and all tree shadows are unchanged.

## How the place was changed

- `ServerStorage.StoreCars.77713543355518`: a saved copy of the store sedan with automatic detail.
  Only Studio can set that, so `PropService` now parks this copy and falls back to the store's own
  copy if it's missing. The same sedan in the same 8 driveways, the same colors.
- `ReplicatedStorage.Vehicles`: the traffic vehicle bodies use automatic detail.
- The 9 porch lights in Maplewood and `EnvironmentTest`: no shadows. The house builders
  (`src/kit/Home.luau` and `src/kit/Colonial.luau`) do the same for future houses.

## Gameplay regression (Studio, one player)

All 14 job types were rung, accepted and finished at 95% quality, from level 1 (the level gate is
skipped by the Studio test button):

| Job | Customer | Pay | Tip | XP | Skill XP |
|---|---|---|---|---|---|
| Car Wash | Kim | 100 | 10 | 45 | Automotive Care 56, Customer Service 6 |
| Center Gardening | Collins | 400 | 40 | 160 | Landscaping 200, Customer Service 13 |
| Dog Walking | Alvarez | 100 | 10 | 45 | Animal Care 56, Customer Service 6 |
| Fence Painting | Brooks | 200 | 20 | 85 | Property Maintenance 106, Customer Service 6 |
| Garden Cleanup | Grant | 50 | 5 | 25 | Landscaping 31, Customer Service 6 |
| Grocery Delivery | Brooks | 45 | 5 | 20 | Logistics 25, Customer Service 13 |
| Grounds Gardening | Collins | 175 | 18 | 75 | Landscaping 94, Customer Service 13 |
| Grounds Mowing | Foster | 225 | 23 | 95 | Landscaping 119, Customer Service 13 |
| Group Dog Walk (4 dogs at level 7) | Alvarez | 175 | 18 | 75 | Animal Care 94, Customer Service 6 |
| House Cleaning | Davis | 175 | 18 | 75 | Cleaning 94, Customer Service 6 |
| Lawn Mowing | Alvarez | 75 | 8 | 35 | Landscaping 44, Customer Service 6 |
| Leaf Blowing | Collins | 150 | 15 | 65 | Landscaping 81, Customer Service 6 |
| Pressure Washing | Cooper | 250 | 25 | 100 | Cleaning 38, Property Maintenance 88, Customer Service 6 |
| Window Cleaning | Grant | 125 | 13 | 55 | Cleaning 38, Property Maintenance 31, Customer Service 6 |

- **Money:** cash went up by exactly pay plus tip each time (10% tip, "Excellent" at 95%).
- **XP and skills:** XP matched the job's XP. Skill XP used the 1.25× Excellent rate. Levels went up
  as expected (level 1 to 8 over the run).
- **Stars:** +1 per job.
- **Cancel** (the game cancels): no star or cash lost, and the property is freed.
- **Quit:** −1 star once, and the property is freed.
- **Disconnect** (the cleanup run without leaving): no star or cash lost, and the property is freed.
- **Property reservations:** while a job is on, its property is listed as held by the player, and it
  clears the moment the job ends.
- **Customers during a job:** checked in the previous round (Mr. Alvarez mowing). He watches, rests,
  steps and moves between the driveway corner and the driveway, always off the work.
- **Population:** 6 pedestrians (Ped01 to Ped06) and at most 3 vehicles at once.
  - Your 4G request asked to confirm 9 pedestrians and 4 vehicles. Afterwards you said that was still
    too busy, and it's now 6 and 3 (`Config/Districts.luau`). It was kept at 6 and 3.
- **Main St and Maple Ave:** watched for 150 s. At most 2 vehicles at the junction at once, never 2
  stopped together, and the longest any one vehicle stood still was 3 s (a normal stop). No
  congestion. The stuck detection from Milestone 4 grants the junction to a vehicle that waits 25 s,
  and that never had to happen.
- **Asset 203785492:** not in the game. See [UPGRADE_BACKLOG.md](UPGRADE_BACKLOG.md).
- **Automated tests:** 96 passed, 0 failed. Formatting is clean, and the lint has 0 errors (1 old
  warning).

## Tests that need you

These can't be done from Studio by me: they need a phone in your hand, several real players, or live
saving.

### 1. Real phone (most important)

**Passed (2026-12-11, your report):** you played the published game on your phone and it works
fine. No frame-rate or memory numbers were recorded. If a spot ever feels slow, the steps below
say what to note.

1. Publish the current version (File > Publish to Roblox). The game must be published for a phone to
   load it.
2. On a typical phone (not the newest), open the Roblox app and join the game. If it isn't public,
   use your own account, or a friend added to the experience's permissions.
3. Turn on the frame-rate readout: in the Roblox menu (≡), Settings, turn on "Performance Stats".
   Note the frame rate (FPS) and memory (Mem).
4. Note the frame rate and memory in each place:
   - right after spawning;
   - standing on Oak Ln;
   - on Main Street outside the shops;
   - in the park by the fountain;
   - while doing a mowing job and a dog walk.
5. Note how long it takes from tapping Play until you can move.
6. Try:
   - answering a call on the phone;
   - opening each phone app;
   - reading the job card;
   - using a tool (mower, hose, leaf blower);
   - walking with the on-screen joystick;
   - following the navigation arrow.

   Note anything too small to read or hard to tap.
7. Target: 30 FPS or better. If it's lower, tell me which spot and the numbers.

### 2. Multiplayer

**Passed (2026-12-11, Studio test with 2 players, run through the dev tools):**
- **One house, one player:** while Player 1 held a mowing job at 12 Oak Ln, Player 2 asked for 25
  calls across all five jobs that house offers and never got it. After Player 1 cancelled, it came
  up for Player 2 on the first call.
- **Park and Community Center at the same time:** Player 1 mowed the Park while Player 2 gardened
  at the Community Center. The Park wasn't offered to Player 2 meanwhile: like a house, each place
  holds one job at a time. Player 2's game received Player 1's work updates, and both were paid
  (Player 1 $248, Player 2 $193, both Excellent).
- **Leaving mid-job:** Player 1 was removed from the server halfway through mowing 12 Oak Ln. At
  that moment Player 2's game got the update that clears Player 1's work, and 12 Oak Ln came up for
  Player 2 on the first call. No errors in the server log.

1. In Studio, open the Test tab. Set "Clients and Servers" to 2 players and press Start.
2. In player 1, accept a job at a house. In player 2, try to get a call for the same house: it should
   not be offered while player 1 holds it.
3. Both players take jobs at the shared places (the Community Center and the park) at the same time.
   Each should see the other working, and both get paid.
4. Close player 1's window in the middle of a job. Player 2 should see the work go away and the
   property become free.

### 3. Saving, leaving and coming back

**Passed (2026-12-11, your test in the published game):** cash and stats were all there after
leaving and rejoining.

Noticed during that play, and followed up:
- **The apartment's walls appear late after joining:** the outside walls (siding and plaster) are
  CSG unions. Each device loads a union's shape in the background after joining, and a script
  can't wait for it or speed it up. In a Studio test the front and side walls were still missing
  about a minute after joining. They had appeared several minutes later. A loading screen can't
  cover this.

  **Fixed (approved 2026-12-11):** the apartment's four outer walls are now plain parts: siding
  and plaster tiled around the openings, plus the window frames and doors. They show the moment a
  player joins, with the same look. The wall parts are also solid now. Before, the camera
  started just outside the back wall, because the camera passes through parts that don't collide
  and through invisible ones. That was why you saw the outside. In a Studio test the room was
  complete at join, the doors still swing, and walking out and back in works. Kit:
  `Storefront.plainWall`, `Apartment.plainOpenings`, `Build.plain`.
- **Leaf blowing finishes early, then waits:** **fixed (approved 2026-12-11)**, the minimum is now
  30 s at a house lawn instead of 50 s. After your timing (about 20 s at the shops, 30 to 40 s at
  houses) each place got its own minimum: 15 s at the shops, 18 s at the Community Center, 20 s at
  the Park. Pay, XP and tips are unchanged.

Studio can't save player data for this place: Studio's API access is off, and I haven't changed that.

1. In the published game, do a job and note your cash, level, stars and skills.
2. Leave and rejoin. Everything should be the same.
3. Leave in the middle of a job, then rejoin. You keep your stars, the job is gone and the customer is
   free again.

### 4. StreamingEnabled, in a copy only

**Skipped for now (2026-12-11, your decision):** the game runs fine on your phone with streaming
off, so there's no need yet. Come back to it if players on older phones report lag or slow
loading, or once Maplewood grows (the Garage and new areas). StreamingEnabled stays off.

Streaming loads only the part of the world near each player. It can help phones, but it can also
break things that expect the whole world to be there. Steps:

1. In Studio: File > Save to File As, and save a copy (for example `GrindLine_StreamingTest.rbxl`).
2. Open the copy, select Workspace, and turn on `StreamingEnabled`. Leave the other streaming
   settings at their defaults.
3. Press Play and check:
   - every job type still rings, starts and finishes (the far ones too, like the park and the
     Community Center);
   - customers and pedestrians show up as you walk toward them;
   - traffic drives normally;
   - the navigation arrow points to far jobs.
4. Tell me what breaks. The main place stays as it is until you decide.

## Recommendations

1. **Run the phone test first.** On phones Roblox lowers shadow quality and distance by itself. The
   phone numbers decide whether more is needed.
2. **Done 2026-12-11:** the benchmark leftovers were archived, with your OK (see "Cleanup of test
   assets").
3. **If phones still run slow:** the tree line and street trees as automatic-detail meshes (about 25%
   fewer triangles in testing). It needs a careful visual match first.
4. **Before adding more streets:** merge the house trim (muntins, louvers and railings: about 5,300
   parts for 8 houses), as already on the backlog.
5. **StreamingEnabled:** only after the copy test above passes.

## Not changed

Lighting, shadows on trees and buildings, the tree line, every job's pay, XP, skills, stars and
rules, the customers and their portraits, the world layout and StreamingEnabled (still off).
