# Forklift driving: the plan (Transportation & Logistics, 2026-12-25, updated 2026-12-26)

**Status: approved by Julie on 2026-12-26 (section 7 has the words). Built, and tried in Studio on 2026-12-27: the
Academy's three stages and the three jobs all finish, by keyboard, and the phone's buttons work in the simulator. Goes live with
the next version (Julie, 2026-12-27: "can you make it live so i can do it on my phone?"); whether it feels right is still Julie's to say after driving it. Its look is chosen: the yellow one (Julie, 2026-12-27:
"yellow"), `GrindLineAssets.WorkingForklift`; the white one stays as `WorkingForkliftCandidateB`, unused.** Not tried yet: a real phone's two thumbs, two
players at once, and driving outdoors (section 9). This covers how the forklift drives and lifts, and where. Gameplay writes the course, the credential, the jobs
and the saving in docs/gameplay/LEVEL_14_PLAN.md.

**Already approved:** training at Level 14, and the first real jobs at Level 14 too, "right away", for players who
pass; the course at the Academy (controls, then pallets, then
loading a trailer at the dock), free and repeatable; the Certified Forklift Operator credential, and only
its holders drive a forklift; no penalty for failing; tight steering, a slow precise mode, forgiving
pallet alignment, phone-friendly lift controls and clear markers.

## In short

- **The Academy's warehouse is ready.** No wall, rack or aisle has to move. The whole course fits on the
  dock floor.
- **Every player gets their own forklift and pallets,** so nobody waits for or blocks anyone else.
- **It can't tip over or hurt anyone, and a load can't fall off.** The skill is in lining up and
  placing neatly.
- **Three small jobs open with it at Level 14:** two at Westbridge Produce and one at Junction Freight & Parcel. They
  move pallets between the marked floor places and the racks. Loading trucks waits for Level 15.
- **The forklift should look better up close** than the one parked in the warehouses. Pictures first.
- **Outdoors comes with Level 15,** first in Sawyer Lumber's yard, which was laid out for a forklift (section 9).

**Written, 2026-12-26 (branch `transport/forklift`, off; nothing tried in Studio yet):** the driving and lifting rules
(`Util/ForkliftDrive`, `Util/ForkliftWork`), the three buildings' places (`Config/Forklifts`), the server's side
(`ForkliftService`) and the driver's (`ForkliftController`, `ForkliftLoads`). Reset goes to the last spot with room all round;
pressed again there, it goes to the bay. `lune run tools/westbridge-plan/forklift-check` drives all the work on the plans.

## 1. How it drives and lifts

**On a phone:**

| Control | What it does |
|---|---|
| Steering slider, left thumb | The same slider as the pickup's |
| **Forward** and **Back**, right thumb | Hold to go, let go to stop. No gears to change |
| **Up** and **Down** | One tap moves the forks to the next stop: floor, carrying height, each shelf |
| **Slow** | The precise mode, on or off. It also comes on by itself near a pallet, a rack or a trailer |
| Horn, Reset, Get out | As in the pickup |

- **Keyboard and controller** get the same controls: W, S, A and D to drive, E and Q for up and down,
  Shift for slow; on a controller the triggers drive and the bumpers lift.
- **Speed:** about 8 studs a second, which is the 5 mph on the Academy's sign and half a player's walking
  speed. Slow mode is about 3, and so is any driving with the forks raised above carrying height. These
  are starting figures, to be set on Julie's phone.
- **Steering:** the back wheels steer, so it turns almost on the spot. The turn is held to an easy pace, or
  it would spin too fast to control.
- **Camera:** behind and higher than the pickup's, looking down over the mast. It stays put when backing
  up, moves in to show the fork tips near a pallet, and rises with the forks. Racks in the way fade.

**Picking up a pallet:**
1. A marker shows on the pallet to collect. It turns green once the forks are lined up: within half a stud
   to either side, and roughly straight.
2. Drive in slowly. The game takes out the last bit of error, so nobody has to be exact.
3. Tap Up. The pallet is on the forks.

