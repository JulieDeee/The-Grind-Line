# Milestone 11 plan: Maplewood Internal Readiness (proposal for review, 2026-12-13)

**State:** **proposed, not started.** Nothing in this plan is built until you approve it.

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
| M7 | Server size: you chose 36 (2026-12-13). Open Cloud shows it's still **50** today. Either grant the "universe.place:write" permission so Claude can set it, or set it yourself in Creator Hub (checklist 2.6) | 36, as you chose |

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
