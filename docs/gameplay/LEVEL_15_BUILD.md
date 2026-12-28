# Level 15: where the build stands

*(Gameplay Development, 2026-12-28, overnight. The plan Julie approved is `LEVEL_15_IDEAS.md`. Everything here is on main behind `Levels.LEVEL_15`, off.
Nothing of it is in Studio, and players see none of it.)*

## Built

| Job | Who | Pay | XP | Takes the place of |
|---|---|---|---|---|
| Club Plaza Care: leaves and litter | Ms. Tran | $250 | 185 | nothing |
| Town Hall Care: the lawn, the leaves, all 20 ground floor windows | Mrs. Bennett | $595 | 400 | the Town Hall lawn |
| Big Neighborhood Walk: four dogs, with Skip | Mrs. Chen, Ms. Vasquez | $500 | 340 | the Neighborhood Walk |
| Fleet Wash Route: six stops, with an 18-wheeler | Mr. Delgado | $405 | 280 | the five-stop route |
| **Willow Crescent**, nine front yards in three stops | Mr. Langford | $315, $250, $280: **$845** | 615 | a whole property |
| **Maplewood's front yards**, eight in two stops | Mr. Collins | $440, $440: **$880** | 490 | a whole property |

**With them:**
- **The window, sweep and litter guide, from the start:** one window after another round the building, single leaves before the piles, and the
  windows counted ("7 of 20"). Town Hall's pole is longer, for that job only.
- **Whole properties:** one call for all of it. The next stop starts by itself. "Carry on later" is free, and level-ups, messages and
  invitations come between stops. They ring about 1 call in 10, or 2 in 10 for a player with Landscaping Level 8 who says yes.
- **Mr. Langford:** his call, his message with the way there, and the button at his desk. His figure can be added later without changing any of it.
- **The six approved lines** about a company, one at a time.
- **6,500 XP from Level 14 to 15,** and 90% Westbridge calls. Both come with the switch.

## Tested on disk

- Every pay and XP figure follows the framework and matches the plan.
- Town Hall's 20 windows, the walk's routes, and both whole properties were played through on the game's own server code, outside Roblox. That
  includes putting a stop aside, coming back after leaving, quitting, four players at once, and somebody already mowing a yard.
- The game's own call picker, thousands of calls at Level 15.
- All 709 tests pass with the switch off and with it on.
- A fresh review of the whole properties found ten faults, none of them about pay. All ten are fixed, and one test plays each of them. The two that
  would have shown with the switch off: Shopping listed Level 15's jobs under the mowers, and bikes couldn't park at 3 to 9 Willow Crescent.

## Still to be timed or looked at in Studio

| What | Why |
|---|---|
| All nine jobs' times | the prices are the plan's estimates until then; a time that's off moves the price by the framework |
| Town Hall's windows, with a short and a tall player | the back and side windows' tops are only just inside the pole's reach |
| The plaza's leaves and litter | about 290 and 125 pieces, estimated |
| Yards 3 to 9's edges on the crescent | nobody has mowed them yet |
| The 18-wheeler in its place (Transportation & Logistics too) | the player washes all the way round it |
| The way up office B's stairs to Mr. Langford's desk, on foot and on a phone | never walked with the guide |

## Waiting for others

- **Department 12:** the property call, "Stop 2 of 3", "Carry on" and Mr. Langford's card. The agreement is `WHOLE_PROPERTIES_SERVER.md`. Until those
  pages are drawn, whole properties can't open.
- **World and Residential:** the apartments' and the townhomes' lawns and beds. Those two properties join the same list later.

## Waiting for Julie

1. **Mr. Langford at his desk:** how he looks.
2. **Four short notices** she hasn't seen (they're in `WHOLE_PROPERTIES_SERVER.md`).
3. **Which big lawns come at 15, 16 or 17.** Left out, with the crosswalk round, the helper, and tonight's new ideas.
4. **Landscaping Level 8 or 7** for the regular work. Built with 8, her choice; it's one number.
