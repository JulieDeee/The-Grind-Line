# Driving regression: can't get out, no gas or brake (2026-12-19)

**Status: ❌ OPEN.** Found by you in a playtest on 2026-12-19. It isn't yet known whether that was
on your phone (Grind Line Test version 87) or in Studio, so this retest covers both.
- **Transportation & Logistics leads the fix.** QA wrote this retest and records the results.
- **Nothing here is marked resolved until the Studio retest passes** (your direction): on a
  desktop and in Studio's phone emulator. Then your phone, on the next Grind Line Test publication.
- **Your direction:** restore what worked, with no unnecessary changes to the driving mechanics.

**What you saw:**
- you can't get out of the vehicle;
- when you try to drive, the gas and brake controls are missing.

## What QA found in the code (read only, 2026-12-19)

1. **What changed since version 86.** Only one change in version 87 touches a driving file: the
   bike fix, Q-T6 (a3cc09c). The later changes Studio has (the Studio save copy, the level cap, the
   Level 11 jobs, the testers' test saves) touch no driving file.
2. **Both symptoms have one cause.** Your screen never switched into driving mode. Then:
   - no Gas, Brake or Get out shows;
   - Get out does nothing;
   - jumping is already switched off for the seat;
   - so you stay seated with no controls.
3. **The first suspect.** The bike fix added two lines to getting in (`DrivingService.sit`). They
   come after you're seated but before the server tells your screen to show the controls. Anything
   that fails at that point leaves exactly what you saw.
4. **How T&L can tell.** A successful get-in prints `[Driving] <name> in seat 1 of …` in the
   server output. If that line is missing, getting in stopped before the controls were sent, and
   the error says where. On your phone the same shows in the Developer Console → Log → Server.
5. **The second suspect: the driving controls fail to start when you join.** It would explain why
   it broke with no change to the driving code. It came from T&L's idea that Roblox changed its
   input system, which the driving controls use.
   - When you join, the driving controls set up their keys and buttons, then start listening for
     "you're seated".
   - If the setup fails (for example, the engine no longer accepts a key binding it used to), the
     listening never starts. Getting in would then always leave you with no controls, on a desktop
     and a phone alike.
   - The check: the client log right after joining, not after sitting, for an error from
     DrivingController. On your phone that's the Developer Console → Log → Client.

   T&L confirms or rules out both suspects in Studio.

**Three of your checks have nothing built to test yet** (for you to confirm):
- **Normal driving outside the driving test:** no motor vehicle can be driven outside the testers'
  Drive test panel yet. Only that panel makes a driveable vehicle. Outside it, there's the bicycle.
  N1 and N2 cover the bike, and the seats a second player can use.
- **Driving test completion, cancellation and restarting:** the Drive test panel has no "complete".
  It has Spawn, Reset, Remove, the test sites and obstacles. T1 to T7 test starting, restarting
  and cancelling with those.
- **The driver's licence:** there's no driver's licence or driving certification in the game's code
  or data. I1 checks that driving changes nothing in your save. If you meant something else, tell
  Executive Development and QA adds it.

## Before the retest

1. **T&L names the fix:** the commit, and what it changed. It changes only what caused this, with
   no change to the handling.
2. `lune run tests/run.luau` passes, including the work pickup's locked handling test (cdcb8ff).
3. Every changed script in Studio matches the repository (checksums).
4. **In Studio, the save is a new one, not yours.** Studio's API access is off (your setting,
   which stays off), so every Studio play starts from a new in-memory save, and "Fresh copy" has
   nothing to copy. None of your phone's vehicles, Garage or Wardrobe are in Studio. Set up what
   the checks need at the start of each play:
   - **The bike (E2, N1, N2):** it needs Level 5. Use the DEV panel's "Level +" until you're Level 5
     or higher. Then, in the client's command bar:
     `require(game.ReplicatedStorage.Shared.Net).event("DevAction"):FireServer("GiveItem", "CruiserBicycle")`.
   - **The Drive test panel:** in Studio it shows for every player, with no testers' list needed.
   - **Your save (I1):** once that's set up, write down this play's cash, XP, level, stars, Garage
     and Wardrobe. I1 compares against those.

   Checks of your own save (I2, T9, and anything from your phone's Garage) are done only on Grind
   Line Test. There's no driver's licence or drive-test record in the game to set up.
5. **The three runs:**
   - **Desktop:** Studio Play, no emulator.
   - **Emulator:** Studio's Device Emulator, set to a phone.
   - **Phone:** your phone, on Grind Line Test after the fix is published. Fresh join, Drive test
     at the top right.
   Each check below is done in all three, unless it says otherwise.
6. **Keep the output or the Developer Console's Server log open.** After every get-in, the
   `[Driving] … in seat …` line must appear, with no error from DrivingService or VehicleService.
7. **At join, before anything else:**
   - the client log has no error from DrivingController;
   - in Studio, `game.ReplicatedStorage:FindFirstChild("DrivingInputs")` in the client's command
     bar finds the folder. The controls' setup only adds it once it has finished.

## The checks

### Getting in and out (your first item)

| # | Do | Expected |
|---|---|---|
| E1 | Drive test → Spawn beside you: Work Pickup. Walk to the driver's door and tap Drive (desktop: the prompt's key) | You're in the driver's seat, the driving controls appear (C1 or C2), and the output has `[Driving] … in seat 1` |
| E2 | Ride the bike right up to the driver's door and tap Drive (the Q-T6 path) | You're off the bike, it stands on the ground beside the pickup, and you're seated with the controls showing |
| E3 | Stopped: tap **Get out** (desktop: F) | You're standing beside the door on clear ground, the controls are gone, and jumping works again. On a touch screen the thumbstick is back; the camera follows you again |
| E4 | Moving slowly: tap Get out | The pickup comes to a stop, then you're out, as before |
| E5 | Get back in, then out again, five times | The same every time, with nothing left behind: no stuck seat, no duplicate controls |
| E6 | Optional, two players (Studio's two-player test, or a second person on the phone): the second player takes the passenger seat, then gets out | The passenger sees only Get out, and both get out cleanly |

### The controls (your second and fifth items)

| # | Do | Expected |
|---|---|---|
| C1 | **Touch** (emulator and phone): look at the screen once seated | Gas and Brake at the bottom right, the steering slider, the buttons (◀ ▶, Lights, Horn, Reset) and Get out at the top right. All reachable, and nothing covers them: not the phone, not the Drive test or Test saves buttons |
| C2 | **Desktop:** look at the screen once seated | The keys hint: "W gas · S brake (hold to reverse) · A D steer · F get out · H horn · L lights · Q E signals · X hazards · R reset". There are no on-screen pedals on a desktop: that's by design |
| C3 | Drive the Loop at the limit, through a junction, and back into a space | Gas, brake, reverse and steering work. The handling feels as you approved it (the locked handling test also passes) |
| C4 | Horn, lights, both signals, hazards; Reset when stopped | Each works |
| C5 | While seated, try the thumbstick and jump (touch) | Neither moves you. Both come back when you get out |
| C6 | Wait for a call while driving (on duty) | The slim bar at the top, with Answer and Decline. The controls stay visible and work |
| C7 | The drive readout after a drive | Corrections 0, server stops 0, control fixes 0. A few stalls on mobile data are fine |

### Outside the driving test (your third item)

| # | Do | Expected |
|---|---|---|
| N1 | Ride the bike as usual (the Garage's Ride, get on and off) | It works as in version 86, with no "Get out of the vehicle first" unless you're seated |
| N2 | While seated in the pickup, try to ride or fetch the bike from the Garage | "Get out of the vehicle first", and the bike doesn't move (Q-T6, as intended) |

### The Drive test panel: starting, restarting, cancelling (your fourth item)

| # | Do | Expected |
|---|---|---|
| T1 | Open Drive test | The panel opens. Its buttons work, and they're hidden while you drive |
| T2 | Seated and stopped: Reset (upright, clear spot) | The pickup is set upright on a clear spot. You're either still seated with the controls, or out beside it, never seated without them |
| T3 | Remove while seated (cancel) | You're put out beside where it was, the controls are gone, and jumping works |
| T4 | Spawn again after Remove (restart) | A new pickup, and E1 works again |
| T5 | Spawn a vehicle while one is already out (switch) | The old one goes and the new one comes, and getting in works |
| T6 | A test site, then get in there | You arrive, and E1 and E3 work there |
| T7 | Seated: Roblox menu → Reset Character | After the respawn the controls are gone and normal play is back. The pickup is free to get into again |
| T8 | Park an obstacle beside you, then Clear obstacles | Both work, and you can't drive an obstacle |
| T9 | Leave the game with a test vehicle out, then rejoin (phone only) | The vehicle is gone, and nothing about it is in your save |

### Your save (your sixth item)

| # | Do | Expected |
|---|---|---|
| I1 | After T1 to T9, compare with what you wrote down (before the retest, step 4) | Cash, XP, level, stars, the Garage and the Wardrobe unchanged. Test vehicles never touch the inventory, the Garage, money or XP |
| I2 | Phone only: leave and rejoin | The same again after rejoining |
| I3 | The logs (master checklist L1 and L2) | No "exceeds 50 character limit"; "Removed invalid attribute" only for the known names |

## Results

**Only when every Studio row passes** does the regression go to "fixed in Studio, waiting for the
phone". It's marked resolved only after the phone run too.

| # | Desktop (Studio) | Emulator (Studio) | Phone (Grind Line Test, version …) | Notes |
|---|---|---|---|---|
| E1 | | | | |
| E2 | | | | |
| E3 | | | | |
| E4 | | | | |
| E5 | | | | |
| E6 | | | | |
| C1 | – | | | |
| C2 | | – | – | |
| C3 | | | | |
| C4 | | | | |
| C5 | – | | | |
| C6 | | | | |
| C7 | | | | |
| N1 | | | | |
| N2 | | | | |
| T1 | | | | |
| T2 | | | | |
| T3 | | | | |
| T4 | | | | |
| T5 | | | | |
| T6 | | | | |
| T7 | | | | |
| T8 | | | | |
| T9 | – | – | | |
| I1 | | | | |
| I2 | – | – | | |
| I3 | | | | |
