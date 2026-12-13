# Social gameplay roadmap

Added 2026-12-11, updated the same day with your approved rules. Community activities players
join together, starting with the Maplewood Running Club and a permanent Fitness skill.

**Approved 2026-12-11:**
- the run on the hour, with an optional reminder at :55;
- the two existing ambient joggers;
- checkpoint completion checked by the server;
- the movement-speed order;
- the rewards;
- Fitness levels by Fitness XP;
- achievements by completed runs.

**When:** Milestone 5A, right after Milestone 5 (shopping and equipment) and before Milestone 6
(the Garage and the bicycle). Running is the first way a player gets faster; the bicycle is the next
step. **Before 5A starts,** a technical plan for the Running Club, the Community app, Fitness and the
movement-speed system is presented for approval.

## Stages

| # | Stage | Milestone | What it adds |
|---|---|---|---|
| S1 | **Event scheduler** | 5A | One shared clock for every community activity, each on its own schedule. |
| S2 | **Maplewood Running Club** | 5A | An hourly group run from the park fountain, with the two NPC joggers. |
| S3 | **Fitness and movement speed** | 5A | A permanent skill from completed runs that raises normal walking speed, and one server system that decides every player's speed. |
| S4 | **Community app** | 5A | Running progress, Fitness level, current speed, achievements and upcoming events. Unlocks at level 3. |
| S5 | **More activities** | 8 | Cycling clubs, gym workouts, swimming, marathons, tennis, community gatherings, festivals, farmers markets and car meets. Not built yet. |

## S1: Event scheduler

- **Built for many activities.** Each activity is one entry in a new `Config/Events.luau`:
  - `id`, `displayName` and `requires` (level now; more later);
  - `period` (seconds between starts) and `offset` (where in the period it starts);
  - `notifyBefore`, `gatherSeconds` and `durationSeconds`;
  - `meetingPoint`.

  Activities have independent schedules and don't block each other.
- **The same time on every server, with nothing sent between servers.** Start times come from real
  clock time (UTC), which every Roblox server shares: the next start is the next multiple of
  `period` after `offset`. Players' screens count down with `Workspace:GetServerTimeNow()`.
- **Phases:** Upcoming (reminder) → Gathering → Active → Finished, then Upcoming again.
- **Reminders:** an optional phone notification `notifyBefore` seconds ahead, only to players who
  meet the requirements and are **not on a job**. A Community app setting turns them off.
- **`EventService` (server)** runs the phases. An activity plugs in with `onGather`, `onStart` and
  `onFinish`, so new activities need no change to the scheduler.

## S2: Maplewood Running Club

- **Unlock:** level 3, with the Community app.
- **Schedule:** once every real-world hour, on the hour, the same on every server (approved).
- **Reminder:** optional, at :55 (approved).
- **Gathering:** 60 seconds at the Maplewood Park fountain. A ring marks where to stand. Players
  inside it when the run starts are signed in.
- **The run:**
  - about 2–3 minutes on a set route through Maplewood (park paths, Maple Ave and Main Street
    sidewalks, using the crosswalks);
  - visible checkpoints along the route, and the existing navigation arrow pointing to the next
    one;
  - players run their own characters;
  - a group run, not a race: no places, no winner, no timer to beat;
  - the two existing NPC joggers lead at a steady pace every player can hold at base speed. They
    come from the 6 pedestrians, so the number of people doesn't grow. They step out of their
    normal routine for the run and go back to it after.
  - it goes ahead with just one real player.
- **Taking part:**
  - no entry fee, and always optional;
  - leaving, declining or missing a run costs nothing: no streaks, no decay, no penalty;
  - while a player is running, job calls pause, and they come back when the run ends or the player
    leaves it;
  - a player on a job gets no reminder and can't sign in, so a job is never interrupted.
- **Finishing:** reaching every checkpoint in order before the run ends. The server checks each one
  (position, order, and a time no faster than the fastest possible speed), so skipping, teleporting
  or repeating a checkpoint doesn't count. One completion per player per run.
- **Rewards for each completed run (approved 2026-12-11):**
  - **100 Fitness XP;**
  - **25 player XP;**
  - one completed run, which counts toward the Running Club achievements;
  - the distance run, saved.

  No money, no reputation stars and no professional skill XP.

