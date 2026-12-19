# Vehicle Gameplay Development Plan

**Status: approved 2026-12-18 for M0 and M1** (your decisions below). **M0 and M1 are built and
tested in Studio** ([the development report](VEHICLE_GAMEPLAY_M0_M1_REPORT.md)). **The work
pickup's driving and handling were approved on 2026-12-18 as the standard**, after your phone test
of Grind Line Test version 70; the settings are locked by a test. No other vehicle is converted
to driving until you approve the next phase.
- **Measured:** read from Grind Line Test after version 58 on 2026-12-18.
- **Proposed:** a recommendation or a starting figure. Where your decisions below differ, they win.

No prices, purchasing, fuel, maintenance, insurance, vehicle damage, career restrictions or
commercial driving qualifications are in this plan: they belong to Level 11–20 gameplay
development. The Cruiser Bicycle system isn't changed unless a compatibility issue is found and you
approve the change. Server Authority stays off.

## Your decisions (2026-12-18)

**Approved to proceed with M0 and M1.**

**Handling and camera:**
- arcade-style handling, with realistic differences between vehicle types;
- automatic transmission;
- third-person driving as the standard camera; first-person waits for proper cab interiors.

**Network:**
- the driver's device controls the vehicle, with checks on the server;
- Server Authority stays off for now.

**People and vehicles:**
- vehicles pass through pedestrians and bicycle riders, with gentle automatic braking;
- **soft** vehicle-to-vehicle collisions with no damage. Collision forces are limited, so a
  vehicle can't deliberately ram, launch or push another player's vehicle.

**Passengers and security:**
- the owner controls who may get in. Later: Friends, Everyone or Nobody, with the driver's
  permission as the default;
- a passenger can't take control without the owner's authorization;
- no theft, unauthorised spawning or duplication;
- seats match the real vehicle.

**Also in the shared framework:**
- safe recovery when a vehicle is overturned, stuck or outside the playable area;
- getting in and out never leaves anyone trapped in a building or another vehicle;
- each vehicle's own acceleration, braking, steering and reverse speed;
- a smooth camera with no excessive shaking, set farther back automatically for larger
  commercial vehicles;
- phone driving controls that show only while driving;
- the phone, navigation and Grind Line notifications still work while driving;
- disconnects, respawns and abandoned vehicles handled;
- no needless physics on dealer, parked or display vehicles.

**Who:** the Transportation & Logistics session manages both the vehicle library and the shared
driving framework. Model preparation and gameplay code stay separate (modular) and documented. It
coordinates Studio access and saves with the other sessions.

**M0 and M1 include:**
- the framework's foundations and the vehicle configuration;
- the private developer test panel;
- the standard work pickup as the benchmark, with working wheels, steering, braking, reverse,
  lights, seats, sounds and camera;
- desktop, tablet, phone and gamepad controls.

**Before the final pickup:** the proposed lamp parts and passenger seat positions go to you as
pictures for approval. You'll send the testers' names privately.

**Your phone test of the pickup** comes before any other vehicle. Tested and reported:
- driving round Maplewood and Westbridge;
- acceleration and braking response;
- parking and reversing at low speed;
- tight turns and junctions;
- hills, kerbs and driveways;
- getting in and out;
- passengers;
- streaming and who controls the vehicle;
- pull-backs and rubber-banding;
- performance with several vehicles driving;
- recovery when stuck or overturned.

**Actual driving clearance** is checked against the earlier calculated turning checks. Matching the
theoretical turning circle doesn't by itself prove a manoeuvre works.

**Then:** a development report for M0 and M1, and your playtest approval before any other vehicle
is converted.

## The plan in brief

1. **No motor vehicle can be driven yet.** Only the Cruiser Bicycle is playable. The newer library
   models are ready for driving (separate wheels, invisible collision boxes, a driver's seat
   point). The day cab and the academy's pup trailer need model work first.
2. **One shared driving system**, with each vehicle's handling set in `Config/Vehicles`. It extends
   what already works for the bicycle: ownership, one vehicle out per player, safe parking, the
   Garage, speed limits and cargo.
