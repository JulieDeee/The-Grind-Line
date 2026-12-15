# Bug: being pulled the opposite way while moving (2026-12-14) — B2, RESOLVED

**Resolution approved 2026-12-15.** Server Authority stays off. The temporary recorder (the B2v9 bar, its client and server scripts and their logging) was removed from both The Grind Line and Grind Line Test on 2026-12-15. Its source stays in `tools/b2-diagnostic/` for reference, not installed anywhere. The logs already written stay in each experience's `B2Diag` data store; nothing writes to it now. This document is kept for future reference.

**Status (2026-12-15): fixed in the live game. Server Authority off (your approval), published as version 525; live run 8: 0 pull-backs, 0 taps, 1 correction of 0.65 studs in 12 minutes.** Cause: connection slow-downs that Server Authority turned into corrections (see "The pair" and runs C1–C2). The text below is the history.

**Earlier status: NOT fixed (2026-12-14, 23:20 UTC).** Two triggers, both turned into pull-backs by Server Authority: (1) a **3.6 s phone freeze about 20–35 s after joining**, which also happens with the streaming minimum at 3000, so 508's streaming cut was NOT its cause (correction); (2) **short slow-downs in the connection** (200 ms to 2.6 s), on Wi-Fi and on mobile data. See "Live run 3".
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

### Confirmed from the actual place files (504 against 513, downloaded from Roblox)

Both versions were downloaded with your permission and compared property by property:
- **Workspace settings:** identical except **StreamingMinRadius 3000 → 512**. These include:
  - Server Authority and its five prerequisites;
  - the other streaming settings, physics stepping, gravity and collision groups;
  - character deletion, avatar unification and animation throttling.
- **StarterPlayer settings:** identical (speed, slope, auto-jump, touch movement mode, camera, character controller, joint upgrade).
- **Scripts:** 374 in each, none added or removed. Exactly six changed, all from 508's code fixes and reviewed above: PropService, DogController, NavigationController, PhoneController, ToolMotionController and Trees.
  - 513's 170 code scripts are identical to the code in git, byte for byte.
  - The other 203 scripts are vehicle drafts in ServerStorage, where scripts never run; they're the same in both.
- **Instances:**
  - Workspace.Map has 670 fewer, from the tree conversion and thinning.
  - ServerStorage has 223 more, from the thinned trees and the furniture cache.
  - Every other part of the world is the same size in both.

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

**Done (2026-12-14):**
- Permission granted. Versions 504 and 513 downloaded.
- The four test files are ready in `captures/b2-test/` (never committed). Each has the recorder added and its own setting applied:

| File | Build |
|---|---|
| `A_v504.rbxl` | 504, Server Authority on, streaming minimum 3000 |
| `B_v513.rbxl` | 513, Server Authority on, streaming minimum 512 |
| `C_v513_ServerAuthorityOff.rbxl` | 513, Server Authority off (AuthorityMode Automatic) |
| `D_v513_Streaming3000.rbxl` | 513, streaming minimum 3000 |

- Checked: each file reads back complete, with every instance kept, plus the two recorder scripts.
- Checked: all 195,659 Workspace property values compared with Roblox's original. The only differences are rotations tidied by 0.0000001 when the file is saved, the same in all four.

**For each build, A first:**
1. **You:** open a **second** Studio window: File → Open from File → the build's file. Your production place stays open and untouched in the first window.
2. **Me:** check the copy in that window before you publish: settings, trees and the recorder.
3. **You:** **File → Publish to Roblox As…**
   - For A: **Create new experience**, named **Grind Line Test**. It's private: only you can join.
   - For B, C and D: choose **Grind Line Test**, replacing the previous build.
   - ⚠️ Never choose The Grind Line in this dialog.
4. **Once, after creating Grind Line Test:** match its **Game Settings → Avatar** to The Grind Line's. A new experience starts with Roblox's default avatar settings, and those affect how characters move.
5. **You:** play it on the S21, on Wi-Fi, for about 10 minutes: apartments → tree line (run along it both ways) → Oak Lane → the market, and back.
   - A bar at the top counts pulls.
   - Tap **Pulled!** whenever you feel one, even if the bar didn't count it.
6. **You:** tap **Log**, tap into the text → Select all → Copy, and paste it to me with the build letter.

You start fresh at level 1 in the test experience. That's fine, because the pull happens on foot.

**What decides it:**
- A pulls → Roblox's side.
- B pulls and D doesn't → the streaming change.
- B pulls and C doesn't → Server Authority's corrections.
- The logs show which: the phone and the server disagreeing about where you are, a finger still on the thumbstick, parts streaming in or out, or a frame-time spike.

**Meanwhile, with no changes:** play the same route on a computer on Wi-Fi. If it pulls there too, touch input is ruled out.

## 7. Test results

All runs in **Grind Line Test**: a private experience (universe 10787583601), separate from The Grind Line. On the S21, on Wi-Fi, on foot, the same route.

| Run | Build | Time | Recorder | Pulls detected | You marked | Snaps (corrections) | Notes |
|---|---|---|---|---|---|---|---|
| 1 | **A** (504) | 534 s | v1 | 0 | **0** | 5 (0.6 a minute) | Felt normal |
| 2 | **B** (513) | 481 s | v1 | 0 | **1**, at 9.7 s | 9 (1.1 a minute) | Ping 42 ms, frame 17–19 ms, server 60 FPS, gap 0.0 in the visible samples. The mark came **as you were leaving the apartment**, about 10 s after joining: "it may have been nothing but it felt different". |
| 3 | **B** (513) | 398 s | **v2** | 1 (a 15-stud correction) | **1**, at 34.0 s | 14 | **A 3.6-second phone freeze at 20.8 s**, then pulled back three times at 12 Oak Lane's fence (below) |
| 4 | **A** (504) | 852 s | **v2** | 0 | **0** | 6 (all under 3 studs) | No freeze over 285 ms. Different route: Oak Lane only from 524 s |
| 5 | **D** (513, minimum 3000) | 607 s | **v2** | 0 | **0** | 2 (both under 3 studs) | **B's route** (Oak Lane at 34 s, past number 12 at 35 s): no freeze, phone and server never more than 1.8 studs apart |
| 6 | **B** (513) | 173 s | **v2** | 0 | **0** | 1 (small) | B's route again: **no freeze**, gap at most 2.6 studs |
| 7 | **B** (513), **your real save** | 363 s | **v3** | 1 | **5** (7, 46, 48, 49, 49 s) | **105** (102 in the first minute) | **3.6 s freeze at 31.7 s**, then the server ran 3.6 s behind: a 74-stud yank and ~100 corrections. **Reproduces this morning** |
| 8 | **B** (513), your real save | 243 s | v3 | 1 (brief) | 0 | 4 (all small) | Meant to be D, but the server started 4 s before D's publish finished, so it ran B. **No freeze**. Phone memory 1,201–1,483 MB |
| 9 | **D** (513, minimum 3000), **your real save** | 875 s | v3 | 1 | 1 (39 s) | 45 (mostly small) | **No freeze** (worst frame 464 ms). Small correction burst at 39 s; an unexplained 35-stud jump at 117 s |

