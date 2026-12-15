# Security review (Milestone 10.5, 2026-12-13)

This review covers what the Milestone 10 approval asked for (section 8):
- document the speed-hack weakness;
- plan server-authoritative movement validation **before Westbridge development starts**, without
  flagging bicycles, Fitness speed or future vehicles;
- keep money and progression server-authoritative;
- review duplicate rewards, repeated event claims, retention-bonus abuse and other exploits;
- keep financial information private.

Nothing in this review changes gameplay. Movement validation is a **Milestone 11** item. It needs
your approval first, because the recommended route turns on StreamingEnabled (see below).

## 1. What is already safe (server-authoritative)

| Area | How it's protected | Where |
|---|---|---|
| Cash, XP, skill XP, Fitness XP, stars | Only the server changes them, inside one save update. The client only asks. | EconomyService, JobService, ProfessionalService, PlayerDataService |
| Paying for a job | The job is removed from the active list before payment, so it can finish only once. | JobService (`jobs[player] = nil`) |
| Faking work | Every spot is checked on the server for reach, rate and a minimum time. | JobService |
| Delivery tips for speed | Each leg has a minimum time at the fastest allowed vehicle's speed limit. | JobService (`legMin`, `fastestFor`) |
| Buying | The level, the cash and whether you already own it are checked on the server. Owned items can't be bought twice. | InventoryService (checked again in 10.4: the weekly gift said "You already own this") |
| Developer actions | Connected only in Studio (`RunService:IsStudio()`), and checked again on every call. | DevService |
| Money across servers | ProfileStore session locking: one server holds a save at a time. | PlayerDataService |
| Remote spam | Rate limiters on client requests. | Util/RateLimiter |
| Leaderboards | No rewards for placement, and weekly writes only go up. Earnings are shown only if you opt in. Bank balances are never shown. | LeaderboardService, PublicProfile (a test checks every key a profile can carry) |

## 2. Duplicate rewards and repeated claims (reviewed)

