# Job expansion: review against the code (2026-12-09)

A check of the "Maplewood Job Economy & Expansion" spec against the code as it is at `checkpoint-maplewood-world`. Nothing has been built yet. Section 1 is what fits as is. Section 2 lists conflicts that need a decision. Section 3 lists what has to be built or changed. Section 4 is the order of work.

## 1. Already fits

- Starting cash $0, studio spawn, first call at 10 s, Mrs. Henderson first: all as specified, nothing to change.
- Pay and XP for the three existing jobs already match the table: $50 / 25, $75 / 35, $100 / 45.
- Pay and XP come only from config (`src/shared/Config/Jobs.luau`). The server checks every cleared spot for step, distance and speed. A job pays once (`JobService.complete` ends the job before the next call can ring). These carry over to new jobs.
- Declining or missing a call costs nothing.
- Site reservation, tools other players can see, and "everyone sees the work" all carry over.
- Saves: new fields can be added to `Template.luau` freely, and ProfileStore fills them in for old saves. No migration is needed unless an existing field is reshaped.
- Equipment speed upgrades: `Items.luau` already has `jobSpeedBonus`, and every step has `maxPerSecond`, `reach` and `minSeconds` to scale.
- Max level is 10, and the highest unlock is level 8, so the level curve needs no change.
- Every house has a working front door (`DoorService`) and an interior shell.

## 2. Conflicts that need a decision

### 2.1 "Target work time" vs the existing timing values
Each job has two timing values today:
- `minSeconds`: the job can't finish sooner (anti-cheat). Garden 30, mowing 30, car wash 35.
- `estimatedSeconds`: shown on the call card. Garden 90, mowing 90, car wash 120.

The spec's targets for the existing jobs (30 / 30 / 35) equal `minSeconds`, but real play takes about 60–120 s.
**Proposal:** treat the spec's target as the minimum time (anti-cheat floor), keep `estimatedSeconds` as the realistic estimate on the call card, and tune both by playtest.

### 2.2 Tips need a change to how steps end
Today a step ends by itself the moment it reaches its threshold (85%). Its leftovers are tidied away and the next tool is handed over. The job pays as soon as the last step does the same. So nobody can go past 85%, and the 95% / 100% tips could never happen. To let players keep working for a tip:
- Each step finishes by itself at 100%. From the threshold on, the job card shows a **Next step** button (or **Finish job** on the last step).
- Quality = the average cleared share of the steps that are measured. Steps that must reach 100% already (planting and watering) don't count toward the average, because they can't vary.
- This changes how the three existing jobs feel: they no longer jump ahead at 85%. That is the only way the tips can work for them.

**Spot reachability:** 100% must be reachable. Some lawn and car spots may sit in awkward places (against walls, under the car). Each site needs a test that every spot can be cleared, or "100%" should mean "everything reachable."

### 2.3 Tip rules for jobs that just finish or don't
Dog walking and grocery delivery have no coverage to measure.
**Proposal:**
- **Dog walking:** the base pay needs every required checkpoint. Each route has two optional extra checkpoints (for example a lap of the park loop): one gives the 10% tip, both give 20%.
- **Grocery delivery:** delivery within the target time gives 20%, within 1.5 times the target gives 10%, later gives base pay only.
- **House cleaning:** coverage of the vacuum and wipe areas, measured like the yard jobs. All the trash must be picked up.

### 2.4 Level gates and customer star gates
Today jobs are gated only by **customer stars**. Stars are, in practice, jobs finished. Each customer offers one or two job types.

Adding level gates:
- **Lawn mowing (level 2):** fine. Level 2 comes after the first job, and the mowing customers need 1 star.
- **Car wash (level 2):** conflict. Priya and Ms. Kim need **3 stars**, so car washes still won't ring until about the 3rd job, which is level 3. **Choose:**
  - (a) lower them to 1 star, so level 2 is the real gate; or
  - (b) keep 3 stars, and treat the level 2 in the table as nominal.
- **New jobs:** they should be offered by the existing 8 customers, with level as the only real gate. A fast player reaches each level after about:

  | Level | Jobs finished |
  |---|---|
  | 3 | 3 |
  | 4 | 5 |
  | 5 | 7 |
  | 6 | 10 |
  | 7 | 12 |
  | 8 | 15 |

  With the current star requirements (0–3), stars never block a job the player's level has unlocked. Keep it that way.

### 2.5 Two jobs can share the same ground
A site is reserved per house **and job type** (`lotId:JobType`). With the new jobs, different job types use the same ground:
- Car wash and pressure washing both use the driveway.
- Lawn mowing, leaf blowing and gardening share the yard.
- Window cleaning, gardening and fence painting happen at the same house.

So two players could be at one house at once, one blowing leaves across a lawn someone else is mowing.
**Proposal:** reserve per house (one active job per customer). It's simpler and matches "the customer called you."

### 2.6 No quit button
The spec asks for cleanup "after completion or abandonment." Today the only abandonment is leaving the game, which costs nothing. The phone text says quitting costs a star, but there is no quit button.
**Choose:**
- (a) add a **Quit job** button with a confirmation, at −1 star as the config says; or
- (b) add it with no penalty; or
- (c) leave it out for now. Cleanup on leaving the game already works.

