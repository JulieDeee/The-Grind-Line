# Milestone 5A: Running Club, Community and Fitness (technical plan)

Status: **Phases 5A.1 to 5A.5 built and tested in Studio; 5A.6 closeout done, 2026-12-12** (see
the reports at the end). The Running Club route was shortened to 2 minutes at most after 5A.2.
**Studio complete, not fully verified:** the published-game, two-player and phone tests are open,
grouped in [MILESTONE_5A_CLOSEOUT.md](MILESTONE_5A_CLOSEOUT.md). There's no known critical defect,
so Milestone 6 can go ahead (its plan, for review: [MILESTONE_6_PLAN.md](MILESTONE_6_PLAN.md)). The approved rules are in [SOCIAL_ROADMAP.md](SOCIAL_ROADMAP.md).

Milestone 5's Phase 5.5 checks are still open in
[MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md). `checkpoint-upgrades` waits for them.

## Phases

Each phase is tested, documented, saved and committed, then reviewed before the next.

| Phase | What | Roadmap |
|---|---|---|
| 5A.1 ✅ | **Community Events foundation:** the scheduler, the event states, signing in, the server's completion check, rewards given once, saved statistics, calls paused during an event, the Studio trigger. The Running Club is configured on a temporary park-loop route. | S1 |
| 5A.2 ✅ | **Maplewood Running Club:** the real route through Maplewood, checkpoints you can see, the navigation arrow to the next checkpoint, the two joggers leading the run. | S2 |
| 5A.3 ✅ | **Fitness progression and movement speed:** Fitness levels from Fitness XP, and `MovementService` deciding every player's speed in the approved order. | S3 |
| 5A.4 ✅ | **Community phone app (level 3):** the next run's countdown, Fitness, achievements, the reminder setting. | S4 |
| 5A.5 ✅ | **Achievements and rewards:** the seven Running Club achievements, from completed runs only. | S2 |
| 5A.6 ✅ (closeout; your tests open) | **Testing and verification:** two servers, several players, a real phone. Goes into the master checklist. | Checks |

## How the foundation works

### Config (`Config/Events.luau`)

Each community event is one entry. Nothing else in the code names a particular event.

| Field | Meaning | Running Club |
|---|---|---|
| `id`, `displayName` | Saved stats key, shown name | `RunningClub`, "Maplewood Running Club" |
| `kind` | Which activity runs it (an `EventService` plug-in) | `Route` (checkpoints in order) |
| `requires` | Level now; skills and more later | level 3 |
| `schedule` | `period` and `offset`, in real-world (UTC) seconds | every 3,600 s, on the hour |
| `notifyBefore` | Optional reminder | 300 s (at :55) |
| `gatherSeconds` | The gathering | 60 s |
| `durationSeconds` | Time allowed for the activity | 240 s (the run itself is about 2–3 minutes) |
| `completedSeconds` | How long "Completed" shows | 30 s |
| `meetingPoint` | Where to gather, and the circle to stand in | the park fountain, 22 studs across the plaza |
| `minPlayers` | Real players needed | 1 |
| `rewards` | Per verified completion | 100 Fitness XP, 25 player XP |
| `route` | The `Route` activity's checkpoints | temporary: 7 laps of the park loop (replaced in 5A.2) |

**Rewards** can only name `fitnessXp` and `playerXp`. A Lune test refuses cash, stars or skill XP
on any event.

### The schedule (`Util/EventClock.luau`)

This is pure math, the same on every server, with nothing sent between them:
- A run's start is the last multiple of `period` (after `offset`) in real UTC time. Every Roblox
  server has the same clock, so every server starts the run at the same moment.
- **States:**
  - **Upcoming** until the start; the reminder goes out `notifyBefore` seconds ahead;
  - **Gathering** for `gatherSeconds`;
  - **Active** for `durationSeconds`;
  - **Completed** for `completedSeconds`;
  - then Upcoming for the next one.
- Each run has a key, `RunningClub:<start time>`, the same on every server.
- **Screens:** the server sends the absolute times, and each screen counts down with
  `GetServerTimeNow()`.

### EventService (server)

One loop runs every event, 5 times a second. The activity is a plug-in: `Route` today; later
`Attend` (be there for a while: markets, festivals, car meets) or a game.

1. **Reminder:** goes only to players who meet the requirement, aren't on a job or call, and
   haven't turned reminders off (a saved setting, on by default; its switch comes with the
   Community app).
