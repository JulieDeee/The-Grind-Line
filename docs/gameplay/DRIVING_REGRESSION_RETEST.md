# Driving regression: can't get out, no gas or brake (2026-12-19)

**Status: ❌ OPEN: the cause is found and fixed in Studio. Every Studio row passes or is explained
except M4** (as an existing player, with the player's attributes full; the 2-player run, 2026-12-19
late).
- **M4 failed:** a passenger can get out while the pickup is moving. That's an older bug, there
  since the pickup first drove (M0/M1, 12-18), not version 87's. Only testers drive today.
  - **Your call:** fix it before the repair is published (T&L has proposed a small server check,
    and M4 is run again), or publish the repair with it open, as a known testers-only bug.
  - QA recommends fixing it first. It's small, it's in getting out, which is what this repair is
    about, and it doesn't change how the pickup drives.
- **Your phone, once you publish the fix:** real touch (H1–H5 and U4), rejoining on your real save
  (R3–R5, I2), a job with a Professional tool (O3), and the rows marked "all".

Five small findings came out of the retest (see "Findings" below). Three are fixed and rechecked in
Studio, and two have fixes proposed.

T&L's fix is 32f3b1f, plus 51598f9 for a second, older bug. Neither is published yet. Found by you
in a playtest on 2026-12-19. It isn't yet known whether that was on your phone (Grind Line Test
version 87) or in Studio, so this retest covers both.

## The cause and the fix (T&L, 32f3b1f and 51598f9; QA read both changes)

- **The cause: a full set of player attributes** (32f3b1f).
  - A player's attributes share 1,024 bytes. Past that, Roblox refuses any new one: "Attribute
    total payload exceeds 1024 bytes".
  - Version 87's bike fix (Q-T6, a3cc09c) wrote two new ones, `Driving` and `DrivingSeat`, in the
    middle of getting in: after you were seated and jumping was switched off, but before the
    pickup was unparked and your screen got its controls.
  - On a well-used save (skills, equipped tools, phone settings, clothing notes), that write is
    refused, so getting in stops halfway. You sit with no Gas, Brake or Get out, and can't jump
    out: both of your symptoms.
  - **QA's first suspect was the right place.** QA couldn't see why those two lines would fail;
    the limit is the reason.
  - **A blank Studio save hides it,** because it has few attributes. That's why T&L's first retest
    missed it, and why you asked for the retest to play as an existing player.
  - **Reproduced in Studio** as an existing player (Level 10, the bike with its basket and
    panniers, every Professional tool, $5,000). The error was at DrivingService line 531.
- **The fix:** getting in and out write nothing on the player, as in version 86. Nothing ever read
  `Driving` or `DrivingSeat`, so they're removed.
  - The bike's own `Riding` is now set last when you get on, and a refusal can't stop getting on.
  - 314 tests pass, including one that getting in writes nothing on the player. The pickup's
    locked handling test still passes.
- **A second, older bug with the same symptoms** (51598f9). Pressing Get out while reversing held
  the brake, which in reverse is the reverse pedal, so the pickup reversed for good. It's been
  there since the pickup first drove (M1). Getting out now holds whichever pedal stops it in its
  gear. QA checked that the gear only changes after a held stop, so getting out fires first.
- **Nothing else changed:** no handling, controls, seats or panel.
- **The same limit affects other departments.** On that save, Inventory's `Equip_` writes (the
  tools other players see on you) were refused too. T&L has reported it to Executive Development.
  Every playtest now checks for it (master checklist L3).
- **Still open: whether your Gas and Brake were literally not on screen.** If so, that isn't
  reproduced. They show in Studio's phone emulator, but only when Roblox reports touch as your
  main input. A keyboard or controller connected to the phone hides them (since M1). A screenshot
  from your next phone test settles it (row C1).

**What you saw:**
- you can't get out of the vehicle;
- when you try to drive, the gas and brake controls are missing.

## What QA found in the code (read only, 2026-12-19; the first suspect was the cause)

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

   **Result:** the first suspect was the cause (through the 1,024-byte limit, above), and the
   second is ruled out: there was no DrivingController error at join, and DrivingInputs was there.

