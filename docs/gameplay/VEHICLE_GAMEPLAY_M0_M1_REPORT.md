# Vehicle Gameplay M0 and M1: development report (2026-12-18)

**Status: built and tested in Studio; waiting for your approval of the pickup's lamps and seats and
for your own playtest.** No other vehicle is converted until you approve. The plan is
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

- **The phone and driving on a phone screen.** When a call rings, the call card comes up in the
  middle of the screen. Its "Bigger phone" and "Rotate" buttons sit over the steering slider. It
  would help if the phone kept its card clear of the driving controls while the player drives. The
  card's Answer and Decline buttons are reachable.
- **Studio notes:**
  - the Assistant's code runner resets a scripted camera after each run, so a camera seen in
    Studio tests that way isn't the game's;
  - the Assistant can't fetch files from this computer (its web allowlist blocks localhost).

## Not tested yet

- **Two or more real players:** ride requests, passengers seeing the driver's movement, and two
  vehicles bumping. Studio's single-player test can't show these. Grind Line Test with a second
  account can, once `DriveTesters` lists both.
- **A real phone:** the emulator shows the layout, not how the controls feel.
- **Manoeuvres at the sites:** driving into Motor Row's spaces, doors and docks by hand. This is part
  of your playtest.

## Next

1. Your approval of the lamp and seat pictures (or changes).
2. Who tests in Grind Line Test: their user ids go in ServerStorage's `DriveTesters` attribute.
3. Your playtest of the pickup, on a phone too. Only then are the other vehicles converted, in the
   plan's order.