**Setting one down:** an outline shows the place, on the floor, a shelf or the trailer. It turns green when
the pallet is over it. Tap Down, and the pallet settles in square. In a wrong spot, Down does nothing
and a short line says why.

| Our driving system already has | New for the forklift |
|---|---|
| Getting in and out safely; keyboard, controller and phone controls; the steering slider; Reset | Steering from the back wheels, the limit on turning speed, Forward and Back buttons |
| Moving smoothly on the player's own device, with the server checking it | The server checking each pickup and set-down |
| A camera that keeps clear of walls | The higher camera, and racks that fade |
| Slowing for someone in front | Moving forks and mast, carried pallets, the markers and guides |
| Approved on Julie's phone, in the pickup | A phone test of its own |

The pickup and the bikes don't change.

## 2. Two players, and people on foot

- **Who gets the forklift:** each player gets their own when they start the course or a job, and it goes
  when they finish. Nobody owns, buys or fuels one. I'd start with four at once in a building and test
  that number. A fifth player is told they're all out.
- **Two forklifts together:** they pass through each other, and each player has their own pallets. So
  nobody can block an aisle or take someone's load.
- **Someone standing in the way:** the forklift slows and stops for them, as the pickup does. After about
  three seconds it can carry on, passing through them, so nobody can hold up a player for fun.
- **Someone under the forks:** the forks wait, then carry on the same way. Nobody is hurt or pushed.
- **Getting out with the forks up:** the forks come down by themselves. A carried pallet goes back to
  where it was picked up. Getting back in carries on from there.
- **Leaving the game or walking off:** the forklift and its pallets are cleared away. Nobody else is affected.
- **Where it can go:** only the job's or the course's marked work area. In the course and Level 14's three jobs that's
  the warehouse floor: it stops at the ramp, at the doors and at the dock edge, so it can't fall off the dock. Outdoor
  jobs have a marked area of their own (section 9).

## 3. Tipping, stuck and dropped loads

Nothing here costs money, and none of it fails a job.

| What | What happens |
|---|---|
| **Tipping** | It can't. It's kept upright, and slows by itself with the forks up |
| **A dropped load** | It can't fall off. If a load is knocked against a rack, the forklift just stops |
| **A pallet in a bad spot** | **Put it back** returns it to where it started |
| **Stuck** | **Reset** puts the forklift back on its last clear spot, with its load |
| **Lost connection** | The forklift is cleared away. The course starts again at the stage they were in; a job ends like any other that's left |

## 4. The Academy's training warehouse

Worked out today from the building's own plans, with the forklift at its real size (3.9 wide, 10.85 long with
its forks). "Room" is the clear space all round it. To be checked by real driving when it's built.

| Where | Result |
|---|---|
| Its parking bay to the rack aisle, and back | Fits: 0.50 and 0.75 of room |
| The rack aisle (15.5 wide), turning in to the shelves with a load | Fits: 0.50 or more at 18 of the 24 places (three of the four spots along each rack, on every shelf) |
| The 6 places at the north end | Too tight (0.30, with backing and filling). Left for show |
| The cross aisle, turning right round with a load | Fits: 1.5 |
| Dock 2, with a pallet already waiting there | Fits: 0.75 |
| Inside the trailer | Fits: 0.50 (measured 2026-12-17) |
| **The coned practice lane** in the van bay | **Not suitable.** It can't turn round there without crossing the green walkway |
| The ramp down to that lane | People walk on it too, with 0.2 a side to spare. Not used |

**So the first stage, the controls, moves from the coned lane to the dock floor,** with cones only the learner
sees. The coned lane stays as it is, for pallet jack training later. This also settles two old questions
without building anything: the six tight rack places and the shared ramp stay as they are.