### 2.7 Animations
There are **no character animations in the game yet**. Tools are welded to the hand and don't move with the arms. Dogs, carrying bags, wiping, painting and spraying all need animation. There are two ways:
- **Uploaded animations** (made with Studio's animation generator or the Animation Editor). They must be owned by the experience's owner, or they won't play. Creator Store dogs and animations owned by others also won't play.
- **Code-driven motion** (recommended): arm and tool motion from code on the character's joints, and dog legs and tail moved by code. No asset ownership issues, light on mobile, and it works the same for every rig.

### 2.8 Sounds
Only the mower has a recorded sound. The leaf blower and pressure washer need loops from the Creator Store that this experience is allowed to play (public or Roblox-made audio). Optional: spray, squeegee and vacuum.

### 2.9 Fences don't exist
No lot has a fence. Fence painting needs new fences on some lots. That is an environment change to Maplewood (style, color, which lots). **Proposal:** a weathered picket fence across the back yard of 4 of the 8 lots, painted white by the job.

### 2.10 How long finished work stays
Grass, mud and suds come back 8 s after a job. Finished gardens stay until the next gardening job there. Clean windows, painted fences and a washed driveway snapping back after 8 s would look wrong.
**Proposal:** use the garden rule for windows, fences, driveways and house interiors. The work stays done until the next job of that type at that house starts.

## 3. What has to be built or changed

| Area | Change |
|---|---|
| `Config/Jobs.luau` | Add `unlockLevel`, the tip tiers, and new step kinds. **Surface** (windows, fence boards, driveway grime) generalizes today's car-surface spots. **Route** is a checkpoint list for the dog. **Carry** is pickup then drop-off for groceries. **Pickup** is for trash. |
| `JobService` | Read sites from the kit buildings (`Workspace.Maplewood`, `Workspace.MainStreet`) as well as `Workspace.Map`, or have the map generator place invisible site markers. Add travel in legs (market, then house), route checkpoints with a server check that the dog is with the player, the **Next step / Finish** action, the quality calculation, tips, and per-house reservation. |
| `CallService` and `Calls.pickCaller` | Pick the **job type first**: unlocked by level, weighted away from the last two jobs offered. Then pick a free customer who offers that job. The first call stays Mrs. Henderson's garden. |
| `NPCs.luau` | Each customer offers several jobs, with a call line per job (today it's one line per customer). |
| Dog | A realistic dog model (generated, or from the Creator Store without its own scripts), with code-driven walk and idle. Owned by the player's physics so it follows smoothly, and seen by everyone. A leash rope from the hand to the collar. Breeds and routes are data. |
| Windows | Dirt and streak overlays on each window's glass that fade as it is cleaned, plus spray mist. The glass parts are already there (14–18 per house). |
| Grocery | The pickup point at the Maple Market counter (its purchase point is already there), bags in the hands, and a drop-off marker at the front door. Arrival is checked by distance, so a bicycle will work later. |
| Leaves | Scattered leaf meshes on the lawn that slide (tweened, not physics) toward a pile spot when the blower is near, plus a blower tool with an airflow effect and sound. |
| House cleaning | A small reusable interior kit for one or two rooms (floor dirt patches, dusty surfaces, trash pieces) on top of the existing shells, plus vacuum and cloth tools. |
| Fence | A fence kit with weathered boards that change color one board at a time, plus a roller or brush tool. |
| Pressure washing | Grime overlays on the driveway in soft, irregular patches (no square tiles) that fade under the spray, plus a washer tool, spray and mist, and sound. |
| Phone and HUD | Call card: the level gate is already shown by the pay and job; add a tip hint. Job card: the Next step / Finish button. Reward card: base pay, tip, total and XP. Bank: the tip as its own line. |
| Save | Optional per-job counts (`Stats.ByJob`). This is a new field, so no migration. |
| Dev panel | "Ring job…" for each job type, so each job can be tested on its own. |
| Tests (Lune) | The job-first picker, level gates, the quality and tip math, and the no-double-pay rule. |
| Map walk check | Add the market-to-house leg and the dog routes. |

## 4. Order of work (as in the spec)

**Shared groundwork, first:**
- level gates
- job-first calls
- Next step / Finish
- quality and tips
- per-house reservation
- reward card
- dev panel

The three existing jobs are retested after this groundwork. Then each new job is built, tested, committed and reported on its own, in this order:
1. Dog walking
2. Window cleaning
3. Grocery delivery
4. Leaf blowing
5. House cleaning
6. Fence painting
7. Pressure washing

The roadmap gets this milestone before Shopping and upgrades.

## 5. Progress (Milestone 3 approved 2026-12-09)

### Stage A: shared rules (done)

- **Config**: each job has `unlockLevel`, `order`, `minSeconds` and a realistic `estimatedSeconds`
  (Config/Jobs). Tips live in Config/Quality (85% base, 95% +10%, 100% +20%). Calls pick a job type
  first, with the last two job types offered weighted 0.25 and 0.5 (Config/Calls). Car wash
  customers now call from 1 ★.
- **Quality**: measured only on steps that don't need every spot; mandatory steps don't count.
  At the minimum the job card shows **Next step ▸ / Finish job ✓**; 100% moves on by itself.
  The server checks every spot (distance, speed) and works out the quality and tip.
- **Reward card**: base pay, customer tip, quality and tier, XP, +1 ★. The Bank gets two entries
  ("Job: …" and "Tip: <customer>").
- **Reservations**: one assignment per property (`Property` attribute, else the address), freed on
  finish, quit, cancel and when the player leaves.
- **Quit**: the job card's Quit button opens "Abandon Assignment?" (Continue Working / Abandon Job).
  Abandoning costs 1 ★ once (never below 0), no pay or XP, and is counted in `JobsAbandoned`.
  Leaving the game, a crash, the server closing or a game cancel cost nothing. Quitting again soon
  makes the next call wait 30, 60 then 90 s (within 5 minutes).
- **Stats** saved: jobs by type and by customer (Contacts), base earnings, tips, abandons, perfect
  jobs.
- **Arms and tools** (Config/ToolMotion, ToolMotionController): Roblox IK puts both hands on the
  mower and rake handles (the rake strokes in and out); a tool in the hand is held out and moved
  (trowel digs, can pours, sponge scrubs in circles, cloth wipes, hose sweeps). Runs on every
  player's screen, phone or computer; no animation assets.
- **Dev panel** (Studio only): ring any job, level ±, stars ±, finish at 85/95/100%, quit, cancel,
  a disconnect's cleanup, who can call now and which properties are reserved.

Tested in Studio: garden cleanup at 95% paid $50 + $5 tip in 30 s; mowing at 100% paid $75 + $15;
car wash at exactly 85% paid $100, no tip, in 35 s; quit took 1 ★ once (a second quit did nothing),
quitting at 0 ★ stayed at 0; the disconnect cleanup and a cancel left stars alone.

**Reachability** (tools/studio/reach-check.luau, run in a playtest): every possible spot at all 24
job sites (gardens, lawns and cars on all eight lots, 3,479 spots) has somewhere a character fits
within reach and a walking path to it. After moving the colonial porch beds, those three lots were
checked again: 0 unreachable.

### Stage B: customers (done)

- **16 customers** (Config/NPCs): the 8 homeowners, 3 apartment residents (1B, 2A, 2B; the
  player's 1A is never a customer), 3 business owners (Maple Market, Spoke & Pedal, Threads) and
  2 community reps (Community Center, Park). Each has a name, place, personality, the jobs they
  want, a level and star requirement, and a portrait field for the pictures still to come. They
  come in from level 1 to 9, no more than 4 new at any level; at least 3 starter jobs at 0 ★ at
  every level.
- **What they say** (Util/Dialogue): several lines each for a first call, a returning customer
  (1–2 jobs done) and a regular (3+), plus what they need for each job. Lines can mention the last
  job ("the garden still looks lovely"). Mrs. Henderson's first call uses the approved line.
- **Contacts** (ContactService): a customer is saved the moment they first call, and every
  finished job adds to their record (jobs by type, the last job and when, what they've paid). The
  phone's Contacts app lists only customers you've met: portrait (initials until the pictures
  arrive), place, jobs done and last job, New / Returning / Regular, and earnings.
- **First call** now counts from the character's first spawn: 10.09 s in the playtest.
- Listed jobs that don't exist yet (Stage C) are skipped for calls and don't warn.

Tested in Studio: Mrs. Henderson's introduction came first; three garden jobs for Mr. Brooks went
first call → returning → returning ("the garden still looks good"), and Contacts showed him as a
Regular with 3 jobs and $180. 41 Lune tests pass (16 customers, lines fill in fully, starter
work at 0 ★, 600 calls with no customer twice in a row).

**Waiting on Stage C:** the Community Center and the Park have no garden or lawn job sites yet, so
Mr. Collins and Mrs. Foster (and the apartment and business customers, whose jobs are all new)
won't call until those jobs and sites are added.

### Stage C, job 1: dog walking (done)

- **Job** (Config/Jobs `DogWalking`): level 3, $100, 45 XP, 45 s minimum. Three steps: walk the
  dog past the route's stops in order, two optional extra stops (one = 10% tip, both = 20%,
  "Head home" skips them), then bring the dog home. It only pays at the front door.
- **Customers with dogs** (Config/NPCs `dog`): Mrs. Morgan (Biscuit) and Mr. Davis (Pepper) at the
  apartments, and now Mr. Alvarez (Rocco, 12 Oak Ln) and Ms. Rivera (Sunny, 3 Birch Ct).
- **Routes** (Config/DogWalks, data only): Park loop from Maple Ave, Park loop from Main Street,
  and Birch Ct and Main Street. Pickups list which routes they use, so routes can be added later.
  Maplewood Park is on two of them, and on the extras of the third.
- **The dogs** (DogController): three rigged breeds from the same Creator Store maker (RSG_Ukraine,
  free, no scripts), kept in the place at ReplicatedStorage.Dogs: Golden Retriever (72361172511972;
  Biscuit and Sunny), Border Collie (83794163005051; Rocco) and Black Labrador (115260609288950;
  Pepper). They share one rig and walk, so a breed is a few lines of data. Their own walk and idle
  keyframes are played on their bones from code (no uploaded animations). The dog follows its
  walker's path a little behind and out to the right, on the leash hand's side so the leash stays
  clear of the walker's legs; it turns smoothly, stays on the ground and catches up after a
  respawn. Retriever coats (golden, cream, red) and sizes vary. A red leash runs from the loop in
  the hand to the collar and sags a little with slack. The same maker sells rigged Beagle, Cocker
  Spaniel, Papillon, Sheltie and Terrier dogs ($7.99 each) that would drop in the same way. Every player sees every dog.
- **Walking pace:** 8 studs/s while the leash is on (players otherwise walk at 16), chosen by eye
  so the dogs truly walk. One setting (`DogWalks.WALK_SPEED`). (It was 10, then 6, on 2026-12-09.)
- **Guide:** the trail and pin lead from stop to stop, with the stop's name on the pin. The job
  card shows "Walk Rocco · stop 2 of 5".

**Route check** (tools/studio/route-check.luau, pathfinding in a playtest): every walk is
walkable. Real walking times at the first leash pace of 10 studs/s, without / with the extra
stops (at today's pace of 8, each takes 1.25 times as long):

| Pickup | Route | Base | With extras |
|---|---|---|---|
| Maplewood Apts (1B, 2A) | Park loop from Maple Ave | 48 s | 66 s |
| Maplewood Apts (1B, 2A) | Park loop from Main Street | 54 s | 66 s |
| 12 Oak Ln | Park loop from Maple Ave | 57 s | 76 s |
| 12 Oak Ln | Park loop from Main Street | 70 s | 82 s |
| 3 Birch Ct | Birch Ct and Main Street | 68 s | 98 s |

Tested in Studio: Rocco's walk with both extra stops took 95 s and paid $100 + $20; with one
extra stop and Head home, $100 + $10; quitting mid-walk took 1 ★, removed the dog and put the
walking speed back; a respawn mid-walk brought the dog back; cancel removes it with no penalty.

### Stage C, job 2: window cleaning (done)

- **Job** (Config/Jobs `WindowCleaning`): level 4, $125, 55 XP, 45 s minimum. Two steps on the
  same patches of glass: wash the windows with a strip washer (the grime turns to a soapy film),
  then squeegee them dry (the film comes off, with a glint now and then). 85% to finish; 95% and
  100% earn the usual tips.
- **Which windows** (Config/Windows, data and pure helpers): the customer's building is their house
  (by its Address) or one of the listed buildings (Maple Market, Spoke & Pedal, Threads, Community
  Center). JobService finds its glass panes (Glass and TransomGlass, not mirrors, door slabs or
  garage lites) whose top is at most 12 studs up and that a player can stand in front of. Upstairs
  windows are left out. Patches a bench or produce stand blocks are dropped; one a step to the side
  is fine. Whole panes are taken nearest the front first, up to 90 patches. The pin is on the ground
  in front of the front window.
- **Apartment residents:** Miss Reed (2B) no longer offers window cleaning, because all of 2B's
  windows are upstairs. No apartment customer gets a window job (a test checks this).
- **The look** (WorkController): see-through dirt patches drawn by tools/textures/make-window-dirt.luau
  (a grey-brown haze with rain streaks, and a milky soap film with bubbles), overlapping so a pane
  looks evenly dirty. Washing fades the dirt into soap with a fine mist of spray; the squeegee fades
  the soap off, leaving clear glass. Clean windows stay clean until that customer's next window job.
- **The tools** (EquipmentService): a realistic strip washer and squeegee head (Studio-generated
  meshes, Config/Props) on an aluminium pole, held up in both hands and leaning toward the glass.
  Like the rake, the pole hangs on a joint every screen moves (Config/ToolMotion): the washer is
  wiped side to side, the squeegee pulled down in strokes. Soapy water drips off the washer.
- **Pace:** the pole works 6 patches a second through whatever glass it reaches, top first
  (the step's `pace`), so walking past a shop window doesn't wipe it all at once. The server's
  speed limit is 9 a second.

**Reach check** (pathfinding in a playtest, from the front marker to a standing place for every
patch): all seven window sites, 0 unreachable. 16 Oak Ln has 78 patches on 13 panes (house and
garage), 3 Birch Ct 84, 7 Birch Ct 70, Maple Market 50, Spoke & Pedal 70, Threads 75 and the
Community Center 90.

Tested in Studio, with a test player walking pane to pane: 16 Oak Ln, Spoke & Pedal and the
Community Center each paid $125 + $25 (100%) and 55 XP with nothing refused. The test player took
about 45 s (22 s a step), which is quicker than a person aiming at the windows will be, so expect
about 70 to 100 s. Car wash and gardening still work after the shared changes.

### Stage C, job 3: grocery delivery (done)

- **Job** (Config/Jobs `GroceryDelivery`): level 4, $125, 55 XP (since made a starter job: level 1,
  $45, 20 XP; see "Grocery delivery as a starter job" below). The call sends the player to the
  Maple Market counter (the pin says "Maple Market counter"), where the order is waiting: a paper bag
  of groceries on the counter. Reaching the counter picks it up. The player carries it, hugged in
  both arms, to the customer's front door. Arriving there (checked by distance, so a bicycle or car
  later needs no change) hands it over: pay, XP, and the customer's thanks on screen.
- **Where it goes** (Config/Groceries): apartment residents (Mrs. Morgan, Mr. Davis, Miss
  Reed) get theirs at the Maplewood Apartments front door; Mr. Russo's market orders go to one
  of eight houses on Oak Ln and Birch Ct, chosen at random.
- **Tips from time** (the review's rule): each drop-off gets its own target time, measured once by
  pathfinding when the server starts (walking pace plus a quarter, plus 8 s for the shop door).
  On time earns 20%; up to half as long again, 10%; later, just the pay. The job card counts down
  ("0:10 for the full tip", then "for a small tip").
- **Balancing change:** the spec's 60 s target doesn't fit here, because the real trips take 10 to
  25 s on foot. Instead of making the player wait, the job-wide minimum is 5 s and each trip has its
  own minimum from the straight-line distance at 24 studs a second (faster than walking, so only a
  teleport is refused). Raising that speed is all a bicycle will need.
- **The look:** the order bag (a Studio-generated mesh, Config/Props `GroceryBag`) waits on the
  counter, is carried in both arms with a slight bob, and is left on the doorstep for 40 s after
  delivery, then fades.

Tested in Studio: Mrs. Morgan's order went from the counter to the apartment door in 10.6 s
(target 21 s) and paid $125 + $25 (100%) and 55 XP. Mr. Russo's order to 18 Oak Ln (target 24 s)
paid $125 with no tip when the test walker got held up for 95 s. Dog walking, gardening and window
cleaning still start with the right tools and pay. Not tested with two players.

### Customer roster update

The last eight customers now follow the final roster (with portraits in `customers/`): Mrs. Morgan
(Apts 1B, Biscuit), Mr. Davis (Apts 2A, Pepper), Miss Reed (Apts 2B), Mr. Russo (Maple Market),
Mr. Cooper (Spoke & Pedal), Miss Harper (Threads), Mr. Collins (Community Center) and Mrs. Foster
(Maplewood Park). They replace Mr. Okafor, Ms. Delgado, Mrs. Lindqvist, Jamie Cole, Ms. Laurent,
Mrs. Washington and Mr. Haddad, keeping the same units, jobs, dogs and unlock levels.

### Window cleaning fixes and the duty switch

- **Window pole:** standing close to the house, the pole now slides back on every screen so the
  washer rests on the glass and stays in the player's hands (Config/ToolMotion `wall`). Tool
  pieces use fixed-offset welds, so a tool handed over while walking can't land out of place.
- **The last few panes:** once the minimum is washed, the trail and pin lead to the nearest dirty
  patch left ("Dirty glass"), and turn off when none is left.
- **On duty / off duty:** a switch at the top of the Grind Line app. Off duty, no calls ring; a
  call ringing when the player switches off is declined with no penalty, and a job already taken
  carries on. Back on duty, a call comes 5 to 12 s later. It lasts for the session.

### Stage C, job 4: leaf blowing (done)

- **Job** (Config/Jobs `LeafBlowing`): level 5, $150, 65 XP. Minimum time by place (2026-12-11, was the
  spec's 50 s): 30 s at a house lawn (about 200 leaves, 30 to 40 s to blow), 15 s at the shops
  (about 20 s), 18 s at the Community Center, 20 s at the Park (`Leaves.HOUSE_MIN_SECONDS` and each
  place's `minSeconds`; the last two are estimates from their size, not timed yet).
  One step: blow the leaves into the piles. 85% to finish; 95% and 100% earn the usual tips.
- **Where** (Config/Leaves, data and pure helpers): at a house, the front lawn (the lawn mowing
  site), with two piles on the lawn's street edge, one each side of the front walk. Maple Market,
  Spoke & Pedal and Threads have the sidewalk in front of the shop; the Community Center its
  forecourt and side walk; Maplewood Park its main path in from Maple Ave. Each place lists its
  own piles. Customers: Mrs. Henderson, Mr. Alvarez, Ms. Kim, Mr. Russo, Mr. Cooper, Miss Harper,
  Mr. Collins and Mrs. Foster (the first jobs the Community Center and the Park can offer).
- **The look** (WorkController): fallen maple and oak leaves (the garden's leaf meshes) lie loose
  and flat over the area, about six to a patch, so patches run together into a natural scatter
  with no tiles. The blower works through the nearest leaves in front of it, 10 patches a second;
  each patch hops up and tumbles along the ground into the nearest pile, which grows into a mound.
  When the job is done the piles are bagged: two paper lawn bags full of leaves (a Studio-generated
  mesh, Config/Props `LeafBag`) stand where each pile was for 90 s, on a clear lawn.
- **The tool** (EquipmentService): a handheld leaf blower (Studio-generated mesh, Config/Props
  `Blower`) held at the right hip by its top handle, the tube aimed at the ground in front. It is
  swept side to side, a faint stream of air comes out of the nozzle, and the motor runs (Creator
  Store, Pro Sound Effects "Leaf Blower 4", looped; everyone nearby hears it).

Tested in Studio: all eight leaf sites ring and lay out (16 Oak Ln 178 patches, 12 Oak Ln and
9 Birch Ct 178, Maple Market 73, Spoke & Pedal 40, Threads 63, Community Center 57, the Park 66),
each at the right ground height. Walking 16 Oak Ln's lawn in rows reached the 85% minimum in
29 s; finishing every leaf and waiting out the minimum paid $150 + $30 (100%), 65 XP and +1 ★,
and left four bags of leaves on a clear lawn. Window cleaning, car wash, gardening, dog walking,
mowing and grocery delivery still start with the right tools and pay. Not tested with two
players.

### Stage C, job 5: house cleaning (done)

- **Where**: Mr. Davis (2A) and Miss Reed (2B), the two customers who want it, live upstairs in
  Maplewood Apartments, which had no upstairs inside. The building kit (src/kit/Apartment.luau)
  now builds it: a wooden stair up the back wall to a landing and a working back door, a short hall
  with a working door and a brass number to each unit, and two open-plan units with ceiling lights.
  Each unit has a living room by the front windows: a sofa facing a TV on its stand across a
  coffee table, an armchair, a side table with a lamp and a bookshelf. The furniture is
  Studio-generated meshes (Config/Props) that PropService puts into placeholders the kit lays out,
  so both units (and any later one) are furnished from the same kit. The rest of each unit is
  left empty for now. Paths can go through closed doors (the guide's trail leads up the stair and
  in), and arriving means standing in the living room: not in the hall, not in the player's studio
  underneath.
- **Job** (Config/Jobs `HouseCleaning`): level 6, $175, 75 XP, 60 s on the call card, 30 s
  minimum. Three steps:
  1. Pick up the trash (a trash bag in the left hand): about six pieces (a pizza box, soda cans,
     paper balls) on the floor; every piece must go. Each flies into the bag.
  2. Dust the furniture (a cloth, wiped side to side low over the top): a dust film on the coffee
     table, the TV stand (not under the TV) and the side table.
  3. Vacuum the floor (a canister vacuum rolled in front, the brush pushed in and out, the motor
     running): dark dust and crumbs on the floor, not under the furniture.
  Dusting and vacuuming need 85% each and set the tip (95% +10%, 100% +20%); the trash doesn't
  count toward the tip because all of it is required.
- **The look**: the dust is soft see-through patches (tools/textures/make-ground-dirt.luau) a
  little wider than a spot, so they blend into one dusty floor or tabletop with no tiles, and
  fade as the vacuum or cloth goes over them. Before: a grey, crumb-strewn floor, dusty tabletops
  and trash. After: clean wood.

Tested in Studio: both units ring. Walking from the foot of the stair, up, through the back door,
down the hall and through 2B's door works; standing in the hall or in the studio below doesn't
start the work. A run in 2A: trash 6 pieces, dusting 12 spots in about 7 s, vacuuming 46 spots
in about 19 s; with walking, about 40 s of work in all. It paid $175 + $35 (100%); an earlier
run at 98% paid $175 + $18. Gardening, mowing, car wash, window cleaning, leaf blowing, grocery
delivery and dog walking still start with the right tools. Not tested with two players.
Limitations: the bedrooms are empty, a piece of trash can land behind the sofa (reachable, but
easy to miss), and the vacuum sound loops a stretch of a recording chosen without listening.

### Stage C, job 6: fence painting (done)

- **Where**: a white picket fence now runs along the sidewalk in front of 12 Oak Ln (Mr. Alvarez),
  18 Oak Ln (Mr. Brooks), 5 Birch Ct (Mr. Nguyen) and 7 Birch Ct (Mrs. Grant), the customers who
  want it painted (src/kit/Fences.luau, lots listed in MaplewoodLots.Fences). Two runs per lot,
  leaving the front walk and the driveway open: pickets with pointed tops facing the street, and
  posts with caps and two rails behind them. It is built weathered (grey, Config/Fences).
- **Job** (Config/Jobs `FencePainting`): level 7, $200, 85 XP, 60 s on the call card, 40 s
  minimum. One step: paint the fence. Each picket and each post (with the rails to the next
  post) is a spot, 62 in all. 85% to finish; 95% and 100% earn the usual tips.
- **The tool** (EquipmentService): a paintbrush (Studio-generated mesh) held out at the pickets
  and stroked up and down, and an open can of white paint hanging from the other hand by its
  handle.
- **The look** (WorkController): the brush paints the pickets in reach a couple a second; each
  one turns from grey to white as it is painted, on every screen. A finished fence stays white
  (until the next fence job there); a cancelled job's fence goes back to grey.

Tested in Studio: walking the length of 7 Birch Ct's fence painted all 62 pieces in about 28 s;
the job finished at the 40 s minimum and paid $200 + $40 (100%), 85 XP and +1 ★. A faster walk
at 12 Oak Ln left 5 pieces and paid $200 at 91% (the pace was raised after that run). The
finished fence stayed white; a cancelled one went back to grey. Gardening, mowing, car wash,
window cleaning, leaf blowing, grocery delivery, dog walking and house cleaning still start with
their spots. Not tested with two players. Limitations: one coat of flat white (the wood grain
shows through), the brush has no paint-stroke sound yet, and painting is sideways along the
fence only (the inside faces are not painted).

### Stage C, job 7: pressure washing (done)

- **Where**: at a house the driveway and the front walk (Priya Shah at 14 Oak Ln, Mr. Nguyen at
  5 Birch Ct, Ms. Kim at 9 Birch Ct); elsewhere the paving the leaf blowing job uses
  (Config/Leaves): Maple Market's, Spoke & Pedal's and Threads' sidewalks (Mr. Russo, Mr. Cooper,
  Miss Harper), the Community Center's forecourt and side walk (Mr. Collins) and the park's main
  path (Mrs. Foster). Nothing under a parked car.
- **Job** (Config/Jobs `PressureWashing`): level 8, $250, 100 XP, 75 s on the call card, 45 s
  minimum. One step: wash off the grime. 85% to finish; 95% and 100% earn the usual tips.
- **The look**: dark oil-and-dirt patches (tools/textures/make-ground-dirt.luau, `DriveGrime`)
  over about half the paving, running together into a grimy driveway or sidewalk (88 to 131
  patches a site). The jet washes the patches in front of it a few a second; each fades, with a
  splash now and then. Washed paving stays clean (until the next washing job there).
- **The tool** (EquipmentService): a spray gun with a long lance (Studio-generated mesh) held low
  in both hands and swept side to side, a jet of water from the nozzle to the ground about 3
  studs ahead, and spray rising where it lands; the washer runs (Creator Store "Pressure Washer
  Sound", looped). The machine itself (Studio-generated mesh, on wheels) is set down beside the
  player when they arrive, and taken away when the job ends.

Tested in Studio: all eight sites ring and lay out (Maple Market 88, Spoke & Pedal 52, Threads
76, Community Center 70, the park 98, each house 131). Washing 14 Oak Ln's driveway in five
lanes and then the front walk took 75 s and cleared 129 of 131 patches; finishing paid $250 +
$25 (98%), 100 XP and +1 ★, and the paving stayed clean. Gardening, mowing, car wash, window
cleaning, leaf blowing, grocery delivery, dog walking, house cleaning and fence painting still
start with their spots. Not tested with two players. Limitations: no hose between the machine
and the gun, the washer sound is a short (2.6 s) loop, and at the shops the work is quicker
than the 45 s minimum (the job waits out the minimum).

### Sounds

All from the Creator Store, made by Roblox's partner Pro Sound Effects or another public upload,
so the experience is allowed to play them (Config/Sounds):

| Sound | Where | Recording |
|---|---|---|
| Mower | the mower engine, looped | "LawnMowerEngineRunningLoop" |
| Blower | the leaf blower motor, looped | "Leaf Blower 4" (58 s) |
| Vacuum | the vacuum's running part, looped | "Vacuum Cleaner 1" (16 s) |
| PressureWasher | the washer's engine, looped | "Pressure Washer Sound" (2.6 s) |
| Spray (new) | water hitting the ground, looped, at the car wash hose's nozzle and where the pressure washer's jet lands | "Rain Very Hard Splattery Rain Fall 1", a sprinkler (41 s) |
| Squeegee (new) | a short squeak each time the squeegee clears a pane spot, at most one every 0.3 s, from a random part of the recording | "Rubber Scrapes Squeaks Rubs 2" (10 s) |
| Brush (new) | a soft rasp as each picket or post is painted, at most one every 0.3 s | "Sand Paper Rubbing Course Sheet On Wood 1" (1.2 s) |

Looped sounds are on the tool, so everyone nearby hears them. The squeegee and brush sounds play at
the spot on every player's screen, at slightly different pitches, and never while work that was
already done is being put back for someone who joins.

Tested in Studio: the washer's engine and the spray both play during pressure washing; the hose
nozzle has its spray loop playing; painting along 12 Oak Ln's fence played 21 brush strokes in
8 s. The squeegee sound wasn't heard in a test (the test couldn't reach the wiping step) but runs
the same code as the brush. No sound was listened to by a person: the volumes are a first guess.

### Stage D: the whole milestone, checked again (done)

Run in a Studio playtest on 2026-12-09, with the scripts synced by Rojo:

- **Level gates**: at level 1, eight calls in a row were all garden cleanup. At level 4 the calls
  were garden cleanup, dog walking and window cleaning; nothing above level 4 rang.
- **Every job, called, worked and paid** (the dev panel's finish at 85%, 95% or 100%):

| Job | Site | Quality | Pay + tip | XP |
|---|---|---|---|---|
| Garden cleanup | 18 Oak Ln | 95% | $50 + $5 | 25 |
| Mowing | 12 Oak Ln | 100% | $75 + $15 | 35 |
| Car wash | 9 Birch Ct | 85% | $100 + $0 | 45 |
| Window cleaning | Community Center | 95% | $125 + $13 | 55 |
| Leaf blowing | Spoke & Pedal | 100% | $150 + $30 | 65 |
| Grocery delivery | Apartment 2A | 95% | $125 + $13 | 55 |
| Dog walking | Apartment 1B | 100% | $100 + $20 | 45 |
| House cleaning | Apartment 2A | 85% | $175 + $0 | 75 |
| Fence painting | 12 Oak Ln | 95% | $200 + $20 | 85 |
| Pressure washing | Community Center | 100% | $250 + $50 | 100 |

  Each added +1 ★, and the cash went up by exactly the pay and tip.
- `lune run tests/run`: 48 passed. selene, stylua and `rojo build` clean. No script errors in the
  output. The only warnings were known ones: the park and Community Center customers offer
  gardening and mowing but have no such sites yet (see Stage B), and some assets were still
  being processed by Roblox.

Not covered: two players at once (only one test player), and listening to the sounds.

Checkpoint: `checkpoint-maplewood-job-expansion`.

### Grocery delivery as a starter job (2026-12-09)

The owner found grocery delivery paid a lot for very little work, so it is now a starter job:
**level 1, $45, 20 XP** (was level 4, $125, 55 XP). Garden cleanup ($50, 25 XP) is the other
level 1 job.

- **Starter jobs** (Config/Jobs `starter`): every customer who wants the job calls for it from the
  start, at level 1 and 0 stars, whatever their own level and stars. Their other jobs keep the usual
  gates. So Mrs. Morgan (1B), Mr. Davis (2A), Miss Reed (2B) and Mr. Russo (Maple Market) can order
  groceries from a new player's first minutes, and still only call about dog walking, house
  cleaning, window cleaning and the rest once the player's level and stars allow. A customer who
  first calls about groceries is added to Contacts then, so a new player meets them earlier than
  before.
- Calling back about a missed grocery call works the same way.
- The first call is still always Mrs. Henderson's garden.
- With two job types at level 1, the calls go back and forth between garden cleanup and groceries
  (job-first calls, Config/Calls).

Tested in Studio as a new player (level 1, 0 stars): ten calls were garden cleanup (Mrs.
Henderson, Mr. Brooks) and groceries from all four grocery customers; nothing else rang. A
delivery finished at 100% paid $45 + $9, 20 XP and +1 ★.

### Group dog walk (2026-12-09)

The owner's dog walking progression, filling the mid-game gap grocery delivery left:

| Level | Dogs | Base pay | Biggest tip (20%) | Total | XP |
|---|---|---|---|---|---|
| 3 | 1 (Dog Walking) | $100 | $20 | $120 | 45 |
| 4 | 2 | $125 | $25 | $150 | 55 |
| 5 | 3 | $150 | $30 | $180 | 65 |
| 6 | 4 | $175 | $35 | $210 | 75 |

- **Job** (Config/Jobs `GroupDogWalk`, `pack`): from level 4. The dog's owner calls (Mr. Alvarez,
  Ms. Rivera, Mrs. Morgan or Mr. Davis); the call card says how many dogs and shows that size's
  pay, XP and time (130, 150 or 190 s). The size is set when the call rings, by the player's level.
- **The pack** (Config/DogWalks `choosePack`): the caller's dog and the nearest other dogs whose
  homes nobody else has reserved. Their homes are held for the player from the ring until the job
  ends (JobService `reserve`, `heldWith`), so nobody else walks those dogs meanwhile. With fewer
  than 2 dogs free, no group walk is offered.
- **Four steps** (Config/DogWalks `groupLegs`): pick up the other dogs (the guide goes to each door,
  nearest first: "Rocco at 12 Oak Ln"); walk a park loop (the dog walk's ParkEast or ParkWest
  route); the two optional extra stops for the 10% and 20% tips; then the route home and each
  dog's own door ("Sunny's home"), the opposite way round, the caller's dog last. Each dog joins the
  pack, on its own leash, at its door, and fades away at its door when it's home. Pay comes at the
  end, as for every job.
- **Several dogs at once** (EquipmentService, DogController): up to four, each in its own place
  behind and beside the walker, each with its own leash to the hand. The character carries
  "Dog"/"DogName"/"DogCoat"/"DogSize"/"DogNature" for the first dog, "Dog2"... for the second and
  so on.
- **Natures** (Config/DogWalks `NATURES`, NPCs `dog.nature`), so a pack doesn't move as one:
  Rocco is **Eager** (out in front, quick little steps, fidgety when stopped), Sunny **Playful**
  (weaves side to side, looks around at everything), Biscuit **Calm** (an older dog: ambles a
  little behind with long slow steps, breathes slowly when stopped), Pepper a **Sniffer** (stops
  now and then to sniff, nose down, then trots to catch up). They differ in pace, stride, weaving,
  idle speed and how much they look about. Every dog stays manageable: a sniffing dog moves on once
  it is 5 studs out of place, and any dog trots back to its place when it falls behind.

Tested in Studio: at level 6 Mr. Davis's call was "Group Dog Walk · 4 dogs", 75 XP, 2 min.
Arriving gave Pepper and Biscuit (the same building), then Rocco at 12 Oak Ln and Sunny at 3 Birch
Ct joined; the park loop and both extra stops; then Sunny, Rocco, Biscuit and Pepper were each
taken home. It paid $175 + $35 (100%) and 75 XP, and the walking pace went back to normal. A level 4
walk took 2 dogs ($125 + $13 at 95%, 55 XP), a level 5 walk 3 ($150 + $15, 65 XP); the one-dog walk
still pays $100. Over 14 s of walking Pepper stopped once to sniff and was never more than 3.7
studs away. After a group walk all four owners could call again. Every other job still rings,
starts and pays. Not tested with two players.

**How the dogs walk (fixed 2026-12-09).** Playtesting showed the dogs looking pushed along,
jittery and shaking rather than walking. Measured in playtests and fixed one cause at a time:

- **Stopping and starting:** each dog stopped dead whenever it reached its place, so at a steady
  walk it braked and surged several times a second (at a pace of 5 its speed swung between 3.4 and
  6.1), and each surge mixed in the standing pose so the legs jittered. Now it keeps the walker's
  own pace plus a little to close any gap, and stops only once the walker has stopped.
- **Sliding paws and stretched legs:** at pace the leg swing was bent 30% past the animation's own,
  which looked rubbery and still let the paws slide. Now the legs keep time with how fast the dog
  really moves (the walk loop carries a dog 3.1 studs a second, measured from its paws), so a paw
  on the ground stays put. The natures' stride differences are small (0.96 and 1.05).
- **Pace:** picked by eye from 2 to 10 with the dogs on screen: 6 studs a second at first, then 8
  once the shaking was fixed (8 looked right with the dogs moving properly). Dog walk times match
  (one dog 115 s; groups 130, 150 and 190 s); pay and XP are unchanged.
- **Jitter:** the dog's place was measured from the last point of the walker's path it remembered,
  not from where the walker was, so it jumped forward 0.4 studs every frame or two. Now it's
  measured from the walker and glides. Turning is capped (no 51-degree swing in one frame) and
  steps up and down curbs are eased.
- **Every dog walked as a plain dog:** the server sent which dog before its name, coat, size and
  nature, and the screen drew it straight away, so in a group no dog had its nature. Now which dog
  goes last, and the screen waits a moment before drawing it.
- **Crowding:** the second dog walked nose to tail behind the first, and with four the weaving
  dogs bumped. Now the pack walks in two lanes 2.3 studs apart: the customer's dog and the third in
  the inner lane, the second and fourth in the outer one a little back, 4.6 studs nose to nose. In
  a group the natures show less (lead, weave) and a Sniffer doesn't stop, so each keeps its lane.
- **Falling back and creeping up:** setting off, the dogs eased up to speed over a quarter second,
  fell a stud behind and crept up again, which looked like rocking. Now they keep pace from the
  first step.
- **Shaking:** walking by keyboard, the walker moves unevenly from frame to frame (about 0.30 studs,
  then 0.05), and the camera follows exactly that. A dog moving evenly slid forward and back
  against them on screen. Now each dog moves exactly as its place moves every frame (within a
  hundredth of a stud, measured when the frame is drawn) and closes any gap at an even pace on top;
  its legs keep time with the walker's steady speed, not the uneven steps.
- **Sniff stop-and-go:** a Sniffer that fell too far behind gave up its sniff for one frame, then
  sniffed again the next, many times a second. Now it gives up that sniff for good.

Measuring tip: read positions after the frame is drawn (PreAnimation), not in RenderStepped; a
script there can run before the dogs move and show a one-frame lag that isn't on screen. Test by
steering with the keyboard: a scripted MoveTo walk hid the uneven steps.

Checked by the user walking 2 and 4 dogs by keyboard (no shaking), and with plain dogs and dogs
with their natures side by side. Every walk size uses the pace and fixes: 1, 2, 3 and 4 dogs each
walked at 6, paid right and put the walking speed back afterwards; the user then chose 8 in a
playtest with 4 dogs.

**Maplewood Apartments split (2026-12-09).** The ground floor is now two studios side by side,
each with its own front door under one wider porch: 1A, the player's, on the left (west) and 2A on
the right, the same furniture mirrored so the doors sit together. Mr. Davis moved down to 2A; his
house cleaning is there now (the kit's Unit2A marks the living area and the dusty desk and
dresser tops). Upstairs the units are 1B (Mrs. Morgan, west, over 1A) and 2B (Miss Reed, east),
and their hall doors open into the rooms instead of into the narrow hall. The player's studio is
half as wide as before (about 27 by 34 studs inside); the sofa and TV slots and the spawn stay in
1A. Tested in a playtest: the player spawns in 1A, and a house cleaning job for Mr. Davis starts
in 2A with trash on the floor. The notes above that put Mr. Davis upstairs predate this.

**Guide dots out of the split studios (2026-12-09).** After the split the job guide showed its
straight gold line instead of the dotted trail, because no walking route left either studio: the
doors sat off the route grid's 4-stud cells, and the door's "walk through" setting was on the door
model, where it's ignored. The doors moved to x -74 and -66 (the porch widened to 16.8 so its
columns clear them, the front windows moved out to 14 and 21 from the middle), and DoorService
now puts the setting inside each part of every door. Routes from 1A to Oak Ln, from 2A out and
from the street into 2A all work; a playtest showed dots from the bed to 1A's door. The plant in
both studios moved to the front corner beside the dresser.

**Dots up the back stairs (2026-12-09).** Jobs at 1B and 2B now get dots too. Three things
blocked the route: the upstairs back door and the 1B/2B doors were 3.6 wide, short of a whole
4-stud route cell (now 4.2, the unit numbers moved out to clear the frames); and the 3.7-wide stair
is narrower than the guide's 4-stud figure, which only squeezed up it on short searches (the guide
now plans for a 3.5-stud figure, AgentRadius 1.75). The route's points also floated about 3 studs
above the stair, so each is now dropped onto the ground or tread under it. A blind meant for the
upstairs windows hung inside the back door (the kit put one in every upstairs opening); doors
now get none. Tested: from the street, Oak Ln, Main Street and 1A to the 1B and 2B living rooms
all find routes, and a playtest of Miss Reed's house cleaning showed dots on the treads.

**1B and 2B furnished (2026-12-09).** Each upstairs apartment now has the rest of a home, all
realistic meshes from Studio's AI generator (Config/Props), mirrored in 2B: a bed with its
headboard against the back wall between the two back windows; a kitchenette along the side wall
between its windows (a French-door fridge, a counter with sink, cooktop, oven and drawers, and two
wall cabinets over it); a round dining table with four chairs in front of the kitchenette; and a
lounge chair with a footrest angled out of the front corner. A one-piece kitchenette came out as a
blank lump, so it's three pieces. The bed was generated 5.5 long and the fridge 4.3 tall; their
prop entries stretch them to 7 and 5.8. None of it is in the living room house cleaning works on,
and routes from the street still reach both living rooms.

**1B and 2B re-laid out from the user's sketch (2026-12-09).** The generated kitchenette was
the wall's color and the layout was wrong. Each unit now has the downstairs kitchenette (the kit
copies 1A's from Workspace.Map; 2B's faces west like 1A's, 1B's is its mirror image) along the
back half of the end wall, sink in the back corner and fridge toward the front. Its counter is
4.2 tall and 14.7 long, so the back window on each end wall is gone (Home.Plan `sidesB` gives
SideWallB its own windows). The round dining table is in front of the kitchenette, the lounge
chair in the middle of the room turned toward the TV, and the bed's headboard against the front
wall under the outer front window. The generated counter, fridge and wall cabinets are out of
Config/Props. The units are still large (about 23 by 34 studs each).

**Upstairs furniture 1.5 times bigger (2026-12-09).** The generated furniture was life-size next
to a player, while the copied kitchenette is built about 1.6 times bigger (a 4.2-stud counter),
so the rooms looked empty. Every upstairs piece is now 1.5 times its generated size (`BIG` in
the kit; the dusty heights scale with it) and the living room is re-placed around it: the TV on
its stand against the wall between the units, the bookshelf beside it, the coffee table, the
sofa facing the TV with the side table and lamp at its front end, the lounge chair at its back
end turned toward the TV (the user asked for it near the couch, facing the TV), and the armchair
by the front window. The cleaning area (LivingArea) reaches 5 studs further, up to the bed, to
make up for the floor the bigger furniture covers. A run of Miss Reed's house cleaning: trash 5,
dusting 39 spots (was about 12 to 17), vacuuming 37.

### Grounds gardening and grounds mowing: the park and the Community Center (2026-12-09)

Mrs. Foster (Maplewood Park) and Mr. Collins (Community Center) never called for garden or lawn
work, because neither place had a site. They now have two jobs of their own, bigger and better
paid than a house's (the user chose new jobs at levels 6 and 7 over house-sized sites):

- **Grounds Gardening** (Config/Jobs `GroundsGardening`): level 6, $175, 75 XP, about 3 minutes
  (60 s minimum). The same four steps as at a house (weeds, leaves, plant, water) on two long
  beds of bare soil: at the park, brick-edged either side of the promenade inside the loop
  (56 flowers); at the Community Center, stone-edged on the front lawn in front of each wing
  (52). A house has 23.
- **Grounds Mowing** (`GroundsMowing`): level 7, $225, 95 XP, about 3.5 minutes (70 s minimum).
  The park's front lawn by the sidewalk and the lawn inside the loop path (661 spots), and the
  Community Center's front lawn and the side lawn past the north wing (745). A house lawn has 304.
- **Full Grounds Gardening** (`CenterGardening`, added 2026-12-10 at the user's request): level 9,
  $400, 160 XP, about 5 minutes (100 s minimum). Mr. Collins only: the Community Center's two
  front beds and a strip of bare soil along the front of each wing's foundation bed, in front of
  its boxwoods (four beds, about twice Grounds Gardening's work). Not in the skill-experience
  backfill: nobody could have done it before the backfill shipped.
- **Customers**: both now call from level 6 (Mr. Collins was 7, Mrs. Foster 9), with new lines
  for the work. Their other jobs keep their own levels.
- **Sites**: built with the places in Studio (`Park.jobSites`, `CommunityCenter.jobSites`, a
  "JobSites" model in each); JobService now looks in Workspace.Park and Workspace.CommunityCenter
  as well as the map. The mowing areas are invisible parts marked `AvoidNoGrass`: no tall grass
  on anything marked NoGrass (beds, walks, the plaza). The park's inner lawn is marked `Oval` and
  keeps inside the loop.

Tested in Studio: both jobs rang from both customers, the spots laid out as above (no tall grass
in beds or on walks), and finishing paid $175 / $225 plus the tip, with the flowers left in the
beds. Not played through by hand, so the times on the call card are estimates from the house
jobs. The equipment in Config/Items (garden gloves, wide-deck mower) names only the house jobs.

### The pressure washer's hose (2026-12-09)

The washer machine and the spray gun are now joined by a hose (it was on the upgrade backlog;
the user picked a sagging hose over a stiff rope). HoseController draws it on every screen as
three curved Beams with a black rubber texture (tools/textures/make-hose.luau, Config/Props
`Images.Hose`): it drops from a low outlet on the machine's side to the ground, lies along the
ground with a gentle bow, and rises beside the player to hang from under the right hand on the
gun's grip. It is redrawn every frame, so it follows the player and the gun's sweep, and it goes
when the machine is taken away. JobService marks the machine with its player (`Owner`).

Tested in Studio at the Community Center: walking 25 studs from the machine, the hose ran from
the machine along the walk to the player's hand, with no stripes and no floating. Finishing the
job took the hose away with the machine. Not tested with two players. Limitations: the hose
lies in a straight bowed line (it doesn't wrap around posts or benches, and can pass under a
bench or through a lamp post), and the length has no limit.
