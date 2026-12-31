# Rowing: what the server does, and what each screen gets

*(Gameplay Development, 2026-12-28. The plan Julie approved is [ROWING_PLAN.md](ROWING_PLAN.md). **Switched off.** The four courses were timed
in Studio on 2026-12-29. This part has been in Studio and on main since 2026-12-30, played there with rowing on for that Play (both switches true in Edit until the Play had started, then put back): section "Played in
Studio".)*

**The switch:** rowing opens for players when `Boats.OPEN` and `Levels.LEVEL_15` are both on (`Rowing.open()`). Until then there's no button,
nothing in the phone, the medals or the messages, and no save is read or changed. The testers' panel can row before that; those rows give
nothing and aren't counted.

## Who does what

| | |
|---|---|
| `BoatService` (Transportation & Logistics) | the boats, the four courses, every buoy in its order, the speed check, "Stop rowing", back on the deck |
| `RowingService` (Gameplay) | the Row button, who may row, whose turn each course is, which boat, waiting calls, the reward |
| `Util/RowingRules` | the rules for the save: turns, the hour's two rewards, points |
| `Config/Rowing` | the numbers |
| `RowingController` | the button's words on each player's screen, nothing else |

**The join:** `BoatService.begin(player, "Lake" or "Club", course)`, its `Finished` and `Out` events, and `finish(player)`. `RowingService` only
answers for a row it began itself.

## The button

At the deck's far end (World's `RowPoint`), reach 8. It has the game's own look, and needs no phone page.

| When | It says |
|---|---|
| under Level 15 | "Opens at Level 15" |
| ready | "Row", with "Next: Buoy Weave" over it |
| the hour's two rewards are used | "Row", with "Buoy Weave · Fitness reward again at 5:00 PM" |
| pressed on a job | "Finish your job first, then row" |
| pressed in a run | "Finish your run first, then row" |
| pressed on a course, or in a vehicle | "Finish what you're doing first, then row" |
| pressed with every boat out | "Every boat is out. Try again in a minute" |

A property's next stop that hasn't begun isn't a job yet: it waits on the phone, as it does for a run. A call ringing when they press is turned
down at no cost.

## The rules, as built

- **The courses take turns** on the player's own list. The turn passes when the boat sets off, so nobody is held to a course they
  couldn't finish.
- **The two rewarded rows** are counted by the clock hour, as the runs are: the reward is back at the next full hour. The hour a row is
  *finished* in is the one that counts.
- **Every finished row** gives 10 points, counts for the medals, and is saved in one go with its reward.
- **The club boat** comes with the 11th row.
- **At 200 points** the finish says that Cedarbrook's rowing is ready for them at Level 21, once.
- **Money:** none, ever.

| Course | Time | Fitness XP | XP | Points |
|---|---|---|---|---|
| Two Laps | 61 s | 100 | 25 | 10 |
| Buoy Weave | 82 s | 140 | 35 | 10 |
| Figure Eight | 106 s | 175 | 45 | 10 |
| Four Laps | 118 s | 200 | 50 | 10 |

These are the plan's figures. Transportation & Logistics timed the courses in Studio (2026-12-29) with a robot thumb that steers as people
ordinarily do; no person has rowed them yet. At the runs' rate (100 Fitness XP and 25 XP for 58.6 seconds) the times give 104, 140, 181 and 201
Fitness XP, so the figures stay.

## What each screen gets

`GetRowing` (a RemoteFunction), and `RowingUpdate` `("State", view)` after every change:

```lua
{
	open = true,          -- false: show nothing of it
	level = 15,
	rows = 7, points = 70, pointsFor = 200,
	next = { id = "FourLaps", name = "Four Laps", seconds = 116, fitnessXp = 200, playerXp = 50 },
	boat = "Lake",        -- or "Club"
	rewardsLeft = 1,      -- rows that still give Fitness XP and XP this hour
	againAt = nil,        -- when they do again (server time), once rewardsLeft is 0
	rowing = nil,         -- the course they're on now
}
```

`RowingUpdate` `("Reward", r)` when a row is finished and they're back on the deck:

