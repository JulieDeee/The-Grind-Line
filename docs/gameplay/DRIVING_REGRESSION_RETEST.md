# Driving regression: can't get out, no gas or brake (2026-12-19)

**Status: ❌ OPEN: the cause is found and fixed in Studio, and the core Studio rows pass. The rest
of the Studio rows, and your phone, are still to run** (T&L, 51598f9, 2026-12-19; not yet
published). Found by you in a playtest on 2026-12-19. It isn't yet known whether that was on your
phone (Grind Line Test version 87) or in Studio, so this retest covers both.

## The cause and the fix (T&L, 51598f9; QA read the change)

- **The cause: "Get out" pressed while reversing.** Getting out holds the stop pedal until the
  pickup has stopped, then gets you out. It always held the brake. In reverse the brake is the
  reverse pedal, so the pickup reversed at full reverse speed for good. Then:
  - it never stopped, so you never got out;
  - while getting out holds the pedal, your own Gas and Brake are ignored.
- **T&L reproduced it in Studio before the fix:** reversing, then F. The pickup held reverse for
  6 seconds and more, and Gas did nothing.
- **Not new in version 87.** It's been in the code since the pickup first drove (M1, d0d254e,
  2026-12-18), and only shows when Get out is pressed while backing up.
- **The fix:** getting out holds the pedal that stops it in the gear it's in (the gas in reverse,
  the brake in drive). That's one line in DrivingController and a small function in Chassis.
  - QA checked that the gear only changes after a held stop, so getting out fires first.
  - There's a new test: from full reverse it stops in under 3 seconds, still in reverse. 313 tests
    pass, including the pickup's locked handling test.
  - Nothing else changed: no handling, controls, seats or panel.
- **QA's two suspects below are ruled out** by T&L in Studio. `[Driving] … in seat 1` printed after
  every get-in, and at join there was no DrivingController error, with DrivingInputs present.
- **Still open: whether your Gas and Brake were literally not on screen.** If so, that isn't
  reproduced. They show in Studio's phone emulator, but only when Roblox reports touch as your
  main input; a keyboard or controller connected to the phone hides them (since M1). A screenshot
  from your next phone test settles it (row C1).
- **Transportation & Logistics leads the fix.** QA wrote this retest and records the results.
- **Nothing here is marked resolved until the Studio retest passes** (your direction): on a
  desktop, in Studio's phone emulator, and on Studio's 2-player local server. Then your phone, on
  the next Grind Line Test publication.
- **Before any publication,** T&L reports the cause, the fix and the Studio results (your
  direction, 2026-12-19 late).
- **Your direction:** restore what worked, with no unnecessary changes to the driving mechanics.
- **The retest plays as a real player with an existing save,** not only a blank Studio profile,
  and your own save is never put at risk (your direction, 2026-12-19 late).

**What you saw:**
- you can't get out of the vehicle;
- when you try to drive, the gas and brake controls are missing.

## What QA found in the code (read only, 2026-12-19; both suspects since ruled out)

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

## What the retest covers (your list, 2026-12-19 late)

