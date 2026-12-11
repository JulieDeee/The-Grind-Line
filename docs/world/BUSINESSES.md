# Active businesses and public spaces (Milestone 4D)

Built 2026-12-10. The shops on Main Street have their owners working inside and shoppers coming
and going. The Community Center has Mr. Collins greeting visitors in the lobby, and people stop to
sit on the park and Community Center benches. Nothing can be bought yet: this only makes the
places look open and busy.

There are no new bodies and no more people than before. The 16 customers and the 11 pedestrians
(from the 10-body library) are the same; some pedestrians now spend their time indoors instead of
on the sidewalk.

Screenshots: `captures/businesses/` (not committed).

## The shop owners

Mr. Russo (Maple Market), Mr. Cooper (Spoke & Pedal) and Miss Harper (Threads) now work inside
their shops and don't go out. Each spends about half their time at the till behind the counter,
facing the shop. The rest of the time they walk the shop floor behind or beside the displays.

| Owner | At the till | Elsewhere in the shop |
|---|---|---|
| Mr. Russo | behind the counter, left of the door | the shelves, the produce in the window, the dairy case, the bakery, inside the door |
| Mr. Cooper | behind the counter at the back right | looking over the floor bicycles (two spots), the window, inside the door |
| Miss Harper | behind the counter at the back left | the clothing racks, the window, inside the door |

During a job at their shop, each owner waits at the till, out of the way. Their walks keep to the
staff side of the counter and never cross a shopper's counter spot or the purchase point.

## Shoppers

Shoppers are now 3 of the 11 pedestrians (were 2, with one fewer stroller): 4 strolling, 2 dog walkers, 2 joggers
and 3 shoppers. Mostly the shoppers, and now and then a stroller, go into a shop:

1. They walk in through the front door, which opens for them and closes once they're through.
2. They browse one display, looking at it for 10 to 20 seconds.
3. They then usually (70%) browse another display in the same shop, or go to the counter (45%
   of those times). If they go to the counter, they stand at the customer side for a few seconds,
   then leave.
4. They walk out through the door and carry on outside, never straight back into the same shop.

| Shop | Displays |
|---|---|
| Maple Market | produce, the aisle shelves, bakery, dairy, drinks cooler, canned goods, cereal and snacks |
| Spoke & Pedal | the window bicycles, the floor bicycles (near and far), the wall bicycles |
| Threads | the window, four clothing racks |

Dogs never go inside. Only one person stands at a display or counter at a time.

## Community Center

Mr. Collins has two new spots inside the lobby:

- **Reception** just inside the front door, greeting visitors. This is where he spends most of his
  time (more than any other spot), and where he waits during a job at the Community Center.
- **The job board**, now and then.

His other spots (the porch, the flag, the garden, the street) are kept. Visitors (strollers and
shoppers) occasionally go in to read the job board or the notice board, then leave. Nothing on
the boards can be used yet; the job board's service point is kept clear for the careers and
training that come later.

## Benches

People stop to sit for 15 to 35 seconds on the eight benches round the park loop and the two
benches outside the Community Center. They walk up, turn round, sit on the seat, and stand up again
in front of it. This uses Roblox's standard sitting animation; each body in the library has its
own sitting height so it sits on the seat, not in it or above it. Strollers sit most often, then
dog walkers (the dog waits on the ground in front of the bench, by their feet), then shoppers.
Joggers don't stop.

Mrs. Foster's park routine is unchanged.

## Doors

A shop or Community Center front door opens when anyone (a shopper, an owner, Mr. Collins) is
within 4 studs of it or about to be, and stays open while people are going through. It closes by
itself a moment after the last one is through, the same as when a player uses it. Players can
still open and close it with its prompt.

## What is kept clear

No one ever stands on or walks across:

- the checkout counters and their purchase points (Maple Market checkout, Spoke & Pedal bike
  purchase, Threads checkout);
- the City Contracts desk and the job board service point in the Community Center;
- any shelf, rack, display, floor bicycle or table.