3. **Arcade-realistic handling.** One invisible body is driven by the driver's own device. It turns
   on the vehicle's measured turning circle, the same figure every yard, dock and junction was
   checked with. The wheels, suspension and body lean are animated. No wheel physics: that is
   what makes heavy trucks wobble and stutter online.
4. **Built against pull-backs from day one.** The driver's device moves the vehicle, and the server
   checks it with generous margins. The server never drags a moving vehicle back. This is the
   opposite of what caused the B2 pull-backs.
5. **The standard work pickup first**, through to your phone test. Then cars, vans, box trucks,
   specialist trucks, tractors and, last, tractor-trailers.
6. **A private test panel**, so testers can spawn, switch, reset and remove vehicles at the test
   sites. It never touches anyone's progress, money or saved vehicles.

## 1. Current vehicle audit (measured)

### 1.1 What can be driven today

**Only the Cruiser Bicycle.** It is the "Carried" mount: the character moves the bike, and the
server sets its speed. No motor vehicle can be driven, and there is no driving code. The "Seated"
mount (a driven body with seats) is described in `Config/Vehicles` but not built (Milestone 11.5
left it for "when the first car comes").

**What already exists and will be reused:**

| System | What it already does | Reused for |
|---|---|---|
| `VehicleService` (server) | Ownership through the item catalog; one vehicle out per player, never a copy; safe spots to bring out and park; putting away; a rider check 4 times a second; getting off on death, leaving or starting on-foot work | The same rules for driven vehicles |
| `MovementService` | The only place speed is set; each vehicle's speed limit for the anti-cheat | Each vehicle's limit, checked on the vehicle |
| `Config/Cargo` | Built-in load space and fitted accessories, for any vehicle | Pickup beds, van and truck cargo |
| Garage app | Lists the player's vehicles, brings one out, puts it away | Driven vehicles |
| `TrafficController` | Maplewood's traffic: wheels that turn, front wheels that steer, brake lights, turn signals, engine sound, less detail far away | The same effects on player vehicles |
| `CollisionService` | Players pass through each other (your call, 2026-12-12) | The rule for vehicles and people (section 5) |
| `RateLimiter`, `VehicleRules` | Limits on how often a player can ask; the parking-spot checks | Spawning and parking |

### 1.2 Vehicle by vehicle

All library vehicles are static today: anchored, no seats, no joints, no lights and nothing that
runs.
- **Ready:** the model needs no changes before it is rigged for driving. Rigging adds the seats,
  joins the parts and lets the wheels turn, all when a driven copy is spawned (section 2.10).
- **Model work:** the model must change first. Those changes are made by the vehicle library
  session and shown to you for review.

