# Are Level 11 to 15's jobs at the right level? (Executive Development, 2026-12-29)

*(Julie, 2026-12-29: "i would like for you to look at all jobs from level 11 to 15 and see if they need to be re-evaluated to a different level".
**Approved the same day: "yes lets make those job changes".** Built by Gameplay, in the save after the one being built now.)*

**How it was checked:** every job that first rings at Levels 11 to 15, read from the game's own files with Level 15 switched on
(`origin/gameplay/home-grounds`), by its time, tasks, pay, customer and what it replaces. Every job pays about $125 a minute, so a job is at the wrong
level when its size doesn't fit the level, not because of its rate.

## Move

| Job | Customer | Time, pay | Now | Proposed | Why |
|---|---|---|---|---|---|
| Event Setup | Ms. Parker | 240 s, $500 | 12 | **14** | the biggest job at any level up to 15 |
| Garden Party | Mrs. Bennett | 90 s, $190 | 15 | **13** | small; a first event before Event Setup |
| Club Plaza Care | Ms. Tran | 75 s, $155 | 15 | **13** | leaves and litter, the size of her first jobs, and she arrives at 13 |
| Restrooms, Store and Windows (`TravelCenterInside`) | Mr. Dawson | 225 s, $470 | 13 | **14** | the biggest at 13; he has nothing new at 14 |
| Side Strip and Dock Apron (`HarvestGrounds`) | Mrs. Becker | 210 s, $440 | 13 | **14** | the second biggest at 13; she has nothing new at 14 |
| Dry Goods Run / Kitchen Supply Run | Mrs. Becker | 150 s, $315 / 60 s, $125 | 12 / 13 | **13 / 12** | the short one came after the long one |
| Shop Parcels / Parcel Round | Mr. Hayes | 150 s, $315 / 75 s, $155 | 12 / 13 | **13 / 12** | the same |
| Market Restock / Produce Round | Mr. Ortiz | 135 s, $315 / 75 s, $155 | 12 / 13 | **13 / 12** | the same |

## Stop ringing from Level 12 (they stay at Level 11)

`TownHallForecourtLeaves` (15 s, $30), `FrontageLeaves`, `HarvestStripLeaves`, `SawyerForecourtLeaves` (30 s, $65 each): the only four small leaf jobs,
under the framework's 70 seconds. Their customers keep other work, and all four come back inside a bigger job at 13 or 14.

## Jobs to choose from

| Level | 11 | 12 | 13 | 14 | 15 |
|---|---|---|---|---|---|
| Now (15 as planned) | 68 | 66 | 69 | 71 | 74 |
| With the moves | 68 | 61 | 72 | 73 | 74 |

The four whole properties come on top at 15.

## Before anything moves

- **Time first:** Event Setup, Dry Goods Run, Shop Parcels and Market Restock are among the eleven with doubtful times (`LEVEL_15_BUILD.md`). A new
  time can change their pay (Julie sees old and new) and could change the level proposed here.
- `outgrownBy`, `Calls.MOVED_UP` and `Calls.RETIRED_FROM` carry the moves; no save changes. A call accepted before the move finishes as it is.
- Club Plaza Care and Garden Party would open with their save, without waiting for Level 15's switch, so QA plays them first.
