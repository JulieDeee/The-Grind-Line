# Job capacity plan: enough work for a full server

Status: **proposal, waiting for your approval** (2026-12-11). Nothing here is built yet. Every
part changes a job rule, so each needs your OK.

## The problem

Roblox puts up to 50 players in one server (this place's setting says 60). Maplewood has 17
customers. Each customer's **property** (a house, a shop, an apartment, the Park, the Community
Center) holds **one job at a time**, so two players never mow the same lawn. That means at most
17 players can be working at once, and fewer at low levels (updated 2026-12-11: Threads now calls
from level 4, Hartwell Hardware joined at level 4, and the first version of this table missed that
grocery delivery is a starter job that every grocery customer calls about from level 1):

| Player level | Customers who can call | Most players working at once |
|---|---|---:|
| 1 | Mrs. Henderson, Brooks, Rivera; grocery orders from Kim, Morgan, Davis, Reed and Maple Market | **8** |
| 2 | + Alvarez, Priya | 10 |
| 3 | + Nguyen (Kim and Morgan already call with groceries) | 11 |
| 4 | + Grant, Threads, Hartwell Hardware | 14 |
| 5 | + Spoke & Pedal | 15 |
| 6–10 | + Community Center, Park | 17 |

It's worse in practice:
- Higher-level players can still take the low-level customers.
- A group dog walk holds 2 or 3 homes at once.
- A player with no free customer gets no call. The game tries again every 45 seconds, and the
  phone doesn't say why it's quiet.

A new server fills mostly with new players, so levels 1 to 3 matter most. The first job already
takes a player to level 2, and level 3 comes about two jobs later.

## The plan, in four parts

### Part A: smaller servers now (your setting, no code)

Set **Max Players** to **15** in Game Settings → Places → (this place) → Server Fill / Max Players.
Raise it as the parts below land (the targets are at the end). This changes no gameplay; Roblox
just opens more servers.

### Part B: grocery orders don't hold the yard (biggest help for new players)

**Now:** a grocery order holds the customer's whole property, as if the delivery were yard work.
While someone delivers Mrs. Henderson's groceries, nobody can weed her garden, and the other way
round.

**Proposed:** a delivery only goes to the front door, so it holds the **order**, not the property.
Each customer can have one order and one yard job going at the same time, with different players.

**Adds at level 1:** +3 (Henderson, Brooks, Rivera each get a delivery and a yard job at once).

### Part C: several Maple Market orders at once

**Now:**
- Mr. Russo's market orders (delivered to Maplewood's houses for his customers) already come from
  level 1, since grocery delivery is a starter job.
- Only one order runs at a time, because the order holds Maple Market.

**Proposed:**
- Up to **4 market orders** can be out at once, each to a different house, with different players.
- The market's front window and sidewalk jobs aren't held by the orders.

**Adds at level 1:** +3. Delivering for the market becomes the natural "always something to do"
starter job.

### Part D: the big places become several work areas

Each area holds its own job. Jobs that cover the same ground stay together, so nobody blows
leaves across a lawn someone is mowing:

| Place | Areas (one job at a time in each) | Now | After |
|---|---|---:|---:|
| Community Center (level 6) | the lawns (mowing); the flower beds (both gardening jobs); the building's windows; the forecourt and side walk (leaves, pressure washing) | 1 | 4 |
| Maplewood Park (level 6) | the lawns and main path (mowing, leaves, pressure washing: they overlap); the flower beds (gardening) | 1 | 2 |
| Maple Market, Threads, Hartwell Hardware (level 4), Spoke & Pedal (level 5) | the shop windows; leaf blowing on the sidewalk; pressure washing on the sidewalk | 1 each | 3 each |

**The shops (your idea, 2026-12-11):** each shop can have all three going at once, with
different players. Leaf blowing and pressure washing share the sidewalk, because a shop has no
other paving (grass behind, the street in front). That's fine on wide paving: each player clears
only their own leaves or stains, and both show for everyone. Houses keep one yard job at a time,
where a mower and a leaf blower would really be on the same grass.

Each area opens with its job's own level (windows 4, leaves 5, pressure washing 8, gardening 6,
mowing 7). **Adds:** +12 at levels 8–10, +8 at level 7, +7 at level 6, +4 at level 5.

The customer can then call two players at once for different areas. That fits: Mr. Collins runs
the Community Center, Mrs. Foster the park.

To check in Studio when built: the Community Center's lawn doesn't cover its brick walks. Mowing
already skips paving, so this should hold, but it needs confirming.

### Part E: say why the phone is quiet

When every customer the player can work for is busy, the phone shows a line like "Maplewood's
customers are all booked. Someone will call soon.", and the next try comes sooner (20 s instead of
45 s). This needs no rule change. It just stops the wait feeling broken.

## Capacity after each part (most players working at once)

| Player level | Now | + B (groceries) | + C (market orders) | + D (work areas) |
|---|---:|---:|---:|---:|
| 1 | 8 | 11 | **14** | 14 |
| 2 | 10 | 13 | 16 | 16 |
| 3 | 11 | 16 | 19 | 19 |
| 4 | 14 | 20 | 24 | 24 |
| 5 | 15 | 21 | 25 | 29 |
| 6 | 17 | 24 | 28 | 35 |
| 7 | 17 | 24 | 28 | 36 |
| 8–10 | 17 | 24 | 28 | **40** |

(Groceries counted for every customer who orders them: Henderson, Brooks, Rivera, Kim, Morgan,
Davis and Reed, as their levels open.)

## How full a server can be

Players aren't on a job every second: they walk, shop, check the phone. A server can hold about
**one and a half times** the level 2 number above (most players are level 2 after their first
job) before new players wait too long:

| After | Level 2 capacity | Suggested Max Players |
|---|---:|---:|
| Now | 10 | 15 |
| B | 13 | 20 |
| B + C | 16 | 24 |
| B + C + D | 16 | 24 (D helps players at level 4 and up, not new ones) |

**Reaching 50** needs more neighborhood: roughly three times today's customers, with many of them
for levels 1–3. The roadmap already adds areas in later milestones. Proposed rule for those: every
new street brings at least **4 customers who call from level 1–3**, then Max Players goes up with
the new level 2 number.

## What doesn't change

Pay, XP, skill XP, tips, stars and reputation; each job's own rules and minimum times; customers'
portraits and records; one job per player at a time; the world layout.

## Order and size

1. **Part A** (you, today).
2. **Parts B, C and E** together, as one small phase: server-side job rules, the call picker,
   one phone line, tests. About one session's work.
3. **Part D**: splitting the places into areas, Studio checks at each place, tests. About one
   session.
4. **More neighborhood**: with the roadmap's new areas.

Parts 2 and 3 can come before or after Phase 5.2 (the Shopping and Inventory apps): your call.
