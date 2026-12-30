# Rowing on Westbridge's lake: the plan for Level 15 (Gameplay, 2026-12-24)

**Status: Julie answered every question on 2026-12-24 (section 9). Written and tested on disk, switched off, not in Studio (2026-12-28):**
the boats and the four courses (Transportation & Logistics, [NEXT_RIDES_PROPOSAL.md](../world/NEXT_RIDES_PROPOSAL.md) section 2),
the buoys and the sign (World, [LAKE_ROWING.md](../world/LAKE_ROWING.md)), and the rewards, turns, points, medals and
save (Gameplay, [ROWING_SERVER.md](ROWING_SERVER.md)). The phone's part isn't drawn yet. This plan is the activity: what a row is, what it
earns, and what it opens later.

**In short**
- From Level 15, a player walks onto the deck at Commons Lake, presses **Row**, and rows a course round the buoys.
  There are four courses, of about 1 to 2 minutes, and they take turns, as the club runs' routes do.
- It's open at any time. Nobody signs up or waits for a start.
- A finished row gives Fitness XP and XP at the same rate as running, and **rowing points**.
- Every row gives rowing points. Cedarbrook's rowing needs 200 of them: 20 rows.
- The first 10 finished rows are in the varnished lake boat. From the next one on, the painted club boat.

## 1. What Julie has decided

- **Rowing opens at Level 15** on Westbridge's lake: "lets start the boat at level 15 and the cycle club at level
  21" (2026-12-24).
- **Rowing points start in Westbridge:** "so they could already get rowing points. if you have no rowing points you
  cant start rowing in cedarbrook. that is for experienced only" (2026-12-24).
- **It's a Fitness activity,** like running (2026-12-22).
- **It isn't a job:** no customer, no pay and no tip.
- **Length:** "rowing should differ just like the runs anywhere from 1 to 2 min".
- **What counts:** "The first two rows each hour give Fitness XP and XP, and every row gives rowing points."
- **Cedarbrook asks for** "200 which is 20 rows".
- **The boat:** "A until you hit 10 rows then B": the varnished lake boat, then the painted club boat.

## 2. A row, from start to finish

1. **The deck.** At its end a **Row** button shows for players at Level 15 or above. Below that level it says "Opens
   at Level 15". On a job, it says to finish the job first.
2. **In the boat.** The player is put in a boat just past the end of the deck, facing the first buoy.
3. **The course.** The screen names it and shows how many buoys are passed. The next buoy is lit. Each has to be
   passed in order, and a missed one stays lit until the player goes back to it.
4. **The finish.** After the last buoy the player is back on the deck, with a card showing the Fitness XP, XP and
   rowing points.

**There's no time limit and nothing to fail.** Someone who stops or takes the scenic way still finishes. **Stop
rowing** puts the player back on the deck at any moment, and a row that isn't finished earns nothing.

**The four courses.** All use the same eight buoys, plus one in the middle of the lake for the figure eight. They
are worked out on paper, from a lap of 252 studs and the boat's speed of 9:

| Course | What it is | Length | Time |
|---|---|---|---|
| **Two Laps** | twice round the outside | about 510 studs | about 1 min |
| **Buoy Weave** | three laps, passing the buoys on the inside and the outside by turns | about 720 | about 1 min 25 s |
| **Figure Eight** | one lap, then two figure eights across the middle | about 900 | about 1 min 45 s |
| **Four Laps** | the long one | about 1,010 | about 1 min 55 s |

- **They take turns:** each new row is the next course on the player's own list, so nobody gets the same one twice
  running. The button says which is next.
- **To check on the water first:** the boat turns tightly on the Buoy Weave and the Figure Eight (a circle of about 8
  studs). If that feels wrong, their curves get wider. Transportation & Logistics checks that each course stays 9
  clear of the shore and the deck.

## 3. What a row earns

| | Two Laps | Buoy Weave | Figure Eight | Four Laps | A club run, for comparison |
|---|---|---|---|---|---|
| Fitness XP | about 100 | about 140 | about 175 | about 200 | 55 to 110 |
| XP | about 25 | about 35 | about 45 | about 50 | 14 to 28 |
| Rowing points | 10 | 10 | 10 | 10 | none |

- **The rate is the runs' own:** 100 Fitness XP and 25 XP for 58.6 seconds of moving, so a longer row gives more. The
  final figures come from the times measured in Studio.
- **Rowing points don't change with the length.** That keeps Julie's rule simple: 20 rows are 200 points.
- **Everyone's boat goes the same speed,** whatever their Fitness level. Rowing raises Fitness as running does, and
  walking speed still stops at 21.