**What the two runs say so far:**
- B has twice the corrections of A, plus one pull you felt where A had none. That's consistent with a regression in 508, but one run each is too little to be sure.
- The mark's timing matters. About 10 s after joining is when, at a 512 minimum, the outdoor town is still streaming in. At 504's 3000 minimum, all of it loads before you spawn.

**Recorder v1's blind spots, found from these runs (fixed in v2):**
1. **Snaps were counted but never logged,** so run 2's nine snaps left no detail.
2. **A pull made of corrections couldn't trigger the pull detector.** A correction moves you in one frame (about 17 ms), but the detector needed a quarter of a second of continuous wrong-way movement. A rubber-band pull built from a few quick backward snaps never adds up to that. That's very likely why it counted 0 while you felt one.
3. **Slow-downs, freezes and Roblox's streaming pause weren't recorded.**
4. **The log only covered pulls,** and had to be copied off the phone by hand.

**Recorder v2** ([tools/b2-diagnostic](../../tools/b2-diagnostic/), test copies only):
- It records continuously, 10 times a second, and **every snap the moment it happens**: its size, and its direction against your steering (BACK, SIDE or FWD).
- It records Roblox's **streaming pause**, parts streaming in and out (everywhere, and solid ones near you), and **stalls**.
- It records the **true phone-against-server gap**: the server's position compared with where your phone had you at that same moment.
- It saves everything to the test experience's own data store every minute, so nothing needs copying.

Tried in a Studio playtest (added to that session only):
- normal movement gave no false pulls, backs or stalls;
- a backward yank by the server while running was logged as **BACK 2.76 studs**, with the gap and the state around it;
- the server half received every line.

**Reading the saved logs:** it needs two read-only Open Cloud permissions, granted in Assistant → MCP Permissions: `universe-datastores.objects:list` and `universe-datastores.objects:read`. I only read the `B2Diag` store in Grind Line Test.

### Run 3: build B with recorder v2 (the first full trace)

