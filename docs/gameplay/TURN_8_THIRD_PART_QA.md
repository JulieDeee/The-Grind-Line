# QA turn 8, third part: the two mends played again (2026-12-30)

Played in Studio after Gameplay handed the line over. Play only: nothing saved, nothing written in Edit, nothing
published. The test save was a new Studio save (API access off). Everything below comes from probe output
in the running Play.

## Results

| Item | Result |
|---|---|
| 1. 2A's Apartment Cleaning to the end from the floor, usual body and tall body | **PASS** (notes below) |
| 2a. 12 Oak Ln's trail to House Cleaning from both starting points, ending at the door | **PASS** |
| 2b. 18 Oak Ln, 7 Birch Ct, one Willow Crescent house, once each | **PASS** for 7 Birch Ct and 18 Oak Ln; Willow Crescent: no indoor job there in this build, so only the yard job's trail was walked (passes) |
| 3. One House Cleaning dusting step in another house: nothing through a wall or from another floor | **FAIL**: through a wall. Nothing was taken from another floor |
| 4. Edit after Play: the changed sums, QA_/GP_ 0, the simulator on "default" | **PASS** |

The console showed no game script errors during the Play. It showed only the usual Studio lines: data stores
not allowed, a texture pack upload refused, and assets not found.

## 3. The fail: the dust cloth goes through 12 Oak Ln's kitchen wall

The job was Mr. Alvarez's House Cleaning, at the "Dust the furniture" step. The TV stand stands against the
living room side of the kitchen wall:

- TV stand: z 81.5 to 83.5.
- KitchenWall: solid, CanCollide on, not see-through, z 83.5 to 84.0, from the floor (y 2) to y 12.

Standing in the kitchen, on the far side of that wall, the cloth cleared all four of the TV stand's dust spots.
Feet were on the floor (2.00) each time. The test was played twice, with the same result both times:

| Spot taken | Player stood at (x, z) | Feet | Distance across | Ray from waist height to the spot |
|---|---|---|---|---|
| (−129.8, 4.4, 83.0) | (−129.86, 85.16) | 2.00 | 2.15 | hits KitchenWall |
| (−129.8, 4.4, 82.0) | (−129.81, 84.72) | 1.99 | 2.70 | hits KitchenWall |
| (−124.2, 4.4, 83.0) | (−124.55, 85.20) | 2.00 | 2.22 | hits KitchenWall |
| (−124.2, 4.4, 82.0) | (−124.19, 84.70) | 1.99 | 2.68 | hits KitchenWall |

The card went from 0% to 14% while standing in the kitchen.

**Not from the new 5.5 reach.** The TV stand's top is 2.4 over the floor, and the old height band was 4 below and
4 above, so the old band already allowed it. In the code, the only wall check is for litter taken with the long
litter picker (`wallBetween` in `src/client/Controllers/WorkController.luau`, used at the `through` test near
line 2348). The cloth and the other tools reach through anything inside their distance. So this fault is older
than the mend: it shows wherever a dusty top stands against a wall a player can stand behind. I have not
played it in other houses.

**Other floor: passes.** Standing on the upper floor (feet 13.00) straight over the coffee table, the TV stand
and both side tables, 3 s at each, took nothing: 27 of 27 tops still dusty, card 0%. The code agrees: a spot
11 below the feet is outside the band of 4.

**The rest of the dusting step, from the floor:**

- Coffee table: all 15 spots cleared, from the south side and the north side.
  - 14 were taken with feet between 1.98 and 2.31. The 2.31 readings are the living room rug.
  - One, (−125.1, 3.5, 79.2), cleared while my walker had ridden up onto the sofa beside the table (feet 2.91,
    both feet touching Sofa). That one is my walker's fault, not the game's.
  - In the first try, before I stopped the walker climbing, three spots cleared with feet at 3.53, on the table.
    That try's results don't count.
