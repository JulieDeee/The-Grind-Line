# Bug: being pulled the opposite way while moving (2026-12-14) — potential B2 blocker

**Status: reopened as a possible regression; side-by-side test approved and being set up. Nothing in production has been changed.**
- Production (version 513), Server Authority and the approved engine settings are untouched.
- Nothing is restored or republished without your approval.

## Your reports

| | First report | Live evidence: mobile data | Live evidence: Wi-Fi |
|---|---|---|---|
| Device | Samsung Galaxy S21 | S21 | S21 |
| Build | Live 509 (now 513, the same build) | 513 | 513 |
| Where | Threads three-stop route on the bike; then on foot towards Oak Lane and the market | Street | Grass near the tree line |
| What | Repeatedly pulled the opposite way from where you were going | Pulled back | **Pulled along the tree line for about 5 seconds** before forward movement returned |
| Ping | — | 47 ms | 45 ms |
| CPU / GPU | — | 16.75 / 18.95 ms | 20.01 / 18.48 ms |
| Memory | — | 1,019 MB | 931 MB |
| Sent / received | — | 3.26 / 4.63 KB/s | 5.29 / 16.06 KB/s |

**Your key point:** you never saw this before the version 509 / Rojo incident, despite a lot of playtesting. Since then you see it on both Wi-Fi and mobile data at 45–47 ms ping.

## What this changes

- **The connection explanation is withdrawn.**
  - 45 ms on Wi-Fi is a good connection.
  - A five-second pull is far longer than any network correction: at that ping, a Server Authority correction settles in about a tenth of a second.
  - Something is steadily making the server and your phone disagree, or steering the character.
