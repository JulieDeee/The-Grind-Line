# Level 15: where the build stands

*(Gameplay Development, 2026-12-28, overnight. The plan Julie approved is `LEVEL_15_IDEAS.md`. Everything here is on main behind `Levels.LEVEL_15`, off.
The 31 modules went into Studio on 2026-12-28 at 04:41 to 05:55, switched off, on top of version 152. Players see none of it.)*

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

## Timed in Studio (2026-12-28)

A test player played every job along its guide, with the standard tools, and finished and was paid for each one. **The pay in the game is still
the approved one. Nothing was changed: Julie decides.** "By the framework" is $125 a minute and 70 XP a minute, plus 10%, for the measured time to
the nearest 15 seconds. Maplewood's XP is lower, by its own rule.

| Job | Planned | Measured | Approved pay, XP | By the framework |
|---|---|---|---|---|
| Club Plaza Care | 120 s | **78 and 80 s** (224 leaves, 107 pieces of litter) | $250, 185 | $155, 130 |
| Town Hall Care | 285 s | **231 s** | $595, 400 | $470, 320 |
| Big Neighborhood Walk | 240 s | **222 and 217 s** | $500, 340 | $470, 320 |
| Fleet Wash Route, six stops | 195 s | **182 s** | $405, 280 | $375, 265 |
| Willow Crescent 1 to 3 | 150 s | **88 s** (802 marks) | $315, 225 | $190, 150 |
| Willow Crescent 4 to 6 | 120 s | **71 s** (611) | $250, 185 | $155, 130 |
| Willow Crescent 7 to 9 | 135 s | **78 s** (632) | $280, 205 | $155, 130 |
| *All of Willow Crescent* | *405 s* | *237 s* | *$845, 615* | *$500, 410* |
| Maplewood: Oak Lane | 210 s | **146 s** (1,275) | $440, 245 | $315, 180 |
| Maplewood: Birch Court | 210 s | **151 s** (1,276) | $440, 245 | $315, 180 |
| *All of Maplewood's yards* | *420 s* | *296 s* | *$880, 490* | *$630, 360* |

- **Why the yards are so much quicker:** the marks were counted right, but a mower clears about nine a second and the plan reckoned with five or six.
- **The test player wastes no steps,** so a person takes longer. The jobs before these were priced on times measured the same way, though, so the
  last column is the one that keeps these level with them.
- **Both columns pay more than what the job replaces:** Town Hall's lawn is $440 and the five-stop route is $345.
- **Town Hall's lawn, live today at $440 and 275 XP, takes 73 s.** It was never timed before. The framework gives $155 and 130. Town Hall Care
  takes its place at Level 15. A lower pay for a live job is Julie's to decide.
- **Slips of the test player's own:** about 50 s at Town Hall's ramp the first time (314 s; it cut corners, and the times above are the clean
  ones), 12 s there with the tallest character (243 s), and about 15 s waiting on the six-stop route, which is still in its 182 s.

## Looked at in Studio

- **Switch off:** twelve older jobs give the same pay, XP and places as version 152. Spa Windows, the five-stop route and Town Hall's lawn were
  played through. No errors. QA then found five harmless `[JobService]` lines in the console at start (the front yards have no place while the
  switch is off, on purpose); my check had missed them. The fix is one line in JobService, for the save after this one.
- **Town Hall's windows:** all 20 done by a short and by the tallest character, without standing in a bed.
- **Mr. Langford:** he calls at the first free moment. From the street to his desk is 13 seconds, with no jumps. "Talk" brings his offer. The three
  stops follow each other, nearest first, and his thanks come about 45 seconds after the last.
- **Maplewood's yards:** Mr. Collins rang after nine ordinary calls. The second stop came by itself; "Later" cost nothing, and "Carry on" picked it up.
- **The 18-wheeler** stands square at Junction's dock, with room all the way round.
- **The forklift course (QA's find):** a run club's banner stays off during the course, Leave works at the first tap, and the banner comes back.
- **Not seen:** the "Talk" button on a phone. Studio's simulated phone draws no such button, for ordinary doors either. A real phone has to show it.

## Found, not changed

- **By 7 Linden Court the dog walks' trail runs along the top of the low garden wall** instead of the walk beside it, on the way from Skip's to the
  townhomes' garden. The test player caught on the gate pier for a few seconds both times, and got past. A small fix in `DogWalks`, for a later save.
- **Town Hall's records shelf (the map, already in version 152):** its file boxes stick out through the back wall, near x -161 to -184, beside two
  of the windows. For World or Interior Design.

## Waiting for others

- **Department 12:** the property call, "Stop 2 of 3", "Carry on" and Mr. Langford's card. The agreement is `WHOLE_PROPERTIES_SERVER.md`. Until those
  pages are drawn, whole properties can't open.
- **World and Residential:** the apartments' and the townhomes' lawns and beds. Those two properties join the same list later.

## Waiting for Julie

1. **Mr. Langford at his desk:** how he looks.
2. **Four short notices** she hasn't seen (they're in `WHOLE_PROPERTIES_SERVER.md`).
3. **Which big lawns come at 15, 16 or 17.** Left out, with the crosswalk round, the helper, and tonight's new ideas.
4. **Landscaping Level 8 or 7** for the regular work. Built with 8, her choice; it's one number.
