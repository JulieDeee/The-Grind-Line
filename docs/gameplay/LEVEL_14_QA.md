# Level 14 and office B: QA's test list (2026-12-27)

QA's list for tonight's turn, from docs/gameplay/LEVEL_14_PLAN.md and section 9 of docs/world/OFFICE_PARK_FURNISHING.md. Executive Development asked for it (overnight, 2026-12-27). It runs after Gameplay's Level 14 turn and World's office B turn, once World hands over the Studio line. The results go in the **Result** column, and the summary in PRE_SAVE_PASS_NEXT.md.

**Not part of this:** the forklift, its course and its three jobs. `Levels.FORKLIFTS` stays off throughout. Ms. Tran's Club Plaza Care is Level 15's.

**Order (Executive Development, 2026-12-27):** first a Level 13 save reaching Level 14 with only this switch on, and calls ringing (E1 to E3); then every new *kind* of work (part B); then the rest. The hand-over is by about 7:45, done or not, and the report says plainly what was played, what was only checked, and what wasn't reached.

**Prices:** Gameplay timed all 19 jobs in Studio on 2026-12-27 and re-priced them (gameplay-level14-turn/TURN.md in Executive Development's notes). The tests expect the config's pay and XP, so the "Plan" figures below are the plan's, not what's checked.

**Nothing in the game mentions the forklift course, its jobs or the Paint Sprayer.** The Academy's counter showing nothing is intended.

## A. Setup and rules

| # | What | Result |
|---|---|---|
| A1 | Claim the line. Record Studio's script digest and `Config/Levels`' sum before anything changes: 5862 / 1224084486 with both switches off (Gameplay's sum). | |
| A2 | **The switch:** in Edit, `Levels.LEVEL_14 = true`, `Levels.FORKLIFTS` stays false: the module reads 5861 / 480984476. Nobody has played with only this switch on, so that comes first (E1 to E3). If the jobs pass, it stays on for Executive Development's save; if not, it goes back to 5862 / 1224084486. | |
| A3 | **An older save moving up.** Studio can't load a real save (API access is off), so each Play builds one the way a real Level 13 player has it: Level 13 reached under Level 13's rules, stars, cash, an owned bike and car, kits and tools bought, Level 13 jobs done, the phone used. | |
| A4 | **Phone-sized screen:** Studio's simulated iPhone 17 Pro held sideways, for the level-up and each new job's call, job card and finish. Desktop for the rest. Jobs are run through the game's own remotes, as in sections 26 to 29. At least one new job is also played by taps on the phone. | |
| A5 | The tallest body (hip 3.09, head 6.76) for walking checks; a second, small body for one walk through office B. | |

## B. Every new kind of work, first (one job each, start to finish)

Each: rung, accepted, travelled, every step done, finished. Checked: the call's words, the job card, the pay and XP shown against the plan, quality 100 possible, every spot reachable, the closed area right, nothing left behind afterwards.

| # | Kind | Job (id, customer) | Plan | Result |
|---|---|---|---|---|
| B1 | A dealer's inside job plus washing the apron | CommercialMotorsCare, Mr. Turner | $315, 225 XP | |
| B2 | A yard plus washing a van lane | BrightwaterYards, Ms. Vasquez | $470, 320 | |
| B3 | A bigger lawn plus a longer litter path | EventLawnWest, Ms. Tran | $220, 165 | |
| B4 | **Bike lane painting:** grey patches go as the roller passes, the finished paint as today, only the painted stretch closed, a rider passes in the road, no driveway crosses it | CommerceBikeLanePainting, Mrs. Bennett | $250, 185 | |
| B5 | **The back fence:** Level 13's yard and driveway, then painting the back fence; every board reachable, the paint shows | WillowYardFenceOne, Mrs. Chen | $315, 225 | |
| B6 | **Work vehicles:** soap, rinse and polish five parked work vehicles, one stop after another; the box trucks' tops reachable; Lakeside's outside job can't start for another player meanwhile | FleetWashRoute, Mr. Delgado | $440, 300 | |
| B7 | **A four-stop round:** four packages, the bike's basket and panniers hold them, the Auto Spa's counter as the fourth stop | LinenRoundFour, Ms. Vasquez | $220, 180 | |
| B8 | **A five-car detail over two lots:** the call names the lot next door; 5 cars done, 3 or 4 here and the rest there | ServiceDetail, Mr. Ellis (3 here, 2 at Collision & Recovery) | $315, 225 | |

## C. The other new jobs

| # | Job | Customer | Plan | Result |
|---|---|---|---|---|
| C1 | CollisionCare (never the paint booth) | Ms. Jensen | $280, 205 | |
| C2 | AutoServiceCare | Mr. Ellis | $280, 205 | |
| C3 | EconomyCare (the turning area stays open) | Ms. Young | $280, 205 | |
| C4 | PremierCare (round the turntable) | Mr. Quinn | $280, 205 | |
| C5 | AcademyCare (upstairs swept; the training warehouse left out) | Mrs. Ingram | $345, 245 | |
| C6 | StarLaundryYards | Mrs. Chen | $530, 360 | |
| C7 | LakesideYards (round the parked van) | Ms. Parker | $530, 360 | |
| C8 | EventLawnEast | Ms. Tran | $220, 165 | |
| C9 | SouthGreenLake (litter all round the lake) | Ms. Tran | $280, 205 | |
| C10 | GatewayBikeLanePainting (in front of Town Hall) | Mrs. Bennett | $250, 185 | |
| C11 | WillowYardFenceTwo | Ms. Vasquez | $280, 205 | |
| C12 | CollectionRouteFour | Mrs. Chen | $220, 180 | |

## D. The five-car details

5 cars at Level 14, $315 and 225 XP. Each call's line names the next-door lot where it should.

| # | Detail | Cars expected | Result |
|---|---|---|---|
| D1 | LotDetail, Ms. Young | 5 on her own lot | |
| D2 | ShowroomDetail, Mr. Quinn | 4 + the SUV, or 1 at Economy Motors | |
| D3 | CollectionDetail, Ms. Jensen | 4 + 1 at Auto Service | |
| D4 | FleetDetail, Mr. Turner | 4 + 1 at the Auto Spa | |
| D5 | ExteriorDetail, Mr. Delgado | 4 + 1 at Commercial Motors | |

ServiceDetail is B8.

## E. The level itself

| # | What | Result |
|---|---|---|
| E1 | **Moving up:** a Level 13 save finishes a job and crosses 5,000 XP: Level 14, the new-level card once (on the phone, nothing cut off, Continue works), the HUD and phone show 14. Without the forklift, nothing of the course shows. | |
| E2 | **Saved-up XP:** a Level 13 save that already has XP past Level 13 shows it toward 14 by itself; one with 5,000 or more moves up at once, with one card, and is never moved down. | |
| E3 | **66 jobs to choose from** at Level 14 (no credential), and the count by customer matches the plan's section 3 table. Westbridge's share stays 85%. | |
| E4 | **The 19 replaced jobs stop at Level 14:** the six inside jobs, the three grounds jobs, the event lawns southwest and southeast, the South Green, the linen round and delivery, the laundry collection and garment collection, Willow Crescent 1 and 2's yard and driveway, the Contract Detail. Maplewood's Pressure Washing stops too (it's below the five-level window). | |
| E5 | **They stop only when the replacement opens:** a Level 13 player with the switch on still gets every one of the 19 and none of the new; with a replacement held back, its older job keeps ringing at Level 14. | |
| E6 | **Nothing changes at Level 13 and below:** with the switch on and off, the same jobs ring at every level from 1 to 13, with the same pay, XP, steps, tools and places; Level 13's details still clean 4 cars; Level 13's XP bar and MAX are as now with the switch off. | |
| E7 | Maplewood's three jobs keep ringing at 14 (House Cleaning for Mr. Alvarez and Mrs. Grant, Full Grounds Gardening, the Main Street Route), with the same pay. | |
| E8 | The Paint Sprayer is not on sale (it waits for Julie's picture). | |
| E9 | The console: no new errors through all of it. | |

## F. Office B as Fernway Property Care

| # | What | Result |
|---|---|---|
| F1 | The name over the entrance and on the lobby board reads FERNWAY PROPERTY CARE. | |
| F2 | **Every room and the stairs walked** with the tallest body and a small one: the lobby, reception, the open office, the corridor, both restrooms, the break room, the store, up the stairs, the upstairs corridor, the four offices, the meeting room, and back down. Nothing stops the body, the camera holds. | |
| F3 | **Sitting:** every kind of chair in both floors, sat in and got up from: reception, the open office's desks, the break room, the meeting room, the offices' desk and visitors' chairs, the armchair. | |
| F4 | **The map:** its three names (WILLOW CRESCENT, APARTMENTS, TOWNHOMES) readable from the corridor at a player's distance, on desktop and the phone; the pins on open ground; not mirrored (Willow Crescent on the left). | |
| F5 | **Mr. Langford:** seated at his desk facing the door. Nothing blocks his door or the way to his desk: the tallest body walks in from the stair's head to the desk's front, and three players' room in front of it. His face not hidden from the visitors' side. His name plate beside the door reads. | |
| F6 | The key cabinet, the ferns, the crew schedule, the samples board, the notices, the screen and the whiteboard: in place, nothing in a door's way, nothing on the floor. | |
| F7 | Office B's jobs (its cleaning and window jobs, if they ring at Level 13) still work, with the pane count unchanged. | |

## F2. The crosswalk on Market Street (Julie, 2026-12-27: one painted crosswalk with curb ramps, for Level 13's dog walk)

| # | What | Result |
|---|---|---|
| X1 | Walked across both ways with the tallest body, up and down both curb ramps; ridden across by bike; driven over by car. Nothing stops or bumps the body or the bike. | |
| X2 | The paint looks right from the walk and from a car; nothing planted came out. | |

## G. An ordinary Level 13 session (with the switch on, as it would be saved)

| # | What | Result |
|---|---|---|
| G1 | Join, take a natural call, finish it, take a second, ride the bike and drive the car once, open the phone's apps. | |
| G2 | The console: no new errors. | |

## H. Afterwards

| # | What | Result |
|---|---|---|
| H1 | `FORKLIFTS` false throughout. `LEVEL_14`: left on (5861 / 480984476) if the jobs pass, for Executive Development's save; otherwise back to false (5862 / 1224084486). | |
| H2 | Every other script the same as at A1. Nothing left behind: no QA or GP_ objects. | |
| H3 | The simulated device off; the quality settings unchanged. Nothing saved. | |
| H4 | The line to Executive Development; a pass or fail for each part to Executive Development, and any fault straight to its department. | |
