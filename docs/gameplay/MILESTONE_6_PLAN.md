# Milestone 6: Garage and the Cruiser Bicycle (technical plan)

Status: **proposal, waiting for your review** (2026-12-12). Nothing is built yet.

The roadmap row ([MAPLEWOOD_ROADMAP.md](../world/MAPLEWOOD_ROADMAP.md), row 6):
- the Garage app (level 5) for vehicles the player owns;
- the Cruiser Bicycle ($300, level 5) goes on sale;
- ride it (idle and pedaling) at about 26 studs/s, park it, and use it to get to jobs faster,
  through the movement system from 5A;
- built so motorcycles, cars, pickups, commercial and luxury vehicles can follow. Only the bicycle
  now.

**Success measure:** the trip to a far lot is clearly quicker by bike.

**Tag:** `checkpoint-bicycle`, once its tests pass.

## What's already in place

| Piece | Where | State |
|---|---|---|
| The bicycle in the catalog | `Config/Items` `CruiserBicycle` | $300, level 5, slot `Transport`, `travelSpeed = 26`, `available = false` ("Coming with the Garage"). Shopping already shows it with a "Vehicle" label. |
| Owning it | `Data/Inventory` | Buying, owning and "in use per slot" already work for any item. A bicycle needs no new save format. |
| Speed | `MovementService`, `Util/Movement` | The order is job > **vehicle** > Fitness > 16. `MovementService.setVehicleSpeed(player, 26)` already exists and is tested. Nothing calls it yet. |
| The Garage icon | `Config/Apps` | On the phone at level 5. It opens a "Coming soon" screen. |
| Speed checks | `Events.MAX_SPEED`, `Groceries.MAX_SPEED` | Both 24 (walking). The 5A rule: limits go by movement mode, never a global raise. |
| A bicycle model | `src/kit/Scene.luau` "Bicycle" prop | Used in the Spoke & Pedal window. Could be the same bike you buy, if it looks right up close. |

## The approach (recommended)

**The bike is carried by your character, not driven as a physics vehicle.**

**How it works:**
- While riding, the server welds a bicycle model to the character. The model is non-colliding and
  weightless.
- The server sets the vehicle speed layer to 26 and turns jumping off.
- A riding animation plays: sitting and pedaling while moving, one foot down while stopped.
- You steer with the normal controls: keyboard, the phone joystick, or a controller.

**Why:**
- **It works the same on every device.** The phone joystick needs nothing new.
- **It's server-decided.** The speed comes only from `MovementService`, as 5A planned. The client
  can't say "I'm on a bike".
- **No physics risk.** There are no vehicle network-ownership or flipping problems, and nothing to
  push other players.
- **It fits later vehicles.** A motorcycle is another entry in the vehicle list, with its own
  model, speed and animation. Cars and pickups (seats, passengers) would need real driving
  physics. That's a later milestone's decision; the vehicle list, the Garage app and the speed
  rules carry over.

**The trade-off:** turning feels like walking (instant), not like steering a bike. A small lean and
a short turn smoothing on your own screen can soften that (Phase 6.2).

## Rules

| Rule | Proposed |
|---|---|
| Getting your bike | **Garage → Ride:** the bike appears beside you and you get on. A **🚲 button** on the HUD gets on and off once you own one: 44 points tall, for phones. |
| Parking | Getting off parks the bike where you are. Everyone sees it, and only you can ride it (a "Ride" prompt that only you get). It goes away when you leave the game. Pressing Ride anywhere brings it to you; there's one bike per player in the world. |
| Speed | 26 studs/s, whatever your Fitness. Jumping is off while riding. |
| To jobs | Ride to any job's place. You get off automatically when the work starts, and the bike parks there. |
| Not while working | No riding on deliveries (the whole delivery is the job, and its timing check is walking speed), dog walks or mowing, as the catalog says. Nor on any other job's work. |
| Events | You get off when you sign in to the Running Club, and can't get on until you leave the run, so a run is always a run. |
| Calls | Unchanged. You can answer while riding. |
| Respawn, leaving | The bike parks on respawn, and goes away when you leave. |

## Anti-cheat by movement mode