2. **Gathering:** an eligible player standing in the fountain circle is "gathered". Their job
   calls pause, and a call already ringing is declined without penalty. Stepping out undoes both.
   Nobody else is affected.
3. **Start:** everyone gathered is signed in and their "joined" count is saved. It goes ahead with
   one real player (`minPlayers` 1). With nobody there, it just runs its time.
4. **Active:** each runner's position is checked by the server, as described below.
5. **End:** a runner who finished is rewarded. Everyone's calls come back, and nothing is taken
   from anyone.

### Completion checked by the server (`Util/EventRoute.luau`)

- Each checkpoint must be reached in order, within 9 studs (and 12 up or down).
- The time since the last checkpoint can't be shorter than the straight distance at 24 studs/s.
  That's above the fastest Fitness speed (21), and a real route is never shorter than a straight
  line. Teleporting, skipping or repeating a checkpoint never counts.
- Finishing means the last checkpoint before the activity's time runs out.

### Rewards given once

- They're given only in the save update that also records the run's key as the last one rewarded.
- A second award for the same run is refused, both in the server's memory and in the save. Even
  rejoining another server in the same hour can't pay twice.
- 100 Fitness XP goes to a new saved total (`Fitness.XP`, shown as the player's `FitnessXP`
  attribute). Fitness levels and speed come in 5A.3. The 25 player XP is added to the same
  `TotalXP` as job XP, in the reward's own save update, so the XP and the "rewarded" record can't
  be split. If it levels the player up, the reward message says "Level N!".

### Leaving, respawning and disconnecting

Nothing ever costs anything: no cash, stars, XP or streaks.
- **Leave:** a Leave button (or stepping out of the circle while gathering) takes the player out.
  Their calls resume at once. After Leave during the gathering, they stay out until they step out
  of the circle and back in.
- **Wandering off:** a runner more than 150 studs from the route for 20 seconds has left.
- **Respawning:** the run goes on with the new character, from the checkpoint they'd reached.
- **Disconnecting:** the player is dropped from the run, and nothing else changes.

### Job calls (`CallService`)

- **A separate pause, so duty status is kept.** `setPaused(player, reason)` is separate from the
  player's own On duty switch. While paused:
  - no call rings;
  - a call already ringing is declined, at no cost;
  - calling a customer back is refused.
- **After the pause,** the next call comes after the usual short gap. A player who was Off duty is
  still Off duty.
- **Jobs always win:** a player with an accepted call or job can't gather or be signed in, and
  gets no reminder. So an assignment is never interrupted.

### Saved (new fields, filled in for existing saves automatically)

- `Events[eventId]`: `Joined`, `Completed`, `Distance` (studs), `LastJoined`, `LastRewarded` (run
  key).
- `Fitness.XP`.
- `Settings.EventReminders` (on).
- `Settings.RemindersOff` (5A.4): the events whose reminder the player switched off in the
  Community app.
- `Achievements` (5A.5): each one earned, with when (`At`) and whether it was credited on joining
  for past progress (`Backfilled`). Never removed.

No save version change is needed: ProfileStore fills in new fields.

### Phones and performance

- **Server:** one loop for all events, and nothing runs for events nobody is near. Only the
  runners' positions are checked.
- **Screens:**
  - the circle at the fountain and the next checkpoint's ring are drawn only on that player's
    screen, and only while they're relevant;
  - one banner, 44 px tall buttons;
  - no new people: the joggers in 5A.2 are two of the existing 6 pedestrians.

### Studio only

The dev panel gets three buttons:
- **Run Club now:** the gathering starts right away, on this server only;
- **Start run:** skips the rest of the gathering;
- **In 5 min** (5A.2): a run 5 minutes and 5 seconds away, so its reminder comes in 5 seconds.

There's also an `AddXp` dev action (no button), used to test "Level N!". The server ignores all of
them outside Studio. The real schedule carries on after the test run.

## Compatibility review

