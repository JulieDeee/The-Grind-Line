# Bike lanes and Restaurant Row's jobs: notes for the departments

*(Gameplay Development, 2026-12-31. The list Julie answers is [BIKE_LANES_AND_RESTAURANT_ROW_JOBS.md](BIKE_LANES_AND_RESTAURANT_ROW_JOBS.md). This page is what whoever builds the jobs needs. Written in code since, switched off; the names the Row's jobs look for: [RESTAURANT_ROW_NAMES.md](RESTAURANT_ROW_NAMES.md).)*

## Bike lanes

| Job | Lane | Closed box | Main sign | Later signs |
|---|---|---|---|---|
| Market Street (16) | south, 140 long | x 118 to 258, z −1033 to −1029 | "W" | the other end |
| North Avenue (18) | north, 250 long | x 150 to 400, z −1341 to −1337 | "E" | the other end, and the middle on the road side |
| Westbridge Boulevard (19) | west, 214 long | x −24 to −20, z −1012 to −798 | "N" | the other end, and the middle on the road side |

- **Checked by Transportation & Logistics** (on paper, 2026-12-31): the way round is safe on all three. Westbridge has no moving traffic, and none of today's deliveries stops there. None of their plans needs a lane kept open.
- **Market Street and North Avenue have one 7-wide lane each way,** so the closed box ends on the bike lane's edge and the cones stay on or inside it. Level 14's boxes go 0.4 over; here there's nothing to spare.
- **Market Street can't start further west.** The MarketSquare crossing is at x 108 to 114.
- **The boulevard starts at z −1012,** 6 south of the BoulevardMarketSouth crossing, so the sign and cones keep clear of people stepping off it.
- **North Avenue's 250 means about 32 cones and 100 marks.** Try it on a phone. If it's heavy, use x 150 to 350.
- **When Westbridge gets traffic,** Transportation & Logistics keeps it off the two narrow streets while a lane there is closed.
- **World plans nothing in any of the three** (2026-12-31). Sites 33 and 35, west of the boulevard, aren't designed. If they ever are, check that job again.
- **The boulevard's east lane is left alone:** Restaurant Row's delivery lane comes in across it (z −862 to −847).
- **White edge lines** exist only on Commerce Way and Gateway Drive today. On the boulevard the job paints one. On the two streets it would be a change to the map: World's work, on Julie's yes.
- **Room for more later:** the boulevard's west lane further south (138 long), and the other sides of Market Street and North Avenue.

## Restaurant Row

- **Outside at 18, inside at 19:** the owners get to know the player before they hand over the shop.
- **What each job covers:** Row Windows, every pane up to 12 studs high; Terraces, the tables and chairs, then litter (Fountain Coffee 6 tables and 24 chairs, the other three 8 and 32 each); Back Yards, litter first, then the pressure washer.
- **Piazza Kitchen's tables aren't wiped:** they're laid with cloths and place settings.
- **The back yards and the deliveries:** both of today's deliveries go by bicycle and may run while the yards are closed, since the back doors are reached on foot, through the tape (Transportation & Logistics, 2027-01-01, `docs/world/RESTAURANT_ROW_VANS.md`). Deliveries by van, when they come, are turned away meanwhile.
- **Row Front Walk will probably come out short:** about 75 to 90 s by a walked estimate, against the 105 s approved. Bakery Cleaning may too (about 55 to 70 s against 75), since the cakes and the till take up most of its tops. The timing in Studio decides.
- **To try in Studio:** Restaurant Row Round while the yards are closed. The rider gets off in the lane, which is asphalt, so the bike goes back to the Garage and the packages come into their hands; they walk in through the tape.
- **No bins job:** the bin stores are only there to look at.
- **Meals Out** (approved) is Mr. Romano's call, so each owner has three jobs.
- **Nothing new to buy:** broom, cloth, window kit, trash bags and pressure washer are the ones players have by then.

## The owners' portraits

| Name | Portrait | What they look like |
|---|---|---|
| Ms. Sterling | 33, already uploaded | short red hair, a rust sweater, a brown apron. Kept by Julie for a downtown café |
| Ms. Nakamura | 45 | a cream apron over a lilac shirt, dark hair pinned up |
| Mr. Romano | 8 | a white shirt and a charcoal vest, a short beard |
| Mr. Marshall | 68 | a grey jacket over a burgundy shirt, a grey beard |

- **Others that would fit:** Ms. Rios (42), in a chef's jacket, for the Piazza Kitchen; Mr. Mitchell (24) for the grill.
- **Ms. Fuentes (67) is best kept for the pet daycare:** a mint-green vet's top and paw-print earrings.
- **None of the four names is used by a customer today.** Three portraits would be uploaded, each on Julie's yes.
- **What each owner says on the phone** comes to Julie separately, once the jobs are chosen.

## Pay and XP

By the framework, from estimated times: green 0.48 s for each stud of length, a white line 0.22 s, a wash 0.22 s (measured on Level 14's two). Every job is timed in Studio first. If its pay comes out differently, the figure goes back to Julie.
