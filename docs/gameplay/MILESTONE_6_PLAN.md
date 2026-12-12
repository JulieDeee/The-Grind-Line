# Milestone 6: Garage and the Cruiser Bicycle (technical plan)

Status: **approved as development complete** (2026-12-12); all four phases built and tested in Studio;
the two-player, published-game and phone checks are still open (master checklist Part G), so
`checkpoint-bicycle` isn't made yet. See the [Phase 6.1](#phase-61-report-2026-12-12),
[Phase 6.2](#phase-62-report-2026-12-12), [Phase 6.3](#phase-63-report-2026-12-12) and
[Phase 6.4](#phase-64-report-2026-12-12) reports at the end.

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
| 6.2 ✅ | **The bicycle:**<br>• The realistic model: the Spoke & Pedal bike.<br>• Welding it on.<br>• Riding and stopped animations.<br>• A soft tyre and freewheel sound.<br>• A slight lean in turns on your own screen.<br>• The parked bike and its owner-only Ride prompt. |
| 6.3 ✅ | **The Garage app and buying:**<br>• The Garage screen: your vehicles, Ride / Bring here / Put away, the speed, where it's parked, Get Directions.<br>• The 🚲 HUD button.<br>• The bike goes on sale (`available = true`), and the Garage app is marked built (`Config/Apps` `available`), so the level-up card announces both (LEVEL_UNLOCKS.md).<br>• The Shopping and Inventory text updated. |
| 6.4 ✅ | **Testing and closeout:**<br>• Lune tests and Studio tests.<br>• The success measure: the far-lot trip timed walking and riding.<br>• Two players: each sees the other ride and park, and can't ride the other's bike.<br>• A phone check.<br>• The master checklist and the docs. |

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
- StreamingEnabled;
- Fitness: it still decides walking speed, and the bike doesn't add Fitness XP.

## Not built in Milestone 6 (your decision, 2026-12-12)

Vehicle resale, customization, damage, maintenance, fuel, insurance, financing and commercial
fleets are **not** part of this milestone and aren't implemented. The vehicle list
(`Config/Vehicles`), the Garage (`Util/Garage`, `GarageApp`) and the purchase path stay
config-driven, so later vehicles and any of these features can be added without rebuilding them.

## Your decisions (answered 2026-12-12: all five as recommended)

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

**Your answers:**
1. The character-carried bike, not a physics bike.
2. The Garage brings the bike to you; no walking back to it.
3. Ride to jobs, with deliveries, dog walks and mowing on foot. You get off automatically when the
   work starts.
4. The Spoke & Pedal window bike, if it looks right with the character (it does: see 6.1).
5. Studio's animation generator for riding.
6. Also: players pass through each other (no player-to-player collision), and servers drop to 36
   players for now, to be looked at again after more multiplayer and performance testing.

## Phase 6.1 report (2026-12-12)

**Built:**

| Piece | What it does |
|---|---|
| `Config/Vehicles` | The vehicle list. Each entry: kind (Bicycle, Motorcycle, Car, Pickup, Luxury, Commercial), how it's mounted ("Carried" now; "Seated" for cars later), speed, anti-cheat limit, model, the room it needs to park, and whether it can jump. Only the Cruiser Bicycle: 26 studs/s, limit 30, no jumping. Also the on-foot jobs (dog walks, mowing) and the parking rules. Price, level and saved ownership stay in `Config/Items` (still $300, level 5, `available = false` until 6.3). |
| `Util/VehicleRules` | Pure rules, Lune-tested: can this player ride now (and why not), their speed limit by movement mode, and is a spot safe to park. |
| `VehicleService` | Ride, Bring, Get off and Put away, through one rate-limited remote (`VehicleAction`), with `VehicleUpdate` / `GetVehicles` for the Garage screen in 6.3. |
| `MovementService` | `setVehicleSpeed(player, speed, limit)`, `limitFor(player)` (24 walking, the vehicle's own limit while riding) and `modeOf(player)`. Still the only thing that sets WalkSpeed. |
| `JobService` | Two read-only helpers: `inWorkArea(point, margin)` and `isDelivery(job)`. No job rule changed. |
| `CollisionService` | Players pass through each other. Everything else still collides as before. |

**How the rules came out:**
- **Ownership:** the saved inventory. Every action only ever touches the caller's own bike, so
  nobody can ride, move or put away someone else's. There's no seat for anyone to sit in.
- **One bike per player:** Bring and Ride move the same model; a second is never made.
- **Getting it out:** only outdoors (open sky above you). It parks 4 to 12 studs away, on level
  ground, off the road, 9+ studs from any door, clear of every job's work area and of anything
  solid. Otherwise: "No room here: try a more open spot".
- **Ride:** gets on the parked bike if it's within 10 studs; otherwise brings it from anywhere,
  outdoors only.
- **Blocking nothing:** parked or ridden, the bike has no collision and can't be touched or hit by
  rays, so it can't block a door, a shop, a job or a person.
- **Speed:** 26 studs/s whatever your Fitness. Jumping is off while riding. Getting off gives your
  Fitness speed and jump straight back.
- **Not while working:** a few times a second the server checks every rider. On a delivery, a dog
  walk or a mowing job you can't ride at all. On other jobs you ride there and get off when the
  work starts. In the Running Club you get off on sign-in and can't get back on until you leave.
- **Getting off:** the bike parks beside you if there's a safe spot, otherwise it goes back to the
  Garage (with a message). Ride brings it out again anywhere outdoors.
- **Respawn:** the bike parks where you were if that's safe, else goes back to the Garage.
- **Leaving the game:** the bike is removed.
- **Anti-cheat:** the run's and deliveries' checks stay at walking's 24; riding is never allowed
  during either. `limitFor` gives any future check the limit for the mode the server set.

**Different from the plan, and why:**
- **Getting off doesn't always park the bike "where you are".** Next to a job's work area, a door
  or a road it can't park safely, so it goes back to the Garage instead. Example: in the park's
  plaza (a job site for leaves, litter and washing), getting off sends the bike to the Garage.
- **The parked bike's owner-only Ride prompt moves to 6.2,** with the model and animations.

**Tested:**
- **Lune:** 169 passed (6 new: the bike's price, level, speed and the Garage level; Fitness never
  changing the riding speed; the limits; who can ride and when; safe parking; the service's
  guards).
- **stylua and selene:** clean (the one old warning in `Apartment.luau`).

**Tested in Studio Play, one player:**

| Test | Result |
|---|---|
| Player collision | All 21 character parts in the `Players` group. Players vs Players: off. Players vs everything else: on. Walked straight through a second character; an ordinary block still stopped the walk. |
| No bike / level 1 / indoors at level 5 | "You don't own that vehicle", "Vehicles unlock at Level 5", "Step outside to get your bike". |
| Bring on a sidewalk | Parked 4 studs away, on the sidewalk surface. No collision, touch or ray hits. Owner attribute set. |
| Bring again | The same model moved; still one bike. |
| Ride at top Fitness | WalkSpeed 26, velocity 26.0, jumping off. |
| Get off | Back to 21 (top Fitness), jumping back, bike parked beside you. |
| Put away, then Ride | Bike gone, then back and ridden. |
| Grocery delivery accepted while riding | Off the bike at once ("Deliveries are on foot"); Ride refused for the whole delivery. |
| Riding to a job, then the work starts | Rode there at 26; off within 0.6 s of the work starting. The bike went back to the Garage (no safe spot outside that work area). |
| Running Club sign-in | Off the bike ("The run is on foot"); Ride refused while signed in; after leaving the run, riding works again. |
| Dying while riding | The bike parked; the new character has normal speed and jump. No message. |
| 10 rapid actions, junk input, someone else's vehicle id | Rate-limited; junk ignored; "You don't own that vehicle". |
| How it looks | The Spoke & Pedal bike is in proportion with the character (about 2 × 3.4 × 5.5 studs), wheels on the ground. The character still stands, not seated: the riding pose is 6.2. |
| Console | No errors from this work. (A failing asset `203785492` appears at start-up; it isn't in the code and predates this.) |

**Not tested yet (⏳ in the master checklist):**
- The real trip timed walking and riding. Studio drops to about 10 frames a second in the
  background, so timing there isn't fair. That's 6.4's success measure.
- Two players: passing through each other at the apartment door; each seeing the other's parked
  bike; nobody riding someone else's.
- On a phone.

**Server size:** Roblox's own setting for the place is **50**, not 60 (the 60 was Studio's test
server). Setting it to 36 needs the Open Cloud permission `universe.place:write`, which isn't
granted to Studio's assistant. It's yours to set: Creator Dashboard → the game → Places → the place
→ Server size (or Game Settings in Studio), **36**.

## Phase 6.2 report (2026-12-12)

**Built:**

| Piece | What it does |
|---|---|
| Two animations | Made with Studio's animation generator and published to your inventory: pedaling ("sits on a bicycle seat and pedals", `116140935715562`, 6 s loop) and stopped ("sits on a stopped bicycle, right foot down", `137196385544691`, 1.6 s loop). The source clips stay in `ServerStorage.RBX_ASSISTANT_ANIMGEN`. |
| Two sounds | Pro Sound Effects, licensed by Roblox for every game: "Bicycle Pedal 1" (`9113429966`) for tyres and chain while moving, "Fishing Reel 4" (`9114454282`), whose soft clicks sound like a freewheel, when slowing to a stop. |
| `Config/Vehicles` | Each vehicle now also says how riding looks and sounds: the two animations and the speed the pedaling is timed for (20), the two sounds, the most it leans (8°) and how far the rider is raised onto the seat (1.3 studs). |
| `VehicleService` | The bike hangs from your root by one weld called `VehicleMount` (the rest of the bike is fixed to its frame), so your own screen can tilt it. While riding your hip height goes up by the seat raise, so the seated pose sits on the saddle with the wheels on the ground; getting off gives your own height back. |
| `VehicleController` (new, on each player's screen) | Your riding: the pedaling animation while you move, its pace following your speed (0.4× to 1.4×); the stopped pose when you stop. Played on your own character, so everyone sees them. Your lean: you and the bike tilt into turns (up to 8°, faster turns and higher speed lean more), and straighten when you stop. Only on your screen. Every bike being ridden nearby: the rolling sound from the bike, louder and a little higher with speed, fading out by 90 studs, and the freewheel tick when it slows to a stop. Your parked bike: a "Ride" prompt (E, or tap) that only you get, only while it's parked. |

**How it came out:**
- **The lean** is an offset on the root joint each frame, the way Roblox's guidance says to pose
  characters from February 2027 on. No joint is edited.
- **Sounds** use the newer Audio API (an `AudioPlayer` wired to an `AudioEmitter` on the bike). The
  place already hears from the camera, so nothing else changed.
- **The Ride prompt** is made on your own screen only, so nobody else sees one on your bike. The
  server still checks it's yours (6.1).
- **The turn smoothing** comes from the lean itself: it builds up and settles over a fraction of a
  second, so a sharp turn reads as a curve. Turning speed isn't changed.

**Different from the plan, and why:**
- **The freewheel sound** is a fishing reel's soft clicks: the Creator Store has no free freewheel
  recording, and this one sounds like one. Easy to swap in `Config/Vehicles`.

**Tested:**
- **Lune:** 178 passed (1 new: every vehicle names its animations, sounds, a slight lean and a
  seat raise).
- **stylua and selene:** clean (the one old warning in `Apartment.luau`).

**Tested in Studio Play, one player** (6.1's tests not repeated):

| Test | Result |
|---|---|
| Getting on | Hip height 2.01 → 3.31; the bike's lowest point exactly on the ground (0.80 / 0.80). The stopped pose plays over walking (priority Action4). Both sounds loaded; the rolling sound playing. |
| How it looks, stopped and moving | Screenshots: seated on the saddle, hands toward the bars; moving, the pedaling pose. |
| Pedaling pace | At 26 studs/s the pedaling plays at 1.3×. The rolling sound at full volume, pitch 1.15. |
| Turning | Two left turns: the bike leaned in, up to 6.5°, and settled to 0 within about half a second. Stopped: 0. |
| Stopping | The freewheel tick played; back to the stopped pose. |
| Getting off | Hip height 2.01, speed 16 (Fitness at its start), jump back. No sound left on the parked bike. |
| The Ride prompt | On your parked bike, reach 9 studs: using it put you back on the bike. Off while riding; back after getting off, still only one. A copy of the bike owned by someone else got no prompt. |
| Console | No errors from this work (only the old `203785492` one). |

**Not tested yet (⏳ in the master checklist):** another player riding past (their pose and
sound), the look and sound on a phone, and how the seat suits other avatars' body shapes.

## Phase 6.3 report (2026-12-12)

**Built:**

| Piece | What it does |
|---|---|
| **The Garage app** (`GarageApp`, new; level 5, teal) | **The summary:** how many vehicles you own and what they cost in all (the collection value). **A card per vehicle:** its picture (the real bike), name, kind and shop ("Bicycle · Spoke & Pedal"), purchase price, top speed and how that compares with walking, and where it is now: 🏠 In the Garage, 🅿️ Parked outside (with how far, and directions back to it when it's out of reach), or 🚲 Riding now. **The buttons that fit:** in the Garage, Ride here and Retrieve; parked, Ride (or Ride here when it's far), Bring here and Store; riding, Dismount and Store. A button that can't be used now is grey with the reason underneath ("Step outside to get your bike", "Deliveries are on foot", "The run is on foot"). It checks again every 2 seconds while it's on screen. **No vehicle yet:** a welcome, what the first vehicle on sale costs against your cash, Browse vehicles (Shopping's Vehicles tab) and Directions to Spoke & Pedal. Every Garage has a "More vehicles" card with the same two. |
| `Util/Garage` (new, pure) | The collection (count, value: the price paid, or the catalog's if none was recorded), each vehicle's status, its buttons and reasons, and a check of what the server sends. Works for any kind in `Config/Vehicles`; nothing in it is about bicycles. |
| **The 🚲 HUD button** | Under the stars, once you own a vehicle: "Ride" (it comes to you outdoors) or "Get off". Pill-sized, 44 points tall, for phones. |
| **Buying the bike** | `available = true`, sold by Spoke & Pedal (`brand`), so the Bank reads "Vehicle Purchase: Spoke & Pedal Cruiser Bicycle". Still $300, level 5, 26 studs/s, owned for good. |
| **The Spoke & Pedal counter** | A prompt at the counter's purchase point (already in the world, "BuyBike"): "Buy · Cruiser Bicycle · $300". It opens the bike in Shopping with the confirm sheet up, so the counter and the app are one purchase. Once you own it, the prompt says "Open Garage". |
| `VehicleService` | Its view now also says, per owned vehicle, why Ride or Retrieve can't happen right now, and whether a parked one is within reach. It shares the bike's model with phones (`ReplicatedStorage.PropMeshes.Bicycle`) for the pictures. |
| Shopping, Inventory, the level-up card | Shopping: the real bike picture with a SPOKE & PEDAL badge; "Open the Garage" once owned; the success screen says "Ride it from the Garage app". Inventory: equipment only, with a link to the Garage. The level-up card's Open on the bike goes to its page in Shopping. |
| Vehicle messages | Shown as a toast on the HUD ("🚲 Step outside to get your bike"). In 6.1 and 6.2 the server sent them but nothing showed them. |

**How the purchase stays safe:** both ways in end at the same `BuyItem` request, and the server's
`InventoryService.buy` checks the level, the cash and that you don't already own it, then takes
the money, records the bike and writes the Bank entry in one save update. If any check fails,
nothing changes. Buying doesn't make a bike appear: it waits in the Garage until you ride or
retrieve it, and there's still only ever one.

**Different from the plan, and why:**
- **The bike's brand is "Spoke & Pedal",** not Hartwell: it's sold there, and the Bank and the
  picture badge say so. Price, level and speed are unchanged.
- **The Garage's colour is teal** (15, 118, 110). The plan didn't name one; slate grey looked
  disabled next to the other apps.

**Tested:**
- **Lune:** 182 passed (4 new: the Garage and the bike at level 5 and once for players already
  past it; the Garage's statuses and buttons; the collection's count and value and junk from the
  network; the counter and Shopping using the one purchase, the Garage on and teal. 8 older tests
  updated: the bike is on sale now, refused purchases and buying twice).
- **stylua and selene:** clean (the one old warning in `Apartment.luau`).

**Tested in Studio Play, one player:**

| Test | Result |
|---|---|
| Level-up card at level 5 | NEW APPS: Garage. VEHICLES: Cruiser Bicycle, "$300 · $50 more to go" (with $250), its benefit, Open. The Garage icon teal with a badge. |
| Empty Garage | The welcome, "Cruiser Bicycle · $300", "$50 more to go", Browse vehicles, Directions to Spoke & Pedal (screenshot). |
| Browse vehicles | Shopping opened on Vehicles: the bike's real picture, SPOKE & PEDAL, "Need $50 more". |
| Refusals | $250: "Need $50 more", cash kept. Level 4 with $1,000: "Reach level 5", cash kept, not owned. |
| The counter | "Buy · Cruiser Bicycle · $300"; the confirm sheet ($400 → $100); Confirm: "Purchase complete… Ride it from the Garage app". |
| After buying | One Bank entry: −$300 "Vehicle Purchase: Spoke & Pedal Cruiser Bicycle". Buying again: "You already own this", nothing taken, still one entry. No bike in the world. The counter at once: "Open Garage", which opens the Garage. |
| The Garage, owned | 1 vehicle, $300; In the Garage. Indoors: Ride here and Retrieve grey, "Step outside to get your bike". Outdoors: both on within the 2-second refresh. |
| Retrieve, Ride, Dismount, Store | Parked 4.2 studs away, "Parked outside"; riding, "Riding now" with Dismount and Store; Dismount: parked, speed 16 and normal height back; Store: in the Garage, no bike in the world. |
| Job and run rules | On a grocery delivery: Ride here grey, "Deliveries are on foot", Retrieve still on. Signed in to the Running Club: "The run is on foot". Both clear afterwards. |
| Parked far away | "Parked 17 m away" and Directions to your bike: the phone went down and the gold trail led to it. |
| HUD button | Hidden with no bike; after buying, "Ride" (about 50 pixels tall on this screen): got on, then "Get off": got off. Indoors: the toast "🚲 Step outside to get your bike". |
| Console | No errors from this work (only the old `203785492` one). |

**Not tested yet (⏳ in the master checklist):**
- **Saved ownership:** Studio's save is a stand-in, so owning the bike after leaving and
  rejoining needs the published game.
- **An existing save already past level 5** getting the Garage and the bike once as "New in
  Maplewood" (the Lune test covers the rule; the published game shows it for real).
- **On a phone:** the Garage screen, the HUD button and the counter prompt.
- **Two players** (6.4).

## Phase 6.4 report (2026-12-12)

Final checks in Studio Play with one player. Tests already passed in 6.1 to 6.3 were only run
again where a later phase could have changed the result (6.2 put the bike on the rider with a weld
and raised the hip height; 6.3 changed what the server reports).

**Re-tested because of 6.2 and 6.3:**

| Test | Result |
|---|---|
| Riding to a job, then the work starts (12 and 18 Oak Ln, Gardening, Fitness 6) | Off by itself when the work began (phase Working), 3 studs from the spot. Walking speed back to Fitness 6's 18.5, normal height (3.31 → 2.01) and jump (50). The bike parked beside the lawn; the Garage said Parked. Pressing Ride on the customer's lot before the work began: "Not while you're working" (as designed in 6.1: no riding inside a job's work area). |
| Running Club sign-in while riding | Off at sign-in, 18.5 speed, normal height and jump. Ride refused while signed in ("The run is on foot"). After leaving the run, riding works again at 26. Where there was no room by the fountain, the bike went back to the Garage, with that said in the message. |
| Dying while riding, open sidewalk | The bike parked 6.9 studs away; the new character has 18.5 speed, normal height and jump; the Garage said Parked; its Ride prompt showed and riding it worked. |
| Dying while riding, no room to park (a park path) | The bike went back to the Garage; the Garage said In the Garage. Bring there: "No room here: try a more open spot". |
| Leaving the game while riding | The bike was removed from the world at once (1 → 0). No errors. |
| Console | No errors from this work (only the old `203785492` one). |

**The success measure: the trip to a far lot**

From the apartment's street door to 9 Birch Ct, the farthest house lot (261 studs in a straight
line), along the route the gold trail would take: **291 studs** of sidewalk and crossings. Walked
and ridden for real, every waypoint, timed in game time. (Studio's physics ran at about half real
speed during the test, so wall-clock times were longer for all three; game time is the fair
measure, and it matches the distance divided by the speed.)

| How | Speed | Time |
|---|---|---|
| Walking, new player (Fitness 0) | 16 | 18.0 s |
| Walking, top Fitness (10) | 21 | 13.7 s |
| **Cruiser Bicycle** | 26 | **11.2 s** |

The bike is **38% quicker** than a new player walking (6.8 s saved on this trip) and **18%
quicker** than top Fitness (the plan predicted 38% and 19%). Walking out of the apartment to the
street door is the same either way, since riding starts outdoors. ✅ Success measure met in Studio.

**Phone layout (Studio's device simulator, Samsung Galaxy A06, 705 × 338, touch):** a stand-in
for a phone, not a real one.
- **The 🚲 HUD button was only 32 points tall.** The HUD shrinks to 0.72 on small screens, which
  took it below the 44 points the plan asks for. **Fixed:** on touch screens it now keeps a
  44-point height whatever the HUD's scale (44.6 on the A06); the other HUD pills are unchanged.
- The Garage fits: the summary, the bike's picture, status, price and speed, then the buttons.
  Its buttons are 24 points tall here, the same as every phone app's buttons at this size, so
  this is a question for the whole phone, not the Garage. Your real-phone check (Part D) decides
  whether they need to be bigger.
- The counter prompt appears on walking up (shown at the register) and opens the Garage.
- On touch screens the phone opens in the middle of the screen.

**Rojo, tests and lint:**
- All 118 scripts in Studio match the files on disk exactly (each one's length and checksum).
- `lune run tests/run`: 182 passed, 0 failed.
- `stylua --check`: clean. `selene`: 0 errors, the one old warning (`Apartment.luau:319`).

**Temporary test assets:** none left. Everything made for tests (the trip route, test bikes,
the device setting) existed only during Play or was reset. `ServerStorage.RBX_ASSISTANT_ANIMGEN`
(the animations' editable clips) and `BikeSport` (the road bike in the shop window) are kept on
purpose. Place saved as version 374.

**Still open (⏳, master checklist Part G):** two players (each other's bikes, riding past,
purchases kept apart, one leaving while riding), the published game (the bike kept after
rejoining, old saves told once), a real phone (riding, the Garage, the HUD button, the prompts),
your own avatar on the saddle, and the server size. `checkpoint-bicycle` waits for those, or for
you to accept what's left.
