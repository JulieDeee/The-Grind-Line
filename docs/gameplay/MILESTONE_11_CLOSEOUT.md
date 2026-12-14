# Milestone 11 closeout: Westbridge readiness (2026-12-13)

- **Plan and full results:** [MILESTONE_11_PLAN.md](MILESTONE_11_PLAN.md) (section 8)
- **District decision:** [../world/DISTRICT_ARCHITECTURE.md](../world/DISTRICT_ARCHITECTURE.md)
- **Checklist:** Part O of [MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md)
- **Your session:** guide session 8 in [PLAYER_TESTING_GUIDE.md](PLAYER_TESTING_GUIDE.md)

**State:** **development complete, for your approval.** Everything Claude could test in Studio is
done and passed. The Server Authority build (place version 484) is saved and ready for you to
publish. Your published-game session (guide session 8) is still to do; it decides whether
Server Authority stays on.

Commits: 998bd6f, 1e3926f, 0459ae5 and this closeout. Lune tests: 266 pass.

## What was done

| Phase | Result |
|---|---|
| 11.1 Baseline | Studio figures recorded: triangles, draw calls, memory, network. The tree line and shadows are the biggest cost; scripts, network and NPCs are small. Phone figures are still needed (8.1). |
| 11.2 Streaming | The game works with streaming on: trees, rooms, the home, the bike prompt, fence paint and event markers were fixed for parts that arrive late or leave. Nothing looks different. |
| 11.3–11.4 Movement | **Server Authority chosen** after the Studio trial. It blocks speed and teleport cheats, and walking, the bike, jobs, tools, dogs, the phone and NPCs work. The one fix it needed (NPC and traffic routes) took about an hour. The simpler fallback wasn't needed. |
| 11.5 Vehicles | Each vehicle has a class (personal or commercial) and seats, and a check refuses an incomplete vehicle; built-in cargo space already works for a future van. |
| 11.6 Stability | Fixed: partial delivery pay lost on every server shutdown; the wrong "save opened on another server" message on shutdown; one error stopping calls or jobs for everyone; a failed job start leaving a player without calls; leftover reservations; a slow memory leak. Save sizes are safe. |
| 11.7 Districts | Westbridge joins Maplewood by road in the same place. Calls only come from districts the player has reached. The 8 steps Westbridge needs first are listed. |
| 11.8 Phone performance | The tree line conversion was tried and measured: fewer triangles but many more draw calls, so no change. Nothing visual was changed. |
| 11.9 Verification | The list below. |

## Your requirements, checked

| Requirement | |
|---|---|
| Streaming and Server Authority tested privately only | Yes: Studio, and the private [TESTING] experience. Server Authority goes into a published build only with your approval (given 2026-12-13). |
| Fallback if Server Authority needs more than ~16 hours or hurts responsiveness | Not needed: about 1 hour; responsive in Studio. Your phone and two-player checks confirm it (8.2–8.4, 8.11–8.13). |
| No visual or quality reductions without approval | None made. Trees, shadows, tree-line shadows and landscaping unchanged. |
| No Maplewood content, economy or progression changes | None. Pay, XP, prices and unlocks are untouched. |
| No unnecessary rewrites | Changes are small and local; the biggest is the NPC route text helper. |
| Welcome Back deferred | Yes. |
| Testing experience isolated from player data | Yes: a private experience with its own data stores (Open Cloud, 2026-12-13). |
| Settings documented, rollback kept | In MILESTONE_11_PLAN.md, "Published Server Authority test build". |
| Streaming off initially | **Not possible with Server Authority** (Roblox requires streaming on with it). Instead everything is kept loaded on every screen (radius 3,000), which behaves like streaming off. Streaming at a normal radius is measured separately afterwards. |

## Consolidated verification list

Every open check in the project, sorted. Row numbers refer to MASTER_TEST_CHECKLIST.md.
"Blocks Westbridge" means Westbridge would be built on something unproven. Everything else can
wait until before the public launch.

### Blocks Westbridge (do these first: guide session 8, plus the two-player basics)

| # | What | Why it blocks | Where |
|---|---|---|---|
| W1 | Server Authority in the published game: responsiveness on a phone, the thumbstick hidden under the full-screen phone, two players moving smoothly, walking, Fitness speed, the bike, jobs, NPCs and traffic | Every Westbridge system builds on the movement model | Guide 8.2–8.6, 8.11–8.15; rows O3–O6, 5.9 |
| W2 | Phone FPS and memory on the route, with Server Authority | Sets how much a district can hold, and whether streaming is needed | Guide 8.1; rows 5.1, O2 |
| W3 | Streaming measured on the same phone route (a second build, after W1–W2) | Decides streaming before a second district doubles the world | Row 6.4, O7 |
| W4 | Partial delivery pay at a server shutdown (the 11.6 fix) | Saves at shutdown must be right before the world grows | Guide 8.8–8.10; rows O8, 7A shutdown row |
| W5 | Progress kept after rejoining: cash, level, XP, stars, purchases, bike, Fitness, Preferred Work | Persistence is the base everything else adds to | Guide 8.7 and session 2; rows 4.1, N-C8 |
| W6 | Two players: one job per house, both working, leaving mid-job frees the place, each paid once | Reservations get busier with two districts | Guide session 1; rows 3.3, 4.7, B5–B6 |
| W7 | Where Westbridge goes (**your decision**, with pictures, at the start of Milestone 12) | The first step of building it | DISTRICT_ARCHITECTURE.md |

### Before the public launch (can wait)

- **Phone usability:** every app by touch, the level-up and Level 10 cards, rotation and "Bigger
  phone", jobs and Pro equipment by touch, the run on a phone, textures appearing, House Cleaning
  trash (rows 5.2–5.8, 5.10–5.12; F, G, I, J, K, L, M, N phone rows).
- **Two-player details:** lifestyle isolation (furniture, clothing, messages), bikes parked and
  ridden by others, community runs (leaving, disconnecting, different Fitness), certificates,
  weekly goals (rows 3.1, 3.2, 3.4; F, G, I, J, L, M, N two-player rows).
- **Published persistence details:** home layout, outfit, hair, messages, the Level 10 grant,
  one-time news for older saves, achievements, weekly goals, skills and courses, community
  settings (rows 4.2–4.5; F, G, I, J, L, M, N published rows).
- **Real-world timing:** two servers starting the Running Club together, the joggers on the real
  hourly run, the Monday board reset, analytics events (rows 4.6; F, L, N rows).
- **Real pacing:** a fresh save to Level 10, a real hour of messages, real route earnings, the
  jobs the test bot couldn't finish (rows 2.1–2.5; guide session 4).
- **Leaderboards:** Friends and Global tabs after your Creator Hub steps (L-C5).

### Accepted or deferred (no test needed)

The accepted limitations in section 7 of the checklist and N-C7; Welcome Back (deferred until
after Westbridge); the tree line conversion (not worth it unless the phone figures say so).

## Known limitations

- The live shutdown fix is checked against the save library's code, not yet in a real shutdown
  (W4 is that check).
- A player who accepts a job and goes idle holds that house until Roblox's 20-minute idle kick.
- Under Server Authority, Studio's own test tools (auto-walk, scripted movement) can't move the
  character; real input works. This affects testing only, not players.
- The Server Authority engine settings that scripts can't read are documented from Roblox's
  rules, not read directly.

## Next

After your session 8 results: if Server Authority passes without noticeable degradation, Claude
recommends keeping it on in the experience for your final approval, then prepares the streaming
comparison build (W3). Milestone 12 (Westbridge) starts after you approve this closeout, with
W7, the location decision.