- **The Rojo incident never reached players.**
  - The bad copies (510, 511) were never published (Roblox's own version list, below).
  - Live servers ran 509 until 513 replaced it with the same build.
  - Your first report was on live 509.
  - So what changed for you lies between your last good builds and 509, not in the incident.
- **That narrows it to version 508,** published at 08:23 on 14 Dec, 23 minutes before 509. You played 504 without the pull-back, and 508's performance pass is the only engine-level change since. See "What changed between 504 and 509" below.
- **Not reproduced in Studio yet.** The deciding step is the side-by-side test in separate test places. It needs your approval to set up (see the end of this report).

## 1. Timeline: Roblox's published versions against git

Read from Roblox's own version list through Open Cloud (read-only), times in your time zone. Git and Roblox are **not** identical:
- Several changes were made in Studio and exist only in the place versions: the tree MeshParts, the streaming radius, the furniture cache and the thinning itself.
- Git holds the code, plus the notes and generator changes about them.

| Published | When | What it contained (git + Studio) |
|---|---|---|
| 474 | 13 Dec 20:13 | Before Server Authority |
| 484 | 13 Dec 21:29 | **Server Authority on.** Your mobile playtest that evening was on this build. |
| 493 | 13 Dec 22:24 | Bike riding posture (IK), playtest fixes, Main Street lighting. Your phone play overnight, including the performance report, was on this build. |
| — | 13 Dec 23:03–23:58 | Wallpapers app (in Studio; it went live with 504) |
| 504 | 14 Dec 08:01 | Single deliveries ridden all the way |
| 508 | 14 Dec 08:23 | **Performance pass:** trees on MeshParts (Studio); **streaming minimum radius 3000 → 512** (Studio); furniture ready at once (cache in ServerStorage); small code fixes |
| 509 | 14 Dec 08:46 | Tree line thinned 15% (23 trees moved to ServerStorage) |
| 510, 511 | 14 Dec 10:26, 10:30 | **Not published.** Autosaves made after Rojo overwrote the map |
| 512 | 14 Dec 11:10 | Not published: your restore of 509 |
| 513 | 14 Dec 11:14 | Published: the same build as 509 |

**Last known good build: 504** (14 Dec 08:01). You confirmed you played on it without the pull-back. Server Authority was already on in 484, 493 and 504, so Server Authority by itself didn't bring this on.

**What went live between 504 and 509:** only version 508's performance pass and version 509's tree thinning. Everything else (wallpapers, single deliveries ridden all the way, the bike posture) was already in 504.

## 2. What changed between 504 and 509, and could it contribute?

| Change | Where | Could it cause a pull-back? |
|---|---|---|
| **Streaming minimum radius 3000 → 512** (target stays 3000) | Workspace, 508 | **Possible: the leading suspect.** At 3000 your phone always held the whole town. At 512 it may load and unload parts beyond 512 studs, and does so under memory pressure (you were at 0.9–1.0 GB). Under Server Authority the phone predicts with what it has loaded while the server has everything. Studio (a PC with plenty of memory) loads everything, which would explain why Studio doesn't show it. |
| **Trees on MeshParts** (same meshes and places) | Map, 508 | **Unlikely.** Leaves and branches are non-solid, as before. The only solid part of a tree is its invisible trunk post, and that wasn't changed. Checked: all 198 trees have it, none of the swaying parts are solid, and the sway never moves a trunk. |
| 23 trees thinned from the tree line | 509 | **Unlikely.** They're in ServerStorage, fully out of the world: nothing invisible was left behind. |
| Furniture ready at once (a mesh cache in ServerStorage) | 508 | **No.** It only affects furniture in homes. |
| Code fixes: dogs, phone redraw, tool raycasts, trees after streaming, route guide | 508 | **No.** None moves, steers or collides with a player. |
| **A Roblox engine update** | Roblox's servers and app | **Possible; can't be seen from here.** Server Authority is new. Roblox updates its servers and the phone app weekly, independent of our versions, so a change on their side on 14 Dec can't be ruled out. The side-by-side test separates this from our changes: if 504 also pulls today, it's Roblox's side. |

## 3. The Rojo incident: what it touched and what the restore brought back

- **What Rojo can change:** only the folders it is told to manage. Those are the code folders, Lighting, MaterialService, terrain decoration and one Players setting (`CharacterAutoLoads`). It has never managed:
  - Workspace physics, streaming or Server Authority settings;
  - StarterPlayer settings, collision groups or the character.
- **What it overwrote:** the map. The old 10 Dec map came back: SpecialMesh trees, no markers, the thinned trees back. That landed in the unpublished autosaves 510 and 511.
- **What your restore brought back:** the whole of 509. A place version holds the entire game: every Workspace property, ServerStorage, StarterPlayer and all scripts. Checked after the restore:
  - the tree, MeshPart and marker counts match 509;
  - all 171 scripts match the code on disk exactly. No src change was committed after 509 was published, so these are 509's scripts. This can be confirmed byte for byte once version 509 can be downloaded (see section 6).
  - Nothing was found duplicated, left over or missing.
- **What a place version doesn't hold** (Game Settings): avatar type, scaling, collisions and animations, server size, products. A restore doesn't touch these, and the incident couldn't have either. Please glance at **Game Settings → Avatar** to confirm nothing there was changed on 13–14 Dec.

## 4. Settings audit (Studio, version 513)

| Area | Value |
|---|---|
| Server Authority | AuthorityMode **Server** |
| Streaming | On; minimum **512**, target **3000**; integrity Default; stream-out Default |
| Physics | Gravity 196.2; fallen-parts height −500; air density 0.0012; no wind |
| Animation | Client throttling Default; retargeting Default |
| Character (StarterPlayer) | Walk 16 (the game sets its own speeds); jump power 50; max slope 89°; auto-jump on; touch movement **User Choice**; camera Classic, zoom 0.5–400 |
| Character model | Standard Roblox character: no custom StarterCharacter, no custom character scripts, no forked PlayerModule. StarterPlayerScripts holds only the game's Client script. |
| Collision groups | Made by the game at start: Residents never collide with Players or Default (checked on phone and server). No other groups. |
| Network ownership | Server Authority owns everything on the server. The game never sets network owners. |

**Can't be read by script.** Please read these seven in Studio's Properties panel (Workspace) and tell me the values:
- NextGenerationReplication, PlayerScriptsUseInputActionSystem, SignalBehavior and UseFixedSimulation. These should be on / on / Deferred / on.
- PhysicsSteppingMethod, ModelStreamingBehavior and AvatarUnificationMode.

## 5. Your seven areas: what's been checked

| Area | Result so far |
|---|---|
| 1. Server Authority prediction and correction | Logged every misprediction (Roblox's `Misprediction` event) in Studio with no lag, on foot. There were about 1 a second, only at starting and stopping, all tiny (0.02 studs), from Roblox's own running animation and speed. That's the normal level per Roblox's documentation. The live phone can't be logged this way (the event is Studio-only); the diagnostic below does it differently. |
| 2. Phone against server position and speed | Not yet measured on the phone: needs the diagnostic below. In Studio they agree to within 0.02 studs. |
| 3. Thumbstick input sticking or pointing the wrong way | The game has no input code, and the phone only hides the thumbstick while the full-screen phone is up (unchanged since before 493). A stuck thumbstick would match "five seconds then it came back". The diagnostic below records the thumbstick's direction against the movement. |
| 4. Invisible collisions and unexpected forces | None. No game code pushes, pulls or moves players. Nothing invisible is solid except the tree trunk posts, which never move, and the thinned trees are out of the world. Nothing phone-only can block a player. |
| 5. Streaming | **The leading suspect** (section 2). In Studio everything is loaded, so it can't show there. |
| 6. Jitter and packet loss | Your 45 ms Wi-Fi result rules the connection out as the main cause. The diagnostic records ping spikes and loss alongside each pull. |
| 7. Frame-time spikes | Not measurable on the phone yet: the diagnostic records frame time at each pull. |

## 6. The side-by-side test (approved 2026-12-14)

Production (The Grind Line, version 513) is never opened for editing, restored or published at any point.

### The four builds

| | Build | Server Authority | Streaming minimum | Tells us |
|---|---|---|---|---|
| A | 504 (last good) | On | 3000 | Does the old build still behave today? If it pulls too, it's Roblox's side, not ours. |
| B | 513 (current) | On | 512 | Reproduces the pull in the test experience |
| C | 513 | **Off** | 512 | Is Server Authority's correction what pulls you? |
| D | 513 | On | **3000** | Is the streaming change (508) the cause? |

Each build gets the **diagnostic recorder** ([tools/b2-diagnostic](../../tools/b2-diagnostic/)). It exists only in the test copies: Rojo never syncs `tools/`, so it can't reach the live game. Tried in Studio:
- normal walking, stopping, reversing, strafing and diagonals counted no pulls;
- a forced sideways drag by the server was caught, with the gap between the phone and the server logged.

### Steps

**You, once:**
1. Grant the permission **`legacy-asset:manage`** in Roblox Studio's Assistant → MCP Permissions. It lets me download old versions of your own place. Tell me when it's on.

**Me:**
2. Download versions 504 and 513 of the place into `captures/b2-test/` (never committed).
   - The files are your own place, read-only from Roblox, each about the size of the game.
   - Then compare 513's scripts with the code on disk: the byte-for-byte check.

**You:**
3. Open a **second** Studio window: File → Open from File → `GrindLine_v504.rbxl`.
   - Your production place stays open and untouched in the first window.

**Me** (in that second window):
4. Add the recorder and check the build's settings.

**You:**
5. **File → Publish to Roblox As… → Create new experience**, named **Grind Line Test**. It's private, only you can join.
   - ⚠️ Never choose The Grind Line in this dialog.
6. Play it on the S21, on Wi-Fi, for about 10 minutes: apartments → tree line (run along it both ways) → Oak Lane → the market, and back.
   - A bar at the top counts pulls.
   - Tap **Pulled!** whenever you feel one, even if the bar didn't count it.
7. Tap **Log**. Tap into the text → Select all → Copy. Paste it to me, with the build letter.
8. Repeat 3–7 for B, C and D. Each time you publish **into Grind Line Test** (Publish As → the existing test experience), replacing the previous build.
   - For **C**, you switch Server Authority off in the Properties panel (Workspace → AuthorityMode). Scripts can't change it.
   - For **D**, I set the streaming minimum to 3000.

You start fresh at level 1 in the test experience. That's fine, because the pull happens on foot.

**What decides it:**
- A pulls → Roblox's side.
- B pulls and D doesn't → the streaming change.
- B pulls and C doesn't → Server Authority's corrections.
- The logs show which: the phone and the server disagreeing about where you are, a finger still on the thumbstick, parts streaming in or out, or a frame-time spike.

**Meanwhile, with no changes:** play the same route on a computer on Wi-Fi. If it pulls there too, touch input is ruled out.

---

## First round (earlier today, before the Wi-Fi evidence)

**Code checked:**
- No script moves or turns players; the speed limit in MovementService is never enforced.
- The camera is untouched while walking or riding.
- Standard Roblox controls.
- The bike weighs nothing and touches nothing.
- The yellow trail only draws.
- Residents, walkers, traffic and dogs can't block players.

**Studio with Roblox's network presets:**

| Test | Snaps | Moved against the controls |
|---|---|---|
| Running, no lag | 1 tiny (0.55 studs) | 0 |
| Running, 4G (2 runs) | 0 | 0 |
| Running, 3G (5 runs) | 0–5 per run, up to 1.6 studs | 0–4 frames per run |
| Bike, 3G (3 runs) | 0–2 per run, up to 0.7 studs | 1–2 frames per run |
| Bike with the camera turning (60°/s): no lag / 4G / 3G | 1 / 2 / 4, all under 1 stud | 0 / 1 / 2 |
| Threads route at 4G: hitting 18 Oak Ln's picket fence at bike speed | 7 snaps up to 5.2 studs in 3 s | 7 frames |
| Running along the north tree line, no lag (misprediction log) | 12 tiny corrections (0.02 studs) | — |

None of these come near a five-second pull.
