# The T&L Academy's rooms: the classroom downstairs, the break room upstairs (proposed)

**Status, 2026-12-31:** approved by Julie ("approve the new academy layout"), with the oak floor:
[APPROVALS_2026-12-31.md](APPROVALS_2026-12-31.md), item 2. Waiting for its Studio turn.
What Julie asked for first: [APPROVALS_2026-12-30.md](APPROVALS_2026-12-30.md), item 5.
Plan, today and proposed, with every piece marked: [48-academy-open-rooms.svg](westbridge/48-academy-open-rooms.svg).

The plan, the pictures and every measurement come from the builder itself
([Academy.luau](../../tools/westbridge-build/Academy.luau), run outside Studio by
[academy-rooms.luau](../../tools/westbridge-plan/academy-rooms.luau)). The generated props (chairs, tables, plants, the
brewer, the vending machine) are stand-ins at their listed sizes. How the floor and the props look in the game's own light
is checked in Studio.

## What Julie decides

1. **The layout, and what comes out with it** (nothing comes out before her yes):
   - 22 of the 38 chairs: the 20 briefing chairs and 2 from upstairs;
   - one driving desk and 8 of the 12 classroom computers;
   - the red vending machine and the old kitchenette counter, each replaced by a better one upstairs.
2. **The floor, both rooms:** oak planks (recommended: warm, and the dust and the gold marks both show) or grey vinyl.

## Downstairs: the classroom, also the briefing room

- Two rows of four, at the forklift class's two desks, face one screen on the lobby's wall, the lectern beside it. It
  works for a driving class, a forklift class and a briefing. About 6 clear on every side of both rows.
- The south end is for driving practice: four computers under the west window, and the simulator in the corner under the
  city route's screen. It fits, so it comes down.
- "Forklift safety" hangs on the restrooms' west wall between its two posters; the three driving posters are by the way in.
- Why only two rows: a row with its chairs is 4.2 deep. A third would leave aisles of about 3.4.

## Upstairs: the staff break room