6. **One more write of the same kind, on the screen itself** (QA, 2026-12-19, after the fix).
   When the controls start, the screen sets `DrivingRole` on the player
   (`DrivingController.begin`, line 787). That's before it turns on the controls, and it isn't
   guarded. The phone reads it to ring as a strip while you drive.
   - If that write were ever refused, getting in would stop the same way: seated, no controls.
   - It passed in T&L's existing-player retest, so it isn't failing on that save.
   - It's still the pattern the fix removes, so S2 below tests it at the limit. QA suggested T&L
     guard it, or set it after the controls are on.
   - **Fixed by T&L (78b515c, on main; QA read it), not yet in Studio.** `DrivingRole` is now set
     last, after the controls and the screen's panel are on, in a pcall with a warning. Clearing
     it when you get out is in a pcall too. 314 tests pass, including one that the write is
     guarded and comes last.
   - **If it's refused now,** you still get the controls and Get out, and the screen warns
     "DrivingController: the player's DrivingRole wasn't set". Three things that follow it then
     don't change while you drive:
     - a ringing call opens the phone instead of showing the strip;
     - the DEV panel stays on screen (Studio only);
     - the testers' "Test saves" button stays on screen (finding 2's fix uses it too).

     None of them stops you driving.
   - **Rechecked in Studio (Slot 1a):** the screen's own copy of the Player never refused, even at
     200 attributes (about 7,000 bytes). Only the server applies the 1,024-byte limit, so this
     write couldn't have failed. The guard costs nothing and stays.

## What the retest covers (your list, 2026-12-19 late)

