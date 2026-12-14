# Milestone 11 plan: Maplewood Internal Readiness (approved 2026-12-13)

**State:** **development complete 2026-12-13, closeout for your approval** ([MILESTONE_11_CLOSEOUT.md](MILESTONE_11_CLOSEOUT.md)). Results are in section 8. Server Authority is approved for the published test build (version 484); your published-game session (guide session 8) is still to do. **Updated 2026-12-14:** version 509 is the published baseline; its final settings are in MILESTONE_11_CLOSEOUT.md section 2, and your steps in MILESTONE_11_FINAL_TESTING.md.

**Your approval (2026-12-13):**
- The plan is approved as proposed, with every decision in section 6 as recommended.
- **Test environment:** StreamingEnabled and Server Authority are tested only in the
  [TESTING] The Grind Line experience, and neither goes into a main experience without your
  approval.
  - **Found:** [TESTING] The Grind Line (place 73284063719220) is the only experience this
    project has. It's the place Rojo syncs to and the one you publish and play. It has its own
    data stores, and there's no production experience yet, so there's no production player
    data to protect.
  - **So:** settings are tried in Studio play tests, where nothing is saved to data stores, and
    switched back off before every save. A published trial with them on (for your phone) comes
    to you first.
- **Server Authority:** switch to the simpler server-side checks if it needs more than about
  16 hours of rework or makes movement noticeably less responsive.
- Significant visual changes, lower graphics quality or noticeable gameplay changes come to you
  first.
- **Server size:** 36, confirmed.
- **Still out of scope:** new Maplewood content, economy or progression changes, unnecessary
  rewrites, and Welcome Back (deferred). Visual quality, shadows and landscaping are kept.

**Aim:** make Maplewood safe and solid enough to build Westbridge on, with as little work as
possible. Milestone 11 fixes and checks the foundations; it adds no content.

**Ground rules (yours, 2026-12-13):**
- No new major Maplewood features, jobs, buildings, shops or community activities.
- No change to the economy, payouts, purchase prices or XP thresholds.
- Keep it efficient. Separate what Westbridge truly needs from what can wait.
- Milestone 12 is Westbridge. The public launch comes when Levels 1–30 are structurally complete.

**Standing rules that still apply:** shadows (including the tree line) stay on, today's look stays,
`Rendering.QualityLevel` is never set by script, and StreamingEnabled stays off in the real place
until you approve the switch.

## 1. Where Maplewood stands (measured 2026-12-13, place version 470)

| Fact | Value | Why it matters |
|---|---|---|
| Parts in the world | 13,714 (5,030 meshes, 2,720 models) | All of it loads on every phone today |
| Lights | 127 | Each shadow-casting light costs phone GPU time |
| Unanchored parts | 670 | Physics work, and things that can drift |
| The biggest areas (parts) | Maplewood streets 5,847; Main Street 2,530; Park 1,634; Map 1,475; Apartment 1,184; Community Center 689; skyline 354 | Where streaming and optimization would pay off most |
| World size | About 2,200 × 2,400 studs (with the skyline backdrop) | Fine for one district; three districts need streaming |
| StreamingEnabled | Off (your decision, Phase 7.6) | Westbridge can't assume every district is loaded at once (roadmap) |
| Workspace.AuthorityMode | Automatic (players' own devices move their characters) | The speed-hack weakness ([SECURITY_REVIEW.md](SECURITY_REVIEW.md), section 3) |
| Phone performance figures | None recorded (checklist 5.1) | There's no baseline to compare against |
| Outstanding checks | 135 ⏳ rows in the master checklist, across Parts C, D, F–N | Many repeat each other; nobody can tell which block Westbridge |

**What already works in our favor:**
- Money, XP, skills, stars and rewards are server-only (security review, section 1).
- Speed is set in one place: MovementService chooses the job pace, then a vehicle, then Fitness,
  then normal walking. Any movement validation can read it there.
- Job equipment isn't Roblox `Tool` objects (those aren't fully supported under Server Authority
  yet). It's models welded to the hand by the server.
