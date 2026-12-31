# QA turn 8, second part: the check of turn 7's second half (2026-12-29 to 2026-12-30)

QA (department 09), on Executive Development's brief, after Gameplay handed over the Studio line. Play only:
nothing saved, nothing written in Edit (the simulator device was switched in Edit for the phone view and put
back). Every figure below comes from probe output in the running Play; anything without output says
"not checked". Probes (QA_C9, QA_C9b–d, QA_Spots, QA_Reward, client test helpers) lived in the Play only and
went with it.

Test shortcuts, said plainly: travel between districts and streets was done by moving the player
(PivotTo), because travel wasn't under test. Walking was done by MoveTo or the keyboard, never carried, except
where a walk was set down at its start point (bay 3's walks, as Gameplay's own walk script does).

## Summary

| Item | Result |
|---|---|
| Edit before Play: 535 scripts, 31 sums, QA_/GP_ 0, 72,557 parts, LEVEL_15 false | **PASS** |
| 1. Unit 2A's front door: the Open prompt for a player walking up | **PASS** |
| 1. Apartment Cleaning in 2A from the floor (usual and tall body) | **FAIL**: the dresser can't be dusted from the floor |
| 1. Apartment Cleaning in 2B | **PASS**, finished |
| 2. The sums | **PASS** (31 of 31, before and after Play) |
| 2. Willow Crescent's 54 railings | **Present and solid, but not Box**: see below |
| 2. Porch steps and front doors free at 1 and 2 Willow Crescent | **PASS** |
| 2. WillowYardFenceOne and WillowYardFenceTwo | **PASS**, both finished |
| 2. The porch trail (Gameplay's request): Willow Crescent, Oak Lane, 7 Birch Ct | Willow **PASS**, 18 Oak Ln **PASS**, 7 Birch Ct **PASS**, **12 Oak Ln FAIL** |
| 3. Mr. Langford's office with Level 15 off | **PASS** |
| 3. The row boats only through the testers' panel | **PASS** (by the code and the map) |
| 3. The job card with both numbers | **PASS** |
| 3. Lakeside's new fence and path | **PASS** |
| 3. Bay 3's pickup | **PASS with the known pinch** (same spot Gameplay found) |
| 4. The phone view, upright and sideways: one call and the job card | **PASS** |
| 5. Edit after Play: the same sums, QA_/GP_ 0, the simulator on "default" | **PASS** |
| Console | No game script errors |

## Edit before Play

535 scripts in the services (plus Workspace's one water ripple script, which was always there: 536 counted
across the whole place). All 31 listed sums matched: turn 7's table with the second half's six (Porches
9305/356000549, GuideRoute 15592/356012618, NavigationController 27412/614774500, Beds 13448/2065830005,
Grounds 19177/2129354471, Jobs 189302/1767158283), plus Levels and PhoneController. QA_/GP_ 0, 72,557 parts,
LEVEL_15 false.

## 1. Apartment Cleaning

### The front door: PASS

The Open prompt shows to a player who walks up, provided the door is on screen. On the first walk-up with the
camera behind the player facing the door it showed ("Open / Door") and E opened it, from outside and from
inside. With the camera facing away, the prompt's spot was off screen and no prompt showed: that is what
happened in turn 8's first part, where the test camera, not the game, looked away. The building's back door
and 2B's door opened the same way.

### Unit 2A (Mr. Davis): FAIL from the floor

The call read "Apartment Cleaning · STANDARD · $175 · 75 XP · 60 s". Litter (10 spots) was done in 17 s.
Step 2, "Dust the furniture", has 51 spots: 27 on the dresser top and 24 on the desk top.

- **The dresser: none of its 27 spots can be cleared from the floor.** Its spots sit at Y 7.0; the floor is at
  about 2.4. A spot can be cleaned when it is no more than 4 studs above the feet (WorkController's default
  `above`), and 7.0 minus the feet is 4.5 to 4.6.
  - Usual body (feet 2.4–2.5): standing beside the dresser's ends, with the work point 0.39–0.54 from the
    far row, nothing cleared.
  - Tall body (height scale 1.05; feet 2.53–2.54, so 4.46 above): at three places along the dresser's front,
    the work point 1.25–1.30 from the far row, all 27 stayed, near row included.
  - Spots cleared only while the walker stood on the dresser (feet 7.0).
- **The desk:** the back row is reachable from the floor where the chair isn't in front (x −55.7 cleared).
  Behind the chair (x −56.6, −57.4, −58.3) the floor can't reach; those cleared only from the desk or the
  chair.
- With the climbing included, step 2 reached 90%, vacuuming went through and the job finished:
  $3,000 → $3,175, XP 15,625 → 15,700 ($175, 75 XP). The tall body's run was quit (Abandon Job, −1 star,
  test save only).
- **So a player on the floor can't reach 85% in 2A:** the dresser alone is 27 of 51 spots (53%). It isn't new:
  the height limit is from Day 9 (7cffc4f3), the dresser top's marks are from 2026-12-09
  (`src/kit/Apartment.luau:490-491`, `mark("DresserTop", …, 4.6)`), and `Grid.feetY` gives an ordinary body
  the same feet before and after fc2d9545. Of the map's 16 dusty tops, only this one is 3.8 or higher.
