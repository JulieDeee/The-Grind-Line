# District architecture: physically connected districts (Milestone 11.7)

State: decided in Milestone 11 (2026-12-13), except the choices marked **your decision**, which
come to you at the start of Milestone 12. Nothing here changes the game today.

## The decision

Westbridge is built **in the same place as Maplewood, joined by road**. Players walk or ride
across; there's no teleport and no loading screen. One server holds both districts, so friends
stay together, the phone, calls and jobs work the same everywhere, and the 36-player server
size still fits.

What makes this workable:
* **Streaming** (11.2): the client already copes with parts arriving and leaving. With two
  districts, streaming is what keeps a phone from holding both towns in memory at once.
* **Each district owns its own lists**: its customers, sites, walking network, streets, grass and
  props. The shared systems (calls, jobs, saves, phone, vehicles) never assume there's only one.

## What's already in place (Milestone 11)

| Piece | Where |
|---|---|
| A district list with a level at which each one's customers start calling | `Config/Districts` (`unlockLevel`; Maplewood 1) |
| Each customer can say which district they live in (none: Maplewood) | `Config/NPCs` (`district`) |
| Calls only come from districts the player has reached, and the starter-job shortcut (level-1 players can get starter jobs from any customer) only applies in Maplewood | `Districts.calls`, used by `CallService` |
| Career centers already have a district | `Config/CareerCenters` (Westbridge listed, planned) |
| Vehicles carry a class (personal or commercial) and seats; cargo already allows built-in space | `Config/Vehicles`, `Config/Cargo` (11.5) |
| The client works with streaming on | 11.2 |

## What Westbridge needs before its content is built (Milestone 12, first)

Found by reading every system for "Maplewood is the only district" (2026-12-13). In order:

1. **Where it goes** (**your decision**, with pictures). **Proposed 2026-12-15:** north, in [WESTBRIDGE_MASTER_BLUEPRINT.md](WESTBRIDGE_MASTER_BLUEPRINT.md). The open ground is to the **north**:
   about 370 studs between the tree line (z −266) and the distant city skyline (z −638), with
   ground already there and Maple Ave running out towards it. The skyline was drawn as "the
   player's future", so the city could stay on the horizon behind Westbridge, or move back.
   East and west have room too; south has the least.
2. **The town's edge opens where the road crosses**: the invisible walls at ±242 studs, the
   tree line and the street ends (where cars and walkers appear and vanish today) get a gap and
   a road through. Only at that one crossing; the rest of the edge stays as it is.
3. **Site discovery from each district's folder**: JobService, GrassService and PropService look
   in fixed folders (`Map`, `Maplewood`, `Park`, `CommunityCenter`). They'll look in a list of
   folders, one set per district.
4. **Grass by area**: GrassService clears and refills all the terrain in one square around
   Maplewood; it would wipe Westbridge's ground. It'll fill each district's own area.
5. **Walkers and traffic per district**: PedestrianService and TrafficService run Maplewood's
   network only, and Maplewood's streets are straight lines from edge to edge. Each district gets
   its own network; the joining road becomes a way through instead of an exit.
6. **Travel time**: calls have no travel limit, and pay assumes about 20% of a job is getting
   there. Westbridge jobs are only offered to players working there, or near it, so nobody is
   rung across town. Delivery target times already follow the route's length.
7. **The phone says where you are**: the Maps app, the status bar ("Maplewood") and some
   messages name Maplewood directly; they'll read the player's current district.
8. **Level ground**: ground checks, roads and walking paths assume flat ground at height 0. If
   Westbridge has a bridge, a hill or an upper level, those become height-aware (only then).

## Kept as they are

* One save per player; nothing in a save is per district except what's keyed by customer or
  site, which already works.
* Calls, jobs, skills, goals, leaderboards, the phone and the Garage are shared.
* Maplewood's look, trees, shadows and landscaping don't change.

## Costs to watch

* **Phones**: two districts' trees, houses and shadows. Streaming and the phone figures
  (checklist 5.1) decide how far a phone sees. Tree-line shadows stay on.
* **Server work per tick** grows with doors, residents and walkers. Today it's small (4 doors,
  16 residents, 6 walkers, 3 cars); each district adds its own share.
* **Start-up scans** of the whole world (props, career desks, grass zones) take longer; they
  run once per server, but they move to per-district folders anyway (item 3).
