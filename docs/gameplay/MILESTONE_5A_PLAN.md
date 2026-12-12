# Milestone 5A: Running Club, Community and Fitness (technical plan)

Status: **Phase 5A.1 built and tested in Studio, 2026-12-12** (see the report at the end).
Phases 5A.2 to 5A.6 wait for your review. The approved rules are in [SOCIAL_ROADMAP.md](SOCIAL_ROADMAP.md).

Milestone 5's Phase 5.5 checks are still open in
[MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md). `checkpoint-upgrades` waits for them.

## Phases

Each phase is tested, documented, saved and committed, then reviewed before the next.

| Phase | What | Roadmap |
|---|---|---|
| 5A.1 ✅ | **Community Events foundation:** the scheduler, the event states, signing in, the server's completion check, rewards given once, saved statistics, calls paused during an event, the Studio trigger. The Running Club is configured on a temporary park-loop route. | S1 |
| 5A.2 | **Maplewood Running Club:** the real route through Maplewood, checkpoints you can see, the navigation arrow to the next checkpoint, the two joggers leading the run. | S2 |
| 5A.3 | **Fitness progression and movement speed:** Fitness levels from Fitness XP, and `MovementService` deciding every player's speed in the approved order. | S3 |
| 5A.4 | **Community phone app (level 3):** the next run's countdown, Fitness, achievements, the reminder setting. | S4 |
| 5A.5 | **Achievements and rewards:** the seven Running Club achievements, from completed runs only. | S2 |
| 5A.6 | **Testing and verification:** two servers, several players, a real phone. Goes into the master checklist. | Checks |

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

The dev panel gets two buttons:
- **Run Club now:** the gathering starts right away, on this server only;
- **Start run:** skips the rest of the gathering.

The server ignores both outside Studio. The real schedule carries on after the test run.

## Compatibility review

| System | Effect |
|---|---|
| **Job calls and jobs** | A pause of their own, so duty status is untouched. Jobs can't start during an event, and events can't take a player off a job. |
| **Saves** | New fields only. Nothing in Migrations changes. |
| **Player XP and levels** | Same `ProgressionService.addXp` as jobs. |
| **Pay, stars, skills, inventory** | Not touched. Events can't give them (Lune test). |
| **Equipment and movement speed** | Unchanged in 5A.1. 5A.3 brings `MovementService`, which takes over the dog-walk speed from `EquipmentService`. |
| **Pedestrians and residents** | No change in 5A.1. In 5A.2 two joggers borrow their roles during a run. |
| **Phone and HUD** | The phone's Grind Line app shows "Calls paused: Running Club". The event banner sits below the toast, and job cards never show at the same time. |
| **Dev panel** | Two new buttons, Studio only. |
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