| Your item | Checks |
|---|---|
| The bicycle and the pickup | B1–B6 (the bike), P1–P6 (the pickup) |
| Spawning and retrieval | B1, B2, B5 (the Garage's Ride here, Bring here, Store and Retrieve); P1–P5 (the Drive test panel) |
| Getting in and out | E1–E7 (E6 and E7: the cause) |
| Steering, acceleration, braking and reversing | C1–C6 |
| Unexpected steering and sudden direction changes | U1–U7 |
| Driving while using the phone | F1–F5 |
| Existing ownership and saved equipment | S1, S2 (a full save), O1–O4, I1 |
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
9. **For S2, the attribute-limit stress test** (Studio desktop, one play, after S1). Fill the
   player's attributes until Roblox refuses a new one.
   - On the server (Test → the Server view's command bar):
     ```lua
     local p = game.Players:GetPlayers()[1]
     local n = 0
     while n < 60 and pcall(p.SetAttribute, p, "QAFill" .. n, "xxxxxxxxxx") do n += 1 end
     print(if n < 60 then `QA fill (server): refused after {n} more` else "QA fill (server): no refusal by 60")
     ```
   - Then on the screen (the Client view's command bar):
     ```lua
     local p = game.Players.LocalPlayer
     local n = 0
     while n < 60 and pcall(p.SetAttribute, p, "QAFillC" .. n, "xxxxxxxxxx") do n += 1 end
     print(if n < 60 then `QA fill (screen): refused after {n} more` else "QA fill (screen): no refusal by 60")
     ```
   - The cap of 60 (about 1,700 bytes) keeps each loop from running for ever. If one reaches 60,
     that side doesn't apply the limit: note it.
   - Stop the play afterwards. The filler attributes aren't saved, and a Studio save is gone when
     the play stops anyway.

## The checks

Where: **D** desktop, **Em** emulator, **2P** the 2-player local server, **Ph** your phone.

### Setting up and ownership

| # | Where | Do | Expected |
|---|---|---|---|
| S1 | D, Em, 2P | Set up the existing player (before the retest, step 5) | Level 10. The Garage has the bike with the basket and panniers on it. Every Professional tool is owned and equipped. The cash shows. Write it all down for I1 |
| S2 | D | **The stress test:** with the player's attributes full (before the retest, step 9), spawn the pickup, get in by walking up, drive, get out. Then ride the bike, get off, and wait for a call while driving | Seated with the controls, and out again, every time. The bike gets on and off, with at most one "[Vehicles] … couldn't set Riding" warning. Note whether the call rings as the strip (that needs `DrivingRole`). With the screen side filled too and 78b515c in Studio, at most one "DrivingController: the player's DrivingRole wasn't set" warning per get-in, and the call opens the phone instead of the strip. Copy every other attribute error in the output into Notes: each names a feature that also breaks on a full save, for Executive Development |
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
| P6 | all | Park an obstacle beside you, then Clear obstacles | Both work. An obstacle is your own parked pickup, so you can drive it: that's how the panel has worked since it was built (12-18), and you decided to keep it (2026-12-19, late) |

### Getting in and out

| # | Where | Do | Expected |
|---|---|---|---|
| E1 | all | Walk to the driver's door and tap Drive (desktop: the prompt's key) | You're in the driver's seat, the driving controls appear (C1 or C2), and the output has `[Driving] … in seat 1` |
| E2 | all | Ride the bike right up to the driver's door and tap Drive (the Q-T6 path) | You're off the bike and seated with the controls showing. The bike parks on safe ground nearby, never on the road or the pickup. If there's no safe spot, it goes back to the Garage, still owned and fitted, and you're told so |
| E3 | all | Stopped: tap **Get out** (desktop: F) | You're standing beside the door on clear ground, the controls are gone, and jumping works again. On a touch screen the thumbstick is back; the camera follows you again |
| E4 | all | Moving slowly: tap Get out | The pickup comes to a stop, then you're out, as before |
| E5 | all | Get back in, then out again, five times | The same every time, with nothing left behind: no stuck seat, no duplicate controls |
| E6 | all | **The cause:** reverse at full reverse speed, then tap Get out (desktop: F) | It stops within about a second, without lurching forward, and you're out beside the door |
| E7 | all | Reverse slowly, tap Get out, then press Gas straight away | It still stops and you get out. Nothing is left held |
| E8 | all | Get into the pickup from the bike (E2), then look at the bike button, and again after getting out | The bike button says Ride (not "Get off"), whether the bike parked nearby or went back to the Garage. Tapping it does what it says (finding 5) |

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
| U4 | Ph | While steering, drag a finger on the open screen to look around (two fingers at once, so not on Studio's emulator, which has one pointer) | The camera turns. The steering doesn't change |
| U5 | Em, Ph | While driving, tap the phone's button or the call strip | The steering and speed don't jump |
| U6 | all | Drive over a curb and through a junction at the limit | It stays on course, with no sudden turn |
| U7 | all | The drive readout at the end of the drive, before you get out (it shows only while you're seated, in the strip under the driving controls) | Corrections 0, stops 0, fixes 0. A few stalls on mobile data are fine |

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
| M5 | 2P | Player 2 goes to the driver's door | Player 2 sees no Drive prompt there (it shows to the owner only, since M0/M1); the other doors say Get in. Player 2 can't drive it. ("Only its owner drives it" is the server's backstop, not reached in normal play.) |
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
| I3 | all | The logs (master checklist L1, L2 and L3) | No "exceeds 50 character limit"; "Removed invalid attribute" only for the known names; no "Attribute total payload exceeds 1024 bytes" |

## Results

**Only when every Studio row passes** (desktop, emulator and 2 players) does the regression go to
"fixed in Studio, waiting for the phone". It's marked resolved only after the phone run too.

**T&L's Studio runs, 2026-12-19:**
- **The first run, with 51598f9 only, on a blank Studio save.** It passed, but missed the real
  cause, because a blank save has few attributes.
- **The second and third runs, with both fixes (32f3b1f and 51598f9), as the existing player in
  S1.** The setup: Level 10, the bike with its basket and panniers fitted, every Professional
  tool, and $5,000, through the DEV panel and the Garage's own Fit.
  - **That setup alone fills the player's attributes.** In the third run, not even one more
    10-character attribute fitted. In the second, the same setup reproduced the refusal before the
    fix. So these runs played at the limit, which is S2's server side.
- **The emulator:** an iPhone 17 Pro, in landscape, all by tapping.
- **Studio ran at about 6 frames a second in the background**, so game time ran at a third of real
  time. That slows everything evenly and changes no result.
- **A leftover from setting Level 10:** the "Maplewood Professional" card shows, which a real save
  wouldn't.
- **Details:** T&L's note `tl-driving-regression-results.md`, in the shared notes.

**QA's call on the emulator.** The emulator ran the rows that depend on touch or a phone's screen:
the controls on screen, tapping to drive, getting in and out, the test panel, and the phone
opening while rolling. The other rows run the same server and driving code as the desktop, so the
desktop result stands for them in Studio. Your phone run checks every row marked "all" again, on a
real phone.

**QA's call on the 2-player run.** It ran the M rows, the ones that need two players, and I1
for both saves. The other groups' 2-player cells stand on the desktop result, for the same reason:
the same code, and your phone run repeats them.

| Group | Desktop | Emulator | 2 players | Phone (Grind Line Test, version …) | Notes |
|---|---|---|---|---|---|
| S1–S2, O1–O4 Ownership | ✅ S1, S2, O1, O2, O4; O3 partly | – (desktop stands) | – (desktop stands) | ⏳ | **S2:** every row played with the attributes full. The screen's own `DrivingRole` write went through each time (the controls came up), so the screen didn't refuse it. In Slot 1a, after 78b515c, both sides were filled: the server refused after 21 more, and the screen's copy never refused (200 attributes). Everything still worked. **O:** the bike kept its basket and panniers (capacity 4) through riding, getting in, resetting and riding again; the outfit stayed at 7 pieces. **O3:** the Professional tools stayed equipped after driving; doing a job with one is for the phone run |
| B1–B6 The bicycle | ✅ | – (rode and got off on the first run) | – (desktop stands) | ⏳ | Get off: parked upright on the ground. Bring here: parked 5 studs away, on the ground. B6: "Get out of the vehicle first" |
| P1–P6 The pickup | ✅ | ✅ P1–P5 | – (desktop stands) | ⏳ | The old pickup went when a new one spawned, and getting into the new one worked. Sites: Maplewood, LoopWest, the Boulevard. **P6:** parking and clearing work, and an obstacle can be driven by its owner, as the panel was built (the row is corrected) |
| E1–E8 In and out | ✅ E1–E7; E8 ⏳ (new) | ✅ E1–E6 | – (desktop stands) | ⏳ | E1 failed before the fix, on this save, and passed after. Slot 1a: E1 and E3 again on both, and E2 twice on the emulator, with the Garage message (finding 1). E6: stopped and out within 1 s. E7: at −12 and −4.8, nothing left held. **E2 on the emulator:** the bike went back to the Garage, because the road beside the door isn't a safe spot (Q-T6, as intended). But the message saying so is dropped (finding 1) |
| C1–C6 Driving | ✅ C2–C6 | ✅ C1, C3–C5 | – (desktop stands) | ⏳ (C1 with a screenshot) | Pulled away to 43 studs/s; braked to a stop in a straight line; reversed at 12; out of reverse with Gas, smoothly. C6: H, L, Q, E, X and R. **C1 for testers:** "Test saves" covers the drive Reset button on the iPhone in landscape (finding 2) |
| U1–U7 Unexpected steering | ✅ U1–U3, U6, U7 | ✅ U5 | – (desktop stands) | ⏳ (with U4) | U1: straight, 0.5° in 1.2 s. U2: no spin or snap, upright 0.994 or more. U3: no jump. U6: at 50 studs/s over three curbs and two junctions, the heading moved 0.33° at most and it drifted 0.46 studs. U7: corrections 0, server stops 0, control fixes 0, stalls 4 at 6 fps. U5: the heading never moved. U4 needs two fingers: phone only |
| F1–F5 The phone | ✅ | – (desktop stands; the phone run checks the strip on a phone screen) | – (desktop stands) | ⏳ | F3: no change to money. F4: the phone opened with P mid-drive and closed, and the controls still worked |
| R1–R2 Reset | ✅ | – (desktop stands) | – (desktop stands) | ⏳ | R2: the bike was still owned and fitted. Ride is refused indoors ("Step outside", by design) and works outside |
| R3–R5 Rejoin | – | – | – | ⏳ | |
| M1–M8 Multiplayer | – | – | ✅ M1–M3, M5–M8; ❌ M4 | ⏳ | M4: Player 2 got out at over 6 studs/s with no "Wait until it stops" (finding 4). M5 as corrected. M6: the lamp, the horn on Player 2's screen, and driven through Player 2 without moving them (wheels not measured). M7: the bike parked on the sidewalk once, went to the Garage with its message once, then the bike button stayed "Get off" (finding 5). M8: the pickup parked, then Player 2 got out |
| H1–H5 Real touch | – | – | – | ⏳ | |
| I1–I3 Your save | ✅ I1; I3 ✅ for driving | ✅ I1 | ✅ I1 (both players) | ⏳ | I1, at the end of the third run: Level 10, $5,000, 1,345 XP, 0 stars, the same 13 items owned and 14 equipped, 7 pieces worn, and the bike still fitted. Studio never touched your save. **I3:** no driving errors. But Inventory's `Equip_` writes are refused at the limit (master checklist L3), which is tracked there with Executive Development for every department. This regression doesn't wait on it |

**Next in Studio:**
1. ✅ **The recheck after 78b515c and c575e8d** (T&L, Slot 1a, 2026-12-19 late; Studio = disk for
   both; 315 tests pass), as the existing player:
   - **Desktop:** E1 and E3 pass. **S2** passes with both sides full: the server took 21 more
     attributes before refusing, and the screen's copy never refused (200 attributes, about
     7,000 bytes). Getting in, driving, getting out, and the bike on and off all worked, with no
     warnings of either kind. **F1:** the call rang as the strip within about a second, with the
     phone closed and the controls on. **F2:** Answer was accepted, the pin and trail came up, and
     it still drove.
   - **Emulator, by touch:** E1 and E3 pass. **E2 passes twice:** on the Boulevard the bike
     parked on the median's edge (no message due, none shown); on the skills pad, all asphalt, it
     went to the Garage with "No room to park here: it's back in the Garage", still fitted.
   - **I1:** unchanged on both runs. **Logs:** no driving, bike or attribute warnings or errors.
   - **Finding 2's look in a real seat** was done in the 2-player run instead, and passed.
2. **The 2-player run (M1–M8)** (2026-12-19 late; you started it, T&L drove both windows; both
   players set up as in S1; the windows ran at 2–6 frames a second):
   - ✅ M1, M2, M3, M6, M7 and M8. M5 as corrected: the driver's door shows Drive only to its
     owner.
   - ❌ **M4:** finding 4.
   - **Left for your phone:** the passenger's view following smoothly (M4) and the wheels turning
     (M6). Neither can be judged at 2–6 frames a second.
   - **I1:** both saves unchanged, with no driving, bike or attribute warnings.
3. **When findings 4 and 5 are fixed** (if you approve): M4 again in a 2-player run (you press
   Start), and E8 on the desktop.

After that, it's "fixed in Studio, waiting for the phone".

## Findings from the retest

| # | Finding | Owner | Status |
|---|---|---|---|
| 1 | When you get into the pickup from the bike and there's no safe spot beside you, the bike goes back to the Garage (Q-T6, as intended), but the "back in the Garage" message is dropped at that moment, so you aren't told where it went. The safe-parking rule came with Q-T6 (version 87); the message itself is older | T&L | ✅ Approved by you (2026-12-19, late). Fixed in Studio (c575e8d; QA read it): getting in from the bike passes on the bike's message. E2 passed twice on the emulator, with "No room to park here: it's back in the Garage" where nowhere was safe |
| 3 | The screen set `DrivingRole` before turning on the controls, unguarded: on a fuller save it could have left a driver with no controls, like the main bug (QA's code read) | T&L | ✅ Fixed in Studio (78b515c; QA read it) and rechecked ("Next in Studio", step 1). The screen's copy turned out never to apply the limit, so this write couldn't have failed; the guard stays as insurance |
| 2 | Testers only: on an iPhone in landscape, the "Test saves" button covers the drive controls' Reset button | Gameplay | ✅ **Passed in a real seat** in the 2-player run (2026-12-19 late): Player1 in the driver's seat had no Test saves button, Player2 on foot had it, and it came back when Player1 got out. **In Studio** (Gameplay, 2026-12-19 late: TesterController, blob a33651d21f75; on main in 91c0d94; QA read it), waiting for Executive Development's next save. Gameplay checked it in Play by setting DrivingRole by hand, not in a real seat. While you're in a vehicle, as driver or passenger, the button and its panel hide; they come back when you get out, with the panel closed. **Recheck on the emulator once it's in Studio:** (a) open the Test saves panel, then get into the pickup: the panel closes, no button shows, and Reset can be tapped; (b) get out: the button is back and the panel stays closed; (c) the bike doesn't hide it, by design, so check the button covers nothing you need while riding. (a) and (b) passed in a real seat; (c) is a look for your phone |
| 4 | **A passenger can get out while the pickup is moving** (M4). Only the passenger's own screen checks the speed before asking to get out, and on a laggy screen the pickup's speed can read 0 while it moves. The server doesn't check again. There since the pickup first drove (M0/M1, 12-18), not version 87's. Only testers drive today | T&L (a server check proposed to Executive Development) | ⏳ Your call: fix before publishing, or publish with it open (QA recommends fixing it first). Then M4 again in a 2-player run |
| 5 | **The bike button stays "Get off" after getting into the pickup from the bike** (M7), so the first tap only brings the button up to date. Getting in parks the bike or sends it to the Garage, but doesn't tell the screen. New with version 87's bike change (Q-T6, a3cc09c). Testers only today | T&L (fix proposed) | ⏳ Your call. Then E8 |

**Seen in the 2-player run, not driving faults** (for later):
- riding up to the driver's door once offered the rear door's Get in, though the driver's door was
  nearer;
- an open chat bar covers the top of the bike button;
- in Studio only, the DEV panel covers the ride request card's Allow button.

Write the failing row's number and what happened in Notes.
