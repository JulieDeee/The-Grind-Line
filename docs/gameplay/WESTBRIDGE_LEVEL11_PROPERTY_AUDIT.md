# Westbridge: the Level 11 property audit (Gameplay leads, 2026-12-19)

**Why:** Julie: "Eight individual assignments are not sufficient for the size of Westbridge."
Level 11 stays commercial maintenance (Town Hall's documents are the one exception), so its work
has to come from Westbridge's real properties, using the mechanics the game already has.

**Two different counts, kept apart:**
- a **mechanic** is how a job is played (sweeping, window cleaning, and so on);
- an **assignment** is one customer's one kind of work at one work area (the store's floor, the
  diesel lanes). Each assignment gets its own job config, customer, work area, target count,
  estimated time, pay and XP, and call lines.

Julie's estimate is about 60–85 Level 11 assignments. That's a planning figure, not a quota: count
what the real properties hold.

**Who audits what:**
| Area | Properties | Who | State |
|---|---|---|---|
| Motor Row | the seven businesses and the public walk | Executive Development | Done: [MOTOR_ROW_LEVEL11_JOB_AUDIT.md](../world/MOTOR_ROW_LEVEL11_JOB_AUDIT.md) (41 possible) |
| Commerce Park | Westbridge Produce (5), Star Laundry (6), The Copper Spoon (7), Lakeside Event Rentals (8), Sawyer Lumber (9), Junction Freight & Parcel (10), Harvest Foods (31), Brightwater Linen (32) | World | Done: [LEVEL_11_WORK_AREAS.md](../world/LEVEL_11_WORK_AREAS.md) |
| The Commons | Town Hall (2), the bandstand and event lawn (3), the club plaza (4), the green and its walks | World | Done (same doc) |
| Other completed properties | any other finished commercial or public property (World says which: for example the bridge and district sign's grounds, Bridge Square if it's built) | World | Done: the Entrance and trail, and the Enterprise Center (same doc) |
| The academy | the Transportation & Logistics Academy (36) | T&L | Open (through Executive Development) |

Gameplay merges the answers, decides the final assignments, and brings pay and XP to Julie. The merged
inventory is [WESTBRIDGE_LEVEL11_ASSIGNMENTS.md](WESTBRIDGE_LEVEL11_ASSIGNMENTS.md).

## 1. What each existing mechanic needs from the audit

Every mechanic below already works in Maplewood. An audit row is usable when it gives what that
mechanic reads. Coordinates are world studs, from the builders or measured in Studio.

| Mechanic | Config it reads | What the audit gives | How it scales |
|---|---|---|---|
| **Floor sweeping** (inside, warehouse floors) | `Config/Floors` | Each floor area (x0, x1, z0, z1), the floor's height, and the keep-out areas: counters, racking, machines, staff stations | The dust area. Each floor is its own work area, so a big hall can be split into two for two players |
| **Window cleaning** | `Config/Windows` | The building's path under Workspace, which glass parts are windows, and roughly how many ground-floor panes face where | Panes reached from the ground only. A job cleans up to `MAX_SPOTS` panes, the front ones first |
| **Leaf blowing** | `Config/Leaves` | The areas the leaves lie on, the trees and beds nearby, and where the piles go | Leaf count by area (a house lawn about 200 leaves in 30–40 s; a shop sidewalk 40–70 in about 20 s) |
| **Pressure washing** | `Config/Leaves` areas today | The hard ground to wash: forecourts, aprons, lanes, walks | The washed area. **See section 3: it shares the leaf areas today** |
| **Lawn mowing** | `Config/WorkSites` `areas` | The lawn areas (x0, x1, z0, z1, top y), and the beds, trees and paths inside them | The grass area (Town Hall's lawn is about the park's: 210 s) |
| **Grounds cleanup** (litter) | `Config/Grounds` | The paths and lawn the litter lies on, and the keep-out areas: benches, fountains, play equipment | The litter area. Each place is its own work area |
| **Vehicle washing and detailing** | `Config/WorkSites` `car` | The folder the vehicles stand in and the point to find each one by. Only Sedan and SUV library models today | One car per job today. A row of cars is several assignments, or one bigger job if the mechanic allows it (Gameplay checks) |

For every row, also give:
- **Conflicts:** drive aisles, queues, turning areas, staff-only areas. A work area stays off them,
  or the job pauses while a vehicle moves (Motor Row's rule).
- **Two players at once:** which areas are separate enough to be worked at the same time.
- **Markers needed:** yes, unless the area already has one. Today only the eight current Level 11
  jobs have work areas.
- **Who the customer is:** the business's manager or owner. A customer can call for several kinds
  of work at their property (sweeping one day, windows another), so one manager per business
  usually covers all of its assignments.

## 2. How Gameplay sizes each assignment

1. **Workload first:** the target count from the audit (panes, leaves, floor area, lawn area, cars).
2. **Time:** the estimated time from Maplewood's measured rates for the same mechanic. It's
   checked with a character in Studio before the job is final.
3. **Pay and XP follow the time** at Level 11's approved rate: the 17 approved jobs work out at
   about $125 and 50 XP per estimated minute. A bigger property gets a bigger job and pay only
   where the real time justifies it. Julie approves every figure. There's no travel allowance
   and no new-customer bonus (her decision, 2026-12-19): a job pays its own pay and the quality
   tip, and nothing else.

## 3. What the building needs (not new mechanics)

- **Pressure washing has no areas of its own away from houses.** It washes the business's leaf
  blowing areas (`Config/Leaves`), and each address has only one leaf place. So a property can't
  have separate wash and leaf areas, or more than one of either. Gameplay will give washing its
  own areas and let one address hold several work areas. That's a config change, not a new
  mechanic.
- **One job id per assignment, shared chances per mechanic.** If each of 60–85 assignments rang
  as its own job, Westbridge's work would crowd out the Maplewood work still in the window.
  Gameplay will group each mechanic's assignments so that together they come up about as often
  as one other job (as deliveries already are, `Calls.FAMILIES`). Calls then rotate between
  activities first, then between properties, and the same job at the same place doesn't ring
  twice running.
- **Where the job is:** the phone's call card shows the customer's place today. With several
  properties per mechanic, each call will carry its own place (Department 12 has asked for this).

## 4. The report Julie asked for

Gameplay fills this in once the audits are in:
1. Unique job mechanics: the seven above. Any genuinely new one is listed separately, with why.
2. Location-specific assignments, by property.
3. Businesses and customers: how many, and which customers are new (each needs a name of the form
   Mr., Mrs. or Ms. plus a surname, and Julie's portrait; Contacts show initials until then).
4. The most assignments that can run at once.
5. Which existing mechanics each property reuses.
6. Which properties need more work markers.
7. Any genuinely new mechanics needed.

**Order:** the approved 17 jobs go into Studio first. This audit and the expansion run alongside,
outside Studio, and the expansion follows.
