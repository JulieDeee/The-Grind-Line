# Social gameplay roadmap

Added 2026-12-11. Community activities that players can join together, starting with the Maplewood
Running Club and a permanent Fitness skill. **Planned only. Not built until Milestone 4 is complete,
and not during Milestone 5.** Each stage is planned in detail and approved before it is built.

No earlier Running Club text was found in the repository or in session notes. The rules below come
from your two requests of 2026-12-11. If an older version had more (participation rules,
achievements, fitness XP, NPC roles, development requirements), add them here and they take
priority.

## Stages

| # | Stage | What it adds |
|---|---|---|
| S1 | **Event scheduler** | One shared clock for every community activity, each on its own schedule. |
| S2 | **Maplewood Running Club** | An hourly group run from the park fountain, with NPC joggers. |
| S3 | **Fitness** | A permanent skill from completed activities that slowly raises normal walking speed. |
| S4 | **More activities** | Gym workouts, cycling, swimming and others, each on the scheduler and each adding Fitness. |

Proposed timing: after Milestone 6 (the bicycle). The bicycle, dog walks and Fitness all set how
fast a player moves, and that rule (see "Movement speed" below) is easiest to build once the bicycle
exists.

## S1: Event scheduler

- **Built for many activities from the start.** Each activity is one entry in a new
  `Config/Events.luau`:
  - `id`, `displayName` and `unlockLevel`;
  - `period` (seconds between starts) and `offset` (where in the period it starts);
  - `notifyBefore`, `gatherSeconds` and `durationSeconds`;
  - `meetingPoint`.

  Activities don't share or block each other's times.
- **The same time on every server, with nothing sent between servers.** Each start time comes from
  real clock time (UTC), which every Roblox server shares: the next start is the next multiple of
  `period` after `offset`. Every server works it out on its own and gets the same answer. Players'
  screens count down with `Workspace:GetServerTimeNow()`.
- **Phases:** Upcoming (reminder sent) → Gathering (meet up) → Active → Finished, then back to
  Upcoming.
- **Reminders:** an optional phone notification `notifyBefore` seconds ahead, only to players at or
  above the unlock level. A phone setting turns event reminders on or off (proposed: on by default,
  one switch per activity later).
- **A service:** `EventService` (server) runs the phases and tells activity modules when to start.
  Activities plug in with `onGather`, `onStart` and `onFinish`, so a new activity needs no change to
  the scheduler.

## S2: Maplewood Running Club

- **Unlock:** level 4.
- **Schedule:** once every hour, at the same minute on every server.
- **Reminder:** an optional phone notification 5 minutes before.
- **Gathering:** 60 seconds at the park fountain. Players who arrive in time are signed in, and a
  marker shows where to stand.
- **The run:** about 2–3 minutes along a set loop through Maplewood (park paths, Maple Ave and Main
  Street sidewalks), using the crosswalks. It's a group run, not a race: no places, no winner. The
  pack keeps a steady pace that every player can hold at the base walking speed.
- **Taking part:** optional, always.
  - **Finishing:** a player finishes by staying with the pack (within a set distance of the pace
    leader) for most of the route.
  - **Leaving:** a player can leave at any time with no penalty.
  - **Jobs:** you can't run while on a job; take a job afterwards. Calls don't ring during the run.
- **Missing it:** no penalty of any kind. No streaks to lose, no decay, nothing mandatory.
- **NPC runners:**
  - **Who:** the existing NPC joggers from the pedestrian library run with the club, with the same
    bodies and running animation (`Pedestrians.RUN_SPEED` 9–11).
  - **How many:** to keep Maplewood quiet, the club's runners count within the district's 6
    pedestrians. Walkers who are out step aside, and come back after the run.
  - **Where they run:** NPC runners keep to the route and never block the player.
- **Rewards:**
  - one completed run (Fitness, below);
  - achievements;
  - no cash.

  Whether runs also give some player XP is for you to decide (proposed: a small amount, like the
  smallest job).
- **Achievements (proposal):**
  - First Stride: 1 run.
  - Regular: 10 runs.
  - Club Member: 25 runs.
  - Marathoner: 50 runs.
  - Century: 100 runs.

  They're shown in the phone, saved, and never lost.

## S3: Fitness

- **A skill of its own:** separate from player level, player XP and the professional skills.
  - **Saved:** kept in the player's save.
  - **Earned:** only from activities the server confirmed the player completed.
  - **Never lost:** no decay and no penalty for missing events.
- **Measured in completed activities.** One completed group run counts as 1. Later activities
  (gym, cycling, swimming) each add their own amount to the same total.
- **Normal walking speed by total:**

  | Completed runs | 0 | 1 | 5 | 10 | 20 | 35 | 50 | 75 | 100 | 150 |
  |---|---|---|---|---|---|---|---|---|---|---|
  | Walking speed | 16 | 16.5 | 17 | 17.5 | 18 | 18.5 | 19 | 19.5 | 20 | 21 |

- **Movement speed** (one rule, owned by the server).
  - **Who sets it:** a player's speed is decided by the server in one place.
  - **Which speed wins:** the first that applies, in this order:
    1. a job's own speed (a dog walk's speed, or any future job limit);
    2. a vehicle's speed (the bicycle);
    3. the Fitness speed;
    4. the base speed (16).

  Fitness never overrides a job's speed, the bicycle or dog walking.
- **Server-checked.** The server counts the runs and sets the speed. The player's screen only
  shows them. The jobs' server rate checks must allow for the fastest Fitness speed (21). Example:
  the mower check allows 25 cells a second, and at speed 21 with the wide-deck mower that becomes
  about 26, so the mower's limit rises with the upgrade.
- **Groceries:** delivery times stay measured at the base speed (16), so fitter players finish with
  time to spare and are never pushed harder.

## S4: Future activities

Gym workouts, cycling and swimming, each:

- a scheduler entry with its own times;
- a module that plugs into `EventService`;
- its own way of showing completion;
- its own amount of Fitness added to the same total.

## Building order and checks

1. Build S1, S2 and S3 in that order, each tested in Studio before the next.
2. Tests:
   - the start time works out the same for any clock time;
   - the Fitness table and speed order;
   - no reward without a confirmed finish;
   - rewards can't be claimed twice;
   - missing a run changes nothing.
3. Multiplayer: two servers show the same countdown, and several players run together.
4. Phone: the reminder, the countdown and the run on a real phone.