| System | Effect |
|---|---|
| **Job calls and jobs** | A pause of their own, so duty status is untouched. Jobs can't start during an event, and events can't take a player off a job. |
| **Saves** | New fields only. Nothing in Migrations changes. |
| **Player XP and levels** | Same `ProgressionService.addXp` as jobs. |
| **Pay, stars, skills, inventory** | Not touched. Events can't give them (Lune test). |
| **Equipment and movement speed** | 5A.3: `MovementService` sets every player's speed; the dog walk's pace (Standard 8, Pro leash 9 to 10) is a job restriction Fitness never overrides. |
| **Pedestrians and residents** | 5A.2: the jogger and one other pedestrian are borrowed as pacers, then go back to their routines; still 6 pedestrians. Every drawn body is now in a collision group that touches nothing, so none can block a player. |
| **Phone and HUD** | The phone's Grind Line app shows "Calls paused: Running Club". The event banner sits below the toast, and job cards never show at the same time. 5A.4: the Community app is its own module, like Shopping; the other apps are unchanged. |
| **Navigation** | 5A.4: Get Directions is a third layer under the job's and the run's guides, so it never hides a job's trail, and it stops on arrival or when a job is accepted. |
| **Anti-cheat and the future bicycle** | Limits stay at 24 for walking. Vehicles get limits by movement mode, not a global raise: see "Future bicycle" below. |
| **Dev panel** | Two new buttons, Studio only. 5A.5: four achievement test actions with no buttons, Studio only. |
| **Achievements** | 5A.5: recognition only, so the economy, XP, Fitness and speed are untouched. Checked after each rewarded run, and once on joining. The notice sits under the HUD's top-left column and takes no input, so jobs, navigation and events carry on. |
| **Multiplayer** | Each player has their own sign-in, progress and reward. The run is the same for everyone. |
| **StreamingEnabled** | Off, as decided. The server reads positions, so streaming wouldn't change this later. |

## Not in 5A

No mandatory exercise, fatigue, hunger, Fitness loss, rankings or paid Fitness advantages.

## Phase 5A.1 report (2026-12-12)

**Built:**

| File | What |
|---|---|
| `shared/Config/Events.luau` (new) | The event list. The Running Club is on a temporary route: 7 laps of the park loop, 56 checkpoints. |
| `shared/Util/EventClock.luau` (new) | The real-time schedule and the 4 states. |
| `shared/Util/EventRoute.luau` (new) | The server's checkpoint check. |
| `server/Services/EventService.luau` (new) | The scheduler, gathering, sign-in, activity plug-ins (`Route`), rewards once, stats, the Leave button, respawns and disconnects. |
| `client/Controllers/EventController.luau` (new) | The banner with countdown and Leave, the fountain circle, the next checkpoint's ring, the reminder and reward messages. |
| `CallService`, `Config/Calls` | The event pause (`setPaused`, `isBusy`). |
| `Template`, `PlayerDataService` | The new saved fields; `FitnessXP` and `EventReminders` attributes; the reminder setting. |
| `Net` | `EventUpdate`, `GetEvents`, `EventAction`. |
| `DevService`, `DevPanelController` | The "Run Club now" and "Start run" buttons; Reset clears event stats and Fitness. |
| `PhoneController` | The duty card says calls are paused during an event. |
| `tests/run.luau` | 6 new tests (138 in all). |