- Side table by the sofa: all 4 cleared from the floor (feet 1.98 to 2.00). One was taken at 2.64, by the sofa.
- Side table by the stairs: 2 of 4 cleared from the room side of the stair rail (feet 2.00). The ray hits only
  the side table itself. The other 2, at x −147.6, are about 3.4 away and out of reach from where a player can
  stand. Not a block: the step reached 92%.
- "Next step" showed and moved the job on to "Step 3 of 3 · Vacuum the floor". I cancelled the job there
  (Dev Cancel, no penalty).

## 1. 2A's Apartment Cleaning, from the floor (Mr. Davis)

**Usual body (hip 2.01): PASS, finished.**

- Litter: 16 s.
- Dresser: all 27 cleared, standing at x −46.48 facing the dresser.
  - Feet were 2.54 to 2.79 there. That is the body resting on the dresser's kick plate (its body and kick start
    at y 2.90). It is not standing on a top.
  - Pressing into the drawers at about z −36.3 lifted the feet to 2.95 to 3.5 for moments. The last dresser spot
    cleared at 2.79.
- Desk: 24 dusty.
  - From x −59.95 and the west end (x −61.08), feet 2.40: down to 6 left.
  - From x −55 and x −54.1, feet 2.40: down to 5 left.
  - Left behind the chair: (−57.4, −60.1), (−56.6, −60.1), (−55.7, −60.1), (−57.4, −59.1), (−56.6, −59.1),
    (−57.4, −58.1). This agrees with Gameplay's "3 or 4 behind the chair", give or take.
  - One desk spot may have cleared while the feet rode the chair's spokes for a moment (3.3 to 3.6 logged
    at (−54.9, −55.2) while walking out).
- Step 2 ended at 92% (Next step). The vacuum ended at 86% (Finish job).
- Cash went 0 → 175 and XP 0 → 75; no tip under 95%.

**Tall body (height 1.05, body type 1, proportion 1, hip 2.78): PASS, finished.**

- Litter: 14 s.
- Dresser: all 27 cleared.
  - 6 cleared at feet 3.05, on the kick plate at x −46.48.
  - 21 cleared with the feet on the floor exactly (2.40), from x −46.9 and x −46.75. The highest feet reading
    there was 2.40.
- Desk: 7 cleared at feet 3.06 to 3.13 (lifted at the west end and at x −59.95), and 9 at 2.40. 7 were left.
  Step 2 ended at 86%.
- The vacuum ended at 87% (Finish job). Cash went 175 → 350 and XP 75 → 150.

The dresser's top can be done from the floor by both bodies. The kick plate lifts a body standing tight against
it by up to 0.65. That is a step, not a climb.

## 2. Trails

**12 Oak Ln, Mr. Alvarez's House Cleaning: PASS.**

- **From (−138, 48), the street to the west.** The trail goes up the steps, along the porch, and to the door at
  (−135.1, 71.8), then inside.
  - The walker stopped at the closed door, at (−134.83, 69.05), feet 2.12, 1.15 from the door. The card said
    "📍 2 m".
  - E opened it. Walking in to (−134.89, 75.17) started the job ("Step 1 of 3 · Pick up the trash").
- **From (−112, 48), the street to the east, played twice.** The trail runs along the walk, round to the porch
  steps at (−134.0, 60.0), up them, along the porch, and to the door at (−135.6, 71.7), then inside.
  - Both runs stopped at the closed door: at (−135.01, 69.10), 1.00 from the door, and at (−135.70, 69.10),
    0.91 from the door. Feet were 2.12 to 2.13 and the card said "📍 2 m".
  - First run: E opened the door, and following the dots inside started the job.
  - Second run: no climbs logged, highest feet 2.49.
  - The first run's highest-feet figure read 5.40, and I can't place it: no climb was logged on the trail.
    The repeat run from the same start was clean.

**7 Birch Ct, Grant's House Cleaning, from (39.2, 172) on the street: PASS.**

- The trail goes up the steps to (38.8, 186.6), along the porch, and to the door at (45.2, 193.2), then
  inside.
- The walker stopped at the closed door, at (45.05, 191.11), 1.03 from the door. The card said
  "📍 2 m · 7 Birch Ct · house cleaning".