- Not changed here: Gameplay's src is theirs. The fix is theirs to choose (the dresser's marks lower or
  nearer, or the Wipe step's `above` for Furniture).

### Unit 2B (Ms. Reed): PASS, finished

The call read "Apartment Cleaning · $175 · 75 XP". The way there: out of 2A's front door, round to the back
stairs, the back door, then 2B's door, all opened with E. Litter 100%. Dusting 100%: the side table's 9 and the
TV stand from the floor; the coffee table partly with the walker stepping onto its 1.74-high top. Vacuuming
91%, then Finish: $3,175 → $3,368 (+$193 = $175 + an $18 tip), XP +75.

Walker note (not a game fault): the gap between the sofa's south end and the lounge chair turned 45° doesn't
pass a body; the way between the room's halves is the south passage at z −49.8.

## 2. Gameplay's last runs

### The sums: PASS

As above, and again after Play.

### Willow Crescent's 54 railings: solid, but not Box

All 54 are `UnionOperation` with **PreciseConvexDecomposition** and CanCollide true, in Edit and in Play
(e.g. `Westbridge.Residential.SmallHomes.WillowCrescent1.Porch.Railing`); 168 other railing parts are Parts.
The brief says Box. Gameplay's note says they stayed as built, so this may be the intended state: Executive
Development to confirm which was meant. Nothing looked different (no change to look at), and bodies don't
pass between the bars.

### Porch steps and front doors free: PASS at both houses

Walking straight up along z −1092.4 (house 1) and −1150.4 (house 2): feet 0.2 → 1.22–1.27 (steps) → 2.00
(the porch deck), ending 1.6 from the door trim. Porch 1's railings sit at the front edge on both sides; the
5.2-wide steps are in the middle and clear.

### The two live yard jobs: PASS

- **WillowYardFenceOne (Mrs. Chen, 1 Willow Crescent):** the call read "Yard, Driveway and Fence:
  1 Willow Crescent", $315, 225 XP, 2 min. Mow 96%, weeds 100%, leaves 91%, plant 100%, water 100%, wash 90%,
  fence 100%. Finished: $3,368 → $3,715 (+$347 = $315 + a $32 tip), XP 15,775 → 16,000.
- **WillowYardFenceTwo (Ms. Vasquez, 2 Willow Crescent):** $315, 225 XP, 2 min. Mow 93%, weeds 100%,
  leaves 83% then 100% on a second pass, plant 100%, water 100%, wash 91%, fence 100%. Finished:
  $3,715 → $4,062 (+$347), XP +225.

Walker note: in the fenced back yards the path finder routes through the corner by the side-fence post
(x −560.7), where a body jams; backing off frees it. A player steering by hand goes round it.

### The gold trail at porches with railings (Gameplay: "one window at Willow Crescent and one on Oak Lane")

- **Willow Crescent: PASS.** From house 1's porch to house 2: down the steps, along the front bed's edging,
  to the sidewalk, no stuck points.
- **18 Oak Ln: PASS.** A Grocery Delivery for Mr. Brooks ($45, 20 XP, 60 s): the trail to Maple Market's
  counter (the store's front door opened with E), then "Deliver to 18 Oak Ln": the trail ran up the walk
  to the porch (y 2.1 from z 62.8) to its end at z 72.5; the body followed it onto the porch (feet 2.06) and
  the delivery completed there ("Finishing up…", then +$45 and +20 XP).
- **7 Birch Ct: PASS.** Mrs. Grant's House Cleaning: the trail ran up the porch (y 2.1 from z 186.6) to the
  door; E opened it and the job began ("Step 1 of 3 · Pick up the trash"). Quit at once (test save only).
- **12 Oak Ln: FAIL.** Mr. Alvarez's House Cleaning ($300, 120 XP, 90 s), the trail rung twice from two
  starting points. The trail leaves the walk at (−136.3, 56.1), goes east to x −131.8, then north **outside
  the porch's east railing** (x −132.5) over the lawn and the bed edging, to (−131.8, 2.1, 70.8): inside the
  front wall, 3.7 east of the door (door slab at x −135.5, z 70). Walking it, the body stopped against
  `OakLn12.House.FrontWall.Siding` at (−131.27, 68.90), feet 0.91, with the card still at "📍 2 m". The
  steps (x −132.9…−137.5, z 61–62) aren't on it. Rung again from (−112, 48), the trail's dots 21–25 do go up
  the steps (x −134 to −136.2, y 0.5 → 2.1) and along the deck to (−136.2, 68.8) but then turn east to
  (−133.8, 70.4) and (−132.9, 71.0), again into the wall east of the door. Both routes end in the wall, not
  at the door: Gameplay to look at 12 Oak Ln's porch in Config/Porches (OakLn12 = bay(−140.75, 69.5)). The
  first job was quit there.

## 3. With Level 15 off

- **Mr. Langford's office: PASS.** Within 25 studs of his office's point (521.35, 13.2, −819; the desk is
  `Westbridge.Business.OfficePark.FurnitureB.Upper.Office2.DeskComputer`): no ProximityPrompt, no
  ClickDetector, no Humanoid. Nothing to press, nobody standing in the office.
- **The row boats: PASS.** No boat model in the Workspace. `BoatService.begin` has no caller in the place;
  `BoatService.test` is called only by DriveTestService, behind its testers' check (`isTester`). The two
  remotes (BoatUpdate, BoatAction) exist; BoatAction only takes "Stop" from a player already rowing. Not
  played from the panel this turn: not checked in Play.
- **The job card with both numbers: PASS.** Mrs. Grant's Window Cleaning ($125, 55 XP, 100 s). Before the
  button the card counts windows ("Step 1 of 2 · Wash the windows · 0 of 10 windows", later "1 of 10").
  Once "Finish job" showed: "Step 2 of 2 · Squeegee them dry · 88%" (85% seen first) and on the line below
  "9 of 10 windows clean · 100% earns a bigger tip". Finished: $4,107 → $4,257 (+$150 = $125 + a $25 tip),
  XP +55.
- **Lakeside's fence and path: PASS.** The fence is there (`Site/TentYard`: 5 FencePanel, 20 FencePost) with
  the YardPath. Gameplay's seven walks (the path to the yard door and back, along the wall, along the fence,
  in by the gate to the canvas, between the pallets and the canvas, and out): 7 of 7 through, 1–6 s each.