**The hourly limit (Julie: yes).** Runs start twice an hour, but the boats are always there. Without a limit, a player
could row for about 5,000 Fitness XP an hour and reach the top Fitness level in about three hours. So:

- **The first two rows in each hour give Fitness XP and XP.**
- **Every finished row gives rowing points and counts toward medals.** Nobody has to wait an hour to make progress.
- After the second row the button says "Fitness reward again at" and the time.

## 4. Rowing points and Cedarbrook

- 10 points for each finished row. They're kept for good and never spent.
- **Cedarbrook's rowing needs 200 points: 20 rows** (Julie). That's about half an hour on the water, and it can all be
  done in one go, because every row gives points. The 20th row shows a message that Cedarbrook's rowing is ready for
  them at Level 21.
- Without the points, only Cedarbrook's rowing stays closed. The district itself opens as normal.
- Cedarbrook's own rowing (the clubhouse, faster boats, races) is planned with that district.

## 5. Medals

Their pictures are in assets/Medals already, with 1, 10, 25, 50 and 100 on the rowing ones, so the counts stay:

| Medal | For | Level of medal |
|---|---|---|
| First Strokes | 1 row | Bronze |
| Lake Regular | 10 rows; the painted club boat comes with the next one | Bronze |
| Steady Rower | 25 rows | Silver |
| Rowing Champion | 50 rows | Gold |
| Legend of the Lake | 100 rows | Platinum |
| All-Around Athlete | 50 runs, 50 rides and 50 rows; it can't be earned before the Cycling Club opens at Level 21 | Gold |

**Cedarbrook's rowing opens at 20 rows without a medal of its own:** no medal picture says 20.

These come sooner than the running medals, because boats don't wait for a start time. 100 rows is about two and a half
hours of rowing.

## 6. On the phone

- **Community, Fitness:** a Rowing card with the points out of 200, rows finished, the next course, the next medal and
  whether this hour's Fitness reward is still open.
- **Maps:** the deck, with the guide leading there.
- **One message at Level 15,** from Ms. Tran, Westbridge's parks supervisor, saying the boats are out. If
  Level 13's plan goes ahead, she joins the game there, so the player already knows her.
- **Reaching Level 15** lists rowing with what's new.

## 7. The rules that keep it fair

- **Calls wait while a player rows,** as they do during a run, and start again on the deck. Work already accepted is
  never paused: finish it, then row.
- **The run notices still show.** A row can be stopped at any time to join a run.
- **The server decides what counts.** It checks that the buoys were passed in order and not faster than the boat can
  go. The reward and points are saved together, once a row.
- **Leaving the game, or the character resetting, during a row:** the row isn't counted and the player starts on the
  ground as usual. Nothing already earned is lost.
- **Old saves** start with 0 rows and 0 points.

## 8. The place

**Nothing already built has to move.** What's added:
- **nine small buoys:** eight just inside the lap and one in the middle. They need to be seen at night;
- **a sign at the deck** saying "Rowing", so people know what it's for;
- **the boats** appear for a row and go away after it. No fleet is kept in the map.

The Westbridge Running Club's lake route passes the deck on the path, so the Row button sits at the deck's far end,
out of the runners' way.

## 9. Julie's answers (2026-12-24)

1. **How long a row is:** "rowing should differ just like the runs anywhere from 1 to 2 min". Four courses, section 2.
2. **What gives Fitness XP and XP:** the first two rows each hour. Every row gives rowing points.
3. **Cedarbrook:** "200 which is 20 rows".
4. **The boat:** "A until you hit 10 rows then B".

**No question is open.** The course names are mine; Julie can change them any time before they're built.

## 10. Who does what

| Who | What |
|---|---|
| Transportation & Logistics | both boats, how they move, each course checked against the shore, getting in and out, and the movement check on water |
| Gameplay | the four courses and their turn-taking, the buoy checks, which boat a player gets, rewards, the hourly limit, rowing points and their save, medals, calls waiting |
| World | the buoys, the sign, the button's place on the deck |
| Department 12 | the Fitness card, the course and buoy display, the finish card, the map pin; the medals' pictures after Julie's yes |
| QA | a row end to end on both phones, a second player watching, leaving halfway, an old save, the hourly limit |

**Order:** the boat first, tried by Julie on their phone, because everything else depends on it feeling right. Then
the courses and rewards, then the phone and the medals. It isn't offered to players until QA passes it.

**When:** after Level 13's jobs. It has to be ready by Level 15, and nothing before that depends on it.