| Your item | Checks |
|---|---|
| The bicycle and the pickup | B1–B6 (the bike), P1–P6 (the pickup) |
| Spawning and retrieval | B1, B2, B5 (the Garage's Ride here, Bring here, Store and Retrieve); P1–P5 (the Drive test panel) |
| Getting in and out | E1–E7 (E6 and E7: the cause) |
| Steering, acceleration, braking and reversing | C1–C6 |
| Unexpected steering and sudden direction changes | U1–U7 |
| Driving while using the phone | F1–F5 |
| Existing ownership and saved equipment | S1, O1–O4, I1 |
| Reset and rejoin | R1–R5 |
| Multiplayer driving | M1–M8, on Studio's 2-player local server |
| Physical mobile controls | H1–H5, on your phone |
| Your save kept safe | I1–I3 |

**Not in the game, so nothing to set up:**
- **An owned pickup.** Only the bicycle can be owned (bought in Shopping, kept in the Garage). The
  work pickup comes only from the testers' Drive test panel, and it never touches the inventory,
  the Garage, money or XP. An owned pickup would be a new feature: T&L, through Executive
  Development.
- **A driver's licence, and a driving test to complete.** Neither exists in the code or data. The
  "driving test" is the Drive test panel: Spawn, Reset, Remove, the test sites and obstacles.

## Before the retest

1. **T&L names the fix:** the commit, and what it changed. It changes only what caused this, with
   no change to the handling.
2. `lune run tests/run.luau` passes, including the work pickup's locked handling test (cdcb8ff).
3. Every changed script in Studio matches the repository (checksums).
4. **Your own save is never at risk.**
   - Studio's API access is off (your setting, which stays off), so Studio never reads or writes
     your save. Every Studio play starts from a new in-memory save, gone when the play stops.
   - On Grind Line Test, test vehicles never touch the inventory, the Garage, money or XP. I1 and
     I2 check that against what you write down first.
5. **In Studio, each play starts as an existing player** (S1), through the game's own paths:
   - **When Gameplay's version 5 start reaches Studio** (on its branch gameplay/reconcile,
     875875d): before Play, in Edit mode, run
     `game.ServerStorage:SetAttribute("StudioV5Start", "xp=2000,cash=5000")`.
     - The play opens on a saved version 5 player at Level 10 that already owns the bicycle and
       the Professional leaf blower, with skills, finished jobs, worn clothing and a furnished
       home.
     - The save update runs at load, as it will for every real player.
     - Clear the attribute afterwards: `SetAttribute("StudioV5Start", nil)`.
   - **Then, or until then, in the client's command bar**, the DEV actions (Studio only) give
     the rest:
     ```lua
     local e = require(game.ReplicatedStorage.Shared.Net).event("DevAction")
     e:FireServer("SetLevel", 10)
     task.wait(0.6)
     e:FireServer("SetCash", 5000)
     for _, id in { "CruiserBicycle", "FrontCargoBasket", "RearRackPanniers", "ProGardeningKit",
         "WideDeckMower", "CarDetailingKit", "MultiDogLeash", "ProSqueegee", "ProLeafBlower",
         "ProVacuum", "ProPaintbrush", "ProPressureWasher" } do
         task.wait(0.6)
         e:FireServer("GiveItem", id)
     end
     ```
     The DEV actions take about two a second, so the waits keep any from being dropped.
   - The Drive test panel shows for every player in Studio, with no testers' list needed.
6. **The four runs:**
   - **Desktop:** Studio Play, no emulator.
   - **Emulator:** Studio's Device Emulator, set to a phone.
   - **2 players:** Studio's local server with 2 players (Test → Clients and Servers). You press
     Start, and T&L drives both players.
   - **Phone:** your phone, on Grind Line Test after the fix is published, on your real save.
     Before starting, write down your cash, XP, level, stars, Garage and Wardrobe, and what's
     equipped.

   A row's Where column says which runs it needs.
7. **Keep the output or the Developer Console's Server log open.** After every get-in, the
   `[Driving] … in seat …` line must appear, with no error from DrivingService or VehicleService.
8. **At join, before anything else:**
   - the client log has no error from DrivingController;
   - in Studio, `game.ReplicatedStorage:FindFirstChild("DrivingInputs")` in the client's command
     bar finds the folder. The controls' setup only adds it once it has finished.

## The checks

Where: **D** desktop, **Em** emulator, **2P** the 2-player local server, **Ph** your phone.

### Setting up and ownership

| # | Where | Do | Expected |
|---|---|---|---|
| S1 | D, Em, 2P | Set up the existing player (before the retest, step 5) | Level 10. The Garage has the bike with the basket and panniers on it. Every Professional tool is owned and equipped. The cash shows. Write it all down for I1 |
| O1 | all | After the pickup checks, open the Garage | The bike and its basket and panniers are still owned and on |
| O2 | all | Get into the pickup from the bike (E2), get out, then ride again | The bike still has its basket and panniers, and rides as before |
| O3 | all | After driving, take a job that uses a Professional tool | The Professional tool comes out, not the Standard one |
| O4 | all | Get in and out wearing a whole outfit | The outfit is still on, and the Wardrobe says "✓ Wearing" for every piece |