| Vehicle | Used today | Wheels | Collision | Driver's seat point | Other points | Readiness |
|---|---|---|---|---|---|---|
| **Standard work pickup** (`WorkPickup`) | Commercial Motors display | One tyre and one hub per corner | 2 invisible boxes (cab, bed) | Yes, left, 3.4 up | — | **Ready.** Needs passenger seat points and lamp parts; the rear wheels carry front-wheel names (a naming fix) |
| Heavy-duty pickup (`HeavyDutyPickup`) | Display | Per corner, dual rear wheels | 4 parts collide | Yes | — | **Ready**, as the work pickup |
| Utility truck (`UtilityTruck`) | Display | Per corner, dual rear wheels | 4 parts collide | Yes | — | **Ready.** 75 parts, but only 4 collide, so it costs no more physics than the others |
| Courier van (`CourierVan`) | Display | Per corner | 1 invisible box | Yes | — | **Ready.** Its paint mask still waits to be uploaded |
| Box truck, refrigerated box truck (`BoxTruck`, `RefrigeratedBoxTruck`) | Display | Steering wheels per side; dual drive wheels, one part a side | 2 parts collide | Yes | — | **Ready to drive.** Loading needs a roll-up door part (the door is drawn on the box) |
| Flatbed tow truck (`FlatbedTowTruck`) | Waiting for your approval | Per side | 4 parts collide | Yes | Deck tilt pivot, deck load, winch hook, wheel lift | **Ready to drive.** Its towing points are in place |
| Sleeper tractor (`SleeperTractor`) | Travel Center and Commercial Motors | Per side, tandem drive axles | 2 invisible boxes (cab, frame) | Yes | `FifthWheel` | **Ready**, including coupling |
| 53-ft dry van (`DryVan53`) | With the sleeper | Per side, tandem | 1 invisible box (the box) | — | `KingpinPoint`; landing gear in separate parts | **Ready**, including coupling |
| Sleeper rig (`SleeperRig53`) | Travel Center displays | As the two above | 3 invisible boxes | Yes | The fifth wheel and kingpin meet exactly | **Ready** (the tractor and trailer above, joined) |
| Day cab tractor (`AcademyDayCab`) | Academy, Junction, Commercial Motors | **One mesh: wheels not separate** | The whole mesh collides | No | No fifth wheel | **Model work:** cut the wheels per side, add a collision box, a seat point and a `FifthWheel` (approved size kept) |
| 28-ft pup trailer (`AcademyPup`) | Academy, Junction, Commercial Motors | **One part for all wheels** | **38 parts collide** | — | No kingpin point | **Model work:** wheels per side, one collision box, a `KingpinPoint` |
| Day cab + pup (`AcademyFleetRig`) | Academy, Junction | As those two | 40 parts collide | — | — | As the day cab and the pup |
| Academy box truck (`AcademyBoxTruck`) | Parked at 5 businesses | One part per axle | 12 parts collide | — | — | The older copy. The playable-ready `BoxTruck` replaces it for driving |
| Traffic sedan and SUV (`ReplicatedStorage.Vehicles`) | Maplewood traffic | Per corner, welded | None | No | — | **Model work** when Economy Motors' and Premier Automotive's dealer copies are made: collision boxes and seat points (not built yet) |
| Lifted pickup, cargo van (traffic `Pickup`, `Van`) | Traffic; parked props | Per corner, welded | None | No | — | Not planned for driving: the van was rejected from the active collection, and the lifted pickup is a later premium vehicle |
| Vehicle pack originals (`ServerStorage.VehicleDrafts`) | Not used | Physics joints | Physics chassis | `VehicleSeat` | — | **Not used.** 900–1,900 instances a set, each with 40–70 of the pack's own scripts and the physics-joint suspension this plan avoids (section 2.2). Kept as reference |

**Outside this plan:**
- The forklift and the pallet jack: forklift driving was approved for exploration only.
- The cargo bike: a bicycle, so it keeps the bicycle's "Carried" mount. Bicycle mechanics aren't
  changed.
- The 48-ft trailer: not built yet (library section 2.2).

### 1.3 Limits of the generated meshes

| Limit | Effect on driving | What it takes |
|---|---|---|
| **Lamps are painted into the body's picture** | They can't light up | Thin lamp parts over each headlight, tail light, reverse light and indicator. They glow only when lit and look like the lens when off. Shown to you for each kind before use |
| **No separate doors** on the generated bodies (courier van, box trucks, tractors) | Doors can't open | Not needed to drive: the driver gets in at the door with no door animation. Loading and delivery work will need door parts drawn over the body (an appearance change, for your review) |
| **No cab interior; the glass is part of the picture** | The driver can't be seen inside, and there is no first-person cab view | Third-person driving, as you asked |
| **Paint masks not yet uploaded** | Repainting a driven vehicle would tint the glass and lamps too | The upload route you need to enable in Studio (library section 14); until then vehicles stay factory white |
| **One body mesh** | The whole body leans and pitches as one | Fine for a slight lean and dip |
| **Box-shaped collision** | Corners clip slightly short | Fine at these sizes |
| **Customisation later** | Separate wheels per corner allow wheel and rim variants; paint and liveries already work by tag | No change to plan now |

## 2. The shared driving system (proposed)

### 2.1 Principles
- **One system.** A new vehicle is a `Config/Vehicles` entry plus a playable-ready library model;
  no per-vehicle driving code.
- **Arcade-realistic.** Easy to pick up, smooth, forgiving. Trucks feel big and heavy without
  being hard work.
- **Pull-back-safe from the start** (section 2.3).
- **Extend, don't replace:** `VehicleService`, `MovementService`, `Config/Vehicles`,
  `Config/Cargo`, the Garage. The bicycle's "Carried" path stays exactly as it is; driving is the
  new "Seated" path beside it.
- **Approved models stay as approved.** The driven copy is the library model, rigged when it is
  spawned. Display copies never change.