- **Kitchen wall:** a counter with a sink, a coffee brewer, the microwave, the fridge under it, cabinets above and tiles
  between (the Office Park's design), and the library's vending machine.
- **Seats:** the two tables by the west windows; a counter with four chairs at the north windows (one of the driving
  desks); a sofa and two armchairs round a low table on a rug in the window corner. Seats for about 16, with 6 to 14 clear between.
- Two plants and a staff notice board.
- **The lounge stays where it is.** The 8-wide way in already joins it to the break room. Taking out more of that wall
  would leave nothing under the roof, and the offices' doors open off the same hall.

## Both floors

| | Today | Proposed |
|---|---|---|
| Opening from the lobby | 2.5 | 8 wide, 9 high, with the room's name over it |
| Narrowest way to any part of the rooms | 2.2 | 5.9 downstairs, 6.4 upstairs |
| Across the west windows | 3 screens and 4 wall ends | nothing |
| Floor | carpet (74, 84, 94), reads almost black | oak (176, 142, 102) or vinyl (152, 159, 163) |
| Lights in the rooms | 12 | 15, none with shadows (16 with the entrance canopy's) |
| Parts in the rooms | 795 | 592 |

- **Holding the floor and the roof up, to the eye:** two steel beams under each ceiling, from wall to wall. No columns.
- **The front counter** with its sign and logo moves 2.1 north, so the way past it is 8 wide. Its ServicePoint stays.
- **Two small repairs.** The counter's low end no longer sticks up through its top. And the west wall's lining stands 0.1
  into the room as on the other walls (the dark panels behind it showed round the windows). The lining is in the
  building's `Shell` section, not in the rooms' (corrected 2026-12-31): its west pieces are moved 0.1 east where they stand.
- **Not touched:** the rest of the shell, the stair, the lift, the restrooms, the offices, the lounge, the warehouse, the yard, the
  forklift course. The stair's foot is 3.2 wide, as today. The lobby's wall still meets the third north window on both
  floors, as today; that's the shell's.

## What it touches

- **The map:** `Workspace.Westbridge.CommercePark.TransportAcademy.Academy`, rebuilt by `AC.academy()`, and the west pieces
  of `TransportAcademy.Shell.Lining`, moved 0.1 east.
- **Service points and stations:** 12 before and 12 after. Downstairs now: Briefing (the classroom's north half),
  ForkliftClass (its south half), DrivingClass (the driving practice end), Classroom 1 to 3 and the simulator. Upstairs:
  BreakRoom. Enrollment, the restrooms' and the offices' stay. No script or test reads the ones that move.
- **Words:** the forklift course, its messages and the jobs were read for anything that sends a player to an upstairs
  classroom: there is nothing, so no line changes. "Sweep the ground floor" and "Sweep upstairs" stay true.
- **Scripts:** only Config/Floors (Gameplay's), its two areas and the comments that name the old rooms.

## For Gameplay: Config/Floors

```lua
AcademyInside = {
	y = 0.8,
	areas = {
		{ x0 = -666.4, x1 = -648.6, z0 = -865.6, z1 = -833.2 }, -- the lobby
		{ x0 = -693.6, x1 = -667.6, z0 = -874.6, z1 = -850.6 }, -- the classroom
		{ x0 = -689.3, x1 = -678.6, z0 = -850.6, z1 = -836.8 }, -- its driving practice end
	},
	keepOut = {
		{ x0 = -666.75, x1 = -660.8, z0 = -867.8, z1 = -857.4 }, -- behind the enrollment counter
		{ x0 = -660.8, x1 = -656, z0 = -864.5, z1 = -856 }, -- its ServicePoint
		{ x0 = -677.9, x1 = -675.8, z0 = -868.9, z1 = -856.5 }, -- the front row's chairs
		{ x0 = -687.95, x1 = -685.9, z0 = -868.9, z1 = -856.5 }, -- the back row's
	},
},
AcademyUpstairs = {
	y = 15.8,
	areas = {
		{ x0 = -665.4, x1 = -648.6, z0 = -864.6, z1 = -833.8 }, -- the hall and the lounge
		{ x0 = -693.6, x1 = -667.6, z0 = -870.3, z1 = -850.6 }, -- the break room, south of the window counter
		{ x0 = -693.6, x1 = -678.6, z0 = -850.6, z1 = -835.6 }, -- its kitchen end
	},
	keepOut = {
		{ x0 = -674.5, x1 = -667.4, z0 = -872.2, z1 = -860.6 }, -- the rug, the armchairs and a plant
		{ x0 = -693.9, x1 = -688.5, z0 = -857.6, z1 = -852.2 }, -- a table with its chairs
		{ x0 = -693.9, x1 = -688.5, z0 = -846.3, z1 = -840.9 }, -- the other
	},
},
```

| Dust laid (40 in 100 of the spots) | Today | Proposed |
|---|---|---|
| AcademyInside | 76 | 66 |
| AcademyUpstairs | 58 | 72 |

Both jobs (AcademyInside, AcademyCare) are timed again once the rooms are in Studio. A pay change goes to Julie first.
The floor areas and the map must go in together: with only one of them, dust lies under desks or in the old walls.

## After Julie's yes

Set `AC.ROOM_FLOOR` ("wood" or "vinyl"), rebuild the one section in a Studio turn, look at the floor with dust and the gold
trail on it in daylight and at night, check how the library's brewer, faucet and vending machine stand, walk both floors
with the broom, then Gameplay times the jobs. The builder stays on the branch `transport/academy-rooms` until then, so
main's builder keeps matching the map.

The pictures are in Executive Development's notes folder, `academy-rooms-2026-12-30-FINAL`. The dust in them is drawn from the
sweeping job's own colour, size and share of the floor; how strong it looks in the game is checked in Studio.
