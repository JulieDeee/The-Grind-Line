# Bug: being pulled the opposite way while moving (2026-12-14) — potential B2 blocker

**Status: under investigation. Nothing has been changed.** Server Authority and the approved engine settings stay as they are until the cause is confirmed.

## Your report

| | |
|---|---|
| Device | Samsung Galaxy S21, on mobile data |
| Build | Version 513, which is the version 509 build |
| Where | A Threads three-stop delivery route on the bike. Then **also on foot**, running towards Oak Lane and the market |
| What | The screen repeatedly pulled you in the opposite direction from where you were trying to go |

## What was checked in the code

| Suspect | Finding |
|---|---|
| Game code moving or turning characters | **None.** No script sets a player's position or facing while they move. The one exception is the career desk, which isn't involved. There is no custom speed or teleport check that pulls players back: the speed limit in MovementService is never enforced by our code. |
| The camera | **Not touched** while walking or riding. Only the shop fitting views move it. |
| Touch controls | The game uses Roblox's standard controls and has no input code of its own. |
| The bike | It touches nothing and weighs nothing. The rider's lean is cosmetic, on their own screen only. Since you also felt it on foot, the bike isn't the cause. |
| The yellow trail | Only draws dots and never moves the player. |
| Objects only the phone has (residents, walkers, traffic, dogs, the trail) | **None of them can block a player.** The residents have solid parts on the phone only, but their collision group never collides with players, on either the phone or the server. |

## What was measured in Studio (one player)

**How:**
- Running and riding with keyboard input (Studio's own input, the same path as real controls).
- With no lag, then Roblox's built-in network presets: **4G/LTE** (about 50 ms each way, jitter, 0.5% packet loss) and **Bad Connection (3G)** (about 150–180 ms each way, heavy jitter).
- Counted on every frame: **snaps** (the character jumping further than it can move: Server Authority correcting the phone) and frames where it **moved against the controls**.

| Test | Snaps | Moved against the controls |
|---|---|---|
| Running, no lag | 1 tiny (0.55 studs) | 0 |
| Running, 4G (2 runs) | 0 | 0 |
| Running, 3G (5 runs) | 0–5 per run, up to 1.6 studs | 0–4 frames per run |
| Bike, 3G (3 runs) | 0–2 per run, up to 0.7 studs | 1–2 frames per run |
| Bike with the camera turning (60°/s): no lag / 4G / 3G | 1 / 2 / 4, all under 1 stud | 0 / 1 / 2 (off course: 8 / 7 / 18 frames) |

**The Threads route itself, at 4G** (riding to the counter, collecting, loading the bike, riding to stop 1 at 18 Oak Ln):
- Open riding: a few small snaps (under 0.6 studs).
- At 18 Oak Ln the rider hit the picket fence beside the front-walk opening at bike speed. That produced **7 snaps up to 5.2 studs** and 7 frames against the controls in about 3 seconds: the clearest pull-back seen.
- Pushing slowly against the same fence with no lag: no snaps.
- Riding up the front walk and steps with no lag: 4 snaps.

## What this means so far

- **Confirmed:** Server Authority's corrections do happen. They grow with lag and with collisions: hitting a fence, and possibly kerbs and steps.
- **Not reproduced:** the strength you describe ("repeatedly pulled the opposite way", even on open streets). Studio's corrections were mostly small.
- **Studio's limits:** it runs at about 10 frames a second in the background, and its lag presets are steadier than a real mobile connection.
- **The leading explanation:** a real mobile-data connection (high or spiky ping, or packet loss), combined with Server Authority's corrections. It isn't game code.
- **Not ruled out:** something on the live server, for example the server running slowly. Studio can't show that.

## The checks that decide it (you, on the S21, about 10 minutes)

1. **Performance Stats on.** When it happens, note the **Ping** and whether it spikes. A screenshot of the bar is best.
2. **Same place, same run, on Wi-Fi.** Run from the apartments towards Oak Lane and the market, then ride the bike. Then switch the phone to mobile data and repeat the exact same route.
3. **Developer Console** (type `/console` in chat): open the **Server** view (the toggle at the top). Note the server's **Heartbeat** or frame rate if shown, and any red errors.
4. Note whether it happens:
   - in open street, or only near fences, kerbs, steps and doorways;
   - only while turning the camera.

**How to read the result:**
- **Only on mobile data, with high or spiky ping:** a network-plus-Server-Authority issue. Claude then brings options for your approval, for example tuning or a fallback.
- **On Wi-Fi too:** something else (server performance, or a game-side cause Studio can't show). Claude investigates further with your notes.

Server Authority stays on, and nothing is changed, until the cause is confirmed.