### 2.2 How a vehicle moves

**The body.** The model's invisible collision boxes are joined into one physics body. It collides
with buildings, kerbs, fences, other vehicles and the ground, so it can't drive through a wall.
Gravity is real.

**Driving it.** Each frame the driver's device sets the body's speed and turn:
- **Speed** eases toward what the pedals ask for. Each vehicle has its own acceleration, braking,
  top speed and reverse speed. Holding the brake at a standstill reverses.
- **Steering** follows the vehicle's own wheelbase and turning circle, the `Wheelbase` and
  `TurnRadius` already recorded on every model. At full lock a pickup turns on 25.3 and a box truck
  on 36, exactly the figures the truck simulator used for every yard, dock and junction. So
  anything checked there works when driven.
- Steering eases in and out with no twitch, and turns less at speed, so phones stay steady.
  Since 2026-12-18 the lock eases off progressively with speed, by the sideways pull a turn may
  ask for (`cornerGrip`), and the phone's slider is finer in the middle.
- **Each vehicle's own character** (your rule, 2026-12-18): speed, acceleration, braking and
  steering sensitivity are separate figures in each vehicle's `handling` (`Config/Vehicles`; each
  one explained in `Util/Chassis`). `lune run tools/drive-check/handling <vehicle>` prints how a
  vehicle drives with its figures. The work pickup's are in the M0/M1 report's follow-ups 7 and 8,
  approved 2026-12-18 as the standard.
- **Weight and handling:** heavier vehicles take longer to gather speed, stop and change steering.
  Each vehicle has its own figures (a loaded truck later a little more).
- **Ground and suspension:** a ray from each wheel finds the road every frame. The body follows
  slopes, ramps and kerbs, each wheel moves up and down on its own, and the body dips under braking
  and leans a little in turns. Wheels spin with the distance driven, and the front ones steer.
- **Upset protection:** spin is capped. A stuck or overturned vehicle can be put upright on the
  nearest safe spot (a "Reset").

**Why not wheel physics** (springs and motors on each wheel, as in the vehicle pack):
- tall, heavy trucks bounce and tip;
- every vehicle needs long tuning;
- it costs more on phones;
- physics joints are where network delay shows as wobble;
- its turning circle is only approximate.

**Starting figures (proposed, to be tuned in the first playtests):** at 1 stud to 1 ft, 44 studs/s
is about 30 mph.

| Vehicle | Top speed | Reverse | 0 to top | Turning circle (measured) |
|---|---|---|---|---|
| Work pickup | **50 studs/s (about 34 mph)**, retuned 2026-12-18 after your phone test (was 60); **approved as the standard** the same day | **12** (was 15) | about 5 s | 25.3 |
| Cars | 60–70 | 15 | 4–5 s | 17–19 (library targets) |
| Courier van | 55 | 15 | 6 s | 20.4 |
| Box trucks | 50 | 12 | 9 s | 36.0 |
| Tractor alone | 50 | 12 | 8 s | 36.4 |
| Tractor-trailer | 45 | 8 | 14 s | 36.4 (30.5 for the day cab and pup) |

For comparison, the bicycle rides at 26. The speed limit the server allows each vehicle follows
it. `Config/Vehicles` adds 4 today; driven vehicles probably need a larger margin, set from phone
measurements.

### 2.3 Who moves the vehicle, and how pull-backs are avoided

The B2 pull-backs came from the server overriding where a phone said the player was, after a phone
freeze or a short connection slow-down. Server Authority turned each of those into a pull-back.
Driving is built the other way round:

1. **The driver's device moves its own vehicle.** It reacts at once, with no round trip to the
   server, as the bicycle does. The server gives the driver's device control when they sit and
   locks it there (no automatic switching between devices). It takes control back when the
   vehicle is parked, then anchors the vehicle.
2. **The server never pulls a moving vehicle back.** It checks 4 times a second, as it does for
   riders:
   - speed against the vehicle's limit;
   - jumps the game didn't make;
   - being inside a building or off the map.
   The margins are generous and tuned from real phone logs, as the B2 recorder measured them. Only
   a clear cheat is acted on, and then the vehicle is stopped and parked, not dragged back along
   the road. This is part of the movement validation already required before launch
   (SECURITY_REVIEW.md, section 4).
