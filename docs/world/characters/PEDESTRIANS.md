# Neighborhood pedestrians (Milestone 4B)

Built on 2026-12-10, after Milestone 4A was approved. The people out walking around Maplewood who
aren't customers. They have no names, phones, customer records, relationships, conversations,
jobs or schedules: each one is a body from a small library, a role and the next place they're
headed.

Code: `src/shared/Config/Pedestrians.luau` (every setting), `src/server/Services/PedestrianService.luau`
(where they go), `src/client/Controllers/ResidentController.luau` (draws customers and pedestrians)
and `src/client/Controllers/PedestrianDogs.luau` (their dogs).

## Who is out

Set per district in `Config/Districts.luau`. Maplewood is a quiet suburb: 6 at once (since
2026-12-10, down from 11, then 9, which still felt busy): 2 out for a stroll, 2 walking a dog, 1
jogger and 1 shopper (since 4D, shoppers mostly go into the shops:
[BUSINESSES.md](../BUSINESSES.md)). A later downtown district gets its own, higher numbers there.
Someone who heads off out of the neighborhood comes back 25 to 60 seconds later as a different
body from the library (same role),
walking in from whichever street end is farthest from every player, so nobody sees them appear.

**Stuck or waiting:** standing at a stop, sitting on a bench or looking both ways at a curb is
waiting on purpose. Someone is stuck only when they have nowhere to go next (no way there from
where they stand) or their plan ran out without a next one. Then they look around where they are
for 3 to 6 seconds and try again from the nearest point of the walking network. After 3 tries they
head off out of the neighborhood, but only once no player is within 90 studs, so nobody sees them
vanish (`STUCK` and `OVERDUE` in the config). Each case is logged with a warning.

## The body library

Generated like the customers ([../CHARACTER_STANDARD.md](../CHARACTER_STANDARD.md)): Roblox's
avatar generator, npc pipeline, static head, standard R15, arms re-posed from the A-pose. Kept in
`ReplicatedStorage.Pedestrians.<name>`; the drafts are in `ServerStorage.PedestrianDrafts`. Every
prompt used the customers' wording for proportions and style ("realistic adult human proportions
... Premium stylized realism, like a high-quality modern 3D animated film, not chibi, not
cartoonish") followed by the details below. Paces are measured on each body (the customers'
method) with Roblox's default R15 walk and run.

| Body | Kind | Roles | Look | Walk / run pace |
|---|---|---|---|---|
| ManVest | man, about 40 | casual, dog | Forest green quilted vest over a light blue shirt, khaki chinos, short black hair | 7.7 |
| ManHoodie | man, about 26 | casual, shopper, dog | Navy hoodie, gray jeans, white sneakers, short beard | 7.8 |
| ManRunner | man, about 30 | jogger | Royal blue running shirt, black shorts, gray running shoes | 7.7 / 9.8 |
| WomanCardigan | woman, about 35 | casual, dog, shopper | Mustard cardigan over a white tee, blue jeans, tan ankle boots, blonde | 7.9 / 10.3 |
| WomanTote | woman, about 45 | casual, shopper | Rust spring jacket, olive trousers, canvas tote bag, curly dark hair | 8.2 |
| WomanRunner | woman, about 28 | jogger | Teal running jacket, black leggings, high ponytail | 8.2 / 10.7 |
| TeenBoy | teenager, about 16 | casual, jogger | Red hoodie, dark jeans, high-top sneakers, curly black hair | 7.6 / 10.0 |
| TeenGirl | teenager, about 15 | casual, shopper | Lavender sweatshirt (came out pink), light jeans, long auburn hair, freckles | 7.3 |
| SeniorMan | senior, about 72 | casual, dog | Gray flat cap, brown tweed jacket, white mustache | 6.6 |
| SeniorWoman | senior, about 70 | casual, shopper | Dusty rose cardigan, navy trousers, silver bob | 5.3 |

Variety without more bodies: each pedestrian is drawn 95% to 105% of the body's size (teenagers 93% of
that, as the generator makes them full adult height), walks at
their own speed (by kind: men 4.4–5.2 studs a second, women 4.2–5, teenagers 4.8–5.6, seniors
3.4–3.8; dog walkers 15% slower, shoppers 8% slower; joggers 9–11), and dog walkers get a random
breed, coat and size of dog. The generator bakes clothing into one texture per body, so clothes
can't be recolored per pedestrian; ten bodies and these differences keep repeats from standing
out.

## Where they walk

A walking network of 66 points (`nodes`, `links` in the config): both Main Street sidewalks, both
Maple Ave sidewalks, the north side of Birch Ct, the footpath across the green, the park path, the
loop round the park (32 short straight stretches), the four sides of the fountain, the gazebo, the
path to the Community Center and a spot at each shop window.

