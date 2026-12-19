# Vehicle Gameplay M0 and M1: development report (2026-12-18)

**Status: development accepted (2026-12-18). Final QA approval waits for your own test of the
pickup, on your phone too, and for your approval of its lamps and seats.** The follow-ups you asked
for are [below](#follow-ups-after-your-review-2026-12-18). Your first phone test (2026-12-18): it
drives well, but was easy to lose control at speed, so the handling was retuned (follow-up 7).
After the second, the turning circle was too wide, so the steering was loosened (follow-up 8).
Your third phone test (Grind Line Test version 70): "much better. the speed and turning radius
work so much better". **You then approved the pickup's driving and handling as the standard
(2026-12-18)**; a test locks the settings. The lamp and seat pictures were sent to you again for
review. No other vehicle is converted until you approve the next phase. The plan is
[VEHICLE_GAMEPLAY_PLAN.md](VEHICLE_GAMEPLAY_PLAN.md).

Nothing here touches pay, XP, money, the Garage, saved vehicles, jobs, Maplewood, the bicycle or
Server Authority (still off). There are no prices, purchasing, fuel, maintenance, insurance, damage,
career restrictions or commercial qualifications.

## What was built

**M1: the standard work pickup drives** (`GrindLineAssets.WorkPickup`, approved 2026-12-18).

| Part | File | What it does |
|---|---|---|
| The driving step | `src/shared/Util/Chassis.luau` | Pedals and steering to speed and turn: automatic gears (hold the brake at a standstill to reverse), easing in and out, less steering at speed, full lock from the wheelbase and turning circle |
| The pickup's figures | `src/shared/Config/Vehicles.luau` (`DRIVEN.WorkPickup`) | Handling, wheels, seats, camera, lamps and sounds. Kept apart from the owned-vehicle list, so nothing can be bought or saved |
| The server | `src/server/Services/DrivingService.luau` | Rigs the vehicle, seats, doors, ride requests, parking, reset and recovery, and the checks |
| The driver's device | `src/client/Controllers/DrivingController.luau` | Drives it, the camera, lamps, engine and horn, keyboard, gamepad and phone controls |
| Remotes and collisions | `src/shared/Net.luau`, `src/server/Services/CollisionService.luau` | Four driving remotes; the "Vehicles" collision group, which passes through people and riders |

**M0: the private test panel** (`DriveTestService.luau`, `DriveTestController.luau`).
- It runs only in Studio and in Grind Line Test. It does nothing in the live game.
- In Grind Line Test it shows only for the accounts in ServerStorage's `DriveTesters` attribute
  (user ids, separated by commas). That setting is server-only and isn't set yet: it's your choice
  who tests.
- Testers can:
  - spawn the pickup beside them;
  - reset or remove it;
  - go to 14 test sites;
  - park up to three test obstacles.
- A readout shows:
  - speed and the limit;
  - what moves the vehicle (this device, the driver's device, the server, or parked);
  - ping;
  - corrections, server stops and control fixes;
  - frame time.
- Test vehicles are never saved. They go when the tester leaves, and every action is logged.

## How it drives

- **Control:** the driver's device moves the vehicle and the server checks it. The server stops
  the vehicle (it never drags it back) if it jumps or goes over its limit three checks running.
  If the driver's device loses control of it, the server gives control back.
- **Physics:**
  - springs at each wheel, the road's grip and the turning are forces that Roblox applies on every
    physics step, so a slow frame doesn't weaken them;
  - each axle's springs carry its own share of the weight, so the body rests level;
  - all of these forces are limited, so a vehicle can't ram, launch or push another.
- **People:** vehicles pass through people and riders, and brake gently for anyone in the path.
- **Seats:**
  - the owner drives;
  - others ask with "Get in" and the owner allows them, or not, from a card;
  - the middle back seat is reached through either back door;
  - the doors of a moving vehicle don't open.

## Tested in Studio (2026-12-18)

| Check | Result |
|---|---|
| Parked, then the driver gets in | Steady at its designed ride height; nose level on flat ground (0.00°, was −4.35° before the fix below) |
| Gas | About 12 studs/s² (top speed 60 in about 5 s), as planned |
| Turning at full lock | Rear axle on 21.4 at a crawl and 25.2 at 12 studs/s (25.5 expected): the same model the turning checks use |
| Reverse | Hold the brake: backs at 15 studs/s with the reversing lamps on |
| Lamps | Head, tail, brake (with the third brake lamp), reversing, signals and hazards all work and reach other players |
| Engine and horn | Both play and are heard |
| Getting out | Parks; the player stands at the door; the camera, controls and jumping come back |
| A teleport cheat (60 studs) | The server stopped the vehicle; the reset key then put it back safely |
| Into a parked test pickup at 9 mph | Stopped and stayed upright; no launch or spin; the parked one didn't move |
| Into a low stone wall at 20 mph | Stopped and stayed upright |
| As a passenger | The vehicle stays parked; normal camera; only "Get out" shown |
| Bad connection (Studio's 3G preset: about 400 ms ping, jitter, 0.5% loss) | Drove normally: no corrections, no false server stops, the driver's device kept control |
| Phone (iPhone 17 Pro emulated, landscape, touch) | Steering slider, pedals, signal, lamp, horn and reset buttons, and Get out, all clear of each other and of the game's own buttons (after the fixes below) |
| Unit tests | 285 passed |

**Driving clearance against the turning checks.** I reran `vehicle-clearances.luau` with the pickup's
real figures: wheelbase 13.44 and turning radius 25.3. The checks had used the plan's heavy-duty
pickup, 14.0 and 24.
- Into a 10-wide space between two parked pickups, it needs a 38.8 aisle forward and 22.0 backing.
  That is less than the 39.6 and 23.5 checked.
- Backing in at a 10-wide door needs a 27.3 apron (32.5 checked).
- A forward entry through a 10-wide car door in one move needs a 42.8 apron, 0.7 more than the 42.1
  checked. A driver who shuffles once needs less.

## Fixed during testing

- **Studio runs this place at about 7 frames a second.** The first version pushed the vehicle
  once per frame, so it sank and bounced. Driving now uses engine forces that don't depend on frame
  rate, which phones that drop frames need too.
- **The nose sat 4.35° low.** The cab end is heavier, so each axle's springs are now sized for
  its share of the weight.
- **Seats** were under the windscreen's slope and too high, so heads came through the roof. Arms
  also showed through the doors (avatars are about 4 ft across the arms; the cab is about 5.6
  inside). The seats moved back under the flat roof, lower, and in from the doors.
- **The two middle seats had doors on top of each other.** The middle back seat now has no door of
  its own.
- **On a phone:**
  - "Get out" sat on the Gas pedal, so it moved to the top corner;
  - the game's phone button covered part of the Gas pedal, so the pedals now slide left of it when
    they would overlap;
  - the phone turned the default thumbstick back on when a call rang, so it now stays off while
    seated;
  - the test readout fits the space between the HUD and Get out.

## Follow-ups after your review (2026-12-18)

You accepted development and are holding final QA until you've driven the pickup. Before any other
vehicle is converted, you asked for the six things below. All are done and tested in Studio. No other
vehicle was touched.

### 1. Calls no longer cover the driving controls

- **Before:** on a phone, a call raised the phone at the bottom middle of the screen. Its "Bigger
  phone" and "Rotate" buttons sat over the steering slider, and a bigger phone covered everything.
- **Now, while you drive:**
  - the call shows as a slim bar at the top: the caller, the pay and the job, with **Decline** and
    **Answer**;
  - the phone stays down, so every driving control stays clear and keeps working;
  - Answer starts the job as usual, and Decline declines it;
  - if you get out while it's still ringing, the phone comes up as it does on foot.
- Passengers and players on foot get the phone as before.
- **Tested** on the emulated iPhone 17 Pro, driving:
  - the bar sits between the HUD and Get out and covers no control;
  - Answer accepted a Car Wash call: the server recorded it as accepted, the job started, and the
    driver kept control;
  - the job's Quit button sits clear above the ◀ button.
- **My own cards moved too.** The ride-request card and the driving notices now sit above the
  steering slider, left of the buttons. On a short screen (a phone held sideways) the card is slimmer
  and the notice goes under it. Checked with both showing: nothing overlaps.
- This needed a small change in `PhoneController.luau` (the phone's code, not part of my work), made
  at your request.

### 2. The DEV panel

- It only ever runs in Studio, as before. It never appears in Grind Line Test or the live game, and
  the server ignores its requests there, so only people in your Studio can use it.
- **On a touch screen** it now starts folded, as a small "DEV · tap to show" tab at the left edge,
  clear of the thumbstick, the jump button and the phone.
- **While you drive** it's hidden. It comes back when you get out.
- This needed a small change in `DevPanelController.luau` (not part of my work), made at your request.
- The driving test panel is the one testers use in Grind Line Test. Who gets it, and how to add
  them, is in [VEHICLE_TESTING_GUIDE.md](VEHICLE_TESTING_GUIDE.md).

### 3. Studio's frame rate (report only: nothing changed)

Measured with the MicroProfiler and Roblox's scene analysis, in a Studio play test at the Maplewood
spawn, in Studio's normal 1411 × 741 view.

| Finding | Measured |
|---|---|
| Studio's play test runs at about 9–10 fps | GPU time 98 ms a frame (86–109 ms over 64 frames). The main thread waits about 80 ms of each frame for the graphics card ("Present") |
| The graphics card is the limit, not the game's code | Scripts under 1 ms a frame on the main thread; physics step 1.9 ms; heartbeat 1.3 ms |
| **Shadows are the largest cost** | At the spawn the camera sees 0.7 M triangles in 269 draw calls, but the shadow pass draws 24.1 M triangles in 2,313 draw calls. With shadows switched off for one reading (in my test only, put back at once), GPU time fell from about 100–136 ms to 41.5 ms |
| Much of it is there whatever you look at | Looking at the empty sky: 57 ms of GPU time, with 9.4 M shadow triangles in 1,809 draw calls. At the ground: 77 ms. At the town: 105–112 ms |
| Studio's quality setting multiplies it | Studio's play quality is at its maximum (level 21). The same view and window in Edit mode (Studio's quality level 1): 4.1 ms of GPU time and 59.5 fps |
| This computer's graphics | Intel's integrated graphics in a Core Ultra 7 155U (a low-power laptop chip), on mains power, Balanced power plan |
| Screen effects cost little | Bloom, sun rays, colour correction and the atmosphere switched off together (test only): no measurable change |
| More scenery than on 14 December | Maplewood from above: 15.9 M triangles and 1,442 draw calls (10.2 M and 921 then). The 14 December review measured about 31 ms of GPU time; today's 98 ms is about three times that. Shadow triangles are similar (21.6 M then, 24.1 M now), so the added scenery and the shadow pass's draw calls are the likely difference, but these figures alone don't account for all of it |
| Lights | 494 lights on. 43 cast shadows (38 in Maplewood, 5 in the apartment), 11 of them within 150 studs of the spawn. The shadow maps hold 281 MB of graphics memory |
| What the client loads | 147,130 instances and 44,983 parts at the spawn: the streaming minimum of 3,000 studs keeps almost the whole map loaded |

What it means:
- Phones choose their graphics quality automatically, so Studio's 9 fps isn't a phone number. Your
  phone's readout is the real measure.
- In Studio's play test the server runs in the same program and slows with it (its heartbeat ran at
  about 11 a second). The driving step allows at most 0.1 s a frame, so at Studio's frame rate the
  pickup speeds up at about 60% of its real rate. Judge the pickup's feel on the phone, not in
  Studio.
- Studio's play quality is a Studio setting (Studio Settings → Rendering, Quality Level), not part
  of the game. I haven't changed it or anything else.
- Options for later, your decision: the 14 December review's item 5 (no shadows on small objects
  inside buildings that sunlight never reaches; the tree-line shadows stay), and a look at the 43
  shadow-casting lights.

### 4. The B2 movement pull-back

- B2 ([BUG_2026-12-14_MOVEMENT_PULLBACK.md](BUG_2026-12-14_MOVEMENT_PULLBACK.md)) came from Server
  Authority correcting players during connection slow-downs (200 ms to 2.6 s) and a phone freeze. It
  was resolved on 15 December by turning Server Authority off. It is still off, and the vehicles
  don't use it.
- **On foot:** nothing in the driving code corrects or moves players, except putting them at their
  door when they get out and moving testers to a test site. Walking speed goes back to normal (16)
  when they get out (checked).
- **Driving:** the server's checks never drag a vehicle back, but they can stop it where the server
  last saw it. I found one way that could look like B2: after a connection stall of more than about
  half a second at 60 studs/s, the catch-up would have looked like a jump, and the server would have
  stopped the pickup behind where the driver saw it.
- **Fixed:** when the driver's device hasn't sent a fresh position for more than a quarter of a
  second, the check now waits. The next check allows for the whole time since, and never more than
  the vehicle could really drive in it, so a cheat gains nothing. The readout counts these waits as
  "stalls", and only while the vehicle is moving.
- **Tested** with Studio's network settings (500 ms delay plus up to 500 ms jitter, twice for a
  second while driving): 0 corrections, 0 server stops, 0 control fixes, "moved by this device"
  throughout. The longest stall in that run was 0.32 s at about 20 studs/s (Studio's frame rate kept
  the speed down), which the old check would also have let through. So the run shows the new check
  doesn't get in the way; the stop it prevents is shown by the arithmetic above, not reproduced.

### 5. Also fixed: spawning across a kerb

At the Boulevard test site, Spawn put the pickup half onto the planted median. Its collision boxes
cleared the kerb, but the body rested on a tree's trunk and wouldn't move. Spawn, reset and the
test sites now only put a vehicle down where the wheels on each side are within 0.35 studs of the
same height. At the same spot it now goes down in the lane.

### 6. Testing guide

[VEHICLE_TESTING_GUIDE.md](VEHICLE_TESTING_GUIDE.md) covers:
- opening the private test panel;
- adding testers;
- your phone drive through Maplewood, Westbridge and Motor Row;
- 17 two-player tests: passengers, ride requests, seat ownership and vehicle collisions.

Unit tests: 285 passed.

### 7. Handling retuned after your phone test (2026-12-18)

*Its steering was loosened after your second test: see section 8. The rest stands.*

Your test: it drives well, but "it is easy to lose control" at speed. You approved this retune for
the standard work pickup only. Nothing else changed: no other vehicle is converted until your final
approval.

**Why it was easy to lose control.**
- The pickup reached 60 studs/s (about 41 mph), more than twice Maplewood's traffic (26) and the
  bicycle (26).
- The steering stayed sharp at speed. At 40–50 studs/s a full turn of the wheel still swung the
  truck around at about 53 degrees a second, as fast as at 30.
- The truck never slid: its grip is far above anything the steering asks for. So "losing control"
  was the speed and the sharp steering, not drifting.

**What changed** (the pickup's figures in `Config/Vehicles`; measured with
`lune run tools/drive-check/handling`, at 60 frames a second):

| | Before | Now |
|---|---|---|
| Top speed | 60 studs/s (about 41 mph) | **50** (about 34 mph) |
| 0 to the top | about 5 s | about 5 s (half speed at 2.5 s) |
| The start | the pull at a standstill 1.2 × its average | **1.1 ×**, and the gas comes on over 0.3 s, so a tap is never a lurch |
| Full brake | 32 studs/s², at once | **26**, coming on over 0.15 s; from 50 it stops in about 43 studs, in 1.7 s |
| Reverse | 15 studs/s | **12** (about 8 mph), for parking and backing onto docks |
| Steering at walking pace | 89% of full lock at 10 studs/s | **all of it** (parking, docks and yards) |
| Steering at speed | 53° a second at 50 (a straight-line cut in lock) | **23° a second** at 50: the lock eases off progressively as the speed rises, so a turn never pulls sideways harder than about 20 studs/s² |
| The phone's slider | even all the way | **finer in the middle**: halfway along steers 28%, a quarter 7%; a thumb resting within 5% of the middle steers nothing |
| Letting go | back to straight in about 0.37 s | about 0.4 s, settling in gently at the end, never past the middle |

| Speed (studs/s) | 10 | 20 | 30 | 40 | 50 |
|---|---|---|---|---|---|
| Turn rate before | 23°/s | 39°/s | 50°/s | 54°/s | 53°/s |
| Turn rate now | 27°/s | 48°/s | 38°/s | 29°/s | 23°/s |

**How each of your checks is met:**
- *Smooth as the speed changes:* the lock allowed changes gradually with speed, by at most 1% for
  each 0.1 studs/s. Holding the wheel over while slowing, the steering grows back no faster than
  its own rate.
- *Not sluggish:* half speed in 2.5 s, and full lock below about 15 studs/s.
- *Letting go of the slider:* the steering eases back to straight in about 0.4 s.
- *Braking:* fully on within 0.15 s; a 0.1 s tap at 30 takes off only 1.5 studs/s.
- *Reverse:* 12 studs/s at most.
- *No pulling, drifting or sudden hard turns:*
  - the slider's dead zone stops pulling;
  - the grip holds the truck to its path;
  - each frame's steering change is capped.

**Each vehicle its own character (your rule).** Every figure is now its own setting in each
vehicle's `handling`, explained in `Util/Chassis`:
- **speed:** `topSpeed`, `reverseSpeed`;
- **acceleration:** `accelTime`, `launch`, `throttleRamp`;
- **braking:** `brakeDecel`, `brakeRamp`, `coastDecel`;
- **steering:** `steerTime`, `touchSteerTime`, `returnTime`, `steerCurve` (the slider's feel),
  `cornerGrip` (how the lock eases off at speed).

The phone's slower steering used to be a fixed 1.3 times, written into the controller. It is now
the pickup's own `touchSteerTime`. The checks in `Vehicles.checkDriven` keep each figure in a
sensible range. The server's speed limit follows the top speed (now 62).

**Tests:** the unit tests cover every point above (287 pass). In Studio (copied in after version
67, unsaved until the next save):
- it drives with no script errors, and the readout shows the new limit, 62;
- holding Brake brought it to a stop, with 0 server stops and 0 stalls.

Studio ran at about 7 frames a second (148 ms a frame), and the truck gathered speed at about a
third of its real rate. Studio's physics runs in slow motion when frames are that slow, which is
the likely cause, but a timing check to confirm it timed out. Your first phone test reached full
speed, so the phone doesn't have this slowdown. The phone is the real check of the feel.

### 8. Steering loosened after your second phone test (2026-12-18)

You published section 7 and reported: "the turning radius is really bad now". Two of its settings
added up:
- the lock eased off from about 15 studs/s, so at 30 even the slider all the way over needed a
  45-stud circle (35 before the retune);
- the slider's finer middle was too strong: halfway along steered only 28%, so a part-way thumb
  turned very wide at every speed (an 85-stud circle at walking pace, 50 before).

**What changed** (only `cornerGrip` and `steerCurve`; everything else in section 7 stays):

| | First tune | Section 7 | Now |
|---|---|---|---|
| `cornerGrip` (studs/s²) | (none) | 20 | **30** |
| `steerCurve` | even | 1.7 | **1.3** |
| Slider a quarter / half / three quarters | 25% / 50% / 75% | 7% / 28% / 59% | **13% / 38% / 67%** |
| Full lock up to | (89% at 10) | about 15 studs/s | **about 20 studs/s** |

Turning circle (rear axle, studs) with the slider all the way over:

| Speed (studs/s) | 10 | 20 | 25 | 30 | 40 | 50 |
|---|---|---|---|---|---|---|
| First tune | 24.8 | 29.1 | 31.7 | 34.7 | 42.5 | 54.3 |
| Section 7 | 21.5 | 23.9 | 32.0 | 45.1 | 80.0 | 125.0 |
| **Now** | **21.5** | **22.0** | **24.3** | **30.9** | **53.4** | **83.3** |

- **Town corners:** up to 30 studs/s it now turns tighter than either earlier setting.
- **Top speed:** at 40–50 the steering stays gentler than the first tune's, which you found easy to
  lose control with. The turn rate at 50 is 34° a second (first tune 53, section 7 23).
- **Part-way slider:** halfway along at 30 studs/s now needs an 86-stud circle (first tune 72,
  section 7 165).

**Tests:** 287 pass. The checks now ask for nearly all the lock at 20, a 25-stud corner at 25, and
a turn at the top speed between 30° and 40° a second. The new figures were copied into Studio's
`Config/Vehicles` (see the save notes); they reach your phone when you publish.

**Your phone test of it** (Grind Line Test version 70, 2026-12-18): "much better. the speed and
turning radius work so much better".

## For your approval: the pickup's lamps and seats

The pictures are `captures/vehicle-library/pickup-lamps-front.jpg`, `pickup-lamps-rear.jpg`,
`pickup-seats-side.jpg`, `pickup-seats-inside.jpg` and `pickup-seats-top.jpg`.
- **Lamps:**
  - headlamps, with amber signals below them;
  - at the back, tail lamps (red signals), reversing lamps below them, and the third brake lamp on
    the cab;
  - a headlight beam lights the road ahead at night.
- **Seats:** five in the crew cab:
  - two in front, 0.7 either side of the middle;
  - three in the back, at 0.6 either side and the middle;
  - all 2.7 up, with heads 0.3 under the roof.

  The windows are painted on, so no one inside shows, and nothing sticks out. Neighbours' arms
  overlap inside the cab, out of sight.

## Found for other areas (not changed)

- **The phone and driving on a phone screen:** resolved at your request (follow-up 1).
- **Studio notes:**
  - the Assistant's code runner resets a scripted camera after each run, so a camera seen in
    Studio tests that way isn't the game's;
  - the Assistant can't fetch files from this computer (its web allowlist blocks localhost).

## Not tested yet

- **Two or more real players:** ride requests, passengers seeing the driver's movement, and two
  vehicles bumping. Studio's single-player test can't show these. The tests are written up in
  [VEHICLE_TESTING_GUIDE.md](VEHICLE_TESTING_GUIDE.md), section 5.
- **A real phone:** the emulator shows the layout, not how the controls feel.
- **Manoeuvres at the sites:** driving into Motor Row's spaces, doors and docks by hand. This is part
  of your playtest.

## Next

1. Your approval of the lamp and seat pictures (or changes).
2. Who tests in Grind Line Test: their user ids go in ServerStorage's `DriveTesters` attribute
   ([VEHICLE_TESTING_GUIDE.md](VEHICLE_TESTING_GUIDE.md), section 2).
3. Your playtest of the pickup, on a phone too. Only then are the other vehicles converted, in the
   plan's order.