3. **A phone freeze** stops the vehicle on that phone. Others see it pause, then carry on, with no
   correction.
4. **Passengers never control the vehicle.** They ride in their seats.
5. **Other players** see it move smoothly: Roblox blends the positions it sends between them.
   Measured at every milestone (section 5).
6. **Ready for later:** the driving step is one shared module that takes the inputs and gives the
   next speed and turn. If Server Authority ever returned, the same module could run on the
   server. Nothing in this plan depends on that.

### 2.4 Streaming
- Measured: streaming minimum and target are both 3000, farther than any drive in town, so the road
  ahead is already loaded.
- A driven vehicle streams as one piece, and its driver always keeps it: it never streams out under
  them.
- Before a vehicle is brought out or reset somewhere new, the server has the area loaded first.

### 2.5 Getting in and out; seats
- **Drive:** a prompt at the driver's door, shown only to the owner (or a tester); the server checks
  it anyway.
- **Seats** are made at the model's seat points when it is spawned. Only the server seats someone:
  walking into a seat does nothing, so nobody can jump into another player's truck.
- **Passengers:** seats at new passenger points (the pickups' crew cab seats 5). Who may ride is a
  decision for you (section 9).
- **Get out:** a button or key. The character stands beside the driver's door on clear ground,
  never inside a wall or in traffic. If that side is blocked, they stand on the other side.
- **Ending a drive** as the bicycle does: on death or respawn, leaving the game, or starting on-foot
  work, the vehicle parks where it is safe, otherwise it is put away.

### 2.6 Lights, sounds and camera
- **Lights:**
  - headlights at night: soft light, no shadows (library standard), lit only on vehicles near the
    camera;
  - brake lights when braking or standing;
  - reverse lights;
  - turn signals: keys and buttons, cancelled after the turn;
  - hazard lights for trucks parked at docks.
  All are the lamp parts of section 1.3, switched on and off, so they cost almost nothing.
- **Sounds:** the Audio API, as the bicycle and traffic already use, from Roblox's licensed sound
  library:
  - an engine idle and a drive sound rising with speed, with a little gear-change feel;
  - the horn;
  - a reverse beeper on trucks;
  - an air-brake sigh on heavy trucks;
  - the fridge unit on the refrigerated truck.
  Only vehicles near the listener play.
- **Camera:** third person, following from behind:
  - it springs smoothly, pulls back with speed and with the vehicle's length (closer for a pickup,
    farther for a rig), and looks a little into turns;
  - drag (or the right stick) to look around; it comes back behind on its own;
  - reversing slowly, it swings round to look back, which helps at docks;
  - no camera shake.

### 2.7 Controls (all devices)

Built on Roblox's Input Action System: one set of actions, with a binding for each kind of input.
The layout follows the player's preferred input (`PreferredInput`), as the phone already does.

| Action | Desktop | Gamepad | Phone and tablet |
|---|---|---|---|
| Gas | W or Up | Right trigger | A large pedal at the right thumb |
| Brake, then reverse | S or Down | Left trigger | A brake pedal beside it (hold at a stop to reverse) |
| Steer | A, D or Left, Right | Left stick | A steering slider at the left thumb that springs back to the middle (or two arrow buttons: chosen in testing) |
| Horn, lights, signals | H, L, Q / E | Buttons | Smaller buttons above the pedals |
| Get out | The game's interact key | A button | A button |
| Look around | Right mouse drag | Right stick | Drag on the screen |

- On phones, steering is smoothed a little more and the buttons are sized for thumbs and placed
  clear of the phone and the HUD. Tested in Studio's device emulator on a phone, a small phone and
  a tablet, in landscape, before your phone test.
- The default character controls are switched off while driving.
- Studio has a setting (`PlayerScriptsUseInputActionSystem`) that only you can switch. It is only
  needed if the default character controls move to the new input system too: decided in M0.

### 2.8 Parking and getting a vehicle back
- **One vehicle out per player**, as now. Parking is where the existing rules allow (off the travel
  lanes, clear of doors and work areas), extended for longer vehicles. A parked vehicle is
  anchored, has no physics and runs nothing.
- **The Garage** brings it to the nearest safe spot big enough for it near the player. Trucks come
  out only where a truck fits.