**Tested in Studio:** all of the
[master checklist's Part F1](MASTER_TEST_CHECKLIST.md#f1-claude-in-studio-one-player-studio-play-2026-12-12).
Highlights:
- The hourly schedule started a real gathering on the hour.
- A full run was followed through all 56 checkpoints.
- Rewards were exactly +100 Fitness XP and +25 XP, and nothing else changed.
- The speed, skip and height checks refused cheating.
- Respawning kept progress.
- Leaving and wandering off cost nothing.
- Calls paused and came back with the duty choice kept.
- A player on a job was never pulled in.

**Fixed while testing:**
- A tree over the path was taken for the ground at one checkpoint. Only solid ground counts now.
- Leave during the gathering re-signed the player straight away. Now it holds.

**Not yet tested:** in [Part F2](MASTER_TEST_CHECKLIST.md#f2-still-to-test-):
- the reminder at :55 live;
- the "Level N!" message;
- the phone's paused text;
- two players;
- disconnects;
- saves in the published game;
- two servers;
- a real phone.

**Next:** Phase 5A.2, after your review.

## Phase 5A.2 report (2026-12-12)

**The route:** "the Running Club route", 50 checkpoints, about 1,800 studs (504 m on the card). It
replaces the temporary 7 laps of the park loop. It starts and finishes at the fountain and goes:
- **the park:** fountain, the gazebo, down the east side of the park loop, the side path, the
  playground gate;
- **Main Street, north side:** east to Maple Ave, across the **Maple Ave north crosswalk**;
- **the Community Center:** up the east sidewalk of Maple Ave to the forecourt, past the benches,
  down the south walk and the path to Main Street;
- **Main Street shops:** east along the shop fronts to Hartwell Hardware and back;
- **across the shops crosswalk** to the south side;
- **Oak Ln:** west past the houses, across the **Maple Ave south crosswalk**, on to the end of the
  street;
- **the green and Birch Ct:** down the green path, east along Birch Ct's north sidewalk, up Maple
  Ave's west sidewalk;
- **back:** across the **Main Street west crosswalk**, west on the north sidewalk, up the promenade to
  the fountain.

The way round:
- Roads are crossed only on the four painted crosswalks (a Lune test checks each crossing).
- Every checkpoint was checked for lamp posts, sign posts and benches. Three crossings were moved 2
  studs off a post or lamp, and two points were added so the forecourt goes round the benches.
- Oak Ln is the south side of Main Street, and Main Street's only crosswalks are at Maple Ave and the
  shops. So the run goes out to the hardware store and back along the shop fronts, and the north
  sidewalk between the park and Maple Ave is run twice (out and home).

**Timing:**
- The lead jogger runs 14 studs/s and takes about 2 min 8 s.
- A player at walking speed (16) takes about 1 min 52 s.
- The run's time is 4 min 30 s (`durationSeconds` 270, was 240). Someone at half walking speed
  (8 studs/s) still finishes with half a minute to spare.
- Nobody has to keep up with a jogger: completion is the checkpoints, as in 5A.1.
- Wandering off now allows 30 s, up from 20, because of the longer route.

**The two joggers:**
- Maplewood has 6 pedestrians, and only 1 is a jogger at a time. So the run borrows the jogger plus
  one other pedestrian (never a dog walker). It prefers one who is out of sight; otherwise the one
  farthest from every player. That one changes into the other runner's clothes.
- Nobody is added: there are still 6 pedestrians.
- They're borrowed when the gathering opens (only if someone in the server is level 3+). They jog to
  the fountain and wait there facing the gazebo.
- When the run starts, the leader goes first at 14 studs/s and the other 3 s later at 11, at the
  back. They wait a moment at each crosswalk.
- When each finishes (or the run ends), they go back to their routine. The real jogger jogs on. The
  borrowed one walks off the map edge and comes back as themself (shopper, casual walker) in their
  own clothes.
- If nobody signs in, both are let go when the run would start.
- Like every pedestrian, they're drawn on each screen and can't touch players.

**Fixed: residents and pedestrians could block players.** It was found in this testing and was there
before 5A.2. Roblox turns a humanoid's torso collision back on, so a player walking into a standing
resident stopped there. Every drawn body is now in a "Residents" collision group that touches
nothing (made by `ResidentService`, used by `ResidentController`). In the retest the player walked
straight through.

**On screen (`EventController`):**
- **The banner:** a temporary start and finish banner over the promenade, just south of the
  fountain. It has two metal poles on concrete feet and a navy fabric banner with a gold hem: "MAPLEWOOD RUNNING
  CLUB", readable from both sides. It shows from the reminder time until the run is over. Its second
  line changes: "Next run in 4:59 · Level 3+", then "Gather here · starts in 0:39", then "Run in
  progress · Finish here", then "Thanks for running!". It's on each player's screen only and can't
  be bumped into.
- **The gathering:** the countdown banner and the circle at the fountain (from 5A.1).
- **Running:**
  - the HUD shows "🏃 44% · next: Oak Ln · 2:22 left", with Leave and a green progress bar under it;
  - the navigation trail and pin (the same as for jobs) lead to the next checkpoint, named when
    it's a landmark;
  - faint rings mark the two checkpoints after it;
  - a job's guide always comes first.
- **Finishing:** confetti, a summary card ("Run complete! 🎉", +100 Fitness XP +25 XP, "Level N!"
  when it levels you, "Your first group run" or "Group runs: N", the distance) with a 44-px "Nice
  run!" button. The card closes by itself after 12 s.
- **The reminder (optional):** 5 minutes before, for players with reminders on (5A.1). The banner
  also appears then.

**Unchanged rules (all tested again or by Lune):**
- level 3;
- every hour;
- a 60-second gathering;
- at least 1 real player;
- 100 Fitness XP and 25 XP, nothing else;
- no penalties;
- jobs never interrupted;
- duty status restored;
- no rankings, fatigue or paid boosts.

**Changed files:**
- `Config/Events` (the route, `pacers`, `banner`);
- `Util/EventRoute` (`fraction`, `nextLandmark`);
- `Util/EventClock` (a Studio test run can be the next upcoming run);
- `EventService` (pacer hooks, the card's details);
- `PedestrianService` (borrowing, pacing and letting go of runners);
- `EventController`;
- `NavigationController` (`setEventTarget`);
- `ResidentService` and `ResidentController` (the collision group);
- `DevService` and `DevPanelController` ("In 5 min" button, an `AddXp` action for testing);
- `tests/run.luau` (5 new tests, 143 in all).

**Tested in Studio:** see
[Part F3 of the master checklist](MASTER_TEST_CHECKLIST.md#f3-phase-5a2-claude-in-studio-one-player-studio-play-2026-12-12).
That includes the three 5A.1 tests that were still open: the reminder, "Level N!" and the phone's
paused text.

**Not yet tested:** in Part F2:
- two players;
- disconnects;
- saves in the published game;
- two servers;
- a real phone, which now includes the 5A.2 screens.

**Next:** Phase 5A.3, after your review.

## Route shortened to 2 minutes (2026-12-12, after 5A.2)

You said 4 minutes was far too long and set a 2-minute maximum, so the 5A.2 route was cut down:
- Removed: the green and Birch Ct loop, and the out-and-back along the shops to Hartwell Hardware.
- Still on the route: the fountain, the gazebo, the park loop, the playground, the Community Center,
  the Main Street shops (at the shops crosswalk) and Oak Ln, then back across Maple Ave and Main
  Street to the fountain. Roads are still crossed only on the four crosswalks.
- The route is now 36 checkpoints and about 1,050 studs (294 m on the card).
- The run's time limit is now **2:00** (it was 4:30).

| Who | Time round |
|---|---|
| A player at walking speed (16) | about 66 s |
| The lead jogger (14) | about 75 s |
| The back jogger (now 12, was 11) | about 91 s |
| A player at 9 studs/s, well below walking | 116 s, still in time |

In Studio, a test run at exactly walking speed finished in 66 s with every checkpoint counted.

## Phase 5A.3 report (2026-12-12)

**Fitness (`shared/Config/Fitness.luau`, new):**
- It holds the approved table: levels 1 to 10, from 0 Fitness XP at 16 studs/s up to 15,000 at 21.
- The level is always worked out from the saved Fitness XP, never from the number of runs.
- Fitness XP keeps adding up past level 10, but walking speed stays at 21.
- Fitness never goes down: a negative or broken amount adds nothing.
- `Fitness.addTo(data, amount)` adds Fitness XP inside a save update. The Running Club uses it, and
  any later fitness activity can use the same call.
- Run counts and distance are still saved per event, apart from Fitness.
- Saves already have `Fitness.XP` from 5A.1, so nothing needed converting. Earned Fitness XP and
  run stats are kept as they are.
- Each player gets new attributes:
  - `FitnessLevel`;
  - `WalkSpeed` and `WalkSpeedFrom` (Job, Vehicle, Fitness or Default), for the Studio panel and
    later the Community app.

**Movement speed (`server/Services/MovementService.luau` and `shared/Util/Movement.luau`, new):**
- `MovementService` is now the only thing that sets a player's walking speed. It picks the first
  that applies:
  1. an active job's own restriction;
  2. an active vehicle;
  3. Fitness;
  4. 16.
- The dog walk's pace is a job restriction, so Fitness never changes it. Standard stays 8; the Pro
  leash stays 9, 9, 9.5 or 10 by the number of dogs. `EquipmentService` now hands these to
  `MovementService` instead of setting the speed itself.
- Every other job has no restriction, so it gets the player's Fitness speed.
- `setVehicleSpeed` is ready for the bicycle; nothing uses it yet.
- The speed is put on again:
  - on every spawn, and once the avatar has loaded;
  - when a job's restriction starts or ends (finished, quit, cancelled or disconnected);
  - the moment Fitness XP changes, so a new Fitness level is felt at once.
- Events don't change speed at all, so nothing needs restoring after one.

**Anti-cheat:**
- The Running Club's checkpoint check and the grocery delivery check both allow up to 24 studs/s.
  That's above the top Fitness speed of 21, so neither changed.
- A Lune test runs the whole route at 21 and checks every checkpoint counts the moment it's reached.
- Delivery target times still use walking pace, so Fitness makes the tip easier to earn, as
  expected.
- The future bicycle (26) will need these limits raised when it's built. `Groceries.luau` already
  says so.

**On screen:**
- The run's completion card and message now also show "Fitness N! · walk speed X" when the run
  takes you up a Fitness level.
- The full Community app is still for 5A.4, and achievements for 5A.5.

**Studio only:**
- New dev panel buttons:
  - **Fit −** and **Fit +**: one Fitness level down or up;
  - **+100 FXP**: one run's worth of Fitness XP.
- New `SetFitnessXp` and `SetFitnessLevel` actions. Each reports the level, the Fitness XP and the
  speed.

**Not added:** fatigue, hunger, required exercise, Fitness loss, paid boosts or new activities.

**Changed files:**
- new: `Config/Fitness`, `Util/Movement`, `MovementService`;
- the server's service list (`init.server.luau`);
- `PlayerDataService` (the `FitnessLevel` attribute);
- `EquipmentService` (the dog-walk pace goes through `MovementService`);
- `EventService` (`Fitness.addTo`, and Fitness level-ups on the card);
- `EventController`;
- `DevService` and `DevPanelController`;
- `Config/Events` (the 2-minute route);
- `Config/Groceries` (comment only);
- `tests/run.luau` (6 new tests, 149 in all).

**Tested in Studio:** see
[Part F4 of the master checklist](MASTER_TEST_CHECKLIST.md#f4-phase-5a3-claude-in-studio-one-player-2026-12-12).

**Not yet tested:**
- saves keeping Fitness XP after rejoining the published game (Part C);
- two players at different Fitness levels running together (Part B);
- Fitness speed on a real phone (Part D).

**Next:** Phase 5A.4, after your review.

## Future bicycle: anti-cheat by movement mode (decided with 5A.4)

When the bicycle (or any vehicle) is built, the speed limits in the anti-cheat checks must **not**
simply be raised for everyone. Today the Running Club's checkpoint check (`Events.MAX_SPEED`) and
the grocery delivery check (`Groceries.MAX_SPEED`) are both one global 24 studs/s, which is right
while walking is the only way to move (top Fitness speed 21).

Instead, each check should allow the speed of the movement mode the server itself has authorized
for that player at that moment:
- `MovementService` already knows the mode it picked (`WalkSpeedFrom`: Job, Vehicle, Fitness or
  Default). It should also give the checks the matching limit: walking (Fitness or Default) keeps
  24; a vehicle gets its own limit, from that vehicle's configured speed with the same margin;
- an event or job that doesn't allow vehicles (the Running Club is a run) keeps the walking limit
  even while a bicycle is owned, so riding round the route never counts;
- the limit changes only when the server mounts or dismounts the player, never from anything the
  client says.

A global raise would let a walking player teleport-hop at bicycle speed without being caught, so it
stays ruled out.

## Phase 5A.4 report (2026-12-12)

**The Community app (`client/Controllers/CommunityApp.luau`, new):**
- Opens at player Level 3, as approved (`Config/Apps`). Below that it shows "Lv 3" and the
  "unlocks at Level 3" message, like every locked app.
- Same phone, same header, back button and home bar; forest green is the app's own accent (its
  icon, the selected tab, the buttons, the Fitness card).
- Three tabs along the top, each 44 points tall:
  - **Events:** a card per event in `Config/Events`, so another event later is one more entry
    there and one more card, with no redesign;
  - **My Fitness**;
  - **Achievements:** the place for 5A.5.
- Everything scrolls, for small screens.

**Events tab, for the Maplewood Running Club:**
- Its picture: the fountain plaza, from the capture you took in Studio
  (`captures/atmosphere/3_park_fountain_wide.jpg`), cropped to 600 × 300 and uploaded once as a
  game image. That's the only picture the app loads.
- The live status, on the picture: **Upcoming**, **● Gathering** or **● In Progress**. Once a run
  is over it shows Upcoming for the next one.
- The countdown: "Starts in 53:51", "Run starts in 0:45" or "1:23 left". It ticks in place twice a
  second without redrawing the card.
- Meeting point, level ("Level 3 and up · you can join"), how long ("Up to 2 min, after 1 min to
  gather") and the rewards for finishing ("+100 Fitness XP · +25 XP").
- Your own part: at the meeting point, running ("12 of 36 checkpoints") or finished. During a job
  it says the job comes first.
- **Reminder** switch, "5 min before it starts". The server saves it per event
  (`Settings.RemindersOff`), so it stays set between sessions, and the reminder honours it.
- **Get Directions:**
  - the phone goes down and the gold trail leads to the fountain, using the same guide as jobs
    (`NavigationController.setDirections`);
  - it stops by itself on arrival, or with **Stop directions**;
  - a job's trail always comes first; directions pressed during a job show once it's done;
  - the button isn't shown while you're running (the run's own guide leads).
- A quiet line at the bottom says new events will be listed there as they open. No event that
  doesn't exist is shown.

**My Fitness tab:**
- Fitness level ("Level 4 of 10"), total Fitness XP, and a bar from this level's threshold to the
  next one's, with "950 / 1,000 XP to Level 5".
- Walking speed, and how much faster than 16 ("17.5 · +9.4% over 16").
- The next speed and its level ("18 at Level 5").
- Community runs finished, and the distance they covered ("1 · 294 m"), from the saved event
  statistics of every run-type event.
- At Level 10: "MAX", the full Fitness XP still counting up, a full gold bar, "Top speed reached"
  and a "Maximum Fitness level" card.
- On a job with its own pace (a dog walk), a note says you walk at the job's pace until it's done.
- A table of every level's Fitness XP and speed, with yours marked.
- How to earn Fitness XP, from the events that give it.
- It all comes from the server: the `FitnessXP` and `WalkSpeed` attributes and the event views. It
  redraws the moment they change, so a finished run shows straight away.

**Achievements tab:** "Achievements are on their way", and a reusable tile grid
(`Config/Achievements`, empty for now) that 5A.5 fills in. Nothing can be earned yet and there's
nothing to press.

**Server:**
- `EventService`'s view of each event now also carries the player's saved statistics (runs joined,
  finished, distance) and whether their reminder is on. It sends a fresh view when their save
  loads.
- New `EventAction` "Remind" (event id, on or off): only for real events, rate-limited, saved.
- Rewards are unchanged: still once per run, checked and saved in one update.

**Changed files:**
- new: `client/Controllers/CommunityApp`, `shared/Util/Community` (the app's sums, tested in Lune),
  `shared/Config/Achievements` (empty);
- `PhoneController` (draws the app);
- `NavigationController` (directions to a place, after jobs and runs);
- `EventController` (shares its event views);
- `EventService` (statistics and the reminder in the views, the "Remind" action);
- `Config/Events` (each event's picture, emoji and one line about it);
- `Config/Apps` (the forest green icon);
- `Data/Template` (`Settings.RemindersOff`);
- `Net` (comments);
- `tests/run.luau` (6 new tests, 155 in all).

**Not changed:** pay, XP amounts, Fitness thresholds and speeds, reputation, skills, jobs, the
route, the anti-cheat limits, lighting, StreamingEnabled.

**Tested in Studio:** see
[Part F5 of the master checklist](MASTER_TEST_CHECKLIST.md#f5-phase-5a4-claude-in-studio-one-player-2026-12-12).

**Not yet tested:**
- the reminder switch staying set after rejoining the published game (Part C);
- the app on a real phone (Part D);
- two players' apps side by side (Part B).

**Next:** Phase 5A.5, after your review (done below).

## Phase 5A.5 report (2026-12-12)

**One achievement system for the whole game** (`shared/Config/Achievements`, new list;
`shared/Util/AchievementLogic`, new):
- Each achievement has an id (the saved key, never renamed), a name, a description, a category, a
  group, an icon, the emblem on its medal, a rarity and a requirement: a statistic reaching a
  count.
- The seven categories are ready: Career, Business, Fitness, Community, Wealth, Lifestyle and
  Exploration. A future achievement is one more entry in the list, plus a statistic if it needs a
  new one. Only the seven Running Club achievements exist for now:

| Achievement | Finished runs | Medal |
|---|---|---|
| First Steps | 1 | Bronze |
| Neighborhood Runner | 5 | Bronze |
| Dedicated Runner | 15 | Silver |
| Maplewood Athlete | 30 | Silver |
| Running Club Champion | 50 | Gold |
| Maplewood Legend | 100 | Gold |
| Elite Athlete | 150 | Purple and platinum |

- **What counts:** the `RunningClubRuns` statistic reads only the Running Club's
  server-confirmed finished runs (`Events.RunningClub.Completed`, which goes up once per run when
  it's rewarded). Fitness XP, the Fitness level, player XP, runs joined and any other event never
  count. A future fitness activity keeps its own record and gets its own statistic, so it can't be
  taken for a Running Club run.
- **Rewards:** recognition only. Each achievement has an empty `rewards` slot, ready for
  cosmetic items and player titles later; nothing reads it yet. No cash, XP, Fitness XP, stars,
  skill XP, Robux or speed.

**Server (`AchievementService`, new):**
- After each confirmed Running Club completion, `EventService` asks it to check the player. A
  newly reached achievement is saved with its time and announced.
- On joining, it checks once for what the player did before achievements existed (or before a
  crash). Those are saved marked as past progress and announced in **one** quiet card, never one
  each.
- An achievement is unlocked at most once: the check skips owned ones inside the same save update.
  Once earned, it's never removed and its first time never changes.
- The client gets a copy of what's owned and the statistics (`AchievementUpdate`,
  `GetAchievements`), never the save itself.

**On screen:**
- **Medals** (`client/Controllers/Medal`, new): drawn from a few frames, a metal gradient, a rim
  and a ribbon, with the count struck on the face. No images are uploaded. Bronze, silver and gold
  medals have green, blue and red ribbons; the elite medal is platinum with a purple rim, ribbon
  and star. Locked medals are grey with a small lock.
- **The notice** (`client/Controllers/AchievementController`, new):
  - a small card with the medal, "ACHIEVEMENT UNLOCKED", the name, and the medal and group, for
    4.5 seconds, with a quiet chime;
  - it sits under the HUD's cash, level and stars, so it never covers the job card, the
    navigation, an event's banner or the run's own card;
  - it takes no input; several at once wait their turn;
  - past progress gets one card and no sound.
- **The chime:** "W18_Quest_Complete_Chime" from the Creator Store (asset 79679432766240, 1.15 s,
  played at volume 0.35). It's one line in `Config/Sounds`, easy to swap.
- **The Community app's Achievements tab** replaces the placeholder:
  - the collection card: "N of 7 unlocked", the seven medals in a row, a completion bar, "N%
    complete" (100% only when all are earned) and the next goal ("Next: Dedicated Runner · 3 more
    runs");
  - under "Fitness · Running Club (N/7)", every achievement, earned or not, with its medal,
    rarity, requirement ("SILVER · 15 RUNS"), name and description;
  - earned ones show "✓ Earned Dec 12, 2026" (and "past progress" when credited on joining);
  - locked ones stay visible as goals, with a progress bar and "3 / 5 runs · 2 to go";
  - it redraws the moment the server sends a change.

**Saved:** `Achievements` (new, empty for new players): id → `At` (when) and `Backfilled` (credited
on joining).

**Studio only:** dev actions `SetRuns` (the saved run count, no check, like an old save),
`AddRun` (one more finished run, then the normal check), `JoinCheck` and `ClearAchievements`. "Reset
my data" now clears achievements too. None of them works outside Studio.

**Changed files:**
- new: `shared/Util/AchievementLogic`, `server/Services/AchievementService`,
  `client/Controllers/AchievementController`, `client/Controllers/Medal`;
- `Config/Achievements` (the system and the seven achievements);
- `CommunityApp` (the Achievements tab);
- `EventService` (the check after a confirmed run; `devResend` for Studio tests);
- `DevService` (the Studio actions);
- `Data/Template` (`Achievements`);
- `Net` (`AchievementUpdate`, `GetAchievements`);
- `Config/Sounds` (the chime);
- the server and client start-up lists;
- `tests/run.luau` (7 new tests, 162 in all).

**Not changed:** the Running Club's rewards, pay, XP, Fitness thresholds and speeds, reputation,
skills, jobs, the route, the anti-cheat limits, lighting, StreamingEnabled.

**Tested in Studio:** see
[Part F6 of the master checklist](MASTER_TEST_CHECKLIST.md#f6-phase-5a5-claude-in-studio-one-player-2026-12-12).

**Not yet tested:**
- achievements and their dates kept after rejoining the published game (Part C);
- past runs credited once in the published game (Part C);
- each player's achievements kept to themselves with two players (Part B);
- the notice and the tab on a real phone (Part D).

**Next:** Phase 5A.6, after your review.

## Phase 5A.6 report (2026-12-12)

The closeout, the sorted open tests and your four test sessions are in
[MILESTONE_5A_CLOSEOUT.md](MILESTONE_5A_CLOSEOUT.md).

**Changed in code:**
- `GetEvents` and `GetAchievements` are now rate-limited (3 quick calls, like `GetInventory`).
- They only read, so nothing could be cheated, but a client could make the server rebuild the
  answer without limit.
- Checked in Studio Play.

**Checked, not changed:**
- every remote's validation;
- Rojo (all 108 scripts match Studio);
- no leftover test scripts;
- 162 Lune tests passing;
- stylua clean, and selene with one old warning;
- every phone app opens;
- server capacity: about 36 players fit today's jobs, against a Max Players of 60. Your setting,
  not changed.

**Next:** your review of [MILESTONE_6_PLAN.md](MILESTONE_6_PLAN.md). Nothing in Milestone 6 is
built yet.