Log `20261214-184941-B` (398 s, 3,575 samples, from Grind Line Test's B2Diag store; the first 306 s were read for this section): 1 mark (34.0 s), 12 snaps, 1 detected pull, 1 stall. Ping 29–32 ms throughout, server 60 FPS.

**What happened, second by second:**

| Time | Phone | Server | What it means |
|---|---|---|---|
| 20.8 s | Walking south onto 12 Oak Lane's lawn, thumb on the stick | Following you, 0.4 studs behind | Normal |
| 20.8–24.4 s | **Frozen: one frame lasted 3,598 ms** (no samples). Thumb still on the stick. | Keeps walking you south with the held stick, 24 studs, into **12 Oak Lane's picket fence**, and starts climbing it | The phone stopped, the server didn't |
| 24.4–29.5 s | Still where it froze; you steer around | Stuck at the fence, 25 studs away | The phone and the server disagree by up to 26 studs |
| 29.6 s | **Snapped 15 studs** to the server's spot (detected as PULL #1) | | Server Authority's correction |
| 25–34 s | | Applies your steering about **1 s late** (normally 0.1 s) | A backlog of input from the freeze |
| 32.2–33.6 s | You jump the fence and run east | Still behind the fence (late input) | |
| 32.9, 33.5 s | **Snapped back 5.6 and 5.3 studs** to the same spot behind the fence, twice | | The pull you felt: you marked it at 34.0 s |
| after 34 s | Normal for the rest of the run: gap under 1 stud, input lag 0.1 s | | |

The tiny snap at 10.4 s (1 stud, the apartment's front door step, "Climbing" for a moment) is unrelated and harmless.

**The mechanism:**
1. **The phone freezes for a few seconds.** This is the only long freeze in the run: 2,716 of 2,735 samples were under 50 ms, and the next worst was 147 ms.
2. **The server keeps moving you with the stick you're still holding.** Under Server Authority the server owns your character and carries on with your last input.
3. **When the phone wakes, Server Authority pulls you to where the server put you.** Then a backlog of input keeps the server about a second behind, so you're pulled back again and again for several seconds.

This matches your reports: "pulled along the tree line for about five seconds", and pulled the opposite way to where you were steering. It isn't the connection (ping 30 ms), and it isn't invisible collision (the fence the server hit is a real, visible fence).

**What's still open: why the phone froze for 3.6 s.**
- At the freeze, no parts were streaming in or out (the recorder saw none).
- The freeze came about 20 s after joining, the first time you walked out among the houses on Oak Lane.
- 508 is the build that cut the streaming minimum to 512 and turned the tree line into MeshParts. Either could load work into the first minute of play that 504 did behind the loading screen. Neither is confirmed.
- The phone-side code 508 changed (dogs, trees, the phone, tool motion) has no loop that could block for seconds.
- 504 may have frozen too without you noticing. If its freeze happened behind the loading screen, there was nothing to pull.

### Runs 4 and 5: build A (504) and build D (513, streaming minimum 3000), recorder v2

All three v2 runs, read in full from the data store. My first read of A and B was taken while saves were still arriving, so it missed parts of both; these are the complete logs.

| | A (504) | B (513) | D (513, minimum 3000) |
|---|---|---|---|
| Recorded | 852 s | 398 s | 364 s |
| Phone freezes over 1 s | **0** (worst frame 285 ms, at the very end) | **1: 3.6 s, 21 s after joining** | **0** (worst frame under 250 ms) |
| Corrections (snaps) | 6, all under 3 studs | 14, including 15, 5.6 and 5.3 studs | 2, both under 3 studs |
| Phone and server furthest apart (after spawning) | 2.7 studs | 26 studs | 1.8 studs |
| Pulls you felt | 0 | 1 | 0 |
| Parts streamed in the first minute | +1,745 / −1,022 | +629 / −707 | +1,279 / −822 |
| On Oak Lane | from 524 s | from 15 s | from 34 s; past 12 Oak Lane at 35 s |

**What this says:**
- **D, which is 513 with only the streaming minimum put back to 3000, behaved like 504.** It ran on B's route: out of the apartment and down Oak Lane past number 12 within the first minute. It had no freeze and nothing to pull.
- **Streaming as such isn't the difference.** All three builds stream plenty of parts in their first minute (people, cars and props coming and going). Correction: I said earlier that A streamed nothing in its first minute. That came from the incomplete read, and it was wrong.
- **So far the freeze happened only with the 512 minimum,** and only once, in B. That fits the streaming cut, but one freeze isn't proof. A second B run that freezes again, against A and D staying clean, would make the case.

### Run 6: build B again, B's route

Log `20261214-195520-B` (173 s): **clean.** No freeze (worst frame under 250 ms), 1 small snap, phone and server never more than 2.6 studs apart, nothing marked. On Oak Lane from 13 s, though not within 20 studs of number 12.

**The freeze didn't come back.** Tally across the four v2 runs:

| Build | Time recorded | Freezes over 1 s | Pulls |
|---|---|---|---|
| B (513, minimum 512) | 571 s over 2 runs | 1 | 1 |
| D (513, minimum 3000) | 607 s | 0 | 0 |
| A (504) | 852 s | 0 | 0 |

(D's complete log is 607 s; run 5 was read before it finished saving.)

**Where this leaves the cause:**
- **The pull itself is explained:** a multi-second phone freeze while you hold the stick, then Server Authority's correction, and repeated corrections while the server catches up. Any freeze long enough would do this, on any build.
- **What's not settled is why the phone froze, and whether 513 freezes more often.** One freeze in about 9½ minutes of B against none in about 24 minutes of A and D leans towards 513 with the 512 minimum, but it's well within chance.
- **The freeze hit in the first minute after joining.** Short runs (join, walk out, down Oak Lane, leave after about 2 minutes) test that window several times for the same playing time.

### This morning was different: constant pulls, not one

Your description of this morning on the live game: pulled **every other second, about 50 times a minute**, on the bike and on foot. That's a constant disagreement between the phone and the server, not one freeze. None of the test runs came close. Two conditions this morning that the tests didn't have:

1. **A server well into a session.** ~~Other players~~: the game is invite-only (3 people) and you were alone on the server, so there were none. An empty server shuts down, so this morning's server had been running only as long as your session. A server that falls behind as a session goes on (a leak, or work piling up) would still correct you constantly. That only applies if you'd been playing a while when it started.
2. **A phone at about 1 GB of memory** (your live stats). A phone short of memory streams parts out and back in over and over. The 512 minimum (508) lets it drop far more than 3000 did, and under Server Authority every hitch is a pull.

**Your sequence this morning:** about 30 minutes with no problems. Then you logged off, 509 (the tree thinning) was published, and you rejoined. The pulling started then, on the bike and on foot. So it began on the first join of 509, not after a long session, and it came with your real progress.

**What the test runs have never had: your save.** Grind Line Test has its own data stores, so in every test run you were a fresh player:
- no bike;
- no deliveries, and no packages or bags in hand;
- no progress or skills (speed).

The same build with your real save is untested. Nothing 508 changed in the scripts can explain constant pulls on its own: the dog, phone and held-item changes only reuse objects or skip work. That leaves the build combined with what your character carries and does.

**Proposed next step:** copy your live save, read-only, into Grind Line Test's data store. Then repeat this morning on B: the bike, the Threads three-stop route, packages in hand. Reading the live save changes nothing in the live game, but it does touch the live game's data, so it waits for your approval.

**Recorder v3** (test copies only) adds what's needed to tell these apart, on every sample:
- the phone's memory;
- the server's memory, its worst frame, how many players are in it and how long it has been running.

The four test files are rebuilt with it.

**Proposed run:** a **long session on B** (30 minutes or more, walking and riding) to reach this morning's conditions. Tap **Pulled!** as soon as the constant pulling starts. If it starts, the log will show whether the phone's memory, the server's health or neither changed when it began.

### Run 7: build B with your real save (bike, deliveries): reproduced

Your live save, from the account your phone uses, was copied into Grind Line Test: read-only on the live side, and the real game's Studio API setting was turned off again straight after. The test save that account had there is backed up in the B2Diag store. Log `20261214-203429-B` (363 s, recorder v3):

| Time | Phone | Server |
|---|---|---|
| to 31.7 s | Walking south, thumb on the stick | Following, about 1 stud behind |
| 31.7–35.3 s | **Frozen: one frame lasted 3,606 ms** | Keeps walking you with the held stick |
| 35.3–38.9 s | Recovered. **You've let go; you're standing still** | **Still walking you, another 3.6 s** (the input that piled up during the freeze), 72 studs away by the end |
| 40.5 s | **Yanked 74 studs** to the server's spot | |
| 40–44 s | **About 100 corrections in 4 seconds** while the server catches up | |
| 46–49 s | You marked 4 pulls | |
| rest of the run | Clean | Healthy throughout: worst frame 24 ms, 58+ FPS, 745 MB, you alone |

102 corrections in the first minute and 3 in the remaining five: that matches "about 50 times a minute", followed by normal play.

**Mechanism, now confirmed twice:**
1. **The phone freezes for about 3.6 s.** Both freezes lasted almost exactly that long (3,598 and 3,606 ms), 21 and 35 s after joining.
2. **Server Authority keeps simulating your held input through the freeze, and then replays the backlog**, so the server ends up about a freeze-length behind.
3. **The corrections that follow drag you back.** A big one comes first, then a burst of small ones until the server has caught up.

**Not the cause:**
- the server (healthy throughout);
- the connection (ping about 30 ms);
- phone memory: steady at 1,376–1,378 MB through the freeze. It was 1,328–1,459 MB with your real save, against no memory reading in earlier runs.

**Tally of phone freezes over 1 s:**

| Build | Runs | Freezes |
|---|---|---|
| B (513, minimum 512) | 4 (2 with your real save) | 2 |
| A (504) | 1 (14 min) | 0 |
| D (513, minimum 3000) | 1 (10 min) | 0 |

**Next:** D with your real save, on the same route. If D stays clean with your save too, the streaming cut (3000 → 512) is the cause, and putting it back is the fix to bring you. Recorder v3 also gives D's phone memory, the cost of that fix.

### Run 9: build D (513, streaming minimum 3000) with your real save

Log `20261214-205141-D` (875 s, about 2½ minutes on the bike, recorder v3): **no freeze.** The worst frame was 464 ms; nothing came near B's 3.6 s. 45 snaps, mostly small. Phone memory 991–1,475 MB (average 1,252 MB). The server was healthy (worst frame 31 ms).

What the remaining corrections were:

| Time | What | Verdict |
|---|---|---|
| 38.2–39.4 s | **11 small backward corrections (about 1 stud each) in 1.2 s** while you walked north from the apartment. Your phone had you moving faster than the server (16.5 studs/s). **You marked it at 39.3 s.** | A milder, separate effect: no freeze involved. Open |
| 117 s | Your phone moved you 35 studs in one frame, standing still with no thumb on the stick; the server didn't, and pulled you back | Unexplained. Not traffic: the cars are drawn on your phone but aren't solid. Open |
| 384 s | A 100-stud jump that the **server** made first (a game move), with your phone following | Normal |
| 788–792 s | A 0.46 s hitch, then a few small corrections while jumping on wooden floors | Minor |

### Where the cause stands

| Build | Runs | Time | Freezes over 1 s | Big pull-backs (tens of studs) |
|---|---|---|---|---|
| **B** (513, minimum 512) | 4 (2 with your real save) | 24 min | **2** (3.6 s each) | **2** (15 and 74 studs) |
| **D** (513, minimum 3000) | 2 (1 with your real save) | 25 min | **0** | **0** (apart from the unexplained 35-stud jump) |
| **A** (504) | 1 | 14 min | 0 | 0 |

- **The big pull-back is explained:** a 3.6 s phone freeze, then Server Authority's backlog.
- **It has only happened with the streaming minimum at 512.** B and D differ in nothing else. On the S21, D used no more memory than B (average 1,252 MB against 1,387 MB).
- **Caveat:** 2 freezes against 0 over about 25 minutes each is strong but not certain. If both builds froze equally often, D would still go 25 minutes clean about 1 time in 8.

**The fix to propose:** put the live game's streaming minimum back from 512 to **3000**, as in 504 and build D. Server Authority stays on, and nothing else changes. That reverses one part of 508's performance pass, the part meant for low-memory phones. Waiting for your approval.

**Separate and smaller, for later:** the short bursts of small corrections (D at 39 s) and the 35-stud jump. These happened without any freeze, so they need their own investigation.

### Fix applied (your approval, 2026-12-14)

- In the live game's Studio session ([TESTING] The Grind Line), `Workspace.StreamingMinRadius` was changed from **512 to 3000**, as in 504 and build D. Nothing else changed: target radius 3000, Server Authority (AuthorityMode Server), integrity mode and stream-out behaviour Default.
- Rojo doesn't manage streaming settings (they aren't in `default.project.json`), so a reconnect won't undo it.
- **It goes live when you publish.** Then play the live game on the S21 as this morning: bike, a Threads route, some walking, the first minutes after joining included.
- This reverses the streaming part of 508's performance pass ([PERFORMANCE_RESULTS_2026-12-14.md](PERFORMANCE_RESULTS_2026-12-14.md)). The trees on MeshParts and the other 508 changes stay.

### Live retest after 515: still bad

- You published 515 (the streaming minimum at 3000) and played the live game straight away: "oh man it is so bad".
- **The live game is identical to build D**, which ran 15 minutes clean in Grind Line Test with your real save:
  - every one of its 374 scripts matches D by checksum, group by group;
  - the same streaming settings (3000/3000), Server Authority, gravity, walk speed and jump power;
  - the same Workspace (18,196 instances).
- **No code behaves differently in the live game.** The only checks are `RunService:IsStudio()`, which is false in both experiences.
- **The two experiences' settings match too:** private, the same devices, voice chat on, 13+.
- **What's left that differs:**
  - **The experience itself:** its servers, and its data, such as leaderboards and other players' saves.
  - **The recorder:** D had it, the live game doesn't.
  - **The conditions you played in:** network, place and time.

So the 3.6 s freezes with the minimum at 512 were real, but they weren't the whole story, or not the main part of it.

### Back to back, about 20 minutes later: both clean

- You played Grind Line Test (build D with the recorder) and then the live game (515), on the same Wi-Fi as the bad live play: **"they both seemed clean"**.
- So **the same live build was bad and then fine**, about 20 minutes apart, on the same Wi-Fi. That rules out the build, the network and the recorder as the whole cause.
- **The two bad live sessions have one thing in common: both were the first play straight after a publish.**
  - This morning: 30 minutes fine on 504, then you published 509, rejoined, and it was bad.
  - This afternoon: you published 515, joined straight away, and it was bad.
- A fresh server, or the phone loading a new version, may be what goes wrong in those first minutes. **This is a lead to test, not a finding yet.**

### Runs 10 and 11: Grind Line Test (D) on Wi-Fi, on a brand-new server

| Run | Log | Length | Freezes | Snaps | Your taps | What you felt |
|---|---|---|---|---|---|---|
| 10 | `20261214-212410-D` | 159 s | 0 | 4 | 0 | Clean |
| 11 | `20261214-212926-D` | 303 s | 0 | 16 (13 in the first 6 s) | 0 | "Only right after joining" |

- **Both started on a server only 2 s old** (you were its first player).
- **Run 11:** between 2.3 and 3.0 s you were pulled back about 1 stud, 9 times. Your phone was already walking you, but the server hadn't started simulating your input yet. You felt it as "the same thing once I joined".
- **After that, the remaining 5 minutes were clean.**
- **This start-up burst is separate from the 3.6 s freezes.** It's small (about 1 stud) and lasts under a second. The clean D run (run 9) had a similar burst at 38 s.
- **Every publish forces a brand-new server**, and so does rejoining an empty game. So this burst may be part of what made the first play after each publish feel bad. It doesn't yet explain how bad the live game was after 515: there's no recording from that session.

### The recorder goes into the live game (your approval, 2026-12-14)

- **Recorder v4** (`tools/b2-diagnostic`) was added to the live game's Studio session, beside Rojo's folders (Rojo leaves it alone):
  - `ServerScriptService.B2DiagServer`;
  - `StarterPlayerScripts.B2DiagClient`.
  The copies in Studio match the files byte for byte. It goes live when you publish.
- **Changes from v3:**
  - **Separate logs per player.** Keys are `<UTC time>-v<place version>-p<n>-<part>`.
  - **At most one upload per player every half second.** Each upload is still capped at 400 lines of up to 800 characters.
  - **The bar says "B2v4".**
  - **The header no longer breaks.** Game scripts may not read `StreamingMinRadius` and similar settings. In v3 that error silently dropped the header and the first 2 s of every log, in all the test runs above.
- **What it changes for players:** nothing in play. Every player sees a small bar with "Pulled!" and "Log" buttons, the other two testers included.
- **Where the logs go:** the live experience's `B2Diag` data store. Player saves aren't touched.
- **Reading the logs needs "Enable Studio Access to API Services" turned on in the live game for a moment**, then off again, as for the save copy.
- **Checked in a Studio playtest:** the bar runs and there are no recorder errors. Server Authority, the streaming minimum of 3000 and everything else are unchanged.
- **To remove it:** delete both scripts and publish.

### Live run 1 (version 517, recorder v4): caught

Log `20261214-220020-v517-p1`: 213 s, alone on a brand-new server.

- **Totals:** 100 corrections (12, 25, 23 and 40 per minute), 14 taps.
- **The phone was smooth throughout.** No frame over 250 ms; most were 20–50 ms.
- **The server was healthy throughout.** 59–60 FPS, worst frame 30 ms.

| Time | Round trip (ping) | What happened |
|---|---|---|
| 0–100 s | **30–40 ms** | Clean apart from the start-up burst at 3–4 s (ping briefly 600 ms) |
| 105–150 s | **180–600 ms**, with gaps | The server lagged 5–40 studs behind; corrections; your taps at 133, 136, 145, 146, 148–150 s |
| 151–165 s | not recorded | Lost to the v4 upload-limit bug (see below) |
| 166–174 s | **2,652 ms** | Your phone walked you about 90 studs; **the server still had you standing still**: your input wasn't reaching it |
| 179 s | 200 ms | **A 65-stud pull-back** once it arrived; the gap was 92 studs |
| 184–213 s | 100–540 ms | More corrections; your taps at 192, 196–198, 205–208, 212 s |

**What this shows:** this time the pull-backs weren't caused by the phone freezing (no frame over 250 ms) or by the server (healthy).

- **Your moves took up to 2.6 s to reach the server.** Server Authority then corrected you to where the server had you.
- **Not yet known:** whether the connection itself slowed down (mobile network, signal), or the game sent and received so much that it clogged the connection.
- **You were on Wi-Fi**, the same Wi-Fi on which Grind Line Test held a steady 30 ms in every run. So far the slow-downs only show up in the live game. That points more towards something the live game sends, and the live experience has data the test copy doesn't (the community board, leaderboards, the other players). **Not proven:** Wi-Fi can slow down too. Recorder v5's traffic figures will tell.

**A bug in recorder v4:** to protect the live game, the server ignored uploads that arrived less than 0.5 s apart. On a slow connection, the phone's 2-second batches arrive bunched together, so exactly the worst stretches were thrown away.

**Recorder v5** (in the live game's Studio session, not yet published):
- replaces that limit with a bucket: up to 30 uploads at once, refilling one per second;
- adds the game's own network traffic to every sample (`net in … out …`, KB/s), which answers the question above;
- shows "B2v5" on the bar.

### Live run 2 (version 518, recorder v5, mobile data): short, sharp slow-downs

Log `20261214-221433-v518-p1`: 333 s, alone on the server.

- **Totals:** 81 corrections, 11 taps.
- **Between spikes, ping was a steady 45–55 ms.**
- **The phone was smooth and the server was healthy.**

| Time | Ping | Corrections | Taps | Where |
|---|---|---|---|---|
| 6 s | 55 ms | 8 | 1 | Start-up burst, outside the apartment |
| 148–152 s | up to **687 ms** | 30 | 0 | Beside the Apartment, on the bike |
| 268–282 s | up to **996 ms** | 37 | 8 | **The Park**, around (-142, -78) |
| 300–312 s | 204 ms | 4 | 3 | The Park |

- **What the phone sent was steady** at 10–17 KB/s, with no surge before the spikes.
- **Roblox's received-data reading is 0 on phones**, so v5 couldn't show what arrived.
- **The Park keeps coming up:**
  - run 7's 3.6 s freeze was at (-142, -88);
  - live run 1's slow stretch was at (-150, -100);
  - this run's worst spike was at (-142, -78).
- **Hypothesis, not yet verified:** something at those moments downloads a lot onto the phone over the same connection (images, meshes, sounds), and game traffic queues behind it.

**Recorder v6** (in the live game's Studio session, not yet published):
- logs `assets N`, the number of downloads waiting on the phone (ContentProvider.RequestQueueSize);
- keeps `net out` (what the phone sends, KB/s) and drops the receive figure;
- shows "B2v6" on the bar.

Both readings work on a client (checked in a Grind Line Test playtest).

### Live run 3 (version 519, recorder v6, mobile data): the 3.6 s freeze, with the minimum at 3000

Log `20261214-231148-v519-p1`: 362 s, 58 corrections, 5 taps.

- **30.7–34.4 s: the phone froze for 3,600 ms** on the road near the Apartment, at (54, -22). It was the same length as run 3 (3,598 ms, at 20.8 s) and run 7 (3,606 ms, at 31.7 s).
  - Memory was steady at 1,440 MB.
  - No downloads were waiting (`assets 0`).
  - Nothing unusual was streaming.
  - Ping was 44–48 ms.
- **The live game has had the streaming minimum at 3000 since version 515.** So the freeze is NOT caused by 508's streaming cut. **Correction:** in our earlier tests, D's 25 clean minutes against B's 2 freezes in 24 minutes were chance (the about 1-in-8 caveat). The minimum stays at 3000, as 504 had it; it does no harm.
- **After the freeze, the server ignored your input for 2.4 s** (36.7–39.1 s) although ping was 44 ms. Your phone walked you 14 studs while the server kept you still. Then the server replayed those moves late, and you were snapped 14 studs (your tap at 39.8 s). This is how Server Authority catches up after a client stall; it isn't our code.
- **Short ping spikes again:** 327 ms at 150 s and 220 ms at 270 s, each followed by a few corrections.
- **Downloads are ruled out:** at most 5 were waiting at any bad moment (23 once, at a good moment).

**When the freezes happen:** always about 20–35 s after joining. The first call rings 10 s after you spawn (`Calls.FIRST_CALL_SECONDS`) and is missed 12 s later (`RING_SECONDS`), so the moments around the first call fall in that window. **Unproven lead:** something the phone does once, around the first call, such as building a screen for the first time.

### Recorder v7: what a long frame was busy with (your choice: find the freeze first)

- **On any frame over 0.5 s, it writes a `LONG` line:**
  - the frame's length;
  - what was created during that frame and during the frame before, grouped by where it went (`gui:<screen>` in PlayerGui, or `ws:<top-level part of Workspace>`), top six by count;
  - the script memory (`LuaHeap`).
- **Every sample also gets** `gui +N/-M` (screen elements added and removed) and `heap` (script memory, MB).
- **Checked in a Studio playtest of the live game**, with Studio API access confirmed off first. A forced 0.8 s freeze, 3,000 labels built on one screen, was logged as `LONG 776ms | … frame before: gui:FreezeTest 3001`.
- **In the live game's Studio session; not published yet.** Server Authority and everything else are unchanged.

### Live run 4 (version 519, recorder v6; v7 wasn't published yet): the slow-downs again

Log `20261214-232538-v519-p1`: 483 s, 81 corrections, 6 taps. You felt "a freeze", but **no phone frame went over 250 ms**.

| Time | Ping | Corrections | Taps |
|---|---|---|---|
| 10–20 s | up to 493 ms | 18 | 4 |
| 150–156 s, on the bike | up to 592 ms (gap 24 studs) | 58 | 1 (and 1 at 162 s) |

So what felt like a freeze was **your character not answering while the connection was slow**. These slow-downs have now shown up in every live session (runs 1–4), on Wi-Fi and on mobile data. The 3.6 s phone freeze is the rarer trigger.

**Recorder v8** (in the live game's Studio session, not yet published; it includes v7):
- **The server sends `Stats.DataSendKbps`** (what it sends in all, KB/s) with each update.
- **The phone logs it as `sends N`** on the SERVER part of every sample. With one player on the server, that's what the phone receives, which the phone can't read for itself.
- **Checked:** a server script may read it (20 KB/s in a Grind Line Test playtest).

### Found along the way: the bike placed backwards (a separate bug)

- **What you saw:** "I face forward but the bike is backwards", almost every time.
- **Why:** the Bicycle asset is one part, and its model has no PrimaryPart. So the model's pivot doesn't follow it while it's ridden: the part is welded to you and turns with you, but the pivot stays put.
- **What goes wrong:** the next `placeBody` (parking, or getting back on) lines the stale pivot up with your facing. The bike is then placed turned by however much you turned on the last ride. A ride out and back is about 180°.
- **Reproduced in Studio** on a throwaway copy of the asset: after a simulated 180° ride, it was placed **180° off**.
- **The fix:** before placing, reset `WorldPivot` from the frame part (`main.CFrame * pivotFromMain`). With it, the bike was placed **0° off**.
- **Applied with your OK** in `VehicleService.luau` (`placeBody`): when the model has no PrimaryPart, it resets `WorldPivot` from the frame part before placing. It's in the live game's Studio session; not published yet.
- **Checked in a Studio playtest of the live game** (API access off; the bike and level 10 given with the dev tools, on the in-memory save). Bike vs rider: **0°** on every get-on, ride and park. That covered three get-ons, after rides with turns of 180° and 90° and a 37° turn on foot.
- **Recorder v8 checked in the same playtest:** the line read `… up 77 sends 1 | … gui +0/-0 heap 941`.

### Live run 5 (version 522: recorder v8 and the bike fix)

Log `20261214-234807-v522-p1`: 426 s, 32 corrections, 3 taps. You said the bike works now and there were "a few snapping".

- **The bike works.**
- **No phone freeze:** no frame over 500 ms, so there's no `LONG` line. The 3.6 s freeze didn't happen this time.
- **The corrections were small,** 0.5–3 studs each. Earlier runs had 14–74-stud pull-backs.
- **The game is not flooding your connection:**
  - After the first 2 s of joining (1,084 KB/s, loading the world), the server sent **2–5 KB/s** and peaked at 37 KB/s.
  - During the three bad moments it sent **2–5 KB/s**.
  - The server ran at 60 fps throughout.
- **The bad moments were short ping spikes** with very little traffic:

| Time | Ping | Corrections |
|---|---|---|
| 148–152 s | 46 → 119 → 257 → 134 ms | 7 |
| 268–274 s | 48 → 75 → 175 → 335 → 132 ms | 11 |
| 388–392 s | 46 → 93 → 258 → 154 ms | 6 |

- **A new lead.** Each of those three spikes began **0.5–1 s after a short phone hitch** (a frame of 130–170 ms; normal is about 25 ms):
  - 148.90 s (170 ms) → ping up at 149.6 s;
  - 268.59 s (129 ms) → ping up at 269.1 s;
  - 389.20 s (130 ms) → ping up at 390.0 s.
- **The same hitch also came about every 45 s with no spike after it,** at 280, 324, 370, 414 and 460 s. Unproven.
- **What the recorder couldn't show:**
  - Those hitches are below v8's 500 ms `LONG` line, so we don't know what the phone was doing.
  - The script-memory reading (`heap`) reads 0 on the phone, so it's no use there.
- **The recorder's own uploads** send 12–17 KB/s for a moment every 2 s, from the phone. That's small, but it's there in every run.

### More on run 5, and recorder v9 (your choice: catch the hitches)

- **The short hitches came on a timer:** at 280.70, 325.70, 370.69, 415.70 and 460.69 s, exactly **45.0 s** apart.
  - You were moving at mowing pace (about 7.7) for all of them, and you said one bad moment came while mowing in the Park.
  - The three hitches before the ping spikes (148.90, 268.59 and 389.20 s) were **not** on that 45 s timer.
- **Ruled out as the 45 s timer:**
  - the mower's engine sound (a 4.8 s loop);
  - the mowing job's timings (estimated 90 s, minimum 30 s);
  - missed calls (they repeat every 57 s: a 12 s ring plus the 45 s gap);
  - anything in the game's own code. The only 45 s settings are `Calls.IDLE_GAP_SECONDS`, `DogWalks.MIN_SECONDS` and some job minimums, and none of them repeats.
- **Recorder v9** (in the live game's Studio session; not yet published):
  - It writes a `LONG` line for any frame **over 0.1 s**, not 0.5 s.
  - Short hitches are capped at about one line a second (a token bucket), so a slow phone can't flood the log.
  - Each line has the engine's own timings in ms: frame, drawing on the CPU, drawing on the graphics chip, physics, and the script step (`Stats.FrameTime`, `RenderCPUFrameTime`, `RenderGPUFrameTime`, `PhysicsStepTime`, `HeartbeatTime`).
  - It also has how many things exist and the change that frame, what was created in that frame and the one before, what was **removed**, and the script memory **before and after** (from `gcinfo()`; the LuaHeap tag read 0 on phones). A drop in memory points at the engine clearing memory.
- **Tried and dropped:** splitting the frame by the engine's steps (PreRender, PreAnimation, PreSimulation). In a Studio playtest, a forced 0.3 s script hitch was blamed on drawing, because waiting scripts resume inside that stretch.
- **Checked in a Studio playtest of the live game** (API access confirmed off). Every engine reading came through from the game script (none showed `?`), and the cap held at about one line a second while Studio hitched on every frame.

### Live run 6 (version 523, recorder v9): the worst slow-down so far, with the game idle

Log `20261215-000502-v523-p1`: 185 s, 28 corrections, 7 taps, ping up to **1,153 ms**, 3 hitches over 0.1 s. No mowing this time, so no 45 s hitches.

- **14–29 s after joining** (riding west, about (-120,0) to (-194,16)): ping went 101 → 144 → 203 → 509 → 590 → 830 → 996 → 1,106 → **1,153 ms** over 3 s, then back to about 60 ms. Smaller spikes followed: 435 ms at 22 s and 310 ms at 29 s.
- **That stretch carried 5 of the 7 taps** (18.1, 19.5, 23.6, 26.6 and 29.2 s) and most of the corrections. What you feel lines up exactly with the slow-downs.
- **The game was barely using the connection then:**
  - the server sent 1–3 KB/s;
  - the phone sent its usual 1–13 KB/s (the recorder's upload every 2 s);
  - the download queue was 0 and nothing new streamed in;
  - phone memory was flat at 1,486 MB, and the frames were normal (at most 72 ms).
- **Joining itself was finished by about 3 s.** By then 1,955 + 2,969 parts had streamed in and the download queue had cleared from 260 to 0. Ping was 200–500 ms during the join, then about 60 ms from 5 to 13 s, before the 15–19 s spike.
- **One small game-side hitch,** at 148.6 s (154 ms): a resident's body (`ResidentBodies`, 315 things) was built in one frame. Ping rose to 130 ms just after, with 1 correction and taps at 151.4 and 153.8 s. That one is ours, and it could be spread over a few frames. It's minor.
- **Recorder note:** the engine timings in the `LONG` lines (frame 16–23 ms) are smoothed and don't capture a single long frame. The phone's own frame time (`fr`) is the one to trust.

**Where this leaves B2:**
- In every live run since recorder v8, the pull-backs come from **the connection slowing down on its own**: ping jumps to 250–1,150 ms while the game sends and receives only a few KB/s, nothing is downloading, and the phone runs smoothly.
- Under Server Authority, your moves reach the server late during those moments, and it corrects you back.
- **The game isn't causing the slow-downs,** as far as the recorder can see. What the game controls is how hard a slow-down is felt.
- The 3.6 s phone freeze (runs 7 and 3) hasn't come back in runs 4–6.

### Build C set up in Grind Line Test: Server Authority off (your OK, 2026-12-15)

- **Grind Line Test (the test copy) only:**
  - `Workspace.AuthorityMode` changed from `Server` to `Automatic`. Roblox has only these two; with Automatic, each phone moves its own character.
  - `B2Build` set to `C`, so its logs read `…-C-p1`.
- **Same build as the live game otherwise.** The test copy was build D plus recorder v3. It got the bike fix and recorder v9, and then all **376 scripts matched the live game's Studio session exactly** (one digest over every script's path and checksum: `7f2b672d` in both). The streaming radius is 3000 in both.
- **The live game is unchanged:** its Studio session still reads `AuthorityMode Server`. Nothing in the game's code checks AuthorityMode.
- **Checked in a Studio playtest of Grind Line Test** (its own data):
  - the player's device owns the character;
  - walking gave 0 corrections, with the server a few studs behind while moving (normal without Server Authority);
  - the bike, given to the Studio test account with the dev tools: riding at speed 26; the bike under the rider (0.0 studs) and facing forward (0°), including getting back on after a 180° ride; walking speed back to 16 after getting off;
  - no errors.
- **The comparison:** after you publish Grind Line Test, play it and The Grind Line **back to back on mobile data**, about 5 minutes each, the same way (join, ride, mow in the Park). Tap **Pulled!** when you feel one. Logs: build `C` (Server Authority off) and `v523` (on).

### Run C1: Grind Line Test with Server Authority off (mobile data)

Log `20261215-001649-C-p1`: 683 s, header `AuthorityMode Automatic`. No lawn job in the Park came up, so you took the Park cleaning job. You said **nothing went wrong in Grind Line Test**: the issues you had were in The Grind Line, in the Park (live run 7 below).

- **No pull-backs at all:** 0 PULL events, 0 backwards corrections, 0 taps.
- **The connection still slowed down 4 times** (334 ms at 120 s, 294 at 240 s, 278 at 360 s, 313 at 540 s), and none of them caused a correction. With Server Authority off, the phone moves its own character, so a slow-down only delays what other players see.
- **5 position jumps, none from the connection:**
  - 1.7, 2.4 and 6.8 studs: small;
  - **188 studs at 393.6 s and 68 studs at 407.9 s**, both while you stood still with ping at 47 ms. These are teleports, not corrections. They fit your report that pressing **Ride with the bike parked elsewhere takes you to the bike instead of bringing the bike to you**.
- **The short hitches came on the 45 s timer again,** this time without mowing: at 84.46, 129.46, 219.45, 309.45, 354.46, 399.47, 444.46, 489.46 and 534.45 s (120–147 ms each, nothing created).
  - The four ping spikes each followed one of these hitches within a few seconds (119.8 → 120 s, 240.7 → 240 s, 361.2 → 360 s, 534.5 → 540 s), so the smaller spikes may partly be the phone pausing rather than the network.
  - The big ones, like run 6's 1,153 ms over 3 s, can't come from a 0.14 s pause.
- **Not yet compared:** the matching The Grind Line session (Server Authority on). Its log needs the live game's Studio API access.

**Your other reports (not part of B2):**
- **Ride takes you to the parked bike.** Under Server Authority, `mount()` moves the bike to the rider. Not yet known: whether this happens in The Grind Line (Server Authority on) too, or only with it off. If only with it off, it has to be fixed before Server Authority could be switched off for real.
- **Mr. Collins's grounds gardening finishes faster than the timer.** `CenterGardening` has an estimate of 300 s and a minimum of 100 s (`GroundsGardening` is separate). Offered as its own task.

### The pair: Server Authority off (C1) against on (live run 7), back to back on mobile data

Live run 7 is `20261215-002826-v523-p1`, The Grind Line, played straight after C1.

| | Grind Line Test, Server Authority **off** | The Grind Line, Server Authority **on** |
|---|---|---|
| Length | 683 s | 559 s |
| Worst ping | 334 ms (4 spikes over 270 ms) | 485 ms (spikes at 211 s and 332 s, among others) |
| Corrections from the connection | **0** (3 small jumps of 1.7–6.8 studs, plus 2 teleports of 188 and 68 studs while standing) | **19**, all 0.96–2.72 studs, **5 backwards** |
| Your taps | **0** | **3** |
| Worst moment | none felt | 451.97–456.86 s in the Park, about (-142,-65): **15 corrections in 5 s** at 136 ms ping, server 5.7 studs behind; taps at 454.6 and 458.9 s |

- **Both were milder than earlier live runs:** the connection was better tonight.
- **Even so, the difference is the one Server Authority predicts:**
  - With it on, a hiccup makes the server pull you back to where it last had you.
  - With it off, your phone keeps moving you and nothing snaps.
- **One pair is a small sample,** but it matches every log since recorder v8.
- **Before Server Authority could go off in the live game** (only with your approval):
  - the Ride-takes-you-to-the-bike teleport has to be fixed and retested (it isn't in the live log; no jump over 20 studs);
  - nothing went wrong in Grind Line Test, you said. It's still worth checking that job work near the edge of your reach always counts: without Server Authority, the server judges reach from where it has you, which runs a few studs behind;
  - a run with two players;
  - what Server Authority protects against has to be weighed: speed and teleport cheats are stopped by the server today.

### Preparing Server Authority off (your OK, 2026-12-15; Grind Line Test only so far)

**History.**
- Server Authority was **off** (`Automatic`) in every version up to 478.
- It went **on** in version 484 on 13 Dec (Milestone 11.3–11.4), and has been on in every version since, up to 523.
- Correction to section 1: "504 played clean, so Server Authority by itself didn't bring this on" doesn't hold. Server Authority only pulls back when the connection hiccups, so a clean session on 504 most likely just had a good connection.

**1. Ride took you to the parked bike (Server Authority off): fixed.**
- **Reproduced** in a Grind Line Test playtest: the rider moved 82 studs to the parked bike.
- **Cause:** `mount()` moved and welded the parked bike while it was still in the world, so each change reached the screens separately. With Server Authority off, the rider's own screen moves the character, and it got the weld before the move, so it pulled the rider to the bike's old spot.
- **Fix** (`VehicleService.luau`, `mount()`): `body.Parent = nil` before it's placed and welded, so every screen gets it whole, already in place. This is what `park()` already does the other way.
- **Checked, Server Authority off:** with the bike parked 80, 91 and 9 studs away, the rider moved 0.0 studs, and the bike was under them (0.0 studs) and facing forward (0°).
- **Checked, Server Authority on** (Grind Line Test switched to Server for one playtest, then back to Automatic): with the bike 80 studs away, it came to the rider (0.0 studs, 0°).
- **In both Studio sessions,** matching the file (`ac3ee72c:35105`).
- **Rojo wasn't syncing** into the live game's window at the time, so the change was applied there by hand and checked against the file.

**2. Job work near the edge of reach: no change needed.**
- `JobService` already allows `REACH_SLACK = 6` studs for lag when it checks a cleared spot against the server's position.
- In run C1 the server was usually 1.5–2.5 studs behind your phone (14 studs at worst, during the 334 ms spike).
- A spot refused during a bad slow-down comes back to be redone. That's the same with Server Authority on, where the server's view lags too.

**3. Cheating without Server Authority** (see SECURITY_REVIEW.md section 3: the game ran this way until 13 Dec):
- **Still checked by the server:**
  - each job's minimum time and per-spot rate;
  - reach to each spot;
  - delivery legs' minimum times at the fastest allowed speed;
  - Running Club checkpoint speeds;
  - rate limits on every request.
- **Not checked:** a modified phone could walk faster or teleport **between** jobs, which means more jobs an hour (medium impact). There's nothing to steal: no trading or shared balances.
- **Possible later, if you want it:** the review's fallback, a light server check that moves back only clear cheats. For example, far over the allowed speed for a sustained stretch, or a jump the game didn't make. The margins would have to be generous so it never acts on an honest player catching up after a slow-down. Not built.

**Still to do before switching the live game (your approval):**
1. **Publish Grind Line Test** (it has the Ride fix) and play it on mobile data, including the bike parked far away.
2. **A two-player test in Grind Line Test:** check that the other player looks smooth on each screen, and that riding, dogs and job tools look right to the other player.
3. **Your decision.** Then in The Grind Line's Studio window: Workspace → AuthorityMode → Automatic, and you publish. Streaming and everything else stay as they are.

### Run C2: Grind Line Test version 12 (Server Authority off, with the Ride fix)

Log `20261215-010953-C-p1`: place version 12, `AuthorityMode Automatic`, one player, 243 s on mobile data.

- **0 corrections, 0 pulls, 0 taps,** including a ping spike to 288 ms at about 120 s while riding (speed about 20).
- **No jumps:** between samples (0.1 s apart) the character never moved more than 8 studs, so the game teleported you nowhere. Riding stretches at 80 s and around 120 s and 180 s.
- Rojo was reconnected to the live game's Studio window before this run. That window was checked afterwards: the code matches the files (`VehicleService` `ac3ee72c:35105`, recorder `1dce955c:18049` / `d81a43db:6280`), 376 scripts, Workspace 18,196 objects (unchanged), still `AuthorityMode Server`, streaming minimum 3000.
- **Still not done:** a two-player test.

### Server Authority off in the live game (your approval, 2026-12-15)

- **Changed in the [TESTING] The Grind Line Studio window:** `Workspace.AuthorityMode` Server → **Automatic**. Nothing else: streaming on with the minimum at 3000, the map (Workspace 18,196 objects), the code and the recorder are unchanged. Studio API access was off.
- **Studio playtest of that window:** the phone owns its character again; walked 24 studs; got on the bike (speed 26, bike under the rider and facing forward); Ride with the bike parked about 70 studs away brought the bike over and didn't move the rider; walking speed back to 16 after getting off. No new console errors. (Studio ran at about 10 frames a second, so measured speeds were low there; the speed settings were right.)
- **Not done:** a two-player test. You chose to switch first.
- **Next:** you publish, then play The Grind Line on mobile data, including the Park; Claude reads the log. Going back is one setting (AuthorityMode → Server) and a publish.

### Live run 8: The Grind Line version 525, Server Authority off

Log `20261215-012402-v525-p1`: you published version 525 (`AuthorityMode Automatic`), one player, 746 s (12.4 min) on mobile data, all over Maplewood including the Park and riding.

| | Run 7 (523, Server Authority on) | **Run 8 (525, off)** |
|---|---|---|
| Length | 559 s | 746 s |
| Corrections | 19 (5 back) | **1** (0.65 studs forward, at ping 48) |
| Pull-backs / taps | 0 / 3 | **0 / 0** |
| Jumps the game made | none | **none** (never more than 8 studs between samples) |
| Max ping | 485 ms | 244 ms (also 164 ms) |

- **Long frames:** 5 while joining (building the town, as before) and 12 of 102–152 ms during play with nothing created. These are the same ~45 s phone hitches seen in every run (147, 227, 317, 407, 497, 542, 587, 632 s...). With Server Authority off they caused nothing.
- **Result:** no pull-backs. B2 is fixed in the live game, pending more ordinary play.

### Proposed next runs (each about 10 minutes, same route, same Wi-Fi)

Leaving the apartment is now part of the route: rejoin, then walk out of the apartment.

| Order | Build | Why |
|---|---|---|
| 1 | **B** again (v2) | See what run 2's snaps and the mark actually were |
| 2 | **A** again (v2) | Same measurements on the last good build |
| 3 | **D** (513 with streaming minimum 3000) | If D looks like A, the 508 streaming change is the cause |
| 4 | **C** (513 with Server Authority off) | Only if still needed: whether Server Authority's corrections are what you feel |

Production, Server Authority and every approved setting stay as they are until the cause is confirmed and you approve a change.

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