```lua
{
	course = "TwoLaps", name = "Two Laps", seconds = 61.2,
	fitnessXp = 100, playerXp = 25,   -- both 0 once the hour's two are used; againAt says when
	points = 10, rows = 7, totalPoints = 70, pointsFor = 200,
	clubBoat = false,     -- true: the next row is the first in the club boat
	cedarbrook = false,   -- true: this row reached the 200 points
	againAt = nil,
	level = 15, leveledUp = false,
	fitnessLevel = 4, fitnessLevelUp = false, walkSpeed = 17.5,
}
```

`("Refused", text)` is the button's own.

**For Department 12:** the Rowing card on Community's Fitness tab, the finish card, and the map's pin (`Messages.PLACES.LakeDeck`). Which buoy is
next, and how many are passed, are already on the rower's screen (`BoatController`: its "Begin" and "Next").

## The medals, the message and the level card

They all come with the switch.
- **Medals:** First Strokes (1), Lake Regular (10), Steady Rower (25), Rowing Champion (50), Legend of the Lake (100), under "Rowing" on the Fitness
  medals. Julie's pictures for them are in `assets/Medals`, not uploaded: until then they're drawn medals.
- **All-Around Athlete** isn't in: it can't be earned before the Cycling Club opens at Level 21.
- **Ms. Tran** writes once, at Level 15, with the way to the deck.
- **The card for reaching Level 15** lists "Rowing on Commons Lake", as it does the runs.

## What's saved

`data.Rowing`: `Rows`, `Points`, `Turn` (the next course), `Hour` and `Rewarded` (the hour's two). An older save gets it with its first row; the save
version stays.

## Words Julie hasn't seen

- Ms. Tran's message: "The row boats are out on Commons Lake! Walk to the end of the deck and take one round the buoys whenever you like. Your first
  two rows each hour count toward your Fitness, and every row earns rowing points."
- The level card's line: "Take a boat from the deck at any time and row a course round the buoys."
- The button's lines, in the table above.

## Found on the way, and mended

**A run's end could ring somebody who was busy again.** When a new run began, the game gave calls back to everyone from the last one, also to a
player who had started the forklift course since. A run now only ends its own pause (`CallService.endPause`). It's in the live game too, and rare.

**Studio's own four:** `Net`, `Achievements`, `AchievementLogic` and the server's `init` don't have home buying's lines in Studio yet, on purpose.
They got rowing's lines only, so their text isn't main's.

## Played in Studio (2026-12-30)

A test rower steered with the game's own stick, as a player does.

| What | What happened |
|---|---|
| A version 5 save, well used, joins | It's moved to version 6 as before and nothing else changes. It holds nothing of rowing before the first row |
| At Level 11 | The button says "Opens at Level 15"; pressing it does nothing |
| At Level 15 | "Next: Two Laps"; the level card lists "Rowing on Commons Lake" |
| First row, Two Laps | 100 Fitness XP, 25 XP, 10 points, the First Strokes medal, back on the deck |
| Second, Buoy Weave | 140 and 35, 10 points; the button then says "Fitness reward again at 9:00 AM" |
| Another in an hour whose two are used | 0 and 0, 10 points (the new hour giving the two back is in the tests, not played) |
| The 10th row | The Lake Regular medal, and the next boat is the club boat |
| The 20th | 200 points: `cedarbrook` true, once |
| "Stop rowing" | Back on the deck, nothing gained, nothing lost, the next course's turn |
| A reset in the boat | The boat's gone, calls are back, nothing lost |
| Pressed on a job, and in a run | "Finish your job first, then row", "Finish your run first, then row"; calls come back when the run is left |
| Pressed while a call rings | The call is turned down, no star lost, and they're in the boat |
| Leaving in the middle of a row | The save is as it was a moment before; loaded again, nothing changes |

No errors on either side. Money never changed.

**For whoever listens to `BoatUpdate`:** only `BoatController` may. The engine keeps a player's first "Begin" until somebody listens, and the boat
controls begin listening after it's sent; another listener would take it, and the first row would have no controls.

## Still to look at

- The button on both phones: its words beside the run club's path, and under the thumb.
- Every course's time, rowed by a person.
- Two players on the lake.
- The new hour on the button, and Ms. Tran's message arriving on the phone.