- Feet rose to 2.91 to 3.18 for moments going up the steps, at (39.2, 183.8) to (40.4, 186.1). The porch floor
  is 2.1. I did not check what the feet touched there.
- E opened the door. Following the dots inside started the job ("Step 1 of 3 · Pick up the trash").

**18 Oak Ln, Brooks's Grocery Delivery, from (111.2, 48): PASS.** Brooks has no indoor job (Brooks's jobs
are Gardening, Fence Painting, Grocery Delivery, Lawn Mowing and Pressure Washing), so I played the delivery,
whose second leg ends at his door.

- The first leg went to Maple Market and stopped at its closed door ("📍 3 m"). E opened it, and the pickup
  turned the card to "Deliver to 18 Oak Ln".
- The second leg ended at "Finishing up…" with the player on the porch at (118.22, 68.67), feet 2.01. That is
  2.16 from the door at (116.5, 69.98). Cash went 350 → 395.

**Willow Crescent: walked, but not the job the brief asked for.**

- No Willow Crescent job goes indoors or ends at a door in this build:
  - Chen (1 Willow Crescent) and Vasquez (2) have only yard, driveway and fence jobs there.
  - The porch window job is Level 15's, which is switched off.
  - The Level 17 cake can go to the Willow front doors, but it chooses its drop by chance. Two rings gave the
    bandstand and Town Hall.
- So I walked Vasquez's "Yard, Driveway and Fence" trail, starting on 1 Willow Crescent's porch
  (−531.5, −1094, feet 2.00).
  - The trail leaves by the steps, not through the railing: (−530.1, 2.1, −1092.4), then (−527.6, 1.1), then
    (−525.0, 0.3).
  - It goes down the walk and across to 2 Willow Crescent's yard. The job started there at (−508.5, −1118.0):
    "Step 1 of 7 · Mow the front lawn".
  - Feet stayed between 0.17 and 0.85 off the porch.

## 4. Edit after Play: PASS

- 31 of 31 sums match, with the two changed ones:
  - Porches 9706/2082927501
  - WorkController 84191/2039537736