- The client only moves models of its own (shop previews, home layout ghosts, the garden's wilt);
  it doesn't move characters.
- Saves use ProfileStore with session locking, and both saving services handle server shutdown
  (`BindToClose`).

**Known risks for Server Authority (found in the code; to be confirmed in a test copy):**
- The tool strokes (the rake, the hose) are animated by the client changing a weld on the
  character. A predicted character may roll that back, so the strokes could stutter.
- The 7B phone hides the thumbstick and jump button with `GuiService.TouchControlsEnabled`.
  Server Authority switches the player scripts to the Input Action System, so this has to be
  checked on a touch screen and may need to change.
- Deferred signals change when events fire. Anything that sets something and reads it straight
  back in another script can behave differently, so every system needs a regression pass.
- Streaming means parts near other players may not exist on your screen yet. Code that looks up
  job sites, counters, markers and props on the client must wait for them or cope without them.

## 2. Essential before Westbridge, and what can wait

| Priority (yours) | Essential before Westbridge | Can safely wait |
|---|---|---|
| 1. Movement validation and exploits | Server Authority working in a test copy, or the fallback checks working, plus your decision to switch | Tuning hidden prediction artifacts that nobody notices in play |
| 2. Walking, Fitness, bicycles, future vehicles | All of them pass under validation with no false alarms (a test matrix) | Motor vehicles themselves (Westbridge) |
| 3. Phone performance, memory, rendering | A baseline on your phone, and fixes for any real blocker it shows | General polish that keeps the look but doesn't fix a problem |
| 4. StreamingEnabled | Evaluated in a test copy; a yes/no decision with figures | SLIM distant models (a Roblox beta; it needs streaming on) |
| 5. Persistence, reservations, stability | A review with tests for the risky paths (leaving mid-job, shutdown, save size) | A long-term soak test in the published game |
| 6. Connected districts | A short written decision: how districts load, connect and keep their own customers and jobs | Building any connecting road or district content |
| 7. Transport for cars, trucks, vans | A vehicle class design that works under validation, in the config only | Any new vehicle, price, fuel, insurance or fleet feature (not in scope) |
| 8. Outstanding verification | One merged list, split into "blocks Westbridge" and "before launch" | Running the "before launch" items |
| 9. Real blockers | A short list at the closeout | — |

## 3. Phases

Times are Claude's development time. Each phase ends as usual: Lune tests, a Studio check,
checklist rows, save, commit and push.

| Phase | What | Essential? | Time |
|---|---|---|---|
| **11.1 Baseline** | Measure before changing anything: the Studio MicroProfiler and scene analysis (memory by type, draw calls, the most expensive areas), the network simulator at phone-like latency, and your phone's FPS and memory on the existing checklist route (5.1). A short report with the three most expensive things on the map. | Yes | 3–4 h + your phone session |
| **11.2 Streaming in a test copy** | In a copy of the place (not the real one): StreamingEnabled on, with Maplewood's job sites and shops kept whole (atomic or persistent models). Audit and fix every client lookup that assumes a part already exists. Measure memory and FPS against 11.1. Code fixes are safe with streaming off too, so they go into the real place as well. | Yes | 6–9 h |
| **11.3 Server Authority in the test copy** | You switch AuthorityMode to Server in the copy. Then fix what breaks: the tool strokes, the 7B controls, deferred signals and any timing in jobs, events, vehicles and dog walks. All code changes must still work with Server Authority off, so the real place keeps working. **Decision point:** if it needs a rewrite larger than about 16 hours, or something can't be made to work, switch to the fallback (server-side speed and teleport checks read from MovementService, 6–8 h). | Yes | 10–16 h |
| **11.4 Movement test matrix** | One table, each row tested under validation: walking, Fitness levels, job paces, the dog walk, the bike (riding, getting off, parking, cargo), Running Club checkpoints, deliveries' leg timers, two players side by side, and a simulated speed hack and teleport (must be refused). | Yes | 3–4 h |
| **11.5 Transport architecture** | Extend `Config/Vehicles` with a vehicle class (personal or commercial), seats, cargo slots and a server-run movement mode, so a car, pickup or van in Westbridge slots in without changing MovementService again. Design and config with tests only; no new vehicle, model or price. | Yes (small) | 2–3 h |
| **11.6 Persistence, reservations and stability** | Review and test: leaving or disconnecting mid-job and mid-event, server shutdown while saving, the save's size over time (Messages, Contacts, history caps), per-player tables cleared on leaving (memory leaks), and job and shop reservations freed in every exit path. The two-player soak: your two-player server ran over 4 hours without trouble; we'll measure the next one's memory over time. | Yes | 4–6 h |
| **11.7 District architecture** | A short decision document: the loading plan (streaming regions or separate places), how the road from Maplewood to Westbridge joins, where each district's customers, jobs and call rules live (a district field instead of one global list), the map app, and limits (player count, part budget per district). Only code that Westbridge truly needs first. | Yes (document) | 3–4 h |
| **11.8 Phone performance fixes** | Fix only the blockers 11.1 finds, without changing the look: for example shadows off on tiny hidden parts, simpler collision on decorative meshes, fewer always-on lights indoors, and anchoring props that shouldn't move. Anything you'd notice comes to you first. | Only for blockers | 2–6 h |
| **11.9 One verification list and the closeout** | Merge the 135 open rows into one list: "blocks Westbridge" (persistence, two players, phone performance, the new movement rules) and "before launch". Update the testing guide with one combined session. Then the closeout and the blockers list. | Yes | 3–4 h |

**Total: about 36–56 hours of development.** If Server Authority goes smoothly and the baseline
shows no blockers, it's nearer 36. The fallback route in 11.3 saves about 4–8 hours but gives
weaker protection.

**Not in Milestone 11:** Welcome Back (deferred), SLIM, the Bicycle Club, any vehicle purchase or
model, analytics-based balance changes (there isn't enough data yet), Robux items, and any new
Maplewood content.

## 4. Testing

| Where | What | Who |
|---|---|---|
| Lune | New tests for every rule changed: movement limits, the vehicle classes, reservation release, save size caps. All 264 existing tests keep passing. | Claude |
| Studio, real place | One player after each phase, with streaming and Server Authority off: nothing has changed for players. | Claude |
| Studio, test copy | One and two players with streaming on, then with Server Authority on: the 11.4 matrix and a full regression of jobs, shops, the phone, events, vehicles and saving. | Claude (you start the two-player test) |
| Test copy, published privately | Your phone: FPS, memory and feel with streaming and Server Authority, compared with the 11.1 baseline. | You |
| Real place, after your approval | The switch, then the "blocks Westbridge" list in the published game. | You, with Claude's checklist |

## 5. Your part

1. **Make the test copy** (about 10 minutes, at the start of 11.2). The recommended way is a
   private second place in the same experience, so it can be published and tried on your phone
   without touching the real game. I'll give step-by-step instructions.
2. **Connect Rojo** to the copy when I ask, so code changes reach it.
3. **Switch AuthorityMode to Server** in the copy's Workspace properties (one setting; scripts
   can't set all of it).
4. **Start the two-player tests** when I ask (Test → Clients and Servers).
5. **Two phone sessions:** the baseline (11.1, about 15 minutes) and the comparison in the copy
   (about 20 minutes).
6. **Decisions** in section 6, and the closeout review.

## 6. Decisions for you

| # | Decision | Recommendation |
|---|---|---|
| M1 | Approve Milestone 11 as proposed, with phases 11.1–11.9 | Approve |
| M2 | Test StreamingEnabled and Server Authority **in a private test copy only** (the real place keeps both off) | Yes |
| M3 | The test copy: a private second place in the same experience, or a local file | Second place: it can be published and tried on a phone |
| M4 | Server Authority first, with a switch to the fallback checks if it needs more than about 16 hours of rework | Yes |
| M5 | **Later, with the figures:** switching the real place to streaming and Server Authority | Decide at the 11.3 and 11.4 results, not now |
| M6 | Optimizations you'd see (for example fewer lights indoors) come to you one by one; invisible ones go ahead | Yes |
| M7 | Server size | **Done 2026-12-13:** you set it to 36 (it was 50); Open Cloud confirms 36 |

## 7. Affected systems (expected)

| Area | Files | Change |
|---|---|---|
| Movement | MovementService, VehicleService, `Config/Vehicles` | Speed rules read by validation; vehicle classes |
| Equipment strokes | EquipmentService, ToolMotionController, HoseController | Prediction-safe tool motion |
| Phone controls (7B) | PhoneController | Hiding the controls under the Input Action System |
| Client lookups | WorkController, ShopApps, HomeController and others | Cope with streamed-out parts |
| Saves and reservations | PlayerDataService, JobService, CallService, EventService | Exit paths and caps (only if the review finds a gap) |
| Workspace (test copy only) | StreamingEnabled, AuthorityMode and its prerequisites | Set by you in the copy |
| Docs | This plan, the security review, the master checklist, the testing guide, the roadmap | Results and the merged list |

## 8. Results

### 11.1 Baseline (2026-12-13, Studio, place version 473, one player)

These are Studio figures on the development PC at desktop graphics quality. Studio runs this
place at about 3–4 FPS here (the PC, not the game), so frame rate isn't meaningful. The
triangle, draw call and memory figures are. Phone figures come from your phone session
(checklist 5.1).

**The world**

| Measure | Value |
|---|---|
| Instances in the game | 42,336 (18,792 3D objects, 4,927 physics joints, 4,657 values, 1,260 textures, 127 lights) |
| World parts | 13,714 in the edit place; 14,780 on a client once the game adds props, grass and NPCs |
| Game scripts' memory | Server 3.8 MB; client 6.9 MB. The largest are JobService (273 KB) and the Residents, Props, Lifestyle and Pedestrians configs (136–202 KB each). |
| Network | 0.4–0.9 KB/s received by a standing client |
| NPC humanoids | 8 |

**Rendering at street level** (triangles and draw calls; Roblox suggests about 0.8 million
triangles and 600 draw calls for 60 FPS on most devices, as a reference, not a limit)

| View | Opaque | Shadows | Draw calls |
|---|---|---|---|
| Oak Ln and Birch Ct (Maplewood) | 5.3 M | 20.6 M | 3,586 |
| Main Street | 2.6 M | 20.9 M | 2,460 |
| The park | 3.8 M | 14.4 M | 1,160 |
| High overview of the town | 13.8 M | 10.4 M | 3,203 |

**What it comes from** (hiding each group in turn, from the Oak Ln view)

| Group | Parts | Opaque | Shadows |
|---|---|---|---|
| **Map.TreeLine** (the tree line around the town) | 644 (155 trees, 489 meshes, 13 tree shapes) | −2.0 M | −6.9 M |
| Map.Houses | 928 | −1.2 M | −2.8 M |
| Map.Trees (street trees) | 84 | −0.35 M | −1.9 M |
| The park, grass, apartment, skyline, shops (each) | — | under 0.1 M | 0.4–0.9 M |

**The three most expensive things**
1. **The tree line.** Its trees use an older mesh type (`SpecialMesh`) that Roblox always draws
   at full detail, however far away. Converting them to `MeshPart`s with automatic detail would
   keep them identical up close, with their shadows, and draw distant ones with fewer
   triangles. **That's a visual change at a distance, so it comes to you first** (11.8).
2. **Shadows** are 3–4 times the visible triangles. Tree-line shadows stay on (your rule);
   nothing here changes them.
3. **The houses** (1.2 M visible triangles from one street view). They already use automatic
   detail (744 meshes, all `Automatic`), so there's no simple win there.

**Not a problem:** script memory, network traffic and NPC numbers are all small.

**Still needed:** your phone's figures on the checklist route (5.1), to see whether the
triangle counts actually hurt on a phone. Phones draw fewer, simpler objects at a distance on
their own, so they may be fine.

### 11.2 Streaming compatibility (2026-12-13, Studio; place saved as version 478 with streaming **off**)

Streaming was tried only in Studio play tests, then switched back off (`StreamingEnabled` false,
target radius 1024, minimum 64, as before) before saving. The live game is unchanged.

**What streaming does here.** At the default radius (1024 studs) the whole town still streams to
everyone (14,780 parts). At a small radius (160 studs) a player starts with about 7,000 parts and
the rest arrives as they walk. A Lawn Mowing job at 12 Oak Ln was accepted, walked to and shown
correctly, with no errors.

**What was fixed** (all of these also work with streaming off; nothing looks different):

| Problem with streaming | Fix |
|---|---|
| Trees out of range never swayed, and birds never sang from them | Each tree carries its position as data (`TreeBase`, `TreeHeight`); trees arrive whole (Atomic) and join the list as they stream in, and leave it as they stream out. Tested: 52 trees at spawn, 78 after walking 400 studs and back, all swaying. |
| Indoor sound was missing in rooms that hadn't streamed in yet | Each room model (18) carries its box as data (`RoomBox`, `RoomSize`) |
| The bike counter prompt and the shop "Directions" buttons needed the shop counters | The four Main Street counters are always loaded (Persistent). Tested: the prompt is there at spawn. |
| The apartment's furniture didn't draw if the home model arrived late | The starter studio is always loaded (Persistent); the home redraws when its floor arrives |
| A bike parked out of range got no Ride prompt | Bikes stream whole (Atomic, set by the server) and the prompt is made again when the bike's parts arrive |
| Fence paint was lost when a fence streamed out and back in | The paint goes back on when the fence's parts arrive |
| A run checkpoint far away could sit at the wrong height for good | A missed ground check isn't remembered, so the next look finds the ground |

**Still to know, not blocking:**
* Directions use pathfinding on each player's screen, which only sees what has streamed in;
  long routes re-plan as you walk, so they recover.
* Residents drawn farther than the streaming radius stand on the ground the server gives them.
  Keep any streaming radius at 420 studs or more (the farthest NPC draw distance), or check this
  again.
* Whether to turn streaming on in the live game is **your decision** after the phone figures:
  with this many parts in a small town, it mostly helps phones' memory, and Westbridge more than
  Maplewood.

### 11.5 Vehicle architecture (2026-12-13)

Settings and tests only; nothing in the game changes. Each vehicle in `Config/Vehicles` now also
says its **class** (`Personal`, or `Commercial` for Westbridge's vans and trucks) and its
**seats**. A new `Vehicles.check` refuses an incomplete or inconsistent entry (unknown kind,
mount or class, no seats, or an anti-cheat limit that isn't its speed plus the usual margin); the
tests run it on every vehicle, so a future car or van can't be added without a limit.

What a car or van will reuse, unchanged:
* **Cargo:** `Config/Cargo` already takes built-in load space (`BUILT_IN`, a trunk or a van's
  back) and fitted accessories (`VEHICLE_SLOTS`). Tested with a pretend van: 12 units, no
  accessories needed.
* **Movement:** MovementService stays the only place a player's speed is set, and the anti-cheat
  limit follows the vehicle the server put them on.
* **Riding rules, parking, the Garage and ownership** (Config/Items, slot "Transport") are already
  per vehicle.

Not built (by design): a driven body with seats ("Seated"), which needs its own driving model.
Under Server Authority the server moves it from the driver's inputs; under the simpler checks,
the vehicle's root part is checked against its limit. That's decided when the first car comes
(Westbridge or later).

### 11.6 Persistence, reservations and stability (2026-12-13)

A full read of the server code. **Save size is safe:** every list that grows has a cap (25 bank
payments, 60 messages, recent stats), and everything else is keyed by customers, jobs or items,
so even with Westbridge's customers a save stays far under 100 KB (Roblox allows 4 MB).
Every remote checks its inputs and is rate limited.

**Fixed:**

| Problem | Effect before | Fix |
|---|---|---|
| On a server shutdown, the "settle what's owed" step ran after the save had already closed | A player part-way through a delivery route lost the partial pay, and up to 30 s of play time, on every shutdown (Roblox updates, restarts) | It now runs from the save's own last-save signal, for leaving and for shutdowns, while the save is still open. Checked against the save library's code; the live check is on the list for the next published test. |
| Everyone was told "Your save was opened on another server" on a normal shutdown | A wrong message | Only shown when another server really took the save |
| One error in the call, job, vehicle, metrics, pedestrian, resident or door loop stopped it for the whole server | No calls or jobs for anyone until a restart | Each tick is protected: an error is logged and the next tick carries on |
| A call accepted whose job couldn't start (site just taken, or an error) | That player got no more calls that session, and the site stayed reserved | The call ends, the site is freed and calls carry on |
| A call could reserve a site and then fail before ringing | The site stayed reserved until the player left | The call is prepared first; the site is reserved last, and only if it's still free |
| The job loop could be changed while it waited for a tool to load | Possible errors, or a tool given for a job already ended | It works on a copy and re-checks the job after each tool |
| Rate limiters kept every player who ever used them | A slow memory leak on long-running servers | They let go of players who have left |
| A leaving player's speed entry could be made again after the cleanup | A tiny leak | Not made for players who have left |

**Checked in Studio:** calls ring and are accepted (a Threads delivery), the job starts, and
leaving ends the session cleanly, with no new errors. 265 Lune tests pass.

**Left as they are (small, noted):** a player who accepts a job and goes idle holds that site
until Roblox's 20-minute idle kick; two tiny per-player caches (leaderboard names written,
friend checks) grow by a few bytes per player per server; character connections are left to
Roblox to clean up.

### 11.3 Movement validation: assessment (2026-12-13)

**What a cheater can gain by moving too fast or flying today:** little. The game never moves
players itself, and the things that pay for being quick already check speed on the server:
deliveries refuse a trip faster than the straight line at 24 studs/s (30 on the bike), and the
Running Club checks every checkpoint at the same limit. Jobs check that the player is at the
work spot. So the risk is unfairness others can see (someone zooming or flying around town)
more than unearned pay.

**Option A: Roblox Server Authority** (Roblox's recommended way; blocks speed and fly hacks for
normal characters). Turning it on also turns on streaming (made compatible in 11.2), a newer
replication system, deferred signals, the Input Action System for player scripts and a fixed
physics step. What it may break here, to try:
* tool strokes (the rake and the hose) that each screen animates itself;
* the phone hiding the touch controls;
* the bike, which is fixed to the rider;
* code that expects signals to fire at once (deferred signals run them a moment later).

**Option B (the fallback): server-side checks.** About 4–6 hours: every second, the server
compares each player's movement with the top speed for what they're doing (walking 24, on the
bike 30; `MovementService.limitFor`), allows for falling and lag, and puts anyone clearly too
fast or flying back where they last stood legitimately. Nothing changes for honest players.

**How it's decided:** a short Studio trial with Server Authority on (you switch it on in
Studio's Properties; it can't be set by a script), then a walk-through of jobs, the bike, the
phone and NPCs. If it would take more than about 16 hours to fix what breaks, or play feels
less responsive, Option B is built instead, as you decided.

### 11.8 Phone performance: the tree line trial (2026-12-13, Studio play test only, nothing saved)

The tree line's 489 meshes were converted to the newer mesh type, on one screen only in a
throwaway play test, and measured from the same two camera views before and after:

| View | Visible triangles | Shadow triangles | Draw calls |
|---|---|---|---|
| Oak Ln, street level | 5.88 M → 5.25 M (−11%) | 19.6 M → 14.8 M (−24%) | 2,317 → 3,182 (**+37%**) |
| High overview | 13.7 M → 10.6 M (−22%) | 11.1 M → 8.3 M (−25%) | 1,696 → 2,940 (**+73%**) |

The trees looked the same and kept their shadows. But draw calls went up a lot: Roblox draws the
old meshes in shared batches. On phones, draw calls often cost more than triangles, so **this is
not a clear win, and nothing changes now.** Whether it's worth it depends on your phone figures
(checklist 5.1): if the phone is limited by triangles, it may help; if by draw calls, it would
hurt.

### 11.7 District architecture (2026-12-13)

Decided and written up in [`docs/world/DISTRICT_ARCHITECTURE.md`](../world/DISTRICT_ARCHITECTURE.md):
Westbridge joins Maplewood by road in the same place, with no teleport. Two small pieces are
already built: each district has the level at which its customers start calling, and calls only
come from districts the player has reached (the level-1 starter shortcut stays in Maplewood).
Nothing changes in Maplewood; checked in Studio, a level-1 player still gets starter calls (Floor
Sweeping, Threads delivery). The eight steps Westbridge needs first, and where it goes (**your
decision**, north recommended), are in that document.

### 11.3–11.4 Server Authority trial (2026-12-13, Studio, one player; switched back off afterwards)

You switched `AuthorityMode` to Server in Studio. That also turned on streaming (at the normal 1024
radius), the newer replication, deferred signals, the Input Action System for player scripts and
the fixed physics step. Then, in play tests:

| Check | Result |
|---|---|
| A cheat setting its own walking speed to 100 | Put back to 16 by the server; the character didn't speed off |
| A cheat teleporting itself 150 studs | Put back where it was |
| Walking with the keyboard | Normal and immediate (about 23 studs in 2 s) |
| The bike | Rides at bike speed with the pedalling animation |
| Lawn mowing at 12 Oak Ln | The mower is pushed properly and mowing counts (17% after one short pass) |
| Tool strokes (the rake and hose move on each screen) | Still work: the tool really moves on screen |
| A dog walk | The dog follows 4.5 studs behind |
| The phone (P), calls, accepting jobs, the job card | Work |
| Residents, walkers and traffic | **Broke at first**: under Server Authority a text attribute holds at most 50 characters, and their routes are longer. **Fixed** (about an hour): the routes now travel as text values (`Util/LongText`), which works the same with Server Authority off. After the fix: no errors, NPCs walk and cars drive. |
| Errors | None besides the one fixed above (and Studio's usual "no data stores in Studio" notes) |

**Decision: Server Authority, not the fallback.** The rework was about an hour, far below the
16-hour limit, and play didn't feel any less responsive in Studio (your own character is
predicted on your screen, so moving is immediate). The server-side checks (Option B) aren't
needed and weren't built.

**Not tested yet, and needed before it goes live:**
* On a real phone: the thumbstick and jump button hiding while the full-screen phone is up
  (checklist 5.9; the newer input system may handle it differently) and how responsive it feels.
* Two players at once: each sees the other walking, riding and working smoothly.
* A published test: the same, with real network delay.

**Turning it on in the published game is your decision.** It turns streaming on too (the client
was made ready for that in 11.2). In Studio, the trial's settings were put back: `AuthorityMode`
Automatic and streaming off. The place wasn't saved during the trial.

### Published Server Authority test build (approved 2026-12-13; place version 484, saved, not yet published)

**Data isolation, confirmed.** [TESTING] The Grind Line is a separate, **private** experience
(Open Cloud, 2026-12-13: visibility PRIVATE). Roblox keeps data stores per experience, and
it's the only experience this project has, so nothing in it touches any other game's player data.

**Streaming can't be off with Server Authority.** Roblox requires streaming to be on whenever
`AuthorityMode` is Server, and setting Server turns it on. To still measure Server Authority on
its own, streaming is on but **everything is kept loaded on every screen at all times**: both
radii are 3,000 studs, and the farthest scenery is about 1,100 studs from the town centre. In
Studio this loaded 14,901 parts, the same as with streaming off (about 14,800). Streaming's own
effect (a smaller radius) is measured separately afterwards, on the same phone route.

**Engine settings in version 484** (superseded: the final settings, version 509 with streaming min radius 512, are in MILESTONE_11_CLOSEOUT.md section 2)

| Setting | Before Milestone 11 (version 478) | Now (version 484) | How it was read |
|---|---|---|---|
| Workspace.AuthorityMode | Automatic | **Server** | script |
| Workspace.StreamingEnabled | false | true (required by Server Authority) | script |
| Workspace.StreamingTargetRadius | 1024 | 3000 (everything loaded) | script |
| Workspace.StreamingMinRadius | 64 | 3000 (everything loaded) | script |
| Workspace.StreamingIntegrityMode | Default | Default | script |
| Workspace.StreamOutBehavior | Default | Default | script |
| Workspace.NextGenerationReplication | off (Roblox's "Removed invalid attribute" note never appeared before the trial) | on (required) | from the docs; scripts can't read it |
| Workspace.PlayerScriptsUseInputActionSystem | not known (scripts can't read it) | on (required) | from the docs |
| Workspace.SignalBehavior | not known (scripts can't read it) | Deferred (required) | from the docs |
| Workspace.UseFixedSimulation | not known (scripts can't read it) | on (required) | from the docs |
| Models kept whole or always loaded (11.2): trees Atomic, the 4 shop counters and the starter studio Persistent; tree and room data attributes | — | unchanged since version 478 | script |

**Rollback** (if the published test shows a problem): in Studio, select Workspace and set, in
Properties, `AuthorityMode` Automatic, `StreamingEnabled` off, `StreamingTargetRadius` 1024,
`StreamingMinRadius` 64, `NextGenerationReplication` off, `PlayerScriptsUseInputActionSystem`
off, `SignalBehavior` Default and `UseFixedSimulation` off. Then save and publish. The code needs
no change: everything built in Milestone 11 works with Server Authority off (tested in Studio).
Version 478 in the place's version history is the last version saved with Server Authority off;
it has the 11.2 streaming changes but not the later code, so restore it only as a last resort.
