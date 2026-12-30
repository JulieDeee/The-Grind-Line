# House jobs plan: every house gets the yard jobs, and House Cleaning in two big homes

Status: **built** (2026-12-11): both parts.

All eight houses already have a homeowner, and every house already had a lawn, two flower beds, a
driveway and front walk, and a doorstep. So part 1 only gives the homeowners more jobs; part 2
furnished the living room in two of the houses.

## Part 1: every house mows, gardens, orders groceries and washes the driveway (built)

| Job | Added for | Now |
|---|---|---|
| Lawn Mowing | Priya Shah, Mrs. Henderson, Mr. Brooks, Ms. Rivera, Ms. Kim | all 8 houses |
| Garden Cleanup | Mr. Alvarez, Priya Shah, Mr. Nguyen, Ms. Kim | all 8 houses |
| Grocery Delivery | Mr. Alvarez, Priya Shah, Mr. Nguyen, Mrs. Grant | all 8 houses |
| Pressure Washing (driveway and front walk) | Mr. Alvarez, Mrs. Henderson, Mr. Brooks, Ms. Rivera, Mrs. Grant | all 8 houses |

- Each customer offers the new jobs from the level and stars they already need (Mrs. Henderson's
  mowing from level 2 with 0 stars, Mrs. Grant's driveway from level 8 with 2 stars). Grocery
  Delivery is a starter job, so every house orders from level 1.
- Each has its own line, in the customer's voice ("My knee won't let me push the mower this week,
  and the grass is getting long.").
- No pay, XP or rules changed. Pressure Washing stays at level 8.
- Customer–job pairings: 71 → 89. Level 1 gains 4 grocery customers, so about 28 new players can
  work at once (was 24).
- **Renamed:** the apartment job is now **Apartment Cleaning** (same job, id `HouseCleaning`, so
  saved progress keeps it). "House Cleaning" is kept for part 2.
  - (QA, 2026-12-29) In 2A, Mr. Davis's, it couldn't be finished from the floor: the dresser's top is 4.6 up and the cloth stopped at 4. It
    reaches 5.5 on furniture now. Played twice on foot: 48 and 47 of the 51 spots, of the 44 it needs. The three or four left are behind the
    desk's chair. The test player took 35 and 38 s of the 60; pay and XP stay.
  - (QA, 2026-12-30) The dust cloth went through walls, since the start: the living room's TV stand from the kitchen at 12 Oak Ln and 7 Birch
    Ct, side tables from the lawn outside, and 1B's and 2B's TV stands from the flat next door. It needs a clear way now; the furniture in
    the room doesn't count as in the way (WorkController, `shutOff`). Measured on all 16 dusty pieces on the map: every spot that could be
    reached still can be, from its own room. Played: 2A finished from the floor, with no hop or climbing, 49 of 51 spots, $175 and 75 XP;
    the tall body reaches 47 from the floor; 26 of 27 in both living rooms; nothing from the kitchen or from outside.
- Checked in a Studio playtest: all 8 houses offer all four jobs; the five new driveways each get
  about 114 grime patches over the driveway and front walk.

## Part 2: House Cleaning in two big homes (built)

- **Where:** 7 Birch Ct (Mrs. Grant) and 12 Oak Ln (Mr. Alvarez), the two largest Colonials.
- **Level 9.** Proposed pay $300 and 120 XP, about 90 seconds (between Pressure Washing, $250 at
  level 8, and Full Grounds Gardening, $400 at level 9). A new job, **House Cleaning**, with the
  same three steps as Apartment Cleaning: pick up the trash, dust the furniture, vacuum the floor.
- **What needed building:** inside, the houses had only a kitchen and stairs (seen through the
  windows), with an empty living room. Each needed a furnished living room and the work area.
- Approved 2026-12-11 as proposed.

**Built 2026-12-11.** What it ended up as:

- **The job:** House Cleaning (id `HomeCleaning`), level 9, $300 and 120 XP, Cleaning skill, about
  90 seconds with a 45 s minimum. Mrs. Grant and Mr. Alvarez call about it.
- **The living rooms** (src/kit/Colonial.luau `furnish`, kept by a neighborhood rebuild): the
  apartment furniture at 1.3 times its generated size. The TV on its stand against the kitchen
  wall, a coffee table, the sofa with its back to the front windows and a side table at its end,
  the bookshelf between the side windows, and a lounge chair with a side table in the front corner
  by the stair. The door's swing and the way from the door to the kitchen stay clear.
- **The door:** the houses' front doors already opened with a prompt (DoorService), like the
  apartment doors, so nothing changed there.
- **The mess:** about 7 pieces of trash, 4 dusty tabletops (the TV stand, the coffee table and the
  two side tables) and the floor dust.
- **Tools:** the Standard and Pro Vacuum work for it too.
- **Checked in play:** both houses, start to finish; each paid $360 at 100% ($300 and the tip).
  Apartment Cleaning is still offered as before.