- 535 scripts in the services; 536 in the whole place (Workspace's water ripples script, as always).
- QA_/GP_ 0. 72,557 parts. LEVEL_15 false. No Play running.
- The simulator: `SetDeviceAsync("default")` was called and returned with no error. The Play viewport was the
  desktop's 1411×701 throughout.
- The same check before Play matched too: 31 of 31, 535 scripts, 72,557 parts, QA_/GP_ 0.

## How it was played (what to know when reading the numbers)

- Starts were reached by moving the character straight there (PivotTo). That includes into 2A past its door,
  and inside 12 Oak Ln for the last dusting run. The upper-floor check also used PivotTo: my walker did not
  find a way up the stairs, and I did not check the stairs themselves.
- Calls were rung with the Dev panel's ring command and answered on the phone. Ordinary calls were switched off
  for the Play. The level was set to 14 with the Dev panel.
- 2A, usual body: I quit two attempts when my walker climbed furniture ("Abandon Job", −1 star each, test save
  only).
- Every later job was ended with the Dev panel's Cancel (no penalty).
- During the usual body's vacuuming in 2A, I briefly renamed some of the client's own floor-dust parts to
  "QA_skip" and named them back. Those are client visuals only, and the QA_ count after Play is 0.
- The Level 10 "Maplewood Professional" card came up from the level change and stayed over the job card until
  its Continue was pressed.
- Probes were in the running Play only: two server scripts and two BindableFunctions with the QA_ prefix. All
  went with Play.

# Replay after the cloth-and-walls mend (WorkController 85052 / 559777650, main 7f920a52)

Gameplay handed the line back for a dusting-only replay. Play only: nothing saved, nothing written in Edit. The
test save was a new Studio save. Only client helpers were used (no server probes this time); a server line set
the tall body.

| Item | Result |
|---|---|
| 12 Oak Ln: TV stand from the kitchen (nothing should come clean), then from the living room (all 4 should) | **PASS** |
| 2A from the floor to the end, usual body | **PASS**, finished |
| 2A from the floor to the end, tall body | **PASS**, finished, but only when the body is kept just off the desk (see below) |
| Edit after Play | **PASS**: 31 of 31 sums with WorkController 85052 / 559777650, 535 scripts, 72,557 parts, QA_/GP_ 0, LEVEL_15 false, `SetDeviceAsync("default")` returned with no error, viewport 1411×701 |

No game script errors in the console.

## 12 Oak Ln, Alvarez's House Cleaning (usual body)

- A logger watched all 27 dusty tops from the start of the job, before the litter was picked up. Nothing
  cleared during the litter.
- **Kitchen, six places, 2 s at each, feet 2.00:** (−129.77, 84.72), (−126.99, 84.71), (−124.19, 84.67),
  (−126.92, 85.28), (−130.39, 85.15) and (−124.70, 85.21). That covers the four places of the fail.
  - Nothing came clean, and the card stayed at 0%.
- **Living room, facing the TV stand from z 80.5, feet 2.00:** all 4 TV stand spots came clean, 1.52 to 2.94
  away. Three coffee-table spots went with them. The card went 0% → 25%.
- I cancelled the job there (Dev Cancel, no penalty).

## 2A, Davis's Apartment Cleaning

**Usual body (hip 2.01): PASS, finished.**

- Litter: about 35 s. Two pieces at x −64.8 were outside my first search area, so the time includes going
  back for them.
- Dresser: all 27 came clean. 24 were taken with feet 2.37 to 2.79 (the floor, and the kick plate).
  - Three were taken with feet 3.26 to 3.27: my walker slid along the drawers at (−47.03, −38.64) and the body
    wedged on the drawer edge. It was touching nothing under the feet.
  - Walked in straight from the west instead, the rest came clean at 2.34 to 2.79.
- Desk: 17 came clean, all with feet 2.39 to 2.40. 7 stayed dusty: the back row x −58.3 to −54.8 at
  z −60.1, (−57.4, −59.1) and (−57.4, −58.1). That makes 44 of 51 at 86%, and "Next step" showed.
- Vacuum 88%, Finish job. Cash went 0 → 175.

**Tall body (height 1.05, body type 1, proportion 1, hip 2.78): PASS, finished; read the notes.**

- First job, finished, 44 of 51, vacuum 88%, cash 175 → 350.
  - 8 of its desk spots were taken while the body was lifted 0.5 to 0.7 off the floor (feet 2.90 to 3.13).
  - Each lift came from walking up close to the desk, with no jump: at its front (−59.82, −56.73) the lower
    leg was against `Unit2A.Furniture.Desk.Leg`; at its west end (−61.65, −59.09); and at (−54.93, −56.59).
  - Only 36 of that job's 44 were taken with the feet on the floor.
- **Second job, finished, every spot taken with the feet on the floor.**
  - The walker stopped the moment the feet rose past 2.6. The highest feet reading was 2.69, a stop, and the
    highest at a clean was 2.58.
  - Dresser: all 27, from x −46.85 and x −46.75, walked in straight from the west, feet 2.38 to 2.41.
  - Desk: 18, standing at z −56.2 to −56.45 (just off its front), at x −60.0, −59.6, −55.4, −55.6, −54.6, −54.0
    and −53.6, and at its west end (x −62.3).
  - That makes 45 of 51 at 88%, "Next step", vacuum 87%, Finish job. Cash went 350 → 525.
- **So:** the tall body can finish the job on foot. A tall player who walks right up against the desk is lifted
  onto its legs or edge for a moment, without jumping. The cloth takes spots during that lift too. The
  standing-off places above are enough without it.
- The same tall body walking across the floor also rode the bed's edge once at (−52.34, −52.99), feet 2.60.
  During the vacuum the feet once read 4.53, which I did not place.

## How it was played

- Starts were reached by moving the character straight there: inside 12 Oak Ln, and inside 2A. The level was
  set to 14 and calls switched off with the Dev panel.
- Every job ended with Finish job or the Dev panel's Cancel. Nothing was quit, so no star penalties.