**What does change there** (T&L's work, about half a dozen props):
1. The forklift shown working in the aisle blocks it. It moves out of the aisle, or goes.
2. The two pallets waiting at dock 2, and a few on the lower shelves, are swapped for ones that can be
   picked up. They look the same.
3. The trailer at dock 2 gets open rear doors and a proper inside. Today its doors are shut and its box
   has no inside surface.
4. The steel plate at dock 2 tilts up to the trailer's floor, 0.7 higher.

**The forklift itself:** today's is 60 plain blocks. That isn't a speed problem, but it was made to be seen parked,
and in the course it fills the screen for minutes. I'd make a **better-looking working one the same size** with
Studio's realistic generator, in three moving pieces (body, mast, forks), battery powered to match the
Academy's charger. Julie sees pictures before anything is used. The parked ones stay until she says otherwise.

## 5. The first jobs, at Level 14

**Two warehouses are ready first: Westbridge Produce, then Junction Freight & Parcel.** Both have wide aisles, marked
places and room to turn. Neither needs building work.

| Job | What the forklift does | Pallets |
|---|---|---|
| **Westbridge Produce: put the delivery away** | From the marked places at docks 1 and 2 to empty places in the racks: two on the floor level, two on the first shelf | 4 |
| **Westbridge Produce: bring out the orders** | From the racks to the marked places at docks 2 and 3 | 4 |
| **Junction: receive and send out** | The pallet waiting in Receiving goes up into the racks. Two come down, one to each outbound lane | 3 |

- **Everything in them is taught in the course's second stage:** pick up, carry, set down on the floor and on the first shelf.
- **Time:** I'd expect about 2 to 4 minutes each. That's an estimate until they're driven. Gameplay sets the times, pay,
  names and customers.
- **No trucks.** The dock doors stay as they are, and these three jobs stay indoors.

**The routes, checked today on the plans, carrying a load:**

| Where | Result |
|---|---|
| Produce, docks 1 and 2 to the racks | Fits: 0.50, with one bit of backing up |
| Produce, the racks to dock 3's two places | Fits: 1.0 |
| **Produce, dock 4** | **Doesn't fit.** The sorting line is right behind it. Not used |
| Junction, its bay to the dock aisle | Fits: 0.75 |
| Junction, Receiving to all eight places on a level | Fits: 0.30, with one bit of backing up. The tightest of the three jobs, so it should come after a Produce job |
| Junction, the racks to both outbound lanes | Fits: 0.50 and 0.75 |

**What each warehouse needs (T&L's work):**
- **Produce:** the four waiting pallets become working ones, and a few rack places are kept free. Its parked forklift
  stands 0.1 into the lanes at docks 2 and 3, so it's set aside on the screen of whoever is working there: it's the one
  they're driving. In the orders job, dock 2's two waiting pallets are set aside the same way.
- **Junction:** the same for the pallet in Receiving, the parked forklift and a few rack places.
- **The forklift, markers and controls** are the Academy's, with nothing new to learn or build.

**The other warehouses:**

| Warehouse | Ready for forklift work? |
|---|---|
| Harvest Foods, main racks | From Level 15. 12.9 aisles, 0.44 of room: for players who have had practice |
| Brightwater Linen | From Level 15. The same as Harvest Foods |
| Lakeside Event Rentals | Later. A 12.9 aisle, but its shelves hold odd-shaped event gear, not pallets |
| Sawyer Lumber, inside | Later. 9 of 12 places work, and its turns cross a walkway. Its yard comes first (section 9) |
| Harvest Foods' cold store | No. The aisles are too narrow: a pallet jack job |
| Star Laundry | No. It has no racks, and its docks are for the pallet jack |

## 6. What Level 14 needs, and what waits

**Level 14, the smallest version:**
1. One working forklift, for phones, keyboard and controller.
2. The three-stage course on the Academy's dock floor, using the floor and the first shelf. It ends with two
   pallets loaded into the trailer. The aim is 3 to 5 minutes, to be timed.
3. The three small jobs above.

**Order:** the driving at the Academy, passed on Julie's phone; then the course; then Produce's two jobs; then Junction's.
If anything has to wait, Junction's job is the one to leave out: it's a second building to set up.

**Level 15 and later:**
- **Outdoors:** Sawyer Lumber's yard first (section 9).
- **Bigger jobs:** loading and unloading trucks at the real warehouses (their trailers need the same doors and insides
  as the Academy's), the top shelf, and more pallets a job.
- **More places:** Harvest Foods and Brightwater, then the inside of Sawyer Lumber.
- **The pallet jack,** with the cold store, Star Laundry and box trucks.

## 7. Julie's answers (2026-12-26)

Her words, by the numbers on Executive Development's list: "8. you have to be certified to drive it. it can be outdoors
too. no tipping 9. yes they can 10. yes please 11. it can but you can also say something like next forklift class in 7 min
and ask if they want a reminder. and only do on the 15 mark or something like that. unless you think anytime isok". The
three jobs were her number 7: "this works".

| Asked | Decided |
|---|---|
| 1. Build the forklift this way? | **Yes.** Only certified operators drive it, and learners during the course. It never tips. **It can be outdoors too** (section 9) |
| 2. Make a better-looking one? | **Yes.** Julie sees pictures before it's used |
| 3. Move and swap the props? | **Yes:** the Academy's forklift moves, dock 2's trailer gets opening doors and an inside, and working pallets match today's |
| 4. The forklift course open all hour? | **Yes, any time.** Julie left it to Executive Development. The class reminder is an idea for the truck courses later, not approved |
| 5. The three small jobs? | **Yes,** these three |

## 8. Who does what (agreed with Gameplay, 2026-12-25)

| | |
|---|---|
| **T&L** | The forklift, its driving and lifting, camera and controls, the markers, the server checks, clearing up; the working props at the Academy, Produce and Junction; where pallets may be picked up and set down (a list per building) |
| **Gameplay** | The course's three stages and what passes each; the credential and saving it; who may start; the jobs, pay, XP and time; what happens to a course or job when someone leaves |
| **Department 12** | The credential in Skills, and calls while driving a forklift |

**Where the two meet:**
- **Before a job's call rings, and at the course's counter,** Gameplay asks whether a forklift is free in that
  building. Once a job is accepted or the course starts, that forklift is held for the player until it ends.
  T&L also lets go of it by itself if the player leaves the game.
- **Names of pallets and places are plain** ("Dock 1 north") and never change once in use: the jobs and the course refer
  to them. The list is made when it's built.
- **Gameplay asks for the forklift,** naming the pallets and their places. T&L gives it only on Gameplay's say-so.
  Gameplay checks the credential, or that the course is under way.
- **T&L tells Gameplay,** from the server and never the player's device: got in the first time (this starts the job's
  clock, not the walk in); picked up and set down, with which pallet and which place, by the names in T&L's list; a
  pallet gone back to its start; bumped something; got out. How neatly a pallet sits and any bumps count only toward the
  rating and the tip, never toward failing.
- **Gameplay decides when it's finished** and ends it. T&L clears it all away.

**Who may work at once:** the two Produce forklift jobs, yes, for different players. A forklift job and a sweep of the same
floor, no, at Produce or Junction. Junction's job is offered after a player has finished one at Produce.

**Leaving halfway:** the forklift and pallets go. The course starts again at the stage they were in, since each passed
stage is saved. A job ends like any other that's left. Getting out for a moment ends nothing.

- **One note to correct, by Gameplay when the credential is built:** PHONE_LEVEL_11_30_DATA.md, D3, says a credential never
  unlocks driving. That was written for trucks. Julie's approved rule stands: only holders drive a forklift.

**How the room was worked out:** `tools/westbridge-plan/forklift-routes.luau` (the Academy),
`forklift-routes-produce.luau`, `forklift-routes-junction.luau` and `forklift-routes-outdoors.luau` (section 9) drive the forklift's outline through the builders' coordinates, trying set amounts
of room, so the real room is at least the figure given. It's a flat plan: heights and ramps aren't in it. Dated
figures were measured in Studio (WAREHOUSE_STANDARD.md, WAREHOUSE_CORRECTIONS.md).

## 9. Driving outdoors (added 2026-12-26)

**Julie:** "it can be outdoors too". Outdoors here means the warehouses' own yards, never the public streets. That's
Executive Development's reading, still to be confirmed with her.

**In short:** Sawyer Lumber's yard is the place, and it needs no building work. Its first outdoor jobs come at Level 15, with
truck loading.

### Which yards suit it

| Yard | Suits a forklift? |
|---|---|
| **Sawyer Lumber's timber yard** | **Yes, the first one.** It has a marked forklift lane, pallets of pavers and bricks in the open, loading bays, and a door into the warehouse level with the lane. All flat paving |
| Harvest Foods, outside the fleet door | Later. A 12-wide door, a gentle ramp (1 in 10) and 1.0 of room to turn round. For loading vans and flat trucks at ground level |
| Westbridge Produce, outside the van door | Later. The same as Harvest Foods |
| Brightwater Linen and Star Laundry, the lane between them | No. The ramps at both doors are too steep (1 in 4), and vans use the lane |
| Lakeside Event Rentals, the tent yard | No. It's a lawn, behind an 8-wide door and a steep ramp (1 in 5) |
| Junction, the truck court and courier lane | No. Trucks and couriers need them, and no door there suits a forklift |
| The Academy's yard | No. It's for the truck courses. The forklift course stays on the dock floor |

**Sawyer's yard, checked on the plans:**

| Where | Result |
|---|---|
| The forklift lane by itself (6 wide) | **Too narrow to turn in to a pallet.** It needs the vehicle lane beside it too, so the whole lane closes during a job |
| Pavers, three of the four stacks in each row | Fits: 0.30, loaded, out to the loading bays or back in |
| Bricks and blocks, the two middle stacks of the front row | Fits: 0.15. They stand only 0.3 apart, so a job clears the stacks beside them first |
| The other stacks | Too tight. Left for show |
| Through the yard door with a pallet (9 wide, 12.6 high) | Fits: 1.0 |
| Setting a pallet on a customer's trailer | Fits: 0.5 (measured in Studio, 2026-12-16) |

The yard's parked forklift can't get out of its bay without its back end touching the fence line. The working one starts in the
lane instead, and the parked one stays for show.

### Ramps and dock edges

- **Truck wells are out of bounds.** The dock doors open onto a drop of 3.8, so a forklift never goes out through one. It gets
  outside only through a door at ground level.
- **Sawyer's work area is nowhere near a drop.** It ends before the exit gantry, and its south edge is 10 from the truck well.
- **On a ramp** the forklift goes to slow by itself and can't slide. It doesn't pick up or set down there. Sawyer's
  only ramp is just inside the yard door (0.6 up over 4).

### People, bikes and cars

- **Bikes and cars stay out.** While a job runs, the lane is closed the way a wash closes a dock apron today: cones, tape, yellow
  dots and a sign, at both ends. A bike or car stops there, and one already inside may leave.
- **People may walk through.** The forklift slows and stops for them, exactly as indoors (section 2). Nobody is hurt or pushed.
- **Two forklift players** each have their own forklift and pallets, as indoors.
- **Other jobs on that ground wait:** the two cleanups that use the lane or the yard, and any later delivery that needs the lane.
- **What closes:** only Sawyer's own lane. No street, sidewalk, car park or shop entrance.

### At the edge

- **The forklift stops at the marked edge,** gently, like the bikes do at a closed area. A short line says "This is as far as the
  forklift goes." Nothing is lost and nothing fails.
- **It never reaches a street,** even with its forks: all of it stays inside, not only its wheels.
- **Reset** puts it back on its last clear spot, as indoors.
- **Getting out and walking off** works as in section 2.

### What belongs to which level

| | |
|---|---|
| **Level 14** | The forklift is built so that a work area can be indoors or outdoors. I test it once in Sawyer's yard. **Players don't drive outside yet:** the three jobs and the course are all indoors |
| **Level 15** | Closing Sawyer's lane, and the first outdoor jobs there. Two that suit it: put a delivery of pavers and bricks away, and load a customer's trailer |
| **Level 15, truck loading** | Loading trucks at the docks, which is done from inside through the dock doors (section 6) |
| **Later** | Harvest Foods' and Produce's ground-level doors; long bundles of timber, which need their own way of being carried |

**To check when it's built:** driving it in Studio, since these are flat plans; the yard after dark, where the lights are under the
shed; and the closed lane with two players.
