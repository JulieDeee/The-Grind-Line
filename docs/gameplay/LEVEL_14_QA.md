# Level 14 and office B: QA's test list (2026-12-27)

QA's list for tonight's turn, from docs/gameplay/LEVEL_14_PLAN.md and section 9 of docs/world/OFFICE_PARK_FURNISHING.md. Executive Development asked for it (overnight, 2026-12-27). It runs after Gameplay's Level 14 turn and World's office B turn, once World hands over the Studio line. The results go in the **Result** column, and the summary in PRE_SAVE_PASS_NEXT.md.

**Not part of this:** the forklift, its course and its three jobs. `Levels.FORKLIFTS` stays off throughout. Ms. Tran's Club Plaza Care is Level 15's.

**Order (Executive Development, 2026-12-27):** first a Level 13 save reaching Level 14 with only this switch on, and calls ringing (E1 to E3); then every new *kind* of work (part B); then the rest. The hand-over is by about 7:45, done or not, and the report says plainly what was played, what was only checked, and what wasn't reached.

**Prices:** Gameplay timed all 19 jobs in Studio on 2026-12-27 and re-priced them (gameplay-level14-turn/TURN.md in Executive Development's notes). The tests expect the config's pay and XP, so the "Plan" figures below are the plan's, not what's checked.

**Nothing in the game mentions the forklift course, its jobs or the Paint Sprayer.** The Academy's counter showing nothing is intended.

**Results (QA's turn, 05:15 to 07:05, 2026-12-27).** The whole Play ran on the simulated iPhone 17 Pro, sideways.

- **Played to the end:**
  - A Level 13 save reaching Level 14 (E1), with the card and its Continue tapped, and calls ringing straight away.
  - All 8 kinds of new work (B1 to B8).
  - 11 of the 12 other new jobs (C1 to C11).
  - A Level 13 job with the switch on (G1).
- **Every job that finished paid exactly the config's pay and XP.** (The "Plan" column's figures are from before Gameplay re-priced the jobs.)
- **Not finished:** CollectionRouteFour (C12). The test driver couldn't do the walking round; it was never ridden.
- **Only checked, not played:** E2 to E8 (by the game's own rules and fresh copies of the config).
- **Not reached:** the four other five-car details (D1, D2, D4, D5), the small body in office B, the car (crossing and Level 13 loop), the phone's apps, F7.
- **Found:**
  - Nothing can be sat in, anywhere in the game (F3).
  - No Mr. Langford figure at his desk (F5).
  - The store's main floor in office B found no walking path (F2).
  - Windows with low marks are slow for the driver: B1's tallest body didn't finish, and C3 took 265 s. Not shown to be the game's fault.
- `LEVEL_14` was left **on** for the save: 5861 / 480984476, `FORKLIFTS` false.

## A. Setup and rules

| # | What | Result |
|---|---|---|
| A1 | Claim the line. Record Studio's script digest and `Config/Levels`' sum before anything changes: 5862 / 1224084486 with both switches off (Gameplay's sum). | **Done (05:14).** All 234 game scripts (shared, server, client) are main's, file by file. Gameplay's all.luau gives four folders "different": its expected sums predate Gameplay's own later commits, so the file-by-file check is the one that counts. Levels 5862 / 1224084486. World's kit sums match (OfficePark 99274 / 303069880, ResidentialStreets 40790 / 3833071671). |
| A2 | **The switch:** in Edit, `Levels.LEVEL_14 = true`, `Levels.FORKLIFTS` stays false: the module reads 5861 / 480984476. Nobody has played with only this switch on, so that comes first (E1 to E3). If the jobs pass, it stays on for Executive Development's save; if not, it goes back to 5862 / 1224084486. | **Done.** 5861 / 480984476, `FORKLIFTS = false`. |
| A3 | **An older save moving up.** Studio can't load a real save (API access is off), so each Play builds one the way a real Level 13 player has it: Level 13 reached under Level 13's rules, stars, cash, an owned bike and car, kits and tools bought, Level 13 jobs done, the phone used. | **Partly.** Level 13, 50 stars, $25,000, both bikes, the basket and panniers (fitted on the Cruiser for the rounds), the detailing and car wash kits, the 18 Westbridge customers met (2 jobs each). No car: none is sold as an item (the work pickup is the drive test's). |
| A4 | **Phone-sized screen:** Studio's simulated iPhone 17 Pro held sideways, for the level-up and each new job's call, job card and finish. Desktop for the rest. Jobs are run through the game's own remotes, as in sections 26 to 29. At least one new job is also played by taps on the phone. | **The whole Play was on the simulated iPhone 17 Pro, sideways.** The level-up card's Continue was tapped. The jobs were walked by Gameplay's test drivers (driver.luau, paint.luau), not by taps. |
| A5 | The tallest body (hip 3.09, head 6.76) for walking checks; a second, small body for one walk through office B. | The tallest body for E1 and B1's first try; then an ordinary body (hip 2.01) for the jobs (see B1). |

## B. Every new kind of work, first (one job each, start to finish)

Each: rung, accepted, travelled, every step done, finished. Checked: the call's words, the job card, the pay and XP shown against the plan, quality 100 possible, every spot reachable, the closed area right, nothing left behind afterwards.

| # | Kind | Job (id, customer) | Plan | Result |
|---|---|---|---|---|
| B1 | A dealer's inside job plus washing the apron | CommercialMotorsCare, Mr. Turner | $315, 225 XP | **Pass with an ordinary body:** 137.4 s, all 5 steps, paid $280 + 205 XP (the config's), tip $56. **Not finished with the tallest body:** the driver spent 420 s on the window wash and was carried 19 times. The low marks on the showroom's west glass (x 601.3, y 1.6, z −726 to −740) were the hard ones. Level 13's job has the same glass, and the driver places a body at an ordinary body's height. So this may be the driver, not the game. **Not settled:** a tall player washing that glass by hand. |
| B2 | A yard plus washing a van lane | BrightwaterYards, Ms. Vasquez | $470, 320 | **Pass.** 207.5 s, $470 + 320, tip $94. Leaves 80, then washing 450 + 134 marks, the washer put out and taken back. |
| B3 | A bigger lawn plus a longer litter path | EventLawnWest, Ms. Tran | $220, 165 | **Pass.** 118.4 s, $250 + 185, tip $50. 912 grass marks, 77 litter. Picture: the mower on the Commons, litter on the path. |
| B4 | **Bike lane painting:** grey patches go as the roller passes, the finished paint as today, only the painted stretch closed, a rider passes in the road, no driveway crosses it | CommerceBikeLanePainting, Mrs. Bennett | $250, 185 | **Pass.** 91.4 s, $190 + 150. Green 160 marks, white line 73. Pictures: cones and tape round the lane only, the green roller; afterwards, fresh green with its white line, the cones gone. Not ridden past on a bike (Gameplay checked a rider). |
| B5 | **The back fence:** Level 13's yard and driveway, then painting the back fence; every board reachable, the paint shows | WillowYardFenceOne, Mrs. Chen | $315, 225 | **Pass.** 153.0 s, all 7 steps, $315 + 225, tip $63. All 110 fence marks painted in 45 s. Picture afterwards: the back fence even, nothing left behind. |
| B6 | **Work vehicles:** soap, rinse and polish five parked work vehicles, one stop after another; the box trucks' tops reachable; Lakeside's outside job can't start for another player meanwhile | FleetWashRoute, Mr. Delgado | $440, 300 | **Pass.** 169.7 s, walked between the five, every mark on all five done (the tops too), $345 + 245, tip $69. Lakeside for a second player: not tried (one client). |
| B7 | **A four-stop round:** four packages, the bike's basket and panniers hold them, the Auto Spa's counter as the fourth stop | LinenRoundFour, Ms. Vasquez | $220, 180 | **Pass, but the travel was not played.** It rings only once the basket and panniers are fitted, as planned. 97.6 s, 4 drops including the Auto Spa's reception, $220 + 180, tip $44. The driver walks and was carried between stops 3 times, so nobody rode it. |
| B8 | **A five-car detail over two lots:** the call names the lot next door; 5 cars done, 3 or 4 here and the rest there | ServiceDetail, Mr. Ellis (3 here, 2 at Collision & Recovery) | $315, 225 | **Pass.** The call: "No rush. I've got three cars here to detail, and two more next door at Collision & Recovery." 153.6 s, 3 cars here and 2 next door, $345 + 245, tip $69. The driver lost 94 s finding next door's second car. On the first try its jump onto the first car dropped the player through the lot (y −520); that's the driver's teleport, and it didn't happen again. |

## C. The other new jobs

| # | Job | Customer | Plan | Result |
|---|---|---|---|---|
| C1 | CollisionCare (never the paint booth) | Ms. Jensen | $280, 205 | **Pass, paid the config's $250 + 185** (the list's $280 / 205 isn't the config's: see the note under D). 162.1 s, all 5 steps, tip $25: the driver left one litter mark ("1 moved on"), so the quality was under full. The paint booth not entered. |
| C2 | AutoServiceCare | Mr. Ellis | $280, 205 | **Pass.** 203.5 s, $280 + 205, tip $56. |
| C3 | EconomyCare (the turning area stays open) | Ms. Young | $280, 205 | **Pass, slowly.** 377.4 s, $280 + 205, tip $56. The window wash took 265 s: the driver stuck at (347, −574), and low marks at (340.5, 1.6, −573.2) and up at y 9.2 were slow to reach. The same pattern as B1's tallest body, with an ordinary body here. Turning area: not looked at. |
| C4 | PremierCare (round the turntable) | Mr. Quinn | $280, 205 | **Pass, paid the config's $250 + 185.** 169.1 s, tip $50. |
| C5 | AcademyCare (upstairs swept; the training warehouse left out) | Mrs. Ingram | $345, 245 | **Pass, paid the config's $315 + 225.** 163.0 s, all 6 steps (upstairs swept), tip $32 (the driver left a mark). The training warehouse wasn't entered. |
| C6 | StarLaundryYards | Mrs. Chen | $530, 360 | **Pass, paid the config's $470 + 320.** 231.1 s, tip $94. |
| C7 | LakesideYards (round the parked van) | Ms. Parker | $530, 360 | **Pass, paid the config's $500 + 340.** 222.5 s, tip $100. |
| C8 | EventLawnEast | Ms. Tran | $220, 165 | **Pass, paid the config's $250 + 185.** 113.5 s, tip $50. |
| C9 | SouthGreenLake (litter all round the lake) | Ms. Tran | $280, 205 | **Pass, paid the config's $250 + 185.** 107.7 s, tip $50. |
| C10 | GatewayBikeLanePainting (in front of Town Hall) | Mrs. Bennett | $250, 185 | **Pass, paid the config's $220 + 165.** 100.4 s: green 172 marks, white line 80. No pictures this time. |
| C11 | WillowYardFenceTwo | Ms. Vasquez | $280, 205 | **Pass, paid the config's $315 + 225.** 144.7 s, tip $63. |
| C12 | CollectionRouteFour | Mrs. Chen | $220, 180 | **Not finished: the driver's fault, not shown to be the game's.** After 491 s it had made 1 of 7 stops. It walks and was carried 3 times. It left the player at Brightwater Linen's counter (stop 3 of 7 on the card) and never picked up there, so I cancelled it. Nobody rode it. **To test again by bike.** |

## D. The five-car details

5 cars at Level 14, $315 and 225 XP. Each call's line names the next-door lot where it should.

| # | Detail | Cars expected | Result |
|---|---|---|---|
| D1 | LotDetail, Ms. Young | 5 on her own lot | **Not reached** (time). |
| D2 | ShowroomDetail, Mr. Quinn | 4 + the SUV, or 1 at Economy Motors | **Not reached.** |
| D3 | CollectionDetail, Ms. Jensen | 4 + 1 at Auto Service | **Not played.** A natural call rang: Westbridge Auto Service, 4 here + 1 next door. |
| D4 | FleetDetail, Mr. Turner | 4 + 1 at the Auto Spa | **Not reached.** |
| D5 | ExteriorDetail, Mr. Delgado | 4 + 1 at Commercial Motors | **Not reached.** |

ServiceDetail is B8.

## E. The level itself

| # | What | Result |
|---|---|---|
| E1 | **Moving up:** a Level 13 save finishes a job and crosses 5,000 XP: Level 14, the new-level card once (on the phone, nothing cut off, Continue works), the HUD and phone show 14. Without the forklift, nothing of the course shows. | **Pass (played).** Level 13 with 4,950 XP; the Event Lawn Southwest finished (69.7 s, $155 + 130 XP), and the player was Level 14 · MAX, on the HUD and the phone. A Level 14 call rang straight away, on the phone: Mr. Ellis, "Service Hall, Windows, Lot and Apron", $280, 205 XP. Played twice: the first time, the setup's own Level 10 card (a new save put straight to 13) came up in its place. The second (Event Lawn Southeast, 75.1 s): "LEVEL UP! Level 14 · Well done! · Keep working to grow your name." It waited until the ringing call had gone, as designed; nothing cut off; Continue tapped on the phone closed it. No forklift or course on it. |
| E2 | **Saved-up XP:** a Level 13 save that already has XP past Level 13 shows it toward 14 by itself; one with 5,000 or more moves up at once, with one card, and is never moved down. | **Pass (checked by the probe, not seen on screen):** Level 13 + 6,000 XP reads Level 14 at once, 1,000 into it, MAX. The card for that case not looked at. |
| E3 | **66 jobs to choose from** at Level 14 (no credential), and the count by customer matches the plan's section 3 table. Westbridge's share stays 85%. | **Pass.** By the game's own rules (the live CallService and the five-level window): 66 jobs, Westbridge 63 and Maplewood 3. Every customer's count is the plan's (Mrs. Bennett 6, Mrs. Chen 4, Ms. Vasquez 4, the dealers 10, Maplewood 3, …). The three forklift jobs aren't among them. **The 85% share of calls wasn't measured** (it needs a long run of calls; Gameplay's 400-session sum gave 85%). |
| E4 | **The 19 replaced jobs stop at Level 14:** the six inside jobs, the three grounds jobs, the event lawns southwest and southeast, the South Green, the linen round and delivery, the laundry collection and garment collection, Willow Crescent 1 and 2's yard and driveway, the Contract Detail. Maplewood's Pressure Washing stops too (it's below the five-level window). | **Pass.** All 19 gone at 14, all 19 new in. Maplewood's Pressure Washing: 14 customers offered it at Level 13, none at 14. (Skills' "next steps" list, which doesn't use the window, still names it. That's as designed.) |
| E5 | **They stop only when the replacement opens:** a Level 13 player with the switch on still gets every one of the 19 and none of the new; with a replacement held back, its older job keeps ringing at Level 14. | **Pass for the first half:** at Level 13 with the switch on, all 19 older jobs could ring and none of the new. The "held back" case wasn't tried (it needs a config edit). |
| E6 | **Nothing changes at Level 13 and below:** with the switch on and off, the same jobs ring at every level from 1 to 13, with the same pay, XP, steps, tools and places; Level 13's details still clean 4 cars; Level 13's XP bar and MAX are as now with the switch off. | **Pass (checked, not played).** Fresh copies of the config with the switch off and on: the same 135 jobs at Level 13 and below, every field the same (one sum over all of them, 361884542 both ways). Details: 2, 3 and 4 cars at Levels 11 to 13 both ways, 5 at 14. MAX is 13 with it off, 14 with it on. |
| E7 | Maplewood's three jobs keep ringing at 14 (House Cleaning for Mr. Alvarez and Mrs. Grant, Full Grounds Gardening, the Main Street Route), with the same pay. | **Pass.** In the window at 14: Home Cleaning (Mr. Alvarez, Mrs. Grant), Center Gardening (Mr. Collins), the Mixed Route (Mr. Russo). Their config didn't change (E6). |
| E8 | The Paint Sprayer is not on sale (it waits for Julie's picture). | **Pass.** It's `available = false`, unlisted. Nothing on screen in Play mentions a forklift, the course, a credential or a sprayer. **In the world:** the Academy's lobby has two signs, "COURSES · Certified Forklift Operator" and "FORKLIFT · CLASS B · CLASS A". The warehouses have their forklift signs, and World's greybox label for site 16a reads "forklift certification · more trades later". These are the map's own, from before tonight. |
| E9 | The console: no new errors through all of it. | **Pass: no new game errors.** The console showed the known Studio lines: DataStore "StudioAccessToApisNotAllowed", "TexturePack property set failed to upload", "rbxassethash … Request asset was not found", "rbxassetid://203785492 … Asset type does not match". The other error lines were my own tools’: "AssistantCommand:5: invalid argument #2 to 'insert'" and "Level is not a valid member of Frame 'Players.<player>.PlayerGui.LevelUnlocks.Card.Header'". There were four "[Dev] … Can't ring LinenRoundFour: a call or job is on, or no free property offers it", before the basket was fitted. There was one "[BikeTurn] #1 … turned LEFT 152° in 0.58 s" at x −413 z −1055: my script turned the bike round at speed. And "[Vehicles] … Not while you're working. Your bike is back in the Garage", while the job ran. |

## F. Office B as Fernway Property Care

| # | What | Result |
|---|---|---|
| F1 | The name over the entrance and on the lobby board reads FERNWAY PROPERTY CARE. | **Pass (checked, not looked at).** The fascia over the entrance and the lobby name board both read FERNWAY PROPERTY CARE. |
| F2 | **Every room and the stairs walked** with the tallest body and a small one: the lobby, reception, the open office, the corridor, both restrooms, the break room, the store, up the stairs, the upstairs corridor, the four offices, the meeting room, and back down. Nothing stops the body, the camera holds. | **Partly: walked by pathfinding, tallest body only.** Reached, without getting stuck: the open office (both ends), the ground corridor, both restrooms, the break room, the lobby, under the landing, the stairs (up and back down), the upper corridor and hall, all four offices, the meeting room and the copy room. **The store's main floor (u 25–27, v 33–36.5) found no path, from the break room or from under the landing.** Its door wasn't looked at, so it's not shown whether that's a fault. **The small body: not walked** (time). |
| F3 | **Sitting:** every kind of chair in both floors, sat in and got up from: reception, the open office's desks, the break room, the meeting room, the offices' desk and visitors' chairs, the armchair. | **Can't be done: nothing in the game can be sat in.** In Play there are no Seat parts anywhere in Workspace (PropService skips them) and no sit prompts in office B's furniture. Not new: no chair in the game seats a player. |
| F4 | **The map:** its three names (WILLOW CRESCENT, APARTMENTS, TOWNHOMES) readable from the corridor at a player's distance, on desktop and the phone; the pins on open ground; not mirrored (Willow Crescent on the left). | **Pass on the phone.** From the corridor at about 8 studs, the three names read WILLOW CRESCENT, APARTMENTS, TOWNHOMES, left to right, not mirrored; the pins sit on open ground. Desktop: not looked at. (Picture taken.) |
| F5 | **Mr. Langford:** seated at his desk facing the door. Nothing blocks his door or the way to his desk: the tallest body walks in from the stair's head to the desk's front, and three players' room in front of it. His face not hidden from the visitors' side. His name plate beside the door reads. | **The way in passes; Mr. Langford isn't there.** The tallest body walks from the stair's head through his door and between the visitors' chairs to the desk's front (u 26.3, v 11.8). Nothing blocks it. The open floor in front of the desk holds three. His name plate reads MR. LANGFORD / PROPERTY MANAGER. **No figure sits at his desk:** his model holds only the plate, the site plan, two rolled plans and a fern, and there's no Langford character in Workspace. The picture shows his chair empty. World to say whether he comes later. |
| F6 | The key cabinet, the ferns, the crew schedule, the samples board, the notices, the screen and the whiteboard: in place, nothing in a door's way, nothing on the floor. | **Partly (checked, not walked round).** The key cabinet (PROPERTY KEYS), the crew schedule, the break room's notices and the meeting room's whiteboard are in place, with their text. The floor wasn't checked. |
| F7 | Office B's jobs (its cleaning and window jobs, if they ring at Level 13) still work, with the pane count unchanged. | **Not reached.** |

## F2. The crosswalk on Market Street (Julie, 2026-12-27: one painted crosswalk with curb ramps, for Level 13's dog walk)

| # | What | Result |
|---|---|---|
| X1 | Walked across both ways with the tallest body, up and down both curb ramps; ridden across by bike; driven over by car. Nothing stops or bumps the body or the bike. | **Walked and ridden (tallest body, hip 3.09); not driven.** Walked z −1057 to −1024.6: 2.1 s, reached; feet 0.7 to 0.8 on the sidewalks, 0.5 on the ramps, 0.2 on the stripes. Back: 2.0 s, the same. By bike (the Cruiser): 1.3 s north and 1.2 s south, slowest 21 studs/s. **Not driven:** the test pickup spawned ("[DriveTest] … spawned WorkPickup"), but triggering its Drive prompt by script didn’t seat the player, and I ran out of time. |
| X2 | The paint looks right from the walk and from a car; nothing planted came out. | **Pass from the walk.** The stripes run the whole road between both ramps; the sidewalks end at the ramps. From a car: not looked at. |

## G. An ordinary Level 13 session (with the switch on, as it would be saved)

| # | What | Result |
|---|---|---|
| G1 | Join, take a natural call, finish it, take a second, ride the bike and drive the car once, open the phone's apps. | **Partly.** At Level 13 with the switch on, three calls rang in 71 s: StarLaundryInside (Mrs. Chen), SouthGreen (Ms. Tran), TravelCenterGrounds (Mr. Dawson). All are older jobs. The driver finished TravelCenterGrounds: 148.8 s, paid 315, XP 225, tip 63; the HUD then read "Level 13 · 225/5000 XP". A second call rang (Mr. Russo, Main Street Route, $225, 100 XP), but it was gone before I answered. The bike was ridden (X1). **Not done:** driving the car and the phone’s apps. |
| G2 | The console: no new errors. | **Pass** (see E9). |

## H. Afterwards

| # | What | Result |
|---|---|---|
| H1 | `FORKLIFTS` false throughout. `LEVEL_14`: left on (5861 / 480984476) if the jobs pass, for Executive Development's save; otherwise back to false (5862 / 1224084486). | **Done.** FORKLIFTS false all night. LEVEL_14 **left on**, 5861 / 480984476: every job that was played finished with the config's pay. |
| H2 | Every other script the same as at A1. Nothing left behind: no QA or GP_ objects. | **Done.** No script edits. QA_L14Driver and QA_L14Paint removed by exact path in Edit. The probes went with Play. No QA_ or GP_ objects anywhere. |
| H3 | The simulated device off; the quality settings unchanged. Nothing saved. | **Done.** The simulator is stopped. Quality values as before (Edit Level01, Level21, Automatic). Nothing saved. |
| H4 | The line to Executive Development; a pass or fail for each part to Executive Development, and any fault straight to its department. | See the queue file and the messages. |

## I. Second turn (07:10 to 08:10, 2026-12-27, after version 139 was saved)

Executive Development's list, in its order. Plays only, on desktop; Edit stayed version 139. The probes were made in Play only and went with it: a server Script, QA_L14Probe, to meet the 18 Westbridge customers. I added nothing in Edit, and nothing was saved. Afterwards: no QA_ or GP_ objects, Levels 5861 / 480984476, quality unchanged. The setup's queued level-up cards (Levels 2 to 14) wouldn't close by mouse, so I switched them off on the client.

| # | What | Result |
|---|---|---|
| I1 | CollectionRouteFour ridden, with the basket and panniers fitted | **Finished, but walked, not ridden.** The reward: pay 250, XP 205, tip 0, quality 85, after 486.1 s. All 7 stops were reached in order: Threads, the Community Center's lobby desk, the Auto Spa's reception, Brightwater Linen's counter, then 4 drops at Star Laundry's counter. **The bike came only for the first leg.** After that the game said "Step outside to get your bike" each time, because my script asked for the bike while still inside a building. Once it said "No room to park here: it's back in the Garage". **That is my script, not the game.** The Community Center's lobby desk is reached only through the front door (CenterBlock.Building.FrontWall.Door, x 46.5), which has to be opened with its prompt. That is why last night's driver couldn't reach it. I carried the player once, out of the Community Center's north wing (Interior.Floor, y 6.6), where my script had wandered. LinenRoundFour: not reached. |
| I2 | LotDetail, ShowroomDetail, FleetDetail, ExteriorDetail to the end | **Not done.** The test driver lives in Edit, and Edit had to stay version 139. My own short runner reached only 31% of LotDetail's first step in 14 minutes, and the tool timed out. **That is my runner's fault, not shown to be the game's.** LotDetail did ring and start. None of the four was played to the end. |
| I3 | Office B's store: door shut or blocked? A small body on the stairs | **Not shut: a low doorway, seen from the parts, not walked.** The store's door is Walls.StoreDoor in the lobby wall, at u 15, v 44 to 48. Its leaf (DoorLeaf) can't be bumped into. The opening runs from the floor (y 0.8) up to the door head (StoreDoor.DoorHead) at y 5.9, with LobbyWall solid above it. That's 5.1 studs, lower than the tallest body's head (6.76). Just inside sits the shelving's collision box (CleaningStore.Shelving.Bounds, u 19.1, v 43). The store has no door from the corridor (CorridorWall is solid from u 22.8 to 31.2). **I didn't walk it with any body**, so whether a tall player gets in is not checked. Last night's "under the landing" point was on the stair (floor 7.0), not in the store. The small body on the stairs: not checked. |
| I4 | A Level 13 session: each phone app once; a car over the crosswalk | **Not reached.** |
| I5 | Low window marks, tallest body, by real input | **Not reached.** |

**World's answer (after the second turn), recorded as known limits, not failures of tonight's work:**
- **Mr. Langford (F5):** he comes with Level 15, and his figure isn't made yet. The empty chair is as planned.
- **The store (F2, I3):** this is the design as built since 2026-12-25, and office A's store is the same.
  - World's grid flood from the lobby, for a 2-wide body: one 4.9 tall reaches the whole store, but one 5.3 tall is stopped at the door's head (5.05 over the floor), and one 6.0 tall by the door and the landing (5.8). So the tallest body, and most likely an ordinary one, can't get in.
  - Nothing on the floor blocks it.
  - Nothing in src uses the store yet. **Executive Development accepted it (decision (a), about 07:20):** the store stays a low cupboard in both offices. If Gameplay plans a job that needs the cart, Executive Development will take a door from the corridor into the store's high end (10 to 11 clear) to Julie.
- **Sitting (F3):** a known limit, not World's.