- **Crossing streets:** only on the five painted crosswalks (both across Maple Ave and both across
  Main Street at the corner, and the one at the shops). At the curb they stop, face across and look
  both ways for 1 to 2 seconds (joggers just pause), then cross.
- **Keeping right:** every walk keeps 1.1 studs right of the path's middle (0.8 on crosswalks, to
  stay on the paint), with corners turned where the two kept-right lines meet, so people going
  opposite ways pass each other. On screen they also ease aside from any customer or other
  pedestrian closer than 2.2 studs.
- **Clear of everything:** every stretch was checked in the world with a body-sized probe both
  sides of the middle: street lamps, planters, street signs, benches, the fountain, tree trunks,
  fences and the shop fronts. The north Main Street sidewalk line sits at z -19.8 (in from the
  lamps and planters at the curb); the east end of Birch Ct a stud farther out than the west (low
  back-yard maples). Only leaves of a few park trees hang into the loop at head height.
- **Never on a lot:** no point or stretch is on any house lot, and there's no crosswalk across
  Birch Ct, so they stay on its north side.

## What they do

- **Casual walkers** go between the fountain, the gazebo, spots round the park loop, the park
  gate, the shop windows, the Community Center path, the green and the street corners, stopping a
  few seconds at each to look round or stand. About one walk in three has a short pause partway.
- **Dog walkers** favor the park loop and the green, and pause often (the dog sniffs about).
- **Window shoppers** mostly visit the three shop windows on Main Street, 8 to 18 seconds each.
- **Joggers** run on between points round the park and the block with no stops, now and then a
  4 to 8 second breather.
- Each role now and then heads off out of the neighborhood (8% to 15% after a stop).
- Only one pedestrian stops at a place at a time, and they never stop where they just were.

## Dogs

A dog walker's dog is drawn on each screen with its walker: the same dog models as the dog-walking
job (`ReplicatedStorage.Dogs`), but its own copy, its own code (`PedestrianDogs`), its own folder
and no attributes on any character, so the job's dogs never see it. It walks where its walker was
half a second earlier, 1.7 studs to their right, playing its walk at the pace it moves, and sniffs
about when they stop. A navy leash runs from the walker's right hand to its collar.

## Jobs, customers and players

- A stop at a property with a job running (the park, the three shops, the Community Center) is
  skipped. Anyone stopped there, or on the way, moves on within a second.
- Bodies never collide, can't be clicked, hit or raycast, and don't touch anything, so they never
  block players, doors, tools or job spots.
- Customers never move for pedestrians; pedestrians step round them.

## Every player sees the same thing

Exactly like the customers: the server writes each pedestrian's plan as a JSON attribute on
`ReplicatedStorage.PedestrianStates.PedNN` only when it changes, and every screen works out where
they are from it and the server clock. Nothing is sent while they walk.

## Drawing and performance

The customers' system, with pedestrians as a second group: the nearest up to 12 within 180 studs,
stepping down to 6 within 120 and 3 within 80 while a screen's frames run slow, together with the
customers' own levels. At most one body is built a frame; bodies out of range are kept a while and
reused; farther people update less often; standing people far off stop animating; and someone
away from the neighborhood isn't drawn at all. Each body is about 50,000 triangles (the generator
can't make simpler ones; see the upgrade backlog).

## Ready for traffic (Milestone 4C)

`PedestrianService.crossing(crosswalkId)` lists who is on a crosswalk, or stood at its curb about
to step out, right now; `PedestrianService.where(id)` says where anyone is. Crosswalk ids are in
`CROSSWALKS` in the config.

## Checked in play (2026-12-10)

- All 11 came out with the right roles, bodies, dogs and sizes; dog walkers' dogs walk on their
  right on a leash.
- **Crosswalks:** walkers stop at the curb facing across, then cross on the paint.
- **Jobs:** a Community Center job was accepted while a pedestrian was walking to its corner: they
  turned away at once, and nobody headed there in the next 40 seconds.
- **Every player sees the same:** the server and a player's screen worked out every pedestrian's
  position for the same moment and got the same numbers (to a thousandth of a stud).
- **Cost:** about 0.4 ms of script time a frame with 7 pedestrians and 6 customers drawn. Slow
  frames seen in the park view were Studio's renderer (they stayed the same with every body
  hidden), a matter for the Milestone 4G world tests.
- **Found and fixed:** a pause before setting off (customers and pedestrians both) drew the person
  at the center of the map, at the Main St and Maple Ave crossing, for that second or two. They now
  stand where they are, facing the way they'll go (`Util/Routine`, with a test).

Screenshots: `captures/pedestrians/` (not in the repository).
