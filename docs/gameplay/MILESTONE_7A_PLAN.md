# Milestone 7A: bicycle cargo and multi-stop deliveries

**Approved for implementation 2026-12-12** (your "Milestone 7A — Planning Approval and
Implementation Authorization"). Baseline: commit d791fab, place version 419. The approved decisions
are below; the plan as reviewed follows them, unchanged, for the record. Where the two differ, the
approved decisions win.

## Approved decisions (2026-12-12)

**Cargo equipment:**

| Item | Level | Price | Capacity |
|---|---:|---:|---|
| Front Cargo Basket | 5 | $100 | 2 packages |
| Rear Rack and Panniers | 7 | $100 | +2 packages; needs the basket |
| Professional Bicycle Delivery Kit (both) | 7 | $200, or $100 with the basket | 4 packages |

- A fully equipped bike costs $500 with the $300 bicycle.
- Nobody ever pays twice for a component. The bundle gives ownership of both.
- Switching between owned configurations is free, except during an active route.
- Bought in Shopping's Vehicles tab and at Spoke & Pedal; fitted in the Garage. No new app.
- Ownership, prices, credits, compatibility and capacity are all checked on the server.

**Route types:** four, growing with level like the group dog walk:
- Maple Market, Threads and Hartwell Hardware delivery routes;
- the Main Street mixed route.

They must not crowd other work out of Grind Line calls.

**Pay** (initial values, to be measured and reviewed in Milestone 10):

| Route | Level | Base pay |
|---|---:|---:|
| Single delivery (unchanged) | 1 | $45 |
| Grocery or Threads double | 5 | $90 |
| Hardware double | 6 | $100 |
| Grocery or Threads triple | 7 | $135 |
| Hardware triple | 8 | $150 |
| Main Street mixed route | 10 | $225 |

- **Tip:** the existing delivery tip, at most 20%.
- **XP:** the existing pay-to-XP ratio.
- **Skills:** Logistics with the existing mappings.
- **Unchanged:** no existing pay, XP requirement or equipment price.

**The interaction:**
1. Accept on the Grind Line.
2. Go to the shop.
3. One pickup.
4. Get on the bike to load.
5. Follow the route.
6. Get off near the house.
7. Take that package to the door and hand it over. Getting off is never a delivery: the right
   package has to reach the right door.
8. The route moves on by itself.
9. One reward at the end.

**Route order:**
- Cargo is visible on the bike. Each package disappears when it's delivered.
- Routes are predetermined and efficient.
- The mixed route's order is worked out over the whole pickup-and-delivery sequence, not
  nearest-next.
- Planning a route by hand is saved for later commercial work.

**Partial routes (approved with safeguards):**

| Outcome | Paid |
|---|---|
| Whole route | Full base pay, the tip, XP, skill XP, +1 ★, counted as a finished route |
| Part of a route (disconnect, shutdown, game cancel or quit) | Only the delivered packages' preset shares of the base pay. No tip, no XP, no skill XP, no +1 ★, not a finished route, no achievement credit. Delivered packages are recorded on their own. |
| A quit | The existing confirmed quit and its −1 ★, even with partial pay |
| A technical end | No reputation penalty |
| Nothing delivered | Nothing paid |

**Financial integrity:**
- Each package's share is fixed when the assignment is made. A route's shares add up exactly to its
  base pay.
- Every settlement is made by the server, once.
- Nothing can be paid twice: no duplicate packages or credit, no full pay after a partial one, and
  nothing gained from reconnecting or cancelling.
- Limitations for a server crash are to be documented, with no guaranteed recovery claimed.

**Multiplayer:**
- Reserve as little as possible: per destination or per interaction.
- Players share counters. Packages belong to one assignment.
- Deliveries never block mowing, gardening, car washing or other work.
- Reservations are freed at once.
- No new houses.
- Report the theoretical capacity apart from any real test.

**Also approved:**
- **Performance:** measure the cost of fitted cargo and several routes at once; keep shadows and
  the look.
- **Phases:** proceed through the five phases, reporting at each. Stop for a significant
  architecture, economy or persistence problem, or a change to the approved design. Milestone 8
  waits for the 7A closeout review.

### How the approved design is built (decided while implementing)

**Reservations (your section 6):**
- **A route holds only its own route slot at the shop it starts from.** That's an invisible
  property such as "Threads route 2". No house or door is reserved.
- **Doors:** a route prefers doors no other delivery is heading to, but never blocks them. The
  handover at a door is a single moment, the doorstep sits outside every lawn, bed, car or fence
  work area, and nothing at a house is held.
- **Shops:** a mowing, gardening or car-washing job at a delivery house, and a shop's own window or
  sidewalk job, go on as normal.
- **Mixed route:** its other two counters aren't held at all. Packages are per assignment, so two
  players can collect at the same counter at once.
- **Slots:** 6 route slots per shop, settable in config.
- **Theoretical capacity:** 18 routes at once (6 × 3 shops). That's on top of the existing single
  orders: 3 each for Threads and Hartwell, and the residents' own grocery orders.
- **In practice:** the 8 houses mean that past about 8 stops in flight, doors are shared by more
  than one delivery. That's harmless but busier, and needs no new houses.
- **Not yet verified with real players.**

**Pickup:** arriving at the counter is the one pickup interaction, as single deliveries do today.
No extra button.

**Mixed route order:** every order of the three counters and four doors is tried (6 × 24
sequences), and the shortest is used.

## The plan as reviewed

Written 2026-12-12 from your "Milestone 7 Approval and Milestone 7A Planning Instructions".
**Nothing here is built.** Implementation starts only after you approve this plan. Each number
marked *proposed* or *recommended* needs your approval. The last section lists every decision.

The baseline is commit 7ec9eec and place version 419.

## 1. Purpose

- **Give the bicycle more practical value:** cargo work it can do that walking can't.
- **Add efficient delivery assignments:** several packages, one trip, one pay.
- **Make logistics an attractive career path,** without making other jobs financially pointless.
- **Build reusable cargo and route systems** that Westbridge's cars, vans, couriers and delivery
  businesses can use later. Bicycles are only the first vehicle to use them.

## 2. What already exists and is reused

| Existing system | What 7A reuses |
|---|---|
| **Single deliveries** (`Config/Groceries`, `JobService`) | Three shops (Maple Market, Threads, Hartwell Hardware), each with a counter and order slots. The eight Oak Ln and Birch Ct houses as drop-offs. Pathfinding-measured walk times. The time-based tip (on time 20%, within 1.5 × 10%). The per-trip minimum time (anti-cheat). The customer's thanks. **Unchanged:** still $45, on foot, level 1. |
| **The group dog walk** (`GroupDogWalk`, `Config/DogWalks`) | The proven pattern for one job with several stops in order (`legs`), a size that grows with level (2, 3, 4 dogs) and pay and XP per size (`DogWalks.terms`). Multi-stop deliveries copy it. |
| **Vehicles** (`Config/Vehicles`, `VehicleService`, `Util/VehicleRules`) | Ownership, Ride, Bring, Put away, parking rules, the server's speed limit (26 + 4) and the rule that deliveries are walked (`VehicleRules` "Delivery"). |
| **The Garage app** (`Util/Garage`, `GarageApp`) | The vehicle card and its buttons. The cargo section goes here. |
| **Items and Shopping** (`Config/Items`, `InventoryService`, `ShopApps`) | Buying on the server, ownership in `Inventory.Items`, Bank entries ("Vehicle Purchase: …"), the Vehicles tab, level locks. |
| **Navigation** (`NavigationController`, Maps) | The arrow and pins already follow a job's stops in order. A route of several doors is a list of stops. |
| **Rewards** (`JobService.complete`) | One base pay and one tip, as two Bank entries. XP, skill XP (Logistics, Customer Service), stars, Contacts, the work history (`Stats.ByJob`), the Skills app and the thank-you hook. |
| **Calls** (`CallService`, `Config/Calls`) | Job-first offers, recent types less likely, and the business owners as callers (Mr. Russo, Miss Harper, Mr. Wilson). |
| **Messages** (`MessageService`) | Thank-yous with cooldowns, and shop news (Mr. Cooper for the cargo equipment). |
| **Level-up cards** (`Config/Milestones`, `Unlocks`) | "New at level 5 / 7 / 10" entries. |

## 3. New systems (proposed architecture)

Everything is data plus pure helpers that Lune can test, with the server deciding.

```
Config/Cargo        package categories and sizes, cargo accessories' capacity, which vehicles take which
Config/Deliveries   the assignment catalog: pickups, packages per size, levels, pay, XP, skills
Util/Cargo          pure: a vehicle's capacity from its fitted accessories; can this load go on it
Util/DeliveryRoute  pure: stop order, target time, per-leg minimum times, package state changes
CargoService        server: what's fitted to each owned vehicle (saved), drawing it on the bike,
                    the packages loaded on it (shown to everyone; never proof of delivery)
JobService          one multi-stop assignment is one job: one call, one record, one payment
```

### Packages

| Field | Meaning |
|---|---|
| `id` | Unique per assignment, made by the server (`"<assignment>-P2"`). Never sent from the client. |
| `category` | `Grocery`, `Retail`, `Hardware`. Later: `Documents`, `BikeParts`, `Commercial`, `EventEquipment`. |
| `size` | `Standard` (1 cargo unit). Later: `Large` (2), `Bulky` (4, van only), `Pallet` (truck). |
| `from`, `to` | A pickup id (a shop counter) and a stop id (a house door). |
| `state` | `Waiting` (on the counter) → `Carried` (in hands) → `Loaded` (on the vehicle) → `Delivered`. One-way only. Each change is checked and made by the server, once. |

### Assignments

| Field | Meaning |
|---|---|
| `id` | Unique per server (the job's id). |
| `pickups` | One or more shop counters, in order. |
| `stops` | One or more doors, each with its packages. |
| `ordered` | `true` in 7A: the stops are visited in the order given. `false` later, for routes the player plans. |
| `requiredCapacity` | The cargo units its packages need. |
| `transport` | The vehicle kinds that may carry it (`Bicycle` in 7A; `Car`, `Pickup`, `Van`, `BoxTruck` later), or on foot. |
| `targetSeconds`, `minLegSeconds` | The timing for the tip, and the anti-cheat floor for each leg. |
| `rewards` | Pay, XP and skills for the whole assignment. Paid once, at the end. |

### Cargo accessories

A cargo accessory is an item (`Config/Items`) with:
- a new category, **`VehicleAccessory`**, and a slot on the vehicle (`FrontCargo`, `RearCargo`);
- `fits` (vehicle ids or kinds) and `cargo = { units, maxSize }`.

A vehicle's capacity is the sum of its fitted accessories' units. A package fits if its size is at
most the smallest `maxSize`.

This works the same later for a car's trunk (built in, no accessory) or a van's shelving. A
business-owned vehicle changes only who owns the vehicle, not the cargo rules.

## 4. Cargo equipment (proposed)

| Item | Level | Price | Capacity | Sold at | Visible |
|---|---:|---:|---:|---|---|
| Cruiser Bicycle (existing) | 5 | $300 | 0 (as today) | Spoke & Pedal, Shopping | yes |
| **Front Cargo Basket** | 5 | $100 | 2 Standard | Spoke & Pedal, Shopping | a wire basket on the handlebars |
| **Rear Rack and Panniers** | 7 | $100 | +2 Standard (4 in all) | Spoke & Pedal, Shopping | a rack over the back wheel with two side bags |

The **Professional Bicycle Delivery Kit** is the basket plus the rack and panniers: **$200 in all**,
matching your proposal.

### Recommended purchase structure: an add-on, never charged twice

- **Two items, each owned once:**
  - the **Front Cargo Basket** ($100);
  - the **Rear Rack and Panniers** ($100), which needs the basket.
- **The kit is a bundle, not a third item.**
  - Shopping shows it as "Professional Bicycle Delivery Kit: $200, or $100 if you own the basket".
  - Buying it without the basket buys both pieces at once: one payment of $200, with the two items
    listed in the Bank entry.
  - With the basket already owned, only the rack and panniers are bought ($100).
- **Why:** a standalone $200 kit would charge a basket owner for a second basket, or need refund
  rules. Two items with a bundle price can never double-charge, and the save stays simple (owned
  item ids, as for every item).

All are **permanently owned**. The Threads backpack stays cosmetic, with no capacity.

### Fitting and switching

- In the Garage, each owned vehicle gets a **Cargo** section. It shows:
  - what's fitted;
  - the capacity ("Carries 4 packages");
  - a **Fit / Remove** button per owned accessory that fits.
- Switching is free and instant, at any time except during a cargo assignment (the reason is
  shown).
- Fitted accessories show on the bike for everyone, while riding and when parked.
- What's fitted is saved, and comes back after rejoining.

### Where it's managed (recommendation)

- **Buying:** in **Shopping**'s Vehicles tab, under the Cruiser Bicycle as "Accessories", and at
  the Spoke & Pedal counter prompt (as the bike is sold today).
- **Fitting:** in the **Garage**.
- No new phone app.

## 5. Delivery assignments (proposed catalog)

**Four assignment types, not seven** (recommended). Each shop's route grows with level and
capacity, like the group dog walk grows with level. This keeps the call mix varied: seven new job
types would crowd out every other job in "job-first" calls.

| Assignment | Caller | Size by level (packages) | Needs |
|---|---|---|---|
| **Maple Market Route** | Mr. Russo | 2 at level 5, 3 at level 7 | Basket (2) or full kit (3) |
| **Threads Route** | Miss Harper | 2 at level 5, 3 at level 7 | The same |
| **Hartwell Route** | Mr. Wilson | 2 at level 6, 3 at level 8 | The same |
| **Main Street Mixed Route** | Mr. Russo (for all three shops) | 4 at level 10: one from each counter, plus one more | Full kit (4) |

- **The size offered** is the largest the player's level allows that their fitted capacity can
  carry. A level 7 player with only the basket is offered doubles.
- **Stops:** one package per house, with no house twice on one route. A route of N packages visits
  N of the eight houses.
- **Single deliveries stay exactly as they are,** for everyone (level 1, on foot, $45).

### Customer eligibility (recommended)

- **A shop's route:**
  - the player owns a bike with enough fitted capacity;
  - the player has finished at least **2 single deliveries for that shop** (a relationship first,
    from Contacts).
- **The mixed route:** level 10, the full kit, and at least one finished triple route.
- **Who is offered routes:** players who don't qualify are simply never offered them (no refused
  calls).

## 6. Pay, tips, XP and earnings per minute

### The model (simulated, not measured)

**Assumptions:**
- Distances: straight lines measured in Studio between the three counters and the eight houses,
  × 1.3 for streets.
- Stop order: nearest house first.
- Speeds: walking 16, the bike 26 studs/s.
- Fixed times: 8 s per stop (get off, hand over, get on), 10 s to load at a counter, 10 s for the
  call, and 20 s to reach the counter (13 s by bike).
- Other jobs use their call-card time (`estimatedSeconds`), plus 35 s on foot or 26 s by bike to
  reach them. That's how the Phase 7.1 pacing model works.
- Some call-card times look short (House Cleaning 60 s), so those jobs' per-minute figures are
  probably high.

**Real timings come from the player testing guide (session 4).**

| Job | Level | Pay | Seconds | $/min (base) | $/min (+20% tip) |
|---|---:|---:|---:|---:|---:|
| Single delivery (walked, today) | 1 | $45 | 63–71 | 38–43 | 46–51 |
| Car Wash (bike) | 2 | $100 | 146 | 41 | 49 |
| Window Cleaning (bike) | 4 | $125 | 126 | 60 | 71 |
| Leaf Blowing (bike) | 5 | $150 | 116 | 78 | 93 |
| House Cleaning (bike) | 6 | $175 | 86 | 122 | 147 |
| Fence Painting (bike) | 7 | $200 | 86 | 140 | 167 |
| Pressure Washing (bike) | 8 | $250 | 101 | 149 | 178 |
| Grounds Gardening (bike) | 6 | $175 | 206 | 51 | 61 |
| Center Gardening (bike) | 9 | $400 | 326 | 74 | 88 |
| **Your proposal:** double grocery/Threads | 5 | $100 | 65–66 | 90–93 | 108–111 |
| **Your proposal:** double hardware | 6 | $110 | 68 | 96 | 116 |
| **Your proposal:** triple grocery/Threads | 7 | $150 | 78–79 | 114–115 | 137–139 |
| **Your proposal:** triple hardware | 8 | $165 | 81 | 123 | 147 |
| **Your proposal:** mixed route | 10 | $225 | 121 | 111 | 133 |

**What it shows:**
- Your proposed doubles would pay about 20% more per minute than the best level 5 job (Leaf
  Blowing).
- The triples would be close to House Cleaning.
- That's attractive, but at level 5 it would make deliveries the obvious choice.

### Recommended values: the same pay per package as today, a premium only for the mixed route

| Assignment | Level | Pay | Per package | $/min (base) | XP | Logistics | Customer Service |
|---|---:|---:|---:|---:|---:|---:|---:|
| Single (unchanged) | 1 | $45 | $45 | 38–43 | 20 | 20 | 10 |
| Grocery / Threads double | 5 | **$90** | $45 | 83 | **40** | **40** | **15** |
| Hardware double | 6 | **$100** | $50 | 88 | **45** | **40** | **15** |
| Grocery / Threads triple | 7 | **$135** | $45 | 104 | **60** | **60** | **20** |
| Hardware triple | 8 | **$150** | $50 | 111 | **65** | **60** | **20** |
| Mixed route (3 pickups, 4 stops) | 10 | **$225** | $56 | 111 | **100** | **90** | **25** |

**The rules behind it:**
- **Pay:** $45 a package ($50 for Hartwell, whose counter is farthest from the houses). The bike
  and cargo pay off in time saved, not a higher rate. The mixed route keeps your $225, for its
  three pickups.
- **XP:** about 0.44 × pay, the same ratio as every existing job.
- **Logistics:** 20 per package (as today), with +10 for the mixed route's extra pickups.
- **Customer Service:** 10 for the assignment, +5 for each extra stop.
- **Quality bonus:** skill XP gets the existing quality bonus (`Skills.QUALITY_BONUS`).

**Where that leaves deliveries:**
- At level 5 a double earns a little more per minute than Leaf Blowing (83–88 against 78), for
  $400 of bike and basket.
- At level 7 to 8 a triple sits below House Cleaning, Fence Painting and Pressure Washing.
- Logistics is a good path, never the only sensible one.

### Tips (recommended)

**One tip for the whole assignment, from its time:**
- **Target time:** the sum of each leg's ride at bike speed × 1.25 (the existing slack), plus 8 s
  per stop and 10 s per pickup.
- **Tip:** on time 20%, within 1.5 × 10%, the existing tiers (`Groceries.quality`).
- **Timing starts** when the last package is picked up.

### Minimum times (anti-cheat)

- Each leg can't be faster than its straight-line distance at the bike's limit (30 studs/s), as
  single deliveries already do at 24.
- The server checks every stop's arrival time and position.
- The whole assignment's minimum is the sum of the legs.

### Effect on pacing (estimate)

Doubles and triples earn about twice the XP per minute of single deliveries. From level 5 a
logistics-minded player could reach level 10 somewhat sooner than the model's 81 minutes. That
moves towards your ~1 hour target, but it's a model and needs session 4's real times.

**No existing pay, XP or level changes.**

## 7. The interaction (mobile-friendly)

1. **The call** (Grind Line): for example, Miss Harper: "Three orders going out today: can your
   bike take them?" The call card shows packages, stops and the capacity needed.
2. **Ride to the shop.** Riding is allowed on the way (as for every job but single deliveries).
3. **Pick up:** one prompt at the counter, "Pick up 3 orders" (hold 0.5 s). All of the shop's
   packages for this assignment go into the player's hands as one stack. There's no prompt per
   package.
4. **Load:** walk out to the bike and get on. The stack is **loaded automatically**: the server
   checks capacity and moves each package to `Loaded`. The packages appear in the basket and
   panniers. There's no separate Load button.
5. **Ride to stop 1.** The arrow and Maps show the next door. The HUD job card shows "Stop 1 of 3
   · 3 packages · 16 Oak Ln".
6. **Get off** near the house (the existing Get off). That stop's package moves into the player's
   hands automatically; only that one leaves the bike.
7. **Hand over** at the door (the existing Drop, 5 studs). The server marks that package
   `Delivered`.
8. **Next stop.** The pin, arrow and HUD update by themselves. Repeat from step 5.
9. **After the last stop:** the reward card, one pay, one tip, and the customer's thanks.

**The mixed route** adds two more counters at step 3. The HUD shows "Pickup 2 of 3: Threads".

**On a phone:** two taps per assignment (accept, pick up), plus getting on and off the bike, which
players already do. Prompts use the existing 0.5 s hold and large tap targets.

## 8. Navigation

- **Order (recommended for 7A):** predetermined, nearest house first from the last counter.
  Simple, reliable and clear on a phone. The data allows player-chosen order later
  (`ordered = false`), for commercial routes.
- **Shown:**
  - the arrow and Maps pin for the next pickup or door;
  - the HUD's "Stop N of M", packages left and the next address.

  The Maps app lists the stops with ticks.
- **Updates:** automatic, when the server confirms a stop.

## 9. Vehicles and jobs (recommended rules)

| Situation | Behavior |
|---|---|
| **Single deliveries** | Unchanged: walked from the call to the door, no bike. |
| **Riding on a cargo route** | Allowed while packages are loaded or the player is heading to a counter. Never while carrying packages in hands: getting on loads them. |
| **Bringing the bike (Garage → Bring) during a route** | Allowed. The loaded packages come with the bike. Stop timing uses the player's own arrival, so this saves nothing. |
| **Putting the bike away while loaded** | Refused: "Deliver your packages first". Allowed before pickup and after the last stop. |
| **Changing cargo accessories during a route** | Refused for the whole assignment: "Finish your route first". |
| **Accepting without enough capacity** | Can't happen: the call isn't offered. If capacity drops between ringing and Accept (accessory removed), Accept says "Needs room for 3 packages" and the call goes, with no penalty. |
| **Dying** | The assignment carries on, as jobs do today. Packages on the bike stay on the bike. Packages in hands go back onto the bike. If the bike is too far away, the player gets them again at their next stop. |
| **Disconnecting, a server shutdown, or the game cancelling** | The assignment ends with **no penalty** (as today). Packages vanish and reservations are freed. What's paid for stops already made needs your decision (below). |
| **Quitting (confirmed)** | −1 ★ (the existing rule, once). The same partial-payment question applies. |
| **The bike lost** (fell out of the world, despawned) | It's brought back beside the player with its cargo, if possible. Otherwise the assignment is cancelled with no penalty. |
| **Someone else's bike** | Can't be ridden, brought, loaded or unloaded by anyone but its owner (the existing ownership check, extended to cargo). |

### Partial routes (needs approval; not built without it)

**Recommended:**
- For each package actually delivered: its share of the base pay and XP, with no tip, credited at
  the moment it ends.
- This applies both after a technical end (disconnect, shutdown, cancel) and after a quit. A quit
  still costs its −1 ★.
- **Why:** those customers got their orders, and nobody is punished for a crash.
- **Why it can't be exploited:** pay per package delivered is the same as finishing, minus the tip.

**The alternative:** nothing paid unless the route is finished, as single jobs today. It's simpler,
but a disconnect after two of three stops loses real work.

## 10. Multiplayer and reservations

- **Shops are never locked to one player.**
  - Each route takes one **order slot** at each shop it picks up from, as single orders do today
    (Threads and Hartwell have 3 each).
  - Recommended: Maple Market gets 3 slots for routes too, separate from residents' own grocery
    orders.
  - Several players can collect at the same counter at once.
- **Packages belong to one assignment.** Pickup, loading and handover all check the player's own
  assignment and package ids. Nobody can pick up, carry, load or hand over another player's
  package. A package can only move forward, once.
- **Houses aren't reserved for routes.**
  - A route prefers doors no other delivery is heading to (the existing `pickHouse` rule).
  - Other jobs at those houses carry on, as with single deliveries today.
  - A delivery never blocks a mowing job.
- **Paying once:** the job is removed before the reward is paid, so nothing can pay twice (as now).
  Packages are made only when the assignment starts.
- **Cleanup:** slots and packages are freed when the assignment ends, however it ends, including
  leaving (the existing `release` on PlayerRemoving).

### Capacity estimate (not verified with real players)

- **Shop slots:** 3 shops × 3 slots allows **9 routes at once**.
- **Doors:** there are only 8 houses, so with 2 to 4 stops each, about **3 routes at once never
  share a door**. More than that share doors, which works but feels busy.
- **Comfortable load:** about **3–4 route players at once** in Maplewood, plus any number on single
  deliveries.
- **Measuring it:** the real figure comes from the two-player test and later bigger tests.
- **Westbridge** adds more destinations.

## 11. Customers, Messages and dialogue

- **Callers:** Mr. Russo, Miss Harper and Mr. Wilson call for their shop's route, with new call
  lines:
  - a first route ("Two orders going out. Your bike has a basket now?");
  - returning;
  - triples ("Busy day: three for you").

  The lines are written into `Dialogue`, for your review with phase 7A.4.
- **Mr. Cooper's shop news** (the existing kind):
  - once at level 5: "Spoke & Pedal now has cargo baskets";
  - once at level 7: the rack and panniers.

  The texts are for your approval.
- **Thank-yous:** at most **one per assignment** (the caller), with the existing cooldowns. Never
  one per package.
- **No new characters.** The portraits and Contacts records are the existing ones.

## 12. Skills, Bank and work history

- **Skills:** Logistics and Customer Service, as single deliveries; no new skill. The Skills app's
  career figures come from saved data:
  - routes count in `Stats.ByJob`;
  - a new additive `Stats.PackagesDelivered` gives "Packages delivered".
- **Bank:** one "Job: Threads Route" entry and one tip entry per assignment. With partial pay
  (if approved): one "Job: Threads Route (2 of 3)" entry.

## 13. Save data

| Change | Kind |
|---|---|
| `Inventory.Items`: the two accessory ids when bought | Existing field |
| `Inventory.VehicleFit: { [vehicleId]: { [slot]: itemId } }` | New, additive, empty by default |
| `Stats.PackagesDelivered: number` | New, additive, 0 by default |

- Active assignments and packages are **not saved**. As jobs are today, they end with the session.
- No migration of existing data. If the template's reconcile doesn't add new fields to existing
  saves, `DataVersion` 5 → 6 with a step that adds the two defaults.

## 14. UI changes

| Where | Change |
|---|---|
| Garage | Each vehicle card gets a Cargo section: fitted accessories, capacity, and Fit / Remove. |
| Shopping, Vehicles tab | Accessories under the bike, "Fits: Cruiser Bicycle", "Carries 2 packages", and the kit bundle price. |
| Call card | Packages, stops and capacity needed. |
| HUD job card | Pickup or Stop N of M, packages left, the next address. |
| Maps | The route's stops with ticks. |
| Level-up cards | Level 5: the basket and double routes. Level 6: Hartwell routes. Level 7: the rack and triples. Level 10: the mixed route. |

## 15. Performance

- **Cargo is light.** Each fitted accessory is one or two meshes, welded to the bike, massless and
  with no collisions. Each loaded package is one small mesh (the existing grocery bag, Hartwell
  box and Threads bag props at a smaller scale), removed when delivered.
- **Cost:** about 8 extra parts per loaded bike. No new NPCs, sounds or scripts per player. No new
  per-frame work beyond what the bike does today.
- **Lighting and shadows** are unchanged.
- **The performance baseline before Westbridge** (streaming, district loading, client memory,
  asset replication, NPCs, traffic, rendering, multiplayer scale) is **not part of 7A**. No
  streaming experiments without your separate approval.
- **7A's own phone check:** FPS while riding a loaded bike on the route.

## 16. Assets

| Asset | How |
|---|---|
| Front cargo basket (wire, black) | Studio's mesh generator, realistic, sized to the Spoke & Pedal bike |
| Rear rack | The same |
| Two panniers (canvas, Spoke & Pedal green) | The same |
| Packages on the bike | The existing GroceryBag, HartwellBox and ThreadsBag props, scaled |
| Shopping pictures | 2 product pictures (basket; rack and panniers), as for Threads |

**Samples first:** the basket and the rack and panniers, on the bike, photographed for your
approval before anything else is built on them (as with the Threads samples).

## 17. Phases (recommended)

The original 7A.5 (rewards) is folded into 7A.3 and 7A.4: an assignment can't be tested end to end
without its reward, so rewards are built with the first one.

| Phase | Content | Done when |
|---|---|---|
| **7A.1 Cargo foundation** | `Config/Cargo`, `Config/Deliveries`, `Util/Cargo`, `Util/DeliveryRoute`, the new save fields, server validation. No visuals. | Lune tests: capacity, fits, routes, targets, minimums, one-way package states, no duplicates. |
| **7A.2 Cargo equipment** | Samples for your approval, then the basket, rack and panniers. Shopping items and the bundle; Garage fitting; visible on the bike; saved. | Bought, fitted, seen and kept in Studio. Your approval of the look. |
| **7A.3 Multi-stop system** | The Threads Route at size 2, end to end: call, pickup, auto-load, riding, stops, navigation, HUD, reward, tip, cancellation, cleanup and every edge case in section 9. | Every row of section 9 tested in Studio. |
| **7A.4 Route catalog and integration** | All four routes and sizes; eligibility; call lines; Mr. Cooper's news; the thank-you; level cards; Skills figures. | Each route done in Studio with the right pay and XP. Dialogue reviewed by you. |
| **7A.5 Testing and closeout** | Regression, multiplayer, persistence, phone, performance, the economic review, and updates to the checklist and guide. | Claude's checks done; your sessions added to the player testing guide. |

## 18. Testing

- **Lune:**
  - capacity and fit rules;
  - route order and target times;
  - per-leg minimums;
  - package states one-way only;
  - a reward once;
  - partial pay (if approved);
  - eligibility;
  - single deliveries unchanged;
  - the catalog total updated.
- **Studio (Claude):**
  - every route and size;
  - every edge case in section 9;
  - Bank entries;
  - no reservations left;
  - the regression of single deliveries, the bike, the Garage and Shopping.
- **Two players** (guide):
  - two routes from one shop at once;
  - can't touch each other's packages or bikes;
  - leaving mid-route frees everything.
- **Published:**
  - accessories and fitting kept;
  - `PackagesDelivered` kept;
  - partial pay credited once.
- **Phone:**
  - pickup and get-off prompts;
  - the HUD and the Garage cargo section;
  - FPS while riding loaded.

## 19. Technical risks

| Risk | How it's handled |
|---|---|
| Cargo changes how the bike handles | Every part massless and non-colliding; check riding feels the same. |
| Auto-load on mounting surprises players | A clear HUD line ("Get on your bike to load"), and the call card explains it. |
| The test bot gets stuck in Threads (Part A) | Pickups use the counter's existing prompt spot; real players confirm in the guide. |
| Studio ran at 7 FPS in 7.6, too slow for timed tests | Timing checks use the server's own times; the real timing is checked in the guide. |
| Partial pay at a disconnect saved late | Credit it in the same save update that ends the job, before the player's data is released. |
| Eight houses limit busy servers | Doors are shared when all are busy; Westbridge adds more. |
| Phone prompts too small or too many | Two prompts per route; the existing tap sizes. |

## 20. Decisions needed

1. **The cargo equipment:** basket $100 (level 5, 2 packages); rack and panniers $100 (level 7,
   +2), which needs the basket; the "Professional Bicycle Delivery Kit" as a $200 bundle (or $100
   with the basket). Instead of a standalone $200 kit.
2. **Where it's bought and fitted:** buying in Shopping (Vehicles tab) and at Spoke & Pedal;
   fitting in the Garage.
3. **Four route types growing with level** (like the group dog walk), instead of seven separate
   job types.
4. **Pay and XP:** the recommended values in section 6 ($45 a package, $50 for Hartwell, the mixed
   route $225), instead of the proposed $100 / $110 / $150 / $165 / $225.
5. **One tip** for the whole assignment, by time, with the existing tiers.
6. **Eligibility:** 2 single deliveries for that shop first; the mixed route after one triple.
7. **Predetermined stop order,** nearest first.
8. **Auto-load on mounting** and auto-unload on getting off.
9. **The vehicle rules** in section 9.
10. **Partial routes:** pay each delivered package's share (no tip), after both technical ends and
    quits (a quit still −1 ★); or nothing until finished.
11. **Maple Market's 3 route slots,** separate from residents' grocery orders.
12. **New save fields:** `Inventory.VehicleFit` and `Stats.PackagesDelivered`.
13. **Mr. Cooper's shop news** at levels 5 and 7 (texts with 7A.4).
14. **The phase structure** in section 17 (five phases).

## 21. Not in 7A

Westbridge, Brookhaven, Level 11+, cars, vans, trucks, business ownership, employees, financing,
fuel, maintenance, insurance, fleet management and Robux.

Larger package sizes, other categories (documents, bike parts, event equipment), cross-district
routes and player-planned routes are **documentation only**. The architecture above leaves room
for them.

## Progress

### Phase 7A.1: cargo foundation (done 2026-12-12)

**Built:**
- **`Config/Cargo`:** package sizes and categories, vehicle cargo slots, and the two accessories
  with their capacity.
- **`Config/Deliveries`:** the four routes with the approved levels, sizes, pay, XP and skills, and
  6 route slots per shop.
- **`Util/Cargo`:** capacity, what fits, and fitting checks.
- **`Util/DeliveryRoute`:** the shortest pickup-and-delivery order, target and minimum times, exact
  package shares, one-way package states and settlement.
- **Items:** the Front Cargo Basket ($100, level 5) and the Rear Rack and Panniers ($100, level 7),
  in Shopping's Vehicles tab after the bike.
  - The basket needs the bike; the rack needs the basket.
  - The Professional Bicycle Delivery Kit is a bundle that buys only the missing parts, in one
    payment and one Bank entry.
- **`CargoService`:** fitting and removing on the server, saved, never during a route. A new
  accessory is fitted at once. The Garage's view carries each vehicle's cargo.
- **New save fields:** `Inventory.VehicleFit`, `Stats.PackagesDelivered` and `Stats.LargestRoute`
  (the last is for the mixed route's "after a triple" rule). ProfileStore's Reconcile adds them to
  existing saves, so no DataVersion change was needed.

**Tests:**
- **Lune:** 223 pass (9 new for 7A). Three older catalog tests now count the bike's accessories.
- **Studio:**
  - the basket and kit refused without a bike, and the kit at level 6 ("Reach level 7");
  - at level 7 the kit charged $200 once, with both parts owned and fitted;
  - a second kit refused ("You already own the whole kit");
  - Remove and Fit gave capacities of 0, 2 (rack only) and 4;
  - an unknown accessory and a vehicle not owned were refused.

  Saving can't be tested in Studio; it's in the guide's published session.

**One-off:** in one early run, a kit bought straight after a dev reset was owned but not fitted.
Four later runs fitted both parts every time, so it wasn't reproduced. It's watched in 7A.5.

**Pacing model:** it now counts the bike's accessories as things to buy. A balanced buyer owns
everything at 106:12 instead of 100:42. Route earnings aren't in the model until 7A.4.

**Place:** version 421.

### Phase 7A.2: cargo equipment (done 2026-12-12)

**Built:**
- **Two realistic props** from Studio's mesh generator, at their fitted size:
  - `CargoBasket`: a black steel wire front basket;
  - `CargoPanniers`: a black rear rack with two green canvas panniers with leather straps.

  They're in `Config/Props` and in `ReplicatedStorage.PropMeshes` for Shopping's pictures.
- **On the bike:** `VehicleService` draws what's fitted inside the bike's body. The basket sits over
  the front wheel just under the handlebars; the rack sits over the rear wheel behind the saddle.
  - They touch nothing, can't be clicked or raycast, weigh nothing, and run no scripts or per-frame
    work. They still cast shadows.
  - Parked, they're anchored. Ridden, each is welded to the frame, so the lean on your own screen
    tilts them too.
  - Fitting or removing redraws them at once, parked or ridden.
- **Garage:** a Cargo box on the bike's card shows "Carries 4 packages" and each accessory as
  Fitted, Owned or Not owned, with Fit, Remove or Shop. During a route the buttons are greyed out,
  with the reason (wired in 7A.3).
- **Shopping, Vehicles tab:**
  - the bike, the basket, the rack and the kit, each with its picture;
  - the kit card's price is what you'd pay: $200, or $100 with the basket;
  - its confirm sheet says what it includes ("Includes the Rear Rack and Panniers (you have the
    Front Cargo Basket)");
  - a part you can't buy yet says why ("Needs the Cruiser Bicycle");
  - a bought accessory points to the Garage.
- **Spoke & Pedal counter:** "Buy · Cruiser Bicycle" first. With the bike it's "Shop · Baskets and
  racks", which opens Shopping's Vehicles tab. With everything it's "Open Garage".

**Defect found and fixed:** after getting off the bike, the rider's own screen could keep showing
the bike under them while the server had parked it beside them, about 7 studs away. The fitted
cargo made this visible.
- **Cause:** while ridden, the bike's parts belong to the rider's client.
- **Fix:** parking now takes the bike out of the world and puts it back, so every screen gets it
  where the server put it.
- This could also explain an earlier report of "Ride" not working right after getting off.

**Tests:**
- **Lune:** 225 pass (2 new: the Garage cargo view and the cargo props).
- **Studio:**
  - Kit at level 7: both parts fitted; on the bike while riding, parked, and after fitting or
    removing in each state. Measured from the frame: the basket was at +1.0 and the rack at +0.4,
    both as placed.
  - Garage Fit and Remove pressed on screen: the bike and "Carries 2/4 packages" changed.
  - Kit bought on screen as a basket owner: $100 and one Bank line.
  - Counter prompts in all three states.

**Performance:**
- A fitted bike adds 2 MeshParts (2 models; 2 welds while ridden). No collision, queries, touch,
  physics mass, scripts or per-frame work.
- The two meshes load once per client, with the other picture props.
- Not measured on a phone.

**Place:** version 425.
**Screenshots:** notes folder `phase7a2/`.

**For your review:** the basket and rack's look (the screenshots in `phase7a2/`).

### Phase 7A.3: multi-stop routes, the Threads Route (done 2026-12-12)

**Built (the Threads Route, end to end):**
- **The job:** `ThreadsRoute` in `Config/Jobs`, made from `Config/Deliveries`. It's one job with one
  call, one record and one payment. Miss Harper calls for it, with her own line ("I have several
  orders ready…").
  - Pay, XP and skills go by the number of packages, the same way group dog walks go by their
    dogs (`DogWalks.terms`, `Skills.awardFor`). The call card shows "Threads Route · 3 packages"
    and the size's pay.
- **Offered when:**
  - the player's level has the size;
  - their bike carries it;
  - they've finished 2 single Threads deliveries (`Deliveries.eligible`).

  If the cargo comes off between the ring and Accept, Accept says "Needs room for 3 packages" and
  the call goes, with no penalty.
- **Call share:** the four routes share one job type's chance of being picked (`Calls.FAMILIES`),
  so routes can't crowd other work out of calls.
- **Route slots:** 6 route slots at Threads, separate from its 3 single-order slots. Only the slot
  is held; houses never are.
- **Packages:** made when the call is accepted (`<call>-P1…`), each with its fixed share of the pay.
  The shares add up to the pay exactly (`DeliveryRoute.shares`).
  - A package's state only moves the way `DeliveryRoute.canMove` allows, and only on the server.
- **Pickup:** arriving at the counter (as in section 4). All the packages go into the player's
  hands, with the bag in hand. If they rode up to the counter, the packages go straight onto the
  bike.
- **The stops:**
  - Each package goes to a different house, picking houses no other delivery is heading to first.
    A house is let go as soon as its package is handed over.
  - The stops are put in the shortest order over the whole route (`DeliveryRoute.bestOrder`).
  - The tip's target time comes from the route's legs (`DeliveryRoute.targetSeconds`).
  - Each leg has a minimum time at the bike's top speed (anti-cheat).
- **Riding:** a route may be ridden from the call to the last stop (`VehicleRules` `rides`). Single
  deliveries are still walked.
  - **Getting on** loads every package in hands onto the cargo, up to what it holds. They show on
    the bike: two in the basket, one or two on the rack, each a small Threads bag. They touch
    nothing and weigh nothing.
  - **Getting off** takes only the next stop's package into the player's hands.
  - **Handing over** is the existing doorstep drop (5 studs), on foot only, with that stop's
    package in hand. The server checks all three. Getting off alone is never a delivery. The bag
    is left on the doorstep as before.
  - **The next stop** comes up by itself.
  - **The job card** reads "Stop 1 of 3 · 18 Oak Ln · 3 packages · 0:29 for the full tip".
- **Rules while a route is out:**
  - **Put away** is refused while packages are on the bike: "Deliver your packages first".
  - **Fitting or removing** cargo is refused: "Finish your route first", greyed out in the Garage.
  - **Bring** moves the bike with its packages.
  - **Dying** is like getting off: the bike parks with its packages and the next stop's package is
    in hand.
  - **No room to park** (the bike goes back to the Garage, an existing rule): every package goes
    into hands, and the route can be walked or the bike brought out again.
- **Finishing:** one payment of the route's pay ("Job: Threads Route"), a tip of at most 20% for
  time, XP and skills by size, +1 ★, one thank-you, and `Stats.ByJob`. Also adds to
  `Stats.PackagesDelivered` and `Stats.LargestRoute`.
- **Ending early** (approved): only the delivered packages' shares are paid, once, as "Job: Threads
  Route (1 of 3)". There's no tip, XP, skills, stars, completion record or thank-you; the packages
  count in `PackagesDelivered`.
  - **Quit:** keeps its −1 ★.
  - **Cancel or leaving:** no penalty.
  - **Nothing delivered:** nothing paid.
  - **Never twice:** a `settled` flag is set before paying, and the job is removed at once.
- **Leaving the game:** `PlayerDataService.beforeRelease` (new) pays a partial route just before
  the save is written and released. The usual cleanup then finds nothing left.
- **Persistence limits** (as planned, not a guarantee):
  - **Server shutdown:** the same hook also runs on `BindToClose`, but ProfileStore's own shutdown
    may close the save first, and then that partial pay is lost.
  - **Server crash:** nothing runs, so a partial route is lost. Active routes are never saved.

**Defects found and fixed:**
- Route slots at first used the single orders' slot names ("Threads order 1"), so a route
  could have held a single order's slot. They're now "Threads route 1…6"; checked in Studio, a
  single Threads order is still offered while a route is out.
- The job card's delivery countdown wrote over the route's "Stop N of M" line. The route now has
  its own countdown line.
- The "calls vary" test now simulates 12,000 calls instead of 3,000. With 20 job types, one
  customer's job sat just under its bar by chance: 0.746 of an even share against 0.75. At 12,000
  every job clears it, with the routes' share counted as one job type.

**Tests:**
- **Lune:** 226 pass, with one new test: the route job, pay by packages, eligibility, the call
  share, riding rules, shares and partial pay. stylua is clean; selene has only the old warning.
- **Studio (one player):**
  - **A full route:** ridden with 3 packages on the bike, handed over at 3 doors. It paid $135
    and a $27 tip (20%), 60 XP, Logistics 60 and Customer Service 20, in one payment.
  - **While riding at a door:** nothing was handed over. After getting off, it was.
  - **Getting off:** 1 package into hands, 2 stayed on the parked bike.
  - **Partial endings:**

    | Ending | Pay | Stars |
    |---|---|---|
    | Quit after 1 delivered | $45 | −1 |
    | Cancel after 2 delivered | $90 | no change |
    | The leaving cleanup after 1 delivered | $45 | no change |
    | Quit with nothing delivered | $0 | −1 |

    Each paid once, with the right Bank line, and no reservations were left.
  - **Eligibility:** no Threads Route offer after 0 or 1 single deliveries; offered after 2.
  - **Rule checks:**
    - Accept after the rack was removed: declined with "Needs room for 3 packages".
    - Remove during a route: refused.
    - Put away while loaded: refused.
    - Dying mid-route: the route carried on, with the next package in hand.
- **Not verified yet:**
  - **Really leaving the game:** Studio doesn't save, so it isn't checked with a real save.
  - **A server shutdown.**
  - **`PackagesDelivered` and `LargestRoute`:** no screen shows them until 7A.4.
  - **Two players:** 7A.5.
  - **A phone.**

**Note on parking:** a bike can't be parked on a house's lawn, driveway or doorway (existing rules).
The nearest spot is the sidewalk, about 26 studs from the door. Getting off there and walking up
works as planned. Getting off on the lawn sends the bike to the Garage with a message, and the
route goes on with the packages in hand. The rules are unchanged.

**Performance:** each loaded package is one small mesh (3 at most per bike in this route), drawn
only when the load changes. There's no collision, queries, touch, mass or per-frame work. Not
measured on a phone.

**Place:** version 429.
**Screenshots:** notes folder `phase7a3/`.

**For your review:**
- How the packages sit on the bike (`phase7a3/1-route-loaded-on-bike.jpg`).
- Miss Harper's route line and thank-you:
  - **Call:** "I have several orders ready for customers around Maplewood. Could you take them all
    on your bike?"
  - **Thank-you:** "Every order delivered! My customers were thrilled. Thank you for the whole
    route."

### Phase 7A.4: the route catalog and integration (done 2026-12-13)

**Built**
- The three other routes, as approved:
  - **Grocery Route** (Mr. Russo, Maple Market): 2 packages at level 5 ($90), 3 at level 7 ($135).
  - **Hardware Route** (Mr. Wilson, Hartwell Hardware): 2 at level 6 ($100), 3 at level 8 ($150).
  - **Main Street Route** (Mr. Russo): 4 packages from all three counters at level 10 ($225),
    offered after a finished route of 3.
- Each route has 6 route slots of its own at its shop, named "<shop> route n" like Threads'. The
  Grocery and Main Street routes share Maple Market's six. Single deliveries keep their own
  order slots, so routes never crowd them out.
- **Main Street multi-pickup.** The route starts at Maple Market. The Threads and Hartwell counters
  are stops on the way, and the whole sequence is ordered as one route. Each package is delivered
  only after its own counter: its stop `needs` that counter.
  - A counter stop is cleared on foot like a doorstep. Its packages go into your hands, and you
    load them onto the bike by getting on.
  - Nothing is left on a counter.
  - The job card says "Stop 3 of 6", counting counters and doors. The package count is taken from
    the deliveries.
- **Level-up cards.** Each route appears at its level. The bigger sizes ("Threads Route: 3
  packages" at 7, "Hardware Route: 3 packages" at 8) are shown at theirs. The basket and the rack
  and panniers are shown as vehicle gear.
- **Mr. Cooper's news.** Spoke & Pedal now advertises the cargo accessories through the existing
  shop-news system (its timing and once-only rules are unchanged).
  - The basket is advertised from level 5, to bike owners only.
  - The rack and panniers are advertised from level 7, to basket owners only. A new rule holds back
    an item whose `needs` you don't own.
  - The kit isn't advertised: it's sold as a bundle.
- **Skills app.** The work history shows "Packages delivered" once there are any.
- **Fixes to 7A.3:**
  - The loading loops counted stops by packages; they now walk every stop.
  - A shadowed variable in the HUD (selene) was renamed.
  - Single-delivery walk timing no longer measures route counters.

**Tests:** 227 pass. The new test covers each route's pay, XP and level, the unchanged single
delivery, the callers, Main Street eligibility, the counter-before-package ordering, the level
cards, Packages delivered and the news texts. stylua is clean. selene shows only the old Apartment
warning.

**Studio (place version 431, level 10, with the Professional kit)**

| Route | Packages | Pay | XP | Tip | Skills |
|---|---|---|---|---|---|
| Grocery | 3 | $135 | 60 | $27 | Logistics 90, Customer Service 30 |
| Hardware | 3 | $150 | 65 | $30 | Logistics 90, Customer Service 30 |
| Main Street | 4 (6 stops) | $225 | 100 | $45 | Logistics 135, Customer Service 38 |

- **Main Street run:**
  - Maple Market → Threads counter → Hartwell counter → 18 Oak Ln → 9 Birch Ct → 7 Birch Ct →
    5 Birch Ct.
  - All 4 packages rode on the bike after the counters, with the HUD reading "Stop 3 of 6 ·
    9 Birch Ct · 4 packages".
- **Main Street partial:** cancelled after 1 of 4 delivered. It paid $61, that package's fixed
  share, as "Job: Main Street Route (1 of 4)". No tip or XP, and no reservations left.
- Every tip was within 20%.
- **Screenshot:** notes folder `phase7a4/1-main-street-route-loaded.jpg`.

**Not verified here (for 7A.5):**
- Two players.
- A phone.
- Mr. Cooper's news arriving in play (it's on its 30-minute shop timing).
- The Packages delivered figure after a real save.
- Route offers arriving naturally on duty: the dev ring was used, and eligibility is covered by
  tests and 7A.3.

**For your review (dialogue):**
- **Mr. Russo, Grocery Route call:** "I've got a few grocery orders packed and ready. Could your
  bike take them around the neighborhood?"
- **Mr. Russo, Main Street Route call:** "All three shops on Main Street have orders going out
  today. Could you collect them and take them around on your bike?"
- **Mr. Wilson, Hardware Route call:** "I've got several orders boxed up for customers. Could you
  load them on your bike and get them out?"
- **Thank-yous:**
  - **Grocery:** "Every order made it out on time. My customers noticed. Thank you!"
  - **Main Street:** "You got the whole street's orders delivered. Main Street is lucky to have
    you!"
  - **Hardware:** "All those orders delivered in one trip. That's the kind of help I can count on."
- **Mr. Cooper's news:**
  - **Basket:** "We've got Front Cargo Baskets in at Spoke & Pedal! With one on your bike, the
    shops can send you out with two orders at a time."
  - **Rack:** "Ready to carry more? Our Rear Rack and Panniers fit behind your saddle and hold two
    more orders. Stop by Spoke & Pedal!"

### Phase 7A.5: testing and closeout (done 2026-12-13)

**Regression (Studio, one player, fresh save)**
- Single Grocery, Threads and Hardware deliveries are unchanged: $45, 20 XP, a 20% tip at full
  quality, Logistics 30 and Customer Service 15 (with the existing quality bonus).
- The bike, Garage cargo and Shopping kit all worked throughout. The kit was bought, the panniers
  removed and refitted, and the bike ridden, parked and loaded.
- No script errors in the console.
- Earlier phases' Studio checks (7A.2 to 7A.4) weren't repeated.

**Economic review: measured target times, not estimates**
- Each route's full-tip time was read from the server for 5 generated routes of each kind
  (Studio, place version 431).
- Per minute adds the plan's own overhead: 10 s for the call and 13 s to ride to the counter.

| Route | Level | Pay | Target (s), 5 samples | $/min base | $/min with 20% tip | Plan's estimate |
|---|---:|---:|---|---:|---:|---:|
| Grocery or Threads double | 5 | $90 | 33–45, typically 37 | 90 | 108 | 83 |
| Hardware double | 6 | $100 | 34–46, typically 42 | 92 | 111 | 88 |
| Grocery or Threads triple | 7 | $135 | 45–58, typically 51 | 109 | 131 | 104 |
| Hardware triple | 8 | $150 | 46–60, typically 53 | 118 | 142 | 111 |
| Main Street (4 packages, 6 stops) | 10 | $225 | 96–100 | 112 | 135 | 111 |

- **Compared with the plan:** the measured routes are 5–10% faster than the model. A double at
  level 5 earns about 15% more per minute than Leaf Blowing (78), against the plan's "a little
  more".
- **Compared with the high-level jobs:** triples stay below House Cleaning, Fence Painting and
  Pressure Washing (122–149).
- **Main Street** sits with the triples, as intended.
- **These are full-tip times.** Real players stop, steer and park, so real times will be longer.
- **No change recommended** until session 4 of the guide gives real times. Nothing has been
  changed.

**Multiplayer: what was investigated, and the capacity**
- **No per-destination reservations.**
  - A route prefers doors no other delivery is heading to, and shares doors only when all are
    busy.
  - Routes never reserve a house, so no other job is ever blocked.
  - The shop slot is released at every ending: finish, quit, cancel or disconnect. A death
    doesn't end the route. Verified in Studio: no reservations left after any ending.
- **Doorsteps:** routes use the existing front doors of the 8 Maplewood houses. No new houses or
  delivery points were added.
- **Packages:** each belongs to one assignment, and only its owner's stop can hand it over (one
  player in Studio; two players are in the guide).
- **Theoretical capacity (not verified):**
  - **Slots:** 18 routes at once: 6 route slots at each of Maple Market (shared by the Grocery
    and Main Street routes), Threads and Hartwell. Single deliveries keep their own slots.
  - **Doors:** with 8 doors and 2 to 4 packages a route, about 2 to 3 routes at once never share a
    door. Beyond that, doors are shared, which works but feels busier.
  - **A 36-player server:** the comfortable figure is about 3 to 4 routes at once, plus any number
    of single deliveries. Up to 18 is possible.
- **Verified capacity:** one player only. Two players are in the guide (session 1, rows 1.12 to
  1.16).

**Persistence and its limits**
- **Leaving:** a route's delivered shares are settled before the player's data is released
  (`PlayerDataService.beforeRelease`, ahead of ProfileStore's `EndSession`), so they're saved with
  the session's final save. ProfileStore's session lock stops a second server loading the data
  first.
- **A server shutdown** settles each player the same way from `BindToClose`. This is best effort:
  Roblox gives shutdown handlers about 30 seconds.
- **A server crash** runs no handlers. Anything since ProfileStore's last auto-save (up to 300
  seconds) is lost, including any shares delivered in that time. This is the same as every other
  job and purchase. Recovery isn't guaranteed.
- **A route isn't resumed after rejoining:** packages not yet delivered are simply gone, with no
  penalty.
- **Not verified:** Studio doesn't save. Guide session 2 (rows 2.7 to 2.9) covers the published
  game.

**Performance (Studio on this PC; a phone is still to do)**
- **Parts:** a loaded bike adds one part per package (two instances each). Three packages added 3
  parts.
- **Physics and shadows:** cargo is massless, never collides, touches or blocks raycasts, and
  keeps its shadow. No per-frame scripts were added.
- **Frame rate:** Studio's FPS while sitting on the bike was 13.2 empty and 12.9 with 3 packages,
  the same within noise. Studio here runs slowly (7.6 measured 7 FPS), so these figures only show
  there's no visible cost. They don't show phone performance.
- Lighting, shadows and tree shadows are unchanged. StreamingEnabled is untouched.
- **Physical mobile:** unverified (guide session 3).

**Future compatibility (documentation only)**
- **Vehicles:** cargo capacity is per vehicle and per accessory (`Config/Cargo`), and routes ask
  only for the player's best capacity (`CargoService.bestCapacity`). A later car or van can
  declare a larger capacity and slots without changing the route system.
- **Routes:** packages, shares and settlement don't depend on the bike, and a route's
  destinations are a list. Westbridge can add destinations and counters.
- Nothing for Westbridge, cars, vans or business ownership was built.

**Tests:** 228 pass (one added in 7A.5: Mr. Cooper's cargo news only reaches players who own what
it goes on). stylua is clean. selene shows only the old Apartment warning.

**Documentation updated**
- [MASTER_TEST_CHECKLIST.md](MASTER_TEST_CHECKLIST.md), Part J: Milestone 7A's checks and what's
  still to test.
- [PLAYER_TESTING_GUIDE.md](PLAYER_TESTING_GUIDE.md):
  - Session 1, rows 1.12 to 1.16: two players on routes.
  - Session 2, rows 2.7 to 2.9: cargo, partial pay and Packages delivered kept.
  - Session 3: a route on a phone.
  - Session 4: logging route times.

**Defects found in 7A.5:** none.

**For your decision**
1. **Dialogue:** the 7A.4 call lines, thank-yous and Mr. Cooper's news (listed above under 7A.4).
2. **Economy:** doubles come out about 15% above Leaf Blowing per minute at level 5. The
   recommendation is no change until real times come in.
3. **Closeout:** approval of Milestone 7A as development complete, with the player-testing items
   open. Milestone 8 hasn't been started.