### The bicycle

| # | Where | Do | Expected |
|---|---|---|---|
| B1 | all | Garage → Ride here | The bike comes out beside you, and you're riding |
| B2 | all | Walk away from the parked bike, then Garage → Bring here | The bike comes to you and parks beside you, on the ground |
| B3 | all | Ride around the block: steer, brake, a curb | As in version 86 |
| B4 | all | Dismount (or the Get off button) | It parks on level ground beside you, never on a vehicle or in the air |
| B5 | all | Garage → Store, then Retrieve | It goes back to the Garage, then comes out beside you |
| B6 | all | Seated in the pickup, try Ride here or Bring here | "Get out of the vehicle first", and the bike doesn't move (Q-T6, as intended) |

### The pickup: spawning, retrieval and the panel

| # | Where | Do | Expected |
|---|---|---|---|
| P1 | all | Drive test → Spawn beside you: Work Pickup | It appears beside you, upright, on clear ground |
| P2 | all | Seated and stopped: Reset (upright, clear spot) | It's set upright on a clear spot. You're either still seated with the controls, or out beside it, never seated without them |
| P3 | all | Remove while seated (cancel) | You're put out beside where it was, the controls are gone, and jumping works |
| P4 | all | Spawn again after Remove (restart), and spawn while one is already out (switch) | A new pickup each time, the old one gone, and E1 works |
| P5 | all | A test site, then get in there | You arrive, and E1 and E3 work there |
| P6 | all | Park an obstacle beside you, then Clear obstacles | Both work, and you can't drive an obstacle |

### Getting in and out

| # | Where | Do | Expected |
|---|---|---|---|
| E1 | all | Walk to the driver's door and tap Drive (desktop: the prompt's key) | You're in the driver's seat, the driving controls appear (C1 or C2), and the output has `[Driving] … in seat 1` |
| E2 | all | Ride the bike right up to the driver's door and tap Drive (the Q-T6 path) | You're off the bike, it stands on the ground beside the pickup, and you're seated with the controls showing |
| E3 | all | Stopped: tap **Get out** (desktop: F) | You're standing beside the door on clear ground, the controls are gone, and jumping works again. On a touch screen the thumbstick is back; the camera follows you again |
| E4 | all | Moving slowly: tap Get out | The pickup comes to a stop, then you're out, as before |
| E5 | all | Get back in, then out again, five times | The same every time, with nothing left behind: no stuck seat, no duplicate controls |
| E6 | all | **The cause:** reverse at full reverse speed, then tap Get out (desktop: F) | It stops within about a second, without lurching forward, and you're out beside the door |
| E7 | all | Reverse slowly, tap Get out, then press Gas straight away | It still stops and you get out. Nothing is left held |

### Steering, acceleration, braking and reversing

| # | Where | Do | Expected |
|---|---|---|---|
| C1 | Em, Ph | Look at the screen once seated | Gas and Brake at the bottom right, the steering slider, the buttons (◀ ▶, Lights, Horn, Reset) and Get out at the top right. All reachable, and nothing covers them: not the phone, not the Drive test or Test saves buttons. **On your phone, take a screenshot.** If Gas and Brake aren't there, note whether a keyboard or controller is connected |
| C2 | D | Look at the screen once seated | The keys hint: "W gas · S brake (hold to reverse) · A D steer · F get out · H horn · L lights · Q E signals · X hazards · R reset". There are no on-screen pedals on a desktop: that's by design |
| C3 | all | Pull away gently, then hard, up to the limit on the Loop | It speeds up smoothly to its top speed, with no jump |
| C4 | all | Brake from the limit to a stop, then hold Brake | It stops in a straight line, then reverses slowly |
| C5 | all | Back into a parking space, then drive out | Reversing and steering in reverse work. The handling feels as you approved it |
| C6 | all | Horn, lights, both signals, hazards; Reset when stopped | Each works |