- **Display and parked prop vehicles** never get seats or code.

### 2.9 Where the code goes
- `src/shared/Config/Vehicles.luau`: driven ("Seated") entries with each vehicle's figures:
  - speeds, acceleration, braking and steering;
  - camera distance;
  - seat points, sounds and lamp layout;
  - the speed limit.
  `Vehicles.check` grows to check them.
- `src/shared/Util/Chassis.luau` (new): the driving step (inputs in, speed and turn out), with Lune
  tests:
  - the turning circle is the measured one;
  - stopping distances;
  - trailer tracking.
- `src/client/Controllers/DrivingController.luau` (new): controls, camera and driving the
  player's own vehicle. `VehicleController` keeps the bicycle unchanged.
- Vehicle effects (new, client): wheels, suspension, lights and sounds for every driven vehicle in
  range, less detail far away (as traffic).
- `src/server/Services/VehicleService.luau`: the seated path:
  - spawn and rig;
  - seats;
  - who controls the vehicle;
  - parking, putting away and the checks.
- `src/server/Services/DevVehicleService.luau` and a client panel (new): section 6.

### 2.10 Rigging at spawn (how the approved models stay as approved)
When a driven copy is made from a library model:
1. a `Seat` goes at each seat point;
2. the parts are welded to the collision body;
3. the wheels get a pivot each, so they can spin and steer;
4. the collision group is set;
5. the lamp parts are added.

The library model itself doesn't change, so a display copy and a driven copy are the same approved
model. A model that lacks something (the day cab's wheels, the pup's collision) waits for its
library work.

## 3. Commercial vehicles (proposed)

| Vehicle | Beyond the shared system |
|---|---|
| **Courier and cargo vans** | Load space from `Config/Cargo`; delivery doors later (door parts for your review); reverse beeper |
| **Box trucks, standard and refrigerated** | Heavier handling, the 36 turning circle, a longer camera. Dock alignment (below). Cargo positions on the floor. A roll-up door part for loading. The fridge unit's sound |
| **Utility truck** | The pickup's handling. Service-body compartments later |
| **Flatbed tow truck** | Drives like a box truck. Its tilt pivot, deck, winch and wheel-lift points are in place, but towing itself (tilting the deck, winching, carrying a vehicle) is a later system of its own |
| **Day cab and sleeper tractors** | Drive alone ("bobtail") first: their turning on the wheelbase to the tandem's centre; air-brake sigh |
| **Pup, 48-ft and 53-ft trailers** | Coupling, articulation, reversing help, dock alignment, cargo positions (below) |

**Coupling and uncoupling.**
- *Coupling:* back the tractor under the trailer. When the fifth wheel is within about 1.5 studs
  and 10° of the trailer's kingpin, a Couple button appears. It locks them together at the exact
  point and raises the landing gear.
- *Uncoupling:* stop, press Uncouple. The landing gear lowers and the trailer parks where it stands
  (on level ground in a legal spot).
- Every library tractor and trailer already has a `FifthWheel` or `KingpinPoint`; the day cab and
  pup get theirs in their model work.

**Articulated steering.**
- The trailer is a second body hinged at the kingpin. It follows the tractor by the standard
  trailer formula, using its measured kingpin-to-axle length: 45.5 on the 53-ft, 21.45 on the pup.
- It cuts inside on turns exactly as the truck simulator predicted, so the Travel Center's lanes
  and Commerce Park's docks behave as designed.
- The angle between tractor and trailer is limited, and the rig slows as it nears the limit:
  - no jackknife;
  - no damage.

**Reversing with a trailer** is hard in real life.
- **The assist (on by default; proposed):** the player steers the trailer's direction and the
  tractor steers itself to follow.
- It can be switched off, for example for a later Class A challenge at the academy.

**Loading dock alignment.**
- Reversing within about 30 studs of a dock door, the camera looks back and guide lines show the
  lane.
- A vehicle is **docked** when its rear is within 0.5 of the dock bumper and within about 3° of
  straight.
- The dock plates already tilt ±1 to bridge a vehicle's floor and the dock (library section 5).