Tests check every walk and standing spot against these areas (with half a body's width to spare).
The grocery pickup works as before: while a grocery delivery is running, no shopper goes to the
Maple Market counter. Jobs at a shop or at the Community Center send the owner or Mr. Collins to
their safe spot inside, and as before pedestrians keep away from properties that have a job on.

## Every player sees the same thing

As in 4A and 4B, the server plans every walk, stop and sit, and every screen draws the same plan.
Checked in play: the 11 bodies near the player were within 0.06 studs of the server's plan.

## Checked in play (2026-12-10)

- Owners at their tills behind the counters; the doors open for shoppers and close after them.
- Shoppers in all three shops browsing displays and standing at the counters, then leaving.
- A grocery delivery for Ms. Kim: picked up at the counter with Mr. Russo and shoppers inside; no
  shopper went to the counter while it ran (nobody came within 6 studs of the pickup point).
- A window cleaning job at the Community Center: Mr. Collins waited at reception inside. A gardening
  job for Mrs. Henderson: she went to her safe spot and back to her routine after the cancel.
- Someone sitting on a park bench at the right height, and a dog walker sitting with the dog by
  their feet.
- No errors in the output from this work.
- Tests: 86 passed. Formatting and lint clean.

## Hartwell Hardware (added 2026-12-11)

A fourth shop on Main Street, east of Threads (x 178 to 218), built with the same shop kit
(`src/kit/MainStreet.luau`, shop id `Hardware`). The map's plaza now runs to x 226, with a gap bed
between Threads and the store (a smaller flowering tree, so its crown stays out of both shops), a
fifth streetlight at the east end and a planter at the curb.

- **Look:** red lap siding, cream trim, two dormers, a black canopy with an orange edge, and a
  black sign with an orange frame: "HARTWELL HARDWARE", in the Hartwell Pro colors.
- **Gear on show:** the real Hartwell meshes players work with (mowers, pressure washers, leaf
  blowers, leaf bags, buckets, paint cans, watering cans), placed as `Prop` placeholders that
  PropService fills when the server starts: out front on a pallet, in the window, on two aisles of
  shelving, on a low stand in the middle and on the wall shelves at the back, under a "HARTWELL"
  sign.
- **Counter:** at the back right, with a purchase point (`ShopId` Hardware, `Purpose` Equipment)
  for the Shopping app (Phase 5.2) to use.
- **Owner:** Mr. Wilson (portrait reserved 2026-12-09). He calls for window cleaning, leaf blowing
  and pressure washing from level 4 with 2 stars, like Mr. Russo. His routine: mostly the till,
  then the mower stand, the aisles, the window and inside the door. The store's sidewalk is its
  leaf blowing and pressure washing site (`Config/Leaves`), its front windows the window site
  (`Config/Windows`), and inside it has the same quiet shop sound as the others.
- **Not yet:** no shoppers browse it (the pedestrians' shop stops are unchanged).

Threads changed the same day: Miss Harper now calls from level 4 with 2 stars (was level 8, 3
stars), like Maple Market, so level 4 brings 5 new customers (the limit is now 5 a level).

### Mr. Wilson's body (2026-12-11)

Generated with `generate_avatar` (npc pipeline, static head, standard R15) from his portrait and an
approved lower half (khaki work trousers, brown leather work boots). Try 1 failed on the
generator's side. Try 2 matched from the front but the back of the polo came out light grey, so it
was regenerated with plainer color words. Try 3 ("one solid dark maroon polo shirt ... the front,
the back, the sleeves and the collar are all the same dark maroon, with no white, grey or light
panel anywhere") was chosen over try 4 (a lighter skin tone than the portrait). Like 14 of the
other customers, he is stored as generated in `ReplicatedStorage.Residents.Wilson` (NpcId Wilson).
His walk pace (7.6) is an adult estimate, not yet measured.

Checked in play: all 137 pieces of gear load; he works at the till behind the counter; a window
cleaning call from him lays 75 grime spots on the display window and pays $138 at 95%; a leaf
blowing call lays 378 leaves on the store's sidewalk, the same as at Threads. Not yet seen by the
user: a real phone, and his walk between spots.
