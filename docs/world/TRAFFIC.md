# Vehicle traffic (Milestone 4C)

Built 2026-12-10. Five vehicles drive Maplewood's streets at a time: Main St, Maple Ave and Birch Ct.
They keep right, stop at the stop lines, take turns at the junctions, signal and turn, give way to
people on the crosswalks and to players in the road, and drive off the map edge to be replaced by a
new one. They never touch the job cars, driveways or anything else in the world.

Screenshots and a 30-second recording: `captures/traffic/` (not committed).

## The vehicles

Four types, each in a choice of seven colors (white, silver, black, charcoal, navy, burgundy, dark
green). How often each type appears is set by its weight.

| Type | Weight | Length × width × height (studs) | Wheel radius | Parts (meshes) |
|---|---|---|---|---|
| Sedan | 4 | 15.4 × 6.4 × 4.7 | 1.13 | 49 (40) |
| SUV | 3 | 15.7 × 7.4 × 6.1 | 1.35 | 55 (46) |
| Pickup | 2 | 19.9 × 7.9 × 7.2 | 1.69 | 50 (41) |
| Delivery van | 1 | 19.7 × 8.7 × 7.3 | 1.35 | 35 (26) |

**Source:** Roblox's own free vehicle packs (creator "Roblox"): sedan 6418239833, SUV 6418234850,
pickup 6418225759, van 6433316269. The originals are kept in `ServerStorage.VehicleDrafts`. The
traffic bodies in `ReplicatedStorage.Vehicles` are the white versions at 0.75 scale. Their scripts,
sounds, physics joints and decals are removed (so they carry no badges or logos), and the pickup's
red trim is recolored dark.

Each body is anchored, with no collisions, touches or queries. It has a `Root` part at ground
level, facing −Z. Paint parts are tagged `Paint`, brake lamps `Brake`, and there are four amber
signal lamps. The four wheels hang from `Joint` welds, so they can spin and the front ones steer.
These two folders exist only in the place (Studio), not in the repo.

## How it works

- **Server plans, screens draw.** `TrafficService` (server) decides every 0.1 s what each vehicle
  does, with simple one-dimensional driving math and no physics. It writes two attributes on
  `ReplicatedStorage.TrafficStates.VehicleN`:
  - `Route`: the vehicle's path, type, color and turns, sent once per trip.
  - `Motion`: a short speed plan, sent only when the plan changes (about one change every 1 to 4 s
    per vehicle).
  
  Each player's screen (`TrafficController`) works out the position from those and the shared
  server clock. Every screen shows the same thing; in a test, server and screen agreed to four
  decimal places.
- **Shared math:** `Util/Drive.luau` builds routes (straight lanes with curved turns), positions,
  steering and speed plans. Both sides use the same code, and the unit tests cover it.
- **Settings:** `Config/Districts.luau` holds each district's vehicle count and how often new ones
  come in (Maplewood: 3 at once since 2026-12-10, down from 5, then 4, which still felt busy).
  `Config/Traffic.luau` holds the types, colors,
  speeds, waits, lanes, junctions, crosswalks and draw distances. It describes the streets as
  data, so a larger district only needs new lanes and junctions there.

### Driving rules

- **Speeds** (studs per second):
  - cruising 26; straight across a junction 16; right turns 9; left turns 11.
  - gentle acceleration (6) and braking (7). Hard braking (28) is used only if someone steps out
    in front.
- **Main St / Maple Ave:** an all-way stop. Each vehicle comes to a full stop at the line for
  1.2 s, then goes in order of arrival. Two vehicles can be in the junction together only when
  their paths stay well apart. Nobody enters until its exit is clear and the crosswalk on the way
  out is empty.
- **Maple Ave / Birch Ct:** vehicles on Birch Ct give way to Maple Ave.
- **Crosswalks:** vehicles stop short of all five crosswalks while anyone is on them. Over 2
  minutes of testing, a vehicle was never on a crosswalk at the same time as a person.
- **Following:** vehicles queue behind each other with a gap and match the speed of the vehicle
  ahead.
- **People in the road:**
  - Vehicles stop for players, customers and pedestrians in their path.
  - After waiting 5 s for a player (8 s for a resident or pedestrian) who stays put, the vehicle
    eases past at walking pace (4) for 6 s.
  - Traffic has no collisions, so it never pushes, hurts or traps anyone. There are no fines,
    star losses or job effects.
- **Turn signals** come on 45 studs before a turn. Brake lights come on whenever the vehicle slows.
- **Entering and leaving:** vehicles come in at the street ends (out of sight of players when
  possible, and only with 40 studs clear). They leave at the far end, then a new one comes in 15 to
  40 s later (2 to 8 s before 2026-12-10), so a street is often empty for a while.
- **Stuck check:** waiting at a stop line, for a crosswalk or in a queue takes seconds. A vehicle
  that hasn't moved for 25 s is stuck: if a junction is holding it, it's let through. If it still
  hasn't moved 25 s later, it's taken off and replaced, but only once no player is within 90
  studs, so nobody sees it vanish. Each step is logged with a warning. This never happened in
  testing.

## Cost

| What | Measured |
|---|---|
| Server work | 5 vehicles every 0.1 s, no physics, no parts on the server |
| Network | about 1 small attribute change every 1 to 4 s per vehicle, plus one route per trip |
| Screen math for 5 vehicles | about 0.003 ms a frame |
| Moving one body and its wheels | about 0.02 ms |
| Frame rate with and without vehicles drawn | the same (Studio playtest, render CPU 9.3 vs 8.8 ms) |
| Drawing | 35 to 55 parts a vehicle; only vehicles within 420 studs are drawn, fewer (260, 160) when frames run slow |

Bodies are reused, not rebuilt, and at most one new body is made per frame. Vehicles more than 150
studs away update 20 times a second instead of every frame. Each vehicle has a quiet engine sound
(Audio API, heard within about 70 studs) that rises with speed. Studio's playtest frame rate was
about 7 fps both with and without traffic, so the low frame rate is Studio's, not traffic's.
Test on a phone in Milestone 4G.

## Tests run

- **Unit tests:** speed plans, braking to an exact stop, routes, poses and steering, junction
  rules, and 200 random routes. Every route stays on the asphalt, keeps right and ends at a
  street end.
- **90 s watch of 5 vehicles:**
  - no overlaps between vehicles;
  - nobody under a vehicle;
  - nothing off the road;
  - 19 trips with 9 turns, and every stop was at a stop line or a crosswalk.
- **Crosswalks:** stopped short while people crossed, as described under Driving rules.
- **Player in the lane:**
  - The SUV stopped 7.4 studs short and waited 6 s.
  - It then eased past at 4 studs a second, and the player kept full health.
- **Car wash job:** rang and accepted a car wash. The job car didn't move, and no vehicle came near
  its driveway.
- **Output:** no traffic errors and no stuck vehicles over the whole session.

## Later (not built)

The settings and route code are written so they can serve player-owned vehicles, delivery and taxi
jobs, fleets and bigger districts, but none of that is built. Noncritical improvements are in
[UPGRADE_BACKLOG.md](UPGRADE_BACKLOG.md#vehicle-traffic-2026-12-10).