### Unexpected steering and sudden direction changes

| # | Where | Do | Expected |
|---|---|---|---|
| U1 | all | At speed, let go of the steering | It goes straight. The slider returns to the middle, with no drift either way |
| U2 | all | At speed, swing the steering full left to full right and back, quickly | It turns as asked each way, with no spin, flip or sudden snap |
| U3 | all | Driving forward, hold Brake until it reverses, then Gas again | Each change is smooth: no jump, no lurch sideways |
| U4 | Em, Ph | While steering, drag a finger on the open screen to look around | The camera turns. The steering doesn't change |
| U5 | Em, Ph | While driving, tap the phone's button or the call strip | The steering and speed don't jump |
| U6 | all | Drive over a curb and through a junction at the limit | It stays on course, with no sudden turn |
| U7 | all | The drive readout afterwards | Corrections 0, server stops 0, control fixes 0. A few stalls on mobile data are fine |

### Driving while using the phone

| # | Where | Do | Expected |
|---|---|---|---|
| F1 | all | On duty, wait for a call while driving | It rings as the slim strip at the top, with Answer and Decline. The controls stay visible and work |
| F2 | all | Answer from the strip | The pin and trail to the job come up, and the controls still work |
| F3 | all | Decline a call from the strip | It's declined, and nothing else changes |
| F4 | all | While driving, open the phone, then close it | Note what the pickup does while the phone is open. Once it's closed, every control is back and works |
| F5 | all | Get out while a call is ringing | The phone comes up for the call |

### Reset and rejoin

| # | Where | Do | Expected |
|---|---|---|---|
| R1 | all | Seated: Roblox menu → Reset Character | After the respawn the controls are gone and normal play is back. The pickup is free to get into again |
| R2 | all | Riding the bike: Reset Character | The bike parks where you were, or goes back to the Garage. It's still owned, with its basket and panniers |
| R3 | Ph | Leave with a test pickup out, then rejoin | The pickup is gone, and nothing about it is in your save |
| R4 | Ph | Leave after riding, then rejoin | The bike is in the Garage with its equipment. Everything else is as you wrote it down |
| R5 | Ph | After rejoining, spawn the pickup and get in | E1 and E3 work the first time |

### Multiplayer driving

| # | Where | Do | Expected |
|---|---|---|---|
| M1 | 2P | Player 2 taps Get in at a passenger door of player 1's pickup | Player 1 gets a ride request. Player 2 sees "Asked … for a ride" |
| M2 | 2P | Player 1 says yes | Player 2 is in the passenger seat and sees only Get out (desktop: F) |
| M3 | 2P | Player 1 says no to another request | Player 2 sees "… said no this time" |
| M4 | 2P | Player 1 drives with player 2 aboard | Player 2's view follows smoothly. Both get out cleanly when stopped. Player 2 moving: "Wait until it stops" |
| M5 | 2P | Player 2 tries the driver's door | "Only its owner drives it" |
| M6 | 2P | Player 2 watches player 1 drive past, then stands in its way | Smooth, with the wheels turning, the lamps and the horn. It passes through player 2 without pushing them |
| M7 | 2P | Both ride bikes side by side, then one gets into the pickup from the bike | Both bikes ride normally. The bike left behind parks on the ground |
| M8 | 2P | Player 1 gets out while player 2 is a passenger | The pickup parks. Player 2 can get out with Get out |

### Physical mobile controls (your real touch, on your phone)

| # | Where | Do | Expected |
|---|---|---|---|
| H1 | Ph | Hold Gas with one thumb and steer with the other, at the same time | Both work together |
| H2 | Ph | Holding Gas, slide your thumb off the button | The gas stops: no stuck pedal |
| H3 | Ph | Lift both thumbs at speed | It slows to a stop, and the steering returns to the middle |
| H4 | Ph | Tap each button quickly with your thumb | Each tap lands on the button meant. Nothing hits the phone, Drive test or Test saves buttons by mistake |
| H5 | Ph | Seated, turn the phone the other way up, if your phone allows it | The controls lay themselves out again and keep working |