**Cargo positions.**
- Box truck floors and trailer floors get positions for pallets: two across, as on a real truck.
- `Config/Cargo` counts a pallet as 16 units.
- Loaded cargo is fixed to the floor, so it moves with the vehicle and never slides around in
  physics.
- Loads make the vehicle slower to speed up and stop.
- Loading jobs come later.

## 4. Development sequence and estimated effort (proposed)

Effort is in working sessions: a focused day of building and testing in one session. **These are
estimates** and will be revised after M1. They don't include the vehicle library's model work.
Each milestone waits for your review of the one before.

| Milestone | What | Effort |
|---|---|---|
| **M0 Foundations** | The test panel (section 6). The driving step with its Lune tests. Driven entries in `Config/Vehicles`. A readout of speed, limit, ping and corrections. All in Grind Line Test, testers only | 2 sessions |
| **M1 The standard work pickup (benchmark)** | Rigging at spawn; driving; getting in and out; driver and 4 passengers; camera; desktop, gamepad and phone controls; lights; sounds; parking and getting it back (testers only); server checks. Tested with the network simulator (Wi-Fi, 4G, 3G), several Studio players at once, and the device emulator. **Then your phone test** in Grind Line Test | 4–6 sessions + your test |
| **M2 Passenger cars** | The sedan and SUV dealer copies, once the library makes them playable-ready; their handling | 1–2 |
| **M3 Vans** | The courier van (the cargo van only if you ask) | 1–2 |
| **M4 Box trucks** | Standard and refrigerated; dock alignment; the reversing camera; cargo positions | 3–4 |
| **M5 Specialist trucks** | Utility truck, heavy-duty pickup, flatbed tow truck (driving only) | 1–2 |
| **M6 Tractors alone** | The sleeper first; the day cab after its model work | 1–2 |
| **M7 Tractor-trailers** | Coupling and uncoupling, articulation, reversing assist, docks; the pup and the 53-ft (the 48-ft when it's built) | 4–6 |
| **M8 Full-server test** | Up to 36 players in Grind Line Test with testers; tuning | 2 + test sessions |
| | **Total** | **about 19–28 sessions** |

## 5. Phone performance and multiplayer

| Concern | How it's handled |
|---|---|
| **Pull-backs and rubber-banding** | Section 2.3. Each milestone is measured with Studio's network simulator (the Home Wi-Fi, 4G and 3G presets), counting corrections, how far behind the server is while moving and whether that settles to nothing at rest. Then on real phones on mobile data, with a recorder like B2's |
| **What other players see** | Studio with several players: how smooth a vehicle looks from another screen, at each network preset |
| **Duplication and unauthorised spawning** | Only the server makes vehicles. One out per player, as now. Requests are rate-limited (`RateLimiter`). The client never names a model or a position: the server picks the spot. Every driven vehicle carries its owner, and one without a valid owner is removed. Test spawns are for the allowlist only, checked on the server |
| **Parked and display vehicles** | Anchored; no seats, scripts or physics. Only the collision boxes collide; touch and queries off except the prompt. Their cost is their parts, measured already |
| **The cost of a driven vehicle** | One physics body of 1–4 boxes. The driver's device casts about 4–10 rays a frame. Other devices only draw it, with wheels, lights and sounds animated near the camera and simplified farther away (as traffic). Target: the driving step under 0.5 ms a frame on a phone, measured with the MicroProfiler |
| **36 players** | At most 36 vehicles moving (one each). Measured with several Studio players and in live tests on Grind Line Test (M8). If a measurement shows a need, a cap on how many tractor-trailers move at once is an option (only then) |
| **People and bicycles** | Proposed: vehicles pass through people (players, the town's people, riders), as players already pass through each other, so a vehicle can never push, trap or fling anyone. The vehicle brakes gently for a person or bike right in front at low speed, as Maplewood's traffic does. No damage, ever. (Your decision: section 9) |
| **Vehicles and vehicles** | Proposed: player vehicles collide with each other and with the world, with no damage. Maplewood's traffic has no physics (each screen draws it), so player vehicles brake for it, and it gives way to them (an extension of its existing "player in the way" rule) |
| **Phone controls** | Section 2.7, checked in the device emulator, then on your phone |

Measured: Grind Line Test's Max Players reads 60. The Milestone 5A closeout recommended about 36
for today's jobs; this plan tests for 36, as you asked.

## 6. The developer test panel (proposed)

**Who.**
- Only testers on an allowlist: their Roblox accounts, kept in a server-only setting. Never written
  into the docs, and never sent to players' devices.
- Only in Grind Line Test, unless you say otherwise.
- Others never see the panel, and the server refuses its requests from anyone else.

**What it does.**
- **Spawn** any driveable vehicle beside the tester, **switch** to another, **reset** (upright, on a
  safe spot) and **remove**.
- **Go to a test site:**
  - Westbridge's roads and junctions (each named);
  - Motor Row;
  - the Travel Center's fuel lanes and truck parking;
  - each Commerce Park loading dock;
  - Commercial Motors' service bays (and Auto Service's when built);
  - the Commercial Driving Academy's yard;
  - the crosswalks and bike lanes.
- **Spawn a parked test vehicle** as an obstacle.
- **Show the readout:** speed and limit, who controls the vehicle, ping, corrections and frame
  time.
- **Pedestrian and bicycle checks:** a second Studio player rides the bicycle or walks across while
  the first drives.

**Kept apart from real play.** Test vehicles are marked as test vehicles and never touch:
- the inventory, the Garage or saved vehicle ownership;
- money, XP or jobs.

They are never saved, are removed when the tester leaves, and are logged in the output.

## 7. Coordination
- **Model changes** (lamp parts, passenger seat points, the day cab's and pup's work, door parts)
  belong to the vehicle library (`VehicleKit.luau`, `VEHICLE_LIBRARY.md`). The Transportation &
  Logistics session keeps it. Each visible change comes to you as a picture first.
- **The driving code** lives in `src` (synced by Rojo; the Rojo rules apply). It is tested in
  playtests and doesn't change the map.
- **Studio:**
  - check Studio's state first, and never stop another session's playtest;
  - Studio saves go through the Motor Row session's coordinated saves;
  - work runs alongside Motor Row's construction, without waiting for it.
- **Not in this plan:** prices, fuel, maintenance, insurance, purchasing, career levels, forklift
  driving, bicycle changes, Server Authority.

## 8. Technical limitations
- **Generated bodies:** lamps, doors and interiors are painted or missing (section 1.3).
  Everything that lights or opens needs a part added, and reviewed.
- **Paint on driven vehicles** waits for the paint masks to be uploaded, which needs a Studio
  permission only you can enable.
- **The day cab and the pup trailer** can't be driven until their model work is done.
- **Control by the driver's device** means a modified client could still move its own vehicle
  wrongly. The server's checks catch clear cheats. Rewards that pay for distance or speed should
  wait for the movement validation (already a pre-launch requirement).
- **Studio can't stand in for 36 real phones.** It runs a few players at once and emulates network
  and devices. Full-server behaviour is proved in live tests on Grind Line Test.
- **Reversing a trailer** without the assist is genuinely hard on a phone, so the assist is on by
  default there.
- **Maplewood's traffic has no physics.** Player vehicles meet it by position (braking), not by
  bumping it.

## 9. Decisions for you (before M1): decided 2026-12-18, see "Your decisions" at the top
1. **The approach:** arcade handling, the driver's device moving the vehicle, and server checks with
   generous margins (sections 2.2 and 2.3).
2. **People:** vehicles pass through people and riders, with gentle braking. Recommended. The
   alternative is that they collide.
3. **Vehicles:** player vehicles collide with each other, with no damage. Recommended. The
   alternative is passing through.
4. **Passengers:** who may ride with a driver. Proposed: anyone the driver invites from a prompt
   (the driver accepts), plus friends.
5. **Testers:** whom to allow. Send the names privately; they go only into the server-only setting.
6. **The work pickup's lamp parts and passenger seat points**, as pictures from the vehicle library
   session, before M1 uses them.

## 10. Recommended first steps
1. Your review of this plan and the decisions in section 9.
2. **M0** in Grind Line Test: the test panel, the driving step with its tests, and the driven
   entries in `Config/Vehicles`. Testers only.
3. In parallel, the vehicle library session prepares the work pickup's lamp parts and passenger
   seat points, for your review.
4. **M1:** the work pickup driving, measured on the network presets and the device emulator, then
   your phone test.