| Reward | Guard | Result |
|---|---|---|
| Job pay, XP and tips | One finish per job; the job is removed first. | ✅ |
| Achievements | Each is stored once in the save and checked against what's already earned. | ✅ |
| Community events | Rewarded once per player per run (`rs.rewarded[uid]`), and the save remembers the last rewarded run (`LastRewarded == rs.key`), so rejoining can't claim it again. | ✅ |
| Training course progress | Counts finished, paid jobs only. Courses are free and give no cash. | ✅ |
| Featured Skill of the Day (10.3) | +25% skill XP only on a finished, paid assignment in that skill. No cash and no regular XP. Taking only featured calls isn't more profitable (tested). | ✅ |
| Weekly Goals (10.4) | Counted only from server-confirmed events. Each job counts at most once per goal (the job's own key), so a featured job that also counts for a course can't count twice. Finishing the week, adding it to Weeks and giving the gift happen in **one** save change, once a week. The gift is an item already in the shop, never cash or XP. | ✅ Tested in Lune and in Studio |
| Welcome Back (not built) | The proposal avoids rewarding deliberate absence: the same bonus for any absence of 3 days or more, at most once in 7 days, regular XP only, and not counted on leaderboards. | Deferred until after Westbridge (2026-12-13) |
| Preferred Work (2026-12-13) | Only chooses among calls every rule already allows; changing it is free and touches no cash, XP or stars; only a real skill id or "Any" is saved. | ✅ Tested in Lune |
| Movement: Server Authority (Milestone 11, 2026-12-13) | **Turned off 2026-12-15 (your approval, bug B2):** it turned connection slow-downs into pull-backs. Section 3's weakness applies again: a modified client can move faster or teleport between jobs. Deliveries, the Running Club, job minimum times, per-spot rates and reach keep their own server checks. | ⚠️ Off (your decision, 2026-12-15). Section 4's simpler server-side validation is a **pre-launch requirement**, due before higher-value commercial contracts; not built |
| Quit-and-redial loops | Repeated quits cost stars and lengthen the wait for the next call. | ✅ |
| Call cherry-picking | Not profitable today. Course focus and the featured skill are tested to keep it that way. | ✅ |

## 3. The speed-hack weakness

**What it is.** Roblox gives each player's own computer control of their character's movement
("network ownership"). The server sets the right walking speed (MovementService: a job's pace, then
a vehicle, then Fitness, then 16), but a modified client can move faster than that speed, or
teleport, and the server accepts the new position.

**What it can and can't do today**

| A cheater could | Limited by | Impact |
|---|---|---|
| Get to job sites faster, so finish more jobs an hour | Nothing; travel between jobs isn't timed | Medium: more cash an hour, and more jobs on the weekly Community Board |
| Win delivery speed tips | Each leg's minimum time at the fastest allowed speed | Low |
| Finish a job's spots faster | Per-spot rate and the job's minimum time | Low |
| Finish an event route instantly | Running Club checkpoints check speed (`Events.MAX_SPEED`) | Low |
| Teleport onto spots | Reach is checked against the server's position, which the cheater controls | Low, given the rate and minimum-time checks |
| Take money, items or XP from others | Nothing to take: no trading, gifting or shared balances | None |

Westbridge makes this matter more: vehicles, longer commercial routes and business income all
reward speed.

## 4. Plan: server-authoritative movement (Milestone 11, before Westbridge)

**Recommended: Roblox's Server Authority** (`Workspace.AuthorityMode = Server`). The server runs
the characters, and each client predicts its own inputs so movement still feels instant. Speed and
fly hacks are blocked for default characters by the engine itself, with no custom anti-cheat.
Roblox now recommends this over hand-written server-side speed and teleport checks.

- **It doesn't flag bicycles, Fitness or future vehicles.** The speed comes from the server's own
  `Humanoid.WalkSpeed`, which MovementService already sets for jobs, vehicles and Fitness. The
  server simply applies that speed: no thresholds to tune and no false alarms. A car or van later
  is a server-run vehicle in the same way.
- **What it needs (decisions for you):**
  1. **StreamingEnabled must be on.** Setting AuthorityMode to Server turns it on. It was deferred
     in Phase 7.6 and needs your approval; the roadmap's pre-Westbridge performance baseline
     already plans to evaluate streaming, so the two belong together.
  2. **Four other Workspace settings** change with it: NextGenerationReplication,
     PlayerScriptsUseInputActionSystem, deferred signals and fixed simulation. Deferred signals
     change when events fire, so every system needs a full regression pass (the test checklist
     covers this).
  3. **You set AuthorityMode in Studio's Properties panel.** Scripts can't set all of its
     prerequisites.
  4. **Client code that moves the character** (the bicycle's ride, the dog walk's pace, seats)
     has to work under prediction. It's checked system by system.
- **Fallback, if Server Authority doesn't fit:** server checks on each character's movement every
  second. Any distance over the allowed speed (MovementService's current speed plus a margin, like
  `Vehicles.limit`) is moved back. Teleports onto job spots are rejected. This is more code, needs
  tuning, and is the approach Roblox now recommends replacing, so it's the second choice.
- **Order:**
  1. the performance baseline with StreamingEnabled tested (already required before Westbridge);
  2. Server Authority in a copy of the place, with the full checklist run;
  3. your approval;
  4. switch it on in the real place.

**Milestone 11** (Maplewood readiness, performance, security and testing) is where this belongs.
Nothing is changed in Milestone 10.

### Decision, 2026-12-15: Server Authority off; simpler movement validation required before launch

- **Server Authority is off** (your decision). On phones it turned short connection slow-downs into pull-backs (bug B2), and smooth, responsive play comes first.
- **Pre-launch security requirement (Confirmed):** the simpler server-side movement validation above (the fallback).
  - It must be in place **before higher-value commercial contracts** are introduced (Westbridge's recurring commercial contracts, Level 19 on the roadmap), and in any case before the public launch.
  - **What it checks:** each character's movement every second or so against the speed MovementService allows (job pace, vehicle, Fitness), with a generous margin. It also catches jumps the game didn't make (not a Ride, a respawn or a game teleport). Clear cheats are moved back, and a job spot reached by a refused move doesn't count.
  - **What it must never do:** act on an honest player catching up after a connection slow-down. The margins are tuned from real phone logs, the way the B2 recorder measured them: in run C1 the server was 14 studs behind at worst during a 334 ms spike.
  - It's tested on phones on mobile data, the same way as B2, before it goes live.

## 5. Keeping financial information private (checked)

- Bank balances are never public, and there's a test for that: the public profile allowlist
  (`social 8`).
- Earnings appear on a profile only with Settings → Show earnings.
- Analytics (10.1) sends amounts to Roblox's own Analytics dashboard only, never to other players.
  It's off in Studio unless `MetricsDebug` is set.
- The Weekly Goals emblem shows only the weeks completed, like achievements.
- The economic framework keeps business balances private (`Economy.BUSINESS_ACCOUNT.public =
  false`, tested).

## 6. Watch list for later milestones

- **Trading or gifting** (not planned): if ever added, it needs session-locked two-sided save
  changes and Roblox's paid-item trading rules.
- **Robux purchases** (see [ROBUX_FRAMEWORK.md](ROBUX_FRAMEWORK.md)): `ProcessReceipt` must grant
  each purchase once, by receipt id, inside the save.
- **Business income and employees** (Westbridge): already capped in the framework. Employees are
  paid a share of each job they finish, and owner income is capped by the work available (tested).
  No offline income until you approve it.
- **Player-written text** (business names, signs): it must go through TextService filtering on the
  server, at most once a minute.
