# Walking the three new places: QA's checklist (2026-12-28)

This is for QA's walk through each place right after World builds it. The order is Willow Crescent Park, then
Maple Market Westbridge, then Bridge Square. The plans are World's, in `tools/westbridge-build/*Plan.luau` and
[OUTDOOR_SPACES_AND_CORNER_SHOP.md](../world/OUTDOOR_SPACES_AND_CORNER_SHOP.md).

The walk is done in Plays only, with no save. The player is moved by walking only, using physics, never by
being placed. Each result is "passed", "failed (what was seen)" or "not checked".

## Every place
- **Both phones, sideways.** iPhone 17 Pro (taps +62, +20) and iPhone 7 (no offset). Upright on both for the
  shop's inside.
- **Bodies.** The usual test body, then the tallest and the widest (as in the condo check).
- **Ways in.** Walk each way in from the sidewalk, and each way out.
  - Nothing to jump: no step or lip that stops a walk.
  - No invisible wall.
  - A tapped jump works everywhere.
- **Getting stuck.** Walk into every corner and gap that's narrower than about 4 studs: between a bench and a
  lamp, a bin and a wall, a planter and a tree grate, and the edges of beds and the playground. Each time, the
  player can walk straight back out.
- **The camera.** It should never be stuck inside a wall, tree or roof, and nothing should cover the player for
  more than a moment.
  - In the shop: the camera at the back wall, behind the counter, and in the corners by the shelves.
  - Pictures of the worst spot.
- **Frame rate.**
  - Three fixed cameras per place, the same each time: the way in, the middle, and a wide view from the
    sidewalk.
  - In the same Play, one reference spot elsewhere (Maplewood Park's fountain), so readings compare even with
    Studio in the background.
  - Shadows left as they are; quality never set by script.
- **The console.** Any new lines while walking each place.

## Willow Crescent Park
- **The ways in.** The south gate (Market Street, the sign's piers), the loop, and the four walks in.
- **The three crossings over the crescent.**
  - Each kerb ramp, at both sidewalks.
  - Each crossing clear of the homes' drives and kerb cuts (home 5's and 6's included).
  - The homes' front walks and drives still meet the sidewalk without a step.
- **The dog run.** Through the double gate and back out. The bag dispenser, bin and lamp pad by the gate don't
  narrow it.
- **The playground and benches.**
  - Onto the playground's rubber and off it, over the low edge.
  - Every bench pad reached from its walk.
  - Picnic tables under the east maples.
- **Beds and trees.**
  - The two beds by the south walk and the north round bed can be reached from the walk.
  - No tree trunk in a walk.
- **The homes' and jobs' ways round the park are still clear:**
  - from each crescent home's door to the sidewalk and round to Market Street, on foot and on a bike;
  - a dog walk's way home through the crossings (Gameplay, 2026-12-27);
  - each job guide's path through or round the park (its arrow and pathfinding, not a straight line), and a
    delivery's way to the shop.

## Maple Market Westbridge
- **The ways in.** The double glass door from the porch, both ways. The side door on its Market Street side.
  The side yard, which is a dead end 10 wide: no player trapped at its cedar screen or the bin screen.
- **Inside.**
  - Every aisle, with the widest body.
  - The front end of the moved fixture, where no body should wedge against the front wall (Interior Design's
    fix).
  - The produce stands.
- **Behind the counter, the first Maple Market's lesson (Julie stuck, 2026-12-27).** If a job uses this shop's
  nine box places:
  - the way round the counter;
  - standing on each place's stand spot;
  - the guide's arrow leading there;
  - a box appearing.
  Otherwise this is only "can a player get behind the counter, and back out".
- **Outside.** Home 9's lot line and windows untouched, and the shop's lawn meeting home 9's lawn.
- **Its name.** It is never taken for the first Maple Market. The first shop's orders, routes and directions
  still go to the first shop. One ordinary grocery delivery is enough to show this.

## Bridge Square
- **The openings and bollards.**
  - Walk through the bollard gaps at both openings: the mid-block crossing's landing, and the four bollards
    between the boulevard planters.
  - A bike: say whether it passes.
  - A car from the garage must not pass.
- **The three crossings and the corner pieces.** Each kerb ramp. The junction's four corner pieces level with
  the sidewalks they join.
- **The fountain.** Round its clear ring of 6. The benches north and south of it, outside the ring.
- **The sitting area.** Between Table1-8's chairs and Bench1-4. The planters reached from two sides. Tree grates
  flush, so no trip or stop.
- **The open event space.** Level, free of tables and planters, and the townspeople's paths not through it (if
  townspeople walk there yet).
- **The edges.** The pavers meeting the sidewalks' backs with no lip and no strip of grass.

## Also at the next Studio turn: the lost Answer taps (Gameplay, 2026-12-28)
Cause not found yet: Gameplay's guess is that the button is moving under the tap.
- **Ringing.** Ring calls with DevAction RingJob on both phones, on foot (the phone) and in a vehicle (the
  driving strip).
- **What a client hook records:**
  - when CallView or the strip became visible (os.clock);
  - when the tap arrived (InputBegan);
  - whether the screen is still up 0.3 s and 1 s after the tap;
  - the call's status at those moments.
- **Seconds from the screen appearing to the tap,** to a tenth.
- **Where each tap falls in the movement:**
  - Answer wiggles for the first 0.5 s of every 1.2 s;
  - the phone shakes for the first 0.35 s of every 2 s (on vibrate, 0.6 s of every 1.4 s);
  - the strip doesn't shake.
- **Taps in each part:** a few taps when it's still (about 2.7 s in), wiggling only (about 2.5 s) and shaking
  only (about 2.1 s). The tool's own delay makes the exact moment vary, so the hook's times say which part each
  tap really fell in.
- **What decides it:** if only taps on a moving button are lost, Gameplay holds it still. If the screen closed
  at a lost tap, the server dropped it; if the screen rang on, the tap never reached the button.

## After each place
- The Play is stopped, and the simulator is back on "default" sideways.
- No QA_ or GP_ objects are left.
- Edit is unchanged.
- The results go to `docs/gameplay`, and a message goes to Executive Development and World (Gameplay and T&L
  for their parts).