### Achievements

Based only on **completed group runs**, never on Fitness XP. So Fitness XP from future gym,
swimming or cycling activities never awards a Running Club achievement.

| Completed runs | Achievement |
|---:|---|
| 1 | First Steps |
| 5 | Neighborhood Runner |
| 15 | Dedicated Runner |
| 30 | Maplewood Athlete |
| 50 | Running Club Champion |
| 100 | Maplewood Legend |
| 150 | Elite Athlete |

Saved, shown in the Community app, and never lost.

**Career (Milestone 7.5, 2026-12-12).** One career achievement, **Maplewood Professional**
(🎓, gold), is earned at level 10 and saved with the time it was earned. It gives no reward.
It's announced on the level 10 milestone card rather than with its own toast, so there's one
celebration. Players already at level 10 earn it on their next visit. No other career
achievements exist.

## S3: Fitness and movement speed

- **A personal skill of its own,** separate from player level, player XP and the professional
  skills.
- **Saved:** Fitness XP, completed runs and distance run.
- **Earned only** from activities the server confirmed the player completed.
- **Never lost:** no decay, nothing mandatory, no hunger, fatigue or recovery time, and no
  purchasable permanent boosts.
- **The level comes from total Fitness XP** (approved 2026-12-11). Each activity adds its own
  amount: a group run adds 100. Later, gym, swimming, cycling and other activities add theirs to
  the same total.

| Fitness level | Fitness XP | Group runs, if only running | Walking speed |
|---:|---:|---:|---:|
| 1 | 0 | 0 | 16 |
| 2 | 100 | 1 | 16.5 |
| 3 | 500 | 5 | 17 |
| 4 | 1,000 | 10 | 17.5 |
| 5 | 2,000 | 20 | 18 |
| 6 | 3,500 | 35 | 18.5 |
| 7 | 5,000 | 50 | 19 |
| 8 | 7,500 | 75 | 19.5 |
| 9 | 10,000 | 100 | 20 |
| 10 | 15,000 | 150 | 21 |

### Movement speed (one server system)

- **`MovementService` (server)** is the only code that sets a player's walking speed. Each system
  asks it for a speed under its own name (job, vehicle, fitness, event), and it picks one, in this
  order:
  1. a job's own speed (a dog walk, or any future job limit);
  2. a vehicle's speed (the bicycle, from Milestone 6);
  3. the Fitness speed;
  4. the base speed (16).
- **Fitness never overrides** a job's speed, dog walking or a vehicle.
- **Server checks:** the jobs' rate checks allow for the fastest Fitness speed (21), with the
  equipment upgrades from Milestone 5.
- **Grocery delivery** times stay measured at the base speed (16), so fitter players have time to
  spare.

## S4: Community app (level 3)

- **Running Club:** the next run's countdown, where to meet, and a button to point the navigation
  arrow at the fountain.
- **Fitness:** level, completed runs, distance, current walking speed, and the next level's speed.
- **Achievements:** earned and still to earn.
- **Reminders:** on/off.
- **Later:** every activity on the scheduler appears here.

## S5: Future activities (not built)

Cycling clubs, gym workouts, swimming, marathons, tennis, community gatherings, festivals, farmers
markets and car meets. Each one is:

- a scheduler entry with its own times;
- a module that plugs into `EventService`;
- its own way of confirming completion;
- if it's exercise, its own amount of Fitness XP.

## Checks for 5A

- The start time works out the same for any clock time.
- The Fitness XP thresholds, the speed table and the speed order.
- A completed run gives exactly 100 Fitness XP and 25 player XP, with no cash, stars or skill XP.
- Achievements count completed runs only: Fitness XP added any other way awards none.
- No reward without a confirmed finish; a run can't be rewarded twice; skipped or repeated
  checkpoints don't count.
- Missing, declining or leaving a run changes nothing.
- No reminders or sign-in while on a job; calls pause during a run and come back after.
- Two servers show the same countdown; several players run together.
- The pedestrian count stays at 6.
- A real phone: the reminder, the countdown and the run.