The checks that exist (the run's checkpoints and deliveries) only happen while riding isn't
allowed, so **both stay at 24**. The server dismounts the player before either starts.

**Added:**
- `MovementService.limitFor(player)` returns the limit for the mode the server has authorized: 24
  walking, or a vehicle's own limit (`Config/Vehicles`, the bike 30: its speed plus the same
  margin).
- The limit changes only when the server mounts or dismounts the player, never from anything the
  client sends.
- Any future check uses `limitFor`. Nothing raises a global limit.

## Roblox notes (from Roblox's current guidance)

- **New character movement systems:** Roblox now recommends its Character Controller Library and
  Server Authority for new games. The game already uses `Humanoid.WalkSpeed` through one service
  (5A), and switching would touch every job. **Not in Milestone 6.** It's noted as a later
  decision.
- **The R15 joint change on 18 Feb 2027:** the bike attaches to the character's root with a weld
  and never edits body joints, so it's unaffected.
- **Riding animation:**
  - Made with Studio's animation generator: "sitting on a bicycle, pedaling" and "stopped,
    one foot down".
  - Played from your own screen, with the pedaling speed following how fast you move.
  - If you'd prefer, it can be an Animation Graph with two values ("Riding", "PedalSpeed") that
    you build in Studio's Graph Editor.

## Phases

Each phase is tested, documented, saved and committed, then reviewed before the next.

| Phase | What |
|---|---|
| 6.1 | **Vehicle foundation:**<br>• `Config/Vehicles`: the bike's speed, limit, model, animations, and where riding is allowed.<br>• `Util/VehicleRules`: pure and Lune-tested. Can this player ride now? Their limit.<br>• `VehicleService`: mount, dismount, park, one bike per player; leaving and respawn.<br>• `MovementService.limitFor`.<br>• Dismounting on job work, deliveries, dog walks, mowing and event sign-in.<br>• A Studio-only test action. |
| 6.2 | **The bicycle:**<br>• The realistic model: the shop's bike, or a Creator Store or generated one, your pick.<br>• Welding it on.<br>• Riding and stopped animations.<br>• A soft tyre and freewheel sound.<br>• A slight lean in turns on your own screen.<br>• The parked bike and its owner-only Ride prompt. |
| 6.3 | **The Garage app and buying:**<br>• The Garage screen: your vehicles, Ride / Bring here / Put away, the speed, where it's parked, Get Directions.<br>• The 🚲 HUD button.<br>• The bike goes on sale (`available = true`).<br>• The Shopping and Inventory text updated. |
| 6.4 | **Testing and closeout:**<br>• Lune tests and Studio tests.<br>• The success measure: the far-lot trip timed walking and riding.<br>• Two players: each sees the other ride and park, and can't ride the other's bike.<br>• A phone check.<br>• The master checklist and the docs. |

**Expected result for the success measure** (from the speeds; the real trip is timed in 6.4):
- Every 100 studs takes 6.3 s walking at 16, 4.8 s at top Fitness (21), and **3.8 s by bike**.
- So a trip is **38% shorter** than for a new player, and 19% shorter than at top Fitness.
- Hartwell Hardware is 281 studs from the spawn in a straight line. The far house lots are built when the game starts, so their distances are measured in 6.4.

## What doesn't change

- pay, XP, skill XP, tips, stars and reputation;
- job rules and minimum times;
- customers and portraits;
- the world's layout;
- lighting and shadows;
- StreamingEnabled and MaxPlayers;
- Fitness: it still decides walking speed, and the bike doesn't add Fitness XP.

## Your decisions

1. **The approach:** the character-carried bike above (recommended), or a physics bike.
   - A physics bike steers more like a real one.
   - It's much more work, harder on phones, and needs its own anti-cheat.
2. **Getting it:** Ride brings it to you anywhere (recommended), or you walk back to where it's
   parked.
3. **Riding to jobs:** to every job except deliveries, dog walks and mowing, getting off
   automatically when the work starts (recommended).
4. **The model:** the Spoke & Pedal window bike (matches the shop), or a new realistic one.
5. **Animations:** Studio's generator (recommended), or an Animation Graph you build.

**Separate, from the 5A.6 capacity check:** lower Max Players from 60 to about 36 until the
capacity plan's Parts B and C land. It's your setting, with no code.