- **Bay 3's pickup: PASS, with the known pinch.** The pickup's centre z −679.545, facing +z (0.8 from the
  partition in front, as turn 5b set it). Gameplay's eight walks, set down at their start points, two rounds
  each:
  - Tall body (height 1.05): 2 of 16 stuck, both "out between the cart and the pickup".
  - Height 1.0: 4 of 16 stuck, "out between the cart and the pickup" and "in round the cart's bay 2 side".
  - Every stop is at the same place, (240.4, −690.6), between the pier's brick and the pickup's bed, at its
    tail. "Out hugging the cart", "out hugging the pickup" and both ways on the pickup's other side pass every
    time, so there is always a way out. Gameplay counted 2 of 32 and 1 of 24 there; these walks are the same
    legs repeated, so the same two legs fail each round.
  - Bay 3 wasn't walked on Level 14's job this turn; an AutoServiceCare was not checked.

## 4. The phone view (Studio's device simulator, iPhone 17 Pro: not a real phone)

- **Sideways, a call: PASS.** "INCOMING CALL · Mrs. Grant · 📍 7 Birch Ct · Maplewood · Window Cleaning ·
  STANDARD · $125 · ⚡ 55 XP ⏱ 100 s 🧤 No gear · Decline · Answer"; Answer by tap took the job.
- **Sideways, the job card: PASS.** The slim bar shows "Squeegee them dry · 88% · Finish job" (the windows
  aren't on the bar: by design in 7f39e503, "the slim bar has room for the percentage only; a tap opens the
  card"). A tap on the bar opened the whole card with both lines: "Step 2 of 2 · Squeegee them dry · 88%"
  and "9 of 10 windows clean · 100% earns a bigger tip", Finish job and Quit. The bar's own Finish job, by
  tap, paid $125 (no tip at 88%) and 55 XP; the level-up card came, Continue by tap.
- **Upright, a call: PASS.** With the phone open and turned upright (viewport 400×777): Mrs. Grant's House
  Cleaning call ($300, 120 XP, 90 s) with her whole greeting, Decline and Answer.
- **Upright, the job card:** with the phone upright the phone fills the screen, so the HUD card is under it;
  the Grind Line app's "Current job" showed "Window Cleaning · $125 · Mrs. Grant is expecting you at
  7 Birch Ct." Small note: that line said "is expecting you" while the job was already at step 2 at her
  house. Department 12 to say whether it should change.

## 5. Edit after Play: PASS

535 scripts (plus Workspace's ripple script), 31 of 31 sums the same, QA_/GP_ 0, 72,557 parts, LEVEL_15
false. The simulator: orientation LandscapeRight, scaling ScaleToPhysicalSize, then `SetDeviceAsync("default")`.
Nothing saved.

## Console

No game script errors. What it showed: the Studio API messages (no API access), texture pack upload refusals,
missing asset hashes, an asset type mismatch for rbxassetid 203785492, and "Several joints in the player move a
part named 'Head'" (after the tall body's scales were set by script). The only errors were from QA's own probe
commands (AssistantCommand), not the game.

## Kept notes (need nothing now)

- Junction's cargo bikes stand in front of the east windows (all 14 were finished in turn 8's first part).
- Lakeside's truck: the spots beside it (the job still reached 85%).

## For the departments

- **Gameplay:** 2A's dresser (27 of 51 spots out of reach from the floor; old). 12 Oak Ln's trail ends in the
  front wall east of the door, from both starting points. The railings are PreciseConvexDecomposition, not
  Box (if Box was meant).
- **Department 12:** the upright Grind Line app's "is expecting you" line during a job at the house.
