# The T&L Academy's rooms: the classroom downstairs, the break room upstairs (proposed)

**Status, 2026-12-30:** drawn on paper, waiting for Julie. Nothing in the map has changed.
Julie's words and what they confirm: [APPROVALS_2026-12-30.md](APPROVALS_2026-12-30.md), item 5.
Plan, today and proposed: [48-academy-open-rooms.svg](westbridge/48-academy-open-rooms.svg).

The plan, the pictures and every measurement come from the builder itself
([Academy.luau](../../tools/westbridge-build/Academy.luau), run outside Studio by
[academy-rooms.luau](../../tools/westbridge-plan/academy-rooms.luau)). The generated props (chairs, tables, plants)
are stand-ins at their measured sizes. How the floor reads in the game's own light is checked in Studio.

## What Julie decides

1. **The 20 loose briefing chairs.** Everything else from all three rooms keeps a place.
   - **A, recommended:** all 20 come out. The middle of the classroom is open, 22 by 20. For a briefing the 18 learners
     turn their desk chairs round to the screens.
   - **B:** 8 stay, in two rows of four facing the screens; 12 come out. About 6 clear round each row.
2. **The floor, both rooms:** oak planks (recommended: warm, and grey dust shows on it) or grey vinyl.

## What changes

| | Today | Proposed |
|---|---|---|
| Downstairs | briefing room, hallway, break room | one classroom, also the briefing room |
| Upstairs | driving classroom, hallway, forklift classroom | one break room |
| Narrowest way in to the rooms | 2.2 | 6.9 downstairs, 7.1 upstairs (B: 5.9 downstairs) |
| Opening from the lobby | 2.5 | 8 wide, 9 high |
| Across the west windows | 3 screens and 4 wall ends | nothing |
| Floor | carpet (74, 84, 94), reads almost black | oak (176, 142, 102) or vinyl (152, 159, 163) |
| Lights in the rooms | 12 | 15, none with shadows (16 with the entrance canopy's) |
| Parts in the rooms | 795 | 555 (B: 651) |

- **Downstairs:** the five class desks stand along the walls, four seats at each driving desk and three at each forklift
  desk. The simulator stands in the north-east corner. "Today's briefing" and "Class A" hang side by side on the
  lobby's wall, a little smaller than today, with the lectern between them. "Forklift safety" hangs over the forklift end.
- **Upstairs:** the two tables stand by the north windows; the kitchenette, fridge and vending machine are in one line
  on the west wall.
- **Holding the floor and the roof up, to the eye:** two steel beams under each ceiling, from wall to wall. No columns.
- **The front counter** with its sign and logo moves 2.1 north, so the way past it is 8 wide. Its ServicePoint stays.
- **Two small repairs** in the same section: the west wall's lining stands 0.1 into the room as on the other walls (the
  dark panels behind it showed round the windows), and the counter's low end no longer sticks up through its top.

**Not touched:** the shell, the stair, the lift, the restrooms, the offices, the lounge, the warehouse, the yard, the forklift
course. The stair's foot is 3.2 wide, as today. The lobby's wall still meets the third north window on both floors, as
today; that's the shell's.

## What it touches

- **The map:** only `Workspace.Westbridge.CommercePark.TransportAcademy.Academy`, rebuilt by `AC.academy()`. No other section.
- **Service points and stations:** 12 before and 12 after. DrivingClass, ForkliftClass and Classroom 2 and 3 and the
  simulator come down; BreakRoom goes up. Enrollment and the rest stay where they are. No script or test reads the ones that move.
- **Scripts:** only Config/Floors (Gameplay's). Config/Windows' AcademyWindows and the counter's points in Training,
  Deliveries and Messages aren't affected.

## For Gameplay: Config/Floors

```lua
AcademyInside = {
	y = 0.8,
	areas = {
		{ x0 = -666.4, x1 = -648.6, z0 = -865.6, z1 = -833.2 }, -- the lobby
		{ x0 = -689.3, x1 = -668.8, z0 = -870.3, z1 = -850.6 }, -- the classroom, inside its desks' chairs
		{ x0 = -689.3, x1 = -683, z0 = -850.6, z1 = -837.3 }, -- its forklift end
	},
	keepOut = {
		{ x0 = -666.75, x1 = -660.8, z0 = -867.8, z1 = -857.4 }, -- behind the enrollment counter
		{ x0 = -660.8, x1 = -656, z0 = -864.5, z1 = -856 }, -- its ServicePoint
		-- only with B, the two rows of briefing chairs:
		-- { x0 = -675.8, x1 = -673.4, z0 = -864.7, z1 = -856.3 },
		-- { x0 = -683.8, x1 = -681.4, z0 = -864.7, z1 = -856.3 },
	},
},
AcademyUpstairs = {
	y = 15.8,
	areas = {
		{ x0 = -665.4, x1 = -648.6, z0 = -864.6, z1 = -833.8 }, -- the hall and the lounge
		{ x0 = -693.6, x1 = -667.6, z0 = -868.8, z1 = -850.6 }, -- the break room, south of its tables
		{ x0 = -691, x1 = -678.6, z0 = -850.6, z1 = -832.9 }, -- its south end
	},
	keepOut = {},
},
```

| Dust laid (40 in 100 of the spots) | Today | A | B |
|---|---|---|---|
| AcademyInside | 76 | 60 | 57 |
| AcademyUpstairs | 58 | 81 | 81 |

Both jobs (AcademyInside, AcademyCare) are timed again once the rooms are in Studio. A pay change goes to Julie first.
The floor areas and the map must go in together: with only one of them, dust lies under desks or in the old walls.

## After Julie's yes

Set `AC.CHAIRS` (0 or 8) and `AC.ROOM_FLOOR` ("wood" or "vinyl"), rebuild the one section in a Studio turn, look at the floor
with dust and the gold trail on it in daylight and at night, walk both floors with the broom, then Gameplay times the jobs.
The builder stays on the branch `transport/academy-rooms` until then, so main's builder keeps matching the map.

The pictures are in Executive Development's notes folder, `academy-rooms-2026-12-30`. The dust in them is drawn from the
sweeping job's own colour, size and share of the floor; how strong it looks in the game is checked in Studio.