### Your save

| # | Where | Do | Expected |
|---|---|---|---|
| I1 | all | At the end, compare with what you wrote down (S1, or before starting on the phone) | Cash, XP, level, stars, the Garage, the Wardrobe and what's equipped unchanged, apart from pay from any job you did. Test vehicles never touch the inventory, the Garage, money or XP |
| I2 | Ph | Leave and rejoin | The same again after rejoining |
| I3 | all | The logs (master checklist L1 and L2) | No "exceeds 50 character limit"; "Removed invalid attribute" only for the known names |

## Results

**Only when every Studio row passes** (desktop, emulator and 2 players) does the regression go to
"fixed in Studio, waiting for the phone". It's marked resolved only after the phone run too.

**T&L's Studio run, 2026-12-19 evening, with the fix (51598f9).** The emulator was an iPhone 17
Pro, in landscape. It played on a new Studio save with only the bike given (DEV panel, Level 5),
not yet as the existing player in S1. Details: T&L's note `tl-driving-regression-results.md`, in
the shared notes.

| Group | Desktop | Emulator | 2 players | Phone (Grind Line Test, version …) | Notes |
|---|---|---|---|---|---|
| S1, O1–O4 Ownership | ⏳ | ⏳ | ⏳ | ⏳ | Not run: this play wasn't set up as an existing player |
| B1–B6 The bicycle | B6 ✅; Ride and Get off ✅; the rest ⏳ | Ride and Get off ✅; the rest ⏳ | ⏳ | ⏳ | B6: "Get out of the vehicle first". After getting out, the bike rode and parked (E2: on the ground, 17 studs off). The Garage's Bring here, Store and Retrieve weren't run |
| P1–P6 The pickup | P1–P5 ✅; P6 ⏳ | P1 ✅, P5 ✅; the rest ⏳ | ⏳ | ⏳ | P2: still seated with the controls. P5: Maplewood |
| E1–E7 In and out | E1–E6 ✅; E7 ⏳ | E1, E3, E4, E6 ✅; E2, E5, E7 ⏳ | ⏳ | ⏳ | E6 (the cause): stopped and out within 1 s; on the emulator, by tapping. E5: 5 of 5 |
| C1–C6 Driving | C2 ✅; C3–C5 ✅ (W, S, D); C6 ⏳ | C1 ✅; C3–C5 ✅ (tapped); C6 ⏳ | ⏳ | ⏳ (C1 with a screenshot) | Emulator: the slider held right turned it 15° in 1.6 s at 10 studs/s. C3 at the limit and C5's parking space weren't named |
| U1–U7 Unexpected steering | ⏳ | ⏳ | ⏳ | ⏳ | Not run |
| F1–F5 The phone | ⏳ | ⏳ | ⏳ | ⏳ | Not run |
| R1–R2 Reset | R1 ✅; R2 ⏳ | ⏳ | ⏳ | ⏳ | R1: the controls went, the pickup parked and was free, back in, driven, out |
| R3–R5 Rejoin | – | – | – | ⏳ | |
| M1–M8 Multiplayer | – | – | ⏳ | ⏳ | Needs you to press Start |
| H1–H5 Real touch | – | – | – | ⏳ | |
| I1–I3 Your save | I1 partly ✅; I3 ✅ | I1 partly ✅ | ⏳ | ⏳ | I1: level and cash unchanged by driving, and no driving code reads or writes the save. The Garage and Wardrobe wait for S1. I3: no driving errors; "Removed invalid attribute" only for the known texts |

**Next in Studio:** S1 (as an existing player), then the ⏳ Studio rows above, then the 2-player
run. After that it's "fixed in Studio, waiting for the phone".

Write the failing row's number and what happened in Notes.
