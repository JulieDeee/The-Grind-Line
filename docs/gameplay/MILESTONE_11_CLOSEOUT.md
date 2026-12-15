# Milestone 11 closeout: Westbridge readiness (2026-12-13, updated 2026-12-14 for version 509)

- **Your testing guide (one document, two sessions):** [MILESTONE_11_FINAL_TESTING.md](MILESTONE_11_FINAL_TESTING.md)
- **Plan and full results:** [MILESTONE_11_PLAN.md](MILESTONE_11_PLAN.md) (section 8)
- **Performance pass:** [PERFORMANCE_RESULTS_2026-12-14.md](PERFORMANCE_RESULTS_2026-12-14.md)
- **District decision:** [../world/DISTRICT_ARCHITECTURE.md](../world/DISTRICT_ARCHITECTURE.md)
- **Checklist:** Parts O and P of [MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md)

**State: APPROVED 2026-12-15** (the development closeout and the movement pull-back resolution, your approval).
- **Server Authority stays off** (`AuthorityMode Automatic`): smooth, responsive play comes first (your decision). Simpler server-side movement validation is a pre-launch security requirement (SECURITY_REVIEW.md section 4).
- **New stable Maplewood baseline:** the Studio build saved as place version **527** on 2026-12-15 (version 526's content without the B2 recorder): Server Authority off, streaming on (minimum and target 3,000), the corrected gardening call times, 374 scripts, Workspace 18,196 objects. Map, trees, shadows and lighting are unchanged. It becomes the live build when you publish it; a local `.rbxl` backup goes in `backups/`.
- **Milestone 12.1 (Westbridge Master Blueprint) authorized** 2026-12-15: planning only.
- **Still open, not passed:** the phone performance, multiplayer, persistence and shutdown checks in section 5 (B1, B3 and the pre-launch rows). Nothing untested is marked passed.

**Earlier state (2026-12-14): development complete, for your approval.**
- **Baseline:** place version **509**, the stable Maplewood baseline. It is published to the private [TESTING] experience.
- **Restored:** after the Rojo incident (section 3), 509 was restored and saved again as version 512, with the same contents.
- **Published:** you published again as **version 513** (2026-12-14). Claude checked the Studio build it came from: the map, trees, thinning, streaming, Server Authority, lighting and all 171 scripts match version 509 and the committed code. Version 513 is the build to test.
- **Studio testing:** everything Claude can test in Studio has been done and passed, including O16 and P6 for this closeout.
- **What's left:** your phone and two-player sessions. The tests that genuinely block building Westbridge are listed in section 5.

**Commits:** 998bd6f, 1e3926f, 0459ae5 and 8dcdbec (Milestone 11); 0976ac4, ab42076 and 0a4aae4 (performance pass); and this closeout. **Lune tests:** 277 pass.

## 1. What was done

| Phase | Result |
|---|---|
| 11.1 Baseline | Studio figures recorded: triangles, draw calls, memory, network. The tree line and shadows were the biggest cost; scripts, network and NPCs are small. |
| 11.2 Streaming | The game works with streaming on. Trees, rooms, the home, the bike prompt, fence paint and event markers were fixed for parts that arrive late or leave. |
| 11.3–11.4 Movement | **Server Authority chosen** after the Studio trial. It blocks speed and teleport cheats; walking, the bike, jobs, tools, dogs, the phone and NPCs all work. The one fix it needed (NPC and traffic routes) took about an hour. |
| 11.5 Vehicles | Each vehicle has a class (personal or commercial) and seats. A check refuses an incomplete vehicle. Built-in cargo space already works for a future van. |
| 11.6 Stability | Fixed: partial delivery pay lost on every server shutdown; the wrong "save opened on another server" message on shutdown; one error stopping calls or jobs for everyone; a failed job start leaving a player without calls; leftover reservations; a slow memory leak. Save sizes are safe. |
| 11.7 Districts | Westbridge joins Maplewood by road in the same place. Calls only come from districts the player has reached. The 8 steps Westbridge needs first are listed. |
| 11.8 Phone performance | Superseded by the performance pass (next row). |
| Closeout fixes (8dcdbec) | Furniture is there when you arrive (0.2 s, was 26.4 s). The yellow trail no longer leaves attachments on your character. |
| Performance pass (0976ac4, ab42076, 0a4aae4) | Trees on MeshParts with automatic detail; streaming tuned for low-memory phones; the tree line thinned by 15% (your call); small code fixes; the phone-call investigation (nothing changed). |
| 11.9 Verification | Section 5, and the testing guide. |

## 2. Final configuration (version 509)

### Engine settings

| Setting | Value | Read how |
|---|---|---|
| Workspace.AuthorityMode | **Automatic** (Server Authority off, 2026-12-15, your approval, bug B2; was Server from 484 to 523) | script, 2026-12-15 |
| Workspace.StreamingEnabled | true (kept on; Server Authority needed it, and nothing else changed with it off) | script |
| Workspace.StreamingMinRadius | **512** studs (was 3,000 in version 484) | script |
| Workspace.StreamingTargetRadius | **3,000** studs | script |
| Workspace.StreamingIntegrityMode | Default | script |
| Workspace.StreamOutBehavior | Default (a phone that runs short of memory can drop far parts) | script |
| Workspace.NextGenerationReplication | on (required by Server Authority) | Roblox's rules; scripts can't read it |
| Workspace.SignalBehavior | Deferred (required) | Roblox's rules |
| Workspace.UseFixedSimulation | on (required) | Roblox's rules |
| Workspace.PlayerScriptsUseInputActionSystem | on (required) | Roblox's rules |
| Lighting | Future lighting, global shadows on, shadow softness 0.75; the approved shop lighting unchanged | Rojo project and script |
| Graphics quality | Never set by script; each device chooses its own | — |

**What the streaming radii mean:**
- Everything within 512 studs of you is always loaded. That's all of Maplewood around you: the town is about 500 studs across.
- Everything within 3,000 studs loads when the device has memory for it, which covers the whole current world.
- On a phone that runs short of memory, only distant parts beyond 512 studs can be dropped.

**Always kept loaded (Persistent):**
- the starter studio (`Map.Apartment.StudioUnit`);
- the four Main Street counters (Grocery, Clothing, Bike Shop, Hardware);
- the city skyline (`Workspace.Skyline`), so the horizon never disappears.

**Kept whole (Atomic):** all 152 tree models, so a tree never appears half-loaded.

**Room markers:** the 18 rooms carry size markers, which streaming-aware code uses to find them.

### Server Authority configuration

> **Server Authority off (2026-12-15, your approval; published as version 525).** Bug B2's pull-backs were connection slow-downs that Server Authority turned into corrections; with it off in Grind Line Test there were none (runs C1 and C2). Only `AuthorityMode` changed: streaming, NextGenerationReplication, the Input Action System, fixed simulation and deferred signals stay as they are. Speed and teleport cheats between jobs are no longer undone; the server's job, delivery and event checks remain (SECURITY_REVIEW.md section 3). The rest of this section describes the setup from 484 to 523.

- **What the server owns:** the server is in charge of every character's movement. Clients predict their own movement so controls feel immediate, and the server corrects anything impossible.
- **What it blocks:** speed and teleport cheats are undone.
- **What depends on it:** walking speed (including Fitness), the bike, tools, dogs, the phone and NPC routes all run through it.
- **Rollback**, if testing shows a problem:
  1. In Studio, select Workspace and set `AuthorityMode` to Automatic.
  2. Turn off `NextGenerationReplication`, `PlayerScriptsUseInputActionSystem` and `UseFixedSimulation`, and set `SignalBehavior` to Default.
  3. Streaming can then be turned off, or left on at the current radii.
  4. Publish. No code changes are needed.
- **Full trial record:** MILESTONE_11_PLAN.md, "Published Server Authority test build".

### Trees: MeshPart conversion

| Item | Value |
|---|---|
| Trees | 175 in total (155 tree line and 20 town trees). 152 are in the map; 23 are set aside (next section) |
| Parts | 482 MeshParts in the map, made from 13 meshes |
| Settings | RenderFidelity Automatic (the phone draws fewer triangles far away); CollisionFidelity Box; **every part casts shadows** (tree-line shadows on, as you required) |
| Look | Unchanged: outlines within 0.002 studs, same screenshots |
| Gain | Up to 26% fewer visible triangles and up to 48% fewer shadow triangles in the far views (Studio) |

### Trees: 15% thinning (your call)

- **What:** 23 trees from the north tree line's back row (hidden behind the front row) are out of the map. The tree line went from 155 to 132.
- **Kept:** they're in `ServerStorage.TreeLineThinned`, each marked with where it stood, so any of them can be put back exactly.
- **In the town generator:** `tools/build-map.luau` leaves the same 23 spots empty, and a unit test protects the list.
- **Details:** PERFORMANCE_RESULTS_2026-12-14.md.

## 3. Rojo and the Studio build

### What happened (2026-12-14)

- **The setup:** the Rojo project still synced `Workspace.Map` from the `map/` folder, an early setup from before Maplewood was built in Studio. The tree conversion and the thinning were made in Studio only, so the `map/` files still held the old trees from 10 Dec. Rojo can't sync MeshParts anyway.
- **The trigger:** after Studio was reopened, Rojo reconnected, which makes Studio match the files.
- **The damage:** the map's trees were rebuilt from those files. The MeshParts and tree markers were gone and the 23 thinned trees were back. Scripts, lighting, the furniture cache and the stored thinned trees were not affected.
- **Autosaves:** versions 510 and 511 hold that state. Don't use them.

### The fix

- **Restored:** you restored version 509 from the place's version history; it is saved again as version 512.
- **Map out of Rojo:** `Workspace.Map` is no longer in `default.project.json`. Rojo now syncs only the code, lighting, materials and terrain settings, so the map in the saved place is the only copy that counts.
- **Can't come back by accident:** a unit test fails if the map is ever put back in the Rojo project.
- **Docs updated:** the README (section "Map"), the generator's header and the roadmap now explain how to bring a regenerated map section in by hand, and never `TreeLine` or `Trees`.

### Verified after the restore

| Check | Result |
|---|---|
| Trees | 132 in the tree line and 20 in town: 152 models, all Atomic, all with tree markers. 482 MeshParts, 0 old SpecialMesh parts. 23 in `TreeLineThinned` |
| Streaming | Min 512, target 3,000; skyline Persistent; starter studio Persistent; 18 room markers |
| Furniture cache | 104 meshes in `ServerStorage.PropMeshCache` |
| Studio scripts against the committed code | **All 171 scripts in Studio match the files on disk exactly** (content compared). The one file on disk that isn't in Studio is the ProfileStore library's own test script, which that library's project file leaves out on purpose |
| Rojo | Restarted with the new project file (port 34880). Reconnecting is safe: it can't touch the map |

## 4. Tests done without you for this closeout

| # | Test | Result |
|---|---|---|
| O16 | A basket and rack on the (now smaller) bike | ✅ Studio. See below |
| P6 | Cash changes while the phone is lowered | ✅ Studio. See below |

**O16:** the player's bike was fitted with the front basket and the rear rack with panniers, then ridden.
- The bike was at a rider fit of 0.72, its size for a standard avatar.
- The basket sat exactly at its full-size position × 0.72, over the front wheel and in front of the handlebars. The rack did the same, over the back wheel behind the saddle.
- Both are welded to the frame. Over 35 frames of riding and turning, neither moved relative to the bike at all.
- Pictures: `captures/m11_closeout/O16_parked_side.jpg`, `O16_three_quarter.jpg` and `O16_riding_side.jpg` (not committed).
- Not tried: a long-legged avatar (full-size bike, so the basket would sit at its full-size position).

**P6:**
1. With the Bank app open at $1,234, the phone was lowered.
2. Cash was changed to $5,678.
3. When the phone was raised again, the app showed $5,678 and nothing showed the old amount.

**Nothing else open can be tested without you.** Every remaining row needs a real phone, the published game, two devices or a real server shutdown.

## 5. What's left: blockers and what can wait

**Building Westbridge** means 12.2 onward, putting it in the place. **Milestone 12.1, the Master Blueprint**, is planning and pictures only, so it needs none of these tests and can start as soon as you approve this closeout.

A test **blocks Westbridge** only if a failure would change how Westbridge is built, or would mean rolling back a Milestone 11 foundation (Server Authority, or the performance baseline Westbridge's budget is set from).

### Genuine blockers (do before building Westbridge)

| # | What | Why it blocks | Guide | Rows |
|---|---|---|---|---|
| B1 | **Phone baseline on version 509**: loading time, FPS and memory along the route | Westbridge's budget (how much a second district can hold) is set from these numbers | Session 1, steps 1–2 | O2, P2 (also P3, P8) |
| B2 | ✅ **Resolved and approved 2026-12-15.** Fixed in version 525 by turning Server Authority off; live run 8: 0 pull-backs in 12 minutes on mobile data. The recorder was removed afterwards. Earlier: ❌ **Blocker until the live retest passes.** You were pulled the opposite way on a Threads route and on foot. **Cause (corrected 2026-12-15):** connection slow-downs that Server Authority turned into corrections. Not the streaming minimum: the freezes happened at 3,000 too. With Server Authority off in Grind Line Test: 0 corrections in two mobile-data runs. **Server Authority off in the live game** (your approval, 2026-12-15), published as **version 525**. Live run 8: 12 minutes, 0 pull-backs, 0 taps. Passes once ordinary play stays clean. See [BUG_2026-12-14_MOVEMENT_PULLBACK.md](BUG_2026-12-14_MOVEMENT_PULLBACK.md). |
| B3 | **Two players** see each other walking, riding and working smoothly | Same reason, for multiplayer | Session 2, steps 1–3 | O6, O15 |

### Required before the public launch (don't block Westbridge)

These are scheduled into the same two sessions where they cost little, so nothing extra is needed.

| What | Rows | When |
|---|---|---|
| Server shutdown during a delivery route: paid once, no "save opened on another server" message | O8 | Session 1, step 7 (10 minutes) |
| Progress kept after rejoining, including Preferred Work | O9, 4.1 | Session 1, step 8 (rejoining after the shutdown) |
| Phone checks of fixes already passed in Studio | O10–O14, O16–O18, O20, P1, P4, P6 | Session 1, step 6 |
| Furniture when joining a server already running; another player's dog from far away; one job per house with two players | O19, P5, rows 3.3 and 4.7 | Session 2, steps 4–6 |
| Memory over a long session on a low-memory phone | P7 | Only if you have an older phone; otherwise before launch |
| All the earlier launch checks (phone usability, two-player details, published persistence details, real-world timing, real pacing, leaderboards) | 2.1–2.5, 3.1–3.4, 4.2–4.6, 5.x, F–N rows, L-C5 | Before launch, as listed in the checklist |

### Deferred on purpose

**Streaming comparison (O7).**
- Today almost everything is within about 1,100 studs of the town centre, so a smaller streaming radius would load nearly the same things, and the two builds would measure about the same.
- The comparison becomes useful once Westbridge's first greybox is in the place, so it's scheduled then.
- The radius is one setting that can be tuned at any time without code changes.
- The guide has the exact steps (section C) if you want to run it now anyway.

**Other deferred items:** Welcome Back (until after Westbridge); indoor shadows (on hold, your call).

## 6. Your requirements, checked

| Requirement | |
|---|---|
| Streaming and Server Authority tested privately only | Yes: in Studio and the private [TESTING] experience |
| Fallback if Server Authority needs more than about 16 hours or hurts responsiveness | **Used (2026-12-15):** on phones it turned connection slow-downs into pull-backs, so it's off. The simpler server-side movement checks are a pre-launch requirement |
| No visual or quality reductions without approval | Only the 15% tree-line thinning, which was your call. Tree-line shadows, landscaping, furniture, shop lighting and the phone's ring effects are unchanged |
| No Maplewood content, economy or progression changes | None: pay, XP, prices and unlocks are untouched |
| No new features, optimizations or architecture in this closeout | None, apart from the fix for a genuine problem testing found: Rojo overwriting the map (section 3) |
| Testing experience isolated from player data | Yes: a private experience with its own data stores |
| Settings documented, rollback kept | Section 2 |

## 7. Known limitations

- The shutdown fix has been checked against the save library's code, but not yet in a real shutdown (Session 1, step 7).
- A player who accepts a job and goes idle holds that house until Roblox's 20-minute idle kick.
- Under Server Authority, Studio's scripted movement can't move a character; real input works (O16 was ridden with Studio's keyboard input). This affects testing only.
- The Server Authority settings scripts can't read are documented from Roblox's rules.
- The town generator still builds the old part-and-SpecialMesh trees. The saved place is the source of truth for trees (section 3).

## 8. Next

1. ✅ You approved this closeout (2026-12-15). Milestone **12.1, the Westbridge Master Blueprint**, can start right away (planning and pictures; no code or map changes).
2. You run Sessions 1 and 2 of the testing guide; they can run in parallel with 12.1. Claude marks the checklist from your notes and numbers.
3. If B1–B3 pass, Westbridge's building milestones can begin (Server Authority is now off: see bug B2). If something fails, Claude reports the cause and the options before changing anything.
